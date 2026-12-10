# tests/headless/test_tab_back_rows_rule_2138.tcl -- issue 2138: coming back
# to a tab of the Waveforms window, the rows of another analysis than the
# result in view are taken out and said, by the rule of Ctrl-R.
#
# The user's card (`row-on-a-viewer-tab-that-is-not-in-front-is-not-taken-out`,
# answered `tab`): "Coming back to a tab, the rows of another analysis than
# the result in view are taken out and said, by the rule of Ctrl-R."
#
# Issue    doc/claude/issues/2138-*.md
# Code     src/wave_viewer.tcl wviewer::tab_rows (one call of
#          wviewer::door_undrawn), asked by wviewer::select_tab and
#          wviewer::close_tab
# Fixture  tests/headless/ase_rows_lib.tcl, tests/headless/wave_sentences_lib.tcl
#
# Bands (both arms)
#   T2138-1  the two doors where the tab shown changes ask the one rule
# Bands (display arm only)
#   T2138-2  Ctrl-R with a second tab in front, then back on the first tab
#   T2138-3  back and forth again: nothing is said and nothing changes
#   T2138-4  what the tab holds afterwards is what Ctrl-R leaves on a tab in
#            front (a strip with a typed range among it); no undo step
#   T2138-5  `u` on the tab afterwards does not draw the row from the result
#            in view
#   T2138-6  a Direct Plot with the second tab in front, then back
#   T2138-7  the second tab closed: the tab that comes to the front
#   T2138-8  a tab whose rows are of the analysis in view: nothing
#   T2138-9  a phase row, which the result cannot draw at all, stays
#   T2138-10 the Value cell of ANOTHER row, whose signal the result in view
#            lacks, keeps `no curve` across the tab door
#   T2138-J  the join of the eleventh round with issues 2146 and 2147: a NOISE
#            result in view when a tab comes back, a spectrum's row on a tab
#            that was not in front, and a DC sweep beside noise (where the
#            rule takes a row out, with that bench's own cure)
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_tab_back_rows_rule_2138
#   tests/headless/run_suites.sh test_tab_back_rows_rule_2138

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
source [file join [file dirname [info script]] wave_sentences_lib.tcl]
set scratch [test_scratch tab_back_rows_rule_2138]

set R_LP   {name lp expr lp plot 1 save 0}
set R_ACV  {name acv expr vf(lp) plot 1 save 0}
set R_TRV  {name trv expr vt(lp) plot 1 save 0}
set SEL_AC "select a result that holds an AC analysis in Results > Select and press ~ to plot the AC rows"
set ACV_SEL "ase: no curve for 'acv' (vf(lp)): Cannot plot vf(): the waveform viewer shows transient; $SEL_AC"
set ACV_OWN "ase: no curve for 'acv' (vf(lp)): Cannot plot vf(): the waveform viewer shows transient; tick the AC analysis, untick the transient analysis and run to plot the AC rows"

group T2138-1 {
    check "T2138-1 the two doors where the tab shown changes (a tab selected, the tab in front closed) ask wviewer::tab_rows once the tab is on screen, and that is ONE call of the rule a Direct Plot asks (wviewer::door_undrawn: the rows the analysis in view refuses leave, by ase::ui::reload_refuse; with nothing taken out nothing is said; its last word `only`: the rows taken out now are said alone)" \
        [list [ws_body ::wviewer::select_tab {catch {wviewer::tab_rows $token}}] [ws_body ::wviewer::close_tab {catch {wviewer::tab_rows $token}}] \
              [ws_body ::wviewer::tab_rows {wviewer::door_undrawn $token {} {} 1 1 0 1}] \
              [regexp -all {catch \{wviewer::tab_rows \$token\}} [info body ::wviewer::select_tab]] [regexp -all {catch \{wviewer::tab_rows \$token\}} [info body ::wviewer::close_tab]]] \
        {1 1 1 1 1}
    check "T2138-1 asked of a viewer that is not there it says nothing" [list [pcall wviewer::tab_rows no/such/viewer] [rw_said {ase: no curve*}]] {0 {}}
}

if {$GUI} {
    proc tb_has {key label} { expr {[lsearch -exact [concat {*}[rw_legend $key]] $label] >= 0} }
    ## the tab bar's button of tab `id`, pressed as the user presses it
    proc tb_click {key id} {
        set b [wviewer::window_for $key].wvtabs.t$id
        if {![winfo exists $b]} { return NOBUTTON }
        $b invoke
        update
        return [wviewer::tab_id $key]
    }
    ## what the frozen record of tab index `i` holds: the names of its waveforms
    proc tb_frozen {key i} {
        set rec [lindex [wviewer::tab_records $key] $i]
        return [concat {*}[lmap G [wviewer::dget [wviewer::dget $rec layout {}] graphs {}] {lmap t [wviewer::dget $G traces {}] {wviewer::trace_label $t}}]]
    }
    ## what a designer sees of the strips: per strip its names, its typed Y, its X kind
    proc tb_strips {key} {
        return [lmap G [rw_gs $key] {list [lmap t [wviewer::dget $G traces {}] {wviewer::trace_label $t}] [wviewer::dget $G y1 {}] [wviewer::dget $G y2 {}] [string is true -strict [wviewer::dget $G logx 0]] [wviewer::dget $G x1 {}] [wviewer::dget $G x2 {}] [wviewer::dget $G xkindby {}]}]
    }
    proc tb_depth {key} { return [lindex [pcall wviewer::history_depth $key] 0] }
    ## the strip that holds the waveform shown under `label`
    proc tb_strip_of {key label} {
        set i -1
        foreach G [rw_gs $key] {
            incr i
            foreach t [wviewer::dget $G traces {}] { if {[wviewer::trace_label $t] eq $label} { return $i } }
        }
        return -1
    }
    proc tb_close {key} {
        catch {wviewer::set_plot_mode single $key}
        ws_close $key
    }
    ## an AC plot of `lp` and the AC row `acv`, the row's strip given a typed Y range
    proc tb_fixture {sub} {
        set key [rw_session $sub [list $::R_LP $::R_ACV] $::RW_AC]
        rw_window $key
        ## multi-plot: each row on a strip of its own, so that the strip the
        ## AC row leaves is left empty
        pcall wviewer::open $key
        rw_ready $key
        pcall wviewer::set_plot_mode multi $key
        rw_finished $key
        pcall wviewer::axes_apply $key [tb_strip_of $key acv] {y1 -100 y2 10 x1 10 x2 100000 logx 1}
        update
        return $key
    }

    group T2138-2 {
        set key [tb_fixture t2]
        check "T2138-2 fixture: the run's AC plot on the first tab, the AC row `acv` among it, its cell `wave`" [list [rw_cur $key] [tb_has $key acv] [rw_cell $key acv]] {ac 1 wave}
        set id2 [pcall wviewer::new_tab $key]
        update
        rw_select $key $::rw_raw tran lastrun
        rw_hush
        rw_key $key <Control-Key-r>
        check "T2138-2 fixture: a second tab in front, the run's transient selected in Results > Select, Ctrl-R: the viewer shows the transient; the row on the tab that is NOT in front is still there, and nothing was said of it" \
            [list [rw_cur $key] [expr {[lsearch -exact [tb_frozen $key 0] acv] >= 0}] [rw_said {ase: no curve for 'acv'*}]] {tran 1 {}}
        set d0 [llength [wviewer::dget [lindex [wviewer::tab_records $key] 0] undo {}]]
        rw_hush
        set r [tb_click $key 1]
        check "T2138-2 BACK ON THE FIRST TAB (its button in the tab bar): the AC row is NOT drawn from the transient: its waveform has left the tab, its cell reads `no curve`, and ONE line names it with the cure (it was drawn from the transient under its own name, its cell `wave`, with no line)" \
            [list $r [tb_has $key acv] [rw_cell $key acv] [rw_said {ase: no curve for 'acv'*}]] [list 1 0 {no curve} [list $ACV_SEL]]
        check "T2138-2 ...what stays is as it was: the row that names no analysis is drawn; the row is still in the table; the tab's own line was said before the row's" \
            [list [tb_has $key lp] [expr {[rw_cell $key acv] ne {NOROW}}] [expr {[lsearch -glob $::rw_said {wviewer: tab *}] < [lsearch -glob $::rw_said {ase: no curve for 'acv'*}]}]] {1 1 1}
        check "T2138-2 ...and the switch is no undo step: the tab's undo list is as long as when the tab was left" [expr {[tb_depth $key] - $d0}] 0
        set ::t2key $key
        set ::t2id2 $id2
    }
    group T2138-3 {
        set key $::t2key
        set s0 [tb_strips $key]
        set d0 [tb_depth $key]
        rw_hush
        tb_click $key $::t2id2
        tb_click $key 1
        check "T2138-3 BACK AND FORTH AGAIN, with nothing left to take out: nothing is said of a row, and the tab is as it was (its strips, its typed range, its undo list)" \
            [list [rw_said {ase: no curve*}] [expr {[tb_strips $key] eq $s0}] [expr {[tb_depth $key] - $d0}] [rw_cell $key acv]] {{} 1 0 {no curve}}
        set ::t2strips $s0
    }
    group T2138-4 {
        ## the control: the same plot, no second tab, Ctrl-R onto the transient with the tab in front
        set kc [tb_fixture t4]
        rw_select $kc $::rw_raw tran lastrun
        rw_key $kc <Control-Key-r>
        set sc [tb_strips $kc]
        check "T2138-4 WHAT THE TAB HOLDS AFTERWARDS IS WHAT CTRL-R LEAVES ON A TAB IN FRONT (a control session reloaded with its one tab in front): the same strips with the same waveforms; the strip the row left is still there, empty, and its Y is automatic again in both (a Y window belongs to the waveforms it was typed for)" \
            [list [lmap g $::t2strips {lrange $g 0 2}] [lsearch -all -inline -index 0 -exact [lmap g $::t2strips {lrange $g 0 2}] {}]] [list [lmap g $sc {lrange $g 0 2}] {{{} {} {}}}]
        check "T2138-4 ...THE X OF THE STRIP THE ROW LEFT (the issue's Limits): on the tab that was not in front the strip took the transient's linear, automatic X at the Ctrl-R, while its row was still on it (issue 1987); a strip that Ctrl-R empties on the tab in front keeps the X typed on it" \
            [list [lrange [lindex $::t2strips 0] 3 5] [lrange [lindex $sc 0] 3 5]] {{0 {} {}} {1 10 100000}}
        tb_close $kc
    }
    group T2138-5 {
        set key $::t2key
        rw_hush
        rw_key $key <Key-u>
        check "T2138-5 `u` ON THAT TAB AFTERWARDS goes to the step before, and the rule holds there too (issue 2086): the AC row is not drawn from the transient, and its cell reads `no curve`" \
            [list [tb_has $key acv] [rw_cell $key acv] [rw_cur $key]] {0 {no curve} tran}
        check "T2138-5 no background error" $::rw_bg {}
        tb_close $key
    }
    group T2138-6 {
        set key [tb_fixture t6]
        pcall wviewer::new_tab $key
        update
        ## the session set to its transient, not run again: a Direct Plot reads the transient
        rw_analyses $key $::RW_TR
        rw_hush
        set r [pcall ase::ui::dp_finish $key {v(div)}]
        update
        check "T2138-6 fixture: A DIRECT PLOT WITH THE SECOND TAB IN FRONT brings the viewer to the transient; the AC row on the first tab stays there and is not said" \
            [list $r [rw_cur $key] [expr {[lsearch -exact [tb_frozen $key 0] acv] >= 0}] [rw_said {ase: no curve for 'acv'*}]] {1 tran 1 {}}
        rw_hush
        tb_click $key 1
        check "T2138-6 BACK ON THE FIRST TAB: the row has left it, its cell reads `no curve`, one line names it with the cure this state can follow" \
            [list [tb_has $key acv] [rw_cell $key acv] [rw_said {ase: no curve for 'acv'*}]] [list 0 {no curve} [list $ACV_OWN]]
        tb_close $key
    }
    group T2138-7 {
        set key [tb_fixture t7]
        pcall wviewer::new_tab $key
        update
        rw_select $key $::rw_raw tran lastrun
        rw_key $key <Control-Key-r>
        rw_hush
        set r [pcall wviewer::close_tab {} $key]
        update
        check "T2138-7 THE SECOND TAB CLOSED (Ctrl-W, File > Close Tab): the first tab comes to the front, and the same rule is asked: the row has left it, its cell reads `no curve`, one line" \
            [list $r [llength [wviewer::tab_records $key]] [tb_has $key acv] [rw_cell $key acv] [rw_said {ase: no curve for 'acv'*}]] [list 1 1 0 {no curve} [list $ACV_SEL]]
        tb_close $key
    }
    group T2138-8 {
        set key [rw_session t8 [list $R_LP $R_TRV] $::RW_TR]
        rw_window $key
        rw_finished $key
        set id2 [pcall wviewer::new_tab $key]
        update
        rw_key $key <Control-Key-r>
        set l0 [tb_frozen $key 0]
        rw_hush
        tb_click $key 1
        check "T2138-8 A TAB WHOSE ROWS ARE OF THE ANALYSIS IN VIEW (a transient row, the transient reloaded with the second tab in front): back on it nothing is taken out and nothing is said of a row" \
            [list [rw_cur $key] [expr {[concat {*}[rw_legend $key]] eq $l0}] [tb_has $key trv] [rw_said {ase: no curve*}] [rw_cell $key trv]] {tran 1 1 {} wave}
        check "T2138-8 no background error" $::rw_bg {}
        ws_close $key
    }
    group T2138-9 {
        set R_PH {name phlp expr ph(lp) plot 1 save 0}
        set key [rw_session t9 [list $R_LP $R_ACV $R_PH] $::RW_AC]
        rw_window $key
        rw_finished $key
        pcall wviewer::new_tab $key
        update
        rw_select $key $::rw_raw tran lastrun
        rw_hush
        rw_key $key <Control-Key-r>
        set at_r [llength [rw_said {ase: no curve for 'phlp'*}]]
        rw_hush
        tb_click $key 1
        check "T2138-9 ONLY WHAT THE RULE OF CTRL-R TAKES OUT, AND EACH ROW SAID ONCE: a phase row, which the transient cannot draw at all, was said at the Ctrl-R (with the second tab in front) and stays on its tab under its name; back on the tab the AC row leaves and is said once, and the phase is NOT said a second time (it was: the tab door said every row with no curve again); its cell still reads `no curve`" \
            [list $at_r [tb_has $key acv] [tb_has $key phlp] [llength [rw_said {ase: no curve for 'acv'*}]] [llength [rw_said {ase: no curve for 'phlp'*}]] [rw_cell $key phlp] [rw_cell $key acv]] {1 0 1 1 0 {no curve} {no curve}}
        ws_close $key
    }
    group T2138-10 {
        set R_TRD {name trd expr vt(div) plot 1 save 0}
        ## the AC plot on the first tab (lp, acv); a second tab with the
        ## transient's plot (lp, trd); a transient that holds no `div` picked
        ## in Results > Select, Ctrl-R with the second tab in front
        set key [rw_session t10 [list $R_LP $R_ACV $R_TRD] $::RW_AC]
        rw_window $key
        rw_finished $key
        set id2 [pcall wviewer::new_tab $key]
        update
        rw_analyses $key $::RW_TR
        rw_plot $key
        set pk [file join $scratch t10 only_lp.raw]
        ws_tran_file $pk 60 {lp}
        rw_select $key $pk tran path
        rw_hush
        rw_key $key <Control-Key-r>
        set at_r [list [llength [rw_said {ase: no curve for 'trd'*}]] [rw_cell $key trd]]
        rw_hush
        tb_click $key 1
        set c1 [rw_cell $key trd]
        set s1 [list [llength [rw_said {ase: no curve for 'acv'*}]] [llength [rw_said {ase: no curve for 'trd'*}]]]
        tb_click $key $id2
        set c2 [rw_cell $key trd]
        pcall ase::ui::refresh_output_values $key
        update
        set c3 [rw_cell $key trd]
        check "T2138-10 THE VALUE CELL OF ANOTHER ROW KEEPS `no curve` ACROSS THE TAB DOOR: a transient row whose signal the result in view lacks was said at the Ctrl-R (the second tab in front) and its cell read `no curve`; back on the first tab the AC row leaves and is said once, the transient row is NOT said again, and its cell still reads `no curve` (it read `wave` beside a waveform with no curve: the tab door forgot every row it did not take out itself); the same on the second tab again and after a fill of the pane" \
            [list $at_r $c1 $s1 $c2 $c3 [llength [rw_said {ase: no curve for 'trd'*}]]] {{1 {no curve}} {no curve} {1 0} {no curve} {no curve} 0}
        check "T2138-10 no background error" $::rw_bg {}
        ws_close $key
    }
    ## THE JOIN WITH ISSUES 2146 AND 2147 (the eleventh round's join J_VIEW):
    ## since those issues a noise run plots its spectra, so a NOISE result can
    ## be the result in view when a tab comes back, and a spectrum's row can
    ## stand on a tab that is not in front. The rule of this issue on that
    ## road, both ways round. A noise result holds no net and a transient no
    ## spectrum, so neither can draw the other's row under its own name: the
    ## rule finds nothing to take out (its own exception, row T2138-9: "a row
    ## the data in view cannot draw anyway" stays for the reload that draws it
    ## again), and the rows below hold that nothing is drawn wrongly, nothing
    ## is said twice and no step is taken.
    group T2138-J {
        set D [file join [file normalize [file dirname [info script]]] data]
        set F_NOISE [file join $D noise_stock_ngspice_2146.raw]
        set NZ {type noise enabled 1 out v(out) insrc V1 sweep dec points 10 start 1 stop 1e6}
        set A_NZ [list {type op enabled 0} {type dc enabled 0} {type ac enabled 0 start 1 stop 1e6 points 5} {type tran enabled 0 stop 10m step 100u} $NZ]
        set R_ON {name on expr onoise_spectrum plot 1 save 0}
        set TRV_NZ "ase: cannot auto-plot 'trv' (vt(lp)): Cannot plot vt(): the waveform viewer shows noise; tick the transient analysis and run to plot the transient rows"
        set LP_NZ "ase: cannot auto-plot 'lp': *'lp' is not in a noise result, which holds noise spectra and no nets or currents: tick AC or a transient beside noise and run to plot the row (the run then shows that analysis), or untick its Plot"
        ## what has no curve from the result in view (the viewer's own list,
        ## which holds the tabs that are not in front too), by the legend's name
        proc tj_dead {key} { return [lsort [lmap u [pcall wviewer::undrawn $key] {lindex $u 2}]] }
        ## the first tab: the run's transient, a transient row among it
        set key [rw_session tj [list $R_LP $R_TRV $R_ON] $::RW_TR]
        rw_window $key
        rw_finished $key
        set f0 [list [rw_cur $key] [tb_has $key trv] [tb_has $key lp] [rw_cell $key trv] [tj_dead $key]]
        set id2 [pcall wviewer::new_tab $key]
        update
        ## the bench set to its noise analysis and run: the run's plot draws the
        ## spectrum on the second tab, the one in front
        rw_analyses $key $A_NZ
        file copy -force $F_NOISE $::rw_raw
        ws_results $key
        rw_hush
        rw_finished $key
        check "T2138-J fixture: a transient plot on the first tab (`lp` and the transient row `trv`, both drawn); a second tab in front; the bench set to noise alone and run: the run's plot draws the spectrum `on` on the second tab on a logarithmic X and the viewer shows noise; the plot names each of the two rows it cannot draw ONCE, with the cure this bench can follow; the rows on the tab that is NOT in front are still there, and the viewer lists them as having no curve (the spectrum is not in that list)" \
            [list $f0 [rw_cur $key] [tb_has $key on] [rw_logs $key] [tj_dead $key] [llength [rw_said $TRV_NZ]] [llength [rw_said $LP_NZ]] [lsort [tb_frozen $key 0]]] \
            {{tran 1 1 wave {}} noise 1 1 {lp trv} 1 1 {lp trv}}
        set d0 [llength [wviewer::dget [lindex [wviewer::tab_records $key] 0] undo {}]]
        rw_hush
        set r [tb_click $key 1]
        check "T2138-J BACK ON THE FIRST TAB WITH A NOISE RESULT IN VIEW: no row is drawn from the noise result under a net's name: both waveforms stay under their names with NO CURVE (the viewer's own list of what has none), on the X of the result in view; nothing is taken out and nothing is said a second time (the run's plot named both); the transient row's cell says why it has no value" \
            [list $r [tb_has $key trv] [tb_has $key lp] [tj_dead $key] [rw_logs $key] [rw_said {ase: no curve*}] [rw_said {ase: cannot auto-plot*}] [rw_cell $key trv]] \
            {1 1 1 {lp trv} 1 {} {} {Cannot evaluate: this result has no transient analysis}}
        check "T2138-J ...and the switch is no undo step" [expr {[tb_depth $key] - $d0}] 0
        set s0 [tb_strips $key]
        rw_hush
        tb_click $key $id2
        set on2 [list [tb_has $key on] [rw_logs $key] [tj_dead $key]]
        tb_click $key 1
        check "T2138-J ...back and forth again: the second tab still draws the spectrum on its logarithmic X, nothing is said of a row, and the first tab is as it was" \
            [list $on2 [rw_said {ase: no curve*}] [expr {[tb_strips $key] eq $s0}] [tj_dead $key]] {{1 1 {lp trv}} {} 1 {lp trv}}
        check "T2138-J no background error" $::rw_bg {}
        tb_close $key
        ## the other way round: the spectrum's row on the first tab, a transient plotted on the second
        set ON_TR "ase: cannot auto-plot 'on' (onoise_spectrum): *'onoise_spectrum' is a vector of a noise result and the viewer shows a transient analysis: the row needs a noise result in view (select a noise result in Results > Select… and press ~)"
        set key [rw_session tk [list $R_LP $R_TRV $R_ON] $A_NZ]
        file copy -force $F_NOISE $::rw_raw
        ws_results $key
        rw_window $key
        rw_finished $key
        set f0 [list [rw_cur $key] [tb_has $key on] [tj_dead $key]]
        set id2 [pcall wviewer::new_tab $key]
        update
        rw_analyses $key $::RW_TR
        file copy -force $::rw_fixture $::rw_raw
        ws_results $key
        rw_hush
        rw_finished $key
        set at_run [list [rw_cur $key] [tb_has $key trv] [tb_has $key on] [llength [rw_said $ON_TR]]]
        set fr0 [tb_frozen $key 0]
        rw_hush
        tb_click $key 1
        check "T2138-J THE OTHER WAY ROUND (the noise run's spectrum `on` drawn on the first tab; a second tab in front; the bench set to its transient and run): the run's plot draws the transient's rows on the second tab and names the spectrum's row ONCE, with what it needs; back on the first tab the spectrum's row, which names no analysis, stays under its name with NO CURVE on the X of the result in view, and nothing is said a second time" \
            [list $f0 $at_run [expr {[lsearch -exact $fr0 on] >= 0}] [tb_has $key on] [tj_dead $key] [rw_logs $key] [rw_said {ase: no curve*}] [rw_said {ase: cannot auto-plot*}]] \
            {{noise 1 {}} {tran 1 0 1} 1 1 on 0 {} {}}
        check "T2138-J no background error (the other way round)" $::rw_bg {}
        tb_close $key
        ## WHERE THE RULE DOES TAKE A ROW OUT ON A BENCH WITH NOISE: an AC row
        ## on the first tab; a second tab in front; the bench set to a DC sweep
        ## beside noise with no spectrum's row ticked and run. By issue 2147's
        ## rule that run shows the SWEEP, which holds the row's net: back on
        ## the first tab the AC row would be drawn from the sweep. It leaves,
        ## and its line carries the cure of a bench that shows the sweep itself
        ## (ase::ui::reload_refuse asks issue 2147's rule which analysis the
        ## session shows: with the registry's order alone, noise above the
        ## sweep, the line told to select a result in Results > Select)
        set F_DCNZ [file join $D dcnoise_stock_ngspice_2147.raw]
        set A_AC1  {{type op enabled 0} {type dc enabled 0} {type ac enabled 1 start 1 stop 1e6 points 5} {type tran enabled 0 stop 10m step 100u}}
        set A_DCNZ [list {type op enabled 0} {type dc enabled 1} {type ac enabled 0 start 1 stop 1e6 points 5} {type tran enabled 0 stop 10m step 100u} $NZ]
        set R_O   {name o expr v(out) plot 1 save 0}
        set R_ACO {name aco expr vf(out) plot 1 save 0}
        set ACO_OWN "ase: no curve for 'aco' (vf(out)): Cannot plot vf(): the waveform viewer shows DC sweep; tick the AC analysis and run to plot the AC rows"
        set got {}
        foreach ctl {0 1} {
            set key [rw_session tl$ctl [list $R_O $R_ACO [dict replace $R_ON plot 0]] $A_AC1]
            set fh [open $::rw_raw w]
            fconfigure $fh -translation binary
            ws_block $fh {AC Analysis} complex [ws_vars frequency {out in}] 21
            close $fh
            ws_results $key
            rw_window $key
            pcall wviewer::open $key
            rw_ready $key
            pcall wviewer::set_plot_mode multi $key
            rw_finished $key
            set f0 [list [rw_cur $key] [tb_has $key aco] [rw_cell $key aco]]
            set id2 [pcall wviewer::new_tab $key]
            update
            rw_analyses $key $A_DCNZ
            file copy -force $F_DCNZ $::rw_raw
            ws_results $key
            rw_finished $key
            set at_run [list [rw_cur $key] [expr {[lsearch -exact [tb_frozen $key 0] aco] >= 0}]]
            if {$ctl} {
                rename ::ase::plot_state_shown ::ase::plot_state_shown_2138j
                proc ::ase::plot_state_shown {state raw} { return $state }
            }
            rw_hush
            tb_click $key 1
            set line [rw_said {ase: no curve for 'aco'*}]
            if {$ctl} {
                rename ::ase::plot_state_shown {}
                rename ::ase::plot_state_shown_2138j ::ase::plot_state_shown
            }
            lappend got [list $f0 $at_run [tb_has $key aco] [tb_has $key o] [rw_cell $key aco] [llength $line] \
                              [expr {[lindex $line 0] eq $ACO_OWN}] [string match {*Results > Select*} [lindex $line 0]]]
            tb_close $key
        }
        check "T2138-J WHERE THE RULE TAKES A ROW OUT ON A BENCH WITH NOISE (an AC row on the first tab; a second tab in front; a DC sweep beside noise, no spectrum's row ticked, run: the sweep is shown, and it holds the row's net): back on the first tab the AC row is NOT drawn from the sweep: it leaves, its cell says why it has no value (the run's file holds no AC analysis), the net's own row stays drawn, and ONE line names it with the cure of a bench that shows the sweep (tick the AC analysis and run); with issue 2147's rule taken out of the question (the control) the row leaves the same way and the line tells to select a result" \
            $got {{{ac 1 wave} {dc 1} 0 1 {Cannot evaluate: this result has no AC analysis} 1 1 0} {{ac 1 wave} {dc 1} 0 1 {Cannot evaluate: this result has no AC analysis} 1 0 1}}
        check "T2138-J no background error (a DC sweep beside noise)" $::rw_bg {}
    }
} else {
    puts "skip: T2138-2 to T2138-10 and T2138-J need a display (the viewer's tabs, its reload and its tab bar)"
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
