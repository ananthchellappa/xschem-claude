## test_ase_campaign_stop_entries_1965.tcl -- issue 1965: Simulation > Stop and the
## Campaign form's Stop reach the session's campaign and a point that is run again;
## three older things of `Re-run Point`.
##
## Run:  tests/headless/run_suites.sh [--nogui] test_ase_campaign_stop_entries_1965
##
## WHAT THE USER MET (issue 1946, Open 8, 12, 14, 16 and 17).
##  1. Simulation > `Stop` during a campaign said `ase: no simulation running for this
##     session` and stopped nothing; the same while a point was run again.
##  2. While `Re-run Point` ran, the Campaign form's `Stop` was greyed: the one way a
##     hand had to stop the point was to close xschem.
##  3. A failed point run again that ended well left `Status: Error` over a table that
##     read `0 failed`; a point the session's campaign does not have was refused as
##     `ase: campaign has no point 1`; the schematic window came over Campaign Results.
##
## THE USER'S CHOICES (7 December 2026, evening): Simulation > `Stop` stops the
## session's campaign as the form's `Stop` does, also a point that is run again; the
## form's `Stop` is live during `Re-run Point` and the refusals said meanwhile name
## it; the status follows the index after every `Re-run Point`, the message says what
## to do, Campaign Results stays in front while its point runs.
##
## Rows K and L need no window (both arms): the command of Simulation > `Stop`, the
## index file read from disk, what the Command window is told, core's sentence. Rows
## D press the entries and buttons, read the status word and the stacking; they need
## a display. The simulator is a stand-in script; every wait is a poll with a bound.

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
set scratch [test_scratch campstop1965]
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
echo CAMP1965-STUB-RAN
exit 0
}
t_wr [file join $BIN campsim] \
  [string map [list @RAW@ $RAWF @TALLY@ $TALLY @SLOWF@ $SLOWF @SLOWRUN@ $SLOWRUN \
                    @MEASV@ $MEASV @ERRD@ $ERRD] $STUB] 0755
catch {ase::sim_register camp1965 [file join $BIN campsim]}
catch {ase::sim_select camp1965}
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
  dict set st sim_entry {name camp1965}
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
set NORUN "ase: no simulation running for this session"
set LINE1 "ase: the campaign was stopped: 1 of its 4 points ran, and shard-0002 was stopped while it ran: that point is shown as not run (-), not as failed"
## 1 when `line` was among what the Command window was told
proc t_told {line} { return [expr {[lsearch -exact $::t_echo $line] >= 0}] }

## ── K: THE COMMAND OF Simulation > `Stop` (and of the `!` button of the strip) ────
## K1: THE USER'S CARD. A campaign of four slowed points of this session (named, as
## the form names it); Simulation > `Stop` while the second point's simulator runs.
set R1 [t_newdir r1]
set st [t_bench $R1 [t_axis {1 2 3 4}] $MEAS]
t_wr $SLOWF 1 ; t_wr $MEASV 0.5 ; catch {file delete $TALLY}
t_when_point 2 { global gkey ; ase::ui::do_stop $gkey ; return pressed }
set k1 [t_echoed [list ase::campaign_run $SIM $st $NL {} $gkey]]
check "K1 Simulation > Stop while the second of four points of the session's campaign runs:\
 the campaign ends there, one point ran, the second is named as stopped, none failed" \
  [list $::t_pressed [t_res $k1]] [list pressed {stopped 1 4 shard-0002}]
check "K1b the index file on disk reads as after the form's Stop: the stopped point's row is\
 -, it is named in the comment line, the first point keeps its results" \
  [list [t_cols $R1] [t_index_stopline $R1]] \
  [list [list {shard-0001 0 shard-0001/bench_ase.raw 0.5} {shard-0002 - - -} {shard-0003 - - -} {shard-0004 - - -}] \
        [list "# stopped while it ran (shown as not run): shard-0002"]]
check "K1c the Command window is told what the form's Stop tells it (the stopped point's own\
 line, then the campaign's line), and not that no simulation is running" \
  [list [t_said $R1] [t_told $NORUN]] \
  [list [list "ase: simulation finished (exit 0), log: <RUN>/campaign/shard-0001/bench_ase.log" \
              "ase: simulation stopped, log: <RUN>/campaign/shard-0002/bench_ase.log" $LINE1] 0]
check "K1d the stopped point's log closes with 'stopped'" [t_foot $R1 shard-0002] {=== stopped after T s ===}

## K2: A POINT THAT IS BEING RUN AGAIN. A campaign of two points to its end; the first
## run again, slowed; Simulation > `Stop` while it runs.
set R2 [t_newdir r2]
set st [t_bench $R2 [t_axis {1 2}] $MEAS]
catch {file delete $SLOWF} ; catch {file delete $TALLY}
set k2a [t_res [t_ans ase::campaign_run $SIM $st $NL {} $gkey]]
t_wr $SLOWF 2 ; catch {file delete $TALLY}
t_when_point 1 { global gkey ; ase::ui::do_stop $gkey ; return pressed }
set k2 [t_echoed [list ase::campaign_rerun $SIM $st $NL 0 $gkey]]
catch {file delete $SLOWF}
set k2v {} ; catch {set k2v [list [dict get $k2 status] [dict get $k2 idx]]}
check "K2 Simulation > Stop while the first of two points is run again: the point is stopped,\
 its row reads - and it is named as stopped, the other point keeps its result, and nothing\
 says that no simulation is running" \
  [list $k2a $::t_pressed $k2v [t_cols $R2] [t_index_stopline $R2] [t_told $NORUN]] \
  [list {done 2 2 {}} pressed {stopped 0} \
        [list {shard-0001 - - -} {shard-0002 0 shard-0002/bench_ase.raw 0.5}] \
        [list "# stopped while it ran (shown as not run): shard-0001"] 0]

## K3: ANOTHER SESSION'S Simulation > `Stop` STOPS THAT SESSION'S OWN RUN ONLY. It has
## none: it says so, and the campaign of the first session runs to its end.
library_new_view glib bench ngspice_state2 ngspice_state2
set gkey2 [ase::session_key glib bench ngspice_state2]
ase::session_open $gkey2 [file normalize [xschem cellview_path glib/bench ngspice_state2]]
set R3 [t_newdir r3]
set st [t_bench $R3 [t_axis {1 2}] $MEAS]
t_wr $SLOWF 1 ; catch {file delete $TALLY}
t_when_point 1 { global gkey2 ; ase::ui::do_stop $gkey2 ; return pressed }
set k3 [t_echoed [list ase::campaign_run $SIM $st $NL {} $gkey]]
catch {file delete $SLOWF}
check "K3 Simulation > Stop of ANOTHER session while a campaign of this one runs: that session\
 is told it has no simulation running, and the campaign runs to its end" \
  [list $::t_pressed [t_res $k3] [t_told $NORUN] [t_index_stopline $R3]] \
  [list pressed {done 2 2 {}} 1 {}]

## K4: WITH NOTHING UNDER WAY the entry says what it said.
set k4 [t_echoed [list ase::ui::do_stop $gkey]]
check "K4 Simulation > Stop with nothing running says that no simulation is running" \
  [list [t_told $NORUN] [llength $::t_echo]] {1 1}

## K5: A CAMPAIGN OF THE SESSION THAT NO FORM STARTED (a script's, the session found
## by its state): Simulation > `Stop` of that session ends it too.
set R5 [t_newdir r5]
set st [t_bench $R5 [t_axis {1 2 3}] $MEAS]
t_wr $SLOWF 1 ; catch {file delete $TALLY}
t_when_point 1 { global gkey ; ase::ui::do_stop $gkey ; return pressed }
set k5 [t_echoed [list ase::campaign_run $SIM $st $NL]]
catch {file delete $SLOWF}
check "K5 a campaign of the session that a script started: Simulation > Stop ends it at the\
 point under way, which is named as stopped" \
  [list $::t_pressed [t_res $k5] [t_told $NORUN]] [list pressed {stopped 0 3 shard-0001} 0]

## ── L: THE SENTENCE THAT REFUSES AN ENTRY WHILE A POINT IS RUN AGAIN ────────────
## L1: core's sentence names the form's Stop where it can be pressed (`form`), as it
## does for a campaign; with no form to press it in (`form` 0) it names none.
set l1 [t_ans ase::campaign_busy_text [ase::campaign_busy_refusal \
          {what point dir {} session s n 2 form 1 mine 1} run]]
set l1b [t_ans ase::campaign_busy_text [ase::campaign_busy_refusal \
          {what point dir {} session s n 2 form 0 mine 1} run]]
check "L1 Netlist and Run refused while a point of the session's campaign is run again: the\
 sentence names Stop in Simulation > Campaign… as the way to end it; with no form it names none" \
  [list $l1 $l1b] \
  [list "ase: a point of this session's campaign is being run again, so Netlist and Run starts nothing now: wait for it to end, or press Stop in Simulation > Campaign…, then press Netlist and Run again" \
        "ase: a point of this session's campaign is being run again, so Netlist and Run starts nothing now: wait for it to end, then press Netlist and Run again"]

## ── D: THE WINDOWS ─────────────────────────────────────────────────────────────
if {![info exists ::has_x] || [info commands winfo] eq {}} {
  puts "skip: D1 D2 D2b D3 D4 D4b D5 D5b D5c D6 D6b D6c D6c2 D6d D6e D7 D9 D10 D11 D12 D13 the entries pressed in the session window, the form's Stop during Re-run Point, the status word, the sentence in view, Campaign Results in front (no DISPLAY)"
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
  proc t_stat {} { global gtop ; return [$gtop.status.stat cget -text] }
  proc t_stopstate {} { global gw ; return [string map {active normal} [$gw.btns2.stop cget -state]] }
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
  proc t_above_still {a b} {
    set t0 [clock milliseconds]
    while {[clock milliseconds] - $t0 < 500} { update ; after 30 }
    return [t_ans wm stackorder $a isabove $b]
  }
  ## 1 when widget `w` lies wholly inside its toplevel and on the screen
  proc t_inview {w} {
    update idletasks
    set t [winfo toplevel $w]
    set x0 [winfo rootx $w] ; set y0 [winfo rooty $w]
    set x1 [expr {$x0 + [winfo width $w]}] ; set y1 [expr {$y0 + [winfo height $w]}]
    return [expr {[winfo ismapped $w] && $x0 >= [winfo rootx $t] && $y0 >= [winfo rooty $t]
                  && $x1 <= [winfo rootx $t] + [winfo width $t] && $y1 <= [winfo rooty $t] + [winfo height $t]
                  && $x1 <= [winfo screenwidth .] && $y1 <= [winfo screenheight .] && $x0 >= 0 && $y0 >= 0}]
  }
  ## the toplevels drawn above the one of widget `w` whose place lies over `w`
  ## (`wm stackorder`, lowest first, and the places of the windows): {} when the
  ## widget is under no window
  proc t_over {w} {
    update
    set t [winfo toplevel $w]
    set so [wm stackorder .]
    set i [lsearch -exact $so $t]
    if {$i < 0} { return NOT-STACKED }
    set x0 [winfo rootx $w] ; set y0 [winfo rooty $w]
    set x1 [expr {$x0 + [winfo width $w]}] ; set y1 [expr {$y0 + [winfo height $w]}]
    set o {}
    foreach u [lrange $so [expr {$i + 1}] end] {
      set a0 [winfo rootx $u] ; set b0 [winfo rooty $u]
      set a1 [expr {$a0 + [winfo width $u]}] ; set b1 [expr {$b0 + [winfo height $u]}]
      if {$x0 < $a1 && $a0 < $x1 && $y0 < $b1 && $b0 < $y1} { lappend o $u }
    }
    return $o
  }
  set ::t_bg {}
  proc ::bgerror {msg} { lappend ::t_bg $msg }
  set SIMMENU $gtop.mb.sim

  ## D1: THE ENTRY, PRESSED IN THE SESSION WINDOW'S MENU, DURING A CAMPAIGN OF THE FORM.
  ## What the user reads afterwards is what they read after the form's own Stop (row W1
  ## of test_ase_campaign_stop_and_front_1946): the form's line, the status word, the
  ## line of Campaign Results.
  t_bench $GRUN [t_axis {1 2 3 4}] $MEAS
  t_open
  t_wr $SLOWF 1 ; catch {file delete $TALLY}
  t_when_point 2 {
    global SIMMENU
    $SIMMENU invoke [$SIMMENU index [ase::ui::lbl_stop]]
    update
    return [list pressed [t_prog]]
  }
  set d1 [t_echoed [list ase::ui::camp_run $gkey]]
  update
  set d1form [t_prog] ; set d1stat [t_stat]
  t_results
  check "D1 Simulation > Stop picked in the session window's menu while the second of four points\
 of the form's campaign runs: the form says at once that a stop was asked; then it says one\
 point was stopped and none failed, the session window reads Ready, Campaign Results counts one\
 stopped point, and nothing said that no simulation is running" \
    [list $::t_pressed $d1form $d1stat [t_resline] [lindex [t_cols $GRUN] 1] [t_told $NORUN] [t_stopstate]] \
    [list [list pressed "point 2 of 4 — running   (rload=2)   stop asked"] \
          "stopped after 1 of 4 — 0 failed, 1 stopped" {Status: Ready} \
          "The run written WHEN: 1 of 4 points ran, 0 failed, 1 stopped while it ran (shown as -)." \
          {shard-0002 - - -} 0 disabled]

  ## D2: THE FORM'S Stop IS LIVE DURING Re-run Point, AND A HAND'S CLICK ON IT STOPS THE
  ## POINT. A campaign of two points to its end; the first row run again, slowed.
  t_bench $GRUN [t_axis {1 2}] $MEAS
  t_open
  catch {file delete $SLOWF} ; catch {file delete $TALLY}
  set d2a [t_ans ase::ui::camp_run $gkey] ; update
  t_results ; t_pick 0
  set d2before [t_stopstate]
  t_wr $SLOWF 2 ; catch {file delete $TALLY}
  t_when_point 1 {
    global gw
    set s [t_stopstate]
    set ::d2line [list [t_prog]]
    t_click $gw.btns2.stop
    lappend ::d2line [t_prog]
    return [list $s clicked]
  }
  set ::d2line {}
  set d2 [t_ans ase::ui::campres_rerun $gkey] ; update
  catch {file delete $SLOWF}
  set d2v {} ; catch {set d2v [dict get $d2 status]}
  check "D2 Re-run Point of the first of two points, slowed: the form's Stop is greyed before,\
 live while the point runs and greyed again after; a click on it stops the point: its row reads\
 -, Campaign Results counts it as stopped, the session window reads Ready" \
    [list $d2before $::t_pressed [t_stopstate] $d2v [lindex [t_cols $GRUN] 0] [t_resline] [t_stat]] \
    [list disabled {normal clicked} disabled stopped {shard-0001 - - -} \
          "The run written WHEN: 1 of 2 points ran, 0 failed, 1 stopped while it ran (shown as -)." {Status: Ready}]

  ## D2b (the second pass): THE FORM'S LINE, while the point runs again, after the click
  ## on Stop, and when the point has ended: then the three figures of the table, in
  ## the form a stopped campaign has (it read the campaign's old `2 of 2 done`).
  check "D2b the form's line: 'running again' while the point runs, 'stop asked' after the click,\
 and 'stopped after 1 of 2 — 0 failed, 1 stopped' when the point has ended" \
    [list $::d2line [t_prog]] \
    [list [list "point 1 of 2 — running again" "point 1 of 2 — running again   stop asked"] \
          "stopped after 1 of 2 — 0 failed, 1 stopped"]

  ## D3: THE REFUSAL SAID MEANWHILE NAMES THE FORM'S Stop, AND ITS CURE WORKS. The form
  ## is closed; Re-run Point of the first row, slowed; Netlist and Run picked in the
  ## session window's menu is refused with the sentence; then what the sentence says is
  ## done: Simulation > Campaign… is picked and Stop clicked in the form that opens.
  catch {ase::ui::camp_cancel $gkey} ; update
  t_pick 0
  t_wr $SLOWF 2 ; catch {file delete $TALLY}
  t_when_point 1 {
    global SIMMENU gkey gw gtop
    $SIMMENU invoke [$SIMMENU index [ase::ui::lbl_netlist_and_run]]
    update
    set why [ase::ui::status_why_text $gkey]
    set o [list $why [t_inview $gtop.why]]
    $SIMMENU invoke [$SIMMENU index [ase::ui::lbl_camp_menu]]
    t_until [list winfo ismapped $gw] 8000 ; update
    lappend o [t_stopstate] [t_inview $gw.btns2.stop]
    t_click $gw.btns2.stop
    return $o
  }
  set d3 [t_ans ase::ui::campres_rerun $gkey] ; update
  catch {file delete $SLOWF}
  set d3v {} ; catch {set d3v [dict get $d3 status]}
  check "D3 Netlist and Run picked while a point is run again: the sentence over the status bar\
 is whole in view and names Stop in Simulation > Campaign…; that entry picked, the form opens\
 with a live Stop in view, and a click on it stops the point" \
    [list $::t_pressed $d3v [lindex [t_cols $GRUN] 0]] \
    [list [list "ase: a point of this session's campaign is being run again, so Netlist and Run starts nothing now: wait for it to end, or press Stop in Simulation > Campaign…, then press Netlist and Run again" 1 normal 1] \
          stopped {shard-0001 - - -}]

  ## D4: Simulation > `Stop` DURING Re-run Point, picked in the menu.
  t_pick 0
  t_wr $SLOWF 2 ; catch {file delete $TALLY}
  t_when_point 1 {
    global SIMMENU
    $SIMMENU invoke [$SIMMENU index [ase::ui::lbl_stop]] ; update
    return pressed
  }
  set d4 [t_echoed [list ase::ui::campres_rerun $gkey]] ; update
  catch {file delete $SLOWF}
  set d4v {} ; catch {set d4v [dict get $d4 status]}
  check "D4 Simulation > Stop picked while a point is run again: the point is stopped and reads\
 as every stopped point (row -, counted as stopped, Ready), and nothing said that no simulation\
 is running" \
    [list $::t_pressed $d4v [lindex [t_cols $GRUN] 0] [t_resline] [t_stat] [t_told $NORUN]] \
    [list pressed stopped {shard-0001 - - -} \
          "The run written WHEN: 1 of 2 points ran, 0 failed, 1 stopped while it ran (shown as -)." {Status: Ready} 0]

  ## D4b (the second pass): THE `!` BUTTON of the session window's strip, CLICKED while
  ## the point runs again.
  t_pick 0
  t_wr $SLOWF 2 ; catch {file delete $TALLY}
  t_when_point 1 {
    global gtop
    set b $gtop.strip.stop
    set o [list [$b cget -text] [winfo ismapped $b]]
    t_click $b
    return $o
  }
  set d4b [t_echoed [list ase::ui::campres_rerun $gkey]] ; update
  catch {file delete $SLOWF}
  set d4bv {} ; catch {set d4bv [dict get $d4b status]}
  check "D4b the ! button of the strip clicked while a point is run again: the point is stopped,\
 its row reads -, and nothing said that no simulation is running" \
    [list $::t_pressed $d4bv [lindex [t_cols $GRUN] 0] [t_told $NORUN]] \
    [list {! 1} stopped {shard-0001 - - -} 0]

  ## D5: THE STATUS FOLLOWS THE INDEX AFTER EVERY Re-run Point. A campaign of two points
  ## whose first fails: Error. That point run again, ending well: Ready, with no
  ## sentence, as Campaign Results reads 0 failed. Then the second run again, failing:
  ## Error, as Campaign Results reads 1 failed.
  catch {ase::ui::camp_cancel $gkey} ; update
  t_open
  catch {file delete $SLOWF} ; catch {file delete $TALLY}
  t_errors [list shard-0001 "Error: no such model"]
  set d5a [t_ans ase::ui::camp_run $gkey] ; update
  t_errors {}
  t_results
  set d5 [list [t_stat] [t_resline]]
  set d5p [list [t_prog]]
  t_pick 0
  t_ans ase::ui::campres_rerun $gkey ; update
  lappend d5 [t_stat] [ase::ui::status_why_up $gkey] [t_resline]
  lappend d5p [t_prog]
  t_errors [list shard-0002 "Error: no such model"]
  t_pick 1
  t_ans ase::ui::campres_rerun $gkey ; update
  t_errors {}
  lappend d5 [t_stat] [t_resline]
  lappend d5p [t_prog]
  t_pick 1
  t_ans ase::ui::campres_rerun $gkey ; update
  lappend d5 [t_stat]
  lappend d5p [t_prog]
  check "D5 a failed point run again that ends well: the session window reads Ready with no\
 sentence, as Campaign Results reads 0 failed; a point run again that fails: Error, as Campaign\
 Results reads 1 failed; that one run again and ending well: Ready" \
    $d5 [list {Status: Error} "The run written WHEN: 2 of 2 points ran, 1 failed." \
              {Status: Ready} {} "The run written WHEN: 2 of 2 points ran, 0 failed." \
              {Status: Error} "The run written WHEN: 2 of 2 points ran, 1 failed." \
              {Status: Ready}]

  ## D5b (the second pass): THE FORM'S LINE FOLLOWS THE TABLE after a re-run that ends
  ## well and after one that fails (it kept the campaign's old figures).
  check "D5b the form's line after the campaign with a failed point, after that point run again\
 and ending well, after the other run again and failing, after that one ending well" \
    $d5p [list "2 of 2 done — 1 ran, 1 failed" "2 of 2 done — 2 ran, 0 failed" \
               "2 of 2 done — 1 ran, 1 failed" "2 of 2 done — 2 ran, 0 failed"]
  ## D5c (the second pass): WHERE THE TABLE TURNS A GREEN Ready INTO A RED Error. A campaign
  ## whose first point fails: what the bar reads at its end (the word, the colour,
  ## the line over it). The bar then green (as a run of the session that ended well
  ## leaves it); the SECOND point run again, ending well: the table still holds the
  ## failed point, and the bar reads what it read when the campaign ended.
  t_errors [list shard-0001 "Error: no such model"]
  t_ans ase::ui::camp_run $gkey ; update
  t_errors {}
  catch {ase::ui::campres_refresh $gkey} ; update
  proc t_bar {} { global gtop gkey ; return [list [t_stat] [$gtop.status.stat cget -background] [ase::ui::status_why_up $gkey]] }
  set d5cA [t_bar]
  ase::ui::set_status $gkey ok ; update
  set d5c0 [lrange [t_bar] 0 1]
  t_pick 1
  t_ans ase::ui::campres_rerun $gkey ; update
  set d5cB [t_bar]
  puts "MEASURE D5c the bar when a campaign ends with a failed point: $d5cA"
  check "D5c a green Ready, then another point run again that ends well over a table with a failed\
 point: the bar reads what it reads when Run Campaign ends with that table (word, colour, line)" \
    [list [lrange $d5cA 0 1] $d5c0 [expr {$d5cB eq $d5cA}] [t_resline]] \
    [list {{Status: Error} red} {{Status: Ready} Green} 1 "The run written WHEN: 2 of 2 points ran, 1 failed."]
  t_pick 0
  t_ans ase::ui::campres_rerun $gkey ; update

  ## D6: A POINT THE SESSION'S CAMPAIGN DOES NOT HAVE. The table on disk has two points;
  ## the session's campaign is changed to one point (as in a session that did not run
  ## the campaign itself); the second row is selected and Re-run Point pressed. The
  ## sentence counts as the table does (from 1), says why and what to do, is whole in
  ## view above the table, and the index on disk is as it was.
  set d6idx [t_rd [file join $GRUN campaign index.tsv]]
  t_bench $GRUN [t_axis {1}] $MEAS
  t_pick 1
  catch {file delete $TALLY}
  set d6 [t_echoed [list ase::ui::campres_rerun $gkey]] ; update
  set D6 "ase: the table's point 2 is not a point of this session's campaign, which has 1 point now, so it cannot be run again: set the campaign up as it ran in Simulation > Campaign… and press OK (the table has 2 points), then press Re-run Point again; or press Run Campaign there for a new table, select a point of it and press Re-run Point"
  check "D6 Re-run Point of the second row of a table of two points in a session whose campaign\
 has one point: the sentence counts from 1 and names the cure, stands over the status bar and\
 whole in view above the table; nothing ran and the index file is as it was" \
    [list [t_told $D6] [ase::ui::status_why_up $gkey] [$RES.run cget -text] [t_inview $RES.run] \
          [expr {[winfo reqwidth $RES.run] <= [winfo width $RES]}] \
          [lindex [t_tally] 0] [expr {[t_rd [file join $GRUN campaign index.tsv]] eq $d6idx}] [t_stat]] \
    [list 1 $D6 $D6 1 1 0 1 {Status: Error}]
  ## D6b: THE CURE THE SENTENCE NAMES, FOLLOWED: the campaign set up as it ran (two
  ## points) in the form, then Re-run Point again: the point runs and the sentence goes.
  t_bench $GRUN [t_axis {1 2}] $MEAS
  update
  set d6lift [list [ase::ui::status_why_up $gkey] [t_stat] [expr {[$RES.run cget -text] eq $D6}]]
  t_pick 1
  set d6b [t_ans ase::ui::campres_rerun $gkey] ; update
  set d6bv {} ; catch {set d6bv [dict get $d6b status]}
  check "D6b the campaign set up as it ran: the sentence goes from both windows at once and the\
 status word is what it was before the press; Re-run Point pressed again: the point runs and\
 the session window reads Ready" \
    [list $d6lift $d6bv [ase::ui::status_why_up $gkey] [t_resline] [t_stat]] \
    [list {{} {Status: Ready} 0} done {} "The run written WHEN: 2 of 2 points ran, 0 failed." {Status: Ready}]

  ## D6c: THE OTHER CURE THE SENTENCE NAMES, FOLLOWED AS WRITTEN: the session's campaign
  ## has one point again and the second row is refused again; Run Campaign pressed
  ## in the form writes a new table, of one point; a point of it selected, Re-run
  ## Point runs it. (THE SECOND PASS: the sentence ended `then press Re-run Point
  ## again` for both cures, and after this one that press said `select a point in
  ## the table first`: the new table has no row selected. D6c2 holds that reading.)
  t_bench $GRUN [t_axis {1}] $MEAS
  t_pick 1
  t_ans ase::ui::campres_rerun $gkey ; update
  set d6c [list [expr {[ase::ui::status_why_up $gkey] eq $D6}]]
  t_open
  t_click $gw.btns2.run ; update
  catch {ase::ui::campres_refresh $gkey} ; update
  lappend d6c [llength [t_cols $GRUN]] [ase::ui::status_why_up $gkey] [t_resline] [t_stat]
  set d6c2 [list [$RES.tv selection]]
  t_pick 0
  set d6cr [t_ans ase::ui::campres_rerun $gkey] ; update
  catch {lappend d6c [dict get $d6cr status]}
  check "D6c the second row refused again; Run Campaign pressed in the form: a new table of one\
 point, the sentence gone, Ready; Re-run Point of its row runs" \
    $d6c [list 1 1 {} "The run written WHEN: 1 of 1 point ran, 0 failed." {Status: Ready} done]
  check "D6c2 the new table has no row selected, which is why the sentence says to select one" $d6c2 {{}}
  t_bench $GRUN [t_axis {1 2}] $MEAS
  t_open
  t_click $gw.btns2.run ; update
  catch {ase::ui::campres_refresh $gkey} ; update

  ## D6d: A SESSION WITH NO CAMPAIGN SET UP (no axis), as one that did not run the
  ## campaign itself: every row of the table is refused, the first too, and the
  ## sentence names the one cure such a session has (Run Campaign is greyed there).
  set d6didx [t_rd [file join $GRUN campaign index.tsv]]
  t_bench $GRUN {} $MEAS
  t_pick 0
  catch {file delete $TALLY}
  set d6d [t_echoed [list ase::ui::campres_rerun $gkey]] ; update
  set D6D "ase: this session has no campaign set up, so the table's point 1 cannot be run again: set the campaign up as it ran in Simulation > Campaign… and press OK (the table has 2 points), then press Re-run Point again"
  t_open
  set d6drun [string map {active normal} [$gw.btns2.run cget -state]]
  catch {ase::ui::camp_cancel $gkey} ; update
  check "D6d Re-run Point of the first row in a session with no campaign set up: the sentence\
 says so and names the cure (not Run Campaign, which is greyed in that form); nothing ran and\
 the index file is as it was" \
    [list [t_told $D6D] [ase::ui::status_why_up $gkey] [$RES.run cget -text] [t_inview $RES.run] \
          [lindex [t_tally] 0] [expr {[t_rd [file join $GRUN campaign index.tsv]] eq $d6didx}] $d6drun] \
    [list 1 $D6D $D6D 1 0 1 disabled]
  t_bench $GRUN [t_axis {1 2}] $MEAS
  t_pick 0
  set d6dr [t_ans ase::ui::campres_rerun $gkey] ; update
  set d6dv {} ; catch {set d6dv [dict get $d6dr status]}
  check "D6e ...the campaign set up as it ran, Re-run Point again: the point runs and the sentence goes" \
    [list $d6dv [ase::ui::status_why_up $gkey] [t_stat]] [list done {} {Status: Ready}]

  ## D7: Campaign Results STAYS IN FRONT WHILE ITS POINT RUNS. The design is open in a
  ## window under Campaign Results (they overlap) and ANOTHER schematic window is the
  ## current one, so the press brings the design window forward
  ## (ase::ui::route_design), as a session's first run does. While the point runs:
  ## Campaign Results is above the schematic window, and the keyboard is where it was.
  catch {ase::ui::camp_cancel $gkey} ; update
  ase::ui::design_window $gkey ; update
  set dwin [xschem get current_win_path]
  set DW [winfo toplevel $dwin]
  set OTHER [t_wr [file join $scratch other.sch] "v {xschem version=3.4.8 file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\n"]
  xschem new_schematic create {} $OTHER ; update
  set owin [xschem get current_win_path]
  wm geometry $DW 700x500+60+60 ; wm geometry $RES +120+60 ; wm geometry $gtop +900+560 ; update
  catch {xschem new_schematic switch $owin} ; update
  raise $RES ; update
  set d70 [list [expr {$owin ne $dwin}] [t_above $RES $DW]]
  t_pick 0
  t_wr $SLOWF 3 ; catch {file delete $TALLY}
  t_when_point 1 {
    global RES DW gtop gkey SIMMENU
    set o [list [t_above $RES $DW]]
    ## the raise of Campaign Results leaves the keyboard where it is
    catch {focus -force $gtop} ; update
    set fw [test_keyboard_where $gtop]
    lappend o [list [t_ans ase::ui::campres_front $gkey] [expr {[focus] eq $fw}]]
    ## D8: the user puts Campaign Results behind by hand (a click on the schematic
    ## window raises it): it stays behind...
    raise $DW ; update
    lappend o [t_above_still $RES $DW]
    ## ...until a refusal said meanwhile (Netlist and Run in the session window's
    ## menu) has brought other windows forward: Campaign Results is in front again,
    ## where it does not cover the sentence
    $SIMMENU invoke [$SIMMENU index [ase::ui::lbl_netlist_and_run]] ; update
    lappend o [string match {*a point of this session's campaign is being run again*} [ase::ui::status_why_text $gkey]] \
              [t_above $RES $DW]
    return $o
  }
  set d7 [t_ans ase::ui::campres_rerun $gkey] ; update
  catch {file delete $SLOWF}
  set d7v {} ; catch {set d7v [dict get $d7 status]}
  check "D7 Re-run Point pressed with the schematic window under Campaign Results and another\
 window current: while the point runs Campaign Results is above the schematic window and raising it\
 leaves the keyboard where it was; D8 the schematic window brought over it by hand stays over it; a\
 refusal said meanwhile puts Campaign Results above the schematic window again" \
    [list $d70 $::t_pressed $d7v] [list {1 1} {1 {1 1} 0 1 1} done]
  ## D9: after the point has ended nothing is raised any more
  raise $DW ; update
  catch {ase::ui::camp_front_all} ; update
  check "D9 after the point has ended Campaign Results is not brought forward again" \
    [t_above_still $RES $DW] 0
  ## D12 (the second pass): THE FORM, WHEN IT IS OPEN, IS IN FRONT TOO, AND ITS Stop IS UNDER
  ## NO WINDOW. The windows as in the user's saved places at 1366x768: the form and
  ## Campaign Results overlap, the schematic window lies under both and over the
  ## form's Stop, another schematic window is the current one. Re-run Point; while
  ## the point runs: the form and Campaign Results are above the schematic window,
  ## the form's Stop is under no window (by the stacking and the windows' places),
  ## and raising them left the keyboard where it was. Then the schematic window is
  ## brought over them by hand: it stays there.
  t_bench $GRUN [t_axis {1 2}] $MEAS
  t_open
  wm geometry $DW 900x700+0+0 ; wm geometry $gw +421+59 ; wm geometry $RES +679+0 ; update
  catch {xschem new_schematic switch $owin} ; update
  raise $gw ; raise $RES ; update
  t_pick 0
  set d12b [list [t_over $gw.btns2.stop]]
  t_wr $SLOWF 3 ; catch {file delete $TALLY}
  t_when_point 1 {
    global RES DW gw gtop gkey
    set o [list [t_above $gw $DW] [t_above $RES $DW] [t_stopstate] [t_over $gw.btns2.stop]]
    catch {focus -force $gtop} ; update
    set fw [test_keyboard_where $gtop]
    lappend o [list [t_ans ase::ui::campres_front $gkey] [expr {[focus] eq $fw}] [t_over $gw.btns2.stop]]
    raise $DW ; update
    lappend o [t_above_still $gw $DW] [t_above_still $RES $DW]
    return $o
  }
  set d12 [t_ans ase::ui::campres_rerun $gkey] ; update
  catch {file delete $SLOWF}
  puts "MEASURE D12 screen [winfo screenwidth .]x[winfo screenheight .]: form [wm geometry $gw], Campaign Results [wm geometry $RES], form above Campaign Results=[t_ans wm stackorder $gw isabove $RES]"
  check "D12 Re-run Point with the Campaign form open and the schematic window over its Stop: while\
 the point runs the form and Campaign Results are above the schematic window, the form's Stop is\
 live and under no window, the keyboard is where it was; the schematic window brought over them\
 by hand stays over them" \
    [list $d12b $::t_pressed] [list {{}} {1 1 normal {} {1 1 {}} 0 0}]

  ## D13 (the second pass): WITH THE FORM CLOSED, THE LINE ABOVE THE TABLE SAYS HOW TO STOP
  ## THE POINT WHILE IT RUNS, whole in view and under no window; the first way it
  ## names is followed (Simulation > Stop in the session window's menu); when the
  ## point has ended the line is the table's own again.
  catch {ase::ui::camp_cancel $gkey} ; update
  raise $RES ; update
  t_pick 0
  t_wr $SLOWF 2 ; catch {file delete $TALLY}
  t_when_point 1 {
    global RES SIMMENU
    set o [list [$RES.run cget -text] [t_inview $RES.run] [t_over $RES.run]]
    ## D13b (the closing pass): THE LINE STANDS THROUGH A REFRESH OF Campaign Results while
    ## the point runs: a pick of the Scatter's X (the event the combobox's own pick
    ## delivers, generated on the widget; the drop-down list is not clicked) runs
    ## ase::ui::campres_refresh, which wrote the table's line over the running point
    event generate $RES.sc.x <<ComboboxSelected>> ; update
    lappend o [expr {[$RES.run cget -text] eq [lindex $o 0]}]
    $SIMMENU invoke [$SIMMENU index [ase::ui::lbl_stop]] ; update
    return $o
  }
  set d13 [t_ans ase::ui::campres_rerun $gkey] ; update
  catch {file delete $SLOWF}
  set d13v {} ; catch {set d13v [dict get $d13 status]}
  check "D13 the form closed: while the point runs again the line above the table names Simulation >\
 Stop and the form's Stop, whole in view and under no window, and stands through a pick of the Scatter's X; Simulation > Stop stops the point,\
 and the line then counts it as stopped" \
    [list $::t_pressed $d13v [t_resline]] \
    [list [list "Point 1 of 2 is being run again; to stop it pick Simulation > Stop in the session window, or press Stop in Simulation > Campaign…" 1 {} 1] \
          stopped "The run written WHEN: 1 of 2 points ran, 0 failed, 1 stopped while it ran (shown as -)."]

  ## D11: WITH A SECOND SESSION WINDOW OPEN. While a point of the first session is run
  ## again: Simulation > Stop picked in the SECOND session's menu stops nothing of the
  ## first (that session is told it has no simulation running); Netlist and Run picked
  ## there is refused with a sentence that names the first session and Stop in that
  ## session's form; that Stop, clicked, stops the point, and the second session's
  ## sentence goes when the point has ended.
  ase::open_state glib bench ngspice_state2 ; update
  set gtop2 [ase::ui::window_for $gkey2]
  set SIM2 $gtop2.mb.sim
  t_bench $GRUN [t_axis {1 2}] $MEAS
  t_open
  t_pick 0
  t_wr $SLOWF 2 ; catch {file delete $TALLY}
  t_when_point 1 {
    global SIM2 gkey2 gw
    $SIM2 invoke [$SIM2 index [ase::ui::lbl_stop]] ; update
    set o [list [t_told $::NORUN] [dict get [ase::campaign_under_way] sim]]
    $SIM2 invoke [$SIM2 index [ase::ui::lbl_netlist_and_run]] ; update
    lappend o [ase::ui::status_why_up $gkey2] [t_stopstate]
    t_click $gw.btns2.stop
    return $o
  }
  set d11 [t_echoed [list ase::ui::campres_rerun $gkey]] ; update
  catch {file delete $SLOWF}
  set d11v {} ; catch {set d11v [dict get $d11 status]}
  check "D11 a second session window open while a point of the first is run again: its Simulation >\
 Stop stops nothing of the first; its Netlist and Run is refused with the first session's name\
 and Stop in that session's form, which is live; that Stop stops the point, and the second\
 session's sentence goes" \
    [list $::t_pressed $d11v [ase::ui::status_why_up $gkey2]] \
    [list [list 1 1 "ase: a point of the campaign of another session ($gkey) is being run again in [file normalize $GRUN], so Netlist and Run starts nothing now: wait for it to end, or press Stop in that session's Simulation > Campaign…, then press Netlist and Run again" normal] \
          stopped {}]
  check "D10 nothing raised in the background" $::t_bg {}
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
