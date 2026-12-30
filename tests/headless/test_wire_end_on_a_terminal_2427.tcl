# test_wire_end_on_a_terminal_2427.tcl -- issue 2427
#
# With a wire selected, a drag that began on the terminal the wire touches moved the wire's end
# off the pin: the nets changed, nothing said so, and the session log had only a comment. Where a
# plain drag takes the wires along (the Cadence-style settings, or `enable_stretch`) an end that
# stands on a pin or on another wire is not grabbed by itself any more: the drag from there does
# what a drag from anywhere else on the wire does (edit_wire_point(), src/callback.c). Where a
# plain drag leaves the wires behind, the end comes off as before and it is said.
#
#   E*  the drag from the terminal against the drag from the wire's middle: a pin, a corner, a T;
#       fluid editing on and off; the clicks that come to the wire (issue 2420); enable_stretch
#   K*  what stays: a free end is grabbed, a click moves nothing, one `u`, Ctrl and a drag
#   S*  the stock settings: the end comes off, one sentence, none for an end that slides along
#   L*  the session log's line, given again (with --logdir)
#
# Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_wire_end_on_a_terminal_2427
source [file join [file dirname [info script]] scratch.tcl]
set suite_name wire_end_2427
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
# V1 and R1 tied by a straight wire between their upper pins; a corner under V1 with a free far
# end; a bus from R2 to R3 with a tap to R4
set B "N 0 -30 200 -30 {}\nN 0 30 0 100 {}\nN 0 100 100 100 {}\nN 400 0 500 0 {}\nN 400 -100 400 100 {}\n"
append B "C {devices/vsource.sym} 0 0 0 0 {name=V1 value=1}\nC {devices/res.sym} 200 0 0 0 {name=R1 value=1k}\n"
append B "C {devices/res.sym} 400 -130 0 0 {name=R2 value=1k}\nC {devices/res.sym} 400 130 0 0 {name=R3 value=1k}\n"
append B "C {devices/res.sym} 500 30 0 0 {name=R4 value=1k}\n"
set SCH [file join $scratch end2427.sch]
wfile $SCH $HEAD$B
proc view {z} { xschem origin 200 300 $z ; update idletasks }
proc start {{cad 1}} {
    settings $cad
    catch {xschem abort_operation} ; catch {xschem abort_operation}
    xschem set readonly 0 ; xschem set_modify 0 ; xschem clear force
    xschem load $::SCH ; xschem unselect_all ; view 0.8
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
proc click {x y {st 0} {dx 0} {dy 0} {gap 2000}} {
    lassign [scr $x $y] sx sy ; incr sx $dx ; incr sy $dy ; incr ::NOW $gap
    ev move $sx $sy $st ; ev down $sx $sy $st ; ev up $sx $sy $st
}
proc drag {x y x2 y2 {st 0}} {
    lassign [scr $x $y] sx sy ; incr ::NOW 2000
    ev move $sx $sy $st ; ev down $sx $sy $st
    for {set i 1} {$i <= 8} {incr i} {
        lassign [scr [expr {$x + ($x2 - $x) * $i / 8.0}] [expr {$y + ($y2 - $y) * $i / 8.0}]] px py
        ev move $px $py [expr {256 | $st}]
    }
    ev up $px $py $st
}

proc sheet {} {
    set o {}
    for {set i 0} {$i < [xschem get wires]} {incr i} {
        lassign [xschem wire_coord $i] x1 y1 x2 y2
        lappend o [join [concat {*}[lsort [list [list $x1 $y1] [list $x2 $y2]]]] ,]
    }
    lsort $o
}
# which pins are on one net: the groups of more than one pin
proc nets {} {
    for {set i 0} {$i < [xschem get instances]} {incr i} {
        set n [xschem getprop instance $i name]
        foreach p [expr {[string match V* $n] ? {p m} : {P M}}] { lappend g([xschem instance_net $n $p]) $n.$p }
    }
    set o {}
    foreach k [array names g] { if {[llength $g($k)] > 1} { lappend o [join [lsort $g($k)] +] } }
    lsort $o
}
set NETS {R1.P+V1.p R2.M+R3.P+R4.P}
proc wire_at {x1 y1 x2 y2} {
    for {set i 0} {$i < [xschem get wires]} {incr i} {
        if {[lrange [xschem wire_coord $i] 0 3] eq [list $x1 $y1 $x2 $y2]} { return $i }
    }
    return -1
}
proc pick {w} { xschem unselect_all ; xschem select wire [wire_at {*}$w] }
proc idle {} { expr {([xschem get ui_state] & ~8) == 0} }
# the drag by dx,dy from a place, the wire selected before it: {nets sheet idle}
proc go {w x y dx dy} { pick $w ; drag $x $y [expr {$x+$dx}] [expr {$y+$dy}] ; list [nets] [sheet] [idle] }

group E {
    start ; set SHEET0 [sheet]
    check "E0 the loaded sheet: V1 and R1 are tied, R2, R3 and R4 are tied" [nets] $NETS
    foreach {tag set} {"" {} ", fluid editing off" {set ::fluid_editing 0}} {
        foreach {k w what x y mx my dx dy} {
            1 {0 -30 200 -30} "V1's terminal" 0 -30 100 -30 0 -40
            2 {0 -30 200 -30} "R1's terminal" 200 -30 100 -30 0 -40
            3 {0 -30 200 -30} "V1's terminal" 0 -30 100 -30 40 -40
            4 {0 30 0 100}    "V1's lower terminal" 0 30 0 60 -40 0
            5 {0 30 0 100}    "the corner" 0 100 0 60 -40 0
            6 {400 0 500 0}   "the T on the bus" 400 0 450 0 0 40
            7 {400 0 500 0}   "R4's terminal" 500 0 450 0 0 -40
        } {
            start ; eval $set ; set mid [go $w $mx $my $dx $dy]
            start ; eval $set ; set end [go $w $x $y $dx $dy]
            check "E$k$tag the wire selected and dragged $dx,$dy from $what: no pin comes off its net, and the sheet is the one the drag from the wire's middle gives" \
                [list [lindex $end 0] [expr {$end eq $mid}] [expr {[lindex $end 1] ne $SHEET0}] [lindex $end 2]] [list $NETS 1 1 1]
        }
    }
    start ; click 0 -30 ; click 0 -30 ; click 0 -30
    set s [xschem selection] ; drag 0 -30 0 -70
    check "E8 three clicks on the terminal come to the wire (issue 2420), and the drag from there keeps the nets" [list [lindex $s 0 0] [nets] [expr {[sheet] ne $SHEET0}]] [list wire $NETS 1]
    start 0 ; set ::enable_stretch 1 ; set a [go {0 -30 200 -30} 0 -30 0 -40]
    check "E9 the stock settings with `enable_stretch`: the nets are kept too" [list [lindex $a 0] [expr {[lindex $a 1] ne $SHEET0}]] [list $NETS 1]
    # nothing selected, no pin offered, the arrow inside the end's handle and its snap point beside the end
    start ; xhair 0 ; set ::en_pin_select 0 ; xschem set en_pin_select 0 ; view 1.5
    drag 6 -30 46 -70
    check "E10 nothing selected, the arrow beside the end: the nets are kept" [list [nets] [expr {[sheet] ne $SHEET0}]] [list $NETS 1]
}

group K {
    start ; pick {0 100 100 100} ; drag 100 100 60 100
    check "K1 a free end is grabbed and moved by itself, as before" [list [wire_at 0 100 60 100] [xschem get wires]] [list [wire_at 0 100 60 100] 6]
    check "K1b (the wire is there)" [expr {[wire_at 0 100 60 100] >= 0}] 1
    start ; pick {0 -30 200 -30} ; click 0 -30
    check "K2 a click there moves nothing and leaves the sheet unchanged" [list [sheet] [xschem get modified] [idle]] [list $SHEET0 0 1]
    start ; go {0 -30 200 -30} 0 -30 0 -40 ; xschem undo
    check "K3 one `u` gives the sheet back" [sheet] $SHEET0
    start ; pick {0 -30 200 -30} ; drag 0 -30 0 -70 4
    check "K4 Ctrl and a drag from there leaves the pins, as before: the way to take a wire off" [list [nets] [expr {[wire_at 0 -70 200 -70] >= 0}]] {R2.M+R3.P+R4.P 1}
}

group S {
    start 0 ; set SHEET1 [sheet] ; set SAID {}
    rename ciw_echo ciw_echo_2427 ; proc ciw_echo {line args} { if {[string match {*taken off*} $line]} { lappend ::SAID $line } ; return }
    start 0 ; set SAID {} ; go {0 -30 200 -30} 0 -30 40 -40
    check "S1 the stock settings: the end comes off its pin as before, and one sentence says it" \
        [list [nets] $SAID] {R2.M+R3.P+R4.P {{the end of the wire was taken off what it was joined to at 0,-30. Undo brings it back}}}
    xschem undo
    check "S1b and it does" [list [sheet] [nets]] [list $SHEET1 $NETS]
    start 0 ; set ::orthogonal_wiring 1 ; set SAID {} ; go {0 -30 200 -30} 0 -30 0 -40
    check "S1c with orthogonal wiring a leg of the wire can stay on the pin: then nothing is said, else the sentence" \
        [expr {([nets] eq $NETS) == ($SAID eq {})}] 1
    start 0 ; set SAID {} ; go {400 0 500 0} 400 0 0 40
    check "S2 an end that slides along the bus it stands on: the nets are kept and nothing is said" [list [nets] $SAID] [list $NETS {}]
    start 0 ; set SAID {} ; pick {0 100 100 100} ; drag 100 100 60 100
    check "S3 a free end: nothing is said" [list [expr {[wire_at 0 100 60 100] >= 0}] $SAID] {1 {}}
    start 0 ; set SAID {} ; pick {0 -30 200 -30} ; click 0 -30
    check "S4 a click: nothing is said and nothing moved" [list [sheet] $SAID] [list $SHEET1 {}]
    start ; set SAID {} ; go {0 -30 200 -30} 0 -30 0 -40
    check "S5 the Cadence-style settings: nothing to say" $SAID {}
    rename ciw_echo {} ; rename ciw_echo_2427 ciw_echo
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
        foreach {k w x y dx dy} {1 {0 -30 200 -30} 0 -30 0 -40  2 {0 30 0 100} 0 100 -40 0  3 {400 0 500 0} 400 0 0 40} {
            start ; xschem log_action {# start} ; set at [file size [logfile]]
            click [expr {($x+[lindex $w 0]+[lindex $w 2]-$x)/2}] [expr {([lindex $w 1]+[lindex $w 3])/2}]
            drag $x $y [expr {$x+$dx}] [expr {$y+$dy}] ; set s [sheet]
            xschem log_action {# end}
            set lines [loggained $at]
            start
            set lf [file join $scratch replay2427.log] ; wfile $lf [join $lines \n]\n
            set rc [catch {replay_action_log $lf}]
            check "L$k the wire clicked, the drag from its joined end at $x,$y: the log has the move, and given again it ends with the same sheet" \
                [list $rc [expr {[lsearch $lines "xschem move_objects $dx $dy*"] >= 0}] [expr {[sheet] eq $s}] [expr {$s ne $SHEET0}]] {0 1 1 1}
        }
    }
}

catch {xschem abort_operation} ; xschem set readonly 0 ; xschem set_modify 0 ; xschem clear force
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else { puts "RESULT: $fail FAILED ($npass passed)" }
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
