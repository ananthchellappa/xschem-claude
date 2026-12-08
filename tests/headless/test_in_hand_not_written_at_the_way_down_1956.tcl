# test_in_hand_not_written_at_the_way_down_1956.tcl -- issue 1956: the way down
# does not write what is in hand, and the raw line is not said under the
# refusal's sentence (doc/claude/issues/1956-*.md; the cards
# `symbol-in-hand-at-the-way-down-comes-back-dropped` and
# `raw-line-under-the-way-down-refusal`).
#
# The user's steps: an edit, not saved; a block's symbol taken in hand, so that it
# hangs on the pointer; without a click, `e`. The editor goes down into the symbol
# in hand. Since issues 1951 and 1952 the way down writes the sheet's autosave file
# afresh, and the symbol in hand was in that file: on the way back up it stood on
# the sheet, put down, and `u` did not take it away. Now the write that leaves the
# sheet (write_backup_leaving(), src/save.c) leaves out what is in hand, known by
# identity (xctx->preview_sel[], stamp_placement_preview()).
#
#   S*   a block's symbol in hand: the way down, the FILE, the way back up, `u`
#   SD*  the same on the road of the dialog `Descend into ...` (the user's `e`)
#   T*   a text in hand, P* a pin in hand: the write that leaves the sheet
#   RD*  a selection that RIDES ALONG with the thing in hand (a block selected before
#        `t`; several objects selected) is never left out: every door, the file and
#        the sheet after the way back compared by content
#   M*   a paste in hand is the user's own material: written at every door, and a
#        block that was cut and is in hand as a paste is on the sheet after the way back
#   K*   the neighbours: nothing in hand is written whole; the click that puts the
#        thing down is written (needs a display)
#   R*   the raw line `hi_descend: cannot descend into x1 (unsaved-not-carried)` is
#        not said where the refusal's sentence was said; another refusal says its own
#        sentence (issue 1982)
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R7-W-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name in_hand_not_written_1956
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

# the user's unsaved edit: a wire, drawn and declared
proc edit {} { xschem wire 2000 2000 2100 2000 }
set WIRE {^N 2000 2000 2100 2000 }
set BLK  {^C \{colib/blk\.sym\}}
set INST {^C \{}

group S {
    fresh
    edit
    set n0 [xschem get instances]
    check "S0 the edit is in the autosave file, with the one block of the bench" \
        [list [infile $WIRE] [infile $BLK] [xschem get modified]] {1 1 1}
    xschem place_symbol colib/blk.sym
    check "S1 the block's symbol is in hand: on the sheet's list, selected, the placement under way" \
        [list [expr {[xschem get instances] - $n0}] [expr {([xschem get ui_state] & 8192) != 0}]] {1 1}
    check "S1b nothing was written for it: the file holds the objects of before" [infile $INST] $n0
    set r [xschem descend]
    check "S2 `xschem descend` with the symbol in hand goes down into it, as before" [list $r [at]] {1 {1 blk.sch}}
    check "S3 THE FILE after the way down holds the objects of before: what was in hand is not in it" \
        [list [infile $INST] [infile $BLK]] [list $n0 1]
    check "S4 ...and it holds the edit" [infile $WIRE] 1
    xschem go_back
    check "S5 the way back up: the bench, with its `*`, WITHOUT the symbol that was in hand" \
        [list [at] [expr {[xschem get instances] - $n0}] [xschem get modified]] {{0 tb.sch} 0 1}
    check "S6 the block of the bench is there, once" [llength [lsearch -all -exact [list [has x1]] 1]] 1
    catch {xschem undo} ; catch {xschem undo}
    check "S7 `u` twice then: no object nobody put down appears or stays" [expr {[xschem get instances] - $n0}] 0
    # with no other unsaved edit: the same (it was so before)
    fresh
    set n0 [xschem get instances]
    xschem place_symbol colib/blk.sym
    set r [xschem descend]
    xschem go_back
    check "S8 with no other unsaved edit the symbol in hand is gone on the way back up too, no `*`" \
        [list $r [at] [expr {[xschem get instances] - $n0}] [xschem get modified]] {1 {0 tb.sch} 0 0}
}

# THE USER'S FORM: `e` there brings the dialog `Descend into ...`, and its road
# (hi_descend_current) unselects everything before it selects the instance to go down
# into, which takes the placement's mark off the editor's state. The symbol was never
# put down all the same.
group SD {
    fresh
    edit
    set n0 [xschem get instances]
    xschem place_symbol colib/blk.sym
    set nm [xschem getprop instance $n0 name]
    set r [hi_descend_current $nm [list schematic schematic [file join $scratch blk.sch]] 1 edit]
    check "SD1 the dialog's road with the symbol in hand goes down into it" [list $r [at]] {1 {1 blk.sch}}
    check "SD2 THE FILE after it holds the objects of before and the edit: not the symbol that was in hand" \
        [list [infile $INST] [infile $WIRE]] [list $n0 1]
    xschem go_back
    check "SD3 the way back up: the bench, with its `*`, without the symbol that was in hand" \
        [list [at] [expr {[xschem get instances] - $n0}] [xschem get modified]] {{0 tb.sch} 0 1}
    # a thing left on the sheet by a deselect and then followed by an edit is the document's
    fresh
    edit
    set n0 [xschem get instances]
    xschem place_symbol colib/blk.sym
    xschem unselect_all
    xschem wire 2000 2200 2100 2200
    set r [down x1]
    check "SD4 a symbol left on the sheet by a deselect, then another edit: it is the document's, the file holds it" \
        [list $r [expr {[infile $INST] - $n0}]] {1 1}
    xschem go_back
    check "SD5 ...and it comes back with the sheet" [expr {[xschem get instances] - $n0}] 1
}

# a text in hand: the dialog's answer is given by a stand-in (nobody is there to type)
rename enter_text enter_text_1956
proc enter_text {args} { set ::tctx::retval HANDTEXT ; set ::props {} ; return }
group T {
    fresh
    edit
    set t0 [xschem get texts]
    xschem place_text
    set ui [xschem get ui_state]
    check "T1 a text is in hand" [list [expr {[xschem get texts] - $t0}] [expr {($ui & 1024) != 0}]] {1 1}
    check "T2 the write that leaves the sheet is made and answers 1" [xschem backup write] 1
    check "T3 THE FILE does not hold the text in hand" [infile HANDTEXT] 0
    check "T4 ...and holds the edit" [infile $WIRE] 1
    check "T5 the text is still in hand after the write" [list [expr {[xschem get texts] - $t0}] [xschem get ui_state]] [list 1 $ui]
    xschem abort_operation
    check "T6 Escape takes it away" [expr {[xschem get texts] - $t0}] 0
}
rename enter_text {}
rename enter_text_1956 enter_text

group P {
    fresh
    edit
    set ::pin_new_name HANDPIN ; set ::pin_new_dir in
    xschem add_symbol_pin -place
    set ui [xschem get ui_state]
    check "P1 a pin is in hand" [expr {($ui & 16384) != 0}] 1
    check "P2 the write that leaves the sheet is made and answers 1" [xschem backup write] 1
    check "P3 THE FILE does not hold the pin in hand, nor its name" [infile HANDPIN] 0
    check "P4 ...and holds the edit" [infile $WIRE] 1
    check "P5 the pin is still in hand after the write" [xschem get ui_state] $ui
    xschem abort_operation
}

# every object line of the autosave file, sorted: the sheet as a file holds it, by content
# (a wire's attribute is left out of the comparison: the editor writes the net's name into it
# whenever the nets are worked out, which a selection alone can start)
proc lines {} {
    if {![file exists $::TBB]} { return nofile }
    set o {}
    foreach l [split [string trim [rbin $::TBB]] \n] {
        if {[string match {N *} $l]} { regsub {\{.*\}$} $l {{}} l }
        lappend o $l
    }
    return [lsort $o]
}
# the `t` key of the editor. Since issue 2006 it drops the selection when it starts, so the
# text is in hand alone; the form's road (which selects the block itself) still goes down
proc tkey {} { xschem callback .drw 2 400 300 116 0 0 0 }
proc ekey {} { xschem callback .drw 2 400 300 101 0 0 0 }
rename enter_text enter_text_1956
proc enter_text {args} { set ::tctx::retval HANDTEXT ; set ::props {} ; return }
set CANKEY 1
group RD0 {
    fresh
    xschem select instance [idx x1]
    tkey
    set ::CANKEY [expr {([xschem get ui_state] & 1024) != 0}]
    catch {xschem abort_operation}
    xschem set_modify 0
}
# what = what is taken in hand; sel = the objects selected before; door = the way
proc ride {what sel door} {
    global scratch GUI
    fresh
    edit
    xschem backup write
    set ref [lines]
    set n0 [xschem get instances]
    foreach s $sel { xschem select instance [idx $s] }
    switch $what {
        text   { tkey }
        symbol { xschem place_symbol colib/blk.sym }
        pin    { set ::pin_new_name HANDPIN ; set ::pin_new_dir in ; xschem add_symbol_pin -place }
    }
    set hand [expr {([xschem get ui_state] & (1024 | 8192 | 16384)) != 0}]
    set into x1
    if {$what eq {symbol}} { set into [xschem getprop instance $n0 name] }
    switch $door {
        typed { set r [xschem descend] }
        form  { set r [hi_descend_current $into [list schematic schematic [file join $scratch blk.sch]] 1 edit] }
        key   { ekey ; set r [expr {[xschem get currsch] > 0}] }
        write { set r [xschem backup write] }
    }
    set down [expr {[xschem get currsch] > 0}]
    set infile [expr {[lines] eq $ref}]
    set back -
    if {$down} {
        xschem go_back
        xschem backup write
        set back [expr {[lines] eq $ref && [xschem get instances] == $n0}]
    }
    return [list $hand $r $down $infile $back]
}
group RD {
    # a text in hand with the user's selection riding along (the `t` key)
    if {!$CANKEY} {
        puts "skip: RD1 to RD6 the `t` key (a key press needs a display on this arm)"
    } else {
        check "RD1 `t` with the block selected, `xschem descend` typed: `t` dropped the selection (issue 2006), so nothing is selected to go down into: the sheet is not left and the file is as it was" \
            [ride text x1 typed] {1 0 0 1 -}
        check "RD2 the same through the form `Descend into x1` (its road)" [ride text x1 form] {1 1 1 1 1}
        check "RD3 the same through the key `e`: not down, the file as it was" [ride text x1 key] {1 0 0 1 -}
        check "RD4 `t` with the block selected, the write that leaves the sheet: every object of before, no text in hand" \
            [ride text x1 write] {1 1 0 1 -}
        check "RD5 `t` with several objects selected (two devices and the block), the write that leaves the sheet" \
            [ride text {R1 RD x1} write] {1 1 0 1 -}
        check "RD6 `t` with two devices selected, the form's road into the block" [ride text {R1 RD} form] {1 1 1 1 1}
    }
    # a symbol and a pin: their arms unselect; whatever was selected before is in the file all the same
    check "RD7 a symbol in hand, the block and a device selected before: `xschem descend` typed" \
        [ride symbol {x1 RD} typed] {1 1 1 1 1}
    check "RD8 ...the form's road into the symbol in hand" [ride symbol {x1 RD} form] {1 1 1 1 1}
    check "RD9 ...the write that leaves the sheet" [ride symbol {x1 RD} write] {1 1 0 1 -}
    if {$GUI} {
        check "RD10 ...the key `e`" [ride symbol {x1 RD} key] {1 1 1 1 1}
    } else {
        puts "skip: RD10 the key `e` with a symbol in hand (a key press needs a display)"
    }
    check "RD11 a pin in hand, the block and a device selected before: the write that leaves the sheet" \
        [ride pin {x1 RD} write] {1 1 0 1 -}
    check "RD12 ...`xschem descend` typed: nothing is selected to go down into, nothing is written, the sheet is not left" \
        [ride pin {x1 RD} typed] {1 0 0 1 -}
    set r [ride pin {x1 RD} form]
    check "RD13 ...the form's road into the block: down, and every object of before is on the sheet after the way back" \
        [list [lindex $r 1] [lindex $r 2] [has x1] [has RD] [has R1] [has V1]] {1 1 1 1 1 1}
}

rename enter_text {}
rename enter_text_1956 enter_text

# A COPY IN HAND IS LEFT OUT TOO (issue 2005; every paste was written at every door, issue
# 1956's third rule): a copy that hangs on the pointer is in no file and is not on the sheet
# after the way back; the original stands. A block that was CUT from this sheet keeps the rule
# as it was: it lives nowhere but in the clipboard, which the next Ctrl-c writes over, so it is
# written at every door and is on the sheet, put down, after the way back (M4 to M8).
# The rows read: in hand; the door's answer; down; blocks in the file; devices on the sheet
# after the way back, against the count with the paste in hand; the `*` (the edit made first).
proc pasted {cut door} {
    global scratch
    fresh
    edit
    set n0 [xschem get instances]
    xschem unselect_all ; xschem select instance [idx x1]
    if {$cut} { xschem cut } else { xschem copy ; xschem unselect_all }
    xschem paste
    set want [expr {$cut ? $n0 : $n0 + 1}]
    set hand [expr {([xschem get ui_state] & 256) != 0 && [xschem get instances] == $want}]
    set into [xschem getprop instance [expr {$want - 1}] name]
    switch $door {
        typed { set r [xschem descend] }
        form  { set r [hi_descend_current $into [list schematic schematic [file join $scratch blk.sch]] 1 edit] }
        key   { ekey ; set r [expr {[xschem get currsch] > 0}] }
        write { set r [xschem backup write] }
    }
    set down [expr {[xschem get currsch] > 0}]
    set blkfile [infile $::BLK]
    if {$down} { xschem go_back }
    return [list $hand $r $down $blkfile [expr {[xschem get instances] - $want}] [xschem get modified]]
}
group M {
    check "M1 a copy of the block in hand as a paste, `xschem descend` typed: down into it; the copy is NOT written, and not on the sheet after the way back" \
        [pasted 0 typed] {1 1 1 1 -1 1}
    check "M2 ...the form's road" [pasted 0 form] {1 1 1 1 -1 1}
    check "M3 ...the write that leaves the sheet does not hold it; it is still in hand" [pasted 0 write] {1 1 0 1 0 1}
    check "M4 THE BLOCK CUT from this sheet and in hand as a paste, `xschem descend` typed: written, and on the sheet after the way back (issue 1956's rule, kept for a cut)" \
        [pasted 1 typed] {1 1 1 1 0 1}
    check "M5 ...the form's road" [pasted 1 form] {1 1 1 1 0 1}
    check "M6 ...the write that leaves the sheet holds the block" [pasted 1 write] {1 1 0 1 0 1}
    if {$GUI} {
        check "M7 ...the key `e`" [pasted 1 key] {1 1 1 1 0 1}
    } else {
        puts "skip: M7 the key `e` with a paste in hand (a key press needs a display)"
    }
    # the block cut and in hand, a look into it by the form's road, a device COPIED below (the
    # clipboard no longer holds the block), back up: the block must be on the sheet
    fresh
    edit
    xschem unselect_all ; xschem select instance [idx x1]
    xschem cut ; xschem paste
    set into [xschem getprop instance [expr {[xschem get instances] - 1}] name]
    set r [hi_descend_current $into [list schematic schematic [file join $scratch blk.sch]] 1 edit]
    set down [expr {[xschem get currsch] > 0}]
    xschem unselect_all ; xschem select instance 0 ; xschem copy ; xschem unselect_all
    if {$down} { xschem go_back }
    check "M8 the block cut and in hand, a look into it, a device copied below, back up: the block is on the sheet and in the autosave file" \
        [list $down [xschem get instances] [has $into] [infile $::BLK] [xschem get modified]] {1 12 1 1 1}
}

group K {
    fresh
    edit
    set n0 [xschem get instances]
    check "K1 with nothing in hand the write holds every object of the sheet" \
        [list [xschem backup write] [infile {^C \{}] [infile $WIRE]] [list 1 $n0 1]
    if {$GUI} {
        xschem place_symbol colib/blk.sym
        xschem callback .drw 6 440 340 0 0 0 0 ; update idletasks
        xschem callback .drw 4 440 340 0 1 0 0 ; update idletasks
        check "K2 the click that puts the symbol down is an edit: the file holds it" \
            [list [expr {[xschem get instances] - $n0}] [expr {[infile $INST] - $n0}]] {1 1}
        xschem unselect_all ; xschem select instance [idx x1]
        set r [xschem descend] ; xschem go_back
        check "K3 ...and the symbol that was put down comes back from the way down and up" \
            [list $r [expr {[xschem get instances] - $n0}]] {1 1}
    } else {
        puts "skip: K2 K3 need a display (the click that puts the symbol down)"
    }
}

# the Command window, by a stand-in that answers nothing (and ends with return)
rename ciw_echo ciw_echo_1956
proc ciw_echo {args} { lappend ::said [lindex $args 0] ; return }
proc said {pat} { return [llength [lsearch -all -regexp $::said $pat]] }
group R {
    fresh
    set ::autosave_backup 0
    xschem unselect_all ; xschem select instance [idx RD] ; xschem delete ; xschem unselect_all
    set n1 [xschem get instances]
    xschem select instance [idx x1]
    set ::said {}
    set r [hi_descend_finish x1 schematic [file join $scratch blk.sch] 1 edit]
    check "R1 with the autosave off the dialog's way down from the edited bench is refused" \
        [list $r [at] [xschem get descend_error] [xschem get instances] [xschem get modified]] \
        [list 0 {0 tb.sch} unsaved-not-carried $n1 1]
    # on a display the editor has said its whole sentence; without one it says nothing there
    check "R2 the refusal's sentence, with its ways out, is said (on a display)" \
        [said {not going down\. .*File > Save}] [expr {$GUI ? 1 : 0}]
    check "R3 the raw line `hi_descend: cannot descend into x1 (...)` is not said under the sentence" \
        [said {^hi_descend: cannot descend into x1}] [expr {$GUI ? 0 : 1}]
    # Descend symbol takes the same road
    set ::said {}
    xschem unselect_all ; xschem select instance [idx x1]
    set r [hi_descend_finish x1 symbol [file join $scratch blk.sym] 1 edit]
    check "R4 Descend symbol: refused, the sentence once (on a display), no raw line under it" \
        [list $r [said {not going down\. }] [said {^hi_descend: cannot descend}]] \
        [expr {$GUI ? {0 1 0} : {0 0 1}}]
    # another reason: since issue 1982 a label has a sentence of its own in place of the line
    # (tests/headless/test_way_down_refused_stays_1982.tcl); one thing is said there, as before
    xschem set_modify 0
    set ::autosave_backup 1
    set ::said {}
    xschem unselect_all ; xschem select instance [idx l1]
    set r [hi_descend_finish l1 schematic [file join $scratch nothing.sch] 1 edit]
    check "R5 a refusal for another reason (a label) says its own sentence, once, and no raw line" \
        [list $r [said {^Descend: not going down\. 'l1' is not a block}] [said {^hi_descend: cannot descend into l1}] \
            [said {^Descend: |^hi_descend: }]] {0 1 0 1}
    xschem unselect_all
}
rename ciw_echo {}
rename ciw_echo_1956 ciw_echo

finish
