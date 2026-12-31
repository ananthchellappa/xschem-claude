# test_xschem_save_answers_1993.tcl -- issue 1993 (doc/claude/issues/1993-*.md; the card
# `xschem-save-answers-a-script-nothing-when-the-save-failed`, answered `answer`).
#
# Before: `xschem save` and `xschem saveas` answered a script nothing it could use: nothing
# on a display, and without one whatever the last thing done inside had left (a folder's
# name, or the words of the alert). A script that went on after the save could not tell
# whether the file was written. Now both answer 1 when the file holds the sheet and 0 when
# the save did not happen (the `save` and `saveas` arms of the dispatcher, src/scheduler.c;
# saveas(), src/actions.c).
#
#   S*   xschem save: a sheet with no edit, an edit, a file that cannot be written, a disk
#        that fills, the question "Save anyway?" answered No, `save fast`; a read-only sheet
#        still raises
#   A*   xschem saveas: written, refused, a symbol
#   C*   a script that does not read the answer goes on as before
#
# Rows read the answer together with the file on disk and the `*`. Seen red on the code
# before the cure: doc/claude/left_1915_batch/receipts/R9-A-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name xschem_save_answers_1993
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
set ::ALERTS {}
rename alert_ alert_1993
proc alert_ {args} { lappend ::ALERTS [lindex $args 0] ; return {} }
set HAVE_FULL [expr {[file exists /dev/full] && [file writable /dev/full]}]
set PART [file join $scratch .tb.sch.[pid].part]
proc restore {} { wfile $::TB [string trimright $::TB0 \n] }

group S {
    fresh
    set rc [catch {xschem save} r]
    check "S1 a sheet with no edit: nothing to write, the file holds the sheet: 1" [list $rc $r [expr {[rbin $TB] eq $TB0}]] {0 1 1}
    del RD
    set rc [catch {xschem save} r]
    check "S2 an edit, saved: 1, the file holds it, no `*`" [list $rc $r [regexp {name=RD\M} [rbin $TB]] [xschem get modified]] {0 1 0 0}
    restore
    fresh
    del RD
    file attributes $TB -permissions 0444
    if {[file writable $TB]} {
        puts "skip: S3 a read-only file can be written here (a privileged user)"
    } else {
        set ::ALERTS {}
        set rc [catch {xschem save} r]
        check "S3 THE FILE CANNOT BE WRITTEN (read-only on the disk, the sheet editable): 0; the file is as it was, the `*` stays, the alert was said" \
            [list $rc $r [expr {[rbin $TB] eq $TB0}] [xschem get modified] [llength $::ALERTS]] {0 0 1 1 1}
    }
    file attributes $TB -permissions 0644
    xschem set_modify 0
    if {!$HAVE_FULL} {
        puts "skip: S4 no /dev/full on this machine to stand in for a full disk"
    } else {
        fresh
        del RD
        set ::part_file_full_for_test $PART
        set ::ALERTS {}
        set rc [catch {xschem save} r]
        check "S4 THE DISK FILLS DURING THE WRITE: 0; the file is as it was, the `*` stays" \
            [list $rc $r [expr {[rbin $TB] eq $TB0}] [xschem get modified] [llength $::ALERTS]] {0 0 1 1 1}
        set rc [catch {xschem save} r]
        check "S5 ...and the save after it, with room: 1" [list $rc $r [xschem get modified]] {0 1 0}
        restore
    }
    # the file changed on the disk since it was opened, and "Save anyway?" is answered No
    fresh
    del RD
    after 1100
    restore
    wfile $TB $TB0 ; set tb1 [rbin $TB] ; file mtime $TB [expr {[clock seconds] + 5}]
    rename ask_save ask_save_1993
    proc ask_save {args} { return no }
    rename save_file_changed_ask save_file_changed_ask_1993 ;# issue 2453: as a hand is asked
    proc save_file_changed_ask {f told} { return [save_changed_file_box $f] }
    set rc [catch {xschem save} r]
    rename ask_save {}
    rename ask_save_1993 ask_save
    rename save_file_changed_ask {}
    rename save_file_changed_ask_1993 save_file_changed_ask
    check "S6 THE FILE CHANGED ON THE DISK AND `Save anyway?` IS ANSWERED No: 0; the file is as it was, the `*` stays" \
        [list $rc $r [expr {[rbin $TB] eq $tb1}] [xschem get modified]] {0 0 1 1}
    xschem set_modify 0
    fresh
    del RD
    set rc [catch {xschem save fast} r]
    check "S7 xschem save fast answers the same way: 1 for a save that was made" [list $rc $r [regexp {name=RD\M} [rbin $TB]]] {0 1 0}
    restore
    # a read-only sheet raises, as before (issue 1950): a script cannot take it for saved
    fresh
    xschem set readonly 1
    set rc [catch {xschem save} r]
    check "S8 A READ-ONLY SHEET: the command raises, as before" [list $rc [string match {xschem save: *read-only*} $r]] {1 1}
    xschem set readonly 0
}

group A {
    fresh
    del RD
    set OTHER [file join $scratch other] ; file mkdir $OTHER
    set COPY [file join $OTHER tb.sch]
    set rc [catch {xschem saveas $COPY schematic} r]
    check "A1 xschem saveas, written: 1; the copy holds the edit, the window is on it" \
        [list $rc $r [regexp {name=RD\M} [rbin $COPY]] [file tail [file dirname [xschem get schname]]]] {0 1 0 other}
    file attributes $OTHER -permissions 0555
    if {[file writable $OTHER]} {
        puts "skip: A2 a read-only folder can be written here (a privileged user)"
    } else {
        del R1
        set ::ALERTS {}
        set rc [catch {xschem saveas [file join $OTHER second.sch] schematic} r]
        check "A2 xschem saveas INTO A FOLDER THAT TAKES NO FILE: 0; no file is made, the window keeps its name, its edit and its `*`" \
            [list $rc $r [file exists [file join $OTHER second.sch]] [file tail [xschem get schname]] [has R1] \
                  [xschem get modified] [llength $::ALERTS]] {0 0 0 tb.sch 0 1 1}
    }
    file attributes $OTHER -permissions 0755
    xschem set_modify 0
    fresh
    xschem load [file join $scratch blk.sym]
    set rc [catch {xschem saveas [file join $OTHER blk.sym] symbol} r]
    check "A3 xschem saveas of a symbol, written: 1" [list $rc $r [file exists [file join $OTHER blk.sym]]] {0 1 1}
    file delete -force $OTHER
    xschem set_modify 0
}

group C {
    fresh
    del RD
    set done 0
    xschem save ; set done 1
    check "C1 a script that does not read the answer goes on after the save as before" [list $done [xschem get modified]] {1 0}
    restore
    fresh
    set seen {}
    if {[xschem save]} { lappend seen yes } else { lappend seen no }
    check "C2 a script can ask: `if {\[xschem save\]} ...`" $seen yes
}

group G {
    # a pick of the File menu is not a script: the Command window is not told the answer
    if {[info procs menu_action_logged] eq {} || [info commands ciw_echo] eq {}} {
        puts "skip: G1 G2 the File menu's wrapper or the Command window's echo is not loaded"
    } else {
        rename ciw_echo ciw_echo_1993
        proc ciw_echo {args} { lappend ::TOLD $args ; return }
        fresh
        del RD
        set ::TOLD {}
        catch {menu_action_logged {xschem save}} e
        check "G1 FILE > SAVE PICKED FROM THE MENU: saved, and the Command window is not told a 1" \
            [list [xschem get modified] [regexp {name=RD\M} [rbin $TB]] \
                  [llength [lsearch -all -regexp $::TOLD {^[01] result$|^\{?[01]\}? }]]] {0 0 0}
        restore
        fresh
        del RD
        set OTHER [file join $scratch other] ; file mkdir $OTHER
        set ::TOLD {}
        catch {menu_action_logged [list xschem saveas [file join $OTHER tb.sch] schematic]} e
        check "G2 a Save as picked from the menu: written, and the Command window is not told a 1" \
            [list [file exists [file join $OTHER tb.sch]] \
                  [llength [lsearch -all -regexp $::TOLD {^[01] result$|^\{?[01]\}? }]]] {1 0}
        file delete -force $OTHER
        xschem set_modify 0
        rename ciw_echo {}
        rename ciw_echo_1993 ciw_echo
    }
}

rename alert_ {}
rename alert_1993 alert_
finish
