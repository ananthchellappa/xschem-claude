# test_free_end_stays_when_its_device_is_dragged_2326.tcl -- issue 2326: a wire drawn from a
# pin to a free end stays when its device is dragged, and the sentence about a removed wire
# is said once, when the move is made (doc/claude/issues/2326-*.md).
#
# The user's steps (the Cadence keys, fluid editing on): a wire is drawn from a device's pin
# to nowhere (a tail), another wire or a net label stands at that pin too, and the device is
# dragged. The pass that removes wires after a move (remove_move_orphan_wires(), src/move.c)
# took the tail for a stub the move had made and removed it: its free end was an end of a
# wire the move had grabbed, its other end stood on the moved pin, and another wire served
# that pin. Its sentence, `auto-removed N redundant wire(s) after move`, was said at every
# live step of the drag and once more at its end, also for a drag that removed nothing in
# the end. Now the grab notes which of the ends it takes were free BEFORE the drag
# (select_attached_nets(), src/select.c: on no pin and on no other wire), the pass leaves a
# wire whose free end is one of those, and the sentence is said by the END of
# move_objects(), once, with the count of what the move that was made removed.
#
#   F*  the tail stays: a label on the pin, a second wire on the pin, two tails, toward the
#       tail, away from it, across, both ways at once, by the drag and by the key `m`; and
#       what is as before
#   N*  the same with fluid editing off and with autotrim off
#   K*  one key further on: the Delete key, `u`, `U`, `q`, a second and a third drag
#   X*  neighbouring states: one level down, the undo in memory
#   S*  what the pass still removes: a wire from the moved pin whose far end stood on OTHER
#       COPPER before the move and is left free by it; and the fixture of the pass's own
#       older suite, whose stub is drawn before the move and so stays now
#   R*  a move both ways at once that the END makes three times over (a connector whose pins
#       stand one grid pitch apart, a wire on each): the note of the press is still there for
#       the route that is kept, and the sentence counts the route that is kept, not the
#       routes that were taken back on the way
#   D*  a block dragged by the pitch of its pins, which the END can only follow with its
#       last route (the rigid relay): the steps that tidy that route up afterwards
#       (fluid_manhattanize_relay_diagonals() and what it calls, src/move.c) leave a run the
#       user drew to a free end as copper from the pin to that end, also where the run was
#       picked together with the block and goes with it, and where a wire label stands on
#       the inside of it; and what is as before
#   P*  the sentence (with a display: the Command window is told nothing without one)
#   L*  the session log (with --logdir): the drag's lines given again in a fresh xschem
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R15-B-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name free_end_stays_2326
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]
source [file join [file dirname [info script]] door_in_hand_lib_2113.tcl]

# the places of the clicks are worked out from the zoom: the window's own size first
if {$GUI} {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}

set ESC0 [expr {[info exists ::escape_deselects] ? $::escape_deselects : 0}]
proc tidy {} { set ::escape_deselects $::ESC0 ; esc ; esc ; xschem unselect_all ; xschem set_modify 0 }
proc delkey {} { key 65535 }
# `user`: the Cadence keys with fluid editing (the fixture's settings); `nofluid`: those
# with fluid editing off; `notrim`: those with autotrim off
proc profile {p} {
    if {$p eq {nofluid}} { set ::fluid_editing 0 }
    if {$p eq {notrim}}  { set ::autotrim_wires 0 }
    set ::escape_deselects 0
}
proc lab {x y} { xschem instance devices/lab_pin $x $y 0 0 {name=l90 lab=XA} }
# R9, a resistor placed in memory at 800,300 (its upper pin P at 800,270, its lower pin M at
# 800,330), and what is drawn at a pin of it. The tail is the wire 800,270 .. 880,270, its
# free end 880,270.
proc shape {what} {
    xschem instance devices/res 800 300 0 0 {name=R9 value=1k}
    switch -- $what {
        label_tail     { lab 800 270 ; xschem wire 800 270 880 270 }
        wire_tail      { lab 800 190 ; xschem wire 800 190 800 270 ; xschem wire 800 270 880 270 }
        two_tails      { xschem wire 800 190 800 270 ; xschem wire 800 270 880 270 }
        tail_alone     { xschem wire 800 270 880 270 }
        tail_to_pin    { lab 800 190 ; xschem wire 800 190 800 270 ; xschem wire 800 270 880 270
                         xschem instance devices/lab_pin 880 270 2 0 {name=l91 lab=XA} }
        tail_to_corner { lab 800 190 ; xschem wire 800 190 800 270 ; xschem wire 800 270 880 270
                         xschem wire 880 270 880 350 }
        other_copper   { set ::autotrim_wires 0
                         lab 800 190 ; xschem wire 800 190 800 270 ; xschem wire 800 270 880 270
                         xschem wire 880 200 880 340 }
        own_fixture    { xschem wire 710 330 800 330 ; xschem wire 710 330 710 480
                         xschem instance devices/lab_pin 710 480 0 0 {name=l90 lab=OUTI}
                         xschem wire 800 330 800 300 }
        default        { error "no shape $what" }
    }
    xschem unselect_all ; xschem set_modify 0 ; xschem zoom_full ; update idletasks
    set ::CIW {}
}
# is the point x y on the wire w (a wire of wl: x1,y1,x2,y2)? A wire that is neither upright
# nor level is on its two ends only.
proc on_wire {w x y} {
    lassign [split $w ,] a b c d
    if {$a == $c} { return [expr {$x == $a && $y >= min($b,$d) && $y <= max($b,$d)}] }
    if {$b == $d} { return [expr {$y == $b && $x >= min($a,$c) && $x <= max($a,$c)}] }
    return [expr {($x == $a && $y == $b) || ($x == $c && $y == $d)}]
}
# does copper join the point a to the point b? Two wires are joined where an end of one is on
# the other.
proc joined {ax ay bx by} {
    set ws [wl] ; set todo {}
    foreach w $ws { if {[on_wire $w $ax $ay]} { lappend todo $w ; set seen($w) 1 } }
    while {[llength $todo]} {
        set w [lindex $todo 0] ; set todo [lrange $todo 1 end]
        if {[on_wire $w $bx $by]} { return 1 }
        lassign [split $w ,] a b c d
        foreach v $ws {
            if {[info exists seen($v)]} { continue }
            lassign [split $v ,] e f g h
            if {[on_wire $v $a $b] || [on_wire $v $c $d] || [on_wire $w $e $f] || [on_wire $w $g $h]} { set seen($v) 1 ; lappend todo $v }
        }
    }
    return 0
}
# is x y an end of a wire (of the sheet, or of the list given)?
proc has_end {x y {ws -}} {
    if {$ws eq {-}} { set ws [wl] }
    foreach w $ws { lassign [split $w ,] a b c d ; if {($a == $x && $b == $y) || ($c == $x && $d == $y)} { return 1 } }
    return 0
}
# where R9's upper pin is
proc pin9 {} { lassign [at_of R9] x y ; list $x [expr {$y - 30}] }
proc nsel {} { xschem get lastsel }
# the sentences of the pass that the Command window was told
proc said {} { set o {} ; foreach l $::CIW { if {[string match {auto-removed*} $l]} { lappend o $l } } ; return $o }
# a drag: pressed at x y, the pointer taken dx dy away in grid steps of 10, released there
proc dragby {x y dx dy} {
    press $x $y
    set n [expr {max(abs($dx), abs($dy)) / 10}] ; if {$n < 1} { set n 1 }
    for {set i 1} {$i <= $n} {incr i} { motion [expr {$x + $dx * $i / $n}] [expr {$y + $dy * $i / $n}] }
    release [expr {$x + $dx}] [expr {$y + $dy}]
}
# a drag through the places named, released at the last
proc dragvia {pts} {
    lassign [lindex $pts 0] x y ; press $x $y
    foreach p [lrange $pts 1 end] { lassign $p x y ; motion $x $y }
    release $x $y
}
# the move by its key: the pointer on the device, `m`, the pointer taken dx dy away in two
# steps, a click there
proc mkeyby {x y dx dy} {
    hover $x $y ; key 109
    hover [expr {$x + $dx / 2}] [expr {$y + $dy / 2}] ; hover [expr {$x + $dx}] [expr {$y + $dy}]
    clickat [expr {$x + $dx}] [expr {$y + $dy}]
}
proc shift_click {x y} {
    lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 6 $sx $sy 0 0 0 1 ; xschem callback .drw 4 $sx $sy 0 1 0 1
    xschem callback .drw 5 $sx $sy 0 1 0 257 ; update idletasks
}
# One scene: the shape drawn, the steps made. Answers where R9 stands, then for each free end
# named whether copper joins R9's upper pin to it, then (with uu) whether `u` gives the wires
# of before the steps and `U` the wires of after them. ::W0 the wires before, ::W1 after,
# ::SAID the sentences of the steps.
proc scene {prof what steps ends {uu 1}} {
    begin_case ; profile $prof
    shape $what
    set ::W0 [wl]
    uplevel #0 $steps ; update idletasks
    set ::SAID [said] ; set ::W1 [wl]
    set o [list [at_of R9]]
    foreach {fx fy} $ends { lappend o [joined {*}[pin9] $fx $fy] }
    if {$uu} {
        ukey ; lappend o [expr {[wl] eq $::W0}]
        Ukey ; lappend o [expr {[wl] eq $::W1}]
    }
    return $o
}

# ---------------------------------------------------------------- F: the tail stays
group F {
    set r [scene user label_tail {dragby 800 300 20 0} {880 270}]
    check "B2326-F1 (the user's settings) a net label on R9's upper pin and a wire drawn from that pin 80 to the right, to a free end; R9 dragged 20 to the right, toward the wire: R9 is there and copper still joins its pin to the free end (before, everything beyond the pin's new place was removed); `u` gives the wires of before the drag, `U` those of after it" \
        $r {{820 300} 1 1 1}
    tidy
    foreach {tag words steps at} {
        right {20 to the right, toward the tail} {dragby 800 300 20 0} {820 300}
        left  {20 to the left, away from the tail} {dragby 800 300 -20 0} {780 300}
        both  {20 to the right and 20 down in one drag} {dragby 800 300 20 20} {820 320}
    } {
        set r [scene user wire_tail $steps {880 270}]
        check "B2326-F2-$tag (the user's settings) no label on the pin: a second wire runs from R9's upper pin up to a label, and the tail from that pin to a free end; R9 dragged $words: copper still joins the pin to the tail's free end (before, the tail was removed); `u` and `U` as they should be" \
            $r [list $at 1 1 1]
        tidy
    }
    foreach {tag words steps at} {
        right {20 to the right} {dragby 800 300 20 0} {820 300}
        left  {20 to the left} {dragby 800 300 -20 0} {780 300}
        up    {20 up} {dragby 800 300 0 -20} {800 280}
    } {
        set r [scene user two_tails $steps {880 270 800 190}]
        check "B2326-F3-$tag (the user's settings) two wires drawn from R9's upper pin, each to a free end (one to the right, one up), nothing else there; R9 dragged $words: copper still joins the pin to BOTH free ends (before, one of the two wires was removed); `u` and `U` as they should be" \
            $r [list $at 1 1 1 1]
        tidy
    }
    set r [scene user label_tail {clickat 800 300 ; mkeyby 800 300 20 0} {880 270}]
    check "B2326-F4 (the user's settings) the label and the tail, R9 clicked and moved by the key `m` and a click 20 to the right: copper still joins the pin to the free end (before, removed as by the drag)" \
        $r {{820 300} 1 1 1}
    tidy
    # what is as before
    foreach {tag what words steps at} {
        away   label_tail     {the label and the tail, R9 dragged 20 to the left, away from the tail} {dragby 800 300 -20 0} {780 300}
        alone  tail_alone     {the tail alone at the pin (no label, no second wire), R9 dragged 20 to the right} {dragby 800 300 20 0} {820 300}
        pin    tail_to_pin    {the far end of the tail on the pin of a label, R9 dragged 20 to the right} {dragby 800 300 20 0} {820 300}
        corner tail_to_corner {the far end of the tail on the corner of a second wire, R9 dragged 20 to the right} {dragby 800 300 20 0} {820 300}
    } {
        set r [scene user $what $steps {880 270}]
        check "B2326-F5-$tag (as before; the user's settings) $words: copper joins the pin to the far end of the tail; `u` and `U` as they should be" \
            $r [list $at 1 1 1]
        tidy
    }
}

# ---------------------------------------------------------------- N: fluid editing off, autotrim off
group N {
    set r [scene nofluid wire_tail {dragby 800 300 20 0} {880 270}]
    check "B2326-N1 (fluid editing off) the second wire up to a label and the tail; R9 dragged 20 to the right: copper still joins the pin to the tail's free end (before, the tail beyond the pin's new place was removed)" \
        $r {{820 300} 1 1 1}
    tidy
    set r [scene nofluid two_tails {dragby 800 300 20 0} {880 270 800 190}]
    check "B2326-N2 (fluid editing off) the two tails; R9 dragged 20 to the right: copper still joins the pin to both free ends (before, one was removed)" \
        $r {{820 300} 1 1 1 1}
    tidy
    set r [scene notrim wire_tail {dragby 800 300 20 0} {880 270}]
    check "B2326-N3 (autotrim off) the second wire up to a label and the tail; R9 dragged 20 to the right: copper still joins the pin to the tail's free end (before, the tail was removed)" \
        $r {{820 300} 1 1 1}
    tidy
    foreach {tag words} {nofluid {fluid editing off} notrim {autotrim off}} {
        set r [scene $tag label_tail {dragby 800 300 20 0} {880 270}]
        check "B2326-N4-$tag (as before; $words) the label and the tail; R9 dragged 20 to the right: copper joins the pin to the free end" \
            $r {{820 300} 1 1 1}
        tidy
    }
}

# ---------------------------------------------------------------- K: one key further on
group K {
    set r [scene user label_tail {dragby 800 300 20 0} {880 270} 0]
    set k1 [list [selnames] [nsel]]
    delkey
    set k2 [list [has R9] [expr {[wl] eq $::W1}]]
    ukey
    set k3 [list [at_of R9] [expr {[wl] eq $::W0}]]
    Ukey
    check "B2326-K1 the label and the tail, R9 dragged 20 to the right: nothing is selected after the drag; the Delete key takes nothing (R9 and every wire are there); `u`: R9 is back where it was with the wires of before the drag; `U`: R9 is 20 to the right again and copper joins its pin to the free end" \
        [list $r $k1 $k2 $k3 [list [at_of R9] [joined {*}[pin9] 880 270]]] {{{820 300} 1} {{} 0} {1 1} {{800 300} 1} {{820 300} 1}}
    tidy
    set r [scene user label_tail {clickat 800 300 ; mkeyby 800 300 20 0} {880 270} 0]
    set k1 [list [selnames] [nsel]]
    delkey
    set k2 [list [has R9] [has_end 880 270] [joined 820 270 880 270]]
    set k2b [list [at_of l90] [has_end 800 270] [lsearch -all -inline -glob [wl] *,270,*,270]]
    ukey
    check "B2326-K2 the same by the key `m` and a click: R9 ALONE is selected after it (one thing, no wire); the Delete key takes R9 and no copper (the tail's free end is still an end of a wire, and copper joins the label's pin to it); `u`: R9 is back, 20 to the right, copper joins its pin to the free end" \
        [list $r $k1 $k2 [list [has R9] [at_of R9] [joined {*}[pin9] 880 270]]] {{{820 300} 1} {R9 1} {0 1 1} {1 {820 300} 1}}
    check "B2326-K2b ... and where the label stands then: it went with R9's pin (20 to the right), the tail is the ONE wire from it to the free end, and no wire ends on the place the label stood on before the move (issue 2397: the tree before it left a piece of wire from that place to the label, one end free) (the label's place, a wire's end on its old place, the wires along the tail's line after the Delete key)" \
        $k2b {{820 270} 0 820,270,880,270}
    tidy
    set r [scene user label_tail {dragby 800 300 20 0} {880 270} 0]
    dragby 820 300 20 0
    set k1 [list [at_of R9] [joined {*}[pin9] 880 270]]
    dragby 840 300 -40 0
    set k2 [list [at_of R9] [joined {*}[pin9] 880 270]]
    ukey ; ukey ; ukey
    check "B2326-K4 the label and the tail, R9 dragged 20 to the right, then a second drag of 20 to the right from where it stands, then a third of 40 back to the left: copper joins R9's pin to the free end after each of the three; `u` three times: R9 is back and the wires are those of before the first drag" \
        [list $r $k1 $k2 [list [at_of R9] [expr {[wl] eq $::W0}]]] {{{820 300} 1} {{840 300} 1} {{800 300} 1} {{800 300} 1}}
    tidy
    if {!$GUI} {
        puts "skip: B2326-K3 the key `q` after the move -- with no display the key asks no form; the row runs on a display"
    } else {
        set r [scene user label_tail {clickat 800 300 ; mkeyby 800 300 20 0} {880 270} 0]
        set ::FORMS {}
        foreach p {text_line edit_prop edit_vi_prop} {
            rename ::$p ::${p}_real_2326
            proc ::$p {args} "lappend ::FORMS $p ; set ::tctx::rcode {} ; return {}"
        }
        set rc [catch { key 113 } e]
        foreach p {text_line edit_prop edit_vi_prop} { rename ::$p {} ; rename ::${p}_real_2326 ::$p }
        check "B2326-K3 the same move, then the key `q` (the forms are stood in for and left with nothing changed): ONE form is asked, the device's own (`edit_prop`), none of a wire; R9 alone is selected after it and copper joins its pin to the free end" \
            [list $rc $::FORMS [selnames] [nsel] [joined {*}[pin9] 880 270]] {0 edit_prop R9 1 1}
        tidy
    }
}

# ---------------------------------------------------------------- X: neighbouring states
group X {
    begin_case
    down x1
    xschem wire 100 -30 180 -30
    xschem unselect_all ; xschem set_modify 0 ; xschem zoom_full ; update idletasks
    set w0 [wl]
    dragby 100 0 20 0
    set w1 [wl]
    set x1 [list [at] [llength $w0] [at_of R1] [joined 120 -30 180 -30]]
    ukey ; lappend x1 [expr {[wl] eq $w0}]
    Ukey ; lappend x1 [expr {[wl] eq $w1}]
    check "B2326-X1 one level down, in the block (R1 with a wire on each pin), a wire drawn from R1's upper pin 80 to the right, to a free end (three wires); R1 dragged 20 to the right: copper still joins the pin to the free end (before, the drawn wire was removed); `u` and `U` as they should be" \
        $x1 {{1 blk.sch} 3 {120 0} 1 1 1}
    tidy
    begin_case
    catch {xschem undo_type memory}
    shape wire_tail
    set w0 [wl]
    dragby 800 300 20 0
    set w1 [wl]
    set x2 [list [at_of R9] [joined {*}[pin9] 880 270]]
    ukey ; lappend x2 [expr {[wl] eq $w0}]
    Ukey ; lappend x2 [expr {[wl] eq $w1}]
    check "B2326-X2 the undo kept in memory: the second wire up to a label and the tail, R9 dragged 20 to the right: copper still joins the pin to the tail's free end; `u` gives the wires of before the drag, `U` those of after it" \
        $x2 {{820 300} 1 1 1}
    tidy
    catch {xschem undo_type disk}
}

# ---------------------------------------------------------------- S: what the pass still removes
# X, the wire from R9's upper pin to 880,270, ends on the INSIDE of the wire U (880,200 ..
# 880,340; autotrim off, so that U stays one wire). R9 and U are selected and moved together:
# U goes with the device, the far end of X is left free where U stood, and R9's pin is served
# by the wire to the label: X is a stub the move made. Its free end stood on other copper
# before the move, so the pass removes it, as before.
group S {
    foreach {tag words steps at} {
        key  {moved by the key `m` and a click 20 to the right} {clickat 800 300 ; shift_click 880 320 ; mkeyby 800 300 20 0} {820 300}
        drag {dragged 20 to the left} {clickat 800 300 ; shift_click 880 320 ; dragby 800 300 -20 0} {780 300}
    } {
        set r [scene notrim other_copper $steps {880 270}]
        set ux [expr {[lindex $at 0] + 80}]
        check "B2326-S1-$tag (as before; autotrim off) a wire from R9's upper pin whose far end stands on the INSIDE of a second wire, a third wire from that pin up to a label; R9 and the second wire selected and $words: the second wire went with R9, whole, and the wire from the pin, left with a free end where the second wire stood, is removed (no copper joins the pin to 880,270, no wire ends there); `u` and `U` as they should be" \
            [list $r [expr {[lsearch -exact $::W1 $ux,200,$ux,340] >= 0}] [has_end 880 270 $::W0] [has_end 880 270 $::W1]] [list [list $at 0 1 1] 1 1 0]
        tidy
    }
    # the fixture of tests/headless/wireedit/test_wireedit_09_orphan_stub.tcl: a rail and a
    # riser to a label serve R9's lower pin, and a stub is drawn from that pin to the middle
    # of the device, where it hangs on nothing. The stub is drawn BEFORE the move.
    begin_case ; profile nofluid
    shape own_fixture
    set w0 [wl]
    xschem select instance R9
    xschem move_objects 0 0 kissing stretch
    update idletasks
    check "B2326-S2 (fluid editing off) the fixture of the pass's own older suite: a rail serves R9's lower pin and a stub is drawn from that pin to the middle of the device; R9 moved in place by the script's stretch move: the stub is still there, its free end was free before the move (before, it was removed)" \
        [list [llength $w0] [has_end 800 300] [expr {[wl] eq $w0}]] {6 1 1}
    tidy
    begin_case ; profile nofluid
    shape own_fixture
    dragby 805 310 0 10
    check "B2326-S3 (fluid editing off) the same fixture, R9 dragged 10 down, along the stub: R9 is there, the stub's free end is still an end of a wire and copper joins R9's lower pin to it (before, the stub was removed)" \
        [list [at_of R9] [has_end 800 300] [joined 800 340 800 300]] {{800 310} 1 1}
    tidy
}

# ---------------------------------------------------------------- R: the END's later routes
# c9, a connector of three pins one grid pitch apart (devices/conn_3x1 placed in memory at
# 800,300: its pins at 820,280, 820,300 and 820,320). The two lower pins have a wire each, 80
# to the right, to a net label of its own. At the upper pin stands the tail, 820,280 ..
# 900,280, its free end 900,280, and what `what` says:
#   second_wire  a second wire from that pin up to a net label
#   branch       a net label on the pin, and a BRANCH: a wire from the inside of the tail, 20
#                from the pin, straight up to a free end at 840,200
# c9 dragged to the right and down (or up) in one drag lands its pins on the rows of their
# neighbours' wires: the END's first route (two legs, the wires grabbed anew between them) and
# its second change what is connected and are taken back, and the third, the rigid relay, is
# the last. The rows read which routes the END made, and which it kept, off its own trace.
proc conn {what} {
    xschem instance devices/conn_3x1 800 300 0 0 {name=c9}
    xschem wire 820 300 900 300 ; xschem instance devices/lab_pin 900 300 2 0 {name=l92 lab=XB}
    xschem wire 820 320 900 320 ; xschem instance devices/lab_pin 900 320 2 0 {name=l93 lab=XC}
    xschem wire 820 280 900 280
    switch -- $what {
        second_wire { xschem wire 820 280 820 200 ; xschem instance devices/lab_pin 820 200 0 0 {name=l91 lab=XA} }
        branch      { xschem instance devices/lab_pin 820 280 0 0 {name=l91 lab=XA} ; xschem wire 840 280 840 200 }
        default     { error "no connector shape $what" }
    }
    xschem unselect_all ; xschem set_modify 0 ; xschem zoom_full ; update idletasks
    set ::CIW {}
}
# The steps made with the END's trace written to a file of the scratch folder. Answers, for
# the move that was made (the last END of the trace), one entry for each route the END
# finished: its number, its legs, 1 if it left what is connected as it was; and the word
# `second` behind them when the second route's result was put back in the end.
proc routes {steps} {
    set f [file join $::scratch routes_2326.trace]
    xschem fluid_trace start $f
    set rc [catch {uplevel #0 $steps} e]
    update idletasks
    xschem fluid_trace stop
    set t [rbin $f]
    file delete $f
    if {$rc} { error $e }
    set i [string last {what=END} $t]
    if {$i < 0} { return {no END in the trace} }
    set o {}
    foreach l [split [string range $t $i end] \n] {
        if {[regexp {attempt=(\d+) done \(nlegs=(\d+) [^)]*\), partition_changed=(\d+)} $l -> a n c]} { lappend o [list $a $n [expr {$c == 0}]] }
        if {[string match {*kept ortho attempt-1 result*} $l]} { lappend o second }
    }
    return $o
}
group R {
    begin_case ; profile user
    conn second_wire
    set w0 [wl]
    set rt [routes {dragby 800 310 20 20}]
    set w1 [wl]
    set r1 [list $rt [at_of c9] [joined 840 300 900 280] [has_end 900 280]]
    ukey ; lappend r1 [expr {[wl] eq $w0}]
    Ukey ; lappend r1 [expr {[wl] eq $w1}]
    check "B2326-R1 (the user's settings) the connector c9, a wire on each of its three pins; at its upper pin a second wire up to a label and the tail to a free end; c9 dragged 20 to the right and 20 down in one drag: the END makes three routes (the first in two legs, taken back; the second taken back; the third, the rigid relay, kept), c9 is there, and copper still joins its upper pin to the tail's free end, which is still the end of a wire (without the note of the press carried over the grab between the two legs, the tail is removed in the route that is kept); `u` and `U` as they should be" \
        $r1 {{{0 2 0} {1 1 0} {2 1 1}} {820 320} 1 1 1 1}
    tidy
}
if {!$GUI} {
    puts "skip: B2326-R2 B2326-R3 -- which route's count the sentence names is read off what the Command window is told, and it is told nothing with no display; the rows run on a display"
} else {
    group R {
        foreach {tag dy at words rt back} {
            R2 20  {820 320} {20 to the right and 20 down: three routes, the third (the rigid relay) kept} {{0 2 0} {1 1 0} {2 1 1}} {the first route}
        } {
            begin_case ; profile user
            conn branch
            set w0 [wl]
            set got [routes [list dragby 800 310 20 $dy]]
            set r [list $got [at_of c9] [said]]
            lappend r [joined 840 [expr {280 + $dy}] 900 280] [joined 840 [expr {280 + $dy}] 840 200] [has_end 840 200]
            ukey ; lappend r [expr {[wl] eq $w0}]
            check "B2326-$tag (the user's settings) the connector c9 with a label on its upper pin, the tail, and a branch from the inside of the tail up to a free end; c9 dragged $words. The Command window is told NOTHING about a removed wire: the result that is kept lost none (copper joins the pin to the tail's free end and to the branch's, which is still the end of a wire), and what $back removed on the way was taken back with it (a count carried from one route into the next would say the sentence here); `u` gives the wires of before the drag" \
                $r [list $rt $at {} 1 1 1 1]
            tidy
        }
        # no route clean: the second is put back, and since issue 2352 a result that leaves pins on
        # other nets is refused, so nothing is removed and nothing is said about a removed wire
        begin_case ; profile user
        conn branch
        set w0 [wl]
        set got [routes [list dragby 800 310 20 -20]]
        set r [list $got [at_of c9] [said] [expr {[wl] eq $w0}] [joined 820 280 900 280] [joined 820 280 840 200] [has_end 840 200]]
        check "B2326-R3 (the user's settings) the connector c9 with a label on its upper pin, the tail, and a branch from the inside of the tail up to a free end; c9 dragged 20 to the right and 20 up: three routes, none of them clean, and the result of the second put back. That result leaves pins on other nets than before the drag, so the move is refused (issue 2352): c9 stands where it was, the wires are those of before, copper joins the pin to the tail's free end and to the branch's, which is still the end of a wire; the Command window is told NOTHING about a removed wire (a count carried from the routes that were taken back would say the sentence here)" \
            $r {{{0 2 0} {1 1 0} {2 1 0} second} {800 300} {} 1 1 1 1}
        tidy
    }
}

# ---------------------------------------------------------------- D: a block dragged by the pitch of its pins
# b9, a block of this suite's own (its symbol is written into the scratch folder): a box 260
# wide and 100 high with five pins on its left side, one above the other and 20 apart, and
# one pin, Z, on its right side, level with the uppermost of the five. Placed in memory at
# 1000,300 the five stand at 850,260 .. 850,340 and Z at 1150,260. Each of the five has a
# wire 60 to the left, to a net label of its own, so b9 dragged by 20 up or down lands every
# one of them on the row of its neighbour's wire: the END's first two routes change what is
# connected and are taken back, and the rigid relay is the route that is kept. What `what`
# draws beside that:
#   z_down   a net label on Z, and the tail from Z straight down along the box's side to a
#            free end at 1150,340
#   z_right  a net label on Z, and the tail from Z to the right, to a free end at 1230,260
#   z_left   a net label on Z, and the tail from Z to the left, to a free end at 1070,260
#   z_bent   a net label on Z, and a tail of two wires: to the right as far as 1230,260 and
#            from there up to a free end at 1230,200
#   z_only   the tail of z_down and no label: nothing else stands at Z
#   z_two    no label, and two tails from Z: the one of z_down and the one of z_right
#   z_up     a net label on Z, and the tail from Z straight up to a free end at 1150,180
#   z_branch the label and the tail of z_down, and a branch from the inside of the tail, at
#            1150,300, to the right, to a free end at 1230,300
#   z_ring   a net label on Z, and four wires that leave Z to the right and come back to it
#            from below (by 1230,260, 1230,340 and 1150,340): a ring with no free end
#   z_under  a net label on Z and, below the box, three wires of Z's net end to end between
#            two more labels of that net (900,380 .. 1000,380 .. 1000,360 .. 1100,360)
#   a0_up    the tail from the uppermost left pin straight up to a free end at 850,180
#   a4_down  the tail from the lowest left pin straight down to a free end at 850,420
#   z_named  the label and the tail of z_right, and a wire label of the same net (devices/
#            lab_wire) standing on the inside of the tail, at 1190,260
#   z_onto   (autotrim off) the label and the tail of z_right, and a short upright wire
#            (1230,250 .. 1230,270) on whose inside the tail's far end stands
#   bare     neither label nor tail at Z
set BLK26 [file join $scratch blk_2326.sym]
wfile $BLK26 "v {xschem version=3.4.6 file_version=1.2}
G {}
K {type=subcircuit
format=\"@name @pinlist @symname\"
template=\"name=x1\"}
V {}
S {}
E {}
L 4 -130 -50 130 -50 {}
L 4 -130 50 130 50 {}
L 4 -130 -50 -130 50 {}
L 4 130 -50 130 50 {}
B 5 -152.5 -42.5 -147.5 -37.5 {name=A0 dir=inout}
L 4 -150 -40 -130 -40 {}
B 5 -152.5 -22.5 -147.5 -17.5 {name=A1 dir=inout}
L 4 -150 -20 -130 -20 {}
B 5 -152.5 -2.5 -147.5 2.5 {name=A2 dir=inout}
L 4 -150 0 -130 0 {}
B 5 147.5 -42.5 152.5 -37.5 {name=Z dir=inout}
L 4 130 -40 150 -40 {}
B 5 -152.5 17.5 -147.5 22.5 {name=A3 dir=inout}
L 4 -150 20 -130 20 {}
B 5 -152.5 37.5 -147.5 42.5 {name=A4 dir=inout}
L 4 -150 40 -130 40 {}"
proc block {what} {
    xschem instance $::BLK26 1000 300 0 0 {name=b9}
    set i 0
    foreach y {260 280 300 320 340} {
        xschem wire 850 $y 790 $y ; xschem instance devices/lab_pin 790 $y 0 0 "name=l8$i lab=XL$i" ; incr i
    }
    set zlab { xschem instance devices/lab_pin 1150 260 2 0 {name=l96 lab=XZ} }
    switch -- $what {
        z_down  { eval $zlab ; xschem wire 1150 260 1150 340 }
        z_right { eval $zlab ; xschem wire 1150 260 1230 260 }
        z_left  { eval $zlab ; xschem wire 1150 260 1070 260 }
        z_bent  { eval $zlab ; xschem wire 1150 260 1230 260 ; xschem wire 1230 260 1230 200 }
        z_only  { xschem wire 1150 260 1150 340 }
        z_two   { xschem wire 1150 260 1150 340 ; xschem wire 1150 260 1230 260 }
        z_up    { eval $zlab ; xschem wire 1150 260 1150 180 }
        z_branch { eval $zlab ; xschem wire 1150 260 1150 340 ; xschem wire 1150 300 1230 300 }
        z_ring  { eval $zlab ; xschem wire 1150 260 1230 260 ; xschem wire 1230 260 1230 340
                  xschem wire 1230 340 1150 340 ; xschem wire 1150 340 1150 260 }
        z_under { eval $zlab
                  xschem instance devices/lab_pin 900 380 0 0 {name=l97 lab=XZ}
                  xschem instance devices/lab_pin 1100 360 2 0 {name=l98 lab=XZ}
                  xschem wire 900 380 1000 380 ; xschem wire 1000 380 1000 360 ; xschem wire 1000 360 1100 360 }
        z_named { eval $zlab ; xschem wire 1150 260 1230 260
                  xschem instance devices/lab_wire 1190 260 0 0 {name=l99 lab=XZ} }
        z_onto  { set ::autotrim_wires 0 ; eval $zlab ; xschem wire 1150 260 1230 260
                  xschem wire 1230 250 1230 270 }
        a0_up   { xschem wire 850 260 850 180 }
        a4_down { xschem wire 850 340 850 420 }
        bare    { }
        default { error "no block shape $what" }
    }
    xschem unselect_all ; xschem set_modify 0 ; xschem zoom_full ; update idletasks
    set ::CIW {}
}
# the wires at b9 (right of x = 700; the bench's own stand far to the left) that stand on
# nothing: neither end on another wire, on a pin of b9 or on a label
proc loose {} {
    set ws {} ; set o {}
    foreach w [wl] { lassign [split $w ,] a b c d ; if {$a >= 700 && $c >= 700} { lappend ws $w } }
    set pins {}
    lassign [at_of b9] bx by
    foreach {dx dy} {-150 -40 -150 -20 -150 0 -150 20 -150 40 150 -40} { lappend pins [list [expr {$bx + $dx}] [expr {$by + $dy}]] }
    foreach y {260 280 300 320 340} { lappend pins [list 790 $y] }
    # the label on Z, where it stands now: it goes with Z, so its place is read from the sheet
    # (it went with Z before issue 2397 too: that issue takes out the wire that was left where
    # the label had stood, not the label); a scene with no label on Z has none
    if {[at_of l96] ne {GONE}} { lappend pins [at_of l96] }
    foreach w $ws {
        lassign [split $w ,] a b c d
        set held 0
        foreach {x y} [list $a $b $c $d] {
            foreach q $pins { lassign $q qx qy ; if {$qx == $x && $qy == $y} { set held 1 } }
            foreach v $ws { if {$v ne $w && [on_wire $v $x $y]} { set held 1 } }
        }
        lassign [split $w ,] a b c d
        foreach v $ws { if {$v ne $w} { lassign [split $v ,] e f g h ; if {[on_wire $w $e $f] || [on_wire $w $g $h]} { set held 1 } } }
        if {!$held} { lappend o $w }
    }
    return $o
}
# how many closed loops the wires make: the wires (one more for each end of another wire
# that stands inside a wire), less the places where wires end, plus the pieces of copper
proc loops {} {
    set ws [wl] ; set e [llength $ws] ; array set vert {} ; set n 0
    foreach w $ws {
        lassign [split $w ,] a b c d
        set vert($a,$b) 1 ; set vert($c,$d) 1
        set comp($w) [incr n]
    }
    foreach w $ws {
        lassign [split $w ,] a b c d
        array unset inside
        foreach v $ws {
            if {$v eq $w} { continue }
            lassign [split $v ,] p q r s
            foreach {x y} [list $p $q $r $s] {
                if {[on_wire $w $x $y]} {
                    if {!(($x == $a && $y == $b) || ($x == $c && $y == $d))} { set inside($x,$y) 1 }
                    set from $comp($v) ; set to $comp($w)
                    if {$from != $to} { foreach u $ws { if {$comp($u) == $from} { set comp($u) $to } } }
                }
            }
        }
        incr e [array size inside]
    }
    array set cs {} ; foreach w $ws { set cs($comp($w)) 1 }
    expr {$e - [array size vert] + [array size cs]}
}
# The lines of the END's trace that say which wire the step for a moved pin's feed took, for
# the move that was made: each as `x1 y1 x2 y2` of the wire before it was laid anew.
proc feeds {steps} {
    set f [file join $::scratch feeds_2326.trace]
    xschem fluid_trace start $f
    set rc [catch {uplevel #0 $steps} e]
    update idletasks
    xschem fluid_trace stop
    set t [rbin $f]
    file delete $f
    if {$rc} { error $e }
    set i [string last {what=END} $t]
    if {$i < 0} { return {no END in the trace} }
    set o {}
    foreach l [split [string range $t $i end] \n] {
        if {[regexp {bodycross: feed \[([-0-9. ]+)\] of moved pin} $l -> w]} { lappend o $w }
    }
    return $o
}
# the wires of the sheet that are not wires of the five left pins: left in ::LEAD26
proc block_lead_alone {ws} {
    set o {}
    foreach w $ws { lassign [split $w ,] a b c d ; if {$a >= 1100 && $c >= 1100} { lappend o $w } }
    set ::LEAD26 [lsort $o]
}
# One scene of b9: the shape drawn, the steps made. Answers where b9 stands, whether copper
# joins the pin (as it stands after the steps) to the free end, whether the free end is still
# the end of a wire, the wires that stand on nothing, the closed loops, what the Command
# window was told about a removed wire, then whether `u` gives the wires of before the steps
# in ONE step with b9 back at its place, and `U` the wires of after them.
proc bscene {what steps pdx pdy fx fy} {
    begin_case ; profile user
    block $what
    set ::W0 [wl]
    uplevel #0 $steps ; update idletasks
    set ::W1 [wl]
    lassign [at_of b9] bx by
    set o [list [at_of b9] [joined [expr {$bx + $pdx}] [expr {$by + $pdy}] $fx $fy] [has_end $fx $fy] [loose] [loops] [said]]
    ukey ; lappend o [expr {[wl] eq $::W0 && [at_of b9] eq {1000 300}}]
    Ukey ; lappend o [expr {[wl] eq $::W1}]
    return $o
}
# the net of each of b9's six pins, as the netlist names it
proc nets9 {} { lrange [xschem instance_nodemap b9] 1 end }
# One scene of b9 with wires picked beside it: b9 picked by a click, a wire at each place of
# `picks` by a Shift-click, then the steps. Answers how many things were selected, where b9
# stands, whether copper joins Z (as it stands after the steps) to the free end named, whether
# that is still the end of a wire, the wires that stand on nothing, the closed loops, what the
# Command window was told about a removed wire, whether b9's pins are on the nets of before,
# then whether `u` gives the wires of before the steps in ONE step with b9 back at its place,
# and `U` the wires of after them. ::NETS9 the nets of b9's pins after the steps.
proc bscene_sel {what picks steps fx fy} {
    begin_case ; profile user
    block $what
    set ::W0 [wl] ; set n0 [nets9]
    clickat 1000 300
    foreach {x y} $picks { shift_click $x $y }
    set ns [nsel]
    uplevel #0 $steps ; update idletasks
    set ::W1 [wl] ; set ::NETS9 [nets9]
    lassign [at_of b9] bx by
    set o [list $ns [at_of b9] [joined [expr {$bx + 150}] [expr {$by - 40}] $fx $fy] [has_end $fx $fy] [loose] [loops] [said] [expr {$::NETS9 eq $n0}]]
    ukey ; lappend o [expr {[wl] eq $::W0 && [at_of b9] eq {1000 300}}]
    Ukey ; lappend o [expr {[wl] eq $::W1}]
    return $o
}
group D {
    foreach {tag what steps pdx pdy fx fy at words} {
        D1 z_down  {dragby 1000 300 0 20}    150 -40 1150 340 {1000 320} {a label on Z and the tail from Z straight down along the box's side; b9 dragged 20 down, towards the tail's free end}
        D2 z_down  {clickat 1000 300 ; mkeyby 1000 300 0 20} 150 -40 1150 340 {1000 320} {the same, b9 picked by a click and moved by the key `m` and a click 20 below}
        D3 z_right {dragby 1000 300 0 20}    150 -40 1230 260 {1000 320} {a label on Z and the tail from Z to the right; b9 dragged 20 down, across the tail}
        D4 z_down  {dragby 1000 300 20 20}   150 -40 1150 340 {1020 320} {a label on Z and the tail straight down; b9 dragged 20 to the right and 20 down in one drag}
        D5 z_left  {dragby 1000 300 -20 -20} 150 -40 1070 260 {980 280}  {a label on Z and the tail from Z to the left; b9 dragged 20 to the left and 20 up in one drag}
        D6 a0_up   {dragby 1000 300 -20 -20} -150 -40 850 180 {980 280}  {the tail from the uppermost left pin straight up; b9 dragged 20 to the left and 20 up in one drag}
        D7 a4_down {dragby 1000 300 20 20}   -150 40 850 420  {1020 320} {the tail from the lowest left pin straight down; b9 dragged 20 to the right and 20 down in one drag}
        D8 z_bent  {dragby 1000 300 0 20}    150 -40 1230 200 {1000 320} {a label on Z and a tail of two wires, to the right and then up; b9 dragged 20 down}
    } {
        set r [bscene $what $steps $pdx $pdy $fx $fy]
        check "B2326-$tag (the user's settings) the block b9, a wire on each of its five left pins, $words: b9 is there, copper joins the pin to the free end, which is still the end of a wire; no wire is left standing on nothing, the wires close no loop, the Command window is told nothing about a removed wire; `u` gives the wires of before in one step, `U` those of after" \
            $r [list $at 1 1 {} 0 {} 1 1]
        tidy
    }
    # which wire the step for a moved pin's feed lays anew: the lead from the label, never the tail
    begin_case ; profile user
    block z_down
    set fd [feeds {dragby 1000 300 0 20}]
    check "B2326-D9 (the user's settings) the label on Z and the tail straight down, b9 dragged 20 down: of the wires at Z, the one that the END lays anew round the box's corner is the lead from the label (1150,260 .. 1150,280), not the tail (1150,280 .. 1150,340); read off the END's own trace" \
        [list [expr {[lsearch -exact $fd {1150 260 1150 280}] >= 0}] [expr {[lsearch -exact $fd {1150 280 1150 340}] >= 0}]] {1 0}
    tidy
    # what is as before: with nothing but the tail at Z the tail is the pin's only wire
    set r [bscene z_only {dragby 1000 300 0 20} 150 -40 1150 340]
    check "B2326-D10 (the user's settings) the tail straight down from Z and NO label there, b9 dragged 20 down: as before, copper joins Z to the free end, which is still the end of a wire; nothing loose, no loop, nothing said; `u` and `U` as they should be" \
        $r {{1000 320} 1 1 {} 0 {} 1 1}
    tidy
    # what is as before: the label's lead with no tail beside it
    begin_case ; profile user
    block bare
    xschem instance devices/lab_pin 1150 260 2 0 {name=l96 lab=XZ}
    xschem unselect_all ; xschem set_modify 0
    set w0 [wl]
    dragby 1000 300 0 20
    set w1 [wl]
    set r [list [at_of b9] [joined 1150 280 1150 260] [loose] [loops]]
    ukey ; lappend r [expr {[wl] eq $w0}]
    block_lead_alone $w1
    check "B2326-D11 (the user's settings) the label on Z and NO tail, b9 dragged 20 down: as before, the END lays a lead from the label round the box's corner to Z (three wires: 10 out, 20 down, 10 back); nothing loose, no loop; `u` gives the wires of before" \
        [list $r $::LEAD26] {{{1000 320} 1 {} 0 1} {1150,260,1160,260 1150,280,1160,280 1160,260,1160,280}}
    tidy
    # one key further on: a second drag of the same kind, then the tail picked and deleted
    begin_case ; profile user
    block z_down
    set w0 [wl]
    dragby 1000 300 0 20
    dragby 1000 320 0 20
    set r [list [at_of b9] [joined 1150 280 1150 340] [has_end 1150 340] [loose] [loops]]
    tidy
    clickat 1150 330
    lappend r [nsel]
    delkey
    lappend r [has_end 1150 340] [has_end 1150 260]
    ukey ; lappend r [has_end 1150 340]
    ukey ; lappend r [expr {[wl] eq $w0 && [at_of b9] eq {1000 300}}]
    check "B2326-D12 (the user's settings) one key further on: the label and the tail straight down, b9 dragged 20 down and then 20 down again. The second drag is refused since issue 2352 (it would leave pins of b9 on other nets): b9 stands where the first drag left it, copper still joins Z to the free end, nothing loose, no loop; a click on the tail picks one wire, the Delete key removes it (the free end is no wire's end any more) and no wire ends on the place the label stood on before the first drag (the label went with Z; issue 2397); `u` brings the tail back, and ONE more `u` the sheet of before the first drag (the refused drag left no step)" \
        $r {{1000 320} 1 1 {} 0 1 0 0 1 1}
    tidy
    # two tails and nothing else at Z: neither is the pin's feed
    set r [bscene z_two {dragby 1000 300 0 20} 150 -40 1150 340]
    check "B2326-D13 (the user's settings) two tails from Z, straight down and to the right, and NO label there, b9 dragged 20 down: copper joins Z to the free end of each, and each free end is still the end of a wire; nothing loose, no loop, nothing said; `u` and `U` as they should be" \
        [list $r [joined 1150 280 1230 260] [has_end 1230 260]] {{{1000 320} 1 1 {} 0 {} 1 1} 1 1}
    tidy
    # a tail with a branch: what hangs on the pin and leads to free ends only
    set r [bscene z_branch {dragby 1000 300 0 20} 150 -40 1150 340]
    check "B2326-D16 (the user's settings) the label on Z, the tail straight down and a branch from the inside of the tail to the right, to a free end of its own; b9 dragged 20 down: copper joins Z to the free end of the tail and to the free end of the branch, and each is still the end of a wire; nothing loose, no loop, nothing said; `u` and `U` as they should be" \
        [list $r [joined 1150 280 1230 300] [has_end 1230 300]] {{{1000 320} 1 1 {} 0 {} 1 1} 1 1}
    tidy
    # other distances along the row of the pins, up and down
    set o {}
    foreach what {z_down z_right z_bent z_branch} {
        lassign [dict get {z_down {1150 340} z_right {1230 260} z_bent {1230 200} z_branch {1150 340}} $what] fx fy
        foreach dy {40 60 -20 -40} {
            set r [bscene $what [list dragby 1000 300 0 $dy] 150 -40 $fx $fy]
            if {$dy == 40} {
                # two pitches down: the END would carry two labels onto slanted wires, off their nets: refused
                if {[lindex $r 0] ne {1000 300} || $::W1 ne $::W0 || [lrange $r 1 5] ne {1 1 {} 0 {}}} { lappend o [list $what $dy $r] }
            } elseif {[lrange $r 1 7] ne {1 1 {} 0 {} 1 1}} { lappend o [list $what $dy [lrange $r 1 7]] }
            tidy
        }
    }
    check "B2326-D18 (the user's settings) the label on Z and the tail (straight down, to the right, of two legs, with a branch), b9 dragged 60 down and 20 and 40 up, each from the shape as drawn: in every one of the twelve copper joins Z to the free end, which is still the end of a wire, nothing is left on nothing, no loop, nothing said, `u` and `U` as they should be; and dragged 40 down, which is refused since issue 2352 (two pins of b9 would leave their nets): in every one of the four b9 stands where it was, the wires are those of before, the tail is as drawn, nothing said about a removed wire (the list names the ones that are not so)" \
        $o {}
    # what is as before: a ring at the pin has no free end and is no run the user left free
    begin_case ; profile user
    block z_ring
    set w0 [wl]
    dragby 1000 300 0 20
    block_lead_alone [wl]
    set r [list [at_of b9] $::LEAD26 [loose] [loops]]
    ukey ; lappend r [expr {[wl] eq $w0}]
    check "B2326-D17 (the user's settings) the label on Z and a ring of four wires that leaves Z to the right and comes back to it from below; b9 dragged 20 down: AS BEFORE (an older fault that this suite does not cure: the issue's Limits name it) the ring is taken for copper of the net, its first wire is laid anew to the label and the rest is removed: what is left at Z is the lead and the new route round the box's corner, which close one small loop; `u` gives the wires of before" \
        $r {{1000 320} {1150,260,1150,280 1150,260,1160,260 1150,280,1160,280 1160,260,1160,280} {} 1 1}
    tidy
    # what is as before: a tail whose own free end is the nearest place outside the box
    begin_case ; profile user
    block z_up
    set w0 [wl]
    dragby 1000 300 0 -20
    block_lead_alone [wl]
    set r [list [at_of b9] [joined 1150 240 1150 180] [has_end 1150 180] [loose] [loops] $::LEAD26]
    ukey ; lappend r [expr {[wl] eq $w0}]
    check "B2326-D14 (the user's settings) the label on Z and the tail from Z straight UP along the box's side, b9 dragged 20 up, towards the tail's free end (the label is under the box then, and the tail's own free end is the nearest place outside it): as before, the tail is the wire that is laid anew, round the box's corner to its own free end, and the label goes with Z, with no wire left to the place it stood on (issue 2397); nothing loose, no loop; `u` gives the wires of before" \
        $r {{1000 280} 1 1 {} 0 {1150,180,1160,180 1150,240,1160,240 1160,180,1160,240} 1}
    tidy
    # what is as before: copper of the pin's net that the box lands on is no run the user left free
    begin_case ; profile user
    block z_under
    set w0 [wl]
    set under {900,380,1000,380 1000,360,1000,380 1000,360,1100,360}
    set r [list [lmap w $under {expr {[lsearch -exact $w0 $w] >= 0}}]]
    dragby 1000 300 0 60
    set w1 [wl]
    lappend r [at_of b9] [lmap w $under {expr {[lsearch -exact $w1 $w] >= 0}}] [joined 1150 320 1150 260]
    ukey ; lappend r [expr {[wl] eq $w0}]
    check "B2326-D15 (the user's settings) the label on Z and, below the box, three wires of Z's net end to end between two more labels of that net; b9 dragged 60 down, onto them (40 down, the distance of this row before issue 2352, is refused now: row D18): as before, the END removes all three as copper of the net that lies under the moved box (when the first is gone the next one's end stands on nothing, but another wire met that end when the move began: it is no run the user left free), and copper joins Z to its label; `u` gives the wires of before" \
        $r {{1 1 1} {1000 360} {0 0 0} 1 1}
    tidy
    # the tail picked together with its device: it goes with the selection, its free end too;
    # b9's six pins are read against the nets of the sheet as it was before the steps
    foreach {tag steps at fx fy words} {
        D19 {dragby 1000 300 0 20}   {1000 320} 1230 280 {dragged 20 down}
        D21 {mkeyby 1000 300 0 20}   {1000 320} 1230 280 {moved by the key `m` and a click 20 below}
        D22 {dragby 1000 300 20 20}  {1020 320} 1250 280 {dragged 20 to the right and 20 down in one drag}
    } {
        set r [bscene_sel z_right {1200 260} $steps $fx $fy]
        check "B2326-$tag (the user's settings) the label on Z and the tail from Z to the right; b9 picked by a click and the tail by a Shift-click (two things selected), $words: b9 is there and the tail went with it: copper joins Z to the tail's free end where the move took it, which is still the end of a wire; no wire is left standing on nothing, the wires close no loop, the Command window is told nothing about a removed wire; b9's six pins are on the nets they had before the steps; `u` gives the wires of before in one step, `U` those of after" \
            $r [list 2 $at 1 1 {} 0 {} 1 1 1]
        tidy
    }
    # 40 down, two pitches: the END would carry two labels onto slanted wires, off their nets,
    # and the move is refused (issue 2352): the block and the tail stay
    set r [bscene_sel z_right {1200 260} {dragby 1000 300 0 40} 1230 260]
    check "B2326-D20 (the user's settings) the same, dragged 40 down: the move is refused since issue 2352 (two pins of b9 would leave their nets): two things were selected, b9 stands where it was, the wires are those of before, copper joins Z to the tail's free end where it was, which is still the end of a wire; no wire is left standing on nothing, no loop, the Command window is told nothing about a removed wire, and b9's six pins are on the nets they had" \
        [list [lrange $r 0 7] [expr {$::W1 eq $::W0}]] {{2 {1000 300} 1 1 {} 0 {} 1} 1}
    tidy
    # the drawn tail NOT picked, and a second leg of it whose free end ALONE is picked (the
    # ends of wires that an area takes for a stretch: the Ctrl box) together with b9: the leg's
    # end goes with the selection, the run stays copper from Z to that end
    begin_case ; profile user
    block z_right
    xschem wire 1230 260 1230 320
    xschem unselect_all ; xschem set_modify 0 ; update idletasks
    set n0 [nets9]
    xschem select_inside 1220 310 1240 330 stretch
    set ns0 [nsel]
    shift_click 1000 300
    set ns [nsel]
    dragby 1000 300 0 20
    set r [list $ns0 $ns [at_of b9] [joined 1150 280 1230 340] [has_end 1230 340] [loose] [said] [expr {[nets9] eq $n0}]]
    check "B2326-D26 (the user's settings) the label on Z, the tail from Z to the right and a second leg from its far end 60 down to a free end; that free end ALONE is picked (the end of a wire that an area takes for a stretch) and b9 by a Shift-click (two things selected), dragged 20 down: b9 is there, copper joins Z to the leg's free end where the move took it (1230,340), which is the end of a wire; no wire is left standing on nothing, the Command window is told nothing about a removed wire, b9's six pins are on the nets they had" \
        $r {1 2 {1000 320} 1 1 {} {} 1}
    tidy
    # a run of three wires from Z that ends on another device's pin is copper of the net, no
    # run the user left free: the question walks past the first wire
    begin_case ; profile user
    block z_right
    xschem wire 1230 260 1230 200 ; xschem wire 1230 200 1300 200
    xschem instance devices/res 1300 230 0 0 {name=r7 value=1k}
    xschem unselect_all ; xschem set_modify 0 ; update idletasks
    set n0 [nets9] ; set w0 [wl]
    set fd [feeds {dragby 1000 300 0 20}]
    block_lead_alone [wl]
    set r [list [at_of b9] [joined 1150 280 1300 200] [loose] [expr {[nets9] eq $n0}] [lindex [xschem instance_nodemap r7] 2] $fd $::LEAD26]
    ukey ; lappend r [expr {[wl] eq $w0}]
    check "B2326-D27 (the user's settings) the label on Z and a run of three wires from Z (to the right, up, to the right) that ends on the upper pin of a resistor; b9 dragged 20 down: the run is copper of the net and no run the user left free (a pin stands on its third wire): copper joins Z to the resistor's pin, which is on Z's net as before, nothing is left on nothing, b9's six pins are on the nets they had; the END lays no wire of it anew round the box (no feed is named in its trace) and takes the run along as copper: its first wire goes down with Z (1150,280 .. 1230,280), its second reaches down to it, the label goes with Z and no wire is left to the place it stood on (issue 2397); `u` gives the wires of before" \
        $r {{1000 320} 1 {} 1 XZ {} {1150,280,1230,280 1230,200,1230,280 1230,200,1300,200} 1}
    tidy
    # the same for other tails and other picks, 20 down and 20 up
    set o {}
    foreach {what picks fx fy moves} {
        z_down   {1150 330}          1150 340 1
        z_bent   {1200 260 1230 230} 1230 200 1
        z_bent   {1200 260}          1230 200 0
        z_branch {1150 330 1200 300} 1150 340 1
    } {
        foreach dy {20 -20} {
            set r [bscene_sel $what $picks [list dragby 1000 300 0 $dy] $fx [expr {$fy + $moves * $dy}]]
            if {[lrange $r 2 9] ne {1 1 {} 0 {} 1 1 1}} { lappend o [list $what $picks $dy [lrange $r 2 9]] }
            tidy
        }
    }
    check "B2326-D23 (the user's settings) the label on Z and a tail (straight down; of two legs, both picked; of two legs, the first picked alone: its free end stays where it is; with a branch, both wires picked), b9 picked by a click and the wires named by a Shift-click each, dragged 20 down and 20 up: in every one of the eight copper joins Z to the tail's free end, which is still the end of a wire, nothing is left on nothing, no loop, nothing said, b9's pins on the nets of before, `u` and `U` as they should be (the list names the ones that are not so)" \
        $o {}
    # the tail picked with its device, its far end on ANOTHER wire before the move
    begin_case ; profile notrim
    block z_onto
    set w0 [wl]
    clickat 1000 300 ; shift_click 1200 260
    set ns [nsel]
    dragby 1000 300 0 20
    set w1 [wl]
    set r [list $ns [at_of b9] [joined 1150 280 1230 280] [has_end 1230 280] [expr {[lsearch -exact $w1 {1230,250,1230,280}] >= 0}] [loose] [loops] [said]]
    ukey ; lappend r [expr {[wl] eq $w0 && [at_of b9] eq {1000 300}}]
    check "B2326-D25 (autotrim off) the label on Z, the tail from Z to the right, and a short upright wire on whose inside the tail's far end stands; b9 picked by a click and the tail by a Shift-click (two things selected), dragged 20 down: b9 is there and the tail went with it; the upright wire reaches down to the tail's far end where the move took it (1230,250 .. 1230,280), copper joins Z to that end, which is the end of a wire; no wire is left standing on nothing, no loop, the Command window is told nothing about a removed wire; `u` gives the wires of before in one step" \
        $r {2 {1000 320} 1 1 1 {} 0 {} 1}
    tidy
    # a wire label on the inside of the tail: the tail is kept, and the label stays on it
    begin_case ; profile user
    block z_named
    set w0 [wl] ; set n0 [nets9]
    dragby 1000 300 0 20
    set w1 [wl]
    lassign [at_of l99] lx ly
    set r [list [at_of b9] [joined 1150 280 1230 260] [has_end 1230 260] [joined 1150 280 $lx $ly] [loose] [loops] [said] [expr {[nets9] eq $n0}]]
    ukey ; lappend r [expr {[wl] eq $w0 && [at_of b9] eq {1000 300} && [at_of l99] eq {1190 260}}]
    Ukey ; lappend r [expr {[wl] eq $w1}]
    check "B2326-D24 (the user's settings) the label on Z, the tail from Z to the right and a wire label of the same net on the inside of the tail; b9 dragged 20 down: the tail is kept as a run the user left free (the wire label's pin stood on the tail as it was drawn; it is not on the slanted wire that the END's last route made of it, where the pins are asked): copper joins Z to the free end, which is still the end of a wire, and to the place of the wire label; nothing loose, no loop, nothing said, b9's pins on the nets of before; `u` gives the wires of before in one step with b9 and the wire label back at their places, `U` the wires of after" \
        $r {{1000 320} 1 1 1 {} 0 {} 1 1 1}
    tidy
}

# ---------------------------------------------------------------- P: the sentence
if {!$GUI} {
    puts "skip: B2326-P1 B2326-P2 B2326-P3 B2326-P4 B2326-P5 B2326-P6 -- the sentence of the pass is said in the Command window, which is told nothing with no display; the rows run on a display"
} else {
    group P {
        set r [scene user label_tail {dragby 800 300 20 0} {880 270} 0]
        check "B2326-P1 the label and the tail, R9 dragged 20 to the right in two steps: the Command window is told NOTHING about a removed wire (before, `auto-removed 1 redundant wire after move` three times), and the tail is there" \
            [list $::SAID $r] {{} {{820 300} 1}}
        tidy
        set r [scene user wire_tail {dragvia {{800 300} {810 300} {820 300} {810 300} {800 300}}} {880 270} 0]
        check "B2326-P2 the second wire and the tail, R9 dragged out by two grid steps and back, released where it was pressed: the Command window is told nothing (before, the sentence four times for a drag that removed nothing in the end), the wires are as before the drag" \
            [list $::SAID $r [expr {$::W1 eq $::W0}]] {{} {{800 300} 1} 1}
        tidy
        set r [scene user label_tail {dragby 800 300 20 20} {880 270} 0]
        check "B2326-P3 the label and the tail, R9 dragged 20 to the right and 20 down in one drag: the Command window is told nothing (before, the sentence once, though the tail was there at the end), and the tail is there" \
            [list $::SAID $r] {{} {{820 320} 1}}
        tidy
        set r [scene notrim other_copper {clickat 800 300 ; shift_click 880 320 ; mkeyby 800 300 20 0} {880 270} 0]
        check "B2326-P4 (autotrim off) the wire whose far end stands on a second wire that moves away with R9 (group S), moved by the key `m` and a click 20 to the right: the wire is removed and the Command window is told so ONCE, in these words (before, three times)" \
            [list $::SAID $r] {{{auto-removed 1 redundant wire after move}} {{820 300} 0}}
        tidy
        set r [scene notrim other_copper {clickat 800 300 ; shift_click 880 320 ; dragby 800 300 -20 0} {880 270} 0]
        check "B2326-P5 (autotrim off) the same, dragged 20 to the left in two steps: removed, and said once (before, three times)" \
            [list $::SAID $r] {{{auto-removed 1 redundant wire after move}} {{780 300} 0}}
        tidy
        set r [scene notrim other_copper {clickat 800 300 ; shift_click 880 320 ; dragvia {{800 300} {810 300} {820 300} {810 300} {800 300}}} {880 270} 0]
        check "B2326-P6 (autotrim off) the same, dragged out by two grid steps and back: nothing is removed in the end (the wires are as before the drag) and the Command window is told nothing" \
            [list $::SAID $r [expr {$::W1 eq $::W0}]] {{} {{800 300} 1} 1}
        tidy
    }
}

# ---------------------------------------------------------------- L: the session log
# the end of a session as a designer has it: where R9 is, the wires, what is selected
set ENDED_DEV R9
proc ended {} { list [at_of $::ENDED_DEV] [wl] [selnames] [nsel] }
# A fresh xschem on the bench as saved for this row (its file on the start line), the user's
# settings, the lines given through replay_action_log, its end written to a file.
proc fresh_replay {bench lines} {
    set out [file join $::scratch fresh_2326.out]
    set pr  [file join $::scratch fresh_2326.tcl]
    set rc  [file join $::scratch fresh_2326_rc]
    set lf  [file join $::scratch fresh_2326.log]
    set er  [file join $::scratch fresh_2326.err]
    file delete $out
    wfile $lf [join $lines \n]
    wfile $rc "set XSCHEM_LIBRARY_DEFS {$::XSCHEM_LIBRARY_DEFS}\nset library_registry_defs_only 1\nset XSCHEM_LIBRARY_PATH {}\nset no_recent_files 1\nset startup_quiz 0\nset autosave_backup 0\nset netlist_dir {$::netlist_dir}"
    set t {}
    foreach p {idx has at_of wl selnames nsel ended user_settings} { append t [list proc $p [info args $p] [info body $p]] \n }
    append t [list set ::ENDED_DEV $::ENDED_DEV] \n
    append t "user_settings ; set ::autosave_backup 0 ; set ::escape_deselects 0\n"
    append t "xschem zoom_full ; update idletasks\n"
    append t "set rc \[catch {replay_action_log [list $lf]} err\]\n"
    append t "update idletasks\n"
    append t "set f \[open [list $out] w\] ; puts \$f \[list raised \$rc end \[ended\]\] ; close \$f\n"
    append t "xschem set_modify 0\ncatch {xschem exit closewindow force}\nexit\n"
    wfile $pr $t
    catch {exec timeout 150 [info nameofexecutable] --nolog --rcfile $rc --script $pr $bench >& $er}
    set r {raised nofile end {}}
    if {[file exists $out]} { set r [string trim [rbin $out]] }
    file delete $out $pr $rc $lf $er
    return $r
}
group L {
    if {[logfile] eq {}} {
        puts "skip: B2326-L1 B2326-L2 B2326-L3 the lines of the session log given again in a fresh xschem -- the log is off here (--nolog); the rows run with --logdir and on the display lane of the full regression"
    } else {
        # the label and the tail, saved as a bench of this row's own in the scratch folder
        set L26 [file join $::scratch tail_2326.sch]
        begin_case
        shape label_tail
        xschem saveas $L26 schematic
        xschem zoom_full ; update idletasks
        xschem log_action {# start of the steps}
        set n0 [logsize]
        dragby 800 300 20 0
        update idletasks
        set sess [ended]
        set j [joined {*}[pin9] 880 270]
        xschem log_action {# end of the steps}
        set lines {}
        foreach l [loggained $n0] { if {$l ne {# end of the steps}} { lappend lines $l } }
        tidy
        set fr [fresh_replay $L26 $lines]
        set fend {} ; set frc nofile
        catch { set fend [dict get $fr end] ; set frc [dict get $fr raised] }
        file delete $L26 [file join $::scratch tail_2326~.sch]
        check "B2326-L1 in two processes: the label and the tail saved as a bench, R9 dragged 20 to the right: the log gains the press's line and the move's (`xschem select_at`, `xschem move_objects 20 0 ...`); the session ends with R9 there and copper joining its pin to the free end, and the lines given again in a fresh xschem end alike, wire for wire (the lines: $lines)" \
            [list [llength $lines] [string match {xschem select_at *} [lindex $lines 0]] [string match {xschem move_objects 20 0 *} [lindex $lines 1]] [lindex $sess 0] $j [expr {$sess eq $fend}] $frc] {2 1 1 {820 300} 1 1 0}
        # the block dragged by the pitch of its pins: the END's last route, the lines given again
        set L26 [file join $::scratch block_2326.sch]
        begin_case ; profile user
        block z_down
        xschem saveas $L26 schematic
        xschem zoom_full ; update idletasks
        xschem log_action {# start of the steps}
        set n0 [logsize]
        dragby 1000 300 0 20
        update idletasks
        set ::ENDED_DEV b9
        set sess [ended]
        set j [joined 1150 280 1150 340]
        xschem log_action {# end of the steps}
        set lines {}
        foreach l [loggained $n0] { if {$l ne {# end of the steps}} { lappend lines $l } }
        tidy
        set fr [fresh_replay $L26 $lines]
        set ::ENDED_DEV R9
        set fend {} ; set frc nofile
        catch { set fend [dict get $fr end] ; set frc [dict get $fr raised] }
        file delete $L26 [file join $::scratch block_2326~.sch]
        check "B2326-L2 in two processes: the block b9 with the label on Z and the tail straight down saved as a bench, b9 dragged 20 down (the END's last route): the log gains the press's line and the move's (`xschem select_at`, `xschem move_objects 0 20 ...`); the session ends with b9 there and copper joining Z to the free end, and the lines given again in a fresh xschem end alike, wire for wire (the lines: $lines)" \
            [list [llength $lines] [string match {xschem select_at *} [lindex $lines 0]] [string match {xschem move_objects 0 20 *} [lindex $lines 1]] [lindex $sess 0] $j [expr {$sess eq $fend}] $frc] {2 1 1 {1000 320} 1 1 0}
        # the same block, its tail picked with it by a Shift-click: the lines given again
        set L26 [file join $::scratch blocksel_2326.sch]
        begin_case ; profile user
        block z_right
        xschem saveas $L26 schematic
        xschem zoom_full ; update idletasks
        xschem log_action {# start of the steps}
        set n0 [logsize]
        clickat 1000 300 ; shift_click 1200 260
        set ns [nsel]
        dragby 1000 300 0 20
        update idletasks
        set ::ENDED_DEV b9
        set sess [ended]
        set j [joined 1150 280 1230 280]
        xschem log_action {# end of the steps}
        set lines {}
        foreach l [loggained $n0] { if {$l ne {# end of the steps}} { lappend lines $l } }
        tidy
        set fr [fresh_replay $L26 $lines]
        set ::ENDED_DEV R9
        set fend {} ; set frc nofile
        catch { set fend [dict get $fr end] ; set frc [dict get $fr raised] }
        file delete $L26 [file join $::scratch blocksel_2326~.sch]
        check "B2326-L3 in two processes: the block b9 with the label on Z and the tail to the right saved as a bench, b9 picked by a click and the tail by a Shift-click (two things selected), b9 dragged 20 down: the session ends with b9 there and copper joining Z to the tail's free end where the move took it, the log gains the click's line, the Shift-click's (`xschem select_at ... add`) and the move's (`xschem move_objects 0 20 ...`), and the lines given again in a fresh xschem end alike, wire for wire and with the same things selected (the lines: $lines)" \
            [list $ns [llength $lines] [string match {xschem select_at *} [lindex $lines 0]] [string match {xschem select_at * add *} [lindex $lines 1]] [string match {xschem move_objects 0 20 *} [lindex $lines 2]] [lindex $sess 0] $j [expr {$sess eq $fend}] $frc] {2 3 1 1 1 {1000 320} 1 1 0}
    }
}

file delete $BLK26
door_lib_end
set ::escape_deselects $ESC0
finish
