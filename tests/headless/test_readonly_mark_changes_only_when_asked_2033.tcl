# test_readonly_mark_changes_only_when_asked_2033.tcl -- issue 2033 (doc/claude/issues/2033-*.md;
# the card `read-only-mark-comes-after-a-cancelled-save-as-and-goes-at-a-reload`, answered
# `both`).
#
# Before: (1) the `saveas` branch of the dispatcher worked the read-only mode out anew after
# EVERY Save as, also one that wrote nothing: an untitled sheet (no file under its name) then
# read `(read-only)` and refused edits and File > Save; a sheet made read-only came back
# editable; one made editable over a file that cannot be written came back read-only.
# (2) A reload read the sheet as a sheet that is opened: one that was read-only (made so by
# Edit > Make Read Only, opened so, a block in browse mode) came back editable.
# Now the mode changes after a Save as only when the sheet was written, and a reload keeps a
# read-only sheet read-only (the `saveas` and `reload` branches, src/scheduler.c;
# reload_keeps_readonly(), src/actions.c; the reload key, src/callback.c).
#
#   A*   a Save as that wrote nothing (the form given up, a folder that takes no file) leaves
#        the mode; one that wrote puts the window on the new file, editable; what the next
#        File > Save says on the sheet a failed Save as left editable
#   R*   a reload: `xschem reload`, the toolbar's road, the key; a file that became writable; a
#        file that stopped being writable; a block in browse mode
#   T*   the one place where the user changes the mode
#
# Rows read the mode, the title (with a display) and what the NEXT edit does. Seen red on the
# code before the cure: doc/claude/left_1915_batch/receipts/R10-C-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name readonly_mark_2033
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

set RES [file join $repo xschem_libs_newsym devices res.sym]
set ::ALERTS {}
rename alert_ alert_2033
proc alert_ {args} { lappend ::ALERTS [lindex $args 0] ; return {} }
if {$GUI} {
    # the Save as form is given up; the reload key's question is answered ok
    rename save_as_cellview_dialog save_as_cellview_dialog_2033
    proc save_as_cellview_dialog {seed type} { incr ::FORMS ; return {} }
    rename tk_messageBox tk_messageBox_2033
    proc tk_messageBox {args} { lappend ::BOXES $args ; return ok }
}
set ::FORMS 0 ; set ::BOXES {}
# the mark in the title: 1 or 0 with a display, `-` without one
proc mark {} {
    if {!$::GUI} { return - }
    return [string match {*(read-only)*} [wm title [winfo toplevel [xschem get topwindow]]]]
}
# the next edit: the first device selected and deleted; how many devices went
proc edit {} {
    set n [xschem get instances]
    xschem unselect_all ; catch {xschem select instance 0} ; catch {xschem delete}
    return [expr {$n - [xschem get instances]}]
}
proc ro {} { return [xschem get readonly] }
set M [expr {$GUI ? 1 : {-}}] ; set N [expr {$GUI ? 0 : {-}}]

group A {
    # a sheet that was never saved (the autosave is off: its file would go to the startup folder)
    fresh
    set ::autosave_backup 0
    xschem clear force
    xschem instance $RES 300 200 0 0 {name=R9 value=9k}
    xschem set_modify 1
    set r [xschem saveas]
    check "A1 FILE > SAVE AS ON AN UNTITLED SHEET, THE FORM GIVEN UP: the answer 0; the sheet is not read-only, its title has no mark, and the next edit is taken" \
        [list $r [ro] [mark] [edit]] [list 0 0 $N 1]
    xschem set_modify 0

    fresh
    xschem set readonly 1
    set r [xschem saveas]
    check "A2 A SHEET MADE READ-ONLY, Save as given up: it stays read-only, the mark stays, the next edit is refused" \
        [list $r [ro] [mark] [edit]] [list 0 1 $M 0]
    xschem set readonly 0

    fresh
    file attributes $TB -permissions 0444
    if {[file writable $TB]} {
        puts "skip: A3 a read-only file can be written here (a privileged user)"
    } else {
        xschem load $TB
        set opened [ro]
        xschem set readonly 0
        set r [xschem saveas]
        check "A3 A SHEET MADE EDITABLE OVER A FILE THAT CANNOT BE WRITTEN, Save as given up: it stays editable" \
            [list $opened $r [ro] [mark]] [list 1 0 0 $N]
    }
    file attributes $TB -permissions 0644
    xschem set_modify 0

    fresh
    xschem set readonly 1
    set CLOSED [file join $scratch closed] ; file mkdir $CLOSED ; file attributes $CLOSED -permissions 0555
    if {[file writable $CLOSED]} {
        puts "skip: A4 a read-only folder can be written here (a privileged user)"
    } else {
        set ::ALERTS {}
        set r [xschem saveas [file join $CLOSED copy.sch] schematic]
        check "A4 a Save as INTO A FOLDER THAT TAKES NO FILE: nothing is written, the read-only sheet stays read-only under its name" \
            [list $r [ro] [mark] [file tail [xschem get schname]] [llength $::ALERTS]] [list 0 1 $M tb.sch 1]
    }
    file attributes $CLOSED -permissions 0755 ; file delete -force $CLOSED

    fresh
    xschem set readonly 1
    set OUT [file join $scratch out] ; file mkdir $OUT
    set r [xschem saveas [file join $OUT copy.sch] schematic]
    check "A5 a Save as THAT WROTE, from a read-only sheet: the window is on the new file and editable, as before" \
        [list $r [file tail [xschem get schname]] [ro] [mark] [edit]] [list 1 copy.sch 0 $N 1]
    xschem set_modify 0
    file delete -force $OUT

    # what the next File > Save says on the sheet a Save as that failed left editable
    fresh
    file attributes $TB -permissions 0444
    if {[file writable $TB]} {
        puts "skip: A6 a read-only file can be written here (a privileged user)"
    } else {
        xschem load $TB
        xschem set readonly 0
        xschem unselect_all ; xschem select instance [idx RD] ; xschem delete
        set ::ALERTS {}
        set r1 [xschem saveas $TB schematic]
        set a1 [lindex $::ALERTS 0]
        set rc2 [catch {xschem save} r2]   ;# before the round it raised here: the sheet was read-only again
        check "A6 A SAVE AS ONTO THE SHEET'S OWN FILE THAT CANNOT BE WRITTEN, THEN File > Save: the sheet is still editable and the save says the same alert again (the file cannot be written, File > Save as with another Library); the file is as it was, the `*` stays" \
            [list $r1 [expr {$rc2 ? {raised} : $r2}] [ro] [llength $::ALERTS] [expr {[lindex $::ALERTS 1] eq $a1}] \
                  [string match {*File > Save as, and choose another Library*} $a1] [expr {[rbin $TB] eq $TB0}] [xschem get modified]] \
            {0 0 0 2 1 1 1 1}
    }
    file attributes $TB -permissions 0644
    xschem set_modify 0
}

group R {
    fresh
    xschem set readonly 1
    xschem reload
    check "R1 A SHEET MADE READ-ONLY, xschem reload (File > Reload's command): it is read-only still, the mark stands, the next edit is refused" \
        [list [ro] [mark] [edit] [has RD]] [list 1 $M 0 1]
    xschem set readonly 0

    fresh
    xschem set readonly 1
    reload_discard_backup
    check "R2 the toolbar's and the menu's road after their Yes (reload_discard_backup): read-only still" [list [ro] [mark]] [list 1 $M]
    xschem set readonly 0

    if {!$GUI} {
        puts "skip: R3 the reload key needs a display"
    } else {
        fresh
        xschem set readonly 1
        set ::BOXES {}
        xschem callback .drw 2 400 300 115 0 0 8 ; update idletasks
        check "R3 THE RELOAD KEY (Alt-s), its question answered ok: read-only still, the mark stands" \
            [list [llength $::BOXES] [ro] [mark]] {1 1 1}
        xschem set readonly 0
    }

    fresh
    file attributes $TB -permissions 0444
    if {[file writable $TB]} {
        puts "skip: R4 a read-only file can be written here (a privileged user)"
    } else {
        xschem load $TB
        set opened [ro]
        file attributes $TB -permissions 0644
        xschem reload
        set after [list [ro] [mark]]
        toggle_readonly
        check "R4 A FILE THAT BECAME WRITABLE MEANWHILE: the sheet opened read-only is read-only after the reload, the title says so; Edit > Make Editable then makes it editable" \
            [list $opened $after [ro] [mark]] [list 1 [list 1 $M] 0 $N]
    }
    file attributes $TB -permissions 0644

    fresh
    file attributes $TB -permissions 0444
    if {[file writable $TB]} {
        puts "skip: R5 a read-only file can be written here (a privileged user)"
    } else {
        xschem reload
        check "R5 AN EDITABLE SHEET WHOSE FILE STOPPED BEING WRITABLE: the reload makes it read-only, as an open does (as before)" \
            [list [ro] [mark]] [list 1 $M]
    }
    file attributes $TB -permissions 0644
    xschem set readonly 0

    fresh
    xschem unselect_all ; xschem select instance [idx RD] ; xschem delete
    xschem reload
    check "R6 an editable sheet with an edit: the reload gives the saved sheet back, editable (as before)" \
        [list [ro] [mark] [has RD] [xschem get modified]] [list 0 $N 1 0]

    fresh
    set ::descend_readonly 1
    down x1
    set in [list [xschem get currsch] [ro]]
    xschem reload
    set re [list [xschem get currsch] [ro] [mark]]
    xschem go_back 0
    check "R7 A BLOCK IN BROWSE MODE: read-only before the reload and after it; the bench above is editable when the window is back up" \
        [list $in $re [xschem get currsch] [ro]] [list {1 1} [list 1 1 $M] 0 0]
    set ::descend_readonly 0
}

group T {
    fresh
    toggle_readonly
    set a [list [ro] [mark]]
    toggle_readonly
    check "T1 THE ONE PLACE WHERE THE USER CHANGES IT: Edit > Make Read Only and Make Editable (toggle_readonly)" \
        [list $a [ro] [mark]] [list [list 1 $M] 0 $N]
}

xschem set_modify 0
if {$GUI} {
    rename tk_messageBox {} ; rename tk_messageBox_2033 tk_messageBox
    rename save_as_cellview_dialog {} ; rename save_as_cellview_dialog_2033 save_as_cellview_dialog
}
rename alert_ {} ; rename alert_2033 alert_
finish
