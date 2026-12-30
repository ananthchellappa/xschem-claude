# test_a_waiting_move_takes_the_wires_of_its_pick_2357.tcl -- issue 2357
#
# A move that takes the wires on the pins along, asked with NOTHING picked: Control-M, the
# Edit menu's "Move objects stretching attached wires", a typed `xschem move_objects
# stretch`, Control-Shift-M, and with the default keys the key `m` when `enable_stretch` is
# on. The move then waits for a click, and the click picks the object up. Until this issue
# the wires had been asked for when the key was pressed, on nothing: the click picked the
# device up WITHOUT its wires, the device went alone with its pins off their nets, nothing
# was said and the move was not asked. Now that click takes the wires of what it picks, and
# the move is asked like every move that takes its wires along (issue 2355): it keeps every
# pin on its net or it is refused, the sheet as before.
# And where that click came with Shift held, the wait stood on after it: the next click
# began the move a second time and the first distance was kept without being asked. Now
# that next click puts the move down (rows B10, B11, L6).
#
#   D*  each door with nothing picked, by the suite's own key and click events: the click on
#       the block takes the wires on its pins; 20 down is made with every pin on its net,
#       40 down is refused
#   B*  what the click picks: a wire, a net label on a wire's end, a net label on a pin, the
#       empty sheet, a text and a box on the pin layer, the put-down with Shift, the pick
#       itself with Shift or Ctrl held, things picked by a typed line while the move waits,
#       each setting off once
#   C*  after a refusal and after a made move: what is picked, what is said, whether a move
#       waits, the keys a designer presses next (a click, Delete, `u`, `U`, Escape); the same
#       device picked first beside it
#   W*  the wait and a thing already in hand: the put-down with Shift after a pick with
#       Shift, a door that waits chosen while a move or a copy is in hand, a symbol taken in
#       hand while a move or a copy waits, and a COPY that waits picked with Shift or Ctrl
#       held: the click puts down what is in hand and nothing waits
#   L*  the session log (with --logdir): the lines given again in a fresh xschem, and the
#       lines the older form wrote given again
#   P*  the doors by a real pointer and real keys (with a display)
#
# Every row reads the net of EVERY pin of the sheet, as the netlist names it, before the
# steps and after them. Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R15-B6-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
# issue 2428: what a refusal's sentence names must not depend on how fast this machine is today
set ::fluid_trial_seconds 20
set suite_name waiting_move_takes_wires_2357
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
set SET0 {cadence_compat 1 enable_stretch 0 persistent_command 1 fluid_enforce_invariants 1 incremental_select 1 en_pin_select 1}
foreach {v val} $SET0 { if {[info exists ::$v]} { lappend SETWAS $v [set ::$v] } }
proc tidy {} {
    set ::escape_deselects $::ESC0 ; esc ; esc ; xschem unselect_all ; xschem set_modify 0
    foreach {v val} $::SET0 { set ::$v $val }
}
proc nsel {} { xschem get lastsel }
proc waits {} { expr {([xschem get ui_state] & 65536) != 0} }
proc moving {} { expr {([xschem get ui_state] & 32) != 0} }

# b9, a block of this suite's own (its symbol is written into the scratch folder): a box 260
# wide and 100 high with five pins on its left side, one above the other and 20 apart, and
# one pin, Z, on its right side, level with the uppermost of the five. Placed at 1000,300
# the five stand at 850,260 .. 850,340 and Z at 1150,260. Each of the five has a wire 60 to
# the left, to a net label of its own (XL0 .. XL4; l80 .. l84). Moved 20 down WITH its wires
# b9 keeps every pin on its net; moved 40 down it would not, and that move is refused.
# What `what` adds:
#   bare     nothing at Z
#   kissed   a net label (l96, XZ) directly on Z
#   up       the label on Z, and a wire from the uppermost left pin straight up to a free
#            end at 850,180
set BLK57 [file join $scratch blk_2357.sym]
wfile $BLK57 "v {xschem version=3.4.6 file_version=1.2}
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
    foreach y {260 280 300 320 340} { xschem wire 790 $y 850 $y }
    xschem instance $::BLK57 1000 300 0 0 {name=b9}
    if {$what ne {bare}} { xschem instance devices/lab_pin 1150 260 2 0 {name=l96 lab=XZ} }
    foreach y {260 280 300 320 340} {
        set i [expr {($y - 260) / 20}]
        xschem instance devices/lab_pin 790 $y 0 0 "name=l8$i lab=XL$i"
    }
    if {$what eq {up}} { xschem wire 850 260 850 180 }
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
proc sheet57 {} {
    set o {}
    for {set i 0} {$i < [xschem get instances]} {incr i} {
        set c [xschem instance_coord $i] ; lappend o [concat [list [lindex $c 0]] [lrange $c 2 5]]
    }
    list [wl] $o
}
proc longwires {} { set o {} ; foreach w [wl] { lassign [split $w ,] a b c d ; if {$a != $c || $b != $d} { lappend o $w } } ; lsort $o }
# the refusals that the Command window was told
proc refusals {} { set o {} ; foreach l $::CIW { if {[string match {move refused*} $l]} { lappend o $l } } ; return $o }
set SHORT57 {Move refused: it would change the nets; see the Command window}
set SAYS [expr {$GUI && [winfo exists .ciw.l.t]}]
# how many times a refusal is told: once with a display; the Command window is told nothing without one
set TOLD [expr {$GUI ? 1 : 0}]
# the sentence of a refusal: a pin would leave its net. With no wire added by the door, a
# plain drag is named first; where all that was picked is net labels, the move without its
# wires; where the door adds wires too, the one drag for the whole distance
set SAID_PLAIN57 {move refused: would take a pin off its net -- schematic left unchanged (*). Try another distance (dx * dy * is made), or move it without its wires (Edit > Move objects: the wires stay where they are)}
set SAID_LABEL57 {move refused: would take a pin off its net -- schematic left unchanged (*). Try to move it without its wires (Edit > Move objects: the wires stay where they are), or a plain drag*}
set SAID_ADDS57 {move refused: would take a pin off its net -- schematic left unchanged (*). Try another distance (dx * dy * is made), or move it without its wires (Edit > Move objects: the wires stay where they are)}
proc said_is {pat} { expr {!$::TOLD || [string match $pat [lindex [refusals] 0]]} }
# a count the END published for the last move, or `none`
proc lmv57 {what} { expr {[info exists ::fluid_last_move_$what] ? [set ::fluid_last_move_$what] : {none}} }
# a line typed in the Command window: through its own entry and ciw_exec where there is
# one, by ciw_exec's own sequence where there is none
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
# The doors of a move that takes its wires along, each pressed with nothing picked.
#   ctm    Control-M                      ctsm    Control-Shift-M
#   menu   the Edit menu's entry (with a display)
#   typed  `xschem move_objects stretch`  typedks `xschem move_objects kissing stretch`
#   m      the key `m`
# and one that leaves the wires:  plain  `xschem move_objects`, the command of Edit > `Move objects`
proc door {d} {
    switch -- $d {
        ctm     { key 109 4 }
        ctsm    { key 77 5 }
        m       { key 109 }
        menu    { .menubar.edit invoke [.menubar.edit index {Move objects stretching attached wires}] ; update idletasks }
        typed   { xschem move_objects stretch }
        typedks { xschem move_objects kissing stretch }
        plain   { xschem move_objects }
        default { error "no door $d" }
    }
    update idletasks
}
set DOORWORDS {ctm {Control-M} ctsm {Control-Shift-M} m {the key `m`} menu {the Edit menu's `Move objects stretching attached wires`} typed {a typed `xschem move_objects stretch`} typedks {a typed `xschem move_objects kissing stretch`}}
# One gesture in the user's form: nothing picked, the pointer on x y, the door, a click
# there (the click that picks; with Shift or Ctrl held where st1 is 1 or 4), the pointer
# taken dx dy away in two steps, a click (with Shift where st is 1). Leaves in ::G what the first click left: how many things are
# picked, how many wires the click ADDED to the sheet, whether a move is under way.
proc waiting_move {d x y dx dy {st 0} {st1 0}} {
    xschem unselect_all ; update idletasks ; hover $x $y
    set ::CIW {} ; set ::fluid_last_move_net_change -1
    set nw [xschem get wires]
    door $d
    set ::G [list waited [waits]]
    if {$st1} {
        lassign [scr $x $y] sx sy
        xschem callback .drw 4 $sx $sy 0 1 0 $st1 ; update idletasks ; xschem callback .drw 5 $sx $sy 0 1 0 [expr {$st1 | 256}] ; update idletasks
    } else {
        clickat $x $y ; update idletasks
    }
    lappend ::G picked [nsel] added [expr {[xschem get wires] - $nw}] moving [moving]
    if {![moving]} { return }
    hover [expr {$x + $dx / 2}] [expr {$y + $dy / 2}] ; hover [expr {$x + $dx}] [expr {$y + $dy}]
    if {$st} {
        lassign [scr [expr {$x + $dx}] [expr {$y + $dy}]] sx sy
        xschem callback .drw 4 $sx $sy 0 1 0 1 ; update idletasks ; xschem callback .drw 5 $sx $sy 0 1 0 257 ; update idletasks
    } else {
        clickat [expr {$x + $dx}] [expr {$y + $dy}]
    }
    update idletasks
}
proc g {k} { dict get $::G $k }
# made: the device is elsewhere, the sheet another, nothing refused. refused: the device
# where it was, the sheet the one of before, the refusal told (where one is), the END's
# count of a net change not 0
proc outcome57 {nm a0 s0} {
    set ref [llength [refusals]] ; set same [expr {[sheet57] eq $s0}]
    if {[at_of $nm] ne $a0 && !$ref && !$same} { return made }
    if {[at_of $nm] eq $a0 && $same && $ref == $::TOLD && [lmv57 net_change] != 0} { return refused }
    return "neither (at [at_of $nm], sheet as before $same, refusals $ref, net_change [lmv57 net_change])"
}

# ---------------------------------------------------------------- D: every door, nothing picked
group D {
    set n 0
    foreach {d sets keys said} [list \
            ctm     {}                                  {the user's settings, the Cadence keys}        $SAID_PLAIN57 \
            ctm     {cadence_compat 0}                  {the other key set}                             $SAID_PLAIN57 \
            menu    {}                                  {the Cadence keys}                              $SAID_PLAIN57 \
            menu    {cadence_compat 0}                  {the other key set}                             $SAID_PLAIN57 \
            typed   {}                                  {the Cadence keys}                              $SAID_PLAIN57 \
            m       {cadence_compat 0 enable_stretch 1} {the other key set with `enable_stretch` on}    $SAID_PLAIN57 \
            ctsm    {}                                  {the Cadence keys}                              $SAID_ADDS57 \
            ctsm    {cadence_compat 0}                  {the other key set}                             $SAID_ADDS57 \
            typedks {}                                  {the Cadence keys}                              $SAID_ADDS57] {
        incr n
        if {$d eq {menu} && !$GUI} {
            puts "skip: D2357-D${n}a and D2357-D${n}b the Edit menu's entry ($keys) -- a menu's entry needs a display; its command is the typed line's, rows of the door `typed`"
            continue
        }
        set words [dict get $DOORWORDS $d]
        begin_case ; set ::escape_deselects 0
        block bare
        foreach {v val} $sets { set ::$v $val }
        set n0 [nets] ; set w0 [wl]
        lassign [presspt b9] px py
        waiting_move $d $px $py 0 20
        check "D2357-D${n}a ($keys) the block with its wires drawn top to bottom, NOTHING picked: $words (the move waits), a click on the block, the pointer taken 20 down, a click: the click picked the block up WITH the wires on its pins (six things picked: the block and five wire ends; no wire is added), and the move is MADE with every pin of the sheet on the net it had: the block 20 lower, its wires gone along, nothing refused" \
            [list [g waited] [g picked] [g added] [at_of b9] [expr {[nets] eq $n0}] [expr {[wl] ne $w0}] [llength [refusals]] [lmv57 net_change]] \
            [list 1 6 0 {1000 320} 1 1 0 0]
        tidy
        begin_case ; set ::escape_deselects 0
        block bare
        foreach {v val} $sets { set ::$v $val }
        set n0 [nets] ; set s0 [sheet57]
        lassign [presspt b9] px py
        waiting_move $d $px $py 0 40
        check "D2357-D${n}b ($keys) the same, the pointer taken 40 down (six things picked at the click, no wire added): a pin would leave its net, so the move is REFUSED: the block where it was, the sheet the one of before, every pin on the net it had, the refusal told with the ending of this door, `fluid_last_move_net_change` 1" \
            [list [g picked] [g added] [outcome57 b9 {1000 300} $s0] [expr {[nets] eq $n0}] [said_is $said] [lmv57 net_change]] \
            [list 6 0 refused 1 1 1]
        tidy
    }
}

# ---------------------------------------------------------------- B: what the click picks
group B {
    # a wire with another wire on its end
    begin_case ; set ::escape_deselects 0
    block up
    set n0 [nets] ; set s0 [sheet57]
    waiting_move ctm 820 260 0 -20
    set r [list [g picked] [expr {[sheet57] eq $s0}] [expr {[nets] eq $n0}] [llength [refusals]] [lmv57 net_change]]
    check "D2357-B1 (the user's settings) a wire from the block's uppermost pin to its label, and a second wire from that pin straight up; nothing picked, Control-M, a click on the first wire: the click picks it with the end of the wire that ends on it (two things picked). Taken 20 up it would leave the block's pin and the label with nothing: REFUSED, the sheet the one of before, every pin on the net it had" \
        $r [list 2 1 1 $TOLD 1]
    tidy
    # a net label on a wire's end
    begin_case ; set ::escape_deselects 0
    block bare
    set n0 [nets] ; set w0 [wl]
    lassign [presspt l82] px py
    waiting_move ctm $px $py 20 0
    check "D2357-B2 (the user's settings) nothing picked, Control-M, a click on the net label at the far end of the middle wire, the pointer taken 20 to the right, a click: the click picks the label with the end of its wire (two things picked); the move is made, the label 20 to the right, the wire's end gone along with it, every pin on the net it had" \
        [list [g picked] [at_of l82] [expr {[nets] eq $n0}] [expr {[wl] ne $w0}] [llength [refusals]]] [list 2 {810 300} 1 1 0]
    tidy
    # a net label that stands on a device's pin, its name on a second label
    begin_case ; set ::escape_deselects 0
    block kissed
    xschem instance devices/res 1400 330 0 0 {name=r7 value=1k}
    xschem instance devices/lab_pin 1400 300 0 0 {name=l97 lab=XZ}
    xschem unselect_all ; xschem set_modify 0 ; xschem zoom_full ; update idletasks
    set n0 [nets] ; set s0 [sheet57]
    lassign [presspt l96] px py
    waiting_move ctm $px $py 0 20
    check "D2357-B3 (the user's settings) a net label standing ON the block's right pin, no wire there, its name on a second label too; nothing picked, Control-M, a click on the label, the pointer taken 20 down, a click: the pin would lose its net's name, so the move is REFUSED: the label where it was, every pin on the net it had, and the sentence names the move without its wires first (a net label alone was picked)" \
        [list [g picked] [outcome57 l96 {1150 260} $s0] [expr {[nets] eq $n0}] [said_is $SAID_LABEL57]] [list 1 refused 1 1]
    tidy
    # the empty sheet, then the same door again
    begin_case ; set ::escape_deselects 0
    block bare
    set n0 [nets] ; set s0 [sheet57]
    lassign [presspt b9] px py
    waiting_move ctm 1000 600 0 20
    set r [list [g waited] [g picked] [g moving] [waits] [expr {[sheet57] eq $s0}]]
    waiting_move ctm $px $py 0 20
    lappend r [g picked] [at_of b9] [expr {[nets] eq $n0}] [llength [refusals]]
    check "D2357-B4 (the user's settings) nothing picked, Control-M, a click on the EMPTY sheet: nothing is picked, no move begins and none waits any more, the sheet as before. Control-M again and a click on the block: its wires are taken (six things picked) and the move 20 down is made with every pin on the net it had" \
        $r [list 1 0 0 0 1 6 {1000 320} 1 0]
    tidy
    # a text and a box on the pin layer: nothing to take
    begin_case ; set ::escape_deselects 0
    block bare
    xschem text 1000 100 0 0 {hello} {} 0.4 0.4
    set lay [xschem get rectcolor] ; xschem set rectcolor 5 ; xschem rect 600 500 605 505 ; xschem set rectcolor $lay
    xschem unselect_all ; xschem set_modify 0 ; xschem zoom_full ; update idletasks
    set n0 [nets] ; set s0 [sheet57]
    waiting_move ctm 1010 110 0 20
    set r [list [g picked] [expr {[nets] eq $n0}] [llength [refusals]]]
    waiting_move ctm 602.5 502.5 0 20
    lappend r [g picked] [lindex [xschem object_at 602.5 522.5] 0] [expr {[nets] eq $n0}] [llength [refusals]]
    lassign [presspt b9] px py
    waiting_move ctm $px $py 0 20
    lappend r [g picked] [at_of b9] [expr {[nets] eq $n0}] [llength [refusals]]
    check "D2357-B5 (the user's settings) a text, and a box on the pin layer with no wire near it (what a symbol's pin is): Control-M with nothing picked and a click on each picks it alone (one thing picked: there is no wire to take), it is put 20 lower and nothing is said. The block after them, by the same door: six things picked, made 20 lower, every pin on the net it had" \
        $r [list 1 1 0 1 rect 1 0 6 {1000 320} 1 0]
    tidy
    # the put-down with Shift
    begin_case ; set ::escape_deselects 0
    block bare
    set n0 [nets] ; set w0 [wl]
    lassign [presspt b9] px py
    waiting_move ctm $px $py 0 20 1
    check "D2357-B6 (the user's settings) nothing picked, Control-M, a click on the block, the pointer taken 20 down, a click with Shift held: the move is made as by a plain click, with the wires: the block 20 lower, every pin on the net it had, no move under way" \
        [list [g picked] [at_of b9] [expr {[nets] eq $n0}] [expr {[wl] ne $w0}] [moving] [llength [refusals]]] [list 6 {1000 320} 1 1 0 0]
    tidy
    # the click that picks, with Shift held; a click with Ctrl held is no pick
    set r {}
    foreach {d sets} {ctm {} m {} m {cadence_compat 0 enable_stretch 1}} {
        begin_case ; set ::escape_deselects 0
        block bare
        foreach {v val} $sets { set ::$v $val }
        set n0 [nets] ; set s0 [sheet57]
        lassign [presspt b9] px py
        waiting_move $d $px $py 0 40 0 1
        lappend r [list [g picked] [outcome57 b9 {1000 300} $s0] [expr {[nets] eq $n0}] [list [moving] [waits]]]
        tidy
    }
    begin_case ; set ::escape_deselects 0
    block bare
    set s0 [sheet57]
    lassign [presspt b9] px py
    waiting_move ctm $px $py 0 40 0 4
    lappend r [list [g picked] [g moving] [expr {[sheet57] eq $s0}]]
    tidy
    check "D2357-B10 nothing picked, the door, a click on the block with Shift HELD, the pointer taken 40 down, a plain click: that click puts the move down, and the move is asked: REFUSED, every pin on the net it had, no move under way and none waits. By Control-M, by the key `m` of the Cadence keys, by the key `m` of the other key set with `enable_stretch` on (until issue 2357 the wait stood after such a click, the next click began the move again, and the first distance was kept without being asked). A click with Ctrl held is no pick, as before: nothing is picked, no move begins, the sheet as it was" \
        $r [list {6 refused 1 {0 0}} {6 refused 1 {0 0}} {6 refused 1 {0 0}} {0 0 1}]
    begin_case ; set ::escape_deselects 0
    block bare
    set n0 [nets] ; set s0 [sheet57]
    lassign [presspt b9] px py
    xschem unselect_all ; xschem select instance b9 ; update idletasks ; hover $px $py
    set ::CIW {} ; set ::fluid_last_move_net_change -1
    door ctm
    lassign [scr $px $py] sx sy
    xschem callback .drw 4 $sx $sy 0 1 0 1 ; update idletasks ; xschem callback .drw 5 $sx $sy 0 1 0 257 ; update idletasks
    hover $px [expr {$py + 20}] ; hover $px [expr {$py + 40}] ; clickat $px [expr {$py + 40}] ; update idletasks
    check "D2357-B11 (the user's settings) the block picked FIRST, Control-M, a click on it with Shift held, the pointer taken 40 down, a plain click: the move is put down by that click and REFUSED, the block where it was, every pin on the net it had, no move under way and none waits (until issue 2357 the block was kept 40 lower, the nets not the ones of before, and nothing was said)" \
        [list [outcome57 b9 {1000 300} $s0] [expr {[nets] eq $n0}] [list [moving] [waits]]] [list refused 1 {0 0}]
    tidy
    begin_case ; set ::escape_deselects 0
    block bare
    set w0 [wl]
    lassign [presspt b9] px py
    waiting_move plain $px $py 0 40 0 1
    check "D2357-B12 (the user's settings) the move WITHOUT its wires (`xschem move_objects`, the command of Edit > `Move objects`) with nothing picked, a click on the block with Shift held, the pointer taken 40 down, a plain click: that click puts the move down: the block 40 lower, the wires where they were (this door leaves them, and says nothing), no move under way and none waits (until issue 2357 a move was still under way after that click)" \
        [list [g picked] [at_of b9] [expr {[wl] eq $w0}] [list [moving] [waits]] [llength [refusals]]] [list 1 {1000 340} 1 {0 0} 0]
    tidy
    # two things picked by a typed line while the move waits
    begin_case ; set ::escape_deselects 0
    block bare
    set n0 [nets] ; set s0 [sheet57]
    lassign [presspt b9] px py
    xschem unselect_all ; update idletasks ; hover $px $py
    set ::CIW {} ; set ::fluid_last_move_net_change -1
    door ctm
    xschem select instance b9 ; xschem select instance l80 ; update idletasks
    set r [list [waits] [nsel]]
    clickat $px $py ; update idletasks
    lappend r [nsel] [moving]
    hover $px [expr {$py + 10}] ; hover $px [expr {$py + 20}] ; clickat $px [expr {$py + 20}] ; update idletasks
    lappend r [expr {[nets] eq $n0}] [moving]
    check "D2357-B7 (the user's settings) nothing picked, Control-M; while the move waits the block and the label of its uppermost wire are picked by typed lines (the move still waits, two things picked); a click on the block: the wires on the pins of BOTH are taken (seven things picked: the two, the wire between them whole, four wire ends) and the move begins. Put 20 down: every pin on the net it had, no move under way" \
        $r [list 1 2 7 1 1 0]
    tidy
    # each setting off once
    set r {}
    foreach sets {{persistent_command 0} {incremental_select 0} {en_pin_select 0}} {
        begin_case ; set ::escape_deselects 0
        block bare
        foreach {v val} $sets { set ::$v $val }
        set n0 [nets] ; set s0 [sheet57]
        lassign [presspt b9] px py
        waiting_move ctm $px $py 0 40
        lappend r [list [g picked] [outcome57 b9 {1000 300} $s0] [expr {[nets] eq $n0}]]
        tidy
    }
    check "D2357-B8 (the user's settings, and one of `persistent_command`, `incremental_select`, `en_pin_select` off in turn) nothing picked, Control-M, a click on the block, the pointer taken 40 down, a click: the same in each: six things picked, REFUSED, every pin on the net it had" \
        $r [list {6 refused 1} {6 refused 1} {6 refused 1}]
    begin_case ; set ::escape_deselects 0
    block bare
    set ::cadence_compat 0 ; set ::enable_stretch 1
    set n0 [nets] ; set w0 [wl] ; set s0 [sheet57]
    lassign [presspt b9] px py
    waiting_move ctm $px $py 0 40
    set r [list [g picked] [at_of b9] [expr {[wl] eq $w0}] [llength [refusals]]]
    xschem undo ; xschem unselect_all ; update idletasks
    set ::cadence_compat 0 ; set ::enable_stretch 1
    lappend r [expr {[sheet57] eq $s0}]
    waiting_move m $px $py 0 40
    lappend r [g picked] [outcome57 b9 {1000 300} $s0]
    check "D2357-B9 (the other key set, `enable_stretch` on) there Control-M is the move WITHOUT the wires, and with nothing picked it stays so: one thing picked, the block 40 lower, the wires where they were, nothing said. Taken back; the key `m` is there the move with the wires: six things picked, REFUSED" \
        $r [list 1 {1000 340} 1 0 1 6 refused]
    tidy
}

# ---------------------------------------------------------------- C: after a refusal, after a made move
group C {
    foreach {tag pc} {1 1 2 0} {
        begin_case ; set ::escape_deselects 0
        block bare
        set sB [sheet57]
        xschem select instance l80 ; xschem move_objects -10 0 ; xschem unselect_all ; update idletasks
        set ::persistent_command $pc
        set n0 [nets] ; set s0 [sheet57]
        lassign [presspt b9] px py
        waiting_move ctm $px $py 0 40
        set r [list [outcome57 b9 {1000 300} $s0] [list [selnames] [nsel]] [list [moving] [waits]] [expr {!$SAYS || [line] eq $SHORT57}] [said_is $SAID_PLAIN57] [llength [refusals]]]
        clickat 1000 600 ; update idletasks
        lappend r [list [nsel] [moving] [waits]]
        ukey ; update idletasks
        lappend r [at_of l80] [expr {[sheet57] eq $sB}]
        check "D2357-C$tag (the user's settings, `persistent_command` $pc) a label moved 10 to the left first; then nothing picked, Control-M, a click on the block, 40 down, a click: REFUSED, and after it the block is the one thing picked (the wire ends are let go), no move is under way and none waits, the status line says the short sentence where there is a Command window, the Command window the whole one, once. A click on the empty sheet next lets the block go and begins nothing. `u` next takes back the label's move (the refused gesture left no step of its own): the sheet of before that move" \
            $r [list refused {b9 1} {0 0} 1 1 $TOLD {0 0 0} {790 260} 1]
        tidy
    }
    begin_case ; set ::escape_deselects 0
    block bare
    set n0 [nets] ; set s0 [sheet57] ; set i0 [xschem get instances] ; set w0 [longwires]
    lassign [presspt b9] px py
    waiting_move ctm $px $py 0 40
    set r [list [outcome57 b9 {1000 300} $s0] [list [selnames] [nsel]]]
    key 65535 ; update idletasks
    lappend r [list [expr {$i0 - [xschem get instances]}] [expr {[longwires] eq $w0}]]
    ukey ; update idletasks
    lappend r [expr {[sheet57] eq $s0}]
    check "D2357-C3 (the user's settings) the same refusal, then the Delete key: the block alone goes (one device fewer, every wire where it was). `u`: the sheet of before, the block back on its wires" \
        $r [list refused {b9 1} {1 1} 1]
    tidy
    begin_case ; set ::escape_deselects 0
    block bare
    set n0 [nets] ; set s0 [sheet57]
    lassign [presspt b9] px py
    waiting_move ctm $px $py 0 20
    set sA [sheet57]
    set r [list [outcome57 b9 {1000 300} $s0] [expr {[nets] eq $n0}] [list [selnames] [nsel]] [list [moving] [waits]]]
    ukey ; update idletasks ; lappend r [expr {[sheet57] eq $s0}]
    Ukey ; update idletasks ; lappend r [expr {[sheet57] eq $sA}] [expr {[nets] eq $n0}]
    check "D2357-C4 (the user's settings) nothing picked, Control-M, a click on the block, 20 down, a click: made, every pin on the net it had; the block is the one thing picked, no move under way and none waits. `u` once: the sheet of before the gesture, block and wires. `U`: the sheet of after it, every pin on the net it had" \
        $r [list made 1 {b9 1} {0 0} 1 1 1]
    tidy
    begin_case ; set ::escape_deselects 0
    block bare
    set n0 [nets] ; set s0 [sheet57] ; set w0 [wl]
    lassign [presspt b9] px py
    xschem unselect_all ; update idletasks ; hover $px $py
    door ctm ; clickat $px $py ; update idletasks
    set r [list [nsel] [moving]]
    hover $px [expr {$py + 20}] ; esc ; update idletasks
    lappend r [moving] [waits] [expr {[sheet57] eq $s0}] [expr {[nsel] <= 1}]
    xschem unselect_all ; update idletasks ; hover $px $py
    xschem move_objects ; update idletasks ; clickat $px $py
    hover $px [expr {$py + 20}] ; hover $px [expr {$py + 40}] ; clickat $px [expr {$py + 40}] ; update idletasks
    lappend r [at_of b9] [expr {[wl] eq $w0}] [llength [refusals]]
    check "D2357-C5 (the user's settings) nothing picked, Control-M, a click on the block (six things picked, the move under way), the pointer taken 20 down, Escape: the move is given up, none waits, the sheet as before, the wire ends let go. Then the move WITHOUT its wires (`xschem move_objects`, the command of Edit > `Move objects`), a click on the block, 40 down, a click: the block goes alone and the wires stay where they are, as that door says: nothing of the move given up is left" \
        $r [list 6 1 0 0 1 1 {1000 340} 1 0]
    tidy
    # the two forms beside each other: the grab runs once in each
    begin_case ; set ::escape_deselects 0
    block bare
    set n0 [nets] ; set s0 [sheet57]
    lassign [presspt b9] px py
    waiting_move ctm $px $py 0 40
    set r [list [g picked] [outcome57 b9 {1000 300} $s0] [list [selnames] [nsel]]]
    tidy
    begin_case ; set ::escape_deselects 0
    block bare
    set n0 [nets] ; set s0 [sheet57]
    lassign [presspt b9] px py
    xschem unselect_all ; xschem select instance b9 ; update idletasks ; hover $px $py
    set ::CIW {} ; set ::fluid_last_move_net_change -1
    door ctm
    set r2 [list [nsel]]
    clickat $px $py ; update idletasks
    lappend r2 [nsel]
    hover $px [expr {$py + 20}] ; hover $px [expr {$py + 40}] ; clickat $px [expr {$py + 40}] ; update idletasks
    lappend r2 [outcome57 b9 {1000 300} $s0] [list [selnames] [nsel]] [expr {[nets] eq $n0}]
    check "D2357-C6 (the user's settings) the two forms beside each other, 40 down. Nothing picked, Control-M, a click on the block: six things picked at the click, REFUSED, the block the one thing picked after. The block picked FIRST, then Control-M (the key takes the wires: six things picked while the move waits), a click on it (still six: the click takes nothing a second time), a click 40 down: REFUSED the same, the block the one thing picked after, every pin on the net it had" \
        [list $r $r2] [list {6 refused {b9 1}} {6 6 refused {b9 1} 1}]
    tidy
}

# ---------------------------------------------------------------- W: the wait and a thing already in hand
proc ui2 {} { xschem get ui_state2 }
proc copying {} { expr {([xschem get ui_state] & 64) != 0} }
# a click with a modifier held (1 Shift, 4 Ctrl): the press, and the release with the button's bit
proc modclick {x y st} {
    lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 4 $sx $sy 0 1 0 $st ; update idletasks ; xschem callback .drw 5 $sx $sy 0 1 0 [expr {$st | 256}] ; update idletasks
}
# A copy that waits, in the user's form: nothing picked, the pointer on x y, the key `c`
# (d key) or `xschem copy_objects` typed (d typed), a click there with the modifier st1
# held (0 none), the pointer taken dx dy away in two steps, a plain click. Leaves in ::G
# what the first click left.
proc waiting_copy {d x y dx dy st1} {
    xschem unselect_all ; update idletasks ; hover $x $y
    if {$d eq {key}} { key 99 } else { typed {xschem copy_objects} }
    update idletasks
    set ::G [list waited [waits]]
    if {$st1} { modclick $x $y $st1 } else { clickat $x $y ; update idletasks }
    lappend ::G picked [nsel] copying [copying]
    hover [expr {$x + $dx / 2}] [expr {$y + $dy / 2}] ; hover [expr {$x + $dx}] [expr {$y + $dy}]
    clickat [expr {$x + $dx}] [expr {$y + $dy}] ; update idletasks
}
group W {
    # what ui_state2 is after the put-down of a move that waited: the block picked first,
    # the door, a click, 20 down, a click
    set U0 {}
    foreach d {ctm typed} {
        begin_case ; set ::escape_deselects 0
        block bare
        lassign [presspt b9] px py
        xschem unselect_all ; xschem select instance b9 ; update idletasks ; hover $px $py
        door $d
        clickat $px $py ; update idletasks
        hover $px [expr {$py + 10}] ; hover $px [expr {$py + 20}] ; clickat $px [expr {$py + 20}] ; update idletasks
        lappend U0 [ui2]
        tidy
    }
    begin_case ; set ::escape_deselects 0
    block bare
    set n0 [nets] ; set s0 [sheet57]
    lassign [presspt b9] px py
    waiting_move ctm $px $py 0 20 1 1
    set r [list [g picked] [outcome57 b9 {1000 300} $s0] [expr {[nets] eq $n0}] [list [moving] [waits]] [expr {[ui2] == [lindex $U0 0]}]]
    hover $px [expr {$py + 20}] ; clickat $px [expr {$py + 20}] ; update idletasks
    lappend r [list [moving] [waits]] [at_of b9]
    check "D2357-W1 (the user's settings) nothing picked, Control-M, a click on the block with Shift held, the pointer taken 20 down, a click with Shift STILL held: that click puts the move down: made, every pin on the net it had, no move under way and none waits, `ui_state2` what it is after the put-down of a move that waited with the block picked first. A plain click on the block after it takes nothing in hand: the block stays 20 lower" \
        $r [list 6 made 1 {0 0} 1 {0 0} {1000 320}]
    tidy
    # a door that waits, chosen while a move is in hand
    set r {}
    foreach d {stretch plain} {
        begin_case ; set ::escape_deselects 0
        block bare
        set n0 [nets] ; set s0 [sheet57]
        lassign [presspt b9] px py
        xschem unselect_all ; xschem select instance b9 ; update idletasks ; hover $px $py
        set ::CIW {} ; set ::fluid_last_move_net_change -1
        door m
        set e [list [list [moving] [waits] [nsel]]]
        if {$d eq {plain}} { door plain } elseif {$GUI} { door menu } else { door typed }
        lappend e [list [moving] [waits] [nsel]]
        hover $px [expr {$py + 10}] ; hover $px [expr {$py + 20}] ; clickat $px [expr {$py + 20}] ; update idletasks
        lappend e [outcome57 b9 {1000 300} $s0] [expr {[nets] eq $n0}] [list [moving] [waits]] [expr {[ui2] == [lindex $U0 1]}] [list [selnames] [nsel]]
        lappend r $e
        tidy
    }
    check "D2357-W2 (the user's settings) the block picked, the key `m` (the move in hand with its wires: six things picked), then a door that waits is chosen with the move still in hand: the Edit menu's `Move objects stretching attached wires` (its command where there is no display), and in a second sheet `xschem move_objects`, the command of Edit > `Move objects`. The move stays in hand and a wait stands beside it. One click 20 down: the move in hand is put down by that click, made, every pin on the net it had, no move under way and none waits, `ui_state2` what it is after the put-down of a move that waited. After either the block alone is what is picked (with a thing in hand the entry with the wires takes none; until issue 2357 it took the wires on the pins of what was in hand and left them picked)" \
        $r [list [list {1 0 6} {1 1 6} made 1 {0 0} 1 {b9 1}] [list {1 0 6} {1 1 6} made 1 {0 0} 1 {b9 1}]]
    # a symbol taken in hand while a move or a copy waits
    set r {}
    foreach d {move copy} {
        begin_case ; set ::escape_deselects 0
        block bare
        lassign [presspt b9] px py
        xschem unselect_all ; update idletasks ; hover $px $py
        if {$d eq {move}} { door ctm } else { key 99 }
        set e [list [waits]]
        set ni [xschem get instances]
        hover 1000 500
        xschem place_symbol devices/res.sym
        update idletasks
        lappend e [list [moving] [waits]]
        hover 1000 480 ; hover 1000 500 ; clickat 1000 500 ; update idletasks
        lappend e [list [moving] [copying] [waits]] [expr {[xschem get instances] - $ni}]
        esc ; update idletasks
        lappend e [expr {[xschem get instances] - $ni}] [at_of b9]
        lappend r $e
        tidy
    }
    check "D2357-W3 (the user's settings) nothing picked, Control-M (the move waits), then a resistor is taken in hand (`xschem place_symbol devices/res.sym`: the wait is given up when the symbol is taken in hand, as a move under way is, issue 2410: {something rides the pointer, nothing waits}), one click on the empty sheet: the resistor is placed by that click, nothing in hand and nothing waits; Escape after it takes nothing away: one device more, the block where it was. The same with a COPY that waits (the key `c` with nothing picked)" \
        $r [list [list 1 {1 0} {0 0 0} 1 1 {1000 300}] [list 1 {1 0} {0 0 0} 1 1 {1000 300}]]
    # a copy that waits, picked with Shift or Ctrl held
    set r {}
    foreach {d st1} {key 0 key 1 key 4 typed 1} {
        begin_case ; set ::escape_deselects 0
        block bare
        set w0 [wl]
        lassign [presspt b9] px py
        set ni [xschem get instances]
        waiting_copy $d $px $py 0 80 $st1
        set e [list [g waited] [g picked] [g copying] [expr {[xschem get instances] - $ni}] [list [copying] [waits]] [at_of b9]]
        hover 600 600 ; clickat 600 600 ; update idletasks
        lappend e [expr {[xschem get instances] - $ni}] [list [copying] [waits]] [expr {[wl] eq $w0}]
        lappend r $e
        tidy
    }
    check "D2357-W4 (the user's settings) a COPY that waits: nothing picked, the key `c`, a click on the block (it is picked and the copy begins), the pointer taken 80 down, a plain click: the copy is put down by that click: one device more, the block where it was, no copy under way and none waits; a click on the empty sheet after it changes nothing. The same with Shift held at the click that picks, with Ctrl held at it (for a copy a click with Ctrl picks), and by `xschem copy_objects` typed with Shift at the pick (until issue 2357 the wait stood after such a click: the click where the copy should go began the copy again and it stayed in hand)" \
        $r [list {1 1 1 1 {0 0} {1000 300} 1 {0 0} 1} {1 1 1 1 {0 0} {1000 300} 1 {0 0} 1} {1 1 1 1 {0 0} {1000 300} 1 {0 0} 1} {1 1 1 1 {0 0} {1000 300} 1 {0 0} 1}]
    # a door that waits chosen while a COPY is in hand, and a copy that waits chosen while a move is in hand
    set r {}
    foreach {inhand wait} {copy move move copy} {
        begin_case ; set ::escape_deselects 0
        block bare
        set w0 [wl] ; set n0 [nets]
        lassign [presspt b9] px py
        set ni [xschem get instances]
        xschem unselect_all ; xschem select instance b9 ; update idletasks ; hover $px $py
        set ::CIW {} ; set ::fluid_last_move_net_change -1
        if {$inhand eq {copy}} { key 99 } else { key 109 4 }
        if {$inhand eq {move}} { clickat $px $py ; update idletasks }
        set e [list [list [moving] [copying] [waits]]]
        hover $px [expr {$py + 40}]
        if {$wait eq {move}} { xschem move_objects } else { xschem copy_objects }
        update idletasks
        lappend e [list [moving] [copying] [waits]]
        hover $px [expr {$py + 80}] ; clickat $px [expr {$py + 80}] ; update idletasks
        lappend e [list [moving] [copying] [waits]] [expr {[xschem get instances] - $ni}] [at_of b9]
        if {$inhand eq {move}} { lappend e [expr {[nets] eq $n0}] [llength [refusals]] [lmv57 net_change] }
        lappend r $e
        tidy
    }
    check "D2357-W5 (the user's settings) the block picked and its COPY in hand (the key `c`), then `xschem move_objects`, the command of Edit > `Move objects` (a move waits beside the copy in hand), one click 80 down: the copy is put down by that click: one device more, the block where it was, nothing in hand and nothing waits (until issue 2357 a move began beside the copy in hand). And the block in hand with its wires by Control-M and a click, then `xschem copy_objects`, the command of Edit > `Duplicate objects` (a copy waits beside the move in hand), one click 80 down: the move is put down by that click and asked: made, the block 80 lower, every pin on the net it had, nothing refused, no device more, nothing in hand and nothing waits (until issue 2357 a copy began beside the move in hand: both in hand after that click)" \
        $r [list [list {0 1 0} {0 1 1} {0 0 0} 1 {1000 300}] [list {1 0 0} {1 0 1} {0 0 0} 0 {1000 380} 1 0 0]]
    # the door's mark for the session log, up beside a move in hand
    begin_case ; set ::escape_deselects 0
    block bare
    set n0 [nets] ; set s0 [sheet57]
    lassign [presspt b9] px py
    xschem unselect_all ; xschem select instance b9 ; update idletasks ; hover $px $py
    set ::CIW {} ; set ::fluid_last_move_net_change -1
    door ctm
    set r [list [list [moving] [waits] [expr {([ui2] & 65536) != 0}]]]
    xschem move_objects start $px $py ; update idletasks
    lappend r [list [moving] [waits] [expr {([ui2] & 65536) != 0}]]
    hover $px [expr {$py + 10}] ; hover $px [expr {$py + 20}] ; clickat $px [expr {$py + 20}] ; update idletasks
    lappend r [outcome57 b9 {1000 300} $s0] [expr {[nets] eq $n0}] [list [moving] [waits]] [expr {[ui2] == [lindex $U0 0]}]
    check "D2357-W8 (the user's settings) the block picked, Control-M (the door takes its wires and raises its mark for the session log in `ui_state2`; the move waits), then a script begins the move itself (`xschem move_objects start` at the block: the move in hand, the wait and the mark still up beside it), one click 20 down: the move in hand is put down by that click: made, every pin on the net it had, nothing in hand and nothing waits, the mark down: `ui_state2` what it is after the put-down of a move that waited" \
        $r [list {0 1 1} {1 1 1} made 1 {0 0} 1]
    tidy
    # a copy that waits: Shift at the pick AND at the put-down, then one more plain click
    begin_case ; set ::escape_deselects 0
    block bare
    lassign [presspt b9] px py
    waiting_copy key $px $py 0 80 0
    set u0 [xschem get ui_state]
    tidy
    begin_case ; set ::escape_deselects 0
    block bare
    lassign [presspt b9] px py
    set ni [xschem get instances]
    xschem unselect_all ; update idletasks ; hover $px $py
    key 99
    modclick $px $py 1
    set r [list [list [copying] [waits]]]
    hover $px [expr {$py + 40}] ; hover $px [expr {$py + 80}]
    modclick $px [expr {$py + 80}] 1
    lappend r [expr {[xschem get instances] - $ni}] [list [copying] [waits]] [expr {[xschem get ui_state] == $u0}]
    hover $px $py ; clickat $px $py ; update idletasks
    lappend r [list [moving] [copying] [waits]] [selnames] [expr {[xschem get instances] - $ni}]
    check "D2357-W6 (the user's settings) a COPY that waits: nothing picked, the key `c`, a click on the block with Shift held (the copy begins, the wait still stands), the pointer taken 80 down, a click with Shift STILL held: the copy is put down by that click: one device more, no copy under way and none waits, `ui_state` what it is after a plain put-down of a copy that waited. One more plain click on the block takes nothing in hand: the block is what is picked, no device more" \
        $r [list {1 1} 1 {0 0} 1 {0 0 0} b9 1]
    tidy
    # the door that takes the wires, chosen with a move WITHOUT its wires or a copy in hand
    set r {}
    foreach {scene how} {move menu move typed copy menu copy typed} {
        begin_case ; set ::escape_deselects 0
        block bare
        set w0 [wl]
        lassign [presspt b9] px py
        set ni [xschem get instances]
        xschem unselect_all ; update idletasks ; hover $px $py
        if {$scene eq {move}} { door plain } else { key 99 }
        clickat $px $py ; update idletasks
        set ::CIW {}
        set e [list [list [moving] [copying] [waits] [nsel]]]
        if {$how eq {typed}} { typed {xschem move_objects stretch} } elseif {$GUI} { door menu } else { door typed }
        lappend e [list [moving] [copying] [waits] [nsel]] [llength [lsearch -all -inline -glob $::CIW {*in hand*next click*}]]
        set dy [expr {$scene eq {move} ? 20 : 80}]
        hover $px [expr {$py + $dy / 2}] ; hover $px [expr {$py + $dy}] ; clickat $px [expr {$py + $dy}] ; update idletasks
        lappend e [list [moving] [copying] [waits]] [expr {[xschem get instances] - $ni}] [at_of b9] [expr {[wl] eq $w0}] [expr {[ui2] == [lindex $U0 0]}]
        lappend r $e
        tidy
    }
    check "D2357-W7 (the user's settings) the door that takes the wires, chosen with a thing in hand. The block in hand WITHOUT its wires (`xschem move_objects`, the command of Edit > `Move objects`, a click on the block), then Edit > `Move objects stretching attached wires` (its command where there is no display), and in a second sheet the line `xschem move_objects stretch` typed: the door takes NO wire (one thing picked as before it), one line in the Command window says that what is in hand is put down as it is by the next click, a wait stands beside the move. The click 20 down puts the block down alone: the wires where they were, nothing in hand, nothing waits. The same two with the block's COPY in hand (the key `c`, a click on the block), a click 80 down: one device more, every wire where it was, nothing in hand, nothing waits. After each `ui_state2` is what it is after the put-down of a move that waited (until issue 2357 the door took the wire ends on the pins: the click put the block down with wires nobody had in hand, and for a copy five wires ran from the original's wire ends to the copy's pins)" \
        $r [list [list {1 0 0 1} {1 0 1 1} 1 {0 0 0} 0 {1000 320} 1 1] [list {1 0 0 1} {1 0 1 1} 1 {0 0 0} 0 {1000 320} 1 1] [list {0 1 0 1} {0 1 1 1} 1 {0 0 0} 1 {1000 300} 1 1] [list {0 1 0 1} {0 1 1 1} 1 {0 0 0} 1 {1000 300} 1 1]]
    # the word `kissing` at the same door, with a thing in hand
    set r {}
    foreach {scene line} {move {xschem move_objects kissing stretch} move {xschem move_objects kissing} copy {xschem move_objects kissing stretch} copy {xschem move_objects kissing}} {
        begin_case ; set ::escape_deselects 0
        block bare
        set w0 [wl]
        lassign [presspt b9] px py
        set ni [xschem get instances]
        xschem unselect_all ; update idletasks ; hover $px $py
        if {$scene eq {move}} { door plain } else { key 99 }
        clickat $px $py ; update idletasks
        set ::CIW {}
        typed $line
        set e [list [list [moving] [copying] [waits] [nsel]] [llength [lsearch -all -inline -glob $::CIW {*in hand*next click*}]]]
        set dy [expr {$scene eq {move} ? 20 : 80}]
        hover $px [expr {$py + $dy / 2}] ; hover $px [expr {$py + $dy}] ; clickat $px [expr {$py + $dy}] ; update idletasks
        lappend e [list [moving] [copying] [waits]] [expr {[xschem get instances] - $ni}] [at_of b9] [expr {[wl] eq $w0}]
        # the door's own mark for a move that adds wires: were it left up, the next move, typed with no word, would add them
        xschem unselect_all ; xschem select instance b9 ; update idletasks
        set w1 [xschem get wires]
        xschem move_objects 200 0 ; update idletasks
        lappend e [expr {[xschem get wires] - $w1}]
        lappend r $e
        tidy
    }
    check "D2357-W9 (the user's settings) the same door with the word `kissing`, a thing in hand: `xschem move_objects kissing stretch` and `xschem move_objects kissing` typed with the block in hand WITHOUT its wires (20 down), and with the block's COPY in hand (80 down): the door arms nothing of its own (one thing picked, the one line said once), the click puts down the block alone or the copy alone, every wire where it was, and the next move, typed with no word, adds no wire" \
        $r [list [list {1 0 1 1} 1 {0 0 0} 0 {1000 320} 1 0] [list {1 0 1 1} 1 {0 0 0} 0 {1000 320} 1 0] [list {0 1 1 1} 1 {0 0 0} 1 {1000 300} 1 0] [list {0 1 1 1} 1 {0 0 0} 1 {1000 300} 1 0]]
    # the COPY door's own words, with a thing in hand
    set r {}
    foreach {scene line} {move {xschem copy_objects kissing} move {xschem copy_objects stretch} move {xschem copy_objects kissing stretch} copy {xschem copy_objects kissing} copy {xschem copy_objects stretch} copy {xschem copy_objects kissing stretch}} {
        begin_case ; set ::escape_deselects 0
        block bare
        set w0 [wl]
        lassign [presspt b9] px py
        set ni [xschem get instances]
        xschem unselect_all ; update idletasks ; hover $px $py
        if {$scene eq {move}} { door plain } else { key 99 }
        clickat $px $py ; update idletasks
        set ::CIW {}
        typed $line
        set e [list [list [moving] [copying] [waits] [nsel]] [llength [lsearch -all -inline -glob $::CIW {*in hand*next click*}]]]
        set dy [expr {$scene eq {move} ? 20 : 80}]
        hover $px [expr {$py + $dy / 2}] ; hover $px [expr {$py + $dy}] ; clickat $px [expr {$py + $dy}] ; update idletasks
        lappend e [list [moving] [copying] [waits]] [expr {[xschem get instances] - $ni}] [at_of b9] [expr {[wl] eq $w0}]
        xschem unselect_all ; xschem select instance b9 ; update idletasks
        set w1 [xschem get wires]
        xschem move_objects 200 0 ; update idletasks
        lappend e [expr {[xschem get wires] - $w1}]
        lappend r $e
        tidy
    }
    check "D2357-W10 (the user's settings) the COPY door's own words with a thing in hand: `xschem copy_objects kissing`, `xschem copy_objects stretch` and `xschem copy_objects kissing stretch` typed with the block in hand WITHOUT its wires (20 down), and with the block's COPY in hand (80 down): the door arms nothing of its own (one thing picked, one line said once), the click puts down the block alone or the copy alone, every wire where it was, and the next move, typed with no word, adds no wire" \
        $r [list [list {1 0 1 1} 1 {0 0 0} 0 {1000 320} 1 0] [list {1 0 1 1} 1 {0 0 0} 0 {1000 320} 1 0] [list {1 0 1 1} 1 {0 0 0} 0 {1000 320} 1 0] [list {0 1 1 1} 1 {0 0 0} 1 {1000 300} 1 0] [list {0 1 1 1} 1 {0 0 0} 1 {1000 300} 1 0] [list {0 1 1 1} 1 {0 0 0} 1 {1000 300} 1 0]]
}

# ---------------------------------------------------------------- L: the session log
# The lines given again in a fresh xschem (its own process), on the bench saved as $bench:
# answers what `replay_action_log` raised, what the sheet is at the end and what a script
# reads of the last move there.
proc fresh_replay57 {bench lines} {
    set lf [file join $::scratch replay_2357.log]
    set out [file join $::scratch replay_2357.out]
    set pr [file join $::scratch replay_2357.tcl]
    set rc [file join $::scratch replay_2357.rc]
    set er [file join $::scratch replay_2357.err]
    wfile $lf [join $lines \n]
    wfile $rc "set XSCHEM_LIBRARY_DEFS {$::XSCHEM_LIBRARY_DEFS}\nset library_registry_defs_only 1\nset XSCHEM_LIBRARY_PATH {}\nset no_recent_files 1\nset startup_quiz 0\nset autosave_backup 0\nset netlist_dir {$::netlist_dir}"
    set t {}
    foreach p {wl sheet57 nets lmv57 user_settings} { append t [list proc $p [info args $p] [info body $p]] \n }
    append t "user_settings ; set ::autosave_backup 0 ; set ::escape_deselects 0\n"
    append t "xschem zoom_full ; update idletasks\n"
    append t "set rc \[catch {replay_action_log [list $lf]} err\]\n"
    append t "update idletasks\n"
    append t "set f \[open [list $out] w\] ; puts \$f \[list raised \$rc sheet \[sheet57\] nets \[nets\] net_change \[lmv57 net_change\] waits \[expr {(\[xschem get ui_state\] & 65536) != 0}\]\] ; close \$f\n"
    append t "xschem set_modify 0\ncatch {xschem exit closewindow force}\nexit\n"
    wfile $pr $t
    catch {exec timeout 150 [info nameofexecutable] --nolog --rcfile $rc --script $pr $bench >& $er}
    set r {raised nofile sheet {} nets {} net_change none waits none}
    if {[file exists $out]} { set r [string trim [rbin $out]] }
    file delete $out $pr $rc $lf $er
    return $r
}
# the bench saved, the steps, the lines the log gained: answers the lines, the session's end
# (sheet and nets) and the replay's answer
proc session57 {steps} {
    set L57 [file join $::scratch moved_2357.sch]
    begin_case ; set ::escape_deselects 0
    block bare
    xschem saveas $L57 schematic
    xschem zoom_full ; update idletasks
    set ::N0 [nets] ; set ::S0 [sheet57]
    lassign [presspt b9] ::PX ::PY
    xschem log_action {# start of the steps}
    set g0 [logsize]
    uplevel #0 $steps
    update idletasks
    set sess [list [sheet57] [nets]] ; set ::AT1 [at_of b9] ; set ::NC1 [lmv57 net_change]
    xschem log_action {# end of the steps}
    set lines {}
    foreach l [loggained $g0] { if {$l ne {# end of the steps}} { lappend lines $l } }
    tidy
    set fr [fresh_replay57 $L57 $lines]
    file delete $L57 [file join $::scratch moved_2357~.sch]
    list $lines $sess $fr
}
proc moves_of {lines} { set mv {} ; foreach l $lines { if {[string match {xschem move_objects*} $l]} { lappend mv $l } } ; return $mv }
proc fend {fr} { set e {} ; catch { set e [list [dict get $fr sheet] [dict get $fr nets]] } ; return $e }
proc fget {fr k} { set e none ; catch { set e [dict get $fr $k] } ; return $e }
group L {
    if {[logfile] eq {}} {
        puts "skip: D2357-L1 to D2357-L10 the lines of a move or a copy that waited given again in a fresh xschem -- the log is off here (--nolog); the rows run with --logdir and on the display lane of the full regression"
    } else {
        lassign [session57 {waiting_move ctm $::PX $::PY 0 20}] lines sess fr
        check "D2357-L1 in two processes: the block saved as a bench; nothing picked, Control-M, a click on the block, 20 down, a click (made): the log holds the click's line and the move as ONE line, `xschem move_objects 0 20 stretch`; the lines given again in a fresh xschem end on the session's sheet with the session's nets, every pin on the net it had, and no move waits there" \
            [list [moves_of $lines] $AT1 [expr {[lindex $sess 1] eq $N0}] [expr {$sess eq [fend $fr]}] [fget $fr raised] [fget $fr waits]] [list {{xschem move_objects 0 20 stretch}} {1000 320} 1 1 0 0]
        lassign [session57 {waiting_move ctm $::PX $::PY 0 40}] lines sess fr
        check "D2357-L2 in two processes: the same, 40 down (refused): the move's line is `xschem move_objects 0 40 stretch`; given again in a fresh xschem it is refused there too: the session's sheet, which is the one of before, and the same count of a net change" \
            [list [moves_of $lines] $AT1 [expr {[lindex $sess 0] eq $S0}] [expr {$sess eq [fend $fr]}] [fget $fr raised] [fget $fr net_change] $NC1] [list {{xschem move_objects 0 40 stretch}} {1000 300} 1 1 0 1 1]
        lassign [session57 {xschem unselect_all ; hover $::PX $::PY ; typed {xschem move_objects stretch} ; clickat $::PX $::PY ; hover $::PX [expr {$::PY + 10}] ; hover $::PX [expr {$::PY + 20}] ; clickat $::PX [expr {$::PY + 20}]}] lines sess fr
        check "D2357-L3 in two processes: nothing picked, `xschem move_objects stretch` typed in the Command window (the start is a line of the log), a click on the block, 20 down, a click: the typed line took no wire (nothing was picked), the click did, so the move's line carries the word: `xschem move_objects stretch`, then `xschem move_objects 0 20 stretch`; given again in a fresh xschem the lines end on the session's sheet with every pin on the net it had, and no move waits" \
            [list [moves_of $lines] $AT1 [expr {[lindex $sess 1] eq $N0}] [expr {$sess eq [fend $fr]}] [fget $fr raised] [fget $fr waits]] [list {{xschem move_objects stretch} {xschem move_objects 0 20 stretch}} {1000 320} 1 1 0 0]
        lassign [session57 {waiting_move ctsm $::PX $::PY 0 20}] lines sess fr
        check "D2357-L4 in two processes: nothing picked, Control-Shift-M, a click on the block, 20 down, a click (made): the move's line is `xschem move_objects 0 20 kissing stretch`; given again in a fresh xschem the lines end on the session's sheet with every pin on the net it had" \
            [list [moves_of $lines] $AT1 [expr {[lindex $sess 1] eq $N0}] [expr {$sess eq [fend $fr]}] [fget $fr raised]] [list {{xschem move_objects 0 20 kissing stretch}} {1000 320} 1 1 0]
        lassign [session57 {waiting_move ctm $::PX $::PY 0 20 0 1}] lines sess fr
        check "D2357-L6 in two processes: nothing picked, Control-M, a click on the block with Shift held, 20 down, a plain click (made): the log holds the move as ONE line, `xschem move_objects 0 20 stretch`; given again in a fresh xschem the lines end on the session's sheet with every pin on the net it had (until issue 2357 a move was still under way after that click and the log held no line of the distance)" \
            [list [moves_of $lines] $AT1 [expr {[lindex $sess 1] eq $N0}] [expr {$sess eq [fend $fr]}] [fget $fr raised]] [list {{xschem move_objects 0 20 stretch}} {1000 320} 1 1 0]
        lassign [session57 {waiting_copy key $::PX $::PY 0 80 1}] lines sess fr
        set cp {} ; foreach l $lines { if {[string match {xschem copy_objects*} $l]} { lappend cp $l } }
        check "D2357-L7 in two processes: a COPY that waits: nothing picked, the key `c`, a click on the block with Shift held, 80 down, a plain click: the log holds the copy as ONE line, `xschem copy_objects 0 80`; the lines given again in a fresh xschem end on the session's sheet, one device more, and nothing waits there (until issue 2357 the copy was still in hand after that click and the log held no line of it)" \
            [list $cp [expr {[llength [lindex [lindex $sess 0] 1]] - [llength [lindex $S0 1]]}] [expr {$sess eq [fend $fr]}] [fget $fr raised] [fget $fr waits]] [list {{xschem copy_objects 0 80}} 1 1 0 0]
        set r {}
        foreach {scene how} {move menu move typed copy menu copy typed} {
            set dy [expr {$scene eq {move} ? 20 : 80}]
            set st "xschem unselect_all ; update idletasks ; hover \$::PX \$::PY ; [expr {$scene eq {move} ? {door plain} : {key 99}}] ; clickat \$::PX \$::PY ; update idletasks ; [expr {$how eq {typed} ? {typed {xschem move_objects stretch}} : {door menu}}] ; hover \$::PX \[expr {\$::PY + $dy / 2}\] ; hover \$::PX \[expr {\$::PY + $dy}\] ; clickat \$::PX \[expr {\$::PY + $dy}\] ; update idletasks"
            lassign [session57 $st] lines sess fr
            set ln {} ; foreach l $lines { if {[string match {xschem move_objects*} $l] || [string match {xschem copy_objects*} $l]} { lappend ln $l } }
            lappend r [list $ln [expr {$sess eq [fend $fr]}] [fget $fr raised] [fget $fr waits]]
        }
        check "D2357-L8 in two processes: the door that takes the wires chosen with a thing in hand (the four scenes of row W7): the log holds the move as `xschem move_objects 0 20` and the copy as `xschem copy_objects 0 80`, with no word of wires; the typed line, which took none, is not among the log's commands (it is written there as a comment). The lines given again in a fresh xschem end on the session's sheet with the session's nets, and nothing waits there" \
            $r [list [list {{xschem move_objects 0 20}} 1 0 0] [list {{xschem move_objects 0 20}} 1 0 0] [list {{xschem copy_objects 0 80}} 1 0 0] [list {{xschem copy_objects 0 80}} 1 0 0]]
        set r {}
        foreach {scene line} {move {xschem move_objects kissing stretch} move {xschem move_objects kissing} copy {xschem move_objects kissing stretch} copy {xschem move_objects kissing}} {
            set dy [expr {$scene eq {move} ? 20 : 80}]
            set st "xschem unselect_all ; update idletasks ; hover \$::PX \$::PY ; [expr {$scene eq {move} ? {door plain} : {key 99}}] ; clickat \$::PX \$::PY ; update idletasks ; typed [list $line] ; hover \$::PX \[expr {\$::PY + $dy / 2}\] ; hover \$::PX \[expr {\$::PY + $dy}\] ; clickat \$::PX \[expr {\$::PY + $dy}\] ; update idletasks"
            lassign [session57 $st] lines sess fr
            set ln {} ; foreach l $lines { if {[string match {xschem move_objects*} $l] || [string match {xschem copy_objects*} $l]} { lappend ln $l } }
            lappend r [list $ln [expr {$sess eq [fend $fr]}] [fget $fr raised] [fget $fr waits]]
        }
        check "D2357-L9 in two processes: the four scenes of row W9 with the session log: the move is in the log as `xschem move_objects 0 20` and the copy as `xschem copy_objects 0 80`, with no word; the typed line is not among the log's commands. The lines given again in a fresh xschem end on the session's sheet with the session's nets, and nothing waits there" \
            $r [list [list {{xschem move_objects 0 20}} 1 0 0] [list {{xschem move_objects 0 20}} 1 0 0] [list {{xschem copy_objects 0 80}} 1 0 0] [list {{xschem copy_objects 0 80}} 1 0 0]]
        set r {}
        foreach {scene line} {move {xschem copy_objects kissing} move {xschem copy_objects stretch} move {xschem copy_objects kissing stretch} copy {xschem copy_objects kissing} copy {xschem copy_objects stretch} copy {xschem copy_objects kissing stretch}} {
            set dy [expr {$scene eq {move} ? 20 : 80}]
            set st "xschem unselect_all ; update idletasks ; hover \$::PX \$::PY ; [expr {$scene eq {move} ? {door plain} : {key 99}}] ; clickat \$::PX \$::PY ; update idletasks ; typed [list $line] ; hover \$::PX \[expr {\$::PY + $dy / 2}\] ; hover \$::PX \[expr {\$::PY + $dy}\] ; clickat \$::PX \[expr {\$::PY + $dy}\] ; update idletasks"
            lassign [session57 $st] lines sess fr
            set ln {} ; foreach l $lines { if {[string match {xschem move_objects*} $l] || [string match {xschem copy_objects*} $l]} { lappend ln $l } }
            lappend r [list $ln [expr {$sess eq [fend $fr]}] [fget $fr raised] [fget $fr waits]]
        }
        check "D2357-L10 in two processes: the six scenes of row W10 with the session log: the move is in the log as `xschem move_objects 0 20` and the copy as `xschem copy_objects 0 80`, with no word; the typed line is not among the log's commands. The lines given again in a fresh xschem end on the session's sheet with the session's nets, and nothing waits there" \
            $r [list [list {{xschem move_objects 0 20}} 1 0 0] [list {{xschem move_objects 0 20}} 1 0 0] [list {{xschem move_objects 0 20}} 1 0 0] [list {{xschem copy_objects 0 80}} 1 0 0] [list {{xschem copy_objects 0 80}} 1 0 0] [list {{xschem copy_objects 0 80}} 1 0 0]]
        # the lines the form wrote until this issue: the click's line and the move with no word
        set L57 [file join $::scratch moved_2357.sch]
        begin_case ; set ::escape_deselects 0
        block bare
        xschem saveas $L57 schematic
        set w0 [wl] ; set n0 [nets]
        lassign [presspt b9] px py
        tidy
        set r {}
        foreach old [list [list "xschem select_at $px $py -pick 18" {xschem move_objects 0 40}] \
                          [list {xschem move_objects stretch} "xschem select_at $px $py -pick 18" {xschem move_objects 0 40}]] {
            set fr [fresh_replay57 $L57 $old]
            set at {} ; set wsame {} ; set nsame {}
            catch {
                foreach e [lindex [dict get $fr sheet] 1] { if {[lindex $e 0] eq {b9}} { set at [lrange $e 1 2] } }
                set wsame [expr {[lindex [dict get $fr sheet] 0] eq $w0}] ; set nsame [expr {[dict get $fr nets] eq $n0}]
            }
            lappend r [list [fget $fr raised] $at $wsame $nsame [fget $fr waits]]
        }
        file delete $L57 [file join $::scratch moved_2357~.sch]
        check "D2357-L5 in two processes: a log the older form wrote (nothing picked, Control-M or the typed start, the click's line, `xschem move_objects 0 40` with no word), given again in a fresh xschem: it ends as the session that wrote it ended: the block 40 lower, the wires where they were, its pins off them, and no move waits. A line with no word takes no wire, then as now" \
            $r [list {0 {1000 340} 1 0 0} {0 {1000 340} 1 0 0}]
    }
}

# ---------------------------------------------------------------- P: a real pointer and real keys
set RK57 [file join $here real_keys.py]
proc rk {args} {
    set ::rk_done 0 ; set ::rk_out {}
    set fd [open "|python3 [list $::RK57] $::env(DISPLAY) run $args 2>@1" r]
    fconfigure $fd -blocking 0
    fileevent $fd readable [list apply {{fd} { append ::rk_out [read $fd] ; if {[eof $fd]} { catch {close $fd} ; set ::rk_done 1 } }} $fd]
    set t [after 20000 {set ::rk_done 2}]
    vwait ::rk_done ; after cancel $t
    update ; after 120 ; update
    return $::rk_done
}
proc rootpt {x y} { lassign [scr $x $y] sx sy ; list [expr {[winfo rootx .drw] + $sx}] [expr {[winfo rooty .drw] + $sy}] }
proc real57 {} {
    if {!$::GUI} { return {no display} }
    if {![info exists ::env(DISPLAY)] || [catch {exec python3 $::RK57 $::env(DISPLAY) probe} probe] || ![string match {real_keys: ok*} $probe]} {
        return "no real pointer here ([expr {[info exists probe] ? [string range $probe 0 80] : {no DISPLAY}}])"
    }
    return {}
}
# nothing picked, the X server's own pointer on the block, the door (real keys, or the menu's
# entry called by its label, or the typed line), a real click, the pointer dx dy away, a
# real click. ::G as waiting_move leaves it.
proc realmove {how x y dx dy} {
    lassign [rootpt $x $y] ax ay ; lassign [rootpt [expr {$x + $dx / 2}] [expr {$y + $dy / 2}]] bx by ; lassign [rootpt [expr {$x + $dx}] [expr {$y + $dy}]] cx cy
    xschem unselect_all ; update
    set ::CIW {} ; set ::fluid_last_move_net_change -1
    rk m:$ax,$ay w:250
    switch -- $how {
        ctm   { rk k:Control_L+m w:250 }
        ctsm  { rk k:Control_L+Shift_L+m w:250 }
        m     { rk k:m w:250 }
        menu  { .menubar.edit invoke [.menubar.edit index {Move objects stretching attached wires}] ; update ; after 200 ; update }
        typed { typed {xschem move_objects stretch} ; update ; after 200 ; update }
    }
    set ::G [list waited [waits]]
    rk bd:1 w:50 bu:1 w:200
    lappend ::G picked [nsel] moving [moving]
    rk m:$bx,$by w:60 m:$cx,$cy w:150 bd:1 w:50 bu:1 w:300
    if {[moving]} { esc }
}
group P {
    set why [real57]
    if {$why ne {}} {
        puts "skip: D2357-P1 to D2357-P6 the doors, the click that picks and the put-down by a real pointer and real keys -- $why; the rows run on the display arm"
    } else {
        foreach {tag how sets dy words} {
            1 ctm   {}                                  20 {the real keys Control and m}
            2 ctm   {}                                  40 {the real keys Control and m}
            3 menu  {}                                  40 {the Edit menu's entry `Move objects stretching attached wires`, called by its label}
            4 ctsm  {}                                  20 {the real keys Control, Shift and m}
            5 m     {cadence_compat 0 enable_stretch 1} 40 {the other key set with `enable_stretch` on, the real key m}
            6 typed {}                                  20 {`xschem move_objects stretch` typed}
        } {
            begin_case ; set ::escape_deselects 0
            block bare
            foreach {v val} $sets { set ::$v $val }
            raise . ; update ; after 200 ; update
            set n0 [nets] ; set s0 [sheet57]
            lassign [presspt b9] px py
            realmove $how $px $py 0 $dy
            if {$dy == 20} {
                check "D2357-P$tag (a real pointer) the block with its wires drawn top to bottom, NOTHING picked; the X server's own pointer on it, $words, a click of the real button on the block, the pointer taken 20 down, a click: the click picked the block up with its wires (six things picked) and the move is MADE: the block 20 lower, every pin of the sheet on the net it had, nothing refused" \
                    [list [g waited] [g picked] [at_of b9] [expr {[nets] eq $n0}] [llength [refusals]]] [list 1 6 {1000 320} 1 0]
            } else {
                check "D2357-P$tag (a real pointer) the block with its wires drawn top to bottom, NOTHING picked; the X server's own pointer on it, $words, a click of the real button on the block, the pointer taken 40 down, a click: six things picked at the first click, and the move is REFUSED: the block where it was, every pin of the sheet on the net it had, one refusal told, the sheet the one of before" \
                    [list [g waited] [g picked] [at_of b9] [expr {[nets] eq $n0}] [llength [refusals]] [expr {[sheet57] eq $s0}]] [list 1 6 {1000 300} 1 1 1]
            }
            tidy
        }
    }
}

file delete $BLK57
door_lib_end
set ::escape_deselects $ESC0
if {[info exists SETWAS]} { foreach {v val} $SETWAS { set ::$v $val } }
finish
