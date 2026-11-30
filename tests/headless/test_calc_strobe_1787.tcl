# tests/headless/test_calc_strobe_1787.tcl -- sampling at a steady phase (issue
# 1787): the verbs `strobe`, `strobe_pp`, `strobe_mean`, `winavg`, `around`.
#
# The request (a designer's hand-off, 2026-11-28): a chopped circuit repeats
# every clock period, and reading it needed the value of a node at the same
# phase of every period, the average over each period in turn, and the wave
# close around one clock edge.  None of the three could be written in the
# Calculator, so they were done with a script outside ASE-L, whose averages
# (value times step) came out 2 to 4 % off the simulator's on a node that
# spikes at every edge.
#
# Spec     doc/claude/specs/calculator.md section 7.2 (the rows), R428-R432
# Code     src/calculator.tcl: the block headed "SAMPLING AT A STEADY PHASE"
# Fixture  tests/headless/data/calc_fixture.raw (see the header of
#          test_calc_event_verbs_1760.tcl for what its deck gives: v(ramp) is
#          1 V/ms over 10 ms on a 0.1 ms grid, v(sq) a pulse whose 50 %
#          crossings are at 1.0 / 5.0 / 9.0 ms rising and 2.2 / 6.2 ms falling).
#          Two more files are written here: a transient whose steps are NOT
#          even, with one time point written twice and a spike that sits
#          between the points of any round grid; and a DC sweep that runs
#          DOWNWARD.  Every expected number is derived by hand from those.
#
# EVERY NUMBER ROW SAYS WHAT WOULD MAKE IT WRONG, in its own title: a strobe
# that read the nearest sample (row STB2), a window average that summed value
# times step (STB5), a count that closed on the sweep's end instead of
# snapping to it (STC3), a downward sweep read in ascending order where the
# file holds one X twice (band STH).
#
# REGISTERED IN `hcases`.  Nothing here needs a display.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_calc_strobe_1787

source [file join [file dirname [info script]] scratch.tcl]
set scratch [test_scratch calcstrobe1787]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc pcall {args} {
    if {[catch {uplevel 1 $args} r]} { return "ERR:[pcall_listable $r]" }
    return $r
}
proc pcall_listable {s} {
    if {![catch {llength $s}]} { return $s }
    set m [string map [list \{ ( \} ) \" '] $s]
    if {![catch {llength $m}]} { return $m }
    return [regsub -all {[^A-Za-z0-9 ._:,/()=+*<>?!-]} $s ?]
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
proc ::bgerror {msg} { puts "BGERROR: $msg : FAIL"; incr ::fail }

proc fld {d k} {
    if {[string match ERR:* $d]} { return $d }
    if {[catch {dict get $d $k} v]} { return "NOKEY:$k" }
    return $v
}
# `ok` when a and b agree to a part in 1e9 (1e-12 absolute against zero), else
# a word that shows both
proc close9 {a b} {
    if {![string is double -strict $a] || ![string is double -strict $b]} { return "NAN:$a/$b" }
    set tol [expr {$b == 0 ? 1e-12 : abs($b) * 1e-9}]
    return [expr {abs($a - $b) <= $tol ? {ok} : "FAR:$a/$b"}]
}
# the same over two lists, one word: `ok`, or the first place they part
proc closel {as bs} {
    if {[llength $as] != [llength $bs]} { return "LEN:[llength $as]/[llength $bs]" }
    set i 0
    foreach a $as b $bs {
        set c [close9 $a $b]
        if {$c ne {ok}} { return "AT$i:$c" }
        incr i
    }
    return ok
}
# 1 when every two neighbours of a list of X values are more than 0.04 ms apart
# (the committed grid's step is 0.1 ms), 0 when two are closer, a word otherwise
proc st_mingap {xs} {
    if {[llength $xs] < 2} { return "SHORT:[llength $xs]" }
    for {set i 1} {$i < [llength $xs]} {incr i} {
        set d [expr {[lindex $xs $i] - [lindex $xs [expr {$i - 1}]]}]
        if {$d < 0.04e-3} { return 0 }
    }
    return 1
}
# 1 when a and b differ by more than a part in 1e6: the distinctness leg
proc apart {a b} {
    if {![string is double -strict $a] || ![string is double -strict $b]} { return 0 }
    return [expr {abs($a - $b) > 1e-6 * (abs($a) > abs($b) ? abs($a) : abs($b))}]
}

set fixture {}
foreach cand [list tests/headless/data/calc_fixture.raw \
                   [file join [file dirname [info script]] data calc_fixture.raw]] {
    if {$fixture eq {} && [file exists $cand]} { set fixture [file normalize $cand] }
}
# One text through the pure evaluator, on a file (the committed one unless given)
proc ev {text {file {}}} {
    if {$file eq {}} { set file $::fixture }
    return [pcall calc::eval_text $text $file {}]
}
# ...its number, or a word that carries the refusal
proc val {text {file {}}} {
    set d [ev $text $file]
    if {[fld $d ok] ne {1}} { return "REFUSED:[fld $d msg]" }
    return [fld $d value]
}
proc msg {text {file {}}} { return [fld [ev $text $file] msg] }
proc ev_load {type {file {}}} {
    if {$file eq {}} { set file $::fixture }
    catch {xschem raw clear}
    if {[catch {xschem raw read $file $type} r]} { return "ERR:$r" }
    return $r
}
proc ev_info {} { return [pcall xschem raw info] }
proc ev_leaked {} {
    set out {}
    if {[catch {xschem raw list} l]} { return {} }
    foreach n $l { if {[string match __calc_tmp* $n]} { lappend out $n } }
    return $out
}
# A raw file of real columns.  `$plot` is ngspice's plot name, `$names` the
# columns (the sweep first) and `$rows` one list of numbers per point.
proc st_raw {path plot names rows} {
    set f [open $path w]
    fconfigure $f -translation binary
    set h "Title: strobe verbs fixture\nDate: Mon Nov 30 00:00:00  2026\nPlotname: $plot\nFlags: real\nNo. Variables: [llength $names]\nNo. Points: [llength $rows]\nVariables:\n"
    set i 0
    foreach nm $names {
        append h "\t$i\t$nm\t[expr {$i == 0 && $nm eq {time} ? {time} : {voltage}}]\n"
        incr i
    }
    append h "Binary:\n"
    puts -nonewline $f $h
    foreach r $rows {
        foreach v $r {
            if {$v eq {nan}} {
                puts -nonewline $f "\x00\x00\x00\x00\x00\x00\xf8\x7f"
            } else {
                puts -nonewline $f [binary format q $v]
            }
        }
    }
    close $f
}
# THE UNEVEN TRANSIENT, 0 to 8 s.  The time 1 is written TWICE (a breakpoint:
# v(w) steps from 2 to 5 there).  v(w) is a broken line through the points
# below.  v(s) is zero except for one sample of 1 at t = 2.05, a spike 0.35
# wide on its left and 0.45 on its right that no sample of a 0.5 grid touches.
set UT {0 0.3 1 1 1.7 2.05 2.5 3.1 4 4.4 5 5.6 6 7 7.5 8}
set UW {0 0.6 2 5 3.6 2.9 2 3.2 5 4.2 3 1.8 1 3 4 5}
set US {0 0 0 0 0 1 0 0 0 0 0 0 0 0 0 0}
set uneven [file join $scratch st_uneven.raw]
set rows {}
foreach t $UT w $UW s $US { lappend rows [list $t $w $s] }
st_raw $uneven {Transient Analysis} {time v(w) v(s)} $rows
# A DC sweep that runs DOWNWARD, 5 to 0 in steps of 0.5: v(a) = 2x.
set dcraw [file join $scratch st_dc.raw]
set rows {}
for {set i 0} {$i < 11} {incr i} {
    set x [expr {5.0 - 0.5 * $i}]
    lappend rows [list $x [expr {2.0 * $x}]]
}
st_raw $dcraw {DC transfer characteristic} {v-sweep v(a)} $rows

# A DC sweep that runs DOWNWARD and holds three X values twice (5 4 4 3 2 2 1
# 0 0): at each of them `value` reads the file's FIRST sample (8, 4, 0), which
# in ascending order is the second of the pair.
set DX {5 4 4 3 2 2 1 0 0}
set DY {10 8 80 6 4 40 2 0 -5}
set dcdbl [file join $scratch st_dcdbl.raw]
set rows {}
foreach x $DX y $DY { lappend rows [list $x $y] }
st_raw $dcdbl {DC transfer characteristic} {v-sweep v(a)} $rows
# ...and one whose numbers are not round in binary, so that the ORDER an
# interpolation or a sum is done in shows in its last digit.
set RX {5 4.1 4.1 3.3 2.2 2.2 1.7 0.3 0}
set RY {10.1 8.3 80.7 6.9 4.3 40.1 2.7 0.9 -5.3}
set dcrough [file join $scratch st_dcrough.raw]
set rows {}
foreach x $RX y $RY { lappend rows [list $x $y] }
st_raw $dcrough {DC transfer characteristic} {v-sweep v(a)} $rows
# A transient whose time turns back on itself, and two that hold a value that
# is not a number: one in the wave, one in the time column.
set folded [file join $scratch st_fold.raw]
st_raw $folded {Transient Analysis} {time v(w)} {{0 0} {1 10} {2 20} {1.5 15} {3 30} {4 40}}
set wnan [file join $scratch st_wnan.raw]
st_raw $wnan {Transient Analysis} {time v(w)} {{0 0} {1 10} {2 nan} {3 30} {4 40}}
set xnan [file join $scratch st_xnan.raw]
st_raw $xnan {Transient Analysis} {time v(w)} {{0 0} {1 10} {nan 20} {3 30} {4 40}}
# A transient whose last two samples are closer together than the rounding
# hair (a billionth of the sweep's span): 4 and 4.0000000012.
set close [file join $scratch st_close.raw]
st_raw $close {Transient Analysis} {time v(w)} {{0 0} {1 1} {2 2} {3 3} {4 4} {4.0000000012 9}}
# Two short transients with a step on the FIRST and on the LAST time point.
set stepa [file join $scratch st_stepa.raw]
st_raw $stepa {Transient Analysis} {time v(w)} {{0 1} {0 4} {0.3 2} {1 3}}
set stepb [file join $scratch st_stepb.raw]
st_raw $stepb {Transient Analysis} {time v(w)} {{0 0} {1 5} {2 7} {2 9}}

set FIVE {strobe strobe_pp strobe_mean winavg around}
set WAVES {strobe winavg around}

# =============================================================================
# ST0 -- the fixtures, and the five verbs are really there
# =============================================================================
group ST0 {
    check {ST0 fixture: the committed raw was located and the registry starts empty} \
        [list [expr {$::fixture ne {}}] [ev_info]] {1 {}}
    set rows {} ; set verbs {} ; set sigs {} ; set surf {}
    foreach v $FIVE {
        lappend rows [lrange [pcall calc::fn_row $v] 1 3]
        lappend verbs [pcall calc::meas_verb $v]
        lappend sigs [pcall info args ::calc::$v]
        lappend surf [pcall calc::arg_surface $v]
    }
    check {ST0 each of the five is a catalogue row in Special Functions, route T: strobe, winavg and around return a wave, strobe_pp and strobe_mean a scalar; each is a verb a call can be composed for} \
        [list $rows $verbs] \
        [list {{{Special Functions} T wave} {{Special Functions} T scalar} {{Special Functions} T scalar} {{Special Functions} T wave} {{Special Functions} T wave}} {1 1 1 1 1}]
    check {ST0 their formals, read from the interpreter: the wave first, then what the call carries; the three that answer a wave are reached through a surface wrapper with the same formals} \
        [list $sigs $surf [pcall info args ::calc::strobe_scalar] [pcall info args ::calc::winavg_scalar] [pcall info args ::calc::around_scalar]] \
        [list {{rpn t0 period n dataset} {rpn t0 period n dataset} {rpn t0 period n dataset} {rpn t0 dt n xaxis dataset} {rpn tedge span step xaxis dataset}} \
              {strobe_scalar strobe_pp strobe_mean winavg_scalar around_scalar} \
              {rpn t0 period n dataset} {rpn t0 dt n xaxis dataset} {rpn tedge span step xaxis dataset}]
    ev_load tran $uneven
    check {ST0 the uneven transient reads back as a transient of 16 points in one dataset} \
        [list [pcall xschem raw sim_type] [pcall xschem raw datasets] [llength [pcall xschem raw values time 0]]] \
        {tran 1 16}
    check {ST0 ...and its numbers are the lists above} \
        [list [closel [pcall xschem raw values time 0] $UT] [closel [pcall xschem raw values v(w) 0] $UW] \
              [closel [pcall xschem raw values v(s) 0] $US]] {ok ok ok}
    catch {xschem raw clear}
}

# =============================================================================
# STA -- the pure helpers: ordering, bisection, the sample grid, the windows
# =============================================================================
group STA {
    check {STA1 grid_order: an ascending series comes back as it is, a descending one turned round AND marked as turned (the last element), the two lists cut to their common length; a sweep that turns back answers the X it turned at, and an X that is no number answers nan} \
        [list [pcall calc::grid_order {0 1 2} {5 6 7}] [pcall calc::grid_order {2 1 0} {7 6 5}] \
              [pcall calc::grid_order {0 1 2 3} {5 6 7}] [pcall calc::grid_order {0 1 1 2} {5 6 8 7}] \
              [pcall calc::grid_order {0 2 1 3} {5 6 7 8}] [pcall calc::grid_order {0 x 2} {5 6 7}]] \
        [list {ok {0 1 2} {5 6 7} 0} {ok {0 1 2} {5 6 7} 1} {ok {0 1 2} {5 6 7} 0} {ok {0 1 1 2} {5 6 8 7} 0} \
              {fold 2.0} nan]
    set ups {}
    foreach x {-1 0 0.5 1 1.5 8 9} { lappend ups [pcall calc::grid_upper $UT $x] }
    check {STA1b grid_upper is the first sample ABOVE an X: on the time written twice it is past BOTH samples, on the last sample it is the length} \
        $ups {0 1 2 4 4 16 16}
    set lows {}
    foreach x {-1 0 0.5 1 1.5 8 9} { lappend lows [pcall calc::grid_lower $UT $x] }
    check {STA2 grid_lower is the first sample AT OR ABOVE an X: below the series 0, on a sample that sample, on the time written twice the FIRST of the two, past the end the length} \
        $lows {0 0 2 2 4 15 16}
    # the reference is calc::value_at, which walks the whole series
    set same {} ; set probes {0 0.15 0.3 1 1.0000001 1.7 2 2.05 2.3 4.2 7.9 8}
    foreach x $probes {
        lappend same [expr {[pcall calc::grid_value $UT $UW $x] eq [pcall calc::value_at $UT $UW $x]}]
    }
    check {STA3 grid_value is calc::value_at's answer, character for character, at a sample, between two, at both ends and on the time written twice (the first of the two samples, as value reads it); outside the series it answers nan and never an end value} \
        [list $same [pcall calc::grid_value $UT $UW 1] [pcall calc::grid_value $UT $UW 0.15] \
              [pcall calc::grid_value $UT $UW -0.1] [pcall calc::grid_value $UT $UW 8.1] \
              [pcall calc::grid_value {0 1 2} {5 nope 7} 0.5]] \
        [list [lrepeat [llength $probes] 1] {ok 2} {ok 0.3} nan nan nan]
    check {STA4 strobe_xs: N samples one period apart from the first, each a PRODUCT k*period; a blank count is every sample to the end of the sweep; a sample a rounding hair past the end IS the end; the first sample outside is named by its ordinal} \
        [list [pcall calc::strobe_xs 0.5 1.0 3 0.0 8.0] [pcall calc::strobe_xs 0.5 1.0 {} 0.0 8.0] \
              [pcall calc::strobe_xs 0.0 2.0 {} 0.0 7.999999999999] \
              [pcall calc::strobe_xs 0.5 1.0 9 0.0 8.0] [pcall calc::strobe_xs 9.0 1.0 {} 0.0 8.0] \
              [pcall calc::strobe_xs -1.0 1.0 2 0.0 8.0]] \
        [list {ok {0.5 1.5 2.5}} {ok {0.5 1.5 2.5 3.5 4.5 5.5 6.5 7.5}} \
              {ok {0.0 2.0 4.0 6.0 7.999999999999}} \
              {range 9 8.5} {range 1 9.0} {range 1 -1.0}]
    # 0.1 is not a binary fraction: ten of them summed are a hair short of 1,
    # ten times 0.1 is 1
    set sum 0.0
    for {set k 0} {$k < 10} {incr k} { set sum [expr {$sum + 0.1}] }
    check {STA4b each X is a PRODUCT k*period and not a running sum: the eleventh sample of a strobe from 0 every 0.1 is at 10*0.1, which is 1 exactly, where ten additions of 0.1 stop a hair short of it} \
        [list [expr {[lindex [pcall calc::strobe_xs 0.0 0.1 11 0.0 2.0] 1 10] == 10 * 0.1}] \
              [expr {$sum == 10 * 0.1}] [expr {10 * 0.1 == 1.0}]] {1 0 1}
    check {STA4c the rounding hair is for ONE sample: from the end of the sweep with a period far below the hair there is one sample, the end, and a second is outside (typed) or not there (blank); a period too small for X to tell two samples apart is named as that} \
        [list [pcall calc::strobe_xs 8.0 1e-12 {} 0.0 8.0] [lrange [pcall calc::strobe_xs 8.0 1e-12 5 0.0 8.0] 0 1] \
              [pcall calc::strobe_xs 1.0 1e-30 3 0.0 8.0] [pcall calc::strobe_xs 1.0 1e-30 {} 0.0 8.0]] \
        [list {ok 8.0} {range 2} {narrow 1.0} {narrow 1.0}]
    check {STA4d ...and the rule is about the END: samples a hair BEFORE the start are the start, as many as there are, and the ones after them are inside the sweep (a count of three from 5 ps before a 10 ms sweep, 5 ps apart: the start twice, then 5 ps); with no count that period comes to more than the most} \
        [list [pcall calc::strobe_xs -5e-12 5e-12 3 0.0 0.01] [pcall calc::strobe_xs -5e-12 5e-12 {} 0.0 0.01]] \
        [list {ok {0.0 0.0 5e-12}} manyall]
    set mx [pcall calc::grid_max]
    check {STA5 ...and past calc::grid_max it refuses with the count instead of building the list: a count typed over it (many), and a blank one that comes to more (manyall); a count of exactly the most is built} \
        [list [pcall calc::strobe_xs 0.0 1.0 [expr {$mx + 1}] 0.0 1e9] \
              [pcall calc::strobe_xs 0.0 1e-9 {} 0.0 8.0] \
              [llength [lindex [pcall calc::strobe_xs 0.0 1.0 $mx 0.0 1e9] 1]]] \
        [list [list many [expr {$mx + 1}]] manyall $mx]
    # the committed fixture's own case: a sweep that ends a rounding hair short
    # of 10 ms holds one sample more than the plain quotient says, because the
    # last one lands on the end
    check {STA5b a blank count that comes to more than the most answers manyall and NO count: one sample more than the most (the last one on the hair of a sweep that stops short of 10 ms), one window more, and a period of 1e-300; one fewer is built.  A typed count is shown as typed, and one past 1e15 as "more than 1e15"} \
        [list [pcall calc::strobe_xs 0.0 0.5e-6 {} 0.0 0.009999999999999995] \
              [pcall calc::winavg_edges 0.0 [expr {0.01 / ($mx + 1)}] {} 0.0 0.009999999999999995] \
              [pcall calc::strobe_xs 0.0 1e-300 {} 0.0 8.0] \
              [llength [lindex [pcall calc::strobe_xs 0.5e-6 0.5e-6 {} 0.0 0.009999999999999995] 1]] \
              [pcall calc::grid_say_count {}] [pcall calc::grid_say_count 20001] [pcall calc::grid_say_count 8e17] \
              [pcall calc::grid_say_count 1e15]] \
        [list manyall manyall manyall $mx {more than 1e15} 20001 {more than 1e15} 1e+15]
    set e [pcall calc::winavg_edges 0.1 0.7 3 0.0 8.0]
    check {STA6 winavg_edges: one more edge than windows, each a product, so two windows that meet share ONE number; a blank count is every WHOLE window (a part of one at the end is not a window); a window that reaches outside is named by its ordinal} \
        [list [llength [lindex $e 1]] [expr {[lindex $e 1 1] == 0.1 + 1 * 0.7}] [expr {[lindex $e 1 3] == 0.1 + 3 * 0.7}] \
              [pcall calc::winavg_edges 0.0 3.0 {} 0.0 8.0] [pcall calc::winavg_edges 0.0 4.0 {} 0.0 8.0] \
              [pcall calc::winavg_edges 0.0 3.0 3 0.0 8.0] [pcall calc::winavg_edges 6.0 3.0 {} 0.0 8.0] \
              [pcall calc::winavg_edges -1.0 3.0 2 0.0 8.0]] \
        [list 4 1 1 {ok {0.0 3.0 6.0}} {ok {0.0 4.0 8.0}} {range 3 9.0} {range 1 9.0} {range 1 -1.0}]
    check {STA6b every edge is above the one before it: a width too small for X to tell a window's two ends apart is named as that, and a window that would open on the end of the sweep with a width below the hair reaches outside it} \
        [list [pcall calc::winavg_edges 0.5 1e-30 2 0.0 8.0] [pcall calc::winavg_edges 0.5 1e-30 {} 0.0 8.0] \
              [lrange [pcall calc::winavg_edges 8.0 1e-12 {} 0.0 8.0] 0 1] [lrange [pcall calc::winavg_edges 8.0 1e-12 3 0.0 8.0] 0 1]] \
        [list {narrow 0.5} {narrow 0.5} {range 1} {range 1}]
    check {STA6c ...and two edges that both fall a hair before the START of the sweep are one place: a width too small, not a window that "reaches outside"} \
        [list [pcall calc::winavg_edges -5e-12 5e-12 {} 0.0 0.01] [pcall calc::winavg_edges -5e-12 5e-12 2 0.0 0.01]] \
        [list {narrow 0.0} {narrow 0.0}]
    check {STA7 a count is whole-VALUED: 3, 3.0 and +3 are three, blank is "to the end", and a leading zero is not octal (010 is ten, 09 is nine); nothing, a fraction and a word are refused} \
        [list [pcall calc::grid_count 3] [pcall calc::grid_count 3.0] [pcall calc::grid_count +3] [pcall calc::grid_count {}] \
              [pcall calc::grid_count 010] [pcall calc::grid_count 09] \
              [pcall calc::grid_count 0] [pcall calc::grid_count 2.5] [pcall calc::grid_count -2] [pcall calc::grid_count many]] \
        [list {ok 3} {ok 3} {ok 3} {ok {}} {ok 10} {ok 9} bad bad bad bad]
    check {STA8 the two reductions, pure: the spread of 3 1 4 is 3 and the mean of 1 2 6 is 3; of one number 0 and itself; grid_num reads 010 as ten} \
        [list [pcall calc::grid_spread {3 1 4}] [pcall calc::grid_mean {1 2 6}] [pcall calc::grid_spread {2.5}] \
              [pcall calc::grid_mean {2.5}] [pcall calc::grid_num 010] [pcall calc::grid_num -0.50]] \
        {3.0 3.0 0.0 2.5 10.0 -0.5}
    check {STA8b grid_num keeps the sign when it looks past leading zeros: -010 is minus ten and -09 minus nine} \
        [list [pcall calc::grid_num -010] [pcall calc::grid_num -09] [pcall calc::grid_num 0] [pcall calc::grid_num 00.5]] \
        {-10.0 -9.0 0.0 0.5}
    set cx {0 1 2 3 4 4.0000000012}
    check {STA8c grid_near is the NEAREST sample within the hair, not the first one met: with two samples 1.2e-9 apart and a hair of 4e-9, an X on the upper one stays the upper one, an X nearer the lower one is the lower one, and an X with no sample within the hair is itself} \
        [list [pcall calc::grid_near $cx 4.0000000012 4e-9] [pcall calc::grid_near $cx 4.0000000002 4e-9] \
              [pcall calc::grid_near $cx 4.0000000011 4e-9] [pcall calc::grid_near $cx 2.5 4e-9] \
              [pcall calc::grid_near $cx 9.0 4e-9] [pcall calc::grid_near $cx -1.0 4e-9] [pcall calc::grid_near $cx 0.000000001 4e-9]] \
        {4.0000000012 4.0 4.0000000012 2.5 9.0 -1.0 0.0}
    # THE SERIES TURNED ROUND.  DX/DY is a file that runs downward and holds
    # three X twice.  calc::value_at reads it in the file's order.
    set g [pcall calc::grid_order $DX $DY]
    set same {} ; set probes {0 0.5 1 1.5 2 2.5 3 3.5 4 4.5 5}
    foreach x $probes {
        lappend same [expr {[pcall calc::grid_value [lindex $g 1] [lindex $g 2] $x 1] eq [pcall calc::value_at $DX $DY $x]}]
    }
    check {STA9 on a series turned round grid_value, told so, is still calc::value_at's answer character for character: at an X the file holds twice it is the FILE's first sample (8 at 4, 4 at 2, 0 at 0), and between samples the same arithmetic; not told, it answers the other sample of the pair (80, 40, -5)} \
        [list [lindex $g 3] $same [pcall calc::grid_value [lindex $g 1] [lindex $g 2] 4 1] \
              [pcall calc::grid_value [lindex $g 1] [lindex $g 2] 2 1] [pcall calc::grid_value [lindex $g 1] [lindex $g 2] 0 1] \
              [pcall calc::grid_value [lindex $g 1] [lindex $g 2] 4 0] [pcall calc::grid_value [lindex $g 1] [lindex $g 2] 2 0] \
              [pcall calc::grid_value [lindex $g 1] [lindex $g 2] 0 0]] \
        [list 1 [lrepeat [llength $probes] 1] {ok 8} {ok 4} {ok 0} {ok 80} {ok 40} {ok -5}]
}

# =============================================================================
# STB -- EVERY SAMPLE IS value'S AND EVERY WINDOW IS integBetween'S, on a
# series whose steps are not even
# =============================================================================
group STB {
    ev_load tran $uneven
    set s [pcall calc::strobe {v(w)} 0.5 1 8]
    set ref {}
    for {set k 0} {$k < 8} {incr k} {
        lappend ref [fld [pcall calc::value {v(w)} [expr {0.5 + $k * 1.0}]] value]
    }
    check {STB1 strobe(w, 0.5, 1, 8) is value(w, 0.5 + k) eight times over, character for character, and its X list is those eight instants} \
        [list [fld $s ok] [expr {[fld $s value] eq $ref}] [fld $s sweep]] \
        [list 1 1 {0.5 1.5 2.5 3.5 4.5 5.5 6.5 7.5}]
    # by hand from the broken line: 0.5 is between (0.3, 0.6) and (1, 2);
    # 1.5 between (1, 5) and (1.7, 3.6); 2.5 is a sample
    check {STB2 ...and those are the broken line's own values: 1.0 at 0.5, 4.0 at 1.5, 2 at 2.5 -- a strobe that took the nearest sample would answer 0.6, 3.6 (or 5) and 2} \
        [list [close9 [lindex [fld $s value] 0] 1.0] [close9 [lindex [fld $s value] 1] 4.0] \
              [lindex [fld $s value] 2]] {ok ok 2}
    set w [pcall calc::winavg {v(w)} 0.5 1 7]
    set ref {}
    for {set k 0} {$k < 7} {incr k} {
        set a [expr {0.5 + $k * 1.0}]
        set b [expr {0.5 + ($k + 1) * 1.0}]
        lappend ref [expr {[fld [pcall calc::integBetween {v(w)} $a $b] value] / ($b - $a)}]
    }
    check {STB3 winavg(w, 0.5, 1, 7) is integBetween(w, a, b)/(b - a) seven times over, character for character, the windows starting at 0.5, 1.5, ... 6.5} \
        [list [fld $w ok] [expr {[fld $w value] eq $ref}] [fld $w sweep]] \
        [list 1 1 {0.5 1.5 2.5 3.5 4.5 5.5 6.5}]
    # by hand, window 0.5..1.5: the line from (0.5, 1) to (1, 2) has area 0.75;
    # the step at 1 has no width; from (1, 5) to (1.5, 4) the area is 2.25
    check {STB4 ...and the first of them is 3.0 by hand, the step at the time written twice counted with no width} \
        [close9 [lindex [fld $w value] 0] 3.0] ok
    # THE BIAS THE HAND-OFF MEASURED.  The spike: one sample of 1 at 2.05
    # between zeros at 1.7 and 2.5.  Its area is (0.35 + 0.45)/2 = 0.4, so its
    # average over 1.5..2.5 is 0.4.  Value times the step BEFORE each sample,
    # which is what the script outside ASE-L summed, gives 1 * 0.35 = 0.35.
    set sp [pcall calc::winavg {v(s)} 1.5 1 1]
    set rect 0.0
    for {set i 1} {$i < [llength $UT]} {incr i} {
        set t [lindex $UT $i]
        if {$t >= 1.5 && $t <= 2.5} {
            set rect [expr {$rect + [lindex $US $i] * ($t - [lindex $UT [expr {$i - 1}]])}]
        }
    }
    check {STB5 a window over the spike averages 0.4 (its triangle), where value times the step before each sample gives 0.35: the trapezoid with interpolated ends, not the rectangle sum} \
        [list [close9 [lindex [fld $sp value] 0] 0.4] [close9 $rect 0.35] [apart [lindex [fld $sp value] 0] $rect]] \
        {ok ok 1}
    # a window that begins and ends BETWEEN samples of the spike's flanks:
    # 1.875..2.275 cuts the rising flank at half height (0.5) and the falling
    # one at half height (0.5); area = (0.5+1)/2*0.175 + (1+0.5)/2*0.225 = 0.3
    set cut [pcall calc::winavg {v(s)} 1.875 0.4 1]
    check {STB6 a window whose two ends fall between samples counts the wave's interpolated value at each end: 0.3/0.4 = 0.75 -- samples alone would give the one sample, 1, or nothing} \
        [close9 [lindex [fld $cut value] 0] 0.75] ok
    check {STB7 no temporary column is left in the file's table} [ev_leaked] {}
    catch {xschem raw clear}
}

# =============================================================================
# STC -- strobe, strobe_pp, strobe_mean
# =============================================================================
group STC {
    check {STC1 the ramp read every millisecond from 0.5 ms, five times: 0.5 to 4.5 V, so the spread is 4 and the mean 2.5} \
        [list [close9 [val {strobe_pp(vt(ramp), 0.5m, 1m, 5)}] 4.0] \
              [close9 [val {strobe_mean(vt(ramp), 0.5m, 1m, 5)}] 2.5]] {ok ok}
    check {STC2 with no count it is every sample to the end of the sweep: ten of them, 0.5 to 9.5 V, mean 5 and spread 9} \
        [list [close9 [val {strobe_mean(vt(ramp), 0.5m, 1m)}] 5.0] \
              [close9 [val {strobe_pp(vt(ramp), 0.5m, 1m)}] 9.0]] {ok ok}
    # the sweep ends a rounding hair short of 10 ms: the eleventh sample of a
    # strobe from 0 every 1 ms is AT that end, and it counts
    check {STC3 a last sample that lands on the end of the sweep counts, though the sweep stops a rounding hair short of it: from 0 every 1 ms there are eleven samples, 0 to 10 V, typed as 11 or left blank} \
        [list [close9 [val {strobe_mean(vt(ramp), 0, 1m, 11)}] 5.0] [close9 [val {strobe_pp(vt(ramp), 0, 1m, 11)}] 10.0] \
              [close9 [val {strobe_pp(vt(ramp), 0, 1m)}] 10.0]] {ok ok ok}
    # THE HAND-OFF'S LOST ROWS.  The pulse has a 4 ms period; half a millisecond
    # after its rising 50 % point it has settled at 1, and AT that point it is
    # mid-edge, 0.5.
    check {STC4 the pulse read once a period where it has settled (1.5 ms, then every 4 ms) is 1 every time: spread 0, mean 1; read ON its edge (1.0 ms) it is 0.5 every time, which is the reading the first sample's X is there to avoid} \
        [list [close9 [val {strobe_pp(vt(sq), 1.5m, 4m)}] 0.0] [close9 [val {strobe_mean(vt(sq), 1.5m, 4m)}] 1.0] \
              [close9 [val {strobe_mean(vt(sq), 1.0m, 4m)}] 0.5]] {ok ok ok}
    check {STC5 the first sample's X may be a measurement: half a millisecond after the pulse's first rising crossing, then every period, the ramp reads 1.5, 5.5 and 9.5 V; and the answer is a number an expression can use} \
        [list [close9 [val {strobe_mean(vt(ramp), cross(vt(sq), 0.5, 1, rising) + 0.5m, 4m)}] 5.5] \
              [close9 [val {strobe_pp(vt(ramp), cross(vt(sq), 0.5, 1, rising) + 0.5m, 4m)}] 8.0] \
              [close9 [val {strobe_mean(vt(ramp), 0.5m, 1m, 5)*2}] 5.0] \
              [close9 [val {strobe_pp(vt(ramp), 0.5m, 1m, 5) - strobe_mean(vt(ramp), 0.5m, 1m, 5)}] 1.5]] {ok ok ok ok}
    check {STC6 one sample is a strobe too: its spread is 0 and its mean the sample} \
        [list [close9 [val {strobe_pp(vt(ramp), 2.5m, 1m, 1)}] 0.0] [close9 [val {strobe_mean(vt(ramp), 2.5m, 1m, 1)}] 2.5]] {ok ok}
    check {STC7 on a DC sweep that runs DOWNWARD the samples are read against the swept value: v(a) = 2x at x = 0.5, 1.5, ... 4.5 is 1 to 9, mean 5 and spread 8} \
        [list [close9 [val {strobe_mean(vs(a), 0.5, 1)} $dcraw] 5.0] [close9 [val {strobe_pp(vs(a), 0.5, 1)} $dcraw] 8.0]] {ok ok}
    check {STC8 refused, each in a sentence that says which: a sample outside the sweep (never clamped to its end), a period of zero or below, a count that is no whole number of 1 or more, more samples than calc::grid_max} \
        [list [msg {strobe_pp(vt(ramp), 0.5m, 1m, 11)}] [msg {strobe_pp(vt(ramp), -1m, 1m, 2)}] \
              [msg {strobe_pp(vt(ramp), 0.5m, 0, 3)}] [msg {strobe_mean(vt(ramp), 0.5m, -1m, 3)}] \
              [msg {strobe_pp(vt(ramp), 0.5m, 1m, 0)}] \
              [msg {strobe_pp(vt(ramp), 0.5m, 1f)}] \
              [msg {strobe_pp(vt(ramp), 0.5m, 1m, 30000)}] \
              [msg {strobe_mean(vt(ramp), 0, 0.5u)}] \
              [msg {strobe_pp(vt(ramp), 5m, 1e-30, 3)}]] \
        [list {Strobe: sample 11 is at X 0.0105, outside the sweep (0 to 0.01).} \
              {Strobe: sample 1 is at X -0.001, outside the sweep (0 to 0.01).} \
              {Strobe: the period must be above zero (0).} \
              {Strobe: the period must be above zero (-1e-3).} \
              {Strobe: the number of samples must be a whole number, 1 or more (0).} \
              {Strobe: to the end of the sweep that is more than 20000 samples, the most there may be; give a count, or a longer period.} \
              {Strobe: 30000 samples were asked for and the most is 20000.} \
              {Strobe: to the end of the sweep that is more than 20000 samples, the most there may be; give a count, or a longer period.} \
              {Strobe: the period is too small for this sweep's X to tell two samples apart (1e-30).}]
    check {STC9 ...and the most named in them is calc::grid_max, and a count that is exactly the most is answered: 20000 samples half a microsecond apart} \
        [list [pcall calc::grid_max] [close9 [val {strobe_pp(vt(ramp), 0, 0.5u, 20000)}] 9.9995]] {20000 ok}
    check {STC9b a period below the rounding hair does not answer the end of the sweep over and over: from the sweep's last instant every picosecond there is ONE sample to the end, and a second one asked for is outside} \
        [list [close9 [val {strobe_mean(vt(ramp), 10m, 1p)}] 10.0] [close9 [val {strobe_pp(vt(ramp), 10m, 1p)}] 0.0] \
              [string match {Strobe: sample 2 is at X *, outside the sweep (0 to 0.01).} [msg {strobe_pp(vt(ramp), 10m, 1p, 5)}]]] \
        {ok ok 1}
    ev_load tran
    check {STC10 called with nothing where a number belongs, each proc refuses in a sentence instead of raising: no first X, no period, a count that is a word; and with no expression} \
        [list [fld [pcall calc::strobe {v(ramp)}] msg] [fld [pcall calc::strobe_pp {v(ramp)} 1e-3] msg] \
              [fld [pcall calc::strobe_mean {v(ramp)} 1e-3 1e-3 lots] msg] [fld [pcall calc::strobe {} 1e-3 1e-3] msg]] \
        [list {Strobe: the first sample's X must be a finite number ().} {Strobe: the period must be a finite number ().} \
              {Strobe: the number of samples must be a whole number, 1 or more (lots).} [calc::cross_msg spanempty strobe]]
    check {STC10b called directly with a number spelled with a leading zero, each proc reads it as the dialog and a typed call do, in decimal, and does not raise: a count of 010 is ten samples (0.5 to 9.5 V, mean 5) and of 09 nine (mean 4.5); +3 is three} \
        [list [close9 [fld [pcall calc::strobe_mean {v(ramp)} 0.5e-3 1e-3 010] value] 5.0] \
              [close9 [fld [pcall calc::strobe_mean {v(ramp)} 0.5e-3 1e-3 09] value] 4.5] \
              [close9 [fld [pcall calc::strobe_mean {v(ramp)} 0.5e-3 01e-3 +3] value] 1.5] \
              [close9 [val {strobe_pp(vt(ramp), 0.5m, 1m, +3)}] 2.0]] {ok ok ok ok}
    # the committed fixture's second dataset: v(div) is v(ramp)/2 in dataset 0
    # and v(ramp)/4 in dataset 1
    check {STC10c the dataset each proc is handed is the one it reads: v(div) strobed at 0.5 to 4.5 ms has mean 1.25 and spread 2 in dataset 0, 0.625 and 1 in dataset 1} \
        [list [close9 [fld [pcall calc::strobe_mean {v(div)} 0.5e-3 1e-3 5 0] value] 1.25] \
              [close9 [fld [pcall calc::strobe_mean {v(div)} 0.5e-3 1e-3 5 1] value] 0.625] \
              [close9 [fld [pcall calc::strobe_pp {v(div)} 0.5e-3 1e-3 5 1] value] 1.0] \
              [closel [fld [pcall calc::strobe {v(div)} 0.5e-3 1e-3 2 1] value] {0.125 0.375}] \
              [closel [fld [pcall calc::winavg {v(div)} 0 2e-3 2 start 1] value] {0.25 0.75}] \
              [closel [fld [pcall calc::around {v(div)} 1e-3 0.1e-3 {} offset 1] value] {0.225 0.25 0.275}]] \
        {ok ok ok ok ok ok}
    catch {xschem raw clear}
    ev_load op
    check {STC11 an operating point has no sweep to strobe along: refused in the family's sentence, naming the verb} \
        [fld [pcall calc::strobe_pp {v(dcmid)} 0 1 2] msg] \
        {Cannot measure: that result has no sweep for strobe_pp to read an X on (sim_type op).}
    catch {xschem raw clear}
}

# =============================================================================
# STD -- winavg
# =============================================================================
group STD {
    ev_load tran
    set w [pcall calc::winavg {v(ramp)} 0 2e-3 5]
    check {STD1 the ramp averaged over five windows of 2 ms from 0: 1, 3, 5, 7 and 9 V, against the start of each window} \
        [list [closel [fld $w value] {1 3 5 7 9}] [closel [fld $w sweep] {0 2e-3 4e-3 6e-3 8e-3}]] {ok ok}
    set wb [pcall calc::winavg {v(ramp)} 0 2e-3]
    check {STD2 with no count it is every whole window to the end of the sweep: the same five, the last one closing on an end that is a rounding hair short of 10 ms} \
        [list [closel [fld $wb value] {1 3 5 7 9}] [llength [fld $wb sweep]]] {ok 5}
    set wp [pcall calc::winavg {v(ramp)} 1e-3 4e-3]
    check {STD3 a part of a window at the end is not a window: from 1 ms in windows of 4 ms there are two, 1..5 and 5..9, averaging 3 and 7 V; the last millisecond is left out} \
        [list [closel [fld $wp value] {3 7}] [closel [fld $wp sweep] {1e-3 5e-3}]] {ok ok}
    check {STD4 the X axis is an argument with a default (R420): start, the middle of each window, or its number from 1; anything else is refused before a read} \
        [list [closel [fld [pcall calc::winavg {v(ramp)} 0 2e-3 3 mid] sweep] {1e-3 3e-3 5e-3}] \
              [fld [pcall calc::winavg {v(ramp)} 0 2e-3 3 number] sweep] \
              [closel [fld [pcall calc::winavg {v(ramp)} 0 2e-3 3 start] sweep] {0 2e-3 4e-3}] \
              [fld [pcall calc::winavg {v(ramp)} 0 2e-3 3 end] msg] \
              [fld [pcall calc::winavg {v(ramp)} 0 2e-3 3 {}] msg]] \
        [list ok {1 2 3} ok [calc::cross_msg waxaxis end] [calc::cross_msg waxaxis {}]]
    # the pulse over its own period, 0.5 ms to 4.5 ms: 0 until 0.9, the edge to
    # 1.1, 1 until 2.1, the edge to 2.3, 0 after: area 0.1 + 1.0 + 0.1 = 1.2
    check {STD5 the pulse averaged over each of its 4 ms periods is its duty, 0.3, both times (0.5 to 4.5 ms and 4.5 to 8.5 ms)} \
        [closel [fld [pcall calc::winavg {v(sq)} 0.5e-3 4e-3 2] value] {0.3 0.3}] ok
    check {STD6 refused: a window that reaches outside the sweep (named by its number), a width of zero or below, a count that is no whole number, no start} \
        [list [fld [pcall calc::winavg {v(ramp)} 0 2e-3 6] msg] [fld [pcall calc::winavg {v(ramp)} 9.5e-3 2e-3] msg] \
              [fld [pcall calc::winavg {v(ramp)} 0 0 2] msg] [fld [pcall calc::winavg {v(ramp)} 0 -1e-3 2] msg] \
              [fld [pcall calc::winavg {v(ramp)} 0 1e-3 1.5] msg] [fld [pcall calc::winavg {v(ramp)}] msg] \
              [fld [pcall calc::winavg {v(ramp)} 0] msg]] \
        [list {Window average: window 6 reaches X 0.012, outside the sweep (0 to 0.01).} \
              {Window average: window 1 reaches X 0.0115, outside the sweep (0 to 0.01).} \
              {Window average: the window's width must be above zero (0).} \
              {Window average: the window's width must be above zero (-1e-3).} \
              {Window average: the number of windows must be a whole number, 1 or more (1.5).} \
              {Window average: the first window's start must be a finite number ().} \
              {Window average: the window's width must be a finite number ().}]
    check {STD7 more windows than calc::grid_max are refused, typed (with the count typed) or to the end of the sweep (windows of 0.4 us in 10 ms); a width too small for X to tell a window's ends apart, or a window that would open on the sweep's end, says so and does not blame the wave's values; the X axis words are named} \
        [list [fld [pcall calc::winavg {v(ramp)} 0 1e-9 20001] msg] [fld [pcall calc::winavg {v(ramp)} 0 0.4e-6] msg] \
              [fld [pcall calc::winavg {v(ramp)} 5e-3 1e-30 2] msg] \
              [string match {Window average: window 1 reaches X *, outside the sweep (0 to 0.01).} [fld [pcall calc::winavg {v(ramp)} 10e-3 1e-12] msg]] \
              [fld [pcall calc::winavg {v(ramp)} 0 2e-3 3 end] msg]] \
        [list {Window average: 20001 windows were asked for and the most is 20000.} \
              {Window average: to the end of the sweep that is more than 20000 windows, the most there may be; give a count, or wider windows.} \
              {Window average: the width is too small for this sweep's X to tell a window's two ends apart (1e-30).} \
              1 {Window average: the X axis must be start, mid or number (end).}]
    catch {xschem raw clear}
    ev_load dc $dcraw
    # v(a) = 2x: over x = 1..2 the average is 3, over 2..3 it is 5
    check {STD8 on the DC sweep that runs downward the windows are over the swept value, lowest first: v(a) = 2x averages 3 over 1..2 and 5 over 2..3} \
        [closel [fld [pcall calc::winavg {v(a)} 1 1 2] value] {3 5}] ok
    catch {xschem raw clear}
}

# =============================================================================
# STE -- around
# =============================================================================
group STE {
    ev_load tran
    # the pulse's first rising edge runs from 0.9 to 1.1 ms and is at half
    # height on the sample at 1.0 ms
    set a [pcall calc::around {v(sq)} 1e-3 0.3e-3]
    check {STE1 around(sq, 1 ms, 0.3 ms) with no step is the wave's own samples from 0.7 to 1.3 ms -- seven on this grid -- against the distance from the centre: 0 before the edge, 0.5 at 0, 1 after it} \
        [list [closel [fld $a value] {0 0 0 0.5 1 1 1}] \
              [closel [fld $a sweep] {-0.3e-3 -0.2e-3 -0.1e-3 0 0.1e-3 0.2e-3 0.3e-3}] [lindex [fld $a sweep] 3]] \
        {ok ok 0.0}
    set b [pcall calc::around {v(sq)} 1e-3 0.3e-3 50e-6]
    check {STE2 with a step of 50 us it is a point every 50 us counted from the centre, thirteen of them, the edge's flank interpolated (0.25 and 0.75 at -50 and +50 us)} \
        [list [llength [fld $b value]] [close9 [lindex [fld $b value] 5] 0.25] [close9 [lindex [fld $b value] 6] 0.5] \
              [close9 [lindex [fld $b value] 7] 0.75] [close9 [lindex [fld $b sweep] 0] -0.3e-3] \
              [lindex [fld $b sweep] 6] [close9 [lindex [fld $b sweep] 12] 0.3e-3]] \
        {13 ok ok ok ok 0.0 ok}
    # a span that is NOT a whole number of steps: the grid is counted from the
    # centre, so the centre is always a point and the span's remainder is left
    # off at both ends
    set bs [pcall calc::around {v(sq)} 1e-3 0.3e-3 0.2e-3]
    check {STE2b the step's grid is counted FROM THE CENTRE: with a span of 0.3 ms and a step of 0.2 ms the points are at -0.2, 0 and +0.2 ms (0, 0.5 and 1 on the edge), not at -0.3, -0.1 and +0.1 ms} \
        [list [closel [fld $bs sweep] {-0.2e-3 0 0.2e-3}] [closel [fld $bs value] {0 0.5 1}]] {ok ok}
    set c [pcall calc::around {v(sq)} 1e-3 0.3e-3 50e-6 time]
    check {STE3 the X axis may be the sweep's own X instead: the same thirteen values against 0.7 to 1.3 ms; a word that is neither is refused} \
        [list [expr {[fld $c value] eq [fld $b value]}] [close9 [lindex [fld $c sweep] 0] 0.7e-3] \
              [close9 [lindex [fld $c sweep] 6] 1e-3] [fld [pcall calc::around {v(sq)} 1e-3 0.3e-3 {} middle] msg]] \
        [list 1 ok ok [calc::cross_msg arxaxis middle]]
    set d [pcall calc::around {v(ramp)} 0.1e-3 0.3e-3]
    set e [pcall calc::around {v(ramp)} 0.1e-3 0.3e-3 0.1e-3]
    check {STE4 a window that sticks out of the sweep is cut at the sweep's end, with and without a step: centred 0.1 ms after the start, 0.3 ms each side, it runs from -0.1 ms (the start) to +0.3 ms} \
        [list [close9 [lindex [fld $d sweep] 0] -0.1e-3] [close9 [lindex [fld $d sweep] end] 0.3e-3] \
              [close9 [lindex [fld $e sweep] 0] -0.1e-3] [close9 [lindex [fld $e sweep] end] 0.3e-3] [llength [fld $e sweep]]] \
        {ok ok ok ok 5}
    check {STE5 refused: a centre outside the sweep, a span or a step of zero or below, a centre or a span that is no number} \
        [list [fld [pcall calc::around {v(sq)} 11e-3 0.3e-3] msg] [fld [pcall calc::around {v(sq)} 1e-3 0] msg] \
              [fld [pcall calc::around {v(sq)} 1e-3 0.3e-3 0] msg] [fld [pcall calc::around {v(sq)} 1e-3 0.3e-3 -1e-6] msg] \
              [fld [pcall calc::around {v(sq)}] msg] [fld [pcall calc::around {v(sq)} 1e-3] msg] \
              [fld [pcall calc::around {v(sq)} 1e-3 0.3e-3 fine] msg]] \
        [list {Around: the centre X 11e-3 is outside the sweep (0 to 0.01).} {Around: the span must be above zero (0).} \
              {Around: the step must be above zero (0).} {Around: the step must be above zero (-1e-6).} \
              {Around: the centre X must be a finite number ().} {Around: the span must be a finite number ().} \
              {Around: the step must be a finite number (fine).}]
    check {STE6 a step so fine that the points are more than calc::grid_max is refused with the count, not built, and the cure named is the step's; the X axis words are named} \
        [list [fld [pcall calc::around {v(sq)} 5e-3 4e-3 1e-9] msg] [fld [pcall calc::around {v(sq)} 1e-3 0.3e-3 {} middle] msg]] \
        [list {Around: that is 8000001 points and the most is 20000; give a shorter span, or a longer step.} \
              {Around: the X axis must be offset or time (middle).}]
    # THE UPPER END, and a centre ON the end.  The ramp is 9.6 V at 9.6 ms.
    set u [pcall calc::around {v(ramp)} 9.9e-3 0.3e-3]
    set us [pcall calc::around {v(ramp)} 9.9e-3 0.3e-3 0.1e-3]
    set ue [pcall calc::around {v(ramp)} 10e-3 0.3e-3]
    check {STE6b a window that sticks out past the END of the sweep is cut there too, with and without a step: centred 0.1 ms before the end it runs from -0.3 to +0.1 ms, five points, 9.6 to 10 V; and a centre typed as the sweep's stop time, a rounding hair past its last sample, is that sample (four points, the last at offset 0)} \
        [list [closel [fld $u sweep] {-0.3e-3 -0.2e-3 -0.1e-3 0 0.1e-3}] [closel [fld $u value] {9.6 9.7 9.8 9.9 10}] \
              [closel [fld $us sweep] {-0.3e-3 -0.2e-3 -0.1e-3 0 0.1e-3}] [closel [fld $us value] {9.6 9.7 9.8 9.9 10}] \
              [closel [fld $ue sweep] {-0.3e-3 -0.2e-3 -0.1e-3 0}] [lindex [fld $ue sweep] end] [closel [fld $ue value] {9.7 9.8 9.9 10}]] \
        {ok ok ok ok ok 0.0 ok}
    catch {xschem raw clear}
    ev_load tran $uneven
    # THE REASON THE STEP IS OPTIONAL.  The spike's one sample is at 2.05; a
    # grid of 0.5 from the centre 2.5 lands on 1.5, 2.0, 2.5, 3.0, 3.5.
    set own [pcall calc::around {v(s)} 2.5 1]
    set grid [pcall calc::around {v(s)} 2.5 1 0.5]
    set mo 0 ; foreach y [fld $own value] { if {$y > $mo} { set mo $y } }
    set mg 0 ; foreach y [fld $grid value] { if {$y > $mg} { set mg $y } }
    check {STE7 with no step the spike's own sample is in the answer (its top is 1); a grid of 0.5 steps over it and shows 0.857 at most -- the wave's own samples are the default so that a spike is not stepped over} \
        [list $mo [expr {$mg < 0.9}] [close9 $mg [expr {1.0 - 0.05/0.35}]]] {1 1 ok}
    # the breakpoint: both samples written at the time 1 are kept, in order
    set br [pcall calc::around {v(w)} 1 0.5]
    check {STE8 both samples of the time written twice are in the answer, in the file's order (2 then 5), with the interpolated ends 1.0 at -0.5 and 4.0 at +0.5} \
        [list [closel [fld $br sweep] {-0.5 0 0 0.5}] [closel [fld $br value] {1 2 5 4}]] {ok ok}
    # THE WINDOW THAT STARTS ON THE STEP.  1.5 +/- 0.5 begins at the time
    # written twice; the wave falls from 5 there to 3.6 at 1.7, and at 2 it is
    # on the line from (1.7, 3.6) to (2.05, 2.9), which is 3.0.
    set bs [pcall calc::around {v(w)} 1.5 0.5 {} time]
    set top 0 ; foreach y [fld $bs value] { if {$y > $top} { set top $y } }
    check {STE8b a window that STARTS on the time written twice starts with the step: both samples (2 then 5), then 3.6 at 1.7 and 3.0 at the window's end -- its top is 5, where a window that kept only the first sample would climb from 2 to 3.6 and never show it} \
        [list [closel [fld $bs sweep] {1 1 1.7 2}] [closel [fld $bs value] {2 5 3.6 3.0}] $top] {ok ok 5}
    catch {xschem raw clear}
    ev_load tran $stepa
    set sa [pcall calc::around {v(w)} 0 0.5 {} time]
    catch {xschem raw clear}
    ev_load tran $stepb
    set sb [pcall calc::around {v(w)} 2 0.5 {} time]
    check {STE8c ...and the same at the two ends of the sweep: a sweep whose FIRST instant is written twice (1 then 4) gives both, then 2 at 0.3 and the interpolated end; a sweep whose LAST instant is written twice (7 then 9), centred on it, ends with both} \
        [list [closel [fld $sa sweep] {0 0 0.3 0.5}] [closel [fld $sa value] [list 1 4 2 [expr {2 + 0.2/0.7}]]] \
              [closel [fld $sb sweep] {1.5 2 2}] [closel [fld $sb value] {6 7 9}]] {ok ok ok ok}
    catch {xschem raw clear}
    ev_load tran $close
    set c1 [pcall calc::around {v(w)} 3 5 {} time]
    set c2 [pcall calc::around {v(w)} 4.0000000012 1]
    set c3 [pcall calc::around {v(w)} 3.0000000020 1 {} time]
    check {STE8e two samples closer together than the rounding hair are BOTH in a window that reaches them: the whole sweep ends with 4 and then 9 (the top of the answer is 9, not 4); centred on the last sample the answer ends at offset 0 with its 9; and a window that ends just past the last sample ends ON it} \
        [list [closel [fld $c1 value] {0 1 2 3 4 9}] [lindex [fld $c1 sweep] end] \
              [lindex [fld $c2 sweep] end] [lindex [fld $c2 value] end] \
              [lindex [fld $c3 sweep] end] [lindex [fld $c3 value] end]] \
        {ok 4.0000000012 0.0 9 4.0000000012 9}
    catch {xschem raw clear}
    ev_load tran
    # a step BELOW the hair (the hair of this 10 ms sweep is 10 ps): the point
    # one step past the sweep's end is the end again, and is not a second point
    set t1 [pcall calc::around {v(ramp)} 10e-3 5e-12 1e-12 time]
    set t2 [pcall calc::around {v(ramp)} 0 5e-12 1e-12]
    set inc 1
    foreach xl [list [fld $t1 sweep] [fld $t2 sweep]] {
        for {set i 1} {$i < [llength $xl]} {incr i} {
            if {[lindex $xl $i] <= [lindex $xl [expr {$i - 1}]]} { set inc 0 }
        }
    }
    check {STE8f around with a step below the rounding hair answers each point ONCE: at the end of the sweep six points whose last is the end, at its start six whose first is the start, every X above the one before; and the points are counted after that, so a step of 1 fs over 15 ps at the sweep's end is answered (15001 points) and not refused for the points it does not have} \
        [list [llength [fld $t1 sweep]] [llength [fld $t2 sweep]] $inc [lindex [fld $t2 sweep] 0] \
              [llength [fld [pcall calc::around {v(ramp)} 10e-3 15e-12 1e-15] value]]] \
        {6 6 1 0.0 15001}
    set h [pcall calc::around {v(ramp)} 5e-3 0.25e-3]
    check {STE8d an end a rounding hair from a sample is that sample, so no two points of the answer are a hair apart: the X values of every answer of this band on the committed grid are at least half a grid step apart, and a window whose ends fall BETWEEN samples still gets its two interpolated ends (4.75 and 5.25 V at -0.25 and +0.25 ms)} \
        [list [st_mingap [fld $a sweep]] [st_mingap [fld $ue sweep]] [st_mingap [fld $u sweep]] \
              [closel [fld $h sweep] {-0.25e-3 -0.2e-3 -0.1e-3 0 0.1e-3 0.2e-3 0.25e-3}] \
              [close9 [lindex [fld $h value] 0] 4.75] [close9 [lindex [fld $h value] end] 5.25]] \
        {1 1 1 ok ok ok}
    catch {xschem raw clear}
}

# =============================================================================
# STF -- where the answers go: three waves to a destination, two numbers to a row
# =============================================================================
group STF {
    ev_load tran
    set keys {} ; set shapes {} ; set ns {} ; set same {}
    foreach {v call} [list strobe {calc::strobe_scalar {v(ramp)} 0.5e-3 1e-3 5} \
                           winavg {calc::winavg_scalar {v(ramp)} 0 2e-3 5} \
                           around {calc::around_scalar {v(sq)} 1e-3 0.3e-3}] {
        set d [pcall {*}$call]
        lappend keys [lsort [dict keys $d]]
        lappend shapes [list [fld $d shape] [pcall calc::fn_sink $d]]
        lappend ns [list [fld $d n] [llength [fld $d value]] [llength [fld $d sweep]]]
        # read the destination back: its X column is the sweep list and its Y
        # column the value list, in that order
        set rb {}
        set cur [pcall calc::wave_dest_cur]
        if {![catch {xschem raw switch [fld $d db] [fld $d type]}]} {
            set rb [list [closel [pcall xschem raw values [fld $d xname] 0] [fld $d sweep]] \
                         [closel [pcall xschem raw values [fld $d yname] 0] [fld $d value]]]
        }
        catch {calc::wave_dest_restore [lindex $cur 0] [lindex $cur 1]}
        lappend same $rb
        catch {calc::wave_dest_drop $d}
    }
    set want [lsort {ok absent value sweep dataset dest msg db type xname yname n shape}]
    set wantown [lsort [concat $want ownx]]
    check {STF1 through its surface wrapper each of the three answers the measurement's own dict with the destination's keys and shape wave declared, which calc::fn_sink routes to a destination; the point count is the two lists' length; around's default X, the distance from its centre, is declared an X of its own} \
        [list $keys $shapes $ns] \
        [list [list $want $want $wantown] {{wave destination} {wave destination} {wave destination}} {{5 5 5} {5 5 5} {7 7 7}}]
    # WHAT THE WRAPPER IS HANDED IS WHAT THE VERB GETS: a count and an X axis
    # that are not the defaults, through the procs a typed call and the dialog
    # reach
    set wm [pcall calc::winavg_scalar {v(ramp)} 0 2e-3 2 mid]
    set wn [pcall calc::winavg_scalar {v(ramp)} 0 2e-3 2 number]
    set at [pcall calc::around_scalar {v(sq)} 1e-3 0.3e-3 0.2e-3 time]
    set s2 [pcall calc::strobe_scalar {v(ramp)} 0.5e-3 1e-3 2]
    check {STF1b the wrappers hand on every argument: two windows against their middles (1 and 3 ms), a step and the time axis for around (0.8, 1.0, 1.2 ms), two samples for strobe} \
        [list [fld $wm n] [closel [fld $wm sweep] {1e-3 3e-3}] [fld $at n] [closel [fld $at sweep] {0.8e-3 1e-3 1.2e-3}] \
              [fld $s2 n] [closel [fld $s2 value] {0.5 1.5}]] {2 ok 3 ok 2 ok}
    check {STF1c an X of its own is declared exactly where the X is not the sweep's, and by its KIND: winavg against the window's number (number) and around against the distance from its centre (offset); not for winavg against the start or the middle, around against time, or strobe} \
        [list [fld $wn ownx] [fld $wn sweep] [dict exists $wm ownx] [dict exists $at ownx] [dict exists $s2 ownx] \
              [fld [pcall calc::around_scalar {v(sq)} 1e-3 0.3e-3 0.2e-3 offset] ownx]] \
        {number {1 2} 0 0 0 offset}
    foreach d [list $wm $wn $at $s2] { catch {calc::wave_dest_drop $d} }
    # THE TWO OLDER VERBS WITH THE SAME CASE (R420's second axis): the pulse
    # has three rising crossings, so two cycles, numbered 1 and 2
    set dn [pcall calc::dutyCycle_scalar {v(sq)} 0.5 0 0 number]
    set ds [pcall calc::dutyCycle_scalar {v(sq)} 0.5 0 0 start]
    set fn [pcall calc::frequency_scalar {v(sq)} 0.5 rising 0 0 number]
    set fm [pcall calc::frequency_scalar {v(sq)} 0.5 rising 0 0 mid]
    check {STF1e dutyCycle and frequency against the cycle's NUMBER declare an X of their own too, and against its start or middle they do not: the family's rule, not the new verbs' alone} \
        [list [fld $dn ownx] [fld $dn sweep] [dict exists $ds ownx] [fld $fn ownx] [fld $fn sweep] [dict exists $fm ownx]] \
        {number {1 2} 0 number {1 2} 0}
    foreach d [list $dn $ds $fn $fm] { catch {calc::wave_dest_drop $d} }
    # A WAVE THAT IS REFUSED AS AN OPERAND LEAVES NOTHING BEHIND.  The operand
    # is measured before it can be known that it answers a wave.
    set reg0 [ev_info]
    set leak {}
    foreach sub [list [list strobe {rpn v(ramp) t0 0.5e-3 period 1e-3 n {}}] \
                      [list winavg {rpn v(ramp) t0 0 dt 2e-3 n {} xaxis start}] \
                      [list around {rpn v(sq) tedge 1e-3 span 0.3e-3 step {} xaxis offset}]] {
        set r [pcall calc::et_sub_map "[calc::ix_marker 0] 2 *" [list $sub]]
        lappend leak [list [fld $r ok] [fld $r msg] [expr {[ev_info] eq $reg0}]]
    }
    # THE OTHER HALF OF THE DROP.  Clearing a database makes slot 0 the current
    # one; the user's slot has to be put back.  With a second result loaded
    # and current, the registry text (which says which slot is current) must
    # read as it did, and the next read must be of the user's result.
    catch {xschem raw read $uneven tran}
    set reg1 [ev_info]
    set r [pcall calc::et_sub_map "[calc::ix_marker 0] 2 *" [list [list strobe {rpn v(w) t0 0.5 period 1 n {}}]]]
    set after [ev_info]
    set stillw [fld [pcall calc::value {v(w)} 0.5] value]
    check {STF1d0 ...and the user's CURRENT result is still the current one after a refused wave operand: with a second result loaded and current the registry reads as it did, and the next read is of that result (the broken line is 1.0 at 0.5, which the first result does not hold)} \
        [list [fld $r ok] [expr {$after eq $reg1 ? {same} : {CHANGED}}] [expr {$reg1 ne $reg0 ? {two-results} : {ONE-RESULT}}] [close9 $stillw 1.0]] \
        {0 same two-results ok}
    catch {xschem raw clear}
    ev_load tran
    check {STF1d a wave verb used as an operand is refused, and its destination goes with the refusal: the registry is as it was after each of the three} \
        $leak [list [list 0 {Cannot evaluate: strobe gives a waveform here, so it cannot be part of an expression.} 1] \
                    [list 0 {Cannot evaluate: winavg gives a waveform here, so it cannot be part of an expression.} 1] \
                    [list 0 {Cannot evaluate: around gives a waveform here, so it cannot be part of an expression.} 1]]
    check {STF2 ...and the destination holds the X list in its X column and the values in its Y column, not the other way round} \
        $same {{ok ok} {ok ok} {ok ok}}
    set r [pcall calc::strobe_scalar {v(ramp)} 0.5e-3 1e-3 11]
    check {STF3 a refusal goes through the wrapper untouched: no destination is made for it and no shape is declared} \
        [list [fld $r ok] [dict exists $r db] [dict exists $r shape] [fld $r msg]] \
        [list 0 0 0 [calc::cross_msg sbrange {11 is at X 0.0105} {0 to 0.01}]]
    set sc {}
    foreach call [list {calc::strobe_pp {v(ramp)} 0.5e-3 1e-3 5} {calc::strobe_mean {v(ramp)} 0.5e-3 1e-3 5}] {
        set d [pcall {*}$call]
        lappend sc [list [lsort [dict keys $d]] [pcall calc::fn_sink $d]]
    }
    set skeys [lsort {ok absent value dataset dest msg}]
    check {STF4 strobe_pp and strobe_mean answer the family's scalar dict, which calc::fn_sink routes to the buffer} \
        $sc [list [list $skeys buffer] [list $skeys buffer]]
    check {STF5 no temporary column is left behind} [ev_leaked] {}
    catch {xschem raw clear}
    # the pure evaluator, which is what an ASE-L Outputs row is read by
    set before [ev_info]
    set kinds {}
    foreach t {{strobe(vt(ramp), 0.5m, 1m, 5)} {winavg(vt(ramp), 0, 2m)} {around(vt(sq), 1m, 0.3m)}
               {strobe_pp(vt(ramp), 0.5m, 1m, 5)} {strobe_mean(vt(ramp), 0.5m, 1m, 5)}} {
        lappend kinds [fld [ev $t] kind]
    }
    check {STF6 in an Outputs row the three answer a wave and the two a number; the wave's destination is cleared again, so the registry is as it was} \
        [list $kinds [expr {[ev_info] eq $before}]] {{wave wave wave scalar scalar} 1}
}

# =============================================================================
# STG -- the dialog's fields, the composed call, a typed call's arity, the
# signals a row reads
# =============================================================================
group STG {
    set kinds {}
    foreach v $FIVE {
        set k {}
        foreach f [pcall calc::fn_argspec $v] { lappend k [list [lindex $f 0] [lindex [lindex $f 2] 0] [lindex $f 3] [lindex $f 4]] }
        lappend kinds $k
    }
    set sb {{t0 real 1 {}} {period real 1 {}} {n int 0 {}}}
    check {STG1 the dialog's fields: the first X and the period (the window's start and width; the centre and the span) are required numbers; the count and the step are optional and blank; the X axis is a choice with a default} \
        $kinds [list $sb $sb $sb {{t0 real 1 {}} {dt real 1 {}} {n int 0 {}} {xaxis enum 0 start}} \
                    {{tedge real 1 {}} {span real 1 {}} {step real 0 {}} {xaxis enum 0 offset}}]
    set ::calc::argval(t0) 100.5u ; set ::calc::argval(period) 4u ; set ::calc::argval(n) {}
    set blank [pcall calc::arg_trouble [calc::fn_argspec strobe]]
    set ::calc::argval(n) some
    set word [pcall calc::arg_trouble [calc::fn_argspec strobe]]
    set ::calc::argval(n) 20 ; set ::calc::argval(period) {}
    set noper [pcall calc::arg_trouble [calc::fn_argspec strobe]]
    array unset ::calc::argval
    check {STG2 in the dialog the count may be left blank; a word in it and a blank period are refused} \
        [list $blank $word $noper] \
        [list {} [list [calc::arg_msg int Samples some]] [list [calc::arg_msg real Period {}]]]
    check {STG3 the composed call leaves out what says nothing: a blank count, a blank step, and an X axis still at its default; a count or a choice that was made is written, with the empty place before it kept} \
        [list [pcall calc::meas_compose strobe {rpn vt(a) t0 100.5u period 4u n {}}] \
              [pcall calc::meas_compose strobe_pp {rpn vt(a) t0 100.5u period 4u n 20}] \
              [pcall calc::meas_compose winavg {rpn vt(a) t0 0 dt 4u n {} xaxis start}] \
              [pcall calc::meas_compose winavg {rpn vt(a) t0 0 dt 4u n {} xaxis mid}] \
              [pcall calc::meas_compose winavg {rpn vt(a) t0 0 dt 4u n 20 xaxis start}] \
              [pcall calc::meas_compose around {rpn vt(a) tedge 1m span 200n step {} xaxis offset}] \
              [pcall calc::meas_compose around {rpn vt(a) tedge 1m span 200n step 5n xaxis offset}] \
              [pcall calc::meas_compose around {rpn vt(a) tedge 1m span 200n step {} xaxis time}]] \
        [list {strobe(vt(a), 100.5u, 4u)} {strobe_pp(vt(a), 100.5u, 4u, 20)} \
              {winavg(vt(a), 0, 4u)} {winavg(vt(a), 0, 4u, , mid)} {winavg(vt(a), 0, 4u, 20)} \
              {around(vt(a), 1m, 200n)} {around(vt(a), 1m, 200n, 5n)} {around(vt(a), 1m, 200n, , time)}]
    check {STG4 CONTROL: a NUMBER at the value a short call takes is still written (integBetween's dataset 0), and a choice of a verb whose call may not be short is written too (dutyCycle's X axis)} \
        [list [pcall calc::meas_compose integBetween {rpn vt(a) t0 1m t1 2m dataset 0}] \
              [pcall calc::meas_compose dutyCycle {rpn vt(a) level 0.5 cycle 0 dataset 0 xaxis start}]] \
        [list {integBetween(vt(a), 1m, 2m, 0)} {dutyCycle(vt(a), 0.5, 0, 0, start)}]
    check {STG5 a typed call may stop before the count (the step) and the X axis, and no earlier; the sentence gives the range} \
        [list [pcall calc::meas_arity strobe] [pcall calc::meas_arity strobe_mean] [pcall calc::meas_arity winavg] [pcall calc::meas_arity around] \
              [msg {strobe_mean(vt(ramp), 0.5m)}] [msg {winavg(vt(ramp), 0)}] [msg {around(vt(sq), 1m, 0.3m, 50u, time, 0)}] \
              [pcall calc::meas_vals strobe {w 1 2}] [pcall calc::meas_vals winavg {w 1 2}] [pcall calc::meas_vals around {w 1 2 3}]] \
        [list {3 to 4} {3 to 4} {3 to 5} {3 to 5} \
              {strobe_mean takes 3 to 4 arguments.} {winavg takes 3 to 5 arguments.} {around takes 3 to 5 arguments.} \
              {rpn w t0 1 period 2 n {}} {rpn w t0 1 dt 2 n {} xaxis start} {rpn w tedge 1 span 2 step 3 xaxis offset}]
    check {STG6 a typed call's own faults are named before any read: a count that is a fraction, an X axis that is no choice, a period that is a word} \
        [list [msg {strobe_pp(vt(ramp), 0.5m, 1m, 2.5)}] [msg {winavg(vt(ramp), 0, 2m, , end)}] [msg {strobe(vt(ramp), 0.5m, soon)}]] \
        [list [calc::meas_msg fields strobe_pp [calc::arg_msg int Samples 2.5]] \
              [calc::meas_msg fields winavg [calc::arg_msg enum {X axis} {start, mid, number}]] \
              [calc::meas_msg fields strobe [calc::arg_msg real Period soon]]]
    check {STG7 the signals an Outputs row reads, for the save list: the wave's, and those of a measurement in the first X} \
        [lsort [pcall calc::eval_text_signals {strobe_pp(vt(a1), cross(vt(clk), 0.9, 1, rising) + 1u, 4u)}]] \
        {v(a1) v(clk)}
    check {STG7b a CHOICE written blank in a typed call is the choice left out, as the composer reads it: the X axis of winavg and of around; a blank count and a blank step before it are taken as before; a NUMBER written blank where the spec gives a default is still refused (integBetween's dataset)} \
        [list [pcall calc::meas_vals winavg {w 0 2m 3 {}}] [pcall calc::meas_vals around {w 1m 0.3m 50u {}}] \
              [fld [ev {winavg(vt(ramp), 0, 2m, 3, )}] kind] [fld [ev {around(vt(sq), 1m, 0.3m, , )}] kind] \
              [msg {integBetween(vt(ramp), 1m, 2m, )}]] \
        [list {rpn w t0 0 dt 2m n 3 xaxis start} {rpn w tedge 1m span 0.3m step 50u xaxis offset} wave wave \
              {integBetween: Dataset must be a whole number ().}]
    check {STG8 ...and that list is not empty, and a signal with no analysis in the wave is refused as for any measurement} \
        [list [expr {[llength [pcall calc::eval_text_signals {strobe_pp(vt(a1), 1u, 4u)}]] > 0}] \
              [expr {[msg {strobe_pp(v(ramp), 0.5m, 1m, 5)}] eq [msg {value(v(ramp), 1m)}]}] \
              [expr {[msg {value(v(ramp), 1m)}] ne {}}]] {1 1 1}
}

# =============================================================================
# STH -- a sweep that runs DOWNWARD and holds one X twice: the two identities
# hold there too, and by the FILE's sample
# =============================================================================
group STH {
    ev_load dc $dcdbl
    set s [pcall calc::strobe {v(a)} 0 1]
    set ref {}
    for {set k 0} {$k < 6} {incr k} {
        lappend ref [fld [pcall calc::value {v(a)} [expr {0 + $k * 1.0}]] value]
    }
    check {STH1 on the downward sweep strobe(a, 0, 1) is value(a, k) six times over, character for character: at the three X the file holds twice both read the file's FIRST sample (0, 4, 8), not the second (-5, 40, 80)} \
        [list [fld $s ok] [expr {[fld $s value] eq $ref}] [fld $s value]] \
        [list 1 1 {0 2 4 6 8 10}]
    catch {xschem raw clear}
    # THE LAST DIGIT.  On the file whose numbers are not round in binary, a line
    # drawn from the lower sample up and one drawn from the upper sample down
    # differ in their last digit, and so do a sum taken upward and one taken in
    # the file's order.  value and integBetween work in the file's order.
    ev_load dc $dcrough
    set s2 [pcall calc::strobe {v(a)} 0.13 0.37 13]
    set ref {} ; set up {}
    for {set k 0} {$k < 13} {incr k} {
        set x [expr {0.13 + $k * 0.37}]
        lappend ref [fld [pcall calc::value {v(a)} $x] value]
        lappend up [lindex [pcall calc::grid_value [lreverse $RX] [lreverse $RY] $x 0] 1]
    }
    check {STH2 ...and between samples too, to the LAST digit: thirteen samples from 0.13 every 0.37 on a downward sweep whose numbers are not round are value's, character for character -- and that is a claim with content: the same thirteen lines drawn from the lower sample up are not all the same characters} \
        [list [fld $s2 ok] [expr {[fld $s2 value] eq $ref}] [llength $ref] [expr {$up ne $ref ? {differs} : {THE-SAME-EITHER-WAY}}]] \
        {1 1 13 differs}
    set w [pcall calc::winavg {v(a)} 0.13 0.61 7]
    set ref {} ; set up {}
    for {set k 0} {$k < 7} {incr k} {
        set a [expr {0.13 + $k * 0.61}]
        set b [expr {0.13 + ($k + 1) * 0.61}]
        lappend ref [expr {[fld [pcall calc::integBetween {v(a)} $a $b] value] / ($b - $a)}]
        lappend up [expr {[lindex [pcall calc::area_between [lreverse $RX] [lreverse $RY] $a $b] 1] / ($b - $a)}]
    }
    check {STH3 winavg(a, 0.13, 0.61, 7) is integBetween(a, a, b)/(b - a) seven times over, character for character, on that sweep -- and the same areas summed upward are not all the same characters} \
        [list [fld $w ok] [expr {[fld $w value] eq $ref}] [llength $ref] [expr {$up ne $ref ? {differs} : {THE-SAME-EITHER-WAY}}]] \
        {1 1 7 differs}
    ev_load dc $dcdbl
    set ar [pcall calc::around {v(a)} 2 2 1 time]
    set ref {}
    foreach x {0 1 2 3 4} { lappend ref [fld [pcall calc::value {v(a)} $x] value] }
    catch {xschem raw clear}
    ev_load dc $dcrough
    # 2.5 +/- 1.37: both ends (1.13 and 3.87) fall between samples
    set ae [pcall calc::around {v(a)} 2.5 1.37 {} time]
    set ea [fld [pcall calc::value {v(a)} [lindex [fld $ae sweep] 0]] value]
    set eb [fld [pcall calc::value {v(a)} [lindex [fld $ae sweep] end]] value]
    # ...and 2.6 +/- 1.43, whose START (1.17) is the end where the direction
    # of the line shows in the last digit
    set af [pcall calc::around {v(a)} 2.6 1.43 {} time]
    set fa [fld [pcall calc::value {v(a)} [lindex [fld $af sweep] 0]] value]
    set fb [fld [pcall calc::value {v(a)} [lindex [fld $af sweep] end]] value]
    check {STH3b around reads the downward sweep as value does too: its step grid at 0, 1, 2, 3, 4 answers the file's first sample at each X written twice (0 2 4 6 8), and the interpolated ends of two windows on the rough sweep (one whose end, one whose start shows the direction of the line in its last digit) are value's, character for character} \
        [list [expr {[fld $ar value] eq $ref}] [fld $ar value] \
              [expr {[lindex [fld $ae value] 0] eq $ea}] [expr {[lindex [fld $ae value] end] eq $eb}] \
              [expr {[lindex [fld $af value] 0] eq $fa}] [expr {[lindex [fld $af value] end] eq $fb}] \
              [closel [list [lindex [fld $ae sweep] 0] [lindex [fld $ae sweep] end]] {1.13 3.87}]] \
        {1 {0 2 4 6 8} 1 1 1 1 ok}
    catch {xschem raw clear}
    check {STH4 the same through the evaluator an Outputs row uses: the mean of those six samples is 5, where the other sample of each pair would make it 22.17} \
        [list [close9 [val {strobe_mean(vs(a), 0, 1)} $dcdbl] 5.0] [close9 [val {strobe_pp(vs(a), 0, 1)} $dcdbl] 10.0]] {ok ok}
}

# =============================================================================
# STI -- a sweep that turns back, and a value that is not a number
# =============================================================================
group STI {
    ev_load tran $folded
    check {STI1 a sweep that turns back on itself is refused by each of the five, naming the X it turned at: one X would name two places} \
        [list [fld [pcall calc::strobe {v(w)} 0.5 1 3] msg] [fld [pcall calc::strobe_pp {v(w)} 0.5 1 3] msg] \
              [fld [pcall calc::strobe_mean {v(w)} 0.5 1 3] msg] [fld [pcall calc::winavg {v(w)} 0 1 2] msg] \
              [fld [pcall calc::around {v(w)} 1 0.5] msg]] \
        [list {Strobe: the sweep turns back on itself, so one X names two places (2.0).} \
              {Strobe: the sweep turns back on itself, so one X names two places (2.0).} \
              {Strobe: the sweep turns back on itself, so one X names two places (2.0).} \
              {Window average: the sweep turns back on itself, so two X values do not bound one span (2.0).} \
              {Around: the sweep turns back on itself, so one X names two places (2.0).}]
    catch {xschem raw clear}
    ev_load tran $wnan
    # the wave is 0 10 nan 30 40 at 0 1 2 3 4
    check {STI2 a sample that is not a number is an ABSENCE where it is read and nothing where it is not: a strobe at 0.5 answers 5, at 2 (the sample) and at 1.5 (the line into it) it is absent and names the X; a window over 0..1 averages 5 and one that touches the sample is absent and named; around is absent at the sample itself (its own samples, 1 to 3) and at the first point of a step grid whose line runs into it (1.5)} \
        [list [fld [pcall calc::strobe {v(w)} 0.5 1 1] value] \
              [list [fld [pcall calc::strobe {v(w)} 2 1 1] ok] [fld [pcall calc::strobe {v(w)} 2 1 1] absent] [fld [pcall calc::strobe {v(w)} 2 1 1] msg]] \
              [fld [pcall calc::strobe_pp {v(w)} 1.5 1 1] msg] \
              [fld [pcall calc::winavg {v(w)} 0 1 1] value] [fld [pcall calc::winavg {v(w)} 0 1 2] msg] \
              [fld [pcall calc::around {v(w)} 0.5 0.4] ok] [fld [pcall calc::around {v(w)} 2 1] msg] \
              [fld [pcall calc::around {v(w)} 2 0.5 0.5] msg]] \
        [list 5.0 {0 1 {Strobe: there is no finite value to read at X 2.}} \
              {Strobe: there is no finite value to read at X 1.5.} \
              5.0 {Window average: there is no finite value somewhere in window 2.} \
              1 {Around: there is no finite value to read at X 2.} \
              {Around: there is no finite value to read at X 1.5.}]
    catch {xschem raw clear}
    ev_load tran $xnan
    check {STI3 a sweep whose own X holds a value that is not a number is not read at all, and the sentence says it is the X} \
        [list [fld [pcall calc::strobe {v(w)} 0.5 1 1] msg] [fld [pcall calc::winavg {v(w)} 0 1 1] msg] \
              [fld [pcall calc::around {v(w)} 0.5 0.4] msg]] \
        [list {Strobe: the sweep's own X holds a value that is not a finite number.} \
              {Window average: the sweep's own X holds a value that is not a finite number.} \
              {Around: the sweep's own X holds a value that is not a finite number.}]
    catch {xschem raw clear}
}

# =============================================================================
# STJ -- the most points, at a size a fixture of a hundred samples can reach
# =============================================================================
# calc::grid_max is replaced by 5 for this band and given back, which the last
# row asserts: the limit is the proc's answer, wherever it is asked.
group STJ {
    ev_load tran
    set kept [expr {[llength [info commands ::st_keep_max]] == 0}]
    rename ::calc::grid_max ::st_keep_max
    proc ::calc::grid_max {} { return 5 }
    set rc [catch {
        set jw  [fld [pcall calc::winavg {v(ramp)} 0 1e-3] msg]
        set jw6 [fld [pcall calc::winavg {v(ramp)} 0 1e-3 6] msg]
        set jw5 [fld [pcall calc::winavg {v(ramp)} 0 1e-3 5] ok]
        set ja7 [fld [pcall calc::around {v(sq)} 1e-3 0.3e-3] msg]
        set ja5 [llength [fld [pcall calc::around {v(sq)} 1e-3 0.2e-3] value]]
        set jc  [fld [pcall calc::around {v(ramp)} 5e-3 0.26e-3] msg]
        # a step grid counted AFTER the cut at the sweep's end: centred on the
        # end, span 1 s, a step of 2.5 ms leaves 10, 7.5, 5, 2.5 and 0 ms
        set js5 [llength [fld [pcall calc::around {v(ramp)} 10e-3 1 2.5e-3 time] value]]
        set js  [fld [pcall calc::around {v(ramp)} 10e-3 1 1e-3 time] msg]
        set jsb [fld [pcall calc::strobe_pp {v(ramp)} 0 1e-3] msg]
    } e]
    catch {rename ::calc::grid_max {}}
    catch {rename ::st_keep_max ::calc::grid_max}
    check {STJ0 the band ran to its end with the limit at 5} [list $kept $rc] {1 0}
    check {STJ1 winavg: ten windows to the end of the sweep are refused as more than the most, six typed are refused as asked for, five are answered} \
        [list $jw $jw6 $jw5] \
        [list {Window average: to the end of the sweep that is more than 5 windows, the most there may be; give a count, or wider windows.} \
              {Window average: 6 windows were asked for and the most is 5.} 1]
    check {STJ2 around with no step counts the POINTS it would answer: the seven samples from 0.7 to 1.3 ms are refused as seven, and the five from 0.8 to 1.2 ms are answered -- a window that starts on a sample counts that sample once; a window whose ends fall between samples holds five samples and its two interpolated ends, seven points} \
        [list $ja7 $ja5 $jc] \
        [list {Around: that window holds 7 points of the wave and the most is 5; give a shorter span, or a step.} 5 \
              {Around: that window holds 7 points of the wave and the most is 5; give a shorter span, or a step.}]
    check {STJ3 around with a step counts the points left AFTER the window is cut at the sweep's end: five are answered though the span would hold hundreds, eleven are refused with that count} \
        [list $js5 $js] \
        [list 5 {Around: that is 11 points and the most is 5; give a shorter span, or a longer step.}]
    check {STJ4 ...and strobe, to the end of the sweep: eleven samples} \
        $jsb {Strobe: to the end of the sweep that is more than 5 samples, the most there may be; give a count, or a longer period.}
    check {STJ5 the limit is given back} [pcall calc::grid_max] 20000
    catch {xschem raw clear}
}

# =============================================================================
# STZ -- nothing is left behind
# =============================================================================
group STZ {
    check {STZ the registry is empty after every band and no band was abandoned} \
        [list [ev_info] $::abortnames] {{} {}}
}

catch {test_scratch_drop $scratch}
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
