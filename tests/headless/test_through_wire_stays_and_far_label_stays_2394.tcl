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
#    Where no window is, the refusal is one line on the standard error, and a script reads
#    `fluid_last_move_net_change` 3 after it.
#    A move that TURNS or FLIPS what was picked (one device or several, in place or in hand) is
#    not refused for a slanted wire: it is made with the wires the move's last resort leaves.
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
#   O*  one device, two and three, on one run, at wire ends, at a corner, at a T's stem, bus
#       taps: flipped, turned a quarter, turned half round, mirrored top to bottom, in place and
#       in hand: made as with the refusal switched off, nothing said
#   N*  the refusal in an xschem of its own with no display: the standard error, the variable;
#       a turn there: made, no line
#   Z*  the X server's pointer is out of the window when the suite ends (with a display)
#   L*  the label at the far end of a feed: lengthened, shortened, laid as a corner, turned; a
#       label inside the feed and one on the moved pin; a pin symbol, a no-connect mark and a
#       launcher at the far end; the wire moved whole (the label goes with it)
#   U*  `u` and `U` after each of the two
#   P*  a real pointer and real keys (with a display)
#   G*  the session log's line of the move that adds none (with --logdir)
source [file join [file dirname [info script]] scratch.tcl]
# issue 2428: what a refusal's sentence names must not depend on how fast this machine is today
set ::fluid_trial_seconds 20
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
# what a script reads of the last move
proc lmv {v} { expr {[info exists ::fluid_last_move_$v] ? [set ::fluid_last_move_$v] : {unset}} }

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
    if {$pair > 1} { append b "C {devices/res.sym} 120 30 0 0 {name=R4 value=1k}\nN 120 60 120 120 {}\nC {devices/lab_pin.sym} 120 120 0 0 {name=lx lab=X}\n" }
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
            xschem select instance l3 ; xschem move_objects 0 -10 {*}$door ; set status [xschem get statusmsg] ; xschem unselect_all
            check "C2394-B1-$dn-a$at (`autotrim_wires` $at) three bus taps side by side on their bus; the middle one moved ONE grid across the bus, so that its tap pin would stand on the bus's own line, by $words: REFUSED: the tap where it was, the wires as they were, every pin on its net, NO SLANTED WIRE" \
                [list [at l3] [expr {[wl] eq $w0}] [expr {[nets $BPINS] eq $n0}] [slanted]] [list $a0 1 1 0]
            if {$dn eq {S} && $at} {
                check "C2394-B1v-$dn-a$at ... and what a script reads after it, with a window or without: `fluid_last_move_net_change` is 3 (no net changed: a wire would be left slanted), not 0" \
                    [lmv net_change] 3
            } else {
                check "C2394-B1v-$dn-a$at (a control) ... and what a script reads after it: one of the three older answers is not 0 (`fluid_last_move_net_change` 1 or 2, `fluid_last_move_violations`, `fluid_last_move_dev_merges`), and `fluid_last_move_net_change` is not 3" \
                    [list [expr {[lmv net_change] != 0 || [lmv violations] != 0 || [lmv dev_merges] != 0}] [expr {[lmv net_change] == 3}]] {1 0}
            }
            if {$GUI} {
                # which sentence: the slanted wire is the reason only where nothing else is (the door
                # that adds none with the tidy on); the armed door's stub would join the tap's pins,
                # and with the tidy off the door that adds none takes no wire at the pin
                set slant [expr {$dn eq {S} && $at}]
                set pat [expr {$slant ? {move refused: a wire would be left slanted in two pieces* -- schematic left unchanged *). Try another distance (dx 0 dy -20 is made)} : $dn eq {S} ? {move refused: would * -- schematic left unchanged *). No distance up to three grid steps from it is made either} : {move refused: would * -- schematic left unchanged *another distance (dx * is made)*}}]
                check "C2394-B2-$dn-a$at ... and the refusal is said once in the Command window, with what to try[expr {$slant ? {: `a wire would be left slanted in two pieces`, then the distance next to it that is made (since issue 2428), and NOT the move without its wires, which takes the tap off its bus (row B6)} : { (the sentence of a pin off its net: the distance next to it that is made, or that none is; since issue 2396 it does not name the move without its wires either where a picked device's pin stands on a wire that goes on past it, as the tap's does)}}]" \
                    [list [llength [refusals]] [string match $pat [lindex [refusals] 0]] [string match {*without its wires*} [lindex [refusals] 0]]] [list 1 1 0]
                if {$slant} {
                    # the short form is written only where the Command window is (xschem::short_say)
                    if {[winfo exists .ciw.l.t]} {
                        check "C2394-B2s-$dn-a$at ... and when the move returned the status line held the short form of it: `Move refused: a wire would be left slanted`, and where to read the rest" \
                            $status {Move refused: a wire would be left slanted; see the Command window}
                    } else {
                        puts "skip: C2394-B2s-$dn-a$at the status line's short form of the refusal -- no Command window here (--nolog); the row runs with --logdir and on the display lane of the full regression"
                    }
                }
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
    # the place is refused from every side: reached by two moves, the last one is refused too
    foreach {tag first words} {a {0 -20} {two grids across and one back} b {10 0} {one grid along the bus, then one across}} {
        tapsheet
        set n0 [nets $BPINS]
        xschem select instance l3 ; xschem move_objects {*}$first stretch ; xschem unselect_all
        set a1 [at l3] ; set w1 [wl]
        xschem select instance l3
        if {$tag eq {a}} { xschem move_objects 0 10 stretch } else { xschem move_objects 0 -10 stretch }
        set nc [lmv net_change] ; xschem unselect_all
        check "C2394-B9$tag[expr {$tag eq {a} ? { (as before)} : {}}] the same place reached by two moves ($words, by the door that adds none): the first is made, the LAST is refused: the tap where the first move put it, the wires as that move left them, every pin on its net, no slanted wire; `fluid_last_move_net_change` is [expr {$tag eq {a} ? {1 (from that side the corner of the first move would take a pin off its net)} : {3 (the slanted wire)}}]" \
            [list [expr {$a1 ne $a0}] [at l3] [expr {[wl] eq $w1}] [expr {[nets $BPINS] eq $n0}] [slanted] $nc] [list 1 $a1 1 1 0 [expr {$tag eq {a} ? 1 : 3}]]
    }
    # the move without its wires, which the refusal's sentence does not name: it takes the tap off
    # its bus and off its own wire, and nothing is said (that move asks nothing, at any place)
    tapsheet
    set n0 [nets $BPINS] ; set w0 [wl] ; set a0 [at l3]
    set ::CIW {}
    xschem select instance l3 ; xschem move_objects 0 -10 ; xschem unselect_all
    check "C2394-B6 (a control: why the sentence does not name it) the same one grid by the move WITHOUT its wires (Edit > Move objects): made, the tap is there, the bus whole and straight where it lay, no slanted wire; and pins of the sheet are on another net than before, with no sentence of the move in the Command window (none that begins `move `)" \
        [list [xy l3] [run_h -300 210 760] [slanted] [expr {[nets $BPINS] eq $n0}] [llength [lsearch -all -glob $::CIW {move *}]]] [list {370 -310} 1 0 0 0]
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

# ---------------------------------------------------------------- O: turned or flipped
# A move that TURNS or FLIPS what was picked is never refused for a slanted wire: it is made with
# the wires the move's last resort leaves. Those are read from the same step with the refusal
# switched off, which keeps that resort whatever it leaves; so no row holds a wire's place.
# The typed line is what a turn in hand logs: the anchor is the first device's own place.
set OPINS {R1 P R1 M R2 P R2 M R3 P R3 M}
# a transistor with ONE pin on a run that goes through it: its drain on a level run, or its gate on an
# upright one; the other pins on wires of their own
proc mossheet {kind} {
    set b [dict get {drain "N 0 -30 400 -30 {}\n" gate "N 180 -200 180 200 {}\n"} $kind]
    append b "C {devices/nmos4.sym} 200 0 0 0 {name=M1 model=nmos w=5u l=0.18u m=1}\n"
    append b "N 220 30 220 120 {}\nC {devices/lab_pin.sym} 220 120 0 0 {name=ls lab=S}\nN 220 0 300 0 {}\nC {devices/lab_pin.sym} 300 0 0 1 {name=lb lab=B}\n"
    if {$kind eq {drain}} {
        append b "N 100 0 180 0 {}\nC {devices/lab_pin.sym} 100 0 0 0 {name=lg lab=G}\nC {devices/lab_pin.sym} 0 -30 0 0 {name=la lab=A}\n"
    } else {
        append b "N 220 -30 220 -120 {}\nC {devices/lab_pin.sym} 220 -120 0 0 {name=ld lab=D}\nC {devices/lab_pin.sym} 180 -200 0 0 {name=lg lab=G}\n"
    }
    sheet mos_$kind $b
}
set MPINS {M1 d M1 g M1 s M1 b}
# two devices that do not stand side by side on one run: each at the END of its own wire; one at a
# CORNER and one on the wire that leads to it; one at the foot of a T's STEM and one on the bar
proc twosheet {kind} {
    set res {{nm x y} { return "C {devices/res.sym} $x $y 0 0 {name=$nm value=1k}\n" }}
    set lab {{nm x y l} { return "C {devices/lab_pin.sym} $x $y 0 0 {name=$nm lab=$l}\n" }}
    switch -- $kind {
        ends {
            set b "N 0 0 200 0 {}\n[apply $res R1 200 30]N 200 60 200 120 {}\n[apply $lab lz 200 120 Z][apply $lab la 0 0 A]"
            append b "N 300 0 500 0 {}\n[apply $res R2 300 30]N 300 60 300 120 {}\n[apply $lab ly 300 120 Y][apply $lab lq 500 0 Q]"
        }
        corner {
            set b "N 0 0 200 0 {}\nN 200 0 200 60 {}\n[apply $res R1 200 90]N 200 120 200 180 {}\n[apply $lab lz 200 180 Z][apply $lab la 0 0 A]"
            append b "[apply $res R2 100 30]N 100 60 100 120 {}\n[apply $lab ly 100 120 Y]"
        }
        tee {
            set b "N 0 0 400 0 {}\nN 200 0 200 60 {}\n[apply $res R1 200 90]N 200 120 200 180 {}\n[apply $lab lz 200 180 Z][apply $lab la 0 0 A]"
            append b "[apply $res R3 400 30]N 400 60 400 120 {}\n[apply $lab lb 400 120 B][apply $res R2 280 30]N 280 60 280 120 {}\n[apply $lab ly 280 120 Y]"
        }
    }
    sheet two_$kind $b
}
# what was picked, turned or flipped about the first one's own place and put down dx dy away, on a
# sheet made anew: where and how each stood, the nets; where and how each stands, the wires, the nets,
# and what the move left
proc turned {make names pins dx dy rot flip door} {
    {*}$make ; xschem set_modify 0
    set a0 {} ; foreach n $names { lappend a0 [at $n] }
    set n0 [nets $pins] ; set ::CIW {}
    foreach n $names { xschem select instance $n }
    xschem move_objects $dx $dy $rot $flip -anchor [lindex $a0 0 0] [lindex $a0 0 1] {*}$door
    set mod [xschem get modified] ; set nc [lmv net_change] ; set nsaid [llength [refusals]]
    xschem unselect_all
    set a1 {} ; foreach n $names { lappend a1 [at $n] }
    return [list $a0 $n0 $a1 [wl] [nets $pins] $mod $nc $nsaid]
}
set OWHAT [list \
    drain     {mossheet drain}   M1         $MPINS {ONE transistor with its drain on a run} \
    gate      {mossheet gate}    M1         $MPINS {ONE transistor with its gate on an upright run} \
    one       {through plain}    R1         $TPINS {ONE device with a pin on a run} \
    onethick  {through thick}    R1         $TPINS {ONE device with a pin on a thick run} \
    tap       {tapsheet}         l3         $BPINS {ONE bus tap on its bus} \
    pair      {through plain 1}  {R1 R2}    $OPINS {two devices with a pin each on one run} \
    pairthick {through thick 1}  {R1 R2}    $OPINS {two devices with a pin each on one thick run} \
    trio      {through plain 2}  {R1 R2 R4} [concat $OPINS {R4 P R4 M}] {three devices with a pin each on one run} \
    taps      {tapsheet}         {l3 l4}    $BPINS {two bus taps side by side on their bus} \
    ends      {twosheet ends}    {R1 R2}    {R1 P R1 M R2 P R2 M} {two devices, each at the end of its own wire} \
    corner    {twosheet corner}  {R1 R2}    {R1 P R1 M R2 P R2 M} {two devices, one at a corner and one on the wire to it} \
    tee       {twosheet tee}     {R1 R2}    $OPINS {two devices, one at the foot of a T's stem and one on the bar}]
set OSTEPS {K {67 29} S {84 12}}
# issue 2397: where a net label at the far end of a short feed goes to the turned device's pin, the
# step leaves the feed as it was laid anew, from the pin to the place the label left, one end free
# (a slanted piece among them). With the refusal on that is taken out; with the refusal switched
# off nothing is taken out and it stands as before. So in these steps the step with the refusal
# off holds the pieces named here and the made step does not; in every other step of the group the
# two hold the same wires.
set OGONE [dict create \
    K-drain-FLIP-here {170,0-170,40 170,40-240,40 240,10-240,40 240,10-300,0} \
    K-drain-FLIP-away {190,0-190,40 190,40-250,40 250,10-250,40 250,10-300,0} \
    K-gate-FLIP-away {190,0-190,40 190,40-250,40 250,10-250,40 250,10-300,0} \
    K-gate-ROT2-away {220,0-220,10 220,10-250,10 250,10-300,0} \
    K-gate-VFLIP-here {220,-50-240,-50 220,120-230,50 230,50-240,50 240,-50-240,50} \
    K-corner-ROT2-here {200,180-210,120 200,50-220,50 210,120-220,120 220,50-220,120} \
    K-corner-VFLIP-here {200,180-210,120 200,50-220,50 210,120-220,120 220,50-220,120} \
    K-tee-ROT2-here {200,180-210,120 200,50-220,50 210,120-220,120 220,50-220,120} \
    K-tee-ROT2-away {140,110-210,110 210,110-210,130 210,130-280,120} \
    K-tee-VFLIP-here {200,180-210,120 200,50-220,50 210,120-220,120 220,50-220,120}]
group O {
    foreach {door dn dw} {{kissing stretch} K {the armed door, as a turn in hand during a move by `m` or a drag logs it} stretch S {the door that adds none}} {
        set made 0 ; set older 0
        foreach {arr make names pins what} $OWHAT {
            foreach {tag rot flip tw} {FLIP 0 1 flipped ROT 1 0 {turned a quarter} ROT2 2 0 {turned half round} VFLIP 2 1 {mirrored top to bottom}} {
                foreach {dtag dx dy dwords} {here 0 0 {in place} away 20 0 {in hand and put down two grids on}} {
                    set ::fluid_enforce_invariants 0
                    lassign [turned $make $names $pins $dx $dy $rot $flip $door] aS nS aR wR nR
                    set ::fluid_enforce_invariants 1
                    # a step whose last resort takes a pin off its net or joins two is the older
                    # refusals' to answer, not this group's
                    if {$nR ne $nS} { incr older ; continue }
                    incr made
                    lassign [turned $make $names $pins $dx $dy $rot $flip $door] a0 n0 a1 w1 n1 mod nc nsaid
                    set gone {} ; set come {}
                    foreach w $wR { if {$w ni $w1} { lappend gone $w } }
                    foreach w $w1 { if {$w ni $wR} { lappend come $w } }
                    set want [expr {[dict exists $OGONE $dn-$arr-$tag-$dtag] ? [dict get $OGONE $dn-$arr-$tag-$dtag] : {}}]
                    check "C2394-O-$dn-$arr-$tag-$dtag $what, picked and $tw $dwords ($dw): MADE: each stands and is turned as the same step leaves it with the refusal switched off, which is not as it stood; the wires are the wires of that step, less the pieces that step leaves where a net label stood that went to its pin (issue 2397 takes them out with the refusal on and nothing with it off: `OGONE` names the steps and the pieces; no other wire is gone and none is come); every pin on the net it had; marked modified; `fluid_last_move_net_change` 0; nothing refused in the Command window" \
                        [list [expr {$a1 eq $aR}] [expr {$a1 ne $a0}] [expr {$come eq {} && $gone eq $want}] [expr {$n1 eq $n0}] $mod $nc $nsaid] {1 1 1 1 1 0 0}
                }
            }
        }
        # the rows above are made only for the steps whose last resort keeps the nets: how many
        # those are is held, so that a row cannot go away unseen
        check "C2394-O-$dn-steps ($dw) of the turned and flipped steps of this group, the ones whose last resort keeps every pin on its net (a row each, above) and the ones the older refusals answer" \
            [list $made $older] [dict get $OSTEPS $dn]
    }
    # the older refusal of a turn is as it was: ONE device turned HALF round by the armed door,
    # its own wire would join its two pins
    through plain ; xschem set_modify 0
    set w0 [wl] ; set a0 [at R1] ; set ::CIW {}
    xschem select instance R1 ; xschem move_objects 0 0 2 0 -anchor 200 30 kissing stretch
    set mod [xschem get modified] ; set nc [lmv net_change]
    xschem unselect_all
    check "C2394-O6-K (a control) ONE device with its pin on the run, turned HALF round in place by the armed door: its wire would join the device's pins: REFUSED as before: the device as it was, the wires as they were, every pin on its net, not marked modified, `fluid_last_move_net_change` not 0 and not 3" \
        [list [at R1] [expr {[wl] eq $w0}] [nets $::TPINS] $mod [expr {$nc != 0 && $nc != 3}]] [list $a0 1 $::TNETS 0 1]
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

# ---------------------------------------------------------------- N: where no window is
# One move in an xschem of its own with NO display (--nogui), on a sheet file of the scratch folder:
# what that process wrote on its standard error and what a script reads there after the move.
proc nodisplay_move {file names line} {
    set out [file join $::scratch child_2394.out] ; set pr [file join $::scratch child_2394.tcl] ; set er [file join $::scratch child_2394.err]
    set t "set ::autosave_backup 0 ; set ::no_recent_files 1 ; set ::startup_quiz 0\n"
    append t "foreach v {cadence_compat fluid_editing orthogonal_wiring autotrim_wires fluid_enforce_invariants persistent_command intuitive_interface en_pin_select incremental_select} { set ::\$v 1 }\n"
    append t "set ::enable_stretch 0 ; set ::infix_interface 0 ; set ::escape_deselects 0\n"
    append t "xschem load [list $file] ; xschem unselect_all ; xschem set_modify 0\n"
    append t "set a0 \[xschem instance_coord [lindex $names end]\]\n"
    foreach n $names { append t "xschem select instance $n\n" }
    append t "set rc \[catch {$line} e\]\n"
    append t "set f \[open [list $out] w\]\n"
    append t "puts \$f \[list raised \$rc window \[expr {\[info exists ::has_x\] && \$::has_x}\] moved \[expr {\[xschem instance_coord [lindex $names end]\] ne \$a0}\] modified \[xschem get modified\] net_change \[expr {\[info exists ::fluid_last_move_net_change\] ? \$::fluid_last_move_net_change : {unset}}\]\]\n"
    append t "close \$f ; xschem set_modify 0\nexit\n"
    set fd [open $pr w] ; puts -nonewline $fd $t ; close $fd
    # --pipe: without it the program sends its own standard error to /dev/null (main.c)
    catch {exec timeout 150 [info nameofexecutable] --nogui --nolog --pipe -q --script $pr < /dev/null >& $er}
    set r {no answer} ; set lines {}
    if {[file exists $out]} { set fd [open $out r] ; set r [string trim [read $fd]] ; close $fd }
    if {[file exists $er]} {
        set fd [open $er r]
        foreach l [split [read $fd] \n] { if {[string match {fluid_editing INVARIANT (P4)*} $l]} { lappend lines $l } }
        close $fd
    }
    file delete $out $pr $er
    return [list $r $lines]
}
group N {
    tapsheet ; tidy
    set tapfile [file join $scratch tap.sch]
    lassign [nodisplay_move $tapfile l3 {xschem move_objects 0 -10 stretch}] r lines
    check "C2394-N1 (no display, a process of its own) the middle bus tap moved one grid across its bus by the door that adds none: REFUSED there too: nothing raised, the tap not moved, the sheet not marked modified; a script reads `fluid_last_move_net_change` 3; and ONE line on the standard error says it, as the older refusals write theirs" \
        [list $r [llength $lines] [string match {fluid_editing INVARIANT (P4): two wires that meet are left slanted that the move found straight*} [lindex $lines 0]]] \
        [list {raised 0 window 0 moved 0 modified 0 net_change 3} 1 1]
    lassign [nodisplay_move $tapfile l3 {xschem move_objects 0 -20 stretch}] r lines
    check "C2394-N2 (no display; a control) the same tap moved TWO grids: made: moved, marked modified, `fluid_last_move_net_change` 0, no such line on the standard error" \
        [list $r [llength $lines]] [list {raised 0 window 0 moved 1 modified 1 net_change 0} 0]
    mossheet drain ; tidy
    lassign [nodisplay_move [file join $scratch mos_drain.sch] M1 {xschem move_objects 0 0 0 1 -anchor 200 0 kissing stretch}] r lines
    check "C2394-N4 (no display, a process of its own) ONE device with its drain on a run, flipped in place (the armed door): MADE there too: it is flipped, the sheet marked modified, `fluid_last_move_net_change` 0, no line about a slanted wire on the standard error" \
        [list $r [llength $lines]] [list {raised 0 window 0 moved 1 modified 1 net_change 0} 0]
    through plain 1 ; tidy
    set pairfile [file join $scratch through_plain.sch]
    foreach {door dn} {{kissing stretch} K stretch S} {
        lassign [nodisplay_move $pairfile {R1 R2} "xschem move_objects 0 0 0 1 -anchor 200 30 $door"] r lines
        check "C2394-N3-$dn (no display, a process of its own) the pair on one run flipped in place ([expr {$dn eq {S} ? {the door that adds none} : {the armed door}}]): MADE there too: the second device moved, the sheet marked modified, `fluid_last_move_net_change` 0, no line about a slanted wire on the standard error" \
            [list $r [llength $lines]] [list {raised 0 window 0 moved 1 modified 1 net_change 0} 0]
    }
}

# ---------------------------------------------------------------- Z: the X server's pointer is taken out of the window
# Rows P1 to P3 put the server's own pointer over the drawing area. Left there, the next suite of the same
# display starts with a pointer over its sheet, and a picture row of it is drawn with what a pointer brings.
proc pointer_over_us {} {
    lassign [winfo pointerxy .] px py
    if {$px < 0} { return {another screen} }
    set w [winfo containing $px $py]
    return [expr {$w eq {} ? {} : $w}]
}
if {$GUI && [real] eq {}} {
    rk m:[expr {[winfo screenwidth .] - 2}],[expr {[winfo screenheight .] - 2}] w:150 ; update
    check "C2394-Z1 (a real pointer) when the suite ends the X server's pointer is over no window of this xschem (it was taken to the screen's corner)" \
        [pointer_over_us] {}
} else {
    puts "skip: C2394-Z1 the X server's pointer is out of the window when the suite ends -- [real]; the suite moves the server's pointer only on the display arm"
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
