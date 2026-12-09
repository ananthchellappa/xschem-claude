# test_paste_in_hand_writes_nothing_2005.tcl -- issue 2005: a copy that hangs on the pointer
# after Ctrl-v declares nothing and is in no autosave file until it is put down
# (doc/claude/issues/2005-*.md; the cards
# `cancel-at-recovery-then-a-paste-loses-the-earlier-sessions-edits` and
# `copy-still-on-the-pointer-after-ctrl-v-is-in-the-autosave-file-and-comes-back-put-down`).
#
# The user's steps: a device clicked, Ctrl-c, Ctrl-v. With the copy still on the pointer the
# title had its `*` and the autosave file beside the cell held the copy: if xschem ended
# there, the next start offered the copy back, put down. And after `Cancel` at
# `Recover unsaved changes?` that same write replaced the earlier session's file, also when
# the paste was then given up. Now merge_file() (src/paste.c) declares nothing while the copy
# is in hand, abort_pending_merge() (src/callback.c) declares nothing when it is given up, the
# click that puts it down declares the edit, and a write that leaves the sheet leaves the copy
# out (in_hand_begin(), src/save.c).
#
#   A*  a sheet with no unsaved edit: the title and the folder with the copy in hand, given
#       up (Escape, `u`, `U`), put down; `u` and `U` after it
#   R*  an autosave file of an earlier session beside the cell (`Cancel` was answered at the
#       recovery question): its bytes with the copy in hand, after the paste is given up
#       (Escape, `u`, `U`, Delete, Ctrl-x and their menu entries), after it is put down
#   E*  a sheet with an unsaved edit: the file holds the edit and never the copy in hand
#   W*  a write that leaves the sheet (`xschem backup write`) with a copy in hand; a device
#       or three that were CUT from this sheet and hang on the pointer are written as before
#       (they live nowhere else), until the clipboard is written again
#   S*  several devices copied, others selected before: every device of before is in the
#       file and on the sheet
#   N*  a paste that brings nothing declares nothing and leaves no step
#   M*  an edit declared WHILE the copy is in hand: the file holds it, and after the paste
#       is given up the file is written again without the copy
#   L*  a deselect by a command while the copy hangs (`xschem unselect_all`): the copy is left
#       on the sheet, as it always was, and it is an edit from the next event on
#   V*  Ctrl-s with a copy in hand, on a scratch copy of the bench: a sheet with no unsaved
#       edit; a sheet with one (the save unselects, so the copy is left on the sheet and saved,
#       as before: the title stays clean afterwards)
#   J*  a look into a block and back (the undo list of the sheet is kept across it, issue
#       2008), with both undo kinds: a CUT block in hand at the form's way down is on the
#       sheet after the way back, and `u`, `u`, `U`, `U` walk the paste and the cut; the same
#       with a Ctrl-c below; a COPY in hand is given up and the list is empty; a cut, a look,
#       `u`: the next Ctrl-v is a copy, in no file
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R9-G-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name paste_in_hand_writes_nothing_2005
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]

# how many resistors the autosave file holds (the bench has two: RD and R1)
proc res_in_file {} { infile {^C \{devices/res(\.sym)?\}} }
# the file of an earlier session: the bench with V1 deleted, written by nobody of this run
set EARLIER [regsub -line {^C \{devices/vsource\}[^\n]*\n} $TB0 {}]
# (newer than the saved sheet, as the file of a session that ended badly is)
set EARLIER_T [expr {[file mtime $TB] + 100}]
proc earlier_file {} { wfile $::TBB $::EARLIER ; file mtime $::TBB $::EARLIER_T ; return [rbin $::TBB] }

# A second xschem started on the bench the way a hand starts one (the sheet on its line), with
# the fixture's libraries in an rc file of the scratch folder. A script of its own reads
# whether the box `Recover unsaved changes?` comes up, answers it `Cancel` (which loads nothing
# and leaves the file) and ends the process when the start's offer says it is done. The offer
# is never made without a display.
proc second_start {} {
    set out [file join $::scratch second.out]
    set pr  [file join $::scratch second_probe.tcl]
    set rc  [file join $::scratch second_rc]
    file delete -force $out
    wfile $rc "set XSCHEM_LIBRARY_DEFS {$::XSCHEM_LIBRARY_DEFS}\nset library_registry_defs_only 1\nset XSCHEM_LIBRARY_PATH {}\nset no_recent_files 1\nset startup_quiz 0\nset autosave_backup 1"
    wfile $pr [string map [list @OUT@ $out] {
set ::s2n 0 ; set ::s2box 0
proc s2poll {} {
    incr ::s2n
    catch {
        if {[winfo exists .__tk__messagebox] && [wm title .__tk__messagebox] eq {Recover unsaved changes?}} {
            set ::s2box 1
            after 100 [list catch [list .__tk__messagebox.cancel invoke]]
        }
    }
    if {[info exists ::backup_offer_launch_done] || $::s2n > 200} {
        set f [open {@OUT@} w]
        puts $f [list box $::s2box done [info exists ::backup_offer_launch_done] sheet [file tail [xschem get schname]]]
        close $f
        catch {xschem exit closewindow force}
        exit
    }
    after 250 s2poll
}
after 250 s2poll
}]
    catch {exec timeout 150 [info nameofexecutable] --nolog --rcfile $rc --script $pr $::TB >& [file join $::scratch second.log]}
    set r nofile
    if {[file exists $out]} { set r [string trim [rbin $out]] }
    file delete -force $out $pr $rc [file join $::scratch second.log]
    return $r
}

group A {
    start
    copy_paste
    check "A0 RD clicked, Ctrl-c, Ctrl-v: the copy is in hand (13 devices, the paste under way)" \
        [list [xschem get instances] [bit 256]] {13 1}
    check "A1 ...the title has no `*` and there is no autosave file beside the cell" \
        [list [xschem get modified] [beside]] {0 {}}
    if {$GUI} {
        check "A1b ...and a second xschem started on the bench at that moment is asked nothing" \
            [second_start] {box 0 done 1 sheet tb.sch}
    } else {
        puts "skip: A1b the second start -- the offer is never made without a display"
    }
    esc
    check "A2 Escape: 12 devices, a clean title, no autosave file" [list [seen] [beside]] {{12 3 0 0} {}}
    ukey ; Ukey
    check "A3 `u` and `U` then change nothing" [list [seen] [beside]] {{12 3 0 0} {}}
    start
    copy_paste ; ukey
    check "A4 the copy given up with `u`: a clean title, no autosave file" [list [seen] [beside]] {{12 3 0 0} {}}
    start
    copy_paste ; Ukey
    check "A5 the copy given up with `U`: a clean title, no autosave file" [list [seen] [beside]] {{12 3 0 0} {}}
    start
    copy_paste ; hover 380 200 ; clickat 380 200
    check "A6 the copy put down: 13 devices, the `*`, the autosave file" \
        [list [xschem get instances] [xschem get modified] [beside]] {13 1 tb~.sch}
    check "A7 ...and the copy is in that file (three resistors)" [res_in_file] 3
    esc ; ukey
    check "A8 ONE `u` takes the copy away" [xschem get instances] 12
    Ukey
    check "A9 `U` puts it down again" [xschem get instances] 13
}

group R {
    start
    set b0 [earlier_file]
    copy_paste
    check "R0 an earlier session's autosave file beside the cell, the copy in hand: the file is as it was" \
        [list [expr {[rbin $::TBB] eq $b0}] [file mtime $::TBB] [xschem get modified]] [list 1 $::EARLIER_T 0]
    esc
    check "R1 Escape: the earlier session's file is still there, as it was (the next start offers it)" \
        [list [beside] [expr {[rbin $::TBB] eq $b0}] [file mtime $::TBB] [seen]] [list tb~.sch 1 $::EARLIER_T {12 3 0 0}]
    ukey ; Ukey
    check "R2 `u` and `U` then change nothing, on the sheet or beside it" \
        [list [expr {[rbin $::TBB] eq $b0}] [seen]] {1 {12 3 0 0}}
    if {$GUI} {
        check "R2b ...and a second xschem started on the bench IS asked `Recover unsaved changes?` again" \
            [second_start] {box 1 done 1 sheet tb.sch}
        check "R2c ...its Cancel left the earlier session's file as it was" [expr {[rbin $::TBB] eq $b0}] 1
    } else {
        puts "skip: R2b the second start -- the offer is never made without a display"
    }
    foreach {k w} {u ukey U Ukey} {
        start
        set b0 [earlier_file]
        copy_paste ; $w
        check "R3-$k the copy given up with `$k`: the earlier session's file is as it was" \
            [list [beside] [expr {[rbin $::TBB] eq $b0}] [seen]] {tb~.sch 1 {12 3 0 0}}
    }
    foreach {k w} {Delete {key 65535} Ctrl-x {key 120 4} {the Delete entry} {xschem delete} {the Cut entry} {xschem cut}} {
        start
        set b0 [earlier_file]
        copy_paste ; {*}$w
        check "R5 the copy given up with $k: as with Escape: the earlier session's file as it was, nothing declared, nothing in hand" \
            [list [beside] [expr {[rbin $::TBB] eq $b0}] [seen] [bit 256] [bit 32]] {tb~.sch 1 {12 3 0 0} 0 0}
        ukey
        check "R6 ...and `u` after $k brings no copy back" \
            [list [xschem get instances] [expr {[rbin $::TBB] eq $b0}] [xschem get modified]] {12 1 0}
    }
    start
    set b0 [earlier_file]
    copy_paste ; hover 380 200 ; clickat 380 200
    check "R4 the copy PUT DOWN is the first edit: it replaces the file (the sheet and the copy, V1 in it)" \
        [list [expr {[rbin $::TBB] eq $b0}] [res_in_file] [infile {devices/vsource}] [xschem get modified]] {0 3 1 1}
}

group E {
    start
    edit
    set b0 [rbin $::TBB]
    copy_paste
    check "E0 an unsaved edit, then the copy in hand: the autosave file holds the edit and not the copy" \
        [list [expr {[rbin $::TBB] eq $b0}] [res_in_file] [xschem get modified]] {1 2 1}
    esc
    check "E1 Escape: the file is as it was, the `*` stays, the edit is on the sheet" \
        [list [expr {[rbin $::TBB] eq $b0}] [seen]] {1 {12 4 0 1}}
    ukey
    check "E2 `u` then takes the EDIT back, and no copy appears" [lrange [seen] 0 1] {12 3}
    start
    edit
    copy_paste ; hover 380 200 ; clickat 380 200
    check "E3 an unsaved edit, the copy put down: the file holds both" \
        [list [res_in_file] [infile {^N 2000 2000}] [xschem get modified]] {3 1 1}
}

group W {
    start
    edit
    copy_paste
    xschem backup write
    check "W0 an edit, the copy in hand, a write that leaves the sheet: the file holds the edit, not the copy" \
        [list [res_in_file] [infile {^N 2000 2000}] [xschem get instances] [bit 256]] {2 1 13 1}
    esc
    check "W1 Escape: 12 devices, the edit, the `*`" [seen] {12 4 0 1}
    start
    copy_paste
    xschem backup write
    check "W2 no edit, the copy in hand, the same write: the copy is not in the file" \
        [expr {[file exists $::TBB] ? [res_in_file] : 2}] 2
    esc
    # a block that was CUT and hangs on the pointer: the cut is the edit, the block is in hand
    start
    clickat 350 0 ; key 120 4
    check "W3 RD cut (Ctrl-x): 11 devices, the `*`, the file without RD" \
        [list [xschem get instances] [xschem get modified] [res_in_file]] {11 1 1}
    key 118 4 ; hover 380 60
    check "W4 Ctrl-v, the device that was CUT from this sheet in hand: it is written while it hangs (the autosave file holds it)" \
        [list [xschem get instances] [bit 256] [res_in_file]] {12 1 2}
    xschem backup write
    check "W4b ...and a write that leaves the sheet holds it" [res_in_file] 2
    esc
    check "W4c Escape: 11 devices, the file without it again, the `*` of the cut" \
        [list [xschem get instances] [res_in_file] [xschem get modified]] {11 1 1}
    ukey
    check "W4d `u` then takes the CUT back: RD is on the sheet" [list [xschem get instances] [has RD]] {12 1}
    start
    clickat 350 0 ; key 120 4 ; key 118 4 ; hover 380 200 ; clickat 380 200
    check "W5 the cut device put down: it is on the sheet and in the file" \
        [list [xschem get instances] [res_in_file]] {12 2}
    key 118 4 ; hover 380 60
    check "W5b Ctrl-v again: now a COPY of a device that is on the sheet: in hand, not written" \
        [list [xschem get instances] [bit 256] [res_in_file]] {13 1 2}
    esc
    # the note of the cut does not outlive the clipboard being written again
    start
    clickat 350 0 ; key 120 4
    clickat 200 0 ; key 99 4
    key 118 4 ; hover 380 60
    check "W6 RD cut, then R1 copied, Ctrl-v: what hangs is a COPY of R1: not written (the file holds R1 alone)" \
        [list [xschem get instances] [bit 256] [res_in_file]] {12 1 1}
    esc
    start
    clickat 350 0 ; key 120 4
    # another xschem's Ctrl-c writes the user's one clipboard file: here the same bytes, written again
    set cf [file join $::USER_CONF_DIR .clipboard.sch] ; set cb [rbin $cf]
    after 30 ; set f [open $cf w] ; fconfigure $f -translation binary ; puts -nonewline $f $cb ; close $f
    key 118 4 ; hover 380 60
    check "W7 RD cut, the clipboard file written again by another program, Ctrl-v: a copy: not written" \
        [list [xschem get instances] [bit 256] [res_in_file]] {12 1 1}
    esc
    # `u` takes the cut back: the device is on the sheet again, and a paste is a copy of it
    start
    clickat 350 0 ; key 120 4
    ukey
    check "W7b RD cut, then `u`: RD is on the sheet again" [list [xschem get instances] [has RD]] {12 1}
    xschem unselect_all
    key 118 4 ; hover 380 60
    check "W7c ...the next Ctrl-v is a COPY of a device that is on the sheet: in hand, not written" \
        [list [xschem get instances] [bit 256] [res_in_file]] {13 1 2}
    esc
    Ukey
    key 118 4 ; hover 380 60
    check "W7d `U` makes the cut again: Ctrl-v is the cut device once more, written while it hangs" \
        [list [xschem get instances] [bit 256] [res_in_file]] {12 1 2}
    esc
    # three devices cut and in hand: the only place they live is the paste
    start
    xschem unselect_all ; foreach n {V1 RD R1} { xschem select instance [idx $n] }
    key 120 4 ; key 118 4 ; hover 380 60
    check "W8 three devices cut and in hand: the autosave file holds all twelve" \
        [list [xschem get instances] [bit 256] [infile {^C }]] {12 1 12}
    xschem backup write
    check "W9 ...and so does a write that leaves the sheet" [infile {^C }] 12
    esc
    check "W10 Escape: nine devices, and `u` brings the three back (the cut is the step on top)" \
        [list [xschem get instances] [ukey ; xschem get instances]] {9 12}
}

group S {
    start
    edit
    xschem select instance [idx V1]
    xschem select instance [idx R1] ; xschem select instance [idx RD]
    key 99 4 ; key 118 4 ; hover 380 60
    check "S0 V1, R1 and RD selected, Ctrl-c, Ctrl-v: three copies in hand (15 devices)" \
        [list [xschem get instances] [bit 256] [xschem get lastsel]] {15 1 3}
    xschem backup write
    check "S1 a write that leaves the sheet: the three ORIGINALS are in the file, the copies are not" \
        [list [res_in_file] [infile {devices/vsource}] [infile {^C }]] {2 1 12}
    esc
    check "S2 Escape: the 12 devices of before are on the sheet" \
        [list [xschem get instances] [has V1] [has R1] [has RD]] {12 1 1 1}
}

group N {
    start
    set empty [file join $::scratch empty_2005.sch]
    wfile $empty "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"
    xschem merge $empty
    check "N0 a paste that brings nothing: nothing in hand, a clean title, no autosave file" \
        [list [bit 256] [seen] [beside]] {0 {12 3 0 0} {}}
    ukey
    check "N1 `u` then changes nothing and sets no `*`" [list [seen] [beside]] {{12 3 0 0} {}}
    start
    edit
    xschem merge $empty
    ukey
    check "N2 an edit, a paste that brings nothing, `u`: the EDIT is taken back (the paste left no step)" \
        [lrange [seen] 0 1] {12 3}
    file delete $empty
}

group M {
    start
    copy_paste
    xschem wire 2000 2100 2100 2100
    check "M0 an edit declared while the copy is in hand: the `*`, and its write holds the copy" \
        [list [xschem get modified] [res_in_file]] {1 3}
    esc
    check "M1 the paste given up: the file is written again without the copy, the edit and the `*` stay" \
        [list [res_in_file] [infile {^N 2000 2100}] [xschem get instances] [xschem get modified]] {2 1 12 1}
}

group L {
    start
    copy_paste
    xschem unselect_all
    check "L0 the copy in hand, then a deselect by a command: the copy is left on the sheet, nothing is in hand" \
        [list [xschem get instances] [bit 256] [xschem get lastsel]] {13 0 0}
    hover 400 100
    check "L1 ...and from the next move of the pointer it is an edit: the `*`, the autosave file with the copy" \
        [list [xschem get modified] [beside] [res_in_file]] {1 tb~.sch 3}
    esc
    check "L2 Escape after it removes nothing" [list [xschem get instances] [xschem get modified]] {13 1}
    ukey
    check "L3 ONE `u` takes the copy away" [xschem get instances] 12
    start
    edit
    set b0 [rbin $::TBB]
    copy_paste
    xschem unselect_all ; hover 400 100
    check "L4 the same on a sheet with an unsaved edit: the file is written again, with the edit and the copy" \
        [list [expr {[rbin $::TBB] eq $b0}] [res_in_file] [infile {^N 2000 2000}]] {0 3 1}
    start
    copy_paste ; esc
    xschem unselect_all ; hover 400 100
    check "L5 a paste given up, then a deselect and a move of the pointer: nothing is declared" \
        [list [seen] [beside]] {{12 3 0 0} {}}
    start
    copy_paste ; hover 380 200 ; clickat 380 200
    set b0 [rbin $::TBB] ; file mtime $::TBB 1000000000
    xschem unselect_all ; hover 400 100
    check "L6 a copy put down, then a deselect and a move of the pointer: the file is not written again" \
        [list [file mtime $::TBB] [expr {[rbin $::TBB] eq $b0}]] {1000000000 1}
}

# WHERE THIS ISSUE MEETS ISSUE 2008 (the undo list of a sheet is kept across a look into a
# block). The form `Descend into ...` drops the selection and goes down in one step
# (hi_descend_current). A block that was CUT and hangs is written at that door and comes back
# put down, with the list: its steps on top are the paste's and the cut's. A COPY that hangs
# is given up there; its one step is taken back and the rest of the list is kept (issue 2049).
set BLKPAT {^C \{colib/blk\.sym\}}
proc formdown {inst} { hi_descend_current $inst [list schematic schematic [file join $::scratch blk.sch]] 1 edit }
proc wayup {} { key 101 4 }
proc start_kind {k} { start ; xschem undo_type memory ; xschem undo_type $k ; set ::undo_type $k }
proc clipnames {} {
    set o {}
    foreach l [regexp -all -inline -line {^C [^\n]*} [rbin [file join $::USER_CONF_DIR .clipboard.sch]]] {
        regexp {name=(\S+)} $l -> nm ; lappend o $nm
    }
    return $o
}
# the block after each of `u`, `u`, `u`, `U`, `U`, `U`: devices on the sheet, the block
# among them, blocks in the autosave file
proc uuUU {} {
    set o {}
    foreach k {u u u U U U} {
        if {$k eq {u}} { ukey } else { Ukey }
        lappend o [list [xschem get instances] [has x1] [infile $::BLKPAT]]
    }
    return $o
}
set kind0 $::undo_type
foreach K {disk memory} {
group J-$K {
    start_kind $K
    clickat 500 0 ; xschem cut
    key 118 4 ; hover 600 200
    check "J1 $K: the block clicked, Edit > Cut, Ctrl-v: it hangs, and the autosave file holds it" \
        [list [xschem get instances] [bit 256] [infile $BLKPAT]] {12 1 1}
    set r [formdown x1]
    check "J2 $K: the form's way down into it: one level down, the file of the bench still holds the block" \
        [list $r [at] [infile $BLKPAT]] {1 {1 blk.sch} 1}
    wayup
    check "J3 $K: Ctrl-e: the block is on the bench, put down, nothing in hand, the `*`, and in the file" \
        [list [at] [xschem get instances] [where x1] [bit 256] [xschem get modified] [infile $BLKPAT]] \
        {{0 tb.sch} 12 {500 0} 0 1 1}
    check "J4 $K: `u` takes the block off (the paste's step), `u` brings it back (the cut undone), a third changes nothing; `U` takes it off (the cut made again), `U` puts it back (the paste), a third changes nothing; the file follows" \
        [uuUU] {{11 0 0} {12 1 1} {12 1 1} {11 0 0} {12 1 1} {12 1 1}}
    check "J5 $K: ...and the block stands where it stood" [where x1] {500 0}

    # the clipboard written over below: the block has no other home than the sheet
    start_kind $K
    clickat 500 0 ; xschem cut
    key 118 4 ; hover 600 200
    formdown x1
    xschem zoom_full
    clickat 100 0 ; key 99 4 ; xschem unselect_all
    set below [list [at] [clipnames]]
    wayup
    check "J6 $K: the same with a device clicked and Ctrl-c below: the clipboard holds that device, and the block is on the bench after the way back" \
        [list $below [at] [xschem get instances] [has x1] [infile $BLKPAT]] {{{1 blk.sch} R1} {0 tb.sch} 12 1 1}
    check "J7 $K: ...and `u`, `u`, `U`, `U` walk the paste and the cut all the same" \
        [uuUU] {{11 0 0} {12 1 1} {12 1 1} {11 0 0} {12 1 1} {12 1 1}}

    # three devices cut and in hand, an edit before them: the list holds the edit under the cut
    start_kind $K
    edit
    xschem unselect_all ; foreach n {V1 RD R1} { xschem select instance [idx $n] }
    xschem cut ; key 118 4 ; hover 380 300
    formdown x1 ; wayup
    set o [list [xschem get instances]]
    foreach k {u u u u} { ukey ; lappend o [list [xschem get instances] [xschem get wires]] }
    check "J8 $K: an edit, three devices cut and in hand, the look: all twelve after the way back; `u` walks the paste (9), the cut (12), the edit (3 wires), and a fourth changes nothing" \
        $o {12 {9 4} {12 4} {12 3} {12 3}}

    # a COPY in hand at the way down: given up, in no file; its one step is taken back and the
    # rest of the list is kept (issue 2049; before it the list was empty)
    start_kind $K
    clickat 0 0 ; key 65535 ; xschem unselect_all
    edit
    clickat 500 0 ; key 99 4 ; key 118 4 ; hover 600 200
    check "J9 $K: the source deleted, a wire drawn, the block clicked, Ctrl-c, Ctrl-v: its copy hangs; the file holds one block" \
        [list [xschem get instances] [bit 256] [infile $BLKPAT]] {12 1 1}
    formdown x1 ; wayup
    check "J10 $K: the form's way down and Ctrl-e: the copy is given up (11 devices, one block, in the file too), the two edits stand" \
        [list [at] [xschem get instances] [xschem get wires] [has V1] [bit 256] [infile $BLKPAT] [xschem get modified]] \
        {{0 tb.sch} 11 4 0 0 1 1}
    ukey ; set a [seen] ; Ukey
    check "J11 $K: ...and `u` takes the wire back, `U` draws it again: the copy cost its one step only (issue 2049)" \
        [list $a [seen]] {{11 3 0 1} {11 4 0 1}}

    # the place of the cut's step comes back with the list
    start_kind $K
    clickat 350 0 ; xschem cut
    formdown x1 ; wayup
    ukey
    check "J12 $K: RD cut, a look and back with nothing in hand, `u`: RD is on the sheet again" \
        [list [xschem get instances] [has RD]] {12 1}
    xschem unselect_all
    key 118 4 ; hover 380 60
    check "J13 $K: ...the next Ctrl-v is a COPY of a device that is on the sheet: in hand, not written" \
        [list [xschem get instances] [bit 256] [res_in_file]] {13 1 2}
    esc
    Ukey
    key 118 4 ; hover 380 60
    check "J14 $K: `U` makes the cut again: Ctrl-v is the cut device once more, written while it hangs" \
        [list [xschem get instances] [bit 256] [res_in_file]] {12 1 2}
    esc

    # the verb typed with the cut block in hand (no deselect before it): the block comes back
    # put down, and the list with it, as through the form (issue 2049; before it the list was
    # empty)
    start_kind $K
    clickat 500 0 ; xschem cut
    key 118 4 ; hover 600 200
    set r [xschem descend]
    wayup
    set a [list [xschem get instances] [has x1]]
    ukey
    check "J15 $K: the block cut and in hand, `xschem descend` typed, Ctrl-e: the block is on the bench; `u` takes it off (the paste's step: the list is kept, as through the form)" \
        [list $r $a [xschem get instances] [has x1]] {1 {12 1} 11 0}
}
}
start ; xschem undo_type memory ; xschem undo_type $kind0 ; set ::undo_type $kind0

# a scratch copy of the bench that a row may save (the fixture's own file is never written)
set TS [file join $scratch tbs.sch]
proc res_in {f} { if {![file exists $f]} { return nofile } ; regexp -all -line {^C \{devices/res(\.sym)?\}} [rbin $f] }
proc start_copy {} { fresh ; file copy -force $::TB $::TS ; xschem load $::TS ; user_settings ; xschem zoom_full ; update idletasks }
group V {
    start_copy
    copy_paste
    key 115 4 ; hover 400 100
    check "V0 no unsaved edit, the copy in hand, Ctrl-s: nothing is saved and the copy is still in hand" \
        [list [res_in $::TS] [bit 256] [xschem get instances] [xschem get modified]] {2 1 13 0}
    esc
    check "V1 Escape then gives it up: 12 devices, a clean title" [list [xschem get instances] [xschem get modified]] {12 0}
    start_copy
    edit
    copy_paste
    key 115 4
    # issue 2028: a save the designer asks for gives up what is in hand first (until then the
    # copy was saved with the sheet and left on it: 3 resistors in the file, 13 devices)
    check "V2 an unsaved edit, the copy in hand, Ctrl-s: the copy is given up first and the file is saved without it" \
        [list [res_in $::TS] [bit 256] [xschem get instances] [xschem get modified]] {2 0 12 0}
    hover 400 100
    check "V3 ...and the title stays clean at the next move of the pointer: nothing is left to declare" \
        [list [xschem get modified] [file exists [file join $::scratch tbs~.sch]]] {0 0}
    xschem set_modify 0
    file delete -force $::TS [file join $::scratch tbs~.sch]
}

finish
