# test_autosave_written_beside_and_renamed_1958.tcl -- issue 1958: the autosave file
# is written beside the old one and renamed, so a write that fails leaves the file
# of the last good write (doc/claude/issues/1958-*.md; the card
# `failed-autosave-write-says-nothing-at-the-edit`, answered `rename`).
#
# Before: write_backup() (src/save.c) opened the autosave file itself for writing,
# which emptied it first; a write that then failed left a cut file where the last
# good copy stood. Now the sheet goes to a part file beside it and only a whole
# file takes the autosave file's name.
#
# A write that fails half way cannot be made here without a disk that fills, so
# the rows read what makes the promise true, from disk: the bytes of the last good
# file are never touched by the next write. A second name (a hard link) is given
# to the autosave file before the next edit; a write in place changes what that
# name holds, a write beside and renamed leaves it byte for byte.
#
#   B*   the write after an edit and the write at the way down: beside, renamed,
#        nothing left beside the cell
#   N*   the part file's name is no cell's and no autosave file's; a leftover of a
#        process that was killed is read by nothing, and removed at the next good
#        write of the cell and when the cell's autosave file is removed
#   O*   a read-only old file: refused as before (issue 1952), nothing replaced
#   D*   a folder in the file's place: the rename fails, the part file is removed
#   F*   a file that is not this window's is never renamed over (written in place,
#        as before); a folder that takes no new file: written in place, as before
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R7-W-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name autosave_beside_renamed_1958
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc ino {p} { file stat $p st ; return $st(ino) }
set KEEP [file join $scratch keep.lnk]
proc keep {} { file delete -force $::KEEP ; file link -hard $::KEEP $::TBB ; return [rbin $::KEEP] }
proc whole {} { set t [rbin $::TBB] ; return [expr {[string match "v \{xschem version=*" $t] && [regexp {name=x1\M} $t]}] }

group B {
    fresh
    del RD
    check "B1 an edit writes the autosave file, whole, and nothing else stands beside the cell" \
        [list [beside] [whole] [infile {name=RD\M}]] {tb~.sch 1 0}
    set good [keep]
    del R1
    check "B2 the next edit's write did not touch the bytes of the last good file" \
        [expr {[rbin $KEEP] eq $good}] 1
    check "B3 ...the autosave file is a new file that holds the sheet as it is, and nothing is left beside it" \
        [list [expr {[ino $TBB] != [ino $KEEP]}] [whole] [infile {name=R1\M}] [beside]] {1 1 0 tb~.sch}
    set good [keep]
    set r [down x1]
    check "B4 the way down writes the same way: the last good file's bytes untouched, a new whole file" \
        [list $r [at] [expr {[rbin $KEEP] eq $good}] [expr {[ino $TBB] != [ino $KEEP]}] [whole] [beside]] \
        {1 {1 blk.sch} 1 1 1 tb~.sch}
    xschem go_back
    check "B5 the way back up reads it: the bench with both edits and its `*`" \
        [list [at] [has RD] [has R1] [xschem get modified]] {{0 tb.sch} 0 0 1}
    file delete -force $KEEP
}

group N {
    fresh
    # what a process killed between the write and the rename leaves: a part file with that
    # process' number. `dead` is the number of a process that has ended; 1 is one that lives.
    set dead [exec sh -c {echo $$}]
    set left [file join $scratch .tb~.sch.$dead.part]
    set live [file join $scratch .tb~.sch.1.part]
    set body "v {xschem version=3.4.8RC file_version=1.3}\nC {devices/res} 900 900 0 0 {name=RLEFT value=1}"
    wfile $left $body
    wfile $live $body
    xschem load $TB
    check "N1 a leftover part file is not read as the bench nor offered as its autosave file; a load removes nothing" \
        [list [has RLEFT] [xschem get modified] [file exists $TBB] [file exists $left] [file exists $live]] {0 0 0 1 1}
    del RD
    check "N2 the next good autosave write of the cell removes the part file whose process is gone, and leaves the one of a process that lives" \
        [list [file exists $left] [file exists $live] [whole] [has RLEFT] [infile {name=RLEFT}]] {0 1 1 0 0}
    set r [down x1] ; xschem go_back
    check "N3 the way down and up beside it: the bench with its edit, the part file never read" \
        [list $r [has RD] [has RLEFT] [xschem get modified] [beside]] {1 0 0 1 {.tb~.sch.1.part tb~.sch}}
    # the cell's autosave file removed: by a discard, and as a save removes it
    wfile $left $body
    xschem set_modify 0 ; xschem backup drop
    check "N4 the discard removes this window's autosave file and the part file whose process is gone; not the live one's" \
        [beside] .tb~.sch.1.part
    wfile $left $body
    xschem backup remove
    check "N5 what a save does to the autosave file (`xschem backup remove`) removes it too" [beside] .tb~.sch.1.part
    # names that only look like it are not touched
    set other [file join $scratch .tb~.sch.$dead.partx]
    set other2 [file join $scratch .tbx~.sch.$dead.part]
    wfile $other $body ; wfile $other2 $body
    del R1
    check "N6 a name that is not exactly a part file of this cell is not touched" \
        [list [file exists $other] [file exists $other2]] {1 1}
    file delete -force $left $live $other $other2
}

group O {
    fresh
    del RD
    set good [rbin $TBB]
    file attributes $TBB -permissions 0444
    if {[file writable $TBB]} {
        puts "skip: O1 O2 O3 the autosave file is writable although read-only (a privileged user)"
    } else {
        del R1
        check "O1 a read-only old file is not replaced by the edit after it: its bytes, its mode, nothing beside" \
            [list [expr {[rbin $TBB] eq $good}] [file writable $TBB] [beside] [xschem get backup_ahead]] {1 0 tb~.sch 1}
        xschem unselect_all ; xschem select instance [idx x1]
        set r [xschem descend]
        check "O2 the way down is refused as before (issue 1952), and the file is as it was" \
            [list $r [xschem get descend_error] [at] [expr {[rbin $TBB] eq $good}] [beside]] \
            {0 autosave-write-failed {0 tb.sch} 1 tb~.sch}
        file attributes $TBB -permissions 0644
        set r [down x1]
        check "O3 the cure the sentence names (make the file writable): the way down goes, the file holds the sheet" \
            [list $r [at] [infile {name=R1\M}] [whole]] {1 {1 blk.sch} 0 1}
    }
    catch {file attributes $TBB -permissions 0644}
}

group D {
    fresh
    del RD
    file delete -force $TBB ; file mkdir $TBB
    del R1
    check "D1 a folder in the file's place: the write answers 0, the folder stands, no part file is left" \
        [list [xschem backup write] [file isdirectory $TBB] [beside] [xschem get backup_ahead]] {0 1 tb~.sch 1}
    file delete -force $TBB
    check "D2 with the folder gone the next write is whole" [list [xschem backup write] [whole] [beside]] {1 1 tb~.sch}
}

group F {
    fresh
    # a file this window did not write, put beside the bench after it was opened
    wfile $TBB "v {xschem version=3.4.8RC file_version=1.3}\nC {devices/res} 900 900 0 0 {name=ROTHER value=1}"
    set other [ino $TBB]
    del RD
    check "F1 a file that is not this window's is never renamed over: written in place, as before" \
        [list [expr {[ino $TBB] == $other}] [whole] [beside]] {1 1 tb~.sch}
    del R1
    check "F2 it is this window's from then on: the next write is beside and renamed" \
        [list [expr {[ino $TBB] != $other}] [whole] [beside]] {1 1 tb~.sch}
    # a folder that takes no new file, the autosave file itself writable
    set mine [ino $TBB]
    file attributes $scratch -permissions 0555
    if {[file writable $scratch]} {
        puts "skip: F3 the folder is writable although read-only (a privileged user)"
    } else {
        set w [xschem backup write]
        file attributes $scratch -permissions 0755
        check "F3 a folder that takes no new file: the write is made in place, as before, and answers 1" \
            [list $w [expr {[ino $TBB] == $mine}] [whole]] {1 1 1}
    }
    catch {file attributes $scratch -permissions 0755}
}
catch {file attributes $scratch -permissions 0755}

finish
