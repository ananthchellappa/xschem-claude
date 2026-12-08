## test_ase_stopped_run_and_exit_1964.tcl -- issue 1964: a single run stopped by hand
## reads stopped; xschem ends the simulator of a running point when it ends.
##
## Run:  tests/headless/run_suites.sh [--nogui] test_ase_stopped_run_and_exit_1964
##
## WHAT THE USER MET (issue 1946, Open 15, 6 and 11).
##  1. An ordinary run stopped with Simulation > `Stop` read `Status: Error` on red,
##     its log closed `=== exit 1 after ... s ===` and the Command window quoted a
##     "first error line" of the simulator that had been ended.
##  2. When xschem ended while a point of a campaign was being simulated, by a road
##     that asks nothing (a script's `xschem exit ... force`, a kill), the point's
##     simulator was left running after it.
##
## THE USER'S CHOICES (7 December 2026).
##  1. "A run you stopped reads stopped, as a campaign's point now does. No red
##     `Error`, no "first error line", and the log's last line says `stopped`."
##  2. "xschem ends the simulator of a running point when it ends itself. Where it
##     still can: not after a hard kill."
##
## Rows P need no window (both arms): the stopped run's log on disk and what the
## Command window is told. Rows L read the list of what ends with xschem. Rows X start
## a second xschem without a display (both arms), end it during a point and read what
## it left: the simulator's process, the point's log, the index file, and a process
## that xschem did not start. Rows W press the session window's menu; they need a
## display. The simulator is a stand-in script; every wait is a poll with a bound.

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc t_finish {} {
  global fail npass
  if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
    exit 0
  }
  puts "RESULT: $fail FAILED ($npass passed)"
  exit 1
}

set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
## the second xschem of rows X runs this file too: `T1964_CHILD` says which road ends
## it and `T1964_DIR` is its folder (inside the first one's scratch folder)
set CHILD {}
if {[info exists ::env(T1964_CHILD)]} { set CHILD $::env(T1964_CHILD) }
if {$CHILD eq {}} {
  set scratch [test_scratch stoprun1964]
} else {
  set scratch $::env(T1964_DIR)
}
catch {test_sim_registry_isolate}
set ::autosave_backup 0
set no_recent_files 1

proc t_ans {args} {
  if {[catch {uplevel #0 $args} r]} { return "RAISED:$r" }
  return $r
}
proc t_wr {path text {perm 0644}} {
  set f [::open $path w] ; puts -nonewline $f $text ; ::close $f
  file attributes $path -permissions $perm
  return $path
}
proc t_rd {path} {
  if {![file isfile $path]} { return NOFILE }
  set f [::open $path r] ; set t [read $f] ; ::close $f
  return $t
}
## wait, with a bound, until `script` answers true (no fixed sleep is a deadline)
proc t_until {script {ms 20000}} {
  set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < $ms} {
    if {![catch {uplevel #0 $script} r] && $r} { return 1 }
    after 20 ; catch {update}
  }
  return 0
}
## 1 while process `pid` is there
proc t_alive {pid} {
  if {![string is integer -strict $pid]} { return 0 }
  return [expr {[catch {exec kill -0 $pid}] ? 0 : 1}]
}

## 1 while process `pid` runs (a process that has ended and is not yet collected by
## its parent does not count as running)
proc t_running {pid} {
  if {![string is integer -strict $pid]} { return 0 }
  if {[catch {exec ps -o state= -p $pid} stt]} { return 0 }
  set stt [string trim $stt]
  return [expr {$stt ne {} && ![string match *Z* $stt]}]
}

if {[catch {

## ── THE STAND-IN SIMULATOR ─────────────────────────────────────────────────────
## It writes its process id into the file `simpid` and says its one line BEFORE it
## counts its deck in the tally: a row that has seen the count reads this run's id,
## and a held run writes nothing more to its output (a run that writes after xschem
## has gone is ended by the broken pipe, not by what these rows measure: a first cut
## of a row about an ordinary run failed twice on a loaded machine for that). The line is one a simulator says
## when it stops over an error, and then lasts for as long as the file `hold` is
## there (two minutes at most): a row ends it, or sees that it is still there. Of
## a campaign's points only the second is held; the others end at once. It
## never starts a process that could outlive it by more than a tenth of a second.
## With the file `failnow` it ends at once with exit code 1. A run that ends well
## writes the canned results file where the deck's `write` line says.
set BIN [file join $scratch bin]
file mkdir $BIN
set RAW "Title: stand-in\nDate: Sat Sep 13 00:00:00  2026\nPlotname: Operating Point\nFlags: real\nNo. Variables: 1\nNo. Points: 1\nVariables:\n\t0\tv(a)\tvoltage\nValues:\n 0\t1.000000e+00\n"
set RAWF [t_wr [file join $scratch stub.raw] $RAW]
set TALLY [file join $scratch tally.txt]
set HOLD [file join $scratch hold]
set SIMPID [file join $scratch simpid]
set FAILNOW [file join $scratch failnow]
set STUB {#!/bin/sh
deck=
for a in "$@"; do
  if [ -f "$a" ]; then deck="$a"; fi
done
[ -z "$deck" ] && exit 0
case "$deck" in *bench_ase.spice) ;; *) exit 0 ;; esac
echo $$ > @SIMPID@
out=`grep -E '^[ 	]*write[ 	]' "$deck" | head -1 | sed -e 's/^[ 	]*write[ 	][ 	]*//' -e 's/[ 	]*$//'`
holdit=1
case "$deck" in *shard-*) case "$deck" in *shard-0002/*) ;; *) holdit=0 ;; esac ;; esac
if [ $holdit = 1 ] && [ ! -f @FAILNOW@ ]; then echo "Error: vector q1 not found"; fi
echo "$deck" >> @TALLY@
if [ -f @FAILNOW@ ]; then echo "Error: no such model"; exit 1; fi
if [ $holdit = 1 ]; then
  n=0
  while [ -f @HOLD@ ] && [ $n -lt 1200 ]; do sleep 0.1; n=`expr $n + 1`; done
fi
if [ -n "$out" ]; then cat @RAW@ > "$out"; fi
echo STOP1964-STUB-RAN
exit 0
}
t_wr [file join $BIN stopsim] \
  [string map [list @RAW@ $RAWF @TALLY@ $TALLY @HOLD@ $HOLD @SIMPID@ $SIMPID @FAILNOW@ $FAILNOW] $STUB] 0755
catch {ase::sim_register stop1964 [file join $BIN stopsim]}
catch {ase::sim_select stop1964}
proc t_decks {} {
  global TALLY
  if {![file isfile $TALLY]} { return 0 }
  return [llength [split [string trim [t_rd $TALLY]] "\n"]]
}
proc t_simpid {} { return [string trim [t_rd $::SIMPID]] }

## ── THE BENCH ──────────────────────────────────────────────────────────────────
set GSCH {v {xschem version=3.4.8 file_version=1.3}
G {}
K {}
V {}
S {}
E {}
N 400 -300 500 -300 {lab=A}
C {devices/vsource} 600 -300 0 0 {name=V1 value=1}
C {devices/gnd} 510 -270 0 0 {name=GND1 lab=GND}
C {devices/lab_wire} 450 -330 0 0 {name=lA lab=A}
}
file mkdir [file join $scratch glib bench schematic]
t_wr [file join $scratch glib bench schematic bench.sch] $GSCH
set f [::open [file join $scratch library.defs] w]
puts $f "DEFINE glib [file join $scratch glib]"
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
::close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set SHARED [file join $scratch shared]
file mkdir $SHARED
set ::netlist_dir $SHARED

library_new_view glib bench ngspice_state1 ngspice_state1
set gpath [xschem cellview_path glib/bench ngspice_state1]
if {$gpath eq {}} { error "fixture: state view did not resolve" }
set gkey [ase::session_key glib bench ngspice_state1]
ase::session_open $gkey [file normalize $gpath]
proc t_bench {rundir {vals {}}} {
  global gkey
  set st [ase::session_state $gkey]
  dict set st rundir $rundir
  dict set st analyses {{type op enabled 1}}
  dict set st sim_entry {name stop1964}
  if {[llength $vals]} {
    dict set st sweep [dict create enabled 1 axes [list [list kind var name rload values $vals]]]
  } else {
    dict set st sweep {}
  }
  ase::session_update $gkey $st
  return $st
}
set NL "* bench\nv1 a 0 1\nr1 a 0 1k\n.end\n"
proc t_newdir {name} {
  global scratch
  set d [file join $scratch $name]
  file delete -force $d ; file mkdir $d
  return $d
}
## the last line of a log ON DISK, its seconds left out
proc t_foot {path} {
  set t [string trimright [t_rd $path] "\n"]
  set l [lindex [split $t "\n"] end]
  regsub {after [0-9.]+ s} $l {after T s} l
  return $l
}
## everything the Command window is told, while `script` runs
proc t_echo_on {} {
  set ::t_echo {}
  rename ::ase::echo ::ase::t_echo_real
  proc ::ase::echo {args} { lappend ::t_echo [lindex $args 0] ; catch {uplevel 1 [linsert $args 0 ::ase::t_echo_real]} ; return }
}
proc t_echo_off {} { rename ::ase::echo {} ; rename ::ase::t_echo_real ::ase::echo }
## of what was told: the lines about an error line, a failure, a stop or the end of
## the run, the run directory as <RUN>
proc t_said {rundir} {
  set o {}
  foreach l $::t_echo {
    if {[string match {*first error line*} $l] || [string match {*fail*} $l] || [string match {*stopped*} $l]
        || [string match {ase: simulation finished*} $l] || [string match {*no simulation running*} $l]} {
      lappend o [string map [list $rundir <RUN>] $l]
    }
  }
  return $o
}

## ══ THE SECOND XSCHEM OF ROWS X ════════════════════════════════════════════════
## It runs a campaign of three points and ends while the simulator of the second
## point is there, by the road named (`sigterm`, `sighup`, `stale`: the first xschem
## sends the signal).
if {$CHILD ne {}} {
  t_wr [file join $scratch xschempid] [pid]
  set CR [file join $scratch run]
  file mkdir $CR
  t_wr $HOLD held
  proc ::t_end {} {
    global CHILD scratch
    set go 0
    set u {}
    catch {set u [ase::campaign_under_way]}
    set go [expr {$u ne {} && [dict get $u at] == 1 && [dict get $u sim] && [t_decks] >= 2}]
    if {!$go} { after 30 ::t_end ; return }
    if {$CHILD eq {stale}} {
      ## a number of a process this xschem did not start is put on the list, beside
      ## the simulator's (on code that cannot read the list: alone)
      set cur {}
      catch {set cur [xschem get exit_kill_pids]}
      catch {xschem set exit_kill_pids [concat $cur $::env(T1964_PLANT)]}
    }
    t_wr [file join $scratch atpoint] [t_simpid]
    switch -- $CHILD {
      force   { xschem exit closewindow force }
      tclexit { exit 0 }
      default { }
    }
  }
  after 30 ::t_end
  set st [t_bench $CR {1 2 3}]
  ase::campaign_run ngspice $st $NL
  exit 7
}

## the second xschem, started without a display; answers when it has ended (or its
## bound has): {ended 0|1, the simulator's process id it noted, its own process id}
proc t_child {road name} {
  global scratch
  set d [t_newdir $name]
  set ::env(T1964_CHILD) $road
  set ::env(T1964_DIR) $d
  set rc [catch {exec timeout 90 [info nameofexecutable] --nogui --pipe -q --nolog \
                   --script [info script] > [file join $d out.txt] 2>@1 &} pids]
  unset ::env(T1964_CHILD) ; unset ::env(T1964_DIR)
  if {$rc} { return [list RAISED:$pids] }
  return $d
}
proc t_child_at {d {ms 60000}} {
  return [t_until [list file isfile [file join $d atpoint]] $ms]
}
proc t_child_gone {d {ms 20000}} {
  set p [string trim [t_rd [file join $d xschempid]]]
  return [t_until [list expr "!\[t_alive $p\]"] $ms]
}
proc t_child_cols {d} {
  set o {}
  foreach l [split [string trimright [t_rd [file join $d run campaign index.tsv]] "\n"] "\n"] {
    if {[string index $l 0] eq {#}} { if {[string match {*stopped*} $l]} { lappend o $l } ; continue }
    set c [split $l "\t"]
    if {[lindex $c 0] eq {shard}} { continue }
    lappend o [list [lindex $c 0] [lindex $c 2]]
  }
  return $o
}

## ── P: A SINGLE RUN THAT Simulation > Stop ENDS (no window) ────────────────────
## P1: the run is started, Stop is pressed while its simulator is there.
set R1 [t_newdir p1]
set st [t_bench $R1]
t_wr [file join $R1 bench.spice] $NL
t_wr $HOLD held ; catch {file delete $TALLY} ; catch {file delete $SIMPID}
t_echo_on
set id1 [t_ans ase::run_deck $st [file join $R1 bench.spice]]
set p1live [t_until {expr {[t_decks] >= 1 && [t_simpid] ne {NOFILE}}} 30000]
set p1pid [t_simpid]
set p1list [t_ans xschem get exit_kill_pids]
catch {ase::ui::do_stop $gkey}
set p1done [t_until [list expr "!\[info exists ::execute(pipe,$id1)\]"] 30000]
t_echo_off
set LOG1 [file join $R1 bench_ase.log]
check "P1 an ordinary run stopped with Simulation > Stop: its simulator is ended and its\
 log on disk closes with 'stopped', not with an exit code" \
  [list $p1live $p1done [t_alive $p1pid] [t_foot $LOG1]] {1 1 0 {=== stopped after T s ===}}
check "P1b the Command window is told what the stop cost, that the simulation was stopped and where the log is;\
 no 'first error line' of the simulator that was ended is quoted and nothing says it failed" \
  [t_said $R1] [list "ase: simulation stopped — nothing of this run was written." \
                     "ase: simulation stopped, log: <RUN>/bench_ase.log"]
## P2: after a restart nothing in memory says that the run was stopped: the log's
## own last line must not read as a failed run's.
catch {ase::session_setattr $gkey stopped 0}
check "L0 an ordinary run (no campaign) is not on the list of what ends with xschem: the\
 list is empty while it runs (this issue does not touch what becomes of an ordinary run)" \
  $p1list {}
check "P2 with nothing kept in memory (as after a restart) the stopped run's log does not\
 read as a failed run's: the two readers of the footer give no exit code" \
  [list [t_ans ase::run_failed $gkey] [t_ans ase::saved_log_exit $LOG1]] {{} {}}

## P3: A RUN THAT FAILED BY ITSELF, and Stop pressed after it: still failed.
set R3 [t_newdir p3]
set st [t_bench $R3]
t_wr [file join $R3 bench.spice] $NL
t_wr $FAILNOW 1 ; catch {file delete $HOLD} ; catch {file delete $TALLY}
t_echo_on
set id3 [t_ans ase::run_deck $st [file join $R3 bench.spice]]
set p3done [t_until [list expr "!\[info exists ::execute(pipe,$id3)\]"] 30000]
catch {ase::ui::do_stop $gkey}
t_echo_off
catch {file delete $FAILNOW}
check "P3 a run that failed by itself, and Stop pressed after it had ended: it still reads\
 failed (its log keeps the exit code, the simulator's first error line is quoted) and Stop\
 says that nothing is running" \
  [list $p3done [t_foot [file join $R3 bench_ase.log]] [t_said $R3]] \
  [list 1 {=== exit 1 after T s ===} \
        [list "ase: the simulator's first error line: Error: no such model" \
              "ase: simulation finished (exit 1), log: <RUN>/bench_ase.log" \
              "ase: no simulation running for this session"]]

## P4: THE RUN ENDS WELL AT THE MOMENT OF THE STOP (the run was named as stopped and
## its simulator then ended by itself with exit code 0): a finished run. And the run
## after it, into the same folder, is not taken for a stopped one.
set R4 [t_newdir p4]
set st [t_bench $R4]
t_wr [file join $R4 bench.spice] $NL
t_wr $HOLD held ; catch {file delete $TALLY} ; catch {file delete $SIMPID}
t_echo_on
set id4 [t_ans ase::run_deck $st [file join $R4 bench.spice]]
t_until {expr {[t_decks] >= 1 && [t_simpid] ne {NOFILE}}} 30000
set p4mark [t_ans ase::run_stop_mark $id4]
catch {file delete $HOLD}
set p4done [t_until [list expr "!\[info exists ::execute(pipe,$id4)\]"] 30000]
set p4foot [t_foot [file join $R4 bench_ase.log]]
t_wr $FAILNOW 1
set id4b [t_ans ase::run_deck $st [file join $R4 bench.spice]]
t_until [list expr "!\[info exists ::execute(pipe,$id4b)\]"] 30000
t_echo_off
catch {file delete $FAILNOW}
check "P4 a run that ends well just as it is stopped reads as a finished run (exit code 0),\
 and the next run into the same folder, which fails, reads failed and not stopped" \
  [list $p4mark $p4done $p4foot [t_foot [file join $R4 bench_ase.log]]] \
  {1 1 {=== exit 0 after T s ===} {=== exit 1 after T s ===}}

## P5 (the second reading): THE RUN HAD ALREADY FAILED WHEN Stop LANDED, and xschem
## had not read its end yet. No event is read here until the simulator has ended by
## itself; then Stop. What the process's own end says decides: a failed run.
set R5 [t_newdir p5]
set st [t_bench $R5]
t_wr [file join $R5 bench.spice] $NL
t_wr $FAILNOW 1 ; catch {file delete $HOLD} ; catch {file delete $TALLY} ; catch {file delete $SIMPID}
t_echo_on
set id5 [t_ans ase::run_deck $st [file join $R5 bench.spice]]
set t0 [clock milliseconds] ; set p5z 0
while {[clock milliseconds] - $t0 < 30000} {
  set sp [lindex [pid $::execute(pipe,$id5)] end]
  if {![catch {exec ps -o state= -p $sp} stt] && [string match *Z* $stt]} { set p5z 1 ; break }
  after 20
}
set p5unread [info exists ::execute(pipe,$id5)]
catch {ase::ui::do_stop $gkey}
set p5done [t_until [list expr "!\[info exists ::execute(pipe,$id5)\]"] 30000]
t_echo_off
catch {file delete $FAILNOW}
check "P5 a run that had failed by itself when Stop was pressed, its end not yet read by\
 xschem: it reads failed (the log keeps the exit code, the simulator's first error line is\
 quoted, the line says finished with exit 1), not stopped" \
  [list $p5z $p5unread $p5done [t_foot [file join $R5 bench_ase.log]] \
        [lsearch -all -inline -glob [t_said $R5] {*first error line*}] \
        [lsearch -all -inline -glob [t_said $R5] {ase: simulation *, log: *}]] \
  [list 1 1 1 {=== exit 1 after T s ===} \
        [list "ase: the simulator's first error line: Error: no such model"] \
        [list "ase: simulation finished (exit 1), log: <RUN>/bench_ase.log"]]

## ── L: THE LIST OF WHAT ENDS WITH XSCHEM ───────────────────────────────────────
## L1 (the second reading, its HIGH finding): a number must leave the list when its
## simulator's end is READ, not when the campaign's wait returns. A wait is opened
## above the campaign's while the second point is simulated (as a dialog left up
## does); the simulator then ends by itself; the list is read before that wait is
## closed.
set RL [t_newdir l1]
set st [t_bench $RL {1 2 3}]
t_wr $HOLD held ; catch {file delete $TALLY} ; catch {file delete $SIMPID}
set ::l1 {}
proc ::t_l1 {t0} {
  set u {}
  catch {set u [ase::campaign_under_way]}
  if {$u ne {} && [dict get $u at] == 1 && [dict get $u sim] && [t_decks] >= 2} {
    set a [t_ans xschem get exit_kill_pids]
    set spid [t_simpid]
    catch {file delete $::HOLD}
    ## the wait above the campaign's: its own wait cannot return before this one does
    set ended [t_until {set u [ase::campaign_under_way] ; expr {$u eq {} || ![dict get $u sim]}} 30000]
    set ::l1 [list [expr {$a eq $spid}] $ended [t_ans xschem get exit_kill_pids]]
    return
  }
  if {[clock milliseconds] - $t0 < 60000} { after 30 [list ::t_l1 $t0] } else { set ::l1 NO-POINT ; catch {file delete $::HOLD} }
}
after 30 [list ::t_l1 [clock milliseconds]]
set rl [t_ans ase::campaign_run ngspice $st $NL]
check "L1 while a point is simulated the list holds that simulator's number and no other;\
 once its end has been read, with a wait still open above the campaign's, the list is empty;\
 and it is empty after the campaign" \
  [list $::l1 [expr {[dict exists $rl ran] ? [dict get $rl ran] : {NONE}}] [t_ans xschem get exit_kill_pids]] \
  [list {1 1 {}} 3 {}]

## ── X: XSCHEM ENDS WHILE A POINT IS BEING SIMULATED ────────────────────────────
foreach {road row what} {
  force   X1 {a script's `xschem exit closewindow force`}
  tclexit X2 {a script's `exit`}
} {
  set d [t_child $road x_$road]
  set at [t_child_at $d]
  set gone [t_child_gone $d]
  set spid [string trim [t_rd [file join $d atpoint]]]
  ## the simulator is given a moment to go; the file that holds it is still there,
  ## so a simulator that is left goes on (and is ended below, by taking the file)
  set simgone [t_until [list expr "!\[t_alive $spid\]"] 8000]
  set held [file isfile [file join $d hold]]
  catch {file delete [file join $d hold]}
  check "$row xschem ends by $what while the second of three points is simulated: xschem\
 ends without waiting for the simulator, and the simulator of that point is ended with it" \
    [list $at $gone $held $simgone] {1 1 1 1}
  check "${row}b what is left on disk: the point's log closes with 'stopped', and the index\
 file keeps the first point's row and names the second as stopped while it ran" \
    [list [t_foot [file join $d run campaign shard-0002 bench_ase.log]] [t_child_cols $d]] \
    [list {=== stopped after T s ===} \
          [list "# stopped while it ran (shown as not run): shard-0002" {shard-0001 0} {shard-0002 -} {shard-0003 -}]]
  t_until [list expr "!\[t_alive $spid\]"] 5000
}
## X3, X5: A SIGNAL THAT ENDS XSCHEM (`kill <pid>`; a hang-up, as when the terminal
## it was started from is closed). Not `kill -9`.
foreach {road row sig what} {
  sigterm X3 TERM {a signal (`kill <pid>`)}
  sighup  X5 HUP  {a hang-up (`kill -HUP <pid>`, as when its terminal is closed)}
} {
  set d [t_child $road x_$road]
  set at [t_child_at $d]
  set xpid [string trim [t_rd [file join $d xschempid]]]
  set spid [string trim [t_rd [file join $d atpoint]]]
  if {$at} { catch {exec kill -$sig $xpid} }
  set gone [t_child_gone $d]
  set simgone [t_until [list expr "!\[t_alive $spid\]"] 8000]
  set held [file isfile [file join $d hold]]
  catch {file delete [file join $d hold]}
  check "$row xschem is ended by $what while the second of three points is simulated: the\
 simulator of that point is ended with it" \
    [list $at $gone $held $simgone] {1 1 1 1}
  t_until [list expr "!\[t_alive $spid\]"] 5000
}
## X6 (the second reading, its HIGH finding): NOTHING IS SIGNALLED THAT THIS XSCHEM
## DID NOT START. A process of this suite's own (not a child of the second xschem) is
## running; its number is put on the second xschem's list beside the simulator's;
## `kill <pid>` of the second xschem. The simulator is ended, the other process is not.
set plant [lindex [exec sleep 120 &] 0]
set ::env(T1964_PLANT) $plant
set d [t_child stale x_stale]
unset ::env(T1964_PLANT)
set at [t_child_at $d]
set xpid [string trim [t_rd [file join $d xschempid]]]
set spid [string trim [t_rd [file join $d atpoint]]]
set plantwas [t_running $plant]
if {$at} { catch {exec kill $xpid} }
set gone [t_child_gone $d]
set simgone [t_until [list expr "!\[t_alive $spid\]"] 8000]
catch {file delete [file join $d hold]}
set plantstays [t_running $plant]
catch {exec kill $plant}
check "X6 a process that xschem did not start, its number on xschem's list of what ends\
 with it: after `kill <pid>` of xschem during a point the point's simulator is ended and\
 that other process is still running" \
  [list $at $plantwas $gone $simgone $plantstays] {1 1 1 1 1}
t_until [list expr "!\[t_alive $spid\]"] 5000

## ── W: THE SESSION WINDOW ──────────────────────────────────────────────────────
if {![info exists ::has_x] || [info commands winfo] eq {}} {
  puts "skip: W1 W2 W3 W4 the session window's status word, its colour and the Simulation Log after Simulation > Stop (no DISPLAY)"
} else {
  set GRUN [t_newdir grun]
  t_bench $GRUN
  ase::open_state glib bench ngspice_state1
  update
  set gtop [ase::ui::window_for $gkey]
  if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
  proc t_menu {top label} {
    set m $top.mb.sim
    $m invoke [$m index $label]
  }
  proc t_status {top} {
    update idletasks
    set bg [$top.status.stat cget -background]
    set c other
    if {$bg eq {red}} { set c red } elseif {$bg eq {Green}} { set c green } \
    elseif {$bg eq {orange}} { set c orange } elseif {$bg eq $::ase::ui::idlebg($::gkey)} { set c panel }
    return [list [$top.status.stat cget -text] $c [ase::ui::status_why_text $::gkey]]
  }
  proc t_loglast {} {
    set t [ase::ui::log_widget $::gkey]
    if {$t eq {}} { return NO-LOG-WINDOW }
    return [lindex [split [string trimright [$t get 1.0 end] "\n"] "\n"] end]
  }
  ## W1: Netlist and Run, then Simulation > Stop while the simulator is there.
  t_wr $HOLD held ; catch {file delete $TALLY} ; catch {file delete $SIMPID}
  t_echo_on
  t_menu $gtop [ase::ui::lbl_netlist_and_run]
  set w1live [t_until {expr {[ase::ui::run_busy $::gkey] ne {} && [t_simpid] ne {NOFILE}}} 60000]
  set w1run [lrange [t_status $gtop] 0 1]
  t_menu $gtop [ase::ui::lbl_stop]
  set w1done [t_until {expr {[ase::ui::run_busy $::gkey] eq {} && [$::gtop.status.stat cget -text] ne {Status: Running}}} 60000]
  t_echo_off
  check "W1 Netlist and Run, then Simulation > Stop: while it runs the window reads Running on\
 orange; after the Stop it reads `Status: Stopped` on the panel's own colour (not `Error` on\
 red) with no line over the status bar" \
    [list $w1live $w1run $w1done [t_status $gtop]] \
    [list 1 {{Status: Running} orange} 1 {{Status: Stopped} panel {}}]
  check "W1b the Simulation Log's last line says that the run was stopped, the log on disk\
 closes with 'stopped', and the Command window quotes no first error line and no failure" \
    [list [t_loglast] [t_foot [file join $GRUN bench_ase.log]] [t_said $GRUN]] \
    [list {=== stopped: this run was ended with Simulation > Stop ===} {=== stopped after T s ===} \
          [list "ase: simulation stopped — nothing of this run was written." \
                "ase: simulation stopped, log: <RUN>/bench_ase.log"]]
  ## W2: Stop a second time: nothing runs, and the word stays.
  t_echo_on
  t_menu $gtop [ase::ui::lbl_stop]
  update
  t_echo_off
  check "W2 Simulation > Stop a second time: it says that nothing is running, and the window\
 goes on reading `Status: Stopped`" \
    [list [t_said $GRUN] [lrange [t_status $gtop] 0 1]] \
    [list [list "ase: no simulation running for this session"] {{Status: Stopped} panel}]
  ## W3: THE NEIGHBOURS. The next run ends well: Ready on green. A run that fails:
  ## Error on red, as before.
  catch {file delete $HOLD}
  t_menu $gtop [ase::ui::lbl_netlist_and_run]
  set w3a [t_until {expr {[ase::ui::run_busy $::gkey] eq {} && [$::gtop.status.stat cget -text] eq {Status: Ready}}} 60000]
  set w3ok [lrange [t_status $gtop] 0 1]
  t_wr $FAILNOW 1
  t_menu $gtop [ase::ui::lbl_netlist_and_run]
  set w3b [t_until {expr {[ase::ui::run_busy $::gkey] eq {} && [$::gtop.status.stat cget -text] eq {Status: Error}}} 60000]
  set w3bad [lrange [t_status $gtop] 0 1]
  catch {file delete $FAILNOW}
  check "W3 the run after it ends well and reads Ready on green; a run that fails reads Error\
 on red, as before" \
    [list $w3a $w3ok $w3b $w3bad] [list 1 {{Status: Ready} green} 1 {{Status: Error} red}]
  ## W4 (the second reading): Stop PRESSED IN A SECOND SESSION WINDOW OF THE SAME CELL
  ## (the same run directory). The window that started the run reads stopped too.
  library_new_view glib bench ngspice_state2 ngspice_state1
  set p2 [xschem cellview_path glib/bench ngspice_state2]
  set key2 [ase::session_key glib bench ngspice_state2]
  ase::session_open $key2 [file normalize $p2]
  set st2 [ase::session_state $key2]
  dict set st2 rundir $GRUN ; dict set st2 analyses {{type op enabled 1}}
  dict set st2 sim_entry {name stop1964} ; dict set st2 sweep {}
  ase::session_update $key2 $st2
  ase::open_state glib bench ngspice_state2 ; update
  set top2 [ase::ui::window_for $key2]
  t_wr $HOLD held ; catch {file delete $TALLY} ; catch {file delete $SIMPID}
  t_echo_on
  t_menu $gtop [ase::ui::lbl_netlist_and_run]
  set w4live [t_until {expr {[ase::ui::run_busy $::gkey] ne {} && [t_simpid] ne {NOFILE}}} 60000]
  t_menu $top2 [ase::ui::lbl_stop]
  set w4done [t_until {expr {[ase::ui::run_busy $::gkey] eq {} && [$::gtop.status.stat cget -text] ne {Status: Running}}} 60000]
  t_echo_off
  check "W4 Netlist and Run in one session window, Simulation > Stop in a second session\
 window of the same cell: the window that started the run reads `Status: Stopped` on the\
 panel's own colour, the log closes with 'stopped', and the Command window says stopped and\
 not failed" \
    [list [winfo exists $top2] $w4live $w4done [lrange [t_status $gtop] 0 1] [t_foot [file join $GRUN bench_ase.log]] \
          [t_said $GRUN] [t_ans ase::run_failed $gkey]] \
    [list 1 1 1 {{Status: Stopped} panel} {=== stopped after T s ===} \
          [list "ase: simulation stopped — nothing of this run was written." \
                "ase: simulation stopped, log: <RUN>/bench_ase.log"] {}]
  catch {ase::ui::close $key2}
  catch {ase::ui::close $gkey}
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
catch {file delete $HOLD}
t_finish
