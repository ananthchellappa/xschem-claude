# test_small_device_pick_and_pins_alone_2396.tcl -- issue 2396
#
# 1. With pin selection on, a press looks for a PIN before it takes the object under it, and a
#    pin answers up to one snap step from itself (issue 2305). A device whose whole drawn body
#    lies within that step of its own pins (a bus tap: one line between its two pins; a
#    no-connect mark; the simulator's probe) had no place of its body that took the device: a
#    click on the body took the pin at the nearer end. Now, with the pointer on the body and
#    nearer the body's middle than the pin, the press takes the DEVICE; nearer the pin, on the
#    pin's own square and on the wire beside it, the pin is taken as before. A device with a
#    place of its body out of every pin's reach is not touched.
# 2. With nothing but pins selected a move, a copy, a turn or a flip went through its whole
#    course: taken up, put down, the sheet marked changed, a line in the session log, nothing
#    said. Now every door takes nothing up and says one sentence.
# 3. The refusal of a move that would change the nets named `move it without its wires` as
#    something to try. On a device with a pin on a wire that goes on past it (a tap on its bus)
#    that move changes the nets with no word: the sentence leaves it out there.
#
#   P*  the fixture is what the rows read
#   C*  the click, with a crosshair that stands for the pointer (the Cadence settings) and
#       without one: on the body, at the pins, outside the body; four views
#   K*  the other kinds (the no-connect mark, the probe); controls: a resistor, a device with
#       one place of its body out of its pin's reach, a net label
#   H*  the dashed outline is on what the press takes (with a display)
#   G*  a press on the body and a drag is a move of the device; Shift and a click adds the
#       device; the click of the deselect mode; a read-only window
#   D*  nothing but pins selected: every door of a move, a copy, a turn and a flip (keys, the
#       Edit menu's lines, the context menu's two entries); the sentence on the standard error
#       where there is no window; a move or a copy under way is always put down
#   X*  a locked small device: its lock holds against the click on its body; its pin alone
#   S*  the refusal's sentence on a tap; a control at a wire's end; the cure it left out
#   L*  the session log's lines (with --logdir)
#
# Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_small_device_pick_and_pins_alone_2396
source [file join [file dirname [info script]] scratch.tcl]
set suite_name small_device_pick_2396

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
# the settings of the user's form that the press and the move read (src/cadence_style_rc)
foreach v {cadence_compat fluid_editing orthogonal_wiring autotrim_wires fluid_enforce_invariants
           persistent_command intuitive_interface en_pin_select incremental_select} { set ::$v 1 }
set ::enable_stretch 0 ; set ::infix_interface 0 ; set ::escape_deselects 0
set ::hover_highlight 1 ; set ::flylines 0
# the crosshair: on and standing for the pointer (the user's form), or off (the stock settings)
proc xhair {on} {
    set ::draw_crosshair $on ; set ::use_cursor_for_selection $on ; set ::crosshair_size 2 ; set ::snap_cursor $on
}

# what the Command window is told
if {[llength [info procs ciw_echo]]} { rename ciw_echo ciw_echo_2396 }
proc ciw_echo {line {tag {}}} { lappend ::CIW $line ; return }
set CIW {}
proc said {pat} { set o {} ; foreach l $::CIW { if {[string match $pat $l]} { lappend o $l } } ; return $o }
# the context menu is answered by a stand-in that counts how often it was asked
if {[llength [info procs context_menu]]} { rename context_menu context_menu_2396 }
set CTX 0 ; set CTXN 0
proc context_menu {args} { incr ::CTXN ; return $::CTX }
# what the standard error was told: `xschem log <file>` sends it to a file, `xschem log` gives it back
set ERRF [file join $scratch stderr2396.txt]
proc errsaid {pat} {
    if {![file exists $::ERRF]} { return NOFILE }
    set fd [open $::ERRF r] ; set t [read $fd] ; close $fd
    set o {} ; foreach l [split $t \n] { if {[string match $pat $l]} { lappend o $l } } ; return $o
}

# the places of the clicks are worked out from the zoom the rows set: the window's own size first
if {$GUI} {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}

set HEAD "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}\n"
proc wfile {f t} { set fd [open $f w] ; puts -nonewline $fd $t ; close $fd }
# a device with ONE place of its body out of its pin's reach: a box of 14 by 14 with its one
# pin on a corner. The pin is 9.9 units from the box's middle, the far corner 19.8 from the pin.
wfile [file join $scratch ctl2396.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 0 0 14 0 {}\nL 4 14 0 14 14 {}\nL 4 14 14 0 14 {}\nL 4 0 14 0 0 {}\nB 5 -1.25 -1.25 1.25 1.25 {name=A dir=inout}\n"
# The sheet. The tap l1 as the tap `[3]` of the tree's example test_bus_tap.sch stands: its bus
# pin at 400,-390 on the bus, its other pin at 390,-400 on the end of its own wire. `cut` 1: the
# bus is two wires that end on the tap's pin (as the example has it), 0: one wire through it.
# `lock` 1: the tap l1 and the probe p2 are locked.
proc tapsheet {{cut 1} {lock 0}} {
    set lk [expr {$lock ? { lock=true} : {}}]
    if {$cut} { set b "N 320 -390 400 -390 {bus=true lab=D\[7:0\]}\nN 400 -390 440 -390 {bus=true lab=D\[7:0\]}\n" } \
    else { set b "N 320 -390 440 -390 {bus=true lab=D\[7:0\]}\n" }
    append b "C {devices/lab_pin.sym} 320 -390 0 0 {name=lb lab=D\[7:0\]}\n"
    append b "C {devices/bus_tap.sym} 400 -390 3 0 {name=l1 lab=\[3\]$lk}\n"
    append b "N 390 -530 390 -400 {lab=D\[3\]}\n"
    append b "C {devices/res.sym} 390 -560 0 0 {name=R1 value=1k}\nC {devices/lab_pin.sym} 390 -590 0 0 {name=lt lab=T}\n"
    append b "C {devices/ngspice_probe.sym} 390 -480 0 0 {name=p1}\n"
    append b "N 600 -390 660 -390 {lab=NC}\nC {devices/noconn.sym} 600 -390 0 0 {name=n1}\nC {devices/lab_pin.sym} 660 -390 0 1 {name=ln lab=NC}\n"
    append b "C {devices/res.sym} 700 -200 0 0 {name=R2 value=1k}\nC {devices/lab_pin.sym} 700 -230 0 0 {name=lq lab=Q}\nC {devices/lab_pin.sym} 700 -170 0 0 {name=lr lab=R}\n"
    append b "C {[file join $::scratch ctl2396.sym]} 500 -200 0 0 {name=x1}\n"
    # a resistor whose pins stand on wire ENDS, and a wire of another net that ends 20 beside its upper pin
    append b "C {devices/res.sym} 900 -300 0 0 {name=R3 value=1k}\nN 900 -400 900 -330 {lab=A}\nC {devices/lab_pin.sym} 900 -400 0 0 {name=la lab=A}\n"
    append b "N 900 -270 900 -200 {lab=B}\nC {devices/lab_pin.sym} 900 -200 0 0 {name=lbb lab=B}\n"
    append b "N 840 -330 880 -330 {lab=C}\nC {devices/lab_pin.sym} 840 -330 0 0 {name=lc lab=C}\n"
    # a resistor with a probe ON each of its pins, the resistor first on the sheet (so a place of
    # those pins names the resistor's pin): p2's body stands clear of the resistor, p3's lies over it
    append b "C {devices/res.sym} 1100 -300 0 0 {name=R4 value=1k}\nC {devices/ngspice_probe.sym} 1100 -330 0 0 {name=p2$lk}\nC {devices/ngspice_probe.sym} 1100 -270 0 0 {name=p3}\n"
    set f [file join $::scratch tap$cut[expr {$lock ? {locked} : {}}].sch]
    wfile $f $::HEAD$b
    catch {xschem abort_operation} ; xschem set_modify 0 ; xschem clear force
    xschem load $f ; xschem unselect_all
    set ::CIW {} ; xschem statusmsg {idle}
    return $f
}
# the view: `px` pixels a snap step, the tap's middle at pixel 300,300. Every place of the rows
# has odd coordinates, which are whole pixels in each of the four views.
proc view {px {cx 395} {cy -395}} {
    set z [expr {10.0 / $px}]
    xschem origin [expr {300 * $z - $cx}] [expr {300 * $z - $cy}] $z
    if {$::GUI} { update idletasks ; xschem callback .drw 7 100 100 0 0 0 0 }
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
proc tidy {} { catch {xschem abort_operation} ; xschem unselect_all ; xschem set_modify 0 ; set ::CIW {} ; xschem statusmsg {idle} }
# what is selected, by what a designer sees: `l1` a device, `l1.bus` a pin of it, `wire` a wire
proc iname {i} { return [xschem getprop instance $i name] }
proc okey {d} {
    if {$d eq {}} { return {} }
    if {[llength $d] == 4} { lassign $d t i c } else { set t [dict get $d type] ; set i [dict get $d index] ; set c [dict get $d layer] }
    if {$t eq {instance}} { return [iname $i] }
    if {$t eq {pin}} { return "[iname $i].[pinof $i $c]" }
    return $t
}
proc pinof {i c} { return [lindex [xschem instance_pins [iname $i]] $c] }
proc sel {} { set o {} ; foreach d [xschem selection] { lappend o [okey $d] } ; return [lsort $o] }
proc pick {x y {st 0}} { tidy ; clickat $x $y $st ; set s [sel] ; return $s }
proc wl {} {
    set o {}
    for {set i 0} {$i < [xschem get wires]} {incr i} {
        lassign [xschem wire_coord $i] a b c d
        if {$a > $c || ($a == $c && $b > $d)} { lassign [list $c $d $a $b] a b c d }
        lappend o [format {%g,%g-%g,%g} $a $b $c $d]
    }
    return [lsort $o]
}
proc snap {} { set o {} ; for {set i 0} {$i < [xschem get instances]} {incr i} { set c [xschem instance_coord $i] ; lappend o [lindex $c 0]=[lindex $c 2],[lindex $c 3],[lindex $c 4],[lindex $c 5] } ; return [list $o [wl]] }
proc nets {pins} {
    set o {} ; catch {xschem rebuild_connectivity 0}
    foreach {i p} $pins { if {[catch {set n [xschem instance_net $i $p]} e]} { set n ERR } ; lappend o $i.$p=$n }
    return $o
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

# ---------------------------------------------------------------- P: the fixture
tapsheet 1
group P {
    check "A2396-P1 the tap l1 stands as the tap `\[3\]` of the tree's bus-tap example: its pin on the bus at 400,-390, its other pin at 390,-400 on the end of its own wire; the no-connect mark's pin at 600,-390, the probe's at 390,-480" \
        [list [lrange [xschem instance_pin_coord l1 name bus] 1 2] [lrange [xschem instance_pin_coord l1 name tap] 1 2] [lrange [xschem instance_pin_coord n1 name p] 1 2] [lrange [xschem instance_pin_coord p1 name p] 1 2]] \
        {{400 -390} {390 -400} {600 -390} {390 -480}}
}
set BUS l1.bus ; set TAP l1.tap

# ---------------------------------------------------------------- C: the click
# the places, all inside the tap's square but the last two: the middle of the body; on the body
# toward each end, nearer the middle than the pin; on the body beside each pin, nearer the pin;
# just outside the body's box beyond each pin
set BODY {{the middle} 395 -395 {on the body toward the bus} 397 -393 {on the body toward its wire} 393 -397}
set ENDS [list {beside the pin on the bus} 399 -391 $BUS {beside the pin on its wire} 391 -399 $TAP \
               {outside the body beyond the pin on the bus} 401 -389 $BUS {outside the body beyond the pin on its wire} 389 -401 $TAP]
group C {
    foreach xh {1 0} {
        xhair $xh
        set form [expr {$xh ? {a crosshair stands for the pointer (the user's form)} : {no crosshair (the stock form)}}]
        foreach px {5 15 30 60} {
            view $px
            foreach {what x y} $BODY {
                # the exact middle is a tie between four snap points: read where the view's reach takes in
                # all four (5 and 15 pixels a step); without a crosshair the two far views and the nearest
                if {$what eq {the middle} && $xh && $px > 15} continue
                if {!$xh && $px == 30} continue
                if {!$xh && $px == 60 && $what ne {the middle}} continue
                check "A2396-C-x$xh-$px-[string map {{ } _} $what] ($form, $px pixels a snap step) a click $what of the tap ($x,$y): the TAP is selected" \
                    [pick $x $y] l1
            }
            foreach {what x y exp} $ENDS {
                if {!$xh && $px >= 30} continue
                check "A2396-C-x$xh-$px-[string map {{ } _} $what] ($form, $px pixels a snap step) a click $what ($x,$y): that PIN is selected, as before" \
                    [pick $x $y] $exp
            }
        }
    }
    # the limit that is not this issue's: zoomed in, the snap point of the square's corner ON THE BUS takes the bus
    xhair 1 ; view 60
    check "A2396-C-limit (the user's form, 60 pixels a snap step) a click in the tap's square toward the corner that lies on the bus (393,-393): the snap point there reaches no pin and the BUS is nearer than the tap's box: the bus, as before" \
        [pick 393 -393] wire
    view 5
    check "A2396-C-limit-out (the user's form, 5 pixels a snap step) zoomed out, the same click (393,-393) acts at a place within reach of the tap's pins, and the pointer is nearer the middle of the tap's body than either: the TAP" \
        [pick 393 -393] l1
    tidy
}

# ---------------------------------------------------------------- K: the other kinds, and the controls
group K {
    foreach xh {1 0} {
        xhair $xh
        foreach px {5 10} {
            view $px 597 -389
            check "A2396-K-x$xh-$px-nc (crosshair $xh, $px pixels a snap step) a click on the stub of the no-connect mark (597,-389 is in its box, beside its line): the MARK is selected; beside its pin's square on the wire's side (603,-389) its pin" \
                [list [pick 597 -389] [pick 603 -389]] {n1 n1.p}
            view $px 393 -483
            check "A2396-K-x$xh-$px-probe (crosshair $xh, $px pixels a snap step) a click on the body of the simulator's probe (393,-483): the PROBE is selected; on its pin's place (389,-479) its pin" \
                [list [pick 393 -483] [pick 389 -479]] {p1 p1.p}
            view $px 507 -197
            check "A2396-K-x$xh-$px-ctl (crosshair $xh, $px pixels a snap step) CONTROL a device whose box of 14 by 14 has its one pin on a corner (the far corner is out of the pin's reach): a click in the box at 507,-197, 4 units from the box's middle and 7.6 from the pin: its PIN, as before" \
                [pick 507 -197] x1.A
            view $px 701 -223
            check "A2396-K-x$xh-$px-res (crosshair $xh, $px pixels a snap step) CONTROL a resistor: a click on its lead 7 units from its pin (701,-223) takes a pin there as before (its own or the label's on it), never the resistor" \
                [expr {[pick 701 -223] in {R2.P lq.p}}] 1
            view $px 1103 -334
            check "A2396-K-x$xh-$px-on-pin (crosshair $xh, $px pixels a snap step) a probe whose pin stands on a resistor's pin, the resistor first on the sheet: a click on the probe's body where it stands clear of the resistor (1103,-334): the PROBE; on the body of the probe at the resistor's other pin, which lies over the resistor (1103,-273): the resistor's PIN, as before" \
                [list [pick 1103 -334] [pick 1103 -273]] {p2 R4.M}
        }
    }
    tidy
}

# ---------------------------------------------------------------- H: the outline
group H {
    if {!$GUI} {
        puts "skip: A2396-H1 the dashed outline is on what the press takes -- no display here; the row runs on the display arm"
    } else {
        xhair 1
        set o {}
        foreach px {5 60} {
            view $px
            foreach {x y} {397 -393 393 -397 399 -391 391 -399} { tidy ; hover $x $y ; lappend o [okey [xschem hover]] }
        }
        check "A2396-H1 (the user's form, 5 and 60 pixels a snap step) the dashed outline before the press: on the tap at the two places of its body, on the pin beside each pin" \
            $o [list l1 l1 $BUS $TAP l1 l1 $BUS $TAP]
    }
    tidy
}

# ---------------------------------------------------------------- G: the gestures beside the click
proc drag_kind {x y dx dy} {
    tidy
    press $x $y
    for {set i 1} {$i <= 6} {incr i} { hover [expr {$x + $dx * $i / 6.0}] [expr {$y + $dy * $i / 6.0}] 256 }
    set u [xschem get ui_state]
    catch {xschem abort_operation}
    release [expr {$x + $dx}] [expr {$y + $dy}]
    catch {xschem abort_operation}
    xschem unselect_all
    return [expr {($u & 32) ? {MOVE} : (($u & 16) ? {RECT} : (($u & 1) ? {WIRE} : "OTHER$u"))}]
}
group G {
    xhair 1 ; view 30
    set s0 [snap]
    check "A2396-G1 (the user's form) a press on the tap's body (397,-393) and a drag: a MOVE of the tap is in hand; from beside its pin (399,-391) a wire from the pin, as before; given up, the sheet is as loaded" \
        [list [drag_kind 397 -393 40 0] [drag_kind 399 -391 40 0] [expr {[snap] eq $s0}]] {MOVE WIRE 1}
    tidy
    xschem select instance R2
    clickat 397 -393 1
    check "A2396-G2 (the user's form) the resistor R2 selected, Shift and a click on the tap's body (397,-393): the TAP joins the selection" \
        [sel] {R2 l1}
    tidy
    xschem select pin l1 1
    hover 397 -393 ; key 100 ; clickat 397 -393
    set a [sel]
    clickat 399 -391
    check "A2396-G3 (the user's form) the tap's pin on the bus selected, the key `d` (deselect mode): a click on the tap's body (397,-393) is a click on the tap, which is not selected: the pin stays; a click beside the pin (399,-391) takes the pin off the selection" \
        [list $a [sel]] [list $BUS {}]
    catch {xschem abort_operation} ; key 65307 ; tidy
    xschem select instance l1
    hover 397 -393 ; key 100 ; clickat 397 -393
    set a [sel]
    catch {xschem abort_operation} ; key 65307 ; tidy
    xschem select instance l1
    clickat 397 -393 8
    check "A2396-G5 (the user's form) the tap selected: in the deselect mode a click on its body (397,-393) takes the TAP off the selection, and so does Alt and a click there (the place alone names the bus on its pin)" \
        [list $a [sel]] {{} {}}
    tidy
    xschem set readonly 1
    set a [pick 397 -393] ; set b [pick 399 -391]
    xschem set readonly 0
    check "A2396-G4 (the user's form) a read-only window: a click on the tap's body selects the tap, a click beside its pin the pin" \
        [list $a $b] [list l1 $BUS]
    tidy
}

# ---------------------------------------------------------------- D: nothing but pins selected
# every door: the pin R2.P selected, the pointer on it; the door; then the pointer one step up, a click, Esc
set SENT {Nothing taken up: only pins are selected, and a pin is not moved, copied, turned or flipped by itself. Select the device (a click on its body) or the wire on the pin instead}
set SHORT {Nothing taken up: only pins are selected. Select the device or a wire instead}
set ERRSENT {Nothing taken up: only pins are selected, and a pin is not moved, copied, turned or flipped by itself. Select the device or the wire on the pin instead}
proc door {how} {
    tidy
    xschem select pin R2 0
    hover 701 -231
    set n0 [logsize]
    set ::CTXN 0
    xschem log $::ERRF
    switch [lindex $how 0] {
        key  { key {*}[lrange $how 1 end] }
        line { uplevel #0 [lindex $how 1] }
        ctx  {
            # the right button's press and its release at the pointer's place: the release asks the menu
            set ::CTX [lindex $how 1] ; lassign $::LAST sx sy
            xschem callback .drw 4 $sx $sy 0 3 0 0
            xschem callback .drw 5 $sx $sy 0 3 0 1024
            if {$::GUI} { update idletasks }
        }
    }
    xschem log
    set r [list [expr {[xschem get ui_state] & (32 | 64 | 65536)}] [sel] [xschem get statusmsg] [llength [said {Nothing taken up*}]] [lindex [said {Nothing taken up*}] 0]]
    hover 701 -241 ; clickat 701 -241 ; key 65307
    lappend r [xschem get modified]
    set lines {} ; foreach l [loggained $n0] { if {[regexp {^xschem (move_objects|copy_objects|rotate|flip)} $l]} { lappend lines $l } }
    lappend r $lines [errsaid {Nothing taken up*}] $::CTXN
    return $r
}
group D {
    xhair 1 ; view 30 701 -231
    set s0 [snap]
    set doors {
        {key m} {key 109}
        {key Shift-M} {key 77 1}
        {key Ctrl-m} {key 109 4}
        {key Ctrl-Shift-M} {key 77 5}
        {key Alt-m} {key 109 8}
        {Edit > Move objects} {line {xschem move_objects}}
        {Edit > Move objects stretching attached wires} {line {xschem move_objects stretch}}
        {Edit > Move objects adding wires to connected pins} {line {xschem move_objects kissing}}
        {key c} {key 99}
        {key Alt-c} {key 99 8}
        {Edit > Duplicate objects} {line {xschem copy_objects}}
        {key Shift-R} {key 82 1}
        {key Shift-F} {key 70 1}
        {key Shift-V} {key 86 1}
        {key Alt-r} {key 114 8}
        {key Alt-f} {key 102 8}
        {key Alt-v} {key 118 8}
        {Edit > Rotate selected objects} {line {xschem rotate}}
        {Edit > Horizontal Flip selected objects} {line {xschem flip}}
        {Edit > Vertical Flip selected objects} {line {xschem flipv}}
        {Edit > Rotate in place selected objects} {line {xschem rotate_in_place}}
        {Edit > Horizontal Flip in place selected objects} {line {xschem flip_in_place}}
        {Edit > Vertical Flip in place selected objects} {line {xschem flipv_in_place}}
        {the line of a move with its distance} {line {xschem move_objects 0 -10 kissing stretch}}
        {the line of a copy with its distance} {line {xschem copy_objects 0 -10}}
        {the right button and the context menu's Move} {ctx 16}
        {the right button and the context menu's Duplicate} {ctx 17}
    }
    set k 0 ; set unsaid {} ; set logged {} ; set unerr {}
    foreach {name how} $doors {
        incr k
        set r [door $how]
        lassign $r ui s st nsaid sent mod lines err ctxn
        set got [list $ui $s $st $mod] ; set exp [list 0 R2.P $SHORT 0] ; set more {}
        if {[lindex $how 0] eq {ctx}} { lappend got $ctxn ; lappend exp 1 ; set more {; the menu was asked once} }
        check "A2396-D$k (the user's form) only the pin R2.P selected, $name: nothing is taken up and no move waits, the pin is still selected, the sheet is not marked changed after the next click and Esc, and the status line says `$SHORT`$more" \
            $got $exp
        if {$nsaid != 1 || $sent ne $SENT} { lappend unsaid "$name: $nsaid {$sent}" }
        if {[llength $lines]} { lappend logged "$name: $lines" }
        if {$err ne [list $ERRSENT]} { lappend unerr "$name: {$err}" }
    }
    if {$GUI} {
        check "A2396-D-said at each of those $k doors the Command window is told once, whole: `$SENT`" $unsaid {}
    } else {
        puts "skip: A2396-D-said the sentence in the Command window at each door -- no display here (the sentence goes to the standard error); the row runs on the display arm"
    }
    if {!$GUI} {
        check "A2396-D-err (no window) at each of those $k doors the standard error is told once, whole: `$ERRSENT`" $unerr {}
    } else {
        puts "skip: A2396-D-err the sentence on the standard error at each door -- a window is here (the Command window is told: row A2396-D-said); the row runs on the arm with no display"
    }
    if {$LOGGED} {
        check "A2396-D-log (the session log) none of those $k doors wrote a line of a move, a copy, a turn or a flip" $logged {}
    } else {
        puts "skip: A2396-D-log the session log at each door -- the log is off here (--nolog); the row runs with --logdir and on the display lane of the full regression"
    }
    check "A2396-D-sheet after every door the sheet is as loaded" [expr {[snap] eq $s0}] 1
    # controls: what must stay
    tidy ; xschem select pin R2 0 ; xschem select instance R2
    hover 701 -201 ; key 109
    set u [expr {[xschem get ui_state] & 32}]
    catch {xschem abort_operation} ; key 65307
    check "A2396-D-c1 CONTROL the resistor AND its pin selected, the key `m`: a move is taken up as before (the pin's mark rides with its device)" $u 32
    tidy ; hover 701 -201 ; key 109
    set u [list [expr {[xschem get ui_state] & 65536}] [xschem get statusmsg]]
    catch {xschem abort_operation} ; key 65307
    check "A2396-D-c2 CONTROL nothing selected, the key `m`: the move waits for its click with its own words, as before" $u {65536 {Stretch: click an object to move it (wires stay connected)}}
    tidy ; xschem select pin R2 0 ; xschem delete
    check "A2396-D-c3 CONTROL only the pin selected, the Delete key's command: nothing is deleted, nothing is said, as before" \
        [list [expr {[snap] eq $s0}] [llength [said {Nothing*}]] [xschem get modified]] {1 0 0}
    # a move or a copy that is under way is put down by its click whatever is selected by then. No
    # road of a hand leaves only a pin selected with a device on the pointer; a script's line does.
    foreach {id word door k st bit} {c4 move {Shift-M (the move without its wires)} 77 1 32 c5 copy {the key `c`} 99 0 64} {
        tidy ; xschem select instance R2
        hover 701 -201 ; key $k $st
        set u0 [expr {[xschem get ui_state] & $bit}]
        xschem select instance R2 clear ; xschem select pin R2 0
        set s1 [sel]
        hover 701 -211 ; clickat 701 -211
        set u1 [expr {[xschem get ui_state] & $bit}]
        catch {xschem abort_operation} ; key 65307
        check "A2396-D-$id CONTROL the resistor on the pointer by $door, a script's lines then leave only its pin selected, a click: the $word is put down (nothing stays on the pointer), and the sheet is as loaded" \
            [list $u0 $s1 $u1 [expr {[snap] eq $s0}]] [list $bit R2.P 0 1]
    }
    tidy
}

# ---------------------------------------------------------------- X: a locked small device
# a click, read with what it began: a locked device is not selected by a click, and where the
# click is on a wire's END it begins a wire there (the wire mode stays: Esc ends it)
proc lpick {x y} {
    tidy ; key 65307 ; tidy
    clickat $x $y
    set r [list [sel] [expr {([xschem get ui_state] & 1) ? {WIRE} : {}}]]
    catch {xschem abort_operation} ; key 65307
    return $r
}
group X {
    tapsheet 1 1
    set s0 [snap]
    foreach xh {1 0} {
        xhair $xh
        foreach px {5 10} {
            view $px
            check "A2396-X-x$xh-$px-tap (crosshair $xh, $px pixels a snap step) the tap LOCKED: a click on its body toward the bus (397,-393) and toward its wire (393,-397) selects neither the tap nor a pin of it: it is the click on the wire's end under it, which begins a wire there, as before" \
                [list [lpick 397 -393] [lpick 393 -397]] {{{} WIRE} {{} WIRE}}
            view $px 1103 -334
            check "A2396-X-x$xh-$px-on-pin (crosshair $xh, $px pixels a snap step) a LOCKED probe whose pin stands on a resistor's pin, clear of the resistor: a click on the probe's body (1103,-334) takes the resistor's PIN, as before" \
                [lpick 1103 -334] {R4.P {}}
        }
    }
    xhair 1 ; view 30
    tidy ; key 65307 ; tidy
    xschem select pin l1 1
    set a [sel]
    hover 399 -391 ; key 109
    set r [list [expr {[xschem get ui_state] & (32 | 64 | 65536)}] [sel] [xschem get statusmsg]]
    hover 399 -401 ; clickat 399 -401 ; key 65307
    lappend r [xschem get modified]
    # what the sentence names, followed there: the device is locked, the wire on the pin is not
    tidy ; key 65307 ; tidy
    clickat 361 -389
    set w [sel]
    hover 361 -389 ; key 109
    set u [expr {[xschem get ui_state] & 32}]
    catch {xschem abort_operation} ; key 65307
    check "A2396-X-pin (the user's form) the tap LOCKED and only its pin on the bus selected (by a command's line), the key `m`: nothing is taken up, the pin is still selected, the sheet is not marked changed, the status line says `$SHORT`; the wire on that pin, clicked away from its end (361,-389), is then selected and `m` takes it up" \
        [list $a $r $w $u [expr {[snap] eq $s0}]] [list $BUS [list 0 $BUS $SHORT 0] wire 32 1]
    tidy ; key 65307 ; tidy
}

# ---------------------------------------------------------------- S: the refusal's sentence
group S {
    xhair 1
    foreach cut {1 0} {
        tapsheet $cut ; view 30
        set s0 [snap]
        xschem select instance l1
        xschem move_objects 0 10 kissing stretch
        set r [said {move refused*}]
        if {$GUI} {
            check "A2396-S1-cut$cut (the bus [expr {$cut ? {in two wires that end on the tap's pin} : {one wire through the tap's pin}}]) the tap moved one step onto its bus the way the key `m` moves (`kissing stretch`): refused, the sheet as loaded, ONE sentence, which ends with another distance and does NOT name the move without its wires" \
                [list [expr {[snap] eq $s0}] [llength $r] [string match {move refused: would * -- schematic left unchanged (*). If you moved it just before: Undo that move, then make the whole distance in one drag. Else try another distance} [lindex $r 0]] [string match {*without its wires*} [lindex $r 0]]] {1 1 1 0}
        } else {
            check "A2396-S1-cut$cut (no display: the sentence is not made here) the tap moved one step onto its bus the way the key `m` moves: refused, the sheet as loaded" [expr {[snap] eq $s0}] 1
        }
        tidy
    }
    tapsheet 1 ; view 30
    set s0 [snap] ; set n0 [nets {l1 bus l1 tap}]
    xschem select instance l1
    xschem move_objects 0 10
    set n1 [nets {l1 bus l1 tap}]
    check "A2396-S2 what the sentence left out, followed on the tap: the move without its wires (Edit > `Move objects`, one step onto the bus) is made, the tap's two pins are on other nets than before, and nothing is said" \
        [list [expr {[snap] ne $s0}] [expr {$n1 ne $n0}] [llength $::CIW]] {1 1 0}
    tidy
    tapsheet 1 ; view 30 900 -300
    set s0 [snap]
    xschem select instance R3
    xschem move_objects -20 0 kissing stretch
    set r [said {move refused*}]
    if {$GUI} {
        check "A2396-S3 CONTROL a resistor whose pins stand on wire ENDS, moved 20 to the left onto the end of another net's wire the way the key `m` moves: refused, the sheet as loaded, and the sentence names the move without its wires, as before" \
            [list [expr {[snap] eq $s0}] [llength $r] [string match {*Else try another distance, or move it without its wires (Edit > Move objects: the wires stay where they are)} [lindex $r 0]]] {1 1 1}
    } else {
        puts "skip: A2396-S3 the sentence of a refusal at a wire's end -- no display here (the sentence is made for the Command window); the row runs on the display arm"
    }
    tidy
}

# ---------------------------------------------------------------- L: the session log
group L {
    if {!$LOGGED} {
        puts "skip: A2396-L1 the line of a click on the tap's body, given again -- the log is off here (--nolog); the row runs with --logdir and on the display lane of the full regression"
        puts "skip: A2396-L2 the lines of a click on the tap's body with something selected -- the log is off here (--nolog); the row runs with --logdir and on the display lane of the full regression"
    } else {
        xhair 1 ; tapsheet 1 ; view 30
        set I1 [xschem instance_pos l1]
        tidy
        # a click's line is held until the next line is written: what a group before left held
        # is written out here, before the part of the log these rows read
        xschem log_action -noecho "# A2396-L begins"
        set n0 [logsize]
        clickat 397 -393
        xschem log_action -noecho "# A2396-L1"
        set ln [loggained $n0]
        tidy
        foreach l $ln { uplevel #0 $l }
        check "A2396-L1 (the session log) a click on the tap's body writes the line that names the device by its number on the sheet, `xschem select instance <n>`, and no line of a place; given again it selects the tap" \
            [list $ln [sel]] [list [list "xschem select instance $I1"] l1]
        tidy
        xschem select instance R2 ; xschem select instance R3
        set n0 [logsize]
        clickat 397 -393
        xschem log_action -noecho "# A2396-L2"
        set ln [loggained $n0]
        tidy
        xschem select instance R2 ; xschem select instance R3
        foreach l $ln { uplevel #0 $l }
        check "A2396-L2 (the session log) two resistors selected, a click on the tap's body: the lines say that the selection is let go and name the tap; given again with the two selected they leave the tap alone selected" \
            [list $ln [sel]] [list [list {xschem unselect_all} "xschem select instance $I1"] l1]
        tidy
    }
}

rename ciw_echo {}
if {[llength [info procs ciw_echo_2396]]} { rename ciw_echo_2396 ciw_echo }
rename context_menu {}
if {[llength [info procs context_menu_2396]]} { rename context_menu_2396 context_menu }
xschem set_modify 0 ; xschem clear force
check "A2396-E1 nothing of the suite is left beside its sheets (no autosave file)" \
    [lsort [glob -nocomplain -directory $scratch -tails *~*]] {}
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
