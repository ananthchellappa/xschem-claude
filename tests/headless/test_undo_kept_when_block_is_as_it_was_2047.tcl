# test_undo_kept_when_block_is_as_it_was_2047.tcl -- issue 2047: an edit made inside a block
# and taken back with `u`, or given up with No at the way up, no longer empties the undo list
# of the sheets above (doc/claude/issues/2047-*.md; the card
# `an-edit-below-that-was-taken-back-still-empties-the-list-of-the-sheet-above`, option
# `compare`).
#
# Issue 2008 kept the list of a sheet across a look into a block when nothing was changed
# below, and read "changed" from the sheet's `*` and from the steps on the list below. Now the
# sheet below is compared with what it was at the way down (undo_park_leave(), src/save.c):
# what the window holds of it leaves the window at the way up, so the sheet below is what its
# file holds, and that file is compared with what it was (device, inode, size, time). An edit
# that was SAVED below wrote the file: the list is empty, as before.
#
# Every group runs with the undo on disk and in memory.
#   A*  one level: an edit below taken back with `u`; an edit below given up with No; the walk
#       to both ends against the same walk with no trip; what is left beside the cells
#   B*  saved below: empty, as before (also when what was saved had been taken back)
#   C*  several levels: an edit two levels down taken back; an edit one level down given up;
#       the level between gets its own list back
#   D*  a way down into a block's symbol
#   E*  a script's way up (`xschem go_back 2`) over an edit below
#   Q*  a script's quiet way up and quiet way down after the user's way down: the bench's
#       list stands in the window under the block; u and U there do nothing and say why
#   F*  no litter: the folders of undo steps, counted
#
# Seen red on the code before the cure: see doc/claude/left_1915_batch/receipts/R10-H-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name undo_kept_when_block_is_as_it_was_2047
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] undo_look_helpers_2047.tcl]

foreach K {disk memory} {

group A-$K {
    start $K
    set s0 [sheet]
    del V1
    set s1 [sheet]
    down x1
    set b0 [sheet]
    del R1 ; xschem undo
    set same [expr {[sheet] eq $b0}]
    set star [xschem get modified]
    set ::answer no
    up
    check "H-2047 A1 $K: Delete on the bench, down, an edit in the block taken back with u (the block as it was, its `*` on), up, asked once, No: the bench as it was left" \
        [list $same $star $::asks [at] [expr {[sheet] eq $s1}] [xschem get modified]] {1 1 1 {0 tb.sch} 1 1}
    xschem undo
    check "H-2047 A2 $K: ...and u on the bench brings the source back" [list [has V1] [expr {[sheet] eq $s0}]] {1 1}
    xschem redo
    check "H-2047 A3 $K: ...U takes it away again" [expr {[sheet] eq $s1}] 1
    check "H-2047 A4 $K: ...the block's file is as it was, and nothing is left beside the cells but the bench's own autosave file" \
        [list [expr {[rbin $BLK] eq $BLK0}] [beside]] {1 tb~.sch}

    # an edit below that is given up with No, not taken back
    start $K
    del V1
    set s1 [sheet]
    down x1
    del R1
    set ::answer no
    up
    xschem undo
    check "H-2047 A5 $K: an edit in the block given up with No at the way up: u on the bench brings the source back" \
        [list $::asks [at] [has V1] [expr {[rbin $BLK] eq $BLK0}]] {1 {0 tb.sch} 1 1}
    xschem redo
    check "H-2047 A6 $K: ...U takes it away again" [expr {[sheet] eq $s1}] 1

    # the walk to both ends, against the same walk made with no trip
    start $K
    del V1 ; del RD ; xschem wire 2000 2000 2100 2000
    xschem undo
    set ref_u [walk undo] ; set ref_U [walk redo]
    start $K
    del V1 ; del RD ; xschem wire 2000 2000 2100 2000
    xschem undo
    set mid [sheet]
    down x1
    del R1 ; xschem wire 2000 2000 2100 2000 ; xschem undo ; xschem undo
    up
    check "H-2047 A7 $K: three steps on the bench (one taken back), two edits below both taken back, up: the bench as it was left" \
        [expr {[sheet] eq $mid}] 1
    set got_u [walk undo] ; set got_U [walk redo]
    check "H-2047 A8 $K: ...u to the end walks the steps of the same walk made with no trip (2 sheets), and U all three forward" \
        [list [llength $got_u] [expr {$got_u eq $ref_u}] [llength $got_U] [expr {$got_U eq $ref_U}]] {2 1 3 1}
}

group B-$K {
    # saved below: the file was written, the list is empty as before
    start $K
    del V1
    set s1 [sheet]
    down x1
    xschem wire 2000 2000 2100 2000
    set ::answer yes
    up
    set ::answer no
    xschem undo
    check "H-2047 B1 $K: an edit below answered Yes at the way up (saved): u changes nothing on the bench" \
        [list [at] [expr {[sheet] eq $s1}] [expr {[rbin $BLK] ne $BLK0}]] {{0 tb.sch} 1 1}
    wbin $BLK $BLK0

    start $K
    del V1
    set s1 [sheet]
    down x1
    xschem wire 2000 2000 2100 2000
    xschem save
    up
    xschem undo
    check "H-2047 B2 $K: an edit below saved with File > Save, then up: the list is empty" [list [at] [expr {[sheet] eq $s1}]] {{0 tb.sch} 1}
    wbin $BLK $BLK0

    # taken back and then saved all the same: the file was written, and that is what is compared
    start $K
    del V1
    set s1 [sheet]
    down x1
    del R1 ; xschem undo
    set ::answer yes
    up
    set ::answer no
    xschem undo
    check "H-2047 B3 $K: an edit below taken back with u and then saved at the way up (Yes): the file was written, the list is empty" \
        [list [at] [expr {[sheet] eq $s1}]] {{0 tb.sch} 1}
    wbin $BLK $BLK0
}

group C-$K {
    # two levels down, an edit there taken back
    start $K $TB2
    set s0 [sheet]
    del V1
    set s1 [sheet]
    down xm ; down x2
    set where [at]
    del R1 ; xschem undo
    set ::answer no
    up ; up
    check "H-2047 C1 $K: an edit two levels down taken back with u, up twice: the bench as it was left" \
        [list $where [at] [expr {[sheet] eq $s1}]] {{2 blk.sch} {0 tb2.sch} 1}
    xschem undo
    check "H-2047 C2 $K: ...and u brings the source back" [expr {[sheet] eq $s0}] 1

    # an edit one level down, given up
    start $K $TB2
    del V1
    down xm
    del R7
    set ::answer no
    up
    xschem undo
    check "H-2047 C3 $K: an edit one level down given up with No: u on the bench brings the source back" [list [at] [has V1]] {{0 tb2.sch} 1}

    # the level between has a step of its own; an edit below it is taken back
    start $K $TB2
    del V1
    down xm
    set m0 [sheet]
    del R7
    set m1 [sheet]
    down x2
    del R1 ; xschem undo
    set ::answer no
    up
    check "H-2047 C4 $K: a step one level down, an edit two levels down taken back, up one level: that sheet as it was left" \
        [list [at] [expr {[sheet] eq $m1}]] {{1 mid.sch} 1}
    set got [walk undo]
    check "H-2047 C5 $K: ...u there walks that level's one step and stops: neither the block's steps nor the bench's are read" \
        [list [llength $got] [expr {[sheet] eq $m0}] [at]] {1 1 {1 mid.sch}}

    # saved two levels down: every list above is empty, as before
    start $K $TB2
    del V1
    set s1 [sheet]
    down xm ; down x2
    xschem wire 2000 2000 2100 2000
    xschem save
    up ; up
    xschem undo
    check "H-2047 C6 $K: an edit saved two levels down: the bench's list is empty" [list [at] [expr {[sheet] eq $s1}]] {{0 tb2.sch} 1}
    wbin $BLK $BLK0
}

group D-$K {
    start $K
    del V1
    set s1 [sheet]
    xschem unselect_all ; xschem select instance [idx x1]
    set r [xschem descend_symbol]
    set where [at]
    set y0 [xschem get wires]
    xschem wire 2000 2000 2100 2000 ; xschem undo
    set same [expr {[xschem get wires] eq $y0}]
    set ::answer no
    up
    xschem undo
    check "H-2047 D1 $K: a way down into the block's symbol, an edit there taken back, up: u brings the source back" \
        [list $r $where $same [at] [has V1] [expr {[rbin $SYM] eq $SYM0}]] {1 {1 blk.sym} 1 {0 tb.sch} 1 1}
}

group E-$K {
    # a script's way up drops the edit below unasked: the block is as it was
    start $K
    del V1
    down x1
    del R1
    xschem go_back 2
    xschem unselect_all
    xschem undo
    check "H-2047 E1 $K: an edit below, then a script's `xschem go_back 2`: u brings the source back and the block's sheet does not come into the bench's window" \
        [list $::asks [at] [has V1] [has x1] [has RD]] {0 {0 tb.sch} 1 1 1}
    xschem set_modify 0
}

group Q-$K {
    # A SCRIPT'S ROAD: after the user's way down a quiet way up (`xschem go_back 2`) and a quiet
    # way down (`xschem descend -inst x1 0`) leave the BENCH's list in the window under the
    # block (a quiet way down keeps the list of the sheet above in the window). `u` and `U`
    # there take nothing back and put nothing again, write no file and say why
    # (undo_park_other_level(), src/save.c, asked where the pop starts); back on the bench the
    # list walks as the bench's own
    foreach edit {0 1} {
        start $K
        set s0 [sheet]
        del V1
        set s1 [sheet]
        del RD
        set s2 [sheet]
        down x1
        if {$edit} { del R1 }
        xschem go_back 2 ; xschem unselect_all
        xschem descend -inst x1 0 ; xschem unselect_all
        set b0 [sheet]
        set where [at]
        set bak [file join $scratch blk~.sch]
        set bak0 [expr {[file exists $bak] ? [rbin $bak] : {none}}]
        set t [u_says]
        set told [said {^Undo: not done, the sheet is as it was\. The undo list in this window is not this sheet's}]
        xschem undo
        check "H-2047 Q1 $K edit$edit: two Deletes, down[expr {$edit ? {, a Delete below} : {}}], a quiet way up and a quiet way down, u twice in the block: the sheet is the block's, nothing is taken back, and the first u says why" \
            [list $where [at] [expr {[sheet] eq $b0}] $t $told] \
            [list {1 blk.sch} {1 blk.sch} 1 {Undo: nothing done: the undo list in this window is of a sheet above.} [expr {$GUI ? 1 : 0}]]
        check "H-2047 Q2 $K edit$edit: ...the block's autosave file is not written by those u" \
            [expr {([file exists $bak] ? [rbin $bak] : {none}) eq $bak0}] 1
        xschem set_modify 0
        xschem go_back 2 ; xschem unselect_all
        set back [expr {[sheet] eq $s2}]
        set got_u [walk undo] ; set got_U [walk redo]
        check "H-2047 Q3 $K edit$edit: ...back on the bench by the quiet way up: u walks the bench's two Deletes back and U forward, no sheet of the block among them" \
            [list [at] $back [expr {$got_u eq [list $s1 $s0]}] [expr {$got_U eq [list $s1 $s2]}]] {{0 tb.sch} 1 1 1}
        # U below, with a step of the bench that could be redone
        xschem undo
        xschem descend -inst x1 0 ; xschem unselect_all
        xschem statusmsg {MARK} ; xschem redo
        set r [list [at] [expr {[sheet] eq $b0}] [xschem get statusmsg]]
        xschem set_modify 0
        xschem go_back 2 ; xschem unselect_all
        xschem redo
        check "H-2047 Q4 $K edit$edit: ...one u on the bench, the quiet way down again, U in the block: nothing is put again there and it says why; back on the bench U makes the Delete again" \
            [list $r [at] [expr {[sheet] eq $s2}]] \
            [list [list {1 blk.sch} 1 {Redo: nothing done: the undo list in this window is of a sheet above.}] {0 tb.sch} 1]
        xschem set_modify 0
        foreach f [glob -nocomplain -directory $scratch blk~.sch] { file delete -force $f }
    }
}

group F-$K {
    start $K
    del V1
    down x1
    del R1 ; xschem undo
    set n1 [llength [undo_dirs]]
    up
    set n2 [llength [undo_dirs]]
    xschem undo
    check "H-2047 F1 $K: folders of undo steps: with an edit below taken back, and after the way up (the block's own is removed)" \
        [list $n1 $n2 [has V1]] [expr {$K eq {disk} ? {2 1 1} : {0 0 1}}]
}

}

finish
