## opserver.tcl -- an ngspice process that stays running and answers small command
## scripts. No Tk; usable from tclsh. See doc/claude/specs/op_analyzer.md, section
## "The resident ngspice".
##
## How it works. ngspice is started in batch mode on a boot deck whose control
## section loops for ever on `source <fifo>`. A request is a script written to that
## fifo; it ends in `echo <marker>`, and the answer is everything ngspice printed
## on stdout up to that marker line. These are load-bearing:
##
##  * Batch mode, not `ngspice -p`: `-p` needs a terminal or a display to start.
##  * `stdbuf -oL`: on a pipe, batch mode buffers its whole output until exit.
##  * The guard shell: ngspice blocks in open() on the fifo between requests, so it
##    would outlive an xschem that died. The guard watches the owner's pid and
##    stops ngspice when the owner is gone.
##    A working directory that carries the file `.opa-scratch` is removed by the
##    guard when the owner is gone, since nobody else is left to do it.
##  * TMPDIR is the working directory: some `stdbuf` builds leave an empty folder
##    in TMPDIR at every start, and this way it goes when the directory goes.
##
## One request runs at a time per server; more are queued in order. Every request
## has a deadline. A request that passes it stops the server (its state is then
## unknown), and everything queued fails with the same reason.

namespace eval opserver {
  variable seq 0
  variable S
  array set S {}
  variable W
  array set W {}

  ## $1 owner pid, $2 working directory, rest: the command to run and watch.
  variable guard {
owner=$1; dir=$2; shift 2
cd "$dir" || exit 97
unset DISPLAY
TMPDIR=$dir; export TMPDIR
"$@" &
child=$!
( while kill -0 "$owner" 2>/dev/null && kill -0 "$child" 2>/dev/null; do sleep 2; done
  kill "$child" 2>/dev/null ) >/dev/null 2>&1 &
watch=$!
trap 'kill "$child" "$watch" 2>/dev/null; sleep 1; kill -9 "$child" 2>/dev/null' TERM INT HUP
exec >/dev/null
wait "$child"; rc=$?
kill "$watch" 2>/dev/null
kill -0 "$owner" 2>/dev/null || { [ -e "$dir/.opa-scratch" ] && rm -rf "$dir"; }
exit $rc
}
}

proc opserver::_now {} { return [clock microseconds] }

## Start a server. Options:
##   -exe <path>     the ngspice program (required)
##   -args <list>    its arguments before the deck (`-b` is added here)
##   -dir <dir>      working directory, created if missing; the fifo, the boot deck
##                   and the stderr log live in it (required)
## Returns a handle. Raises an error when the process cannot be started.
proc opserver::start {args} {
  variable seq
  variable S
  variable guard
  array set o {-exe {} -args {} -dir {}}
  foreach {k v} $args {
    if {![info exists o($k)]} { return -code error "opserver::start: unknown option $k" }
    set o($k) $v
  }
  if {$o(-exe) eq {}} { return -code error "opserver::start: no ngspice program given" }
  if {$o(-dir) eq {}} { return -code error "opserver::start: no working directory given" }
  foreach tool {stdbuf mkfifo sh} {
    if {[auto_execok $tool] eq {}} {
      return -code error "opserver::start: the program '$tool' is needed and was not found"
    }
  }
  ## The guard changes directory before it starts the program, so the program is
  ## named by its full path.
  set exe $o(-exe)
  if {[file pathtype $exe] ne {absolute}} {
    if {[string first / $exe] >= 0} {
      set exe [file normalize $exe]
    } else {
      set found [lindex [auto_execok $exe] 0]
      if {$found eq {}} { return -code error "opserver::start: the program '$exe' was not found" }
      set exe $found
    }
  }
  set dir [file normalize $o(-dir)]
  file mkdir $dir
  ## Every start has its own fifo, boot deck and stderr log: a process of an
  ## earlier start that is still on its way out waits on a name of its own and
  ## cannot take a request meant for this one. ngspice is given the fifo by its
  ## bare name (its working directory is `dir`), so a blank in the path does not
  ## reach its `source` command.
  set n [incr seq]
  set fifo [file join $dir cmd.$n.fifo]
  set boot [file join $dir boot.$n.spice]
  set errf [file join $dir stderr.$n.log]
  catch {file delete -force $fifo}
  exec mkfifo $fifo
  set f [open $boot w]
  puts $f "* opserver boot deck: serve command scripts from a fifo"
  puts $f "R1 1 0 1\nV1 1 0 1\n.control\nwhile 1\n  source cmd.$n.fifo\nend\n.endc\n.end"
  close $f
  close [open $errf w]
  set pipeline [list sh -c $guard opserver-guard [pid] $dir \
                    stdbuf -oL $exe -b {*}$o(-args) $boot < /dev/null 2> $errf]
  set ch [open |$pipeline r]
  fconfigure $ch -blocking 0 -buffering none -translation lf -encoding utf-8
  set h opserver$n
  set S($h,ch) $ch
  set S($h,pid) [lindex [pid $ch] 0]
  set S($h,dir) $dir
  set S($h,fifo) $fifo
  set S($h,errf) $errf
  set S($h,erroff) 0
  set S($h,buf) {}
  set S($h,queue) {}
  set S($h,cur) {}
  set S($h,n) 0
  set S($h,state) up
  set S($h,why) {}
  set S($h,exe) $exe
  fileevent $ch readable [list opserver::_readable $h]
  return $h
}

proc opserver::alive {h} {
  variable S
  return [expr {[info exists S($h,state)] && $S($h,state) eq {up}}]
}

## Why the server is not up: {} while it is.
proc opserver::why {h} {
  variable S
  if {![info exists S($h,why)]} { return "no such server" }
  return $S($h,why)
}

proc opserver::dir {h} {
  variable S
  return $S($h,dir)
}

## Queue a request. `cmds` is ngspice control-language text (one command per line).
## Options: -timeout <ms> (default 10000), -command <prefix>.
## The command prefix is called once with a dict:
##   ok 1|0, reply <stdout text up to the marker>, stderr <what arrived on stderr>,
##   ms <round-trip time>, why <{} or the reason for ok 0>
proc opserver::request {h cmds args} {
  variable S
  array set o {-timeout 10000 -command {}}
  foreach {k v} $args {
    if {![info exists o($k)]} { return -code error "opserver::request: unknown option $k" }
    set o($k) $v
  }
  if {![info exists S($h,state)]} { return -code error "opserver::request: no such server $h" }
  set n [incr S($h,n)]
  set req [dict create n $n marker "OPSERVER-END-$n" cmds $cmds \
               timeout $o(-timeout) cb $o(-command)]
  if {$S($h,state) ne {up}} {
    after 0 [list opserver::_finish_one $req 0 {} {} 0 $S($h,why)]
    return $n
  }
  lappend S($h,queue) $req
  if {$S($h,cur) eq {}} { opserver::_pump $h }
  return $n
}

## The same, waiting for the answer. Returns the answer dict.
## It runs the event loop while it waits, so do not call it from a place where
## other events must not be served.
proc opserver::call {h cmds {timeout 10000}} {
  variable W
  set tok [incr W(seq)]
  opserver::request $h $cmds -timeout $timeout -command [list opserver::_called $tok]
  vwait ::opserver::W(done,$tok)
  set r $W(done,$tok)
  unset W(done,$tok)
  return $r
}

proc opserver::_called {tok answer} {
  variable W
  set W(done,$tok) $answer
}

## Stop the server and forget it. Safe to call twice.
proc opserver::stop {h} {
  variable S
  if {![info exists S($h,state)]} { return }
  opserver::_down $h "stopped"
  foreach k [array names S $h,*] { unset S($k) }
}

## ---------------------------------------------------------------- internals

proc opserver::_pump {h} {
  variable S
  if {![info exists S($h,state)] || $S($h,state) ne {up}} { return }
  if {$S($h,cur) ne {}} { return }
  if {[llength $S($h,queue)] == 0} { return }
  set req [lindex $S($h,queue) 0]
  set S($h,queue) [lrange $S($h,queue) 1 end]
  dict set req t0 [opserver::_now]
  dict set req deadline [expr {[clock milliseconds] + [dict get $req timeout]}]
  set S($h,cur) $req
  set S($h,buf) {}
  set S($h,timer) [after [dict get $req timeout] [list opserver::_timeout $h [dict get $req n]]]
  opserver::_try_send $h [dict get $req n]
}

## The fifo can be opened for writing only while ngspice has it open for reading,
## which it does again a moment after each script. Until then the open fails and
## is tried again; the request's own deadline bounds the wait.
proc opserver::_try_send {h n} {
  variable S
  if {![info exists S($h,state)] || $S($h,state) ne {up}} { return }
  if {$S($h,cur) eq {} || [dict get $S($h,cur) n] != $n} { return }
  set req $S($h,cur)
  if {[catch {open $S($h,fifo) {WRONLY NONBLOCK}} fd]} {
    set S($h,retry) [after 1 [list opserver::_try_send $h $n]]
    return
  }
  set text "*ng_script\n[dict get $req cmds]\necho [dict get $req marker]\n"
  if {[catch {
    fconfigure $fd -blocking 1 -translation lf -encoding utf-8
    puts -nonewline $fd $text
    close $fd
  } err]} {
    catch {close $fd}
    opserver::_down $h "the request could not be written: $err"
  }
}

proc opserver::_readable {h} {
  variable S
  if {![info exists S($h,ch)]} { return }
  set ch $S($h,ch)
  if {[catch {read $ch} chunk]} { set chunk {} }
  if {$chunk ne {}} {
    append S($h,buf) $chunk
    opserver::_scan $h
  }
  if {[info exists S($h,ch)] && [eof $ch]} {
    opserver::_down $h "ngspice ended"
  }
}

proc opserver::_scan {h} {
  variable S
  if {$S($h,cur) eq {}} { set S($h,buf) {}; return }
  set req $S($h,cur)
  set m [dict get $req marker]
  set buf $S($h,buf)
  set ml [string length $m]
  if {[string range $buf 0 $ml] eq "$m\n"} {
    set reply {}
  } else {
    set i [string first "\n$m\n" $buf]
    if {$i < 0} { return }
    set reply [string range $buf 0 $i]
  }
  catch {after cancel $S($h,timer)}
  set S($h,cur) {}
  set S($h,buf) {}
  set ms [expr {([opserver::_now] - [dict get $req t0]) / 1000.0}]
  set err [opserver::_stderr_since $h]
  opserver::_finish_one $req 1 $reply $err $ms {}
  opserver::_pump $h
}

proc opserver::_stderr_since {h} {
  variable S
  set out {}
  catch {
    set f [open $S($h,errf) r]
    fconfigure $f -translation lf -encoding utf-8
    seek $f $S($h,erroff)
    set out [read $f]
    set S($h,erroff) [tell $f]
    close $f
  }
  return $out
}

proc opserver::_finish_one {req ok reply err ms why} {
  set cb [dict get $req cb]
  if {$cb eq {}} { return }
  set answer [dict create ok $ok reply $reply stderr $err ms $ms why $why]
  if {[catch {uplevel #0 [linsert $cb end $answer]} e]} {
    catch {puts stderr "opserver: a reply handler failed: $e"}
  }
}

proc opserver::_timeout {h n} {
  variable S
  if {![info exists S($h,state)] || $S($h,cur) eq {}} { return }
  if {[dict get $S($h,cur) n] != $n} { return }
  opserver::_down $h "no answer within [dict get $S($h,cur) timeout] ms"
}

## Take the server down: stop the process, fail what is running and queued.
proc opserver::_down {h why} {
  variable S
  if {![info exists S($h,state)] || $S($h,state) ne {up}} { return }
  set S($h,state) down
  set S($h,why) $why
  catch {after cancel $S($h,timer)}
  catch {after cancel $S($h,retry)}
  set pending {}
  if {$S($h,cur) ne {}} { lappend pending $S($h,cur) }
  foreach r $S($h,queue) { lappend pending $r }
  set partial $S($h,buf)
  set S($h,cur) {}
  set S($h,queue) {}
  set S($h,buf) {}
  if {[info exists S($h,ch)]} {
    set ch $S($h,ch)
    unset S($h,ch)
    catch {fileevent $ch readable {}}
    ## The guard's trap stops ngspice and the watcher. Only this pid is signalled.
    catch {exec kill $S($h,pid)}
    catch {fconfigure $ch -blocking 0}
    catch {close $ch}
    ## Tcl collects a process closed this way only when it next starts one; start
    ## one, so that the guard does not stay behind as a finished process.
    after 2500 {catch {exec true}}
  }
  catch {file delete -force $S($h,fifo)}
  set err [opserver::_stderr_since $h]
  foreach r $pending {
    opserver::_finish_one $r 0 $partial $err 0 $why
    set partial {}
    set err {}
  }
}

## Read `name = value` answers of ngspice's `print` out of a reply.
## Returns a dict keyed by the text left of ` = ` (a device parameter keeps only
## what is inside its last brackets: `@m.x1.m1[gm]` becomes `gm`).
proc opserver::parse_print {reply} {
  set d [dict create]
  foreach line [split $reply \n] {
    set i [string first " = " $line]
    if {$i < 0} { continue }
    set k [string trim [string range $line 0 [expr {$i - 1}]]]
    ## The first word after the ` = `; the text is ngspice's, not a Tcl list.
    if {![regexp {^\s*(\S+)} [string range $line [expr {$i + 3}] end] -> v]} { continue }
    if {$k eq {} || [regexp {\s} $k]} { continue }
    if {![string is double -strict $v]} { continue }
    if {[regexp {\[([^\]]+)\]$} $k -> inner]} { set k $inner }
    dict set d $k $v
  }
  return $d
}
