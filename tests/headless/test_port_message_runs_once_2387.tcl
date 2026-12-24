# test_port_message_runs_once_2387.tcl -- issue 2387: a message of the command port is carried
# out ONCE, also when its client closes, or closes its sending side, while the message waits.
#
# The port's reader (xschem_getdata) reads what a connection sent, carries the text out, answers
# and closes. It kept its file event on the socket while the text was carried out. A text that
# waits (a `vwait`, an `update`, a run waited for in the foreground) runs the event loop; a
# client that closed its end, or only its sending side, in that time made the socket readable
# again, the reader was entered again INSIDE the wait and carried the same text out again, and
# again inside that one. Now the reader takes its file event off the socket before it carries
# the text out: one text per connection, as before, and carried out once.
# The session log with it: "a line was written" is one flag for the program, and a text of the
# port that is carried out inside another text's wait cleared and raised it for the text
# around it. Now such a text notes the flag before it clears it and puts it back at its end:
# the text that waited is in the log once, after the text that ended inside its wait.
#
# Every arm (the port needs no display). The clients of the A, S, P and T rows and of B1, B3
# and B4 are a SECOND PROCESS (tclsh, the suite's own client script; B2's two clients are
# sockets of this process); a client closes when the suite tells it to, by a file, so that no
# row rests on the machine's pace. Every waiting text carries a bound of its own on its
# repeats, so that the unrepaired reader ends too and a red is a named row.
#   A   the cure: the client closes (A1), closes its sending side (A2; A4 with a text that
#       waits in a loop on `update`), or its socket is already reset when the answer is
#       written (A3), each while its text waits; a second text on the same connection in the
#       wait (A5); the event loop run between the text's return and the close (A6); a text
#       that closes its own socket (A7)
#   S   a text that waits for a simulator run in the foreground (a stand-in: a shell script of
#       the suite's own that ends when the suite writes a file; no simulator is started)
#   B   what stays: a text that does not wait; two clients at once, the second served while the
#       first waits; a client that sends and waits for the answer; a client that closes its
#       sending side at once
#   P   issue 2376's rule through it: a switch that does not arrive, after the wait, of a
#       client that closed its sending side
#   T   a limit, as before: a message that arrives in two pieces
#   L   the session log (needs the session log): the lines of a text that succeeded and of
#       one that failed (L1, L2: controls); the log's flag for a text that waits: nothing
#       else in its wait (L3, L6: controls), another connection's text in its wait (L4; L5
#       with the waiting text's client gone), a text whose own command wrote its line (L7);
#       the log given again (L8); three texts, each in the wait of the one before (L9)
source [file join [file dirname [info script]] scratch.tcl]
catch {test_sim_registry_isolate}

set fail 0; set npass 0
proc say {line} { ::__wd_real_puts stdout $line ; flush stdout }
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { say "ok:   $name"; incr npass } \
  else { say "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc t_finish {} {
  global fail npass
  catch {close $::xschem_server_getdata(server)} ; catch {unset ::xschem_server_getdata(server)}
  catch {xschem set_modify 0}
  if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
    flush stdout
    exit 0
  }
  say "RESULT: $fail FAILED ($npass passed)"
  exit 1
}
set no_recent_files 1
set ::autosave_backup 0
set S [test_scratch port_once_2387]
set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
proc wfile {p body} { set f [open $p w]; ::__wd_real_puts -nonewline $f $body; close $f }
proc rfile {p} {
  if {![file exists $p]} { return nofile }
  set f [open $p r]; set t [read $f]; close $f; return $t
}
# a background error is kept here (with a display Tk would raise its box for it)
set ::BG {}
proc bgerror {msg} { lappend ::BG $msg }

# a wait that runs the event loop, each with a variable of its own (a wait inside a wait)
set ::t_wn 0
proc t_wait {ms} { set v ::t_w_[incr ::t_wn] ; set $v 0 ; after $ms [list set $v 1] ; vwait $v ; unset $v }
# wait until the script answers true, with a bound; the answer says whether it did
proc wait_for {script {ms 20000}} {
  set t0 [clock milliseconds]
  while {![uplevel #0 $script]} {
    if {[clock milliseconds] - $t0 > $ms} { return 0 }
    t_wait 25
  }
  return 1
}
# what a connection that has ended leaves: its three entries of the port's array (none), the
# marks of a text under way (issue 2376's list, issue 1954's count, `puts` put aside: none)
proc entries {} {
  set o {}
  foreach n [lsort [array names ::xschem_server_getdata]] { if {$n ne {server}} { lappend o $n } }
  return $o
}
proc marks {} {
  return [list [expr {[info exists ::client_text] ? [llength $::client_text] : 0}] \
               [expr {[info exists ::script_text_depth] ? $::script_text_depth : 0}] \
               [llength [info commands ::tcl::puts]]]
}

# ---- a client of this process: a socket on the command port ------------------------------------
proc port_send {text} {
  set c [socket 127.0.0.1 $::PORT] ; fconfigure $c -blocking 0 -buffering line
  ::__wd_real_puts $c $text ; flush $c
  return $c
}
proc port_answer {c {ms 20000}} {
  set got {} ; set t0 [clock milliseconds]
  while {1} {
    if {[catch {append got [read $c]}]} { break }
    if {[eof $c]} { catch {close $c} ; return [string trim $got] }
    if {[clock milliseconds] - $t0 >= $ms} { break }
    t_wait 25
  }
  catch {close $c}
  return "NO ANSWER within $ms ms: [string trim $got]"
}
proc port_ask {text} { return [port_answer [port_send $text]] }

# ---- a client in a second process --------------------------------------------------------------
# client.tcl <port> <message file> <answer file> <go file> <mode>. It writes the answer file
# when it is done (by a rename, so that a file that is there is whole), and ends by itself after
# 40 s whatever happens. Where a mode waits, it waits for the go file, 30 s at most.
#   normal          the whole message, then the answer read to the end
#   halfclose       the whole message, the sending side closed at once, the answer read
#   wait_close      the whole message; at the go file the socket is closed, nothing read
#   wait_halfclose  the whole message; at the go file the sending side is closed, the answer read
#   wait_more       the whole message; at the go file the bytes of <message file>.more are
#                   sent on the same socket, then the answer is read
#                   (these three write <go file>.done when they have closed, or sent)
#   pieces          the first line; at the go file what has come is read, then the rest is sent
set CLIENT [file join $S client.tcl]
wfile $CLIENT {
lassign $argv port msgfile outfile gofile mode
proc wr {t} {
  set f [open $::outfile.tmp w]; puts -nonewline $f $t; close $f
  file rename -force $::outfile.tmp $::outfile
}
set got {}
after 40000 {catch {wr "CLIENT-DEADMAN (not done in 40 s): $::got"}; exit 3}
set f [open $msgfile r]; set msg [read $f]; close $f
if {[string index $msg end] ne "\n"} { append msg \n }
if {[catch {socket 127.0.0.1 $port} s]} { wr "CLIENT-ERROR connect: $s"; exit 2 }
fconfigure $s -buffering full -blocking 1
proc pause {ms} { set ::p 0; after $ms {set ::p 1}; vwait ::p }
proc go {} { for {set i 0} {$i < 1200 && ![file exists $::gofile]} {incr i} { pause 25 } }
proc mark {} { set f [open $::gofile.done w]; close $f }
proc readall {s} {
  fconfigure $s -blocking 0
  set ::done 0
  fileevent $s readable [list apply {{s} {
    if {[catch {append ::got [read $s]} e]} { append ::got "<<read error: $e>>"; set ::done 1; return }
    if {[eof $s]} { set ::done 1 }
  }} $s]
  vwait ::done
  catch {close $s}
}
switch -- $mode {
  normal { puts -nonewline $s $msg; flush $s; readall $s; wr $got }
  halfclose { puts -nonewline $s $msg; flush $s; close $s write; readall $s; wr $got }
  wait_close { puts -nonewline $s $msg; flush $s; go; close $s; mark; wr CLOSED }
  wait_halfclose { puts -nonewline $s $msg; flush $s; go; close $s write; mark; readall $s; wr $got }
  wait_more {
    puts -nonewline $s $msg; flush $s; go
    set f [open $msgfile.more r]; set more [read $f]; close $f
    catch {puts -nonewline $s $more; flush $s}
    mark; readall $s; wr $got
  }
  pieces {
    set i [string first \n $msg]
    puts -nonewline $s [string range $msg 0 $i]; flush $s
    go
    fconfigure $s -blocking 0
    for {set k 0} {$k < 200} {incr k} {
      if {[catch {append got [read $s]}] || [eof $s]} break
      pause 25
    }
    catch {puts -nonewline $s [string range $msg [expr {$i + 1}] end]; flush $s}
    catch {close $s}
    wr $got
  }
  default { wr "CLIENT-ERROR mode $mode" }
}
exit 0
}
set TCLSH [lindex [auto_execok tclsh] 0]
proc kv {n} { return [expr {[info exists ::$n] ? [set ::$n] : {unset}}] }
proc during {tag script {n 0}} {
  if {![info exists ::${tag}_in]} {
    if {$n < 800} { after 25 [list during $tag $script [incr n]] } else { set ::${tag}_during gaveup }
    return
  }
  if {[catch {uplevel #0 $script} r]} { set r "ERROR: $r" }
  set ::${tag}_during $r
  set ::${tag}_go 1
}
set ::cn 0
proc client {mode text {more {}}} {
  set n [incr ::cn]
  wfile [file join $::S msg_$n.txt] $text
  wfile [file join $::S msg_$n.txt.more] $more
  exec timeout 60 $::TCLSH $::CLIENT $::PORT [file join $::S msg_$n.txt] [file join $::S answer_$n.txt] \
    [file join $::S go_$n] $mode >& /dev/null &
  return $n
}
proc client_go {n} { wfile [file join $::S go_$n] go }
# tell the client to close (or to send the rest), and wait until it says it has (the answer:
# 1 when it did)
proc client_closes {n {ms 30000}} {
  client_go $n
  return [wait_for [list file exists [file join $::S go_$n.done]] $ms]
}
proc client_answer {n {ms 30000}} {
  set of [file join $::S answer_$n.txt]
  if {![wait_for [list file exists $of] $ms]} { return "NO CLIENT FILE within $ms ms" }
  return [string trim [rfile $of]]
}
# One whole exchange of another connection: when its answer is here the event loop has served
# the port after everything a client did before, a close included.
proc port_served {} { return [port_ask "set ::served_2387 1"] }

set ::PORT 0 ; catch {set ::PORT [setup_tcp_xschem 0]}
say "note: port open=[expr {$::PORT > 0}]; tclsh={$TCLSH}; session log={$LOG}; issue 2376's rule here=[llength [info procs switch_refused]]"
check "F0-2387 THE FIXTURE: the command port is open on a port the system gave, and a text sent to it by a socket of this process is carried out and answered" \
  [list [expr {$::PORT > 0}] [expr {$::PORT > 0 ? [port_ask "expr {2387 + 1}"] : {}}]] [list 1 2388]
if {$::PORT == 0} {
  say "skip: A1-2387 to L9-2387 the command port could not be opened here"
  t_finish
}
# A text that waits: it counts its runs in ::<tag>_n, says in ::<tag>_in that it waits, and waits
# for ::<tag>_go, which the suite sets. It stops waiting at its sixth repeat, and a timer of its
# own ends each wait after 20 s (::<tag>_bound says so): where the reader is entered again inside
# the wait, the suite's own step stands under those waits and cannot end them.
# What the suite does WHILE the text waits runs from a timer (`during`), above the text's wait:
# the suite's step that started the client stands under that wait until the text has ended.
# `during` looks for ::<tag>_in (20 s at most), runs its script at the top level, keeps the
# script's answer in ::<tag>_during and ends the text's wait.
set BOUND 5
proc waits {tag} {
  return "if {\[incr ::${tag}_n\] <= $::BOUND} { set ::${tag}_in 1 ; set ::${tag}_t \[after 20000 {set ::${tag}_bound 1 ; set ::${tag}_go 1}\] ; vwait ::${tag}_go ; after cancel \$::${tag}_t }"
}

if {$TCLSH eq {}} {
  say "skip: A1-2387 A2-2387 A3-2387 A4-2387 A5-2387 A6-2387 A7-2387 S1-2387 B1-2387 B3-2387 B4-2387 P1-2387 T1-2387 a client in a second process (no tclsh was found to run it)"
} else {
  # ── A1: the client closes while its text waits ──
  set ::a1_n 0 ; set ::a1_ends 0 ; set ::BG {} ; unset -nocomplain ::a1_in ::a1_go ::a1_bound ::a1_during
  after 25 [list during a1 {list [client_closes $::a1_c] [port_served] $::a1_n}]
  set ::a1_c [client wait_close "[waits a1]\nincr ::a1_ends"]
  set ended [wait_for {expr {$::a1_ends >= 1}} 40000]
  port_served ; catch {update}
  check "A1-2387 THE CLIENT CLOSES ITS SOCKET WHILE ITS TEXT WAITS (a second process; the text counts its own runs and waits in a `vwait` the suite ends): the client closed, another connection was served after that, and the text had still begun once; when the suite ended the wait the text went on ONCE; no background error, the connection's entries of the port's array are gone, no mark of a text under way is left" \
    [list [kv a1_during] $ended [info exists ::a1_bound] $::a1_n $::a1_ends $::BG [entries] [marks]] \
    [list {1 1 1} 1 0 1 1 {} {} {0 0 0}]

  # ── A2: the client closes its sending side while its text waits, and reads the answer ──
  set ::a2_n 0 ; set ::a2_ends 0 ; set ::BG {} ; unset -nocomplain ::a2_in ::a2_go ::a2_bound ::a2_during
  after 25 [list during a2 {list [client_closes $::a2_c] [port_served] $::a2_n}]
  set ::a2_c [client wait_halfclose "[waits a2]\nincr ::a2_ends\nlist ran \$::a2_n ended \$::a2_ends"]
  set a [client_answer $::a2_c 40000]
  port_served ; catch {update}
  check "A2-2387 THE CLIENT CLOSES ITS SENDING SIDE WHILE ITS TEXT WAITS and reads the answer: the text ran ONCE, and the client has the answer of that one run; no background error, the entries gone, no mark left" \
    [list [kv a2_during] [info exists ::a2_bound] $a $::a2_n $::a2_ends $::BG [entries] [marks]] \
    [list {1 1 1} 0 {ran 1 ended 1} 1 1 {} {} {0 0 0}]

  # ── A4: the same as A2 with a text that waits in a loop on `update` (20 s at most by its own clock) ──
  set ::a4_n 0 ; set ::BG {} ; unset -nocomplain ::a4_in ::a4_go ::a4_bound ::a4_during
  after 25 [list during a4 {list [client_closes $::a4_c] [port_served] $::a4_n}]
  set ::a4_c [client wait_halfclose "if {\[incr ::a4_n\] <= $BOUND} {\n  set ::a4_in 1 ; set t0 \[clock milliseconds\]\n  while {!\[info exists ::a4_go\]} {\n    if {\[clock milliseconds\] - \$t0 > 20000} { set ::a4_bound 1 ; break }\n    update ; after 20\n  }\n}\nlist ran \$::a4_n"]
  set a [client_answer $::a4_c 40000]
  port_served ; catch {update}
  check "A4-2387 THE CLIENT CLOSES ITS SENDING SIDE WHILE ITS TEXT WAITS IN A LOOP ON `update`: the text ran ONCE and the client has that run's answer; no background error, the entries gone, no mark left" \
    [list [kv a4_during] [info exists ::a4_bound] $a $::a4_n $::BG [entries] [marks]] \
    [list {1 1 1} 0 {ran 1} 1 {} {} {0 0 0}]

  # ── A3: the client has closed and its socket is already reset when the answer is written ──
  # (the text writes to its own connection after the client has gone, until that write fails:
  # the peer has answered with a reset by then, and the port's own write of the answer fails)
  set ::a3_n 0 ; set ::a3_ends 0 ; set ::BG {} ; unset -nocomplain ::a3_in ::a3_go ::a3_bound ::a3_during ::a3_s ::a3_reset
  after 25 [list during a3 {list [client_closes $::a3_c] [port_served] $::a3_n}]
  set ::a3_c [client wait_close "[waits a3]\nif {!\[info exists ::a3_s\]} {\n  set ::a3_s \[string range \[lindex \[array names ::xschem_server_getdata line,*\] 0\] 5 end\]\n  for {set i 0} {\$i < 60} {incr i} {\n    if {\[catch {::__wd_real_puts -nonewline \$::a3_s x ; flush \$::a3_s}\]} { set ::a3_reset 1 ; break }\n    after 50\n  }\n}\nincr ::a3_ends"]
  set ended [wait_for {expr {$::a3_ends >= 1}} 40000]
  port_served ; catch {update}
  check "A3-2387 THE CLIENT HAS GONE AND ITS SOCKET IS RESET WHEN THE ANSWER IS WRITTEN (the text itself wrote to its connection until a write failed): the text ran once, NOTHING is raised for the answer that cannot be written (no background error), the socket is closed, the entries are gone, no mark is left" \
    [list [kv a3_during] $ended [info exists ::a3_bound] [info exists ::a3_reset] $::a3_n $::a3_ends $::BG \
          [expr {[info exists ::a3_s] && [lsearch -exact [chan names] $::a3_s] < 0}] [entries] [marks]] \
    [list {1 1 1} 1 0 1 1 1 {} 1 {} {0 0 0}]
  # where the answer's write raised, the socket and its entries were left: taken away here, so
  # that the rows after this one speak for themselves
  catch {close $::a3_s}
  foreach n [entries] { unset ::xschem_server_getdata($n) }

  # ── A5: a second text sent on the same connection while the first one waits ──
  # (the client sends its text and, when the suite tells it, a second text on the same socket;
  # then it reads to the end)
  set ::a5_n 0 ; set ::BG {} ; unset -nocomplain ::a5_in ::a5_go ::a5_bound ::a5_during ::a5_second
  after 25 [list during a5 {list [client_closes $::a5_c] [port_served] $::a5_n}]
  set ::a5_c [client wait_more "[waits a5]\nlist first \$::a5_n" "incr ::a5_second\n"]
  set a [client_answer $::a5_c 40000]
  port_served ; catch {update}
  check "A5-2387 A SECOND TEXT SENT ON THE SAME CONNECTION WHILE THE FIRST ONE WAITS: the first is carried out ONCE and the client reads its answer; the second is never carried out (one text per connection; what comes after the text has been read is not read); no background error, no entry and no mark left" \
    [list [kv a5_during] [info exists ::a5_bound] $a $::a5_n [info exists ::a5_second] $::BG [entries] [marks]] \
    [list {1 1 1} 0 {first 1} 1 0 {} {} {0 0 0}]

  # ── A6: the event loop runs between the text's return and the close ──
  # (the text's one run leaves a write trace on the port's array that calls `update` when the
  # answer is stored; its client has closed its sending side by then: a reader that had its
  # file event back at that moment would be entered again there)
  proc ::a6_trace {a b c} { if {[string match res,* $b] && $::a6_n < 3} { update } }
  set ::a6_n 0 ; set ::BG {} ; unset -nocomplain ::a6_in ::a6_go ::a6_bound ::a6_during
  after 25 [list during a6 {list [client_closes $::a6_c] [port_served] $::a6_n}]
  set ::a6_c [client wait_halfclose "if {\[incr ::a6_n\] == 1} { set ::a6_in 1 ; set ::a6_t \[after 20000 {set ::a6_bound 1 ; set ::a6_go 1}\] ; vwait ::a6_go ; after cancel \$::a6_t ; trace add variable ::xschem_server_getdata write ::a6_trace }\nset ::a6_n"]
  set a [client_answer $::a6_c 40000]
  port_served ; catch {update}
  catch {trace remove variable ::xschem_server_getdata write ::a6_trace}
  check "A6-2387 THE EVENT LOOP RUNS WHEN THE ANSWER IS STORED (a write trace of the text's own on the port's array calls `update` there), the client's sending side closed: the text ran ONCE and the client reads that run's answer; no background error, no entry and no mark left" \
    [list [kv a6_during] [info exists ::a6_bound] $a $::a6_n $::BG [entries] [marks]] \
    [list {1 1 1} 0 1 1 {} {} {0 0 0}]
  foreach n [entries] { unset ::xschem_server_getdata($n) }

  # ── A7: a text that closes its own socket ──
  set ::a7_n 0 ; set ::BG {}
  set a [client_answer [client normal "incr ::a7_n\nclose \[string range \[lindex \[array names ::xschem_server_getdata line,*\] 0\] 5 end\]\nset ::a7_n"]]
  port_served ; catch {update}
  check "A7-2387 A TEXT THAT CLOSES ITS OWN SOCKET: carried out once, the client reads the end with no answer, and NOTHING is raised when xschem_getdata finds the socket gone (no background error); no entry and no mark left" \
    [list $a $::a7_n $::BG [entries] [marks]] [list {} 1 {} {} {0 0 0}]
  foreach n [entries] { unset ::xschem_server_getdata($n) }

  # ── S1: a text that waits for a simulator run in the foreground ──
  # One sheet of one resistor in the suite's own folder, and a stand-in simulator: a shell
  # script that ends when the file given to it is there (30 s at most). The text calls
  # `simulate`, which marks the window busy and waits for the stand-in, as the Simulate button
  # of a simulator that runs in the foreground does. While it waits the client closes its
  # sending side; then the suite lets the stand-in go.
  set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
  wfile [file join $S sheet.sch] "$head\nN 100 -100 200 -100 {lab=NETA}\nC {devices/res.sym} 100 -70 0 0 {name=RA value=1k}\nC {devices/lab_pin.sym} 100 -40 0 0 {name=p1 lab=GNDA}\nC {devices/lab_pin.sym} 200 -100 0 1 {name=p2 lab=NETA}\n"
  file mkdir [file join $S sim]
  xschem load [file join $S sheet.sch] ; catch {update}
  set ::netlist_dir [file join $S sim] ; set ::local_netlist_dir 0
  set ::SIM_GO [file join $S sim_go]
  wfile [file join $S standin.sh] "#!/bin/sh\ni=0\nwhile \[ ! -e \"\$1\" \] && \[ \$i -lt 300 \]; do sleep 0.1; i=\$((i+1)); done\necho simulated\n"
  catch {set_sim_defaults}
  set ::SIMD 0 ; catch {set ::SIMD $::sim(spice,default)}
  set ::sim(spice,default) $::SIMD
  set ::sim(spice,$::SIMD,name) standin
  set ::sim(spice,$::SIMD,fg) 1
  set ::sim(spice,$::SIMD,st) 0
  set ::sim(spice,$::SIMD,cmd) "sh [file join $S standin.sh] $::SIM_GO"
  proc sim_go {} { wfile $::SIM_GO go ; return go }
  proc hide_info {} { catch {if {[winfo exists .infotext]} { wm withdraw .infotext }} }
  set ::s1_n 0 ; set ::BG {} ; unset -nocomplain ::s1_in ::s1_go ::s1_during ::s1_rc
  after 25 [list during s1 {list [client_closes $::s1_c] [port_served] $::s1_n [xschem get semaphore] [sim_go]}]
  set ::s1_c [client wait_halfclose "if {\[incr ::s1_n\] <= $BOUND} { set ::s1_in 1 ; set ::s1_rc \[catch {simulate} r\] }\nlist ran \$::s1_n"]
  set a [client_answer $::s1_c 60000]
  port_served ; catch {update} ; hide_info
  check "S1-2387 A TEXT THAT WAITS FOR A SIMULATOR RUN IN THE FOREGROUND (a stand-in that ends when the suite lets it), its client's sending side closed meanwhile: the text ran ONCE and ONE run was under way in the wait; the client has the answer of that one run; no background error, no entry and no mark left, and the window is no longer busy" \
    [list [kv s1_during] $a $::s1_n [kv s1_rc] [xschem get semaphore] $::BG [entries] [marks]] \
    [list {1 1 1 1 go} {ran 1} 1 0 0 {} {} {0 0 0}]

  # ── B1: a text that does not wait ──
  set ::b1_n 0
  set a [client_answer [client normal "incr ::b1_n\nexpr {6*7}"]]
  check "B1-2387 A TEXT THAT DOES NOT WAIT, from a second process that reads the answer: carried out once, answered (control)" \
    [list $a $::b1_n [entries] [marks]] [list 42 1 {} {0 0 0}]

  # ── B3: a client that sends and waits for the answer without closing; the text waits by a timer of its own ──
  set ::b3_n 0 ; unset -nocomplain ::b3_go
  set a [client_answer [client normal "if {\[incr ::b3_n\] <= $BOUND} { after 200 {set ::b3_go 1} ; vwait ::b3_go }\nset ::b3_n"]]
  check "B3-2387 A CLIENT THAT SENDS AND WAITS FOR THE ANSWER WITHOUT CLOSING, its text waiting by a timer of its own: carried out once, answered (control)" \
    [list $a $::b3_n [entries] [marks]] [list 1 1 {} {0 0 0}]

  # ── B4: a client that closes its sending side AT ONCE (the shape of a client that sends and
  # then only reads), its text waiting by a timer of its own ──
  set ::b4_n 0 ; set ::BG {} ; unset -nocomplain ::b4_go
  set a [client_answer [client halfclose "if {\[incr ::b4_n\] <= $BOUND} { after 300 {set ::b4_go 1} ; vwait ::b4_go }\nset ::b4_n"]]
  port_served ; catch {update}
  check "B4-2387 A CLIENT THAT CLOSES ITS SENDING SIDE AT ONCE AND READS, its text waiting by a timer of its own: carried out once, and the answer is that one run's" \
    [list $a $::b4_n $::BG [entries] [marks]] [list 1 1 {} {} {0 0 0}]

  # ── P1: issue 2376's rule through it ──
  if {[llength [info procs switch_refused]] == 0} {
    say "skip: P1-2387 a switch that does not arrive in a text that waited (this tree has no rule of issue 2376)"
  } else {
    set ::p1_n 0 ; set ::BG {} ; unset -nocomplain ::p1_in ::p1_go ::p1_bound ::p1_during ::p1_after
    after 25 [list during p1 {list [client_closes $::p1_c] [port_served] $::p1_n}]
    set ::p1_c [client wait_halfclose "[waits p1]\nxschem new_schematic switch .x9.drw\nset ::p1_after carried_out"]
    set a [client_answer $::p1_c 40000]
    port_served ; catch {update}
    check "P1-2387 A SWITCH TO A WINDOW THAT IS NOT THERE, AFTER THE WAIT, IN THE TEXT OF A CLIENT THAT CLOSED ITS SENDING SIDE: the text is still the message under way, its switch gets the error's sentence as the answer, the command after it is not carried out, and the text ran once" \
      [list [kv p1_during] [info exists ::p1_bound] $a [info exists ::p1_after] $::p1_n $::BG [entries] [marks]] \
      [list {1 1 1} 0 "xschem new_schematic switch .x9.drw: the switch was not made, because no tab or window of that name is open. xschem windows lists the tabs and windows there are." 0 1 {} {} {0 0 0}]
  }

  # ── T1: a message in two pieces ──
  unset -nocomplain ::t1_first ::t1_second
  set c [client pieces "set ::t1_first one\nset ::t1_second two"]
  set in [wait_for {info exists ::t1_first}]
  port_served
  client_go $c
  set a [client_answer $c]
  port_served
  check "T1-2387 A LIMIT, AS BEFORE: a message that reaches the port in two pieces: the first piece is carried out and answered and the connection closed; the second piece is not carried out" \
    [list $in $a [info exists ::t1_second] [entries] [marks]] [list 1 one 0 {} {0 0 0}]
}

# ── B2: two clients at once (sockets of this process) ──
set ::b2a_n 0 ; set ::b2b_n 0 ; set ::BG {} ; unset -nocomplain ::b2a_in ::b2a_go ::b2a_bound ::b2a_during
after 25 [list during b2a {list [port_ask "incr ::b2b_n\nset ::b2b_n"] [info exists ::b2a_go] [llength [entries]] [marks]}]
set r1 [port_ask "[waits b2a]\nset ::b2a_n"]
check "B2-2387 TWO CLIENTS AT ONCE: the second one's text is taken in and answered while the first one's waits (its two entries of the port's array and its marks stand meanwhile), and the first goes on after its wait: each carried out once and answered; at the end no entry and no mark (control)" \
  [list [kv b2a_during] [info exists ::b2a_bound] $r1 $::b2a_n $::b2b_n $::BG [entries] [marks]] \
  [list [list 1 0 2 [list [expr {[llength [info procs client_text_in]] ? 1 : 0}] 1 1]] 0 1 1 1 {} {} {0 0 0}]

# ── L: the session log ──
if {$LOG eq {}} {
  say "skip: L1-2387 L2-2387 L3-2387 L4-2387 L5-2387 L6-2387 L7-2387 L8-2387 L9-2387 the session log's lines of the port's texts (no session log: run with --logdir)"
} else {
  # whole lines of the session log that are exactly this text
  proc logcount {text} {
    set n 0
    foreach l [split [rfile $::LOG] \n] { if {$l eq $text} { incr n } }
    return $n
  }
  proc loglines {} { return [split [string trimright [rfile $::LOG] \n] \n] }
  # 1 where the log holds both lines and the first stands before the second
  proc logorder {first second} {
    set l [loglines] ; set i [lsearch -exact $l $first] ; set j [lsearch -exact $l $second]
    return [expr {$i >= 0 && $j > $i}]
  }
  set c0 [list [logcount {expr {2387*3}}] [logcount {# failed: nonexistent_2387_zz}] [logcount {nonexistent_2387_zz}]]
  set r1 [port_ask {expr {2387*3}}]
  port_ask {nonexistent_2387_zz}
  check "L1-2387 THE SESSION LOG, AS BEFORE: a text that succeeded is one live line more, a text that failed one comment line more (`# failed:`) and no live line (control)" \
    [list $r1 [expr {[logcount {expr {2387*3}}] - [lindex $c0 0]}] [expr {[logcount {# failed: nonexistent_2387_zz}] - [lindex $c0 1]}] [logcount {nonexistent_2387_zz}]] \
    [list 7161 1 1 0]
  # L2 is a control: the log held the text once also where it was carried out again and again
  if {$TCLSH eq {}} {
    say "skip: L2-2387 the session log's line of a text whose client closed its sending side while it waited (no tclsh was found to run the client)"
  } else {
    check "L2-2387 THE SESSION LOG HOLDS THE TEXT OF B4 ONCE (its last line, whole; a control: the log held it once also where the text was carried out again and again)" \
      [logcount {set ::b4_n}] 1
  }

  # The log's flag ("a line was written" is ONE flag for the program): a text that waits, and
  # what is carried out in its wait. The clients are sockets of this process. `lrow` clears a
  # row's variables; the waiting text's last line is `set ::<tag>_end 1`.
  proc lrow {tag} {
    set ::${tag}_n 0 ; set ::BG {}
    unset -nocomplain ::${tag}_in ::${tag}_go ::${tag}_bound ::${tag}_during ::${tag}_end ::${tag}_other
  }
  # L3: nothing else in the wait, the client reads
  lrow l3
  after 25 [list during l3 {list nothing}]
  set a [port_ask "[waits l3]\nset ::l3_end 1"]
  check "L3-2387 THE LOG OF A TEXT THAT WAITED, NOTHING ELSE IN ITS WAIT, its client reading: its own line once (control)" \
    [list [kv l3_during] [info exists ::l3_bound] $a $::l3_n [logcount {set ::l3_end 1}] $::BG] [list nothing 0 1 1 1 {}]
  # L4: another connection's text is carried out in the wait
  lrow l4
  after 25 [list during l4 {port_ask "set ::l4_other 1"}]
  set a [port_ask "[waits l4]\nset ::l4_end 1"]
  check "L4-2387 ANOTHER CONNECTION'S TEXT IS CARRIED OUT IN THE WAIT OF A TEXT: the log holds the other text's line once AND the waiting text's own line once, in the order in which the two ended (the other one first)" \
    [list [kv l4_during] [info exists ::l4_bound] $a $::l4_n [logcount {set ::l4_other 1}] [logcount {set ::l4_end 1}] [logorder {set ::l4_other 1} {set ::l4_end 1}] $::BG] \
    [list 1 0 1 1 1 1 1 {}]
  # L5: the same, the waiting text's client has closed whole
  lrow l5
  after 25 [list during l5 {list [catch {close $::l5_c}] [port_ask "set ::l5_other 1"]}]
  set ::l5_c [port_send "[waits l5]\nset ::l5_end 1"]
  set ended [wait_for {info exists ::l5_end} 40000]
  port_served ; catch {update}
  check "L5-2387 THE SAME WITH THE WAITING TEXT'S CLIENT GONE (it closed its socket in the wait): the text ran once, and the log holds its own line once and the other text's once" \
    [list [kv l5_during] $ended [info exists ::l5_bound] $::l5_n [logcount {set ::l5_other 1}] [logcount {set ::l5_end 1}] $::BG [entries]] \
    [list {0 1} 1 0 1 1 1 {} {}]
  # L6: the client has closed whole, nothing else in the wait
  lrow l6
  after 25 [list during l6 {list [catch {close $::l6_c}] [t_wait 100]}]
  set ::l6_c [port_send "[waits l6]\nset ::l6_end 1"]
  set ended [wait_for {info exists ::l6_end} 40000]
  port_served ; catch {update}
  check "L6-2387 THE WAITING TEXT'S CLIENT GONE, NOTHING ELSE IN THE WAIT: the text ran once and the log holds its own line once (control)" \
    [list [kv l6_during] $ended [info exists ::l6_bound] $::l6_n [logcount {set ::l6_end 1}] $::BG [entries]] \
    [list {0 {}} 1 0 1 1 {} {}]
  # L7: the text's first command writes its own line, then the text waits; a connection that
  # sends nothing comes and goes in the wait (xschem_getdata is entered for it with an empty text)
  proc ::l7_note {a b c} { if {[string match addr,* $b]} { incr ::l7_accepts } }
  lrow l7 ; set ::l7_accepts 0 ; set snap $::cadsnap
  set c0 [logcount {xschem set cadsnap 17}]
  trace add variable ::xschem_server_getdata write ::l7_note
  after 25 [list during l7 {
    set a0 $::l7_accepts
    set c [socket 127.0.0.1 $::PORT] ; close $c
    wait_for [list expr "\$::l7_accepts > $a0 && \[llength \[entries\]\] == 2"]
  }]
  set a [port_ask "xschem set cadsnap 17\n[waits l7]"]
  trace remove variable ::xschem_server_getdata write ::l7_note
  set raw 0 ; foreach l [loglines] { if {[string match {if \{\[incr ::l7_n\]*} $l]} { incr raw } }
  check "L7-2387 A TEXT WHOSE FIRST COMMAND WRITES ITS OWN LINE AND WHICH THEN WAITS, a connection that sends nothing coming and going in the wait: the command's line is in the log ONCE, and the text is not written a second time after it" \
    [list [kv l7_during] [info exists ::l7_bound] $::l7_n [expr {[logcount {xschem set cadsnap 17}] - $c0}] $raw $::BG] \
    [list 1 0 1 1 0 {}]
  xschem set cadsnap $snap
  # L8: the log given again. The lines this row adds to the log (a text that waits, another
  # connection's text in its wait) are given to a child xschem, where the text does not wait
  # (it waits only where ::l8_live is there): each text acts once there too.
  lrow l8 ; set ::l8_live 1 ; set ::l8_acts 0 ; set ::l8_other 0
  set n0 [llength [loglines]]
  after 25 [list during l8 {port_ask "incr ::l8_other"}]
  set a [port_ask "if {\[info exists ::l8_live\]} { [waits l8] }\nincr ::l8_acts"]
  set slice [file join $S l8_lines.log] ; set res [file join $S l8_child.txt]
  wfile $slice "[join [lrange [loglines] $n0 end] \n]\n"
  wfile [file join $S l8_child.tcl] "set ::autosave_backup 0\nset rc \[catch {replay_action_log_run {$slice}} r\]\nset f \[open {$res} w\]\nputs \$f \[list \$rc \[expr {\[info exists ::l8_acts\] ? \$::l8_acts : {unset}}\] \[expr {\[info exists ::l8_other\] ? \$::l8_other : {unset}}\]\]\nclose \$f\nexit 0\n"
  catch {exec timeout 120 [info nameofexecutable] --nogui --pipe -q --nolog --script [file join $S l8_child.tcl] < /dev/null > [file join $S l8_child.out] 2> [file join $S l8_child.err]}
  check "L8-2387 THE LOG GIVEN AGAIN: the lines the log gained from a text that waited and from another connection's text in its wait, given to a child xschem (`replay_action_log_run`): the text that waited acts ONCE there and the other text once, as in the session" \
    [list [kv l8_during] $a $::l8_acts $::l8_other [string trim [rfile $res]]] [list 1 1 1 1 {0 1 1}]
  # L9: three texts, each carried out in the wait of the one before (three connections). The
  # first waits; a second is carried out in that wait and waits too; a third is carried out
  # in the second's wait and notes how many texts are under way. They end in the order
  # third, second, first.
  lrow l9a ; lrow l9b ; unset -nocomplain ::l9_c ::l9_depth
  set t3 "set ::l9_depth \$::script_text_depth\nset ::l9_c 1"
  after 25 [list during l9a [list port_ask "[waits l9b]\nset ::l9b_end 1"]]
  after 25 [list during l9b [list port_ask $t3]]
  set a [port_ask "[waits l9a]\nset ::l9a_end 1"]
  check "L9-2387 THREE TEXTS, EACH CARRIED OUT IN THE WAIT OF THE ONE BEFORE: the log holds each text's own line ONCE (the middle one's too), in the order in which they ended (the third, the second, the first)" \
    [list [kv l9b_during] [kv l9a_during] [info exists ::l9a_bound] [info exists ::l9b_bound] $a [kv l9_depth] \
          [list [logcount {set ::l9_c 1}] [logcount {set ::l9b_end 1}] [logcount {set ::l9a_end 1}]] \
          [list [logorder {set ::l9_c 1} {set ::l9b_end 1}] [logorder {set ::l9b_end 1} {set ::l9a_end 1}]] $::BG] \
    [list 1 1 0 0 1 3 {1 1 1} {1 1} {}]
}

t_finish
