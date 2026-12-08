# test_u_steps_a_wire_run_2007.tcl -- issue 2007: `u` with a wire begun gives the wire up when
# its run has put nothing down and steps the run back one point when it has; `u` with `m` (or
# `c`) waiting for its click gives that up (doc/claude/issues/2007-*.md; the card
# `u-with-a-wire-begun-takes-back-the-edit-before-it`).
#
# The user's steps: an edit; `w`, a click: the wire hangs on the pointer; `u`: the EDIT made
# before was taken back and the wire stayed in hand. In a run of three points `u` took back
# the last piece, but the wire in hand still started at the end of the piece that was gone.
# `m` with nothing selected, `u`: the edit before was taken back and the move still waited.
# Now new_wire() (src/actions.c) notes the points of the run, wire_run_step() steps the run
# one point back (`u`) or forward (`U`) while the step on top of the undo list is the run's
# own, and with nothing of the run to step back the `undo` arm of run_core() (src/scheduler.c,
# undo_gives_up_wire_or_waiting()) gives the wire or the waiting move up as Escape does.
#
#   W*  per undo kind (disk, memory), fluid editing on and off, the wire at right angles and
#       free: `u` with no piece down; a run of three points walked back with `u` and forward
#       with `U`, read at the NEXT click; the walk of `u` and `U` against a hand list
#   A*  `w` pressed, no click yet: `u` gives the wire command up
#   M*  `m` and `c` with nothing selected: `u` gives the waiting move or copy up
#   X*  something else moved the undo list in mid-run; the undo switched off; devices
#       selected before the run; Escape as before
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R9-G-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name u_steps_a_wire_run_2007
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]

proc wkey {} { key 119 }
proc mkey {} { key 109 }
proc ckey {} { key 99 }
proc wiring {} { bit 1 }                       ;# a wire hangs on the pointer
proc waiting {} { bit 65536 }                  ;# a command waits for its click
# the wires the run put down, as the sheet holds them (the bench has three, `edit` adds one)
proc pieces {{from 4}} {
    set o {}
    for {set i $from} {$i < [xschem get wires]} {incr i} { lappend o [lrange [xschem wire_coord $i] 0 3] }
    return [lsort $o]
}
# `w`, a click at the first point: the wire hangs on the pointer
proc begin {x y} { wkey ; hover $x $y ; clickat $x $y }
proc point {x y} { hover $x $y ; clickat $x $y }
proc cfg {undo fluid ortho} {
    start
    catch {xschem undo_type $undo}
    set ::fluid_editing $fluid ; set ::fluid_enforce_invariants $fluid
    set ::orthogonal_wiring $ortho
}

foreach undo {disk memory} { foreach fluid {1 0} { foreach ortho {1 0} {
    set c "$undo/fluid$fluid/ortho$ortho"
    group W-$c {
        cfg $undo $fluid $ortho
        edit
        begin 600 -300 ; hover 650 -300
        check "W-$c-0 an edit, then `w` and a click: the wire hangs on the pointer, nothing put down" \
            [list [wiring] [xschem get wires]] {1 4}
        ukey
        check "W-$c-1 `u`: the wire is given up, the EDIT made before stays" \
            [list [wiring] [waiting] [xschem get last_command] [xschem get wires] [xschem get modified]] {0 0 0 4 1}
        ukey
        check "W-$c-2 the next `u` takes the edit back" [list [xschem get wires] [wiring]] {3 0}
        Ukey
        check "W-$c-3 `U` makes the edit again" [xschem get wires] 4

        cfg $undo $fluid $ortho
        edit
        begin 600 -300 ; point 700 -300 ; point 700 -200 ; hover 700 -150
        check "W-$c-4 a run of three points: two pieces down, the wire still in hand" \
            [list [pieces] [wiring]] {{{600 -300 700 -300} {700 -300 700 -200}} 1}
        ukey
        check "W-$c-5 `u`: the last piece goes, the wire is still in hand" \
            [list [pieces] [wiring]] {{{600 -300 700 -300}} 1}
        point 700 -100
        check "W-$c-6 the next click puts a piece down FROM THE END OF THE FIRST PIECE (700,-300)" \
            [pieces] {{600 -300 700 -300} {700 -300 700 -100}}
        ukey ; ukey ; hover 600 -250
        check "W-$c-7 `u`, `u`: both pieces of the run are gone, the wire is still in hand, the edit stays" \
            [list [pieces] [wiring] [xschem get wires]] {{} 1 4}
        point 600 -200
        check "W-$c-8 the next click puts a piece down from the FIRST point of the run (600,-300)" \
            [pieces] {{600 -300 600 -200}}
        esc
        check "W-$c-9 Escape gives the wire up; the piece stays" [list [wiring] [pieces]] {0 {{600 -300 600 -200}}}

        # the walk against a hand list: edit, piece a, piece b; u u u u | U U U
        cfg $undo $fluid $ortho
        edit
        begin 600 -300 ; point 700 -300 ; point 700 -200 ; hover 700 -150
        set walk {}
        foreach k {ukey ukey ukey ukey ukey} { $k ; lappend walk [list [xschem get wires] [wiring]] }
        check "W-$c-10 `u` five times: piece b, piece a, the wire, the edit, nothing" \
            $walk {{5 1} {4 1} {4 0} {3 0} {3 0}}
        set walk {}
        foreach k {Ukey Ukey Ukey Ukey} { $k ; lappend walk [xschem get wires] }
        check "W-$c-11 `U` four times: the edit, piece a, piece b, nothing" $walk {4 5 6 6}
        check "W-$c-12 ...and the pieces are the ones that were drawn" \
            [pieces] {{600 -300 700 -300} {700 -300 700 -200}}

        # `U` inside the run: the piece is made again and the wire starts at its end
        cfg $undo $fluid $ortho
        edit
        begin 600 -300 ; point 700 -300 ; point 700 -200 ; hover 700 -150
        ukey ; Ukey
        check "W-$c-13 `u` then `U` inside the run: both pieces are down again, the wire in hand" \
            [list [pieces] [wiring]] {{{600 -300 700 -300} {700 -300 700 -200}} 1}
        point 800 -200
        check "W-$c-14 the next click continues from the end of the second piece (700,-200)" \
            [pieces] {{600 -300 700 -300} {700 -200 800 -200} {700 -300 700 -200}}
        esc
    }
}}}

group A {
    cfg disk 1 1
    edit
    wkey
    check "A0 an edit, then `w` with no click yet: the wire command waits for its first click" \
        [list [waiting] [wiring] [xschem get wires]] {1 0 4}
    ukey
    check "A1 `u`: the wire command is given up, the edit stays" [list [waiting] [wiring] [xschem get wires]] {0 0 4}
    clickat 600 -300 ; hover 700 -300 ; clickat 700 -300
    check "A2 ...clicks on the sheet then draw no wire" [xschem get wires] 4
    xschem unselect_all
    ukey
    check "A3 the next `u` takes the edit back" [xschem get wires] 3
}

group M {
    foreach {k key what} {m mkey move c ckey copy} {
        cfg disk 1 1
        edit
        xschem unselect_all
        $key
        check "M-$k-0 an edit, then `$k` with nothing selected: the $what waits for its click" \
            [list [waiting] [xschem get wires]] {1 4}
        ukey
        check "M-$k-1 `u`: the waiting $what is given up, the edit stays" [list [waiting] [xschem get wires]] {0 4}
        set rd [where RD]
        clickat 350 0 ; hover 450 100 ; clickat 450 100
        check "M-$k-2 ...a click on RD and one beside it then move nothing and copy nothing" \
            [list [where RD] [xschem get instances]] [list $rd 12]
        xschem unselect_all
        ukey
        check "M-$k-3 the next `u` takes the edit back" [xschem get wires] 3
        Ukey
        check "M-$k-4 `U` makes it again" [xschem get wires] 4
    }
}

group X {
    # something else put a wire down in mid-run: the run's pieces before it are no longer the
    # steps on top of the list, so `u` does not step: it gives the wire up
    cfg disk 1 1
    edit
    begin 600 -300 ; point 700 -300 ; hover 700 -250
    xschem wire 2000 2200 2100 2200
    ukey
    check "X0 a wire typed in mid-run, then `u`: the wire in hand is given up, nothing is taken back" \
        [list [wiring] [xschem get wires]] {0 6}
    ukey
    check "X1 the next `u` takes back the typed wire, the last thing made" [xschem get wires] 5
    # devices selected before the run: they are where they were after the walk
    cfg disk 1 1
    edit
    xschem select instance [idx R1] ; xschem select instance [idx RD]
    set r1 [where R1] ; set rd [where RD]
    begin 600 -300 ; point 700 -300 ; point 700 -200 ; hover 700 -150
    ukey ; ukey ; ukey
    check "X2 R1 and RD selected before a run that is walked back and given up: 12 devices where they were, the edit" \
        [list [xschem get instances] [where R1] [where RD] [xschem get wires] [wiring]] [list 12 $r1 $rd 4 0]
    # the autosave file after a step back holds the sheet as it stands
    cfg disk 1 1
    begin 600 -300 ; point 700 -300 ; point 700 -200 ; hover 700 -150
    ukey
    check "X3 after one step back the autosave file holds the first piece and not the second" \
        [list [infile {^N 600 -300 700 -300}] [infile {^N 700 -300 700 -200}]] {1 0}
    esc
    # Escape is what it was
    cfg disk 1 1
    edit
    begin 600 -300 ; point 700 -300 ; hover 700 -250
    esc
    check "X4 Escape in mid-run: the wire is given up, the piece and the edit stay" \
        [list [wiring] [xschem get wires]] {0 5}
}
group K {
    # `u` never dropped a selection: its give-up keeps it, whatever escape_deselects says
    cfg disk 1 1
    set ::escape_deselects 1
    edit
    clickat 350 0
    check "K0 RD clicked: it is selected" [selnames] RD
    wkey
    ukey
    check "K1 escape_deselects on, RD selected, `w` with no click yet, `u`: the command is given up, RD is still selected, the edit stays" \
        [list [waiting] [selnames] [xschem get wires]] {0 RD 4}
    wkey ; esc
    check "K2 ...Escape there still drops the selection, as the setting says" [list [waiting] [selnames]] {0 {}}
    set ::escape_deselects 0
}
catch {xschem undo_type disk}
xschem set_modify 0
finish
