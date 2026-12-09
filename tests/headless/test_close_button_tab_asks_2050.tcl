# test_close_button_tab_asks_2050.tcl -- issue 2050: with several tabs open the main window's
# close button asks as Ctrl-w does.
#
# The user's answer of 8 December 2026: "On a tab, the close button asks as Ctrl-w does: `Ask
# Save` with `Yes`, `Cancel`, `No`; `Yes` saves and then closes the tab."
#
# The close button is the window manager's delete request of the main window: its script is
# read with `wm protocol` and run, so every row needs a display (the suite is registered on
# the display arm alone).
#
#   T   TWO TABS, THE TAB IN FRONT EDITED. The close button asks with `Ask Save` (a stand-in
#       that records its words and gives the next answer), with the close's own question, and
#       not with the engine's box that cannot save. Cancel: both tabs, the edit and its
#       autosave file as they were. Yes: the file holds the edit, the tab is closed, xschem
#       stays. No: the file as it was, the autosave file gone, the tab closed. A Yes whose
#       save does not happen: the tab stays. An unedited tab closes with no question. The
#       road is the one function of Ctrl-w, close_schematic_window, and Quit's is not taken.
#       While a window is inside a walk of its hierarchy the button does what it did. A tab
#       with nothing unsaved closes directly, with no walk up, as before.
#   H   INSIDE AN EDITED BLOCK WITH THE BENCH EDITED ABOVE, a second tab behind: the button
#       asks what Ctrl-w asks in the same state, question for question.
#   S   THE DOORS THAT STAY: a tab's own `Close tab` and File > `Close schematic` ask with
#       the engine's box, as before.
#
# `exit` is a stand-in that counts. Rows read the sheet and the FILES beside the cells.
source [file join [file dirname [info script]] scratch.tcl]
catch {test_sim_registry_isolate}
set scratch [test_scratch close_button_tab_asks_2050]
source [file join [file dirname [info script]] quit_road_lib.tcl]

set ::QUITS 0 ; set ::CTRLW 0
proc t_quit_counted {args} { incr ::QUITS }
proc t_ctrlw_counted {args} { incr ::CTRLW }
proc two_tabs {} {
  fresh ; del V1 ; update
  xschem new_schematic create {} $::OTHER ; update
  set ::t_tab2 [xschem get current_win_path]
  xschem new_schematic switch .drw ; update
  set ::QUITS 0 ; set ::CTRLW 0
}

if {[catch {

if {!$GUI} {
  puts "skip: T1 T2 T3 T4 T5 T6 T7 T8 T9 H1 S1 S2 the close button is a request of the window manager (no display)"
} else {

trace add execution quit_xschem enter t_quit_counted
trace add execution close_schematic_window enter t_ctrlw_counted
set tab0 $::tabbed_interface
if {!$tab0} { set ::tabbed_interface 1 ; setup_tabbed_interface ; update }

group T {
  two_tabs
  set b0 [baks]
  set r [press {cancel} $CLOSE]
  check "T1 two tabs, the bench edited in the tab in front, the close button, Cancel: the question is `Ask Save` for the bench, with the close's own words (it can save), not the box with OK and Cancel; it came by Ctrl-w's road, the one function close_schematic_window, once, and Quit's road was not taken; both tabs are there, the bench keeps its edit and its mark, its autosave file is as it was, xschem is not ended" \
    [list [kinds] [wholes] $::CTRLW $::QUITS [tabs] [has V1] [xschem get modified] [expr {[baks] eq $b0}] [llength $b0] [lindex $r 1]] \
    [list {save:tb.sch} [list {Schematic "tb.sch" has unsaved changes.  Save changes before closing?}] 1 0 {other.sch tb.sch} 0 1 1 2 0]

  set r [press {yes} $CLOSE]
  check "T2 Yes there, the first button of the box: the edit is SAVED (the file holds no V1), then the tab is closed: the other sheet is in the window, no autosave file is left, xschem is not ended" \
    [list [kinds] [saved_has $::TB V1] [saved_has $::TB R1] [tabs] [file tail [xschem get schname]] [baks] [lindex $r 1]] \
    [list {save:tb.sch} 0 1 {other.sch} other.sch {} 0]

  two_tabs
  set r [press {no} $CLOSE]
  check "T3 No there: the file is as it was (it holds V1), the autosave file is gone, the tab is closed, xschem is not ended" \
    [list [kinds] [saved_has $::TB V1] [tabs] [baks] [lindex $r 1]] [list {save:tb.sch} 1 {other.sch} {} 0]

  two_tabs
  file attributes $::TB -permissions 0444
  set ::ALERTS {}
  set b0 [baks]
  set r [press {yes} $CLOSE]
  file attributes $::TB -permissions 0644
  check "T4 Yes for a sheet whose file cannot be written: the save's own sentence is said and the TAB STAYS: both tabs are there, the bench keeps its edit and its mark, the file is as it was (V1), the autosave file is as it was" \
    [list [kinds] [expr {[llength $::ALERTS] > 0}] [tabs] [has V1] [xschem get modified] [saved_has $::TB V1] [expr {[baks] eq $b0}] [lindex $r 1]] \
    [list {save:tb.sch} 1 {other.sch tb.sch} 0 1 1 1 0]

  fresh ; update
  xschem new_schematic create {} $::OTHER ; update
  xschem new_schematic switch .drw ; update
  set r [press {} $CLOSE]
  check "T5 an unedited tab in front: the close button closes it with no question, as before" \
    [list [kinds] [tabs] [lindex $r 1]] [list {} {other.sch} 0]

  fresh ; update
  xschem new_schematic create {} $::OTHER ; update
  del R7 ; update
  set r [press {yes} $CLOSE]
  check "T6 the SECOND tab in front, edited, the close button, Yes: asked about that tab's sheet; its file holds the edit (no R7), the tab is closed and the bench is in the window" \
    [list [kinds] [saved_has $::OTHER R7] [saved_has $::OTHER R9] [tabs] [file tail [xschem get schname]] [lindex $r 1]] \
    [list {save:other.sch} 0 1 {tb.sch} tb.sch 0]

  fresh ; del V1 ; update
  xschem new_schematic create {} $::OTHER ; update
  xschem new_schematic create {} $::THIRD ; update
  del R8 ; update
  xschem new_schematic switch .drw ; update
  set r [press {no} $CLOSE]
  check "T7 three tabs, two of them edited: the button asks about the tab in front only and closes that one; the other edited tab keeps its edit, unasked" \
    [list [kinds] [tabs] [lindex $r 1]] [list {save:tb.sch} {other.sch third.sch} 0]
  one_window

  two_tabs
  rename ::xschem ::t_xschem
  proc ::xschem {args} { if {$args eq {get walk_hold}} { return 1 } ; return [uplevel 1 [list ::t_xschem {*}$args]] }
  set r [press {cancel} $CLOSE]
  rename ::xschem {} ; rename ::t_xschem ::xschem
  check "T8 while a window is inside a walk of its hierarchy (`xschem get walk_hold` above 0: a stand-in says so here) the button does what it did: the engine's own close asks (its box, or its refusal for the window in the walk), not Ctrl-w's road; Cancel keeps all" \
    [list [kinds] $::CTRLW [tabs] [has V1] [lindex $r 1]] [list {box:tb.sch} 0 {other.sch tb.sch} 0 0]
  one_window

  fresh ; down x1 ; update
  xschem new_schematic create {} $::OTHER ; update
  xschem new_schematic switch .drw ; update
  file delete $::TB
  set ::ALERTS {} ; set ::CTRLW 0
  set r [press {} $CLOSE]
  check "T9 an unedited tab one level down whose sheet above has gone from the disk: nothing is unsaved in the tab, so the button closes it directly, as before: no question, nothing said, no walk up through a sheet that cannot be read" \
    [list [kinds] $::ALERTS $::CTRLW [tabs] [lindex $r 1]] [list {} {} 0 {other.sch} 0]
  one_window
}

group H {
  proc in_block {} {
    fresh ; del V1 ; down x1 ; del R1 ; update
    xschem new_schematic create {} $::OTHER ; update
    xschem new_schematic switch .drw ; update
  }
  in_block
  set rw [press {cancel cancel cancel} {close_schematic_window}]
  set asked_w [wholes]
  in_block
  set b0 [baks]
  set rb [press {cancel cancel cancel} $CLOSE]
  check "H1 inside the edited block with the bench edited above, a second tab behind: the close button asks what Ctrl-w asks in the same state, question for question (at least one question); Cancel: the window is in the block with its edit, the autosave files are as they were" \
    [list [expr {[wholes] eq $asked_w}] [expr {[llength $asked_w] > 0}] [at] [has R1] [expr {[baks] eq $b0}] [lindex $rb 1]] \
    [list 1 1 {1 blk.sch} 0 1 0]
  one_window
}

group S {
  two_tabs
  set r [press {cancel} [list tab_ctx_cmd .tabs.x0 close]]
  set k1 [kinds]
  check "S1 a tab's own `Close tab` on the edited tab: the box with OK and Cancel, as before; Cancel keeps the tab and its edit" \
    [list $k1 [tabs] [has V1] $::CTRLW] [list {box:tb.sch} {other.sch tb.sch} 0 0]
  set r [press {cancel} {xschem exit}]
  check "S2 File > `Close schematic` on the edited tab: the box with OK and Cancel, as before; Cancel keeps the tab and its edit" \
    [list [kinds] [tabs] [has V1] $::CTRLW] [list {box:tb.sch} {other.sch tb.sch} 0 0]
  one_window
}

if {!$tab0} { set ::tabbed_interface 0 ; setup_tabbed_interface ; update }
trace remove execution quit_xschem enter t_quit_counted
trace remove execution close_schematic_window enter t_ctrlw_counted
fresh
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
