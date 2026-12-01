# issue 1819 -- a move that lands a floating pin on the net its device's other pin is on is accepted
# (doc/claude/issues/1819-*.md; fluid_check_device_merge() and fluid_user_joins() in src/move.c).
#
# A connected drag is refused when it merges two nets of one device. An unconnected pin has an
# automatic net name, so landing it (both plates of a capacitor on ground, a MOS bulk on its
# source's rail) looked like such a merge. It is accepted when the user's own move makes the
# contact, and refused as before when only a leg the router lays makes it.
#
# Every row makes the same move twice, with the check on and with it off. With the check off a move
# is never refused, so that run says what the move would make: an accepted row must end on that very
# sheet, and a refused row must really have shorted the pins (it is not refused for nothing).
#
# Bands:
#   F  the fixtures: the pins are where the rows take them to be, and which are floating
#   A  accepted: a pin with nothing on it and with a dangling wire, mid-wire, on a soldered junction,
#      on a corner, on a pin, on a label; two pins at once; a wire dragged onto a pin or onto its
#      dangling wire; rotate and flip; live steps
#   M  accepted: the MOS bulk, nfet and pfet, the device moved or the rail moved
#   K  still refused: a leg the router lays over a floating pin, of a device that moves and of one
#      that does not; two real nets; a net with a name; a floating pin beside a real merge (K7, once
#      refused, is accepted since issue 1823: test_move_landing_1822_1824)
#   V  the published variables, undo, and the selection
#   C  the capture (issue 1817): no case for a landing, and why.txt does not list one
#   G  (display arm) a real drag with pointer events
#
#   tests/headless/run_suites.sh --nogui test_move_floating_pin_1819
#   tests/headless/run_suites.sh test_move_floating_pin_1819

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
set scratch [test_scratch floatpin]
set tmp [file join $scratch tmp]
file mkdir $tmp
set ::env(TMPDIR) $tmp
# a trace the launching shell asked for: this suite starts and stops its own
catch { xschem fluid_trace stop }

# the devices, and the user's MOS
set defs [file join $scratch library.defs]
set ch [open $defs w]
puts $ch "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $ch "DEFINE sky130_fd_pr [file join $repo sky130A xschem_libs sky130_fd_pr]"
close $ch
set ::XSCHEM_LIBRARY_DEFS $defs
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}

set ::ciw {}
proc ciw_echo {line {tag {}}} { lappend ::ciw $line }
proc ciw_said {} { return [lsearch -all -inline -regexp $::ciw {^(move refused:|wire not moved:|a wire was not moved:)}] }
if {$have_tk} { proc tk_messageBox {args} { return ok } }

proc slurp {f} { set ch [open $f r]; set s [read $ch]; close $ch; return $s }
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
# the geometry of the sheet: the wires, and where every instance is and how it is turned
proc sheet {} {
    set r [segs]
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} { lappend r [lrange [xschem instance_coord $i] 2 5] }
    return $r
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
# the nets of an instance's pins, in pin order; automatic names are said as ~1, ~2 ... in that order
proc nets {inst} {
    xschem resolved_net 0
    set r {}
    foreach {p n} [lrange [xschem instance_nodemap $inst] 1 end] {
        if {[regexp {^#net[0-9]+$} $n]} {
            if {![info exists as($n)]} { set as($n) ~[expr {[array size as] + 1}] }
            set n $as($n)
        }
        lappend r $n
    }
    return $r
}
proc sel_i {args} { xschem unselect_all; foreach n $args { xschem select instance $n } }
proc sel_w {args} { xschem unselect_all; foreach w $args { xschem select wire [wire_at {*}$w] } }
proc also_w {args} { foreach w $args { xschem select wire [wire_at {*}$w] } }
proc w {args} { foreach s $args { xschem wire {*}$s }; xschem unselect_all }
proc inst {sym x y rot flip name args} { xschem instance $sym $x $y $rot $flip "name=$name $args" }
proc cap {x y {rot 0} {flip 0} {name C1}} { inst devices/capa $x $y $rot $flip $name m=1 value=1p }
proc res {x y {rot 0} {flip 0} {name R1}} { inst devices/res $x $y $rot $flip $name m=1 value=1k }
proc lab {x y net name} { inst devices/lab_pin $x $y 0 0 $name lab=$net }
proc fet {kind x y} {
    xschem instance sky130_fd_pr/${kind}_01v8 $x $y 0 0 \
        "name=M1 W=1 L=0.15 nf=1 mult=1 model=${kind}_01v8 spiceprefix=X"
}

# one move, with the check on and with it off. args: the arguments of xschem move_objects, or
# {live x y x y ...} for a move made in live steps from (0,0).
proc mv {args} {
    if {[lindex $args 0] eq "live"} {
        xschem move_objects start 0 0 stretch kissing
        foreach {x y} [lrange $args 1 end] { xschem move_objects step $x $y }
        xschem move_objects end
    } else {
        xschem move_objects {*}$args stretch kissing
    }
}
proc both {build pick inst args} {
    set r {}
    foreach e {1 0} {
        uplevel #0 $build
        set ::fluid_enforce_invariants $e
        uplevel #0 $pick
        set before [sheet]
        set n0 [nets $inst]
        set ::fluid_last_move_dev_merges none
        mv {*}$args
        lappend r [list [expr {[sheet] ne $before}] [sheet] $::fluid_last_move_dev_merges [nets $inst] $n0]
    }
    set ::fluid_enforce_invariants 1
    return $r
}
# accepted: {moved, ends on the sheet of the run without the check, merges counted, nets after}
proc accepted {name build pick inst nets args} {
    set r [both $build $pick $inst {*}$args]
    lassign [lindex $r 0] m1 s1 d1 n1
    lassign [lindex $r 1] m0 s0 d0 n0
    check $name [list $m1 [expr {$s1 eq $s0}] $d1 $d0 $n1] [list 1 1 0 0 $nets]
}
# refused: {moved, nets as they were, merges counted with the check on and off, nets with it off}
proc refused {name build pick inst merges nets args} {
    set r [both $build $pick $inst {*}$args]
    lassign [lindex $r 0] m1 s1 d1 n1 was
    lassign [lindex $r 1] m0 s0 d0 n0
    check $name [list $m1 [expr {$n1 eq $was}] $d1 $d0 $m0 $n0] [list 0 1 $merges $merges 1 $nets]
}

# ------------------------------------------------------------------------- fixtures
# a capacitor, its top plate wired to a gnd rail, its bottom plate floating
proc b_cap {} {
    fresh
    cap 0 0
    lab -100 100 gnd l1
    w {-100 100 200 100} {-100 -30 0 -30} {-100 -30 -100 100}
}
# the same with a tap soldered to the middle of the rail
proc b_tap {} {
    b_cap
    res 60 190 0 0 R9
    w {60 100 60 160}
}
proc b_cap_w {args} { b_cap; w {*}$args }
# a resistor with nothing connected, and a gnd rail beside it
proc b_rail {} {
    fresh
    res 0 0
    lab 100 -100 gnd l1
    w {100 -100 100 100}
}
# a stationary capacitor, its bottom plate on N and its top plate floating
proc b_still {} {
    fresh
    res 0 30
    lab -100 0 N l1
    cap 50 30
    lab 50 60 N l2
    w {-100 0 0 0}
}
# a capacitor on the end of a wire that comes down from a label
proc b_hang {} {
    fresh
    cap 0 0
    lab 0 -100 N l1
    w {0 -30 0 -100}
}
# a capacitor with a dangling wire below it, its top plate wired round to a rail above
proc b_turn {} {
    fresh
    cap 0 0
    lab -100 -200 gnd l1
    w {-100 -200 200 -200} {0 -30 100 -30} {100 -200 100 -30} {0 30 0 60}
}
# an nfet, its source wired down to the gnd rail, drain and gate named, bulk floating
proc b_nfet {{x0 20}} {
    fresh
    fet nfet 0 0
    lab 200 100 gnd l1
    lab 20 -100 d l2
    lab -100 0 g l3
    w [list $x0 100 200 100] {20 30 20 100} {20 -100 20 -30} {-100 0 -20 0}
}
proc b_pfet {} {
    fresh
    fet pfet 0 0
    lab 200 -100 vdd l1
    lab 20 100 d l2
    w {20 -100 200 -100} {20 -100 20 -30} {20 30 20 100}
}
# an nfet, its source tapping a vertical gnd rail, a dangling wire on its bulk
proc b_stub {} {
    fresh
    fet nfet 0 0
    lab 60 -100 gnd l1
    w {60 -100 60 100} {20 30 60 30} {20 0 40 0}
}
# the named rail of issue 0105: R18 moved by (-90,-40) has both pins on the net VDD
proc b_merge {} {
    fresh
    inst devices/capa    -320 -190 0 0 C12 m=1 value=40u
    inst devices/res      -40    0 3 1 R18 m=1 value=200
    inst devices/ammeter -360  140 3 0 v8
    inst devices/opin    -270  140 0 0 p5 lab=OUT
    inst devices/lab_pin -200  -40 0 0 lvdd lab=VDD
    w {-550 140 -550 160} {-550 120 -550 140} {-330 140 -270 140} {-550 140 -400 140} \
      {-400 140 -390 140} {-400 -40 -400 140} {-320 -300 -320 -220} {-420 -300 -320 -300} \
      {-320 -160 -320 -150} {-320 -150 -80 -150} {-400 -40 0 -40} {-80 -150 -80 0} \
      {0 -40 0 0} {-80 0 -70 0} {-10 0 0 0}
}

# ============================================================================= F
group F {
    b_cap
    check "F1 the capacitor's plates, and the floating one is on an automatic name" \
        [list [xschem instance_pin_coord C1 name p] [xschem instance_pin_coord C1 name m] [nets C1]] \
        {{{p} 0 -30} {{m} 0 30} {gnd ~1}}
    b_tap
    check "F2 the tap's joint is a split of the rail, and both halves are gnd" \
        [list [expr {[catch {wire_at -100 100 60 100}] + [catch {wire_at 60 100 200 100}]}] [lindex [nets R9] 0]] {0 gnd}
    b_nfet
    check "F3 the nfet's pins, and only its bulk floats" \
        [list [xschem instance_pin_coord M1 name S] [xschem instance_pin_coord M1 name B] \
              [nets M1]] \
        {{{S} 20 30} {{B} 20 0} {d g gnd ~1}}
    b_pfet
    check "F4 the pfet's pins, its source is on top; bulk and gate float, on two names" \
        [list [xschem instance_pin_coord M1 name S] [xschem instance_pin_coord M1 name B] [nets M1]] \
        {{{S} 20 -30} {{B} 20 0} {d ~1 vdd ~2}}
    b_stub
    check "F5 the rail is split where the source taps it, and the bulk's wire ends short of it" \
        [list [segs] [nets M1]] {{{20 0 40 0} {20 30 60 30} {60 -100 60 30} {60 30 60 100}} {~1 ~2 gnd ~3}}
    b_still
    check "F6 the capacitor that stays: one plate on N, one floating" [nets C1] {~1 N}
    # a move that lands a floating pin on a net none of its device's pins is on: accepted before too
    accepted "F7 (control) a pin landed on a net its device is not on" \
        {fresh; cap 0 0; lab -100 100 gnd l1; w {-100 100 200 100}} {sel_i C1} C1 {~1 gnd} 0 70
}

# ============================================================================= A
group A {
    accepted "A1 a bare plate, mid-wire, straight down"   b_cap {sel_i C1} C1 {gnd gnd} 0 70
    accepted "A2 a bare plate, mid-wire, on a diagonal"   b_cap {sel_i C1} C1 {gnd gnd} 50 70
    accepted "A3 a bare plate on a soldered junction in mid-wire" b_tap {sel_i C1} C1 {gnd gnd} 60 70
    accepted "A4 a bare plate on the corner where the label is" b_cap {sel_i C1} C1 {gnd gnd} -100 70
    accepted "A5 a bare plate on the free end of the rail" b_cap {sel_i C1} C1 {gnd gnd} 200 70
    accepted "A6 both plates on the wire that feeds the top one" b_cap {sel_i C1} C1 {gnd gnd} -100 20
    accepted "A7 a plate with a dangling wire below it"   {b_cap_w {0 30 0 60}} {sel_i C1} C1 {gnd gnd} 0 70
    accepted "A8 a plate with a dangling wire beside it"  {b_cap_w {0 30 60 30}} {sel_i C1} C1 {gnd gnd} 0 70
    accepted "A9 a plate with a dangling wire of two pieces" \
        {b_cap_w {0 30 60 30} {60 30 60 60}} {sel_i C1} C1 {gnd gnd} 0 70
    accepted "A10 a resistor" {fresh; res 0 0; lab -100 100 gnd l1; w {-100 100 200 100} {-100 -30 0 -30} {-100 -30 -100 100}} \
        {sel_i R1} R1 {gnd gnd} 0 70
    accepted "A11 two floating pins landed together on one rail" b_rail {sel_i R1} R1 {gnd gnd} 100 0
    accepted "A12 two floating pins, one with a dangling wire" {b_rail; w {0 30 40 30}} {sel_i R1} R1 {gnd gnd} 100 0
    accepted "A13 rotated by 180 in the drag"     b_cap {sel_i C1} C1 {gnd gnd} 0 130 2 0 -anchor 0 0
    accepted "A14 rotated by 180 in place"        b_cap {sel_i C1} C1 {gnd gnd} 0 130 2 0 local
    accepted "A15 rotated by 90 in the drag"      b_cap {sel_i C1} C1 {gnd gnd} 120 100 1 0 -anchor 0 0
    accepted "A16 rotated by 270 in place"        b_cap {sel_i C1} C1 {gnd gnd} 120 100 3 0 local
    accepted "A17 flipped in the drag"            b_cap {sel_i C1} C1 {gnd gnd} 0 70 0 1 -anchor 0 0
    accepted "A18 flipped about a pivot beside it" b_cap {sel_i C1} C1 {gnd gnd} -20 70 0 1 -anchor 40 0
    accepted "A19 in live steps"                  b_cap {sel_i C1} C1 {gnd gnd} live 0 20 10 60 0 70
    accepted "A20 in live steps, past the rail and back" b_cap {sel_i C1} C1 {gnd gnd} live 0 70 0 140 50 90 50 70
    accepted "A21 a pin landed on a pin of another device" b_still {sel_i R1} C1 {N N} 50 0
    accepted "A22 a label dragged onto the floating pin" b_still {sel_i l1} C1 {N N} 150 0
    accepted "A23 a rail dragged onto the pin"    b_cap {sel_w {-100 100 200 100}} C1 {gnd gnd} 0 -70
    accepted "A24 a rail dragged onto the end of the pin's dangling wire" \
        {b_cap_w {0 30 0 60}} {sel_w {-100 100 200 100}} C1 {gnd gnd} 0 -40
    accepted "A25 a wire's end, held with a stretch box, dragged onto the pin" \
        {fresh; cap 0 0; lab 0 -30 gnd l1; lab -200 60 gnd l2; w {-200 60 -40 60}} \
        {xschem unselect_all; xschem select_inside -50 50 -30 70} C1 {gnd gnd} 40 -30
    accepted "A26 a wire between two dragged devices, not selected, carried onto the pin" \
        {fresh; cap 0 0; lab 0 30 N l1; res -100 -130; res 100 -130 0 0 R2; lab -100 -60 N l2
         w {-100 -100 100 -100} {-100 -100 -100 -60}} {sel_i R1 R2} C1 {N N} 0 70
    accepted "A27 a device and its wire, both selected, over the pin" b_still \
        {sel_i R1; also_w {-100 0 0 0}} C1 {N N} 100 0
    accepted "A28 a wire of no net, dragged so that it joins the dangling wire to the other net" \
        {fresh; cap 0 0; lab 0 -30 N l1; lab 100 60 N l2; w {0 30 0 60} {80 60 100 60} {0 120 80 120}} \
        {sel_w {0 120 80 120}} C1 {N N} 0 -60
    accepted "A29 a pin landed where the wire of its other pin was fed from: on the label there" \
        b_hang {sel_i C1} C1 {N N} 0 -130
    accepted "A30 the other pin's net is an automatic one with another device on it" \
        {fresh; cap 0 0; res 60 -70; lab 60 -40 N l1; w {0 -30 0 -100} {0 -100 60 -100}} \
        {sel_i C1} C1 {~1 ~1} 0 -130
    # the dangling wire is selected too: it is carried whole, and its free end is what lands
    set pick {sel_i C1; also_w {0 30 0 60}}
    accepted "A31 a device and its dangling wire, rotated by 180, the wire on the rail" b_turn $pick C1 {gnd gnd} \
        0 -140 2 0 -anchor 0 0
    accepted "A32 ...rotated by 90, the wire on the riser" b_turn $pick C1 {gnd gnd} 160 -100 1 0 -anchor 0 0
    accepted "A33 ...rotated by 270, the wire on the riser" b_turn $pick C1 {gnd gnd} 40 -100 3 0 -anchor 0 0
    accepted "A34 ...flipped, the wire on the rail" \
        {fresh; cap 0 0; lab -100 -200 gnd l1
         w {-100 -200 -100 200} {-100 -200 100 -200} {100 -200 100 -30} {0 -30 100 -30} {0 30 40 30}} \
        {sel_i C1; also_w {0 30 40 30}} C1 {gnd gnd} -60 0 0 1 -anchor 0 0
}

# ============================================================================= M
group M {
    accepted "M1 nfet: the bulk lands on its source's rail"       b_nfet {sel_i M1} M1 {d g gnd gnd} 0 100
    accepted "M2 nfet: the rail is dragged to the bulk"           b_nfet {sel_w {20 100 200 100}} M1 {d g gnd gnd} 0 -100
    accepted "M3 nfet: the rail is dragged to the bulk's dangling wire" \
        {b_nfet; w {20 0 60 0}} {sel_w {20 100 200 100}} M1 {d g gnd gnd} 0 -100
    accepted "M4 pfet: the bulk lands on its source's rail"       b_pfet {sel_i M1} M1 {d ~1 vdd vdd} 0 -100
    accepted "M5 nfet: drain, source and bulk land on one rail"   b_stub {sel_i M1} M1 {gnd ~1 gnd gnd} 40 0
    accepted "M6 nfet, flipped onto the rail"                     b_stub {sel_i M1} M1 {gnd ~1 gnd gnd} 0 0 0 1 -anchor 40 0
    accepted "M7 nfet with the bulk's wire selected: the wire reaches the rail" \
        b_stub {sel_i M1; also_w {20 0 40 0}} M1 {~1 ~2 gnd gnd} 20 0
    accepted "M8 half of the rail dragged onto the bulk's wire"   b_stub {sel_w {60 -100 60 30}} M1 {~1 ~2 gnd gnd} -20 0
    accepted "M9 both halves of the rail"                         b_stub {sel_w {60 -100 60 30} {60 30 60 100}} M1 {~1 ~2 gnd gnd} -20 0
}

# ============================================================================= K
group K {
    refused "K1 a wire stretched along itself over the floating pin of a device that stays" \
        b_still {sel_i R1} C1 1 {N N} 100 0
    refused "K2 the riser of a dragged wire, stretched over the floating pin of a device that stays" \
        {fresh; cap 0 70; lab 0 -50 N l1; lab 0 100 N l2; w {0 -50 0 0} {0 0 100 0}} \
        {sel_w {0 0 100 0}} C1 1 {N N} 0 60
    refused "K3 both pins of a device that stays float, a wire is stretched over both" \
        {fresh; res 0 30; lab -100 0 N l1; cap 80 0 1; w {-100 0 0 0}} {sel_i R1} C1 1 {N N} 200 0
    refused "K4 the moved device's own floating pin, under the wire of its other pin" \
        b_hang {sel_i C1} C1 1 {N N} 0 -170
    refused "K5 the floating pin's dangling wire, stretched over the end of a wire of the other net" \
        {fresh; cap 0 0; lab 100 -30 N l1; lab -60 -80 N l2; w {0 -30 100 -30} {0 30 0 100} {-60 -80 0 -80}} \
        {sel_i C1} C1 1 {N N} 0 -150
    refused "K6 a pin landed on the free end of the wire the same drag stretches" \
        {fresh; cap 0 0; w {0 -30 0 -100}} {sel_i C1} C1 1 {~1 ~1} 0 -130
    accepted "K7 a wire of the device dragged onto the net: accepted since issue 1823, the exit stub leaves it there" \
        {fresh; res 100 100 2 1; lab 140 -20 B l0
         w {100 70 100 -20} {100 -20 140 -20} {140 -20 140 130} {0 130 100 130}} \
        {sel_i R1; also_w {0 130 100 130}} R1 {B B} 120 0
    refused "K8 two real nets: the named rail of issue 0105" b_merge {sel_i R18} R18 1 {VDD VDD} -90 -40
    refused "K9 an automatic net with another device's pin on it" \
        {b_cap; res 60 -30 0 0 R8; w {0 30 60 30} {60 30 60 0}} {sel_i C1} C1 1 {gnd gnd} 100 70
    foreach {k net} {a foo b {#foo} c {#net77} d gnd2} {
        refused "K10$k a net with a name and one pin: $net" \
            "b_cap; lab 60 30 [list $net] l9; w {0 30 60 30}" {sel_i C1} C1 1 {gnd gnd} 100 70
    }
    # the gate, on net g, lands on the rail as well as the bulk: the bulk's landing does not count,
    # the gate's does, and so does its label
    refused "K11 a landing beside a real merge: only the real one counts" \
        {b_nfet -200} {sel_i M1} M1 1 {d gnd gnd gnd} 0 100
    # the floating pin and the other net meet only through a wire the drag stretches
    refused "K12 a device's wire stretched over the floating pin's dangling wire" \
        {b_still; w {50 0 50 -40}} {sel_i R1} C1 1 {N N} 100 0
    # ...and two loose wires are dragged along, one onto each net: they are two nets, not one
    refused "K13 the same with a loose wire landed on each of the two nets" \
        {b_still; lab 150 150 N l3
         w {50 0 50 -40} {50 150 150 150} {-90 -40 -50 -40} {-90 150 -50 150}} \
        {sel_i R1; also_w {-90 -40 -50 -40} {-90 150 -50 150}} C1 1 {N N} 100 0
}

# ============================================================================= V
group V {
    b_cap; sel_i C1; mv 0 70
    set v {}
    foreach n {violations dev_merges disconnects} { lappend v [set ::fluid_last_move_$n] }
    check "V1 a landing: no violation, no merge; the pin that changed net is still counted as one" $v {0 0 1}
    b_still; sel_i R1; mv 100 0
    set v {}
    foreach n {violations dev_merges disconnects} { lappend v [set ::fluid_last_move_$n] }
    check "V2 a router-made contact: one merge, as before" $v {0 1 1}
    b_cap; sel_i C1
    set s0 [sheet]
    mv 0 70
    set s1 [sheet]
    set sel {}
    foreach o [xschem selection] { lappend sel [lrange $o 0 1] }
    check "V3 after a landing the device is there, and only it is selected" \
        [list [lrange [xschem instance_coord C1] 2 3] $sel] {{0 70} {{instance 0}}}
    xschem undo
    set u [sheet]
    xschem redo
    check "V4 one undo takes the landing back, redo makes it again" \
        [list [expr {$u eq $s0}] [expr {[sheet] eq $s1}] [expr {$s0 ne $s1}]] {1 1 1}
    b_cap; sel_i C1; mv 0 70; mv 10 -20
    check "V5 the landing is an ordinary connection: the next drag keeps both plates on gnd" \
        [list [nets C1] $::fluid_last_move_dev_merges] {{gnd gnd} 0}
    b_cap
    set ::fluid_editing 0
    set ::fluid_last_move_dev_merges none
    sel_i C1; mv 0 70
    check "V6 without fluid editing nothing is checked or published" $::fluid_last_move_dev_merges none
}

# ============================================================================= C
group C {
    proc cases {} {
        return [lsort -dictionary [glob -nocomplain -directory $::tmp xschem_fltrace_[pid]_refused_*]]
    }
    proc why {} {
        set r {}
        foreach l [split [slurp [file join [lindex [cases] end] why.txt]] \n] {
            if {[regexp {was on net} $l]} { lappend r [string trim $l] }
        }
        return $r
    }
    catch { unset ::env(FLUID_TRACE) }
    fluid_trace_start
    b_cap; sel_i C1; mv 0 70
    check "C1 a landing is accepted: no case" [llength [cases]] 0
    b_still; sel_i R1; mv 100 0
    check "C2 a router-made contact leaves a case that names the pair" [why] \
        {{pin p of instance C1 at (50,0) was on net #net2 and pin m of instance C1 at (50,60) on net N; after the move both are on net N}}
    b_nfet -200; sel_i M1; mv 0 100
    check "C3 a landing beside a real merge: only the real one is listed" [why] \
        {{pin G of instance M1 at (-20,100) was on net g and pin S of instance M1 at (20,130) on net gnd; after the move both are on net gnd}}
    check "C4 and those were the only two cases" [llength [cases]] 2
    xschem fluid_trace stop
}

# ============================================================================= G
group G {
    if {!$have_tk} {
        puts "skip: G1-G3 need a display (the drag, and the CIW line)"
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
        b_cap; xschem zoom_full; update
        set at [lrange [xschem instance_coord C1] 2 3]
        g_drag 0 0 0 70 14
        check "G1 a real drag of the capacitor onto the rail: it is there, both plates on gnd, nothing is said" \
            [list $at [lrange [xschem instance_coord C1] 2 3] [nets C1] [ciw_said]] {{0 0} {0 70} {gnd gnd} {}}
        b_nfet; xschem zoom_full; update
        g_drag 0 0 0 100 20
        check "G2 the same with the nfet's bulk" \
            [list [lrange [xschem instance_coord M1] 2 3] [nets M1] [ciw_said]] {{0 100} {d g gnd gnd} {}}
        b_hang; xschem zoom_full; update
        g_drag 0 0 0 -170 34
        check "G3 (control) a drag that only the router's leg would short is refused, and the CIW says so" \
            [list [lrange [xschem instance_coord C1] 2 3] [nets C1] [string range [lindex [ciw_said] 0] 0 12]] \
            {{0 0} {N ~1} {move refused:}}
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
