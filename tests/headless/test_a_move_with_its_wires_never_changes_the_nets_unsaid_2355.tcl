# test_a_move_with_its_wires_never_changes_the_nets_unsaid_2355.tcl -- issue 2355
#
# A move that takes the wires on the pins along and adds none: Control-M, the Edit menu's
# "Move objects stretching attached wires", a typed `xschem move_objects dx dy stretch`.
# Such a move was never asked whether it changes the nets: a block moved by two pitches of
# its pins went with two pins on other nets and nothing was said. Now it is asked what the
# plain drag is asked (issue 2352), with the one change the gesture makes by itself left
# out: a pin of the device that moves, which stood on a pin of what stays with no wire on
# that place, leaves it. (A net label moved off a device's pin takes the net's name along:
# refused where that name stands elsewhere too, made where it does not: rows N.)
# And a move that is given up (a click on a device is one) takes out the short wires its
# own press put at the pins, and no other wire or line of no length that the sheet holds.
#
#   R*  the block with its wires drawn top to bottom, moved 40 down by each of the three doors
#   O*  the gesture's own change is made and not refused; a pin on a pin with a wire on the
#       place too is not the gesture's own
#   S*  the shapes the sweep of the benches found, with the suite's own devices
#   N*  a net label that stands ON a device's pin with no wire: the label moved off the pin
#       (refused where its name stands elsewhere too, made where it does not), and the
#       device moved off the label (made); the order of the refusal's sentence for a label
#       alone and for a label picked together with a device
#   C*  Control-M that waits for its click (nothing picked): the click picks the device up
#       with its wires (issue 2357) and the move is asked, as it is where the device is
#       picked first
#   W*  what the refusal's sentence names works by this door
#   K*  a click on a device whose press puts a short wire: the sheet's own wires and line of
#       no length stay
#   U*  the keys a designer presses next: Delete, `u`, `U` after a refused move and after
#       the click
#   P*  the doors by a real pointer and real keys (with a display)
#   L*  the session log (with --logdir): the lines of a refused move and of a made one given
#       again in a fresh xschem
#
# Every row reads the net of EVERY pin of the sheet, as the netlist names it, before the
# steps and after them. Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R15-B5-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
# issue 2428: what a refusal's sentence names must not depend on how fast this machine is today
set ::fluid_trial_seconds 20
set suite_name move_with_wires_keeps_nets_2355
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
set BLK55 [file join $scratch blk_2355.sym]
wfile $BLK55 "v {xschem version=3.4.6 file_version=1.2}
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
    xschem instance $::BLK55 1000 300 0 0 {name=b9}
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
proc sheet55 {} {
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
set SHORT_REF55 {Move refused: it would change the nets; see the Command window}
set SAYS [expr {$GUI && [winfo exists .ciw.l.t]}]
# how many times a refusal is told: once with a display; the Command window is told nothing without one
set TOLD [expr {$GUI ? 1 : 0}]
# One gesture, from the sheet as it stands. Answers: where the device nm stands; 1 if every
# pin of the sheet is on the net it had in $n0; how many refusals the Command window was
# told; 1 if the sheet is the one of before the gesture; what is selected; the `modified`
# mark. ::SHEET_A the sheet after the gesture.
proc gesture {nm n0 steps} {
    set s0 [sheet55] ; set ::CIW {}
    uplevel #0 $steps ; update idletasks
    set ::SHEET_A [sheet55]
    list [at_of $nm] [expr {[nets] eq $n0}] [llength [refusals]] [expr {$::SHEET_A eq $s0}] [selnames] [xschem get modified]
}

# a count the END published for the last move, or `none`
proc lmv55 {what} { expr {[info exists ::fluid_last_move_$what] ? [set ::fluid_last_move_$what] : {none}} }
proc wire_no {x1 y1 x2 y2} {
    for {set i 0} {$i < [xschem get wires]} {incr i} {
        lassign [xschem wire_coord $i] a b c d
        if {($a == $x1 && $b == $y1 && $c == $x2 && $d == $y2) || ($a == $x2 && $b == $y2 && $c == $x1 && $d == $y1)} { return $i }
    }
    error "no wire $x1 $y1 $x2 $y2"
}
# the pointer and its button as the X server makes them (tests/headless/real_keys.py)
set RK55 [file join $here real_keys.py]
proc rk {args} {
    set ::rk_done 0 ; set ::rk_out {}
    set fd [open "|python3 [list $::RK55] $::env(DISPLAY) run $args 2>@1" r]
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

# the nets as a partition: every net's pins (device:pin), the nets sorted
proc part55 {} {
    array set g {}
    for {set i 0} {$i < [xschem get instances]} {incr i} {
        set m [xschem instance_nodemap $i]
        foreach {pin net} [lrange $m 1 end] { if {$net eq {}} { set net "!$i:$pin" } ; lappend g($net) [lindex $m 0]:$pin }
    }
    set o {} ; foreach k [array names g] { lappend o [lsort $g($k)] } ; lsort $o
}
# that partition with the pins named each taken out of its net into one of its own
proc parted55 {p0 pins} {
    set o {}
    foreach grp $p0 { set r {} ; foreach p $grp { if {$p in $pins} { lappend o [list $p] } else { lappend r $p } } ; if {[llength $r]} { lappend o $r } }
    lsort $o
}
# The three doors. The device is picked by command and the pointer is on it. Where the move
# then waits for a click that says from where, that click; the pointer goes dx dy away in two
# steps; a click puts the move down.
proc pick55 {nm x y} { xschem unselect_all ; xschem select instance $nm ; update idletasks ; hover $x $y }
proc put55 {x y dx dy} {
    if {!([xschem get ui_state] & 32)} { clickat $x $y }
    hover [expr {$x + $dx / 2}] [expr {$y + $dy / 2}] ; hover [expr {$x + $dx}] [expr {$y + $dy}]
    clickat [expr {$x + $dx}] [expr {$y + $dy}]
}
proc door_ctm {nm x y dx dy} { pick55 $nm $x $y ; key 109 4 ; put55 $x $y $dx $dy }
proc door_menu {nm x y dx dy} {
    pick55 $nm $x $y
    if {$::GUI} { .menubar.edit invoke [.menubar.edit index {Move objects stretching attached wires}] } else { xschem move_objects stretch }
    update idletasks ; put55 $x $y $dx $dy
}
proc door_typed {nm x y dx dy} { pick55 $nm $x $y ; xschem move_objects $dx $dy stretch }
proc door_words {door} {
    dict get {ctm {Control-M, a click on it, the pointer taken there, a click} menu {the Edit menu's `Move objects stretching attached wires`, a click on it, the pointer taken there, a click} typed {a typed `xschem move_objects dx dy stretch`}} $door
}
# ---------------------------------------------------------------- R: the block moved by two pitches
group R {
    foreach {tag door} {1 ctm 2 menu 3 typed} {
        begin_case ; set ::escape_deselects 0
        block bare {260 280 300 320 340}
        set n0 [nets]
        lassign [presspt b9] px py
        set r [gesture b9 $n0 [list door_$door b9 $px $py 0 40]]
        set said [lindex [refusals] 0]
        check "D2355-R$tag (the user's settings) the block with nothing on its right pin and its wires drawn top to bottom, picked and moved 40 down, two pitches of its pins, by [door_words $door]: REFUSED: b9 where it was, every pin of the sheet on the net it had, one refusal told, the sheet the one of before; `fluid_last_move_net_change` is 1 (a pin would leave its net); the sentence begins `move refused: would take a pin off its net` and ends with what works by this door" \
            [list [lrange $r 0 3] [lmv55 net_change] [expr {!$TOLD || [string match {move refused: would take a pin off its net -- schematic left unchanged (*). Try another distance (dx * dy * is made), or move it without its wires (Edit > Move objects: the wires stay where they are)} $said]}]] [list [list {1000 300} 1 $TOLD 1] 1 1]
        tidy
    }
}
# ---------------------------------------------------------------- O: the gesture's own change
group O {
    foreach {tag door} {1 typed 2 ctm} {
        begin_case ; set ::escape_deselects 0
        block kissed
        set p0 [part55]
        lassign [presspt b9] px py
        set r [gesture b9 [nets] [list door_$door b9 $px $py 20 0]]
        check "D2355-O$tag (the user's settings) the block with a net label standing ON its right pin Z, no wire between them, moved 20 to the right by [door_words $door]: the move is made and nothing is refused: Z has left the label, which is what this gesture does by itself, and every other pin of the sheet is on the net it had; `fluid_last_move_net_change` is 0" \
            [list [at_of b9] [lindex $r 2] [expr {[part55] eq [parted55 $p0 {b9:Z}]}] [expr {[part55] ne $p0}] [lmv55 net_change]] [list {1020 300} 0 1 1 0]
        tidy
    }
}
# what a move did: `made` (the device is elsewhere, nothing refused), `refused` (it is where it
# was, the sheet the one of before, a refusal told where there is a display), else what is odd
proc outcome55 {nm a0 s0} {
    set ref [llength [refusals]] ; set same [expr {[sheet55] eq $s0}]
    if {[at_of $nm] ne $a0 && !$ref && !$same} { return made }
    if {[at_of $nm] eq $a0 && $same && $ref == $::TOLD && [lmv55 net_change] != 0} { return refused }
    return "odd: at [at_of $nm] refusals $ref same $same net_change [lmv55 net_change]"
}
# ---------------------------------------------------------------- S: the shapes the sweep found
group S {
    foreach {tag door} {1 typed 2 ctm} {
        begin_case ; set ::escape_deselects 0
        block right
        set n0 [nets] ; set s0 [sheet55] ; set a0 [at_of l96]
        lassign [presspt l96] px py
        set ::CIW {}
        door_$door l96 $px $py 20 0 ; update idletasks
        check "D2355-S$tag (the user's settings) a net label that stands on the block's right pin, where a wire starts too; the LABEL is moved 20 along that wire by [door_words $door]: the wire's end would go with the label and leave the block's pin alone: every pin of the sheet is on the net it had, and the move is refused" \
            [list [expr {[nets] eq $n0}] [outcome55 l96 $a0 $s0]] {1 refused}
        tidy
    }
    set k 2
    foreach {dx dy} {0 -20 -20 -20} {
        incr k
        begin_case ; set ::escape_deselects 0
        block bare {300}
        xschem wire 790 300 710 300 ; xschem unselect_all ; xschem set_modify 0
        set n0 [nets] ; set s0 [sheet55] ; set a0 [at_of l82]
        lassign [presspt l82] px py
        set ::CIW {}
        door_typed l82 $px $py $dx $dy ; update idletasks
        check "D2355-S$k (the user's settings) a net label at the end of the wire to the block's pin A2, and a wire drawn on from the label 80 to the left; the label moved $dx $dy by a typed `xschem move_objects $dx $dy stretch`: every pin of the sheet is on the net it had (the block's pin keeps the label's name), and the move is refused" \
            [list [expr {[nets] eq $n0}] [outcome55 l82 $a0 $s0]] {1 refused}
        tidy
    }
}
# ---------------------------------------------------------------- N: a net label on a device's pin, no wire
# The block with the net label XZ standing ON its right pin Z, no wire on that place.
# elsewhere 1: the name XZ stands on a second label too, on the upper pin of a resistor far
# from the block, so Z is on a net with that pin.
proc label_on_pin {elsewhere} {
    block kissed
    if {$elsewhere} {
        xschem instance devices/res 1400 330 0 0 {name=r7 value=1k}
        xschem instance devices/lab_pin 1400 300 0 0 {name=l97 lab=XZ}
        xschem unselect_all ; xschem set_modify 0 ; xschem zoom_full ; update idletasks
    }
    set ::CIW {}
}
# the sentence of a refusal by these doors where all that was picked is net labels
set SAID_LABEL55 {move refused: would take a pin off its net -- schematic left unchanged (*). Try to move it without its wires (Edit > Move objects: the wires stay where they are), or a plain drag*}
# and where anything else was picked too
set SAID_BLOCK55 {move refused: would take a pin off its net -- schematic left unchanged (*). Try another distance (dx * dy * is made), or move it without its wires (Edit > Move objects: the wires stay where they are)}
group N {
    foreach {tag door} {1 typed 2 ctm} {
        begin_case ; set ::escape_deselects 0
        label_on_pin 1
        set n0 [nets] ; set s0 [sheet55] ; set a0 [at_of l96]
        lassign [presspt l96] px py
        set ::CIW {}
        door_$door l96 $px $py 20 0 ; update idletasks
        set said [lindex [refusals] 0]
        check "D2355-N$tag (the user's settings) a net label XZ that stands ON the block's right pin Z, no wire there, and the name XZ on a second label on a resistor's pin elsewhere; the LABEL on Z is moved 20 to the right by [door_words $door]: the label would take the net's name off Z, and Z would leave the resistor's pin: REFUSED: the label where it was, the sheet the one of before, every pin on the net it had, `fluid_last_move_net_change` 1, the label still the one thing picked; the sentence names the move without its wires FIRST, then a plain drag (all that was picked is a net label)" \
            [list [expr {[nets] eq $n0}] [outcome55 l96 $a0 $s0] [lmv55 net_change] [list [selnames] [nsel]] [expr {!$TOLD || [string match $SAID_LABEL55 $said]}]] \
            [list 1 refused 1 {l96 1} 1]
        tidy
    }
    foreach {tag door} {3 typed 4 ctm} {
        begin_case ; set ::escape_deselects 0
        label_on_pin 0
        set p0 [part55]
        lassign [presspt l96] px py
        set ::CIW {}
        door_$door l96 $px $py 20 0 ; update idletasks
        check "D2355-N$tag (the user's settings) the same label on Z, its name standing NOWHERE else on the sheet, moved 20 to the right by [door_words $door]: no pin leaves another member of its net (Z had the label alone), so the move is made and nothing is refused: the label is 20 to the right, Z and the label have parted and every other pin is on the net it had; `fluid_last_move_net_change` 0" \
            [list [at_of l96] [llength [refusals]] [expr {[part55] eq [parted55 $p0 {b9:Z}]}] [expr {[part55] ne $p0}] [lmv55 net_change]] [list {1170 260} 0 1 1 0]
        tidy
    }
    foreach {tag door} {5 typed 6 ctm} {
        begin_case ; set ::escape_deselects 0
        label_on_pin 1
        set p0 [part55]
        lassign [presspt b9] px py
        set ::CIW {}
        door_$door b9 $px $py 20 0 ; update idletasks
        check "D2355-N$tag (the user's settings) the sheet of row N1 (the name XZ on the resistor's pin too), the other direction: the BLOCK is moved 20 to the right by [door_words $door] and the label stays: made, nothing refused: Z has left the label and with it the net XZ, which is what this gesture does by itself; the label and the resistor's pin are still on XZ and every other pin is on the net it had; `fluid_last_move_net_change` 0" \
            [list [at_of b9] [at_of l96] [llength [refusals]] [expr {[part55] eq [parted55 $p0 {b9:Z}]}] [expr {[part55] ne $p0}] [lmv55 net_change]] [list {1020 300} {1150 260} 0 1 1 0]
        tidy
    }
    begin_case ; set ::escape_deselects 0
    label_on_pin 1
    set p0 [part55] ; set s0 [sheet55] ; set w0 [wl]
    lassign [presspt l96] px py
    set ::CIW {}
    door_ctm l96 $px $py 20 0 ; update idletasks
    set first [outcome55 l96 {1150 260} $s0]
    esc ; set picked [list [selnames] [nsel]]
    set ::CIW {}
    hover $px $py ; key 77 1 ; put55 $px $py 20 0 ; update idletasks
    check "D2355-N7 (the user's settings, the Cadence keys) the label of row N1 after its refusal by Control-M and an Escape, still the one thing picked: Shift-M (with these keys the move that leaves the wires, the Edit menu's `Move objects`), the pointer taken 20 to the right, a click: made, nothing refused: the label is 20 to the right, the wires are where they were, Z has left the net XZ and every other pin is on the net it had" \
        [list $::cadence_compat $first $picked [at_of l96] [llength [refusals]] [expr {[wl] eq $w0}] [expr {[part55] eq [parted55 $p0 {b9:Z}]}]] [list 1 refused {l96 1} {1170 260} 0 1 1]
    tidy
    begin_case ; set ::escape_deselects 0
    label_on_pin 1
    set n0 [nets] ; set s0 [sheet55]
    xschem unselect_all ; xschem select instance l96 ; xschem select instance r7 ; update idletasks
    set ::CIW {}
    xschem move_objects 20 0 stretch ; update idletasks
    set said [lindex [refusals] 0]
    check "D2355-N8 (the user's settings) the label of row N1 and the resistor r7 picked TOGETHER and moved 20 to the right by a typed `xschem move_objects 20 0 stretch`: refused as the label alone is (Z would leave the net XZ): both where they were, the sheet the one of before, every pin on the net it had, `fluid_last_move_net_change` 1, the two still picked. Not ALL that was picked is a net label, so the sentence has the ending of a block: a plain drag first" \
        [list [expr {[nets] eq $n0}] [list [at_of l96] [at_of r7]] [expr {[sheet55] eq $s0}] [llength [refusals]] [lmv55 net_change] [list [lsort [selnames]] [nsel]] [expr {!$TOLD || [string match {move refused: would take a pin off its net -- schematic left unchanged (*). Try a plain drag, or move it without its wires (Edit > Move objects: the wires stay where they are)} $said]}]] \
        [list 1 {{1150 260} {1400 330}} 1 $TOLD 1 {{l96 r7} 2} 1]
    tidy
}
# ---------------------------------------------------------------- C: Control-M that waits for its click
# Control-M with NOTHING picked waits for a click. The grab of the wires has run by then, on
# an empty selection. Since issue 2357 the click that picks the device up runs the grab
# again, on what it picked, and the move is asked like the same device picked first and
# like the typed line on a selection (until then the device went alone, its pins off
# their nets, and nothing was said). The doors and the cases of that click have a suite
# of their own: test_a_waiting_move_takes_the_wires_of_its_pick_2357.tcl.
group C {
    foreach {tag cad keys} {1 1 {the Cadence keys} 2 0 {the other key set}} {
        begin_case ; set ::escape_deselects 0
        block bare {260 280 300 320 340}
        set ::cadence_compat $cad
        set n0 [nets] ; set w0 [wl]
        lassign [presspt b9] px py
        xschem unselect_all ; update idletasks ; hover $px $py
        set ::CIW {} ; set ::fluid_last_move_net_change -1
        key 109 4 ; put55 $px $py 0 40 ; update idletasks
        set r [list [at_of b9] [llength [refusals]] [expr {[wl] eq $w0}] [expr {[nets] eq $n0}] [lmv55 net_change]]
        set ::cadence_compat 1
        check "D2355-C$tag ($keys) the block with its wires drawn top to bottom, NOTHING picked: Control-M, a click on the block (the click picks it up and takes the wires on its pins: issue 2357), the pointer taken 40 down, a click: the move is asked and REFUSED as in row R1: the block where it was, the wires where they were, every pin on the net it had, the refusal told; `fluid_last_move_net_change` 1 (until issue 2357 the block went 40 lower without its wires, its pins off them, and nothing was said)" \
            $r [list {1000 300} $TOLD 1 1 1]
        tidy
    }
    begin_case ; set ::escape_deselects 0
    block bare {260 280 300 320 340}
    set n0 [nets] ; set s0 [sheet55]
    lassign [presspt b9] px py
    set ::CIW {}
    door_ctm b9 $px $py 0 40 ; update idletasks
    check "D2355-C3 (the user's settings) the same block picked FIRST, then Control-M, a click on it, the pointer taken 40 down, a click: the wires on its pins were taken, so the move is asked: REFUSED as in row R1, every pin on the net it had" \
        [list [expr {[nets] eq $n0}] [outcome55 b9 {1000 300} $s0] [lmv55 net_change]] {1 refused 1}
    tidy
    begin_case ; set ::escape_deselects 0
    block bare {260 280 300 320 340}
    set n0 [nets] ; set s0 [sheet55]
    lassign [presspt b9] px py
    xschem unselect_all ; update idletasks ; hover $px $py
    key 109 4 ; esc ; update idletasks
    set under_way [expr {([xschem get ui_state] & 32) != 0}]
    set ::CIW {}
    door_typed b9 $px $py 0 40 ; update idletasks
    check "D2355-C4 (the user's settings) Control-M with nothing picked, given up by Escape before its click (no move is under way), then the block picked and a typed `xschem move_objects 0 40 stretch`: the typed line takes the wires of its selection and is asked: REFUSED, every pin on the net it had" \
        [list $under_way [expr {[nets] eq $n0}] [outcome55 b9 {1000 300} $s0] [lmv55 net_change]] {0 1 refused 1}
    tidy
}
# ---------------------------------------------------------------- W: what the sentence names works by this door
group W {
    begin_case ; set ::escape_deselects 0
    block bare {260 280 300 320 340}
    set n0 [nets] ; set s0 [sheet55]
    lassign [presspt b9] px py
    set o {}
    foreach d {20 60 80 120} {
        set ::CIW {}
        door_ctm b9 $px $py 0 $d ; update idletasks
        lappend o [list $d [outcome55 b9 {1000 300} $s0] [expr {[nets] eq $n0}]]
        tidy ; while {[sheet55] ne $s0 && [xschem get modified] ne {}} { xschem undo ; if {[incr guard55] > 6} break } ; set guard55 0 ; xschem set_modify 0
    }
    set ::CIW {}
    pick55 b9 $px $py ; xschem move_objects 0 40 ; update idletasks
    set plain [list [at_of b9] [llength [refusals]] [expr {[wl] eq [lindex $s0 0]}]]
    check "D2355-W1 (the user's settings) the block of row R1, whose move of 40 down by Control-M is refused. `another distance`: 20, 60, 80 and 120 down by Control-M are each made with every pin on the net it had. `move it without its wires`: a typed `xschem move_objects 0 40` (what the Edit menu's `Move objects` runs) is made, nothing refused, the wires where they were" \
        [list $o $plain] [list {{20 made 1} {60 made 1} {80 made 1} {120 made 1}} {{1000 340} 0 1}]
    tidy
    begin_case ; set ::escape_deselects 0
    block kissed
    set n0 [nets] ; set s0 [sheet55]
    lassign [presspt b9] px py
    set ::CIW {} ; door_ctm b9 $px $py 0 20 ; update idletasks
    set first [list [outcome55 b9 {1000 300} $s0] [expr {[nets] eq $n0}]]
    tidy
    set r [gesture b9 $n0 [list dragby $px $py 0 20]]
    check "D2355-W2 (the user's settings) the block with the label on its right pin, moved 20 down by Control-M: refused, every pin on the net it had. `Try a plain drag`: the same 20 down by a plain drag is made, with every pin on the net it had and nothing refused" \
        [list $first [lrange $r 0 2]] [list {refused 1} [list {1000 320} 1 0]]
    tidy
}
# ---------------------------------------------------------------- K: a click sweeps nothing of the sheet's own
group K {
    begin_case ; set ::escape_deselects 0
    block kissed
    dragby 1000 300 0 20 ; tidy
    set lay [xschem get rectcolor]
    set at $::autotrim_wires ; set ::autotrim_wires 0
    xschem wire 850 320 850 320 ; xschem wire 1500 600 1500 600 ; xschem line 1500 620 1500 620
    set ::autotrim_wires $at
    xschem unselect_all ; xschem set_modify 0
    set c0 [list [xschem get wires] [xschem get lines $lay]] ; set w0 [wl] ; set n0 [nets] ; set s0 [sheet55]
    set had [list [expr {{850,320,850,320} in $w0}] [expr {{1500,600,1500,600} in $w0}]]
    clickat 1000 320 ; update idletasks
    set w1 [wl]
    check "D2355-K1 (the user's settings) the block after its first drag (the label stands on a pin now, so a press on the block puts a short wire); the sheet holds a wire of no length ON a pin of the block, one far from it and a line of no length; ONE CLICK on the block (a press and a release in place): the block is picked, it alone (one thing selected), and the sheet is as it was: as many wires and lines as before, both wires of no length still there, every pin on the net it had" \
        [list $had [list [selnames] [nsel]] [expr {[list [xschem get wires] [xschem get lines $lay]] eq $c0}] [expr {{850,320,850,320} in $w1}] [expr {{1500,600,1500,600} in $w1}] [expr {[nets] eq $n0}] [expr {[sheet55] eq $s0}]] \
        [list {1 1} {b9 1} 1 1 1 1 1]
    press 1000 320 ; motion 1030 360 ; motion 1040 370 ; motion 1000 320 ; release 1000 320 ; update idletasks
    set w1 [wl]
    check "D2355-K2 (the user's settings) the same sheet, the block dragged out and back to where it stood (a press, the pointer away and back, a release): the block is picked, it alone: ONE thing is selected (the short wires the press put were selected with it, and are gone); as many wires and lines as before, both wires of no length still there, every pin on the net it had" \
        [list [list [selnames] [nsel]] [expr {[list [xschem get wires] [xschem get lines $lay]] eq $c0}] [expr {{850,320,850,320} in $w1}] [expr {{1500,600,1500,600} in $w1}] [expr {[nets] eq $n0}] [expr {[sheet55] eq $s0}]] \
        [list {b9 1} 1 1 1 1 1]
    tidy
}
# ---------------------------------------------------------------- U: the keys a designer presses next
proc longwires {} { set o {} ; foreach w [wl] { lassign [split $w ,] a b c d ; if {$a != $c || $b != $d} { lappend o $w } } ; lsort $o }
group U {
    begin_case ; set ::escape_deselects 0
    block bare {260 280 300 320 340}
    set s0 [sheet55]
    xschem wire 1500 600 1560 600 ; xschem unselect_all ; update idletasks
    set sA [sheet55] ; set i0 [xschem get instances] ; set w0 [longwires]
    lassign [presspt b9] px py
    set ::CIW {}
    door_ctm b9 $px $py 0 40 ; update idletasks
    set r [list [outcome55 b9 {1000 300} $sA] [list [selnames] [nsel]]]
    key 65535 ; update idletasks
    lappend r [list [expr {$i0 - [xschem get instances]}] [expr {[longwires] eq $w0}]]
    ukey ; lappend r [expr {[sheet55] eq $sA}]
    ukey ; lappend r [expr {[sheet55] eq $s0}]
    Ukey ; lappend r [expr {[sheet55] eq $sA}]
    check "D2355-U1 (the user's settings) a wire drawn far from the block, then the block moved 40 down by Control-M: refused, and the block is still the one thing picked (one thing selected). The Delete key next: the block alone goes (one device fewer, every wire where it was). `u`: the block is back, the sheet the one of before the move. `u` once more: the wire drawn before the move is gone, so the refused move left no step of its own. `U`: the wire is back" \
        $r [list refused {b9 1} {1 1} 1 1 1]
    tidy
    begin_case ; set ::escape_deselects 0
    block kissed
    dragby 1000 300 0 20 ; tidy
    set at $::autotrim_wires ; set ::autotrim_wires 0
    xschem wire 850 320 850 320 ; xschem wire 1500 600 1500 600
    set ::autotrim_wires $at
    xschem unselect_all ; xschem set_modify 0
    set s0 [sheet55] ; set i0 [xschem get instances] ; set w0 [longwires]
    clickat 1000 320 ; update idletasks
    set r [list [list [selnames] [nsel]] [expr {[sheet55] eq $s0}]]
    key 65535 ; update idletasks
    lappend r [list [expr {$i0 - [xschem get instances]}] [expr {[longwires] eq $w0}]]
    ukey ; lappend r [expr {[sheet55] eq $s0}]
    check "D2355-U2 (the user's settings) the block after its first drag, a wire of no length on one of its pins and one far from it; one click on the block (the sheet is as it was, the block is picked, it alone), then the Delete key: the block alone goes (one device fewer, every wire of some length where it was). `u`: the sheet of before the click, both wires of no length in it, in one step: the click left no step of its own" \
        $r [list {b9 1} 1 {1 1} 1]
    tidy
}
# ---------------------------------------------------------------- P: a real pointer and real keys
proc real55 {} {
    if {!$::GUI} { return {no display} }
    if {![info exists ::env(DISPLAY)] || [catch {exec python3 $::RK55 $::env(DISPLAY) probe} probe] || ![string match {real_keys: ok*} $probe]} {
        return "no real pointer here ([expr {[info exists probe] ? [string range $probe 0 80] : {no DISPLAY}}])"
    }
    return {}
}
# the pointer on the device, a real key chord (or the menu's entry called by its label), the
# click that takes the move up where it waits for one, the pointer dx dy away, a click
proc realdoor {how x y dx dy} {
    lassign [rootpt $x $y] ax ay ; lassign [rootpt [expr {$x + $dx / 2}] [expr {$y + $dy / 2}]] bx by ; lassign [rootpt [expr {$x + $dx}] [expr {$y + $dy}]] cx cy
    rk m:$ax,$ay w:250
    if {$how eq {ctm}} { rk k:Control_L+m w:250 } else { .menubar.edit invoke [.menubar.edit index {Move objects stretching attached wires}] ; update ; after 200 ; update }
    if {!([xschem get ui_state] & 32)} { rk bd:1 w:50 bu:1 w:200 }
    rk m:$bx,$by w:60 m:$cx,$cy w:150 bd:1 w:50 bu:1 w:300
    if {[xschem get ui_state] & 32} { esc }
}
group P {
    set why [real55]
    if {$why ne {}} {
        puts "skip: D2355-P1 to D2355-P3 the doors and the click by a real pointer and real keys -- $why; the rows run on the display arm"
    } else {
        foreach {tag how words} {1 ctm {the real keys Control and m} 2 menu {the Edit menu's entry `Move objects stretching attached wires`, called by its label}} {
            begin_case ; set ::escape_deselects 0
            block bare {260 280 300 320 340}
            raise . ; update ; after 200 ; update
            set n0 [nets] ; set s0 [sheet55]
            lassign [presspt b9] px py
            xschem select instance b9 ; update
            set ::CIW {}
            realdoor $how $px $py 0 40
            check "D2355-P$tag (a real pointer) the block with its wires drawn top to bottom, picked; the pointer on it, $words, the pointer taken 40 down by the X server's own pointer, a click: REFUSED: b9 where it was, every pin of the sheet on the net it had, one refusal told, the sheet the one of before" \
                [list [at_of b9] [expr {[nets] eq $n0}] [llength [refusals]] [expr {[sheet55] eq $s0}]] {{1000 300} 1 1 1}
            tidy
        }
        begin_case ; set ::escape_deselects 0
        block kissed
        dragby 1000 300 0 20 ; tidy
        set lay [xschem get rectcolor]
        set at $::autotrim_wires ; set ::autotrim_wires 0
        xschem wire 850 320 850 320 ; xschem wire 1500 600 1500 600 ; xschem line 1500 620 1500 620
        set ::autotrim_wires $at
        xschem unselect_all ; xschem set_modify 0
        raise . ; update ; after 200 ; update
        set c0 [list [xschem get wires] [xschem get lines $lay]] ; set n0 [nets]
        lassign [rootpt 1000 320] ax ay
        rk m:$ax,$ay w:250 bd:1 w:60 bu:1 w:250
        set w1 [wl]
        check "D2355-P3 (a real pointer) the block after its first drag, a wire of no length on one of its pins, one far from it and a line of no length; one click of the X server's own pointer on the block: the block is picked, it alone (one thing selected), as many wires and lines as before, both wires of no length still there, every pin on the net it had" \
            [list [list [selnames] [nsel]] [expr {[list [xschem get wires] [xschem get lines $lay]] eq $c0}] [expr {{850,320,850,320} in $w1}] [expr {{1500,600,1500,600} in $w1}] [expr {[nets] eq $n0}]] {{b9 1} 1 1 1 1}
        tidy
    }
}

# ---------------------------------------------------------------- L: the session log
# The lines given again in a fresh xschem (its own process), on the bench saved as $bench:
# answers what `replay_action_log` raised, what the sheet is at the end and what a script
# reads of the last move there.
proc fresh_replay55 {bench lines} {
    set lf [file join $::scratch replay_2355.log]
    set out [file join $::scratch replay_2355.out]
    set pr [file join $::scratch replay_2355.tcl]
    set rc [file join $::scratch replay_2355.rc]
    set er [file join $::scratch replay_2355.err]
    wfile $lf [join $lines \n]
    wfile $rc "set XSCHEM_LIBRARY_DEFS {$::XSCHEM_LIBRARY_DEFS}\nset library_registry_defs_only 1\nset XSCHEM_LIBRARY_PATH {}\nset no_recent_files 1\nset startup_quiz 0\nset autosave_backup 0\nset netlist_dir {$::netlist_dir}"
    set t {}
    foreach p {wl sheet55 nets lmv55 user_settings} { append t [list proc $p [info args $p] [info body $p]] \n }
    append t "user_settings ; set ::autosave_backup 0 ; set ::escape_deselects 0\n"
    append t "xschem zoom_full ; update idletasks\n"
    append t "set rc \[catch {replay_action_log [list $lf]} err\]\n"
    append t "update idletasks\n"
    append t "set f \[open [list $out] w\] ; puts \$f \[list raised \$rc sheet \[sheet55\] nets \[nets\] net_change \[lmv55 net_change\]\] ; close \$f\n"
    append t "xschem set_modify 0\ncatch {xschem exit closewindow force}\nexit\n"
    wfile $pr $t
    catch {exec timeout 150 [info nameofexecutable] --nolog --rcfile $rc --script $pr $bench >& $er}
    set r {raised nofile sheet {} nets {} net_change none}
    if {[file exists $out]} { set r [string trim [rbin $out]] }
    file delete $out $pr $rc $lf $er
    return $r
}
group L {
    if {[logfile] eq {}} {
        puts "skip: D2355-L1 and D2355-L2 the lines of a move by Control-M given again in a fresh xschem -- the log is off here (--nolog); the rows run with --logdir and on the display lane of the full regression"
    } else {
        foreach {tag scene dx dy} {1 bare 0 40 2 kissed 20 0} {
            set L55 [file join $::scratch moved_2355.sch]
            begin_case ; set ::escape_deselects 0
            if {$scene eq {bare}} { block bare {260 280 300 320 340} } else { block kissed }
            xschem saveas $L55 schematic
            xschem zoom_full ; update idletasks
            set n0 [nets] ; set s0 [sheet55] ; set p0 [part55]
            lassign [presspt b9] px py
            xschem log_action {# start of the steps}
            set g0 [logsize]
            clickat $px $py ; key 109 4 ; put55 $px $py $dx $dy
            update idletasks
            set sess [list [sheet55] [nets]] ; set at1 [at_of b9] ; set p1 [part55]
            xschem log_action {# end of the steps}
            set lines {}
            foreach l [loggained $g0] { if {$l ne {# end of the steps}} { lappend lines $l } }
            tidy
            set fr [fresh_replay55 $L55 $lines]
            set fend {} ; set frc nofile ; set fnc none
            catch { set fend [list [dict get $fr sheet] [dict get $fr nets]] ; set frc [dict get $fr raised] ; set fnc [dict get $fr net_change] }
            file delete $L55 [file join $::scratch moved_2355~.sch]
            set mv {} ; foreach l $lines { if {[string match {xschem move_objects *} $l]} { lappend mv $l } }
            if {$scene eq {bare}} {
                check "D2355-L1 in two processes: the block with its wires drawn top to bottom saved as a bench, picked by a click and moved 40 down by Control-M (refused): the log holds the move as ONE line, `xschem move_objects 0 40 stretch`, the line a designer types for it; the lines given again in a fresh xschem end on the same sheet with the same nets as the session, every pin on the net it had, nothing is raised, and a script reads there what it reads here: `fluid_last_move_net_change` 1" \
                    [list $mv $at1 [expr {[lindex $sess 1] eq $n0}] [expr {[lindex $sess 0] eq $s0}] [expr {$sess eq $fend}] $frc $fnc [lmv55 net_change]] [list {{xschem move_objects 0 40 stretch}} {1000 300} 1 1 1 0 1 1]
            } else {
                check "D2355-L2 in two processes: the block with a net label standing on its right pin saved as a bench, picked by a click and moved 20 to the right by Control-M (made: the pin has left the label, the gesture's own change, and no other pin has changed its net): the log holds the move as ONE line, `xschem move_objects 20 0 stretch`; the lines given again in a fresh xschem end on the same sheet with the same nets as the session and nothing is raised; `fluid_last_move_net_change` is 0 there and here" \
                    [list $mv $at1 [expr {$p1 eq [parted55 $p0 {b9:Z}]}] [expr {[lindex $sess 0] ne $s0}] [expr {$sess eq $fend}] $frc $fnc [lmv55 net_change]] [list {{xschem move_objects 20 0 stretch}} {1020 300} 1 1 1 0 0 0]
            }
        }
    }
}

file delete $BLK55
door_lib_end
set ::escape_deselects $ESC0
finish
