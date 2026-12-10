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
} else {
    puts "skip: T2138-2 to T2138-10 need a display (the viewer's tabs, its reload and its tab bar)"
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
