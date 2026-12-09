# test_in_hand_costs_one_step_2049.tcl -- issue 2049: something in hand at the way down into
# a block costs the one undo step it took, and the rest of the list is kept
# (doc/claude/issues/2049-*.md; the card
# `something-in-hand-at-the-way-down-still-empties-the-undo-list`, option `one-step`).
#
# A symbol, a text or a pin being placed, and a copy that hangs after Ctrl-v, are not written
# by the way down and do not come back (issues 1956, 2005). The step each took when it started
# would show nothing at `u`, so issue 2008 gave the whole list up. Now undo_park_level()
# (src/save.c) takes that one step back, as Escape does (undo_gesture_drop()), and puts the
# rest of the list aside as for any look. A block that was CUT and hangs comes back put down:
# its step is kept, at every door, and `u` takes the block off.
#
# Every group runs with the undo on disk and in memory.
#   H*  a symbol in hand: typed way down, the form's road; with steps that could be redone;
#       with no edit before; on a saved sheet
#   T*  a text in hand (the form's road); a pin in hand comes back put down by that road, with
#       its step
#   C*  a copy that hangs after Ctrl-v: typed way down, the form's road
#   X*  a block that was cut and hangs: the same list by the typed way down as by the form
#   I*  what is in hand and what is selected after the way down and right after the way up
#       (a symbol, a text, a copy): nothing
#   M*  a move under way at a typed way down: the list is not kept, as before
#   L*  no litter: the folders of undo steps, counted
#
# Seen red on the code before the cure: see doc/claude/left_1915_batch/receipts/R10-H-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name in_hand_costs_one_step_2049
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] undo_look_helpers_2047.tcl]

# a text in hand: the dialog's answer is given by a stand-in (nobody is there to type)
rename enter_text enter_text_2049
proc enter_text {args} { set ::tctx::retval HANDTEXT ; set ::props {} ; return }

# two edits on the bench, then `what` taken in hand, the way down by `door`, the way up.
# Answers: in hand; went down; the bench came back as it was before the thing was taken in
# hand; the sheets u walks to its end are the two edits', in order; U walks both forward again
proc trip {what door} {
    set s0 [sheet]
    del V1
    set s1 [sheet]
    del RD
    set s2 [sheet]
    set n0 [xschem get instances]
    set into x1
    switch $what {
        symbol { xschem place_symbol colib/blk.sym ; set into [xschem getprop instance $n0 name] }
        text   { xschem place_text }
        copy   {
            xschem unselect_all ; xschem select instance [idx x1] ; xschem copy ; xschem unselect_all
            xschem paste
            set into [xschem getprop instance $n0 name]
        }
    }
    set hand [expr {([xschem get ui_state] & (256 | 1024 | 8192 | 16384)) != 0}]
    switch $door {
        typed { set r [xschem descend] }
        form  { set r [formdown $into] }
    }
    set down [expr {[xschem get currsch] > 0}]
    # what is in hand and what is selected, below and right after the way up (before anything
    # is unselected): the gesture bits of the editor and the count of selected objects
    set below [list [xschem get ui_state] [xschem get lastsel]]
    if {$down} { xschem go_back }
    set above [list [xschem get ui_state] [xschem get lastsel]]
    xschem unselect_all
    set back [expr {[sheet] eq $s2}]
    set got_u [walk undo]
    set got_U [walk redo]
    set ::inhand [list $below $above]
    return [list $hand $down $back [expr {$got_u eq [list $s1 $s0]}] [expr {$got_U eq [list $s1 $s2]}]]
}

foreach K {disk memory} {

group H-$K {
    start $K
    check "H-2049 H1 $K: two edits, a symbol in hand, `xschem descend` typed, up: the bench as before the symbol was taken; u walks the two edits back and stops; U walks them forward" \
        [trip symbol typed] {1 1 1 1 1}
    check "H-2049 I1 $K: ...nothing is in hand and nothing is selected below, nor on the bench right after the way up (gesture bits, selected objects)" \
        $::inhand {{0 0} {0 0}}
    start $K
    check "H-2049 H2 $K: ...the same through the road of the form `Descend into ...`" [trip symbol form] {1 1 1 1 1}
    check "H-2049 I2 $K: ...and nothing in hand or selected below or after the way up" $::inhand {{0 0} {0 0}}

    # steps that could be redone before the symbol was taken in hand still can
    start $K
    del V1 ; del RD
    set s2 [sheet]
    xschem undo
    set s1 [sheet]
    xschem place_symbol colib/blk.sym
    set r [xschem descend]
    up
    set back [expr {[sheet] eq $s1}]
    xschem redo
    check "H-2049 H3 $K: two edits, one taken back, a symbol in hand, down and up: U makes the edit again that could be redone before" \
        [list $r $back [expr {[sheet] eq $s2}]] {1 1 1}

    # no edit before: the one step was the whole list
    start $K
    set s0 [sheet]
    xschem place_symbol colib/blk.sym
    set r [xschem descend]
    up
    set t [u_says]
    xschem redo
    check "H-2049 H4 $K: a symbol in hand on a sheet with no edit, down and up: the sheet as it was, u and U change nothing and say nothing" \
        [list $r [expr {[sheet] eq $s0}] $t [xschem get modified]] {1 1 - 0}

    # a saved sheet that has a list
    start $K
    del V1
    xschem save
    xschem place_symbol colib/blk.sym
    set r [xschem descend]
    up
    set m [xschem get modified]
    xschem undo
    check "H-2049 H5 $K: Delete, File > Save, a symbol in hand, down and up: the bench as saved, and u brings the source back with the `*`" \
        [list $r $m [has V1] [xschem get modified]] {1 0 1 1}
}

group T-$K {
    start $K
    check "H-2049 T1 $K: two edits, a text in hand, the form's road, up: u walks the two edits back, U forward" \
        [trip text form] {1 1 1 1 1}
    check "H-2049 I3 $K: ...nothing is in hand and nothing is selected below, nor right after the way up" $::inhand {{0 0} {0 0}}
    # a pin through the form's road is written by the way down and comes back put down (so before
    # this issue; issue 2049's Limits): its step shows something, and the list is kept whole
    start $K
    set s0 [sheet]
    del V1
    set s1 [sheet]
    del RD
    set s2 [sheet]
    set ::pin_new_name HANDPIN ; set ::pin_new_dir in ; xschem add_symbol_pin -place
    set r [formdown x1]
    up
    set p1 [xschem get rects 5]
    xschem undo
    set p2 [xschem get rects 5]
    set same [expr {[sheet] eq $s2}]
    set got_u [walk undo]
    check "H-2049 T2 $K: two edits, a pin in hand, the form's road, up: the pin is on the sheet, put down; u takes it off and nothing else, then u walks the two edits back" \
        [list $r $p1 $p2 $same [expr {$got_u eq [list $s1 $s0]}]] {1 1 0 1 1}
}

group C-$K {
    start $K
    check "H-2049 C1 $K: two edits, a copy of the block in hand after a paste, `xschem descend` typed, up: the copy is gone, u walks the two edits back, U forward" \
        [trip copy typed] {1 1 1 1 1}
    check "H-2049 I4 $K: ...nothing is in hand and nothing is selected below, nor right after the way up" $::inhand {{0 0} {0 0}}
    start $K
    check "H-2049 C2 $K: ...the same through the form's road" [trip copy form] {1 1 1 1 1}
    check "H-2049 I5 $K: ...and nothing in hand or selected below or after the way up" $::inhand {{0 0} {0 0}}
}

group X-$K {
    # a block that was cut and hangs comes back put down, with its steps: the same by every door
    foreach door {form typed} {
        start $K
        set s0 [sheet]
        del V1
        set s1 [sheet]
        xschem unselect_all ; xschem select instance [idx x1]
        xschem cut ; xschem paste
        set n [xschem get instances]
        set into [xschem getprop instance [expr {$n - 1}] name]
        if {$door eq {form}} { set r [formdown $into] } else { set r [xschem descend] }
        if {[xschem get currsch] > 0} { up }
        set back [list $r [has $into] [has V1]]
        set got($door) [list $back [walk undo] [walk redo]]
    }
    check "H-2049 X1 $K: a Delete, the block cut and in hand, the form's road, up: the block is back put down; u takes it off, then undoes the cut, then the Delete (3 sheets); U walks 3 forward" \
        [list [lindex $got(form) 0] [llength [lindex $got(form) 1]] [llength [lindex $got(form) 2]]] {{1 1 0} 3 3}
    check "H-2049 X2 $K: ...and the typed way down gives the same sheets at u and at U" \
        [list [lindex $got(typed) 0] [expr {[lindex $got(typed) 1] eq [lindex $got(form) 1]}] [expr {[lindex $got(typed) 2] eq [lindex $got(form) 2]}]] {{1 1 0} 1 1}
}

group M-$K {
    start $K
    del V1
    set s1 [sheet]
    xschem unselect_all ; xschem select instance [idx x1]
    xschem move_objects start 500 0 ; xschem move_objects step 600 0
    set ui [xschem get ui_state]
    set r [xschem descend]
    if {[xschem get currsch] > 0} { up }
    catch {xschem abort_operation}
    set walked [walk undo]
    set empty 0
    foreach s $walked { if {$s eq $s1} { set empty 1 } }
    check "H-2049 M1 $K: a move under way at a typed way down: the bench comes back, and no u after it is a step that shows nothing" \
        [list [expr {($ui & 32) != 0}] $r [at] $empty] {1 1 {0 tb.sch} 0}
}

group L-$K {
    start $K
    del V1
    xschem place_symbol colib/blk.sym
    xschem descend
    set n1 [llength [undo_dirs]]
    up
    set n2 [llength [undo_dirs]]
    check "H-2049 L1 $K: folders of undo steps with a symbol in hand at the way down: one while below, one after the way up" \
        [list $n1 $n2] [expr {$K eq {disk} ? {1 1} : {0 0}}]
}

}

rename enter_text {}
rename enter_text_2049 enter_text
finish
