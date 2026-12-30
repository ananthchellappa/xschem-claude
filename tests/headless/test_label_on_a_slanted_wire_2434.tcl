# test_label_on_a_slanted_wire_2434.tcl -- issue 2434
#
# With wires that may be laid slanted (the stock settings) a device moved with its wires leaves a
# slanted wire, and a net label on that wire was put at the point of it nearest to where the label
# was carried: a place between grid points and, by the rounding, a hair beside the wire or on it
# by chance. Beside it the net lost its name with no word. Now the label stands on a grid
# point of the wire, or where it was, or on the wire's end (label_ride_settle(), src/move.c).
#
#   T*  a table: a label at every place of a wire between two devices, one of them moved to
#       many places: the label on the grid, on the wire, both pins named; after a save and a load
#   P*  where the label goes: a grid point, no grid point, the only one crossed by another net,
#       a free far end, a turned device, a coarser and a finer snap
#   D*  a label dragged along a slanted wire in the connected drag; a slanted wire laid straight
#   O*  what stays: a straight wire, one `u`, a move there and back
#   G*  the pointer: press on the device, drag, release, with `Enable stretch` on
#
# Run:  tests/headless/run_suites.sh [--nogui] test_label_on_a_slanted_wire_2434
source [file join [file dirname [info script]] scratch.tcl]
set suite_name slanted_label_2434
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
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
set ::autosave_backup 0
set ::no_recent_files 1
if {$GUI} {   ;# the places are worked out from the view: the window's own size first
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}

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
# R1 and R2 tied by a wire of 60 between their upper pins, the label l1 on it `lx` from R1
proc two {lx} { return "N 0 0 60 0 {}
C {devices/res.sym} 0 30 0 0 {name=R1 value=1k}
C {devices/res.sym} 60 30 0 0 {name=R2 value=1k}
C {devices/lab_pin.sym} $lx 0 0 0 {name=l1 lab=OUT}
" }
proc num {l} { set o {} ; foreach v $l { lappend o [format %g $v] } ; return $o }
proc at {n} { num [lrange [xschem instance_pin_coord $n name p] 1 2] }
proc net {i p} { return [xschem instance_net $i $p] }
proc nets {} { catch {xschem rebuild_connectivity 0} ; list [net R1 P] [net R2 P] }
proc wires {} {
    set o {}
    for {set i 0} {$i < [xschem get wires]} {incr i} { lappend o [join [num [xschem wire_coord $i]] ,] }
    return [lsort $o]
}
proc move {what d args} { xschem unselect_all ; xschem select instance $what ; xschem move_objects {*}$d {*}$args }
# a second reading of "on a wire", in whole numbers, not the program's own
proc on_wire {x y} {
    for {set i 0} {$i < [xschem get wires]} {incr i} {
        lassign [xschem wire_coord $i] a b c d
        if {$a == $c && $b == $d} continue
        if {($c-$a)*($y-$b) == ($d-$b)*($x-$a) && $x >= min($a,$c) && $x <= max($a,$c) && $y >= min($b,$d) && $y <= max($b,$d)} { return 1 }
    }
    return 0
}
proc on_grid {x y {s 10}} { expr {fmod($x,$s) == 0 && fmod($y,$s) == 0} }

group T {
    foreach door {stretch {stretch kissing}} {
        set n 0 ; set slant 0 ; set offgrid {} ; set offwire {} ; set lost {} ; set later {}
        foreach lx {10 20 30 40 50} { foreach dx {-50 -20 0 10 30} { foreach dy {-70 -40 -20 -10 30} {
            sheet stock [two $lx] ; move R1 [list $dx $dy] {*}$door
            incr n ; if {[wires] eq [list "$dx,$dy,60,0"]} { incr slant }
            lassign [at l1] x y ; set k "$lx:$dx,$dy"
            if {![on_grid $x $y]} { lappend offgrid $k }
            if {![on_wire $x $y]} { lappend offwire $k }
            if {[nets] ne {OUT OUT}} { lappend lost $k }
            if {$n % 5 == 0} {
                xschem saveas [file join $scratch again.sch] schematic ; xschem load [file join $scratch again.sch]
                if {[nets] ne {OUT OUT}} { lappend later $k }
            }
        }}}
        check "T1 ($door) every move of the table was made with a slanted wire" [list $n $slant] {125 125}
        check "T2 ($door) the label is on the grid after each" [llength $offgrid] 0
        check "T3 ($door) and on the wire" [llength $offwire] 0
        check "T4 ($door) and both pins are on OUT" [llength $lost] 0
        check "T5 ($door) also after a save and a load" [llength $later] 0
    }
}

group P {
    sheet stock [two 30] ; move R1 {0 -20} stretch
    check "P1 the wire has one grid point inside it: the label is there" [list [wires] [at l1] [nets]] {0,-20,60,0 {30 -10} {OUT OUT}}
    sheet stock [two 10] ; move R1 {0 -10} stretch
    check "P2 the wire has none: the label is on its nearer end" [list [wires] [at l1] [nets]] {0,-10,60,0 {0 -10} {OUT OUT}}
    sheet stock [two 50] ; move R1 {0 -10} stretch
    check "P3 the same, the other end nearer" [list [at l1] [nets]] {{60 0} {OUT OUT}}
    foreach m {stock slant} { foreach {far d} {{70 60} {-60 -10}  {70 60} {-60 10}} {
        lassign $far x lx
        sheet $m "N 0 0 $x 0 {}\nC {devices/res.sym} 0 30 0 0 {name=R1 value=1k}\nC {devices/res.sym} $x 30 0 0 {name=R2 value=1k}\nC {devices/lab_pin.sym} $lx 0 0 0 {name=l1 lab=OUT}\n"
        move R1 $d stretch
        check "P11 ($m, $d) no grid point, a label near the end that stays does not leap to the moved pin" [list [at l1] [nets]] {{70 0} {OUT OUT}}
    }}
    sheet stock "[two 30]N 30 -100 30 -5 {}\nC {devices/lab_pin.sym} 30 -100 0 0 {name=l2 lab=OTHER}\n"
    move R1 {0 -20} stretch
    check "P4 another net's wire passes over the only grid point: the label is not put there, the nets stay two" \
        [list [expr {[at l1] in {{0 -20} {60 0}}}] [nets] [net l2 p]] {1 {OUT OUT} OTHER}
    sheet stock "N 0 0 60 0 {}\nC {devices/res.sym} 0 30 0 0 {name=R1 value=1k}\nC {devices/lab_pin.sym} 60 0 0 0 {name=l1 lab=OUT}\n"
    move R1 {-20 -30} stretch ; catch {xschem rebuild_connectivity 0}
    check "P5 a label on the wire's free far end stays there" [list [wires] [at l1] [net R1 P]] {-20,-30,60,0 {60 0} OUT}
    sheet stock [two 20] ; xschem select instance R1
    xschem move_objects start 0 30 stretch ; xschem rotate ; xschem move_objects end 0 0
    lassign [at l1] x y
    check "P6 the device turned: a slanted wire, the label on it and on the grid" \
        [list [expr {[wires] ne {0,0,60,0}}] [on_grid $x $y] [on_wire $x $y] [nets]] {1 1 1 {OUT OUT}}
    sheet stock [two 20] ; xschem set cadsnap 5 ; move R1 {0 -15} stretch ; lassign [at l1] x y
    check "P7 a snap of 5: a grid point of 5" [list [at l1] [nets]] {{20 -10} {OUT OUT}}
    xschem set cadsnap 10
    sheet slant [two 20] ; move R1 {0 -20} stretch kissing
    check "P8 fluid editing with wires that may be slanted: made, the label on a grid point" [list [wires] [at l1] [nets]] {0,-20,60,0 {30 -10} {OUT OUT}}
    sheet stock [two 20] ; move R1 {-60 -60} stretch ; lassign [at l1] x y
    check "P9 a wire with several grid points: the label is on one" [list [wires] [on_grid $x $y] [on_wire $x $y]] {-60,-60,60,0 1 1}
}

group D {
    set S "N 0 0 60 -30 {}\nC {devices/res.sym} 0 30 0 0 {name=R1 value=1k}\nC {devices/res.sym} 60 0 0 0 {name=R2 value=1k}\nC {devices/lab_pin.sym} 20 -10 0 0 {name=l1 lab=OUT}\n"
    foreach m {stock user} {
        sheet $m $S ; move l1 {10 0} stretch kissing
        lassign [at l1] x y
        check "D1 ($m) a label dragged beside a slanted wire comes to a grid point of it" [list [wires] [on_grid $x $y] [on_wire $x $y] [nets]] {0,0,60,-30 1 1 {OUT OUT}}
        sheet $m $S ; move l1 {20 -10} stretch kissing
        check "D2 ($m) dragged along it to its next grid point it is there" [list [wires] [at l1] [nets]] {0,0,60,-30 {40 -20} {OUT OUT}}
    }
    # the drag lays the slanted wire straight: the label is on the wire as it lies then
    sheet user "N 0 0 40 -30 {}\nN 40 -30 60 -30 {}\nN 60 -30 110 -70 {}\nC {devices/res.sym} 0 30 0 0 {name=R1 value=1k}\nC {devices/res.sym} 110 -100 0 0 {name=R2 value=1k}
C {devices/lab_pin.sym} 40 -30 0 0 {name=l1 lab=OUT}\nC {devices/lab_pin.sym} 40 -30 0 0 {name=l2 lab=OUT}\nC {devices/lab_pin.sym} 60 -30 1 1 {name=l3 lab=OUT}\n"
    move l2 {-10 50} stretch kissing ; lassign [at l2] x y
    check "D3 a slanted wire that the drag laid straight: the label is on it, on the grid" [list [on_grid $x $y] [on_wire $x $y]] {1 1}
}

group O {
    sheet stock [two 30] ; move R1 {-20 0} stretch
    check "O1 the wire stays straight: the label stays where it is" [list [wires] [at l1] [nets]] {-20,0,60,0 {30 0} {OUT OUT}}
    sheet stock [two 30] ; set w [wires] ; move R1 {0 -10} stretch ; xschem undo
    check "O2 one undo gives the wire and the label back" [list [wires] [at l1] [nets]] [list $w {30 0} {OUT OUT}]
    sheet stock [two 30] ; move R1 {0 -20} stretch ; move R1 {0 20} stretch
    check "O3 there and back: the sheet of before" [list [wires] [at l1] [nets]] [list $w {30 0} {OUT OUT}]
}

proc scr {x y} {
    set xo [xschem get xorigin] ; set yo [xschem get yorigin] ; set zm [xschem get zoom]
    list [expr {int(round(($x+$xo)/$zm))}] [expr {int(round(($y+$yo)/$zm))}]
}
set NOW 100000
proc ev {what sx sy st} {
    if {$::GUI} {
        switch $what {
            move { event generate .drw <Motion> -x $sx -y $sy -state $st -time $::NOW }
            down { event generate .drw <ButtonPress-1> -x $sx -y $sy -state $st -time $::NOW }
            up   { event generate .drw <ButtonRelease-1> -x $sx -y $sy -state [expr {$st | 256}] -time $::NOW }
        }
        update
    } else {
        switch $what {
            move { xschem callback .drw 6 $sx $sy 0 0 0 $st }
            down { xschem callback .drw 4 $sx $sy 0 1 0 $st }
            up   { xschem callback .drw 5 $sx $sy 0 1 0 [expr {$st | 256}] }
        }
    }
    incr ::NOW 20
}
group G {
    foreach {k d} {1 {0 -20} 2 {0 -10} 3 {-50 -40}} {
        sheet stock [two 20] ; set ::enable_stretch 1
        set ::draw_crosshair 0 ; set ::use_cursor_for_selection 0 ; set ::snap_cursor 0
        xschem origin 200 200 0.8 ; update idletasks
        lassign $d dx dy ; incr NOW 2000
        lassign [scr 0 30] sx sy ; ev move $sx $sy 0 ; ev down $sx $sy 0
        for {set i 1} {$i <= 8} {incr i} { lassign [scr [expr {$dx*$i/8.0}] [expr {30+$dy*$i/8.0}]] sx sy ; ev move $sx $sy 256 }
        ev up $sx $sy 0
        lassign [at l1] x y
        check "G$k R1 dragged by $d with the pointer: the wire slanted, the label on it and on the grid, both pins on OUT" \
            [list [wires] [on_grid $x $y] [on_wire $x $y] [nets]] [list "$dx,$dy,60,0" 1 1 {OUT OUT}]
    }
}

catch {xschem abort_operation} ; xschem set_modify 0 ; xschem clear force
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else { puts "RESULT: $fail FAILED ($npass passed)" }
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
