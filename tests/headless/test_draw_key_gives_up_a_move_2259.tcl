# test_draw_key_gives_up_a_move_2259.tcl -- issue 2259: a drawing command gives a move or a
# copy under way up first (doc/claude/issues/2259-*.md; the card
# `shape-completed-during-a-move`, built as issue 2205 words it in its Open 1).
#
# The user's steps: a device clicked, `m` (it hangs on the pointer), `r` and two clicks. The
# rectangle was gone at the pointer's next step, Escape then PUT THE DEVICE DOWN where the
# pointer was, and `u` showed sheets nobody made. The same for a wire, a line and a polygon
# closed on its first point. Now the command's key gives the move up first
# (leave_move_copy_for(), src/callback.c): the device is back and still selected, one sentence
# says so, and the shape is stored as it is with nothing in hand.
#
#   K*  each of the six keys with a move and with a copy under way: what the key leaves
#   A*  the bench: an edit, `m`, `r` and two clicks; Escape; `u` and `U` against a hand
#       list; the Delete key, a click and `m` after it (what is selected is read and used)
#   W*  a wire, a line, a polygon closed on its first point, an arc
#   B*  one level down;  C*  the undo in memory, fluid editing off;  S*  two devices moved
#   V*  the verbs of the keys, the menu and the toolbar, and the context menu's entries
#   N*  what is as before: a coordinate form; the key with nothing under way
#   L*  the session log (with --logdir): the session's lines given again leave its sheet
#
# THE OTHER ORDER OF THE TWO COMMANDS (leave_draw_for_move(), src/callback.c): a rectangle
# begun (`r` and one click), THEN `m`. The rectangle's second click stored it with a step of
# the sheet in mid-move, the pointer's next step took it away, and Escape put the device
# down. Now the door of a move or a copy gives the drawing begun up first.
#
#   M*  each of the six things begun, then `m` and then `c`: what the key leaves, and the
#       click, Escape, `u` and `U` after it against the same move with nothing begun
#   D*  the other doors of a move and a copy with a rectangle begun: the keys with their
#       modifiers, the verbs of the menu and the toolbar, the context menu's two entries
#   Q*  a drawing command that only waits for its first click, or rests between two lines
#   MS* the stock keys (the settings the binary starts with)
#   SW* the snap wire, the seventh drawing door: its key and its verb with a move or a copy
#       under way, in both profiles
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R14-E-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name draw_key_gives_up_a_move_2259
# the settings the binary starts with, read before the fixture sets the user's
foreach v {cadence_compat fluid_editing orthogonal_wiring autotrim_wires fluid_enforce_invariants
           intuitive_interface persistent_command enable_stretch infix_interface} {
    set STOCK($v) [expr {[info exists ::$v] ? [set ::$v] : {UNSET}}]
}
proc stock {} { foreach {v x} [array get ::STOCK] { if {$x ne {UNSET}} { set ::$v $x } } }
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]
source [file join [file dirname [info script]] door_in_hand_lib_2113.tcl]

# the places of the clicks are worked out from the zoom: the window's own size first
if {$GUI} {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}

proc g_move {} { clickat 200 0 ; key 109 ; hover 220 10 ; hover 240 30 }
proc g_copy {} { clickat 200 0 ; key 99 ; hover 220 10 ; hover 240 30 }
proc b_move {} { clickat 100 0 ; key 109 ; hover 120 10 ; hover 140 30 }
proc two_clicks {} { hover 300 -200 ; clickat 300 -200 ; hover 380 -120 ; clickat 380 -120 ; hover 420 -100 ; hover 440 -90 }
proc layer {} { xschem get rectcolor }
proc npoly {} { xschem get polygons [layer] }
proc nrect {} { xschem get rects [layer] }
proc narc {} { xschem get arcs [layer] }
proc nline {} { xschem get lines [layer] }
# the sheet with its shapes
proc sheetr {} { list [sheet] [nrect] [npoly] [narc] }
set CFG_UNDO disk ; set CFG_FLUID 1
proc cfg_apply {} { catch {xschem undo_type $::CFG_UNDO} ; set ::fluid_editing $::CFG_FLUID }
proc cfg_back {} { catch {xschem undo_type disk} ; set ::fluid_editing 1 }
proc tidy {} { esc ; esc ; xschem unselect_all ; xschem set_modify 0 }
# `u` three times and `U` three times: what the sheet is after each press
proc walk {s0 s1 s2} {
    set o {}
    foreach k {ukey ukey ukey Ukey Ukey Ukey} {
        $k
        set s [sheetr]
        lappend o [expr {$s eq $s0 ? {before} : $s eq $s1 ? {edit} : $s eq $s2 ? {edit+shape} : {OTHER}}]
    }
    return $o
}

# the six keys: the word of the sentence, the keysym, the modifier, the bit of ui_state2
set KEYS {
    Rectangle 114 0 4
    Polygon    80 1 32
    Arc        67 1 64
    Circle     67 5 128
    Wire      119 0 1
    Line       76 1 2
}

group K {
    foreach {word k kst bit2} $KEYS {
        foreach {mover what bitn} {g_move move 32 g_copy copy 64} {
            begin_case
            set s0 [sheetr]
            $mover
            set was [bit $bitn]
            set ::CIW {}
            key $k $kst
            check "K-$word-$what R1 on the pointer by the key of a $what, then the key of the $word command: the $what was under way and is given up (R1 at its place, still selected, no device more, the sheet as loaded, the title clean), the command waits for its click, the status line says so, and the Command window is told the same sentence once" \
                [list $was [under_way] [at_of R1] [selnames] [expr {[sheetr] eq $s0}] [xschem get modified] [expr {([xschem get ui_state2] & $bit2) != 0}] [line] [told] [lsearch -exact $::CIW "$word: $what given up, as Escape does"]] \
                [list 1 0 {200 0} R1 1 0 1 "$word: $what given up, as Escape does" 1 0]
            tidy
        }
    }
}

# One case: an edit, the move, `r` and two clicks. `level` 1: in the block x1.
proc rect_case {tag level mover r1} {
    begin_case
    cfg_apply
    if {$level} { down x1 ; xschem zoom_full ; update idletasks }
    set where [expr {$level ? {one level down, } : {}}]
    set how "(undo $::CFG_UNDO, fluid editing [expr {$::CFG_FLUID ? {on} : {off}}])"
    set s0 [sheetr]
    edit
    set s1 [sheetr]
    $mover
    key 114
    two_clicks
    set s2 [list [lindex $s1 0] [expr {[lindex $s1 1] + 1}] [lindex $s1 2] [lindex $s1 3]]
    check "$tag.1 ${where}an edit, R1 on the pointer by `m`, `r` and two clicks, the pointer moved $how: ONE rectangle is stored, R1 is at its place and still selected, the sheet is the one with the edit, nothing is under way" \
        [list [expr {[nrect] - [lindex $s1 1]}] [at_of R1] [selnames] [expr {[sheetr] eq $s2}] [under_way] [bit 2]] [list 1 $r1 R1 1 0 0]
    esc
    hover 600 200 ; hover 620 220
    check "$tag.2 then Escape and the pointer moved: R1 is NOT put down anywhere else, the rectangle is still there, nothing is under way" \
        [list [at_of R1] [expr {[sheetr] eq $s2}] [under_way]] [list $r1 1 0]
    check "$tag.3 then `u`, `u`, `u`, `U`, `U`, `U` against a hand list: the rectangle goes, the edit goes, nothing; the edit again, the rectangle again, nothing (never a sheet in mid-move)" \
        [walk $s0 $s1 $s2] {edit before before edit edit+shape edit+shape}
    tidy
    cfg_back
}

group A {
    rect_case A 0 g_move {200 0}
    # one key further on: what is selected after the rectangle is R1, and the keys act on IT
    begin_case
    set i0 [xschem get instances]
    g_move ; key 114 ; two_clicks
    set sel [selnames]
    key 65535
    check "A4 `m`, `r` and two clicks, then the Delete key: R1 was what is selected, and R1 alone is deleted (the rectangle stays, no other device goes)" \
        [list $sel [has R1] [expr {$i0 - [xschem get instances]}] [nrect]] {R1 0 1 1}
    tidy
    begin_case
    g_move ; key 114 ; two_clicks
    esc
    clickat 350 0
    set sel [selnames]
    key 65535
    check "A5 `m`, `r` and two clicks, Escape, then a click on RD and the Delete key: the click selects RD alone (it is not swallowed) and RD is what goes" \
        [list $sel [has RD] [has R1] [nrect]] {RD 0 1 1}
    tidy
    begin_case
    g_move ; key 114 ; two_clicks
    esc ; esc
    clickat 200 0
    key 109 ; hover 220 10 ; hover 240 30
    set was [list [selnames] [bit 32]]
    esc
    check "A6 `m`, `r` and two clicks, Escape, then R1 clicked and `m` again: a move of R1 begins as any move does, and its Escape puts R1 back" \
        [list $was [at_of R1] [under_way] [nrect]] {{R1 1} {200 0} 0 1}
    tidy
    # the autosave file on disk: R1 at its place and the rectangle in it
    begin_case
    g_move ; key 114 ; two_clicks
    esc
    update idletasks
    set f [expr {[file exists $::TBB] ? [rbin $::TBB] : {}}]
    check "A7 no edit before, `m`, `r` and two clicks, Escape: the title has its `*` (the rectangle is an edit) and the autosave file beside the bench holds R1 at its place and one rectangle" \
        [list [titled] [expr {$f eq {} ? {nofile} : [infile_r1 $::TBB]}] [regexp -all -line {^B } $f]] {{1 1} {200 0} 1}
    tidy
    file delete -force $::TBB
}

group W {
    begin_case
    set w0 [xschem get wires]
    g_move ; key 119 ; two_clicks
    esc ; esc
    check "W1 `m`, `w` and two clicks, Escape: R1 is at its place, and the sheet has the wires that were drawn and no wire the move made" \
        [list [at_of R1] [expr {[xschem get wires] > $w0}] [under_way] [lsearch -all -inline -glob [wl] {200,-100,200,-30}]] {{200 0} 1 0 200,-100,200,-30}
    tidy
    begin_case
    set l0 [nline]
    g_move ; key 76 1 ; two_clicks
    esc ; esc
    check "W2 `m`, Shift-L and two clicks, Escape: R1 is at its place and the line that was drawn is stored" \
        [list [at_of R1] [expr {[nline] > $l0}] [under_way]] {{200 0} 1 0}
    tidy
    begin_case
    g_move ; key 80 1
    hover 300 300 ; clickat 300 300 ; hover 400 400 ; clickat 400 400 ; hover 450 350 ; clickat 450 350 ; hover 300 300 ; clickat 300 300
    hover 500 500 ; hover 520 520
    check "W3 `m`, Shift-P, three clicks and a click on the first point, the pointer moved: the polygon is stored and R1 is at its place" \
        [list [npoly] [at_of R1] [under_way] [bit 2048]] {1 {200 0} 0 0}
    esc
    check "W4 then Escape: R1 is still at its place and the polygon is still there" [list [npoly] [at_of R1]] {1 {200 0}}
    tidy
    begin_case
    g_copy ; key 114 ; two_clicks
    set mid [list [nrect] [xschem get instances]]
    esc
    hover 600 200 ; clickat 600 200
    check "W5 `c` (a copy on the pointer), `r` and two clicks, Escape, a click on empty sheet: the rectangle is stored and NO copy is put down by the click (the copy went at the key)" \
        [list [lindex $mid 0] [expr {[xschem get instances] - [lindex $mid 1]}] [nrect] [under_way]] {1 0 1 0}
    tidy
}

group B {
    rect_case B 1 b_move {100 0}
}

group C {
    foreach {undo fluid} {memory 1 disk 0 memory 0} {
        set ::CFG_UNDO $undo ; set ::CFG_FLUID $fluid
        rect_case "C-$undo-fluid$fluid" 0 g_move {200 0}
    }
    set ::CFG_UNDO disk ; set ::CFG_FLUID 1
}

# what is selected rides along: V1 and R1 selected and moved together
group S {
    begin_case
    set s0 [sheetr]
    clickat 0 0
    lassign [scr 200 0] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 6 $sx $sy 0 0 0 1 ; xschem callback .drw 4 $sx $sy 0 1 0 1 ; xschem callback .drw 5 $sx $sy 0 1 0 257 ; update idletasks
    set sel0 [selnames]
    key 109 ; hover 220 10 ; hover 240 30
    set was [bit 32]
    key 114
    check "S1 V1 and R1 selected, `m` (both on the pointer), `r`: both are back at their places and still selected, the sheet is the bench's" \
        [list $sel0 $was [at_of V1] [at_of R1] [expr {[sheetr] eq $s0}] [selnames] [under_way]] [list {R1 V1} 1 {0 0} {200 0} 1 {R1 V1} 0]
    tidy
}

group V {
    foreach {verb word} {{xschem rect} Rectangle {xschem rect gui} Rectangle {xschem polygon} Polygon {xschem polygon gui} Polygon
                         {xschem arc} Arc {xschem circle} Circle {xschem wire} Wire {xschem wire gui} Wire
                         {xschem line gui} Line} {
        begin_case
        set s0 [sheetr]
        g_move
        set was [bit 32]
        set ::CIW {}
        eval $verb
        update idletasks
        check "V-[join $verb _] R1 on the pointer by `m`, then `$verb` (the verb of the menu, the toolbar or the key): the move is given up (R1 at its place and selected, the sheet as loaded), the status line says so and the Command window is told once" \
            [list $was [under_way] [at_of R1] [selnames] [expr {[sheetr] eq $s0}] [line] [told]] [list 1 0 {200 0} R1 1 "$word: move given up, as Escape does" 1]
        tidy
    }
    # the context menu's entries: the right button raises the menu with a block on the
    # pointer too (the menu is answered by a stand-in)
    rename context_menu context_menu_2259
    set ::CTXN 0
    proc context_menu {args} { incr ::CTXN ; return $::CTX }
    foreach {n word} {2 {Insert wire} 3 {Insert line} 4 Rectangle 5 Polygon 19 Arc 20 Circle} {
        begin_case
        set s0 [sheetr]
        g_move
        set was [bit 32]
        set ::CTX $n ; set ::CTXN 0
        lassign [scr 300 -200] sx sy ; set ::LAST [list $sx $sy]
        xschem callback .drw 6 $sx $sy 0 0 0 0
        xschem callback .drw 4 $sx $sy 0 3 0 0
        xschem callback .drw 5 $sx $sy 0 3 0 1024
        update idletasks
        set mid [list $::CTXN [under_way] [at_of R1] [selnames]]
        esc ; esc
        check "V-ctx-$n R1 on the pointer by `m`, then the right button and the context menu's entry `$word`: the menu came, the move is given up (R1 at its place and selected); after Escape the sheet's devices and wires are as loaded" \
            [list $was $mid [expr {[lindex [sheetr] 0] eq [lindex $s0 0]}]] [list 1 {1 0 {200 0} R1} 1]
        tidy
    }
    rename context_menu {} ; rename context_menu_2259 context_menu
}

# NEIGHBOURING STATES: a polygon begun before the move (the move begun by a script: proc
# `move_by_script`, door_in_hand_lib_2113.tcl); `infix_interface` on; a drag with the button
# still held
group G {
    begin_case
    clickat 200 0
    key 80 1 ; hover 300 300 ; clickat 300 300 ; hover 400 400 ; clickat 400 400 ; hover 420 320
    move_by_script ; hover 430 330 ; hover 440 340
    set was [list [bit 32] [bit 2048]]
    key 114
    check "G1 R1 clicked, Shift-P and two clicks, the move begun by a script (a move under way and a polygon begun: no key makes that state any more), then `r`: both are given up, nothing of the polygon is stored, R1 is at its place and selected, and the status line says so" \
        [list $was [bit 32] [bit 2048] [at_of R1] [selnames] [npoly] [line]] \
        [list {1 1} 0 0 {200 0} R1 0 {Rectangle: move given up, as Escape does}]
    tidy
    begin_case
    set ::infix_interface 1
    g_move
    key 114
    set mid [list [bit 32] [at_of R1] [selnames]]
    hover 380 -120 ; clickat 380 -120 ; hover 420 -100
    set got [list $mid [nrect] [at_of R1] [bit 32]]
    set ::infix_interface 0
    check "G2 with infix_interface on, R1 on the pointer by `m`, then `r` and ONE click: the move is given up at the key (R1 at its place and selected) and the rectangle is stored at that click" \
        $got [list {0 {200 0} R1} 1 {200 0} 0]
    tidy
    begin_case
    lassign [scr 200 0] sx sy
    xschem callback .drw 6 $sx $sy 0 0 0 0 ; xschem callback .drw 4 $sx $sy 0 1 0 0
    lassign [scr 230 20] dx dy ; xschem callback .drw 6 $dx $dy 0 0 0 256
    lassign [scr 260 40] dx dy ; set ::LAST [list $dx $dy] ; xschem callback .drw 6 $dx $dy 0 0 0 256
    set was [bit 32]
    key 114
    set mid [list [bit 32] [at_of R1] [line]]
    xschem callback .drw 5 $dx $dy 0 1 0 256 ; update idletasks
    # The sentence over a HELD drag is the one of issue 2304's rule, which gives a held drag up
    # for every key before the key's own door is reached (held_drag_key(), src/callback.c): the
    # door of the rectangle then finds no move and says nothing. Before that rule this row read
    # `Rectangle: move given up, as Escape does`, which a move that is no held drag still says (G1).
    check "G3 R1 dragged with the button held, then `r`, then the release: the drag is given up at the key with the sentence of a held drag, the release finds no move, R1 is at its place, the wires are as loaded and the title is clean" \
        [list $was $mid [bit 32] [at_of R1] [xschem get wires] [xschem get modified]] \
        [list 1 [list 0 {200 0} {Move given up, as Escape does}] 0 {200 0} 3 0]
    tidy
}

# THE OTHER ORDER OF THE TWO COMMANDS: the drawing begun first, then the door of a move or a
# copy (leave_draw_for_move(), src/callback.c).
# What is begun, by the user's keys (the key arms the command, the first click begins it):
# its steps, its bit of ui_state, what the sentence says of it. Each leaves the pointer at
# 340 -160, where the door then finds it.
set BEGUN {
    rectangle {key 114  ; hover 300 -200 ; clickat 300 -200 ; hover 340 -160} 2 {rectangle given up, as Escape does}
    polygon   {key 80 1 ; hover 300 -200 ; clickat 300 -200 ; hover 380 -200 ; clickat 380 -200 ; hover 380 -120 ; clickat 380 -120 ; hover 340 -160} 2048 {polygon given up}
    wire      {key 119  ; hover 300 -200 ; clickat 300 -200 ; hover 340 -160} 1 {wire given up, as Escape does}
    line      {key 76 1 ; hover 300 -200 ; clickat 300 -200 ; hover 340 -160} 4 {line given up, as Escape does}
    arc       {key 67 1 ; hover 300 -200 ; clickat 300 -200 ; hover 340 -160} 4096 {arc given up, as Escape does}
    circle    {key 67 5 ; hover 300 -200 ; clickat 300 -200 ; hover 340 -160} 4096 {circle given up, as Escape does}
}
# after the door: the pointer moved, the click that would have been the shape's closing
# click, the pointer moved, Escape, the pointer moved
proc put_down {} { hover 360 -180 ; hover 370 -170 ; hover 380 -120 ; clickat 380 -120 ; hover 600 200 ; hover 620 220 ; esc ; hover 640 240 ; hover 660 260 }
# what a designer has after it: the sheet with its shapes, what is selected, the title, and
# whether something still hangs on the pointer or a command still waits
proc outcome {} { list [sheetr] [selnames] [xschem get modified] [under_way] [bit 65536] [xschem get last_command] [expr {[xschem get ui_state] & (1 | 2 | 4 | 2048 | 4096)}] }
# the same door with NOTHING begun: R1 clicked, the pointer where the door finds it, the
# door, the same steps. `before`: steps made first (an edit, the settings).
proc reference {door {before {}} {after put_down}} {
    begin_case
    eval $before
    clickat 200 0 ; hover 340 -160
    eval $door
    eval $after
    set r [outcome]
    tidy
    return $r
}

group M {
    foreach {mk what bitn word} {109 move 32 Move 99 copy 64 Copy} {
        set ref [reference [list key $mk]]
        foreach {thing steps b said} $BEGUN {
            begin_case
            set s0 [sheetr]
            clickat 200 0
            eval $steps
            set was [bit $b]
            set ::CIW {}
            key $mk
            check "M-$thing-$what.1 R1 clicked, a $thing begun, then the key of a $what: the $thing was begun and is given up at the key (it is not on the pointer, nothing of it is stored), the $what is under way, and the status line and the Command window say it, once" \
                [list $was [bit $b] [bit $bitn] [expr {[lrange [sheetr] 1 3] eq [lrange $s0 1 3]}] [nline] [line] [told] [lsearch -exact $::CIW "$word: $said"]] \
                [list 1 0 1 1 [lindex $s0 0 4] "$word: $said" 1 0]
            put_down
            check "M-$thing-$what.2 then the pointer moved, a click (it was the $thing's closing click), the pointer moved, Escape: the sheet, what is selected, the title and what is in hand are those of the same $what with nothing begun (the click put the device down where it was; no $thing is stored and none is lost afterwards; no command waits)" \
                [expr {[outcome] eq $ref}] 1
            ukey
            set after_u [expr {[sheetr] eq $s0}]
            Ukey
            check "M-$thing-$what.3 then `u` and `U` against a hand list: `u` gives the sheet as loaded (ONE step, the $what's), `U` the sheet with the $what again" \
                [list $after_u [expr {[sheetr] eq [lindex $ref 0]}]] {1 1}
            tidy
        }
    }
}

# the other doors of a move and a copy, each with a rectangle begun; then a click on R1 (the
# pick-up of a door that waits), a click 60 right and 40 down, Escape: against the same door
# with nothing begun
proc two_more_clicks {} { hover 200 0 ; clickat 200 0 ; hover 230 20 ; hover 260 40 ; clickat 260 40 ; hover 600 200 ; hover 620 220 ; esc ; hover 640 240 }
group D {
    foreach {name door word} {
        Ctrl-m                         {key 109 4}                    Move
        Alt-m                          {key 109 8}                    Move
        Shift-M                        {key 77 1}                     Move
        Ctrl-Shift-M                   {key 77 5}                     Move
        Alt-c                          {key 99 8}                     Copy
        {`xschem move_objects`}         {xschem move_objects ; update idletasks}          Move
        {`xschem move_objects stretch`} {xschem move_objects stretch ; update idletasks}  Move
        {`xschem move_objects kissing`} {xschem move_objects kissing ; update idletasks}  Move
        {`xschem copy_objects`}         {xschem copy_objects ; update idletasks}          Copy
    } {
        set ref [reference $door {} two_more_clicks]
        begin_case
        clickat 200 0
        key 114 ; hover 300 -200 ; clickat 300 -200 ; hover 340 -160
        set was [bit 2]
        set ::CIW {}
        eval $door
        set mid [list [bit 2] [line] [told]]
        two_more_clicks
        check "D-[string map {` {} { } _} $name] R1 clicked, a rectangle begun, then $name (the door of a move or a copy: a key with its modifier, or the verb of Edit's entry and of the toolbar): the rectangle is given up at the door with the sentence, said once in the Command window; then a click on R1, a click beside it and Escape end as the same door does with nothing begun (no rectangle is stored at a click and lost after it)" \
            [list $was $mid [expr {[outcome] eq $ref}]] [list 1 [list 0 "$word: rectangle given up, as Escape does" 1] 1]
        tidy
    }
    # the context menu's `Move` and `Duplicate`: the right button raises the menu with a
    # polygon begun (the menu is answered by a stand-in)
    rename context_menu context_menu_2259
    set ::CTXN 0
    proc context_menu {args} { incr ::CTXN ; return $::CTX }
    foreach {n what bitn word} {16 move 32 Move 17 copy 64 Copy} {
        begin_case
        clickat 200 0
        key 80 1 ; hover 300 -200 ; clickat 300 -200 ; hover 380 -200 ; clickat 380 -200 ; hover 340 -160
        set was [bit 2048]
        set ::CTX $n ; set ::CTXN 0 ; set ::CIW {}
        lassign [scr 340 -160] sx sy ; set ::LAST [list $sx $sy]
        xschem callback .drw 4 $sx $sy 0 3 0 0
        xschem callback .drw 5 $sx $sy 0 3 0 1024
        update idletasks
        set mid [list $::CTXN [bit 2048] [bit $bitn] [line] [told]]
        hover 600 200 ; hover 620 220
        esc ; esc
        check "D-ctx-$n R1 clicked, a polygon begun, then the right button and the context menu's entry of a $what: the menu came, the polygon is given up (nothing of it is stored, then or after Escape), the $what is under way, the sentence is said once" \
            [list $was $mid [npoly] [under_way]] [list 1 [list 1 0 1 "$word: polygon given up" 1] 0 0]
        tidy
    }
    rename context_menu {} ; rename context_menu_2259 context_menu
}

# A DRAWING COMMAND THAT ONLY WAITS FOR ITS FIRST CLICK, OR RESTS BETWEEN TWO LINES: nothing
# is begun, so nothing is said; but left on, its next click would begin the shape under the
# move. It goes off at the door.
group Q {
    set ref [reference {key 109}]
    begin_case
    clickat 200 0
    key 114 ; hover 340 -160
    set was [list [bit 65536] [expr {([xschem get ui_state2] & 4) != 0}] [bit 2]]
    set ::CIW {}
    key 109
    set mid [list [bit 65536] [bit 32] [string match {*given up*} [line]] [told]]
    put_down
    check "Q1 R1 clicked, `r` (the Rectangle command waits for its first click; nothing is begun), then `m`: the command goes off with no word and the move is under way; the pointer moved, a click, Escape end as the same move with no command waiting (the click puts R1 down and begins no rectangle under the move)" \
        [list $was $mid [expr {[outcome] eq $ref}]] [list {1 1 0} {0 1 0 0} 1]
    tidy
    # the line command resting: a piece put down, one Escape (the command stays for the next)
    set rest {key 76 1 ; hover 600 -300 ; clickat 600 -300 ; hover 700 -300 ; clickat 700 -300 ; hover 700 -250 ; esc}
    set ref [reference {key 109} [concat $rest { ; esc}]]
    begin_case
    set l0 [nline]
    clickat 200 0
    eval $rest
    hover 340 -160
    set was [list [expr {[nline] - $l0}] [bit 4] [xschem get last_command]]
    set ::CIW {}
    key 109
    set mid [list [xschem get last_command] [bit 32] [string match {*given up*} [line]] [told]]
    put_down
    check "Q2 R1 clicked, Shift-L, a line drawn and one Escape (the line is stored and the Line command rests for the next one), then `m`: the command goes off with no word and the move is under way; the pointer moved, a click, Escape end as the same move after the same line with the command off (the click puts R1 down and begins no line under the move)" \
        [list $was $mid [expr {[outcome] eq $ref}]] [list {1 0 4} {0 1 0 0} 1]
    tidy
}

# THE STOCK KEYS (the settings the binary starts with: the key begins the shape at the
# pointer at once, `m` is the plain move)
group MS {
    set ref [reference {key 109} stock]
    foreach {thing steps b said} {
        rectangle {hover 300 -200 ; key 114  ; hover 340 -160} 2 {rectangle given up, as Escape does}
        polygon   {hover 300 -200 ; key 80 1 ; hover 380 -200 ; clickat 380 -200 ; hover 340 -160} 2048 {polygon given up}
        wire      {hover 300 -200 ; key 119  ; hover 340 -160} 1 {wire given up, as Escape does}
        line      {hover 300 -200 ; key 76 1 ; hover 340 -160} 4 {line given up, as Escape does}
    } {
        begin_case
        stock
        set s0 [sheetr]
        clickat 200 0
        eval $steps
        set was [bit $b]
        set ::CIW {}
        key 109
        set mid [list [bit $b] [bit 32] [line] [told]]
        put_down
        check "MS-$thing (the stock keys) R1 clicked, the key of the $thing command at 300 -200 (the $thing is begun there at once), then `m`: the $thing is given up at the key with the sentence, the move is under way; the pointer moved, a click, Escape end as the same move with nothing begun" \
            [list $was $mid [expr {[outcome] eq $ref}]] [list 1 [list 0 1 "Move: $said" 1] 1]
        tidy
    }
}

# THE SNAP WIRE, the seventh drawing door (issue 2259): its key (`s` with the user's keys,
# Shift-W with the stock keys) and `xschem snap_wire` (Tools > `Insert snap wire`) with a
# move or a copy under way
group SW {
    foreach {mover what bitn} {g_move move 32 g_copy copy 64} {
        foreach {name how} {{the key `s`} {key 115} {`xschem snap_wire`} {xschem snap_wire ; update idletasks}} {
            begin_case
            set s0 [sheetr]
            $mover
            set was [bit $bitn]
            set ::CIW {}
            eval $how
            set mid [list [under_way] [at_of R1] [selnames] [expr {[sheetr] eq $s0}] [xschem get modified] [line] [told]]
            hover 300 -200 ; clickat 300 -200 ; hover 380 -200 ; clickat 380 -200 ; hover 600 200 ; hover 620 220
            esc ; esc ; hover 640 240
            check "SW-$what-[string map {` {} { } _} $name] R1 on the pointer by the key of a $what, then $name: the $what is given up (R1 at its place and selected, the sheet as loaded, the title clean) with the sentence, said once in the Command window; then two clicks and Escape: a wire is drawn, R1 is still at its place, no device more, nothing is under way" \
                [list $was $mid [at_of R1] [expr {[xschem get instances] - [lindex $s0 0 0]}] [expr {[xschem get wires] > [llength [lindex $s0 0 1]]}] [under_way]] \
                [list 1 [list 0 {200 0} R1 1 0 "Snap wire: $what given up, as Escape does" 1] {200 0} 0 1 0]
            tidy
        }
    }
    # the stock keys: Shift-W
    begin_case
    stock
    set s0 [sheetr]
    clickat 200 0 ; key 109 ; hover 220 10 ; hover 240 30
    set was [bit 32]
    set ::CIW {}
    key 87 1
    set mid [list [under_way] [at_of R1] [selnames] [expr {[lindex [sheetr] 0 0] eq [lindex $s0 0 0]}] [line] [told]]
    hover 380 -200 ; clickat 380 -200 ; hover 600 200 ; hover 620 220
    esc ; esc ; hover 640 240
    check "SW-stock (the stock keys) R1 on the pointer by `m`, then Shift-W: the move is given up (R1 at its place and selected) with the sentence; then a click and Escape: R1 is still at its place and nothing is under way" \
        [list $was $mid [at_of R1] [under_way]] [list 1 [list 0 {200 0} R1 1 "Snap wire: move given up, as Escape does" 1] {200 0} 0]
    tidy
}

# A MOVE OR A COPY THAT ONLY WAITS FOR ITS CLICK, THEN THE KEY OF A DRAWING COMMAND. With
# `infix_interface` off the command's arm replaces the wait (row N2 and the K rows hold that
# profile). With it on the key begins the shape at once and the wait stayed up beside it:
# its click then began the move with the shape begun (after the stretch entry the rectangle
# was stored at its second click and gone at the pointer's next step). The wait goes off at
# the drawing command's door, with no word.
group QW {
    foreach {prof setup} {stock stock infix-on {set ::infix_interface 1}} {
        foreach {tag name door bit2} {
            stretch {Edit > `Move objects stretching attached wires`} {xschem move_objects stretch} 256
            move    {Edit > `Move objects`}                           {xschem move_objects}         256
            copy    {Edit > `Duplicate objects`}                      {xschem copy_objects}         2048
        } {
            begin_case
            eval $setup
            set r0 [nrect]
            clickat 200 0
            eval $door ; update idletasks
            set was [list [bit 65536] [expr {([xschem get ui_state2] & $bit2) != 0}]]
            hover 300 -200
            set ::CIW {}
            key 114
            set mid [list [bit 65536] [bit 2] [string match {*given up*} [line]] [told]]
            hover 340 -160 ; hover 380 -120 ; clickat 380 -120
            set stored [expr {[nrect] - $r0}]
            hover 600 200 ; hover 620 220
            set got [list $was $mid $stored [expr {[nrect] - $r0}] [under_way] [at_of R1]]
            esc ; esc
            set ::infix_interface 0
            check "QW-$prof-$tag ($prof: the key begins the shape at the pointer at once) R1 clicked, $name (it waits for its click), then `r` at 300 -200: the wait goes off with no word and the rectangle is begun; the click at 380 -120 is the rectangle's (it is stored, no move begins), the pointer moved: the rectangle is still there, nothing is under way and R1 is at its place" \
                $got [list {1 1} {0 1 0 0} 1 1 0 {200 0}]
            tidy
        }
    }
    # the key `m` with nothing selected waits too (the stock keys)
    begin_case
    stock
    set r0 [nrect]
    hover 250 -250 ; key 109
    set was [bit 65536]
    hover 300 -200 ; key 114
    set mid [list [bit 65536] [bit 2]]
    hover 240 20 ; hover 200 0 ; clickat 200 0 ; hover 240 30
    check "QW-stock-m (the stock keys) nothing selected, `m` (it asks for its object and waits), then `r` at 300 -200 and a click on R1: the wait went off at `r`, the click is the rectangle's second corner (it is stored) and picks nothing up: R1 is at its place, not selected, nothing is under way" \
        [list $was $mid [expr {[nrect] - $r0}] [under_way] [at_of R1] [selnames]] [list 1 {0 1} 1 0 {200 0} {}]
    tidy
}

group N {
    # a coordinate form is the replay's line: it gives nothing up
    begin_case
    g_move
    xschem line 900 900 950 900
    set mid [under_way]
    esc
    check "N1 (as before) R1 on the pointer by `m`, then the coordinate form `xschem line 900 900 950 900` (a line of a replay, no door of the rule): the move is still under way after it" \
        $mid 1
    tidy
    # nothing under way: the key says nothing about a move
    begin_case
    clickat 200 0
    key 114
    check "N2 (as before) R1 selected and nothing under way, `r`: no sentence about a move, R1 stays selected, the command waits" \
        [list [string match {*given up*} [line]] [selnames] [expr {([xschem get ui_state2] & 4) != 0}]] {0 R1 1}
    tidy
}

group L {
    if {[logfile] eq {}} {
        puts "skip: E2259-L rows, the lines of the session log -- the log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
    } else {
        proc logged_edit {} { key 119 ; hover 1000 -300 ; clickat 1000 -300 ; hover 1100 -300 ; clickat 1100 -300 ; esc ; esc }
        proc again {lines} {
            set lf [file join $::scratch replay_2259.log]
            set f [open $lf w] ; puts $f [join $lines \n] ; close $f
            begin_case
            set rc [replay_action_log_run $lf]
            update idletasks
            file delete -force $lf
            return $rc
        }
        foreach {tag k kst shape} {L1 114 0 {xschem rect *} L2 76 1 {xschem line *}} {
            begin_case
            set n0 [logsize]
            logged_edit
            g_move ; key $k $kst ; two_clicks
            esc ; esc
            set sess [list [sheetr] [nline]]
            xschem log_action {# end of the steps}
            set lines [loggained $n0]
            tidy
            set rc [again $lines]
            esc ; esc
            check "$tag a wire drawn, `m`, the key of a drawing command and two clicks, Escape: the session ends with R1 at its place and the shape on the sheet; its lines given again through the replay door (replay_action_log_run) on the bench as saved end on the same sheet, with nothing under way and no line of a move (the lines: $lines)" \
                [list [lindex $sess 0 0 2] $rc [expr {[list [sheetr] [nline]] eq $sess}] [under_way] [expr {[llength [lsearch -all -glob $lines $shape]] > 0}] [llength [lsearch -all -glob $lines {xschem move_objects*}]]] {{200 0} 1 1 0 1 0}
            xschem unselect_all ; xschem set_modify 0
        }
        # the other order of the two commands: the session and its replay end the same
        foreach {tag ending nmove what} {
            L3 {hover 380 -120 ; clickat 380 -120 ; hover 600 200 ; hover 620 220 ; esc} 1 {a click (R1 is put down) and Escape}
            L4 {hover 600 200 ; hover 620 220 ; esc}                                     0 {Escape (the move is given up)}
        } {
            begin_case
            set n0 [logsize]
            logged_edit
            clickat 200 0
            key 114 ; hover 300 -200 ; clickat 300 -200 ; hover 340 -160
            key 109 ; hover 360 -180 ; hover 370 -170
            eval $ending
            hover 640 240
            set sess [list [sheetr] [nline]]
            xschem log_action {# end of the steps}
            set lines [loggained $n0]
            tidy
            set rc [again $lines]
            esc ; esc
            check "$tag a wire drawn, R1 clicked, `r` and one click (a rectangle begun), `m`, then $what: the session's lines given again through the replay door on the bench as saved end on the session's sheet, with nothing under way; the log holds no line of a rectangle (none was stored) and $nmove line(s) of a move (the lines: $lines)" \
                [list $rc [expr {[list [sheetr] [nline]] eq $sess}] [under_way] [llength [lsearch -all -glob $lines {xschem rect*}]] [llength [lsearch -all -glob $lines {xschem move_objects*}]]] [list 1 1 0 0 $nmove]
            xschem unselect_all ; xschem set_modify 0
        }
        # the snap wire with a move under way
        begin_case
        set n0 [logsize]
        logged_edit
        g_move ; key 115
        hover 300 -200 ; clickat 300 -200 ; hover 380 -200 ; clickat 380 -200 ; hover 600 200 ; hover 620 220
        esc ; esc
        set sess [list [sheetr] [nline]]
        xschem log_action {# end of the steps}
        set lines [loggained $n0]
        tidy
        set rc [again $lines]
        esc ; esc
        check "L5 a wire drawn, `m`, the key of the snap wire and two clicks, Escape: the session ends with R1 at its place and the snap wire on the sheet; its lines given again through the replay door end on the same sheet, with nothing under way and no line of a move (the lines: $lines)" \
            [list [lindex $sess 0 0 2] $rc [expr {[list [sheetr] [nline]] eq $sess}] [under_way] [llength [lsearch -all -glob $lines {xschem move_objects*}]]] {{200 0} 1 1 0 0}
        xschem unselect_all ; xschem set_modify 0
        rename again {} ; rename logged_edit {}
    }
}

door_lib_end
finish
