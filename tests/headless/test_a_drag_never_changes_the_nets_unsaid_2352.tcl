# test_a_drag_never_changes_the_nets_unsaid_2352.tcl -- issue 2352: a drag, a move by the key
# `m`, or a flip in the middle of a drag that would put a pin on another net, or take it off
# the net it was on, is either made with every pin on the net it had, or refused with the
# sheet, the selection and the undo list as they were at the press, and a sentence
# (doc/claude/issues/2352-*.md).
#
# The user's steps (the Cadence keys, fluid editing on): a block whose pins stand one grid
# pitch apart, a wire from each to a net label, is dragged by that pitch, and then dragged
# by it once more. The END of the move (move_objects(), src/move.c) lays the wires three
# ways and keeps the second when none of the three leaves the pins on their nets; its last
# check (fluid_check_move_invariants()) counted the pins of one device that had come onto
# one net, and could take the move back only with the sheet it had put aside before the
# move, which it did not put aside for a move whose press had found a pin on another
# device's pin or on a wire (connect_by_kissing(), src/actions.c). So the second drag stood
# with two of the block's pins on a neighbour's net and nothing said. A pin that only left
# its net was counted and never refused.
#
#   T*  the block dragged by the pitch of its pins, twice: the second drag, by the pointer
#       and by the key `m`; one key further on (`u`, `U`); the way round that works
#   S*  the block with a wire drawn from one of its left pins into its own box, dragged once
#   F*  the block flipped in the middle of a drag
#   N*  a net label that stands where its wire meets another, dragged along its wire
#   R*  the block with nothing on its right pin, dragged by two pitches at once
#   W*  a wire picked together with the block: laid by the drag on a wire of another net;
#       flipped with the block in the middle of the drag
#   J*  a move refused because its route alone would join two nets
#   E*  a move that is made and took a wire drawn to a free end says so; one that kept it,
#       and one that is refused, say nothing of it
#   M*  a wire picked whole and dragged off the pin it ends on (a real pointer)
#   C*  what is as before: the first drag, a drag the END can route, the refusal switched
#       off, a move without the wires
#   P*  the same drags by a real pointer (with a display)
#   X*  a press in another window while a move is in hand, the put-down refused (a real
#       pointer, two windows)
#   B*  the status line's two short forms measured in pixels against the label that shows
#       them (with a display)
#   L*  the session log (with --logdir): a refused drag's lines given again in a fresh xschem
#
# Every row reads the net of EVERY pin of the sheet, as the netlist names it, before the
# steps and after them. Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R15-B-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
# issue 2428: what a refusal's sentence names must not depend on how fast this machine is today
set ::fluid_trial_seconds 20
set suite_name drag_keeps_nets_2352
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
proc nsel {} { xschem get lastsel }
# a drag: pressed at x y, the pointer taken dx dy away in grid steps of 10, released there
proc dragby {x y dx dy} {
    press $x $y
    set n [expr {max(abs($dx), abs($dy)) / 10}] ; if {$n < 1} { set n 1 }
    for {set i 1} {$i <= $n} {incr i} { motion [expr {$x + $dx * $i / $n}] [expr {$y + $dy * $i / $n}] }
    release [expr {$x + $dx}] [expr {$y + $dy}]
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
# a drag with the key Shift-F pressed half way, the button still held
proc dragflip {x y dx dy} {
    press $x $y
    motion [expr {$x + $dx / 2}] [expr {$y + $dy / 2}]
    key 70 257
    motion [expr {$x + $dx}] [expr {$y + $dy}]
    release [expr {$x + $dx}] [expr {$y + $dy}]
}
# the same with a turn (Shift-R) where dragflip has the flip
proc dragturn {x y dx dy} {
    press $x $y
    motion [expr {$x + $dx / 2}] [expr {$y + $dy / 2}]
    key 82 257
    motion [expr {$x + $dx}] [expr {$y + $dy}]
    release [expr {$x + $dx}] [expr {$y + $dy}]
}
# a drag with the Control key held: the device goes without its wires
proc ctrldrag {x y dx dy} {
    lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 6 $sx $sy 0 0 0 4 ; xschem callback .drw 4 $sx $sy 0 1 0 4
    lassign [scr [expr {$x + $dx}] [expr {$y + $dy}]] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 6 $sx $sy 0 0 0 260 ; xschem callback .drw 5 $sx $sy 0 1 0 260 ; update idletasks
}

# b9, a block of this suite's own (its symbol is written into the scratch folder): a box 260
# wide and 100 high with five pins on its left side, one above the other and 20 apart, and
# one pin, Z, on its right side, level with the uppermost of the five. Placed in memory at
# 1000,300 the five stand at 850,260 .. 850,340 and Z at 1150,260. Each of the five has a
# wire 60 to the left, to a net label of its own (XL0 .. XL4), so b9 dragged by 20 up or
# down lands every one of them on the row of its neighbour's wire. What `what` adds:
#   kissed   a net label (XZ) directly on Z: the press finds a pin on another device's pin
#   bare     nothing at Z
#   inward   the label on Z, and a wire from the second left pin 80 to the right, into the
#            box, to a free end at 930,280
#   up       the label on Z, and a wire from the uppermost left pin straight up to a free
#            end at 850,180
#   right    the label on Z, and a wire from Z 80 to the right, to a free end at 1230,260
#   other    the label and the wire of `right`, and one pitch below it a wire of ANOTHER net
#            (1190,280 .. 1270,280) that ends on the upper pin of a resistor, r7
set BLK52 [file join $scratch blk_2352.sym]
wfile $BLK52 "v {xschem version=3.4.6 file_version=1.2}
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
proc block {what {rows {300 320 340 260 280}}} {
    foreach y $rows { xschem wire 790 $y 850 $y }
    xschem instance $::BLK52 1000 300 0 0 {name=b9}
    if {$what ne {bare}} { xschem instance devices/lab_pin 1150 260 2 0 {name=l96 lab=XZ} }
    foreach y $rows {
        set i [expr {($y - 260) / 20}]
        xschem instance devices/lab_pin 790 $y 0 0 "name=l8$i lab=XL$i"
    }
    switch -- $what {
        kissed  { }
        bare    { }
        inward  { xschem wire 850 280 930 280 }
        up      { xschem wire 850 260 850 180 }
        right   { xschem wire 1150 260 1230 260 }
        other   { xschem wire 1150 260 1230 260 ; xschem wire 1190 280 1270 280
                  xschem instance devices/res 1270 310 0 0 {name=r7 value=1k} }
        default { error "no block shape $what" }
    }
    xschem unselect_all ; xschem set_modify 0 ; xschem zoom_full ; update idletasks
    set ::CIW {}
}
# Two resistors, r8 at 1400,300 and r9 at 1600,300 (the upper pin of each 30 above its place),
# their upper pins joined by three wires: up from r8 to 1400,200, across to 1600,200, down to
# r9. The net label n9 (XN) stands on the corner at 1400,200, and a wire leads from that
# corner 80 to the left, to a free end: the label is where its upright wire meets a level run.
proc corner {} {
    xschem instance devices/res 1400 300 0 0 {name=r8 value=1k}
    xschem instance devices/res 1600 300 0 0 {name=r9 value=1k}
    xschem wire 1400 270 1400 200 ; xschem wire 1400 200 1600 200 ; xschem wire 1600 200 1600 270
    xschem instance devices/lab_pin 1400 200 0 0 {name=n9 lab=XN}
    xschem wire 1400 200 1320 200
    xschem unselect_all ; xschem set_modify 0 ; xschem zoom_full ; update idletasks
    set ::CIW {}
}
# where a press takes the device nm: a place of its box where the sheet's own test finds it
proc presspt {nm} {
    lassign [lrange [lindex [split [xschem instance_bbox $nm] \n] 0] 1 4] x1 y1 x2 y2
    foreach {fx fy} {0.5 0.5 0.7 0.5 0.3 0.5 0.5 0.3 0.5 0.7 0.3 0.3 0.7 0.7 0.15 0.5 0.85 0.5} {
        set x [expr {round(($x1 + ($x2 - $x1) * $fx) / 10.0) * 10}] ; set y [expr {round(($y1 + ($y2 - $y1) * $fy) / 10.0) * 10}]
        set o [xschem object_at $x $y]
        if {[lindex $o 0] eq {instance} && [xschem getprop instance [lindex $o 1] name] eq $nm} { return [list $x $y] }
    }
    error "no place to press $nm"
}
# the net of every pin of the sheet, as the netlist names it: one entry for each device, its
# name and then pin and net by turns. A net with an automatic name is given by the order in
# which the walk meets it, so that two sheets with the same pins on the same nets read alike.
proc nets {} {
    set o {} ; set n 0 ; array set auto {}
    for {set i 0} {$i < [xschem get instances]} {incr i} {
        set e {}
        foreach {pin net} [lrange [xschem instance_nodemap $i] 1 end] {
            if {[string match {#net*} $net]} {
                if {![info exists auto($net)]} { set auto($net) "auto[incr n]" }
                set net $auto($net)
            }
            lappend e $pin $net
        }
        lappend o [concat [list [lindex [xschem instance_nodemap $i] 0]] $e]
    }
    return $o
}
# the sheet: its wires, and every device's name, place, turn and flip
proc sheet52 {} {
    set o {}
    for {set i 0} {$i < [xschem get instances]} {incr i} {
        set c [xschem instance_coord $i] ; lappend o [concat [list [lindex $c 0]] [lrange $c 2 5]]
    }
    list [wl] $o
}
# the refusals that the Command window was told, and the status line's
proc refusals {} { set o {} ; foreach l $::CIW { if {[string match {move refused*} $l]} { lappend o $l } } ; return $o }
proc short_line {} { expr {[string match {Move refused*; see the Command window} [line]]} }
# the two short forms of this issue as the status line shows them (rows T4 and E4 read them there)
set SHORT_REF52 {Move refused: it would change the nets; see the Command window}
set SHORT_TOOK52 {The move took a wire: Undo brings it back; see the Command window}
set SAYS [expr {$GUI && [winfo exists .ciw.l.t]}]
# how many times a refusal is told: once with a display; the Command window is told nothing without one
set TOLD [expr {$GUI ? 1 : 0}]
# One gesture, from the sheet as it stands. Answers: where the device nm stands; 1 if every
# pin of the sheet is on the net it had in $n0; how many refusals the Command window was
# told; 1 if the sheet is the one of before the gesture; what is selected; the `modified`
# mark. ::SHEET_A the sheet after the gesture.
proc gesture {nm n0 steps} {
    set s0 [sheet52] ; set ::CIW {}
    uplevel #0 $steps ; update idletasks
    set ::SHEET_A [sheet52]
    list [at_of $nm] [expr {[nets] eq $n0}] [llength [refusals]] [expr {$::SHEET_A eq $s0}] [selnames] [xschem get modified]
}

# a count the END published for the last move, or `none`
proc lmv52 {what} { expr {[info exists ::fluid_last_move_$what] ? [set ::fluid_last_move_$what] : {none}} }
# ---------------------------------------------------------------- T: the block dragged twice
group T {
    begin_case ; set ::escape_deselects 0
    block kissed
    set s0 [sheet52] ; set n0 [nets]
    set r [gesture b9 $n0 {dragby 1000 300 0 20}]
    set s1 [sheet52]
    lappend r [at_of l81]
    check "D2352-T1 (the user's settings) the block b9, a wire on each of its five left pins and a net label directly on its right pin, dragged 20 down, the pitch of its pins: as before, b9 is there, every pin of the sheet is on the net it had, the Command window is told of no refusal, nothing is selected, the sheet is marked modified; and the net label of the second pin, on the far end of its wire, is where it stood (790,280): since issue 2394 a label on a wire that a move only stretches stays (until then the END carried it along the wire onto that pin, 850,300)" \
        $r {{1000 320} 1 0 0 {} 1 {790 280}}
    xschem set_modify 0
    set r [gesture b9 $n0 {dragby 1000 320 0 20}]
    set sl [expr {$::SAYS ? [short_line] : {no Command window}}]
    set sent [lindex [refusals] 0]
    ukey ; lappend r [expr {[sheet52] eq $s0}]
    Ukey ; lappend r [expr {[sheet52] eq $s1}]
    check "D2352-T2 (the user's settings) b9 dragged 20 down a second time: the move is refused: b9 stands where the first drag left it, every pin of the sheet is on the net it had, the Command window is told of the refusal once, the sheet is the one of before the press, nothing is selected and the mark is as before the press; then `u` gives the sheet as it was before the FIRST drag, in one step, and `U` the sheet the first drag left" \
        $r [list {1000 320} 1 $TOLD 1 {} 0 1 1]
    if {$GUI} {
        check "D2352-T3 (with a display) the sentence of that refusal, whole in the Command window: it says the move is refused and the schematic left unchanged, it ends with what a designer can do instead (since issue 2428 only what was tried and is made there: the move made just before undone and the whole distance made in one drag: rows T6 and P3; the move without its wires by the Edit menu's entry, named by its label: row P5), and it still names the switch" \
            [list [string match {move refused: *schematic left unchanged*} $sent] [string match {*. Try to undo the move before it and make the whole distance in one drag, or move it without its wires (Edit > Move objects: the wires stay where they are)} $sent] [string match {*fluid_enforce_invariants 0*} $sent]] {1 1 1}
    } else {
        puts "skip: D2352-T3 the sentence of the refusal -- no display: the Command window is told nothing without one; the row runs on the display arm and with --logdir"
    }
    if {$::SAYS} {
        check "D2352-T4 (with a Command window) the status line of the sheet says the short form of the refusal, ending `; see the Command window`" $sl 1
    } else {
        puts "skip: D2352-T4 the status line's short form of the refusal -- no display, or no Command window here (--nolog): nothing is said in a status line then; the row runs on the display arm and with --logdir"
    }
    tidy
    # the same by the key `m`
    begin_case ; set ::escape_deselects 0
    block kissed
    set s0 [sheet52] ; set n0 [nets]
    dragby 1000 300 0 20
    set s1 [sheet52] ; xschem set_modify 0 ; tidy
    clickat 1000 320
    set r [gesture b9 $n0 {mkeyby 1000 320 0 20}]
    ukey ; lappend r [expr {[sheet52] eq $s0}]
    check "D2352-T5 (the user's settings) the same block after its first drag, picked by a click and moved 20 down by the key `m` and a click: refused in the same way: b9 where it was, every pin on the net it had, one refusal told, the sheet the one of before, b9 still selected, the mark as before; `u` gives the sheet of before the first drag" \
        $r [list {1000 320} 1 $TOLD 1 b9 0 1]
    tidy
    # the way round that the sentence names
    begin_case ; set ::escape_deselects 0
    block kissed
    set s0 [sheet52] ; set n0 [nets]
    dragby 1000 300 0 20 ; dragby 1000 320 0 20
    ukey
    set back [expr {[sheet52] eq $s0}]
    set r [gesture b9 $n0 {dragby 1000 300 0 40}]
    set s4 $::SHEET_A
    ukey ; set u1 [expr {[sheet52] eq $s0}]
    Ukey ; set u2 [expr {[sheet52] eq $s4}]
    check "D2352-T6 (the user's settings) the way round: after the refused second drag, `u` (the sheet is the one of before the first drag) and ONE drag of 40 down: b9 is there, every pin of the sheet is on the net it had, no refusal is told; `u` then gives the sheet of before that drag and `U` the sheet with b9 40 down" \
        [list $back [lrange $r 0 2] $u1 $u2] {1 {{1000 340} 1 0} 1 1}
    tidy
    # a wire and a line of no length that the sheet holds stay through a refusal
    begin_case ; set ::escape_deselects 0
    block kissed
    set n0 [nets]
    dragby 1000 300 0 20 ; tidy
    set lay [xschem get rectcolor]
    xschem wire 1500 600 1500 600 ; xschem line 1500 640 1500 640 ; xschem unselect_all ; xschem set_modify 0
    set c0 [list [xschem get wires] [xschem get lines $lay]]
    set had [list [expr {{1500,600,1500,600} in [wl]}] [expr {[xschem get lines $lay] > 0}]]
    set r [gesture b9 $n0 {dragby 1000 320 0 20}]
    check "D2352-T7 (the user's settings) the same block after its first drag; the sheet holds a wire of no length and a line of no length, far from the block; b9 dragged 20 down a second time: refused, and the sheet is the one of before the press, those two included: as many wires and lines as before, the wire of no length among them" \
        [list $had [lrange $r 0 3] [expr {[list [xschem get wires] [xschem get lines $lay]] eq $c0}] [expr {{1500,600,1500,600} in [wl]}]] \
        [list {1 1} [list {1000 320} 1 $TOLD 1] 1 1]
    tidy
    # a wire of no length that the sheet holds ON a pin of the block that is dragged
    foreach {tag wx wy} {a 850 320 b 1150 280} {
        begin_case ; set ::escape_deselects 0
        block kissed
        set n0 [nets]
        dragby 1000 300 0 20 ; tidy
        # (drawn with the trim off: with it on, a wire of no length that lies on other copper is not kept)
        set at $::autotrim_wires ; set ::autotrim_wires 0
        xschem wire $wx $wy $wx $wy ; xschem unselect_all ; xschem set_modify 0
        set ::autotrim_wires $at
        set c0 [xschem get wires] ; set had [expr {"$wx,$wy,$wx,$wy" in [wl]}] ; set n0 [nets]
        set r [gesture b9 $n0 {dragby 1000 320 0 20}]
        lappend t8 [list $tag $had [lrange $r 0 3] [expr {[xschem get wires] == $c0}] [expr {"$wx,$wy,$wx,$wy" in [wl]}]]
        tidy
    }
    check "D2352-T8 (the user's settings) the same block after its first drag; the sheet holds a wire of no length ON a pin of the block (a: on a left pin that has its wire; b: on the right pin, where the press puts its own short wire too); b9 dragged 20 down a second time: refused, and that wire is still there: as many wires as before the press" \
        $t8 [list [list a 1 [list {1000 320} 1 $TOLD 1] 1 1] [list b 1 [list {1000 320} 1 $TOLD 1] 1 1]]
}

# ---------------------------------------------------------------- S: a wire drawn into the box
group S {
    begin_case ; set ::escape_deselects 0
    block inward
    set s0 [sheet52] ; set n0 [nets]
    set r [gesture b9 $n0 {dragby 1000 300 0 20}]
    ukey ; lappend r [expr {[sheet52] ne $s0}]
    check "D2352-S1 (the user's settings) the block with a wire drawn from its second left pin 80 to the right, into its own box, dragged 20 down: refused: b9 where it was, every pin of the sheet on the net it had, one refusal told, the sheet the one of before, nothing selected, not marked modified; `u` finds nothing of the drag to undo (it takes the scene's last wire)" \
        $r [list {1000 300} 1 $TOLD 1 {} 0 1]
    tidy
}

# ---------------------------------------------------------------- F: a flip in mid-drag
group F {
    begin_case ; set ::escape_deselects 0
    block up
    set s0 [sheet52] ; set n0 [nets]
    set r [gesture b9 $n0 {dragflip 1000 300 0 -20}]
    check "D2352-F1 (the user's settings) the block with a wire drawn from its uppermost left pin straight up, pressed, dragged 20 up and flipped by Shift-F with the button held, released: refused: b9 where it was and as it was, every pin of the sheet on the net it had, one refusal told, the sheet the one of before, nothing selected, not marked modified" \
        $r [list {1000 300} 1 $TOLD 1 {} 0]
    tidy
    set got {} ; set how {}
    foreach {what by} {up {0 -20} kissed {0 20} bare {0 20}} {
        begin_case ; set ::escape_deselects 0
        block $what
        set s0 [sheet52] ; set n0 [nets]
        set r [gesture b9 $n0 [list dragturn 1000 300 {*}$by]]
        lassign $r at same told unchanged
        lappend got [list $what $same [expr {$unchanged ? ($told == $TOLD) : ($told == 0)}]]
        lappend how "$what: [expr {$unchanged ? {refused} : {made}}]"
        tidy
    }
    check "D2352-F2 (the user's settings) the block in three scenes (a wire straight up from its uppermost left pin; the label on its right pin; nothing on its right pin), pressed, dragged by one pitch and turned by Shift-R with the button held, released: every pin of the sheet is on the net it had, whether the turn is made or refused, and a refusal is told where the sheet is unchanged and none where it is not ([join $how {; }])" \
        $got {{up 1 1} {kissed 1 1} {bare 1 1}}
}

# ---------------------------------------------------------------- N: a label on a corner of its wire
group N {
    begin_case ; set ::escape_deselects 0
    corner
    set s0 [sheet52] ; set n0 [nets]
    lassign [presspt n9] px py
    set r [gesture n9 $n0 [list dragby $px $py 0 20]]
    check "D2352-N1 (the user's settings) two resistors joined by three wires, the net label n9 on the corner above the first, a wire from that corner to the left to a free end; n9 dragged 20 down, along the upright wire it stands on: refused: n9 where it was, every pin of the sheet on the net it had (the two resistors' upper pins on one net), one refusal told, the sheet the one of before, nothing selected, not marked modified" \
        $r [list {1400 200} 1 $TOLD 1 {} 0]
    tidy
}

# ---------------------------------------------------------------- R: two pitches at once
group R {
    begin_case ; set ::escape_deselects 0
    block bare {260 280 300 320 340}
    set s0 [sheet52] ; set n0 [nets]
    set r [gesture b9 $n0 {dragby 1000 300 0 40}]
    check "D2352-R1 (the user's settings) the block with nothing on its right pin, dragged 40 down at once, two pitches of its pins: every pin of the sheet is on the net it had, whether the move is made or refused; here it is refused: b9 where it was, one refusal told, the sheet the one of before, nothing selected, not marked modified" \
        $r [list {1000 300} 1 $TOLD 1 {} 0]
    tidy
}

# ---------------------------------------------------------------- W: a wire picked with the block
group W {
    begin_case ; set ::escape_deselects 0
    block other
    set s0 [sheet52] ; set n0 [nets]
    clickat 1000 300 ; shift_click 1200 260
    set sel0 [selnames]
    set r [gesture b9 $n0 {dragby 1000 300 0 20}]
    check "D2352-W1 (the user's settings) the block with the label on its right pin and a wire from that pin to the right; one pitch below the wire lies a wire of ANOTHER net, which ends on a resistor's pin. b9 picked by a click and its wire by a Shift-click (two things selected), dragged 20 down, so that the picked wire is laid on the other net's wire: refused: b9 where it was, every pin of the sheet on the net it had, one refusal told, the sheet the one of before, the two things still selected, not marked modified" \
        [list [llength $sel0] [lreplace $r 4 4 [expr {[lindex $r 4] eq $sel0}]]] [list 2 [list {1000 300} 1 $TOLD 1 1 0]]
    tidy
    begin_case ; set ::escape_deselects 0
    block right
    set s0 [sheet52] ; set n0 [nets]
    clickat 1000 300 ; shift_click 1200 260
    set sel0 [selnames]
    set r [gesture b9 $n0 {dragflip 1000 300 0 20}]
    check "D2352-W2 (the user's settings) the block with the label on its right pin and a wire from that pin to the right, b9 picked by a click and the wire by a Shift-click (two things selected), pressed, dragged 20 down and flipped by Shift-F with the button held, released: refused: b9 where it was and as it was, every pin of the sheet on the net it had, one refusal told, the sheet the one of before, the two things still selected, not marked modified" \
        [list [llength $sel0] [lreplace $r 4 4 [expr {[lindex $r 4] eq $sel0}]]] [list 2 [list {1000 300} 1 $TOLD 1 1 0]]
    tidy
}

# ---------------------------------------------------------------- J: two nets joined by the route alone
# Three capacitors and a net label XJ on a wire of the second one's pin. Three wires are picked
# whole (a stub on a pin of the first capacitor, the two wires on the second one's pin) and
# moved with a turn and a flip. The END's link from the first capacitor's pin runs along the
# moved wires of XJ, and the link from the second one's pin passes over a pin of the third:
# two pins that were on nets of their own would be on XJ. No net label lands on another net and
# no two pins of one device come together, so the older counts are 0: the move is refused by
# the second answer of fluid_nets_changed() alone.
proc wire_no {x1 y1 x2 y2} {
    for {set i 0} {$i < [xschem get wires]} {incr i} {
        lassign [xschem wire_coord $i] a b c d
        if {($a == $x1 && $b == $y1 && $c == $x2 && $d == $y2) || ($a == $x2 && $b == $y2 && $c == $x1 && $d == $y1)} { return $i }
    }
    error "no wire $x1 $y1 $x2 $y2"
}
proc joined_scene {} {
    xschem instance devices/capa -100 160 1 0 {name=c51 m=1 value=1p}
    xschem instance devices/capa -40 -10 3 0 {name=c52 m=1 value=1p}
    xschem instance devices/capa -150 130 1 0 {name=c53 m=1 value=1p}
    xschem instance devices/lab_pin -70 20 0 0 {name=n51 lab=XJ}
    foreach w {{-140 160 -130 160} {-70 -10 -70 20} {-70 -30 -70 -10} {-80 160 -70 160}} { xschem wire {*}$w }
    xschem unselect_all ; xschem set_modify 0 ; xschem zoom_full ; update idletasks
    set ::CIW {}
}
group J {
    begin_case ; set ::escape_deselects 0
    joined_scene
    set s0 [sheet52] ; set n0 [nets]
    foreach w {{-140 160 -130 160} {-70 -10 -70 20} {-70 -30 -70 -10}} { xschem select wire [wire_no {*}$w] }
    set sel0 [selnames]
    set r [gesture n51 $n0 {xschem move_objects -60 140 2 1 -anchor -20 -10 stretch kissing}]
    check "D2352-J1 (the user's settings) three capacitors and the net label n51 (XJ); three wires picked whole and moved with a turn and a flip by the armed move as typed (`xschem move_objects -60 140 2 1 -anchor -20 -10 stretch kissing`), whose route would put a pin of the first capacitor and a pin of the third on the net XJ: refused: n51 where it was, every pin of the sheet on the net it had, one refusal told, the sheet the one of before, the three wires still picked, not marked modified; and it is the join alone that refuses it: `fluid_last_move_net_change` is 2, `fluid_last_move_violations` and `fluid_last_move_dev_merges` are 0" \
        [list [llength $sel0] [lreplace $r 4 4 [expr {[lindex $r 4] eq $sel0}]] [lmv52 net_change] [lmv52 violations] [lmv52 dev_merges]] \
        [list 3 [list {-70 20} 1 $TOLD 1 1 0] 2 0 0]
    tidy
}

# ---------------------------------------------------------------- E: a move that took a drawn wire says so
# An input pin p5 with a wire drawn from its pin 60 to the left, to a free end (the wire lies
# over the pin symbol's own box). Pressed and dragged 20 to the left with Shift-F in the
# middle, the flip puts the pin down on the wire's free end: the wire has no length and goes,
# the nets are as before, nothing refuses the move. It is said.
proc took52 {} { set o {} ; foreach l $::CIW { if {[string match {the move took a drawn wire*} $l]} { lappend o $l } } ; return $o }
proc tail_scene {} {
    xschem instance devices/ipin 1400 300 0 0 {name=p5 lab=XE}
    xschem wire 1400 300 1340 300
    xschem unselect_all ; xschem set_modify 0 ; xschem zoom_full ; update idletasks
    set ::CIW {}
}
group E {
    begin_case ; set ::escape_deselects 0
    tail_scene
    set s0 [sheet52] ; set n0 [nets]
    lassign [presspt p5] px py
    set r [gesture p5 $n0 [list dragflip $px $py -20 0]]
    set said [took52] ; set sl [expr {$::SAYS ? [line] : {}}]
    set gone [expr {{1340,300,1400,300} ni [wl]}]
    ukey
    check "D2352-E1 (the user's settings) the input pin p5 with a wire drawn from its pin 60 to the left, to a free end; p5 pressed, dragged 20 to the left and flipped by Shift-F with the button held, released: the move is made (the pin stands on the wire's free end, the wire is gone, every pin of the sheet on the net it had, no refusal) and it is SAID, once, whole in the Command window: the place of the free end and that Undo brings the wire back; `fluid_last_move_lost_ends` is 1; and `u` does bring the sheet of before back" \
        [list [lrange $r 0 2] $gone [lmv52 lost_ends] [llength $said] [expr {$TOLD ? [lindex $said 0] : {}}] [expr {[sheet52] eq $s0}]] \
        [list [list {1340 300} 1 0] 1 1 $TOLD [expr {$TOLD ? {the move took a drawn wire: its free end at 1340,300 has no wire on it any more. Undo brings it back} : {}}] 1]
    if {$::SAYS} {
        check "D2352-E4 (with a Command window) the status line of the sheet says the short form of it, ending `; see the Command window`, in 100 characters at most" \
            [list $sl [expr {[string length $sl] <= 100}]] [list $SHORT_TOOK52 1]
    } else {
        puts "skip: D2352-E4 the status line's short form of the saying -- no display, or no Command window here (--nolog); the row runs with --logdir"
    }
    tidy
    begin_case ; set ::escape_deselects 0
    tail_scene
    set n0 [nets]
    lassign [presspt p5] px py
    set r [gesture p5 $n0 [list dragby $px $py -20 0]]
    check "D2352-E2 (the user's settings) the same pin and wire, dragged 20 to the left with no flip: the move is made and the wire is kept (it is 40 long, from the pin to its free end): NOTHING is said, `fluid_last_move_lost_ends` is 0" \
        [list [lrange $r 0 2] [expr {{1340,300,1380,300} in [wl]}] [lmv52 lost_ends] [llength [took52]]] \
        [list [list {1380 300} 1 0] 1 0 0]
    tidy
    begin_case ; set ::escape_deselects 0
    block up
    set n0 [nets]
    set r [gesture b9 $n0 {dragflip 1000 300 0 -20}]
    check "D2352-E3 (the user's settings) the block with a wire drawn from its uppermost left pin straight up, flipped in a drag (row F1: refused): a refused move says its refusal alone: one refusal told, nothing about a wire that was taken, the sheet the one of before" \
        [list [lrange $r 0 3] [llength [took52]]] [list [list {1000 300} 1 $TOLD 1] 0]
    tidy
    # what the saying leaves out, each in a scene where that alone decides
    begin_case ; set ::escape_deselects 0
    xschem instance devices/res 1400 300 0 0 {name=r5 value=1k}
    xschem wire 1400 270 1400 250
    xschem instance devices/lab_pin 1400 250 0 0 {name=l6 lab=XE}
    xschem unselect_all ; xschem set_modify 0 ; xschem zoom_full ; update idletasks ; set ::CIW {}
    set n0 [nets]
    lassign [presspt r5] px py
    set r [gesture r5 $n0 [list dragby $px $py 0 -20]]
    check "D2352-E5 (the user's settings) a resistor with a wire of 20 from its upper pin up to a net label, dragged 20 up: the pin lands on the label's pin and the wire between them goes (the move is made, every pin of the sheet on the net it had). The wire's far end stood on the label's PIN: NOTHING is said, `fluid_last_move_lost_ends` is 0" \
        [list [lrange $r 0 2] [expr {{1400,250,1400,270} ni [wl]}] [lmv52 lost_ends] [llength [took52]]] \
        [list [list {1400 280} 1 0] 1 0 0]
    tidy
    begin_case ; set ::escape_deselects 0
    xschem instance devices/ipin 1400 300 0 0 {name=p5 lab=XE}
    xschem wire 1400 300 1340 300 ; xschem wire 1340 300 1340 360
    xschem instance devices/lab_pin 1340 360 0 0 {name=l6 lab=XE}
    xschem unselect_all ; xschem set_modify 0 ; xschem zoom_full ; update idletasks ; set ::CIW {}
    set n0 [nets]
    lassign [presspt p5] px py
    set r [gesture p5 $n0 [list dragby $px $py 0 20]]
    set w1 [wl]
    check "D2352-E6 (the user's settings) an input pin with a wire 60 to the left and from that corner a wire 60 down to a net label, dragged 20 down: the move is made, the corner goes down with the pin (wires 1340,320,1400,320 and 1340,320,1340,360) and the old corner at 1340,300 has no wire on it. TWO wires met there, it was no free end: NOTHING is said, `fluid_last_move_lost_ends` is 0" \
        [list [lrange $r 0 2] [expr {{1340,320,1400,320} in $w1}] [expr {{1340,320,1340,360} in $w1}] [lmv52 lost_ends] [llength [took52]]] \
        [list [list {1400 320} 1 0] 1 1 0 0]
    tidy
    begin_case ; set ::escape_deselects 0
    tail_scene
    set n0 [nets]
    xschem select instance p5 ; xschem select wire [wire_no 1400 300 1340 300] ; update idletasks
    lassign [presspt p5] px py
    set r [gesture p5 $n0 [list dragby $px $py 0 -40]]
    check "D2352-E7 (the user's settings) the input pin p5 and its wire of 60 to a free end, BOTH picked, dragged 40 up: the move is made and the wire goes with the pin (it is at 1340,260,1400,260); its free end is where the move took it, not lost: NOTHING is said, `fluid_last_move_lost_ends` is 0" \
        [list [lrange $r 0 2] [expr {{1340,260,1400,260} in [wl]}] [lmv52 lost_ends] [llength [took52]]] \
        [list [list {1400 260} 1 0] 1 0 0]
    tidy
    begin_case ; set ::escape_deselects 0
    block inward
    set n0 [nets]
    set r [gesture b9 $n0 {dragby 1000 300 20 20}]
    check "D2352-E8 (the user's settings) the block with a wire drawn from its second left pin 80 to the right, into the box, dragged 20 to the right and 20 down in one drag: REFUSED, the sheet the one of before. The try that was refused left that wire's free end bare (`fluid_last_move_lost_ends` is 1, the refused try's): a refused move says its refusal alone, nothing about a wire that was taken" \
        [list [lrange $r 0 3] [lmv52 lost_ends] [llength [took52]]] [list [list {1000 300} 1 $TOLD 1] 1 0]
    tidy
}

# ---------------------------------------------------------------- C: what is as before
group C {
    begin_case ; set ::escape_deselects 0
    block bare
    set n0 [nets]
    set r [gesture b9 $n0 {dragby 1000 300 0 20}]
    check "D2352-C1 (the user's settings) the block with nothing on its right pin, dragged 20 down: as before, the move is made: b9 is there, every pin on the net it had, no refusal told, the sheet marked modified" \
        [lrange $r 0 2] {{1000 320} 1 0}
    tidy
    begin_case ; set ::escape_deselects 0
    block kissed
    set n0 [nets]
    set r [gesture b9 $n0 {dragby 1000 300 40 0}]
    check "D2352-C2 (the user's settings) the block with the label on its right pin, dragged 40 to the right: as before, the move is made: b9 is there, every pin on the net it had, no refusal told" \
        [lrange $r 0 2] {{1040 300} 1 0}
    tidy
    # the switch: with the refusal off the second drag is made, as it was
    begin_case ; set ::escape_deselects 0
    block kissed
    set n0 [nets]
    dragby 1000 300 0 20
    set ::fluid_enforce_invariants 0
    set r [gesture b9 $n0 {dragby 1000 320 0 20}]
    set ::fluid_enforce_invariants 1
    check "D2352-C3 (the user's settings, `fluid_enforce_invariants` 0) the block's second drag of 20 down with the refusal switched off: as before, the move is made and b9's pins are NOT all on the nets they had; no refusal is told" \
        [lrange $r 0 2] {{1000 340} 0 0}
    tidy
    # a move without the wires is the user's own: never refused
    begin_case ; set ::escape_deselects 0
    block kissed
    set n0 [nets]
    dragby 1000 300 0 20
    set r [gesture b9 $n0 {ctrldrag 1000 320 0 20}]
    check "D2352-C4 (the user's settings) after the first drag, b9 dragged 20 down with the Control key held, which leaves its wires where they are: as before, the move is made (b9's pins come off their wires and stand on their neighbours'), and no refusal is told" \
        [lrange $r 0 2] {{1000 340} 0 0}
    tidy
}

# ---------------------------------------------------------------- P: a real pointer
# the pointer and its button as the X server makes them (tests/headless/real_keys.py)
set RK52 [file join $here real_keys.py]
proc rk {args} {
    set ::rk_done 0 ; set ::rk_out {}
    set fd [open "|python3 [list $::RK52] $::env(DISPLAY) run $args 2>@1" r]
    fconfigure $fd -blocking 0
    fileevent $fd readable [list apply {{fd} { append ::rk_out [read $fd] ; if {[eof $fd]} { catch {close $fd} ; set ::rk_done 1 } }} $fd]
    set t [after 20000 {set ::rk_done 2}]
    vwait ::rk_done ; after cancel $t
    update ; after 120 ; update
    return $::rk_done
}
proc rootpt {x y} { lassign [scr $x $y] sx sy ; list [expr {[winfo rootx .drw] + $sx}] [expr {[winfo rooty .drw] + $sy}] }
proc ptrdrag {x y dx dy} {
    lassign [rootpt $x $y] ax ay ; set it [list m:$ax,$ay w:80 bd:1 w:60]
    foreach f {0.25 0.5 0.75 1.0} { lassign [rootpt [expr {$x + $dx * $f}] [expr {$y + $dy * $f}]] qx qy ; lappend it m:$qx,$qy w:30 }
    lappend it w:60 bu:1 w:150
    rk {*}$it
}
group P {
    set why {}
    if {!$GUI} { set why {no display}
    } elseif {![info exists ::env(DISPLAY)] || [catch {exec python3 $RK52 $::env(DISPLAY) probe} probe] || ![string match {real_keys: ok*} $probe]} {
        set why "no real pointer here ([expr {[info exists probe] ? [string range $probe 0 80] : {no DISPLAY}}])"
    }
    if {$why ne {}} {
        puts "skip: D2352-P1 to D2352-P6 the block's drags and the pin's flip in a drag by a real pointer -- $why; the rows run on the display arm"
    } else {
        begin_case ; set ::escape_deselects 0
        block kissed
        raise . ; update ; after 200 ; update
        set s0 [sheet52] ; set n0 [nets]
        set ::CIW {}
        ptrdrag 1000 300 0 20
        set s1 [sheet52]
        check "D2352-P1 (a real pointer) the block with the label on its right pin, pressed, dragged 20 down and let go by the X server's own pointer: the move is made: b9 is there, every pin of the sheet on the net it had, no refusal told" \
            [list [at_of b9] [expr {[nets] eq $n0}] [llength [refusals]]] {{1000 320} 1 0}
        xschem set_modify 0 ; set ::CIW {}
        ptrdrag 1000 320 0 20
        set r [list [at_of b9] [expr {[nets] eq $n0}] [llength [refusals]] [expr {[sheet52] eq $s1}] [selnames] [xschem get modified]]
        ukey ; lappend r [expr {[sheet52] eq $s0}]
        check "D2352-P2 (a real pointer) the same drag once more: refused: b9 where the first drag left it, every pin on the net it had, one refusal told, the sheet the one of before the press, nothing selected, the mark as before; `u` gives the sheet of before the first drag" \
            $r {{1000 320} 1 1 1 {} 0 1}
        # what the sentence's ending names, each once by the pointer: the move before is undone by now
        set ::CIW {}
        ptrdrag 1000 300 0 40
        check "D2352-P3 (a real pointer) after that `u`, the whole distance in ONE drag, 40 down: made: b9 is there, every pin of the sheet on the net it had, no refusal told" \
            [list [at_of b9] [expr {[nets] eq $n0}] [llength [refusals]]] {{1000 340} 1 0}
        tidy
        begin_case ; set ::escape_deselects 0
        block bare {260 280 300 320 340}
        raise . ; update ; after 200 ; update
        set s0 [sheet52] ; set n0 [nets] ; set ::CIW {}
        ptrdrag 1000 300 0 40
        set r [list [at_of b9] [expr {[nets] eq $n0}] [llength [refusals]] [expr {[sheet52] eq $s0}]]
        set ::CIW {}
        ptrdrag 1000 300 0 30
        lappend r [at_of b9] [expr {[nets] eq $n0}] [llength [refusals]]
        check "D2352-P4 (a real pointer) the block with nothing on its right pin and its wires drawn top to bottom, dragged 40 down, two pitches: refused, the sheet as before; then ANOTHER distance, 30 down: made: b9 is there, every pin of the sheet on the net it had, no refusal told" \
            $r {{1000 300} 1 1 1 {1000 330} 1 0}
        tidy
        begin_case ; set ::escape_deselects 0
        block kissed
        raise . ; update ; after 200 ; update
        set n0 [nets]
        ptrdrag 1000 300 0 20
        set ::CIW {}
        ptrdrag 1000 320 0 20
        set r [list [at_of b9] [llength [refusals]]]
        set w1 [wl] ; set ::CIW {}
        # the move without its wires, by the Edit menu's own entry: b9 picked by a click of the
        # pointer, the entry called by its label, the pointer taken 20 down, a click
        lassign [rootpt 1000 320] ax ay ; lassign [rootpt 1000 340] bx by
        rk m:$ax,$ay w:80 bd:1 w:60 bu:1 w:150
        set picked [selnames]
        after 700 ; update
        .menubar.edit invoke [.menubar.edit index {Move objects}] ; update
        # where the entry waits for a click that says from where, that click; then the click that puts b9 down
        if {!([xschem get ui_state] & 96)} { rk m:$ax,$ay w:80 bd:1 w:50 bu:1 w:200 }
        rk m:$bx,[expr {($ay + $by) / 2}] w:60 m:$bx,$by w:80 bd:1 w:50 bu:1 w:200
        if {[xschem get ui_state] & 96} { rk bd:1 w:50 bu:1 w:160 }
        lappend r $picked [.menubar.edit entrycget [.menubar.edit index {Move objects}] -label] [at_of b9] [llength [refusals]] [expr {[wl] eq $w1}] [expr {[nets] eq $n0}]
        check "D2352-P5 (a real pointer) the block after its first drag; the second drag of 20 down is refused; then b9 picked by a click, the Edit menu's entry `Move objects` called by its label (a move without the wires), a click on b9 where the entry waits for one, the pointer taken 20 down and a click: made: b9 is 20 lower, no refusal told, the wires are where they were, and its pins are no longer all on the nets they had: what that move asks for" \
            $r {{1000 320} 1 b9 {Move objects} {1000 340} 0 1 0}
        tidy
        # a wire that a flip in a drag takes, by the pointer and the key the X server makes
        begin_case ; set ::escape_deselects 0
        tail_scene
        raise . ; update ; after 200 ; update
        set n0 [nets]
        lassign [presspt p5] px py ; lassign [rootpt $px $py] ax ay
        set it [list m:$ax,$ay w:80 bd:1 w:60]
        foreach f {0.25 0.5 0.75 1.0} { lassign [rootpt [expr {$px - 20 * $f}] $py] qx qy ; lappend it m:$qx,$qy w:30 }
        lappend it w:80 t:F w:150 bu:1 w:150
        set ::CIW {}
        rk {*}$it
        check "D2352-P6 (a real pointer, a real key) the input pin p5 with its wire of 60 to a free end, pressed, dragged 20 to the left, Shift-F typed with the button held, the button let go: the move is made (the pin stands on the wire's free end, the wire is gone, every pin of the sheet on the net it had, no refusal told) and it is SAID once, whole" \
            [list [at_of p5] [expr {[nets] eq $n0}] [llength [refusals]] [expr {{1340,300,1400,300} ni [wl]}] [lmv52 lost_ends] [took52]] \
            [list {1340 300} 1 0 1 1 [list {the move took a drawn wire: its free end at 1340,300 has no wire on it any more. Undo brings it back}]]
        tidy
    }
}

# ---------------------------------------------------------------- M: a wire picked whole, dragged off its pin
# A resistor; a wire from its upper pin 80 to the right, a net label on the wire's far end.
# The wire is pressed in its middle and dragged 40 up by the X server's own pointer.
proc offpin_scene {} {
    xschem instance devices/res 1400 300 0 0 {name=r5 value=1k}
    xschem wire 1400 270 1480 270
    xschem instance devices/lab_pin 1480 270 2 0 {name=l5 lab=XM}
    xschem unselect_all ; xschem set_modify 0 ; xschem zoom_full ; update idletasks
    set ::CIW {}
}
group M {
    set why {}
    if {!$GUI} { set why {no display}
    } elseif {![info exists ::env(DISPLAY)] || [catch {exec python3 $RK52 $::env(DISPLAY) probe} probe] || ![string match {real_keys: ok*} $probe]} {
        set why "no real pointer here ([expr {[info exists probe] ? [string range $probe 0 80] : {no DISPLAY}}])"
    }
    if {$why ne {}} {
        puts "skip: D2352-M1 a wire dragged off its pin by a real pointer -- $why; the row runs on the display arm"
    } else {
        begin_case ; set ::escape_deselects 0
        offpin_scene
        raise . ; update ; after 200 ; update
        set s0 [sheet52] ; set n0 [nets]
        set ::CIW {}
        ptrdrag 1440 270 0 -40
        set w1 [wl]
        check "D2352-M1 (a real pointer) a resistor, a wire from its upper pin 80 to the right and a net label on the wire's far end; the wire pressed in its middle and dragged 40 up by the X server's own pointer, off the pin it ends on: the move is made, not refused: the wire lies 40 higher with its label on its far end, a new wire leads from the pin up to it, every pin of the sheet is on the net it had, no refusal is told, nothing is selected, the sheet is marked modified" \
            [list [expr {{1400,230,1480,230} in $w1}] [expr {{1400,270,1480,270} in $w1}] [expr {{1400,230,1400,270} in $w1}] [at_of l5] [expr {[nets] eq $n0}] [llength [refusals]] [selnames] [xschem get modified]] \
            {1 0 1 {1480 230} 1 0 {} 1}
        tidy
    }
}

# ---------------------------------------------------------------- X: a press in another window while a move is in hand
# The block after its first drag, with a wire of no length on one of its left pins. The block
# is picked and the move taken up by the key `m`; before it is put down, the pointer goes
# into a SECOND window and a resistor is dragged there; back in the first window the click
# that puts the move down is refused.
# What the refusal takes out of the sheet it puts back is the first window's press's own short
# wire, not the wire of no length the sheet held.
set TWO52 [file join $scratch two_2352.sch]
group X {
    set why {}
    if {!$GUI} { set why {no display}
    } elseif {![info exists ::env(DISPLAY)] || [catch {exec python3 $RK52 $::env(DISPLAY) probe} probe] || ![string match {real_keys: ok*} $probe]} {
        set why "no real pointer here ([expr {[info exists probe] ? [string range $probe 0 80] : {no DISPLAY}}])"
    }
    if {$why ne {}} {
        puts "skip: D2352-X1 a press in another window while a move is in hand -- $why; the row runs on the display arm"
    } else {
        begin_case ; set ::escape_deselects 0
        set tab0 $::tabbed_interface ; set ::tabbed_interface 0 ; catch {setup_tabbed_interface} ; update
        block kissed
        dragby 1000 300 0 20 ; tidy
        # the net label of the second pin, put onto that pin (850,300) by hand: until issue 2394 the first drag's END
        # carried it there along its wire; it stays where it stood now, and the row keeps the sheet it was written
        # for (the press of `m` puts one short wire where the label stands on the block's pin)
        xschem select instance l81 ; xschem move_objects 60 20 ; xschem unselect_all ; xschem set_modify 0
        set at $::autotrim_wires ; set ::autotrim_wires 0
        xschem wire 850 320 850 320 ; xschem unselect_all ; xschem set_modify 0
        set ::autotrim_wires $at
        set c0 [xschem get wires] ; set had [expr {{850,320,850,320} in [wl]}] ; set n0 [nets] ; set s0 [sheet52]
        raise . ; update ; after 200 ; update
        lassign [rootpt 1000 320] ax ay ; lassign [rootpt 1000 330] bx by ; lassign [rootpt 1000 340] cx cy
        # the second window: one resistor on a sheet of its own
        wfile $TWO52 "v {xschem version=3.4.6 file_version=1.2}\nG {}\nK {}\nV {}\nS {}\nE {}\nC {devices/res.sym} 0 0 0 0 {name=R1 value=1k}\n"
        # (the new window is told by its canvas, not by the sheet the editor is on: that one
        # follows the pointer, which may lie over the first window when the new one comes up)
        set old {} ; foreach i {1 2 3 4 5 6 7 8 9} { if {[winfo exists .x$i.drw]} { lappend old .x$i.drw } }
        xschem new_schematic create_window {} $TWO52 ; update
        set w2 {} ; foreach i {1 2 3 4 5 6 7 8 9} { if {[winfo exists .x$i.drw] && ".x$i.drw" ni $old} { set w2 .x$i.drw ; break } }
        if {$w2 eq {}} { error "no second window" }
        wm geometry [winfo toplevel $w2] 700x500+0+0 ; update ; after 300 ; update
        xschem new_schematic switch $w2 ; update ; xschem zoom_full ; update
        # the first window: the block picked, the pointer on it, the key `m`
        xschem new_schematic switch .drw ; update
        raise . ; update ; after 300 ; update
        xschem select instance b9 ; update
        set ::CIW {}
        rk m:$ax,$ay w:300 t:m w:250
        if {!([xschem get ui_state] & 32)} { rk bd:1 w:50 bu:1 w:200 }
        set inhand [list [xschem get current_win_path] [expr {([xschem get ui_state] & 32) != 0}] [expr {[xschem get wires] - $c0}]]
        # the second window: the pointer goes into it (the sheet the editor is on follows the
        # pointer), and the resistor is dragged 20 down there by that window's own events
        raise [winfo toplevel $w2] ; update ; after 300 ; update
        set mx [expr {[winfo rootx $w2] + [winfo width $w2] / 2}] ; set my [expr {[winfo rooty $w2] + [winfo height $w2] / 2}]
        rk m:[expr {$mx + 40}],[expr {$my + 40}] w:300 m:$mx,$my w:300
        set other [list [expr {[xschem get current_win_path] eq $w2}]]
        if {[xschem get current_win_path] eq $w2} {
            lassign [presspt R1] px py
            lassign [scr $px $py] sx sy ; lassign [scr $px [expr {$py + 10}]] sx1 sy1 ; lassign [scr $px [expr {$py + 20}]] sx2 sy2
            xschem callback $w2 6 $sx $sy 0 0 0 0 ; xschem callback $w2 4 $sx $sy 0 1 0 0
            xschem callback $w2 6 $sx1 $sy1 0 0 0 256 ; xschem callback $w2 6 $sx2 $sy2 0 0 0 256
            xschem callback $w2 5 $sx2 $sy2 0 1 0 256 ; update idletasks
            lappend other [at_of R1]
            xschem unselect_all ; xschem set_modify 0
        }
        # back in the first window: the pointer 20 below the press, a click
        raise . ; update ; after 300 ; update
        rk m:$ax,$ay w:300 m:$bx,$by w:60 m:$cx,$cy w:150 bd:1 w:50 bu:1 w:300
        if {[xschem get ui_state] & 32} { rk t:\x1b w:200 ; esc }
        set r [list $had $inhand $other [xschem get current_win_path] [at_of b9] [expr {[nets] eq $n0}] [llength [refusals]] \
                   [expr {[xschem get wires] - $c0}] [expr {{850,320,850,320} in [wl]}] [expr {[sheet52] eq $s0}]]
        check "D2352-X1 (a real pointer, two windows) the block after its first drag, a wire of no length on one of its left pins; the block picked, the pointer on it, the key `m` (the move is in hand in the first window, its press put one short wire); the pointer goes into a SECOND window and a resistor is dragged 20 down there; back in the first window the pointer is taken 20 down and clicked: the move is refused, and the sheet is the one of before the `m`: the block where it was, every pin on the net it had, as many wires as before, the wire of no length on the pin still there" \
            $r [list 1 {.drw 1 1} {1 {0 20}} .drw {1000 320} 1 1 0 1 1]
        tidy
        catch {xschem new_schematic switch $w2 ; update ; xschem set_modify 0}
        catch {xschem new_schematic switch .drw ; update}
        catch {xschem new_schematic destroy $w2 {} 0} ; update
        set ::tabbed_interface $tab0 ; catch {setup_tabbed_interface} ; update
        file delete $TWO52 [file join $::scratch two_2352~.sch]
    }
}

# ---------------------------------------------------------------- B: the short forms fit the status line
# The status line's two short forms of this issue, measured in the font of the label that
# shows them against that label's width, in a window 960 wide. The label has what the status
# bar's other fields leave of the window's width, so a narrower window leaves it less.
group B {
    if {!$GUI} {
        puts "skip: D2352-B1 the two short forms measured in the status line's label -- no display; the row runs on the display arm"
    } else {
        begin_case
        wm geometry . 960x[winfo height .] ; update ; after 200 ; update
        set lb .statusbar.1 ; set f [$lb cget -font]
        set room [expr {[winfo width $lb] - 2 * ([$lb cget -bd] + [$lb cget -padx] + [$lb cget -highlightthickness])}]
        set o [list [winfo width .]]
        foreach t [list $SHORT_REF52 $SHORT_TOOK52] { lappend o [expr {$room - [font measure $f $t] >= 20}] }
        check "D2352-B1 (a display) in a window 960 wide the status line's label has room for the refusal's short form and for the saying's, each with 20 px or more to spare (here the label is [winfo width $lb] px wide, [expr {[winfo width $lb] - $room}] px of it its own border; the refusal's short form is [font measure $f $SHORT_REF52] px and the saying's [font measure $f $SHORT_TOOK52] px in its font)" \
            $o {960 1 1}
        wm geometry . {}
        set h0 -1
        for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
    }
}

# ---------------------------------------------------------------- L: the session log
# The lines given again in a fresh xschem (its own process), on the bench saved as $bench:
# answers what `replay_action_log` raised and what the sheet is at the end.
proc fresh_replay {bench lines} {
    set lf [file join $::scratch replay_2352.log]
    set out [file join $::scratch replay_2352.out]
    set pr [file join $::scratch replay_2352.tcl]
    set rc [file join $::scratch replay_2352.rc]
    set er [file join $::scratch replay_2352.err]
    wfile $lf [join $lines \n]
    wfile $rc "set XSCHEM_LIBRARY_DEFS {$::XSCHEM_LIBRARY_DEFS}\nset library_registry_defs_only 1\nset XSCHEM_LIBRARY_PATH {}\nset no_recent_files 1\nset startup_quiz 0\nset autosave_backup 0\nset netlist_dir {$::netlist_dir}"
    set t {}
    foreach p {wl sheet52 nets user_settings} { append t [list proc $p [info args $p] [info body $p]] \n }
    append t "user_settings ; set ::autosave_backup 0 ; set ::escape_deselects 0\n"
    append t "xschem zoom_full ; update idletasks\n"
    append t "set rc \[catch {replay_action_log [list $lf]} err\]\n"
    append t "update idletasks\n"
    append t "set f \[open [list $out] w\] ; puts \$f \[list raised \$rc sheet \[sheet52\] nets \[nets\]\] ; close \$f\n"
    append t "xschem set_modify 0\ncatch {xschem exit closewindow force}\nexit\n"
    wfile $pr $t
    catch {exec timeout 150 [info nameofexecutable] --nolog --rcfile $rc --script $pr $bench >& $er}
    set r {raised nofile sheet {} nets {}}
    if {[file exists $out]} { set r [string trim [rbin $out]] }
    file delete $out $pr $rc $lf $er
    return $r
}
group L {
    if {[logfile] eq {}} {
        puts "skip: D2352-L1 the lines of a refused drag given again in a fresh xschem -- the log is off here (--nolog); the row runs with --logdir and on the display lane of the full regression"
    } else {
        set L52 [file join $::scratch twice_2352.sch]
        begin_case ; set ::escape_deselects 0
        block kissed
        xschem saveas $L52 schematic
        xschem zoom_full ; update idletasks
        set n0 [nets]
        xschem log_action {# start of the steps}
        set g0 [logsize]
        dragby 1000 300 0 20
        dragby 1000 320 0 20
        update idletasks
        set sess [list [sheet52] [nets]]
        xschem log_action {# end of the steps}
        set lines {}
        foreach l [loggained $g0] { if {$l ne {# end of the steps}} { lappend lines $l } }
        tidy
        set fr [fresh_replay $L52 $lines]
        set fend {} ; set frc nofile
        catch { set fend [list [dict get $fr sheet] [dict get $fr nets]] ; set frc [dict get $fr raised] }
        file delete $L52 [file join $::scratch twice_2352~.sch]
        check "D2352-L1 in two processes: the block with the label on its right pin saved as a bench, dragged 20 down twice (the second drag is refused): the log gains a press's line and a move's for each drag, the refused one's as a move's line is written; given again in a fresh xschem the lines end on the same sheet with the same nets as the session, every pin on the net it had, and nothing is raised" \
            [list [llength $lines] [string match {xschem move_objects 0 20 *} [lindex $lines 1]] [string match {xschem move_objects 0 20 *} [lindex $lines 3]] [expr {[lindex $sess 1] eq $n0}] [expr {$sess eq $fend}] $frc] {4 1 1 1 1 0}
    }
}

file delete $BLK52
door_lib_end
set ::escape_deselects $ESC0
finish
