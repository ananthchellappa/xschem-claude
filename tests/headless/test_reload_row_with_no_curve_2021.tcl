# tests/headless/test_reload_row_with_no_curve_2021.tcl -- issue 2021: at the
# viewer's reload (Ctrl-R) a row that the result cannot draw is said, as a
# run's own plot says it, and is not counted among the traces that show the
# result again.
#
# The user's card
# (`phase-rows-name-stays-in-the-legend-with-no-curve-after-ctrl-r-onto-a-saved-transient`,
# answered `repair`): "at Ctrl-R a row that the result cannot draw is said, as
# a run's own plot says it, and is not counted."
#
# Issue    doc/claude/issues/2021-*.md
# Code     src/wave_viewer.tcl wviewer::reload, wviewer::undrawn,
#          wviewer::held_keys, wviewer::undrawn_say
#          src/ase_window.tcl ase::ui::reload_undrawn,
#          ase::ui::reload_nocurve_why, ase::ui::an_article,
#          ase::ui::plot_targets (its `view`), ase::ui::plot_select_cure,
#          ase::ui::row_analysis, ase::ui::auto_plot, ase::ui::reload_refuse,
#          ase::ui::row_owns
#          src/wave_viewer.tcl wviewer::traces_drop
# Fixture  tests/headless/ase_rows_lib.tcl (its header)
#
# Bands (both arms)
#   RN1  the sentence for a row with no curve after a reload, and its cure
#   RN2  the session's lines: one for each sentence, the first four rows named
#        and the rest counted; what is not a row of the session is handed back
#   RN3  the viewer's own line for what is not a row of a session
# Bands (display arm only)
#   RN4  the card's steps: the count, the line, the Value cell, the legend
#   RN5  the cure of the line followed right after: the curve and `wave` again
#   RN6  a reload that changes nothing says the line again, once
#   RN7  the other way round (a transient in view, a saved AC result selected):
#        nothing is without data; a row the plot had left out stays `no curve`
#   RN8  a signal plotted by hand that the result does not hold: the viewer's
#        line, once
#   RN9  an expression row: the load's own sentence, no second line, the cell
#   RN10 seven phase rows: one line, seven cells
#   RN11 the reload takes no undo step and leaves the status bar as it was
#   RN13 the plot button after Results > Select of a transient refuses the AC
#        rows for the transient, and the cure followed draws them
#   RN14 Ctrl-R onto a transient: an AC row (`vf()`) is not drawn from it, is
#        said and is not counted; the cure followed
#   RN15 the other way round, a transient row at a reload onto the AC
#        analysis; a row the plot left out is not taken for another row's
#        waveform of the same text
#   RN16 the same after Session > Load State of a state saved with its viewer
#        (no plot of this session made the waveforms); the user's own stays
#   RN17 ...and after a state as the code before this round wrote it
#   RN19 a phase row over a NOISE result (issue 2024 brought it in view): at
#        the plot button and at Ctrl-R it is a row written for the AC
#        analysis, with that sentence and the door's cure; its strip follows
#        the noise sweep on a logarithmic X
#   RN20 what the engine wrote on the strips (issue 0194's rule: a zoom of the X
#        axis, the selected waveform) is there after a Ctrl-R that takes a
#        row's waveform out: on the same analysis the zoom and the selection of
#        the strip that stays; onto another analysis the selection, carried over
#        the gap the waveform left
# Band (both arms)
#   RN12 the rows of a plot are refused for the analysis the plot reads
#   RN18 whose a waveform is: the row's by its text and its name
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_reload_row_with_no_curve_2021
#   tests/headless/run_suites.sh test_reload_row_with_no_curve_2021
#   tests/headless/run_suites.sh --logdir test_reload_row_with_no_curve_2021

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
set scratch [test_scratch reload_row_no_curve_2021]

set R_LP   {name lp expr lp plot 1 save 0}
set R_DIV  {name div expr div plot 1 save 0}
set R_PH   {name phlp expr ph(lp) plot 1 save 0}
set R_DB   {expr db(vf(lp)) plot 1 save 0}

set CURE_AC "it draws again when the viewer shows an AC analysis: Results > Select of a result that holds one, then Ctrl-R"
## (issue 2064: a line that names more than one row speaks of them in the plural; it read `it draws again`)
set CURE_ACS [string map {{it draws again} {they draw again}} $CURE_AC]

group RN1 {
    check "RN1 a phase row under a transient in view: the sentence a run's own plot refuses the row with, and what brings the curve back at this door" \
        [pcall ase::ui::reload_nocurve_why ph(lp) tran ph(lp)] "Cannot plot ph(): the waveform viewer shows transient; $CURE_AC"
    check "RN1 a transient row under an AC analysis in view names the transient" \
        [pcall ase::ui::reload_nocurve_why vt(lp) ac v(lp)] \
        "Cannot plot vt(): the waveform viewer shows AC; it draws again when the viewer shows a transient analysis: Results > Select of a result that holds one, then Ctrl-R"
    ## (issue 2064: the cause names no vector, so that rows which differ only
    ## by their name share one line; it read `holds no 'v(nonet)'`)
    check "RN1 a row of the analysis in view whose signal the result does not hold: said as that, with no analysis to blame" \
        [pcall ase::ui::reload_nocurve_why vt(nonet) tran v(nonet)] \
        "the result in view does not hold the row's signal; it draws again when the viewer shows a result that holds it"
    check "RN1 the article of an analysis's word" [list [pcall ase::ui::an_article AC] [pcall ase::ui::an_article transient] [pcall ase::ui::an_article {DC sweep}]] {{an AC} {a transient} {a DC sweep}}
}

group RN2 {
    set outs [list $R_LP $R_PH]
    for {set i 0} {$i < 8} {incr i} { lappend outs [list name p$i expr "ph(n$i)" plot 1 save 0] }
    set key [rw_session rn2 $outs $::RW_AC]
    ## what the viewer hands over: the phase rows' waveforms have no data; a
    ## waveform plotted by hand has none either
    set dead [list [list 1 ph(lp) phlp 0 1 ph(lp)]]
    for {set i 0} {$i < 8} {incr i} { lappend dead [list 1 ph(n$i) p$i 0 1 ph(n$i)] }
    lappend dead [list 2 v(byhand) v(byhand) 0 0 v(byhand)]
    rw_hush
    set rest [pcall ase::ui::reload_undrawn $key tran $dead]
    check "RN2 nine rows of the session with no curve after a reload onto a transient, all for one sentence: ONE line that names the first four as the plot's lines name a row and counts the other five" \
        [rw_said {ase: no curve for*}] \
        [list "ase: no curve for 'phlp' (ph(lp)), 'p0' (ph(n0)), 'p1' (ph(n1)), 'p2' (ph(n2)) and 5 more ticked rows: Cannot plot ph(): the waveform viewer shows transient; $CURE_ACS"]
    check "RN2 the waveform that is no row of the session is handed back for the viewer to speak of" $rest [list [list 2 v(byhand) v(byhand) 0 0 v(byhand)]]
    check "RN2 the nine rows are noted for their Value cells, which read `no curve`; the signal's row reads as before" \
        [list [llength [pcall ase::ui::nocurve_rows $key]] [pcall ase::ui::value_cell $key $R_PH {phlp wave}] [pcall ase::ui::value_cell $key $R_LP {lp 1.5}]] {9 {no curve} 1.5}
    rw_hush
    pcall ase::ui::reload_undrawn $key tran [lrange $dead 0 1]
    check "RN2 two rows: both named, no count" \
        [rw_said {ase: no curve for*}] \
        [list "ase: no curve for 'phlp' (ph(lp)), 'p0' (ph(n0)): Cannot plot ph(): the waveform viewer shows transient; $CURE_ACS"]
    rw_hush
    set rest [pcall ase::ui::reload_undrawn $key ac {}]
    check "RN2 a reload with nothing without data says nothing" [list $rest [rw_said {ase: no curve*}]] {{} {}}
    rw_hush
    set rest [pcall ase::ui::reload_undrawn no/such/session tran $dead]
    check "RN2 a viewer that belongs to no session: every waveform is the viewer's to speak of, and nothing is said here" \
        [list [expr {$rest eq $dead}] [rw_said {ase: no curve*}]] {1 {}}
    catch {ase::session_close $key}
    ## two rows that hand the viewer one same text are told apart by the name the waveform is shown under
    set key [rw_session rn2b [list $R_LP {name acv expr vf(lp) plot 1 save 0} {name trv expr vt(lp) plot 1 save 0}] $::RW_AC]
    pcall ase::ui::nocurve_note $key {acv}
    rw_hush
    set rest [pcall ase::ui::reload_undrawn $key tran [list [list 0 v(lp) trv 0 1 v(lp)]]]
    check "RN2 `vf(lp)` and `vt(lp)` hand the viewer one same text, `v(lp)`: a waveform of that text with no data, shown under the name `trv`, is the row `trv`'s, and the row `acv` is not named for it and stays as it was" \
        [list [rw_said {ase: no curve for*}] [lsort [pcall ase::ui::nocurve_rows $key]] $rest] \
        [list [list "ase: no curve for 'trv' (vt(lp)): the result in view does not hold the row's signal; it draws again when the viewer shows a result that holds it"] {acv trv} {}]
    catch {ase::session_close $key}
}

group RN18 {
    set ACV {name acv expr vf(lp) plot 1 save 0}
    check "RN18 whose a waveform is (pure): a row's under the row's own name, with ASE-L's mark or without (a state saved before the mark existed); not another row's of the same text; not a row's that is not ticked" \
        [list [pcall ase::ui::row_owns $ACV v(lp) acv 1] [pcall ase::ui::row_owns $ACV v(lp) acv 0] [pcall ase::ui::row_owns $ACV v(lp) trv 1] \
              [pcall ase::ui::row_owns {name acv expr vf(lp) plot 0} v(lp) acv 1] [pcall ase::ui::row_owns $ACV v(div) acv 1]] {1 1 0 0 0}
    check "RN18 a row with no name: its waveform is the one with ASE-L's mark shown under the signal's own name, or under the row's expression; a waveform of that text WITHOUT the mark is the user's own (plotted by hand) and no row's" \
        [list [pcall ase::ui::row_owns {expr vf(lp) plot 1} v(lp) v(lp) 1] [pcall ase::ui::row_owns {expr vf(lp) plot 1} v(lp) v(lp) 0] \
              [pcall ase::ui::row_owns {expr db(vf(lp)) plot 1} {v(lp) abs() db20()} db(vf(lp)) 1] [pcall ase::ui::row_owns {expr db(vf(lp)) plot 1} {v(lp) abs() db20()} expr1 1]] {1 0 1 0}
}

group RN3 {
    rw_hush
    set n [pcall wviewer::undrawn_say no/such/viewer [list [list 0 v(a) v(a) 0 0 v(a)]] /x/tb_ase.raw tran]
    check "RN3 the viewer's own line for one waveform the result does not hold" \
        [list $n [rw_said {wviewer: trace*}]] \
        [list 1 [list "wviewer: trace 'v(a)' has no curve: [wviewer::db_label /x/tb_ase.raw tran] holds no such signal; it draws again when the viewer shows a result that holds it"]]
    rw_hush
    set dead {}
    foreach s {a b c d e f g} { lappend dead [list 0 v($s) v($s) 0 0 v($s)] }
    lappend dead [list 0 expr1 gain 1 0 {v(a) db20()}]
    set n [pcall wviewer::undrawn_say no/such/viewer $dead /x/tb_ase.raw tran]
    check "RN3 seven of them: ONE line, the first four named and the rest counted; an expression is left to the sentence the load itself said of it" \
        [list $n [rw_said {wviewer: trace*}]] \
        [list 7 [list "wviewer: traces 'v(a)', 'v(b)', 'v(c)', 'v(d)' and 3 more have no curve: [wviewer::db_label /x/tb_ase.raw tran] holds no such signals; they draw again when the viewer shows a result that holds them"]]
    rw_hush
    check "RN3 nothing without data: no line" [list [pcall wviewer::undrawn_say no/such/viewer {} /x/tb_ase.raw tran] [rw_said {wviewer: trace*}]] {0 {}}
}

set SEL_AC "select a result that holds an AC analysis in Results > Select and press ~ to plot the AC rows"
group RN12 {
    set key [rw_session rn12 [list $R_LP $R_PH {name acv expr vf(div) plot 1 save 0} {name trv expr vt(div) plot 1 save 0}] $::RW_AC]
    set t [pcall ase::ui::plot_targets $key 0 tran]
    check "RN12 the plot button's rows under a session that plots its AC analysis, when the result chosen in Results > Select is a transient: the phase row and the AC row are refused FOR THE TRANSIENT, each with the cure of this door; the signal and the transient row are offered" \
        [list [lmap o [dict get $t rows] {ase::state_get $o name}] [dict get $t refused]] \
        [list {lp trv} [list [list ph(lp) {Cannot plot ph(): the waveform viewer shows transient} phlp $SEL_AC] \
                             [list vf(div) {Cannot plot vf(): the waveform viewer shows transient} acv $SEL_AC]]]
    set t [pcall ase::ui::plot_targets $key 0 ac]
    check "RN12 ...with nothing chosen, or a result of the session's own analysis, the rows are what they were: the transient row refused, with what to tick" \
        [list [lmap o [dict get $t rows] {ase::state_get $o name}] [dict get $t refused] [expr {$t eq [pcall ase::ui::plot_targets $key]}]] \
        [list {lp phlp acv} [list [list vt(div) {Cannot plot vt(): the waveform viewer shows AC} trv {tick the transient analysis and run to plot the transient rows}]] 1]
    check "RN12 the cure's clause for a transient row; none for a row that reads no one analysis" \
        [list [pcall ase::ui::plot_select_cure vt(a)] [pcall ase::ui::plot_select_cure a] [pcall ase::ui::row_analysis ph(a)] [pcall ase::ui::row_analysis vf(a)/vt(b)]] \
        [list "select a result that holds a transient analysis in Results > Select and press ~ to plot the transient rows" {} ac {}]
    catch {ase::session_close $key}
}

if {$GUI} {
    proc rn_close {key} {
        catch {wviewer::close $key}
        catch {ase::ui::close $key}
        update
        catch {ase::session_close $key}
    }
    group RN4 {
        ## the card's steps: a run with the transient in view, saved as tranres
        set key [rw_session rn4 [list $R_LP $R_DIV $R_PH] $::RW_BOTH]
        set top [rw_window $key]
        rw_finished $key
        set saved [rw_save_as $key tranres]
        ## the transient unticked, and the run's AC plot
        rw_analyses $key $::RW_AC
        rw_finished $key
        check "RN4 fixture: the run's AC plot shows the two signals and, on its own strip, the phase row; its Value cell reads `wave`" \
            [list [file exists $saved] [rw_cur $key] [rw_legend $key] [rw_cell $key phlp]] {1 ac {{lp div} phlp} wave}
        set d0 [pcall wviewer::history_depth $key]
        set st0 [list [$top.status.stat cget -text] [expr {[winfo exists $top.why] && [winfo ismapped $top.why]}]]
        ## Results > Select, tranres, Select; Ctrl-R on the waveforms
        rw_select $key $saved tran saved
        rw_hush
        set had [rw_key $key <Control-Key-r>]
        check "RN4 Ctrl-R onto the saved transient: the viewer shows the transient" [list $had [rw_cur $key]] {1 tran}
        check "RN4 THE COUNT: two traces show the result again, the two signals (it said three, with the phase row that has no curve)" \
            [rw_said {wviewer: reloaded*}] [list "wviewer: reloaded [wviewer::db_label $saved tran] (2 traces kept on an earlier run show it again)"]
        check "RN4 THE LINE: the phase row is said once, named as a run's own plot names it, with that plot's sentence and what brings the curve back" \
            [rw_said {ase: no curve for*}] \
            [list "ase: no curve for 'phlp' (ph(lp)): Cannot plot ph(): the waveform viewer shows transient; $CURE_AC"]
        check "RN4 THE CELL: the row's Value cell reads `no curve`; the signals' cells read as before" \
            [list [rw_cell $key phlp] [expr {[rw_cell $key lp] ni {wave {no curve} {}}}]] {{no curve} 1}
        check "RN4 the name stays in the legend, on its own strip, for the reload that draws it again (as built; the issue file's Open list)" \
            [list [rw_legend $key] [lmap d [pcall wviewer::undrawn $key] {lindex $d 2}]] {{{lp div} phlp} phlp}
        check "RN11 the reload took no undo step, and the status word and the line over the status bar are as they were" \
            [list [pcall wviewer::history_depth $key] [list [$top.status.stat cget -text] [expr {[winfo exists $top.why] && [winfo ismapped $top.why]}]]] [list $d0 $st0]
        # RN6
        rw_hush
        rw_key $key <Control-Key-r>
        check "RN6 Ctrl-R once more on the same result: the line is said again, once (as every plot says its lines), and no trace is counted as shown again" \
            [list [llength [rw_said {ase: no curve for 'phlp'*}]] [rw_said {wviewer: reloaded*}] [rw_cell $key phlp]] \
            [list 1 [list "wviewer: reloaded [wviewer::db_label $saved tran]"] {no curve}]
        # RN5: the cure as the line writes it, right after
        rw_select $key $::rw_raw ac lastrun
        rw_hush
        rw_key $key <Control-Key-r>
        check "RN5 THE CURE FOLLOWED AS WRITTEN (Results > Select of the run's AC analysis, then Ctrl-R): the phase is drawn again, its cell reads `wave`, and no line is said" \
            [list [rw_cur $key] [pcall wviewer::undrawn $key] [rw_cell $key phlp] [rw_said {ase: no curve*}] [rw_units $key]] {ac {} wave {} {- deg}}
        rn_close $key
    }
    group RN7 {
        ## a transient in view, a saved AC result selected
        set key [rw_session rn7 [list $R_LP $R_DIV $R_PH] $::RW_AC]
        set top [rw_window $key]
        set saved [rw_save_as $key acres]
        rw_analyses $key $::RW_BOTH
        rw_finished $key
        check "RN7 fixture: the transient in view, the phase row left out by the plot and its cell saying so" \
            [list [rw_cur $key] [rw_legend $key] [rw_cell $key phlp]] {tran {{lp div}} {no curve}}
        rw_select $key $saved ac saved
        rw_hush
        rw_key $key <Control-Key-r>
        check "RN7 the other way round, Ctrl-R onto a saved AC result: the two signals are drawn from it and nothing is without data: no line" \
            [list [rw_cur $key] [rw_legend $key] [pcall wviewer::undrawn $key] [rw_said {*no curve*}]] {ac {{lp div}} {} {}}
        check "RN7 ...and the phase row, which a reload does not add, still reads `no curve`" [rw_cell $key phlp] {no curve}
        rn_close $key
    }
    group RN8 {
        set key [rw_session rn8 [list $R_LP] $::RW_AC]
        set top [rw_window $key]
        rw_finished $key
        pcall wviewer::add_graph $key
        pcall wviewer::add_trace $key 1 ph(div)
        update
        check "RN8 fixture: the phase of another net plotted by hand on a strip of its own" [rw_legend $key] {lp ph(div)}
        rw_select $key $::rw_raw tran lastrun
        rw_hush
        rw_key $key <Control-Key-r>
        check "RN8 Ctrl-R onto the run's transient: the viewer says ONE line of the waveform plotted by hand; ASE-L, whose row it is not, says none" \
            [list [rw_said {wviewer: trace*no curve*}] [rw_said {ase: no curve*}]] \
            [list [list "wviewer: trace 'ph(div)' has no curve: [wviewer::db_label $::rw_raw tran] holds no such signal; it draws again when the viewer shows a result that holds it"] {}]
        rn_close $key
    }
    group RN9 {
        set key [rw_session rn9 [list $R_LP $R_DB] $::RW_AC]
        set top [rw_window $key]
        rw_finished $key
        ## (issue 2071: the dB row on a strip of its own)
        check "RN9 fixture: a dB row with no name, drawn" [list [rw_legend $key] [rw_cell $key db(vf(lp))]] {{lp db(vf(lp))} wave}
        rw_select $key $::rw_raw tran lastrun
        rw_hush
        rw_key $key <Control-Key-r>
        check "RN9 an expression row under the transient: the load's own sentence names it by its expression, no second line is said of it, and its cell reads `no curve`" \
            [list [llength [rw_said {wviewer: trace 'db(vf(lp))' is empty: it was computed on the AC analysis and the viewer now shows the transient analysis*}]] \
                  [rw_said {ase: no curve*}] [rw_said {wviewer: trace*has no curve*}] [rw_cell $key db(vf(lp))]] {1 {} {} {no curve}}
        rn_close $key
    }
    group RN10 {
        set outs [list $R_LP]
        foreach n {lp div sq ramp dcmid} { lappend outs [list name p$n expr ph($n) plot 1 save 0] }
        lappend outs [list name q1 expr ph(lp) plot 1 save 0] [list name q2 expr ph(div) plot 1 save 0]
        set key [rw_session rn10 $outs $::RW_AC]
        set top [rw_window $key]
        rw_finished $key
        rw_select $key $::rw_raw tran lastrun
        rw_hush
        rw_key $key <Control-Key-r>
        check "RN10 seven phase rows drawn from the AC run (two pairs read one same column), Ctrl-R onto the transient: every one of the seven cells says `no curve`" \
            [lsort -unique [lmap n {plp pdiv psq pramp pdcmid q1 q2} {rw_cell $key $n}]] {{no curve}}
        check "RN10 ...and ONE line says it: the first four rows named, the other three counted" \
            [rw_said {ase: no curve*}] \
            [list "ase: no curve for 'plp' (ph(lp)), 'pdiv' (ph(div)), 'psq' (ph(sq)), 'pramp' (ph(ramp)) and 3 more ticked rows: Cannot plot ph(): the waveform viewer shows transient; $CURE_ACS"]
        rn_close $key
    }
    group RN13 {
        set key [rw_session rn13 [list $R_LP $R_PH {name acv expr vf(div) plot 1 save 0} {name trv expr vt(div) plot 1 save 0}] $::RW_AC]
        set top [rw_window $key]
        rw_finished $key
        check "RN13 fixture: the run's AC plot draws the signal, the AC row and the phase; the transient row is left out and says so" \
            [list [rw_cur $key] [rw_legend $key] [rw_cell $key trv] [rw_cell $key phlp]] {ac {{lp acv} phlp} {no curve} wave}
        rw_select $key $::rw_raw tran lastrun
        rw_hush
        rw_plot $key
        check "RN13 THE PLOT BUTTON after Results > Select of a transient: the phase row is refused with the plot's own sentence and the cure of this door (the viewer answered `unknown token`); so is the AC row (it was drawn from the transient's column of that name)" \
            [list [rw_said {ase: cannot auto-plot*}]] \
            [list [list "ase: cannot auto-plot 'phlp' (ph(lp)): Cannot plot ph(): the waveform viewer shows transient; $SEL_AC" \
                        "ase: cannot auto-plot 'acv' (vf(div)): Cannot plot vf(): the waveform viewer shows transient; $SEL_AC"]]
        check "RN13 ...the viewer shows the transient on ONE strip, the signal and the transient row; no strip is left for the phase; the cells say which rows have no curve" \
            [list [rw_cur $key] [rw_legend $key] [rw_cell $key phlp] [rw_cell $key acv] [rw_cell $key trv]] {tran {{lp trv}} {no curve} {no curve} wave}
        rw_select $key $::rw_raw ac lastrun
        rw_hush
        rw_plot $key
        check "RN13 THE CURE FOLLOWED AS WRITTEN (Results > Select of the AC result, the plot button): the AC rows are drawn, the phase on its own strip, and their cells read `wave`; the transient row says `no curve`" \
            [list [rw_cur $key] [rw_legend $key] [rw_cell $key phlp] [rw_cell $key acv] [rw_cell $key trv]] {ac {{lp acv} phlp} wave wave {no curve}}
        rn_close $key
    }
    group RN14 {
        set key [rw_session rn14 [list $R_LP $R_PH {name acv expr vf(lp) plot 1 save 0} {name trv expr vt(lp) plot 1 save 0}] $::RW_AC]
        set top [rw_window $key]
        rw_finished $key
        check "RN14 fixture: the run's AC plot draws the signal, the AC row `acv` and the phase; the transient row `trv` is left out" \
            [list [rw_cur $key] [rw_legend $key] [rw_cell $key acv] [rw_cell $key trv]] {ac {{lp acv} phlp} wave {no curve}}
        rw_select $key $::rw_raw tran lastrun
        rw_hush
        rw_key $key <Control-Key-r>
        check "RN14 Ctrl-R onto the transient: the AC row `acv` is NOT DRAWN from the transient's column of that name (it was, under its name): its waveform is out of the viewer; the signal `lp`, which names no analysis, follows the result; the phase keeps its name" \
            [list [rw_cur $key] [rw_legend $key] [lmap d [pcall wviewer::undrawn $key] {lindex $d 2}]] {tran {lp phlp} phlp}
        check "RN14 ...it is NOT COUNTED: one trace shows the result again, the signal" \
            [rw_said {wviewer: reloaded*}] [list "wviewer: reloaded [wviewer::db_label $::rw_raw tran] (1 trace kept on an earlier run shows it again)"]
        check "RN14 ...it is SAID, with the sentence a run's own plot refuses it with and what plots it again (the plot button: a reload adds no waveform); the phase row's line is as it was" \
            [lsort [rw_said {ase: no curve for*}]] \
            [lsort [list "ase: no curve for 'acv' (vf(lp)): Cannot plot vf(): the waveform viewer shows transient; $SEL_AC" \
                         "ase: no curve for 'phlp' (ph(lp)): Cannot plot ph(): the waveform viewer shows transient; $CURE_AC"]]
        check "RN14 ...and its Value cell reads `no curve`; the signal's cell is its figure; the transient row, which no plot drew, stays `no curve`" \
            [list [rw_cell $key acv] [expr {[rw_cell $key lp] ni {wave {no curve} {}}}] [rw_cell $key trv] [rw_cell $key phlp]] {{no curve} 1 {no curve} {no curve}}
        rw_select $key $::rw_raw ac lastrun
        rw_hush
        rw_plot $key
        check "RN14 THE CURE FOLLOWED AS WRITTEN (Results > Select of the AC result, the plot button): `acv` is drawn again and reads `wave`" \
            [list [rw_cur $key] [rw_legend $key] [rw_cell $key acv] [rw_said {ase: no curve*}]] {ac {{lp acv} phlp} wave {}}
        rn_close $key
    }
    group RN15 {
        ## the other way round: a transient plot with a transient row, then the run's AC analysis
        set key [rw_session rn15 [list $R_LP {name acv expr vf(lp) plot 1 save 0} {name trv expr vt(lp) plot 1 save 0}] $::RW_BOTH]
        set top [rw_window $key]
        rw_finished $key
        check "RN15 fixture: the transient plot draws the signal and the transient row `trv`; the AC row `acv` is left out and says so" \
            [list [rw_cur $key] [rw_legend $key] [rw_cell $key acv] [rw_cell $key trv]] {tran {{lp trv}} {no curve} wave}
        rw_select $key $::rw_raw ac lastrun
        rw_hush
        rw_key $key <Control-Key-r>
        check "RN15 Ctrl-R onto the AC analysis: the transient row is not drawn from the AC column (it read the AC magnitude under the transient row's name) and is not counted" \
            [list [rw_cur $key] [rw_legend $key] [rw_said {wviewer: reloaded*}]] \
            [list ac lp [list "wviewer: reloaded [wviewer::db_label $::rw_raw ac] (1 trace kept on an earlier run shows it again)"]]
        check "RN15 ...it is said, with what plots it again" \
            [rw_said {ase: no curve for*}] \
            [list "ase: no curve for 'trv' (vt(lp)): Cannot plot vt(): the waveform viewer shows AC; select a result that holds a transient analysis in Results > Select and press ~ to plot the transient rows"]
        check "RN15 ...and the AC row `acv`, which has NO waveform in the viewer (the plot left it out, and a reload adds none), still reads `no curve`: it is not taken for the transient row's waveform of the same text (it turned to `wave`)" \
            [list [rw_cell $key acv] [rw_cell $key trv]] {{no curve} {no curve}}
        rn_close $key
    }
    ## a state saved with its viewer, read back by Session > Load State into
    ## another session window, which has plotted nothing
    proc rn_saved_state {sub} {
        set key [rw_session ${sub}a [list $::R_LP $::R_PH {name acv expr vf(lp) plot 1 save 0}] $::RW_BOTH]
        rw_window $key
        rw_finished $key
        set ::rn_tranres [rw_save_as $key tranres]
        rw_analyses $key $::RW_AC
        rw_finished $key
        pcall wviewer::add_graph $key
        pcall wviewer::add_trace $key [expr {[llength [rw_gs $key]] - 1}] v(lp)
        update
        pcall ase::ui::viewer_snapshot $key
        set sf [file join $::scratch $sub.state]
        pcall ase::state_save $sf [ase::session_state $key]
        rn_close $key
        return $sf
    }
    proc rn_after_load {tag key} {
        check "$tag fixture: the viewer is back with the signal, the AC row `acv` and the phase, and the signal the user had plotted by hand; this session window has made no plot" \
            [list [rw_cur $key] [rw_legend $key] [pcall ase::ui::nocurve_rows $key]] {ac {{lp acv} phlp v(lp)} {}}
        rw_select $key $::rn_tranres tran saved
        rw_hush
        rw_key $key <Control-Key-r>
        check "$tag Ctrl-R onto the saved transient: `acv` is NOT DRAWN from the transient (it was, again, and counted, and its cell read `wave`); the signal, the phase's name and THE USER'S OWN waveform stay" \
            [list [rw_cur $key] [rw_legend $key] [rw_cell $key acv]] {tran {lp phlp v(lp)} {no curve}}
        check "$tag ...the phase row gets the card's line and its `no curve` cell (it got the viewer's general line and read `wave`), and `acv` its own" \
            [list [lsort [rw_said {ase: no curve for*}]] [rw_said {wviewer: trace*has no curve*}] [rw_cell $key phlp]] \
            [list [lsort [list "ase: no curve for 'acv' (vf(lp)): Cannot plot vf(): the waveform viewer shows transient; $::SEL_AC" \
                               "ase: no curve for 'phlp' (ph(lp)): Cannot plot ph(): the waveform viewer shows transient; $::CURE_AC"]] {} {no curve}]
    }
    group RN16 {
        set sf [rn_saved_state rn16]
        set key [rw_session rn16b [list $R_LP] $::RW_AC]
        rw_window $key
        pcall ase::ui::do_load_state_from $key $sf
        rw_ready $key ; update
        rn_after_load RN16 $key
        rn_close $key
    }
    group RN17 {
        ## the same state as the code before this round wrote it: its viewer's
        ## waveforms carry no mark of ASE-L's (the shape of the viewer section
        ## of the tree's sky130_tests_ase/tb_bandgap/ngspice_state1 state)
        set sf [rn_saved_state rn17]
        set f [open $sf] ; set txt [read $f] ; close $f
        set old [string map [list { byase 1} {}] $txt]
        set f [open $sf w] ; puts -nonewline $f $old ; close $f
        check "RN17 fixture: the state's text holds no mark of ASE-L's on its waveforms" \
            [list [expr {$old ne $txt}] [string first byase $old]] {1 -1}
        set key [rw_session rn17b [list $R_LP] $::RW_AC]
        rw_window $key
        pcall ase::ui::do_load_state_from $key $sf
        rw_ready $key ; update
        rn_after_load RN17 $key
        rn_close $key
    }
    ## a noise result: the two spectra over 1 Hz .. 1 MHz
    proc rn_noise {path} {
        set f [open $path w]
        fconfigure $f -translation binary
        set np 21
        puts -nonewline $f "Title: rn fixture\nDate: Tue Dec  8 00:00:00  2026\nPlotname: Noise Spectral Density Curves\nFlags: real\nNo. Variables: 3\nNo. Points: $np\nVariables:\n\t0\tfrequency\tfrequency\tgrid=3\n\t1\tonoise_spectrum\tvoltage-density\n\t2\tinoise_spectrum\tvoltage-density\nBinary:\n"
        for {set i 0} {$i < $np} {incr i} {
            set fr [expr {pow(10.0, 6.0 * $i / ($np - 1.0))}]
            set m [expr {1e-6 / (1.0 + $i)}]
            puts -nonewline $f [binary format q3 [list $fr $m [expr {2 * $m}]]]
        }
        close $f
    }
    group RN19 {
        set key [rw_session rn19 [list {name dbl expr db(vf(lp)) plot 1 save 0} $R_PH {name on expr onoise_spectrum plot 1 save 0}] $::RW_AC]
        set top [rw_window $key]
        rw_finished $key
        set nf [file join [file dirname $::rw_raw] nz.raw]
        rn_noise $nf
        set sel [rw_select $key $nf noise path]
        rw_hush
        rw_plot $key
        check "RN19 a noise result picked by Path in Results > Select, the plot button: the phase row is refused as a row written for the AC analysis, with the cure of this door, as the dB row beside it is (it reached the viewer and was told that `ph(lp)` is a value a script of a bench computed, to be replaced by the row's formula)" \
            [list $sel [rw_cur $key] [rw_legend $key] [rw_said {ase: cannot auto-plot*}] [rw_cell $key phlp]] \
            [list 1 noise on [list "ase: cannot auto-plot 'dbl' (db(vf(lp))): Cannot plot vf(): the waveform viewer shows noise; $SEL_AC" \
                                   "ase: cannot auto-plot 'phlp' (ph(lp)): Cannot plot ph(): the waveform viewer shows noise; $SEL_AC"] {no curve}]
        rw_select $key $::rw_raw ac lastrun
        rw_plot $key
        rw_select $key $nf noise path
        rw_hush
        rw_key $key <Control-Key-r>
        xschem new_schematic switch [rw_drw $key]
        set x1 [list [format %.4g [xschem getprop rect 2 1 x1]] [format %.4g [xschem getprop rect 2 1 x2]]]
        ## (issue 2071: the dB row and the phase stand on a strip each; the
        ## row `on`, which the AC result cannot draw, gets no strip: its
        ## refusal is said on the dB strip)
        check "RN19 the AC plot again (the phase on its own strip), the noise result selected, Ctrl-R: the phase's line names the analysis the row was written for and what brings the curve back at this door (it said `the result in view holds no 'ph(lp)'`); its strip stays, on the logarithmic X of the noise sweep, 1 Hz to 1 MHz" \
            [list [rw_cur $key] [rw_legend $key] [rw_logs $key] $x1 [rw_said {ase: no curve for 'phlp'*}] [rw_cell $key phlp]] \
            [list noise {dbl phlp} {1 1} {0 6} [list "ase: no curve for 'phlp' (ph(lp)): Cannot plot ph(): the waveform viewer shows noise; it draws again when the viewer shows an AC analysis: Results > Select of a result that holds one, then Ctrl-R"] {no curve}]
        rn_close $key
    }
    ## what a strip's rect holds (the engine writes a zoom and the selection there)
    proc rn_live {key gi tok} {
        if {[catch {
            xschem new_schematic switch [rw_drw $key]
            set v [xschem getprop rect 2 $gi $tok]
        } e]} { return ERR:$e }
        if {[string is double -strict $v] && $tok in {x1 x2}} { return [format %.4g $v] }
        return $v
    }
    group RN20 {
        ## a transient in view, and the AC row's waveform in the viewer as a
        ## state of before this issue left it: ASE-L's own, under the row's name
        set key [rw_session rn20 [list $R_LP {name trv expr vt(div) plot 1 save 0} {name acv expr vf(div) plot 1 save 0}] $::RW_TR]
        set top [rw_window $key]
        rw_finished $key
        wviewer::owner_arm $key
        set a [pcall wviewer::add_trace $key 0 v(div) acv]
        wviewer::owner_take $key
        update
        ## the user's hand on the strip, written on the rect alone as the engine
        ## writes it: a zoom of the X axis, the second waveform selected
        xschem new_schematic switch [rw_drw $key]
        xschem graph_axis_zoom 0 x 0.002 0.004
        wviewer::with_edit $key { xschem setprop rect 2 0 hilight_wave 1 }
        update
        check "RN20 fixture: the transient's strip with the AC row's waveform on it, X zoomed to 2 ms .. 4 ms and the second waveform selected, on the rect alone" \
            [list $a [rw_cur $key] [rw_legend $key] [rn_live $key 0 x1] [rn_live $key 0 x2] [rn_live $key 0 hilight_wave]] {{} tran {{lp trv acv}} 0.002 0.004 1}
        rw_hush
        rw_key $key <Control-Key-r>
        check "RN20 Ctrl-R on the same analysis takes the AC row's waveform out, with its line: the strip that stays shows the X window the user zoomed to and the waveform they selected" \
            [list [rw_cur $key] [rw_legend $key] [rn_live $key 0 x1] [rn_live $key 0 x2] [rn_live $key 0 hilight_wave] \
                  [llength [rw_said {ase: no curve for 'acv' (vf(div))*}]]] {tran {{lp trv}} 0.002 0.004 1 1}
        rn_close $key
        ## onto another analysis: the waveform taken out stands BEFORE the selected one
        set key [rw_session rn20b [list $R_LP {name acv expr vf(div) plot 1 save 0} {name sq expr sq plot 1 save 0}] $::RW_AC]
        set top [rw_window $key]
        rw_finished $key
        xschem new_schematic switch [rw_drw $key]
        wviewer::with_edit $key { xschem setprop rect 2 0 hilight_wave 2 }
        update
        set b0 [list [rw_cur $key] [rw_legend $key] [rn_live $key 0 hilight_wave]]
        rw_select $key $::rw_raw tran lastrun
        rw_hush
        rw_key $key <Control-Key-r>
        check "RN20 the AC plot with its third waveform selected on the rect, Results > Select of the transient, Ctrl-R: the AC row's waveform, the second, is taken out, and the selection is on the same waveform, now the second" \
            [list $b0 [rw_cur $key] [rw_legend $key] [rn_live $key 0 hilight_wave]] {{ac {{lp acv sq}} 2} tran {{lp sq}} 1}
        rn_close $key
    }
} else {
    puts "skip: RN4 to RN11, RN13 to RN17, RN19 and RN20 need a display (the real viewer and a real Ctrl-R on its canvas, the session window's cells)"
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
