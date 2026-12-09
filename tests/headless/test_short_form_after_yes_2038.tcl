# test_short_form_after_yes_2038.tcl -- issue 2038: after `Yes` at `Do you want to open this
# cell's own schematic instead?` the status line says what was done FIRST, in a short form,
# and the Command window has the whole sentence (doc/claude/issues/2038-*.md; the card
# `sentence-after-yes-at-the-own-schematic-question-is-cut-in-the-status-line`).
#
# The user's steps: a block whose `schematic` attribute names a file that is not there, `e`,
# `OK` in the Descend form, `Yes`. The window went down into the cell's own schematic and
# the status line held a sentence of two file names whose last words, `Opened the cell's
# own schematic instead.`, were out of view; the Command window had the command's line alone.
#
#   Y*  `Yes` at every door of a hand: the short form, what was done first; the whole
#       sentence in the Command window, once, after the sheet is open
#   P*  the short form's pixels beside the old sentence's, in the status line's own font
#   R*  nothing is said of a sheet that was not opened: `No`, and a refusal after `Yes`
#   T*  a second tab: the line belongs to the tab that went down
#   N*  without a display the status text is as it was
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R10-D-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name short_form_after_yes_2038
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

# a cell with a longer name, as cells of a design have: its symbol and its schematic
set CELL two_stage_amplifier
file copy -force [file join $scratch blk.sym] [file join $scratch $CELL.sym]
file copy -force [file join $scratch blk.sch] [file join $scratch $CELL.sch]

rename ciw_echo ciw_echo_2038
proc ciw_echo {args} { lappend ::said [lindex $args 0] ; lappend ::saidat [list [lindex $args 0] [at]] ; return }
proc said {pat} { return [llength [lsearch -all -regexp $::said $pat]] }
set ::boxes 0 ; set ::asks 0 ; set ::answer yes
foreach b {alert_ tk_messageBox} {
    if {[info commands $b] ne {}} {
        rename $b ${b}_2038
        proc $b {args} { incr ::boxes ; return ok }
    }
}
rename ask_save ask_save_2038
proc ask_save {args} { incr ::asks ; return $::answer }

proc bench {} {
    fresh
    xschem instance colib/blk.sym 700 0 0 0 {name=x9 schematic=colib/gone.sch}
    xschem instance colib/$::CELL.sym 900 0 0 0 {name=x8 schematic=colib/nothere.sch}
    xschem unselect_all
    set ::said {} ; set ::saidat {} ; set ::boxes 0 ; set ::asks 0 ; set ::answer yes
}
proc sel {nm} { xschem unselect_all ; xschem select instance [idx $nm] }
proc defrow {inst} {
    return [hi_descend_pick_view [hi_descend_enum_views $inst] {} {} [hi_descend_inst_defsch $inst]]
}
proc up {} { xschem set_modify 0 ; xschem go_back 0 }
proc tabs_down {} {
    catch {xschem new_schematic switch .drw}
    catch {xschem new_schematic destroy_all force}
    catch {xschem new_schematic switch .drw}
}
set SHORT9 "Opened the cell's own schematic, blk.sch: 'schematic' on 'x9' names gone.sch, which is not there."
set WHOLE9 "The copy named x9 on this sheet is set to open the schematic file gone.sch, but that file is not there. This cell's own schematic file is blk.sch. Opened the cell's own schematic instead."
set SHORT8 "Opened the cell's own schematic, $CELL.sch: 'schematic' on 'x8' names nothere.sch, which is not there."
set WHOLE8 "The copy named x8 on this sheet is set to open the schematic file nothere.sch, but that file is not there. This cell's own schematic file is $CELL.sch. Opened the cell's own schematic instead."
set OPENED {Opened the cell's own schematic}

if {!$GUI} {
    group N {
        bench ; sel x9
        set r [xschem descend -fallback]
        check "N1 without a display nobody is asked: the cell's own schematic is opened and the status text is the whole sentence, as before" \
            [list $r [at] [xschem get statusmsg]] [list 1 {1 blk.sch} $WHOLE9]
        up
    }
    puts "skip: Y1 Y2 Y3 Y4 P1 P2 R1 R2 T1 need a display (the question is asked only on one)"
} else {
    group Y {
        # the toolbar's and the menu's road
        bench ; sel x9
        set r [xschem descend -fallback]
        check "Y1 the question answered Yes: the window is on the cell's own schematic and the status line has the short form, what was done first" \
            [list $r [at] $::asks [xschem get statusmsg]] [list 1 {1 blk.sch} 1 $SHORT9]
        check "Y1b the Command window has the whole sentence, once, said when the sheet was open" \
            [list [llength [lsearch -all -exact $::said $WHOLE9]] [lsearch -inline -index 0 -exact $::saidat $WHOLE9]] \
            [list 1 [list $WHOLE9 {1 blk.sch}]]
        check "Y1c no box came, and no line of a refusal" [list $::boxes [said {^Descend: |^hi_descend: }]] {0 0}
        up
        # the form's OK in the window itself
        bench ; sel x9
        set r [hi_descend_current x9 [defrow x9] 1 edit]
        check "Y2 the form's OK, answered Yes: the same short form and the same one sentence" \
            [list $r [at] [xschem get statusmsg] [llength [lsearch -all -exact $::said $WHOLE9]]] [list 1 {1 blk.sch} $SHORT9 1]
        up
        # the editor's own key
        bench ; sel x9
        xschem callback .drw 2 400 300 101 0 0 0 ; update idletasks
        check "Y3 the editor's own key e, answered Yes: the same" \
            [list [at] [xschem get statusmsg] [llength [lsearch -all -exact $::said $WHOLE9]]] [list {1 blk.sch} $SHORT9 1]
        up
        # a cell with a longer name
        bench ; sel x8
        set r [xschem descend -fallback]
        check "Y4 a cell with a longer name: the short form names the sheet that was opened, the block and the file that is not there" \
            [list $r [at] [xschem get statusmsg] [llength [lsearch -all -exact $::said $WHOLE8]]] [list 1 [list 1 $CELL.sch] $SHORT8 1]
        up
    }

    group P {
        # in the font of the status line: where the words that say what was done end
        set lbl [xschem get top_path].statusbar.1
        set font TkDefaultFont
        catch {set font [$lbl cget -font]}
        set pre [string first $OPENED $WHOLE8]
        check "P1 the words that say what was done end within the first 250 pixels of the short form; in the old sentence they began past 800" \
            [list [expr {[font measure $font $OPENED] <= 250}] [string first $OPENED $SHORT8] \
                [expr {[font measure $font [string range $WHOLE8 0 [expr {$pre - 1}]]] > 800}]] {1 0 1}
        check "P2 the short form is less than two thirds of the old sentence, by pixels" \
            [expr {3 * [font measure $font $SHORT8] < 2 * [font measure $font $WHOLE8]}] 1
        puts "note: P the short form is [font measure $font $SHORT8] px, the old sentence [font measure $font $WHOLE8] px, in the font of the status line ($font)"
    }

    group R {
        # No: the refusal of issue 2009, and nothing of a sheet that was opened
        bench ; set ::answer no ; sel x9
        set r [xschem descend -fallback]
        check "R1 the question answered No: refused as before; neither the status line nor the Command window says a sheet was opened" \
            [list $r [at] [xschem get descend_error] [string first $OPENED [xschem get statusmsg]] [said $OPENED]] \
            {0 {0 tb.sch} view-missing -1 0}
        # Yes, and the way down is then refused (the autosave is off and the bench holds an edit)
        bench ; set ::autosave_backup 0
        xschem wire 2000 2000 2100 2000 ; xschem unselect_all
        sel x9
        set r [xschem descend -fallback]
        set why [xschem get descend_error]
        check "R2 Yes, and the way down is then refused for another reason: the window stays, and the Command window has no sentence that says a sheet was opened" \
            [list $r [at] [expr {$why ne {}}] [said $OPENED] [string first $OPENED [xschem get statusmsg]]] {0 {0 tb.sch} 1 0 -1}
        set ::autosave_backup 1
        xschem undo ; xschem set_modify 0
        # the next way down that needs no question says nothing of the earlier one
        bench ; sel x9 ; set r0 [xschem descend -fallback] ; up
        set ::said {} ; sel x1
        set r [xschem descend -fallback]
        check "R3 a way down that needs no question, after one that did: the Command window gets no sentence of a sheet opened instead" \
            [list $r0 $r [at] [said $OPENED]] {1 1 {1 blk.sch} 0}
        up
    }

    group T {
        # a second place for a sheet (a tab or a window) goes down with Yes: the line is that place's
        bench
        set TB2 [file join $scratch tb2.sch]
        file copy -force $TB $TB2
        set w0 [xschem get current_win_path]
        set n0 [xschem get ntabs]
        xschem statusmsg -hold {the first place says this}
        catch {xschem new_schematic create {} {}} ; update
        if {[xschem get ntabs] == $n0} {
            puts "skip: T1 this arm makes no second place for a sheet"
        } else {
            set w2 [xschem get last_created_window]
            xschem new_schematic switch $w2 ; update
            xschem load $TB2
            xschem instance colib/blk.sym 700 0 0 0 {name=x9 schematic=colib/gone.sch}
            set ::said {} ; sel x9
            set r [xschem descend -fallback]
            set here [list [at] [xschem get statusmsg]]
            xschem new_schematic switch $w0 ; update
            set first [list [at] [xschem get statusmsg]]
            check "T1 a second place for a sheet goes down with Yes: its status line has the short form; the first is on its sheet and its line is as it was" \
                [list $r $here $first [llength [lsearch -all -exact $::said $WHOLE9]]] \
                [list 1 [list {1 blk.sch} $SHORT9] {{0 tb.sch} {the first place says this}} 1]
            xschem new_schematic switch $w2 ; update
            catch {xschem set_modify 0 ; xschem go_back 0 ; xschem set_modify 0}
            catch {xschem new_schematic destroy $w2 {}} ; update
            catch {xschem new_schematic switch $w0} ; update
        }
        file delete -force $TB2 [file join $scratch tb2~.sch]
    }
}

rename ciw_echo {}
rename ciw_echo_2038 ciw_echo
rename ask_save {}
rename ask_save_2038 ask_save
foreach b {alert_ tk_messageBox} {
    if {[info commands ${b}_2038] ne {}} { rename $b {} ; rename ${b}_2038 $b }
}
tabs_down
xschem set_modify 0
file delete -force [file join $scratch $CELL.sym] [file join $scratch $CELL.sch]
finish
