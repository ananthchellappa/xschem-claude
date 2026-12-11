# tests/headless/test_wave_wheel_two_scales_2187.tcl -- issue 2187: in the
# Waveforms window a wheel notch or an arrow key on a sub-window that holds a
# logarithmic and a linear strip steps the POINTED strip and hands its X window
# to the strips that were WITH it (on its span before the step), each in its
# own scale; every other strip steps by itself.
#
# The user's card
# (`in-the-waveforms-window-the-wheel-and-the-arrow-keys-step-each-strip-by-itself`,
# answered `build`): "Step the pointed strip and hand its window to the others.
# Where the window holds two scales; strips of one scale, and Shared X on, as
# now; the undo step of a Ctrl-wheel notch kept."
#
# Issue    doc/claude/issues/2187-*.md
# Code     src/wave_viewer.tcl wviewer::x_step_hands, wviewer::x_handed,
#          wviewer::x_with, wviewer::x_withs, wviewer::x_one_window,
#          wviewer::x_with_tol, wviewer::strip_results, wviewer::x_low,
#          wviewer::wheel_zoom, wviewer::pan_x
# Fixture  tests/headless/wave_xy_lib.tcl (its header)
#
# Bands (both arms)
#   K2187-A  the PURE questions: where the rule holds (two scales, and the
#            rebuild not handing the first strip's window to the others); a
#            window as another strip stores the same span, and a logarithmic
#            strip's lowest point; which strips are WITH the pointed one, the
#            tolerance of that, a strip of another result
# Bands (display arm only)
#   K2187-1  the card's steps: three strips, the third on Log X, Shared X off,
#            a right-button box; one Shift-wheel notch with the pointer on a
#            linear strip and on the logarithmic one
#   K2187-2  the keys Left and Right
#   K2187-3  one Ctrl-wheel notch, in and out; ten in and ten out
#   K2187-4  the X-only zoom (Ctrl-Shift-wheel), and the zoom key
#   K2187-5  one `u` after a Ctrl-wheel notch puts every strip back, `U` gives
#            it again; a burst of notches is one step
#   K2187-6  Shared X on and the FIRST strip of the user's own kind (an AC
#            result whose first strip is put on Linear X)
#   K2187-7  AS BEFORE: strips of one scale; Shared X on with the plain strips
#            first (the first strip's own step is every strip's)
#   K2187-8  a zoom out on a linear strip that passes time zero: the
#            logarithmic strip begins at the run's lowest positive time and
#            ends where the linear strips end, nothing is said
#   K2187-9  a second sub-window is not moved by a notch in the first
#   K2187-10 a strip on another span before the notch is not handed the
#            pointed strip's: it moves by its own step
#   K2187-11 a noise result on a strip of its own beside two time strips
#            (issue 2073's door): never handed a time window, never hands
#            hertz, the pointer on either side
#   K2187-12 a window typed in Graph > Axes... for one strip is carried along
#            by its own step, on either scale; `u` after a Ctrl-wheel notch
#   K2187-13 the pointer over a strip with no trace: the strips with curves
#            step by themselves and stay on the run
#   K2187-14 round trips from the FULL VIEW of a transient end with the Log X
#            strip on its start; the start of a plot counts as `with`
#   K2187-15 the lowest positive time that is kept is the loaded data's, also
#            when a run rewrites the file before the viewer reads it
#   K2187-16 windows the ENGINE wrote with eight figures (a narrow box; a box,
#            ten notches, a middle-button drag): the Log X strip is still with
#            the linear ones, the pointer on either
#   K2187-17 a lower end above zero is handed as it is (a noise result, keys
#            Left to 500 Hz under a sweep from 1 kHz)
#   K2187-18 thirty keys Left past the first time step and thirty Right: the
#            linear strips come back, the Log X strip is left behind (a Limit)
#   K2187-19 the lowest positive X from the front equals the walk's
#   K2187-20 `u` after a notch that handed its window; a key is no undo step
#   K2187-21 a Log X strip typed apart is back on its window after a pan past
#            the start of the data and back
#   K2187-22 two linear strips typed apart far out in time stay apart
# Band (display arm with the session log on: --logdir)
#   K2187-L  the line of a Ctrl-wheel notch, given again, ends on the same
#            windows
#
# The clock of a zoom burst is this suite's own (wviewer::zoom_clock): no row
# waits for the real one.
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_wave_wheel_two_scales_2187
#   tests/headless/run_suites.sh test_wave_wheel_two_scales_2187
#   tests/headless/run_suites.sh --logdir test_wave_wheel_two_scales_2187

source [file join [file dirname [info script]] scratch.tcl]
set scratch [test_scratch wave_wheel_two_scales_2187]
source [file join [file dirname [info script]] wave_xy_lib.tcl]
set ::autosave_backup 0

## the X window of strip gi as its rect holds it (powers on a logarithmic X)
proc k_raw {key gi} {
    if {[catch {
        xschem new_schematic switch [ms_drw $key]
        set r [list [xschem getprop rect 2 $gi x1] [xschem getprop rect 2 $gi x2]]
    } e]} { return ERR:$e }
    return $r
}
proc k_raws {key} { set o {} ; set i -1 ; foreach lg [ms_logs $key] { incr i ; lappend o [k_raw $key $i] } ; return $o }
## a window `w` of a strip whose X is logarithmic (`lg`) or linear, as VALUES
proc k_span {w lg} {
    set o {}
    foreach v $w {
        if {![string is double -strict $v]} { return "NOT-A-NUMBER:$w" }
        lappend o [expr {$lg ? pow(10.0, $v) : double($v)}]
    }
    return $o
}
proc k_spans {key} {
    set o {} ; set i -1
    foreach lg [ms_logs $key] { incr i ; lappend o [k_span [k_raw $key $i] $lg] }
    return $o
}
## 1 when two spans are one span: each end within a hundred-thousandth of its
## size (a rect keeps eight figures of an end)
proc k_same {a b} {
    if {[llength $a] != 2 || [llength $b] != 2} { return 0 }
    foreach x $a y $b {
        if {![string is double -strict $x] || ![string is double -strict $y]} { return 0 }
        if {abs($x - $y) > 1e-5 * (abs($x) + abs($y))} { return 0 }
    }
    return 1
}
proc k_agree {spans ref} { return [lmap s $spans {k_same $s $ref}] }
## the worst |a-b| / (|a|+|b|) of an end of any strip against strip `ref`'s,
## in per cent (the measure of issue 2141's table)
proc k_worst {spans ref} {
    set sr [lindex $spans $ref]
    set worst 0.0
    foreach s $spans {
        foreach a $s b $sr {
            if {![string is double -strict $a] || ![string is double -strict $b]} { return BAD }
            set d [expr {abs($a) + abs($b)}]
            if {$d == 0} { continue }
            set m [expr {100.0 * abs($a - $b) / $d}]
            if {$m > $worst} { set worst $m }
        }
    }
    return [format %.3g $worst]
}
## a pixel inside the plot box of strip gi
proc k_pt {key gi {fx 0.4} {fy 0.5}} {
    set b {}
    for {set i 0} {$i < 200} {incr i} {
        set b [ms_box $key $gi]
        if {[llength $b] == 4} { break }
        update ; after 20
    }
    if {[llength $b] != 4} { return {} }
    lassign $b x1 y1 x2 y2
    return [list [expr {$x1 + int(($x2 - $x1) * $fx)}] [expr {$y1 + int(($y2 - $y1) * $fy)}]]
}
## a right-button box in strip gi from the fraction fa to fb of its width
proc k_box {key gi fa fb} {
    lassign [k_pt $key $gi $fa 0.75] pa ya
    lassign [k_pt $key $gi $fb 0.4] pb yb
    if {$pa eq {} || $pb eq {}} { return NOBOX }
    ms_ev $key <Motion> -x $pa -y $ya -state 0
    ms_ev $key <ButtonPress-3> -x $pa -y $ya -state 0
    ms_ev $key <B3-Motion> -x [expr {($pa + $pb) / 2}] -y [expr {($ya + $yb) / 2}] -state 1024
    ms_ev $key <B3-Motion> -x $pb -y $yb -state 1024
    ms_ev $key <ButtonRelease-3> -x $pb -y $yb -state 1024
    ms_ctx $key
    return ok
}
## `n` wheel notches with the pointer in strip gi: btn 4 is up (in), 5 down
## (out); state 1 Shift, 4 Ctrl, 5 Ctrl-Shift. `gap` is what the suite's clock
## moves between two notches, in milliseconds
proc k_wheel {key gi btn state {n 1} {gap 10000}} {
    lassign [k_pt $key $gi] px py
    if {$px eq {}} { return NOBOX }
    ms_ev $key <Motion> -x $px -y $py -state 0
    for {set i 0} {$i < $n} {incr i} {
        incr ::k_clock $gap
        ms_ev $key <ButtonPress-$btn> -x $px -y $py -state $state
        ms_ev $key <ButtonRelease-$btn> -x $px -y $py -state $state
    }
    ms_ctx $key
    return ok
}
## a key with the pointer in strip gi, the keyboard on the plot first
proc k_key {key gi sym} {
    lassign [k_pt $key $gi] px py
    if {$px eq {}} { return NOBOX }
    if {![ms_focus $key]} { return NOFOCUS }
    incr ::k_clock 10000
    ms_ev $key <Motion> -x $px -y $py -state 0
    ms_ev $key <KeyPress-$sym> -x $px -y $py
    ms_ev $key <KeyRelease-$sym> -x $px -y $py
    ms_ctx $key
    return ok
}
## what the Command window is told while `script` runs
proc k_said {script} {
    set ::k_lines {}
    rename ::wviewer::echo ::wviewer::echo_k2187
    proc ::wviewer::echo {args} { lappend ::k_lines [lindex $args 0] ; return }
    catch {uplevel 1 $script}
    rename ::wviewer::echo {}
    rename ::wviewer::echo_k2187 ::wviewer::echo
    return $::k_lines
}
## the card's start: three strips of a transient, the third on Log X, a box
## on the first strip (every strip on one span, above zero)
proc k_three {sub {shared 0}} {
    set key [ms_three $sub]
    if {$shared} { ms_shared $key 1 }
    k_box $key 0 0.3 0.6
    pcall wviewer::clear_history $key
    return $key
}
## a measured figure: printed, and kept in the file K2187_NOTES names when a
## probe asks for it (run_suites.sh shows verdict lines alone)
proc k_note {text} {
    puts "note: $text"
    if {[info exists ::env(K2187_NOTES)] && $::env(K2187_NOTES) ne {}} {
        catch {set f [open $::env(K2187_NOTES) a] ; puts $f $text ; close $f}
    }
}
## the window `w` {lo hi} moved by the share k of its span / zoomed by f about a
proc k_pan {w k} { lassign $w lo hi ; set d [expr {$k * ($hi - $lo)}] ; return [list [expr {$lo + $d}] [expr {$hi + $d}]] }

## one gesture by its short name, the pointer in strip gi at the share fx of
## its width: SW Shift-wheel, CW Ctrl-wheel (+ up, - down), the keys Right,
## Left, Z, Ctrl-z (Cz), View > Zoom In / Zoom Out (MI, MO)
proc k_g {key gi g {fx 0.4}} {
    lassign [k_pt $key $gi $fx] px py
    if {$px eq {}} { return NOBOX }
    ## the keyboard on the plot FIRST: taking it moves the pointer, and a key
    ## steps the strip the pointer was last over
    if {$g in {Right Left Z Cz} && ![ms_focus $key]} { return NOFOCUS }
    incr ::k_clock 10000
    ms_ev $key <Motion> -x $px -y $py -state 0
    switch -- $g {
        SW+ - SW- - CW+ - CW- {
            set btn [expr {[string index $g 2] eq {+} ? 4 : 5}]
            set st [expr {[string index $g 0] eq {S} ? 1 : 4}]
            ms_ev $key <ButtonPress-$btn> -x $px -y $py -state $st
            ms_ev $key <ButtonRelease-$btn> -x $px -y $py -state $st
        }
        Right - Left - Z - Cz {
            lassign [dict get {Right {Right 0} Left {Left 0} Z {Z 1} Cz {z 4}} $g] sym st
            ms_ev $key <KeyPress-$sym> -x $px -y $py -state $st
            ms_ev $key <KeyRelease-$sym> -x $px -y $py -state $st
        }
        MI - MO {
            set m [wviewer::window_for $key].wvmenubar.view
            set label [expr {$g eq {MI} ? {Zoom In} : {Zoom Out}}]
            set hit 0
            for {set i 0} {$i <= [$m index end]} {incr i} {
                if {[$m type $i] in {separator tearoff}} { continue }
                if {[$m entrycget $i -label] eq $label} { $m invoke $i ; update ; set hit 1 ; break }
            }
            if {!$hit} { return NOENTRY }
        }
        default { return NOGESTURE }
    }
    ms_ctx $key
    return ok
}
## a transient of 10 ns on one strip for each entry of `logs`, the strips
## named 1 there put on Log X by the axis menu; nothing zoomed (the full view)
proc k_tran {sub logs} {
    set key [ms_session $sub tbms]
    ms_both $::ms_raw 1.0
    pcall wviewer::open $key
    ms_ready $key
    pcall wviewer::attach_raw $key $::ms_raw tran
    pcall wviewer::add_trace $key 0 v(a)
    for {set i 1} {$i < [llength $logs]} {incr i} {
        pcall wviewer::add_graph $key
        pcall wviewer::add_trace $key $i v(b)
    }
    update
    set i -1
    foreach lg $logs { incr i ; if {$lg} { ms_axis $key $i {Log X} ; update } }
    pcall wviewer::clear_history $key
    return $key
}
## a noise result of 10^d1 Hz to 10^d2 Hz, as the simulator writes one
proc k_noise_file {path d1 d2} {
    set f [open $path w] ; fconfigure $f -translation binary ; set np 21
    puts -nonewline $f "Title: k2187 fixture\nDate: Tue Dec  8 00:00:00  2026\nPlotname: Noise Spectral Density Curves\nFlags: real\nNo. Variables: 3\nNo. Points: $np\nVariables:\n\t0\tfrequency\tfrequency\n\t1\tonoise_spectrum\tvoltage-density\n\t2\tinoise_spectrum\tvoltage-density\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set fr [expr {pow(10.0, $d1 + ($d2 - $d1) * $i / ($np - 1.0))}]
        set m [expr {1e-6 / (1.0 + $i)}]
        puts -nonewline $f [binary format q3 [list $fr $m [expr {2 * $m}]]]
    }
    close $f
}
## issue 2073's door: a transient of 10 ns on two strips and a noise result of
## 1 kHz to 100 kHz read beside it, its spectrum on a third strip of its own
proc k_other {sub} {
    set key [ms_session $sub tbms]
    ms_tran $::ms_raw 10e-9 1.0
    set nf [file join [file dirname $::ms_raw] beside_noise.raw]
    k_noise_file $nf 3 5
    pcall wviewer::open $key ; ms_ready $key
    pcall wviewer::attach_raw $key $::ms_raw tran
    pcall wviewer::add_trace $key 0 v(a)
    pcall wviewer::add_graph $key
    pcall wviewer::add_trace $key 1 v(b)
    pcall xschem new_schematic switch [ms_drw $key]
    pcall xschem raw read $nf noise
    foreach d [dict get [wviewer::rawinfo_parse [xschem raw info]] dbs] {
        if {[dict get $d type] eq {tran}} { pcall xschem raw switch [dict get $d idx] }
    }
    pcall wviewer::add_graph $key
    pcall wviewer::add_trace $key 2 onoise_spectrum
    update
    pcall wviewer::clear_history $key
    return $key
}

## how far the strips are from strip `ref`'s span, as a share of that strip's
## WINDOW (the worst end of any strip): what the eye sees at any zoom. A
## thousandth is a pixel of a plot a thousand pixels wide.
proc k_off {spans ref} {
    set sr [lindex $spans $ref]
    lassign $sr lo hi
    if {![string is double -strict $lo] || ![string is double -strict $hi] || $hi == $lo} { return BAD }
    set worst 0.0
    foreach sp $spans {
        foreach a $sp b $sr {
            if {![string is double -strict $a]} { return BAD }
            set m [expr {abs($a - $b) / abs($hi - $lo)}]
            if {$m > $worst} { set worst $m }
        }
    }
    return $worst
}
## 1 when every strip is on strip `ref`'s span to 0.15 of a thousandth of the
## window (the engine's eight figures leave up to 0.07; one Shift-wheel notch
## of a strip that steps by itself at these boxes 0.36 and more)
proc k_tight {key ref} { set o [k_off [k_spans $key] $ref] ; return [expr {[string is double -strict $o] && $o < 1.5e-4 ? 1 : "OFF:$o"}] }
## a middle-button drag of dx pixels in strip gi
proc k_pan2 {key gi dx} {
    lassign [k_pt $key $gi 0.5] px py
    if {$px eq {}} { return NOBOX }
    ms_ev $key <Motion> -x $px -y $py -state 0
    ms_ev $key <ButtonPress-2> -x $px -y $py -state 0
    ms_ev $key <B2-Motion> -x [expr {$px + $dx / 2}] -y $py -state 512
    ms_ev $key <B2-Motion> -x [expr {$px + $dx}] -y $py -state 512
    ms_ev $key <ButtonRelease-2> -x [expr {$px + $dx}] -y $py -state 512
    ms_ctx $key
    return ok
}
## a results file of "transient" data sets, one for each list of X values in
## `sets` (v(a) rises, v(b) falls), as a stepped run writes them
proc k_x_file {path sets} {
    set f [open $path w] ; fconfigure $f -translation binary
    foreach xs $sets {
        set np [llength $xs]
        puts -nonewline $f "Title: k2187 fixture\nDate: Mon Dec  7 00:00:00  2026\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: 3\nNo. Points: $np\nVariables:\n\t0\ttime\ttime\n\t1\tv(a)\tvoltage\n\t2\tv(b)\tvoltage\nBinary:\n"
        set i 0
        foreach x $xs { set a [expr {$i / ($np - 1.0)}] ; puts -nonewline $f [binary format q3 [list $x $a [expr {1.0 - $a}]]] ; incr i }
    }
    close $f
}
proc k_ramp {from to np} { set o {} ; for {set i 0} {$i < $np} {incr i} { lappend o [expr {$from + ($to - $from) * $i / ($np - 1.0)}] } ; return $o }

set ::k_new [expr {[info commands ::wviewer::x_step_hands] ne {} && [info commands ::wviewer::x_handed] ne {}}]

group K2187-A {
    set L {logx 0} ; set G {logx 1}
    set LU {logx 0 xkindby user} ; set GU {logx 1 xkindby user}
    check "K2187-A WHERE THE RULE HOLDS (wviewer::x_step_hands): strips of ONE scale: not (each steps as before); a logarithmic strip beside linear ones with Shared X off: it holds; with Shared X on and the plain strips first: not (the rebuild already hands the first strip's window to the others); with Shared X on and the first strip of the user's own kind beside plain strips: it holds" \
        [list [pcall wviewer::x_step_hands [list $L $L $L] 0 2 0] [pcall wviewer::x_step_hands [list $G $G] 0 1 1] \
              [pcall wviewer::x_step_hands [list $L $L $GU] 0 2 0] [pcall wviewer::x_step_hands [list $L $L $GU] 0 2 1] \
              [pcall wviewer::x_step_hands [list $LU $G $G] 0 2 1] [pcall wviewer::x_step_hands [list $LU $G $G] 0 2 0]] {0 0 1 0 1 1}
    check "K2187-A ...asked of the strips of ONE sub-window alone: two linear strips in a tab whose other sub-window holds a logarithmic one: not" \
        [list [pcall wviewer::x_step_hands [list $L $L $GU] 0 1 0] [pcall wviewer::x_step_hands [list $L $L $GU] 1 2 0]] {0 1}
    set r [pcall wviewer::x_handed [list $L $L $G] 0 2 {3e-9 6e-9}]
    check "K2187-A A WINDOW AS ANOTHER STRIP STORES THE SAME SPAN (wviewer::x_handed): 3 ns to 6 ns of a linear strip is the powers on the logarithmic one, and the numbers on a linear one" \
        [list [k_same [k_span $r 1] {3e-9 6e-9}] [pcall wviewer::x_handed [list $L $L $G] 0 1 {3e-9 6e-9}]] {1 {3e-9 6e-9}}
    check "K2187-A ...powers of the logarithmic strip are the values on a linear one" \
        [k_same [pcall wviewer::x_handed [list $L $L $G] 2 0 {-9 -8}] {1e-9 1e-8}] 1
    check "K2187-A ...A SPAN THAT REACHES ZERO HAS NO PLACE ON A LOGARITHMIC STRIP: nothing is handed (the strip stands on its window); powers no number holds are handed to no linear strip; no window to hand: nothing" \
        [list [pcall wviewer::x_handed [list $L $L $G] 0 2 {0 6e-9}] [pcall wviewer::x_handed [list $L $L $G] 0 2 {-1e-9 6e-9}] \
              [pcall wviewer::x_handed [list $L $L $G] 2 0 {400 401}] [pcall wviewer::x_handed [list $L $L $G] 0 2 {}]] {{} {} {} {}}
    ## the second reading (rulings R1 and R2)
    set low 2.5e-10
    set o {}
    foreach w {{0 6e-9} {-1e-9 6e-9} {1e-25 6e-9} {-4e-26 6e-9}} {
        lappend o [k_same [k_span [pcall wviewer::x_handed [list $L $L $G] 0 2 $w $low] 1] {2.5e-10 6e-9}]
    }
    check "K2187-A ONLY AN END WITH NO PLACE ON A LOG SCALE IS REPLACED (wviewer::x_handed with the lowest positive X, 0.25 ns here; wviewer::x_no_log_place): a linear window that begins at zero, below zero, or at dust (closer to zero than a billionth of its width) is handed as 0.25 ns to its own upper end; EVERY OTHER lower end is handed as it is, also one below the lowest point (0.1 ns); a window with no place that ends at or below the lowest point has no place at all; powers between two logarithmic strips pass as they are" \
        [list $o [k_same [k_span [pcall wviewer::x_handed [list $L $L $G] 0 2 {1e-10 6e-9} $low] 1] {1e-10 6e-9}] \
              [k_same [k_span [pcall wviewer::x_handed [list $L $L $G] 0 2 {3e-9 6e-9} $low] 1] {3e-9 6e-9}] \
              [k_same [k_span [pcall wviewer::x_handed [list $L $L $G] 0 2 {1e-10 2e-10} $low] 1] {1e-10 2e-10}] \
              [pcall wviewer::x_handed [list $L $L $G] 0 2 {-1e-9 2e-10} $low] [pcall wviewer::x_handed [list $L $L $G] 0 2 {0 2.5e-10} $low] \
              [pcall wviewer::x_handed [list $G $G $L] 0 1 {-12 -8} $low] \
              [list [pcall wviewer::x_no_log_place {0 1}] [pcall wviewer::x_no_log_place {-1 1}] [pcall wviewer::x_no_log_place {1e-10 1}] [pcall wviewer::x_no_log_place {1e-8 1}] [pcall wviewer::x_no_log_place {}]]] \
        {{1 1 1 1} 1 1 1 {} {} {-12 -8} {1 1 1 0 0}}
    check "K2187-A THE TOLERANCE OF `WITH` IS NAMED AND HELD (wviewer::x_with_tol, wviewer::x_with_figs, wviewer::x_one_window): the LARGER of a millionth of the wider window and what eight written figures can differ by (2e-7 of the number, in the unit the strip stores). A WIDE window written with every figure: a ten-millionth of the span apart is one window, a hundred-thousandth apart is two. A NARROW window the engine wrote with eight figures (powers of 9.0 to 9.2 ns): 4e-7 of a power apart (what the eighth figure leaves) is one window, 1e-5 apart (a thousandth of that window) is two; the same in values handed from powers; powers of a time under 100 ps (one figure fewer after the point): 5e-7 apart is one window; no window is no window" \
        [list [pcall wviewer::x_with_tol] [pcall wviewer::x_with_figs] \
              [list [pcall wviewer::x_one_window {0 1} {1e-7 1}] [pcall wviewer::x_one_window {0 1} {0 0.9999999}] [pcall wviewer::x_one_window {0 1} {1e-5 1}] [pcall wviewer::x_one_window {0 1} {0 1.00001}]] \
              [list [pcall wviewer::x_one_window {-8.0457575 -8.0362122} {-8.0457571 -8.0362122} 1 1] [pcall wviewer::x_one_window {-8.0457575 -8.0362122} {-8.0457475 -8.0362122} 1 1]] \
              [list [pcall wviewer::x_one_window {9.0000001e-9 9.2e-9} {9e-9 9.2e-9} 0 1] [pcall wviewer::x_one_window {9.001e-9 9.2e-9} {9e-9 9.2e-9} 0 1]] \
              [pcall wviewer::x_one_window {-10.522879 -10.50864} {-10.5228795 -10.50864} 1 1] \
              [list [pcall wviewer::x_one_window {} {0 1}] [pcall wviewer::x_one_window {0 1} {a b}]]] \
        {1e-6 2e-7 {1 1 0 0} {1 0} {1 0} 1 {0 0}}
    set T {logx 0 traces {{vec v(a)}}}
    set TG {logx 1 traces {{vec v(b)}}}
    set N {logx 1 traces {{vec onoise_spectrum rawfile /x/beside_noise.raw sim_type noise}}}
    set lw [list [expr {log10($low)}] -8.0]
    check "K2187-A WHICH STRIPS ARE WITH THE POINTED ONE (wviewer::x_with): THE START OF A PLOT (linear 0 to 10 ns, logarithmic 0.25 ns to 10 ns) counts, with the pointer on either strip; after a box (one span) both ways; a window TYPED for one strip is not with the others, on the other scale and on the pointed strip's own" \
        [list [pcall wviewer::x_with [list $T $T $TG] 0 2 {0 1e-8} $lw $low $low] [pcall wviewer::x_with [list $T $T $TG] 2 0 $lw {0 1e-8} $low $low] \
              [pcall wviewer::x_with [list $T $T $TG] 0 2 {3e-9 6e-9} [list [expr {log10(3e-9)}] [expr {log10(6e-9)}]] $low $low] \
              [pcall wviewer::x_with [list $T $T $TG] 2 1 [list [expr {log10(3e-9)}] [expr {log10(6e-9)}]] {3e-9 6e-9} $low $low] \
              [pcall wviewer::x_with [list $T $T $TG] 0 1 {3e-9 6e-9} {1e-9 2e-9} $low $low] \
              [pcall wviewer::x_with [list $T $T $TG] 0 2 {3e-9 6e-9} {-9 -8.69897} $low $low]] {1 1 1 1 0 0}
    ## rulings12_Kc2: M1 took the strip that "waits" out (a Log X strip with
    ## no place for the pointed window is NOT with it, whatever its window);
    ## M2: the eight written figures count only ACROSS scales
    check "K2187-A ...A WINDOW THE ENGINE WROTE WITH EIGHT FIGURES COUNTS ACROSS SCALES (a box of 9.0 to 9.2 ns: the linear strip's values and the Log X strip's powers each rounded on its own), with the pointer on either strip; A LOG X STRIP WITH NO PLACE FOR THE POINTED WINDOW IS NOT WITH IT: a pointed linear window that ends at or below the lowest point (0 to 0.2 ns, dust to 0.2 ns, -3 to -1 ns), the strip on a window it was handed or on one typed apart; a typed window stays apart" \
        [list [pcall wviewer::x_with [list $T $T $TG] 0 2 {9e-09 9.2e-09} {-8.0457575 -8.0362122} $low $low] \
              [pcall wviewer::x_with [list $T $T $TG] 2 0 {-8.0457575 -8.0362122} {9e-09 9.2e-09} $low $low] \
              [pcall wviewer::x_with [list $T $T $TG] 0 2 {0 2e-10} {-11 -9.68} $low $low] \
              [pcall wviewer::x_with [list $T $T $TG] 0 2 {4e-26 2e-10} {-11 -9.68} $low $low] \
              [pcall wviewer::x_with [list $T $T $TG] 0 2 {-3e-9 -1e-9} {-9 -8.69897} $low $low] \
              [pcall wviewer::x_with [list $T $T $TG] 0 1 {9e-09 9.2e-09} {9.05e-09 9.25e-09} $low $low]] {1 1 0 0 0 0}
    check "K2187-A ...BETWEEN TWO STRIPS OF ONE SCALE THE MILLIONTH OF THE WINDOW ALONE DECIDES (the engine writes the same text into both): two linear strips 15 hundredths of a window apart at 9 ms (windows of 10 ns) and at 90 us (windows of 100 ps) are apart, either way; ACROSS scales the eight figures cannot tell such a pair apart: a Log X strip that far from the pointed linear one counts as with it (issue 2187's Limit)" \
        [list [pcall wviewer::x_with [list $T $T $TG] 0 1 {0.009 0.00900001} {0.0090000015 0.0090000115} $low $low] \
              [pcall wviewer::x_with [list $T $T $TG] 1 0 {0.0090000015 0.0090000115} {0.009 0.00900001} $low $low] \
              [pcall wviewer::x_with [list $T $T $TG] 0 1 {9e-5 9.00001e-5} {9.0000015e-5 9.0000115e-5} $low $low] \
              [pcall wviewer::x_one_window {0.009 0.00900001} {0.0090000015 0.0090000115}] \
              [pcall wviewer::x_with [list $T $T $TG] 0 2 {0.009 0.00900001} [list [expr {log10(0.0090000015)}] [expr {log10(0.0090000115)}]] $low $low]] {0 0 0 0 1}
    check "K2187-A ...A STRIP OF ANOTHER RESULT IS NEVER WITH A STRIP OF THE RESULT IN VIEW, whatever its window (wviewer::strip_results: a trace that names another file and analysis), in both directions; a strip with no trace is judged by its window alone" \
        [list [pcall wviewer::strip_results $T] [pcall wviewer::strip_results $N] [pcall wviewer::strip_results {logx 0}] \
              [pcall wviewer::x_with [list $T $T $N] 0 2 {3e-9 6e-9} [list [expr {log10(3e-9)}] [expr {log10(6e-9)}]] $low 1000.0] \
              [pcall wviewer::x_with [list $T $T $N] 2 0 [list [expr {log10(3e-9)}] [expr {log10(6e-9)}]] {3e-9 6e-9} 1000.0 $low] \
              [pcall wviewer::x_with [list $T {logx 0} $TG] 0 1 {3e-9 6e-9} {3e-9 6e-9} $low $low] \
              [pcall wviewer::x_with [list $T {logx 0} $TG] 1 0 {0 1e-5} {0 1e-8} $low $low]] {{{}} {{%/x/beside_noise.raw noise}} {} 0 0 1 0}
}

if {$GUI} {
    ## the suite's own clock of a zoom burst
    set ::k_clock 1000000
    if {[info commands wviewer::zoom_clock] ne {}} { rename wviewer::zoom_clock wviewer::__k_zoom_clock }
    proc wviewer::zoom_clock {} { return $::k_clock }

    group K2187-1 {
        set key [k_three k1]
        set s0 [k_spans $key]
        check "K2187-1 fixture: three strips of a transient, the third on the user's Log X, Shared X off; after a right-button box on the first strip every strip shows one span, above zero" \
            [list [ms_logs $key] [wviewer::dget [wviewer::layout_for $key] sharedx 0] [k_agree $s0 [lindex $s0 0]] [expr {[lindex $s0 0 0] > 0}]] {{0 0 1} 0 {1 1 1} 1}
        set w0 [k_raw $key 0]
        set g [k_wheel $key 0 4 1]
        set s [k_spans $key]
        k_note "K2187-1 one Shift-wheel notch, the pointer on the linear strip: the worst end differs by [k_worst $s 0] %"
        check "K2187-1 ONE SHIFT-WHEEL NOTCH, THE POINTER ON A LINEAR STRIP: that strip moves by a twentieth of its window, as before, and EVERY strip shows its span (the logarithmic strip moved by a twentieth of its own decades: the ends differed by 0.7 to 0.8 %)" \
            [list $g [k_same [k_raw $key 0] [k_pan $w0 0.05]] [k_agree $s [lindex $s 0]]] {ok 1 {1 1 1}}
        ms_done $key
        set key [k_three k1b]
        set w2 [k_raw $key 2]
        set g [k_wheel $key 2 5 1]
        set s [k_spans $key]
        k_note "K2187-1 one Shift-wheel notch, the pointer on the logarithmic strip: the worst end differs by [k_worst $s 2] %"
        check "K2187-1 ONE SHIFT-WHEEL NOTCH THE OTHER WAY, THE POINTER ON THE LOGARITHMIC STRIP (the box made anew): that strip moves by a twentieth of its decades, as before, and every strip shows its span (2.1 to 2.6 % apart)" \
            [list $g [k_same [k_raw $key 2] [k_pan $w2 -0.05]] [k_agree $s [lindex $s 2]]] {ok 1 {1 1 1}}
        k_wheel $key 1 4 1 10
        set s [k_spans $key]
        k_note "K2187-1 ...then ten Shift-wheel notches up, the pointer on the second linear strip: the worst end differs by [k_worst $s 1] %"
        check "K2187-1 TEN SHIFT-WHEEL NOTCHES on the second linear strip: every strip on its span still" [k_agree $s [lindex $s 1]] {1 1 1}
        check "K2187-1 no error in the background" $::ms_bg {}
        ms_done $key
    }
    group K2187-2 {
        set key [k_three k2]
        set w0 [k_raw $key 0]
        set g [k_key $key 0 Right]
        set s [k_spans $key]
        check "K2187-2 THE KEY Right, THE POINTER ON A LINEAR STRIP: the Shift-wheel's step: that strip a twentieth of its window on, every strip on its span" \
            [list $g [k_same [k_raw $key 0] [k_pan $w0 0.05]] [k_agree $s [lindex $s 0]]] {ok 1 {1 1 1}}
        ms_done $key
        set key [k_three k2b]
        set w2 [k_raw $key 2]
        set g [k_key $key 2 Left]
        set s [k_spans $key]
        check "K2187-2 THE KEY Left, THE POINTER ON THE LOGARITHMIC STRIP (the box made anew): that strip a twentieth of its decades back, every strip on its span" \
            [list $g [k_same [k_raw $key 2] [k_pan $w2 -0.05]] [k_agree $s [lindex $s 2]]] {ok 1 {1 1 1}}
        set y0 [ms_ys $key]
        k_key $key 0 Left ; k_key $key 0 Left ; k_key $key 2 Right
        set s [k_spans $key]
        check "K2187-2 ...three more presses on two strips: one span on every strip, and no strip's Y window moved by a key that moves X" \
            [list [k_agree $s [lindex $s 0]] [expr {[ms_ys $key] eq $y0}]] {{1 1 1} 1}
        check "K2187-2 no error in the background" $::ms_bg {}
        ms_done $key
    }
    group K2187-3 {
        set key [k_three k3]
        set g [k_wheel $key 0 4 4]
        set s [k_spans $key]
        k_note "K2187-3 one Ctrl-wheel notch in, the pointer on the linear strip: the worst end differs by [k_worst $s 0] %"
        check "K2187-3 ONE CTRL-WHEEL NOTCH IN, THE POINTER ON A LINEAR STRIP: every strip shows that strip's span (3.1 to 3.6 % apart)" \
            [list $g [k_agree $s [lindex $s 0]]] {ok {1 1 1}}
        set g [k_wheel $key 2 5 4]
        set s [k_spans $key]
        k_note "K2187-3 one Ctrl-wheel notch out, the pointer on the logarithmic strip: the worst end differs by [k_worst $s 2] %"
        check "K2187-3 ONE CTRL-WHEEL NOTCH OUT, THE POINTER ON THE LOGARITHMIC STRIP: every strip shows that strip's span (4.4 to 5.5 % apart)" \
            [list $g [k_agree $s [lindex $s 2]]] {ok {1 1 1}}
        ms_done $key
        set key [k_three k3b]
        k_wheel $key 0 4 4 10
        set s [k_spans $key]
        k_note "K2187-3 ten Ctrl-wheel notches in, the pointer on the linear strip: the worst end differs by [k_worst $s 0] %"
        set a1 [k_agree $s [lindex $s 0]]
        k_wheel $key 2 5 4 10
        set s [k_spans $key]
        k_note "K2187-3 ...then ten out, the pointer on the logarithmic strip: the worst end differs by [k_worst $s 2] %"
        check "K2187-3 TEN CTRL-WHEEL NOTCHES IN on the linear strip, then TEN OUT on the logarithmic one: every strip on one span after each (15.5 % apart after ten in; another span altogether after ten out)" \
            [list $a1 [k_agree $s [lindex $s 2]]] {{1 1 1} {1 1 1}}
        k_wheel $key 2 4 4 10
        set s [k_spans $key]
        set a1 [k_agree $s [lindex $s 2]]
        k_wheel $key 1 5 4 3
        set s [k_spans $key]
        check "K2187-3 ...ten in on the logarithmic strip, three out on the second linear strip: one span after each" \
            [list $a1 [k_agree $s [lindex $s 1]]] {{1 1 1} {1 1 1}}
        check "K2187-3 no error in the background" $::ms_bg {}
        ms_done $key
    }
    group K2187-4 {
        set key [k_three k4]
        set y0 [ms_ys $key]
        set g [k_wheel $key 0 4 5]
        set s [k_spans $key]
        set a1 [list $g [k_agree $s [lindex $s 0]]]
        set g [k_wheel $key 2 4 5]
        set s [k_spans $key]
        check "K2187-4 THE X-ONLY ZOOM (Ctrl-Shift-wheel), in on a linear strip and in on the logarithmic one: every strip on the pointed strip's span after each, and no Y window moved" \
            [list $a1 [list $g [k_agree $s [lindex $s 2]]] [expr {[ms_ys $key] eq $y0}]] {{ok {1 1 1}} {ok {1 1 1}} 1}
        set g [k_key $key 2 Z]
        set s [k_spans $key]
        check "K2187-4 THE ZOOM KEY (Z: the Ctrl-wheel's step by the keyboard), the pointer on the logarithmic strip: every strip on one span" \
            [list $g [k_agree $s [lindex $s 2]]] {ok {1 1 1}}
        check "K2187-4 no error in the background" $::ms_bg {}
        ms_done $key
    }
    group K2187-5 {
        set key [k_three k5]
        set r0 [k_raws $key]
        k_wheel $key 2 4 4
        set r1 [k_raws $key]
        set s1 [k_spans $key]
        set u [ms_keyu $key]
        set back [lmap a [k_raws $key] b $r0 {k_same $a $b}]
        set u2 [ms_keyu $key]
        set back2 [lmap a [k_raws $key] b $r0 {k_same $a $b}]
        check "K2187-5 ONE `u` AFTER A CTRL-WHEEL NOTCH on the logarithmic strip puts EVERY strip back on the window it had; a second `u` has nothing of the notch left to take back" \
            [list [k_agree $s1 [lindex $s1 2]] $u $back $back2] {{1 1 1} ok {1 1 1} {1 1 1}}
        set U [ms_keyU $key]
        check "K2187-5 ...`U` gives the notch again: every strip on the zoomed span" \
            [list $U [lmap a [k_raws $key] b $r1 {k_same $a $b}]] {ok {1 1 1}}
        ms_keyu $key
        ## a burst: five notches less than a burst's gap apart
        k_wheel $key 0 4 4 5 10
        set s [k_spans $key]
        set a1 [k_agree $s [lindex $s 0]]
        ms_keyu $key
        check "K2187-5 A BURST OF FIVE CTRL-WHEEL NOTCHES on a linear strip is ONE step: one `u` puts every strip back on the window before the burst" \
            [list $a1 [lmap a [k_raws $key] b $r0 {k_same $a $b}]] {{1 1 1} {1 1 1}}
        check "K2187-5 no error in the background" $::ms_bg {}
        ms_done $key
    }
    group K2187-6 {
        ## an AC result: every strip logarithmic by the analysis; the FIRST
        ## strip put on Linear X by its axis menu (the user's own kind)
        set key [ms_base k6 ac]
        ms_axis $key 0 {Linear X}
        update
        ms_shared $key 1
        k_box $key 1 0.3 0.6
        pcall wviewer::clear_history $key
        set s0 [k_spans $key]
        check "K2187-6 fixture: an AC result, the FIRST strip put on Linear X by its axis menu, Shared X on; after a box on the second strip every strip shows one span" \
            [list [ms_logs $key] [lindex [ms_by $key] 0] [wviewer::dget [wviewer::layout_for $key] sharedx 0] [k_agree $s0 [lindex $s0 1]]] {{0 1 1} user 1 {1 1 1}}
        set g [k_wheel $key 1 4 1]
        set s [k_spans $key]
        k_note "K2187-6 Shared X on, the first strip the user's Linear X: one Shift-wheel notch on a logarithmic strip: the worst end differs by [k_worst $s 1] %"
        set a1 [list $g [k_agree $s [lindex $s 1]]]
        set g [k_wheel $key 0 4 4]
        set s [k_spans $key]
        k_note "K2187-6 ...one Ctrl-wheel notch in on the linear first strip: the worst end differs by [k_worst $s 0] %"
        check "K2187-6 SHARED X ON AND THE FIRST STRIP OF THE USER'S OWN KIND: a Shift-wheel notch on a logarithmic strip, then a Ctrl-wheel notch on the linear first strip: every strip on the pointed strip's span after each (3 % and 16 % apart at a Ctrl-wheel notch)" \
            [list $a1 [list $g [k_agree $s [lindex $s 0]]]] {{ok {1 1 1}} {ok {1 1 1}}}
        check "K2187-6 no error in the background" $::ms_bg {}
        ms_done $key
    }
    group K2187-7 {
        ## AS BEFORE (1): strips of one scale: each strip steps by its own share
        set key [ms_base k7 tran]
        k_box $key 0 0.3 0.6
        ## the second strip on a window of its own, as a box under Shared X off leaves none: typed
        ms_ctx $key
        pcall wviewer::zoom_to $key {1 {x1 1e-9 x2 3e-9}}
        set r0 [k_raws $key]
        set s0 [k_spans $key]
        k_wheel $key 0 4 1
        check "K2187-7 AS BEFORE, STRIPS OF ONE SCALE (three linear strips, the second on another window, typed): a Shift-wheel notch moves EACH strip by a twentieth of its own window, and the second strip keeps its own" \
            [list [k_agree $s0 [lindex $s0 0]] [lmap a [k_raws $key] b $r0 {k_same $a [k_pan $b 0.05]}]] {{1 0 1} {1 1 1}}
        set r0 [k_raws $key]
        k_wheel $key 1 4 4
        set r1 [k_raws $key]
        check "K2187-7 ...and a Ctrl-wheel notch in on the second strip zooms EACH strip's own window by the same factor (each a fifth narrower), as before" \
            [lmap a $r1 b $r0 {expr {abs(([lindex $a 1] - [lindex $a 0]) / ([lindex $b 1] - [lindex $b 0]) - 0.8) < 1e-6}}] {1 1 1}
        ms_done $key
        ## AS BEFORE (2): Shared X on, the plain strips first
        set key [k_three k7b 1]
        set s0 [k_spans $key]
        set w0 [k_raw $key 0]
        set g [k_wheel $key 2 4 1]
        set s [k_spans $key]
        check "K2187-7 AS BEFORE, SHARED X ON WITH THE PLAIN STRIPS FIRST: a Shift-wheel notch with the pointer on the logarithmic third strip: the FIRST strip's own step (a twentieth of its window) is every strip's, as the rebuild hands it" \
            [list $g [k_agree $s0 [lindex $s0 0]] [k_same [k_raw $key 0] [k_pan $w0 0.05]] [k_agree $s [lindex $s 0]]] {ok {1 1 1} 1 {1 1 1}}
        check "K2187-7 no error in the background" $::ms_bg {}
        ms_done $key
    }
    group K2187-8 {
        set key [ms_three k8]
        set start [k_span [k_raw $key 2] 1]
        k_box $key 0 0.3 0.6
        pcall wviewer::clear_history $key
        set said [k_said { k_wheel $key 0 5 4 10 }]
        set s [k_spans $key]
        set w2 [k_raw $key 2]
        check "K2187-8 TEN CTRL-WHEEL NOTCHES OUT ON A LINEAR STRIP, past time zero: the linear strips show one span that begins below zero; the logarithmic strip begins at the lowest positive time of the run (where its full view began) and ends where the linear strips end (no logarithm of zero, no decades of dust); nothing is said" \
            [list [expr {[lindex $s 0 0] < 0}] [k_same [lindex $s 0] [lindex $s 1]] [regexp -nocase {nan|inf} $w2] \
                  [k_same [lindex $s 2] [list [lindex $start 0] [lindex $s 0 1]]] $said] {1 1 0 1 {}}
        check "K2187-8 no error in the background" $::ms_bg {}
        ms_done $key
    }
    group K2187-9 {
        set key [ms_three k9]
        ## a second sub-window with a strip of its own
        set made [pcall wviewer::new_subwin $key]
        update
        set gs [ms_gs $key]
        set n [llength $gs]
        if {$n >= 4 && [lindex [wviewer::sw_range $gs 0] 1] < $n - 1} {
            pcall wviewer::add_trace $key [expr {$n - 1}] v(a)
            update
            k_box $key 0 0.3 0.6
            ms_ctx $key
            set other [k_raw $key [expr {$n - 1}]]
            k_wheel $key 2 4 1
            k_wheel $key 0 4 4
            set s [lrange [k_spans $key] 0 2]
            check "K2187-9 A SECOND SUB-WINDOW IS NOT MOVED by a Shift-wheel notch and a Ctrl-wheel notch in the first: its strip stands on its window; the first sub-window's strips are on one span" \
                [list [expr {[k_raw $key [expr {$n - 1}]] eq $other}] [k_agree $s [lindex $s 0]]] {1 {1 1 1}}
        } else {
            puts "skip: K2187-9 a second sub-window could not be made by wviewer::new_subwin here ($made)"
        }
        check "K2187-9 no error in the background" $::ms_bg {}
        ms_done $key
    }
    group K2187-10 {
        set key [k_three k10]
        ms_ctx $key
        set z [pcall wviewer::zoom_to $key {1 {x1 1e-9 x2 2e-9}}]
        set s0 [k_spans $key]
        k_wheel $key 0 4 1
        set s [k_spans $key]
        check "K2187-10 A STRIP THAT SHOWED ANOTHER SPAN BEFORE THE NOTCH IS NOT HANDED THE POINTED STRIP'S (the second strip's X set to 1 ns to 2 ns): after a Shift-wheel notch on the first strip it has moved by a twentieth of ITS OWN window, as before issue 2187; the first strip and the logarithmic one, which were on one span, still are" \
            [list $z [k_agree $s0 [lindex $s0 0]] [k_agree $s [lindex $s 0]] [k_same [lindex $s 1] [k_pan [lindex $s0 1] 0.05]]] {1 {1 0 1} {1 0 1} 1}
        check "K2187-10 no error in the background" $::ms_bg {}
        ms_done $key
    }
    ## the second reading's F1: a strip of ANOTHER RESULT beside the time strips
    group K2187-11 {
        foreach {g own} {SW+ {3.1 5.1} Right {3.1 5.1} CW+ {3.0 4.6} Z {3.0 4.6}} {
            set key [k_other k11[incr ::k11n]]
            set t0 [ms_axes $key 0 {x1 1e-9 x2 9e-9}]
            set t1 [ms_axes $key 1 {x1 1e-9 x2 9e-9}]
            pcall wviewer::clear_history $key
            set n0 [k_raw $key 2]
            set r [k_g $key 0 $g 0.5]
            set n1 [k_raw $key 2]
            set s [k_spans $key]
            check "K2187-11 A NOISE RESULT ON A STRIP OF ITS OWN BESIDE TWO TIME STRIPS (issue 2073's door), `$g` with the pointer on a time strip: the noise strip started on 1 kHz to 100 kHz and is NOT handed the time window: it steps by itself as before issue 2187 (its window stays hertz, its curve in view); the two time strips are on one span" \
                [list $r [k_same $n0 {3 5}] [k_same $n1 $own] [k_same [lindex $s 0] [lindex $s 1]] [expr {[lindex $s 0 1] < 1e-6}]] {ok 1 1 1 1}
            ms_done $key
        }
        foreach {g own} {SW+ {1.4e-9 9.4e-9} Left {0.6e-9 8.6e-9} CW+ {}} {
            set key [k_other k11[incr ::k11n]]
            ms_axes $key 0 {x1 1e-9 x2 9e-9}
            ms_axes $key 1 {x1 1e-9 x2 9e-9}
            pcall wviewer::clear_history $key
            set r [k_g $key 2 $g 0.5]
            set s [k_spans $key]
            check "K2187-11 ...`$g` WITH THE POINTER ON THE NOISE STRIP (the time strips on 1 ns to 9 ns): the time strips are not handed hertz: each steps by itself as before issue 2187 and stays on times of the run, the two on one span; the noise strip stays on hertz" \
                [list $r [expr {[lindex $s 0 1] < 1e-6 && [lindex $s 1 1] < 1e-6}] [k_same [lindex $s 0] [lindex $s 1]] \
                      [expr {$own eq {} ? 1 : [k_same [lindex $s 0] $own]}] [expr {[lindex $s 2 1] > 1e3}]] {ok 1 1 1 1}
            ms_done $key
        }
        check "K2187-11 no error in the background" $::ms_bg {}
    }
    ## the second reading's F4: a window typed in Graph > Axes... for one strip
    group K2187-12 {
        foreach {cfg logs typed pointed g} {a {0 0 1} 1 0 SW+   b {0 0 1} 1 0 CW+   c {0 0 1} 2 0 SW+   d {0 0 1} 1 2 SW+   e {0 0 0} 1 0 SW+   f {1 1 1} 1 0 SW+} {
            set key [k_tran k12$cfg $logs]
            k_box $key 0 0.3 0.6
            set t [ms_axes $key $typed {x1 1e-9 x2 2e-9}]
            pcall wviewer::clear_history $key
            set r0 [k_raw $key $typed]
            set r [k_g $key $pointed $g 0.5]
            set r1 [k_raw $key $typed]
            set p1 [k_span [k_raw $key $pointed] [lindex $logs $pointed]]
            set mine [k_span $r1 [lindex $logs $typed]]
            if {$g eq {SW+}} {
                set asbefore [k_same $r1 [k_pan $r0 0.05]]
            } else {
                ## a Ctrl-wheel notch in: four fifths of its own window, inside it
                lassign $r0 a0 b0 ; lassign $r1 a1 b1
                set asbefore [expr {abs(($b1 - $a1) - 0.8 * ($b0 - $a0)) < 1e-6 * ($b0 - $a0) && $a1 >= $a0 - 1e-15 && $b1 <= $b0 + 1e-15}]
            }
            set u {}
            if {$g eq {CW+}} { ms_keyu $key ; set u [k_same [k_raw $key $typed] $r0] }
            check "K2187-12 A WINDOW TYPED IN GRAPH > AXES... (1 ns to 2 ns on strip $typed of the scales `$logs`), `$g` with the pointer on strip $pointed: the typed strip is carried along by ITS OWN step, as before issue 2187 (a twentieth of its window at a Shift-wheel notch, four fifths of it at a Ctrl-wheel notch), and is not put on the pointed strip's span[expr {$g eq {CW+} ? {; one `u` gives the typed window back} : {}}]" \
                [list $t $r $asbefore [k_same $mine $p1] $u] [list ok ok 1 0 [expr {$g eq {CW+} ? 1 : {}}]]
            ms_done $key
        }
        check "K2187-12 no error in the background" $::ms_bg {}
    }
    ## the second reading's F5: the pointer over a strip that shows nothing
    group K2187-13 {
        foreach g {Right SW+ CW+ Z} {
            set key [k_tran k13[incr ::k13n] {0 0 1}]
            pcall wviewer::add_graph $key ; update
            pcall wviewer::clear_history $key
            set r0 [k_raws $key]
            set r [k_g $key 3 $g 0.5]
            set s [k_spans $key]
            check "K2187-13 THE POINTER OVER AN EMPTY STRIP (a fourth strip with no trace yet, its X the default 0 to 10 us), `$g`: the strips with curves are NOT thrown onto the empty strip's window: each steps by itself as before issue 2187, and the run of 10 ns stays in view in all three" \
                [list $r [llength $r0] [expr {[lindex $s 0 1] < 2e-8 && [lindex $s 1 1] < 2e-8 && [lindex $s 2 1] < 2e-8}]] {ok 4 1}
            ms_done $key
        }
        set key [k_tran k13b {0 0 1}]
        pcall wviewer::add_graph $key ; update
        set e0 [k_raw $key 3]
        set r [k_g $key 0 Right 0.5]
        set s [k_spans $key]
        check "K2187-13 ...the pointer on a strip WITH a curve, the key Right: the strips with curves are on one span; the empty strip is not handed it (it moves by a twentieth of its own window)" \
            [list $r [k_agree [lrange $s 0 2] [lindex $s 0]] [k_same [k_raw $key 3] [k_pan $e0 0.05]]] {ok {1 1 1} 1}
        ms_done $key
        check "K2187-13 no error in the background" $::ms_bg {}
    }
    ## the second reading's F3: round trips from the FULL VIEW of a transient
    group K2187-14 {
        foreach {name gi seq fx} {
            key-Right-Left 0 {Right Left} 0.4   key-Left-Right 0 {Left Right} 0.4   shift-wheel-right-left 0 {SW+ SW-} 0.4
            three-right-three-left 0 {SW+ SW+ SW+ SW- SW- SW-} 0.4   ctrl-in-out 0 {CW+ CW-} 0.5   ctrl-in-out-at-0.3 0 {CW+ CW-} 0.3
            ctrl-two-in-two-out 1 {CW+ CW+ CW- CW-} 0.5   ctrl-out-in 0 {CW- CW+} 0.5   Z-then-Ctrl-z 0 {Z Cz} 0.5   View-Zoom-In-Zoom-Out 0 {MI MO} 0.5
            on-the-LOG-strip-key-Right-Left 2 {Right Left} 0.4   on-the-LOG-strip-ctrl-in-out 2 {CW+ CW-} 0.5
        } {
            set key [k_tran k14[incr ::k14n] {0 0 1}]
            set r0 [k_raws $key]
            set rs {}
            set said [k_said { foreach g $seq { lappend rs [k_g $key $gi $g $fx] } }]
            set r1 [k_raws $key]
            check "K2187-14 FROM THE FULL VIEW OF A TRANSIENT (linear 0 to 10 ns, the Log X strip from its lowest time), the round trip `$name` ($seq, the pointer on strip $gi): the Log X strip is back on its start (not a step behind, not on decades of dust); nothing is said" \
                [list [lsort -unique $rs] [k_same [lindex $r1 2] [lindex $r0 2]] $said] {ok 1 {}}
            ms_done $key
        }
        foreach gi {0 2} {
            set key [k_tran k14w$gi {0 0 1}]
            set r [k_g $key $gi SW+ 0.5]
            set s [k_spans $key]
            check "K2187-14 THE START OF A PLOT COUNTS AS `WITH`: one Shift-wheel notch from the full view with the pointer on strip $gi: every strip is on the pointed strip's span" \
                [list $r [k_agree $s [lindex $s $gi]]] {ok {1 1 1}}
            ms_done $key
        }
        check "K2187-14 no error in the background" $::ms_bg {}
    }
    ## the closing read's F1: windows the ENGINE wrote (a narrow box, a pan)
    group K2187-16 {
        foreach {fa fb} {0.90 0.92 0.70 0.71} {
            foreach {gi g n} {0 CW+ 1  0 CW+ 3  2 CW+ 1  2 CW+ 3  0 SW+ 3  2 SW+ 3  0 Right 3  2 Left 3} {
                set key [k_tran k16[incr ::k16n] {0 0 1}]
                k_box $key 0 $fa $fb
                pcall wviewer::clear_history $key
                set t0 [k_tight $key 0]
                set rs {}
                for {set i 0} {$i < $n} {incr i} { lappend rs [k_g $key $gi $g 0.5] }
                check "K2187-16 A NARROW RIGHT-BUTTON BOX ($fa to $fb of the first strip: the engine writes each strip's window with eight figures), then $n step(s) `$g` with the pointer on strip $gi: every strip on one span after the box, and STILL on the pointed strip's span after the steps (the Log X strip is with the linear ones; as before issue 2187's repair pass)" \
                    [list $t0 [lsort -unique $rs] [k_tight $key $gi]] {1 ok 1}
                ms_done $key
            }
        }
        foreach dx {60 -200} {
            set key [k_tran k16p[incr ::k16n] {0 0 1}]
            k_box $key 0 0.3 0.6
            pcall wviewer::clear_history $key
            for {set i 0} {$i < 10} {incr i} { k_g $key 0 CW+ 0.5 }
            set t0 [k_tight $key 0]
            set p [k_pan2 $key 0 $dx]
            set t1 [k_tight $key 0]
            k_g $key 0 CW+ 0.5
            set t2 [k_tight $key 0]
            k_g $key 2 SW+ 0.5 ; k_g $key 2 SW+ 0.5 ; k_g $key 2 SW+ 0.5
            check "K2187-16 THE SECOND ROAD: a box, ten Ctrl-wheel notches in, A MIDDLE-BUTTON DRAG of $dx px (the engine writes the windows), ONE more Ctrl-wheel notch on the first strip, three Shift-wheel notches on the Log X strip: every strip on one span after each" \
                [list $t0 $p $t1 $t2 [k_tight $key 2]] {1 ok 1 1 1}
            ms_done $key
        }
        check "K2187-16 no error in the background" $::ms_bg {}
    }
    ## the closing read's F2: a lower end above zero is handed as it is
    group K2187-17 {
        foreach shared {0 1} {
            set key [ms_session k17s$shared tbms]
            k_noise_file $::ms_raw 3 5
            pcall wviewer::open $key ; ms_ready $key
            pcall wviewer::attach_raw $key $::ms_raw noise
            pcall wviewer::add_trace $key 0 onoise_spectrum
            pcall wviewer::add_graph $key ; pcall wviewer::add_trace $key 1 inoise_spectrum ; update
            ms_axis $key 0 {Linear X} ; update
            if {$shared} { ms_shared $key 1 }
            ms_axes $key 0 {x1 3000 x2 13000}
            if {!$shared} { ms_axes $key 1 {x1 3000 x2 13000} }
            pcall wviewer::clear_history $key
            set s0 [k_spans $key]
            for {set i 0} {$i < 5} {incr i} { k_g $key 0 Left 0.5 }
            set s5 [k_spans $key]
            k_g $key 0 Left 0.5 ; k_g $key 0 Left 0.5
            set s7 [k_spans $key]
            for {set i 0} {$i < 7} {incr i} { k_g $key 0 Right 0.5 }
            set s14 [k_spans $key]
            check "K2187-17 A NOISE RESULT OF 1 kHz TO 100 kHz, its first strip on Linear X, both strips on 3 to 13 kHz (Shared X $shared), keys Left on the linear strip: at the FIFTH key both strips read 500 Hz to 10.5 kHz (500 Hz has its place on the Log X strip, though the sweep starts at 1 kHz); at the seventh (the linear strip below zero) the Log X strip begins at the sweep's lowest frequency and ends where the linear strip ends; seven keys Right: both on the start" \
                [list [k_same [lindex $s0 0] {3000 13000}] [k_same [lindex $s0 1] {3000 13000}] [k_same [lindex $s5 0] {500 10500}] [k_same [lindex $s5 1] {500 10500}] \
                      [expr {[lindex $s7 0 0] < 0}] [k_same [lindex $s7 1] [list 1000 [lindex $s7 0 1]]] [k_same [lindex $s14 0] {3000 13000}] [k_same [lindex $s14 1] {3000 13000}]] {1 1 1 1 1 1 1 1}
            ms_done $key
        }
        check "K2187-17 no error in the background" $::ms_bg {}
    }
    ## the closing read's F5: a pan past the start of the data and back
    group K2187-18 {
        set key [k_tran k18 {0 0 1}]
        foreach gi {0 1 2} { ms_axes $key $gi {x1 0.3e-9 x2 0.5e-9} }
        pcall wviewer::clear_history $key
        set s0 [k_spans $key]
        for {set i 0} {$i < 30} {incr i} { k_g $key 0 Left 0.5 }
        set sm [k_spans $key]
        for {set i 0} {$i < 30} {incr i} { k_g $key 0 Right 0.5 }
        set s1 [k_spans $key]
        set back {}
        foreach a $s1 b $s0 { foreach x $a y $b { lappend back [expr {abs($x - $y) <= 1e-7 * abs($y)}] } }
        ## rulings12_Kc2, M1: the Log X strip that has no place for the window
        ## is NOT with the pointed strip (ruling L3 is taken out), so it steps
        ## by itself from there and is left behind: issue 2187's Limit, card O6
        check "K2187-18 THIRTY KEYS LEFT ON A LINEAR STRIP PAST THE FIRST TIME STEP AND THIRTY RIGHT (every strip on 0.3 to 0.5 ns, the run's lowest time 0.25 ns): at the far end the linear strips begin at zero and the Log X strip, which has no place there, is on a window above zero; back again the two LINEAR strips are on 0.3 to 0.5 ns to the eight figures; the Log X strip stepped by itself from the far end and is LEFT BEHIND (a Limit: nothing remembers that it was with them; `f` shows all)" \
            [list [k_agree $s0 [lindex $s0 0]] [expr {[lindex $sm 0 0] < 1e-12}] [expr {[lindex $sm 2 0] > 0}] [lrange $back 0 3] [expr {[lindex $back 4] && [lindex $back 5]}]] {{1 1 1} 1 1 {1 1 1 1} 0}
        check "K2187-18 no error in the background" $::ms_bg {}
        ms_done $key
    }
    ## the closing read's F7: the lowest positive X from the front
    group K2187-19 {
        set o {}
        foreach {name sets} [list \
            ascending  [list [k_ramp 0 10e-9 41]] \
            from-below-zero [list [k_ramp -5e-9 5e-9 41]] \
            descending [list [k_ramp 10e-9 0 41]] \
            stepped    [list [k_ramp 0 10e-9 41] [k_ramp 0 10e-9 81] [k_ramp 10e-9 0 21]] \
            none-above-zero [list [k_ramp -10e-9 0 41]]] {
            set key [ms_session k19$name tbms]
            k_x_file $::ms_raw $sets
            pcall wviewer::open $key ; ms_ready $key
            pcall wviewer::attach_raw $key $::ms_raw tran
            pcall wviewer::add_trace $key 0 v(a) ; update
            ms_ctx $key
            set cur [dict get [wviewer::rawinfo_parse [xschem raw info]] cur]
            set front [pcall wviewer::db_xlow $cur]
            set walk [lindex [pcall wviewer::db_xrange $cur] 0]
            if {$name eq {none-above-zero}} { set walk [expr {$walk eq {} ? {} : $walk}] }
            lappend o [list $name [pcall xschem raw datasets] [expr {$front eq {} ? {none} : [format %.4g $front]}] \
                           [expr {($front eq {} && $walk eq {}) || ([string is double -strict $front] && [string is double -strict $walk] && abs($front - $walk) <= 1e-14 * abs($walk))}]]
            ms_done $key
        }
        check "K2187-19 THE LOWEST POSITIVE X IS READ FROM THE FRONT WHERE A DATA SET'S X ASCENDS (wviewer::db_xlow) and equals the walk's (wviewer::db_xrange, to the sixteen figures the walk is given with) on each fixture: ascending from zero; ascending from below zero (the first value above zero is in the middle); descending (walked); stepped (three data sets, the last descending: the lowest of them all); none above zero" \
            $o {{ascending 1 2.5e-10 1} {from-below-zero 1 2.5e-10 1} {descending 1 2.5e-10 1} {stepped 3 1.25e-10 1} {none-above-zero 1 none 1}}
        check "K2187-19 no error in the background" $::ms_bg {}
    }
    ## L5 of the last rulings: `u` after a step that handed a window
    group K2187-20 {
        set key [k_tran k20 {0 0 1}]
        k_box $key 0 0.70 0.71
        pcall wviewer::clear_history $key
        set r0 [k_raws $key]
        k_g $key 0 CW+ 0.5
        set r1 [k_raws $key]
        ms_keyu $key
        set r2 [k_raws $key]
        k_note "K2187-20 after `u`: the windows are the SAME TEXT as before the notch: [expr {$r2 eq $r0}] ($r0 / $r2)"
        check "K2187-20 `u` AFTER A CTRL-WHEEL NOTCH THAT HANDED ITS WINDOW (a narrow box, one notch on the first strip: the second strip and the Log X strip were handed the window): the notch moved every strip, and ONE `u` brings back EVERY strip's window of before the notch, the handed ones too" \
            [list [lmap a $r1 b $r0 {k_same $a $b}] [lmap a $r2 b $r0 {k_same $a $b}] [k_tight $key 0]] {{0 0 0} {1 1 1} 1}
        ## a key (a pan) is no undo step, for the pointed strip and the handed ones alike
        k_g $key 0 Right 0.5
        set r3 [k_raws $key]
        ms_keyu $key
        set r4 [k_raws $key]
        check "K2187-20 ...A KEY RIGHT THAT HANDED ITS WINDOW, then `u`: a pan is no undo step (issue 1917), for the pointed strip and the handed ones alike: nothing is taken back, every strip stays where the key put it, on one span" \
            [list [lmap a $r3 b $r0 {k_same $a $b}] [expr {$r4 eq $r3}] [k_tight $key 0]] {{0 0 0} 1 1}
        check "K2187-20 no error in the background" $::ms_bg {}
        ms_done $key
    }
    ## rulings12_Kc2, M1 (the second closing read's F1): a Log X strip the
    ## designer typed APART keeps its own window through a pan past the start
    ## of the data and back
    group K2187-21 {
        set ::k21gone {}
        foreach {name seq} {{thirty keys Left and thirty Right} {Left 30 Right 30}
                            {thirty Shift-wheel notches down and thirty up} {SW- 30 SW+ 30}
                            {thirty Shift-wheel notches up and thirty down} {SW+ 30 SW- 30}} {
            set key [k_tran k21[incr ::k21n] {0 0 1}]
            set r [list [ms_axes $key 0 {x1 0.3e-9 x2 0.5e-9}] [ms_axes $key 1 {x1 0.3e-9 x2 0.5e-9}] [ms_axes $key 2 {x1 1e-9 x2 2e-9}]]
            pcall wviewer::clear_history $key
            set s0 [k_spans $key]
            set gone 0
            foreach {g n} $seq {
                for {set i 0} {$i < $n} {incr i} { k_g $key 0 $g 0.5 }
                if {[lindex [k_spans $key] 0 1] <= 2.5e-10} { set gone 1 }
            }
            set s1 [k_spans $key]
            set back {}
            foreach a $s1 b $s0 { foreach x $a y $b { lappend back [expr {abs($x - $y) <= 1e-7 * abs($y)}] } }
            check "K2187-21 A LOG X STRIP TYPED APART (1 to 2 ns, beside two linear strips typed 0.3 to 0.5 ns), $name on the first strip (one way takes the linear window left of the run's lowest time, 0.25 ns): the typed strip steps by itself and is BACK ON 1 to 2 ns, the linear strips on 0.3 to 0.5 ns; it is never handed the pointed strip's window" \
                [list $r [expr {$gone || [lindex $seq 0] ne {Left}}] $back] {{ok ok ok} 1 {1 1 1 1 1 1}}
            lappend ::k21gone $gone
            ms_done $key
        }
        check "K2187-21 ...and one of the two Shift-wheel orders took the linear window left of the run's lowest time, as the keys did (non-vacuity)" \
            [list [lindex $::k21gone 0] [expr {[lindex $::k21gone 1] || [lindex $::k21gone 2]}]] {1 1}
        check "K2187-21 no error in the background" $::ms_bg {}
    }
    ## rulings12_Kc2, M2 (the second closing read's F3): far out in time the
    ## eight written figures are coarser than a window; between two strips
    ## of ONE scale they do not count
    group K2187-22 {
        foreach {nm tend w0 w1 w2} {
            {a 10 ms run, windows of 10 ns at 9 ms, the second strip typed 1.5 ns later} 10e-3 {x1 0.009 x2 0.00900001} {x1 0.0090000015 x2 0.0090000115} {x1 1e-6 x2 1e-3}
            {a 100 us run, windows of 100 ps at 90 us, the second strip typed 15 ps later} 100e-6 {x1 9e-5 x2 9.00001e-5} {x1 9.0000015e-5 x2 9.0000115e-5} {x1 1e-8 x2 1e-5}
        } {
            foreach g {Right SW+ CW+} {
                set key [ms_session k22[incr ::k22n] tbms]
                ms_tran $::ms_raw $tend 1.0 1001
                pcall wviewer::open $key ; ms_ready $key
                pcall wviewer::attach_raw $key $::ms_raw tran
                pcall wviewer::add_trace $key 0 v(a)
                foreach i {1 2} { pcall wviewer::add_graph $key ; pcall wviewer::add_trace $key $i v(b) }
                update
                ms_axis $key 2 {Log X} ; update
                set r [list [ms_axes $key 0 $w0] [ms_axes $key 1 $w1] [ms_axes $key 2 $w2]]
                pcall wviewer::clear_history $key
                set d {}
                foreach when {before after} {
                    lassign [k_raw $key 0] a0 b0 ; lassign [k_raw $key 1] a1 b1
                    lappend d [expr {[string is double -strict $a0] && [string is double -strict $a1] && $b0 != $a0 ? [format %.3f [expr {($a1 - $a0) / ($b0 - $a0)}]] : {?}}]
                    if {$when eq {before}} { set did [k_g $key 0 $g 0.5] }
                }
                check "K2187-22 TWO LINEAR STRIPS TYPED APART FAR OUT IN TIME ($nm; a Log X strip beside them on a window of its own), ONE `$g` on the first strip: the second strip steps by itself and STAYS APART (it begins more than a tenth of a window after the first, as before the step); it is not put on the first strip's window" \
                    [list $r $did [expr {[lindex $d 0] > 0.1}] [expr {[lindex $d 1] > 0.1}]] {{ok ok ok} ok 1 1}
                ms_done $key
            }
        }
        check "K2187-22 no error in the background" $::ms_bg {}
    }
    ## the lowest positive X that is kept (wviewer::x_low) is the LOADED data's
    group K2187-15 {
        set key [k_tran k15 {0 0 1}]
        set G [lindex [ms_gs $key] 2]
        set o {}
        lappend o [pcall wviewer::x_low $key $G]
        ## a run rewrites the file (81 points where it held 41: its first step is half as long)
        ms_tran $::ms_raw 10e-9 1.0 81
        lappend o [pcall wviewer::x_low $key $G]
        pcall wviewer::attach_raw $key $::ms_raw tran
        update
        lappend o [pcall wviewer::x_low $key [lindex [ms_gs $key] 2]]
        check "K2187-15 THE LOWEST POSITIVE TIME THAT IS KEPT IS THE LOADED DATA'S: 0.25 ns for the run in view; the file rewritten by a run and asked BEFORE the viewer reads it: still 0.25 ns (the curves in view are the old run's); read again: 0.125 ns, the new run's (not the answer kept for the old data)" \
            [lmap v $o {expr {[string is double -strict $v] ? [format %.4g $v] : $v}}] {2.5e-10 2.5e-10 1.25e-10}
        check "K2187-15 no error in the background" $::ms_bg {}
        ms_done $key
    }
    set logf [pcall xschem get actionlog_filename]
    if {$logf eq {} || [string match ERR:* $logf]} {
        puts "skip: K2187-L rows -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
    } else {
        proc k_logsize {} { return [file size $::logf] }
        ## the live lines the log gained (the `#` lines are reports and comments, some by a timer)
        proc k_loggained {n} {
            set fd [open $::logf r] ; seek $fd $n ; set t [read $fd] ; close $fd
            set o {}
            foreach l [split $t \n] { if {[string trim $l] ne {} && ![string match {#*} $l]} { lappend o $l } }
            return $o
        }
        proc k_replay {lines} {
            set lf [file join $::scratch replay_2187.log]
            set f [open $lf w] ; puts $f [join $lines \n] ; close $f
            set r [pcall replay_action_log $lf]
            update
            file delete -force $lf
            return $r
        }
        group K2187-L {
            set key [k_three kl]
            set n0 [k_logsize]
            k_wheel $key 2 4 4
            k_wheel $key 0 5 5
            update
            set sess [k_raws $key]
            set lines [k_loggained $n0]
            ms_done $key
            set z [lsearch -all -inline -glob $lines {wviewer::zoom_step *}]
            set key [k_three kl]
            set r [k_replay $z]
            ms_ctx $key
            set s [k_spans $key]
            check "K2187-L (the session log on) A CTRL-WHEEL NOTCH on the logarithmic strip and an X-only notch on a linear one are ONE line `wviewer::zoom_step` each; those lines given again (Tools > `Replay action log...`) on a viewer built the same way end on the session's windows, strip for strip, every strip on one span" \
                [list [llength $z] [string match ERR:* $r] [lmap a [k_raws $key] b $sess {k_same $a $b}] [k_agree $s [lindex $s 0]]] {2 0 {1 1 1} {1 1 1}}
            ms_done $key
        }
    }
    rename wviewer::zoom_clock {}
    if {[info commands wviewer::__k_zoom_clock] ne {}} { rename wviewer::__k_zoom_clock wviewer::zoom_clock }
} else {
    puts "skip: K2187-1 to K2187-22 and K2187-L need a display (the Waveforms window's wheel and keys)"
}

check "K2187-E no error in the background" $::ms_bg {}
ms_end
