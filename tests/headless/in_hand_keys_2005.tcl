# in_hand_keys_2005.tcl -- the keys and the mouse of the user's form, shared by the suites of
# issues 2005, 2006 and 2007 (test_paste_in_hand_writes_nothing_2005.tcl,
# test_text_placed_alone_2006.tcl, test_u_steps_a_wire_run_2007.tcl). Sourced after scratch.tcl
# and way_down_fixture_1956.tcl (the bench tb: V1, RD, R1, x1 and their labels; three wires).
# Not a suite of its own.

# the settings of the user's form that these gestures read (src/cadence_style_rc)
proc user_settings {} {
    foreach v {cadence_compat fluid_editing orthogonal_wiring autotrim_wires
               fluid_enforce_invariants autosave_backup intuitive_interface persistent_command} { set ::$v 1 }
    set ::enable_stretch 0
    set ::infix_interface 0
}
proc start {} { fresh ; user_settings ; xschem zoom_full ; update idletasks }
proc scr {x y} {
    set xo [xschem get xorigin]; set yo [xschem get yorigin]; set zm [xschem get zoom]
    list [expr {int(round(($x+$xo)/$zm))}] [expr {int(round(($y+$yo)/$zm))}]
}
set LAST {400 300}
proc key {k {st 0}} { lassign $::LAST mx my ; xschem callback .drw 2 $mx $my $k 0 0 $st ; update idletasks }
proc press {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 6 $sx $sy 0 0 0 0 ; xschem callback .drw 4 $sx $sy 0 1 0 0 }
proc release {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 5 $sx $sy 0 1 0 256 ; update idletasks }
# the pointer moved with no button held: what is in hand follows it
proc hover {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy] ; xschem callback .drw 6 $sx $sy 0 0 0 0 }
proc clickat {x y} { press $x $y ; release $x $y }
proc ukey {} { key 117 }
proc Ukey {} { key 85 1 }
proc esc {} { key 65307 }
# the WHOLE selection: a device by its name, anything else by its kind and name
proc selnames {} {
    set o {}
    foreach e [xschem objects -selected] {
        set t [dict get $e type] ; set n [dict get $e name]
        lappend o [expr {$t eq {instance} ? $n : "$t:$n"}]
    }
    return [lsort $o]
}
# what a designer sees: devices, wires, texts, the `*`
proc seen {} { list [xschem get instances] [xschem get wires] [xschem get texts] [xschem get modified] }
# an edit of the user's: one wire far from everything
proc edit {} { xschem wire 2000 2000 2100 2000 }
# RD clicked, Ctrl-c, Ctrl-v: its copy hangs on the pointer
proc copy_paste {} { clickat 350 0 ; key 99 4 ; key 118 4 ; hover 380 60 }
proc bit {b} { expr {([xschem get ui_state] & $b) != 0} }
# where a device stands
proc where {nm} { lrange [xschem instance_coord [idx $nm]] 2 3 }
