## test_toolbar_own_window_2375.tcl -- issue 2375: a press on a window's toolbar, or on
## `Netlist` or `Simulate` in its menu bar, acts on THAT window's sheet.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_toolbar_own_window_2375
##
## WHAT WAS MET. The current window follows the pointer onto a drawing area only. A toolbar
## button and the menu bar's two command entries ran their command as it was, so with two
## windows a press on a button that the pointer reached without crossing that window's
## drawing area acted on the OTHER window's sheet: Save wrote the other sheet's file and left
## this one unsaved, Delete took the other sheet's selection, Create netlist wrote the other
## sheet's netlist, and with a Waveforms window current the main window's Create netlist
## wrote the netlist of a sheet with no name. Nothing was said.
##
## N  every arm: one window alone runs a button's command as before; the two places that ask
##    the rule ask it.
## C  with a display, one window alone: the buttons and the menu bar's Netlist as before, with
##    no sentence.
## P  a REAL pointer on the display, two windows: one above the other and the pointer
##    straight down onto the lower window's menu bar and toolbar (Netlist, Delete, Save, a
##    button added by toolbar_add); the other way round; both at one place and the other one
##    raised with the pointer at rest. Each row reads the files, the sheets, the unsaved marks.
## R  the refusal: the other window busy, or a copy in hand there: nothing is run, no file is
##    written, the sentence is in the Command window and in the pressed window's status line;
##    once the other window is free the same press works. With a form of the other window up.
##    The short line on the pressed window's status line: it stays while the other window is
##    busy, and comes down when a press of this window's bars goes through and when the other
##    window is free again with no press at all; a press on the BUSY window's own bars leaves
##    it; with a copy in hand in the other window it stands while the copy rides the pointer
##    and comes down when the copy is put down or given up. `Run simulation` pressed from the other
##    window's drawing area stops THIS window's run (a stand-in command; no simulator). Every
##    button the toolbar holds is refused while the other window is busy.
## S  the status bar's GRID entry of a window that is not the current one: a pointer that
##    only crossed it changes no window's grid; a value typed there lands in its window.
## K  what stays: a press in the window that is current, with a copy and with a move in hand
##    there; a cascade of the menu bar.
## T  tabs: the main window's toolbar acts on its tab in front.
## L  with the session log on: the press writes its command's own line, after the window's
##    line that the log's writer gives it; a refused press writes none.
## W  a Waveforms window current (a window marked as one; then a real one, a session opened
##    from a saved state with nothing simulated): the main window's toolbar acts on the main
##    window's sheet.
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
  flush stdout
}
proc t_finish {} {
  global fail npass
  catch { foreach e [xschem windows] { catch { xschem new_schematic switch [lindex $e 0] ; xschem set semaphore 0 ; xschem set_modify 0 } } }
  if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
  } else {
    puts "RESULT: $fail FAILED ($npass passed)"
  }
  flush stdout
  exit [expr {$fail == 0 ? 0 : 1}]
}
set no_recent_files 1
set ::autosave_backup 0
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set S [test_scratch toolbar_own_2375]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
proc ::store_geom {args} {}
proc have {p} { return [expr {[llength [info procs $p]] > 0}] }

# THE FIXTURE: three sheets of one resistor each, in the suite's own folder; one netlist folder
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $S fx] ; file mkdir $FX
set SIM [file join $S sim] ; file mkdir $SIM
foreach n {A B C} {
  wfile [file join $FX sheet$n.sch] "$head\nN 100 -100 200 -100 {lab=NET$n}\nC {devices/res.sym} 100 -70 0 0 {name=R$n value=1k}\nC {devices/lab_pin.sym} 100 -40 0 0 {name=p1 lab=GND$n}\nC {devices/lab_pin.sym} 200 -100 0 1 {name=p2 lab=NET$n}"
  set F$n [file join $FX sheet$n.sch]
}
set ::netlist_dir $SIM ; set ::local_netlist_dir 0
proc made {} { return [lsort [glob -nocomplain -tails -directory $::SIM *.spice]] }
proc clear_made {} {
  foreach n {sheetA sheetB sheetC untitled} {
    set f [file join $::SIM $n.spice]
    if {[string length $::S] > 8 && [string first $::S/ $f] == 0 && [file exists $f]} { file delete $f }
  }
  # the Info window a netlist may show is the product's for the whole session (a hand cannot
  # destroy it): it is hidden here, never destroyed
  catch {if {[winfo exists .infotext]} { wm withdraw .infotext }}
}
proc cur {} { return [xschem get current_win_path] }
proc names_in {w} {
  set c [cur] ; if {$c ne $w} { xschem new_schematic switch $w }
  set o {} ; set n [xschem get instances]
  for {set i 0} {$i < $n} {incr i} { lappend o [xschem getprop instance $i name] }
  if {$c ne $w} { xschem new_schematic switch $c }
  return $o
}
proc modified_in {w} {
  set c [cur] ; if {$c ne $w} { xschem new_schematic switch $w }
  set m [xschem get modified]
  if {$c ne $w} { xschem new_schematic switch $c }
  return $m
}
proc md5 {f} { return [lindex [exec md5sum $f] 0] }
proc said {words} {
  if {![llength [info commands winfo]] || ![winfo exists .ciw.l.t]} { return 0 }
  return [expr {[string first $words [.ciw.l.t get 1.0 end]] >= 0}]
}
proc said_count {words} {
  if {![llength [info commands winfo]] || ![winfo exists .ciw.l.t]} { return 0 }
  set t [.ciw.l.t get 1.0 end] ; set n 0 ; set i 0
  while {[set i [string first $words $t $i]] >= 0} { incr n ; incr i }
  return $n
}

xschem load $FA
catch {update}
set WA [cur]

# ── N: every arm ──
set ::n1 {}
set r1 [expr {[have bar_press_own] ? [catch {bar_press_own {} {Probe} {lappend ::n1 [xschem get current_win_path]}} e] : {no proc}}]
check "N1-2375 ONE WINDOW ALONE: the command of a toolbar button is run as it was given, in the one window, and nothing is refused" \
  [list $r1 $::n1 [expr {[have bar_press_window] ? [bar_press_window {} Probe] : {no proc}}]] [list 0 [list $WA] 1]
check "N2-2375 THE TWO PLACES THAT ASK THE RULE ASK IT: the command toolbar_add gives its button is run by the one that makes the button's window current first, and the wrapper of every menu pick asks for a command entry of a window's menu bar before it invokes it" \
  [list [expr {[string first {-command [list bar_press_own $topwin} [info body toolbar_add]] >= 0}] \
        [expr {[string first {![::bar_entry_window $w $real} [info body ::menu_invoke_logged]] >= 0}]] {1 1}

if {!$GUI} {
  puts "skip: C1-2375 to W2-2375 the toolbar, the menu bar and a real pointer (no display: no bar is built and no second window is made)"
  t_finish
}

if {![winfo exists .ciw]} { catch {ciw_create} ; update }
catch {image create photo imgProbe2375 -width 24 -height 24}
set ::probe {}
proc add_probe {topwin} {
  toolbar_add Probe2375 {lappend ::probe [xschem get current_win_path]} "Probe 2375" $topwin
  pack $topwin.toolbar.bProbe2375 -side left -before $topwin.toolbar.bFileOpen
}
add_probe {}
update

# a real pointer: the X server itself sends the Enter and Leave events of its road
proc warp_to {X Y} {
  event generate . <Motion> -warp 1 -x [expr {$X - [winfo rootx .]}] -y [expr {$Y - [winfo rooty .]}]
  update
}
# a straight road in steps, as a hand moves it (the road's geometry, not the step, is what
# keeps the pointer out of a drawing area)
proc walk_to {X Y} {
  lassign [winfo pointerxy .] x0 y0
  set n [expr {int(max(abs($X-$x0), abs($Y-$y0)) / 40) + 1}]
  for {set i 1} {$i <= $n} {incr i} { warp_to [expr {$x0 + ($X-$x0)*$i/$n}] [expr {$y0 + ($Y-$y0)*$i/$n}] }
  update ; after 40 ; update
}
proc under {} { return [winfo containing {*}[winfo pointerxy .]] }
proc centre {w} { return [list [expr {[winfo rootx $w] + [winfo width $w]/2}] [expr {[winfo rooty $w] + [winfo height $w]/2}]] }
# the pointer rests on the widget (its Enter came from the server): a press and a release there
proc click_widget {w} {
  set x [expr {[winfo pointerx .] - [winfo rootx $w]}] ; set y [expr {[winfo pointery .] - [winfo rooty $w]}]
  event generate $w <ButtonPress-1> -x $x -y $y ; update
  event generate $w <ButtonRelease-1> -x $x -y $y ; update ; after 80 ; update
}
# into a window's drawing area: that window is the current one then. A pointer that already
# rests in that drawing area gets no Enter there (a cascade of the other window's menu bar may
# have made that one current meanwhile): it leaves for the corner of the screen first.
proc into {cv} {
  # (the Info window that a netlist showed may lie over a drawing area; on a tree where a
  # press acted on the other window it is shown where the row does not expect it: hidden first)
  catch {if {[winfo exists .infotext] && [winfo ismapped .infotext]} { wm withdraw .infotext ; update }}
  lassign [centre $cv] x y
  if {[under] eq $cv} { warp_to [expr {[winfo screenwidth .] - 3}] [expr {[winfo screenheight .] - 3}] }
  warp_to $x $y ; walk_to [expr {$x + 30}] $y
}
# the copy of a window's menu bar that Tk shows in the window
proc bar_of {top} {
  set o {}
  foreach c [winfo children $top] { if {[winfo class $c] eq {Menu} && [$c cget -type] eq {menubar}} { set o $c } }
  return $o
}
# from where the pointer is (the upper window's drawing area) straight down onto the lower
# window's menu bar, then along its toolbar to button `b`: never over that window's drawing area
proc down_to_button {top b} {
  set topwin [expr {$top eq {.} ? {} : $top}]
  set mb [bar_of $top]
  lassign [winfo pointerxy .] px py
  lassign [centre $topwin.toolbar.b$b] tx ty
  walk_to $px [expr {[winfo rooty $mb] + 4}] ; walk_to $px $ty ; walk_to $tx $ty
  return $topwin.toolbar.b$b
}
# the same road onto entry `label` of the lower window's menu bar, and a click on it; the
# answer says how the entry was reached
proc down_to_entry_click {top label} {
  set mb [bar_of $top] ; set idx -1 ; set n [$mb index end]
  for {set i 0} {$i <= $n} {incr i} { if {[$mb type $i] eq {command} && [string trim [$mb entrycget $i -label]] eq $label} { set idx $i } }
  if {$idx < 0} { return {no entry} }
  set ex [expr {[winfo rootx $mb] + [$mb xposition $idx] + 12}] ; set ey [expr {[winfo rooty $mb] + [winfo height $mb]/2}]
  lassign [winfo pointerxy .] px py
  walk_to $px $ey ; walk_to $ex $ey
  set before [list [made] [cur] [said_count {nothing was done}]]
  set x [expr {$ex - [winfo rootx $mb]}] ; set y [expr {$ey - [winfo rooty $mb]}]
  event generate $mb <Motion> -x $x -y $y ; update
  event generate $mb <ButtonPress-1> -x $x -y $y ; update
  event generate $mb <ButtonRelease-1> -x $x -y $y ; update ; after 300 ; update
  if {[list [made] [cur] [said_count {nothing was done}]] ne $before} { return click }
  $mb invoke $idx ; update ; after 200 ; update
  return invoke
}
proc lay {top geom} { wm geometry $top $geom ; update ; after 200 ; update }
# a wait with a bound: the events are served until `script` answers true (1) or `ms` are over (0)
proc wait_until {ms script} {
  set end [expr {[clock milliseconds] + $ms}]
  while {1} {
    update
    if {[uplevel #0 $script]} { return 1 }
    if {[clock milliseconds] >= $end} { return 0 }
    after 50
  }
}
# the status line of a window, and whether it reads a refused press's short line
proc line_of {top} { set r {} ; catch {set r [[expr {$top eq {.} ? {} : $top}].statusbar.1 cget -text]} ; return $r }
proc notdone {top} { return [string match {Not done (*} [line_of $top]] }
# the form of Tools > Search, opened in the current window as a hand opens it; `script` is run
# once the form is up (waited for with a bound), and must close it; a second bound closes a
# form that nobody closed
proc form_then {n script} {
  if {[winfo exists .dialog.but.cancel]} { uplevel #0 $script ; return }
  if {$n <= 0} { return }
  set ::formt [after 100 [list form_then [expr {$n - 1}] $script]]
}
proc with_search_form {script} {
  set ::formt [after 100 [list form_then 150 $script]]
  set k [after 40000 {catch {.dialog.but.cancel invoke} ; catch {destroy .dialog}}]
  catch {property_search}
  after cancel $::formt ; after cancel $k ; update
}

# ── C: one window alone, as before ──
clear_made
.toolbar.bNetlist invoke ; update ; set c1 [made] ; clear_made
catch {.menubar invoke [.menubar index Netlist]} ; update ; set c2 [made] ; clear_made
xschem select_all ; .toolbar.bEditDelete invoke ; update ; set c3 [names_in $WA]
.toolbar.bEditUndo invoke ; update ; set c4 [names_in $WA]
xschem unselect_all ; xschem set_modify 0
set ::probe {} ; .toolbar.bProbe2375 invoke ; update
check "C1-2375 ONE WINDOW ALONE, EVERY PRESS AS BEFORE AND NO SENTENCE: the toolbar's Create netlist and the menu bar's Netlist write the sheet's netlist, Delete takes the selection and Undo gives it back, a button added by toolbar_add runs its command" \
  [list $c1 $c2 $c3 $c4 $::probe [said {nothing was done}]] [list sheetA.spice sheetA.spice {} {RA p1 p2} [list $WA] 0]

# ── the second window ──
xschem new_schematic create_window {} $FB ; update
set WB {} ; foreach e [xschem windows] { if {[lindex $e 0] ne $WA} { set WB [lindex $e 0] } }
set TB [winfo toplevel $WB]
add_probe $TB ; update
xschem new_schematic switch $WA
# B above, A below
lay $TB 1100x330+40+0 ; lay . 1100x420+40+480
raise . ; raise $TB ; update ; after 200 ; update
into .drw ; set p0a [list [under] [cur]]
into $WB ; set p0b [list [under] [cur]]
check "P0-2375 THE POINTER'S OWN ROAD: in a window's drawing area that window is the current one (the main window, then the second window above it)" \
  [list $p0a $p0b] [list [list .drw $WA] [list $WB $WB]]

# the menu bar's Netlist of the lower window
clear_made ; into $WB
set how [down_to_entry_click . Netlist] ; set p1 [list [made] [cur]] ; clear_made
check "P1-2375 FROM THE UPPER WINDOW'S DRAWING AREA STRAIGHT DOWN ONTO `Netlist` IN THE LOWER WINDOW'S MENU BAR, A CLICK: the netlist of the LOWER window's sheet is written and no other, and that window is the current one (reached by: $how)" \
  $p1 [list sheetA.spice $WA]

# the toolbar's Create netlist of the lower window
into $WB ; set b [down_to_button . Netlist] ; set u [under] ; set c0 [cur] ; click_widget $b
set p2 [list $u $c0 [made] [cur]] ; clear_made
check "P2-2375 THE SAME ROAD ONTO THE LOWER WINDOW'S TOOLBAR, `Create netlist`: the pointer rests on the button with the upper window still current; the click writes the LOWER window's netlist and no other" \
  $p2 [list .toolbar.bNetlist $WB sheetA.spice $WA]

# Delete: RA selected in A, RB selected in B
xschem new_schematic switch $WA ; xschem unselect_all ; xschem select instance RA ; update
xschem new_schematic switch $WB ; xschem unselect_all ; xschem select instance RB ; update
into $WB ; set b [down_to_button . EditDelete] ; click_widget $b
check "P3-2375 `Delete` ON THE LOWER WINDOW'S TOOLBAR, A DEVICE SELECTED IN EACH WINDOW: the lower window's device is gone, the upper window's sheet holds all it held and has no unsaved mark" \
  [list [names_in $WA] [names_in $WB] [modified_in $WA] [modified_in $WB]] [list {p1 p2} {RB p1 p2} 1 0]

# Save: an unsaved edit in each window (A's is the Delete above when the row before held)
xschem new_schematic switch $WA ; xschem unselect_all ; xschem set_modify 1
xschem new_schematic switch $WB ; xschem unselect_all
xschem instance devices/res.sym 400 0 0 0 {name=REDITB value=7} ; xschem set_modify 1 ; update
set ma0 [md5 $FA] ; set mb0 [md5 $FB]
into $WB ; set b [down_to_button . FileSave] ; click_widget $b
check "P4-2375 `Save File` ON THE LOWER WINDOW'S TOOLBAR, AN UNSAVED EDIT IN EACH WINDOW: the LOWER window's file is written and its unsaved mark is gone; the upper window's file is as it was and its edit is still unsaved" \
  [list [expr {[md5 $FA] ne $ma0}] [expr {[md5 $FB] eq $mb0}] [modified_in $WA] [modified_in $WB] [regexp -all {REDITB} [rbin $FA]] [regexp -all {REDITB} [rbin $FB]]] {1 1 0 1 0 0}

# a button added by toolbar_add
set ::probe {} ; into $WB ; set b [down_to_button . Probe2375] ; click_widget $b
check "P5-2375 A BUTTON ADDED BY toolbar_add GETS THE SAME: pressed on the lower window's toolbar with the upper window current, its command runs in the lower window" \
  $::probe [list $WA]

# Simulate: a stand-in for the proc that starts the simulator notes the window it is asked in
rename simulate simulate_2375
proc simulate {{callback {}} args} { lappend ::simlog [xschem get current_win_path] }
set ::simlog {}
into $WB ; set how [down_to_entry_click . Simulate]
into $WB ; set b [down_to_button . Simulate] ; click_widget $b
set p8 $::simlog
into $WB ; xschem set semaphore 1 ; set ::simlog {}
set how2 [down_to_entry_click . Simulate]
set p8b [list $::simlog [said "Simulate: nothing was done. A command is under way in the other window ('sheetB.sch')"] [cur]]
xschem set semaphore 0
rename simulate {} ; rename simulate_2375 simulate
check "P8-2375 `Simulate` IN THE LOWER WINDOW'S MENU BAR (reached by: $how) AND `Run simulation` ON ITS TOOLBAR, THE UPPER WINDOW CURRENT: each asks for the simulation of the LOWER window's sheet (a stand-in notes the window; no simulator is run); with the upper window busy the menu bar's Simulate (reached by: $how2) asks for none and says its sentence" \
  [list $p8 $p8b] [list [list $WA $WA] [list {} 1 $WB]]

# the other way round: A above, B below
lay . 1100x330+40+0 ; lay $TB 1100x420+40+480
raise . ; raise $TB ; update ; after 200 ; update
clear_made ; into .drw ; set c0 [cur]
set b [down_to_button $TB Netlist] ; set u [under] ; click_widget $b ; set p6 [list $c0 $u [made] [cur]] ; clear_made
into .drw ; set how [down_to_entry_click $TB Netlist] ; set p6b [list [made] [cur]] ; clear_made
check "P6-2375 THE OTHER WAY ROUND, FROM THE MAIN WINDOW'S DRAWING AREA STRAIGHT DOWN ONTO THE SECOND WINDOW'S BARS: its toolbar's Create netlist and its menu bar's Netlist (reached by: $how) each write the SECOND window's netlist and no other" \
  [list $p6 $p6b] [list [list $WA $TB.toolbar.bNetlist sheetB.spice $WB] [list sheetB.spice $WB]]

# ── S: the status bar's GRID entry of the upper window, the lower window current ──
proc grid_of {w} {
  set c [cur] ; if {$c ne $w} { xschem new_schematic switch $w }
  set g $::cadgrid
  if {$c ne $w} { xschem new_schematic switch $c }
  return $g
}
set ga0 [grid_of $WA] ; set gb0 [grid_of $WB]
xschem new_schematic switch $WA ; xschem set cadgrid 40 ; update
into $WB
lassign [centre .statusbar.5] ex ey
lassign [winfo pointerxy .] px py
walk_to $ex $py ; walk_to $ex $ey ; set u [under] ; set c0 [cur] ; set e0 [.statusbar.5 get]
walk_to $ex $py ; set c1 [cur]
check "S1-2375 THE UPPER WINDOW'S GRID IS 40, THE LOWER WINDOW'S IS ITS OWN; THE POINTER FROM THE LOWER WINDOW'S DRAWING AREA STRAIGHT UP ONTO THE UPPER WINDOW'S GRID ENTRY AND BACK, NOTHING TYPED: the lower window stays current and keeps its own grid, and the upper window keeps 40" \
  [list $u $c0 $e0 $c1 [grid_of $WB] [grid_of $WA]] [list .statusbar.5 $WB 40 $WB $gb0 40]
# a value typed there: a click into the entry (it holds the keyboard), the value, the pointer back
xschem new_schematic switch $WB ; xschem set cadgrid $gb0 ; update
into $WB
walk_to $ex $py ; walk_to $ex $ey
click_widget .statusbar.5 ; focus -force .statusbar.5 ; update ; after 100 ; update
set f0 [focus] ; set c0 [cur]
.statusbar.5 delete 0 end ; .statusbar.5 insert 0 60
walk_to $ex $py ; update
check "S2-2375 60 TYPED INTO THE UPPER WINDOW'S GRID ENTRY (a click into it: the entry holds the keyboard, the lower window is still current), THE POINTER BACK DOWN: the UPPER window's grid is 60 and the lower window keeps its own" \
  [list $f0 $c0 [grid_of $WA] [grid_of $WB]] [list .statusbar.5 $WB 60 $gb0]
xschem new_schematic switch $WA ; xschem set cadgrid $ga0 ; update
xschem new_schematic switch $WB ; xschem set cadgrid $gb0 ; update

# two windows at one place and size; the other one raised, the pointer at rest
lay . 1100x600+40+40 ; lay $TB 1100x600+40+40
raise $TB ; update ; after 300 ; update
clear_made ; into $WB
lassign [centre $TB.toolbar.bNetlist] tx ty ; walk_to $tx $ty ; click_widget $TB.toolbar.bNetlist
set p7a [made] ; clear_made
raise . ; update
wait_until 5000 {expr {[under] eq {.toolbar.bNetlist}}}
set u [under] ; set c0 [cur]
if {$u eq {.toolbar.bNetlist}} { click_widget .toolbar.bNetlist }
set p7b [list $u [made] [cur]] ; clear_made
check "P7-2375 TWO WINDOWS AT ONE PLACE AND SIZE: Create netlist pressed in the window in front writes its netlist; the other window is brought to the front with the pointer at rest (it then rests on that window's Create netlist, current before the click: $c0) and the click writes THAT window's netlist and no other" \
  [list $p7a $p7b] [list sheetB.spice [list .toolbar.bNetlist sheetA.spice $WA]]

# ── R: the refusal ──
lay $TB 1100x330+40+0 ; lay . 1100x420+40+480
raise . ; raise $TB ; update ; after 200 ; update
xschem new_schematic switch $WA ; xschem unselect_all
xschem instance devices/res.sym 500 0 0 0 {name=RR1A value=7} ; xschem set_modify 1 ; update
xschem new_schematic switch $WB ; xschem set_modify 1
set ma0 [md5 $FA] ; set mb0 [md5 $FB]
into $WB ; xschem set semaphore 1
set b [down_to_button . FileSave] ; click_widget $b
set line {} ; catch {set line [.statusbar.1 cget -text]}
set r1 [list [expr {[md5 $FA] eq $ma0}] [expr {[md5 $FB] eq $mb0}] [cur] \
  [said "Save File: nothing was done. A command is under way in the other window ('sheetB.sch'), so the window of this press could not be made the current one. Let that command end there (close its dialog, or wait for it), then press again."] \
  [string match "Not done (Save File): let the command under way in the other window ('sheetB.sch') end, then press again*" $line]]
set how [down_to_entry_click . Netlist]
set r1b [list [made] [said "Netlist: nothing was done. A command is under way in the other window ('sheetB.sch')"]]
xschem set semaphore 0
# (the unsaved marks are read with the other window free: a busy window is not left for the read)
lappend r1 [modified_in $WA] [modified_in $WB]
xschem new_schematic switch $WB
into $WB
set b [down_to_button . FileSave] ; click_widget $b
set r1c [list [regexp -all {RR1A} [rbin $FA]] [expr {[md5 $FB] eq $mb0}] [modified_in $WA] [modified_in $WB] [cur]]
check "R1-2375 THE OTHER WINDOW IS BUSY WITH A COMMAND (marked by the suite, as a command that waits marks it): `Save File` on this window's toolbar saves NOTHING, both files and both unsaved marks are as they were, the other window stays current, and the sentence is whole in the Command window and short in THIS window's status line; `Netlist` in this window's menu bar writes no netlist and says its sentence; with the other window free again the same press saves THIS window's sheet alone" \
  [list $r1 $r1b $r1c] [list [list 1 1 $WB 1 1 1 1] [list {} 1] [list 1 1 0 1 $WA]]

# a copy in hand in the other window
xschem new_schematic switch $WB ; xschem unselect_all ; xschem select instance RB ; update
into $WB ; xschem callback $WB 2 [expr {[winfo width $WB]/2 + 30}] [expr {[winfo height $WB]/2}] 99 0 0 0 ; update
set st0 [expr {([xschem get ui_state] & 64) != 0}]
set ::probe {} ; set b [down_to_button . Probe2375] ; click_widget $b
set r2 [list $st0 $::probe [cur] [expr {([xschem get ui_state] & 64) != 0}] \
  [said "Probe 2375: nothing was done. A copy is being placed in the other window ('sheetB.sch'), so the window of this press could not be made the current one. Put the copy down there, or give it up with Escape, then press again."]]
# the way out the sentence names: Escape in the other window's drawing area
xschem callback $WB 2 [expr {[winfo width $WB]/2 + 30}] [expr {[winfo height $WB]/2}] 65307 0 0 0 ; update
set st1 [expr {([xschem get ui_state] & 64) != 0}]
set b [down_to_button . Probe2375] ; click_widget $b
check "R2-2375 A COPY RIDES THE POINTER IN THE OTHER WINDOW: the press on this window's toolbar runs nothing, the copy is still in hand there, and the sentence names the copy and its way out; with the copy given up the same press runs in THIS window" \
  [list $r2 $st1 $::probe] [list [list 1 {} $WB 1 1] 0 [list $WA]]
xschem new_schematic switch $WB ; xschem unselect_all

# a form of the other window up (Tools > Search, as a hand opens it there)
set ::r3 {no form}
into $WB ; set n0 [said_count {Probe 2375: nothing was done. A command is under way in the other window}]
with_search_form {
  set sem [xschem get semaphore] ; set c0 [cur]
  set ::probe {}
  set b [down_to_button . Probe2375] ; set u [under] ; click_widget $b
  set ::r3 [list [expr {$sem > 0}] $c0 $u $::probe [cur] [said_count {Probe 2375: nothing was done. A command is under way in the other window}]]
  catch {.dialog.but.cancel invoke}
}
set ::probe {} ; set b [down_to_button . Probe2375] ; click_widget $b
check "R3-2375 THE FORM OF Tools > Search UP IN THE OTHER WINDOW (opened there as a hand opens it; it marks that window busy): the pointer reaches this window's toolbar, the press runs nothing and says the sentence once more; after the form's Cancel the same press runs in THIS window" \
  [list [expr {[llength $::r3] == 6 ? [lreplace $::r3 5 5 [expr {[lindex $::r3 5] - $n0}]] : $::r3}] $::probe] [list [list 1 $WB .toolbar.bProbe2375 {} $WB 1] [list $WA]]

# ── the short line on the pressed window's status line ──
# the other window marked busy by the suite; two presses, two sentences; the line stays while
# the mark stays; the mark is taken off by the suite (no event of the editor says so) and the
# same press, the pointer still at rest on the button, goes through
xschem new_schematic switch $WB
into $WB ; xschem set semaphore 1
set n0 [said_count {Probe 2375: nothing was done. A command is under way in the other window}]
set ::probe {} ; set b [down_to_button . Probe2375] ; click_widget $b ; click_widget $b
set r4 [list $::probe [expr {[said_count {Probe 2375: nothing was done. A command is under way in the other window}] - $n0}] [notdone .]]
lappend r4 [wait_until 1200 {expr {![notdone .]}}] [notdone .]
xschem set semaphore 0
click_widget $b
lappend r4 $::probe [notdone .] [cur]
check "R4-2375 THE SHORT LINE OF A REFUSED PRESS, THE OTHER WINDOW MARKED BUSY BY THE SUITE: two presses run nothing and say two sentences, this window's status line reads `Not done (...): ...` and still reads it a second later with the other window still busy; with the mark off the same press (the pointer at rest on the button) runs in THIS window and the line no longer reads `Not done`" \
  $r4 [list {} 2 1 0 1 [list $WA] 0 $WA]

# the form of Tools > Search up in the other window: the line stays while the form is up, and
# comes down when the form is closed, with NO press and the pointer at rest on this window's toolbar
set ::r5 {no form}
into $WB
with_search_form {
  set ::probe {}
  set b [down_to_button . Probe2375] ; click_widget $b
  set l1 [notdone .]
  set gone [wait_until 1500 {expr {![notdone .]}}]
  set ::r5 [list [expr {[xschem get semaphore] > 0}] $::probe $l1 $gone]
  catch {.dialog.but.cancel invoke}
}
set u [under]
set r5b [wait_until 3000 {expr {![notdone .]}}]
check "R5-2375 THE SHORT LINE AND A FORM OF THE OTHER WINDOW: with the form of Tools > Search up there the press is refused, this window's status line reads `Not done (...): ...` and still reads it after a second and a half; the form closed, NO press made and the pointer at rest on this window's toolbar, the line comes down" \
  [list $::r5 $u $r5b [cur]] [list [list 1 {} 1 0] .toolbar.bProbe2375 1 $WB]

# `Run simulation` is also the stop of its window's run. A stand-in command in the simulator's
# place (no simulator is started) runs for the LOWER window; the pointer comes from the upper
# window's drawing area, the upper window free
proc sim_id {w} { set id {} ; catch {set id [set ::tctx::${w}_simulate_id]} ; return $id }
proc sleepers {} { set n 0 ; catch {set n [llength [split [string trim [exec pgrep -P [pid] -x sleep]] \n]]} ; return $n }
catch {rename ::tk_messageBox ::tk_messageBox_2375}
proc ::tk_messageBox {args} { lappend ::boxes $args ; return ok }
set ::boxes {}
foreach e [xschem windows] {
  xschem new_schematic switch [lindex $e 0]
  set_sim_defaults ; set d $::sim(spice,default)
  set ::sim(spice,$d,cmd) {sleep 25} ; set ::sim(spice,$d,fg) 0 ; set ::sim(spice,$d,st) 0
}
xschem new_schematic switch $WA
into .drw ; lassign [centre .toolbar.bSimulate] tx ty ; walk_to $tx $ty ; click_widget .toolbar.bSimulate ; update
wait_until 5000 {expr {[sleepers] == 1}}
set r6 [list [expr {[sim_id $WA] ne {}}] [sleepers]]
into $WB ; set c0 [cur] ; set b [down_to_button . Simulate] ; set c1 [cur] ; click_widget $b ; update
wait_until 3000 {expr {[sleepers] == 0}}
lappend r6 $c0 $c1 [sim_id $WA] [sim_id $WB] [sleepers] [cur]
rename ::tk_messageBox {} ; catch {rename ::tk_messageBox_2375 ::tk_messageBox}
clear_made
check "R6-2375 `Run simulation` IS ALSO THE STOP OF ITS WINDOW'S RUN: a run of the lower window's sheet is under way (a stand-in command, started by that window's own button); the pointer from the upper window's drawing area straight down onto the lower window's `Run simulation`, the upper window free: THAT window's run is stopped, and no run of the upper window's sheet is started (the upper window is the current one in its drawing area and still is with the pointer at rest on the button)" \
  $r6 [list 1 1 $WB $WB {} {} 0 $WA]

# every button the toolbar holds, the other window busy: the list is read from the toolbar
# itself. The added button goes first; where IT is not refused no other button is pressed
# (they would act on the other window's sheet)
xschem new_schematic switch $WB
into $WB ; xschem set semaphore 1
set ma0 [md5 $FA] ; set mb0 [md5 $FB] ; clear_made
set pressed 0 ; set notref {}
set k [said_count {nothing was done}] ; set ::probe {}
.toolbar.bProbe2375 invoke ; update
if {[said_count {nothing was done}] != $k + 1 || $::probe ne {}} {
  set notref {the added button was not refused: no other button was pressed}
} else {
  foreach c [winfo children .toolbar] {
    if {[winfo class $c] ne {Button} || [$c cget -state] eq {disabled}} { continue }
    incr pressed
    set k [said_count {nothing was done}]
    catch {$c invoke} ; update
    if {[said_count {nothing was done}] != $k + 1 || [cur] ne $WB} { lappend notref [winfo name $c] ; break }
  }
}
xschem set semaphore 0
check "R7-2375 EVERY BUTTON THE TOOLBAR HOLDS IS REFUSED WHILE THE OTHER WINDOW IS BUSY (the list read from the toolbar itself): each says one sentence and runs nothing: the other window stays current, no file is written and no netlist made" \
  [list [expr {$pressed > 5}] $notref [expr {[md5 $FA] eq $ma0}] [expr {[md5 $FB] eq $mb0}] [made] [cur]] [list 1 {} 1 1 {} $WB]

# ── a press on the BUSY window's own bars leaves the other window's line ──
# the upper window's Search form up; the press on this window's toolbar is refused (its
# line); the added button on the upper window's OWN toolbar goes through there (that window
# is the current one), and this window's line still reads `Not done`: what it says is still
# true, and the press here once more is refused again
set ::r8 {no form}
into $WB
with_search_form {
  set ::probe {}
  set b [down_to_button . Probe2375] ; click_widget $b
  set l1 [notdone .]
  set n1 [said_count {Probe 2375: nothing was done. A command is under way in the other window}]
  $::TB.toolbar.bProbe2375 invoke ; update
  set p1 $::probe ; set l2 [notdone .]
  set ::probe {} ; click_widget $b
  set ::r8 [list $l1 $p1 $l2 $::probe [expr {[said_count {Probe 2375: nothing was done. A command is under way in the other window}] - $n1}] [notdone .]]
  catch {.dialog.but.cancel invoke}
}
# the same with a copy in hand in the upper window: its own toolbar pressed, the copy still in hand
xschem new_schematic switch $WB ; xschem unselect_all ; xschem select instance RB ; update
into $WB ; xschem callback $WB 2 [expr {[winfo width $WB]/2 + 30}] [expr {[winfo height $WB]/2}] 99 0 0 0 ; update
set ::probe {} ; set b [down_to_button . Probe2375] ; click_widget $b
set r8c [list [expr {([xschem get ui_state] & 64) != 0}] $::probe [notdone .]]
$TB.toolbar.bProbe2375 invoke ; update
lappend r8c $::probe [notdone .] [expr {([xschem get ui_state] & 64) != 0}]
xschem callback $WB 2 [expr {[winfo width $WB]/2 + 30}] [expr {[winfo height $WB]/2}] 65307 0 0 0 ; update
xschem unselect_all
check "R8-2375 A PRESS ON THE BUSY WINDOW'S OWN TOOLBAR LEAVES THE OTHER WINDOW'S LINE: the upper window's Search form up, the press here refused and this window's line reads `Not done`; the added button on the upper window's own toolbar runs there, and this window's line STILL reads `Not done`; the press here once more is refused with one sentence more. The same with a copy in hand in the upper window: its own toolbar pressed, the copy still in hand, this window's line still reads `Not done`" \
  [list $::r8 $r8c] [list [list 1 [list $WB] 1 {} 1 1] [list 1 {} 1 [list $WB] 1 1]]

# ── the copy case of the line's coming down ──
# a copy in hand in the upper window, the press here refused; the pointer straight back into
# the upper window's drawing area, the copy riding it: the line still stands (read at once);
# the copy put down by a click there, then (a second copy) given up with Escape: each time
# this window's line comes down with no press here
set r9 {}
foreach way {put-down Escape} {
  xschem new_schematic switch $WB ; xschem unselect_all ; xschem select instance RB ; update
  set n0 [xschem get instances]
  into $WB ; xschem callback $WB 2 [expr {[winfo width $WB]/2 + 30}] [expr {[winfo height $WB]/2}] 99 0 0 0 ; update
  set ::probe {} ; set b [down_to_button . Probe2375] ; click_widget $b
  set l1 [notdone .]
  into $WB
  set l2 [list [expr {([xschem get ui_state] & 64) != 0}] [notdone .]]
  if {$way eq {put-down}} {
    click_widget $WB
  } else {
    xschem callback $WB 2 [expr {[winfo pointerx .] - [winfo rootx $WB]}] [expr {[winfo pointery .] - [winfo rooty $WB]}] 65307 0 0 0 ; update
  }
  update
  lappend r9 [list $way $::probe $l1 $l2 [expr {([xschem get ui_state] & 64) != 0}] [expr {[xschem get instances] - $n0}] [notdone .] [cur]]
}
xschem new_schematic switch $WB ; xschem unselect_all
check "R9-2375 A COPY IN HAND IN THE OTHER WINDOW AND THE LINE: the press here is refused and this window's line reads `Not done`; the pointer straight back into the other window's drawing area, the copy riding it: the line still reads it; the copy put down there by a click (that sheet holds one device more): the line comes down with no press here; a second copy given up with Escape (no device more): the line comes down" \
  $r9 [list [list put-down {} 1 {1 1} 0 1 0 $WB] [list Escape {} 1 {1 1} 0 0 0 $WB]]

# ── K: what stays ──
xschem new_schematic switch $WA ; xschem unselect_all ; xschem select_all ; update
into .drw ; xschem callback .drw 2 [expr {[winfo width .drw]/2 + 30}] [expr {[winfo height .drw]/2}] 99 0 0 0 ; update
set k0 [expr {([xschem get ui_state] & 64) != 0}]
set ::probe {} ; .toolbar.bProbe2375 invoke ; update
set k1 [list $k0 $::probe [expr {([xschem get ui_state] & 64) != 0}]]
xschem abort_operation ; update ; xschem select_all
xschem callback .drw 2 [expr {[winfo width .drw]/2 + 30}] [expr {[winfo height .drw]/2}] 109 0 0 0 ; update
set k2 [expr {([xschem get ui_state] & 32) != 0}]
set ::probe {} ; .toolbar.bProbe2375 invoke ; update
set k3 [list $k2 $::probe [expr {([xschem get ui_state] & 32) != 0}]]
xschem abort_operation ; update ; xschem unselect_all
set n1 [said_count {Probe 2375: nothing was done}]
into $WB ; catch {uplevel #0 [.menubar.file cget -postcommand]} ; set k4 [cur]
check "K1-2375 WHAT STAYS: a press on a button of the window that IS current runs as before with a copy in hand there and with a move in hand there (each still in hand after it), and says nothing; a cascade of the main window's menu bar makes the main window current as before" \
  [list $k1 $k3 [expr {[said_count {Probe 2375: nothing was done}] - $n1}] $k4] [list [list 1 [list $WA] 1] [list 1 [list $WA] 1] 0 $WA]

# ── L: the session log ──
set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
if {$LOG eq {}} {
  puts "skip: L1-2375 L2-2375 the lines a press leaves in the session log (no session log on this arm: run with --logdir)"
} else {
  proc logsize {} { flush stdout ; return [file size $::LOG] }
  proc logsince {n} {
    set fd [open $::LOG r] ; seek $fd $n ; set t {}
    foreach l [split [string trimright [read $fd]] \n] { set l [string trim $l] ; if {$l ne {} && [string index $l 0] ne {#}} { lappend t $l } }
    close $fd ; return $t
  }
  xschem new_schematic switch $WA ; xschem set_modify 1
  into $WB ; xschem log_action {set ::l2375 1}
  set n [logsize]
  set b [down_to_button . FileSave] ; click_widget $b
  set got [logsince $n]
  check "L1-2375 THE SESSION LOG, the upper window in front in the log: `Save File` on the lower window's toolbar leaves that window's own line (written by the log's writer, as before a line of work in another window) and then the Save's line as it always was, and no other line" \
    [list [llength $got] [string match "xschem new_schematic switch $WA *sheetA.sch*" [lindex $got 0]] [lindex $got end]] [list 2 1 {xschem save}]
  xschem new_schematic switch $WA ; xschem set_modify 1
  into $WB ; xschem set semaphore 1
  set n [logsize]
  set b [down_to_button . FileSave] ; click_widget $b
  set how [down_to_entry_click . Netlist]
  set got [logsince $n]
  xschem set semaphore 0
  check "L2-2375 A PRESS THAT WAS REFUSED WRITES NO LINE: Save File on the toolbar and Netlist in the menu bar, the other window busy" $got {}
}

# ── T: tabs ──
set WC {}
if {![info exists ::tabbed_interface] || !$::tabbed_interface} {
  puts "skip: T1-2375 T2-2375 the main window's toolbar with several tabs, a detached tab (the tabs are off here)"
} else {
  xschem new_schematic switch $WA
  xschem new_schematic create {} $FC ; update
  set WC [cur]
  set front [xschem get drw_front_win]
  clear_made ; set ::probe {}
  into $WB ; set b [down_to_button . Probe2375] ; click_widget $b
  set b [down_to_button . Netlist] ; click_widget $b
  set t1 [list $::probe [made] [cur]] ; clear_made
  xschem new_schematic switch $WA ; update
  set ::probe {}
  into $WB ; set b [down_to_button . Probe2375] ; click_widget $b
  check "T1-2375 TABS: with a second tab in front in the main window and the separate window current, the main window's toolbar acts on the tab IN FRONT (the added button, Create netlist); with the first tab in front again, on that one" \
    [list [expr {$WC ne $WA && $WC ne $WB}] [expr {$front eq $WC}] $t1 $::probe] [list 1 1 [list [list $WC] sheetC.spice $WC] [list $WA]]
  # the second tab detached to a window of its own: its toolbar, the other window current
  xschem new_schematic detach $WC ; update ; after 300 ; update
  set TC {.} ; catch {set TC [winfo toplevel $WC]}
  catch {wm geometry $TC 600x300+1250+50} ; update ; after 300 ; update
  raise $TB ; update
  clear_made ; into $WB ; set c0 [cur]
  catch {$TC.toolbar.bNetlist invoke} ; update
  set t2 [list [expr {$TC ne {.}}] $c0 [made] [cur]] ; clear_made
  check "T2-2375 A TAB DETACHED TO A WINDOW OF ITS OWN: its toolbar's Create netlist, invoked with the other separate window current, writes the detached sheet's netlist and no other" \
    $t2 [list 1 $WB sheetC.spice $WC]
}

# ── W: a Waveforms window current ──
# (a window that is a Waveforms window to the editor: the mark of its context and the viewer's
# own record, as wviewer::open leaves them; no session is opened and nothing is simulated)
set w1 {no window}
if {[catch {
  xschem new_schematic switch $WA
  xschem new_schematic create_window {} {} ; update
  set WV {} ; foreach e [xschem windows] { if {[lindex $e 0] ni [list $WA $WB $WC]} { set WV [lindex $e 0] } }
  xschem new_schematic switch $WV
  set TV [winfo toplevel $WV]
  xschem set wave_viewer 1
  dict set ::wviewer::windows t2375 [dict create top $TV win_path $WV]
  lay $TB 700x300+1180+600 ; lay $TV 1100x330+40+0 ; lay . 1100x420+40+480
  raise . ; raise $TV ; update ; after 300 ; update
  clear_made
  into $WV ; set c0 [cur]
  set ::probe {} ; set b [down_to_button . Probe2375] ; set u [under] ; click_widget $b
  # (on a tree where that press acted on the Waveforms window the netlist is not pressed)
  set m {not pressed}
  if {$::probe eq [list $WA]} { set b [down_to_button . Netlist] ; click_widget $b ; set m [made] }
  set w1 [list [expr {$c0 eq $WV}] [window_is_viewer $c0] $u $::probe $m [cur]]
  clear_made
  dict unset ::wviewer::windows t2375
  xschem new_schematic switch $WV ; xschem set wave_viewer 0 ; xschem new_schematic switch $WA
} err]} { set w1 "raised: $err" }
check "W1-2375 A WAVEFORMS WINDOW CURRENT (a window marked as one, above the main window), THE POINTER STRAIGHT DOWN ONTO THE MAIN WINDOW'S TOOLBAR: the added button runs in the main window, and Create netlist then writes the netlist of the sheet the main window shows and none of a sheet with no name" \
  $w1 [list 1 1 .toolbar.bProbe2375 [list $WA] sheetA.spice $WA]

# a REAL Waveforms window current: a session opened from a saved state of the library's own
# test cell (nothing is simulated), its window opened last and made current by the pointer.
# A deadman names the step that stood and ends the suite.
set stf [file join $repo sky130A xschem_libs sky130_tests test_nfet_final ngspice_state1 test_nfet_final.state]
if {![file exists $stf] || ![llength [info commands ::ase::state_load]] || ![llength [info commands ::wviewer::open]]} {
  puts "skip: W2-2375 a real Waveforms window current (the saved state of the library's test cell, or the session's commands, are not here)"
} else {
  set ::wstep {the start}
  set ::wdead [after 90000 {
    check "W2-2375 A REAL WAVEFORMS WINDOW CURRENT: the row stood at the step `$::wstep` (grab: [grab current])" stood {}
    t_finish
  }]
  set w2 {}
  if {[catch {
    set ::wstep {the saved state is read}
    set st [ase::state_load $stf]
    dict set st rundir [file join $S wrun]
    set ::wstep {the state is written for the session}
    ase::state_save [file join $S session.state] $st
    set tok [ase::session_key sky130_tests test_nfet_final ngspice_state1]
    set ::wstep {the session is opened}
    ase::session_open $tok [file join $S session.state]
    xschem new_schematic switch $WA
    set ::wstep {the Waveforms window is opened}
    set opened [wviewer::open $tok] ; update
    set vtop [wviewer::window_for $tok] ; set vdrw $vtop.drw
    set ::wstep {the windows are laid out}
    catch {lay $TV 600x250+1250+300}
    lay $vtop 1100x330+40+0 ; lay . 1100x420+40+480
    raise . ; raise $vtop ; update ; after 300 ; update
    clear_made
    set ::wstep {the pointer goes into the Waveforms window}
    into $vdrw ; set c0 [cur]
    set ::wstep {the added button is pressed}
    set ::probe {} ; set b [down_to_button . Probe2375] ; set u [under] ; click_widget $b
    set m {not pressed}
    if {$::probe eq [list $WA]} {
      set ::wstep {Create netlist is pressed}
      set b [down_to_button . Netlist] ; click_widget $b ; update ; set m [made]
    }
    set w2 [list $opened [expr {$c0 eq $vdrw}] [window_is_viewer $c0] $u $::probe $m [cur]]
    clear_made
  } err]} { set w2 "raised at the step `$::wstep`: $err" }
  after cancel $::wdead
  check "W2-2375 A REAL WAVEFORMS WINDOW CURRENT (a session opened from a saved state, nothing simulated; its window above the main window), THE POINTER STRAIGHT DOWN ONTO THE MAIN WINDOW'S TOOLBAR: the added button runs in the main window, and Create netlist writes the netlist of the sheet the main window shows and no other" \
    $w2 [list 1 1 1 .toolbar.bProbe2375 [list $WA] sheetA.spice $WA]
}

t_finish
