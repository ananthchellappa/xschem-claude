# test_held_drag_given_up_when_let_go_elsewhere_2318.tcl -- issue 2318
#
# A press on an object begins a move that its button carries. Code of the program brings
# another tab or another schematic window to the front before the button is let go: the
# release is carried out for the window in front, and the window of the drag was left with
# a move under way and no button down. Back in it the object followed the pointer and the
# next click put it down. Now the window of the drag gives it up before it carries out the
# designer's next step there, as Escape does, and says so once.
#
#   T*  the doors, with the X server's own pointer: another tab raised by the program, a
#       tab made by the program, a separate schematic window made current by the program
#   V*  what goes on as before: a visit to another tab that returns while the button is
#       down leaves the drag whole; the key that changes the tab gives the drag up at the
#       key and changes no tab
#   C*  the same doors by events handed to the canvas: a move, and a copy that a held
#       button carries
#   N*  a move taken in hand by its key waits for its click, as before
#   R*  the lines of the session log given again (with --logdir)
#   H*  the test home and the X server's pointer are left as the suite found them
#
# Every row but the last needs a display (tabs are the window's); the rows T and V need the X server's
# own pointer and keys.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name held_drag_let_go_elsewhere_2318
set here [file dirname [info script]]
source [file join $here way_down_fixture_1956.tcl]
source [file join $here in_hand_keys_2005.tcl]
source [file join $here door_in_hand_lib_2113.tcl]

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

set BLK [file join $scratch blk.sch]
set T3 [file join $scratch t3_2318.sch]
set RK18 [file join $here real_keys.py]
proc rk {args} {
    set ::rk_done 0 ; set ::rk_out {}
    set fd [open "|python3 [list $::RK18] $::env(DISPLAY) run $args 2>@1" r]
    fconfigure $fd -blocking 0
    fileevent $fd readable [list apply {{fd} { append ::rk_out [read $fd] ; if {[eof $fd]} { catch {close $fd} ; set ::rk_done 1 } }} $fd]
    set t [after 20000 {set ::rk_done 2}]
    vwait ::rk_done ; after cancel $t
    update ; after 120 ; update
    return $::rk_done
}
proc rootpt {x y} { lassign [scr $x $y] sx sy ; list [expr {[winfo rootx .drw] + $sx}] [expr {[winfo rooty .drw] + $sy}] }
proc real18 {} {
    if {![info exists ::env(DISPLAY)] || [catch {exec python3 $::RK18 $::env(DISPLAY) probe} probe] || ![string match {real_keys: ok*} $probe]} {
        return "no real pointer here ([expr {[info exists probe] ? [string range $probe 0 80] : {no DISPLAY}}])"
    }
    return {}
}
# what the bench's tab holds: where RD is, what is selected, whether a move or a copy is
# under way, the title's mark
proc st18 {} { list [at_of RD] [selnames] [under_way] [xschem get modified] }
# the sentence, by its kind and its tail
proc gave18 {{kind Move}} { told "$kind given up, as Escape does: the button was let go while tb.sch was not in front" }
proc moves18 {} { llength [lsearch -all -glob [loggained $::L0] {xschem move_objects *}] }
# The bench in the first tab and a second sheet in a second tab, the bench in front; with
# `win` a third sheet in a separate schematic window as well. One edit is made and the
# title cleared, so that a step or a `*` the scene leaves shows.
proc two18 {{win 0}} {
    begin_case ; set ::tabbed_interface 1 ; set ::escape_deselects 0
    xschem new_schematic create {} $::BLK ; update
    xschem new_schematic switch .drw ; update
    set ::WIN {}
    if {$win} {
        xschem new_schematic create_window {} $::T3 ; update ; after 300 ; update
        set ::WIN [xschem get current_win_path]
        xschem new_schematic switch .drw ; update
        if {$::WIN eq {.drw}} { set ::WIN [lindex [lsearch -all -inline [xschem tab_list] *.drw] end] }
    }
    edit ; xschem set_modify 0
    raise . ; update ; after 300 ; update
    set ::LAST [scr 350 0]
    set ::W0 [xschem get wires] ; set ::L0 [logsize] ; set ::CIW {}
}
proc end18 {} {
    catch {xschem new_schematic switch .drw} ; esc ; esc ; xschem unselect_all ; xschem set_modify 0
    foreach t {.x1.drw .x2.drw .x3.drw} {
        catch { xschem new_schematic switch $t ; esc ; xschem set_modify 0 ; xschem new_schematic destroy $t {} }
    }
    catch {xschem new_schematic switch .drw} ; update
}
# the X server's own pointer: a press on RD and a drag of two grid steps to the right, the
# button left down
proc held18 {} {
    lassign [rootpt 350 0] ax ay ; lassign [rootpt 370 0] bx by ; lassign [rootpt 390 0] cx cy
    rk m:$ax,$ay w:250 bd:1 w:150 m:$bx,$by w:80 m:$cx,$cy w:200
}
# the same by events handed to the canvas; `st` 0 a move, 1 a copy (Shift held)
proc held_ev18 {{st 0}} {
    lassign [scr 350 0] sx sy
    xschem callback .drw 6 $sx $sy 0 0 0 $st ; xschem callback .drw 4 $sx $sy 0 1 0 $st
    foreach x {370 390} { lassign [scr $x 0] sx sy ; xschem callback .drw 6 $sx $sy 0 0 0 [expr {256 + $st}] }
    update idletasks
}
# the program brings another window to the front: `raise` the second tab, `make` a new
# tab, `window` the separate schematic window
proc door18 {how} {
    switch -- $how {
        raise  { xschem new_schematic switch .x1.drw }
        make   { xschem new_schematic create {} $::T3 }
        window { xschem new_schematic switch $::WIN }
    }
    update
}
# After the button came up elsewhere: the designer is back at the bench's tab (what it holds
# then), takes one pointer step there (what it holds then), clicks on the empty sheet (where
# RD is, the title's mark, a move under way, the lines of a move in the log), and takes one
# step back with `u` (the wires against the scene's start, where RD is).
proc back18 {} {
    xschem new_schematic switch .drw ; update
    # the window is drawn again: that is no step of the designer's and sets nothing off
    xschem callback .drw 12 0 0 0 20 20 0 ; update idletasks
    set o [list [st18]]
    hover 500 60
    lappend o [st18]
    hover 520 80 ; clickat 520 80
    lappend o [list [at_of RD] [xschem get modified] [under_way] [moves18]]
    set ::S18 [st18] ; set ::LINES18 [loggained $::L0]
    ukey
    lappend o [list [expr {[xschem get wires] - $::W0}] [at_of RD]]
    return $o
}
# the lines of a scene given again on the bench as the scene found it; answers what the
# bench's tab holds at the end, what `u` then makes of it, and whether the replay raised
proc again18 {lines {win 0} {made 0}} {
    two18 $win
    if {$made} { xschem new_schematic create {} $::T3 ; update ; xschem new_schematic switch .drw ; update }
    set lf [file join $::scratch again_2318.log]
    wfile $lf [join $lines \n]
    set rc [catch {replay_action_log $lf} err]
    update idletasks
    catch {xschem new_schematic switch .drw} ; update
    set s [st18]
    ukey
    set u [list [expr {[xschem get wires] - $::W0}] [at_of RD]]
    file delete $lf
    end18
    list $s $u $rc
}

if {!$GUI} {
    puts "skip: D2318-T1 D2318-T2 D2318-T3 D2318-V1 D2318-V2 D2318-C1 D2318-C2 D2318-C3 D2318-C4 D2318-C5 D2318-N1 D2318-R1 D2318-R2 D2318-R3 tabs, a second schematic window and a pointer -- every row needs a display"
} else {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
    file copy -force $BLK $T3
    set SESS {}
    set why [real18]
    if {$why ne {}} {
        puts "skip: D2318-T1 D2318-T2 D2318-T3 D2318-V1 D2318-V2 the doors with the X server's own pointer and keys -- $why"
        puts "skip: D2318-R1 D2318-R2 D2318-R3 the lines of the session log given again -- they are the lines of the rows D2318-T1 to D2318-T3, which did not run"
    } else {
        group T {
            foreach {row how win what} {
                D2318-T1 raise 0 {the program brings the second tab to the front}
                D2318-T2 make 0 {the program makes a new tab, which comes to the front}
                D2318-T3 window 1 {the program makes a separate schematic window the current one}
            } {
                two18 $win
                held18
                set h [st18]
                door18 $how
                set front [xschem get current_win_path]
                rk bu:1 w:300
                set o [back18]
                lappend o [gave18] [told {*given up*}]
                dict set SESS $row [list $::S18 [lindex $o 3] $::LINES18]
                end18
                check "$row (the X server's own pointer) a press on RD and a drag of two grid steps, the button held; $what; the button is let go there. Back at the bench's tab the move is still as it was left; at the designer's first pointer step there it is given up as Escape does: RD back in its place and still selected, nothing under way, no `*`, and ONE sentence that names the sheet; a click on the empty sheet then puts nothing down and the log holds no line of a move; `u` takes back the edit made before the drag and nothing of the drag" \
                    [list $h [expr {$front ne {.drw}}] $o] \
                    [list {{390 0} RD 1 0} 1 [list {{390 0} RD 1 0} {{350 0} RD 0 0} {{350 0} 0 0 0} {-1 {350 0}} 1 1]]
            }
        }
        group V {
            two18
            held18
            xschem new_schematic switch .x1.drw ; xschem new_schematic switch .drw ; update
            set h [st18]
            lassign [rootpt 430 40] dx dy
            rk m:$dx,$dy w:150 bu:1 w:300
            set e [list $h [at_of RD] [under_way] [xschem get modified] [told {*given up*}]]
            end18
            check "D2318-V1 (as before; the X server's own pointer) a held drag of RD; the program visits the second tab and comes back in one step while the button is down: the drag goes on, and the button let go two steps further puts RD down there; nothing is given up" \
                $e [list {{390 0} RD 1 0} {430 40} 0 1 0]
            two18
            held18
            rk k:Control_L+Tab w:300
            set e [list [xschem get current_win_path] [st18] [told {Move given up, as Escape does}] [told {*was not in front*}]]
            rk bu:1 w:300
            lappend e [st18]
            end18
            check "D2318-V2 (as before; the X server's own pointer and keys) a held drag of RD and the keys Control and Tab: the drag is given up at the key with the key's own sentence, and no tab changes; the button let go afterwards is nothing more" \
                $e [list .drw {{350 0} RD 0 0} 1 0 {{350 0} RD 0 0}]
        }
    }
    group C {
        two18
        held_ev18
        door18 raise
        lassign [scr 390 0] sx sy
        xschem callback .drw 5 $sx $sy 0 1 0 256 ; update idletasks
        set o [back18]
        lappend o [gave18] [told {*given up*}]
        end18
        check "D2318-C1 (events handed to the canvas) the door of row D2318-T1: the move is given up at the first pointer step back at the bench's tab, one sentence, nothing put down, no step" \
            $o [list {{390 0} RD 1 0} {{350 0} RD 0 0} {{350 0} 0 0 0} {-1 {350 0}} 1 1]
        two18
        set n0 [xschem get instances]
        held_ev18 1
        set h [list [under_way] [expr {([xschem get ui_state] & 64) != 0}]]
        door18 raise
        xschem callback .drw 5 $sx $sy 0 1 0 257 ; update idletasks
        xschem new_schematic switch .drw ; update
        set e [list $h [under_way]]
        hover 500 60
        lappend e [under_way] [gave18 Copy] [told {*given up*}]
        hover 520 80 ; clickat 520 80
        lappend e [expr {[xschem get instances] - $n0}] [xschem get modified] [at_of RD]
        end18
        check "D2318-C2 (events handed to the canvas) a COPY of RD that a held button carries (Shift and a drag); the program brings the second tab to the front and the button is let go there: back at the bench's tab the copy is given up at the first pointer step, one sentence that says Copy; the next click puts no copy down" \
            $e [list {1 1} 1 0 1 1 0 0 {350 0}]
        two18
        held_ev18
        door18 raise
        xschem new_schematic switch .drw ; update
        lassign [scr 430 40] sx2 sy2
        xschem callback .drw 6 $sx2 $sy2 0 0 0 256 ; xschem callback .drw 5 $sx2 $sy2 0 1 0 256 ; update idletasks
        set e [list [at_of RD] [under_way] [xschem get modified] [told {*given up*}]]
        end18
        check "D2318-C3 (as before; events handed to the canvas) the second tab is brought to the front and the bench's tab comes back while the button is STILL down (no release was seen in between): the drag goes on and its release puts RD down" \
            $e [list {430 40} 0 1 0]
        # after the give-up the tab is as after any drag: a move by its key is no held drag
        # for the wheel, and the next drag of a held button is put down at its release
        two18
        held_ev18
        door18 raise
        lassign [scr 390 0] sx sy
        xschem callback .drw 5 $sx $sy 0 1 0 256 ; update idletasks
        xschem new_schematic switch .drw ; update
        hover 500 60
        set e [list [st18]]
        key 109 ; hover 390 0
        lassign [scr 390 0] sx sy
        xschem callback .drw 4 $sx $sy 0 4 0 0 ; xschem callback .drw 5 $sx $sy 0 4 0 0 ; update idletasks
        lappend e [under_way]
        esc
        end18
        check "D2318-C4 (events handed to the canvas) after the give-up of row D2318-C1 RD is taken in hand by the key `m`, and a wheel notch comes: the move stays in hand (the mark of a held drag went down with the give-up; left up, the notch's release put the move down)" \
            $e [list {{350 0} RD 0 0} 1]
        two18
        held_ev18
        door18 raise
        lassign [scr 390 0] sx sy
        xschem callback .drw 5 $sx $sy 0 1 0 256 ; update idletasks
        xschem new_schematic switch .drw ; update
        hover 500 60
        set e [list [st18]]
        xschem unselect_all
        held_ev18
        lassign [scr 430 40] sx2 sy2
        xschem callback .drw 6 $sx2 $sy2 0 0 0 256 ; xschem callback .drw 5 $sx2 $sy2 0 1 0 256 ; update idletasks
        lappend e [at_of RD] [under_way] [xschem get modified] [told {*given up*}]
        end18
        check "D2318-C5 (events handed to the canvas) after the give-up of row D2318-C1 the next drag of RD by a held button in the same tab goes on and is put down at its release: the note of the button that came up elsewhere went down with the give-up" \
            $e [list {{350 0} RD 0 0} {430 40} 0 1 1]
    }
    group N {
        two18
        clickat 350 0 ; key 109 ; hover 390 0
        set h [list [under_way] [at_of RD]]
        door18 raise
        lassign [scr 100 100] sx sy
        xschem callback .drw 4 $sx $sy 0 1 0 0 ; xschem callback .drw 5 $sx $sy 0 1 0 256 ; update idletasks
        xschem new_schematic switch .drw ; update
        hover 500 60
        set e [list $h [under_way] [at_of RD] [told {*given up*}]]
        end18
        check "D2318-N1 (as before) a move of RD taken in hand by its key `m` (no button holds it); the program brings the second tab to the front, a click is made there, the bench's tab comes back: the move is still in hand and follows the pointer, nothing is given up -- it waits for its click by design" \
            $e [list {1 {390 0}} 1 {500 60} 0]
    }
    group R {
        if {[dict size $SESS] == 0} {
            # said above, where the rows whose lines these are were skipped
        } elseif {[logfile] eq {}} {
            puts "skip: D2318-R1 D2318-R2 D2318-R3 the lines of the session log given again -- the log is off here (--nolog); they run with --logdir"
        } else {
            foreach {row from win made what} {
                D2318-R1 D2318-T1 0 0 {the second tab raised by the program}
                D2318-R2 D2318-T2 0 1 {a tab made by the program}
                D2318-R3 D2318-T3 1 0 {a separate schematic window made current by the program}
            } {
                lassign [dict get $SESS $from] s u lines
                lassign [again18 $lines $win $made] rs ru rc
                check "$row the lines the session log gained in row $from ($what), given again on the bench as the scene found it: no line of a move among them; the replay ends as the session did (where RD is, what is selected, a move under way, the title's mark) and `u` then takes back the same step" \
                    [list [llength [lsearch -all -glob $lines {xschem move_objects *}]] $s [expr {$rs eq $s}] [expr {$ru eq $u}] $rc] \
                    [list 0 {{350 0} {} 0 0} 1 1 0]
            }
        }
    }
    file delete $T3
}
door_lib_end

# ---------------------------------------------------------------- H: the suite's end
# the pointer back where this suite found it (after the groups, each of which catches its
# own error, so that a row that failed leaves it there too)
if {$GUI && [llength $::ptr0] == 2 && [lindex $::ptr0 0] >= 0 && [pointer_at] ne $::ptr0} {
    catch {exec python3 $RK18 $::env(DISPLAY) run m:[lindex $::ptr0 0],[lindex $::ptr0 1]}
    update
}
if {$::home_is_test} {
    check "D2318-H1 this suite leaves the test home and the X server's pointer as it found them: every file under the home has the name, the size and the hash it had at the suite's start, none is made and none is gone, and the pointer stands where it stood" \
        [list [home_diff $::home0 [home_snap]] [pointer_at]] [list {} $::ptr0]
} else {
    puts "skip: D2318-H1 the home of this run is a person's own, not a test home (run by hand, or XSCHEM_TEST_HOME=real): it is not walked, so what this suite leaves in it is not compared (tests/headless/run_suites.sh gives the suite a test home)"
}
finish
