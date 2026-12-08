# test_click_leaves_nothing_1976.tcl -- issue 1976: a click that moves nothing leaves
# nothing behind (doc/claude/issues/1976-*.md; the card
# `click-on-a-device-leaves-a-redo-step-with-a-wire`).
#
# The user's steps (Cadence-style form): the bench just opened, one click on a device
# whose pin sits on another device's pin, `U`. A wire of length zero was drawn at that
# pin, the title got its `*` and an autosave file was written beside a cell nobody had
# edited; a click after `u` cut off everything that could be redone. Every plain press
# on a device starts a possible connected drag: connect_by_kissing() (src/actions.c)
# takes an undo step and puts a short wire at the pin; a start that comes to nothing
# now takes both back (kiss_take_back(), src/move.c; undo_gesture_drop(), src/save.c),
# and the keys `u` and `U` pressed with a move under way give it up as Escape does
# (undo_gives_up_gesture(), src/scheduler.c).
#
#   C*  the click on a sheet just opened, then `U`, then `u`
#   R*  delete, delete, `u`, `u`, the click, `U`, `U`: both redo steps are still there
#   A*  the click after an edit: the autosave file is not written again, one `u`
#   D*  a real connected drag: the wires follow, ONE `u` takes it back, `U` makes it again
#   E*  a connected drag given up with Escape in mid-drag
#   B*  a drag of a few steps and back to its start
#   S*  two devices selected, a click on one; a click on a device with wire ends on its pins
#   M*  the undo kept in memory
#   F*  a full undo list: clicks cost no step, and what could be redone still can
#   U*  `u` and `U` pressed with a move by `m`, a drag or a copy under way: it is given up as
#       Escape gives it up; no step to redo is made, what could be redone still can
#   O*  a read-only sheet: a click leaves nothing, the keys are refused, nothing hangs
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R8-U-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name click_leaves_nothing_1976
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

# the settings of the user's form that these gestures read (src/cadence_style_rc)
proc user_settings {} {
    foreach v {cadence_compat fluid_editing orthogonal_wiring autotrim_wires
               fluid_enforce_invariants autosave_backup intuitive_interface} { set ::$v 1 }
    set ::enable_stretch 0
}
proc start {} { fresh ; user_settings ; catch {xschem undo_type disk} ; xschem zoom_full ; update idletasks }
proc scr {x y} {
    set xo [xschem get xorigin]; set yo [xschem get yorigin]; set zm [xschem get zoom]
    list [expr {int(round(($x+$xo)/$zm))}] [expr {int(round(($y+$yo)/$zm))}]
}
set LAST {400 300}
proc key {k {st 0}} { lassign $::LAST mx my ; xschem callback .drw 2 $mx $my $k 0 0 $st ; update idletasks }
proc press {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 6 $sx $sy 0 0 0 0 ; xschem callback .drw 4 $sx $sy 0 1 0 0 }
proc release {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 5 $sx $sy 0 1 0 256 ; update idletasks }
proc motion {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy] ; xschem callback .drw 6 $sx $sy 0 0 0 256 }
# the pointer moved with no button held: what a move by `m` or a copy by `c` follows
proc hover {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy] ; xschem callback .drw 6 $sx $sy 0 0 0 0 }
proc clickat {x y} { press $x $y ; release $x $y }
proc ukey {} { key 117 }
proc Ukey {} { key 85 1 }
proc esc {} { key 65307 }
# the wires of the sheet, sorted; a wire of length zero shows as x,y,x,y
proc wl {} {
    set o {} ; set n [xschem get wires]
    for {set i 0} {$i < $n} {incr i} { lappend o [join [xschem wire_coord $i] ,] }
    return [lsort $o]
}
# the WHOLE selection (`xschem objects -selected`): a device by its name, anything else by its
# kind and name, so that a label or a wire that stays selected is read too
proc selnames {} {
    set o {}
    foreach e [xschem objects -selected] {
        set t [dict get $e type] ; set n [dict get $e name]
        lappend o [expr {$t eq {instance} ? $n : "$t:$n"}]
    }
    return [lsort $o]
}
proc at_of {nm} { if {[catch {xschem instance_coord $nm} c]} { return GONE } ; return [lrange $c 2 3] }
# what a designer sees: devices, wires, the `*`, the autosave file
proc seen {} { list [xschem get instances] [xschem get wires] [xschem get modified] [file exists $::TBB] }
proc edit {} { xschem wire 2000 2000 2100 2000 }
set W0 {0,-100,0,-30 0,30,0,100 200,-100,200,-30}

group C {
    start
    check "C0 the bench just opened: 12 devices, 3 wires, a clean title, no autosave file" [seen] {12 3 0 0}
    clickat 350 0
    check "C1 one click on RD (a label sits on each of its pins): RD selected, nothing else changed" \
        [list [selnames] [xschem get lastsel] [seen] [wl]] [list RD 1 {12 3 0 0} $W0]
    Ukey
    check "C2 `U` then draws no wire: the wires are those of the saved sheet" [wl] $W0
    check "C3 ...the title is clean and no autosave file was written" [lrange [seen] 2 3] {0 0}
    ukey
    check "C4 `u` then changes nothing and leaves the title clean" [list [seen] [wl]] [list {12 3 0 0} $W0]
    clickat 500 0
    Ukey
    check "C5 the same with the block x1 clicked" [list [selnames] [seen] [wl]] [list x1 {12 3 0 0} $W0]
}

group R {
    start
    xschem select instance [idx V1] ; xschem delete
    xschem select instance [idx R1] ; xschem delete
    check "R0 V1 and R1 deleted" [list [has V1] [has R1]] {0 0}
    ukey ; ukey
    check "R1 `u`, `u`: both are back" [list [has V1] [has R1]] {1 1}
    clickat 350 0
    Ukey
    check "R2 a click on RD, then `U`: the first delete is made again (V1 gone), no wire drawn" \
        [list [has V1] [has R1] [xschem get wires]] {0 1 3}
    Ukey
    check "R3 `U` again: the second delete is made again (R1 gone)" [list [has V1] [has R1] [xschem get wires]] {0 0 3}
    Ukey
    check "R4 a third `U` changes nothing" [list [has V1] [has R1] [xschem get wires]] {0 0 3}
    ukey ; ukey ; ukey
    check "R5 `u` three times: both are back, and the walk stops there" [list [has V1] [has R1] [xschem get wires]] {1 1 3}
}

group A {
    start
    edit
    set b0 [rbin $::TBB] ; set m0 [file mtime $::TBB]
    after 1100
    clickat 350 0
    check "A1 a click after an edit: the autosave file is not written again" \
        [list [expr {[file mtime $::TBB] == $m0}] [expr {[rbin $::TBB] eq $b0}]] {1 1}
    ukey
    check "A2 one `u` takes the edit back (4 wires become 3)" [xschem get wires] 3
    ukey
    check "A3 a second `u` changes nothing" [list [xschem get instances] [xschem get wires]] {12 3}
    Ukey
    check "A4 `U` makes the edit again" [xschem get wires] 4
}

group D {
    start
    press 350 0 ; motion 380 40 ; motion 410 60 ; release 410 60
    set moved [wl]
    check "D1 a real connected drag of RD: it moved, and wires follow its two pins" \
        [list [at_of RD] [expr {[xschem get wires] > 3}] [xschem get modified]] {{410 60} 1 1}
    check "D2 ...and none of them is a wire of length zero" \
        [llength [lsearch -all -regexp $moved {^(-?[0-9.]+),(-?[0-9.]+),\1,\2$}]] 0
    ukey
    check "D3 ONE `u` takes the whole drag back" [list [at_of RD] [wl]] [list {350 0} $W0]
    ukey
    check "D4 a second `u` changes nothing" [list [at_of RD] [wl]] [list {350 0} $W0]
    Ukey
    check "D5 `U` makes the drag again, wires included" [list [at_of RD] [wl]] [list {410 60} $moved]
    Ukey
    check "D6 a second `U` changes nothing" [list [at_of RD] [wl]] [list {410 60} $moved]
}

group E {
    start
    press 350 0 ; motion 380 40 ; motion 400 60
    check "E0 in mid-drag RD is under the pointer and the move is under way" \
        [list [at_of RD] [expr {([xschem get ui_state] & 32) != 0}]] {{400 60} 1}
    esc ; release 400 60
    check "E1 Escape in mid-drag: the sheet is what it was, title clean, no autosave file" \
        [list [at_of RD] [wl] [seen]] [list {350 0} $W0 {12 3 0 0}]
    check "E2 ...and the device that was dragged is still selected, as after any move given up" [selnames] RD
    Ukey ; Ukey
    check "E3 `U`, `U` then draw no wire" [list [wl] [seen]] [list $W0 {12 3 0 0}]
    ukey
    check "E4 `u` changes nothing and leaves the title clean" [list [wl] [seen]] [list $W0 {12 3 0 0}]
}

group B {
    start
    press 350 0 ; motion 380 40 ; motion 350 0 ; release 350 0
    check "B1 a drag out and back to its start: no wire of length zero stays on the sheet" [wl] $W0
    check "B2 ...RD is where it was, selected alone, title clean, no autosave file" \
        [list [at_of RD] [selnames] [xschem get lastsel] [seen]] {{350 0} RD 1 {12 3 0 0}}
    Ukey ; ukey
    check "B3 `U` and `u` then change nothing and leave the title clean" [list [wl] [seen]] [list $W0 {12 3 0 0}]
}

group S {
    start
    xschem select instance [idx R1] ; xschem select instance [idx RD]
    clickat 350 0
    check "S1 R1 and RD selected, a click on RD: RD alone is selected (as a click on any device)" \
        [list [selnames] [xschem get lastsel]] {RD 1}
    Ukey
    check "S2 `U` then changes nothing" [list [wl] [seen]] [list $W0 {12 3 0 0}]
    start
    clickat 0 0
    check "S3 a click on V1 (wire ends on its pins): V1 alone selected, the wires not selected" \
        [list [selnames] [xschem get lastsel] [wl]] [list V1 1 $W0]
    Ukey ; ukey
    check "S4 `U` and `u` then change nothing" [list [wl] [seen]] [list $W0 {12 3 0 0}]
}

group M {
    start
    xschem undo_type memory
    clickat 350 0
    Ukey ; ukey
    check "M1 the undo kept in memory: a click, `U`, `u`: nothing changes, the title is clean" \
        [list [wl] [seen]] [list $W0 {12 3 0 0}]
    edit ; ukey
    clickat 350 0
    Ukey
    check "M2 an edit, `u`, a click, `U`: the edit is made again" [xschem get wires] 4
    xschem undo_type disk
}

# what a designer sees of RD and the sheet: its place, the wires, devices/wires/`*`/autosave file
proc rdseen {} { list [at_of RD] [wl] [seen] }
set CLEAN [list {350 0} $W0 {12 3 0 0}]
group U {
    start
    clickat 350 0 ; key 109 ; hover 380 40
    check "U0 RD clicked, `m`, the pointer away: the move is under way" \
        [list [expr {([xschem get ui_state] & 32) != 0}] [at_of RD]] {1 {380 40}}
    ukey
    check "U1 `u` in mid-move gives the move up: the sheet is what it was, title clean, no autosave file" [rdseen] $CLEAN
    check "U1b ...the move is over and RD alone is selected" [list [expr {([xschem get ui_state] & 32) != 0}] [selnames]] {0 RD}
    Ukey
    check "U2 `U` then draws no wire and moves nothing" [rdseen] $CLEAN
    ukey ; ukey
    check "U3 `u`, `u` then change nothing and leave the title clean" [rdseen] $CLEAN
    start
    edit ; ukey
    clickat 350 0 ; key 109 ; hover 380 40
    ukey
    Ukey
    check "U4 an edit, `u`, then a move given up with `u`: `U` makes the edit again, RD at its place" \
        [list [xschem get wires] [at_of RD]] {4 {350 0}}
    Ukey
    check "U4b a second `U` changes nothing" [list [xschem get wires] [at_of RD]] {4 {350 0}}
    start
    press 350 0 ; motion 380 40 ; motion 400 60
    ukey
    check "U5 `u` in mid-drag (the button still held): the sheet is what it was" [rdseen] $CLEAN
    motion 430 60 ; release 430 60
    check "U6 the pointer moves on and the button comes up: nothing moves" [rdseen] $CLEAN
    Ukey
    check "U7 `U` then does not make the drag that was given up" [rdseen] $CLEAN
    ukey ; ukey
    check "U8 `u`, `u` then change nothing" [rdseen] $CLEAN
    start
    edit
    clickat 350 0 ; key 99 ; hover 380 40
    check "U9 an edit, RD clicked, `c`, the pointer away: the copy is under way" [expr {([xschem get ui_state] & 64) != 0}] 1
    ukey
    check "U10 `u` in mid-copy gives the copy up and takes back nothing else: the edit is still there" \
        [list [xschem get instances] [xschem get wires] [expr {([xschem get ui_state] & 64) != 0}]] {12 4 0}
    ukey
    check "U11 the next `u` takes the edit back" [list [xschem get instances] [xschem get wires]] {12 3}
    start
    edit ; ukey
    clickat 350 0 ; key 109 ; hover 380 40
    Ukey
    check "U12 an edit, `u`, RD, `m`, then `U` in mid-move: the move is given up and nothing else happens (no wire of length zero)" \
        [list [at_of RD] [xschem get wires] [expr {([xschem get ui_state] & 32) != 0}] [selnames]] {{350 0} 3 0 RD}
    Ukey
    check "U13 the next `U` makes the edit again: what could be redone before the move still can" \
        [list [at_of RD] [xschem get wires]] {{350 0} 4}
}

# A read-only sheet. `u`, `U` and the other editing keys are refused there with the box
# `Read-only view` (readonly_block(): a box on a display, a printed line without one). The box is
# answered by a timer, so that nothing waits on it (test_dialog_answer, scratch.tcl).
group O {
    start
    edit ; ukey
    xschem set readonly 1
    set box [expr {$GUI ? {answered} : {nodialog}}]
    set r [test_dialog_answer {.__tk__messagebox.ok} { clickat 350 0 } 30000]
    check "O1 a read-only sheet, a click on RD: nothing is asked and nothing changes" \
        [list [lindex $r 0] [at_of RD] [wl]] [list nodialog {350 0} $W0]
    set r [test_dialog_answer {.__tk__messagebox.ok} { press 350 0 ; motion 380 40 ; motion 400 60 ; release 400 60 } 30000]
    check "O2 a drag of RD there moves nothing and asks nothing" [list [lindex $r 0] [at_of RD] [wl]] [list nodialog {350 0} $W0]
    set r [test_dialog_answer {.__tk__messagebox.ok} { Ukey } 30000]
    check "O3 `U` there is refused (the box `Read-only view` on a display, answered; a line without one): nothing is made again" \
        [list [lindex $r 0] [xschem get wires]] [list $box 3]
    set r [test_dialog_answer {.__tk__messagebox.ok} { ukey } 30000]
    check "O4 `u` there is refused the same way: nothing changes" [list [lindex $r 0] [xschem get wires] [at_of RD]] [list $box 3 {350 0}]
    xschem set readonly 0
    Ukey
    check "O5 made editable again: `U` makes again what could be redone before the clicks" [xschem get wires] 4
    xschem set readonly 0
}

# a FULL undo list: more edits than the list holds, so every push writes over the oldest slot
proc fill {} { for {set i 0} {$i < 90} {incr i} { xschem wire [expr {2000 + 20*$i}] 2000 [expr {2010 + 20*$i}] 2000 } }
proc walk {k} {
    set n 0
    while {$n < 200} {
        set w [xschem get wires]
        if {$k eq {u}} { ukey } else { Ukey }
        if {[xschem get wires] == $w} break
        incr n
    }
    return [list $n [xschem get wires]]
}
group F {
    start ; fill
    set plain [walk u]
    start ; fill
    clickat 350 0 ; clickat 500 0 ; clickat 350 0
    set clicked [walk u]
    check "F0 the list is full: `u` does not walk back all 90 edits" [expr {[lindex $plain 0] < 90 && [lindex $plain 0] > 0}] 1
    check "F1 a full undo list: after three clicks `u` walks as far as with none (steps, wires at the end)" $clicked $plain
    check "F2 ...and `U` walks all the way back up, with no wire of length zero" \
        [list [lindex [walk U] 1] [llength [lsearch -all -regexp [wl] {^(-?[0-9.]+),(-?[0-9.]+),\1,\2$}]]] {93 0}
    start ; fill
    ukey ; ukey ; ukey
    clickat 350 0
    check "F3 a full list, `u` three times, a click: `U` makes all three edits again" [walk U] {3 93}
}

finish
