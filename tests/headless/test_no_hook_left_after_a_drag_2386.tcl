# issue 2386 -- a block with a net label directly ON one of its pins, a wire drawn from that pin to
# a free end, the block picked together with the wire and dragged: no piece of wire with a free end
# is left where the label stood (doc/claude/issues/2386-no-hook-of-wire-is-left-after-a-drag-with-a-wire-from-a-labelled-pin.md).
#
# What a designer saw: after a drag of two pitches of the block's pins a hook of three short wires
# stood beside the pin's old place, its far end free. The press of a drag ties each moving pin to
# what stays at its place by a wire of no length, a net label included (connect_by_kissing()); where
# no route with corners keeps the nets the END keeps the rigid one and lays that short wire anew in
# three pieces round the pin's way out (fluid_reroute_body_crossing_feeds(), fluid_manh_route());
# the label then goes with the pin (label_ride_apply()) and the three pieces stood there with a
# free end. Issue 2397 takes them out after the ride (label_ride_drop_tails(), src/move.c). This
# suite holds that for the drag and its neighbours.
#
# One door was still open, and this issue closed it: where the labelled pin comes down into the row
# of another fed pin of the same block, the short wire is laid as a corner with its bend on the
# place that pin stood on, and the walk that takes it out stopped there, because a wire of the
# loaded sheet (that pin's feed) had ended on it. That end went with its pin. The walk now stops
# at such a place only where the end stayed (label_ride_start_end_stays_at(), src/move.c).
#
#   P  (display arm) a REAL pointer and real keys: the road (the block clicked, the wire
#      Shift-clicked, the block dragged 40 down), the sheet while the block is in hand, the key `u`,
#      the netlist and the saved sheet before the drag, after it and after `u`
#   R  the road by the same presses handed to the engine, and by the lines the session log writes
#   D  the door: by a real pointer (display arm) and by the engine, a pin label and a wire label,
#      three ways sideways with the pins' pitch down; the drags beside it; a second door (the bend
#      on the place the picked wire's own far end stood on); the door mirrored
#   K  where that walk must still stop: a corner the designer drew, a free end the designer drew,
#      the door's wire not picked; the door with the refusal switched off, as it is; and the rest
#      that stays with one leg of a drawn corner picked, as it is
#   S  the neighbours: other distances and ways, a wire label, nothing on the block's other pins,
#      a second block that is not picked, the label on a pin of a block that is not picked, a turn
#      and a flip in the middle of the drag
#   C  what is as it was: no drawn wire (three wires join the pin to the label, which stays), the
#      wire not picked, a picked wire whose own free end comes to stand where the label stood, the
#      drag there and back (and the wire of one snap step it leaves on the other side, held as it
#      is), a drag that is refused, and the refusal switched off (there the hook is left, as issue
#      2397 leaves every move with that setting)
#   L  (with --logdir) the road's lines of the session log, given again on the sheet as loaded
#
#   tests/headless/run_suites.sh [--nogui|--logdir] test_no_hook_left_after_a_drag_2386

source [file join [file dirname [info script]] scratch.tcl]
set scratch [test_scratch no_hook_2386]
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
# every sheet of the suite is a named file of the scratch folder; no autosave file beside it
set ::autosave_backup 0
set ::no_recent_files 1
if {$GUI} {
    proc tk_messageBox {args} { return ok }
    # the places of the presses are pixels of this window: its own size first
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}

# the settings of the user's form that the press and the move read (src/cadence_style_rc): the
# crosshair is on and stands for the pointer; enforce: the refusal of a move that changes nets
proc user {{enforce 1}} {
    foreach v {cadence_compat fluid_editing orthogonal_wiring autotrim_wires persistent_command
               intuitive_interface en_pin_select incremental_select} { set ::$v 1 }
    set ::fluid_enforce_invariants $enforce
    set ::enable_stretch 0 ; set ::infix_interface 0 ; set ::escape_deselects 0 ; set ::wire_exit_stub 0
    set ::draw_crosshair 1 ; set ::use_cursor_for_selection 1 ; set ::crosshair_size 2 ; set ::snap_cursor 1
    catch {xschem set intuitive_interface 1}
}
set SHEET [file join $scratch sheet.sch]
set HEAD "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
proc wfile {p body} { set f [open $p w] ; puts $f $body ; close $f }
proc rfile {p} { set f [open $p r] ; fconfigure $f -translation binary ; set t [read $f] ; close $f ; return $t }
# a file or a folder of the suite's own is removed: never a path outside the scratch folder
proc drop {p} {
    if {$::scratch eq {} || [string first $::scratch/ $p] != 0} { error "not a file of this suite: $p" }
    file delete -force $p
}
# the sheet written with `text` after its head, and loaded; nothing under way, nothing selected
proc sheet {text {enforce 1}} {
    catch {xschem abort_operation}
    xschem set_modify 0 ; xschem clear force
    user $enforce
    wfile $::SHEET "$::HEAD\n$text"
    xschem load $::SHEET ; xschem unselect_all
    catch {xschem set manhattan_lines 0}
    xschem zoom_box 700 60 1500 540 ; update idletasks
    foreach v {net_change violations dev_merges} { set ::fluid_last_move_$v 0 }
}
# the last move was refused: what the END counted for it (a pin off its net or a join, a short, two
# pins of one device on one net)
proc refused {} {
    foreach v {net_change violations dev_merges} { if {[set ::fluid_last_move_$v] > 0} { return 1 } }
    return 0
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
# where each instance stands, with its turn and its flip; one of them by its name
proc places {} {
    set o {} ; set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} { lassign [xschem instance_coord $i] nm s x y r f ; lappend o $nm@$x,$y,$r,$f }
    return $o
}
proc at {nm} { lsearch -inline [places] $nm@* }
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
# the wires, and the free ends, right of the block's body (the side of the labelled pin)
proc right {} { set o {} ; foreach w [wires] { if {[lindex [split $w ,] 0] >= 1100} { lappend o $w } } ; return $o }
proc rfree {} { set o {} ; foreach e [free_ends] { if {[lindex [split $e ,] 0] >= 1100} { lappend o $e } } ; return $o }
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
proc state {} { list [wires] [places] [nets] }
# the kinds of what is selected
proc seln {} { set o {} ; foreach e [xschem objects -selected] { lappend o [dict get $e type] } ; return [lsort $o] }
# the wire that lies over a place
proc wat {x y} {
    for {set i 0} {$i < [xschem get wires]} {incr i} {
        lassign [xschem wire_coord $i] a b c d
        if {$a == $c && $x == $a && $y >= min($b,$d) && $y <= max($b,$d)} { return $i }
        if {$b == $d && $y == $b && $x >= min($a,$c) && $x <= max($a,$c)} { return $i }
    }
    error "no wire over $x $y in [wires]"
}
# the netlist of the sheet as its file holds it, and the sheet as a save writes it
set NL [file join $scratch nl]
proc netl {} {
    file mkdir $::NL
    set ::netlist_dir $::NL ; catch {xschem set netlist_dir $::NL}
    xschem netlist -nohier -noalert
    set t {}
    foreach f [lsort [glob -nocomplain -directory $::NL *]] { append t [rfile $f] ; drop $f }
    return $t
}
proc saved {name} { set f [file join $::scratch $name] ; xschem saveas $f schematic ; set t [rfile $f] ; drop $f ; return $t }

# The block: a box with five pins on its left side, one above the other and 20 apart, and one pin,
# Z, on its right side, level with the uppermost of the five. Placed at 1000,300 the five stand at
# 850,260 .. 850,340 and Z at 1150,260.
set BLK [file join $scratch blk2386.sym]
set s "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -130 -50 130 -50 {}\nL 4 -130 50 130 50 {}\nL 4 -130 -50 -130 50 {}\nL 4 130 -50 130 50 {}"
set i 0
foreach y {-40 -20 0 20 40} { append s "\nL 4 -150 $y -130 $y {}\nB 5 -152.5 [expr {$y - 2.5}] -147.5 [expr {$y + 2.5}] {name=A$i dir=inout}" ; incr i }
append s "\nL 4 130 -40 150 -40 {}\nB 5 147.5 -42.5 152.5 -37.5 {name=Z dir=inout}"
wfile $BLK $s
proc L {kind x y name net {rot 0}} { return "C {devices/$kind.sym} $x $y $rot 0 {name=$name lab=$net}" }
# One scene: b9 at 1000,300. `feeds` 1: from each left pin a wire of 60 to a net label of its own.
# They stand in the file third, fourth, fifth, first, second pin: so the block dragged 40 down (two
# pitches of its pins) is MADE, by the rigid route, which is the move that laid the hook; with the
# feeds top to bottom that drag is refused. `kind`: the label on Z (`none`: no label). `tail` 1: a
# wire drawn from Z 80 to the right, to a free end at 1230,260. `extra`: more lines of the sheet.
proc scene {feeds kind tail {extra {}}} {
    set t "C {$::BLK} 1000 300 0 0 {name=b9}"
    if {$feeds} { foreach y {300 320 340 260 280} { set i [expr {($y - 260) / 20}] ; append t "\nN 790 $y 850 $y {}\n[L lab_pin 790 $y lf$i XL$i]" } }
    if {$kind ne {none}} { append t "\n[L $kind 1150 260 lz XZ 2]" }
    if {$tail} { append t "\nN 1150 260 1230 260 {}" }
    if {$extra ne {}} { append t "\n$extra" }
    return $t
}
# A second block: a box with two pins on its right side, one above the other and 40 apart. Placed
# at 1000,300 the upper, Y, stands at 1120,280 and the lower, Q, at 1120,320.
set BLKD [file join $scratch blk2386d.sym]
set s "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -100 -40 100 -40 {}\nL 4 -100 40 100 40 {}\nL 4 -100 -40 -100 40 {}\nL 4 100 -40 100 40 {}"
foreach {pn y} {Y -20 Q 20} { append s "\nL 4 100 $y 120 $y {}\nB 5 117.5 [expr {$y - 2.5}] 122.5 [expr {$y + 2.5}] {name=$pn dir=inout}" }
wfile $BLKD $s
# The door: that block as b9 at 1000,300, the label lz (`kind`) directly on Y, a wire drawn from Y
# 80 UP to a free end at 1120,200. `qfeed` 1: a wire of 60 from Q to a net label of its own.
proc door {kind {qfeed 1} {extra {}}} {
    set t "C {$::BLKD} 1000 300 0 0 {name=b9}\n[L $kind 1120 280 lz XY 2]\nN 1120 200 1120 280 {}"
    if {$qfeed} { append t "\nN 1120 320 1180 320 {}\n[L lab_pin 1180 320 lq XQ 2]" }
    if {$extra ne {}} { append t "\n$extra" }
    return $t
}

# the presses and the pointer's steps handed to the engine as the window hands them over
proc scr {x y} {
    set xo [xschem get xorigin] ; set yo [xschem get yorigin] ; set zm [xschem get zoom]
    list [expr {int(round(($x + $xo) / $zm))}] [expr {int(round(($y + $yo) / $zm))}]
}
set LAST {400 300}
proc key {k {st 0}} { lassign $::LAST mx my ; xschem callback .drw 2 $mx $my $k 0 0 $st ; update idletasks }
proc press {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 6 $sx $sy 0 0 0 0 ; xschem callback .drw 4 $sx $sy 0 1 0 0 }
proc motion {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy] ; xschem callback .drw 6 $sx $sy 0 0 0 256 }
proc release {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 5 $sx $sy 0 1 0 256 ; update idletasks }
proc clickat {x y} { press $x $y ; release $x $y }
proc shift_click {x y} {
    lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 6 $sx $sy 0 0 0 1 ; xschem callback .drw 4 $sx $sy 0 1 0 1
    xschem callback .drw 5 $sx $sy 0 1 0 257 ; update idletasks
}
# a drag: pressed at x y, the pointer taken dx dy away in steps of 10, let go there; `k`: a key
# pressed with Shift half way, the button still held (70: the flip, 82: the turn)
proc dragby {x y dx dy {k 0}} {
    press $x $y
    set n [expr {int(max(abs($dx), abs($dy)) / 10)}] ; if {$n < 1} { set n 1 }
    for {set i 1} {$i <= $n} {incr i} {
        motion [expr {$x + $dx * $i / $n}] [expr {$y + $dy * $i / $n}]
        if {$k && $i == ($n + 1) / 2} { key $k 257 }
    }
    release [expr {$x + $dx}] [expr {$y + $dy}]
}
# the block picked by a click on its body, each place of `also` by a Shift-click
proc picks {{also {1200 260}}} { clickat 1000 300 ; foreach {x y} $also { shift_click $x $y } }
# One drag of the road's kind from the sheet as loaded: what is picked, then b9 dragged. Answers the
# kinds picked, where the label lz stands, the wires right of the block's body, EVERY free end of the
# sheet, 1 if every pin is on the net it had, 1 if the key `u` gives the loaded sheet back.
proc drag {text also dx dy {k 0} {enforce 1}} {
    sheet $text $enforce
    set s0 [state]
    picks $also
    set p [seln]
    dragby 1000 300 $dx $dy $k
    xschem unselect_all
    set o [list $p [at lz] [right] [free_ends] [expr {[nets] eq [lindex $s0 2]}]]
    key 117
    lappend o [expr {[state] eq $s0}]
}
# One drag of the door's kind from the sheet as loaded: the block clicked, each place of `also`
# Shift-clicked, b9 dragged. Answers the kinds picked, where the block and the label lz stand, EVERY
# free end of the sheet, 1 if every pin is on the net it had, 1 if the netlist written after the
# drag is the one written before it; then, after the key `u`: 1 if the sheet is the loaded one, 1
# if the netlist is the first one again, 1 if the sheet saved then is byte for byte the one saved
# before the drag.
proc doordrag {text dx dy {also {1120 230}} {enforce 1}} {
    sheet $text $enforce
    saved door2386.sch ; set n0 [netl] ; set b0 [saved door2386.sch] ; set s0 [state]
    picks $also
    set p [seln]
    dragby 1000 300 $dx $dy
    xschem unselect_all
    set n1 [netl]
    set o [list $p [at b9] [at lz] [free_ends] [expr {[nets] eq [lindex $s0 2]}] [expr {$n1 eq $n0}]]
    key 117
    set back [expr {[state] eq $s0}]
    set n2 [netl] ; set b2 [saved door2386.sch]
    lappend o $back [expr {$n2 eq $n0}] [expr {$b2 eq $b0}]
}
# what a door drag by dx and dy must read: the block and the label dx and dy further, the one free
# end the drawn wire's own
proc doorexp {dx {dy 40}} {
    list {instance wire} b9@[expr {1000 + $dx}],[expr {300 + $dy}],0,0 lz@[expr {1120 + $dx}],[expr {280 + $dy}],2,0 [expr {1120 + $dx}],[expr {200 + $dy}] 1 1 1 1 1
}

# ── a real pointer and real keys ─────────────────────────────────────────────────────────
set LOGLINES {} ; set ROAD_END {}
proc logfile {} { if {[catch {xschem get actionlog_filename} f]} { return {} } ; return $f }
proc logsize {} { set f [logfile] ; if {$f eq {} || ![file exists $f]} { return 0 } ; file size $f }
proc loggained {n0} {
    set f [logfile] ; if {$f eq {} || ![file exists $f]} { return {} }
    set fd [open $f r] ; seek $fd $n0 ; set t [read $fd] ; close $fd
    set o {}
    foreach l [split [string trimright $t \n] \n] { if {$l ne {} && ![string match {#*} $l]} { lappend o $l } }
    return $o
}
set RK [file join $here real_keys.py]
set why {}
if {!$GUI} { set why {no display}
} elseif {![info exists ::env(DISPLAY)] || [catch {exec python3 $RK $::env(DISPLAY) probe} probe] || ![string match {real_keys: ok*} $probe]} {
    set why "no real pointer here ([expr {[info exists probe] ? [string range $probe 0 80] : {no DISPLAY}}])"
}
if {$why ne {}} {
    puts "skip: H2386-P1 H2386-P2 H2386-P3 H2386-D1 the road and the door by a real pointer and real keys -- $why; the rows run on the display arm"
} else {
    # the pointer, its button and the keys as the X server makes them; the window goes on working
    # while they are made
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
    proc rootpt {x y} { lassign [scr $x $y] sx sy ; list [expr {[winfo rootx .drw] + $sx}] [expr {[winfo rooty .drw] + $sy}] }
    group P {
        set ::LATE {}
        sheet [scene 1 lab_pin 1]
        raise . ; focus -force .drw ; catch {update}
        lassign [rootpt 720 80] ex ey
        rk m:[expr {$ex + 6}],[expr {$ey + 6}] w:40 m:$ex,$ey w:100
        set kb [test_keyboard_where .drw]
        # the netlist of the sheet and the sheet as a save writes it, before anything is picked. One
        # name for every save (the netlist names the sheet's file), and the netlist before the save
        # that is compared (it writes each wire's net into the wire, and a save writes that too)
        saved road2386.sch ; set n0 [netl] ; set b0 [saved road2386.sch]
        set s0 [state] ; set f0 [free_ends]
        catch {xschem log_action -noecho "# issue 2386: the road by a real pointer"}
        set log0 [logsize]
        # the block clicked, the wire Shift-clicked
        lassign [rootpt 1000 300] ax ay
        rk m:[expr {$ax + 5}],[expr {$ay + 5}] w:40 m:$ax,$ay w:100 bd:1 w:60 bu:1 w:150
        waitfor picked {[seln] eq {instance}}
        lassign [rootpt 1200 260] wx wy
        rk m:[expr {$wx + 5}],[expr {$wy + 5}] w:40 m:$wx,$wy w:100 kd:Shift_L w:60 bd:1 w:50 bu:1 w:60 ku:Shift_L w:150
        waitfor both-picked {[seln] eq {instance wire}}
        set picked [seln]
        # the block pressed and taken 40 down in four steps; the button stays down
        rk m:[expr {$ax + 5}],[expr {$ay + 5}] w:40 m:$ax,$ay w:100 bd:1 w:80
        foreach f {0.25 0.5 0.75 1.0} { lassign [rootpt 1000 [expr {300 + 40 * $f}]] qx qy ; rk m:$qx,$qy w:40 }
        waitfor in-hand {[at b9] eq {b9@1000,340,0,0}}
        set held [list [moving] [at lz] [right] [rfree]]
        rk w:60 bu:1 w:200
        waitfor let-go {![moving]}
        catch {xschem log_action -noecho "# issue 2386: the road's end"}
        set ::LOGLINES [loggained $log0]
        set nsel [llength [seln]]
        xschem unselect_all ; catch {update}
        set ::ROAD_END [state]
        set where [at b9]
        set put [list $where [at lz] [right] [free_ends] [expr {[nets] eq [lindex $s0 2]}]]
        check "H2386-P1 A REAL POINTER (the user's settings, the crosshair on): a block with a net label directly on its right pin, a wire drawn from that pin 80 to the right to a free end, a wire with a label from each of its five left pins. The block clicked, the wire Shift-clicked (two things picked), the block pressed and dragged 40 down, two pitches of its left pins, and let go. The block is 40 lower, the label stands on the pin's new place, the drawn wire is the ONE wire from the pin to its own free end, and that free end is the only free wire end of the sheet: no hook of wire is left beside the place the label stood on. Every pin of the sheet is on the net it had (the keyboard in the sheet; what was picked; then the block, the label, the wires right of the block, every free end, the nets as before; what did not come within its bound)" \
            [list $kb $picked $put $::LATE] \
            {.drw {instance wire} {b9@1000,340,0,0 lz@1150,300,2,0 1150,300-1230,300 1230,300 1} {}}
        check "H2386-P2 ... AND WHILE THE BLOCK IS IN HAND, the button still down after the fourth step: a move is under way, the label is on the pin, the drawn wire is one wire from the pin to its free end and nothing else ends free on that side of the block (a move under way; the label; the wires right of the block; the free ends there)" \
            $held {1 lz@1150,300,2,0 1150,300-1230,300 1230,300}
        set n1 [netl]
        rk m:[expr {$ex + 6}],[expr {$ey + 6}] w:40 m:$ex,$ey w:120 t:u w:250
        waitfor undone {[state] eq $s0}
        set back [expr {[state] eq $s0}]
        set n2 [netl] ; set b2 [saved road2386.sch]
        check "H2386-P3 ... THE NETLIST AND THE KEY `u`: the netlist written after the drag is the netlist written before it, line for line; ONE press of the key `u` gives the sheet of before the drag (the wires, where every device stands, the nets), the netlist written then is the same again, and the sheet saved then is, byte for byte, the sheet saved before the drag (where the block stands after the drag: the drag was made; the netlist names the block's six nets; it is the same after the drag; `u` gives the sheet back; the netlist is the same after `u`; the saved sheets are the same bytes and hold the drawn wire; what did not come within its bound)" \
            [list $where [regexp {XL0 XL1 XL2 XL3 XL4 XZ} $n0] [expr {$n1 eq $n0}] $back [expr {$n2 eq $n0}] [expr {$b2 eq $b0}] [regexp -all -line {^N 1150 260 1230 260 } $b0] $::LATE] \
            {b9@1000,340,0,0 1 1 1 1 1 1 {}}
    }
    # One drag of the door's kind by the real pointer: the block clicked, the drawn wire Shift-clicked,
    # the block pressed, taken dx and 40 down in four steps and let go; then `u` typed over an empty
    # place. Answers what `doordrag` answers, and what did not come within its bound.
    proc realdoor {kind dx} {
        set ::LATE {}
        sheet [door $kind]
        raise . ; focus -force .drw ; catch {update}
        lassign [rootpt 720 80] ex ey
        rk m:[expr {$ex + 6}],[expr {$ey + 6}] w:40 m:$ex,$ey w:100
        saved door2386.sch ; set n0 [netl] ; set b0 [saved door2386.sch] ; set s0 [state]
        lassign [rootpt 1000 300] ax ay
        rk m:[expr {$ax + 5}],[expr {$ay + 5}] w:40 m:$ax,$ay w:100 bd:1 w:60 bu:1 w:150
        waitfor picked {[seln] eq {instance}}
        lassign [rootpt 1120 230] wx wy
        rk m:[expr {$wx + 5}],[expr {$wy + 5}] w:40 m:$wx,$wy w:100 kd:Shift_L w:60 bd:1 w:50 bu:1 w:60 ku:Shift_L w:150
        waitfor both-picked {[seln] eq {instance wire}}
        set p [seln]
        rk m:[expr {$ax + 5}],[expr {$ay + 5}] w:40 m:$ax,$ay w:100 bd:1 w:80
        foreach f {0.25 0.5 0.75 1.0} { lassign [rootpt [expr {1000 + $dx * $f}] [expr {300 + 40 * $f}]] qx qy ; rk m:$qx,$qy w:40 }
        waitfor in-hand {[at b9] eq "b9@[expr {1000 + $dx}],340,0,0"}
        rk w:60 bu:1 w:200
        waitfor let-go {![moving]}
        xschem unselect_all ; catch {update}
        set n1 [netl]
        set o [list $p [at b9] [at lz] [free_ends] [expr {[nets] eq [lindex $s0 2]}] [expr {$n1 eq $n0}]]
        rk m:[expr {$ex + 6}],[expr {$ey + 6}] w:40 m:$ex,$ey w:120 t:u w:250
        waitfor undone {[state] eq $s0}
        set back [expr {[state] eq $s0}]
        set n2 [netl] ; set b2 [saved door2386.sch]
        lappend o $back [expr {$n2 eq $n0}] [expr {$b2 eq $b0}] $::LATE
    }
    group PD {
        set bad {} ; set n 0
        foreach kind {lab_pin lab_wire} {
            foreach dx {40 20 -40} {
                set got [realdoor $kind $dx]
                if {$got ne [concat [doorexp $dx] [list {}]]} { lappend bad [list $kind $dx $got] }
                incr n
            }
        }
        check "H2386-D1 THE DOOR, A REAL POINTER (the user's settings, the crosshair on): a block with two pins in one column, 40 apart: a net label directly on the upper one, a wire with a label from the lower one, a wire drawn 80 UP from the upper pin to a free end. The block clicked, the drawn wire Shift-clicked, the block pressed and dragged 40 down and 40, 20 or 40 the other way sideways, and let go; with a pin label and with a wire label. After each of the six drags the label is on its pin and the ONE free wire end of the sheet is the drawn wire's own: no wire nobody drew is left from the place the lower pin stood on. The nets are those of before, the netlist written after the drag is the one written before it; the real key `u` gives the loaded sheet, the netlist written then is the first again, the sheet saved then is byte for byte the sheet saved before the drag (how many drags; the ones that are not so, each: the label's kind, the way sideways, then what was picked, the block, the label, every free end, the nets as before, the netlist after the drag, the sheet after `u`, the netlist after `u`, the saved sheet's bytes, what did not come within its bound)" \
            [list $n $bad] {6 {}}
    }
}

# ── the road by the engine ───────────────────────────────────────────────────────────────
group R {
    check "H2386-R1 THE ROAD, THE SAME PRESSES HANDED TO THE ENGINE (every arm): the block clicked, the wire Shift-clicked, the block pressed, the pointer taken 40 down in steps of 10, the button let go. The label is on the pin's new place, the drawn wire is the one wire from the pin to its free end, which is the only free wire end of the sheet; the nets are those of before; the key `u` gives the loaded sheet (what was picked, the label, the wires right of the block, every free end, the nets as before, the sheet after `u`)" \
        [drag [scene 1 lab_pin 1] {1200 260} 0 40] \
        {{instance wire} lz@1150,300,2,0 1150,300-1230,300 1230,300 1 1}
    sheet [scene 1 lab_pin 1] ; set s0 [state]
    xschem select instance b9 ; xschem select wire [wat 1200 260]
    catch {xschem move_objects 0 40 kissing stretch} ; xschem unselect_all
    set a [list [at lz] [right] [free_ends] [expr {[nets] eq [lindex $s0 2]}]]
    xschem undo
    check "H2386-R2 ... AND BY THE LINE THE SESSION LOG WRITES FOR THAT DRAG (`xschem move_objects 0 40 kissing stretch` with the block and the wire selected): the same sheet (the label, the wires right of the block, every free end, the nets as before, the sheet after the undo)" \
        [lappend a [expr {[state] eq $s0}]] {lz@1150,300,2,0 1150,300-1230,300 1230,300 1 1}
    sheet [scene 1 lab_pin 1]
    saved road2386.sch ; set n0 [netl] ; set b0 [saved road2386.sch] ; set s0 [state]
    picks ; dragby 1000 300 0 40
    set where [at b9]
    set n1 [netl]
    key 117
    set back [expr {[state] eq $s0}]
    set n2 [netl] ; set b2 [saved road2386.sch]
    check "H2386-R3 ... THE NETLIST AND THE SAVED SHEET ON EVERY ARM: the netlist written after the drag is the one written before it; the key `u` gives the sheet back, the netlist written then is the same again, and the sheet saved then is byte for byte the sheet saved before the drag (where the block stands after the drag: the drag was made; the netlist names the block's six nets; the same after the drag; the sheet after `u`; the netlist after `u`; the saved sheets are the same bytes)" \
        [list $where [regexp {XL0 XL1 XL2 XL3 XL4 XZ} $n0] [expr {$n1 eq $n0}] $back [expr {$n2 eq $n0}] [expr {$b2 eq $b0}]] {b9@1000,340,0,0 1 1 1 1 1}
}

# ── the door: the labelled pin comes down into the row of another fed pin of its block ────
group D {
    set bad {} ; set n 0
    foreach kind {lab_pin lab_wire} {
        foreach dx {40 20 -40} {
            set got [doordrag [door $kind] $dx 40]
            if {$got ne [doorexp $dx]} { lappend bad [list $kind $dx $got] }
            incr n
        }
    }
    check "H2386-D2 THE DOOR, BY PRESSES HANDED TO THE ENGINE (every arm): a block with two pins in one column, 40 apart: a net label directly on the upper one, a wire with a label from the lower one, a wire drawn 80 UP from the upper pin to a free end. The block clicked, the drawn wire Shift-clicked, the block dragged 40 down (the pitch of the two pins) and 40, 20 or 40 the other way sideways; with a pin label and with a wire label. The upper pin comes down into the row the lower pin stood in. After each of the six drags the label is on its pin, and the ONE free wire end of the sheet is the drawn wire's own: no wire is left from the place the lower pin stood on to the upper pin. The nets are those of before, the netlist written after the drag is the netlist written before it, the key `u` gives the loaded sheet, the netlist written then is the first again and the sheet saved then is byte for byte the sheet saved before the drag (how many drags; the ones that are not so, each: the label's kind, the way sideways, then what was picked, the block, the label, every free end, the nets as before, the netlist after the drag, the sheet after `u`, the netlist after `u`, the saved sheet's bytes)" \
        [list $n $bad] {6 {}}
    set bad {} ; set n 0
    foreach {qfeed dx dy} {1 80 40  1 40 20  1 40 60  1 0 40  0 40 40  0 20 40} {
        set got [doordrag [door lab_pin $qfeed] $dx $dy]
        if {$got ne [doorexp $dx $dy]} { lappend bad [list $qfeed $dx $dy $got] }
        incr n
    }
    check "H2386-D3 BESIDE THE DOOR, AS IT WAS: the same block, label and drawn wire, both picked: 80 sideways with 40 down, 40 sideways with 20 and with 60 down, 40 straight down, and with nothing on the lower pin 40 and 20 sideways with 40 down. After each the label is on its pin, the one free end is the drawn wire's own, the nets, the netlist and the sheet after `u` are those of before (how many drags; the ones that are not so)" \
        [list $n $bad] {6 {}}
    set bad {} ; set n 0
    foreach qfeed {0 1} {
        foreach dx {40 -40 20} {
            set got [doordrag [door lab_pin $qfeed] $dx -80]
            if {$got ne [doorexp $dx -80]} { lappend bad [list $qfeed $dx $got] }
            incr n
        }
    }
    check "H2386-D4 A SECOND DOOR: THE BEND ON THE PLACE THE PICKED WIRE'S OWN FAR END STOOD ON. The same block, the label on its upper pin, the wire drawn 80 up from that pin picked with the block; the block taken 80 UP, the wire's own length, and 40, 40 the other way or 20 sideways; with nothing on the lower pin and with its feed. The short wire's bend falls on the place the drawn wire's free end stood on; that wire was picked whole and went with the block. After each of the six drags no wire runs from the pin sideways to that place: the label is on its pin, the one free end is the drawn wire's own, the nets, the netlist and the sheet after `u` are those of before (how many drags; the ones that are not so, each: the lower pin fed or not, the way sideways, then what `doordrag` reads)" \
        [list $n $bad] {6 {}}
    # the door mirrored: the block flipped, its two pins on its left side (880,280 and 880,320); the
    # lower pin's feed comes from the left, so the end on the pin is that wire's SECOND end
    set bad {} ; set n 0
    foreach {kind dx} {lab_pin 40  lab_pin -40  lab_pin 20  lab_pin -20  lab_wire 40  lab_wire -40} {
        set got [doordrag "C {$BLKD} 1000 300 0 1 {name=b9}\n[L $kind 880 280 lz XY]\nN 880 200 880 280 {}\nN 820 320 880 320 {}\n[L lab_pin 820 320 lq XQ]" $dx 40 {880 230}]
        set exp [list {instance wire} b9@[expr {1000 + $dx}],340,0,1 lz@[expr {880 + $dx}],320,0,0 [expr {880 + $dx}],240 1 1 1 1 1]
        if {$got ne $exp} { lappend bad [list $kind $dx $got] }
        incr n
    }
    check "H2386-D5 THE DOOR MIRRORED: the block flipped, its two pins on its left side; the label on the upper one, the lower one fed from the left (the end of that feed on the pin is the wire's second end, where the door's is its first), the wire drawn 80 up from the upper pin picked with the block; 40 down and 40 or 20 sideways, either way; a pin label and a wire label. After each of the six drags no wire is left from the place the lower pin stood on: the label is on its pin, the one free end is the drawn wire's own, the nets, the netlist and the sheet after `u` are those of before (how many drags; the ones that are not so, each: the label's kind, the way sideways, then what `doordrag` reads)" \
        [list $n $bad] {6 {}}
}

# ── where the walk that takes the leftover out must still stop ───────────────────────────
group K {
    # a resistor named b9 at 1000,300 (its pins at 1000,270 and 1000,330), the label lz on its upper pin
    set RES "C {devices/res.sym} 1000 300 0 0 {name=b9 value=1k}\n[L lab_pin 1000 270 lz XZ]\nN 1000 240 1000 270 {}\nN 980 240 1000 240 {}"
    sheet $RES ; set s0 [state]
    picks {} ; set p [seln]
    dragby 1000 300 -20 -20 ; xschem unselect_all
    set a [list $p [at b9] [at lz] [wires] [free_ends] [expr {[nets] eq [lindex $s0 2]}]]
    key 117
    check "H2386-K1 A CORNER THE DESIGNER DREW STAYS. A resistor with a net label on its upper pin and a wire drawn from that pin 30 up and then 20 to the left, to a free end; the resistor alone dragged 20 to the left and 20 up, so that the pin comes to stand under the place the free end was drawn on. The press's short wire is laid over the first leg's place up to the corner, and it is taken out only up to there: at the corner two wires of the loaded sheet ended and neither end was held by the move. The second leg is where it was drawn and a wire joins it to the pin: nothing of the designer's wire is gone (what was picked, the resistor, the label, the wires, every free end, the nets as before, the sheet after `u`)" \
        [lappend a [expr {[state] eq $s0}]] {instance b9@980,280,0,0 lz@980,250,0,0 {980,240-1000,240 980,240-980,250} 1000,240 1 1}
    check "H2386-K2 A FREE END THE DESIGNER DREW STAYS. The block with its five feeds, the label on its right pin and a wire drawn from that pin 20 to the right to a free end, NOT picked; the block alone dragged 10 to the right and 20 down. The short wire's first piece ends on the place of the drawn wire's free end, and the walk stops there: a wire of the loaded sheet ended on it and that end was not held. The free end is where it was drawn and copper joins it to the pin (what was picked, the label, the wires right of the block, every free end, the nets as before, the sheet after `u`)" \
        [drag [scene 1 lab_pin 0 "N 1150 260 1170 260 {}"] {} 10 20] \
        {instance lz@1160,280,2,0 {1160,280-1170,280 1170,260-1170,280} 1170,260 1 1}
    check "H2386-K3 THE DOOR WITH THE DRAWN WIRE NOT PICKED (the block alone, 40 to the right and 40 down): the label goes with its pin, the drawn wire's free end stays where it was drawn and its copper to the pin runs over the place the lower pin stood on; nothing of it is taken out, and that free end is the only one (what was picked, the block, the label, every free end, the nets as before, the netlist after the drag, the sheet after `u`, the netlist after `u`, the saved sheet's bytes)" \
        [doordrag [door lab_pin] 40 40 {}] {instance b9@1040,340,0,0 lz@1160,320,2,0 1120,200 1 1 1 1 1}
    check "H2386-K4 A LIMIT, HELD AS IT IS: THE DOOR WITH THE REFUSAL SWITCHED OFF (`fluid_enforce_invariants` 0): nothing is taken out with that setting (row C6 says why), so both pieces of the short wire are left, from the place the label stood on down to the place the lower pin stood on and on to the pin, and the end on the label's old place is free beside the drawn wire's own (what was picked, the block, the label, every free end, the nets as before, the netlist after the drag, the sheet after `u`, the netlist after `u`, the saved sheet's bytes)" \
        [doordrag [door lab_pin] 40 40 {1120 230} 0] {{instance wire} b9@1040,340,0,0 lz@1160,320,2,0 {1120,280 1160,240} 1 1 1 1 1}
    # a wire with a corner drawn from the labelled pin: 40 up, then 40 to the right to a free end
    set CORNER "C {$BLKD} 1000 300 0 0 {name=b9}\n[L lab_pin 1120 280 lz XY 2]\nN 1120 240 1120 280 {}\nN 1120 240 1160 240 {}"
    set a {}
    foreach also {{1120 260} {1120 260 1140 240}} {
        sheet $CORNER ; set s0 [state]
        picks $also ; set p [seln]
        dragby 1000 300 60 -40 ; xschem unselect_all
        set r [list $p [at b9] [at lz] [wires] [free_ends] [expr {[nets] eq [lindex $s0 2]}]]
        key 117 ; lappend r [expr {[state] eq $s0}]
        lappend a $r
    }
    check "H2386-K5 A LIMIT, HELD AS IT IS: WITH ONE LEG OF A DRAWN CORNER PICKED A REST OF THE SHORT WIRE STAYS, ONE END FREE. A wire drawn from the labelled pin 40 up and then 40 to the right to a free end; the block clicked, the FIRST leg Shift-clicked, the block dragged 60 to the right and 40 up, so that the pin comes to stand in the row of the leg that was not picked, 20 beyond the place its free end stood on. The picked leg is carried, the other leg slides up with it and keeps its free end's column; and from the pin a wire of 20 nobody drew runs back to the place that free end stood on, where it ends free. The walk cuts the short wire back to a free end of the loaded sheet that is no longer there. Not cured here; this row says when it changes. The nets are those of before, `u` gives the loaded sheet. With BOTH legs picked nothing is left (the first leg picked, then both; each: what was picked, the block, the label, the wires, every free end, the nets as before, the sheet after `u`)" \
        $a {{{instance wire} b9@1060,260,0,0 lz@1180,240,2,0 {1160,200-1180,200 1160,240-1180,240 1180,200-1180,240} {1160,200 1160,240} 1 1} {{instance wire wire} b9@1060,260,0,0 lz@1180,240,2,0 {1180,200-1180,240 1180,200-1220,200} 1220,200 1 1}}
}

# ── the neighbours ───────────────────────────────────────────────────────────────────────
group S {
    # every distance: the label on Z's new place, the drawn wire one wire from there, its free end the only one
    set bad {} ; set n 0
    foreach {dx dy} {0 20  0 10  0 200  40 0  -40 0  40 40  30 20  200 0  100 -100} {
        set zx [expr {1150 + $dx}] ; set zy [expr {260 + $dy}] ; set fx [expr {1230 + $dx}]
        set exp [list {instance wire} lz@$zx,$zy,2,0 [format {%g,%g-%g,%g} $zx $zy $fx $zy] [format {%g,%g} $fx $zy] 1 1]
        set got [drag [scene 1 lab_pin 1] {1200 260} $dx $dy]
        if {$got ne $exp} { lappend bad [list $dx $dy $got] }
        incr n
    }
    check "H2386-S1 OTHER DISTANCES AND WAYS, the block and its drawn wire picked: one pitch down (20), one snap step down (10), a long way down (200), 40 and 200 along the wire, 40 against it, and three drags that are neither (40 and 40, 30 and 20, 100 to the right and 100 up). In every one the label stands on the pin's new place, the drawn wire is the one wire from the pin to its free end, that free end is the only free wire end of the sheet, the nets are those of before and the key `u` gives the loaded sheet (how many drags were made; the ones that are not so)" \
        [list $n $bad] {9 {}}
    check "H2386-S2 A WIRE LABEL (`lab_wire`) WHERE THE ROAD HAS A PIN LABEL: 40 down and 20 down: as for the pin label (each: what was picked, the label, the wires right of the block, every free end, the nets as before, the sheet after `u`)" \
        [list [drag [scene 1 lab_wire 1] {1200 260} 0 40] [drag [scene 1 lab_wire 1] {1200 260} 0 20]] \
        {{{instance wire} lz@1150,300,2,0 1150,300-1230,300 1230,300 1 1} {{instance wire} lz@1150,280,2,0 1150,280-1230,280 1230,280 1 1}}
    check "H2386-S3 NOTHING ON THE BLOCK'S LEFT PINS (the routes with corners keep the nets, the short wire of the press is one straight wire): 40 down, 20 down, 40 to the right and 40 down: the same" \
        [list [drag [scene 0 lab_pin 1] {1200 260} 0 40] [drag [scene 0 lab_pin 1] {1200 260} 0 20] [drag [scene 0 lab_pin 1] {1200 260} 40 40]] \
        {{{instance wire} lz@1150,300,2,0 1150,300-1230,300 1230,300 1 1} {{instance wire} lz@1150,280,2,0 1150,280-1230,280 1230,280 1 1} {{instance wire} lz@1190,300,2,0 1190,300-1270,300 1270,300 1 1}}
    # a second block, b8, 160 below the first: a label on its pin Z (1150,420), a wire drawn from it to 1230,420
    set B8 "C {$BLK} 1000 460 0 0 {name=b8}\n[L lab_pin 1150 420 ly XY 2]\nN 1150 420 1230 420 {}"
    set a [drag [scene 1 lab_pin 1 $B8] {1200 260} 0 40]
    sheet [scene 1 lab_pin 1 $B8] ; picks ; dragby 1000 300 0 40 ; xschem unselect_all
    lappend a [at b8] [at ly] [expr {{1150,420-1230,420} in [wires]}]
    set b [drag [scene 1 lab_pin 1 $B8] {1200 260 1200 420} 0 40]
    sheet [scene 1 lab_pin 1 $B8] ; picks {1200 260 1200 420} ; dragby 1000 300 0 40 ; xschem unselect_all
    lappend b [at b8] [at ly]
    check "H2386-S4 A SECOND BLOCK THAT IS NOT PICKED, WITH A LABEL ON ITS PIN AND A DRAWN WIRE OF ITS OWN, BESIDE THE ONE THAT IS. The first block and its wire dragged 40 down: the first block's label is on its pin and its wire has the one free end; the second block, its label and its wire are where they were, its wire's free end the only other free end. Then the second block's wire picked too (three things; that wire is carried off its block's pin): no free end but the two drawn wires' own, the nets as before, `u` gives the loaded sheet (what was picked, the first label, the wires right of the blocks, every free end, the nets as before, the sheet after `u`; then the second block, its label, and whether its wire is where it was)" \
        [list $a $b] \
        {{{instance wire} lz@1150,300,2,0 {1150,300-1230,300 1150,420-1230,420} {1230,300 1230,420} 1 1 b8@1000,460,0,0 ly@1150,420,2,0 1} {{instance wire wire} lz@1150,300,2,0 {1150,300-1230,300 1150,420-1150,460 1150,460-1230,460} {1230,300 1230,460} 1 1 b8@1000,460,0,0 ly@1150,420,2,0}}
    # the label on Z of b9, which is NOT picked; the wire from Z runs to the first left pin of a third
    # block, b7 (at 1460,300: that pin at 1310,260), which is picked with the wire and dragged
    set B7 "C {$BLK} 1460 300 0 0 {name=b7}\nN 1150 260 1310 260 {}"
    set a {}
    foreach dy {40 20} {
        sheet "[scene 1 lab_pin 0]\n$B7" ; set s0 [state]
        clickat 1460 300 ; shift_click 1250 260
        set p [seln]
        dragby 1460 300 0 $dy ; xschem unselect_all
        set r [list $p [at b7] [at lz] [right] [free_ends] [expr {[nets] eq [lindex $s0 2]}]]
        key 117 ; lappend r [expr {[state] eq $s0}]
        lappend a $r
    }
    check "H2386-S5 THE LABEL ON A PIN OF A BLOCK THAT IS NOT PICKED: the wire from that pin runs to a pin of another block, which is picked with the wire and dragged 40 down, then 20 down. The label stays on its pin, a corner joins the pin to the wire where the drag took it, no wire end is free, the nets are those of before, `u` gives the loaded sheet (each: what was picked, the dragged block, the label, the wires right of the first block, every free end, the nets as before, the sheet after `u`)" \
        $a {{{instance wire} b7@1460,340,0,0 lz@1150,260,2,0 {1150,260-1150,300 1150,300-1310,300} {} 1 1} {{instance wire} b7@1460,320,0,0 lz@1150,260,2,0 {1150,260-1150,280 1150,280-1310,280} {} 1 1}}
    # a turn and a flip in the middle of the drag (Shift-R, Shift-F with the button held)
    sheet [scene 1 lab_pin 1] ; set s0 [state]
    picks ; dragby 1000 300 0 40 70 ; xschem unselect_all
    set flip [list [expr {[state] eq $s0}] [refused]]
    check "H2386-S6 A TURN AND A FLIP IN THE MIDDLE OF THE DRAG (Shift-R, Shift-F with the button held), the block and its wire picked, 40 down. The turn is made: the label is on the turned pin, the drawn wire runs from it to its free end, which is the only free end, the nets are those of before, `u` gives the loaded sheet. The flip of this block is refused (its feeds would be joined) and the sheet is as it was. With nothing on the left pins both are made, with the one free end (the turn; the flip: the sheet as it was, a refusal counted; then the turn and the flip with nothing on the left pins)" \
        [list [drag [scene 1 lab_pin 1] {1200 260} 0 40 82] $flip [drag [scene 0 lab_pin 1] {1200 260} 0 40 82] [drag [scene 0 lab_pin 1] {1200 260} 0 40 70]] \
        {{{instance wire} lz@1040,490,3,0 {} 1040,570 1 1} {1 1} {{instance wire} lz@1040,490,3,0 {} 1040,570 1 1} {{instance wire} lz@850,300,2,1 {} 770,300 1 1}}
}

# ── what is as it was ────────────────────────────────────────────────────────────────────
group C {
    check "H2386-C1 NO DRAWN WIRE (the block alone, 40 down): as before, the label does not go with the pin: it stays where it stood and three wires round the pin's way out join the pin to it. They are the label's connection, with no free end; the nets are those of before, `u` gives the loaded sheet (what was picked, the label, the wires right of the block, every free end, the nets as before, the sheet after `u`)" \
        [drag [scene 1 lab_pin 0] {} 0 40] \
        {instance lz@1150,260,2,0 {1150,260-1160,260 1150,300-1160,300 1160,260-1160,300} {} 1 1}
    check "H2386-C2 THE WIRE DRAWN AND NOT PICKED (the block alone, 40 down): the label goes with the pin, the drawn wire's free end stays where it was drawn and copper joins the pin to it; that free end is the only one (what was picked, the label, the wires right of the block, every free end, the nets as before, the sheet after `u`)" \
        [drag [scene 1 lab_pin 1] {} 0 40] \
        {instance lz@1150,300,2,0 {1150,300-1230,300 1230,260-1230,300} 1230,260 1 1}
    sheet [scene 0 lab_pin 1] ; set s0 [state]
    picks ; dragby 1000 300 -80 0 ; xschem unselect_all
    set a [list [at lz] [wires] [free_ends] [expr {[nets] eq [lindex $s0 2]}]]
    key 117
    check "H2386-C3 A PICKED WIRE WHOSE OWN FREE END COMES TO STAND WHERE THE LABEL STOOD IS NOT TAKEN FOR A LEFTOVER: the block with nothing on its left pins and its drawn wire of 80, both dragged 80 to the left, against the wire. The wire is whole, from the pin's new place to its free end, which now stands exactly on the place the label left (the label, the wires, every free end, the nets as before, the sheet after `u`)" \
        [lappend a [expr {[state] eq $s0}]] {lz@1070,260,2,0 1070,260-1150,260 1150,260 1 1}
    sheet [scene 1 lab_pin 1] ; set s0 [state]
    picks ; dragby 1000 300 0 40 ; dragby 1000 340 0 -40 ; xschem unselect_all
    check "H2386-C4 THE DRAG THERE AND BACK, on the side of the labelled pin: 40 down and 40 up again, the block and its wire picked: the block and the label are where they were and the drawn wire is the wire that was drawn, its free end the only one on that side (the block, the label, the wires right of the block, the free ends there, the nets as before)" \
        [list [at b9] [at lz] [right] [rfree] [expr {[nets] eq [lindex $s0 2]}]] \
        {b9@1000,300,0,0 lz@1150,260,2,0 1150,260-1230,260 1230,260 1}
    set new {} ; foreach w [wires] { if {$w ni [lindex $s0 0]} { lappend new $w } }
    set gone {} ; foreach w [lindex $s0 0] { if {$w ni [wires]} { lappend gone $w } }
    check "H2386-C4b A LIMIT, HELD AS IT IS: AFTER THAT DRAG THERE AND BACK THE WHOLE SHEET HAS ONE WIRE MORE THAN THE LOADED ONE, on the other side of the block: a wire of one snap step from the second of the fed pins toward the box, its far end free. Every wire of the loaded sheet is there, the nets are those of before. It is older than the label's ride and is not taken out here; this row says when that changes (the wires that the loaded sheet did not have; the wires of the loaded sheet that are gone; every free end of the sheet)" \
        [list $new $gone [free_ends]] {850,280-860,280 {} {1230,260 860,280}}
    sheet [scene 1 lab_pin 1] ; set s0 [state]
    picks ; dragby 1000 300 0 -40 ; xschem unselect_all
    check "H2386-C5 A DRAG THAT IS REFUSED LEAVES THE SHEET AS IT WAS: the same block and wire dragged 40 UP (a pin would leave its net): the wires, where everything stands and the nets are those of before, and the refusal is counted (the sheet as it was; a net change counted)" \
        [list [expr {[state] eq $s0}] [refused]] {1 1}
    set a {}
    foreach feeds {1 0} {
        sheet [scene $feeds lab_pin 1] 0 ; set s0 [state]
        picks ; dragby 1000 300 0 40 ; xschem unselect_all
        lappend a [list [at lz] [right] [free_ends] [expr {[nets] eq [lindex $s0 2]}]]
    }
    check "H2386-C6 A LIMIT, HELD AS IT IS: WITH THE REFUSAL SWITCHED OFF (`fluid_enforce_invariants` 0) THE HOOK IS LEFT. Issue 2397 takes nothing out with that setting (a move that joins nets is made there, and a wire cut back onto a pin went along with the next move), so the road ends as it did before that issue: the label on the pin, the drawn wire cut where the hook meets it, and three wires from the pin back to the place the label left, where one end is free; with nothing on the left pins it is one wire from the pin to that place. The nets are those of before (the feeds; then nothing on the left pins: the label, the wires right of the block, every free end, the nets as before)" \
        $a {{lz@1150,300,2,0 {1150,260-1160,260 1150,300-1160,300 1160,260-1160,300 1160,300-1230,300} {1150,260 1230,300} 1} {lz@1150,300,2,0 {1150,260-1150,300 1150,300-1230,300} {1150,260 1230,300} 1}}
}

# ── the session log ──────────────────────────────────────────────────────────────────────
if {[logfile] eq {} || $why ne {}} {
    puts "skip: H2386-L1 the road's lines of the session log given again -- [expr {$why ne {} ? $why : {the log is off here (--nolog)}}]; the row runs with --logdir"
} else {
    group L {
        set l $::LOGLINES
        sheet [scene 1 lab_pin 1]
        foreach line $l { catch {uplevel #0 $line} }
        xschem unselect_all
        check "H2386-L1 THE ROAD'S LINES OF THE SESSION LOG, GIVEN AGAIN ON THE SHEET AS LOADED: the real pointer's click, Shift-click and drag wrote three lines: a click's line at the block, a click's line with `add` at the wire, and the move's line with the words that take the wires along. Given again in that order they end in the sheet the session ended in, with no hook (three lines; the first two are clicks' lines, the second with `add`; the third; the sheet they end in is the session's)" \
            [list [llength $l] [string match {xschem select_at 1000 300 -pick *} [lindex $l 0]] [string match {xschem select_at 1200 260 add -pick *} [lindex $l 1]] [lindex $l 2] [expr {[state] eq $::ROAD_END}]] \
            {3 1 1 {xschem move_objects 0 40 kissing stretch} 1}
    }
}

# ── the end ──────────────────────────────────────────────────────────────────────────────
catch {xschem abort_operation}
xschem set_modify 0
xschem clear force
drop $BLK
drop $BLKD
if {[file exists $NL]} { drop $NL }
check "H2386-E1 nothing of the suite is left beside its sheet" [lsort [glob -nocomplain -directory $scratch -tails *]] {sheet.sch}
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
