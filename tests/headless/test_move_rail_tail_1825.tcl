# issue 1825 -- a wire the user drags whole loses its free end to a clean-up pass
# (doc/claude/issues/1825-*.md; fluid_users_part() and fluid_wire_is_users() in src/move.c).
#
# The passes that tidy up after a connected drag took a wire's free end for a tail the drag had left
# behind, because it was at a place where nothing was before. It was there before: the user dragged it.
# They cut it off, moved the wire that meets the dragged one out to it, or deleted the whole wire; and a
# label at that end went with it. What the drag itself left over still goes.
#
# Bands:
#   F  the fixtures are what the rows take them to be
#   R  a dragged rail keeps its free ends and the labels on them: the shapes it can land on, the shapes
#      of the rail, the direction, rotate and flip, live steps, one piece of it, an end held
#   V  the wires that meet the rail stay where they are (they were moved out to its free end)
#   O  the pass that clears up after a short is undone leaves the dragged wire
#   P  a dragged wire that a trim merges with another is still the user's
#   T  a device and the loose wire on its pin, or the pillar from its pin to a bar, dragged together
#   K  as before: what the drag left over goes, a real short. K4 and K10 are TURNED by issue 2326: the loose
#      wire on the dragged device's pin was drawn BEFORE the move, so its free end was free then and it stays
#      (they said it goes; doc/claude/issues/2326-*.md)
#   S  a sweep of rails over stubs, with and without a tap, along both axes
#   U  one undo step, the selection, the next drag
#   G  (display arm) a real drag with pointer events
#
#   tests/headless/run_suites.sh --nogui test_move_rail_tail_1825
#   tests/headless/run_suites.sh test_move_rail_tail_1825

source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
    flush stdout
}
set ::abortnames {}
proc group {name script} {
    if {[catch {uplevel 1 $script} e]} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        lappend ::abortnames $name
        incr ::fail
    }
}

set no_recent_files 1
set ::update_recent_files 0
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set have_tk [expr {[llength [info commands winfo]] > 0}]
set scratch [test_scratch railtail]
set tmp [file join $scratch tmp]
file mkdir $tmp
set ::env(TMPDIR) $tmp
# a trace the launching shell asked for: this suite needs none
catch { xschem fluid_trace stop }

set defs [file join $scratch library.defs]
set ch [open $defs w]
puts $ch "DEFINE devices [file join $repo xschem_libs_newsym devices]"
close $ch
set ::XSCHEM_LIBRARY_DEFS $defs
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}

set ::ciw {}
proc ciw_echo {line {tag {}}} { lappend ::ciw $line }
proc ciw_said {} { return [lsearch -all -inline -regexp $::ciw {^(move refused:|wire not moved:|a wire was not moved:)}] }
if {$have_tk} { proc tk_messageBox {args} { return ok } }

proc fresh {} {
    set ::ciw {}
    xschem clear force
    foreach {v val} {cadence_compat 1 fluid_editing 1 orthogonal_wiring 1 autotrim_wires 1
        enable_stretch 1 unselect_partial_sel_wires 0 cadsnap 10 fluid_enforce_invariants 1
        label_ride 1 wire_exit_stub 1 autosave_backup 0} { uplevel #0 [list set $v $val] }
}
proc segs {} {
    set s {}
    set nw [xschem get wires]
    for {set i 0} {$i < $nw} {incr i} {
        set w {}
        foreach v [lrange [xschem wire_coord $i] 0 3] { lappend w [expr {int(round($v))}] }
        lappend s $w
    }
    return [lsort $s]
}
proc sorted {args} { return [lsort $args] }
# where an instance is
proc at {name} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        set c [xschem instance_coord $i]
        if {[lindex $c 0] eq $name} { return [list [expr {int([lindex $c 2])}] [expr {int([lindex $c 3])}]] }
    }
    return gone
}
proc wire_at {x1 y1 x2 y2} {
    set nw [xschem get wires]
    for {set i 0} {$i < $nw} {incr i} {
        set w {}
        foreach v [lrange [xschem wire_coord $i] 0 3] { lappend w [expr {int(round($v))}] }
        if {$w eq [list $x1 $y1 $x2 $y2]} { return $i }
    }
    error "no wire $x1 $y1 $x2 $y2 in [segs]"
}
# is (x,y) on a wire?
proc on_wire {x y} {
    foreach s [segs] {
        lassign $s a b c d
        if {($c-$a)*($y-$b) == ($d-$b)*($x-$a) && $x >= min($a,$c) && $x <= max($a,$c) && $y >= min($b,$d) && $y <= max($b,$d)} { return 1 }
    }
    return 0
}
# is every point of the axis-aligned segment on a wire?
proc covered {x1 y1 x2 y2} {
    set n [expr {(abs($x2 - $x1) + abs($y2 - $y1)) / 10}]
    for {set k 0} {$k <= $n} {incr k} {
        if {![on_wire [expr {$x1 + ($x2 - $x1) * $k / $n}] [expr {$y1 + ($y2 - $y1) * $k / $n}]]} { return 0 }
    }
    return 1
}
# the net of a pin; an automatic name is said as ~
proc net {inst pin} {
    xschem resolved_net 0
    set m [lrange [xschem instance_nodemap $inst] 1 end]
    set n [dict get $m $pin]
    if {[regexp {^#net[0-9]+$} $n]} { return ~ }
    return $n
}
proc rawnet {inst pin} { xschem resolved_net 0; return [dict get [lrange [xschem instance_nodemap $inst] 1 end] $pin] }
proc sel_i {args} { xschem unselect_all; foreach n $args { xschem select instance $n } }
proc sel_w {args} { xschem unselect_all; foreach w $args { xschem select wire [wire_at {*}$w] } }
proc also_w {args} { foreach w $args { xschem select wire [wire_at {*}$w] } }
proc w {args} { foreach s $args { xschem wire {*}$s }; xschem unselect_all }
proc inst {sym x y rot flip name args} { xschem instance $sym $x $y $rot $flip "name=$name $args" }
proc res {x y {rot 0} {flip 0} {name R1}} { inst devices/res $x $y $rot $flip $name m=1 value=1k }
proc lab {x y net name} { inst devices/lab_pin $x $y 0 0 $name lab=$net }
# the arguments of xschem move_objects, {live x y x y ...} for a move made in live steps, or
# {nokiss ...} for one that does not stay connected to the pins it leaves
proc mv {args} {
    if {[lindex $args 0] eq "live"} {
        xschem move_objects start 0 0 stretch kissing
        foreach {x y} [lrange $args 1 end] { xschem move_objects step $x $y }
        xschem move_objects end
    } elseif {[lindex $args 0] eq "nokiss"} {
        xschem move_objects {*}[lrange $args 1 end] stretch
    } else {
        xschem move_objects {*}$args stretch kissing
    }
}
# build, select, move; the wires and the labels l1 l2 that are then on the sheet
proc moved {build pick args} {
    uplevel #0 $build
    uplevel #0 $pick
    mv {*}$args
    set r [segs]
    foreach l {l1 l2} { if {[at $l] ne "gone"} { lappend r $l [at $l] } }
    return $r
}
proc row {name build pick margs want} { check $name [moved $build $pick {*}$margs] $want }

# ------------------------------------------------------------------------- fixtures
# the sheet of the issue: a gnd rail with a tap to R2, beside the end of R1's stub
proc b_rail {} {
    fresh
    res 20 30; res 120 60 0 0 R2
    lab 60 -100 gnd l1
    w {60 -100 60 100} {60 30 120 30} {20 0 40 0}
}
set whole {sel_w {60 -100 60 30} {60 30 60 100}}
# a rail of one piece; args: what it can land on
proc b_one {args} {
    fresh
    res 20 30
    lab 60 -100 gnd l1
    w {60 -100 60 100} {*}$args
}
set one {sel_w {60 -100 60 100}}
# R1 between two other devices, so that both its pins are on real nets, and a rail of no net
proc b_short {} {
    fresh
    res 20 30; res -60 -30 0 0 R2; res -60 90 0 0 R3
    w {-60 0 20 0} {-60 60 20 60} {60 -100 60 100}
}
# a ring of three sides and a half, with R1 on its corner, and the wire that closes it
proc b_ring {} {
    fresh
    res 0 -30
    w {0 0 0 100} {0 0 100 0} {100 0 100 100} {0 100 40 100} {40 200 100 200}
}
# R1 with a wire to R2 on its upper pin, and a loose wire on the same pin
proc b_loose {} {
    fresh
    res 0 30; res 100 30 0 0 R2
    w {0 0 100 0} {0 -60 0 0}
}

# a bar with two free ends, and a pillar from it to R1's pin
proc b_pillar {at} {
    fresh
    res 0 40
    w {-100 -60 100 -60} {0 -60 0 10}
    set ::autotrim_wires $at
}
# a capacitor between a bar and a gnd rail, both its pins on gnd
proc b_gate {} {
    fresh
    inst devices/capa -40 10 3 0 C1 m=1 value=1p
    lab -80 0 gnd l1
    w {-160 -60 20 -60} {-80 0 -80 160} {-70 -60 -70 10} {-80 10 -10 10}
}

# ============================================================================= F
group F {
    b_rail
    check "F1 the rail is split where R2's tap meets it; R2 is on gnd, R1 is not" \
        [list [segs] [net R2 P] [net R1 P]] [list [sorted {20 0 40 0} {60 -100 60 30} {60 30 120 30} {60 30 60 100}] gnd ~]
    check "F2 the label is on the rail's upper end, and no wire is at the lower one but the rail" \
        [list [at l1] [on_wire 60 100] [on_wire 60 101]] {{60 -100} 1 0}
    b_short
    check "F3 R1's two pins are on two nets, with another device on each, and the rail is on none" \
        [list [expr {[rawnet R1 P] eq [rawnet R2 M]}] [expr {[rawnet R1 M] eq [rawnet R3 P]}] \
              [expr {[rawnet R1 P] eq [rawnet R1 M]}]] {1 1 0}
    b_ring
    check "F4 the ring is open, and the wire that closes it is one piece" \
        [list [on_wire 60 100] [expr {[catch {wire_at 40 200 100 200}]}]] {0 0}
}

# ============================================================================= R
set rail [sorted {20 0 40 0} {40 -100 40 0} {40 0 40 30} {40 30 120 30} {40 30 40 100}]
group R {
    row "R1 the rail of the issue, moved onto the end of R1's stub, is whole and the label is on its end" \
        b_rail $whole {-20 0} [concat $rail {l1 {40 -100}}]
    check "R2 the user's move put R1 on gnd" [list [net R1 P] [net R2 P]] {gnd gnd}
    row "R3 in live steps"            b_rail $whole {live -10 0 -20 0} [concat $rail {l1 {40 -100}}]
    row "R4 in live steps, past the stub's end and back" b_rail $whole {live -20 0 -60 0 -20 0} [concat $rail {l1 {40 -100}}]
    row "R5 no label"                 {b_rail; xschem unselect_all; xschem select instance l1; xschem delete} $whole {-20 0} $rail
    row "R6 a label on both ends"     {b_rail; lab 60 100 gnd l2} $whole {-20 0} [concat $rail {l1 {40 -100} l2 {40 100}}]
    row "R7 a label on the rail between its end and the stub" \
        {fresh; res 20 30; res 120 60 0 0 R2; lab 60 -60 gnd l1; w {60 -100 60 100} {60 30 120 30} {20 0 40 0}} \
        $whole {-20 0} [concat $rail {l1 {40 -60}}]
    row "R8 on a diagonal"            b_rail $whole {-20 10} \
        [concat [sorted {20 0 40 0} {40 -90 40 0} {40 0 40 30} {40 30 120 30} {40 30 40 110}] {l1 {40 -90}}]
    row "R9 a rail of one piece, with nothing else on it" {b_one {20 0 40 0}} $one {-20 0} \
        [concat [sorted {20 0 40 0} {40 -100 40 0} {40 0 40 100}] {l1 {40 -100}}]
    row "R10 with free ends shorter than the stub" \
        {fresh; res 20 30; lab 60 -10 gnd l1; w {60 -10 60 10} {20 0 40 0}} {sel_w {60 -10 60 10}} {-20 0} \
        [concat [sorted {20 0 40 0} {40 -10 40 0} {40 0 40 10}] {l1 {40 -10}}]
    row "R11 a horizontal rail with a tap, moved onto the end of a vertical stub" \
        {fresh; res 0 50; res -30 -90 0 0 R2; lab -100 60 gnd l1
         w {-100 60 100 60} {-30 60 -30 -60} {0 20 0 -20}} {sel_w {-100 60 -30 60} {-30 60 100 60}} {0 -80} \
        [concat [sorted {-100 -20 -30 -20} {-30 -20 0 -20} {-30 -60 -30 -20} {0 -20 0 20} {0 -20 100 -20}] {l1 {-100 -20}}]
    row "R12 onto the middle of a wire" {b_one {20 0 50 0}} $one {-20 0} \
        [concat [sorted {20 0 50 0} {40 -100 40 100}] {l1 {40 -100}}]
    row "R13 onto a pin" {fresh; res 10 0 1 0; lab 60 -100 gnd l1; w {60 -100 60 100}} $one {-20 0} \
        [concat [sorted {40 -100 40 0} {40 0 40 100}] {l1 {40 -100}}]
    check "R14 that pin is on gnd" [net R1 P] gnd
    row "R15 onto the end of two wires, one along the rail" {b_one {20 0 40 0} {40 0 40 20}} $one {-20 0} \
        [concat [sorted {20 0 40 0} {40 -100 40 0} {40 0 40 100}] {l1 {40 -100}}]
    row "R16 onto a T" {b_one {20 0 40 0} {40 0 40 20} {40 0 40 -20}} $one {-20 0} \
        [concat [sorted {20 0 40 0} {40 -100 40 0} {40 0 40 100}] {l1 {40 -100}}]
    row "R17 onto two stubs" {b_one {20 0 40 0} {20 -80 40 -80}; res 20 -50 0 0 R2} $one {-20 0} \
        [concat [sorted {20 -80 40 -80} {20 0 40 0} {40 -100 40 -80} {40 -80 40 0} {40 0 40 100}] {l1 {40 -100}}]
    row "R18 only the upper half is dragged" b_rail {sel_w {60 -100 60 30}} {-20 0} \
        [concat [sorted {20 0 40 0} {40 -100 40 0} {40 0 40 30} {40 30 60 30} {60 30 120 30} {60 30 60 100}] {l1 {40 -100}}]
    row "R19 only the lower half is dragged" b_rail {sel_w {60 30 60 100}} {-20 0} \
        [concat [sorted {20 0 40 0} {40 30 40 100} {40 30 60 30} {60 -100 60 30} {60 30 120 30}] {l1 {60 -100}}]
    row "R20 R2 is dragged with it" b_rail {sel_i R2; also_w {60 -100 60 30} {60 30 60 100}} {-20 0} \
        [concat [sorted {20 0 40 0} {40 -100 40 0} {40 0 40 30} {40 30 100 30} {40 30 40 100}] {l1 {40 -100}}]
    row "R21 flipped in the drag" {b_one {20 0 40 0}} $one {-20 0 0 1 -anchor 60 0} \
        [concat [sorted {20 0 40 0} {40 -100 40 0} {40 0 40 100}] {l1 {40 -100}}]
    row "R22 rotated by 90 in the drag" {fresh; res 20 -70; w {0 0 100 0} {20 -100 60 -100}} {sel_w {0 0 100 0}} {60 -140 1 0 -anchor 0 0} \
        [sorted {20 -100 60 -100} {60 -140 60 -100} {60 -100 60 -40}]
    row "R23 rotated by 180 in place" {b_one {20 0 40 0}} $one {-20 200 2 0 local} \
        [concat [sorted {20 0 40 0} {40 -100 40 0} {40 0 40 100}] {l1 {40 100}}]
    row "R24 dragged along itself, past the end of a riser" \
        {fresh; res 80 50 0 0 R4; w {0 0 60 0} {80 20 80 0}} {sel_w {0 0 60 0}} {60 0} \
        [sorted {60 0 80 0} {80 0 120 0} {80 0 80 20}]
    row "R25 its free end, held with a stretch box, dragged past the end of a riser" \
        {fresh; res 80 50 0 0 R4; w {0 0 60 0} {80 20 80 0}} {xschem unselect_all; xschem select_inside 50 -10 70 10} {60 0} \
        [sorted {0 0 80 0} {80 0 120 0} {80 0 80 20}]
    row "R26 two rails at once" \
        {b_one {20 0 40 0} {180 -60 180 60}; res 140 30 0 0 R2; w {140 0 160 0}} \
        {sel_w {60 -100 60 100} {180 -60 180 60}} {-20 0} \
        [concat [sorted {20 0 40 0} {40 -100 40 0} {40 0 40 100} {140 0 160 0} {160 -60 160 0} {160 0 160 60}] {l1 {40 -100}}]
    row "R27 on a diagonal, onto nothing: R2's wire meets it higher up, and it is whole" b_rail $whole {30 20} \
        [concat [sorted {20 0 40 0} {90 -80 90 30} {90 30 120 30} {90 30 90 120}] {l1 {90 -80}}]
    row "R28 without kissing, off the pin it ends on" \
        {fresh; res 20 30; res 60 -130 0 0 R2; w {60 -100 60 100} {20 0 40 0}} $one {nokiss -20 0} \
        [sorted {20 0 40 0} {40 -100 40 0} {40 0 40 100}]
    row "R29 turned so that the wire from its corner comes back over it: it is not cut off with that wire's end" \
        {fresh; inst devices/capa -140 70 3 0 C1 m=1 value=1p; w {-170 70 -170 120} {-220 120 -170 120}} \
        {sel_w {-170 70 -170 120}} {0 250 3 0 -anchor 10 20} \
        [sorted {-170 70 -170 450} {-220 120 -220 450} {-220 450 -170 450} {-170 450 110 450}]
}

# ============================================================================= V
group V {
    row "V1 the stub turns a corner with no pin: its other wire stays" {b_one {0 0 40 0} {0 0 0 -60}; sel_i R1; xschem delete} $one {-20 0} \
        [concat [sorted {0 -60 0 0} {0 0 40 0} {40 -100 40 0} {40 0 40 100}] {l1 {40 -100}}]
    row "V2 past the end of a riser that turns a corner: the riser stays" \
        {fresh; res 130 50 0 0 R4; w {0 0 60 0} {80 20 80 0} {80 20 130 20}} {sel_w {0 0 60 0}} {60 0} \
        [sorted {60 0 80 0} {80 0 120 0} {80 0 80 20} {80 20 130 20}]
    row "V3 the same with the end held" \
        {fresh; res 130 50 0 0 R4; w {0 0 60 0} {80 20 80 0} {80 20 130 20}} {xschem unselect_all; xschem select_inside 50 -10 70 10} {60 0} \
        [sorted {0 0 80 0} {80 0 120 0} {80 0 80 20} {80 20 130 20}]
    row "V4 a tap with a free end: the place where it meets the rail stays, and so does its free end" \
        {fresh; res -200 0; w {60 -100 60 100} {0 30 60 30}} $whole {40 30} \
        [sorted {0 30 100 30} {100 -70 100 30} {100 30 100 130}]
    row "V5 a rail that passes the free end of its own tap: the tap stays where it is on the rail" \
        {fresh; res -200 0; w {-120 -10 60 -10} {40 -60 40 -10}} {sel_w {-120 -10 40 -10} {40 -10 60 -10}} {0 -150} \
        [sorted {-120 -160 40 -160} {40 -160 40 -60} {40 -160 60 -160}]
    row "V6 a ring that the rail closes, with both its ends past it: the ring stays" \
        {fresh; res 0 -30; w {0 0 0 100} {0 0 100 0} {100 0 100 100} {0 100 40 100} {30 200 110 200}} {sel_w {30 200 110 200}} {0 -100} \
        [sorted {0 0 0 100} {0 0 100 0} {0 100 100 100} {100 0 100 100} {100 100 110 100}]
}

# ============================================================================= O
group O {
    # a wire dragged from one pin of a device onto the wire of the other one
    moved {fresh; inst devices/capa 100 120 2 0 C1 m=1 value=1p; res 70 60 0 0 R2
        w {100 150 100 190} {70 90 100 90} {100 90 130 90}} {sel_w {100 150 100 190}} 30 -70
    check "O0 a wire dragged from one pin onto the other pin's wire is whole, with nothing past its free end but its link" \
        [list [covered 130 80 130 120] [expr {[on_wire 130 130] == [on_wire 110 150]}]] {1 1}
    foreach {n build pick margs x1 y1 x2 y2} {
        O1 b_short {sel_w {60 -100 60 100}} {-40 0} 20 -100 20 100
        O2 {b_short; w {60 -100 100 -100}} {sel_w {60 -100 60 100}} {-40 0} 20 -100 20 100
        O3 {b_short; lab 60 100 A l1} {sel_w {60 -100 60 100}} {-40 0} 20 -100 20 100
    } {
        moved $build $pick {*}$margs
        check "$n a rail laid over two pins of R1 that are on two nets: either refused, or its free ends are there" \
            [expr {[covered 60 -100 60 100] || ([on_wire $x1 $y1] && [on_wire $x2 $y2])}] 1
        check "$n-nets R1's two pins are still on two nets" [expr {[rawnet R1 P] eq [rawnet R1 M]}] 0
    }
    moved {b_short; w {60 -100 100 -100}} {sel_w {60 -100 60 100}} -40 20
    check "O4 the same, and the wire that its corner carries along" [list [on_wire 20 -80] [on_wire 20 120] [covered 20 -80 100 -80]] {1 1 1}
    moved {b_short; w {140 -100 140 100} {140 0 180 0}} {sel_w {60 -100 60 100} {140 0 180 0}} -40 10
    check "O5 the same, and a second dragged wire, that its own joint makes shorter" [list [on_wire 20 -90] [on_wire 20 110] [on_wire 150 10]] {1 1 1}
}

# ============================================================================= P
group P {
    row "P1 a wire that closes a ring, merged with the half side it lands on: the ring is whole" \
        b_ring {sel_w {40 200 100 200}} {0 -100} [sorted {0 0 0 100} {0 0 100 0} {0 100 100 100} {100 0 100 100}]
    row "P2 the same, with the two halves drawn in the other order" \
        {fresh; res 0 -30; w {40 200 100 200} {0 0 0 100} {0 0 100 0} {100 0 100 100} {0 100 40 100}} \
        {sel_w {40 200 100 200}} {0 -100} [sorted {0 0 0 100} {0 0 100 0} {0 100 100 100} {100 0 100 100}]
    b_ring; xschem select wire [wire_at 40 200 100 200]; mv live 0 -50 0 -100
    check "P3 in live steps" [segs] [sorted {0 0 0 100} {0 0 100 0} {0 100 100 100} {100 0 100 100}]
    moved {fresh; res 110 -80 3 1; w {80 -80 140 -80}} {sel_w {80 -80 140 -80}} 60 30
    check "P4 a wire across a device, dragged off it, is where it was dragged to" [covered 140 -50 200 -50] 1
}

# ============================================================================= T
group T {
    row "T1 a device and the loose wire on its pin, picked up and put back" b_loose {sel_i R1; also_w {0 -60 0 0}} {0 0} \
        [sorted {0 -60 0 0} {0 0 100 0}]
    row "T2 two loose wires on one pin" {fresh; res 0 30; w {0 -60 0 0} {0 0 -40 0}} {sel_i R1; also_w {0 -60 0 0} {-40 0 0 0}} {0 0} \
        [sorted {-40 0 0 0} {0 -60 0 0}]
    row "T3 (control) dragged off along the loose wire" b_loose {sel_i R1; also_w {0 -60 0 0}} {0 60} \
        [sorted {0 0 0 60} {0 0 100 0}]
    # the pillar between a device and a bar, dragged with the device so that its pin is on the bar: nothing is
    # left of the pillar (issue 1740), and the bar, which has no device, is whole
    foreach at {1 0} {
        foreach {n dx} {a 0 b 40} {
            moved [list b_pillar $at] {sel_i R1; also_w {0 -60 0 10}} $dx -70
            check "T4.$at$n a pillar shrunk to nothing on its bar, autotrim $at: the bar is whole, and R1's pin is on it" \
                [list [covered -100 -60 100 -60] [at R1] [on_wire $dx -70] [on_wire $dx -50]] [list 1 [list $dx -30] 0 0]
        }
        moved {b_gate} {sel_i C1; also_w {-70 -60 -70 10}; set ::autotrim_wires 0} {*}[expr {$at ? {-90 -70} : {live -40 -30 -90 -70}}]
        check "T5.$at the same beside a second rail: both pins are on the bar, and it is whole" \
            [list [covered -160 -60 20 -60] [net C1 p] [net C1 m]] {1 gnd gnd}
    }
    moved {b_pillar 1; res 100 -90 0 0 R2} {sel_i R1; also_w {0 -60 0 10}} 0 -70
    check "T6 a bar with a device on one end keeps the other end too" [list [covered -100 -60 100 -60] [net R1 P]] {1 ~}
}

# ============================================================================= K
# a resistor with a wire on its pin that is its corner with a second one, to R2
proc b_corner {} {
    fresh
    res -110 -70 1 0; res -20 -40 0 0 R2
    w {-80 -70 -80 -10} {-80 -70 -20 -70}
}
# the group drag of issue 0094: the pass that undoes the short leaves a tail, and it goes
proc b_0094 {} {
    fresh
    inst devices/capa    -320 -190 0 0 C12 m=1 value=40u
    inst devices/res     -260  -50 0 1 R18 m=1 value=200
    inst devices/ammeter -360  140 3 0 v8
    inst devices/opin    -270  140 0 0 p5 lab=OUT
    w {-550 140 -550 160} {-550 120 -550 140} {-330 140 -270 140} {-550 140 -400 140} {-400 140 -390 140} \
      {-400 -10 -400 140} {-260 -150 -260 -80} {-320 -300 -320 -220} {-320 -150 -260 -150} \
      {-400 -10 -260 -10} {-420 -300 -320 -300} {-320 -160 -320 -150} {-260 -20 -260 -10}
}
# a turned wire, an end of it on a pin and one on the corner with another wire
proc b_turned {} {
    fresh
    inst devices/capa 100 -160 2 1 C1 m=1 value=1p
    w {100 -160 100 -130} {100 -160 140 -160}
}
group K {
    row "K1 an end that was a corner, dragged past it along its own wire, is cut at the corner" \
        b_corner {sel_w {-80 -70 -80 -10}} {0 -50} [sorted {-80 -70 -20 -70} {-80 -70 -80 -60}]
    moved b_0094 {sel_i C12 R18; also_w {-260 -150 -260 -80} {-320 -150 -260 -150} {-320 -160 -320 -150}} -40 70
    check "K2 the tail that undoing a short leaves beside a dragged group is gone" \
        [list [on_wire -300 50] [on_wire -280 50] [on_wire -260 50]] {1 0 0}
    row "K3 an end that was a corner, turned with its wire: the wire that meets it is moved out to it" \
        b_turned {sel_w {100 -160 100 -130}} {0 -80 1 0 -anchor 30 40} \
        [sorted {100 -130 230 -130} {140 -160 140 30} {140 30 230 30} {230 -130 230 30}]
    row "K4 a loose wire on the pin of a dragged device, not selected itself, stays: its free end was free before the move (issue 2326)" \
        b_loose {sel_i R1} {0 0} [sorted {0 -60 0 0} {0 0 100 0}]
    row "K10 the same when another wire is dragged with the device" {b_loose; w {200 0 300 0}} {sel_i R1; also_w {200 0 300 0}} {0 0} \
        [sorted {0 -60 0 0} {0 0 100 0} {200 0 300 0}]
    row "K5 a rail on the net A dragged onto a stub of another net: refused" {b_one {20 0 40 0}; lab 20 0 A l2} $one {-20 0} \
        [concat [sorted {20 0 40 0} {60 -100 60 100}] {l1 {60 -100} l2 {20 0}}]
    check "K6 its nets are as they were" [net R1 P] A
    row "K7 the rail of the issue, and a stub of another net: refused" {b_rail; lab 20 0 A l2} $whole {-20 0} \
        [concat [sorted {20 0 40 0} {60 -100 60 30} {60 30 120 30} {60 30 60 100}] {l1 {60 -100} l2 {20 0}}]
    moved {b_one {20 0 40 0}; res 60 130 0 0 R3} {sel_i R3} -20 0
    check "K8 the rail follows a dragged device at one end: its free end is where it was" \
        [list [covered 60 -100 60 80] [on_wire 40 100]] {1 1}
    row "K9 onto the free end of another rail, end to end" {b_one {40 100 40 200}} $one {-20 0} \
        [concat [sorted {40 -100 40 200}] {l1 {40 -100}}]
}

# ============================================================================= S
# a rail with a stub's end at y=ys on its way, and a tap at y=yt ({} = none), along y or (tr) along x;
# labels at its ends as `labs` says. Dragged onto the stub: the rail, its labels and the stub.
proc sweep1 {ys yt tr labs} {
    fresh
    if {$tr} { proc xy {x y} { return [list $y $x] } } else { proc xy {x y} { return [list $x $y] } }
    proc seg {a b c d} { set s [concat [xy $a $b] [xy $c $d]]; return $s }
    if {$tr} { res 30 20 3 1; res [expr {($yt eq {} ? 0 : $yt) + 30}] 160 3 1 R2 } \
    else     { res 20 30;     res 160 [expr {($yt eq {} ? 0 : $yt) + 30}] 0 0 R2 }
    if {[string match *t* $labs]} { lab {*}[xy 60 -100] N l1 }
    if {[string match *b* $labs]} { lab {*}[xy 60 100] N l2 }
    w [seg 20 0 40 0] [seg 60 -100 60 100]
    if {$ys != 0} { w [seg 20 $ys 20 0] [seg 20 $ys 40 $ys] }
    if {$yt ne {}} { w [seg 60 $yt 160 $yt] }
    xschem unselect_all
    foreach s [segs] { lassign [seg {*}$s] a b c d; if {$a == 60 && $c == 60} { also_w $s } }
    mv {*}[xy -20 0]
    set bad {}
    if {![covered {*}[seg 40 -100 40 100]]} { lappend bad rail }
    if {![covered {*}[seg 20 $ys 40 $ys]]} { lappend bad stub }
    if {[string match *t* $labs] && [at l1] ne [xy 40 -100]} { lappend bad l1 }
    if {[string match *b* $labs] && [at l2] ne [xy 40 100]} { lappend bad l2 }
    if {$yt ne {}} { if {[rawnet R2 P] eq [rawnet R1 P]} { incr ::joined } else { lappend bad tap } }
    return $bad
}
group S {
    set bad {}; set n 0; set ::joined 0
    foreach tr {0 1} { foreach ys {-60 0 70} { foreach yt {{} -80 -30 0 40 100} { foreach labs {{} t b tb} {
        incr n
        set b [sweep1 $ys $yt $tr $labs]
        if {[llength $b]} { lappend bad [list $tr $ys $yt $labs $b] }
    } } } }
    check "S1 every rail of the sweep is whole where it was dragged to, with its labels and the stub it met" $bad {}
    check "S2 (the sweep rides) each one with a tap joined the tap's net and the stub's" [list $n $::joined] {144 120}
}

# ============================================================================= U
group U {
    b_rail; set s0 [segs]; uplevel #0 $whole
    mv -20 0; set s1 [segs]
    xschem undo; set u [list [segs] [at l1]]
    xschem redo; set r [list [segs] [at l1]]
    check "U1 one undo takes the drag back, the label too, and redo makes it again" \
        [list [expr {$u eq [list $s0 {60 -100}]}] [expr {$r eq [list $s1 {40 -100}]}] [expr {$s1 eq $rail}]] {1 1 1}
    b_rail; uplevel #0 $whole; mv -20 0
    xschem unselect_all
    foreach s [segs] { if {[lindex $s 0] == 40 && [lindex $s 2] == 40} { also_w $s } }
    mv 40 0
    check "U2 the next drag, off the stub, takes the whole rail and its label" \
        [list [covered 80 -100 80 100] [at l1] [on_wire 20 0]] {1 {80 -100} 1}
    b_rail; set ::fluid_editing 0; uplevel #0 $whole; mv -20 0
    check "U3 (control) without fluid editing the rail was whole before too" [covered 40 -100 40 100] 1
}

# ============================================================================= G
group G {
    if {!$have_tk} {
        puts "skip: G1-G3 need a display (the drag with pointer events)"
    } else {
        set WIN .drw
        catch { set w [xschem get current_win_path]; if {$w ne {}} { set WIN $w } }
        for {set i 0} {$i < 40} {incr i} {
            if {![catch {winfo viewable $WIN} vv] && $vv} break
            update idletasks; after 100; update
        }
        update idletasks; catch { focus -force $WIN }; update idletasks
        proc scr {sx sy} {
            set xo [xschem get xorigin]; set yo [xschem get yorigin]; set z [xschem get zoom]
            return [list [expr {int(round(($sx+$xo)/$z))}] [expr {int(round(($sy+$yo)/$z))}]]
        }
        proc g_press {x y} { lassign [scr $x $y] a b; xschem callback $::WIN 4 $a $b 0 1 0 0 }
        proc g_move {x y}  { lassign [scr $x $y] a b; xschem callback $::WIN 6 $a $b 0 0 0 256 }
        proc g_rel {x y}   { lassign [scr $x $y] a b; xschem callback $::WIN 5 $a $b 0 1 0 256 }
        proc g_drag {px py dx dy steps} {
            g_press $px $py
            for {set k 1} {$k <= $steps} {incr k} {
                g_move [expr {$px + double($dx) * $k / $steps}] [expr {$py + double($dy) * $k / $steps}]
                update idletasks
            }
            g_rel [expr {$px + $dx}] [expr {$py + $dy}]
            update
        }
        uplevel #0 {set intuitive_interface 1}
        b_rail; xschem zoom_full; uplevel #0 $whole; update
        g_drag 60 -50 -20 0 10
        check "G1 a real drag of the rail of the issue, both halves selected: it is whole, the label is on its end" \
            [list [segs] [at l1] [ciw_said]] [list $rail {40 -100} {}]
        b_one {20 0 40 0}; xschem zoom_full; xschem unselect_all; update
        g_drag 60 -50 -20 0 10
        check "G2 a press on a rail of one piece, and a drag" \
            [list [segs] [at l1]] [list [sorted {20 0 40 0} {40 -100 40 0} {40 0 40 100}] {40 -100}]
        b_rail; xschem zoom_full; uplevel #0 $whole; update
        g_drag 60 -50 -60 0 20
        check "G3 the same rail dragged across R1: both its ends are there" [list [on_wire 0 -100] [on_wire 0 100] [at l1]] {1 1 {0 -100}}
        xschem set modified 0
    }
}

catch { xschem fluid_trace stop }
check "EVERY band above this one RAN TO ITS END (names of any abandoned band)" $::abortnames {}
puts "npass=$npass fail=$fail"
if {$fail == 0} { puts "OVERALL: ok ($npass checks)" } else { puts "OVERALL: FAIL ($fail of [expr {$npass + $fail}])" }
puts [expr {$fail == 0 ? "RESULT: ALL PASS" : "RESULT: $fail FAILED"}]
flush stdout
exit [expr {$fail != 0}]
