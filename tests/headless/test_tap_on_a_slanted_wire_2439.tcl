# test_tap_on_a_slanted_wire_2439.tcl -- issue 2439
#
# A connected move takes a wire by one end and lays it slanted, where wires are not kept orthogonal. A device
# pin that rested on the inside of the wire, or a wire that ended there, was left beside it (or the move
# was refused for it, with fluid editing on). It keeps its place and its net: the wire is laid from the
# moved device to the first of them, the rest stays (wire_rest_split(), src/move.c).
#
#   D*  a device pin on the wire        T*  a wire that ends on it, on either of its ends
#   L*  a net label: rides on the laid piece, but holds two crossing wires together
#   N*  no cut: what moves too, a crossing with no end, the Cadence-style settings, orthogonal wiring
#   S*  along the wire, one `u`, there and back, the wire's own properties
#
# Run:  tests/headless/run_suites.sh [--nogui] test_tap_on_a_slanted_wire_2439
source [file join [file dirname [info script]] scratch.tcl]
set suite_name tap_2439
set fail 0 ; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name" ; incr npass } \
    else { puts "FAIL: $name ->  {$got} (exp {$exp}) : FAIL" ; incr fail }
}
proc group {name script} {
    if {[catch {uplevel 1 $script} e] == 1} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        incr ::fail
    }
}
set scratch [test_scratch $suite_name]
set ::autosave_backup 0
set ::no_recent_files 1
# first: the settings of a first start (fluid editing on, wires not kept orthogonal). plain: fluid editing
# off too. user: as src/cadence_style_rc
proc settings {m} {
    foreach v {cadence_compat fluid_editing orthogonal_wiring autotrim_wires persistent_command
               incremental_select} { set ::$v [expr {$m eq {user}}] }
    if {$m eq {first}} { set ::fluid_editing 1 }
    set ::fluid_enforce_invariants 1 ; set ::label_ride 1
    set ::en_pin_select 0 ; xschem set en_pin_select 0
    set ::intuitive_interface 1 ; xschem set intuitive_interface 1
    set ::enable_stretch 0 ; set ::infix_interface 0 ; set ::escape_deselects 0
    xschem set cadsnap 10 ; xschem set manhattan_lines 0
}
set HEAD "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}\n"
proc sheet {m body} {
    catch {xschem abort_operation}
    set f [file join $::scratch sheet.sch]
    set fd [open $f w] ; puts -nonewline $fd $::HEAD$body ; close $fd
    xschem set_modify 0 ; xschem clear force ; settings $m
    xschem load $f ; xschem unselect_all
}
proc num {l} { set o {} ; foreach v $l { lappend o [format %g $v] } ; return $o }
proc wires {} {
    set o {}
    for {set i 0} {$i < [xschem get wires]} {incr i} { lappend o [join [num [xschem wire_coord $i]] ,] }
    return [lsort $o]
}
proc move {what d args} { xschem unselect_all ; foreach w $what { xschem select instance $w } ; xschem move_objects {*}$d {*}$args ; catch {xschem rebuild_connectivity 0} }
proc nets {args} { set o {} ; foreach {i p} $args { lappend o [xschem instance_net $i $p] } ; return $o }
proc res {n x y {rot 0}} { return "C {devices/res.sym} $x $y $rot 0 {name=$n value=1k}\n" }
proc pin {t n x y net} { return "C {devices/$t.sym} $x $y 0 0 {name=$n lab=$net}\n" }
proc lab {n x y net} { return [pin lab_pin $n $x $y $net] }
set W "N 0 0 60 0 {}\n[res R1 0 30][res R2 60 30][lab l1 60 0 OUT]"
set R3 [res R3 30 -30] ; set TAP "N 30 0 30 -50 {}\n[res R3 30 -80]" ; set TAPR "N 30 -50 30 0 {}\n[res R3 30 -80]"
proc ends {} { return [nets R1 P R2 P R3 M] }

group D {
    foreach m {plain first} { foreach door {stretch {stretch kissing}} {
        sheet $m $W$R3 ; move R1 {0 -20} {*}$door
        check "D1 ($m, $door) a device pin on the wire keeps its net" [list [wires] [ends]] {{0,-20,30,0 30,0,60,0} {OUT OUT OUT}}
        sheet $m $W$R3[res R4 20 -30] ; move R1 {0 -20} {*}$door
        check "D2 ($m, $door) two: laid to the nearer one" [list [wires] [ends] [nets R4 M]] {{0,-20,20,0 20,0,60,0} {OUT OUT OUT} OUT}
    }}
}
group T {
    foreach m {plain first} { foreach v {TAP TAPR} {
        sheet $m $W[set $v] ; move R1 {0 -20} stretch
        check "T1 ($m, $v) a wire that ends there" [list [wires] [ends]] {{0,-20,30,0 30,-50,30,0 30,0,60,0} {OUT OUT OUT}}
        sheet $m $W[set $v] ; move R2 {20 40} stretch
        check "T2 ($m, $v) ...the other device moved" [list [wires] [ends]] {{0,0,30,0 30,-50,30,0 30,0,80,40} {OUT OUT OUT}}
    }
        # the tap is held by its far end too: that end goes with its own device, the other stays
        sheet $m $W$TAP ; move {R1 R3} {0 -20} stretch
        check "T3 ($m) the tap's device goes along" [list [wires] [ends]] {{0,-20,30,0 30,-70,30,0 30,0,60,0} {OUT OUT OUT}}
    }
}
group L {
    foreach m {plain first} {
        # a wire of no other name that crosses: the label on the crossing is what ties the two
        sheet $m "N 0 0 60 0 {}\nN 30 -50 30 50 {}\n[res R1 0 30][res R2 60 30][res R3 30 -80][lab l1 30 0 OUT]" ; move R1 {0 -20} stretch
        check "L1 ($m) a label that ties two wires" [list [wires] [ends]] {{0,-20,30,0 30,-50,30,0 30,0,30,50 30,0,60,0} {OUT OUT OUT}}
        sheet $m "N 0 0 60 0 {}\n[res R1 0 30][res R2 60 30][lab l1 30 0 OUT]" ; move R1 {0 -20} stretch
        check "L2 ($m) a label alone rides, the wire is not cut" [list [wires] [nets R1 P R2 P l1 p]] {0,-20,60,0 {OUT OUT OUT}}
    }
}
# two of three devices on one wire dragged off together: the short wire that the press puts at the middle one's pin
# rests on the wire. And a device that has two of its own pins on it
set RAIL "N 0 0 200 0 {}\n[res R1 0 30][res R3 100 -30][res R2 200 30]"
group P {
    foreach m {plain first user} { foreach {what d} {{R1 R3} {0 40} {R1 R3} {30 -20} {R2 R3} {0 40} {R2 R3} {-20 -30}} {
        sheet $m $RAIL ; set w [wires] ; move $what $d kissing stretch
        lassign [ends] a b c
        check "P1 ($m) $what by $d: all three on one net" [list [xschem get modified] [expr {$a eq $b && $b eq $c}]] {1 1}
        xschem undo ; catch {xschem rebuild_connectivity 0}
        check "P2 ($m) ...one undo" [expr {[wires] eq $w}] 1
        sheet $m $RAIL ; move $what $d kissing stretch ; move $what [lmap v $d {expr {-$v}}] kissing stretch
        check "P3 ($m) ...there and back" [expr {[wires] eq $w}] 1
    }}
    foreach m {plain first} {
        sheet $m $RAIL ; move {R1 R3} {0 40} kissing stretch
        check "P4 ($m) the wires" [wires] {0,40,100,0 100,0,100,40 100,0,200,0}
        sheet $m $RAIL ; xschem select instance R1 ; xschem select instance R3 ; xschem move_objects start 0 0 kissing stretch
        foreach y {-20 50 20} { xschem move_objects step 0 $y } ; xschem move_objects end 0 40 ; catch {xschem rebuild_connectivity 0}
        check "P5 ($m) ...by steps" [wires] {0,40,100,0 100,0,100,40 100,0,200,0}
        # another net's pin where the short wire would run: none is put there, that net stays apart
        sheet $m $RAIL[res R5 100 60] ; move {R1 R3} {0 40} kissing stretch
        check "P7 ($m) another net's pin on the way is not joined" [expr {[xschem instance_net R5 P] in [ends]}] 0
        # R1's other pin stands on a pin that stays: its short wire is no reason for one at the wire's own end
        sheet $m "N 0 0 200 0 {}\n[res R1 0 30][res R2 200 30][res R6 0 90]" ; move R1 {40 0} kissing stretch
        check "P8 ($m) along the wire, tied at the other pin: the wire is shorter" [wires] {0,60,40,60 40,0,200,0}
        # R4 lies on the wire, its pins at 0 and 60
        sheet $m "N 0 0 200 0 {}\n[res R4 30 0 1][res R2 200 30]" ; set w [nets R4 P R4 M R2 P] ; move R4 {0 -40} kissing stretch
        check "P6 ($m) a device with both pins on the wire" [list $w [nets R4 P R4 M R2 P] [llength [lsort -unique $w]]] [list $w $w 1]
    }
}
group N {
    foreach m {plain first} {
        sheet $m "N 0 0 60 0 {}\nN 30 -50 30 50 {}\n[res R1 0 30][res R2 60 30][res R3 30 -80][lab l1 60 0 OUT]" ; move R1 {0 -20} stretch
        check "N1 ($m) a wire that only crosses is no reason to cut" [list [wires] [nets R1 P R2 P]] {{0,-20,60,0 30,-50,30,50} {OUT OUT}}
    }
    sheet user $W$TAP ; move R1 {0 -20} stretch ; set u [list [ends]]
    foreach w [wires] { lassign [split $w ,] a b c d ; if {$a != $c && $b != $d} { lappend u $w } }
    check "N2 the Cadence-style settings: the nets kept, no wire slanted" $u {{OUT OUT OUT}}
    sheet plain $W$TAP ; set ::orthogonal_wiring 1 ; move R1 {0 -20} stretch ; set slant 0
    foreach w [wires] { lassign [split $w ,] a b c d ; if {$a != $c && $b != $d} { incr slant } }
    check "N3 orthogonal wiring alone: no wire slanted" $slant 0
}
group S {
    foreach m {plain first} {
        sheet $m $W$R3 ; move R1 {-20 0} stretch
        check "S1 ($m) along the wire: one wire, as before" [list [wires] [ends]] {-20,0,60,0 {OUT OUT OUT}}
        sheet $m $W$R3 ; move R1 {40 0} stretch
        check "S2 ($m) ...past the pin: the wire reaches it still" [list [wires] [ends]] {30,0,60,0 {OUT OUT OUT}}
        sheet $m $W$TAP ; set w [wires] ; move R1 {0 -20} stretch ; xschem undo ; catch {xschem rebuild_connectivity 0}
        check "S3 ($m) one undo" [list [expr {[wires] eq $w}] [ends]] {1 {OUT OUT OUT}}
        sheet $m $W$TAP ; move R1 {0 -20} stretch ; move R1 {0 20} stretch
        check "S4 ($m) there and back: the wires of before" [list [expr {[wires] eq $w}] [ends]] {1 {OUT OUT OUT}}
        sheet $m $W$R3 ; move R1 {0 -20} stretch ; move R1 {30 20} stretch
        check "S5 ($m) and on to another place: every pin on its net" [ends] {OUT OUT OUT}
        sheet $m "N 0 0 60 0 {lab=OUT bus=true}\n[res R1 0 30][res R2 60 30]$R3" ; move R1 {0 -20} stretch ; set o {}
        for {set i 0} {$i < [xschem get wires]} {incr i} { lappend o [xschem getprop wire $i bus] }
        check "S6 ($m) both pieces have the wire's properties" $o {true true}
    }
}

catch {xschem abort_operation} ; xschem set_modify 0 ; xschem clear force
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else { puts "RESULT: $fail FAILED ($npass passed)" }
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
