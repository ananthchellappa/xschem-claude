## test_run_end_back_to_pointer_window_2081.tcl -- issue 2081: after the plot of a finished
## run the editor goes back to the window the pointer is in.
##
## Run:  tests/headless/run_suites.sh test_run_end_back_to_pointer_window_2081
##
## WHAT THE USER MET (rehearsal of the ninth round's look cards, finding F1). `Netlist
## and Run` with the pointer left resting in the sheet. The run plots into the
## Waveforms window and the editor is on that window when the run ends. A move of the
## pointer in the sheet then changed the schematic window's status line once at most
## and it stood still at every further move, until the pointer left the sheet and
## came back.
##
## THE USER'S CHOICE (8 December 2026): "After the plot the editor goes back to the
## window the pointer is in."
##
## Rows P end a run through the product's own door (ase::ui::run_finished of a real
## session window, the exit code as `execute` leaves it) with a Waveforms window open
## and the editor on it, as the plot leaves it, and the pointer resting where each row
## says; then they do what the user does next: move the pointer in the sheet and read
## the status label. The pointer is put in place with a warp, and each row reads where
## it is before it goes on (a pointer that cannot be placed is a `skip:`). They need
## windows and a pointer, so a display; without one every row is a `skip:`. No
## simulator is started.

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
catch {test_sim_registry_isolate}
set scratch [test_scratch runendptr2081]
set ::autosave_backup 0
set no_recent_files 1
set GUI [expr {[info exists ::has_x] && [info commands winfo] ne {}}]
set ::BG {}
proc ::bgerror {msg} { lappend ::BG $msg ; puts "BGERROR: $msg" }

proc t_wr {path text} {
  set f [::open $path w] ; puts -nonewline $f $text ; ::close $f
  return $path
}
proc cur {} { xschem get current_win_path }
proc lbl {} { if {[winfo exists .statusbar.1]} { return [.statusbar.1 cget -text] } ; return NO-LABEL }
proc t_until {script {ms 10000}} {
  set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < $ms} {
    if {![catch {uplevel #0 $script} r] && $r} { return 1 }
    after 20 ; catch {update}
  }
  return 0
}
## the pointer is put over widget `w` (x y inside it); answers the widget it is over then
proc t_point {w x y} {
  catch {raise [winfo toplevel $w]} ; catch {update}
  catch {event generate $w <Motion> -warp 1 -x $x -y $y}
  t_until [list expr "\[winfo containing {*}\[winfo pointerxy .\]\] eq {$w}"] 3000
  return [winfo containing {*}[winfo pointerxy .]]
}
## the editor is put on window `w` and stays there: a pointer that rests over another canvas
## can still send its Enter late, which takes the editor back; asked again until it holds
proc t_editor_on {w} {
  set ok 0
  for {set i 0} {$i < 60 && $ok < 3} {incr i} {
    if {[xschem get current_win_path] ne $w} { catch {xschem new_schematic switch $w} ; set ok 0 }
    catch {update} ; after 25 ; catch {update}
    if {[xschem get current_win_path] eq $w} { incr ok } else { set ok 0 }
  }
  return [expr {$ok >= 3}]
}
## the end of a run, as `execute` hands it to the session window: exit code `ec`
proc t_run_end {ec} {
  set ::execute(exitcode,last) $ec
  ase::ui::run_finished $::gkey
  catch {update} ; catch {update idletasks} ; catch {update}
}
## two moves of the pointer in the sheet, as the canvas's binding hands them over:
## {the label reads the pointer's place after the first; after the second; the two differ}
proc t_moves {} {
  catch {xschem callback .drw 6 220 240 0 0 0 0}
  set a [lbl]
  catch {xschem callback .drw 6 320 300 0 0 0 0}
  set b [lbl]
  return [list [string match {mouse = *} $a] [string match {mouse = *} $b] [expr {$a ne $b}]]
}

if {[catch {

if {!$GUI || ![llength [info commands ase::ui::run_finished]] || ![llength [info commands wviewer::open]]} {
  foreach b {P1 P2 P3 P4 P5 P6 P7} {
    puts "skip: $b the editor's window after the plot of a finished run (no display: there is no pointer, no Waveforms window and no session window)"
  }
} else {
  set fp [open [file join $scratch library.defs] w]
  puts $fp "DEFINE alib [file join $scratch alib]"
  puts $fp "DEFINE devices [file join $repo xschem_libs_newsym devices]"
  close $fp
  set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
  set ::library_registry_defs_only 1
  set ::XSCHEM_LIBRARY_PATH {}
  catch {library_registry_reload}
  set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"
  file mkdir [file join $scratch alib bench schematic]
  set bench [t_wr [file join $scratch alib bench schematic bench.sch] "$head\nN 0 0 100 0 {lab=A}\n"]
  set OTHER [t_wr [file join $scratch other.sch] "$head\nN 0 0 100 0 {lab=B}\n"]
  if {![winfo exists .ciw.l.t]} { catch {ciw_create} }
  xschem load $bench ; update
  set W1 [cur]
  library_new_view alib bench ngspice_state1 ngspice_state1
  set gkey [ase::session_key alib bench ngspice_state1]
  ase::session_open $gkey [file normalize [xschem cellview_path alib/bench ngspice_state1]]
  set st [ase::session_state $gkey]
  dict set st rundir [file join $scratch arun]
  dict set st analyses {{type op enabled 1}}
  dict set st save_op_params 0
  ase::session_update $gkey $st
  file mkdir [file join $scratch arun]
  ase::open_state alib bench ngspice_state1
  update
  set gtop [ase::ui::window_for $gkey]
  ase::ui::design_window $gkey
  update
  ## the Waveforms window of the session, as the plot of a run opens it
  set opened [expr {![catch {wviewer::open $gkey} r] && $r}]
  set vtop [wviewer::window_for $gkey]
  set V {}
  if {$opened && $vtop ne {}} {
    t_until [list expr "\[winfo exists $vtop.drw\] && \[winfo ismapped $vtop.drw\]"] 8000
    set V $vtop.drw
  }
  xschem new_schematic switch $W1 ; update
  set at [t_point .drw 200 200]
  if {$V eq {} || $at ne {.drw} || [ase::ui::annot_design_win $gkey] ne $W1} {
    foreach b {P1 P2 P3 P4 P5 P6 P7} {
      puts "skip: $b the editor's window after the plot of a finished run (the Waveforms window did not open, or the pointer could not be put in the sheet: viewer={$V} pointer over={$at})"
    }
  } else {
    ## P1: THE CARD. The pointer rests in the sheet, the editor is on the Waveforms
    ## window, a run that ended well ends.
    xschem statusmsg { }
    t_editor_on $V
    set before [list [cur] [xschem get wave_viewer] [winfo containing {*}[winfo pointerxy .]]]
    t_run_end 0
    check "P1 the pointer rests in the sheet and the editor is on the Waveforms window (as the\
 plot leaves it) when a run that ended well ends: the editor is back on the window the pointer\
 is in (before: {the editor's window; it is a Waveforms window; the pointer is over}; the\
 editor's window after the end; background errors)" \
      [list $before [cur] [llength $::BG]] [list [list $V 1 .drw] $W1 0]
    check "P1b what the user does next: two moves of the pointer in the sheet, and the\
 schematic window's status line reads the pointer's place after each (it reads the pointer's\
 place after the first move; after the second; the two lines differ)" \
      [t_moves] {1 1 1}

    ## P2: a wire in hand in the sheet all the while
    xschem new_schematic switch $W1 ; update
    catch {xschem callback .drw 2 200 200 119 0 0 0}
    set inhand [expr {([xschem get ui_state] & 1) != 0}]
    set wires0 [xschem get wires]
    t_editor_on $V
    t_run_end 0
    set after [list [cur] [expr {([xschem get ui_state] & 1) != 0}]]
    catch {xschem callback .drw 6 420 380 0 0 0 0}
    catch {xschem callback .drw 4 420 380 0 1 0 0}
    catch {xschem callback .drw 5 420 380 0 1 0 256}
    set placed [expr {[xschem get wires] - $wires0}]
    catch {xschem abort_operation}
    check "P2 a wire begun in the sheet before the plot took the editor away: after the run's end\
 the editor is back on the sheet with the wire still in hand, and the next click puts it down\
 (a wire in hand; after the end: {the editor's window; still in hand}; wires the click added)" \
      [list $inhand $after $placed] [list 1 [list $W1 1] 1]
    catch {xschem undo}
    xschem set_modify 0

    ## P3: the pointer in no sheet (over the session window): as before
    t_editor_on $V
    set at3 [t_point $gtop 30 30]
    t_run_end 0
    check "P3 the pointer over the session window, in no sheet: the editor stays on the\
 Waveforms window, as before (the pointer is not over a sheet; the editor's window after the end)" \
      [list [expr {$at3 ne {.drw} && $at3 ne $V}] [cur]] [list 1 $V]

    ## P4: the pointer in the Waveforms window itself: as before
    set at4 [t_point $V 60 60]
    catch {update}
    t_editor_on $V
    t_run_end 0
    check "P4 the pointer in the Waveforms window: the editor stays on it (the pointer is over\
 its canvas; the editor's window after the end)" \
      [list $at4 [cur]] [list $V $V]

    ## P5: a run that failed plots nothing and brings the editor nowhere
    set at5 [t_point .drw 200 200]
    catch {update}
    t_editor_on $V
    t_run_end 3
    set stay [cur]
    check "P5 a run that failed (no plot) with the pointer in the sheet and the editor on the\
 Waveforms window: the editor's window is not changed by the run's end" \
      [list $at5 $stay] [list .drw $V]

    ## P6: the editor on a schematic window of its own, not a Waveforms window: as before
    xschem new_schematic switch $W1 ; update
    xschem new_schematic create_window {} $OTHER ; update
    set W3 [cur]
    set at6 [t_point .drw 200 200]
    catch {update}
    t_editor_on $W3
    t_run_end 0
    check "P6 the editor on another schematic window of its own (not a Waveforms window) when a\
 run ends, the pointer in the first window's sheet: the editor stays on the window it was on,\
 as before (a window of its own; the pointer over the first sheet; the editor's window after)" \
      [list [expr {$W3 ne $W1 && $W3 ne $V}] $at6 [cur]] [list 1 .drw $W3]
    ## P7: the pointer rests in the sheet of that second schematic window, the editor is on
    ## the Waveforms window: the window the pointer is in is the second one
    set at7 [t_point $W3 120 120]
    catch {update}
    t_editor_on $V
    t_run_end 0
    check "P7 the pointer rests in the sheet of a second schematic window and the editor is on the\
 Waveforms window when a run that ended well ends: the editor goes to that second window, the\
 one the pointer is in (the pointer is over its canvas; the editor's window after the end)" \
      [list $at7 [cur]] [list $W3 $W3]
    catch {xschem new_schematic switch $W3} ; catch {xschem set_modify 0}
    catch {xschem new_schematic destroy $W3 {}} ; update
  }
  catch {xschem new_schematic switch $W1} ; update
  ## the pointer is left in the screen's corner, over no sheet: the suite that runs next on
  ## this display starts with a pointer that rests in none of its windows
  catch {event generate . <Motion> -warp 1 -x [expr {2 - [winfo rootx .]}] -y [expr {2 - [winfo rooty .]}]} ; catch {update}
  catch {wviewer::close $gkey} ; catch {update}
  catch {ase::ui::set_status $gkey idle}
  catch {xschem set_modify 0}
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
