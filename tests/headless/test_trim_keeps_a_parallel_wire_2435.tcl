# test_trim_keeps_a_parallel_wire_2435.tcl -- issue 2435
#
# The tidy of the wires takes out a wire that lies in a longer one. It asked whether the two are
# parallel and the one is in the box of the other. A slanted wire has parallel wires beside it in its box: such a
# wire, one of its own, was deleted with no word (check_includes(), src/check.c). Now the two have
# to be in one line.
#
#   A*  a slanted wire beside a longer parallel one: every command that tidies leaves it
#   I*  a wire really in a longer one goes as before: slanted both ways, level, upright, equal
#   L*  level and upright wires, a fixed set of sheets: the wires as a reading of our own gives them
#   E*  the example sheet test_ac_xyce with a device moved: every pin beside the moved one on its net
#
# Run:  tests/headless/run_suites.sh [--nogui] test_trim_keeps_a_parallel_wire_2435
source [file join [file dirname [info script]] scratch.tcl]
set suite_name trim_parallel_2435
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
set here [file normalize [file dirname [info script]]]
set scratch [test_scratch $suite_name]
set ::autosave_backup 0
set ::no_recent_files 1
proc settings {trim} {
    foreach v {cadence_compat fluid_editing orthogonal_wiring persistent_command enable_stretch infix_interface} { set ::$v 0 }
    set ::autotrim_wires $trim ; set ::fluid_enforce_invariants 1 ; set ::label_ride 1
    xschem set cadsnap 10 ; xschem set manhattan_lines 0
}
set HEAD "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}\n"
proc sheet {trim body} {
    catch {xschem abort_operation}
    set f [file join $::scratch sheet.sch]
    set fd [open $f w] ; puts -nonewline $fd $::HEAD$body ; close $fd
    xschem set_modify 0 ; xschem clear force ; settings $trim
    xschem load $f ; xschem unselect_all
}
proc N {args} { set o {} ; foreach w $args { append o "N [split $w ,] {}\n" } ; return $o }
proc wires {} {
    set o {}
    for {set i 0} {$i < [xschem get wires]} {incr i} {
        set w {} ; foreach v [xschem wire_coord $i] { lappend w [format %g $v] } ; lappend o [join $w ,]
    }
    return [lsort $o]
}
proc has {w} { expr {[lsearch -exact [wires] $w] >= 0} }

# P lies beside Q, in its box and parallel; both end on nothing else. The first of a square of the
# table is asked first, so P stands before and behind Q.
set Q 0,0,100,100 ; set P 30,0,90,60
set far "C {devices/res.sym} 400 30 0 0 {name=R1 value=1k}\nC {devices/res.sym} 500 30 0 0 {name=R2 value=1k}\nN 400 0 500 0 {}\n"
group A {
    foreach {k order} [list 1 [list $P $Q] 2 [list $Q $P]] {
        sheet 0 [N {*}$order] ; xschem trim_wires
        check "A$k Join/Trim Wires: both wires are there" [wires] [lsort [list $P $Q]]
    }
    sheet 1 [N $P $Q]
    check "A3 the sheet loaded with Auto Join/Trim Wires on" [wires] [lsort [list $P $Q]]
    sheet 0 [N $P $Q] ; set ::autotrim_wires 1 ; xschem wire 300 300 400 300
    check "A4 a wire added elsewhere" [list [has $P] [has $Q]] {1 1}
    sheet 0 [N $P $Q]$far ; set ::autotrim_wires 1 ; xschem select instance R2 ; xschem delete
    check "A5 a device deleted elsewhere" [list [has $P] [has $Q]] {1 1}
    foreach {k trim door} {6 0 {stretch} 7 0 {stretch kissing} 8 1 {stretch kissing} 9 1 {}} {
        sheet 0 [N $P $Q]$far ; set ::autotrim_wires $trim ; xschem select instance R1 ; xschem move_objects 0 -40 {*}$door
        check "A$k a device moved elsewhere ([expr {$door eq {} ? {plain} : $door}], auto trim $trim)" [list [has $P] [has $Q]] {1 1}
    }
    sheet 0 [N $P $Q]$far ; set ::autotrim_wires 1 ; xschem select instance R2 ; xschem copy_objects 0 200
    check "A10 a device copied elsewhere" [list [has $P] [has $Q]] {1 1}
    sheet 0 [N $P $Q]$far ; set ::autotrim_wires 1 ; xschem select instance R1 ; xschem break_wires
    check "A11 the wires broken at the pins of a selected device" [list [has $P] [has $Q]] {1 1}
    # the case that was met, and its mirror image
    sheet 0 [N 170,-150,210,-90 170,-120,210,-60 190,-90,210,-60] ; xschem trim_wires
    check "A12 beside one, and one really in it" [wires] {170,-120,210,-60 170,-150,210,-90}
    sheet 0 [N 170,150,210,90 170,120,210,60 190,90,210,60] ; xschem trim_wires
    check "A13 the same, slanted the other way" [wires] {170,120,210,60 170,150,210,90}
    sheet 0 [N $P $Q] ; xschem trim_wires ; xschem saveas [file join $scratch again.sch] schematic
    xschem load [file join $scratch again.sch]
    check "A14 after a save and a load" [wires] [lsort [list $P $Q]]
}
group I {
    foreach {k what in out} {
        1 "falling"  {0,0,100,50 20,10,60,30}   {0,0,100,50}
        2 "rising"   {0,0,100,-50 20,-10,60,-30} {0,0,100,-50}
        3 "level"    {0,0,100,0 20,0,60,0}      {0,0,100,0}
        4 "upright"  {0,0,0,100 0,20,0,60}      {0,0,0,100}
        5 "equal, slanted" {0,0,70,-30 0,0,70,-30} {0,0,70,-30}
        6 "equal, level"   {0,0,70,0 0,0,70,0} {0,0,70,0}
        7 "from the same end, slanted" {0,0,100,50 0,0,40,20} {0,0,100,50}
        8 "overlapping, slanted" {0,0,60,30 20,10,100,50} {0,0,100,50}
    } {
        foreach o [list $in [lreverse $in]] n {a b} {
            sheet 0 [N {*}$o] ; xschem trim_wires
            check "I$k$n $what: one wire is left" [wires] [list $out]
        }
    }
    # a wire of no length on the line of a slanted one goes, one beside it is no part of it
    sheet 0 [N 0,0,100,50] ; xschem wire 40 20 40 20 ; xschem trim_wires
    check "I9 a wire of no length on it" [wires] {0,0,100,50}
}
group L {
    # level and upright wires on a small grid: what every place of the grid is joined to is as the
    # sheet had it, and no two wires left lie in one line and share a stretch
    expr {srand(2435)} ; set bad {} ; set lost 0
    for {set t 0} {$t < 60} {incr t} {
        set ws {}
        for {set i 0} {$i < 9} {incr i} {
            set x [expr {10*int(rand()*7)}] ; set y [expr {10*int(rand()*7)}] ; set l [expr {10+10*int(rand()*4)}]
            lappend ws [expr {rand() < 0.5 ? "$x,$y,[expr {$x+$l}],$y" : "$x,$y,$x,[expr {$y+$l}]"}]
        }
        proc steps {ws} {   ;# the unit pieces of all wires
            set o {}
            foreach w $ws {
                lassign [split $w ,] a b c d
                if {$b == $d} { for {set x $a} {$x < $c} {incr x 10} { lappend o "h$x,$b" } } else { for {set y $b} {$y < $d} {incr y 10} { lappend o "v$a,$y" } }
            }
            return $o
        }
        sheet 0 [N {*}$ws] ; xschem trim_wires
        set after [steps [wires]]
        if {[lsort -unique [steps $ws]] ne [lsort -unique $after]} { incr lost }
        if {[llength $after] != [llength [lsort -unique $after]]} { lappend bad $t }
    }
    check "L1 60 sheets of level and upright wires: the same copper" $lost 0
    check "L2 and no piece of it twice" $bad {}
}
group E {
    set f [file normalize [file join $here .. .. xschem_library examples test_ac_xyce.sch]]
    check "E0 the example sheet is there" [file exists $f] 1
    foreach {k d} {1 {20 60} 2 {0 60}} {
        catch {xschem abort_operation} ; xschem set_modify 0 ; xschem clear force ; settings 0
        xschem load $f ; xschem unselect_all
        xschem rebuild_connectivity 0 ; set a [xschem instance_net m3 b]
        xschem select instance m3 ; xschem move_objects {*}$d stretch kissing
        xschem rebuild_connectivity 0
        check "E$k m3 of the example moved by $d: its bulk stays on its net" [xschem instance_net m3 b] $a
    }
}

catch {xschem abort_operation} ; xschem set_modify 0 ; xschem clear force
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else { puts "RESULT: $fail FAILED ($npass passed)" }
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
