# test_label_never_joins_two_nets_2436.tcl -- issue 2436
#
# Two wires that cross with no end there are not joined; a net label's pin on the crossing joins them.
# A label that a move carried along its wire to such a place joined the two nets with no word. It
# goes to the grid point beside it now (label_ride_joins(), label_ride_settle(), src/move.c).
#
#   R*  a device is moved and its label rides: level, upright and slanted wire, three key sets
#   L*  the label itself is dragged along its wire in the connected drag
#   N*  no free grid point, several crossings side by side
#   S*  what stays: a crossing of the same net, a label that tied two wires before the move, a wire
#       that ends there, one `u`
#
# Run:  tests/headless/run_suites.sh [--nogui] test_label_never_joins_two_nets_2436
source [file join [file dirname [info script]] scratch.tcl]
set suite_name label_crossing_2436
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
# stock: the settings of a first start. slant: fluid editing on, wires not kept orthogonal.
# user: as src/cadence_style_rc
proc settings {m} {
    foreach v {cadence_compat fluid_editing orthogonal_wiring autotrim_wires persistent_command
               incremental_select} { set ::$v [expr {$m eq {user}}] }
    if {$m eq {slant}} { set ::fluid_editing 1 }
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
proc at {n} { num [lrange [xschem instance_pin_coord $n name p] 1 2] }
proc wires {} {
    set o {}
    for {set i 0} {$i < [xschem get wires]} {incr i} { lappend o [join [num [xschem wire_coord $i]] ,] }
    return [lsort $o]
}
proc move {what d args} { xschem unselect_all ; xschem select instance $what ; xschem move_objects {*}$d {*}$args ; catch {xschem rebuild_connectivity 0} }
proc nets {args} { set o {} ; foreach i $args { lappend o [xschem instance_net $i P] } ; return $o }
proc res {n x y {rot 0}} { return "C {devices/res.sym} $x $y $rot 0 {name=$n value=1k}\n" }
proc lab {n x y net} { return "C {devices/lab_pin.sym} $x $y 0 0 {name=$n lab=$net}\n" }
# R1 and R2 tied by a level wire of 200, the label l1 on it `lx` from R1; R3 on an upright wire that
# crosses at 60, named `net`
proc level {lx {net {}}} {
    return "N 0 0 200 0 {}\nN 60 -100 60 100 {}\n[res R1 0 30][res R2 200 30][res R3 60 130][lab l1 $lx 0 OUT][expr {$net eq {} ? {} : [lab l2 60 -100 $net]}]"
}
proc apart {} { catch {xschem rebuild_connectivity 0} ; lassign [nets R1 R2 R3] a b c ; list $a $b [expr {$c ne $a}] }

group R {
    foreach m {stock slant user} { foreach net {{} OTHER} { foreach door {stretch {stretch kissing}} {
        sheet $m [level 20 $net] ; move R1 {40 0} {*}$door
        check "R1 ($m, [expr {$net eq {} ? {no name} : $net}], $door) carried onto the crossing: beside it, the nets two" [list [at l1] [apart]] {{70 0} {OUT OUT 1}}
    }}}
    set U "N 0 0 0 200 {}\nN -100 60 100 60 {}\n[res R1 0 -30][res R2 0 230][res R3 -100 90][lab l1 0 20 OUT]"
    foreach m {stock user} {
        sheet $m $U ; xschem unselect_all ; xschem select instance R1 ; xschem move_objects 0 40 stretch ; catch {xschem rebuild_connectivity 0}
        check "R2 ($m) an upright wire" [list [at l1] [xschem instance_net R1 M] [expr {[xschem instance_net R3 P] ne {OUT}}]] {{0 70} OUT 1}
    }
    # a slanted wire: the place the label is carried to is a grid point of it, and a crossing
    set D "N 0 0 100 100 {}\nN 60 -100 60 200 {}\n[res R1 0 30][res R3 60 230][lab l1 20 20 OUT][lab l2 60 -100 OTHER]"
    sheet stock $D ; move R1 {40 40} stretch
    check "R3 a slanted wire" [list [at l1] [nets R1 R3]] {{70 70} {OUT OTHER}}
    sheet stock [level 20 OTHER] ; xschem set cadsnap 5 ; move R1 {40 0} stretch
    check "R4 a snap of 5: 5 beside it" [list [at l1] [apart]] {{65 0} {OUT OUT 1}}
}
group L {
    foreach m {stock user} {
        sheet $m [level 40 OTHER] ; move l1 {20 0} stretch kissing
        check "L1 ($m) dragged onto the crossing: one step on, the nets two" [list [at l1] [apart]] {{70 0} {OUT OUT 1}}
        sheet $m [level 100 OTHER] ; move l1 {-40 0} stretch kissing
        check "L2 ($m) from the other side" [list [at l1] [apart]] {{50 0} {OUT OUT 1}}
        sheet $m [level 40 OTHER] ; move l1 {20 -10} stretch kissing
        check "L3 ($m) and beside the wire, over the crossing" [list [at l1] [apart]] {{70 0} {OUT OUT 1}}
        sheet $m [level 40 OTHER] ; move l1 {40 0} stretch kissing
        check "L4 ($m) dragged past it" [list [at l1] [apart]] {{80 0} {OUT OUT 1}}
    }
}
group N {
    set three "N 0 0 200 0 {}\n[res R1 0 30][res R2 200 30][lab l1 20 0 OUT]"
    foreach x {50 60 70} { append three "N $x -100 $x 100 {}\n[res R$x $x 130]" }
    sheet stock $three ; move R1 {40 0} stretch ; lassign [nets R1 R2 R50 R60 R70] a b c d e
    check "N1 three crossings side by side: past them" [list [at l1] $a $b [expr {{OUT} in [list $c $d $e]}]] {{80 0} OUT OUT 0}
    set f "N 0 0 60 0 {}\n[res R1 0 30][res R2 60 30][lab l1 10 0 OUT]N 50 -100 50 100 {}\n[res R3 50 130]"
    sheet stock $f ; move R1 {40 0} stretch
    check "N2 no other grid point inside the wire: on an end of it" [list [expr {[at l1] in {{40 0} {60 0}}}] [apart]] {1 {OUT OUT 1}}
}
group S {
    sheet stock [level 20 OUT] ; move R1 {40 0} stretch
    check "S1 a crossing of the same net: the label is where it is carried" [list [at l1] [nets R1 R3]] {{60 0} {OUT OUT}}
    # the label ties the two wires before the move, and both are carried with it
    sheet stock [level 60] ; catch {xschem rebuild_connectivity 0} ; set a [nets R1 R3]
    xschem unselect_all ; xschem select wire 0 ; xschem select wire 1 ; foreach i {R1 R2 R3} { xschem select instance $i }
    xschem move_objects 40 20 stretch ; catch {xschem rebuild_connectivity 0}
    check "S2 a label that tied two wires ties them after the move" [list $a [at l1] [nets R1 R3]] {{OUT OUT} {100 20} {OUT OUT}}
    # a wire that ends on the label's wire is joined to it by itself
    sheet stock "N 0 0 200 0 {}\nN 60 0 60 100 {}\n[res R1 0 30][res R2 200 30][res R3 60 130][lab l1 20 0 OUT]" ; move R1 {40 0} stretch
    check "S3 a tap that ends there: the label goes there" [list [at l1] [nets R1 R2 R3]] {{60 0} {OUT OUT OUT}}
    sheet stock [level 20 OTHER] ; set w [wires] ; move R1 {40 0} stretch ; xschem undo ; catch {xschem rebuild_connectivity 0}
    check "S4 one undo gives the label back" [list [expr {[wires] eq $w}] [at l1] [apart]] {1 {20 0} {OUT OUT 1}}
    sheet stock [level 20 OTHER] ; move R1 {40 0} stretch ; move R1 {-40 0} stretch
    check "S5 there and back" [list [expr {[wires] eq $w}] [at l1] [apart]] {1 {20 0} {OUT OUT 1}}
    sheet stock [level 40 OTHER] ; move l1 {20 0}
    check "S6 the plain move of a label puts it on the crossing, as before" [at l1] {60 0}
}

catch {xschem abort_operation} ; xschem set_modify 0 ; xschem clear force
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else { puts "RESULT: $fail FAILED ($npass passed)" }
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
