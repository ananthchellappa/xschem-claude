# tests/headless/test_plot_no_row_cells_2137.tcl -- issue 2137: after a plot
# that found no row ticked, the Value cells do not read `wave` beside a
# Waveforms window with nothing in it.
#
# The user's card
# (`after-the-plot-button-with-no-row-ticked-the-cells-read-wave-beside-an-empty-strip`,
# answered `cells`): "Cure (a): the cells do not read `wave` when nothing is
# in the viewer."
#
# Issue    doc/claude/issues/2137-*.md
# Code     src/ase_window.tcl ase::ui::nowave_note, ase::ui::nowave_is,
#          ase::ui::nowave_follow, ase::ui::value_cell, ase::ui::auto_plot
#          src/wave_viewer.tcl wviewer::history_step (the cells after `u`)
# Fixture  tests/headless/ase_rows_lib.tcl (its header)
#
# Bands (both arms unless said)
#   C2137-1  the plot button with no row ticked: the cells read `no curve`
#   C2137-2  the next plot that draws a row: the cells read `wave` again
#   C2137-3  under Append the earlier waveforms stay, and the cells read `wave`
#   C2137-4  no Waveforms window up: the cells read `wave`
#   C2137-5  (display) `u` brings the waveforms back and the cells with them;
#            `U` takes both away again
#   C2137-6  (display) a waveform plotted by hand is in the viewer: `wave`
#   C2137-7  (display) a finished run's plot with no row ticked
#   C2137-8  (display) what the user does next in the viewer (a Direct Plot,
#            Clear All, the window closed and opened): the mark is dropped
#            and the cells read `wave` at once, with no fill in between
#   C2137-9  (display) the issue's Limits as measured: `u`, a resize of the
#            Waveforms window, `U` leaves `wave` beside the empty viewer;
#            Clear All on the viewer that plot left empty keeps `no curve`
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_plot_no_row_cells_2137
#   tests/headless/run_suites.sh test_plot_no_row_cells_2137

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
set scratch [test_scratch plot_no_row_cells_2137]

set R_ACV  {name acv expr vf(lp) plot 1 save 0}
set R_PH   {name phlp expr ph(lp) plot 1 save 0}
set NOWAVE {ase: no waveform output has Plot ticked}

proc cw_open {sub outs an} {
    set key [rw_session $sub $outs $an]
    if {$::GUI} { rw_window $key } else { rw_stub }
    return $key
}
proc cw_close {key} {
    if {$::GUI} {
        catch {wviewer::close $key}
        catch {ase::ui::close $key}
        update
    } else { rw_unstub $key }
    catch {ase::session_close $key}
}
## the cells of the two rows, and what the legend of the viewer shows
proc cw_cells {key} { return [list [rw_cell $key acv] [rw_cell $key phlp]] }
proc cw_none {key} {
    rw_row_set $key acv plot 0
    rw_row_set $key phlp plot 0
}

group C2137-1 {
    set key [cw_open c1 [list $R_ACV $R_PH] $::RW_AC]
    rw_plot $key
    check "C2137-1 fixture: the AC plot of two rows whose Value is `wave`; both are drawn and both cells read `wave`" \
        [list [expr {[llength [concat {*}[rw_legend $key]]]}] [cw_cells $key]] {2 {wave wave}}
    cw_none $key
    check "C2137-1 fixture: the Plot box of both rows unticked, nothing pressed yet: the cells still read `wave` (the waveforms are still in the viewer)" [cw_cells $key] {wave wave}
    rw_hush
    rw_plot $key
    check "C2137-1 THE PLOT BUTTON WITH NO ROW TICKED: the line is said, the viewer holds one empty strip, and the Value cells of the rows read `no curve` (they read `wave` beside the empty strip)" \
        [list [rw_said "$NOWAVE*"] [rw_legend $key] [cw_cells $key]] [list [list $NOWAVE] {{}} {{no curve} {no curve}}]
    check "C2137-1 ...the rows' Values themselves are still `wave`: the sort, the plot's rules and the session's results see what they saw" \
        [lmap o [ase::state_get [ase::session_state $key] outputs] {string trim [ase::ui::output_value $o [ase::session_getattr $key results]]}] {wave wave}
    rw_plot $key
    check "C2137-1 ...pressed again in that state: the same cells" [cw_cells $key] {{no curve} {no curve}}
    set ::c1key $key
}

group C2137-2 {
    set key $::c1key
    rw_row_set $key acv plot 1
    rw_hush
    rw_plot $key
    check "C2137-2 THE NEXT PLOT THAT DRAWS A ROW: the row ticked again is drawn and reads `wave`; the row still unticked reads `wave` as a row whose Plot box is not ticked always did (issue 2020), for something is in the viewer again" \
        [list [concat {*}[rw_legend $key]] [cw_cells $key]] {acv {wave wave}}
    cw_close $key
}

group C2137-3 {
    set key [cw_open c3 [list $R_ACV $R_PH] $::RW_AC]
    rw_plot $key
    pcall ase::ui::set_plot_dest $key append
    cw_none $key
    rw_hush
    rw_plot $key
    check "C2137-3 UNDER APPEND the plot button with no row ticked takes nothing out: the waveforms of the earlier plot stay, and the cells read `wave` beside them" \
        [list [rw_said "$NOWAVE*"] [llength [concat {*}[rw_legend $key]]] [cw_cells $key]] [list [list $NOWAVE] 2 {wave wave}]
    pcall ase::ui::set_plot_dest $key replace
    cw_close $key
}

group C2137-4 {
    set key [rw_session c4 [list $R_ACV $R_PH] $::RW_AC]
    if {$::GUI} { rw_window $key } else { rw_stub }
    cw_none $key
    rw_hush
    set r [pcall ase::ui::plot_outputs $key]
    if {$::GUI} { update }
    check "C2137-4 NO WAVEFORMS WINDOW UP: the press opens none to show nothing, and the cells read `wave` as before (there is no empty strip beside them)" \
        [list [rw_said "$NOWAVE*"] [pcall wviewer::window_for $key] [cw_cells $key]] [list [list $NOWAVE] {} {wave wave}]
    cw_close $key
}

if {$GUI} {
    group C2137-5 {
        set key [cw_open c5 [list $R_ACV $R_PH] $::RW_AC]
        rw_plot $key
        cw_none $key
        rw_plot $key
        check "C2137-5 fixture: the plot button with no row ticked: an empty strip, the cells `no curve`" [list [rw_legend $key] [cw_cells $key]] {{{}} {{no curve} {no curve}}}
        set had [rw_key $key <Key-u>]
        check "C2137-5 `u` IN THE WAVEFORMS WINDOW brings the two waveforms back, and the cells read `wave` beside them (no cell says `no curve` beside a curve)" \
            [list $had [llength [concat {*}[rw_legend $key]]] [cw_cells $key]] {1 2 {wave wave}}
        rw_key $key <Key-U>
        check "C2137-5 `U` takes them away again: an empty strip, the cells `no curve`" [list [rw_legend $key] [cw_cells $key]] {{{}} {{no curve} {no curve}}}
        cw_close $key
    }
    group C2137-6 {
        set key [cw_open c6 [list $R_ACV $R_PH] $::RW_AC]
        rw_plot $key
        pcall wviewer::add_graph $key
        pcall wviewer::add_trace $key [expr {[llength [rw_gs $key]] - 1}] v(div)
        update
        cw_none $key
        rw_plot $key
        check "C2137-6 A WAVEFORM PLOTTED BY HAND IS IN THE VIEWER: ASE-L's rows leave, the hand's waveform stays, and the cells read `wave` as before (the rule is about a viewer with nothing in it)" \
            [list [concat {*}[rw_legend $key]] [cw_cells $key]] {v(div) {wave wave}}
        cw_close $key
    }
    group C2137-7 {
        set key [cw_open c7 [list $R_ACV $R_PH] $::RW_AC]
        rw_finished $key
        check "C2137-7 fixture: a run's plot of the two rows" [list [llength [concat {*}[rw_legend $key]]] [cw_cells $key]] {2 {wave wave}}
        cw_none $key
        rw_finished $key
        check "C2137-7 A FINISHED RUN'S PLOT WITH NO ROW TICKED leaves the same empty strip, and the cells read `no curve` there too (they read `wave`)" \
            [list [rw_legend $key] [cw_cells $key]] {{{}} {{no curve} {no curve}}}
        cw_close $key
    }
    ## what the user does NEXT in the viewer, each cell read as the pane shows
    ## it then, with no fill of the pane asked in between
    group C2137-8 {
        set key [cw_open c8 [list $R_ACV $R_PH] $::RW_AC]
        rw_plot $key
        cw_none $key
        rw_plot $key
        set c0 [cw_cells $key]
        pcall ase::ui::dp_finish $key {v(div)}
        update
        check "C2137-8 A DIRECT PLOT INTO THE VIEWER THAT THE PLOT WITH NO ROW LEFT EMPTY: the mark of that plot is dropped and the cells read `wave` at once, beside the waveform (they went on reading `no curve` until the pane was filled for another reason)" \
            [list $c0 [concat {*}[rw_legend $key]] [info exists ::ase::ui::nowave($key)] [cw_cells $key]] {{{no curve} {no curve}} v(div) 0 {wave wave}}
        pcall wviewer::clear_all $key
        update
        set c1 [cw_cells $key]
        pcall ase::ui::refresh_output_values $key
        update
        check "C2137-8 ...THAT WAVEFORM CLEARED BY HAND (Clear All): the cells read `wave`, as a viewer emptied by hand always did, and go on reading it after a fill of the pane (they read `wave` and turned to `no curve` at the next fill)" \
            [list [rw_legend $key] $c1 [cw_cells $key]] {{{}} {wave wave} {wave wave}}
        cw_close $key
        set key [cw_open c8b [list $R_ACV $R_PH] $::RW_AC]
        rw_plot $key
        cw_none $key
        rw_plot $key
        set c0 [cw_cells $key]
        catch {wviewer::close $key}
        update
        set c1 [cw_cells $key]
        pcall wviewer::open $key
        rw_ready $key
        update
        check "C2137-8 THE WAVEFORMS WINDOW CLOSED after the plot with no row: the mark goes with the window and the cells read `wave` at once (they read `no curve` with no viewer up); opened again, one empty strip, they read `wave` as before this issue (they read `no curve` again: the mark outlived the window)" \
            [list $c0 $c1 [info exists ::ase::ui::nowave($key)] [rw_legend $key] [cw_cells $key]] {{{no curve} {no curve}} {wave wave} 0 {{}} {wave wave}}
        ## an empty viewer that the user only looks at keeps the mark: a strip added, a zoom
        cw_close $key
        set key [cw_open c8c [list $R_ACV $R_PH] $::RW_AC]
        rw_plot $key
        cw_none $key
        rw_plot $key
        pcall wviewer::add_graph $key
        update
        check "C2137-8 A CHANGE THAT PUTS NO WAVEFORM IN (a strip added by hand to the empty viewer) keeps the cells on `no curve`: the viewer still holds nothing" \
            [list [llength [rw_legend $key]] [concat {*}[rw_legend $key]] [info exists ::ase::ui::nowave($key)] [cw_cells $key]] {2 {} 1 {{no curve} {no curve}}}
        check "C2137-8 no background error" $::rw_bg {}
        cw_close $key
    }
    ## the issue's Limits, as measured: two sights that stay
    group C2137-9 {
        set key [cw_open c9 [list $R_ACV $R_PH] $::RW_AC]
        rw_plot $key
        cw_none $key
        rw_plot $key
        rw_key $key <Key-u>
        rw_width $key [expr {[winfo width [rw_drw $key]] + 60}]
        update
        set back [list [llength [concat {*}[rw_legend $key]]] [cw_cells $key]]
        rw_key $key <Key-U>
        check "C2137-9 THE ISSUE'S LIMITS, AS MEASURED: `u`, A RESIZE OF THE WAVEFORMS WINDOW, then `U`: the strips were rebuilt while the waveforms were back, which ends the mark of the plot with no row as a waveform put in by hand does, so after the `U` the cells read `wave` beside the empty viewer (with nothing between the two keys they read `no curve`: row C2137-5)" \
            [list $back [concat {*}[rw_legend $key]] [info exists ::ase::ui::nowave($key)] [cw_cells $key]] {{2 {wave wave}} {} 0 {wave wave}}
        cw_close $key
        set key [cw_open c9b [list $R_ACV $R_PH] $::RW_AC]
        rw_plot $key
        cw_none $key
        rw_plot $key
        pcall wviewer::clear_all $key
        update
        check "C2137-9 ...A HAND ACTION THAT PUTS NO WAVEFORM IN (Clear All on the viewer that plot left empty) keeps the cells on `no curve`" \
            [list [concat {*}[rw_legend $key]] [info exists ::ase::ui::nowave($key)] [cw_cells $key]] {{} 1 {{no curve} {no curve}}}
        check "C2137-9 no background error" $::rw_bg {}
        cw_close $key
    }
} else {
    puts "skip: C2137-5 to C2137-9 need a display (the real viewer's u and U, a waveform plotted by hand, a finished run's plot, a Direct Plot, Clear All, the window's close and its resize)"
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
