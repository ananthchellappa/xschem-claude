# tests/headless/test_wave_zoom_other_scale_2141.tcl -- issue 2141: a zoom on
# one strip hands its X window to the strips that share it in each strip's OWN
# scale.
#
# The user's card
# (`right-button-zoom-on-a-logarithmic-strip-gives-the-linear-strip-beside-it-the-powers-as-its-window`,
# answered `convert`): "Hand the window over in the other strip's own scale. A
# zoom on one strip then shows the same span of time or frequency on the strips
# beside it."
#
# Issue    doc/claude/issues/2141-*.md
# Code     src/draw.c graph_x_hand(), graph_rect_logx(), graph_axis_zoom();
#          src/callback.c waves_put_x(), waves_callback() (every write of an
#          X window in its loop over the graphs)
# Fixture  tests/headless/wave_xy_lib.tcl (its header)
#
# Bands (both arms)
#   R2141-A  the engine's typed door (`xschem graph_axis_zoom <strip> x <lo>
#            <hi>`, the apply of the drag over the X numbers) on two graphs of
#            an unsaved sheet in memory, one logarithmic, one linear: both
#            directions, an end with no place on a logarithmic X, an end that
#            is not a finite number, two graphs of one scale
# Bands (display arm only)
#   R2141-1  the card: a right-button box on the logarithmic strip of three
#   R2141-2  the mirror: a box on a linear strip
#   R2141-3  Graph > Shared X Axis on: both directions, and the window dragged
#            larger after each
#   R2141-4  one `u` puts every strip back, `U` gives the zoom again
#   R2141-5  a box whose lower end is below zero: the logarithmic strip begins
#            at the run's lowest time and ends where the box ends (turned by
#            issue 2274: it kept its window), nothing is said
#   R2141-6  the drag over the X numbers' apply on the viewer's strips
#   R2141-7  the user's own Log X strip FIRST under Shared X (issue 2082's
#            state): a box on a plain strip, and the window dragged larger
#   R2141-8  the pan (a middle-button drag in the plot), both directions
#   R2141-9  a middle-button drag under the X axis of a LINEAR strip: every
#            strip on one real span (the same drag under a logarithmic strip
#            of a transient from time zero is an older defect, the issue's
#            Open 4, and has no row here)
#   R2141-10 a pan on a linear strip across time zero: the logarithmic strip
#            begins at the run's lowest time and ends where the linear strips
#            end (turned by issue 2274: it stood on a window it had before)
#   R2141-11 the mirror state: an AC result whose FIRST strip the user put on
#            Linear X, Shared X on
#   R2141-N  the join of the eleventh round with issue 2146: a NOISE result,
#            the strip of a spectrum (logarithmic by the analysis) beside a
#            strip the user put on Linear X: a box, a pan and a drag under
#            the X axis, both ways; and the right button's press seen by the
#            keyboard's watch of issue 2121
#   R2141-B  two graphs embedded in a SHEET: the engine's arrow keys and wheel,
#            the pointer in the logarithmic graph and then in the linear one.
#            NOT the Waveforms window: there the wheel and the arrow keys are
#            the viewer's own (wviewer::wheel), no door of this issue, and no
#            row here drives them
# Band (display arm with the session log on: --logdir)
#   R2141-L  the line of the zoom names each strip's window in its own scale,
#            a replay ends on the same windows; a line written before this
#            issue is read as it was
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_wave_zoom_other_scale_2141
#   tests/headless/run_suites.sh test_wave_zoom_other_scale_2141
#   tests/headless/run_suites.sh --logdir test_wave_zoom_other_scale_2141

source [file join [file dirname [info script]] scratch.tcl]
set scratch [test_scratch wave_zoom_scale_2141]
source [file join [file dirname [info script]] wave_xy_lib.tcl]
# band A edits an unsaved sheet in memory: no autosave file of it is written
set ::autosave_backup 0

## the X window of strip (graph) gi as its rect holds it in the window that is
## current: two numbers, powers of ten on a logarithmic X
proc r_rect {gi} {
    if {[catch {list [xschem getprop rect 2 $gi x1] [xschem getprop rect 2 $gi x2]} r]} { return ERR:$r }
    return $r
}
proc r_raw {key gi} {
    if {[catch {xschem new_schematic switch [ms_drw $key]} e]} { return ERR:$e }
    return [r_rect $gi]
}
## a window `w` of a strip whose X is logarithmic (`lg`) or linear, as the two
## VALUES it spans
proc r_span {w lg} {
    set o {}
    foreach v $w {
        if {![string is double -strict $v]} { return "NOT-A-NUMBER:$w" }
        lappend o [expr {$lg ? pow(10.0, $v) : double($v)}]
    }
    return $o
}
## the span each strip of the viewer shows
proc r_spans {key} {
    set o {}
    set i -1
    foreach lg [ms_logs $key] { incr i ; lappend o [r_span [r_raw $key $i] $lg] }
    return $o
}
## 1 when two spans are one span: each end within a hundred-thousandth of its
## size (a rect keeps eight figures of an end, and a power of ten read back is
## the value to about seven)
proc r_same {a b} {
    if {[llength $a] != 2 || [llength $b] != 2} { return 0 }
    foreach x $a y $b {
        if {![string is double -strict $x] || ![string is double -strict $y]} { return 0 }
        if {abs($x - $y) > 1e-5 * (abs($x) + abs($y))} { return 0 }
    }
    return 1
}
## per strip of `spans`: 1 when it is the span `ref`
proc r_agree {spans ref} { return [lmap s $spans {r_same $s $ref}] }
## 1 when the span lies inside lo..hi, the smaller end first
proc r_inside {s lo hi} {
    if {[llength $s] != 2} { return 0 }
    lassign $s a b
    if {![string is double -strict $a] || ![string is double -strict $b]} { return 0 }
    return [expr {$a >= $lo && $b <= $hi && $a < $b ? 1 : 0}]
}
## a right-button box in strip gi from the fraction `fa` to the fraction `fb`
## of its plot box's width, a band of its height
proc r_box {key gi fa fb} {
    set b {}
    for {set i 0} {$i < 200} {incr i} {
        set b [ms_box $key $gi]
        if {[llength $b] == 4} { break }
        update
        after 20
    }
    if {[llength $b] != 4} { return NOBOX }
    lassign $b x1 y1 x2 y2
    set pa [expr {$x1 + int(($x2 - $x1) * $fa)}]
    set pb [expr {$x1 + int(($x2 - $x1) * $fb)}]
    set ya [expr {$y2 - int(($y2 - $y1) * 0.25)}]
    set yb [expr {$y2 - int(($y2 - $y1) * 0.6)}]
    ms_ev $key <Motion> -x $pa -y $ya -state 0
    ms_ev $key <ButtonPress-3> -x $pa -y $ya -state 0
    ms_ev $key <B3-Motion> -x [expr {($pa + $pb) / 2}] -y [expr {($ya + $yb) / 2}] -state 1024
    ms_ev $key <B3-Motion> -x $pb -y $yb -state 1024
    ms_ev $key <ButtonRelease-3> -x $pb -y $yb -state 1024
    ms_ctx $key
    return ok
}
## the Waveforms window made wider and taller, as a hand drags its corner: the
## viewer rebuilds every strip into its new band (wviewer::configure_apply).
## Answers 1 when the plot really changed size (polled, with a bound)
proc r_resize {key} {
    set drw [ms_drw $key]
    set top [winfo toplevel $drw]
    update
    set w0 [winfo width $drw]
    set h0 [winfo height $drw]
    wm geometry $top [expr {[winfo width $top] + 60}]x[expr {[winfo height $top] + 40}]
    for {set i 0} {$i < 200} {incr i} {
        update
        if {[winfo width $drw] != $w0 || [winfo height $drw] != $h0} { break }
        after 20
    }
    update
    ms_ctx $key
    return [expr {[winfo width $drw] != $w0 || [winfo height $drw] != $h0 ? 1 : 0}]
}
## a middle-button drag in strip gi, `dx` pixels along, begun at 40% of its
## plot box's width and `dy` pixels under the box's lower edge (below zero:
## inside the plot, the pan; above: under the X axis, the engine's positioning)
proc r_mmb {key gi dx dy} {
    set b {}
    for {set i 0} {$i < 200} {incr i} {
        set b [ms_box $key $gi]
        if {[llength $b] == 4} { break }
        update
        after 20
    }
    if {[llength $b] != 4} { return NOBOX }
    lassign $b x1 y1 x2 y2
    set px [expr {$x1 + int(($x2 - $x1) * 0.4)}]
    set py [expr {$y2 + $dy}]
    ms_ev $key <Motion> -x $px -y $py -state 0
    ms_ev $key <ButtonPress-2> -x $px -y $py -state 0
    ms_ev $key <B2-Motion> -x [expr {$px + $dx / 2}] -y $py -state 512
    ms_ev $key <B2-Motion> -x [expr {$px + $dx}] -y $py -state 512
    ms_ev $key <ButtonRelease-2> -x [expr {$px + $dx}] -y $py -state 512
    ms_ctx $key
    return ok
}
## what the Command window is told while `script` runs (the viewer's sentences)
proc r_said {script} {
    set ::r_lines {}
    rename ::wviewer::echo ::wviewer::echo_2141
    proc ::wviewer::echo {args} { lappend ::r_lines [lindex $args 0] ; return }
    catch {uplevel 1 $script}
    rename ::wviewer::echo {}
    rename ::wviewer::echo_2141 ::wviewer::echo
    return $::r_lines
}

## the unsaved sheet in memory emptied, and not marked changed
proc r_wipe {} {
    catch {xschem select_all}
    catch {xschem delete}
    catch {xschem unselect_all}
    catch {xschem set_modify 0}
}

group R2141-A {
    r_wipe
    xschem set rectcolor 2
    xschem rect 0 0 800 400 -1 {flags=graph logx=1} 0
    xschem rect 0 1000 800 1400 -1 {flags=graph} 0
    xschem rect 0 2000 800 2400 -1 {flags=graph} 0
    xschem unselect_all
    check "R2141-A fixture: three graphs of one sheet in memory, the first on a logarithmic X" \
        [list [pcall xschem get graph_rects] [pcall xschem getprop rect 2 0 logx] [pcall xschem getprop rect 2 1 logx]] {3 1 {}}
    set r [pcall xschem graph_axis_zoom 0 x -9 -8]
    check "R2141-A a window given to the LOGARITHMIC graph as its powers -9 .. -8 (1 ns to 10 ns): the linear graphs that share its X read 1e-09 .. 1e-08, the same span (they read -9 .. -8)" \
        [list $r [r_rect 0] [r_agree [list [r_span [r_rect 1] 0] [r_span [r_rect 2] 0]] {1e-9 1e-8}]] {1 {-9 -8} {1 1}}
    set r [pcall xschem graph_axis_zoom 1 x 2e-9 5e-9]
    check "R2141-A THE MIRROR, a window given to a LINEAR graph, 2 ns to 5 ns: the logarithmic graph reads its powers (about -8.7 .. -8.3), the other linear graph the numbers" \
        [list $r [r_rect 1] [r_same [r_span [r_rect 0] 1] {2e-9 5e-9}] [r_rect 2]] {1 {2e-09 5e-09} 1 {2e-09 5e-09}}
    set before [r_rect 0]
    set r [pcall xschem graph_axis_zoom 2 x -1e-9 4e-9]
    check "R2141-A A LOWER END BELOW ZERO given to a linear graph: no logarithm of it, so the logarithmic graph KEEPS its window; the linear graphs take the window" \
        [list $r [expr {[r_rect 0] eq $before}] [r_rect 1] [r_rect 2]] {1 1 {-1e-09 4e-09} {-1e-09 4e-09}}
    set r [pcall xschem graph_axis_zoom 2 x 0 4e-9]
    check "R2141-A ...and a lower end that IS zero: the same" \
        [list $r [expr {[r_rect 0] eq $before}] [r_rect 1]] {1 1 {0 4e-09}}
    set r [pcall xschem graph_axis_zoom 1 x 1e-9 inf]
    set got [list $r [expr {[r_rect 0] eq $before}]]
    pcall xschem graph_axis_zoom 2 x 0 4e-9
    set r [pcall xschem graph_axis_zoom 0 x -9 inf]
    check "R2141-A AN END THAT IS NOT A FINITE NUMBER (`inf` typed) is handed to no graph of the other scale, in either direction: given to a linear graph, the logarithmic graph keeps its window (it read -9 .. inf: the logarithm of an infinite end is infinite too); given to the logarithmic graph, the linear graphs keep theirs" \
        [list $got $r [r_rect 1] [r_rect 2]] {{1 1} 1 {0 4e-09} {0 4e-09}}
    set r [pcall xschem graph_axis_zoom 0 x 400 401]
    check "R2141-A powers no number holds (ten to the 400th) given to the logarithmic graph: the linear graphs keep their window" \
        [list $r [r_rect 0] [r_rect 1] [r_rect 2]] {1 {400 401} {0 4e-09} {0 4e-09}}
    xschem setprop -fast rect 2 2 logx 1
    set r [pcall xschem graph_axis_zoom 0 x -6 -3]
    check "R2141-A two graphs of ONE scale are handed the numbers as they are, as before (both logarithmic: -6 .. -3), the linear one the values" \
        [list $r [r_rect 0] [r_rect 2] [r_same [r_span [r_rect 1] 0] {1e-6 1e-3}]] {1 {-6 -3} {-6 -3} 1}
    r_wipe
    ## THE JOIN OF THE ELEVENTH ROUND (J_VIEW): waves_callback() is where a
    ## noise strip's zoom (issue 2146) meets this issue. In the merged source
    ## no arm of that function writes an X window by itself: every write goes
    ## through waves_put_x(), which asks graph_x_hand() for the other scale.
    set cb [file join [file dirname [file dirname [file normalize [file dirname [info script]]]]] src callback.c]
    set ctext {}
    catch {set fh [open $cb r] ; set ctext [read $fh] ; close $fh}
    set at [string first "\nstatic int waves_callback(" $ctext]
    set body {}
    if {$at >= 0 && [regexp {(?s)^(.*?\n\})\n} [string range $ctext [expr {$at + 1}] end] -> m]} { set body $m }
    set put {}
    set pa [string first "\nstatic int waves_put_x(" $ctext]
    if {$pa >= 0 && [regexp {(?s)^(.*?\n\})\n} [string range $ctext [expr {$pa + 1}] end] -> m]} { set put $m }
    check "R2141-A (the join, the merged source) waves_callback() was found in src/callback.c; NO statement of it writes the token x1 or x2 of a graph by itself; it calls waves_put_x(), which is defined once and asks graph_x_hand() with the two graphs' own scales (graph_rect_logx()) before it writes" \
        [list [expr {[string length $body] > 1000}] [regexp -all {subst_token\([^;]*"x[12]"} $body] [expr {[regexp -all {waves_put_x\(} $body] > 0}] \
              [regexp -all -line {^static int waves_put_x\(} $ctext] [regexp {graph_x_hand\(graph_rect_logx\(xctx->graph_master\), graph_rect_logx\(i\), &x1, &x2\)} $put]] {1 0 1 1 1}
}

## --- a graph embedded in a sheet: the engine's own keys and wheel -----------
## a pixel inside the plot box of graph gi of the sheet in the window in front
## (asked of the engine, from the middle of the graph's rect outwards)
proc r_sheet_pix {gi wx1 wy1 wx2 wy2} {
    set z [xschem get zoom]
    set xo [xschem get xorigin]
    set yo [xschem get yorigin]
    foreach fy {0.5 0.4 0.6 0.3 0.7} {
        foreach fx {0.5 0.4 0.6 0.3 0.7} {
            set px [expr {int(($wx1 + ($wx2 - $wx1) * $fx + $xo) / $z)}]
            set py [expr {int(($wy1 + ($wy2 - $wy1) * $fy + $yo) / $z)}]
            if {[xschem get graph_plotbox_at $gi $px $py]} { return [list $px $py] }
        }
    }
    return {}
}
## the sheet's own window in view, as a hand has it (a suite starts with it
## wherever the launcher left it), and everything on the sheet fitted in
proc r_sheet_view {} {
    catch {wm deiconify .}
    catch {raise .}
    for {set i 0} {$i < 100} {incr i} {
        catch {update}
        if {[winfo exists .drw] && [winfo ismapped .drw]} { break }
        after 20
    }
    catch {xschem zoom_full}
    catch {update}
}
## one event of the engine on the sheet's canvas, the pointer moved there first
proc r_sheet_ev {pix type detail state} {
    lassign $pix px py
    xschem callback .drw 6 $px $py 0 0 0 0
    if {$type == 2} {
        xschem callback .drw 2 $px $py $detail 0 0 $state
    } else {
        xschem callback .drw 4 $px $py 0 $detail 0 $state
    }
    update
}
if {$GUI} {
    group R2141-B {
        catch {xschem new_schematic switch .drw}
        r_wipe
        xschem set rectcolor 2
        xschem rect 0 0 800 400 -1 {flags=graph logx=1 x1=-9 x2=-8} 0
        xschem rect 0 1000 800 1400 -1 {flags=graph x1=1e-9 x2=1e-8} 0
        # the engine tells a plot box only of a graph that has data to draw:
        # a result made in memory (no file), one wave on both graphs
        catch {xschem raw clear}
        xschem raw new r2141.raw tran time 0 1e-8 1e-9
        xschem raw add v_a {time 1e8 *}
        xschem setprop rect 2 0 node v_a
        xschem setprop rect 2 1 node v_a
        xschem unselect_all
        r_sheet_view
        set pix [r_sheet_pix 0 0 0 800 400]
        check "R2141-B fixture (a SHEET, not the Waveforms window): two graphs embedded in a sheet in memory, the first on a logarithmic X at 1 ns .. 10 ns, the second linear on the same span; a pixel inside the first one's plot" \
            [list [llength $pix] [r_rect 0] [r_same [r_span [r_rect 1] 0] {1e-9 1e-8}]] {2 {-9 -8} 1}
        foreach {name type detail state} {
            {the Right key (a pan)} 2 65363 0
            {the Left key (a pan back)} 2 65361 0
            {the Down key (a zoom out)} 2 65364 0
            {the Up key (a zoom in)} 2 65362 0
            {a wheel notch (a pan)} 4 5 0
            {a wheel notch the other way} 4 4 0
            {Shift and a wheel notch (a zoom)} 4 5 1
            {Shift and a wheel notch the other way} 4 4 1
        } {
            set was [r_rect 0]
            r_sheet_ev $pix $type $detail $state
            check "R2141-B ON A SHEET, $name with the pointer in the LOGARITHMIC graph: its window moves, and the linear graph that shares its X shows the same span (it was handed the powers)" \
                [list [expr {[r_rect 0] ne $was}] [r_same [r_span [r_rect 1] 0] [r_span [r_rect 0] 1]]] {1 1}
        }
        # the same eight gestures the other way round: the pointer in the LINEAR
        # graph, on a window well above zero (5 ns .. 10 ns), so that no step of
        # them reaches zero and the logarithmic graph always has a place
        set pix1 [r_sheet_pix 1 0 1000 800 1400]
        xschem setprop -fast rect 2 1 x1 5e-9
        xschem setprop -fast rect 2 1 x2 1e-8
        xschem redraw
        update
        check "R2141-B fixture for the way back: a pixel inside the LINEAR graph's plot, that graph on 5 ns .. 10 ns" \
            [list [llength $pix1] [r_same [r_span [r_rect 1] 0] {5e-9 1e-8}]] {2 1}
        foreach {name type detail state} {
            {the Right key} 2 65363 0
            {the Left key} 2 65361 0
            {the Down key} 2 65364 0
            {the Up key} 2 65362 0
            {a wheel notch} 4 5 0
            {a wheel notch the other way} 4 4 0
            {Shift and a wheel notch} 4 5 1
            {Shift and a wheel notch the other way} 4 4 1
        } {
            set was [r_rect 1]
            r_sheet_ev $pix1 $type $detail $state
            check "R2141-B ON A SHEET, $name with the pointer in the LINEAR graph: its window moves, stays above zero, and the logarithmic graph shows the same span, in its powers (it was handed the seconds)" \
                [list [expr {[r_rect 1] ne $was}] [expr {[lindex [r_rect 1] 0] > 0}] [r_same [r_span [r_rect 0] 1] [r_span [r_rect 1] 0]] [expr {[lindex [r_rect 0] 0] < 0}]] {1 1 1 1}
        }
        catch {xschem raw clear}
        r_wipe
    }
} else {
    puts "skip: R2141-B needs a display (the engine takes no graph gesture without one)"
}

if {$GUI} {
    group R2141-1 {
        set key [ms_three r1]
        check "R2141-1 fixture: a transient of 10 ns on three strips, the third on Log X (the axis menu); Shared X off" \
            [list [ms_cur $key] [ms_logs $key] [ms_x $key 0] [ms_x $key 1]] {tran {0 0 1} {0 1e-08} {0 1e-08}}
        set d0 [pcall wviewer::history_depth $key]
        set said [r_said {set b [r_box $key 2 0.35 0.7]}]
        set sp [r_spans $key]
        check "R2141-1 THE CARD: a right-button box inside the LOGARITHMIC strip: the two linear strips beside it show the SAME SPAN of time, inside the run's 0 .. 10 ns (they read the box's powers of ten, seconds below zero, and were empty)" \
            [list $b [r_agree $sp [lindex $sp 2]] [r_inside [lindex $sp 0] 0 1e-8] [r_inside [lindex $sp 1] 0 1e-8]] {ok {1 1 1} 1 1}
        check "R2141-1 ...the logarithmic strip itself reads the box (its powers, below zero), the zoom is ONE undo step and nothing is said" \
            [list [expr {[lindex [r_raw $key 2] 0] < 0 && [lindex [r_raw $key 2] 1] < 0}] \
                  [expr {[lindex [pcall wviewer::history_depth $key] 0] - [lindex $d0 0]}] $said] {1 1 {}}
        check "R2141-1 no background error" $::ms_bg {}
        ms_done $key
    }
    group R2141-2 {
        set key [ms_three r2]
        set b [r_box $key 0 0.3 0.6]
        set sp [r_spans $key]
        check "R2141-2 THE MIRROR: a box inside the first, LINEAR strip (from about 3 ns to 6 ns): the logarithmic strip shows the same span (it read 3e-09 .. 6e-09 as powers: one to one and a bit seconds, empty), and so does the other linear strip" \
            [list $b [r_agree $sp [lindex $sp 0]] [r_inside [lindex $sp 0] 2e-9 7e-9]] {ok {1 1 1} 1}
        check "R2141-2 ...the logarithmic strip's own numbers are powers below zero" \
            [expr {[lindex [r_raw $key 2] 0] < -8 && [lindex [r_raw $key 2] 1] < -8}] 1
        check "R2141-2 no background error" $::ms_bg {}
        ms_done $key
    }
    group R2141-3 {
        set key [ms_three r3]
        ms_shared $key 1
        set b [r_box $key 2 0.35 0.7]
        set sp [r_spans $key]
        check "R2141-3 Graph > Shared X Axis ON, a box inside the logarithmic strip: every strip shows the same span" \
            [list $b [r_agree $sp [lindex $sp 2]] [r_inside [lindex $sp 0] 0 1e-8]] {ok {1 1 1} 1}
        set rs [r_resize $key]
        check "R2141-3 ...and still after the window is dragged larger (every strip is rebuilt)" \
            [list $rs [r_agree [r_spans $key] [lindex $sp 2]]] {1 {1 1 1}}
        set b [r_box $key 1 0.3 0.6]
        set sp2 [r_spans $key]
        set rs [r_resize $key]
        check "R2141-3 ...then a box inside a LINEAR strip, Shared X still on: every strip shows that span, the logarithmic one too, and still after the window is dragged larger" \
            [list $b [r_agree $sp2 [lindex $sp2 1]] [expr {![r_same [lindex $sp2 1] [lindex $sp 1]]}] \
                  $rs [r_agree [r_spans $key] [lindex $sp2 1]]] {ok {1 1 1} 1 1 {1 1 1}}
        check "R2141-3 no background error" $::ms_bg {}
        ms_done $key
    }
    group R2141-4 {
        set key [ms_three r4]
        set raw0 [list [r_raw $key 0] [r_raw $key 1] [r_raw $key 2]]
        set d0 [pcall wviewer::history_depth $key]
        r_box $key 2 0.35 0.7
        set raw1 [list [r_raw $key 0] [r_raw $key 1] [r_raw $key 2]]
        set k [ms_keyu $key]
        check "R2141-4 one `u` after the box puts EVERY strip back on the window it showed" \
            [list $k [expr {$raw1 ne $raw0}] [expr {[list [r_raw $key 0] [r_raw $key 1] [r_raw $key 2]] eq $raw0}] [pcall wviewer::history_depth $key]] \
            [list ok 1 1 [list [lindex $d0 0] 1]]
        set k [ms_keyU $key]
        check "R2141-4 ...and `U` gives the zoom again, each strip in its own scale" \
            [list $k [expr {[list [r_raw $key 0] [r_raw $key 1] [r_raw $key 2]] eq $raw1}]] {ok 1}
        check "R2141-4 no background error" $::ms_bg {}
        ms_done $key
    }
    group R2141-5 {
        ## TURNED BY ISSUE 2274 (the engine's box asks the wheel's question):
        ## the window is typed on BOTH linear strips, so that the second is on
        ## the first strip's span before the box (a strip on another span is
        ## not handed a box any more), and the logarithmic strip, which was
        ## left on its window, now begins at the run's lowest time and ends
        ## where the box ends, as at a wheel notch (wviewer::x_handed)
        set key [ms_three r5]
        set t [list [ms_axes $key 0 {x1 -2e-9 x2 8e-9}] [ms_axes $key 1 {x1 -2e-9 x2 8e-9}]]
        set t2 [ms_axes $key 2 {x1 0.25e-9 x2 8e-9}]
        pcall wviewer::clear_history $key
        set logw [r_span [r_raw $key 2] 1]
        set lin1 [r_raw $key 1]
        check "R2141-5 fixture: X -2n .. 8n typed on the two linear strips and 0.25n .. 8n (the run's lowest time to the same end) on the logarithmic one, Shared X off" \
            [list $t $t2 [ms_x $key 0] [r_same $logw {0.25e-9 8e-9}]] {{ok ok} ok {-2e-09 8e-09} 1}
        set said [r_said {set b [r_box $key 0 0.05 0.6]}]
        set sp [r_spans $key]
        check "R2141-5 a box on the first strip that begins BELOW ZERO: the other linear strip takes it; the logarithmic strip has no place for a time of zero or less, so it begins at the run's lowest time and ENDS WHERE THE BOX ENDS (issue 2274; it kept its window), and nothing is said" \
            [list $b [expr {[lindex $sp 0 0] < 0}] [r_same [lindex $sp 1] [lindex $sp 0]] \
                  [expr {abs([lindex $sp 2 0] - 0.25e-9) < 1e-14}] [expr {abs([lindex $sp 2 1] - [lindex $sp 0 1]) < 1e-5 * [lindex $sp 0 1]}] $said] {ok 1 1 1 1 {}}
        set k [ms_keyu $key]
        check "R2141-5 ...and `u` puts the three strips back" \
            [list $k [ms_x $key 0] [expr {[r_raw $key 1] eq $lin1}] [r_same [r_span [r_raw $key 2] 1] $logw]] {ok {-2e-09 8e-09} 1 1}
        check "R2141-5 no background error" $::ms_bg {}
        ms_done $key
    }
    group R2141-6 {
        set key [ms_three r6]
        ms_ctx $key
        set r [pcall xschem graph_axis_zoom 2 x -9 -8.5]
        ms_ctx $key
        set sp [r_spans $key]
        check "R2141-6 the apply of the drag over the X numbers (`xschem graph_axis_zoom`), given the logarithmic strip's powers -9 .. -8.5: the linear strips show 1 ns to about 3.16 ns" \
            [list $r [r_raw $key 2] [r_agree $sp {1e-9 3.1622777e-9}]] {1 {-9 -8.5} {1 1 1}}
        ms_done $key
    }
    group R2141-7 {
        set key [ms_base r7 tran]
        ms_axis $key 0 {Log X}
        ms_shared $key 1
        check "R2141-7 fixture: the user's own Log X strip FIRST, Shared X on (the state of issue 2082)" \
            [list [ms_logs $key] [lindex [ms_by $key] 0]] {{1 0 0} user}
        set b [r_box $key 1 0.3 0.6]
        set sp [r_spans $key]
        check "R2141-7 a box inside a plain linear strip: every strip shows that span, the user's logarithmic strip in its powers" \
            [list $b [r_agree $sp [lindex $sp 1]] [expr {[lindex [r_raw $key 0] 0] < -8}]] {ok {1 1 1} 1}
        set rs [r_resize $key]
        check "R2141-7 ...and still after the window is dragged larger: the rule of issue 2082 (that first strip hands its window to no plain strip) finds each strip on the span already" \
            [list $rs [r_agree [r_spans $key] [lindex $sp 1]]] {1 {1 1 1}}
        check "R2141-7 no background error" $::ms_bg {}
        ms_done $key
    }
    group R2141-8 {
        set key [ms_three r8]
        set was [r_raw $key 2]
        set d0 [pcall wviewer::history_depth $key]
        set b [r_mmb $key 2 60 -30]
        set sp [r_spans $key]
        check "R2141-8 THE PAN, a middle-button drag inside the LOGARITHMIC strip: its window moves and the linear strips show the same span (they were handed the powers); a pan is no undo step, as before" \
            [list $b [expr {[r_raw $key 2] ne $was}] [r_agree $sp [lindex $sp 2]] [pcall wviewer::history_depth $key]] [list ok 1 {1 1 1} $d0]
        set was0 [r_raw $key 0]
        set b [r_mmb $key 0 -80 -30]
        set sp [r_spans $key]
        check "R2141-8 ...and a pan inside a LINEAR strip, towards later times: the logarithmic strip shows the same span" \
            [list $b [expr {[r_raw $key 0] ne $was0}] [expr {[lindex $sp 0 0] > 0}] [r_agree $sp [lindex $sp 0]]] {ok 1 1 {1 1 1}}
        check "R2141-8 no background error" $::ms_bg {}
        ms_done $key
    }
    group R2141-9 {
        set key [ms_three r9]
        r_box $key 2 0.35 0.7
        set sp0 [r_spans $key]
        set was [r_raw $key 0]
        set b [r_mmb $key 0 60 8]
        set sp [r_spans $key]
        set real {}
        foreach w $sp { lappend real [expr {[r_inside $w 1e-13 1.0001e-8] && [lindex $w 1] - [lindex $w 0] > 1e-11}] }
        check "R2141-9 fixture: after a box inside the logarithmic strip every strip is on one REAL span of the run (above zero, wider than 10 ps)" \
            [list [r_agree $sp0 [lindex $sp0 2]] [expr {[lindex $sp0 2 1] - [lindex $sp0 2 0] > 1e-11}]] {{1 1 1} 1}
        check "R2141-9 a middle-button drag UNDER THE X AXIS of the first, linear strip (the engine moves the window by the pointer): that strip moves, the logarithmic strip shows the same span in its powers, and the span each strip shows is a real one inside the run (a viewer whose strips all read one EMPTY span fails here)" \
            [list $b [expr {[r_raw $key 0] ne $was}] [r_agree $sp [lindex $sp 0]] $real [expr {[lindex [r_raw $key 2] 0] < -8}]] {ok 1 {1 1 1} {1 1 1} 1}
        check "R2141-9 no background error" $::ms_bg {}
        ms_done $key
    }
    group R2141-10 {
        set key [ms_three r10]
        r_box $key 0 0.2 0.6
        set sp0 [r_spans $key]
        lassign [ms_box $key 0] bx1 by1 bx2 by2
        set said [r_said {set b [r_mmb $key 0 [expr {int(($bx2 - $bx1) * 0.8)}] -30]}]
        set sp [r_spans $key]
        set lw [r_raw $key 2]
        check "R2141-10 fixture: a box inside the first, linear strip (about 2 ns to 6 ns); every strip on that span" \
            [list [r_agree $sp0 [lindex $sp0 0]] [r_inside [lindex $sp0 0] 1e-9 7e-9]] {{1 1 1} 1}
        ## TURNED BY ISSUE 2274: the logarithmic strip stood on the window of
        ## the last motion it had a place for; it now begins at the run's
        ## lowest time and ends where the linear strips end
        check "R2141-10 A PAN ACROSS TIME ZERO (a middle-button drag on that strip, far towards earlier times): the linear strips go below zero together; the logarithmic strip has no place for a time of zero or less: two finite powers (no nan, no inf), a real span above zero that begins at the run's lowest time and ENDS WHERE THE LINEAR STRIPS END (issue 2274; it stood on a window it had before), and nothing is said" \
            [list $b [expr {[lindex $sp 0 0] < 0}] [r_same [lindex $sp 1] [lindex $sp 0]] \
                  [expr {[llength $lw] == 2 && ![regexp -nocase {nan|inf} $lw]}] \
                  [r_inside [lindex $sp 2] 1e-13 [expr {[lindex $sp0 2 1] * 1.00001}]] \
                  [expr {[lindex $sp 2 1] - [lindex $sp 2 0] > 1e-11}] \
                  [expr {abs([lindex $sp 2 0] - 0.25e-9) < 1e-14}] [expr {abs([lindex $sp 2 1] - [lindex $sp 0 1]) < 1e-5 * [lindex $sp 0 1]}] $said] {ok 1 1 1 1 1 1 1 {}}
        check "R2141-10 no background error" $::ms_bg {}
        ms_done $key
    }
    group R2141-11 {
        set key [ms_base r11 ac]
        set l0 [ms_logs $key]
        ms_axis $key 0 {Linear X}
        update
        ms_shared $key 1
        check "R2141-11 fixture, THE MIRROR STATE: an AC result on three strips (Log X by the analysis), the FIRST put on Linear X by the user (its axis menu), Shared X on" \
            [list $l0 [ms_logs $key] [lindex [ms_by $key] 0]] {{1 1 1} {0 1 1} user}
        set got {}
        foreach {gi fa fb dx dy} {0 0.35 0.7 0 0   2 0.3 0.6 0 0   0 0 0 60 -30   2 0 0 -60 -30   0 0 0 40 8   2 0 0 40 8} {
            if {$dx == 0} { set b [r_box $key $gi $fa $fb] } else { set b [r_mmb $key $gi $dx $dy] }
            set sp [r_spans $key]
            set real 1
            foreach w $sp { if {!([r_inside $w 0.5 2e6] && [lindex $w 1] - [lindex $w 0] > 1e-3)} { set real 0 } }
            lappend got [list $b [r_agree $sp [lindex $sp $gi]] $real]
        }
        check "R2141-11 the engine's gestures on it, each on the user's linear strip and on a plain logarithmic one (a right-button box, a middle-button pan in the plot, a middle-button drag under the X axis): after each, every strip shows the same real span of frequency" \
            $got {{ok {1 1 1} 1} {ok {1 1 1} 1} {ok {1 1 1} 1} {ok {1 1 1} 1} {ok {1 1 1} 1} {ok {1 1 1} 1}}
        check "R2141-11 no background error" $::ms_bg {}
        ms_done $key
    }
    ## THE JOIN WITH ISSUE 2146 (the eleventh round's join J_VIEW): since that
    ## issue a read that asks for noise is given the spectra, and a strip of a
    ## noise result is on a logarithmic X by the analysis (issue 2024). The
    ## hand-over between strips of two scales on THAT result: the strip of a
    ## spectrum beside a strip the user put on Linear X.
    group R2141-N {
        set key [ms_session rn tbms]
        file copy -force [file join [file dirname [file normalize [info script]]] data noise_stock_ngspice_2146.raw] $::ms_raw
        pcall wviewer::open $key
        ms_ready $key
        pcall wviewer::attach_raw $key $::ms_raw noise
        set e0 [pcall wviewer::add_trace $key 0 onoise_spectrum]
        pcall wviewer::add_graph $key
        set e1 [pcall wviewer::add_trace $key 1 inoise_spectrum]
        update
        set l0 [ms_logs $key]
        ms_axis $key 1 {Linear X}
        update
        pcall wviewer::clear_history $key
        check "R2141-N fixture: a NOISE result (stock ngspice, the spectra of issue 2146) on two strips, each a spectrum on the analysis' logarithmic X; the second put on Linear X by the user (its axis menu)" \
            [list [ms_cur $key] $e0 $e1 $l0 [ms_logs $key] [lindex [ms_by $key] 1]] {noise {} {} {1 1} {1 0} user}
        set full [r_spans $key]
        set d0 [pcall wviewer::history_depth $key]
        ## the keyboard's watch of issue 2121 goes on for this window, as it
        ## does after a run's plot brought it forward (the join with item G:
        ## the right button's press is seen by the watch through
        ## wviewer::btn3_filter, where issue 2142 notes the strip worked on)
        set vtop [winfo toplevel [ms_drw $key]]
        catch {unset ::ase::ui::kbdclick($vtop)}
        pcall ase::ui::kbd_back .drw {} 0 0 [list $vtop]
        set said [r_said {set b [r_box $key 0 0.35 0.7]}]
        set sp [r_spans $key]
        set noted [expr {[info exists ::ase::ui::kbdclick($vtop)] && $::ase::ui::kbdclick($vtop) >= $::ase::ui::kbdsince}]
        check "R2141-N (the join with issues 2121 and 2142) THE RIGHT BUTTON'S PRESS OF THAT BOX, made while the keyboard's watch of a run's plot goes on for the Waveforms window, is noted by the watch as a click in that window (so the window the hand went to keeps the keyboard), and the strip pressed is the strip worked on last (where Graph > `Axes...` opens)" \
            [list $noted [pcall wviewer::worked_strip $key] [lsearch -exact [trace info execution ::wviewer::btn3_filter] {enter ::ase::ui::kbd_click_seen}]] {1 0 0}
        for {set i 0} {$i < 120 && $::ase::ui::kbdback} {incr i} { update ; after 25 }
        check "R2141-N A RIGHT-BUTTON BOX INSIDE THE NOISE STRIP (logarithmic X): the linear strip beside it shows the SAME SPAN of frequency, a real one inside the sweep (it would read the box's powers of ten as hertz); one undo step, nothing said" \
            [list $b [r_agree $sp [lindex $sp 0]] [r_inside [lindex $sp 1] 0.5 2e6] [expr {![r_same [lindex $sp 0] [lindex $full 0]]}] \
                  [expr {[lindex [pcall wviewer::history_depth $key] 0] - [lindex $d0 0]}] $said] {ok {1 1} 1 1 1 {}}
        set was [r_raw $key 0]
        set b [r_mmb $key 0 60 -30]
        set sp [r_spans $key]
        check "R2141-N ...A PAN on the noise strip (a middle-button drag in its plot): it moves, and the linear strip shows the same span" \
            [list $b [expr {[r_raw $key 0] ne $was}] [r_agree $sp [lindex $sp 0]] [r_inside [lindex $sp 1] 0.5 2e6]] {ok 1 {1 1} 1}
        set b [r_box $key 1 0.3 0.6]
        set sp [r_spans $key]
        check "R2141-N ...THE MIRROR: a box inside the LINEAR strip: the noise strip shows the same span in its powers of ten, and its own numbers are powers (not hertz)" \
            [list $b [r_agree $sp [lindex $sp 1]] [r_inside [lindex $sp 0] 0.5 2e6] [expr {[lindex [r_raw $key 0] 1] < 7}]] {ok {1 1} 1 1}
        set was [r_raw $key 1]
        set b [r_mmb $key 1 -40 -30]
        set sp [r_spans $key]
        check "R2141-N ...and a pan on the linear strip, towards higher frequencies: the noise strip shows the same span" \
            [list $b [expr {[r_raw $key 1] ne $was}] [expr {[lindex $sp 1 0] > 0}] [r_agree $sp [lindex $sp 1]]] {ok 1 1 {1 1}}
        set got {}
        foreach gi {0 1} {
            set was [r_raw $key $gi]
            set b [r_mmb $key $gi 40 8]
            set sp [r_spans $key]
            lappend got [list $b [expr {[r_raw $key $gi] ne $was}] [r_agree $sp [lindex $sp $gi]] [r_inside [lindex $sp 0] 0.5 2e6]]
        }
        check "R2141-N ...a middle-button drag UNDER THE X AXIS (the engine moves the window by the pointer), under the noise strip and then under the linear one: the strip moves and the other shows the same real span of frequency" \
            $got {{ok 1 {1 1} 1} {ok 1 {1 1} 1}}
        set k1 [ms_keyu $key]
        set k2 [ms_keyu $key]
        check "R2141-N ...`u` twice (the two boxes; a pan is no step) puts both strips back on the whole sweep, each in its own scale" \
            [list $k1 $k2 [r_agree [r_spans $key] [lindex $full 0]] [ms_logs $key]] {ok ok {1 1} {1 0}}
        check "R2141-N no background error" $::ms_bg {}
        ms_done $key
    }
} else {
    puts "skip: R2141-1 to R2141-11 and R2141-N need a display (the real viewer, a right-button drag)"
}

set logf [pcall xschem get actionlog_filename]
if {!$GUI} {
    puts "skip: R2141-L rows need a display (the real viewer, a right-button drag)"
} elseif {$logf eq {} || [string match ERR:* $logf]} {
    puts "skip: R2141-L rows -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
} else {
    proc logsize {} { return [file size $::logf] }
    # the live lines the log gained (the `#` lines are reports and comments, some by a timer)
    proc loggained {n} {
        set fd [open $::logf r] ; seek $fd $n ; set t [read $fd] ; close $fd
        set o {}
        foreach l [split $t \n] { if {[string trim $l] ne {} && ![string match {#*} $l]} { lappend o $l } }
        return $o
    }
    proc replay_lines {lines} {
        set lf [file join $::scratch replay_2141.log]
        set f [open $lf w] ; puts $f [join $lines \n] ; close $f
        set r [pcall replay_action_log $lf]
        update
        file delete -force $lf
        return $r
    }
    group R2141-L {
        set key [ms_three la]
        set n0 [logsize]
        r_box $key 2 0.35 0.7
        update
        set sess [list [r_raw $key 0] [r_raw $key 1] [r_raw $key 2] [pcall wviewer::history_depth $key]]
        set lines [loggained $n0]
        ms_done $key
        set z [lsearch -all -inline -glob $lines {wviewer::zoom_to *}]
        set w [lindex $z 0 2]
        check "R2141-L1 the box on the logarithmic strip is ONE line of the session log, and it names every strip's X in that strip's own scale: plain seconds above zero for the linear strips, the marked powers for the logarithmic one" \
            [list [llength $z] [expr {[catch {dict get $w 0 x1} a] ? $a : ($a > 0)}] [expr {[catch {dict get $w 1 x1} a] ? $a : ($a > 0)}] \
                  [expr {[catch {dict get $w 2 x1} a] ? $a : [string match {10^-*} $a]}]] {1 1 1 1}
        set key [ms_three la]
        set r [replay_lines $lines]
        check "R2141-L2 those lines given again (Tools > `Replay action log...`) on a viewer built the same way end on the session's windows, strip for strip, with its undo step" \
            [list [string match ERR:* $r] [expr {[list [r_raw $key 0] [r_raw $key 1] [r_raw $key 2] [pcall wviewer::history_depth $key]] eq $sess}]] {0 1}
        ms_done $key
        # a line written before this issue names the linear strips' windows as the powers: it is read as it was
        set key [ms_three la]
        set old [list [list wviewer::zoom_to $key {0 {x1 -9.5 x2 -9} 1 {x1 -9.5 x2 -9} 2 {x1 10^-9.5 x2 10^-9}}]]
        set r [replay_lines $old]
        check "R2141-L3 a line of a log written BEFORE this issue (the linear strips named with the powers) is read as it was written: it ends on the windows that session ended on" \
            [list [string match ERR:* $r] [r_raw $key 0] [r_raw $key 1] [r_raw $key 2]] {0 {-9.5 -9} {-9.5 -9} {-9.5 -9}}
        ms_done $key
    }
}
check "R2141-E no error in the background" $::ms_bg {}
ms_end
