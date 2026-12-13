# test_polygon_below_three_points_2261.tcl -- issue 2261: a polygon of fewer than three points
# is not stored (doc/claude/issues/2261-*.md; the card
# `escape-with-one-or-two-points-of-a-polygon-stores-a-polygon-of-that-many-points`).
#
# The user's steps: Shift-P, one click (or two), Escape. A polygon of one point (or of two)
# was stored: an object that cannot be seen, an undo step, the `*`; and its line of the
# session log, given again, stored nothing and left the Polygon command waiting for a click.
# Now no end of the command stores fewer than three points (new_polygon(), src/actions.c):
# nothing is stored, no step, no `*`, the command is over, one sentence says so, and the log
# gets a comment where the line was.
#
#   P*  each end of the command (Escape, Return, the double click, a click on the first
#       point) below three PLACES: two clicks and Return, or two clicks and a click on the
#       first point, make three points on two places, a line there and back: not stored
#   I*  the same with `infix_interface` on, where Shift-P takes the pointer's place as the
#       first point
#   Q*  what is as before: three places and more at each end; a click on the same point
#   M*  with a move begun after the polygon (the state of issue 2205, made by a script)
#   L*  the session log (with --logdir): the lines given again end as the session did; a
#       line of an older log reads as it did
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R14-E-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name polygon_below_three_points_2261
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]
source [file join [file dirname [info script]] door_in_hand_lib_2113.tcl]

if {$GUI} {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}

proc npoly {} { xschem get polygons [xschem get rectcolor] }
proc tidy {} { esc ; esc ; xschem unselect_all ; xschem set_modify 0 }
set SAID {Polygon: fewer than three points, nothing is stored}
set PTS {{300 300} {400 400} {450 350}}
# Shift-P and n clicks, the pointer then at 420 320
proc poly_begun {n} {
    key 80 1
    for {set i 0} {$i < $n} {incr i} { lassign [lindex $::PTS $i] x y ; hover $x $y ; clickat $x $y }
    hover 420 320
}
# the ends of the command
proc end_esc {} { esc }
proc end_return {} { key 65293 }
proc end_double {} {
    lassign [scr 420 320] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 4 $sx $sy 0 1 0 0 ; xschem callback .drw 5 $sx $sy 0 1 0 256
    xschem callback .drw -3 $sx $sy 0 1 0 0 ; xschem callback .drw 5 $sx $sy 0 1 0 256
    update idletasks
}
proc end_first {} { hover 300 300 ; clickat 300 300 }
# the sheet with its polygons and the title
proc seenp {} { list [seen] [npoly] }
# the same without the title's mark (an undo leaves the `*`): devices, wires, texts, polygons
proc bare {{s {}}} { if {$s eq {}} { set s [seenp] } ; list [lrange [lindex $s 0] 0 2] [lindex $s 1] }

group P {
    foreach {tag n ender what} {
        esc1    1 end_esc    {one click, Escape}
        esc2    2 end_esc    {two clicks, Escape}
        return1 1 end_return {one click, Return}
        double1 1 end_double {one click, a double click}
        return2 2 end_return {two clicks, Return (closed on its first point: three points on two places)}
        first2  2 end_first  {two clicks, a click on the first point (three points on two places)}
    } {
        begin_case
        set s0 [seenp]
        edit
        set s1 [seenp]
        poly_begun $n
        set was [bit 2048]
        $ender
        check "P-$tag.1 an edit, Shift-P, $what: the polygon was begun; NO polygon is stored, the sheet and its title are the ones with the edit, the command is over (nothing begun, nothing waits for a click), and the status line says so" \
            [list $was [npoly] [expr {[seenp] eq $s1}] [bit 2048] [bit 65536] [line]] [list 1 0 1 0 0 $::SAID]
        hover 500 500 ; hover 520 520
        ukey
        set after_u [expr {[bare] eq [bare $s0] ? {before} : [bare] eq [bare $s1] ? {edit} : {OTHER}}]
        Ukey
        set after_U [expr {[bare] eq [bare $s0] ? {before} : [bare] eq [bare $s1] ? {edit} : {OTHER}}]
        check "P-$tag.2 then `u` and `U` against a hand list: `u` takes the edit made before (the polygon left no step), `U` brings it back; no polygon at any step" \
            [list $after_u $after_U [npoly]] {before edit 0}
        tidy
    }
    # one key further on: a click after it is a click, and the command can be taken again
    begin_case
    poly_begun 1
    esc
    clickat 350 0
    set sel [selnames]
    key 65535
    check "P5 Shift-P, one click, Escape, then a click on RD and the Delete key: the click selects RD alone and RD is what goes; no polygon" \
        [list $sel [has RD] [npoly]] {RD 0 0}
    tidy
    begin_case
    poly_begun 1
    esc
    poly_begun 3
    esc
    check "P6 Shift-P, one click, Escape, then Shift-P, three clicks, Escape: the second polygon is stored (the command works as before after a polygon that was not stored)" \
        [list [npoly] [bit 2048]] {1 0}
    tidy
    # the autosave file: nothing is written for a polygon that was not stored
    begin_case
    poly_begun 2
    esc
    update idletasks
    check "P7 no edit before, Shift-P, two clicks, Escape: the title is clean and no autosave file is beside the bench" [titled] {0 0}
    tidy
}

group Q {
    foreach {tag n ender what pts} {
        esc3    3 end_esc    {three clicks, Escape}                        3
        return3 3 end_return {three clicks, Return}                        4
        first3  3 end_first  {three clicks, a click on the first point}    4
        double2 2 end_double {two clicks, a double click}                  3
    } {
        begin_case
        set s0 [seenp]
        poly_begun $n
        $ender
        set mid [list [npoly] [bit 2048] [xschem get modified]]
        hover 500 500
        ukey
        check "Q-$tag (as before) Shift-P, $what: ONE polygon is stored ($pts points), the title has its `*`; `u` takes it" \
            [list $mid [npoly]] {{1 0 1} 0}
        tidy
    }
    begin_case
    poly_begun 1
    hover 300 300 ; clickat 300 300
    set mid [list [npoly] [bit 2048]]
    esc
    check "Q7 (as before) Shift-P, one click, a click on the same point: nothing happens, the polygon is still begun; its Escape stores nothing (one point)" \
        [list $mid [npoly] [bit 2048] [line]] [list {0 1} 0 0 $::SAID]
    tidy
}

# WITH `infix_interface` ON (the value the binary starts with) Shift-P takes the pointer's
# place as the first point: one click more makes two points, two clicks three
group I {
    foreach {tag n ender stored what} {
        esc1    1 end_esc    0 {one click, Escape (two points)}
        return1 1 end_return 0 {one click, Return (three points on two places)}
        first1  1 end_ifirst 0 {one click, a click on the first point (three points on two places)}
        esc2    2 end_esc    1 {two clicks, Escape (three places: a triangle)}
    } {
        begin_case
        set ::infix_interface 1
        set s0 [seenp]
        hover 300 300
        key 80 1
        set was [bit 2048]
        foreach pt [lrange {{400 400} {450 350}} 0 [expr {$n - 1}]] { lassign $pt x y ; hover $x $y ; clickat $x $y }
        hover 420 320
        if {$ender eq {end_ifirst}} { hover 300 300 ; clickat 300 300 } else { $ender }
        set mid [list [npoly] [bit 2048] [xschem get modified] [expr {[line] eq $::SAID}]]
        set ::infix_interface 0
        check "I-$tag with infix_interface on, the pointer at 300 300, Shift-P (the polygon is begun there), $what: [expr {$stored ? {ONE polygon is stored and the title has its `*`, as before} : {NO polygon is stored, the title is clean, and the status line says so}}]" \
            [list $was $mid] [list 1 [expr {$stored ? {1 0 1 0} : {0 0 0 1}}]]
        tidy
    }
}

group M {
    # R1 selected, the polygon begun with ONE point, then a move begun by a script (the state
    # of issue 2205: the move is given up first, then the polygon is closed; since issue 2259
    # the key `m` gives the polygon up, so no key makes it): nothing is stored, R1 is back
    begin_case
    set s0 [seenp]
    clickat 200 0
    poly_begun 1
    move_by_script ; hover 430 330 ; hover 440 340
    set was [list [bit 32] [bit 2048]]
    esc
    check "M1 R1 selected, Shift-P and one click, then a move begun by a script (R1 on the pointer), Escape: both were under way; R1 is back at its place, NO polygon is stored, the sheet and the title are as loaded, nothing is under way" \
        [list $was [at_of R1] [expr {[seenp] eq $s0}] [under_way] [bit 2048]] {{1 1} {200 0} 1 0 0}
    tidy
}

group L {
    if {[logfile] eq {}} {
        puts "skip: E2261-L rows, the lines of the session log -- the log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
    } else {
        proc logged_edit {} { key 119 ; hover 1000 -300 ; clickat 1000 -300 ; hover 1100 -300 ; clickat 1100 -300 ; esc ; esc }
        # the lines of the log since a size, comments included
        proc gained_all {n0} {
            set fd [open [logfile] r] ; seek $fd $n0 ; set t [read $fd] ; close $fd
            set o {} ; foreach l [split [string trimright $t \n] \n] { if {$l ne {}} { lappend o $l } } ; return $o
        }
        proc again {lines} {
            set lf [file join $::scratch replay_2261.log]
            set f [open $lf w] ; puts $f [join $lines \n] ; close $f
            begin_case
            set rc [replay_action_log_run $lf]
            update idletasks
            file delete -force $lf
            return $rc
        }
        foreach {tag n ender how} {L1 1 esc Escape L2 2 esc Escape L4 2 end_return Return L5 2 end_first {a click on the first point}} {
            begin_case
            set n0 [logsize]
            logged_edit
            poly_begun $n
            $ender
            set sess [list [seenp] [bit 65536] [bit 2048]]
            xschem log_action {# end of the steps}
            set all [gained_all $n0]
            set lines [loggained $n0]
            tidy
            set rc [again $lines]
            set rep [list [seenp] [bit 65536] [bit 2048]]
            esc ; esc
            check "$tag a wire drawn, Shift-P, $n click(s), $how: the log holds NO `xschem polygon` line and ONE comment that says the polygon was given up; the lines given again through the replay door end as the session did: the same sheet, no polygon, and the Polygon command NOT waiting (all the lines: $all)" \
                [list [llength [lsearch -all -glob $all {xschem polygon*}]] [llength [lsearch -all -glob $all {# polygon given up*}]] $rc [expr {$rep eq $sess}] [lindex $sess 1] [lindex $rep 1]] {0 1 1 1 0 0}
            xschem unselect_all ; xschem set_modify 0
        }
        # a log written before this issue holds `xschem polygon 300 300`: it reads as it did
        begin_case
        set rc [again [list {xschem wire 2000 2000 2100 2000} {xschem polygon 300 300}]]
        set rep [list [npoly] [bit 65536] [expr {([xschem get ui_state2] & 32) != 0}]]
        esc ; esc
        check "L3 (as before) the line of an older log, `xschem polygon 300 300`, given again: it stores nothing and leaves the Polygon command waiting for a click, as it did (the dispatcher takes fewer than three points as the bare command)" \
            [list $rc $rep] {1 {0 1 1}}
        xschem unselect_all ; xschem set_modify 0
        # a log written before this issue holds the line of two clicks and Return: it reads
        # as it did (the dispatcher's coordinate form stores what it is given)
        begin_case
        set rc [again [list {xschem polygon 300 300 400 400 300 300}]]
        set rep [list [npoly] [bit 65536] [xschem get modified]]
        esc ; esc
        check "L6 (as before) the line of an older log, `xschem polygon 300 300 400 400 300 300` (two clicks and Return, as that key stored it), given again: it stores the polygon as it did, and no command waits" \
            [list $rc $rep] {1 {1 0 1}}
        xschem unselect_all ; xschem set_modify 0
        rename again {} ; rename logged_edit {} ; rename gained_all {}
    }
}

door_lib_end
finish
