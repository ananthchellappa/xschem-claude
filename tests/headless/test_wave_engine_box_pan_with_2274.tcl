# tests/headless/test_wave_engine_box_pan_with_2274.tcl -- issue 2274
#
# WAVEFORMS WINDOW: THE RIGHT-BUTTON BOX AND THE MIDDLE-BUTTON PAN ASK THE
# WHEEL'S QUESTION, AND A LOG X STRIP THAT LOST ITS PLACE IS MARKED.
#
# The box and the pan are the drawing engine's (waves_callback() in
# src/callback.c). They handed the pointed strip's window to EVERY strip of
# the sub-window: a box on a time strip wrote its times onto a noise strip
# beside it, and a strip typed apart was put on the box. A pan that took the
# linear strips below zero left the Log X strip behind, and it did not come
# back. Now the engine asks the viewer for each strip (wviewer::engine_hand,
# for the gesture wviewer::x_gesture_begin opened): the strips that showed
# the pointed strip's span before the gesture take its window
# (wviewer::x_withs, the wheel's question), a Log X strip begins at its
# result's lowest point where the window begins at zero or below
# (wviewer::x_handed), and every other strip is left on its window. A Log X
# strip that was with the pointed strip and has no place at all (the whole
# window left of its first point) is marked in the model (`xlost`), one
# sentence says so, and it goes with the others again when their window
# comes back (wviewer::x_lost_with), by the engine's pan, the wheel and the
# keys alike.
#
# Bands
#   J2274-A  (both arms) wviewer::engine_hand with no gesture open,
#            wviewer::x_lost_with and wviewer::x_lost_step, pure
#   J2274-1  a box and a pan on a time strip beside a noise strip of another
#            result, and on the noise strip; `u` and `U`
#   J2274-2  a strip typed apart: a box and a pan on the others, and on it
#   J2274-3  strips on one span, one of them on Log X: a box as before
#   J2274-4  a pan below zero as the first gesture; a notch after it; back
#   J2274-5  the whole window left of the data by the middle button: the
#            mark, the one sentence, the way back; a Log X strip typed apart
#   J2274-6  the same by the keys Left and Right
#   J2274-7  what is handed as before: a strip that holds no waveform (one
#            Graph > Add Graph made, one a delete emptied), and a second
#            transient result on the pointed strip's window
#   J2274-8  Shared X Axis ticked, a noise strip beside two time strips: a
#            box and a pan are handed to every strip, as before
#   J2274-9  the lines of four drags left of the data, carried out again:
#            the mark, the sentence, the drag back by hand
#   J2274-10 the status line while a strip is left behind; the mark goes
#            after a box on the strip itself, after `f`, under Shared X when
#            the strips are together again; a window closed with a button
#            down
#   J2274-11 a box beside a Log X strip of the same result that is not on
#            the span; a pan below zero and back, then a box
#   J2274-S  two graphs embedded in a SHEET: a box and a pan as before
#   J2274-L  (the session log on: --logdir) the lines of a box and a pan
#            beside a noise strip, and of a pan past the data, given again
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_wave_engine_box_pan_with_2274
#   tests/headless/run_suites.sh test_wave_engine_box_pan_with_2274
#   tests/headless/run_suites.sh --logdir test_wave_engine_box_pan_with_2274

source [file join [file dirname [info script]] scratch.tcl]
set scratch [test_scratch wave_engine_box_pan_with_2274]
source [file join [file dirname [info script]] wave_xy_lib.tcl]
set ::autosave_backup 0

## the X window of strip gi as its rect holds it (powers on a logarithmic X)
proc j_raw {key gi} {
    if {[catch {
        xschem new_schematic switch [ms_drw $key]
        set r [list [xschem getprop rect 2 $gi x1] [xschem getprop rect 2 $gi x2]]
    } e]} { return ERR:$e }
    return $r
}
proc j_raws {key} { set o {} ; set i -1 ; foreach lg [ms_logs $key] { incr i ; lappend o [j_raw $key $i] } ; return $o }
proc j_span {w lg} {
    set o {}
    foreach v $w {
        if {![string is double -strict $v]} { return "NOT-A-NUMBER:$w" }
        lappend o [expr {$lg ? pow(10.0, $v) : double($v)}]
    }
    return $o
}
proc j_spans {key} {
    set o {} ; set i -1
    foreach lg [ms_logs $key] { incr i ; lappend o [j_span [j_raw $key $i] $lg] }
    return $o
}
## 1 when two spans are one span: each end within a hundred-thousandth of the
## wider span (a rect keeps eight figures of an end)
proc j_same {a b} {
    if {[llength $a] != 2 || [llength $b] != 2} { return 0 }
    foreach x [concat $a $b] { if {![string is double -strict $x]} { return 0 } }
    set w [expr {max(abs([lindex $a 1] - [lindex $a 0]), abs([lindex $b 1] - [lindex $b 0]))}]
    foreach x $a y $b { if {abs($x - $y) > 1e-5 * $w} { return 0 } }
    return 1
}
proc j_agree {spans ref} { return [lmap s $spans {j_same $s $ref}] }
## a pixel inside the plot of strip gi
proc j_pt {key gi {fx 0.4} {fy 0.5}} {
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
proc j_box {key gi fa fb} {
    lassign [j_pt $key $gi $fa 0.75] pa ya
    lassign [j_pt $key $gi $fb 0.4] pb yb
    if {$pa eq {} || $pb eq {}} { return NOBOX }
    ms_ev $key <Motion> -x $pa -y $ya -state 0
    ms_ev $key <ButtonPress-3> -x $pa -y $ya -state 0
    ms_ev $key <B3-Motion> -x [expr {($pa + $pb) / 2}] -y [expr {($ya + $yb) / 2}] -state 1024
    ms_ev $key <B3-Motion> -x $pb -y $yb -state 1024
    ms_ev $key <ButtonRelease-3> -x $pb -y $yb -state 1024
    ms_ctx $key
    return ok
}
## a middle-button drag of dx pixels in strip gi (0: a press let go where it was)
proc j_pan {key gi dx} {
    lassign [j_pt $key $gi 0.5] px py
    if {$px eq {}} { return NOBOX }
    ms_ev $key <Motion> -x $px -y $py -state 0
    ms_ev $key <ButtonPress-2> -x $px -y $py -state 0
    if {$dx != 0} {
        ms_ev $key <B2-Motion> -x [expr {$px + $dx / 2}] -y $py -state 512
        ms_ev $key <B2-Motion> -x [expr {$px + $dx}] -y $py -state 512
    }
    ms_ev $key <ButtonRelease-2> -x [expr {$px + $dx}] -y $py -state 512
    ms_ctx $key
    return ok
}
## The engine is told the pointer's place by the generated Motion, and by every
## event of the window system's own too: a FocusIn of any window of the
## program (the focus coming back as a form closes) reaches it with pixel 0,0
## (an Expose with a pixel of the top row), is handled in the Motion's turn and
## leaves the engine's pointer in the first strip; a key, which names its strip by the engine's pointer,
## then acts for that strip. The Motion is given again until the engine's
## pointer names strip gi; nothing is waited for, each turn empties the queue.
proc j_point {key gi px py} {
    for {set i 0} {$i < 20} {incr i} {
        ms_ev $key <Motion> -x $px -y $py -state 0
        if {[pcall wviewer::graph_at_pointer [ms_drw $key]] == $gi} { return 1 }
    }
    return 0
}
## a wheel notch with the pointer in strip gi: btn 4 is up (in), 5 down (out);
## state 1 Shift, 4 Ctrl
proc j_wheel {key gi btn state {fx 0.5}} {
    lassign [j_pt $key $gi $fx] px py
    if {$px eq {}} { return NOBOX }
    incr ::j_clock 10000
    if {![j_point $key $gi $px $py]} { return NOPOINTER }
    ms_ev $key <ButtonPress-$btn> -x $px -y $py -state $state
    ms_ev $key <ButtonRelease-$btn> -x $px -y $py -state $state
    ms_ctx $key
    return ok
}
## a key with the pointer in strip gi, the keyboard on the plot first
proc j_key {key gi sym} {
    if {![ms_focus $key]} { return NOFOCUS }
    lassign [j_pt $key $gi 0.5] px py
    if {$px eq {}} { return NOBOX }
    incr ::j_clock 10000
    if {![j_point $key $gi $px $py]} { return NOPOINTER }
    ms_ev $key <KeyPress-$sym> -x $px -y $py
    ms_ev $key <KeyRelease-$sym> -x $px -y $py
    ms_ctx $key
    return ok
}
## what the Command window is told while `script` runs
proc j_said {script} {
    set ::j_lines {}
    rename ::wviewer::echo ::wviewer::echo_j2274
    proc ::wviewer::echo {args} { lappend ::j_lines [lindex $args 0] ; return }
    catch {uplevel 1 $script}
    rename ::wviewer::echo {}
    rename ::wviewer::echo_j2274 ::wviewer::echo
    return $::j_lines
}
## a transient of 10 ns on one strip for each entry of `logs` (1: on Log X by
## the axis menu); nothing zoomed (the full view)
proc j_tran {sub logs} {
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
proc j_noise_file {path d1 d2} {
    set f [open $path w] ; fconfigure $f -translation binary ; set np 21
    puts -nonewline $f "Title: j2274 fixture\nDate: Tue Dec  8 00:00:00  2026\nPlotname: Noise Spectral Density Curves\nFlags: real\nNo. Variables: 3\nNo. Points: $np\nVariables:\n\t0\tfrequency\tfrequency\n\t1\tonoise_spectrum\tvoltage-density\n\t2\tinoise_spectrum\tvoltage-density\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set fr [expr {pow(10.0, $d1 + ($d2 - $d1) * $i / ($np - 1.0))}]
        set m [expr {1e-6 / (1.0 + $i)}]
        puts -nonewline $f [binary format q3 [list $fr $m [expr {2 * $m}]]]
    }
    close $f
}
## a transient of 10 ns on two strips and a noise result of 1 kHz to 100 kHz
## read beside it, its spectrum on a third strip of its own (issue 2073's door)
proc j_other {sub} {
    set key [ms_session $sub tbms]
    ms_tran $::ms_raw 10e-9 1.0
    set nf [file join [file dirname $::ms_raw] beside_noise.raw]
    j_noise_file $nf 3 5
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
## the width of strip gi's plot in pixels
proc j_width {key gi} {
    set b [ms_box $key $gi]
    if {[llength $b] != 4} { return 0 }
    return [expr {[lindex $b 2] - [lindex $b 0]}]
}
## 1 when strip gi of the model carries the mark of a strip that lost its place
proc j_marked {key gi} { return [expr {[dict exists [lindex [ms_gs $key] $gi] xlost] ? 1 : 0}] }
## the sentences of `lines` about a strip that lost its place
proc j_lost_said {lines} { return [llength [lsearch -all -glob $lines {*has no place for a window left of*}]] }

group J2274-A {
    set L {traces {{expr a name a vec v(a)}} logx 0}
    set G {traces {{expr b name b vec v(b)}} logx 1}
    set GM [dict replace $G xlost {-9.6 -9.3}]
    check "J2274-A WITH NO GESTURE OPEN THE ENGINE IS ANSWERED `hand:as` (wviewer::engine_hand): it writes the window as before this issue; so does a canvas that is no viewer's" \
        [list [pcall wviewer::engine_hand .no.such.drw 0 1 0 1e-9] [pcall wviewer::engine_hand {} 0 1 x y]] {hand:as hand:as}
    set low 2.5e-10
    set o {}
    foreach {gs wg wt lw} [list \
        [list $L $L $GM] {-3e-10 -1e-10} {-9.6 -9.3} $low \
        [list $L $L $GM] {-1e-10 1e-10} {-9.6 -9.3} $low \
        [list $L $L $GM] {-3e-10 -1e-10} {-9 -8} $low \
        [list $L $L $GM] {-1e-10 5e-10} {-9.6 -9.3} $low \
        [list $L $L $G] {-3e-10 -1e-10} {-9.6 -9.3} $low \
        [list $L $L $GM] {-3e-10 -1e-10} {-9.6 -9.3} {} \
        [list $L $L [dict replace $GM logx 0]] {-3e-10 -1e-10} {-9.6 -9.3} $low \
        [list $L $L [dict replace $GM traces {{expr n name n vec onoise rawfile /x/n.raw sim_type noise}}]] {-3e-10 -1e-10} {-9.6 -9.3} $low] {
        lappend o [pcall wviewer::x_lost_with $gs 0 2 $wg $wt $lw]
    }
    check "J2274-A A MARKED STRIP IS WITH THE POINTED ONE WHILE THAT ONE HAS NO PLACE ON IT (wviewer::x_lost_with; a Log X strip marked on 0.25 to 0.5 ns, its result's lowest point 0.25 ns): the pointed linear strip wholly below zero -> with; ending below the lowest point -> with; the marked strip no longer on the window it was marked on -> not; the pointed strip's window reaches the data -> not (the windows decide there); no mark -> not; the lowest point not known -> not; the strip turned to Linear X -> not; a strip of another result -> not" \
        $o {1 1 0 0 0 0 0 0}
    set s1 [pcall wviewer::x_lost_step [list $L $L $G] 0 2 {-3e-10 -1e-10} {} {-9.6 -9.3}]
    set s2 [pcall wviewer::x_lost_step [list $L $L $GM] 0 2 {-3e-10 -1e-10} {} {-9.6 -9.3}]
    set s3 [pcall wviewer::x_lost_step [list $L $L $GM] 0 2 {-1e-10 5e-10} {-9.6 -9.3} {-9.6 -9.3}]
    set s4 [pcall wviewer::x_lost_step [list $L $L $G] 0 2 {} {} {-9.6 -9.3}]
    set s5 [pcall wviewer::x_lost_step [list $G $G $L] 0 2 {400 401} {} {1e-9 2e-9}]
    check "J2274-A THE MARK IS SET AT THE STEP THAT HANDS THE STRIP NOTHING AND TAKEN OFF AT THE STEP THAT HANDS IT A WINDOW (wviewer::x_lost_step): a linear window with no place, nothing handed -> the strip marked on the window it shows, newly; marked already on that window -> not newly; a window handed -> the mark off; the pointed strip itself did not step -> no mark; a linear strip left behind by powers no number holds -> no mark (the Log X strip's case alone)" \
        [list [wviewer::dget [lindex $s1 0] xlost -] [lindex $s1 1] [wviewer::dget [lindex $s2 0] xlost -] [lindex $s2 1] \
              [dict exists [lindex $s3 0] xlost] [lindex $s3 1] [dict exists [lindex $s4 0] xlost] [dict exists [lindex $s5 0] xlost]] \
        {{-9.6 -9.3} 1 {-9.6 -9.3} 0 0 0 0 0}
    check "J2274-A THE DUST A PAN OUT AND BACK LEAVES WHERE ZERO STOOD (wviewer::x_dust_off, asked by wviewer::x_with between two scales): a lower end within a millionth of the window's width from zero is zero; a linear strip a hair above zero and a Log X strip on its lowest point with the same upper end are WITH each other; a lower end a thousandth of the width up is no dust" \
        [list [pcall wviewer::x_dust_off {3.465e-17 1e-8}] [pcall wviewer::x_dust_off {-2.46e-15 1e-7}] [pcall wviewer::x_dust_off {1e-11 1e-8}] \
              [pcall wviewer::x_with [list $L $G] 0 1 {3.465e-17 1e-8} [list [expr {log10(2.5e-10)}] -8.0] 2.5e-10 2.5e-10] \
              [pcall wviewer::x_with [list $L $G] 0 1 {1e-11 1e-8} [list [expr {log10(2.5e-10)}] -8.0] 2.5e-10 2.5e-10]] \
        {{0.0 1e-8} {0.0 1e-7} {1e-11 1e-8} 1 0}
    check "J2274-A THE STRIPS SHARED X GIVES ONE WINDOW (wviewer::x_shared_in, the condition of the rebuild under Shared X): every strip of the sub-window; where the first strip's X kind is the user's, only the first strip and the strips whose kind is the user's too" \
        [list [pcall wviewer::x_shared_in [list $G $G $L] 0 2] [pcall wviewer::x_shared_in [list $G $G $L] 0 0] \
              [pcall wviewer::x_shared_in [list [dict replace $G xkindby user] $G [dict replace $L xkindby user]] 0 1] \
              [pcall wviewer::x_shared_in [list [dict replace $G xkindby user] $G [dict replace $L xkindby user]] 0 2] \
              [pcall wviewer::x_shared_in [list [dict replace $G xkindby user] $G $L] 0 0]] {1 1 0 1 1}
}

if {$GUI} {
    set ::j_clock 1000000
    if {[info commands wviewer::zoom_clock] ne {}} { rename wviewer::zoom_clock wviewer::__j_zoom_clock }
    proc wviewer::zoom_clock {} { return $::j_clock }

    group J2274-1 {
        set key [j_other j1]
        set t [list [ms_axes $key 0 {x1 1e-9 x2 9e-9}] [ms_axes $key 1 {x1 1e-9 x2 9e-9}]]
        pcall wviewer::clear_history $key
        set full [j_spans $key]
        set n0 [j_raw $key 2]
        set r [j_box $key 0 0.3 0.6]
        set s [j_spans $key]
        check "J2274-1 A RIGHT-BUTTON BOX ON A TIME STRIP BESIDE A NOISE STRIP OF ANOTHER RESULT (two strips of a 10 ns transient on 1 to 9 ns, a noise spectrum of 1 kHz to 100 kHz on a third): the two time strips are on the box, inside the run; the noise strip is NOT handed the box's times, it stays on its sweep" \
            [list $t $r [j_same $n0 {3 5}] [j_same [j_raw $key 2] {3 5}] [j_same [lindex $s 0] [lindex $s 1]] [expr {![j_same [lindex $s 0] [lindex $full 0]]}] [expr {[lindex $s 0 0] > 1e-9 && [lindex $s 0 1] < 9e-9}]] {{ok ok} ok 1 1 1 1 1}
        ms_keyu $key
        check "J2274-1 ...ONE `u`: the time strips back on 1 to 9 ns, the noise strip on its sweep" \
            [list [j_agree [lrange [j_spans $key] 0 1] [lindex $full 0]] [j_same [j_raw $key 2] {3 5}]] {{1 1} 1}
        ms_keyU $key
        check "J2274-1 ...`U`: the box again on the two time strips, the noise strip on its sweep" \
            [list [j_agree [lrange [j_spans $key] 0 1] [lindex $s 0]] [j_same [j_raw $key 2] {3 5}]] {{1 1} 1}
        set s1 [j_spans $key]
        set r [j_pan $key 0 -100]
        set s2 [j_spans $key]
        check "J2274-1 A MIDDLE-BUTTON PAN ON THE TIME STRIP: the two time strips move together; the noise strip stays on its sweep" \
            [list $r [expr {![j_same [lindex $s2 0] [lindex $s1 0]]}] [j_same [lindex $s2 0] [lindex $s2 1]] [j_same [j_raw $key 2] {3 5}]] {ok 1 1 1}
        set r [j_box $key 2 0.3 0.6]
        set s3 [j_spans $key]
        check "J2274-1 A BOX ON THE NOISE STRIP: the noise strip is on the box, in hertz; the time strips are not handed hertz, they stay where they were (they were written the box's hertz as seconds)" \
            [list $r [expr {![j_same [j_raw $key 2] {3 5}]}] [expr {[lindex $s3 2 0] > 1e3 && [lindex $s3 2 1] < 1e5}] [j_agree [lrange $s3 0 1] [lindex $s2 0]]] {ok 1 1 {1 1}}
        set r [j_pan $key 2 -100]
        set s4 [j_spans $key]
        check "J2274-1 A PAN ON THE NOISE STRIP: it moves; the time strips stay" \
            [list $r [expr {![j_same [lindex $s4 2] [lindex $s3 2]]}] [j_agree [lrange $s4 0 1] [lindex $s2 0]]] {ok 1 {1 1}}
        check "J2274-1 no error in the background" $::ms_bg {}
        ms_done $key
    }
    group J2274-2 {
        set key [j_tran j2 {0 0 0}]
        set t [ms_axes $key 2 {x1 1e-9 x2 2e-9}]
        pcall wviewer::clear_history $key
        set full [j_spans $key]
        set r [j_box $key 0 0.3 0.6]
        set s [j_spans $key]
        check "J2274-2 A STRIP TYPED APART IN Graph > Axes... (1 to 2 ns, beside two strips on the whole run of 10 ns, Shared X off): a box on the first strip puts the strip that was on its span on the box and leaves the typed strip on 1 to 2 ns (it was put on the box)" \
            [list $t $r [j_same [lindex $s 0] [lindex $s 1]] [expr {![j_same [lindex $s 0] [lindex $full 0]]}] [j_same [lindex $s 2] {1e-9 2e-9}]] {ok ok 1 1 1}
        ms_keyu $key
        check "J2274-2 ...`u`: the two strips on the whole run again, the typed strip on 1 to 2 ns" \
            [list [j_agree [lrange [j_spans $key] 0 1] [lindex $full 0]] [j_same [lindex [j_spans $key] 2] {1e-9 2e-9}]] {{1 1} 1}
        set r [j_pan $key 0 -100]
        set s [j_spans $key]
        check "J2274-2 ...a middle-button pan on the first strip: the two strips move together, the typed strip stays on 1 to 2 ns" \
            [list $r [j_same [lindex $s 0] [lindex $s 1]] [expr {![j_same [lindex $s 0] [lindex $full 0]]}] [j_same [lindex $s 2] {1e-9 2e-9}]] {ok 1 1 1}
        set r [j_box $key 2 0.3 0.6]
        set s2 [j_spans $key]
        check "J2274-2 ...a box ON the typed strip: it zooms; the two strips that were not on its span stay" \
            [list $r [expr {![j_same [lindex $s2 2] {1e-9 2e-9}]}] [j_agree [lrange $s2 0 1] [lindex $s 0]]] {ok 1 {1 1}}
        check "J2274-2 no error in the background" $::ms_bg {}
        ms_done $key
    }
    group J2274-3 {
        set key [j_tran j3 {0 0 1}]
        set r [j_box $key 0 0.3 0.6]
        set s [j_spans $key]
        check "J2274-3 STRIPS ON ONE SPAN, THE THIRD ON LOG X, a box on the first: all three on the box, the Log X strip in its powers, as before this issue (issue 2141)" \
            [list $r [j_agree $s [lindex $s 0]] [expr {[lindex $s 0 0] > 1e-9}]] {ok {1 1 1} 1}
        set r [j_pan $key 2 -80]
        set s [j_spans $key]
        check "J2274-3 ...a pan on the Log X strip: all three move on one span, as before" [list $r [j_agree $s [lindex $s 0]]] {ok {1 1 1}}
        check "J2274-3 no error in the background" $::ms_bg {}
        ms_done $key
    }
    group J2274-4 {
        set key [j_tran j4 {0 0 1}]
        set full [j_spans $key]
        set r [j_pan $key 0 60]
        set s [j_spans $key]
        check "J2274-4 A MIDDLE-BUTTON DRAG OF 60 PIXELS TO THE RIGHT AS THE FIRST GESTURE (the whole run in view, the third strip on Log X from the run's lowest time): the linear strips begin below zero, and the Log X strip, which has no place there, begins at the lowest time and ENDS WHERE THE LINEAR STRIPS END (it was left on the whole run)" \
            [list $r [expr {[lindex $s 0 0] < 0}] [j_same [lindex $s 0] [lindex $s 1]] \
                  [expr {abs([lindex $s 2 0] - [lindex $full 2 0]) < 1e-6 * [lindex $full 2 0]}] \
                  [expr {abs([lindex $s 2 1] - [lindex $s 0 1]) < 1e-5 * [lindex $s 0 1]}]] {ok 1 1 1 1}
        j_wheel $key 0 4 4 0.5
        set s2 [j_spans $key]
        check "J2274-4 ...one Ctrl-wheel notch in on the first strip after it: the Log X strip still ends where the linear strips end (the strips were hundreds of pixels apart)" \
            [list [expr {![j_same [lindex $s2 0] [lindex $s 0]]}] [expr {abs([lindex $s2 2 1] - [lindex $s2 0 1]) < 1e-5 * [lindex $s2 0 1]}]] {1 1}
        ms_keyu $key
        set r [j_pan $key 0 -60]
        set s3 [j_spans $key]
        check "J2274-4 ...`u` (the notch) and the drag back: the linear strips on the whole run, the Log X strip on its own start and their end" \
            [list $r [j_agree [lrange $s3 0 1] [lindex $full 0]] [j_same [lindex $s3 2] [lindex $full 2]]] {ok {1 1} 1}
        check "J2274-4 no error in the background" $::ms_bg {}
        ms_done $key
    }
    group J2274-5 {
        set key [j_tran j5 {0 0 1}]
        foreach gi {0 1 2} { ms_axes $key $gi {x1 0.3e-9 x2 0.5e-9} }
        pcall wviewer::clear_history $key
        set s0 [j_spans $key]
        set dx [expr {int(0.45 * [j_width $key 0])}]
        set said [j_said { for {set i 0} {$i < 4} {incr i} { j_pan $key 0 $dx } }]
        set sm [j_spans $key]
        check "J2274-5 THE WHOLE WINDOW LEFT OF THE DATA BY THE MIDDLE BUTTON (every strip on 0.3 to 0.5 ns, the third on Log X, the run's lowest time 0.25 ns; four drags to the right): the linear strips end below the lowest time, the Log X strip stays on a window above zero and is MARKED in the model, and ONE sentence says so" \
            [list [j_agree $s0 [lindex $s0 0]] [expr {$dx > 20}] [expr {[lindex $sm 0 1] < 2.5e-10}] [expr {[lindex $sm 2 0] > 0}] [j_marked $key 2] [j_lost_said $said]] {{1 1 1} 1 1 1 1 1}
        if {[llength $said]} { puts "note: the sentence: [lindex $said 0]" }
        set said [j_said { for {set i 0} {$i < 4} {incr i} { j_pan $key 0 [expr {-$dx}] } }]
        set s1 [j_spans $key]
        check "J2274-5 ...AND THE FOUR DRAGS BACK: the linear strips are on 0.3 to 0.5 ns and the Log X strip is WITH them again, as the middle button brought it back before this issue (the mark is what brings it back now that only the strips on the pointed strip's span are handed a pan); the mark is off and nothing more is said" \
            [list [j_agree [lrange $s1 0 1] [lindex $s0 0]] [j_same [lindex $s1 2] [lindex $s1 0]] [j_marked $key 2] [j_lost_said $said]] {{1 1} 1 0 0}
        ms_done $key
        ## the same drags beside a Log X strip the designer typed apart
        set key [j_tran j5t {0 0 1}]
        set r [list [ms_axes $key 0 {x1 0.3e-9 x2 0.5e-9}] [ms_axes $key 1 {x1 0.3e-9 x2 0.5e-9}] [ms_axes $key 2 {x1 1e-9 x2 2e-9}]]
        pcall wviewer::clear_history $key
        set t0 [j_raw $key 2]
        set dx [expr {int(0.45 * [j_width $key 0])}]
        set said [j_said {
            for {set i 0} {$i < 4} {incr i} { j_pan $key 0 $dx }
            set tm [j_raw $key 2]
            for {set i 0} {$i < 4} {incr i} { j_pan $key 0 [expr {-$dx}] }
        }]
        set s1 [j_spans $key]
        check "J2274-5 A LOG X STRIP TYPED APART (1 to 2 ns beside two linear strips on 0.3 to 0.5 ns), the same eight drags on the first strip: the typed strip is never handed the pan (it stands on 1 to 2 ns at the far end and at the end; it was carried along while the window had a place), is not marked, and nothing is said" \
            [list $r [expr {$tm eq $t0}] [expr {[j_raw $key 2] eq $t0}] [j_same [lindex $s1 0] {0.3e-9 0.5e-9}] [j_marked $key 2] [j_lost_said $said]] {{ok ok ok} 1 1 1 0 0}
        check "J2274-5 no error in the background" $::ms_bg {}
        ms_done $key
    }
    group J2274-6 {
        set key [j_tran j6 {0 0 1}]
        foreach gi {0 1 2} { ms_axes $key $gi {x1 0.3e-9 x2 0.5e-9} }
        pcall wviewer::clear_history $key
        set s0 [j_spans $key]
        set said [j_said { for {set i 0} {$i < 30} {incr i} { j_key $key 0 Left } }]
        set sm [j_spans $key]
        check "J2274-6 THE SAME BY THE KEYS (thirty keys Left on the first strip past the run's lowest time): the Log X strip is left on a window above zero, MARKED, and ONE sentence says so, at the key that first handed it nothing" \
            [list [expr {[lindex $sm 0 1] < 2.5e-10}] [expr {[lindex $sm 2 0] > 0}] [j_marked $key 2] [j_lost_said $said]] {1 1 1 1}
        set said [j_said { for {set i 0} {$i < 30} {incr i} { j_key $key 0 Right } }]
        set s1 [j_spans $key]
        set back {}
        foreach a $s1 b $s0 { foreach x $a y $b { lappend back [expr {abs($x - $y) <= 1e-7 * abs($y)}] } }
        check "J2274-6 ...thirty keys Right: every strip is back on 0.3 to 0.5 ns, the Log X strip with them; the mark is off, nothing more is said" \
            [list $back [j_marked $key 2] [j_lost_said $said]] {{1 1 1 1 1 1} 0 0}
        check "J2274-6 no error in the background" $::ms_bg {}
        ms_done $key
    }
    group J2274-7 {
        ## a strip Graph > Add Graph made beside two strips with waveforms
        set key [j_tran j7a {0 0}]
        pcall wviewer::add_graph $key ; update
        pcall wviewer::clear_history $key
        set r [j_box $key 0 0.3 0.6]
        set s [j_spans $key]
        check "J2274-7 A STRIP THAT HOLDS NO WAVEFORM IS HANDED A BOX AS BEFORE THIS ISSUE (a third strip made by Graph > Add Graph, on 0 to 10 us; a box on the first strip): all three are on the box" \
            [list $r [j_agree $s [lindex $s 0]] [expr {[lindex $s 0 0] > 1e-9 && [lindex $s 0 1] < 9e-9}]] {ok {1 1 1} 1}
        set r [j_pan $key 0 -80]
        set s [j_spans $key]
        check "J2274-7 ...and a pan on the first strip: all three move on one span, as before" [list $r [j_agree $s [lindex $s 0]]] {ok {1 1 1}}
        ms_done $key
        ## a strip a delete emptied, put on a window of its own
        set key [j_tran j7b {0 0 0}]
        pcall wviewer::delete_items {} {{2 0}} {} $key
        update
        set t [ms_axes $key 2 {x1 1e-9 x2 2e-9}]
        pcall wviewer::clear_history $key
        set full [j_spans $key]
        set r [j_box $key 0 0.3 0.6]
        set s [j_spans $key]
        check "J2274-7 A STRIP A DELETE EMPTIED, ON A WINDOW OF ITS OWN (1 to 2 ns typed), IS HANDED A BOX AS BEFORE THIS ISSUE (what an emptied strip shows is not this issue's): a box on the first strip puts all three on the box" \
            [list $t [j_same [lindex $full 2] {1e-9 2e-9}] $r [j_agree $s [lindex $s 0]] [expr {![j_same [lindex $s 0] [lindex $full 0]]}]] {ok 1 ok {1 1 1} 1}
        ms_keyu $key
        set r [j_box $key 2 0.3 0.6]
        set s [j_spans $key]
        check "J2274-7 ...and after `u` a box IN the emptied strip is read by its own labels (inside 1 to 2 ns) and handed to every strip, as before this issue" \
            [list $r [j_agree $s [lindex $s 2]] [expr {[lindex $s 2 0] > 1e-9 && [lindex $s 2 1] < 2e-9}]] {ok {1 1 1} 1}
        ms_done $key
        ## a second transient result on a strip of its own, on the same window
        set key [ms_session j7c tbms]
        ms_tran $::ms_raw 10e-9 1.0
        set f2 [file join [file dirname $::ms_raw] beside_tran.raw]
        set fd [open $f2 w] ; fconfigure $fd -translation binary
        puts -nonewline $fd "Title: j2274 fixture\nDate: Tue Dec  8 00:00:00  2026\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: 2\nNo. Points: 41\nVariables:\n\t0\ttime\ttime\n\t1\tv(c)\tvoltage\nBinary:\n"
        for {set i 0} {$i < 41} {incr i} { puts -nonewline $fd [binary format q2 [list [expr {10e-9 * $i / 40.0}] [expr {$i / 40.0}]]] }
        close $fd
        pcall wviewer::open $key ; ms_ready $key
        pcall wviewer::attach_raw $key $::ms_raw tran
        pcall wviewer::add_trace $key 0 v(a)
        pcall wviewer::add_graph $key
        pcall wviewer::add_trace $key 1 v(b)
        pcall xschem new_schematic switch [ms_drw $key]
        pcall xschem raw read $f2 tran
        foreach d [dict get [wviewer::rawinfo_parse [xschem raw info]] dbs] {
            if {[dict get $d path] eq $::ms_raw} { pcall xschem raw switch [dict get $d idx] }
        }
        pcall wviewer::add_graph $key
        pcall wviewer::add_trace $key 2 v(c)
        update
        foreach gi {0 1 2} { ms_axes $key $gi {x1 1e-9 x2 9e-9} }
        pcall wviewer::clear_history $key
        set gs [ms_gs $key]
        set res [list [pcall wviewer::strip_results [lindex $gs 0]] [pcall wviewer::strip_results [lindex $gs 2]]]
        if {[lindex $res 0] eq [lindex $res 1] || [llength [lindex $res 1]] != 1} {
            puts "skip: J2274-7 a second transient result could not be put on a strip of its own here ($res)"
        } else {
            set r [j_box $key 0 0.3 0.6]
            set s [j_spans $key]
            check "J2274-7 TWO TRANSIENT RESULTS ON STRIPS OF THEIR OWN, ON ONE WINDOW (1 to 9 ns): a box on a strip of the first puts the strip of the second on the box too, as before this issue (a strip of the pointed strip's scale that shows its window goes with it, whatever result its curves are of)" \
                [list $r [j_agree $s [lindex $s 0]] [expr {[lindex $s 0 0] > 1e-9 && [lindex $s 0 1] < 9e-9}]] {ok {1 1 1} 1}
            set r [j_pan $key 2 -80]
            set s2 [j_spans $key]
            check "J2274-7 ...and a pan on the second result's strip moves all three" [list $r [j_agree $s2 [lindex $s2 0]] [expr {![j_same [lindex $s2 0] [lindex $s 0]]}]] {ok {1 1 1} 1}
        }
        check "J2274-7 no error in the background" $::ms_bg {}
        ms_done $key
    }
    ## --- Shared X Axis ticked: one window for every strip, as before -------
    group J2274-8 {
        set key [j_other j8]
        foreach gi {0 1} { ms_axes $key $gi {x1 1e-9 x2 9e-9} }
        ms_shared $key 1
        pcall wviewer::clear_history $key
        set s0 [j_spans $key]
        set r [j_box $key 0 0.3 0.6]
        set s [j_spans $key]
        check "J2274-8 SHARED X TICKED, a noise strip beside two time strips (Shared X has put the three on the first strip's window, 1 to 9 ns): a box on the first strip is handed to all three as before this issue, the noise strip too (Shared X is one window for every strip of the sub-window; the noise strip must not stand apart with Shared X ticked)" \
            [list [j_agree $s0 [lindex $s0 0]] $r [expr {![j_same [lindex $s 0] [lindex $s0 0]]}] [j_agree $s [lindex $s 0]]] {{1 1 1} ok 1 {1 1 1}}
        ms_keyu $key
        check "J2274-8 ...ONE `u` gives the three back on the window Shared X showed" [j_agree [j_spans $key] [lindex $s0 0]] {1 1 1}
        set r [j_pan $key 0 -120]
        set s2 [j_spans $key]
        check "J2274-8 ...and a middle-button pan on the first strip moves all three" \
            [list $r [expr {![j_same [lindex $s2 0] [lindex $s0 0]]}] [j_agree $s2 [lindex $s2 0]]] {ok 1 {1 1 1}}
        set r [j_box $key 2 0.3 0.6]
        set s3 [j_spans $key]
        check "J2274-8 ...and a box on the NOISE strip is handed to the time strips, as before" \
            [list $r [expr {![j_same [lindex $s3 2] [lindex $s2 2]]}] [j_agree $s3 [lindex $s3 2]]] {ok 1 {1 1 1}}
        check "J2274-8 no error in the background" $::ms_bg {}
        ms_done $key
    }
    ## ONE middle-button drag in strip gi of n motions of `step` pixels each
    proc j_long {key gi n step} {
        lassign [j_pt $key $gi 0.5] px py
        if {$px eq {}} { return NOBOX }
        ms_ev $key <Motion> -x $px -y $py -state 0
        ms_ev $key <ButtonPress-2> -x $px -y $py -state 0
        for {set i 1} {$i <= $n} {incr i} { ms_ev $key <B2-Motion> -x [expr {$px + $i * $step}] -y $py -state 512 }
        ms_ev $key <ButtonRelease-2> -x [expr {$px + $n * $step}] -y $py -state 512
        ms_ctx $key
        return ok
    }
    ## the word the status line holds (wviewer::status_note), {} for none
    proc j_note {key} { return [expr {[info exists ::wviewer::stnote($key)] ? $::wviewer::stnote($key) : {}}] }
    ## --- the lines of the drags, carried out again -------------------------
    group J2274-9 {
        set key [j_tran j9a {0 0 1}]
        foreach gi {0 1 2} { ms_axes $key $gi {x1 0.3e-9 x2 0.5e-9} }
        pcall wviewer::clear_history $key
        set dx [expr {int(0.45 * [j_width $key 0])}]
        set lgs [ms_logs $key]
        set steps {}
        for {set i 0} {$i < 4} {incr i} {
            set b [j_raws $key]
            j_pan $key 0 $dx
            set a [j_raws $key]
            set line {}
            foreach gi {0 1 2} {
                if {[lindex $a $gi] eq [lindex $b $gi]} { continue }
                set pre [expr {[lindex $lgs $gi] ? {10^} : {}}]
                lappend line $gi [list x1 $pre[lindex $a $gi 0] x2 $pre[lindex $a $gi 1]]
            }
            lappend steps $line
        }
        set sess [list [j_marked $key 2] [llength [lindex $steps 3]]]
        j_pan $key 0 [expr {-$dx}]
        set sback [j_spans $key]
        ms_done $key
        set key [j_tran j9b {0 0 1}]
        foreach gi {0 1 2} { ms_axes $key $gi {x1 0.3e-9 x2 0.5e-9} }
        pcall wviewer::clear_history $key
        set said [j_said { foreach line $steps { pcall wviewer::zoom_to $key $line pan } }]
        set rep [list [j_marked $key 2] [j_lost_said $said]]
        j_pan $key 0 [expr {-$dx}]
        set rback [j_spans $key]
        check "J2274-9 THE LINES OF FOUR DRAGS THAT TOOK THE WINDOW LEFT OF THE DATA, CARRIED OUT AGAIN (wviewer::zoom_to ... pan, what a replay of the session log does) ON A VIEWER BUILT THE SAME WAY: the Log X strip takes the mark and the sentence is said once, as in the session; and the first drag back by hand brings the Log X strip back with the others, on the windows the session's own first drag back gave (after a replay the strip stayed behind)" \
            [list $sess $rep [j_agree $rback [lindex $rback 0]] [lmap a $rback b $sback {j_same $a $b}]] {{1 4} {1 1} {1 1 1} {1 1 1}}
        check "J2274-9 no error in the background" $::ms_bg {}
        ms_done $key
    }
    ## --- the mark goes when what it says is over; the status line ----------
    group J2274-10 {
        set key [j_tran j10 {0 0 1}]
        foreach gi {0 1 2} { ms_axes $key $gi {x1 0.3e-9 x2 0.5e-9} }
        pcall wviewer::clear_history $key
        set dx [expr {int(0.45 * [j_width $key 0])}]
        for {set i 0} {$i < 4} {incr i} { j_pan $key 0 $dx }
        check "J2274-10 WHILE THE LOG X STRIP IS LEFT BEHIND THE STATUS LINE OF THE WAVEFORMS WINDOW SAYS SO in a short form (the one sentence is the Command window's, which lies under the Waveforms window): the strip's number, as the sentence counts it, and the way out" \
            [list [j_marked $key 2] [j_note $key]] {1 {Log X strip 2 left behind: f shows all}}
        set r [j_box $key 2 0.3 0.6]
        check "J2274-10 ...A BOX ON THE LOG X STRIP ITSELF: the mark goes, and the status line no longer says the strip is left behind (the mark stayed in the model and went into a saved state as it stood)" \
            [list $r [j_marked $key 2] [string match {*left behind*} [j_note $key]]] {ok 0 0}
        ms_done $key
        set key [j_tran j10f {0 0 1}]
        foreach gi {0 1 2} { ms_axes $key $gi {x1 0.3e-9 x2 0.5e-9} }
        pcall wviewer::clear_history $key
        for {set i 0} {$i < 4} {incr i} { j_pan $key 0 $dx }
        set m0 [j_marked $key 2]
        set r [j_key $key 0 f]
        set s [j_spans $key]
        check "J2274-10 ...`f`: every strip shows the run, the mark is gone and the status line with it (the mark stayed after f)" \
            [list $m0 $r [j_same [lindex $s 0] {0 1e-8}] [j_marked $key 2] [string match {*left behind*} [j_note $key]]] {1 ok 1 0 0}
        ms_done $key
        set key [j_tran j10s {0 0 1}]
        ms_shared $key 1
        ms_axes $key 0 {x1 0.3e-9 x2 0.5e-9}
        pcall wviewer::clear_history $key
        for {set i 0} {$i < 4} {incr i} { j_pan $key 0 $dx }
        set m0 [j_marked $key 2]
        for {set i 0} {$i < 4} {incr i} { j_pan $key 0 [expr {-$dx}] }
        set s [j_spans $key]
        check "J2274-10 ...SHARED X TICKED, FOUR DRAGS OUT AND FOUR BACK: the three strips are together again and the mark and the status line's word are gone" \
            [list $m0 [j_agree $s [lindex $s 0]] [j_marked $key 2] [string match {*left behind*} [j_note $key]]] {1 {1 1 1} 0 0}
        ms_done $key
        set key [j_tran j10t {0 0 1}]
        ms_shared $key 1
        pcall wviewer::clear_history $key
        j_box $key 0 0.03 0.11
        j_long $key 0 60 40
        set m1 [j_marked $key 2]
        ms_keyu $key
        ms_keyU $key
        set m2 [j_marked $key 2]
        j_long $key 0 60 -40
        set s [j_spans $key]
        check "J2274-10 ...SHARED X TICKED, A BOX NEAR THE START OF THE RUN, ONE LONG DRAG LEFT OF THE DATA, `u`, `U`, THEN THE DRAG BACK: the mark that `U` brought back goes when the three strips are together again, the status line's word with it, and a state taken then holds no mark (the mark stood with the strips together and went into the state)" \
            [list $m1 $m2 [j_agree $s [lindex $s 0]] [j_marked $key 2] [string match {*left behind*} [j_note $key]] [regexp -all xlost [pcall wviewer::snapshot $key {}]]] {1 1 {1 1 1} 0 0 0}
        ms_done $key
        set key [j_tran j10x {0 0}]
        lassign [j_pt $key 0 0.5] px py
        ms_ev $key <Motion> -x $px -y $py -state 0
        ms_ev $key <ButtonPress-2> -x $px -y $py -state 0
        set open1 [info exists ::wviewer::xgest($key)]
        ms_done $key
        check "J2274-10 THE WAVEFORMS WINDOW CLOSED WITH THE MIDDLE BUTTON DOWN: the gesture that was open goes with the window (it stayed until the next gesture)" \
            [list $open1 [info exists ::wviewer::xgest($key)]] {1 0}
        set key [j_tran j10e {0 0}]
        lassign [j_pt $key 0 0.5] px py
        ms_ev $key <Motion> -x $px -y $py -state 0
        ms_ev $key <ButtonPress-2> -x $px -y $py -state 0
        set had [info exists ::wviewer::xgest($key)]
        catch {set ::wviewer::xgest($key) [dict replace $::wviewer::xgest($key) ans {not a dict of answers at all}]}
        ms_ev $key <B2-Motion> -x [expr {$px + 30}] -y $py -state 512
        ms_ev $key <B2-Motion> -x [expr {$px + 60}] -y $py -state 512
        ms_ev $key <ButtonRelease-2> -x [expr {$px + 60}] -y $py -state 512
        ms_ctx $key
        set s [j_spans $key]
        check "J2274-10 THE ANSWERS OF THE OPEN GESTURE DAMAGED BETWEEN THE PRESS AND THE FIRST MOTION, THE OUTCOME (whichever side takes the error, the viewer's answer or the engine that asked): the drag is carried out, both strips moved together off the run's start, and no gesture is left open" \
            [list $had [j_agree $s [lindex $s 0]] [expr {![j_same [lindex $s 0] {0 1e-8}]}] [info exists ::wviewer::xgest($key)]] {1 {1 1} 1 0}
        ms_done $key
        check "J2274-10 no error in the background" $::ms_bg {}
    }
    ## --- a Log X strip of the same result that is not on the span ----------
    group J2274-11 {
        set key [j_tran j11 {0 0 1}]
        ms_axes $key 2 {x1 1e-9 x2 2e-9}
        pcall wviewer::clear_history $key
        set t0 [j_raw $key 2]
        set r [j_box $key 0 0.3 0.6]
        set s [j_spans $key]
        check "J2274-11 A BOX BESIDE A LOG X STRIP OF THE SAME RESULT THAT IS NOT ON THE SPAN (two linear strips on the whole run, the Log X strip typed to 1 to 2 ns): the two linear strips take the box and the Log X strip stays on its window (it was handed the box, in its powers)" \
            [list $r [j_same [lindex $s 0] [lindex $s 1]] [expr {[j_raw $key 2] eq $t0}] [expr {![j_same [lindex $s 0] [lindex $s 2]]}]] {ok 1 1 1}
        ms_keyu $key
        check "J2274-11 ...ONE `u` puts the two linear strips back on the run; the Log X strip is where it was" \
            [list [j_same [lindex [j_spans $key] 0] {0 1e-8}] [expr {[j_raw $key 2] eq $t0}]] {1 1}
        ms_done $key
        set key [j_tran j12 {0 0 1}]
        set s0 [j_spans $key]
        j_pan $key 0 700
        j_pan $key 0 -700
        set s1 [j_spans $key]
        set r [j_box $key 0 0.3 0.6]
        set s2 [j_spans $key]
        check "J2274-11 A PAN OF 700 PIXELS BELOW ZERO AND BACK, THEN A BOX: the Log X strip is back on the window it began on (the linear strips a hair off zero; it was sent eight decades down by that hair) and takes the box with them: all three on one span" \
            [list [j_same [lindex $s1 2] [lindex $s0 2]] $r [j_agree $s2 [lindex $s2 0]] [expr {![j_same [lindex $s2 0] [lindex $s0 0]]}]] {1 ok {1 1 1} 1}
        check "J2274-11 no error in the background" $::ms_bg {}
        ms_done $key
    }
    ## --- graphs embedded in a sheet: the engine's doors are shared ---------
    proc j_sheet_pix {gi wx1 wy1 wx2 wy2 fx} {
        set z [xschem get zoom] ; set xo [xschem get xorigin] ; set yo [xschem get yorigin]
        foreach fy {0.5 0.4 0.6 0.3 0.7} {
            set px [expr {int(($wx1 + ($wx2 - $wx1) * $fx + $xo) / $z)}]
            set py [expr {int(($wy1 + ($wy2 - $wy1) * $fy + $yo) / $z)}]
            if {[xschem get graph_plotbox_at $gi $px $py]} { return [list $px $py] }
        }
        return {}
    }
    proc j_rect {gi} { return [list [xschem getprop rect 2 $gi x1] [xschem getprop rect 2 $gi x2]] }
    group J2274-S {
        catch {xschem new_schematic switch .drw}
        catch {xschem select_all} ; catch {xschem delete} ; catch {xschem unselect_all} ; catch {xschem set_modify 0}
        xschem set rectcolor 2
        xschem rect 0 0 800 400 -1 {flags=graph x1=0 x2=1e-8} 0
        xschem rect 0 1000 800 1400 -1 {flags=graph x1=2e-9 x2=4e-9} 0
        catch {xschem raw clear}
        xschem raw new j2274.raw tran time 0 1e-8 1e-9
        xschem raw add v_a {time 1e8 *}
        xschem setprop rect 2 0 node v_a
        xschem setprop rect 2 1 node v_a
        xschem unselect_all
        catch {wm deiconify .} ; catch {raise .}
        for {set i 0} {$i < 100} {incr i} { catch {update} ; if {[winfo exists .drw] && [winfo ismapped .drw]} { break } ; after 20 }
        catch {xschem zoom_full} ; catch {update}
        set pa [j_sheet_pix 0 0 0 800 400 0.3]
        set pb [j_sheet_pix 0 0 0 800 400 0.6]
        if {[llength $pa] != 2 || [llength $pb] != 2} {
            puts "skip: J2274-S no pixel inside the sheet's graph could be found here"
        } else {
            lassign $pa ax ay ; lassign $pb bx by
            xschem callback .drw 6 $ax $ay 0 0 0 0
            xschem callback .drw 4 $ax $ay 0 3 0 0
            xschem callback .drw 6 $bx $by 0 0 0 1024
            xschem callback .drw 5 $bx $by 0 3 0 1024
            update
            set g0 [j_rect 0] ; set g1 [j_rect 1]
            check "J2274-S ON A SHEET (two graphs embedded in a schematic that share their X, the second on a window of its own, 2 to 4 ns): a right-button box in the first puts BOTH on the box, as before this issue (the engine's own X-link rule decides on a sheet; the wheel's question is the Waveforms window's)" \
                [list [expr {[lindex $g0 0] > 1e-9 && [lindex $g0 1] < 9e-9}] [j_same $g0 $g1]] {1 1}
            xschem callback .drw 6 $ax $ay 0 0 0 0
            xschem callback .drw 4 $ax $ay 0 2 0 0
            xschem callback .drw 6 [expr {$ax - 40}] $ay 0 0 0 512
            xschem callback .drw 5 [expr {$ax - 40}] $ay 0 2 0 512
            update
            set h0 [j_rect 0] ; set h1 [j_rect 1]
            check "J2274-S ...and a middle-button pan there moves both, as before this issue" [list [expr {![j_same $h0 $g0]}] [j_same $h0 $h1]] {1 1}
        }
        catch {xschem select_all} ; catch {xschem delete} ; catch {xschem unselect_all} ; catch {xschem set_modify 0}
        catch {xschem raw clear}
        check "J2274-S no error in the background" $::ms_bg {}
    }
    set logf [pcall xschem get actionlog_filename]
    if {$logf eq {} || [string match ERR:* $logf]} {
        puts "skip: J2274-L rows -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
    } else {
        proc j_logsize {} { return [file size $::logf] }
        proc j_loggained {n} {
            set fd [open $::logf r] ; seek $fd $n ; set t [read $fd] ; close $fd
            set o {}
            foreach l [split $t \n] { if {[string trim $l] ne {} && ![string match {#*} $l]} { lappend o $l } }
            return $o
        }
        proc j_replay {lines} {
            set lf [file join $::scratch replay_2274.log]
            set f [open $lf w] ; puts $f [join $lines \n] ; close $f
            set r [pcall replay_action_log $lf]
            update
            file delete -force [file join $::scratch replay_2274.log]
            return $r
        }
        group J2274-L {
            set key [j_other jl]
            set n0 [j_logsize]
            j_box $key 0 0.3 0.6
            j_pan $key 0 -100
            update
            set sess [j_raws $key]
            set lines [j_loggained $n0]
            ms_done $key
            set z [lsearch -all -inline -glob $lines {wviewer::zoom_to *}]
            set named {}
            foreach l $z { lappend named [lsort -integer [dict keys [lindex $l 2]]] }
            set key [j_other jl]
            set r [j_replay $z]
            ms_ctx $key
            check "J2274-L (the session log on) A BOX AND A PAN ON A TIME STRIP BESIDE A NOISE STRIP are one line `wviewer::zoom_to` each, and each names the two time strips alone (the noise strip was named with the box's times); given again (Tools > Replay action log...) on a viewer built the same way they end on the session's windows, strip for strip" \
                [list [llength $z] $named [string match ERR:* $r] [lmap a [j_raws $key] b $sess {j_same $a $b}]] {2 {{0 1} {0 1}} 0 {1 1 1}}
            ms_done $key
            set key [j_tran jl2 {0 0 1}]
            foreach gi {0 1 2} { ms_axes $key $gi {x1 0.3e-9 x2 0.5e-9} }
            pcall wviewer::clear_history $key
            set dx [expr {int(0.45 * [j_width $key 0])}]
            set n0 [j_logsize]
            for {set i 0} {$i < 4} {incr i} { j_pan $key 0 $dx }
            for {set i 0} {$i < 3} {incr i} { j_pan $key 0 [expr {-$dx}] }
            update
            set sess [j_raws $key]
            set lines [j_loggained $n0]
            ms_done $key
            set z [lsearch -all -inline -glob $lines {wviewer::zoom_to *}]
            set key [j_tran jl2 {0 0 1}]
            foreach gi {0 1 2} { ms_axes $key $gi {x1 0.3e-9 x2 0.5e-9} }
            pcall wviewer::clear_history $key
            set r [j_replay $z]
            ms_ctx $key
            check "J2274-L ...SEVEN PANS PAST THE DATA AND BACK (the Log X strip left behind, marked, and with the others again): the seven lines given again end on the session's windows, the Log X strip's too" \
                [list [llength $z] [string match ERR:* $r] [lmap a [j_raws $key] b $sess {j_same $a $b}]] {7 0 {1 1 1}}
            ms_done $key
        }
    }
    catch {rename wviewer::zoom_clock {}}
    catch {rename wviewer::__j_zoom_clock wviewer::zoom_clock}
} else {
    puts "skip: J2274-1 to J2274-11, J2274-S and J2274-L need a display (the Waveforms window's buttons, wheel and keys)"
}
check "J2274 no error in the background at the end" $::ms_bg {}
ms_end
