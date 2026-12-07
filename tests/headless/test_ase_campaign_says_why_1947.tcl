## test_ase_campaign_says_why_1947.tcl -- issue 1947: while a campaign runs, Session >
## Load State of its own session and a Waveform Viewer that is not open say why they do
## nothing, and the Campaign form's note carries the notice about missing device OP
## save cards.
##
## Run:  tests/headless/run_suites.sh [--nogui] test_ase_campaign_says_why_1947
##
## WHAT WAS THERE (measured on the code before this issue).
##  1. Session > Load State during a campaign loaded the picked state (after its
##     question about unsaved edits, when the session had some), and a script's
##     ase::session_load did the same; nothing was said. In the campaign's own session
##     that left the Campaign form, Campaign Results and the session disagreeing; in
##     another session it worked cleanly.
##  2. A door that opens a session's Waveform Viewer (Tools > Waveform Viewer, a session
##     opened with its viewer saved open, and others), used while a point was waited
##     for with the viewer not open, put the viewer's window up and raised a background
##     error `wviewer: cannot switch to the viewer window (context busy)`. Between two
##     points the viewer opened.
##  3. A campaign whose netlist was written without its device OP save cards (issue
##     1938) ran with the reason over the session window's status bar alone; the
##     Campaign form, where Run Campaign was pressed, said nothing about the cards.
##
## WHAT IS BUILT (the user's choices of 7 December 2026, and the driver's ruling after
## the second reader: a sentence only where the product failed or left a mess).
##  1. In the campaign's own session a state is not loaded: the session window says
##     that a campaign is running and to ask again. Another session loads as before.
##  2. While a point is waited for, a viewer that is not open is not opened: the session
##     window says why. Between two points, and a viewer that is open: as before.
##     Tools > OP Analyzer is not this issue's: it works during a campaign as before.
##  3. The Campaign form's note says the notice too, and an open form follows it.
##
## Rows L and C need no window (both arms): the sentences, the scripted roads during a
## point and between two points, another session's load, the state read back from the
## session. Rows F and W press the Campaign form, the session windows' menus and the
## schematic window's Tools menu while a campaign of slowed points runs; they need a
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
set scratch [test_scratch campwhy1947]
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
echo CAMP1947-STUB-RAN
exit 0
}
t_wr [file join $BIN campsim] \
  [string map [list @RAW@ $RAWF @TALLY@ $TALLY @SLOWF@ $SLOWF @SLOWRUN@ $SLOWRUN \
                    @MEASV@ $MEASV @ERRD@ $ERRD] $STUB] 0755
catch {ase::sim_register camp1947 [file join $BIN campsim]}
catch {ase::sim_select camp1947}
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
## A SECOND BENCH, WITH A BLOCK (the third pass): `bench2` instantiates `blk`, a
## symbol and a schematic of a library of plain files, so a netlist of it has a walk
## into a block to make.
file mkdir [file join $scratch colib] [file join $scratch glib bench2 schematic]
t_wr [file join $scratch colib blk.sym] "v {xschem version=3.4.8 file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\nL 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\nB 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}\n"
t_wr [file join $scratch colib blk.sch] "v {xschem version=3.4.8 file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\nN 100 -100 100 -30 {}\nN 100 30 100 100 {}\nC {devices/iopin} 100 -100 0 0 {name=p1 lab=A}\nC {devices/iopin} 100 100 0 0 {name=p2 lab=B}\nC {devices/res} 100 0 0 0 {name=R1 value=1k}\n"
t_wr [file join $scratch glib bench2 schematic bench2.sch] "v {xschem version=3.4.8 file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\nN 0 -100 0 -30 {}\nN 0 30 0 100 {}\nC {devices/vsource} 0 0 0 0 {name=V1 value=1}\nC {devices/lab_pin} 0 -100 0 0 {name=l1 lab=IN}\nC {devices/lab_pin} 0 100 0 0 {name=l2 lab=0}\nC {colib/blk.sym} 500 0 0 0 {name=x1}\nC {devices/lab_pin} 460 0 0 0 {name=la lab=IN}\nC {devices/lab_pin} 540 0 2 0 {name=lb lab=0}\n"
set f [::open [file join $scratch library.defs] w]
puts $f "DEFINE glib [file join $scratch glib]"
puts $f "DEFINE colib [file join $scratch colib]"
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
  dict set st sim_entry {name camp1947}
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
## of what was echoed, the lines about a failure, with the run directory as <RUN>
proc t_fail_lines {rundir} {
  set o {}
  foreach l $::t_echo {
    if {[string match {ase: the simulator's first error line*} $l]
        || [string match {ase: simulation finished*} $l]
        || [string match {ase: * failed with the same first error line*} $l]} {
      lappend o [string map [list $rundir <RUN>] $l]
    }
  }
  return $o
}

## what the schematic window's own sentences are (xschem::notify: the Command window,
## or the window's status field), while `script` runs
proc t_notified {script} {
  set ::t_note {}
  rename ::xschem::notify ::xschem::t_notify_real
  proc ::xschem::notify {args} { lappend ::t_note [lindex $args 0] ; catch {uplevel 1 [linsert $args 0 ::xschem::t_notify_real]} }
  set rc [catch {uplevel #0 $script} r]
  rename ::xschem::notify {} ; rename ::xschem::t_notify_real ::xschem::notify
  if {$rc} { return "RAISED:$r" }
  return $r
}
## of a session's state, what a loaded state would change: its run directory's name
## and its temperature
proc t_state {key} {
  set st [ase::session_state $key]
  return [list [file tail [ase::state_get $st rundir]] [ase::state_get $st temperature]]
}

set STOP "Simulation > Campaign…"
set HEAD "ase: a campaign of this session is running, so"
set S_LOAD "$HEAD the state is not loaded now: wait for it to end, or press Stop in $STOP, then ask for Load State again"
set S_REV  "$HEAD the state is not put back now: wait for it to end, or press Stop in $STOP, then ask for it again"
set S_VIEW "$HEAD the Waveform Viewer is not opened now: wait for it to end, or press Stop in $STOP, then ask for Waveform Viewer again"
## ...and of a campaign that no form started (a script's): there is no Stop to press
foreach {v e} {S_LOAD S_LOADQ S_REV S_REVQ S_VIEW S_VIEWQ} {
  set $e [string map [list ", or press Stop in $STOP" {}] [set $v]]
}
set OPA_ORD "OP Analyzer: select one transistor on the schematic first, then press 7 (or Tools > OP Analyzer)."

## a second state of the bench ON DISK, to load: another run directory, 55 degrees
library_new_view glib bench ngspice_state2 ngspice_state2
set p2 [file normalize [xschem cellview_path glib/bench ngspice_state2]]
set GRUN2 [t_newdir grun2]
set st2 [ase::state_load $p2]
dict set st2 rundir $GRUN2 ; dict set st2 analyses {{type op enabled 1}}
dict set st2 sim_entry {name camp1947} ; dict set st2 temperature 55
ase::state_save $p2 $st2

## ── L: THE SENTENCES ───────────────────────────────────────────────────────────
## L1: as core mints them, for a campaign the form of the asking session started, for
## one of another session, and for a door of the schematic window (no session's).
set live1 [dict create what campaign dir /r session k n 4 reasons {} form 1 mine 1]
set live2 [dict create what campaign dir /r session k n 4 reasons {} form 1 mine 0]
set l1 {}
foreach e {loadstate revert viewer} { lappend l1 [t_ans ase::campaign_busy_text [t_ans ase::campaign_busy_refusal $live1 $e]] }
lappend l1 [t_ans ase::campaign_busy_text [t_ans ase::campaign_busy_refusal $live2 viewer]]
check "L1 the sentences of Load State, of a state put back and of Tools > Waveform Viewer\
 during a campaign of the session, and of the viewer during a campaign of another\
 session: each says that a campaign is running, what is not done, and to ask again\
 when it has ended" $l1 \
  [list $S_LOAD $S_REV $S_VIEW \
        "ase: a campaign of another session (k) is running in /r, so the Waveform Viewer is not opened now: wait for it to end, or press Stop in that session's $STOP, then ask for Waveform Viewer again"]
## L2: the words the sentences name are the menus' own labels
check "L2 the entries the sentences name are the labels of the menus: Load State in the\
 session window's Session menu, Waveform Viewer in its Tools menu, OP Analyzer in the\
 schematic window's Tools menu" \
  [list [expr {[string first "add command -label {Load State}" [t_rd [file join $repo src ase_window.tcl]]] >= 0}] \
        [t_ans ase::ui::lbl_waveform_viewer] \
        [expr {[string first {add command -label "OP Analyzer" -command "opaw::key"} [t_rd [file join $repo src xschem.tcl]]] >= 0}]] \
  {1 {Waveform Viewer} 1}

## ── C: THE SCRIPTED ROADS ──────────────────────────────────────────────────────
## C1: a campaign of three slowed points, run by a script over the session's state.
## While its first point is waited for (polled) a script asks for the state from every
## road: ase::session_load, ase::session_revert, the worker of the browser's OK
## (ase::ui::do_load_state_from), ase::ui::load_state, ase::ui::revert_state; and for the
## OP Analyzer (opaw::key, opaw::open_on). Nothing of a state is loaded; the campaign
## ends with its three points; the NEXT action, the same roads, works as before.
set CRUN [t_newdir crun]
set stc [t_bench $CRUN [t_axis {1 2 3}]]
t_wr [file join $CRUN bench.spice] $NL
t_wr $SLOWF 1
catch {file delete $TALLY}
set c1was [t_state $gkey]
set OPA_NOINST "OP Analyzer: there is no instance named V1"
set ::t_tried {} ; set ::t_try0 [clock milliseconds]
proc ::t_try {} {
  global gkey p2
  if {$::t_tried ne {}} { return }
  if {[lindex [t_tally] 0] >= 1} {
    set o {}
    lappend o [t_ans ase::session_load $gkey] [t_ans ase::session_revert $gkey]
    lappend o [t_echoed [list ase::ui::do_load_state_from $gkey $p2]]
    lappend o [lsearch -all -inline -glob $::t_echo {ase: a campaign*}]
    lappend o [t_ans ase::ui::load_state $gkey] [t_ans ase::ui::revert_state $gkey]
    lappend o [t_notified opaw::key] $::t_note
    lappend o [t_notified {opaw::open_on V1}] $::t_note
    lappend o [t_state $gkey]
    set ::t_tried $o
    return
  }
  if {[clock milliseconds] - $::t_try0 < 90000} { after 30 ::t_try }
}
after 30 ::t_try
set c1 [t_ans ase::campaign_run ngspice $stc $NL]
catch {file delete $SLOWF}
set c1v {} ; catch {set c1v [list [dict get $c1 status] [dict get $c1 ran] [dict get $c1 of]]}
check "C1 while the first point of a script's campaign of three is waited for, in the\
 campaign's own session: a script's ase::session_load and ase::session_revert are told\
 the sentence (an error it can catch, no Stop named: no form started this campaign);\
 the worker of the browser's OK answers 0 and tells the Command window the sentence\
 once; ase::ui::load_state and ase::ui::revert_state answer 0; the session's state is\
 as it was. The OP Analyzer is not this issue's: its key and its open on an instance\
 say what they say with no campaign. The campaign ends with its three points" \
  [list $::t_tried $c1v [t_tally]] \
  [list [list "RAISED:$S_LOADQ" "RAISED:$S_REVQ" 0 [list $S_LOADQ] 0 0 \
              {} [list $OPA_ORD] {} [list $OPA_NOINST] $c1was] {done 3 3} {3 0}]
## ...and the next action, the campaign over: each road works as before
set c1n {}
lappend c1n [t_notified opaw::key] $::t_note
lappend c1n [t_ans ase::ui::do_load_state_from $gkey $p2] [t_state $gkey]
lappend c1n [t_ans ase::session_revert $gkey] [t_ans ase::session_load $gkey]
check "C1 the campaign over, the same roads asked again: the OP Analyzer says what it says\
 with nothing selected, the browser's worker loads the picked state (its run directory\
 and its 55 degrees are the session's), a state is put back and read again" \
  $c1n [list {} [list $OPA_ORD] 1 {grun2 55} 1 1]

## C2: BETWEEN TWO POINTS (the campaign's own call after each point, no point waited
## for): the same answers.
set CRUN2 [t_newdir crun2]
set stc2 [t_bench $CRUN2 [t_axis {1 2}]]
t_wr [file join $CRUN2 bench.spice] $NL
set c2was [t_state $gkey]
set ::t_btw {}
proc ::t_between {i n r} {
  global gkey p2
  if {$i == 0} {
    lappend ::t_btw [t_ans ase::session_load $gkey] [t_ans ase::ui::do_load_state_from $gkey $p2]
    lappend ::t_btw [t_notified opaw::key] [llength $::t_note] [t_state $gkey]
  }
  return {}
}
set c2 [t_ans ase::campaign_run ngspice $stc2 $NL ::t_between]
set c2v {} ; catch {set c2v [list [dict get $c2 status] [dict get $c2 ran] [dict get $c2 of]]}
check "C2 between the first and the second point of a campaign of two, in the campaign's\
 own session: ase::session_load is told the sentence, the browser's worker answers 0,\
 the state is as it was (the OP Analyzer says its own one sentence); the campaign ends\
 with both points" \
  [list $::t_btw $c2v] [list [list "RAISED:$S_LOADQ" 0 {} 1 $c2was] {done 2 2}]

## C3: ANOTHER SESSION LOADS AS BEFORE. A campaign is under way in the first session
## (core's own mark, as the campaign sets it); a second session of the same xschem,
## with an unsaved change: a state read again, put back, and a picked state loaded.
library_new_view glib bench ngspice_state5 ngspice_state5
set okey [ase::session_key glib bench ngspice_state5]
ase::session_open $okey [file normalize [xschem cellview_path glib/bench ngspice_state5]]
set ost [ase::session_state $okey]
dict set ost rundir [t_newdir orun] ; dict set ost temperature 33
ase::session_update $okey $ost
set stl [t_bench [t_newdir lrun] [t_axis {1 2}]]
set tok [t_ans ase::campaign_live_begin $stl campaign]
set c3 {}
lappend c3 [t_ans ase::campaign_busy $ost loadstate $okey] [t_ans ase::campaign_busy $ost revert $okey]
lappend c3 [expr {[t_ans ase::campaign_busy $ost viewer $okey] ne {}}]
lappend c3 [t_state $okey] [t_ans ase::session_revert $okey] [t_state $okey]
lappend c3 [t_echoed [list ase::ui::do_load_state_from $okey $p2]] [lsearch -all -inline -glob $::t_echo {ase: a campaign*}] [t_state $okey]
lappend c3 [t_ans ase::session_load $okey] [t_state $okey]
lappend c3 [string match {RAISED:ase: a campaign of this session is running, so the state is not loaded now:*} [t_ans ase::session_load $gkey]]
t_ans ase::campaign_live_end $tok
check "C3 a campaign under way in one session, ANOTHER session of the same xschem: nothing\
 stands in the way of its Load State or of a state put back (its Waveform Viewer is\
 another matter); a state put back takes its unsaved change away, the browser's worker\
 loads the picked state and says nothing, ase::session_load reads its own file again:\
 all as with no campaign. The campaign's own session is still told the sentence" \
  $c3 [list {} {} 1 {orun 33} 1 {{} 27} 1 {} {grun2 55} 1 {{} 27} 1]

## C4: WITH NO CAMPAIGN UNDER WAY THE QUESTION OF THE VIEWER'S DOORS ANSWERS 0 AND RAISES
## NOTHING, on both arms, also for a viewer the registry holds whose window is not
## there. That is the state of the plot rows of a session with no display (there is no
## `winfo` there): the question asked the window first and raised, and every plot door
## (the ~ button, a run's end, Append / New SubWin / New Win, Direct Plot) then plotted
## otherwise than the drop-down asked.
dict set ::wviewer::windows $gkey top .c4_no_such_window
set c4 [list [t_ans ase::ui::viewer_refused $gkey] [t_ans ase::ui::viewer_refused $gkey 0] [t_ans ase::ui::viewer_is_open $gkey]]
catch {dict unset ::wviewer::windows $gkey}
check "C4 no campaign under way, a viewer in the registry whose window is not there: the\
 question of the viewer's doors, as a press and as a notice, answers 0 and raises\
 nothing, with or without a display; the viewer is not counted as open" $c4 {0 0 0}

## ── F, W: THE CAMPAIGN FORM AND THE WINDOWS ───────────────────────────────────
if {![info exists ::has_x] || [info commands winfo] eq {}} {
  puts "skip: F1 F2 F3 W4 W1 W2 W3 W5 W6 W7 the Campaign form's note, the session windows' menus and the schematic window's Tools menu pressed while a campaign runs (no DISPLAY)"
} else {
  set ::t_bg {}
  proc ::bgerror {msg} { lappend ::t_bg $msg }
  ## what the session window `top` of session `key` says: its status, the sentence
  ## over the status bar when that line is on screen inside the window and wrapped
  ## to the window's width (else what is wrong with it)
  proc t_says {key top} {
    update idletasks
    set s [$top.status.stat cget -text]
    set t [ase::ui::status_why_text $key]
    if {$t ne {}} {
      set w $top.why
      set y0 [expr {[winfo rooty $w] - [winfo rooty $top]}]
      if {$y0 < 0 || $y0 + [winfo height $w] > [winfo height $top]} { set t "OUT-OF-VIEW:$t" }
      if {[winfo reqwidth $w] > [winfo width $top]} { set t "NOT-WRAPPED:$t" }
    }
    return [list $s $t]
  }
  ## the Campaign form `gw`: opened from the session window's menu
  proc t_open {key gw} {
    catch {ase::ui::camp_cancel $key}
    ase::ui::campaign_dialog $key
    t_until [list winfo ismapped $gw] 8000
    update
  }
  ## the first line of the form's note, when the note is on screen inside the form,
  ## wrapped to the form's width and the form's buttons (Run Campaign, OK, Cancel) are
  ## on the screen (else what is wrong with it)
  proc t_note1 {gw} {
    update idletasks
    if {![winfo exists $gw.note]} { return NONOTE }
    set t [lindex [split [$gw.note cget -text] "\n"] 0]
    set y0 [expr {[winfo rooty $gw.note] - [winfo rooty $gw]}]
    if {![winfo ismapped $gw.note] || $y0 < 0 || $y0 + [winfo height $gw.note] > [winfo height $gw]} { return "OUT-OF-VIEW:$t" }
    if {[winfo reqwidth $gw.note] > [winfo width $gw]} { return "NOT-WRAPPED:$t" }
    foreach b [list $gw.btns2.run $gw.btns.proceed $gw.btns.cancel] {
      if {[winfo exists $b] && [winfo rooty $b] + [winfo height $b] > [winfo screenheight .]} { return "BUTTONS-OFF-SCREEN:$t" }
    }
    return $t
  }
  proc t_click {w} {
    event generate $w <Enter> ; event generate $w <ButtonPress-1> -x 5 -y 5
    event generate $w <ButtonRelease-1> -x 5 -y 5 ; update
  }
  ## presses `script` once, when the Campaign form `gw` says that a point after the
  ## first is running
  proc t_at_point2 {gw of script} {
    set ::t_pressed {} ; set ::t_press0 [clock milliseconds]
    proc ::t_press {} [string map [list @GW@ $gw @OF@ $of @SCRIPT@ $script] {
      if {$::t_pressed ne {}} { return }
      if {[winfo exists @GW@] && [string match {point [2-9] of @OF@*running*} [@GW@.btns2.prog cget -text]]
          && [lindex [t_tally] 0] >= 2} {
        set ::t_pressed [t_ans apply {{} {@SCRIPT@}}]
        if {$::t_pressed eq {}} { set ::t_pressed NOTHING }
        return
      }
      if {[clock milliseconds] - $::t_press0 < 90000} { after 30 ::t_press }
    }]
    after 30 ::t_press
  }
  ## the toplevels that are not there yet in `before`
  proc t_tops {} {
    set o [wm stackorder .]
    foreach t [winfo children .] {
      if {[winfo class $t] ne {Toplevel}} { continue }
      lappend o $t
      foreach w [winfo children $t] { if {[winfo class $w] eq {Toplevel}} { lappend o $w } }
    }
    return [lsort -unique $o]
  }
  proc t_new {before} { set o {} ; foreach w [t_tops] { if {$w ni $before} { lappend o $w } } ; return $o }
  ## 1 when the session's Waveform Viewer window is there (asked of the viewer itself)
  proc t_viewer {key} {
    set top {}
    catch { if {[dict exists $::wviewer::windows $key]} { set top [dict get $::wviewer::windows $key top] } }
    return [expr {$top ne {} && [winfo exists $top]}]
  }
  proc t_menu {m label} { $m invoke [$m index $label] ; catch {update} ; return }

  ## ── F: THE CAMPAIGN FORM'S NOTE AND THE NOTICE ABOUT MISSING OP CARDS ──────
  ## The bench with a block, in the editor's window; a campaign of two points; device
  ## OP parameters asked for. An unsaved edit on the sheet with the autosave off: the
  ## netlist is written without the cards (issue 1938).
  library_new_view glib bench2 ngspice_state1 ngspice_state1
  set bkey [ase::session_key glib bench2 ngspice_state1]
  ase::session_open $bkey [file normalize [xschem cellview_path glib/bench2 ngspice_state1]]
  set BRUN [t_newdir brun]
  set bst [ase::session_state $bkey]
  dict set bst rundir $BRUN ; dict set bst analyses {{type op enabled 1}}
  dict set bst sim_entry {name camp1947} ; dict set bst sweep [t_axis {1 2}]
  dict set bst save_op_params 1
  ase::session_update $bkey $bst
  ase::open_state glib bench2 ngspice_state1
  update
  set btop [ase::ui::window_for $bkey]
  if {$btop eq {} || ![winfo exists $btop]} { error "fixture: no session window of the bench with a block" }
  set bw $btop.camp
  xschem load [ase::ui::design_path $bkey]
  update
  t_open $bkey $bw
  set f0 [t_note1 $bw]
  set NOCARDS "campaign: the last netlist of bench2.sch has no device OP save cards (the sheet has unsaved edits that no autosave file holds), and the OP values of every point then read blank. Save the sheet (File > Save) first: Run Campaign then writes the netlist with the cards"
  set NOCARDSW "ASE: no device OP save cards were added — bench2.sch has unsaved edits, and the autosave backup is off or its file does not hold these edits. Collecting the cards goes down into the blocks and reads the sheet again on the way back, which would lose the edits. Save the sheet (File > Save), then netlist again. The netlist was written, without the cards: after a run from it the OP values of the devices (id, gm, vth and the others) read blank."
  set ab0 1 ; catch {set ab0 $::autosave_backup}
  set ::autosave_backup 0
  xschem set_modify 1
  catch {file delete $TALLY}
  t_click $bw.btns2.run
  set f1 [list [t_tally] [$bw.btns2.prog cget -text] [t_note1 $bw] \
               [lindex [split [$bw.note cget -text] "\n"] 1] \
               [t_says $bkey $btop] [xschem get modified]]
  check "F1 Run Campaign clicked in the form with an unsaved edit on the bench and the\
 autosave off: the campaign runs as before (two points, both run), and the FIRST LINE\
 OF THE FORM'S NOTE is the notice that the netlist was written without the device OP\
 save cards, with its cure (in view inside the form, wrapped, the form's buttons on\
 the screen), the form's own notes under it; the session window's line stands as\
 before, its status the run's; the sheet's edit is still unsaved" \
    [list $f0 $f1 $::t_bg] \
    [list {campaign: 2 points over 1 axis (rload), one simulator process per point} \
          [list {2 0} "2 of 2 done — 2 ran, 0 failed" $NOCARDS \
                {campaign: 2 points over 1 axis (rload), one simulator process per point} \
                [list {Status: Ready} $NOCARDSW] 1] {}]
  ## F2: the form closed and opened again says it still; the reason ended (a campaign
  ## whose netlist has its cards), the note is the form's own again
  catch {uplevel #0 [wm protocol $bw WM_DELETE_WINDOW]} ; update
  t_open $bkey $bw
  set f2a [t_note1 $bw]
  xschem set_modify 0
  set ::autosave_backup $ab0
  t_click $bw.btns2.run
  set f2b [list [t_note1 $bw] [t_says $bkey $btop]]
  check "F2 the form closed and opened again while the reason stands: the notice is the\
 first line of its note. Then a campaign whose netlist has its cards: the notice is\
 gone from the note and from the session window" \
    [list $f2a $f2b $::t_bg] \
    [list $NOCARDS [list {campaign: 2 points over 1 axis (rload), one simulator process per point} {{Status: Ready} {}}] {}]
  ## F3: THE OPEN FORM FOLLOWS THE NOTICE, BOTH WAYS, without being closed. The form is
  ## up (no notice); the sheet edited, the autosave off; Simulation > Netlist > Recreate
  ## from the session window's menu: the notice is the first line of the form's note.
  ## The edit gone, Recreate again: the note is the form's own again.
  set f3 [list [t_note1 $bw]]
  set ::autosave_backup 0
  xschem set_modify 1
  t_menu $btop.mb.sim.netlist [ase::ui::lbl_netlist_recreate]
  lappend f3 [t_note1 $bw] [lindex [t_says $bkey $btop] 1]
  xschem set_modify 0
  set ::autosave_backup $ab0
  t_menu $btop.mb.sim.netlist [ase::ui::lbl_netlist_recreate]
  lappend f3 [t_note1 $bw] [lindex [t_says $bkey $btop] 1] [winfo exists $bw]
  check "F3 the Campaign form up, then a netlist asked from the session window's menu\
 (Netlist > Recreate) of the sheet with an unsaved edit and the autosave off: the\
 notice comes into the form's note as its first line, in view, the buttons on the\
 screen, the form never closed; the edit gone and Recreate again: the notice goes from\
 the note and from the session window" \
    [list $f3 $::t_bg] \
    [list [list {campaign: 2 points over 1 axis (rload), one simulator process per point} $NOCARDS $NOCARDSW \
                {campaign: 2 points over 1 axis (rload), one simulator process per point} {} 1] {}]
  catch {ase::ui::camp_cancel $bkey}

  ## ── W: THE SESSION WINDOWS AND THE SCHEMATIC WINDOW ────────────────────────
  set GRUN [t_newdir grun]
  t_bench $GRUN [t_axis {1 2 3 4}]
  ase::open_state glib bench ngspice_state1
  update
  set gtop [ase::ui::window_for $gkey]
  if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
  set gw $gtop.camp
  ## another session (a third state of the bench), its own window
  library_new_view glib bench ngspice_state3 ngspice_state3
  set gkey3 [ase::session_key glib bench ngspice_state3]
  ase::session_open $gkey3 [file normalize [xschem cellview_path glib/bench ngspice_state3]]
  set st3 [ase::session_state $gkey3]
  dict set st3 rundir [t_newdir grun3] ; dict set st3 analyses {{type op enabled 1}}
  dict set st3 sim_entry {name camp1947}
  ase::session_update $gkey3 $st3
  ase::open_state glib bench ngspice_state3
  update
  set gtop3 [ase::ui::window_for $gkey3]
  if {$gtop3 eq {} || ![winfo exists $gtop3]} { error "fixture: no window of the other session" }
  set WHO3 "ase: a campaign of another session ($gkey) is running in $GRUN, so"
  set DOOR3 "that session's $STOP"
  set S_VIEW3 "$WHO3 the Waveform Viewer is not opened now: wait for it to end, or press Stop in $DOOR3, then ask for Waveform Viewer again"

  ## W4: BETWEEN TWO POINTS THE VIEWER OPENS AS BEFORE (the editor is not busy then).
  ## THE FIRST OF THE W ROWS, so that it reads its own cell on any code: on the code
  ## before this issue the rows after it put viewers up with the error `context busy`,
  ## which leaves a viewer's window the editor's current one with its busy count
  ## raised; which window that is follows the screen's size.
  ## Both viewers closed; a campaign of two points from the form; at the form's own
  ## step between the first point and the second, Tools > Waveform Viewer in each window.
  proc t_vclose {key} {
    set top {}
    catch { set top [dict get $::wviewer::windows $key top] }
    if {$top ne {} && [winfo exists $top]} { catch {uplevel #0 [wm protocol $top WM_DELETE_WINDOW]} ; catch {update} }
  }
  t_vclose $gkey ; t_vclose $gkey3
  set w4closed [list [t_viewer $gkey] [t_viewer $gkey3]]
  t_bench [t_newdir grunc] [t_axis {1 2}]
  catch {ase::ui::populate $gkey} ; update
  t_open $gkey $gw
  catch {file delete $TALLY}
  set ::t_bg {} ; set ::t_btw4 {}
  rename ::ase::ui::camp_step ::ase::ui::t_camp_step_real
  proc ::ase::ui::camp_step {args} {
    global gtop gkey gtop3 gkey3
    if {$::t_btw4 eq {}} {
      set o [list [xschem get semaphore]]
      lappend o [t_echoed [list t_menu $gtop.mb.tools [ase::ui::lbl_waveform_viewer]]] [llength [lsearch -all -glob $::t_echo {ase: a campaign*}]]
      lappend o [t_viewer $gkey] [t_says $gkey $gtop]
      t_menu $gtop3.mb.tools [ase::ui::lbl_waveform_viewer]
      lappend o [t_viewer $gkey3] [t_says $gkey3 $gtop3]
      set ::t_btw4 $o
    }
    return [uplevel 1 [linsert $args 0 ::ase::ui::t_camp_step_real]]
  }
  set w4 [t_ans ase::ui::camp_run $gkey]
  update
  rename ::ase::ui::camp_step {} ; rename ::ase::ui::t_camp_step_real ::ase::ui::camp_step
  set w4v {} ; catch {set w4v [list [dict get $w4 status] [dict get $w4 ran] [dict get $w4 of]]}
  check "W4 between the first and the second point of a campaign of two (the editor not\
 busy), both viewers closed: Tools > Waveform Viewer in the campaign's window and in the\
 other session's opens the viewer as before, nothing is said, the status words stay,\
 no background error; the campaign ends with both points" \
    [list $w4closed $::t_btw4 $w4v $::t_bg] \
    [list {0 0} [list 0 {} 0 1 {{Status: Running} {}} 1 {{Status: Ready} {}}] {done 2 2} {}]
  catch {ase::ui::camp_cancel $gkey}
  t_vclose $gkey ; t_vclose $gkey3
  t_bench $GRUN [t_axis {1 2 3 4}]
  catch {ase::ui::populate $gkey} ; update

  ## W1: THE USER'S CARDS. The Load State browser is up, a state picked, when Run
  ## Campaign is pressed (four slowed points). While the second is waited for:
  ##   the browser's OK; Session > Load State from the menu; Tools > Waveform Viewer of
  ##   the campaign's session and of another session (neither viewer open); Session >
  ##   Load State of the other session; the schematic window's Tools > OP Analyzer.
  t_open $gkey $gw
  t_menu $gtop.mb.session {Load State}
  set lw $gtop.loadst
  set w1pick [list [winfo exists $lw] [expr {[winfo exists $lw] ? [ase::ui::lb_select_value $lw.pw.view.lb ngspice_state2] : {}}]]
  set w1was [t_state $gkey]
  t_wr $SLOWF 1
  catch {file delete $TALLY}
  set ::t_tops0 [t_tops]
  t_at_point2 $gw 4 {
    global gtop gkey gtop3 gkey3 gw
    set lw $gtop.loadst
    set o {}
    ## the browser that was up: its OK
    catch {$lw.b.ok invoke} ; catch {update}
    lappend o [list [winfo exists $lw] [winfo exists $gtop.confirm] [t_says $gkey $gtop] [t_state $gkey]]
    ## the menu entry
    t_menu $gtop.mb.session {Load State}
    lappend o [list [winfo exists $lw] [t_says $gkey $gtop]]
    ## the viewer of the campaign's session, of the other one; the other's Load State
    t_menu $gtop.mb.tools [ase::ui::lbl_waveform_viewer]
    lappend o [list [t_viewer $gkey] [t_says $gkey $gtop]]
    ## THE OTHER SESSION: its Load State works as before (browser, a state picked, OK,
    ## the question about its unsaved edits answered); its viewer is not opened
    t_menu $gtop3.mb.session {Load State}
    set lw3 $gtop3.loadst
    set up3 [winfo exists $lw3]
    if {$up3} {
      ase::ui::lb_select_value $lw3.pw.view.lb ngspice_state2
      catch {$lw3.b.ok invoke} ; catch {update}
      if {[winfo exists $gtop3.confirm]} { catch {$gtop3.confirm.btns.proceed invoke} ; catch {update} }
    }
    lappend o [list $up3 [t_state $gkey3] [t_says $gkey3 $gtop3]]
    t_menu $gtop3.mb.tools [ase::ui::lbl_waveform_viewer]
    lappend o [list [t_viewer $gkey3] [t_says $gkey3 $gtop3]]
    ## the schematic window's Tools menu
    lappend o [list [t_notified {t_menu .menubar.tools {OP Analyzer}}] $::t_note [winfo exists .opa]]
    lappend o [list [t_new $::t_tops0] [string map {active normal} [$gw.btns2.stop cget -state]]]
    return $o
  }
  set w1 [t_ans ase::ui::camp_run $gkey]
  update
  catch {file delete $SLOWF}
  set w1v {} ; catch {set w1v [list [dict get $w1 status] [dict get $w1 ran] [dict get $w1 of]]}
  set w1end [list [t_says $gkey $gtop] [t_says $gkey3 $gtop3] [t_tally] [t_state $gkey]]
  check "W1 a campaign of four points from the form, the Load State browser up with a state\
 picked. While the second point is waited for: the browser's OK closes it, asks no\
 question and loads nothing; Session > Load State brings no browser up; each says in the\
 session window, over the status bar, in view and wrapped, that a campaign is running,\
 that the state is not loaded and to ask again, the status word still the campaign's\
 Running. Tools > Waveform Viewer opens no viewer and raises no error: its sentence in\
 the campaign's window under Running, in the other session's window under Error (no run\
 of that session goes on). THE OTHER SESSION'S Load State works as before: browser, the\
 state picked, its question answered, the state loaded, nothing said. The schematic\
 window's Tools > OP Analyzer says what it says with no campaign. No window stays up,\
 Stop is live. The campaign ends with its four points: both windows read Status:\
 Ready, no line; four decks; the campaign's session as it was; no background error" \
    [list $w1pick $::t_pressed $w1v $w1end $::t_bg] \
    [list {1 1} \
          [list [list 0 0 [list {Status: Running} $S_LOAD] $w1was] \
                [list 0 [list {Status: Running} $S_LOAD]] \
                [list 0 [list {Status: Running} $S_VIEW]] \
                [list 1 {grun2 55} {{Status: Ready} {}}] \
                [list 0 [list {Status: Error} $S_VIEW3]] \
                [list {} [list $OPA_ORD] 0] \
                [list {} normal]] \
          {done 4 4} [list {{Status: Ready} {}} {{Status: Ready} {}} {4 0} $w1was] {}]

  ## W2: THE NEXT ACTIONS, the campaign over: each entry works as before.
  set w2 {}
  set ::t_bg {}
  t_menu $gtop3.mb.tools [ase::ui::lbl_waveform_viewer]
  lappend w2 [list [t_viewer $gkey3] [t_says $gkey3 $gtop3]]
  lappend w2 [list [t_notified {t_menu .menubar.tools {OP Analyzer}}] [regexp {^OP Analyzer: } [lindex $::t_note 0]] \
                   [regexp {campaign} [lindex $::t_note 0]]]
  t_menu $gtop.mb.session {Load State}
  set lw $gtop.loadst
  set up [winfo exists $lw]
  if {$up} {
    ase::ui::lb_select_value $lw.pw.view.lb ngspice_state2
    catch {$lw.b.ok invoke} ; catch {update}
    ## the question about unsaved edits (the campaign's axis is one): answered OK
    if {[winfo exists $gtop.confirm]} { catch {$gtop.confirm.btns.proceed invoke} ; catch {update} }
  }
  lappend w2 [list $up [t_state $gkey] [t_says $gkey $gtop]]
  check "W2 the campaign over, the same entries pressed next: Tools > Waveform Viewer of the\
 other session opens its viewer and says nothing; the schematic window's Tools > OP\
 Analyzer says its own sentence, not the campaign's; Session > Load State brings its\
 browser up and, the state picked and its question answered, loads the state (its run\
 directory and its 55 degrees are the session's). No background error" \
    [list $w2 $::t_bg] \
    [list [list [list 1 {{Status: Ready} {}}] {{} 1 0} [list 1 {grun2 55} {{Status: Ready} {}}]] {}]

  ## W3: A VIEWER THAT IS OPEN IS RAISED AS BEFORE. The viewer of the campaign's
  ## session opened first; a campaign of three points; while the second is waited for,
  ## Tools > Waveform Viewer of both sessions (the other's is open since W2).
  set GRUNB [t_newdir grunb]
  t_bench $GRUNB [t_axis {1 2 3}]
  catch {ase::ui::populate $gkey} ; update
  t_menu $gtop.mb.tools [ase::ui::lbl_waveform_viewer]
  set w3open [t_viewer $gkey]
  t_open $gkey $gw
  t_wr $SLOWF 1
  catch {file delete $TALLY}
  set ::t_bg {}
  t_at_point2 $gw 3 {
    global gtop gkey gtop3 gkey3
    set o {}
    lappend o [t_echoed [list t_menu $gtop.mb.tools [ase::ui::lbl_waveform_viewer]]] [llength $::t_echo]
    lappend o [t_says $gkey $gtop]
    lappend o [t_echoed [list t_menu $gtop3.mb.tools [ase::ui::lbl_waveform_viewer]]] [llength $::t_echo]
    lappend o [t_says $gkey3 $gtop3] [t_viewer $gkey] [t_viewer $gkey3]
    return $o
  }
  set w3 [t_ans ase::ui::camp_run $gkey]
  update
  catch {file delete $SLOWF}
  set w3v {} ; catch {set w3v [list [dict get $w3 status] [dict get $w3 ran] [dict get $w3 of]]}
  check "W3 the viewers of both sessions open before the campaign: Tools > Waveform Viewer\
 pressed in each window while the second point is waited for raises the viewer as\
 before: nothing is said, no line goes up, the status words stay (Running, Ready), no\
 background error; the campaign ends with its three points" \
    [list $w3open $::t_pressed $w3v [t_tally] $::t_bg] \
    [list 1 [list {} 0 {{Status: Running} {}} {} 0 {{Status: Ready} {}} 1 1] {done 3 3} {3 0} {}]
  catch {ase::ui::camp_cancel $gkey}

  ## W5: A SESSION OPENED DURING A POINT WHOSE STATE SAYS ITS VIEWER WAS OPEN (the same
  ## call the library browser makes for a state view). Its window comes up; its viewer
  ## is not opened and no error is raised; the new window says why. The campaign over,
  ## Tools > Waveform Viewer there opens it.
  library_new_view glib bench ngspice_state4 ngspice_state4
  set p4 [file normalize [xschem cellview_path glib/bench ngspice_state4]]
  set st4 [ase::state_load $p4]
  dict set st4 rundir [t_newdir grun4] ; dict set st4 analyses {{type op enabled 1}}
  dict set st4 sim_entry {name camp1947} ; dict set st4 viewer [dict create open 1]
  ase::state_save $p4 $st4
  set gkey4 [ase::session_key glib bench ngspice_state4]
  set GRUND [t_newdir grund]
  t_bench $GRUND [t_axis {1 2 3}]
  catch {ase::ui::populate $gkey} ; update
  t_vclose $gkey ; t_vclose $gkey3
  t_open $gkey $gw
  t_wr $SLOWF 1
  catch {file delete $TALLY}
  set ::t_bg {}
  set S_VIEW4 "ase: a campaign of another session ($gkey) is running in $GRUND, so the Waveform Viewer is not opened now: wait for it to end, or press Stop in that session's $STOP, then ask for Waveform Viewer again"
  t_at_point2 $gw 3 {
    global gkey4
    set o [list [t_ans ase::open_state glib bench ngspice_state4]]
    catch {update}
    set top4 [ase::ui::window_for $gkey4]
    lappend o [expr {$top4 ne {} && [winfo exists $top4]}] [t_viewer $gkey4]
    if {$top4 ne {} && [winfo exists $top4]} { lappend o [t_says $gkey4 $top4] [$top4.status.stat cget -background] }
    return $o
  }
  set w5 [t_ans ase::ui::camp_run $gkey]
  update
  catch {file delete $SLOWF}
  set w5v {} ; catch {set w5v [list [dict get $w5 status] [dict get $w5 ran] [dict get $w5 of]]}
  set top4 [ase::ui::window_for $gkey4]
  set w5end {}
  if {$top4 ne {} && [winfo exists $top4]} {
    lappend w5end [t_says $gkey4 $top4]
    t_menu $top4.mb.tools [ase::ui::lbl_waveform_viewer]
    lappend w5end [t_viewer $gkey4] [t_says $gkey4 $top4]
  }
  set idle4 [expr {$top4 ne {} && [winfo exists $top4] ? [$top4.status.stat cget -background] : {}}]
  check "W5 a session opened while the second point is waited for, its state saying that\
 its viewer was open: the session window comes up, the viewer is not opened, no\
 background error is raised, and the new window says the viewer's sentence over its\
 status bar (in view, wrapped) AS A NOTICE: its status stays Ready in the colour of a\
 window at rest, not Error. The campaign ends with its three points; the line is\
 gone; Tools > Waveform Viewer of that window then opens the viewer" \
    [list $::t_pressed $w5v $w5end $::t_bg] \
    [list [list 1 1 0 [list {Status: Ready} $S_VIEW4] $idle4] {done 3 3} [list {{Status: Ready} {}} 1 {{Status: Ready} {}}] {}]
  catch {ase::ui::camp_cancel $gkey}

  ## W6: ANOTHER SESSION'S LOAD STATE, THE PICKED STATE WITH ITS VIEWER SAVED OPEN, while
  ## the second point is waited for. The state is loaded as before; the viewer cannot
  ## be opened on the busy editor, which is said as a notice: the word of the load
  ## stays. The viewer does not come by itself when the campaign ends.
  t_vclose $gkey ; t_vclose $gkey3
  set GRUNE [t_newdir grune]
  t_bench $GRUNE [t_axis {1 2 3}]
  catch {ase::ui::populate $gkey} ; update
  t_open $gkey $gw
  t_wr $SLOWF 1
  catch {file delete $TALLY}
  set ::t_bg {}
  set S_VIEW6 "ase: a campaign of another session ($gkey) is running in $GRUNE, so the Waveform Viewer is not opened now: wait for it to end, or press Stop in that session's $STOP, then ask for Waveform Viewer again"
  t_at_point2 $gw 3 {
    global gtop3 gkey3
    t_menu $gtop3.mb.session {Load State}
    set lw3 $gtop3.loadst
    set up3 [winfo exists $lw3]
    if {$up3} {
      ase::ui::lb_select_value $lw3.pw.view.lb ngspice_state4
      catch {$lw3.b.ok invoke} ; catch {update}
      if {[winfo exists $gtop3.confirm]} { catch {$gtop3.confirm.btns.proceed invoke} ; catch {update} }
    }
    return [list $up3 [lindex [t_state $gkey3] 0] [t_viewer $gkey3] [t_says $gkey3 $gtop3] \
                 [expr {[$gtop3.status.stat cget -background] eq {red}}]]
  }
  set w6 [t_ans ase::ui::camp_run $gkey]
  update
  catch {file delete $SLOWF}
  set w6v {} ; catch {set w6v [list [dict get $w6 status] [dict get $w6 ran] [dict get $w6 of]]}
  set w6end [list [t_says $gkey3 $gtop3] [t_viewer $gkey3]]
  t_menu $gtop3.mb.tools [ase::ui::lbl_waveform_viewer]
  lappend w6end [t_viewer $gkey3]
  check "W6 another session's Session > Load State by its dialog while the second point is\
 waited for, the picked state saying that its viewer was open: the state is loaded,\
 the viewer is not opened and no background error is raised; that window says the\
 viewer's sentence as a notice, its status still Ready and not red. The campaign ends\
 with its three points: Ready, no line, the viewer still not there; Tools > Waveform\
 Viewer then opens it" \
    [list $::t_pressed $w6v $w6end $::t_bg] \
    [list [list 1 grun4 0 [list {Status: Ready} $S_VIEW6] 0] {done 3 3} [list {{Status: Ready} {}} 0 1] {}]
  catch {ase::ui::camp_cancel $gkey}

  ## W7: THE NOTICE OVER A RUN THAT ENDED WELL. The other session's bar reads what a run
  ## that ended well writes (Ready, green); while a point of the campaign is waited for,
  ## the question of a door nobody pressed (a run's end, the end of a pick) is asked of
  ## it, its viewer closed: the sentence, the word and the green left. The campaign
  ## over: Ready, green, no line.
  t_vclose $gkey ; t_vclose $gkey3
  ase::ui::set_status $gkey3 ok ; update
  set w7was [list [$gtop3.status.stat cget -text] [$gtop3.status.stat cget -background]]
  set GRUNF [t_newdir grunf]
  t_bench $GRUNF [t_axis {1 2 3}]
  catch {ase::ui::populate $gkey} ; update
  t_open $gkey $gw
  t_wr $SLOWF 1
  catch {file delete $TALLY}
  set ::t_bg {}
  set S_VIEW7 "ase: a campaign of another session ($gkey) is running in $GRUNF, so the Waveform Viewer is not opened now: wait for it to end, or press Stop in that session's $STOP, then ask for Waveform Viewer again"
  t_at_point2 $gw 3 {
    global gtop3 gkey3
    return [list [t_ans ase::ui::viewer_refused $gkey3 0] [t_viewer $gkey3] [t_says $gkey3 $gtop3] \
                 [$gtop3.status.stat cget -background]]
  }
  set w7 [t_ans ase::ui::camp_run $gkey]
  update
  catch {file delete $SLOWF}
  set w7v {} ; catch {set w7v [list [dict get $w7 status] [dict get $w7 ran] [dict get $w7 of]]}
  check "W7 a session whose run ended well (Ready, green), the question of a door nobody\
 pressed asked of its closed viewer while a point of another session's campaign is\
 waited for: no viewer, the sentence over the bar, the word still Ready and the bar\
 still green (never Error over a run that ended well). The campaign over: Ready,\
 green, no line" \
    [list $w7was $::t_pressed $w7v [t_says $gkey3 $gtop3] [$gtop3.status.stat cget -background] $::t_bg] \
    [list {{Status: Ready} Green} [list 1 0 [list {Status: Ready} $S_VIEW7] Green] {done 3 3} {{Status: Ready} {}} Green {}]
  catch {ase::ui::camp_cancel $gkey}
}

} err]} {
  check "X0 the suite ran to its end" "RAISED:$err\n[string range $::errorInfo 0 900]" {}
}
t_finish
