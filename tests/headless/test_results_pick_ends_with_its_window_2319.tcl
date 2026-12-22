# test_results_pick_ends_with_its_window_2319.tcl -- issue 2319
#
# The Results window starts a pick on the sheet (a key that fills the window, pressed with
# no device selected: `rdw::key`, `rdw::pick_start`): the canvas's press and Escape are the
# pick's until the pick ends. The window was closed and the pick stayed: the next click on
# the sheet still went to the pick and built the window again. Now the pick ends when the
# Results window goes, by every way it goes, and when the tab or the schematic window it
# was started in goes; the sheet is as Escape leaves it.
#
#   P*  the pick ends with the window: the column's Close, the window manager's close, a
#       `destroy` by other code; a pick that a way down has paused; the next click; a
#       click of the pick whose button is still down
#   E*  the sheet after it is the sheet after Escape; nothing is said
#   L*  what stays as it was: the window closed with no pick; Escape in the window ends
#       the pick and keeps the window; a widget inside the window that is destroyed ends
#       no pick
#   S*  the pick ends with its own sheet: the tab it was started in is closed, the separate
#       schematic window it was started in is closed, the Results window standing
#   H*  the test home and the X server's pointer are left as the suite found them
#
# Every row but the last needs a display (the window and the canvas's bindings are Tk's).
source [file join [file dirname [info script]] scratch.tcl]
set suite_name results_pick_ends_with_window_2319
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]
source [file join [file dirname [info script]] door_in_hand_lib_2113.tcl]

# ---------------------------------------------------------------- the test home and the pointer
# What this suite finds, for its last row: every file of the test home (name, size, hash)
# and where the X server's pointer stands. The fixture's own folder is left out.
set ::home_is_test [expr {[__scratch_home_armed] && [__scratch_env XSCHEM_TEST_HOME] ne {real}}]
proc home_snap {} {
    if {!$::home_is_test} { return {} }
    set home [file normalize $::env(HOME)] ; set o {} ; set todo [list $home]
    while {[llength $todo]} {
        set d [lindex $todo 0] ; set todo [lrange $todo 1 end]
        foreach p [lsort -unique [concat [glob -nocomplain -directory $d *] [glob -nocomplain -directory $d -types hidden *]]] {
            if {[file tail $p] in {. ..} || [string first $::scratch [file normalize $p]] == 0} continue
            # the regression's own record of its display lane is not this suite's
            if {$d eq $home && [file tail $p] eq {lane.display}} continue
            set n [string range $p [expr {[string length $home] + 1}] end]
            if {[file type $p] eq {directory}} { lappend todo $p ; lappend o [list $n/ - -] ; continue }
            set h - ; catch {set h [format %08x [zlib crc32 [rbin $p]]]}
            set z - ; catch {set z [file size $p]}
            lappend o [list $n $z $h]
        }
    }
    return [lsort $o]
}
proc home_diff {a b} {
    set o {}
    foreach e $a { set was([lindex $e 0]) $e }
    foreach e $b {
        set n [lindex $e 0]
        if {![info exists was($n)]} { lappend o [list + {*}$e] } elseif {$was($n) ne $e} { lappend o [list ~ {*}$e was {*}[lrange $was($n) 1 2]] }
        unset -nocomplain was($n)
    }
    foreach n [lsort [array names was]] { lappend o [list - $n] }
    return $o
}
proc pointer_at {} { set xy {} ; if {$::GUI} { catch {set xy [winfo pointerxy .]} } ; return $xy }
set ::home0 [home_snap] ; set ::ptr0 [pointer_at]
# a window that closes writes the places of the windows into the home: not from this suite
proc ::store_geom {args} {}

set SLOTS {<ButtonPress-1> <ButtonRelease-1> <Key-Escape> <B1-Motion> <Double-Button-1>}
# what the canvas holds in the five places the pick takes
proc slots {{cv .drw}} { set o {} ; foreach s $::SLOTS { lappend o [bind $cv $s] } ; return $o }
proc is_pick {cv} { expr {[string match *pick_click* [bind $cv <ButtonPress-1>]] ? 1 : 0} }
# the sheet as the pick leaves it: the five places, the cursor, the hint's record, the record
# of the pick's line in the status line, and whether the status line still reads that line
# (what else the status line shows is the pointer's and moves with it)
proc sheet_side {} {
    list [slots] [.drw cget -cursor] [info exists ::rdw::hint(slot)] [info exists ::rdw::hint(cv)] \
        [info exists ::rdw::fieldsaid] [string match {*Results window*} [line]]
}
# a fresh sheet, the window open, the pick started; answers what the canvas held before
proc armed {} {
    begin_case ; set ::tabbed_interface 1
    catch {rdw::pick_end} ; catch {destroy .rdw} ; update
    set before [slots]
    rdw::open ; update
    set ::ARMED [rdw::pick_start] ; update idletasks
    set ::CIW {}
    return $before
}
# a click of the left button on the canvas, as Tk hands it to the canvas's own bindings
proc canvas_click {x y} {
    lassign [scr $x $y] sx sy
    event generate .drw <ButtonPress-1> -x $sx -y $sy ; update
    event generate .drw <ButtonRelease-1> -x $sx -y $sy ; update
}
proc said {} { set n 0 ; foreach l $::CIW { if {[string match {*Results window*} $l] || [string match {*given up*} $l]} { incr n } } ; return $n }
proc tidy19 {} { catch {rdw::pick_end} ; catch {destroy .rdw} ; xschem unselect_all ; xschem set_modify 0 ; update }

set T3 [file join $scratch t3_2319.sch]

if {!$GUI} {
    puts "skip: D2319-P1 D2319-P2 D2319-P3 D2319-P4 D2319-P5 D2319-P6 D2319-E1 D2319-L1 D2319-L2 D2319-L4 D2319-S1 D2319-S2 the Results window and the canvas's bindings -- every row needs a display"
} else {
    file copy -force [file join $scratch blk.sch] $T3
    group P {
        set r {}
        foreach door {entry corner destroy} {
            set before [armed]
            set a [list $::ARMED [rdw::pick_running] [is_pick .drw]]
            switch -- $door {
                entry   { .rdw.b.close invoke }
                corner  { uplevel #0 [wm protocol .rdw WM_DELETE_WINDOW] }
                destroy { destroy .rdw }
            }
            update
            lappend r [list $a [winfo exists .rdw] [rdw::pick_running] [is_pick .drw] [expr {[slots] eq $before}] [said]]
            tidy19
        }
        check "D2319-P1 the Results window's pick started (the canvas's press is the pick's), then the window closed by the column's Close: the window is gone, the pick has ended, the canvas holds in its five places what it held before the pick, nothing is said" \
            [lindex $r 0] [list {1 1 1} 0 0 0 1 0]
        check "D2319-P2 the same, the window closed as the window manager's close closes it (the command of `wm protocol .rdw WM_DELETE_WINDOW`)" \
            [lindex $r 1] [list {1 1 1} 0 0 0 1 0]
        check "D2319-P3 the same, the window taken down by other code (`destroy .rdw`)" \
            [lindex $r 2] [list {1 1 1} 0 0 0 1 0]
        # the next click on the sheet
        set before [armed]
        .rdw.b.close invoke ; update
        canvas_click 350 0
        check "D2319-P4 after the close the next click on the sheet is the editor's: it selects the device under it (RD), the Results window is not built again, no pick runs" \
            [list [selnames] [winfo exists .rdw] [rdw::pick_running] [said]] [list RD 0 0 0]
        tidy19
        # a pick that is paused (a way down pauses it) when the window goes
        set before [armed]
        set sus [rdw::pick_suspend] ; update idletasks
        set mid [list $sus [rdw::pick_running] [is_pick .drw]]
        .rdw.b.close invoke ; update
        check "D2319-P5 a pick that is paused (`rdw::pick_suspend`, as a way down pauses it: the canvas handed back, the mode still on record) when the window is closed: the record is gone too, the canvas as before the pick, no error" \
            [list $mid [winfo exists .rdw] [rdw::pick_running] [is_pick .drw] [expr {[slots] eq $before}]] [list {1 1 0} 0 0 0 1]
        tidy19
        # the button of a click of the pick is still down when the window goes
        set before [armed]
        lassign [scr 350 0] sx sy
        event generate .drw <ButtonPress-1> -x $sx -y $sy ; update
        set mid [list [winfo exists .rdw] [rdw::pick_running]]
        destroy .rdw ; update
        event generate .drw <ButtonRelease-1> -x $sx -y $sy ; update
        check "D2319-P6 a click of the pick whose button is still down when the window goes (the press did the pick's work at once): the pick ends, and the release that follows is the sheet's and is nothing -- nothing selected, nothing under way, no `*`, nothing said, the window not built again" \
            [list $mid [rdw::pick_running] [winfo exists .rdw] [selnames] [xschem get ui_state] [xschem get modified] [said]] [list {1 1} 0 0 {} 0 0 0]
        tidy19
    }
    group E {
        # the sheet after the close against the sheet after Escape
        set before [armed]
        event generate .drw <Key-Escape> ; update
        set esc [list [rdw::pick_running] [winfo exists .rdw] [sheet_side]]
        tidy19
        set before2 [armed]
        .rdw.b.close invoke ; update
        set clo [list [rdw::pick_running] [sheet_side]]
        check "D2319-E1 the sheet after the close is the sheet after Escape: Escape on the canvas ends the pick and keeps the window; the close ends the pick; the canvas's five places, the cursor, the hint's record and the pick's line in the status line read the same after both, and that line is down" \
            [list [lrange $esc 0 1] [lindex $clo 0] [expr {[lindex $esc 2] eq [lindex $clo 1]}] [lrange [lindex $clo 1] 2 5] [expr {$before eq $before2}]] [list {0 1} 0 1 {0 0 0 0} 1]
        tidy19
    }
    group L {
        # the window closed with no pick
        begin_case ; set ::tabbed_interface 1
        catch {rdw::pick_end} ; catch {destroy .rdw} ; update
        set before [slots]
        rdw::open ; update ; set ::CIW {}
        .rdw.b.close invoke ; update
        check "D2319-L1 the window closed with no pick running: gone, the canvas untouched, nothing said, no error" \
            [list [winfo exists .rdw] [rdw::pick_running] [expr {[slots] eq $before}] [said]] [list 0 0 1 0]
        tidy19
        # Escape in the window itself
        set before [armed]
        event generate .rdw <Key-Escape> ; update
        check "D2319-L2 Escape typed in the Results window ends the pick and keeps the window, as before" \
            [list [rdw::pick_running] [winfo exists .rdw] [expr {[slots] eq $before}]] [list 0 1 1]
        tidy19
        # a widget inside the Results window goes while a pick runs: Tk hands its end to the
        # toplevel's binding too, and that is not the window's end
        set before [armed]
        frame .rdw.gone2319 ; update idletasks
        destroy .rdw.gone2319 ; update
        check "D2319-L4 a widget inside the Results window is destroyed while a pick runs (a row, a button, a pane built again): the window stays and the pick still runs, the canvas still the pick's" \
            [list $::ARMED [winfo exists .rdw] [rdw::pick_running] [is_pick .drw]] [list 1 1 1 1]
        tidy19
    }
    group S {
        # the pick's own sheet goes while the Results window stays: its tab
        begin_case ; set ::tabbed_interface 1
        catch {rdw::pick_end} ; catch {destroy .rdw} ; update
        set before [slots]
        xschem new_schematic create {} $T3 ; update
        rdw::open ; update
        set a [list [rdw::pick_start] [xschem get current_win_path] [is_pick .drw]] ; update idletasks
        set ::CIW {}
        xschem set_modify 0 ; xschem new_schematic destroy .x1.drw {} ; update
        set e [list $a [xschem get current_win_path] [winfo exists .rdw] [rdw::pick_running] [is_pick .drw] [expr {[slots] eq $before}] [said]]
        canvas_click 350 0
        lappend e [selnames] [rdw::pick_running]
        check "D2319-S1 the pick started with its sheet in a second tab, and that tab closed while the Results window stays: the pick ends with its tab -- the window stays, no pick runs, the canvas the tabs share is as before the pick, nothing is said -- and the next click on the first tab's sheet is the sheet's own (it selects RD)" \
            $e [list {1 .x1.drw 1} .drw 1 0 0 1 0 RD 0]
        tidy19
        # its separate schematic window
        begin_case ; set ::tabbed_interface 1
        catch {rdw::pick_end} ; catch {destroy .rdw} ; update
        set before [slots]
        xschem new_schematic create_window {} $T3 ; update ; after 300 ; update
        set W [xschem get current_win_path]
        rdw::open ; update
        set a [list [rdw::pick_start] [expr {$W ne {.drw}}] [is_pick $W] [is_pick .drw]] ; update idletasks
        set ::CIW {}
        xschem set_modify 0 ; xschem new_schematic destroy $W {} ; update
        set e [list $a [xschem get current_win_path] [winfo exists .rdw] [rdw::pick_running] [is_pick .drw] [expr {[slots] eq $before}] [said]]
        raise . ; update
        set again [rdw::pick_start] ; update idletasks
        lappend e [list $again [rdw::pick_running] [is_pick .drw]]
        rdw::pick_end ; update idletasks
        lappend e [list [rdw::pick_running] [expr {[slots] eq $before}]]
        check "D2319-S2 the pick started in a separate schematic window, and that window closed while the Results window stays: the pick ends with its window -- the Results window stays, no pick is on record, the main window's canvas untouched, nothing said; a pick started afterwards takes the main window's canvas and ends as a pick ends" \
            $e [list {1 1 1 0} .drw 1 0 0 1 0 {1 1 1} {0 1}]
        tidy19
    }
    file delete $T3
}
catch {rdw::pick_end} ; catch {destroy .rdw}
door_lib_end

# ---------------------------------------------------------------- H: the suite's end
if {$::home_is_test} {
    check "D2319-H1 this suite leaves the test home and the X server's pointer as it found them: every file under the home has the name, the size and the hash it had at the suite's start, none is made and none is gone, and the pointer stands where it stood (no row of this suite moves it)" \
        [list [home_diff $::home0 [home_snap]] [pointer_at]] [list {} $::ptr0]
} else {
    puts "skip: D2319-H1 the home of this run is a person's own, not a test home (run by hand, or XSCHEM_TEST_HOME=real): it is not walked, so what this suite leaves in it is not compared (tests/headless/run_suites.sh gives the suite a test home)"
}
finish
