# issues 1822, 1823, 1824 -- a connection that the user's own move makes stays as the user made it
# (doc/claude/issues/1822-*.md .. 1824-*.md; fluid_user_picture() and what reads it, in src/move.c).
#
# 1822: two or more pins of one device, wired together with nothing else on their unnamed net, float as
#       one pin alone does: landing them on the device's other net is accepted.
# 1823: a wire that the drag carries whole and puts on a net stays where it was put. The exit stub of its
#       device's pin bent it aside, joined the net elsewhere, and the move was refused.
# 1824: a bare pin (floating, with no wire that leads anywhere) landed on an unnamed rail connects and the
#       rail stays. The de-shorter put a jog in the rail, or took it away, and the pin stayed unconnected.
#
# As in test_move_floating_pin_1819, an accepted row makes the move with the check on and with it off and
# must end on one sheet. A row that says the rail or the wire is kept names the segments that must still
# be there, whole, at the end.
#
# Bands:
#   F  the fixtures
#   T  1822: tied pins, moved or met by a dragged rail; rotate, flip, live steps
#   U  1822, still refused: another device's pin, a name, a bus, a vectored instance, a router's leg
#   S  1823: the dragged wire stays; the controls where the exit stub still bends one
#   R  1824: landings along a rail, at its end, at its corners; nfet, pfet, two devices, tied pins;
#      rotate, flip; the rail dragged; live steps; a rail with a name; the device has no other pin there
#   D  1824, still de-shorted or refused: a router's leg over a pin, two real nets, a pin with a wire
#      that leads somewhere
#   V  undo, the selection, the published variables
#   G  (display arm) a real drag with pointer events
#
#   tests/headless/run_suites.sh --nogui test_move_landing_1822_1824
#   tests/headless/run_suites.sh test_move_landing_1822_1824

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
set scratch [test_scratch landing]
set tmp [file join $scratch tmp]
file mkdir $tmp
set ::env(TMPDIR) $tmp
catch { xschem fluid_trace stop }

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

set ::settings {}
proc fresh {} {
    set ::ciw {}
    xschem clear force
    foreach {v val} {cadence_compat 1 fluid_editing 1 orthogonal_wiring 1 autotrim_wires 1
        enable_stretch 1 unselect_partial_sel_wires 0 cadsnap 10 fluid_enforce_invariants 1
        label_ride 1 wire_exit_stub 1 autosave_backup 0} { uplevel #0 [list set $v $val] }
    foreach {v val} $::settings { uplevel #0 [list set $v $val] }
}
proc rnd4 {l} { set r {}; foreach v [lrange $l 0 3] { lappend r [expr {int(round($v))}] }; return $r }
proc segs {} {
    set s {}
    set nw [xschem get wires]
    for {set i 0} {$i < $nw} {incr i} { lappend s [rnd4 [xschem wire_coord $i]] }
    return [lsort $s]
}
proc sheet {} {
    set r [segs]
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} { lappend r [lrange [xschem instance_coord $i] 2 5] }
    return $r
}
# the segments of list l that are not on the sheet whole (each ten units of one on some wire along it)
proc lost {l} {
    set all [segs]
    set r {}
    foreach s $l {
        lassign $s x1 y1 x2 y2
        set n [expr {max(abs($x2 - $x1), abs($y2 - $y1)) / 10}]
        set dx [expr {($x2 - $x1) / $n}]; set dy [expr {($y2 - $y1) / $n}]
        for {set k 0} {$k < $n} {incr k} {
            set ax [expr {$x1 + $k * $dx}]; set ay [expr {$y1 + $k * $dy}]
            set hit 0
            foreach w $all {
                lassign $w a b c d
                if {$dy == 0 && $b == $y1 && $d == $y1 && min($a,$c) <= min($ax,$ax+$dx) && max($a,$c) >= max($ax,$ax+$dx)} { set hit 1 }
                if {$dx == 0 && $a == $x1 && $c == $x1 && min($b,$d) <= min($ay,$ay+$dy) && max($b,$d) >= max($ay,$ay+$dy)} { set hit 1 }
            }
            if {!$hit} { lappend r $s; break }
        }
    }
    return $r
}
proc diagonals {} {
    set r {}
    foreach s [segs] { lassign $s a b c d; if {$a != $c && $b != $d} { lappend r $s } }
    return $r
}
proc wire_at {x1 y1 x2 y2} {
    set nw [xschem get wires]
    for {set i 0} {$i < $nw} {incr i} {
        if {[rnd4 [xschem wire_coord $i]] eq [list $x1 $y1 $x2 $y2]} { return $i }
    }
    error "no wire $x1 $y1 $x2 $y2 in [segs]"
}
# the nets of the pins of the instances, in pin order; automatic names are said as ~1, ~2 ... in that order
proc nets {args} {
    xschem rebuild_connectivity 0
    set r {}
    foreach inst $args {
        foreach {p n} [lrange [xschem instance_nodemap $inst] 1 end] {
            if {[regexp {^#net[0-9]+$} $n]} {
                if {![info exists as($n)]} { set as($n) ~[expr {[array size as] + 1}] }
                set n $as($n)
            }
            lappend r $n
        }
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
proc fet {kind x y {rot 0} {flip 0}} {
    xschem instance sky130_fd_pr/${kind}_01v8 $x $y $rot $flip \
        "name=M1 W=1 L=0.15 nf=1 mult=1 model=${kind}_01v8 spiceprefix=X"
}
# args: the arguments of xschem move_objects, or {live x y x y ...} for live steps from (0,0)
proc mv {args} {
    if {[lindex $args 0] eq "live"} {
        xschem move_objects start 0 0 stretch kissing
        foreach {x y} [lrange $args 1 end] { xschem move_objects step $x $y }
        xschem move_objects end
    } else {
        xschem move_objects {*}$args stretch kissing
    }
}
# one move, with the check on and with it off: per run {moved, sheet, merges counted, nets, segments lost}
proc both {build pick insts keep args} {
    set r {}
    foreach e {1 0} {
        uplevel #0 $build
        set ::fluid_enforce_invariants $e
        uplevel #0 $pick
        set before [sheet]
        set n0 [nets {*}$insts]
        set ::fluid_last_move_dev_merges none
        mv {*}$args
        lappend r [list [expr {[sheet] ne $before}] [sheet] $::fluid_last_move_dev_merges [nets {*}$insts] [lost $keep] $n0]
    }
    set ::fluid_enforce_invariants 1
    return $r
}
# accepted: {moved, one sheet with the check on and off, merges counted, nets after, segments lost}
proc accepted {name build pick insts nets keep args} {
    set r [both $build $pick $insts $keep {*}$args]
    lassign [lindex $r 0] m1 s1 d1 n1 l1
    lassign [lindex $r 1] m0 s0 d0 n0 l0
    check $name [list $m1 [expr {$s1 eq $s0}] $d1 $d0 $n1 $l1] [list 1 1 0 0 $nets {}]
}
# refused: {moved, nets as they were, merges counted with the check on and off, moved and nets with it off}
proc refused {name build pick insts merges nets args} {
    set r [both $build $pick $insts {} {*}$args]
    lassign [lindex $r 0] m1 s1 d1 n1 l1 was
    lassign [lindex $r 1] m0 s0 d0 n0
    check $name [list $m1 [expr {$n1 eq $was}] $d1 $d0 $m0 $n0] [list 0 1 $merges $merges 1 $nets]
}

# ------------------------------------------------------------------------- fixtures
# 1822: an nfet with its drain on gnd, its source and bulk tied, and a gnd rail below
proc b_tied {} {
    fresh
    fet nfet 0 0
    lab 20 -100 gnd l1
    lab 200 100 gnd l2
    w {20 -100 20 -30} {20 0 60 0} {60 0 60 30} {20 30 60 30} {0 100 200 100}
}
# 1822: an nfet with its gate on a named rail, the other three pins tied
proc b_tied3 {} {
    fresh
    fet nfet 0 0
    lab -100 0 N l1
    lab 200 100 N l2
    w {-100 0 -20 0} {20 -30 60 -30} {60 -30 60 30} {20 0 60 0} {20 30 60 30} {0 100 200 100}
}
# 1823: the device's other pin is on B, its lower pin's wire is dragged along
proc b_bend {} {
    fresh
    res 100 100 2 1
    lab 140 -20 B l0
    w {100 70 100 -20} {100 -20 140 -20} {140 -20 140 130} {0 130 100 130}
}
# 1824: a capacitor, its top plate wired round to a rail, its bottom plate floating
proc b_cap {args} {
    fresh
    cap 0 0
    w {-100 100 200 100} {-100 -30 0 -30} {-100 -30 -100 100} {*}$args
}
# ...with a resistor on the rail's left end
proc b_res {args} { b_cap {*}$args; res -100 130 }
# 1824: a resistor with one pin on a rail that runs beside it
proc b_side {} {
    fresh
    cap 0 0
    w {100 -100 100 100} {0 -30 100 -30}
}
# 1824: an nfet, its source wired round to a rail, and its bulk floating
proc b_nfet {} {
    fresh
    fet nfet 0 0
    res 200 130
    w {20 30 100 30} {100 30 100 100} {0 100 200 100} {20 -100 20 -30}
}
proc b_pfet {} {
    fresh
    fet pfet 0 0
    res 200 -70
    w {20 -30 100 -30} {100 -100 100 -30} {0 -100 200 -100} {20 30 20 100}
}

# ============================================================================= F
group F {
    b_tied
    check "F1 the nfet: the drain is on gnd, source and bulk are on one automatic net, nothing else is" \
        [list [xschem instance_pin_coord M1 name S] [xschem instance_pin_coord M1 name B] [nets M1]] \
        {{{S} 20 30} {{B} 20 0} {gnd ~1 ~2 ~2}}
    b_tied3
    check "F2 drain, source and bulk on one automatic net, the gate on N" [nets M1] {~1 N ~1 ~1}
    b_bend
    check "F3 the resistor's pins: the upper one on B, the lower one floats at the end of the wire" \
        [list [rnd4 [concat [lrange [xschem instance_pin_coord R1 name P] 1 2] [lrange [xschem instance_pin_coord R1 name M] 1 2]]] [nets R1]] \
        {{100 130 100 70} {~1 B}}
    b_res
    check "F4 the rail has no name; the capacitor's top plate and the resistor are on it" [nets C1 R1] {~1 ~2 ~1 ~3}
    b_nfet
    check "F5 the nfet: source on the resistor's rail, drain, gate and bulk on nets of their own" [nets M1 R1] {~1 ~2 ~3 ~4 ~3 ~5}
    b_pfet
    check "F6 the pfet: the same, its source is on top" [nets M1 R1] {~1 ~2 ~3 ~4 ~3 ~5}
}

# ============================================================================= T
group T {
    accepted "T1 two tied pins landed on the net of the device's drain" b_tied {sel_i M1} M1 {gnd ~1 gnd gnd} {{0 100 200 100}} 0 70
    accepted "T2 only one of the two lands: the other is joined by their own wire" \
        {b_tied; w {200 100 200 200}} {sel_i M1} M1 {gnd ~1 gnd gnd} {{0 100 200 100}} 0 100
    accepted "T3 three tied pins landed on the gate's net" b_tied3 {sel_i M1} M1 {N N N N} {{0 100 200 100}} 0 70
    accepted "T4 the rail is dragged to the tied pins" b_tied {sel_w {0 100 200 100}} M1 {gnd ~1 gnd gnd} {} 0 -70
    accepted "T5 the rail is dragged to the wire that ties them" b_tied {sel_w {0 100 200 100}} M1 {gnd ~1 gnd gnd} {} 40 -70
    accepted "T6 the pins are tied by one wire between them" \
        {fresh; fet nfet 0 0; lab 20 -100 gnd l1; lab 200 100 gnd l2; w {20 -100 20 -30} {20 0 20 30} {0 100 200 100}} \
        {sel_i M1} M1 {gnd ~1 gnd gnd} {{0 100 200 100}} 0 70
    accepted "T7 two tied pairs, and a wire dragged onto both" \
        {fresh; fet nfet 0 0; w {20 -30 60 -30} {60 -30 60 30} {20 30 60 30} {-20 0 -20 60} {-20 60 100 60} {20 0 100 0} {100 0 100 60} {200 -10 200 60}} \
        {sel_w {200 -10 200 60}} M1 {~1 ~1 ~1 ~1} {} -140 0
    accepted "T8 in live steps" b_tied {sel_i M1} M1 {gnd ~1 gnd gnd} {{0 100 200 100}} live 0 30 20 60 0 70
    accepted "T9 flipped in the drag" b_tied {sel_i M1} M1 {gnd ~1 gnd gnd} {{0 100 200 100}} 0 70 0 1 -anchor 60 0
    accepted "T10 rotated by 180 in the drag, tied by one wire" \
        {fresh; fet nfet 0 0; lab 20 -100 gnd l1; lab 200 -200 gnd l2; w {20 -100 20 -30} {20 0 20 30} {-100 -200 200 -200}} \
        {sel_i M1} M1 {gnd ~1 gnd gnd} {{-100 -200 200 -200}} 0 -170 2 0 -anchor 0 0
    accepted "T11 a dangling wire on the tied net does not matter" \
        {b_tied; w {60 30 120 30}} {sel_i M1} M1 {gnd ~1 gnd gnd} {{0 100 200 100}} 0 70
}

# ============================================================================= U
group U {
    refused "U1 another device's pin on the tied net" \
        {b_tied; res 60 -30 0 0 R9} {sel_i M1} M1 2 {gnd ~1 gnd gnd} 0 70
    foreach {k net} {a foo b {#foo} c {#net77}} {
        refused "U2$k a tied net with a name: $net" \
            "b_tied; lab 60 0 [list $net] l9" {sel_i M1} M1 2 {gnd ~1 gnd gnd} 0 70
    }
    check "U3 a tied net with a bus name: the check off, the two are one net; on, the move is refused" \
        [lmap r [both {b_tied; lab 60 0 {X[1:0]} l9} {sel_i M1} M1 {} 0 70] { lindex $r 0 }] {0 1}
    refused "U4 a vectored instance, its pins tied: it is several devices" \
        {fresh; xschem instance sky130_fd_pr/nfet_01v8 0 0 0 0 {name=M1[1:0] W=1 L=0.15 nf=1 mult=1 model=nfet_01v8 spiceprefix=X}
         lab 20 -100 gnd l1; lab 200 100 gnd l2; w {20 -100 20 -30} {20 0 60 0} {60 0 60 30} {20 30 60 30} {0 100 200 100}} \
        {sel_i {M1[1:0]}} {{M1[1:0]}} 2 {gnd ~1 gnd gnd} 0 70
    accepted "U5 (control, as before) a vectored instance whose pin is alone on its net" \
        {fresh; xschem instance devices/capa 0 0 0 0 {name=C1[1:0] m=1 value=1p}; lab -100 100 gnd l1
         w {-100 100 200 100} {-100 -30 0 -30} {-100 -30 -100 100}} \
        {sel_i {C1[1:0]}} {{C1[1:0]}} {gnd gnd} {{-100 100 200 100}} 0 70
    refused "U6 a wire the router stretches over the tied pins of a device that stays" \
        {fresh; res 0 30; lab -100 0 N l1; fet nfet 60 0; lab 80 -100 N l2
         w {-100 0 0 0} {80 -100 80 -30} {80 0 120 0} {120 0 120 30} {80 30 120 30}} \
        {sel_i R1} M1 5 {N N N N} 150 0
}

# ============================================================================= S
group S {
    set pick {sel_i R1; also_w {0 130 100 130}}
    accepted "S1 the dragged wire lands across the end of the riser and stays there" b_bend $pick R1 {B B} {{120 130 220 130} {140 -20 140 130}} 120 0
    check "S2 ...joined at the riser's end, and nothing is diagonal" [list [segs] [diagonals]] \
        {{{120 130 140 130} {140 -20 140 130} {140 -20 220 -20} {140 130 220 130} {220 -20 220 70}} {}}
    accepted "S3 its end on the riser's middle" \
        {fresh; res 100 100 2 1; lab 140 -20 B l0; w {100 70 100 -20} {100 -20 140 -20} {140 -20 140 200} {0 130 100 130}} \
        $pick R1 {B B} {{140 130 240 130} {140 -20 140 200}} 140 0
    accepted "S4 in live steps" b_bend $pick R1 {B B} {{120 130 220 130} {140 -20 140 130}} live 40 0 130 10 120 0
    accepted "S5 a wire of two pieces, both selected; the one at the pin touches nothing itself" \
        {fresh; res 100 100 2 1; lab 140 -20 B l0; w {100 70 100 -20} {100 -20 140 -20} {140 -20 140 130} {0 130 60 130} {60 130 100 130} {60 130 60 180}} \
        {sel_i R1; also_w {0 130 60 130} {60 130 100 130}} R1 {B B} {{120 130 220 130} {140 -20 140 130}} 120 0
    accepted "S6 a wire between two dragged devices, not selected" \
        {fresh; res 100 100 2 1; res 0 100 2 1 R2; lab 140 -20 B l0; w {100 70 100 -20} {140 -20 140 130} {0 130 100 130}} \
        {sel_i R1 R2} {R1 R2} {B ~1 B ~2} {{120 130 220 130} {140 -20 140 130}} 120 0
    refused "S6b ...onto the net of a pin of one of them: that wire's net is a real one" \
        {fresh; res 100 100 2 1; res 0 100 2 1 R2; lab 140 -20 B l0; w {100 70 100 -20} {100 -20 140 -20} {140 -20 140 130} {0 130 100 130}} \
        {sel_i R1 R2} R1 1 {B B} 120 0
    foreach {k set} {a {wire_exit_stub 0} b {autotrim_wires 0}} {
        set ::settings $set
        accepted "S7$k the same as S1 with $set" b_bend $pick R1 {B B} {{120 130 220 130} {140 -20 140 130}} 120 0
        set ::settings {}
    }
    # a wire put on the pin of a device that stays, in its middle: without autotrim it is not split there
    set ::settings {autotrim_wires 0}
    accepted "S8 a dragged wire over a pin, autotrim off: it stays on the pin" \
        {fresh; res 100 100 2 1; cap 160 100 0 0 C9; w {100 70 100 -20} {0 130 100 130} {0 130 0 180}} \
        $pick {R1 C9} {~1 ~2 ~3 ~1} {{120 130 220 130}} 120 0
    set ::settings {}
    accepted "S9 a wire put on a net that the device is not on stays too" \
        {fresh; res 100 100 2 1; lab 140 -20 B l0; w {100 70 100 -20} {140 -20 140 130} {0 130 100 130}} \
        $pick R1 {B ~1} {{120 130 220 130} {140 -20 140 130}} 120 0
    # controls: the exit stub is there where the user's move made no connection
    b_bend; sel_i R1; also_w {0 130 100 130}; also_w {140 -20 140 130}; mv 120 0
    check "S10 (control) dragged together, the wire and the riser meet on no net they were not on: no landing" [nets R1] {~1 B}
    fresh; res 100 100 2 1; res 400 400 0 0 R9; w {100 70 100 -20} {0 130 100 130} {0 130 0 180}
    sel_i R1; also_w {0 130 100 130}; mv 120 0
    check "S11 (control) nothing touched: the wire is bent one grid out, as before" \
        [list [lost {{220 130 220 140} {120 140 220 140}}] [nets R1]] {{} {~1 ~2}}
    fresh; res 100 100 2 1; w {100 70 100 -20} {0 130 100 130} {0 130 0 180} {0 180 120 180} {120 130 120 180}
    sel_i R1; also_w {0 130 100 130}; mv 120 0
    check "S13 (control) put on its own net: bent as before" [list [lost {{220 130 220 140} {120 140 220 140}}] [nets R1]] {{} {~1 ~2}}
    fresh; res 100 100 2 1; w {100 70 100 -20} {0 130 100 130} {0 130 0 180} {120 130 120 60}
    sel_i R1; also_w {0 130 100 130}; mv 120 0
    check "S12 put on a wire that has no pin: that is a net it was not on, so it stays" [list [lost {{120 130 220 130} {120 60 120 130}}] [diagonals]] {{} {}}
}

# ============================================================================= R
group R {
    foreach {k b} {a b_res b b_cap} {
        accepted "R1$k mid-rail, straight down ($b)"  $b {sel_i C1} C1 {~1 ~1} {{-100 100 200 100}} 0 70
        accepted "R2$k mid-rail, on a diagonal ($b)"  $b {sel_i C1} C1 {~1 ~1} {{-100 100 200 100}} 50 70
        accepted "R3$k the rail's end ($b)"           $b {sel_i C1} C1 {~1 ~1} {{-100 100 200 100}} 200 70
        accepted "R4$k a corner that turns down ($b)" "$b {200 100 200 200}" {sel_i C1} C1 {~1 ~1} {{-100 100 200 100} {200 100 200 200}} 200 70
        accepted "R5$k a corner that turns up ($b)"   "$b {200 100 200 60}" {sel_i C1} C1 {~1 ~1} {{-100 100 200 100}} 200 70
        accepted "R6$k a tap soldered to mid-rail ($b)" "$b {60 100 60 160}" {sel_i C1} C1 {~1 ~1} {{-100 100 200 100} {60 100 60 160}} 60 70
        accepted "R7$k in live steps ($b)"            $b {sel_i C1} C1 {~1 ~1} {{-100 100 200 100}} live 0 20 10 60 0 70
        accepted "R8$k flipped ($b)"                  $b {sel_i C1} C1 {~1 ~1} {{-100 100 200 100}} 0 70 0 1 -anchor 0 0
        accepted "R9$k rotated by 180 ($b)"           $b {sel_i C1} C1 {~1 ~1} {{-100 100 200 100}} 0 130 2 0 -anchor 0 0
        accepted "R10$k rotated by 90 in place ($b)"  $b {sel_i C1} C1 {~1 ~1} {{-100 100 200 100}} 120 100 1 0 local
        accepted "R11$k the pin has a wire, selected too ($b)" "$b {0 30 0 60}" {sel_i C1; also_w {0 30 0 60}} C1 {~1 ~1} {{-100 100 200 100}} 0 40
        accepted "R12$k the rail dragged to the pin ($b)" $b {sel_w {-100 100 200 100}} C1 {~1 ~1} {{0 30 200 30}} 0 -70
        accepted "R13$k past the rail and back, in live steps ($b)" $b {sel_i C1} C1 {~1 ~1} {{-100 100 200 100}} live 0 140 0 70
    }
    b_res; sel_i C1; mv 0 70
    set one [segs]
    b_res; sel_i C1; mv live 0 10 0 40 0 70
    check "R14 one shot and live steps end on one sheet, with no jog in the rail" [list [expr {$one eq [segs]}] $one] \
        {1 {{-100 100 0 100} {-100 30 -100 100} {-100 30 0 30} {0 100 200 100} {0 30 0 40}}}
    foreach {k s} {a {wire_exit_stub 0} b {autotrim_wires 0}} {
        set ::settings $s
        accepted "R15$k the same as R1a with $s" b_res {sel_i C1} C1 {~1 ~1} {{-100 100 200 100}} 0 70
        accepted "R16$k the same as R3b with $s" b_cap {sel_i C1} C1 {~1 ~1} {{-100 100 200 100}} 200 70
        set ::settings {}
    }
    accepted "R17 both plates on the riser of the top one" b_res {sel_i C1} C1 {~1 ~1} {} -100 20
    accepted "R18 a rail beside the device: the floating plate is put on it, moved sideways" b_side {sel_i C1} C1 {~1 ~1} {{100 -100 100 100}} 100 0
    accepted "R19 nfet: the bulk lands on its source's rail" b_nfet {sel_i M1} M1 {~1 ~2 ~3 ~3} {{0 100 200 100}} 0 100
    accepted "R20 nfet: the rail is dragged to the bulk" b_nfet {sel_w {0 100 100 100} {100 100 200 100}} M1 {~1 ~2 ~3 ~3} {{0 0 200 0}} 0 -100
    accepted "R21 pfet: the bulk lands on its source's rail" b_pfet {sel_i M1} M1 {~1 ~2 ~3 ~3} {{0 -100 200 -100}} 0 -100
    accepted "R22 tied pins on an unnamed rail" \
        {fresh; fet nfet 0 0; res 200 130; w {20 -100 20 -30} {20 -100 200 -100} {200 -100 200 100} {20 0 60 0} {60 0 60 30} {20 30 60 30} {0 100 200 100}} \
        {sel_i M1} M1 {~1 ~2 ~1 ~1} {{0 100 200 100}} 0 70
    accepted "R23 two devices at once, on one rail" \
        {b_res; cap 100 0 0 0 C2; w {100 -30 200 -30} {200 -30 200 100}} {sel_i C1 C2} {C1 C2} {~1 ~1 ~1 ~1} {{-100 100 200 100}} 0 70
    accepted "R24 two devices at once, on a rail each" \
        {b_res; cap 400 0 0 0 C2; w {300 100 600 100} {300 -30 400 -30} {300 -30 300 100}; res 300 130 0 0 R2; lab 600 100 N l1} \
        {sel_i C1 C2} {C1 C2} {~1 ~1 N N} {{-100 100 200 100} {300 100 600 100}} 0 70
    accepted "R25 two floating pins landed together on a rail with a resistor" \
        {fresh; cap 0 0; res 100 130; w {100 -100 100 100}} {sel_i C1} {C1 R1} {~1 ~1 ~1 ~2} {{100 -100 100 100}} 100 0
    accepted "R26 a rail with its label, dragged onto two floating pins" \
        {fresh; cap 0 0; lab -100 -140 N l1; w {-100 -140 -100 100}} {sel_w {-100 -140 -100 100}} C1 {N N} {{0 -140 0 100}} 100 0
    # the first way of laying the wires is right here, the second one runs over another pin: the first is taken
    accepted "R30 a landing that only the first attempt lays without a short" \
        {fresh; res 10 30 3 1; fet pfet 140 100 0 1
         w {0 -80 120 -80} {-20 30 -20 90} {-20 90 40 90} {40 30 40 90} {40 -80 40 30} {120 70 140 70} {120 -80 120 100}} \
        {sel_i M1} {R1 M1} {~1 ~1 ~1 ~2 ~1 ~1} {{0 -80 40 -80} {40 -80 40 30}} -80 -150
    # the pass that deletes a tail, not the one that moves the rail, took the pin off here
    accepted "R31 a rail that the tail pass cut" \
        {fresh; res 0 50; cap 100 -60 0 0 C2; w {20 -70 100 -70} {0 80 50 80} {50 -70 50 80} {100 -30 100 0}} \
        {sel_i R1} {R1 C2} {~1 ~1 ~2 ~3} {{20 -70 100 -70} {50 -70 50 80}} 60 -90
    accepted "R32 tied pins on the unnamed rail of the gate: a wire that only ties them leads nowhere" \
        {fresh; fet pfet -30 0 0 0; lab 140 -10 N l1
         w {190 -160 190 100} {0 -10 140 -10} {-50 0 -50 100} {-50 100 190 100} {-10 0 50 0} {50 -30 50 0} {-10 -30 50 -30}} \
        {sel_i M1} M1 {~1 ~2 ~2 ~2} {{-50 100 190 100} {190 -160 190 100}} 190 130
    # with a name on the rail it always was so
    accepted "R27 (control) the same as R1a, the rail has a label" {b_res; lab 200 100 gnd l1} {sel_i C1} C1 {gnd gnd} {{-100 100 200 100}} 0 70
    # a rail that the device has no other pin on
    accepted "R28 (control) a floating pin on an unnamed rail with another device on it" \
        {fresh; cap 0 0; res -100 130; w {-100 100 200 100}} {sel_i C1} {C1 R1} {~1 ~2 ~2 ~3} {{-100 100 200 100}} 0 70
    accepted "R29 (control) the same, the other pin of the device is wired elsewhere" \
        {fresh; cap 0 0; res -100 130; lab -200 -30 N l1; w {-100 100 200 100} {-200 -30 0 -30}} {sel_i C1} {C1 R1} {N ~1 ~1 ~2} {{-100 100 200 100}} 0 70
}

# ============================================================================= D
group D {
    # issue 0105's sheet, its rail without a name: both pins of R18 land on the run that fed one of them.
    # They are two nets, so the jog is made as before.
    set build {
        fresh
        inst devices/capa    -320 -190 0 0 C12 m=1 value=40u
        inst devices/res      -40    0 3 1 R18 m=1 value=200
        inst devices/ammeter -360  140 3 0 v8
        inst devices/opin    -270  140 0 0 p5 lab=OUT
        w {-550 140 -550 160} {-550 120 -550 140} {-330 140 -270 140} {-550 140 -400 140} \
          {-400 140 -390 140} {-400 -40 -400 140} {-320 -300 -320 -220} {-420 -300 -320 -300} \
          {-320 -160 -320 -150} {-320 -150 -80 -150} {-400 -40 0 -40} {-80 -150 -80 0} \
          {0 -40 0 0} {-80 0 -70 0} {-10 0 0 0}
    }
    accepted "D1 two real unnamed nets: the rail is still jogged around the pin" $build {sel_i R18} {R18 C12 v8} {~1 ~2 ~3 ~1 ~2 OUT} {} -90 -40
    check "D2 ...so it is not the straight run it was" [expr {[lost {{-400 -40 -80 -40}}] ne {}}] 1
    accepted "D3 a leg that the router stretches over a floating pin is still taken off it" \
        {fresh; cap 0 0; res 0 -130; w {0 -30 0 -100}} {sel_i C1} {C1 R1} {~1 ~2 ~3 ~1} {} 0 -170
    accepted "D4 ...of a device that stays" \
        {fresh; res 0 30; cap 50 30; res -100 30 0 0 R2; w {-100 0 0 0} {50 60 -100 60} {-100 60 -140 60} {-140 60 -140 0} {-140 0 -100 0}} \
        {sel_i R1} {C1 R1 R2} {~1 ~2 ~2 ~2 ~2 ~2} {} 100 0
    accepted "D6 a pin with a wire that leads somewhere has a net drawn on it: kept apart as before" \
        {b_res {0 30 0 60}} {sel_i C1} C1 {~1 ~2} {} 0 70
    refused "D5 an automatic net with another device's pin on it" \
        {b_res; res 60 -30 0 0 R8; w {0 30 60 30} {60 30 60 0}} {sel_i C1} C1 1 {~1 ~1} 100 70
}

# ============================================================================= V
group V {
    b_res; sel_i C1
    set s0 [sheet]
    mv 0 70
    set s1 [sheet]
    set sel {}
    foreach o [xschem selection] { lappend sel [lrange $o 0 1] }
    check "V1 after a landing the device is there, and only it is selected" \
        [list [lrange [xschem instance_coord C1] 2 3] $sel] {{0 70} {{instance 0}}}
    set v {}
    foreach n {violations dev_merges} { lappend v [set ::fluid_last_move_$n] }
    check "V2 no violation, no merge" $v {0 0}
    xschem undo
    set u [sheet]
    xschem redo
    check "V3 one undo takes the landing back, redo makes it again" \
        [list [expr {$u eq $s0}] [expr {[sheet] eq $s1}] [expr {$s0 ne $s1}]] {1 1 1}
    mv 10 -20
    check "V4 the next drag keeps both plates on the rail's net" [list [nets C1 R1] $::fluid_last_move_dev_merges] {{~1 ~1 ~1 ~2} 0}
    b_bend; sel_i R1; also_w {0 130 100 130}; mv 120 0
    set sel {}
    foreach o [xschem selection] { lappend sel [lindex $o 0] }
    check "V5 after 1823's move the device and the pieces of its wire are selected, nothing else" [lsort -unique $sel] {instance wire}
}

# ============================================================================= G
group G {
    if {!$have_tk} {
        puts "skip: G1-G2 need a display (the drag, and the CIW line)"
    } else {
        set WIN .drw
        catch { set w0 [xschem get current_win_path]; if {$w0 ne {}} { set WIN $w0 } }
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
        b_res; xschem zoom_full; update
        g_drag 0 0 0 70 14
        check "G1 a real drag onto the unnamed rail: both plates on its net, the rail is there, nothing is said" \
            [list [lrange [xschem instance_coord C1] 2 3] [nets C1] [lost {{-100 100 200 100}}] [ciw_said]] {{0 70} {~1 ~1} {} {}}
        b_tied; xschem zoom_full; update
        g_drag 0 0 0 70 14
        check "G2 the same with two tied pins" [list [lrange [xschem instance_coord M1] 2 3] [nets M1] [ciw_said]] {{0 70} {gnd ~1 gnd gnd} {}}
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
