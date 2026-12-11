# test_save_looks_at_the_name_once_more_2036.tcl -- issue 2036 (doc/claude/issues/2036-*.md; the
# cards `link-swapped-in-at-the-last-instant-of-a-save-and-the-save-is-called-good`, answered
# `look`, and `build-on-another-unix-two-feature-level-lines-without-effect-and-a-silent-
# fallback`, answered `loud`).
#
# Before: a save writes a hidden file beside the cell and renames it into the cell's place. A
# link put under the hidden name between the last look at it and the rename was renamed into
# place: the cell was then a link to a file elsewhere, the file that was written was gone, and
# the save answered 1 and took the `*` off. Now the cell's name is asked once more, after the
# rename, whether it leads to the file this save made (save_name_holds_it(), src/save.c): when
# it does not, the save answers 0, the `*`, the autosave file and the window's name stay, one
# alert says so, and nothing is removed or written.
#
# THE SWAP IS MADE AT THAT VERY CALL, by a read trace on the variable the look reads first
# (::save_last_look_for_test, the checks' door; issue 1990's checks swap in the same way).
#
#   L*   the name swapped for a link, for another file, taken away; the cure the alert names;
#        a door that asks; a Save as; and what is saved as before: a cell that is the user's
#        own link, a file with a second name, the autosave write
#   B*   the build: no fallback gives the flag that refuses a link the value 0, the build stops
#        there instead; the two older lines that asked for a feature level are out
#   Z2219-*  issue 2219 (doc/claude/issues/2219-*.md): the two looks told "the file this save
#        made" by its device and file number after the file was closed. A number is free the
#        moment the last name and the last descriptor are gone, and the next file made in the
#        folder can be given it: a file put under the name by delete and create could have the
#        written file's number, and the save was called good. The rows FORCE that order (the
#        lower free numbers are taken first, take_below), prove on a file nobody holds that
#        this disk hands the number over (reuse_shown; `skip:` where it does not), and read
#        the answer, the `*` and the files. Z2219-6: a rename that is refused while the made
#        file is held open is tried once more with the file let go. Seen red:
#        receipts/R12-Z-fix.md.
#
# Rows read the answer, the `*`, and the FILES from the disk. Seen red on the code before the
# cure: doc/claude/left_1915_batch/receipts/R10-C-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name save_last_look_2036
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc kind {p} { if {[catch {file type $p} t]} { return none } ; return $t }
proc restore {} { catch {file delete -force $::TB} ; wfile $::TB [string trimright $::TB0 \n] }
set ::ALERTS {}
rename alert_ alert_2036
proc alert_ {args} { lappend ::ALERTS [lindex $args 0] ; return {} }
set ::ANS {}
rename ask_save ask_save_2036
proc ask_save {args} { return $::ANS }

set ELSE [file join $scratch elsewhere] ; file mkdir $ELSE
set VICTIM [file join $ELSE victim.sch]
wfile $VICTIM "the file of somebody else"
set V0 [rbin $VICTIM]

# the swap at the look: `how` is link, file or gone; ::LOOKS counts the looks
set ::LOOKS 0 ; set ::HOW {}
proc look_seen {args} {
    incr ::LOOKS
    if {$::HOW eq {}} { return }
    set how $::HOW ; set ::HOW {}
    set f $::SWAPNAME
    set ::HELDAT [held]
    set ::W [expr {[file exists $f] ? [ino $f] : -1}]
    if {$how eq "forced"} { take_below $::W }
    file delete -force $f
    switch -- $how {
        link { exec ln -s $::VICTIM $f }
        file - forced { wfile $f "another file, put here by another program" }
    }
    set ::S [expr {$how in {file forced} ? [ino $f] : -2}]
}
set ::save_last_look_for_test 0
trace add variable ::save_last_look_for_test read look_seen
proc arm {how {name {}}} { set ::HOW $how ; set ::LOOKS 0 ; set ::ALERTS {} ; set ::SWAPNAME [expr {$name eq {} ? $::TB : $name}] ; set ::W none ; set ::S none ; set ::HELDAT none }

# issue 2219: a file's number; the files of the scratch folder this process holds open (their
# names, from /proc/self/fd; `noproc` where the system has no such folder)
proc ino {p} { file stat $p st ; return $st(ino) }
set ::SCRATCHN [file normalize $scratch]
proc held {} {
    if {![file isdirectory /proc/self/fd]} { return noproc }
    set r {}
    foreach d [glob -nocomplain -directory /proc/self/fd *] {
        if {[catch {file readlink $d} t]} { continue }
        if {[string first $::scratch/ $t] == 0 || [string first $::SCRATCHN/ $t] == 0} { lappend r [file tail [lindex [split $t " "] 0]] }
    }
    return [lsort $r]
}
# every free number below `w` in the folder is taken by a file of another writer: files are
# made until one is given a number above w (a disk that hands out the lowest free number)
set ::FILL {}
proc take_below {w {dir {}}} {
    if {$dir eq {}} { set dir $::scratch }
    for {set i 0} {$i < 24} {incr i} {
        set p [file join $dir fill2219.[llength $::FILL]]
        wfile $p "a file of another writer"
        lappend ::FILL $p
        if {[ino $p] > $w} { return 1 }
    }
    return 0
}
proc fill_drop {} { foreach p $::FILL { file delete -force $p } ; set ::FILL {} }
# THE ROWS' OWN FIXTURE, on files nobody holds open, in a folder the row makes for itself: a
# file is written beside another and renamed over it, the lower free numbers are taken, the
# name is deleted and made again. 1 when the file made last has the number of the file deleted:
# this disk hands a freed number over. Tried up to 25 times: another writer on the same disk
# can take the number in that instant, which says nothing about the disk (the machine is
# shared, and the other lane of a whole regression is such a writer).
proc reuse_shown {} {
    set dir [file join $::scratch proof2219] ; file delete -force $dir ; file mkdir $dir
    set a [file join $dir reh2219.txt] ; set p [file join $dir .reh2219.txt.new]
    set got 0
    for {set try 0} {$try < 25 && !$got} {incr try} {
        file delete -force $a $p
        wfile $a "the file as it was" ; wfile $p "the file that is written" ; set y [ino $p]
        file rename -force $p $a
        take_below $y $dir
        file delete -force $a
        wfile $a "another file"
        set got [expr {[ino $a] == $y}]
        file delete -force $a ; fill_drop
    }
    file delete -force $dir
    return $got
}
# what a forced row says when its proof did not hold: true for both causes
proc noreuse {row} {
    puts "skip: $row the bad order could not be forced here: in 25 tries, in a folder of the row's own, the next file made was not given the number of the file just deleted (another writer beside this run took it each time, or this file system does not hand a freed number to the next file)"
}
# the swap at the look BEFORE the rename (part_is_ours(), its door ::part_last_look_for_test):
# the hidden file named in ::PHOW is deleted and made again by another writer
set ::PHOW {} ; set ::PW none ; set ::PS none ; set ::PHELDAT none
proc part_look_seen {args} {
    if {$::PHOW eq {} || ![file exists $::PHOW]} { return }
    set f $::PHOW ; set ::PHOW {}
    set ::PHELDAT [held]
    set ::PW [ino $f]
    take_below $::PW
    file delete -force $f
    wfile $f "another file, put here by another program"
    set ::PS [ino $f]
}
# a rename that is refused once (issue 2219): the folder is closed to writing at the look
# before the rename, and opened again where the product reads the door a second time, between
# its two tries of the rename. ::RHOW: armed, refused (the folder is closed), retried
set ::RHOW {} ; set ::R_OLD none ; set ::R_PW none ; set ::R_HELD none
proc refuse_seen {args} {
    switch -- $::RHOW {
        armed {
            if {![file exists $::PART]} { return }
            set ::RHOW refused ; set ::R_OLD [ino $::TB] ; set ::R_PW [ino $::PART]
            file attributes $::scratch -permissions 0555
        }
        refused {
            set ::RHOW retried ; set ::R_HELD [held]
            file attributes $::scratch -permissions 0755
        }
    }
}
set ::part_last_look_for_test 0
trace add variable ::part_last_look_for_test read part_look_seen
trace add variable ::part_last_look_for_test read refuse_seen
proc parm {name} { set ::PHOW $name ; set ::PW none ; set ::PS none ; set ::PHELDAT none ; set ::ALERTS {} }
set PART  [file join $scratch .tb.sch.[pid].part]
set PARTB [file join $scratch .tb~.sch.[pid].part]
proc hidden {} { return [lsort [glob -nocomplain -tails -directory $::scratch .*.part]] }

group L {
    fresh
    del RD
    arm {}
    set r [xschem save]
    check "L1 a save with nothing swapped: the name is looked at once after the file is put in place; the answer 1, the file holds the edit" \
        [list $r $::LOOKS [regexp {name=RD\M} [rbin $TB]] [xschem get modified]] {1 1 0 0}
    restore

    fresh
    del RD
    arm link
    set r [xschem save]
    check "L2 THE NAME SWAPPED FOR A LINK AT THAT MOMENT: the save answers 0 and the `*` stays; the link is left under the name; the file it leads to is as it was; the autosave file stands; nothing hidden is left" \
        [list $r [xschem get modified] [kind $TB] [expr {[rbin $VICTIM] eq $V0}] [file exists $TBB] [hidden] [file tail [xschem get schname]]] \
        {0 1 link 1 1 {} tb.sch}
    check "L2b ...and one alert says it: not saved, the edits are in the window, File > Save as with another name" \
        [list [llength $::ALERTS] [string match "'tb.sch' was NOT saved:*" [lindex $::ALERTS 0]] \
              [string match {*The unsaved edits are still in the window*} [lindex $::ALERTS 0]] \
              [string match {*File > Save as, and give another name.} [lindex $::ALERTS 0]]] {1 1 1 1}
    # the cure the alert names, followed right after it
    set KEPT [file join $scratch kept.sch]
    arm {}
    set r [xschem saveas $KEPT schematic]
    check "L3 THE CURE FOLLOWED: File > Save as under another name writes the sheet with its edit; the `*` goes; the link and the file it leads to are as they were" \
        [list $r [regexp {name=RD\M} [rbin $KEPT]] [regexp {name=R1\M} [rbin $KEPT]] [xschem get modified] [kind $TB] [expr {[rbin $VICTIM] eq $V0}]] \
        {1 0 1 0 link 1}
    file delete -force $KEPT
    restore

    fresh
    del RD
    arm file
    set r [xschem save]
    check "L4 THE NAME SWAPPED FOR ANOTHER FILE: 0, the `*` stays, that file is left as it is; whatever number the disk gave that file, it is not the written file's (issue 2219)" \
        [list $r [xschem get modified] [rbin $TB] [llength $::ALERTS] [expr {$::S != $::W}]] [list 0 1 "another file, put here by another program\n" 1 1]
    restore

    fresh
    del RD
    arm gone
    set r [xschem save]
    check "L5 THE NAME TAKEN AWAY: 0, the `*` stays, no file is made" [list $r [xschem get modified] [kind $TB] [llength $::ALERTS]] {0 1 none 1}
    restore

    # a door that asks and is answered Yes stops, as for any save that did not happen
    fresh
    del RD
    arm link
    set ::ANS yes
    xschem clear schematic
    check "L6 A DOOR ANSWERED Yes (File > Clear Schematic) WHOSE SAVE ENDS SO: the door stops; the sheet, its edit and its `*` are in the window" \
        [list [at] [has R1] [has RD] [xschem get modified]] {{0 tb.sch} 1 0 1}
    xschem set_modify 0
    restore

    fresh
    del RD
    set COPY [file join $scratch copy.sch]
    arm link $COPY
    set r [xschem saveas $COPY schematic]
    check "L7 A SAVE AS WHOSE NEW NAME IS SWAPPED: 0; the window keeps its old name and its `*`; the bench's file is as it was" \
        [list $r [file tail [xschem get schname]] [xschem get modified] [kind $COPY] [expr {[rbin $TB] eq $TB0}]] {0 tb.sch 1 link 1}
    file delete -force $COPY
    xschem set_modify 0

    # saved as before: a cell that is the user's own link
    fresh
    set REAL [file join $ELSE tb_real.sch]
    file rename -force $TB $REAL
    exec ln -s $REAL $TB
    xschem load $TB
    del RD
    arm {}
    set r [xschem save]
    check "L8 A CELL THAT IS THE USER'S OWN LINK: saved through it as before (1); the link is kept and the file it leads to holds the edit" \
        [list $r $::LOOKS [kind $TB] [regexp {name=RD\M} [rbin $REAL]] [xschem get modified]] {1 1 link 0 0}
    file delete -force $TB $REAL
    restore

    # a file with a second name is written in place: nothing was put in place, nothing to look at
    fresh
    set SECOND [file join $scratch second.sch]
    file link -hard $SECOND $TB
    del RD
    arm {}
    set r [xschem save]
    check "L9 A FILE WITH A SECOND NAME (written in place): saved as before (1), both names hold the edit" \
        [list $r [regexp {name=RD\M} [rbin $TB]] [regexp {name=RD\M} [rbin $SECOND]] [xschem get modified]] {1 0 0 0}
    file delete -force $SECOND
    restore

    fresh
    arm {}
    del RD
    check "L10 the autosave write does not make the look: it is the save's alone" [list $::LOOKS [file exists $TBB]] {0 1}
    xschem set_modify 0
}

group Z2219 {
    set OTHER "another file, put here by another program\n"
    # the last look, the bad order forced: the old cell file's freed number is taken first, so
    # the file put under the name is given the lowest number that is free then
    fresh
    del RD
    set shown [reuse_shown]
    arm forced
    set r [xschem save]
    set after1 [held]
    fill_drop
    set last_held $::HELDAT
    if {!$shown} {
        noreuse Z2219-1
    } else {
        check "Z2219-1 THE NAME SWAPPED FOR ANOTHER FILE WHEN THE DISK HANDS A FREED NUMBER OVER (the old cell file's number taken first): 0, the `*` stays, one alert, that file is left as it is; it could not be given the written file's number" \
            [list $r [xschem get modified] [rbin $TB] [llength $::ALERTS] [expr {$::S != $::W}]] [list 0 1 $OTHER 1 1]
    }
    restore

    # the look before the rename (part_is_ours()), the same order at the hidden name: Before,
    # the other file was renamed into the cell's place and the save was called good
    fresh
    del RD
    set a0 [rbin $TBB]
    set shown [reuse_shown]
    arm {}
    parm $PART
    set r [xschem save]
    set after2 [held]
    fill_drop
    set part_held $::PHELDAT
    if {!$shown} {
        noreuse Z2219-2
    } elseif {$::PW eq "none"} {
        check "Z2219-2 the look before the rename has its door (::part_last_look_for_test is read there)" 0 1
    } else {
        check "Z2219-2 THE HIDDEN FILE SWAPPED FOR ANOTHER FILE BEFORE THE RENAME, the number handed over: 0, the `*` stays, one alert; the cell is byte for byte as it was; the autosave file stands; nothing hidden is left; that file could not be given the written file's number" \
            [list $r [xschem get modified] [expr {[rbin $TB] eq $TB0}] [expr {[file exists $TBB] && [rbin $TBB] eq $a0}] [hidden] [llength $::ALERTS] [expr {$::PS != $::PW}]] \
            {0 1 1 1 {} 1 1}
    }
    restore

    # the autosave writer asks the same look
    fresh
    del RD
    set a0 [rbin $TBB]
    set shown [reuse_shown]
    parm $PARTB
    del R1
    set after3 [held]
    fill_drop
    if {!$shown} {
        noreuse Z2219-3
    } elseif {$::PW eq "none"} {
        check "Z2219-3 the autosave write's look before the rename has its door" 0 1
    } else {
        check "Z2219-3 THE AUTOSAVE WRITE, ITS HIDDEN FILE SWAPPED FOR ANOTHER FILE BEFORE THE RENAME: the autosave file is the one of the last good write, byte for byte; nothing hidden is left; the cell is as it was" \
            [list [expr {[file exists $TBB] && [rbin $TBB] eq $a0}] [hidden] [expr {[rbin $TB] eq $TB0}] [expr {$::PS != $::PW}]] {1 {} 1 1}
    }
    xschem set_modify 0
    restore

    # a rename that is refused while the made file is held open: the file is let go and the
    # same rename is tried once more, before anything is written in place
    fresh
    del RD
    arm {}
    set ::RHOW armed ; set ::R_OLD none ; set ::R_PW none ; set ::R_HELD none
    set r [xschem save]
    file attributes $scratch -permissions 0755
    set how $::RHOW ; set ::RHOW {}
    if {$how eq "refused" && [ino $TB] == $::R_PW} {
        puts "skip: Z2219-6 the first rename could not be made to fail here (a folder closed to writing did not stop it: a user whom no permission stops)"
    } else {
        check "Z2219-6 A RENAME REFUSED WHILE THE MADE FILE IS HELD OPEN IS TRIED ONCE MORE WITH THE FILE LET GO: the folder was closed and then opened between the two tries; 1, the `*` goes, no alert; the cell IS the hidden file that was written (renamed into place, not written over), with the edit; nothing hidden is left; the file was let go before the second try; the name is still looked at once more; nothing of the folder stays open" \
            [list $how $r [xschem get modified] [llength $::ALERTS] [expr {[ino $TB] == $::R_PW}] [expr {[ino $TB] != $::R_OLD}] [regexp {name=RD\M} [rbin $TB]] [hidden] \
                  [expr {$::R_HELD eq {} || $::R_HELD eq "noproc"}] $::LOOKS [expr {[held] eq {} || [held] eq "noproc"}]] \
            {retried 1 0 0 1 1 0 {} 1 1 1}
    }
    foreach h [hidden] { file delete -force [file join $scratch $h] }
    xschem set_modify 0
    restore

    # what holds the number: the made file is open in this process at each look, and at no
    # other moment; every road gives the descriptor back
    if {[held] eq "noproc"} {
        puts "skip: Z2219-4 Z2219-5 no /proc/self/fd on this system to read the open files from"
    } else {
        check "Z2219-4 AT EACH LOOK THE FILE THIS SAVE MADE IS HELD OPEN: under the cell's name at the last look, under the hidden name at the look before the rename" \
            [list $last_held $part_held] [list tb.sch [file tail $PART]]
        set roads {}
        lappend roads [list forced-last-look $after1] [list swapped-hidden $after2] [list autosave-swapped-hidden $after3]
        fresh ; del RD ; arm {} ; xschem save ; lappend roads [list good [held]] ; restore
        fresh ; del RD ; lappend roads [list autosave [held]]
        arm link ; xschem save ; lappend roads [list link [held]] ; restore
        fresh ; del RD ; arm gone ; xschem save ; lappend roads [list gone [held]] ; restore
        fresh ; del RD ; set K2 [file join $scratch kept2.sch] ; arm {} ; xschem saveas $K2 schematic
        lappend roads [list saveas [held]] ; file delete -force $K2 ; restore
        # a file with a second name: its bytes go in place
        fresh ; set S2 [file join $scratch second2.sch] ; file link -hard $S2 $TB ; del RD ; arm {} ; xschem save
        lappend roads [list second-name [held]] ; file delete -force $S2 ; restore
        # a write that fails (the stand-in of a full disk)
        if {[file exists /dev/full] && [file writable /dev/full]} {
            fresh ; del RD ; arm {} ; set ::part_file_full_for_test $PART ; xschem save
            lappend roads [list full [held]] ; unset -nocomplain ::part_file_full_for_test ; restore
        }
        # a rename the folder refuses: the bytes of the whole hidden file go in place
        fresh ; del RD ; arm {}
        proc nofolder {args} { trace remove variable ::part_file_full_for_test read nofolder ; file attributes $::scratch -permissions 0555 }
        set ::part_file_full_for_test {} ; trace add variable ::part_file_full_for_test read nofolder
        set r [xschem save]
        file attributes $scratch -permissions 0755
        catch {trace remove variable ::part_file_full_for_test read nofolder} ; unset -nocomplain ::part_file_full_for_test
        lappend roads [list rename-refused $r [regexp {name=RD\M} [rbin $TB]] [held]]
        foreach h [hidden] { file delete -force [file join $scratch $h] }
        xschem set_modify 0 ; restore
        # the other writers of the same road, which do not look once more
        fresh
        set B0 [rbin [file join $scratch blk.sch]]
        xschem unselect_all ; xschem select instance [idx x1] ; set ::ANS yes ; set ::ALERTS {}
        catch {xschem make_sch}
        lappend roads [list make_sch [held]]
        set BLK [file join $scratch blk.sch] ; set BPART [file join $scratch .blk.sch.[pid].part]
        wfile $BLK [string trimright $B0 \n]
        # ...where its write fails, where its hidden file is not ours any more, where the file
        # itself stays and the bytes go in place (the schematic that was there is read each time)
        if {[file exists /dev/full] && [file writable /dev/full]} {
            fresh ; xschem select instance [idx x1] ; set ::part_file_full_for_test $BPART
            catch {xschem make_sch}
            lappend roads [list make_sch-full [expr {[rbin $BLK] eq $B0}] [held]]
            unset -nocomplain ::part_file_full_for_test
        }
        fresh ; xschem select instance [idx x1] ; parm $BPART
        catch {xschem make_sch}
        lappend roads [list make_sch-swapped-hidden [expr {[rbin $BLK] eq $B0}] [held]]
        fill_drop
        fresh ; set B2 [file join $scratch blk2.sch] ; file link -hard $B2 $BLK
        xschem select instance [idx x1]
        catch {xschem make_sch}
        lappend roads [list make_sch-second-name [expr {[rbin $BLK] eq $B0}] [held]]
        file delete -force $B2 $BLK ; wfile $BLK [string trimright $B0 \n]
        xschem unselect_all ; set ::ANS {} ; set ::ALERTS {}
        check "Z2219-5 EVERY ROAD GIVES THE DESCRIPTOR BACK: after each write no file of the folder is open in this process (a rename the folder refuses still saves, in place; Make schematic from symbol: made, its write failed, its hidden file swapped, its bytes put in place)" \
            $roads [list {forced-last-look {}} {swapped-hidden {}} {autosave-swapped-hidden {}} {good {}} {autosave {}} {link {}} {gone {}} {saveas {}} {second-name {}} \
                         {*}[expr {[file exists /dev/full] && [file writable /dev/full] ? [list {full {}}] : {}}] {rename-refused 1 0 {}} {make_sch {}} \
                         {*}[expr {[file exists /dev/full] && [file writable /dev/full] ? [list {make_sch-full 1 {}}] : {}}] {make_sch-swapped-hidden 1 {}} {make_sch-second-name 0 {}}]
    }
    xschem set_modify 0
}

group B {
    set c [rbin [file join $repo src save.c]]
    set h [rbin [file join $repo src xschem.h]]
    check "B1 src/save.c gives the flag that refuses a link no value of its own: the build stops where the system does not declare it" \
        [list [regexp -line {^[ \t]*#[ \t]*define[ \t]+O_NOFOLLOW\M} $c] [regexp {\n#ifndef O_NOFOLLOW\n#error [^\n]*O_NOFOLLOW[^\n]*\n#endif\n} $c]] {0 1}
    set at [string first "\n#ifndef O_NOFOLLOW\n#error " $c]
    set before [string range $c 0 $at]
    check "B2 that stop stands in the unix part of the file (the other platform's part does not use the flag)" \
        [expr {$at > 0 && [regexp -all -line {^#ifdef __unix__} $before] > [regexp -all -line {^#endif} [string range $before [string last "\n#ifdef __unix__" $before] end]]}] 1
    check "B3 src/xschem.h asks for no feature level any more (two lines stood before the build's settings were read and never took effect)" \
        [regexp -line {^[ \t]*#[ \t]*define[ \t]+_POSIX_C_SOURCE\M} $h] 0
    check "B4 src/save.c still asks for its level at its head, before any header" \
        [expr {[regexp -indices -line {^#define _POSIX_C_SOURCE 200809L} $c m] && [lindex $m 0] < [string first "#include" $c]}] 1
}

trace remove variable ::save_last_look_for_test read look_seen
unset -nocomplain ::save_last_look_for_test
trace remove variable ::part_last_look_for_test read part_look_seen
trace remove variable ::part_last_look_for_test read refuse_seen
unset -nocomplain ::part_last_look_for_test
fill_drop
file delete -force $ELSE
rename ask_save {} ; rename ask_save_2036 ask_save
rename alert_ {} ; rename alert_2036 alert_
finish
