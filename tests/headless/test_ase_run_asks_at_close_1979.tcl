## test_ase_run_asks_at_close_1979.tcl -- issue 1979: a simulation that is under way is
## asked about at the main window's close button and at File > Quit Xschem.
##
## Run:  tests/headless/run_suites.sh [--nogui] test_ase_run_asks_at_close_1979
##
## WHAT THE USER MET (issue 1964, Open 3). An ordinary run (no campaign) that was under
## way when xschem ended was cut with it: no results, no closing line in its log, and
## nothing said so. THE USER'S CHOICE (7 December 2026): "Ask at the close button and at
## File > Quit Xschem, as for a campaign".
##
## Rows N need no window (both arms): what counts as a run under way, and that nothing
## is asked where there is no window to ask in. Rows D press File > Quit Xschem and the
## main window's close button during a run of a session window; they need a display.
## `exit` is a stand-in that counts. The simulator is a stand-in script that lasts for as
## long as a file is there; every wait is a poll with a bound.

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
set scratch [test_scratch runquit1979]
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
echo RUN1979-STUB-RAN
exit 0
}
t_wr [file join $BIN stopsim] \
  [string map [list @RAW@ $RAWF @TALLY@ $TALLY @HOLD@ $HOLD @SIMPID@ $SIMPID @FAILNOW@ $FAILNOW] $STUB] 0755
catch {ase::sim_register run1979 [file join $BIN stopsim]}
catch {ase::sim_select run1979}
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
  dict set st sim_entry {name run1979}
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
## ── N: WHAT COUNTS, AND NO WINDOW TO ASK IN (both arms) ────────────────────────
## N1 IS A GUARD, not a row that saw the defect: with no run under way nothing may be
## asked. On the code before this issue it is red only because the procs it calls were
## not there.
check "N1 no run under way: nothing is listed and the close goes on unasked" \
  [list [t_ans ase::ui::runs_under_way] [t_ans ase::ui::runquit_ask {error not-run}] [t_ans run_close_ask {error not-run}]] {{} 1 1}
set R1 [t_newdir n1]
set st [t_bench $R1]
t_wr [file join $R1 bench.spice] $NL
t_wr $HOLD held ; catch {file delete $TALLY} ; catch {file delete $SIMPID}
set id1 [t_ans ase::run_deck $st [file join $R1 bench.spice]]
set n2live [t_until {expr {[t_decks] >= 1 && [t_simpid] ne {NOFILE}}} 30000]
set n2pid [t_simpid]
check "N2 a run started with no session window is listed, once, by the id of its process pipe" \
  [list $n2live [t_ans ase::ui::runs_under_way]] [list 1 [list [list {} $id1]]]
if {![info exists ::has_x] || [info commands winfo] eq {}} {
  check "N3 without a display there is no window to ask in: the close goes on, and the run is not touched" \
    [list [t_ans run_close_ask {error not-run}] [t_running $n2pid]] {1 1}
} else {
  puts "skip: N3 a run under way with no window to ask in (this arm has a display; rows D ask)"
}
catch {file delete $HOLD}
set n4done [t_until [list expr "!\[info exists ::execute(pipe,$id1)\]"] 30000]
check "N4 when the run has ended nothing is listed any more" [list $n4done [t_ans ase::ui::runs_under_way]] {1 {}}

## ── D: THE TWO DOORS, DURING A RUN OF A SESSION WINDOW ─────────────────────────
if {![info exists ::has_x] || [info commands winfo] eq {}} {
  puts "skip: D1 D2 D3 D4 D5 D6 D7 the box at File > Quit Xschem and at the close button during a run (no DISPLAY)"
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
  rename ::exit ::t_real_exit
  proc ::exit {args} { incr ::t_exits }
  set ::t_exits 0
  set B .aserunquit
  ## the box as a user finds it: title, buttons, whole on the screen, what it says
  proc t_box {} {
    global B
    if {![t_until [list expr "\[winfo exists $B\] && \[winfo ismapped $B\]"] 8000]} { return NO-BOX }
    update
    set inview [expr {[winfo viewable $B] && [winfo rootx $B] >= 0 && [winfo rooty $B] >= 0
      && [winfo rootx $B] + [winfo width $B] <= [winfo screenwidth .]
      && [winfo rooty $B] + [winfo height $B] <= [winfo screenheight .] ? 1 : 0}]
    set txt [string map [list \n { }] [$B.msg cget -text]]
    ## the words say what is true at the door: at File > Quit Xschem it is xschem that ends
    ## (`quit`), at the close button it is the window that closes (`close`)
    set door other
    if {[regexp {Quit again when it has ended; xschem does not end by itself\.} $txt]
        && [regexp {Then the quit goes on: it asks about unsaved changes as at any other time, and xschem ends\.} $txt]} { set door quit }
    if {[regexp {Close again when it has ended; nothing closes by itself\.} $txt]
        && [regexp {Then the window closes as it does at any other time\.} $txt]} { set door close }
    return [list [wm title $B] [$B.btns.finish cget -text] [$B.btns.close cget -text] $inview \
      [regexp {^A simulation is running: “bench” \(ASE-L window [0-9]+\)\.} $txt] $door]
  }
  set BOXOK [list {A simulation is running} {Let it finish} {Stop it and close} 1 1 quit]
  set BOXCL [list {A simulation is running} {Let it finish} {Stop it and close} 1 1 close]
  proc t_start {} {
    global HOLD TALLY SIMPID gtop
    t_wr $HOLD held ; catch {file delete $TALLY} ; catch {file delete $SIMPID}
    t_menu $gtop [ase::ui::lbl_netlist_and_run]
    return [t_until {expr {[ase::ui::run_busy $::gkey] ne {} && [t_simpid] ne {NOFILE}}} 60000]
  }
  ## the session saved, so that only the run is asked about
  catch {ase::ui::save_state $gkey}
  set dirty0 [t_ans ase::session_dirty $gkey]
  set d1live [t_start]
  set d1pid [t_simpid]
  set ::t_exits 0
  catch {quit_xschem} ; update
  set d1box [t_box]
  set d1held $::t_exits
  catch {$B.btns.finish invoke} ; update
  after 300 ; update
  check "D1 File > Quit Xschem during Netlist and Run: xschem is not ended; the box `A simulation is running` comes up whole on the screen, names the cell and its session window and says, in the words of this door, that xschem does not end by itself; `Let it finish`: the box goes, xschem is not ended, the simulator runs on and the window reads Running" \
    [list $d1live $d1box $d1held [winfo exists $B] $::t_exits [t_running $d1pid] [$gtop.status.stat cget -text]] \
    [list 1 $BOXOK 0 0 0 1 {Status: Running}]
  set ::t_exits 0
  uplevel #0 [wm protocol . WM_DELETE_WINDOW] ; update
  set d2box [t_box]
  catch {$B.btns.finish invoke} ; update
  check "D2 the main window's close button during the same run: the same box, in the words of that door (the window closes); `Let it finish`: xschem is not ended, the simulator runs on" \
    [list $d2box $::t_exits [t_running $d1pid]] [list $BOXCL 0 1]
  ## the close button's other script (the tabbed interface the other way)
  set tab0 $::tabbed_interface
  set ::tabbed_interface [expr {!$tab0}] ; setup_tabbed_interface ; update
  set ::t_exits 0
  uplevel #0 [wm protocol . WM_DELETE_WINDOW] ; update
  set d3box [t_box]
  catch {$B.btns.finish invoke} ; update
  set ::tabbed_interface $tab0 ; setup_tabbed_interface ; update
  check "D3 the same with the tabbed interface switched the other way (the close button's other script)" \
    [list $d3box $::t_exits [t_running $d1pid]] [list $BOXCL 0 1]
  ## the session window minimized: the box belongs to the main window
  wm iconify $gtop ; update
  t_until [list expr "\[wm state $gtop\] eq {iconic}"] 5000
  set ::t_exits 0
  catch {quit_xschem} ; update
  set d4box [t_box]
  catch {$B.btns.finish invoke} ; update
  check "D4 the session window minimized, File > Quit Xschem: the box comes up whole on the screen all the same; `Let it finish` leaves the session window minimized and the run going" \
    [list $d4box $::t_exits [wm state $gtop] [t_running $d1pid]] [list $BOXOK 0 iconic 1]
  wm deiconify $gtop ; update
  ## a script's end of xschem is never asked
  set ::t_exits 0
  catch {xschem exit closewindow force} ; update
  check "D5 `xschem exit closewindow force` from a script during the run: nothing is asked, xschem ends" \
    [list [winfo exists $B] $::t_exits] {0 1}
  ## Stop it and close
  set ::t_exits 0
  catch {quit_xschem} ; update
  set d6box [t_box]
  catch {$B.btns.close invoke}
  set d6end [t_until {expr {$::t_exits >= 1}} 30000]
  check "D6 File > Quit Xschem, `Stop it and close`: the run is stopped as Simulation > Stop stops it (the simulator is gone, its log on disk closes with 'stopped', the window reads Stopped), then xschem ends, once, with no other question" \
    [list $d6box $d6end $::t_exits [t_running $d1pid] [t_foot [file join $GRUN bench_ase.log]] [$gtop.status.stat cget -text] $dirty0] \
    [list $BOXOK 1 1 0 {=== stopped after T s ===} {Status: Stopped} 0]
  ## D7 (the second pass): AN EDIT MADE WHILE THE BOX IS UP. The box holds no grab; the sheet
  ## was clean when Quit was pressed. `Stop it and close` presses Quit again, and that Quit
  ## asks about the sheet. `Ask Save` is stood in for and answered Cancel.
  rename ::ask_save ::t_real_ask_save
  proc ::ask_save {args} { set c {} ; regexp {"([^"]*)"} [lindex $args 0] -> c ; lappend ::t_asked $c ; return {} }
  set ::t_asked {}
  set d7live [t_start]
  set d7pid [t_simpid]
  set ::t_exits 0
  catch {xschem set readonly 0}   ;# the fixture's sheet is read-only: made editable, as Edit > Make Editable does
  set d7mod0 [xschem get modified]
  catch {quit_xschem} ; update
  set d7box [t_box]
  xschem wire 2000 2000 2100 2000 ; update
  catch {$B.btns.close invoke}
  set d7asked [t_until {expr {[llength $::t_asked] >= 1}} 30000]
  update
  check "D7 a clean sheet, File > Quit Xschem during a run, and while the box is up the sheet is edited; `Stop it and close`: the run is stopped, the quit goes on and asks about the sheet that was edited meanwhile; Cancel: xschem is not ended and the edit is there" \
    [list $d7live $d7mod0 $d7box $d7asked [llength $::t_asked] [t_running $d7pid] $::t_exits [xschem get modified]] \
    [list 1 0 $BOXOK 1 1 0 0 1]
  rename ::ask_save {} ; rename ::t_real_ask_save ::ask_save
  catch {xschem undo} ; catch {xschem set_modify 0}
  rename ::exit {} ; rename ::t_real_exit ::exit
  catch {ase::ui::close $gkey}
}

} err]} {
  catch { if {[info commands ::t_real_exit] ne {}} { rename ::exit {} ; rename ::t_real_exit ::exit } }
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
catch {file delete $HOLD}
t_finish
