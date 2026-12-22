## test_ase_campaign_stop_and_front_1946.tcl -- issue 1946: a campaign's own run.
##
## Run:  tests/headless/run_suites.sh [--nogui] test_ase_campaign_stop_and_front_1946
##
## WHAT THE USER MET (the rehearsal of the fifth round's look steps, and issue 1939's
## Limits).
##  1. `Run Campaign` brought the schematic window over the Campaign form: `Stop` and
##     the progress lay behind it while the campaign ran.
##  2. A point that `Stop` interrupted was written with its exit code and counted as
##     failed, and the session window then read `Status: Error` with no sentence.
##  3. The main window's close button ended xschem at once while a campaign ran.
##
## THE USER'S CHOICES (7 December 2026).
##  1. "The form stays in front while its campaign runs."
##  2. "A point you stopped is stopped, not failed."
##  3. "Ask before closing while a campaign runs", with the choice to let it finish.
##
## Rows S, I and Q need no window (both arms): the scripted road, the index file read
## from disk, what the Command window is told. Rows W, F and B press the Campaign form,
## read the stacking of the windows and answer the box that asks; they need a display.
## The simulator is a stand-in script; every wait is a poll with a bound.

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
set scratch [test_scratch campstop1946]
catch {test_sim_registry_isolate}

## a product proc's answer, or what it raised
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

if {[catch {

## ── THE STAND-IN SIMULATOR ─────────────────────────────────────────────────────
## It counts the decks it was handed. A point (a deck in a folder `shard-NNNN`) takes
## the seconds the file `slow` names; an ordinary run of the bench lasts for as long
## as the file `slowrun` is there (a minute at most), so a row ends it when it has
## pressed. A
## point for which the folder `errors` holds a file of its name (or the file `all`)
## prints that file as its output and ends with exit code 1; `@DIR@` in it stands for
## the point's own folder. A run that ends well writes the canned results file where
## the deck's `write` line says and, when the file `measv` names a value, a
## measurement `vavg` of that value beside it.
set BIN [file join $scratch bin]
file mkdir $BIN
set RAW "Title: campaign stand-in\nDate: Sat Sep 13 00:00:00  2026\nPlotname: Operating Point\nFlags: real\nNo. Variables: 1\nNo. Points: 1\nVariables:\n\t0\tv(a)\tvoltage\nValues:\n 0\t1.000000e+00\n"
set RAWF [t_wr [file join $scratch stub.raw] $RAW]
set TALLY [file join $scratch tally.txt]
set SLOWF [file join $scratch slow]
set SLOWRUN [file join $scratch slowrun]
set MEASV [file join $scratch measv]
set ERRD [file join $scratch errors]
file mkdir $ERRD
set STUB {#!/bin/sh
deck=
for a in "$@"; do
  if [ -f "$a" ]; then deck="$a"; fi
done
[ -z "$deck" ] && exit 0
echo "$deck" >> @TALLY@
d=`dirname "$deck"`
sid=`basename "$d"`
out=`grep -E '^[ 	]*write[ 	]' "$deck" | head -1 | sed -e 's/^[ 	]*write[ 	][ 	]*//' -e 's/[ 	]*$//'`
case "$deck" in *shard-*) pt=1 ;; *) pt=0 ;; esac
if [ $pt = 1 ] && [ -f @SLOWF@ ]; then sleep `cat @SLOWF@`; fi
hold=0
if [ $pt = 0 ]; then case "$deck" in */bench_ase.spice) hold=1 ;; esac; fi
if [ $hold = 1 ] && [ -f @SLOWRUN@ ]; then
  n=0
  while [ -f @SLOWRUN@ ] && [ $n -lt 600 ]; do sleep 0.1; n=`expr $n + 1`; done
fi
ef=
if [ $pt = 1 ]; then
  if [ -f @ERRD@/$sid ]; then ef=@ERRD@/$sid; elif [ -f @ERRD@/all ]; then ef=@ERRD@/all; fi
fi
if [ -n "$ef" ]; then
  sed -e "s|@DIR@|$d|g" "$ef"
  exit 1
fi
if [ -n "$out" ]; then cat @RAW@ > "$out"; fi
if [ -f @MEASV@ ]; then printf 'ASE-MEAS\nvavg = %s\n' "`cat @MEASV@`" > "$d/bench_ase.meas"; fi
echo CAMP1946-STUB-RAN
exit 0
}
t_wr [file join $BIN campsim] \
  [string map [list @RAW@ $RAWF @TALLY@ $TALLY @SLOWF@ $SLOWF @SLOWRUN@ $SLOWRUN \
                    @MEASV@ $MEASV @ERRD@ $ERRD] $STUB] 0755
catch {ase::sim_register camp1946 [file join $BIN campsim]}
catch {ase::sim_select camp1946}
## how many decks the simulator was handed: {of points, of ordinary runs of the
## bench}. A deck that is neither (the capability probe's) is not a run.
proc t_tally {} {
  global TALLY
  set p 0 ; set o 0
  if {[file isfile $TALLY]} {
    foreach l [split [string trim [t_rd $TALLY]] "\n"] {
      if {$l eq {}} { continue }
      if {[string match {*shard-*} $l]} { incr p } \
      elseif {[file tail $l] eq {bench_ase.spice}} { incr o } \
      else { set ::t_other([file tail $l]) 1 }
    }
  }
  return [list $p $o]
}
proc t_errors {pairs} {
  global ERRD
  foreach f [glob -nocomplain -directory $ERRD *] { file delete $f }
  foreach {name line} $pairs { t_wr [file join $ERRD $name] "$line\n" }
}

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
proc t_bench {rundir sweep {meas {}}} {
  global gkey
  set st [ase::session_state $gkey]
  dict set st rundir $rundir
  dict set st analyses {{type op enabled 1}}
  dict set st sim_entry {name camp1946}
  dict set st sweep $sweep
  dict set st measurements $meas
  ase::session_update $gkey $st
  return $st
}
proc t_axis {vals} { return [dict create enabled 1 axes [list [list kind var name rload values $vals]]] }
set MEAS [list [dict create name vavg kind avg enabled 1 analysis op target v(a)]]
set NL "* bench\nv1 a 0 1\nr1 a 0 1k\n.end\n"
proc t_newdir {name} {
  global scratch
  set d [file join $scratch $name]
  file delete -force $d ; file mkdir $d
  return $d
}
## the rows of the index file as it is ON DISK: read here, not by the product
proc t_index {rundir} {
  set t [t_rd [file join $rundir campaign index.tsv]]
  set o {}
  foreach l [split [string trimright $t "\n"] "\n"] {
    if {[string index $l 0] eq {#}} { continue }
    lappend o [split $l "\t"]
  }
  return [lrange $o 1 end]
}
## everything the Command window is told, while `script` runs
proc t_echoed {script} {
  set ::t_echo {}
  rename ::ase::echo ::ase::t_echo_real
  proc ::ase::echo {args} { lappend ::t_echo [lindex $args 0] ; catch {uplevel 1 [linsert $args 0 ::ase::t_echo_real]} }
  set rc [catch {uplevel #0 $script} r]
  rename ::ase::echo {} ; rename ::ase::t_echo_real ::ase::echo
  if {$rc} { return "RAISED:$r" }
  return $r
}
## of what was echoed, the lines that say a failure or a stop, the run directory as <RUN>
proc t_said {rundir} {
  set o {}
  foreach l $::t_echo {
    if {[string match {*fail*} $l] || [string match {*stopped*} $l]
        || [string match {ase: simulation finished*} $l]} {
      lappend o [string map [list $rundir <RUN>] $l]
    }
  }
  return $o
}
## the comment lines of the index file ON DISK that name stopped points
proc t_index_stopline {rundir} {
  set o {}
  foreach l [split [t_rd [file join $rundir campaign index.tsv]] "\n"] {
    if {[string match {#*stopped*} $l]} { lappend o $l }
  }
  return $o
}
## columns shard, exit, raw and the measurement of every row of the index on disk
proc t_cols {rundir} {
  set o {}
  foreach r [t_index $rundir] { lappend o [list [lindex $r 0] [lindex $r 2] [lindex $r 3] [lindex $r 4]] }
  return $o
}
## runs `script` once, when the simulator of point `k` (1-based) of the campaign
## under way runs. On code that cannot say which simulator runs, when the stand-in
## was handed that point's deck.
proc t_when_point {k script} {
  set ::t_pressed {} ; set ::t_press0 [clock milliseconds]
  proc ::t_press {} [string map [list @K@ $k @SCRIPT@ $script] {
    if {$::t_pressed ne {}} { return }
    set ok [expr {[lindex [t_tally] 0] >= @K@}]
    if {$ok && ![catch {ase::campaign_under_way} u]} {
      set ok [expr {$u ne {} && [dict get $u at] == @K@ - 1 && [dict get $u sim]}]
    }
    if {$ok} {
      set ::t_pressed [t_ans apply {{} {@SCRIPT@}}]
      if {$::t_pressed eq {}} { set ::t_pressed NOTHING }
      return
    }
    if {[clock milliseconds] - $::t_press0 < 90000} { after 30 ::t_press }
  }]
  after 30 ::t_press
}
## the last line of a point's log ON DISK, its seconds left out
proc t_foot {rundir sid} {
  set t [string trimright [t_rd [file join $rundir campaign $sid bench_ase.log]] "\n"]
  set l [lindex [split $t "\n"] end]
  regsub {after [0-9.]+ s} $l {after T s} l
  return $l
}
proc t_res {r} {
  set o {}
  foreach k {status ran of stopped} { lappend o [expr {[dict exists $r $k] ? [dict get $r $k] : {NONE}}] }
  return $o
}
set SIM ngspice
set LINE1 "ase: the campaign was stopped: 1 of its 4 points ran, and shard-0002 was stopped while it ran: that point is shown as not run (-), not as failed"

## ── S: THE SCRIPTED ROAD (a campaign no form started) ──────────────────────────
## S1: THE USER'S CARD, by a script. Four slowed points; a stop is asked while the
## second point's simulator runs, and asked a second time at once.
set R1 [t_newdir r1]
set st [t_bench $R1 [t_axis {1 2 3 4}] $MEAS]
t_wr $SLOWF 1 ; t_wr $MEASV 0.5 ; catch {file delete $TALLY}
t_when_point 2 { set a [ase::campaign_stop] ; set b [ase::campaign_stop] ; return [list [expr {$a ne {}}] [string is integer -strict $a]] }
set s1 [t_echoed [list ase::campaign_run $SIM $st $NL]]
check "S1 a stop asked while the second of four points runs, by a script: the campaign ends\
 there, one point ran, the second is named as stopped and none failed" \
  [list $::t_pressed [t_res $s1]] [list {1 1} {stopped 1 4 shard-0002}]
check "S1b the index file on disk: the stopped point reads as a point that did not run (-\
 for its exit code, its results file and its measurement), like the two after it, and\
 the first keeps its results" \
  [t_cols $R1] [list {shard-0001 0 shard-0001/bench_ase.raw 0.5} {shard-0002 - - -} {shard-0003 - - -} {shard-0004 - - -}]
check "S1c the index file names the stopped point in a comment line, and core reads it back" \
  [list [t_index_stopline $R1] [t_ans ase::campaign_index_stopped $st]] \
  [list [list "# stopped while it ran (shown as not run): shard-0002"] shard-0002]
## (the line `simulation finished (exit N)` is the one a single run that was stopped
## says too: ase::run_done; a run that failed says `simulation failed`)
check "S1d the Command window is told once that the campaign was stopped, in the words\
 'stopped ... not as failed'; the stopped point's own line is the one of a run that was\
 stopped, and no line says that a point failed" \
  [t_said $R1] [list "ase: simulation finished (exit 0), log: <RUN>/campaign/shard-0001/bench_ase.log" \
                     "ase: simulation stopped, log: <RUN>/campaign/shard-0002/bench_ase.log" $LINE1]
## S6 (the repair pass): THE STOPPED POINT'S LOG CLOSES `stopped`, the log of the point
## that ran keeps its exit code; the two readers of the footer answer nothing for the
## stopped one (no evidence that it failed) and the exit code for the other.
check "S6 the log of the stopped point closes with 'stopped', not with an exit code; the\
 first point's log keeps its footer; the footer's readers give no exit code for the stopped one" \
  [list [t_foot $R1 shard-0002] [t_foot $R1 shard-0001] \
        [t_ans ase::saved_log_exit [file join $R1 campaign shard-0002 bench_ase.log]] \
        [t_ans ase::saved_log_exit [file join $R1 campaign shard-0001 bench_ase.log]]] \
  [list {=== stopped after T s ===} {=== exit 0 after T s ===} {} 0]

## S2: A STOP BETWEEN TWO POINTS (the callback's answer, as before): nothing was
## interrupted, so no point is named and the file has no such line.
set R2 [t_newdir r2]
set st [t_bench $R2 [t_axis {1 2 3 4}] $MEAS]
catch {file delete $SLOWF} ; catch {file delete $TALLY}
proc t_stop_after_1 {i n r} { return [expr {$i >= 0 ? {stop} : {}}] }
set s2 [t_echoed [list ase::campaign_run $SIM $st $NL t_stop_after_1]]
check "S2 a stop between two points: one point ran, none is named as stopped, the file has\
 no line about a stop and nothing is said about one" \
  [list [t_res $s2] [t_cols $R2] [t_index_stopline $R2] [t_ans ase::campaign_index_stopped $st] [t_said $R2]] \
  [list {stopped 1 4 {}} [list {shard-0001 0 shard-0001/bench_ase.raw 0.5} {shard-0002 - - -} {shard-0003 - - -} {shard-0004 - - -}] {} {} \
        [list "ase: simulation finished (exit 0), log: <RUN>/campaign/shard-0001/bench_ase.log"]]

## S3: A POINT THAT FAILED BEFORE THE STOP STILL READS FAILED.
set R3 [t_newdir r3]
set st [t_bench $R3 [t_axis {1 2 3 4}] $MEAS]
t_wr $SLOWF 1 ; catch {file delete $TALLY}
t_errors [list shard-0001 "Error: no such model"]
t_when_point 2 { ase::campaign_stop ; return pressed }
set s3 [t_echoed [list ase::campaign_run $SIM $st $NL]]
t_errors {}
check "S3 the first point failed and the second was stopped: the first keeps its exit code 1\
 in the file and counts as a point that ran, the second reads as not run and is named" \
  [list $::t_pressed [t_res $s3] [lrange [t_cols $R3] 0 1] [t_ans ase::campaign_index_stopped $st]] \
  [list pressed {stopped 1 4 shard-0002} [list {shard-0001 1 - -} {shard-0002 - - -}] shard-0002]
check "S3b ...and their logs: the failed point closes with its exit code, the stopped one with 'stopped'" \
  [list [t_foot $R3 shard-0001] [t_foot $R3 shard-0002]] [list {=== exit 1 after T s ===} {=== stopped after T s ===}]

## S4: A STOP AT THE LAST POINT.
set R4 [t_newdir r4]
set st [t_bench $R4 [t_axis {1 2}] $MEAS]
catch {file delete $TALLY}
t_when_point 2 { ase::campaign_stop ; return pressed }
set s4 [t_echoed [list ase::campaign_run $SIM $st $NL]]
check "S4 a stop while the last of two points runs: stopped, one ran, the last is named" \
  [list $::t_pressed [t_res $s4] [t_cols $R4]] \
  [list pressed {stopped 1 2 shard-0002} [list {shard-0001 0 shard-0001/bench_ase.raw 0.5} {shard-0002 - - -}]]

## S5: A STOP THAT ENDS NO SIMULATOR (asked with `kill` 0): the point under way runs
## to its end and keeps its results; the campaign ends after it.
set R5 [t_newdir r5]
set st [t_bench $R5 [t_axis {1 2 3 4}] $MEAS]
catch {file delete $TALLY}
t_when_point 2 { return [list [ase::campaign_stop {} 0]] }
set s5 [t_echoed [list ase::campaign_run $SIM $st $NL]]
check "S5 a stop that leaves the running point to end: that point ran and has its results,\
 the campaign stops after it and no point is named as stopped" \
  [list $::t_pressed [t_res $s5] [lrange [t_cols $R5] 1 2] [t_index_stopline $R5]] \
  [list {{}} {stopped 2 4 {}} [list {shard-0002 0 shard-0002/bench_ase.raw 0.5} {shard-0003 - - -}] {}]
catch {file delete $SLOWF}

## ── I: THE INDEX FILE AFTER THE STOP ───────────────────────────────────────────
## I1: `Re-run Point` of ANOTHER point keeps the stopped point's name; of the stopped
## point itself, the name goes (that point has run now). On the folder of S1.
set st [t_bench $R1 [t_axis {1 2 3 4}] $MEAS]
set i1a [t_ans ase::campaign_rerun $SIM $st $NL 2]
set i1 [list [t_ans ase::campaign_index_stopped $st] [lrange [t_cols $R1] 1 2]]
set i1b [t_ans ase::campaign_rerun $SIM $st $NL 1]
lappend i1 [t_ans ase::campaign_index_stopped $st] [t_index_stopline $R1] [lrange [t_cols $R1] 1 2]
check "I1 a point run again after the stop: the third point run again leaves the second\
 named as stopped; the second run again has its exit code and results and is named no more" \
  $i1 [list shard-0002 [list {shard-0002 - - -} {shard-0003 0 shard-0003/bench_ase.raw 0.5}] \
        {} {} [list {shard-0002 0 shard-0002/bench_ase.raw 0.5} {shard-0003 0 shard-0003/bench_ase.raw 0.5}]]

## I2: AN OLDER FILE READS AS IT DID. An index written before this (no such line): no
## point is stopped; and the rows of a file WITH the line are the rows without it.
set R6 [t_newdir r6]
set st [t_bench $R6 [t_axis {1 2}] $MEAS]
file mkdir [file join $R6 campaign]
set OLD "# ASE-L campaign index -- one row per point, run or not\n# a '-' in exit or raw means that point produced nothing\nshard\trload\texit\traw\tvavg\nshard-0001\t1\t0\tshard-0001/bench_ase.raw\t0.5\nshard-0002\t2\t1\t-\t-\n"
t_wr [file join $R6 campaign index.tsv] $OLD
set i2 [list [t_ans ase::campaign_index_stopped $st] [t_ans ase::campaign_index_read $st]]
t_wr [file join $R6 campaign index.tsv] [string map [list "nothing\n" "nothing\n# stopped while it ran (shown as not run): shard-0002\n"] $OLD]
lappend i2 [expr {[t_ans ase::campaign_index_read $st] eq [lindex $i2 1]}]
check "I2 an index file written before: no point is stopped and its rows read as written;\
 the line that names a stopped point changes no row" \
  $i2 [list {} [list {shard rload exit raw vavg} {shard-0001 1 0 shard-0001/bench_ase.raw 0.5} {shard-0002 2 1 - -}] 1]

## S7 (the repair pass): A POINT RUN AGAIN IS STOPPED LIKE A CAMPAIGN'S POINT. A campaign
## of two points to its end, then the first point run again, slowed, and a stop asked
## while its simulator runs: the point reads as not run and is named as stopped, the
## second keeps its result, and every place says "stopped".
set R7 [t_newdir r7]
set st [t_bench $R7 [t_axis {1 2}] $MEAS]
catch {file delete $SLOWF} ; catch {file delete $TALLY}
set s7a [t_res [t_ans ase::campaign_run $SIM $st $NL]]
t_wr $SLOWF 2 ; catch {file delete $TALLY}
t_when_point 1 { return [list [dict get [ase::campaign_under_way] what] [expr {[ase::campaign_stop] ne {}}]] }
set s7 [t_echoed [list ase::campaign_rerun $SIM $st $NL 0]]
catch {file delete $SLOWF}
set s7v {} ; catch {set s7v [list [dict get $s7 status] [dict get $s7 idx]]}
check "S7 a point run again and stopped while it runs: the run answers 'stopped', its row\
 reads as not run and it is named as stopped in the index, the other point keeps its result" \
  [list $s7a $::t_pressed $s7v [t_cols $R7] [t_index_stopline $R7]] \
  [list {done 2 2 {}} {point 1} {stopped 0} \
        [list {shard-0001 - - -} {shard-0002 0 shard-0002/bench_ase.raw 0.5}] \
        [list "# stopped while it ran (shown as not run): shard-0001"]]
check "S7b ...its log closes with 'stopped' and the Command window says 'stopped' twice: the\
 line that names the log and the note; nothing says failed but 'not as failed'" \
  [list [t_foot $R7 shard-0001] [t_said $R7]] \
  [list {=== stopped after T s ===} \
        [list "ase: simulation stopped, log: <RUN>/campaign/shard-0001/bench_ase.log" \
              "ase: shard-0001 was stopped while it ran again: that point is shown as not run (-), not as failed"]]

## S9 (the closing pass): THE INDEX SAYS "STOPPED" BEFORE THE RUNNER COMES BACK. The box
## at the close waits for the runner; at its bound it closes with the stack still held.
## What it writes then (ase::campaign_stop_note), read from disk while the stopped
## campaign, and then a stopped point run again, still hold the stack.
set R9 [t_newdir r9]
set st [t_bench $R9 [t_axis {1 2 3 4}] $MEAS]
t_wr $SLOWF 2 ; catch {file delete $TALLY}
t_when_point 2 { ase::campaign_stop ; return [list [ase::campaign_stop_note] [t_index_stopline $::R9] [lrange [t_cols $::R9] 0 1]] }
set s9 [t_res [t_ans ase::campaign_run $SIM $st $NL]]
set s9a $::t_pressed
## (the first point of the folder of S7 is run again to its end first, so that it holds a
## result when it is run again and stopped)
set st [t_bench $R7 [t_axis {1 2}] $MEAS]
catch {file delete $SLOWF}
t_ans ase::campaign_rerun $SIM $st $NL 0
set s9c [lindex [t_cols $R7] 0]
t_wr $SLOWF 2 ; catch {file delete $TALLY}
t_when_point 1 { ase::campaign_stop ; return [list [ase::campaign_stop_note] [t_index_stopline $::R7] [t_cols $::R7]] }
set s9r [t_ans ase::campaign_rerun $SIM $st $NL 0]
catch {file delete $SLOWF}
check "S9 a stop, and the index written at once, before the runner is back: a campaign's\
 stopped point is named and reads -; a point run again that held a result reads - and is\
 named; the runner's own index afterwards is the same" \
  [list $s9a $s9 [t_index_stopline $R9] $s9c $::t_pressed [t_index_stopline $R7] [t_cols $R7]] \
  [list [list 1 [list "# stopped while it ran (shown as not run): shard-0002"] \
                [list {shard-0001 0 shard-0001/bench_ase.raw 0.5} {shard-0002 - - -}]] \
        {stopped 1 4 shard-0002} [list "# stopped while it ran (shown as not run): shard-0002"] \
        {shard-0001 0 shard-0001/bench_ase.raw 0.5} \
        [list 1 [list "# stopped while it ran (shown as not run): shard-0001"] \
                [list {shard-0001 - - -} {shard-0002 0 shard-0002/bench_ase.raw 0.5}]] \
        [list "# stopped while it ran (shown as not run): shard-0001"] \
        [list {shard-0001 - - -} {shard-0002 0 shard-0002/bench_ase.raw 0.5}]]

## S8 (the repair pass): THE FORM'S LINE GIVES THE THREE FIGURES of the line above the
## table of Campaign Results (ran, failed, stopped); a stop between two points keeps
## its line. Q2: THE BOX NAMES NO POINT NUMBER, and says which of the two it stops.
check "S8 the form's line after a stop over a running point: ran, failed and stopped, with\
 a failed point counted; the line of a stop between two points is the old one" \
  [list [t_ans ase::ui::lbl_camp_stopped 1 4 1] [t_ans ase::ui::lbl_camp_stopped 1 4 1 1] [t_ans ase::ui::lbl_camp_stopped 1 4]] \
  [list "stopped after 1 of 4 — 0 failed, 1 stopped" "stopped after 1 of 4 — 1 failed, 1 stopped" \
        "stopped after 1 of 4 — every completed point is kept"]
set q2c [t_ans ase::ui::lbl_campquit_text {what campaign n 4 at 1 session x}]
set q2p [t_ans ase::ui::lbl_campquit_text {what point n 4 at 0 session x}]
check "Q2 the box's words: a campaign, or a point being run again, each with what 'Stop it\
 and close' stops, and no point number in either" \
  [list [lindex [split $q2c "\n"] 0] [lindex [split $q2p "\n"] 0] [regexp {[0-9]} $q2c$q2p] \
        [string match {*the campaign is stopped first*} $q2c] [string match {*the point is stopped first*} $q2p]] \
  [list {A campaign is running.} {A point of a campaign is being run again.} 0 1 1]

## ── Q: THE DOORS THAT CLOSE XSCHEM, WITH NOTHING UNDER WAY ─────────────────────
check "Q1 with no campaign under way the close is not held: the question answers 'go on'\
 and puts up no box" \
  [list [t_ans campaign_close_ask {error never}] [t_ans ase::campaign_under_way] \
        [expr {[info commands winfo] ne {} && [winfo exists .asecampquit]}]] {1 {} 0}

## ── W, F, B: THE CAMPAIGN FORM, THE STACKING, THE BOX ──────────────────────────
if {![info exists ::has_x] || [info commands winfo] eq {}} {
  puts "skip: W1 W2 W3 F1 F2 F3 B1 B2 B3 B5 B6 B7 B8 the Campaign form's Stop, the form above the windows the run raises, the box that asks at the close (no DISPLAY)"
} else {
  set GRUN [t_newdir grun]
  t_bench $GRUN [t_axis {1 2 3 4}] $MEAS
  ase::open_state glib bench ngspice_state1
  update
  set gtop [ase::ui::window_for $gkey]
  if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
  set gw $gtop.camp
  proc t_open {} {
    global gkey gw
    catch {ase::ui::camp_cancel $gkey}
    ase::ui::campaign_dialog $gkey
    t_until [list winfo ismapped $gw] 8000
    update
  }
  proc t_click {w} {
    event generate $w <Enter> ; event generate $w <ButtonPress-1> -x 5 -y 5
    event generate $w <ButtonRelease-1> -x 5 -y 5 ; update
  }
  proc t_prog {} { global gw ; return [$gw.btns2.prog cget -text] }
  proc t_stat {} { global gtop ; return [$gtop.status.stat cget -text] }
  ## the line above the table of Campaign Results, its date left out
  proc t_resline {} {
    global gtop
    set t [$gtop.campres.run cget -text]
    regsub {written [-0-9]+ [:0-9]+:} $t {written WHEN:} t
    return $t
  }
  ## 1 when toplevel `a` is drawn above toplevel `b`. THE STACKING IS THE WINDOW
  ## MANAGER'S TO CHANGE, IN ITS OWN TIME: a reading taken right after a raise can
  ## be the stacking before it (seen once in three runs on a loaded machine). So
  ## the reading is polled, with a bound, until it is `want`; the answer is what
  ## was read last.
  proc t_above {a b {want 1}} {
    set r {}
    set t0 [clock milliseconds]
    while {1} {
      update
      set r [t_ans wm stackorder $a isabove $b]
      if {$r eq $want || [clock milliseconds] - $t0 > 5000} { break }
      after 30
    }
    return $r
  }
  ## ...and for "nothing was raised": the events of half a second first (a raise
  ## the product made would have arrived by then), then the reading
  proc t_above_still {a b} {
    set t0 [clock milliseconds]
    while {[clock milliseconds] - $t0 < 500} { update ; after 30 }
    return [t_ans wm stackorder $a isabove $b]
  }
  set ::t_bg {}
  proc ::bgerror {msg} { lappend ::t_bg $msg }
  set RES $gtop.campres

  ## W1: THE USER'S CARD. Stop pressed in the form while the second of four slowed
  ## points runs; then what the user reads in the form, the session window and
  ## Campaign Results, and after their NEXT action (Re-run Point of the first row).
  t_open
  t_wr $SLOWF 1 ; catch {file delete $TALLY}
  t_when_point 2 { global gw ; t_click $gw.btns2.stop ; t_click $gw.btns2.stop ; return pressed }
  update ; set w1wid [winfo width $gw]
  set w1 [t_ans ase::ui::camp_run $gkey]
  update
  set w1form [t_prog] ; set w1stat [t_stat]
  ## W1c: the form's line after the stop asks for no more room than the line of a
  ## stop between two points: the form is as wide as it was
  update idletasks
  set w1c [list [expr {[winfo width $gw] == $w1wid}] \
             [t_ans apply {{f} {
               expr {[font measure $f [ase::ui::lbl_camp_stopped 1 4 1]] <= [font measure $f [ase::ui::lbl_camp_stopped 1 4]]}
             }} [$gw.btns2.prog cget -font]]]
  catch {ase::ui::campaign_results $gkey} ; t_until [list winfo ismapped $RES] 8000 ; update
  set w1line [t_resline]
  set w1rows [lrange [t_ans ase::ui::campres_rows $gkey] 1 2]
  check "W1 Stop pressed twice in the form while the second of four points runs: the form\
 says one point was stopped and none failed, the session window reads Ready, and Campaign\
 Results counts one stopped point and shows it as -" \
    [list $::t_pressed $w1form $w1stat $w1line $w1rows $::t_bg] \
    [list pressed "stopped after 1 of 4 — 0 failed, 1 stopped" \
          {Status: Ready} \
          "The run written WHEN: 1 of 4 points ran, 0 failed, 1 stopped while it ran (shown as -)." \
          [list {shard-0001 1 0 shard-0001/bench_ase.raw 0.5} {shard-0002 2 - - -}] {}]
  ## W1d (the repair pass): THE PICTURES OF Campaign Results. One point has values, one
  ## was stopped, two did not run: the Scatter has one dot and the Histogram's
  ## figures are of one value. A stopped point is no value.
  update
  set w1dots 0
  foreach id [$RES.sc.c find all] { if {[$RES.sc.c type $id] eq {oval}} { incr w1dots } }
  set w1stats [string map [list "\n" { // }] [$RES.hist.s.stats cget -text]]
  puts "MEASURE W1d the Histogram's figures with one value and a stopped point: $w1stats"
  check "W1d Campaign Results after the stop: the Scatter draws one dot (the point that ran),\
 the Histogram counts one value: the stopped point is no dot and no value" \
    [list $w1dots [regexp {(^|[^0-9.])1([^0-9.]|$)} $w1stats] [regexp -nocase {nan} $w1stats]] {1 1 0}
  check "W1c the form is as wide after the stop as before the run, and its line is no longer\
 than the line of a stop between two points" $w1c {1 1}
  catch {file delete $SLOWF}
  catch {$RES.tv selection set [lindex [$RES.tv children {}] 0]} ; update
  set w1r [t_ans ase::ui::campres_rerun $gkey] ; update
  check "W1b ...and after Re-run Point of the first row, which ends well: still Ready, and\
 the stopped point is still counted as stopped" \
    [list [t_stat] [t_resline]] \
    [list {Status: Ready} "The run written WHEN: 1 of 4 points ran, 0 failed, 1 stopped while it ran (shown as -)."]

  ## W2: A POINT THAT FAILED BEFORE THE STOP STILL READS FAILED, in the form's
  ## session too: Error, one failed, one stopped.
  t_open
  t_wr $SLOWF 1 ; catch {file delete $TALLY}
  t_errors [list shard-0001 "Error: no such model"]
  t_when_point 2 { global gw ; t_click $gw.btns2.stop ; return pressed }
  set w2 [t_ans ase::ui::camp_run $gkey]
  update ; t_errors {}
  catch {ase::ui::campres_refresh $gkey} ; update
  check "W2 the first point failed, Stop while the second runs: the session window reads\
 Error (a point failed), the form and Campaign Results both count one failed and one stopped" \
    [list $::t_pressed [t_stat] [t_prog] [t_resline]] \
    [list pressed {Status: Error} "stopped after 1 of 4 — 1 failed, 1 stopped" \
          "The run written WHEN: 1 of 4 points ran, 1 failed, 1 stopped while it ran (shown as -)."]

  ## W3 (the repair pass): THE FORM'S Stop DURING Re-run Point. A campaign of two
  ## points to its end; the first row run again, slowed. The form's Stop button was
  ## greyed while a point is run again, so a hand could not press it; SINCE ISSUE
  ## 1965 IT IS LIVE (rows D2 to D4 of test_ase_campaign_stop_entries_1965 click it).
  ## This row runs the button's command, as a script can: it stops the point as
  ## the box at the close does.
  t_bench $GRUN [t_axis {1 2}] $MEAS
  t_open
  catch {file delete $SLOWF} ; catch {file delete $TALLY}
  set w3a [t_ans ase::ui::camp_run $gkey] ; update
  catch {ase::ui::campres_refresh $gkey} ; update
  catch {$RES.tv selection set [lindex [$RES.tv children {}] 0]} ; update
  t_wr $SLOWF 2 ; catch {file delete $TALLY}
  set ::t_w3stop {}
  t_when_point 1 {
    global gw gkey
    set st [string map {active normal} [$gw.btns2.stop cget -state]]
    set ::t_w3stop $st
    return [list [expr {[ase::ui::camp_stop $gkey] ne {}}]]
  }
  set w3 [t_ans ase::ui::campres_rerun $gkey] ; update
  catch {file delete $SLOWF}
  set w3v {} ; catch {set w3v [dict get $w3 status]}
  check "W3 the command of the form's Stop (the button is live: issue 1965) while the first of two points\
 is run again: the point is stopped, its row reads -, Campaign Results counts it as stopped,\
 the session window does not read Error" \
    [list $::t_pressed $::t_w3stop $w3v [lindex [t_cols $GRUN] 0] [t_resline] [t_stat]] \
    [list 1 normal stopped {shard-0001 - - -} \
          "The run written WHEN: 1 of 2 points ran, 0 failed, 1 stopped while it ran (shown as -)." {Status: Ready}]
  t_bench $GRUN [t_axis {1 2 3 4}] $MEAS
  catch {destroy $RES}

  ## F1: THE FORM STAYS ABOVE THE WINDOW THE RUN RAISES. The schematic window is
  ## placed under the form (they overlap), the form is in front (the user has
  ## just clicked it), the keyboard is in a field of the session window. Run
  ## Campaign; while the second point runs: the form is above the schematic
  ## window and the keyboard is where it was.
  ## AS IN THE USER'S FORM: the design is open in a window, and ANOTHER window is
  ## the current one when Run Campaign is pressed, so the press brings the design
  ## window forward (ase::ui::route_design).
  ase::ui::design_window $gkey ; update
  set dwin [xschem get current_win_path]
  set DW [winfo toplevel $dwin]
  set OTHER [t_wr [file join $scratch other.sch] "v {xschem version=3.4.8 file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\n"]
  xschem new_schematic create {} $OTHER ; update
  set owin [xschem get current_win_path]
  t_open
  ## the session window low on the screen, clear of the form
  wm geometry $DW 700x500+60+60 ; wm geometry $gw +120+60 ; wm geometry $gtop +900+500 ; update
  catch {xschem new_schematic switch $owin} ; update
  raise $gw ; update
  set f0 [list [expr {$owin ne $dwin}] [t_above $gw $DW]]
  ## (two seconds a point: rows F3 and F6 are read while the third or the fourth
  ## point runs, and a stalled machine must not run past both)
  t_wr $SLOWF 2 ; catch {file delete $TALLY}
  t_when_point 2 {
    global gw gtop DW gkey
    set o [list [t_above $gw $DW]]
    ## F5: the raise of the form leaves the keyboard where it is
    catch {focus -force $gtop} ; update
    set fw [test_keyboard_where $gtop]
    lappend o [list [t_ans ase::ui::camp_front $gkey] [expr {[focus] eq $fw}]]
    ## F2: the user puts the form behind by hand (a click on the schematic
    ## window raises it); the next point does not bring the form back
    raise $DW ; update
    lappend o [t_above $gw $DW 0]
    set ::t_f2 1
    return $o
  }
  set ::t_f2 0 ; set ::t_f3 {}
  proc t_f_step {} {
    global gw gtop DW gkey
    if {$::t_f3 ne {}} { return }
    if {$::t_f2 && [string match {point [34] of 4*running*} [t_prog]]} {
      set o [list [t_above_still $gw $DW]]
      ## F3: a refusal said meanwhile (Netlist and Run from the session window's
      ## menu) does not bury Stop: the form is above the schematic window again
      set m $gtop.mb.sim
      catch {$m invoke [$m index [ase::ui::lbl_netlist_and_run]]}
      update
      lappend o [string match {*a campaign of this session is running*} [ase::ui::status_why_text $gkey]] [t_above $gw $DW]
      ## F6: THE FORM DOES NOT GO OVER THE SENTENCE. The session window is moved
      ## under the form and brought forward (a click on its menu bar), Netlist and
      ## Run is picked again: the form stays behind it and the line over the status
      ## bar is not under the form
      wm geometry $gtop +140+0 ; update
      raise $gtop ; update
      catch {$m invoke [$m index [ase::ui::lbl_netlist_and_run]]}
      update
      lappend o [list [t_ans ase::ui::camp_front_covers $gkey $gkey] [t_above_still $gw $gtop]]
      set ::t_f3 $o
      return
    }
    after 30 t_f_step
  }
  after 30 t_f_step
  t_click $gw.btns2.run
  update
  ## the campaign is over: a step that never saw the third point must not act later
  if {$::t_f3 eq {}} { set ::t_f3 NOT-SEEN }
  catch {file delete $SLOWF}
  check "F1 Run Campaign pressed in the form with the schematic window under it: while the\
 second point runs the form is above the schematic window and raising it leaves the keyboard where it was; F2\
 the schematic window brought over the form by hand stays over it" \
    [list $f0 $::t_pressed] [list {1 1} {1 {1 1} 0}]
  check "F3 ...also when the next point starts; a refusal said meanwhile (Netlist and Run)\
 puts the form above the schematic window again, so Stop can be pressed; F6 but not over the\
 sentence: with the session window under the form and in front, the form stays behind it" \
    $::t_f3 {0 1 1 {1 0}}
  check "F4 the campaign ran to its end meanwhile" [t_prog] "4 of 4 done — 4 ran, 0 failed"

  ## B1: THE MAIN WINDOW'S CLOSE BUTTON WHILE A CAMPAIGN RUNS (the script the window
  ## manager's close request runs). A box asks; xschem is still there and the
  ## campaign goes on. `Let it finish`: the box goes and the campaign ends by itself.
  t_open
  t_wr $SLOWF 1 ; catch {file delete $TALLY}
  t_when_point 2 {
    global gw
    uplevel #0 [wm protocol . WM_DELETE_WINDOW]
    update
    set b .asecampquit
    set o [list [winfo exists $b]]
    if {[winfo exists $b]} {
      t_until [list winfo ismapped $b] 8000 ; update
      lappend o [lindex [split [$b.msg cget -text] "\n"] 0] [$b.btns.finish cget -text] [$b.btns.close cget -text]
      ## the buttons are on the screen and the sentence is wrapped inside the box
      lappend o [expr {[winfo rooty $b.btns.close] + [winfo height $b.btns.close] <= [winfo screenheight .]
                       && [winfo rootx $b.btns.close] + [winfo width $b.btns.close] <= [winfo screenwidth .]
                       && [winfo rootx $b.btns.finish] >= 0 && [winfo reqwidth $b.msg] <= [winfo width $b]}]
      lappend o [string match {point [2-4] of 4*running*} [t_prog]]
      ## a box that asks stays above the form when the form is raised
      ase::ui::camp_front $::gkey ; update
      lappend o [t_above $b $gw]
      t_click $b.btns.finish
      lappend o [winfo exists $b]
    }
    return $o
  }
  set b1 [t_ans ase::ui::camp_run $gkey]
  update
  check "B1 the main window's close button while the second of four points runs: a box says a\
 campaign is running, with 'Let it finish' and 'Stop it and close' on the screen; the\
 campaign still runs; 'Let it finish' takes the box away" \
    $::t_pressed [list 1 "A campaign is running." \
                       {Let it finish} {Stop it and close} 1 1 1 0]
  check "B1b ...and the campaign ran to its end" [list [t_prog] [t_stat]] \
    [list "4 of 4 done — 4 ran, 0 failed" {Status: Ready}]

  ## B2: File > Quit (quit_xschem) asks the same box; `Stop it and close` stops the
  ## campaign as Stop does and then runs the close. The close of this row is a
  ## stand-in script (the real one would end the suite): it notes that it ran.
  t_open
  catch {file delete $TALLY}
  t_when_point 2 {
    quit_xschem
    update
    set b .asecampquit
    set o [list [winfo exists $b]]
    if {[winfo exists $b]} {
      set ::ase::ui::campquit(door) {set ::t_door ran}
      t_click $b.btns.close
      lappend o [winfo exists $b]
    }
    return $o
  }
  set ::t_door {}
  set b2 [t_ans ase::ui::camp_run $gkey]
  update
  t_until {expr {$::t_door ne {}}} 15000
  check "B2 File > Quit while the second point runs asks in the same box; 'Stop it and\
 close' stops the campaign (the point reads as stopped, not failed) and then closes" \
    [list $::t_pressed $::t_door [t_prog] [t_stat]] \
    [list {1 0} ran "stopped after 1 of 4 — 0 failed, 1 stopped" {Status: Ready}]

  ## B3: a box left unanswered goes when the campaign ends: what it says is then
  ## no longer true, and the next close is the ordinary one.
  t_open
  catch {file delete $TALLY}
  t_when_point 2 { uplevel #0 [wm protocol . WM_DELETE_WINDOW] ; update ; return [winfo exists .asecampquit] }
  set b3 [t_ans ase::ui::camp_run $gkey]
  update
  catch {file delete $SLOWF}
  check "B3 the box left unanswered is gone when the campaign has ended, and nothing was closed" \
    [list $::t_pressed [winfo exists .asecampquit] [t_prog] [t_ans campaign_close_ask {error never}]] \
    [list 1 0 "4 of 4 done — 4 ran, 0 failed" 1]
  ## B5 (the repair pass): `Stop it and close` WITH AN UNSAVED EDIT ON THE SHEET, by the
  ## main window's own close script (no stand-in). The editor's question still comes
  ## (answered Cancel here, by a stand-in for the question box alone, which notes the
  ## question and what the index file said when it came): the campaign was stopped
  ## and its index written BEFORE the close went on; xschem and the edit stay.
  catch {xschem new_schematic switch $dwin} ; update
  ## (ASE-L opened the design read-only; the user makes it editable to edit it)
  xschem set readonly 0
  xschem wire 2000 2000 2100 2000 ; update
  set b5w [xschem get wires]
  rename ::tk_messageBox ::t_real_mb
  proc ::tk_messageBox {args} {
    set m {} ; catch {set m [dict get $args -message]}
    lappend ::t_mb [list [string match {*UNSAVED data: want to exit?*} $m] [t_index_stopline $::GRUN] \
                         [expr {[catch {ase::campaign_under_way} u] ? {?} : $u}]]
    return cancel
  }
  ## issue 2050: with another tab open the main window's close button asks as Ctrl-w does,
  ## with `Ask Save`; this stand-in notes that question the same way and answers Cancel. Its
  ## flag is the word `asksave` (the engine's box above writes 1), so that a row tells which of
  ## the two boxes came
  rename ::ask_save ::t_real_ask_save
  proc ::ask_save {{ask {save file?}} {cancel 1}} {
    lappend ::t_mb [list [expr {[string match {*has unsaved changes.*Save changes before closing?*} $ask] ? {asksave} : 0}] [t_index_stopline $::GRUN] \
                         [expr {[catch {ase::campaign_under_way} u] ? {?} : $u}]]
    return {}
  }
  set ::t_mb {}
  t_open
  t_wr $SLOWF 2 ; catch {file delete $TALLY}
  t_when_point 2 {
    uplevel #0 [wm protocol . WM_DELETE_WINDOW] ; update
    set b .asecampquit
    if {![winfo exists $b]} { return NOBOX }
    t_click $b.btns.close
    return [list [winfo exists $b] [llength $::t_mb]]
  }
  set b5 [t_ans ase::ui::camp_run $gkey] ; update
  t_until {expr {[llength $::t_mb] > 0}} 15000 ; update
  catch {xschem new_schematic switch $dwin} ; update
  check "B5 'Stop it and close' during the second of four points with an unsaved edit: the\
 campaign is stopped and its index names the stopped point before the editor's own question\
 comes; Cancel there keeps xschem, the edit and its wire; the form says what happened" \
    [list $::t_pressed $::t_mb [winfo exists .] [xschem get modified] [expr {[xschem get wires] == $b5w}] [t_prog] [t_stat]] \
    [list {0 0} [list [list asksave [list "# stopped while it ran (shown as not run): shard-0002"] {}]] 1 1 1 \
          "stopped after 1 of 4 — 0 failed, 1 stopped" {Status: Ready}]

  ## B6 (the repair pass): `Stop it and close` DURING Re-run Point, the same way. The
  ## first row (it ran) is run again, slowed; the box says a point is being run
  ## again; the point is stopped before the close goes on: its row reads - and it
  ## is named as stopped beside the campaign's own stopped point.
  set ::t_mb {}
  catch {ase::ui::campaign_results $gkey} ; t_until [list winfo ismapped $RES] 8000 ; update
  ## (the closing pass: so that the session window reads something else first, Re-run
  ## Point is pressed with no row picked: `Status: Error` and its sentence; the press
  ## with a row then takes the sentence down, as it always did)
  catch {$RES.tv selection set {}} ; update
  t_ans ase::ui::campres_rerun $gkey ; update
  set b6was [list [t_stat] [expr {[ase::ui::status_why_text $gkey] ne {}}]]
  catch {$RES.tv selection set [lindex [$RES.tv children {}] 0]} ; update
  catch {file delete $TALLY}
  t_when_point 1 {
    uplevel #0 [wm protocol . WM_DELETE_WINDOW] ; update
    set b .asecampquit
    if {![winfo exists $b]} { return NOBOX }
    set o [list [lindex [split [$b.msg cget -text] "\n"] 0]]
    t_click $b.btns.close
    lappend o [winfo exists $b] [llength $::t_mb]
    return $o
  }
  set b6 [t_ans ase::ui::campres_rerun $gkey] ; update
  t_until {expr {[llength $::t_mb] > 0}} 15000 ; update
  set b6v {} ; catch {set b6v [dict get $b6 status]}
  check "B6 'Stop it and close' while the first row is run again: the box names the point run\
 again, the point is stopped (its row reads -, it is named as stopped) before the editor's\
 question comes, and Cancel keeps xschem" \
    [list $::t_pressed $b6v $::t_mb [lindex [t_cols $GRUN] 0] [winfo exists .]] \
    [list {{A point of a campaign is being run again.} 0 0} stopped \
          [list [list asksave [list "# stopped while it ran (shown as not run): shard-0001 shard-0002"] {}]] \
          {shard-0001 - - -} 1]
  ## B6b (the closing pass): ...AND THE SESSION WINDOW SAYS IT, as after the form's own
  ## Stop of a campaign with no failed point: Ready on green, no line.
  check "B6b after that Cancel the session window, which read Error with a sentence before the\
 point was run again, reads what it reads after the form's own Stop: Ready on green, no line" \
    [list $b6was [t_stat] [$gtop.status.stat cget -background] [ase::ui::status_why_text $gkey]] \
    [list {{Status: Error} 1} {Status: Ready} Green {}]
  ## B6c (the closing pass): ...AND Error WHEN A POINT OF THE CAMPAIGN FAILED, as after the
  ## form's own Stop (row W2). The third row is run again and fails (the session window
  ## kept its green Ready then: Re-run Point never wrote the word; SINCE ISSUE 1965 the
  ## status follows the index after every Re-run Point, so it reads Error here
  ## already); the fourth is run again, slowed, and stopped. B6b above reads the same on the code before this pass
  ## (the entry gives back the green Ready that stood); this row does not.
  t_errors [list shard-0003 "Error: no such model"]
  catch {file delete $SLOWF}
  catch {$RES.tv selection set [lindex [$RES.tv children {}] 2]} ; update
  t_ans ase::ui::campres_rerun $gkey ; update
  t_errors {}
  set b6cwas [list [lindex [lindex [t_cols $GRUN] 2] 1] [t_stat]]
  catch {$RES.tv selection set [lindex [$RES.tv children {}] 3]} ; update
  t_wr $SLOWF 2 ; catch {file delete $TALLY}
  set ::t_pressed {} ; set ::t_press0 [clock milliseconds]
  proc ::t_press {} {
    if {$::t_pressed ne {}} { return }
    if {![catch {ase::campaign_under_way} u] && $u ne {} && [dict get $u what] eq {point} && [dict get $u sim]} {
      set ::t_pressed [t_ans apply {{} { return [expr {[ase::ui::camp_stop $::gkey] ne {}}] }}]
      return
    }
    if {[clock milliseconds] - $::t_press0 < 60000} { after 30 ::t_press }
  }
  after 30 ::t_press
  set b6c [t_ans ase::ui::campres_rerun $gkey] ; update
  catch {file delete $SLOWF}
  check "B6c with a failed row in the campaign (the third, run again), the fourth run again and\
 stopped: the session window reads Error on red, as after the form's own Stop when a point failed" \
    [list $b6cwas $::t_pressed [t_stat] [$gtop.status.stat cget -background]] \
    [list {1 {Status: Error}} 1 {Status: Error} red]
  catch {destroy $RES}

  ## B7 (the repair pass): `Let it finish`, THEN THE CLOSE BUTTON AGAIN WHEN THE CAMPAIGN
  ## HAS ENDED: no box; the close goes on as at any other time (here to the editor's
  ## question about the unsaved edit, answered Cancel).
  set ::t_mb {}
  t_bench $GRUN [t_axis {1 2}] $MEAS
  t_open
  t_wr $SLOWF 1 ; catch {file delete $TALLY}
  t_when_point 1 {
    uplevel #0 [wm protocol . WM_DELETE_WINDOW] ; update
    set b .asecampquit
    if {![winfo exists $b]} { return NOBOX }
    t_click $b.btns.finish
    return [list [winfo exists $b] [llength $::t_mb]]
  }
  set b7 [t_ans ase::ui::camp_run $gkey] ; update
  catch {file delete $SLOWF}
  set b7a [list [t_prog] [llength $::t_mb]]
  uplevel #0 [wm protocol . WM_DELETE_WINDOW] ; update
  check "B7 'Let it finish', the campaign ends by itself, and the close button pressed again:\
 no box, the editor's own question comes once (Cancel), xschem stays" \
    [list $::t_pressed $b7a [winfo exists .asecampquit] [llength $::t_mb] [lindex [lindex $::t_mb 0] 0] [winfo exists .]] \
    [list {0 0} [list "2 of 2 done — 2 ran, 0 failed" 0] 0 1 asksave 1]
  ## B8 (the closing pass): AT THE BOUND. The close does not wait for ever for what it
  ## stopped (here the wait is none at all, and the row holds the stack as a slow
  ## machine would): the close goes on with the campaign still under way, and the
  ## index names the stopped point when the editor's question comes.
  set ::t_mb {}
  set b8wait [info body ase::ui::campquit_close_wait_ms]
  proc ase::ui::campquit_close_wait_ms {} { return 0 }
  t_bench $GRUN [t_axis {1 2 3 4}] $MEAS
  t_open
  t_wr $SLOWF 2 ; catch {file delete $TALLY}
  t_when_point 2 {
    uplevel #0 [wm protocol . WM_DELETE_WINDOW] ; update
    set b .asecampquit
    if {![winfo exists $b]} { return NOBOX }
    t_click $b.btns.close
    t_until {expr {[llength $::t_mb] > 0}} 8000
    return [llength $::t_mb]
  }
  set b8 [t_ans ase::ui::camp_run $gkey] ; update
  catch {file delete $SLOWF}
  proc ase::ui::campquit_close_wait_ms {} $b8wait
  set b8q [lindex $::t_mb 0]
  check "B8 'Stop it and close' when the close does not wait: the editor's question comes with\
 the campaign still under way, and the index already names the stopped point; after Cancel\
 the campaign ends stopped, as ever" \
    [list $::t_pressed [lrange $b8q 0 1] [expr {[lindex $b8q 2] ne {}}] [t_prog] [winfo exists .]] \
    [list 1 [list asksave [list "# stopped while it ran (shown as not run): shard-0002"]] 1 \
          "stopped after 1 of 4 — 0 failed, 1 stopped" 1]
  rename ::tk_messageBox {} ; rename ::t_real_mb ::tk_messageBox
  rename ::ask_save {} ; rename ::t_real_ask_save ::ask_save
  check "B4 nothing raised in the background" $::t_bg {}
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
