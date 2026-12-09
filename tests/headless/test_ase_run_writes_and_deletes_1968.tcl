## Issue 1968: the run directory and the deck.
##   * Netlist > `Recreate` during a run of the session is refused with a sentence, the
##     status word left at `Running`, the netlist and the deck as the run found them
##     (W1, W1b, W5); a script's `Netlist and Run` during a run rewrites nothing (C3).
##   * A `Run` that is refused is refused before anything is deleted: with a read-only
##     deck the last run's results file, plot map, values and run state stay (C2, W3),
##     and `Netlist and Run` then leaves the netlist alone too (C2n).
##   * A `Run` into a run directory that cannot be written, where the files of the last
##     run are still writable, is refused with the sentence that names the cure; before,
##     it appended its plots to the old results file (C1, W2). What the simulator takes
##     is still run: a read-only old results file in a run directory that can be
##     written, a run directory that is not there yet (C1n). Both cures followed (C1c, W2).
##   * Results > `Delete…` that cannot remove a saved result says that the delete
##     failed, with the cure, and leaves the result whole (C4, C4b, C4c, W4).
## THE SECOND PASS (the second reader's findings):
##   * Every refusal of the run's road comes before anything of the last run is deleted:
##     a deck that cannot be rendered (C5) and a co-simulation model that does not build
##     (C6) leave the results file, plot map, values and run state on disk.
##   * A point of a campaign whose own folder cannot be written is refused, and says why
##     in the Campaign form's note, over the status bar and, for Re-run Point, on the line
##     above the table of Campaign Results (W8).
##   * In a second session window on the same results file the line "a simulation is
##     running" goes when that run ends (W7).
##   * During a run, Display with no netlist names a way that works then, and Recreate
##     asked after it leaves `Running`, not the Display's `Error` (W6).
##   * The wording for a delete that left only the empty folder (C4b).
## Rows C* read the core's answer and run on both arms; rows W* read the session window
## on a display, and with none the suite prints one `skip:` line for them. The simulator
## is a stand-in script that APPENDS to its results file, as the real one does.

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
set scratch [test_scratch runwrites1968]
catch {test_sim_registry_isolate}

proc t_ans {args} {
  if {[catch {uplevel #0 $args} r]} { return "RAISED:$r" }
  return $r
}
proc t_wr {path text {perm 0644}} {
  set f [::open $path w] ; puts -nonewline $f $text ; ::close $f
  file attributes $path -permissions $perm
  return $path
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
## what the Command window was told, as {text tag} pairs, since t_hear
set ::t_echo {}
proc t_hear {} { set ::t_echo {} }
proc t_heard {pat} {
  foreach a $::t_echo { if {[string match $pat [lindex $a 0]]} { return 1 } }
  return 0
}


if {[catch {

## ── THE STAND-IN SIMULATOR (as in test_ase_campaign_form_follows_1940) ───────────
set BIN [file join $scratch bin]
file mkdir $BIN
set RAW "Title: campaign stand-in\nDate: Sat Sep 13 00:00:00  2026\nPlotname: Operating Point\nFlags: real\nNo. Variables: 1\nNo. Points: 1\nVariables:\n\t0\tv(a)\tvoltage\nValues:\n 0\t1.000000e+00\n"
set RAWF [t_wr [file join $scratch stub.raw] $RAW]
## A run can be HELD: while the file `hold` is there the stand-in does not end (it
## writes `started` first), so a row acts during a run for as long as it needs and
## then takes the file away. No row waits a fixed time for a run. (The stand-in gives
## up by itself after two minutes, should a row die.)
set HOLDF [file join $scratch hold]
set STARTF [file join $scratch started]
## ...and it ends with the exit code the file `exitcode` names (a run that fails)
set EXITF [file join $scratch exitcode]
set STUB {#!/bin/sh
deck=
for a in "$@"; do
  if [ -f "$a" ]; then deck="$a"; fi
done
[ -z "$deck" ] && exit 0
out=`grep -E '^[ 	]*write[ 	]' "$deck" | head -1 | sed -e 's/^[ 	]*write[ 	][ 	]*//' -e 's/[ 	]*$//'`
if [ -n "$out" ]; then cat @RAW@ >> "$out"; fi
echo RW1968-STUB-RAN
if [ -f @HOLDF@ ]; then
  echo started > @STARTF@
  n=0
  while [ -f @HOLDF@ ] && [ $n -lt 600 ]; do sleep 0.2; n=`expr $n + 1`; done
fi
if [ -f @EXITF@ ]; then exit `cat @EXITF@`; fi
exit 0
}
t_wr [file join $BIN campsim] [string map [list @RAW@ $RAWF @HOLDF@ $HOLDF @STARTF@ $STARTF @EXITF@ $EXITF] $STUB] 0755
catch {ase::sim_register rw1968 [file join $BIN campsim]}
catch {ase::sim_select rw1968}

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
set GRUN [file join $scratch grun]
file mkdir $GRUN
## the bench: a run directory, its analyses, a campaign
proc t_bench {rundir analyses sweep} {
  global gkey
  set st [ase::session_state $gkey]
  dict set st rundir $rundir
  dict set st analyses $analyses
  dict set st sim_entry {name rw1968}
  dict set st sweep $sweep
  dict set st variables {{name myres value 1k}}
  dict set st outputs {}
  dict set st measurements {}
  ase::session_update $gkey $st
  return $st
}
set gst [t_bench $GRUN {{type op enabled 1}} {}]
proc t_sent {rd} {
  return "ase: the run directory [file normalize $rd] cannot be written: make it writable, or set another in Setup > Run Directory…"
}
proc t_sent_make {rd over} {
  return "ase: the run directory [file normalize $rd] is not there and cannot be made, because [file normalize $over] cannot be written: make that folder writable, or set another in Setup > Run Directory…"
}
set NL [file join $GRUN bench.spice]
set HAVEX [expr {[info exists ::has_x] && [info commands winfo] ne {}}]
if {$HAVEX} { xschem load -gui [file join $scratch glib bench schematic bench.sch] ; update } \
else { xschem load [file join $scratch glib bench schematic bench.sch] }

## ── helpers ─────────────────────────────────────────────────────────────────────
proc t_bytes {p} {
  if {![file exists $p]} { return GONE }
  set f [::open $p r] ; fconfigure $f -translation binary ; set d [::read $f] ; ::close $f
  return $d
}
proc t_core_wait {id} {
  catch {ase::wait $id}
  t_until {expr {[ase::run_in_flight [ase::run_lock_key $::gst]] eq {}}} 60000
}
## a core run to its end: `existing` 1 is Run, 0 is Netlist and Run. Answers `ran` or
## what was raised.
proc t_core_run {existing} {
  global gst
  set cmd [expr {$existing ? {ase::run_existing} : {ase::run}}]
  if {[catch {$cmd $gst} id]} { return $id }
  t_core_wait $id
  return ran
}
set RAWP [ase::run_lock_key $gst]
set DECK [ase::deck_file $gst]
set ONE [string length $RAW]
set RO "ase: $DECK cannot be written, the file is read-only: make it writable or delete it, or set another in Setup > Run Directory…"
set SENT [t_sent $GRUN]

## ── C: THE CORE'S ANSWER (both arms) ────────────────────────────────────────────
ase::netlist $gst
set c0 [list [t_core_run 1] [file size $RAWP]]
lappend c0 [t_core_run 1] [file size $RAWP]
check "C0 Run twice in a run directory that can be written: both run, and the results\
 file holds one run each time" $c0 [list ran $ONE ran $ONE]

## C1: the card. The run directory read-only, the files of its last run writable.
file mtime $RAWP 1000000000
file attributes $GRUN -permissions 0555
set c1 [list [t_core_run 1] [file size $RAWP] [file mtime $RAWP]]
set c1r [t_core_run 0]
lappend c1 [expr {$c1r eq $SENT}] [file size $RAWP]
file attributes $GRUN -permissions 0755
puts "say: Run, read-only run directory -> [lindex $c1 0]"
check "C1 Run into a run directory that cannot be written, the files of the last run\
 writable: refused with the sentence that names the cure, the results file as it\
 was (it held two runs after this); Netlist and Run there says the same" \
  $c1 [list $SENT $ONE 1000000000 1 $ONE]
## C1c: the first cure followed.
set c1c [list [t_core_run 1] [file size $RAWP]]
check "C1c the cure, the run directory made writable: Run runs, one run in the\
 results file" $c1c [list ran $ONE]
## C1n: the neighbours that the simulator takes are still run.
file attributes $RAWP -permissions 0444
set c1n [list [t_core_run 1] [file size $RAWP]]
set GNEW [file join $scratch gnew sub]
set gst [t_bench $GNEW {{type op enabled 1}} {}]
lappend c1n [file isdirectory $GNEW] [t_core_run 0] [file isdirectory $GNEW] \
  [file size [ase::run_lock_key $gst]]
set gst [t_bench $GRUN {{type op enabled 1}} {}]
check "C1n not refused: a read-only old results file in a run directory that can be\
 written (deleted and written anew), and a run directory that is not there yet\
 (made, Netlist and Run runs)" $c1n [list ran $ONE 0 ran 1 $ONE]

## C2: the card. The deck of the last run read-only in a run directory that can be
## written: the refusal comes before anything is deleted.
set PMAP [ase::plotmap_path $gst]
set EFF [ase::effective_path $gst]
set RST [ase::runstate_path $gst]
t_wr $PMAP "plot map of the last run\n"
t_wr $EFF "values of the last run\n"
set was [list [t_bytes $RAWP] [t_bytes $PMAP] [t_bytes $EFF] [t_bytes $RST]]
file attributes $DECK -permissions 0444
set c2r [t_core_run 1]
set now [list [t_bytes $RAWP] [t_bytes $PMAP] [t_bytes $EFF] [t_bytes $RST]]
puts "say: Run, read-only deck -> $c2r"
set c2 [list [expr {$c2r eq $RO}]]
foreach a $was b $now n {results plotmap values runstate} {
  lappend c2 [expr {$a ne {GONE} && $a eq $b ? "$n kept" : "$n LOST"}]
}
check "C2 Run with the deck of the last run read-only: refused with the sentence, and\
 the last run's results file, plot map, values and run state are still there, byte\
 for byte" $c2 {1 {results kept} {plotmap kept} {values kept} {runstate kept}}
## C2n: Netlist and Run there is refused before the netlist is written anew.
file mtime $NL 1000000000
set c2n [list [expr {[t_core_run 0] eq $RO}] [file mtime $NL] [expr {[t_bytes $RAWP] eq [lindex $was 0]}]]
check "C2n Netlist and Run with that deck: the same sentence, the netlist not written\
 anew, the results file still there" $c2n {1 1000000000 1}
## C2c: the cure followed.
file attributes $DECK -permissions 0644
set c2c [list [t_core_run 1] [file size $RAWP]]
check "C2c the cure, the deck made writable: Run runs" $c2c [list ran $ONE]

## C5, C6 (the second pass): THE OTHER REFUSALS OF THE RUN'S ROAD. They were raised below
## the deletes: the last run's four files were gone after them.
proc t_four {} { global RAWP PMAP EFF RST ; return [list [t_bytes $RAWP] [t_bytes $PMAP] [t_bytes $EFF] [t_bytes $RST]] }
proc t_kept {was} {
  set o {}
  foreach a $was b [t_four] n {results plotmap values runstate} {
    lappend o [expr {$a ne {GONE} && $a eq $b ? "$n kept" : "$n LOST"}]
  }
  return $o
}
set KEPT {{results kept} {plotmap kept} {values kept} {runstate kept}}
## C5: a deck that cannot be rendered (a temperature that is not a number, as a state
## file edited by hand gives it).
t_wr $PMAP "plot map of the last run\n"
t_wr $EFF "values of the last run\n"
set was [t_four]
set st5 $gst ; dict set st5 temperature abc
set r5 [expr {[catch {ase::run_existing $st5} e5] ? $e5 : {ran}}]
puts "say: Run, a deck that cannot be rendered -> $r5"
check "C5 Run with a deck that cannot be rendered (temperature abc): refused in the\
 renderer's words, and the last run's results file, plot map, values and run state\
 are still there, byte for byte" [list $r5 [t_kept $was]] \
  [list {ase: temperature must be numeric: 'abc'} $KEPT]
## C6: a co-simulation model that does not build. The card is put into the netlist by
## hand; the build is a stand-in that raises as ase::cosim_build does (the real build
## script with a Verilog file that has a syntax error was driven by the second reader's
## probe: /home/analog/gbs15/R7/Rv/pv3.tcl).
set nl0 [t_bytes $NL]
set ncard [regsub {(?i)\.end\s*$} $nl0 "a1 \[ a \] \[ q \] counter\n.model counter d_cosim simulation=\"./counter.so\" delay=0\n.end\n" nl2]
t_wr $NL $nl2
set was [t_four]
rename ::ase::cosim_build ::t_real_build
set ::t_built 0
proc ::ase::cosim_build {state cosim} {
  incr ::t_built
  return -code error "ase: co-simulation build FAILED for 'counter' (counter.v): the stand-in's word"
}
set r6 [t_core_run 1]
rename ::ase::cosim_build {}
rename ::t_real_build ::ase::cosim_build
t_wr $NL $nl0
puts "say: Run, a model that does not build -> $r6"
check "C6 Run with a co-simulation model that does not build: refused in the build's\
 words, and the last run's results file, plot map, values and run state are still\
 there, byte for byte" [list $ncard $::t_built $r6 [t_kept $was]] \
  [list 1 1 {ase: co-simulation build FAILED for 'counter' (counter.v): the stand-in's word} $KEPT]
set c6c [list [t_core_run 1] [file size $RAWP]]
check "C6c after both: Run runs, one run in the results file" $c6c [list ran $ONE]

## C3: a run under way and `Netlist and Run` asked by a script: refused as before,
## and the netlist the run was started on is not written anew.
catch {file delete $STARTF}
t_wr $HOLDF x
set id [ase::run_existing $gst]
set c3 [list [t_until {file exists $::STARTF} 60000]]
file mtime $NL 1000000000
set deckwas [t_bytes $DECK]
lappend c3 [expr {[t_core_run 0] eq [ase::run_busy_msg $RAWP]}] [file mtime $NL] \
  [expr {[t_bytes $DECK] eq $deckwas}]
catch {file delete $HOLDF}
t_core_wait $id
check "C3 a run under way and Netlist and Run from a script: the sentence of a run\
 that is going, the netlist and the deck as the run found them" $c3 {1 1 1000000000 1}

## C4: Results > Delete…, the core's half. The folder of the saved results read-only.
set gkeyS $gkey
set sv [ase::saved_save $gkey first {} {} 0]
set ROOT [ase::saved_root $gkey]
proc t_listed {} { set o {} ; foreach r [ase::saved_list $::gkey] { lappend o [ase::state_get $r name] } ; return [lsort $o] }
proc t_tree {p} { return [lsort [glob -nocomplain -tails -directory $p *]] }
set frow [ase::saved_find $gkey first]
set FDIR [file join $ROOT [ase::state_get $frow folder]]
set had [t_tree $FDIR]
file attributes $ROOT -permissions 0555
set r [ase::saved_delete $gkey {first}]
set m [ase::state_get $r msg]
puts "say: Delete, read-only folder -> $m"
set c4 [list [ase::state_get $sv ok 0] [expr {[llength $had] > 0}] [ase::state_get $r ok] \
  [string match {Delete failed: first could not be removed and is still there, because the folder of the saved results, *, cannot be written: make that folder writable, then press Delete again.} $m] \
  [expr {[string first $ROOT $m] >= 0}] [string match {*Save failed*} $m] \
  [t_listed] [expr {[t_tree $FDIR] eq $had}]]
file attributes $ROOT -permissions 0755
set r [ase::saved_delete $gkey {first}]
lappend c4 [ase::state_get $r msg] [t_listed] [file exists $FDIR]
check "C4 Delete of a saved result whose folder cannot be removed (the folder of the\
 saved results read-only): `Delete failed`, the folder named and the cure, never\
 `Save failed`; the result still listed and whole; the cure followed: deleted" \
  $c4 {1 1 0 1 1 0 first 1 {Deleted 1 saved result.} {} 0}
## C4b: a delete that fails on the way (one file of several stays).
ase::saved_save $gkey second {} {} 0
ase::saved_save $gkey third {} {} 0
set srow [ase::saved_find $gkey second]
set SDIR [file join $ROOT [ase::state_get $srow folder]]
rename ::ase::saved_rmtree ::t_real_rm
proc ::ase::saved_rmtree {p} {
  if {$p eq $::SDIR} {
    set fs [glob -nocomplain -directory $p *.raw]
    foreach f $fs { file delete -- $f }
    error "error deleting \"$p\": permission denied"
  }
  return [::t_real_rm $p]
}
set r [ase::saved_delete $gkey {second}]
set m [ase::state_get $r msg]
puts "say: Delete, one file gone -> $m"
set c4b [list [string match {Delete failed: second could not be removed whole and some of its files are gone (error deleting *permission denied): make the folder of that result and the files in it writable, then press Delete again.} $m] \
  [string match {*Save failed*} $m]]
## C4c: two asked, one goes and one does not: both are said.
set r [ase::saved_delete $gkey {third second}]
set m [ase::state_get $r msg]
puts "say: Delete, two asked -> $m"
lappend c4b [string match {Deleted 1 saved result. Delete failed: second could not be removed*} $m] \
  [ase::state_get $r deleted]
rename ::ase::saved_rmtree {}
rename ::t_real_rm ::ase::saved_rmtree
catch {file delete -force $SDIR}
## ...and a delete that removed every file and then failed on the folder (the second
## pass: this wording had no row). A stand-in again: on this file system the tree delete
## fails on the folder before it removes a file, so neither wording comes from a real one.
ase::saved_save $gkey fifth {} {} 0
set GDIR [file join $ROOT [ase::state_get [ase::saved_find $gkey fifth] folder]]
rename ::ase::saved_rmtree ::t_real_rm
proc ::ase::saved_rmtree {p} {
  foreach f [glob -nocomplain -directory $p *] { file delete -force -- $f }
  foreach f [glob -nocomplain -types hidden -directory $p *] {
    if {[file tail $f] ni {. ..}} { file delete -force -- $f }
  }
  error "error deleting \"$p\": permission denied"
}
set r [ase::saved_delete $gkey {fifth}]
set mg [ase::state_get $r msg]
puts "say: Delete, only the empty folder left -> $mg"
rename ::ase::saved_rmtree {}
rename ::t_real_rm ::ase::saved_rmtree
set c4g [list [string match "Delete failed: the files of fifth are gone and its empty folder, $GDIR, could not be removed (error deleting *permission denied): remove that folder by hand." $mg] \
  [file isdirectory $GDIR] [llength [glob -nocomplain -directory $GDIR *]]]
catch {file delete -force $GDIR}
check "C4g a delete that removed the result's files and failed on its folder says that\
 the files are gone, names the empty folder and says to remove it by hand" $c4g {1 1 0}
## C4p (the third pass): a REAL delete that fails in part: the result's folder holds a
## sub-folder that cannot be emptied. Which files go before the failure is the file
## system's order, so the row reads what is so afterwards and follows the cure the
## sentence names: off the list, the folder named and removed by hand; still on the
## list, Delete again.
ase::saved_save $gkey sixth {} {} 0
set PDIR [file join $ROOT [ase::state_get [ase::saved_find $gkey sixth] folder]]
file mkdir [file join $PDIR zsub]
t_wr [file join $PDIR zsub x] "x\n"
file attributes [file join $PDIR zsub] -permissions 0555
set r [ase::saved_delete $gkey {sixth}]
set mp [ase::state_get $r msg]
puts "say: Delete, a sub-folder that cannot be emptied -> $mp"
set onlist [expr {{sixth} in [t_listed]}]
file attributes [file join $PDIR zsub] -permissions 0755
if {$onlist} {
  set c4p [list [string match {Delete failed: sixth could not be removed*then press Delete again.} $mp]]
  lappend c4p [ase::state_get [ase::saved_delete $gkey {sixth}] msg]
} else {
  set c4p [list [expr {$mp eq "Delete failed: sixth could not be removed whole ([lindex [regexp -inline {\((error deleting .*)\)\. It is off} $mp] 1]). It is off the list now, and what is left of it is in $PDIR: make that folder and what it holds writable and remove it by hand."}]]
  file delete -force $PDIR
  lappend c4p {Deleted 1 saved result.}
}
lappend c4p [file exists $PDIR] [string match {*Save failed*} $mp]
check "C4p a real delete that fails in part (a sub-folder that cannot be emptied): the\
 sentence names a cure that can be followed (off the list: the folder that is left,\
 removed by hand; on the list: Delete again), and following it removes the rest" \
  $c4p {1 {Deleted 1 saved result.} 0 0}
check "C4b a delete that fails on the way says that the delete failed and that some\
 files are gone; of two asked, one deleted and one not: both are said" \
  $c4b {1 0 1 third}

if {!$HAVEX} {
  puts "skip: W1 W1b W2 W3 W4 W5 W6 W7 W7b W8 W8b W8c W9 W9b the session window's status bar, its menu, the Campaign form and the Delete dialog on a display (no DISPLAY)"
} else {

rename ::ase::echo ::ase::t_echo_real
proc ::ase::echo {args} { lappend ::t_echo $args ; catch {uplevel 1 [linsert $args 0 ::ase::t_echo_real]} ; return }
ase::open_state glib bench ngspice_state1
update
set gtop [ase::ui::window_for $gkey]
if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
proc t_sc {} { global gtop ; update ; return [list [$gtop.status.stat cget -text] [$gtop.status.stat cget -background]] }
proc t_why {} {
  global gtop
  set w $gtop.why
  update
  if {![winfo exists $w] || ![winfo ismapped $w]} { return {} }
  set y0 [expr {[winfo rooty $w] - [winfo rooty $gtop]}]
  if {$y0 < 0 || $y0 + [winfo height $w] > [winfo height $gtop]} { return OUT-OF-VIEW }
  if {[winfo reqwidth $w] > [winfo width $gtop]} { return NOT-WRAPPED }
  return [$w cget -text]
}
proc t_ended {} {
  t_until {expr {[ase::ui::run_busy $::gkey] eq {} && [$::gtop.status.stat cget -text] ne {Status: Running}}} 60000
  t_until {expr {[ase::session_getattr $::gkey run_id {}] eq {}}} 20000
  update
}
## the entries as the menu has them
proc t_menu {which} {
  global gtop
  switch -- $which {
    recreate { $gtop.mb.sim.netlist invoke [ase::ui::lbl_netlist_recreate] }
    run      { ase::ui::do_run_existing $::gkey }
    nlrun    { ase::ui::do_run $::gkey }
  }
  update
}
set gst [t_bench $GRUN {{type op enabled 1}} {}]
ase::ui::populate $gkey
ase::ui::set_status $gkey idle
update

## W1: the card. A run under way; Simulation > Netlist > Recreate.
catch {file delete $STARTF}
t_wr $HOLDF x
t_menu nlrun
set w1 [list [t_until {file exists $::STARTF} 60000]]
t_until {expr {[$::gtop.status.stat cget -text] eq {Status: Running}}} 20000
file mtime $NL 1000000000
set nlwas [t_bytes $NL] ; set deckwas [t_bytes $DECK]
set BUSY "ase: a simulation is running for bench_ase.raw, so no netlist can be written now: wait for it to end, or stop it (Simulation > Stop), then ask for the netlist again"
t_hear
t_menu recreate
puts "say: Recreate during a run -> [t_sc] {[t_why]}"
lappend w1 [t_sc] [expr {[t_why] eq $BUSY}] [t_heard $BUSY] \
  [file mtime $NL] [expr {[t_bytes $NL] eq $nlwas}] [expr {[t_bytes $DECK] eq $deckwas}] \
  [expr {[ase::ui::run_busy $gkey] ne {}}]
check "W1 Netlist > Recreate while a run of the session goes on: Status: Running as\
 it was, the sentence over the status bar and in the Command window, the netlist\
 and the deck byte for byte what the run was started on, the run still going" \
  $w1 {1 {{Status: Running} orange} 1 1 1000000000 1 1 1}
## W5: the refusal with an edit not saved on the sheet, during that run.
xschem wire 400 -400 500 -400
set w5 [list [xschem get wires] [xschem get modified]]
t_menu recreate
lappend w5 [xschem get wires] [xschem get modified] [file mtime $NL] [t_sc]
xschem undo
xschem set modified 0
check "W5 the same refusal with a wire drawn and not saved: the wire is still there,\
 the sheet still says it is edited, nothing written" \
  $w5 [list [lindex $w5 0] 1 [lindex $w5 0] 1 1000000000 {{Status: Running} orange}]
## W1b: the run ends; then Recreate works.
catch {file delete $HOLDF}
t_ended
set w1b [list [t_sc] [t_why]]
t_menu recreate
lappend w1b [t_sc] [t_why] [expr {[file mtime $NL] > 1000000000}]
check "W1b the run ends: its own green Ready, the sentence gone; Recreate then writes\
 the netlist" $w1b {{{Status: Ready} Green} {} {{Status: Ready} Green} {} 1}

## W2: the card at the window. Run into a run directory that cannot be written.
ase::ui::set_status $gkey idle
t_menu run ; t_ended
file mtime $RAWP 1000000000
file attributes $GRUN -permissions 0555
t_hear
t_menu run ; t_ended
set w2 [list [t_sc] [expr {[t_why] eq $SENT}] [t_heard $SENT] [file size $RAWP] [file mtime $RAWP]]
file attributes $GRUN -permissions 0755
t_menu run ; t_ended
lappend w2 [t_sc] [t_why] [file size $RAWP]
check "W2 Simulation > Run into a run directory that cannot be written: Status: Error,\
 the sentence over the status bar and in the Command window, the results file as\
 it was; the cure followed (the directory made writable): Run runs to the green\
 Ready, one run in the results file" \
  $w2 [list {{Status: Error} red} 1 1 $ONE 1000000000 {{Status: Ready} Green} {} $ONE]

## W3: the read-only deck at the window.
t_wr $PMAP "plot map of the last run\n"
set was [list [t_bytes $RAWP] [t_bytes $PMAP] [t_bytes $RST]]
file attributes $DECK -permissions 0444
t_menu run ; t_ended
set w3 [list [t_sc] [expr {[t_why] eq $RO}] \
  [expr {[list [t_bytes $RAWP] [t_bytes $PMAP] [t_bytes $RST]] eq $was}]]
file attributes $DECK -permissions 0644
t_menu run ; t_ended
lappend w3 [t_sc] [t_why]
check "W3 Simulation > Run with the deck read-only: the sentence over the status bar,\
 and the last run's results file, plot map and run state are still there; the deck\
 made writable: Run runs" $w3 {{{Status: Error} red} 1 1 {{Status: Ready} Green} {}}

## W4: Results > Delete… in its dialog.
ase::saved_save $gkey fourth {} {} 0
ase::ui::rdel_dialog $gkey
update
set dw [ase::ui::rdel_win $gkey]
t_until [list winfo ismapped $dw] 8000
set tv $dw.saved.list.tv
$tv selection set [lindex [$tv children {}] 0]
update
file attributes $ROOT -permissions 0555
ase::ui::rdel_go $gkey [ase::ui::rdel_names $gkey] [ase::ui::rsel_saved_dir $gkey rdel]
update
set m [$dw.status cget -text]
puts "say: the Delete dialog -> $m"
set by [expr {[winfo rooty $dw.btns.delete] + [winfo height $dw.btns.delete]}]
set w4 [list [string match {Delete failed: fourth could not be removed and is still there,*make that folder writable, then press Delete again.} $m] \
  [string match {*Save failed*} $m] [llength [$tv children {}]] \
  [expr {[winfo reqwidth $dw.status] <= [winfo width $dw]}] \
  [expr {$by <= [winfo rooty $dw] + [winfo height $dw] && $by <= [winfo screenheight $dw]}]]
file attributes $ROOT -permissions 0755
$tv selection set [lindex [$tv children {}] 0]
update
ase::ui::rdel_go $gkey [ase::ui::rdel_names $gkey] [ase::ui::rsel_saved_dir $gkey rdel]
update
lappend w4 [$dw.status cget -text] [llength [$tv children {}]]
catch {ase::ui::rdel_close $gkey}
check "W4 the Delete Results dialog, the folder of the saved results read-only: its\
 line says `Delete failed` with the cure, wrapped inside the dialog, the buttons in\
 view, the result still in the list; the folder made writable and Delete again:\
 deleted, the list empty" $w4 {1 0 1 1 1 {Deleted 1 saved result.} 0}

## ── THE SECOND PASS ──────────────────────────────────────────────────────────────
proc t_scw {top} { update ; return [list [$top.status.stat cget -text] [$top.status.stat cget -background]] }
proc t_whyw {top} {
  set w $top.why
  update
  if {![winfo exists $w] || ![winfo ismapped $w]} { return {} }
  set y0 [expr {[winfo rooty $w] - [winfo rooty $top]}]
  if {$y0 < 0 || $y0 + [winfo height $w] > [winfo height $top]} { return OUT-OF-VIEW }
  if {[winfo reqwidth $w] > [winfo width $top]} { return NOT-WRAPPED }
  return [$w cget -text]
}
proc t_close_view {} {
  update
  catch {if {[info exists ::viewdata_w] && [winfo exists $::viewdata_w]} { destroy $::viewdata_w }}
  update
}
proc t_hold_run {} {
  catch {file delete $::STARTF}
  t_wr $::HOLDF x
  t_menu nlrun
  set ok [t_until {file exists $::STARTF} 60000]
  t_until {expr {[$::gtop.status.stat cget -text] eq {Status: Running}}} 20000
  update
  return $ok
}
ase::ui::set_status $gkey idle
ase::ui::do_netlist_recreate $gkey
update

## W6: during a run the netlist is gone; Display says so and names a way that works
## while the run goes on; Recreate asked then leaves the run's word.
set w6 [list [t_hold_run]]
file delete -force $NL
ase::ui::view_netlist $gkey
t_close_view
set dline [t_why]
puts "say: Display, no netlist, during a run -> [t_sc] {$dline}"
lappend w6 [t_sc] [string match {ase: no netlist yet: *bench.spice. A simulation is running: wait for it to end, or stop it (Simulation > Stop), then Simulation > Netlist > Recreate.} $dline]
t_menu recreate
lappend w6 [t_sc] [expr {[t_why] eq $BUSY}] [file exists $NL]
catch {file delete $HOLDF}
t_ended
lappend w6 [t_sc] [t_why]
t_menu recreate
lappend w6 [file exists $NL] [t_sc] [t_why]
check "W6 a run under way and no netlist: Display says `Status: Error` and names the\
 way that works then (wait or Stop, then Recreate); Recreate asked: `Running` again\
 with its own sentence, nothing written; the run ends: green Ready, no line;\
 Recreate then writes the netlist" \
  $w6 {1 {{Status: Error} red} 1 {{Status: Running} orange} 1 0 {{Status: Ready} Green} {} 1 {{Status: Ready} Green} {}}

## W7: a second session window on the same results file.
library_new_view glib bench ngspice_state2 ngspice_state2
set gkey2 [ase::session_key glib bench ngspice_state2]
ase::session_open $gkey2 [file normalize [xschem cellview_path glib/bench ngspice_state2]]
set stb [ase::session_state $gkey2]
dict set stb rundir $GRUN
dict set stb analyses {{type op enabled 1}}
dict set stb sim_entry {name rw1968}
ase::session_update $gkey2 $stb
ase::open_state glib bench ngspice_state2
update
set gtop2 [ase::ui::window_for $gkey2]
catch {ase::ui::populate $gkey2} ; catch {ase::ui::set_status $gkey2 idle} ; update
set W2WAS [t_scw $gtop2]
set w7 [list [expr {[ase::run_lock_key [ase::session_state $gkey]] eq [ase::run_lock_key [ase::session_state $gkey2]]}] [t_hold_run]]
file mtime $NL 1000000000
$gtop2.mb.sim.netlist invoke [ase::ui::lbl_netlist_recreate]
update
lappend w7 [t_scw $gtop] [t_whyw $gtop] [expr {[t_scw $gtop2] eq $W2WAS}] [expr {[t_whyw $gtop2] eq $BUSY}] [file mtime $NL]
catch {file delete $HOLDF}
t_ended
lappend w7 [t_scw $gtop] [t_whyw $gtop] [expr {[t_scw $gtop2] eq $W2WAS}] [t_whyw $gtop2]
$gtop2.mb.sim.netlist invoke [ase::ui::lbl_netlist_recreate]
update
lappend w7 [expr {[file mtime $NL] != 1000000000}] [t_whyw $gtop2]
check "W7 two session windows on one results file; Netlist and Run in the first, and\
 during the run Recreate in the second: refused there with the sentence, its word\
 left, the first window untouched, nothing written; the run ends: the line is gone\
 from the second window too, its word as it was; Recreate there then writes" \
  $w7 {1 1 {{Status: Running} orange} {} 1 1 1000000000 {{Status: Ready} Green} {} 1 {} 1 {}}
## W7b: the same for Run asked in the second window during the first window's run.
set w7b [list [t_hold_run]]
ase::ui::do_run_existing $gkey2
update
lappend w7b [expr {[t_whyw $gtop2] eq [ase::run_busy_msg $RAWP]}]
catch {file delete $HOLDF}
t_ended
lappend w7b [t_whyw $gtop2] [expr {[lindex [t_scw $gtop2] 0] ne {Status: Running}}]
check "W7b Run asked in the second window during the first window's run: its line\
 goes from the second window when that run ends" $w7b {1 1 {} 1}
catch {ase::ui::close $gkey2}
catch {destroy $gtop2}
update

## W8: a point of a campaign whose own folder cannot be written.
ase::ui::set_status $gkey idle
catch {ase::ui::camp_cancel $gkey}
ase::ui::campaign_dialog $gkey
t_until [list winfo ismapped $gtop.camp] 8000
set ::ase::ui::dlg($gkey,camp,axes) [list {kind var name myres values {1k 2k}}]
ase::ui::camp_sync $gkey
update
proc t_camp_wait {} {
  t_until {expr {![info exists ::ase::ui::dlg($::gkey,camp,running)] || !$::ase::ui::dlg($::gkey,camp,running)}} 90000
  update
}
proc t_shards {} {
  set o {}
  foreach d [lsort [glob -nocomplain -directory [file join $::GRUN campaign] shard-*]] {
    set raws [glob -nocomplain -directory $d *.raw]
    lappend o "[file tail $d]:[expr {[llength $raws] ? [file size [lindex $raws 0]] : {noraw}}]"
  }
  return $o
}
$gtop.camp.btns2.run invoke
t_camp_wait
set w8 [list [t_sc] [t_shards]]
set S1 [file join $GRUN campaign shard-0001]
## issue 2057: a point's folder has a sentence of its own, with the one cure
set PLINE "ase: point shard-0001 of the campaign did not start: the point's folder [file normalize $S1] cannot be written: make it writable"
file attributes $S1 -permissions 0555
$gtop.camp.btns2.run invoke
t_camp_wait
puts "say: Run Campaign, a point's folder read-only -> [t_sc] {[t_why]}"
lappend w8 [t_sc] [expr {[t_why] eq $PLINE}] [t_shards] \
  [expr {[lindex [split [$gtop.camp.note cget -text] "\n"] 0] eq [string range $PLINE 5 end]}]
check "W8 Run Campaign, the folder of its first point made read-only (its files\
 writable): the point is refused, its results file as it was (it held one more run\
 each time), `Status: Error`, and the sentence with the cure over the status bar and\
 as the first line of the Campaign form's note" \
  $w8 [list {{Status: Ready} Green} [list shard-0001:$ONE shard-0002:$ONE] {{Status: Error} red} 1 [list shard-0001:$ONE shard-0002:$ONE] 1]
## W8b: Re-run Point of that point.
$gtop.camp.btns2.res invoke
set rw $gtop.campres
t_until [list winfo ismapped $rw] 8000
update
$rw.tv selection set [lindex [$rw.tv children {}] 0]
update
ase::ui::set_status $gkey idle
update
$rw.btns.rerun invoke
update
t_until {expr {[ase::ui::run_busy $::gkey] eq {} && (![info exists ::ase::ui::dlg($::gkey,camp,running)] || !$::ase::ui::dlg($::gkey,camp,running))}} 60000
update
set w8b [list [expr {[$rw.run cget -text] eq $PLINE}] [winfo ismapped $rw.run] [expr {[t_why] eq $PLINE}] [t_sc] [t_shards]]
check "W8b Re-run Point of that point: the sentence on the line above the table of\
 Campaign Results and over the status bar, `Status: Error`, the results file as it was" \
  $w8b [list 1 1 1 {{Status: Error} red} [list shard-0001:$ONE shard-0002:$ONE]]
## W8b2 (the join of the seventh round, items R and K): THE WORD UNDER THAT SENTENCE IS THE
## TABLE'S. The point that did not start reads as failed in the table. The designer's next
## entry that works (Simulation > Netlist > Display) lifts the sentence: the bar then gave
## back the `Ready` that stood before the press, over a table with a failed point (issue
## 1965's rule is that the status follows the table after every Re-run Point; the block of
## issue 1968 returned before it).
set nlm $gtop.mb.sim.netlist
set di -1
for {set i 0} {$i <= [$nlm index end]} {incr i} {
  if {![catch {$nlm entrycget $i -label} l] && $l eq {Display}} { set di $i }
}
unset -nocomplain ::viewdata_w
catch {$nlm invoke $di}
update
set w8b2 [list [t_why] [t_sc] [lindex [$rw.tv item [lindex [$rw.tv children {}] 0] -values] end-1]]
catch {if {[winfo exists $::viewdata_w]} { destroy $::viewdata_w }}
update
check "W8b2 then Simulation > Netlist > Display (an entry that works): the sentence is\
 lifted and the bar reads `Status: Error` on red, as the table's failed point says, not\
 the `Ready` that stood before Re-run Point was pressed" \
  $w8b2 [list {} {{Status: Error} red} -1]
## W8c: the cure followed.
file attributes $S1 -permissions 0755
$rw.tv selection set [lindex [$rw.tv children {}] 0]
update
$rw.btns.rerun invoke
update
t_until {expr {[ase::ui::run_busy $::gkey] eq {} && (![info exists ::ase::ui::dlg($::gkey,camp,running)] || !$::ase::ui::dlg($::gkey,camp,running))}} 60000
update
set w8c [list [expr {[$rw.run cget -text] eq $PLINE}] [t_why] [t_shards]]
check "W8c the cure, the point's folder made writable, Re-run Point: both lines free\
 of the sentence, one run in the point's results file" \
  $w8c [list 0 {} [list shard-0001:$ONE shard-0002:$ONE]]
catch {destroy $rw}
catch {ase::ui::camp_cancel $gkey}

## W9 (the third pass): A REASON OF MANY LINES. The form's note, the line over the status
## bar carry its first line; the Command window has it whole; the form's buttons stay in
## view, also with the notice about the OP cards in the note. Then the form closed and
## opened again shows the line again (it still stands over the status bar), and the
## record is the session's own.
proc t_form_ok {f} {
  update
  set bot [expr {[winfo rooty $f] + [winfo height $f]}]
  set bad {}
  set stack [list $f]
  while {[llength $stack]} {
    set w [lindex $stack 0] ; set stack [lrange $stack 1 end]
    foreach c [winfo children $w] { lappend stack $c }
    if {[winfo class $w] ni {Button TButton} || ![winfo ismapped $w]} { continue }
    set b [expr {[winfo rooty $w] + [winfo height $w]}]
    if {[winfo rooty $w] < 0 || $b > $bot || $b > [winfo screenheight $f]} { lappend bad [$w cget -text] }
  }
  return [list $bad [expr {$bot <= [winfo screenheight $f]}]]
}
ase::ui::set_status $gkey idle
ase::ui::campaign_dialog $gkey
t_until [list winfo ismapped $gtop.camp] 8000
set ::ase::ui::dlg($gkey,camp,axes) [list {kind var name myres values {1k 2k}}]
ase::ui::camp_sync $gkey
update
set LONG "ase: co-simulation build FAILED for 'counter' (counter.v):"
for {set i 2} {$i <= 21} {incr i} { append LONG "\n%Error: counter.v:$i:14: syntax error, the line $i of the build's output" }
rename ::ase::run_deck ::t_real_run_deck
proc ::ase::run_deck {state nl {cb {}}} {
  if {[string match *shard-0001* [ase::state_get $state rundir]]} { return -code error $::LONG }
  return [::t_real_run_deck $state $nl $cb]
}
rename ::ase::op_cards_unsaved_why ::t_real_why
proc ::ase::op_cards_unsaved_why {args} { return 1 }
ase::ui::camp_note $gkey
update
t_hear
$gtop.camp.btns2.run invoke
t_camp_wait
rename ::ase::run_deck {} ; rename ::t_real_run_deck ::ase::run_deck
set L1 "ase: point shard-0001 of the campaign did not start: co-simulation build FAILED for 'counter' (counter.v): (the Command window has the whole reason)"
set note [split [$gtop.camp.note cget -text] "\n"]
puts "say: a reason of 21 lines -> form [wm geometry $gtop.camp] on [winfo screenwidth .]x[winfo screenheight .], note of [llength $note] lines, [t_form_ok $gtop.camp]"
set w9 [list [t_sc] [expr {[t_why] eq $L1}] [expr {[lindex $note 0] eq [string range $L1 5 end]}] \
  [expr {[lsearch -glob $note {*the line 21 of the build*}] < 0}] [t_heard {*the line 21 of the build*}] \
  [expr {[llength $note] >= 2}] [t_form_ok $gtop.camp] \
  [llength [ase::campaign_nostart $gkey]] [llength [ase::campaign_nostart some/other/session]]]
check "W9 a point that did not start for a reason of 21 lines, the notice about the OP\
 cards in the note as well: the status bar and the first line of the form's note\
 carry the reason's first line and say where the rest is, the Command window has it\
 whole, every button of the form is in view and the form inside the screen; the\
 record is this session's and no other's" \
  $w9 [list {{Status: Error} red} 1 1 1 1 1 {{} 1} 1 0]
## W9b: the form closed and opened again while the line stands.
catch {ase::ui::camp_cancel $gkey}
update
ase::campaign_nostart_reset some/other/session
ase::ui::campaign_dialog $gkey
t_until [list winfo ismapped $gtop.camp] 8000
update
set w9b [list [expr {[t_why] eq $L1}] [expr {[lindex [split [$gtop.camp.note cget -text] "\n"] 0] eq [string range $L1 5 end]}] \
  [llength [ase::campaign_nostart $gkey]] [t_form_ok $gtop.camp]]
check "W9b the Campaign form closed and opened again while that line stands over the\
 status bar: the note has it again; another session's record emptied meanwhile left\
 this one" $w9b {1 1 1 {{} 1}}
rename ::ase::op_cards_unsaved_why {} ; rename ::t_real_why ::ase::op_cards_unsaved_why
catch {ase::ui::camp_cancel $gkey}
ase::ui::set_status $gkey idle
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts [string range $::errorInfo 0 1500]
  incr fail
}
catch {file attributes $GRUN -permissions 0755}
catch {file attributes $ROOT -permissions 0755}
catch {file attributes $S1 -permissions 0755}
t_finish
