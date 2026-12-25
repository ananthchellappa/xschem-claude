# issues 1831 and 1827 -- a label rides onto another net's wire, and does not ride a wire that is turned
# (doc/claude/issues/1831-*.md, 1827-*.md; ride_net_is() and label_ride_lost() in src/move.c).
#
# A label that rides finds its wire again at the end of the move by the wire's id, or by any wire of the
# right direction through the place where it goes. Neither says that the wire is of the label's net. Drag
# a device sideways until the far end of its labelled wire would be on another net's wire, and the label
# named that net, with nothing said. A label now rides only to copper of the net it was on; when its wire
# is gone and it would be left off that net, it goes to the nearest copper of it.
#
# Bands:
#   F  the fixtures are what the rows take them to be
#   N  a label stays on its net: a device dragged under another net's wire, on all four sides; live, without
#      kissing, without fluid editing; a dragged wire that the junction placement put elsewhere; a held wire
#   L  a label whose wire is gone goes to its net
#   T  a wire that is turned or flipped takes its labels (issue 1827)
#   C  as before: the rides that were right. C2, C3, C7: a wire picked whole and moved off the pin (or the
#      tap) it ends on. By the line that takes the wires along and adds none the pin would be left with no
#      net, and that move is refused (issue 2355: rows C2r, C3r, C7.1r, C7.2r); the ride is held by the move
#      that leaves the wires, and for C2 and C3 by the plain drag's line too
#   U  undo
#
#   tests/headless/run_suites.sh --nogui test_label_ride_net_1831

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
set scratch [test_scratch ridenet]
set tmp [file join $scratch tmp]
file mkdir $tmp
set ::env(TMPDIR) $tmp
# a trace the launching shell asked for: this suite needs none
catch { xschem fluid_trace stop }

set defs [file join $scratch library.defs]
set ch [open $defs w]
puts $ch "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $ch "DEFINE sky130_fd_pr [file join $repo sky130A xschem_libs sky130_fd_pr]"
close $ch
set ::XSCHEM_LIBRARY_DEFS $defs
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
proc ciw_echo {line {tag {}}} {}
if {$have_tk} { proc tk_messageBox {args} { return ok } }

proc fresh {{fluid 1}} {
    xschem clear force
    foreach {v val} {cadence_compat 1 fluid_editing 1 orthogonal_wiring 1 autotrim_wires 1
        enable_stretch 1 unselect_partial_sel_wires 0 cadsnap 10 fluid_enforce_invariants 1
        label_ride 1 wire_exit_stub 1 autosave_backup 0} { uplevel #0 [list set $v $val] }
    set ::fluid_editing $fluid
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
proc at {name {n 2}} {
    set c [lsearch -inline -index 0 [insts] $name]
    return [lrange $c 2 [expr {$n + 1}]]
}
proc insts {} {
    set r {}
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        set c [xschem instance_coord $i]
        lappend r [list [lindex $c 0] [lindex $c 1] [expr {int(round([lindex $c 2]))}] [expr {int(round([lindex $c 3]))}] \
            [lindex $c 4] [lindex $c 5]]
    }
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
proc on_wire {x y} {
    foreach s [segs] {
        lassign $s a b c d
        if {($c-$a)*($y-$b) == ($d-$b)*($x-$a) && $x >= min($a,$c) && $x <= max($a,$c) && $y >= min($b,$d) && $y <= max($b,$d)} { return 1 }
    }
    return 0
}
# the net of a pin; an automatic name is said as ~
proc net {inst pin} {
    xschem resolved_net 0
    set n [dict get [lrange [xschem instance_nodemap $inst] 1 end] $pin]
    return [expr {[regexp {^#net[0-9]+$} $n] ? "~" : $n}]
}
proc sel {args} {
    xschem unselect_all
    foreach s $args {
        if {[llength $s] == 1} { xschem select instance $s } else { xschem select wire [wire_at {*}$s] }
    }
}
proc w {args} { foreach s $args { xschem wire {*}$s }; xschem unselect_all }
proc inst {sym x y rot flip name args} { xschem instance $sym $x $y $rot $flip "name=$name $args" }
proc res {x y {rot 0} {flip 0} {name R1}} { inst devices/res $x $y $rot $flip $name m=1 value=1k }
proc cap {x y {rot 0} {flip 0} {name C1}} { inst devices/capa $x $y $rot $flip $name m=1 value=1p }
proc lab {x y net name} { inst devices/lab_pin $x $y 0 0 $name lab=$net }
proc fet {x y rot flip name} {
    xschem instance sky130_fd_pr/nfet_01v8 $x $y $rot $flip "name=$name W=1 L=0.15 nf=1 mult=1 model=nfet_01v8 spiceprefix=X"
}
# the arguments of xschem move_objects, {live x y x y ...} for live steps, {nokiss ...} for one without kissing,
# {nowires ...} for the move that leaves the wires where they are (the Edit menu's "Move objects")
proc lmnc {} { expr {[info exists ::fluid_last_move_net_change] ? $::fluid_last_move_net_change : {none}} }
proc mv {args} {
    if {[lindex $args 0] eq "live"} {
        xschem move_objects start 0 0 stretch kissing
        foreach {x y} [lrange $args 1 end] { xschem move_objects step $x $y }
        xschem move_objects end
    } elseif {[lindex $args 0] eq "nokiss"} {
        xschem move_objects {*}[lrange $args 1 end] stretch
    } elseif {[lindex $args 0] eq "nowires"} {
        xschem move_objects {*}[lrange $args 1 end]
    } else {
        xschem move_objects {*}$args stretch kissing
    }
}

# ------------------------------------------------------------------------- fixtures
# R1 with a labelled wire up from its pin; beside it R2 with a wire that the far end would come to
proc b_side {{fluid 1}} {
    fresh $fluid
    res 0 0; res 40 -190 0 0 R2
    lab 0 -100 gnd l1
    w {0 -30 0 -100} {40 -160 40 -60}
}
# the same turned by 90 degrees k times: the point (x,y), and the sheet
proc turn {k x y} { for {set i 0} {$i < $k} {incr i} { lassign [list [expr {-$y}] $x] x y }; return [list $x $y] }
proc seg {k a b c d} {
    lassign [concat [turn $k $a $b] [turn $k $c $d]] a b c d
    if {$a > $c || ($a == $c && $b > $d)} { lassign [list $c $d $a $b] a b c d }
    return [list $a $b $c $d]
}
proc b_turned {k} {
    fresh
    res {*}[turn $k 0 0] $k; res {*}[turn $k 40 -190] $k 0 R2
    lab {*}[turn $k 0 -100] gnd l1
    w [seg $k 0 -30 0 -100] [seg $k 40 -160 40 -60]
}
# the sheets of the issue
proc b_1831a {} {
    fresh
    res -40 80; cap -40 30 3 0 C2; fet 110 -30 0 0 M3
    lab -40 70 N l1
    w {-60 -80 -60 100} {-40 50 -40 70} {-60 110 -40 110} {-60 100 -60 110} {-70 30 -60 30} {-60 30 -10 30} \
      {130 -60 130 -50} {-60 -50 130 -50} {90 -60 90 -30} {90 0 130 0} {90 -30 90 0}
}
proc b_1831b {} {
    fresh
    res 160 -10 3 0
    lab 170 -10 gnd l1
    w {150 0 150 160} {130 -10 170 -10} {190 -10 190 40} {150 40 190 40}
}
# a corner that the user drags, its label on the joint; R2 with a wire where the dragged wire would be
proc b_corner {} {
    fresh
    res -20 20 0 0 R2; cap -150 60 2 0
    lab -100 -10 N l1
    w {-100 -100 -100 30} {-150 -10 -100 -10} {-150 -10 -150 30} {-20 50 20 50}
}
# a wire across a capacitor with a label on its middle, and R2's wire where it is dragged to
proc b_held {} {
    fresh
    cap 70 -20; res -20 -130 3 0 R2
    lab 70 -20 N l1; lab 70 -50 N l2
    w {-50 -170 -50 -130} {70 -80 70 -50} {70 -50 70 10}
}
# a rail of two pieces with a tap to R1; the label is on the short piece's free end
proc b_rail {} {
    fresh
    res -10 -40
    lab 40 -80 gnd l1
    w {40 -80 40 -70} {40 -70 40 140} {-10 -70 40 -70}
}
set rail {sel {40 -80 40 -70} {40 -70 40 140}}
# where (x,y) goes: flipped, turned rot times about (x0,y0), moved by (dx,dy)
proc image {x y dx dy rot flip x0 y0} {
    if {$flip} { set x [expr {2*$x0 - $x}] }
    for {set i 0} {$i < $rot} {incr i} { lassign [list [expr {$x0 - $y + $y0}] [expr {$y0 + $x - $x0}]] x y }
    return [list [expr {$x + $dx}] [expr {$y + $dy}]]
}

# ============================================================================= F
group F {
    b_side
    check "F1 R1 is on gnd, R2 is on a net of its own" [list [net R1 P] [net R2 M]] {gnd ~}
    b_turned 1
    check "F2 the same, turned" [list [net R1 P] [net R2 M]] {gnd ~}
    b_1831a
    check "F3 the first sheet of the issue" [list [net R1 P] [net R1 M]] {N ~}
    b_1831b
    check "F4 the second sheet of the issue" [list [net R1 P] [net R1 M]] {gnd ~}
    b_corner
    check "F5 the corner's label names C1, not R2" [list [net C1 m] [net C1 p] [net R2 M]] {N ~ ~}
    b_held
    check "F6 the label on the middle names the capacitor, and R2 is on a net of its own" \
        [list [net C1 p] [net C1 m] [net R2 P]] {N N ~}
}

# ============================================================================= N
group N {
    b_side; sel R1; mv 40 0
    check "N1 R1 dragged under R2's wire: R1 is on gnd, R2 is not" [list [net R1 P] [net R2 M]] {gnd ~}
    b_side; sel R1; mv live 20 0 40 0
    check "N2 in live steps" [list [net R1 P] [net R2 M]] {gnd ~}
    b_side; sel R1; mv live 40 0 80 0 40 0
    check "N3 in live steps, past it and back" [list [net R1 P] [net R2 M]] {gnd ~}
    b_side; sel R1; mv nokiss 40 0
    check "N4 without kissing" [list [net R1 P] [net R2 M]] {gnd ~}
    b_side; set ::autotrim_wires 0; w {40 -60 90 -60} {90 -60 90 -20} {60 -20 90 -20} {60 -100 60 -70}
    sel R1; mv live 60 20 40 0
    check "N11 in live steps, the first of which joins the two nets" [list [net R1 P] [net R2 M]] {gnd ~}
    fresh; res -60 20 0 0 R2; lab -70 -150 N l1; lab -120 -150 N l3
    w {-120 -150 -70 -150} {-70 -150 -50 -150} {-70 -150 -70 -90} {-90 50 -60 50} {-60 50 -60 90}
    sel {-90 50 -60 50} l1 l3; mv live 0 -100 0 -200
    check "N12 a label that is dragged with others: it does not go back to another net's wire that came to its old place" \
        [list [on_wire -70 -150] [at l1]] {1 {-70 -350}}
    b_side 0; sel R1; mv 40 0
    check "N5 without fluid editing" [list [net R1 P] [net R2 M]] {gnd ~}
    foreach k {1 2 3} {
        b_turned $k; sel R1; mv {*}[turn $k 40 0]
        check "N6.$k the sheet turned $k times" [list [net R1 P] [net R2 M]] {gnd ~}
    }
    foreach how {{-190 40} {live -90 20 -190 40}} n {one live} {
        b_1831a; sel R1 M3 {90 -60 90 -30}; mv {*}$how
        check "N7.$n the first sheet of the issue: R1's pin has the name, its other pin has not" \
            [list [net R1 P] [net R1 M]] {N ~}
    }
    foreach how {{40 -30} {live 20 -20 40 -30}} n {one live} {
        b_1831b; sel R1 {150 0 150 40}; mv {*}$how
        check "N8.$n the second sheet of the issue" [list [net R1 P] [net R1 M]] {gnd ~}
    }
    b_corner; sel {-150 -10 -100 -10}; mv 120 60
    check "N9 a corner that the junction placement kept on its line: the label is on it, not where the drag went" \
        [list [net C1 m] [net R2 M] [at l1]] {N ~ {-100 -10}}
    b_held; set ::autotrim_wires 0; sel {70 -50 70 10}; mv -120 -130
    check "N10 a wire that was held where it is keeps its label" [list [net C1 p] [net R2 P] [at l1]] {N ~ {70 -20}}
}

# ============================================================================= L
group L {
    # the wire the label is on shrinks to nothing: the user's rail is dragged onto its far end
    fresh; res 200 0; lab 60 90 N l1; w {40 90 90 90} {90 40 90 150}
    sel {90 40 90 90} {90 90 90 150}; mv -50 0
    check "L1 a label on a wire that is gone goes to its net: the rail that came to the wire's end" \
        [list [segs] [at l1]] {{{40 40 40 150}} {40 90}}
    fresh; res 200 0; lab -100 150 N l1; w {-120 150 -70 150} {-70 150 -70 290}
    sel {-70 150 -70 290}; mv live -20 0 -50 10
    check "L2 the same at a corner, in live steps: it goes where it is nearest to its own place on the wire" \
        [list [segs] [at l1]] {{{-120 150 -120 300}} {-120 160}}
    fresh; res 0 0; cap -30 -50 3 0; lab 30 -90 N l1; lab 40 -90 N l2
    w {30 -110 30 -90} {30 -90 50 -90}
    sel {30 -110 30 -90}; mv 20 60
    check "L3 two labels on a wire that is gone" [list [on_wire {*}[at l1]] [on_wire {*}[at l2]]] {1 1}
    fresh; res 200 0; lab 60 90 N l1; w {40 90 90 90} {90 40 90 150} {90 150 200 150}
    sel {90 40 90 90} {90 90 90 150}; mv -50 0
    check "L5 of several wires of its net it goes to the nearest place" [at l1] {40 90}
    fresh; res 0 0; res 0 -130 0 0 R2; lab 0 -60 N l1; w {0 -30 0 -100}
    sel R1; mv 0 -70
    check "L6 the device is dragged onto the pin at the wire's other end: no wire is left, the label is on the pins" \
        [list [segs] [at l1] [net R1 P] [net R2 M]] {{} {0 -100} N N}
    # the first sheet of band T, without the turn: nothing to repair
    b_rail; sel R1; mv 0 20
    check "L4 (control) a label whose wire is there is not moved" [at l1] {40 -80}
}

# ============================================================================= T
group T {
    b_rail; uplevel #0 $rail; mv -20 0 2 1 -anchor -60 -60
    check "T1 the sheet of issue 1827: turned and flipped, the label is on the rail's end, turned and flipped too" \
        [list [at l1 4] [net R1 P]] {{20 -40 2 1} gnd}
    set bad {}; set n 0
    foreach rot {0 1 2 3} { foreach flip {0 1} { foreach lab2 {0 1} { foreach fluid {1 0} {
        if {!$rot && !$flip} continue
        incr n
        b_rail; set ::fluid_editing $fluid
        if {$lab2} { lab 40 100 gnd l2; xschem unselect_all }
        uplevel #0 $rail; mv -20 30 $rot $flip -anchor -60 -60
        set want [concat [image 40 -80 -20 30 $rot $flip -60 -60] $rot $flip]
        if {[at l1 4] ne $want || [net R1 P] ne "gnd"} { lappend bad [list l1 $rot $flip $lab2 $fluid [at l1 4] $want [net R1 P]] }
        if {$lab2 && [at l2] ne [image 40 100 -20 30 $rot $flip -60 -60]} { lappend bad [list l2 $rot $flip $fluid [at l2]] }
    } } } }
    check "T2 every turn and flip of it, with fluid editing and without" [list $n $bad] {28 {}}
    # the wire's id goes in a merge with a link, and another link lies over the label's old place
    # (C1's pin, which the link of this move joins to the label's wires, is on the label's net from
    # the start, by the label l2 on it: the route joins no two nets, and the move is made with the
    # refusal of issue 2352 on. With that pin on a net of its own, and a third capacitor's pin under
    # the other link, the same move is refused: row J1 of
    # test_a_drag_never_changes_the_nets_unsaid_2352.tcl.)
    fresh; cap -100 160 1 0; cap -40 -10 3 0 C2; lab -70 20 N l1; lab -130 160 N l2
    w {-140 160 -130 160} {-70 -10 -70 20} {-70 -30 -70 -10} {-80 160 -70 160}
    set n0 [list [net C1 p] [net C1 m] [net C2 p] [net C2 m]]
    sel {-140 160 -130 160} {-70 -10 -70 20} {-70 -30 -70 -10}; mv -60 140 2 1 -anchor -20 -10
    check "T4 turned, and a link lies over the label's old place: the label goes with its wire; every pin is on the net it had and the wire the label was on is one wire with a link" \
        [list [on_wire -70 20] [at l1 4] [expr {[list [net C1 p] [net C1 m] [net C2 p] [net C2 m]] eq $n0}] $n0 $::fluid_enforce_invariants [expr {{-130 -40 -130 130} in [segs]}]] \
        [list 1 [concat [image -70 20 -60 140 2 1 -20 -10] 2 1] 1 {~ N N ~} 1 1]
    # a turned wire that is dragged onto another one: the trim keeps one of the two
    set bad {}; set n 0
    foreach rot {1 2 3} { foreach flip {0 1} {
        incr n
        fresh; res 300 0; lab 0 -60 N l1
        w [concat [image 0 0 100 0 $rot $flip 0 0] [image 0 -60 100 0 $rot $flip 0 0]] {0 0 0 -60}
        sel {0 -60 0 0}; mv 100 0 $rot $flip -anchor 0 0
        if {[at l1] ne [image 0 -60 100 0 $rot $flip 0 0] || [llength [segs]] != 1} { lappend bad [list $rot $flip [at l1] [segs]] }
    } }
    check "T3 turned onto another wire, which it merges with" [list $n $bad] {6 {}}
}

# ============================================================================= C
group C {
    b_side; sel {0 -100 0 -30}; mv 40 0
    check "C1 the labelled wire dragged onto R2's: the user joins the nets, and the label goes with its wire" \
        [list [at l1] [net R1 P] [net R2 M]] {{40 -100} gnd gnd}
    # A wire picked whole and moved off the pin it ends on by the line that takes the wires along and adds
    # none (`mv nokiss`): the pin would be left with no net, and since issue 2355 that move is refused, the
    # sheet as before it (doc/claude/issues/2355-*.md). What these rows were written for, the labels going
    # with their wire, is held on the same sheet by the move that leaves the wires (`mv nowires`: the wire
    # is taken away and the pin is left, which is what that move asks for), with the figures the rows had;
    # and for C2 and C3 by the plain drag's line too, which lays a wire from the pin, so the pin keeps gnd.
    # (Where the first move is not refused the sheet is drawn again, so that one red row does not end the band.)
    proc c2_sheet {} { fresh; res 0 0; lab 0 -60 gnd l1; lab 0 -100 gnd l2; w {0 -30 0 -100} }
    proc c3_sheet {} { fresh; res 0 0; lab 0 -60 gnd l1; w {0 -30 0 -100}; res 60 -130 0 0 R2 }
    proc c7_sheet {pieces} { fresh; set ::autotrim_wires 0; res 60 80 0 0 R2; lab 0 -80 N l1; lab 0 80 N l2; w {*}$pieces {0 50 60 50} }
    c2_sheet
    set s0 [list [segs] [at l1] [at l2] [net R1 P]]; set ::fluid_last_move_net_change none
    sel {0 -100 0 -30}; mv nokiss 60 20
    check "C2r a wire dragged off its pin by the line that takes the wires along and adds none: refused; the wire, its labels and the pin's net are as before, and a script reads fluid_last_move_net_change 1" \
        [list [expr {[list [segs] [at l1] [at l2] [net R1 P]] eq $s0}] $s0 [lmnc]] {1 {{{0 -100 0 -30}} {0 -60} {0 -100} gnd} 1}
    if {[segs] ne [lindex $s0 0]} { c2_sheet }
    sel {0 -100 0 -30}; mv nowires 60 20
    set r [list [at l1] [at l2] [net R1 P]]
    c2_sheet
    sel {0 -100 0 -30}; mv 60 20
    check "C2 a wire dragged off its pin takes its labels along: by the move that leaves the wires (the pin is then on no net), and by the plain drag's line (a new wire leads from the pin, which stays on gnd)" \
        [list $r [list [at l1] [at l2] [net R1 P]]] {{{60 -40} {60 -80} ~} {{60 -40} {60 -80} gnd}}
    c3_sheet
    set s0 [list [segs] [at l1] [net R1 P] [net R2 M]]; set ::fluid_last_move_net_change none
    sel {0 -100 0 -30}; mv nokiss 60 0
    check "C3r and onto the pin of another device, by the line that takes the wires along and adds none: refused; the wire, its label and both pins' nets are as before, fluid_last_move_net_change 1" \
        [list [expr {[list [segs] [at l1] [net R1 P] [net R2 M]] eq $s0}] $s0 [lmnc]] {1 {{{0 -100 0 -30}} {0 -60} gnd ~} 1}
    if {[segs] ne [lindex $s0 0]} { c3_sheet }
    sel {0 -100 0 -30}; mv nowires 60 0
    set r [list [at l1] [net R1 P] [net R2 M]]
    c3_sheet
    sel {0 -100 0 -30}; mv 60 0
    check "C3 and onto the pin of another device, which is then on its net: by the move that leaves the wires (R1's pin is then on no net), and by the plain drag's line (R1's pin stays on gnd by a new wire)" \
        [list $r [list [at l1] [net R1 P] [net R2 M]]] {{{60 -60} ~ gnd} {{60 -60} gnd gnd}}
    b_side; sel R1; mv 20 0
    check "C4 R1 dragged where the far end comes to nothing: as before" [list [net R1 P] [net R2 M]] {gnd ~}
    foreach n {1 2} pieces {{{0 -100 0 0} {0 0 0 100}} {{0 0 0 100} {0 -100 0 0}}} {
        c7_sheet $pieces
        set was [net R2 P]
        set s0 [list [segs] [at l1] [at l2] [net R2 P]]; set ::fluid_last_move_net_change none
        sel {0 -100 0 0} {0 0 0 100}; mv nokiss -40 0
        check "C7.${n}r a rail of two pieces that is dragged off its tap by the line that takes the wires along and adds none: refused; the rail, the tap, both labels and the tapped pin's net are as before, fluid_last_move_net_change 1" \
            [list [expr {[list [segs] [at l1] [at l2] [net R2 P]] eq $s0}] [lrange $s0 1 end] [lmnc]] {1 {{0 -80} {0 80} N} 1}
        if {[segs] ne [lindex $s0 0]} { c7_sheet $pieces }
        sel {0 -100 0 0} {0 0 0 100}; mv nowires -40 0
        check "C7.$n a rail of two pieces that is dragged off its tap takes the labels of both along (by the move that leaves the wires: the tap stays, and the pin it leads to is then on no net)" \
            [list $was [at l1] [at l2] [net R2 P]] {N {-40 -80} {-40 80} ~}
    }
    # where nothing would lose its net the same line is made, and the labels go with their wire
    fresh; lab 100 -60 N l1; lab 160 -60 N l2; w {60 -60 160 -60}
    set ::fluid_last_move_net_change none
    sel {60 -60 160 -60}; mv nokiss 0 -20
    check "C7f a wire with free ends, picked whole and moved by the line that takes the wires along and adds none: no pin would lose its net, so the move is made, and the label on its middle and the label on its end go along; fluid_last_move_net_change 0" \
        [list [segs] [at l1] [at l2] [lmnc]] {{{60 -80 160 -80}} {100 -80} {160 -80} 0}
    fresh; lab 160 -110 N l1; w {-70 -110 160 -110} {160 -140 160 -110}
    sel l1; mv 0 -60
    check "C8 a label that is dragged itself, on a joint with no device: it goes back to its wire" [at l1] {160 -110}
    fresh; lab 0 60 N l1; lab 0 100 N l2; w {-80 110 0 110} {0 60 0 110}
    sel l1; mv live -10 10 -20 20
    check "C9 a label that is dragged takes the end of its wire along, and the wire takes the other label" \
        [list [segs] [at l1] [at l2]] {{{-20 80 -20 110} {-80 110 -20 110}} {-20 80} {-20 110}}
    fresh; set ::autotrim_wires 0; res 10 -140 1 0; lab -50 -140 N l1; w {-80 -140 -20 -140}
    sel R1; mv -10 0
    check "C10 a device pushed along its wire, so that it is shorter: the label is on it, where it stood (issue 2394: a label is not carried along a wire that still holds its place; until then it went 10 with the device)" [at l1] {-50 -140}
    fresh; set ::autotrim_wires 0; res 10 -140 1 0; lab -50 -140 N l1; w {-80 -140 -20 -140}
    sel R1; mv -40 0
    check "C10b the device pushed 40 along its wire, past the label's place: the move is MADE (the device is 40 on, the wire ends 40 before its old end), so the wire that is left does not reach the label's old place, and the label is on the wire (it does not stay on nothing)" \
        [list [at R1] [segs] [lmap g [segs] { lassign $g a b c d ; lassign [at l1] x y ; expr {$b == $d && $y == $b && $x >= min($a,$c) && $x <= max($a,$c)} }]] {{-30 -140} {{-80 -140 -60 -140}} 1}
    b_side; set ::label_ride 0; sel R1; mv 40 0
    check "C5 with label_ride off the label stays" [list [at l1] [net R1 P]] {{0 -100} gnd}
    fresh; res 0 0; lab 0 -60 gnd l1; w {0 -30 0 -100}; res 60 -190 0 0 R2; w {60 -160 60 -20}
    sel l1; mv 60 0
    check "C6 a label that is dragged itself goes back to its own wire" [list [at l1] [net R1 P] [net R2 M]] {{0 -60} gnd ~}
}

# ============================================================================= U
group U {
    b_side; set s0 [list [segs] [at l1 4] [at R1]]; sel R1; mv 40 0; set s1 [list [segs] [at l1 4] [at R1]]
    xschem undo; set u [list [segs] [at l1 4] [at R1]]
    xschem redo; set r [list [segs] [at l1 4] [at R1]]
    check "U1 one undo, one redo" [list [expr {$u eq $s0}] [expr {$r eq $s1}] [expr {$s1 ne $s0}]] {1 1 1}
    b_side; sel R1; mv 40 0; sel R1; mv -40 0
    check "U2 there and back: R1 is on gnd, R2 is not" [list [net R1 P] [net R2 M] [at R1]] {gnd ~ {0 0}}
}

catch { xschem fluid_trace stop }
check "EVERY band above this one RAN TO ITS END (names of any abandoned band)" $::abortnames {}
puts "npass=$npass fail=$fail"
if {$fail == 0} { puts "OVERALL: ok ($npass checks)" } else { puts "OVERALL: FAIL ($fail of [expr {$npass + $fail}])" }
puts [expr {$fail == 0 ? "RESULT: ALL PASS" : "RESULT: $fail FAILED"}]
flush stdout
exit [expr {$fail != 0}]
