# tests/headless/test_wave_bare_strip_gesture_2273.tcl -- issue 2273
#
# WAVEFORMS WINDOW: A BOX, A WHEEL STEP OR A PAN IN A STRIP THAT NEVER HELD A
# WAVEFORM ACTS THROUGH THE FIRST STRIP OF ITS SUB-WINDOW THAT HOLDS ONE.
#
# A strip Graph > `Add Graph` made shows the window of an empty strip (X 0 to
# 10 us). A right-button box drawn in it was read on that scale and sent to
# every strip; a middle-button pan there put every strip on the empty strip's
# window; a Ctrl-wheel notch there zoomed the others about a time read on the
# empty strip's scale. Now the gesture is made through the first strip of the
# sub-window that holds a waveform (wviewer::x_acting), and the strip the
# pointer is in is put on the same span (wviewer::x_gesture_begin for the
# engine's box and pan, wviewer::wheel_zoom and wviewer::pan_x for the wheel
# and the keys). A strip a delete or a move EMPTIED is as it was: it shows
# what it showed and a gesture in it is read by its own labels.
#
# Bands
#   I2273-A  (both arms) wviewer::x_acting, pure
#   I2273-1  a right-button box in the strip that never held a waveform; `u`,
#            `U`, a second box
#   I2273-2  a middle-button pan there; a press let go where it was
#   I2273-3  a Ctrl-wheel notch, a Shift-wheel notch and the keys there, on
#            strips of one scale and of two; `u` after the notch
#   I2273-4  a strip a delete emptied: a box in it as before this issue
#   I2273-5  Shared X ticked, a strip added after a delete
#   I2273-7  Shared X ticked and the FIRST strip one that never held a
#            waveform: a notch and a key on another strip, a notch and a box
#            in it
#   I2273-8  the first waveform strip on Log X (a transient; a frequency
#            sweep of twelve decades), Shared X off and on: a box and drags
#            out and back in the strip that never held a waveform
#   I2273-9  a strip with no waveform and no mark of an emptied strip on a
#            window of its own (an older state's): as before this issue
#   I2273-10 a strip that never held a waveform whose X was typed: by its
#            own labels, four gestures
#   I2273-11 a left-button drag over its X numbers; a zoom step that names
#            no strip; Shared X ticked after a notch on another strip
#   I2273-6  a strip that never held a waveform in a second sub-window, and
#            one whose sub-window holds no waveform at all
#   I2273-12 something done while the middle button is down in it: a wheel
#            notch, a key, a reload, a rebuild; the view taken then; the line
#            of the session log; `u`, a box, a drag and `f` after it
#   I2273-13 a press in it whose release never comes, and what is done next
#   I2273-14 the box keeps the strip of its press; an error out of the
#            engine's call at a release; a right click under a held middle
#            button
#   I2273-S  two graphs embedded in a SHEET: a box and a pan in the graph
#            that holds no wave are as before this issue
#   I2273-L  (the session log on: --logdir) the lines of a box and of a notch
#            in such a strip, given again
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_wave_bare_strip_gesture_2273
#   tests/headless/run_suites.sh test_wave_bare_strip_gesture_2273
#   tests/headless/run_suites.sh --logdir test_wave_bare_strip_gesture_2273

source [file join [file dirname [info script]] scratch.tcl]
set scratch [test_scratch wave_bare_strip_gesture_2273]
source [file join [file dirname [info script]] wave_xy_lib.tcl]
set ::autosave_backup 0

## the X window of strip gi as its rect holds it (powers on a logarithmic X)
proc i_raw {key gi} {
    if {[catch {
        xschem new_schematic switch [ms_drw $key]
        set r [list [xschem getprop rect 2 $gi x1] [xschem getprop rect 2 $gi x2]]
    } e]} { return ERR:$e }
    return $r
}
proc i_raws {key} { set o {} ; set i -1 ; foreach lg [ms_logs $key] { incr i ; lappend o [i_raw $key $i] } ; return $o }
proc i_span {w lg} {
    set o {}
    foreach v $w {
        if {![string is double -strict $v]} { return "NOT-A-NUMBER:$w" }
        lappend o [expr {$lg ? pow(10.0, $v) : double($v)}]
    }
    return $o
}
proc i_spans {key} {
    set o {} ; set i -1
    foreach lg [ms_logs $key] { incr i ; lappend o [i_span [i_raw $key $i] $lg] }
    return $o
}
## 1 when two spans are one span: each end within a hundred-thousandth of the
## wider span (a rect keeps eight figures of an end)
proc i_same {a b} {
    if {[llength $a] != 2 || [llength $b] != 2} { return 0 }
    foreach x [concat $a $b] { if {![string is double -strict $x]} { return 0 } }
    set w [expr {max(abs([lindex $a 1] - [lindex $a 0]), abs([lindex $b 1] - [lindex $b 0]))}]
    foreach x $a y $b { if {abs($x - $y) > 1e-5 * $w} { return 0 } }
    return 1
}
proc i_agree {spans ref} { return [lmap s $spans {i_same $s $ref}] }
## a pixel inside the plot of strip gi
proc i_pt {key gi {fx 0.4} {fy 0.5}} {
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
## the X value under the canvas pixel column px on strip gi's span (asked of
## the engine: xschem graph_coord), as a linear strip stores it
proc i_x_at {key gi px} {
    ms_ctx $key
    set r [pcall xschem graph_coord $gi $px 0]
    if {[llength $r] != 2 || ![string is double -strict [lindex $r 0]]} { return "NOCOORD:$r" }
    return [lindex $r 0]
}
## the window the times under two pixel columns make on strip gi's span
proc i_under {key gi pa pb} { return [list [i_x_at $key $gi $pa] [i_x_at $key $gi $pb]] }
## a right-button box in strip gi from the fraction fa to fb of its width
proc i_box {key gi fa fb} {
    lassign [i_pt $key $gi $fa 0.75] pa ya
    lassign [i_pt $key $gi $fb 0.4] pb yb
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
proc i_pan {key gi dx} {
    lassign [i_pt $key $gi 0.5] px py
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
## a wheel notch with the pointer in strip gi: btn 4 is up (in), 5 down (out);
## state 1 Shift, 4 Ctrl
## The engine is told the pointer's place by the generated Motion, and by every
## event of the window system's own too: a FocusIn of any window of the
## program (the focus coming back as a form closes) reaches it with pixel 0,0
## (an Expose with a pixel of the top row), is handled in the Motion's turn and
## leaves the engine's pointer in the first strip; a key, which names its strip by the engine's pointer,
## then acts for that strip. The Motion is given again until the engine's
## pointer names strip gi; nothing is waited for, each turn empties the queue.
proc i_point {key gi px py} {
    for {set i 0} {$i < 20} {incr i} {
        ms_ev $key <Motion> -x $px -y $py -state 0
        if {[pcall wviewer::graph_at_pointer [ms_drw $key]] == $gi} { return 1 }
    }
    return 0
}
proc i_wheel {key gi btn state {fx 0.5}} {
    lassign [i_pt $key $gi $fx] px py
    if {$px eq {}} { return NOBOX }
    incr ::i_clock 10000
    if {![i_point $key $gi $px $py]} { return NOPOINTER }
    ms_ev $key <ButtonPress-$btn> -x $px -y $py -state $state
    ms_ev $key <ButtonRelease-$btn> -x $px -y $py -state $state
    ms_ctx $key
    return ok
}
## a key with the pointer in strip gi, the keyboard on the plot first
proc i_key {key gi sym} {
    if {![ms_focus $key]} { return NOFOCUS }
    lassign [i_pt $key $gi 0.5] px py
    if {$px eq {}} { return NOBOX }
    incr ::i_clock 10000
    if {![i_point $key $gi $px $py]} { return NOPOINTER }
    ms_ev $key <KeyPress-$sym> -x $px -y $py
    ms_ev $key <KeyRelease-$sym> -x $px -y $py
    ms_ctx $key
    return ok
}
## a transient of 10 ns on one strip for each entry of `logs` (1: on Log X by
## the axis menu), nothing zoomed, and then `bare` strips Graph > `Add Graph`
## makes, which never held a waveform
proc i_tran {sub logs {bare 1}} {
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
    for {set i 0} {$i < $bare} {incr i} { pcall wviewer::add_graph $key ; update }
    pcall wviewer::clear_history $key
    return $key
}
## 1 when the span `s` lies inside the run of 10 ns (with the margin a pan takes)
proc i_inrun {s} {
    if {[llength $s] != 2} { return 0 }
    foreach v $s { if {![string is double -strict $v]} { return 0 } }
    return [expr {[lindex $s 0] > -2e-8 && [lindex $s 1] < 3e-8 ? 1 : 0}]
}

set ::i_new [expr {[info commands ::wviewer::x_acting] ne {}}]

group I2273-A {
    set W {traces {{expr a name a vec v(a)}} logx 0}
    set E {traces {} logx 0 x1 {} x2 {}}
    set D {traces {} logx 0 yemptied 1}
    set DX {traces {} logx 0 xemptied {0 1e-8}}
    set o {}
    foreach {gs gi} [list [list $W $W $E] 2 [list $E $W $W] 0 [list $W $W $E] 0 [list $W $W $D] 2 [list $W $W $DX] 2 \
                          [list $E $E] 1 [list $W $W $E] 7 [list $W $W $E] x] {
        lappend o [pcall wviewer::x_acting $gs $gi]
    }
    check "I2273-A THE STRIP A GESTURE ACTS THROUGH (wviewer::x_acting): a strip that never held a waveform -> the first strip of its sub-window that holds one (below it, above it); a strip with a waveform -> itself; a strip a delete emptied (its mark, or the note of its X) -> itself; no strip holds a waveform -> itself; no strip of that number -> the number as given" \
        $o {0 1 0 2 2 1 7 x}
    set A [dict replace $W sw 1] ; set B [dict replace $W sw 2] ; set EB [dict replace $E sw 2]
    check "I2273-A ...asked of the strips of ITS sub-window alone: a strip that never held a waveform in the second sub-window acts through the first strip with a waveform of that sub-window, not of the first" \
        [list [pcall wviewer::sw_runs [list $A $A $EB $B]] [pcall wviewer::x_acting [list $A $A $EB $B] 2]] {{{0 1} {2 3}} 3}
    set nw {0 10e-6} ; set rw {0 1e-8}
    check "I2273-A THE STRIPS THAT TAKE THE STEPPING STRIP'S WINDOW AT A NOTCH OR A KEY (wviewer::x_bares): the strip the step is made for when it never held a waveform; the FIRST strip of the sub-window too when it never held one, wherever the pointer is; never a strip a delete emptied; none where the strip that steps holds no waveform; with the strips' windows given, only a strip that is on a new strip's window" \
        [list [pcall wviewer::x_bares [list $W $W $E] 2 0 2 0] [pcall wviewer::x_bares [list $E $W $W] 1 0 2 1] \
              [pcall wviewer::x_bares [list $E $W $E] 2 0 2 1] [pcall wviewer::x_bares [list $D $W $W] 1 0 2 1] \
              [pcall wviewer::x_bares [list $E $E] 1 0 1 1] [pcall wviewer::x_bares [list $E $W $W] {} 0 2 1] \
              [pcall wviewer::x_bares [list $W $W $E] 2 0 2 0 [list $rw $rw $nw]] [pcall wviewer::x_bares [list $W $W $E] 2 0 2 0 [list $rw $rw {1e-9 2e-9}]]] \
        {2 0 {2 0} {} {} 0 2 {}}
    set EA [dict replace $E xacted {3e-9 6e-9}]
    check "I2273-A A STRIP WITH NO WAVEFORM IS ONE THAT NEVER HELD A WAVEFORM ONLY WHILE ITS X WINDOW IS A NEW STRIP'S OWN OR THE ONE THE CURE GAVE IT (wviewer::x_acting with the strips' windows, wviewer::x_new_window): 0 to 10 us -> the first strip with a waveform; a window typed or brought by a state file -> itself; the window the note `xacted` names -> the first strip with a waveform; another window than the note's -> itself; a Log X strip on 0 to 10 us -> itself; and a strip a delete emptied -> itself whatever its window" \
        [list [pcall wviewer::x_acting [list $W $W $E] 2 [list $rw $rw $nw]] [pcall wviewer::x_acting [list $W $W $E] 2 [list $rw $rw {2e-9 4e-9}]] \
              [pcall wviewer::x_acting [list $W $W $EA] 2 [list $rw $rw {3e-9 6e-9}]] [pcall wviewer::x_acting [list $W $W $EA] 2 [list $rw $rw {3e-9 7e-9}]] \
              [pcall wviewer::x_acting [list $W $W [dict replace $E logx 1]] 2 [list $rw $rw $nw]] [pcall wviewer::x_acting [list $W $W $D] 2 [list $rw $rw $nw]] \
              [pcall wviewer::x_new_window {0 1e-05} 0] [pcall wviewer::x_new_window {0 1e-8} 0] [pcall wviewer::x_new_window {} 0]] \
        {0 2 0 2 2 2 1 0 0}
    check "I2273-A THE NOTE OF THE WINDOW THE CURE GAVE (wviewer::x_acted_note): written for a window the cure gives, taken off for a window the strip takes by another road" \
        [list [wviewer::dget [pcall wviewer::x_acted_note $E {3e-9 6e-9} 1] xacted -] [dict exists [pcall wviewer::x_acted_note $EA {1e-9 2e-9} 0] xacted] [pcall wviewer::x_acted_note $W {1 2} 0]] \
        [list {3e-9 6e-9} 0 $W]
}

if {$GUI} {
    set ::i_clock 1000000
    if {[info commands wviewer::zoom_clock] ne {}} { rename wviewer::zoom_clock wviewer::__i_zoom_clock }
    proc wviewer::zoom_clock {} { return $::i_clock }

    ## the measure of every row: what the gesture is on the FIRST strip's span,
    ## read from the same viewer before the gesture (the times under the
    ## pointer's pixel columns there). No row compares two windows' pixels.
    group I2273-1 {
        set key [i_tran i1 {0 0}]
        set e0 [i_raw $key 2]
        set full [i_spans $key]
        ## where the box's two pixel columns lie on the FIRST strip's span
        set ref [i_under $key 0 [lindex [i_pt $key 2 0.3] 0] [lindex [i_pt $key 2 0.6] 0]]
        set r [i_box $key 2 0.3 0.6]
        set s [i_spans $key]
        check "I2273-1 A RIGHT-BUTTON BOX IN A STRIP THAT NEVER HELD A WAVEFORM (two strips of a 10 ns transient, a third made by Graph > Add Graph on 0 to 10 us): the strips with waveforms are on the times that lie under the box's two edges on the FIRST strip's span, inside the run (they were sent to microseconds, off the data), and the strip the box was drawn in is on that span too" \
            [list $r [i_same $e0 {0 1e-5}] [i_same [lindex $s 0] $ref] [i_same [lindex $s 1] $ref] [i_same [lindex $s 2] $ref] [i_inrun [lindex $s 0]]] {ok 1 1 1 1 1}
        ms_keyu $key
        set su [i_spans $key]
        check "I2273-1 ...ONE `u` gives every strip back: the strips with waveforms on the whole run, the third strip on 0 to 10 us" \
            [list [i_agree [lrange $su 0 1] [lindex $full 0]] [i_same [i_raw $key 2] $e0]] {{1 1} 1}
        ms_keyU $key
        set sU [i_spans $key]
        check "I2273-1 ...`U` gives the box again, on all three" [i_agree $sU $ref] {1 1 1}
        set t [ms_axes $key 2 {}]
        check "I2273-1 ...Graph > Axes... opened on that strip and OK pressed with nothing typed: every strip stays on the box" \
            [list $t [i_agree [i_spans $key] $ref]] {ok {1 1 1}}
        ms_keyu $key
        i_box $key 2 0.3 0.6
        check "I2273-1 ...after that `u` the same box in that strip again lands on the same span (the strip is read through the first strip each time)" \
            [i_agree [i_spans $key] $ref] {1 1 1}
        check "I2273-1 no error in the background" $::ms_bg {}
        ms_done $key
    }
    group I2273-2 {
        set key [i_tran i2 {0 0}]
        set full [i_spans $key]
        set e0 [i_raw $key 2]
        ## what 120 pixels are on the FIRST strip's span: the whole run moved by them
        set px [lindex [i_pt $key 2 0.5] 0]
        set d [expr {[i_x_at $key 0 $px] - [i_x_at $key 0 [expr {$px - 120}]]}]
        set ref [list [expr {[lindex $full 0 0] + $d}] [expr {[lindex $full 0 1] + $d}]]
        set r0 [i_pan $key 2 0]
        check "I2273-2 A MIDDLE-BUTTON PRESS LET GO WHERE IT WAS in the strip that never held a waveform: no window moves, that strip stays on 0 to 10 us" \
            [list $r0 [i_agree [lrange [i_spans $key] 0 1] [lindex $full 0]] [i_same [i_raw $key 2] $e0] [i_same $e0 {0 1e-5}]] {ok {1 1} 1 1}
        set r [i_pan $key 2 -120]
        set s [i_spans $key]
        check "I2273-2 A MIDDLE-BUTTON PAN OF 120 PIXELS IN THAT STRIP: the strips with waveforms move by what 120 pixels are on the FIRST strip's span and stay on the run (they were put on the empty strip's window, microseconds), and the strip the drag was made in is on their span" \
            [list $r [expr {![i_same $ref [lindex $full 0]]}] [i_same [lindex $s 0] $ref] [i_same [lindex $s 1] $ref] [i_same [lindex $s 2] $ref] [i_inrun [lindex $s 0]]] {ok 1 1 1 1 1}
        check "I2273-2 no error in the background" $::ms_bg {}
        ms_done $key
    }
    group I2273-3 {
        foreach {name btn state} {{a Ctrl-wheel notch in} 4 4 {a Ctrl-wheel notch out} 5 4 {a Ctrl-Shift-wheel notch in} 4 5 {a Shift-wheel notch} 4 1} {
            set key [i_tran i3[incr ::i3n] {0 0}]
            foreach gi {0 1} { ms_axes $key $gi {x1 2e-9 x2 8e-9} }
            pcall wviewer::clear_history $key
            set e0 [i_raw $key 2]
            set b0 [lindex [i_spans $key] 0]
            ## the step the FIRST strip makes from its window, the time under
            ## the pointer read on its span (the viewer's own formulas)
            set px [lindex [i_pt $key 2 0.7] 0]
            set anx [i_x_at $key 0 $px]
            if {$state == 1} {
                set ref [pcall wviewer::pan_about [lindex $b0 0] [lindex $b0 1] 0.05]
            } elseif {$state == 5} {
                set ref [pcall wviewer::axis_wheel_window $key 0 x $px in]
            } else {
                set ref [pcall wviewer::zoom_about [lindex $b0 0] [lindex $b0 1] $anx [expr {$btn == 4 ? 0.8 : 1 / 0.8}]]
            }
            set r [i_wheel $key 2 $btn $state 0.7]
            set s [i_spans $key]
            check "I2273-3 [string toupper $name] WITH THE POINTER IN THE STRIP THAT NEVER HELD A WAVEFORM (the two strips with waveforms on 2 to 8 ns, typed in Graph > Axes...): they step as the FIRST strip steps from its window about the time under the pointer on ITS span (the zoom was made about a time read on the empty strip's 0 to 10 us), and the pointed strip is on their span" \
                [list $r [expr {$anx > 2e-9 && $anx < 8e-9}] [expr {![i_same $ref $b0]}] [i_same [lindex $s 0] $ref] [i_same [lindex $s 1] $ref] [i_same [lindex $s 2] $ref]] {ok 1 1 1 1 1}
            if {$state != 1} {
                ms_keyu $key
                check "I2273-3 ...ONE `u` after $name there: every strip as before the notch, the third on the window it showed" \
                    [list [i_agree [lrange [i_spans $key] 0 1] $b0] [i_same [i_raw $key 2] $e0]] {{1 1} 1}
            }
            ms_done $key
        }
        ## two scales: the first strip steps and hands its window (issue 2187)
        foreach {name sym} {{the key Right} Right {the key Left} Left} {
            set key [i_tran i3k[incr ::i3n] {0 0 1}]
            foreach gi {0 1 2} { ms_axes $key $gi {x1 3e-9 x2 6e-9} }
            pcall wviewer::clear_history $key
            set r [i_key $key 3 $sym]
            set s [i_spans $key]
            check "I2273-3 [string toupper $name] WITH THE POINTER IN THE STRIP THAT NEVER HELD A WAVEFORM, the sub-window on two scales (two linear strips and a Log X strip on 3 to 6 ns, typed in Graph > Axes...): the FIRST strip steps and the others are handed its window, so all four are on one span (each stepped by itself and the Log X strip parted from the linear ones)" \
                [list $r [i_agree $s [lindex $s 0]]] {ok {1 1 1 1}}
            ms_done $key
        }
        check "I2273-3 no error in the background" $::ms_bg {}
    }
    group I2273-3b {
        ## the notch names its strip by its own pixel: the engine is told the
        ## pointer over the FIRST strip (a Motion there, none after it; a
        ## FocusIn or an Expose of the window system's own leaves it there
        ## too) and the notch comes at a pixel in the strip that never held a
        ## waveform
        foreach {name btn state} {{a Shift-wheel notch} 4 1 {a Ctrl-wheel notch in} 4 4 {a plain wheel notch} 4 0} {
            set key [i_tran i3b[incr ::i3bn] {0 0}]
            foreach gi {0 1} { ms_axes $key $gi {x1 2e-9 x2 8e-9} }
            pcall wviewer::clear_history $key
            set b0 [lindex [i_spans $key] 0]
            lassign [i_pt $key 2 0.7] px py
            lassign [i_pt $key 0 0.3] qx qy
            set anx [i_x_at $key 0 $px]
            if {$state == 1} {
                set ref [pcall wviewer::pan_about [lindex $b0 0] [lindex $b0 1] 0.05]
            } else {
                set ref [pcall wviewer::zoom_about [lindex $b0 0] [lindex $b0 1] $anx 0.8]
            }
            ms_ctx $key
            set y0 [list [xschem getprop rect 2 0 y1] [xschem getprop rect 2 0 y2]]
            set y2 [list [xschem getprop rect 2 2 y1] [xschem getprop rect 2 2 y2]]
            incr ::i_clock 10000
            set told [i_point $key 0 $qx $qy]
            ms_ev $key <ButtonPress-$btn> -x $px -y $py -state $state
            ms_ev $key <ButtonRelease-$btn> -x $px -y $py -state $state
            ms_ctx $key
            set s [i_spans $key]
            set y0same [expr {[list [xschem getprop rect 2 0 y1] [xschem getprop rect 2 0 y2]] eq $y0 ? 1 : 0}]
            set y2same [expr {[list [xschem getprop rect 2 2 y1] [xschem getprop rect 2 2 y2]] eq $y2 ? 1 : 0}]
            if {$state == 0} {
                check "I2273-3b [string toupper $name] AT A PIXEL IN THE STRIP THAT NEVER HELD A WAVEFORM WHILE THE ENGINE WAS LAST TOLD THE POINTER OVER THE FIRST STRIP (a Motion there and none after it): the notch names its strip by its own pixel: the Y of the strip under the notch moves and the first strip's does not (the strip was taken from the place the engine was last told, and the first strip's Y moved)" \
                    [list $told $y0same $y2same] {1 1 0}
            } else {
                check "I2273-3b [string toupper $name] AT A PIXEL IN THE STRIP THAT NEVER HELD A WAVEFORM WHILE THE ENGINE WAS LAST TOLD THE POINTER OVER THE FIRST STRIP (a Motion there and none after it): the notch names its strip by its own pixel: the two strips with waveforms step as the first strip steps and the strip under the notch is on their span, and the first strip's Y has not moved (the strip was taken from the place the engine was last told: the pointed strip was left off their span)" \
                    [list $told [lmap a $s {i_same $a $ref}] $y0same] {1 {1 1 1} 1}
            }
            ms_done $key
        }
        check "I2273-3b no error in the background" $::ms_bg {}
    }
    group I2273-4 {
        set key [i_tran i4 {0 0 0} 0]
        pcall wviewer::delete_items {} {{2 0}} {} $key
        update
        pcall wviewer::clear_history $key
        set e0 [i_span [i_raw $key 2] 0]
        set mark [wviewer::dget [lindex [ms_gs $key] 2] yemptied -]
        set r [i_box $key 2 0.3 0.6]
        set s [i_spans $key]
        check "I2273-4 A STRIP A DELETE EMPTIED IS AS IT WAS (not this issue's): it went on showing the run, it carries the delete's mark, and a box drawn in it is read by its own labels: every strip on one span inside the run" \
            [list $mark [i_inrun $e0] $r [i_agree $s [lindex $s 2]] [i_inrun [lindex $s 0]] [expr {[lindex $s 0 1] - [lindex $s 0 0] < 0.5 * ([lindex $e0 1] - [lindex $e0 0])}]] {1 1 ok {1 1 1} 1 1}
        check "I2273-4 no error in the background" $::ms_bg {}
        ms_done $key
    }
    group I2273-5 {
        set key [i_tran i5 {0 0 0} 0]
        ms_shared $key 1
        pcall wviewer::delete_items {2} {} {} $key
        update
        pcall wviewer::add_graph $key ; update
        pcall wviewer::clear_history $key
        set e0 [i_raw $key 2]
        set ref [i_under $key 0 [lindex [i_pt $key 2 0.3] 0] [lindex [i_pt $key 2 0.6] 0]]
        set r [i_box $key 2 0.3 0.6]
        set s [i_spans $key]
        check "I2273-5 SHARED X TICKED, A STRIP DELETED, THEN Graph > Add Graph (the new strip comes up on 0 to 10 us): a box drawn in the new strip lands on the times under its two edges on the FIRST strip's span, inside the run, on all three strips (it was read on the new strip's 0 to 10 us)" \
            [list [i_same $e0 {0 1e-5}] $r [i_agree $s $ref] [i_inrun [lindex $s 0]]] {1 ok {1 1 1} 1}
        ms_keyu $key
        check "I2273-5 ...`u` gives the run back on the strips with waveforms" [lmap x [lrange [i_spans $key] 0 1] {i_inrun $x}] {1 1}
        check "I2273-5 no error in the background" $::ms_bg {}
        ms_done $key
    }
    ## Shared X Axis ticked and the FIRST strip one that never held a waveform:
    ## the rebuild hands the first strip's window to every strip
    proc i_first_bare {sub} {
        set key [ms_session $sub tbms]
        ms_both $::ms_raw 1.0
        pcall wviewer::open $key
        ms_ready $key
        pcall wviewer::attach_raw $key $::ms_raw tran
        pcall wviewer::add_graph $key
        pcall wviewer::add_trace $key 1 v(a)
        pcall wviewer::add_graph $key
        pcall wviewer::add_trace $key 2 v(b)
        update
        ms_shared $key 1
        pcall wviewer::clear_history $key
        return $key
    }
    group I2273-7 {
        foreach {name how} {{a Ctrl-wheel notch in on the SECOND strip} {i_wheel $key 1 4 4 0.5} {the key Right on the second strip} {i_key $key 1 Right} \
                            {a Ctrl-wheel notch in IN the first strip} {i_wheel $key 0 4 4 0.5} {a right-button box IN the first strip} {i_box $key 0 0.3 0.6}} {
            set key [i_first_bare i7[incr ::i7n]]
            set e0 [i_raw $key 0]
            set b1 [lindex [i_spans $key] 1]
            set r [eval $how]
            set s [i_spans $key]
            check "I2273-7 SHARED X TICKED AND THE FIRST STRIP ONE THAT NEVER HELD A WAVEFORM (0 to 10 us; two strips of a 10 ns transient below it), [string toupper $name]: every strip is on one span inside the run and the second strip moved (the rebuild under Shared X handed every strip the first strip's own step, made on 0 to 10 us: the waveforms went to microseconds)" \
                [list [i_same $e0 {0 1e-5}] $r [i_agree $s [lindex $s 1]] [i_inrun [lindex $s 1]] [expr {![i_same [lindex $s 1] $b1]}]] {1 ok {1 1 1} 1 1}
            ms_done $key
        }
        check "I2273-7 no error in the background" $::ms_bg {}
    }
    ## a left-button drag of dx pixels over the X numbers of strip gi (below its plot)
    proc i_lnum {key gi dx} {
        set b [ms_box $key $gi] ; if {[llength $b] != 4} { return NOBOX } ; lassign $b x1 y1 x2 y2
        set px [expr {($x1 + $x2) / 2}] ; set py [expr {$y2 + 9}]
        ms_ev $key <Motion> -x $px -y $py -state 0
        ms_ev $key <ButtonPress-1> -x $px -y $py -state 0
        ms_ev $key <B1-Motion> -x [expr {$px + $dx / 2}] -y $py -state 256
        ms_ev $key <B1-Motion> -x [expr {$px + $dx}] -y $py -state 256
        ms_ev $key <ButtonRelease-1> -x [expr {$px + $dx}] -y $py -state 256
        ms_ctx $key
        return [list $px [expr {$px + $dx}]]
    }
    ## 1 when two spans are one span on a logarithmic scale: each end within a
    ## hundred-thousandth of the wider span, in decades
    proc i_same_log {a b} {
        if {[llength $a] != 2 || [llength $b] != 2} { return 0 }
        foreach x [concat $a $b] { if {![string is double -strict $x] || $x <= 0} { return 0 } }
        set la [list [expr {log10([lindex $a 0])}] [expr {log10([lindex $a 1])}]]
        set lb [list [expr {log10([lindex $b 0])}] [expr {log10([lindex $b 1])}]]
        return [i_same $la $lb]
    }
    ## ONE frequency result of 1 Hz to 1e12 Hz (the span of an AC sweep) on two
    ## strips, both on Log X, and a strip that never held a waveform
    proc i_freq {sub} {
        set key [ms_session $sub tbms]
        set nf [file join [file dirname $::ms_raw] only_freq.raw]
        set f [open $nf w] ; fconfigure $f -translation binary ; set np 21
        puts -nonewline $f "Title: i2273 fixture\nDate: Tue Dec  8 00:00:00  2026\nPlotname: Noise Spectral Density Curves\nFlags: real\nNo. Variables: 3\nNo. Points: $np\nVariables:\n\t0\tfrequency\tfrequency\n\t1\tonoise_spectrum\tvoltage-density\n\t2\tinoise_spectrum\tvoltage-density\nBinary:\n"
        for {set i 0} {$i < $np} {incr i} {
            set m [expr {1e-6 / (1.0 + $i)}]
            puts -nonewline $f [binary format q3 [list [expr {pow(10.0, 12.0 * $i / ($np - 1.0))}] $m [expr {2 * $m}]]]
        }
        close $f
        pcall wviewer::open $key ; ms_ready $key
        pcall wviewer::attach_raw $key $nf noise
        pcall wviewer::add_trace $key 0 onoise_spectrum
        pcall wviewer::add_graph $key ; pcall wviewer::add_trace $key 1 onoise_spectrum
        pcall wviewer::add_graph $key
        update
        set i -1
        foreach lg [lrange [ms_logs $key] 0 1] { incr i ; if {!$lg} { ms_axis $key $i {Log X} ; update } }
        pcall wviewer::clear_history $key
        return $key
    }
    ## THE ACTING STRIP ON LOG X: the gesture in the strip that never held a
    ## waveform is the acting strip's own, in that strip's scale
    group I2273-8 {
        foreach sx {0 1} {
            set tag [expr {$sx ? {Shared X ticked} : {Shared X off}}]
            set key [i_tran i8a$sx {1 0}]
            if {$sx} { ms_shared $key 1 ; pcall wviewer::clear_history $key }
            set e0 [i_raw $key 2]
            set ref [i_span [i_under $key 0 [lindex [i_pt $key 2 0.3] 0] [lindex [i_pt $key 2 0.6] 0]] 1]
            set r [i_box $key 2 0.3 0.6]
            set s [i_spans $key]
            check "I2273-8 THE FIRST WAVEFORM STRIP ON LOG X, a linear waveform strip below it and a strip that never held a waveform ($tag), A BOX IN THAT STRIP: it lands on the times under its two edges on the LOG X strip's span, read in that strip's own scale, and the linear waveform strip goes with it: all three on one span (the linear strip was left on the whole run, and the box was read on a linear scale)" \
                [list [i_same $e0 {0 1e-5}] $r [i_agree $s $ref] [i_inrun [lindex $s 0]]] {1 ok {1 1 1} 1}
            ms_keyu $key
            check "I2273-8 ...ONE `u` gives every strip back, the empty strip on 0 to 10 us and on its linear scale ($tag)" \
                [list [i_same [i_raw $key 2] $e0] [lindex [ms_logs $key] 2] [expr {[xschem getprop rect 2 2 logx] in {0 {}} ? 1 : 0}]] {1 0 1}
            ms_done $key
            set key [i_tran i8b$sx {1 0}]
            if {$sx} { ms_shared $key 1 ; pcall wviewer::clear_history $key }
            set s0 [i_spans $key]
            set r {}
            for {set i 0} {$i < 6} {incr i} { lappend r [i_pan $key 2 200] }
            set sm [i_spans $key]
            for {set i 0} {$i < 6} {incr i} { lappend r [i_pan $key 2 -200] }
            set s1 [i_spans $key]
            check "I2273-8 ...SIX MIDDLE-BUTTON DRAGS OF 200 PIXELS IN THAT STRIP AND SIX BACK ($tag): the Log X strip is back on the window it began on, and the linear waveform strip and the empty strip show its span (every drag narrowed the window, the drags back did not bring it back, and the linear strip was left behind)" \
                [list [lsort -unique $r] [expr {![i_same_log [lindex $sm 0] [lindex $s0 0]]}] [i_same_log [lindex $s1 0] [lindex $s0 0]] [lmap x $s1 {i_same_log $x [lindex $s1 0]}]] {ok 1 1 {1 1 1}}
            ms_done $key
            set key [i_tran i8c$sx {1 0}]
            if {$sx} { ms_shared $key 1 ; pcall wviewer::clear_history $key }
            i_box $key 1 0.3 0.6
            set s0 [i_spans $key]
            for {set i 0} {$i < 6} {incr i} { i_pan $key 2 100 }
            for {set i 0} {$i < 6} {incr i} { i_pan $key 2 -100 }
            set s1 [i_spans $key]
            check "I2273-8 ...AFTER A BOX ON THE LINEAR WAVEFORM STRIP put all three on one span, six drags of 100 pixels in the empty strip and six back end on that span on all three, as before this issue ($tag) (the linear strip was left behind at the sixth drag and the others ended on a narrower window)" \
                [list [i_agree $s0 [lindex $s0 0]] [i_agree $s1 [lindex $s0 0]]] {{1 1 1} {1 1 1}}
            ms_done $key
            set key [i_freq i8f$sx]
            if {$sx} { ms_shared $key 1 ; pcall wviewer::clear_history $key }
            set full [i_spans $key]
            i_box $key 0 0.3 0.6
            set on [i_spans $key]
            ms_keyu $key
            set r [i_box $key 2 0.3 0.6]
            set in [i_spans $key]
            check "I2273-8 A FREQUENCY SWEEP OF TWELVE DECADES on two Log X strips and a strip that never held a waveform ($tag), A BOX OVER 30% TO 60% OF THE EMPTY STRIP: every strip takes the window the same box drawn ON the first strip gives it, a share of the decades, some kilohertz to some ten megahertz (it landed on a third of the last decade)" \
                [list [lrange [ms_logs $key] 0 1] $r [lmap x $in {i_same_log $x [lindex $on 0]}] [expr {[lindex $in 0 0] > 1e3 && [lindex $in 0 0] < 1e4 && [lindex $in 0 1] > 1e7 && [lindex $in 0 1] < 1e8}]] {{1 1} ok {1 1 1} 1}
            ms_keyu $key
            i_pan $key 2 200
            set out [i_spans $key]
            i_pan $key 2 -200
            set back [i_spans $key]
            check "I2273-8 ...A MIDDLE-BUTTON DRAG OF 200 PIXELS IN THE EMPTY STRIP AND BACK ($tag): the two Log X strips are back on the whole sweep (one drag out and back left three quarters of a decade)" \
                [list [expr {![i_same_log [lindex $out 0] [lindex $full 0]]}] [i_same_log [lindex $back 0] [lindex $full 0]] [i_same_log [lindex $back 1] [lindex $full 0]]] {1 1 1}
            i_pan $key 0 200
            set on1 [i_spans $key]
            i_pan $key 0 -200
            i_pan $key 2 200
            set in1 [i_spans $key]
            i_pan $key 2 -200
            set back2 [i_spans $key]
            check "I2273-8 ...AFTER A DRAG ON THE FIRST STRIP AND BACK HANDED THE EMPTY STRIP THE SWEEP, THE SAME DRAG IN THE EMPTY STRIP ($tag): every strip is where the drag ON the first strip put it, and the drag back ends on the whole sweep (the empty strip was read by the linear labels it had been handed: the Log X strips stayed, and came back a few kilohertz above the sweep's start)" \
                [list [lmap x $in1 {i_same_log $x [lindex $on1 0]}] [lmap x $back2 {i_same_log $x [lindex $full 0]}]] {{1 1 1} {1 1 1}}
            i_wheel $key 0 4 4
            set won [i_spans $key]
            ms_keyu $key
            i_wheel $key 2 4 4
            set win [i_spans $key]
            check "I2273-8 ...AND A CTRL-WHEEL NOTCH IN THE EMPTY STRIP ($tag): every strip takes the window the same notch ON the first strip gives (the notch was made on the empty strip's linear labels)" \
                [list [expr {![i_same_log [lindex $won 0] [lindex $full 0]]}] [lmap x $win {i_same_log $x [lindex $won 0]}]] {1 {1 1 1}}
            ms_done $key
            set key [i_tran i8d$sx {1 0}]
            if {$sx} { ms_shared $key 1 ; pcall wviewer::clear_history $key }
            i_wheel $key 0 4 4
            set w1 [i_raw $key 2]
            set ref [i_span [i_under $key 0 [lindex [i_pt $key 2 0.3] 0] [lindex [i_pt $key 2 0.6] 0]] 1]
            set r [i_box $key 2 0.3 0.6]
            set s [i_spans $key]
            check "I2273-8 A CTRL-WHEEL NOTCH ON THE FIRST STRIP, THEN A BOX IN THE STRIP THAT NEVER HELD A WAVEFORM ($tag): whatever the notch left the empty strip on, the box lands on the times under its two edges on the first strip's span and all three strips are on one span inside the run (the empty strip had stepped by itself and was read by its own labels from there: microseconds)" \
                [list $r [i_agree $s $ref] [i_inrun [lindex $s 0]]] {ok {1 1 1} 1}
            set r [i_box $key 2 0.3 0.6]
            ms_keyu $key
            i_pan $key 2 60
            set s [i_spans $key]
            check "I2273-8 ...A SECOND BOX IN IT, ONE `u`, THEN A DRAG OF 60 PIXELS IN IT ($tag): after the undo the strip is still one that never held a waveform: the drag moves all three together, inside the run" \
                [list $r [lmap x $s {i_same_log $x [lindex $s 0]}] [expr {[lindex $s 0 1] < 1e-7}]] {ok {1 1 1} 1}
            ms_done $key
            set key [i_tran i8e$sx {1 0}]
            if {$sx} { ms_shared $key 1 ; pcall wviewer::clear_history $key }
            set r [i_box $key 2 0.3 0.6]
            set sb [i_spans $key]
            ms_keyu $key
            ms_keyU $key
            set sr [i_spans $key]
            i_pan $key 2 60
            set s [i_spans $key]
            check "I2273-8 A BOX IN THE STRIP THAT NEVER HELD A WAVEFORM, `u`, THEN `U` ($tag): the redo puts all three strips on the box again, and a drag of 60 pixels in the empty strip then moves all three together off it" \
                [list $r [lmap a $sr b $sb {i_same_log $a $b}] [lmap x $s {i_same_log $x [lindex $s 0]}] [expr {![i_same_log [lindex $s 0] [lindex $sb 0]]}]] {ok {1 1 1} {1 1 1} 1}
            ms_done $key
        }
        set key [i_tran i8g {1 0}]
        set e0 [i_raw $key 2]
        lassign [i_pt $key 2 0.5] px py
        ms_ev $key <Motion> -x $px -y $py -state 0
        ms_ev $key <ButtonPress-2> -x $px -y $py -state 0
        ms_ctx $key
        set tw [list [i_same [i_raw $key 2] $e0] [expr {[xschem getprop rect 2 2 logx] in {0 {}} ? 1 : 0}]]
        i_pan $key 0 0
        ms_ctx $key
        check "I2273-8 A MIDDLE-BUTTON PRESS IN THE EMPTY STRIP WHOSE RELEASE NEVER REACHES THE WINDOW, then a press let go in the first strip: while the button is down the empty strip's rect is on its own window and its own linear scale (it carried the first strip's powers and its Log X scale until the next press), and it is so after the next press; no strip has moved" \
            [list $tw [i_same [i_raw $key 2] $e0] [expr {[xschem getprop rect 2 2 logx] in {0 {}} ? 1 : 0}] [i_same [lindex [i_spans $key] 1] {0 1e-8}]] {{1 1} 1 1 1}
        ms_done $key
        check "I2273-8 no error in the background" $::ms_bg {}
    }
    ## A STRIP WITH NO WAVEFORM THAT IS NOT ON A NEW STRIP'S WINDOW ACTS BY ITS
    ## OWN LABELS, as before this issue
    group I2273-9 {
        set key [i_tran i9 {0 0 0} 0]
        pcall wviewer::delete_items {} {{2 0}} {} $key
        update
        ms_axes $key 2 {x1 2e-9 x2 4e-9}
        set gs [ms_gs $key]
        pcall wviewer::set_graphs $key [lreplace $gs 2 2 [dict remove [lindex $gs 2] yemptied xemptied]]
        pcall wviewer::clear_history $key
        set G [lindex [ms_gs $key] 2]
        set marks [list [dict exists $G yemptied] [dict exists $G xemptied] [llength [wviewer::dget $G traces {}]]]
        set ref [i_under $key 2 [lindex [i_pt $key 2 0.25] 0] [lindex [i_pt $key 2 0.75] 0]]
        set r [i_box $key 2 0.25 0.75]
        check "I2273-9 A STRIP A DELETE EMPTIED, ITS X TYPED TO 2 TO 4 ns, THAT CARRIES NO MARK OF AN EMPTIED STRIP (as a state saved before the mark existed brings it): a box in it is read by its own labels, as before this issue: every strip on the times under the box's edges on ITS axis (it was taken for a strip that never held a waveform and the box read on the first strip's span)" \
            [list $marks $r [i_agree [i_spans $key] $ref] [expr {[lindex $ref 0] > 2e-9 && [lindex $ref 1] < 4e-9}]] {{0 0 0} ok {1 1 1} 1}
        ms_keyu $key
        set b2 [i_span [i_raw $key 2] 0]
        set r [i_wheel $key 2 4 4]
        set s [i_spans $key]
        check "I2273-9 ...A CTRL-WHEEL NOTCH IN IT: it steps by itself inside its own 2 to 4 ns, and the two waveform strips step by themselves (all three were put on the first strip's step)" \
            [list [i_same $b2 {2e-9 4e-9}] $r [expr {[lindex $s 2 0] > 2e-9 && [lindex $s 2 1] < 4e-9}] [i_same [lindex $s 0] [lindex $s 1]] [expr {![i_same [lindex $s 0] [lindex $s 2]]}]] {1 ok 1 1 1}
        check "I2273-9 no error in the background" $::ms_bg {}
        ms_done $key
    }
    group I2273-10 {
        foreach {name how} {{A BOX FROM 25% TO 75% OF IT} box {A MIDDLE-BUTTON DRAG OF 60 PIXELS IN IT} pan {A CTRL-WHEEL NOTCH IN IT} wheel {THE KEY RIGHT IN IT} key} {
            set key [i_tran i10[incr ::i10n] {0 0}]
            ms_axes $key 2 {x1 1e-9 x2 2e-9}
            pcall wviewer::clear_history $key
            set own [i_span [i_raw $key 2] 0]
            set px [lindex [i_pt $key 2 0.5] 0]
            if {$how eq {box}} {
                set ref [i_under $key 2 [lindex [i_pt $key 2 0.25] 0] [lindex [i_pt $key 2 0.75] 0]]
                set r [i_box $key 2 0.25 0.75]
                set s [i_spans $key]
                set got [list $r [i_agree $s $ref] [expr {[lindex $ref 0] > 1e-9 && [lindex $ref 1] < 2e-9}]]
                set exp {ok {1 1 1} 1}
                set what "every strip is on the times under the box's edges on ITS typed axis, inside 1 to 2 ns (the box was read on the first strip's span and landed off the labels)"
            } elseif {$how eq {pan}} {
                set d [expr {[i_x_at $key 2 [expr {$px + 60}]] - [i_x_at $key 2 $px]}]
                set ref [list [expr {[lindex $own 0] - $d}] [expr {[lindex $own 1] - $d}]]
                set r [i_pan $key 2 60]
                set s [i_spans $key]
                set got [list $r [i_agree $s $ref] [expr {abs($d) < 1e-9}]]
                set exp {ok {1 1 1} 1}
                set what "every strip is on its typed window moved by what 60 pixels are on ITS axis (the strips were moved on the first strip's span)"
            } elseif {$how eq {wheel}} {
                set r [i_wheel $key 2 4 4]
                set s [i_spans $key]
                set got [list $r [expr {[lindex $s 2 0] > 1e-9 && [lindex $s 2 1] < 2e-9}] [i_same [lindex $s 0] [lindex $s 1]] [expr {[lindex $s 0 1] - [lindex $s 0 0] > 5e-9}]]
                set exp {ok 1 1 1}
                set what "it steps by itself inside its typed 1 to 2 ns and the two waveform strips step by themselves, as before this issue (its typed window was replaced by the first strip's step)"
            } else {
                set r [i_key $key 2 Right]
                set s [i_spans $key]
                set got [list $r [i_same [lindex $s 2] {1.05e-9 2.05e-9}] [i_same [lindex $s 0] [lindex $s 1]] [expr {![i_same [lindex $s 0] [lindex $s 2]]}]]
                set exp {ok 1 1 1}
                set what "it moves by a twentieth of its typed window, 1.05 to 2.05 ns, as before this issue (its typed window was replaced by the first strip's)"
            }
            check "I2273-10 A STRIP THAT NEVER HELD A WAVEFORM WHOSE X WAS TYPED IN Graph > Axes... (1 to 2 ns) ACTS BY ITS OWN LABELS, $name: $what" $got $exp
            ms_done $key
        }
        check "I2273-10 no error in the background" $::ms_bg {}
    }
    ## THREE MORE DOORS THAT READ THE WINDOW OF AN EMPTY STRIP
    group I2273-11 {
        set key [i_tran i11a {0 0}]
        set e0 [i_raw $key 2]
        set b [ms_box $key 2]
        set pxs [i_lnum $key 2 120]
        set s [i_spans $key]
        check "I2273-11 A LEFT-BUTTON DRAG OF 120 PIXELS OVER THE X NUMBERS OF A STRIP THAT NEVER HELD A WAVEFORM: every strip is on one span inside the run, narrower than the run (every waveform was sent to microseconds, on the code before this issue too)" \
            [list [i_same $e0 {0 1e-5}] [llength $pxs] [i_agree $s [lindex $s 0]] [i_inrun [lindex $s 0]] [expr {[lindex $s 0 1] - [lindex $s 0 0] < 5e-9}]] {1 2 {1 1 1} 1 1}
        ms_keyu $key
        check "I2273-11 ...ONE `u` gives every strip back" [list [i_same [i_raw $key 2] $e0] [i_inrun [lindex [i_spans $key] 0]]] {1 1}
        ms_done $key
        foreach sx {0 1} {
            set tag [expr {$sx ? {Shared X ticked} : {Shared X off}}]
            set key [i_tran i11b$sx {0 0}]
            if {$sx} { ms_shared $key 1 ; pcall wviewer::clear_history $key }
            pcall wviewer::set_target_strip 2 $key
            set b0 [lindex [i_spans $key] 0]
            set r [pcall wviewer::zoom_step $key in {}]
            set s [i_spans $key]
            check "I2273-11 A ZOOM STEP THAT NAMES NO STRIP (what View > Zoom In does with no strip pointed), THE TARGET STRIP ONE THAT NEVER HELD A WAVEFORM ($tag): the step is made through the first strip that holds a waveform: every strip on one span inside the run, the waveform strips stepped (the empty strip stepped on its own 0 to 10 us, and under Shared X every strip was handed that)" \
                [list [i_agree $s [lindex $s 0]] [i_inrun [lindex $s 0]] [expr {![i_same [lindex $s 0] $b0]}] [expr {[lindex $s 0 1] - [lindex $s 0 0] > 5e-9}]] {{1 1 1} 1 1 1}
            ms_done $key
        }
        set key [ms_session i11c tbms]
        ms_both $::ms_raw 1.0
        pcall wviewer::open $key
        ms_ready $key
        pcall wviewer::attach_raw $key $::ms_raw tran
        pcall wviewer::add_graph $key
        pcall wviewer::add_trace $key 1 v(a)
        pcall wviewer::add_graph $key
        pcall wviewer::add_trace $key 2 v(b)
        update
        pcall wviewer::clear_history $key
        set r [i_wheel $key 1 4 4 0.5]
        ms_shared $key 1
        set s [i_spans $key]
        check "I2273-11 SHARED X OFF, THE FIRST STRIP ONE THAT NEVER HELD A WAVEFORM, A CTRL-WHEEL NOTCH ON THE SECOND STRIP, THEN Shared X TICKED: every strip is on one span inside the run (the first strip had stepped on its own 0 to 10 us, and the tick handed that window to every strip: 1 ns to 8 us)" \
            [list $r [i_agree $s [lindex $s 1]] [i_inrun [lindex $s 1]]] {ok {1 1 1} 1}
        check "I2273-11 no error in the background" $::ms_bg {}
        ms_done $key
    }
    group I2273-6 {
        set key [i_tran i6 {0 0} 0]
        set made [pcall wviewer::new_subwin $key]
        update
        set gs [ms_gs $key]
        if {[llength [pcall wviewer::sw_runs $gs]] != 2} {
            puts "skip: I2273-6 a second sub-window could not be made by wviewer::new_subwin here ($made)"
        } else {
            ## the new sub-window holds one strip that never held a waveform
            ## and no other: a gesture in it has no strip to act through
            set bare [expr {[llength $gs] - 1}]
            set s0 [i_spans $key]
            set r [i_box $key $bare 0.3 0.6]
            set s [i_spans $key]
            check "I2273-6 A STRIP THAT NEVER HELD A WAVEFORM ALONE IN A SECOND SUB-WINDOW: a box in it is its own (no strip of ITS sub-window holds a waveform), and the strips of the first sub-window are not moved" \
                [list $r [pcall wviewer::x_acting $gs $bare] [i_agree [lrange $s 0 1] [lindex $s0 0]] [expr {![i_same [lindex $s $bare] [lindex $s0 $bare]]}]] [list ok $bare {1 1} 1]
        }
        check "I2273-6 no error in the background" $::ms_bg {}
        ms_done $key
    }
    ## SOMETHING DONE WHILE THE MIDDLE BUTTON IS DOWN IN THE STRIP THAT NEVER
    ## HELD A WAVEFORM. The drag is the acting strip's own from the press on, so
    ## a notch, a key or a rebuild of the strips during it finds every strip on
    ## its own window.
    ## a middle-button drag in strip gi: press, 40 pixels left, `script` (with
    ## ::i_qx ::i_qy: where the pointer stands then), 40 pixels more, release
    proc i_drag_with {key gi script} {
        lassign [i_pt $key $gi 0.5] px py
        if {$px eq {}} { return NOBOX }
        ms_focus $key
        ms_ev $key <Motion> -x $px -y $py -state 0
        ms_ev $key <ButtonPress-2> -x $px -y $py -state 0
        ms_ev $key <B2-Motion> -x [expr {$px - 40}] -y $py -state 512
        set ::i_qx [expr {$px - 40}] ; set ::i_qy $py
        uplevel 1 $script
        ms_ev $key <B2-Motion> -x [expr {$px - 80}] -y $py -state 512
        ms_ev $key <ButtonRelease-2> -x [expr {$px - 80}] -y $py -state 512
        ms_ctx $key
        return ok
    }
    ## 1 when two spans are one span, on a linear or on a logarithmic scale
    proc i_one {a b} { return [expr {[i_same $a $b] || [i_same_log $a $b] ? 1 : 0}] }
    set ::i_lines {}
    set i_tr {apply {{cmd op} {lappend ::i_lines [lindex $cmd 1]}}}
    catch {trace add execution ::wviewer::log_action enter $i_tr}
    group I2273-12 {
        set n12 0
        set l_ctrl {}
        foreach {what script} {
            {a Ctrl-wheel notch} { ms_ev $key <ButtonPress-4> -x $::i_qx -y $::i_qy -state 516 ; ms_ev $key <ButtonRelease-4> -x $::i_qx -y $::i_qy -state 516 }
            {a Shift-wheel notch} { ms_ev $key <ButtonPress-4> -x $::i_qx -y $::i_qy -state 513 ; ms_ev $key <ButtonRelease-4> -x $::i_qx -y $::i_qy -state 513 }
            {a plain wheel notch} { ms_ev $key <ButtonPress-4> -x $::i_qx -y $::i_qy -state 512 ; ms_ev $key <ButtonRelease-4> -x $::i_qx -y $::i_qy -state 512 }
            {the key Right} { ms_ev $key <KeyPress-Right> -x $::i_qx -y $::i_qy -state 512 ; ms_ev $key <KeyRelease-Right> -x $::i_qx -y $::i_qy -state 512 }
            {the reload a run's end and Ctrl-R make (wviewer::reload)} { pcall wviewer::reload $key ; update }
            {a rebuild of the strips with the view kept (wviewer::regenerate, what Add Trace and a resize end in)} { pcall wviewer::regenerate $key [wviewer::view_keep $key [wviewer::view_take $key]] ; update }
        } {
            set res {}
            foreach where {2 0} {
                set key [i_tran i12a[incr n12] {1 0}]
                set ::i_lines {}
                i_drag_with $key $where $script
                ms_ctx $key
                lappend res [i_spans $key] [expr {[xschem getprop rect 2 2 logx] in {0 {}} ? 1 : 0}] $::i_lines
                ms_done $key
            }
            lassign $res s3 lg3 l3 s1 lg1 l1
            if {$what eq {a Ctrl-wheel notch}} { set l_ctrl $l3 }
            check "I2273-12 THE FIRST STRIP ON LOG X, A MIDDLE-BUTTON DRAG IN THE STRIP THAT NEVER HELD A WAVEFORM WITH $what WHILE THE BUTTON IS DOWN (40 pixels, that, 40 pixels more, release): every strip is where the same hand ON the first strip leaves it, the linear waveform strip on times of the run, the empty strip on its linear scale (the linear waveform strip went to minus nine seconds: the first strip's powers read as seconds)" \
                [list [lmap a $s3 b $s1 {i_one $a $b}] [expr {[lindex $s3 1 0] > -1e-7 && [lindex $s3 1 1] < 1e-6 ? 1 : 0}] $lg3] {{1 1 1} 1 1}
        }
        set pl {}
        foreach ln $l_ctrl { if {[lindex $ln 0] eq {wviewer::zoom_to} && [lindex $ln end] eq {pan}} { set pl $ln } }
        set okl {}
        catch {
            foreach {gi e} [lindex $pl 2] {
                if {$gi in {1 2}} { lappend okl [expr {[string is double -strict [dict get $e x1]] && abs([dict get $e x1]) < 1e-6 && abs([dict get $e x2]) < 1e-6 ? 1 : 0}] }
            }
        }
        check "I2273-12 ...THE LINE THE SESSION LOG GETS FOR THE DRAG WITH THE CTRL-WHEEL NOTCH DURING IT names each strip's own window: the ends of the two linear strips are times of the run (the linear waveform strip was named with the first strip's powers, about minus nine)" \
            [list [expr {[llength $pl] > 0 ? 1 : 0}] $okl] {1 {1 1}}
        set key [i_tran i12v {1 0}]
        lassign [i_pt $key 2 0.5] px py
        ms_ev $key <Motion> -x $px -y $py -state 0
        ms_ev $key <ButtonPress-2> -x $px -y $py -state 0
        ms_ev $key <B2-Motion> -x [expr {$px - 60}] -y $py -state 512
        ms_ctx $key
        set w [i_raw $key 2]
        set a {} ; set b {}
        catch {
            set cur [dict get [lindex [pcall wviewer::view_take $key] 2] cur]
            set a [dict get $cur x1] ; set b [dict get $cur x2]
        }
        ms_ctx $key
        set during [list [expr {[xschem getprop rect 2 2 logx] in {0 {}} ? 1 : 0}] \
                         [expr {[string is double -strict $a] && [string is double -strict $b] && $a > 0 && $a < 1e-6 && $b > 0 && $b < 1e-6 ? 1 : 0}] \
                         [i_same_log $w [lindex [i_spans $key] 0]]]
        ms_ev $key <B2-Motion> -x [expr {$px - 120}] -y $py -state 512
        ms_ev $key <ButtonRelease-2> -x [expr {$px - 120}] -y $py -state 512
        ms_ctx $key
        check "I2273-12 THE VIEW TAKEN WHILE THE MIDDLE BUTTON IS DOWN IN THE EMPTY STRIP (what an undo step, a saved state and a rebuild read): the empty strip is on its own linear scale, and its window is the first strip's span in its own figures, times of the run (it held the first strip's powers, about minus nine)" \
            $during {1 1 1}
        ms_done $key
        set seq {}
        foreach where {2 0} {
            set key [i_tran i12q$where {1 0}]
            i_box $key 0 0.1 0.9
            set st {}
            i_drag_with $key $where { ms_ev $key <ButtonPress-4> -x $::i_qx -y $::i_qy -state 516 ; ms_ev $key <ButtonRelease-4> -x $::i_qx -y $::i_qy -state 516 }
            lappend st [i_spans $key]
            ms_keyu $key ; lappend st [i_spans $key]
            i_box $key 2 0.3 0.6 ; lappend st [i_spans $key]
            i_pan $key 2 -100 ; lappend st [i_spans $key]
            ms_keyu $key ; i_key $key 1 f ; i_key $key 2 f ; lappend st [i_spans $key]
            lappend seq $st
            ms_done $key
        }
        lassign $seq q3 q1
        check "I2273-12 AFTER A BOX ON THE FIRST STRIP: the drag in the empty strip with a Ctrl-wheel notch during it; `u`; a box IN the empty strip; a drag of 100 pixels in it; then `u` and `f` in the second and in the empty strip: after each of the five every strip is where the same five leave it when the first drag is made ON the first strip (after `u` the EMPTY strip stood on minus nine seconds, `f` left it there, and each box and drag in it sent the linear waveform strip there again)" \
            [lmap a $q3 b $q1 {lmap x $a y $b {i_one $x $y}}] {{1 1 1} {1 1 1} {1 1 1} {1 1 1} {1 1 1}}
        set key [i_tran i12y {1 0}]
        set b [ms_box $key 2]
        set yres {}
        set ydur {}
        set yaft {}
        if {[llength $b] == 4} {
            lassign $b bx1 by1 bx2 by2
            set px [expr {$bx1 - 15}] ; set py [expr {($by1 + $by2) / 2}]
            ms_ctx $key
            set x0 [i_spans $key]
            set e0 [i_raw $key 2]
            set ya0 [list [xschem getprop rect 2 0 y1] [xschem getprop rect 2 0 y2]]
            set ye0 [list [xschem getprop rect 2 2 y1] [xschem getprop rect 2 2 y2]]
            ms_ev $key <Motion> -x $px -y $py -state 0
            ms_ev $key <ButtonPress-2> -x $px -y $py -state 0
            ms_ev $key <B2-Motion> -x $px -y [expr {$py + 15}] -state 512
            ms_ctx $key
            set a {} ; set c {}
            catch {
                set cur [dict get [lindex [pcall wviewer::view_take $key] 2] cur]
                set a [dict get $cur x1] ; set c [dict get $cur x2]
            }
            ms_ctx $key
            lappend ydur [expr {[xschem getprop rect 2 2 logx] in {0 {}} ? 1 : 0}] [i_same [i_raw $key 2] $e0] \
                         [expr {[string is double -strict $a] && [string is double -strict $c] && [i_same [list $a $c] $e0] ? 1 : 0}]
            ms_ev $key <ButtonPress-4> -x $px -y [expr {$py + 15}] -state 516
            ms_ev $key <ButtonRelease-4> -x $px -y [expr {$py + 15}] -state 516
            ms_ctx $key
            lappend ydur [expr {[xschem getprop rect 2 2 logx] in {0 {}} ? 1 : 0}] \
                         [lmap p [lrange [i_spans $key] 1 2] {expr {[lindex $p 0] > -1e-3 ? 1 : 0}}]
            ms_ev $key <B2-Motion> -x $px -y [expr {$py + 30}] -state 512
            ms_ev $key <ButtonRelease-2> -x $px -y [expr {$py + 30}] -state 512
            ms_ctx $key
            set yres [list [expr {[list [xschem getprop rect 2 0 y1] [xschem getprop rect 2 0 y2]] eq $ya0 ? 1 : 0}] \
                           [expr {[list [xschem getprop rect 2 2 y1] [xschem getprop rect 2 2 y2]] ne $ye0 ? 1 : 0}]]
            ms_keyu $key
            lappend yaft [lmap p [i_spans $key] q $x0 {i_one $p $q}]
            i_box $key 2 0.3 0.6
            set sb [i_spans $key]
            ms_done $key
            set key [i_tran i12yr {1 0}]
            i_box $key 2 0.3 0.6
            lappend yaft [lmap p $sb q [i_spans $key] {i_one $p $q}]
        }
        check "I2273-12 A MIDDLE-BUTTON DRAG THAT BEGINS LEFT OF THE EMPTY STRIP'S PLOT, OVER ITS Y AXIS, is that strip's own, as before: with the button down the strip's rect is on its own window and its linear scale and a view taken then holds that window; after a Ctrl-wheel notch with the button down it is linear still and no linear strip is on a power read as seconds (the rect carried the first strip's powers and its Log X scale for the length of the drag, and the notch stored them as a window)" \
            $ydur {1 1 1 1 {1 1}}
        check "I2273-12 ...AT ITS RELEASE the strip's Y has moved and the first strip's Y has not" \
            $yres {1 1}
        check "I2273-12 ...`u` THEN GIVES EVERY STRIP THE WINDOW IT SHOWED, AND A BOX IN THE EMPTY STRIP IS THE BOX THE SAME HAND MAKES IN A FRESH VIEWER (after `u` the empty strip stood on about minus nine seconds, and the box sent the linear waveform strip there)" \
            $yaft {{1 1 1} {1 1 1}}
        ms_done $key
        check "I2273-12 no error in the background" $::ms_bg {}
    }
    ## A PRESS IN THAT STRIP WHOSE RELEASE NEVER COMES, and what is done next
    group I2273-13 {
        set n13 0
        foreach {what script} {
            {a Ctrl-wheel notch in the empty strip} { i_wheel $key 2 4 4 }
            {the key Right in the empty strip} { i_key $key 2 Right }
            {`f`} { i_key $key 2 f }
            {Shared X ticked} { ms_shared $key 1 }
            {a middle-button drag of 100 pixels in the empty strip} { i_pan $key 2 -100 }
            {a right-button box in the empty strip} { i_box $key 2 0.3 0.6 }
            {a right-button box on the first strip} { i_box $key 0 0.3 0.6 }
            {a waveform plotted INTO the empty strip and a drag of 100 pixels in it} { pcall wviewer::add_trace $key 2 v(a) ; update ; i_pan $key 2 -100 }
        } {
            ## (against the same pixels LET GO; where a waveform is plotted
            ## between, against the same press ON the first strip: the lost
            ## drag is then closed on a strip that holds a waveform)
            set plot [string match {a waveform plotted*} $what]
            set res {}
            foreach {where let} [expr {$plot ? {2 0 0 0} : {2 0 2 1}}] {
                set key [i_tran i13a[incr n13] {1 0}]
                lassign [i_pt $key $where 0.5] px py
                ms_ev $key <Motion> -x $px -y $py -state 0
                ms_ev $key <ButtonPress-2> -x $px -y $py -state 0
                ms_ev $key <B2-Motion> -x [expr {$px - 40}] -y $py -state 512
                if {$let} { ms_ev $key <ButtonRelease-2> -x [expr {$px - 40}] -y $py -state 512 }
                eval $script
                ms_ctx $key
                lappend res [i_spans $key] [expr {[xschem getprop rect 2 2 logx] in {0 {}} ? 1 : 0}] \
                            [list [xschem getprop rect 2 0 y1] [xschem getprop rect 2 0 y2]]
                ms_done $key
            }
            lassign $res s3 lg3 y3 sr lgr yr
            check "I2273-13 A MIDDLE-BUTTON PRESS AND 40 PIXELS IN THE EMPTY STRIP, NO RELEASE, THEN $what: every strip is where [expr {$plot ? {the same press ON the first strip and the same thing after it leave it} : {the same 40 pixels LET GO and the same thing after them leave it, the first strip's Y with it}}], and the empty strip's rect is on its linear scale (the empty strip stood on the first strip's powers, about minus nine seconds, or kept its Log X scale; a strip that had been given a waveform was put on 0 to 10u; the next drag began where the lost one stood)" \
                [list [lmap a $s3 b $sr {i_one $a $b}] [expr {$plot || $y3 eq $yr ? 1 : 0}] $lg3 $lgr] {{1 1 1} 1 1 1}
        }
        set key [i_tran i13z {1 0}]
        lassign [i_pt $key 2 0.5] px py
        ms_ev $key <Motion> -x $px -y $py -state 0
        ms_ev $key <ButtonPress-2> -x $px -y $py -state 0
        ms_ev $key <B2-Motion> -x [expr {$px - 40}] -y $py -state 512
        ms_ctx $key
        set s0 [i_spans $key]
        set ::i_lines {}
        i_pan $key 0 0
        check "I2273-13 ...THEN A MIDDLE PRESS LET GO WHERE IT WAS ON THE FIRST STRIP: no strip moves and the session log gets no line (it got one that put the empty strip on 0 to 10u)" \
            [list [lmap a [i_spans $key] b $s0 {i_one $a $b}] [llength $::i_lines]] {{1 1 1} 0}
        ms_done $key
        check "I2273-13 no error in the background" $::ms_bg {}
    }
    catch {trace remove execution ::wviewer::log_action enter $i_tr}
    ## THE BOX KEEPS THE STRIP OF ITS PRESS; AN ERROR OUT OF THE ENGINE'S CALL
    ## AT A RELEASE; A RIGHT CLICK UNDER A HELD MIDDLE BUTTON
    group I2273-14 {
        set res {}
        foreach where {2 0} {
            set key [i_tran i14a$where {1 0}]
            lassign [i_pt $key $where 0.3 0.75] pa ya
            lassign [i_pt $key $where 0.6 0.4] pb yb
            ms_ev $key <Motion> -x $pa -y $ya -state 0
            ms_ev $key <ButtonPress-3> -x $pa -y $ya -state 0
            ms_ev $key <B3-Motion> -x [expr {($pa + $pb) / 2}] -y [expr {($ya + $yb) / 2}] -state 1024
            pcall wviewer::add_graph $key ; update
            ms_ev $key <B3-Motion> -x $pb -y $yb -state 1024
            ms_ev $key <ButtonRelease-3> -x $pb -y $yb -state 1024
            ms_ctx $key
            lappend res [i_spans $key]
            ms_done $key
        }
        lassign $res s3 s1
        check "I2273-14 A STRIP ADDED (Graph > Add Graph) BETWEEN THE PRESS AND THE RELEASE OF A BOX IN THE EMPTY STRIP: the box is the one the same hand ON the first strip gives, the waveforms on times of the run (the release looked the strip up again under the press's pixel, where another strip stood by then, and every waveform went to microseconds)" \
            [list [llength $s3] [lmap a [lrange $s3 0 2] b [lrange $s1 0 2] {i_one $a $b}] [expr {[llength $s3] > 1 && [lindex $s3 1 1] < 1e-7 ? 1 : 0}]] {4 {1 1 1} 1}
        set key [i_tran i14d {1 0}]
        lassign [i_pt $key 2 0.3 0.75] pa ya
        lassign [i_pt $key 2 0.6 0.4] pb yb
        ms_ev $key <Motion> -x $pa -y $ya -state 0
        ms_ev $key <ButtonPress-3> -x $pa -y $ya -state 0
        ms_ev $key <B3-Motion> -x [expr {($pa + $pb) / 2}] -y [expr {($ya + $yb) / 2}] -state 1024
        pcall wviewer::delete_items {0} {} {} $key ; update
        ms_ctx $key
        set sd [i_spans $key]
        ms_ev $key <B3-Motion> -x $pb -y $yb -state 1024
        ms_ev $key <ButtonRelease-3> -x $pb -y $yb -state 1024
        ms_ctx $key
        check "I2273-14 A STRIP DELETED BETWEEN THE PRESS AND THE RELEASE OF A BOX IN THE EMPTY STRIP: the box is given up, the strips that stay are where the delete left them, and no gesture is left open" \
            [list [llength $sd] [lmap a [i_spans $key] b $sd {i_one $a $b}] [info exists ::wviewer::xgest($key)]] {2 {1 1} 0}
        ms_done $key
        foreach {g what} {box {A BOX} lnum {A LEFT-BUTTON DRAG OVER THE X NUMBERS}} {
            set key [i_tran i14e$g {1 0}]
            ms_focus $key
            set ::i_boom 0
            rename ::xschem ::xschem_i14real
            proc ::xschem {args} {
                if {$::i_boom && [lindex $args 0] eq {callback} && [lindex $args 2] == 5} {
                    set ::i_boom 0
                    uplevel 1 [linsert $args 0 ::xschem_i14real]
                    error "boom (the row's own)"
                }
                return [uplevel 1 [linsert $args 0 ::xschem_i14real]]
            }
            catch {
                if {$g eq {box}} {
                    lassign [i_pt $key 2 0.3 0.75] pa ya
                    lassign [i_pt $key 2 0.6 0.4] pb yb
                    ms_ev $key <Motion> -x $pa -y $ya -state 0
                    ms_ev $key <ButtonPress-3> -x $pa -y $ya -state 0
                    ms_ev $key <B3-Motion> -x $pb -y $yb -state 1024
                    set ::i_boom 1
                    ms_ev $key <ButtonRelease-3> -x $pb -y $yb -state 1024
                } else {
                    lassign [ms_box $key 2] x1 y1 x2 y2
                    set px [expr {($x1 + $x2) / 2}] ; set py [expr {$y2 + 9}]
                    ms_ev $key <Motion> -x $px -y $py -state 0
                    ms_ev $key <ButtonPress-1> -x $px -y $py -state 0
                    ms_ev $key <B1-Motion> -x [expr {$px - 100}] -y $py -state 256
                    set ::i_boom 1
                    ms_ev $key <ButtonRelease-1> -x [expr {$px - 100}] -y $py -state 256
                }
            }
            set fired [expr {!$::i_boom}]
            set ::i_boom 0
            rename ::xschem {} ; rename ::xschem_i14real ::xschem
            update
            ms_ctx $key
            set bg $::ms_bg ; set ::ms_bg {}
            set a {}
            catch { set a [dict get [dict get [lindex [pcall wviewer::view_take $key] 2] cur] x1] }
            ms_ctx $key
            check "I2273-14 AN ERROR OUT OF THE ENGINE'S CALL AT THE RELEASE OF $what IN THE EMPTY STRIP (a stand-in of the engine's command that raises after the release has run): the error is passed on, and the strip has its own linear scale back, no gesture is open, and a view taken then holds no power read as seconds (the strip stayed on the first strip's powers and its Log X scale, and a notch, a view or `u` read them)" \
                [list $fired [expr {[string match {*boom*} $bg] ? 1 : 0}] [expr {[xschem getprop rect 2 2 logx] in {0 {}} ? 1 : 0}] [info exists ::wviewer::xgest($key)] [expr {[string is double -strict $a] && $a > -1e-3 ? 1 : 0}]] {1 1 1 0 1}
            ms_done $key
        }
        set res {}
        foreach click {1 0} {
            set key [i_tran i14c$click {1 0}]
            ms_ctx $key
            set y0 [list [xschem getprop rect 2 0 y1] [xschem getprop rect 2 0 y2]]
            set h0 [pcall wviewer::history_depth $key]
            lassign [i_pt $key 2 0.5] px py
            ms_ev $key <Motion> -x $px -y $py -state 0
            ms_ev $key <ButtonPress-2> -x $px -y $py -state 0
            ms_ev $key <B2-Motion> -x [expr {$px - 40}] -y $py -state 512
            if {$click} {
                ms_ev $key <ButtonPress-3> -x [expr {$px - 40}] -y $py -state 512
                ms_ev $key <ButtonRelease-3> -x [expr {$px - 40}] -y $py -state 1536
            }
            ms_ev $key <B2-Motion> -x [expr {$px - 80}] -y $py -state 512
            ms_ev $key <ButtonRelease-2> -x [expr {$px - 80}] -y $py -state 512
            ms_ctx $key
            lappend res [i_spans $key] [expr {[list [xschem getprop rect 2 0 y1] [xschem getprop rect 2 0 y2]] eq $y0 ? 1 : 0}] \
                        [expr {[pcall wviewer::history_depth $key] eq $h0 ? 1 : 0}] [info exists ::wviewer::mmbthru($key)]
            ms_done $key
        }
        lassign $res sc yc hc oc sn yn hn on
        check "I2273-14 THE RIGHT BUTTON PRESSED AND LET GO WHILE THE MIDDLE BUTTON IS HELD IN THE EMPTY STRIP (40 pixels, the click, 40 pixels more, release): nothing of the click reaches the engine: every strip is where the same drag with no click leaves it, the first strip's Y has not moved, no undo step is stored and the drag is closed (the click zoomed the first strip's Y and stored a step)" \
            [list [lmap a $sc b $sn {i_one $a $b}] $yc $hc $oc] {{1 1 1} 1 1 0}
        ## a box begun first, the middle button pressed during it
        set key [i_tran i14bf {1 0}]
        ms_ctx $key
        set h0 [lindex [pcall wviewer::history_depth $key] 0]
        lassign [i_pt $key 2 0.3 0.75] pa ya ; lassign [i_pt $key 2 0.6 0.4] pb yb
        ms_ev $key <Motion> -x $pa -y $ya -state 0
        ms_ev $key <ButtonPress-3> -x $pa -y $ya -state 0
        ms_ev $key <B3-Motion> -x [expr {($pa + $pb) / 2}] -y [expr {($ya + $yb) / 2}] -state 1024
        ms_ev $key <ButtonPress-2> -x [expr {($pa + $pb) / 2}] -y [expr {($ya + $yb) / 2}] -state 1024
        ms_ev $key <B2-Motion> -x $pb -y $yb -state 1536
        ms_ev $key <ButtonRelease-3> -x $pb -y $yb -state 1536
        ms_ctx $key
        set mid [list [expr {[lindex [pcall wviewer::history_depth $key] 0] - $h0}] [expr {([xschem get ui_state] & 32768) != 0}]]
        ms_ev $key <B2-Motion> -x [expr {$pb - 30}] -y $yb -state 512
        ms_ev $key <ButtonRelease-2> -x [expr {$pb - 30}] -y $yb -state 512
        ms_ctx $key
        set sp [i_spans $key]
        check "I2273-14 A BOX UNDER WAY IN THE EMPTY STRIP, THE MIDDLE BUTTON PRESSED DURING IT, THE RIGHT BUTTON LET GO, THEN THE MIDDLE ONE: the box's release is the engine's, as its press was (one undo step at it, no box left open in the engine), and at the end the three strips show one window on times of the run and no gesture is open (the release was taken away from the engine, which left the box open, stored no step and left the linear waveform strip on microseconds)" \
            [list $mid [lmap a $sp {i_one $a [lindex $sp 0]}] [expr {[string is double -strict [lindex $sp 1 1]] && [lindex $sp 1 1] < 1e-6 ? 1 : 0}] [info exists ::wviewer::xgest($key)]] {{1 0} {1 1 1} 1 0}
        ms_done $key
        check "I2273-14 no error in the background" $::ms_bg {}
    }
    ## --- graphs embedded in a sheet: the engine's doors are shared ---------
    proc i_sheet_pix {gi wx1 wy1 wx2 wy2 fx} {
        set z [xschem get zoom] ; set xo [xschem get xorigin] ; set yo [xschem get yorigin]
        foreach fy {0.5 0.4 0.6 0.3 0.7} {
            set px [expr {int(($wx1 + ($wx2 - $wx1) * $fx + $xo) / $z)}]
            set py [expr {int(($wy1 + ($wy2 - $wy1) * $fy + $yo) / $z)}]
            if {[xschem get graph_plotbox_at $gi $px $py]} { return [list $px $py] }
        }
        return {}
    }
    proc i_rect {gi} { return [list [xschem getprop rect 2 $gi x1] [xschem getprop rect 2 $gi x2]] }
    group I2273-S {
        catch {xschem new_schematic switch .drw}
        catch {xschem select_all} ; catch {xschem delete} ; catch {xschem unselect_all} ; catch {xschem set_modify 0}
        xschem set rectcolor 2
        xschem rect 0 0 800 400 -1 {flags=graph x1=0 x2=1e-8} 0
        xschem rect 0 1000 800 1400 -1 {flags=graph x1=0 x2=1e-5} 0
        catch {xschem raw clear}
        xschem raw new i2273.raw tran time 0 1e-8 1e-9
        xschem raw add v_a {time 1e8 *}
        xschem setprop rect 2 0 node v_a
        xschem unselect_all
        catch {wm deiconify .} ; catch {raise .}
        for {set i 0} {$i < 100} {incr i} { catch {update} ; if {[winfo exists .drw] && [winfo ismapped .drw]} { break } ; after 20 }
        catch {xschem zoom_full} ; catch {update}
        ## the graph with no wave tells no plot box: its pixels are worked out
        ## from the graph above it, which has the same width
        set pa [i_sheet_pix 0 0 0 800 400 0.3]
        set pb [i_sheet_pix 0 0 0 800 400 0.6]
        set z [xschem get zoom]
        set dy [expr {int(1000 / $z)}]
        if {[llength $pa] != 2 || [llength $pb] != 2} {
            puts "skip: I2273-S no pixel inside the sheet's graph could be found here"
        } else {
            lassign $pa ax ay ; lassign $pb bx by
            set ay [expr {$ay + $dy}] ; set by [expr {$by + $dy}]
            xschem callback .drw 6 $ax $ay 0 0 0 0
            xschem callback .drw 4 $ax $ay 0 3 0 0
            xschem callback .drw 6 $bx $by 0 0 0 1024
            xschem callback .drw 5 $bx $by 0 3 0 1024
            update
            set g0 [i_rect 0] ; set g1 [i_rect 1]
            check "I2273-S ON A SHEET (two graphs embedded in a schematic, the second with no wave, on 0 to 10 us): a right-button box in the graph with no wave is read on that graph's own window and handed to the graph that shares its X, as before this issue (the Waveforms window alone acts through the first strip)" \
                [list [expr {[lindex $g1 0] > 1e-6 && [lindex $g1 1] < 9e-6}] [i_same $g0 $g1]] {1 1}
            xschem callback .drw 6 $ax $ay 0 0 0 0
            xschem callback .drw 4 $ax $ay 0 2 0 0
            xschem callback .drw 6 [expr {$ax - 40}] $ay 0 0 0 512
            xschem callback .drw 5 [expr {$ax - 40}] $ay 0 2 0 512
            update
            set h0 [i_rect 0] ; set h1 [i_rect 1]
            check "I2273-S ...and a middle-button pan there moves both graphs on that window, as before this issue" \
                [list [expr {![i_same $h1 $g1]}] [i_same $h0 $h1]] {1 1}
        }
        catch {xschem select_all} ; catch {xschem delete} ; catch {xschem unselect_all} ; catch {xschem set_modify 0}
        catch {xschem raw clear}
        check "I2273-S no error in the background" $::ms_bg {}
    }
    set logf [pcall xschem get actionlog_filename]
    if {$logf eq {} || [string match ERR:* $logf]} {
        puts "skip: I2273-L rows -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
    } else {
        proc i_logsize {} { return [file size $::logf] }
        proc i_loggained {n} {
            set fd [open $::logf r] ; seek $fd $n ; set t [read $fd] ; close $fd
            set o {}
            foreach l [split $t \n] { if {[string trim $l] ne {} && ![string match {#*} $l]} { lappend o $l } }
            return $o
        }
        proc i_replay {lines} {
            set lf [file join $::scratch replay_2273.log]
            set f [open $lf w] ; puts $f [join $lines \n] ; close $f
            set r [pcall replay_action_log $lf]
            update
            file delete -force [file join $::scratch replay_2273.log]
            return $r
        }
        group I2273-L {
            set key [i_tran il {0 0}]
            set n0 [i_logsize]
            i_box $key 2 0.3 0.6
            i_wheel $key 2 4 4 0.5
            i_pan $key 2 -60
            update
            set sess [i_raws $key]
            set lines [i_loggained $n0]
            ms_done $key
            set z [lsearch -all -inline -regexp $lines {^wviewer::(zoom_to|zoom_step) }]
            set key [i_tran il {0 0}]
            set r [i_replay $z]
            ms_ctx $key
            check "I2273-L (the session log on) A BOX, A CTRL-WHEEL NOTCH AND A PAN IN THE STRIP THAT NEVER HELD A WAVEFORM write one line each (wviewer::zoom_to, wviewer::zoom_step, wviewer::zoom_to ... pan); those lines given again (Tools > Replay action log...) on a viewer built the same way end on the session's windows, strip for strip" \
                [list [llength $z] [string match ERR:* $r] [lmap a [i_raws $key] b $sess {i_same $a $b}]] {3 0 {1 1 1}}
            ms_done $key
        }
    }
    catch {rename wviewer::zoom_clock {}}
    catch {rename wviewer::__i_zoom_clock wviewer::zoom_clock}
} else {
    puts "skip: I2273-1 to I2273-14, I2273-S and I2273-L need a display (the Waveforms window's buttons, wheel and keys)"
}
check "I2273 no error in the background at the end" $::ms_bg {}
ms_end
