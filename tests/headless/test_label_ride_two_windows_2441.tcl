# test_label_ride_two_windows_2441.tcl -- issue 2441
#
# What a move remembers of the nets at its start (for the labels it carries, issues 1831, 2434, 2436) was one
# record for all windows: a drag made in a second window emptied it, and the drag that waited in the first
# one put its label on a crossing, or beside its slanted wire. It is each window's own now
# (xctx->ride_net). And where an end of a slanted wire was the nearest place for a label, a free grid
# point inside that is nearer to its old place is taken (label_ride_settle(), src/move.c).
#
#   W*  two windows (needs a display)       E*  an end or a grid point inside
#
# Run:  tests/headless/run_suites.sh [--nogui] test_label_ride_two_windows_2441
source [file join [file dirname [info script]] scratch.tcl]
set suite_name rider_nets_2441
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
proc on {n} { lassign [at $n] x y ; foreach w [wires] { lassign [split $w ,] a b c d
    if {($c-$a)*($y-$b) == ($d-$b)*($x-$a) && $x >= min($a,$c) && $x <= max($a,$c) && $y >= min($b,$d) && $y <= max($b,$d)} { return 1 } } ; return 0 }

group E {
    foreach m {plain first} {
        # laid -70,-20 to 110,0: the grid point 20,-10 lies inside, 14 from the label's old place, the far end 80
        sheet $m "N 0 0 110 0 {}\n[res R1 0 30][res R2 110 30][lab l1 30 0 OUT]" ; move R1 {-70 -20} stretch
        check "E1 ($m) the free grid point near its old place, not the far end" [list [at l1] [nets R1 P R2 P]] {{20 -10} {OUT OUT}}
        # the same with another net's wire over that point: an end
        sheet $m "N 0 0 110 0 {}\nN 20 -100 20 -5 {}\n[res R1 0 30][res R2 110 30][lab l1 30 0 OUT]" ; move R1 {-70 -20} stretch
        check "E2 ($m) that point taken by another wire: an end of the wire" [list [at l1] [nets R1 P R2 P]] {{110 0} {OUT OUT}}
        # a label near the end that stays: that end, though a grid point lies inside, far off
        sheet $m "N 0 0 60 0 {}\n[res R1 0 30][res R2 60 30][lab l1 50 0 OUT]" ; move R1 {-200 -20} stretch
        check "E3 ($m) a label near the end that stays" [list [at l1] [nets R1 P R2 P]] {{60 0} {OUT OUT}}
    }
}
if {[catch {winfo exists .}] || ![info exists ::has_x] || !$::has_x} {
    puts "skip: W0 to W3, two windows: no display here"
} else { group W {
    update
    set A(cross) "N 0 0 100 0 {}\nN 60 -100 60 100 {}\n[res R1 0 30][res R2 100 30][res R3 60 130][lab l1 20 0 OUT]" ; set D(cross) {40 0}
    set A(slant) "N 0 0 60 0 {}\n[res R1 0 30][res R2 60 30][lab l1 20 0 OUT]" ; set D(slant) {0 -20}
    set B [file join $scratch other.sch] ; set fd [open $B w]
    puts -nonewline $fd "${HEAD}N 0 0 200 0 {}\n[res R1 0 30][res R2 200 30][lab q1 40 0 BB]" ; close $fd
    foreach c {cross slant} { foreach other {none waits ends {is given up}} {
        sheet plain $A($c) ; set w1 [xschem get current_win_path] ; set w2 {}
        if {$other ne {none}} {
            xschem new_schematic create {} $B ; update
            set w2 [xschem get current_win_path]
            check "W0 ($c, $other) a window of its own" [expr {$w2 ne $w1}] 1
            if {$w2 eq $w1} { continue }
            xschem new_schematic switch $w1 ; update
        }
        xschem unselect_all ; xschem select instance R1 ; lassign $D($c) dx dy
        xschem move_objects start 0 0 stretch ; xschem move_objects step [expr {$dx/2}] [expr {$dy/2}]
        if {$w2 ne {}} {
            xschem new_schematic switch $w2 ; xschem unselect_all ; xschem select instance R1
            xschem move_objects start 0 0 stretch ; xschem move_objects step 10 -10
            if {$other eq {ends}} { xschem move_objects end 10 -10 } elseif {$other ne {waits}} { xschem abort_operation }
            xschem new_schematic switch $w1 ; update
        }
        xschem move_objects end $dx $dy ; catch {xschem rebuild_connectivity 0}
        lassign [nets R1 P R2 P] a b
        if {$c eq {cross}} {
            check "W1 a drag waits, the one in the other window: $other: the label beside the crossing, two nets" [list [at l1] $a $b [expr {[nets R3 P] ne $a}]] {{70 0} OUT OUT 1}
        } else {
            check "W2 ...: $other: the label is on its slanted wire" [list [on l1] $a $b] {1 OUT OUT}
        }
        if {$w2 ne {}} {
            xschem new_schematic switch $w2
            if {$other eq {waits}} { xschem move_objects end 0 -20 ; catch {xschem rebuild_connectivity 0}
                check "W3 ($c) and the drag that waited in the other window: its label too" [list [on q1] [nets R1 P R2 P]] {1 {BB BB}} }
            catch {xschem abort_operation} ; xschem set_modify 0
            xschem new_schematic destroy $w2 {} 0 ; xschem new_schematic switch $w1 ; update
        }
    }}
}}

catch {xschem abort_operation} ; xschem set_modify 0 ; xschem clear force
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else { puts "RESULT: $fail FAILED ($npass passed)" }
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
