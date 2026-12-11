# test_undo_kept_across_ase_trip_2118.tcl -- issue 2118: the undo list of a block is kept across
# ASE-L's trip to the bench and back; `u` then takes back the edit made before the trip
# (doc/claude/issues/2118-*.md; the card
# `u-takes-nothing-back-after-ase-l-took-the-window-to-the-bench-and-back-from-an-edited-block`).
#
# The user's steps: inside a block made editable, a wire drawn (the title has its `*`); ASE-L's
# Results > `Highlight Non-Converged Nodes` takes the design window to the bench and back
# (ase::with_design_current, src/ase.tcl); `u`: the wire stayed, and nothing was said. The way
# up emptied the list and the way back down read the sheet afresh.
# Now the trip puts the list of the sheet it leaves from aside (`xschem undo_trip park`,
# undo_trip_park() in src/save.c) and the engine gives it back when the window shows that
# sheet again as it was left (undo_trip_back()).
#
#   T*  per undo kind (disk, memory): one edit, the trip, `u`; two edits and the walk of `u`
#       and `U` against the walk with no trip; a step taken back before the trip is made again
#       after it; the sheet shown is the block's all along
#   G*  the list is NOT given back: the sheet came back otherwise (the flag taken off by a
#       script), something in hand at the trip, the undo off; `u` then takes nothing back and
#       brings no other sheet. A move under way is given up by the trip and the list is kept
#   B*  the bench: its own edit and its own list, as before; a trip whose script changes the
#       bench; two trips in a row
#   O*  a block entered through the question (`Yes`: the cell's own schematic, its `schematic`
#       attribute names a file that is not there): the trip's way home takes that sheet again
#       and asks nothing (red on a display before the repair pass: the question came again in
#       the middle of the trip, and `No` left the window on the bench); a block entered plainly:
#       nothing asked, as before
#   L*  a block two levels down; E* an error raised in the trip's script
#   V*  (a display) a level the question did NOT open, on a block whose attribute names a missing
#       file, not edited: entered through a view picked in the form `Descend into ...`, or
#       through its symbol. The way home does not answer `Yes` for the designer (red after
#       repair pass 1, which took the cell's own schematic there with nothing asked). TURNED BY
#       ISSUE 2177: the way home takes the sheet the level stood on (the view, the symbol), so
#       no question is due there and none comes; until that issue the question came in the trip
#   S*  only the trip uses the two commands; `xschem undo_trip back` with nothing put aside
#   D*  (a display) the entry itself, Results > `Highlight Non-Converged Nodes`, with a real
#       session and the log's readers answered by stand-ins
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R11-F-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name undo_kept_across_ase_trip_2118
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]

proc kind {k} { xschem undo_type memory ; xschem undo_type $k ; set ::undo_type $k }
proc into {} { set ::descend_readonly 0 ; down x1 }
# ASE-L's trip from where the window stands to the bench and back; `script` runs on the bench
proc trip {{script {list ok}}} { catch {ase::with_design_current $::TB $script} e ; return $e }
# the keys, and after each: wires / devices / the sheet shown
proc walk {keys} {
    set o {}
    foreach k $keys {
        if {$k eq {u}} { ukey } else { Ukey }
        lappend o [list $k [xschem get wires] [xschem get instances] [lindex [at] 1]]
    }
    return $o
}
proc home {} {
    set g 0
    while {[xschem get currsch] > 0 && [incr g] < 9} { xschem set_modify 0 ; xschem go_back 0 }
    xschem set_modify 0
}
proc stands {} { list [at] [xschem get instances] [xschem get wires] [xschem get modified] }
# the question of a way down into a block whose attribute names a missing file: counted, answered
rename ask_save ask_save_2118
proc ask_save {args} { incr ::asks ; return $::answer }
set ::asks 0 ; set ::answer yes
# a second block for a path two levels down (blk holds it only for the length of group L)
file copy -force [file join $scratch blk.sch] [file join $scratch blk2.sch]
wfile [file join $scratch blk2.sym] [string map {name=x1 name=x2} [rbin [file join $scratch blk.sym]]]

foreach K {disk memory} {
    group T-$K {
        start ; kind $K ; into
        xschem wire 300 300 400 300
        set before [stands]
        set r [trip]
        check "F2118-T1-$K a wire drawn in the block, ASE-L's trip to the bench and back: the window is on the block again with the wire and its unsaved mark" \
            [list $r [expr {[stands] eq $before}] $before] {ok 1 {{1 blk.sch} 3 3 1}}
        check "F2118-T2-$K ...`u` takes the wire back; a second `u` finds nothing more; `U` draws it again; the sheet shown is the block's at every press" \
            [walk {u u U U u}] {{u 2 3 blk.sch} {u 2 3 blk.sch} {U 3 3 blk.sch} {U 3 3 blk.sch} {u 2 3 blk.sch}}
        home
        # two edits: the walk after the trip is the walk with no trip
        start ; kind $K ; into
        xschem wire 300 300 400 300 ; xschem wire 300 400 400 400
        set notrip [walk {u u u U U U u}]
        home
        start ; kind $K ; into
        xschem wire 300 300 400 300 ; xschem wire 300 400 400 400
        trip
        check "F2118-T3-$K two wires drawn, the trip, then u u u U U U u: each press shows what it shows with no trip (a hand list: 3, 2, 2, 3, 4, 4, 3 wires)" \
            [list [walk {u u u U U U u}] [lmap s $notrip {lindex $s 1}]] [list $notrip {3 2 2 3 4 4 3}]
        home
        # a step that could be made again before the trip can be made again after it
        start ; kind $K ; into
        xschem wire 300 300 400 300 ; xschem wire 300 400 400 400
        ukey
        set before [stands]
        trip
        check "F2118-T4-$K two wires drawn and the second taken back with `u` BEFORE the trip: after it the block is as it was left, Shift-u draws the second wire again, and u u walks both back" \
            [list [expr {[stands] eq $before}] [lmap s [walk {U U u u u}] {lindex $s 1}]] {1 {4 4 3 2 2}}
        home
    }
    group G-$K {
        # the sheet that comes back is the file's, not the one that was left
        start ; kind $K ; into
        xschem wire 300 300 400 300 ; xschem set_modify 0
        trip
        check "F2118-G1-$K the unsaved mark taken off by a script before the trip: the block comes back as its file holds it (no wire), so the list is NOT given back: `u` and `U` change nothing and bring no other sheet" \
            [list [stands] [walk {u u U}]] {{{1 blk.sch} 3 2 0} {{u 2 3 blk.sch} {u 2 3 blk.sch} {U 2 3 blk.sch}}}
        home
        # a copy on the pointer at the trip: as before this issue (the copy does not come back, the list is not kept)
        start ; kind $K ; into
        xschem wire 300 300 400 300
        clickat 100 0 ; key 99 4 ; key 118 4 ; hover 140 60
        set hand [expr {([xschem get ui_state] & 256) != 0}]
        trip
        esc ; esc
        check "F2118-G2-$K a copy on the pointer when the trip starts (Ctrl-c, Ctrl-v in the block): as before this issue, the copy is gone after the trip, the wire stays and `u` takes nothing back" \
            [list $hand [stands] [walk {u u}]] {1 {{1 blk.sch} 3 3 1} {{u 3 3 blk.sch} {u 3 3 blk.sch}}}
        home
        # a move under way at the trip: the trip gives it up first, as Escape does (issue 2028),
        # so nothing is in hand when the list goes aside: it is kept
        start ; kind $K ; into
        xschem wire 300 300 400 300
        clickat 100 0 ; key 109 ; hover 140 30
        set moving [expr {([xschem get ui_state] & 32) != 0}]
        trip
        esc ; esc
        check "F2118-G4-$K a move under way when the trip starts (R1 clicked, `m`): the trip gives the move up, the list is kept and `u` takes the wire back" \
            [list $moving [lindex [stands] 0] [lmap s [walk {u u}] {lindex $s 1}]] {1 {1 blk.sch} {2 2}}
        home
        # the undo switched off
        start ; kind $K ; into
        xschem wire 300 300 400 300
        xschem set no_undo 1
        trip
        xschem set no_undo 0
        check "F2118-G3-$K the undo switched off at the trip: nothing is kept and `u` takes nothing back" \
            [list [stands] [walk {u}]] {{{1 blk.sch} 3 3 1} {{u 3 3 blk.sch}}}
        home
    }
    group B-$K {
        # an edit on the bench, an edit in the block, the trip: each sheet's `u` is its own
        start ; kind $K
        xschem wire 2000 2000 2100 2000
        into ; xschem wire 300 300 400 300
        trip
        set inblock [walk {u u u}]
        xschem set_modify 0 ; xschem go_back 0
        set up [stands]
        check "F2118-B1-$K a wire on the bench, then one in the block, the trip: in the block `u` takes the block's wire back and never shows the bench (12 devices); up on the bench its own wire is there and `u` takes it back, as before" \
            [list $inblock $up [walk {u u}]] {{{u 2 3 blk.sch} {u 2 3 blk.sch} {u 2 3 blk.sch}} {{0 tb.sch} 12 4 1} {{u 3 12 tb.sch} {u 3 12 tb.sch}}}
        home
        # the trip's script changes the bench
        start ; kind $K ; into
        xschem wire 300 300 400 300
        trip {xschem wire 2000 2000 2100 2000 ; xschem set_modify 0 ; list ok}
        check "F2118-B2-$K a trip whose script draws on the bench: the block's list still comes back, and no press of `u` or `U` puts the bench into the block's window" \
            [list [stands] [walk {u u U}]] {{{1 blk.sch} 3 3 1} {{u 2 3 blk.sch} {u 2 3 blk.sch} {U 3 3 blk.sch}}}
        home
        # two trips, an edit between them
        start ; kind $K ; into
        xschem wire 300 300 400 300
        trip
        xschem wire 300 400 400 400
        trip
        check "F2118-B3-$K two trips with a second wire drawn between them: u u u U U walks both wires (3, 2, 2, 3, 4)" \
            [lmap s [walk {u u u U U}] {lindex $s 1}] {3 2 2 3 4}
        home
        # the trip asked on the bench itself makes no way up and down: as before
        start ; kind $K
        xschem wire 2000 2000 2100 2000
        trip
        check "F2118-B4-$K with the window on the bench itself the entry makes no trip: `u` takes the wire back, as before" \
            [walk {u}] {{u 3 12 tb.sch}}
        home
    }
    group O-$K {
        # entered through the question, answered Yes once; every question after it would be answered No
        start ; kind $K ; set ::descend_readonly 0
        xschem instance colib/blk.sym 700 0 0 0 {name=x9 schematic=colib/gone.sch}
        xschem unselect_all ; xschem select instance [idx x9]
        set ::asks 0 ; set ::answer yes
        xschem descend -fallback ; xschem unselect_all
        set in [at]
        xschem wire 300 300 400 300
        set before [stands]
        set ::asks 0 ; set ::answer no
        set r [trip]
        check "F2118-O1-$K a block whose attribute names a missing file, entered with `Yes` (the cell's own schematic), a wire, the trip: nothing is asked during the trip, the window is in the block again as it was left, `u` takes the wire back and `U` draws it again" \
            [list $in $r $::asks [expr {[stands] eq $before}] [walk {u U}]] {{1 blk.sch} ok 0 1 {{u 2 3 blk.sch} {U 3 3 blk.sch}}}
        set ::answer yes
        home
        # entered plainly: nothing is asked, as before
        start ; kind $K ; into
        xschem wire 300 300 400 300
        set ::asks 0
        set r [trip]
        check "F2118-O2-$K a block entered plainly: the trip asks nothing and `u` takes the wire back, as before" \
            [list $r $::asks [walk {u}]] {ok 0 {{u 2 3 blk.sch}}}
        home
    }
    group L-$K {
        # two levels down: blk holds blk2 for the length of this group
        set blk0 [rbin [file join $scratch blk.sch]]
        set f [open [file join $scratch blk.sch] a] ; puts $f "C {colib/blk2.sym} 500 0 0 0 {name=x2}" ; close $f
        start ; kind $K ; set ::descend_readonly 0 ; down x1 ; down x2
        xschem wire 300 300 400 300
        set before [stands]
        set r [trip]
        check "F2118-L1-$K a block two levels down, a wire, the trip: the window is on that sheet again as it was left, and u, U, u walk the wire" \
            [list $r [expr {[stands] eq $before}] [lindex $before 0] [walk {u U u}]] {ok 1 {2 blk2.sch} {{u 2 3 blk2.sch} {U 3 3 blk2.sch} {u 2 3 blk2.sch}}}
        home
        set f [open [file join $scratch blk.sch] w] ; fconfigure $f -translation binary ; puts -nonewline $f $blk0 ; close $f
        # an error raised in the trip's script
        start ; kind $K ; into
        xschem wire 300 300 400 300
        set r [trip {error boom}]
        check "F2118-E1-$K the trip's script raises an error: the error comes out, the window is in the block again with the wire, and u, U walk it" \
            [list [string match *boom* $r] [stands] [walk {u U}]] {1 {{1 blk.sch} 3 3 1} {{u 2 3 blk.sch} {U 3 3 blk.sch}}}
        home
    }
    if {!$GUI} {
        puts "skip: F2118-V1-$K V2-$K -- the question of a way down is asked only on a display"
    } else {
        group V-$K {
            # A LEVEL THE QUESTION DID NOT OPEN, on a block whose attribute names a missing file, not
            # edited: the trip's way home does not answer `Yes` for the designer. Since issue 2177
            # it takes the sheet the level stood on, where no question is due (the stand-in would
            # answer No, and counts): the window is on that sheet again and nothing was asked.
            # ...entered through a view picked in the form `Descend into ...` (the form sets
            # hi_descend_view_path for the one way down)
            wfile [file join $scratch alt.sch] "[rbin [file join $scratch blk.sch]]N 900 900 1000 900 {lab=ALT}"
            start ; kind $K ; set ::descend_readonly 0
            xschem instance colib/blk.sym 700 0 0 0 {name=x9 schematic=colib/gone.sch}
            xschem unselect_all ; xschem select instance [idx x9]
            set ::asks 0 ; set ::answer yes
            set ::hi_descend_view_path [file join $scratch alt.sch]
            xschem descend -fallback ; set ::hi_descend_view_path {} ; xschem unselect_all
            set in [list [at] $::asks]
            set ::asks 0 ; set ::answer no
            set r [trip]
            check "F2118-V1-$K a block whose attribute names a missing file, entered through a view picked in the form (nothing asked), not edited, the trip: nothing is asked in the trip either, and the window is on that view again (issue 2177; never the cell's own schematic)" \
                [list $in $::asks $r [at]] {{{1 alt.sch} 0} 0 ok {1 alt.sch}}
            set ::answer yes
            home
            file delete -force [file join $scratch alt.sch]
            # ...entered through its symbol (the form's view `symbol`)
            if {$K eq {disk}} {
                start ; kind $K ; set ::descend_readonly 0
                xschem instance colib/blk.sym 700 0 0 0 {name=x9 schematic=colib/gone.sch}
                xschem unselect_all ; xschem select instance [idx x9]
                set ::asks 0 ; set ::answer yes
                xschem descend_symbol ; xschem unselect_all
                set in [list [at] $::asks]
                set ::asks 0 ; set ::answer no
                set r [trip]
                check "F2118-V2-$K the same block entered through its symbol (nothing asked), not edited, the trip: nothing is asked in the trip either, and the window is in the symbol again (issue 2177)" \
                    [list $in $::asks $r [at]] {{{1 blk.sym} 0} 0 ok {1 blk.sym}}
                set ::answer yes
                home
            }
        }
    }
}
kind disk

group S {
    start
    check "F2118-S1 `xschem undo_trip back` with nothing put aside, and `xschem undo_trip drop`: 0, no error, the list as it was" \
        [list [catch {xschem undo_trip back} r] $r [catch {xschem undo_trip drop} r] $r] {0 0 0 0}
    xschem wire 2000 2000 2100 2000
    set p [xschem undo_trip park]
    set mid [walk {u}]
    set b [xschem undo_trip back]
    check "F2118-S2 the two commands by hand on the bench: put aside (`u` finds nothing meanwhile), given back (the sheet is as it was): `u` takes the wire back" \
        [list $p $mid $b [walk {u}]] {1 {{u 4 12 tb.sch}} 1 {{u 3 12 tb.sch}}}
    start
    xschem wire 2000 2000 2100 2000
    set p [xschem undo_trip park]
    xschem wire 2000 2200 2100 2200
    set b [xschem undo_trip back]
    check "F2118-S3 ...and with the sheet changed meanwhile the list is given up: `u` walks only what was drawn since, and never past it" \
        [list $p $b [walk {u u}]] {1 0 {{u 4 12 tb.sch} {u 4 12 tb.sch}}}
    # only ASE-L's trip puts a list aside: a script's own quiet way up and down is as it was
    set users {}
    foreach f [glob -directory [file join $repo src] *.tcl] {
        # the tip-of-the-day bank quotes the trip's line in a question's proof: it asks nothing
        if {[file tail $f] eq {startup_quiz_bank.tcl}} { continue }
        set fd [open $f] ; set t [read $fd] ; close $fd
        if {[regexp {xschem undo_trip} $t]} { lappend users [file tail $f] }
    }
    check "F2118-S4 `xschem undo_trip` is asked by ASE-L's trip alone: one Tcl file of the product names it, and there only ase::with_design_current" \
        [list $users [regexp -all {xschem undo_trip} [info body ase::with_design_current]]] {ase.tcl 2}
}

if {!$GUI} {
    puts "skip: F2118-D rows need a display (the ASE-L session window and its Results menu)"
} else {
    group D {
        # a real session on a bench of its own (the layout of group G of
        # test_ase_way_home_is_asked_1957), the design window one level down in the block
        start
        set mlib [file join $scratch mlib]
        file mkdir [file join $mlib bench schematic] [file join $mlib mblk schematic] [file join $mlib mblk symbol]
        wfile [file join $mlib bench schematic bench.sch] "$head
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -30 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}
C {devices/res} 350 0 0 0 {name=RD value=9k}
C {devices/lab_pin} 350 -30 0 0 {name=l9 lab=IN}
C {devices/lab_pin} 350 30 0 0 {name=l10 lab=0}
C {mlib/mblk} 500 0 0 0 {name=x1}
C {devices/lab_pin} 460 0 0 0 {name=l5 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=l6 lab=0}"
        file copy -force [file join $scratch blk.sch] [file join $mlib mblk schematic mblk.sch]
        file copy -force [file join $scratch blk.sym] [file join $mlib mblk symbol mblk.sym]
        library_new_view mlib bench ngspice_state1 ngspice_state1
        set gkey [ase::session_key mlib bench ngspice_state1]
        ase::session_open $gkey [file normalize [xschem cellview_path mlib/bench ngspice_state1]]
        set st [ase::session_state $gkey]
        dict set st rundir [file join $scratch mrun]
        dict set st analyses {{type op enabled 1}}
        ase::session_update $gkey $st
        ase::open_state mlib bench ngspice_state1
        update
        ase::ui::design_window $gkey
        update
        xschem set readonly 0
        set ::descend_readonly 0
        down x1
        xschem wire 300 300 400 300
        set before [stands]
        # the log of a run that names a node that did not converge, answered by stand-ins
        rename ::ase::ui::conv_logtext ::ase::ui::conv_logtext_2118
        rename ::ase::ui::conv_failing ::ase::ui::conv_failing_2118
        proc ::ase::ui::conv_logtext {key} { return {a log} }
        proc ::ase::ui::conv_failing {key} { return [list in] }
        set rc [catch {ase::ui::conv_highlight_door $gkey} e]
        update
        rename ::ase::ui::conv_logtext {} ; rename ::ase::ui::conv_logtext_2118 ::ase::ui::conv_logtext
        rename ::ase::ui::conv_failing {} ; rename ::ase::ui::conv_failing_2118 ::ase::ui::conv_failing
        check "F2118-D1 a real session, the design window in the block with a wire drawn: Results > `Highlight Non-Converged Nodes` (its door) makes the trip and the window is on the block again with the wire and its mark" \
            [list $rc [expr {[stands] eq $before}] [lindex $before 0] [lindex $before 3]] {0 1 {1 mblk.sch} 1}
        check "F2118-D2 ...and `u` takes the wire back; `U` draws it again" \
            [lmap s [walk {u U}] {lrange $s 0 1}] {{u 2} {U 3}}
        xschem set_modify 0 ; catch {xschem go_back 0} ; xschem set_modify 0
        catch {ase::ui::close_window $gkey}
        catch {ase::session_close $gkey}
        update
        file delete -force $mlib [file join $scratch mrun]
    }
}
rename ask_save {} ; rename ask_save_2118 ask_save
file delete -force [file join $scratch blk2.sch] [file join $scratch blk2.sym]
finish
