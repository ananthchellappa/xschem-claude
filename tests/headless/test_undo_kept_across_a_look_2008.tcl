# test_undo_kept_across_a_look_2008.tcl -- issue 2008: the undo list of a sheet is kept
# across a look into a block (doc/claude/issues/2008-*.md; the card
# `undo-list-kept-across-a-look-into-a-block`).
#
# The user's steps: click a source, Delete; click a block, `e`, OK in the form `Descend
# into ...`; Ctrl-e. The bench was back with its `*` and without the source, and `u`,
# `u`, Shift-u changed nothing: a window has one undo list for whatever sheet it shows,
# and the load of the block emptied it. Now the list of the sheet that is left is put
# aside at the way down (undo_park_level(), src/save.c) and comes back with the sheet
# (undo_park_leave(), undo_park_back()) when nothing was changed below and the sheet
# that comes back is the one that was left; otherwise it is empty, as before.
#
# Groups A to L run with the undo on disk and in memory.
#   A*  the look: one step, several steps, steps taken back before the trip (U after
#       it), a saved sheet with a list, a walk to both ends against the same walk made
#       with no trip
#   B*  below: `u` and `U` there never bring the sheet above; a netlist made below, a
#       step taken and given back below cost nothing; an edit below that was saved empties
#       the list, as before; one given up with No or taken back with u keeps it (issue 2047:
#       the sheet below is compared with what it was, not its `*`)
#   C*  the sheet that comes back is not the one that was left (the cell's file or the
#       autosave file written meanwhile, or the cell's file written right after the save
#       and before the way down): the list is empty, the sheet is the file's
#   D*  two levels down and up; an edit two levels down; a symbol; a quiet walk below;
#       a script's way up
#   G*  a quiet way down, then a look from there: the bench's list is not put aside for
#       the block, and `u` does not put the bench under the block's name
#   N*  a new sheet made inside a block: its own list is kept at the first look
#   F*  a script's way up over an edit below empties the list the block left in the window
#   R*  a way down that is refused leaves the list as it was; the autosave switched off
#       after the edit; a full list
#   O*  a sheet opened from inside the block, the undo kind switched below: empty, and
#       nothing left over; a reload below costs nothing
#   H*  something in hand at the way down: no step that shows nothing
#   L*  no litter: the folders of undo steps under XSCHEM_TMP_DIR, counted
#   J*  the last tab closed while the window is inside a block (issue 2002 meets this one):
#       Ctrl-w's road walks up first and the walk gives the bench's list back, so the
#       close must empty it after the walk: `u` and `U` bring nothing into the empty new
#       sheet, no folder is left; Cancel closes nothing and the list is as it was
#   S*  a step whose snapshot is gone is not read back after the trip (issue 1973's rule)
#   Q*  xschem ends one level down, by exit and by a signal: what is left on the disk
#   T*  (display) a look in a new tab: each tab keeps its own list (so before; a guard);
#       a tab closed while it is one level down
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R9-H-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name undo_kept_across_a_look_2008
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

# a block that holds a block (mid holds x2 of blk), and a bench with both
file copy -force [file join $scratch blk.sym] [file join $scratch mid.sym]
wfile [file join $scratch mid.sch] "$head
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 300 0 0 0 {name=R7 value=1k}
C {colib/blk.sym} 100 0 1 0 {name=x2}"
set TB2 [file join $scratch tb2.sch]
wfile $TB2 "[rbin $TB]C {colib/mid.sym} 800 0 0 0 {name=xm}"
set BLK [file join $scratch blk.sch]
set MID [file join $scratch mid.sch]
set BLK0 [rbin $BLK]
set MID0 [rbin $MID]
set TB20 [rbin $TB2]

# the question of the way back up from an edited sheet: answered by a stand-in
set ::answer no
rename ask_save ask_save_2008
set ::asks 0
proc ask_save {args} { incr ::asks ; return $::answer }
# the Command window, by a stand-in that answers nothing (and ends with return)
rename ciw_echo ciw_echo_2008
proc ciw_echo {args} { lappend ::said [lindex $args 0] ; return }
set ::said {}

proc wbin {p body} { set f [open $p w] ; fconfigure $f -translation binary ; puts -nonewline $f $body ; close $f }
# the boxes, by stand-ins that answer nothing
set ::boxes 0
foreach b {alert_ tk_messageBox} {
    if {[info commands $b] ne {}} {
        rename $b ${b}_2008
        proc $b {args} { incr ::boxes ; return ok }
    }
}
proc names {} {
    set r {}
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} { lappend r [xschem getprop instance $i name] }
    return [lsort $r]
}
proc sheet {} { list [names] [xschem get wires] [xschem get texts] }
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc up {} { xschem go_back ; xschem unselect_all }
proc look {inst} { set r [down $inst] ; up ; return $r }
# press `u` (or `U`) until the sheet no longer changes: the sheets it showed, in order
proc walk {verb} {
    set r {}
    set last [sheet]
    for {set i 0} {$i < 200} {incr i} {
        xschem $verb
        set s [sheet]
        if {$s eq $last} break
        lappend r $s
        set last $s
    }
    return $r
}
set ::tmpn 0
proc undo_dirs {} { return [glob -nocomplain -directory $::XSCHEM_TMP_DIR xschem_undo_*] }
proc undo_files {} { return [glob -nocomplain -directory $::XSCHEM_TMP_DIR xschem_undo_*/undo*] }
# the bench as saved, an undo list of the given kind in a folder of its own
proc start {kind {file {}}} {
    # leave whatever level the last group ended on, then the files as the fixture wrote them
    set guard 0
    while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back 0 }
    xschem set_modify 0
    wbin $::BLK $::BLK0 ; wbin $::MID $::MID0 ; wbin $::TB2 $::TB20 ; wbin $::TB $::TB0
    fresh
    set ::XSCHEM_TMP_DIR [file join $::scratch tmp[incr ::tmpn]]
    file mkdir $::XSCHEM_TMP_DIR
    xschem undo_type memory
    xschem undo_type $kind
    set ::undo_type $kind
    set ::answer no
    set ::said {}
    if {$file ne {}} { xschem load $file ; xschem unselect_all }
    foreach p [glob -nocomplain -directory $::scratch tb2~.sch mid~.sch blk~.sch] { file delete -force $p }
}

foreach K {disk memory} {

group A-$K {
    start $K
    set s0 [sheet]
    del V1
    set s1 [sheet]
    set r [look x1]
    check "A1 $K: Delete, a look into the block and back: the bench is back with its `*`, without the source" \
        [list $r [at] [xschem get modified] [has V1] [expr {[sheet] eq $s1}]] {1 {0 tb.sch} 1 0 1}
    xschem undo
    check "A2 $K: u after the look brings the source back: the sheet is the one of before the Delete" \
        [list [has V1] [expr {[sheet] eq $s0}]] {1 1}
    xschem redo
    check "A3 $K: U takes it away again" [list [has V1] [expr {[sheet] eq $s1}]] {0 1}
    xschem undo ; xschem undo
    check "A4 $K: u at the list's end changes nothing" [expr {[sheet] eq $s0}] 1

    # several steps, one taken back before the trip: U after the trip redoes it
    start $K
    del V1 ; del RD ; del R1 ; xschem wire 2000 2000 2100 2000
    xschem undo
    set mid [sheet]
    # the same walk with no trip, for the hand list
    set ref_u [walk undo] ; set ref_U [walk redo]
    start $K
    del V1 ; del RD ; del R1 ; xschem wire 2000 2000 2100 2000
    xschem undo
    look x1
    check "A5 $K: four steps, one taken back, a look: the sheet is as it was left" [expr {[sheet] eq $mid}] 1
    set got_u [walk undo] ; set got_U [walk redo]
    check "A6 $K: u to the end after the look walks the steps of the same walk made with no trip (3 sheets)" \
        [list [llength $got_u] [expr {$got_u eq $ref_u}]] {3 1}
    check "A7 $K: U to the end walks all four forward again, the step taken back before the trip included" \
        [list [llength $got_U] [expr {$got_U eq $ref_U}]] {4 1}

    # a saved sheet that has a list: the cell's file is read on the way up
    start $K
    del V1
    xschem save
    set r [look x1]
    check "A8 $K: Delete, File > Save, a look: the bench is back as saved, no `*`" \
        [list $r [at] [xschem get modified] [has V1]] {1 {0 tb.sch} 0 0}
    xschem undo
    check "A9 $K: ...and u brings the source back, with the `*`" [list [has V1] [xschem get modified]] {1 1}
    xschem redo
    check "A10 $K: ...U takes it away" [has V1] 0
}

group B-$K {
    start $K
    del V1
    set s1 [sheet]
    down x1
    set b0 [sheet]
    xschem undo ; xschem undo ; xschem redo
    check "B1 $K: below, u u U show the block and nothing else: no step of the sheet above is read there" \
        [list [at] [expr {[sheet] eq $b0}] [xschem get modified]] {{1 blk.sch} 1 0}
    up
    xschem undo
    check "B2 $K: ...and u on the way back up still brings the source back" [has V1] 1

    # a netlist made below takes a step of its own and gives it back
    start $K
    del V1
    down x1
    set ::netlist_type spice ; xschem set netlist_type spice
    catch {xschem netlist}
    check "B3 $K: a netlist made below leaves the block as it is, no `*`" [list [at] [xschem get modified]] {{1 blk.sch} 0}
    up
    xschem undo
    check "B4 $K: after a netlist made below u brings the source back" [has V1] 1

    # an edit below, given up at the way up (No): the block is as it was, the list is kept
    # (issue 2047; before it the list was empty)
    start $K
    del V1
    set s1 [sheet]
    down x1
    del R1
    set ::answer no
    up
    check "B5 $K: an edit below answered No: the bench is back as it was left" [list [at] [expr {[sheet] eq $s1}]] {{0 tb.sch} 1}
    xschem undo
    check "B6 $K: ...and u brings the source back: an edit below that was given up costs nothing (issue 2047)" [has V1] 1
    check "B6b $K: ...the block's file is as it was" [expr {[rbin $BLK] eq $BLK0}] 1

    # an edit below taken back with u before the way up: the block is as it was (issue 2047)
    start $K
    del V1
    set s1 [sheet]
    down x1
    del R1 ; xschem undo
    set ::answer no
    up
    xschem undo
    check "B7 $K: an edit below taken back with u, then up: u brings the source back" [has V1] 1

    # an edit below that is saved
    start $K
    del V1
    set s1 [sheet]
    down x1
    xschem wire 2000 2000 2100 2000
    xschem save
    up
    xschem undo
    check "B8 $K: an edit below that was saved: the list is empty" [list [at] [expr {[sheet] eq $s1}]] {{0 tb.sch} 1}
    wbin $BLK $BLK0
}

group C-$K {
    # the saved sheet's file is written by something else while the window is below
    start $K
    del V1
    xschem save
    down x1
    wfile $TB "[string trimright $TB0 \n]\nC {devices/res} 900 0 0 0 {name=RX value=5k}"
    up
    set s [sheet]
    check "C1 $K: the bench's file written meanwhile: the sheet that comes back is the file's" \
        [list [at] [has RX] [has V1] [xschem get modified]] {{0 tb.sch} 1 1 0}
    xschem undo ; xschem undo ; xschem redo
    check "C2 $K: ...and u u U change nothing: the list is empty" [expr {[sheet] eq $s}] 1

    # the saved sheet's file written by something else BEFORE the way down (right after the save,
    # within the same second): the window does not show what the file holds
    start $K
    del V1
    xschem save
    wfile $TB "[string trimright $TB0 \n]\nC {devices/res} 900 0 0 0 {name=RX value=5k}"
    set r [look x1]
    set s [sheet]
    check "C4 $K: the bench's file written right after the save, then a look: the sheet that comes back is the file's" \
        [list $r [at] [has RX] [has V1]] {1 {0 tb.sch} 1 1}
    xschem undo ; xschem undo ; xschem redo
    check "C5 $K: ...and u u U change nothing: the list is empty" [expr {[sheet] eq $s}] 1

    # the autosave file is written by something else while the window is below
    start $K
    del V1
    down x1
    wfile $TBB "[string trimright $TB0 \n]\nC {devices/res} 900 0 0 0 {name=RY value=5k}"
    up
    set s [sheet]
    xschem undo ; xschem undo ; xschem redo
    check "C3 $K: the autosave file written meanwhile: whatever sheet comes back, u u U change nothing" \
        [list [at] [expr {[sheet] eq $s}]] {{0 tb.sch} 1}
}

group D-$K {
    start $K $TB2
    set s0 [sheet]
    del V1
    set s1 [sheet]
    set r1 [down xm]
    set r2 [down x2]
    set where [at]
    up ; up
    check "D1 $K: two levels down and up again: the bench as it was left" \
        [list $r1 $r2 $where [at] [expr {[sheet] eq $s1}]] {1 1 {2 blk.sch} {0 tb2.sch} 1}
    xschem undo
    check "D2 $K: ...u brings the source back" [expr {[sheet] eq $s0}] 1
    xschem redo
    check "D3 $K: ...U takes it away" [expr {[sheet] eq $s1}] 1

    # a list of its own one level down comes back too, and never reaches the bench's
    start $K $TB2
    del V1
    set s1 [sheet]
    down xm
    set m0 [sheet]
    del R7
    set m1 [sheet]
    look x2
    check "D4 $K: one level down, an edit there, a look further down: that sheet as it was left" \
        [list [at] [expr {[sheet] eq $m1}]] {{1 mid.sch} 1}
    set got [walk undo]
    check "D5 $K: u there to the end walks that level's one step and stops: the bench's step is not read" \
        [list [llength $got] [expr {[sheet] eq $m0}] [at]] {1 1 {1 mid.sch}}
    set ::answer no
    up
    xschem undo
    check "D6 $K: back on the bench after that edit below was taken back and given up: u brings the source back (issue 2047)" [list [at] [has V1]] {{0 tb2.sch} 1}

    # an edit two levels down, saved; the level between untouched
    start $K $TB2
    del V1
    set s1 [sheet]
    down xm ; down x2
    xschem wire 2000 2000 2100 2000
    xschem save
    up ; up
    xschem undo
    check "D7 $K: an edit saved two levels down: the bench's list is empty" [list [at] [expr {[sheet] eq $s1}]] {{0 tb2.sch} 1}
    wbin $BLK $BLK0

    # a look into a symbol
    start $K
    del V1
    xschem unselect_all ; xschem select instance [idx x1]
    set r [xschem descend_symbol]
    set where [at]
    up
    xschem undo
    check "D8 $K: a look into a block's symbol and back: u brings the source back" \
        [list $r $where [at] [has V1]] {1 {1 blk.sym} {0 tb.sch} 1}

    # a script's way up (it does not empty the list) after the user's way down
    start $K
    del V1
    down x1
    xschem go_back 2
    xschem unselect_all
    xschem undo
    check "D10 $K: the way down, then a script's `xschem go_back 2`: u brings the source back" [list [at] [has V1]] {{0 tb.sch} 1}

    # a quiet walk made one level down (the form the annotations walk in) costs nothing
    start $K $TB2
    del V1
    down xm
    xschem descend -inst x2 0
    set where [at]
    xschem go_back 2
    up
    xschem undo
    check "D9 $K: a quiet walk made below, then up: u brings the source back" [list $where [at] [has V1]] {{2 blk.sch} {0 tb2.sch} 1}
}

group G-$K {
    # a quiet way down (a script's form, which keeps the bench's list in the window), then the
    # user's look from there: the list is not this sheet's, and it is not put aside for it
    start $K $TB2
    del V1 ; del RD
    xschem unselect_all ; xschem select instance [idx xm]
    set r [xschem descend 0 0]
    xschem unselect_all
    set m0 [sheet]
    set where [at]
    look x2
    xschem undo
    check "G1 $K: a quiet way down (xschem descend 0 0), a look from there, u: the block's sheet stays in the block's window" \
        [list $r $where [at] [expr {[sheet] eq $m0}]] {1 {1 mid.sch} {1 mid.sch} 1}
    xschem undo ; xschem redo
    check "G2 $K: ...u again and U change nothing there" [list [at] [expr {[sheet] eq $m0}]] {{1 mid.sch} 1}
}

group N-$K {
    # File > Clear Schematic's verb (Ctrl-n) pressed inside a block (answered No), work on the new sheet,
    # a look: the new sheet's own list is kept at the FIRST look. The untitled sheet and its
    # autosave file are made in the suite's scratch folder, not in the startup folder.
    start $K
    set pwd0 $::env(PWD) ; set ::env(PWD) $::scratch
    del V1
    down x1
    set ::answer no
    xschem clear schematic
    set where [at]
    xschem instance colib/blk.sym 500 0 0 0 {name=x9}
    xschem wire 0 0 100 0
    xschem unselect_all
    set s2 [sheet]
    set r [look x9]
    check "N1 $K: a new sheet made inside a block, a block placed and a wire drawn, a look: the sheet as it was left" \
        [list $where $r [at] [expr {[sheet] eq $s2}]] {{0 untitled.sch} 1 {0 untitled.sch} 1}
    set got [walk undo]
    check "N2 $K: ...u walks the new sheet's two steps and stops on the empty sheet: the list is kept at the first look" \
        [list [llength $got] [xschem get instances] [xschem get wires]] {2 0 0}
    xschem set_modify 0
    set ::env(PWD) $pwd0
}

group F-$K {
    # a script's road: the way down, an edit below, `xschem go_back 2` (the way up that does not
    # reset), a quiet way down into ANOTHER block, a look from there, u
    start $K $TB2
    del V1
    down x1
    del R1
    xschem go_back 2
    xschem unselect_all
    set b1 [sheet]
    xschem undo
    check "F1 $K: an edit below, then a script's `xschem go_back 2`, u: the block's sheet does not come into the bench's window; the bench's own step is taken back (issue 2047: the edit below was dropped)" \
        [list [at] [expr {[sheet] ne $b1}] [has xm] [has V1] [has RD]] {{0 tb2.sch} 1 1 1 1}
    start $K $TB2
    del V1
    down x1
    del R1
    xschem go_back 2
    xschem unselect_all ; xschem select instance [idx xm]
    set r [xschem descend 0 0]
    xschem unselect_all
    set m0 [sheet]
    look x2
    xschem undo
    check "F2 $K: ...a quiet way down into another block, a look from there, u: that block's sheet stays under its own name" \
        [list $r [at] [expr {[sheet] eq $m0}] [has R7] [has R1]] {1 {1 mid.sch} 1 1 0}
}

group R-$K {
    # a way down that is refused: an unsaved edit with the autosave off
    start $K
    set ::autosave_backup 0
    del V1
    set s1 [sheet]
    xschem unselect_all ; xschem select instance [idx x1]
    set r [xschem descend]
    xschem unselect_all
    check "R1 $K: a way down that is refused (unsaved edit, autosave off): the window stays" \
        [list $r [xschem get descend_error] [at]] {0 unsaved-not-carried {0 tb.sch}}
    xschem undo
    check "R2 $K: ...and the list is as it was: u brings the source back" [has V1] 1
    set ::autosave_backup 1

    # the autosave switched off after the edit: the file of this window still holds the sheet, the
    # way down is made (issue 1951) and the list is kept
    start $K
    del V1
    set ::autosave_backup 0
    set r [look x1]
    xschem undo
    check "R5 $K: an edit, the autosave switched off, a look: u brings the source back" [list $r [at] [has V1]] {1 {0 tb.sch} 1}
    set ::autosave_backup 1

    # a full list: more steps than the list holds, a look, the walk against the same walk with no trip
    start $K
    for {set i 0} {$i < 85} {incr i} { xschem wire 3000 [expr {3000 + 20 * $i}] 3100 [expr {3000 + 20 * $i}] }
    set ref [llength [walk undo]]
    start $K
    for {set i 0} {$i < 85} {incr i} { xschem wire 3000 [expr {3000 + 20 * $i}] 3100 [expr {3000 + 20 * $i}] }
    set w [xschem get wires]
    look x1
    set got [llength [walk undo]]
    check "R3 $K: a full list across a look: u walks as many steps as with no trip, one wire each" \
        [list [expr {$got == $ref}] [expr {$got > 70}] [expr {$w - [xschem get wires]}]] [list 1 1 $ref]
    set fw [llength [walk redo]]
    check "R4 $K: ...and U walks them all forward again" [list $fw [xschem get wires]] [list $ref $w]
}

group O-$K {
    # File > Open below: the window is on another sheet at level 0
    start $K
    del V1
    down x1
    xschem clear force
    xschem load $TB2
    xschem unselect_all
    set s [sheet]
    xschem undo ; xschem undo ; xschem redo
    check "O1 $K: a sheet opened from inside the block: u u U change nothing on it" [list [at] [expr {[sheet] eq $s}]] {{0 tb2.sch} 1}
    check "O2 $K: ...and no folder of undo steps is left over for the bench" [llength [undo_dirs]] 0

    # a reload made below stays below and changes nothing above
    start $K
    del V1
    down x1
    xschem reload
    set where [at]
    up
    xschem undo
    check "O5 $K: File > Reload inside the block, then up: u brings the source back" [list $where [at] [has V1]] {{1 blk.sch} {0 tb.sch} 1}

    # the undo kind switched below
    start $K
    del V1
    set s1 [sheet]
    down x1
    set other [expr {$K eq {disk} ? {memory} : {disk}}]
    xschem undo_type $other ; set ::undo_type $other
    up
    xschem undo ; xschem undo ; xschem redo
    check "O3 $K: the undo kind switched below: the list is empty on the way back up" [list [at] [expr {[sheet] eq $s1}]] {{0 tb.sch} 1}
    check "O4 $K: ...and no folder of undo steps is left over" [llength [undo_dirs]] 0
}

group H-$K {
    # a symbol in hand at the way down is not written and does not come back (issue 1956): the step
    # its placement took would show nothing, so the list is not kept
    start $K
    del V1
    set s1 [sheet]
    xschem place_symbol colib/blk.sym
    set r [xschem descend]
    up
    check "H1 $K: a way down with a symbol in hand: the bench comes back without it" [list $r [at] [expr {[sheet] eq $s1}]] {1 {0 tb.sch} 1}
    set got [walk undo]
    set shown 1
    foreach s $got { if {$s eq $s1} { set shown 0 } }
    check "H2 $K: ...and no u after it is a step that shows nothing" $shown 1
}

group L-$K {
    start $K
    check "L0 $K: a new list: no folder of undo steps yet" [llength [undo_dirs]] 0
    del V1
    set n1 [llength [undo_dirs]]
    down x1
    set n2 [llength [undo_dirs]]
    del R1 ; xschem undo
    set n3 [llength [undo_dirs]]
    set ::answer no
    up
    set n4 [llength [undo_dirs]]
    set exp [expr {$K eq {disk} ? {1 1 2 1} : {0 0 0 0}}]
    check "L1 $K: folders of undo steps: after an edit, below, after a step below, back up (the block's own removed)" \
        [list $n1 $n2 $n3 $n4] $exp
    start $K
    del V1
    down x1
    catch {xschem netlist}
    up
    check "L2 $K: after a look with a netlist made below: one folder at most, the bench's own" \
        [llength [undo_dirs]] [expr {$K eq {disk} ? 1 : 0}]
    xschem undo
    check "L3 $K: ...and it is the one u reads" [has V1] 1
    # the window's undo is deleted (what a close and Quit do): nothing stays, below included
    start $K
    del V1
    down x1
    del R1
    xschem undo_type [expr {$K eq {disk} ? {memory} : {disk}}]
    check "L4 $K: the window's undo deleted while below: no folder is left, the one put aside included" \
        [llength [undo_dirs]] 0
    xschem undo_type $K ; set ::undo_type $K
    set ::answer no
    up
}

group J-$K {
    # THE LAST TAB CLOSED FROM INSIDE A BLOCK. Ctrl-w's road (close_schematic_window) asks, walks
    # up to the bench and only then clears the window; the walk up gives the bench's list back
    # (undo_park_back()), so issue 2002's emptying (last_sheet_given_up(), after the clear) is
    # what keeps `u` from putting the closed bench under the new sheet's name. The tab menu's
    # Close clears with no walk: the list put aside and its folder go there too.
    set nof [expr {$K eq {disk} ? 1 : 0}]
    # what the window is after the close: level, an untitled name, devices, wires, the `*`
    proc closed {} { list [xschem get currsch] [string match untitled* [file tail [xschem get schname]]] [xschem get instances] [xschem get wires] [xschem get modified] }
    # `u` until nothing changes and `U` until nothing changes: presses that changed the sheet
    # (the autosave is off meanwhile: the window is an untitled sheet of the startup folder)
    proc presses {} {
        set ::autosave_backup 0
        set r [list [llength [walk undo]] [llength [walk redo]] [xschem get instances] [xschem get modified]]
        xschem set_modify 0
        return $r
    }
    start $K
    del V1
    down x1
    set where [at] ; set d0 [llength [undo_dirs]]
    set ::answer no ; set ::asks 0
    close_schematic_window
    set e [closed]
    check "J1 $K: Delete on the bench, the way down, Ctrl-w, No: asked once, an empty new sheet at the top with no `*`, and u and U bring nothing back (where it stood; folders of undo steps then; questions; the window after the close; presses of u and of U that changed the sheet, devices and `*` after them)" \
        [list $where $d0 $::asks $e [presses]] [list {1 blk.sch} $nof 1 {0 1 0 0 0} {0 0 0 0}]
    check "J2 $K: ...and no folder of undo steps is left under XSCHEM_TMP_DIR" [llength [undo_dirs]] 0

    start $K $TB2
    del V1 ; del RD
    down xm ; down x2
    set where [at]
    set ::answer no ; set ::asks 0
    close_schematic_window
    set e [closed]
    check "J3 $K: two steps on the bench, two levels down, Ctrl-w, No: the same (where it stood; questions; the window; presses; folders left)" \
        [list $where $::asks $e [presses] [llength [undo_dirs]]] [list {2 blk.sch} 1 {0 1 0 0 0} {0 0 0 0} 0]

    start $K
    del V1
    down x1
    set ::answer yes ; set ::asks 0
    close_schematic_window
    set e [closed]
    set saved [rbin $TB]
    check "J4 $K: the same close answered Yes: the bench is saved without the source, then closed, and u and U bring nothing back (questions; V1 and RD in the saved file; the window; presses; folders left)" \
        [list $::asks [regexp {name=V1} $saved] [regexp {name=RD} $saved] $e [presses] [llength [undo_dirs]]] [list 1 0 1 {0 1 0 0 0} {0 0 0 0} 0]

    start $K
    del V1
    xschem save
    down x1
    set ::asks 0
    close_schematic_window
    set e [closed]
    check "J5 $K: the bench saved after its Delete, the way down, Ctrl-w: nothing is asked, and u does not put the saved bench under the new sheet's name (questions; the window; presses; folders left)" \
        [list $::asks $e [presses] [llength [undo_dirs]]] [list 0 {0 1 0 0 0} {0 0 0 0} 0]

    # Cancel: nothing is closed, the window stays where it was, and the list is the bench's still
    start $K
    set s0 [sheet]
    del V1
    set s1 [sheet]
    down x1
    set d0 [llength [undo_dirs]]
    set ::answer {} ; set ::asks 0
    close_schematic_window
    set stays [list [at] [xschem get modified] [expr {[llength [undo_dirs]] == $d0}]]
    set ::answer no
    up
    set back [list [at] [xschem get modified] [expr {[sheet] eq $s1}]]
    xschem undo
    set u1 [expr {[sheet] eq $s0}]
    xschem redo
    check "J6 $K: Cancel at that question: nothing is closed, the window stays in the block with its folders; after the way up u brings the source back and U takes it away again (questions; the window right after Cancel; back on the bench; after u; after U)" \
        [list $::asks $stays $back $u1 [expr {[sheet] eq $s1}]] [list 1 {{1 blk.sch} 0 1} {{0 tb.sch} 1 1} 1 1]

    start $K $TB2
    set s0 [sheet] ; del V1 ; set s1 [sheet] ; del RD ; set s2 [sheet]
    down xm ; down x2
    set ::answer {} ; set ::asks 0
    close_schematic_window
    set stays [at]
    set ::answer no
    up ; up
    set got_u [walk undo] ; set got_U [walk redo]
    check "J7 $K: Cancel two levels down, two steps on the bench: after both ways up u walks the two steps back and U walks them again (questions; where the window stayed; back at; u's sheets as the hand list; U's)" \
        [list $::asks $stays [at] [expr {$got_u eq [list $s1 $s0]}] [expr {$got_U eq [list $s1 $s2]}]] [list 1 {2 blk.sch} {0 tb2.sch} 1 1]

    if {!$GUI || ![winfo exists .tabs.x0]} {
        puts "skip: J8 $K the tab menu's Close from inside a block (the tab is a widget: no display, or no tab row, on this arm)"
    } else {
        start $K
        del V1
        down x1
        del R1
        set ::boxes 0
        catch {tab_ctx_cmd .tabs.x0 close} ; update idletasks
        set e [closed]
        check "J8 $K: the tab menu's Close from inside the block, a step taken there, OK: asked once, an empty new sheet, u and U bring neither the block nor the bench, no folder is left (boxes; the window; presses; folders left)" \
            [list $::boxes $e [presses] [llength [undo_dirs]]] [list 1 {0 1 0 0 0} {0 0 0 0} 0]
    }
    rename closed {} ; rename presses {}
}

if {$K eq {disk}} {
group S-$K {
    start $K
    del V1
    set s1 [sheet]
    look x1
    foreach f [undo_files] { file delete -force $f }
    set ::said {}
    xschem undo
    check "S1 the step's file gone after the look: u reads nothing back, the sheet is as it was" \
        [list [expr {[sheet] eq $s1}] [xschem get instances]] [list 1 [llength [lindex $s1 0]]]
    check "S2 ...and the status line says so" [string match {Undo: not done, the sheet is as it was.*} [xschem get statusmsg]] 1
}
}

}

# xschem ends while a window is one level down: by `exit`, and by a signal. Another process
# each (tests/headless/undo_kept_child_2008.tcl), with a copy of the fixture and a folder for
# its undo steps of its own; a bound on its life, since the watchdog cannot fire inside exec.
group Q {
    set xbin [info nameofexecutable]
    set cflags [expr {$GUI ? {--pipe -q --nolog} : {--nogui --pipe -q --nolog}}]
    set child [file join $here undo_kept_child_2008.tcl]
    foreach mode {quit signal} {
        set d [file join $scratch child_$mode]
        file mkdir [file join $d tmp]
        foreach f {tb.sch blk.sch blk.sym} { file copy -force [file join $scratch $f] [file join $d $f] }
        wbin [file join $d tb.sch] $TB0 ; wbin [file join $d blk.sch] $BLK0
        wfile [file join $d library.defs] "DEFINE devices [file join $repo xschem_libs_newsym devices]\nDEFINE colib $d"
        set rc -1
        catch {exec sh -c "env UK_DIR=$d UK_MODE=$mode timeout 120 $xbin $cflags --preinit 'set XSCHEM_TMP_DIR [file join $d tmp]' --script $child > $d/log 2>&1 < /dev/null ; echo RC=\$?"} out
        regexp {RC=(-?\d+)} $out -> rc
        set body [expr {[file exists $d/log] ? [rbin $d/log] : {}}]
        set left [lsort [glob -nocomplain -directory [file join $d tmp] -tails *]]
        set was [list [regexp -line {^UK: down=1$} $body] [regexp -line {^UK: level=1$} $body] \
            [regexp -line {^UK: folders=1$} $body] [regexp -line {^UK: done=1$} $body]]
        if {$mode eq {quit}} {
            check "Q1 a process that leaves by exit one level down, two steps of the bench put aside: it was there, and left cleanly" \
                [list $was $rc [regexp {FATAL} $body]] {{1 1 1 1} 0 0}
            check "Q2 ...and no folder of undo steps is left under its XSCHEM_TMP_DIR" $left {}
        } else {
            set em [lsearch -all -inline -glob $left xschem_emergencysave_*]
            set steps {}
            foreach e $em { lappend steps [lsort [glob -nocomplain -directory [file join $d tmp $e] -tails *]] }
            check "Q3 a process ended by a signal one level down: it was there, and the signal ended it" \
                [list $was [regexp -line {^UK: survived=1$} $body] [regexp {FATAL: signal 15} $body]] {{1 1 1 1} 0 1}
            check "Q4 ...the emergency folder is the bench's, with its two steps, and it is named on stderr" \
                [list [llength $em] [string match xschem_emergencysave_tb_* [lindex $em 0]] $steps \
                    [regexp -all -line {^EMERGENCY SAVE DIR: .*/xschem_emergencysave_tb_} $body]] {1 1 {{undo0 undo1}} 1}
            check "Q5 ...and no other folder of undo steps is left" [lsearch -all -inline -glob $left xschem_undo_*] {}
        }
    }
}

if {$GUI} {
group T {
    start disk
    del V1
    set w0 [llength [xschem windows]]
    xschem unselect_all ; xschem select instance [idx x1]
    set r [hi_descend_newwin x1 [list schematic schematic $BLK] tab 1 edit]
    update idletasks
    check "T1 the block opened in a new tab, one level down" \
        [list $r [expr {[llength [xschem windows]] - $w0}] [at]] {1 1 {1 blk.sch}}
    xschem undo ; xschem undo
    check "T2 u u in the block's tab show the block: the bench's step is not read there" [at] {1 blk.sch}
    catch {xschem new_schematic switch .drw}
    update idletasks
    xschem undo
    check "T3 back in the bench's tab u brings the source back: each tab keeps its own list" [list [at] [has V1]] {{0 tb.sch} 1}
    catch {xschem new_schematic destroy_all force}
    catch {xschem new_schematic switch .drw}
    update idletasks
    # a tab closed while it is one level down, a list put aside and a step taken below: the
    # folders of both go with the tab
    start disk
    xschem new_schematic create {} $TB2 0
    update idletasks
    set t2 [xschem get current_win_path]
    del V1
    down xm
    del R7
    set where [at]
    set d1 [llength [undo_dirs]]
    catch {xschem new_schematic destroy $t2 {}}
    update idletasks
    catch {xschem new_schematic switch .drw}
    update idletasks
    check "T4 a second tab closed one level down with the bench's list put aside: its two folders of undo steps are gone" \
        [list second-tab=[expr {$t2 ne {.drw}}] $where $d1 [llength [xschem windows]] [llength [undo_dirs]]] \
        [list second-tab=1 {1 mid.sch} 2 1 0]
    catch {xschem new_schematic destroy_all force}
    catch {xschem new_schematic switch .drw}
    update idletasks
    # a tab opened one level down by the form's road has a list of its own: a look from there keeps it
    start disk $TB2
    xschem unselect_all ; xschem select instance [idx xm]
    set r [hi_descend_newwin xm [list schematic schematic $MID] tab 1 edit]
    update idletasks
    set where [at]
    del R7
    set m1 [sheet]
    look x2
    set back [expr {[sheet] eq $m1}]
    xschem undo
    check "T5 a block opened in a new tab, an edit there, a look further down, u: the edit of that tab is taken back" \
        [list $r $where [at] $back [has R7]] {1 {1 mid.sch} {1 mid.sch} 1 1}
    xschem set_modify 0
    catch {xschem new_schematic switch .drw}
    catch {xschem new_schematic destroy_all force}
    catch {xschem new_schematic switch .drw}
    update idletasks
}
} else {
    puts "skip: T1 T2 T3 T4 T5 need a display (a new tab)"
}

start disk
finish
