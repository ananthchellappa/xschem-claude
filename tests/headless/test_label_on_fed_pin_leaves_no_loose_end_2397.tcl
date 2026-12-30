# issue 2397 -- a net label nobody picked on a pin where a feed ends: the device moved with its
# wires by `m` leaves no piece of wire with a free end where the label stood, and there and back is
# the loaded sheet (label_ride_drop_tails() and label_ride_capture() in src/move.c;
# doc/claude/issues/2397-a-label-on-a-fed-pin-leaves-no-loose-wire-end.md).
#
# The press of `m` ties each moving pin to whatever stays at its place by a wire of no length, a
# net label included. A label on the end of a feed goes with the pin (the label ride), so that
# wire was left from the label's old place to the pin, one end free; at the next move it held the
# label back. The rows:
#   K  (display arm, first) a real pointer and the key `m`: the sheet while the device is in hand,
#      and after the click
#   A  every kind of naming anchor on the fed pin; the device moved along the feed, both ways, and
#      back; the tidy and the refusal on and off; the plain form of the move; `fluid_editing` off
#   B  a feed with a corner, the device mirrored and turned, a transistor of the library, a wire
#      picked with the device, a second move
#   C  what must stay: a corner of the feed on the label's old place, a wire that goes on beyond
#      the pin, a move along the pin column (refused: the sheet is as it was)
#   D  a tail drawn from the labelled pin along the pin's way out and the device moved across it
#      (the short wire laid anew in three pieces after a rigid relay); the tails that keep every
#      piece there; where the walk that takes the short wire out stops and where it does not: a
#      free end the user drew, a place where wires of the sheet ended or met, an end the move
#      took along; a label at the FAR end of a short feed that comes to stand on the pin, and a
#      tail with a label at each end (the piece left where the far label stood); a far label
#      that stays, with a T or a pin on its feed at the move's distance from the far end
# With the refusal off (`fluid_enforce_invariants` 0) nothing is taken out: rows A3, B7, D2 and D8
# hold what the move ends in there, which is what it ended in before this issue.
#
#   tests/headless/run_suites.sh --nogui test_label_on_fed_pin_leaves_no_loose_end_2397
#   tests/headless/run_suites.sh test_label_on_fed_pin_leaves_no_loose_end_2397

source [file join [file dirname [info script]] scratch.tcl]
set scratch [test_scratch label_on_fed_pin_2397]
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
if {$GUI} {
    proc tk_messageBox {args} { return ok }
    # the window's own size, before the first sheet (the places of the rows with a real pointer
    # are pixels of this window)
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
}
# the wires in memory, each from its lower end, sorted
proc wires {} {
    set o {}
    for {set i 0} {$i < [xschem get wires]} {incr i} {
        lassign [xschem wire_coord $i] a b c d
        if {$a > $c || ($a == $c && $b > $d)} { lassign [list $c $d $a $b] a b c d }
        lappend o [format {%g,%g-%g,%g} $a $b $c $d]
    }
    return [lsort $o]
}
# how many of the wires are neither horizontal nor vertical
proc slanted {} {
    set n 0
    foreach w [wires] {
        regexp {^(-?[0-9.]+),(-?[0-9.]+)-(-?[0-9.]+),(-?[0-9.]+)$} $w -> a b c d
        if {$a != $c && $b != $d} { incr n }
    }
    return $n
}
# where each instance stands, and where its pins stand
proc places {} {
    set o {} ; set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} { lassign [xschem instance_coord $i] nm s x y ; lappend o $nm@$x,$y }
    return $o
}
proc pins {} {
    set o {} ; set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        set nm [lindex [xschem instance_coord $i] 0]
        foreach {p net} [lrange [xschem instance_nodemap $nm] 1 end] {
            lassign [xschem instance_pin_coord $nm name $p] - x y
            lappend o [format {%g,%g} $x $y]
        }
    }
    return $o
}
# the wire ends with nothing else on them: no other wire touches the place and no pin stands there
proc free_ends {} {
    set ws {} ; set o {}
    for {set i 0} {$i < [xschem get wires]} {incr i} { lappend ws [xschem wire_coord $i] }
    set pl [pins] ; set i 0
    foreach w $ws {
        lassign $w a b c d
        foreach {x y} [list $a $b $c $d] {
            if {[format {%g,%g} $x $y] in $pl} continue
            set on 0 ; set j 0
            foreach v $ws {
                if {$j != $i} {
                    lassign $v p q r s
                    if {($p == $r && $x == $p && $y >= min($q,$s) && $y <= max($q,$s)) ||
                        ($q == $s && $y == $q && $x >= min($p,$r) && $x <= max($p,$r))} { set on 1 }
                }
                incr j
            }
            if {!$on} { lappend o [format {%g,%g} $x $y] }
        }
        incr i
    }
    return [lsort $o]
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
# the wire that lies over a place
proc wat {x y} {
    for {set i 0} {$i < [xschem get wires]} {incr i} {
        lassign [xschem wire_coord $i] a b c d
        if {$a == $c && $x == $a && $y >= min($b,$d) && $y <= max($b,$d)} { return $i }
        if {$b == $d && $y == $b && $x >= min($a,$c) && $x <= max($a,$c)} { return $i }
    }
    error "no wire over $x $y in [wires]"
}
# what is selected: an instance by name, `w:x,y` (the wire over a place)
proc pick {args} {
    xschem unselect_all
    foreach a $args {
        if {[string match w:* $a]} { xschem select wire [wat {*}[split [string range $a 2 end] ,]] } \
        else { xschem select instance $a }
    }
}
# the move of the key `m`, as the session log writes it
proc mv {dx dy {how {kissing stretch}}} { catch {xschem move_objects $dx $dy {*}$how} ; xschem unselect_all }
# the sheet as three answers: the wires, where the instances stand, the nets
proc state {} { list [wires] [places] [nets] }
# one arrangement, there and back: after the move there, [the label's place, the wires, the free
# ends, slanted wires, the nets as loaded]; after the move back, [the sheet is the loaded one]
proc there_back {text sel dx dy {trim 1} {enforce 1} {how {kissing stretch}}} {
    sheet $text $trim $enforce
    set s0 [state] ; set n0 [nets]
    pick {*}$sel ; mv $dx $dy $how
    set a [list [lsearch -inline [places] lm@*] [wires] [free_ends] [slanted] [expr {[nets] eq $n0}]]
    pick {*}$sel ; mv [expr {-$dx}] [expr {-$dy}] $how
    lappend a [expr {[state] eq $s0}]
    return $a
}

# a device with five pins in a column on its left side (x 200 with the device at 300,0; y -40 to 40)
set SYM5 [file join $scratch col5.sym]
set s "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -80 -60 80 -60 {}\nL 4 -80 60 80 60 {}\nL 4 -80 -60 -80 60 {}\nL 4 80 -60 80 60 {}"
foreach {pn y} {a -40 b -20 c 0 d 20 e 40} { append s "\nL 4 -100 $y -80 $y {}\nB 5 -102.5 [expr {$y - 2.5}] -97.5 [expr {$y + 2.5}] {name=$pn dir=in}" }
wfile $SYM5 $s
proc L {kind x y name net} { return "C {devices/$kind.sym} $x $y 0 0 {name=$name lab=$net}" }
set X "C {$SYM5} 300 0 0 0 {name=x1}"
# the feed from the left that ends on the fourth pin, a label at its far end; the anchor on the pin
# is the first of the sheet
proc feed {kind} { return "$::X\n[L $kind 200 20 lm M1]\nN 100 20 200 20 {}\n[L lab_pin 100 20 lf M1]" }

# ── a real pointer and the key `m` ───────────────────────────────────────────────────────
if {!$GUI} {
    puts "skip: F2397-K1 -- the row with a real pointer and a real key needs a display"
} else {
    set RK [file join $here real_keys.py]
    set probe {} ; catch {exec python3 $RK $::env(DISPLAY) probe} probe
    if {![string match {real_keys: ok*} $probe]} {
        puts "skip: F2397-K1 -- the row with a real pointer and a real key needs python3, the X server's XTEST and a display that is an Xvfb of this machine ([string range $probe 0 120])"
    } else {
        proc rk {args} { catch {exec python3 $::RK $::env(DISPLAY) run {*}$args} o ; return $o }
        proc settle {{n 8}} { for {set i 0} {$i < $n} {incr i} { catch {update} ; after 25 } }
        # before the sheet is read: wait for the thing the row expects, with a bound; what did not
        # come in time is named in the row's evidence (::LATE)
        proc waitfor {what cond {ms 10000}} {
            set t0 [clock milliseconds]
            while {![uplevel 1 [list expr $cond]]} {
                if {[clock milliseconds] - $t0 > $ms} { lappend ::LATE $what ; return 0 }
                catch {update} ; after 20
            }
            return 1
        }
        proc moving {} { expr {([xschem get ui_state] & 32) != 0} }
        proc scr {x y} {
            set xo [xschem get xorigin] ; set yo [xschem get yorigin] ; set zm [xschem get zoom]
            list [expr {int(round(($x + $xo) / $zm))}] [expr {int(round(($y + $yo) / $zm))}]
        }
        # the screen's pixel of a place of the sheet
        proc root {x y} { lassign [scr $x $y] sx sy ; list [expr {[winfo rootx .drw] + $sx}] [expr {[winfo rooty .drw] + $sy}] }
        proc rmove {x y} { lassign [root $x $y] px py ; rk m:[expr {$px + 6}],[expr {$py + 6}] m:$px,$py ; settle 4 }
        proc rclick {x y} { lassign [root $x $y] px py ; rk m:[expr {$px + 6}],[expr {$py + 6}] m:$px,$py w:60 b:1 ; settle }
        group K {
            set ::LATE {}
            sheet [feed lab_pin]
            raise . ; focus -force .drw ; catch {update}
            rmove 300 300
            set kb [test_keyboard_where .drw]
            set s0 [state]
            rclick 300 -60 ; waitfor picked {[xschem selected_set] ne {}}
            set picked [xschem selected_set]
            rk t:m ; waitfor taken {[moving]}
            foreach x {290 280 270 260} { rmove $x -60 }
            waitfor in-hand {[lsearch -inline [places] x1@*] eq {x1@260,0}}
            set held [list [lsearch -inline [places] lm@*] [wires] [free_ends]]
            rclick 260 -60 ; waitfor put-down {![moving]}
            rk k:Escape ; waitfor escaped {![moving] && ([xschem get ui_state] & 65536) == 0}
            xschem unselect_all
            set put [list [lsearch -inline [places] lm@*] [wires] [free_ends] [expr {[nets] eq [lindex $s0 2]}]]
            rmove 300 300
            rk t:u ; waitfor undone {[state] eq $s0}
            check "F2397-K1 A REAL POINTER AND THE KEY `m`: a device with a net label on the pin where its feed ends; the device clicked, `m`, the pointer taken 40 to the left along the feed in steps and clicked. While the device is in hand and after the click the label stands on the pin's new place, the feed ends there and no wire end is free; the nets are the loaded ones; the key `u` gives the sheet back (the keyboard in the sheet; what the click picked; in hand: the label, the wires, the free ends; put down: the same and the nets as loaded; the sheet after `u` is the sheet before; what did not come within its bound)" \
                [list $kb $picked $held $put [expr {[state] eq $s0}] $::LATE] \
                {.drw {{x1}} {lm@160,20 100,20-160,20 {}} {lm@160,20 100,20-160,20 {} 1} 1 {}}
        }
    }
}

# ── every kind of anchor; along the feed and back ────────────────────────────────────────
group A {
    set a {}
    foreach kind {lab_pin lab_wire ipin opin iopin} { lappend a $kind [there_back [feed $kind] x1 -40 0] }
    check "F2397-A1 THE DEVICE MOVED 40 ALONG ITS FEED TOWARD THE FEED'S OTHER END, AND BACK, WITH EACH KIND OF NAMING ANCHOR ON THE FED PIN: a net label (`lab_pin`, `lab_wire`) goes with the pin and nothing is left where it stood: the feed ends on the pin and no wire end is free. A sheet pin (`ipin`, `opin`, `iopin`) does not go with a pin: it stays, on the short wire from its place to the pin, which is no free end. Nothing is slanted, the nets are the loaded ones, and after the move back the sheet is the loaded sheet (each kind: where the anchor stands, the wires, the free ends, slanted wires, the nets as loaded; then the loaded sheet after the move back)" \
        $a {lab_pin {lm@160,20 100,20-160,20 {} 0 1 1} lab_wire {lm@160,20 100,20-160,20 {} 0 1 1} ipin {lm@200,20 {100,20-160,20 160,20-200,20} {} 0 1 1} opin {lm@200,20 {100,20-160,20 160,20-200,20} {} 0 1 1} iopin {lm@200,20 {100,20-160,20 160,20-200,20} {} 0 1 1}}
    set a {}
    foreach kind {lab_pin ipin} { lappend a $kind [there_back [feed $kind] x1 40 0] }
    check "F2397-A2 ... AND 40 AWAY FROM THE FEED'S OTHER END, AND BACK: the feed is stretched over the place the anchor stood on; after the move back the sheet is the loaded sheet, with no piece of wire from the pin to where it had been" \
        $a {lab_pin {lm@240,20 100,20-240,20 {} 0 1 1} ipin {lm@200,20 {100,20-200,20 200,20-240,20} {} 0 1 1}}
    set a [list [there_back [feed lab_pin] x1 -40 0 0 1] [there_back [feed lab_pin] x1 40 0 0 1]]
    set b {}
    foreach trim {1 0} { lappend b [there_back [feed lab_pin] x1 -40 0 $trim 0] [there_back [feed lab_pin] x1 40 0 $trim 0] }
    check "F2397-A3 THE SAME WITH `autotrim_wires` OFF (40 toward the feed's other end and back, then 40 away and back): no free end, the nets as loaded, the loaded sheet after the move back. WITH THE REFUSAL OFF (`fluid_enforce_invariants` 0) NOTHING IS TAKEN OUT, AND THE MOVE ENDS AS IT DID BEFORE THIS ISSUE: a move that joins nets is made then, the short wire can lie over another pin of the device, and cut back to that pin it would go along with the next move. So there the short wire is left: 40 toward the feed's other end it stands from the pin to the place the label left, one end free (with the tidy off too it is one wire with the feed), 40 away the feed is stretched over that place; the move back gives the loaded sheet since issue 2428 (the tidy off: both moves; then the refusal off: the tidy on, toward and away, and the tidy off, toward and away)" \
        [list $a $b] {{{lm@160,20 100,20-160,20 {} 0 1 1} {lm@240,20 100,20-240,20 {} 0 1 1}} {{lm@160,20 {100,20-160,20 160,20-200,20} 200,20 0 1 1} {lm@240,20 100,20-240,20 {} 0 1 1} {lm@160,20 100,20-200,20 200,20 0 1 1} {lm@240,20 100,20-240,20 {} 0 1 1}}}
    check "F2397-A4 THE PLAIN FORM OF THE MOVE (Edit > `Move objects stretching attached wires`) MAKES NO SHORT WIRE AND IS AS IT WAS: the label goes with the pin, no wire end is free, the loaded sheet after the move back" \
        [list [there_back [feed lab_pin] x1 -40 0 1 1 stretch] [there_back [feed lab_pin] x1 40 0 1 1 stretch]] \
        {{lm@160,20 100,20-160,20 {} 0 1 1} {lm@240,20 100,20-240,20 {} 0 1 1}}
    sheet [feed lab_pin] ; set ::fluid_editing 0 ; set n0 [nets]
    pick x1 ; mv -40 0
    check "F2397-A5 WITH `fluid_editing` OFF THE MOVE IS THE ONE IT WAS: nothing is taken out there (the START's wires, by which the user's own copper is told, are not recorded): the label, the wires, the free ends, the nets as loaded" \
        [list [lsearch -inline [places] lm@*] [wires] [free_ends] [expr {[nets] eq $n0}]] {lm@160,20 {100,20-160,20 160,20-200,20} 200,20 1}
    check "F2397-A6 A LIMIT, HELD AS IT IS: WITH `autotrim_wires` OFF A MOVE NEITHER ALONG NOR ACROSS THE FEED LEAVES THE SHORT WIRE'S SECOND PIECE. The device 40 to the left and 40 down: the short wire is laid as a corner, down from the place the label left and along the pin's new line to the pin; the feed is laid from its far end down to that line and along it to the pin. With the tidy off the END welds the short wire's second piece to the feed, the welded wire is the feed's own from before the press, and the walk cuts such a wire only back to where the pin went. So the first piece goes and the second stays: the feed runs on past the pin to under the place the label left, 40 beyond the pin, one end free. It is shorter than what stood there before this issue (both pieces, the free end on the label's old place), the label is on the pin and the nets are the loaded ones. With the tidy on both pieces go (row B6) (the label, the wires, the free ends, slanted wires, the nets as loaded)" \
        [lrange [there_back [feed lab_pin] x1 -40 40 0 1] 0 4] {lm@160,60 {100,20-100,60 100,60-200,60} 200,60 0 1}
}

# ── other feeds, other devices, a picked wire, a second move ─────────────────────────────
group B {
    # the feed comes up to the fifth pin from below, round a corner
    set CORNER "$X\n[L lab_pin 200 40 lm M1]\nN 200 40 200 100 {}\nN 100 100 200 100 {}\n[L lab_pin 100 100 lf M1]"
    sheet $CORNER ; set n0 [nets]
    pick x1 ; mv 40 0
    set b1 [list [lsearch -inline [places] lm@*] [wires] [free_ends] [slanted] [expr {[nets] eq $n0}]]
    sheet $CORNER
    pick x1 ; mv -40 0
    check "F2397-B1 A FEED WITH A CORNER (up to the lowest pin from below, then away to the left). The device 40 to the right: the feed's upright piece goes with the pin, the label with it, and no wire end is free. The device 40 to the left, where the feed is laid anew round the pin's own exit and the label's place is still on its net: the label does not go with the pin, so the short wire from its place to the pin is what holds it, and it stays (40 right: the label, the wires, the free ends, slanted wires, the nets as loaded; 40 left: the same)" \
        [list $b1 [list [lsearch -inline [places] lm@*] [wires] [free_ends] [slanted] [expr {[nets] eq $n0}]]] \
        {{lm@240,40 {100,100-240,100 240,40-240,100} {} 0 1} {lm@200,40 {100,100-150,100 150,40-150,100 150,40-200,40} {} 0 1}}
    # the device mirrored (its pins on its right side, x 200 with the device at 100,0) and turned
    # (its pins on its upper side, y 200 with the device at 0,300)
    set MIRR "C {$SYM5} 100 0 0 1 {name=x1}\n[L lab_pin 200 20 lm M1]\nN 200 20 300 20 {}\n[L lab_pin 300 20 lf M1]"
    set TURN "C {$SYM5} 0 300 1 0 {name=x1}\n[L lab_pin -20 200 lm M1]\nN -20 100 -20 200 {}\n[L lab_pin -20 100 lf M1]"
    check "F2397-B2 THE DEVICE MIRRORED, AND TURNED: the feed ends on the fourth pin from the right, from above; the device 40 toward the feed's other end and back: as for the device as drawn" \
        [list [there_back $MIRR x1 40 0] [there_back $TURN x1 0 -40]] \
        {{lm@240,20 240,20-300,20 {} 0 1 1} {lm@-20,160 -20,100--20,160 {} 0 1 1}}
    # a four-pin transistor of the library, a label on its fed gate
    set MOS "C {devices/nmos4.sym} 0 0 0 0 {name=M1 model=nmos w=5u l=0.18u m=1}\n[L lab_pin -20 0 lm IN]\nN -80 0 -20 0 {}\n[L lab_pin -80 0 lg IN]"
    sheet $MOS ; set n0 [nets]
    pick M1 ; mv 40 0 ; pick M1 ; mv 0 -40
    set c [list [lsearch -inline [places] lm@*] [free_ends] [slanted] [expr {[nets] eq $n0}]]
    check "F2397-B3 A TRANSISTOR WITH A LABEL ON ITS FED GATE: 40 up and back, 40 down and back; and 40 to the right and then 40 up: the label is on the gate, no wire end is free, the nets are the loaded ones (there and back, up and down; then after the two moves: the label, the free ends, slanted wires, the nets as loaded)" \
        [list [lrange [there_back $MOS M1 0 -40] 2 end] [lrange [there_back $MOS M1 0 40] 2 end] $c] \
        {{{} 0 1 1} {{} 0 1 1} {lm@20,-40 {} 0 1}}
    # the feed picked with the device: it is carried whole, the label with it
    set PICK "$X\n[L lab_pin 200 0 lm M1]\nN 100 0 200 0 {}\n[L lab_pin 100 0 lf M1]"
    check "F2397-B4 THE FEED PICKED WITH THE DEVICE: both 40 to the right and back, 40 to the left and back: the feed and its two labels go with the device, no wire end is free, the loaded sheet after the move back" \
        [list [there_back $PICK {x1 w:150,0} 40 0] [there_back $PICK {x1 w:150,0} -40 0]] \
        {{lm@240,0 140,0-240,0 {} 0 1 1} {lm@160,0 60,0-160,0 {} 0 1 1}}
    sheet [feed lab_pin] ; set n0 [nets]
    pick x1 ; mv -40 0 ; pick x1 ; mv -40 0
    set d [list [lsearch -inline [places] lm@*] [wires] [free_ends] [expr {[nets] eq $n0}]]
    pick x1 ; mv 80 0
    check "F2397-B5 A SECOND MOVE: 40 toward the feed's other end twice, then 80 back in one move: the label is on the pin after the second move, the feed ends there, no wire end is free; after the move back the wires and the label's place are the loaded ones" \
        [lappend d [wires] [lsearch -inline [places] lm@*]] {lm@120,20 100,20-120,20 {} 1 100,20-200,20 lm@200,20}
    sheet [feed lab_pin] ; set n0 [nets]
    pick x1 ; mv -40 -20
    check "F2397-B6 A MOVE THAT IS NEITHER ALONG NOR ACROSS THE FEED (40 to the left and 20 up): the short wire is laid as a corner; the label is on the pin, both of its pieces are gone, no wire end is free, the nets are the loaded ones (the label, the wires, the free ends, slanted wires, the nets as loaded)" \
        [list [lsearch -inline [places] lm@*] [wires] [free_ends] [slanted] [expr {[nets] eq $n0}]] {lm@160,0 {100,0-100,20 100,0-160,0} {} 0 1}
    sheet "C {devices/nmos4.sym} 0 0 0 0 {name=M1 model=nmos w=5u l=0.18u m=1}\n[L lab_pin -20 0 lm IN]\nN -80 0 -20 0 {}\n[L lab_pin -80 0 lg IN]" 0 0
    set n0 [nets]
    pick M1 ; mv -60 0 ; set n1 [expr {[nets] eq $n0}]
    pick M1 ; mv 60 0
    check "F2397-B7 WITH THE REFUSAL OFF (`fluid_enforce_invariants` 0) A JOIN THAT A MOVE MAKES IS GONE AGAIN AFTER THE MOVE BACK, AS BEFORE THIS ISSUE. A transistor with a label on its fed gate, the tidy off too; 60 along the gate's feed, so that the bulk pin comes to lie on the feed (gate and bulk are joined: the move that the refusal refuses), and back: the nets are the loaded ones. With the short wire cut back there it ended on the bulk pin, went along with the move back, and the join stayed: so nothing is taken out with the refusal off (the nets as loaded after the first move, and after the move back)" \
        [list $n1 [expr {[nets] eq $n0}]] {0 1}
}

# ── what stays ───────────────────────────────────────────────────────────────────────────
group C {
    # the feed comes up to the pin from below: moved sideways, its corner is on the label's old place
    set DOWN "$X\n[L lab_pin 200 40 lm M1]\nN 200 40 200 100 {}\n[L lab_pin 200 100 lf M1]"
    check "F2397-C1 A CORNER OF THE FEED ON THE PLACE THE LABEL LEFT IS NO FREE END AND STAYS: the feed comes straight up to the lowest pin; the device 40 to the right, and 40 to the left: the feed is laid with its corner where the label stood and a piece from there to the pin, and that piece is the feed, not a leftover: the pin is on its net (each way: the label, the wires, the free ends, slanted wires, the nets as loaded; the loaded sheet after the move back)" \
        [list [there_back $DOWN x1 40 0] [there_back $DOWN x1 -40 0]] \
        {{lm@240,40 {200,40-200,100 200,40-240,40} {} 0 1 1} {lm@160,40 {160,40-200,40 200,40-200,100} {} 0 1 1}}
    # a wire through the labelled pin that goes on beyond it, ONE wire (the tidy off), picked with the device
    set THRU "$X\n[L lab_pin 200 0 lm M1]\nN 100 0 240 0 {}\n[L lab_pin 100 0 lf M1]"
    check "F2397-C2 A WIRE THAT PASSES THE LABELLED PIN AND GOES ON, PICKED WITH THE DEVICE (one wire: the tidy off): 40 to the right and back, 40 to the left and back: the wire is carried whole with its labels and loses no piece, also where its own free end comes to stand exactly where the label stood (40 to the left: the part beyond the pin is 40 long); the loaded sheet after the move back (each way: the label, the wires, the free ends, slanted wires, the nets as loaded; the loaded sheet)" \
        [list [there_back $THRU {x1 w:150,0} 40 0 0 1] [there_back $THRU {x1 w:150,0} -40 0 0 1]] \
        {{lm@240,0 140,0-280,0 280,0 0 1 1} {lm@160,0 60,0-200,0 200,0 0 1 1}}
    # ... and not picked: the wire stays, the label stays on it
    check "F2397-C3 ... AND NOT PICKED (the device alone, the tidy off): the wire stays where it is with its label and its own free end, the pin stays on it; the loaded sheet after the move back" \
        [there_back $THRU x1 -40 0 0 1] {lm@200,0 100,0-240,0 240,0 0 1 1}
    sheet [feed lab_pin] ; pick x1 ; mv -40 0
    set s1 [state]
    pick x1 ; mv 0 -40
    check "F2397-C4 A MOVE ALONG THE PIN COLUMN AFTER THE MOVE ALONG THE FEED IS REFUSED AS FROM THE LOADED SHEET, AND THE SHEET IS AS IT WAS: the short wire from the label's place up to the pin would lie over the pin below it; nothing of the refused move is left, the wire taken out at its end included (the sheet after the refused move is the sheet before it; the same move from the loaded sheet leaves the loaded sheet)" \
        [list [expr {[state] eq $s1}] [lindex [there_back [feed lab_pin] x1 0 -40] 1]] {1 100,20-200,20}
    sheet [feed lab_pin] ; pick x1 ; mv -140 0
    set s1 [state] ; set w1 [wires]
    pick x1 ; mv 0 -40
    check "F2397-C5 THE SAME MOVE AFTER THE DEVICE WAS TAKEN PAST THE FEED'S FAR END (140 to the left: the pin beyond the far label, the feed from the far end to the pin, the label on the pin): 40 up the device's own pin column is refused, as it is from the loaded sheet, and the sheet is as it was. Before this issue that second move was made: the stray piece of the first move, from the pin back to where the label had stood, held the label, and the short wire of the second press went round the pin below. Without the stray piece the sheet is one of the loaded sheet's kind, and the refusal that holds there holds here (the wires after the first move; the sheet after the refused move is the sheet before it)" \
        [list $w1 [expr {[state] eq $s1}]] {60,20-100,20 1}
}

# ── a tail drawn from the labelled pin along the pin's way out; the device moved across it ─
group D {
    # the device with one more pin, `z`, alone on its right side (x 400 with the device at 300,0;
    # y -40), and a feed with a label on each of the five left pins. Moved by the pitch of its
    # left pins the two orthogonal routes change the nets and the rigid one is kept, and then the
    # short wire of the press is laid anew as three pieces round z's way out.
    set SYM6 [file join $scratch col5z.sym]
    set f [open $SYM5] ; set s [read -nonewline $f] ; close $f
    wfile $SYM6 "$s\nL 4 80 -40 100 -40 {}\nB 5 97.5 -42.5 102.5 -37.5 {name=z dir=inout}"
    set BOX "C {$SYM6} 300 0 0 0 {name=x1}"
    set i 0
    foreach y {-40 -20 0 20 40} { append BOX "\nN 140 $y 200 $y {}\n[L lab_pin 140 $y lf$i A$i]" ; incr i }
    # the wires right of the device's body, and one arrangement: after the move [the label, those
    # wires, the free ends, slanted wires, the nets as loaded]; after the move back [those wires]
    proc right {} { set o {} ; foreach w [wires] { if {[lindex [split $w ,] 0] >= 350} { lappend o $w } } ; return $o }
    proc shift {text dx dy {trim 1} {enforce 1}} {
        sheet $text $trim $enforce ; set n0 [nets]
        pick x1 ; mv $dx $dy
        set a [list [lsearch -inline [places] lm@*] [right] [free_ends] [slanted] [expr {[nets] eq $n0}]]
        pick x1 ; mv [expr {-$dx}] [expr {-$dy}]
        lappend a [right]
    }
    proc across {text dy {trim 1} {enforce 1}} { shift $text 0 $dy $trim $enforce }
    set TAIL "$BOX\n[L lab_pin 400 -40 lm M1]\nN 400 -40 480 -40 {}"
    check "F2397-D1 A TAIL DRAWN FROM THE LABELLED PIN ON ALONG THE PIN'S WAY OUT, TO A FREE END, AND THE DEVICE MOVED ACROSS IT (20 down, the pitch of its other pins: the move that is kept is the rigid one, and the short wire of the press is laid anew as three pieces round the pin's way out, the last of them along the line the tail had): the label is on the pin, the tail runs from the pin to its own free end in two wires, and that free end is the only one: no piece of the short wire is left hanging on the tail. Nothing is slanted, the nets are the loaded ones; after the move back the tail is the one wire it was (20 down: the label, the wires right of the device, the free ends, slanted wires, the nets as loaded, those wires after the move back; then the same 20 up)" \
        [list [across $TAIL 20] [across $TAIL -20]] \
        {{lm@400,-20 {400,-20-480,-20 480,-40-480,-20} 480,-40 0 1 400,-40-480,-40} {lm@400,-60 {400,-60-480,-60 480,-60-480,-40} 480,-40 0 1 400,-40-480,-40}}
    set a {}
    foreach trim {1 0} { lappend a [lrange [across $TAIL 20 $trim 0] 0 4] }
    check "F2397-D2 THE SAME WITH `autotrim_wires` OFF (20 down): the label on the pin, the tail in two wires to its own free end, no other free end, nothing slanted, the nets as loaded. WITH THE REFUSAL OFF (`fluid_enforce_invariants` 0) NOTHING IS TAKEN OUT (row A3 says why): the short wire's pieces stand there as before this issue, the first of them from the place the label left, which is a free end beside the tail's own; the nets are the loaded ones (the tidy off; then the refusal off with the tidy on and off: each answer once)" \
        [list [lrange [across $TAIL 20 0 1] 0 4] [lsort -unique $a]] {{lm@400,-20 {400,-20-480,-20 480,-40-480,-20} 480,-40 0 1} {{lm@400,-20 {400,-20-410,-20 400,-40-410,-40 410,-20-480,-20 410,-40-410,-20 480,-40-480,-20} {400,-40 480,-40} 0 1}}}
    set SHORT "$BOX\n[L lab_pin 400 -40 lm M1]\nN 400 -40 410 -40 {}"
    set UP    "$BOX\n[L lab_pin 400 -40 lm M1]\nN 400 -40 400 -120 {}"
    check "F2397-D3 WHAT STAYS THERE: A TAIL THAT ENDS WHERE THE SHORT WIRE TURNS (10 long: the short wire's second piece lies on the tail's own second piece and ends on the tail's free end), and A TAIL STRAIGHT UP FROM THE PIN WITH THE DEVICE MOVED UP ALONG IT. Each tail keeps every piece and its free end: the walk that takes the short wire out does not go over a place where a wire of the loaded sheet ended (10 long, 20 down: the label, the wires right of the device, the free ends, slanted wires, the nets as loaded; straight up, 20 up: the same)" \
        [list [lrange [across $SHORT 20] 0 4] [lrange [across $UP -20] 0 4]] \
        {{lm@400,-20 {400,-20-410,-20 410,-40-410,-20} 410,-40 0 1} {lm@400,-60 {400,-120-410,-120 400,-60-410,-60 410,-120-410,-60} 400,-120 0 1}}
    set T20 "$BOX\n[L lab_pin 400 -40 lm M1]\nN 400 -40 420 -40 {}"
    check "F2397-D4 A FREE END THAT THE USER DREW LIES ON THE SHORT WIRE AS IT WAS LAID, AND IS KEPT WITH ITS COPPER TO THE PIN. A tail 20 long and the device moved 20 to the right and 20 down: the tail is laid anew from the pin out and joins the short wire, whose last piece runs over the tail's free end to the place the label left; that piece is cut back to the free end, not taken out whole with the piece before it. A tail 10 long and the device moved 20 to the right along it, past its free end: the short wire lies over the whole tail, and is cut back to the tail's free end; moved back, the tail is the wire that was drawn (the wire is the tail's own then, from before the press, and is cut back to the tail's own free end all the same). In both the free end the user drew is the one free end, on copper that reaches the pin; the label is on the pin, nothing is slanted, the nets are the loaded ones (20 long, 20 right and 20 down: the label, the wires right of the device, the free ends, slanted wires, the nets as loaded; then 10 long, 20 right: the same and the wires after the move back)" \
        [list [lrange [shift $T20 20 20] 0 4] [shift $SHORT 20 0]] \
        {{lm@420,-20 {420,-20-430,-20 420,-40-430,-40 430,-40-430,-20} 420,-40 0 1} {lm@420,-40 410,-40-420,-40 410,-40 0 1 400,-40-410,-40}}
    # a resistor: both orthogonal routes keep the nets, so a move neither along nor across the
    # tail is made as a corner and the move back is made too
    sheet "C {devices/res.sym} 800 300 0 0 {name=R9 value=1k}\n[L lab_pin 800 270 lm M1]\nN 800 270 800 260 {}"
    set n0 [nets]
    pick R9 ; mv 20 20
    set a [list [lsearch -inline [places] lm@*] [wires] [free_ends]]
    pick R9 ; mv -20 -20
    lappend a [lsearch -inline [places] lm@*] [expr {{800,260-800,270} in [wires]}] [expr {[nets] eq $n0}]
    check "F2397-D5 THE WALK DOES NOT GO ON OVER A PLACE WHERE A WIRE OF THE SHEET ENDED. A resistor, a label on its upper pin, a tail 10 long straight up from the pin; the resistor 20 to the right and 20 down (the tail's free end stays, a corner joins it to the pin), then back: the tail is there again from the pin to its free end. The short wire of the second move is taken out up to the corner the first move laid, where two wires of the sheet ended, and no further: beyond it is the tail (after the first move: the label, the wires, the free ends; after the move back: the label, the tail is among the wires, the nets as loaded)" \
        $a {lm@820,290 {800,260-820,260 820,260-820,290} 800,260 lm@800,270 1 1}
    set BOX0 "C {$SYM6} 300 0 0 0 {name=x1}"
    check "F2397-D6 A PLACE WHERE WIRES OF THE SHEET MET IS NO FREE END, AND THE SHORT WIRE IS NOT CUT BACK TO IT. The device with nothing on its left pins, a tail from the labelled pin to a second label of the net at its far end; 20 to the left and 20 down (the tail stays, a corner joins it to the pin), then back: the loaded sheet. The short wire of the move back runs over the place where the corner met the tail, and goes out whole (the label on the pin after the first move, the wires, the free ends, slanted wires, the nets as loaded, the move back gives the loaded sheet)" \
        [there_back "$BOX0\n[L lab_pin 400 -40 lm M1]\n[L lab_pin 480 -40 lz M1]\nN 400 -40 480 -40 {}" x1 -20 20] \
        {lm@380,-20 {380,-20-390,-20 390,-40-390,-20 390,-40-480,-40} {} 0 1 1}
    sheet "$BOX0\n[L lab_pin 400 -40 lm M1]\nN 400 -40 480 -40 {}"
    pick x1 w:440,-40 ; mv 100 0
    check "F2397-D7 AN END THAT THE MOVE TOOK ALONG IS NO STOP EITHER. The tail picked with the device, both 100 to the right: the short wire runs from the place the label left to the pin, over the place where the tail's free end stood before the move, and goes out whole; the tail is the one wire from the pin to its free end, which is the one free end (the label, the wires right of the label's old place, the free ends)" \
        [list [lsearch -inline [places] lm@*] [right] [free_ends]] {lm@500,-40 500,-40-580,-40 580,-40}
    # the label at the FAR end of a short feed. A second device stands to the left, mirrored, its
    # middle pin at 60,-20; a long wire with a label on it runs from that pin to the second pin of
    # the first device, and under it a feed 40 long ends on the third pin, the label `lm` at its
    # far end. A label `lk` stands on the first device's bare fifth pin: the press ties the two by
    # a short wire. The first device 30 to the left and 20 up: its third pin lands on the line the
    # long wire has, 10 short of the label's column, and the two feeds are laid through one corner.
    set FAR "$X\nC {$SYM5} -40 -20 0 1 {name=x2}\nN 60 -20 200 -20 {}\n[L lab_wire 120 -20 lw S1]\nN 160 0 200 0 {}\n[L lab_pin 160 0 lm M1]\n[L lab_pin 200 40 lk K1]"
    # the same seen in a mirror: the feeds run to the right, the device 30 to the right and 20 up
    set RAF "C {$SYM5} 0 0 0 1 {name=x1}\nC {$SYM5} 340 -20 0 0 {name=x2}\nN 100 -20 240 -20 {}\n[L lab_wire 180 -20 lw S1]\nN 100 0 140 0 {}\n[L lab_pin 140 0 lm M1]\n[L lab_pin 100 40 lk K1]"
    foreach v {a b a0 b0} { set $v {} }
    foreach {trim enforce} {1 1  0 1  1 0  0 0} {
        sheet $FAR $trim $enforce ; set n0 [nets]
        pick x1 ; mv -30 -20
        lappend [expr {$enforce ? {a} : {a0}}] [list [lsearch -inline [places] lm@*] [lsearch -all -inline -not [wires] *,40] [free_ends] [slanted] [expr {[nets] eq $n0}]]
        sheet $RAF $trim $enforce ; set n0 [nets]
        pick x1 ; mv 30 -20
        lappend [expr {$enforce ? {b} : {b0}}] [list [lsearch -inline [places] lm@*] [lsearch -all -inline -not [wires] *,40] [free_ends] [slanted] [expr {[nets] eq $n0}]]
    }
    check "F2397-D8 A LABEL THAT GOES TO THE PIN FROM THE FAR END OF A SHORT FEED LEAVES NO LOOSE WIRE EITHER. Two devices, a long labelled wire between a pin of each, and under it a feed 40 long that ends on the next pin of the moved device, its label at the far end; a label on a bare pin of the moved device; the device 30 to the left and 20 up, so that the fed pin lands on the long wire's line. The label is on the pin, and no wire hangs from the long wire's corner down to the place the label left: there is no free end, nothing is slanted, the nets are the loaded ones; the same with `autotrim_wires` off; and the same with the whole sheet seen in a mirror, the feeds to the right and the device 30 to the right and 20 up. WITH THE REFUSAL OFF NOTHING IS TAKEN OUT (row A3 says why) and that wire hangs there as before this issue, its free end on the place the label left (the label, the wires that do not end on the bare pin's label, the free ends, slanted wires, the nets as loaded: each answer once; the mirrored sheet's; then the two with the refusal off)" \
        [list [lsort -unique $a] [lsort -unique $b] [lsort -unique $a0] [lsort -unique $b0]] \
        {{{lm@170,-20 {160,-40-160,-20 160,-40-170,-40 160,20-170,20 60,-20-160,-20} {} 0 1}} {{lm@130,-20 {130,-40-140,-40 130,20-140,20 140,-20-240,-20 140,-40-140,-20} {} 0 1}} {{lm@170,-20 {160,-20-160,0 160,-40-160,-20 160,-40-170,-40 160,20-170,20 60,-20-160,-20} 160,0 0 1}} {{lm@130,-20 {130,-40-140,-40 130,20-140,20 140,-20-140,0 140,-20-240,-20 140,-40-140,-20} 140,0 0 1}}}
    sheet "$BOX\n[L lab_pin 400 -40 lm M1]\n[L lab_pin 480 -40 lz M1]\nN 400 -40 480 -40 {}" ; set n0 [nets]
    pick x1 ; mv 0 20
    check "F2397-D9 NOR DOES A SECOND LABEL OF THE NET, AT THE FAR END OF THE TAIL, WHEN IT COMES ALONG. The device with its five feeds, the label on the pin `z`, a tail from the pin to a second label of the net; the device 20 down. No wire is left with a free end where the second label stood, and the nets are the loaded ones (the free ends, the nets as loaded)" \
        [list [free_ends] [expr {[nets] eq $n0}]] {{} 1}
    # the stop that keeps a far label's feed: the label's own pin on the place. The feed of the third pin 80 long, the
    # label `lm` at its far end, a label on the bare fifth pin (the press makes a short wire, so `lm` is marked); a
    # T (a wire from the feed's middle down to a free end), or a pin of a resistor, 40 from the far end; the device
    # 40 to the right: the far end plus the move is exactly the T. `lm` stays, and with it every wire.
    set a {}
    foreach {what extra} [list T "N 160 0 160 80 {}" R "C {devices/res.sym} 160 30 0 0 {name=R1 value=1k}"] {
        foreach trim {1 0} {
            sheet "$X\n[L lab_pin 200 40 lk K1]\nN 120 0 200 0 {}\n[L lab_pin 120 0 lm M1]\n$extra" $trim ; set n0 [nets]
            pick x1 ; mv 40 0
            lappend a [list $what $trim [lsearch -inline [places] lm@*] [lsearch -all -inline [wires] *,0-*,0] [free_ends] [expr {[nets] eq $n0}]]
        }
    }
    check "F2397-D10 A FAR LABEL THAT STAYS KEEPS ITS FEED, ALSO WHERE A T OR ANOTHER DEVICE'S PIN STANDS ON THE FEED AT EXACTLY THE MOVE'S DISTANCE FROM THE FAR END. A feed 80 long with its label at the far end, a wire down from its middle to a free end (then: a pin of a resistor there), 40 from the far end; the device 40 to the right, the tidy on and off. The feed is stretched, the label stays on its far end and is itself the pin that stops the walk there: the feed still runs from the far end to the pin (in one wire, or in two cut where the wire down or the resistor's pin stands on it), the wire down keeps its free end, the nets are the loaded ones. Without that stop the feed, a wire from before the press, would be cut back from the far end to the T, which stands where the rule for the label on the pin looks for the pin (the T or the resistor, the tidy, the label, the wires on the feed's line, the free ends, the nets as loaded)" \
        $a {{T 1 lm@120,0 {120,0-160,0 160,0-240,0} 160,80 1} {T 0 lm@120,0 {120,0-160,0 160,0-240,0} 160,80 1} {R 1 lm@120,0 {120,0-160,0 160,0-240,0} {} 1} {R 0 lm@120,0 120,0-240,0 {} 1}}
    file delete $SYM6
}

# ── the end ──────────────────────────────────────────────────────────────────────────────
catch {xschem abort_operation}
xschem set_modify 0
xschem clear force
file delete $SYM5
check "F2397-E1 nothing of the suite is left beside its sheet" [lsort [glob -nocomplain -directory $scratch -tails *]] {sheet.sch}
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
