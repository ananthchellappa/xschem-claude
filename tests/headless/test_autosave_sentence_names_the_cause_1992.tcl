# test_autosave_sentence_names_the_cause_1992.tcl -- issue 1992 (doc/claude/issues/1992-*.md;
# the cards `sentence-for-a-read-only-autosave-file-names-a-full-disk-or-a-folder-that-takes-
# no-file`, answered `repair`, and `read-only-autosave-file-blamed-on-another-session-at-new-
# tab`, answered `words`).
#
# Before: the sentence at the first edit whose autosave file could not be written gave two
# causes whatever had happened ("the disk is full, or the folder takes no file"), also for an
# autosave file that was itself read-only in a folder that takes files. And with that file
# read-only, the Descend form's New tab and File > Open selected schematic in new window were
# refused in words about another xschem session that is not there. Now the sentence names
# the cause write_backup() measured (src/save.c; autosave_failed_words, src/xschem.tcl), and
# the two doors' refusal says that the autosave file cannot be written and names File > Save
# (descend_carry_check(), src/save.c).
#
#   W*   the sentence and its short form for: a read-only autosave file, a disk that fills, a
#        folder that takes no new file, a name that cannot be made; each way out followed
#   D*   the two doors with the bench's autosave file read-only: the refusal's words, the
#        window as it was, the way out followed; and the refusal that must stay: a file that
#        is another session's
#   J*   the join with issue 1999: the question a quiet walk of the product asks before it
#        writes the autosave file (`xschem backup foreign`, quiet_walk_refusal) only reads;
#        beside a file that another tab of THIS session holds it answers nothing and the walk
#        does what it did before the question was there; beside another session's file it
#        answers the way down's sentence
#
# Rows read the sentence as the product says it, the status line, and after the way out the
# file from disk. Seen red on the code before the cure:
# doc/claude/left_1915_batch/receipts/R9-A-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name autosave_cause_1992
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc sel {nm} { xschem unselect_all ; xschem select instance [idx $nm] }
proc in {s what} { expr {[string first $what $s] >= 0} }
set ::said {}
if {[info commands ciw_echo] ne {}} { rename ciw_echo ciw_echo_1992 }
proc ciw_echo {args} { lappend ::said [lindex $args 0] ; return }
proc said {pat} { return [llength [lsearch -all -regexp $::said $pat]] }
set ::boxes 0
foreach b {alert_ tk_messageBox} {
    if {[info commands $b] ne {}} {
        rename $b ${b}_1992
        proc $b {args} { incr ::boxes ; return ok }
    }
}
set HAVE_FULL [expr {[file exists /dev/full] && [file writable /dev/full]}]
set BPART [file join $scratch .tb~.sch.[pid].part]
# what a refusal must leave: level and sheet, the count of devices, the `*`, the autosave file
proc stands {} {
    list [at] [xschem get instances] [xschem get modified] \
        [expr {[file exists $::TBB] ? [rbin $::TBB] : {nofile}}] [beside]
}

group W {
    # the autosave file itself read-only, in a folder that takes files
    fresh
    del RD
    file attributes $TBB -permissions 0444
    if {[file writable $TBB]} {
        puts "skip: W1 W2 W3 a read-only file can be written here (a privileged user)"
        file attributes $TBB -permissions 0644
    } else {
        set ::autosave_failed_said {} ; set ::said {}
        del R1
        set s $::autosave_failed_said
        puts "note: the sentence as the product says it: $s"
        check "W1 THE AUTOSAVE FILE IS READ-ONLY IN A FOLDER THAT TAKES FILES: the sentence names that file as read-only, and neither a full disk nor a folder that takes no file" \
            [list [in $s {'tb.sch': the autosave file of this edit could not be written: tb~.sch in }] [in $s { is read-only.}] \
                  [in $s {disk is full}] [in $s {takes no}] [in $s {To keep them: File > Save}]] {1 1 0 0 1}
        check "W2 ...its short form stands in the status line; on a display the Command window got the sentence once" \
            [list [xschem get statusmsg] [expr {$GUI ? [said {the autosave file of this edit could not be written}] : 1}]] \
            [list {Autosave file is read-only: File > Save.} 1]
        # the way out the sentence names, followed
        set r [catch {xschem save}]
        set ::autosave_failed_said {}
        del V1
        check "W3 THE WAY OUT FOLLOWED (File > Save): saved, the read-only file is gone; the next edit has its autosave file again, which holds it, and nothing is said" \
            [list $r [regexp {name=R1\M} [rbin $TB]] [file exists $TBB] [file writable $TBB] [infile {name=V1\M}] \
                  [xschem get backup_ahead] $::autosave_failed_said] {0 0 1 1 0 0 {}}
        xschem set_modify 0
        wfile $TB [string trimright $TB0 \n]
        # the other way out the sentence names, followed: the file made writable, the next edit
        fresh
        del RD
        file attributes $TBB -permissions 0444
        del R1
        check "W3a (the state before the other way out) the sheet is ahead of its autosave file, which does not hold the second edit" \
            [list [xschem get backup_ahead] [infile {name=RD\M}] [infile {name=R1\M}]] {1 0 1}
        file attributes $TBB -permissions 0644
        set ::autosave_failed_said {}
        del V1
        check "W3b THE OTHER WAY OUT FOLLOWED (the file made writable, then the next edit): the file holds all three edits, the sheet is not ahead of it, nothing is said" \
            [list [infile {name=RD\M}] [infile {name=R1\M}] [infile {name=V1\M}] [xschem get backup_ahead] $::autosave_failed_said] {0 0 0 0 {}}
        xschem set_modify 0
    }

    # a disk that fills during the write (the suites' stand-in, part_open_new(), src/save.c)
    if {!$HAVE_FULL} {
        puts "skip: W4 no /dev/full on this machine to stand in for a full disk"
    } else {
        fresh
        set ::part_file_full_for_test $BPART
        set ::autosave_failed_said {}
        del RD
        set s $::autosave_failed_said
        puts "note: the sentence as the product says it: $s"
        check "W4 THE DISK FILLS DURING THE WRITE: the sentence names the full disk (or a quota), and neither a read-only file nor a folder that takes no file" \
            [list [in $s {the autosave file of this edit could not be written in }] [in $s {: the disk is full, or a quota stops the write.}] \
                  [in $s {read-only}] [in $s {takes no}] \
                  [xschem get statusmsg]] [list 1 1 0 0 {Autosave file not written: File > Save, or Save as into a folder with room.}]
        xschem set_modify 0
        # a sheet larger than the buffer the write goes through: the write fails before the
        # flush, and the cause is still the one that holds
        fresh
        xschem text 900 -900 0 0 [string repeat {pad } 60000] {} 0.2 1
        xschem unselect_all
        catch {xschem save}
        set big [file size $TB]
        set ::part_file_full_for_test $BPART
        set ::autosave_failed_said {}
        del RD
        set s $::autosave_failed_said
        check "W4b THE SAME WITH A SHEET OF MORE THAN 200 000 BYTES (the write fails before the flush): the sentence still names the full disk, and no other cause" \
            [list [expr {$big > 200000}] [in $s {: the disk is full, or a quota stops the write.}] [in $s {the system says}] [in $s {read-only}]] {1 1 0 0}
        xschem set_modify 0
        wfile $TB [string trimright $TB0 \n]
    }

    # a folder that takes no new file, and no autosave file to write into
    fresh
    file attributes $scratch -permissions 0555
    if {[file writable $scratch]} {
        puts "skip: W5 W6 a read-only folder can be written here (a privileged user)"
        file attributes $scratch -permissions 0755
    } else {
        set ::autosave_failed_said {}
        del RD
        set s $::autosave_failed_said
        puts "note: the sentence as the product says it: $s"
        check "W5 THE FOLDER TAKES NO NEW FILE: the sentence names the folder, and neither a full disk nor a read-only autosave file" \
            [list [in $s {the autosave file of this edit could not be written: the folder }] [in $s { takes no new file (it is read-only).}] \
                  [in $s {disk is full}] [in $s {tb~.sch}] [xschem get statusmsg]] \
            [list 1 1 0 0 {Autosave file not written, folder read-only: File > Save, or Save as.}]
        set r [catch {xschem save}]
        check "W6 THE WAY OUT FOLLOWED (File > Save; the cell's own file can be written): saved in place, unmarked" \
            [list $r [xschem get modified] [regexp {name=RD\M} [rbin $TB]]] {0 0 0}
        file attributes $scratch -permissions 0755
        wfile $TB [string trimright $TB0 \n]
    }

    # the name of the hidden file cannot be made, and neither of the three is the cause
    fresh
    file mkdir $BPART
    set ::autosave_failed_said {}
    del RD
    set s $::autosave_failed_said
    puts "note: the sentence as the product says it: $s"
    check "W7 ANOTHER CAUSE (a folder stands under the hidden file's name): the sentence gives what the system said, and none of the three causes" \
        [list [in $s {the autosave file of this edit could not be written in }] [regexp {\(the system says: [^)]+\)} $s] \
              [in $s {disk is full}] [in $s {read-only}] [in $s {takes no}] \
              [xschem get statusmsg]] [list 1 1 0 0 0 {Autosave file not written: File > Save, or File > Save as.}]
    file delete -force $BPART
    xschem set_modify 0

    # the file read-only AND its folder takes no file: a save cannot take the file away, and
    # the sentence does not say that it does
    fresh
    del RD
    file attributes $TBB -permissions 0444
    file attributes $scratch -permissions 0555
    if {[file writable $scratch] || [file writable $TBB]} {
        puts "skip: W8 a read-only folder or file can be written here (a privileged user)"
    } else {
        set ::autosave_failed_said {}
        del R1
        set s $::autosave_failed_said
        puts "note: the sentence as the product says it: $s"
        check "W8 THE AUTOSAVE FILE READ-ONLY IN A FOLDER THAT TAKES NO FILE: the sentence names the read-only file and File > Save, and does not say that the save removes that file" \
            [list [in $s { is read-only.}] [in $s {the save removes that file}] \
                  [in $s {To keep them: File > Save; or make that file writable, and the next edit writes it.}]] {1 0 1}
    }
    file attributes $scratch -permissions 0755
    catch {file attributes $TBB -permissions 0644}
    xschem set_modify 0

    # one failure, one cause: the way down after an edit on a full disk names the full disk too
    if {!$HAVE_FULL} {
        puts "skip: W9 no /dev/full on this machine to stand in for a full disk"
    } else {
        fresh
        set ::part_file_full_for_test $BPART
        del RD
        set ::part_file_full_for_test $BPART
        set ::descend_refused_msg {} ; set ::descend_refused_brief {}
        sel x1
        set r [xschem descend]
        puts "note: the refusal as the product says it: $::descend_refused_msg"
        check "W9 THE WAY DOWN AFTER AN EDIT ON A FULL DISK: refused, and its sentence names the full disk as the edit's sentence did, not a file or a folder to be made writable" \
            [list $r [xschem get descend_error] [in $::descend_refused_msg {the disk is full, or a quota stops the write}] \
                  [in $::descend_refused_msg {make that file and its folder writable}] $::descend_refused_brief] \
            {0 autosave-write-failed 1 0 {Not going down: disk full. Free some space, or File > Save as into another library.}}
        unset -nocomplain ::part_file_full_for_test
        xschem set_modify 0
    }

    # a folder under the autosave file's own name: its cause is said, and said once
    fresh
    file mkdir $TBB
    set ::autosave_failed_said {}
    del RD
    set s $::autosave_failed_said
    puts "note: the sentence as the product says it: $s"
    catch {xschem save}
    set ::autosave_failed_said {}
    del R1
    check "W10 A FOLDER UNDER THE AUTOSAVE FILE'S NAME: the sentence names it and none of the other causes; a save cannot take it away, and the edit after the save does not say the sentence again" \
        [list [string match {*a folder stands under its name (tb~.sch in *} $s] [regexp {disk is full|read-only|takes no} $s] \
              [xschem get modified] [file isdirectory $TBB] $::autosave_failed_said] {1 0 1 1 {}}
    xschem set_modify 0
    file delete -force $TBB
    wfile $TB [string trimright $TB0 \n]
}
# whatever a row of group W left, the fixture's folder takes files again
catch {file attributes $scratch -permissions 0755}

group D {
    set ::tabbed_interface 1
    set BLK [file join $scratch blk.sch]
    set BRIEF {Not going down: File > Save first (autosave file not writable).}
    set WHOLE {^Descend: not going down\. 'tb\.sch' has unsaved edits and its autosave file cannot be written \(.*tb~\.sch\): File > Save first}
    set OTHERS {another xschem session|save the other session}
    foreach {row door} {D1 form D3 menu} {
        fresh
        xschem wire 2000 2000 2100 2000
        file attributes $TBB -permissions 0444
        if {[file writable $TBB]} {
            puts "skip: $row the autosave file is writable although read-only (a privileged user)"
            catch {file attributes $TBB -permissions 0644}
            continue
        }
        set w0 [llength [xschem windows]] ; set ::descend_refused_brief {} ; set ::descend_refused_msg {}
        set ::said {} ; set ::boxes 0
        set before [stands]
        sel x1
        if {$door eq {form}} {
            set r [hi_descend_newwin x1 [list schematic schematic $BLK] tab 1 edit]
            set name "the Descend form's New tab"
            set WHOLE {^Descend: not going down\. 'tb\.sch' has unsaved edits and its autosave file cannot be written \(.*tb~\.sch\): File > Save first}
        } else {
            set r [open_sub_schematic x1]
            set name "File > Open selected schematic in new window"
            # issue 2075: the first words name the door the hand used
            set WHOLE {^Open in new window: not going down\. 'tb\.sch' has unsaved edits and its autosave file cannot be written \(.*tb~\.sch\): File > Save first}
        }
        puts "note: the status line as the product says it: [xschem get statusmsg]"
        puts "note: the Command window's sentence: $::descend_refused_msg"
        check "$row THE BENCH'S AUTOSAVE FILE READ-ONLY, $name ON A GOOD BLOCK: refused; the status line of the window the user is back on says that the autosave file cannot be written and names File > Save first; no word of another session, there or in the whole sentence, which names the file" \
            [list $r [xschem get statusmsg] [regexp $OTHERS [xschem get statusmsg]] \
                  [regexp $WHOLE $::descend_refused_msg] [regexp $OTHERS $::descend_refused_msg] \
                  [expr {$GUI ? [said $OTHERS] : 0}]] [list 0 $BRIEF 0 1 0 0]
        check "[string map {1 2 3 4} $row] ...no tab is left, no box was put up, and the bench is as it was: its level, its devices, its `*`, its autosave file byte for byte, the block selected" \
            [list [expr {[llength [xschem windows]] - $w0}] $::boxes [expr {[stands] eq $before}] \
                  [lindex [xschem selected_set] 0]] {0 0 1 x1}
        catch {file attributes $TBB -permissions 0644}
        xschem set_modify 0
    }
    # the way out the refusal names, followed in the window the user is back on
    fresh
    xschem wire 2000 2000 2100 2000
    file attributes $TBB -permissions 0444
    if {[file writable $TBB]} {
        puts "skip: D5 the autosave file is writable although read-only (a privileged user)"
    } else {
        sel x1
        set r0 [hi_descend_newwin x1 [list schematic schematic $BLK] tab 1 edit]
        set rs [catch {xschem save}]
        set w0 [llength [xschem windows]]
        sel x1
        set r1 [hi_descend_newwin x1 [list schematic schematic $BLK] tab 1 edit]
        check "D5 THE WAY OUT FOLLOWED (File > Save, then New tab again): saved, the read-only autosave file is gone, and the block opens in a new tab" \
            [list $r0 $rs [regexp {^N 2000 2000 2100 2000 } [rbin $TB]] $r1 [expr {[llength [xschem windows]] - $w0}] \
                  [file tail [xschem get schname]]] {0 0 0 1 1 blk.sch}
        set new [xschem get current_win_path]
        if {$new ne {.drw}} {
            xschem set_modify 0
            catch {xschem new_schematic destroy $new}
            catch {xschem new_schematic switch .drw}
        }
        wfile $TB [string trimright $TB0 \n]
    }
    catch {file attributes $TBB -permissions 0644}
    xschem set_modify 0
    # the other way out the whole sentence names: the file made writable, then the door again
    fresh
    xschem wire 2000 2000 2100 2000
    file attributes $TBB -permissions 0444
    if {[file writable $TBB]} {
        puts "skip: D8 the autosave file is writable although read-only (a privileged user)"
    } else {
        sel x1
        set r0 [hi_descend_newwin x1 [list schematic schematic $BLK] tab 1 edit]
        file attributes $TBB -permissions 0644
        set w0 [llength [xschem windows]]
        sel x1
        set r1 [hi_descend_newwin x1 [list schematic schematic $BLK] tab 1 edit]
        check "D8 THE OTHER WAY OUT FOLLOWED (the file made writable, then New tab again): the block opens in a new tab, and the bench's autosave file holds its edit" \
            [list $r0 $r1 [expr {[llength [xschem windows]] - $w0}] [file tail [xschem get schname]] [infile {^N 2000 2000 2100 2000 }]] {0 1 1 blk.sch 1}
        set new [xschem get current_win_path]
        if {$new ne {.drw}} {
            xschem set_modify 0
            catch {xschem new_schematic destroy $new}
            catch {xschem new_schematic switch .drw}
        }
    }
    catch {file attributes $TBB -permissions 0644}
    xschem set_modify 0

    # another tab of this session on the same bench, with an edit of its own: the way down
    # from it is refused in words about that tab
    if {!$GUI} {
        puts "skip: D9 D10 a second tab on the same bench is opened only on a display"
    } else {
        foreach {row state} {D9 read-only D10 autosave-off} {
            fresh
            del RD
            set w0 [xschem get current_win_path]
            if {$state eq {read-only}} { file attributes $TBB -permissions 0444 }
            xschem new_schematic create {} $TB 0
            set w1 [xschem get current_win_path]
            if {$state eq {autosave-off}} { set ::autosave_backup 0 }
            del R1
            set ::autosave_backup 1
            set ::descend_refused_msg {} ; set ::descend_refused_brief {}
            sel x1
            set r [xschem descend]
            if {$row eq {D9}} { puts "note: the refusal as the product says it: $::descend_refused_msg" }
            check "$row A SECOND TAB ON THE SAME BENCH WITH AN EDIT OF ITS OWN (the first tab's autosave file $state), THE WAY DOWN FROM THE SECOND TAB: refused in words about the other tab of this session, not about another xschem session, and not with File > Save first alone" \
                [list [expr {$w1 ne $w0}] $r [xschem get descend_error] [regexp {another tab or window of this session} $::descend_refused_msg] \
                      [regexp {another xschem session} $::descend_refused_msg] $::descend_refused_brief] \
                [list 1 0 foreign-autosave-file 1 0 {Not going down: save in the other tab and Reload here, or close it and Save here.}]
            xschem set_modify 0
            if {$w1 ne $w0} { catch {xschem new_schematic destroy $w1} ; catch {xschem new_schematic switch $w0} }
            xschem set_modify 0
            catch {file attributes $TBB -permissions 0644}
        }
    }

    # the refusal that must stay: a file beside the bench that is another session's
    fresh
    set ::autosave_backup 0
    xschem wire 2000 2000 2100 2000
    set ::autosave_backup 1
    wfile $TBB "$head\nC {devices/res} 900 900 0 0 {name=ROTHER value=1}"
    set o0 [rbin $TBB]
    set ::descend_refused_brief {}
    sel x1
    set r [xschem descend]
    check "D6 AN AUTOSAVE FILE THAT IS ANOTHER SESSION'S (no window of this one wrote it): the way down is refused as before, in the words about the other session, and the file is as it was" \
        [list $r [xschem get descend_error] [regexp $OTHERS $::descend_refused_brief] [expr {[rbin $TBB] eq $o0}]] \
        {0 foreign-autosave-file 1 1}
    file attributes $TBB -permissions 0444
    set ::descend_refused_brief {}
    sel x1
    set r [xschem descend]
    check "D7 ...and the same when that file is read-only: still the other session's, not this one's" \
        [list $r [xschem get descend_error] [regexp $OTHERS $::descend_refused_brief] [expr {[rbin $TBB] eq $o0}]] \
        {0 foreign-autosave-file 1 1}
    catch {file attributes $TBB -permissions 0644}
    file delete -force $TBB
    xschem set_modify 0
}

# ── J: THE WALK'S QUESTION BESIDE A FILE THAT IS NOT THIS WINDOW'S ──────────────
# The product's quiet walks (the traversal, SKY130 > Create FET .save file, Simulation > Graphs
# > Create device OP .save file, ASE-L's netlist) and the doors into a new tab ask `xschem
# backup foreign` before they write the sheet's autosave file (quiet_walk_refusal,
# newwin_foreign_refusal, src/xschem.tcl; carry_check() with walk set, src/save.c). The
# question reads only. A file that another tab or window of this session holds is not
# another session's: no walk is refused for it, and the tab a door opened is still told about
# the file that cannot be written at its next way down.
group J {
    set ::tabbed_interface 1
    set BRIEF {Not going down: File > Save first (autosave file not writable).}
    set TABWORDS {another tab or window of this session}
    set WALKS {tb.sch has unsaved edits, and the autosave backup is off or its file does not hold these edits.*Save the sheet first (File > Save), then run it again.*}
    proc tab_gone {w0 w1} {
        if {$w1 ne $w0} {
            catch {xschem new_schematic switch $w1}
            xschem set_modify 0
            catch {xschem new_schematic destroy $w1}
            catch {xschem new_schematic switch $w0}
        }
        xschem set_modify 0
        catch {file attributes $::TBB -permissions 0644}
    }
    if {!$GUI} {
        puts "skip: J1 J2 J3 J4 J5 a second tab on the same bench is opened only on a display"
    } else {
        # a second tab with an edit of its own that the file does not hold (made with the
        # autosave off); the first tab's file can be written
        fresh
        del RD
        set w0 [xschem get current_win_path]
        set a0 [rbin $TBB]
        xschem new_schematic create {} $TB 0
        set w1 [xschem get current_win_path]
        set ::autosave_backup 0 ; del R1 ; set ::autosave_backup 1
        set q [xschem backup foreign {This command}]
        check "J1 A SECOND TAB WITH AN EDIT OF ITS OWN BESIDE THE FIRST TAB'S AUTOSAVE FILE, THE WALK'S QUESTION: it answers nothing (the file is this session's), and the file is the first tab's, byte for byte" \
            [list [expr {$w1 ne $w0}] $q [expr {[rbin $TBB] eq $a0}] [beside]] [list 1 {} 1 tb~.sch]
        set ::descend_refused_msg {}
        sel x1 ; set r [xschem descend] ; xschem unselect_all
        check "J2 ...and the user's own way down from that tab is still refused in the words about the other tab, the file as it was" \
            [list $r [xschem get descend_error] [regexp $TABWORDS $::descend_refused_msg] [expr {[rbin $TBB] eq $a0}]] \
            {0 foreign-autosave-file 1 1}
        set why [quiet_walk_refusal]
        check "J3 ...and a quiet walk from that tab is not refused, as before the question was there: its own write puts this tab's sheet into the file (R1 gone, RD there), and the tab is as it was" \
            [list $why [infile {name=R1\M}] [infile {name=RD\M}] [at] [has R1] [has RD] [xschem get modified]] \
            [list {} 0 1 {0 tb.sch} 0 1 1]
        tab_gone $w0 $w1

        # the same with the first tab's file read-only: the walk says its OWN sentence
        fresh
        del RD
        set w0 [xschem get current_win_path]
        file attributes $TBB -permissions 0444
        if {[file writable $TBB]} {
            puts "skip: J4 J5 the autosave file is writable although read-only (a privileged user)"
        } else {
            set a0 [rbin $TBB]
            xschem new_schematic create {} $TB 0
            set w1 [xschem get current_win_path]
            del R1
            set q [xschem backup foreign {This command}]
            set why [quiet_walk_refusal]
            check "J4 THE SAME WITH THE FIRST TAB'S FILE READ-ONLY: the question answers nothing, the walk is refused in its own words (File > Save first), not in words about another tab or session, and the file is as it was" \
                [list $q [string match $WALKS $why] [regexp "$TABWORDS|another xschem session" $why] [expr {[rbin $TBB] eq $a0}] \
                      [at] [has R1] [xschem get modified]] [list {} 1 0 1 {0 tb.sch} 0 1]
            tab_gone $w0 $w1

            # the tab a door opens beside the sheet: it took the sheet from the first tab's
            # file (newwin_restore_unsaved: `xschem load_backup`) and holds no edit of its own
            fresh
            del RD
            set w0 [xschem get current_win_path]
            file attributes $TBB -permissions 0444
            set a0 [rbin $TBB]
            xschem new_schematic create {} $TB 0
            set w1 [xschem get current_win_path]
            xschem load_backup $TB
            set took [list [has RD] [xschem get modified]]
            set ::autosave_failed_said {} ; set ::said {}
            set q [xschem backup foreign {This command}]
            set quiet [list $::autosave_failed_said [llength $::said]]
            set ::descend_refused_msg {} ; set ::descend_refused_brief {}
            sel x1 ; set r [xschem descend] ; xschem unselect_all
            check "J5 THE TAB A DOOR OPENED BESIDE THE SHEET, ITS FILE READ-ONLY, THE WALK'S QUESTION AND THEN THE WAY DOWN: the question answers nothing, writes nothing and says nothing; the way down after it still names the file that cannot be written and File > Save first, not another tab" \
                [list $took $q $quiet [expr {[rbin $TBB] eq $a0}] $r [xschem get descend_error] $::descend_refused_brief \
                      [regexp $TABWORDS $::descend_refused_msg]] \
                [list {0 1} {} {{} 0} 1 0 autosave-write-failed $BRIEF 0]
            tab_gone $w0 $w1
        }
        catch {file attributes $TBB -permissions 0644}
    }

    # another SESSION's file (no window of this one wrote it): the question answers the way
    # down's sentence, and nothing is written
    fresh
    set ::autosave_backup 0
    xschem wire 2000 2000 2100 2000
    set ::autosave_backup 1
    wfile $TBB "$head\nC {devices/res} 900 900 0 0 {name=ROTHER value=1}"
    set o0 [rbin $TBB]
    set before [stands]
    set q [xschem backup foreign {This command}]
    set why [quiet_walk_refusal]
    puts "note: the walk's refusal beside another session's file, as said: $q"
    check "J6 BESIDE ANOTHER SESSION'S AUTOSAVE FILE, THE WALK'S QUESTION: the way down's sentence about the other session, which ends with what a save here would do to that session's edits; the walk says the same; the file and the window are as they were" \
        [list [regexp {^This command: not going down\. 'tb\.sch' has unsaved edits, and the autosave file beside it \(tb~\.sch\) is not this session's: another xschem session} $q] \
              [regexp {removes its autosave file, and its edits are then in no file\. Nothing was changed\.$} $q] \
              [expr {$why eq $q}] [expr {[rbin $TBB] eq $o0}] [expr {[stands] eq $before}]] {1 1 1 1 1}
    file attributes $TBB -permissions 0444
    set q [xschem backup foreign {This command}]
    check "J7 ...and the same when that file is read-only" \
        [list [regexp {another xschem session} $q] [expr {[rbin $TBB] eq $o0}] [expr {[stands] eq $before}]] {1 1 1}
    catch {file attributes $TBB -permissions 0644}
    file delete -force $TBB
    xschem set_modify 0
}

finish
