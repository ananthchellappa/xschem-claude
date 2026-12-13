# test_wire_end_click_selects_its_wire_2237.tcl -- issue 2237: a click or a drag on the end of
# a wire leaves THAT wire selected, and the Delete key after it deletes that wire and no other
# (doc/claude/issues/2237-*.md). Before, the wire that came to stand under the worked wire's
# old number was marked: end_shape_point_edit() (callback.c) read the number before
# move_objects(END) and used it after, and the END stores the wire anew at the end of the list.
# The mark was not shown and the Delete key right after the gesture did nothing; the mark came
# alive at the next command that reads the selection, and the Delete key after THAT deleted
# the other wire.
#
#   F*  the bench: eight wires in the order of the file, three lines, rectangles, polygons and
#       arcs, one resistor; a plain click on the middle of a wire (the control)
#   C*  the click (press and release, no motion) on a free end: first, middle and last wire of
#       the list, both ends; the ends of a wire that stands upright
#   D*  the drag of a free end: longer, shorter, off the wire's line, out and back, onto the end
#       of a wire in line (the two become one), onto the middle of a wire across (that one is
#       broken), onto a pin, onto the wire's own other end (the wire goes); off the line with
#       another wire's end on the new piece (that piece is broken there), with a pin on the
#       new piece (split there: the half at the released end alone), onto the end of a wire
#       in line with the new piece (joined; what `u` then leaves selected is pinned); the
#       grab turned or flipped with the keys of a move before the release
#   M*  the pointer moved after the click, before the key
#   K*  as typed: three wires drawn with the key `w`, the click or the drag, the Delete key
#   U*  an edit, then the gesture, then `u`, and `u` again: a click that moves nothing makes no
#       step (the edit is what `u` takes back) and leaves the list, the ids and the undo
#       position as they were; a drag is one step; the redo after a drag was taken back
#   Y*  WHAT is selected after `u` and after the redo, and what the Delete key right after
#       deletes: the touched wire or nothing, never another object (eight wires, the worked one
#       not the last; a click on each end, the end dragged longer and shorter; the user's
#       settings, those with the crosshair, the stock ones; the undo on the disk and in memory)
#   V*  in TWO processes, with the session log: the session here, its lines given again in a
#       fresh xschem on the bench as saved; both end alike (a click on a wire's end, and on a
#       point of a line, a rectangle, a polygon, an arc)
#   P*  the window after the click: the wire is DRAWN selected, and so is another shape whose
#       point was clicked (a display)
#   T*  the wire selected first, then its end pressed (the two-step; also with fluid editing
#       off); something else selected before the press
#   S*  the stock settings (as the session starts), there also with a second wire lying over
#       the end that is dragged (a display); X*  the crosshair that stands for the pointer
#   H*  one level down; W*  a second tab; R*  a read-only sheet; N*  fluid editing off
#   L*  the other shapes: a line, a rectangle, a polygon, an arc; a line dragged to no length
#       and a rectangle dragged to no width were the same fault; a click that moves nothing
#       on the end of a line, a corner or a side of a rectangle, a point of a polygon or the
#       end of an arc is no edit either (no undo step, the same record), and a drag of the
#       same point after it is one step
#   G*  with the session log: the lines of the click given again end as the session did; the
#       drag's line is a comment and its replay moves nothing (older, issue 0005; pinned)
#
# Every row reads what the designer's NEXT action does: the Delete key, or `u` and the Delete
# key after it. Each next
# action has a staging of its own, and the Delete key is pressed with NOTHING between the
# gesture (or the `u`) and the key: `xschem selection` makes the list of selected objects anew,
# so a row that reads it first repairs the state the key meets (it hid that the key did
# nothing). What the key deleted is read from what is left. What `xschem selection` names is
# a staging of its own.
# Rows G read the session log: they run with --logdir (run_suites.sh --logdir, and the display
# lane of the full regression).
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R13-WE-fix.md.

source [file join [file dirname [info script]] scratch.tcl]
set suite_name wire_end_click_2237
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]

# what the session starts with, before any row sets a switch: the stock settings
set SWITCHES {cadence_compat fluid_editing orthogonal_wiring autotrim_wires fluid_enforce_invariants
              intuitive_interface persistent_command enable_stretch infix_interface escape_deselects
              draw_crosshair en_pin_select snap_cursor crosshair_size snap_cursor_size
              use_cursor_for_selection}
foreach v $SWITCHES { if {[info exists ::$v]} { set STOCK($v) [set ::$v] } }

# The window's own size, before the first sheet: the clicks below are worked out from the zoom
# that zoom_full gives, and a test home that other suites used hands on the last window's size.
if {$GUI} {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}

set A0 {-900 600 -700 600} ; set A1 {-900 620 -700 620} ; set A2 {-900 640 -700 640}
set Q  {-600 640 -500 640} ; set V  {-400 500 -400 800}
set A3 {-900 660 -700 660} ; set A4 {-900 680 -700 680} ; set A5 {-900 700 -700 700}
set B [list $A0 $A1 $A2 $Q $V $A3 $A4 $A5]
set SHAPES {l0 l1 l2 b0 b1 b2 p0 p1 p2 a0 a1 a2}
set body "$head
N $A0 {}
N $A1 {}
N $A2 {}
N $Q {}
N $V {}
N $A3 {}
N $A4 {}
N $A5 {}
L 4 -300 500 -100 500 {tag=l0}
L 4 -300 520 -100 520 {tag=l1}
L 4 -300 540 -100 540 {tag=l2}
B 4 -300 600 -200 650 {tag=b0}
B 4 -300 700 -200 750 {tag=b1}
B 4 -300 800 -200 850 {tag=b2}
P 4 3 0 500 100 500 50 560 {tag=p0}
P 4 3 0 600 100 600 50 660 {tag=p1}
P 4 3 0 700 100 700 50 760 {tag=p2}
A 4 250 550 40 0 90 {tag=a0}
A 4 250 650 40 0 90 {tag=a1}
A 4 250 750 40 0 90 {tag=a2}
C {devices/res} -600 710 0 0 {name=R1 value=1k}
C {colib/blk.sym} 500 950 0 0 {name=x1}"
set WE  [file join $scratch we.sch]
set WE2 [file join $scratch we2.sch]
set WE3 [file join $scratch we3.sch]
wfile $WE $body
wfile $WE2 $body
# three wires with free ends, the worked one first; a row adds a resistor to it
set P0 {-900 600 -700 600} ; set P1 {-900 900 -700 900} ; set P2 {-900 920 -700 920}
set body3 "$head\nN $P0 {}\nN $P1 {}\nN $P2 {}"

# the settings of the user's form; the same with the crosshair that stands for the pointer; the
# stock ones
proc us {} {
    user_settings ; set ::escape_deselects 0 ; set ::draw_crosshair 0
    foreach v {snap_cursor crosshair_size snap_cursor_size use_cursor_for_selection} { catch {set ::$v $::STOCK($v)} }
}
# the four settings of the user's start that make the crosshair stand for the pointer
# (src/cadence_style_rc)
proc xhair {} { us ; set ::draw_crosshair 1 ; set ::crosshair_size 2 ; set ::snap_cursor 1 ; set ::snap_cursor_size 4 ; set ::use_cursor_for_selection 1 }
proc stock {} { foreach {v x} [array get ::STOCK] { set ::$v $x } ; set ::autosave_backup 1 }
# the bench as saved, nothing in hand, nothing selected, nothing beside it
proc bench {{how us} {file {}}} {
    set guard 0
    while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back 0 }
    catch {xschem abort_operation}
    xschem set readonly 0
    xschem set_modify 0
    foreach p [beside] { file delete -force [file join $::scratch $p] }
    xschem clear force
    xschem load [expr {$file eq {} ? $::WE : $file}]
    xschem unselect_all
    $how
    xschem zoom_full ; update idletasks
}
proc norm {c} {
    lassign $c x1 y1 x2 y2
    foreach v {x1 y1 x2 y2} { set $v [format %g [set $v]] }
    if {$x1 < $x2 || ($x1 == $x2 && $y1 <= $y2)} { list $x1 $y1 $x2 $y2 } else { list $x2 $y2 $x1 $y1 }
}
# the wires in the order of the list; the same as a set
proc wl {} { set o {} ; for {set i 0} {$i < [xschem get wires]} {incr i} { lappend o [norm [lrange [xschem wire_coord $i] 0 3]] } ; return $o }
proc wset {} { lsort [wl] }
proc minus {l args} { set o {} ; foreach w $l { if {[lsearch -exact $args $w] < 0} { lappend o $w } } ; return $o }
# the lines, rectangles, polygons and arcs of layer 4 by the tag the bench gave each, and the devices
proc tags {} {
    set o {}
    foreach {k g} {line lines rect rects poly polygons arc arcs} {
        set n [xschem get $g 4]
        for {set i 0} {$i < $n} {incr i} { lappend o [xschem getprop $k 4 $i tag] }
    }
    return $o
}
proc rest {} { list [tags] [xschem get instances] }
# the WHOLE selection as `xschem selection` names it, by what a designer sees; an entry that
# names no object of the sheet reads NOTHERE
proc selw {} {
    set o {}
    foreach r [xschem selection] {
        lassign $r t n c
        switch -- $t {
            wire     { lappend o [expr {$n >= 0 && $n < [xschem get wires] ? [list wire [norm [lrange [xschem wire_coord $n] 0 3]]] : {NOTHERE}}] }
            instance { lappend o [expr {$n >= 0 && $n < [xschem get instances] ? [list inst [xschem getprop instance $n name]] : {NOTHERE}}] }
            line - rect - poly - arc {
                set g [dict get {line lines rect rects poly polygons arc arcs} $t]
                lappend o [expr {$n >= 0 && $n < [xschem get $g $c] ? [list $t [xschem getprop $t $c $n tag]] : {NOTHERE}}]
            }
            default  { lappend o [list $t $n $c] }
        }
    }
    lsort $o
}
proc del {} { key 65535 }
# `midkey` {keysym state}: a key pressed half way, the button still held (the keys of a move)
proc dragto {x y x2 y2 {midkey {}}} {
    hover $x $y ; lassign [scr $x $y] sx sy ; xschem callback .drw 4 $sx $sy 0 1 0 0
    for {set i 1} {$i <= 6} {incr i} {
        lassign [scr [expr {$x + ($x2 - $x) * $i / 6.0}] [expr {$y + ($y2 - $y) * $i / 6.0}]] px py
        set ::LAST [list $px $py] ; xschem callback .drw 6 $px $py 0 0 0 256
        if {$i == 3 && $midkey ne {}} { lassign $midkey kk ks ; xschem callback .drw 2 $px $py $kk 0 0 [expr {$ks | 256}] }
    }
    xschem callback .drw 5 $px $py 0 1 0 256 ; update idletasks
}
# out to (x2,y2) and back to the start, the button held all the way
proc outback {x y x2 y2} {
    hover $x $y ; lassign [scr $x $y] sx sy ; xschem callback .drw 4 $sx $sy 0 1 0 0
    foreach f {0.5 1.0 0.5 0.0} {
        lassign [scr [expr {$x + ($x2 - $x) * $f}] [expr {$y + ($y2 - $y) * $f}]] px py
        set ::LAST [list $px $py] ; xschem callback .drw 6 $px $py 0 0 0 256
    }
    xschem callback .drw 5 $px $py 0 1 0 256 ; update idletasks
}
# a press or a drag that begins dx,dy PIXELS beside the sheet point (the corner zone of a
# rectangle lies inside it: a pixel that rounds to the outside is a press on the body; a
# pixel that rounds to below an arc's start is outside its angles and takes nothing)
proc pxdrag {x y dx dy x2 y2} {
    lassign [scr $x $y] sx sy ; incr sx $dx ; incr sy $dy ; set ::LAST [list $sx $sy]
    xschem callback .drw 6 $sx $sy 0 0 0 0 ; xschem callback .drw 4 $sx $sy 0 1 0 0
    if {$x2 ne {}} {
        for {set i 1} {$i <= 6} {incr i} {
            lassign [scr [expr {$x + ($x2 - $x) * $i / 6.0}] [expr {$y + ($y2 - $y) * $i / 6.0}]] px py
            incr px $dx ; incr py $dy
            set ::LAST [list $px $py] ; xschem callback .drw 6 $px $py 0 0 0 256
        }
        set sx $px ; set sy $py
    }
    xschem callback .drw 5 $sx $sy 0 1 0 256 ; update idletasks
}
# a Shift click: one more object into the selection
proc shiftclick {x y} {
    lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 6 $sx $sy 0 0 0 1 ; xschem callback .drw 4 $sx $sy 0 1 0 1
    xschem callback .drw 5 $sx $sy 0 1 0 257 ; update idletasks
}
# where the undo list stands (the window's own mark of its sheet), and every wire's id in the
# order of the list
proc undo_at {} { lindex [xschem get edit_marks] 0 2 3 }
proc ids {} { set o {} ; for {set i 0} {$i < [xschem get wires]} {incr i} { lappend o [xschem wire_id $i] } ; return $o }
# nothing in hand, no command resting: the state every row starts from
proc calm {} { catch {xschem abort_operation} ; esc ; esc ; catch {xschem abort_operation} }

# One wire case, the gesture on the bench as saved, four times:
#   the Delete key right after it, nothing between (the wires, and everything else of the sheet);
#   what `xschem selection` names after it and the wires then, and the Delete key after that;
#   `u` after it and the Delete key right after the `u`, nothing between: what is left;
#   `u` after it: the sheet as saved and WHAT is selected then: the touched wire or nothing,
#   never another object.
# `wd`: the wires after the Delete key where they are not "the wires after the gesture less
# the selected one" (the Delete joins what the gesture broke).
# `su`: what is selected after the `u`. Nothing after a drag (the `u` takes the drag back, and
# the wire it stored is not on the sheet any more); `same` after a click, which made no step:
# the `u` has nothing to take back and the clicked wire stays selected.
proc wcase {id text how gesture sel wg {wd {}} {su {}}} {
    bench $how ; uplevel #0 $gesture
    del ; set w2 [wset] ; set r2 [rest]
    calm
    bench $how ; uplevel #0 $gesture
    set s1 [selw] ; set w1 [wset]
    del ; set w2b [wset]
    calm
    bench $how ; uplevel #0 $gesture ; ukey
    del ; set w3d [wset]
    calm
    bench $how ; uplevel #0 $gesture ; ukey
    set w3 [wset] ; set s3 [selw]
    calm
    if {$wd eq {}} { set wd $wg ; foreach s $sel { set wd [minus $wd [lindex $s 1]] } }
    if {$su eq {same}} { set su $sel }
    set wu $::B ; foreach s $su { set wu [minus $wu [lindex $s 1]] }
    check "$id $text; after `u` the sheet is as saved, [expr {$su eq {} ? {nothing is selected and the Delete key deletes nothing} : {the same wire is the one selected and the Delete key deletes it and no other}}]" \
        [list $w2 $r2 $s1 $w1 $w2b $w3 $s3 $w3d] \
        [list [lsort $wd] [list $::SHAPES 2] $sel [lsort $wg] [lsort $wd] [lsort $::B] $su [lsort $wu]]
}
# One case of another shape: the Delete key right after the gesture (the shapes left by their
# tags, the wires as saved); and, staged again, what `xschem selection` names after the
# gesture and the Delete key after that
proc scase {id text gesture sel left} {
    bench ; uplevel #0 $gesture
    del ; set t2 [tags] ; set w2 [wl]
    calm
    bench ; uplevel #0 $gesture
    set s1 [selw] ; del ; set t2b [tags]
    calm
    check "$id $text" [list $t2 $w2 $s1 $t2b] [list $left $::B $sel $left]
}

set tabs0 0 ; catch {set tabs0 $::tabbed_interface}

group F {
    bench
    check "WE2237-F1 the bench as loaded: eight wires in the order of the file, the twelve shapes of layer 4 by their tags, two devices, nothing selected" \
        [list [wl] [tags] [xschem get instances] [selw]] [list $B $SHAPES 2 {}]
    clickat -800 620
    set s1 [selw] ; set w1 [wl]
    del
    check "WE2237-F2 the control: a click on the MIDDLE of the second wire selects it, the list keeps its order, and the Delete key deletes it and no other" \
        [list $s1 $w1 [wl]] [list [list [list wire $A1]] $B [minus $B $A1]]
    calm
}

group C {
    foreach {cid cwhich cx cy cw} [list \
        C1 {the left end of the FIRST wire of the list}  -900 600 $A0 \
        C2 {the right end of the FIRST wire of the list} -700 600 $A0 \
        C3 {the left end of a wire in the MIDDLE of the list}  -900 640 $A2 \
        C4 {the right end of a wire in the MIDDLE of the list} -700 640 $A2 \
        C5 {the left end of the LAST wire of the list}   -900 700 $A5 \
        C6 {the right end of the LAST wire of the list}  -700 700 $A5 \
        C7 {the upper end of the wire that stands upright} -400 500 $V \
        C8 {the lower end of the wire that stands upright} -400 800 $V] {
        wcase WE2237-$cid "a click (press and release, no motion) on $cwhich, a free end: that wire is the one selected, the Delete key deletes it and no other" \
            us [list clickat $cx $cy] [list [list wire $cw]] $B {} same
    }
}

group D {
    wcase WE2237-D1 "the left end of the FIRST wire dragged 40 to the left (longer): the wire that was dragged is selected, at its new length; Delete deletes it and no other; `u` gives the sheet back" \
        us {dragto -900 600 -940 600} {{wire {-940 600 -700 600}}} [linsert [minus $B $A0] 0 {-940 600 -700 600}]
    wcase WE2237-D2 "the right end of a wire in the MIDDLE of the list dragged 40 to the right (longer): the same" \
        us {dragto -700 640 -660 640} {{wire {-900 640 -660 640}}} [linsert [minus $B $A2] 0 {-900 640 -660 640}]
    wcase WE2237-D3 "the left end of the LAST wire dragged 40 to the left: the same (this one was right before)" \
        us {dragto -900 700 -940 700} {{wire {-940 700 -700 700}}} [linsert [minus $B $A5] 0 {-940 700 -700 700}]
    wcase WE2237-D4 "the right end of the second wire dragged 60 to the left (shorter): the shortened wire is selected and deleted" \
        us {dragto -700 620 -760 620} {{wire {-900 620 -760 620}}} [linsert [minus $B $A1] 0 {-900 620 -760 620}]
    wcase WE2237-D5 "the right end of the sixth wire dragged off its line, to -680 680: the wire is laid as two pieces, and the piece that holds the released end is the one selected (as before the cure) and deleted" \
        us {dragto -700 660 -680 680} {{wire {-680 660 -680 680}}} [linsert [minus $B $A3] 0 {-900 660 -680 660} {-680 660 -680 680}] \
        {} [list [list wire $A3]]
    wcase WE2237-D6 "the right end of the second wire dragged 40 out and back to where it began, then released: nothing moved, and that wire is the one selected and deleted" \
        us {outback -700 620 -660 620} [list [list wire $A1]] $B {} same
    wcase WE2237-D7 "the right end of the third wire dragged onto the end of the wire in line with it: the two are one wire, which holds the released end and is the one selected and deleted" \
        us {dragto -700 640 -600 640} {{wire {-900 640 -500 640}}} [linsert [minus $B $A2 $Q] 0 {-900 640 -500 640}]
    wcase WE2237-D8 "the right end of the fourth wire dragged onto the MIDDLE of the wire across: that wire is broken in two there, and the dragged wire is the one selected and deleted (not a piece of the wire across)" \
        us {dragto -500 640 -400 640} {{wire {-600 640 -400 640}}} [linsert [minus $B $Q $V] 0 {-600 640 -400 640} {-400 500 -400 640} {-400 640 -400 800}] \
        [minus $B $Q]
    wcase WE2237-D9 "the right end of the seventh wire dragged onto the upper pin of R1: the dragged wire is the one selected and deleted, R1 stays" \
        us {dragto -700 680 -600 680} {{wire {-900 680 -600 680}}} [linsert [minus $B $A4] 0 {-900 680 -600 680}]
    wcase WE2237-D10 "the right end of the second wire dragged onto its own left end: the wire is gone, NOTHING is selected, and the Delete key deletes nothing more (it deleted the next wire of the list)" \
        us {dragto -700 620 -900 620} {} [minus $B $A1]
    wcase WE2237-D11 "the lower end of the wire that stands upright dragged 40 down (longer): the lengthened wire is selected and deleted" \
        us {dragto -400 800 -400 840} {{wire {-400 500 -400 840}}} [linsert [minus $B $V] 0 {-400 500 -400 840}]
    # one more wire, whose left end lies where the new upright piece will pass
    bench
    xschem wire -600 620 -550 620 ; xschem unselect_all
    dragto -700 640 -600 600
    set s1 [selw] ; set w1 [wset]
    del ; set w2 [wset]
    calm
    set d12 [linsert [minus $B $A2] 0 {-900 640 -600 640} {-600 620 -600 640} {-600 620 -550 620}]
    check "WE2237-D12 the right end of the third wire dragged off its line, up to -600 600, where the new upright piece passes the end of another wire and is broken there: the piece that holds the released end is the one selected, alone, and the one deleted" \
        [list $s1 $w1 $w2] [list {{wire {-600 600 -600 620}}} [lsort [linsert $d12 0 {-600 600 -600 620}]] [lsort $d12]]
    # a resistor whose pin lies where the new upright piece will pass: the piece is split at
    # the pin, and both halves were handed the mark of the grabbed end
    foreach {pid pwhere ry py phalf pcorner} {
        D13 up   610 560 {-600 560 -600 580} {-600 580 -600 600}
        D14 down 650 640 {-600 620 -600 640} {-600 600 -600 620}} {
        wfile $WE3 "$body3\nC {devices/res} -600 $ry 0 0 {name=R1 value=1k}"
        bench us $WE3
        dragto -700 600 -600 $py
        set s1 [selw] ; set w1 [wset]
        calm
        bench us $WE3
        dragto -700 600 -600 $py ; del
        set w2 [wset]
        calm
        set laid [list {-900 600 -600 600} $pcorner $phalf $P1 $P2]
        check "WE2237-$pid the right end of the first wire dragged off its line, $pwhere to -600 $py, where the new upright piece passes a pin of a resistor and is split there: the half that holds the released end is the one selected, ALONE and whole (the other half was partly marked too), and the Delete key right after deletes it and no other" \
            [list $s1 $w1 $w2] [list [list [list wire $phalf]] [lsort $laid] [lsort [minus $laid $phalf]]]
    }
    # a drag that JOINS: off the line onto the lower end of an upright wire, so that the new
    # upright piece is in line with that wire and the two become one
    set O {-660 500 -660 560} ; set OJ {-660 500 -660 600} ; set TJ {-900 600 -660 600}
    wfile $WE3 "$body3\nN $O {}"
    bench us $WE3
    dragto -700 600 -660 560
    set s1 [selw] ; set w1 [wset]
    ukey ; set w2 [wset] ; set s2 [selw]
    calm
    bench us $WE3
    dragto -700 600 -660 560 ; ukey ; del
    set w3 [wset]
    calm
    check "WE2237-D19 A LIMIT, NOT A WISH, PINNED AS MEASURED (the issue file's Limits): the right end of the first wire dragged off its line onto the lower end of an upright wire, the new piece in line with it: the two are ONE wire, which holds the released end and is the one selected; after `u` the sheet is as saved and the OTHER wire, the one it was joined with, as it was before, is the one selected (the joined wire was that wire's record, and `u` keeps a selected record selected), and the Delete key right after the `u` deletes that other wire; the wire that was grabbed stays" \
        [list $s1 $w1 $w2 $s2 $w3] [list [list [list wire $OJ]] [lsort [list $TJ $OJ $P1 $P2]] [lsort [list $P0 $O $P1 $P2]] [list [list wire $O]] [lsort [list $P0 $P1 $P2]]]
    # a grabbed end turned or flipped with the keys of a move before the release
    wfile $WE3 $body3
    set PB [list $P0 $P1 $P2]
    foreach {kid kname kk} {D15 Shift-R {82 1} D16 Shift-F {70 1} D17 Alt-F {102 8} D18 Alt-R {114 8}} {
        bench us $WE3
        dragto -700 600 -660 600 $kk
        set w1 [wl] ; set made [minus $w1 {*}$PB]
        set s1 [selw]
        calm
        bench us $WE3
        dragto -700 600 -660 600 $kk ; del
        set w2 [wl]
        calm
        set other 0 ; foreach e $s1 { if {[lindex $e 0] ne {wire} || [lsearch -exact $made [lindex $e 1]] < 0} { incr other } }
        set gother 0 ; foreach g [minus $w1 {*}$w2] { if {[lsearch -exact $made $g] < 0} { incr gother } }
        check "WE2237-$kid the right end of the first of three wires grabbed and dragged, $kname pressed with the button held, the button released: the wire is laid as the key turns it, and nothing or the touched wire is selected, never another object: the Delete key right after deletes nothing or a piece of the touched wire, never another wire (selected objects that are not of the touched wire; deleted wires that are not of it; the gesture laid the touched wire anew; the other two wires are there after the gesture and after the key)" \
            [list $other $gother [expr {[llength $made] > 0}] [llength [minus [list $P1 $P2] {*}$w1]] [llength [minus [list $P1 $P2] {*}$w2]]] {0 0 1 0 0}
    }
}

group M {
    wcase WE2237-M1 "a click on the left end of the first wire, then the pointer moved off it to an empty place: that wire is the one selected, and the Delete key deletes it and no other" \
        us {clickat -900 600 ; hover -800 560} [list [list wire $A0]] $B {} same
    wcase WE2237-M2 "a click on the left end of the first wire, then the pointer moved onto the middle of the third wire: the first wire is the one selected, and the Delete key deletes it, not the wire under the pointer" \
        us {clickat -900 600 ; hover -800 640} [list [list wire $A0]] $B {} same
}

# as the designer types it: the key `w`, a click where the wire begins, a click where it
# ends, Escape
proc typed_wire {x1 y x2} { key 119 ; hover $x1 $y ; clickat $x1 $y ; hover $x2 $y ; clickat $x2 $y ; esc ; esc }
group K {
    set K1 {350 520 500 520} ; set K2 {350 540 500 540} ; set K3 {350 560 500 560}
    bench
    foreach ky {520 540 560} { typed_wire 350 $ky 500 }
    set w0 [wl]
    clickat 350 520 ; del
    set w1 [wset]
    calm
    bench
    foreach ky {520 540 560} { typed_wire 350 $ky 500 }
    dragto 500 520 540 520 ; del
    set w2 [wset]
    calm
    check "WE2237-K1 as typed, in the user's form: three wires drawn with the key `w` (two clicks and Escape each), a click on the free left end of the first of the three, the Delete key: that wire is deleted and no other; drawn again, the right end of the first of the three dragged 40 to the right, the Delete key: the same" \
        [list $w0 $w1 $w2] [list [concat $B [list $K1 $K2 $K3]] [lsort [concat $B [list $K2 $K3]]] [lsort [concat $B [list $K2 $K3]]]]
}

group U {
    bench
    clickat -800 700 ; del
    set w0 [wset]
    clickat -900 600
    ukey ; set w1 [wset]
    ukey ; set w2 [wset]
    calm
    check "WE2237-U1 the last wire deleted (a click on its middle, the Delete key), then a click on the left end of the first wire, then `u`: the click moved nothing and made no step, so this `u` takes the DELETE back (the last wire is on the sheet again); `u` again changes nothing" \
        [list $w0 $w1 $w2] [list [lsort [minus $B $A5]] [lsort $B] [lsort $B]]
    bench
    clickat -800 700 ; del
    dragto -900 600 -940 600
    set w0 [wset]
    ukey ; set w1 [wset]
    ukey ; set w2 [wset]
    calm
    check "WE2237-U2 the last wire deleted, then the left end of the first wire dragged 40 to the left, then `u`: the first wire has its length again and the last wire is still gone; `u` again: the sheet as saved" \
        [list $w0 $w1 $w2] [list [lsort [linsert [minus $B $A0 $A5] 0 {-940 600 -700 600}]] [lsort [minus $B $A5]] [lsort $B]]
    bench
    clickat -800 700 ; del
    set w0 [wl] ; set i0 [ids] ; set u0 [undo_at]
    clickat -900 600
    set got [list [wl] [expr {[ids] eq $i0}] [expr {[undo_at] == $u0}] [selw]]
    ukey ; lappend got [selw]
    calm
    bench
    clickat -800 700 ; del ; clickat -900 600 ; ukey ; del
    lappend got [wset]
    calm
    check "WE2237-U3 the last wire deleted, then a click on the left end of the first wire: the click is no edit: the wire list keeps its order, every wire its id and the undo list its position, and the clicked wire is the one selected; after `u` (the delete is taken back) it is still the one selected, and the Delete key right after deletes it and no other" \
        $got [list [minus $B $A5] 1 1 [list [list wire $A0]] [list [list wire $A0]] [lsort [minus $B $A0]]]
    bench
    clickat -800 700 ; del
    set i0 [ids] ; set u0 [undo_at]
    press -900 600 ; key 65307 256 ; release -900 600
    set got [list [wl] [expr {[ids] eq $i0}] [expr {[undo_at] == $u0}]]
    ukey ; lappend got [wset]
    calm
    check "WE2237-U4 the last wire deleted, then the left end of the first wire pressed, Escape with the button held, the button released: the grab was given up and the release stores nothing: the list keeps its order, every wire its id and the undo list its position; `u` takes the delete back" \
        $got [list [minus $B $A5] 1 1 [lsort $B]]
    bench
    dragto -700 640 -660 640 ; ukey
    clickat -800 640
    set s0 [selw]
    Ukey ; set s1 [selw] ; set w1 [wset]
    calm
    bench
    dragto -700 640 -660 640 ; ukey ; clickat -800 640 ; Ukey ; del
    set w2 [wset]
    calm
    set wnow [lsort [linsert [minus $B $A2] 0 {-900 640 -660 640}]]
    check "WE2237-U5 the right end of the third wire dragged 40 longer, `u`, the wire (as saved again) selected by a click on its middle, then the redo (Shift-U): the dragged wire is back and NOTHING is selected (the record that was selected is not on the sheet any more), not the wire that stands at its place in the list; the Delete key right after deletes nothing" \
        [list $s0 $s1 $w1 $w2] [list [list [list wire $A2]] {} $wnow $wnow]
}

# the undo on the disk or in memory, for the next sheet
proc undo_kind {k} { catch {xschem undo_type $k} ; set ::undo_type $k }
set undo0 disk ; catch {set undo0 $::undo_type}
group Y {
    set yn 0
    foreach ut {disk memory} {
        foreach {how hname} {us {the user's settings} xhair {the user's settings with the crosshair that stands for the pointer} stock {the stock settings}} {
            foreach {gname g moved now} [list \
                {a click on its left end}          {clickat -900 640}         0 $A2 \
                {a click on its right end}         {clickat -700 640}         0 $A2 \
                {its right end dragged 40 longer}  {dragto -700 640 -660 640} 1 {-900 640 -660 640} \
                {its right end dragged 60 shorter} {dragto -700 640 -760 640} 1 {-900 640 -760 640}] {
                incr yn
                bench $how ; undo_kind $ut
                uplevel #0 $g ; ukey
                del ; set du [wset]
                calm
                bench $how ; undo_kind $ut
                uplevel #0 $g ; ukey
                set wu [wset] ; set su [selw]
                calm
                bench $how ; undo_kind $ut
                uplevel #0 $g ; ukey ; Ukey
                del ; set dr [wset]
                calm
                bench $how ; undo_kind $ut
                uplevel #0 $g ; ukey ; Ukey
                set wr [wset] ; set sr [selw]
                calm
                if {$moved} {
                    set wnow [lsort [linsert [minus $B $A2] 0 $now]]
                    set exp [list [lsort $B] {} [lsort $B] $wnow {} $wnow]
                    set what "the `u` takes the drag back and NOTHING is selected (the wire the drag stored is not on the sheet any more), so the Delete key right after deletes nothing; after `u` and the redo (Shift-U) the dragged wire is back, nothing is selected and the Delete key deletes nothing"
                } else {
                    set exp [list [lsort $B] [list [list wire $A2]] [lsort [minus $B $A2]] [lsort $B] [list [list wire $A2]] [lsort [minus $B $A2]]]
                    set what "the click made no step, so `u` has nothing to take back: the clicked wire stays the one selected and the Delete key right after deletes it and no other; the same after `u` and the redo (Shift-U)"
                }
                check "WE2237-Y$yn eight wires, the third of the list worked, $hname, the undo [expr {$ut eq {disk} ? {on the disk} : {in memory}}]: $gname, then `u`: $what" \
                    [list $wu $su $du $wr $sr $dr] $exp
            }
        }
    }
    undo_kind $undo0
    us
}

if {!$GUI} {
    puts "skip: WE2237-P1 WE2237-P2 WE2237-P3 WE2237-P4 -- the pixels of the window need a display; the rows run on the display arm"
} else {
    group P {
        proc snapw {slot} { update ; after 40 ; update ; xschem window_snapshot take $slot }
        proc ndiff {a b} { lindex [xschem window_snapshot diff $a $b] 0 }
        # nothing selected; the control: a click on the wire's middle, and a fresh redraw of it
        bench ; hover -800 560 ; snapw 0
        clickat -800 600 ; hover -800 560 ; xschem redraw ; snapw 1
        calm
        # the click on its end: the window as the click leaves it, and a fresh redraw of it
        bench ; clickat -900 600 ; hover -800 560 ; snapw 2
        xschem redraw ; snapw 3
        calm
        check "WE2237-P1 the window after a click on the left end of the first wire, the pointer moved off it: the wire is DRAWN selected: the picture is the one a fresh redraw gives (no pixel differs), that redraw is the picture of the same wire selected by a click on its middle (no pixel differs), and that is not the picture with nothing selected" \
            [list [ndiff 2 3] [ndiff 1 3] [expr {[ndiff 0 1] > 0}]] {0 0 1}
        # a drag off the wire's line (the piece that holds the released end keeps its record)
        bench ; dragto -700 660 -680 680 ; hover -800 560 ; snapw 4
        xschem redraw ; snapw 5
        calm
        check "WE2237-P2 the window after the right end of the sixth wire is dragged off its line, the pointer moved off it: the picture is the one a fresh redraw gives (no pixel differs)" \
            [ndiff 4 5] 0
        wfile $WE3 "$body3\nC {devices/res} -600 610 0 0 {name=R1 value=1k}"
        bench us $WE3 ; dragto -700 600 -600 560 ; hover -800 760 ; snapw 4
        xschem redraw ; snapw 5
        calm
        check "WE2237-P3 the window after the right end of a wire is dragged off its line over a pin of a resistor (row D13), the pointer moved off it: the picture is the one a fresh redraw gives (no pixel differs: the half that lost its mark is not drawn selected)" \
            [ndiff 4 5] 0
        # a click that moves nothing on a point of another shape: the move is given up and
        # no END runs; what the window shows after it is what it showed before the issue
        set got {}
        foreach g {{clickat -300 500} {pxdrag -300 600 2 2 {} {}} {clickat -250 600} {clickat 0 500} {pxdrag 290 550 0 -2 {} {}}} {
            bench ; hover -800 560 ; snapw 0
            uplevel #0 $g ; hover -800 560 ; snapw 1
            xschem redraw ; snapw 2
            calm
            lappend got [ndiff 1 2] [expr {[ndiff 0 1] > 0}]
        }
        check "WE2237-P4 the window after a click that moves nothing on the end of a line, the corner of a rectangle, a side of a rectangle, a point of a polygon, the end of an arc, the pointer moved off it: each shape is DRAWN selected: the picture is the one a fresh redraw gives (no pixel differs) and it is not the picture of before the click (for each of the five: pixels that differ from a fresh redraw; the click changed the picture)" \
            $got {0 1 0 1 0 1 0 1 0 1}
        catch {xschem window_snapshot free}
    }
}

group T {
    wcase WE2237-T1 "the two-step: a click on the middle of the third wire (it is selected), then a click on its left end: it stays the one selected and Delete deletes it" \
        us {clickat -800 640 ; clickat -900 640} [list [list wire $A2]] $B {} same
    wcase WE2237-T2 "the two-step with fluid editing off: the same" \
        us {set ::fluid_editing 0 ; clickat -800 640 ; clickat -900 640 ; set ::fluid_editing 1} [list [list wire $A2]] $B {} same
    wcase WE2237-T3 "the two-step, the selected wire's right end then dragged 40 to the right: the lengthened wire is the one selected and deleted" \
        us {clickat -800 640 ; dragto -700 640 -660 640} {{wire {-900 640 -660 640}}} [linsert [minus $B $A2] 0 {-900 640 -660 640}]
    wcase WE2237-T4 "R1 selected before, then a click on the left end of the first wire: the press lets R1 go, the first wire alone is selected, Delete deletes it and keeps R1" \
        us {clickat -600 710 ; clickat -900 600} [list [list wire $A0]] $B {} same
    wcase WE2237-T5 "the second and the sixth wire selected before (a click, a Shift click), then a click on the left end of the first wire: the first wire alone is selected and deleted" \
        us {clickat -800 620 ; shiftclick -800 660 ; clickat -900 600} [list [list wire $A0]] $B {} same
}

group S {
    wcase WE2237-S1 "the stock settings (as the session starts): a click on the left end of the first wire: that wire is selected and deleted" \
        stock {clickat -900 600} [list [list wire $A0]] $B {} same
    wcase WE2237-S2 "the stock settings: the right end of the third wire dragged 40 to the right: the lengthened wire is selected and deleted" \
        stock {dragto -700 640 -660 640} {{wire {-900 640 -660 640}}} [linsert [minus $B $A2] 0 {-900 640 -660 640}]
    wcase WE2237-S3 "the stock settings: the right end of the third wire dragged onto the end of the wire in line with it: the two stay two wires there, and the dragged one is selected and deleted" \
        stock {dragto -700 640 -600 640} {{wire {-900 640 -600 640}}} [linsert [minus $B $A2] 0 {-900 640 -600 640}]
    # a second wire lying over the right end of the third and on past it: with the stock
    # settings nothing joins the two, so two wires hold the place the end is released on.
    # Without a display the press on that end does not grab it: it moves the wire that lies
    # over it (measured on the cure and on the code before alike), so the row has no gesture
    # to read there.
    if {!$GUI} {
        puts "skip: WE2237-S4 -- without a display the press on the end that lies under another wire moves that other wire (the same on the code before), so the gesture of the row does not happen; the row runs on the display arm"
    } else {
        set over {-720 640 -640 640}
        bench stock
        xschem wire -720 640 -640 640 ; xschem unselect_all
        clickat -800 640 ; dragto -700 640 -680 640
        del ; set w2 [wset]
        calm
        bench stock
        xschem wire -720 640 -640 640 ; xschem unselect_all
        clickat -800 640 ; dragto -700 640 -680 640
        set s1 [selw] ; set w1 [wset]
        calm
        check "WE2237-S4 the stock settings, a wire added that lies over the right end of the third wire and on past it; the third wire selected by a click on its middle, its right end dragged 20 to the right (still under the added wire): the third wire, at its new length, is the one selected and the one the Delete key deletes, not the wire that lies over it" \
            [list $s1 $w1 $w2] [list {{wire {-900 640 -680 640}}} [lsort [linsert [minus $B $A2] 0 {-900 640 -680 640} $over]] [lsort [linsert [minus $B $A2] 0 $over]]]
    }
    wcase WE2237-X1 "the user's form with the crosshair that stands for the pointer (the four settings of the user's start): a click on the right end of the third wire: that wire is selected and deleted" \
        xhair {clickat -700 640} [list [list wire $A2]] $B {} same
    wcase WE2237-X2 "the same form: the left end of the first wire dragged 40 to the left: the lengthened wire is selected and deleted" \
        xhair {dragto -900 600 -940 600} {{wire {-940 600 -700 600}}} [linsert [minus $B $A0] 0 {-940 600 -700 600}]
    us
}

group H {
    bench
    set dn [down x1]
    set at1 [at]
    foreach hy {-100 -80 -60} { xschem wire 300 $hy 500 $hy }
    xschem zoom_full ; update idletasks
    set hw [wl]
    clickat 300 -100
    del ; set w2 [wset]
    clickat 300 -80
    set s3 [selw]
    check "WE2237-H1 one level down (in x1): three wires drawn there after the block's two, a click on the left end of the first of the three, the Delete key: that wire is deleted and no other; then a click on the left end of the second of the three: that wire is the one selected" \
        [list $at1 [llength $hw] $w2 $s3] [list {1 blk.sch} 5 [lsort [minus $hw {300 -100 500 -100}]] {{wire {300 -80 500 -80}}}]
    calm
}

# the second tab's case by itself, so that the tab is closed whatever a row of it does
proc second_tab_case {w0} {
    xschem new_schematic create {} $::WE2 ; update idletasks
    set w1 [xschem get current_win_path]
    us ; xschem zoom_full ; update idletasks
    if {[catch {expr {[xschem get zoom] + [xschem get xorigin] + [xschem get yorigin] + 0}}]} { return [list $w1 noview] }
    set f1 [list [file tail [xschem get schname]] [wl]]
    clickat -900 620
    del ; set w2 [wset]
    clickat -900 640
    set s3 [selw]
    calm
    xschem set_modify 0
    xschem new_schematic switch $w0 ; update idletasks
    list $w1 [list [expr {$w1 ne $w0}] $f1 $w2 $s3 [selw] [wl]]
}
group W {
    set ::tabbed_interface 1
    if {$GUI} { catch {setup_tabbed_interface} ; update }
    bench
    set w0 [xschem get current_win_path]
    set wrc [catch {second_tab_case $w0} wr]
    set w1 [expr {$wrc ? [xschem get current_win_path] : [lindex $wr 0]}]
    if {$w1 ne $w0} {
        catch {xschem new_schematic switch $w1}
        xschem set_modify 0
        catch {xschem new_schematic destroy $w1 {}} ; update idletasks
        catch {xschem new_schematic switch $w0} ; update idletasks
    }
    set ::tabbed_interface $tabs0
    if {$GUI} { catch {setup_tabbed_interface} ; update }
    if {!$wrc && [lindex $wr 1] eq {noview}} {
        puts "skip: WE2237-W1 -- a second tab has no view without a display (its zoom is no number, so no click can be placed); the row runs on the display arm"
    } else {
        check "WE2237-W1 a second tab on a copy of the bench: a click on the left end of its second wire, the Delete key: that wire is deleted there and no other; a click on the left end of its third wire: that wire is the one selected; the first tab's sheet and selection are untouched" \
            [expr {$wrc ? "RAISED: $wr" : [lindex $wr 1]}] \
            [list 1 [list we2.sch $B] [lsort [minus $B $A1]] [list [list wire $A2]] {} $B]
    }
}

group R {
    set box [expr {$GUI ? {answered} : {nodialog}}]
    bench
    xschem set readonly 1
    set r1 [test_dialog_answer {.__tk__messagebox.ok} { clickat -900 600 } 30000]
    set s1 [selw] ; set w1 [wl]
    set r2 [test_dialog_answer {.__tk__messagebox.ok} { del } 30000]
    check "WE2237-R1 a read-only sheet, a click on the left end of the first wire: nothing is asked, nothing moves (the list keeps its order), the clicked wire is the one selected; the Delete key is refused (the box `Read-only view` on a display, answered) and deletes nothing" \
        [list [lindex $r1 0] $s1 $w1 [lindex $r2 0] [wl] [rest]] [list nodialog [list [list wire $A0]] $B $box $B [list $SHAPES 2]]
    calm
    bench
    xschem set readonly 1
    set r1 [test_dialog_answer {.__tk__messagebox.ok} { dragto -900 600 -940 600 } 30000]
    check "WE2237-R2 a read-only sheet, the left end of the first wire dragged: nothing is asked and nothing moves" \
        [list [lindex $r1 0] [wl] [lsearch -exact [selw] NOTHERE]] [list nodialog $B -1]
    xschem set readonly 0
    calm
}

group L {
    scase WE2237-L1 "a click on the left end of the FIRST of three lines: that line is selected and the Delete key deletes it and no other" \
        {clickat -300 500} {{line l0}} [minus $SHAPES l0]
    scase WE2237-L2 "the left end of the first line dragged 40 to the left: the same" \
        {dragto -300 500 -340 500} {{line l0}} [minus $SHAPES l0]
    scase WE2237-L3 "the left end of the first line dragged onto its own right end: the line is gone, NOTHING is selected, and Delete deletes nothing more (it deleted the second line)" \
        {dragto -300 500 -100 500} {} [minus $SHAPES l0]
    scase WE2237-L4 "a click on the upper left corner of the FIRST of three rectangles: that rectangle is selected and deleted" \
        {pxdrag -300 600 2 2 {} {}} {{rect b0}} [minus $SHAPES b0]
    scase WE2237-L5 "that corner dragged 20 up and to the left: the same" \
        {pxdrag -300 600 2 2 -320 580} {{rect b0}} [minus $SHAPES b0]
    scase WE2237-L6 "that corner dragged onto the rectangle's right side (no width left): the rectangle is gone, NOTHING is selected, and Delete deletes nothing more (it deleted the second rectangle)" \
        {pxdrag -300 600 2 2 -200 620} {} [minus $SHAPES b0]
    scase WE2237-L7 "a click on a point of the FIRST of three polygons: that polygon is selected and deleted (right before too: nothing renumbers a polygon)" \
        {clickat 0 500} {{poly p0}} [minus $SHAPES p0]
    scase WE2237-L8 "that point dragged: the same" \
        {dragto 0 500 -20 490} {{poly p0}} [minus $SHAPES p0]
    scase WE2237-L9 "a click on the end of the FIRST of three arcs: that arc is selected and deleted (right before too: nothing renumbers an arc)" \
        {pxdrag 290 550 0 -2 {} {}} {{arc a0}} [minus $SHAPES a0]
    scase WE2237-L10 "that end dragged: the same" \
        {pxdrag 290 550 0 -2 290 520} {{arc a0}} [minus $SHAPES a0]
}

# a session-stable id of the first line, rectangle, polygon or arc of layer 4
proc gid {k} { xschem ${k}_id 4 0 }
# the saved text of the layer-4 shape that carries the tag. It writes the sheet to a file of
# the scratch folder, which renames the sheet: the LAST readout of a staging.
proc shapetext {tag} {
    set f [file join $::scratch geo_2237.sch] ; file delete -force $f
    catch {xschem saveas $f schematic}
    set o {}
    catch { foreach l [split [rbin $f] \n] { if {[regexp {^[LBPA] 4 } $l] && [string match "*tag=$tag\}" $l]} { lappend o $l } } }
    file delete -force $f
    return $o
}
# One point of another shape, clicked with nothing moved (the last wire deleted first, so that
# there is an edit for `u` to take back), three stagings:
#   the click: the undo list's position, the shape's id, what is selected; then `u`: the wires,
#   what is selected;
#   the designer's NEXT action, the same point dragged: how many steps the undo list gained
#   and the shape as saved text;
#   that drag and `u`: the wires and the shape as saved text.
proc pcase {id text gesture k tag drag saved} {
    bench ; clickat -800 700 ; del
    set u0 [undo_at] ; set i0 [gid $k]
    uplevel #0 $gesture
    set got [list [expr {[undo_at] - $u0}] [expr {[gid $k] eq $i0}] [selw]]
    ukey ; lappend got [wset] [selw]
    calm
    bench ; clickat -800 700 ; del
    set u0 [undo_at]
    uplevel #0 $gesture ; uplevel #0 $drag
    lappend got [expr {[undo_at] - $u0}]
    set moved [shapetext $tag]
    lappend got [llength $moved] [expr {$moved ne [list $saved]}]
    calm
    bench ; clickat -800 700 ; del
    uplevel #0 $gesture ; uplevel #0 $drag ; ukey
    lappend got [wset] [shapetext $tag]
    calm
    check "$id the last wire deleted, then a click (press and release, no motion) on $text: the click is no edit: the undo list keeps its position (steps gained: 0), the shape its id, and it is the one selected; `u` then takes the DELETE back (the eight wires) and the shape stays the one selected. The designer's next action, the same point dragged: ONE undo step, the shape is changed (one shape with that tag; not as saved); `u` after that drag takes the drag back alone (the last wire still gone, the shape as saved)" \
        $got [list 0 1 [list [list $k $tag]] [lsort $::B] [list [list $k $tag]] 1 1 1 [lsort [minus $::B $::A5]] [list $saved]]
}
group L {
    pcase WE2237-L11 "the left end of the first line" \
        {clickat -300 500} line l0 {dragto -300 500 -340 500} {L 4 -300 500 -100 500 {tag=l0}}
    pcase WE2237-L12 "the left end of the first line, the line selected first by a click on its middle (the two-step)" \
        {clickat -200 500 ; clickat -300 500} line l0 {dragto -300 500 -340 500} {L 4 -300 500 -100 500 {tag=l0}}
    pcase WE2237-L13 "the upper left corner of the first rectangle" \
        {pxdrag -300 600 2 2 {} {}} rect b0 {pxdrag -300 600 2 2 -320 580} {B 4 -300 600 -200 650 {tag=b0}}
    pcase WE2237-L14 "the middle of the upper side of the first rectangle (fluid editing on: a side is grabbed)" \
        {clickat -250 600} rect b0 {dragto -250 600 -250 580} {B 4 -300 600 -200 650 {tag=b0}}
    pcase WE2237-L15 "a point of the first polygon" \
        {clickat 0 500} poly p0 {dragto 0 500 -20 490} {P 4 3 0 500 100 500 50 560 {tag=p0}}
    pcase WE2237-L16 "the end of the first arc" \
        {pxdrag 290 550 0 -2 {} {}} arc a0 {pxdrag 290 550 0 -2 290 520} {A 4 250 550 40 0 90 {tag=a0}}
}

group N {
    bench
    set ::fluid_editing 0
    clickat -900 600
    check "WE2237-N1 fluid editing off, nothing selected, a click on the left end of the first wire: a wire is begun there (as before), nothing is selected and the list keeps its order" \
        [list [expr {[xschem get ui_state] & 1}] [selw] [wl]] [list 1 {} $B]
    set ::fluid_editing 1
    calm
    bench
    clickat -800 620
    check "WE2237-N2 after it, with nothing in hand any more: a plain click on the middle of the second wire selects that wire (no wire is begun)" \
        [list [expr {[xschem get ui_state] & 1}] [selw]] [list 0 [list [list wire $A1]]]
    calm
}

# ── with the session log: the lines of a session given again ─────────────────────────────
proc logfile {} { xschem get actionlog_filename }
proc logsize {} { set f [logfile] ; expr {$f ne {} && [file exists $f] ? [file size $f] : -1} }
# the lines the log gained, without the `#=` reports that timers write and the mark of the end
proc loggained {n} {
    set fd [open [logfile]] ; seek $fd $n ; set t [read $fd] ; close $fd
    set o {}
    foreach l [split $t \n] {
        if {[string trim $l] ne {} && ![string match {#=*} $l] && $l ne {# end of the steps}} { lappend o $l }
    }
    return $o
}
proc state {} { list wires [wset] rest [rest] sel [selw] inhand [expr {[xschem get ui_state] & (1 | 32 | 64 | 256)}] }
# The session (the steps, in the user's form), then the lines the log gained given again to
# the bench as saved (replay_action_log, the door of Tools > `Replay action log...`).
# Answers {the lines} {the session's end} {the replay's end} {the replay raised}.
proc session_replay {steps} {
    bench
    xschem log_action {# start of the steps} ;# a click before the steps left its line waiting
    set n0 [logsize]
    uplevel #0 $steps
    update idletasks
    set sess [state]
    xschem log_action {# end of the steps}   ;# the last click's line waits for the next line
    set lines [loggained $n0]
    calm
    set lf [file join $::scratch replay_2237.log]
    set f [open $lf w] ; puts $f [join $lines \n] ; close $f
    bench
    set rc [catch {replay_action_log $lf} err]
    update idletasks
    set rep [state]
    calm
    file delete $lf
    list $lines $sess $rep $rc
}

# ── the same in TWO processes: the session here, its lines given again in a FRESH xschem ──
# the wires in the order of the list, each with its `tag` (the mark the form of `q` writes in
# row V3; `lab` would read the net's name)
proc wtags {} { set o {} ; for {set i 0} {$i < [xschem get wires]} {incr i} { lappend o [list [norm [lrange [xschem wire_coord $i] 0 3]] [xschem getprop wire $i tag]] } ; return $o }
proc state2 {} { list order [wtags] rest [rest] sel [selw] }
# A fresh xschem on the bench as saved (its file on the start line), the settings of `how`,
# the lines given through replay_action_log, the state at its end written to a file.
proc fresh_replay {lines how} {
    set out [file join $::scratch fresh_2237.out]
    set pr  [file join $::scratch fresh_2237.tcl]
    set rc  [file join $::scratch fresh_2237_rc]
    set lf  [file join $::scratch fresh_2237.log]
    set er  [file join $::scratch fresh_2237.err]
    file delete -force $out
    wfile $lf [join $lines \n]
    wfile $rc "set XSCHEM_LIBRARY_DEFS {$::XSCHEM_LIBRARY_DEFS}\nset library_registry_defs_only 1\nset XSCHEM_LIBRARY_PATH {}\nset no_recent_files 1\nset startup_quiz 0\nset autosave_backup 0\nset netlist_dir {$::netlist_dir}"
    set t "array set ::STOCK [list [array get ::STOCK]]\n"
    foreach p {norm tags rest selw wtags state2 user_settings us xhair stock} { append t [list proc $p [info args $p] [info body $p]] \n }
    append t "$how ; set ::autosave_backup 0\n"
    append t "xschem zoom_full ; update idletasks\n"
    append t "set rc \[catch {replay_action_log [list $lf]} err\]\n"
    append t "update idletasks\n"
    append t "set f \[open [list $out] w\] ; puts \$f \[list raised \$rc end \[state2\]\] ; close \$f\n"
    append t "xschem set_modify 0\ncatch {xschem exit closewindow force}\nexit\n"
    wfile $pr $t
    catch {exec timeout 150 [info nameofexecutable] --nolog --rcfile $rc --script $pr $::WE >& $er}
    set r {raised nofile end {}}
    if {[file exists $out]} { set r [string trim [rbin $out]] }
    file delete -force $out $pr $rc $lf $er
    return $r
}
# The steps in the user's form here (the session), the lines the log gained, then those lines
# in a fresh xschem. Answers {the lines} {the session's end} {the fresh xschem's end} {it raised}.
proc two_processes {steps {how us}} {
    bench $how
    xschem log_action {# start of the steps}
    set n0 [logsize]
    uplevel #0 $steps
    update idletasks
    set sess [state2]
    xschem log_action {# end of the steps}
    set lines [loggained $n0]
    calm
    set fr [fresh_replay $lines $how]
    set fend {} ; set frc nofile
    catch { set fend [dict get $fr end] ; set frc [dict get $fr raised] }
    if {$sess ne $fend} { puts "note: the lines {[join $lines { ;; }]} : the session ended {$sess} , the fresh xschem {$fend}" }
    list $lines $sess $fend $frc
}
# the key `q` with the property form answered OK with `tag=XQ` (the form is stood in for)
proc qform {} {
    rename ::text_line ::text_line_real_2237
    proc ::text_line {args} { set ::tctx::retval {tag=XQ} ; set ::tctx::rcode {OK} ; return {} }
    set rc [catch { key 113 } e]
    rename ::text_line {} ; rename ::text_line_real_2237 ::text_line
    return $rc
}
proc untagged {l} { set o {} ; foreach w $l { lappend o [list $w {}] } ; return $o }

if {[logfile] eq {}} {
    puts "skip: WE2237-G1 WE2237-G2 WE2237-G3 WE2237-G4 WE2237-V1 WE2237-V2 WE2237-V3 WE2237-V4 WE2237-V5 WE2237-V6 WE2237-V7 WE2237-V8 WE2237-V9 WE2237-V10 WE2237-V11 -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
} else {
    group V {
        lassign [two_processes {clickat -800 700 ; del ; clickat -900 600 ; ukey}] vl vs vf vrc
        check "WE2237-V1 in two processes: the last wire deleted, a click on the free left end of the first wire, `u`: the session takes the DELETE back (the eight wires in the order of the file), and the log's lines given again in a fresh xschem end alike (the session's wires; alike; the fresh xschem raised)" \
            [list [dict get $vs order] [expr {$vs eq $vf}] $vrc] [list [untagged $B] 1 0]
        lassign [two_processes {clickat -900 640}] vl vs vf vrc
        check "WE2237-V2 in two processes: a click on the free left end of the third wire: the wire list keeps the order of before in the session, the clicked wire is the one selected, and the fresh xschem ends alike, the order of its list included" \
            [list [dict get $vs order] [dict get $vs sel] [expr {$vs eq $vf}] $vrc] [list [untagged $B] [list [list wire $A2]] 1 0]
        lassign [two_processes {clickat -900 640 ; qform}] vl vs vf vrc
        set xq [untagged $B] ; lset xq 2 [list $A2 XQ]
        check "WE2237-V3 in two processes: a click on the free left end of the third wire, the key `q`, the property `tag=XQ` written in its form, OK: the property is on the CLICKED wire in the session, and the log's lines given again in a fresh xschem write it onto the same wire (the session's wires with their property; alike; raised)" \
            [list [dict get $vs order] [expr {$vs eq $vf}] $vrc] [list $xq 1 0]
        lassign [two_processes {clickat -700 640 ; del}] vl vs vf vrc
        check "WE2237-V4 in two processes: a click on the free right end of the third wire, the Delete key: the session deletes that wire and no other, and the fresh xschem ends alike" \
            [list [dict get $vs order] [expr {$vs eq $vf}] $vrc] [list [untagged [minus $B $A2]] 1 0]
        lassign [two_processes {clickat -800 700 ; del ; press -900 600 ; key 65307 256 ; release -900 600 ; ukey}] vl vs vf vrc
        check "WE2237-V5 in two processes: the last wire deleted, the left end of the first wire pressed, Escape with the button held, the button released, `u`: the session takes the delete back, and the fresh xschem ends alike" \
            [list [dict get $vs order] [expr {$vs eq $vf}] $vrc] [list [untagged $B] 1 0]
        foreach {vid vname vg} {
            V6  {the left end of the first line} {clickat -300 500}
            V7  {the left end of the first line, the line selected first by a click on its middle (the two-step)} {clickat -200 500 ; clickat -300 500}
            V8  {the upper left corner of the first rectangle} {pxdrag -300 600 2 2 {} {}}
            V9  {the middle of the upper side of the first rectangle (fluid editing on: a side is grabbed)} {clickat -250 600}
            V10 {a point of the first polygon} {clickat 0 500}
            V11 {the end of the first arc} {pxdrag 290 550 0 -2 {} {}}
        } {
            lassign [two_processes "clickat -800 700 ; del ; $vg ; ukey"] vl vs vf vrc
            check "WE2237-$vid in two processes: the last wire deleted, a click (press and release, no motion) on $vname, `u`: the click is no edit, so the session takes the DELETE back (the eight wires in the order of the file; every shape and device there), and the log's lines given again in a fresh xschem end alike, what is selected included (the session's wires; its shapes and devices; alike; the fresh xschem raised)" \
                [list [dict get $vs order] [dict get $vs rest] [expr {$vs eq $vf}] $vrc] [list [untagged $B] [list $SHAPES 2] 1 0]
        }
    }

    group G {
        set r [session_replay {clickat -900 600}]
        lassign $r glines gsess grep grc
        check "WE2237-G1 a click on the left end of the first wire: the log gains one line, an `xschem select_at` line; the session ends with that wire selected and the log's line given again ends alike" \
            [list [llength $glines] [llength [lsearch -all -glob $glines {xschem select_at *}]] [dict get $gsess sel] [expr {$gsess eq $grep}] $grc] \
            [list 1 1 [list [list wire $A0]] 1 0]
        set r [session_replay {clickat -700 640 ; del}]
        lassign $r glines gsess grep grc
        check "WE2237-G2 a click on the right end of the third wire, the Delete key right after it: the log gains two lines, an `xschem select_at` line and `xschem delete`; the session deletes that wire, and the two lines given again delete the same (the session's Delete key did nothing and wrote no line)" \
            [list [llength $glines] [string match {xschem select_at *} [lindex $glines 0]] [lindex $glines 1] [dict get $gsess wires] [expr {$gsess eq $grep}] $grc] \
            [list 2 1 {xschem delete} [lsort [minus $B $A2]] 1 0]
        set r [session_replay {clickat -800 640 ; clickat -900 640 ; del}]
        lassign $r glines gsess grep grc
        check "WE2237-G3 the two-step and the Delete key: the session and the log's lines given again both delete the third wire" \
            [list [dict get $gsess wires] [expr {$gsess eq $grep}] $grc] [list [lsort [minus $B $A2]] 1 0]
        set r [session_replay {dragto -900 600 -940 600}]
        lassign $r glines gsess grep grc
        set gsw [dict get $gsess wires] ; set grw [dict get $grep wires]
        check "WE2237-G4 PINNED AS MEASURED, a limit older than this issue (issue 0005): the drag of an end writes a comment, `# edit shape control point ...`, so the log given again moves no end: the session holds the lengthened wire, the replay the wire as saved. The session's selection is the dragged wire (it was the second wire of the list)" \
            [list [llength [lsearch -all -glob $glines {# edit shape control point*}]] [dict get $gsess sel] \
                  [expr {[lsearch -exact $gsw {-940 600 -700 600}] >= 0}] [expr {[lsearch -exact $grw {-940 600 -700 600}] >= 0}] \
                  [expr {[lsearch -exact $grw $A0] >= 0}] $grc] \
            [list 1 {{wire {-940 600 -700 600}}} 1 0 1 0]
    }
}

set ::fluid_editing 1
stock
finish
