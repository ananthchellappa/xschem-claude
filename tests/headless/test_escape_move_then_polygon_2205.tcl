# test_escape_move_then_polygon_2205.tcl -- issue 2205: Escape with a move under way and a
# polygon begun gives the move up first and then closes the polygon
# (doc/claude/issues/2205-*.md; the card
# `escape-with-a-move-under-way-and-a-polygon-begun-puts-the-block-down`, option `cure`).
#
# The user's steps: a device clicked, `m` (it hangs on the pointer), Shift-P and three clicks
# (a polygon begun), Escape. On the bench the device was PUT DOWN where the pointer was and
# the polygon was gone; one level down, with the undo in memory and with fluid editing off the
# device was back, the polygon was gone all the same, and `u` or `U` showed a sheet that was
# no edit of the user's. Now abort_operation() (src/callback.c) gives the move up first and
# closes the polygon after it: the device is back, the polygon is stored, and the undo list
# holds one step for it.
#
#   A*  the bench: the sheet, what is in hand, what is selected, the user's next action, the
#       undo list against a hand list, the autosave file on disk
#   B*  one level down
#   C*  the memory undo, and fluid editing off
#   S*  two devices selected and moved together; the polygon begun before the move
#   D*  what is as before: a copy under way and a polygon begun; a polygon alone; a move with
#       a rectangle or a wire begun; `xschem abort_operation` typed by a script in that state
#   L*  the session log (with --logdir): the session's lines given again leave its sheet
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R12-U-fix.md.
#
# Turned for issue 2259 (doc/claude/issues/2259-*.md), twice. Shift-P pressed with a move under
# way gives the move up, and `m` or `c` pressed with a shape begun gives the shape up: no
# key makes the state these rows are about (a move under way AND a shape begun) any more.
# A script still does, and the cure in abort_operation() still answers it: the device
# clicked, the shape begun by its key, then the move begun by the form of a script that is
# no door of the rule (`xschem move_objects start <x> <y> kissing stretch` at the pointer's
# place: proc `move_by_script`, door_in_hand_lib_2113.tcl). For a copy no such form is
# there: row D1 presses `c` past the gates (`xschem test_gate_bypass`). Every expectation
# is as it was.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name escape_move_then_polygon_2205
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]
source [file join [file dirname [info script]] door_in_hand_lib_2113.tcl]

# the places of the clicks are worked out from the zoom: the window's own size first
if {$GUI} {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}

# R1 of the bench (200,0; a wire on its upper pin) and R1 of the block (100,0; a wire on each
# pin) are what moves (the pointer goes in two steps: a live step is made when it is at
# another grid point).
# Since issue 2259 each of the two commands gives the other up at its key, so a move and a
# shape are under way TOGETHER only by a script: the device clicked, the shape begun by its
# key, THEN the move begun by `xschem move_objects start` (`k` 109), or `c` pressed past the
# gates (`k` 99).
proc both {shape x y k} {
    clickat $x $y ; $shape
    if {$k == 109} { move_by_script } else { copy_past_the_gates }
    hover 430 330 ; hover 440 340
}
# Shift-P and three clicks: a polygon begun, its fourth point on the pointer
proc g_poly {} { key 80 1 ; hover 300 300 ; clickat 300 300 ; hover 400 400 ; clickat 400 400 ; hover 450 350 ; clickat 450 350 ; hover 420 320 }
proc g_rect {} { key 114 ; hover 300 300 ; clickat 300 300 ; hover 400 400 }
proc g_wire {} { key 119 ; hover 600 -300 ; clickat 600 -300 ; hover 650 -300 }
proc npoly {} { xschem get polygons [xschem get rectcolor] }
proc nrect {} { xschem get rects [xschem get rectcolor] }
# the sheet with its polygons
proc sheetp {} { list [sheet] [npoly] }
# the undo kind and fluid editing of the cases that follow
set CFG_UNDO disk ; set CFG_FLUID 1
proc cfg_apply {} { catch {xschem undo_type $::CFG_UNDO} ; set ::fluid_editing $::CFG_FLUID }
proc cfg_back {} { catch {xschem undo_type disk} ; set ::fluid_editing 1 }
# `u` three times and `U` three times: what the sheet is after each press
proc walk {s0 s1 s2} {
    set o {}
    foreach k {ukey ukey ukey Ukey Ukey Ukey} {
        $k
        set s [sheetp]
        lappend o [expr {$s eq $s0 ? {before} : $s eq $s1 ? {edit} : $s eq $s2 ? {edit+polygon} : {OTHER}}]
    }
    return $o
}

# One case: an edit, the move, the polygon, Escape. `level` 1: in the block x1.
proc esc_case {tag level cx cy r1} {
    begin_case
    cfg_apply
    if {$level} { down x1 ; xschem zoom_full ; update idletasks }
    set where [expr {$level ? {one level down, } : {}}]
    set how "(undo $::CFG_UNDO, fluid editing [expr {$::CFG_FLUID ? {on} : {off}}])"
    set s0 [sheetp]
    edit
    set s1 [sheetp]
    both g_poly $cx $cy 109
    set was [list [bit 32] [bit 2048]]
    esc
    set s2 [list [lindex $s1 0] 1]
    check "$tag.1 ${where}an edit, R1 clicked, Shift-P and three clicks, then the move begun by a script (R1 on the pointer), Escape $how: both were under way; R1 is back at its place, the sheet is the one with the edit, ONE polygon is stored, nothing is under way, R1 is still selected" \
        [list $was [at_of R1] [expr {[sheet] eq [lindex $s1 0]}] [npoly] [under_way] [bit 2048] [selnames]] [list {1 1} $r1 1 1 0 0 R1]
    hover 600 200 ; hover 620 220
    check "$tag.2 the user's next action (the pointer moved): nothing follows it, the sheet and the polygon are as after the Escape" \
        [list [expr {[sheetp] eq $s2}] [under_way] [bit 2048]] {1 0 0}
    check "$tag.3 then `u`, `u`, `u`, `U`, `U`, `U` against a hand list: the polygon goes, the edit goes, nothing; the edit again, the polygon again, nothing (never a sheet in mid-move)" \
        [walk $s0 $s1 $s2] {edit before before edit edit+polygon edit+polygon}
    esc ; esc ; xschem unselect_all ; xschem set_modify 0
    cfg_back
}

group A {
    esc_case A 0 200 0 {200 0}
    # the autosave file on disk: the block at its place and the polygon in it
    begin_case
    both g_poly 200 0 109
    esc
    update idletasks
    set f [expr {[file exists $::TBB] ? [rbin $::TBB] : {}}]
    check "A4 no edit before, the move, the polygon, Escape: the title has its `*` (the polygon is an edit) and the autosave file beside the bench holds R1 at its place and one polygon" \
        [list [titled] [expr {$f eq {} ? {nofile} : [infile_r1 $::TBB]}] [regexp -all -line {^P } $f]] {{1 1} {200 0} 1}
    esc ; esc ; xschem unselect_all
    xschem set_modify 0
    file delete -force $::TBB
}

group B {
    esc_case B 1 100 0 {100 0}
}

group C {
    foreach {undo fluid} {memory 1 disk 0 memory 0} {
        set ::CFG_UNDO $undo ; set ::CFG_FLUID $fluid
        esc_case "C-$undo-fluid$fluid" 0 200 0 {200 0}
    }
    set ::CFG_UNDO memory ; set ::CFG_FLUID 1
    esc_case "C-memory-fluid1-down" 1 100 0 {100 0}
    set ::CFG_UNDO disk ; set ::CFG_FLUID 1
}

# what is selected rides along: V1 and R1 selected and moved together
group S {
    begin_case
    set s0 [sheetp]
    clickat 0 0
    lassign [scr 200 0] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 6 $sx $sy 0 0 0 1 ; xschem callback .drw 4 $sx $sy 0 1 0 1 ; xschem callback .drw 5 $sx $sy 0 1 0 257 ; update idletasks
    set sel0 [selnames]
    g_poly
    move_by_script ; hover 430 330 ; hover 440 340
    set was [list [bit 32] [bit 2048]]
    esc
    check "S1 V1 and R1 selected, Shift-P and three clicks, then the move begun by a script (both on the pointer), Escape: both are back at their places and still selected, the sheet is the bench's, ONE polygon is stored" \
        [list $sel0 $was [at_of V1] [at_of R1] [expr {[sheet] eq [lindex $s0 0]}] [npoly] [selnames] [under_way]] [list {R1 V1} {1 1} {0 0} {200 0} 1 1 {R1 V1} 0]
    ukey
    check "S2 then `u`: the polygon goes and the sheet is the bench's" [expr {[sheetp] eq $s0}] 1
    esc ; esc ; xschem unselect_all ; xschem set_modify 0
    # the polygon begun first (R1 selected before), then the move
    begin_case
    set s0 [sheetp]
    clickat 200 0
    g_poly
    move_by_script ; hover 430 330 ; hover 440 340
    set was [list [bit 32] [bit 2048]]
    esc
    check "S3 R1 selected, Shift-P and three clicks, THEN the move begun by a script (R1 on the pointer), Escape: R1 is back at its place, the sheet is the bench's, ONE polygon is stored, nothing is under way" \
        [list $was [at_of R1] [expr {[sheet] eq [lindex $s0 0]}] [npoly] [under_way] [bit 2048]] {{1 1} {200 0} 1 1 0 0}
    esc ; esc ; xschem unselect_all ; xschem set_modify 0
}

group D {
    # a copy under way: nothing of it is on the sheet, and this was right before
    begin_case
    set s0 [sheetp]
    both g_poly 200 0 99
    set was [list [bit 64] [bit 2048]]
    esc
    set after [list $was [at_of R1] [xschem get instances] [npoly] [under_way] [bit 2048]]
    ukey
    check "D1 (as before) R1 clicked, Shift-P and three clicks, then `c` pressed past the gates (a copy on the pointer), Escape: the copy is given up (no device more), the polygon is closed and stored; `u` takes the polygon" \
        [list $after [expr {[sheetp] eq $s0}]] [list [list {1 1} {200 0} [lindex $s0 0 0] 1 0 0] 1]
    esc ; esc ; xschem unselect_all ; xschem set_modify 0
    # a polygon alone
    begin_case
    set s0 [sheetp]
    g_poly
    esc
    set n [npoly]
    ukey
    check "D2 (as before) a polygon begun and nothing else, Escape: it is closed and stored; `u` takes it" \
        [list $n [expr {[sheetp] eq $s0}]] {1 1}
    esc ; esc ; xschem unselect_all ; xschem set_modify 0
    # a rectangle or a wire begun with the move: both are given up, nothing is stored
    foreach {k with what} {3 g_rect {a rectangle begun} 4 g_wire {a wire begun}} {
        begin_case
        set s0 [sheetp] ; set r0 [nrect]
        both $with 200 0 109
        esc
        check "D$k (as before) R1 clicked, $what, then the move begun by a script (R1 on the pointer), Escape: both are given up, R1 is back, nothing is stored, the title is clean" \
            [list [at_of R1] [expr {[sheetp] eq $s0}] [nrect] [under_way] [bit 1] [bit 2] [xschem get modified]] [list {200 0} 1 $r0 0 0 0 0]
        esc ; esc ; xschem unselect_all ; xschem set_modify 0
    }
    # the same state given up by a script's `xschem abort_operation` (every caller of the one function)
    begin_case
    set s0 [sheetp]
    both g_poly 200 0 109
    xschem abort_operation 1
    check "D5 the move and the polygon, then `xschem abort_operation 1` (the line Escape writes for a typed thing in hand): R1 is back, ONE polygon is stored, nothing is under way" \
        [list [at_of R1] [expr {[sheet] eq [lindex $s0 0]}] [npoly] [under_way] [bit 2048]] {{200 0} 1 1 0 0}
    esc ; esc ; xschem unselect_all ; xschem set_modify 0
    # `u` in that state (issue 2045): the polygon is given up, then the move
    begin_case
    set s0 [sheetp]
    both g_poly 200 0 109
    ukey
    set one [list [bit 2048] [npoly] [under_way]]
    ukey
    check "D6 (as before) the move and the polygon, then `u` and `u`: the first gives the polygon up and stores nothing (the move is still under way), the second gives the move up; the sheet is the bench's" \
        [list $one [under_way] [at_of R1] [expr {[sheetp] eq $s0}]] {{0 0 1} 0 {200 0} 1}
    esc ; esc ; xschem unselect_all ; xschem set_modify 0
    # the line Escape writes for the polygon, as a script calls it: `xschem polygon x y ...`
    # is one undo step of its own, as `xschem rect` is (issue 0127)
    begin_case
    set w0 [xschem get wires]
    xschem wire 2000 2000 2100 2000
    xschem polygon 300 300 400 400 450 350
    set mid [list [expr {[xschem get wires] - $w0}] [npoly]]
    xschem undo
    check "D7 `xschem wire ...`, `xschem polygon` with three points, `xschem undo`, called as a script calls them: the undo takes the polygon and nothing else, the wire stays" \
        [list $mid [expr {[xschem get wires] - $w0}] [npoly]] {{1 1} 1 0}
    esc ; esc ; xschem unselect_all ; xschem set_modify 0
}

group L {
    if {[logfile] eq {}} {
        puts "skip: U2205-L rows, the lines of the session log -- the log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
    } else {
        # an edit that IS a line of the log: a wire drawn by its key and two clicks
        proc logged_edit {} { key 119 ; hover 1000 -300 ; clickat 1000 -300 ; hover 1100 -300 ; clickat 1100 -300 ; esc ; esc }
        # a line typed in the Command window: through its own entry and ciw_exec on a display,
        # by ciw_exec's own sequence without one (as the suite of issue 2193)
        proc typed {cmd} {
            if {$::GUI && [winfo exists .ciw.c.e]} {
                .ciw.c.e delete 1.0 end ; .ciw.c.e insert 1.0 $cmd ; ciw_exec
            } else {
                xschem log_action -reset ; xschem log_action -suppressecho 1
                set ::ciw_out_pending {}
                set code [catch {uplevel #0 $cmd} res]
                xschem log_action -suppressecho 0 ; ciw_log_outcome $code $cmd $res
            }
            update idletasks
        }
        # the lines given again to the bench as saved, through the proc of the replay door
        # (Tools > Replay action log...): 1 when the whole file ran
        proc again {lines} {
            set lf [file join $::scratch replay_2205.log]
            set f [open $lf w] ; puts $f [join $lines \n] ; close $f
            begin_case
            set rc [replay_action_log_run $lf]
            update idletasks
            file delete -force $lf
            return $rc
        }
        begin_case
        set n0 [logsize]
        logged_edit
        set s1 [sheetp]
        both g_poly 200 0 109
        esc
        set sess [sheetp]
        # a mark line first: a click's line still held is written before it (the lines read
        # below leave `#` lines out)
        xschem log_action {# end of the steps}
        set lines [loggained $n0]
        esc ; esc ; xschem unselect_all ; xschem set_modify 0
        set rc [again $lines]
        esc ; esc
        check "L1 a wire drawn, the move, the polygon, Escape: the session ends with R1 at its place and one polygon more than after the wire; its lines given again through the replay door (replay_action_log_run) on the bench as saved end on the same sheet (the lines: $lines)" \
            [list [expr {$sess eq [list [lindex $s1 0] 1]}] $rc [expr {[sheetp] eq $sess}] [llength [lsearch -all -glob $lines {xschem polygon *}]]] {1 1 1 1}
        xschem unselect_all ; xschem set_modify 0
        # the second reader's F2: a `u` after the polygon, given again, takes the polygon too
        begin_case
        set n0 [logsize]
        set w0 [xschem get wires]
        typed {xschem wire 2000 2000 2100 2000}
        g_poly
        esc
        ukey
        set sess [list [expr {[xschem get wires] - $w0}] [npoly]]
        xschem log_action {# end of the steps}
        set lines [loggained $n0]
        esc ; esc ; xschem unselect_all ; xschem set_modify 0
        set rc [again $lines]
        esc ; esc
        set n {}
        foreach pat {{xschem wire *} {xschem polygon *} {xschem undo*}} { lappend n [llength [lsearch -all -glob $lines $pat]] }
        check "L2 a wire typed, a polygon closed by Escape, `u`: the session keeps the wire and has no polygon; the three lines given again through the replay door on the bench as saved end the same: the wire is there, the polygon is not (the lines: $lines)" \
            [list $sess $rc [list [expr {[xschem get wires] - $w0}] [npoly]] $n] {{1 0} 1 {1 0} {1 1 1}}
        xschem unselect_all ; xschem set_modify 0
        rename again {} ; rename typed {}
        rename logged_edit {}
    }
}

door_lib_end
finish
