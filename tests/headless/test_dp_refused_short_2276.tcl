# tests/headless/test_dp_refused_short_2276.tcl -- issue 2276: (1) a Direct
# Plot that is refused BEFORE the read says so where the designer looks: a
# short form over the session's status bar and on the Waveforms window's
# status row, beside its line in the Command window; (2) a saved result noted
# `noise` whose file holds no spectrum says its cause at a Direct Plot, once.
#
# The card (`a-direct-plot-that-is-refused-says-so-in-the-command-window-alone`,
# answered `build`): "A short form at the refusal, where you look; and the
# noise result with no spectrum says its cause".
#
# Issue    doc/claude/issues/2276-*.md (issues 2210, 2236 and 2147 before it)
# Code     src/ase_window.tcl ase::ui::dp_refused_short,
#          ase::ui::dp_refused_short_words, ase::ui::dp_nospectrum_words,
#          ase::ui::dp_finish
# Fixture  tests/headless/ase_rows_lib.tcl, tests/headless/wave_sentences_lib.tcl,
#          tests/headless/data/dcnoise_stock_ngspice_2147.raw
#
# Bands (both arms)
#   K2276-A  the words; a session that shows the operating point alone: the
#            refusal's line and the short form on record, nothing raised; the
#            cause's sentence and where it is not said
# Bands (display arm only)
#   K2276-1  nets over the run's own noise result: refused before the read, the
#            line, the short form in both places, the viewer as it was; it
#            goes at a Direct Plot that draws, at the plot button, at the next
#            run's start; the Waveforms window 683 pixels wide
#   K2276-2  a saved sweep in view and the last run read as noise: the same
#   K2276-3  the operating point alone, with the session window: the short
#            form over its status bar, in view; no Waveforms window is opened
#   K2276-4  a saved result noted `noise` with no spectrum: the cause, once;
#            its cure followed; a result that holds a spectrum is not told it
#   K2276-5  a refusal AFTER the read (a net the result does not hold): as it
#            was, no short form
#   K2276-6  where issue 2236's short form stands (`Selected result not
#            read`), it stays at a Direct Plot refused before the read
#   K2276-7  the third place: the status line of the
#            schematic window that holds the design; it is polite (the last
#            pass): a line that window still holds is left standing
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_dp_refused_short_2276
#   tests/headless/run_suites.sh test_dp_refused_short_2276
#   tests/headless/run_suites.sh --logdir test_dp_refused_short_2276

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
source [file join [file dirname [info script]] wave_sentences_lib.tcl]
set scratch [test_scratch dp_refused_short_2276]

set D [file join [file dirname [info script]] data]
set F_DCNZ [file join $D dcnoise_stock_ngspice_2147.raw]
set NZ     {type noise enabled 1 out v(out) insrc V1 sweep dec points 10 start 1 stop 1e6}
set A_OFF  {{type op enabled 0} {type dc enabled 0} {type ac enabled 0 start 1 stop 1e6 points 5} {type tran enabled 0 stop 10m step 100u}}
set A_DC   [lreplace $A_OFF 1 1 {type dc enabled 1}]
set A_DCNZ [concat $A_DC [list $NZ]]
set A_OP   [lreplace $A_OFF 0 0 {type op enabled 1}]
set R_ON   {name on expr onoise_spectrum plot 1 save 0}
set R_O    {name o expr v(out) plot 1 save 0}
set R_LP   {name lp expr lp plot 1 save 0}
set DPS    {Direct Plot: nothing plotted; see the Command window}
set UNK    {(not an operator/function, number or raw variable)}
set OPLINE "ase: op results have no sweep — nothing to plot"
set SRNR   {Selected result not read; see the Command window}
## the window the editor starts on and its status label (band K2276-7), taken
## before any other window is made
set ::ds_main [pcall xschem get current_win_path]
set ::ds_lbl  "[pcall xschem get top_path].statusbar.1"
## THE ONE HELPER THAT RENAMES: both paths inside this suite's own scratch
## folder, or an error
proc ds_in {p} {
    set root [file normalize $::scratch]
    set n [file normalize $p]
    if {$p eq {} || $::scratch eq {} || [string first $root/ $n] != 0} {
        error "ds_in: `$p` is not inside this suite's scratch folder"
    }
    return $n
}
proc ds_mv {a b} { file rename [ds_in $a] [ds_in $b] }
proc ds_cause {name} {
    return "ase: Direct Plot — nothing was read from the selected result '$name': it is noted noise and its file holds no noise spectrum, so the signals were looked for in what the Waveform Viewer showed. Pick a result that holds them in Results > Select, then make the Direct Plot again"
}
## the short form on record for the session ({} for none)
proc ds_rec {key} {
    if {![info exists ::ase::ui::plotwhy($key)]} { return {} }
    return $::ase::ui::plotwhy($key)
}
## the results file of the session written anew from a fixture
proc ds_file {key f} { file copy -force $f $::rw_raw ; ws_results $key }
## a Direct Plot of `sigs`, as the mode's end calls it
proc ds_dp {key sigs} {
    set r [pcall ase::ui::dp_finish $key $sigs]
    catch {update}
    return $r
}

group K2276-A {
    check "K2276-A the words of the short form (ase::ui::dp_refused_short_words), as the one way a short form goes up ends them" \
        "[pcall ase::ui::dp_refused_short_words]; see the Command window" $DPS
    ## the operating point alone
    set key [rw_session a1 [list $R_LP] $A_OP]
    rw_hush
    set e [catch {ase::ui::dp_finish $key {v(lp)}} r]
    check "K2276-A A SESSION THAT SHOWS THE OPERATING POINT ALONE, a Direct Plot: nothing is raised, the answer is 0, the refusal's line is said as before, and the short form is on record for the two status places (the line was all there was)" \
        [list $e $r $::rw_said [ds_rec $key]] [list 0 0 [list $OPLINE] $DPS]
    pcall ase::ui::set_status $key running
    check "K2276-A ...it goes at the next run's start, by the one rule of the short forms" [ds_rec $key] {}
    catch {ase::session_close $key}
    ## the cause's sentence: a saved result noted `noise` whose file holds no spectrum
    set key [rw_session a2 [list $R_O $R_ON] $A_DCNZ]
    ws_totals_file $::rw_raw ; ws_results $key
    set ftot [rw_save_as $key tot]
    ds_file $key $F_DCNZ
    set fnzs [rw_save_as $key nzs]
    set none [pcall ase::ui::dp_nospectrum_words $key $ftot]
    rw_select $key $ftot noise saved
    set w1 [pcall ase::ui::dp_nospectrum_words $key $ftot]
    set w2 [pcall ase::ui::dp_nospectrum_words $key $::rw_raw]
    rw_select $key $fnzs noise saved
    set w4 [pcall ase::ui::dp_nospectrum_words $key $fnzs]
    rw_select $key $::rw_raw noise lastrun
    set w5 [pcall ase::ui::dp_nospectrum_words $key $::rw_raw]
    check "K2276-A THE CAUSE'S SENTENCE (ase::ui::dp_nospectrum_words): nothing with the last run in view; the saved result `tot` (the totals alone) selected as noise: the sentence, by the result's name; nothing for another file than the one the selection names; nothing for a saved result noted noise whose file HOLDS a spectrum; nothing for the last run noted noise" \
        [list $none $w1 $w2 $w4 $w5] [list {} [ds_cause tot] {} {} {}]
    catch {ase::session_close $key}
}

if {$GUI} {
    ## the two places a short form stands in: over the session's status bar and
    ## on the Waveforms window's status row; waited for `want` with a bound
    proc ds_both {key want} {
        set got {}
        for {set i 0} {$i < 150} {incr i} {
            update
            set t {}
            catch {set t [[wviewer::window_for $key].wvstatus.l cget -text]}
            regexp {^Plot: \S+\s*(.*)$} $t -> t
            set got [list [pcall ase::ui::status_why_up $key] [string trim $t]]
            if {$got eq [list $want $want]} { break }
            after 20
        }
        return $got
    }
    ## the line over the session's status bar alone (no Waveforms window)
    proc ds_bar {key want} {
        set got {}
        for {set i 0} {$i < 150} {incr i} {
            update
            set got [pcall ase::ui::status_why_up $key]
            if {$got eq $want} { break }
            after 20
        }
        return $got
    }
    ## is the line over the status bar drawn, inside its window and on the screen?
    proc ds_bar_seen {key} {
        set w [ase::ui::window_for $key].why
        for {set i 0} {$i < 150} {incr i} {
            update
            if {[winfo exists $w] && [winfo ismapped $w]} { break }
            after 20
        }
        if {![winfo exists $w] || ![winfo ismapped $w]} { return unmapped }
        set top [winfo toplevel $w]
        set y1 [winfo rooty $w] ; set y2 [expr {$y1 + [winfo height $w]}]
        set x1 [winfo rootx $w] ; set x2 [expr {$x1 + [winfo width $w]}]
        if {$y1 < [winfo rooty $top] || $y2 > [winfo rooty $top] + [winfo height $top]} { return outside-window }
        if {$x1 < 0 || $y1 < 0 || $y2 > [winfo screenheight .] || $x1 >= [winfo screenwidth .]} { return off-screen }
        return seen
    }
    ## what the viewer shows: the analysis in view and the legends
    proc ds_view {key} { return [list [rw_cur $key] [rw_legend $key]] }
    proc ds_undo {key} { if {[catch {llength $::wviewer::undo_hist($key)} n]} { return 0 } ; return $n }
    proc ds_saved_row {key name} {
        foreach e [pcall ase::ui::rsel_saved_rows $key] { if {[wviewer::dget $e name {}] eq $name} { return $e } }
        return {}
    }

    group K2276-1 {
        set key [rw_session g1 [list $R_O $R_ON] $A_DCNZ]
        rw_window $key
        ds_file $key $F_DCNZ
        rw_finished $key
        set v0 [ds_view $key]
        set u0 [ds_undo $key]
        set b0 [ds_both $key {}]
        rw_hush
        set r1 [ds_dp $key {v(out)}]
        set s1 [rw_said {ase: cannot plot 'v(out)': unknown token 'v(out)' *}]
        check "K2276-1 NETS OVER THE RUN'S OWN NOISE RESULT, A DIRECT PLOT REFUSED BEFORE THE READ: the viewer shows noise and neither status place says anything; the Direct Plot answers 0 and says its one line in the Command window, as before; THE SHORT FORM STANDS OVER THE SESSION'S STATUS BAR AND ON THE WAVEFORMS WINDOW'S ROW (nothing in view said the refusal); the line over the status bar is drawn inside its window; the viewer is as it was (what it shows, its legends, its undo steps)" \
            [list [lindex $v0 0] $b0 $r1 [llength $s1] [llength $::rw_said] [ds_both $key $DPS] [ds_bar_seen $key] [expr {[ds_view $key] eq $v0}] [expr {[ds_undo $key] == $u0}]] \
            [list noise {{} {}} 0 1 1 [list $DPS $DPS] seen 1 1]
        rw_hush
        set r2 [ds_dp $key [list v(out) i(v1)]]
        check "K2276-1 ...two signals refused at the next press: one line a signal, and the one short form in both places" \
            [list $r2 [llength [rw_said {ase: cannot plot *}]] [ds_both $key $DPS]] [list 0 2 [list $DPS $DPS]]
        ## it goes by the one rule: a Direct Plot that draws
        rw_hush
        set r3 [ds_dp $key {onoise_spectrum}]
        check "K2276-1 ...IT GOES AT A DIRECT PLOT THAT DRAWS (a spectrum of the result): the answer is 1 and both places are clear" \
            [list $r3 [ds_both $key {}]] {1 {{} {}}}
        ## ...the plot button
        ds_dp $key {v(out)}
        set up1 [ds_both $key $DPS]
        rw_plot $key
        check "K2276-1 ...AT THE PLOT BUTTON: up again after a refused Direct Plot, and gone from both places at the next plot" \
            [list $up1 [ds_both $key {}]] [list [list $DPS $DPS] {{} {}}]
        ## ...the next run's start
        ds_dp $key {v(out)}
        set up2 [ds_both $key $DPS]
        pcall ase::ui::set_status $key running
        check "K2276-1 ...AND AT THE NEXT RUN'S START" [list $up2 [ds_both $key {}]] [list [list $DPS $DPS] {{} {}}]
        pcall ase::ui::set_status $key ok
        ## the width a Waveforms window opens with on a 1366 pixel screen
        set w [rw_width $key 683]
        ds_dp $key {v(out)}
        set both [ds_both $key $DPS]
        set lab [wviewer::window_for $key].wvstatus.l
        set txt [$lab cget -text]
        set need [expr {[font measure [$lab cget -font] $txt] + [winfo reqwidth $lab] - [font measure [$lab cget -font] [$lab cget -text]]}]
        check "K2276-1 THE WAVEFORMS WINDOW 683 PIXELS WIDE (as it opens on a 1366 pixel screen): the short form is on the row, and the row's text fits the label it is in" \
            [list $w $both [expr {$need <= [winfo width $lab]}]] [list 683 [list $DPS $DPS] 1]
        check "K2276-1 no background error" $::rw_bg {}
        ws_close $key
    }
    group K2276-2 {
        ## a DC sweep alone, saved; then noise beside it and the spectrum's row
        ## ticked: the last run shows noise; the saved sweep brought in view
        set key [rw_session g2 [list $R_O [dict replace $R_ON plot 0]] $A_DC]
        rw_window $key
        ds_file $key $F_DCNZ
        rw_finished $key
        rw_save_as $key dcs
        rw_analyses $key $A_DCNZ
        rw_row_set $key on plot 1
        rw_finished $key
        set row [ds_saved_row $key dcs]
        rw_select $key [wviewer::dget $row path {}] [wviewer::dget $row type {}] saved
        rw_plot $key
        set c1 [rw_cur $key]
        ## the last run selected again (noted `op`: its analysis is the session's)
        rw_select $key $::rw_raw op lastrun
        set v1 [ds_view $key]
        rw_hush
        set r [ds_dp $key [list v(out) v(in)]]
        check "K2276-2 A SAVED SWEEP IN VIEW AND THE LAST RUN READ AS NOISE, a Direct Plot of two nets: refused before the read (the viewer stays on the saved sweep, issue 2210), one line a signal, and the short form in both places" \
            [list $c1 $r [llength [rw_said {ase: cannot plot *}]] [expr {[ds_view $key] eq $v1}] [ds_both $key $DPS]] \
            [list dc 0 2 1 [list $DPS $DPS]]
        check "K2276-2 no background error" $::rw_bg {}
        ws_close $key
    }
    group K2276-3 {
        set key [rw_session g3 [list $R_LP] $A_OP]
        rw_window $key
        rw_hush
        set r [ds_dp $key {v(lp)}]
        check "K2276-3 THE OPERATING POINT ALONE, with the session window up: the Direct Plot answers 0 and says its line; the short form stands over the session's status bar, drawn inside its window; no Waveforms window is opened for it" \
            [list $r $::rw_said [ds_bar $key $DPS] [ds_bar_seen $key] [wviewer::window_for $key]] [list 0 [list $OPLINE] $DPS seen {}]
        check "K2276-3 no background error" $::rw_bg {}
        ws_close $key
    }
    group K2276-4 {
        ## the totals alone in the session's file, saved as `tot`; then the
        ## sweep and the spectra again, saved as `nzs`
        set key [rw_session g4 [list $R_O $R_ON] $A_DCNZ]
        rw_window $key
        ds_file $key $F_DCNZ
        rw_finished $key
        ws_totals_file $::rw_raw ; ws_results $key
        set ftot [rw_save_as $key tot]
        ds_file $key $F_DCNZ
        set fnzs [rw_save_as $key nzs]
        rw_finished $key
        rw_select $key $ftot noise saved
        set title [wm title [ase::ui::window_for $key]]
        rw_hush
        set r1 [ds_dp $key {v(out)}]
        check "K2276-4 A SAVED RESULT NOTED `noise` WHOSE FILE HOLDS NO SPECTRUM (the totals alone; the title names it), a Direct Plot of a net: the answer is 0; the viewer's line for the net, as before; and AFTER IT ONE SENTENCE SAYS THE CAUSE and what to do (the bare `unknown token` was all it said)" \
            [list [string match {*tot*} $title] $r1 $::rw_said] \
            [list 1 0 [list "ase: cannot plot 'v(out)': unknown token 'v(out)' $UNK" [ds_cause tot]]]
        rw_hush
        set r2 [ds_dp $key [list v(out) i(v1)]]
        check "K2276-4 ...two signals: one line a signal, and the cause ONCE for the Direct Plot" \
            [list $r2 [llength [rw_said {ase: cannot plot *}]] [rw_said {ase: Direct Plot*nothing was read from the selected result*}]] [list 0 2 [list [ds_cause tot]]]
        ## the cure, followed as the sentence writes it
        rw_select $key $::rw_raw dc lastrun
        rw_hush
        set r3 [ds_dp $key {v(out)}]
        check "K2276-4 ...THE CURE FOLLOWED (a result that holds the net picked in Results > Select: the last run's sweep; then the Direct Plot again): the net is drawn, and the cause is not said" \
            [list $r3 [rw_cur $key] [rw_said {ase: cannot plot *}] [rw_said {ase: Direct Plot*nothing was read*}]] {1 dc {} {}}
        ## a saved result noted noise whose file holds a spectrum is not told it
        rw_select $key $fnzs noise saved
        rw_plot $key
        rw_hush
        set r4 [ds_dp $key {v(out)}]
        check "K2276-4 A SAVED RESULT NOTED `noise` WHOSE FILE HOLDS A SPECTRUM is not told this cause: its Direct Plot of a net is refused with the noise result's own words (issues 2148 and 2210)" \
            [list $r4 [llength [rw_said {ase: cannot plot 'v(out)': unknown token 'v(out)' *is not in a noise result*}]] [rw_said {ase: Direct Plot*nothing was read*}]] {0 1 {}}
        check "K2276-4 no background error" $::rw_bg {}
        ws_close $key
    }
    group K2276-5 {
        set key [rw_session g5 [list $R_LP] $::RW_TR]
        rw_window $key
        rw_finished $key
        rw_hush
        set r [ds_dp $key {v(nosuchnet)}]
        check "K2276-5 A REFUSAL AFTER THE READ, AS IT WAS (a net the transient does not hold): the result is read, the net is refused with the viewer's line, and no short form goes up in either place" \
            [list $r [llength [rw_said {ase: cannot plot 'v(nosuchnet)'*}]] [ds_both $key {}]] {0 1 {{} {}}}
        check "K2276-5 no background error" $::rw_bg {}
        ws_close $key
    }
    group K2276-6 {
        ## the run's noise saved as `nzs`, selected as noise and read; its
        ## folder moved away: Ctrl-R reads the last run and issue 2236's short
        ## form stands; the folder put back (nothing has read the selection yet)
        set key [rw_session g6 [list $R_O $R_ON] $A_DCNZ]
        rw_window $key
        ds_file $key $F_DCNZ
        rw_finished $key
        set fnzs [rw_save_as $key nzs]
        rw_select $key $fnzs noise saved
        rw_key $key <Control-Key-r>
        set dir [file dirname $fnzs]
        set away [file join $::scratch g6_away]
        ds_mv $dir $away
        rw_key $key <Control-Key-r>
        set s0 [ds_both $key $SRNR]
        ds_mv $away $dir
        rw_hush
        set r [ds_dp $key {v(out)}]
        check "K2276-6 WHERE ISSUE 2236'S SHORT FORM STANDS IT STAYS: a saved noise result selected, its folder moved away, Ctrl-R (the last run read, `Selected result not read` in both places), the folder put back; a Direct Plot of a net is refused before the read and says its line in the Command window, and the short form of issue 2236 stays in both places (nothing was read, and it is still so)" \
            [list $s0 $r [llength [rw_said {ase: cannot plot 'v(out)'*}]] [ds_both $key $SRNR]] [list [list $SRNR $SRNR] 0 1 [list $SRNR $SRNR]]
        check "K2276-6 no background error" $::rw_bg {}
        ws_close $key
    }
    ## THE THIRD PLACE: the status
    ## line of the schematic window. The fixture's design is in no library, so
    ## no window "holds the session's design" (ase::ui::annot_design_win, which
    ## issue 2011's suite reads with a real design); the window the editor
    ## started on stands in for it here, and what is read is that window's own
    ## status label, as the designer reads it.
    group K2276-7 {
        set w0 $::ds_main
        set have [llength [info commands ::ase::ui::annot_design_win]]
        if {$have} { rename ::ase::ui::annot_design_win ::ds_design_win_orig }
        proc ::ase::ui::annot_design_win {key} { return $::ds_main }
        proc ds_line {} {
            update
            if {![winfo exists $::ds_lbl]} { return NO-LABEL }
            return [string trim [$::ds_lbl cget -text]]
        }
        ## nets over the run's own noise result
        set key [rw_session g7 [list $R_O $R_ON] $A_DCNZ]
        rw_window $key
        ds_file $key $F_DCNZ
        rw_finished $key
        set l0 [ds_line]
        rw_hush
        set r1 [ds_dp $key {v(out)}]
        set n1 [list [ds_both $key $DPS] [ds_line]]
        ## the next line written in that window takes its place (a line a script
        ## writes there releases the hold; the pointer's own readout is kept off
        ## the held line for its reading time or until a button is pressed in
        ## that window: issue 0248's rule, statusmsg_hold(), not driven here)
        pcall xschem new_schematic switch $w0
        pcall xschem statusmsg {mouse = 10 20}
        set l2 [ds_line]
        ws_close $key
        ## the operating point alone
        set key [rw_session g7op [list $R_LP] $A_OP]
        rw_window $key
        rw_hush
        set r2 [ds_dp $key {v(lp)}]
        set n2 [list [ds_bar $key $DPS] [ds_line]]
        ## POLITE, as issue 2011's line
        ## in the same window: a line of other words that window still holds in
        ## its reading time is left standing; the two other places carry the words
        ws_close $key
        set key [rw_session g7pol [list $R_LP] $A_OP]
        rw_window $key
        pcall xschem new_schematic switch $w0
        pcall xschem statusmsg -hold {A line the editor holds in this window}
        rw_hush
        set r3 [ds_dp $key {v(lp)}]
        set n3 [list [ds_bar $key $DPS] [ds_line] [pcall ase::ui::dp_refused_field $key]]
        catch {rename ::ase::ui::annot_design_win {}}
        if {$have} { rename ::ds_design_win_orig ::ase::ui::annot_design_win }
        check "K2276-7 THE THIRD PLACE, THE STATUS LINE OF THE SCHEMATIC WINDOW (on a small screen that window covers the two other places right after the pick): nets over a noise result, the Direct Plot refused before the read: the short form stands over the session's status bar, on the Waveforms window's row AND in the status line of the design's window (it had none there); the next line written in that window takes its place; the operating point alone: over the session's status bar and in the design's window's status line" \
            [list [expr {$l0 ne $DPS}] $r1 $n1 [expr {$l2 ne $DPS}] $r2 $n2] [list 1 0 [list [list $DPS $DPS] $DPS] 1 0 [list $DPS $DPS]]
        check "K2276-7 THE THIRD PLACE IS POLITE: the design's window still holds a line of other words in its reading time, a Direct Plot is refused before the read: that line is left standing (the short form took its place), the short form stands over the session's status bar, and the call that writes the third place answers 0" \
            [list $r3 $n3] [list 0 [list $DPS {A line the editor holds in this window} 0]]
        check "K2276-7 no background error" $::rw_bg {}
        ws_close $key
    }
} else {
    puts "skip: K2276-1 to K2276-7 need a display (the Waveforms window's status row, the line over the session window's status bar, the schematic window's status line, the viewer's read)"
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
