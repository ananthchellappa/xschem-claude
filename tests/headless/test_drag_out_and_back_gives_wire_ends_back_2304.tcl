# test_drag_out_and_back_gives_wire_ends_back_2304.tcl -- issue 2304: a drag that ends where
# it began gives the wire ends back (doc/claude/issues/2304-*.md).
#
# The user's steps (the Cadence keys, fluid editing on): a device dragged out and back to
# where it was, the button released. The press takes the wires on the device's pins by an
# end (select_attached_nets(), src/select.c); a drag that moves gives them back when it
# ends, a drag that is given up gives them back too, and the drag that ended with no
# distance left them selected: the device AND the two wire ends were drawn selected, a
# move by its key after it took them for the user's own wires and left them selected WHOLE,
# and the Delete key then took the wires with the device. Now that end gives every wire the
# press changed the state it had (the zero-distance return of move_objects() END,
# src/move.c, through stretch_wait_given_up(), src/select.c).
#
#   D*  the gesture at its two doors (the Cadence drag, the other keys' stretch drag), with
#       fluid editing off, zoomed in so that the pointer never leaves the press's grid
#       point, and what is as before: Ctrl, Shift, the settings the binary starts with, a
#       device whose pins stand on pins, a click
#   E*  a wire drawn from the device's pin to a free end, a second wire at that pin
#   K*  one key further on: the Delete key, `u`, `U`, a move by its key, a second drag, `q`
#   U*  what the USER had selected stays: a wire selected whole, a wire held by ONE end,
#       a second device
#   X*  neighbouring states: one level down, the undo in memory
#   P*  what the window shows after the gesture (with a display): a fresh redraw's picture
#   M*  a drag that DID move ends as before: the sheet's saved text
#   L*  the session log (with --logdir): the session's lines given again in a fresh xschem
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R15-B-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name drag_out_and_back_2304
# the settings the binary starts with, read before the fixture sets the user's
foreach v {cadence_compat fluid_editing orthogonal_wiring autotrim_wires fluid_enforce_invariants
           intuitive_interface persistent_command enable_stretch infix_interface} {
    set STOCK($v) [expr {[info exists ::$v] ? [set ::$v] : {UNSET}}]
}
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]
source [file join [file dirname [info script]] door_in_hand_lib_2113.tcl]

# the places of the clicks are worked out from the zoom: the window's own size first
if {$GUI} {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}

set ESC0 [expr {[info exists ::escape_deselects] ? $::escape_deselects : 0}]
proc tidy {} { set ::escape_deselects $::ESC0 ; set ::enable_stretch 0 ; esc ; esc ; xschem unselect_all ; xschem set_modify 0 }
proc delkey {} { key 65535 }
# `user`: the Cadence keys with fluid editing (the fixture's settings); `other`: the other set
# of keys, whose plain drag takes the wires with `enable_stretch` on; `nofluid`: the user's
# settings with fluid editing off; `stock`: every setting as the binary starts with it
proc profile {p} {
    if {$p eq {other}}   { set ::cadence_compat 0 ; set ::enable_stretch 1 ; set ::infix_interface 0 }
    if {$p eq {nofluid}} { set ::fluid_editing 0 }
    if {$p eq {stock}}   { foreach {v x} [array get ::STOCK] { if {$x ne {UNSET}} { set ::$v $x } } }
    set ::escape_deselects 0
}
# everything that is selected: the count the status line shows (a wire held by an end counts
# and is not listed among the names), the names, and the WIRES of the selection, each by its
# coordinates, with the number of them that are selected whole
proc nsel {} { xschem get lastsel }
proc selw {} {
    set whole 0
    foreach e [xschem objects -selected] { if {[dict get $e type] eq {wire}} { incr whole } }
    set o {}
    foreach e [xschem selection] {
        lassign $e t i c id
        if {$t eq {wire}} { lappend o [join [xschem wire_coord $i] ,] }
    }
    list [lsort $o] $whole
}
proc sel3 {} { list [selnames] [nsel] [selw] }
# The gesture: the button pressed on a device at x y, the pointer taken out by two grid
# steps (20 10, then 40 20), back by the same two, the button released where it was
# pressed. `mod` is the modifier held (0 none, 1 Shift, 4 Ctrl). ::MID is what stands in
# the middle of the drag: a move or a copy is under way, and where the device is.
proc out_and_back {dev x y {mod 0}} {
    lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 6 $sx $sy 0 0 0 $mod
    xschem callback .drw 4 $sx $sy 0 1 0 $mod
    foreach {dx dy} {20 10 40 20} {
        lassign [scr [expr {$x + $dx}] [expr {$y + $dy}]] sx sy
        xschem callback .drw 6 $sx $sy 0 0 0 [expr {256 | $mod}]
    }
    set ::MID [list [under_way] [at_of $dev]]
    foreach {dx dy} {20 10 0 0} {
        lassign [scr [expr {$x + $dx}] [expr {$y + $dy}]] sx sy
        xschem callback .drw 6 $sx $sy 0 0 0 [expr {256 | $mod}]
    }
    set ::LAST [list $sx $sy]
    xschem callback .drw 5 $sx $sy 0 1 0 [expr {256 | $mod}]
    update idletasks
}
# a drag that moves: pressed at x y, released 40 right and 20 down
proc drag_away {x y} { press $x $y ; motion [expr {$x + 20}] [expr {$y + 10}] ; motion [expr {$x + 40}] [expr {$y + 20}] ; release [expr {$x + 40}] [expr {$y + 20}] }
# a click with Shift held (it adds to what is selected)
proc shift_click {x y} {
    lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 6 $sx $sy 0 0 0 1 ; xschem callback .drw 4 $sx $sy 0 1 0 1
    xschem callback .drw 5 $sx $sy 0 1 0 257 ; update idletasks
}
# the move by its key (the Cadence `m`: what is selected hangs on the pointer with the wires
# on its pins) and a click 100 right and 60 down of V1's place
proc m_and_click {} { hover 0 0 ; key 109 ; set ::BEGAN [under_way] ; hover 40 20 ; hover 100 60 ; clickat 100 60 ; hover 140 80 }

# ---------------------------------------------------------------- D: the gesture at its doors
group D {
    foreach {tag words mid} {
        user    {the Cadence keys, fluid editing on (the user's settings)} {1 {40 20}}
        other   {the other set of keys with `enable_stretch` on, fluid editing on: its plain drag is the stretch drag} {1 {40 20}}
        nofluid {the user's settings with fluid editing off} {1 {0 0}}
    } {
        begin_case ; profile $tag
        set w0 [wl]
        out_and_back V1 0 0
        check "B2304-D1-$tag ($words) V1 dragged out by two grid steps and back to where it was, the button released: in the middle of the drag a move is under way (and V1 is where the row names it); after the release V1 ALONE is selected (one thing: the two wire ends the press took on V1's pins are given back), V1 is where it was, the three wires are as loaded, the window's selection bit is up" \
            [list $::MID [selnames] [nsel] [selw] [at_of V1] [expr {[wl] eq $w0}] [bit 8]] [list $mid V1 1 {{} 0} {0 0} 1 1]
        tidy
    }
    # the pointer never leaves the press's grid point: no step of the drag is made at all
    begin_case
    set w0 [wl]
    xschem zoom_box -150 -150 150 150 ; update idletasks
    press 0 0 ; motion 4 3
    set mid [list [under_way] [expr {[xschem get mousex_snap] == 0 && [xschem get mousey_snap] == 0}]]
    motion 0 0 ; release 0 0
    check "B2304-D2 (the user's settings, zoomed in) V1 pressed, the pointer moved 4 right and 3 down (still nearest V1's own grid point: a move is under way, the pointer's grid point is the press's) and back, the button released: V1 alone is selected, the wires as loaded" \
        [list $mid [selnames] [nsel] [selw] [at_of V1] [expr {[wl] eq $w0}]] {{1 1} V1 1 {{} 0} {0 0} 1}
    tidy
    # what is as before
    foreach {tag words prof mod} {
        ctrl  {the user's settings, Ctrl held: the drag that leaves the wires where they are} user 4
        shift {the user's settings, Shift held: the drag that copies} user 1
        stock {the settings the binary starts with} stock 0
    } {
        begin_case ; profile $prof
        set w0 [wl]
        out_and_back V1 0 0 $mod
        check "B2304-D3-$tag (as before; $words) V1 dragged out and back: V1 alone is selected, where it was, twelve devices, the three wires as loaded" \
            [list [lindex $::MID 0] [selnames] [nsel] [selw] [at_of V1] [xschem get instances] [expr {[wl] eq $w0}]] {1 V1 1 {{} 0} {0 0} 12 1}
        tidy
    }
    begin_case
    set w0 [wl]
    out_and_back RD 350 0
    check "B2304-D4 (as before) RD, whose two pins stand on the pins of two labels, dragged out and back: RD alone is selected, where it was, and no wire is left on the sheet that was not there (the short wires of the start are gone)" \
        [list $::MID [selnames] [nsel] [selw] [at_of RD] [expr {[wl] eq $w0}]] {{1 {390 20}} RD 1 {{} 0} {350 0} 1}
    tidy
    begin_case
    clickat 0 0
    check "B2304-D5 (as before) a click on V1, no motion: V1 alone is selected" [sel3] {V1 1 {{} 0}}
    tidy
}

# ------------------------------------------- E: a wire from the pin to a free end, a second wire there
group E {
    begin_case
    xschem wire 0 -30 60 -30
    xschem unselect_all
    set w0 [wl]
    out_and_back V1 0 0
    check "B2304-E1 a wire drawn from V1's upper pin to a free end 60 to its right (four wires on the sheet, the drawn one among them; the wire to the label stands at that pin too), V1 dragged out and back: the four wires are as before the drag and V1 alone is selected (no end of the three wires at V1's pins is left selected)" \
        [list [llength $w0] [expr {[lsearch -exact $w0 {0,-30,60,-30}] >= 0}] [lindex $::MID 0] [selnames] [nsel] [selw] [expr {[wl] eq $w0}]] {4 1 1 V1 1 {{} 0} 1}
    delkey
    check "B2304-E2 ...the Delete key then: V1 is deleted, the four wires are all there" \
        [list [has V1] [xschem get instances] [expr {[wl] eq $w0}]] {0 11 1}
    tidy
}

# ---------------------------------------------------------------- K: one key further on
group K {
    # the Delete key right after the release, nothing between; `u`; `U`
    begin_case
    set w0 [wl]
    out_and_back V1 0 0
    delkey
    set k1 [list [has V1] [xschem get instances] [expr {[wl] eq $w0}]]
    ukey
    set k2 [list [has V1] [xschem get instances] [expr {[wl] eq $w0}]]
    Ukey
    check "B2304-K1 V1 dragged out and back, the Delete key right after the release: V1 is deleted and the three wires are all there; `u`: V1 is back; `U`: V1 is deleted again, the wires as loaded each time" \
        [list $k1 $k2 [list [has V1] [xschem get instances] [expr {[wl] eq $w0}]]] {{0 11 1} {1 12 1} {0 11 1}}
    tidy
    # a move by its key after it: the same sheet and the same selection as that move after a click
    begin_case
    clickat 0 0
    m_and_click
    set ref [list $::BEGAN [at_of V1] [sel3] [wl]]
    tidy
    begin_case
    out_and_back V1 0 0
    m_and_click
    check "B2304-K2 V1 dragged out and back, then `m` and a click 100 right and 60 down: V1 went there with its wires and V1 ALONE is selected after it, the sheet and the selection being those of the same `m` after a plain click on V1 (before, the move took the two wire ends for the user's own wires and left the two wires selected whole)" \
        [list [list $::BEGAN [at_of V1] [sel3]] [expr {[list $::BEGAN [at_of V1] [sel3] [wl]] eq $ref}]] {{1 {100 60} {V1 1 {{} 0}}} 1}
    tidy
    begin_case
    clickat 0 0
    m_and_click
    delkey
    set ref [list [has V1] [wl]]
    tidy
    begin_case
    out_and_back V1 0 0
    m_and_click
    delkey
    check "B2304-K3 the same, the Delete key right after the move's click: V1 is deleted and every wire the move left is there (five wires, as after the same steps begun by a plain click; before, the key deleted two wires with V1)" \
        [list [has V1] [llength [wl]] [expr {[list [has V1] [wl]] eq $ref}]] {0 5 1}
    tidy
    # a second drag after it
    begin_case
    clickat 0 0
    drag_away 0 0
    set ref [list [at_of V1] [sel3] [wl]]
    tidy
    begin_case
    out_and_back V1 0 0
    drag_away 0 0
    check "B2304-K4 V1 dragged out and back, then dragged 40 right and 20 down: V1 went there with its wires and V1 alone is selected, as after the same drag of a V1 selected by a click (before, the two wires were left selected whole)" \
        [list [at_of V1] [sel3] [expr {[list [at_of V1] [sel3] [wl]] eq $ref}]] {{40 20} {V1 1 {{} 0}} 1}
    delkey
    check "B2304-K5 ...the Delete key then: V1 is deleted and the five wires of that drag are all there" \
        [list [has V1] [llength [wl]] [expr {[wl] eq [lindex $ref 2]}]] {0 5 1}
    tidy
    # an edit, the gesture, `u`: the edit is taken back and V1 alone is selected
    begin_case
    set w0 [wl]
    edit
    out_and_back V1 0 0
    ukey
    set k6 [list [expr {[wl] eq $w0}] [sel3]]
    Ukey
    check "B2304-K6 a wire drawn far from everything, V1 dragged out and back, `u`: the drag made no step, so the drawn wire is taken back, and V1 ALONE is selected (before, V1 and its two wires, whole); `U`: the drawn wire is there again, V1 still selected alone" \
        [list $k6 [list [expr {[lsearch -exact [wl] {2000,2000,2100,2000}] >= 0}] [sel3]]] {{1 {V1 1 {{} 0}}} {1 {V1 1 {{} 0}}}}
    tidy
    begin_case
    set w0 [wl]
    edit
    out_and_back V1 0 0
    ukey
    delkey
    check "B2304-K7 the same up to the `u`, then the Delete key right after it: V1 is deleted, the three wires of the bench are all there (before, the key took V1's two wires too)" \
        [list [has V1] [expr {[wl] eq $w0}]] {0 1}
    tidy
    # the key `q`: the form asked is the device's
    if {!$GUI} {
        puts "skip: B2304-K8 the key `q` after the drag out and back -- with no display the key asks no form; the row runs on a display"
    } else {
        begin_case
        out_and_back V1 0 0
        set ::FORMS {}
        foreach p {text_line edit_prop edit_vi_prop} {
            rename ::$p ::${p}_real_2304
            proc ::$p {args} "lappend ::FORMS $p ; set ::tctx::rcode {} ; return {}"
        }
        set rc [catch { key 113 } e]
        foreach p {text_line edit_prop edit_vi_prop} { rename ::$p {} ; rename ::${p}_real_2304 ::$p }
        check "B2304-K8 V1 dragged out and back, the key `q` (the forms are stood in for and left with nothing changed): ONE form is asked, the device's own (`edit_prop`), none of a wire; V1 alone is selected after it" \
            [list $rc $::FORMS [sel3]] {0 edit_prop {V1 1 {{} 0}}}
        tidy
    }
    # a second gesture of ANOTHER kind on ANOTHER device: R1, which is not selected, dragged
    # away. That drag gives back, when it ends, what was selected before its press; the
    # reference is the same drag after a plain click on V1.
    begin_case
    clickat 0 0
    drag_away 200 0
    set ref [list [at_of R1] [sel3] [wl]]
    delkey
    set refd [list [has V1] [has R1] [wl]]
    tidy
    begin_case
    out_and_back V1 0 0
    drag_away 200 0
    set got [list [at_of R1] [sel3] [wl]]
    check "B2304-K9 V1 dragged out and back, then ANOTHER device, R1 (not selected), dragged 40 right and 20 down: R1 went there, and what that drag gives back when it ends is V1 ALONE, the sheet and the selection being those of the same drag after a plain click on V1 (before, V1 and its two wires, whole, were left selected)" \
        [list [at_of R1] [sel3] [expr {$got eq $ref}]] {{240 20} {V1 1 {{} 0}} 1}
    delkey
    check "B2304-K10 ...the Delete key then: V1 is deleted, R1 and every wire are there, as after the same steps begun by a plain click (before, the key took V1's two wires too)" \
        [list [has V1] [has R1] [expr {[list [has V1] [has R1] [wl]] eq $refd}]] {0 1 1}
    tidy
}

# ---------------------------------------------------------------- T: a transistor
# the bench has none: one is placed in memory with a wire on its gate, its drain and its
# source (the body pin has none)
group T {
    begin_case
    xschem instance devices/nmos4 800 300 0 0 {name=M1 model=nmos w=1 l=1}
    xschem wire 700 300 780 300 ; xschem wire 820 200 820 270 ; xschem wire 820 330 820 400
    xschem unselect_all ; xschem zoom_full ; update idletasks
    set w0 [wl]
    out_and_back M1 800 300
    check "B2304-T1 a transistor (devices/nmos4, M1) placed with a wire on its gate, its drain and its source (six wires on the sheet), dragged out and back: in the middle a move is under way; after the release M1 ALONE is selected (one thing; before, M1 and three wire ends), where it was, the six wires as before the drag" \
        [list [llength $w0] [lindex $::MID 0] [selnames] [nsel] [selw] [at_of M1] [expr {[wl] eq $w0}]] {6 1 M1 1 {{} 0} {800 300} 1}
    delkey
    check "B2304-T2 ...the Delete key then: M1 is deleted and the six wires are all there" \
        [list [has M1] [expr {[wl] eq $w0}]] {0 1}
    tidy
}

# ---------------------------------------------------------------- U: what the user had selected
# a wire the user holds by ONE end before the drag: with `enable_stretch` on, a rectangle
# round the far end of the wire above R1 (it takes the label there too), then R1 itself
proc held_far {} {
    set ::enable_stretch 1
    press 170 -130 ; motion 185 -115 ; motion 230 -85 ; release 230 -85
    set ::enable_stretch 0
    xschem select instance R1 ; hover 210 10
}
group U {
    begin_case
    clickat 200 -60
    shift_click 0 0
    set pre [sel3]
    out_and_back V1 0 0
    check "B2304-U1 the wire above R1 clicked (selected whole), Shift and a click on V1 (two things), V1 dragged out and back: what is selected is what was before the drag, V1 and that wire, whole (the ends of V1's own two wires are given back; before, four things)" \
        [list $pre [sel3] [expr {[sel3] eq $pre}]] {{{V1 wire:} 2 {200,-100,200,-30 1}} {{V1 wire:} 2 {200,-100,200,-30 1}} 1}
    delkey
    check "B2304-U2 ...the Delete key then: V1 and the wire above R1 are deleted, V1's own two wires are there" \
        [list [has V1] [wl]] {0 {0,-100,0,-30 0,30,0,100}}
    tidy
    begin_case
    held_far
    set pre [sel3]
    out_and_back R1 200 0
    check "B2304-U3 the far END of the wire above R1 taken by a rectangle with `enable_stretch` on (the label there with it), and R1 (three things; the wire is held by one end, not whole), R1 dragged out and back: the wire is held by that one end again (before, it was left selected WHOLE)" \
        [list $pre [lindex $::MID 0] [sel3]] {{{R1 l3} 3 {200,-100,200,-30 0}} 1 {{R1 l3} 3 {200,-100,200,-30 0}}}
    tidy
    begin_case
    set w0 [wl]
    held_far
    out_and_back R1 200 0
    delkey
    check "B2304-U4 the same, the Delete key right after the release: R1 and the label are deleted and the wire, held by one end only, is still there with the other two (before, the key deleted the wire too)" \
        [list [has R1] [has l3] [expr {[wl] eq $w0}]] {0 0 1}
    tidy
    begin_case
    set w0 [wl]
    clickat 350 0
    shift_click 0 0
    set pre [sel3]
    out_and_back V1 0 0
    check "B2304-U5 RD clicked, Shift and a click on V1 (two devices), V1 dragged out and back: the two devices are selected and no wire, both where they were, the wires as loaded" \
        [list $pre [sel3] [at_of V1] [at_of RD] [expr {[wl] eq $w0}]] {{{RD V1} 2 {{} 0}} {{RD V1} 2 {{} 0}} {0 0} {350 0} 1}
    tidy
}

# ---------------------------------------------------------------- X: neighbouring states
group X {
    begin_case
    down x1
    xschem zoom_full ; update idletasks
    set w0 [wl]
    out_and_back R1 100 0
    check "B2304-X1 one level down, in the block (R1 with a wire on each pin): R1 dragged out and back: R1 alone is selected, where it was, the two wires as drawn" \
        [list [at] [llength $w0] [lindex $::MID 0] [selnames] [nsel] [selw] [at_of R1] [expr {[wl] eq $w0}]] {{1 blk.sch} 2 1 R1 1 {{} 0} {100 0} 1}
    tidy
    begin_case
    set w0 [wl]
    catch {xschem undo_type memory}
    out_and_back V1 0 0
    set x2 [list [selnames] [nsel] [selw] [at_of V1] [expr {[wl] eq $w0}]]
    delkey ; ukey
    check "B2304-X2 the undo kept in memory: V1 dragged out and back: V1 alone is selected, the wires as loaded; the Delete key and `u`: V1 is back, the wires as loaded" \
        [list $x2 [has V1] [expr {[wl] eq $w0}]] {{V1 1 {{} 0} {0 0} 1} 1 1}
    tidy
    catch {xschem undo_type disk}
}

# ---------------------------------------------------------------- P: what the window shows
if {!$GUI} {
    puts "skip: B2304-P1 B2304-P2 B2304-P3 -- the pixels of the window need a display; the rows run on the display arm"
} else {
    group P {
        proc snapw {slot} { update ; after 40 ; update ; xschem window_snapshot take $slot }
        proc ndiff {a b} { lindex [xschem window_snapshot diff $a $b] 0 }
        # Slots: 0 nothing selected; 1 V1 selected by a click; 2 the window as the gesture
        # leaves it; 3 a fresh redraw of that. The pointer rests on the same free place each time.
        proc pcase {prof view gesture} {
            begin_case ; profile $prof ; uplevel #0 $view ; hover 120 60 ; snapw 0
            clickat 0 0 ; hover 120 60 ; xschem redraw ; snapw 1
            tidy
            begin_case ; profile $prof ; uplevel #0 $view
            uplevel #0 $gesture ; hover 120 60 ; snapw 2
            xschem redraw ; snapw 3
            tidy
            list [ndiff 2 3] [ndiff 1 3] [expr {[ndiff 0 1] > 0}]
        }
        check "B2304-P1 (the user's settings) the window after V1 is dragged out and back, the pointer moved off it: the picture is the one a fresh redraw gives (no pixel differs), that redraw is the picture of V1 selected by a click (no wire end is drawn selected), and V1 selected is another picture than nothing selected" \
            [pcase user {} {out_and_back V1 0 0}] {0 0 1}
        check "B2304-P2 (the user's settings, zoomed in) the same after the pointer went 4 right and 3 down and back with the button held, where no step of the drag is made: the picture is a fresh redraw's and that of V1 selected by a click" \
            [pcase user {xschem zoom_box -150 -150 150 150 ; update idletasks} {press 0 0 ; motion 4 3 ; motion 0 0 ; release 0 0}] {0 0 1}
        check "B2304-P3 (fluid editing off) the same after V1 is dragged out and back: the picture is a fresh redraw's and that of V1 selected by a click" \
            [pcase nofluid {} {out_and_back V1 0 0}] {0 0 1}
        catch {xschem window_snapshot free}
    }
}

# ---------------------------------------------------------------- M: a drag that DID move
# the lines of the saved sheet that the drag can change: the wires, and V1's own line
proc moved_text {} {
    set f [file join $::scratch moved_2304.sch]
    xschem saveas $f schematic
    set o {}
    foreach l [split [rbin $f] \n] {
        if {[string match {N *} $l] || [string match {*name=V1 *} $l]} { lappend o $l }
    }
    file delete $f
    return $o
}
group M {
    foreach {tag words want} {
        user    {the user's settings}
            {{N 40 -100 40 -10 {lab=IN}} {N 40 50 40 100 {lab=0}} {N 200 -100 200 -30 {lab=IN}} {N 0 -100 40 -100 {lab=IN}} {N 0 100 40 100 {lab=0}} {C {devices/vsource} 40 20 0 0 {name=V1 value=1}}}
        nofluid {the user's settings with fluid editing off}
            {{N 0 -10 40 -10 {lab=IN}} {N 0 50 40 50 {lab=0}} {N 200 -100 200 -30 {lab=IN}} {N 0 -100 0 -10 {lab=IN}} {N 0 50 0 100 {lab=0}} {C {devices/vsource} 40 20 0 0 {name=V1 value=1}}}
        stock   {the settings the binary starts with}
            {{N 0 -100 0 -30 {lab=IN}} {N 0 30 0 100 {lab=0}} {N 200 -100 200 -30 {lab=IN}} {C {devices/vsource} 40 20 0 0 {name=V1 value=1}}}
    } {
        begin_case ; profile $tag
        drag_away 0 0
        set aft [list [at_of V1] [sel3]]
        set txt [moved_text]
        check "B2304-M1-$tag (as before; $words) V1 dragged 40 right and 20 down and released there: V1 is there, nothing is selected (the drag gives back what was selected before its press), and the saved sheet holds, line for line, the wires and the V1 of the code before this issue" \
            [list $aft $txt] [list {{40 20} {{} 0 {{} 0}}} [lrange $want 0 end]]
        tidy
    }
}

# ---------------------------------------------------------------- L: the session log
# the end of a session as a designer has it: what is selected, where V1 is, the wires
proc ended {} { list [sel3] [at_of V1] [has V1] [wl] }
# A fresh xschem on the bench as saved (its file on the start line), the user's settings,
# the lines given through replay_action_log, its end written to a file.
proc fresh_replay {lines} {
    set out [file join $::scratch fresh_2304.out]
    set pr  [file join $::scratch fresh_2304.tcl]
    set rc  [file join $::scratch fresh_2304_rc]
    set lf  [file join $::scratch fresh_2304.log]
    set er  [file join $::scratch fresh_2304.err]
    file delete $out
    wfile $lf [join $lines \n]
    wfile $rc "set XSCHEM_LIBRARY_DEFS {$::XSCHEM_LIBRARY_DEFS}\nset library_registry_defs_only 1\nset XSCHEM_LIBRARY_PATH {}\nset no_recent_files 1\nset startup_quiz 0\nset autosave_backup 0\nset netlist_dir {$::netlist_dir}"
    set t {}
    foreach p {idx has at_of wl selnames nsel selw sel3 ended user_settings} { append t [list proc $p [info args $p] [info body $p]] \n }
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
    foreach l [loggained $n0] { if {$l ne {# end of the steps}} { lappend lines $l } }
    tidy
    set fr [fresh_replay $lines]
    set fend {} ; set frc nofile
    catch { set fend [dict get $fr end] ; set frc [dict get $fr raised] }
    list $lines $sess $fend $frc
}
group L {
    if {[logfile] eq {}} {
        puts "skip: B2304-L1 B2304-L2 B2304-L3 the lines of the session log given again in a fresh xschem -- the log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
    } else {
        lassign [two_processes {out_and_back V1 0 0}] ll ls lf lrc
        check "B2304-L1 in two processes: V1 dragged out and back: the log gains ONE line, the press's `xschem select_at` (the drag that came to nothing has none and needs none); the session ends with V1 alone selected, and the line given again in a fresh xschem ends alike (the lines: $ll)" \
            [list [llength $ll] [string match {xschem select_at *} [lindex $ll 0]] [lindex $ls 0] [expr {$ls eq $lf}] $lrc] {1 1 {V1 1 {{} 0}} 1 0}
        lassign [two_processes {out_and_back V1 0 0 ; m_and_click}] ll ls lf lrc
        check "B2304-L2 in two processes: V1 dragged out and back, `m` and a click 100 right and 60 down: the session ends with V1 there, alone selected, and the log's lines given again in a fresh xschem end alike, the wires and the selection included (the lines: $ll)" \
            [list [lindex $ls 0] [lindex $ls 1] [expr {$ls eq $lf}] $lrc] {{V1 1 {{} 0}} {100 60} 1 0}
        lassign [two_processes {out_and_back V1 0 0 ; delkey}] ll ls lf lrc
        check "B2304-L3 in two processes: V1 dragged out and back, the Delete key: the log holds the key's line `xschem delete` once; the session ends with V1 deleted and the three wires there, and the fresh xschem ends alike (the lines: $ll)" \
            [list [llength [lsearch -all -exact $ll {xschem delete}]] [lindex $ls 2] [llength [lindex $ls 3]] [expr {$ls eq $lf}] $lrc] {1 0 3 1 0}
    }
}

door_lib_end
set ::escape_deselects $ESC0
finish
