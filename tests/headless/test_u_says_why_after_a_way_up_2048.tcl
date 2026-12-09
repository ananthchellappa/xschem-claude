# test_u_says_why_after_a_way_up_2048.tcl -- issue 2048: `u` on an undo list that a way down
# and up gave up says why, in the status line (doc/claude/issues/2048-*.md; the card
# `nothing-is-said-when-u-finds-the-undo-list-empty-after-a-way-up`, option `say`).
#
# Since issue 2008 `u` works after a look into a block; where the list is given up `u` did
# nothing and nothing was said. Now undo_park_say() (src/save.c), called for the user's `u`
# (run_core(), src/scheduler.c), says one sentence: the short form in the status line, the
# whole of it (with the sheet's name) in the Command window. Only while it is true: the sheet
# shown is the one that came back, its list held a step `u` could take back before the way
# down, the list did not come back, and nothing was put on it since.
#
# Every group runs with the undo on disk and in memory.
#   S*  said: after an edit saved below; again at the next u; not at U; not after an edit of
#       one's own
#   N*  not said: the list was kept; there was no step; the case issue 2047 keeps; a second
#       look; a reload; a new sheet; a list that only U could walk
#   W*  the other reasons, each with its own words: the sheet that came back is not the one
#       that was left; the undo kind switched below; something in hand; an embedded symbol;
#       two levels
#   P*  (display) every short form fits the status line at the editor's own window width
#
# Seen red on the code before the cure: see doc/claude/left_1915_batch/receipts/R10-H-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name u_says_why_after_a_way_up_2048
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] undo_look_helpers_2047.tcl]

set HEAD {Undo: nothing to take back after going down and up: }
set WHY(below) {a sheet below, or its file, was changed.}
set WHY(hand)  {something was in hand at the way down.}
set WHY(sheet) {this sheet may not be as it was left.}
set WHY(embedded) {it went into an embedded symbol.}
set WHY(kind)  {the undo was switched while below.}
proc brief {k} { return "$::HEAD$::WHY($k)" }
# the whole sentence, as the Command window gets it (a display only: without one nothing is told)
proc whole {cell k} {
    return "Undo: nothing to take back on $cell after going down and up: $::WHY($k) Edits made from now on can be undone."
}
proc told {cell k} { expr {[lsearch -exact $::said [whole $cell $k]] >= 0 ? 1 : 0} }
set TOLD [expr {$GUI ? 1 : 0}]
set ::BRIEFS [dict create]

foreach K {disk memory} {

group S-$K {
    start $K
    del V1
    set s1 [sheet]
    down x1
    xschem wire 2000 2000 2100 2000
    xschem save
    up
    set t [u_says]
    dict set ::BRIEFS below $t
    check "H-2048 S1 $K: Delete on the bench, down, an edit saved in the block, up, u: nothing changes and the status line says why" \
        [list [at] [expr {[sheet] eq $s1}] $t] [list {0 tb.sch} 1 [brief below]]
    check "H-2048 S2 $K: ...the Command window gets the whole sentence with the sheet's name, once (a display)" \
        [list [told tb.sch below] [said {^Undo: nothing to take back}]] [list $TOLD $TOLD]
    check "H-2048 S3 $K: ...u again says it again: it is still true" [u_says] [brief below]
    # a quiet walk into the block and back (the form the annotations walk in) leaves the list
    # in the window as it is: the note stands
    xschem descend -inst x1 0 ; set where [at] ; xschem go_back 2 ; xschem unselect_all
    check "H-2048 S3b $K: ...a quiet walk into the block and back (the annotations' form): u still says it" \
        [list $where [at] [u_says]] [list {1 blk.sch} {0 tb.sch} [brief below]]
    xschem statusmsg {MARK} ; xschem redo
    check "H-2048 S4 $K: ...U says nothing" [list [xschem get statusmsg] [expr {[sheet] eq $s1}]] {MARK 1}
    del RD
    set a [u_says]
    set b [u_says]
    check "H-2048 S5 $K: ...after an edit of one's own, u takes it back and says nothing, and u at the end of that list says nothing either" \
        [list $a [has RD] $b [has V1]] {- 1 - 0}
    wbin $BLK $BLK0
}

group N-$K {
    start $K
    del V1
    look x1
    set a [u_says]
    set v [has V1]
    set b [u_says]
    check "H-2048 N1 $K: a look with nothing changed below: u brings the source back and says nothing; u at the list's end says nothing" \
        [list $a $v $b] {- 1 -}

    start $K
    down x1
    xschem wire 2000 2000 2100 2000
    xschem save
    up
    check "H-2048 N2 $K: no step on the bench before the look, an edit saved below: u says nothing (nothing was given up)" [u_says] -
    wbin $BLK $BLK0

    start $K
    del V1
    down x1
    del R1 ; xschem undo
    up
    set a [u_says]
    check "H-2048 N3 $K: an edit below taken back (the list is kept, issue 2047): u brings the source back and says nothing" \
        [list $a [has V1]] {- 1}

    start $K
    del V1
    down x1
    xschem wire 2000 2000 2100 2000
    xschem save
    up
    look x1
    check "H-2048 N4 $K: the list given up by one look, then a second look: u says nothing (the second look gave nothing up)" [u_says] -
    wbin $BLK $BLK0

    start $K
    del V1
    xschem save
    down x1
    xschem wire 2000 2000 2100 2000
    xschem save
    up
    xschem reload
    check "H-2048 N5 $K: the list given up, then File > Reload of the bench: u says nothing (the reload emptied the list)" [u_says] -
    wbin $BLK $BLK0

    start $K
    del V1
    down x1
    xschem wire 2000 2000 2100 2000
    xschem save
    up
    xschem set_modify 0
    xschem clear force
    check "H-2048 N6 $K: the list given up, then a new sheet in the window: u says nothing there" [list [at] [u_says]] {{0 untitled.sch} -}
    wbin $BLK $BLK0

    start $K
    del V1
    xschem undo
    down x1
    xschem wire 2000 2000 2100 2000
    xschem save
    up
    check "H-2048 N7 $K: a list that only U could walk before the look, given up: u says nothing (u had nothing to take back before either)" \
        [list [u_says] [has V1]] {- 1}
    wbin $BLK $BLK0
}

group W-$K {
    # the sheet that came back is not the one that was left
    start $K
    del V1
    xschem save
    down x1
    wfile $TB "[string trimright $TB0 \n]\nC {devices/res} 900 0 0 0 {name=RX value=5k}"
    up
    set t [u_says]
    dict set ::BRIEFS sheet $t
    check "H-2048 W1 $K: the bench's file written by something else during the look: u says that the sheet may not be as it was left" \
        [list [has RX] $t [told tb.sch sheet]] [list 1 [brief sheet] $TOLD]

    # the undo kind switched below
    start $K
    del V1
    down x1
    set other [expr {$K eq {disk} ? {memory} : {disk}}]
    xschem undo_type $other ; set ::undo_type $other
    up
    set t [u_says]
    dict set ::BRIEFS kind $t
    check "H-2048 W2 $K: the undo kind switched below: u says so" [list $t [told tb.sch kind]] [list [brief kind] $TOLD]

    # a move under way at a typed way down
    start $K
    del V1
    set s1 [sheet]
    xschem unselect_all ; xschem select instance [idx x1]
    xschem move_objects start 500 0 ; xschem move_objects step 600 0
    set ui [xschem get ui_state]
    set r [xschem descend]
    if {[xschem get currsch] > 0} { up }
    catch {xschem abort_operation}
    set t [u_says]
    dict set ::BRIEFS hand $t
    check "H-2048 W3 $K: a move under way at a typed way down (the list is not kept, as before): u says that something was in hand" \
        [list [expr {($ui & 32) != 0}] $r [at] $t] [list 1 1 {0 tb.sch} [brief hand]]

    # two levels: saved two levels down
    start $K $TB2
    del V1
    down xm
    del R7
    down x2
    xschem wire 2000 2000 2100 2000
    xschem save
    up
    set a [u_says]
    set ::answer no
    up
    set b [u_says]
    check "H-2048 W5 $K: an edit saved two levels down: u says why on the level between (which had a step) and on the bench" \
        [list $a $b [told tb2.sch below]] [list [brief below] [brief below] $TOLD]
    wbin $BLK $BLK0
}

}

# an embedded symbol: the instance carries the symbol itself, and the way down into it goes
# through a file of its own that the way back takes in again
group W4 {
    foreach K {disk memory} {
        start $K
        xschem setprop instance [idx x1] embed true
        xschem set_modify 0
        del V1
        xschem unselect_all ; xschem select instance [idx x1]
        set r [xschem descend_symbol]
        set where [xschem get currsch]
        set ::answer no
        up
        set t [u_says]
        dict set ::BRIEFS embedded $t
        check "H-2048 W4 $K: a way down into an embedded symbol and back: u says so" \
            [list $r $where [xschem get currsch] $t] [list 1 1 0 [brief embedded]]
        xschem set_modify 0
    }
}

# THE JOIN WITH ISSUE 2031 (a clear empties the undo list). The note of this issue names the
# sheet by its file name, and a new sheet after File > New on an untitled sheet has the same
# name: on this issue's code alone `u` said the sentence on a sheet that never went down.
# clear_schematic() (src/actions.c) ends a clear that happened with last_sheet_given_up(),
# the undo's own delete, whose first call (undo_park_drop_all(), src/save.c) takes the note
# off. The untitled sheet is edited with the autosave on (the way down needs it), so its
# autosave file stands in the startup folder until the clear removes it: row J2.
group J {
    foreach K {disk memory} {
        start $K
        xschem set_modify 0 ; xschem clear force
        set first [at]
        xschem instance colib/blk.sym 0 0 0 0 {name=x9} ; xschem instance devices/res.sym 300 0 0 0 {name=R9 value=1k}
        del R9
        set r [down x9]
        set where [at]
        if {[xschem get currsch] > 0} { xschem wire 2000 2000 2100 2000 ; xschem save ; up }
        set back [at]
        set a [u_says]
        xschem set_modify 0 ; xschem clear force
        set b [u_says]
        check "H-2048 J1 $K: an untitled sheet with a block and one edit, down, an edit saved in the block, up: u says why; then File > New (the clear): on the new untitled sheet u says nothing (issue 2031 took the note off)" \
            [list $first $r $where $back $a [at] [names] $b] [list {0 untitled.sch} 1 {1 blk.sch} {0 untitled.sch} [brief below] {0 untitled.sch} {} -]
        check "H-2048 J2 $K: ...and nothing named untitled is left in the startup folder" \
            [glob -nocomplain -directory [test_startup_dir] -tails untitled*] {}
        wbin $BLK $BLK0
    }
}

group P {
    if {!$::GUI || ![winfo exists .statusbar.1]} {
        puts "skip: H-2048 P1 the short forms against the status line in pixels (no window on this arm)"
    } else {
        set over {}
        wm geometry . [winfo reqwidth .]x[winfo height .]
        update
        set w .statusbar.1
        set room [winfo width $w]
        set f [$w cget -font]
        dict for {label text} $::BRIEFS {
            set px [font measure $f $text]
            puts "note: P '$label': [string length $text] characters, $px of $room pixels at a window [winfo width .] wide: $text"
            if {$text eq {-} || $px > $room} { lappend over "$label: $px > $room" }
        }
        check "H-2048 P1 every short form fits the status line at the editor's own window width (the ones that do not)" $over {}
        check "H-2048 P1n ...and the suite met all five" [lsort [dict keys $::BRIEFS]] {below embedded hand kind sheet}
    }
}

finish
