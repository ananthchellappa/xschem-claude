# test_way_down_refused_stays_1982.tcl -- issue 1982: the way down into a block whose
# schematic file is missing leaves the window on its sheet, and the refusals of the way
# down that had only the raw line `hi_descend: cannot descend into ...` say one sentence
# in a user's words (doc/claude/issues/1982-*.md; the card
# `way-down-into-a-block-whose-schematic-is-missing`).
#
# The user's steps: a block whose schematic file is not there (or a device that is not a
# block, or a block whose symbol is not found), `e`, OK in the form `Descend into ...`.
# For the missing file the window stood one level down on an empty sheet under the
# missing file's name, after a box `Unable to open file`, and the Command window had
# `hi_descend: cannot descend into x9 (load-failed)`.
#
#   A*  the schematic file is missing: the form's road, the toolbar's, the key's: the
#       level, the sheet, its edit, its `*`, the autosave FILE, the undo step, the
#       sentence, the status line, no box; the bare scripted verb is as it was
#   B*  the symbol is not found: the sentence and its short form, no raw line
#   C*  a device that is not a block, a label: the sentence at the form's road; the
#       doors that never said anything for a label still say nothing
#   D*  the cures the sentences name, followed; a block that has its file goes down
#   U*  (pass 2) a schematic file that is there and cannot be read
#   P*  (pass 2) a primitive cell, which has no schematic by design; a standard cell
#   O*  (pass 2) File > Open selected schematic in new window ends on the sentence
#   N*  (pass 2) the new tab's road: the block selected again, the short form for every reason
#   H*  (pass 2) the path the whole sentence names is the one File > Save as makes
#   Q*  (pass 2) the box Already open is not asked before a way down sure to be refused
#   W*  (pass 2) a full house: a refusal closes no tab that its press did not make
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R8-W-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name way_down_refused_stays_1982
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

set NOSYM [file join $scratch nosch.sym]
set NOSCH [file join $scratch nosch.sch]
file copy -force [file join $scratch blk.sym] $NOSYM

# the Command window and the boxes, by stand-ins that answer nothing (and end with return)
rename ciw_echo ciw_echo_1982
proc ciw_echo {args} { lappend ::said [lindex $args 0] ; return }
proc said {pat} { return [llength [lsearch -all -regexp $::said $pat]] }
set ::boxes 0
foreach b {alert_ tk_messageBox} {
    if {[info commands $b] ne {}} {
        rename $b ${b}_1982
        proc $b {args} { incr ::boxes ; return ok }
    }
}
# the bench with one more block, x9, whose schematic file is not there: an unsaved edit
proc bench9 {} {
    fresh
    file delete -force $::NOSCH
    xschem instance colib/nosch.sym 700 0 0 0 {name=x9}
    xschem wire 2000 2000 2100 2000
    xschem unselect_all
    set ::said {} ; set ::boxes 0
}
proc sel {nm} { xschem unselect_all ; xschem select instance [idx $nm] }
# what a refusal must leave: level and sheet, the count of devices, the `*`, the autosave file
proc stands {} {
    list [at] [xschem get instances] [xschem get modified] \
        [expr {[file exists $::TBB] ? [rbin $::TBB] : {nofile}}] [beside]
}
set SENT9 {^Descend: not going down\. The schematic of block 'x9' \(nosch\.sym\) is not there: .*nosch\.sch\. .*'schematic' attribute of 'x9' \(q\)}
set RAW {^hi_descend: cannot descend}
# anything the way down says in the Command window (with the action log on the window is told
# the actions too: they are not counted)
set ANY {^Descend: |^hi_descend: }

group A {
    bench9
    set before [stands]
    check "A0 the bench holds x9 unsaved, and its autosave file holds it" \
        [list [lindex $before 0] [lindex $before 2] [infile {^C \{[^\}]*nosch\.sym\}}] \
            [infile {^N 2000 2000 2100 2000 }]] {{0 tb.sch} 1 1 1}
    # the form's road (the user's `e`, then OK): hi_descend_current
    sel x9
    set r [hi_descend_current x9 [list schematic schematic $NOSCH] 1 edit]
    check "A1 the form's road into a block whose schematic file is missing: refused, with its reason" \
        [list $r [xschem get descend_error]] {0 schematic-file-missing}
    check "A2 the window is on the bench, with its edit, its `*`, its autosave file and nothing new beside it" \
        [expr {[stands] eq $before}] 1
    check "A3 one sentence in the Command window names the block, the file and what to do; no raw line; no box" \
        [list [said $SENT9] [said $RAW] [said $ANY] $::boxes] {1 0 1 0}
    check "A4 the status line has the short form, the way out first" \
        [string match "Not going down: save a new sheet as nosch.sch, or set 'schematic' on 'x9' (q).*" \
            [xschem get statusmsg]] 1
    # the toolbar's road
    bench9 ; set before [stands] ; sel x9
    set r [xschem descend -fallback]
    check "A5 the toolbar's road: refused, the window as it was, the sentence once on a display, no box" \
        [list $r [xschem get descend_error] [expr {[stands] eq $before}] [said $SENT9] [said $RAW] $::boxes] \
        [list 0 schematic-file-missing 1 [expr {$GUI ? 1 : 0}] 0 0]
    # the key's own road (the editor's `e` where the form is not bound to it)
    if {$GUI} {
        bench9 ; set before [stands] ; sel x9
        xschem callback .drw 2 400 300 101 0 0 0 ; update idletasks
        check "A6 the editor's own key e: refused, the window as it was, the sentence once, no box" \
            [list [xschem get descend_error] [expr {[stands] eq $before}] [said $SENT9] $::boxes] \
            {schematic-file-missing 1 1 0}
    } else {
        puts "skip: A6 needs a display (a key pressed in the drawing area)"
    }
    # the form's road into a new tab: no tab is left standing on a copy of the bench
    if {$GUI} {
        bench9 ; set before [stands] ; set w0 [llength [xschem windows]] ; sel x9
        set r [hi_descend_newwin x9 [list schematic schematic $NOSCH] tab 1 edit]
        update idletasks
        # (the road into a new tab writes the autosave file anew before it goes down, with the
        # nets' names on the wires, as it did: the file is read for what it holds, not by its bytes)
        set after [stands]
        check "A9 the form's road into a new tab: refused, no tab is left, the bench as it was (level, devices, `*`, files beside it), its autosave file holds the edit, the sentence once, no raw line" \
            [list $r [expr {[llength [xschem windows]] - $w0}] \
                [expr {[lrange $after 0 2] eq [lrange $before 0 2] && [lindex $after 4] eq [lindex $before 4]}] \
                [infile {^C \{[^\}]*nosch\.sym\}}] [infile {^N 2000 2000 2100 2000 }] [said $SENT9] [said $RAW]] \
            {0 0 1 1 1 1 0}
        check "A10 ...and the short form stands in the status line of the window the user is back on" \
            [string match "Not going down: save a new sheet as nosch.sch, or set 'schematic' on 'x9' (q).*" \
                [xschem get statusmsg]] 1
    } else {
        puts "skip: A9 A10 need a display (a new tab)"
    }
    # the undo list is as it was: one `u` takes the unsaved block away, `U` gives it back
    bench9 ; sel x9 ; xschem descend -fallback ; xschem unselect_all
    set n1 [list [xschem get wires] [xschem get instances]]
    xschem undo
    set n2 [list [xschem get wires] [xschem get instances]]
    xschem undo
    set n3 [list [xschem get wires] [xschem get instances]]
    xschem redo ; xschem redo
    set n4 [list [xschem get wires] [xschem get instances]]
    check "A7 after the refusal u takes the wire drawn before it away, u again the block, and U twice gives both back" \
        [list [expr {[lindex $n1 0] - [lindex $n2 0]}] [expr {[lindex $n2 1] - [lindex $n3 1]}] \
            [expr {$n4 eq $n1}] [at]] {1 1 1 {0 tb.sch}}
    # the scripted verb with no fallback is as it was (row A7 of test_descend_doors_1228)
    bench9 ; sel x9
    set r [xschem descend]
    check "A8 the scripted verb with no fallback is as it was: one level down, load-failed" \
        [list $r [xschem get currsch] [xschem get descend_error]] {0 1 load-failed}
    xschem set_modify 0 ; xschem go_back 0
}

group B {
    fresh
    xschem instance colib/missing.sym 700 0 0 0 {name=x8}
    xschem set_modify 1 ; xschem unselect_all
    set before [stands]
    set ::said {} ; set ::boxes 0
    sel x8
    set r [hi_descend_current x8 [list schematic schematic [file join $scratch missing.sch]] 1 edit]
    check "B1 a block whose symbol is not found: refused, the window as it was" \
        [list $r [string match missing-symbol:* [xschem get descend_error]] [expr {[stands] eq $before}]] {0 1 1}
    check "B2 one sentence names the block and the symbol that is not found and what to do; no raw line" \
        [list [said {^Descend: not going down\. The symbol of 'x8' is not found: .*missing\.sym\. Give 'x8' a symbol that is there \(q, the Symbol field\)}] \
            [said $RAW] [said $ANY]] {1 0 1}
    check "B3 the status line has the short form, the way out first" \
        [string match "Not going down: give 'x8' a symbol that is there (q), or put missing.sym back.*" \
            [xschem get statusmsg]] 1
    # a walk that goes down quietly (`xschem descend 1 0`) tells the Command window nothing
    set ::said {}
    sel x8
    set r [xschem descend 1 0]
    check "B4 a quiet walk over the block whose symbol is not found: refused, nothing in the Command window" \
        [list $r [string match missing-symbol:* [xschem get descend_error]] [said $ANY] [at]] {0 1 0 {0 tb.sch}}
    xschem unselect_all
    xschem set_modify 0
}

group C {
    fresh
    set before [stands]
    set ::said {} ; set ::boxes 0
    sel R1
    set r [hi_descend_current R1 [list schematic schematic [file join $scratch res.sch]] 1 edit]
    check "C1 a resistor at the form's road: refused, the window as it was" \
        [list $r [xschem get descend_error] [expr {[stands] eq $before}]] {0 not-descendable:resistor 1}
    check "C2 one sentence says it is not a block and what to do; no raw line" \
        [list [said {^Descend: not going down\. 'R1' is not a block: its symbol is a 'resistor', and there is no sheet under it\. Select a block}] \
            [said $RAW] [said $ANY]] {1 0 1}
    check "C3 the status line has the short form, the way out first" \
        [string match "Not going down: select a block. 'R1' is a 'resistor'*" [xschem get statusmsg]] 1
    set ::said {}
    sel l1
    set r [hi_descend_current l1 [list schematic schematic [file join $scratch nothing.sch]] 1 edit]
    check "C4 a label at the form's road: the sentence, no raw line" \
        [list $r [said {^Descend: not going down\. 'l1' is not a block: its symbol is a 'label'}] [said $RAW]] {0 1 0}
    # the doors that said nothing for a label say nothing (the lock of test_descend_inert_class)
    set ::said {}
    sel l1
    set r [xschem descend -fallback]
    check "C5 the toolbar's road on a label says nothing in the Command window, as before" \
        [list $r [said $ANY] [at]] {0 0 {0 tb.sch}}
    xschem unselect_all
}

group D {
    # the cure of A, first way: the file is made
    bench9
    file copy -force [file join $scratch blk.sch] $NOSCH
    sel x9
    set r [hi_descend_current x9 [list schematic schematic $NOSCH] 1 edit]
    check "D1 the cure followed (the file is made): the way down goes down" [list $r [at]] {1 {1 nosch.sch}}
    xschem go_back 0
    file delete -force $NOSCH
    # second way: the block's 'schematic' attribute names a schematic that is there
    bench9
    xschem setprop instance [idx x9] schematic colib/blk.sch
    sel x9
    set r [xschem descend -fallback]
    check "D2 the cure followed (the 'schematic' attribute names a file that is there): goes down" \
        [list $r [at]] {1 {1 blk.sch}}
    xschem set_modify 0 ; xschem go_back 0
    # the cure of B: the block is given a symbol that is there (what the Symbol field of q does)
    fresh
    xschem instance colib/missing.sym 700 0 0 0 {name=x8}
    xschem unselect_all
    xschem replace_symbol [idx x8] colib/blk.sym
    sel x8
    set r [xschem descend -fallback]
    check "D4 the cure followed (the block is given a symbol that is there): goes down" \
        [list $r [at]] {1 {1 blk.sch}}
    xschem set_modify 0 ; xschem go_back 0
    # a block that has its file goes down as before, by both roads, with nothing said
    fresh ; set ::said {} ; sel x1
    set r [hi_descend_current x1 [list schematic schematic [file join $scratch blk.sch]] 1 edit]
    set a1 [at] ; xschem go_back 0
    sel x1 ; set r2 [xschem descend -fallback] ; set a2 [at] ; xschem go_back 0
    check "D3 a block that has its schematic file goes down by the form's road and the toolbar's, nothing said" \
        [list $r $a1 $r2 $a2 [said $ANY]] {1 {1 blk.sch} 1 {1 blk.sch} 0}
}

# ---- repair pass 2 (the second reader's findings F1, F2, F3, F5, F6, F7) ----

group U {
    # F2: a schematic file that is there and cannot be read
    set USYM [file join $scratch unread.sym] ; set USCH [file join $scratch unread.sch]
    file copy -force [file join $scratch blk.sym] $USYM
    file copy -force [file join $scratch blk.sch] $USCH
    fresh
    xschem instance colib/unread.sym 700 0 0 0 {name=x7}
    xschem wire 2000 2000 2100 2000
    xschem unselect_all
    file attributes $USCH -permissions 0000
    if {[file readable $USCH]} {
        puts "skip: U1 U2 U3 a file with no read permission is readable here (a privileged user)"
    } else {
        set before [stands] ; set ::said {} ; set ::boxes 0
        sel x7
        set r [hi_descend_current x7 [list schematic schematic $USCH] 1 edit]
        check "U1 a block whose schematic file is there and cannot be read, the form's road: refused with its reason, the window as it was, no box" \
            [list $r [xschem get descend_error] [expr {[stands] eq $before}] $::boxes] {0 schematic-file-unreadable 1 0}
        check "U2 one sentence says the file is there and cannot be read, and what to do; no raw line; the short form in the status line" \
            [list [said {^Descend: not going down\. The schematic of block 'x7' \(unread\.sym\) is there and cannot be read: .*unread\.sch\. Make that file readable}] \
                [said $RAW] [said $ANY] \
                [string match "Not going down: make unread.sch readable, then go down again.*" [xschem get statusmsg]]] {1 0 1 1}
        set ::said {} ; set before [stands] ; sel x7
        set r [xschem descend -fallback]
        check "U2b the toolbar's road: the same, the window as it was" \
            [list $r [xschem get descend_error] [expr {[stands] eq $before}] $::boxes] {0 schematic-file-unreadable 1 0}
        file attributes $USCH -permissions 0644
        sel x7
        set r [xschem descend -fallback]
        check "U3 the cure followed (the file made readable): goes down" [list $r [at]] {1 {1 unread.sch}}
        xschem go_back 0
    }
    catch {file attributes $USCH -permissions 0644}
    xschem set_modify 0
    file delete -force $USYM $USCH
}

group P {
    # F3: a cell that has no schematic by design (type=primitive) is not told to save one
    set PSYM [file join $scratch prim.sym] ; set PSCH [file join $scratch prim.sch]
    wfile $PSYM [string map {type=subcircuit type=primitive} [rbin [file join $scratch blk.sym]]]
    file delete -force $PSCH
    fresh
    xschem instance colib/prim.sym 700 0 0 0 {name=xp}
    xschem wire 2000 2000 2100 2000
    xschem unselect_all
    set before [stands] ; set ::said {} ; set ::boxes 0
    sel xp
    set r [hi_descend_current xp [list schematic schematic $PSCH] 1 edit]
    check "P1 a primitive cell with no schematic, the form's road: refused with its reason, the window as it was, no box" \
        [list $r [xschem get descend_error] [expr {[stands] eq $before}] $::boxes] {0 primitive-no-schematic 1 0}
    check "P2 one sentence says what it is; neither form tells the user to save a sheet or set an attribute; no raw line" \
        [list [said {^Descend: not going down\. 'xp' \(prim\.sym\) is a primitive cell: a cell of a library that has a symbol and no schematic}] \
            [said {save|Save|attribute}] [regexp {save|attribute} [xschem get statusmsg]] [said $RAW] [said $ANY] \
            [string match "Not going down: 'xp' (prim.sym) is a primitive cell, it has no schematic.*" [xschem get statusmsg]]] \
        {1 0 0 0 1 1}
    # the one thing the sentence names: Edit > Push symbol shows its symbol
    sel xp
    set r [xschem descend_symbol]
    check "P3 what the sentence names is there: Push symbol shows the cell's symbol" [list $r [at]] {1 {1 prim.sym}}
    xschem set_modify 0 ; xschem go_back 0
    # a standard cell of the tree's own library, when the tree holds it
    set STD [file join $repo sky130A xschem_libs sky130_stdcells inv_1 symbol inv_1.sym]
    if {![file exists $STD]} {
        puts "skip: P4 the standard cell sky130_stdcells/inv_1 is not in this tree"
    } else {
        fresh
        xschem instance $STD 700 0 0 0 {name=xinv}
        xschem unselect_all
        set ::said {} ; set ::boxes 0 ; set lv [at]
        sel xinv
        set r [xschem descend -fallback]
        check "P4 a standard cell (sky130_stdcells/inv_1): refused as a primitive cell, the window stays, no box, nothing about saving a sheet" \
            [list $r [xschem get descend_error] [expr {[at] eq $lv}] $::boxes [regexp {save|attribute} [xschem get statusmsg]] \
                [string match "Not going down: 'xinv' (inv_1.sym) is a primitive cell*" [xschem get statusmsg]]] \
            {0 primitive-no-schematic 1 0 0 1}
        xschem set_modify 0
    }
    # the neighbour that must still go down: a primitive that HAS its schematic
    file copy -force [file join $scratch blk.sch] $PSCH
    fresh
    xschem instance colib/prim.sym 700 0 0 0 {name=xp}
    sel xp
    set r [xschem descend -fallback]
    check "P5 a primitive cell that has its schematic file goes down as before" [list $r [at]] {1 {1 prim.sch}}
    xschem set_modify 0 ; xschem go_back 0
    xschem set_modify 0
    file delete -force $PSYM $PSCH
}

group O {
    # F5: File > Open selected schematic in new window (open_sub_schematic) ends on a sentence
    bench9 ; set w0 [llength [xschem windows]] ; set before [stands]
    set r [open_sub_schematic x9]
    set after [stands]
    check "O1 Open selected schematic in new window on a block whose schematic is missing: refused, no window left, the bench as it was (level, devices, `*`, files beside it)" \
        [list $r [expr {[llength [xschem windows]] - $w0}] \
            [expr {[lrange $after 0 2] eq [lrange $before 0 2] && [lindex $after 4] eq [lindex $before 4]}]] {0 0 1}
    check "O2 it ends on the sentence, once, and not on the program's words; the short form is in the status line of the window the user is back on; the block is selected again" \
        [list [said $SENT9] [said {^Open in new window: cannot descend}] [said $RAW] \
            [string match "Not going down: save a new sheet as nosch.sch, or set 'schematic' on 'x9' (q).*" [xschem get statusmsg]] \
            [lindex [xschem selected_set] 0]] {1 0 0 1 x9}
    # a device that is not a block at that door: the sentence of the form's road
    fresh ; set ::said {}
    set r [open_sub_schematic R1]
    check "O3 the same door on a resistor: the sentence that it is not a block, once; not the program's words" \
        [list $r [said {^Descend: not going down\. 'R1' is not a block}] [said {^Open in new window: cannot descend}] \
            [string match "Not going down: select a block. 'R1' is a 'resistor'*" [xschem get statusmsg]]] {0 1 0 1}
    xschem unselect_all
}

group N {
    # F6: the form's road into a new tab, refused: the block is selected again in the window the
    # user is back on; and a refusal of issue 1951's kind (the bench's autosave file read-only)
    # leaves its short form in that window's status line too
    bench9 ; sel x9
    set r [hi_descend_newwin x9 [list schematic schematic $NOSCH] tab 1 edit]
    check "N1 after the refused way down into a new tab the block is selected again" \
        [list $r [lindex [xschem selected_set] 0] [xschem get current_win_path]] {0 x9 .drw}
    fresh
    xschem wire 2000 2000 2100 2000
    file attributes $TBB -permissions 0444
    if {[file writable $TBB]} {
        puts "skip: N2 the autosave file is writable although read-only (a privileged user)"
    } else {
        set w0 [llength [xschem windows]] ; set ::descend_refused_brief {}
        sel x1
        set r [hi_descend_newwin x1 [list schematic schematic [file join $scratch blk.sch]] tab 1 edit]
        check "N2 the bench's autosave file read-only, the form's New tab on a good block: refused, no tab left, and the refusal's own short form stands in the status line of the window the user is back on" \
            [list $r [expr {[llength [xschem windows]] - $w0}] [expr {$::descend_refused_brief ne {}}] \
                [expr {[xschem get statusmsg] eq $::descend_refused_brief}] [lindex [xschem selected_set] 0]] {0 0 1 1 x1}
    }
    catch {file attributes $TBB -permissions 0644}
    xschem set_modify 0
}

group H {
    # F7: in a library whose cells are folders the sentence names the path File > Save as makes
    # (the cell's schematic view), where the way down then finds it
    set mlib [file join $scratch mlib]
    file mkdir [file join $mlib mnos symbol]
    file copy -force [file join $scratch blk.sym] [file join $mlib mnos symbol mnos.sym]
    set HOME9 [file join $mlib mnos schematic mnos.sch]
    fresh
    xschem instance mlib/mnos 700 0 0 0 {name=x6}
    xschem unselect_all
    set ::said {}
    sel x6
    set r [xschem descend -fallback]
    set whole {} ; catch {set whole $::descend_refused_msg}
    check "H1 a block of a library of cell folders whose schematic is missing: the whole sentence names the cell's schematic view, not a file in the symbol's folder" \
        [list $r [xschem get descend_error] [expr {[string first "is not there: [file normalize $HOME9]." $whole] >= 0}] \
            [regexp {/symbol/mnos\.sch} $whole]] {0 schematic-file-missing 1 0}
    file mkdir [file dirname $HOME9]
    file copy -force [file join $scratch blk.sch] $HOME9
    sel x6
    set r [xschem descend -fallback]
    check "H2 the cure followed (that file is made): the way down finds it" [list $r [at]] {1 {1 mnos.sch}}
    xschem set_modify 0 ; xschem go_back 0
    xschem set_modify 0
    file delete -force [file join $mlib mnos]
}

group Q {
    # the box `Already open` (issue 1961) is not asked before a way down that is sure to be
    # refused: no tab is made, so there is nothing to warn of. Pressed as a hand presses
    # (by_hand); the box is stood in for and answers OK.
    if {!$GUI} {
        puts "skip: Q1 Q2 Q3 Q4 need a display (the box Already open is asked only on one)"
    } else {
        bench9 ; sel x9 ; set ::boxes 0
        set r [by_hand [list hi_descend_newwin x9 [list schematic schematic $NOSCH] tab 1 edit]]
        check "Q1 pressed by a hand, the form's New tab on a block whose schematic is missing: refused, and the box Already open is not asked for a tab that will not be made" \
            [list $r $::boxes] {0 0}
        bench9 ; set ::boxes 0
        set r [by_hand [list open_sub_schematic x9]]
        check "Q2 the same at File > Open selected schematic in new window" [list $r $::boxes] {0 0}
        fresh ; set ::boxes 0
        set r [by_hand [list open_sub_schematic R1]]
        check "Q3 the same on a device that is not a block" [list $r $::boxes] {0 0}
        # the neighbour that must still be asked: a block that has its schematic
        fresh ; set ::boxes 0 ; set w0 [llength [xschem windows]] ; sel x1
        set r [by_hand [list hi_descend_newwin x1 [list schematic schematic [file join $scratch blk.sch]] tab 1 edit]]
        check "Q4 a block that has its schematic: the box is asked as before (answered OK), and the tab is made" \
            [list $r $::boxes [expr {[llength [xschem windows]] - $w0}]] {1 1 1}
        catch {xschem new_schematic switch .drw}
        catch {xschem new_schematic destroy_all force}
        catch {xschem new_schematic switch .drw}
        xschem set_modify 0
    }
}

group W {
    # F1: a full house. No tab or window that this press did not make is closed.
    bench9
    set guard 0
    while {[llength [xschem windows]] < 20 && [incr guard] < 40} {
        xschem unselect_all
        xschem schematic_in_new_window force
        catch {xschem new_schematic switch .drw}
    }
    set full [llength [xschem windows]]
    xschem unselect_all
    xschem schematic_in_new_window force
    catch {xschem new_schematic switch .drw}
    set last [xschem get last_created_window]
    set n0 [llength [xschem windows]]
    # pass 3: the tab made last holds a sheet of its own with two wires not saved
    xschem new_schematic switch $last
    xschem load [file join $scratch blk.sch]
    xschem wire 3000 3000 3100 3000 ; xschem wire 3000 3100 3100 3100
    set held [list [file tail [xschem get schname]] [xschem get wires] [xschem get modified]]
    xschem new_schematic switch .drw
    sel x9
    set ::said {}
    set r [hi_descend_newwin x9 [list schematic schematic $NOSCH] tab 1 edit]
    set names {} ; foreach w [xschem windows] { lappend names [lindex $w 0] }
    check "W1 a full house (no more tabs can be made): the form's New tab on a block whose schematic is missing is refused and NO tab is closed: the house was full; the count; the tab made last is there; the window the user is on" \
        [list $r [expr {$full == $n0 && $n0 > 1}] [expr {[llength [xschem windows]] - $n0}] [expr {$last in $names}] \
            [xschem get current_win_path]] {0 1 0 1 .drw}
    # WHAT THAT TAB HOLDS is read where issue 1988's guard is in the tree (the join with the
    # eighth round's item N: hi_descend_house_full, asked first in hi_descend_newwin). Without
    # it the older take-over writes the bench into the tab before the way down is tried.
    set holds {}
    if {$last in $names} {
        xschem new_schematic switch $last
        set holds [list [file tail [xschem get schname]] [xschem get wires] [xschem get modified]]
        xschem new_schematic switch .drw
    }
    if {[info procs hi_descend_house_full] ne {}} {
        check "W1b ...and the tab made last holds what it held: its sheet, its wires with the two not saved, its `*`" $holds $held
    } else {
        puts "skip: W1b what the tab made last holds after the press is read at the join (issue 1988's guard is not in this tree): it held {$held} and holds {$holds}"
    }
    catch {xschem new_schematic switch $last ; xschem set_modify 0 ; xschem new_schematic switch .drw}
    catch {xschem new_schematic switch .drw}
    catch {xschem new_schematic destroy_all force}
    catch {xschem new_schematic switch .drw}
    xschem set_modify 0
}

rename ciw_echo {}
rename ciw_echo_1982 ciw_echo
foreach b {alert_ tk_messageBox} {
    if {[info commands ${b}_1982] ne {}} { rename $b {} ; rename ${b}_1982 $b }
}
file delete -force $NOSYM $NOSCH
finish
