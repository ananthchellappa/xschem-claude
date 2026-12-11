## test_ase_campaign_rerun_running_dash_1985.tcl -- issue 1985: `Re-run Point`: the
## status bar reads Running while the point runs again, its row reads `-` from the
## start (in the index file on disk too), and a re-run over the table of a larger
## campaign is refused before anything is written.
##
## Run:  tests/headless/run_suites.sh [--nogui] test_ase_campaign_rerun_running_dash_1985
##
## WHAT THE USER MET (issue 1965, Open 4, 8 and 9; issue 1964, Open 5).
##  1. While `Re-run Point` ran its point the session window kept the word that stood:
##     `Status: Ready` on green over a simulator at work.
##  2. Until the point had ended its row kept the earlier exit code and named the
##     earlier results file, which was removed when the point started; a `kill` of
##     xschem meanwhile left the index file so.
##  3. `Re-run Point` of a row the session's campaign has, over the table of a larger
##     campaign, wrote the table anew with the campaign's rows only: the other rows
##     went from the table and nothing was said.
## Rows C read the index file on disk (both arms); rows D press in the windows.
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
set scratch [test_scratch rerun1985]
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
## pass 2: a point is HELD for as long as this file is there (a minute at most): a row
## that reads "while the simulator runs" removes it when it has read, so a loaded
## machine cannot make the reading late (t_when_point removes it by itself)
set HOLDF [file join $scratch holdpt]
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
if [ $pt = 1 ] && [ -f @HOLDF@ ]; then
  n=0
  while [ -f @HOLDF@ ] && [ $n -lt 600 ]; do sleep 0.1; n=`expr $n + 1`; done
fi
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
echo CAMP1985-STUB-RAN
exit 0
}
t_wr [file join $BIN campsim] \
  [string map [list @RAW@ $RAWF @TALLY@ $TALLY @SLOWF@ $SLOWF @HOLDF@ $HOLDF @SLOWRUN@ $SLOWRUN \
                    @MEASV@ $MEASV @ERRD@ $ERRD] $STUB] 0755
catch {ase::sim_register camp1985 [file join $BIN campsim]}
catch {ase::sim_select camp1985}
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
  dict set st sim_entry {name camp1985}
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
      catch {file delete $::HOLDF}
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
## 1 when `line` was among what the Command window was told
proc t_told {line} { return [expr {[lsearch -exact $::t_echo $line] >= 0}] }

set SIM ngspice
set STOPLINE "# stopped while it ran (shown as not run): shard-0001"

## ── C: THE INDEX FILE ON DISK (both arms) ───────────────────────────────────────
## C1: THE ROW READS `-` FROM THE MOMENT THE POINT IS STARTED AGAIN. A campaign of two
## points to its end; the first run again, slowed. While its simulator runs the index
## file ON DISK is read (what a `kill` of xschem would leave): the row read the earlier
## exit code and named a results file that was gone. When the point ends: its new figures.
set R1 [t_newdir r1]
set st [t_bench $R1 [t_axis {1 2}] $MEAS]
t_wr $MEASV 5
catch {file delete $SLOWF} ; catch {file delete $TALLY}
t_ans ase::campaign_run $SIM $st $NL {} $gkey
set c1before [lindex [t_cols $R1] 0]
t_wr $MEASV 7
t_wr $HOLDF 1 ; catch {file delete $TALLY}
## what Histogram and Scatter of Campaign Results take from the table on disk: {the
## values of the measurement's column, the points of measurement over axis}
proc t_plots {st} {
  set rows [ase::campaign_index_read $st]
  return [list [dict get [ase::stat_summary [ase::stat_column $rows vavg]] n] \
            [llength [ase::stat_pairs $rows rload vavg]]]
}
t_when_point 1 {
  global R1 st
  set ::c1plots [t_plots $st]
  return [list [lindex [t_cols $R1] 0] [t_index_stopline $R1] \
            [file exists [file join $R1 campaign shard-0001 bench_ase.raw]]]
}
set c1plots0 [t_plots $st]
set ::c1plots {}
set c1 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
catch {file delete $HOLDF}
set c1v {} ; catch {set c1v [dict get $c1 status]}
check "C1 a point of a finished campaign run again, slowed: while its simulator runs the index\
 file on disk reads - in its row and names it as stopped while it ran (its earlier results file\
 is gone); when the point has ended the row holds the new figures and no point is named" \
  [list $c1before $::t_pressed $c1v [lindex [t_cols $R1] 0] [t_index_stopline $R1]] \
  [list {shard-0001 0 shard-0001/bench_ase.raw 5} [list {shard-0001 - - -} [list $STOPLINE] 0] \
        done {shard-0001 0 shard-0001/bench_ase.raw 7} {}]

## C1b: A `-` IS NOT A VALUE. What Histogram and Scatter take from the table: both
## points before, the other point alone while the first runs again, both after.
check "C1b Histogram and Scatter of the table: two values and two points before the re-run, one\
 and one while the point runs again (its - is not a value), two and two after" \
  [list $c1plots0 $::c1plots [t_plots $st]] [list {2 2} {1 1} {2 2}]

## C2: A POINT RUN AGAIN THAT FAILS: `-` while it runs, its exit code after.
t_errors [list shard-0001 "stand-in: no convergence"]
t_wr $HOLDF 1 ; catch {file delete $TALLY}
t_when_point 1 { global R1 ; return [lindex [t_cols $R1] 0] }
set c2 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
catch {file delete $HOLDF} ; t_errors {}
check "C2 the same point run again with a simulator that fails: - while it runs, exit code 1\
 and no results file after" \
  [list $::t_pressed [lindex [t_cols $R1] 0]] [list {shard-0001 - - -} {shard-0001 1 - -}]

## C4: A RE-RUN THAT RAISES BEFORE THE SIMULATOR STARTS LEAVES THE INDEX AS IT WAS (the
## point's netlist cannot be written: its earlier results file is still there, so the
## earlier row is what is true). A guard of this change's own write before the run.
t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey
set c4idx [t_rd [file join $R1 campaign index.tsv]]
set c4files [glob -nocomplain -directory [file join $R1 campaign shard-0001] *.spice]
foreach f $c4files { file attributes $f -permissions 0444 }
catch {file delete $TALLY}
set c4 [t_ans ase::campaign_rerun $SIM $st $NL 0 $gkey]
foreach f $c4files { file attributes $f -permissions 0644 }
## (issue 2016: what is raised is the sentence with the cure, no longer the system's
## `permission denied`; the table is put back as before. Issue 2057: the sentence of a
## point's folder ends with its one cure, the session's run directory is not named)
check "C4 the point's netlist cannot be written, so the re-run raises before the simulator\
 starts, in the sentence that names the file and the cure: no deck was handed over, the results\
 file is still there and the index file reads what it read" \
  [list [string match {RAISED:ase: *.spice cannot be written, the file is read-only: make it writable or delete it} $c4] [lindex [t_tally] 0] \
        [file exists [file join $R1 campaign shard-0001 bench_ase.raw]] \
        [expr {[t_rd [file join $R1 campaign index.tsv]] eq $c4idx}]] \
  [list 1 0 1 1]

## C3: A RE-RUN OVER THE TABLE OF A LARGER CAMPAIGN IS REFUSED BEFORE ANYTHING IS WRITTEN.
## A campaign of three points to its end, the session's campaign then set to two, the
## first point run again: the index was written anew with two rows and nothing said.
set R3 [t_newdir r3]
set st3 [t_bench $R3 [t_axis {1 2 3}] $MEAS]
catch {file delete $TALLY}
t_ans ase::campaign_run $SIM $st3 $NL {} $gkey
set c3idx [t_rd [file join $R3 campaign index.tsv]]
set st2 [t_bench $R3 [t_axis {1 2}] $MEAS]
catch {file delete $TALLY}
set c3 [t_ans ase::campaign_rerun $SIM $st2 $NL 0 $gkey]
check "C3 a table of three points, the campaign set to two, its first point run again from a\
 script: refused with the reason, no deck handed to the simulator, the index file as it was" \
  [list $c3 [lindex [t_tally] 0] [expr {[t_rd [file join $R3 campaign index.tsv]] eq $c3idx}] \
        [llength [t_cols $R3]]] \
  [list "RAISED:ase: the campaign's table has 3 points and the campaign has 2 now, so running its point 1 again would drop the table's point 3: set the campaign up as it ran, or run the campaign for a new table" 0 1 3]

## C3a: THE ROWS THAT WOULD GO ARE NAMED AS THEY ARE: one, two, more.
check "C3a the refusal names the rows that would be dropped: one row, two rows, several" \
  [list [ase::campaign_rerun_dropped 2 3] [ase::campaign_rerun_dropped 1 3] [ase::campaign_rerun_dropped 2 6]] \
  [list {point 3} {points 2 and 3} {points 3 to 6}]

## C3b: THE NEIGHBOURS STILL RUN. A table of two points and a campaign of three (the
## campaign was enlarged): the point runs and the table has three rows, as before.
set R3b [t_newdir r3b]
set st2 [t_bench $R3b [t_axis {1 2}] $MEAS]
t_ans ase::campaign_run $SIM $st2 $NL {} $gkey
set st3 [t_bench $R3b [t_axis {1 2 3}] $MEAS]
set c3b [t_ans ase::campaign_rerun $SIM $st3 $NL 0 $gkey]
set c3bv {} ; catch {set c3bv [dict get $c3b status]}
check "C3b a table of two points and a campaign of three: the first point runs again and the\
 table has three rows, the third not run (not refused: no row of the table is lost)" \
  [list $c3bv [llength [t_cols $R3b]] [lindex [t_cols $R3b] 2]] [list done 3 {shard-0003 - - -}]

## C5 (pass 2): A TABLE RUN WITH OTHER AXIS VALUES, THE SAME COUNT. A campaign over 1 and
## 2 to its end; the axis set to 50 and 60; the first point run again: it ran at 50 and
## the second row then read 60 over the results simulated at 2. Refused before
## anything is written.
set R5 [t_newdir r5]
set st5 [t_bench $R5 [t_axis {1 2}] $MEAS]
t_wr $MEASV 5 ; catch {file delete $TALLY}
t_ans ase::campaign_run $SIM $st5 $NL {} $gkey
set c5idx [t_rd [file join $R5 campaign index.tsv]]
set st5b [t_bench $R5 [t_axis {50 60}] $MEAS]
catch {file delete $TALLY}
set c5 [t_ans ase::campaign_rerun $SIM $st5b $NL 0 $gkey]
check "C5 a table run over 1 and 2, the campaign set to 50 and 60, its first point run again from a\
 script: refused with the reason, no deck handed over, the index file as it was, the second row\
 still reads the value it was run with" \
  [list $c5 [lindex [t_tally] 0] [expr {[t_rd [file join $R5 campaign index.tsv]] eq $c5idx}] \
        [lindex [t_index $R5] 1]] \
  [list "RAISED:ase: the campaign's table was run with rload=1 at its point 1 and the campaign has rload=50 there now, so the table is not this campaign's and its point 1 cannot be run again: set the campaign up as it ran, or run the campaign for a new table" 0 1 {shard-0002 2 0 shard-0002/bench_ase.raw 5}]
## C5b: the same values written another way are the same campaign: it runs.
set st5c [t_bench $R5 [t_axis {1.0 2}] $MEAS]
set c5b [t_ans ase::campaign_rerun $SIM $st5c $NL 0 $gkey]
set c5bv {} ; catch {set c5bv [dict get $c5b status]}
check "C5b the axis typed as 1.0 and 2 over a table run with 1 and 2: the same campaign, the point runs" $c5bv done

## C5c, C5d, C5e (pass 3): THE VALUES ARE COMPARED AS THE SIMULATOR READS THEM (issue 1931).
## A campaign run, the first value typed another way, the first point run again:
## {what the re-run answered, the decks handed over}.
proc t_retyped {name was now} {
  global SIM NL gkey MEAS TALLY
  set d [t_newdir $name]
  set s1 [t_bench $d [t_axis $was] $MEAS]
  t_ans ase::campaign_run $SIM $s1 $NL {} $gkey
  set s2 [t_bench $d [t_axis $now] $MEAS]
  catch {file delete $TALLY}
  set r [t_ans ase::campaign_rerun $SIM $s2 $NL 0 $gkey]
  if {![string match RAISED:* $r]} { catch {set r [dict get $r status]} }
  return [list $r [lindex [t_tally] 0]]
}
check "C5c a table run with 1k, the axis typed as 1000: the same value to the simulator, the point runs" \
  [t_retyped r5c {1k 2} {1000 2}] {done 1}
check "C5d a table run with 08, the axis typed as 8: the same value (zeros in front are decimal), the point runs" \
  [t_retyped r5d {08 2} {8 2}] {done 1}
check "C5e a table run with 010, the axis typed as 8: 010 is ten to the simulator, so it is refused\
 and nothing runs" \
  [t_retyped r5e {010 2} {8 2}] \
  [list "RAISED:ase: the campaign's table was run with rload=010 at its point 1 and the campaign has rload=8 there now, so the table is not this campaign's and its point 1 cannot be run again: set the campaign up as it ran, or run the campaign for a new table" 0]

## C6 (pass 2): AN INDEX FILE THAT CANNOT BE WRITTEN IS FOUND BEFORE THE RUN. The point ran,
## and the write at its end raised with no cure named.
set R6 [t_newdir r6]
set st6 [t_bench $R6 [t_axis {1 2}] $MEAS]
catch {file delete $TALLY}
t_ans ase::campaign_run $SIM $st6 $NL {} $gkey
set ip6 [file join $R6 campaign index.tsv]
set c6idx [t_rd $ip6]
file attributes $ip6 -permissions 0444
catch {file delete $TALLY}
set c6 [t_ans ase::campaign_rerun $SIM $st6 $NL 0 $gkey]
file attributes $ip6 -permissions 0644
set c6v [list $c6 [lindex [t_tally] 0] [file exists [file join $R6 campaign shard-0001 bench_ase.raw]] \
           [expr {[t_rd $ip6] eq $c6idx}]]
set c6b [t_ans ase::campaign_rerun $SIM $st6 $NL 0 $gkey]
catch {lappend c6v [dict get $c6b status]}
check "C6 the index file read-only, a point run again from a script: refused before the run with the\
 file's name and the cure, no deck handed over, the results file still there, the index as it was;\
 the file made writable: the point runs" \
  $c6v [list "RAISED:ase: the campaign's table $ip6 cannot be written, so its point 1 is not run again (how it ended could not be filed): make that file writable, then run the point again" 0 1 1 done]

## ── D: THE WINDOWS ─────────────────────────────────────────────────────────────
if {![info exists ::has_x] || [info commands winfo] eq {}} {
  puts "skip: D1 D2 D2b D3 D4 D5 D5b D5c D6 D7 D8 D8b D9 D9b D9c D10 D11 D12 the status word while a point runs again, the row of the table, a refusal said meanwhile, the stop, the failure, the larger table refused in the windows and its two cures, nothing raised (no DISPLAY)"
} else {
  set GRUN [t_newdir grun]
  t_bench $GRUN [t_axis {1 2}] $MEAS
  ase::open_state glib bench ngspice_state1
  update
  set gtop [ase::ui::window_for $gkey]
  if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
  set gw $gtop.camp
  set RES $gtop.campres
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
  proc t_stat {} { global gtop ; return [list [$gtop.status.stat cget -text] [$gtop.status.stat cget -background]] }
  proc t_resline {} {
    global gtop
    set t [$gtop.campres.run cget -text]
    regsub {written [-0-9]+ [:0-9]+:} $t {written WHEN:} t
    return $t
  }
  proc t_results {} {
    global gkey RES
    if {![winfo exists $RES]} { catch {ase::ui::campaign_results $gkey} }
    t_until [list winfo ismapped $RES] 8000 ; update
    catch {ase::ui::campres_refresh $gkey} ; update
  }
  proc t_pick {k} { global RES ; catch {$RES.tv selection set [lindex [$RES.tv children {}] $k]} ; update }
  ## the cells of row `k` of the table as the window shows them
  proc t_tvrow {k} {
    global RES
    set it [lindex [$RES.tv children {}] $k]
    return [concat [list [$RES.tv item $it -text]] [$RES.tv item $it -values]]
  }
  ## of row `k` as shown: {a cell reads -, a cell names a results file}
  proc t_tvsays {k} {
    set row [t_tvrow $k]
    return [list [expr {[lsearch -exact $row -] >= 0}] [expr {[lsearch -glob $row *bench_ase.raw] >= 0}]]
  }
  proc t_inview {w} {
    update idletasks
    set t [winfo toplevel $w]
    set x0 [winfo rootx $w] ; set y0 [winfo rooty $w]
    set x1 [expr {$x0 + [winfo width $w]}] ; set y1 [expr {$y0 + [winfo height $w]}]
    return [expr {[winfo ismapped $w] && $x0 >= [winfo rootx $t] && $y0 >= [winfo rooty $t]
                  && $x1 <= [winfo rootx $t] + [winfo width $t] && $y1 <= [winfo rooty $t] + [winfo height $t]
                  && $x1 <= [winfo screenwidth .] && $y1 <= [winfo screenheight .] && $x0 >= 0 && $y0 >= 0}]
  }
  set ::t_bg {}
  proc ::bgerror {msg} { lappend ::t_bg $msg }
  set SIMMENU $gtop.mb.sim
  ## a second session window on the same bench
  library_new_view glib bench ngspice_state2 ngspice_state2
  set gkey2 [ase::session_key glib bench ngspice_state2]
  ase::session_open $gkey2 [file normalize [xschem cellview_path glib/bench ngspice_state2]]
  ase::open_state glib bench ngspice_state2 ; update
  set gtop2 [ase::ui::window_for $gkey2]
  proc t_stat2 {} { global gtop2 ; return [$gtop2.status.stat cget -text] }

  ## D1: THE BAR READS `Status: Running` WHILE THE POINT RUNS AGAIN, AND ITS ROW READS `-`.
  ## A campaign of two points to its end in the form (Ready on green); the first row
  ## selected, Re-run Point, slowed. While the simulator runs: the status word and its
  ## colour, the row as the table shows it, the index on disk, the line above the
  ## table, the form's line, the second session window. When the point has ended:
  ## the table's word (the seventh round's rule) and the new figures.
  t_open
  catch {file delete $SLOWF} ; catch {file delete $TALLY} ; t_wr $MEASV 5
  t_ans ase::ui::camp_run $gkey ; update
  t_results ; t_pick 0
  set d1before [list [t_stat] [t_tvsays 0]]
  set d1stat2 [t_stat2]
  t_wr $HOLDF 1 ; catch {file delete $TALLY} ; t_wr $MEASV 7
  t_when_point 1 {
    global GRUN RES
    update
    return [list [t_stat] [t_tvsays 0] [lindex [t_cols $GRUN] 0] \
              [expr {[$RES.run cget -text] eq [ase::ui::lbl_campres_again 1 2]}] [t_prog] \
              [expr {[t_stat2] eq $::d1stat2}]]
  }
  set d1 [t_ans ase::ui::campres_rerun $gkey] ; update
  catch {file delete $HOLDF}
  check "D1 Re-run Point of the first of two points, slowed. Before: Ready on green, the row names\
 its results file. While the simulator runs: Status: Running on orange, the row of the table reads\
 - and names no results file, the index on disk the same, the line above the table and the form's\
 line say the point is being run again, the second session window reads what it read. After: Ready\
 on green, the row's new figures, the line counts 2 of 2" \
    [list $d1before $::t_pressed [t_stat] [t_tvsays 0] [lindex [t_cols $GRUN] 0] [t_resline]] \
    [list {{{Status: Ready} Green} {0 1}} \
          [list {{Status: Running} orange} {1 0} {shard-0001 - - -} 1 "point 1 of 2 — running again" 1] \
          {{Status: Ready} Green} {0 1} {shard-0001 0 shard-0001/bench_ase.raw 7} \
          "The run written WHEN: 2 of 2 points ran, 0 failed."]

  ## D2: A REFUSAL SAID MEANWHILE LEAVES `Running`. While the point runs again `Load
  ## State` is refused (the one check of the entries, ase::ui::camp_busy): its sentence
  ## stands over the bar and the word stays Running, as during a campaign; when the
  ## point has ended the sentence is gone and the word is the table's.
  t_pick 0
  t_wr $HOLDF 1 ; catch {file delete $TALLY}
  t_when_point 1 {
    global gkey
    set why [ase::ui::camp_busy $gkey loadstate] ; update
    return [list [expr {$why ne {}}] [expr {[ase::ui::status_why_up $gkey] eq $why}] [t_stat]]
  }
  set d2 [t_ans ase::ui::campres_rerun $gkey] ; update
  catch {file delete $HOLDF}
  check "D2 Load State refused while the point runs again: its sentence stands over the status bar\
 and the word stays Running on orange; after the point: no sentence, Ready on green" \
    [list $::t_pressed [ase::ui::status_why_up $gkey] [t_stat]] \
    [list [list 1 1 {{Status: Running} orange}] {} {{Status: Ready} Green}]

  ## D2b: A SENTENCE THAT REFUSES WITH `Error` MEANWHILE GIVES `Running` BACK. A second
  ## Re-run Point while the point runs is refused as during a campaign (Error and its
  ## sentence); when an entry that works lifts it (ase::ui::entry_done), the word is
  ## Running again: it was the Ready of before the press.
  t_pick 0
  t_wr $HOLDF 1 ; catch {file delete $TALLY}
  t_when_point 1 {
    global gkey
    set r [t_ans ase::ui::campres_rerun $gkey] ; update
    set o [list [expr {[dict exists $r status] ? [dict get $r status] : $r}] [lindex [t_stat] 0] \
             [expr {[ase::ui::status_why_up $gkey] ne {}}]]
    ase::ui::entry_done $gkey ; update
    lappend o [t_stat] [ase::ui::status_why_up $gkey]
    return $o
  }
  set d2b [t_ans ase::ui::campres_rerun $gkey] ; update
  catch {file delete $HOLDF}
  set d2bv {} ; catch {set d2bv [dict get $d2b status]}
  check "D2b a second Re-run Point while the point runs: refused, Error and its sentence; lifted by\
 an entry that works: Running on orange and no sentence; the point then ends: Ready on green" \
    [list $::t_pressed $d2bv [ase::ui::status_why_up $gkey] [t_stat]] \
    [list [list busy {Status: Error} 1 {{Status: Running} orange} {}] done {} {{Status: Ready} Green}]

  ## D3: STOPPED BY Simulation > `Stop`: Running until then, the table's word after (a
  ## stopped point is not a failed one: issue 1946), the row reads -.
  t_pick 0
  t_wr $HOLDF 1 ; catch {file delete $TALLY}
  t_when_point 1 {
    global SIMMENU
    set s [t_stat]
    $SIMMENU invoke [$SIMMENU index [ase::ui::lbl_stop]]
    update
    return $s
  }
  set d3 [t_ans ase::ui::campres_rerun $gkey] ; update
  catch {file delete $HOLDF}
  set d3v {} ; catch {set d3v [dict get $d3 status]}
  check "D3 the point run again and stopped with Simulation > Stop: Running on orange until the\
 stop; then Ready on green, the row reads -, Campaign Results counts one stopped point" \
    [list $::t_pressed $d3v [t_stat] [lindex [t_cols $GRUN] 0] [t_resline]] \
    [list {{Status: Running} orange} stopped {{Status: Ready} Green} {shard-0001 - - -} \
          "The run written WHEN: 1 of 2 points ran, 0 failed, 1 stopped while it ran (shown as -)."]

  ## D4: THE POINT RUN AGAIN FAILS: Running while it runs, Error on red after (the table
  ## has a failed point).
  t_pick 0
  t_errors [list shard-0001 "stand-in: no convergence"]
  t_wr $HOLDF 1 ; catch {file delete $TALLY}
  t_when_point 1 { return [t_stat] }
  t_ans ase::ui::campres_rerun $gkey ; update
  catch {file delete $HOLDF} ; t_errors {}
  check "D4 the point run again with a simulator that fails: Running on orange while it runs,\
 Error on red after, its row reads exit code 1" \
    [list $::t_pressed [t_stat] [lindex [t_cols $GRUN] 0]] \
    [list {{Status: Running} orange} {{Status: Error} red} {shard-0001 1 - -}]

  ## D5: THE TABLE OF A LARGER CAMPAIGN, IN THE WINDOWS. A campaign of three points to
  ## its end; the axis set to two values; the first row selected, Re-run Point. The
  ## table was left with two rows and nothing was said.
  t_bench $GRUN [t_axis {1 2 3}] $MEAS
  t_open
  t_click $gw.btns2.run ; update
  catch {ase::ui::campres_refresh $gkey} ; update
  set d5idx [t_rd [file join $GRUN campaign index.tsv]]
  set d5was [t_stat]
  t_bench $GRUN [t_axis {1 2}] $MEAS
  t_pick 0
  catch {file delete $TALLY}
  set d5 [t_echoed [list ase::ui::campres_rerun $gkey]] ; update
  set D5 "ase: the table has 3 points and this session's campaign has 2 now, so running the table's point 1 again would drop the table's point 3: set the campaign up as it ran in Simulation > Campaign… and press OK, then press Re-run Point again; or press Run Campaign there for a new table, select a point of it and press Re-run Point"
  check "D5 Re-run Point of the first row of a table of three points in a session whose campaign\
 has two: refused with both cures, over the status bar and whole in view above the table;\
 nothing ran, the index file is as it was and has its three rows" \
    [list [t_told $D5] [ase::ui::status_why_up $gkey] [$RES.run cget -text] [t_inview $RES.run] \
          [expr {[winfo reqwidth $RES.run] <= [winfo width $RES]}] \
          [lindex [t_tally] 0] [expr {[t_rd [file join $GRUN campaign index.tsv]] eq $d5idx}] \
          [llength [t_cols $GRUN]] [lindex [t_stat] 0]] \
    [list 1 $D5 $D5 1 1 0 1 3 {Status: Error}]

  ## D5b: THE FIRST CURE, FOLLOWED: the campaign set up as it ran (three values): the
  ## sentence goes from both windows and the word is what it was; Re-run Point again runs
  ## the point and the table keeps its three rows.
  t_bench $GRUN [t_axis {1 2 3}] $MEAS
  update
  set d5lift [list [ase::ui::status_why_up $gkey] [expr {[t_stat] eq $d5was}] [expr {[$RES.run cget -text] eq $D5}]]
  t_pick 0
  set d5b [t_ans ase::ui::campres_rerun $gkey] ; update
  set d5bv {} ; catch {set d5bv [dict get $d5b status]}
  check "D5b the campaign set up as it ran: the sentence goes from both windows and the status is\
 what it was before the press; Re-run Point again: the point runs, the table has three rows" \
    [list $d5lift $d5bv [llength [t_cols $GRUN]] [t_resline] [t_stat]] \
    [list {{} 1 0} done 3 "The run written WHEN: 3 of 3 points ran, 0 failed." {{Status: Ready} Green}]

  ## D5c: THE OTHER CURE, FOLLOWED AS WRITTEN: two values again, the first row refused
  ## again; Run Campaign in the form writes a new table of two points; a point of it
  ## selected, Re-run Point runs it.
  t_bench $GRUN [t_axis {1 2}] $MEAS
  t_pick 0
  t_ans ase::ui::campres_rerun $gkey ; update
  set d5c [list [expr {[ase::ui::status_why_up $gkey] eq $D5}]]
  t_open
  t_click $gw.btns2.run ; update
  catch {ase::ui::campres_refresh $gkey} ; update
  lappend d5c [llength [t_cols $GRUN]] [ase::ui::status_why_up $gkey] [t_resline]
  t_pick 0
  set d5cr [t_ans ase::ui::campres_rerun $gkey] ; update
  catch {lappend d5c [dict get $d5cr status]}
  lappend d5c [llength [t_cols $GRUN]] [t_stat]
  check "D5c the first row refused again; Run Campaign pressed in the form: a new table of two\
 points and the sentence gone; Re-run Point of its first row runs" \
    $d5c [list 1 2 {} "The run written WHEN: 2 of 2 points ran, 0 failed." done 2 {{Status: Ready} Green}]

  ## D6: A ROW PAST THE LAST POINT IS STILL REFUSED IN ITS OWN WORDS (issue 1965), not
  ## in the new ones.
  t_bench $GRUN [t_axis {1}] $MEAS
  t_pick 1
  t_ans ase::ui::campres_rerun $gkey ; update
  check "D6 the second row of a table of two points with a campaign of one point: refused as a\
 row the campaign does not have, in the sentence of issue 1965" \
    [string match "ase: the table's point 2 is not a point of this session's campaign, which has 1 point now*" [ase::ui::status_why_up $gkey]] 1
  t_bench $GRUN [t_axis {1 2}] $MEAS ; update

  ## D8: A RE-RUN THAT RAISES BEFORE THE SIMULATOR STARTS DOES NOT LEAVE `Running`. The
  ## point's netlist cannot be written: the reason is said (Error and its sentence), the
  ## index file reads what it read, and when an entry that works lifts the sentence
  ## the word is the one of the press, not Running. A guard of this change.
  t_pick 0
  t_ans ase::ui::campres_rerun $gkey ; update
  set d8was [t_stat]
  set d8idx [t_rd [file join $GRUN campaign index.tsv]]
  set d8files [glob -nocomplain -directory [file join $GRUN campaign shard-0001] *.spice]
  foreach f $d8files { file attributes $f -permissions 0444 }
  t_pick 0
  catch {file delete $TALLY}
  t_ans ase::ui::campres_rerun $gkey ; update
  foreach f $d8files { file attributes $f -permissions 0644 }
  ## (issue 2016: the sentence with the cure, no longer the system's `permission denied`)
  set d8 [list [lindex [t_stat] 0] [string match {ase: *.spice cannot be written, the file is read-only: make it writable or delete it} [ase::ui::status_why_up $gkey]] \
            [lindex [t_tally] 0] [expr {[t_rd [file join $GRUN campaign index.tsv]] eq $d8idx}]]
  ase::ui::entry_done $gkey ; update
  lappend d8 [expr {[t_stat] eq $d8was}] [ase::ui::status_why_up $gkey]
  check "D8 the point's netlist cannot be written: Re-run Point says why with Error, nothing ran, the\
 index file reads what it read; the sentence lifted by an entry that works: the status of before\
 the press and no sentence" \
    $d8 [list {Status: Error} 1 0 1 1 {}]

  ## D8b (the second commit of the join J1): AFTER THE POINT HAS ENDED NO LIFT WRITES `Running`.
  ## Another entry says a failure while the point runs again (issue 1940's way,
  ## ase::ui::entry_refused: what a Find in design that fails calls), and notes the
  ## `Running` it stands over. The point then runs to its end and the write of the index
  ## raises (the file made read-only while the simulator ran): the reason took that
  ## record over, and the entry that next worked wrote `Status: Running` on orange with
  ## nothing running. Now what was said while the point ran goes with the point, and the
  ## lift gives back the word of before the press. Then the file is made writable and the
  ## point run again, so the rows below find the table and the bar as D8 left them.
  set d8bidx [file join $GRUN campaign index.tsv]
  t_pick 0
  set d8bwas [t_stat]
  t_wr $HOLDF 1 ; catch {file delete $TALLY}
  t_when_point 1 {
    global gkey d8bidx
    ase::ui::entry_refused $gkey "ase: a sentence of another entry, said while the point runs again" ; update
    set o [list [lindex [t_stat] 0] [ase::ui::status_why_up $gkey]]
    ase::ui::entry_done $gkey ; update
    lappend o [t_stat]
    ase::ui::entry_refused $gkey "ase: a sentence of another entry, said while the point runs again" ; update
    file attributes $d8bidx -permissions 0444
    return $o
  }
  t_ans ase::ui::campres_rerun $gkey ; update
  catch {file delete $HOLDF}
  set d8bro [expr {![file writable $d8bidx]}]
  file attributes $d8bidx -permissions 0644
  ## issue 2182: the write at the point's end says its sentence with the cure, where it
  ## raised the system's own `couldn't open ...: permission denied` (this leg read that)
  set d8b [list [lindex [t_stat] 0] [string match {ase: the campaign's table * cannot be written, so how its points ended is not filed in it: make that file writable, then run the point, or the campaign, again} [ase::ui::status_why_up $gkey]] [lindex [t_tally] 0]]
  ase::ui::entry_done $gkey ; update
  lappend d8b [expr {[t_stat] eq $d8bwas}] [lindex [t_stat] 0] [ase::ui::status_why_up $gkey]
  if {!$d8bro} {
    puts "skip: D8b the index file is writable although read-only (a privileged user)"
  } else {
    check "D8b another entry's failure said while the point runs again (Error and its sentence; lifted\
 meanwhile: Running on orange, as D2b; said again), then the point ends and its index cannot be\
 written: the reason with Error, the simulator ran once; the sentence lifted by an entry that works:\
 the status of before the press, not Running, and no sentence" \
      [list $::t_pressed $d8b] \
      [list [list {Status: Error} "ase: a sentence of another entry, said while the point runs again" {{Status: Running} orange}] \
            [list {Status: Error} 1 1 1 [lindex $d8bwas 0] {}]]
  }
  t_pick 0
  t_ans ase::ui::campres_rerun $gkey ; update

  ## D9 (pass 2): A TABLE RUN WITH OTHER AXIS VALUES, IN THE WINDOWS. The table of two
  ## points over 1 and 2; the axis set to 50 and 60; the first row, Re-run Point.
  set d9idx [t_rd [file join $GRUN campaign index.tsv]]
  set d9was [t_stat]
  t_bench $GRUN [t_axis {50 60}] $MEAS
  t_pick 0
  catch {file delete $TALLY}
  set d9 [t_echoed [list ase::ui::campres_rerun $gkey]] ; update
  set D9 "ase: the table was run with rload=1 at its point 1 and this session's campaign has rload=50 there now, so the table is not this campaign's and its point 1 cannot be run again: set the campaign up as it ran in Simulation > Campaign… and press OK, then press Re-run Point again; or press Run Campaign there for a new table, select a point of it and press Re-run Point"
  check "D9 Re-run Point of the first row of a table run over 1 and 2 in a session whose campaign is\
 over 50 and 60: refused with both cures, over the status bar and whole in view above the table;\
 nothing ran and the index file is as it was" \
    [list [t_told $D9] [ase::ui::status_why_up $gkey] [$RES.run cget -text] [t_inview $RES.run] \
          [expr {[winfo reqwidth $RES.run] <= [winfo width $RES]}] \
          [lindex [t_tally] 0] [expr {[t_rd [file join $GRUN campaign index.tsv]] eq $d9idx}] [lindex [t_stat] 0]] \
    [list 1 $D9 $D9 1 1 0 1 {Status: Error}]
  ## D9b: THE FIRST CURE, RIGHT AFTER THE REFUSAL: the campaign set up as it ran.
  t_bench $GRUN [t_axis {1 2}] $MEAS
  update
  set d9lift [list [ase::ui::status_why_up $gkey] [expr {[t_stat] eq $d9was}] [expr {[$RES.run cget -text] eq $D9}]]
  t_pick 0
  set d9b [t_ans ase::ui::campres_rerun $gkey] ; update
  set d9bv {} ; catch {set d9bv [dict get $d9b status]}
  check "D9b the campaign set up as it ran: the sentence goes from both windows and the status is\
 what it was; Re-run Point again runs the point and the rows read the values they were run with" \
    [list $d9lift $d9bv [lindex [lindex [t_index $GRUN] 0] 1] [lindex [lindex [t_index $GRUN] 1] 1] [t_stat]] \
    [list {{} 1 0} done 1 2 {{Status: Ready} Green}]
  ## D9c: THE OTHER CURE, RIGHT AFTER THE REFUSAL: Run Campaign for a new table.
  t_bench $GRUN [t_axis {50 60}] $MEAS
  t_pick 0
  t_ans ase::ui::campres_rerun $gkey ; update
  set d9c [list [expr {[ase::ui::status_why_up $gkey] eq $D9}]]
  t_open
  t_click $gw.btns2.run ; update
  catch {ase::ui::campres_refresh $gkey} ; update
  lappend d9c [ase::ui::status_why_up $gkey] [lindex [lindex [t_index $GRUN] 1] 1]
  t_pick 0
  set d9cr [t_ans ase::ui::campres_rerun $gkey] ; update
  catch {lappend d9c [dict get $d9cr status]}
  lappend d9c [lindex [lindex [t_index $GRUN] 0] 1] [t_stat]
  check "D9c the first row refused again; Run Campaign in the form: a new table over 50 and 60, the\
 sentence gone; Re-run Point of its first row runs" \
    $d9c [list 1 {} 60 done 50 {{Status: Ready} Green}]
  t_bench $GRUN [t_axis {1 2}] $MEAS
  t_open
  t_wr $MEASV 5
  t_click $gw.btns2.run ; update
  catch {ase::ui::campres_refresh $gkey} ; update

  ## D10 (pass 2): AN INDEX FILE THAT CANNOT BE WRITTEN, IN THE WINDOWS: said before the
  ## run, with the file's name and the cure; the cure followed: the point runs.
  set ip10 [file join $GRUN campaign index.tsv]
  set d10idx [t_rd $ip10]
  file attributes $ip10 -permissions 0444
  t_pick 0
  catch {file delete $TALLY}
  t_ans ase::ui::campres_rerun $gkey ; update
  set D10 "ase: the table's file $ip10 cannot be written, so point 1 is not run again (how it ended could not be filed): make that file writable, then press Re-run Point again"
  set d10 [list [ase::ui::status_why_up $gkey] [$RES.run cget -text] [lindex [t_stat] 0] [lindex [t_tally] 0] \
             [expr {[t_rd $ip10] eq $d10idx}]]
  file attributes $ip10 -permissions 0644
  t_pick 0
  set d10r [t_ans ase::ui::campres_rerun $gkey] ; update
  catch {lappend d10 [dict get $d10r status]}
  lappend d10 [ase::ui::status_why_up $gkey] [t_stat]
  check "D10 the index file read-only, Re-run Point: refused before the run, the sentence names the\
 file and the cure over the status bar and above the table, nothing ran, the file as it was; the\
 file made writable and Re-run Point pressed again: the point runs, no sentence, Ready on green" \
    $d10 [list $D10 $D10 {Status: Error} 0 1 done {} {{Status: Ready} Green}]

  ## D11 (pass 2): A SECOND SESSION WINDOW ON THE SAME RUN DIRECTORY (two states of one
  ## cell). Its Campaign Results is open. While the first window runs a point again
  ## the second reads, with no hand on it, that the point is being run again and - in
  ## its row; a repaint by its own hand reads the same (it read `1 stopped while it
  ## ran`); when the point has ended it reads the result, with no hand on it.
  proc t_bench2 {rundir sweep meas} {
    global gkey2
    set st [ase::session_state $gkey2]
    dict set st rundir $rundir
    dict set st analyses {{type op enabled 1}}
    dict set st sim_entry {name camp1985}
    dict set st sweep $sweep
    dict set st measurements $meas
    ase::session_update $gkey2 $st
  }
  t_bench2 $GRUN [t_axis {1 2}] $MEAS
  set RES2 $gtop2.campres
  catch {ase::ui::campaign_results $gkey2}
  t_until [list winfo ismapped $RES2] 8000 ; update
  catch {ase::ui::campres_refresh $gkey2} ; update
  proc t_resline2 {} {
    global RES2
    set t [$RES2.run cget -text]
    regsub {written [-0-9]+ [:0-9]+:} $t {written WHEN:} t
    return $t
  }
  proc t_tvrow2 {k} {
    global RES2
    set it [lindex [$RES2.tv children {}] $k]
    return [concat [list [$RES2.tv item $it -text]] [$RES2.tv item $it -values]]
  }
  proc t_tvsays2 {k} {
    set row [t_tvrow2 $k]
    return [list [expr {[lsearch -exact $row -] >= 0}] [expr {[lsearch -glob $row *bench_ase.raw] >= 0}]]
  }
  set d11before [list [t_resline2] [t_tvsays2 0]]
  t_pick 0
  t_wr $HOLDF 1 ; catch {file delete $TALLY} ; t_wr $MEASV 9
  t_when_point 1 {
    global gkey2
    update
    set o [list [t_resline2] [t_tvsays2 0]]
    catch {ase::ui::campres_refresh $gkey2} ; update
    lappend o [t_resline2] [t_tvsays2 0]
    return $o
  }
  set d11 [t_ans ase::ui::campres_rerun $gkey] ; update
  catch {file delete $HOLDF}
  set AG2 "Point 1 of 2 is being run again in another session window ($gkey); its row reads - until the point has ended"
  set DONE2 "The run written WHEN: 2 of 2 points ran, 0 failed."
  check "D11 a second session window on the same run directory, its Campaign Results open: while the\
 first window runs point 1 again it reads that the point is being run again and - in the row, also\
 after a repaint of its own; when the point has ended it reads 2 of 2 points ran and the new figure" \
    [list $d11before $::t_pressed [t_resline2] [t_tvsays2 0] [expr {[lsearch -exact [t_tvrow2 0] 9] >= 0}]] \
    [list [list $DONE2 {0 1}] [list $AG2 {1 0} $AG2 {1 0}] $DONE2 {0 1} 1]

  ## D12 (pass 3): THE WINDOW THAT RUNS THE POINT IS CLOSED MEANWHILE (No at `Save State?`).
  ## The point runs to its end; the second window, with no hand on it, then reads the
  ## result: it went on reading `is being run again` and - (the repaint at the end
  ## asked the closed session for its run directory).
  t_pick 0
  t_wr $HOLDF 1 ; catch {file delete $TALLY} ; t_wr $MEASV 11
  proc ::t_no {} {
    global gtop
    if {[winfo exists $gtop.askclose.btns.no]} { $gtop.askclose.btns.no invoke ; return }
    if {[clock milliseconds] - $::t_no0 < 20000} { after 50 ::t_no }
  }
  t_when_point 1 {
    global gtop
    update
    set o [list [expr {[t_resline2] eq $::AG2}]]
    set ::t_no0 [clock milliseconds]
    after 50 ::t_no
    catch {uplevel #0 [wm protocol $gtop WM_DELETE_WINDOW]} ; update
    lappend o [winfo exists $gtop]
    return $o
  }
  t_ans ase::ui::campres_rerun $gkey ; update
  catch {file delete $HOLDF}
  check "D12 the first session window closed while it runs point 1 again (No at Save State?): the\
 point ends and the index file holds its new figures; the second window, with no hand on it,\
 reads 2 of 2 points ran and the new figure, not that the point is being run again" \
    [list $::t_pressed [t_resline2] [t_tvsays2 0] [expr {[lsearch -exact [t_tvrow2 0] 11] >= 0}] \
          [lindex [t_cols $GRUN] 0]] \
    [list {1 0} $DONE2 {0 1} 1 {shard-0001 0 shard-0001/bench_ase.raw 11}]

  check "D7 nothing raised in the background" $::t_bg {}
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
