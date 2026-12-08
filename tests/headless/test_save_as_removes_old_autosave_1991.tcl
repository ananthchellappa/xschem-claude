# test_save_as_removes_old_autosave_1991.tcl -- issue 1991 (doc/claude/issues/1991-*.md; the
# card `save-as-into-another-library-leaves-the-old-autosave-file`, answered `remove`).
#
# Before: after File > Save as into another place the autosave file of the sheet's OLD place
# stayed beside the old cell, and the next opening of the old cell offered an edit that was
# already saved elsewhere. Now a Save as that worked removes it, when it is this window's own
# (save_schematic(), src/save.c, with issue 1980's test remove_backup_file_if_owned()).
#
#   A*   Save as into another folder: of a schematic, of a symbol, from one level down, of a
#        sheet that was never saved; the old cell opens as saved, with nothing to offer
#   K*   what must stay: a Save as that failed keeps everything (issue 1975); a file that
#        something else has replaced since this window wrote it; a file another tab of this
#        session relies on; Save as onto the same place is the save it always was
#
# Rows read the files beside both cells from disk, and the sheet after the user's next
# action. Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R9-A-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name save_as_old_autosave_1991
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
set ::ALERTS {}
rename alert_ alert_1991
proc alert_ {args} { lappend ::ALERTS [lindex $args 0] ; return {} }
# the box `Already open` of a second tab on the same bench: OK opens it all the same
set ::BOXES 0
if {[info commands tk_messageBox] ne {}} {
    rename tk_messageBox tk_messageBox_1991
    proc tk_messageBox {args} { incr ::BOXES ; return ok }
}
set OTHER [file join $scratch other]
file mkdir $OTHER
set COPY  [file join $OTHER tb.sch]
set COPYB [file join $OTHER tb~.sch]
proc where {} { return [file tail [file dirname [xschem get schname]]]/[file tail [xschem get schname]] }
proc clean_other {} { foreach p [glob -nocomplain -directory $::OTHER * .*.part] { file delete -force $p } }

group A {
    fresh
    del RD
    check "A0 the edit has its autosave file beside the bench" [list [file exists $TBB] [infile {name=RD\M}]] {1 0}
    set r [xschem saveas $COPY schematic]
    check "A1 SAVE AS INTO ANOTHER FOLDER: the copy holds the edit, the window is on it and unmarked, and the autosave file of the OLD place is gone; none stands beside the copy either" \
        [list [regexp {name=RD\M} [rbin $COPY]] [where] [xschem get modified] [file exists $TBB] [file exists $COPYB] [beside]] \
        {0 other/tb.sch 0 0 0 {}}
    xschem load $TB
    check "A2 THE OLD BENCH OPENED AGAIN: as it is saved (the device is there), unmarked, and no autosave file to offer" \
        [list [has RD] [xschem get modified] [file exists $TBB] [expr {[rbin $TB] eq $TB0}]] {1 0 0 1}
    clean_other

    # from one level down: the block's autosave file goes, the bench's stays and is read on the way up
    fresh
    del RD
    set r [down x1]
    del R1
    set BLKB [file join $scratch blk~.sch]
    set BCOPY [file join $OTHER blk.sch]
    set had [file exists $BLKB]
    set r2 [xschem saveas $BCOPY schematic]
    check "A3 SAVE AS FROM ONE LEVEL DOWN: the block's copy is written and its old autosave file is gone; the bench's autosave file stays" \
        [list $r $had [file exists $BCOPY] [file exists $BLKB] [file exists $TBB] [xschem get modified]] {1 1 1 0 1 0}
    xschem go_back
    check "A4 ...and the way back up reads it: the bench with its edit and its `*`" \
        [list [at] [has RD] [xschem get modified]] {{0 tb.sch} 0 1}
    xschem set_modify 0
    clean_other

    # of a symbol
    fresh
    set SYM [file join $scratch blk.sym]
    set SYMB [file join $scratch blk~.sym]
    set SCOPY [file join $OTHER blk.sym]
    xschem load $SYM
    xschem line 0 0 40 0
    set had [file exists $SYMB]
    set r [xschem saveas $SCOPY symbol]
    check "A5 SAVE AS OF A SYMBOL: the copy is written and the old place's autosave file is gone" \
        [list $had [file exists $SCOPY] [file exists $SYMB] [xschem get modified]] {1 1 0 0}
    xschem set_modify 0
    file delete -force $SYMB
    clean_other

    # a sheet that was never saved: its autosave file stands in the folder xschem was started in
    fresh
    xschem clear force
    set UN [xschem get schname]
    set UNB [file join [file dirname $UN] untitled~.sch]
    xschem wire 2000 2000 2100 2000
    set had [file exists $UNB]
    set r [xschem saveas [file join $OTHER first.sch] schematic]
    check "A6 SAVE AS OF A SHEET THAT WAS NEVER SAVED: its autosave file (untitled~.sch) is gone after it" \
        [list [file tail $UN] $had [file exists [file join $OTHER first.sch]] [file exists $UNB]] {untitled.sch 1 1 0}
    file delete -force $UNB
    xschem set_modify 0
    clean_other
}

group K {
    # a Save as that failed keeps everything (issue 1975)
    fresh
    del RD
    set a0 [rbin $TBB]
    set RO [file join $scratch rodir]
    file mkdir $RO
    file attributes $RO -permissions 0555
    if {[file writable $RO]} {
        puts "skip: K1 a read-only folder can be written here (a privileged user)"
    } else {
        set ::ALERTS {}
        set r [xschem saveas [file join $RO tb.sch] schematic]
        check "K1 A SAVE AS THAT FAILED: one alert; the window keeps its name, its edit and its `*`, and the autosave file is byte for byte as it was" \
            [list [llength $::ALERTS] [where] [has RD] [xschem get modified] [expr {[rbin $TBB] eq $a0}]] \
            [list 1 [file tail $scratch]/tb.sch 0 1 1]
    }
    file attributes $RO -permissions 0755
    file delete -force $RO
    xschem set_modify 0

    # a file that something else has replaced since this window wrote it (another session's)
    fresh
    del RD
    file delete -force $TBB
    wfile $TBB "$head\nC {devices/res} 900 900 0 0 {name=ROTHER value=1}"
    set o0 [rbin $TBB]
    set r [xschem saveas $COPY schematic]
    check "K2 THE OLD PLACE'S AUTOSAVE FILE WAS REPLACED BY SOMETHING ELSE MEANWHILE (another session's): the Save as is made and that file is left, byte for byte" \
        [list [file exists $COPY] [where] [expr {[file exists $TBB] && [rbin $TBB] eq $o0}]] {1 other/tb.sch 1}
    file delete -force $TBB
    clean_other

    # Save as onto the same place is the save it always was
    fresh
    del RD
    set r [xschem saveas $TB schematic]
    check "K3 SAVE AS ONTO THE SAME PLACE: saved, unmarked, the autosave file gone, as a save" \
        [list [where] [xschem get modified] [file exists $TBB] [regexp {name=RD\M} [rbin $TB]]] \
        [list [file tail $scratch]/tb.sch 0 0 0]
    wfile $TB [string trimright $TB0 \n]

    # another tab of this session on the same bench relies on the file (issue 1720's rule)
    if {!$GUI} {
        puts "skip: K4 a second tab on the same bench is opened only on a display"
    } else {
        fresh
        set ::tabbed_interface 1
        del RD
        set w0 [xschem get current_win_path]
        xschem new_schematic create {} $TB 0
        set w1 [xschem get current_win_path]
        del R1
        set two [list [expr {$w1 ne $w0}] [xschem get modified] [infile {name=R1\M}]]
        xschem new_schematic switch $w0
        catch {xschem saveas $COPY schematic}
        check "K4 A SECOND TAB OF THIS SESSION HOLDS THE SAME BENCH WITH AN EDIT OF ITS OWN IN THAT FILE: the Save as in the first tab is made, and the autosave file the second tab relies on stays, with its edit" \
            [list $two [where] [file exists $TBB] [infile {name=R1\M}]] {{1 1 0} other/tb.sch 1 0}
        xschem new_schematic switch $w1
        xschem set_modify 0
        xschem new_schematic destroy $w1
        xschem new_schematic switch $w0
        xschem set_modify 0
        file delete -force $TBB
        clean_other
    }
}

file delete -force $OTHER
rename alert_ {}
rename alert_1991 alert_
if {[info commands tk_messageBox_1991] ne {}} { rename tk_messageBox {} ; rename tk_messageBox_1991 tk_messageBox }
finish
