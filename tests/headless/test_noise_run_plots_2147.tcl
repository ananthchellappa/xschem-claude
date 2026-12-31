# tests/headless/test_noise_run_plots_2147.tcl -- issue 2147: a noise run of
# ASE-L plots its spectra, and where the ticked analyses have no waveform for
# the viewer the run leaves the viewer as it is and says one sentence.
#
# What a designer saw (the look of the tenth round, on the bench `test_ac`):
#   * with noise ticked alone the plot of a finished run read the results
#     file with no analysis named, was handed the one-point totals, said
#     `holds one point: no curve is drawn from it`, EMPTIED ASE-L's strip (the
#     curves of the earlier run were gone from it) and told each ticked row
#     `unknown token ... write the row's formula instead`;
#   * the spectra never reached the viewer from a run.
# What it does now:
#   F  the fail-safe half. The ticked analyses have no place in the viewer and
#      the results file has one point to give (a transfer function, a
#      pole-zero analysis, a DC sensitivity alone): nothing is read, no strip
#      is emptied, no row is told of an unknown token; one sentence names the
#      analysis and where its numbers are. At the run's plot and at the plot
#      button. A distortion analysis alone, whose file gives a sweep to a read
#      that names no analysis, goes on as before.
#   N  noise takes its place in the order by which a run picks the analysis to
#      show (above the operating point and a DC sweep, below S-parameters, AC
#      and a transient): the run draws the ticked rows that name a spectrum,
#      on a logarithmic X, one strip in single plot mode and a strip each in
#      multi; the bench's other rows are refused with one fitting line each.
#      The totals go on reading as Values. WHAT A PLOT SHOWS IS ASKED OF THE
#      RESULTS FILE (ase::ui::plot_shown, repair pass 1): noise only where a
#      row ticked Plot names a spectrum the result holds; else what it showed
#      before noise had its place: a DC sweep beside noise is drawn (group D),
#      the operating point says its sentence (group N4), and with nothing
#      below noise the viewer is left as it is and one sentence says so
#      (group N4), with its short form over the session's status bar. A
#      ticked noise name the file does not hold (a device's share with the
#      contributor table off) empties no strip and is told what brings it.
#   C  two sentences on that road named a cure that could not be followed: a
#      formula over a noise vector was told to write `vt(onoise_total)`, and
#      a net's row over the run's own noise result was told to select a result
#      of another analysis.
#   S  a result SAVED BEFORE this issue from noise beside the operating point
#      (noted `op` in its `result.meta`) still opens: its note is not written
#      again, its totals read as before, and the plot draws from that file.
#
# Fixtures: tests/headless/data/noise_stock_ngspice_2146.raw (stock ngspice,
# the totals first, then the spectra, then the operating point: ASE-L's
# order), tf_stock_ngspice_2147.raw (`Transfer Function`, one point) and
# disto_stock_ngspice_2147.raw (`DISTORTION - 3rd harmonic`, a sweep),
# dcnoise_stock_ngspice_2147.raw (the totals, the spectra and a DC sweep), the
# rows library's calc_fixture.raw (a transient, AC, an operating point).
#
# Arms: without a display the viewer is stood in for by its own model
# (ase_rows_lib.tcl's rw_stub); with one the real viewer and the real session
# window are driven. The rows that need the real viewer (what it refuses, the
# analysis it shows, a saved result) print a `skip:` line without one.
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_noise_run_plots_2147
#   tests/headless/run_suites.sh test_noise_run_plots_2147
#   tests/headless/run_suites.sh --logdir test_noise_run_plots_2147

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
source [file join [file dirname [info script]] wave_sentences_lib.tcl]
set scratch [test_scratch noise_run_plots_2147]

set D [file join [file normalize [file dirname [info script]]] data]
set F_NOISE [file join $D noise_stock_ngspice_2146.raw]
set F_TF    [file join $D tf_stock_ngspice_2147.raw]
set F_DISTO [file join $D disto_stock_ngspice_2147.raw]
set F_DCNZ  [file join $D dcnoise_stock_ngspice_2147.raw]

set A_OFF  {{type op enabled 0} {type dc enabled 0} {type ac enabled 0 start 1 stop 1e6 points 5} {type tran enabled 0 stop 10m step 100u}}
set A_NZ   [concat $A_OFF {{type noise enabled 1 out v(out) insrc V1 sweep dec points 10 start 1 stop 1e6}}]
set A_NZOP [concat [lreplace $A_OFF 0 0 {type op enabled 1}] {{type noise enabled 1 out v(out) insrc V1 sweep dec points 10 start 1 stop 1e6}}]
set A_TF   [concat $A_OFF {{type tf enabled 1 out v(out) insrc V1}}]
set A_TFPZ [concat $A_OFF {{type tf enabled 1 out v(out) insrc V1} {type pz enabled 1 inp in inn 0 outp out outn 0}}]
set A_DISTO [concat $A_OFF {{type disto enabled 1 sweep dec points 2 start 1k stop 100k}}]
set A_ACNZ [concat [lreplace $A_OFF 2 2 {type ac enabled 1 start 1 stop 1e6 points 5}] {{type noise enabled 1 out v(out) insrc V1 sweep dec points 10 start 1 stop 1e6}}]

set A_DCNZ [concat [lreplace $A_OFF 1 1 {type dc enabled 1}] {{type noise enabled 1 out v(out) insrc V1 sweep dec points 10 start 1 stop 1e6}}]
set A_DC   [lreplace $A_OFF 1 1 {type dc enabled 1}]
set R_O   {name o expr out plot 1 save 0}
set R_I   {name i expr in plot 1 save 0}
set R_DEV {name dev expr onoise.m1.id plot 1 save 0}
set R_LP  {name lp expr lp plot 1 save 0}
set R_DIV {name div expr div plot 1 save 0}
set R_ON  {name on expr onoise_spectrum plot 1 save 0}
set R_IN  {name inz expr inoise_spectrum plot 1 save 0}
set R_TOT {name ontot expr onoise_total plot 0 save 0}
set R_PH  {name phlp expr ph(lp) plot 1 save 0}
set R_VT  {name tlp expr vt(lp) plot 1 save 0}

set SAY_TF "ase: nothing is plotted and the Waveform Viewer is left as it is: the tf analysis has no waveform for it; its numbers are in the results file tbrw_ase.raw of the run directory (plot 'Transfer Function')"
set SAY_TFPZ "ase: nothing is plotted and the Waveform Viewer is left as it is: the tf and pz analyses have no waveform for it; their numbers are in the results file tbrw_ase.raw of the run directory (plot 'Transfer Function')"
set SAY_PZ "ase: nothing is plotted and the Waveform Viewer is left as it is: the pz analysis has no waveform for it; its numbers are in the results file tbrw_ase.raw of the run directory (plot 'Transfer Function')"
set SAY_NS "ase: nothing is plotted and the Waveform Viewer is left as it is: the viewer would show the noise analysis, and no row ticked Plot names a noise spectrum that the result holds (onoise_spectrum, inoise_spectrum); the totals read as the Values of the rows that name them (onoise_total, inoise_total)"
set WHY_NP "Nothing plotted: no waveform to draw; see the Command window"
set WHY_NS "Nothing plotted: tick a spectrum row; see the Command window"
set A_OP   [lreplace $A_OFF 0 0 {type op enabled 1}]

## a session whose viewer can come up: the real one with a display, the model without
proc np_open {sub outs an} {
    set key [rw_session $sub $outs $an]
    if {$::GUI} { rw_window $key } else { rw_stub }
    return $key
}
proc np_close {key} {
    if {$::GUI} {
        catch {wviewer::close $key}
        catch {ase::ui::close $key}
        catch {update}
    } else { rw_unstub $key }
    catch {ase::session_close $key}
}
proc np_bytes {f} {
    set fh [open $f r] ; fconfigure $fh -translation binary
    set b [read $fh] ; close $fh
    return $b
}
proc np_state {an} { return [dict create simulator ngspice analyses $an] }
## a session's results file replaced, and its Values read again
proc np_file {key f} {
    file copy -force $f $::rw_raw
    ws_results $key
}
## a results file without its plot of noise spectra (the totals stay): what
## an older file, or one cut after the totals, holds
proc np_totals_only {src dst} {
    set b [np_bytes $src]
    set idx {} ; set i 0
    while {[set j [string first "Title:" $b $i]] >= 0} { lappend idx $j ; set i [expr {$j + 1}] }
    lappend idx [string length $b]
    set out {}
    for {set k 0} {$k < [llength $idx] - 1} {incr k} {
        set c [string range $b [lindex $idx $k] [expr {[lindex $idx [expr {$k + 1}]] - 1}]]
        if {[string first "Noise Spectral Density" $c] < 0} { append out $c }
    }
    set fh [open $dst w] ; fconfigure $fh -translation binary ; puts -nonewline $fh $out ; close $fh
}
## the strips of the DC bench: the axis is the real viewer's decision (the
## model that stands in for it without a display takes the session's analysis
## for it: ase_rows_lib.tcl), so without a display the names alone are read
proc np_dview {key} { if {$::GUI} { return [np_view $key] } ; return [list [rw_legend $key] 0] }
proc np_st {an outs} { return [dict create simulator ngspice analyses $an outputs $outs] }
## the line over the session's status bar (a display), - without one
proc np_why {key} { if {$::GUI} { update ; return [pcall ase::ui::status_why_up $key] } ; return - }
## the word on the Waveforms window's own status row (wviewer::status_note)
## (read from the label on screen, <top>.wvstatus.l, behind `Plot: <mode>`;
## - without a display, where no window carries a row)
proc np_vnote {key} {
    if {!$::GUI} { return - }
    update
    set top [wviewer::window_for $key]
    if {$top eq {} || ![winfo exists $top.wvstatus.l]} { return {(no status row)} }
    set t [$top.wvstatus.l cget -text]
    if {[regexp {^Plot: \S+\s*(.*)$} $t -> rest]} { return [string trim $rest] }
    return $t
}
proc np_meta {raw key} { ase::state_get [ase::saved_meta [file dirname $raw]] $key }
proc np_depth {key} { if {$::GUI} { return [lindex [pcall wviewer::history_depth $key] 0] } ; return 0 }
## what the viewer's strips hold, as one comparable value
proc np_view {key} { return [list [rw_legend $key] [rw_logs $key]] }

# ---------------------------------------------------------------------------
# F -- THE FAIL-SAFE HALF
# ---------------------------------------------------------------------------
group T2147-F1 {
    set d [file join $scratch f1]
    file mkdir $d
    set raw [file join $d tbrw_ase.raw]
    file copy -force $F_TF $raw
    check "T2147-F1 PURE: a transfer function ticked alone over a file whose first plot holds one point: the one sentence, naming the analysis, the file and its plot; it promises nothing about rows (repair pass 1, R5)" \
        [pcall ase::ui::noplace_line [np_state $A_TF] $raw] $SAY_TF
    check "T2147-F1 two such analyses are named together, in the plural" \
        [pcall ase::ui::noplace_line [np_state $A_TFPZ] $raw] $SAY_TFPZ
    check "T2147-F1 a pole-zero analysis alone: the same form" \
        [pcall ase::ui::noplace_line [np_state [concat $A_OFF {{type pz enabled 1 inp in inn 0 outp out outn 0}}]] $raw] $SAY_PZ
    file copy -force $F_DISTO $raw
    check "T2147-F1 NOTHING IS SAID, and the plot goes on as it did: a file whose first plot is a sweep (distortion alone); an analysis with a place ticked beside (op, noise); nothing ticked; no results file" \
        [list [pcall ase::ui::noplace_line [np_state $A_DISTO] $raw] \
              [pcall ase::ui::noplace_line [np_state [concat [lreplace $A_OFF 0 0 {type op enabled 1}] {{type tf enabled 1 out v(out) insrc V1}}]] $raw] \
              [pcall ase::ui::noplace_line [np_state $A_NZ] $raw] \
              [pcall ase::ui::noplace_line [np_state $A_OFF] $raw] \
              [pcall ase::ui::noplace_line [np_state $A_TF] [file join $d nosuch.raw]] \
              [pcall ase::ui::noplace_line [np_state $A_TF] {}]] \
        {{} {} {} {} {} {}}
}

group T2147-F2 {
    ## a transient run is plotted first: ASE-L's strip holds its two curves
    set key [np_open f2 [list $R_LP $R_DIV] $::RW_TR]
    rw_finished $key
    set before [np_view $key]
    ## the designer unticks the transient, ticks a transfer function, runs
    rw_analyses $key $A_TF
    np_file $key $F_TF
    rw_hush
    rw_finished $key
    check "T2147-F2 A RUN WITH A TRANSFER FUNCTION ALONE LEAVES THE VIEWER AS IT IS: the two curves of the earlier run stay on ASE-L's strip (it was emptied)" \
        [list [expr {[llength [concat {*}[lindex $before 0]]] == 2}] [np_view $key]] [list 1 $before]
    check "T2147-F2 ...and says the one sentence, once; not `holds one point`, no `unknown token`, no `cannot auto-plot`" \
        [list [rw_said {ase: nothing is plotted*}] [llength [rw_said {*holds one point*}]] \
              [llength [rw_said {*unknown token*}]] [llength [rw_said {*cannot auto-plot*}]]] \
        [list [list $SAY_TF] 0 0 0]
    check "T2147-F2 (R3, M4) THE SHORT FORM IS ON THE SESSION WINDOW, over its status bar (a display), AND ON THE WAVEFORMS WINDOW'S OWN STATUS ROW, after such a run" \
        [list [np_why $key] [np_vnote $key]] [list [expr {$GUI ? $WHY_NP : {-}}] [expr {$GUI ? $WHY_NP : {-}}]]
    rw_hush
    rw_plot $key
    check "T2147-F2 THE PLOT BUTTON THE SAME: the viewer as it was, the sentence once, no advice that does not fit, nothing said of a file that could not be read" \
        [list [np_view $key] [rw_said {ase: nothing is plotted*}] [llength [rw_said {*holds one point*}]] \
              [llength [rw_said {*unknown token*}]] [llength [rw_said {*cannot auto-plot*}]] [llength [rw_said {*could not plot*}]]] \
        [list $before [list $SAY_TF] 0 0 0 0]
    ## back on the transient, the run plots as ever
    rw_analyses $key $::RW_TR
    np_file $key $::rw_fixture
    rw_hush
    rw_finished $key
    check "T2147-F2 back on the transient the next run plots as before, with nothing said of a place" \
        [list [np_view $key] [llength [rw_said {ase: nothing is plotted*}]]] [list $before 0]
    check "T2147-F2 (R3, M4) ...and both are gone after the next run that plots" \
        [list [np_why $key] [np_vnote $key]] [list [expr {$GUI ? {} : {-}}] [expr {$GUI ? {} : {-}}]]
    check "T2147-F2 no background error" $::rw_bg {}
    np_close $key
}

group T2147-F3 {
    ## the neighbour that must still go through: a distortion analysis alone,
    ## whose file gives a sweep to a read that names no analysis
    set key [np_open f3 [list $R_LP] $A_DISTO]
    np_file $key $F_DISTO
    rw_hush
    rw_finished $key
    check "T2147-F3 a distortion analysis alone is not stopped: the sentence is not said and the plot is made as before" \
        [list [llength [rw_said {ase: nothing is plotted*}]] [expr {[wviewer::window_for $key] ne {}}]] {0 1}
    check "T2147-F3 no background error" $::rw_bg {}
    np_close $key
}

# ---------------------------------------------------------------------------
# N -- NOISE TAKES ITS PLACE
# ---------------------------------------------------------------------------
group T2147-N1 {
    check "T2147-N1 the order of the registry: noise above op and a DC sweep, below S-parameters, AC and a transient" \
        [list [pcall ase::plot_sim_type [np_state $A_NZ]] [pcall ase::plot_sim_type [np_state $A_NZOP]] \
              [pcall ase::plot_sim_type [np_state $A_DCNZ]] \
              [pcall ase::plot_sim_type [np_state [concat $A_OFF {{type noise enabled 1} {type sp enabled 1}}]]] \
              [pcall ase::plot_sim_type [np_state $A_ACNZ]] \
              [pcall ase::plot_sim_type [np_state [concat [lreplace $A_OFF 3 3 {type tran enabled 1 stop 10m step 100u}] {{type noise enabled 1}}]]]] \
        {noise noise noise sp ac tran}
    set tot [file join $scratch n1_tot.raw]
    np_totals_only $F_NOISE $tot
    check "T2147-N1 THE ONE RULE (ase::ui::plot_shown), ASKED OF THE FILE: a plot shows noise only where a row ticked Plot names a spectrum the result holds; else what it showed before noise had its place" \
        [list [lindex [pcall ase::ui::plot_shown [np_st $A_NZ   [list $R_LP $R_ON]] noise $F_NOISE] 0] \
              [lindex [pcall ase::ui::plot_shown [np_st $A_NZOP [list $R_LP $R_ON]] noise $F_NOISE] 0] \
              [lindex [pcall ase::ui::plot_shown [np_st $A_DCNZ [list $R_O $R_ON]] noise $F_DCNZ] 0] \
              [lindex [pcall ase::ui::plot_shown [np_st $A_DCNZ [list $R_O $R_I $R_TOT]] noise $F_DCNZ] 0] \
              [lindex [pcall ase::ui::plot_shown [np_st $A_NZOP [list $R_LP $R_TOT]] noise $F_NOISE] 0] \
              [lindex [pcall ase::ui::plot_shown [np_st $A_NZOP [list $R_LP $R_DEV]] noise $F_NOISE] 0] \
              [lindex [pcall ase::ui::plot_shown [np_st $A_NZOP [list $R_ON $R_IN]] noise $tot] 0] \
              [lindex [pcall ase::ui::plot_shown [np_st $A_NZ   [list $R_LP]] noise $F_NOISE] 0] \
              [lindex [pcall ase::ui::plot_shown [np_st $A_NZ   [list $R_LP {name s expr v(inoise_spectrum) plot 1 save 0}]] noise $F_NOISE] 0] \
              [lindex [pcall ase::ui::plot_shown [np_st $A_ACNZ [list $R_ON]] noise $F_NOISE] 0] \
              [lindex [pcall ase::ui::plot_shown [np_st $A_NZ   [list $R_ON]] tran $F_NOISE] 0]] \
        {noise noise noise dc op op op {} noise noise tran}
    check "T2147-N1 (M1) A SAVE NOTES WHAT THE RULE ANSWERS: a DC sweep beside noise with net rows is noted dc (it was noted noise), with a spectrum's row ticked noise; noise beside the operating point with net rows op; noise alone noise; also where the session's ticks have moved on to AC" \
        [list [pcall ase::saved_viewtype [np_st $A_DCNZ [list $R_O $R_I]] {noise dc} $F_DCNZ] \
              [pcall ase::saved_viewtype [np_st $A_DCNZ [list $R_O $R_ON]] {noise dc} $F_DCNZ] \
              [pcall ase::saved_viewtype [np_st $A_NZOP [list $R_LP]] {noise op} $F_NOISE] \
              [pcall ase::saved_viewtype [np_st $A_NZ [list $R_LP]] {noise} $F_NOISE] \
              [pcall ase::saved_viewtype [np_st $A_ACNZ [list $R_O $R_I]] {noise dc} $F_DCNZ] \
              [pcall ase::saved_viewtype [np_st $A_ACNZ [list $R_O $R_ON]] {noise dc} $F_DCNZ]] \
        {dc noise op noise dc noise}
    check "T2147-N1 (M2) THE ANALYSIS EVERY OTHER DOOR READS IS THE RULE'S (ase::plot_shown_type): a DC sweep beside noise with net rows dc, with a spectrum's row noise; beside the operating point op; noise alone noise still (nothing stands below it); AC beside noise, over a file that holds no AC, noise for its row of a spectrum (issue 2446: AC draws neither row)" \
        [list [pcall ase::plot_shown_type [np_st $A_DCNZ [list $R_O $R_I]] $F_DCNZ] \
              [pcall ase::plot_shown_type [np_st $A_DCNZ [list $R_O $R_ON]] $F_DCNZ] \
              [pcall ase::plot_shown_type [np_st $A_NZOP [list $R_LP]] $F_NOISE] \
              [pcall ase::plot_shown_type [np_st $A_NZ [list $R_LP]] $F_NOISE] \
              [pcall ase::plot_shown_type [np_st $A_ACNZ [list $R_O $R_ON]] $F_DCNZ]] \
        {dc noise op noise noise}
    ## N2 (the reader's F2): a net of a DC sweep named like a noise vector
    set fx [file join $scratch net_named_inoise.raw]
    set fh [open $fx w]
    puts -nonewline $fh "Title: t\nDate: d\nPlotname: DC transfer characteristic\nFlags: real\nNo. Variables: 3\nNo. Points: 3\nVariables:\n\t0\tv-sweep\tvoltage\n\t1\tv(inoise)\tvoltage\n\t2\tv(onoise_ref)\tvoltage\nValues:\n 0\t0.0\n\t1.0\n\t1.5\n\n 1\t1.0\n\t2.0\n\t2.5\n\n 2\t2.0\n\t3.0\n\t3.5\n\n"
    close $fh
    set got {}
    foreach ex {v(inoise) inoise v(onoise_ref) onoise_ref} {
        set st [np_st $A_DCNZ [list [list name n expr $ex plot 1 save 0]]]
        lappend got [list [pcall ase::plot_shown_type $st $fx] [llength [lindex [pcall ase::noise_plot_rows $st $fx] 0]] [pcall ase::saved_viewtype $st {dc noise} $fx]]
    }
    check "T2147-N1 (N2) A NET NAMED LIKE A NOISE VECTOR IS A NET: a DC sweep's plot that holds v(inoise) and v(onoise_ref), a DC sweep beside noise ticked, the row v(inoise), inoise, v(onoise_ref) or onoise_ref: the doors read dc, no spectrum is held, a save notes dc (each answered noise, 1, noise: any plot of the file was counted)" \
        [list [llength [pcall ase::cap_raw_plots $fx]] $got] [list 1 {{dc 0 dc} {dc 0 dc} {dc 0 dc} {dc 0 dc}}]
    check "T2147-N1 (N2) only the file's NOISE plots are asked (ase::noise_plot_vars): the sweep's file holds none, the noise fixture its two spectra, the DC-and-noise fixture's sweep is not among them" \
        [list [pcall ase::noise_plot_vars $fx] [expr {{onoise_spectrum} in [pcall ase::noise_plot_vars $F_NOISE]}] \
              [expr {{v(out)} in [pcall ase::noise_plot_vars $F_DCNZ]}] [expr {{onoise_spectrum} in [pcall ase::noise_plot_vars $F_DCNZ]}]] \
        {{} 1 0 1}
    check "T2147-N1 the analyses that have no waveform for the viewer keep none: tf, pz, sens, disto" \
        [lmap ty {tf pz sens disto} {dict exists [ase::analysis_entry ngspice $ty] viewrank}] {0 0 0 0}
}

group T2147-N2 {
    ## the net's row is on the bench where the real viewer is there to refuse it
    set outs [list $R_ON $R_IN $R_TOT $R_PH $R_VT]
    if {$GUI} { set outs [linsert $outs 0 $R_LP] }
    set key [np_open n2 $outs $A_NZ]
    np_file $key $F_NOISE
    set tot {}
    foreach pl [pcall ase::raw_scalars $::rw_raw] {
        foreach {nm v} [lindex $pl 1] { if {$nm eq {v(onoise_total)}} { set tot $v } }
    }
    rw_hush
    rw_finished $key
    check "T2147-N2 A RUN WITH NOISE ALONE DRAWS THE TICKED SPECTRA: one strip in single plot mode, both rows on it, on a logarithmic X (the strip was emptied and `holds one point` was said)" \
        [list [pcall wviewer::plot_mode $key] [rw_legend $key] [rw_logs $key] [llength [rw_said {*holds one point*}]]] \
        {single {{on inz}} 1 0}
    check "T2147-N2 the bench's other rows are refused with one fitting line each: a phase row and a transient row are told which analysis to tick" \
        [list [rw_said {*cannot auto-plot 'phlp'*}] [rw_said {*cannot auto-plot 'tlp'*}]] \
        [list [list "ase: cannot auto-plot 'phlp' (ph(lp)): Cannot plot ph(): the waveform viewer shows noise; tick the AC analysis and run to plot the AC rows"] \
              [list "ase: cannot auto-plot 'tlp' (vt(lp)): Cannot plot vt(): the waveform viewer shows noise; tick the transient analysis and run to plot the transient rows"]]
    check "T2147-N2 the total goes on reading as the row's Value, to the last digit of what the file holds" \
        [list [expr {$tot ne {}}] [rw_cell $key ontot]] [list 1 [pcall ase::format_value [format %.6e $tot]]]
    if {$GUI} {
        check "T2147-N2 (display) the viewer shows the noise result, 61 points of it" \
            [list [rw_cur $key] [pcall xschem raw points]] {noise 61}
        check "T2147-N2 (display) the net's row, which the viewer refuses, is told what brings it a curve on THIS bench (it was told that it is a script's value, to be replaced by the row's formula)" \
            [rw_said {*cannot auto-plot 'lp'*}] \
            [list "ase: cannot auto-plot 'lp': unknown token 'lp' (not an operator/function, number or raw variable); 'lp' is not in a noise result, which holds noise spectra and no nets or currents: tick AC or a transient beside noise and run to plot the row (the run then shows that analysis), or untick its Plot"]
    } else {
        puts "skip: T2147-N2 (display) needs a display (the real viewer: the analysis it shows and the row it refuses)"
    }
    ## multi plot mode: a strip each
    pcall wviewer::set_plot_mode multi $key
    rw_hush
    rw_finished $key
    check "T2147-N2 in multi plot mode each spectrum has a strip of its own, each on a logarithmic X" \
        [list [pcall wviewer::plot_mode $key] [lsort [concat {*}[rw_legend $key]]] \
              [lsort [lsearch -all -inline -not -exact [rw_legend $key] {}]] \
              [lsort -unique [lmap g [rw_legend $key] l [rw_logs $key] {expr {[llength $g] ? $l : 1}}]]] \
        {multi {inz on} {inz on} 1}
    pcall wviewer::set_plot_mode single $key
    ## the plot button draws the same (one press)
    rw_hush
    rw_plot $key
    check "T2147-N2 the plot button draws the same two spectra on one strip" \
        [list [lsearch -all -inline -not -exact [rw_legend $key] {}] [llength [rw_said {*holds one point*}]]] {{{on inz}} 0}
    check "T2147-N2 no background error" $::rw_bg {}
    np_close $key
}

group T2147-N4 {
    set tot [file join $scratch n4_tot.raw]
    np_totals_only $F_NOISE $tot
    check "T2147-N4 PURE: noise alone (or beside analyses without a place) and no ticked row names a spectrum the result holds: the one sentence, the viewer left; none where a row names one, where no row is ticked, where an analysis below noise is ticked" \
        [list [lindex [pcall ase::ui::plot_shown [np_st $A_NZ [list $R_LP $R_TOT]] noise $F_NOISE] 2] \
              [lindex [pcall ase::ui::plot_shown [np_st [concat $A_NZ {{type tf enabled 1 out v(out) insrc V1}}] [list $R_LP]] noise $F_NOISE] 2] \
              [lindex [pcall ase::ui::plot_shown [np_st $A_NZ [list $R_LP $R_ON]] noise $F_NOISE] 2] \
              [lindex [pcall ase::ui::plot_shown [np_st $A_NZ [list $R_TOT]] noise $F_NOISE] 2] \
              [lindex [pcall ase::ui::plot_shown [np_st $A_NZOP [list $R_LP]] noise $F_NOISE] 2] \
              [lindex [pcall ase::ui::plot_shown [np_st $A_DCNZ [list $R_O]] noise $F_DCNZ] 2]] \
        [list $SAY_NS $SAY_NS {} {} {} {}]
    check "T2147-N4 PURE: a total ticked Plot and a formula over a noise vector are no rows this plot can draw (the sentence)" \
        [expr {[lindex [pcall ase::ui::plot_shown [np_st $A_NZ [list $R_LP {name t expr onoise_total plot 1 save 0} {name f expr onoise_spectrum*2 plot 1 save 0}]] noise $F_NOISE] 2] eq $SAY_NS}] 1
    set LAB {}
    foreach f [dict get [ase::analysis_entry ngspice noise] fields] { if {[dict get $f name] eq {contributors}} { set LAB [dict get $f label] } }
    check "T2147-N4 (M6) the sentence names the contributors' box by the label the registry gives the form, not by a copy of it" \
        [list [expr {$LAB ne {}}] [pcall ase::ui::noise_table_label]] [list 1 $LAB]
    set L_DEV "'onoise.m1.id' is not in this noise result: a device's share of the noise is written when '$LAB' is ticked (under Advanced, in the noise analysis of Analyses > Choose\u2026): tick it and run, or untick the row's Plot"
    check "T2147-N4 PURE (F2): A NOISE NAME THE FILE DOES NOT HOLD IS NO SPECTRUM TO DRAW, and its row is told what brings the vector: a device's share the contributor table; another name that the result holds none of that name; a spectrum of a file without spectra that; a total that it is one number. Never `write the row's formula`" \
        [list [pcall ase::ui::plot_shown [np_st $A_NZOP [list $R_LP $R_DEV]] noise $F_NOISE] \
              [pcall ase::ui::noise_absent_words inoise] \
              [pcall ase::ui::noise_absent_words onoise_spectrum] \
              [pcall ase::ui::noise_absent_words onoise_total] \
              [string match {*formula*} [pcall ase::ui::plot_unknown_words onoise.m1.id [dict create frequency frequency onoise_spectrum onoise_spectrum] 0 measures 0 1 {} {} noise {noise op}]] \
              [pcall ase::ui::plot_unknown_words onoise.m1.id [dict create frequency frequency onoise_spectrum onoise_spectrum] 0 measures 0 1 {} {} noise {noise op}]] \
        [list [list op [list "ase: not plotted: 'dev' (onoise.m1.id): $L_DEV"] {} op] \
              "'inoise' is not in this noise result, which holds no vector of that name (its spectra are onoise_spectrum and inoise_spectrum): check the name in the row, or untick its Plot" \
              "'onoise_spectrum' is not in this result, whose file holds no noise spectra: a run of the noise analysis writes them; or untick the row's Plot" \
              "'onoise_total' names a total of the noise analysis, one number and no curve: a total reads as the Value of its row; untick its Plot" \
              0 $L_DEV]
    ## a bench plotted on its transient gains a noise analysis beside the
    ## operating point, for the totals: its rows are nets, and one names a
    ## device's share that the file does not hold (the contributor table off)
    set key [np_open n4 [list $R_LP $R_DIV $R_TOT $R_DEV [dict replace $R_PH plot 0]] $::RW_TR]
    rw_row_set $key dev plot 0
    rw_finished $key
    set before [np_view $key]
    ## (a phase row ticked too: it is told nothing of a viewer that shows
    ## noise, for the run reads the operating point as before)
    rw_row_set $key phlp plot 1
    rw_analyses $key $A_NZOP
    np_file $key $F_NOISE
    rw_hush
    rw_finished $key
    check "T2147-N4 NOISE BESIDE THE OPERATING POINT ON A BENCH WHOSE ROWS ARE NETS IS ANSWERED AS BEFORE NOISE HAD ITS PLACE: the viewer is left (the earlier curves stay), the operating point's sentence, no row refused" \
        [list [expr {[llength [concat {*}[lindex $before 0]]] == 2}] [np_view $key] [llength [rw_said {ase: op results have no sweep*}]] \
              [llength [rw_said {ase: nothing is plotted*}]] [llength [rw_said {*cannot auto-plot*}]] [llength [rw_said {*holds one point*}]]] \
        [list 1 $before 1 0 0 0]
    check "T2147-N4 ...and the total still reads as the row's Value" [expr {[rw_cell $key ontot] ne {}}] 1
    rw_hush
    rw_plot $key
    check "T2147-N4 the plot button the same, and it does not go on to say that nothing was read from the file" \
        [list [np_view $key] [llength [rw_said {ase: op results have no sweep*}]] [llength [rw_said {*cannot auto-plot*}]] [llength [rw_said {*could not plot*}]]] \
        [list $before 1 0 0]
    ## M2 (the reader's S6): a Direct Plot of a net beside the operating point
    rw_hush
    set dp [pcall ase::ui::dp_finish $key [list v(out)]]
    check "T2147-N4 (M2) A DIRECT PLOT OF A NET BESIDE THE OPERATING POINT is told that the operating point has no sweep, as before noise had its place (it was refused as an unknown token)" \
        [list $dp [lmap l [rw_said {ase: op results*}] {string match {ase: op results have no sweep * nothing to plot} $l}] [llength [rw_said {*cannot plot*}]]] \
        {0 1 0}
    ## F2, the reader's row CT0: the contributor's row ticked, the table off
    rw_row_set $key dev plot 1
    rw_hush
    rw_finished $key
    check "T2147-N4 (F2) A TICKED CONTRIBUTOR THAT THE FILE DOES NOT HOLD EMPTIES NO STRIP: the viewer as it was, the operating point's sentence, and ONE line for that row that names the contributor table (it emptied the strip and said `write the row's formula`)" \
        [list [np_view $key] [llength [rw_said {ase: op results have no sweep*}]] [rw_said {*'dev'*}] \
              [llength [rw_said {*formula*}]] [llength [rw_said {*cannot auto-plot*}]] [llength [rw_said {ase: nothing is plotted*}]]] \
        [list $before 1 [list "ase: not plotted: 'dev' (onoise.m1.id): $L_DEV"] 0 0 0]
    rw_hush
    rw_plot $key
    check "T2147-N4 (F2) the plot button the same" \
        [list [np_view $key] [llength [rw_said {ase: op results have no sweep*}]] [llength [rw_said {*'dev'*}]] [llength [rw_said {*could not plot*}]]] \
        [list $before 1 1 0]
    rw_row_set $key dev plot 0
    ## Ctrl-R asks the session what to read (ase::ui::reload_source): on this
    ## bench it is answered as before noise had its place (nothing: the viewer
    ## reloads what it holds); with a spectrum row ticked it is given the
    ## run's file as noise; and a file that holds no spectra is not read as
    ## noise whatever is ticked (F3)
    set src0 [pcall ase::ui::reload_source $key]
    rw_row_set $key ontot expr onoise_spectrum
    rw_row_set $key ontot plot 1
    set src1 [pcall ase::ui::reload_source $key]
    file copy -force $tot $::rw_raw
    set src2 [pcall ase::ui::reload_source $key]
    check "T2147-N4 Ctrl-R on that bench is answered as before (the viewer reloads what it holds); with a spectrum ticked it reads the run's file as noise; not a file that holds the totals and no spectra (F3)" \
        [list $src0 [lrange $src1 0 1] $src2] [list {} [list $::rw_raw noise] {}]
    check "T2147-N4 no background error" $::rw_bg {}
    np_close $key
    ## noise ALONE on a bench whose rows are nets: the second fail-safe stands
    set key [np_open n4b [list $R_LP $R_DIV $R_TOT] $::RW_TR]
    rw_finished $key
    set before [np_view $key]
    rw_analyses $key $A_NZ
    np_file $key $F_NOISE
    rw_hush
    rw_finished $key
    check "T2147-N4 NOISE ALONE AND NO SPECTRUM ROW: the viewer is left as it is and the one sentence is said, once; (R3) its short form is on the session window" \
        [list [np_view $key] [rw_said {ase: nothing is plotted*}] [llength [rw_said {*cannot auto-plot*}]] [np_why $key] [np_vnote $key]] \
        [list $before [list $SAY_NS] 0 [expr {$GUI ? $WHY_NS : {-}}] [expr {$GUI ? $WHY_NS : {-}}]]
    rw_hush
    rw_plot $key
    check "T2147-N4 the plot button the same, with nothing said of a file that could not be read" \
        [list [np_view $key] [rw_said {ase: nothing is plotted*}] [llength [rw_said {*could not plot*}]] [np_why $key]] \
        [list $before [list $SAY_NS] 0 [expr {$GUI ? $WHY_NS : {-}}]]
    rw_row_set $key ontot expr onoise_spectrum
    rw_row_set $key ontot plot 1
    rw_row_set $key lp plot 0
    rw_row_set $key div plot 0
    rw_hush
    rw_finished $key
    check "T2147-N4 the sentence followed: a spectrum's row ticked, the next run draws it; (R3) the line is gone" \
        [list [concat {*}[rw_legend $key]] [llength [rw_said {ase: nothing is plotted*}]] [np_why $key] [np_vnote $key]] \
        [list ontot 0 [expr {$GUI ? {} : {-}}] [expr {$GUI ? {} : {-}}]]
    check "T2147-N4 no background error (noise alone)" $::rw_bg {}
    np_close $key
}

# ---------------------------------------------------------------------------
# D -- A DC SWEEP BESIDE NOISE (repair pass 1, the reader's F1)
# ---------------------------------------------------------------------------
group T2147-D {
    set key [np_open d [list $R_O $R_I $R_TOT [dict replace $R_ON plot 0] {name pho expr ph(out) plot 1 save 0}] $A_DC]
    np_file $key $F_DCNZ
    rw_finished $key
    set d0 [np_depth $key]
    rw_hush
    rw_finished $key
    set step [expr {[np_depth $key] - $d0}]
    set sweep [np_dview $key]
    set phline [rw_said {*cannot auto-plot 'pho'*}]
    ## the designer ticks noise beside the sweep, for the totals
    rw_analyses $key $A_DCNZ
    set d1 [np_depth $key]
    rw_hush
    rw_finished $key
    check "T2147-D A DC SWEEP BESIDE NOISE, THE BENCH'S NET ROWS TICKED: the run draws the SWEEP as before noise had its place (it drew nothing and said that no row names a spectrum): the same strip, a linear X, the undo steps of a sweep's run, nothing said of noise" \
        [list [np_dview $key] $sweep [expr {[np_depth $key] - $d1}] [llength [rw_said {ase: nothing is plotted*}]] [llength [rw_said {*cannot auto-plot 'o'*}]]] \
        [list {{{o i}} 0} {{{o i}} 0} $step 0 0]
    check "T2147-D ...and a phase row ticked on that bench is told the one line it is told with the sweep alone (the cure of the run's own analysis, nothing of noise)" \
        [list [llength $phline] [rw_said {*cannot auto-plot 'pho'*}] [llength [rw_said {*shows noise*}]] [llength [rw_said {*noise result*}]]] [list 1 $phline 0 0]
    check "T2147-D (M2) THE SELECT FORM READS THE SESSION AS PLOTTING THE SWEEP THERE: a result of the sweep is of the analysis the session plots (all three gestures are named; it answered keys), a noise result is not" \
        [list [pcall ase::ui::rsel_kept_how $key lastrun dc {dc}] [pcall ase::ui::rsel_kept_how $key lastrun noise {noise}]] {all keys}
    if {$GUI} {
        check "T2147-D (display) the viewer shows the DC sweep, its 11 points" [list [rw_cur $key] [pcall xschem raw points]] {dc 11}
    } else { puts "skip: T2147-D (display) needs a display (the analysis the real viewer shows)" }
    check "T2147-D ...and the total reads as the row's Value" [expr {[rw_cell $key ontot] ne {}}] 1
    rw_hush
    rw_plot $key
    check "T2147-D the plot button draws the sweep too, and Ctrl-R is told to read the file as the sweep" \
        [list [np_dview $key] [llength [rw_said {ase: nothing is plotted*}]] [expr {$GUI ? [llength [rw_said {*could not plot*}]] : 0}] [lrange [pcall ase::ui::reload_source $key] 0 1]] \
        [list $sweep 0 0 [list $::rw_raw dc]]
    ## a spectrum's row ticked too: the card's words
    rw_row_set $key on plot 1
    rw_hush
    rw_finished $key
    if {$GUI} {
        check "T2147-D (display) WITH A SPECTRUM'S ROW TICKED TOO THE RUN DRAWS THE SPECTRUM, on a logarithmic X, and a net's row is told what draws it on THIS bench: the DC sweep, when no spectrum row is ticked" \
            [list [rw_legend $key] [rw_logs $key] [rw_cur $key] [rw_said {*cannot auto-plot 'o'*}]] \
            [list {on} 1 noise [list "ase: cannot auto-plot 'o' (out): unknown token 'out' (not an operator/function, number or raw variable); 'out' is not in a noise result, which holds noise spectra and no nets or currents: the DC sweep ticked beside noise draws the row when no row that names a noise spectrum is ticked Plot (untick the Plot of those rows and run), or untick this row's Plot"]]
    } else {
        check "T2147-D with a spectrum's row ticked too the plot is asked to show noise" \
            [lindex [pcall ase::ui::plot_shown [ase::session_state $key] noise $::rw_raw] 0] noise
    }
    ## the way back the line names, followed
    rw_row_set $key on plot 0
    rw_hush
    rw_finished $key
    check "T2147-D the way back followed (the spectrum's Plot unticked, run): the sweep is drawn again" \
        [list [np_dview $key] [llength [rw_said {*cannot auto-plot 'o'*}]] [rw_said {*cannot auto-plot 'pho'*}]] [list $sweep 0 $phline]
    if {$GUI} {
        ## M2: a Direct Plot on that bench (the sweep on the screen)
        rw_hush
        set dp [pcall ase::ui::dp_finish $key [list v(out)]]
        rw_ready $key ; update
        check "T2147-D (display, M2) A DIRECT PLOT OF A NET ON THAT BENCH DRAWS BESIDE THE SWEEP, as before noise had its place: answer 1, a second strip with the net, the viewer still on the sweep, no line (it drew nothing and moved the viewer to the noise result)" \
            [list $dp [expr {{v(out)} in [concat {*}[rw_legend $key]]}] [expr {[llength [rw_legend $key]] >= 2}] [rw_cur $key] \
                  [llength [rw_said {*cannot plot*}]] [llength [rw_said {*no curve for*}]]] \
            {1 1 1 dc 0 0}
        ## N4: the restore on that bench (the viewer noted open in the state,
        ## its window closed, as a Load State finds it)
        pcall ase::ui::viewer_snapshot $key
        catch {wviewer::close $key} ; update
        set gone [expr {[wviewer::window_for $key] eq {}}]
        set vr [pcall ase::ui::viewer_restore $key]
        rw_ready $key ; update
        check "T2147-D (display, N4) THE RESTORE ON THAT BENCH BRINGS THE SWEEP BACK: the viewer noted open in the state, its window closed, ase::ui::viewer_restore answers 1 and the viewer shows the DC sweep (it restored the file as noise)" \
            [list $gone $vr [rw_cur $key]] {1 1 dc}
    } else { puts "skip: T2147-D (display, M2, N4) needs a display (a Direct Plot into the real viewer, and its restore)" }
    check "T2147-D no background error" $::rw_bg {}
    np_close $key
}

group T2147-N3 {
    ## noise beside the operating point: the run shows noise
    set key [np_open n3 [list $R_ON $R_IN] $A_NZOP]
    np_file $key $F_NOISE
    rw_hush
    rw_finished $key
    check "T2147-N3 noise beside the operating point: the run draws the spectra (it said that op results have no sweep)" \
        [list [rw_legend $key] [rw_logs $key] [llength [rw_said {*op results have no sweep*}]]] {{{on inz}} 1 0}
    np_close $key
    ## AC beside noise: the run shows AC, as before
    set key [np_open n3b [list $R_LP $R_ON] $A_ACNZ]
    rw_hush
    rw_finished $key
    set leg [concat {*}[rw_legend $key]]
    check "T2147-N3 AC beside noise: the run shows the AC analysis, as before (the net's row is drawn)" \
        [list [expr {{lp} in $leg}] [pcall ase::plot_sim_type [ase::session_state $key]]] {1 ac}
    check "T2147-N3 no background error" $::rw_bg {}
    np_close $key
}

# ---------------------------------------------------------------------------
# C -- THE TWO SENTENCES WHOSE CURE COULD NOT BE FOLLOWED
# ---------------------------------------------------------------------------
group T2147-C1 {
    set nz [dict create frequency frequency onoise_spectrum onoise_spectrum inoise_spectrum inoise_spectrum]
    set own "'v(lp)' is not in a noise result, which holds noise spectra and no nets or currents: tick AC or a transient beside noise and run to plot the row (the run then shows that analysis), or untick its Plot"
    check "T2147-C1 PURE: a net's row over the RUN'S OWN noise result is told what brings it a curve; over a noise result picked by hand, a saved one, and every call that names no run it keeps issue 2067's sentence" \
        [list [pcall ase::ui::plot_unknown_words v(lp) $nz 1 measures 0 1 {} {} noise noise] \
              [string match {*select a result of another analysis in Results > Select*} [pcall ase::ui::plot_unknown_words v(lp) $nz 1 measures 0 1 {} {} noise]] \
              [string match {*select a result of another analysis in Results > Select*} [pcall ase::ui::plot_unknown_words v(lp) $nz 1 measures 0 1 {} {} noise ac]] \
              [string match {*select a result of another analysis in Results > Select*} [pcall ase::ui::plot_unknown_words v(lp) $nz 1 measures 0 1 {the saved result 'nz1'} {} noise noise]]] \
        [list $own 1 1 1]
    check "T2147-C1 PURE: a bare name with its Save unticked is such a row too over the run's own noise result (it was told that it is a script's value); a noise result's own name and a function are not" \
        [list [pcall ase::ui::plot_unknown_words lp $nz 0 measures 0 1 {} {} noise noise] \
              [string match {*names no vector of the results*} [pcall ase::ui::plot_unknown_words lp $nz 0 measures 0 1 {} {} noise]] \
              [string match {*tick AC or a transient*} [pcall ase::ui::plot_unknown_words onoise_total $nz 0 measures 0 1 {} {} noise noise]] \
              [string match {*is no function the plot knows*} [pcall ase::ui::plot_unknown_words foo(lp) $nz 0 measures 0 1 {} {} noise noise]]] \
        [list [string map {v(lp) lp} $own] 1 0 1]
    check "T2147-C1 PURE: a formula over a noise result's own vector is not offered the four spellings that no analysis answers; a net's still is" \
        [list [pcall calc::uq_say {onoise_total v onoise_total} {noise}] \
              [pcall calc::uq_say {v(onoise_total) v onoise_total} {noise op} unqualplot] \
              [pcall calc::uq_say {inoise_spectrum v inoise_spectrum} {} unqualmeas] \
              [pcall calc::uq_say {v(out) v out} {tran}] \
              [pcall calc::uq_say {noise_out v noise_out} {tran}]] \
        [list "Cannot evaluate: no formula reads a noise vector (onoise_total); a row of it alone reads it as its Value" \
              "Cannot plot: no formula reads a noise vector (v(onoise_total)); a row of it alone reads it as its Value" \
              "Cannot measure: no formula reads a noise vector (inoise_spectrum); a row of it alone draws it" \
              "Cannot evaluate: v(out) names no analysis; write vt(out)" \
              "Cannot evaluate: noise_out names no analysis; write vt(noise_out)"]
    check "T2147-C1 PURE (R2): THE SECOND HALF SAYS WHAT IS SO ON THAT BENCH: a total reads as its row's Value on every bench; a spectrum is drawn by a row of it alone where the run shows noise (beside op, beside a DC sweep), and beside AC or a transient the sentence names that analysis and what brings the spectrum" \
        [list [pcall calc::uq_say {onoise_total v onoise_total} {ac noise op}] \
              [pcall calc::uq_say {onoise_spectrum v onoise_spectrum} {noise op}] \
              [pcall calc::uq_say {onoise_spectrum v onoise_spectrum} {dc noise}] \
              [pcall calc::uq_say {onoise_spectrum v onoise_spectrum} {ac noise op}] \
              [pcall calc::uq_say {onoise_spectrum v onoise_spectrum} {noise tran ac} unqualmeas]] \
        [list "Cannot evaluate: no formula reads a noise vector (onoise_total); a row of it alone reads it as its Value" \
              "Cannot evaluate: no formula reads a noise vector (onoise_spectrum); a row of it alone draws it" \
              "Cannot evaluate: no formula reads a noise vector (onoise_spectrum); a row of it alone draws it" \
              "Cannot evaluate: no formula reads a noise vector (onoise_spectrum), and a row of it alone is not drawn while the run shows the AC analysis: it is drawn where noise is ticked with neither AC, a transient nor S-parameters beside it" \
              "Cannot measure: no formula reads a noise vector (onoise_spectrum), and a row of it alone is not drawn while the run shows the transient analysis: it is drawn where noise is ticked with neither AC, a transient nor S-parameters beside it"]
    check "T2147-C1 PURE (F8): a formula over a NET on a result that holds noise and no analysis a token names is told what brings one (it was offered four spellings none of which that run holds); beside an operating point the spelling it holds is offered as before" \
        [list [pcall calc::uq_say {out v out} {noise}] [pcall calc::uq_say {i(v1) i v1} {noise}] [pcall calc::uq_say {out v out} {noise op}]] \
        [list "Cannot evaluate: out names no analysis, and this result holds noise alone: tick AC or a transient beside noise, run, and write vf(out) or vt(out)" \
              "Cannot evaluate: i(v1) names no analysis, and this result holds noise alone: tick AC or a transient beside noise, run, and write if(v1) or it(v1)" \
              "Cannot evaluate: out names no analysis; write vdc(out)"]
    check "T2147-C1 PURE (R6): THE TWO SENTENCES OF ISSUE 2067 THAT THE USER KEPT ARE WORD FOR WORD WHAT THEY WERE, in the states they were said in: a net's row over a noise result picked by hand, and a noise vector's row over a result of another analysis" \
        [list [pcall ase::ui::plot_unknown_words v(lp) $nz 1 measures 0 1 {} {} noise] \
              [pcall ase::ui::plot_unknown_words onoise_spectrum [dict create v(lp) v(lp)] 0 measures 0 1 {} {} ac] \
              [pcall ase::ui::plot_unknown_words onoise_spectrum [dict create v(lp) v(lp)] 0 measures 0 1 {} {} dc {}]] \
        [list "'v(lp)' is not in a noise result, which holds noise spectra and no nets or currents: the row needs a result of another analysis in view (select a result of another analysis in Results > Select\u2026 and press ~)" \
              "'onoise_spectrum' is a vector of a noise result and the viewer shows an AC analysis: the row needs a noise result in view (select a noise result in Results > Select\u2026 and press ~)" \
              "'onoise_spectrum' is a vector of a noise result and the viewer shows a DC sweep analysis: the row needs a noise result in view (select a noise result in Results > Select\u2026 and press ~)"]
    check "T2147-C1 PURE (F1): over the run's own noise result on a bench with a DC sweep ticked, a net's row is told the way back to the sweep" \
        [pcall ase::ui::plot_unknown_words out $nz 0 measures 0 1 {} {} noise {noise dc}] \
        "'out' is not in a noise result, which holds noise spectra and no nets or currents: the DC sweep ticked beside noise draws the row when no row that names a noise spectrum is ticked Plot (untick the Plot of those rows and run), or untick this row's Plot"
}

group T2147-C2 {
    ## on the bench: a row that computes with a total, and a measurement of a spectrum
    set key [np_open c2 [list $R_TOT {name twice expr onoise_total*2 plot 1 save 0} \
                              {name top expr ymax(onoise_spectrum) plot 0 save 0} $R_ON] $A_NZ]
    np_file $key $F_NOISE
    rw_hush
    rw_finished $key
    check "T2147-C2 THE VALUE CELL of a row that computes with a noise total says what is so (it said: write vt(onoise_total), vf(onoise_total), vdc(onoise_total) or vs(onoise_total))" \
        [list [rw_cell $key twice] [string match {*vt(onoise*} [rw_cell $key top]] [expr {[rw_cell $key ontot] ne {}}]] \
        [list "Cannot evaluate: no formula reads a noise vector (onoise_total); a row of it alone reads it as its Value" 0 1]
    check "T2147-C2 (R2) the cell of a measurement of a spectrum says that a row of the spectrum alone draws it, and on this bench one does (row `on`)" \
        [list [rw_cell $key top] [expr {{on} in [concat {*}[rw_legend $key]]}]] \
        [list "Cannot evaluate: no formula reads a noise vector (onoise_spectrum); a row of it alone draws it" 1]
    check "T2147-C2 ...and the plot's line for that row carries the same sentence, while the spectrum is drawn" \
        [list [llength [rw_said {*no formula reads a noise vector (onoise_total); a row of it alone reads it as its Value*}]] \
              [llength [rw_said {*vt(onoise_total)*}]] [concat {*}[rw_legend $key]]] \
        {1 0 on}
    check "T2147-C2 no background error" $::rw_bg {}
    np_close $key
}

# ---------------------------------------------------------------------------
# S -- A RESULT SAVED BEFORE THIS ISSUE (display)
# ---------------------------------------------------------------------------
if {$GUI} {
    group T2147-S {
        set key [np_open s [list $R_TOT $R_ON $R_IN] $A_NZOP]
        np_file $key $F_NOISE
        rw_finished $key
        set cell0 [rw_cell $key ontot]
        set saved [rw_save_as $key before1]
        set meta [file join [file dirname $saved] result.meta]
        ## the note as the code before this issue wrote it for such a run: the
        ## session's own choice then was the operating point
        set fh [open $meta r] ; set txt [read $fh] ; close $fh
        set n [regsub {viewtype noise} $txt {viewtype op} txt]
        set fh [open $meta w] ; puts -nonewline $fh $txt ; close $fh
        set sum0 [np_bytes $meta]
        set row {}
        foreach e [pcall ase::ui::rsel_saved_rows $key] { if {[wviewer::dget $e name {}] eq {before1}} { set row $e } }
        check "T2147-S a result saved before this issue from noise beside the operating point is listed as it was noted: `op`" \
            [list $n [expr {$saved ne {} && [file isfile $saved]}] [wviewer::dget $row kind -] [wviewer::dget $row type -]] {1 1 saved op}
        set sel [rw_select $key [wviewer::dget $row path {}] [wviewer::dget $row type {}] saved]
        rw_hush
        rw_plot $key
        check "T2147-S IT STILL OPENS: Results > Select takes it, the plot button draws from THAT file (its two spectra, on a logarithmic X), and nothing is said of one point or of an unknown token" \
            [list $sel [concat {*}[rw_legend $key]] [rw_logs $key] [llength [rw_said {*holds one point*}]] [llength [rw_said {*unknown token*}]]] \
            {1 {on inz} 1 0 0}
        check "T2147-S its total reads as before, and its note on disk is not written again" \
            [list [expr {$cell0 ne {}}] [rw_cell $key ontot] [np_bytes $meta]] [list 1 $cell0 $sum0]
        ## F3: a result saved before whose file holds the totals and NO spectra
        ## (the same saved result, its file written again without the spectra)
        np_totals_only $F_NOISE $saved
        set v0 [np_view $key]
        rw_hush
        rw_plot $key
        check "T2147-S (F3) A RESULT SAVED BEFORE WHOSE FILE HOLDS THE TOTALS AND NO SPECTRA IS ANSWERED AS BEFORE THE ROUND: the operating point's sentence, the viewer left (the strip was emptied and `holds one point` was said); Ctrl-R is told nothing to read" \
            [list [llength [llength [rw_said {ase: op results have no sweep*}]]] [np_view $key] \
                  [llength [rw_said {*holds one point*}]] [llength [rw_said {*formula*}]] [pcall ase::ui::reload_source $key]] \
            [list 1 $v0 0 0 {}]
        check "T2147-S no background error" $::rw_bg {}
        np_close $key
    }
    group T2147-SX {
        ## repair pass 3, N1 (the second closing reader's five states): a
        ## result NOTED noise whose FILE holds a spectrum, selected under a
        ## session that ticks noise beside a DC sweep, beside the operating
        ## point, and alone, with NO spectrum's row ticked
        set key [np_open sx [list $R_ON {name o expr v(out) plot 1 save 0} {name pho expr ph(out) plot 1 save 0}] $A_NZ]
        np_file $key $F_NOISE
        rw_finished $key
        set saved [rw_save_as $key x_nz]
        rw_row_set $key on plot 0
        set got {}
        foreach {tag an f} [list D $A_DCNZ $F_DCNZ O $A_NZOP $F_NOISE N $A_NZ $F_NOISE] {
            rw_analyses $key $an
            np_file $key $f
            rw_finished $key
            set row {}
            foreach e [pcall ase::ui::rsel_saved_rows $key] { if {[wviewer::dget $e name {}] eq {x_nz}} { set row $e } }
            set sel [rw_select $key [wviewer::dget $row path {}] [wviewer::dget $row type {}] saved]
            set src [lrange [pcall ase::ui::reload_source $key] 0 1]
            rw_hush
            rw_plot $key
            dict set got $tag [list $sel [wviewer::dget $row type -] $src [rw_cur $key] \
                [llength [rw_said {*cannot auto-plot 'pho'*shows noise; select a result that holds an AC analysis in Results > Select*}]] \
                [llength [rw_said {*cannot auto-plot 'o'*'v(out)' is not in a noise result, which holds noise spectra and no nets or currents: the row needs a result of another analysis in view (select a result of another analysis in Results > Select*}]] \
                [llength [rw_said {*nothing was read as its*}]] [llength [rw_said {*tick the AC analysis and run*}]] \
                [llength [rw_said {ase: op results have no sweep*}]] [rw_said {ase: nothing is plotted*}]]
        }
        check "T2147-SX (N1) A RESULT NOTED noise WHOSE FILE HOLDS A SPECTRUM, SELECTED UNDER A DC SWEEP BESIDE NOISE, IS READ AS NOTED: Ctrl-R is told to read it as noise (it was told dc, and said nothing was read as its dc analysis), the plot button reads it as noise, the phase row gets the Select cure and the net issue 2067's sentence" \
            [dict get $got D] [list 1 noise [list $saved noise] noise 1 1 0 0 0 {}]
        check "T2147-SX (N1) ...UNDER THE OPERATING POINT BESIDE NOISE Ctrl-R and the plot button read it as noise (the plot button said that op results have no sweep); the net gets issue 2067's sentence, and the phase row no Select cure, as before noise had its place (the session's own analysis is the operating point there)" \
            [dict get $got O] [list 1 noise [list $saved noise] noise 0 1 0 0 0 {}]
        check "T2147-SX (N1) ...UNDER NOISE ALONE Ctrl-R reads it as noise, and the plot button KEEPS the second fail-safe's sentence (true there, and it names the cure)" \
            [list [lrange [dict get $got N] 0 2] [lrange [dict get $got N] 6 9]] [list [list 1 noise [list $saved noise]] [list 0 0 0 [list $SAY_NS]]]
        ## ...and a result noted noise whose file holds NO spectrum is asked
        ## the rule, as pass 1 built: under a DC sweep beside noise it is not
        ## read as noise
        rw_analyses $key $A_DCNZ
        np_file $key $F_DCNZ
        rw_finished $key
        set row {}
        foreach e [pcall ase::ui::rsel_saved_rows $key] { if {[wviewer::dget $e name {}] eq {x_nz}} { set row $e } }
        np_totals_only $F_NOISE $saved
        set sel [rw_select $key [wviewer::dget $row path {}] [wviewer::dget $row type {}] saved]
        check "T2147-SX (N1) a result noted noise whose file holds the totals and NO spectrum is not read as noise at Ctrl-R (pass 1's rule stands: asked of the session's rows, the sweep ticked beside noise)" \
            [list $sel [pcall ase::ui::noted_noise_held $key $saved] [lindex [pcall ase::ui::reload_source $key] 1]] {1 0 dc}
        check "T2147-SX no background error" $::rw_bg {}
        np_close $key
    }
    group T2147-DP {
        ## repair pass 3, N3 (the reader's step P3s): noise alone, the second
        ## fail-safe up in both places, then a Direct Plot of the spectrum
        set key [np_open dp [list $R_LP $R_ON] $A_NZ]
        np_file $key $F_NOISE
        rw_finished $key
        rw_row_set $key on plot 0
        rw_hush
        rw_finished $key
        set up [list [np_why $key] [np_vnote $key]]
        set dp [pcall ase::ui::dp_finish $key [list onoise_spectrum]]
        rw_ready $key ; update
        check "T2147-DP (N3) THE WORD GOES WHEN A DIRECT PLOT DRAWS: the second fail-safe up over the session's status bar and on the Waveforms window's row, a Direct Plot of onoise_spectrum answers 1, and both places are without the word (the session window kept it)" \
            [list $up $dp [np_why $key] [np_vnote $key]] [list [list $WHY_NS $WHY_NS] 1 {} {}]
        check "T2147-DP no background error" $::rw_bg {}
        np_close $key
    }
    group T2147-SD {
        ## M1 (the reader's S2, S3, S4d, SEL): a result saved from a DC sweep
        ## beside noise with the bench's net rows
        set key [np_open sd [list $R_O $R_I $R_TOT] $A_DCNZ]
        np_file $key $F_DCNZ
        rw_finished $key
        set sweep [np_view $key]
        set saved [rw_save_as $key dcn1]
        set row {}
        foreach e [pcall ase::ui::rsel_saved_rows $key] { if {[wviewer::dget $e name {}] eq {dcn1}} { set row $e } }
        check "T2147-SD (M1) a result saved from a DC sweep beside noise with the bench's net rows is NOTED dc and listed as dc in Results > Select (it was noted noise)" \
            [list [np_meta $saved viewtype] [wviewer::dget $row kind -] [wviewer::dget $row type -]] {dc saved dc}
        ## the ticks move on to AC and noise; a run of them; the saved result selected
        rw_analyses $key $A_ACNZ
        np_file $key $::rw_fixture
        rw_finished $key
        set sel [rw_select $key [wviewer::dget $row path {}] [wviewer::dget $row type {}] saved]
        rw_hush
        rw_plot $key
        check "T2147-SD (M1) SELECTED UNDER AC AND NOISE, THE PLOT BUTTON DRAWS ITS SWEEP and Ctrl-R is told to read it as the sweep, as before the round (every net row was refused, the strip emptied, nothing drawn)" \
            [list $sel [np_view $key] [rw_cur $key] [llength [rw_said {*is not in a noise result*}]] [lindex [pcall ase::ui::reload_source $key] 1]] \
            [list 1 $sweep dc 0 dc]
        rw_analyses $key $A_OP
        rw_hush
        rw_plot $key
        check "T2147-SD (M1) ...and under the operating point alone the same" \
            [list [np_view $key] [rw_cur $key] [llength [rw_said {*is not in a noise result*}]] [lindex [pcall ase::ui::reload_source $key] 1]] \
            [list $sweep dc 0 dc]
        check "T2147-SD no background error" $::rw_bg {}
        np_close $key
    }
    group T2147-SN {
        ## M3 (the reader's S1, S4n): a noise result picked in Results > Select
        ## under a session that plots AC: a qualified row keeps the Select cure
        set key [np_open sn [list $R_ON $R_PH {name flp expr vf(lp) plot 1 save 0}] $A_NZ]
        np_file $key $F_NOISE
        rw_finished $key
        set saved [rw_save_as $key nz1]
        set row {}
        foreach e [pcall ase::ui::rsel_saved_rows $key] { if {[wviewer::dget $e name {}] eq {nz1}} { set row $e } }
        rw_analyses $key $A_ACNZ
        np_file $key $::rw_fixture
        rw_finished $key
        set sel [rw_select $key [wviewer::dget $row path {}] [wviewer::dget $row type {}] saved]
        rw_hush
        rw_plot $key
        check "T2147-SN (M3) A NOISE RESULT PICKED IN RESULTS > SELECT UNDER A SESSION THAT PLOTS AC: a phase row and a row written for AC keep the Select cure, word for word as before the round (pass 1 left them with no cure)" \
            [list $sel [wviewer::dget $row type -] \
                  [lmap l [rw_said {*cannot auto-plot 'phlp'*}] {string match {ase: cannot auto-plot 'phlp' (ph(lp)): Cannot plot ph(): the waveform viewer shows noise; select a result that holds an AC analysis in Results > Select* and press ~ to plot the AC rows} $l}] \
                  [lmap l [rw_said {*cannot auto-plot 'flp'*}] {string match {*the waveform viewer shows noise; select a result that holds an AC analysis in Results > Select* and press ~ to plot the AC rows} $l}]] \
            {1 noise 1 1}
        rw_analyses $key $A_OP
        rw_hush
        rw_plot $key
        check "T2147-SN (M3) ...and under the operating point alone the rows are not told the cure of a run (`tick the AC analysis and run`): the result in view is a saved one" \
            [list [llength [rw_said {*tick the AC analysis and run*}]]] {0}
        check "T2147-SN no background error" $::rw_bg {}
        np_close $key
    }
} else {
    puts "skip: T2147-S needs a display (Results > Select of a saved result, the plot button and the real viewer)"
}

rw_bgcheck
catch {xschem raw clear}
catch {test_scratch_drop $scratch}
puts "----"
puts "test_noise_run_plots_2147: $npass passed, $fail failed"
# `RESULT:` stays last: the regression publishes a case's last `RESULT:` line.
if {$fail == 0} { puts "OVERALL: ok ($npass checks)"
                  puts "RESULT: ALL PASS ($npass checks)" } else { puts "RESULT: $fail FAILED ($npass passed)" }
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
