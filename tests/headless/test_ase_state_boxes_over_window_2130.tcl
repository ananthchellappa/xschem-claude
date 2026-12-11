## Issue 2130 -- the boxes of Session > `Load State` and Session > `Save State` come up
## over their window.
##
## The question of Session > `Load State` on a session with unsaved edits (`Discard
## unsaved edits of this session and load …?`) and the overwrite question of Session >
## `Save State` were given no place, so the window manager chose one, away from the
## window whose `OK` had just been pressed. The first now comes up centred on the
## session window (its browser is gone by then), the second centred on the Save State
## dialog; both whole inside the screen and above the window they stand on, as the box
## of Results > `Delete…` does since issue 2069.
##
## Run:  tests/headless/run_suites.sh [--nogui] test_ase_state_boxes_over_window_2130
##
##   K2130-G1  with no session window the two doors ask nothing and raise nothing (both arms)
##   K2130-L1  Load State's box with the session window at two places: centred on it,
##             inside the screen, above it, the keyboard on `OK` as before
##   K2130-L2  the session window dragged most of the way off the screen: the box is
##             whole inside the screen, above the session window
##   K2130-L3  the session window minimized while the browser is up: the box comes up in
##             view all the same, and the session window stays minimized
##   K2130-L4  what the box answers, as before: Escape discards nothing, `OK` loads
##   K2130-L5  the session window minimized while its box is up: the box goes with it and
##             comes back with it, above it, unanswered (it belongs to that window now;
##             before, the box stayed on the screen alone)
##   K2130-S1  Save State onto another state: the box is centred on the Save State dialog
##             at two places, inside the screen, above it, the keyboard on `Cancel` as before
##   K2130-S2  what that box answers, as before, read on the disk: Return writes nothing,
##             `OK` writes the state
##   K2130-S3  the Save State dialog closed with its box up: the box goes with it and
##             nothing is written (as before)
## The second reading (10 December 2026) found two things the placing made:
##   K2130-P1  the figures of the place that keeps the row of the box's buttons off the
##             pointer (both arms)
##   K2130-F1  a second session window lying over the first and used after the browser came
##             up; the browser's `OK` clicked: the box is in front (what is on the screen at
##             its `OK`, its middle and its `Cancel` is the box's own); Escape: the edit kept
##   K2130-P2  the Save State dialog of a session opened read-only at the screen's left edge,
##             lower left and upper left corner; two clicks 2 pixel rows below the top of the
##             dialog's `OK`: the box does not come up with a button under the pointer, and
##             the state's file is byte for byte what it was
##   K2130-P3  a box whose row of buttons is not under the pointer stands where it stood
##             (centred on its dialog); with the pointer where that row would be it stands
##             higher or lower, on its dialog, inside the screen
## RED FIRST on the first cut of this item (the same way): P1 (no such proc), F1 (the box
## under the second window), P2 at the three places (the state written over), P3's second
## half.
## RED FIRST on the code before the repair (this suite with a copy of that source
## folder as XSCHEM_SHAREDIR): L1 S1 (the box where the window manager put it), L5 (the
## box stayed up when the session window was minimized). The others are guards, green
## before and after: the window manager kept its own placing inside the screen, and
## the answers are not changed.
## The rows L* and S* need windows; L1, L3, L5 and S1 need a window manager too (it gives
## a new box the keyboard, minimizes a window): without one each prints its `skip:` line.

source [file join [file dirname [info script]] scratch.tcl]
set suite_tag stbox2130
source [file join [file dirname [info script]] session_boxes_fixture_2130.tcl]

if {[catch {
sb_setup
library_new_view glib bench ngspice_state2 ngspice_state2
set P2 [xschem cellview_path glib/bench ngspice_state2]
if {$P2 eq {}} { error "fixture: the second state view did not resolve" }
proc t_bytes {p} { set f [::open $p rb] ; set d [read $f] ; ::close $f ; return $d }

check "K2130-G1 for a session with no window: OK of Load State and OK of Save State ask\
 nothing and raise nothing" \
  [list [t_ans ase::ui::load_state_ok $gkey] [t_ans ase::ui::save_state_ok $gkey]] {{} {}}

## a box whose top is at 100 and whose row of buttons lies 60 to 100 below it
check "K2130-P1 the place that keeps the row of a box's buttons off the pointer, in figures: the\
 pointer above the row: the box stays; in the row's lower rows: the box goes up until the\
 row is above the pointer; in its upper rows: down; where up would leave the room: down;\
 with no room either way: it stays" \
  [list [t_ans ase::ui::confirm_clear_y 100 110 60 100 0 500] \
        [t_ans ase::ui::confirm_clear_y 100 195 60 100 0 500] \
        [t_ans ase::ui::confirm_clear_y 100 162 60 100 0 500] \
        [t_ans ase::ui::confirm_clear_y 100 195 60 100 98 500] \
        [t_ans ase::ui::confirm_clear_y 100 195 60 100 98 120]] {100 94 103 136 100}

if {!$HAVEX} {
  puts "skip: K2130-L1 K2130-L2 K2130-L3 K2130-L4 K2130-L5 K2130-S1 K2130-S2 K2130-S3 K2130-F1 K2130-P2 K2130-P3 the boxes of Load State and Save State on a display (no DISPLAY)"
} else {
sb_window
set RD [file join $scratch rp4dir]
## the session given an unsaved edit (another folder for its saved results)
proc t_edit {} {
  global gkey RD
  set st [ase::session_state $gkey]
  dict set st results_dir $RD
  ase::session_update $gkey $st
  return [ase::session_dirty $gkey]
}
proc t_edited {} { global gkey RD ; return [expr {[ase::state_get [ase::session_state $gkey] results_dir] eq $RD}] }
## Session > Load State: the browser, the session's own state chosen; 1 when it is up
proc t_browser {} {
  global gkey gtop bx
  catch {destroy $bx} ; update
  ase::ui::load_state_dialog $gkey ; update
  set lw $gtop.loadst
  t_until [list winfo ismapped $lw] 8000
  set lb $lw.pw.view.lb
  $lb selection clear 0 end ; $lb selection set [lsearch -exact [$lb get 0 end] ngspice_state1] ; update
  return [winfo ismapped $lw]
}
## ...and its OK; 1 when the box is on the screen and stands still
proc t_lask {} {
  global gkey bx
  t_browser
  ase::ui::load_state_ok $gkey
  set up [t_until [list expr "\[winfo exists $bx\] && \[winfo ismapped $bx\]"] 8000] ; update
  if {$up} { t_settled $bx }
  return $up
}
## Session > Save State, the view typed, OK; 1 when the box is on the screen
proc t_ssask {view} {
  global gkey gtop bx
  catch {destroy $bx} ; update
  if {![winfo exists $gtop.saveas]} { ase::ui::save_state_dialog $gkey ; update }
  set sw $gtop.saveas
  t_until [list winfo ismapped $sw] 8000
  $sw.view delete 0 end ; $sw.view insert 0 $view ; update
  $sw.btns.proceed invoke
  set up [t_until [list expr "\[winfo exists $bx\] && \[winfo ismapped $bx\]"] 8000] ; update
  if {$up} { t_settled $bx }
  return $up
}

## ── L1: the session window at two places ──────────────────────────────────────────
set d0 [t_edit]
set l1 [list $d0]
foreach {gx gy} {60 40 300 160} {
  t_drag $gtop $gx $gy
  set up [t_lask]
  if {$up} { t_box_has_kb }
  set q [expr {[winfo exists $bx] ? [string map [list "\n" { }] [$bx.msg cget -text]] : {no box}}]
  set w [expr {[winfo exists $bx] ? [t_where $gtop 45] : {no box}}]
  puts "say: the session window at [t_geo $gtop] -> the box [expr {[winfo exists $bx] ? [t_geo $bx] : {}}] {$q}: centred/inside/above/keyboard $w"
  lappend l1 [list $up [string match {Discard unsaved edits of this session and load *[?]} $q] $w]
}
catch {destroy $bx} ; update
if {!$HAVEWM} {
  puts "skip: K2130-L1 no window manager on this display (none gives a new box the keyboard)"
} else {
## (issue 2186: the box starts on `Cancel`, as the other boxes whose `OK` loses work; this
## row read `proceed` twice while it started on `OK`)
check "K2130-L1 Session > Load State on a session with unsaved edits, a state chosen, OK, with\
 the session window at two places: each time the box `Discard unsaved edits of this\
 session and load …?` is centred on the session window, whole inside the screen, above\
 the session window, the keyboard on its `Cancel` (issue 2186)" \
  $l1 {1 {1 1 {1 1 1 cancel}} {1 1 {1 1 1 cancel}}}
}

## ── L2: the session window most of the way off the screen ─────────────────────────
t_drag $gtop [expr {$SW - 150}] [expr {$SH - 120}]
set up [t_lask]
set l2 [list $up]
if {[winfo exists $bx]} {
  puts "say: the session window at [t_geo $gtop] -> the box [t_geo $bx]"
  lappend l2 [t_inside] [wm stackorder $bx isabove $gtop]
}
catch {destroy $bx} ; update
check "K2130-L2 with the session window dragged most of the way off the screen's lower right\
 corner: the box is whole inside the screen with its two buttons, above the session\
 window" $l2 {1 1 1}
t_drag $gtop 60 40

## ── L3: the session window minimized while the browser is up ──────────────────────
t_browser
wm iconify $gtop ; update
set min [t_until [list expr "\[wm state $gtop\] eq {iconic}"] 5000]
if {!$HAVEWM || !$min || ![winfo ismapped $gtop.loadst]} {
  puts "skip: K2130-L3 this display has no window manager that minimizes the session window and leaves its browser up"
  catch {destroy $gtop.loadst}
} else {
  ase::ui::load_state_ok $gkey
  set up [t_until [list expr "\[winfo exists $bx\] && \[winfo ismapped $bx\]"] 8000] ; update
  set l3 [list $up]
  if {$up} {
    t_settled $bx
    puts "say: the session window minimized -> the box [t_geo $bx]"
    lappend l3 [t_inside] [winfo viewable $bx] [wm state $gtop]
  }
  catch {destroy $bx} ; update
  check "K2130-L3 the session window minimized with the Load State browser still up, OK there:\
 the box comes up on the screen, whole inside it, and the session window stays\
 minimized" $l3 {1 1 1 iconic}
}
wm deiconify $gtop ; update
t_until [list winfo ismapped $gtop] 8000

## ── L4: what the box answers (a guard) ────────────────────────────────────────────
set up [t_lask]
catch {focus -force $bx.btns.proceed} ; update
event generate $bx <Escape> ; update
t_box_gone
set l4 [list $up [winfo exists $bx] [t_edited]]
set up [t_lask]
if {[winfo exists $bx]} { $bx.btns.proceed invoke ; update }
lappend l4 $up [t_edited]
check "K2130-L4 what the box answers, as before: Escape takes it away and the unsaved edit is\
 still there; asked again, `OK`: the state is loaded (the edit is gone)" $l4 {1 0 1 1 0}

## ── L5: the session window minimized with its box up, and brought back ────────────
t_edit
set up [t_lask]
wm iconify $gtop ; update
set min [t_until [list expr "\[wm state $gtop\] eq {iconic}"] 5000]
if {!$HAVEWM || !$min} {
  puts "skip: K2130-L5 this display has no window manager that minimizes the session window"
} else {
  set hid [t_until [list expr "!\[winfo exists $bx\] || !\[winfo viewable $bx\]"] 4000]
  set there [winfo exists $bx]
  wm deiconify $gtop ; update
  t_until [list winfo ismapped $gtop] 8000
  set back [t_until [list expr "\[winfo exists $bx\] && \[winfo viewable $bx\]"] 5000]
  puts "say: the session window minimized with its box up: the box off the screen $hid (still there $there); brought back: the box on the screen $back"
  check "K2130-L5 the box of Load State up, the session window minimized: the box goes off the\
 screen with it (it is not answered); the session window brought back: the box is on the\
 screen again, above the session window, and the unsaved edit is still there" \
    [list $up $hid $there $back [expr {$back ? [wm stackorder $bx isabove $gtop] : {no box}}] [t_edited]] {1 1 1 1 1 1}
}
catch {wm deiconify $gtop} ; update
t_until [list winfo ismapped $gtop] 8000
catch {destroy $bx} ; update

## ── S1: Save State onto another state, the dialog at two places ───────────────────
set b0 [t_bytes $P2]
set s1 {}
set sw $gtop.saveas
foreach {gx gy} [list 200 120 [expr {$SW - 150}] [expr {$SH - 120}]] {
  catch {destroy $bx} ; update
  if {![winfo exists $sw]} { ase::ui::save_state_dialog $gkey ; update ; t_until [list winfo ismapped $sw] 8000 }
  t_drag $sw $gx $gy
  set up [t_ssask ngspice_state2]
  if {$up} { t_box_has_kb }
  set q [expr {[winfo exists $bx] ? [string map [list "\n" { }] [$bx.msg cget -text]] : {no box}}]
  set w [expr {[winfo exists $bx] ? [t_where $sw] : {no box}}]
  puts "say: the Save State dialog at [t_geo $sw] -> the box [expr {[winfo exists $bx] ? [t_geo $bx] : {}}] {$q}: centred/inside/above/keyboard $w"
  lappend s1 [list $up $w]
}
if {!$HAVEWM} {
  puts "skip: K2130-S1 no window manager on this display (none gives a new box the keyboard)"
} else {
check "K2130-S1 Session > Save State, the name of another state typed, OK: the overwrite box is\
 centred on the Save State dialog, whole inside the screen, above the dialog, the\
 keyboard on its `Cancel`; with the dialog dragged most of the way off the screen's lower\
 right corner the box is whole inside the screen, above it, the keyboard on `Cancel`" \
  [list [lindex $s1 0] [list [lindex $s1 1 0] [lrange [lindex $s1 1 1] 1 3]]] \
  {{1 {1 1 1 cancel}} {1 {1 1 cancel}}}
}
t_drag $sw 200 120

## ── S2: what that box answers (a guard, on the disk) ──────────────────────────────
## (an unsaved edit, so that the state this session writes differs from the other's file)
t_edit
set up [t_ssask ngspice_state2]
set typed 0
if {$up && [t_box_has_kb]} { set typed [expr {[t_key Return] ne {}}] ; t_box_gone } else { catch {destroy $bx} ; update }
set s2 [list $up [winfo exists $bx] [expr {[t_bytes $P2] eq $b0}] [winfo exists $sw]]
set up [t_ssask ngspice_state2]
if {[winfo exists $bx]} { $bx.btns.proceed invoke ; update }
t_until [list expr "!\[winfo exists $sw\]"] 5000
lappend s2 $up [expr {[t_bytes $P2] ne $b0}] [winfo exists $sw]
puts "say: Return was typed in the box: $typed"
check "K2130-S2 what the overwrite box answers, as before: Return where the keyboard starts\
 takes the box away, the other state's file is byte for byte what it was and the dialog\
 stays; asked again, `OK`: the state is written over that file and the dialog closes" \
  $s2 {1 0 1 1 1 1 0}

## ── S3: the dialog closed with its box up (a guard) ───────────────────────────────
set b1 [t_bytes $P2]
t_edit
set up [t_ssask ngspice_state2]
catch {focus -force $sw.view} ; update
t_until [list expr "\[focus -displayof $sw\] eq {$sw.view}"] 3000
catch {event generate $sw.view <Escape>} ; update
t_until [list expr "!\[winfo exists $sw\]"] 3000
set gone [t_box_gone]
check "K2130-S3 Escape in the Save State dialog while its box is up: the box goes with the\
 dialog and nothing is written" [list $up [winfo exists $sw] $gone [expr {[t_bytes $P2] eq $b1}]] {1 0 1 1}
catch {destroy $bx} ; catch {destroy $sw} ; update

## ── F1: a window lying over the session window, used after the browser came up ─────
library_new_view glib bench ngspice_state3 ngspice_state3
set k3 [ase::session_key glib bench ngspice_state3]
catch {ase::open_state glib bench ngspice_state3} ; update
set top3 [ase::ui::window_for $k3]
if {!$HAVEWM || $top3 eq {} || ![winfo exists $top3]} {
  puts "skip: K2130-F1 no window manager on this display (none stacks a box of a window just above that window), or no second session window"
} else {
  t_drag $gtop 200 100 ; t_drag $top3 200 100
  t_edit
  t_browser
  set lw $gtop.loadst
  ## the second window used (in front, the keyboard), then the browser again, as two clicks do
  raise $top3 ; focus -force $top3 ; update ; t_wait 500
  raise $lw ; focus -force $lw ; update ; t_wait 500
  t_clickat [expr {[winfo rootx $lw.b.ok] + [winfo width $lw.b.ok] / 2}] [expr {[winfo rooty $lw.b.ok] + [winfo height $lw.b.ok] / 2}]
  set up [t_until [list expr "\[winfo exists $bx\] && \[winfo viewable $bx\]"] 8000] ; update
  set f1 [list $up]
  if {$up} {
    t_settled $bx ; t_wait 500
    puts "say: the second session window [t_geo $top3] over the first [t_geo $gtop], the browser's OK clicked -> the box [t_geo $bx]; on the screen at its OK, middle, Cancel: [t_onscreen]; the keyboard on `[t_kb]`; windows, lowest first: [wm stackorder .]"
    lappend f1 [t_onscreen] [wm stackorder $bx isabove $top3] [t_inside]
    t_box_has_kb
    lappend f1 [expr {[t_key Escape] ne {}}] [t_box_gone] [t_edited]
  }
  catch {destroy $bx} ; update
  check "K2130-F1 the Load State browser up, a second session window that lies over the first\
 used, then the browser again, its state, `OK` clicked: the box is in front (what is on the\
 screen at its `OK`, its middle and its `Cancel` is the box's own, it is above the second\
 window, whole inside the screen); Escape there: the box goes and the unsaved edit is kept" \
    $f1 {1 {box box box} 1 1 1 1 1}
}
catch {ase::ui::close $k3} ; update

## ── P2: two clicks in the top rows of the Save State dialog's `OK` (a state opened read-only) ──
set r0 [t_bytes $gpath]
ase::session_setattr $gkey readonly 1
set p2 {}
foreach place {left lowerleft upperleft} {
  catch {destroy $bx} ; catch {destroy $sw} ; update
  t_edit
  ase::ui::save_state_dialog $gkey ; update
  t_until [list winfo ismapped $sw] 8000
  set h [expr {[winfo height $sw] + 34}]
  switch $place {
    left      { t_drag $sw 0 [expr {($SH - $h) / 2}] }
    lowerleft { t_drag $sw 0 [expr {$SH - $h}] }
    upperleft { t_drag $sw 0 0 }
  }
  $sw.view delete 0 end ; $sw.view insert 0 ngspice_state1 ; update
  set rb $sw.btns.proceed
  set rx [expr {[winfo rootx $rb] + [winfo width $rb] / 2}] ; set ry [expr {[winfo rooty $rb] + 2}]
  set rgeo [t_geo $rb]
  t_clickat $rx $ry
  set up [t_until [list expr "\[winfo exists $bx\] && \[winfo viewable $bx\]"] 6000] ; update
  if {$up} { t_settled $bx }
  set q [expr {[winfo exists $bx] ? [string map [list "\n" { }] [$bx.msg cget -text]] : {no box}}]
  set under [winfo containing $rx $ry]
  set bgeo [expr {$up ? [t_geo $bx.btns.proceed] : {}}]
  if {$up} { t_clickat $rx $ry ; update ; t_wait 500 }
  puts "say: the Save State dialog $place, its OK $rgeo, the pointer at +$rx+$ry -> the box's OK $bgeo {$q}; under the pointer for the second click: $under"
  lappend p2 [list $up [string match {*opened read-only*} $q] [expr {![string match $bx.btns.* $under]}] \
    [expr {[t_bytes $gpath] eq $r0}] [winfo exists $sw]]
}
catch {destroy $bx} ; catch {destroy $sw} ; update
check "K2130-P2 a session whose state was opened read-only, an unsaved edit, Session > Save State\
 with its own name, the dialog at the screen's left edge, its lower left and its upper left\
 corner; a click 2 pixel rows below the top of the dialog's `OK` and a second one there\
 once the box `… was opened read-only. Overwrite it?` is up: no button of the box is under\
 the pointer, the state's file is byte for byte what it was, and the dialog is still up" \
  $p2 {{1 1 1 1 1} {1 1 1 1 1} {1 1 1 1 1}}

## ── P3: a box whose row is not under the pointer stands where it stood ────────────
ase::ui::save_state_dialog $gkey ; update
t_until [list winfo ismapped $sw] 8000
t_drag $sw 300 200
$sw.view delete 0 end ; $sw.view insert 0 ngspice_state1 ; update
## how far the box's middle is from its dialog's, across and down
proc t_off {over} {
  global bx
  return [list [expr {[winfo rootx $bx] + [winfo width $bx] / 2 - [winfo rootx $over] - [winfo width $over] / 2}] \
               [expr {[winfo rooty $bx] + [winfo height $bx] / 2 - [winfo rooty $over] - [winfo height $over] / 2}]]
}
set p3 [list [t_point [expr {$SW - 5}] 5]]
$sw.btns.proceed invoke
set up [t_until [list expr "\[winfo exists $bx\] && \[winfo viewable $bx\]"] 6000] ; update
if {$up} {
  t_settled $bx
  lassign [t_off $sw] dx dy
  set ok [list [expr {[winfo rootx $bx.btns.proceed] + [winfo width $bx.btns.proceed] / 2}] \
               [expr {[winfo rooty $bx.btns.proceed] + [winfo height $bx.btns.proceed] / 2}]]
  puts "say: the pointer away: the box [t_geo $bx] on its dialog [t_geo $sw], its middle off the dialog's by $dx across, $dy down"
  lappend p3 [expr {abs($dx) <= 1 && abs($dy) <= 1}]
  catch {destroy $bx} ; update
  ## the pointer where the middle of that box's `OK` was
  lappend p3 [t_point {*}$ok]
  $sw.btns.proceed invoke
  set up [t_until [list expr "\[winfo exists $bx\] && \[winfo viewable $bx\]"] 6000] ; update
  if {$up} {
    t_settled $bx
    lassign [t_off $sw] dx2 dy2
    set under [winfo containing {*}$ok]
    puts "say: the pointer at +[join $ok +] (the middle of that box's OK): the box [t_geo $bx], its middle off the dialog's by $dx2 across, $dy2 down; under the pointer: $under"
    lappend p3 [expr {abs($dx2) <= 1}] [expr {$dy2 != $dy && abs($dy2) <= 60}] [expr {![string match $bx.btns* $under]}] \
      [t_inside] [wm stackorder $bx isabove $sw]
  }
}
catch {destroy $bx} ; catch {destroy $sw} ; update
ase::session_setattr $gkey readonly 0
check "K2130-P3 the same dialog away from the screen's edges, `OK` given with the pointer far\
 from it: the box stands centred on the dialog, as before; again with the pointer where the\
 middle of that box's `OK` was: the box stands higher or lower by less than 60 pixels, at\
 the same place across, no button and no gap of its row under the pointer, whole inside\
 the screen, above the dialog" $p3 {1 1 1 1 1 1 1 1}
}
catch {ase::ui::close $gkey}

} err]} {
  puts "FAIL: the suite raised -> $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
