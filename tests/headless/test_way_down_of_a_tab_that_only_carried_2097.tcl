# test_way_down_of_a_tab_that_only_carried_2097.tcl -- issue 2097 (doc/claude/issues/2097-*.md;
# the second step of the card `two-tabs-on-one-bench-the-tab-that-only-looked-writes-its-older-
# bench-over-what-the-other-tab-saved`, answered `ask`: "then, as a second step, the way-down
# change with a sentence at the next way up").
#
# Before: a block's tab that went up to the bench shows the bench with the other tab's unsaved
# edits and its `*`. The other tab then SAVED the bench (its save removes the autosave file),
# and the block's tab went down again: its way down made the autosave file anew with the older
# sheet it still showed, its close asked about the bench, and Yes wrote that older sheet over
# what the other tab had saved (issue 2096 made the save ask first). Now the way down of a tab
# that only carried the sheet writes NO autosave file when none is there (carry_check(),
# only_carried_and_no_file(), src/save.c): its close asks nothing, and its next way up shows
# the cell as saved and says one sentence (way_up_carried_say(); go_back(), src/actions.c).
#
#   A2097-S*  the card's roads two and three-with-a-save: no file, no question, the sentence
#   A2097-K*  what is as it was: a window alone, a tab that edited the bench, a file that is
#             there, and the first tab closed with No (the edit answered No stays dropped)
#   A2097-M   measured, not asserted: the road with NO save in the first tab (the issue's Limits)
#
# Seen red on the code before: doc/claude/left_1915_batch/receipts/R11-A-fix.md, `## Part 2`.

source [file join [file dirname [info script]] scratch.tcl]
set suite_name way_down_carried_2097
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

set BLK [file join $scratch blk.sch]
set BLK0 [rbin $BLK]
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc cur {} { xschem get current_win_path }
proc upd {} { if {$::GUI} { update } }
proc to {w} { xschem new_schematic switch $w ; upd }
proc tabs {} { return [expr {[llength [xschem tab_list]] / 2}] }
proc saved_has {file nm} { if {![file exists $file]} { return nofile } ; return [regexp "name=$nm\\M" [rbin $file]] }

set ::asked {} ; set ::answers {}
proc kind {ask} {
    if {[string match {*Has been changed since opening*} $ask]} { return old }
    if {[string match {Another tab or window of this xschem has saved '*' since this tab read it.*} $ask]} { return new }
    return unsaved
}
rename ::ask_save ::ask_save_2097
proc ::ask_save {{ask {save file?}} {cancel 1}} {
    lappend ::asked [kind $ask]
    if {![llength $::answers]} { return {} }
    set a [lindex $::answers 0] ; set ::answers [lrange $::answers 1 end]
    return $a
}
foreach b {alert_ tk_messageBox} {
    if {[info commands $b] ne {}} { rename $b ${b}_2097 ; proc $b {args} { return ok } }
}
set ::ciw {}
if {[info commands ciw_echo] ne {}} { rename ciw_echo ciw_echo_2097 }
proc ciw_echo {args} { lappend ::ciw [lindex $args 0] ; return }
set ::EXITS 0
rename ::exit ::exit_2097
proc ::exit {args} { incr ::EXITS ; return }
set ::BG {}
if {$GUI} { proc ::bgerror {msg} { lappend ::BG $msg ; puts "note: a background error: [string range $msg 0 200]" } }

proc hand {body} {
    set had [info exists ::cli_opt_pipe] ; if {$had} { set p0 $::cli_opt_pipe }
    set ::cli_opt_pipe 0
    set m [typed_mark_on]
    set c [catch {uplevel 1 $body} r]
    typed_mark_off $m
    if {$had} { set ::cli_opt_pipe $p0 } else { unset -nocomplain ::cli_opt_pipe }
    if {$c} { return "RAISED: [string range $r 0 200]" }
    return $r
}
proc press {answers script} {
    set ::asked {} ; set ::answers $answers ; set ::ciw {} ; set ::EXITS 0
    set r [hand [list uplevel #0 $script]] ; upd
    set ::answers {}
    if {[string match RAISED:* $r]} { return $r }
    return $::asked
}
# one tab (whichever is left; ::W0) on the bench as the fixture saved it
proc reset {} {
    set ::W0 [lindex [xschem tab_list] 0]
    foreach {w name} [xschem tab_list] {
        if {$w eq $::W0} continue
        if {[catch {xschem new_schematic switch $w}] || [cur] ne $w} continue
        set g 0
        while {[xschem get currsch] > 0 && [incr g] < 20} { xschem set_modify 0 ; xschem go_back 0 }
        xschem set_modify 0
        catch {xschem new_schematic destroy $w {}} ; upd
    }
    catch {xschem new_schematic switch $::W0} ; upd
    set g 0
    while {[xschem get currsch] > 0 && [incr g] < 20} { xschem set_modify 0 ; xschem go_back 0 }
    xschem set_modify 0 ; xschem clear force
    wfile $::TB [string trimright $::TB0 \n] ; wfile $::BLK [string trimright $::BLK0 \n]
    foreach f [list $::TB $::BLK] { file mtime $f [expr {[clock seconds] - 100}] }
    set ::autosave_backup 1
    fresh
    set ::way_up_carried_msg {} ; set ::way_up_shared_msg {}
}
# tab 1 with RD deleted (unsaved); the block's tab a door opens, gone up to the bench: it shows
# the bench as tab 1 has it (RD gone, R1 there), marked, and only carries it. Leaves it in front.
proc carry {} {
    reset ; del RD
    xschem unselect_all ; xschem select instance [idx x1]
    open_sub_schematic ; upd
    set ::w1 [cur]
    xschem go_back 0 ; upd
    return [list [expr {$::w1 ne $::W0}] [at] [has RD] [has R1] [xschem get modified]]
}
set CARRY {1 {0 tb.sch} 0 1 1}
set SAVED {Going up: 'tb.sch' is shown as it is saved: this tab only carried the unsaved sheet it showed before, made no edit of its own to it, and kept none of it once the autosave file of that sheet was gone (a save of the cell in another tab or window removes it).}
set TOOK {Going up: 'tb.sch' comes back with the edits that another tab or window of this xschem has made to it: this tab only carried the unsaved sheet it showed before, made no edit of its own to it and kept none of it.}
proc said {s} { return [llength [lsearch -all -exact $::ciw $s]] }

set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
set ::tabbed_interface 1
if {$GUI} { catch {setup_tabbed_interface} ; update }

if {!$GUI} {
    puts "skip: A2097-S A2097-K A2097-M the door that opens a block in a new tab, and the questions of a close, need a display"
} else {

# ── S: THE WAY DOWN OF THE TAB THAT ONLY CARRIED, AFTER THE OTHER TAB SAVED ─────────
group S {
    set c [carry]
    to $W0 ; del R1 ; set r [xschem save] ; upd ; to $w1
    set dn [down x1] ; upd
    set below [list [at] [file exists $TBB]]
    set a [press {yes yes} {close_schematic_window}]
    check "A2097-S2 ROAD TWO: the block's tab went up to the bench (it only carries it); the first tab deleted R1 and SAVED; the block's tab goes down again: NO autosave file is made; its Ctrl-w asks NOTHING and closes the tab; the cell is as the first tab saved it (R1 and RD gone)" \
        [list $c $r $dn $below $a [tabs] [saved_has $TB R1] [saved_has $TB RD] [file exists $TBB] [said $SAVED]] \
        [list $CARRY 1 1 {{1 blk.sch} 0} {} 1 0 0 0 0]

    set c [carry]
    to $W0 ; del R1 ; set r [xschem save] ; upd ; to $w1
    set dn [down x1] ; upd
    set a [press {yes yes} {xschem go_back}]
    set up [list [at] [has R1] [has RD] [xschem get modified] [said $SAVED] [expr {$::way_up_carried_msg eq $SAVED}]]
    xschem undo ; upd
    set u [list [has R1] [has RD] [xschem get modified]]
    del V1 ; upd
    set a2 [press {yes yes} {save_door}]
    check "A2097-S2u ...AND ITS NEXT WAY UP (in place of the close): nothing is asked; the bench is shown AS SAVED (R1 and RD gone), without a mark, and ONE sentence says that this tab only carried the sheet it showed before; `u` there changes nothing; an edit and File > Save in this tab then write the cell with nothing asked (it read the cell at the way up)" \
        [list $c $dn $a $up $u $a2 [xschem get modified] [saved_has $TB V1] [saved_has $TB R1]] \
        [list $CARRY 1 {} {{0 tb.sch} 0 0 0 1 1} {0 0 0} {} 0 0 0]
    xschem set_modify 0

    set c [carry]
    to $W0 ; del R1 ; set r [xschem save] ; upd ; to $w1
    set dn [down x1] ; upd
    to $W0 ; del V1 ; upd ; to $w1
    set a [press {} {xschem go_back}]
    check "A2097-S2e ...AND WHEN THE FIRST TAB EDITS AGAIN after its save while this tab is below (its edit makes the autosave file): the way up takes that sheet (V1, R1 and RD gone, marked), as before, and the sentence says whose edits they are" \
        [list $c $dn $a [at] [has V1] [has R1] [has RD] [xschem get modified] [said $TOOK] [said $SAVED] [expr {$::way_up_shared_msg eq {}}]] \
        [list $CARRY 1 {} {0 tb.sch} 0 0 0 1 1 0 1]
    xschem set_modify 0 ; to $W0 ; xschem set_modify 0

    # the same state, and a close in place of the way up: the tab that is below holds nothing
    # of the bench, the unsaved edit there is the first tab's, in the first tab's file
    set c [carry]
    to $W0 ; del R1 ; set r [xschem save] ; upd ; to $w1
    set dn [down x1] ; upd
    to $W0 ; del V1 ; upd ; set f0 [rbin $TBB] ; set m0 [file mtime $TBB] ; to $w1
    set a [press {yes yes} {close_schematic_window}]
    check "A2097-S2c THE SAME STATE (the first tab edited again after its save; this tab is below), Ctrl-w here: nothing is asked, the tab closes, and the first tab's autosave file is byte for byte and time for time what its edit wrote; the cell is as the first tab saved it" \
        [list $c $dn $a [tabs] [expr {[file exists $TBB] && [rbin $TBB] eq $f0}] [expr {[file exists $TBB] && [file mtime $TBB] == $m0}] [saved_has $TB R1] [saved_has $TB V1]] \
        [list $CARRY 1 {} 1 1 1 0 1]
    xschem set_modify 0

    set c [carry]
    to $W0 ; del R1 ; set r [xschem save] ; upd ; to $w1
    set dn [down x1] ; upd
    to $W0 ; del V1 ; upd ; to $w1
    set a [press {yes yes yes yes} {quit_xschem}]
    check "A2097-S2q ...AND File > Quit Xschem there: the bench is asked about from both tabs (issue 2077's Limit: the unsaved edit is the first tab's), Yes to each: xschem ends with the first tab's newest sheet in the cell (V1, R1 and RD gone)" \
        [list $c $dn $a $::EXITS [saved_has $TB V1] [saved_has $TB R1] [saved_has $TB RD]] [list $CARRY 1 {unsaved unsaved} 1 0 0 0]
    xschem set_modify 0 ; catch {to $W0} ; xschem set_modify 0

    set c [carry]
    to $W0 ; set r [xschem save] ; upd ; set t0 [rbin $TB] ; to $w1
    set dn [down x1] ; upd
    set below [file exists $TBB]
    set a [press {yes yes} {close_schematic_window}]
    check "A2097-S3 THE FIRST TAB SAVES WITH NO FURTHER EDIT, the block's tab goes down: no autosave file is made, its Ctrl-w asks nothing, the cell is byte for byte what the first tab saved" \
        [list $c $r $dn $below $a [tabs] [expr {[rbin $TB] eq $t0}]] [list $CARRY 1 1 0 {} 1 1]

    set c [carry]
    to $W0 ; del R1 ; set r [xschem save] ; upd ; to $w1
    set dn [down x1] ; upd
    set a [press {yes yes} {quit_xschem}]
    check "A2097-SQ ROAD TWO, File > Quit Xschem pressed in the block's tab: nothing is asked about the bench this tab only carried (both tabs hold nothing unsaved) and xschem ends; the cell is as the first tab saved it" \
        [list $c $dn $a $::EXITS [saved_has $TB R1] [saved_has $TB RD] [said $SAVED]] [list $CARRY 1 {} 1 0 0 0]
}

# ── K: WHAT IS AS IT WAS ────────────────────────────────────────────────────────────
group K {
    reset ; del RD ; upd
    set dn [down x1] ; upd
    check "A2097-K1 A WINDOW ALONE (an edit, the way down): the autosave file is there with the edit, as before" \
        [list $dn [file exists $TBB] [saved_has $TBB RD]] {1 1 0}
    xschem go_back 0 ; xschem set_modify 0

    set c [carry]
    del V1 ; upd
    to $W0 ; del R1 ; set r [xschem save] ; upd ; to $w1
    set had [file exists $TBB]
    set dn [down x1] ; upd
    set below [list [file exists $TBB] [saved_has $TBB V1] [saved_has $TBB R1]]
    set a [press {yes no} {close_schematic_window}]
    check "A2097-K2 A TAB THAT EDITED THE BENCH ITSELF after its way up (V1 deleted here) is not one that only carried: after the first tab's save its way down writes the autosave file with its sheet, as before, and its Ctrl-w asks about the bench (Yes: the save asks; No)" \
        [list $c $r $had $dn $below $a [tabs] [saved_has $TB R1]] [list $CARRY 1 0 1 {1 0 1} {unsaved new} 2 0]
    xschem set_modify 0 ; to $W0 ; xschem set_modify 0

    set c [carry]
    set dn [down x1] ; upd
    set below [list [file exists $TBB] [saved_has $TBB RD] [saved_has $TBB R1]]
    set a [press {} {xschem go_back}]
    check "A2097-K3 THE FILE IS THERE (the first tab did not save): the way down is as before, and the way up shows the carried bench (RD gone, R1 there, marked) with nothing said" \
        [list $c $dn $below $a [at] [has RD] [has R1] [xschem get modified] [said $SAVED] [said $TOOK]] \
        [list $CARRY 1 {1 0 1} {} {0 tb.sch} 0 1 1 0 0]
    xschem set_modify 0 ; to $W0 ; xschem set_modify 0

    # MEASURED, NOT ASSERTED (the issue's Limits, an open card): the first tab edits again and
    # does NOT save; the way down of the tab that only carried still writes the autosave file
    set c [carry]
    to $W0 ; del R1 ; upd ; set b0 [rbin $TBB] ; to $w1
    set dn [down x1] ; upd
    puts "skip: A2097-M is measured and not asserted: the first tab deleted R1 and did not save; the tab that only carried went down ($dn): the autosave file is byte for byte what the first tab wrote: [expr {[rbin $TBB] eq $b0}]; R1 in it: [saved_has $TBB R1] (1 = the older bench was written over the first tab's newer autosave file: older, open)"
    xschem go_back 0 ; xschem set_modify 0 ; to $W0 ; xschem set_modify 0

    # the first tab closed with No, in both orders: the edit that was answered No stays dropped
    set c [carry]
    to $W0 ; del R1 ; upd
    set a [press {no} {close_schematic_window}]
    catch {to $w1}
    set front [list [tabs] [at] [has R1] [has RD] [xschem get modified]]
    set dn [down x1] ; upd
    set a2 [press {} {xschem go_back}]
    check "A2097-K4 THE FIRST TAB DELETED R1 AND WAS CLOSED WITH No; the tab that only carried goes down and up: R1 is THERE (the edit that was answered No stays dropped), the bench is as this tab carried it (RD gone, marked), nothing is said by this issue" \
        [list $c $a $front $dn $a2 [at] [has R1] [has RD] [xschem get modified] [said $SAVED] [said $TOOK]] \
        [list $CARRY unsaved {1 {0 tb.sch} 1 0 1} 1 {} {0 tb.sch} 1 0 1 0 0]
    xschem set_modify 0

    set c [carry]
    to $W0 ; del R1 ; upd ; to $w1
    set dn [down x1] ; upd
    to $W0
    set a [press {no} {close_schematic_window}]
    catch {to $w1}
    set a2 [press {} {xschem go_back}]
    check "A2097-K5 ...THE OTHER ORDER (the tab that only carried went down BEFORE the first tab was closed with No): its way up shows R1 THERE too, as before" \
        [list $c $dn $a [tabs] $a2 [at] [has R1] [has RD] [xschem get modified] [said $SAVED] [said $TOOK]] \
        [list $CARRY 1 unsaved 1 {} {0 tb.sch} 1 0 1 0 0]
    xschem set_modify 0
}
check "A2097-Z1 no background error in the whole run" $::BG {}
}

reset
set ::tabbed_interface $tabs0
xschem set_modify 0
wfile $TB [string trimright $TB0 \n] ; wfile $BLK [string trimright $BLK0 \n]
rename ::exit {} ; rename ::exit_2097 ::exit
finish
