# test_label_dragged_along_its_wire_2440.tcl -- issue 2440
#
# A press on the small square of a net label finds the wire under it: the wire is picked, whole, and the label rides.
# In a connected drag along the wire's own line its two ends were tied by short wires and the leading
# end came out past the device pin it was on, a loose piece as long as the drag. A wire between two
# things that stay is not pulled along its own line now; its label goes along it (wire_along_stays(), src/move.c).
#
#   A*  the drag along the wire, three key sets, by a point as the pointer picks
#   B*  what holds the ends: a pin, a sheet pin, a wire; and an end that nothing holds
#   S*  what stays as it was: a drag to the side, a corner that goes along, the plain move, a device picked too
#
# Run:  tests/headless/run_suites.sh [--nogui] test_label_dragged_along_its_wire_2440
source [file join [file dirname [info script]] scratch.tcl]
set suite_name along_2440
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
proc at {n} { num [lrange [xschem instance_pin_coord $n name p] 1 2] }
proc drag {x y d args} { xschem unselect_all ; xschem select_at $x $y -pick 8 ; xschem move_objects {*}$d {*}$args ; catch {xschem rebuild_connectivity 0} }
set W "N 0 0 120 0 {}\n[res R1 0 30][res R2 120 30][lab l1 60 0 OUT]"

group A {
    foreach m {plain first user} { foreach {d x} {-30 30 -10 50 30 90 -80 0} {
        sheet $m $W ; drag 60.01 0.01 [list $d 0] kissing stretch
        check "A1 ($m) the label dragged by $d: the wire is as it was, the label at $x" [list [wires] [at l1] [nets R1 P R2 P]] [list 0,0,120,0 [list $x 0] {OUT OUT}]
    }
        sheet $m "N 0 0 0 120 {}\n[res R1 0 -30][res R2 0 150][lab l1 0 60 OUT]" ; drag 0.01 60.01 {0 40} kissing stretch
        check "A2 ($m) an upright wire" [list [wires] [at l1] [nets R1 M R2 P]] {0,0,0,120 {0 100} {OUT OUT}}
        sheet $m $W ; xschem select_at 60.01 0.01 -pick 8 ; xschem move_objects start 0 0 kissing stretch
        foreach x {-10 -20 -40 -30} { xschem move_objects step $x 0 } ; xschem move_objects end -30 0 ; catch {xschem rebuild_connectivity 0}
        check "A3 ($m) by steps" [list [wires] [at l1]] {0,0,120,0 {30 0}}
        sheet $m $W ; drag 60.01 0.01 {-30 0} kissing stretch ; xschem undo ; catch {xschem rebuild_connectivity 0}
        check "A4 ($m) one undo" [list [wires] [at l1]] {0,0,120,0 {60 0}}
    }
    foreach m {plain first user} { foreach {d x} {110 120 180 120 190 120 2000 120 -190 0 -2000 0} {
        sheet $m $W ; drag 60.01 0.01 [list $d 0] kissing stretch
        check "A6 ($m) dragged by $d, far past the end: it stops at the end" [list [wires] [at l1] [nets R1 P R2 P]] [list 0,0,120,0 [list $x 0] {OUT OUT}]
    }}
    # issue 2451: the wire and its label both picked, by the door that adds no short wires and by the other
    foreach m {first plain user} { foreach door {stretch {stretch kissing}} { foreach {d x} {{180 0} 120  {-180 0} 0  {30 0} 90} {
        sheet $m "[res R1 0 30][res R2 120 30]N 0 0 120 0 {}\n[lab l1 60 0 OUT]"
        xschem unselect_all ; xschem select wire 0 ; xschem select instance l1 ; xschem move_objects {*}$d {*}$door ; catch {xschem rebuild_connectivity 0}
        check "A7 ($m, $door) the wire and its label picked, moved by $d: the label stops at the end" [list [wires] [at l1] [nets R1 P R2 P]] [list 0,0,120,0 [list $x 0] {OUT OUT}]
    } } }
    sheet plain "N 0 0 100 100 {}\n[res R1 0 -30][res R2 100 130][lab l1 50 50 OUT]" ; drag 50.01 50.01 {-20 -20} kissing stretch
    check "A5 a slanted wire, along its line" [list [wires] [at l1] [nets R1 M R2 P]] {0,0,100,100 {30 30} {OUT OUT}}
}
group B {
    foreach m {plain first} {
        sheet $m "N 0 0 120 0 {}\n[pin ipin p1 0 0 OUT][res R2 120 30][lab l1 60 0 OUT]" ; drag 60.01 0.01 {-30 0} kissing stretch
        check "B1 ($m) a sheet pin at the end" [list [wires] [at l1] [nets p1 p R2 P]] {0,0,120,0 {30 0} {OUT OUT}}
        sheet $m "N 0 0 120 0 {}\nN 0 -50 0 50 {}\n[res R1 0 80][res R2 120 30][lab l1 60 0 OUT]" ; drag 60.01 0.01 {-30 0} kissing stretch
        check "B2 ($m) a wire that passes at the end" [list [expr {{0,0,120,0} in [wires]}] [llength [lsearch -all -glob [wires] -*]] [at l1] [nets R1 P R2 P]] {1 0 {30 0} {OUT OUT}}
        sheet $m "N 0 0 120 0 {}\n[res R2 120 30][lab l1 60 0 OUT]" ; drag 60.01 0.01 {-30 0} kissing stretch
        check "B3 ($m) an end that nothing holds: moved as before" [list [wires] [nets R2 P]] {-30,0,120,0 OUT}
    }
}
group S {
    foreach m {plain first} {
        sheet $m $W ; drag 60.01 0.01 {-30 -20} kissing stretch
        check "S1 ($m) dragged to the side: the wire goes, its ends tied, as before" [list [expr {{-30,-20,90,-20} in [wires]}] [nets R1 P R2 P]] {1 {OUT OUT}}
        # the corner's other wire is taken along by its end: the end is not one that stays
        sheet $m "N 0 0 120 0 {}\nN 0 0 0 80 {}\n[res R1 0 110][res R2 120 30][lab l1 60 0 OUT]" ; drag 60.01 0.01 {-30 0} kissing stretch
        check "S2 ($m) a corner goes along, as before" [list [expr {{-30,0,0,80} in [wires]}] [nets R1 P R2 P]] {1 {OUT OUT}}
        sheet $m $W ; drag 60.01 0.01 {-30 0}
        check "S3 ($m) the plain move: as before" [wires] -30,0,90,0
        sheet $m "$W[res R3 60 -30]" ; xschem select wire 0 ; xschem select instance R3 ; xschem move_objects -30 0 kissing stretch ; catch {xschem rebuild_connectivity 0}
        check "S4 ($m) a device picked with the wire: as before" [wires] -30,0,120,0
    }
}

# a drag that leaves everything where it was is no edit: no undo step, the sheet not marked, the wire still picked
proc steps {} { lindex [lindex [xschem get edit_marks] 0 end] end }   ;# the undo position
proc still {} { list [xschem get modified] [steps] [xschem get lastsel] [wires] }
set N "N 0 0 120 0 {}\n[res R1 0 30][res R2 120 30]"
group I {
    foreach m {plain first user} { foreach door {{kissing stretch} stretch} {
        sheet $m $N ; set u [steps] ; drag 60.01 0.01 {-30 0} {*}$door
        check "I1 ($m, $door) a wire with no label" [still] [list 0 $u 1 0,0,120,0]
        sheet $m "$N[lab l1 120 0 OUT]" ; set u [steps] ; drag 60.01 0.01 {40 0} {*}$door
        check "I2 ($m, $door) its label is at the end already" [list [still] [at l1]] [list [list 0 $u 1 0,0,120,0] {120 0}]
        sheet $m $W ; set u [steps] ; drag 60.01 0.01 {-30 0} {*}$door
        check "I3 ($m, $door) a label that goes along is an edit" [list [xschem get modified] [expr {[steps] > $u}] [at l1]] {1 1 {30 0}}
        # an edit before it, taken back by the one undo; and a sheet marked before stays marked
        sheet $m $N ; xschem unselect_all ; xschem select instance R2 ; xschem move_objects 40 0 kissing stretch
        set u [steps] ; set w [wires] ; drag 60.01 0.01 {-30 0} {*}$door
        set z [list [xschem get modified] [expr {[steps] - $u}] [expr {[wires] eq $w}]] ; xschem undo
        check "I4 ($m, $door) one undo takes back the edit before it" [list $z [wires]] {{1 0 1} 0,0,120,0}
        sheet $m $N ; drag 60.01 0.01 {-30 0} {*}$door ; set l [xschem get lastsel]
        xschem move_objects 0 -20 kissing stretch ; catch {xschem rebuild_connectivity 0}
        check "I5 ($m, $door) the wire is still picked: dragged up it goes" [list $l [expr {{0,-20,120,-20} in [wires]}]] {1 1}
        sheet $m $N ; xschem select_at 60.01 0.01 -pick 8 ; xschem move_objects start 0 0 {*}$door
        foreach x {-10 -40 -20} { xschem move_objects step $x 0 } ; xschem move_objects end -20 0
        check "I6 ($m, $door) by steps" [lrange [still] 0 0] 0
    }}
}

catch {xschem abort_operation} ; xschem set_modify 0 ; xschem clear force
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else { puts "RESULT: $fail FAILED ($npass passed)" }
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
