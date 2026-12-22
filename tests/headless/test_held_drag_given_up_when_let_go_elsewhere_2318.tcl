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
#   K*  the first step back in the drag's tab is a key (`u`, a turn, the redo, Escape, a
#       key that moves the view) or a press of the left button, with the X server's own
#       keys and pointer: a key sets no give-up off; a second key after the first gave
#       the move up finds nothing of the drag left
#   M*  the drag given up while its button is still down (Escape, `u`, a door) and the
#       button then let go in another tab or window: the held drag's mark goes down with
#       its button, and a move taken in hand by its key afterwards is no held drag
#   G*  the same drag, and a box of the program takes the release in the drag's own tab:
#       the mark goes down at the sheet's next event that shows the left button up; while
#       the button is still down the mark stays and the pointer draws no rectangle
#   C*  the same doors by events handed to the canvas: a move, and a copy that a held
#       button carries; a release as the first step back; a door that gives the move up
#       itself as the first step back
#   B*  a selection box under a held button whose release fell in another tab, also one
#       that had taken objects by then; the unselect box by its key, which no button holds
#   N*  a move taken in hand by its key waits for its click, as before
#   R*  the lines of the session log given again (with --logdir)
#   H*  the test home and the X server's pointer are left as the suite found them; the
#       clipboard's file of the home holds after the paste row's copy what it held before
#
# Every row but the rows H needs a display (tabs are the window's); the rows T, V, K, M and G
# need the X server's own pointer and keys. The windows' places are the home's and the
# window manager's, not this suite's: a press of the X server's own pointer reads what
# stands under its point first and brings the window it is meant for on top where another
# covers it.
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
# The clipboard's file of the home around a script that writes it: afterwards the home holds
# what it held before, the old content where a file stood and no file where none did.
proc wbin18 {p t} { set f [open $p w] ; fconfigure $f -translation binary ; puts -nonewline $f $t ; close $f }
proc keepclip18 {script} {
    set clip [file join $::env(HOME) .xschem .clipboard.sch]
    set had [file exists $clip] ; set old {}
    if {$had} { set old [rbin $clip] }
    catch {uplevel 1 $script} r o
    if {$had} { wbin18 $clip $old } else { file delete $clip }
    return -options $o $r
}
# The ground of a press of the X server's own pointer: what stands under the point, the
# places of the window it is meant for and of the main window, the windows from the lowest
# up, and the current window.
proc ground18 {w x y} {
    set top [winfo toplevel $w] ; set so ? ; catch {set so [wm stackorder .]}
    return "under the point $x,$y stands {[winfo containing $x $y]}; $top is at [wm geometry $top], the main window at [wm geometry .], from the lowest up {$so}, the current window is [xschem get current_win_path]"
}
# The widget `w` is what stands under the point: where another window covers it, its window
# is brought on top by the window manager. Answers nothing when it stands there at the end,
# else a sentence with the ground; ::GROUND18 holds the ground as it was found.
proc ontop18 {w x y} {
    set ::GROUND18 [ground18 $w $x $y]
    for {set i 0} {$i < 3 && [winfo containing $x $y] ne $w} {incr i} {
        raise [winfo toplevel $w] ; update ; after 300 ; update
    }
    if {[winfo containing $x $y] eq $w} { return {} }
    return "$w is not under the point and the window manager did not bring it there: [ground18 $w $x $y]"
}
# the same for a press that many rows share: without its ground the press is still made, so
# that the scene goes on as its rows expect, and a line of its own says what stood there
proc must18 {w x y} {
    set g [ontop18 $w $x $y]
    if {$g ne {}} { puts "FAIL: a press of the X server's own pointer did not have its ground -> $g : FAIL" ; incr ::fail }
}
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
proc gave18 {{kind Move}} { told "$kind given up, as Escape does: the button was let go while this sheet was not in front" }
# the sentence of this issue, of either kind and in any wording of its tail
proc said18 {} { told {*given up, as Escape does: the button was let go while*} }
proc moves18 {} { llength [lsearch -all -glob [loggained $::L0] {xschem move_objects *}] }
# the lines of an undo, a redo, a turn or a flip the log gained
proc keylines18 {} { llength [lsearch -all -regexp [loggained $::L0] {^xschem (undo|redo|rotate|flip)}] }
# RD's turn and flip
proc turn18 {} { if {[catch {xschem instance_coord RD} c]} { return GONE } ; lrange $c 4 5 }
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
    must18 .drw $ax $ay
    rk m:$ax,$ay w:250 bd:1 w:150 m:$bx,$by w:80 m:$cx,$cy w:200
}
# The door of row T1 with the X server's own pointer up to the designer's return: a held
# drag of RD, the second tab raised by the program, the button let go there, the bench's
# tab in front again. The pointer rests where the drag stood; no step is taken yet.
proc left18 {} {
    two18
    held18
    door18 raise
    rk bu:1 w:300
    xschem new_schematic switch .drw ; update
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
    puts "skip: D2318-T1 D2318-T2 D2318-T3 D2318-V1 D2318-V2 D2318-K1 D2318-K2 D2318-K3 D2318-K4 D2318-K5 D2318-K6 D2318-K7 D2318-M1 D2318-M2 D2318-M3 D2318-M4 D2318-M5 D2318-G1 D2318-G2 D2318-G3 D2318-G4 D2318-C1 D2318-C2 D2318-C3 D2318-C4 D2318-C5 D2318-C6 D2318-C7 D2318-B1 D2318-B2 D2318-B3 D2318-N1 D2318-R1 D2318-R2 D2318-R3 tabs, a second schematic window and a pointer -- every row needs a display"
} else {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
    file copy -force $BLK $T3
    set SESS {}
    set why [real18]
    if {$why ne {}} {
        puts "skip: D2318-T1 D2318-T2 D2318-T3 D2318-V1 D2318-V2 D2318-K1 D2318-K2 D2318-K3 D2318-K4 D2318-K5 D2318-K6 D2318-K7 D2318-M1 D2318-M2 D2318-M3 D2318-M4 D2318-M5 D2318-G1 D2318-G2 D2318-G3 D2318-G4 the doors and the first step back with the X server's own pointer and keys -- $why"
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
                check "$row (the X server's own pointer) a press on RD and a drag of two grid steps, the button held; $what; the button is let go there. Back at the bench's tab the move is still as it was left; at the designer's first pointer step there it is given up as Escape does: RD back in its place and still selected, nothing under way, no `*`, and ONE sentence; a click on the empty sheet then puts nothing down and the log holds no line of a move; `u` takes back the edit made before the drag and nothing of the drag" \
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
        # The first step back in the bench's tab is a KEY (the X server's own keys). A key
        # sets no give-up off: it is what that key is in the middle of a held drag, and the
        # move, where the key left it in hand, is given up at the next pointer step.
        group K {
            left18
            rk k:u w:300
            set e [list [at_of RD] [under_way] [xschem get modified] [expr {[xschem get wires] - $::W0}] [keylines18] [said18]]
            hover 500 60
            lappend e [list [at_of RD] [under_way] [xschem get modified] [expr {[xschem get wires] - $::W0}] [said18]]
            end18
            check "D2318-K1 (the X server's own pointer and keys) the door of row D2318-T1, and the first step back in the bench's tab is the key `u`: the move is given up by the key as `u` gives a move up in the middle of a drag -- RD back in its place, the edit made before the drag NOT taken back, no line of an undo in the log, the title as it was -- and the sentence of this issue is not said; the pointer step after it changes nothing" \
                $e [list {350 0} 0 0 0 0 0 {{350 0} 0 0 0 0}]
            left18
            rk k:u w:300
            rk k:m w:300
            set e [list [under_way] [said18]]
            hover 500 60
            lappend e [under_way] [said18] [at_of RD]
            clickat 500 60
            lappend e [under_way] [at_of RD] [xschem get modified]
            end18
            check "D2318-K7 (the X server's own pointer and keys) the same, and after `u` the key `m` with the pointer at rest takes RD in hand: a move by its key, which the pointer step after it leaves in hand (RD follows the pointer) with nothing said (nothing of the drag was left at the second key, so the note and the held drag's mark went down there); the click puts RD down as a move by its key does" \
                $e [list 1 0 1 0 {460 60} 0 {460 60} 1]
            left18
            set t0 [turn18]
            rk t:R w:300
            set e [list [under_way] [said18]]
            hover 500 60
            lappend e [st18] [expr {[turn18] eq $t0}] [gave18] [keylines18]
            ukey
            lappend e [expr {[xschem get wires] - $::W0}]
            end18
            check "D2318-K2 (the X server's own pointer and keys) the same with the key Shift-R as the first step back: the turn goes to the move in hand, which stays in hand, and nothing is said yet; at the next pointer step the move is given up: RD back in its place, unturned and selected, no `*`, the sentence once, no line of a turn in the log, and `u` takes back the edit made before the drag (the drag left no step)" \
                $e [list 1 0 {{350 0} RD 0 0} 1 1 0 -1]
            two18
            xschem undo ; update idletasks ; xschem set_modify 0
            set w1 [xschem get wires] ; set ::L0 [logsize]
            held18
            door18 raise
            rk bu:1 w:300
            xschem new_schematic switch .drw ; update
            rk t:U w:300
            set e [list [at_of RD] [under_way] [expr {[xschem get wires] - $w1}] [said18]]
            hover 500 60
            lappend e [list [at_of RD] [under_way] [expr {[xschem get wires] - $w1}] [said18]]
            end18
            check "D2318-K3 (the X server's own pointer and keys) one edit taken back by `u` before the drag, and the first step back is the key Shift-U: the move is given up by the key and the edit that was taken back does NOT come back (a redo with a move under way is that move's give-up and nothing more); the sentence of this issue is not said; the pointer step after it changes nothing" \
                $e [list {350 0} 0 0 0 {{350 0} 0 0 0}]
            left18
            rk k:Escape w:300
            set e [list [st18] [said18]]
            hover 500 60
            lappend e [st18] [said18]
            end18
            check "D2318-K4 (the X server's own pointer and keys) the same with Escape as the first step back: Escape gives the move up by itself, RD back and still selected, and the sentence of this issue is not said, at the key or at the pointer step after it" \
                $e [list {{350 0} RD 0 0} 0 {{350 0} RD 0 0} 0]
            left18
            rk k:Right w:300
            set e [list [under_way] [said18]]
            hover 500 60
            lappend e [st18] [gave18]
            end18
            check "D2318-K5 (the X server's own pointer and keys) the same with a key that moves the view (Right) as the first step back: the view moves and the move stays in hand, nothing said; at the next pointer step the move is given up, RD back and selected, the sentence once" \
                $e [list 1 0 {{350 0} RD 0 0} 1]
            left18
            rk bd:1 w:150
            set e [list [at_of RD] [under_way] [gave18]]
            rk bu:1 w:300
            lappend e [at_of RD] [under_way] [xschem get modified] [gave18] [moves18]
            ukey
            lappend e [expr {[xschem get wires] - $::W0}]
            end18
            check "D2318-K6 (the X server's own pointer) the same with a PRESS of the left button as the first step back, where the pointer stands: the move is given up at the press, the sentence once; the press is then a plain press on the device under the pointer (a drag of its own while the button is down) and its release with no step puts nothing down (RD in its place, no `*`, no line of a move), and `u` takes back the edit made before the drag" \
                $e [list {350 0} 1 1 {350 0} 0 0 1 0 -1]
        }
        # The drag is given up while its button is still down, and the button is then let go
        # in the tab or window the program brought to the front. No move is under way in the
        # drag's tab at that release, so nothing is noted there; the held drag's mark goes
        # down with its button all the same.
        group M {
            # the held drag's mark of the window in front
            proc mark18 {} { set m ? ; regexp {drag_elements=([0-9]+)} [xschem globals] -> m ; return $m }
            # a click of the X server's own pointer on a widget's upper left part
            proc rclick18 {w} {
                set x [expr {[winfo rootx $w] + 12}] ; set y [expr {[winfo rooty $w] + 8}]
                must18 $w $x $y
                rk m:$x,$y w:200 bd:1 w:60 bu:1 w:300 ; update
            }
            # the designer's click in the second tab's sheet and the way back to the bench's
            # tab, the pointer on its sheet again and two steps taken there
            proc away18 {} {
                rclick18 .tabs.x1
                set f [xschem get current_win_path]
                set x [expr {[winfo rootx .drw] + 300}] ; set y [expr {[winfo rooty .drw] + 260}]
                must18 .drw $x $y
                rk m:$x,$y w:200 bd:1 w:60 bu:1 w:300 ; update
                rclick18 .tabs.x0
                lassign [rootpt 450 60] x y ; lassign [rootpt 470 80] x2 y2
                rk m:$x,$y w:200 m:$x2,$y2 w:300 ; update
                return $f
            }
            foreach {row end what} {
                D2318-M1 esc  {Escape}
                D2318-M2 u    {the key `u`}
                D2318-M3 door {a door (`xschem give_up_under_way door`)}
            } {
                two18
                held18
                switch -- $end {
                    esc  { rk k:Escape w:300 }
                    u    { rk k:u w:300 }
                    door { xschem give_up_under_way door ; update }
                }
                set e [list [st18]]
                door18 raise
                rk bu:1 w:300
                xschem new_schematic switch .drw ; update
                lappend e [mark18]
                rk k:m w:300
                lappend e [under_way]
                set f [away18]
                lappend e [expr {$f ne {.drw}}] [xschem get current_win_path] [under_way] [expr {[at_of RD] ne {350 0}}] [said18]
                end18
                check "$row (the X server's own pointer and keys) a held drag of RD given up by $what while the button is down; the program brings the second tab to the front and the button is let go there. Back at the bench's tab the held drag's mark is down; the key `m` takes RD in hand, and after a click in the second tab's sheet and the way back the move is still in hand (RD follows the pointer) and the sentence of this issue is not said: no button was let go under that move" \
                    $e [list {{350 0} RD 0 0} 0 1 1 .drw 1 1 0]
            }
            two18
            held18
            rk k:Escape w:300
            door18 raise
            rk bu:1 w:300
            xschem new_schematic switch .drw ; update
            rk k:m w:300
            lassign [rootpt 450 60] x y ; rk m:$x,$y w:200
            set e [list [under_way]]
            rk bd:5 w:60 bu:5 w:300 ; update
            lappend e [under_way] [xschem get modified] [told {*given up*}]
            end18
            check "D2318-M4 (the X server's own pointer and keys) the same door after Escape, then the key `m` and a notch of the wheel in the bench's tab: the move by its key stays in hand, as a wheel notch leaves it; nothing is put down, no `*`, nothing said" \
                $e [list 1 1 0 0]
            two18 1
            held18
            rk k:Escape w:300
            door18 window
            set f [xschem get current_win_path]
            rk bu:1 w:300
            xschem new_schematic switch .drw ; update
            set e [list [expr {$f ne {.drw}}] [mark18]]
            rk k:m w:300
            lappend e [under_way]
            set x [expr {[winfo rootx $::WIN] + 200}] ; set y [expr {[winfo rooty $::WIN] + 150}]
            # the main window is on top since the scene's start and may cover the other one
            lappend e [ontop18 $::WIN $x $y]
            rk m:$x,$y w:250 bd:1 w:60 bu:1 w:300 ; update
            xschem new_schematic switch .drw ; update
            hover 450 60 ; hover 470 80
            lappend e [under_way] [said18]
            end18
            if {$e ne [list 1 0 1 {} 1 0]} { puts "note: D2318-M5 the ground of its click as it was found: $::GROUND18" }
            check "D2318-M5 (the X server's own pointer and keys) the same with a separate schematic window: Escape with the button down, the program makes that window the current one, the button is let go; back in the main window the mark is down, the key `m` takes RD in hand, the other window's sheet stands under the point of the click (brought on top where the main window covered it), and after a click in the other window's sheet the move is still in hand at the pointer's next steps in the main window, nothing said" \
                $e [list 1 0 1 {} 1 0]
        }
        # A box of the program takes the release in the drag's own tab: unsaved work, a held
        # drag given up by Escape with the button down, the key Control-w, which asks; the
        # button is let go while the box stands, and the box is answered Cancel. No release
        # reaches the sheet and no other window is in front.
        group G {
            # the X server's own pointer and keys from inside a wait of `rk`
            proc rkn18 {args} {
                set ::rkn_done 0
                set fd [open "|python3 [list $::RK18] $::env(DISPLAY) run $args 2>@1" r]
                fconfigure $fd -blocking 0
                fileevent $fd readable [list apply {{fd} { read $fd ; if {[eof $fd]} { catch {close $fd} ; set ::rkn_done 1 } }} $fd]
                set t [after 20000 {set ::rkn_done 2}]
                vwait ::rkn_done ; after cancel $t
                update ; after 120 ; update
            }
            # the question box of the close: the held button is let go while it stands, then
            # its Cancel is pressed; records where the grab is and the mark before and after
            # that release
            proc box18 {ser {n 0}} {
                if {$ser != $::SER18} { return }
                if {![winfo exists .dialog.f1.b2] || ![winfo viewable .dialog.f1.b2]} {
                    if {$n < 40} { after 250 [list box18 $ser [incr n]] } else { set ::BOX18 none }
                    return
                }
                set b [list [grab current] [mark18]]
                rkn18 bu:1 w:300
                lappend b [mark18]
                .dialog.f1.b2 invoke
                set ::BOX18 $b
            }
            # the scene up to the box's Cancel, the pointer at rest where the drag stood;
            # answers what the box found
            proc boxed18 {} {
                two18 ; xschem set_modify 1
                held18
                rk k:Escape w:300 ; update
                set ::BOX18 - ; incr ::SER18
                rename ::ask_save ::ask_save_stub18 ; rename ::ask_save_door_lib ::ask_save
                after 300 [list box18 $::SER18]
                rk k:Control_L+w w:500
                for {set i 0} {$i < 120 && $::BOX18 eq {-}} {incr i} { after 100 ; update }
                rename ::ask_save ::ask_save_door_lib ; rename ::ask_save_stub18 ::ask_save
                if {$::BOX18 eq {-} || $::BOX18 eq {none}} { rk bu:1 w:300 }
                after 300 ; update
                return $::BOX18
            }
            set ::SER18 0
            set b [boxed18]
            lassign [rootpt 400 10] x y ; lassign [rootpt 390 0] x2 y2
            rk m:$x,$y w:150 m:$x2,$y2 w:250
            set e [list $b [file tail [xschem get schname]] [mark18]]
            rk k:m w:300
            lappend e [under_way]
            lassign [rootpt 450 60] x y ; rk m:$x,$y w:200 ; rk bd:5 w:60 bu:5 w:300 ; update
            lappend e [under_way] [told {*given up*}]
            end18
            check "D2318-G1 (the X server's own pointer and keys) unsaved work; a held drag of RD given up by Escape while the button is down; the key Control-w, which asks; the button let go while the box stands (the box holds the pointer: the mark is still up after it); Cancel. The tab is still the bench's; after two pointer steps on its sheet the mark is down; the key `m` takes RD in hand, and a wheel notch leaves the move in hand, nothing said" \
                $e [list {.dialog 1 1} tb.sch 0 1 1 0]
            set b [boxed18]
            rk k:m w:300
            set e [list $b [mark18] [under_way]]
            rk bd:5 w:60 bu:5 w:300 ; update
            lappend e [under_way] [told {*given up*}]
            end18
            check "D2318-G2 (the X server's own pointer and keys) the same, the pointer at rest after the box: the key `m` is the sheet's first event, the mark goes down at it, and the wheel notch after it leaves the move in hand" \
                $e [list {.dialog 1 1} 0 1 1 0]
            set b [boxed18]
            # the copy writes the clipboard's file into the home: the row puts back what stood there
            keepclip18 {
                xschem copy ; update
                rk k:Control_L+v w:300
                set e [list $b [mark18] [under_way]]
                lassign [rootpt 450 60] x y ; rk m:$x,$y w:200 ; rk bd:5 w:60 bu:5 w:300 ; update
                lappend e [under_way] [told {*given up*}]
                end18
            }
            check "D2318-G3 (the X server's own pointer and keys) the same, and a paste by Control-v after the box: the paste stays in hand at a wheel notch" \
                $e [list {.dialog 1 1} 0 1 1 0]
            two18
            held18
            rk k:Escape w:300 ; update
            lassign [rootpt 410 20] x y ; lassign [rootpt 430 40] x2 y2 ; rk m:$x,$y w:150 m:$x2,$y2 w:200 ; update
            set e [list [mark18] [expr {([xschem get ui_state] & 16) != 0}]]
            rk k:Right w:300 ; rk bd:5 w:60 bu:5 w:300
            lassign [rootpt 450 60] x y ; rk m:$x,$y w:200 ; update
            lappend e [mark18] [expr {([xschem get ui_state] & 16) != 0}]
            rk bu:1 w:300 ; update
            lappend e [mark18] [selnames] [under_way]
            end18
            check "D2318-G4 (the X server's own pointer and keys) a held drag given up by Escape and the button NOT let go: through pointer steps, a key that moves the view, a wheel notch and more steps, all with the button down, the mark stays up and the pointer draws no selection rectangle; the release takes the mark down and selects nothing more" \
                $e [list 1 0 1 0 0 RD 0]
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
        # the first step back is a release of the left button
        two18
        held_ev18
        door18 raise
        lassign [scr 390 0] sx sy
        xschem callback .drw 5 $sx $sy 0 1 0 256 ; update idletasks
        xschem new_schematic switch .drw ; update
        lassign [scr 390 0] sx sy
        xschem callback .drw 5 $sx $sy 0 1 0 256 ; update idletasks
        set e [list [st18] [gave18] [moves18]]
        ukey
        lappend e [expr {[xschem get wires] - $::W0}]
        end18
        check "D2318-C6 (events handed to the canvas) the door of row D2318-T1, and the first step back in the bench's tab is a RELEASE of the left button (no press of it was seen there): the move is given up at it and not put down -- RD back in its place and selected, no `*`, the sentence once, no line of a move -- and `u` takes back the edit made before the drag" \
            $e [list {{350 0} RD 0 0} 1 0 -1]
        # the first step back is a door that gives the move up itself; then a move by its key
        two18
        held_ev18
        door18 raise
        lassign [scr 390 0] sx sy
        xschem callback .drw 5 $sx $sy 0 1 0 256 ; update idletasks
        xschem new_schematic switch .drw ; update
        catch {xschem netlist} ; update idletasks
        set e [list [st18] [told {Move given up, as Escape does*}] [said18]]
        hover 350 0 ; key 109 ; hover 420 40
        lappend e [under_way]
        lassign [scr 420 40] sx sy
        xschem callback .drw 4 $sx $sy 0 4 0 0 ; xschem callback .drw 5 $sx $sy 0 4 0 0 ; update idletasks
        lappend e [under_way] [moves18]
        esc
        end18
        check "D2318-C7 (events handed to the canvas) the door of row D2318-T1, and the first step back is the netlist's door, which gives the move up itself with its own sentence; then a pointer step, RD taken in hand by the key `m`, and a wheel notch: the move stays in hand and is not put down (the mark of the held drag came down at the pointer step, where the note of the button came down)" \
            $e [list {{350 0} RD 0 0} 1 0 1 1 0]
    }
    group B {
        two18
        press 300 -80 ; motion 320 -60 ; motion 420 60
        set h [list [bit 16] [selnames]]
        door18 raise
        lassign [scr 420 60] sx sy
        xschem callback .drw 5 $sx $sy 0 1 0 256 ; update idletasks
        xschem new_schematic switch .drw ; update
        set e [list $h [bit 16]]
        hover 500 60
        lappend e [bit 16] [selnames] [told {*given up*}]
        hover 520 80 ; clickat 520 80
        lappend e [selnames] [xschem get modified] [llength [lsearch -all -glob [loggained $::L0] {xschem select_inside *}]]
        end18
        check "D2318-B1 (events handed to the canvas) a selection box under a held button, drawn over RD and its two labels; the program brings the second tab to the front and the button is let go there. Back at the bench's tab the box still stands; at the first pointer step it is taken down as Escape takes a box down: nothing is selected, nothing is said; the next click on the empty sheet selects nothing and the log holds no line of a box" \
            $e [list {1 {}} 1 0 {} 0 {} 0 0]
        # a box that had taken objects by the time its button came up: its line for the log
        two18
        clickat 200 0
        set h [selnames]
        press 300 -80
        foreach {x y} {310 -70 320 -60 380 20 420 60 430 70 432 72} { motion $x $y }
        lappend h [bit 16] [selnames]
        door18 raise
        lassign [scr 420 60] sx sy
        xschem callback .drw 5 $sx $sy 0 1 0 256 ; update idletasks
        xschem new_schematic switch .drw ; update
        hover 500 60 ; update idletasks
        set lines [loggained $::L0]
        set on [expr {[logfile] ne {}}]
        set e [list $h [bit 16] [selnames] [told {*given up*}] [llength [lsearch -all -glob $lines {xschem select_inside *}]]]
        end18
        lappend e [expr {$on ? [lindex [again18 $lines] 0 1] : {-}}]
        check "D2318-B3 (events handed to the canvas) R1 selected, then a selection box drawn over RD and its two labels in several steps, so that it has taken them and let R1 go by the time the button comes up in the other tab. At the first pointer step back the box is taken down, what it had taken stays selected and nothing is said; with the session log on the log holds the box's line, and the lines up to that step given again end with the session's selection" \
            $e [list {R1 1 {RD l10 l9}} 0 {RD l10 l9} 0 $on [expr {$on ? {RD l10 l9} : {-}}]]
        # a box that stands with no button down by design: unselect by area, by its key
        two18
        xschem select_all ; update idletasks
        set n0 [llength [selnames]]
        hover 300 -80 ; key 68 1
        clickat 300 -80
        foreach {x y} {310 -70 320 -60 380 20 420 60 430 70} { hover $x $y }
        update idletasks
        set n1 [llength [selnames]]
        set h [list [bit 16] [bit 524288] [expr {$n0 - $n1}] [expr {{RD} in [selnames]}]]
        door18 raise
        clickat 300 100
        xschem new_schematic switch .drw ; update
        hover 440 80 ; update idletasks
        set e [list $h [bit 16] [bit 524288] [expr {[llength [selnames]] == $n1}] [told {*given up*}]]
        clickat 440 80
        lappend e [bit 16] [bit 524288] [expr {[llength [selnames]] == $n1}]
        esc ; esc ; end18
        check "D2318-B2 (events handed to the canvas) everything selected, the key Shift-D and a click: the unselect box, which follows the pointer with NO button down, has let RD and its two labels go; the program brings the second tab to the front and a click is made on its sheet. Back at the bench's tab the box still stands after a pointer step, nothing is said, and the click that ends it leaves selected what was selected after the box's steps" \
            $e [list {1 1 3 0} 1 1 1 0 0 0 1]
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
# The paste row's bracket around the same copy, in both states of the home: with a
# clipboard file standing before it (one of this row's own, so that the row does not hang
# on what an earlier suite left) the file holds its old content afterwards, and with none
# standing there is none afterwards. The home's own file, where it has one, is set aside
# for the row and put back.
group H {
    set clip [file join $::env(HOME) .xschem .clipboard.sch] ; set dir [file dirname $clip]
    set stood [file exists $clip] ; set nodir [expr {![file isdirectory $dir]}] ; set was {}
    if {$stood} { set was [rbin $clip] }
    set old "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}\nT {a clipboard that stood before the row} 0 0 0 0 0.4 0.4 {}\n"
    set e {}
    set rc [catch {
        begin_case ; xschem unselect_all ; xschem select instance RD
        file mkdir $dir ; wbin18 $clip $old
        set during {}
        keepclip18 { xschem copy ; update ; catch {set during [rbin $clip]} }
        lappend e [expr {$during ne {} && $during ne $old}] [expr {[file exists $clip] && [rbin $clip] eq $old}]
        file delete $clip
        set during 0
        keepclip18 { xschem copy ; update ; set during [file exists $clip] }
        lappend e $during [file exists $clip]
        xschem unselect_all
    } err]
    if {$stood} { wbin18 $clip $was } else { file delete $clip ; if {$nodir} { catch {file delete $dir} } }
    if {$rc} { error $err }
    check "D2318-H2 the clipboard's file of the home around the paste row's copy: with a file standing before the copy, the copy writes its own over it and the file holds the old content afterwards; with none standing, the copy makes one and there is none afterwards" \
        $e [list 1 1 1 0]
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
