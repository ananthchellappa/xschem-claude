# test_a_wire_answers_within_one_grid_step_2385.tcl -- issue 2385
#
# Where a crosshair stands for the pointer (the Cadence settings: every action is at a snap
# point) a pin answers no further than one snap step of the sheet from itself (issue 2305). A
# wire answered from the whole pick distance of the SCREEN, which grows on the sheet as the
# drawing shrinks: in the view of a whole sheet a place inside a device's box, out of every
# pin's reach, two or three snap steps from the end of the wire on a pin, took the WIRE and not
# the device, and a place two or three steps beside a wire on the empty sheet took the wire.
# Now a wire answers there from the smaller of the screen's distance and one snap step (ten
# units, or the snap step where that is larger: the pin's own bound), its edge counted as
# there, and never from less than one third of the screen's distance: in a view zoomed far out
# one snap step is a pixel or two, and there the wire answers from that stretch of the screen.
# Without a crosshair that stands for the pointer a wire answers as before. The line of
# a click in the session log carries the wire's distance where it is another one than the
# view's (`-wire <d>`), so the line given again takes what the session took.
#
#   P*  the fixture is what the rows read; the views
#   A*  inside a device's box, on its bar, 20 and more from the end of the wire on its pin
#   B*  beside a wire on the empty sheet: on it, one, two and three snap steps away
#   C*  without a crosshair that stands for the pointer: as before at each of those places;
#       the full-size crosshair; pin selection off
#   D*  zoomed in until the screen's distance is the smaller one: as before
#   E*  the snap step: the wire's bound is the pin's own at every snap, in the views where one
#       snap step is more than a third of the screen's distance
#   N*  the views zoomed far out, where a third of the screen's distance is more than one snap
#       step: the wire answers from that third, the pin from one step as before
#   F*  the other doors of the one look: the dashed outline (display), Shift and a click, a
#       press and a drag, the clicks that deselect, the keys that wait for a click (`m`, `c`,
#       `d`), the net highlight mode, the commands that are given a place
#   S*  `xschem select_at` and its words `-pick` and `-wire`
#   U*  one key further on: the Delete key and `u` after the click
#   R*  a real pointer on the display (needs XTEST on an Xvfb of this machine)
#   L*  the session log's line of a click, given again here and in a fresh xschem (with --logdir)
#
# Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_a_wire_answers_within_one_grid_step_2385
source [file join [file dirname [info script]] scratch.tcl]
set suite_name wire_one_grid_step_2385
set here [file normalize [file dirname [info script]]]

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
set scratch [test_scratch $suite_name]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
# every sheet of the suite is a named file in the scratch folder; no autosave file beside it
set ::autosave_backup 0
set ::no_recent_files 1
# the settings of the user's form that the press reads (src/cadence_style_rc)
foreach v {cadence_compat fluid_editing orthogonal_wiring autotrim_wires fluid_enforce_invariants
           persistent_command intuitive_interface en_pin_select incremental_select} { set ::$v 1 }
set ::enable_stretch 0 ; set ::infix_interface 0 ; set ::escape_deselects 0
set ::hover_highlight 1 ; set ::flylines 0
# the crosshair: on and standing for the pointer (the user's form), or off (the stock settings)
proc xhair {on} {
    set ::draw_crosshair $on ; set ::use_cursor_for_selection $on ; set ::crosshair_size 2 ; set ::snap_cursor $on
}
# the places of the clicks are worked out from the zoom the rows set: the window's own size first
if {$GUI} {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}
set tks [expr {$GUI ? [tk scaling] : 1.0}]

set HEAD "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}\n"
proc wfile {f t} { set fd [open $f w] ; puts -nonewline $fd $t ; close $fd }
# A device with a box of 80 by 80, a pin B on the middle of its left edge, a lead of 20 from the
# pin to a bar, a pin E on the middle of its right edge. Placed at 300,-300: B at 270,-300, the
# bar at x=290, the box's left edge (the pin's square counted) at 267.5.
wfile [file join $scratch dev2385.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -30 -40 50 -40 {}\nL 4 50 -40 50 40 {}\nL 4 50 40 -30 40 {}\nL 4 -30 40 -30 -40 {}\nL 4 -30 0 -10 0 {}\nL 4 -10 -20 -10 20 {}\nB 5 -32.5 -2.5 -27.5 2.5 {name=B dir=inout}\nB 5 47.5 -2.5 52.5 2.5 {name=E dir=inout}\n"
# The sheet: the device X1 with a wire that ends on its pin B; a wire alone on the empty sheet;
# a resistor alone (its pin P at 1000,-330 is asked for the pin's own reach).
set SHEET [file join $scratch wire2385.sch]
set b "C {[file join $scratch dev2385.sym]} 300 -300 0 0 {name=X1}\n"
append b "N 200 -300 270 -300 {lab=BASE}\nC {devices/lab_pin.sym} 200 -300 0 0 {name=lb lab=BASE}\n"
append b "N 600 -300 800 -300 {lab=LONE}\nC {devices/lab_pin.sym} 600 -300 0 0 {name=ll lab=LONE}\n"
append b "C {devices/res.sym} 1000 -300 0 0 {name=R1 value=1k}\n"
wfile $SHEET $HEAD$b
proc sheet {} {
    catch {xschem abort_operation} ; xschem set_modify 0 ; xschem clear force
    xschem load $::SHEET ; xschem unselect_all
    catch {xschem unhilight_all}
    wnames
}
# the two wires by their number on the sheet as loaded (a wire in hand in mid drag is read by
# its number: its place and its net's name change while it moves)
proc wnames {} {
    array unset ::WN
    for {set i 0} {$i < [xschem get wires]} {incr i} {
        lassign [xschem wire_coord $i] a b c d
        set ::WN($i) [expr {$a == 200 || $c == 200 ? {BASE} : ($a == 600 || $c == 600 ? {LONE} : "wire($a,$b,$c,$d)")}]
    }
}
# the view: T is the screen's pick distance (12 pixels times the display's scaling) in units of
# the sheet; the place (cx,cy) of the sheet stands at pixel 300,300
proc view {T {cx 290} {cy -300}} {
    set z [expr {$T / (12.0 * $::tks)}]
    xschem origin [expr {300 * $z - $cx}] [expr {300 * $z - $cy}] $z
    if {$::GUI} { update idletasks ; xschem callback .drw 7 100 100 0 0 0 0 }
    return [expr {12.0 * [xschem get zoom] * $::tks}]
}
proc scr {x y} {
    set xo [xschem get xorigin] ; set yo [xschem get yorigin] ; set zm [xschem get zoom]
    list [expr {int(round(($x + $xo) / $zm))}] [expr {int(round(($y + $yo) / $zm))}]
}
set LAST {300 300}
proc hover {x y {st 0}} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy] ; xschem callback .drw 6 $sx $sy 0 0 0 $st ; if {$::GUI} { update idletasks } }
proc press {x y {st 0}} { hover $x $y $st ; lassign $::LAST sx sy ; xschem callback .drw 4 $sx $sy 0 1 0 $st }
proc release {x y {st 0}} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy] ; xschem callback .drw 5 $sx $sy 0 1 0 [expr {$st | 256}] ; if {$::GUI} { update idletasks } }
proc clickat {x y {st 0}} { press $x $y $st ; release $x $y $st }
proc key {k {st 0}} { lassign $::LAST mx my ; xschem callback .drw 2 $mx $my $k 0 0 $st ; if {$::GUI} { update idletasks } }
proc tidy {} { catch {xschem abort_operation} ; xschem unselect_all ; catch {xschem unhilight_all} ; xschem set_modify 0 }
# what is named, by what a designer sees: `X1` a device, `X1.B` a pin of it, `BASE` or `LONE`
# the wire of that net
proc iname {i} { return [xschem getprop instance $i name] }
proc wname {i} { return [expr {[info exists ::WN($i)] ? $::WN($i) : "wire#$i"}] }
proc okey {d} {
    if {$d eq {}} { return {} }
    if {[llength $d] == 4} { lassign $d t i c } else { set t [dict get $d type] ; set i [dict get $d index] ; set c [dict get $d layer] }
    if {$t eq {instance}} { return [iname $i] }
    if {$t eq {pin}} { return "[iname $i].[lindex [xschem instance_pins [iname $i]] $c]" }
    if {$t eq {wire}} { return [wname $i] }
    return $t
}
proc sel {} { set o {} ; foreach d [xschem selection] { lappend o [okey $d] } ; return [lsort $o] }
proc pick {x y {st 0}} { tidy ; clickat $x $y $st ; set s [sel] ; return $s }
proc hov {x y} { hover $x $y ; return [okey [xschem hover]] }
proc wl {} {
    set o {}
    for {set i 0} {$i < [xschem get wires]} {incr i} {
        lassign [xschem wire_coord $i] a b c d
        if {$a > $c || ($a == $c && $b > $d)} { lassign [list $c $d $a $b] a b c d }
        lappend o [format {%g,%g-%g,%g} $a $b $c $d]
    }
    return [lsort $o]
}
proc snap {} { set o {} ; for {set i 0} {$i < [xschem get instances]} {incr i} { set c [xschem instance_coord $i] ; lappend o [lindex $c 0]=[lindex $c 2],[lindex $c 3] } ; return [list [lsort $o] [wl]] }
proc drag_kind {x y dx dy} {
    press $x $y
    for {set i 1} {$i <= 6} {incr i} { hover [expr {$x + $dx * $i / 6.0}] [expr {$y + $dy * $i / 6.0}] 256 }
    set u [xschem get ui_state] ; set s [sel]
    catch {xschem abort_operation}
    release [expr {$x + $dx}] [expr {$y + $dy}]
    catch {xschem abort_operation}
    xschem unselect_all
    return [list [expr {($u & 32) ? {MOVE} : (($u & 16) ? {RECT} : (($u & 1) ? {WIRE} : "OTHER$u"))}] $s]
}
proc logfile {} { if {[catch {xschem get actionlog_filename} f]} { return {} } ; return $f }
proc logsize {} { set f [logfile] ; if {$f eq {} || ![file exists $f]} { return 0 } ; file size $f }
proc loggained {n0} {
    set f [logfile] ; if {$f eq {} || ![file exists $f]} { return {} }
    set fd [open $f r] ; seek $fd $n0 ; set t [read $fd] ; close $fd
    set o {}
    foreach l [split [string trimright $t \n] \n] { if {$l ne {} && ![string match {#*} $l]} { lappend o $l } }
    return $o
}
set LOGGED [expr {[logfile] ne {} && [file exists [logfile]]}]

# the views: FAR, the screen's distance 35 units (the view the user's start leaves on a bench
# sheet has about that); WIDE 100; NEAR 8, zoomed in until the screen's distance is less than
# one snap step; ONESTEP 28, where a third of the screen's distance is under one snap step of 10
# (the wire answers from one step); OUT 67, zoomed out until that third is a little over 22 units
set FAR 35.0 ; set WIDE 100.0 ; set NEAR 8.0 ; set ONESTEP 28.0 ; set OUT 67.0
# the places: BAR on the device's bar, 20 from its pin B and from the end of the wire on it;
# ON the lone wire, T1, T2, T3 one, two and three snap steps beside it
set BAR {290 -300} ; set ON {700 -300} ; set T1 {700 -290} ; set T2 {700 -280} ; set T3 {700 -270}

# ---------------------------------------------------------------- P: the fixture
sheet
group P {
    check "J2385-P1 the fixture: the device X1 with its pin B at 270,-300 where the wire BASE ends and its pin E at 350,-300; the wire LONE from 600,-300 to 800,-300; the resistor's pin P at 1000,-330" \
        [list [lrange [xschem instance_pin_coord X1 name B] 1 2] [lrange [xschem instance_pin_coord X1 name E] 1 2] [wl] [lrange [xschem instance_pin_coord R1 name P] 1 2]] \
        {{270 -300} {350 -300} {200,-300-270,-300 600,-300-800,-300} {1000 -330}}
    set o {}
    foreach T [list $FAR $WIDE $NEAR $ONESTEP $OUT] { lappend o [format %.6g [view $T]] }
    check "J2385-P2 the views: the screen's pick distance (12 pixels times the display's scaling) is 35, 100, 8, 28 and 67 units of the sheet" $o {35 100 8 28 67}
}

# ---------------------------------------------------------------- A: inside the device's box
group A {
    xhair 1 ; view $FAR
    check "J2385-A1 (a crosshair stands for the pointer, the screen's distance 35) a click on the device's bar (290,-300), 20 from its pin and from the end of the wire on it: the DEVICE is selected" \
        [pick 290 -300] X1
    check "J2385-A2 (the same) a click on the bar one step up (290,-310) and one step further in (300,-300): the DEVICE at both" \
        [list [pick 290 -310] [pick 300 -300]] {X1 X1}
    check "J2385-A3 CONTROL (the same) a click on the pin's own point (270,-300) and on the lead one step from it (280,-300): the PIN, as before" \
        [list [pick 270 -300] [pick 280 -300]] {X1.B X1.B}
    check "J2385-A4 CONTROL (the same) a click in the middle of the box (310,-300), which no wire reaches: the device, as before" \
        [pick 310 -300] X1
}

# ---------------------------------------------------------------- B: beside a wire on the empty sheet
group B {
    xhair 1 ; view $FAR 700 -300
    check "J2385-B1 CONTROL (a crosshair stands for the pointer, the screen's distance 35) a click on the wire (700,-300) and one snap step beside it, below and above (700,-290 and 700,-310): the wire at all three" \
        [list [pick 700 -300] [pick 700 -290] [pick 700 -310]] {LONE LONE LONE}
    check "J2385-B2 (the same) a click two snap steps beside the wire (700,-280) and three (700,-270), on the empty sheet: NOTHING is selected" \
        [list [pick 700 -280] [pick 700 -270]] {{} {}}
    check "J2385-B3 (the same) a click two snap steps above the wire (700,-320): nothing" [pick 700 -320] {}
}

# ---------------------------------------------------------------- C: without a crosshair that stands for the pointer
group C {
    xhair 0 ; view $FAR
    set a [list [pick 290 -300]]
    view $FAR 700 -300
    lappend a [pick 700 -290] [pick 700 -280] [pick 700 -270]
    check "J2385-C1 CONTROL (no crosshair: the stock form; the screen's distance 35) the same places take the wire, as before: the device's bar the wire on its pin, one, two and three steps beside the lone wire that wire" \
        $a {BASE LONE LONE LONE}
    # a crosshair that is drawn and does NOT stand for the pointer (the small one, the cursor
    # still selects): the place asked is the arrow's own
    set ::draw_crosshair 1 ; set ::use_cursor_for_selection 0 ; set ::crosshair_size 2 ; set ::snap_cursor 0
    check "J2385-C2 CONTROL (a small crosshair is drawn and the arrow still selects) two and three steps beside the lone wire: the wire, as before" \
        [list [pick 700 -280] [pick 700 -270]] {LONE LONE}
    # the full-size crosshair hides the arrow and stands for it
    set ::draw_crosshair 1 ; set ::use_cursor_for_selection 0 ; set ::crosshair_size 0 ; set ::snap_cursor 1
    check "J2385-C3 (the full-size crosshair, which stands for the pointer) one step beside the lone wire: the wire; two steps: nothing" \
        [list [pick 700 -290] [pick 700 -280]] {LONE {}}
    xhair 1
    # the bound follows the crosshair alone: pin selection off
    set ::en_pin_select 0
    view $FAR
    set a [list [pick 290 -300]]
    view $FAR 700 -300
    lappend a [pick 700 -290] [pick 700 -280]
    set ::en_pin_select 1
    check "J2385-C4 (a crosshair stands for the pointer, pin selection OFF) the device's bar takes the device, one step beside the lone wire the wire, two steps beside it nothing: the bound does not wait for pin selection" \
        $a {X1 LONE {}}
}

# ---------------------------------------------------------------- D: zoomed in
group D {
    xhair 1 ; view $NEAR 700 -300
    check "J2385-D1 CONTROL (a crosshair stands for the pointer; zoomed in until the screen's distance is 8 units) on the wire: the wire; one snap step beside it: nothing, as before (the screen's distance is the smaller one)" \
        [list [pick 700 -300] [pick 700 -290]] {LONE {}}
}

# ---------------------------------------------------------------- E: the snap step
# the furthest place straight below the lone wire's middle that `xschem object_at` answers the
# wire from, and the furthest straight above the resistor's pin P that `xschem pin_at` answers
# that pin from, read every half unit up to 60
proc wire_reach {} { set r 0 ; for {set d 0.5} {$d <= 60} {set d [expr {$d + 0.5}]} { if {[okey [xschem object_at 700 [expr {-300 + $d}]]] eq {LONE}} { set r $d } } ; return $r }
proc pin_reach {} { set r 0 ; for {set d 0.5} {$d <= 60} {set d [expr {$d + 0.5}]} { if {[lindex [xschem pin_at 1000 [expr {-330 - $d}]] 2] eq {R1}} { set r $d } } ; return $r }
group E {
    xhair 1
    set w {} ; set p {}
    foreach {s T} {10 25.0 20 50.0 40 100.0 5 25.0 2.5 25.0} { view $T 700 -300 ; xschem set cadsnap $s ; lappend w [format %g [wire_reach]] ; lappend p [format %g [pin_reach]] }
    xschem set cadsnap 10
    check "J2385-E1 (a crosshair stands for the pointer; each in a view whose screen distance is two and a half times the bound, so that a third of it is under one step) ONE BOUND FOR A WIRE AND A PIN: under the snap steps 10, 20, 40, 5 and 2.5 the wire answers `xschem object_at` from as far as the pin answers `xschem pin_at`: one snap step, never less than ten units" \
        [list $w $p] {{10 20 40 10 10} {10 20 40 10 10}}
    xhair 0 ; view $WIDE 700 -300
    set w {} ; foreach s {10 20} { xschem set cadsnap $s ; lappend w [format %g [wire_reach]] }
    xschem set cadsnap 10
    check "J2385-E2 CONTROL (no crosshair; the screen's distance 100) the wire answers `xschem object_at` from further than the 60 units the row reads, under the snap steps 10 and 20, as before" $w {60 60}
    xhair 1
    # the views of these clicks keep a pixel well under half a snap step
    view 50.0 700 -300
    xschem set cadsnap 20
    set a [list [pick 700 -280] [pick 700 -260]]
    view $FAR 700 -300
    xschem set cadsnap 5
    lappend a [pick 700 -290] [pick 700 -285]
    xschem set cadsnap 10
    check "J2385-E3 (a crosshair stands for the pointer) by the click: under a snap of 20, the screen's distance 50, the wire is taken from 20 away and not from 40; under a snap of 5, the screen's distance 35, from 10 away and not from 15" \
        $a {LONE {} LONE {}}
}

# ---------------------------------------------------------------- N: zoomed far out
group N {
    xhair 1 ; view $OUT 700 -300
    set a [list [format %g [wire_reach]] [format %g [pin_reach]]]
    view $WIDE 700 -300 ; lappend a [format %g [wire_reach]] [format %g [pin_reach]]
    check "J2385-N1 (a crosshair stands for the pointer; zoomed out) THE WIRE ANSWERS FROM A THIRD OF THE SCREEN'S DISTANCE where that is more than one snap step: with the screen's distance 67 `xschem object_at` finds the wire from 22 units and no further, with 100 from 33 (read every half unit); the pin answers `xschem pin_at` from one step, ten units, in both" \
        $a {22 10 33 10}
    view $OUT 700 -300
    check "J2385-N2 (the same, the screen's distance 67) a click two snap steps beside the lone wire (700,-280) takes the wire; three steps beside it (700,-270) takes nothing" \
        [list [pick 700 -280] [pick 700 -270]] {LONE {}}
    if {$GUI} {
        check "J2385-N3 (the same) the dashed outline before the press: on the wire two steps beside it, on nothing three steps beside it" \
            [list [hov 700 -280] [hov 700 -270]] {LONE {}}
    } else {
        puts "skip: J2385-N3 the dashed outline two and three steps beside the wire in the far view -- no display here; the row runs on the display arm"
    }
    xhair 0
    set a [list [pick 700 -270]]
    xhair 1
    check "J2385-N4 CONTROL (no crosshair, the screen's distance 67) three steps beside the lone wire: the wire, as before" $a LONE
    set a {}
    foreach T {45.0 67.0} { view $T ; lappend a [pick 290 -300] }
    check "J2385-N5 THE DEVICE'S BAR, 20 UNITS FROM THE END OF THE WIRE ON ITS PIN, IN TWO FAR VIEWS (a crosshair stands for the pointer): with the screen's distance 45 (a third of it is 15) the device; with 67 (a third is over 22, more than those 20 units) the WIRE is the nearer one that answers and is taken" \
        $a {X1 BASE}
    xschem set cadsnap 20 ; view $WIDE 700 -300
    set a [list [format %g [wire_reach]]]
    xschem set cadsnap 40
    lappend a [format %g [wire_reach]]
    xschem set cadsnap 10
    check "J2385-N6 (a crosshair stands for the pointer, the screen's distance 100: a third of it is 33) under a snap of 20 the wire answers from that third, 33 units; under a snap of 40 from one step, 40: the larger of the two" $a {33 40}
}

# ---------------------------------------------------------------- F: the other doors of the one look
group F {
    xhair 1 ; view $FAR 500 -300
    if {$GUI} {
        check "J2385-F1 (a crosshair stands for the pointer, the screen's distance 35) the dashed outline before the press is on what the press takes: on the device at its bar, on the wire one step beside it, on nothing two and three steps beside it" \
            [list [hov 290 -300] [hov 700 -290] [hov 700 -280] [hov 700 -270]] {X1 LONE {} {}}
    } else {
        puts "skip: J2385-F1 the dashed outline at the bar and beside the wire -- no display here; the row runs on the display arm"
    }
    tidy ; xschem select instance X1 ; clickat 700 -280 1 ; set a [sel]
    tidy ; xschem select instance X1 ; clickat 700 -290 1 ; lappend a [sel]
    check "J2385-F2 (the same) the device selected, Shift and a click two steps beside the lone wire adds nothing; one step beside it adds the wire" $a {X1 {LONE X1}}
    tidy
    set a [list [drag_kind 700 -280 30 30] [drag_kind 290 -300 30 0]]
    tidy
    check "J2385-F3 (the same) a press and a drag two steps beside the lone wire is a selection rectangle with nothing in hand; on the device's bar it is a move of the DEVICE" \
        $a {{RECT {}} {MOVE X1}}
    tidy
    set a [list [drag_kind 700 -290 0 30]]
    tidy ; xschem select wire [expr {[wname 0] eq {LONE} ? 0 : 1}] ; lappend a [drag_kind 700 -300 0 30]
    tidy
    check "J2385-F4 CONTROL (the same) a press and a drag one step beside the lone wire is a move of that wire; with the wire selected a press on it and a drag is a move of it, as before" \
        $a {{MOVE LONE} {MOVE LONE}}
    set lone [expr {[wname 0] eq {LONE} ? 0 : 1}]
    tidy ; xschem select wire $lone ; clickat 700 -280 8 ; set a [list [sel]]
    tidy ; xschem select wire $lone ; clickat 700 -290 8 ; lappend a [sel]
    tidy ; xschem select wire $lone ; hover 700 -280 ; xschem deselect_mode ; clickat 700 -280 ; lappend a [sel]
    tidy ; xschem select wire $lone ; hover 700 -290 ; xschem deselect_mode ; clickat 700 -290 ; lappend a [sel]
    tidy
    check "J2385-F5 (the same) the lone wire selected: Alt and a click two steps beside it leaves it selected, one step beside it takes it off the selection; the click of the deselect mode (the key `d`) the same" \
        $a {LONE {} LONE {}}
    # the keys that wait for a click and take what is under it
    set a {}
    foreach {k bit} {109 32 99 64} {
        foreach p [list $T2 $T1] {
            tidy ; lassign $p x y
            hover $x $y ; key $k ; clickat $x $y
            lappend a [list [expr {([xschem get ui_state] & $bit) != 0}] [sel]]
            tidy
        }
    }
    check "J2385-F6 (the same) nothing selected, the key `m` and a click two steps beside the lone wire: nothing is taken up; one step beside it: the wire is taken up and moves. The key `c` and a click: the same for the copy" \
        $a {{0 {}} {1 LONE} {0 {}} {1 LONE}}
    tidy
    set a {}
    foreach p [list $T2 $T1] {
        tidy ; lassign $p x y
        hover $x $y ; xschem hilight_net_interactive ; clickat $x $y
        lappend a [xschem list_hilights]
        tidy
    }
    check "J2385-F7 (the same) the net highlight mode, a click two steps beside the lone wire highlights nothing; one step beside it highlights its net" $a {{} LONE}
    tidy
    # the commands that are given a place
    set a [list [okey [xschem object_at 700 -280]] [okey [xschem object_at 700 -290]] [okey [xschem object_at 290 -300]]]
    lappend a [xschem net_name_at 700 -280] [xschem net_name_at 700 -290]
    set fl {} ; foreach y {-280 -290} { set n ERR ; catch {set n [dict get [xschem flylines at 700 $y] net]} ; lappend fl $n }
    lappend a $fl
    tidy ; xschem select_same_net 700 -280 ; lappend a [sel]
    tidy ; xschem select_same_net 700 -290 ; lappend a [sel]
    tidy ; xschem select_grow_connected 700 -280 ; lappend a [sel]
    tidy ; xschem select_grow_connected 700 -290 ; lappend a [expr {[lsearch -exact [sel] LONE] >= 0}]
    tidy
    check "J2385-F8 (the same) the commands that are given a place look as the click does: `xschem object_at` names nothing two steps beside the lone wire, the wire one step beside it, the device on its bar; `xschem net_name_at`, `xschem flylines at`, `xschem select_same_net` and `xschem select_grow_connected` find the net one step beside the wire and nothing two steps beside it" \
        $a {{} LONE X1 {} LONE {{} LONE} {} {LONE ll} {} 1}
    xhair 0
    set a [list [okey [xschem object_at 700 -280]] [okey [xschem object_at 290 -300]] [xschem net_name_at 700 -280]]
    xhair 1
    check "J2385-F9 CONTROL (no crosshair) `xschem object_at` two steps beside the lone wire and on the device's bar names the wire, and `xschem net_name_at` the net, as before" $a {LONE BASE LONE}
}

# ---------------------------------------------------------------- S: xschem select_at and its words
proc sat {args} { tidy ; set rc [catch {xschem select_at {*}$args} e] ; set s [sel] ; return [list $rc $s] }
group S {
    xhair 1 ; view $FAR 500 -300
    check "J2385-S1 (a crosshair stands for the pointer, the screen's distance 35) `xschem select_at` with no distance looks as the click does: nothing two steps beside the lone wire, the wire one step beside it, the device on its bar" \
        [list [sat 700 -280] [sat 700 -290] [sat 290 -300]] {{0 {}} {0 LONE} {0 X1}}
    check "J2385-S2 CONTROL (the same) the line of a session log written before this rule, `xschem select_at x y -pick 35`, takes what its session took: the wire two steps beside the lone wire, the wire on the pin at the device's bar" \
        [list [sat 700 -280 -pick 35] [sat 290 -300 -pick 35]] {{0 LONE} {0 BASE}}
    check "J2385-S3 (the same) the line as it is written now, `-pick 35 -wire 10`: nothing two steps beside the lone wire, the DEVICE on its bar, the wire one step beside the lone wire" \
        [list [sat 700 -280 -pick 35 -wire 10] [sat 290 -300 -pick 35 -wire 10] [sat 700 -290 -pick 35 -wire 10]] {{0 {}} {0 X1} {0 LONE}}
    xhair 0 ; view $NEAR 500 -300
    check "J2385-S4 (no crosshair, zoomed in until the screen's distance is 8 units) the same line finds the same: `-pick 35 -wire 10` takes the device on its bar, the wire one step beside the lone wire, nothing two steps beside it; `-wire 20` alone takes the wire two steps beside it" \
        [list [sat 290 -300 -pick 35 -wire 10] [sat 700 -290 -pick 35 -wire 10] [sat 700 -280 -pick 35 -wire 10] [sat 700 -280 -wire 20]] {{0 X1} {0 LONE} {0 {}} {0 LONE}}
    # the word of a line is the wire's distance of ITS session: a view further out, whose own
    # third is more, does not lay that third over it (the line is the one row L1 reads in the log)
    xhair 1 ; view $OUT
    check "J2385-S6 (a crosshair stands for the pointer, zoomed out until the screen's distance is 67: a third of it is over the 20 units from the device's bar to the wire's end) the line of a click on the bar in a nearer view, `xschem select_at 290 -300 -pick 28 -wire 10`, given again here takes the DEVICE, as in its session; with no word the same place takes the wire there" \
        [list [sat 290 -300 -pick 28 -wire 10] [sat 290 -300]] {{0 X1} {0 BASE}}
    xhair 1 ; view $FAR 500 -300
    set a {}
    foreach w {{-wire} {-wire 0} {-wire -3} {-wire abc} {-wire 1e40}} {
        tidy ; xschem select instance X1
        set rc [catch {xschem select_at 700 -290 {*}$w} e]
        lappend a [list $rc $e [sel]]
    }
    tidy
    check "J2385-S5 `-wire` with no distance, with 0, a negative one, a word and a number past every sheet: refused with one sentence BEFORE anything is let go (the device stays selected)" \
        $a [lrepeat 5 {1 {xschem select_at: -wire needs a distance above 0.} X1}]
}

# ---------------------------------------------------------------- U: one key further on
group U {
    xhair 1 ; view $FAR 500 -300 ; sheet ; view $FAR 500 -300
    set s0 [snap]
    tidy ; clickat 290 -300 ; set a [list [sel]]
    key 65535 ; lappend a [expr {[lsearch -glob [lindex [snap] 0] X1=*] < 0}] [wl]
    key 117 ; lappend a [expr {[snap] eq $s0}]
    xschem set_modify 0 ; tidy
    clickat 700 -280 ; key 65535 ; lappend a [expr {[snap] eq $s0}] [xschem get modified]
    tidy
    check "J2385-U1 (a crosshair stands for the pointer, the screen's distance 35) a click on the device's bar and the Delete key: the DEVICE is deleted and both wires stay; `u` puts it back. A click two steps beside the lone wire and the Delete key: nothing is deleted, the sheet is not marked changed" \
        $a {X1 1 {200,-300-270,-300 600,-300-800,-300} 1 1 0}
}

# ---------------------------------------------------------------- R: a real pointer
if {!$GUI} {
    puts "skip: J2385-R1 -- the row with a real pointer needs a display"
} else {
    set RK [file join $here real_keys.py]
    set probe {} ; catch {exec python3 $RK $::env(DISPLAY) probe} probe
    if {![string match {real_keys: ok*} $probe]} {
        puts "skip: J2385-R1 -- the row with a real pointer needs python3, the X server's XTEST and a display that is an Xvfb of this machine ([string range $probe 0 120])"
    } else {
        proc rk {args} { catch {exec python3 $::RK $::env(DISPLAY) run {*}$args} o ; return $o }
        proc settle {{n 8}} { for {set i 0} {$i < $n} {incr i} { catch {update} ; after 25 } }
        proc root {x y} { lassign [scr $x $y] sx sy ; list [expr {[winfo rootx .drw] + $sx}] [expr {[winfo rooty .drw] + $sy}] }
        proc rmove {x y} { lassign [root $x $y] px py ; rk m:[expr {$px + 6}],[expr {$py + 6}] m:$px,$py ; settle 4 }
        proc rclick {x y} { lassign [root $x $y] px py ; rk m:[expr {$px + 6}],[expr {$py + 6}] m:$px,$py w:60 b:1 ; settle }
        # the outline at a place and what a click there selects; the pointer is first taken to
        # an empty place and the selection let go
        proc rplace {x y} {
            tidy ; rmove 500 -200 ; settle 2
            rmove $x $y
            set t0 [clock milliseconds] ; set h [okey [xschem hover]]
            rclick $x $y
            # the click has come when the engine has seen the button go up at that place
            while {[clock milliseconds] - $t0 < 3000 && [xschem get ui_state] & ~8} { catch {update} ; after 20 }
            return [list $h [sel]]
        }
        group R {
            sheet ; xhair 1 ; view $FAR 500 -300
            raise . ; focus -force .drw ; catch {update}
            rmove 500 -200
            set kb [test_keyboard_where .drw]
            set a [list [rplace 290 -300] [rplace 700 -290] [rplace 700 -280]]
            tidy
            check "J2385-R1 A REAL POINTER (a crosshair stands for the pointer, the screen's distance 35): on the device's bar the dashed outline is on the DEVICE and the click selects it; one step beside the lone wire the outline is on the wire and the click selects it; two steps beside it there is no outline and the click selects nothing" \
                [list $kb $a] {.drw {{X1 X1} {LONE LONE} {{} {}}}}
        }
    }
}

# ---------------------------------------------------------------- L: the session log
# lines given again in a FRESH xschem (its own process, no window, the stock settings) on the
# fixture: answers whether a line raised and what is selected
proc fresh_again {lines} {
    set lf [file join $::scratch again2385.log] ; set pr [file join $::scratch again2385.tcl]
    set out [file join $::scratch again2385.out] ; set er [file join $::scratch again2385.err]
    file delete $out
    wfile $lf "[join $lines \n]\n"
    set t "set ::autosave_backup 0 ; set ::no_recent_files 1\n"
    foreach p {iname wname okey sel} { append t [list proc $p [info args $p] [info body $p]] \n }
    append t "xschem load [list $::SHEET] ; xschem unselect_all\n"
    append t [list proc wnames {} [info body wnames]] "\nwnames\n"
    append t "set rc \[catch {replay_action_log [list $lf]} e\]\n"
    append t "set fd \[open [list $out] w\] ; puts \$fd \[list \$rc \[sel\]\] ; close \$fd\n"
    append t "xschem set_modify 0 ; exit 0\n"
    wfile $pr $t
    catch {exec timeout 150 [info nameofexecutable] --nogui --pipe -q --nolog --script $pr >& $er}
    set r NOFILE
    if {[file exists $out]} { set fd [open $out r] ; set r [string trim [read $fd]] ; close $fd }
    return $r
}
# the lines a click writes: the click, then a comment of the suite that makes the held line of
# the click be written
proc clicklines {x y} {
    tidy
    xschem log_action -noecho "# J2385-L begins"
    set n0 [logsize]
    clickat $x $y
    set s [sel]
    xschem log_action -noecho "# J2385-L ends"
    set ln [loggained $n0]
    tidy
    return [list $s $ln]
}
group L {
    if {!$LOGGED} {
        foreach r {L1 L2 L3 L4 L5 L6 L7 L8} {
            puts "skip: J2385-$r the line of a click in the session log -- the log is off here (--nolog); the row runs with --logdir and on the display lane of the full regression"
        }
    } else {
        sheet ; xhair 1 ; view $ONESTEP 500 -300
        lassign [clicklines 290 -300] took ln
        set line [lindex $ln 0]
        check "J2385-L1 (the session log; a crosshair stands for the pointer, the screen's distance 28) a click on the device's bar selects the device and writes ONE line, of the place, that ends with the view's distance and the wire's: `-pick 28 -wire 10`" \
            [list $took [llength $ln] [regexp {^xschem select_at 290 -300 -pick 28 -wire 10$} $line]] {X1 1 1}
        set a {}
        tidy ; uplevel #0 $line ; lappend a [sel]
        xhair 0 ; view $NEAR 500 -300
        tidy ; uplevel #0 $line ; lappend a [sel]
        xhair 1 ; view $ONESTEP 500 -300
        tidy
        check "J2385-L2 that line given again here selects the device: in the same view, and with no crosshair in a view zoomed in" $a {X1 X1}
        check "J2385-L3 that line given again in a fresh xschem (through the replay door, no display, the stock settings) selects the device there too" \
            [fresh_again [list $line]] {0 X1}
        # the line given again is itself written into the log of that session: as it was
        tidy
        xschem log_action -noecho "# J2385-L begins"
        set n0 [logsize]
        uplevel #0 $line
        set s6 [sel]
        xschem log_action -noecho "# J2385-L ends"
        set ln6 [loggained $n0]
        tidy
        check "J2385-L6 that line given again writes ITS OWN line into the log of the session it is given in, with both distances as it had them: a log of a replay, given again, takes the device too" \
            [list $s6 $ln6] [list X1 [list $line]]
        lassign [clicklines 700 -280] took2 ln2
        lassign [clicklines 700 -290] took1 ln1
        set a [list $took2 $ln2 $took1 [regexp {^xschem select_at 700 -290 -pick 28 -wire 10$} [lindex $ln1 0]]]
        xhair 0 ; view $NEAR 500 -300
        tidy ; uplevel #0 [lindex $ln1 0] ; lappend a [sel]
        xhair 1 ; view $ONESTEP 500 -300
        tidy
        check "J2385-L4 (the same) a click two steps beside the lone wire selects nothing and writes no line; a click one step beside it selects the wire, its line carries both distances, and given again in a view zoomed in with no crosshair it selects the wire" \
            $a {{} {} LONE 1 LONE}
        xhair 0
        lassign [clicklines 700 -280] tookc lnc
        xhair 1 ; view $NEAR 700 -300
        lassign [clicklines 700 -300] tookn lnn
        view $ONESTEP 500 -300
        check "J2385-L5 CONTROL where the wire's distance is the view's the line is as before, with the one word: with no crosshair a click two steps beside the lone wire selects it and its line ends `-pick 28`; with the crosshair, zoomed in until the screen's distance is 8 units, a click on the wire writes `xschem select_at 700 -300 -pick 8`" \
            [list $tookc [llength $lnc] [regexp { -pick 28$} [lindex $lnc 0]] [regexp -- {-wire} [lindex $lnc 0]] $tookn $lnn] \
            {LONE 1 1 0 LONE {{xschem select_at 700 -300 -pick 8}}}
        # another snap step: the line carries the step that was used
        xschem set cadsnap 20 ; view 50.0 700 -300
        lassign [clicklines 700 -280] took20 ln20
        set a [list $took20 $ln20]
        xschem set cadsnap 10 ; xhair 0 ; view $NEAR 500 -300
        tidy ; uplevel #0 [lindex $ln20 0] ; lappend a [sel]
        xhair 1 ; tidy
        check "J2385-L7 (a crosshair stands for the pointer, a snap of 20, the screen's distance 50: a third of it is under one step) a click one step, 20 units, beside the lone wire takes it and its line ends `-pick 50 -wire 20`; given again under the snap of 10, with no crosshair, zoomed in, it takes the wire" \
            $a {LONE {{xschem select_at 700 -280 -pick 50 -wire 20}} LONE}
        # zoomed far out: the line carries the third of the screen's distance that was used
        view $OUT 700 -300
        lassign [clicklines 700 -280] tookf lnf
        set a [list $tookf $lnf]
        xhair 0 ; view $NEAR 500 -300
        tidy ; uplevel #0 [lindex $lnf 0] ; lappend a [sel]
        xhair 1 ; tidy
        lappend a [fresh_again $lnf]
        view $ONESTEP 500 -300
        check "J2385-L8 (a crosshair stands for the pointer, zoomed out until the screen's distance is 67) a click two steps beside the lone wire takes it and its line ends `-pick 67 -wire 22.33333333`; given again zoomed in with no crosshair, and in a fresh xschem with no display, it takes the wire" \
            $a {LONE {{xschem select_at 700 -280 -pick 67 -wire 22.33333333}} LONE {0 LONE}}
    }
}

# ---------------------------------------------------------------- Z: the end
sheet
check "J2385-Z1 the sheet's file is as the suite wrote it, and nothing of the suite is left beside it (no autosave file)" \
    [list [snap] [lsort [glob -nocomplain -directory $scratch -tails *~*]]] \
    {{{R1=1000,-300 X1=300,-300 lb=200,-300 ll=600,-300} {200,-300-270,-300 600,-300-800,-300}} {}}
xschem set cadsnap 10
xschem set_modify 0 ; xschem clear force
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
