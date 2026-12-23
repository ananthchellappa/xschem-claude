# test_refusal_line_comes_down_2174.tcl -- issue 2174 (doc/claude/issues/2174-*.md; the card
# `a-held-line-of-the-status-line-stays-after-its-cause-is-gone`, answered `take-down`).
#
# A refusal puts a short form in the status line, held. Nothing took it down when what it
# says had stopped being true: `Autosave file is read-only: File > Save.` stood after the
# save that worked and after the next edit, whose autosave file was written; `Not going
# down: File > Save first (autosave file not writable).` after the file could be written
# again; `Not going down: a point of a campaign is being run again. ...` after the point had
# ended. Now the event that ends the cause takes the line down, ONLY IF the line still held
# is that refusal's: a newer line stays (statusmsg_refusal_mark(), statusmsg_refusal_down(),
# src/scheduler.c).
#
#   E2174-A*  the autosave file that could not be written (autosave_failed_say): down at a
#             save that worked and at the next write of the file that works; not while the
#             cause holds; a newer line stays; the record is each tab's own
#   E2174-T1  the card's own state: two tabs on one bench, the line that speaks of the other
#             tab, down at the save that works
#   E2174-D*  the way down that was refused for what the sheet holds (carry_check()): down
#             at the way down that is made, at a save, at the next write that works; with
#             the autosave off; a door into a new tab that says the same short form; a way
#             down's other refusals are not touched
#   E2174-B*  the way down pressed while a point of a campaign runs (descend_busy_say): down
#             when the point, or the campaign, has ended (ase::campaign_live_end); a newer
#             line stays; a tab that is not in view; a line given to a tab that is not in
#             view (`-win`) keeps its mark; a cause that is not one of them is an error (`command`: issue 2172; `other`: issue 2375)
#
# Both arms: with a display the rows read the status label, without one the window's
# record (`xschem get statusmsg`). Seen red on the code before the cure:
# doc/claude/left_1915_batch/receipts/R12-E-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name refusal_line_comes_down_2174
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
catch {test_sim_registry_isolate}

if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::ciw_echo_2174 }
proc ::ciw_echo {line {tag {}}} { return }
# the line a designer reads: the label on a display, the window's record without one
proc sline {} {
    set t {}
    if {$::GUI} { update idletasks ; catch {set t [[xschem get top_path].statusbar.1 cget -text]} } \
    else { catch {set t [xschem get statusmsg]} }
    return [string trim $t]
}
proc rec {} { return [string trim [xschem get statusmsg]] }
# the selections of the rows are `fast`: they write no line of their own into the status line
# (a plain selection writes its readout there once a held line's time is over), so no row
# rests on the machine's pace
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] fast ; xschem delete ; xschem unselect_all }
proc godown {nm} { xschem unselect_all ; xschem select instance [idx $nm] fast ; set r [xschem descend] ; xschem unselect_all ; return $r }
proc ro {} { file attributes $::TBB -permissions 0444 }
proc rw {} { file attributes $::TBB -permissions 0644 }
proc restore_saved {} {
    set f [open $::TB w] ; fconfigure $f -translation binary ; puts -nonewline $f $::TB0 ; close $f
}
# the bench with one edit in its autosave file, that file read-only, and a second edit whose
# write fails: the status line reads the autosave refusal
proc autosave_refused {} {
    fresh
    del RD
    ro
    del V1
    return [sline]
}

set A_FILE {Autosave file is read-only: File > Save.}
set T_FILE {Autosave file is read-only: save in the other tab and Reload here, or close it and Save here.}
set D_FILE {Not going down: File > Save first (autosave file not writable).}
set D_OFF  {Not going down: File > Save first, or type set autosave_backup 1.}
set B_POINT {Not going down: a point of a campaign is being run again. Wait for it to end, then go down again.}
set B_CAMP  {Not going down: a campaign is running. Wait for it to end, then go down again.}
set NEWER {A newer line of another command}

# a read-only file does not stop a privileged user: the rows that need a write to fail are
# then named as not run
set probe_ro [file join $scratch ro2174.probe]
wfile $probe_ro x
file attributes $probe_ro -permissions 0444
set PRIV [file writable $probe_ro]
catch {file attributes $probe_ro -permissions 0644}
file delete -force $probe_ro

if {[catch {

if {$PRIV} {
    puts "skip: E2174-A1 E2174-A2 E2174-A3 E2174-A4 E2174-A5 E2174-T1 E2174-D1 E2174-D2 E2174-D3 E2174-D4 E2174-D5 E2174-D6 E2174-D7 E2174-D8 a read-only autosave file can be written (a privileged user): no write fails"
} else {
# ---- the autosave file that could not be written
group A {
    set l0 [autosave_refused]
    set rc [catch {xschem save} e]
    set l1 [sline]
    check "E2174-A1 THE AUTOSAVE FILE READ-ONLY, AN EDIT, THEN File > Save: the refusal's line was in the status line, the save works, and THE LINE IS DOWN (the line after the edit; the save raised; `*`; the line after the save; autosave files)" \
        [list $l0 $rc [xschem get modified] $l1 [beside]] [list $A_FILE 0 0 {} {}]
    restore_saved

    set l0 [autosave_refused]
    rw
    del R1
    set l1 [sline]
    check "E2174-A2 THE SAME, THEN THE FILE MADE WRITABLE AND THE NEXT EDIT, whose autosave file is written: THE LINE IS DOWN (the line before; the line after; the edit is in the file: R1 there)" \
        [list $l0 $l1 [infile {name=R1\M}]] [list $A_FILE {} 0]

    set l0 [autosave_refused]
    del R1
    set l1 [sline]
    check "E2174-A3 while the cause holds the line stays: the file still read-only, the next edit (the line before; after; the file does not hold the edit: R1 there)" \
        [list $l0 $l1 [infile {name=R1\M}]] [list $A_FILE $A_FILE 1]
    rw

    set l0 [autosave_refused]
    xschem statusmsg -hold $NEWER
    rw
    del R1
    set l1 [sline]
    set l2 [expr {[catch {xschem save}] ? {raised} : [sline]}]
    check "E2174-A4 A NEWER LINE STAYS: after the refusal another line is said there; the next write that works and the save leave it (the line before; after the write; after the save)" \
        [list $l0 $l1 $l2] [list $A_FILE $NEWER $NEWER]
    restore_saved

    # the record is each tab's own: a write that works in ANOTHER tab leaves this tab's line
    set l0 [autosave_refused]
    set w0 [xschem get current_win_path]
    set oth [file join $scratch other2174.sch]
    wfile $oth "$head\nC {devices/res} 100 0 0 0 {name=R7 value=7k}\nC {devices/res} 300 0 0 0 {name=R9 value=9k}"
    xschem new_schematic create {} $oth
    set w1 [xschem get current_win_path]
    del R7
    set mine1 [rec]
    xschem new_schematic switch $w0
    set l1 [sline]
    rw
    del R1
    set l2 [sline]
    xschem new_schematic switch $w1
    xschem set_modify 0
    xschem new_schematic destroy $w1 {} 0
    xschem new_schematic switch $w0
    file delete -force $oth [file join $scratch other2174~.sch]
    check "E2174-A5 TWO TABS: an edit in the other tab, whose autosave file is written, leaves this tab's line; this tab's own next write that works takes it down (two tabs; the other tab's record reads the refusal; this tab's line after the other tab's edit; after its own)" \
        [list [expr {$w0 ne $w1}] [expr {$mine1 eq $A_FILE}] $l1 $l2] [list 1 0 $A_FILE {}]
}

# ---- the card's own state: two tabs on one bench, the sentence that speaks of the other tab
group T {
    foreach b {already_open_question alert_ tk_messageBox ask_save} {
        if {[info commands ::$b] ne {}} { rename ::$b ::${b}_2174 }
        proc ::$b {args} { return ok }
    }
    set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
    set ::tabbed_interface 1
    if {$GUI} { catch {setup_tabbed_interface} ; update }
    # RD deleted in the first tab; the block opened in a second tab (File > Open selected
    # schematic in new window); the way up there; the autosave file read-only; an edit there
    fresh
    del RD
    set w0 [xschem get current_win_path]
    xschem unselect_all ; xschem select instance [idx x1] fast
    set r [open_sub_schematic] ; if {$GUI} { update }
    set w1 [xschem get current_win_path]
    xschem go_back ; if {$GUI} { update }
    ro
    del R1 ; if {$GUI} { update }
    set l0 [sline]
    set rc [catch {xschem save} e] ; if {$GUI} { update }
    set l1 [sline]
    set st [list [expr {$w1 ne $w0}] [at] [xschem get modified]]
    # every tab but the first is closed with nothing asked; the bench as the fixture saved it
    foreach {w name} [xschem tab_list] {
        if {$w eq $w0} continue
        if {[catch {xschem new_schematic switch $w}] || [xschem get current_win_path] ne $w} continue
        set g 0
        while {[xschem get currsch] > 0 && [incr g] < 20} { xschem set_modify 0 ; xschem go_back 0 }
        xschem set_modify 0
        catch {xschem new_schematic destroy $w {}} ; if {$GUI} { update }
    }
    catch {xschem new_schematic switch $w0} ; if {$GUI} { update }
    xschem set_modify 0
    catch {rw}
    restore_saved
    foreach b {already_open_question alert_ tk_messageBox ask_save} {
        rename ::$b {}
        if {[info commands ::${b}_2174] ne {}} { rename ::${b}_2174 ::$b }
    }
    if {!$tabs0} { set ::tabbed_interface 0 }
    check "E2174-T1 TWO TABS ON ONE BENCH, the autosave file read-only, an edit in the second tab: its line speaks of the other tab; File > Save there works, and THE LINE IS DOWN (the line after the edit; the save raised; the line after the save; a second tab, the bench, no `*`)" \
        [list $l0 $rc $l1 $st] [list $T_FILE 0 {} {1 {0 tb.sch} 0}]
}

# ---- the way down that was refused for what the sheet holds
group D {
    autosave_refused
    set d0 [godown x1]
    set l0 [sline]
    rw
    set d1 [godown x1]
    set l1 [sline]
    check "E2174-D1 THE WAY DOWN REFUSED BESIDE AN AUTOSAVE FILE THAT CANNOT BE WRITTEN, THE FILE MADE WRITABLE, THE WAY DOWN AGAIN: it is made, and THE LINE IS DOWN (refused; the line; made; where; the line after)" \
        [list $d0 $l0 $d1 [at] $l1] [list 0 $D_FILE 1 {1 blk.sch} {}]

    autosave_refused
    set d0 [godown x1]
    set l0 [sline]
    set rc [catch {xschem save} e]
    set l1 [sline]
    check "E2174-D2 the same refusal, then File > Save: THE LINE IS DOWN (refused; the line; the save raised; the line after)" \
        [list $d0 $l0 $rc $l1] [list 0 $D_FILE 0 {}]
    restore_saved

    autosave_refused
    set d0 [godown x1]
    set l0 [sline]
    rw
    del R1
    set l1 [sline]
    check "E2174-D3 the same refusal, the file made writable, the next edit: THE LINE IS DOWN (refused; the line; the line after)" \
        [list $d0 $l0 $l1] [list 0 $D_FILE {}]

    autosave_refused
    set d0 [godown x1]
    set l0 [sline]
    del R1
    set l1 [sline]
    set d1 [godown x1]
    set l2 [sline]
    check "E2174-D4 while the cause holds the line stays, and the next press says it again (refused; the line; after an edit whose write fails; refused again; the line)" \
        [list $d0 $l0 $l1 $d1 $l2] [list 0 $D_FILE $D_FILE 0 $D_FILE]
    rw

    fresh
    set ::autosave_backup 0
    del RD
    set d0 [godown x1]
    set l0 [sline]
    set ::autosave_backup 1
    del V1
    set l1 [sline]
    check "E2174-D5 THE AUTOSAVE OFF, THE WAY DOWN REFUSED, THE AUTOSAVE SWITCHED ON AND THE NEXT EDIT: its file is written and THE LINE IS DOWN (refused; the line; the line after; an autosave file is there)" \
        [list $d0 $l0 $l1 [beside]] [list 0 $D_OFF {} tb~.sch]

    autosave_refused
    set d0 [godown x1]
    xschem statusmsg -hold $NEWER
    rw
    del R1
    set l1 [sline]
    check "E2174-D6 A NEWER LINE STAYS after the way down's refusal (refused; the line after the next write that works)" \
        [list $d0 $l1] [list 0 $NEWER]

    # a door into a new tab or window that is refused first says the same short form in the
    # window the user is on (newwin_refused_first): it is that refusal's line there too
    autosave_refused
    xschem unselect_all ; xschem select instance [idx x1] fast
    set d0 [newwin_refused_first {} Descend]
    set l0 [sline]
    xschem unselect_all
    rw
    del R1
    set l1 [sline]
    check "E2174-D8 A DOOR INTO A NEW TAB REFUSED FIRST beside the autosave file that cannot be written, the file made writable, the next edit: THE LINE IS DOWN (refused; the line; the line after; one tab)" \
        [list $d0 $l0 $l1 [llength [xschem windows]]] [list 1 $D_FILE {} 1]

    # a way down's other refusals are not this class: nothing of them is taken down
    fresh
    xschem unselect_all
    set d0 [xschem descend]
    set l0 [sline]
    xschem set_modify 0
    set l1 [sline]
    check "E2174-D7 another refusal of the way down (nothing selected) is not touched: it stands after the events that take the autosave's refusals down (refused; a line was said; the same line after)" \
        [list $d0 [expr {$l0 ne {}}] [expr {$l1 eq $l0}]] [list 0 1 1]
}

}

# ---- the way down pressed while a point of a campaign runs
group B {
    fresh
    set have [llength [info commands ::ase::campaign_under_way]]
    if {$have} { rename ::ase::campaign_under_way ::ase::campaign_under_way_2174 }
    set ::UNDER {}
    proc ::ase::campaign_under_way {} { return $::UNDER }
    set live0 {} ; catch {set live0 $::ase::campaign_live}
    # a way down pressed in the window the campaign's wait holds busy; answers the line
    proc busy_press {tok under} {
        set ::UNDER $under
        set ::ase::campaign_live [dict create $tok $under]
        set ::ase::campaign_wait_win [xschem get current_win_path]
        catch {xschem statusmsg { }}
        set mark [xschem wait_mark]
        xschem unselect_all ; xschem select instance [idx x1] fast
        set d [xschem descend]
        xschem wait_unmark $mark
        unset -nocomplain ::ase::campaign_wait_win
        xschem unselect_all
        return [list $d [sline]]
    }
    proc busy_end {tok} { set ::UNDER {} ; ase::campaign_live_end $tok ; return [sline] }

    foreach {row tok under brief name} [list \
        B1 81 {what point n 2 at 0 session s sim 1}    $B_POINT {A POINT OF A CAMPAIGN RUN AGAIN} \
        B2 82 {what campaign n 2 at 1 session s sim 1} $B_CAMP  {A CAMPAIGN}] {
        set p [busy_press $tok $under]
        set l1 [busy_end $tok]
        check "E2174-$row THE WAY DOWN PRESSED WHILE $name IS UNDER WAY, THEN ITS END: the line was said, and THE LINE IS DOWN when nothing is under way any more (the press; the line after the end; where)" \
            [list $p $l1 [at]] [list [list 0 $brief] {} {0 tb.sch}]
    }

    set p [busy_press 83 {what point n 2 at 0 session s sim 1}]
    xschem statusmsg -hold $NEWER
    set l1 [busy_end 83]
    check "E2174-B3 A NEWER LINE STAYS at the end of the point (the press; the line after the end)" \
        [list $p $l1] [list [list 0 $B_POINT] $NEWER]

    # the campaign's window is a tab that is not in view when the point ends
    set w0 [xschem get current_win_path]
    set p [busy_press 84 {what point n 2 at 0 session s sim 1}]
    set oth [file join $scratch other2174.sch]
    wfile $oth "$head\nC {devices/res} 100 0 0 0 {name=R7 value=7k}"
    xschem new_schematic create {} $oth
    set w1 [xschem get current_win_path]
    xschem statusmsg -hold $NEWER
    set l1 [busy_end 84]
    xschem new_schematic switch $w0
    set l2 [sline]
    xschem new_schematic switch $w1
    xschem new_schematic destroy $w1 {} 0
    xschem new_schematic switch $w0
    file delete -force $oth
    check "E2174-B4 THE POINT ENDS WHILE ANOTHER TAB IS IN FRONT: that tab's own line stays, and the campaign's tab, come back to the front, shows no refusal (two tabs; the press; the line of the tab in front after the end; the line of the campaign's tab)" \
        [list [expr {$w0 ne $w1}] $p $l1 $l2] [list 1 [list 0 $B_POINT] $NEWER {}]

    # the edges of the forms: a refusal's line given to a tab that is not in view
    set w0 [xschem get current_win_path]
    catch {xschem statusmsg { }}
    set oth [file join $scratch other2174b.sch]
    wfile $oth "$head\nC {devices/res} 100 0 0 0 {name=R7 value=7k}"
    xschem new_schematic create {} $oth
    set w1 [xschem get current_win_path]
    xschem statusmsg -hold $NEWER
    set r [xschem statusmsg -hold -refusal busy -win $w0 $B_POINT]
    set l_front [sline]
    xschem new_schematic switch $w0
    set l1 [sline]
    set n [xschem statusmsg -down busy]
    set l2 [sline]
    xschem new_schematic switch $w1
    xschem new_schematic destroy $w1 {} 0
    xschem new_schematic switch $w0
    file delete -force $oth
    check "E2174-B5 A REFUSAL'S LINE GIVEN TO A TAB THAT IS NOT IN VIEW (-win) is that refusal's still when the tab comes in front, and comes down at the cause's end (two tabs; written; the line of the tab in front; the tab's own line once in front; how many came down; its line after)" \
        [list [expr {$w0 ne $w1}] $r $l_front $l1 $n $l2] [list 1 1 $NEWER $B_POINT 1 {}]

    xschem statusmsg -hold $NEWER
    set rc1 [catch {xschem statusmsg -hold -refusal bogus {a line of an unknown cause}} e1]
    set rc2 [catch {xschem statusmsg -down bogus} e2]
    # turned by the join with issue 2172: its line has a cause of its own, the fourth
    # (`command`, ended where the window's busy count is 0 again); the row said "none of the
    # three" and asked for three names. Turned again with issue 2375, whose line has the
    # cause `other` (a press of a window's bars refused for what another window holds)
    check "E2174-B6 A CAUSE THAT IS NOT ONE OF THEM is a Tcl error that names them, and nothing is written (raised, twice; each names autosave, down, busy, command and other; the line as it was)" \
        [list $rc1 $rc2 [regexp {autosave.*down.*busy.*command.*other} $e1] [regexp {autosave.*down.*busy.*command.*other} $e2] [sline]] [list 1 1 1 1 $NEWER]

    rename ::ase::campaign_under_way {}
    if {$have} { rename ::ase::campaign_under_way_2174 ::ase::campaign_under_way }
    catch {set ::ase::campaign_live $live0}
}

} e]} {
    puts "FAIL: the suite ABORTED -> $e : FAIL"
    puts $::errorInfo
    incr fail
}
finish
