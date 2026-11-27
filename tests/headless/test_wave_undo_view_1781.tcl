# tests/headless/test_wave_undo_view_1781.tcl -- after `u` or `U` in the
# Waveform Viewer a strip whose axis was automatic is still automatic, and an
# axis the user moved comes back as moved (issue 1781).
#
# The user's ruling on issue 1780 (2026-11-27): after `u` or `U` a strip whose
# Y was automatic is still automatic, so the next Alt-Shift-P or Ctrl-R fits
# it; a Y the user moved still comes back as moved.
#
# Issue    doc/claude/issues/1781-*.md
# Code     src/wave_viewer.tcl wviewer::history_step, state_apply, step_view,
#          step_keep
# Fixture  a transient raw written here (ry_oiv): v(out) rises amp..2*amp,
#          v(in) falls amp..amp/2 and v(vb) stands at amp, over 10 ns unless
#          said. A "run" is the file written again with another amp and a later
#          time, so the Y window a strip is fitted to says which run it shows:
#          OUT is 1..2 on run 1 and 3..6 on run 3.
#
# Every display row reads the X and Y windows of the strips (the rect's own
# x1 x2 y1 y2, which are what the axes are drawn from) after real key presses
# on the viewer canvas. The strip count after each `u` and `U` rides in the
# row, so a key that never reached the viewer is a red and not a twin of the
# case with no undo.
#
# Bands (both arms)
#   RP1  what a step of the history holds of the view (wviewer::step_view)
#   RP2  the rebuild's keep for a step that holds its own view
#        (wviewer::step_keep)
#   RP3  a contract this change leans on, green before it too: the steps
#        pinned as the model keep what a step holds after its strips
#        (wviewer::hist_pin_stack)
# Bands (display arm only)
#   RY0  the control, no undo: run 3 and Ctrl-R fit Y
#   RY1  the ruling's sequence: run 2, a Direct Plot that keeps, u, U, run 3,
#        Ctrl-R
#   RY2  a new strip, u, U, run 3, Alt-Shift-P, beside the same with no u U
#   RY3  a new strip, u, U, u, run 3, Ctrl-R
#   RY4  X: a new strip, u, U, a longer sweep, Ctrl-R, beside the same with no
#        u U
#   RY5  a Y zoomed on the strip (the engine's axis zoom) comes back as zoomed
#        and stays at Ctrl-R, and the strip nobody moved is fitted
#   RY6  the same for a Y range set through Graph > Axes (the model's)
#   RY7  X zoomed alone: u and U leave both windows, and Ctrl-R fits Y over
#        the zoomed X, beside the same with no u U
#   RY8  a strip that u takes out and U brings back, its Y zoomed before u,
#        comes back zoomed
#   RY9  a zoom made between u and U: U shows the strip as it was at u, and
#        the u after it brings the zoom back
#   RY10 Shared X: the X range each strip stores is still its own after u
#        and U, so turning Shared X off shows it again
#   RY11 Shared X: the X window each strip SHOWS is still the first strip's
#        after u and after U, where the first strip was zoomed on the strip
#        and the others store a range of their own (the review of the rulings
#        of issue 1780, H5)
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_wave_undo_view_1781
#   tests/headless/run_suites.sh test_wave_undo_view_1781

source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc pcall {args} {
    if {[catch {uplevel 1 $args} r]} { return "ERR:[string map [list \{ ( \} )] $r]" }
    return $r
}
proc group {name script} {
    if {[info exists ::env(ONLY)] && $name ni [split $::env(ONLY) ,]} { return }
    if {[catch {uplevel 1 $script} e]} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        incr ::fail
    }
}

set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch wave_undo_view_1781]
set GUI [expr {[info commands toplevel] ne {} && [info commands winfo] ne {}}]

# =============================================================================
# BOTH ARMS: the two pure procs, and the contract they lean on
# =============================================================================
## what a strip was last fitted to, and its rect's tokens with nothing moved,
## with Y moved, and with X moved
set ry_left {x1 0 x2 1e-8 y1 1 y2 2 ypos1 0 ypos2 2}
set ry_cur0 {x1 0 x2 1e-8 y1 1 y2 2 ypos1 0 ypos2 2 dataset -1}
set ry_cury {x1 0 x2 1e-8 y1 1.2 y2 1.6 ypos1 0 ypos2 2 dataset -1}
set ry_curx {x1 2e-9 x2 5e-9 y1 1 y2 2 ypos1 0 ypos2 2 dataset 4}
proc ry_rec {cur} { return [dict create x {{} {} 0} y {{} {} 0} tr {} left $::ry_left cur $cur] }
## the entry a moved strip gets: both axes as the rect holds them, and `left`
proc ry_own {cur} { return [dict replace [dict remove $cur dataset] left $::ry_left] }

group RP1 {
    set v [list [ry_rec $ry_cur0] [ry_rec $ry_cury] [ry_rec $ry_curx] {odd} [ry_rec {}]]
    set sv [pcall wviewer::step_view $v]
    check "RP1 step_view: a strip nothing moved, a record that is no dict and a rect that answered no numbers give {}; a strip with Y moved, and one with X moved, give both axes as the rect holds them and what they were last fitted to, without the tracked dataset" \
        $sv [list {} [ry_own $ry_cury] [ry_own $ry_curx] {} {}]
    check "RP1 ...the entry of the strip with Y moved, spelled out" [pcall lindex $sv 1] \
        [list x1 0 x2 1e-8 y1 1.2 y2 1.6 ypos1 0 ypos2 2 left $ry_left]
    check "RP1 step_view: one entry per strip of the view, and none for no view (the step then holds nothing beside its model)" \
        [list [llength $sv] [pcall wviewer::step_view {}]] {5 {}}
}

group RP2 {
    ## the keep the view on screen gives: strip 0 carried zoomed onto new
    ## data, strip 1 with its tracked dataset alone
    set k0 [dict create x1 2e-9 x2 5e-9 y1 1 y2 2 ypos1 0 ypos2 2 dataset 3 left $ry_left xnew 1]
    set keep [list $k0 {dataset -1}]
    set e [ry_own $ry_cury]
    check "RP2 step_keep: a step with no view of its own (one a command pushed), one whose view is not one entry per strip, and no strips at all leave the keep as it is" \
        [list [pcall wviewer::step_keep $keep {} 2] [pcall wviewer::step_keep $keep [list $e] 2] \
              [pcall wviewer::step_keep $keep [list {} $e] 3] [pcall wviewer::step_keep $keep {} 0]] \
        [list $keep $keep $keep $keep]
    check "RP2 step_keep: with one entry per strip no axis comes from the screen: a strip the step does not name keeps the tracked dataset alone (its X and Y are then the model's or the fit), and a strip it names shows the step's windows" \
        [pcall wviewer::step_keep $keep [list {} $e] 2] \
        [list {dataset 3} [dict merge {dataset -1} $e]]
    check "RP2 step_keep: a keep that is not one entry per strip (the plain rebuild) gives the step's entries alone" \
        [pcall wviewer::step_keep {} [list $e {}] 2] [list $e {}]
    check "RP2 step_keep: an entry that is no dict counts as an empty one" \
        [pcall wviewer::step_keep [list {odd} {dataset -1}] [list {} {odd}] 2] [list {} {dataset -1}]
}

group RP3 {
    ## a step as wviewer::history_step pushes it: strips, target, its own view
    set own [list {} [ry_own $ry_cury]]
    set gs [list [dict create traces [list [dict create expr v(out) name {} vec v(out) color 4]]] \
                 [dict create traces [list [dict create expr v(in) name {} vec v(in) color 5]]]]
    set map [dict create {} {/r/tb_ase.raw@held1 tran}]
    set ps [pcall wviewer::hist_pin_stack [list [list $gs 1 $own]] $map {v(out) v(in)}]
    set step [pcall lindex $ps 0 0]
    check "RP3 contract (green before issue 1781 too): hist_pin_stack pins the traces of a step and hands back its target and its own view as they were" \
        [list [pcall lindex $ps 1] [pcall llength $step] [pcall lindex $step 1] [expr {[pcall lindex $step 2] eq $own}] \
              [lmap G [pcall lindex $step 0] { pcall dict get [pcall lindex [pcall dict get $G traces] 0] rawfile }]] \
        [list 1 3 1 1 {/r/tb_ase.raw@held1 /r/tb_ase.raw@held1}]
}

# =============================================================================
# THE DISPLAY ARM
# =============================================================================
if {$GUI} {
set ::ry_bg {}
interp bgerror {} [list apply {{m o} { lappend ::ry_bg $m }}]

## the results file: a transient of v(out), v(in) and v(vb) over `tend`
proc ry_oiv {path amp {tend 10e-9} {np 41}} {
    set f [open $path w]
    fconfigure $f -translation binary
    puts -nonewline $f "Title: ry fixture\nDate: Thu Nov 26 00:00:00  2026\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: 4\nNo. Points: $np\nVariables:\n\t0\ttime\ttime\n\t1\tv(out)\tvoltage\n\t2\tv(in)\tvoltage\n\t3\tv(vb)\tvoltage\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set u [expr {$i / ($np - 1.0)}]
        puts -nonewline $f [binary format q4 [list [expr {$tend * $u}] [expr {$amp * (1.0 + $u)}] [expr {$amp * (1.0 - 0.5 * $u)}] $amp]]
    }
    close $f
}
## ...written again: another amplitude, a later time. Answers whether the
## file's time moved
proc ry_rerun {amp dt {tend 10e-9}} {
    file stat $::ry_raw a0
    ry_oiv $::ry_raw $amp $tend
    file mtime $::ry_raw [expr {$a0(mtime) + $dt}]
    return [expr {[file mtime $::ry_raw] != $a0(mtime)}]
}
## an ASE-L session whose outputs are OUT and IN, its results file not written yet
proc ry_session {sub} {
    set an {{type op enabled 1} {type dc enabled 0} {type ac enabled 0} {type tran enabled 1 stop 10n step 100p}}
    set outs {{name OUT expr v(out) save 1 plot 1} {name IN expr v(in) save 1 plot 1}}
    set d [file join $::scratch $sub]
    file delete -force $d
    file mkdir $d
    set ::ry_raw [file join $d tb${sub}_ase.raw]
    set sf [file join $d s.state]
    set f [open $sf w]
    puts $f "version 1"
    puts $f "simulator ngspice"
    puts $f "design {lib ry cell tb$sub view schematic}"
    puts $f "rundir [list $d]"
    puts $f "temperature 27"
    puts $f "analyses [list $an]"
    puts $f "outputs [list $outs]"
    close $f
    set key ry/tb$sub/$sub
    catch {ase::session_close $key}
    ase::session_open $key $sf
    return $key
}
proc ry_ready {key} {
    set top [wviewer::window_for $key]
    for {set i 0} {$i < 300} {incr i} {
        update
        if {$top ne {} && [winfo exists $top.drw] && [winfo ismapped $top.drw]} { return 1 }
        after 20
    }
    return 0
}
proc ry_drw {key} {
    if {[catch {wviewer::window_for $key} w]} { return {} }
    return $w.drw
}
proc ry_gs {key} {
    if {[catch {dict get [wviewer::layout_for $key] graphs} gs]} { return {} }
    return $gs
}
## the index of the first strip holding a trace of `vec`, -1 for none
proc ry_gi_of {key vec} {
    set gi 0
    foreach G [ry_gs $key] {
        foreach t [dict get $G traces] { if {[dict get $t vec] eq $vec} { return $gi } }
        incr gi
    }
    return -1
}
## the window strip gi shows on one axis (`x` or `y`), as its rect holds it
proc ry_win {key gi ax} {
    if {[catch {
        xschem new_schematic switch [ry_drw $key]
        set r [list [format %.4g [xschem getprop rect 2 $gi ${ax}1]] [format %.4g [xschem getprop rect 2 $gi ${ax}2]]]
    } e]} { return ERR:$e }
    return $r
}
## `{x1 x2} {y1 y2}` of the strip holding `vec`; its Y alone; its X alone
proc ry_xy_of {key vec} {
    set gi [ry_gi_of $key $vec]
    if {$gi < 0} { return NOSTRIP }
    return [list [ry_win $key $gi x] [ry_win $key $gi y]]
}
proc ry_y_of {key vec} {
    set gi [ry_gi_of $key $vec]
    if {$gi < 0} { return NOSTRIP }
    return [ry_win $key $gi y]
}
proc ry_x_of {key vec} {
    set gi [ry_gi_of $key $vec]
    if {$gi < 0} { return NOSTRIP }
    return [ry_win $key $gi x]
}
## A real key press on the viewer canvas, the keyboard there first
proc ry_key {key seq} {
    set drw [ry_drw $key]
    catch {raise [winfo toplevel $drw]}
    focus -force $drw
    update
    event generate $drw $seq
    update
}
## the real keys `seqs` pressed in turn; answers the strip count after each,
## which says whether each `u` and `U` was taken
proc ry_keys {key seqs} {
    set out {}
    foreach s $seqs {
        ry_key $key $s
        lappend out [llength [ry_gs $key]]
    }
    return $out
}
## the engine's axis zoom on the strip holding `vec`, as a drag on the axis
## ends: written on the strip, the model does not hear of it
proc ry_zoom {key vec ax lo hi} {
    catch {
        xschem new_schematic switch [ry_drw $key]
        xschem graph_axis_zoom [ry_gi_of $key $vec] $ax $lo $hi
    }
    update
}
## OUT and IN of a new session plotted from run 1 (amplitude 1) by ASE-L's
## plot button, a strip each, Auto Plot off so that a later run plots nothing
proc ry_open {sub} {
    set key [ry_session $sub]
    ry_oiv $::ry_raw 1.0
    pcall wviewer::open $key
    ry_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    return $key
}
proc ry_close {key} {
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    update
}
## what the fixture shows before a row acts: the strip count, OUT's and IN's
## X and Y
proc ry_start {key} {
    return [list [llength [ry_gs $key]] [ry_xy_of $key v(out)] [ry_xy_of $key v(in)]]
}
set ry_start_exp [list 2 {{0 1e-08} {1 2}} {{0 1e-08} {0.5 1}}]

group RY0 {
    set key [ry_open ry0]
    check "RY0 fixture: OUT and IN of run 1 in a strip each, at the fit: X 0..10n, Y 1..2 and 0.5..1" \
        [ry_start $key] $ry_start_exp
    set moved [ry_rerun 3.0 7]
    ry_key $key <Control-Key-r>
    check "RY0 the control, with no undo: after run 3 a real Ctrl-R fits the Y of OUT and of IN to run 3" \
        [list $moved [ry_y_of $key v(out)] [ry_y_of $key v(in)]] {1 {3 6} {1.5 3}}
    check "RY0 no background error" $::ry_bg {}
    ry_close $key
}

group RY1 {
    set key [ry_open ry1]
    ry_rerun 2.0 7
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    ## what the three strips show before u, as the rows below expect it after U
    set ry1_three [list {{0 1e-08} {1 2}} {{0 1e-08} {0.5 1}} {{0 1e-08} {2 2.1}}]
    check "RY1 fixture: run 2, then a Direct Plot of VB, which leaves OUT and IN on run 1: three strips, OUT and IN at run 1's fit and VB at run 2's" \
        [list [llength [ry_gs $key]] [list [ry_xy_of $key v(out)] [ry_xy_of $key v(in)] [ry_xy_of $key v(vb)]]] [list 3 $ry1_three]
    set n1 [ry_keys $key <Key-u>]
    set gone [ry_xy_of $key v(vb)]
    set n2 [ry_keys $key <Key-U>]
    check "RY1 a real u takes VB's strip out and a real U brings it back, and the three strips show the X and Y they showed before u" \
        [list $n1 $gone $n2 [list [ry_xy_of $key v(out)] [ry_xy_of $key v(in)] [ry_xy_of $key v(vb)]]] [list 2 NOSTRIP 3 $ry1_three]
    ry_rerun 3.0 7
    ry_key $key <Control-Key-r>
    check "RY1 after u and U, run 3 and a real Ctrl-R fit every strip's Y to run 3 (before issue 1781 the redo left each Y held at the window of the run it showed)" \
        [list [ry_y_of $key v(out)] [ry_y_of $key v(in)] [ry_y_of $key v(vb)]] {{3 6} {1.5 3} {3 3.1}}
    check "RY1 no background error" $::ry_bg {}
    ry_close $key
}

group RY2 {
    unset -nocomplain tst tgot tbefore tafterU
    foreach {tag keys} {uU {<Key-u> <Key-U>} twin {}} {
        set key [ry_open ry2$tag]
        set tst($tag) [ry_start $key]
        pcall wviewer::add_graph $key
        update
        set n [ry_keys $key $keys]
        ry_rerun 3.0 7
        ry_key $key <Alt-Shift-Key-P>
        set tgot($tag) [list [llength [ry_gs $key]] $n \
            [llength [dict get [lindex [ry_gs $key] [ry_gi_of $key v(out)]] traces]] [ry_y_of $key v(out)] [ry_y_of $key v(in)]]
        ry_close $key
    }
    check "RY2 fixture: both sessions start with OUT and IN of run 1 at the fit" [list $tst(uU) $tst(twin)] [list $ry_start_exp $ry_start_exp]
    check "RY2 a new strip, a real u and U, run 3, a real Alt-Shift-P: run 3 is drawn beside run 1 in OUT's strip and in IN's, and each Y is fitted over both runs (before issue 1781 it stayed at run 1's window, with run 3 off the top)" \
        $tgot(uU) [list 3 {2 3} 2 {1 6} {0.5 3}]
    check "RY2 ...which is what the same gives with no u and U" $tgot(twin) [list 3 {} 2 {1 6} {0.5 3}]
    check "RY2 no background error" $::ry_bg {}
}

group RY3 {
    set key [ry_open ry3]
    set st [ry_start $key]
    pcall wviewer::add_graph $key
    update
    set n [ry_keys $key {<Key-u> <Key-U> <Key-u>}]
    ry_rerun 3.0 7
    ry_key $key <Control-Key-r>
    check "RY3 a new strip, a real u, U and u again, run 3, a real Ctrl-R: the step the U pushed leaves the Y of OUT and of IN automatic too, and both are fitted to run 3" \
        [list $st $n [ry_y_of $key v(out)] [ry_y_of $key v(in)]] [list $ry_start_exp {2 3 2} {3 6} {1.5 3}]
    check "RY3 no background error" $::ry_bg {}
    ry_close $key
}

group RY4 {
    unset -nocomplain tst tgot tbefore tafterU
    foreach {tag keys} {uU {<Key-u> <Key-U>} twin {}} {
        set key [ry_open ry4$tag]
        set tst($tag) [ry_start $key]
        pcall wviewer::add_graph $key
        update
        set n [ry_keys $key $keys]
        ## a run of the same amplitude that sweeps twice as long
        ry_rerun 1.0 7 20e-9
        ry_key $key <Control-Key-r>
        set tgot($tag) [list $n [ry_x_of $key v(out)] [ry_x_of $key v(in)]]
        ry_close $key
    }
    check "RY4 fixture: both sessions start with OUT and IN of run 1 at the fit" [list $tst(uU) $tst(twin)] [list $ry_start_exp $ry_start_exp]
    check "RY4 X is automatic after u and U as Y is: a new strip, a real u and U, a run that sweeps 20n, a real Ctrl-R, and the X of OUT and of IN is the whole new sweep (before issue 1781 it stayed at 0..10n)" \
        $tgot(uU) [list {2 3} {0 2e-08} {0 2e-08}]
    check "RY4 ...which is what the same gives with no u and U" $tgot(twin) [list {} {0 2e-08} {0 2e-08}]
    check "RY4 no background error" $::ry_bg {}
}

group RY5 {
    set key [ry_open ry5]
    set st [ry_start $key]
    ry_zoom $key v(out) y 1.2 1.6
    pcall wviewer::add_graph $key
    update
    set n [ry_keys $key {<Key-u> <Key-U>}]
    set afterU [list [ry_xy_of $key v(out)] [ry_xy_of $key v(in)]]
    ry_rerun 3.0 7
    ry_key $key <Control-Key-r>
    check "RY5 a Y zoomed on OUT's strip (a drag on its axis), a new strip, a real u and U: OUT comes back at the zoom, IN at its fit" \
        [list $st $n $afterU] [list $ry_start_exp {2 3} [list {{0 1e-08} {1.2 1.6}} {{0 1e-08} {0.5 1}}]]
    check "RY5 ...and after run 3 a real Ctrl-R leaves OUT's Y where the user put it and fits IN's, which nobody moved (before issue 1781 IN's stayed at run 1's window)" \
        [list [ry_y_of $key v(out)] [ry_y_of $key v(in)]] {{1.2 1.6} {1.5 3}}
    check "RY5 no background error" $::ry_bg {}
    ry_close $key
}

group RY6 {
    set key [ry_open ry6]
    set st [ry_start $key]
    ## the range Graph > Axes writes: into the model, Y alone
    pcall wviewer::apply_range $key [ry_gi_of $key v(out)] {} {} 0.5 2.5
    update
    set set0 [ry_y_of $key v(out)]
    pcall wviewer::add_graph $key
    update
    set n [ry_keys $key {<Key-u> <Key-U>}]
    set afterU [list [ry_xy_of $key v(out)] [ry_xy_of $key v(in)]]
    ry_rerun 3.0 7
    ry_key $key <Control-Key-r>
    check "RY6 a Y range set on OUT's strip through the model (Graph > Axes), a new strip, a real u and U: OUT comes back at the range, IN at its fit" \
        [list $st $set0 $n $afterU] [list $ry_start_exp {0.5 2.5} {2 3} [list {{0 1e-08} {0.5 2.5}} {{0 1e-08} {0.5 1}}]]
    check "RY6 ...and after run 3 a real Ctrl-R leaves OUT's Y at the range and fits IN's (before issue 1781 IN's stayed at run 1's window)" \
        [list [ry_y_of $key v(out)] [ry_y_of $key v(in)]] {{0.5 2.5} {1.5 3}}
    check "RY6 no background error" $::ry_bg {}
    ry_close $key
}

group RY7 {
    unset -nocomplain tst tgot tbefore tafterU
    foreach {tag keys} {uU {<Key-u> <Key-U>} twin {}} {
        set key [ry_open ry7$tag]
        set tst($tag) [ry_start $key]
        ## X zoomed on every strip (the strips of a subwindow move together in
        ## X), Y left as fitted
        catch {
            xschem new_schematic switch [ry_drw $key]
            xschem graph_axis_zoom 0 x 2e-9 5e-9
        }
        update
        set tbefore($tag) [list [ry_xy_of $key v(out)] [ry_xy_of $key v(in)]]
        pcall wviewer::add_graph $key
        update
        set n [ry_keys $key $keys]
        set tafterU($tag) [list $n [ry_xy_of $key v(out)] [ry_xy_of $key v(in)]]
        ry_rerun 3.0 7
        ry_key $key <Control-Key-r>
        set tgot($tag) [list [ry_xy_of $key v(out)] [ry_xy_of $key v(in)]]
        ry_close $key
    }
    check "RY7 fixture: both sessions start with OUT and IN of run 1 at the fit, and the X zoom shows 2n..5n on both strips with Y as fitted" \
        [list $tst(uU) $tst(twin) $tbefore(uU) $tbefore(twin)] \
        [list $ry_start_exp $ry_start_exp [list {{2e-09 5e-09} {1 2}} {{2e-09 5e-09} {0.5 1}}] [list {{2e-09 5e-09} {1 2}} {{2e-09 5e-09} {0.5 1}}]]
    check "RY7 X zoomed alone, a new strip, a real u and U: both strips show the X and Y they showed before u" \
        $tafterU(uU) [list {2 3} {{2e-09 5e-09} {1 2}} {{2e-09 5e-09} {0.5 1}}]
    check "RY7 ...and after run 3 a real Ctrl-R keeps the X window and fits each Y to run 3 over it (before issue 1781 the Y stayed at run 1's window)" \
        $tgot(uU) [list {{2e-09 5e-09} {3.5 4.5}} {{2e-09 5e-09} {2.2 2.7}}]
    check "RY7 ...which is what the same gives with no u and U" $tgot(twin) [list {{2e-09 5e-09} {3.5 4.5}} {{2e-09 5e-09} {2.2 2.7}}]
    check "RY7 no background error" $::ry_bg {}
}

group RY8 {
    set key [ry_open ry8]
    set st [ry_start $key]
    ry_rerun 2.0 7
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    set fit [ry_y_of $key v(vb)]
    ry_zoom $key v(vb) y 1.9 2.1
    set zoomed [ry_y_of $key v(vb)]
    set n1 [ry_keys $key <Key-u>]
    set gone [ry_y_of $key v(vb)]
    set n2 [ry_keys $key <Key-U>]
    check "RY8 fixture: run 2 and a Direct Plot of VB, its strip fitted and then zoomed in Y by a drag on its axis" \
        [list $st $fit $zoomed] [list $ry_start_exp {2 2.1} {1.9 2.1}]
    check "RY8 a real u takes the zoomed strip out and a real U brings it back at its zoom, not at the fit: the step holds the window the model never heard of" \
        [list $n1 $gone $n2 [ry_y_of $key v(vb)]] {2 NOSTRIP 3 {1.9 2.1}}
    check "RY8 no background error" $::ry_bg {}
    ry_close $key
}

group RY9 {
    set key [ry_open ry9]
    set st [ry_start $key]
    pcall wviewer::add_graph $key
    update
    set n1 [ry_keys $key <Key-u>]
    ry_zoom $key v(out) y 1.2 1.6
    set zoomed [ry_y_of $key v(out)]
    set n2 [ry_keys $key <Key-U>]
    set afterU [ry_y_of $key v(out)]
    set n3 [ry_keys $key <Key-u>]
    set afteru [ry_y_of $key v(out)]
    check "RY9 fixture: a new strip, a real u, then OUT's Y zoomed by a drag on its axis" [list $st $n1 $zoomed] [list $ry_start_exp 2 {1.2 1.6}]
    check "RY9 a real U shows OUT as it was when u was pressed, at its fit, as it always did, and the u after it brings the zoom back" \
        [list $n2 $afterU $n3 $afteru] {3 {1 2} 2 {1.2 1.6}}
    ry_rerun 3.0 7
    ry_key $key <Control-Key-r>
    check "RY9 ...and after run 3 a real Ctrl-R leaves OUT's Y at the zoom and fits IN's (before issue 1781 IN's stayed at run 1's window)" \
        [list [ry_y_of $key v(out)] [ry_y_of $key v(in)]] {{1.2 1.6} {1.5 3}}
    check "RY9 no background error" $::ry_bg {}
    ry_close $key
}

group RY10 {
    set key [ry_open ry10]
    set st [ry_start $key]
    ## an X range set on each strip through the model (Graph > Axes), then
    ## Shared X turned on as its checkbutton turns it on: every strip shows the
    ## first strip's X, and each strip's own range stays stored
    set first [ry_gi_of $key v(in)]
    pcall wviewer::apply_range $key [ry_gi_of $key v(in)] 1e-9 3e-9 {} {}
    pcall wviewer::apply_range $key [ry_gi_of $key v(out)] 4e-9 8e-9 {} {}
    update
    set each [list [ry_x_of $key v(in)] [ry_x_of $key v(out)]]
    set ::wviewer::sharedx($key) 1
    pcall wviewer::sharedx_toggle $key
    update
    set shared [list [ry_x_of $key v(in)] [ry_x_of $key v(out)]]
    pcall wviewer::add_graph $key
    update
    set n [ry_keys $key {<Key-u> <Key-U>}]
    set afterU [list [ry_x_of $key v(in)] [ry_x_of $key v(out)]]
    set ::wviewer::sharedx($key) 0
    pcall wviewer::sharedx_toggle $key
    update
    check "RY10 fixture: IN's strip is the first; an X range set on IN's strip and another on OUT's, each shown; Shared X on, and both strips show IN's" \
        [list $st $first $each $shared] [list $ry_start_exp 0 {{1e-09 3e-09} {4e-09 8e-09}} {{1e-09 3e-09} {1e-09 3e-09}}]
    check "RY10 a new strip, a real u and U under Shared X: both strips still show the first strip's X; Shared X turned off, and OUT shows its own range again (before issue 1781 u and U wrote the first strip's X over the range every other strip stored, and turning Shared X off had nothing left to show)" \
        [list $n $afterU [list [ry_x_of $key v(in)] [ry_x_of $key v(out)]]] [list {2 3} {{1e-09 3e-09} {1e-09 3e-09}} {{1e-09 3e-09} {4e-09 8e-09}}]
    check "RY10 no background error" $::ry_bg {}
    ry_close $key
}

group RY11 {
    ## THE WINDOW SHOWN under Shared X (RY10 reads the stored one). The first
    ## strip is zoomed in X on the strip (the engine's axis zoom), the others
    ## store an X range of their own (Graph > Axes); Shared X is then turned on,
    ## which hands the first strip's window as shown to the others
    set key [ry_open ry11]
    pcall wviewer::plot_signals $key [list v(vb)]
    update
    set vecs [lmap G [ry_gs $key] {dict get [lindex [dict get $G traces] 0] vec}]
    set first [lindex $vecs 0]
    foreach v [lrange $vecs 1 end] { pcall wviewer::apply_range $key [ry_gi_of $key $v] 0 1e-8 {} {} }
    update
    ry_zoom $key $first x 2e-9 6e-9
    pcall wviewer::add_graph $key
    pcall wviewer::add_graph $key
    update
    set n0 [ry_keys $key <Key-u>]
    set fx [lmap v $vecs {ry_x_of $key $v}]
    set ::wviewer::sharedx($key) 1
    pcall wviewer::sharedx_toggle $key
    update
    set on [lmap v $vecs {ry_x_of $key $v}]
    check "RY11 fixture: three strips of one trace each and an empty one; the first zoomed in X to 2n..6n by a drag on its axis, the other two at an X range of 0..10n set through Graph > Axes; Shared X on, and every strip shows the first strip's 2n..6n" \
        [list [llength $vecs] $n0 $fx $on [ry_win $key 3 x]] \
        {3 4 {{2e-09 6e-09} {0 1e-08} {0 1e-08}} {{2e-09 6e-09} {2e-09 6e-09} {2e-09 6e-09}} {2e-09 6e-09}}
    set n1 [ry_keys $key <Key-u>]
    set au [lmap v $vecs {ry_x_of $key $v}]
    set n2 [ry_keys $key <Key-U>]
    check "RY11 a real u under Shared X takes the empty strip out, and a real U brings it back: after each, every strip still shows one X window, the first strip's 2n..6n, the empty strip too (the other strips were rebuilt from their own stored 0..10n and the empty one fitted, with Shared X on)" \
        [list $n1 $au $n2 [lmap v $vecs {ry_x_of $key $v}] [ry_win $key 3 x]] \
        {3 {{2e-09 6e-09} {2e-09 6e-09} {2e-09 6e-09}} 4 {{2e-09 6e-09} {2e-09 6e-09} {2e-09 6e-09}} {2e-09 6e-09}}
    set ::wviewer::sharedx($key) 0
    pcall wviewer::sharedx_toggle $key
    update
    check "RY11 ...and Shared X turned off shows each strip's own X again: the range the other two store was not written over" \
        [lmap v $vecs {ry_x_of $key $v}] {{2e-09 6e-09} {0 1e-08} {0 1e-08}}
    check "RY11 no background error" $::ry_bg {}
    ry_close $key
}
} else {
    puts "skip: RY0 to RY11 need a display (no Tk on this arm)"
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
