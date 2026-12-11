# test_exit_without_display_keeps_autosave_2173.tcl -- issue 2173 (doc/claude/issues/2173-*.md;
# the card `without-a-display-xschem-exit-in-the-last-tab-removes-the-autosave-file`, answered
# `keep`).
#
# Without a display `xschem exit` in the last tab cannot ask about the sheet's unsaved
# edits. It cleared the sheet all the same, and the clear removed the autosave file of
# those edits: they were in no window and in no file, while `quit_xschem force`, the other
# way out of such a session, leaves that file beside the cell. Now an `xschem exit` that
# asked nothing keeps the file (the `exit` branch of the dispatcher, src/scheduler.c); a
# discard that was answered still removes it (issue 1980).
#
#   E2173-W*  without a display (the rows the cure is for): the last tab edited, `xschem
#             exit`: the sheet is cleared, nothing is asked, THE AUTOSAVE FILE STAYS as it
#             was; one level down, the block's and the bench's; the doors that are as they
#             were: `xschem exit force` (a door that has asked hands its answer on with
#             it), a sheet with nothing unsaved, the autosave off, a tab that is not the
#             last, the interface without tabs with its question answered; AN UNTITLED
#             SHEET that was never saved (its file is removed, as before: nothing would
#             offer it again), read in the folder where that file lands
#   E2173-D*  on a display: the last tab is asked about, as before: OK removes the file,
#             Cancel leaves the sheet and the file
#
# An arm prints a `skip:` line for the rows it does not run.
# `tk_messageBox` and `exit` are stand-ins that record (quit_road_lib.tcl). Rows read the
# FILES. Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R12-E-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
catch {test_sim_registry_isolate}
set scratch [test_scratch exit_without_display_2173]
source [file join [file dirname [info script]] quit_road_lib.tcl]

set TBB  [file join $scratch tb~.sch]
set BLKB [file join $scratch blk~.sch]
proc names {} { set o {} ; foreach {f s} [baks] { lappend o $f } ; return $o }
proc md5of {p} { if {![file exists $p]} { return nofile } ; return [md5::md5 -hex [rbin $p]] }
if {[catch {package require md5}]} {
    # no md5 package: the whole content stands for it
    proc md5of {p} { if {![file exists $p]} { return nofile } ; return [rbin $p] }
}
proc clean_all {} {
    foreach w [xschem windows] { catch {xschem new_schematic switch [lindex $w 0] {} 0} ; catch {xschem set_modify 0} }
    fresh
}

if {[catch {

set tab0 $::tabbed_interface
if {!$tab0} { set ::tabbed_interface 1 ; if {$GUI} { setup_tabbed_interface ; update } }

if {!$GUI} {
puts "skip: E2173-D1 E2173-D2 the last tab's question comes up on a display only (the display arm runs these rows)"
group W {
    fresh ; del V1
    set saved0 [md5of $TB] ; set b0 [md5of $TBB]
    set r [press {} {xschem exit}]
    check "E2173-W1 WITHOUT A DISPLAY, THE LAST TAB, THE BENCH EDITED, `xschem exit`: nothing is asked, the sheet is cleared, and THE AUTOSAVE FILE STAYS as it was; the saved file is as it was (raised; asked; the sheet; `*`; autosave files; the autosave file as before the exit; one was there; the saved file as before)" \
        [list [string match RAISED:* $r] [kinds] [file tail [xschem get schname]] [xschem get modified] [names] \
              [expr {[md5of $TBB] eq $b0}] [expr {$b0 ne {nofile}}] [expr {[md5of $TB] eq $saved0}]] \
        [list 0 {} untitled.sch 0 tb~.sch 1 1 1]
    # the kept file holds the edit: the bench without V1
    check "E2173-W2 the file that stays holds the edit, and the saved file does not (V1 in the autosave file; V1 in the saved file)" \
        [list [expr {[file exists $TBB] ? [saved_has $TBB V1] : {nofile}}] [saved_has $TB V1]] [list 0 1]
    # the window is done with the file: a clear of the empty sheet that was left
    xschem clear force
    check "E2173-W3 the window is done with that file: a later clear of the empty sheet that was left does not remove it (autosave files; as before the exit)" \
        [list [names] [expr {[md5of $TBB] eq $b0}]] [list tb~.sch 1]
    clean_all

    fresh ; down x1 ; del R1
    set b0 [md5of $BLKB]
    set r [press {} {xschem exit}]
    check "E2173-W4 the same ONE LEVEL DOWN, the block edited: the sheet is cleared and the block's autosave file stays as it was (raised; asked; where; autosave files; as before the exit)" \
        [list [string match RAISED:* $r] [kinds] [at] [names] [expr {[md5of $BLKB] eq $b0 && $b0 ne {nofile}}]] \
        [list 0 {} {0 untitled.sch} blk~.sch 1]
    clean_all

    fresh ; del V1 ; down x1 ; del R1
    set b0 [list [md5of $TBB] [md5of $BLKB]]
    set r [press {} {xschem exit}]
    check "E2173-W5 the bench edited AND the block below edited, `xschem exit` in the block: both autosave files stay as they were (raised; asked; where; autosave files; as before the exit)" \
        [list [string match RAISED:* $r] [kinds] [at] [names] [expr {[list [md5of $TBB] [md5of $BLKB]] eq $b0}]] \
        [list 0 {} {0 untitled.sch} {blk~.sch tb~.sch} 1]
    clean_all

    # the doors that are as they were
    fresh ; del V1
    set r [press {} {xschem exit force}]
    check "E2173-W6 `xschem exit force` is as it was: a door that has asked hands its answer on with it, and the discard removes the file (issue 1980) (raised; asked; the sheet; autosave files)" \
        [list [string match RAISED:* $r] [kinds] [file tail [xschem get schname]] [names]] [list 0 {} untitled.sch {}]
    clean_all

    fresh ; del V1
    set r [press {no} {close_schematic_window}]
    check "E2173-W7 Ctrl-w's road with its question answered No (a stand-in answers): the discard was answered and removes the file, as before (raised; what was asked; the sheet; autosave files)" \
        [list [string match RAISED:* $r] [kinds] [file tail [xschem get schname]] [names]] [list 0 {save:tb.sch} untitled.sch {}]
    clean_all

    fresh
    set r [press {} {xschem exit}]
    check "E2173-W8 nothing unsaved, `xschem exit`: the sheet is cleared, no file is made or left (raised; the sheet; autosave files)" \
        [list [string match RAISED:* $r] [file tail [xschem get schname]] [names]] [list 0 untitled.sch {}]
    clean_all

    fresh
    set ::autosave_backup 0
    del V1
    set r [press {} {xschem exit}]
    set ::autosave_backup 1
    check "E2173-W9 THE AUTOSAVE OFF: there is no file to keep; the exit clears the sheet with nothing asked, as before (raised; asked; the sheet; autosave files; the saved file still holds V1)" \
        [list [string match RAISED:* $r] [kinds] [file tail [xschem get schname]] [names] [saved_has $TB V1]] [list 0 {} untitled.sch {} 1]
    clean_all

    fresh ; del V1
    xschem new_schematic create {} $OTHER
    set w1 [xschem get current_win_path]
    del R7
    set b0 [list [md5of $TBB] [md5of [file join $scratch other~.sch]]]
    set r [press {} {xschem exit}]
    check "E2173-W10 A TAB THAT IS NOT THE LAST, `xschem exit` in it: the tab is closed and both autosave files are as they were, as before (raised; asked; the tabs left; autosave files; as before the exit)" \
        [list [string match RAISED:* $r] [kinds] [tabs] [names] \
              [expr {[list [md5of $TBB] [md5of [file join $scratch other~.sch]]] eq $b0}]] \
        [list 0 {} tb.sch {other~.sch tb~.sch} 1]
    clean_all

    # the interface without tabs asks its box also without a display; the stand-in answers it
    set ::tabbed_interface 0
    fresh ; del V1
    set r [press {ok} {xschem exit}]
    check "E2173-W11 the interface without tabs, the last window, its question ANSWERED OK (a stand-in answers): the discard removes the file, as before (raised; asked; the sheet; autosave files)" \
        [list [string match RAISED:* $r] [kinds] [file tail [xschem get schname]] [names]] [list 0 {box:tb.sch} untitled.sch {}]
    clean_all
    fresh ; del V1
    set b0 [md5of $TBB]
    set r [press {cancel} {xschem exit}]
    check "E2173-W12 the same answered Cancel: the sheet, its edit and its autosave file are as they were (raised; asked; the sheet; `*`; autosave files; as before)" \
        [list [string match RAISED:* $r] [kinds] [file tail [xschem get schname]] [xschem get modified] [names] [expr {[md5of $TBB] eq $b0}]] \
        [list 0 {box:tb.sch} tb.sch 1 tb~.sch 1]
    set ::tabbed_interface 1
    clean_all

    # An untitled sheet has no cell whose open would offer the file. The row reads the folder
    # where the file LANDS: the folder of the untitled sheet's own name (the folder xschem was
    # started in, which the launcher gives the run), never the scratch folder or the caller's.
    xschem clear force
    set d0 [file dirname [xschem get schname]]
    if {[llength [glob -nocomplain -directory $d0 untitled~*]]} {
        puts "skip: E2173-W13 the folder xschem was started in already holds an autosave file of an untitled sheet ($d0)"
    } else {
        set never [expr {![file exists [xschem get schname]]}]
        xschem wire 0 0 100 0
        set u0 [lsort [glob -nocomplain -directory $d0 -tails untitled~*]]
        set r [press {} {xschem exit}]
        set u1 [lsort [glob -nocomplain -directory $d0 -tails untitled~*]]
        foreach f [glob -nocomplain -directory $d0 untitled~*] { file delete -force $f }
        check "E2173-W13 AN UNTITLED SHEET THAT WAS NEVER SAVED, edited, `xschem exit`: its autosave file is REMOVED, as before the rule (no cell's open would offer it again), read in the folder where it lands (raised; asked; no file under the sheet's name; that folder is not the scratch folder; the file there after the edit; after the exit; the sheet; `*`)" \
            [list [string match RAISED:* $r] [kinds] $never [expr {$d0 ne $scratch}] $u0 $u1 [file tail [xschem get schname]] [xschem get modified]] \
            [list 0 {} 1 1 untitled~.sch {} untitled.sch 0]
    }
    clean_all
}
} else {
puts "skip: E2173-W1 E2173-W2 E2173-W3 E2173-W4 E2173-W5 E2173-W6 E2173-W7 E2173-W8 E2173-W9 E2173-W10 E2173-W11 E2173-W12 E2173-W13 these rows are of a session without a display (the --nogui arm runs them)"
group D {
    fresh ; del V1
    set r [press {ok} {xschem exit}]
    check "E2173-D1 ON A DISPLAY the last tab is asked about, as before; OK: the discard was answered, the sheet is cleared and its autosave file removed (raised; asked; the sheet; autosave files)" \
        [list [string match RAISED:* $r] [kinds] [file tail [xschem get schname]] [names]] [list 0 {box:tb.sch} untitled.sch {}]
    clean_all

    fresh ; del V1
    set b0 [md5of $TBB]
    set r [press {cancel} {xschem exit}]
    check "E2173-D2 the same, Cancel: the sheet, its edit and its autosave file are as they were (raised; asked; the sheet; `*`; autosave files; as before)" \
        [list [string match RAISED:* $r] [kinds] [file tail [xschem get schname]] [xschem get modified] [names] [expr {[md5of $TBB] eq $b0}]] \
        [list 0 {box:tb.sch} tb.sch 1 tb~.sch 1]
    clean_all
}
}

if {!$tab0} { set ::tabbed_interface 0 }

} e]} {
    puts "FAIL: the suite ABORTED -> $e : FAIL"
    puts $::errorInfo
    incr fail
}
clean_all
t_finish
