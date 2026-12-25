# issue 2393 -- the exit stub of a device moved with its wires leaves no wire that is neither
# horizontal nor vertical (insert_exit_stubs() and fluid_wire_rode_whole() in src/move.c;
# doc/claude/issues/2393-the-exit-stub-leaves-no-slanted-wire.md).
#
# A device moved with its wires gets a short stub at each pin whose wire leaves it sideways: the
# wire (the leg) is slid one grid out along the pin's normal and what ends at its far end is taken
# along. Where a wire goes on in the leg's own line at that far end, taking its end along left it
# slanted. The rows:
#   F  the fixtures as loaded
#   T  the far end is a T: a wire goes on in the leg's line and a stem leaves it. The leg is slid
#      alone and the stem is cut at the leg's new end; with no stem to land on the leg gets no stub
#   N  the next move after a move at a T: the device again, the device at the stem's end, the label
#      at the feed's other end, with the refusal of a move that changes nets on and off
#   P  the feed of one moved device laid across the pin of another moved device (the pair of row S6
#      of test_move_landing_1822_1824), and across the other pins of the moved device itself
#   W  a rigid move: the whole sheet, or a pin with all the copper the pass would bend, selected
#      and moved; and the selections that leave such copper behind, which get the stub as before
#   X  what the trace of the move says of each case
#   K  (display arm) the T and the pair with a real pointer and the key `m`
#
#   tests/headless/run_suites.sh --nogui test_exit_stub_no_slant_2393
#   tests/headless/run_suites.sh test_exit_stub_no_slant_2393

source [file join [file dirname [info script]] scratch.tcl]
set scratch [test_scratch exit_stub_no_slant_2393]
set here [file normalize [file dirname [info script]]]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
set fail 0 ; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name" ; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL" ; incr fail }
    flush stdout
}
proc group {name script} {
    if {[catch {uplevel 1 $script} e] == 1} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        incr ::fail
    }
}
set ::autosave_backup 0
set ::no_recent_files 1
set ::TOLD {}
proc ciw_echo {line {tag {}}} { lappend ::TOLD $line ; return }
if {$GUI} {
    proc tk_messageBox {args} { return ok }
    # the window's own size, before the first sheet (a test home that other suites used hands on
    # the last window's size, and the places of the rows with a real pointer are pixels of this window)
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}

# the settings of the user's form that a move with the wires reads (src/cadence_style_rc);
# trim: `autotrim_wires`; enforce: the refusal of a move that changes nets
proc user {{trim 1} {enforce 1}} {
    foreach v {cadence_compat fluid_editing orthogonal_wiring intuitive_interface persistent_command} { set ::$v 1 }
    set ::autotrim_wires $trim ; set ::fluid_enforce_invariants $enforce
    set ::enable_stretch 0 ; set ::infix_interface 0 ; set ::wire_exit_stub 0
    catch {xschem set intuitive_interface 1}
}
set SHEET [file join $scratch sheet.sch]
set HEAD "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
proc wfile {p body} { set f [open $p w] ; puts $f $body ; close $f }
# the sheet written with `text` after its head, and loaded; nothing under way, nothing selected
proc sheet {text {trim 1} {enforce 1}} {
    catch {xschem abort_operation}
    xschem set_modify 0 ; xschem clear force
    user $trim $enforce
    wfile $::SHEET "$::HEAD\n$text"
    xschem load $::SHEET ; xschem unselect_all
    catch {xschem set manhattan_lines 0}
    xschem zoom_box -300 -300 700 500 ; update idletasks
    set ::TOLD {}
}
# the wires in memory, each from its lower end, sorted; a thick one ends in T
proc wires {} {
    set o {}
    for {set i 0} {$i < [xschem get wires]} {incr i} {
        lassign [xschem wire_coord $i] a b c d
        if {$a > $c || ($a == $c && $b > $d)} { lassign [list $c $d $a $b] a b c d }
        set t [expr {[string match *bus=* [xschem getprop wire $i]] ? {T} : {}}]
        lappend o [format {%g,%g-%g,%g%s} $a $b $c $d $t]
    }
    return [lsort $o]
}
# those of a list of wires that are neither horizontal nor vertical
proc slanted {{wl {}}} {
    if {$wl eq {}} { set wl [wires] }
    set o {}
    foreach w $wl {
        regexp {^(-?[0-9.]+),(-?[0-9.]+)-(-?[0-9.]+),(-?[0-9.]+)} $w -> a b c d
        if {$a != $c && $b != $d} { lappend o $w }
    }
    return $o
}
# a list of wires, each shifted
proc shifted {wl dx dy} {
    set o {}
    foreach w $wl {
        regexp {^(-?[0-9.]+),(-?[0-9.]+)-(-?[0-9.]+),(-?[0-9.]+)(T?)$} $w -> a b c d t
        lappend o [format {%g,%g-%g,%g%s} [expr {$a + $dx}] [expr {$b + $dy}] [expr {$c + $dx}] [expr {$d + $dy}] $t]
    }
    return [lsort $o]
}
# how many wire ends meet at a place
proc ends_at {x y} {
    set n 0
    for {set i 0} {$i < [xschem get wires]} {incr i} {
        lassign [xschem wire_coord $i] a b c d
        if {$a == $x && $b == $y} { incr n }
        if {$c == $x && $d == $y} { incr n }
    }
    return $n
}
# the nets of the pins of every device that is no label (the labels' names begin with l), as
# <device>.<pin>=<net>; an automatic name is said as ~1, ~2 ... in the order met
proc nets {} {
    set o {} ; catch {xschem rebuild_connectivity 0}
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        set nm [lindex [xschem instance_coord $i] 0]
        if {[string match l* $nm]} continue
        foreach {p net} [lrange [xschem instance_nodemap $nm] 1 end] {
            if {[regexp {^#net[0-9]+$} $net]} {
                if {![info exists as($net)]} { set as($net) ~[expr {[array size as] + 1}] }
                set net $as($net)
            }
            lappend o $nm.$p=$net
        }
    }
    return $o
}
# where each instance stands
proc places {} {
    set o {} ; set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} { lassign [xschem instance_coord $i] nm s x y ; lappend o $nm@$x,$y }
    return $o
}
# the wire that lies over a place
proc wat {x y} {
    for {set i 0} {$i < [xschem get wires]} {incr i} {
        lassign [xschem wire_coord $i] a b c d
        if {$a == $c && $x == $a && $y >= min($b,$d) && $y <= max($b,$d)} { return $i }
        if {$b == $d && $y == $b && $x >= min($a,$c) && $x <= max($a,$c)} { return $i }
    }
    error "no wire over $x $y in [wires]"
}
# what is selected: `all`, an instance by name, `-name` (taken out again), `w:x,y` (the wire over a place)
proc pick {args} {
    xschem unselect_all
    foreach a $args {
        if {$a eq {all}} { xschem select_all } \
        elseif {[string match w:* $a]} { xschem select wire [wat {*}[split [string range $a 2 end] ,]] } \
        elseif {[string match -* $a]} { xschem select instance [string range $a 1 end] clear } \
        else { xschem select instance $a }
    }
}
proc mv {dx dy {how stretch}} { catch {xschem move_objects $dx $dy {*}$how} ; xschem unselect_all }
# one move on a fresh sheet: made; the slanted wires; the nets as they were; the wires; one undo
# gave the sheet back; one redo gave the moved sheet
proc one {text trim enforce sel dx dy {how stretch}} {
    sheet $text $trim $enforce
    set w0 [wires] ; set p0 [places] ; set n0 [nets]
    pick {*}$sel ; mv $dx $dy $how
    set w1 [wires] ; set p1 [places] ; set n1 [nets]
    set made [expr {$w1 ne $w0 || $p1 ne $p0}]
    set u 1 ; set r 1
    if {$made} {
        xschem undo ; set u [expr {[wires] eq $w0 && [places] eq $p0}]
        xschem redo ; set r [expr {[wires] eq $w1 && [places] eq $p1}]
    }
    list $made [slanted $w1] [expr {$n1 eq $n0}] $w1 $u $r
}
# the same move with `autotrim_wires` on and off: one answer where the two agree, both where not
proc bothtrims {text sel dx dy {how stretch}} {
    set a [one $text 1 1 $sel $dx $dy $how] ; set b [one $text 0 1 $sel $dx $dy $how]
    expr {$a eq $b ? $a : [list TRIM-ON $a TRIM-OFF $b]}
}

# ── the fixtures ─────────────────────────────────────────────────────────────────────────
# A resistor R1 stands at 200,30: its upper pin P at 200,0 (the normal points up), its lower pin
# M at 200,60 with a wire down to the label Z. The feed of P is the wire 100,0-200,0: the leg.
# What ends at the leg's far end 100,0 is the fixture. R3 is the device at the stem's end.
set LA "C {devices/lab_pin.sym} 0 0 0 0 {name=la lab=A}"
set R1 "C {devices/res.sym} 200 30 0 0 {name=R1 value=1k}\nN 200 60 200 100 {}\nC {devices/lab_pin.sym} 200 100 0 0 {name=lz lab=Z}"
set R3UP "C {devices/res.sym} 100 -110 0 0 {name=R3 value=1k}\nN 100 -180 100 -140 {}\nC {devices/lab_pin.sym} 100 -180 0 0 {name=lb lab=B}"
set R3DN "C {devices/res.sym} 100 110 0 0 {name=R3 value=1k}\nN 100 140 100 180 {}\nC {devices/lab_pin.sym} 100 180 0 0 {name=lb lab=B}"
set BAR "N 0 0 100 0 {}\nN 100 0 200 0 {}"
# the pair of row S6 of test_move_landing_1822_1824: two resistors turned, moved together 120 to
# the right, so that the feed of R1's upper pin is laid across the upper pin of R2
set S6R "C {devices/res.sym} 100 100 2 1 {name=R1 value=1k}\nC {devices/res.sym} 0 100 2 1 {name=R2 value=1k}\nC {devices/lab_pin.sym} 140 -20 0 0 {name=l0 lab=B}\nN 140 -20 140 130 {}\nN 0 130 100 130 {}"
set FX [dict create \
  T_up    "$BAR\nN 100 -80 100 0 {}\n$LA\n$R1\n$R3UP" \
  T_dn    "$BAR\nN 100 0 100 80 {}\n$LA\n$R1\n$R3DN" \
  T_both  "$BAR\nN 100 -80 100 0 {}\nN 100 0 100 80 {}\n$LA\n$R1\n$R3UP" \
  T_s10   "$BAR\nN 100 -10 100 0 {}\nN 40 -10 100 -10 {}\n$LA\n$R1\nC {devices/res.sym} 40 -40 0 0 {name=R3 value=1k}\nN 40 -110 40 -70 {}\nC {devices/lab_pin.sym} 40 -110 0 0 {name=lb lab=B}" \
  T_s5    "$BAR\nN 100 -5 100 0 {}\nN 40 -5 100 -5 {}\n$LA\n$R1\nC {devices/res.sym} 40 -35 0 0 {name=R3 value=1k}\nN 40 -105 40 -65 {}\nC {devices/lab_pin.sym} 40 -105 0 0 {name=lb lab=B}" \
  T_slant "$BAR\nN 100 0 130 -80 {}\n$LA\n$R1\nC {devices/res.sym} 130 -110 0 0 {name=R3 value=1k}\nN 130 -180 130 -140 {}\nC {devices/lab_pin.sym} 130 -180 0 0 {name=lb lab=B}" \
  X_only  "N 100 0 200 0 {}\nN 40 -60 100 0 {}\nC {devices/lab_pin.sym} 40 -60 0 0 {name=la lab=A}\n$R1" \
  X_T     "$BAR\nN 100 -80 100 0 {}\nN 100 0 160 60 {}\n$LA\n$R1\n$R3UP" \
  CORNER  "N 100 0 200 0 {}\nN 100 -80 100 0 {}\n$R1\n$R3UP" \
  T_thick "N 0 0 100 0 {bus=true}\nN 100 0 200 0 {}\nN 100 -80 100 0 {}\n$LA\n$R1\n$R3UP" \
  T_stemT "$BAR\nN 100 -80 100 0 {bus=true}\n$LA\n$R1\n$R3UP" \
  T_flat  "C {devices/lab_pin.sym} 230 -200 0 0 {name=la lab=A}\nN 230 -200 230 -100 {}\nN 230 -100 230 0 {}\nN 230 -100 310 -100 {}\nC {devices/res.sym} 200 0 1 0 {name=R1 value=1k}\nN 110 0 170 0 {}\nC {devices/lab_pin.sym} 110 0 0 0 {name=lz lab=Z}\nC {devices/res.sym} 340 -100 1 0 {name=R3 value=1k}\nN 370 -100 410 -100 {}\nC {devices/lab_pin.sym} 410 -100 0 0 {name=lb lab=B}" \
  S6      "$S6R\nN 100 70 100 -20 {}" \
  S6_T    "$S6R\nN 100 70 100 -20 {}\nN 40 70 100 70 {}\nC {devices/lab_pin.sym} 40 70 0 0 {name=lc lab=C}" \
  S6_dn   "$S6R\nN 60 70 100 70 {}\nN 60 70 60 150 {}\nC {devices/lab_pin.sym} 60 150 0 0 {name=lc lab=C}" \
  S6_fp   "$S6R\nN 60 70 100 70 {}\nC {devices/capa.sym} 60 40 0 0 {name=C9 value=1p}\nC {devices/lab_pin.sym} 60 10 0 0 {name=lc lab=C}" \
  S6_free "$S6R\nN 60 70 100 70 {}" \
]
proc fx {name} { dict get $::FX $name }

group F {
    set a {}
    dict for {name text} $FX { sheet $text ; lappend a $name [nets] [slanted] }
    check "B2393-F1 THE FIXTURES AS LOADED: every pin on the net the rows below take it to be on, and no slanted wire but the one drawn so (each fixture: the nets of the devices' pins, the slanted wires)" $a {T_up {R1.P=A R1.M=Z R3.P=B R3.M=A} {} T_dn {R1.P=A R1.M=Z R3.P=A R3.M=B} {} T_both {R1.P=A R1.M=Z R3.P=B R3.M=A} {} T_s10 {R1.P=A R1.M=Z R3.P=B R3.M=A} {} T_s5 {R1.P=A R1.M=Z R3.P=B R3.M=A} {} T_slant {R1.P=A R1.M=Z R3.P=B R3.M=A} 100,0-130,-80 X_only {R1.P=A R1.M=Z} 40,-60-100,0 X_T {R1.P=A R1.M=Z R3.P=B R3.M=A} 100,0-160,60 CORNER {R1.P=~1 R1.M=Z R3.P=B R3.M=~1} {} T_thick {R1.P=A R1.M=Z R3.P=B R3.M=A} {} T_stemT {R1.P=A R1.M=Z R3.P=B R3.M=A} {} T_flat {R1.P=A R1.M=Z R3.P=B R3.M=A} {} S6 {R1.P=~1 R1.M=~2 R2.P=~1 R2.M=~3} {} S6_T {R1.P=~1 R1.M=C R2.P=~1 R2.M=~2} {} S6_dn {R1.P=~1 R1.M=C R2.P=~1 R2.M=~2} {} S6_fp {R1.P=~1 R1.M=~2 R2.P=~1 R2.M=~3 C9.p=C C9.m=~2} {} S6_free {R1.P=~1 R1.M=~2 R2.P=~1 R2.M=~3} {}}
}

# ── the T ────────────────────────────────────────────────────────────────────────────────
group T {
    set m [bothtrims [fx T_up] R1 60 0]
    check "B2393-T1 A T AT THE FAR END OF THE WIRE AT THE PIN, the user's settings, `autotrim_wires` on and off alike: the bar 0,0-100,0-200,0 with a stem up from its middle to another device, the resistor at the bar's end 60 to the right: the wire at the pin is slid one grid out ALONE, its new end lands on the stem and the stem is CUT there; the other half of the bar is not touched; nothing slanted; every pin on its net; one undo, one redo (made; slanted wires; nets as before; the wires; undo; redo)" \
        $m {1 {} 1 {0,0-100,0 100,-10-100,0 100,-10-260,-10 100,-180-100,-140 100,-80-100,-10 200,100-260,100 260,-10-260,0 260,60-260,100} 1 1}
    sheet [fx T_up] ; pick R1 ; mv 60 0
    set e [ends_at 100 -10]
    set w1 [wires]
    xschem trim_wires
    check "B2393-T2 THE JOINT IS A PROPER ONE: three wire ends meet at the leg's new end (no wire's middle is the tie), and the tidy of the wires run by hand after the move changes nothing (wire ends at 100,-10; the wires after `xschem trim_wires` are the wires before it)" \
        [list $e [expr {[wires] eq $w1}]] {3 1}
    set steps 0 ; set bad {}
    foreach trim {1 0} {
        foreach name {T_up T_dn T_both T_s10 T_s5 T_thick T_stemT X_T T_flat} {
            sheet [fx $name] ; set drawn [slanted]
            foreach {dx dy} {60 0 -60 0 0 -30 0 30 30 -20 10 0 0 -10 0 10 -10 0} {
                lassign [one [fx $name] $trim 1 R1 $dx $dy] made sl same w u r
                incr steps ; set new 0
                foreach x $sl { if {$x ni $drawn} { incr new } }
                if {!$made || $new || !$same || !$u || !$r} { lappend bad [list $trim $name $dx $dy $made $sl $same $u $r] }
            }
        }
    }
    check "B2393-T3 ... AND EVERY OTHER WAY: nine T fixtures (the stem up, down, both ways, as long as the slide, shorter, a thick half, a thick stem, a slanted wire beside the stem, the device turned a quarter), `autotrim_wires` on and off, the resistor moved nine ways: every move is made, no wire is slanted that was not drawn so, every pin stays on its net, one undo gives the sheet back, one redo the moved one (moves; the moves that failed)" \
        [list $steps $bad] {162 {}}
    check "B2393-T4 THE STEM THE OTHER WAY: it leaves the bar away from the side the stub goes to, so there is nothing for the leg to land on: the leg gets no exit stub, it stays one straight wire to the pin, nothing is dragged (made; slanted wires; nets as before; the wires; undo; redo)" \
        [bothtrims [fx T_dn] R1 60 0] {1 {} 1 {0,0-100,0 100,0-100,80 100,0-260,0 100,140-100,180 200,100-260,100 260,60-260,100} 1 1}
    check "B2393-T5 A STEM SHORTER THAN THE SLIDE (half a grid): no exit stub, nothing dragged (made; slanted; nets; wires; undo; redo)" \
        [bothtrims [fx T_s5] R1 60 0] {1 {} 1 {0,0-100,0 100,-5-100,0 100,0-260,0 200,100-260,100 260,60-260,100 40,-105-40,-65 40,-5-100,-5} 1 1}
    check "B2393-T6 A STEM AS LONG AS THE SLIDE: the leg is slid alone and its new end meets the stem's far end, where the stem's own corner is; nothing is cut (made; slanted; nets; wires; undo; redo)" \
        [bothtrims [fx T_s10] R1 60 0] {1 {} 1 {0,0-100,0 100,-10-100,0 100,-10-260,-10 200,100-260,100 260,-10-260,0 260,60-260,100 40,-10-100,-10 40,-110-40,-70} 1 1}
    check "B2393-T7 THE THIRD WIRE AT THE T IS SLANTED AS ITS AUTHOR DREW IT: it is no stem to land on: no exit stub, and the slanted wire is the one that was drawn, untouched (made; slanted; nets; wires; undo; redo)" \
        [bothtrims [fx T_slant] R1 60 0] {1 100,0-130,-80 1 {0,0-100,0 100,0-130,-80 100,0-260,0 130,-180-130,-140 200,100-260,100 260,60-260,100} 1 1}
    check "B2393-T8 A SLANTED WIRE AS DRAWN, ALONE AT THE FAR END, IS NO WIRE IN THE LEG'S LINE: the move is made as it always was, the leg one grid out with its stub and the slanted wire's end taken along (made; slanted; nets; wires; undo; redo)" \
        [bothtrims [fx X_only] R1 60 0] {1 40,-60-100,-10 1 {100,-10-260,-10 200,100-260,100 260,-10-260,0 260,60-260,100 40,-60-100,-10} 1 1}
    check "B2393-T9 A SLANTED WIRE AS DRAWN BESIDE A STEM: the leg is slid alone onto the stem, the slanted wire is left as it was drawn (made; slanted; nets; wires; undo; redo)" \
        [bothtrims [fx X_T] R1 60 0] {1 100,0-160,60 1 {0,0-100,0 100,-10-100,0 100,-10-260,-10 100,-180-100,-140 100,-80-100,-10 100,0-160,60 200,100-260,100 260,-10-260,0 260,60-260,100} 1 1}
    check "B2393-T10 A PIN WHOSE NORMAL LIES (the device turned a quarter, the feed coming down onto its right pin, the stem to the right), the resistor 60 down: the same cure turned: the leg slid alone one grid to the right, the stem cut at its new end (made; slanted; nets; wires; undo; redo)" \
        [bothtrims [fx T_flat] R1 0 60] {1 {} 1 {110,0-110,60 110,60-170,60 230,-100-240,-100 230,-200-230,-100 230,60-240,60 240,-100-240,60 240,-100-310,-100 370,-100-410,-100} 1 1}
    check "B2393-T11 A T ONE OF WHOSE HALVES IS THICK, AND A T WHOSE STEM IS THICK: each piece is as thick as it was; the two pieces of the cut stem are both as thick as the stem (the thick half: made; slanted; nets; wires; undo; redo; the thick stem: the same)" \
        [list [bothtrims [fx T_thick] R1 60 0] [bothtrims [fx T_stemT] R1 60 0]] {{1 {} 1 {0,0-100,0T 100,-10-100,0 100,-10-260,-10 100,-180-100,-140 100,-80-100,-10 200,100-260,100 260,-10-260,0 260,60-260,100} 1 1} {1 {} 1 {0,0-100,0 100,-10-100,0T 100,-10-260,-10 100,-180-100,-140 100,-80-100,-10T 200,100-260,100 260,-10-260,0 260,60-260,100} 1 1}}
    check "B2393-T12 STEMS BOTH WAYS: the leg lands on the one the stub goes to; the other is not touched (made; slanted; nets; wires; undo; redo)" \
        [bothtrims [fx T_both] R1 60 0] {1 {} 1 {0,0-100,0 100,-10-100,0 100,-10-260,-10 100,-180-100,-140 100,-80-100,-10 100,0-100,80 200,100-260,100 260,-10-260,0 260,60-260,100} 1 1}
    check "B2393-T13 A PLAIN CORNER (no wire goes on in the leg's line) IS CARRIED AS IT ALWAYS WAS: the leg one grid out with its stub, the stem's end taken along, shorter by a grid (made; slanted; nets; wires; undo; redo)" \
        [bothtrims [fx CORNER] R1 60 0] {1 {} 1 {100,-10-260,-10 100,-180-100,-140 100,-80-100,-10 200,100-260,100 260,-10-260,0 260,60-260,100} 1 1}
}

# ── the next move ────────────────────────────────────────────────────────────────────────
group N {
    set steps 0 ; set bad {} ; set differ {}
    foreach name {T_up T_dn T_both T_s10 T_s5 T_slant X_only X_T T_thick T_stemT T_flat} {
        sheet [fx $name] ; set drawn [llength [slanted]]
        foreach trim {1 0} {
            foreach {sel dx dy} {R1 60 0 R1 -60 0 R1 0 -30 R1 0 30 R3 40 0 R3 -40 0 R3 0 -40 la 0 40 la -40 0} {
                if {$sel eq {R3} && $name eq {X_only}} continue
                set res {}
                foreach enforce {1 0} {
                    sheet [fx $name] $trim $enforce
                    set n0 [nets]
                    pick R1 ; mv 60 0
                    set w1 [wires] ; set p1 [places]
                    pick $sel ; mv $dx $dy
                    set w2 [wires]
                    incr steps
                    if {($w2 eq $w1 && [places] eq $p1) || [llength [slanted $w2]] > $drawn || [nets] ne $n0} { lappend bad [list $name $trim $enforce $sel $dx $dy [slanted $w2] [nets]] }
                    lappend res $w2
                }
                if {[lindex $res 0] ne [lindex $res 1]} { lappend differ [list $name $trim $sel $dx $dy] }
            }
        }
    }
    check "B2393-N1 THE NEXT MOVE AFTER A MOVE AT A T IS MADE, NOTHING IS SLANTED AND EVERY PIN STAYS ON ITS NET: the resistor 60 to the right, then at once the resistor again (four ways), the device at the stem's end (right, left, up) or the label at the feed's other end (down, left); every T fixture of the rows above, `autotrim_wires` on and off, the refusal of a move that changes nets on and off; and the sheet is the same with the refusal on and off (second moves; those not made, or with more slanted wires than were drawn, or with a pin on another net; those whose sheet differs with the refusal off)" \
        [list $steps $bad $differ] {384 {} {}}
}

# ── across the pin of another moved device ──────────────────────────────────────────────
group P {
    # one answer where every way of making the move agrees, all of them where not
    proc pair {name trim} {
        set r {}
        foreach how {{stretch kissing} stretch} { foreach enforce {1 0} {
            sheet [fx $name] $trim $enforce
            pick R1 R2 ; mv 120 0 $how
            lappend r [list [lrange [places] 0 1] [slanted] [nets] [wires]]
        } }
        expr {[llength [lsort -unique $r]] == 1 ? [lindex $r 0] : [linsert $r 0 DIFFER]}
    }
    check "B2393-P1 THE FEED OF ONE MOVED DEVICE LAID ACROSS THE PIN OF ANOTHER (the pair of row S6 of test_move_landing_1822_1824: two resistors 120 to the right, the feed of R1's upper pin running over the upper pin of R2), armed for touching pins and not, the refusal of a move that changes nets on and off, all four alike: the move is MADE; the feed's whole run is slid off the other device's pin, its far corner with it, and no wire is slanted; the pins on the nets the move itself makes. With `autotrim_wires` on the run is the two pieces the tidy cut it into at the other device's pin, with it off the one wire it was (`autotrim_wires` on, then off: where the two devices stand; slanted wires; the nets; the wires)" \
        [list [pair S6 1] [pair S6 0]] {{{R1@220,100 R2@120,100} {} {R1.P=B R1.M=~1 R2.P=B R2.M=~2} {100,-20-100,60 100,60-120,60 120,130-140,130 120,60-220,60 140,-20-140,130 140,130-220,130 220,60-220,70}} {{R1@220,100 R2@120,100} {} {R1.P=B R1.M=~1 R2.P=B R2.M=~2} {100,-20-100,60 100,60-220,60 120,130-140,130 140,-20-140,130 140,130-220,130 220,60-220,70}}}
    set a {}
    foreach name {S6_T S6_dn S6_fp S6_free} { lappend a $name [pair $name 1] }
    check "B2393-P2 ... AND WHATEVER STANDS AT THE RUN'S FAR END, the user's settings, armed and not, the refusal on and off alike: a T with a stem the stub's way (S6_T): the run lands on the stem, which is cut; a corner turning the other way (S6_dn): the corner is taken along and its wire grows; the pin of a device that stays (S6_fp) and a free end (S6_free): the far end cannot be taken along, so the run is cut one grid beyond the other device's pin, what lies beyond stays, and a short piece ties the slid part to it. The move is made, no wire is slanted (each fixture: where the two devices stand; slanted wires; the nets; the wires)" \
        $a {S6_T {{R1@220,100 R2@120,100} {} {R1.P=B R1.M=C R2.P=B R2.M=~1} {100,-20-100,60 100,60-100,70 100,60-120,60 120,130-140,130 120,60-220,60 140,-20-140,130 140,130-220,130 220,60-220,70 40,70-100,70}} S6_dn {{R1@220,100 R2@120,100} {} {R1.P=B R1.M=C R2.P=B R2.M=~1} {120,130-140,130 120,60-220,60 140,-20-140,130 140,130-220,130 220,60-220,70 60,60-120,60 60,60-60,150}} S6_fp {{R1@220,100 R2@120,100} {} {R1.P=B R1.M=~1 R2.P=B R2.M=~2 C9.p=C C9.m=~1} {110,60-110,70 110,60-120,60 120,130-140,130 120,60-220,60 140,-20-140,130 140,130-220,130 220,60-220,70 60,70-110,70}} S6_free {{R1@220,100 R2@120,100} {} {R1.P=B R1.M=~1 R2.P=B R2.M=~2} {110,60-110,70 110,60-120,60 120,130-140,130 120,60-220,60 140,-20-140,130 140,130-220,130 220,60-220,70 60,70-110,70}}}
    check "B2393-P2b AS IT WAS, with `autotrim_wires` off: the feed is then one wire that lies across the other device's pin, and where its far end cannot be taken along (on the pin of a device that stays, in the open) nothing is slid: with the refusal on the move is refused and the sheet is the sheet of before, with it off the two pins are on one net; no wire is slanted either way (the fixture on a fixed pin, then the free end: where the two devices stand; slanted wires; the nets; the wires -- or, where the ways differ, each way)" \
        [list [pair S6_fp 0] [pair S6_free 0]] {{DIFFER {{R1@100,100 R2@0,100} {} {R1.P=~1 R1.M=~2 R2.P=~1 R2.M=~3 C9.p=C C9.m=~2} {0,130-100,130 140,-20-140,130 60,70-100,70}} {{R1@220,100 R2@120,100} {} {R1.P=B R1.M=~1 R2.P=B R2.M=~1 C9.p=C C9.m=~1} {120,130-140,130 140,-20-140,130 140,130-220,130 60,70-220,70}} {{R1@100,100 R2@0,100} {} {R1.P=~1 R1.M=~2 R2.P=~1 R2.M=~3 C9.p=C C9.m=~2} {0,130-100,130 140,-20-140,130 60,70-100,70}} {{R1@220,100 R2@120,100} {} {R1.P=B R1.M=~1 R2.P=B R2.M=~1 C9.p=C C9.m=~1} {120,130-140,130 140,-20-140,130 140,130-220,130 60,70-220,70}}} {DIFFER {{R1@100,100 R2@0,100} {} {R1.P=~1 R1.M=~2 R2.P=~1 R2.M=~3} {0,130-100,130 140,-20-140,130 60,70-100,70}} {{R1@220,100 R2@120,100} {} {R1.P=B R1.M=~1 R2.P=B R2.M=~1} {120,130-140,130 140,-20-140,130 140,130-220,130 60,70-220,70}} {{R1@100,100 R2@0,100} {} {R1.P=~1 R1.M=~2 R2.P=~1 R2.M=~3} {0,130-100,130 140,-20-140,130 60,70-100,70}} {{R1@220,100 R2@120,100} {} {R1.P=B R1.M=~1 R2.P=B R2.M=~1} {120,130-140,130 140,-20-140,130 140,130-220,130 60,70-220,70}}}}
    set steps 0 ; set bad {}
    foreach name {S6 S6_T S6_dn S6_fp S6_free} {
        foreach trim {1 0} { foreach enforce {1 0} {
            if {!$trim && $name in {S6_fp S6_free}} continue
            foreach {sel dx dy} {R1 0 -40 R2 -40 0 R1 40 0 R2 0 40} {
                sheet [fx $name] $trim $enforce
                pick R1 R2 ; mv 120 0 {stretch kissing}
                set p1 [places]
                pick $sel ; mv $dx $dy {stretch kissing}
                incr steps
                if {[places] eq $p1 || [llength [slanted]]} { lappend bad [list $name $trim $enforce $sel $dx $dy [slanted]] }
            }
        } }
    }
    check "B2393-P3 THE NEXT MOVE AFTER THE PAIR'S: one of the two devices moved again (R1 up, R1 right, R2 left, R2 down), the five fixtures, the refusal on and off, `autotrim_wires` on and (but for the two fixtures of the row before) off: every one is made and leaves no slanted wire (second moves; those not made or with a slanted wire)" \
        [list $steps $bad] {64 {}}
    # a chain: the wire between the two moved devices ENDS on the pin of the second, which is on its net
    set CHAIN "C {devices/res.sym} 200 30 0 0 {name=R1 value=1k}\nC {devices/res.sym} 100 30 0 0 {name=R2 value=1k}\nN 100 0 200 0 {}\nN -40 0 100 0 {}\nN -40 -60 -40 0 {}\nC {devices/lab_pin.sym} -40 -60 0 0 {name=la lab=A}\nN 200 60 200 100 {}\nC {devices/lab_pin.sym} 200 100 0 0 {name=lz lab=Z}\nN 100 60 100 100 {}\nC {devices/lab_pin.sym} 100 100 0 0 {name=ly lab=Y}"
    set a {}
    foreach {dx dy} {60 0 0 -30 30 30} {
        set r {}
        foreach trim {1 0} { foreach enforce {1 0} {
            sheet $CHAIN $trim $enforce
            set n0 [nets]
            pick R1 R2 ; mv $dx $dy
            lappend r [list [expr {[lsearch [places] R1@[expr {200 + $dx}],[expr {30 + $dy}]] >= 0}] [slanted] [expr {[nets] eq $n0}]]
        } }
        lappend a [lsort -unique $r]
    }
    check "B2393-P5 A PIN OF THE OTHER MOVED DEVICE THAT IS ON THE FEED'S NET STAYS ON IT: two resistors whose upper pins are joined by one wire, the second pin fed from a corner; both moved right, up, and right and down; `autotrim_wires` and the refusal on and off, all alike: the move is made, nothing is slanted, every pin is on the net it was on (each of the three moves: made; slanted wires; nets as before)" \
        $a {{{1 {} 1}} {{1 {} 1}} {{1 {} 1}}}
    # the other pins of the moved device itself: a device whose pins stand in a column, moved along the column
    set SYM [file join $scratch col3.sym]
    wfile $SYM "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -80 -40 80 -40 {}\nL 4 -80 40 80 40 {}\nL 4 -80 -40 -80 40 {}\nL 4 80 -40 80 40 {}\nL 4 -100 -20 -80 -20 {}\nL 4 -100 0 -80 0 {}\nL 4 -100 20 -80 20 {}\nB 5 -102.5 -22.5 -97.5 -17.5 {name=D dir=in}\nB 5 -102.5 -2.5 -97.5 2.5 {name=CK dir=in}\nB 5 -102.5 17.5 -97.5 22.5 {name=RST dir=in}"
    set OWN "C {$SYM} 300 0 0 0 {name=x1}\nN 100 -20 200 -20 {}\nC {devices/lab_wire.sym} 150 -20 0 0 {name=lw lab=D1}\nC {devices/res.sym} 70 -20 1 0 {name=R9 value=1k}\nN 0 -20 40 -20 {}\nC {devices/lab_pin.sym} 0 -20 0 0 {name=la lab=A}\nC {devices/lab_pin.sym} 200 0 0 0 {name=lck lab=CK}\nC {devices/lab_pin.sym} 200 20 0 0 {name=lr lab=RST}"
    set a {} ; set said {}
    foreach trim {1 0} {
        sheet $OWN $trim 1
        set n0 [nets]
        pick x1 ; mv 0 -40
        lappend a [list $n0 [places] [slanted] [nets] [wires]]
        # with the log on, the Command window also shows the commands as they are logged: only the move's own lines
        lappend said [lmap l $::TOLD { if {![string match {move *} $l]} continue ; string range $l 0 60 }]
    }
    file delete $SYM
    check "B2393-P4 THE FEED LAID ACROSS THE OTHER PINS OF THE MOVED DEVICE ITSELF: a device with three pins in a column, a wire from the top one to the pin of a resistor that stays, a wire label on that wire's middle (so that the wire is not moved whole), labels standing on the two pins below; the device two pin steps up, so that the stretched feed runs up the column over its two other pins: the move is made; the whole run is slid off the column with one stub at the fed pin and the feed's corner taken along; nothing slanted; the fed pin on its net. The two pins whose labels stayed behind are on no label's net any more: a move with the wires adds no wire (`autotrim_wires` on, then off: the nets before; where things stand; slanted wires; the nets after; the wires)" \
        $a {{{x1.D=D1 x1.CK=CK x1.RST=RST R9.P=D1 R9.M=A} {x1@300,-40 lw@190,-60 R9@70,-20 la@0,-20 lck@200,0 lr@200,20} {} {x1.D=D1 x1.CK=~1 x1.RST=~2 R9.P=D1 R9.M=A} {0,-20-40,-20 100,-20-190,-20 190,-40-190,-20 190,-60-190,-40 190,-60-200,-60}} {{x1.D=D1 x1.CK=CK x1.RST=RST R9.P=D1 R9.M=A} {x1@300,-40 lw@190,-60 R9@70,-20 la@0,-20 lck@200,0 lr@200,20} {} {x1.D=D1 x1.CK=~1 x1.RST=~2 R9.P=D1 R9.M=A} {0,-20-40,-20 100,-20-190,-20 190,-60-190,-20 190,-60-200,-60}}}
    if {$GUI} {
        check "B2393-P4b ... AND THE MOVE SAYS SO in the Command window, as every move that leaves a pin on another net does (`autotrim_wires` on, then off: the start of each line that begins with `move`)" \
            $said {{{move made, and 2 pins left their nets, the first pin CK of x1}} {{move made, and 2 pins left their nets, the first pin CK of x1}}}
    } else {
        puts "skip: B2393-P4b -- what the move says in the Command window needs a display"
    }
}

# ── a rigid move ─────────────────────────────────────────────────────────────────────────
group W {
    set steps 0 ; set bad {}
    dict for {name text} $FX {
        foreach trim {1 0} {
            foreach {dx dy how} {30 30 stretch 60 0 stretch 30 30 {stretch kissing} 0 -40 {stretch kissing}} {
                sheet $text $trim 1
                set w0 [wires] ; set n0 [nets]
                pick all ; mv $dx $dy $how
                set w1 [wires]
                xschem undo
                incr steps
                if {$w1 ne [shifted $w0 $dx $dy] || [nets] ne $n0 || [wires] ne $w0} { lappend bad [list $name $trim $dx $dy $how $w1] }
            }
        }
    }
    check "B2393-W1 THE WHOLE SHEET SELECTED AND MOVED WITH ITS WIRES CHANGES NO WIRE'S SHAPE: every fixture, `autotrim_wires` on and off, moved four ways (plain and armed for touching pins): the wires after are the wires before, each shifted by the move, no stub is added, every pin on its net, one undo (moves; those where a wire is not the shifted one)" \
        [list $steps $bad] {136 {}}
    set bad {} ; set n 0
    dict for {name text} $FX {
        set h {}
        foreach how {{} stretch} {
            sheet $text
            pick all ; mv 30 30 $how
            xschem save
            set fd [open $::SHEET] ; lappend h [read $fd] ; close $fd
            xschem set_modify 0
        }
        incr n
        if {[lindex $h 0] ne [lindex $h 1] || ![regexp -line {^N 30 30 130 30 |^N 130 30 230 30 |^N 170 10 170 160 |^N 260 -170 260 -70 } [lindex $h 1]]} { lappend bad $name }
    }
    check "B2393-W1b ... AND THE SAVED SHEET IS, BYTE FOR BYTE, THE SHEET THE SAME MOVE WITHOUT THE WIRES SAVES (a plain move shifts every object as it is): every fixture, the whole sheet 30 right and 30 down, saved after each (fixtures; those whose two files differ, or whose file does not hold a wire of the fixture at its shifted place)" \
        [list $n $bad] {17 {}}
    # one device short of the whole sheet: the copper at R1's pin all goes with it
    set a {}
    foreach name {CORNER T_up} {
        sheet [fx $name]
        set w0 [wires] ; set n0 [nets]
        pick all -R3 ; mv 30 30 {stretch kissing}
        set w1 [wires] ; set sh [shifted $w0 30 30] ; set new {}
        foreach w $w1 { if {$w ni $sh} { lappend new $w } }
        lappend a [list [lsearch -inline [places] R3@*] [slanted $w1] [expr {[nets] eq $n0}] $new]
    }
    check "B2393-W2 ONE DEVICE SHORT OF THE WHOLE SHEET (everything but the device at the stem's end, armed for touching pins): at the moved resistor's pin the leg and all that ends at its far end went with it, so nothing is slid there; the device left behind stays, keeps its nets, and gets the wires that tie it to what moved, none slanted (a corner, then a T: where the device left behind stands; slanted wires; nets as before; the wires that are no shifted wire of before)" \
        $a {{R3@100,-110 {} 1 {100,-110-130,-110 100,-140-100,-110 100,-50-130,-50 100,-80-100,-50}} {R3@100,-110 {} 1 {100,-110-130,-110 100,-140-100,-110 100,-50-130,-50 100,-80-100,-50}}}
    # the selections that leave copper behind at the leg's far end: the stub as before
    set a {}
    foreach {name sel dx dy} {CORNER R1 60 0 CORNER {R1 w:150,0} 60 0 CORNER {R1 w:150,0} 0 -30 T_up {R1 w:150,0} 60 0} {
        lappend a [lrange [bothtrims [fx $name] $sel $dx $dy] 0 3]
    }
    check "B2393-W3 A SELECTION THAT LEAVES COPPER BEHIND AT THE LEG'S FAR END STILL GETS ITS STUB: the resistor alone at a corner; the resistor and its leg at a corner (right, up); at a T the resistor and its leg (the stem and the other half of the bar stay): the leg is slid, the stub stands at the pin, at the T the stem is cut (each: made; slanted wires; nets as before; the wires)" \
        $a {{1 {} 1 {100,-10-260,-10 100,-180-100,-140 100,-80-100,-10 200,100-260,100 260,-10-260,0 260,60-260,100}} {1 {} 1 {100,-10-260,-10 100,-180-100,-140 100,-80-100,-10 200,100-260,100 260,-10-260,0 260,60-260,100}} {1 {} 1 {100,-180-100,-140 100,-40-200,-40 100,-80-100,-40 200,-40-200,-30 200,30-200,100}} {1 {} 1 {0,0-100,0 100,-10-100,0 100,-10-260,-10 100,-180-100,-140 100,-80-100,-10 200,100-260,100 260,-10-260,0 260,60-260,100}}}
    set a {}
    foreach {name sel dx dy} {CORNER {R1 w:150,0 w:100,-40} 0 -30 T_up {R1 w:150,0 w:100,-40 w:50,0} 0 -30} {
        lappend a [lrange [bothtrims [fx $name] $sel $dx $dy] 0 3]
    }
    check "B2393-W4 THE RESISTOR PICKED WITH ITS LEG AND EVERY WIRE AT THE LEG'S FAR END, the device at the stem's end left behind, 30 up: those wires go with the resistor as they are and the resistor's pin gets no stub; the stem, moved along its own line, still runs through the pin of the device left behind, where the tidy cuts it when it is on (a corner, then a T; each with `autotrim_wires` on and off: made; slanted wires; nets as before; the wires; undo; redo)" \
        $a {{TRIM-ON {1 {} 1 {100,-110-100,-80 100,-180-100,-140 100,-30-200,-30 100,-80-100,-30 200,30-200,100} 1 1} TRIM-OFF {1 {} 1 {100,-110-100,-30 100,-180-100,-140 100,-30-200,-30 200,30-200,100} 1 1}} {TRIM-ON {1 {} 1 {0,-30-100,-30 100,-110-100,-80 100,-180-100,-140 100,-30-200,-30 100,-80-100,-30 200,30-200,100} 1 1} TRIM-OFF {1 {} 1 {0,-30-100,-30 100,-110-100,-30 100,-180-100,-140 100,-30-200,-30 200,30-200,100} 1 1}}}
}

# ── the trace ────────────────────────────────────────────────────────────────────────────
group X {
    set TR [file join $scratch trace.txt]
    proc traced {text sel dx dy {how stretch}} {
        sheet $text
        xschem fluid_trace start $::TR
        pick {*}$sel ; mv $dx $dy $how
        xschem fluid_trace stop
        set t {} ; catch { set fd [open $::TR] ; set t [read $fd] ; close $fd }
        file delete $::TR
        set o {}
        foreach l [split $t \n] {
            if {![string match {FLTRACE exitstub: *} $l]} continue
            foreach {key pat} {
                cut      {*the leg is slid alone, wire * is cut at the leg's new end*}
                bare     {*DECLINE * a bare joint in the leg's line*}
                nostem   {*DECLINE * a T in the leg's line: * no wire leaves the far end along the normal as far as the slide*}
                rigid    {*are the user's own, moved whole with the pin; nothing is slid*}
                runcut   {*the run comes off a moving pin at *; it is cut at *, a piece ties it to *}
                runtie   {*the run comes off a moving pin; its far end stays, a piece ties it to *}
                slide    {*D2 outward slide *}
                landed   {*the dragged wire stays where it landed*}
                noclean  {*DECLINE slide * no clean row*}
            } { if {[string match $pat $l]} { lappend o $key ; break } }
        }
        return [lsort -unique $o]
    }
    set a {}
    foreach {name sel dx dy how} {T_up R1 60 0 stretch T_dn R1 60 0 stretch T_s5 R1 60 0 stretch T_slant R1 60 0 stretch CORNER R1 60 0 stretch
                                   T_up all 30 30 stretch S6 {R1 R2} 120 0 {stretch kissing} S6_T {R1 R2} 120 0 {stretch kissing} S6_fp {R1 R2} 120 0 {stretch kissing}} {
        lappend a $name [traced [fx $name] $sel $dx $dy $how]
    }
    check "B2393-X1 THE TRACE OF THE MOVE SAYS WHAT THE PASS DID AT EACH PIN: at a T with a stem, that the leg is slid alone and which wire is cut; with the stem the other way, too short, or slanted, that it declines at a T with no wire to land on; at a plain corner none of these; on the whole sheet, that the copper is the user's own, moved whole; for the pair, the slide, and where the run's far end stays, that the run is cut and tied (each case: the kinds of line the pass wrote, each kind once)" \
        $a {T_up {cut slide} T_dn nostem T_s5 nostem T_slant nostem CORNER slide T_up rigid S6 {nostem slide} S6_T {cut nostem slide} S6_fp {nostem runcut slide}}
}

# ── a real pointer and the key `m` ───────────────────────────────────────────────────────
if {!$GUI} {
    puts "skip: B2393-K1 B2393-K2 -- the rows with a real pointer and a real key need a display"
} else {
    set RK [file join $here real_keys.py]
    set probe {} ; catch {exec python3 $RK $::env(DISPLAY) probe} probe
    if {![string match {real_keys: ok*} $probe]} {
        puts "skip: B2393-K1 B2393-K2 -- the rows with a real pointer and a real key need python3, the X server's XTEST and a display that is an Xvfb of this machine ([string range $probe 0 120])"
    } else {
        proc rk {args} { catch {exec python3 $::RK $::env(DISPLAY) run {*}$args} o ; return $o }
        proc settle {{n 8}} { for {set i 0} {$i < $n} {incr i} { catch {update} ; after 25 } }
        proc scr {x y} {
            set xo [xschem get xorigin] ; set yo [xschem get yorigin] ; set zm [xschem get zoom]
            list [expr {int(round(($x + $xo) / $zm))}] [expr {int(round(($y + $yo) / $zm))}]
        }
        # the screen's pixel of a place of the sheet
        proc root {x y} { lassign [scr $x $y] sx sy ; list [expr {[winfo rootx .drw] + $sx}] [expr {[winfo rooty .drw] + $sy}] }
        proc rmove {x y} { lassign [root $x $y] px py ; rk m:[expr {$px + 6}],[expr {$py + 6}] m:$px,$py ; settle 4 }
        proc rclick {x y} { lassign [root $x $y] px py ; rk m:[expr {$px + 6}],[expr {$py + 6}] m:$px,$py w:60 b:1 ; settle }
        proc k_sheet {text} {
            sheet $text
            raise . ; focus -force .drw ; catch {update}
            rmove 300 300
            test_keyboard_where .drw
        }
        group K {
            set kb [k_sheet [fx T_up]]
            set w0 [wires] ; set n0 [nets]
            rclick 200 30
            set picked [xschem selected_set]
            rk t:m ; settle
            foreach x {210 220 230 240 250 260} { rmove $x 30 }
            rclick 260 30 ; settle 20
            rk k:Escape ; settle
            xschem unselect_all
            set w1 [wires] ; set n1 [nets]
            rmove 300 300
            rk t:u ; settle 10
            check "B2393-K1 THE T, A REAL POINTER AND THE KEY `m`: the resistor at the bar's end clicked, `m`, the pointer taken 60 to the right in steps and clicked: the same sheet as the move by verbs: the leg slid alone, the stem cut at its new end, nothing slanted, every pin on its net; the key `u` gives the sheet back (the keyboard in the sheet; what the click picked; slanted wires; the wires; the nets as before; the sheet after `u` is the sheet before)" \
                [list $kb $picked [slanted $w1] $w1 [expr {$n1 eq $n0}] [expr {[wires] eq $w0}]] {.drw {{R1}} {} {0,0-100,0 100,-10-100,0 100,-10-260,-10 100,-180-100,-140 100,-80-100,-10 200,100-260,100 260,-10-260,0 260,60-260,100} 1 1}
            set kb [k_sheet [fx S6]]
            set w0 [wires]
            pick R1 R2
            rmove 100 100
            rk t:m ; settle
            foreach x {110 120 140 160 180 200 220} { rmove $x 100 }
            rclick 220 100 ; settle 20
            rk k:Escape ; settle
            xschem unselect_all
            set w1 [wires] ; set n1 [nets] ; set p1 [places]
            rmove 300 300
            rk t:u ; settle 10
            check "B2393-K2 THE PAIR, A REAL POINTER AND THE KEY `m`: the two resistors selected, the pointer over one of them, `m`, the pointer taken 120 to the right in steps and clicked: the move is made, the feed of the one is slid off the pin of the other and no wire is slanted; the key `u` gives the sheet back (the keyboard in the sheet; where the two resistors stand; slanted wires; the nets; the wires; the sheet after `u` is the sheet before)" \
                [list $kb [lrange $p1 0 1] [slanted $w1] $n1 $w1 [expr {[wires] eq $w0}]] {.drw {R1@220,100 R2@120,100} {} {R1.P=B R1.M=~1 R2.P=B R2.M=~2} {100,-20-100,60 100,60-120,60 120,130-140,130 120,60-220,60 140,-20-140,130 140,130-220,130 220,60-220,70} 1}
        }
    }
}

# ── the end ──────────────────────────────────────────────────────────────────────────────
catch {xschem abort_operation}
xschem set_modify 0
xschem clear force
check "B2393-E1 nothing of the suite is left beside its sheet" [lsort [glob -nocomplain -directory $scratch -tails *]] {sheet.sch}
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
