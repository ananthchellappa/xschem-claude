# tests/headless/test_short_forms_go_at_run_start_2211.tcl -- issue 2211: the
# short form of a plot that is not made (`Nothing plotted: ...; see the Command
# window`) goes from BOTH its places at the next run's start: the line over the
# ASE-L window's status bar and the word on the Waveforms window's status row.
#
# The user's card
# (`when-the-short-form-nothing-plotted-goes-after-a-run-that-fails`, answered
# `both-at-start`): "Both go at the next run's start".
#
# Issue    doc/claude/issues/2211-*.md (issue 2148, Open 3, had the question)
# Code     src/ase_window.tcl ase::ui::set_status (one call of ase::ui::plot_why)
# Fixture  tests/headless/ase_rows_lib.tcl, tests/headless/wave_sentences_lib.tcl,
#          tests/headless/data/noise_stock_ngspice_2146.raw
#
# Bands (both arms)
#   W2211-A  the record the short form is put up from goes where the status
#            becomes Running, and at no other status word; the three starts
#            (a plain run, a campaign, Re-run Point) all say Running through
#            ase::ui::set_status
# Bands (display arm only)
#   W2211-1  THE CARD: up in both places after a run that plots nothing; the
#            next run's start takes BOTH; the run fails: neither comes back
#   W2211-2  the next press of the plot button, where the file still plots
#            nothing, puts both up again; a run that starts and ends well
#            and plots nothing has both up again after its plot
#   W2211-3  a launch refused before it starts (the status becomes Error, never
#            Running): the ASE-L line goes with the status word as it did, the
#            Waveforms window's row keeps the word (the Limit)
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_short_forms_go_at_run_start_2211
#   tests/headless/run_suites.sh test_short_forms_go_at_run_start_2211
#   tests/headless/run_suites.sh --logdir test_short_forms_go_at_run_start_2211

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
source [file join [file dirname [info script]] wave_sentences_lib.tcl]
set scratch [test_scratch short_forms_go_at_run_start_2211]

set D [file join [file normalize [file dirname [info script]]] data]
set F_NOISE [file join $D noise_stock_ngspice_2146.raw]
set NZ     {type noise enabled 1 out v(out) insrc V1 sweep dec points 10 start 1 stop 1e6}
set A_OFF  {{type op enabled 0} {type dc enabled 0} {type ac enabled 0 start 1 stop 1e6 points 5} {type tran enabled 0 stop 10m step 100u}}
set A_NZ   [concat $A_OFF [list $NZ]]
set R_ON  {name on expr onoise_spectrum plot 1 save 0}
set R_LP  {name lp expr lp plot 1 save 0}
set WHY_NS "Nothing plotted: tick a spectrum row; see the Command window"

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
proc np_file {key f} {
    file copy -force $f $::rw_raw
    ws_results $key
}
## the line over the session's status bar (- without a display)
proc np_why {key} { if {$::GUI} { update ; return [pcall ase::ui::status_why_up $key] } ; return - }
## the word on the Waveforms window's own status row, read from the label on
## screen behind `Plot: <mode>` (- without a display)
proc np_vnote {key} {
    if {!$::GUI} { return - }
    update
    set top [wviewer::window_for $key]
    if {$top eq {} || ![winfo exists $top.wvstatus.l]} { return {(no status row)} }
    set t [$top.wvstatus.l cget -text]
    if {[regexp {^Plot: \S+\s*(.*)$} $t -> rest]} { return [string trim $rest] }
    return $t
}
## the short form on record for the session ({} for none)
proc np_rec {key} {
    if {![info exists ::ase::ui::plotwhy($key)]} { return {} }
    return $::ase::ui::plotwhy($key)
}
## a run that plots nothing: noise alone, the spectrum's row unticked
proc np_nothing {sub} {
    set key [np_open $sub [list $::R_LP $::R_ON] $::A_NZ]
    np_file $key $::F_NOISE
    rw_finished $key
    rw_row_set $key on plot 0
    rw_hush
    rw_finished $key
    return $key
}

# ---------------------------------------------------------------------------
# A -- the record, on both arms
# ---------------------------------------------------------------------------
group W2211-A {
    set key [np_nothing a]
    set rec0 [np_rec $key]
    set got {}
    foreach what {ok fail stopped idle} {
        pcall ase::ui::set_status $key $what
        lappend got [np_rec $key]
    }
    pcall ase::ui::set_status $key running
    check "W2211-A THE SHORT FORM ON RECORD GOES WHERE THE STATUS BECOMES Running (it stayed: the Waveforms window's row went on saying it through the next run), and at no other status word (Ready, Error, Stopped: a run's end comes before its plot, and a launch that is refused starts no run)" \
        [list $rec0 $got [np_rec $key]] [list $WHY_NS [list $WHY_NS $WHY_NS $WHY_NS $WHY_NS] {}]
    check "W2211-A the three starts say Running through the one proc: a plain run (ase::ui::run_started), a campaign (ase::ui::camp_run), Re-run Point (ase::ui::campres_rerun); and that proc makes the one call where the status becomes Running" \
        [list [ws_body ::ase::ui::run_started {ase::ui::set_status $key running}] \
              [ws_body ::ase::ui::camp_run {ase::ui::set_status $key running}] \
              [ws_body ::ase::ui::campres_rerun {ase::ui::set_status $key running}] \
              [ws_body ::ase::ui::set_status {if {$what eq {running}} { catch {ase::ui::plot_why $key} }}]] {1 1 1 1}
    np_close $key
}

if {$GUI} {
    group W2211-1 {
        set key [np_nothing g1]
        set up [list [np_why $key] [np_vnote $key]]
        ## the next run starts, and fails: no plot is made
        pcall ase::ui::set_status $key running
        set run [list [np_why $key] [np_vnote $key]]
        set ::execute(exitcode,last) 1
        catch {ase::session_setattr $key stopped 0}
        pcall ase::ui::run_finished $key
        update
        check "W2211-1 THE CARD: after a run that plots nothing the short form is up in both places; THE NEXT RUN'S START TAKES BOTH (the Waveforms window's row kept `Nothing plotted: ...` about the run before); that run fails and neither comes back" \
            [list $up $run [list [np_why $key] [np_vnote $key]] [llength [rw_said {*Nothing plotted*}]]] \
            [list [list $WHY_NS $WHY_NS] {{} {}} {{} {}} 0]
        check "W2211-1 no background error" $::rw_bg {}
        np_close $key
    }
    group W2211-2 {
        set key [np_nothing g2]
        pcall ase::ui::set_status $key running
        set run [list [np_why $key] [np_vnote $key]]
        ## the plot button: the results file still plots nothing
        rw_hush
        rw_plot $key
        set again [list [np_why $key] [np_vnote $key]]
        ## a run that starts, ends well and plots nothing: up again after its plot
        pcall ase::ui::set_status $key running
        set mid [list [np_why $key] [np_vnote $key]]
        rw_finished $key
        check "W2211-2 THE WORD COMES BACK WITH ITS CAUSE: the next press of the plot button, where the results file still plots nothing, puts both up again; a run that starts takes both, and when it ends well and again plots nothing both are up after its plot" \
            [list $run $again $mid [list [np_why $key] [np_vnote $key]]] \
            [list {{} {}} [list $WHY_NS $WHY_NS] {{} {}} [list $WHY_NS $WHY_NS]]
        check "W2211-2 no background error" $::rw_bg {}
        np_close $key
    }
    group W2211-3 {
        set key [np_nothing g3]
        ## a launch that is refused before it starts: Error, never Running
        pcall ase::ui::set_status $key fail
        check "W2211-3 A LAUNCH REFUSED BEFORE IT STARTS (the status becomes Error and never Running): the line over the ASE-L status bar goes with the status word, as every line there does, and the Waveforms window's row keeps the word: no run has started since the one it speaks of" \
            [list [np_why $key] [np_vnote $key]] [list {} $WHY_NS]
        pcall ase::ui::set_status $key running
        check "W2211-3 ...and the run that then starts takes it" [list [np_why $key] [np_vnote $key]] {{} {}}
        check "W2211-3 no background error" $::rw_bg {}
        np_close $key
    }
} else {
    puts "skip: W2211-1, W2211-2, W2211-3 need a display (the line over the session's status bar and the Waveforms window's status row)"
}

rw_bgcheck
catch {xschem raw clear}
catch {test_scratch_drop $scratch}
puts "----"
puts "test_short_forms_go_at_run_start_2211: $npass passed, $fail failed"
# `RESULT:` stays last: the regression publishes a case's last `RESULT:` line.
if {$fail == 0} { puts "OVERALL: ok ($npass checks)"
                  puts "RESULT: ALL PASS ($npass checks)" } else { puts "RESULT: $fail FAILED ($npass passed)" }
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
