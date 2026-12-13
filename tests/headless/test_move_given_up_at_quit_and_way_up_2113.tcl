# test_move_given_up_at_quit_and_way_up_2113.tcl -- issue 2113: with a block on the pointer in
# mid-move, File > Quit Xschem, the main window's close button (when it ends xschem) and the
# way up give the move up BEFORE their box, as a netlist and a save do (issue 2028)
# (doc/claude/issues/2113-*.md; the card
# `move-under-way-at-quit-the-close-button-and-the-way-up-is-put-down-and-yes-saves-it`,
# option `give-up`).
#
# The user's steps: a device clicked, `m`, the pointer moved, then the close button (or File >
# Quit Xschem, or Ctrl-e one level down). The device was put down where the pointer was, the
# box asked `Save changes ...?`, and `Yes` wrote the displaced device and its stretched wires
# into the cell's file (the rule of issue 1716). Now door_gives_up_in_hand() (src/callback.c)
# gives the move up first: in go_back() (src/actions.c) and, for Quit's road, in hierarchy_ask
# (src/xschem.tcl, `xschem give_up_under_way`). The box asks only about edits made before the
# move; with none, no box comes.
#
#   Q*  File > Quit Xschem (`quit_xschem`) and Ctrl-q: an edit, then a move by `m` or a drag
#       with Button-1 still held, answered Yes, No and Cancel (the corner answers as Cancel):
#       the sheet, the file on disk, the title and the autosave file, the sentence, the user's
#       next move of the pointer or the release, `u` and `U` against a hand list. With no edit
#       before the move: no box. A copy under way.
#   B*  the main window's close button (`main_window_close`), which takes Quit's road when it
#       ends xschem: with a display
#   U*  the way up (`xschem go_back`, and Ctrl-e with Button-1 still held) one level down, the
#       same way; other things selected ride along
#   C*  the memory undo, and fluid editing off (a plain move), at Quit and at the way up
#   X*  the autosave off; Quit pressed twice
#   W*  Ctrl-w and the close button with another tab open: the same rule
#   F*  a move's first live step at the place where the last move was given up
#   K*  what is as before: a symbol in hand at the way up and a block that was cut and taken
#       up again at Quit (both left in hand at a Cancel; at Yes the save gives the cut block
#       up, issue 2028: the user's own answer there). A script's way up (`xschem go_back 2`)
#       in mid-drag is row O13 of test_drag_abort_backup_1716.
#   L*  the session log (with --logdir): the way up with a move in hand writes its own line and
#       no line of a move; the lines a session wrote, given again on the bench as saved, end
#       on the session's level, sheet and file
#   P*  a move under way AND a polygon begun: the doors drop the polygon first, and the file of
#       a Yes, the `u` after a Cancel and the box with no edit are as with the move alone
#   R*  a wire or a line begun with a move also under way at Ctrl-w and Ctrl-n: one sentence
#       names both, the command goes off, the next two clicks draw nothing
#   T*  the tab menu's `Close tab` and File > `Close schematic` (with a display): the move is
#       given up before the engine's box; `xschem exit` typed keeps the rule of issue 1716
#   J*  the join with issues 2104, 2045, 2117 and 2107: Quit with the bench in two tabs, `u`
#       after the give-up, the session's lines given again; the log at the two close entries
#
# Quit must not end xschem here: the questions run for real (quit_ask_all, hierarchy_ask) and
# the carrying out (quit_carry) is counted and refused.
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R11-E-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name move_given_up_at_quit_and_way_up_2113
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]
source [file join [file dirname [info script]] door_in_hand_lib_2113.tcl]
## for row Z1 at the end: was an autosave file of an untitled sheet in the startup folder before this suite
set ::litter0 [file exists [file join [test_startup_dir] untitled~.sch]]

set SENT(move) {Move given up, as Escape does}
set SENT(copy) {Copy given up, as Escape does}
set BLK [file join $::scratch blk.sch]
set BLK0 [rbin $BLK]

# Quit's second pass is counted and refused: nothing is closed, saved again or dropped
rename quit_carry quit_carry_2113
proc quit_carry {plan} { lappend ::QC $plan ; return 0 }
set QC {}

# the gestures on the bench: R1 (200,0; a wire on its upper pin) clicked, then ...
# (the pointer goes in two steps: a live step is made when the pointer is at another grid
# point than at the step before, and the step before can be the last one of the case before)
proc g_move {} { clickat 200 0 ; key 109 ; hover 220 10 ; hover 240 30 }
proc g_hold {} { press 200 0 ; motion 220 20 ; motion 240 30 }
proc g_copy {} { clickat 200 0 ; key 99 ; hover 220 10 ; hover 240 30 }
# ... and in the block: R1 (100,0; a wire on each pin)
proc b_move {} { clickat 100 0 ; key 109 ; hover 120 10 ; hover 140 30 }
proc b_hold {} { press 100 0 ; motion 120 20 ; motion 140 30 }
proc b_copy {} { clickat 100 0 ; key 99 ; hover 120 10 ; hover 140 30 }
# the doors
proc d_quit {} { quit_xschem }
proc d_ctrlq {} { key 113 4 }
proc d_ctrlq_held {} { key 113 260 }
proc d_close {} { main_window_close }
proc d_up {} { xschem go_back }
proc d_ctrle {} { key 101 4 }
proc d_ctrle_held {} { key 101 260 }
proc aname {a} { expr {$a eq {} ? {Cancel} : [string totitle $a]} }
# the undo kind and fluid editing of the cases that follow (group C walks them)
set CFG_UNDO disk ; set CFG_FLUID 1
proc cfg_apply {} {
    set ::fluid_editing $::CFG_FLUID ; set ::fluid_enforce_invariants $::CFG_FLUID
    catch {xschem undo_type $::CFG_UNDO}
}

# ONE case at a door of Quit, on the bench with an edit made before the gesture
proc quit_case {tag gesture door ans} {
    begin_case
    cfg_apply
    edit
    xschem backup write
    set s0 [sheet] ; set t0 [titled] ; set b0 [bak] ; set w0 [xschem get wires]
    $gesture
    set was [under_way] ; set mid [expr {[sheet] ne $s0}]
    set ::ANSWER $ans ; set ::ASKED 0 ; set ::QC {} ; set ::CIW {}
    $door
    set a [aname $ans]
    check "$tag.0 an edit, then the gesture: it was under way[expr {$::CFG_FLUID ? { and the sheet was not the one drawn (the device beside its place)} : { (fluid editing off: a plain move)}}]" \
        [list $was [expr {$::CFG_FLUID ? $mid : 1}]] {1 1}
    check "$tag.1 $a: one box, about the edit made before; Quit's closing was [expr {$ans eq {} ? {not reached} : {reached once}}]" \
        [list $::ASKED [llength $::QC]] [list 1 [expr {$ans eq {} ? 0 : 1}]]
    check "$tag.2 $a: the sheet is the one drawn before the move (devices, every wire, R1 in its place), nothing under way" \
        [list [expr {[sheet] eq $s0}] [under_way]] {1 0}
    if {$ans eq {yes}} {
        check "$tag.3 Yes: the file on disk holds R1 where it was before the move and the wires of the sheet as drawn (3 and the edit)" \
            [list [infile_r1 $::TB] [infile_n $::TB] [xschem get modified]] {{200 0} 4 0}
    } else {
        check "$tag.3 $a: the file on disk is as it was saved; the title and the autosave file are as before the move" \
            [list [expr {[rbin $::TB] eq $::TB0}] [expr {[titled] eq $t0}] [expr {[bak] eq $b0}]] {1 1 1}
    }
    check "$tag.4 $a: the Command window was told once that the move was given up" [told] 1
    if {$ans eq {}} {
        check "$tag.5 Cancel: the status line says it" [line] $::SENT(move)
    }
    if {[string match *held $door] || $gesture eq {g_hold}} { release 240 30 } else { hover 300 90 }
    check "$tag.6 $a: the user's next action (the pointer moved, or the button released): nothing follows it" \
        [list [expr {[sheet] eq $s0}] [under_way]] {1 0}
    if {$ans eq {}} {
        # the undo list against a hand list: the own edit is the only step
        set walk {}
        ukey ; lappend walk [list [xschem get wires] [at_of R1]]
        ukey ; lappend walk [list [xschem get wires] [at_of R1]]
        Ukey ; lappend walk [list [xschem get wires] [at_of R1]]
        Ukey ; lappend walk [list [xschem get wires] [at_of R1]]
        check "$tag.7 Cancel, then `u`, `u`, `U`, `U`: the own edit goes, nothing, the edit again, nothing: the move left no step" \
            $walk [list [list [expr {$w0 - 1}] {200 0}] [list [expr {$w0 - 1}] {200 0}] [list $w0 {200 0}] [list $w0 {200 0}]]
    }
    xschem unselect_all
    put_back $::TB $::TB0
    xschem set_modify 0
}

group Q {
    foreach {gesture door} {g_move d_quit g_hold d_ctrlq_held} {
        foreach ans {yes no {}} {
            quit_case "Q-$gesture-[aname $ans]" $gesture $door $ans
        }
    }
    # nothing edited before the move: no box comes, and Quit goes on to its closing
    begin_case
    set s0 [sheet]
    g_move
    set was [under_way]
    set ::ANSWER {} ; set ::QC {}
    d_quit
    check "Q-clean.0 no edit, a move under way, File > Quit Xschem: no box; Quit's closing was reached once with nothing to save or drop" \
        [list $was $::ASKED $::QC] {1 0 {{}}}
    check "Q-clean.1 the sheet is the one drawn, clean, no autosave file; the file on disk is as saved" \
        [list [expr {[sheet] eq $s0}] [under_way] [titled] [expr {[rbin $::TB] eq $::TB0}]] {1 0 {0 0} 1}
    xschem unselect_all
    # a copy under way
    begin_case
    edit
    set s0 [sheet]
    g_copy
    set was [expr {([xschem get ui_state] & 64) != 0}]
    set ::ANSWER {} ; set ::CIW {}
    d_ctrlq
    check "Q-copy.0 an edit, a copy under way, Ctrl-q, Cancel: one box; the copy is given up, the sheet as drawn" \
        [list $was $::ASKED [expr {[sheet] eq $s0}] [under_way]] {1 1 1 0}
    check "Q-copy.1 the sentence, once" [list [line] [told]] [list $::SENT(copy) 1]
    xschem unselect_all ; xschem set_modify 0
}

group B {
    if {!$GUI} {
        puts "skip: B rows, the main window's close button -- its script asks the window manager's record and runs with a display"
    } else {
        foreach ans {yes {}} {
            quit_case "B-close-[aname $ans]" g_move d_close $ans
        }
    }
}

# ONE case at the way up, one level down in the block with an edit made before the gesture
proc up_case {tag gesture door ans} {
    begin_case
    cfg_apply
    set tb0 [sheet]
    down x1
    xschem zoom_full ; update idletasks
    edit
    set s0 [sheet] ; set w0 [xschem get wires]
    $gesture
    set was [under_way] ; set mid [expr {[sheet] ne $s0}]
    set ::ANSWER $ans ; set ::ASKED 0 ; set ::CIW {}
    $door
    set a [aname $ans]
    check "$tag.0 in the block, an edit, then the gesture: it was under way[expr {$::CFG_FLUID ? { and the sheet was not the one drawn} : { (fluid editing off: a plain move)}}]" \
        [list $was [expr {$::CFG_FLUID ? $mid : 1}]] {1 1}
    if {$ans eq {}} {
        check "$tag.1 Cancel: one box; still in the block, its sheet the one drawn before the move, nothing under way, the edit unsaved" \
            [list $::ASKED [at] [expr {[sheet] eq $s0}] [under_way] [xschem get modified]] {1 {1 blk.sch} 1 0 1}
        check "$tag.2 Cancel: the block's file is as it was saved" [expr {[rbin $::BLK] eq $::BLK0}] 1
    } elseif {$ans eq {yes}} {
        check "$tag.1 Yes: one box; up on the bench, which is as it was saved" \
            [list $::ASKED [at] [expr {[sheet] eq $tb0}] [under_way] [xschem get modified]] {1 {0 tb.sch} 1 0 0}
        check "$tag.2 Yes: the block's file holds R1 where it was before the move and the wires of the sheet as drawn (2 and the edit)" \
            [list [infile_r1 $::BLK] [infile_n $::BLK]] {{100 0} 3}
    } else {
        check "$tag.1 No: one box; up on the bench, which is as it was saved" \
            [list $::ASKED [at] [expr {[sheet] eq $tb0}] [under_way] [xschem get modified]] {1 {0 tb.sch} 1 0 0}
        check "$tag.2 No: the block's file is as it was saved" [expr {[rbin $::BLK] eq $::BLK0}] 1
    }
    check "$tag.3 [aname $ans]: the status line says that the move was given up, the Command window was told once" \
        [list [line] [told]] [list $::SENT(move) 1]
    if {[string match *held $door] || $gesture eq {b_hold}} { release 140 30 } else { hover 180 60 }
    if {$ans eq {}} {
        check "$tag.4 Cancel: the user's next action: nothing follows it" [list [expr {[sheet] eq $s0}] [under_way]] {1 0}
        set walk {}
        ukey ; lappend walk [list [xschem get wires] [at_of R1]]
        ukey ; lappend walk [list [xschem get wires] [at_of R1]]
        Ukey ; lappend walk [list [xschem get wires] [at_of R1]]
        check "$tag.5 Cancel, then `u`, `u`, `U`: the own edit goes, nothing, the edit again: the move left no step" \
            $walk [list [list [expr {$w0 - 1}] {100 0}] [list [expr {$w0 - 1}] {100 0}] [list $w0 {100 0}]]
    } else {
        check "$tag.4 [aname $ans]: the user's next action on the bench: nothing follows it" [list [expr {[sheet] eq $tb0}] [under_way]] {1 0}
    }
    xschem unselect_all
    put_back $::BLK $::BLK0
    xschem set_modify 0
}

group U {
    foreach {gesture door} {b_move d_up b_hold d_ctrle_held b_move d_ctrle} {
        foreach ans {yes no {}} {
            up_case "U-$gesture-$door-[aname $ans]" $gesture $door $ans
        }
    }
    # nothing edited before the move: no box, and up
    begin_case
    down x1
    xschem zoom_full ; update idletasks
    b_move
    set was [under_way]
    set ::CIW {}
    d_up
    check "U-clean.0 in the block, no edit, a move under way, the way up: no box; up on the bench; the block's file as saved" \
        [list $was $::ASKED [at] [under_way] [expr {[rbin $::BLK] eq $::BLK0}]] {1 0 {0 tb.sch} 0 1}
    check "U-clean.1 the sentence, once" [list [line] [told]] [list $::SENT(move) 1]
    xschem unselect_all
    # a copy under way
    begin_case
    down x1
    xschem zoom_full ; update idletasks
    edit
    set s0 [sheet]
    b_copy
    set was [expr {([xschem get ui_state] & 64) != 0}]
    set ::ANSWER {} ; set ::CIW {}
    d_up
    check "U-copy.0 in the block, an edit, a copy under way, the way up, Cancel: one box; the copy is given up, the sheet as drawn" \
        [list $was $::ASKED [at] [expr {[sheet] eq $s0}] [under_way]] {1 1 {1 blk.sch} 1 0}
    check "U-copy.1 the sentence, once" [list [line] [told]] [list $::SENT(copy) 1]
    xschem unselect_all ; xschem set_modify 0
    # other things selected ride along: R1, the pin p1 and the edit's wire, then `m`
    begin_case
    down x1
    xschem zoom_full ; update idletasks
    edit
    set s0 [sheet]
    xschem unselect_all
    xschem select instance [idx R1] ; xschem select instance [idx p1] ; xschem select wire [expr {[xschem get wires] - 1}]
    set sel0 [selnames]
    hover 100 0 ; key 109 ; hover 120 10 ; hover 140 30
    set was [under_way]
    set ::ANSWER {} ; set ::CIW {}
    d_up
    check "U-sel.0 three things selected (R1, a pin, a wire), `m`, the pointer moved, the way up, Cancel: all of it is back, and still selected" \
        [list $was [llength $sel0] [expr {[sheet] eq $s0}] [under_way] [expr {[selnames] eq $sel0}]] {1 3 1 0 1}
    xschem unselect_all ; xschem set_modify 0
}

group C {
    # the other undo kind, and fluid editing off (a plain move: nothing of it is on the sheet
    # before it ends)
    foreach {undo fluid} {memory 1 disk 0 memory 0} {
        set ::CFG_UNDO $undo ; set ::CFG_FLUID $fluid
        quit_case "C-$undo-fluid$fluid-quit-Cancel" g_move d_quit {}
        quit_case "C-$undo-fluid$fluid-quit-Yes" g_move d_quit yes
        up_case "C-$undo-fluid$fluid-up-Cancel" b_move d_up {}
        up_case "C-$undo-fluid$fluid-up-Yes" b_move d_up yes
    }
    set ::CFG_UNDO disk ; set ::CFG_FLUID 1
    cfg_apply
}

group X {
    # the autosave off: nothing is written beside the cell by the give-up either
    begin_case
    set ::autosave_backup 0
    down x1
    xschem zoom_full ; update idletasks
    edit
    set s0 [sheet] ; set side0 [beside]
    b_move
    set was [under_way]
    set ::ANSWER {} ; set ::CIW {}
    d_up
    check "X1 the autosave off, in the block, an edit, a move under way, the way up, Cancel: given up, the sheet as drawn, no file came or went beside the cells, the sentence once" \
        [list $was $::ASKED [at] [expr {[sheet] eq $s0}] [under_way] [expr {[beside] eq $side0}] [line] [told]] \
        [list 1 1 {1 blk.sch} 1 0 1 $::SENT(move) 1]
    xschem unselect_all ; xschem set_modify 0
    set ::autosave_backup 1
    # Quit pressed twice: the second press finds nothing in hand, says nothing more, asks the same
    begin_case
    edit
    set s0 [sheet]
    g_move
    set ::ANSWER {} ; set ::CIW {} ; set ::QC {}
    d_quit
    set ::ASKED 0
    d_quit
    check "X2 an edit, a move under way, File > Quit Xschem, Cancel, and File > Quit Xschem again, Cancel: the box again; the sheet as drawn; the sentence was said once in all" \
        [list $::ASKED [expr {[sheet] eq $s0}] [under_way] [told]] {1 1 0 1}
    xschem unselect_all ; xschem set_modify 0
}

group W {
    # Ctrl-w, and the close button when another tab is open: the same rule (the questions of
    # hierarchy_ask, whatever word they are asked with)
    begin_case
    edit
    xschem backup write
    set s0 [sheet] ; set b0 [bak]
    g_move
    set ::ANSWER {} ; set ::CIW {}
    set r [hierarchy_ask close]
    check "W1 the questions of Ctrl-w (hierarchy_ask with the word close), an edit, a move under way, Cancel: one box; the move is given up, the sheet as drawn, the autosave file as before the move, the sentence once" \
        [list $r $::ASKED [expr {[sheet] eq $s0}] [under_way] [expr {[bak] eq $b0}] [line] [told]] [list cancel 1 1 0 1 $::SENT(move) 1]
    xschem unselect_all ; xschem set_modify 0
    begin_case
    edit
    g_move
    set ::ANSWER yes ; set ::CIW {}
    set r [hierarchy_ask close]
    check "W2 the same, Yes: the sheet is saved at once as drawn before the move: the file holds R1 at its place and the wires of the sheet with the edit" \
        [list [expr {$r ne {cancel} && [dict get $r 0] eq {saved}}] [infile_r1 $::TB] [infile_n $::TB] [told]] {1 {200 0} 4 1}
    xschem unselect_all
    put_back $::TB $::TB0
    xschem set_modify 0
    begin_case
    g_move
    set ::ANSWER {} ; set ::CIW {}
    set r [hierarchy_ask close]
    check "W3 no edit, a move under way, the questions of Ctrl-w: no box; the move is given up and the sheet is clean" \
        [list [expr {$r ne {cancel}}] $::ASKED [under_way] [titled] [told]] {1 0 0 {0 0} 1}
    xschem unselect_all
    begin_case
    edit
    set s0 [sheet]
    g_move
    set ::ANSWER {} ; set ::CIW {}
    key 119 4
    check "W4 the key Ctrl-w, an edit, a move under way, Cancel: one box; the move is given up, the sheet as drawn and still in its window, the sentence once" \
        [list $::ASKED [at] [expr {[sheet] eq $s0}] [under_way] [told]] {1 {0 tb.sch} 1 0 1}
    xschem unselect_all ; xschem set_modify 0
    if {!$GUI} {
        puts "skip: W5 the close button with another tab open -- a tab needs a window: the row runs with a display"
    } else {
        set tabs0 $::tabbed_interface
        set ::tabbed_interface 1
        setup_tabbed_interface ; update
        begin_case
        .tabs.add invoke ; update
        set t2 [xschem get current_win_path]
        xschem new_schematic switch .drw ; update
        edit
        set s0 [sheet]
        g_move
        set ::ANSWER {} ; set ::CIW {} ; set ::ASKED_WORDS {}
        main_window_close
        check "W5 the main window's close button with another tab open (it closes only the tab), an edit, a move under way, Cancel: one box, the close's; the move is given up, the sheet as drawn, both tabs there, the sentence once" \
            [list $::ASKED [string match {*Save changes before closing?} [lindex $::ASKED_WORDS end]] [expr {[sheet] eq $s0}] [under_way] [llength [xschem windows]] [told]] {1 1 1 0 2 1}
        xschem unselect_all ; xschem set_modify 0
        catch {xschem new_schematic destroy $t2 {}} ; update
        catch {xschem new_schematic switch .drw} ; update
        set ::tabbed_interface $tabs0
    }
}

# A MOVE'S FIRST LIVE STEP AT THE PLACE WHERE THE LAST MOVE WAS GIVEN UP (move_objects(START)
# starts the step count at the move's own start; the pointer goes STRAIGHT there: one motion)
group F {
    begin_case
    edit
    clickat 200 0 ; key 109 ; hover 240 30
    esc
    xschem unselect_all
    clickat 200 0 ; key 109 ; hover 240 30
    check "F1 a move given up by Escape at 240,30; the device clicked again, `m`, the pointer straight to 240,30: the device follows" \
        [list [under_way] [at_of R1]] {1 {240 30}}
    esc
    xschem unselect_all ; xschem set_modify 0
    begin_case
    edit
    clickat 200 0 ; key 109 ; hover 240 30
    set ::ANSWER {} ; set ::QC {}
    d_quit
    xschem unselect_all
    clickat 200 0 ; key 109 ; hover 240 30
    set mid [at_of R1]
    clickat 240 30
    check "F2 a move given up at File > Quit Xschem (Cancel) at 240,30; the same move again, the pointer straight to 240,30, a click: the device follows and is put down there" \
        [list $mid [at_of R1] [under_way]] {{240 30} {240 30} 0}
    xschem unselect_all ; xschem set_modify 0
    begin_case
    set n0 [xschem get instances]
    clickat 200 0 ; key 99 ; hover 240 30
    esc
    xschem unselect_all
    clickat 200 0 ; key 99 ; hover 240 30 ; clickat 240 30
    set last [expr {[xschem get instances] - 1}]
    check "F3 a copy given up by Escape at 240,30; the same copy again, the pointer straight to 240,30, a click: the copy is put down THERE, not on the device it was copied from" \
        [list [expr {[xschem get instances] - $n0}] [lrange [xschem instance_coord $last] 2 3]] {1 {240 30}}
    esc ; esc
    xschem unselect_all ; xschem set_modify 0
}

group K {
    # a symbol in hand at the way up, Cancel: left in hand (it is given up at the Yes, issue 2028)
    begin_case
    down x1
    xschem zoom_full ; update idletasks
    edit
    set n0 [xschem get instances]
    hover 300 200
    xschem place_symbol devices/res.sym
    hover 320 220
    set was [bit 8192]
    set ::ANSWER {} ; set ::CIW {}
    d_up
    check "K2 (as before) a symbol in hand at the way up, Cancel: one box; it is still in hand, nothing is said" \
        [list $was $::ASKED [at] [bit 8192] [expr {[xschem get instances] - $n0}] [told]] {1 1 {1 blk.sch} 1 1 0}
    esc
    xschem unselect_all ; xschem set_modify 0
    # a block that was CUT and taken up again, in hand at Quit, Cancel: left in hand
    begin_case
    edit
    clickat 350 0 ; key 120 4 ; key 118 4 ; hover 380 60
    set was [list [bit 256] [has RD]]
    set ::ANSWER {} ; set ::CIW {} ; set ::QC {}
    d_quit
    check "K3 (as before) RD cut and taken up again, in hand at File > Quit Xschem, Cancel: one box; it is still in hand, nothing is said" \
        [list $was $::ASKED [bit 256] [has RD] [told]] {{1 1} 1 1 1 0}
    hover 350 0 ; clickat 350 0
    xschem unselect_all ; xschem set_modify 0
    # ... and Yes: the save gives the paste up (issue 2028; the user's answer on its Open 6) and
    # Quit goes on: the block is in no file
    begin_case
    edit
    clickat 350 0 ; key 120 4 ; key 118 4 ; hover 380 60
    set was [list [bit 256] [has RD]]
    set ::ANSWER yes ; set ::CIW {} ; set ::QC {}
    d_quit
    check "K4 (as before; the user's to decide) RD cut and taken up again, in hand at File > Quit Xschem, Yes: the save gives it up with its sentence, the file is saved without RD, and Quit goes on to its closing" \
        [list $was $::ASKED [told {Paste given up, as Escape does: the file is saved without it; paste or merge it again to place it}] \
             [regexp -all -line {\{name=RD } [rbin $::TB]] [llength $::QC]] {{1 1} 1 1 0 1}
    xschem unselect_all
    put_back $::TB $::TB0
    xschem set_modify 0
}

group L {
    if {[logfile] eq {}} {
        puts "skip: L rows, the lines of the session log -- the log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
    } else {
        begin_case
        down x1
        xschem zoom_full ; update idletasks
        edit
        b_move
        set ::ANSWER no
        set n0 [logsize]
        d_up
        set lines [loggained $n0]
        check "L1 the way up with a move in hand, No: the session log gains the way up's own line, once, and no line of a move" \
            [list [llength [lsearch -all -exact $lines {xschem go_back}]] [llength [lsearch -all -glob $lines {xschem move_objects*}]]] {1 0}
        xschem unselect_all ; xschem set_modify 0
        begin_case
        edit
        g_move
        set ::ANSWER {} ; set ::QC {}
        set n0 [logsize]
        d_quit
        set lines [loggained $n0]
        check "L2 File > Quit Xschem with a move in hand, Cancel: the session log gains no line of a move" \
            [llength [lsearch -all -glob $lines {xschem move_objects*}]] 0
        xschem unselect_all ; xschem set_modify 0
        # THE LOG GIVEN AGAIN ENDS WHERE THE SESSION ENDED. An edit that is in the log (a wire
        # drawn by `w` and two clicks), the move in hand, the door; then the lines the session
        # wrote, given again on the bench as saved
        proc logged_edit {} { key 119 ; hover 1000 -300 ; clickat 1000 -300 ; hover 1100 -300 ; clickat 1100 -300 ; esc ; esc }
        proc again {lines} { foreach l $lines { if {[string match {xschem *} $l] && ![string match {xschem exit*} $l]} { catch {uplevel #0 $l} } } }
        begin_case
        set n0 [logsize]
        logged_edit
        set s1 [sheet]
        g_move
        set ::ANSWER {} ; set ::QC {}
        d_quit
        set sess [sheet]
        xschem unselect_all
        set lines [loggained $n0]
        begin_case
        again $lines
        set rep [sheet]
        check "L3 a wire drawn by its key, a move in hand, File > Quit Xschem, Cancel: the session's sheet is the one with the wire alone, and the log's lines given again on the saved bench leave that sheet (the lines: $lines)" \
            [list [expr {$sess eq $s1}] [expr {$rep eq $sess}]] {1 1}
        xschem unselect_all ; xschem set_modify 0
        # the way up, Yes: the level, the bench, and the block's file
        begin_case
        set n0 [logsize]
        xschem unselect_all ; xschem select instance [idx x1] ; xschem descend ; xschem unselect_all
        xschem zoom_full ; update idletasks
        logged_edit
        b_move
        set ::ANSWER yes
        d_up
        set sess [list [at] [sheet] [infile_n $::BLK] [infile_r1 $::BLK]]
        set lines [loggained $n0]
        put_back $::BLK $::BLK0
        begin_case
        set ::ANSWER yes
        xschem unselect_all ; xschem select instance [idx x1]
        again $lines
        set rep [list [at] [sheet] [infile_n $::BLK] [infile_r1 $::BLK]]
        check "L4 in the block a wire drawn by its key, a move in hand, the way up, Yes: up, the block's file holds R1 in its place and the wire; the log's lines given again (x1 selected first) end on the same level, sheet and file (the lines: $lines)" \
            [list [lindex $sess 0] [lindex $sess 3] [lindex $sess 2] [expr {$rep eq $sess}]] {{0 tb.sch} {100 0} 3 1}
        xschem unselect_all
        put_back $::BLK $::BLK0
        xschem set_modify 0
    }
}

# A MOVE UNDER WAY AND A POLYGON BEGUN (Shift-P and three clicks while the block hangs on the
# pointer). Escape's road closes and stores a polygon begun before it comes to the move, with
# an undo step of the sheet in mid-move, and the block was then not back: the doors said the
# move was given up, `Yes` wrote the block displaced, and one level down `u` brought the
# mid-move sheet. The doors drop the polygon first by its own drop, and all comes out as with
# the move alone. The sentence names both and does not name Escape (Escape would have closed
# and stored the polygon).
set SENT(movepoly) {Move and polygon given up}
proc g_poly {} { key 80 1 ; hover 300 300 ; clickat 300 300 ; hover 400 400 ; clickat 400 400 ; hover 450 350 ; clickat 450 350 ; hover 420 320 }
proc npoly {} { xschem get polygons [xschem get rectcolor] }
# Since issue 2259 each of the two commands gives the other up at its key (a drawing key gives
# a move under way up, `m` gives a shape, a wire or a line begun up), so no key makes a move
# and a shape under way TOGETHER. A script still does: the device clicked, the shape begun
# by its key, THEN the move begun by `xschem move_objects start` at the pointer's place (proc
# `move_by_script`, door_in_hand_lib_2113.tcl; no door of the rule). Groups P and R make
# their state so; every expectation is as it was.
proc poly_then_move {x y} { clickat $x $y ; g_poly ; move_by_script ; hover 430 330 ; hover 440 340 }
proc said {s} { expr {[lsearch -exact $::CIW $s] >= 0} }
group P {
    begin_case
    edit
    poly_then_move 200 0
    set was [list [bit 32] [bit 2048]]
    set ::ANSWER yes ; set ::CIW {} ; set ::QC {}
    d_ctrlq
    check "P1 an edit, a move under way and a polygon begun, Ctrl-q, Yes: one box; the FILE holds R1 at its place, the wires of the sheet with the edit and no polygon; one sentence names both" \
        [list $was $::ASKED [infile_r1 $::TB] [infile_n $::TB] [regexp -all -line {^P } [rbin $::TB]] [told] [said $::SENT(movepoly)]] {{1 1} 1 {200 0} 4 0 1 1}
    xschem unselect_all
    put_back $::TB $::TB0
    xschem set_modify 0
    begin_case
    set s0 [sheet]
    edit
    set s1 [sheet]
    poly_then_move 200 0
    set ::ANSWER {} ; set ::CIW {}
    key 119 4
    check "P2 the same state, Ctrl-w, Cancel: one box; neither is in hand, no polygon is stored, the sheet is the one with the edit, the status line says it" \
        [list $::ASKED [at] [under_way] [bit 2048] [npoly] [expr {[sheet] eq $s1}] [line] [told]] [list 1 {0 tb.sch} 0 0 0 1 $::SENT(movepoly) 1]
    ukey
    set u1 [expr {[sheet] eq $s0}]
    ukey
    check "P3 then u, and u again: the first takes the edit made before the move, the second finds nothing (never the sheet in mid-move)" \
        [list $u1 [expr {[sheet] eq $s0}] [npoly]] {1 1 0}
    xschem unselect_all ; xschem set_modify 0
    begin_case
    down x1
    xschem zoom_full ; update idletasks
    set s0 [sheet]
    edit
    set s1 [sheet]
    poly_then_move 100 0
    set was [list [bit 32] [bit 2048]]
    set ::ANSWER {} ; set ::CIW {}
    d_up
    check "P4 one level down, an edit, a move under way and a polygon begun, the way up, Cancel: one box; still in the block, neither in hand, the sheet is the one with the edit, the status line says it" \
        [list $was $::ASKED [at] [under_way] [bit 2048] [npoly] [expr {[sheet] eq $s1}] [line] [told]] [list {1 1} 1 {1 blk.sch} 0 0 0 1 $::SENT(movepoly) 1]
    ukey
    set u1 [expr {[sheet] eq $s0}]
    ukey
    check "P5 then u, and u again: the first takes the edit made before the move, the second finds nothing (never the sheet in mid-move)" \
        [list $u1 [expr {[sheet] eq $s0}] [npoly]] {1 1 0}
    xschem unselect_all ; xschem set_modify 0
    begin_case
    down x1
    xschem zoom_full ; update idletasks
    poly_then_move 100 0
    set ::ANSWER {} ; set ::CIW {}
    d_up
    check "P6 one level down, no edit, a move under way and a polygon begun, the way up: no box; up on the bench, the bench clean, the block's file as it was, the sentence once" \
        [list $::ASKED [at] [titled] [expr {[rbin $::BLK] eq $::BLK0}] [told] [said $::SENT(movepoly)]] {0 {0 tb.sch} {0 0} 1 1 1}
    xschem unselect_all
    begin_case
    poly_then_move 200 0
    set ::ANSWER {} ; set ::CIW {} ; set ::QC {}
    d_ctrlq
    check "P7 no edit, a move under way and a polygon begun, Ctrl-q: no box (Quit goes on); the sheet is clean, R1 at its place, nothing in hand" \
        [list $::ASKED [llength $::QC] [under_way] [bit 2048] [titled] [at_of R1] [npoly] [told]] {0 1 0 0 {0 0} {200 0} 0 1}
    xschem unselect_all
    # the same drop at the doors of issue 2028 (a netlist, a save): the call a script makes
    begin_case
    set s0 [sheet]
    edit
    set s1 [sheet]
    poly_then_move 200 0
    set ::CIW {}
    set r [xschem give_up_under_way]
    ukey
    check "P8 the same state, the give-up of a netlist's door (xschem give_up_under_way): it answers a move; then u takes the edit made before the move, no polygon was stored" \
        [list $r [under_way] [bit 2048] [expr {[sheet] eq $s0}] [npoly]] {1 0 0 1 0}
    xschem unselect_all ; xschem set_modify 0
}

# A WIRE OR A LINE BEGUN WITH A MOVE ALSO UNDER WAY AT Ctrl-w AND AT Ctrl-n (the doors of
# hierarchy_ask, the open and the clear in place): as at the way up, one sentence names both
# and the wire or line command goes off; the user's next two clicks draw nothing
group R {
    foreach {k keys b} {wire {key 119} 1 line {key 76 1} 4} {
        foreach {dn d} {Ctrl-w {key 119 4} Ctrl-n {key 110 4}} {
            begin_case
            edit
            set s1 [sheet]
            clickat 200 0
            eval $keys ; hover 300 300 ; clickat 300 300 ; hover 400 300
            move_by_script ; hover 430 330 ; hover 440 340
            set was [list [bit 32] [bit $b]]
            set ::ANSWER {} ; set ::CIW {}
            eval $d
            check "R-$k-$dn-1 an edit, R1 clicked, a $k begun, then the move begun by a script (a move under way), $dn, Cancel: one box; neither is in hand, the $k command is off, the sheet is the one with the edit, one sentence names both" \
                [list $was $::ASKED [at] [under_way] [bit $b] [xschem get last_command] [expr {[sheet] eq $s1}] [line] [told]] \
                [list {1 1} 1 {0 tb.sch} 0 0 0 1 "Move and $k given up, as Escape does" 1]
            hover 500 300 ; clickat 500 300 ; hover 600 300 ; clickat 600 300 ; hover 620 320
            check "R-$k-$dn-2 the user's next two clicks: nothing is drawn, nothing hangs on the pointer" \
                [list [expr {[sheet] eq $s1}] [bit $b] [under_way]] {1 0 0}
            esc ; esc
            xschem unselect_all ; xschem set_modify 0
        }
    }
}

# THE TAB MENU'S `Close tab` AND File > `Close schematic` (the hand's two doors of `xschem
# exit`, whose box has OK and Cancel and cannot save): a move under way is given up before
# the box, as Ctrl-w gives it up in the same tab. It was put down: the box came also when
# nothing was edited before, and its Cancel left the block displaced with one more undo step.
# `xschem exit` typed or run by a script is not touched (rows K of
# test_drag_abort_backup_1716.tcl).
group T {
    if {!$GUI} {
        puts "skip: T1 to T7 the tab menu's `Close tab` and File > `Close schematic` -- a tab and a menu need a window: the rows run with a display"
    } else {
        set tabs0 $::tabbed_interface
        set ::tabbed_interface 1
        setup_tabbed_interface ; update
        rename ::tk_messageBox ::t_real_mb
        proc ::tk_messageBox {args} { lappend ::MBX [dict get $args -message] ; return $::MBANS }
        proc t_one_tab {} {
            foreach w [xschem windows] {
                set p [lindex $w 0]
                if {$p eq {.drw}} continue
                catch {xschem new_schematic switch $p {} 0}
                catch {xschem set_modify 0}
                catch {xschem new_schematic destroy $p {} 0}
            }
            catch {xschem new_schematic switch .drw} ; update
        }
        t_one_tab
        set DOORS [list {the tab menu's `Close tab`} {tab_ctx_cmd .tabs.x0 close} {File > `Close schematic`} {.menubar.file invoke {Close schematic}}]
        set n 0
        foreach {dn d} $DOORS {
            # with an edit before: the box, Cancel
            begin_case
            .tabs.add invoke ; update
            set t2 [xschem get current_win_path]
            xschem new_schematic switch .drw ; update
            set s0 [sheet]
            edit
            set s1 [sheet]
            g_move
            set ::MBX {} ; set ::MBANS cancel ; set ::CIW {}
            eval $d ; update
            check "T[incr n] an edit, a move under way, $dn, Cancel: one box, the engine's; the move is given up, the sheet is the one with the edit, both tabs there, the sentence once" \
                [list [llength $::MBX] [string match {*UNSAVED data: want to exit?} [lindex $::MBX 0]] [under_way] [expr {[sheet] eq $s1}] [llength [xschem windows]] [told] [said $::SENT(move)]] {1 1 0 1 2 1 1}
            ukey
            check "T[incr n] then u: it takes the edit made before the move and nothing else" [expr {[sheet] eq $s0}] 1
            xschem unselect_all ; xschem set_modify 0
            t_one_tab
            # nothing edited before: what the door does without a move, and with one
            set got {}
            foreach mv {0 1} {
                begin_case
                .tabs.add invoke ; update
                set t2 [xschem get current_win_path]
                xschem new_schematic switch .drw ; update
                if {$mv} { g_move }
                set ::MBX {} ; set ::MBANS cancel ; set ::CIW {}
                eval $d ; update
                lappend got [list [llength $::MBX] [llength [xschem windows]] [xschem get modified]]
                if {$mv} { set t [told] }
                xschem unselect_all ; xschem set_modify 0
                t_one_tab
            }
            puts "note: $dn, nothing edited (boxes, tabs left, the title's mark): without a move [lindex $got 0], with one [lindex $got 1]"
            check "T[incr n] nothing edited, a move under way, $dn: no box, and the tab closes as it does with no move under way (boxes, tabs left, the title's mark: without, with); the sentence once" \
                [list [lindex $got 1] [expr {[lindex $got 0] eq [lindex $got 1]}] $t] [list {0 1 0} 1 1]
        }
        # `xschem exit` typed or run by a script is not one of the hand's doors: the old rule
        begin_case
        .tabs.add invoke ; update
        xschem new_schematic switch .drw ; update
        edit
        set s1 [sheet]
        g_move
        set ::MBX {} ; set ::MBANS cancel ; set ::CIW {}
        xschem exit ; update
        check "T7 (as before) an edit, a move under way, `xschem exit` typed, Cancel: one box; the move is ended as its click would (the block is put down where the pointer is), no sentence of a give-up" \
            [list [llength $::MBX] [under_way] [expr {[sheet] eq $s1}] [llength [xschem windows]] [told]] {1 0 0 2 0}
        xschem unselect_all ; xschem set_modify 0
        t_one_tab
        rename ::tk_messageBox {} ; rename ::t_real_mb ::tk_messageBox
        set ::tabbed_interface $tabs0
        setup_tabbed_interface ; update
    }
}

# THE JOIN OF THE ELEVENTH ROUND (J_HAND): this issue's give-up where it meets issue 2104 (the
# box of a Quit names its tab when two tabs hold one bench), issues 2045 and 2117 (`u` and the
# session log) and issue 2107 (File > `Close schematic` is the proc close_schematic_entry).
#   J1 to J4  the bench in two tabs, an edit and then a move in hand in the first, File > Quit
#             Xschem: the move is given up before the box that names the tab; Cancel, then `u`:
#             the edit goes and nothing else; the session's lines given again on the saved
#             bench end on the session's sheet; Yes: the file holds R1 in its place
#   J5, J6    the session log's lines for File > `Close schematic` and the tab menu's `Close
#             tab` answered Cancel at the engine's box with a move in hand: what they are with
#             no move in hand, and no line of a move
#   J7        the move in hand in the tab Quit is NOT pressed in: given up before that tab's
#             box, and left in hand when the Quit is cancelled before it comes to that tab
#   J8        the road of issues 2096 and 2098 with a move in hand: the autosave file written
#             at the `No` is of the sheet as drawn before the move
#   J9        the tab menu's `Close tab` on the OTHER tab: the move in the tab in front stays
proc j_edit {} { key 119 ; hover 1000 -300 ; clickat 1000 -300 ; hover 1100 -300 ; clickat 1100 -300 ; esc ; esc }
proc j_again {lines} { foreach l $lines { if {[string match {xschem *} $l] && ![string match {xschem exit*} $l]} { catch {uplevel #0 $l} } } }
group J {
    if {!$GUI} {
        puts "skip: J1 to J9 two tabs on one bench, a tab and a menu need a window: the rows run with a display"
    } else {
        set tabs0 $::tabbed_interface
        set ::tabbed_interface 1
        setup_tabbed_interface ; update
        rename ::tk_messageBox ::j_real_mb
        proc ::tk_messageBox {args} { lappend ::MBX [dict get $args -message] ; return $::MBANS }
        # the bench in a second tab (the box `Already open` answered OK); the first in front
        proc j_two_tabs {} {
            t_one_tab
            begin_case
            set ::MBX {} ; set ::MBANS ok
            xschem new_schematic create {} $::TB ; update
            set t2 [xschem get current_win_path]
            xschem new_schematic switch .drw ; update
            return $t2
        }
        set t2 [j_two_tabs]
        set n0 [logsize]
        set s0 [sheet]
        j_edit
        set s1 [sheet]
        g_move
        set was [under_way]
        set ::ANSWER {} ; set ::QC {} ; set ::CIW {} ; set ::ASKED 0 ; set ::ASKED_WORDS {}
        d_quit ; update
        check "J1 the bench in two tabs, a wire drawn and then a move in hand in the first, File > Quit Xschem, Cancel: ONE box, about the wire, and it names this tab (issue 2104's line); the move was given up before it: nothing in hand, the sheet is the one with the wire, the sentence once and in the status line; both tabs stand (a second tab; a move was in hand; boxes; the box names the tab; in hand; the sheet; told; the status line; tabs; Quit's closing reached)" \
            [list [expr {$t2 ne {.drw}}] $was $::ASKED [string match "*It is the sheet of tab \\\[*\\\], the tab in front*" [lindex $::ASKED_WORDS 0]] \
                  [under_way] [expr {[sheet] eq $s1}] [told] [line] [llength [xschem windows]] [llength $::QC]] \
            [list 1 1 1 1 0 1 1 $::SENT(move) 2 0]
        ukey
        set sess [sheet]
        check "J2 then `u`: the wire goes and nothing else: the step is the one before the thing that was in hand, the sheet is the bench as saved, nothing is in hand" \
            [list [expr {$sess eq $s0}] [under_way]] {1 0}
        if {[logfile] eq {}} {
            puts "skip: J3 the session's lines given again -- the log is off here (--nolog); the row runs with --logdir and on the display lane of the full regression"
        } else {
            set lines [loggained $n0]
            xschem unselect_all ; xschem set_modify 0
            t_one_tab
            begin_case
            j_again $lines
            set rep [sheet]
            check "J3 the lines that session wrote (the wire, no line of a move, `u`'s own line), given again on the bench as saved, end on the session's sheet (no line of a move; one `xschem undo`; the replay's sheet is the session's; the lines: $lines)" \
                [list [llength [lsearch -all -glob $lines {xschem move_objects*}]] [llength [lsearch -all -exact $lines {xschem undo}]] [expr {$rep eq $sess}]] {0 1 1}
        }
        xschem unselect_all ; xschem set_modify 0
        # the same Quit answered Yes: the save is of the sheet as drawn before the move
        set t2 [j_two_tabs]
        j_edit
        g_move
        set ::ANSWER yes ; set ::QC {} ; set ::CIW {} ; set ::ASKED 0 ; set ::ASKED_WORDS {}
        d_quit ; update
        check "J4 the same, Yes: one box, the one that names the tab; the file on disk holds R1 where it was before the move and the wires of the sheet as drawn (3 and the wire); Quit's closing is reached once (boxes; the box names the tab; R1 in the file; wires in the file; the mark; told; Quit's closing)" \
            [list $::ASKED [string match "*It is the sheet of tab \\\[*\\\], the tab in front*" [lindex $::ASKED_WORDS 0]] \
                  [infile_r1 $::TB] [infile_n $::TB] [xschem get modified] [told] [llength $::QC]] \
            [list 1 1 {200 0} 4 0 1 1]
        xschem unselect_all
        put_back $::TB $::TB0
        xschem set_modify 0
        # THE MOVE IN HAND IN THE TAB QUIT IS NOT PRESSED IN: the second tab has an edit of its
        # own and is in front; the first holds the wire and R1 on the pointer. Quit asks the tab
        # in front first: a Cancel there never comes to the first tab, whose move stays in
        # hand. Answered No, Quit goes on to the first tab and gives its move up before that
        # tab's box (hierarchy_ask runs for each tab it asks about)
        set t2 [j_two_tabs]
        xschem new_schematic switch $t2 ; update
        xschem wire 3000 3000 3100 3000
        xschem new_schematic switch .drw ; update
        j_edit
        set s1 [sheet]
        g_move
        set was [under_way]
        xschem new_schematic switch $t2 ; update
        set ::ANSWER {} ; set ::QC {} ; set ::CIW {} ; set ::ASKED 0 ; set ::ASKED_WORDS {}
        d_quit ; update
        set c1 [list $::ASKED [told]]
        xschem new_schematic switch .drw ; update
        lappend c1 [under_way]
        xschem new_schematic switch $t2 ; update
        set ::ANSWER no ; set ::QC {} ; set ::CIW {} ; set ::ASKED 0 ; set ::ASKED_WORDS {}
        d_quit ; update
        set c2 [list $::ASKED [told] [llength $::QC] [xschem get current_win_path]]
        set named {}
        foreach w $::ASKED_WORDS { set k {} ; regexp {It is the sheet of tab \[([0-9]+)\], the tab in front} $w -> k ; lappend named $k }
        xschem new_schematic switch .drw ; update
        check "J7 the bench in two tabs, the second in front with an edit of its own, a wire and then A MOVE IN HAND IN THE FIRST; File > Quit Xschem in the second. Cancel at its first box: one box, nothing said, and the first tab's move is still in hand (it was not asked about). The Quit again, No and No: two boxes, each names its own tab; the first tab's move was given up before its box, the sentence once; back in the first tab nothing is in hand, the sheet is the one with the wire and the sentence stands in its status line (a move was in hand; Cancel: {boxes, told, the move in hand}; No, No: {boxes, told, Quit's closing, the tab in front}; the two boxes name two tabs; in the first tab: in hand, the sheet, the status line)" \
            [list $was $c1 $c2 [expr {[llength $named] == 2 && [lindex $named 0] ne {} && [lindex $named 1] ne {} && [lindex $named 0] ne [lindex $named 1]}] \
                  [under_way] [expr {[sheet] eq $s1}] [line]] \
            [list 1 {1 0 1} [list 2 1 1 $t2] 1 0 1 $::SENT(move)]
        foreach w [list $t2 .drw] { xschem new_schematic switch $w ; update ; xschem unselect_all ; xschem set_modify 0 }
        # THE ROAD WITH ISSUES 2096 AND 2098: the second tab deleted V1 and SAVED the bench; the
        # first tab then draws a wire and takes R1 on the pointer; File > Quit Xschem there. The
        # move is given up before the box that names the tab; Yes; issue 2096's question (the
        # other tab saved the file since this tab read it); No: the Quit stops and issue 2098
        # writes this tab's autosave file: of the sheet as drawn BEFORE the move
        set t2 [j_two_tabs]
        xschem new_schematic switch $t2 ; update
        xschem unselect_all ; xschem select instance [idx V1] ; xschem delete ; xschem unselect_all
        set sv [xschem save] ; update
        xschem new_schematic switch .drw ; update
        j_edit
        set s1 [sheet]
        g_move
        set was [under_way]
        rename ask_save j_held_ask_save
        proc ask_save {args} { incr ::ASKED ; lappend ::ASKED_WORDS [lindex $args 0] ; set a [lindex $::J_ANS 0] ; set ::J_ANS [lrange $::J_ANS 1 end] ; return $a }
        set ::J_ANS {yes no} ; set ::QC {} ; set ::CIW {} ; set ::ASKED 0 ; set ::ASKED_WORDS {}
        # as a hand: issue 2096's question is asked of a hand, not of a script or a line on the
        # pipe (the suites of issues 2096 to 2098 press their doors the same way)
        set had [info exists ::cli_opt_pipe] ; if {$had} { set p0 $::cli_opt_pipe }
        set ::cli_opt_pipe 0
        set m [typed_mark_on]
        catch { d_quit }
        typed_mark_off $m
        if {$had} { set ::cli_opt_pipe $p0 } else { unset -nocomplain ::cli_opt_pipe }
        update
        rename ask_save {} ; rename j_held_ask_save ask_save
        check "J8 the bench in two tabs, the second deleted V1 and SAVED; in the first a wire and then a move in hand, File > Quit Xschem: the move is given up before the first box, which names this tab; Yes; then the question of issue 2096 (the other tab saved the file); No: the Quit stops, nothing is closed, the cell is as the second tab saved it, and the autosave file issue 2098 writes holds R1 IN ITS PLACE and the wire: the sheet as drawn before the move (the other tab's save; a move was in hand; boxes; the first names the tab; the second is issue 2096's; Quit's closing; in hand; the sheet; told; V1 in the cell; {R1, wires} in the autosave file)" \
            [list $sv $was $::ASKED [string match "*It is the sheet of tab \\\[*\\\], the tab in front*" [lindex $::ASKED_WORDS 0]] \
                  [string match {Another tab or window of this xschem has saved '*' since this tab read it.*} [lindex $::ASKED_WORDS 1]] \
                  [llength $::QC] [under_way] [expr {[sheet] eq $s1}] [told] [regexp -all -line {\{name=V1 } [rbin $::TB]] \
                  [expr {[file exists $::TBB] ? [list [infile_r1 $::TBB] [infile_n $::TBB]] : {nofile}}]] \
            [list 1 1 2 1 1 0 0 1 1 0 {{200 0} 4}]
        foreach w [list $t2 .drw] { xschem new_schematic switch $w ; update ; xschem unselect_all ; xschem set_modify 0 }
        put_back $::TB $::TB0
        # THE TAB MENU'S `Close tab` ON THE OTHER TAB while a move is in hand in the tab in front
        # (tab_ctx_cmd switches to the tab it closes, gives up what is in hand THERE, closes it
        # and comes back): the move in the tab in front is not that door's to give up
        proc j_tabbut {w} { set tb {} ; foreach b [winfo children .tabs] { if {![catch {$b cget -command} c] && [lindex $c 3] eq $w} { set tb $b } } ; return $tb }
        set got {}
        foreach other {0 1} {
            t_one_tab
            begin_case
            .tabs.add invoke ; update
            set t2 [xschem get current_win_path]
            # the new tab is the untitled buffer: with the autosave on, an edit there writes
            # `untitled~.sch` into the startup directory, which stays after the tab (row G1 of
            # test_no_untitled_litter, seen only under the regression's driver); the row asks
            # for the box of a tab that holds an edit, not for its autosave file
            if {$other} { set ::autosave_backup 0 ; xschem wire 3000 3000 3100 3000 ; set ::autosave_backup 1 }
            xschem new_schematic switch .drw ; update
            edit
            set s1 [sheet]
            g_move
            set mid [sheet]
            set ::MBX {} ; set ::MBANS cancel ; set ::CIW {}
            tab_ctx_cmd [j_tabbut $t2] close ; update
            set r [list [llength $::MBX] [llength [xschem windows]] [xschem get current_win_path] [under_way] [expr {[sheet] eq $mid}] [told]]
            hover 300 90
            lappend r [at_of R1]
            esc
            lappend r [under_way] [expr {[sheet] eq $s1}]
            lappend got $r
            foreach w [xschem windows] { catch {xschem new_schematic switch [lindex $w 0] {} 0} ; catch {xschem unselect_all} ; catch {xschem set_modify 0} }
        }
        check "J9 an edit and a move in hand in the tab in front, the tab menu's `Close tab` ON THE OTHER TAB: that tab closes with no box when it holds no edit, and asks the engine's box when it does (Cancel: it stays); the move in the tab in front is NOT given up: still in hand, the sheet as in mid-move, nothing said; the pointer moved: the block follows; Escape: nothing in hand, the sheet is the one with the edit (for the other tab clean, then edited: boxes, tabs, the tab in front, in hand, the sheet in mid-move, told, R1 after the pointer moved, in hand after Escape, the sheet)" \
            $got [list {0 1 .drw 1 1 0 {300 90} 0 1} {1 2 .drw 1 1 0 {300 90} 0 1}]
        # the session log at the hand's two doors of `xschem exit`, the box answered Cancel
        if {[logfile] eq {}} {
            puts "skip: J5 J6 the session log's lines at File > `Close schematic` and the tab menu's `Close tab` -- the log is off here (--nolog); the rows run with --logdir and on the display lane of the full regression"
        } else {
            set n 4
            foreach {dn d} [list {File > `Close schematic`} {.menubar.file invoke {Close schematic}} {the tab menu's `Close tab`} {tab_ctx_cmd .tabs.x0 close}] {
                set got {}
                foreach mv {0 1} {
                    t_one_tab
                    begin_case
                    .tabs.add invoke ; update
                    xschem new_schematic switch .drw ; update
                    edit
                    if {$mv} { g_move }
                    set ::MBX {} ; set ::MBANS cancel ; set ::CIW {}
                    set n0 [logsize]
                    eval $d ; update
                    # the click that took R1 writes its own line (`xschem select_at`) when the next
                    # line is written: it is the click's, not the door's, and is left out here
                    set new {}
                    foreach l [loggained $n0] { if {![string match {xschem select_at *} $l]} { lappend new $l } }
                    lappend got [list [llength $::MBX] [under_way] [llength [xschem windows]] $new]
                    xschem unselect_all ; xschem set_modify 0
                }
                check "J[incr n] an edit, $dn, Cancel at the engine's box, with the session log on: with a move in hand the door's press writes into the log what it writes with none (no line of a move, and the give-up wrote no line that takes the entry's own away); one box, nothing in hand afterwards, both tabs there (boxes; in hand; tabs; {boxes, in hand, tabs, the door's lines} the same without a move and with one; lines of a move; with one: [lindex $got 1])" \
                    [list [lindex [lindex $got 1] 0] [lindex [lindex $got 1] 1] [lindex [lindex $got 1] 2] [expr {[lindex $got 0] eq [lindex $got 1]}] \
                          [llength [lsearch -all -glob [lindex [lindex $got 1] 3] {xschem move_objects*}]]] {1 0 2 1 0}
            }
        }
        t_one_tab
        rename ::tk_messageBox {} ; rename ::j_real_mb ::tk_messageBox
        set ::tabbed_interface $tabs0
        setup_tabbed_interface ; update
    }
}

## Z1: this suite keeps the autosave on (its rows read the folder beside the bench), so an edit of an
## untitled sheet would leave `untitled~.sch` in the startup folder, where only the last case of a whole
## regression looks (row G1 of test_no_untitled_litter); the row of the join that drew in a new empty tab
## did that once
group Z {
    check "Z1 THIS SUITE LEAVES NO AUTOSAVE FILE OF AN UNTITLED SHEET IN ITS STARTUP FOLDER (one that stood there before is not its own)" \
        [expr {$::litter0 || ![file exists [file join [test_startup_dir] untitled~.sch]]}] 1
}

rename quit_carry {} ; rename quit_carry_2113 quit_carry
door_lib_end
finish
