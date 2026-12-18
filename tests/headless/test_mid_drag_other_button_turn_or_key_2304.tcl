# test_mid_drag_other_button_turn_or_key_2304.tcl -- issue 2304: what another mouse button, a
# turn or a flip, or a key does in the middle of a drag whose button is still held
# (doc/claude/issues/2304-*.md).
#
# The user's steps (the Cadence keys, fluid editing on): the left button pressed on a device,
# the device dragged two grid steps away, and with the button still down
#   W*  a wheel notch, the middle button, the right button. A notch is a press and a release
#       of button 4 or 5, and the release of ANY button ended the drag: the device was put
#       down where it was. Now only the button that began the drag ends it: the wheel moves
#       the view and the middle button pans as they do in a move begun by its key, the right
#       button does nothing, and the drag goes on to the release of its own button.
#   T*  a turn or a flip (Shift-R, Shift-F, Alt-r, Alt-f). Let go at the press's place the
#       drag "ended where it began" and the turn was dropped. Now a drag that was turned is
#       made by the END as a drag that moved is: the sheet a move by its key gives when it
#       is turned and put down where it was taken.
#   K*  a key. The Delete key deleted the device in mid-move and the release at the press's
#       place brought it back with the sheet marked changed. Now a key that is not the
#       drag's own gives the drag up first (everything back, the wire ends given back) and
#       then does its work; the release that follows is nothing more. K9: `v`, one of the
#       drag's own keys, holds the drag to the vertical; from a press between two grid
#       points the device was put down off the grid, and now stands on it.
#   T4  the same turn at a press whose pointer never moved: it was made only where Shift was
#       still down at the release. Now it is made whichever of the key and the button is let
#       go first; a press and a release with no turn is the click it was (T5).
#   K11-K13  the mark of a drag that a key gave up: it goes down at the next press when the
#       release never came (on a graph too), the release after a give-up does not end a
#       command the key began, and the next move by its key is no held drag.
#   C*  the copy by Shift and a drag: a wheel notch; a key or Escape, and the file the copy
#       wrote when it began (left behind, it came back as a paste on the pointer after the
#       Delete key); the copy turned and let go where it began (the original kept the box
#       of the turned preview and answered no click).
#       C6 (a display): a second window that took the copy up gives it up when the window
#       that began it does.
#   T6, T7  a flip at a press with no motion is made as the turn is; four quarter turns
#       there are a click and leave no step.
#   L*  the session log of each (with --logdir): its lines given again in a fresh xschem
#
# Rows that say "(as before)" are controls: green on the code before the cure too. The rest
# were seen red there: doc/claude/left_1915_batch/receipts/R15-B-fix.md, "Part 3a".
source [file join [file dirname [info script]] scratch.tcl]
set suite_name mid_drag_2304
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]
source [file join [file dirname [info script]] door_in_hand_lib_2113.tcl]

# the places of the clicks are worked out from the zoom: the window's own size first
if {$GUI} {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}

# Escape gives up and leaves the selection, as in the user's settings
set ESC0 [expr {[info exists ::escape_deselects] ? $::escape_deselects : 0}]
set ::escape_deselects 0
proc tidy {} { esc ; esc ; xschem unselect_all ; xschem set_modify 0 }
proc delkey {{st 0}} { key 65535 $st }
proc nsel {} { xschem get lastsel }
# what is selected: the names, the count, the wires of the selection by their coordinates
proc selw {} {
    set o {}
    foreach e [xschem selection] { lassign $e t i c id ; if {$t eq {wire}} { lappend o [join [xschem wire_coord $i] ,] } }
    lsort $o
}
proc sel3 {} { list [selnames] [nsel] [selw] }
proc turn_of {nm} { if {[catch {xschem instance_coord $nm} c]} { return GONE } ; return [lrange $c 4 5] }
proc view {} { list [xschem get zoom] [xschem get xorigin] [xschem get yorigin] }
# V1 as a designer has it: where it is, how it is turned, the wires of the sheet
proc v1 {} { list [at_of V1] [turn_of V1] [wl] }
# the left button pressed on V1 at x y and the pointer taken two grid steps out (40 20): the
# held drag. ::MID: a move is under way, and where V1 is.
proc held_out {x y} {
    press $x $y
    motion [expr {$x + 20}] [expr {$y + 10}] ; motion [expr {$x + 40}] [expr {$y + 20}]
    set ::MID [list [under_way] [at_of V1]]
}
# the pointer back at the press's place, or two grid steps away from it, and the left button
# let go. The places are worked out from the view as it is NOW (a wheel notch moved it).
proc let_go_back {x y} { motion [expr {$x + 20}] [expr {$y + 10}] ; motion $x $y ; release $x $y }
proc let_go_away {x y} { motion [expr {$x + 40}] [expr {$y + 20}] ; release [expr {$x + 40}] [expr {$y + 20}] }
# another button in the middle of the drag: its press and its release where the pointer is,
# each with the bit of the held left button (256) in its state, as the X server gives them
proc other_button {b {mod 0} {held 256}} {
    lassign $::LAST sx sy
    xschem callback .drw 4 $sx $sy 0 $b 0 [expr {$held | $mod}]
    xschem callback .drw 5 $sx $sy 0 $b 0 [expr {$held | $mod | (1 << (7 + $b))}]
    update idletasks
}
# a key in the middle of the drag: the left button's bit rides in its state
proc held_key {k {mod 0}} { key $k [expr {256 | $mod}] }
# the move by its key: V1 selected by a click, `m` at its place, the pointer two steps out
proc m_out {} { clickat 0 0 ; hover 0 0 ; key 109 ; hover 20 10 ; hover 40 20 }
proc saved_text {} {
    set f [file join $::scratch saved_mid_2304.sch]
    xschem saveas $f schematic
    set o {}
    foreach l [split [rbin $f] \n] { if {[string match {N *} $l] || [string match {*name=V1 *} $l]} { lappend o $l } }
    file delete $f
    return $o
}

# ---------------------------------------------------------------- W: another button
group W {
    # the sheet a plain drag by 40 20 saves: every drag below that ends there must save the same
    begin_case
    held_out 0 0 ; let_go_away 0 0
    set PLAIN [saved_text]
    check "B3-2304-W0 (as before) V1 dragged 40 right and 20 down and let go there: V1 is there and the saved sheet names it there" \
        [list [at_of V1] [expr {[lsearch -glob $PLAIN {*devices/vsource\} 40 20 0 0 *name=V1 *}] >= 0}]] {{40 20} 1}
    tidy

    foreach {tag b mod words} {
        wheel-up        4 0 {a wheel notch up}
        wheel-down      5 0 {a wheel notch down}
        shift-wheel-up  4 1 {a wheel notch up with Shift}
        ctrl-wheel-down 5 4 {a wheel notch down with Ctrl}
    } {
        begin_case
        set w0 [wl] ; set vw0 [view]
        held_out 0 0 ; set mid $::MID
        other_button $b $mod
        set aft [list [under_way] [at_of V1] [expr {[view] ne $vw0}] [xschem get modified]]
        let_go_back 0 0
        check "B3-2304-W1-$tag $words in the middle of a held drag of V1 (the left button down, V1 two grid steps out): the drag goes on (a move is still under way and V1 is where the drag has it), the view has moved, and the sheet is not marked changed; the pointer is taken back to the press's place and the left button let go there: V1 is where it was, alone selected, the wires as before the drag, the sheet not marked: the drag out and back of a hand that scrolled on the way. Before, the notch put V1 down two grid steps out (no move under way after it, the sheet marked changed) and letting go at the press's place did nothing more" \
            [list $mid $aft [at_of V1] [sel3] [expr {[wl] eq $w0}] [xschem get modified] [under_way]] \
            [list {1 {40 20}} {1 {40 20} 1 0} {0 0} {V1 1 {}} 1 0 0]
        tidy

        begin_case
        held_out 0 0
        other_button $b $mod
        let_go_away 0 0
        set txt [saved_text]
        check "B3-2304-W2-$tag (the end as before) $words in the middle of a held drag, the left button then let go two grid steps away from the press: V1 is there, nothing is selected (the drag gives back what was selected before its press), and the saved sheet is line for line the sheet of the same drag with no notch" \
            [list [at_of V1] [sel3] [expr {$txt eq $PLAIN}] [under_way]] [list {40 20} {{} 0 {}} 1 0]
        tidy
    }

    begin_case
    set w0 [wl] ; set vw0 [view]
    held_out 0 0
    lassign $::LAST sx sy
    xschem callback .drw 4 $sx $sy 0 2 0 256                       ;# the middle button down
    set pan1 [bit 512]
    lassign [scr 100 20] px py ; set ::LAST [list $px $py]
    xschem callback .drw 6 $px $py 0 0 0 [expr {256 | 512}]        ;# the pointer goes with both buttons down
    xschem callback .drw 5 $px $py 0 2 0 [expr {256 | 512}]        ;# the middle button let go
    update idletasks
    set aft [list $pan1 [bit 512] [under_way] [expr {[view] ne $vw0}] [xschem get modified]]
    let_go_back 0 0
    check "B3-2304-W3 the middle button pressed in the middle of a held drag, the pointer moved, the middle button let go: its pan begins and ends with it (the view has moved), the drag goes on and the sheet is not marked; back at the press's place the left button is let go: V1 is where it was, alone selected, the wires as before, the sheet not marked. Before, the middle button's release put V1 down" \
        [list $aft [at_of V1] [sel3] [expr {[wl] eq $w0}] [xschem get modified] [under_way]] \
        [list {1 0 1 1 0} {0 0} {V1 1 {}} 1 0 0]
    tidy

    foreach {tag b mod words} {
        right          3 0 {the right button}
        ctrl-middle    2 4 {the middle button with Ctrl}
        alt-wheel-up   4 8 {a wheel notch up with Alt}
    } {
        begin_case
        set w0 [wl] ; set vw0 [view] ; set n0 [logsize]
        held_out 0 0
        other_button $b $mod
        set aft [list [under_way] [at_of V1] [expr {[view] eq $vw0}] [xschem get modified] [bit 128] [bit 16]]
        let_go_back 0 0
        check "B3-2304-W4-$tag $words pressed and let go in the middle of a held drag does nothing: the drag goes on, V1 is where the drag has it, the view is as it was, no zoom box and no selection rectangle is begun; the left button let go at the press's place: V1 where it was, alone selected, the wires as before, the sheet not marked. Before, its release put V1 down" \
            [list $aft [at_of V1] [sel3] [expr {[wl] eq $w0}] [xschem get modified] [under_way]] \
            [list {1 {40 20} 1 0 0 0} {0 0} {V1 1 {}} 1 0 0]
        tidy
    }

    # a move begun by its KEY keeps what the wheel does there
    begin_case
    set vw0 [view]
    m_out
    other_button 4 0 0
    set aft [list [under_way] [at_of V1] [expr {[view] ne $vw0}]]
    hover 40 20 ; clickat 40 20
    check "B3-2304-W5 (as before) a move of V1 begun by the key `m`, a wheel notch with no button held: the move goes on and the view has moved; a click two grid steps away puts V1 down there" \
        [list $aft [at_of V1] [under_way]] [list {1 {40 20} 1} {40 20} 0]
    tidy
}

# ---------------------------------------------------------------- T: a turn or a flip
group T {
    foreach {tag k mod turn words} {
        shift-R  82 1 {1 0} {Shift-R (a quarter turn about the place of the press)}
        shift-F  70 1 {0 1} {Shift-F (a flip about the place of the press)}
        alt-r   114 8 {1 0} {Alt-r (a quarter turn in place)}
        alt-f   102 8 {0 1} {Alt-f (a flip in place)}
        caps-R   82 0 {1 0} {the capital `R` with no Shift in the event (Caps Lock on: the key's arm asks the letter alone; this one row was not run on the code before)}
    } {
        # the move by its key, turned, put down by a click where it was taken
        begin_case
        m_out ; key $k $mod ; hover 20 10 ; hover 0 0 ; clickat 0 0
        set bykey [v1]
        tidy
        begin_case
        set w0 [wl]
        held_out 0 0
        held_key $k $mod
        set mid [list [under_way] [turn_of V1]]
        let_go_back 0 0
        set aft [list [turn_of V1] [expr {[v1] eq $bykey}] [under_way] [xschem get modified]]
        ukey
        check "B3-2304-T1-$tag $words in the middle of a held drag of V1, the pointer taken back to the press's place and the button let go: V1 is turned as the key turned it, and the sheet (V1's place, its turn, every wire) is the sheet of a move by its key turned by the same key and put down where it was taken; the sheet is marked changed, and `u` takes the turn back: V1 and the wires as before the drag. Before, the turn was dropped: V1 as before the press, no step" \
            [list $mid $aft [turn_of V1] [at_of V1] [expr {[wl] eq $w0}]] \
            [list [list 1 $turn] [list $turn 1 0 1] {0 0} {0 0} 1]
        tidy
    }

    begin_case
    set w0 [wl]
    held_out 0 0
    foreach i {1 2 3 4} { held_key 82 1 }
    let_go_back 0 0
    ukey
    check "B3-2304-T2 (as before) four quarter turns in the middle of a held drag come back to no turn: let go at the press's place this is the drag that ends where it began: V1 as before, alone selected, the wires as before, the sheet not marked, and `u` finds no step" \
        [list [turn_of V1] [at_of V1] [sel3] [expr {[wl] eq $w0}] [xschem get modified]] {{0 0} {0 0} {V1 1 {}} 1 0}
    tidy

    begin_case
    held_out 0 0 ; held_key 82 1 ; let_go_away 0 0
    set a [list [at_of V1] [turn_of V1] [sel3]]
    begin_case
    m_out ; key 82 1 ; hover 40 20 ; clickat 40 20
    check "B3-2304-T3 (as before) a quarter turn in the middle of a held drag that is let go two grid steps away: V1 is there, turned, nothing selected, as before; a move by its key turned and put down there leaves V1 at the same place with the same turn" \
        [list $a [list [at_of V1] [turn_of V1]]] [list {{40 20} {1 0} {{} 0 {}}} {{40 20} {1 0}}]
    tidy

    # the turn at a press whose pointer never left its place: whichever is let go first. `st0`
    # is the state of the press, `px` a tremor of the hand in pixels (out and back, under the
    # drag's threshold), `relst` the state of the release.
    foreach {tag st0 k mod px relst words} {
        shift-first   0  82 1 0 256 {Shift-R, Shift let go before the button}
        button-first  0  82 1 0 257 {Shift-R, the button let go before Shift (as before: this one order made the turn)}
        two-pixels    0  82 1 2 256 {Shift-R after the pointer went two pixels out and came back, Shift let go before the button}
        alt-first     0 114 8 0 256 {Alt-r, Alt let go before the button}
        button-alt    0 114 8 0 264 {Alt-r, the button let go before Alt}
        ctrl-down     4  82 1 0 260 {a press with Ctrl (the move that leaves the wires), Ctrl let go, Shift-R, Ctrl down again at the release}
    } {
        begin_case
        set w0 [wl]
        lassign [scr 0 0] sx sy ; set ::LAST [list $sx $sy]
        xschem callback .drw 6 $sx $sy 0 0 0 $st0 ; xschem callback .drw 4 $sx $sy 0 1 0 $st0
        if {$px} { xschem callback .drw 6 [expr {$sx + $px}] $sy 0 0 0 256 ; xschem callback .drw 6 $sx $sy 0 0 0 256 }
        held_key $k $mod
        set mid [under_way]
        xschem callback .drw 5 $sx $sy 0 1 0 $relst ; update idletasks
        set aft [list [turn_of V1] [at_of V1] [under_way] [xschem get modified]]
        ukey
        check "B3-2304-T4-$tag the left button pressed on V1 and held with NO motion of the pointer, then $words: V1 is turned as the key turned it, in its place, no move is under way after the release and the sheet is marked changed; `u` takes the turn back, the wires as before the press. Before, a release that found neither Shift nor a pointer that had moved took the press for a click and dropped the turn" \
            [list $mid $aft [turn_of V1] [at_of V1] [expr {[wl] eq $w0}]] \
            [list 1 {{1 0} {0 0} 0 1} {0 0} {0 0} 1]
        tidy
    }
    # the same sheet as the move by its key turned and put down where it was taken
    begin_case
    m_out ; key 82 1 ; hover 20 10 ; hover 0 0 ; clickat 0 0
    set bykey [v1]
    tidy
    begin_case
    press 0 0 ; held_key 82 1
    lassign $::LAST sx sy
    xschem callback .drw 5 $sx $sy 0 1 0 256 ; update idletasks
    check "B3-2304-T4-sheet the turn at a press with no motion (Shift-R, Shift let go first) leaves the sheet of a move by its key turned by the same key and put down where it was taken: V1's place, its turn, every wire" \
        [expr {[v1] eq $bykey}] 1
    tidy

    begin_case
    set w0 [wl]
    clickat 0 0
    set a [list [sel3] [under_way] [turn_of V1] [at_of V1] [expr {[wl] eq $w0}] [xschem get modified]]
    press 0 0 ; foreach i {1 2 3 4} { held_key 82 1 } ; release 0 0
    check "B3-2304-T5 (as before) a press and a release on V1 with no motion and no turn is the click it was: V1 alone selected, no move under way, nothing turned or moved, the wires as before, the sheet not marked; and four quarter turns at a press with no motion come back to no turn: the same click" \
        [list $a [sel3] [under_way] [turn_of V1] [expr {[wl] eq $w0}] [xschem get modified]] \
        [list {{V1 1 {}} 0 {0 0} {0 0} 1 0} {V1 1 {}} 0 {0 0} 1 0]
    tidy

    # a flip at a press whose pointer never left its place; what each key gives is read from
    # the move by its key flipped by the same key and put down where it was taken
    foreach {tag k mod words} {
        shift-F  70 1 {Shift-F, Shift let go before the button}
        alt-f   102 8 {Alt-f, Alt let go before the button}
        shift-V  86 1 {Shift-V, Shift let go before the button}
        alt-v   118 8 {Alt-v, Alt let go before the button}
    } {
        begin_case
        m_out ; key $k $mod ; hover 20 10 ; hover 0 0 ; clickat 0 0
        set ref [turn_of V1]
        tidy
        begin_case
        set w0 [wl]
        press 0 0 ; held_key $k $mod
        lassign $::LAST sx sy
        xschem callback .drw 5 $sx $sy 0 1 0 256 ; update idletasks
        set aft [list [expr {$ref ne {0 0}}] [expr {[turn_of V1] eq $ref}] [at_of V1] [under_way] [xschem get modified]]
        ukey
        check "B3-2304-T6-$tag the left button pressed on V1 and held with NO motion of the pointer, then $words: V1 is flipped as the same key flips it in a move by its key put down where it was taken, in its place, no move is under way after the release and the sheet is marked changed; `u` takes the flip back, the wires as before the press" \
            [list $aft [turn_of V1] [at_of V1] [expr {[wl] eq $w0}]] [list {1 1 {0 0} 0 1} {0 0} {0 0} 1]
        tidy
    }

    # four quarter turns at a press with no motion: a click, and no step of its own for `u`
    begin_case
    set w0 [wl]
    edit
    set w1 [wl]
    press 0 0 ; foreach i {1 2 3 4} { held_key 82 1 }
    lassign $::LAST sx sy
    xschem callback .drw 5 $sx $sy 0 1 0 256 ; update idletasks
    set aft [list [sel3] [under_way] [turn_of V1] [at_of V1] [expr {[wl] eq $w1}]]
    ukey
    check "B3-2304-T7 (as before) a wire is drawn, then the left button is pressed on V1 and held with no motion, Shift-R four times, Shift let go and then the button: the four quarter turns come back to no turn and the press is the click it was (V1 alone selected, no move under way, nothing turned or moved, the wires as they were); it leaves no step of its own: the `u` that follows takes back the wire drawn before the press" \
        [list $aft [expr {[wl] eq $w0}] [turn_of V1]] [list {{V1 1 {}} 0 {0 0} {0 0} 1} 1 {0 0}]
    tidy
}

# ---------------------------------------------------------------- K: a key
group K {
    begin_case
    set w0 [wl] ; set n0 [xschem get instances]
    held_out 0 0
    held_key 65535
    set atkey [list [under_way] [has V1] [expr {[xschem get instances] - $n0}] [expr {[wl] eq $w0}] [told {Move given up, as Escape does}]]
    motion 20 10 ; motion 0 0
    set nobox [bit 16]
    release 0 0
    set aft [list [has V1] [expr {[wl] eq $w0}] [sel3] [under_way] [xschem get modified]]
    ukey
    set undone [list [has V1] [at_of V1] [expr {[wl] eq $w0}]]
    Ukey
    check "B3-2304-K1 the Delete key in the middle of a held drag of V1: the drag is given up first (one sentence, `Move given up, as Escape does`) and the key then deletes V1, once: no move is under way, V1 is gone, the three wires are as before the drag; the pointer taken back and the button let go at the press's place change nothing (no selection rectangle on the way, V1 still gone, nothing selected); `u` brings V1 back where it stood before the press with the wires as before, and the redo takes it again. Before, the key deleted V1 in mid-move and the release at the press's place brought it back with the sheet marked changed" \
        [list $atkey $nobox $aft $undone [has V1]] \
        [list {0 0 -1 1 1} 0 {0 1 {{} 0 {}} 0 1} {1 {0 0} 1} 0]
    tidy

    # a key with no work of its own on this sheet: the drag is given up and nothing else happens
    begin_case
    set w0 [wl]
    held_out 0 0
    held_key 97 8
    set atkey [list [under_way] [at_of V1] [sel3] [told {Move given up, as Escape does}]]
    motion 60 40 ; motion 100 60
    set nobox [list [bit 16] [sel3]]
    release 100 60
    check "B3-2304-K2 Alt-a, a key with no work of its own, in the middle of a held drag: the drag is given up (V1 back where it was and alone selected, one sentence); with the button still down the pointer goes on: no selection rectangle is drawn and V1 stays selected; the button let go far from the press changes nothing: V1 where it was, alone selected, the wires as before, the sheet not marked. Before, the drag went on under the key and the release put V1 down there" \
        [list $atkey $nobox [at_of V1] [sel3] [expr {[wl] eq $w0}] [xschem get modified] [under_way]] \
        [list {0 {0 0} {V1 1 {}} 1} {0 {V1 1 {}}} {0 0} {V1 1 {}} 1 0 0]
    # the next press is an ordinary one: a drag that moves
    held_out 0 0 ; let_go_away 0 0
    check "B3-2304-K3 the next drag after it is an ordinary drag: V1 goes 40 right and 20 down" [list [at_of V1] [under_way]] {{40 20} 0}
    tidy

    # the door of the keys a canvas binds itself (they never reach the window's event entry)
    begin_case
    set w0 [wl]
    held_out 0 0
    set r [catch {xschem callback_key_window .drw 113 256} err]
    set atkey [list $r [under_way] [at_of V1] [sel3] [told {Move given up, as Escape does}]]
    motion 20 10 ; motion 0 0 ; release 0 0
    check "B3-2304-K4 the key `q`, which the Cadence keys bind on the canvas itself, asks the same rule at the door every key of a canvas passes first (`xschem callback_key_window <canvas> <keysym> <state>`): in the middle of a held drag the drag is given up there, V1 back where it was and alone selected, before the key's own binding runs; the release changes nothing. Without the keysym the door is what it was" \
        [list $atkey [at_of V1] [sel3] [expr {[wl] eq $w0}] [xschem get modified] [catch {xschem callback_key_window .drw}]] \
        [list {0 0 {0 0} {V1 1 {}} 1} {0 0} {V1 1 {}} 1 0 0]
    tidy

    # the drag's own keys go on as they did
    foreach {tag k mod words} {
        shift   65505 0 {the Shift key by itself}
        control 65507 0 {the Ctrl key by itself}
        f         102 0 {the key `f` (the whole sheet in view: an action of the view)}
        up      65362 0 {the Up key (a scroll of the view)}
    } {
        begin_case
        set w0 [wl]
        held_out 0 0
        held_key $k $mod
        set atkey [list [under_way] [told {*given up*}]]
        let_go_back 0 0
        check "B3-2304-K5-$tag (as before) $words in the middle of a held drag does not end it: the drag goes on and nothing is said; let go at the press's place: V1 where it was, alone selected, the wires as before, the sheet not marked" \
            [list $atkey [at_of V1] [sel3] [expr {[wl] eq $w0}] [xschem get modified]] [list {1 0} {0 0} {V1 1 {}} 1 0]
        tidy
    }

    # a toggle of the view is NOT one of the keys that move the view
    begin_case
    set w0 [wl]
    held_out 0 0
    held_key 79 1
    set atkey [list [under_way] [at_of V1] [sel3] [told {Move given up, as Escape does}]]
    motion 20 10 ; motion 0 0 ; release 0 0
    key 79 1
    check "B3-2304-K10 Shift-O, the key that changes the colours of the sheet, in the middle of a held drag: it moves no view, so the drag is given up first (V1 back where it was and alone selected, one sentence) and the release changes nothing. Before this row's cure the key was taken for one of the keys of the view and the drag went on under it, as it did under Shift-A, whose box then stood over the drag" \
        [list $atkey [at_of V1] [sel3] [expr {[wl] eq $w0}] [xschem get modified] [under_way]] \
        [list {0 {0 0} {V1 1 {}} 1} {0 0} {V1 1 {}} 1 0 0]
    tidy

    begin_case
    edit
    set w1 [wl]
    held_out 0 0
    held_key 117
    set atkey [list [under_way] [at_of V1] [expr {[wl] eq $w1}] [told {Move given up, as Escape does}]]
    let_go_back 0 0
    check "B3-2304-K6 (as before) `u` in the middle of a held drag, a wire drawn before it: the key is the drag's give-up and nothing more: V1 is back, and the wire drawn before the drag is still there (no step is taken back); the rule of this suite says nothing there" \
        [list $atkey [at_of V1] [expr {[wl] eq $w1}]] [list {0 {0 0} 1 0} {0 0} 1]
    tidy

    begin_case
    held_out 0 0
    esc
    set atkey [list [under_way] [at_of V1] [told {Move given up, as Escape does}]]
    motion 20 10 ; motion 0 0 ; release 0 0
    set sel [selnames]
    hover 0 0 ; key 109 ; hover 20 10 ; hover 40 20
    set began [under_way]
    other_button 4 0 0
    check "B3-2304-K7 Escape in the middle of a held drag gives it up (as before) and leaves V1 selected, the button is let go; then, with no click between, V1 is taken by the key `m` and the wheel is turned one notch with no button held: the move by its key goes on. Before, the mark of the drag that Escape gave up stayed up after its button was let go, the move by its key was taken for a held drag, and the notch put V1 down" \
        [list $atkey $sel $began [under_way] [at_of V1]] [list {0 {0 0} 0} V1 1 1 {40 20}]
    tidy

    # a move begun by its key keeps every key it had
    begin_case
    m_out
    key 97 8
    set a [list [under_way] [told {Move given up, as Escape does}]]
    check "B3-2304-K8 (as before) Alt-a in a move begun by the key `m` (no button held): the move goes on, the rule of a held drag says nothing" $a {1 0}
    tidy

    # `v` holds a drag to the vertical: one of the drag's own keys. The press is BETWEEN two
    # grid points, as a hand's press is.
    begin_case
    set w0 [wl]
    press 3 2 ; motion 23 12 ; motion 43 22
    set was [list [under_way] [at_of V1]]
    held_key 118
    motion 43 42 ; motion 43 62
    set mid [list [under_way] [at_of V1]]
    release 43 62
    set aft [list [at_of V1] [under_way]]
    ukey
    check "B3-2304-K9 the key `v` in the middle of a held drag that began between two grid points (the press 3 right and 2 down of V1's place; V1 two grid steps out) holds the drag to the vertical, as before: the drag goes on; the pointer is taken on down and the button let go: V1 has gone straight down from where it stood, by whole grid steps, and stands ON THE GRID; `u` brings it back with the wires as before. Before, the drag kept the unsnapped place of the press as its column, and V1 was put down off the grid by the fraction between the press and the grid" \
        [list $was $mid $aft [at_of V1] [expr {[wl] eq $w0}]] [list {1 {40 20}} {1 {0 60}} {{0 60} 0} {0 0} 1]
    tidy

    # the release that never came (a box took it): the next press is a whole click
    begin_case
    set w0 [wl]
    held_out 0 0
    held_key 97 8
    set atkey [list [under_way] [told {Move given up, as Escape does}]]
    clickat 0 0
    set click [list [under_way] [sel3] [at_of V1] [xschem get modified]]
    held_out 0 0 ; let_go_away 0 0
    check "B3-2304-K11 Alt-a in the middle of a held drag gives it up, and the release of the button never reaches the window (a box took it). The next thing the window sees is a click on V1: it is a whole click (no move is left under way by it, V1 alone selected, where it was, the sheet not marked), and the drag after it is an ordinary drag: V1 goes 40 right and 20 down. With the mark of the given-up drag still up at that press, its release was taken for the one that never came and the press's move stayed under way" \
        [list $atkey $click [at_of V1] [under_way]] [list {0 1} {0 {V1 1 {}} {0 0} 0} {40 20} 0]
    tidy

    # the same on a graph: its press takes the mark down, so its release is the graph's own.
    # A graph answers the pointer only where there is a display.
    if {!$GUI} {
        puts "skip: B3-2304-K11-graph a click on a graph after a release that never came -- a graph takes no press without a display; the row runs on the display arm and with --logdir"
    } else {
        begin_case
        set gr [catch {xschem set rectcolor 2 ; xschem rect 3000 3000 3800 3400 -1 {flags=graph} 0} gerr]
        held_out 0 0
        held_key 97 8
        press 3400 3200
        set onpress [bit 32768]
        release 3400 3200
        check "B3-2304-K11-graph the same, and the next thing the window sees is a click on a graph: the press is the graph's (the graph holds the pointer), and the release is the graph's too: it lets the pointer go. With the mark still up at a graph's press the release was swallowed and the graph went on holding the pointer" \
            [list $gr $onpress [bit 32768] [under_way]] {0 1 0 0}
        tidy
    }

    # a key that begins a command: the release of the given-up drag must not end the command
    begin_case
    held_out 0 0
    held_key 119
    set atkey [list [under_way] [bit 65536] [told {Move given up, as Escape does}]]
    motion 20 10 ; motion 0 0 ; release 0 0
    set aft [list [under_way] [bit 65536] [at_of V1]]
    esc
    check "B3-2304-K12 the key `w` (draw a wire) in the middle of a held drag: the drag is given up and the key begins its command, which waits for its first click; the button of the given-up drag is then let go: that release is nothing more, the command still waits for its click. Were the release an ordinary one it would end the command the key began" \
        [list $atkey $aft] [list {0 1 1} {0 1 {0 0}}]
    tidy

    # after a give-up by a key the next move by its key is no held drag
    begin_case
    held_out 0 0
    held_key 97 8
    motion 20 10 ; motion 0 0 ; release 0 0
    set sel [selnames]
    hover 0 0 ; key 109 ; hover 20 10 ; hover 40 20
    set began [under_way]
    other_button 4 0 0
    check "B3-2304-K13 Alt-a in the middle of a held drag gives it up and leaves V1 selected, the button is let go; then, with no click between, V1 is taken by the key `m` and the wheel is turned one notch with no button held: the move by its key goes on, V1 in hand two grid steps out. With the mark of the held drag left up by the key's give-up, the move by its key was taken for a held drag and the notch put V1 down" \
        [list $sel $began [under_way] [at_of V1]] [list V1 1 1 {40 20}]
    tidy
}

# ---------------------------------------------------------------- C: the copy by Shift and a drag
# the file a copy writes when it begins: a second window takes the copy from it, and a window
# with nothing selected that the pointer comes into takes what it holds in hand
set SELF [file join $::USER_CONF_DIR .selection.sch]
proc selfile {} { file exists $::SELF }
# Shift is down from before the press to after the release, as a hand holds it
proc copy_motion {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy] ; xschem callback .drw 6 $sx $sy 0 0 0 257 }
proc copy_out {x y} {
    lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 6 $sx $sy 0 0 0 1 ; xschem callback .drw 4 $sx $sy 0 1 0 1
    copy_motion [expr {$x + 20}] [expr {$y + 10}] ; copy_motion [expr {$x + 40}] [expr {$y + 20}]
}
proc copy_release {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy] ; xschem callback .drw 5 $sx $sy 0 1 0 257 ; update idletasks }
# the pointer comes into the drawing area
proc enter {} { lassign $::LAST sx sy ; xschem callback .drw 7 $sx $sy 0 0 0 0 ; update idletasks }
# what hangs on the pointer: a move, a copy or a paste
proc in_hand {} { expr {[xschem get ui_state] & (32 | 64 | 256)} }
# a device's box as a click asks it, and whether a place is inside a box
proc ibox {nm} { lrange [lindex [split [xschem instance_bbox $nm] \n] 0] 1 4 }
proc box_in {b x y} { lassign $b x1 y1 x2 y2 ; expr {$x > $x1 && $x < $x2 && $y > $y1 && $y < $y2} }
group C {
    begin_case
    set n0 [xschem get instances] ; set vw0 [view]
    copy_out 0 0
    set began [list [bit 64] [selfile]]
    other_button 4 1 256
    set mid [list [bit 64] [expr {[view] ne $vw0}] [expr {[xschem get instances] - $n0}]]
    copy_motion 40 20 ; copy_release 40 20
    set aft [list [expr {[xschem get instances] - $n0}] [at_of V1] [bit 64] [selfile]]
    ukey
    check "B3-2304-C1 Shift down, the left button pressed on V1 and V1's copy dragged two grid steps out (a copy is under way and its file is written), then a wheel notch with Shift still down: the copy drag goes on (a copy is still under way, the view has moved, no device more yet); the button let go two grid steps from the press: one device more, V1 where it was, no copy under way, the copy's file gone; `u` takes the copy back. Before, the notch put the copy down where it was" \
        [list $began $mid $aft [expr {[xschem get instances] - $n0}]] [list {1 1} {1 1 0} {1 {0 0} 0 0} 0]
    tidy

    foreach {tag k words sentence} {
        key    74    {the key `j` (Shift is down for the copy: Shift-J, a key with no work of its own)} {Copy given up, as Escape does}
        escape 65307 {Escape}                                                                          {}
    } {
        begin_case
        set n0 [xschem get instances] ; set w0 [wl]
        copy_out 0 0
        set began [list [bit 64] [selfile]]
        key $k 257
        set atkey [list [bit 64] [selfile] [sel3] [expr {$sentence eq {} ? 1 : [told $sentence]}]]
        copy_motion 60 40 ; copy_motion 100 60
        set nobox [list [bit 16] [sel3]]
        copy_release 100 60
        check "B3-2304-C2-$tag a copy of V1 by Shift and a drag, two grid steps out, then $words: the copy is given up (no copy under way, V1 alone selected) and the file the copy wrote when it began is GONE; the pointer goes on with Shift and the button still down: no selection rectangle is drawn and V1 stays selected; the button let go far from the press changes nothing: no device more, V1 where it was, the wires as before, the sheet not marked. Before, the given-up copy left its file behind" \
            [list $began $atkey $nobox [expr {[xschem get instances] - $n0}] [at_of V1] [expr {[wl] eq $w0}] [xschem get modified] [selfile]] \
            [list {1 1} {0 0 {V1 1 {}} 1} {0 {V1 1 {}}} 0 {0 0} 1 0 0]
        # V1 deleted, the pointer out of the drawing area and back in it
        delkey
        set gone [list [has V1] [expr {[xschem get instances] - $n0}]]
        enter
        check "B3-2304-C4-$tag and after it the Delete key deletes V1 and the pointer leaves the drawing area and comes back: nothing hangs on the pointer and the sheet has one device less. Before, the file the given-up copy left was taken for a copy sent by another window: the deleted device came back on the pointer, to be put down by the next click" \
            [list $gone [in_hand] [has V1] [expr {[xschem get instances] - $n0}] [selfile]] [list {0 -1} 0 0 -1 0]
        tidy
    }

    # a copy turned in its middle and let go where it began: no copy, and V1 is as it was.
    # The place of the click that asks it: a grid point of V1's own box that the box of the
    # turned preview does not cover, and where a click on the sheet as loaded takes V1. The
    # preview's box is read in a copy that Escape then gives up; `boxe` is the box that leaves
    # (a copy begun gives a device the box of its symbol alone, without its texts).
    begin_case
    set box0 [ibox V1]
    copy_out 0 0 ; key 82 257 ; set boxt [ibox V1] ; key 65307 257 ; copy_release 40 20
    set boxe [ibox V1]
    set pt {}
    lassign $box0 bx1 by1 bx2 by2
    for {set gx [expr {10 * int(ceil($bx1 / 10.0))}]} {$pt eq {} && $gx < $bx2} {incr gx 10} {
        for {set gy [expr {10 * int(ceil($by1 / 10.0))}]} {$pt eq {} && $gy < $by2} {incr gy 10} {
            if {![box_in $box0 $gx $gy] || [box_in $boxt $gx $gy]} continue
            begin_case ; clickat $gx $gy
            if {[selnames] eq {V1}} { set pt [list $gx $gy] }
        }
    }
    tidy
    begin_case
    set n0 [xschem get instances] ; set w0 [wl]
    copy_out 0 0
    key 82 257
    set mid [list [bit 64] [expr {[ibox V1] eq $boxt}]]
    copy_motion 20 10 ; copy_motion 0 0 ; copy_release 0 0
    set aft [list [expr {[xschem get instances] - $n0}] [bit 64] [expr {[ibox V1] eq $boxe}] [selfile] [xschem get modified]]
    xschem unselect_all
    if {$pt ne {}} { clickat {*}$pt }
    set click [list [expr {$pt ne {}}] [sel3] [expr {[wl] eq $w0}]]
    xschem unselect_all
    copy_out 0 0 ; copy_release 40 20
    check "B3-2304-C5 a copy of V1 by Shift and a drag, turned by the key `r` in its middle (Shift is down: the quarter turn), the pointer taken back to the press's place and the button let go: no copy is made (as before: no copy on top of its original), no copy is under way, the copy's file is gone, the sheet is not marked, and V1 is as it was before the gesture: its box is the box a copy given up by Escape leaves, a click on a part of V1 that the turned preview did not cover selects V1, and a second copy by Shift and a drag from it makes a copy. Before, V1 kept the box of the turned preview and no click reached that part of it" \
        [list $mid $aft $click [expr {[xschem get instances] - $n0}]] [list {1 1} {0 0 1 0 0} {1 {V1 1 {}} 1} 1]
    tidy

    # two windows. A copy begun by its key in the first is taken up by the second when the
    # pointer comes into it; given up in the first, it is given up in the second too.
    if {!$GUI} {
        puts "skip: B3-2304-C6 a copy given up in the window that began it, a second window holding it in hand -- a second window needs a display; the row runs on the display arm and with --logdir"
    } else {
        begin_case
        set tab0 $::tabbed_interface ; set ::tabbed_interface 1
        set f2 [file join $::scratch tb_two_2304.sch] ; file copy -force $::TB $f2
        xschem new_schematic create_window {} $f2 ; update
        set w2 [xschem get current_win_path] ; set n2 [xschem get instances]
        xschem new_schematic switch .drw ; update
        set n1 [xschem get instances]
        clickat 0 0 ; hover 0 0 ; key 99 ; hover 40 20
        lassign $::LAST sx sy
        set began [list [expr {$w2 ne {.drw}}] [bit 64] [selfile]]
        xschem callback $w2 7 150 150 0 0 0 0 ; update idletasks
        set taken [list [expr {[xschem get current_win_path] eq $w2}] [expr {[in_hand] != 0}]]
        xschem callback .drw 7 $sx $sy 0 0 0 0 ; update idletasks
        # Escape typed in the first window. A key's door (key_window_switch()) makes the
        # window it is typed in the current one only when the pointer of the display is
        # outside the current canvas, and the events of a suite do not move that pointer:
        # the row makes the switch that door makes, then gives the key to the first canvas.
        xschem new_schematic switch .drw ; update
        xschem callback .drw 2 $sx $sy 65307 0 0 0 ; update idletasks
        set first [list [bit 64] [selnames] [expr {[xschem get instances] - $n1}] [selfile]]
        xschem callback $w2 7 150 150 0 0 0 0 ; update idletasks
        if {[xschem get current_win_path] ne $w2} { xschem new_schematic switch $w2 ; update }
        set second [list [in_hand] [expr {[xschem get instances] - $n2}]]
        xschem callback $w2 6 200 200 0 0 0 0 ; xschem callback $w2 4 200 200 0 1 0 0 ; xschem callback $w2 5 200 200 0 1 0 256 ; update idletasks
        set clicked [list [in_hand] [expr {[xschem get instances] - $n2}] [xschem get modified]]
        xschem set_modify 0
        xschem new_schematic switch .drw ; update
        xschem set_modify 0
        catch {xschem new_schematic destroy $w2 {}} ; update
        set ::tabbed_interface $tab0
        file delete $f2
        check "B3-2304-C6 two windows: V1 is selected in the first and its copy begun by the key `c` (a copy under way, its file written); the pointer goes into the second window: the copy hangs on the pointer there; back into the first, Escape: no copy under way there, V1 still selected, no device more, the file gone; the pointer into the second window again: nothing hangs on the pointer there and its sheet has the devices it had; a click there puts nothing down and does not mark the sheet. Escape in the window that began a copy gives the copy up in every window" \
            [list $began $taken $first $second $clicked] [list {1 1 1} {1 1} {0 V1 0 0} {0 0} {0 0 0}]
        tidy
    }
}

# ---------------------------------------------------------------- L: the session log
# the end of a session as a designer has it: what is selected, V1's place and turn, the wires
proc ended {} { list [sel3] [at_of V1] [turn_of V1] [has V1] [wl] }
# A fresh xschem on the bench as saved (its file on the start line), the user's settings,
# the lines given through replay_action_log, its end written to a file.
proc fresh_replay {lines} {
    set out [file join $::scratch fresh_mid_2304.out]
    set pr  [file join $::scratch fresh_mid_2304.tcl]
    set rc  [file join $::scratch fresh_mid_2304_rc]
    set lf  [file join $::scratch fresh_mid_2304.log]
    set er  [file join $::scratch fresh_mid_2304.err]
    file delete $out
    wfile $lf [join $lines \n]
    wfile $rc "set XSCHEM_LIBRARY_DEFS {$::XSCHEM_LIBRARY_DEFS}\nset library_registry_defs_only 1\nset XSCHEM_LIBRARY_PATH {}\nset no_recent_files 1\nset startup_quiz 0\nset autosave_backup 0\nset netlist_dir {$::netlist_dir}"
    set t {}
    foreach p {idx has at_of turn_of wl selnames nsel selw sel3 ended user_settings} { append t [list proc $p [info args $p] [info body $p]] \n }
    append t "user_settings ; set ::autosave_backup 0 ; set ::escape_deselects 0\n"
    append t "xschem zoom_full ; update idletasks\n"
    append t "set rc \[catch {replay_action_log [list $lf]} err\]\n"
    append t "update idletasks\n"
    append t "set f \[open [list $out] w\] ; puts \$f \[list raised \$rc end \[ended\]\] ; close \$f\n"
    append t "xschem set_modify 0\ncatch {xschem exit closewindow force}\nexit\n"
    wfile $pr $t
    catch {exec timeout 150 [info nameofexecutable] --nolog --rcfile $rc --script $pr $::TB >& $er}
    set r {raised nofile end {}}
    if {[file exists $out]} { set r [string trim [rbin $out]] }
    file delete $out $pr $rc $lf $er
    return $r
}
# The steps in the user's form here (the session), the lines the log gained, then those
# lines in a fresh xschem. Answers {the lines} {the session's end} {the fresh xschem's end}
# {it raised}.
proc two_processes {steps} {
    begin_case
    xschem log_action {# start of the steps}
    set n0 [logsize]
    uplevel #0 $steps
    update idletasks
    set sess [ended]
    xschem log_action {# end of the steps}
    set lines {}
    foreach l [loggained $n0] { if {[string index $l 0] ne {#}} { lappend lines $l } }
    tidy
    set fr [fresh_replay $lines]
    set fend {} ; set frc nofile
    catch { set fend [dict get $fr end] ; set frc [dict get $fr raised] }
    list $lines $sess $fend $frc
}
group L {
    if {[logfile] eq {}} {
        puts "skip: B3-2304-L1 B3-2304-L2 B3-2304-L3 B3-2304-L4 B3-2304-L5 B3-2304-L5-escape B3-2304-L6 the lines of the session log given again in a fresh xschem -- the log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
    } else {
        lassign [two_processes {held_out 0 0 ; other_button 4 0 ; let_go_away 0 0}] ll ls lf lrc
        check "B3-2304-L1 (the end as before) in two processes: a wheel notch in the middle of a held drag that is let go two grid steps away: the log holds the move's line once, after the notch's own line; the session ends with V1 there, and the lines given again in a fresh xschem end alike (what is selected, V1's place and turn, every wire)" \
            [list [llength [lsearch -all -glob $ll {xschem move_objects 40 20 *}]] [lindex $ls 1] [expr {$ls eq $lf}] $lrc] {1 {40 20} 1 0}
        lassign [two_processes {held_out 0 0 ; other_button 4 0 ; let_go_back 0 0}] ll ls lf lrc
        check "B3-2304-L2 in two processes: a wheel notch in the middle of a held drag that is let go at the press's place: the log holds no line of a move; the session ends with V1 where it was, alone selected, and the fresh xschem ends alike" \
            [list [llength [lsearch -all -glob $ll {xschem move_objects *}]] [lindex $ls 0] [lindex $ls 1] [expr {$ls eq $lf}] $lrc] {0 {V1 1 {}} {0 0} 1 0}
        lassign [two_processes {held_out 0 0 ; held_key 114 8 ; let_go_back 0 0}] ll ls lf lrc
        check "B3-2304-L3 in two processes: Alt-r in the middle of a held drag that is let go at the press's place: the log holds ONE line of a move, with no distance and the turn; the session ends with V1 turned in its place, and the fresh xschem ends alike" \
            [list [llength [lsearch -all -glob $ll {xschem move_objects 0 0 1 0 *}]] [lindex $ls 1] [lindex $ls 2] [expr {$ls eq $lf}] $lrc] {1 {0 0} {1 0} 1 0}
        lassign [two_processes {held_out 0 0 ; held_key 65535 ; motion 20 10 ; motion 0 0 ; release 0 0}] ll ls lf lrc
        check "B3-2304-L4 in two processes: the Delete key in the middle of a held drag, the button let go at the press's place: the log holds the key's line `xschem delete` once and no line of a move; the session ends with V1 deleted and the three wires there, and the fresh xschem ends alike" \
            [list [llength [lsearch -all -exact $ll {xschem delete}]] [llength [lsearch -all -glob $ll {xschem move_objects *}]] [lindex $ls 3] [llength [lindex $ls 4]] [expr {$ls eq $lf}] $lrc] {1 0 0 3 1 0}
        set ::INHAND -1
        lassign [two_processes {copy_out 0 0 ; key 74 257 ; copy_release 40 20 ; delkey ; enter ; set ::INHAND [in_hand]}] ll ls lf lrc
        check "B3-2304-L5 in two processes: a copy of V1 by Shift and a drag given up by a key, the button let go, the Delete key, the pointer out of the drawing area and back: the log holds the key's line `xschem delete` once and no line of a copy or a paste; the session ends with V1 deleted and nothing on the pointer, and the fresh xschem ends alike" \
            [list [llength [lsearch -all -exact $ll {xschem delete}]] [llength [lsearch -all -regexp $ll {^xschem (copy_objects|paste|merge)}]] $::INHAND [lindex $ls 3] [expr {$ls eq $lf}] $lrc] {1 0 0 0 1 0}
        set ::INHAND -1
        lassign [two_processes {copy_out 0 0 ; key 65307 257 ; copy_release 40 20 ; delkey ; enter ; set ::INHAND [in_hand]}] ll ls lf lrc
        check "B3-2304-L5-escape in two processes: the same with the copy given up by Escape: one line `xschem delete`, no line of a copy or a paste; the session ends with V1 deleted and nothing on the pointer, and the fresh xschem ends alike" \
            [list [llength [lsearch -all -exact $ll {xschem delete}]] [llength [lsearch -all -regexp $ll {^xschem (copy_objects|paste|merge)}]] $::INHAND [lindex $ls 3] [expr {$ls eq $lf}] $lrc] {1 0 0 0 1 0}
        lassign [two_processes {press 0 0 ; held_key 82 1 ; lassign $::LAST sx sy ; xschem callback .drw 5 $sx $sy 0 1 0 256 ; update idletasks}] ll ls lf lrc
        check "B3-2304-L6 in two processes: Shift-R at a press on V1 with no motion, Shift let go before the button: the log holds ONE line of a move, with no distance and the turn; the session ends with V1 turned in its place, and the fresh xschem ends alike" \
            [list [llength [lsearch -all -glob $ll {xschem move_objects 0 0 1 0 *}]] [lindex $ls 1] [lindex $ls 2] [expr {$ls eq $lf}] $lrc] {1 {0 0} {1 0} 1 0}
    }
}

door_lib_end
set ::escape_deselects $ESC0
finish
