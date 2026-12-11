# tests/headless/test_ravg_negative_window_2164.tcl -- issue 2164: a running
# average with a negative window is refused as `del()` refuses a negative
# delay, and its walk is bounded.
#
# The user's card
# (`a-running-average-with-a-negative-window-gives-a-figure-that-is-no-average-with-no-word`,
# answered `refuse`).  What was measured: `v(lp) -2e-4 ravg()` gave the
# running integral divided by the window (-16.19 where the average is 0.996),
# with no word, and read one element past an array on the way.
#
# Issue    doc/claude/issues/2164-*.md
# Code     src/save.c plot_raw_custom_data(), the arm `RAVG`
# Fixture  two results files made here: one transient of nine points and one
#          of twenty, 1 ns apart; `a` is the square of the point's number,
#          `neg` is -1 ns at every point, `mix` is 2.5 ns and turns to -1 ns
#          at point 5
#
# Bands (both arms)
#   RN1  the fixture
#   RN2  a window above 0: every point is the figure a second computation
#        gives (the trapezoid of the points inside the window, divided by the
#        window), before and after
#   RN3  a negative window, a number or a signal: a new vector is 0 at every
#        point; a vector that was there is left as it was
#   RN4  the Calculator's Eval: 0 and no message, as for `del()`
#   RN5  a window of 0 is left as it was (not a number at every point); the
#        viewer's check passes the text as before (no sentence was chosen)
#   RN6  a window that turns negative part way: the points before stand, the
#        rest are left (the limit `del()` has)
#   RN7  after a refusal, a running average on a longer file is right
#
# The read past the array is a memory property: row DN11 of
# test_del_negative_arg.tcl runs its child (del_negative_arg_child.tcl, mode
# `mem`, which now holds a negative ravg()) under valgrind.
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_ravg_negative_window_2164
#   tests/headless/run_suites.sh test_ravg_negative_window_2164

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
set scratch [test_scratch ravg_negative_window_2164]

proc fld {d k} {
    if {[string match ERR:* $d]} { return $d }
    if {[catch {dict get $d $k} v]} { return "NOKEY:$k" }
    return $v
}
## a results file of `np` points: time, v(a), v(neg), v(mix)
proc rn_mkraw {path np} {
    set fh [open $path wb]
    puts -nonewline $fh "Title: issue 2164\nDate: none\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: 4\nNo. Points: $np\nVariables:\n\t0\ttime\ttime\n\t1\tv(a)\tvoltage\n\t2\tv(neg)\tvoltage\n\t3\tv(mix)\tvoltage\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        puts -nonewline $fh [binary format q4 [list [expr {$i * 1e-9}] [expr {double($i * $i)}] -1e-9 [expr {$i < 5 ? 2.5e-9 : -1e-9}]]]
    }
    close $fh
}
## the second computation: the running trapezoid, and for each point the
## integral over the points inside the window divided by the window
proc rn_ref {np w} {
    set I {} ; set acc 0.0 ; set out {} ; set q 0
    for {set p 0} {$p < $np} {incr p} {
        if {$p > 0} { set acc [expr {$acc + 1e-9 * ($p * $p + ($p - 1) * ($p - 1)) * 0.5}] }
        lappend I $acc
        while {$q < $np - 1 && ($p - $q) * 1e-9 > $w} { incr q }
        lappend out [expr {($acc - [lindex $I $q]) / $w}]
    }
    return $out
}
proc rn_col {name np} {
    set out {}
    for {set i 0} {$i < $np} {incr i} { lappend out [pcall xschem raw value $name $i] }
    return $out
}
## the points where two columns differ by more than a millionth
proc rn_diff {got want} {
    set bad {}
    set i -1
    foreach g $got w $want {
        incr i
        if {![string is double -strict $g] || abs($g - $w) > 1e-6 * (abs($w) + 1e-12)} { lappend bad "$i: `$g` for $w" }
    }
    return $bad
}

set f9 [file join $scratch nine.raw]
set f20 [file join $scratch twenty.raw]
rn_mkraw $f9 9
rn_mkraw $f20 20

group RN1 {
    catch {xschem raw clear}
    check "RN1 fixture: a transient of nine points, 1 ns apart, with `a` the square of the point's number, is the database that is current" \
        [list [pcall xschem raw read $f9 tran] [pcall xschem raw points] [pcall xschem raw value v(a) 3]] {1 9 9}
}

group RN2 {
    set got {}
    foreach w {2.5e-9 4.2e-9 0.4e-9 1} {
        set nm "pos[llength $got]"
        set made [pcall xschem raw add $nm "v(a) $w ravg()"]
        lappend got [list $made [rn_diff [rn_col $nm 9] [rn_ref 9 $w]]]
    }
    check "RN2 A WINDOW ABOVE 0, `v(a) 2.5e-9 ravg()`, and windows of 4.2 ns, 0.4 ns and 1 s: every point is the figure of a second computation (the trapezoid of the points inside the window, divided by the window), as before" \
        $got {{1 {}} {1 {}} {1 {}} {1 {}}}
}

group RN3 {
    set got {}
    foreach w {-2.5e-9 -1 -1e-15 v(neg)} {
        set nm "neg[llength $got]"
        set made [pcall xschem raw add $nm "v(a) $w ravg()"]
        lappend got [list $made [rn_col $nm 9]]
    }
    set z {0 0 0 0 0 0 0 0 0}
    check "RN3 A NEGATIVE WINDOW, `v(a) -2.5e-9 ravg()`, `-1`, `-1e-15` and a signal that is negative at every point: the new vector is 0 at every point (it was the running integral divided by the window)" \
        $got [list [list 1 $z] [list 1 $z] [list 1 $z] [list 1 $z]]
    set before [rn_col pos0 9]
    set again [pcall xschem raw add pos0 {v(a) -2.5e-9 ravg()}]
    check "RN3 ...evaluated into a vector that was there: the vector is left as it was" \
        [list $again [expr {[rn_col pos0 9] eq $before ? {same} : [rn_col pos0 9]}]] {0 same}
}

group RN4 {
    set d [pcall calc::eval_rpn {v(a) -2.5e-9 ravg()} 0 0]
    set e [pcall calc::eval_rpn {v(a) -2.5e-9 del()} 0 0]
    check "RN4 the Calculator's Eval of `v(a) -2.5e-9 ravg()`: it answers 0 and says nothing, as it does for `v(a) -2.5e-9 del()` (it answered the integral divided by the window)" \
        [list [fld $d ok] [fld $d value] [fld $d msg] [fld $e ok] [fld $e value] [fld $e msg]] {1 0 {} 1 0 {}}
    set d [pcall calc::eval_rpn {v(a) 2.5e-9 ravg()} 0 0]
    check "RN4 ...and `v(a) 2.5e-9 ravg()` answers the average of the last 2.5 ns at the last point, as before" \
        [list [fld $d ok] [rn_diff [list [fld $d value]] [list [lindex [rn_ref 9 2.5e-9] end]]]] {1 {}}
}

group RN5 {
    pcall xschem raw add zero {v(a) 0 ravg()}
    set bad {}
    foreach v [rn_col zero 9] { if {![string match *nan* $v]} { lappend bad $v } }
    check "RN5 a window of 0 is left as it was: not a number at every point (not decided by this issue)" $bad {}
    set names [split [string trim [xschem raw list]] "\n"]
    check "RN5 the viewer's check passes a text with a negative window, as before: no sentence was chosen for it" \
        [pcall wviewer::validate_rpn {v(a) -2.5e-9 ravg()} $names] {}
}

group RN6 {
    set made [pcall xschem raw add part {v(a) v(mix) ravg()}]
    set col [rn_col part 9]
    check "RN6 a window that is a signal and turns negative at point 5: the points before it hold the average over 2.5 ns, the rest are left at 0 (the limit `del()` has for a delay that is no number)" \
        [list $made [rn_diff [lrange $col 0 4] [lrange [rn_ref 9 2.5e-9] 0 4]] [lrange $col 5 end]] {1 {} {0 0 0 0}}
}

group RN7 {
    pcall xschem raw add last {v(a) -1 ravg()}
    catch {xschem raw clear}
    set rd [pcall xschem raw read $f20 tran]
    set made [pcall xschem raw add big {v(a) 2.5e-9 ravg()}]
    check "RN7 after a refusal, a file of twenty points is read and `v(a) 2.5e-9 ravg()` is right at every point" \
        [list $rd $made [rn_diff [rn_col big 20] [rn_ref 20 2.5e-9]]] {1 1 {}}
    catch {xschem raw clear}
}

rw_bgcheck
catch {test_scratch_drop $scratch}
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
