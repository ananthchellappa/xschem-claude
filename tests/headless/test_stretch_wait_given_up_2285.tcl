# test_stretch_wait_given_up_2285.tcl -- issue 2285: where a stretch move that waits for its
# click is given up, everything its door raised goes down, and what the user had selected
# stays selected and live (doc/claude/issues/2285-*.md; the root of issue 2262, its Open 1).
#
# The user's steps: V1 clicked, Ctrl-m (the stretch move that waits for its click: the two
# wires on V1's pins are taken by an end), Escape. V1 AND the two wire ends stayed selected,
# the engine's two marks of a move with wires stayed up, and the Delete key did nothing. A
# plain move after it took the wires; a copy by its key after the door of the move that
# inserts wires was put down WIRED to its source; a block cut and pasted was wired where it
# was cut. Now the give-up takes the wire ends out of the selection and both marks down
# (stretch_wait_given_up(), src/select.c), and Escape leaves the selection live
# (selection_stays_live(), src/callback.c).
#
#   O*  the four things a wait that was given up left: the wire ends, the stretch mark, the
#       twin mark (a copy or a move by its key is not wired), the dead Delete key
#   W*  the other ways a wait ends: `u`, the same door again, another door, a drawing key
#       (the stock settings), `xschem unselect_all`; W2: a key that begins its move at once
#       while a move waits, plain or stretch
#   B*  Escape keeps the selection live: a device clicked, Escape, the Delete key; Escape in
#       the middle of a selection rectangle; both sets of keys, `escape_deselects` off and on
#   C*  a block cut from this sheet and pasted after a wait that was given up
#   U*  what the USER had selected stays: a wire selected with the device by a rectangle;
#       U2: a wire held by ONE end before the door is held by that end again
#   Z*  Ctrl-Shift-F after Escape zooms to what is selected (the third door that asks whether
#       the selection is live; the Delete key and the menu's `Delete selection` are in B)
#   T*  lines typed with no event between them: `xschem unselect_all` under a wait of the
#       move that inserts wires gives the wait up, so the typed move after it inserts none
#   X*  neighbouring states: `u` and `U` after the Delete key, one level down, fluid editing
#       off, the undo in memory
#   N*  what is as before: a stretch move carried through, a wait given up and asked again,
#       an Escape where no stretch door was asked
#   L*  the session log (with --logdir): the session's lines given again leave its sheet
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R14-E-fix.md, `## Part 2`.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name stretch_wait_given_up_2285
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
proc tidy {} { set ::escape_deselects $::ESC0 ; esc ; esc ; xschem unselect_all ; xschem set_modify 0 }
proc delkey {} { key 65535 }
# `user`: the Cadence keys (the fixture's settings); `other`: the other set of keys with
# `infix_interface` off; `stock`: every setting as the binary starts with it; `stock0`: the
# same with `infix_interface` off (the stretch doors wait for their click)
proc profile {p} {
    if {$p eq {other}} { set ::cadence_compat 0 ; set ::enable_stretch 0 ; set ::infix_interface 0 }
    if {$p eq {stock} || $p eq {stock0}} { foreach {v x} [array get ::STOCK] { if {$x ne {UNSET}} { set ::$v $x } } }
    if {$p eq {stock0}} { set ::infix_interface 0 }
    set ::escape_deselects 0
}
# everything that is selected: the count the status line shows (a wire held by an end counts
# and is not listed), and the names
proc nsel {} { xschem get lastsel }
proc selwires {} { set n 0 ; foreach e [xschem objects -selected] { if {[dict get $e type] eq {wire}} { incr n } } ; return $n }
proc waits {} { bit 65536 }
# the doors of a stretch move that wait for their click (with `infix_interface` off)
set DOORS {
    Ctrl-m        {key 109 4}
    Ctrl-Shift-M  {key 77 5}
    Alt-m         {key 109 8}
    menu-stretch  {xschem move_objects stretch ; update idletasks}
    menu-kissing  {xschem move_objects kissing ; update idletasks}
}
set DOORWORD {
    Ctrl-m {Ctrl-m} Ctrl-Shift-M {Ctrl-Shift-M} Alt-m {Alt-m}
    menu-stretch {Edit > `Move objects stretching attached wires`}
    menu-kissing {Edit > `Move objects adding wires to connected pins`}
}

# ---------------------------------------------------------------- O: what the wait left
group O {
    foreach prof {user other} {
        # the wire ends
        foreach {door steps} $DOORS {
            if {$door in {Alt-m menu-kissing}} { continue }
            begin_case
            profile $prof
            set w0 [wl]
            clickat 0 0
            eval $steps
            set waited [list [waits] [selnames] [nsel]]
            esc
            check "O1-$prof-$door ($prof keys) V1 clicked, [dict get $DOORWORD $door] (the stretch move waits for its click: V1 and the two wire ends on its pins are selected, three things), Escape: the wait is over, V1 ALONE is selected (one thing; the two wire ends the door took are out), the window's selection bit is up" \
                [list $waited [waits] [selnames] [nsel] [bit 8]] {{1 V1 3} 0 V1 1 1}
            # one key further: the move that leaves the wires where they are takes V1 alone
            hover 0 0
            if {$prof eq {user}} { key 77 1 } else { key 109 }
            set began [under_way]
            hover 40 20 ; hover 100 60 ; clickat 100 60 ; hover 140 80 ; esc
            check "O1-$prof-$door.2 then the move that leaves the wires where they are ([expr {$prof eq {user} ? {Shift-M} : {the key m}}]) and a click 100 right and 60 down: V1 went ALONE; the three wires of the bench are as loaded (the wire ends did not go with it)" \
                [list $began [at_of V1] [expr {[wl] eq $w0}]] {1 {100 60} 1}
            tidy
        }
        # the Delete key right after the Escape
        begin_case
        profile $prof
        set w0 [wl]
        clickat 0 0
        key 109 4
        esc
        delkey
        check "O4-$prof ($prof keys) V1 clicked, Ctrl-m, Escape, the Delete key: V1 is deleted (it was shown selected); the three wires are all there" \
            [list [has V1] [xschem get instances] [expr {[wl] eq $w0}]] {0 11 1}
        tidy
    }
    # a move under way, Escape, Escape, Delete
    begin_case
    clickat 0 0
    key 109
    set began [under_way]
    hover 20 10 ; hover 40 30
    esc ; esc
    set sel [list [selnames] [nsel]]
    delkey
    check "O4-move (the Cadence keys) V1 clicked, `m` (V1 hangs on the pointer), Escape (the move is given up), Escape again, the Delete key: V1, still shown selected, is deleted" \
        [list $began $sel [has V1] [xschem get instances]] {1 {V1 1} 0 11}
    tidy
    # the stretch mark: the door twice, then carried through
    foreach prof {user other} {
        begin_case
        profile $prof
        clickat 0 0
        key 109 4 ; key 109 4
        set waited [list [waits] [selnames] [nsel]]
        clickat 0 0 ; hover -50 0 ; clickat -100 0
        check "O2-$prof ($prof keys) V1 clicked, Ctrl-m TWICE (it waits: three things selected, as after the key once), a click on V1 and a click 100 to the left: V1 went with its two wires, and V1 ALONE is selected after it (the two wires are not left selected whole)" \
            [list $waited [at_of V1] [lsearch -all -inline -glob [wl] {0,*}] [selnames] [selwires] [nsel]] {{1 V1 3} {-100 0} {} V1 0 1}
        tidy
    }
}

# THE TWIN MARK (xctx->connect_by_kissing). A copy or a move begun by its KEY after a door of
# the move that inserts wires waited and was given up, with the device still selected and no
# click between: it is what the same key does with no door before it.
proc next_after {dev at prelude next} {
    clickat {*}$at
    set waited -
    if {$prelude ne {}} { eval $prelude ; set waited [waits] ; esc }
    set kept [selnames]
    hover [expr {[lindex $at 0] + 10}] 10
    eval $next
    if {![under_way]} { clickat {*}$at }
    hover 420 150 ; hover 450 200 ; clickat 450 200 ; hover 600 250 ; esc ; hover 620 260
    return [list $waited $kept [xschem get instances] [wl]]
}
group O3 {
    foreach prof {user stock0} {
        foreach {dev at} {RD {350 0} R1 {200 0}} {
            foreach {nn next} {c {key 99} Shift-M {key 77 1} m {key 109}} {
                begin_case ; profile $prof
                set ref [next_after $dev $at {} $next]
                tidy
                foreach {door steps} $DOORS {
                    begin_case ; profile $prof
                    set got [next_after $dev $at $steps $next]
                    check "O3-$prof-$dev-$nn-$door ($prof settings) $dev clicked, [dict get $DOORWORD $door] (it waits), Escape ($dev is still selected), then the key `$nn` and a click at 450 200, Escape: the devices and the wires are those of the same key with no door before it ([lindex $ref 2] devices, [llength [lindex $ref 3]] wires): no wire is drawn from what moved to where it was" \
                        [list [lindex $got 0] [lindex $got 1] [lindex $got 2] [expr {[lindex $got 3] eq [lindex $ref 3]}]] [list 1 $dev [lindex $ref 2] 1]
                    tidy
                }
            }
        }
    }
}

# ---------------------------------------------------------------- W: the other ways out
group W {
    # `u` gives the wait up as Escape does
    begin_case
    set w0 [wl]
    clickat 0 0
    key 109 4
    ukey
    set sel [list [waits] [selnames] [nsel] [expr {[wl] eq $w0}]]
    delkey
    check "W-u V1 clicked, Ctrl-m, the key `u`: the wait is over, V1 alone is selected, nothing of the sheet is taken back; the Delete key then deletes V1" \
        [list $sel [has V1]] {{0 V1 1 1} 0}
    tidy
    # another door of a move while the first waits: the door asked last is the move that begins
    begin_case
    set w0 [wl]
    clickat 350 0
    key 77 5
    set waited [waits]
    hover 360 10
    key 77 1
    set began [under_way]
    hover 420 150 ; hover 450 200 ; clickat 450 200 ; hover 600 250 ; esc
    check "W-door (the Cadence keys) RD clicked, Ctrl-Shift-M (it waits), then Shift-M at once (the move that leaves the wires where they are) and a click at 450 200: RD went alone, no wire was drawn (the three wires are as loaded)" \
        [list $waited $began [expr {[at_of RD] ne {350 0}}] [expr {[wl] eq $w0}]] {1 1 1 1}
    tidy
    begin_case
    set w0 [wl]
    clickat 350 0
    key 77 5
    hover 360 10
    key 99
    hover 420 150 ; hover 450 200 ; clickat 450 200 ; hover 600 250 ; esc
    check "W-copy (the Cadence keys) RD clicked, Ctrl-Shift-M (it waits), then `c` at once and a click at 450 200: the copy is put down with no wire to RD (13 devices, the three wires as loaded)" \
        [list [xschem get instances] [expr {[wl] eq $w0}]] {13 1}
    tidy
    # the drawing key of the stock settings: the wait goes off at the key (issue 2259), and
    # what its door raised goes with it
    foreach {door steps} {menu-kissing {xschem move_objects kissing ; update idletasks} menu-stretch {xschem move_objects stretch ; update idletasks}} {
        foreach {tag with} {ref 0 door 1} {
            begin_case ; profile stock
            clickat 350 0
            set waited -
            if {$with} { eval $steps ; set waited [waits] }
            hover 600 -300 ; key 114 ; hover 650 -250 ; clickat 650 -250 ; hover 660 -240
            set mid [list [waits] [selnames] [nsel]]
            hover 360 10
            key 109
            if {![under_way]} { clickat 350 0 }
            hover 420 150 ; hover 450 200 ; clickat 450 200 ; hover 600 250 ; esc ; hover 620 260
            set F($tag) [list $mid [xschem get instances] [wl]]
            set FW($tag) $waited
            tidy
        }
        check "W-draw-$door (the stock settings) RD clicked, [dict get $DOORWORD $door] (it waits), the key `r` and a click (the rectangle is drawn, the wait went off at the key), then `m` and a click at 450 200: RD alone was selected after the rectangle, and the sheet is that of the same steps without the menu's entry ([llength [lindex $F(ref) 2]] wires)" \
            [list $FW(door) [lindex $F(door) 0] [expr {[lrange $F(door) 1 2] eq [lrange $F(ref) 1 2]}]] [list 1 {0 RD 1} 1]
    }
    # THE WATCH (stretch_wait_watch(), at the entry of callback()): a wait that ends by a way
    # that is no door of the rule. The selection let go by a script while the door waits and
    # RD selected again by a script (no click on a device, which takes the twin mark down by
    # itself), then a copy by its key
    begin_case
    set w0 [wl]
    clickat 350 0
    key 77 5
    set waited [waits]
    xschem unselect_all ; update idletasks
    xschem select instance [idx RD] ; update idletasks
    set mid [list [waits] [selnames]]
    hover 360 10
    key 99
    hover 420 150 ; hover 450 200 ; clickat 450 200 ; hover 600 250 ; esc
    check "W-unselect RD clicked, Ctrl-Shift-M (it waits), `xschem unselect_all` and `xschem select instance` given by a script (the wait is over, RD is selected again), then `c` and a click at 450 200: the copy is put down with no wire to RD (13 devices, the three wires as loaded)" \
        [list $waited $mid [xschem get instances] [expr {[wl] eq $w0}]] {1 {0 RD} 13 1}
    tidy
    # by hand (as before: green on the code before too, the copy of RD with the labels on its
    # pins meets no pin that stays): the door with NOTHING selected, a click on the empty
    # sheet (the wait is called off), a selection rectangle around RD (it takes the two labels
    # on its pins with it), `c`
    foreach {tag with} {ref 0 door 1} {
        begin_case
        set waited -
        if {$with} {
            key 77 5
            set waited [waits]
            clickat 620 -300
            lappend waited [waits]
        }
        press 290 -80
        foreach f {0.25 0.5 0.75} { motion [expr {290 + 120 * $f}] [expr {-80 + 160 * $f}] }
        motion 410 80
        release 410 80
        set mine [selnames]
        hover 360 10
        key 99
        hover 420 150 ; hover 450 200 ; clickat 450 200 ; hover 600 250 ; esc
        set E($tag) [list $mine [xschem get instances] [wl]]
        set EW($tag) $waited
        tidy
    }
    check "W-empty (as before) Ctrl-Shift-M with nothing selected (it waits), a click on the empty sheet (the wait is called off), a selection rectangle around RD (selected: [lindex $E(ref) 0]), `c` and a click at 450 200: the sheet is that of the same rectangle and copy with no Ctrl-Shift-M before them ([lindex $E(ref) 1] devices, [llength [lindex $E(ref) 2]] wires)" \
        [list $EW(door) [expr {{RD} in [lindex $E(ref) 0]}] [expr {$E(door) eq $E(ref)}]] {{1 0} 1 1}
}

# A KEY THAT BEGINS ITS MOVE AT ONCE, PRESSED WHILE A MOVE WAITS (with the Cadence keys `m`,
# Shift-M and `c` begin at once when something is selected). The wait goes off at the key
# (leave_draw_for_move()): left up, its click took the place of the put-down. Each pair
# against the same key with no door before it: at the click, after Escape, after `u`.
proc pair {first second} {
    clickat 200 0
    if {$first ne {}} { eval $first }
    hover 210 10
    eval $second
    set began [under_way]
    hover 420 150 ; hover 450 200 ; clickat 450 200
    set down [list [under_way] [at_of R1] [xschem get instances] [wl]]
    hover 600 250 ; esc
    set e [list [at_of R1] [xschem get instances] [wl] [selnames]]
    ukey
    return [list $began $down $e [sheet]]
}
group W2 {
    foreach {sn second} {m {key 109} Shift-M {key 77 1} c {key 99}} {
        begin_case
        set ref [pair {} $second]
        tidy
        foreach {fn first word} {
            plain   {xschem move_objects ; update idletasks}   {Edit > `Move objects` (the move waits for its click)}
            Ctrl-m  {key 109 4}                                {Ctrl-m (the stretch move waits for its click)}
        } {
            begin_case
            set s0 [sheet]
            set got [pair $first $second]
            tidy
            check "W2-$fn-$sn (the Cadence keys) R1 clicked, $word, then the key `$sn` (it begins at once), a click at 450 200, Escape, `u`: as the key `$sn` with no door before it: the click puts [expr {$sn eq {c} ? {the copy} : {R1}}] down ([lindex [lindex $ref 1] 2] devices, R1 at [lindex [lindex $ref 1] 1]), and `u` gives the sheet as loaded" \
                [list [lindex $got 0] [lindex [lindex $got 1] 0] [expr {$got eq $ref}] [expr {[lindex $got 3] eq $s0}]] {1 0 1 1}
        }
    }
}

# ---------------------------------------------------------------- B: Escape and the Delete key
group B {
    foreach prof {user other} {
        foreach ed {0 1} {
            begin_case ; profile $prof
            set ::escape_deselects $ed
            clickat 200 0
            set before [list [selnames] [nsel]]
            hover 275 70
            esc
            set after [list [selnames] [nsel] [bit 8]]
            delkey
            check "B1-$prof-ed$ed ($prof keys, `escape_deselects` $ed) R1 clicked, Escape, the Delete key: [expr {$ed ? {Escape deselected R1 and the Delete key deletes nothing (as before)} : {R1 stays selected and LIVE, and the Delete key deletes it}}]" \
                [list $before $after [has R1] [xschem get instances]] \
                [expr {$ed ? {{R1 1} {{} 0 0} 1 12} : {{R1 1} {R1 1 1} 0 11}}]
            tidy
            # Escape in the middle of a selection rectangle drawn around V1 and its labels
            begin_case ; profile $prof
            set ::escape_deselects $ed
            press -60 -130
            foreach f {0.25 0.5 0.75 1.0} { motion [expr {-60 + 120 * $f}] [expr {-130 + 260 * $f}] }
            motion 62 132
            key 65307 256
            release 62 132
            set shown [list [selnames] [nsel]]
            hover 275 70
            delkey
            check "B2-$prof-ed$ed ($prof keys, `escape_deselects` $ed) a selection rectangle dragged around V1 and its two labels, Escape with the button still held, the button let go, the Delete key: [expr {$ed ? {Escape deselected everything and the Delete key deletes nothing (as before)} : {what the rectangle had selected (V1, its labels l1 and l2, its two wires: five things) is deleted}}]" \
                [list $shown [xschem get instances] [xschem get wires]] \
                [expr {$ed ? {{{} 0} 12 3} : {{{V1 l1 l2 wire: wire:} 5} 9 1}}]
            tidy
        }
    }
}

group B3 {
    # the first reader's F7: a move given up by the key of a drawing command, Escape, Delete
    begin_case
    clickat 0 0
    key 109
    set began [under_way]
    hover 20 10 ; hover 40 30
    key 114
    set gave [under_way]
    esc
    set sel [list [selnames] [nsel] [bit 8]]
    delkey
    check "B3 (the Cadence keys) V1 clicked, `m` (V1 hangs on the pointer), the key `r` (the move is given up at the key, issue 2259), Escape (the rectangle command goes), the Delete key: V1, still shown selected, is deleted" \
        [list $began $gave $sel [has V1] [xschem get instances]] {1 0 {V1 1 1} 0 11}
    tidy
}

# ---------------------------------------------------------------- C: a block cut and pasted
proc cut_paste {prelude giveup} {
    clickat 350 0
    set waited -
    if {$prelude ne {}} { eval $prelude ; set waited [waits] ; eval $giveup }
    xschem cut ; update idletasks
    set cut [has RD]
    key 118 4 ; hover 400 60 ; hover 420 100 ; clickat 420 100 ; hover 500 150 ; esc ; hover 520 160
    return [list $waited $cut [xschem get instances] [at_of RD] [wl]]
}
group C {
    foreach prof {user stock0} {
        begin_case ; profile $prof
        set ref [cut_paste {} {}]
        tidy
        foreach {door steps} $DOORS {
            foreach {gn giveup} {Escape esc no-Escape {}} {
                begin_case ; profile $prof
                set got [cut_paste $steps $giveup]
                check "C-$prof-$door-$gn ($prof settings) RD clicked, [dict get $DOORWORD $door] (it waits)[expr {$gn eq {Escape} ? {, Escape} : {}}], Edit > `Cut`, Ctrl-v and a click at 420 100, Escape: RD is put down there with the wires of the same cut and paste with no door before it ([llength [lindex $ref 4]] wires): no wire runs from the labels on its old pins to it" \
                    [list [lindex $got 0] [lrange $got 1 3] [expr {[lindex $got 4] eq [lindex $ref 4]}]] [list 1 [lrange $ref 1 3] 1]
                tidy
            }
        }
    }
}

# ---------------------------------------------------------------- X: neighbouring states
group X {
    # one key further: `u` after the Delete key brings V1 back, `U` takes it again
    begin_case
    set s0 [sheet]
    clickat 0 0
    key 109 4
    esc
    delkey
    set gone [has V1]
    ukey
    set back [list [has V1] [expr {[sheet] eq $s0}]]
    Ukey
    check "X1 V1 clicked, Ctrl-m, Escape, the Delete key (V1 is deleted), `u`: V1 is back and the sheet is as loaded; `U`: V1 is deleted again" \
        [list $gone $back [has V1]] {0 {1 1} 0}
    tidy
    # one level down, in the block x1: its R1 has a wire on each pin
    begin_case
    down x1
    xschem zoom_full ; update idletasks
    set w0 [wl]
    clickat 100 0
    key 109 4
    set waited [list [waits] [selnames] [nsel]]
    esc
    set after [list [waits] [selnames] [nsel] [bit 8]]
    delkey
    check "X2 one level down (the block x1): its R1 clicked, Ctrl-m (it waits: R1 and the wire end on each of its pins, three things), Escape: R1 alone is selected; the Delete key deletes it and leaves the two wires (2 devices)" \
        [list $waited $after [has R1] [xschem get instances] [expr {[wl] eq $w0}]] {{1 R1 3} {0 R1 1 1} 0 2 1}
    esc ; esc ; xschem unselect_all ; xschem set_modify 0
    # fluid editing off: the record of the wire ends does not depend on it
    begin_case
    set ::fluid_editing 0
    set w0 [wl]
    clickat 0 0
    key 109 4
    set waited [list [waits] [selnames] [nsel]]
    esc
    set after [list [selnames] [nsel]]
    hover 0 0
    key 77 1
    hover 40 20 ; hover 100 60 ; clickat 100 60 ; hover 140 80 ; esc
    check "X3 (`fluid_editing` off) V1 clicked, Ctrl-m (three things), Escape: V1 alone is selected; Shift-M and a click 100 right and 60 down: V1 went alone, the three wires are as loaded" \
        [list $waited $after [at_of V1] [expr {[wl] eq $w0}]] {{1 V1 3} {V1 1} {100 60} 1}
    tidy
    # the undo in memory: `u` gives the wait up and takes nothing back
    begin_case
    catch {xschem undo_type memory}
    set s0 [sheet]
    xschem wire 2000 2000 2100 2000
    set s1 [sheet]
    clickat 0 0
    key 109 4
    ukey
    set sel [list [waits] [selnames] [nsel] [expr {[sheet] eq $s1}]]
    ukey
    check "X4 (the undo in memory) a wire drawn far away, V1 clicked, Ctrl-m, `u`: the wait is given up, V1 alone is selected and the wire drawn before is still there; a second `u` takes that wire back (the sheet as loaded)" \
        [list $sel [expr {[sheet] eq $s0}]] {{0 V1 1 1} 1}
    catch {xschem undo_type disk}
    tidy
}

# ---------------------------------------------------------------- U: the user's own selection
group U {
    foreach prof {user other} {
        begin_case ; profile $prof
        # a selection rectangle around V1, its upper label and its upper wire: the user's own
        press -60 -130
        foreach f {0.25 0.5 0.75} { motion [expr {-60 + 120 * $f}] [expr {-130 + 175 * $f}] }
        motion 60 45
        release 60 45
        set mine [list [selnames] [nsel]]
        key 109 4
        set waited [list [waits] [nsel]]
        esc
        set after [list [selnames] [nsel]]
        delkey
        check "U1-$prof ($prof keys) a selection rectangle around V1, its label l1 and its upper wire (three things selected), Ctrl-m (it waits: the lower wire is taken by an end, four things), Escape: the three things the USER selected are still selected, the lower wire's end is out; the Delete key deletes those three and leaves the lower wire (10 devices, 2 wires)" \
            [list $mine $waited $after [has V1] [xschem get instances] [xschem get wires] [lsearch -all -inline -glob [wl] {0,30,*}]] \
            [list {{V1 l1 wire:} 3} {1 4} {{V1 l1 wire:} 3} 0 10 2 {0,30,0,100}]
        tidy
    }
}

# a wire the user holds by ONE end before the door (the choice C7 of the receipt): with
# `enable_stretch` on, a rectangle round the far end of the wire above R1, then R1 itself
proc held_far {} {
    set ::enable_stretch 1
    press 170 -130 ; motion 185 -115 ; motion 230 -85 ; release 230 -85
    set ::enable_stretch 0
    xschem select instance R1 ; hover 210 10
}
# a plain move of what is selected by 40 40 (Shift-M and a click), then R1's place and the wires
proc plain_move {} { key 77 1 ; hover 230 30 ; hover 250 50 ; clickat 250 50 ; hover 300 250 ; esc ; list [at_of R1] [wl] }
group U2 {
    begin_case ; profile user
    held_far
    set ref_held [list [selnames] [nsel]]
    set ref_moved [plain_move]
    ukey ; tidy
    check "U2-ref the far end of the wire above R1 taken by a rectangle with `enable_stretch` on, and R1: a plain move by 40 40 takes that END with R1 and leaves the wire's other end at the pin's old place (the wire is neither as loaded nor moved whole)" \
        [list [lindex $ref_moved 0] [expr {[lsearch -exact [lindex $ref_moved 1] {200,-100,200,-30}] < 0}] [expr {[lsearch -exact [lindex $ref_moved 1] {240,-60,240,10}] < 0}] [expr {[lsearch -glob [lindex $ref_moved 1] {*200,-30*}] >= 0}]] \
        {{240 40} 1 1 1}
    foreach {dn door} {Ctrl-m {key 109 4} Ctrl-Shift-M {key 77 5} Alt-m {key 109 8} menu-stretch {xschem move_objects stretch ; update idletasks}} {
        foreach {gn give} {Escape esc u ukey} {
            begin_case ; profile user
            held_far
            set held [list [selnames] [nsel]]
            eval $door
            set w [waits]
            eval $give
            set after [list [selnames] [nsel]]
            set moved [plain_move]
            check "U2-$dn-$gn the wire above R1 held by its far END and R1, [dict get $DOORWORD $dn] (it waits), $gn: the wire is held by that one end again (what is selected is what was before the door), and a plain move by 40 40 leaves the sheet of the same hold with no door asked (the end goes with R1, the other end stays); before, the wire stayed selected WHOLE and went whole" \
                [list $w [expr {$held eq $ref_held}] [expr {$after eq $ref_held}] [expr {$moved eq $ref_moved}]] {1 1 1 1}
            ukey ; tidy
        }
    }
}

# ---------------------------------------------------------------- Z: zoom to the selection
group Z {
    foreach prof {user other} {
        begin_case ; profile $prof
        clickat 200 0 ; hover 275 70
        set z0 [xschem get zoom]
        key 70 5
        set zsel [xschem get zoom]
        tidy
        begin_case ; profile $prof
        clickat 200 0 ; hover 275 70
        set z1 [xschem get zoom]
        esc
        key 70 5
        set zesc [xschem get zoom]
        check "Z1-$prof ($prof keys) R1 clicked, Escape, Ctrl-Shift-F: the view zooms to R1, as the same key does with no Escape before it (the selection is live); before, the key did nothing after Escape" \
            [list [expr {$zsel != $z0}] [expr {$z1 == $z0}] [expr {$zesc == $zsel}]] {1 1 1}
        tidy
    }
}

# ---------------------------------------------------------------- T: typed with no event between
# The reader's steps (verify14_E5.md, F3): a door of the move that inserts wires waits; then
# lines as a script gives them, with no event in the drawing area between them. The command
# `xschem unselect_all` gives the wait up before it deselects, so the move or the copy typed
# after it is the one typed with no door asked.
group T {
    set TYPED {
        move    {xschem unselect_all ; xschem select instance R1 ; xschem move_objects 40 40}
        move-RD {xschem unselect_all ; xschem select instance RD ; xschem move_objects 40 40}
        copy    {xschem unselect_all ; xschem select instance R1 ; xschem copy_objects 40 140}
    }
    set TWORD {
        move    {`xschem unselect_all`, `xschem select instance R1`, `xschem move_objects 40 40`}
        move-RD {`xschem unselect_all`, `xschem select instance RD`, `xschem move_objects 40 40`}
        copy    {`xschem unselect_all`, `xschem select instance R1`, `xschem copy_objects 40 140`}
    }
    proc typed_end {} { list [at_of R1] [at_of RD] [xschem get instances] [wl] }
    foreach {tn typed} $TYPED {
        begin_case ; profile user
        clickat 200 0 ; hover 210 10
        eval $typed
        set REF($tn) [typed_end]
        ukey ; tidy
    }
    check "T0 the same lines with no door asked: a typed move or copy leaves the three wires of the bench" \
        [list [llength [lindex $REF(move) 3]] [llength [lindex $REF(move-RD) 3]] [llength [lindex $REF(copy) 3]] [lindex $REF(move) 0] [lindex $REF(move-RD) 1] [lindex $REF(copy) 2]] \
        {3 3 3 {240 40} {390 40} 13}
    foreach {dn door} {Ctrl-Shift-M {key 77 5} Alt-m {key 109 8} Ctrl-m {key 109 4}} {
        foreach {tn typed} $TYPED {
            begin_case ; profile user
            clickat 200 0 ; hover 210 10
            eval $door
            set w [waits]
            eval $typed
            set got [typed_end]
            check "T1-$dn-$tn R1 clicked, $dn (it waits), then typed with no event between: [dict get $TWORD $tn]: the sheet is the sheet of the same lines with no door asked (3 wires[expr {$dn eq {Ctrl-m} ? {; as before} : {; before, the typed line inserted wires}}])" \
                [list $w [llength [lindex $got 3]] [expr {$got eq $REF($tn)}]] {1 3 1}
            ukey ; tidy
        }
    }
    # the command with NO wait standing does what it did
    begin_case ; profile user
    clickat 200 0 ; hover 210 10
    set a [list [selnames] [nsel] [bit 8]]
    xschem unselect_all
    set b [list [selnames] [nsel] [xschem get ui_state]]
    xschem select instance R1
    xschem unselect_all 0
    set c [list [selnames] [nsel] [xschem get ui_state]]
    check "T2 no wait standing: R1 clicked, `xschem unselect_all`: nothing is selected and nothing is in progress; R1 selected again, `xschem unselect_all 0`: the same (as before)" \
        [list $a $b $c] {{R1 1 1} {{} 0 0} {{} 0 0}}
    tidy
    rename typed_end {}
}

# ---------------------------------------------------------------- N: as before
group N {
    foreach prof {user other} {
        # a stretch move carried through
        begin_case ; profile $prof
        clickat 0 0
        key 109 4
        clickat 0 0 ; hover -50 0 ; clickat -100 0
        set once [list [at_of V1] [wl] [selnames] [nsel]]
        check "N1-$prof (as before, $prof keys) V1 clicked, Ctrl-m, a click on V1 and a click 100 to the left: V1 went with its two wires and is alone selected" \
            [list [lindex $once 0] [lsearch -all -inline -glob [lindex $once 1] {0,*}] [lrange $once 2 3]] {{-100 0} {} {V1 1}}
        tidy
        # a wait given up and asked again: the sheet of the stretch move asked once
        begin_case ; profile $prof
        clickat 0 0
        key 109 4
        esc
        key 109 4
        set waited [list [waits] [selnames] [nsel]]
        clickat 0 0 ; hover -50 0 ; clickat -100 0
        set again [list [at_of V1] [wl] [selnames] [nsel]]
        check "N2-$prof (as before, $prof keys) V1 clicked, Ctrl-m, Escape, Ctrl-m again (V1 was still selected: it waits again, three things), a click on V1 and a click 100 to the left: the sheet is that of the stretch move asked once (V1 went with its two wires)" \
            [list $waited [expr {[lrange $again 0 1] eq [lrange $once 0 1]}]] {{1 V1 3} 1}
        check "N2-$prof.2 ...and V1 is alone selected after it, as after the move asked once (the second Ctrl-m no longer counts the wire ends the first one took as the user's own: the two wires are not left selected whole)" \
            [lrange $again 2 3] [lrange $once 2 3]
        tidy
    }
    # the move that inserts wires, carried through: the wires it draws are still drawn
    begin_case
    set w0 [wl]
    clickat 350 0
    key 77 5
    clickat 350 0 ; hover 400 100 ; clickat 450 200 ; hover 600 250 ; esc
    check "N3 (as before, the Cadence keys) RD clicked, Ctrl-Shift-M, a click on RD and a click at 450 200: RD is there and wires were drawn from its pins to the labels it sat on (more wires than the bench's three)" \
        [list [at_of RD] [expr {[xschem get wires] > [llength $w0]}]] {{450 200} 1}
    tidy
    # an Escape where no stretch door was asked: what is selected is what it was
    begin_case
    clickat 0 -60
    set one [list [selnames] [nsel]]
    esc
    check "N4 (as before) a wire clicked, Escape with no door asked: the wire is still selected, whole" \
        [list $one [selnames] [nsel] [selwires]] {{wire: 1} wire: 1 1}
    tidy
}

# ---------------------------------------------------------------- L: the session log
group L {
    if {[logfile] eq {}} {
        puts "skip: E2285-L rows, the lines of the session log -- the log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
    } else {
        proc again {lines} {
            set lf [file join $::scratch replay_2285.log]
            set f [open $lf w] ; puts $f [join $lines \n] ; close $f
            begin_case
            set rc [replay_action_log_run $lf]
            update idletasks
            file delete -force $lf
            return $rc
        }
        # a copy by its key after the door of the move that inserts wires was given up
        begin_case
        set n0 [logsize]
        clickat 350 0
        key 77 5
        esc
        hover 360 10
        key 99
        hover 420 150 ; hover 450 200 ; clickat 450 200 ; hover 600 250 ; esc
        set sess [list [xschem get instances] [wl]]
        xschem log_action {# end of the steps}
        set lines [loggained $n0]
        tidy
        set rc [again $lines]
        set rep [list [xschem get instances] [wl]]
        esc ; esc
        check "L1 RD clicked, Ctrl-Shift-M, Escape, `c` and a click at 450 200: the session's lines given again through the replay door end on the session's sheet (13 devices and the three wires of the bench; the lines: $lines)" \
            [list $rc [lindex $sess 0] [llength [lindex $sess 1]] [expr {$rep eq $sess}]] {1 13 3 1}
        xschem unselect_all ; xschem set_modify 0
        # Escape and the Delete key: the key's line is in the log
        begin_case
        set n0 [logsize]
        clickat 0 0
        key 109 4
        esc
        delkey
        set sess [list [xschem get instances] [wl]]
        xschem log_action {# end of the steps}
        set lines [loggained $n0]
        tidy
        set rc [again $lines]
        set rep [list [xschem get instances] [wl]]
        esc ; esc
        check "L2 V1 clicked, Ctrl-m, Escape, the Delete key: the log holds the key's line `xschem delete`, and the lines given again end on the session's sheet (11 devices, V1 gone; the lines: $lines)" \
            [list $rc [lindex $sess 0] [llength [lsearch -all -exact $lines {xschem delete}]] [expr {$rep eq $sess}]] {1 11 1 1}
        xschem unselect_all ; xschem set_modify 0
        # the plain move after the wait (the Limit of issue 2245): the session leaves the
        # wires where they are, and so do its lines given again
        begin_case ; profile other
        set w0 [wl]
        set n0 [logsize]
        clickat 0 0
        key 109 4
        esc
        hover 0 0
        key 109
        hover -50 0 ; hover -100 0 ; clickat -100 0 ; hover -120 20 ; esc
        set sess [list [at_of V1] [wl]]
        xschem log_action {# end of the steps}
        set lines [loggained $n0]
        tidy
        set rc [again $lines]
        profile other
        set rep [list [at_of V1] [wl]]
        esc ; esc
        check "L3 (the other set of keys) V1 clicked, Ctrl-m, Escape, the key `m` (the plain move) and a click 100 to the left: V1 went alone, the three wires are as loaded, the move's line carries no word `stretch`, and the lines given again end on the session's sheet (the lines: $lines)" \
            [list $rc [lindex $sess 0] [expr {[lindex $sess 1] eq $w0}] [llength [lsearch -all -glob $lines {*stretch*}]] [expr {$rep eq $sess}]] {1 {-100 0} 1 0 1}
        xschem unselect_all ; xschem set_modify 0
        # the typed deselect under a wait of the move that inserts wires (group T): the session
        # and its lines given again end the same. The three lines are typed in the Command
        # window (its own entry and ciw_exec on a display, ciw_exec's own sequence without
        # one, as the suite of issue 2241 types): a script's own lines are not in the log
        proc typed {cmd} {
            if {$::GUI && [winfo exists .ciw.c.e]} {
                .ciw.c.e delete 1.0 end ; .ciw.c.e insert 1.0 $cmd ; ciw_exec
            } else {
                xschem log_action -reset ; xschem log_action -suppressecho 1
                set ::ciw_out_pending {}
                set code [catch {uplevel #0 $cmd} res]
                xschem log_action -suppressecho 0 ; ciw_log_outcome $code $cmd $res
            }
            update idletasks
        }
        begin_case
        set n0 [logsize]
        clickat 200 0 ; hover 210 10
        key 77 5
        typed {xschem unselect_all} ; typed {xschem select instance R1} ; typed {xschem move_objects 40 40}
        set sess [list [at_of R1] [wl]]
        xschem log_action {# end of the steps}
        set lines [loggained $n0]
        tidy
        set rc [again $lines]
        set rep [list [at_of R1] [wl]]
        esc ; esc
        check "L4 R1 clicked, Ctrl-Shift-M (it waits), typed in the Command window with no event of the drawing area between: `xschem unselect_all`, `xschem select instance R1`, `xschem move_objects 40 40`: the session's lines given again end on the session's sheet (R1 at 240 40, the three wires of the bench; before, the session had inserted wires and its replay none; the lines: $lines)" \
            [list $rc [lindex $sess 0] [llength [lindex $sess 1]] [expr {$rep eq $sess}]] {1 {240 40} 3 1}
        xschem unselect_all ; xschem set_modify 0
        # no wait standing: the command writes its line as it did, and none when nothing is selected
        begin_case
        set n0 [logsize]
        clickat 200 0 ; hover 210 10
        xschem unselect_all
        xschem unselect_all
        xschem select instance R1
        xschem unselect_all 0
        xschem log_action {# end of the steps}
        set lines [loggained $n0]
        check "L5 no wait standing: R1 clicked, `xschem unselect_all` twice, R1 selected again, `xschem unselect_all 0`: the log holds `xschem unselect_all` once (the second found nothing selected) and `xschem unselect_all 0` once, as before (the lines: $lines)" \
            [list [llength [lsearch -all -exact $lines {xschem unselect_all}]] [llength [lsearch -all -exact $lines {xschem unselect_all 0}]]] {1 1}
        xschem unselect_all ; xschem set_modify 0
        rename again {} ; rename typed {}
    }
}

door_lib_end
set ::escape_deselects $ESC0
finish
