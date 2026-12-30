# test_clicks_go_through_the_objects_2420.tcl -- issue 2420
#
# At a device's terminal every click took the pin, and the device and the wire that meet there
# could not be reached with the snap cursor on it. With `click_cycles_objects` (on in
# src/cadence_style_rc) each further plain click at the same place takes the next object there:
# the pin, the device, the piece of wire, whatever else lies there, and round again. The spec:
# doc/claude/specs/click_cycles_objects.md.
#
#   C*  the round: at a terminal, on a sheet that can be edited and on a read-only one, with the
#       crosshair and without; where a wire, a line and a text lie; two devices on one point
#   O*  what is no candidate: locked objects, pins with pin selection off; one object alone
#   F*  a device takes a turn only where the place is on it: a frame about the sheet, a neighbour
#       whose text reaches over, a block under a text and a wire inside a block; turned, flipped
#   S*  the same place: a pixel or two beside; another place; the view, the selection, the
#       sheet changed in between; another tab (a display)
#   U*  what is not changed: a drag from an object the clicks came to, Shift and Ctrl and a
#       click, a double click, the click modes, a move put down; each against the same steps
#       with the switch off, and what those give is named
#   T*  the status line, the property form's hook, the switch
#   L*  the session log: the lines, and the log given again (with --logdir)
#
# With a display every click is a pair of real button events with the time between them of a
# slow hand; without one the events are handed to `xschem callback`.
#
# Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_clicks_go_through_the_objects_2420
source [file join [file dirname [info script]] scratch.tcl]
set suite_name clicks_go_through_2420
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
set ::autosave_backup 0
set ::no_recent_files 1

# the settings the press reads, as src/cadence_style_rc has them; `cad` 0: the stock ones
proc settings {{cad 1}} {
    foreach v {cadence_compat fluid_editing orthogonal_wiring autotrim_wires fluid_enforce_invariants
               persistent_command en_pin_select incremental_select} { set ::$v $cad }
    set ::intuitive_interface 1
    xschem set intuitive_interface 1 ; xschem set en_pin_select $cad ; xschem set cadsnap 10
    set ::enable_stretch 0 ; set ::infix_interface 0 ; set ::escape_deselects 0
    set ::hover_highlight 1 ; set ::flylines 0 ; set ::auto_hilight 0
    set ::click_cycles_objects 1
    xhair $cad
}
proc xhair {on} {
    set ::draw_crosshair $on ; set ::use_cursor_for_selection $on ; set ::crosshair_size 2 ; set ::snap_cursor $on
}
if {$GUI} {   ;# the places are worked out from the view: the window's own size first
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}

set HEAD "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}\n"
proc wfile {f t} { set fd [open $f w] ; puts -nonewline $fd $t ; close $fd }
# V1 with a wire on each terminal; R1 and R2 with a pin each on the point 300,-30 and no wire;
# V2 locked, with a wire on its upper terminal; a locked wire over V3's upper terminal; at
# 700,0 a wire with a line on it and a text over both, away from any device
append B "N 0 -100 0 -30 {lab=TOP}\nN 0 30 0 100 {lab=0}\nN 500 -100 500 -30 {lab=A}\n"
append B "N 900 -100 900 -30 {lab=C lock=true}\nN 640 0 760 0 {lab=B}\nN 0 -100 100 -100 {lab=TOP}\n"
append B "L 4 640 0 760 0 {}\nT {note} 690 -10 0 0 0.6 0.6 {}\n"
append B "C {devices/vsource.sym} 0 0 0 0 {name=V1 value=1}\n"
append B "C {devices/res.sym} 300 0 0 0 {name=R1 value=1k}\nC {devices/res.sym} 300 -60 0 0 {name=R2 value=1k}\n"
append B "C {devices/vsource.sym} 500 0 0 0 {name=V2 value=1 lock=true}\n"
append B "C {devices/vsource.sym} 900 0 0 0 {name=V3 value=1}\n"
set SCH [file join $scratch clicks2420.sch]
wfile $SCH $HEAD$B

proc view {z} { xschem origin 200 300 $z ; update idletasks }
proc start {{cad 1}} {
    settings $cad
    catch {xschem abort_operation} ; catch {xschem abort_operation}
    xschem set readonly 0 ; xschem set_modify 0 ; xschem clear force
    xschem load $::SCH ; xschem unselect_all ; xschem zoom_full
    # one unit of the sheet is a pixel or more: a terminal's reach is then one snap step
    view 0.8
    update idletasks
}
proc scr {x y} {
    set xo [xschem get xorigin] ; set yo [xschem get yorigin] ; set zm [xschem get zoom]
    list [expr {int(round(($x+$xo)/$zm))}] [expr {int(round(($y+$yo)/$zm))}]
}
set NOW 100000
# mods: 1 Shift, 4 Ctrl. `gap`: milliseconds since the last click (a double click is under 500)
proc ev {what sx sy {st 0}} {
    if {$::GUI} {
        switch $what {
            move  { event generate .drw <Motion> -x $sx -y $sy -state $st -time $::NOW }
            down  { event generate .drw <ButtonPress-1> -x $sx -y $sy -state $st -time $::NOW }
            up    { event generate .drw <ButtonRelease-1> -x $sx -y $sy -state [expr {$st | 256}] -time $::NOW }
        }
        update
    } else {
        switch $what {
            move  { xschem callback .drw 6 $sx $sy 0 0 0 $st }
            down  { xschem callback .drw 4 $sx $sy 0 1 0 $st }
            up    { xschem callback .drw 5 $sx $sy 0 1 0 [expr {$st | 256}] }
        }
    }
    incr ::NOW 20
}
# a click at the sheet's place x,y, `dx dy` pixels beside it
proc click {x y {st 0} {dx 0} {dy 0} {gap 2000}} {
    lassign [scr $x $y] sx sy ; incr sx $dx ; incr sy $dy ; incr ::NOW $gap
    ev move $sx $sy $st ; ev down $sx $sy $st ; ev up $sx $sy $st
}
proc dbl {x y} {
    if {$::GUI} { click $x $y ; click $x $y 0 0 0 40 ; return }
    lassign [scr $x $y] sx sy
    click $x $y ; xschem callback .drw -3 $sx $sy 0 1 0 0 ; ev up $sx $sy
}
proc drag {x y x2 y2} {
    lassign [scr $x $y] sx sy ; incr ::NOW 2000
    ev move $sx $sy ; ev down $sx $sy
    for {set i 1} {$i <= 8} {incr i} {
        lassign [scr [expr {$x + ($x2 - $x) * $i / 8.0}] [expr {$y + ($y2 - $y) * $i / 8.0}]] px py
        ev move $px $py 256
    }
    ev up $px $py
}
# what is selected, as a designer names it: a device by its name, a pin by its device and its
# number, a wire by its ends
proc sel {} {
    set o {}
    foreach r [xschem selection] {
        lassign $r t n c
        switch -- $t {
            wire     { lappend o wire:[join [lrange [xschem wire_coord $n] 0 3] ,] }
            instance { lappend o [xschem getprop instance $n name] }
            pin      { lappend o [xschem getprop instance $n name].$c }
            default  { lappend o $t }
        }
    }
    join [lsort $o] +
}
proc clicks {n x y} { set o {} ; for {set i 0} {$i < $n} {incr i} { click $x $y ; lappend o [sel] } ; return $o }
proc sheet {} {
    set o {}
    for {set i 0} {$i < [xschem get instances]} {incr i} { lappend o [xschem getprop instance $i name]:[join [lrange [xschem instance_coord $i] 2 3] ,] }
    for {set i 0} {$i < [xschem get wires]} {incr i} { lappend o w:[join [lrange [xschem wire_coord $i] 0 3] ,] }
    lsort $o
}
proc idle {} { expr {([xschem get ui_state] & ~8) == 0} }
set UP wire:0,-100,0,-30

group C {
    start
    check "C1 the upper terminal of V1 clicked five times: the pin, V1, the piece of wire, the pin, V1" \
        [clicks 5 0 -30] [list V1.0 V1 $UP V1.0 V1]
    check "C1b nothing was moved, drawn or marked changed, and nothing is in hand" \
        [list [xschem get modified] [idle] [xschem get wires]] {0 1 6}
    start ; xschem set readonly 1
    check "C2 the same on a read-only sheet" [clicks 5 0 -30] [list V1.0 V1 $UP V1.0 V1]
    xschem set readonly 0
    start ; xhair 0
    check "C3 without a crosshair, the arrow 2 beside the terminal: the same" [clicks 4 2 -30] [list V1.0 V1 $UP V1.0]
    start
    set r [clicks 7 700 0]
    check "C4 a wire with a line on it and a text over both: the first click takes what it takes with the switch off, then each of the three once, and round" \
        [list [lsort [lrange $r 0 2]] [expr {[lrange $r 0 2] eq [lrange $r 3 5] && [lindex $r 6] eq [lindex $r 0]}]] \
        [list [lsort {line text wire:640,0,760,0}] 1]
    set ::click_cycles_objects 0 ; xschem unselect_all ; click 700 0
    check "C4b (the first of them)" [lindex $r 0] [sel]
    start
    check "C5 two resistors with a pin each on one point, no wire: a pin and its device, the other pin and its device" \
        [clicks 5 300 -30] {R1.0 R1 R2.1 R2 R1.0}
}

group O {
    start ; xschem set readonly 1
    check "O1 V2 is locked (a read-only sheet: on one that can be edited a press on a wire's end begins a wire): the clicks on its terminal take the wire alone, every time" [clicks 3 500 -30] \
        {wire:500,-100,500,-30 wire:500,-100,500,-30 wire:500,-100,500,-30}
    start
    check "O2 the wire on V3's terminal is locked: the pin, V3, the pin" [clicks 3 900 -30] {V3.0 V3 V3.0}
    start ; xschem set en_pin_select 0 ; xschem set readonly 1
    set r [clicks 4 0 -30]
    check "O3 pin selection off (a read-only sheet): V1 and the wire, no pin" \
        [list [lsort [lrange $r 0 1]] [expr {[lrange $r 0 1] eq [lrange $r 2 3]}]] [list [lsort [list V1 $UP]] 1]
    start
    check "O4 the middle of V1, where nothing else lies: V1 every time" [clicks 3 0 0] {V1 V1 V1}
    start ; clicks 2 0 -30 ; click 200 200
    check "O5 a click on the empty sheet lets it go, and the next click on the terminal is a first one" \
        [list [sel] [clicks 2 0 -30]] {{} {V1.0 V1}}
}

group S {
    start ; click 0 -30 ; click 0 -30 0 2 -1 ; set a [sel] ; click 0 -30 0 -2 1
    check "S1 the arrow two pixels beside: the clicks go on" [list $a [sel]] [list V1 $UP]
    start ; clicks 1 0 -30 ; click 0 30 ; set a [sel] ; click 0 30 ; set b [sel] ; click 0 -30
    check "S2 the lower terminal in between: a first click there, and a first click back at the upper one " \
        [list $a $b [sel]] {V1.1 V1 V1.0}
    # zoomed far out both terminals are within a click's reach on the screen
    start ; view 8 ; click 0 -30 ; set a [sel] ; click 0 30
    check "S3 zoomed far out, a click on the upper terminal and one on the lower, 60 units and 8 pixels away: the lower one's pin" \
        [list $a [sel]] {V1.0 V1.1}
    start ; clicks 1 0 -30 ; view 0.7 ; click 0 -30
    check "S4 the view changed in between: a first click" [sel] V1.0
    start ; clicks 1 0 -30 ; xschem unselect_all ; click 0 -30
    set a [sel] ; xschem unselect_all ; xschem select instance R1 ; click 0 -30
    check "S5 the selection changed in between (let go; another device selected by a command): a first click" \
        [list $a [sel]] {V1.0 V1.0}
    start ; clicks 1 0 -30 ; xschem wire 1000 1000 1100 1000 ; xschem unselect_all ; xschem select pin V1 0 ; click 0 -30
    check "S6 a wire drawn in between, and the same pin selected again: a first click" [sel] V1.0
    set got {}
    foreach how {{ev key} {xschem escape}} {
        start ; clicks 2 300 -30
        if {$how eq {ev key}} { xschem callback .drw 2 {*}[scr 300 -30] 65307 0 0 0 } else { xschem escape }
        lappend got [sel] ; click 300 -30 ; lappend got [sel]
        start ; clicks 2 300 -30 ; set ::click_cycles_objects 0 ; click 300 -30 ; lappend got [sel]
    }
    check "S9 Escape after two clicks (the key; the command), the selection kept: the next click is a first one, what it takes with the switch off" \
        [list [lindex $got 0] [lindex $got 3] [expr {[lindex $got 1] eq [lindex $got 2]}] [expr {[lindex $got 4] eq [lindex $got 5]}] [expr {[lindex $got 1] ne {R2.1}}]] {R1 R1 1 1 1}
    start ; clicks 2 0 -30 ; xschem unselect_all ; xschem select instance V1 ; click 0 -30
    check "S10 all let go and V1 selected again by a command: a first click" [sel] V1.0
    start ; clicks 2 0 -30 ; ev move {*}[scr 200 200] ; ev move {*}[scr 0 -30] ; click 0 -30
    check "S11 the pointer taken away and back: the clicks go on" [sel] $::UP
    start ; clicks 2 0 -30 ; xschem load $::SCH ; view 0.8 ; click 0 -30
    check "S7 the sheet loaded again: a first click" [sel] V1.0
    if {$::GUI && $::tabbed_interface} {
        start ; clicks 1 0 -30
        wfile [file join $::scratch other2420.sch] $::HEAD
        xschem new_schematic create {} [file join $::scratch other2420.sch] ; update
        set t2 [xschem get current_win_path]
        xschem new_schematic switch .drw ; update ; click 0 -30
        set a [sel]
        xschem new_schematic switch $t2 ; update ; xschem set_modify 0 ; xschem new_schematic destroy $t2 {} ; update
        catch {xschem new_schematic switch .drw} ; update
        check "S8 another tab in front in between: a first click" [list $a [expr {$t2 ne {.drw}}]] {V1.0 1}
    } else { puts "skip: S8 -- another tab: a display and tabs are needed" }
}

# F: the frame and a block of the devices library's kind, made here so that their sizes are known.
# frame: no pins, 2000 by 1400 about its origin. blk: 200 by 120, a pin on each side.
wfile [file join $scratch frame2420.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=logo\ntemplate=\"name=l1\"}\nV {}\nS {}\nE {}\nL 4 -1000 -700 1000 -700 {}\nL 4 1000 -700 1000 700 {}\nL 4 -1000 700 1000 700 {}\nL 4 -1000 -700 -1000 700 {}\n"
wfile [file join $scratch blk2420.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nE {}\nL 4 -100 -60 100 -60 {}\nL 4 100 -60 100 60 {}\nL 4 -100 60 100 60 {}\nL 4 -100 -60 -100 60 {}\nB 5 -102.5 -2.5 -97.5 2.5 {name=A dir=inout}\nB 5 97.5 -2.5 102.5 2.5 {name=B dir=inout}\n"
# `rot flip` of the frame, the block and R3 (whose long value lies over R4)
proc fsheet {{frame 1} {rot 0} {flip 0}} {
    set b {}
    if {$frame} { append b "C {[file join $::scratch frame2420.sym]} 500 0 $rot $flip {name=FR}\n" }
    append b "N 0 -100 0 -30 {lab=A}\nN 270 0 330 0 {lab=B}\nT {note} 270 30 0 0 0.6 0.6 {}\n"
    append b "C {devices/res.sym} 0 0 0 0 {name=R1 value=1k}\nC {[file join $::scratch blk2420.sym]} 300 0 $rot $flip {name=x1}\n"
    append b "C {devices/res.sym} 560 0 $rot $flip {name=R3 value=123456789012345678901234567890}\n"
    set f [file join $::scratch f$frame$rot$flip.sch] ; wfile $f $::HEAD$b
    start ; xschem load $f ; xschem unselect_all ; view 0.8
}
group F {
    foreach {rot flip} {0 0 1 0 2 0 0 1 1 1} {
        fsheet 1 $rot $flip ; set how "rotation $rot, flip $flip"
        check "F1 $how: four clicks on R1's body in a frame: R1 every time" [clicks 4 0 0] {R1 R1 R1 R1}
        fsheet 1 $rot $flip ; clicks 2 0 0 ; xschem delete
        check "F2 $how: two clicks on R1's body, then Delete: R1 is gone, the frame is there" \
            [list [regexp {R1:} [sheet]] [regexp {FR:} [sheet]]] {0 1}
        fsheet 1 $rot $flip ; set r [clicks 5 300 0]
        check "F3 $how: a wire inside a block in a frame: the wire, the block, the wire; no frame" $r \
            {wire:270,0,330,0 x1 wire:270,0,330,0 x1 wire:270,0,330,0}
        fsheet 1 $rot $flip ; set r [clicks 4 285 40]
        check "F4 $how: a text over the block: the text, the block, the text; no frame" $r {text x1 text x1}
    }
    foreach {rot flip} {0 0 1 0 0 1} {
        fsheet 0 $rot $flip
        # R4 on the side where R3's texts reach furthest, 80 from R3
        set box {lrange [lindex [split [xschem instance_bbox R3] \n] 0] 1 4}
        lassign [eval $box] a b c d ; set far 0
        foreach {len x y} [list [expr {560 - $a}] 480 0 [expr {$c - 560}] 640 0 [expr {-$b}] 560 -80 $d 560 80] {
            if {$len > $far} { set far $len ; set at [list $x $y] }
        }
        lassign $at x y
        xschem instance devices/res.sym $x $y 0 0 {name=R4 value=1} ; xschem unselect_all
        lassign [eval $box] a b c d
        check "F5 rotation $rot, flip $flip: (R3's texts reach over R4's middle)" [expr {$a < $x && $x < $c && $b <= $y && $y <= $d}] 1
        check "F5b rotation $rot, flip $flip: four clicks on R4's body: R4 every time" [clicks 4 $x $y] {R4 R4 R4 R4}
    }
    # the frame's own upper edge, y -700, with R5 across it
    fsheet 1 ; xschem instance devices/res.sym 100 -700 0 0 {name=R5 value=1k} ; xschem unselect_all
    xschem origin 200 900 0.8 ; set r [clicks 4 100 -700]
    check "F6 the frame's own edge with a device across it: both take their turn" \
        [list [lsort [lrange $r 0 1]] [expr {[lrange $r 0 1] eq [lrange $r 2 3]}]] {{FR R5} 1}
    check "F7 the frame's edge alone: the frame every time" [clicks 2 300 -700] {FR FR}
}

# the same steps with the switch on and off: `prep` selects what the clicks came to
proc both {on off} {
    start ; uplevel #0 $on ; set a [list [sel] [sheet] [idle] [xschem get modified]]
    start ; set ::click_cycles_objects 0 ; uplevel #0 $off ; set b [list [sel] [sheet] [idle] [xschem get modified]]
    list [expr {$a eq $b}] $a $b
}
start ; set SHEET0 [sheet]
group U {
    foreach {k n what pre} [list 1 1 "the pin" {xschem select pin V1 0} 2 2 "V1" {xschem select instance V1} 3 3 "the wire" {xschem select wire 0}] {
        set r [both "clicks $n 0 -30 ; drag 0 -30 -80 -30" "$pre ; drag 0 -30 -80 -30"]
        set moved [expr {[lindex $r 1 1] ne $::SHEET0 || ![lindex $r 1 2]}]
        check "U$k the clicks came to $what: a drag from the terminal does what it does with $what selected by a command and the switch off, and it did something (moved a thing, or has a wire in hand)" \
            [list [lindex $r 0] $moved] {1 1}
        if {![lindex $r 0]} { puts "      on  [lindex $r 1]\n      off [lindex $r 2]" }
    }
    start ; clicks 2 0 -30 ; drag 0 0 -80 0
    check "U2b the clicks came to V1: a drag of its body moves it, 80 to the left" [lsearch -inline [sheet] V1:*] V1:-80,0
    set r [both {click 0 -30 ; click 0 -30 1} {click 0 -30 ; click 0 -30 1}]
    check "U4 Shift and a click after a first click: as with the switch off, the pin" [list [lindex $r 0] [lindex $r 1 0]] {1 V1.0}
    set r [both {click 300 60 ; click 0 -30 1 ; click 0 0 1} {click 300 60 ; click 0 -30 1 ; click 0 0 1}]
    check "U5 Shift and clicks add: as with the switch off" [lindex $r 0] 1
    set r [both {click 0 0 ; click 0 0 4} {click 0 0 ; click 0 0 4}]
    check "U6 Ctrl and a click: as with the switch off" [lindex $r 0] 1
    # a double click where the clicks had come to V1: its first click alone would take the wire
    set r [both {clicks 2 0 -30 ; dbl 0 -30} {xschem select instance V1 ; dbl 0 -30}]
    check "U7 a double click under the Cadence settings grows the selection as with the switch off: more than one object" \
        [list [lindex $r 0] [expr {[llength [split [lindex $r 1 0] +]] > 1}]] {1 1}
    if {![lindex $r 0]} { puts "      on  [lindex $r 1]\n      off [lindex $r 2]" }
    set r [both {dbl 0 -30 ; dbl 0 -30} {dbl 0 -30 ; dbl 0 -30}]
    check "U8 two double clicks: the second grows further or the same, as with the switch off" [lindex $r 0] 1
    # the stock settings: a double click opens the properties of what its first click takes
    set ::PROP {}
    rename edit_prop edit_prop_2420 ; proc edit_prop {args} { lappend ::PROP [sel] }
    set stock {settings 0 ; set ::click_cycles_objects %d ; set ::PROP {} ; click 700 0 ; click 700 0 ; dbl 700 0 ; set ::GOT [list $::PROP [sel]]}
    foreach p {edit_vi_prop edit_vi_netlist_prop text_line enter_text} { if {[llength [info procs $p]]} { rename $p ${p}_2420 ; proc $p {args} { lappend ::PROP [sel] } } }
    start 0 ; eval [format $stock 1] ; set a $::GOT
    start 0 ; eval [format $stock 0] ; set b $::GOT
    foreach p {edit_vi_prop edit_vi_netlist_prop text_line enter_text edit_prop} { if {[llength [info procs ${p}_2420]]} { rename $p {} ; rename ${p}_2420 $p } }
    check "U9 the stock settings with the switch on, two slow clicks and a double click: the selection after it is the one with the switch off" \
        [list [lindex $a 1] [expr {[lindex $b 1] ne {}}]] [list [lindex $b 1] 1]
    check "U9b and the form was asked for that same object" [lindex $a 0] [lindex $b 0]
    if {$::GUI} { check "U9c (one form, for one object)" [list [llength [lindex $b 0]] [expr {[lindex $b 0] ne {{}}}]] {1 1} }
    # the click modes and a move put down
    set r [both {xschem select wire 0 ; xschem unselect_all ; xschem hilight_net_interactive ; clicks 3 0 -60 ; xschem abort_operation} \
                {xschem hilight_net_interactive ; clicks 3 0 -60 ; xschem abort_operation}]
    check "U10 three clicks on a wire in the net highlight mode select nothing" [list [lindex $r 0] [lindex $r 1 0]] {1 {}}
    xschem unhilight_all
    set steps {click 0 0 ; click 0 0 ; xschem move_objects ; click 100 0 ; click 100 0}
    set r [both $steps $steps]
    check "U11 a move put down by a click, and a click on V1 there: as with the switch off" [lindex $r 0] 1
}

group T {
    start ; click 0 -30 ; click 0 -30 ; set a [xschem get statusmsg]
    start ; xschem select instance V1 ; set b [xschem get statusmsg]
    check "T1 the status line gives the place and the size of V1, as for any device a click selects" [list [expr {$a eq $b}] [string match {n=*x = -15 * w = 30 h = 65} $a]] {1 1}
    start ; clicks 3 0 -30 ; set a [xschem get statusmsg] ; click 0 -30
    check "T1b the wire's line is not left standing when the clicks come round to the pin" \
        [list [string match {n=*h = 70} $a] [string match {mouse = 0 -30 - selected: 1 *} [xschem get statusmsg]]] {1 1}
    start ; set ::click_cycles_objects 0
    check "T2 the switch off: the pin every time" [clicks 3 0 -30] {V1.0 V1.0 V1.0}
    namespace eval ::slickprop {}
    set had [llength [info procs ::slickprop::on_selection_changed]]
    if {$had} { rename ::slickprop::on_selection_changed ::slickprop::osc_2420 }
    proc ::slickprop::on_selection_changed {args} { lappend ::HOOK [sel] }
    set ::HOOK {} ; set old 0 ; catch {set old $::slickprop_form_open}
    start ; set ::slickprop_form_open 1 ; clicks 3 0 -30 ; set ::slickprop_form_open $old
    rename ::slickprop::on_selection_changed {}
    if {$had} { rename ::slickprop::osc_2420 ::slickprop::on_selection_changed }
    check "T3 an open property form is told of each object the clicks came to" \
        [list [expr {{V1} in $::HOOK}] [expr {$::UP in $::HOOK}]] {1 1}
    set fd [open [file join [file dirname [info script]] .. .. src cadence_style_rc]] ; set t [read $fd] ; close $fd
    check "T4 the Cadence profile switches it on" [regexp -line {^set click_cycles_objects 1$} $t] 1
}

proc logfile {} { xschem get actionlog_filename }
if {[logfile] eq {}} {
    puts "skip: L* -- the session log is off here (--nolog); they run with --logdir"
} else {
    proc loggained {n} {
        set fd [open [logfile]] ; seek $fd $n ; set t [read $fd] ; close $fd
        set o {}
        foreach l [split $t \n] { if {[string trim $l] ne {} && ![string match {#*} $l]} { lappend o $l } }
        return $o
    }
    group L {
        foreach n {1 2 3 4} {
            start ; xschem log_action {# start} ; set at [file size [logfile]]
            clicks $n 0 -30 ; set s [sel]
            xschem log_action {# end}
            set lines [loggained $at]
            start
            set lf [file join $scratch replay2420.log] ; wfile $lf [join $lines \n]\n
            set rc [catch {replay_action_log $lf}]
            check "L$n $n clicks on the terminal, the log given again ends with the same object selected" [list $rc [sel]] [list 0 $s]
        }
        start ; clicks 2 0 -30 ; xschem log_action {# start} ; set at [file size [logfile]] ; click 0 -30 ; xschem log_action {# end}
        check "L5 the last line of the click that came to the wire names the wire" [lindex [loggained $at] end] {xschem select wire 0}
    }
}

catch {xschem abort_operation} ; xschem set readonly 0 ; xschem set_modify 0 ; xschem clear force
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else { puts "RESULT: $fail FAILED ($npass passed)" }
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
