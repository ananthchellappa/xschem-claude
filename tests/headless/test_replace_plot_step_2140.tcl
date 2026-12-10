# tests/headless/test_replace_plot_step_2140.tcl -- issue 2140: under the
# destination Replace, a plot of ASE-L's rows that finds none of them to take
# out of the Waveforms window is an undo step too.
#
# The user's card
# (`under-replace-a-plot-that-takes-none-of-ase-ls-rows-out-is-no-undo-step`,
# answered `step`): "Such a plot takes a step too. Each plot is then one `u`."
#
# Issue    doc/claude/issues/2140-*.md
# Code     src/ase_window.tcl ase::ui::auto_plot (where wviewer::owned_clear
#          answers that nothing left, the step is taken with
#          wviewer::plot_undo_open and closed with wviewer::plot_undo_close,
#          marked as the step of a plot under Append is)
# Fixture  tests/headless/ase_rows_lib.tcl (its header)
#
# Bands (both arms unless said)
#   U2140-1  the card's steps: the undo list is one step longer after the plot
#            into the emptied viewer, and the step is named a plot's step
#   U2140-2  a plot whose only row is refused draws nothing: no step
#   U2140-3  a second plot of the same rows: as before this issue
#   U2140-4  the plot that opens the Waveforms window is no step, as before
#   U2140-5  (display) the card's steps: one `u` ends on the empty strip, a
#            second on the plot before; `U` twice brings both back
#   U2140-6  (display) the plot button beside a waveform plotted by hand: `u`
#            takes the plot's rows off and the hand's waveform stays; a
#            finished run's plot in that state is no step, as before
#   U2140-7  (display) with an edit of the user's before the plot: `u` takes
#            the plot off and leaves the edit
#   U2140-8  (display) a plot into the emptied viewer that brings another
#            analysis in view: the step of a run's plot; `u` ends on the
#            empty strip as it stood, `U` and a new plot draw on the right X
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_replace_plot_step_2140
#   tests/headless/run_suites.sh test_replace_plot_step_2140

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
set scratch [test_scratch replace_plot_step_2140]

set R_LP   {name lp expr lp plot 1 save 0}
set R_DIV  {name div expr div plot 1 save 0}
set R_PH   {name phlp expr ph(lp) plot 1 save 0}

proc us_open {sub outs an} {
    set key [rw_session $sub $outs $an]
    if {$::GUI} { rw_window $key } else { rw_stub }
    return $key
}
proc us_close {key} {
    if {$::GUI} {
        catch {wviewer::close $key}
        catch {ase::ui::close $key}
        update
    } else { rw_unstub $key }
    catch {ase::session_close $key}
}
proc us_outs {key outs} {
    pcall ase::session_update $key [dict replace [ase::session_state $key] outputs $outs]
}
proc us_depth {key} { return [lindex [pcall wviewer::history_depth $key] 0] }
## the mark the last step of the undo list carries (its fourth word)
proc us_mark {key} {
    if {![info exists ::wviewer::undo_hist($key)]} { return - }
    return [lindex [lindex $::wviewer::undo_hist($key) end] 3]
}
## the card's steps up to the plot into the emptied viewer -> the depths
proc us_card {key} {
    rw_plot $key
    set d1 [us_depth $key]
    rw_row_set $key lp plot 0
    rw_row_set $key div plot 0
    rw_plot $key
    set d2 [us_depth $key]
    rw_row_set $key lp plot 1
    rw_plot $key
    return [list $d1 $d2 [us_depth $key]]
}

group U2140-1 {
    set key [us_open u1 [list $R_LP $R_DIV] $::RW_AC]
    lassign [us_card $key] d1 d2 d3
    check "U2140-1 THE CARD'S STEPS (a plot of `lp div`; both Plot boxes unticked and the plot button: an empty strip; `lp` ticked again and the plot button): the plot into the emptied viewer adds ONE step to the undo list (it added none: one `u` then went back across two plots)" \
        [list [rw_legend $key] [expr {$d2 - $d1}] [expr {$d3 - $d2}]] {lp 1 1}
    check "U2140-1 ...and the step is named a plot's step, as the step of a plot under Append that kept the data in view is (issue 2072): `u` puts the sheet of before the plot back exactly; its `u` is a comment in the session log, for the plot is not in the log" [us_mark $key] plot
    us_close $key
}

group U2140-2 {
    set key [us_open u2 [list $R_LP $R_DIV] $::RW_TR]
    rw_plot $key
    rw_row_set $key lp plot 0
    rw_row_set $key div plot 0
    rw_plot $key
    set dz [us_depth $key]
    rw_plot $key
    check "U2140-2 fixture: the plot button pressed once more with no row ticked, nothing of ASE-L's in the viewer: nothing changes and no step is taken" \
        [list [rw_legend $key] [expr {[us_depth $key] - $dz}]] {{{}} 0}
    ## the transient is in view: a phase row is refused before it reaches the viewer
    us_outs $key [list $R_PH]
    set d0 [us_depth $key]
    rw_hush
    rw_plot $key
    check "U2140-2 A PLOT THAT DRAWS NOTHING (its only row, a phase over the transient, is refused) into the emptied viewer: the strip is as it was and the undo list is no longer (no step whose `u` would show nothing)" \
        [list [rw_legend $key] [expr {[us_depth $key] - $d0}] [llength [rw_said {ase: cannot auto-plot 'phlp'*}]]] {{{}} 0 1}
    us_close $key
}

group U2140-3 {
    set key [us_open u3 [list $R_LP $R_DIV] $::RW_AC]
    rw_plot $key
    set d0 [us_depth $key]
    rw_plot $key
    check "U2140-3 A SECOND PLOT OF THE SAME ROWS is as it was before this issue: one step, the one taken where ASE-L's rows leave the viewer, with its mark" \
        [list [rw_legend $key] [expr {[us_depth $key] - $d0}] [us_mark $key]] {{{lp div}} 1 replace}
    us_close $key
}

group U2140-4 {
    set key [us_open u4 [list $R_LP $R_DIV] $::RW_AC]
    rw_plot $key
    check "U2140-4 THE PLOT THAT OPENS THE WAVEFORMS WINDOW is no step, as before this issue: there is no sheet before it to go back to (the issue's Open list has the other reading)" \
        [list [rw_legend $key] [us_depth $key]] {{{lp div}} 0}
    us_close $key
}

if {$GUI} {
    group U2140-8 {
        set key [us_open u8 [list $R_LP $R_DIV] $::RW_AC]
        rw_plot $key
        rw_row_set $key lp plot 0
        rw_row_set $key div plot 0
        rw_plot $key
        ## the session set to its transient, not run again: the next plot reads the transient
        rw_analyses $key $::RW_TR
        rw_row_set $key lp plot 1
        set b [list [rw_legend $key] [rw_logs $key]]
        rw_plot $key
        set m [us_mark $key]
        set p [list [rw_cur $key] [rw_legend $key] [rw_logs $key]]
        rw_key $key <Key-u>
        set u1 [list [rw_legend $key] [rw_logs $key]]
        rw_key $key <Key-U>
        set r1 [list [rw_legend $key] [rw_logs $key]]
        rw_key $key <Key-u>
        rw_plot $key
        check "U2140-8 A PLOT INTO THE EMPTIED VIEWER THAT BRINGS ANOTHER ANALYSIS IN VIEW (the AC plot emptied, then the transient plotted on a linear X): the step is the step of a run's plot, as Replace's own is and as Append's is there; one `u` ends on the empty strip as it stood before the plot (an empty strip keeps the X it had, here the AC's logarithmic one: the issue's Limits); `U` brings the plot back on the linear X, and so does the plot button pressed after a second `u`" \
            [list $b $m $p [expr {$u1 eq $b}] $r1 [list [rw_legend $key] [rw_logs $key]]] {{{{}} 1} replace {tran lp 0} 1 {lp 0} {lp 0}}
        check "U2140-8 no background error" $::rw_bg {}
        us_close $key
    }
    group U2140-5 {
        set key [us_open u5 [list $R_LP $R_DIV] $::RW_AC]
        us_card $key
        check "U2140-5 fixture: the card's steps end on `lp` alone" [rw_legend $key] lp
        set had [rw_key $key <Key-u>]
        check "U2140-5 ONE `u` OVER THE WAVEFORMS WINDOW ENDS ON THE EMPTY STRIP, the sheet before the last plot (it went back to `lp div`: the last plot off AND the emptying before it undone)" \
            [list $had [rw_legend $key]] {1 {{}}}
        rw_key $key <Key-u>
        check "U2140-5 ...a second `u` takes the emptying back: `lp div`" [rw_legend $key] {{lp div}}
        rw_key $key <Key-U>
        set l1 [rw_legend $key]
        rw_key $key <Key-U>
        check "U2140-5 ...`U` twice brings both back, one press each: the empty strip, then `lp`" [list $l1 [rw_legend $key]] {{{}} lp}
        check "U2140-5 no background error" $::rw_bg {}
        us_close $key
    }
    group U2140-6 {
        set key [us_open u6 [list $R_LP] $::RW_AC]
        pcall wviewer::open $key
        rw_ready $key
        pcall wviewer::attach_raw $key $::rw_raw ac {}
        pcall wviewer::add_trace $key 0 v(div)
        update
        set l0 [rw_legend $key]
        rw_plot $key
        set l1 [concat {*}[rw_legend $key]]
        rw_key $key <Key-u>
        check "U2140-6 THE PLOT BUTTON INTO A VIEWER THAT HOLDS ONLY A WAVEFORM PLOTTED BY HAND: `u` takes the plot's row off and nothing more; the hand's waveform stays (the plot was no step, and `u` took the hand's waveform off with it)" \
            [list $l0 [expr {[lsearch -exact $l1 lp] >= 0}] [concat {*}[rw_legend $key]]] {v(div) 1 v(div)}
        us_close $key
        ## a finished run's plot in the same state: no step, as before (the issue's Open list)
        set key [us_open u6b [list $R_LP] $::RW_AC]
        pcall wviewer::open $key
        rw_ready $key
        pcall wviewer::attach_raw $key $::rw_raw ac {}
        pcall wviewer::add_trace $key 0 v(div)
        update
        set d0 [us_depth $key]
        rw_finished $key
        check "U2140-6 A FINISHED RUN'S PLOT in that state is no step, as before this issue: a run's plot that takes no undo point leaves the redo side standing with the run kept for it (issue 1780); the issue's Open list has the other reading" \
            [list [expr {[lsearch -exact [concat {*}[rw_legend $key]] lp] >= 0}] [expr {[us_depth $key] - $d0}]] {1 0}
        us_close $key
    }
    group U2140-7 {
        set key [us_open u7 [list $R_LP $R_DIV] $::RW_AC]
        rw_plot $key
        rw_row_set $key lp plot 0
        rw_row_set $key div plot 0
        rw_plot $key
        ## the user's own edit on the emptied sheet: a strip added by hand
        pcall wviewer::add_graph $key
        update
        set n0 [llength [rw_gs $key]]
        rw_row_set $key lp plot 1
        rw_plot $key
        rw_key $key <Key-u>
        check "U2140-7 WITH AN EDIT OF THE USER'S BEFORE THE PLOT (a strip added by hand on the emptied sheet): `u` takes the plot off and leaves the edit: the strips of before the plot, all empty (it took the strip added by hand off with the plot)" \
            [list [llength [rw_gs $key]] [concat {*}[rw_legend $key]]] [list $n0 {}]
        us_close $key
    }
} else {
    puts "skip: U2140-5 to U2140-8 need a display (the real viewer's u and U)"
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
