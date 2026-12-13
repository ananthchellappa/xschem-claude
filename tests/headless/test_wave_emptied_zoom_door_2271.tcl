## test_wave_emptied_zoom_door_2271.tcl -- issue 2271: in the Waveform Viewer a
## zoom made on a strip after a delete emptied it is not held through another
## result shown from the results bar, nor through a saved state.
##
## WHAT WAS FOUND (the second closing read of issue 2221): a waveform
## deleted so that its strip is empty, a right-button box drawn (every strip
## on the box), then the results bar, or Session > Save State and Load State.
## Every other strip drops such a zoom at these doors, which rebuild the
## window from what is stored. The emptied strip had no stored X, and the door
## wrote the X ON SCREEN for it: the zoom. Under Shared X every strip of the
## subwindow stayed on the zoom, held there through later runs; the zoom went
## into the state file.
## NOW the door writes the X the strip had when the delete emptied it, the
## note the delete leaves in the strip (wviewer::emptied_note_x, read by
## wviewer::emptied_x_held): the zoom is dropped in the emptied strip as in
## every other.
##
## Bands (both arms)
##   H2271-A  wviewer::emptied_x_held with a note and without one
## Bands (display arm only)
##   H2271-D  the five doors, Shared X off and on, the emptied strip third and
##            first: a zoom after the delete, the door; the results bar and
##            then Save State and Load State
##   H2271-F  what Save State writes; a tab not in view; the controls (no
##            strip emptied; a zoom BEFORE the delete)
##   H2271-K  one key further on: f and a longer run, u and U
##
## REGISTERED IN `hcases` AND `dcases`.
##
## Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
##   tests/headless/run_suites.sh --nogui test_wave_emptied_zoom_door_2271
##   tests/headless/run_suites.sh test_wave_emptied_zoom_door_2271
##   tests/headless/run_suites.sh --logdir test_wave_emptied_zoom_door_2271

source [file join [file dirname [info script]] scratch.tcl]
set scratch [test_scratch wave_emptied_zoom_door_2271]
source [file join [file dirname [info script]] wave_xy_lib.tcl]

group H2271-A {
    set T [dict create traces {t1} logx 0 logy 0 x1 {} x2 {} y1 {} y2 {}]
    set E [dict create traces {} logx 0 logy 0 x1 {} x2 {} y1 0 y2 1]
    set N [dict replace $E xemptied {0 1e-08}]
    # what the screen holds at the door: a zoom on every strip; the emptied
    # strip's X is a carried one (blank ends in `left`)
    set rt [dict create cur [dict create x1 3e-9 x2 6e-9 y1 0 y2 1] left [dict create x1 0 x2 1e-08 y1 0 y2 1]]
    set re [dict create cur [dict create x1 3e-9 x2 6e-9 y1 0 y2 1] left [dict create x1 {} x2 {} y1 0 y2 1]]
    set g [pcall wviewer::emptied_x_held [list $T $N $T] 0 [list $rt $re $rt]]
    check "H2271-A1 THE DOOR WRITES THE X OF THE DELETE (wviewer::emptied_x_held): an emptied strip with its note, a zoom on screen: the strip is handed on with the note's X (before: the zoom's, 3e-9 to 6e-9), the note taken off, and the other strips as they are: {the X written; the note is gone; the others}" \
        [list [list [wviewer::dget [lindex $g 1] x1 -] [wviewer::dget [lindex $g 1] x2 -]] [dict exists [lindex $g 1] xemptied] \
              [expr {[lindex $g 0] eq $T && [lindex $g 2] eq $T}]] [list {0 1e-08} 0 1]
    set g [pcall wviewer::emptied_x_held [list $T $E $T] 0 [list $rt $re $rt]]
    check "H2271-A2 ...a strip with no note is written with the X on screen, as before this issue" \
        [list [wviewer::dget [lindex $g 1] x1 -] [wviewer::dget [lindex $g 1] x2 -]] {3e-9 6e-9}
    set g [pcall wviewer::emptied_x_held [list $T $N $T] 1 [list $rt $re $rt]]
    check "H2271-A3 ...under Shared X, the emptied strip not the first and the first naming no X: the note's X goes into the first strip too (before: the zoom's), so the strips of the subwindow come back on it: {the first strip; the emptied strip; the third}" \
        [list [list [wviewer::dget [lindex $g 0] x1 -] [wviewer::dget [lindex $g 0] x2 -]] \
              [list [wviewer::dget [lindex $g 1] x1 -] [wviewer::dget [lindex $g 1] x2 -]] \
              [list [wviewer::dget [lindex $g 2] x1 -] [wviewer::dget [lindex $g 2] x2 -]]] \
        [list {0 1e-08} {0 1e-08} {{} {}}]
    check "H2271-A4 ...and who is passed by is as before: a strip whose X is not a carried one (a strip Graph > Add Graph made: numbers in the record's left) keeps its model and its note to the letter; so does every strip when the view is not one record a strip: {a fresh strip; a view of another length}" \
        [list [expr {[pcall wviewer::emptied_x_held [list $T $N $T] 0 [list $rt $rt $rt]] eq [list $T $N $T]}] \
              [expr {[pcall wviewer::emptied_x_held [list $T $N $T] 0 [list $rt $re]] eq [list $T $N $T]}]] {1 1}
    # NO STATE FILE HOLDS THE NOTE (wviewer::state_note_off, PURE)
    set E [dict create traces {} x1 1e-9 x2 4e-9 xemptied {0 1e-08}]
    set W [dict create traces {t} x1 {} x2 {}]
    set vd [dict create open 1 sharedx 0 graphs [list $W $E] tabs [list [dict create name A layout [dict create sharedx 0 graphs [list $E $W]]] [dict create name B layout [dict create sharedx 0 graphs [list $W]]]]]
    set clean [dict create open 0 graphs [list $W $W] tabs [list [dict create name A layout [dict create graphs [list $W]]]]]
    set off [pcall wviewer::state_note_off $vd]
    check "H2271-A5 NO STATE FILE HOLDS THE NOTE: wviewer::state_note_off takes the key off every strip of a state's viewer dict, the flat strips and each tab's, and leaves the strip's own X; a dict with no note, an empty one and one that is no dict come back to the letter; wviewer::snapshot hands on nothing else (both its ways out) and wviewer::restore reads nothing else: {the word in what comes back; the emptied strip of the flat keys; of the first tab; no note: to the letter; empty; no dict; the ways out of snapshot that ask it; restore asks it before it reads the strips}" \
        [list [regexp -all xemptied $off] [lindex [dict get $off graphs] 1] [lindex [dict get [lindex [dict get $off tabs] 0] layout graphs] 0] \
              [expr {[pcall wviewer::state_note_off $clean] eq $clean}] [pcall wviewer::state_note_off {}] [pcall wviewer::state_note_off "a \{"] \
              [list [regexp -all {return \[wviewer::state_note_off } [info body ::wviewer::snapshot]] [regexp -all {\mreturn \$d\M|return \[dict replace \$prev open 0\]} [info body ::wviewer::snapshot]]] \
              [expr {[string first {set vdict [wviewer::state_note_off $vdict]} [info body ::wviewer::restore]] >= 0 && [string first {set vdict [wviewer::state_note_off $vdict]} [info body ::wviewer::restore]] < [string first {wviewer::dget $vdict graphs} [info body ::wviewer::restore]]}]] \
        [list 0 [dict create traces {} x1 1e-9 x2 4e-9] [dict create traces {} x1 1e-9 x2 4e-9] 1 {} "a \{" {2 0} 1]
}

if {!$GUI} {
    puts "skip: H2271-D, H2271-F and H2271-K need a display (the real viewer, a real right-button box and real keys)"
    ms_end
}

## four plain strips over the transient: {v(a)} {v(b) v(a)} {v(b)} {v(a)}; the
## fixture's run is 10 ns long and 1 V high; the history starts there
proc hd_base {sub} {
    set key [ms_session $sub tbhd]
    ms_both $::ms_raw 1.0
    pcall wviewer::open $key
    ms_ready $key
    pcall wviewer::attach_raw $key $::ms_raw tran
    pcall wviewer::add_trace $key 0 v(a)
    foreach i {1 2 3} { pcall wviewer::add_graph $key }
    pcall wviewer::add_trace $key 1 v(b)
    pcall wviewer::add_trace $key 1 v(a)
    pcall wviewer::add_trace $key 2 v(b)
    pcall wviewer::add_trace $key 3 v(a)
    update
    pcall wviewer::clear_history $key
    return $key
}
proc hd_door {door key} {
    set r {}
    switch -- $door {
        rawbar {
            set o [file join [file dirname $::ms_raw] other.raw]
            ms_tran $o 10e-9 1.0
            set r [pcall wviewer::rawbar_load $key $o]
        }
        rawbar_same { set r [pcall wviewer::rawbar_load $key $::ms_raw] }
        display_raw { set r [pcall wviewer::display_raw $key $::ms_raw tran v(b)] }
        state {
            pcall ase::ui::viewer_snapshot $key
            set r [pcall ase::ui::viewer_restore $key]
        }
        close_restore {
            pcall ase::ui::viewer_snapshot $key
            pcall wviewer::close $key
            update
            set r [pcall ase::ui::viewer_restore $key]
            ms_ready $key
        }
    }
    update
    return $r
}
set ::hd_doors {
    rawbar        {the results bar, another file (wviewer::rawbar_load)}
    rawbar_same   {the results bar, the same file}
    display_raw   {wviewer::display_raw}
    state         {Save State and Load State (ase::ui::viewer_snapshot, ase::ui::viewer_restore)}
    close_restore {the window closed and its state restored}
}
## two ends in the engine's short form (a blank end stays blank)
proc hd_short {ends} {
    set o {}
    foreach v $ends { if {[string is double -strict $v]} { lappend o [format %.4g $v] } else { lappend o $v } }
    return $o
}
## the X window the model stores for strip gi, in the engine's short form
proc hd_stored {key gi} { return [hd_short [ms_stored $key $gi]] }
## 1 when every strip draws an X inside the first run's range (0 to 10 ns)
proc hd_in_data {key} {
    foreach x [ms_xs $key] {
        lassign $x a b
        if {![string is double -strict $a] || ![string is double -strict $b]} { return 0 }
        if {$a < -1e-12 || $b > 1.0001e-08 || $b <= $a} { return 0 }
    }
    return 1
}
## 1 when every strip is on a zoom (none shows the run's whole range)
proc hd_all_zoomed {key} {
    foreach x [ms_xs $key] { if {$x eq {0 1e-08}} { return 0 } }
    return 1
}
proc hd_longer {key} {
    ms_tran $::ms_raw 20e-9 2.0
    file mtime $::ms_raw [expr {[file mtime $::ms_raw] + 5}]
    set r [ms_ctrlr $key]
    update
    return $r
}
proc hd_keyf {key} {
    lassign [ms_inpix $key 0] px py
    if {![ms_focus $key]} { return NOFOCUS }
    ms_ev $key <Motion> -x $px -y $py -state 0
    ms_ev $key <KeyPress-f> -x $px -y $py
    ms_ev $key <KeyRelease-f> -x $px -y $py
    ms_ctx $key
    return ok
}
set ::hd_whole {{0 1e-08} {0 1e-08} {0 1e-08} {0 1e-08}}

group H2271-D {
    foreach {door dname} $::hd_doors {
        foreach {var sx e zin vname} {
            off 0 2 0 {Shared X off, the third strip emptied, the box drawn in the first strip}
            on  1 2 2 {Shared X ON, the third strip emptied, the box drawn in the emptied strip}
            on1 1 0 1 {Shared X ON, the FIRST strip emptied, the box drawn in the second strip}
        } {
            set key [hd_base d_${door}_$var]
            ms_shared $key $sx
            pcall wviewer::delete_items {} [list [list $e 0]] {} $key
            update
            ms_b3box $key $zin
            set z [hd_all_zoomed $key]
            set r [hd_door $door $key]
            check "H2271-D1 A ZOOM MADE AFTER THE DELETE IS DROPPED AT THE DOOR, $dname; $vname: after the door every strip shows the run's range, the emptied one the X it had when it was emptied (before: the emptied strip on the box[expr {$sx ? {, and every strip of the subwindow with it} : {}}]), and the X the door stored for it is that one: {the door answered; every strip was on the box; the X drawn after the door; the X stored in the emptied strip}" \
                [list [string match ERR:* $r] $z [ms_xs $key] [hd_stored $key $e]] [list 0 1 $::hd_whole {0 1e-08}]
            if {$door eq {rawbar}} {
                set r2 [hd_door state $key]
                check "H2271-D2 ...and THEN Save State and Load State ($vname): every strip still shows the run's range and the emptied strip's stored X is the same (before: the box, through both doors): {the restore answered; the X drawn; the X stored in the emptied strip}" \
                    [list [string match ERR:* $r2] [ms_xs $key] [hd_stored $key $e]] [list 0 $::hd_whole {0 1e-08}]
            }
            ms_done $key
        }
    }
    check "H2271-D no background error" $::ms_bg {}
}

group H2271-F {
    # WHAT Save State WRITES, and that it writes nothing in the window
    foreach sx {0 1} {
        set key [hd_base f_save$sx]
        ms_shared $key $sx
        pcall wviewer::delete_items {} {{2 0}} {} $key
        update
        ms_b3box $key 0
        set g0 [ms_gs $key]
        set x0 [ms_xs $key]
        set snap [pcall wviewer::snapshot $key {}]
        set sg [lindex [wviewer::dget $snap graphs {}] 2]
        set s0 [lindex [wviewer::dget $snap graphs {}] 0]
        check "H2271-F1 WHAT Save State WRITES (Shared X [expr {$sx ? {ON} : {off}}]; the third strip emptied, then a right-button box): the emptied strip is written with the X it had when it was emptied (before: the box's), with no note; [expr {$sx ? {the first strip with the same X} : {the first strip with no X}}]; and the window is left to the letter, the zoom on screen and the note in the strip: {the emptied strip's X in the state; a note in the state; the first strip's X in the state; the model as it was; the picture as it was; the live strip still holds its note}" \
            [list [hd_short [list [wviewer::dget $sg x1 {}] [wviewer::dget $sg x2 {}]]] [dict exists $sg xemptied] \
                  [hd_short [list [wviewer::dget $s0 x1 {}] [wviewer::dget $s0 x2 {}]]] \
                  [expr {[ms_gs $key] eq $g0}] [expr {[ms_xs $key] eq $x0}] [dict exists [lindex [ms_gs $key] 2] xemptied]] \
            [list {0 1e-08} 0 [expr {$sx ? {0 1e-08} : {{} {}}}] 1 1 1]
        ms_done $key
    }
    # a tab that is not in view when the state is saved
    foreach sx {0 1} {
        set key [hd_base f_tab$sx]
        ms_shared $key $sx
        pcall wviewer::delete_items {} {{2 0}} {} $key
        update
        ms_b3box $key 0
        set z [hd_all_zoomed $key]
        set nt [pcall wviewer::new_tab $key]
        update
        set r [hd_door state $key]
        set ids [lmap tr [wviewer::tab_records $key] {wviewer::dget $tr id ?}]
        pcall wviewer::select_tab [lindex $ids 0] $key
        update
        check "H2271-F2 A TAB NOT IN VIEW AT Save State (Shared X [expr {$sx ? {ON} : {off}}]): a waveform deleted in the first tab, a right-button box, a second tab opened and in view, the state saved and loaded, back to the first tab: every strip shows the run's range (before: the emptied strip on the box[expr {$sx ? {, and every strip with it} : {}}]): {the restore answered; two tabs; every strip was on the box; the X drawn}" \
            [list [string match ERR:* $r] [llength $ids] $z [ms_xs $key]] [list 0 2 1 $::hd_whole]
        ms_done $key
    }
    # THE CONTROLS, the same before and after this issue
    foreach door {rawbar_same state} {
        set key [hd_base f_ctl_$door]
        ms_shared $key 1
        ms_b3box $key 0
        set z [hd_all_zoomed $key]
        set r [hd_door $door $key]
        check "H2271-F3 THE CONTROL, no strip emptied ($door, Shared X on): a right-button box, the door: every strip drops the zoom, as before this issue: {the door answered; every strip was on the box; the X drawn}" \
            [list [string match ERR:* $r] $z [ms_xs $key]] [list 0 1 $::hd_whole]
        ms_done $key
        set key [hd_base f_pre_$door]
        ms_b3box $key 0
        set zx [ms_x $key 2]
        pcall wviewer::delete_items {} {{2 0}} {} $key
        update
        set r [hd_door $door $key]
        check "H2271-F4 THE CONTROL, a zoom made BEFORE the delete ($door, Shared X off): the X the strip had when it was emptied is the box's, and the emptied strip comes back on it, as before this issue; the strips that hold a waveform drop it: {the door answered; it was a zoom; the emptied strip is on it; the three others}" \
            [list [string match ERR:* $r] [expr {$zx ne {0 1e-08}}] [expr {[ms_x $key 2] eq $zx}] [list [ms_x $key 0] [ms_x $key 1] [ms_x $key 3]]] \
            [list 0 1 1 {{0 1e-08} {0 1e-08} {0 1e-08}}]
        ms_done $key
    }
    check "H2271-F no background error" $::ms_bg {}
}

group H2271-K {
    # ONE KEY FURTHER ON after the door
    set key [hd_base k1]
    pcall wviewer::delete_items {} {{2 0}} {} $key
    update
    ms_b3box $key 0
    hd_door rawbar_same $key
    set f [hd_keyf $key]
    set xf [ms_xs $key]
    set c [hd_longer $key]
    check "H2271-K1 Shared X off; the delete, a box, the results bar, then f and a run twice as long read with Ctrl-R: the three strips that hold a waveform show the run whole, and the emptied strip stays on the X it had when it was emptied, held there (before: on the box): {f; the X drawn after f; Ctrl-R; the X drawn}" \
        [list $f $xf $c [ms_xs $key]] [list ok $::hd_whole ok {{0 2e-08} {0 2e-08} {0 1e-08} {0 2e-08}}]
    ms_done $key
    set key [hd_base k2]
    ms_shared $key 1
    pcall wviewer::delete_items {} {{2 0}} {} $key
    update
    ms_b3box $key 2
    hd_door rawbar_same $key
    set h [pcall wviewer::history_depth $key]
    set u [ms_keyu $key]
    set tu [lmap t [ms_trs $key] {llength $t}]
    set xu [ms_xs $key]
    set U [ms_keyU $key]
    check "H2271-K2 Shared X on; the delete, a box, the results bar, then u and U (the two steps are the delete and the box): u takes the box back and U gives it again, and with the zoom dropped at the door every strip is on the run's range each time, the emptied strip empty (before: every strip on the box after the door): {steps after the door; u; waveforms a strip; the X drawn; U; waveforms a strip; the X drawn}" \
        [list $h $u $tu $xu $U [lmap t [ms_trs $key] {llength $t}] [ms_xs $key]] \
        [list {2 0} ok {1 2 0 1} $::hd_whole ok {1 2 0 1} $::hd_whole]
    ms_keyu $key
    set u2 [ms_keyu $key]
    check "H2271-K3 ...and u twice more: the deleted waveform is back, every strip on the run's range, nothing stored for the strip that was emptied: {u; waveforms a strip; the X drawn; the X stored in that strip}" \
        [list $u2 [lmap t [ms_trs $key] {llength $t}] [ms_xs $key] [hd_stored $key 2]] [list ok {1 2 1 1} $::hd_whole {{} {}}]
    check "H2271-K no background error" $::ms_bg {}
    ms_done $key
}

## ---- H2271-S: NO STATE FILE HOLDS THE NOTE -----------------------------------
## The note of the X a delete left a strip with (the key `xemptied`) belongs to
## the session that made the delete. A strip that names an X of its own at
## the door kept it in what was handed on, and it went into the FILE: an X
## typed in Graph > `Axes...`, Log X ticked, an X stored by a pan with an arrow
## key, an X stored by a strip moved. Read here: the file on disk.
proc hs_notes {key} { return [lmap G [ms_gs $key] {expr {[dict exists $G xemptied] ? 1 : 0}}] }
## the state saved as Session > Save State does it; the file's text
proc hs_save {key} {
    pcall ase::ui::viewer_snapshot $key
    pcall ase::session_save $key
    set fd [open [file join [file dirname $::ms_raw] s.state] r] ; set t [read $fd] ; close $fd
    return $t
}
proc hs_keyright {key gi} {
    lassign [ms_inpix $key $gi] px py
    if {![ms_focus $key]} { return NOFOCUS }
    ms_ev $key <Motion> -x $px -y $py -state 0
    ms_ev $key <KeyPress-Right> -x $px -y $py
    ms_ev $key <KeyRelease-Right> -x $px -y $py
    ms_ctx $key
    return ok
}
group H2271-S {
    set got {}
    foreach {name gi script} {
        typed 2 { ms_axes $key 2 {x1 1e-9 x2 4e-9} }
        logx  2 { ms_axis $key 2 {Log X} ; update }
        pan   2 { hs_keyright $key 2 }
        moved 0 { pcall wviewer::move_strip 2 0 $key ; update }
    } {
        set key [hd_base s_$name]
        pcall wviewer::delete_items {} {{2 0}} {} $key
        update
        eval $script
        set G [lindex [ms_gs $key] $gi]
        set own [expr {[wviewer::dget $G x1 {}] ne {} || [wviewer::dget $G x2 {}] ne {} || [string is true -strict [wviewer::dget $G logx 0]]}]
        set before [list [llength [wviewer::dget $G traces {}]] $own [dict exists $G xemptied]]
        set txt [hs_save $key]
        lappend got [list $name $before [regexp -all xemptied $txt] [regexp -all {\mgraphs\M} $txt] [lindex [hs_notes $key] $gi]]
        if {$name eq {typed}} {
            # the same file with the key put back into the emptied strip, as a
            # build before this rule wrote it; read in a session of its own
            set sf [file join [file dirname $::ms_raw] s.state]
            set st [pcall ase::state_load $sf]
            set v [dict get $st viewer]
            set gs [dict get $v graphs]
            lset gs 2 [dict replace [lindex $gs 2] xemptied {0 1e-08}]
            dict set st viewer [dict replace $v graphs $gs]
            pcall ase::state_save $sf $st
            set fd [open $sf r] ; set held [regexp -all xemptied [read $fd]] ; close $fd
            ms_done $key
            ase::session_open $key $sf
            # the window not opened: the state saved again as it was read
            set txt2 [hs_save $key]
            # opened from that file
            pcall ase::state_save $sf $st
            catch {ase::session_close $key}
            ase::session_open $key $sf
            set r [pcall ase::ui::viewer_restore $key]
            ms_ready $key
            update
            set old [list $held [regexp -all xemptied $txt2] [string match ERR:* $r] [hs_notes $key] [hd_stored $key 2] [lindex [ms_xs $key] 2]]
        }
        ms_done $key
    }
    check "H2271-S1 THE STATE FILE ON DISK HOLDS NO NOTE, also for an emptied strip that names an X of its own at the save (before: the word `xemptied` was in the file for each of these): {per case: the case; the strip at the save: waveforms, an X or Log X of its own, the note in the window's model; the word xemptied in the file; the file holds the strips; the window's model keeps its note}" \
        $got {{typed {0 1 1} 0 1 1} {logx {0 1 1} 0 1 1} {pan {0 1 1} 0 1 1} {moved {0 1 1} 0 1 1}}
    check "H2271-S2 A STATE FILE WRITTEN WITH THE NOTE (a build before this rule) is read without it: saved again with its window not opened the file holds no note; opened, no strip of the window holds one, and the strip is on the X the file gives it: {the file held the word; the word after a save with the window not opened; the restore failed; a note per strip; the emptied strip's stored X; the X it draws}" \
        $old {1 0 0 {0 0 0 0} {1e-09 4e-09} {1e-09 4e-09}}
    check "H2271-S no background error" $::ms_bg {}
}

ms_end
