# tests/headless/test_unit_own_strip_2071.tcl -- issue 2071: in single-plot
# mode every unit the viewer knows gets a strip of its own: the rows with no
# unit, the dB rows, the phases in degrees.
#
# The user's card (`db-row-shares-the-strip-of-the-voltages-and-stretches-
# their-axis`, answered `unit`): "Every unit its own strip in single-plot mode.
# Volts, dB and degrees each on a strip; for a bench of mixed rows that comes
# close to multi-plot mode."
#
# Issue    doc/claude/issues/2071-*.md
# Code     src/ase_window.tcl ase::ui::plot_apart, ase::ui::plot_apart_append
#          src/wave_viewer.tcl wviewer::auto_plot_strips, wviewer::apart_site,
#          wviewer::apart_kinds, wviewer::strip_unit
# Fixture  tests/headless/ase_rows_lib.tcl (its header)
#
# Bands (both arms unless said)
#   S2071-1  the marks of the rows, the order of the kinds, the unit of a strip
#   S2071-2  two signals, a dB row and a phase: three strips, in that order;
#            (display) the signals keep the scale they have without the dB row
#   S2071-3  a second plot and a finished run's plot: the same strips
#   S2071-4  the dB row unticked and ticked again; no empty band
#   S2071-5  dB and phase with no other row; dB rows alone; two dB rows
#   S2071-6  multi-plot mode: one strip a row, as before
#   S2071-7  a layout of before (one strip of every kind): the next plot lays
#            the three strips out
#   S2071-8  the destination New SubWin
#   S2071-9  the destination Append: a strip a kind, the dB strip above the
#            phase's; once more: no new strip; into an empty viewer
#   S2071-10 Replace, Append, Replace: one strip a kind and none empty
#   S2071-11 multi-plot mode and back: the target is the first strip
#   S2071-12 a dB row over a transient: its own strip, found again by Append
#   S2071-13 (display) the follow of issue 1987 with the three strips
#   S2071-14 (display) Shared X: three strips in one X window
#   S2071-15 (display) u and U walk the hand list
#   S2071-16 (display) a row with no unit that the viewer refuses readies no
#            strip
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_unit_own_strip_2071
#   tests/headless/run_suites.sh test_unit_own_strip_2071

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
set scratch [test_scratch unit_own_strip_2071]

set R_LP   {name lp expr lp plot 1 save 0}
set R_DIV  {name div expr div plot 1 save 0}
set R_PH   {name phlp expr ph(lp) plot 1 save 0}
set R_DBL  {name dbl expr db(vf(lp)) plot 1 save 0}
set R_DBD  {name dbd expr db(vf(div)) plot 1 save 0}
set R_DBT  {name dbt expr db(vt(sq)) plot 1 save 0}
set R_SQ   {name sq expr sq plot 1 save 0}

## a session whose viewer is up: the real one with a display, the model without
proc uo_open {sub outs an} {
    set key [rw_session $sub $outs $an]
    if {$::GUI} { rw_window $key } else { rw_stub }
    return $key
}
proc uo_close {key} {
    if {$::GUI} {
        catch {wviewer::close $key}
        catch {ase::ui::close $key}
        update
    } else { rw_unstub $key }
    catch {ase::session_close $key}
}
proc uo_outs {key outs} {
    pcall ase::session_update $key [dict replace [ase::session_state $key] outputs $outs]
}
proc uo_marks {key} { return [lmap G [rw_gs $key] {list [wviewer::dget $G auto 0] [wviewer::dget $G own 0]}] }

group S2071-1 {
    check "S2071-1 the marks: a signal 0, a phase 1, a dB row 2 in every spelling the viewer is handed (the Calculator's postfix, an infix call); what is computed FROM a dB value is no dB row (a dB row had no mark and stood with the signals)" \
        [pcall ase::ui::plot_apart {v(lp) ph(lp) {v(lp) abs() db20()} db(v(lp)) {v(lp) log10() 20 *} {v(lp) db20() deriv()} lp}] \
        {0 1 2 2 2 0 0}
    check "S2071-1 the kinds of a batch, each once, in the order their strips stand in: no unit, dB, degrees" \
        [list [pcall wviewer::apart_kinds {0 1 2 0 1}] [pcall wviewer::apart_kinds {1 2}] [pcall wviewer::apart_kinds {1 1}] \
              [pcall wviewer::apart_kinds {0 0}] [pcall wviewer::apart_kinds {}]] \
        {{0 2 1} {2 1} 1 0 {}}
    check "S2071-1 the unit a strip reads: the unit its model carries; else the one unit every waveform on it is in by its text; none for an empty strip and for a strip of two kinds" \
        [list [pcall wviewer::strip_unit {traces {{expr v(a)}} yunit dB}] \
              [pcall wviewer::strip_unit {traces {{expr {v(a) db20()}} {expr db(v(b))}}}] \
              [pcall wviewer::strip_unit {traces {{expr ph(a)}}}] \
              [pcall wviewer::strip_unit {traces {{expr v(a)} {expr {v(a) db20()}}}}] \
              [pcall wviewer::strip_unit {traces {}}] [pcall wviewer::strip_unit {traces {{expr v(a)}}}]] \
        {dB dB deg {} {} {}}
}

group S2071-2 {
    set key [uo_open s2 [list $R_LP $R_PH $R_DBL $R_DIV] $::RW_AC]
    rw_plot $key
    check "S2071-2 the AC plot of two signals, a dB row and a phase row, single-plot mode: THREE strips, the two signals in the first, the dB row under them, the phase last (the dB row stood on the signals' strip: two strips)" \
        [list [pcall wviewer::plot_mode $key] [rw_legend $key]] {single {{lp div} dbl phlp}}
    check "S2071-2 the dB strip reads `dB`, the phase strip `deg`, the strip of the signals no unit; all three are strips of ASE-L's own plot" \
        [list [rw_units $key] [uo_marks $key]] {{- dB deg} {{1 1} {1 1} {1 1}}}
    # S2071-3
    rw_plot $key
    check "S2071-3 the plot button once more: the same three strips with the same rows; no strip is added and no row doubled" \
        [rw_legend $key] {{lp div} dbl phlp}
    rw_finished $key
    check "S2071-3 ...and after a finished run's own plot" [rw_legend $key] {{lp div} dbl phlp}
    # S2071-4
    rw_row_set $key dbl plot 0
    rw_plot $key
    check "S2071-4 the dB row unticked and the plot button: the strips of the signals and of the phase; the dB strip is gone and leaves no empty band" \
        [list [rw_legend $key] [rw_units $key]] {{{lp div} phlp} {- deg}}
    if {$GUI} { set ::uo_yref [rw_y $key 0] }
    rw_row_set $key dbl plot 1
    rw_plot $key
    check "S2071-4 ...ticked again: the three strips again, in their order" \
        [list [rw_legend $key] [rw_units $key]] {{{lp div} dbl phlp} {- dB deg}}
    if {$GUI} {
        check "S2071-2 (display) THE SIGNALS KEEP THEIR SCALE: the Y window drawn on their strip with the dB row plotted is the one drawn without it (it was stretched to hold the decibels)" \
            [list [rw_y $key 0] [expr {[rw_y $key 0] eq $::uo_yref}]] [list $::uo_yref 1]
        xschem new_schematic switch [rw_drw $key]
        set xs {}
        for {set i 0} {$i < 3} {incr i} { lappend xs [list [format %.4g [xschem getprop rect 2 $i x1]] [format %.4g [xschem getprop rect 2 $i x2]]] }
        check "S2071-2 (display) the three strips are on the logarithmic frequency axis and show one same X window" \
            [list [rw_logs $key] [llength [lsort -unique $xs]]] {{1 1 1} 1}
    }
    uo_close $key
}

group S2071-5 {
    set key [uo_open s5 [list $R_PH $R_DBL] $::RW_AC]
    rw_plot $key
    check "S2071-5 a dB row and a phase row with no other row: two strips, the dB row above the phase whatever the rows' order" \
        [list [rw_legend $key] [rw_units $key]] {{dbl phlp} {dB deg}}
    uo_outs $key [list $R_DBL $R_DBD]
    rw_plot $key
    check "S2071-5 two dB rows alone: ONE strip, in `dB` (rows of one kind share their strip, and the phase's strip is gone)" \
        [list [rw_legend $key] [rw_units $key]] {{{dbl dbd}} dB}
    uo_outs $key [list $R_LP $R_DBL $R_DBD]
    rw_plot $key
    check "S2071-5 a signal and two dB rows: the signal on its strip, the two dB rows sharing the strip under it" \
        [list [rw_legend $key] [rw_units $key]] {{lp {dbl dbd}} {- dB}}
    uo_outs $key [list $R_LP $R_DIV]
    rw_plot $key
    check "S2071-5 signals alone: one strip, as before" [rw_legend $key] {{lp div}}
    uo_close $key
}

group S2071-6 {
    set key [uo_open s6 [list $R_LP $R_DBL $R_PH] $::RW_AC]
    if {$GUI} { pcall wviewer::open $key ; rw_ready $key } else { pcall wviewer::open $key }
    pcall wviewer::set_plot_mode multi $key
    rw_plot $key
    check "S2071-6 multi-plot mode: one strip a row, the last row on top, as before" \
        [list [pcall wviewer::plot_mode $key] [rw_legend $key] [rw_units $key]] {multi {phlp dbl lp} {deg dB -}}
    uo_close $key
}

group S2071-11 {
    ## single-plot mode, multi-plot mode, single-plot mode again, a plot in each
    set key [uo_open s11 [list $R_LP $R_DIV $R_DBL $R_PH] $::RW_AC]
    rw_plot $key
    set t0 [pcall wviewer::target_index $key]
    pcall wviewer::set_plot_mode multi $key
    rw_plot $key
    set tm [pcall wviewer::target_index $key]
    pcall wviewer::set_plot_mode single $key
    rw_plot $key
    check "S2071-11 a plot in single-plot mode, one in multi-plot mode, one in single-plot mode again: the three strips in their order again, and the TARGET is the first strip, the signals', as after the first plot, not the dB strip (where multi-plot mode had left it) nor the phase's" \
        [list $t0 $tm [pcall wviewer::plot_mode $key] [rw_legend $key] [rw_units $key] [pcall wviewer::target_index $key]] {0 1 single {{lp div} dbl phlp} {- dB deg} 0}
    uo_close $key
    ## a FIRST plot made in multi-plot mode (as many rows as kinds: no strip
    ## goes when single-plot mode comes back), then single-plot mode
    foreach {tag outs leg} [list three [list $R_LP $R_DBL $R_PH] {lp dbl phlp} two [list $R_LP $R_PH] {lp phlp}] {
        set key [uo_open s11$tag $outs $::RW_AC]
        if {$GUI} { pcall wviewer::open $key ; rw_ready $key } else { pcall wviewer::open $key }
        pcall wviewer::set_plot_mode multi $key
        rw_plot $key
        set tm [pcall wviewer::target_index $key]
        pcall wviewer::set_plot_mode single $key
        rw_plot $key
        check "S2071-11 a first plot made in multi-plot mode ($tag rows, one of each kind: the target is the bottom strip, the first row's), then single-plot mode and a plot: the target is the FIRST strip, the row's with no unit, not the strip that has become the phase's (it was left on the phase's strip, where the next plot under Append would have put the rows with no unit)" \
            [list [expr {$tm == [llength $outs] - 1}] [rw_legend $key] [pcall wviewer::target_index $key]] [list 1 $leg 0]
        uo_close $key
    }
    ## ...and a dB strip the user made the target stays the target
    set key [uo_open s11u [list $R_LP $R_DBL $R_PH] $::RW_AC]
    rw_plot $key
    set st [pcall wviewer::set_target_strip 1 $key]
    rw_plot $key
    check "S2071-11 the dB strip made the target by the user, then the plot button: the target stays on the dB strip (the strip read `dB` before the plot)" \
        [list [rw_legend $key] [pcall wviewer::target_index $key]] {{lp dbl phlp} 1}
    uo_close $key
}

group S2071-7 {
    set key [uo_open s7 [list $R_LP $R_DIV $R_DBL $R_PH] $::RW_AC]
    ## the layout of before: the plot made with every row standing together
    rename ::ase::ui::plot_apart ::uo_apart_orig
    proc ::ase::ui::plot_apart {exs args} { return {} }
    rw_plot $key
    rename ::ase::ui::plot_apart {}
    rename ::uo_apart_orig ::ase::ui::plot_apart
    check "S2071-7 fixture: a layout as a state saved earlier holds it, ONE strip with the two signals, the dB row and the phase" \
        [rw_legend $key] {{lp div dbl phlp}}
    rw_plot $key
    check "S2071-7 the next plot on that layout: the signals stay in the strip they were in, the dB row and the phase each go to a strip of their own under it" \
        [list [rw_legend $key] [rw_units $key]] {{{lp div} dbl phlp} {- dB deg}}
    uo_close $key
}

group S2071-8 {
    set key [uo_open s8 [list $R_LP $R_DBL $R_PH] $::RW_AC]
    rw_plot $key
    pcall ase::ui::set_plot_dest $key newsubwin
    rw_plot $key
    check "S2071-8 the destination New SubWin: the plot before stays as it is, and the new subwindow holds the three strips of this plot" \
        [list [pcall ase::plot_dest_of [ase::session_state $key]] [rw_legend $key]] {newsubwin {lp dbl phlp lp dbl phlp}}
    pcall ase::ui::set_plot_dest $key replace
    uo_close $key
}

group S2071-9 {
    set key [uo_open s9 [list $R_LP $R_DIV] $::RW_AC]
    rw_plot $key
    if {$GUI} { set y9 [rw_y $key 0] }
    pcall ase::ui::set_plot_dest $key append
    uo_outs $key [list $R_PH $R_LP $R_DBL]
    rw_plot $key
    check "S2071-9 the destination Append, the target strip holding the two signals of the plot before: the signal row is added to the target strip, the dB row goes to a NEW strip right under it, in `dB`, and the phase to a new strip under that, in `deg` (the dB row joined the target strip)" \
        [list [pcall ase::plot_dest_of [ase::session_state $key]] [rw_legend $key] [rw_units $key] [pcall wviewer::target_index $key] [uo_marks $key]] \
        {append {{lp div lp} dbl phlp} {- dB deg} 0 {{1 1} {1 1} {1 1}}}
    if {$GUI} {
        check "S2071-9 (display) ...the signals keep their scale (the Y window of their strip is the one drawn before the append), and the three strips are on the logarithmic X" \
            [list [expr {[rw_y $key 0] eq $y9}] [rw_logs $key]] {1 {1 1 1}}
    }
    rw_plot $key
    check "S2071-9 ...Append once more: each row is added to the strip of its kind; no fourth strip is made" \
        [list [rw_legend $key] [rw_units $key]] {{{lp div lp lp} {dbl dbl} {phlp phlp}} {- dB deg}}
    uo_outs $key [list $R_DBD]
    rw_plot $key
    check "S2071-9 ...a dB row alone under Append: to the strip in `dB`, not to the target strip of the signals" \
        [list [rw_legend $key] [rw_units $key]] {{{lp div lp lp} {dbl dbl dbd} {phlp phlp}} {- dB deg}}
    pcall ase::ui::set_plot_dest $key replace
    uo_close $key
    ## into an empty viewer: the strip that is empty takes the first kind
    set key [uo_open s9b [list $R_PH $R_LP $R_DBL] $::RW_AC]
    pcall ase::ui::set_plot_dest $key append
    rw_plot $key
    check "S2071-9 Append of a signal, a dB row and a phase into an empty viewer: the empty strip takes the signal, and the dB row and the phase get a strip each under it (all three landed on the one strip)" \
        [list [rw_legend $key] [rw_units $key]] {{lp dbl phlp} {- dB deg}}
    pcall ase::ui::set_plot_dest $key replace
    uo_close $key
    set key [uo_open s9c [list $R_PH $R_DBL] $::RW_AC]
    pcall ase::ui::set_plot_dest $key append
    rw_plot $key
    rw_plot $key
    check "S2071-9 Append of a dB row and a phase into an empty viewer, twice: the empty strip takes the dB row and the phase a strip under it; the second plot adds to those two" \
        [list [rw_legend $key] [rw_units $key]] {{{dbl dbl} {phlp phlp}} {dB deg}}
    pcall ase::ui::set_plot_dest $key replace
    uo_close $key
    check "S2071-9 the marks change nothing where the batch is of signals alone, or its count is not the strips' (pure: the viewer's answer is handed back)" \
        [list [pcall ase::ui::plot_apart_append no/such {3 3 3} {0 0 0}] [pcall ase::ui::plot_apart_append no/such {3 3} {0 2 1}]] {{3 3 3} {3 3}}
}

group S2071-10 {
    set key [uo_open s10 [list $R_LP $R_DIV] $::RW_AC]
    rw_plot $key
    pcall ase::ui::set_plot_dest $key append
    uo_outs $key [list $R_DIV $R_DBL $R_PH]
    rw_plot $key
    pcall ase::ui::set_plot_dest $key replace
    rw_plot $key
    check "S2071-10 Replace, Append with a dB row and a phase, Replace: one strip a kind and NO EMPTY STRIP; the target is the first" \
        [list [rw_legend $key] [rw_units $key] [pcall wviewer::target_index $key]] {{div dbl phlp} {- dB deg} 0}
    uo_outs $key [list $R_DIV]
    rw_plot $key
    check "S2071-10 ...and with the dB row and the phase gone: one strip" [rw_legend $key] {div}
    uo_close $key
}

group S2071-12 {
    set key [uo_open s12 [list $R_SQ $R_DBT] $::RW_TR]
    rw_plot $key
    check "S2071-12 a dB row over a transient beside a signal: a strip of its own (the strip carries no unit there: the unit on the axis is the AC result's rule)" \
        [list [rw_legend $key] [rw_units $key]] {{sq dbt} {- -}}
    pcall ase::ui::set_plot_dest $key append
    rw_plot $key
    check "S2071-12 ...Append of the same rows: the dB row lands on the strip of the dB row of before, told by its waveforms; no third strip" \
        [rw_legend $key] {{sq sq} {dbt dbt}}
    pcall ase::ui::set_plot_dest $key replace
    uo_close $key
}

if {$GUI} {
    group S2071-13 {
        set key [uo_open s13 [list $R_LP $R_DBL $R_PH] $::RW_AC]
        rw_plot $key
        check "S2071-13 fixture: the AC plot on three logarithmic strips" [list [rw_cur $key] [rw_logs $key] [rw_legend $key]] {ac {1 1 1} {lp dbl phlp}}
        rw_select $key $::rw_raw tran lastrun
        set had [rw_key $key <Control-Key-r>]
        check "S2071-13 Results > Select of the run's transient and Ctrl-R in the viewer: ALL THREE strips take the linear X of the transient (the follow of issue 1987)" \
            [list $had [rw_cur $key] [rw_logs $key] [rw_legend $key]] {1 tran {0 0 0} {lp dbl phlp}}
        rw_select $key $::rw_raw ac lastrun
        rw_key $key <Control-Key-r>
        check "S2071-13 ...Select of its AC analysis and Ctrl-R: all three logarithmic again, each with its unit" \
            [list [rw_cur $key] [rw_logs $key] [rw_units $key]] {ac {1 1 1} {- dB deg}}
        uo_close $key
    }
    group S2071-14 {
        set key [uo_open s14 [list $R_LP $R_DBL $R_PH] $::RW_AC]
        rw_plot $key
        set ::wviewer::sharedx($key) 1
        pcall wviewer::sharedx_toggle $key
        update
        rw_plot $key
        xschem new_schematic switch [rw_drw $key]
        set xs {}
        for {set i 0} {$i < 3} {incr i} { lappend xs [list [format %.4g [xschem getprop rect 2 $i x1]] [format %.4g [xschem getprop rect 2 $i x2]]] }
        check "S2071-14 Shared X switched on and the plot button: the three strips with their rows and units, all on the logarithmic X in one same window" \
            [list [dict get [wviewer::layout_for $key] sharedx] [rw_legend $key] [rw_units $key] [rw_logs $key] [llength [lsort -unique $xs]]] {1 {lp dbl phlp} {- dB deg} {1 1 1} 1}
        uo_close $key
    }
    group S2071-15 {
        set key [uo_open s15 [list $R_LP $R_DIV] $::RW_AC]
        rw_plot $key
        uo_outs $key [list $R_LP $R_DIV $R_DBL $R_PH]
        rw_plot $key
        set walk [list [rw_legend $key]]
        for {set i 0} {$i < 6} {incr i} {
            rw_key $key <Key-u>
            set l [rw_legend $key]
            if {$l eq [lindex $walk end]} { break }
            lappend walk $l
        }
        check "S2071-15 a plot of the two signals, then a plot with a dB row and a phase added; u in the viewer until nothing changes walks: the three strips, then the one strip of the plot before, where it ends (ONE step for the plot that made the two strips)" \
            $walk {{{lp div} dbl phlp} {{lp div}}}
        set back [list [rw_legend $key]]
        for {set i 0} {$i < 6} {incr i} {
            rw_key $key <Key-U>
            set l [rw_legend $key]
            if {$l eq [lindex $back end]} { break }
            lappend back $l
        }
        check "S2071-15 ...and U until nothing changes walks back up to the three strips, each with its unit" \
            [list $back [rw_units $key]] {{{{lp div}} {{lp div} dbl phlp}} {- dB deg}}
        uo_close $key
    }
    group S2071-16 {
        set R_NO {name gain15 expr nosuchgain plot 1 save 0}
        set key [uo_open s16 [list $R_NO $R_DBL $R_PH] $::RW_AC]
        rw_hush
        rw_plot $key
        check "S2071-16 a row with no unit that the viewer refuses (a bare name the results lack) beside a dB row and a phase: NO strip is readied for it: two strips, the dB row's and the phase's, and the row's line is said once (with the phase alone beside it an empty strip stood above the phase's)" \
            [list [rw_legend $key] [rw_units $key] [llength [rw_said {ase: cannot auto-plot 'gain15' (nosuchgain): unknown token*}]]] {{dbl phlp} {dB deg} 1}
        uo_outs $key [list $R_NO $R_PH]
        rw_hush
        rw_plot $key
        check "S2071-16 ...the refused row and a phase alone: ONE strip, the phase's" \
            [list [rw_legend $key] [rw_units $key] [llength [rw_said {ase: cannot auto-plot 'gain15'*}]]] {phlp deg 1}
        uo_outs $key [list $R_NO $R_LP $R_DBL]
        rw_plot $key
        check "S2071-16 ...and with a signal that is drawn among the rows with no unit: the signal's strip and the dB row's, as ever" \
            [list [rw_legend $key] [rw_units $key]] {{lp dbl} {- dB}}
        uo_close $key
    }
} else {
    puts "skip: S2071-13, S2071-14, S2071-15, S2071-16 and the display rows of S2071-2 and S2071-9 need a display (the real viewer: the Y window drawn, a real Ctrl-R, Shared X, u and U)"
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
