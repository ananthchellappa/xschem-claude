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
    set k2 [list [has R9] [has_end 880 270] [joined 800 270 880 270]]
    ukey
    check "B2326-K2 the same by the key `m` and a click: R9 ALONE is selected after it (one thing, no wire); the Delete key takes R9 and no copper (the tail's free end is still an end of a wire, and copper joins the label's pin to it); `u`: R9 is back, 20 to the right, copper joins its pin to the free end" \
        [list $r $k1 $k2 [list [has R9] [at_of R9] [joined {*}[pin9] 880 270]]] {{{820 300} 1} {R9 1} {0 1 1} {1 {820 300} 1}}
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
            R3 -20 {820 280} {20 to the right and 20 up: three routes, none of them clean, and the result of the second put back} {{0 2 0} {1 1 0} {2 1 0} second} {the first and the third route}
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
    }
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
proc ended {} { list [at_of R9] [wl] [selnames] [nsel] }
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
        puts "skip: B2326-L1 the lines of the session log given again in a fresh xschem -- the log is off here (--nolog); the row runs with --logdir and on the display lane of the full regression"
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
    }
}

door_lib_end
set ::escape_deselects $ESC0
finish
