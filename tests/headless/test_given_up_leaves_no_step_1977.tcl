# test_given_up_leaves_no_step_1977.tcl -- issue 1977: a thing in hand that is given up
# leaves no undo step, and Escape after `t` leaves the selected devices on the sheet
# (doc/claude/issues/1977-*.md; the cards
# `u-after-a-paste-given-up-puts-the-copy-on-the-sheet` and
# `escape-after-t-deletes-the-selected-devices`).
#
# The user's steps: a device clicked, Ctrl-c, Ctrl-v, Escape, then `u`: the copy that
# was given up stood on the sheet. And: devices selected, `t`, a text typed, Escape:
# the devices were deleted with the text. A thing in hand is a paste, a text, a symbol,
# a pin or a label of a form, a graph, an image, a screen grab; it is given up by Escape,
# by `u`, by `U`. The step such a gesture takes when it starts is taken back when it is
# given up (undo_gesture_note(), undo_gesture_drop(), src/save.c), Escape deletes only
# what the placement created (select_placement_created(), src/select.c;
# abort_placement_preview() and abort_pending_merge(), src/callback.c), and the keys `u`
# and `U` give the thing up before the undo list moves (undo_gives_up_gesture(),
# src/scheduler.c).
#
#   P*  a paste given up: `u`, `U`; what could be redone before it; a paste put down
#   T*  `t` with devices selected, Escape: the devices, the title, the autosave file, `u`
#       (since issue 2006 `t` drops the selection when it starts, so nothing rides along and
#       nothing is selected after Escape); with nothing selected; on an edited sheet; a text
#       put down
#   Y*  a symbol given up; a symbol put down
#   G*  a pin of a form (of a symbol, of a schematic), a label of a form, a graph, an image
#       and a screen grab (display only): given up by Escape, by `u` and by `U`, read after the
#       NEXT `u`, `U`, the title and the folder; with something to redo before; put down
#   GR* the forms' command given three times, as a form gives it at every key, then as G
#   GS* a screen grab asked for with a symbol, a paste or a pin in hand (display only)
#   H*  `u` pressed with a symbol, a text or a paste in hand: the thing in hand goes, no more
#   Q*  a paste given up with `u`, and `U` pressed with a paste in hand: the copy is never put
#       down by `U`, and what could be redone before Ctrl-v still can
#   B*  the autosave file of a paste: none beside a sheet with no unsaved edit, with the copy
#       in hand (issue 2005) and after the paste is given up (Escape, `u`, `U`), so the next
#       start asks nothing; an edited sheet keeps it
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R8-U-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name given_up_leaves_no_step_1977
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

# the settings of the user's form that these gestures read (src/cadence_style_rc)
proc user_settings {} {
    foreach v {cadence_compat fluid_editing orthogonal_wiring autotrim_wires
               fluid_enforce_invariants autosave_backup intuitive_interface} { set ::$v 1 }
    set ::enable_stretch 0
}
proc start {} { fresh ; user_settings ; xschem zoom_full ; update idletasks }
proc scr {x y} {
    set xo [xschem get xorigin]; set yo [xschem get yorigin]; set zm [xschem get zoom]
    list [expr {int(round(($x+$xo)/$zm))}] [expr {int(round(($y+$yo)/$zm))}]
}
set LAST {400 300}
proc key {k {st 0}} { lassign $::LAST mx my ; xschem callback .drw 2 $mx $my $k 0 0 $st ; update idletasks }
proc press {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 6 $sx $sy 0 0 0 0 ; xschem callback .drw 4 $sx $sy 0 1 0 0 }
proc release {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 5 $sx $sy 0 1 0 256 ; update idletasks }
# the pointer moved with no button held: the thing in hand follows it
proc hover {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy] ; xschem callback .drw 6 $sx $sy 0 0 0 0 }
proc clickat {x y} { press $x $y ; release $x $y }
proc ukey {} { key 117 }
proc Ukey {} { key 85 1 }
proc esc {} { key 65307 }
# the `t` key of the editor (the text dialog is answered by a stand-in). Since issue 2006 it
# drops the selection when it starts, as Tools > Insert text does: the text is placed alone
rename enter_text enter_text_1977
proc enter_text {args} { set ::tctx::retval HANDTEXT ; set ::props {} ; return }
proc tkey {} { key 116 }
# the WHOLE selection (`xschem objects -selected`): a device by its name, anything else by its
# kind and name, so that a text, a label or a wire that stays selected is read too
proc selnames {} {
    set o {}
    foreach e [xschem objects -selected] {
        set t [dict get $e type] ; set n [dict get $e name]
        lappend o [expr {$t eq {instance} ? $n : "$t:$n"}]
    }
    return [lsort $o]
}
# what a designer sees: devices, wires, texts, the `*`
proc seen {} { list [xschem get instances] [xschem get wires] [xschem get texts] [xschem get modified] }
proc edit {} { xschem wire 2000 2000 2100 2000 }
proc copy_paste {} { clickat 350 0 ; key 99 4 ; key 118 4 ; hover 380 60 }

group P {
    start
    copy_paste
    check "P0 RD clicked, Ctrl-c, Ctrl-v: the copy is in hand (13 devices, the paste under way)" \
        [list [xschem get instances] [expr {([xschem get ui_state] & 256) != 0}]] {13 1}
    esc
    check "P1 Escape: the paste is given up, 12 devices, a clean title" [seen] {12 3 0 0}
    ukey
    check "P2 `u` then does not put the copy on the sheet: 12 devices, a clean title" [seen] {12 3 0 0}
    Ukey
    check "P3 `U` then changes nothing" [seen] {12 3 0 0}
    start
    edit ; ukey
    copy_paste ; esc
    Ukey
    check "P4 an edit, `u`, a paste given up, `U`: the edit is made again" [lrange [seen] 0 1] {12 4}
    start
    edit
    copy_paste ; esc
    ukey
    check "P5 an edit, a paste given up, `u`: the EDIT is taken back, no copy appears" [lrange [seen] 0 1] {12 3}
    ukey
    check "P6 a second `u` changes nothing" [lrange [seen] 0 1] {12 3}
    start
    copy_paste ; hover 380 200 ; clickat 380 200
    check "P7 a paste put down: 13 devices and the `*`" [list [xschem get instances] [xschem get modified]] {13 1}
    ukey
    check "P8 ONE `u` takes it back" [xschem get instances] 12
    ukey
    check "P9 a second `u` changes nothing" [xschem get instances] 12
    Ukey
    check "P10 `U` puts it down again" [xschem get instances] 13
}

group T {
    start
    xschem select instance [idx R1] ; xschem select instance [idx RD]
    tkey ; hover 380 60
    check "T0 R1 and RD selected, `t`, a text typed: the text is in hand, alone (issue 2006)" \
        [list [xschem get texts] [lsearch -all -inline -regexp [selnames] {^R}] [xschem get lastsel] [expr {([xschem get ui_state] & 1024) != 0}]] {1 {} 1 1}
    esc
    check "T1 Escape gives up the text and leaves the two devices on the sheet" \
        [list [xschem get texts] [has R1] [has RD] [xschem get instances]] {0 1 1 12}
    check "T2 ...nothing is selected: `t` dropped the selection when it started (issue 2006)" [list [selnames] [xschem get lastsel]] {{} 0}
    check "T3 ...the title is clean and no autosave file was written" [list [xschem get modified] [file exists $::TBB]] {0 0}
    ukey
    check "T4 `u` then puts no text on the sheet and changes nothing" [seen] {12 3 0 0}
    Ukey
    check "T5 `U` then changes nothing" [seen] {12 3 0 0}
    start
    tkey ; hover 380 60 ; esc
    ukey
    check "T6 nothing selected, `t`, Escape, `u`: no text on the sheet, a clean title" [seen] {12 3 0 0}
    start
    edit
    set b0 [rbin $::TBB] ; set m0 [file mtime $::TBB]
    after 1100
    xschem select instance [idx RD]
    tkey ; hover 380 60 ; esc
    check "T7 on an edited sheet: the autosave file is not written again, the `*` stays" \
        [list [expr {[file mtime $::TBB] == $m0}] [expr {[rbin $::TBB] eq $b0}] [xschem get modified] [has RD]] {1 1 1 1}
    ukey
    check "T8 ...and `u` takes the EDIT back (4 wires become 3), with no text" [lrange [seen] 0 2] {12 3 0}
    start
    tkey ; hover 380 200 ; clickat 380 200
    check "T9 a text put down: it is on the sheet, with the `*`" [list [xschem get texts] [xschem get modified]] {1 1}
    ukey
    check "T10 ONE `u` takes it back" [xschem get texts] 0
    Ukey
    check "T11 `U` puts it down again" [xschem get texts] 1
}

group Y {
    start
    xschem place_symbol colib/blk.sym ; hover 380 60
    check "Y0 a symbol in hand: 13 devices, the placement under way" \
        [list [xschem get instances] [expr {([xschem get ui_state] & 8192) != 0}]] {13 1}
    esc
    check "Y1 Escape: 12 devices, a clean title, no autosave file" \
        [list [seen] [file exists $::TBB]] {{12 3 0 0} 0}
    ukey
    check "Y2 `u` then does not put the symbol on the sheet" [seen] {12 3 0 0}
    start
    xschem place_symbol colib/blk.sym ; hover 380 200 ; clickat 380 200
    check "Y3 a symbol put down: 13 devices and the `*`" [list [xschem get instances] [xschem get modified]] {13 1}
    ukey
    check "Y4 ONE `u` takes it back" [xschem get instances] 12
    ukey
    check "Y5 a second `u` changes nothing" [xschem get instances] 12
    Ukey
    check "Y6 `U` puts it down again" [xschem get instances] 13
}

group H {
    start
    edit
    xschem place_symbol colib/blk.sym ; hover 380 60
    ukey
    check "H1 an edit, a symbol in hand, `u`: the symbol is not left on the sheet" [xschem get instances] 12
    check "H2 ...the placement is over, and the edit made before it is still there" \
        [list [expr {([xschem get ui_state] & 8192) != 0}] [xschem get wires]] {0 4}
    ukey
    check "H3 the next `u` takes the edit back, and no symbol comes" [lrange [seen] 0 1] {12 3}
    Ukey
    check "H4 `U` makes the edit again, and no symbol comes" [lrange [seen] 0 1] {12 4}
    start
    edit
    xschem select instance [idx RD]
    tkey ; hover 380 60
    ukey
    check "H5 an edit, RD selected, `t`, `u`: the text is given up, RD and the edit stay" \
        [list [xschem get texts] [has RD] [xschem get wires] [expr {([xschem get ui_state] & 1024) != 0}]] {0 1 4 0}
    start
    edit
    clickat 350 0 ; key 99 4 ; key 118 4 ; hover 380 60
    ukey
    check "H6 an edit, a paste in hand, `u`: the copy goes and the edit stays (as before)" [lrange [seen] 0 1] {12 4}
}

group Q {
    start
    edit ; ukey
    copy_paste
    check "Q0 an edit, `u` (one step to redo), then a paste in hand" \
        [list [xschem get instances] [xschem get wires] [expr {([xschem get ui_state] & 256) != 0}]] {13 3 1}
    ukey
    check "Q1 `u` gives the paste up: 12 devices, the paste is over" \
        [list [xschem get instances] [xschem get wires] [expr {([xschem get ui_state] & 256) != 0}]] {12 3 0}
    esc
    check "Q2 Escape then changes nothing" [lrange [seen] 0 1] {12 3}
    Ukey
    check "Q3 `U` then does NOT put the copy down: it makes again what could be redone before Ctrl-v" \
        [lrange [seen] 0 1] {12 4}
    Ukey
    check "Q4 a second `U` changes nothing: the copy never comes" [lrange [seen] 0 1] {12 4}
    ukey ; ukey
    check "Q5 `u`, `u`: the edit is taken back and the walk stops there" [lrange [seen] 0 1] {12 3}
    start
    copy_paste
    Ukey
    check "Q6 a paste in hand and `U` with nothing to redo: the copy is not left on the sheet, the paste is over" \
        [list [xschem get instances] [expr {([xschem get ui_state] & 256) != 0}] [selnames]] {12 0 {}}
    check "Q7 ...the title is clean" [xschem get modified] 0
    esc ; ukey
    check "Q8 Escape and `u` then change nothing" [seen] {12 3 0 0}
    Ukey
    check "Q9 `U` then puts no copy on the sheet" [seen] {12 3 0 0}
    start
    edit ; ukey
    copy_paste
    Ukey
    check "Q10 an edit, `u`, a paste in hand, `U`: the copy goes, and nothing else happens" \
        [list [xschem get instances] [xschem get wires] [expr {([xschem get ui_state] & 256) != 0}]] {12 3 0}
    Ukey
    check "Q11 the next `U` makes the edit again: what could be redone before Ctrl-v still can" \
        [list [xschem get instances] [xschem get wires]] {12 4}
}

# A second xschem started on the bench the way a hand starts one (the sheet on its line; no
# --pipe, no --command), with the fixture's libraries in an rc file of the scratch folder. A
# script of its own reads whether the box `Recover unsaved changes?` comes up, answers it
# `Cancel` (which loads nothing and leaves the file) and ends the process when the start's
# offer says it is done. The offer is never made without a display.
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
set WIRE {^N 2000 2000 2100 2000 }
set RES  {^C \{devices/res\}}
group B {
    start
    copy_paste
    check "B0 a sheet just opened, a paste in hand: no autosave file is written and the title is clean (issue 2005)" \
        [list [beside] [infile $RES] [xschem get modified]] {{} nofile 0}
    esc
    check "B1 Escape: the title is clean and NO autosave file stands beside the cell" [list [xschem get modified] [beside]] {0 {}}
    ukey ; Ukey
    check "B2 `u` and `U` then change nothing and write none" [list [seen] [beside]] {{12 3 0 0} {}}
    start
    copy_paste ; ukey
    check "B3 the paste given up with `u`: a clean title, no autosave file" [list [seen] [beside]] {{12 3 0 0} {}}
    start
    copy_paste ; Ukey
    check "B4 the paste given up with `U`: a clean title, no autosave file" [list [seen] [beside]] {{12 3 0 0} {}}
    if {$GUI} {
        check "B5 a second xschem started on the bench then is asked nothing: no `Recover unsaved changes?`" \
            [second_start] {box 0 done 1 sheet tb.sch}
    } else {
        puts "skip: B5 the second start -- the offer is never made without a display"
    }
    start
    edit
    copy_paste ; esc
    check "B6 an EDITED sheet, a paste given up: the autosave file stays, with the edit and without the copy" \
        [list [xschem get modified] [beside] [infile $WIRE] [infile $RES]] {1 tb~.sch 1 2}
    if {$GUI} {
        check "B7 ...and a second xschem started on it IS asked (the row B5 can see the box)" \
            [second_start] {box 1 done 1 sheet tb.sch}
        check "B7b ...its Cancel left the file where it was" [beside] tb~.sch
    } else {
        puts "skip: B7 the second start -- the offer is never made without a display"
    }
    start
    copy_paste ; hover 380 200 ; clickat 380 200
    check "B8 a paste put DOWN: the autosave file holds the copy" [list [xschem get modified] [beside] [infile $RES]] {1 tb~.sch 3}
}

# ---- the five placements of the second pass ---------------------------------------------
# an image: the file chooser is stood in for (it is modal and waits for a hand)
set IMG [file join $repo doc xschem.png]
if {[llength [info commands tk_getOpenFile]]} { rename tk_getOpenFile tk_getOpenFile_1977 }
proc tk_getOpenFile {args} { return $::IMG }
proc nobj {} { llength [xschem objects] }
proc inhand {} { expr {([xschem get ui_state] & 16384) != 0} }
# take a thing in hand; the pointer then moves away with no button held
proc take {k} {
    switch $k {
        sympin { set ::pin_new_name HANDPIN ; set ::pin_new_dir in ; xschem add_symbol_pin -place }
        schpin { set ::pin_new_name HANDPIN ; set ::pin_new_dir in ; xschem add_sch_pin -place }
        label  { set ::label_new_name HANDLAB ; xschem add_wire_label -place }
        graph  { xschem add_graph }
        image  { xschem add_image }
        grab   {
            # the grab reads the REAL pointer (XQueryPointer): it is warped between the events
            xschem grabscreen
            event generate .drw <Motion> -warp 1 -x 200 -y 200 ; update ; after 150 ; update
            xschem callback .drw 4 200 200 0 1 0 0 ; update
            event generate .drw <Motion> -warp 1 -x 320 -y 290 ; update ; after 150 ; update
            xschem callback .drw 6 320 290 0 0 0 256 ; update
            xschem callback .drw 5 320 290 0 1 0 256 ; update
        }
    }
    hover 380 60
}
set WHAT {sympin {a pin of the Add-Pin form of a symbol} schpin {a pin of the Add-Pin form of a schematic}
          label {a label of the Add Wire Label form} graph {a graph} image {an image} grab {a screen grab}}
set KINDS {sympin schpin label graph image}
if {$GUI} { lappend KINDS grab } else { puts "skip: G-grab -- a screen grab needs a display and a pointer" }
check "G0 the picture the image rows use is there" [file exists $IMG] 1
foreach k $KINDS {
    set w [dict get $WHAT $k]
    group G-$k {
        start ; set n0 [nobj]
        take $k
        check "G-$k-0 $w in hand" [list [expr {[nobj] > $n0}] [inhand]] {1 1}
        esc
        check "G-$k-1 Escape: nothing new on the sheet, a clean title, no autosave file" \
            [list [nobj] [inhand] [xschem get modified] [beside]] [list $n0 0 0 {}]
        ukey
        check "G-$k-2 `u` then changes nothing: no `*`, no autosave file" \
            [list [nobj] [xschem get modified] [beside]] [list $n0 0 {}]
        Ukey
        check "G-$k-3 `U` then puts nothing on the sheet" [list [nobj] [xschem get modified] [beside]] [list $n0 0 {}]
        start ; edit ; ukey
        take $k ; esc
        Ukey
        check "G-$k-4 an edit, `u`, then $w given up with Escape: `U` makes the edit again" \
            [list [nobj] [xschem get wires]] [list [expr {$n0 + 1}] 4]
        start ; edit
        take $k
        ukey
        check "G-$k-5 an edit, $w in hand, `u`: it is given up and the edit stays" \
            [list [nobj] [xschem get wires] [inhand]] [list [expr {$n0 + 1}] 4 0]
        ukey
        check "G-$k-6 the next `u` takes the edit back, and nothing comes" [list [nobj] [xschem get wires]] [list $n0 3]
        Ukey
        check "G-$k-7 `U` makes the edit again, and the thing that was given up never comes" \
            [list [nobj] [xschem get wires]] [list [expr {$n0 + 1}] 4]
        start ; edit ; ukey
        take $k
        Ukey
        check "G-$k-8 an edit, `u`, $w in hand, `U`: it is given up, and nothing else happens" \
            [list [nobj] [xschem get wires] [inhand]] [list $n0 3 0]
        Ukey
        check "G-$k-8b the next `U` makes the edit again" [list [nobj] [xschem get wires]] [list [expr {$n0 + 1}] 4]
        start
        take $k
        # a label is put down on a wire; everything else on an empty place
        if {$k eq {label}} { hover 0 -60 ; clickat 0 -60 } else { hover 380 200 ; clickat 380 200 }
        check "G-$k-9 put down: it is on the sheet, with the `*`" \
            [list [expr {[nobj] > $n0}] [inhand] [xschem get modified]] {1 0 1}
        esc ; ukey
        check "G-$k-10 ONE `u` takes it away" [nobj] $n0
        ukey
        check "G-$k-11 a second `u` changes nothing" [nobj] $n0
        Ukey
        check "G-$k-12 `U` puts it back" [expr {[nobj] > $n0}] 1
    }
}
# The forms give their command again AT EVERY KEY typed in them: the old preview is taken away
# and a new one made (the re-arm of `xschem add_symbol_pin|add_sch_pin|add_wire_label -place`).
# Three times here, the name typed on each time; then as the G rows.
proc take3 {k} {
    foreach nm {HAND HANDP HANDPI} {
        set ::pin_new_name $nm ; set ::pin_new_dir in ; set ::label_new_name $nm
        switch $k {
            sympin { xschem add_symbol_pin -place }
            schpin { xschem add_sch_pin -place }
            label  { xschem add_wire_label -place }
        }
        hover 380 60
    }
}
foreach k {sympin schpin label} {
    set w [dict get $WHAT $k]
    group GR-$k {
        start ; set n0 [nobj]
        take $k ; set d1 [expr {[nobj] - $n0}] ; esc
        take3 $k
        check "GR-$k-0 $w, its command given three times as the form gives it at each key: ONE preview in hand" \
            [list [expr {[nobj] - $n0 == $d1}] [inhand] [xschem get modified] [beside]] {1 1 0 {}}
        esc
        check "GR-$k-1 Escape: nothing new on the sheet, a clean title, no autosave file" \
            [list [nobj] [inhand] [xschem get modified] [beside]] [list $n0 0 0 {}]
        ukey
        check "GR-$k-2 `u` then changes nothing: no `*`, no autosave file" \
            [list [nobj] [xschem get modified] [beside]] [list $n0 0 {}]
        start ; edit ; ukey
        take3 $k ; esc
        Ukey
        check "GR-$k-3 an edit, `u`, then the preview made three times and given up: `U` makes the edit again" \
            [list [nobj] [xschem get wires]] [list [expr {$n0 + 1}] 4]
        start ; edit
        take3 $k
        ukey
        check "GR-$k-4 an edit, the preview made three times, `u`: it is given up and the edit stays" \
            [list [nobj] [xschem get wires] [inhand]] [list [expr {$n0 + 1}] 4 0]
        ukey
        check "GR-$k-5 the next `u` takes the edit back, and nothing comes" [list [nobj] [xschem get wires]] [list $n0 3]
        start
        take3 $k
        if {$k eq {label}} { hover 0 -60 ; clickat 0 -60 } else { hover 380 200 ; clickat 380 200 }
        check "GR-$k-6 the third preview put down: ONE thing more on the sheet, with the `*`" \
            [list [expr {[nobj] - $n0 == $d1}] [inhand] [xschem get modified]] {1 0 1}
        esc ; ukey
        check "GR-$k-7 ONE `u` takes it away" [nobj] $n0
    }
}

# A screen grab asked for WITH A THING IN HAND (issue 1977, third pass): the thing in hand is
# given up and the grab is in hand like any other grab. Display arm only.
if {$GUI} {
    group GS {
        start ; set n0 [nobj]
        xschem place_symbol colib/blk.sym ; hover 380 60
        check "GS0 a symbol in hand" [list [xschem get instances] [expr {([xschem get ui_state] & 8192) != 0}]] {13 1}
        take grab
        check "GS1 a screen grab asked for with the symbol in hand: the symbol is given up, the GRAB is in hand, a clean title" \
            [list [xschem get instances] [expr {[nobj] - $n0}] [inhand] [xschem get lastsel] [xschem get modified]] {12 1 1 1 0}
        esc
        check "GS2 Escape: the picture is not left on the sheet; a clean title, no autosave file" \
            [list [nobj] [xschem get modified] [beside]] [list $n0 0 {}]
        ukey
        check "GS3 `u` then changes nothing" [list [nobj] [xschem get modified] [beside]] [list $n0 0 {}]
        start
        xschem place_symbol colib/blk.sym ; hover 380 60
        take grab
        hover 380 200 ; clickat 380 200
        check "GS4 the same, the grab put down: the picture on the sheet (not the symbol), the `*`, the autosave file" \
            [list [xschem get instances] [expr {[nobj] - $n0}] [inhand] [xschem get modified] [beside]] {12 1 0 1 tb~.sch}
        check "GS4b ...and the picture is in that file" [infile {flags=image}] 1
        esc ; ukey
        check "GS5 ONE `u` takes the picture away" [nobj] $n0
        Ukey
        check "GS6 `U` puts it back" [expr {[nobj] - $n0}] 1
        start ; edit
        copy_paste
        take grab
        check "GS7 an edit, a paste in hand, then a grab: the copy goes, the grab is in hand, the edit stays" \
            [list [xschem get instances] [xschem get wires] [expr {[nobj] - $n0}] [inhand]] {12 4 2 1}
        esc ; ukey
        check "GS8 Escape, then `u`: the picture is gone and the EDIT is taken back" \
            [list [nobj] [xschem get wires]] [list $n0 3]
        start
        take schpin
        take grab
        check "GS9 a pin of a form in hand, then a grab: the pin goes, the grab is in hand" \
            [list [xschem get instances] [expr {[nobj] - $n0}] [inhand] [xschem get modified]] {12 1 1 0}
        esc ; ukey
        check "GS10 Escape, then `u`: nothing on the sheet, a clean title, no autosave file" \
            [list [nobj] [xschem get modified] [beside]] [list $n0 0 {}]
    }
} else {
    puts "skip: GS -- a screen grab with a thing in hand needs a display and a pointer"
}
rename tk_getOpenFile {}
if {[llength [info commands tk_getOpenFile_1977]]} { rename tk_getOpenFile_1977 tk_getOpenFile }

finish
