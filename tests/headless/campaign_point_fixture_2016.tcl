## campaign_point_fixture_2016.tcl -- what the suites of issues 2016 and 2017 share: a
## stand-in simulator, a bench of one cell with a session, and the readers of the
## campaign's table ON DISK. Sourced after scratch.tcl; the suite sets `suite_name`
## first and calls test_sim_registry_isolate itself (this file registers a stand-in).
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
set scratch [test_scratch $suite_name]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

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

## ── THE STAND-IN SIMULATOR ─────────────────────────────────────────────────────
## It notes every deck it was handed in the file `tally`. A point (a deck in a folder
## `shard-NNNN`) is HELD for as long as the file `holdpt` is there (a minute at most):
## a row that reads "while the simulator runs" removes it when it has read. A run
## writes the canned results file where the deck's `write` line says and, when the
## file `measv` holds a value, the measurement `vavg` of that value in the point's
## measurement file, and `vtwo` beside it only while the file `meas2` is there (a
## measurement added after the campaign ran is not in the files of its points), and
## `vthree` only while the file `meas3` is there too (issue 2056: a measurement made
## of others).
set BIN [file join $scratch bin]
file mkdir $BIN
set RAW "Title: campaign stand-in\nDate: Sat Sep 13 00:00:00  2026\nPlotname: Operating Point\nFlags: real\nNo. Variables: 1\nNo. Points: 1\nVariables:\n\t0\tv(a)\tvoltage\nValues:\n 0\t1.000000e+00\n"
set RAWF [t_wr [file join $scratch stub.raw] $RAW]
set TALLY [file join $scratch tally.txt]
set HOLDF [file join $scratch holdpt]
set MEASV [file join $scratch measv]
set MEAS2 [file join $scratch meas2]
set MEAS3 [file join $scratch meas3]
set STUB {#!/bin/sh
deck=
for a in "$@"; do
  if [ -f "$a" ]; then deck="$a"; fi
done
[ -z "$deck" ] && exit 0
echo "$deck" >> @TALLY@
d=`dirname "$deck"`
out=`grep -E '^[ 	]*write[ 	]' "$deck" | head -1 | sed -e 's/^[ 	]*write[ 	][ 	]*//' -e 's/[ 	]*$//'`
case "$deck" in *shard-*)
  n=0
  while [ -f @HOLDF@ ] && [ $n -lt 600 ]; do sleep 0.1; n=`expr $n + 1`; done ;;
esac
if [ -n "$out" ]; then cat @RAW@ > "$out"; fi
if [ -f @MEASV@ ]; then printf 'ASE-MEAS\nvavg = %s\n' "`cat @MEASV@`" > "$d/bench_ase.meas"; fi
if [ -f @MEASV@ ] && [ -f @MEAS2@ ]; then printf 'vtwo = %s\n' "`cat @MEASV@`" >> "$d/bench_ase.meas"; fi
if [ -f @MEASV@ ] && [ -f @MEAS3@ ]; then printf 'vthree = %s\n' "`cat @MEASV@`" >> "$d/bench_ase.meas"; fi
echo CAMP2016-STUB-RAN
exit 0
}
t_wr [file join $BIN campsim] \
  [string map [list @RAW@ $RAWF @TALLY@ $TALLY @HOLDF@ $HOLDF @MEASV@ $MEASV @MEAS2@ $MEAS2 @MEAS3@ $MEAS3] $STUB] 0755
catch {ase::sim_register camp2016 [file join $BIN campsim]}
catch {ase::sim_select camp2016}
## how many decks of points the simulator was handed
proc t_points {} {
  global TALLY
  set p 0
  if {[file isfile $TALLY]} {
    foreach l [split [string trim [t_rd $TALLY]] "\n"] { if {[string match {*shard-*} $l]} { incr p } }
  }
  return $p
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
  dict set st sim_entry {name camp2016}
  dict set st sweep $sweep
  dict set st measurements $meas
  ase::session_update $gkey $st
  return $st
}
proc t_axis {vals} { return [dict create enabled 1 axes [list [list kind var name rload values $vals]]] }
proc t_meas {names} {
  set o {}
  foreach n $names { lappend o [dict create name $n kind avg enabled 1 analysis op target v(a)] }
  return $o
}
set NL "* bench\nv1 a 0 1\nr1 a 0 1k\n.end\n"
proc t_newdir {name} {
  global scratch
  set d [file join $scratch $name]
  catch {file attributes $d -permissions 0755}
  file delete -force $d ; file mkdir $d
  return $d
}
## the header and the rows of the index file as it is ON DISK: read here, not by the
## product; `#` lines dropped
proc t_index {rundir} {
  set t [t_rd [file join $rundir campaign index.tsv]]
  set o {}
  foreach l [split [string trimright $t "\n"] "\n"] {
    if {[string index $l 0] eq {#}} { continue }
    lappend o [split $l "\t"]
  }
  return $o
}
## the comment lines of the index file ON DISK that name stopped points
proc t_stopline {rundir} {
  set o {}
  foreach l [split [t_rd [file join $rundir campaign index.tsv]] "\n"] {
    if {[string match {#*stopped*} $l]} { lappend o $l }
  }
  return $o
}
## runs `script` once, when the stand-in simulator has been handed a point's deck
proc t_when_point {script} {
  set ::t_pressed {} ; set ::t_press0 [clock milliseconds]
  proc ::t_press {} [string map [list @SCRIPT@ $script] {
    if {$::t_pressed ne {}} { return }
    if {[t_points] >= 1} {
      set ::t_pressed [t_ans apply {{} {@SCRIPT@}}]
      if {$::t_pressed eq {}} { set ::t_pressed NOTHING }
      catch {file delete $::HOLDF}
      return
    }
    if {[clock milliseconds] - $::t_press0 < 90000} { after 30 ::t_press } else { catch {file delete $::HOLDF} }
  }]
  after 30 ::t_press
}
set SIM ngspice
