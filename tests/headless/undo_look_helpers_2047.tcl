# undo_look_helpers_2047.tcl -- the fixture and the helpers shared by the suites of issues
# 2047, 2048 and 2049 (test_undo_kept_when_block_is_as_it_was_2047.tcl,
# test_u_says_why_after_a_way_up_2048.tcl, test_in_hand_costs_one_step_2049.tcl): the undo
# list of a sheet across a look into a block. Sourced after scratch.tcl and
# way_down_fixture_1956.tcl (tb with V1, RD, R1 and x1 of blk; blk with R1), with `suite_name`
# set by the caller. Not a suite of its own. The same helpers as the suite of issue 2008.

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
set SYM [file join $scratch blk.sym]
set BLK0 [rbin $BLK]
set MID0 [rbin $MID]
set TB20 [rbin $TB2]
set SYM0 [rbin $SYM]

# the question of the way back up from an edited sheet: answered by a stand-in that counts
set ::answer no
rename ask_save ask_save_look
set ::asks 0
proc ask_save {args} { incr ::asks ; return $::answer }
# the Command window, by a stand-in that answers nothing (and ends with return)
rename ciw_echo ciw_echo_look
proc ciw_echo {args} { lappend ::said [lindex $args 0] ; return }
set ::said {}
proc said {pat} { return [llength [lsearch -all -regexp $::said $pat]] }

proc wbin {p body} { set f [open $p w] ; fconfigure $f -translation binary ; puts -nonewline $f $body ; close $f }
# the boxes, by stand-ins that answer nothing
set ::boxes 0
foreach b {alert_ tk_messageBox} {
    if {[info commands $b] ne {}} {
        rename $b ${b}_look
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
# the way down through the road of the form `Descend into ...` (it unselects everything first)
proc formdown {inst} { hi_descend_current $inst [list schematic schematic $::BLK] 1 edit }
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
# `u` pressed once with a mark in the status line first: what the status line reads after it
# ("-" when `u` said nothing), and what the Command window was told (counted by the caller)
proc u_says {} {
    xschem statusmsg {MARK}
    set ::said {}
    xschem undo
    set t [xschem get statusmsg]
    if {$t eq {MARK}} { return - }
    return $t
}
set ::tmpn 0
proc undo_dirs {} { return [glob -nocomplain -directory $::XSCHEM_TMP_DIR xschem_undo_*] }
# the bench as saved, an undo list of the given kind in a folder of its own
proc start {kind {file {}}} {
    # leave whatever level the last group ended on, then the files as the fixture wrote them
    set guard 0
    while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back 0 }
    catch {xschem abort_operation}
    xschem set_modify 0
    wbin $::BLK $::BLK0 ; wbin $::MID $::MID0 ; wbin $::TB2 $::TB20 ; wbin $::TB $::TB0 ; wbin $::SYM $::SYM0
    fresh
    set ::XSCHEM_TMP_DIR [file join $::scratch tmp[incr ::tmpn]]
    file mkdir $::XSCHEM_TMP_DIR
    xschem undo_type memory
    xschem undo_type $kind
    set ::undo_type $kind
    set ::answer no
    set ::asks 0
    set ::said {}
    if {$file ne {}} { xschem load $file ; xschem unselect_all }
    foreach p [glob -nocomplain -directory $::scratch tb2~.sch mid~.sch blk~.sch blk~.sym] { file delete -force $p }
}
