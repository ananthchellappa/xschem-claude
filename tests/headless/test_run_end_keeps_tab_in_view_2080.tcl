## test_run_end_keeps_tab_in_view_2080.tcl -- issue 2080: the refresh at the end of a run
## leaves the schematic window on the tab that was in view.
##
## Run:  tests/headless/run_suites.sh test_run_end_keeps_tab_in_view_2080
##
## WHAT THE USER MET. While a run goes on you work in another tab of the schematic
## window. When the run ends well, the refresh of the design's annotation goes to the
## design's tab and back to where the editor was; the editor is on the Waveforms window
## then (the run plots into it), so the schematic window was left showing the design,
## whatever tab was in view, and a wire begun in the other tab was left behind in a tab
## no longer shown.
##
## THE USER'S CHOICE (8 December 2026): "The refresh leaves the schematic window on the
## tab that was in view. The design's annotation is refreshed all the same."
##
## Rows V call the door the end of a run schedules (ase::ui::annot_refresh_idle) with
## the design in one tab, another tab in view and the editor on a window of its own
## (as it is on the Waveforms window after a plot), and then do what the user does
## next in the tab in view: the click that puts the wire down. The whole end of a run
## (ase::ui::run_finished, a real session window) is row T1c of
## tests/headless/test_netlist_lacks_said_at_run_end_2011.tcl. Which sheet is the
## session's design is told by a stand-in for ase::ui::design_path; every other proc
## is the product's. Tabs need a display; without one every row is a `skip:`.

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
set scratch [test_scratch runendtab2080]
set ::autosave_backup 0
set no_recent_files 1
set GUI [expr {[info exists ::has_x] && [info commands winfo] ne {}}]

proc t_wr {path text} {
  set f [::open $path w] ; puts -nonewline $f $text ; ::close $f
  return $path
}
proc cur {} { xschem get current_win_path }
proc front {} { xschem get drw_front_win }
proc lbl {} { if {[winfo exists .statusbar.1]} { return [.statusbar.1 cget -text] } ; return NO-LABEL }
## the place on the canvas of a point of the sheet
proc t_xy {x y} {
  set z [xschem get zoom]
  return [list [expr {int(round(($x + [xschem get xorigin]) / $z))}] [expr {int(round(($y + [xschem get yorigin]) / $z))}]]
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
if {[catch {

set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set DESIGN [t_wr [file join $scratch design.sch] "$head\nN 0 0 100 0 {lab=A}\n"]
set OTHER [t_wr [file join $scratch other.sch] "$head\nN 0 0 100 0 {lab=B}\nN 0 200 100 200 {lab=C}\n"]
set THIRD [t_wr [file join $scratch third.sch] "$head\nN 0 0 100 0 {lab=D}\n"]

if {!$GUI || ![llength [info commands ase::ui::annot_refresh_idle]]} {
  foreach b {V1 V2 V3 V4 V5 V6} {
    puts "skip: $b the tab in view after the refresh at a run's end (no display: there are no tabs and no session window's procs)"
  }
} else {
  set tabs0 $::tabbed_interface
  set ::tabbed_interface 1
  setup_tabbed_interface ; update
  ## which sheet the session's design is: told here; the window that holds it is found by
  ## the product (ase::ui::annot_design_win)
  set ::t_design [file normalize $DESIGN]
  rename ::ase::ui::design_path ::ase::ui::t_design_path_real
  proc ::ase::ui::design_path {key} { return $::t_design }
  ## where the refresh ran (the product's own proc is called on)
  rename ::ase::ui::annot_refresh_here ::ase::ui::t_refresh_here_real
  proc ::ase::ui::annot_refresh_here {key {force 0}} {
    lappend ::t_ran [xschem get current_win_path]
    return [::ase::ui::t_refresh_here_real $key $force]
  }
  xschem load $DESIGN ; update
  set W1 [cur]
  xschem load_new_window $OTHER ; update
  set W2 [cur]
  xschem new_schematic create_window {} $THIRD ; update
  set W3 [cur]
  set shape [list [expr {$W2 ne $W1 && [string match {.x*.drw} $W2]}] \
                  [expr {$W3 ne $W1 && $W3 ne $W2 && [xschem get top_path] ne {}}] \
                  [expr {[ase::ui::annot_design_win K] eq $W1}]]

  ## V1: THE CARD. The other tab in view with a wire in hand, the editor on the window
  ## of its own, the refresh of a run's end.
  xschem new_schematic switch $W2 ; update
  xschem statusmsg -hold {the other tab's own line}
  lassign [t_xy 0 100] mx my
  catch {xschem callback .drw 2 $mx $my 119 0 0 0}   ;# the key w: a wire begins at the pointer
  set inhand [expr {([xschem get ui_state] & 1) != 0}]
  set wires0 [xschem get wires]
  t_editor_on $W3
  set before [list [cur] [front]]
  set ::t_ran {}
  ase::ui::annot_refresh_idle K ; update
  check "V1 the design in the first tab, the second tab in view with a wire in hand, the editor\
 on a window of its own (as on the Waveforms window after a plot): after the refresh of a\
 run's end the schematic window still shows the second tab, the editor is on the window it\
 was on, and the refresh ran in the design's tab (two tabs and a window, the design is found\
 in the first tab; a wire in hand; before: {the editor's window; the tab in view}; after: the\
 same two; where the refresh ran)" \
    [list $shape $inhand $before [list [cur] [front]] $::t_ran] \
    [list {1 1 1} 1 [list $W3 $W2] [list $W3 $W2] [list $W1]]
  check "V1b and the status label of the schematic window reads the line of the tab in view,\
 not the design tab's" \
    [lbl] {the other tab's own line}

  ## V2: what the user does next: the pointer comes back into the sheet and a click
  ## puts the wire down
  xschem new_schematic switch $W2 ; update
  set still [expr {([xschem get ui_state] & 1) != 0}]
  lassign [t_xy 200 100] mx2 my2
  catch {xschem callback .drw 6 $mx2 $my2 0 0 0 0}
  catch {xschem callback .drw 4 $mx2 $my2 0 1 0 0}
  catch {xschem callback .drw 5 $mx2 $my2 0 1 0 256}
  set placed [expr {[xschem get wires] - $wires0}]
  catch {xschem abort_operation}
  check "V2 back in the second tab the wire is still in hand, and the next click puts it down\
 (still in hand; how many wires the click added)" \
    [list $still $placed] {1 1}
  catch {xschem undo}
  xschem set_modify 0

  ## V3: the editor on the tab in view itself (the pointer in the schematic window)
  t_editor_on $W2
  set ::t_ran {}
  ase::ui::annot_refresh_idle K ; update
  check "V3 the editor on the second tab itself at the run's end: that tab is in view and the\
 editor is on it afterwards, and the refresh ran in the design's tab" \
    [list [cur] [front] $::t_ran] [list $W2 $W2 [list $W1]]

  ## V4: the design's tab is the one in view (green before the change too)
  xschem new_schematic switch $W1 ; update
  t_editor_on $W3
  set ::t_ran {}
  ase::ui::annot_refresh_idle K ; update
  check "V4 the design's tab in view, the editor on the window of its own: the design's tab\
 stays in view and the editor stays on that window" \
    [list [cur] [front] $::t_ran] [list $W3 $W1 [list $W1]]

  ## V5: the design in a window of its own: no tab is turned (green before too)
  set ::t_design [file normalize $THIRD]
  t_editor_on $W2
  set ::t_ran {}
  ase::ui::annot_refresh_idle K ; update
  check "V5 the design in a window of its own, the second tab in view and the editor on it: the\
 tab in view and the editor's window are as they were, and the refresh ran in the design's window" \
    [list [cur] [front] $::t_ran] [list $W2 $W2 [list $W3]]

  ## V6: no window holds the design: nothing is switched (green before too)
  set ::t_design [file join $scratch nowhere.sch]
  set ::t_ran {}
  ase::ui::annot_refresh_idle K ; update
  check "V6 no window holds the design: nothing runs and nothing is switched" \
    [list [cur] [front] $::t_ran] [list $W2 $W2 {}]

  rename ::ase::ui::annot_refresh_here {} ; rename ::ase::ui::t_refresh_here_real ::ase::ui::annot_refresh_here
  rename ::ase::ui::design_path {} ; rename ::ase::ui::t_design_path_real ::ase::ui::design_path
  catch {xschem new_schematic switch $W3} ; catch {xschem set_modify 0}
  catch {xschem new_schematic destroy $W3 {}} ; update
  catch {xschem new_schematic switch $W2} ; catch {xschem set_modify 0}
  catch {xschem new_schematic destroy $W2 {}} ; update
  set ::tabbed_interface $tabs0
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
