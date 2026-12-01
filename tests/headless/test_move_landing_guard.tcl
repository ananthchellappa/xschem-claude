# A landing is excused only when the move joined nothing but what the user's own move joined
# (fluid_joins_are_users() in src/move.c, asked by fluid_check_device_merge() at the END verdict).
#
# Issue 1819 accepts a move that lands a floating pin on the net of its device's other pin: the two
# pins of that device are not counted as a merge. That count was the only thing that refused the
# move when, in the same drag, a leg laid by the router ran over a pin of ANOTHER net: no single
# device has a pin on each of the two nets, so nothing else counts it. The move was accepted and the
# other net was merged in silence. The landing is now excused only when every net at the END holds
# pins of one START net, or pins that the user's own move put together.
#
# Every row makes the same move twice, with the check on and with it off. With the check off a move
# is never refused, so that run says what the move would make: a refused row must really have merged
# the other net (it is not refused for nothing), and an accepted row must end on that very sheet.
#
# Bands:
#   H  refused, the sheet as it was: the router's leg over a pin of a net with two devices on it,
#      over a floating pin of another device, and the floating pin's own loose wire laid over one
#   C  accepted as before: the plain landing; the same sheets without the landing (the router finds
#      a clean route, the other net keeps its pins); copper of the user's own move on a pin that the
#      netlister leaves out (an instance with spice_ignore=true has no net to join)
#
#   tests/headless/run_suites.sh --nogui test_move_landing_guard

source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
    flush stdout
}
set ::abortnames {}
proc group {name script} {
    if {[catch {uplevel 1 $script} e]} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        lappend ::abortnames $name
        incr ::fail
    }
}

set no_recent_files 1
set ::update_recent_files 0
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch landguard]
set tmp [file join $scratch tmp]
file mkdir $tmp
set ::env(TMPDIR) $tmp
# a trace the launching shell asked for: this suite wants none
catch { xschem fluid_trace stop }

set defs [file join $scratch library.defs]
set ch [open $defs w]
puts $ch "DEFINE devices [file join $repo xschem_libs_newsym devices]"
close $ch
set ::XSCHEM_LIBRARY_DEFS $defs
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}

set ::ciw {}
proc ciw_echo {line {tag {}}} { lappend ::ciw $line }
if {[llength [info commands winfo]] > 0} { proc tk_messageBox {args} { return ok } }

proc fresh {} {
    set ::ciw {}
    xschem clear force
    foreach {v val} {cadence_compat 1 fluid_editing 1 orthogonal_wiring 1 autotrim_wires 1
        enable_stretch 1 unselect_partial_sel_wires 0 cadsnap 10 fluid_enforce_invariants 1
        label_ride 1 wire_exit_stub 1 autosave_backup 0} { uplevel #0 [list set $v $val] }
}
proc segs {} {
    set s {}
    set nw [xschem get wires]
    for {set i 0} {$i < $nw} {incr i} {
        set w {}
        foreach v [lrange [xschem wire_coord $i] 0 3] { lappend w [expr {int(round($v))}] }
        lappend s $w
    }
    return [lsort $s]
}
proc sheet {} {
    set r [segs]
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} { lappend r [lrange [xschem instance_coord $i] 2 5] }
    return $r
}
proc wire_at {x1 y1 x2 y2} {
    set nw [xschem get wires]
    for {set i 0} {$i < $nw} {incr i} {
        set w {}
        foreach v [lrange [xschem wire_coord $i] 0 3] { lappend w [expr {int(round($v))}] }
        if {$w eq [list $x1 $y1 $x2 $y2]} { return $i }
    }
    error "no wire $x1 $y1 $x2 $y2 in [segs]"
}
# the nets of the pins of some instances, in pin order; automatic names are said as ~1, ~2 ... in the
# order they come, with one numbering for the whole list, so two pins on one unnamed net read alike
proc nets {args} {
    xschem resolved_net 0
    set r {}
    foreach inst $args {
        set one {}
        foreach {p n} [lrange [xschem instance_nodemap $inst] 1 end] {
            if {[regexp {^#net[0-9]+$} $n]} {
                if {![info exists as($n)]} { set as($n) ~[expr {[array size as] + 1}] }
                set n $as($n)
            }
            lappend one $n
        }
        lappend r $one
    }
    return $r
}
proc sel_i {args} { xschem unselect_all; foreach n $args { xschem select instance $n } }
proc sel_w {args} { xschem unselect_all; foreach w $args { xschem select wire [wire_at {*}$w] } }
proc w {args} { foreach s $args { xschem wire {*}$s }; xschem unselect_all }
proc inst {sym x y rot flip name args} { xschem instance $sym $x $y $rot $flip "name=$name $args" }
proc cap {x y {rot 0} {flip 0} {name C1}} { inst devices/capa $x $y $rot $flip $name m=1 value=1p }
proc res {x y {rot 0} {flip 0} {name R1}} { inst devices/res $x $y $rot $flip $name m=1 value=1k }
proc lab {x y net name} { inst devices/lab_pin $x $y 0 0 $name lab=$net }

# one move with the check on and with it off:
# {moved, merges counted, nets after} of the run with the check, then of the run without it
proc both {build pick insts args} {
    set r {}
    foreach e {1 0} {
        uplevel #0 $build
        set ::fluid_enforce_invariants $e
        uplevel #0 $pick
        set before [sheet]
        set ::fluid_last_move_dev_merges none
        xschem move_objects {*}$args stretch kissing
        lappend r [list [expr {[sheet] ne $before}] $::fluid_last_move_dev_merges [nets {*}$insts] [sheet]]
    }
    set ::fluid_enforce_invariants 1
    return $r
}
# refused: nothing moved and the nets are as they were; without the check the move is made, the
# merge is counted all the same, and the nets are `made`
proc refused {name build pick insts was made args} {
    set r [both $build $pick $insts {*}$args]
    lassign [lindex $r 0] m1 d1 n1
    lassign [lindex $r 1] m0 d0 n0
    check $name [list $m1 $d1 $n1 $m0 $d0 $n0] [list 0 1 $was 1 1 $made]
}
# accepted: moved, no merge counted, the nets are `made`, and the sheet is that of the run without the check
proc accepted {name build pick insts made args} {
    set r [both $build $pick $insts {*}$args]
    lassign [lindex $r 0] m1 d1 n1 s1
    lassign [lindex $r 1] m0 d0 n0 s0
    check $name [list $m1 $d1 $n1 [expr {$s1 eq $s0}] $d0] [list 1 0 $made 1 0]
}

# ------------------------------------------------------------------------- fixtures
# a capacitor, its top plate wired round to a gnd rail below it, its bottom plate floating: moved
# down by 70, the bottom plate lands on the rail and the router lays a leg at y=40 for the top plate
proc b_cap {} {
    fresh
    cap 0 0
    lab -100 100 gnd l1
    w {-100 100 200 100} {-100 -30 0 -30} {-100 -30 -100 100}
}
# the same with the rail stopping short of the capacitor: no landing
proc b_short {} {
    fresh
    cap 0 0
    lab -100 100 gnd l1
    w {-100 100 -20 100} {-100 -30 0 -30} {-100 -30 -100 100}
}
# another device's floating plate at (-50,40), where that leg will run; its other plate is on VB
proc one_pin {} {
    cap -50 10 0 0 C2
    lab -50 -20 VB l2
}
# a net of two devices with its pins at (-50,40): C2's plate and R3's pin; the other ends on VB and X2
proc two_pins {} {
    one_pin
    res -80 40 1 0 R3
    lab -110 40 X2 l3
}

# ============================================================================= F
group F {
    b_cap; two_pins
    check "F1 the fixture: C1's bottom plate is alone on its net, and C2 and R3 share an unnamed one" \
        [nets C1 C2 R3] {{gnd ~1} {VB ~2} {~2 X2}}
    check "F2 the pin they share is where the leg for C1's top plate will run" \
        [list [lrange [xschem instance_pin_coord C2 name m] 1 2] [lrange [xschem instance_pin_coord R3 name P] 1 2]] \
        {{-50 40} {-50 40}}
}

# ============================================================================= H
group H {
    refused "H1 a landing beside a leg over the pin of a net with two devices on it: refused, sheet as it was" \
        {b_cap; two_pins} {sel_i C1} {C1 C2 R3} \
        {{gnd ~1} {VB ~2} {~2 X2}} {{gnd gnd} {VB gnd} {gnd X2}} 0 70
    refused "H2 a landing beside a leg over another device's floating pin: refused" \
        {b_cap; one_pin} {sel_i C1} {C1 C2} \
        {{gnd ~1} {VB ~2}} {{gnd gnd} {VB gnd}} 0 70
    refused "H3 the floating plate's own loose wire, laid again over another device's floating pin: refused" \
        {b_cap; w {0 30 60 30}; cap 90 60 1 0 C2; lab 120 60 VB l2} {sel_i C1} {C1 C2} \
        {{gnd ~1} {VB ~2}} {{gnd gnd} {VB gnd}} 0 70
}

# ============================================================================= C
group C {
    accepted "C1 the plain landing is accepted as before" \
        {b_cap} {sel_i C1} {C1} {{gnd gnd}} 0 70
    accepted "C2 without the landing the router goes round the two devices' pin, and their net keeps it" \
        {b_short; two_pins} {sel_i C1} {C1 C2 R3} {{gnd ~1} {VB ~2} {~2 X2}} 0 70
    accepted "C3 the same with the one floating pin" \
        {b_short; one_pin} {sel_i C1} {C1 C2} {{gnd ~1} {VB ~2}} 0 70
    accepted "C4 a rail dragged onto the plate and onto a pin of an instance the netlister leaves out: accepted" \
        {b_cap; xschem instance devices/res 100 60 0 0 "name=R7 m=1 value=1k spice_ignore=true"} \
        {sel_w {-100 100 200 100}} {C1} {{gnd gnd}} 0 -70
    accepted "C5 a landing whose other pin lands on a pin of such an instance: accepted" \
        {b_cap; xschem instance devices/res 0 10 0 0 "name=R7 m=1 value=1k spice_ignore=true"} \
        {sel_i C1} {C1} {{gnd gnd}} 0 70
    accepted "C6 the landing with other devices' floating pins away from every leg: accepted" \
        {b_cap; cap 400 0 0 0 C2; res 500 0 0 0 R3} {sel_i C1} {C1 C2 R3} {{gnd gnd} {~1 ~2} {~3 ~4}} 0 70
}

check "EVERY band above this one RAN TO ITS END (names of any abandoned band)" $::abortnames {}
puts "npass=$npass fail=$fail"
if {$fail == 0} { puts "OVERALL: ok ($npass checks)" } else { puts "OVERALL: FAIL ($fail of [expr {$npass + $fail}])" }
puts [expr {$fail == 0 ? "RESULT: ALL PASS" : "RESULT: $fail FAILED"}]
flush stdout
exit [expr {$fail != 0}]
