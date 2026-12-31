# test_sheet_pin_on_a_slanted_wire_2438.tcl -- issue 2438
#
# A connected move takes a wire by one end and lays it slanted, where wires are not kept orthogonal. A sheet
# pin (ipin, opin, iopin) that stood inside the wire was left beside it and the net lost its name, or the
# move was refused for it (fluid editing). The pin keeps its place and its net: the wire is laid from the
# moved device to the pin, the rest stays (wire_rest_split(), src/move.c).
#
#   P*  the pin alone on the wire, three kinds, three key sets, two doors
#   Q*  what else is at the pin: a label, a wire of its own; two pins on one wire
#   S*  what stays: moves along the wire, one `u`, there and back, the plain move, a turn
#
# Run:  tests/headless/run_suites.sh [--nogui] test_sheet_pin_on_a_slanted_wire_2438
source [file join [file dirname [info script]] scratch.tcl]
set suite_name sheet_pin_2438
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
set W "N 0 0 60 0 {}\n[res R1 0 30][res R2 60 30]"

group P {
    foreach m {plain first} { foreach t {ipin opin iopin} { foreach door {stretch {stretch kissing}} {
        sheet $m $W[pin $t p1 30 0 OUT] ; move R1 {0 -20} {*}$door
        check "P1 ($m, $t, $door) the pin and both devices are on its net" [list [wires] [nets p1 p R1 P R2 P]] {{0,-20,30,0 30,0,60,0} {OUT OUT OUT}}
    }}}
    foreach m {plain first} {
        sheet $m "N 0 0 0 80 {}\n[res R1 0 -30][res R2 0 110][pin ipin p1 0 40 OUT]" ; move R2 {-30 20} stretch
        check "P2 ($m) an upright wire, held by its other end" [list [wires] [nets p1 p R1 M R2 P]] {{-30,100,0,40 0,0,0,40} {OUT OUT OUT}}
        sheet $m "N 0 0 80 40 {}\n[res R1 0 30][res R2 80 70][pin ipin p1 40 20 OUT]" ; move R1 {-20 0} stretch
        check "P3 ($m) a wire that is slanted already" [list [wires] [nets p1 p R1 P R2 P]] {{-20,0,40,20 40,20,80,40} {OUT OUT OUT}}
    }
    sheet user $W[pin ipin p1 30 0 OUT] ; set w0 [nets p1 p R1 P R2 P] ; move R1 {0 -20} stretch kissing
    check "P4 the Cadence-style settings: as they were, no slanted wire" [list [wires] $w0 [nets p1 p R1 P R2 P]] {{0,-20,0,0 0,0,30,0 30,0,60,0} {OUT OUT OUT} {OUT OUT OUT}}
}
group Q {
    foreach m {plain first} {
        sheet $m $W[pin ipin p1 30 0 OUT][pin lab_pin l1 30 0 OUT] ; move R1 {0 -20} stretch
        check "Q1 ($m) a net label on the pin's place stays there too" [nets p1 p l1 p R1 P R2 P] {OUT OUT OUT OUT}
        sheet $m "$W[pin ipin p1 30 0 OUT]N 30 0 30 -80 {}\n[res R3 30 -110]" ; move R1 {0 -20} stretch
        check "Q2 ($m) a wire that meets it there" [list [wires] [nets p1 p R1 P R2 P R3 M]] {{0,-20,30,0 30,-80,30,0 30,0,60,0} {OUT OUT OUT OUT}}
        sheet $m $W[pin ipin p1 20 0 OUT][pin opin p2 40 0 OUT] ; move R1 {0 -20} stretch
        check "Q3 ($m) two pins: laid to the nearer one" [list [wires] [nets p1 p p2 p R1 P R2 P]] {{0,-20,20,0 20,0,60,0} {OUT OUT OUT OUT}}
        sheet $m $W[pin ipin p1 20 0 OUT][pin opin p2 40 0 OUT] ; move R2 {0 -20} stretch
        check "Q4 ($m) ...seen from the other end" [list [wires] [nets p1 p p2 p R1 P R2 P]] {{0,0,40,0 40,0,60,-20} {OUT OUT OUT OUT}}
        sheet $m $W[pin ipin p1 40 0 OUT][pin lab_pin l1 20 0 OUT] ; move R1 {0 -40} stretch
        check "Q5 ($m) a label on the laid piece goes with it" [list [wires] [nets p1 p l1 p R1 P R2 P]] {{0,-40,40,0 40,0,60,0} {OUT OUT OUT OUT}}
    }
}
group S {
    foreach m {plain first} {
        sheet $m $W[pin ipin p1 30 0 OUT] ; move R1 {-20 0} stretch
        check "S1 ($m) a move along the wire: one wire, as before" [list [wires] [nets p1 p R1 P R2 P]] {-20,0,60,0 {OUT OUT OUT}}
        sheet $m $W[pin ipin p1 30 0 OUT] ; move R1 {40 0} stretch
        check "S2 ($m) ...past the pin: the wire still reaches it" [list [wires] [nets p1 p R1 P R2 P]] {30,0,60,0 {OUT OUT OUT}}
        sheet $m $W[pin ipin p1 30 0 OUT] ; set w [wires] ; move R1 {0 -20} stretch ; xschem undo ; catch {xschem rebuild_connectivity 0}
        check "S3 ($m) one undo" [list [expr {[wires] eq $w}] [nets p1 p R1 P R2 P]] {1 {OUT OUT OUT}}
        sheet $m $W[pin ipin p1 30 0 OUT] ; move R1 {0 -20} stretch ; move R1 {0 20} stretch
        check "S4 ($m) there and back: the wire of before" [list [wires] [nets p1 p R1 P R2 P]] [list $w {OUT OUT OUT}]
        sheet $m $W[pin ipin p1 30 0 OUT] ; xschem select instance R1 ; xschem move_objects start 0 0 stretch
        foreach {x y} {0 -20 40 40 0 0 0 -20} { xschem move_objects step $x $y } ; xschem move_objects end 0 -20 ; catch {xschem rebuild_connectivity 0}
        check "S5 ($m) by steps: as in one move" [list [wires] [nets p1 p R1 P R2 P]] {{0,-20,30,0 30,0,60,0} {OUT OUT OUT}}
        sheet $m $W[pin ipin p1 30 0 OUT] ; xschem select instance R1 ; xschem move_objects start 0 0 stretch
        xschem move_objects step 0 -20 ; xschem abort_operation ; catch {xschem rebuild_connectivity 0}
        check "S6 ($m) given up: the sheet of before" [list [wires] [xschem get modified]] [list $w 0]
        sheet $m $W[pin ipin p1 30 0 OUT] ; xschem select instance R1 ; xschem move_objects start 0 30 stretch
        xschem rotate ; xschem move_objects end 0 0 ; catch {xschem rebuild_connectivity 0}
        check "S7 ($m) a turn: the pin is on its net" [nets p1 p R1 P R2 P] {OUT OUT OUT}
        sheet $m $W[pin ipin p1 30 0 OUT] ; move R1 {0 -20}
        check "S8 ($m) the move without its wires: as before" [wires] {0,0,60,0}
    }
}

catch {xschem abort_operation} ; xschem set_modify 0 ; xschem clear force
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else { puts "RESULT: $fail FAILED ($npass passed)" }
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
