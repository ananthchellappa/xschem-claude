# test_way_down_form_and_attribute_2009.tcl -- issue 2009: the form `Descend into ...`
# names the file the refusal names, and a block whose `schematic` attribute names a file
# that is not there is refused with a sentence and a short form like the other refusals
# of the way down (doc/claude/issues/2009-*.md; the cards
# `descend-form-names-another-missing-file-than-the-refusal-does` and
# `schematic-attribute-naming-a-missing-file-still-says-a-raw-line`).
#
# The user's steps: a block whose schematic is missing, `e`: the form's `View:` line named
# `<cell>/symbol/<cell>.sch  (missing)` while the refusal named `<cell>/schematic/<cell>.sch`,
# the file to make; for a voltage source the line named a schematic nobody is to make. A
# block whose `schematic` attribute names a missing file: boxes, then the raw line
# `hi_descend: cannot descend into x9 (view-missing)`, a status sentence whose end was cut,
# and at the form's `New tab` a silent status line.
#
#   F*  the form's `View:` line and the refusal name one file; a device that is not a
#       block and a primitive cell name no file to make
#   A*  the attribute names a missing file and the cell's own schematic is there: the
#       question is asked as before; after `No` the sentence, its short form, no raw line,
#       at every door; `Yes` goes down as before; without a display as before
#   B*  ...and the cell's own schematic cannot be opened either: no box at all
#   V*  a view picked in the form whose file is gone
#   S*  the attribute stands on the symbol
#   C*  the cures the sentences name, followed
#   K*  neighbours kept: an attribute that names a file that is there goes down, unasked
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R9-D-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name way_down_form_and_attribute_2009
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

set NOSYM [file join $scratch nosch.sym]
set NOSCH [file join $scratch nosch.sch]
file copy -force [file join $scratch blk.sym] $NOSYM
set BLK2 [file join $scratch blk2.sch]
file copy -force [file join $scratch blk.sch] $BLK2
# a symbol that names its schematic itself, by an attribute of its own
set SATTR [file join $scratch sattr.sym]
wfile $SATTR [string map [list "type=subcircuit\n" "type=subcircuit\nschematic=colib/gone2.sch\n"] [rbin [file join $scratch blk.sym]]]
file copy -force [file join $scratch blk.sch] [file join $scratch sattr.sch]
# a primitive cell (a symbol and no schematic by design)
set PSYM [file join $scratch prim.sym]
wfile $PSYM [string map {type=subcircuit type=primitive} [rbin [file join $scratch blk.sym]]]
# a block of a library whose cells are folders, with no schematic yet
set mlib [file join $scratch mlib]
file mkdir [file join $mlib mnos symbol]
file copy -force [file join $scratch blk.sym] [file join $mlib mnos symbol mnos.sym]
set HOME9 [file normalize [file join $mlib mnos schematic mnos.sch]]

# the Command window, the boxes and the question, by stand-ins (each ends with return)
rename ciw_echo ciw_echo_2009
proc ciw_echo {args} { lappend ::said [lindex $args 0] ; return }
proc said {pat} { return [llength [lsearch -all -regexp $::said $pat]] }
set ::boxes 0 ; set ::asks 0 ; set ::answer no
foreach b {alert_ tk_messageBox} {
    if {[info commands $b] ne {}} {
        rename $b ${b}_2009
        proc $b {args} { incr ::boxes ; return ok }
    }
}
rename ask_save ask_save_2009
proc ask_save {args} { incr ::asks ; set ::asked [lindex $args 0] ; return $::answer }

# the bench with the blocks of this suite, and one unsaved wire
proc bench {} {
    fresh
    file delete -force $::NOSCH
    xschem instance colib/blk.sym 700 0 0 0 {name=x9 schematic=colib/gone.sch}
    xschem instance colib/nosch.sym 900 0 0 0 {name=x8 schematic=colib/gone.sch}
    xschem instance colib/nosch.sym 1100 0 0 0 {name=x7}
    xschem instance colib/prim.sym 1300 0 0 0 {name=xp}
    xschem instance mlib/mnos 1500 0 0 0 {name=x6}
    xschem instance colib/sattr.sym 1700 0 0 0 {name=xs}
    xschem instance colib/blk.sym 1900 0 0 0 {name=x5 schematic=colib/blk2.sch}
    xschem instance colib/nosuchsym.sym 2100 0 0 0 {name=xm}
    xschem instance colib/nosch.sym 2300 0 0 0 {name=xk schematic=colib/blk2.sch}
    xschem wire 2000 2000 2100 2000
    xschem unselect_all
    set ::said {} ; set ::boxes 0 ; set ::asks 0 ; set ::answer no
}
proc sel {nm} { xschem unselect_all ; xschem select instance [idx $nm] }
proc stands {} {
    list [at] [xschem get instances] [xschem get wires] [xschem get modified] \
        [expr {[file exists $::TBB] ? [rbin $::TBB] : {nofile}}] [beside]
}
proc quiet {} { set ::said {} ; set ::boxes 0 ; set ::asks 0 }
proc tabs_down {} {
    catch {xschem new_schematic switch .drw}
    catch {xschem new_schematic destroy_all force}
    catch {xschem new_schematic switch .drw}
}
# the row the form opens on for a device, as the form picks it
proc defrow {inst} {
    return [hi_descend_pick_view [hi_descend_enum_views $inst] {} {} [hi_descend_inst_defsch $inst]]
}
# what the form's `View:` line reads for a device: on a display the form itself is opened,
# its line read and Cancel pressed; without one the line's text is asked of the proc that
# gives it. ::formw: the form's requested width beside the screen's.
proc formline {inst} {
    if {!$::GUI} { return [hi_descend_dlg_pathtext $inst [defrow $inst]] }
    set ::formtext {<the form did not come up>}
    sel $inst
    set ::formpoll [after 50 [list formline_read 0]]
    hi_descend_dialog $inst
    after cancel $::formpoll
    xschem unselect_all
    return $::formtext
}
# polled with a bound (a minute), not after a fixed wait: the machine is shared
proc formline_read {n} {
    if {[winfo exists .hi_descend.b.cancel]} {
        update idletasks
        set ::formtext [.hi_descend.view.path cget -text]
        set ::formw [list [winfo reqwidth .hi_descend] [winfo screenwidth .]]
        .hi_descend.b.cancel invoke
    } elseif {$n < 1200} {
        set ::formpoll [after 50 [list formline_read [expr {$n + 1}]]]
    }
}
set RAW {^hi_descend: cannot descend|^Open in new window: cannot descend}
set ANY {^Descend: |^hi_descend: |^Open in new window: }
set SENT9 {^Descend: not going down\. The 'schematic' attribute of block 'x9' names colib/gone\.sch, and that file is not there: /.*/gone\.sch\. Correct the attribute \(q\) so that it names a schematic that is there, or clear it to go down into the cell's own schematic \(blk\.sch\), then go down again\. Nothing was opened; the sheet is as it was\.$}
set BRIEF9 "Not going down: correct or clear 'schematic' on 'x9' (q). It names gone.sch, which is not there."
set SENT8 {^Descend: not going down\. The 'schematic' attribute of block 'x8' names colib/gone\.sch, and that file is not there: /.*/gone\.sch\. Correct the attribute \(q\) so that it names a schematic that is there, then go down again\. \(The cell's own schematic, nosch\.sch, cannot be opened either\.\) Nothing was opened; the sheet is as it was\.$}
set BRIEF8 "Not going down: correct 'schematic' on 'x8' (q). It names gone.sch, which is not there."
set SENTS {^Descend: not going down\. The symbol of block 'xs' names the schematic colib/gone2\.sch \(its 'schematic' attribute\), and that file is not there: /.*/gone2\.sch\. Give 'xs' a 'schematic' attribute of its own that names a schematic that is there \(q\), or correct the symbol's, then go down again\. Nothing was opened; the sheet is as it was\.$}
set BRIEFS "Not going down: set 'schematic' on 'xs' (q) to a file that is there. Its symbol names gone2.sch, which is not there."

group F {
    bench
    set GONE [hi_descend_inst_defsch x9]
    # a block of a library whose cells are folders: the line names the file the refusal names
    set line [formline x6]
    sel x6 ; set r [xschem descend -fallback]
    set whole {} ; catch {set whole $::descend_refused_msg}
    check "F1 a block of a library of cell folders whose schematic is missing: the form's View line names the file to make, and it is the file the refusal names" \
        [list $line $r [expr {[string first "is not there: $HOME9." $whole] >= 0}]] [list "$HOME9  (missing)" 0 1]
    check "F1b ...not the file beside the symbol" [regexp {/symbol/mnos\.sch} $line] 0
    # a voltage source: no schematic is named for a device that has none to make
    set line [formline V1]
    check "F2 a voltage source: the line names no schematic file; it says what the device is and where its symbol is shown" \
        [list $line [regexp {\.sch} $line]] \
        [list "not a block: 'V1' is a 'vsource' (Edit > Push symbol shows its symbol)" 0]
    sel V1 ; set r [xschem descend_symbol]
    check "F2b what the line names is there: Push symbol shows the symbol of the source" [list $r [at]] {1 {1 vsource.sym}}
    xschem set_modify 0 ; xschem go_back 0
    # a primitive cell with no schematic
    set line [formline xp]
    check "F3 a primitive cell with no schematic: the line names no file to make" \
        $line "no schematic: 'xp' is a primitive cell (Edit > Push symbol shows its symbol)"
    # a block whose symbol is not found: the cure of its own refusal, not a schematic to make
    set line [formline xm]
    sel xm ; set r [xschem descend -fallback]
    check "F8 a block whose symbol is not found: the line names no schematic file and does not send the user to Push symbol; it names the cure the refusal names" \
        [list $line [regexp {\.sch|Push symbol} $line] $r [string match missing-symbol:* [xschem get descend_error]] \
            [string match "Not going down: give 'xm' a symbol that is there (q),*" [xschem get statusmsg]]] \
        [list "symbol not found: give 'xm' a symbol that is there (q), or put its symbol file back" 0 0 1 1]
    # the neighbours that stay as they were
    check "F4 a block of a library of plain files whose schematic is missing: the file, with (missing), as before" \
        [formline x7] "$NOSCH  (missing)"
    check "F5 a block that has its schematic: the file alone, as before" [formline x1] [file join $scratch blk.sch]
    # a `schematic` attribute that names a missing file: the line names the file the refusal names
    set line [formline x9]
    quiet ; set ::answer no ; sel x9 ; set r [xschem descend -fallback]
    set whole {} ; catch {set whole $::descend_refused_msg}
    if {$GUI} {
        check "F6 a block whose schematic attribute names a missing file: the form's line and the refusal name one file" \
            [list $line $r [expr {[string first "is not there: $GONE." $whole] >= 0}]] [list "$GONE  (missing)" 0 1]
        check "F7 the form with its longest line is not wider than the screen" \
            [expr {[lindex $::formw 0] <= [lindex $::formw 1]}] 1
    } else {
        check "F6 a block whose schematic attribute names a missing file: the form's line names that file" $line "$GONE  (missing)"
        xschem set_modify 0 ; catch {xschem go_back 0}
        puts "skip: F7 needs a display (the form's width beside the screen's)"
    }
}

group A {
    if {!$GUI} {
        # without a display nobody is asked: the cell's own schematic is opened and the status line says so, as before
        bench ; sel x9
        set r [xschem descend -fallback]
        check "A7 without a display the way down opens the cell's own schematic and says so, as before" \
            [list $r [at] [string match {*Opened the cell's own schematic instead.} [xschem get statusmsg]]] {1 {1 blk.sch} 1}
        xschem set_modify 0 ; xschem go_back 0
        puts "skip: A1 A2 A3 A4 A5 A6 need a display (the question is asked only on one)"
    } else {
        # the toolbar's road, answered No
        bench ; set before [stands] ; set ::answer no ; sel x9
        set r [xschem descend -fallback]
        check "A1 the toolbar's road, the question answered No: refused with its reason, asked once, no other box, the window as it was" \
            [list $r [xschem get descend_error] $::asks $::boxes [expr {[stands] eq $before}]] {0 view-missing 1 0 1}
        check "A1b one sentence in the Command window names the block, the attribute's value and the file; no raw line" \
            [list [said $SENT9] [said $RAW] [said $ANY]] {1 0 1}
        check "A1c the status line has the short form whole, the way out first" [xschem get statusmsg] $BRIEF9
        # the form's road in the window itself
        bench ; set before [stands] ; set ::answer no ; sel x9
        set r [hi_descend_current x9 [defrow x9] 1 edit]
        check "A2 the form's OK in the window itself, answered No: refused, the sentence once, no raw line, the short form, the window as it was" \
            [list $r [said $SENT9] [said $RAW] [said $ANY] [xschem get statusmsg] [expr {[stands] eq $before}]] \
            [list 0 1 0 1 $BRIEF9 1]
        # answered Yes: the cell's own schematic, as before
        bench ; set ::answer yes ; sel x9
        set r [xschem descend -fallback]
        check "A3 the question answered Yes: the cell's own schematic is opened, as before; nothing is said of a refusal" \
            [list $r [at] $::asks [said $ANY]] {1 {1 blk.sch} 1 0}
        xschem set_modify 0 ; xschem go_back 0
        # the form's New tab, pressed by a hand, answered No
        bench ; set before [stands] ; set w0 [llength [xschem windows]] ; set ::answer no ; sel x9
        set r [by_hand [list hi_descend_newwin x9 [defrow x9] tab 1 edit]]
        update idletasks
        set after [stands]
        check "A4 the form's New tab, answered No: refused, no tab is left, the bench's level, sheet, devices, wires and `*` as they were, the block selected again" \
            [list $r [expr {[llength [xschem windows]] - $w0}] [expr {[lrange $after 0 3] eq [lrange $before 0 3]}] \
                [lindex [xschem selected_set] 0]] {0 0 1 x9}
        check "A4b ...the sentence once, no raw line, and the short form in the status line of the window the user is back on" \
            [list [said $SENT9] [said $RAW] [xschem get statusmsg]] [list 1 0 $BRIEF9]
        tabs_down
        # File > Open selected schematic in new window
        bench ; set w0 [llength [xschem windows]] ; set ::answer no ; sel x9
        set r [by_hand [list open_sub_schematic]]
        update idletasks
        check "A5 File > Open selected schematic in new window, answered No: refused, no window is left, the sentence once, no raw line, the short form" \
            [list $r [expr {[llength [xschem windows]] - $w0}] [said $SENT9] [said $RAW] [xschem get statusmsg]] \
            [list 0 0 1 0 $BRIEF9]
        tabs_down
        # the editor's own key
        bench ; set before [stands] ; set ::answer no ; sel x9
        xschem callback .drw 2 400 300 101 0 0 0 ; update idletasks
        check "A6 the editor's own key e, answered No: refused, the window as it was, the sentence once, the short form" \
            [list [xschem get descend_error] [expr {[stands] eq $before}] [said $SENT9] [said $RAW] [xschem get statusmsg]] \
            [list view-missing 1 1 0 $BRIEF9]
    }
}

group B {
    bench
    check "B4 the way down is sure to be refused where the attribute's file and the cell's own are both not there; not where the cell's own can be opened; not for a block that has its file" \
        [list [descend_sure_refusal x8] [descend_sure_refusal x9] [descend_sure_refusal x5] [descend_sure_refusal x1]] {1 0 0 0}
    if {!$GUI} {
        sel x8
        set r [xschem descend -fallback]
        check "B5 without a display: the cell's own schematic is tried and its refusal says that file is not there, as before" \
            [list $r [xschem get descend_error] [at]] {0 schematic-file-missing {0 tb.sch}}
        puts "skip: B1 B2 B3 B6 need a display (the boxes are asked only on one)"
    } else {
        bench ; set before [stands] ; sel x8
        set r [xschem descend -fallback]
        check "B1 the cell's own schematic is not there either: refused with no question and no box, the window as it was" \
            [list $r [xschem get descend_error] $::asks $::boxes [expr {[stands] eq $before}]] {0 view-missing 0 0 1}
        check "B1b the sentence says both, once; the short form names the one cure" \
            [list [said $SENT8] [said $RAW] [said $ANY] [xschem get statusmsg]] [list 1 0 1 $BRIEF8]
        bench ; set n0 [xschem get wires] ; sel x8
        set r [xschem descend -fallback]
        xschem unselect_all
        xschem undo ; set n1 [xschem get wires] ; xschem redo ; set n2 [xschem get wires]
        check "B6 the refusal is no step of the undo list: u takes back the wire drawn before it, U draws it again" \
            [list $r [expr {$n1 - $n0}] [expr {$n2 - $n0}]] {0 -1 0}
        bench ; set w0 [llength [xschem windows]] ; sel x8
        set r [by_hand [list hi_descend_newwin x8 [defrow x8] tab 1 edit]]
        update idletasks
        check "B2 the form's New tab: neither the box Already open nor the question comes before the refusal; no tab is left; the short form in the window the user is back on" \
            [list $r $::boxes $::asks [expr {[llength [xschem windows]] - $w0}] [said $SENT8] [said $RAW] [xschem get statusmsg]] \
            [list 0 0 0 0 1 0 $BRIEF8]
        tabs_down
        bench ; set w0 [llength [xschem windows]] ; sel x8
        set r [by_hand [list open_sub_schematic]]
        update idletasks
        check "B3 the same at File > Open selected schematic in new window" \
            [list $r $::boxes $::asks [expr {[llength [xschem windows]] - $w0}] [said $SENT8] [said $RAW] [xschem get statusmsg]] \
            [list 0 0 0 0 1 0 $BRIEF8]
        tabs_down
    }
}

group V {
    if {!$GUI} {
        puts "skip: V1 V2 need a display (a view is picked in the form)"
    } else {
        # a view picked in the form whose file is gone, on a block whose own schematic is missing too
        set GV [file join $scratch gone_view.sch]
        set row [list gone_view schematic $GV]
        bench ; set before [stands] ; sel x7
        set line [hi_descend_dlg_pathtext x7 $row]
        set r [hi_descend_current x7 $row 1 edit]
        check "V1 a view picked in the form whose file is gone, the cell's own schematic missing too: the refusal names the file the form named, with no box, the window as it was" \
            [list $line $r [xschem get descend_error] $::asks $::boxes [expr {[stands] eq $before}] \
                [said {^Descend: not going down\. The view picked for block 'x7' is not there: /.*/gone_view\.sch\. Pick another view in the form Descend, then go down again\. Nothing was opened; the sheet is as it was\.$}] \
                [said $RAW] [xschem get statusmsg]] \
            [list "$GV  (missing)" 0 view-missing 0 0 1 1 0 "Not going down: pick another view of 'x7' in the form. gone_view.sch is not there."]
        # the cell's own view picked for a block whose attribute names another file: the words of issue 1982, as before
        bench ; sel xk
        set r [hi_descend_current xk [list schematic schematic $NOSCH] 1 edit]
        check "V2 the cell's own view picked in the form, its file missing: the refusal names the file to make, as before" \
            [list $r [xschem get descend_error] \
                [string match "Not going down: save a new sheet as nosch.sch, or set 'schematic' on 'xk' (q).*" [xschem get statusmsg]]] \
            {0 schematic-file-missing 1}
    }
}

group S {
    if {!$GUI} {
        puts "skip: S1 S2 need a display (the refusal of an attribute's missing file is made only on one)"
    } else {
        bench ; set before [stands] ; set ::answer no ; sel xs
        set r [xschem descend -fallback]
        check "S1 the attribute stands on the symbol: refused after No, the sentence says where the attribute is, the window as it was" \
            [list $r [xschem get descend_error] [said $SENTS] [said $RAW] [xschem get statusmsg] [expr {[stands] eq $before}]] \
            [list 0 view-missing 1 0 $BRIEFS 1]
        # the cure it names: an attribute of the block's own
        xschem setprop instance [idx xs] schematic colib/blk2.sch
        quiet ; sel xs
        set r [xschem descend -fallback]
        check "S2 the cure followed (the block gets a schematic attribute of its own that names a file that is there): the way down goes, unasked" \
            [list $r [at] $::asks $::boxes] {1 {1 blk2.sch} 0 0}
        xschem set_modify 0 ; xschem go_back 0
    }
}

group C {
    if {!$GUI} {
        puts "skip: C1 C2 C3 need a display (they follow the cures of a refusal made only on one)"
    } else {
        # right after the refusal, with what the refusal left
        bench ; set ::answer no ; sel x9
        set r0 [xschem descend -fallback]
        xschem setprop instance [idx x9] schematic
        quiet ; sel x9
        set r [xschem descend -fallback]
        check "C1 the cure `clear it`, followed right after the refusal: the way down goes into the cell's own schematic, unasked" \
            [list $r0 $r [at] $::asks] {0 1 {1 blk.sch} 0}
        xschem set_modify 0 ; xschem go_back 0
        bench ; set ::answer no ; sel x9
        set r0 [xschem descend -fallback]
        xschem setprop instance [idx x9] schematic colib/blk2.sch
        quiet ; sel x9
        set r [xschem descend -fallback]
        check "C2 the cure `correct it`, followed: the way down goes into the file the attribute names now" \
            [list $r0 $r [at] $::asks] {0 1 {1 blk2.sch} 0}
        xschem set_modify 0 ; xschem go_back 0
        bench ; sel x8
        set r0 [xschem descend -fallback]
        xschem setprop instance [idx x8] schematic colib/blk2.sch
        quiet ; sel x8
        set r [xschem descend -fallback]
        check "C3 the one cure of the block whose own schematic is not there either, followed: the way down goes" \
            [list $r0 $r [at] $::asks] {0 1 {1 blk2.sch} 0}
        xschem set_modify 0 ; xschem go_back 0
    }
}

group K {
    bench ; sel x5
    set r [xschem descend -fallback]
    check "K1 an attribute that names a file that is there: the way down goes, with no question and no box" \
        [list $r [at] $::asks $::boxes [said $ANY]] {1 {1 blk2.sch} 0 0 0}
    xschem set_modify 0 ; xschem go_back 0
    # the netlister's and a script's own walk (no fallback asked) are as they were: one level down
    bench ; sel x9
    set r [xschem descend]
    check "K2 the scripted verb with no fallback is as it was: no question, no sentence of this issue" \
        [list $::asks [said {^Descend: not going down\. The 'schematic' attribute}]] {0 0}
    xschem set_modify 0 ; catch {xschem go_back 0}
}

rename ciw_echo {}
rename ciw_echo_2009 ciw_echo
rename ask_save {}
rename ask_save_2009 ask_save
foreach b {alert_ tk_messageBox} {
    if {[info commands ${b}_2009] ne {}} { rename $b {} ; rename ${b}_2009 $b }
}
tabs_down
xschem set_modify 0
file delete -force $NOSYM $NOSCH $BLK2 $SATTR [file join $scratch sattr.sch] $PSYM [file join $mlib mnos]
finish
