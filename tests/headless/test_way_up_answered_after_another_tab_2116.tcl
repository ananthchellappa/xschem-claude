# test_way_up_answered_after_another_tab_2116.tcl -- issue 2116: the box of the way up
# (`Save changes to this cell before returning to the upper level?`) answered after a SCRIPT
# made another tab no longer ends xschem: nothing is saved, nothing is dropped, no level is
# left, and one sentence says so (doc/claude/issues/2116-*.md; the card
# `way-up-from-an-edited-block-with-a-tab-made-by-a-script-ends-xschem-at-yes`, option `guard`).
#
# No hand gets there: the box holds the pointer and the keyboard. A script that pressed the
# ` + ` of the tab row while the box was up did, and the `Yes` then saved and went up in the
# NEW tab's context, which stands at its top sheet: `free(): invalid pointer`. Now go_back()
# (src/actions.c) notes the number of its window before the box and asks after it whether the
# window in front is still that one (xctx->window_number, issue 2078).
#
# Display only (a tab needs a window). The rows that ended xschem on the code before stand
# LAST, so that the earlier ones were scored there; E2116_ONLY=<row> runs one row alone.
#
#   T-cancel  the tab made, then Cancel: nothing said, nothing changed
#   T-back    (control) the tab made and the block's tab brought in front again before the
#             answer, Yes: the way up is made as ever
#   T-no      the tab made, then No: nothing dropped, the block's tab as it was, the sentence
#   T-yes     the tab made, then Yes (the card): nothing saved, the block's tab as it was, the
#             sentence; and the cure the sentence names, followed: the block's tab, the way up
#             again, Yes: saved, and up
#   T-key     the same through the key Ctrl-e, then Ctrl-e again in the block's tab
#   T-real    the real box `Ask Save`, the ` + ` and the `Yes` pressed by a timer's script
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R11-E-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name way_up_answered_after_another_tab_2116
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]
source [file join [file dirname [info script]] door_in_hand_lib_2113.tcl]

set BLK [file join $::scratch blk.sch]
set BLK0 [rbin $BLK]
set SAID {Go up: nothing was saved or dropped and no level was left, because another tab came in front while the question was up. Go to the tab of the block and go up again.}
set SHORT {Go to the tab of the block and go up again: nothing was saved or dropped (Go up)}
set ONLY [expr {[info exists ::env(E2116_ONLY)] ? $::env(E2116_ONLY) : {}}]

# the box, answered by a script that first presses the ` + ` of the tab row (::TAB), and may
# bring the block's tab in front again (::BACK); ::REAL: the real box, pressed by a timer
rename ask_save ask_save_2116
proc ask_save {args} {
    incr ::ASKED
    if {$::REAL} {
        set ::BOX_DONE 0 ; set ::BOX_TRIES 0
        after 100 box_script
        return [ask_save_door_lib {*}$args]
    }
    if {$::TAB} {
        .tabs.add invoke ; update
        set ::NEWTAB [xschem get current_win_path]
        if {$::BACK} { xschem new_schematic switch .drw ; update }
    }
    return $::ANSWER
}
proc box_script {} {
    if {$::BOX_DONE} return
    if {![winfo exists .dialog.f1.b1]} {
        if {[incr ::BOX_TRIES] < 150} { after 100 box_script }
        return
    }
    set ::BOX_DONE 1
    .tabs.add invoke ; update
    set ::NEWTAB [xschem get current_win_path]
    if {[winfo exists .dialog.f1.b1]} { .dialog.f1.b1 invoke }
}
set TAB 0 ; set BACK 0 ; set REAL 0 ; set NEWTAB {}
proc into_block {} { down x1 ; xschem zoom_full ; update idletasks }
# the tab the script made is closed again, the block's tab is in front
proc tab_away {} {
    if {$::NEWTAB ne {} && $::NEWTAB ne {.drw}} {
        catch {xschem new_schematic switch $::NEWTAB} ; update
        if {[xschem get current_win_path] eq $::NEWTAB} { xschem set_modify 0 ; xschem new_schematic destroy $::NEWTAB {} ; update }
    }
    catch {xschem new_schematic switch .drw} ; update
    set ::NEWTAB {}
}
# the block's tab as a designer reads it, asked with that tab in front
proc block_tab {} {
    catch {xschem new_schematic switch .drw} ; update
    list [at] [xschem get modified] [xschem get wires] [at_of R1]
}
proc d_up {} { xschem go_back }
proc d_ctrle {} { key 101 4 }

# ONE case: in the block with an edit, the way up, the box answered after the tab was made
proc tab_case {tag door ans back real} {
    if {$::ONLY ne {} && $::ONLY ne $tag} { return }
    begin_case
    into_block
    edit
    set b0 [block_tab] ; set side0 [beside]
    set ::ANSWER $ans ; set ::TAB 1 ; set ::BACK $back ; set ::REAL $real ; set ::NEWTAB {} ; set ::CIW {}
    $door
    update
    set ::TAB 0 ; set ::REAL 0
    set front [xschem get current_win_path]
    set short [line]
    set a [expr {$ans eq {} ? {Cancel} : [string totitle $ans]}]
    if {$back} {
        check "$tag.1 (control) the ` + ` pressed while the box was up, the block's tab brought in front again, then $a: one box; the way up is made as ever: saved, up on the bench, nothing said of a tab" \
            [list $::ASKED [expr {$::NEWTAB ne {}}] $front [at] [infile_n $::BLK] [told {Go up:*}]] {1 1 .drw {0 tb.sch} 3 0}
    } else {
        check "$tag.1 the ` + ` of the tab row pressed by a script while the box was up, then $a: xschem goes on; one box; the new tab is in front" \
            [list $::ASKED [expr {$::NEWTAB ne {} && $::NEWTAB ne {.drw}}] [expr {$front eq $::NEWTAB}]] {1 1 1}
        check "$tag.2 $a: [expr {$ans eq {} ? {nothing is said} : {the Command window was told once, the status line of the tab in front has the short form}}]" \
            [list [told {Go up:*}] [lindex $::CIW [lsearch -glob $::CIW {Go up:*}]] $short] \
            [expr {$ans eq {} ? [list 0 {} $short] : [list 1 $::SAID $::SHORT]}]
        check "$tag.3 $a: the block's tab is as it was: one level down, its edit unsaved, every wire, R1 in its place" [block_tab] $b0
        check "$tag.4 $a: the block's file is as it was saved, and no file beside the cells came or went" \
            [list [expr {[rbin $::BLK] eq $::BLK0}] [expr {[beside] eq $side0}]] {1 1}
        tab_away
        if {$ans ne {}} {
            # the cure the sentence names, followed in the state the guard leaves
            set ::ANSWER yes ; set ::ASKED 0
            $door
            check "$tag.5 the cure followed (the block's tab in front, the way up again, Yes): one box, the block is saved with its edit, and up on the bench" \
                [list $::ASKED [at] [infile_n $::BLK] [infile_r1 $::BLK] [xschem get modified]] {1 {0 tb.sch} 3 {100 0} 0}
        }
    }
    tab_away
    xschem unselect_all
    put_back $::BLK $::BLK0
    xschem set_modify 0
}

if {!$GUI} {
    puts "skip: T rows, a tab made while the box of the way up waits -- a tab needs a window: the rows run with a display"
} else {
    set tabs0 $::tabbed_interface
    set ::tabbed_interface 1
    setup_tabbed_interface ; update
    group T {
        check "T0 the tab row and its ` + ` are there" [winfo exists .tabs.add] 1
        tab_case T-cancel d_up {} 0 0
        tab_case T-back d_up yes 1 0
        tab_case T-no d_up no 0 0
        tab_case T-yes d_up yes 0 0
        tab_case T-key d_ctrle yes 0 0
        tab_case T-real d_up yes 0 1
    }
    set ::tabbed_interface $tabs0
}

rename ask_save {} ; rename ask_save_2116 ask_save
door_lib_end
finish
