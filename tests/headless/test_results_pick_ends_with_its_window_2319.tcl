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
#   T*  the first tab's close, at which two sheets change places: a pick of the first tab
#       ends, a pick of the second goes on, on its own sheet
#   K*  what a close did rightly before that: a tab or window other than the pick's is
#       passed over; the pick's own second tab or window ends it, by the tab menu's Close,
#       the key Control-w and the window manager's close
#   A*  the key given again while the pick runs: in another schematic window the pick and
#       its record stay; in another tab the pick becomes that tab's
#   W*  the main window closed while another schematic window stands: no pick is left
#   O*  the close of the only tab (with separate windows: of the only schematic window),
#       which deletes no place and clears the sheet where it stands: the pick ends
#   H*  the test home and the X server's pointer are left as the suite found them
#
# Every row but the last needs a display (the window and the canvas's bindings are Tk's);
# the rows T1, T3, K2, K4 and O1 need the X server's own keys and pointer.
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
# the same click with a time of its own: two clicks at one place in two rows are then two
# clicks, not a double click
set T19 100000
proc click19 {x y} {
    lassign [scr $x $y] sx sy ; incr ::T19 5000
    event generate .drw <ButtonPress-1> -x $sx -y $sy -time $::T19 ; update
    event generate .drw <ButtonRelease-1> -x $sx -y $sy -time [expr {$::T19 + 60}] ; update
}
proc said {} { set n 0 ; foreach l $::CIW { if {[string match {*Results window*} $l] || [string match {*given up*} $l]} { incr n } } ; return $n }
proc tidy19 {} { catch {rdw::pick_end} ; catch {destroy .rdw} ; xschem unselect_all ; xschem set_modify 0 ; update }

set T3 [file join $scratch t3_2319.sch]
# the X server's own keys and pointer (tests/headless/real_keys.py), for the closes a
# designer makes with them
set RK19 [file join [file dirname [info script]] real_keys.py]
proc rk {args} {
    set ::rk_done 0 ; set ::rk_out {}
    set fd [open "|python3 [list $::RK19] $::env(DISPLAY) run $args 2>@1" r]
    fconfigure $fd -blocking 0
    fileevent $fd readable [list apply {{fd} { append ::rk_out [read $fd] ; if {[eof $fd]} { catch {close $fd} ; set ::rk_done 1 } }} $fd]
    set t [after 20000 {set ::rk_done 2}]
    vwait ::rk_done ; after cancel $t
    update ; after 120 ; update
    return $::rk_done
}
proc rootpt {x y} { lassign [scr $x $y] sx sy ; list [expr {[winfo rootx .drw] + $sx}] [expr {[winfo rooty .drw] + $sy}] }
proc real19 {} {
    if {![info exists ::env(DISPLAY)] || [catch {exec python3 $::RK19 $::env(DISPLAY) probe} probe] || ![string match {real_keys: ok*} $probe]} {
        return "no real pointer here ([expr {[info exists probe] ? [string range $probe 0 80] : {no DISPLAY}}])"
    }
    return {}
}
# the pick as its records hold it: whether one runs, the tab or window on record, whether
# the canvas on record still exists, whether the main window's canvas is the pick's
proc pk {} {
    list [rdw::pick_running] [expr {[info exists ::rdw::pick(ctx)] ? $::rdw::pick(ctx) : {-}}] \
        [expr {[info exists ::rdw::pick(canvas)] ? [winfo exists $::rdw::pick(canvas)] : {-}}] [is_pick .drw]
}
# the sheet of the tab or window in front
proc front19 {} { file tail [xschem get schname] }
# two tabs, the Results window open and a pick started with the first (1) or the second (2)
# tab in front; answers what the start answered
proc tabs19 {front} {
    begin_case ; set ::tabbed_interface 1
    catch {rdw::pick_end} ; catch {destroy .rdw} ; update
    xschem new_schematic create {} $::T3 ; update ; xschem set_modify 0
    if {$front == 1} { xschem new_schematic switch .drw ; update ; xschem set_modify 0 }
    rdw::open ; update
    set r [rdw::pick_start] ; update idletasks
    set ::CIW {}
    return $r
}
# a click on the device R1 of the sheet in front, the whole sheet in view
proc onR1 {{how handed}} {
    xschem zoom_full ; update
    lassign [at_of R1] x y
    if {$how eq {real}} {
        lassign [rootpt $x $y] ax ay ; rk m:$ax,$ay w:200 bd:1 w:60 bu:1 w:300 ; update idletasks
    } else {
        click19 $x $y
    }
}

if {!$GUI} {
    puts "skip: D2319-P1 D2319-P2 D2319-P3 D2319-P4 D2319-P5 D2319-P6 D2319-E1 D2319-L1 D2319-L2 D2319-L4 D2319-S1 D2319-S2 D2319-T1 D2319-T2 D2319-T3 D2319-T4 D2319-K1 D2319-K2 D2319-K3 D2319-K4 D2319-K5 D2319-K6 D2319-A1 D2319-A2 D2319-W1 D2319-W2 D2319-W3 D2319-W4 D2319-O1 D2319-O2 D2319-O3 D2319-O4 the Results window and the canvas's bindings -- every row needs a display"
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
    # ------------------------------------------------------------ the closes of tabs and windows
    # Two tabs: the bench in the first, a second sheet in the second; `front` says which one
    # is in front when the pick is started. The first tab is never deleted: at its close its
    # sheet and another tab's change places, and the place that goes is the other one's.
    group T {
        set real [real19]
        # the first tab closed, the pick started in it: by its tab menu's Close
        set a [tabs19 1]
        set rc [catch {tab_ctx_cmd .tabs.x0 close} err] ; update
        set e [list $a $rc [front19] [winfo exists .rdw] [pk] [said]]
        onR1
        lappend e [selnames] [rdw::pick_running]
        check "D2319-T2 two tabs, the pick started in the FIRST tab, and that tab closed by its tab menu's Close: the pick ends with its sheet -- the other sheet stands in the first tab's place, the Results window stays, no pick runs, nothing is said -- and a click on the device of the sheet that came selects it" \
            $e [list 1 0 t3_2319.sch 1 {0 - - 0} 0 R1 0]
        tidy19
        # the first tab closed, the pick started in the second: it goes on, on its own sheet
        set a [tabs19 2]
        xschem new_schematic switch .drw ; update ; xschem set_modify 0
        set rc [catch {tab_ctx_cmd .tabs.x0 close} err] ; update
        set e [list $a $rc [front19] [winfo exists .rdw] [pk] [said]]
        onR1
        lappend e [selnames] [rdw::pick_running]
        event generate .rdw <Key-Escape> ; update
        lappend e [pk]
        check "D2319-T4 two tabs, the pick started in the SECOND tab, and the FIRST tab closed by its tab menu's Close: the pick goes on, on its own sheet, which now stands in the first tab's place -- a click on its device goes to the pick and selects nothing -- and Escape ends it" \
            $e [list 1 0 t3_2319.sch 1 {1 .drw 1 1} 0 {} 1 {0 - - 0}]
        tidy19
        if {$real ne {}} {
            puts "skip: D2319-T1 D2319-T3 D2319-K2 D2319-K4 the closes by the X server's own keys and pointer -- $real"
        } else {
            set a [tabs19 1]
            raise . ; update ; focus -force .drw ; update ; after 200 ; update
            lassign [rootpt 300 100] x y ; rk m:$x,$y w:250 k:Control_L+w w:500 ; update
            set e [list $a [front19] [winfo exists .rdw] [pk] [said]]
            onR1 real
            lappend e [selnames] [rdw::pick_running]
            check "D2319-T1 (the X server's own keys and pointer) two tabs, the pick started in the FIRST tab, and the key Control-w on its sheet: the pick ends with its sheet, the other sheet stands in the first tab's place, nothing is said, and a click on that sheet's device selects it" \
                $e [list 1 t3_2319.sch 1 {0 - - 0} 0 R1 0]
            tidy19
            set a [tabs19 2]
            raise . ; update ; after 200 ; update
            set x [expr {[winfo rootx .tabs.x0] + 12}] ; set y [expr {[winfo rooty .tabs.x0] + 8}]
            rk m:$x,$y w:200 bd:1 w:60 bu:1 w:300 ; update
            xschem set_modify 0
            focus -force .drw ; update ; lassign [rootpt 300 100] x y ; rk m:$x,$y w:250 k:Control_L+w w:500 ; update
            set e [list $a [front19] [winfo exists .rdw] [pk] [said]]
            onR1 real
            lappend e [selnames] [rdw::pick_running]
            check "D2319-T3 (the X server's own keys and pointer) two tabs, the pick started in the SECOND tab, a click on the first tab's button and the key Control-w on the first tab's sheet: the pick goes on, on its own sheet in the first tab's place, and a click on its device goes to the pick" \
                $e [list 1 t3_2319.sch 1 {1 .drw 1 1} 0 {} 1]
            tidy19
        }
    }
    # what a close did rightly before the first tab's close was looked at: held as it is
    group K {
        set a [tabs19 1]
        set rc [catch {tab_ctx_cmd .tabs.x1 close} err] ; update
        set e [list $a $rc [front19] [pk] [said]]
        click19 350 0
        lappend e [selnames] [rdw::pick_running]
        check "D2319-K1 the pick started in the first tab, and the SECOND tab closed by its tab menu's Close: a tab other than the pick's is passed over -- the pick still runs, the canvas is still the pick's, and a click on the bench's device goes to the pick" \
            $e [list 1 0 tb.sch {1 .drw 1 1} 0 {} 1]
        tidy19
        set a [tabs19 2]
        xschem new_schematic switch .drw ; update ; xschem set_modify 0
        set rc [catch {tab_ctx_cmd .tabs.x1 close} err] ; update
        set e [list $a $rc [front19] [pk] [said]]
        click19 350 0
        lappend e [selnames] [rdw::pick_running]
        check "D2319-K5 the pick started in the second tab, the first tab brought to the front, and the second tab closed by its tab menu's Close: the pick ends with its tab, and a click on the bench's device selects it" \
            $e [list 1 0 tb.sch {0 - - 0} 0 RD 0]
        tidy19
        # a separate schematic window closed by the window manager's close
        foreach {row inmain want what} {
            D2319-K3 1 {{1 0 1} tb.sch {1 .drw 1 1} 0 {1 1}}
                {the pick started in the main window: the pick is untouched, and the key arms it again}
            D2319-K6 0 {{1 1 0} tb.sch {0 - - 0} 0 {1 1}}
                {the pick started in that window: the pick ends with its window, and a pick started afterwards takes the main window's canvas}
        } {
            begin_case ; set ::tabbed_interface 1
            catch {rdw::pick_end} ; catch {destroy .rdw} ; update
            xschem new_schematic create_window {} $T3 ; update ; after 300 ; update
            set W [xschem get current_win_path] ; xschem set_modify 0
            rdw::open ; update
            if {$inmain} { raise . ; update ; after 300 ; update ; xschem new_schematic switch .drw }
            set a [list [rdw::pick_start] [is_pick $W] [is_pick .drw]] ; update idletasks ; set ::CIW {}
            xschem new_schematic switch $W ; xschem set_modify 0 ; update
            catch {uplevel #0 [wm protocol [winfo toplevel $W] WM_DELETE_WINDOW]} ; update
            set e [list $a [front19] [pk] [said]]
            raise . ; update
            lappend e [list [rdw::pick_start] [is_pick .drw]]
            check "$row a separate schematic window beside the main one, closed by the window manager's close; $what" $e $want
            tidy19
        }
        if {$real eq {}} {
            set a [tabs19 1]
            raise . ; update ; after 200 ; update
            set x [expr {[winfo rootx .tabs.x1] + 12}] ; set y [expr {[winfo rooty .tabs.x1] + 8}]
            rk m:$x,$y w:200 bd:1 w:60 bu:1 w:300 ; update
            xschem set_modify 0
            focus -force .drw ; update ; lassign [rootpt 300 100] x y ; rk m:$x,$y w:250 k:Control_L+w w:500 ; update
            set e [list $a [front19] [pk] [said]]
            check "D2319-K2 (the X server's own keys and pointer) the pick started in the first tab, a click on the second tab's button and the key Control-w on its sheet: the pick is untouched" \
                $e [list 1 tb.sch {1 .drw 1 1} 0]
            tidy19
            set a [tabs19 2]
            raise . ; update ; focus -force .drw ; update ; after 200 ; update
            lassign [rootpt 300 100] x y ; rk m:$x,$y w:250 k:Control_L+w w:500 ; update
            set e [list $a [front19] [pk] [said]]
            check "D2319-K4 (the X server's own keys and pointer) the pick started in the second tab, and the key Control-w on its sheet: the pick ends with its tab" \
                $e [list 1 tb.sch {0 - - 0} 0]
            tidy19
        }
    }
    # the key given again while the pick runs
    group A {
        begin_case ; set ::tabbed_interface 1
        catch {rdw::pick_end} ; catch {destroy .rdw} ; update
        xschem new_schematic create_window {} $T3 ; update ; after 300 ; update
        set W [xschem get current_win_path] ; xschem set_modify 0
        rdw::open ; update
        set a [list [rdw::pick_start] [is_pick $W]] ; update idletasks
        xschem new_schematic switch .drw ; update
        lappend a [rdw::pick_start] [is_pick .drw] ; update idletasks ; set ::CIW {}
        xschem new_schematic switch $W ; xschem set_modify 0 ; xschem new_schematic switch .drw ; update
        catch {xschem new_schematic destroy $W {}} ; update
        set e [list $a [pk] [said]]
        raise . ; update
        lappend e [list [rdw::pick_start] [is_pick .drw]]
        check "D2319-A1 the pick started in a separate schematic window, the main window made the current one and the key given again there (the pick stays on the canvas it took), and the separate window closed: the pick ends with its window -- no pick is left on record with a canvas that is gone -- and the key then starts a pick on the main window's canvas" \
            $e [list {1 1 1 0} {0 - - 0} 0 {1 1}]
        tidy19
        set a [tabs19 2]
        xschem new_schematic switch .drw ; update ; xschem set_modify 0
        lappend a [rdw::pick_start] ; update idletasks ; set ::CIW {}
        set rc [catch {tab_ctx_cmd .tabs.x1 close} err] ; update
        set e [list $a $rc [front19] [pk] [said]]
        check "D2319-A2 two tabs, the pick started in the second, the first brought to the front and the key given again there: the pick is now the first tab's (the tabs share its canvas), and it goes on when the second tab is closed" \
            $e [list {1 1} 0 tb.sch {1 .drw 1 1} 0]
        tidy19
    }
    # the main window closed while a separate schematic window stands. With separate windows
    # the two sheets change places and the other window, with its canvas, is the one that goes.
    # With tabs the separate window stays with its sheet and with a pick that runs on it, and
    # the main window shows an empty sheet (issue 2422)
    group W {
        foreach {row tabbed inmain what} {
            D2319-W1 0 1 {separate windows, the pick started in the MAIN window}
            D2319-W2 0 0 {separate windows, the pick started in the OTHER window}
            D2319-W3 1 1 {tabs, with a schematic window of its own beside them, the pick started in the MAIN window}
            D2319-W4 1 0 {tabs, with a schematic window of its own beside them, the pick started in THAT window}
        } {
            begin_case
            catch {rdw::pick_end} ; catch {destroy .rdw} ; update
            if {!$tabbed} { set ::tabbed_interface 0 ; setup_tabbed_interface ; update } else { set ::tabbed_interface 1 }
            if {$tabbed} { xschem new_schematic create_window {} $T3 } else { xschem new_schematic create {} $T3 }
            update ; after 300 ; update
            set W [xschem get current_win_path] ; xschem set_modify 0
            rdw::open ; update
            if {$inmain} { raise . ; update ; after 300 ; update ; xschem new_schematic switch .drw }
            set a [list [expr {$W ne {.drw} && [winfo exists $W]}] [rdw::pick_start] [is_pick $W] [is_pick .drw]] ; update idletasks ; set ::CIW {}
            xschem new_schematic switch .drw ; xschem set_modify 0 ; update
            set rc [catch {xschem exit force} err] ; update ; after 200 ; update
            set e [list $a $rc [winfo exists $W] [front19] [winfo exists .rdw] [pk] [said]]
            raise . ; update
            lappend e [list [rdw::pick_start] [is_pick .drw]]
            rdw::pick_end ; update idletasks
            lappend e [pk]
            # the window that stayed goes here: the rows below want the main window alone
            if {[winfo exists $W]} {
                xschem new_schematic switch $W ; xschem set_modify 0 ; xschem new_schematic switch .drw ; update
                catch {xschem new_schematic destroy $W {}} ; update
            }
            tidy19
            if {!$tabbed} { set ::tabbed_interface 1 ; setup_tabbed_interface ; update }
            set started [list 1 1 [expr {!$inmain}] $inmain]
            if {!$tabbed} {
                check "$row $what, and the main window closed: the other sheet stands in the main window, the other window is gone with its canvas, and no pick is left -- none on a canvas that is gone, none on a sheet it was not started on; the key starts a pick on the main window's canvas, which ends as a pick ends" \
                    $e [list $started 0 0 t3_2319.sch 1 {0 - - 0} 0 {1 1} {0 - - 0}]
            } else {
                check "$row $what, and the main window closed: the separate window stays with its sheet, the main window shows an empty sheet, and a pick ends only with the sheet it was started on -- the main window's is gone, the separate window's goes on and stays on its own canvas when the key is given again in the main window" \
                    $e [list $started 0 1 untitled.sch 1 [expr {$inmain ? {0 - - 0} : [list 1 $W 1 0]}] 0 [list 1 $inmain] {0 - - 0}]
            }
        }
    }
    # The only tab: its close deletes no place and makes no two sheets change places. The
    # sheet is cleared where it stands and an empty new one takes its place.
    group O {
        # what stands after the close: the sheet in front is a new empty one, the Results
        # window stays, no pick is on record, the canvas holds what it held before the pick,
        # the pick's line and its reminder are down, nothing is said
        proc only19 {before} {
            set green {} ; catch {set green [string trim [.statusbar.10 cget -text]]}
            list [string match untitled* [front19]] [xschem get instances] [winfo exists .rdw] [pk] \
                [expr {[slots] eq $before}] [lrange [sheet_side] 2 5] $green [said]
        }
        # the next click on the empty sheet is the sheet's own (the pick says a sentence at a
        # click that finds no device), and the key starts a pick again
        proc next19 {} {
            click19 350 0
            set r [list [rdw::pick_running] [said]]
            lappend r [list [rdw::pick_start] [pk]]
            return $r
        }
        set real [real19]
        set gone [list 1 0 1 {0 - - 0} 1 {0 0 0 0} {} 0]
        set next [list 0 0 {1 {1 .drw 1 1}}]
        set before [armed]
        set rc [catch {tab_ctx_cmd .tabs.x0 close} err] ; update
        set e [list $::ARMED $rc [only19 $before]]
        lappend e [next19]
        check "D2319-O2 one tab only, the pick started, and the tab closed by its tab menu's Close: the sheet is given up for an empty new one and the pick ends with it -- the Results window stays, no pick is on record, the canvas holds what it held before the pick, the pick's line and its reminder are down, nothing is said; the next click on the empty sheet is the sheet's own and the key starts a pick again" \
            $e [list 1 0 $gone $next]
        tidy19
        set before [armed]
        set s [rdw::pick_suspend]
        set rc [catch {close_schematic_window} err] ; update
        set e [list $::ARMED $s $rc [only19 $before]]
        lappend e [list [rdw::pick_resume] [pk]]
        check "D2319-O3 one tab only, the pick paused, and the tab closed by the proc of the key Control-w: the paused pick ends with its sheet -- its record is gone, and a pause lifted afterwards finds nothing and takes no canvas" \
            $e [list 1 1 0 $gone {0 {0 - - 0}}]
        tidy19
        begin_case
        catch {rdw::pick_end} ; catch {destroy .rdw} ; update
        set ::tabbed_interface 0 ; setup_tabbed_interface ; update
        set before [slots]
        rdw::open ; update
        set ::ARMED [rdw::pick_start] ; update idletasks ; set ::CIW {}
        set rc [catch {close_schematic_window} err] ; update
        set e [list $::ARMED $rc [only19 $before]]
        lappend e [next19]
        tidy19
        set ::tabbed_interface 1 ; setup_tabbed_interface ; update
        check "D2319-O4 separate windows, the only schematic window, the pick started, and the window's sheet closed by the proc of the key Control-w: the sheet is given up for an empty new one and the pick ends with it, as with one tab" \
            $e [list 1 0 $gone $next]
        if {$real ne {}} {
            puts "skip: D2319-O1 the close of the only tab by the X server's own keys -- $real"
        } else {
            set before [armed]
            raise . ; update ; focus -force .drw ; update ; after 200 ; update
            lassign [rootpt 300 100] x y ; rk m:$x,$y w:250 k:Control_L+w w:500 ; update
            set e [list $::ARMED [only19 $before]]
            lappend e [next19]
            check "D2319-O1 (the X server's own keys) one tab only, the pick started, and the key Control-w on its sheet: the sheet is given up for an empty new one and the pick ends with it; the next click on the empty sheet is the sheet's own and the key starts a pick again" \
                $e [list 1 $gone $next]
            tidy19
        }
    }
    file delete $T3
}
catch {rdw::pick_end} ; catch {destroy .rdw}
door_lib_end

# ---------------------------------------------------------------- H: the suite's end
if {$GUI && [llength $::ptr0] == 2 && [lindex $::ptr0 0] >= 0 && [pointer_at] ne $::ptr0} {
    catch {exec python3 $RK19 $::env(DISPLAY) run m:[lindex $::ptr0 0],[lindex $::ptr0 1]}
}
if {$::home_is_test} {
    check "D2319-H1 this suite leaves the test home and the X server's pointer as it found them: every file under the home has the name, the size and the hash it had at the suite's start, none is made and none is gone, and the pointer stands where it stood (no row of this suite moves it)" \
        [list [home_diff $::home0 [home_snap]] [pointer_at]] [list {} $::ptr0]
} else {
    puts "skip: D2319-H1 the home of this run is a person's own, not a test home (run by hand, or XSCHEM_TEST_HOME=real): it is not walked, so what this suite leaves in it is not compared (tests/headless/run_suites.sh gives the suite a test home)"
}
finish
