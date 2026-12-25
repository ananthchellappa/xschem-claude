# test_through_wire_stays_and_far_label_stays_2394.tcl -- issue 2394
#
# Two older faults of the move that takes the wires on the pins along.
#
# 1. A pin that stands ON a wire which runs through it (a bus tap on its bus), moved by the door
#    that takes the wires along and adds none (Control-M, Edit > `Move objects stretching attached
#    wires`, a typed `xschem move_objects dx dy stretch`). That door holds the run by both halves.
#    A tap moved ONE grid across its bus, so that its other pin stands on the bus's line: every
#    corner would join the tap's two pins, and the move kept the two halves SLANTED, a chevron,
#    and said nothing. Now that move is refused, the sheet is as it was and the Command window
#    says what to try. Every other move of that door is as it was (also the one that leaves ONE
#    slanted wire at a T: that is another fault).
# 2. A net label on the far end of a wire that a move only stretches (the device on its other end
#    moved along it): the label was put one move's distance along the wire. It stays where it
#    is while that place is on its net.
#
#   B*  the bus tap moved one grid onto its bus: refused, the sheet as it was, the sentence; the
#       other distances and the armed door as before; the refusal switched off
#   T*  a device with its pin on a run, by the door that adds none: across, along, obliquely; one
#       grid and several; plain, thick, a thick and a plain half; both settings of
#       `autotrim_wires`; the next move of the device and of the one beside it (as before)
#   A*  the same moves by the armed door (as before)
#   R*  turned and flipped in place; two devices on the run moved together (as before)
#   L*  the label at the far end of a feed: lengthened, shortened, laid as a corner, turned; a
#       label inside the feed and one on the moved pin; a pin symbol, a no-connect mark and a
#       launcher at the far end; the wire moved whole (the label goes with it)
#   U*  `u` and `U` after each of the two
#   P*  a real pointer and real keys (with a display)
#   G*  the session log's line of the move that adds none (with --logdir)
source [file join [file dirname [info script]] scratch.tcl]
set suite_name through_wire_far_label_2394

set fail 0 ; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name" ; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL" ; incr fail }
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
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
# every sheet of the suite is a named file in the scratch folder; no autosave file beside it
set ::autosave_backup 0
set ::no_recent_files 1
# the settings of the user's form that the move reads (src/cadence_style_rc)
foreach v {cadence_compat fluid_editing orthogonal_wiring autotrim_wires fluid_enforce_invariants
           persistent_command intuitive_interface en_pin_select incremental_select} { set ::$v 1 }
set ::enable_stretch 0 ; set ::infix_interface 0 ; set ::escape_deselects 0

# what the Command window is told, and the status line
if {[llength [info procs ciw_echo]]} { rename ciw_echo ciw_echo_2394 }
proc ciw_echo {line {tag {}}} { lappend ::CIW $line ; return }
set CIW {}
proc refusals {} { set o {} ; foreach l $::CIW { if {[string match {move refused*} $l]} { lappend o $l } } ; return $o }

# the places of the clicks are worked out from the zoom: the window's own size first
if {$GUI} {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}

set HEAD "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}\n"
proc sheet {name body} {
    set f [file join $::scratch $name.sch]
    set fd [open $f w] ; puts -nonewline $fd $::HEAD$body ; close $fd
    catch {xschem abort_operation} ; xschem set_modify 0 ; xschem clear force
    xschem load $f ; xschem unselect_all
    xschem zoom_box -300 -500 700 300 ; update idletasks
    set ::CIW {} ; xschem statusmsg {idle}
    return $f
}
# the wires of the window: x1,y1-x2,y2 from the lower end, T behind a thick one; sorted
proc wl {} {
    set o {}
    for {set i 0} {$i < [xschem get wires]} {incr i} {
        lassign [xschem wire_coord $i] a b c d
        if {$a > $c || ($a == $c && $b > $d)} { lassign [list $c $d $a $b] a b c d }
        lappend o [format {%g,%g-%g,%g%s} $a $b $c $d [expr {[string match *bus=* [xschem getprop wire $i]] ? {T} : {}}]]
    }
    return [lsort $o]
}
proc slanted {} {
    set n 0
    for {set i 0} {$i < [xschem get wires]} {incr i} { lassign [xschem wire_coord $i] a b c d ; if {$a != $c && $b != $d} { incr n } }
    return $n
}
# wire ends that rest on the inside of another wire (a tie by touch, no joint)
proc resting {} {
    set n 0 ; set W {}
    for {set i 0} {$i < [xschem get wires]} {incr i} { lappend W [xschem wire_coord $i] }
    foreach w $W {
        lassign $w a b c d
        foreach {x y} [list $a $b $c $d] {
            foreach v $W {
                lassign $v p q r s
                if {($x == $p && $y == $q) || ($x == $r && $y == $s)} continue
                if {$p == $r && $x == $p && $y > min($q,$s) && $y < max($q,$s)} { incr n }
                if {$q == $s && $y == $q && $x > min($p,$r) && $x < max($p,$r)} { incr n }
            }
        }
    }
    return $n
}
# is the line from x1,y to x2,y covered end to end by wires that lie in it (the run is whole and straight)
proc run_h {y x1 x2} {
    set iv {}
    for {set i 0} {$i < [xschem get wires]} {incr i} {
        lassign [xschem wire_coord $i] a b c d
        if {$b == $y && $d == $y} { lappend iv [list [expr {min($a,$c)}] [expr {max($a,$c)}]] }
    }
    set at $x1
    foreach v [lsort -real -index 0 $iv] { lassign $v lo hi ; if {$lo <= $at && $hi > $at} { set at $hi } }
    return [expr {$at >= $x2}]
}
# wires that do not lie in the line y and have an end on it between x1 and x2 (what hangs on the run)
proc hung {y x1 x2} {
    set n 0
    for {set i 0} {$i < [xschem get wires]} {incr i} {
        lassign [xschem wire_coord $i] a b c d
        if {$b == $y && $d == $y} continue
        if {($b == $y && $a > $x1 && $a < $x2) || ($d == $y && $c > $x1 && $c < $x2)} { incr n }
    }
    return $n
}
# the net of every named pin as the netlist names it
proc nets {pins} {
    set o {} ; catch {xschem rebuild_connectivity 0}
    foreach {i p} $pins { if {[catch {set n [xschem instance_net $i $p]} e]} { set n ERR } ; lappend o $i.$p=$n }
    return $o
}
proc at {nm} { if {[catch {xschem instance_coord $nm} c]} { return GONE } ; return [lrange $c 2 5] }
proc xy {nm} { lrange [at $nm] 0 1 }
proc tidy {} { catch {xschem abort_operation} ; xschem unselect_all ; xschem set_modify 0 }
# the keys and the pointer as the window gets them
proc scr {x y} {
    set xo [xschem get xorigin] ; set yo [xschem get yorigin] ; set zm [xschem get zoom]
    list [expr {int(round(($x + $xo) / $zm))}] [expr {int(round(($y + $yo) / $zm))}]
}
set LAST {400 300}
proc key {k {st 0}} { lassign $::LAST mx my ; xschem callback .drw 2 $mx $my $k 0 0 $st ; update idletasks }
proc press {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 6 $sx $sy 0 0 0 0 ; xschem callback .drw 4 $sx $sy 0 1 0 0 }
proc release {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 5 $sx $sy 0 1 0 256 ; update idletasks }
proc hover {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy] ; xschem callback .drw 6 $sx $sy 0 0 0 0 }
proc motion {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy] ; xschem callback .drw 6 $sx $sy 0 0 0 256 }
proc clickat {x y} { press $x $y ; release $x $y }
proc esc {} { key 65307 }
# the move by its key: the pointer on the device, `m`, the pointer taken dx dy away, a click
proc mkeyby {x y dx dy} {
    hover $x $y ; key 109
    hover [expr {$x + $dx / 2}] [expr {$y + $dy / 2}] ; hover [expr {$x + $dx}] [expr {$y + $dy}]
    clickat [expr {$x + $dx}] [expr {$y + $dy}]
}
# Control-M: the key, the click that takes the move up, the pointer taken dx dy away, a click
proc ctmby {x y dx dy} {
    hover $x $y ; key 109 4
    if {!([xschem get ui_state] & 32)} { clickat $x $y }
    hover [expr {$x + $dx / 2}] [expr {$y + $dy / 2}] ; hover [expr {$x + $dx}] [expr {$y + $dy}]
    clickat [expr {$x + $dx}] [expr {$y + $dy}]
}
proc dragby {x y dx dy} {
    press $x $y
    set n [expr {max(abs($dx), abs($dy)) / 10}] ; if {$n < 1} { set n 1 }
    for {set i 1} {$i <= $n} {incr i} { motion [expr {$x + $dx * $i / $n}] [expr {$y + $dy * $i / $n}] }
    release [expr {$x + $dx}] [expr {$y + $dy}]
}

# ---------------------------------------------------------------- the sheets
# R1: its pin P on the run at 200,0; its pin M on a wire down to the label Z. R3 beside it: its pin P on
# the run's END at 400,0. The label A on the run's other end.
proc through {kind {pair 0}} {
    set run [dict get {plain "N 0 0 400 0 {}\n" thick "N 0 0 400 0 {bus=true}\n" mixed "N 0 0 200 0 {}\nN 200 0 400 0 {bus=true}\n"} $kind]
    set b $run
    append b "C {devices/res.sym} 200 30 0 0 {name=R1 value=1k}\nN 200 60 200 120 {}\nC {devices/lab_pin.sym} 200 120 0 0 {name=lz lab=Z}\n"
    append b "C {devices/lab_pin.sym} 0 0 0 0 {name=la lab=A}\n"
    append b "C {devices/res.sym} 400 30 0 0 {name=R3 value=1k}\nN 400 60 400 120 {}\nC {devices/lab_pin.sym} 400 120 0 0 {name=lb lab=B}\n"
    if {$pair} { append b "C {devices/res.sym} 280 30 0 0 {name=R2 value=1k}\nN 280 60 280 120 {}\nC {devices/lab_pin.sym} 280 120 0 0 {name=ly lab=Y}\n" }
    sheet through_$kind $b
}
set TPINS {R1 P R1 M R3 P R3 M}
set TNETS {R1.P=A R1.M=Z R3.P=A R3.M=B}
# three bus taps side by side on their bus (the shape of the example sheet where the fault was met): the
# middle one's bus pin at 370,-300, its tap pin at 360,-290 with a labelled wire down to R1
proc tapsheet {} {
    set b "N 210 -300 760 -300 {bus=true lab=Z\[6:0\]}\nC {devices/lab_pin.sym} 760 -300 0 1 {name=l9 lab=Z\[6:0\]}\n"
    foreach {nm x i} {l2 290 1 l3 370 2 l4 450 3} {
        append b "C {devices/bus_tap.sym} $x -300 3 1 {name=$nm lab=\[$i\]}\nN [expr {$x - 10}] -290 [expr {$x - 10}] -130 {lab=Z\[$i\]}\n"
    }
    append b "C {devices/res.sym} 360 -100 0 0 {name=R1 value=1k}\nN 360 -70 360 -20 {}\nC {devices/lab_pin.sym} 360 -20 0 0 {name=lg lab=G}\n"
    sheet tap $b
    xschem zoom_box 100 -500 900 100 ; update idletasks
}
# the feed: the label A on its far end at 0,0, R1's pin P on its other end at 300,0
proc feed {{more {}} {run "N 0 0 300 0 {}\n"}} {
    set b $run
    append b "C {devices/lab_pin.sym} 0 0 0 0 {name=l1 lab=A}\n"
    append b "C {devices/res.sym} 300 30 0 0 {name=R1 value=1k}\nN 300 60 300 120 {}\nC {devices/lab_pin.sym} 300 120 0 0 {name=l2 lab=Z}\n"
    append b $more
    sheet feed $b
}

# ---------------------------------------------------------------- T: the door that adds none
# one move of R1 by `xschem move_objects dx dy stretch`; what is read after it
proc tmove {dx dy {door stretch}} {
    xschem select instance R1 ; xschem move_objects $dx $dy {*}$door ; xschem unselect_all
}
proc tread {} { list [xy R1] [nets $::TPINS] [slanted] }
group T {
    foreach at {1 0} {
        foreach kind {plain thick mixed} {
            set ::autotrim_wires $at
            set s "(`autotrim_wires` $at, a $kind run)"
            foreach {tag dx dy words} {
                U1 0 -10 {one grid across, away from the device's body}
                U4 0 -40 {four grids across}
                D1 0 10 {one grid across, the other way}
                D4 0 40 {four grids across, the other way}
                R1 10 0 {one grid along the run}
                R6 60 0 {six grids along the run}
                L5 -50 0 {five grids along the run, the other way}
                DG 30 -20 {obliquely, 30 along and 20 across}
                DD 30 20 {obliquely the other way}
            } {
                through $kind ; set w0 [wl]
                tmove $dx $dy
                # with the tidy off a plain or thick run is ONE wire with no end at the pin: this door
                # takes nothing there, and a move off the run's line is refused, as before
                if {!$at && $kind ne {mixed} && $dy != 0} {
                    check "C2394-T-$tag-$kind-a$at $s the pin on the run moved $words by the door that adds none: the run has no end at the pin, the move would take the pin off its net: REFUSED as before, the device where it was, the wires as they were" \
                        [list [xy R1] [expr {[wl] eq $w0}] [nets $::TPINS]] [list {200 30} 1 $::TNETS]
                    continue
                }
                check "C2394-T-$tag-$kind-a$at $s the pin on the run moved $words by the door that adds none: made, the device is there, every pin on the net it was on, no slanted wire" \
                    [tread] [list [list [expr {200 + $dx}] [expr {30 + $dy}]] $::TNETS 0]
                if {$dy == 0} {
                    check "C2394-T-$tag-$kind-a$at-none $s ... the run is whole and straight from end to end and nothing hangs on it: no piece was added" \
                        [list [run_h 0 0 400] [hung 0 0 400]] {1 0}
                }
                # the NEXT move: the same device again, and the device beside it. (Not four grids
                # across twice: that lays the device's other feed over the joint, a short by the
                # sheet's own shape, refused by every door.)
                if {$tag ne {U4}} {
                    tmove $dx $dy
                    check "C2394-T-$tag-$kind-a$at-again $s ... the same move once more is made: the device is there, every pin on its net, no slanted wire" \
                        [tread] [list [list [expr {200 + 2 * $dx}] [expr {30 + 2 * $dy}]] $::TNETS 0]
                }
                through $kind
                tmove $dx $dy
                xschem select instance R3 ; xschem move_objects 0 -40 stretch ; xschem unselect_all
                check "C2394-T-$tag-$kind-a$at-beside $s ... the device beside it, on the run's end, moved four grids across after it: made, every pin on its net" \
                    [list [xy R3] [nets $::TPINS]] [list {400 -10} $::TNETS]
            }
            tidy
        }
    }
    set ::autotrim_wires 1
    # ONE slanted wire is not what this issue refuses: a bar with a stem at its middle (a T), the
    # resistor on the bar's end moved along the bar. The short straight piece at the moved pin
    # slants the bar's half there (another fault, with its own issue); the move is made as before.
    foreach {tag bar} {plain "N 0 0 100 0 {}\nN 100 0 200 0 {}\n" thick "N 0 0 100 0 {bus=true}\nN 100 0 200 0 {}\n"} {
        sheet tee_$tag "${bar}N 100 -80 100 0 {}\nC {devices/lab_pin.sym} 0 0 0 0 {name=l1 lab=A}\nC {devices/res.sym} 200 30 0 0 {name=R1 value=1k}\nC {devices/lab_pin.sym} 200 60 0 0 {name=l2 lab=Z}\n"
        tmove 60 0
        check "C2394-T-TEE-$tag a bar ($tag left half) with a stem at its middle, the resistor on the bar's end moved 60 along the bar by the door that adds none: MADE as before (the resistor is there, its pin on the bar's net), whatever the piece at the T looks like: one slanted wire is not refused here" \
            [list [xy R1] [nets {R1 P}]] [list {260 30} {R1.P=A}]
    }
}

# ---------------------------------------------------------------- A: the armed door, as before
group A {
    foreach at {1 0} {
        foreach kind {plain thick} {
            set ::autotrim_wires $at
            foreach {tag dx dy} {U1 0 -10 U4 0 -40 D1 0 10 R6 60 0 DG 30 -20} {
                # not the oblique move over a thick run with the tidy off: the armed door's piece is a plain
                # one, and there it is laid into a thick detour and the run loses the stretch between the old
                # place and the new (as before this issue; the thick-and-plain limit of issue 2390)
                if {$kind eq {thick} && !$at && $dx != 0 && $dy != 0} continue
                through $kind
                tmove $dx $dy {kissing stretch}
                check "C2394-A-$tag-$kind-a$at (`autotrim_wires` $at, a $kind run) the same move by the armed door (as the key `m` and the plain drag make it): the device is there, every pin on its net, the run whole and straight, no slanted wire, no end resting on the inside of a wire" \
                    [list [xy R1] [nets $::TPINS] [run_h 0 0 400] [slanted] [resting]] [list [list [expr {200 + $dx}] [expr {30 + $dy}]] $::TNETS 1 0 0]
            }
            tidy
        }
    }
    set ::autotrim_wires 1
}

# ---------------------------------------------------------------- B: the bus tap moved onto its bus
set BPINS {l2 tap l2 bus l3 tap l3 bus l4 tap l4 bus R1 P R1 M}
group B {
    foreach at {1 0} {
        set ::autotrim_wires $at
        tapsheet
        set n0 [nets $BPINS] ; set w0 [wl] ; set a0 [at l3]
        foreach {door words} {stretch {the door that adds none} {kissing stretch} {the armed door}} {
            set dn [expr {$door eq {stretch} ? {S} : {K}}]
            tapsheet
            xschem select instance l3 ; xschem move_objects 0 -10 {*}$door ; xschem unselect_all
            check "C2394-B1-$dn-a$at (`autotrim_wires` $at) three bus taps side by side on their bus; the middle one moved ONE grid across the bus, so that its tap pin would stand on the bus's own line, by $words: REFUSED: the tap where it was, the wires as they were, every pin on its net, NO SLANTED WIRE" \
                [list [at l3] [expr {[wl] eq $w0}] [expr {[nets $BPINS] eq $n0}] [slanted]] [list $a0 1 1 0]
            if {$GUI} {
                # which sentence: the slanted wire is the reason only where nothing else is (the door
                # that adds none with the tidy on); the armed door's stub would join the tap's pins,
                # and with the tidy off the door that adds none takes no wire at the pin
                set pat [expr {$dn eq {S} && $at ? {move refused: a wire would be left slanted* -- schematic left unchanged *another distance*} : {move refused: would * -- schematic left unchanged *another distance*}}]
                check "C2394-B2-$dn-a$at ... and the refusal is said once in the Command window, with what to try (another distance, the move without its wires)[expr {$dn eq {S} && $at ? {: `a wire would be left slanted`, and the status line says so} : {}}]" \
                    [list [llength [refusals]] [string match $pat [lindex [refusals] 0]] [string match {*without its wires*} [lindex [refusals] 0]]] {1 1 1}
            } else {
                puts "skip: C2394-B2-$dn-a$at the refusal's sentence in the Command window -- no display: the sentence is said where a window is; the row runs on the display arm"
            }
            # what the sentence names: another distance
            tapsheet
            xschem select instance l3 ; xschem move_objects 0 -20 {*}$door ; xschem unselect_all
            if {$dn eq {S} && !$at} {
                check "C2394-B3-$dn-a$at ... another distance (two grids across) by $words with the tidy off: no wire ends at the pin, refused as before, the sheet as it was" \
                    [list [at l3] [expr {[wl] eq $w0}] [slanted]] [list $a0 1 0]
            } else {
                check "C2394-B3-$dn-a$at ... another distance (two grids across, the tap pin past the bus) by $words: made, every pin on its net, no slanted wire" \
                    [list [xy l3] [expr {[nets $BPINS] eq $n0}] [slanted]] [list {370 -320} 1 0]
            }
        }
        if {$at} {
            tapsheet
            xschem select instance l3 ; xschem move_objects 0 10 stretch ; xschem unselect_all
            check "C2394-B4-a$at (`autotrim_wires` $at) the tap moved one grid across the OTHER way (its tap pin away from the bus) by the door that adds none: made, every pin on its net, no slanted wire" \
                [list [xy l3] [expr {[nets $BPINS] eq $n0}] [slanted]] [list {370 -290} 1 0]
        }
        tapsheet
        xschem select instance l3 ; xschem move_objects 30 0 stretch ; xschem unselect_all
        check "C2394-B5-a$at (`autotrim_wires` $at) the tap moved three grids ALONG the bus by the door that adds none: made, the bus whole and straight, nothing added to it, every pin on its net, no slanted wire" \
            [list [xy l3] [expr {[nets $BPINS] eq $n0}] [run_h -300 210 760] [slanted]] [list {400 -300} 1 1 0]
        tidy
    }
    set ::autotrim_wires 1
    # the move without its wires, which the sentence names too
    tapsheet
    set n0 [nets $BPINS] ; set w0 [wl] ; set a0 [at l3]
    xschem select instance l3 ; xschem move_objects 0 -10 ; xschem unselect_all
    check "C2394-B6 the same one grid by the move WITHOUT its wires (Edit > Move objects): made, the tap is there, the bus whole and straight where it lay, no slanted wire" \
        [list [xy l3] [run_h -300 210 760] [slanted]] [list {370 -310} 1 0]
    # the refused move leaves nothing to take back, and the sheet is not marked changed by it
    tapsheet ; xschem set_modify 0
    xschem select instance l3 ; xschem move_objects 0 -10 stretch ; xschem unselect_all
    set m1 [xschem get modified]
    xschem undo
    check "C2394-B7 the refused move leaves the sheet unchanged for the title too (not marked modified), and `u` after it finds nothing of it to take back: the wires as they were" \
        [list $m1 [expr {[wl] eq $w0}] [at l3]] [list 0 1 $a0]
    # with the refusal switched off the move is made, as that setting asks
    set ::fluid_enforce_invariants 0
    tapsheet
    xschem select instance l3 ; xschem move_objects 0 -10 stretch ; xschem unselect_all
    check "C2394-B8 (`fluid_enforce_invariants` 0: the refusal switched off) the same move by the door that adds none: made as before, the tap is there, every pin on its net" \
        [list [xy l3] [expr {[nets $BPINS] eq $n0}]] [list {370 -310} 1]
    set ::fluid_enforce_invariants 1
    tidy
}

# ---------------------------------------------------------------- R: turned, flipped, a pair
group R {
    foreach {door dn} {{kissing stretch} K stretch S} {
        foreach {tag rot flip words} {ROT 1 0 {turned a quarter in place} FLIP 0 1 {flipped in place}} {
            through plain
            xschem select instance R1 ; xschem move_objects 0 0 $rot $flip -anchor 200 30 {*}$door ; xschem unselect_all
            check "C2394-R-$tag-$dn the device with its pin on the run, $words about its own middle ([expr {$dn eq {S} ? {the door that adds none} : {the armed door}}]): every pin on its net, no slanted wire" \
                [list [nets $::TPINS] [slanted]] [list $::TNETS 0]
        }
        foreach {tag dx dy} {U4 0 -40 R6 60 0 DG 30 -20} {
            through plain 1
            xschem select instance R1 ; xschem select instance R2 ; xschem move_objects $dx $dy {*}$door ; xschem unselect_all
            check "C2394-R-PAIR$tag-$dn two devices with a pin each on the run, picked together and moved by $dx $dy ([expr {$dn eq {S} ? {the door that adds none} : {the armed door}}]): both are there, every pin on its net, no slanted wire" \
                [list [xy R1] [xy R2] [nets {R1 P R1 M R2 P R2 M R3 P R3 M}] [slanted]] \
                [list [list [expr {200 + $dx}] [expr {30 + $dy}]] [list [expr {280 + $dx}] [expr {30 + $dy}]] {R1.P=A R1.M=Z R2.P=A R2.M=Y R3.P=A R3.M=B} 0]
        }
    }
    tidy
}

# ---------------------------------------------------------------- L: the label at the far end of a feed
set LPINS {R1 P R1 M}
set LNETS {R1.P=A R1.M=Z}
group L {
    feed ; hover 300 30 ; clickat 300 30 ; mkeyby 300 30 60 0 ; tidy
    check "C2394-L1 (the user's keys) a feed from a net label to a resistor's pin; a click on the resistor, `m`, the pointer taken 60 along the feed, a click: the resistor is there, the feed is 60 longer, THE LABEL IS WHERE IT STOOD, on the feed's far end, as it was turned; every pin on its net" \
        [list [xy R1] [expr {{0,0-360,0} in [wl]}] [at l1] [nets $LPINS]] [list {360 30} 1 {0 0 0 0} $LNETS]
    feed ; dragby 300 30 60 0 ; tidy
    check "C2394-L2 (the user's keys) the same by a plain drag of the resistor: the label is where it stood" \
        [list [xy R1] [at l1] [nets $LPINS]] [list {360 30} {0 0 0 0} $LNETS]
    foreach {door dn} {{kissing stretch} K stretch S} {
        feed ; tmove 60 0 $door
        check "C2394-L3-$dn the same by the line `xschem move_objects 60 0 $door`: the label is where it stood" \
            [list [xy R1] [at l1] [nets $LPINS]] [list {360 30} {0 0 0 0} $LNETS]
        feed ; tmove -60 0 $door
        check "C2394-L4-$dn the resistor moved 60 TOWARD the label (the feed shortened), `$door`: the label is where it stood" \
            [list [xy R1] [at l1] [nets $LPINS]] [list {240 30} {0 0 0 0} $LNETS]
        feed ; tmove 0 -40 $door
        check "C2394-L5-$dn the resistor moved 40 across the feed (the feed laid as a corner), `$door`: the label is on its net and no pin left its net" \
            [list [xy R1] [nets $LPINS] [expr {[xschem instance_net l1 p] eq {A}}]] [list {300 -10} $LNETS 1]
        feed ; tmove 30 -20 $door
        check "C2394-L12-$dn the resistor moved OBLIQUELY (30 along the feed and 20 across), `$door`: the label on the far end is where it stood (as before), every pin on its net" \
            [list [xy R1] [at l1] [nets $LPINS]] [list {330 10} {0 0 0 0} $LNETS]
        feed ; set ::orthogonal_wiring 0 ; tmove 0 -40 $door ; set ::orthogonal_wiring 1
        check "C2394-L13-$dn wires not laid at right angles (`orthogonal_wiring` off), the resistor moved 40 across the feed, `$door`: the feed stays and a piece goes from its end up to the pin; the label is where it stood, on the feed's far end (before this issue it was carried the feed's whole length and up that piece, onto the resistor's pin at 300,-40)" \
            [list [xy R1] [wl] [at l1] [nets $LPINS]] [list {300 -10} {0,0-300,0 300,-40-300,0 300,20-300,120} {0 0 0 0} $LNETS]
        feed "C {devices/lab_pin.sym} 300 -20 0 0 {name=lq1 lab=Q}\nC {devices/lab_pin.sym} 100 -40 0 0 {name=lq2 lab=Q2}\n" ; tmove 0 -40 $door
        check "C2394-L14-$dn a control: a label of another net stands in the way of each of the two corners, the resistor moved 40 across the feed, `$door`: the move is refused as it was before this issue, the sheet as it was, the label on the feed's far end where it stood" \
            [list [xy R1] [wl] [at l1] [nets $LPINS]] [list {300 30} {0,0-300,0 300,60-300,120} {0 0 0 0} $LNETS]
        feed ; xschem select instance R1 ; xschem move_objects 0 0 1 0 -anchor 300 0 {*}$door ; xschem unselect_all
        check "C2394-L6-$dn the resistor turned a quarter about its pin on the feed, `$door`: the label on the far end is where it stood and AS IT WAS TURNED" \
            [list [at l1] [nets $LPINS]] [list {0 0 0 0} $LNETS]
        feed "C {devices/lab_pin.sym} 150 0 0 0 {name=l5 lab=A}\n" ; tmove 60 0 $door
        check "C2394-L7-$dn a second label INSIDE the feed, the resistor moved 60 along it, `$door`: that label is where it stood too (its place is still on its net)" \
            [list [at l5] [at l1] [nets $LPINS]] [list {150 0 0 0} {0 0 0 0} $LNETS]
    }
    # a label that stands on the moved pin (the feed's held end) goes with the pin, as before
    feed "C {devices/lab_pin.sym} 300 0 0 0 {name=l6 lab=A}\n" ; tmove 60 0 {kissing stretch}
    check "C2394-L8 a label ON the resistor's pin, where the feed ends; the resistor moved 60 along the feed by the armed door: that label went with the pin (as before), the one on the far end is where it stood" \
        [list [xy l6] [at l1] [nets $LPINS]] [list {360 0} {0 0 0 0} $LNETS]
    # the family at a feed's far end: a pin of the sheet, a no-connect mark, a launcher
    foreach {sym nm words} {ipin.sym p1 {a pin of the sheet} noconn.sym n1 {a no-connect mark} launcher.sym h1 {a launcher}} {
        feed "C {devices/$sym} 0 0 0 0 {name=$nm lab=A}\n" ; tmove 60 0 {kissing stretch}
        check "C2394-L9-$nm $words on the feed's far end, the resistor moved 60 along the feed by the armed door: it is where it stood, and so is the label" \
            [list [at $nm] [at l1]] [list {0 0 0 0} {0 0 0 0}]
    }
    # the wire moved WHOLE takes its label along (the rule of the label ride, kept)
    feed
    for {set i 0} {$i < [xschem get wires]} {incr i} { if {[xschem wire_coord $i] eq {0 0 300 0}} { xschem select wire $i } }
    xschem move_objects 0 -50 ; xschem unselect_all
    check "C2394-L10 the feed itself picked and moved 50 up (the whole wire is carried): its label goes with it, as before" \
        [xy l1] {0 -50}
    # a thick piece in the run: the label stood still there before, and does
    feed {} "N 0 0 150 0 {}\nN 150 0 300 0 {bus=true}\n" ; tmove 60 0 {kissing stretch}
    check "C2394-L11 the feed's half on the resistor thick: the resistor moved 60 along it by the armed door: the label is where it stood (as before)" \
        [list [at l1] [nets $LPINS]] [list {0 0 0 0} $LNETS]
    tidy
}

# ---------------------------------------------------------------- U: undo and redo
group U {
    set f [through plain]
    set w0 [wl] ; set a0 [at R1]
    tmove 30 -20 ; set w1 [wl] ; set a1 [at R1]
    xschem undo ; set r [list [expr {[wl] eq $w0}] [at R1]]
    xschem redo ; lappend r [expr {[wl] eq $w1}] [at R1]
    xschem undo ; xschem undo ; lappend r [expr {[wl] eq $w0}] [at R1]
    check "C2394-U1 the pin on the run moved obliquely by the door that adds none; `u`: the sheet as before the move (the run, the device); `U`: the move again; `u` twice: one step was made, the sheet as before" \
        $r [list 1 $a0 1 $a1 1 $a0]
    tidy
    feed ; set w0 [wl]
    tmove 60 0 {kissing stretch} ; set w1 [wl]
    xschem undo ; set r [list [expr {[wl] eq $w0}] [at l1] [xy R1]]
    xschem redo ; lappend r [expr {[wl] eq $w1}] [at l1] [xy R1]
    check "C2394-U2 the resistor moved 60 along its feed; `u`: the feed, the label and the resistor as before; `U`: the move again, the label where it stood" \
        $r [list 1 {0 0 0 0} {300 30} 1 {0 0 0 0} {360 30}]
    # a move given up takes its short wire out again
    through plain ; set w0 [wl] ; set n0 [xschem get wires]
    xschem select instance R1 ; xschem move_objects stretch
    if {!([xschem get ui_state] & 32)} { hover 200 30 ; clickat 200 30 }
    hover 230 10 ; set mid [xschem get ui_state]
    esc ; esc
    check "C2394-U3 the device picked, the door that adds none chosen, the pointer taken away, Escape: no move under way, the wires as they were, the device where it was" \
        [list [expr {([xschem get ui_state] & 32) != 0}] [expr {[wl] eq $w0}] [xy R1]] [list 0 1 {200 30}]
    tidy
}

# ---------------------------------------------------------------- P: a real pointer and real keys
set RK [file join $here real_keys.py]
proc rk {args} {
    set ::rk_done 0 ; set ::rk_out {}
    set fd [open "|python3 [list $::RK] $::env(DISPLAY) run $args 2>@1" r]
    fconfigure $fd -blocking 0
    fileevent $fd readable [list apply {{fd} { append ::rk_out [read $fd] ; if {[eof $fd]} { catch {close $fd} ; set ::rk_done 1 } }} $fd]
    set t [after 20000 {set ::rk_done 2}]
    vwait ::rk_done ; after cancel $t
    update ; after 120 ; update
    return $::rk_done
}
proc rootpt {x y} { lassign [scr $x $y] sx sy ; list [expr {[winfo rootx .drw] + $sx}] [expr {[winfo rooty .drw] + $sy}] }
proc real {} {
    if {!$::GUI} { return {no display} }
    if {![info exists ::env(DISPLAY)] || [catch {exec python3 $::RK $::env(DISPLAY) probe} probe] || ![string match {real_keys: ok*} $probe]} {
        return "no real pointer here ([expr {[info exists probe] ? [string range $probe 0 80] : {no DISPLAY}}])"
    }
    return {}
}
# the pointer on a place, a real key chord, the click that takes the move up where it waits for one,
# the pointer dx dy away, a click
proc realmove {chord x y dx dy} {
    lassign [rootpt $x $y] ax ay ; lassign [rootpt [expr {$x + $dx / 2.0}] [expr {$y + $dy / 2.0}]] bx by
    lassign [rootpt [expr {$x + $dx}] [expr {$y + $dy}]] cx cy
    rk m:[expr {$ax + 4}],[expr {$ay + 4}] m:$ax,$ay w:250 k:$chord w:250
    if {!([xschem get ui_state] & 32)} { rk bd:1 w:50 bu:1 w:200 }
    rk m:$bx,$by w:60 m:$cx,$cy w:150 bd:1 w:50 bu:1 w:300
    if {[xschem get ui_state] & 32} { esc }
}
group P {
    set why [real]
    if {$why ne {}} {
        puts "skip: C2394-P1 to C2394-P3 the two faults by a real pointer and real keys -- $why; the rows run on the display arm"
    } else {
        raise . ; focus -force .drw ; update ; after 200 ; update
        feed ; xschem zoom_box -100 -300 700 300 ; update ; after 100 ; update
        lassign [rootpt 300 30] ax ay
        rk m:[expr {$ax + 4}],[expr {$ay + 4}] m:$ax,$ay w:200 bd:1 w:60 bu:1 w:250
        set picked [xschem get lastsel]
        realmove m 300 30 60 0
        tidy
        check "C2394-P1 (a real pointer, the real key) the feed from a net label to a resistor's pin; a click of the X server's own pointer on the resistor, the key `m`, the pointer taken 60 along the feed, a click: the resistor is picked and there, the feed 60 longer, the label where it stood" \
            [list $picked [xy R1] [expr {{0,0-360,0} in [wl]}] [at l1] [nets $LPINS]] [list 1 {360 30} 1 {0 0 0 0} $LNETS]
        tapsheet ; xschem zoom_box 200 -420 600 -120 ; update ; after 100 ; update
        set n0 [nets $BPINS] ; set w0 [wl] ; set a0 [at l3]
        xschem select instance l3 ; update
        set ::CIW {}
        realmove Control_L+m 365 -295 0 -10
        tidy
        check "C2394-P2 (a real pointer, real keys) the middle bus tap, picked; the pointer on it, Control and m, the click that takes it up, the pointer taken one grid across onto the bus's side, a click: REFUSED, said once: the tap where it was, the wires as they were, every pin on its net, no slanted wire" \
            [list [at l3] [expr {[wl] eq $w0}] [expr {[nets $BPINS] eq $n0}] [slanted] [llength [refusals]]] [list $a0 1 1 0 1]
        through plain ; xschem zoom_box 0 -200 400 200 ; update ; after 100 ; update
        xschem select instance R1 ; update
        realmove Control_L+m 200 30 30 -20
        tidy
        check "C2394-P3 (a real pointer, real keys) the device with its pin on the run, picked; Control and m, the click, the pointer taken 30 along and 20 across, a click: made as before, the device is there, every pin on its net, no slanted wire" \
            [tread] [list {230 10} $::TNETS 0]
    }
}

# ---------------------------------------------------------------- G: the session log's line
proc logfile {} { if {[catch {xschem get actionlog_filename} f]} { return {} } ; return $f }
proc logsize {} { set f [logfile] ; if {$f eq {} || ![file exists $f]} { return 0 } ; file size $f }
proc loggained {n0} {
    set f [logfile] ; if {$f eq {} || ![file exists $f]} { return {} }
    set fd [open $f r] ; seek $fd $n0 ; set t [read $fd] ; close $fd
    set o {}
    foreach l [split [string trimright $t \n] \n] { if {$l ne {} && ![string match {#*} $l]} { lappend o $l } }
    return $o
}
group G {
    if {[logfile] eq {} || ![file exists [logfile]]} {
        puts "skip: C2394-G1 the session log's line of the move that adds none, given again -- the log is off here (--nolog); the row runs with --logdir and on the display lane of the full regression"
    } else {
        through plain
        xschem select instance R1 ; update idletasks
        set n0 [logsize]
        ctmby 200 30 30 -20
        set made [list [xy R1] [wl]]
        set ln {} ; foreach l [loggained $n0] { if {[string match {xschem move_objects *} $l]} { set ln $l } }
        tidy
        # the line given again on the sheet as it was
        through plain
        xschem select instance R1
        set rc [catch {uplevel #0 $ln} e]
        xschem unselect_all
        check "C2394-G1 (the session log) the device with its pin on the run moved obliquely by Control-M, a click, the pointer, a click: its line carries `stretch` and no `kissing`; the line given again on the sheet as it was makes the same sheet" \
            [list [string match {xschem move_objects 30 -20 *stretch*} $ln] [string match {*kissing*} $ln] $rc [expr {[list [xy R1] [wl]] eq $made}]] {1 0 0 1}
        tidy
    }
}

rename ciw_echo {}
if {[llength [info procs ciw_echo_2394]]} { rename ciw_echo_2394 ciw_echo }
xschem set_modify 0 ; xschem clear force
check "C2394-E1 nothing of the suite is left beside its sheets (no autosave file)" \
    [lsort [glob -nocomplain -directory $scratch -tails *~*]] {}
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
