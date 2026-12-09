# tests/headless/test_wave_other_doors_no_curve_2064.tcl -- issue 2064: the
# other doors that bring the waveforms to another result say the rows with no
# curve too, and Ctrl-R says truly that the result's file is gone or ends early.
#
# The user's card
# (`other-doors-onto-another-result-do-not-say-the-rows-with-no-curve`,
# answered `say`): "Say the rows with no curve at those doors too, and say
# truly that the file is gone or ends early."
#
# Issue    doc/claude/issues/2064-*.md
# Code     src/wave_viewer.tcl wviewer::door_undrawn, wviewer::reload_gone,
#          wviewer::raw_short, wviewer::reload, wviewer::rawbar_load
#          src/ase_window.tcl ase::ui::reload_undrawn (the line's words),
#          ase::ui::auto_plot (no row ticked), ase::ui::dp_finish,
#          ase::ui::pd_finish
# Fixture  tests/headless/ase_rows_lib.tcl, tests/headless/wave_sentences_lib.tcl
#
# Bands (both arms)
#   P2064-1  the line's words name no door; each door asks the reload's own rule
#   P2064-2  a results file that ends before the points its headers count
# Bands (display arm only)
#   P2064-3  a file typed in the viewer's own bar; the cure followed
#   P2064-4  a Direct Plot onto another analysis
#   P2064-5  a Plot Difference onto another analysis
#   P2064-6  the plot button with no row ticked
#   P2064-7  Ctrl-R with the result's file gone
#   P2064-8  Ctrl-R on a file cut to a third of its length
#   P2064-9  a row written for ANOTHER analysis than the result read is taken
#            out and said at a typed file, a Direct Plot, a Plot Difference
#            (both ways); what is drawn is held against the file's own bytes,
#            read by Python (tests/headless/raw_points.py); each cure followed;
#            `u` after the Direct Plot
#   P2064-10 an expression with no curve at a file typed in the bar is said:
#            a row's and one plotted by hand; the cure followed
#   P2064-11 rows that differ only by their name share ONE line, at the typed
#            file and at Ctrl-R
#   P2064-12 with a result chosen in Results > Select the lines name the cure
#            of that door, and it is followed
#   P2064-13 a line that names more than one row speaks in the plural
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_wave_other_doors_no_curve_2064
#   tests/headless/run_suites.sh test_wave_other_doors_no_curve_2064
#   tests/headless/run_suites.sh --logdir test_wave_other_doors_no_curve_2064

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
source [file join [file dirname [info script]] wave_sentences_lib.tcl]
set scratch [test_scratch wave_other_doors_no_curve_2064]
set ::P_HERE [file dirname [file normalize [info script]]]

set R_LP   {name lp expr lp plot 1 save 0}
set R_PH   {name phlp expr ph(lp) plot 1 save 0}
set CURE_AC "it draws again when the viewer shows an AC analysis: Results > Select of a result that holds one, then Ctrl-R"
set PH_LINE "ase: no curve for 'phlp' (ph(lp)): Cannot plot ph(): the waveform viewer shows transient; $CURE_AC"
## the same row where the transient in view is the analysis the session itself plots: the plot's own cure
set PH_OWN "ase: no curve for 'phlp' (ph(lp)): Cannot plot ph(): the waveform viewer shows transient; tick the AC analysis, untick the transient analysis and run to plot the AC rows"

group P2064-1 {
    set key [rw_session p1 [list $R_LP $R_PH] $::RW_AC]
    rw_hush
    set rest [pcall ase::ui::reload_undrawn $key tran [list [list 1 ph(lp) phlp 0 1 ph(lp)]]]
    check "P2064-1 THE LINE NAMES NO DOOR: a row of the session with no curve is said as `ase: no curve for ...` (it said `after the reload`, which is untrue at a Direct Plot, at a file typed in the viewer's bar and at a `u`)" \
        [list $rest [rw_said {ase: no curve*}]] [list {} [list $PH_LINE]]
    check "P2064-1 each of the other doors asks the reload's own two procs through wviewer::door_undrawn: the plot button with no row ticked, a Direct Plot, a Plot Difference, a file typed in the viewer's own bar" \
        [list [ws_body ::ase::ui::auto_plot {wviewer::door_undrawn $key $zrf $sim_t}] [ws_body ::ase::ui::dp_finish {wviewer::door_undrawn $key $rf $sim_t}] \
              [ws_body ::ase::ui::pd_finish {wviewer::door_undrawn $key $rf $an}] [ws_body ::wviewer::rawbar_load {wviewer::door_undrawn $token $path}] \
              [expr {[info commands ::wviewer::door_undrawn] ne {} && [ws_body ::wviewer::door_undrawn {wviewer::undrawn $token}] && [ws_body ::wviewer::door_undrawn {wviewer::undrawn_say $token $dead $rf $type}]}]] \
        {1 1 1 1 1}
    check "P2064-1 WHICH CURE THE LINE ENDS WITH (pure): with a result of another analysis than the session's own in view, the reload's (Results > Select, then Ctrl-R); where the analysis in view is the one the session itself plots, the plot's own, by the session's ticks; asked without a session, as before this issue" \
        [list [pcall ase::ui::reload_nocurve_why ph(lp) tran ph(lp) [ase::session_state $key]] \
              [pcall ase::ui::reload_nocurve_why ph(lp) tran ph(lp) [dict replace [ase::session_state $key] analyses $::RW_BOTH]] \
              [pcall ase::ui::reload_nocurve_why ph(lp) tran ph(lp) [dict replace [ase::session_state $key] analyses $::RW_TR]] \
              [pcall ase::ui::reload_nocurve_why ph(lp) tran ph(lp)]] \
        [list "Cannot plot ph(): the waveform viewer shows transient; $CURE_AC" \
              "Cannot plot ph(): the waveform viewer shows transient; untick the transient analysis and press ~ to plot the AC rows" \
              "Cannot plot ph(): the waveform viewer shows transient; tick the AC analysis, untick the transient analysis and run to plot the AC rows" \
              "Cannot plot ph(): the waveform viewer shows transient; $CURE_AC"]
    check "P2064-1 a door asked of a viewer that is not there says nothing" [list [pcall wviewer::door_undrawn no/such/viewer] [rw_said {wviewer: trace*}]] {0 {}}
    catch {ase::session_close $key}
}

group P2064-2 {
    set d [file join $scratch short]
    file mkdir $d
    set whole [file join $d whole.raw]
    ws_tran_file $whole 300
    set cut [file join $d cut.raw]
    set f [open $whole r] ; fconfigure $f -translation binary ; set bytes [read $f] ; close $f
    set f [open $cut w] ; fconfigure $f -translation binary ; puts -nonewline $f [string range $bytes 0 [expr {[string length $bytes] / 3}]] ; close $f
    set three [file join $d three.raw]
    ws_three_file $three
    set f [open $three r] ; fconfigure $f -translation binary ; set b3 [read $f] ; close $f
    set cut3 [file join $d cut3.raw]
    set f [open $cut3 w] ; fconfigure $f -translation binary ; puts -nonewline $f [string range $b3 0 end-9] ; close $f
    set asc [file join $d ascii.raw]
    set f [open $asc w] ; puts -nonewline $f "Title: t\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: 2\nNo. Points: 500\nVariables:\n\t0\ttime\ttime\n\t1\tv(a)\tvoltage\nValues:\n0\t0\n\t1\n" ; close $f
    set unp [file join $d unpadded.raw]
    set f [open $unp w] ; fconfigure $f -translation binary ; puts -nonewline $f [string map [list {Flags: real} {Flags: real unpadded}] [string range $bytes 0 [expr {[string length $bytes] / 3}]]] ; close $f
    check "P2064-2 a block written `unpadded` (vectors of their own lengths) is not sized: no word about its end" [pcall wviewer::raw_short $unp] 0
    check "P2064-2 does a results file end before the points its headers count (wviewer::raw_short, the headers alone are read): a whole file of one analysis and of three no; the same cut to a third of its length, and one that lost its last nine bytes, yes; a block of text is not sized; a file that is not there no" \
        [list [pcall wviewer::raw_short $whole] [pcall wviewer::raw_short $three] [pcall wviewer::raw_short $::rw_fixture] \
              [pcall wviewer::raw_short $cut] [pcall wviewer::raw_short $cut3] [pcall wviewer::raw_short $asc] [pcall wviewer::raw_short [file join $d none.raw]]] \
        {0 0 0 1 1 0 0}
}

if {$GUI} {
    group P2064-3 {
        set key [rw_session p3 [list $R_LP $R_PH] $::RW_AC]
        set top [rw_window $key]
        rw_finished $key
        check "P2064-3 fixture: the run's AC plot, the signal and on its own strip the phase row" [list [rw_cur $key] [rw_legend $key] [rw_cell $key phlp]] {ac {lp phlp} wave}
        set f2 [file join [file dirname $::rw_raw] other_tran.raw]
        ws_tran_file $f2 60
        rw_hush
        set r [pcall wviewer::rawbar_load $key $f2]
        update
        check "P2064-3 A FILE TYPED IN THE VIEWER'S OWN BAR, a transient over the AC plot: the phase row is said ONCE, in the words of the reload, and its Value cell reads `no curve` (nothing was said and the cell read `wave`)" \
            [list $r [rw_cur $key] [rw_said {ase: no curve*}] [rw_cell $key phlp] [rw_legend $key]] [list 1 tran [list $PH_LINE] {no curve} {lp phlp}]
        rw_select $key $::rw_raw ac lastrun
        rw_hush
        rw_key $key <Control-Key-r>
        check "P2064-3 THE CURE FOLLOWED AS WRITTEN (Results > Select of a result that holds an AC analysis, then Ctrl-R): the phase draws again, its cell reads `wave`, no line" \
            [list [rw_cur $key] [rw_said {ase: no curve*}] [rw_cell $key phlp]] {ac {} wave}
        ws_close $key
    }
    group P2064-4 {
        set key [rw_session p4 [list $R_LP $R_PH] $::RW_AC]
        set top [rw_window $key]
        rw_finished $key
        ## the session set to its transient, not run again: a Direct Plot reads the transient
        rw_analyses $key $::RW_TR
        rw_hush
        set r [pcall ase::ui::dp_finish $key {v(div)}]
        update
        check "P2064-4 A DIRECT PLOT that brings the waveforms to the transient: the phase row that followed the read is said once and its cell reads `no curve` (nothing was said of it and the cell read `wave`). THE CURE IS THE PLOT'S OWN here: the transient in view is the analysis the session itself plots, and the Select form lists no result of the AC analysis" \
            [list $r [rw_cur $key] [rw_said {ase: no curve*}] [rw_cell $key phlp]] [list 1 tran [list $PH_OWN] {no curve}]
        rw_hush
        set r [pcall ase::ui::dp_finish $key {v(lp)}]
        update
        check "P2064-4 ONCE: a second Direct Plot on the result already in view reads it again and says nothing more of the row; its cell still reads `no curve`" \
            [list $r [rw_cur $key] [rw_said {ase: no curve*}] [rw_cell $key phlp]] {1 tran {} {no curve}}
        ## the cure as the line writes it: the AC analysis ticked, the transient unticked, a run
        rw_analyses $key $::RW_AC
        rw_hush
        rw_finished $key
        check "P2064-4 THAT CURE FOLLOWED AS WRITTEN (the AC analysis ticked, the transient unticked, a run): the phase row is plotted, its cell reads `wave`, no line" \
            [list [rw_cur $key] [expr {[lsearch -exact [concat {*}[rw_legend $key]] phlp] >= 0}] [lmap d [pcall wviewer::undrawn $key] {lindex $d 2}] [rw_said {ase: no curve*}] [rw_cell $key phlp]] {ac 1 {} {} wave}
        check "P2064-4 no background error" $::rw_bg {}
        ws_close $key
    }
    group P2064-5 {
        set key [rw_session p5 [list $R_LP $R_PH] $::RW_AC]
        set top [rw_window $key]
        rw_finished $key
        rw_analyses $key $::RW_TR
        rw_hush
        set r [pcall ase::ui::pd_finish $key tran v(lp) v(div)]
        update
        check "P2064-5 A PLOT DIFFERENCE in that state: the same line, once, and the cell" \
            [list $r [rw_cur $key] [rw_said {ase: no curve*}] [rw_cell $key phlp]] [list 1 tran [list $PH_OWN] {no curve}]
        check "P2064-5 no background error" $::rw_bg {}
        ws_close $key
    }
    group P2064-6 {
        set key [rw_session p6 [list $R_LP] $::RW_AC]
        set top [rw_window $key]
        rw_finished $key
        pcall wviewer::add_graph $key
        pcall wviewer::add_trace $key 1 ph(div)
        update
        rw_row_set $key lp plot 0
        rw_select $key $::rw_raw tran lastrun
        rw_hush
        rw_plot $key
        check "P2064-6 THE PLOT BUTTON WITH NO ROW TICKED, the run's transient selected: the phase plotted by hand that the transient cannot draw is said by the viewer's one line, once (nothing was said)" \
            [list [rw_cur $key] [rw_said {wviewer: trace*no curve*}] [rw_said {ase: no curve*}]] \
            [list tran [list "wviewer: trace 'ph(div)' has no curve: [wviewer::db_label $::rw_raw tran] holds no such signal; it draws again when the viewer shows a result that holds it"] {}]
        ws_close $key
    }
    group P2064-7 {
        set key [rw_session p7 [list $R_LP] $::RW_TR]
        set top [rw_window $key]
        rw_finished $key
        set l0 [rw_legend $key]
        file delete -force $::rw_raw
        rw_hush
        rw_key $key <Control-Key-r>
        check "P2064-7 CTRL-R WITH THE RESULT'S FILE GONE: the line says that the file is no longer where it was (it said `no result file is attached to this window`, though one was), and the waveforms stay" \
            [list [rw_said {wviewer: nothing to reload*}] [expr {[rw_legend $key] eq $l0}]] \
            [list [list "wviewer: nothing to reload: tbrw_ase.raw is no longer in [file dirname $::rw_raw]; the viewer shows what it showed"] 1]
        ws_close $key
        ## a window that never read a file: the older sentence stays, and is true there
        set key [rw_session p7b [list $R_LP] $::RW_TR]
        file delete -force $::rw_raw
        pcall wviewer::open $key
        rw_ready $key
        rw_hush
        set r [pcall wviewer::reload $key]
        check "P2064-7 a window that never read a file keeps the older sentence, which is true of it" \
            [list $r [rw_said {wviewer: nothing to reload*}]] [list 0 [list {wviewer: nothing to reload: no result file is attached to this window}]]
        ws_close $key
    }
    group P2064-8 {
        set key [rw_session p8 [list $R_LP] $::RW_TR]
        ws_tran_file $::rw_raw 300
        ws_results $key
        set top [rw_window $key]
        rw_finished $key
        rw_hush
        rw_key $key <Control-Key-r>
        check "P2064-8 fixture: Ctrl-R on a whole file says its one line and nothing about its end" \
            [list [rw_cur $key] [llength [rw_said {wviewer: reloaded tbrw_ase.raw (tran)*}]] [rw_said {*ends early*}]] {tran 1 {}}
        set f [open $::rw_raw r] ; fconfigure $f -translation binary ; set bytes [read $f] ; close $f
        set f [open $::rw_raw w] ; fconfigure $f -translation binary ; puts -nonewline $f [string range $bytes 0 [expr {[string length $bytes] / 3}]] ; close $f
        rw_hush
        rw_key $key <Control-Key-r>
        check "P2064-8 CTRL-R ON THE FILE CUT TO A THIRD OF ITS LENGTH: it is read, and one line says that it ends early (it was reloaded without a word)" \
            [list [llength [rw_said {wviewer: reloaded tbrw_ase.raw (tran)*}]] [rw_said {*ends early*}]] \
            [list 1 [list "wviewer: tbrw_ase.raw ends early: its file holds fewer points than its header counts, and the curves end where the file does"]]
        ws_close $key
    }
    ## ---- a row of another analysis at the doors; what is drawn against the file ----
    set R_ACV {name acv expr vf(lp) plot 1 save 0}
    set R_TRV {name trv expr vt(lp) plot 1 save 0}
    set SEL_AC "select a result that holds an AC analysis in Results > Select and press ~ to plot the AC rows"
    set ACV_SEL "ase: no curve for 'acv' (vf(lp)): Cannot plot vf(): the waveform viewer shows transient; $SEL_AC"
    set ACV_OWN "ase: no curve for 'acv' (vf(lp)): Cannot plot vf(): the waveform viewer shows transient; tick the AC analysis, untick the transient analysis and run to plot the AC rows"
    proc p_has {key label} { expr {[lsearch -exact [concat {*}[rw_legend $key]] $label] >= 0} }
    ## the numbers the viewer holds for the waveform shown under `label` ({} when none is)
    proc p_drawn {key label} {
        foreach G [rw_gs $key] {
            foreach t [wviewer::dget $G traces {}] {
                if {[wviewer::trace_label $t] ne $label} { continue }
                if {[catch { xschem new_schematic switch [rw_drw $key] ; set v [xschem raw values [wviewer::dget $t vec {}]] } e]} { return ERR:$e }
                return $v
            }
        }
        return {}
    }
    ## the same variable read from the file's own bytes by Python, not by the product
    set ::P_PY [auto_execok python3]
    ## (P2064_NO_PYTHON=1 runs the band as a machine without python3 would)
    if {[info exists ::env(P2064_NO_PYTHON)]} { set ::P_PY {} }
    proc p_file {file word var args} {
        if {$::P_PY eq {}} { return NOPYTHON }
        if {[catch {exec {*}$::P_PY [file join $::P_HERE raw_points.py] $file $word $var {*}$args} r]} { return ERR:$r }
        return $r
    }
    proc p_same {a b} {
        ## without python3 the comparison is not made (one `skip:` line below says so)
        if {$::P_PY eq {}} { return same }
        if {[string match ERR:* $a] || [string match ERR:* $b]} { return "$a / $b" }
        if {![llength $a] || [llength $a] != [llength $b]} { return "[llength $a] values against [llength $b]" }
        foreach x $a y $b { if {abs($x - $y) > 1e-6 * (abs($y) > 1 ? abs($y) : 1)} { return "$x against $y" } }
        return same
    }
    if {$::P_PY eq {}} {
        puts "skip: P2064-9, the comparisons of what is drawn against the file's own bytes need python3 (every other claim of the band is held: the row out, its cell, its line, `u`, the cure followed)"
    }
    group P2064-9 {
        ## a file typed in the viewer's own bar
        set key [rw_session p9a [list $R_LP $R_ACV $R_PH] $::RW_AC]
        set top [rw_window $key]
        rw_finished $key
        pcall wviewer::add_graph $key
        pcall wviewer::add_trace $key [expr {[llength [rw_gs $key]] - 1}] v(div)
        update
        check "P2064-9 fixture: the AC plot; under the AC row `acv` the viewer holds the AC magnitude of the net as the FILE holds it (read by Python); a net plotted by hand beside" \
            [list [rw_cur $key] [p_same [p_drawn $key acv] [p_file $::rw_raw AC v(lp) mag]] [rw_cell $key acv] [p_has $key v(div)]] {ac same wave 1}
        set f2 [file join [file dirname $::rw_raw] other_tran.raw]
        ws_tran_file $f2 60
        rw_hush
        set r [pcall wviewer::rawbar_load $key $f2]
        update
        check "P2064-9 A FILE TYPED IN THE BAR, a transient: the AC row is NOT drawn from it: its waveform leaves the viewer, its cell reads `no curve`, ONE line names it with the cure (it was drawn from the transient's `v(lp)` under the row's name, its cell `wave`, and nothing was said of it)" \
            [list $r [rw_cur $key] [p_has $key acv] [rw_cell $key acv] [rw_said {ase: no curve for 'acv'*}]] [list 1 tran 0 {no curve} [list $ACV_SEL]]
        check "P2064-9 ...what stays is as it was: the row that names no analysis is drawn, from the typed file's own numbers; the net plotted by hand stays; the row is still in the table" \
            [list [p_same [p_drawn $key lp] [p_file $f2 Transient v(lp)]] [p_has $key v(div)] [expr {[rw_cell $key acv] ne {NOROW}}]] {same 1 1}
        rw_select $key $::rw_raw ac lastrun
        rw_hush
        rw_plot $key
        check "P2064-9 THE CURE FOLLOWED AS WRITTEN (a result that holds an AC analysis selected in Results > Select, the plot button): the row is drawn again, the AC magnitude of the file, and its cell reads `wave`" \
            [list [rw_cur $key] [p_same [p_drawn $key acv] [p_file $::rw_raw AC v(lp) mag]] [rw_cell $key acv] [rw_said {ase: no curve*}]] {ac same wave {}}
        ws_close $key
        ## a Direct Plot
        set key [rw_session p9b [list $R_LP $R_ACV $R_PH] $::RW_AC]
        set top [rw_window $key]
        rw_finished $key
        rw_analyses $key $::RW_TR
        rw_hush
        set r [pcall ase::ui::dp_finish $key {v(div)}]
        update
        check "P2064-9 A DIRECT PLOT that reads the transient: the AC row leaves the viewer, its cell reads `no curve`, one line names it with the cure this state can follow (it was drawn from the transient, cell `wave`, no word)" \
            [list $r [rw_cur $key] [p_has $key acv] [rw_cell $key acv] [rw_said {ase: no curve for 'acv'*}]] [list 1 tran 0 {no curve} [list $ACV_OWN]]
        check "P2064-9 ...the Direct Plot's own curve is drawn, and the row that names no analysis: both the transient's numbers of the file" \
            [list [p_same [p_drawn $key v(div)] [p_file $::rw_raw Transient v(div)]] [p_same [p_drawn $key lp] [p_file $::rw_raw Transient v(lp)]]] {same same}
        rw_hush
        rw_key $key <Key-u>
        check "P2064-9 `u` right after it takes the plot's net out and nothing more: the AC row left BEFORE the plot's undo point, so it is not brought back over the transient, and nothing is said a second time (the join row for the `u` of another item of this round)" \
            [list [rw_cur $key] [p_has $key v(div)] [p_has $key acv] [p_has $key lp] [rw_said {ase: no curve*}] [rw_cell $key acv]] {tran 0 0 1 {} {no curve}}
        rw_key $key <Key-U>
        check "P2064-9 ...and Shift-u brings the net back, the AC row not, without a line" \
            [list [p_has $key v(div)] [p_has $key acv] [rw_said {ase: no curve*}]] {1 0 {}}
        rw_analyses $key $::RW_AC
        rw_hush
        rw_finished $key
        check "P2064-9 THAT CURE FOLLOWED (the AC analysis ticked, the transient unticked, a run): the AC row is plotted, the AC magnitude of the file, cell `wave`" \
            [list [rw_cur $key] [p_same [p_drawn $key acv] [p_file $::rw_raw AC v(lp) mag]] [rw_cell $key acv]] {ac same wave}
        ws_close $key
        ## a Plot Difference
        set key [rw_session p9c [list $R_LP $R_ACV $R_PH] $::RW_AC]
        set top [rw_window $key]
        rw_finished $key
        rw_analyses $key $::RW_TR
        set n0 [llength [concat {*}[rw_legend $key]]]
        rw_hush
        set r [pcall ase::ui::pd_finish $key tran v(lp) v(div)]
        update
        check "P2064-9 A PLOT DIFFERENCE in that state: the same: the AC row out, its cell, its one line; the difference is drawn (one waveform more than the two that stay)" \
            [list $r [rw_cur $key] [p_has $key acv] [rw_cell $key acv] [rw_said {ase: no curve for 'acv'*}] [expr {[llength [concat {*}[rw_legend $key]]] - $n0}]] [list 1 tran 0 {no curve} [list $ACV_OWN] 0]
        ws_close $key
        ## the other way round: a transient row, a Direct Plot that reads the AC analysis
        set key [rw_session p9d [list $R_LP $R_TRV] $::RW_TR]
        set top [rw_window $key]
        rw_finished $key
        check "P2064-9 fixture, the other way: the transient plot; under `trv` the transient's numbers of the file" \
            [list [rw_cur $key] [p_same [p_drawn $key trv] [p_file $::rw_raw Transient v(lp)]]] {tran same}
        rw_analyses $key $::RW_AC
        rw_hush
        set r [pcall ase::ui::dp_finish $key {v(div)}]
        update
        check "P2064-9 A DIRECT PLOT that reads the AC analysis: the transient row leaves the viewer and is said with its cure (it showed the AC magnitude under the transient row's name); the row that names no analysis shows the AC magnitude of the file" \
            [list $r [rw_cur $key] [p_has $key trv] [rw_cell $key trv] [rw_said {ase: no curve for 'trv'*}] [p_same [p_drawn $key lp] [p_file $::rw_raw AC v(lp) mag]]] \
            [list 1 ac 0 {no curve} [list "ase: no curve for 'trv' (vt(lp)): Cannot plot vt(): the waveform viewer shows AC; tick the transient analysis and run to plot the transient rows"] same]
        rw_analyses $key $::RW_TR
        rw_hush
        rw_finished $key
        check "P2064-9 THAT CURE FOLLOWED (the transient ticked, a run): the transient row is plotted, the transient's numbers of the file" \
            [list [rw_cur $key] [p_same [p_drawn $key trv] [p_file $::rw_raw Transient v(lp)]] [rw_cell $key trv]] {tran same wave}
        check "P2064-9 no background error" $::rw_bg {}
        ws_close $key
    }
    group P2064-12 {
        ## the AC plot; the transient ticked too (by its ticks the session then plots the
        ## transient); Results > Select of the run's transient; Ctrl-R
        set key [rw_session p12 [list $R_LP $R_ACV $R_PH] $::RW_AC]
        set top [rw_window $key]
        rw_finished $key
        rw_analyses $key $::RW_BOTH
        rw_select $key $::rw_raw tran lastrun
        rw_hush
        rw_key $key <Control-Key-r>
        check "P2064-12 WITH A RESULT CHOSEN IN RESULTS > SELECT the lines name the cure of that door, whatever the session's ticks say: the taken-out AC row the select cure, the phase the reload's (they named `untick the transient analysis and press ~`, which leaves the viewer on the chosen transient and draws neither)" \
            [list [rw_cur $key] [p_has $key acv] [rw_said {ase: no curve for 'acv'*}] [rw_said {ase: no curve for 'phlp'*}]] \
            [list tran 0 [list $ACV_SEL] [list $PH_LINE]]
        rw_select $key $::rw_raw ac lastrun
        rw_hush
        rw_plot $key
        check "P2064-12 THE CURE FOLLOWED AS WRITTEN (a result that holds an AC analysis selected in Results > Select, the plot button): both rows are drawn, the AC row the file's AC magnitude, both cells `wave`, no line" \
            [list [rw_cur $key] [p_has $key acv] [p_same [p_drawn $key acv] [p_file $::rw_raw AC v(lp) mag]] [rw_cell $key acv] [rw_cell $key phlp] [rw_said {ase: no curve*}] [rw_said {ase: cannot auto-plot*}]] \
            {ac 1 same wave wave {} {}}
        check "P2064-12 no background error" $::rw_bg {}
        ws_close $key
    }
    group P2064-13 {
        ## two rows with no curve for one same cause: the line speaks of them in the plural
        set key [rw_session p13 [list $R_LP $R_PH {name ph2 expr ph(div) plot 1 save 0}] $::RW_AC]
        set top [rw_window $key]
        rw_finished $key
        set f2 [file join [file dirname $::rw_raw] other_tran.raw]
        ws_tran_file $f2 60
        rw_hush
        pcall wviewer::rawbar_load $key $f2
        update
        check "P2064-13 a line that names MORE THAN ONE row says `they draw again` (it said `it draws again` of two rows)" \
            [rw_said {ase: no curve*}] \
            [list "ase: no curve for 'phlp' (ph(lp)), 'ph2' (ph(div)): Cannot plot ph(): the waveform viewer shows transient; they draw again when the viewer shows an AC analysis: Results > Select of a result that holds one, then Ctrl-R"]
        ws_close $key
    }
    group P2064-10 {
        set key [rw_session p10 [list $R_LP {name dbr expr db(vf(lp)) plot 1 save 0}] $::RW_AC]
        set top [rw_window $key]
        rw_finished $key
        pcall wviewer::add_graph $key
        set hg [expr {[llength [rw_gs $key]] - 1}]
        pcall wviewer::add_trace $key $hg {v(lp) v(div) -}
        pcall wviewer::add_trace $key $hg ph(div)
        update
        set hx [lindex [lindex [rw_legend $key] $hg] 0]
        check "P2064-10 fixture: an expression row of ASE-L, drawn; an expression and a phase plotted by hand on a strip of their own" \
            [list [rw_cell $key dbr] [llength [lindex [rw_legend $key] $hg]] [lmap d [pcall wviewer::undrawn $key] {lindex $d 2}]] {wave 2 {}}
        set f2 [file join [file dirname $::rw_raw] other_tran.raw]
        ws_tran_file $f2 60
        rw_hush
        set r [pcall wviewer::rawbar_load $key $f2]
        update
        check "P2064-10 A FILE TYPED IN THE BAR: the EXPRESSION ROW with no curve is said, once, with its cure (its cell turned to `no curve` without a word: the typed file is no load that tells of expressions)" \
            [list $r [rw_cur $key] [rw_said {ase: no curve*}] [rw_cell $key dbr]] \
            [list 1 tran [list "ase: no curve for 'dbr' (db(vf(lp))): Cannot plot vf(): the waveform viewer shows transient; $CURE_AC"] {no curve}]
        check "P2064-10 ...and the viewer's own lines: ONE for the signal plotted by hand, ONE for the expression plotted by hand, which says the true cause and what computes it again (the expression was not said)" \
            [rw_said {wviewer: trace*no curve*}] \
            [list "wviewer: trace 'ph(div)' has no curve: [wviewer::db_label $f2 tran] holds no such signal; it draws again when the viewer shows a result that holds it" \
                  "wviewer: trace '$hx' has no curve: an expression is not computed again on a file typed in the viewer's bar; Ctrl-R computes it when the result it reads is of the analysis it was computed on"]
        ## both cures as written: a result of the AC analysis selected, Ctrl-R
        rw_select $key $::rw_raw ac lastrun
        rw_hush
        rw_key $key <Control-Key-r>
        check "P2064-10 THE CURES FOLLOWED (Results > Select of the run's AC analysis, Ctrl-R: a result of the analysis the expressions were computed on): the expression row and the expression plotted by hand are computed again and draw, the cell reads `wave`; the reload says no line of this door's kind" \
            [list [rw_cur $key] [lmap d [pcall wviewer::undrawn $key] {lindex $d 2}] [rw_cell $key dbr] [rw_said {*not computed again*}] [rw_said {ase: no curve*}]] {ac {} wave {} {}}
        ## an expression whose analysis IS the typed file's: nothing computes it at this door
        set f3 [file join [file dirname $::rw_raw] other_ac.raw]
        set fd [open $f3 w] ; fconfigure $fd -translation binary
        ws_block $fd {AC Analysis} complex [ws_vars frequency {lp div}] 21
        close $fd
        rw_hush
        set r [pcall wviewer::rawbar_load $key $f3]
        update
        check "P2064-10 A FILE OF THE SAME ANALYSIS TYPED IN THE BAR (another AC sweep): the expression row is not computed again at this door, and its line says THAT, not a signal the result lacks; the expression plotted by hand shares the viewer's one line" \
            [list $r [rw_cur $key] [rw_said {ase: no curve*}] [rw_said {wviewer: trace*not computed again*}] [rw_cell $key dbr]] \
            [list 1 ac [list "ase: no curve for 'dbr' (db(vf(lp))): the row is an expression, which is not computed again on a file typed in the viewer's bar; Ctrl-R computes it when the result it reads is of the analysis it was computed on"] \
                  [list "wviewer: trace '$hx' has no curve: an expression is not computed again on a file typed in the viewer's bar; Ctrl-R computes it when the result it reads is of the analysis it was computed on"] {no curve}]
        rw_hush
        rw_key $key <Control-Key-r>
        check "P2064-10 THAT CURE FOLLOWED (Ctrl-R: it reads the session's AC result): both expressions draw again, the cell reads `wave`" \
            [list [lmap d [pcall wviewer::undrawn $key] {lindex $d 2}] [rw_cell $key dbr]] {{} wave}
        check "P2064-10 no background error" $::rw_bg {}
        ws_close $key
    }
    group P2064-11 {
        set nets {n1 n2 n3 n4 n5 n6 n7 n8}
        set rows {}
        set i 0
        foreach n $nets { lappend rows [list name r[incr i] expr $n plot 1 save 0] }
        set key [rw_session p11 $rows $::RW_TR]
        ws_tran_file $::rw_raw 60 $nets
        ws_results $key
        set top [rw_window $key]
        rw_finished $key
        check "P2064-11 fixture: eight rows that are one signal each, drawn" [list [llength [concat {*}[rw_legend $key]]] [pcall wviewer::undrawn $key]] {8 {}}
        set f2 [file join [file dirname $::rw_raw] other_bench.raw]
        ws_tran_file $f2 60 {n1}
        set ONE "ase: no curve for 'r2' (n2), 'r3' (n3), 'r4' (n4), 'r5' (n5) and 3 more ticked rows: the result in view does not hold their signals; they draw again when the viewer shows a result that holds them"
        rw_hush
        pcall wviewer::rawbar_load $key $f2
        update
        check "P2064-11 A FILE OF ANOTHER BENCH TYPED IN THE BAR, which holds one of the eight nets: the seven rows share ONE line, the first four named and the rest counted, the cause without a row's name (seven lines, one for each row: the cause named the row's vector)" \
            [rw_said {ase: no curve*}] [list $ONE]
        ## the reload onto the same file: it takes the place of the session's own
        file copy -force $f2 $::rw_raw
        ws_results $key
        rw_select $key $::rw_raw tran lastrun
        rw_hush
        rw_key $key <Control-Key-r>
        check "P2064-11 ...AND AT CTRL-R onto that file: the same one line (seven lines there too, before this issue as well)" \
            [rw_said {ase: no curve*}] [list $ONE]
        ## the cure: a result that holds the signals
        ws_tran_file $::rw_raw 60 $nets
        rw_hush
        rw_key $key <Control-Key-r>
        check "P2064-11 THE CURE FOLLOWED (the viewer shows a result that holds them: the whole file again, Ctrl-R): every row draws, no line" \
            [list [pcall wviewer::undrawn $key] [rw_said {ase: no curve*}]] {{} {}}
        check "P2064-11 no background error" $::rw_bg {}
        ws_close $key
    }
} else {
    puts "skip: P2064-3 to P2064-13 need a display (the real viewer, its bar and a real Ctrl-R on its canvas, the session window's cells)"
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
