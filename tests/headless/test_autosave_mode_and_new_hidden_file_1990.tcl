# test_autosave_mode_and_new_hidden_file_1990.tcl -- issue 1990 (doc/claude/issues/1990-*.md;
# the cards `autosave-file-of-a-cell-of-mode-600-is-made-with-mode-644`, answered `cell`, and
# `link-planted-under-the-hidden-name-of-a-save-is-written-through`, answered `repair`).
#
# Before: the autosave file of a cell (and the hidden file it is written to) had the bits
# any new file gets, so the unsaved sheet of a cell of mode 600 could be read by everybody;
# and a symbolic link that stood under the hidden name of a save (or of an autosave write)
# was followed: the write emptied the file the link led to, and the link was put in the
# cell's place. Now the autosave file takes the cell's bits (write_backup(), src/save.c),
# and the hidden file is made new, for that write alone, with no link followed
# (part_open_new(), src/save.c).
#
#   M*   the autosave file's bits are the cell's, from the moment the hidden file is made;
#        a cell of mode 444: an autosave file its owner can write; a cell with no file yet:
#        as before; a file that is not this window's and is written in place; owner and
#        group as any new file's; the saved cell keeps its own bits and group
#   L*   a link under the hidden name of a save, of an autosave write, of the schematic made
#        from a symbol: never written through, never put in the file's place; a leftover
#        plain file under this process' hidden name; the hidden name of a process that lives
#   S*   the stand-in the suites use for a disk that fills during the write still fails a
#        write at the flush, once
#
# Rows read the files from disk (bits, kind, bytes) and the sheet. Seen red on the code
# before the cure: doc/claude/left_1915_batch/receipts/R9-A-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name autosave_mode_hidden_1990
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc mode {p} { if {[catch {file attributes $p -permissions} m]} { return none } ; return $m }
proc kind {p} { if {[catch {file type $p} t]} { return none } ; return $t }
proc ino {p} { file stat $p st ; return $st(ino) }
proc own {p} { file stat $p st ; return [list $st(uid) $st(gid)] }
set ::ALERTS {}
rename alert_ alert_1990
proc alert_ {args} { lappend ::ALERTS [lindex $args 0] ; return {} }
# the bench with its file's bits set, loaded
proc bench {bits} {
    fresh
    file attributes $::TB -permissions $bits
    xschem load $::TB
    xschem unselect_all
}
# the bits and the owner any new file gets in the fixture's folder
set probe [file join $scratch newfile.probe]
wfile $probe x
set NEWBITS [mode $probe]
set NEWOWN [own $probe]
file delete -force $probe
set HAVE_FULL [expr {[file exists /dev/full] && [file writable /dev/full]}]
set PART  [file join $scratch .tb.sch.[pid].part]
set BPART [file join $scratch .tb~.sch.[pid].part]
set VICT  [file join $scratch victim.txt]

group M {
    foreach bits {0600 0640 0664 0755} {
        bench $bits
        del RD
        check "M1-$bits a cell of mode $bits: its autosave file has the cell's bits, and holds the sheet" \
            [list [mode $TBB] [infile {name=RD\M}] [infile {name=R1\M}]] [list 0$bits 0 1]
    }
    # from the moment the hidden file is made: read by a trace on the variable the product asks
    # right after it has made the file (part_open_new(), src/save.c)
    bench 0600
    set ::SEEN {}
    proc ::part_seen {args} { catch {lappend ::SEEN [mode $::BPART] [kind $::BPART]} }
    trace add variable ::part_file_full_for_test read ::part_seen
    del RD
    trace remove variable ::part_file_full_for_test read ::part_seen
    check "M2 a cell of mode 0600: the hidden file the sheet is written to is a plain file that only its owner can read from the moment it is made, and nothing is left beside the cell but the autosave file" \
        [list $::SEEN [mode $TBB] [beside]] {{00600 file} 00600 tb~.sch}
    set r [down x1]
    check "M3 the write at the way down gives the same bits" [list $r [mode $TBB]] {1 00600}
    xschem go_back
    check "M4 ...and the way back up reads it: the bench with its edit and its `*`" \
        [list [at] [has RD] [xschem get modified] [mode $TBB]] {{0 tb.sch} 0 1 00600}
    check "M5 owner and group of the autosave file are those of any new file there" [own $TBB] $NEWOWN
    # the saved cell keeps its own bits through a save (issue 1974), and the autosave file goes
    catch {xschem save}
    check "M6 a save of that cell: the cell keeps its bits and its owner and group, the autosave file is gone" \
        [list [mode $TB] [own $TB] [file exists $TBB] [xschem get modified]] [list 00600 $NEWOWN 0 0]
    wfile $TB [string trimright $TB0 \n]

    # a cell this session may not write: the autosave file must stay writable for its owner
    bench 0444
    catch {xschem set readonly 0}
    del RD
    check "M7 a cell of mode 0444 (made editable in the window): the autosave file is 0644, the cell's bits and the owner's write bit" \
        [list [xschem get modified] [mode $TBB] [infile {name=RD\M}]] {1 00644 0}
    del R1
    check "M8 ...so the next edit's write is made: the file holds both edits" \
        [list [infile {name=RD\M}] [infile {name=R1\M}] [xschem get backup_ahead]] {0 0 0}
    xschem set_modify 0
    file attributes $TB -permissions 0644

    # a cell that has no file yet: the bits any new file gets, as before
    fresh
    set NONE [file join $scratch nofile.sch]
    file delete -force $NONE [file join $scratch nofile~.sch]
    catch {xschem saveas $NONE schematic}
    file delete -force $NONE
    xschem wire 2000 2000 2100 2000
    check "M9 a sheet whose cell has no file: its autosave file has the bits any new file gets there" \
        [list [file exists $NONE] [mode [file join $scratch nofile~.sch]]] [list 0 $NEWBITS]
    xschem set_modify 0
    file delete -force $NONE [file join $scratch nofile~.sch]

    # a file that is there and is not this window's is written in place (issue 1974): it stays
    # the file it is, and takes the cell's bits where it is this user's
    bench 0600
    wfile $TBB [string trimright $TB0 \n]
    file attributes $TBB -permissions 0644
    set i0 [ino $TBB]
    del RD
    check "M10 an autosave file that was there and is not this window's (mode 0644 beside a cell of mode 0600): written in place, the same file, now with the cell's bits" \
        [list [expr {[ino $TBB] == $i0}] [mode $TBB] [infile {name=RD\M}]] {1 00600 0}
    xschem set_modify 0
    file attributes $TB -permissions 0644
}

group G {
    # the cell's group: a second group of this user, where there is one
    set newgrp [file attributes $TB -group]
    set other {}
    foreach g [split [exec id -Gn]] {
        if {$g ne $newgrp && ![catch {file attributes $TB -group $g}]} { set other $g ; break }
    }
    if {$other eq {}} {
        puts "skip: G1 G2 this user is in no second group that the bench's file can be given"
    } else {
        bench 0640
        del RD
        check "G1 A CELL OF MODE 0640 IN A SECOND GROUP OF THE USER: its autosave file has that group and the cell's bits" \
            [list [expr {[file attributes $TB -group] eq $other}] [expr {[file attributes $TBB -group] eq $other}] [mode $TBB]] {1 1 00640}
        # a file that was there, in the group any new file gets, and is not this window's
        bench 0640
        wfile $TBB [string trimright $TB0 \n]
        file attributes $TBB -permissions 0644
        set i0 [ino $TBB]
        del RD
        check "G2 an autosave file that was there in another group and is not this window's: written in place, the same file, now with the cell's group and bits" \
            [list [expr {[ino $TBB] == $i0}] [expr {[file attributes $TBB -group] eq $other}] [mode $TBB] [infile {name=RD\M}]] {1 1 00640 0}
        xschem set_modify 0
    }
    fresh
    catch {file attributes $TB -group $newgrp}
    file attributes $TB -permissions 0644
}

group N {
    # the autosave file's OWN name: no link under it is followed, in place or by rename
    set OUT [file join $scratch out] ; file mkdir $OUT
    set V2 [file join $OUT victim.txt]
    fresh
    wfile $V2 "the victim's bytes" ; file attributes $V2 -permissions 0600
    set n0 [rbin $V2]
    exec ln -s $V2 $TBB
    set ::autosave_failed_said {}
    del RD
    set s $::autosave_failed_said
    puts "note: the sentence as the product says it: $s"
    check "N1 A LINK UNDER THE AUTOSAVE FILE'S NAME THAT LEADS TO A FILE ELSEWHERE, ONE EDIT: that file keeps its bytes and its bits; the link stays; the edit is made and marked, the sheet is known to be ahead of its file; the sentence names the link, and so does the status line" \
        [list [expr {[rbin $V2] eq $n0}] [mode $V2] [kind $TBB] [has RD] [xschem get modified] [xschem get backup_ahead] \
              [string match {*a symbolic link stands under its name (tb~.sch in *} $s] [xschem get statusmsg]] \
        {1 00600 link 0 1 1 1 {Autosave file not written, a link stands under its name: File > Save.}}
    set ::autosave_failed_said {}
    catch {xschem save}
    del R1
    check "N2 THE WAY OUT FOLLOWED (File > Save): saved; the link is gone and what it led to is as it was; the next edit has a plain autosave file that holds it, and nothing is said" \
        [list [regexp {name=RD\M} [rbin $TB]] [expr {[rbin $V2] eq $n0}] [mode $V2] [kind $TBB] [infile {name=R1\M}] $::autosave_failed_said] \
        {0 1 00600 file 0 {}}
    xschem set_modify 0
    wfile $TB [string trimright $TB0 \n]
    # the link leads to the cell itself
    fresh
    exec ln -s $TB $TBB
    del RD
    check "N3 A LINK UNDER THE AUTOSAVE FILE'S NAME THAT LEADS TO THE CELL ITSELF, ONE EDIT: the saved cell is byte for byte as it was, with its bits; the link stays; the edit is in the window, marked" \
        [list [expr {[rbin $TB] eq $TB0}] [mode $TB] [kind $TBB] [has RD] [xschem get modified]] {1 00644 link 0 1}
    xschem set_modify 0
    file delete -force $TBB
    # in a folder that takes no new file the write went in place, through the link
    fresh
    exec ln -s $V2 $TBB
    file attributes $scratch -permissions 0555
    if {[file writable $scratch]} {
        puts "skip: N4 a read-only folder can be written here (a privileged user)"
    } else {
        set ::autosave_failed_said {}
        del RD
        set s $::autosave_failed_said
        check "N4 THE SAME LINK IN A FOLDER THAT TAKES NO NEW FILE: nothing is written in place through it: the file it leads to keeps its bytes and its bits (0600, not the cell's); the sentence names the link and does not say that a save removes it" \
            [list [expr {[rbin $V2] eq $n0}] [mode $V2] [kind $TBB] [string match {*a symbolic link stands under its name*} $s] \
                  [string match {*the save removes the link*} $s]] {1 00600 link 1 0}
    }
    file attributes $scratch -permissions 0755
    xschem set_modify 0
    file delete -force $TBB
    # what must stay as it was: a link put there after this window's own file, and a link that leads nowhere
    fresh
    del RD
    file delete -force $TBB ; exec ln -s $V2 $TBB
    del R1
    check "N5 A LINK PUT UNDER THE NAME WHERE THIS WINDOW'S OWN FILE STOOD: replaced by a plain file that holds the sheet; what it led to keeps its bytes and its bits" \
        [list [kind $TBB] [infile {name=R1\M}] [expr {[rbin $V2] eq $n0}] [mode $V2]] {file 0 1 00600}
    xschem set_modify 0
    fresh
    exec ln -s [file join $OUT nothing-there] $TBB
    del RD
    check "N6 A LINK THAT LEADS NOWHERE: replaced by a plain file that holds the sheet; nothing is made where it led" \
        [list [kind $TBB] [infile {name=RD\M}] [file exists [file join $OUT nothing-there]]] {file 0 0}
    xschem set_modify 0
    fresh
    file delete -force $OUT
}

group L {
    # a link under the hidden name of a save
    fresh
    wfile $VICT "the victim's bytes"
    set v0 [rbin $VICT]
    del RD
    file delete -force $PART ; file link -symbolic $PART $VICT
    set ::ALERTS {}
    set r [catch {xschem save} e]
    check "L1 A LINK UNDER THE HIDDEN NAME OF A SAVE: the file it leads to is byte for byte as it was; the cell is a plain file that holds the edit; saved, nothing said, no hidden file left" \
        [list [expr {[rbin $VICT] eq $v0}] [kind $TB] [regexp {name=RD\M} [rbin $TB]] [regexp {name=R1\M} [rbin $TB]] \
              [xschem get modified] [llength $::ALERTS] [beside]] {1 file 0 1 0 0 {}}
    catch {file delete -force $TB} ; wfile $TB [string trimright $TB0 \n]
    wfile $VICT "the victim's bytes"
    # ...of an autosave write
    fresh
    file delete -force $BPART ; file link -symbolic $BPART $VICT
    del RD
    check "L2 A LINK UNDER THE HIDDEN NAME OF THE AUTOSAVE FILE: the file it leads to is as it was; the autosave file is a plain file that holds the edit; nothing else beside the cell" \
        [list [expr {[rbin $VICT] eq $v0}] [kind $TBB] [infile {name=RD\M}] [infile {name=R1\M}] [beside]] {1 file 0 1 tb~.sch}
    xschem set_modify 0
    # a plain file left under this process' hidden name: not written into, replaced by a new file
    fresh
    wfile $PART "left over"
    file link -hard $VICT.second $PART
    del RD
    catch {xschem save}
    check "L3 A PLAIN FILE LEFT UNDER THIS PROCESS' HIDDEN NAME: not written into (its second name still holds what it held); saved; no hidden file left" \
        [list [string trim [rbin $VICT.second]] [regexp {name=RD\M} [rbin $TB]] [xschem get modified] [beside]] {{left over} 0 0 {}}
    file delete -force $VICT.second
    wfile $TB [string trimright $TB0 \n]
    # the hidden name of a process that lives is never touched (issue 1958's rule)
    fresh
    wfile $VICT "the victim's bytes"
    set live [file join $scratch .tb.sch.1.part]
    file delete -force $live ; file link -symbolic $live $VICT
    del RD
    catch {xschem save}
    check "L4 THE HIDDEN NAME OF A PROCESS THAT LIVES: left where it is, and what it leads to is as it was; the save is made" \
        [list [kind $live] [expr {[rbin $VICT] eq $v0}] [xschem get modified] [regexp {name=RD\M} [rbin $TB]]] {link 1 0 0}
    file delete -force $live
    wfile $TB [string trimright $TB0 \n]
    # a folder under the hidden name cannot be cleared: the save is refused, nothing is removed
    fresh
    file mkdir $PART
    wfile [file join $PART keep] x
    del RD
    set ::ALERTS {}
    catch {xschem save}
    check "L5 A FOLDER UNDER THE HIDDEN NAME: nothing in it is removed; the save is refused with one alert, the saved file is byte for byte as it was, the edit and its `*` stay" \
        [list [file exists [file join $PART keep]] [llength $::ALERTS] [expr {[rbin $TB] eq $TB0}] [has RD] [xschem get modified]] {1 1 1 0 1}
    file delete -force $PART
    xschem set_modify 0
    # the name swapped for a link AFTER the hidden file is made, while the sheet is written: the
    # swap is made by a trace on the variable the product asks right after it has made the
    # file (part_open_new(), src/save.c). What stands under the name then is not the file that
    # was made: it is neither given bits nor put in the cell's place
    proc ::part_swap {args} {
        trace remove variable ::part_file_full_for_test read ::part_swap
        catch { file delete -force $::SWAP ; file link -symbolic $::SWAP $::VICT }
    }
    fresh
    wfile $VICT "the victim's bytes"
    file attributes $VICT -permissions 0600
    del RD
    set a0 [rbin $TBB]
    set ::SWAP $PART
    trace add variable ::part_file_full_for_test read ::part_swap
    set ::ALERTS {}
    catch {xschem save}
    catch {trace remove variable ::part_file_full_for_test read ::part_swap}
    check "L6 THE HIDDEN NAME SWAPPED FOR A LINK WHILE THE SAVE WRITES: the link is not put in the cell's place and what it leads to keeps its bytes and its bits; the cell is the plain file it was, byte for byte; the save is said to have failed (one alert), the edit, its `*` and the autosave file stay; nothing hidden is left" \
        [list [expr {[rbin $VICT] eq $v0}] [mode $VICT] [kind $TB] [expr {[rbin $TB] eq $TB0}] [llength $::ALERTS] \
              [has RD] [xschem get modified] [expr {[file exists $TBB] && [rbin $TBB] eq $a0}] [beside]] {1 00600 file 1 1 0 1 1 tb~.sch}
    catch {file delete -force $TB $PART} ; wfile $TB [string trimright $TB0 \n]
    xschem set_modify 0
    # the same at an autosave write
    fresh
    del RD
    set a0 [rbin $TBB]
    set ::SWAP $BPART
    trace add variable ::part_file_full_for_test read ::part_swap
    del R1
    catch {trace remove variable ::part_file_full_for_test read ::part_swap}
    check "L7 THE SAME AT AN AUTOSAVE WRITE: the autosave file is the plain file of the last good write, byte for byte, and not the link; what the link leads to is as it was; the sheet is known to be ahead of its file; nothing hidden is left" \
        [list [expr {[rbin $VICT] eq $v0}] [kind $TBB] [expr {[kind $TBB] eq {file} && [rbin $TBB] eq $a0}] [has R1] [xschem get backup_ahead] [beside]] \
        {1 file 1 0 1 tb~.sch}
    xschem set_modify 0
    catch {file delete -force $TBB $BPART}
    file delete -force $VICT
}

group S {
    if {!$HAVE_FULL} {
        puts "skip: S1 S2 no /dev/full on this machine to stand in for a full disk"
    } else {
        fresh
        del RD
        set a0 [rbin $TBB]
        set ::part_file_full_for_test $PART
        set ::ALERTS {}
        catch {xschem save}
        check "S1 THE STAND-IN FOR A DISK THAT FILLS DURING THE WRITE: the save fails at the flush: one alert, the saved file byte for byte as it was, the edit, its `*` and the autosave file stay, no hidden file left; and it is spent" \
            [list [llength $::ALERTS] [expr {[rbin $TB] eq $TB0}] [has RD] [xschem get modified] \
                  [expr {[rbin $TBB] eq $a0}] [beside] [info exists ::part_file_full_for_test]] {1 1 0 1 1 tb~.sch 0}
        set ::ALERTS {}
        catch {xschem save}
        check "S2 the save after it is made" [list [llength $::ALERTS] [xschem get modified] [regexp {name=RD\M} [rbin $TB]]] {0 0 0}
        wfile $TB [string trimright $TB0 \n]
    }
}

rename alert_ {}
rename alert_1990 alert_
finish
