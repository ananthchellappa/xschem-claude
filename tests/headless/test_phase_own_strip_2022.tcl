# tests/headless/test_phase_own_strip_2022.tcl -- issue 2022: in single-plot
# mode a phase gets a strip of its own, so the bench's other curves keep their
# scale and the phase reads `deg`.
#
# The user's card (`phase-on-the-bench-strip-rescales-the-other-curves`,
# answered `own`): "A phase gets a strip of its own in single-plot mode. The
# bench's other curves keep their scale, and the phase reads `deg`."
#
# Issue    doc/claude/issues/2022-*.md
# Code     src/ase_window.tcl ase::ui::plot_apart, ase::ui::plot_apart_append,
#          ase::ui::auto_plot
#          src/wave_viewer.tcl wviewer::auto_plot_strips, wviewer::apart_site,
#          wviewer::drawable
# Fixture  tests/headless/ase_rows_lib.tcl (its header)
#
# Bands (both arms unless said)
#   OS1  which rows stand apart: a phase column and the Calculator's phase
#   OS2  the AC plot of two signals and a phase: two strips, the phase alone in
#        the second, which reads `deg`
#   OS3  (display) the other curves keep their scale: the Y window of their
#        strip is the one a plot without the phase row draws
#   OS4  a second plot: the same two strips, nothing grows
#   OS5  the Calculator's phase joins the phase strip
#   OS6  the phase rows unticked: one strip again, no empty band left
#   OS7  phase rows alone: one strip, in `deg`
#   OS8  multi-plot mode: one strip a row, as before
#   OS9  (display) the two strips share the logarithmic X and its window
#   OS10 (display) the follow of issue 1987: Ctrl-R onto the transient turns
#        both strips linear, Ctrl-R back onto the AC turns both logarithmic
#   OS11 (display) u and U in the viewer walk the hand list
#   OS12 a layout that holds the one strip of before (a state saved before the
#        change): the next plot leaves the other curves in their strip and puts
#        the phase under it
#   OS13 the destination New SubWin: the new subwindow holds the two strips;
#        (display) the destination New Win: the new tab holds them
#   OS14 the destination Append: the phase rows go to a strip in `deg` (the
#        target strip where it is empty or reads `deg`, one of its subwindow,
#        else a new strip under the target); the other rows to the target strip
#   OS20 multi-plot mode and back: the target is not left on the phase's strip
#   OS19 Replace, Append, Replace: the strip Append made for the phase is one
#        of the plot's own (its marks), and no empty strip is left
#   OS15 the transient in view: the phase row is refused and no second strip
#        is made
#   OS16 a strip plotted by hand stays as it is
#   OS17 (display) Shared X switched on: both strips still draw, in one window
#   OS18 (display) a phase the data in view cannot draw readies no strip
#   OS21 (display) issue 2027's rule on the phase's strip: beside a strip whose
#        X kind the user set and whose X range they typed, the strip the plot
#        makes for the phase shows the result's whole sweep on its logarithmic
#        X, under Replace and under Append; the user's strip keeps its range;
#        with Shared X on the subwindow's strips are in one window
#   OS23 (display) the join of the eleventh round with issue 2142: where Graph >
#        `Axes...` and Graph > `Add Trace...` open after ASE-L's plots and the
#        viewer's own doors (the states of three look cards)
#   OS22 (display) the same with the range typed while a transient was in
#        view, the phase appended once the session plots its AC analysis
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_phase_own_strip_2022
#   tests/headless/run_suites.sh test_phase_own_strip_2022

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
set scratch [test_scratch phase_own_strip_2022]

set R_LP   {name lp expr lp plot 1 save 0}
set R_DIV  {name div expr div plot 1 save 0}
set R_PH   {name phlp expr ph(lp) plot 1 save 0}
set R_CPH  {name cphase expr phaseDegUnwrapped(vf(lp)) plot 1 save 0}
set R_PH2  {name phdiv expr ph(div) plot 1 save 0}

## a session whose viewer is up: the real one with a display, the model without
proc os_open {sub outs an} {
    set key [rw_session $sub $outs $an]
    if {$::GUI} { rw_window $key } else { rw_stub }
    return $key
}
proc os_close {key} {
    if {$::GUI} {
        catch {wviewer::close $key}
        catch {ase::ui::close $key}
        update
    } else { rw_unstub $key }
    catch {ase::session_close $key}
}

group OS1 {
    ## (issue 2071: a dB row has a mark of its own, 2, and its own strip)
    check "OS1 a phase column, in every spelling the viewer is handed, and the Calculator's unwrapped phase stand apart with the mark 1; a signal and what is computed FROM a phase do not; a dB row has the mark of its own kind" \
        [pcall ase::ui::plot_apart {v(lp) ph(lp) {ph(lp) dup() -180 == 360 * + cph()} {v(lp) abs() db20()} {ph(lp) deriv()} lp}] \
        {0 1 1 2 0 0}
    check "OS1 no row to plot: no mark" [pcall ase::ui::plot_apart {}] {}
}

group OS2 {
    set key [os_open os2 [list $R_LP $R_DIV $R_PH] $::RW_AC]
    rw_plot $key
    check "OS2 the AC plot of two signals and a phase row, single-plot mode (the viewer's default): TWO strips, the two signals in the first and the phase alone in the second (it joined their strip: one strip of three)" \
        [list [pcall wviewer::plot_mode $key] [rw_legend $key]] {single {{lp div} phlp}}
    check "OS2 the phase strip reads `deg`; the strip of the other curves has no unit of a phase" \
        [rw_units $key] {- deg}
    if {$GUI} {
        set y1 [rw_y $key 1]
        check "OS2 (display) the phase strip is drawn on a Y window of degrees that holds the phase of the fixture (between -180 and 180)" \
            [expr {[lindex $y1 0] >= -180 && [lindex $y1 1] <= 180 && [lindex $y1 1] > [lindex $y1 0]}] 1
    }
    # OS4
    rw_plot $key
    check "OS4 the plot button once more: the same two strips with the same rows; no strip is added and no row doubled" \
        [rw_legend $key] {{lp div} phlp}
    rw_finished $key
    check "OS4 ...and after a finished run's own plot" [rw_legend $key] {{lp div} phlp}
    # OS6
    rw_row_set $key phlp plot 0
    rw_plot $key
    check "OS6 the phase row unticked and the plot button: ONE strip with the two signals; the phase's strip is gone and leaves no empty band" \
        [rw_legend $key] {{lp div}}
    if {$GUI} { set ::os_yref [rw_y $key 0] }
    rw_row_set $key phlp plot 1
    rw_plot $key
    check "OS6 ...ticked again: the two strips again" [rw_legend $key] {{lp div} phlp}
    if {$GUI} {
        check "OS3 (display) THE OTHER CURVES KEEP THEIR SCALE: the Y window drawn on the strip of the two signals with the phase plotted is the one drawn without the phase row (it was stretched to hold the degrees)" \
            [list [rw_y $key 0] [expr {[rw_y $key 0] eq $::os_yref}]] [list $::os_yref 1]
        check "OS9 (display) the two strips are on the logarithmic frequency axis of the AC analysis" [rw_logs $key] {1 1}
        xschem new_schematic switch [rw_drw $key]
        set x0 [list [format %.4g [xschem getprop rect 2 0 x1]] [format %.4g [xschem getprop rect 2 0 x2]]]
        set x1 [list [format %.4g [xschem getprop rect 2 1 x1]] [format %.4g [xschem getprop rect 2 1 x2]]]
        check "OS9 (display) ...and show one same X window" [expr {$x0 eq $x1}] 1
    }
    os_close $key
}

group OS5 {
    set key [os_open os5 [list $R_LP $R_PH $R_DIV $R_CPH] $::RW_AC]
    rw_plot $key
    check "OS5 a phase column and the Calculator's unwrapped phase among two signals: the two phases share the second strip, in the rows' order, and it reads `deg`" \
        [list [rw_legend $key] [rw_units $key]] {{{lp div} {phlp cphase}} {- deg}}
    os_close $key
}

group OS7 {
    set key [os_open os7 [list $R_PH $R_PH2] $::RW_AC]
    rw_plot $key
    check "OS7 phase rows alone: ONE strip, in `deg` (nothing stands apart from nothing)" \
        [list [rw_legend $key] [rw_units $key]] {{{phlp phdiv}} deg}
    os_close $key
}

group OS8 {
    set key [os_open os8 [list $R_LP $R_DIV $R_PH] $::RW_AC]
    if {$GUI} { pcall wviewer::open $key ; rw_ready $key } else { pcall wviewer::open $key }
    pcall wviewer::set_plot_mode multi $key
    rw_plot $key
    check "OS8 multi-plot mode: one strip a row, the last row on top, as before; the phase's strip reads `deg`" \
        [list [pcall wviewer::plot_mode $key] [rw_legend $key] [rw_units $key]] {multi {phlp div lp} {deg - -}}
    os_close $key
}

group OS20 {
    ## single-plot mode, multi-plot mode, single-plot mode again, a plot in each
    set key [os_open os20 [list $R_LP $R_DIV $R_PH] $::RW_AC]
    rw_plot $key
    set t0 [pcall wviewer::target_index $key]
    pcall wviewer::set_plot_mode multi $key
    rw_plot $key
    pcall wviewer::set_plot_mode single $key
    rw_plot $key
    check "OS20 a plot in single-plot mode, one in multi-plot mode, one in single-plot mode again: the two strips again, and the TARGET is the strip of the other rows, as after the first plot, not the phase's (it was left on the phase's strip, where the next plot under Append would have put every row)" \
        [list $t0 [pcall wviewer::plot_mode $key] [rw_legend $key] [pcall wviewer::target_index $key]] {0 single {{lp div} phlp} 0}
    os_close $key
}

group OS12 {
    set key [os_open os12 [list $R_LP $R_DIV $R_PH] $::RW_AC]
    ## the layout of before the change: the plot made with the phase row
    ## standing with the others (ase::ui::plot_apart answers no mark)
    rename ::ase::ui::plot_apart ::os_apart_orig
    proc ::ase::ui::plot_apart {exs args} { return {} }
    rw_plot $key
    rename ::ase::ui::plot_apart {}
    rename ::os_apart_orig ::ase::ui::plot_apart
    check "OS12 fixture: a layout as a state saved before the change holds it, ONE strip with the two signals and the phase" \
        [rw_legend $key] {{lp div phlp}}
    rw_plot $key
    check "OS12 the next plot on that layout: the two signals stay in the strip they were in and the phase goes to a strip of its own under it" \
        [list [rw_legend $key] [rw_units $key]] {{{lp div} phlp} {- deg}}
    os_close $key
}

group OS13 {
    set key [os_open os13 [list $R_LP $R_DIV $R_PH] $::RW_AC]
    rw_plot $key
    pcall ase::ui::set_plot_dest $key newsubwin
    rw_plot $key
    check "OS13 the destination New SubWin: the plot before stays as it is, and the new subwindow holds the two strips of this plot" \
        [list [pcall ase::plot_dest_of [ase::session_state $key]] [rw_legend $key]] {newsubwin {{lp div} phlp {lp div} phlp}}
    pcall ase::ui::set_plot_dest $key replace
    os_close $key
}

group OS14 {
    set key [os_open os14 [list $R_LP $R_DIV] $::RW_AC]
    rw_plot $key
    if {$GUI} { set y14 [rw_y $key 0] }
    pcall ase::ui::set_plot_dest $key append
    pcall ase::session_update $key [dict replace [ase::session_state $key] outputs [list $R_LP $R_PH]]
    rw_plot $key
    if {$GUI} {
        check "OS14 (display) ...the signals keep their scale (the Y window of their strip is the one drawn before the phase was appended), and both strips are on the logarithmic X" \
            [list [expr {[rw_y $key 0] eq $y14}] [rw_logs $key]] {1 {1 1}}
    }
    check "OS14 the destination Append, the target strip holding the two signals of the plot before: the signal row is added to the target strip, and the phase row goes to a NEW strip right under it, in `deg` (it joined the target strip)" \
        [list [pcall ase::plot_dest_of [ase::session_state $key]] [rw_legend $key] [rw_units $key] [pcall wviewer::target_index $key]] {append {{lp div lp} phlp} {- deg} 0}
    rw_plot $key
    check "OS14 ...Append once more: the signal is added to the target strip again and the phase to the strip that reads `deg`; no third strip is made" \
        [list [rw_legend $key] [rw_units $key]] {{{lp div lp lp} {phlp phlp}} {- deg}}
    pcall ase::session_update $key [dict replace [ase::session_state $key] outputs [list $R_PH2]]
    rw_plot $key
    check "OS14 ...a phase row alone under Append: to the strip in `deg`, not to the target strip of the signals" \
        [list [rw_legend $key] [rw_units $key]] {{{lp div lp lp} {phlp phlp phdiv}} {- deg}}
    pcall ase::ui::set_plot_dest $key replace
    os_close $key
    ## the target strip is empty, or is the phase's own: the rows land in it
    set key [os_open os14b [list $R_PH] $::RW_AC]
    pcall ase::ui::set_plot_dest $key append
    rw_plot $key
    rw_plot $key
    check "OS14 Append of a phase row into an empty viewer, twice: ONE strip, in `deg` (a strip that is empty, or that already reads `deg`, takes the phase)" \
        [list [rw_legend $key] [rw_units $key]] {{{phlp phlp}} deg}
    pcall ase::ui::set_plot_dest $key replace
    os_close $key
    ## multi-plot mode under Append is the viewer's own rule
    check "OS14 the marks change nothing where there is no phase, or in multi-plot mode (pure: the viewer's answer is handed back)" \
        [list [pcall ase::ui::plot_apart_append no/such {3 3 3} {0 0 0}] [pcall ase::ui::plot_apart_append no/such {3 3} {0 0 1}]] {{3 3 3} {3 3}}
}

group OS19 {
    ## three plots: Replace, Append (the phase's strip is made), Replace
    set key [os_open os19 [list $R_LP $R_DIV] $::RW_AC]
    rw_plot $key
    pcall ase::ui::set_plot_dest $key append
    pcall ase::session_update $key [dict replace [ase::session_state $key] outputs [list $R_DIV $R_PH]]
    rw_plot $key
    check "OS19 fixture: Replace, then Append with a phase row: the phase's strip is made under the target, and it carries the marks of a strip of ASE-L's own plot, `auto` and `own`, as the first does" \
        [list [rw_legend $key] [lmap G [rw_gs $key] {list [wviewer::dget $G auto 0] [wviewer::dget $G own 0]}]] {{{lp div div} phlp} {{1 1} {1 1}}}
    pcall ase::ui::set_plot_dest $key replace
    rw_plot $key
    check "OS19 ...then a plot under Replace: one strip for the signal and one for the phase, and NO EMPTY STRIP (a third, empty, stayed at the bottom: the strip made under Append was not known as one of the plot's own)" \
        [list [rw_legend $key] [rw_units $key] [pcall wviewer::target_index $key]] {{div phlp} {- deg} 0}
    pcall ase::session_update $key [dict replace [ase::session_state $key] outputs [list $R_DIV]]
    rw_plot $key
    check "OS19 ...and with the phase row gone: one strip" [rw_legend $key] {div}
    os_close $key
}

group OS15 {
    set key [os_open os15 [list $R_LP $R_DIV $R_PH] $::RW_BOTH]
    rw_hush
    rw_plot $key
    check "OS15 the transient in view: the phase row is refused with its line, the two signals are on ONE strip and no strip is made for a phase that is not drawn" \
        [list [rw_legend $key] [llength [rw_said {ase: cannot auto-plot 'phlp' (ph(lp)): Cannot plot ph(): the waveform viewer shows transient*}]]] {{{lp div}} 1}
    os_close $key
}

if {$GUI} {
    group OS10 {
        set key [os_open os10 [list $R_LP $R_DIV $R_PH] $::RW_AC]
        rw_plot $key
        check "OS10 fixture: the AC plot on two logarithmic strips" [list [rw_cur $key] [rw_logs $key] [rw_legend $key]] {ac {1 1} {{lp div} phlp}}
        rw_select $key $::rw_raw tran lastrun
        set had [rw_key $key <Control-Key-r>]
        check "OS10 Results > Select of the run's transient and Ctrl-R in the viewer: BOTH strips take the linear X of the transient (the follow of issue 1987 holds for the phase's strip)" \
            [list $had [rw_cur $key] [rw_logs $key] [rw_legend $key]] {1 tran {0 0} {{lp div} phlp}}
        rw_select $key $::rw_raw ac lastrun
        rw_key $key <Control-Key-r>
        check "OS10 ...Select of its AC analysis and Ctrl-R: both strips logarithmic again, the phase's strip in `deg`" \
            [list [rw_cur $key] [rw_logs $key] [rw_units $key]] {ac {1 1} {- deg}}
        os_close $key
    }
    group OS11 {
        set key [os_open os11 [list $R_LP $R_DIV] $::RW_AC]
        rw_plot $key
        pcall ase::session_update $key [dict replace [ase::session_state $key] outputs [list $R_LP $R_DIV $R_PH]]
        rw_plot $key
        set walk [list [rw_legend $key]]
        for {set i 0} {$i < 6} {incr i} {
            rw_key $key <Key-u>
            set l [rw_legend $key]
            if {$l eq [lindex $walk end]} { break }
            lappend walk $l
        }
        check "OS11 a plot of the two signals, then a plot with the phase row added; u in the viewer until nothing changes walks: the two strips, then the one strip of the plot before, where it ends (ONE step for the plot that made the phase's strip)" \
            $walk {{{lp div} phlp} {{lp div}}}
        set back [list [rw_legend $key]]
        for {set i 0} {$i < 6} {incr i} {
            rw_key $key <Key-U>
            set l [rw_legend $key]
            if {$l eq [lindex $back end]} { break }
            lappend back $l
        }
        check "OS11 ...and U until nothing changes walks back up to the two strips, the phase's in `deg`" \
            [list $back [rw_units $key]] {{{{lp div}} {{lp div} phlp}} {- deg}}
        os_close $key
    }
    group OS13b {
        set key [os_open os13b [list $R_LP $R_DIV $R_PH] $::RW_AC]
        rw_plot $key
        pcall ase::ui::set_plot_dest $key newtab
        rw_plot $key
        check "OS13 (display) the destination New Win: the new tab of the viewer holds the two strips of this plot" \
            [list [pcall ase::plot_dest_of [ase::session_state $key]] [rw_legend $key] [rw_units $key]] {newtab {{lp div} phlp} {- deg}}
        pcall ase::ui::set_plot_dest $key replace
        os_close $key
    }
    group OS18 {
        set key [os_open os18 [list $R_LP $R_DIV $R_PH] $::RW_AC]
        rw_plot $key
        ## the viewer is brought to the transient, and the phase row is NOT
        ## refused before it reaches the viewer (the refusal stood in for)
        rw_select $key $::rw_raw tran lastrun
        rename ::ase::ui::plot_row_refusal ::os18_refusal
        proc ::ase::ui::plot_row_refusal {args} { return {} }
        rw_hush
        rw_plot $key
        rename ::ase::ui::plot_row_refusal {}
        rename ::os18_refusal ::ase::ui::plot_row_refusal
        ## the line names the row as its tab shows it (issue 2023)
        check "OS18 (display) a phase row that the data in view cannot draw (the viewer refuses it): NO strip is readied for it; the two signals are on one strip and no empty band is left" \
            [list [rw_cur $key] [rw_legend $key] [llength [rw_said {ase: cannot auto-plot 'phlp' (ph(lp)): unknown token 'ph(lp)'*}]] [pcall wviewer::drawable $key ph(lp)] [pcall wviewer::drawable $key v(lp)]] \
            {tran {{lp div}} 1 0 1}
        os_close $key
    }
    group OS16 {
        set key [os_open os16 [list $R_LP $R_PH] $::RW_AC]
        rw_plot $key
        pcall wviewer::add_graph $key
        set hi [expr {[llength [rw_gs $key]] - 1}]
        pcall wviewer::add_trace $key $hi v(sq)
        update
        check "OS16 fixture: a strip added by hand under the plot's two, with a signal plotted by hand" [rw_legend $key] {lp phlp v(sq)}
        rw_plot $key
        check "OS16 the plot button: the strip plotted by hand stays where it is with its signal, and the plot's two strips are as they were" \
            [rw_legend $key] {lp phlp v(sq)}
        os_close $key
    }
    group OS17 {
        set key [os_open os17 [list $R_LP $R_DIV $R_PH] $::RW_AC]
        rw_plot $key
        ## the menu's check box, then its command (the command reads the box)
        set ::wviewer::sharedx($key) 1
        set t0 [pcall wviewer::sharedx_toggle $key]
        update
        rw_plot $key
        xschem new_schematic switch [rw_drw $key]
        set x0 [list [format %.4g [xschem getprop rect 2 0 x1]] [format %.4g [xschem getprop rect 2 0 x2]]]
        set x1 [list [format %.4g [xschem getprop rect 2 1 x1]] [format %.4g [xschem getprop rect 2 1 x2]]]
        check "OS17 Shared X switched on and the plot button: the two strips with their rows, the phase's in `deg`, both on the logarithmic X in one same window" \
            [list [dict get [wviewer::layout_for $key] sharedx] [rw_legend $key] [rw_units $key] [rw_logs $key] [expr {$x0 eq $x1}]] {1 {{lp div} phlp} {- deg} {1 1} 1}
        os_close $key
    }
    ## the axis menu's entry `label` on strip gi, invoked; Graph > Axes... on
    ## strip gi, the fields typed and OK pressed; what each strip shows
    proc os_axis {key gi label} {
        set m [pcall wviewer::axis_menu_build $key $gi x]
        set n [$m index end]
        for {set i 0} {$i <= $n} {incr i} {
            if {[$m type $i] in {separator tearoff}} { continue }
            if {[$m entrycget $i -label] eq $label} { $m invoke $i ; update ; return 1 }
        }
        return 0
    }
    proc os_axes {key gi fields} {
        set aw [pcall wviewer::axes_dialog $key]
        update
        if {![winfo exists $aw]} { return "NO DIALOG: $aw" }
        if {[$aw.graph get] ne $gi} {
            $aw.graph set $gi
            event generate $aw.graph <<ComboboxSelected>>
            update
        }
        foreach {en v} $fields {
            $aw.$en delete 0 end
            $aw.$en insert 0 $v
        }
        update
        $aw.btns.proceed invoke
        update
        return [expr {[winfo exists $aw] ? "STILL UP: [pcall $aw.err cget -text]" : {ok}}]
    }
    ## each strip: its names, its logarithmic X, the X window drawn, who set
    ## its X kind, the X window stored on it, ASE-L's two marks
    proc os_strips {key} {
        set o {}
        set i -1
        update
        xschem new_schematic switch [rw_drw $key]
        foreach G [rw_gs $key] names [rw_legend $key] {
            incr i
            lappend o [list $names [expr {[string is true -strict [wviewer::dget $G logx 0]] ? 1 : 0}] \
                            [list [format %.4g [xschem getprop rect 2 $i x1]] [format %.4g [xschem getprop rect 2 $i x2]]] \
                            [wviewer::dget $G xkindby -] [list [wviewer::dget $G x1 {}] [wviewer::dget $G x2 {}]] \
                            [list [wviewer::dget $G auto 0] [wviewer::dget $G own 0]]]
        }
        return $o
    }
    set R_DBL {name dbl expr db(vf(lp)) plot 1 save 0}
    set R_SQ  {name sq expr sq plot 1 save 0}
    group OS21 {
        set key [os_open os21 [list $R_DBL] $::RW_AC]
        rw_plot $key
        pcall wviewer::add_graph $key
        pcall wviewer::add_trace $key 1 v(sq)
        set a [os_axis $key 1 {Linear X}]
        set t [os_axes $key 1 {x1 300 x2 900}]
        check "OS21 fixture: the AC plot's strip on the logarithmic sweep, and under it a strip of the user's: a signal by hand, Linear X from its axis menu, X 300 .. 900 typed in Graph > Axes" \
            [list $a $t [os_strips $key]] {1 ok {{dbl 1 {2 3.301} - {{} {}} {1 1}} {v(sq) 0 {300 900} user {300 900} {0 0}}}}
        pcall ase::session_update $key [dict replace [ase::session_state $key] outputs [list $R_DBL $R_PH]]
        rw_plot $key
        check "OS21 the phase ticked, the plot button (Replace): the strip the plot MAKES for the phase, right above the user's, shows the whole sweep of the result on a logarithmic X as the plot's other strip does, and stores no X of its own (never the 300 .. 900 typed on the user's strip, nor its linear kind); the user's strip keeps its kind and its range" \
            [os_strips $key] {{dbl 1 {2 3.301} - {{} {}} {1 1}} {phlp 1 {2 3.301} - {{} {}} {1 1}} {v(sq) 0 {300 900} user {300 900} {0 0}}}
        pcall ase::ui::set_plot_dest $key append
        pcall ase::session_update $key [dict replace [ase::session_state $key] outputs [list $R_PH]]
        rw_plot $key
        check "OS21 ...and a phase appended goes to that strip, which is as it was" \
            [os_strips $key] {{dbl 1 {2 3.301} - {{} {}} {1 1}} {{phlp phlp} 1 {2 3.301} - {{} {}} {1 1}} {v(sq) 0 {300 900} user {300 900} {0 0}}}
        pcall ase::ui::set_plot_dest $key replace
        pcall ase::session_update $key [dict replace [ase::session_state $key] outputs [list $R_DBL $R_PH]]
        rw_plot $key
        check "OS21 ...Replace after it: the plot's two strips and the user's, no empty strip" \
            [os_strips $key] {{dbl 1 {2 3.301} - {{} {}} {1 1}} {phlp 1 {2 3.301} - {{} {}} {1 1}} {v(sq) 0 {300 900} user {300 900} {0 0}}}
        ## Shared X Axis on: one X window for the subwindow, the phase's strip in it
        set ::wviewer::sharedx($key) 1
        pcall wviewer::sharedx_toggle $key
        update
        rw_plot $key
        set s [os_strips $key]
        check "OS21 Shared X Axis switched on and the plot button: the phase's strip is there with its row, logarithmic, in the same X window as the plot's other strip" \
            [list [dict get [wviewer::layout_for $key] sharedx] [lmap e $s {lindex $e 0}] [lrange [rw_logs $key] 0 1] [expr {[lindex $s 0 2] eq [lindex $s 1 2]}]] {1 {dbl phlp v(sq)} {1 1} 1}
        os_close $key
    }
    group OS22 {
        set key [os_open os22 [list $R_LP $R_SQ] $::RW_TR]
        rw_plot $key
        pcall wviewer::add_graph $key
        pcall wviewer::add_trace $key 1 v(sq)
        set a [os_axis $key 1 {Log X}]
        set t [os_axes $key 1 {x1 1e-4 x2 1e-3}]
        rw_analyses $key $::RW_AC
        pcall ase::ui::set_plot_dest $key append
        pcall ase::session_update $key [dict replace [ase::session_state $key] outputs [list $R_DBL $R_PH]]
        rw_plot $key
        set s [os_strips $key]
        ## (issue 2071: the dB row of the plot gets a strip of its own too, above
        ## the phase's; the user's strip is one further down)
        check "OS22 a transient in view, the user's strip on Log X with X 1e-4 .. 1e-3 typed; the session then plots its AC analysis under Append: the strips made for the dB row and for the phase show the AC sweep on a logarithmic X (never the decades typed in seconds on the user's strip), and the user's strip keeps what was typed" \
            [list $a $t [rw_cur $key] [lrange $s 1 3]] {1 ok ac {{dbl 1 {2 3.301} - {{} {}} {1 1}} {phlp 1 {2 3.301} - {{} {}} {1 1}} {v(sq) 1 {-4 -3} user {-4 -3} {0 0}}}}
        pcall ase::ui::set_plot_dest $key replace
        os_close $key
    }
    ## THE JOIN OF THE ELEVENTH ROUND (J_VIEW) WITH ISSUE 2142: Graph > `Axes...`
    ## and Graph > `Add Trace...` open on the strip WORKED ON LAST, else on the
    ## last strip. The states of three look cards of the tenth round that type
    ## into `Axes...`, each made with ASE-L's own doors (a run's plot, the plot
    ## button that makes a strip for the phase, Ctrl-R) and the viewer's
    ## (Graph > Add Graph, a right click on a strip's X numbers): where the
    ## form opens in each, so that the cards say when a strip must be picked.
    ## the box `Graph:` of both forms, each opened and closed again
    proc oj_forms {key} {
        set aw [pcall wviewer::axes_dialog $key]
        update
        set a [expr {[winfo exists $aw] ? [list [$aw.graph get] [$aw.graph cget -values]] : "NO FORM: $aw"}]
        catch {wviewer::axes_cancel $key}
        update
        set w [pcall wviewer::add_trace_dialog $key]
        update
        set t [expr {[winfo exists $w] ? [$w.graph get] : "NO FORM: $w"}]
        catch {destroy $w}
        update
        return [list $a $t]
    }
    ## the axis menu of strip gi posted at a pixel of its X numbers, as a right
    ## click there posts it (the popup itself is stood in for: a posted menu
    ## would hold the pointer of the test display)
    proc oj_axis_post {key gi} {
        set drw [rw_drw $key]
        update
        set hit {}
        set W [winfo width $drw] ; set H [winfo height $drw]
        for {set y 1} {$y < $H && $hit eq {}} {incr y 3} {
            for {set x 1} {$x < $W} {incr x 5} {
                if {[wviewer::strip_at_pixel $drw $x $y] != $gi} { continue }
                if {[wviewer::axis_at $drw $gi $x $y] eq {x}} { set hit [list $x $y] ; break }
            }
        }
        if {$hit eq {}} { return NOAXIS }
        rename ::tk_popup ::oj_real_popup
        proc ::tk_popup {args} {}
        set r [pcall wviewer::axis_menu_post $drw {*}$hit]
        rename ::tk_popup {}
        rename ::oj_real_popup ::tk_popup
        catch {wviewer::axis_menu_unpost $key}
        update
        return $r
    }
    group OS23 {
        ## card `look-u-after-a-reload-does-not-draw-a-row-of-another-analysis`:
        ## a run's transient, then the AC analysis and the plot button with an
        ## AC row and a phase: two strips, and no strip worked on since
        set R_ACV {name acv expr vf(lp) plot 1 save 0}
        set key [os_open os23 [list $R_LP $R_PH] $::RW_TR]
        rw_finished $key
        set n0 [llength [rw_gs $key]]
        rw_analyses $key $::RW_AC
        pcall ase::session_update $key [dict replace [ase::session_state $key] outputs [list $R_LP $R_PH $R_ACV]]
        rw_plot $key
        set leg [rw_legend $key]
        set d0 [lindex [pcall wviewer::history_depth $key] 0]
        set f [oj_forms $key]
        set t [os_axes $key 0 {x1 1k x2 100k}]
        set s [os_strips $key]
        check "OS23 (issue 2142 after ASE-L's plot; the card of `u` after a reload) the run's plot made one strip, the plot button with a phase ticked made a second for it; no strip was worked on since: Graph > `Axes...` and Graph > `Add Trace...` open on the LAST strip, the phase's, so the FIRST strip (the rows) is picked in the box `Graph:` before `1k` and `100k` are typed; typed so, the range lands on the first strip alone, one edit to take back" \
            [list $n0 $leg $f $t [lindex $s 0 2] [expr {[lindex $s 1 2] ne [lindex $s 0 2]}] [expr {[lindex [pcall wviewer::history_depth $key] 0] - $d0}]] \
            {1 {{lp acv} phlp} {{1 {0 1}} 1} ok {3 5} 1 1}
        os_close $key
        ## cards `look-a-range-typed-on-your-own-strip-...` and
        ## `look-under-shared-x-a-first-strip-...`: a run's transient, a strip
        ## added by hand, right clicks on the X numbers, a third strip
        set key [os_open os23b [list $R_LP] $::RW_TR]
        rw_finished $key
        pcall wviewer::add_graph $key
        update
        set made [oj_forms $key]
        pcall wviewer::add_trace $key 1 v(sq)
        update
        set p1 [oj_axis_post $key 1]
        set a1 [os_axis $key 1 {Log X}]
        set own [oj_forms $key]
        set p0 [oj_axis_post $key 0]
        set a0 [os_axis $key 0 {Log X}]
        set first [oj_forms $key]
        rw_key $key <Control-Key-r>
        pcall wviewer::add_graph $key
        update
        set third [oj_forms $key]
        set t [os_axes $key 1 {x1 1n x2 10n}]
        set s [os_strips $key]
        check "OS23 (the cards of a range typed on your own strip, and of Shared X) after a run's plot: Graph > `Add Graph` and both forms open on the strip just added (`1`); a right click on the X numbers of that strip, `Log X`, and `Axes...` opens on it with no pick (`1`); a right click on the X numbers of the FIRST strip, `Log X`, and `Axes...` opens on the first (`0`) with no pick; after a Ctrl-R and a third strip by Graph > `Add Graph` both forms open on the strip just added (`2`), so the SECOND strip is picked in the box before a range is typed for it, and typed so it lands there" \
            [list $made $p1 $a1 $own $p0 $a0 $first $third $t [lindex $s 1 4] [lindex $s 2 4]] \
            {{{1 {0 1}} 1} 1 1 {{1 {0 1}} 1} 1 1 {{0 {0 1}} 0} {{2 {0 1 2}} 2} ok {-9 -8} {{} {}}}
        check "OS23 no background error" $::rw_bg {}
        os_close $key
    }
} else {
    puts "skip: OS3, OS9, OS10, OS11, OS16, OS17, OS18, OS21, OS22, OS23 and the New Win half of OS13 need a display (the real viewer: the Y window drawn, a real Ctrl-R, u and U, a new tab, a strip added by hand, Shared X, the axis menu and Graph > Axes)"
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
