# tests/headless/test_wave_undo_row_rule_2086.tcl -- issue 2086: after `u` (and
# `U`) in the Waveform Viewer the rule of the reload holds: a row written for
# another analysis than the one in view is not drawn from it, is said, and the
# Value cells follow.
#
# The user's card
# (`u-after-a-reload-draws-a-row-of-another-analysis-from-the-result-in-view`,
# answered `rule`): "After `u` the rule of the reload holds: a row of another
# analysis is not drawn, is said, and the cells follow. `u` then shows the plot
# before, less the rows that the result in view cannot draw."
#
# Issue    doc/claude/issues/2086-*.md
# Code     src/wave_viewer.tcl wviewer::step_rows, wviewer::history_step
#          (the rule itself is issue 2021's: ase::ui::reload_refuse,
#          wviewer::undrawn, wviewer::undrawn_say, ase::ui::reload_undrawn)
# Fixture  tests/headless/ase_rows_lib.tcl (its header)
#
# Bands (both arms)
#   V2086-1  the door: wviewer::history_step asks the reload's rule once the
#            step is on screen; with no viewer nothing is asked
# Bands (display arm only)
#   V2086-2  the card's steps: an AC plot, one undo step, Ctrl-R onto a
#            transient, `u`: the row is not drawn, is said, the cells follow
#   V2086-3  the walk of `u` and `U` to both ends; no press of it draws the
#            row from the transient, and a press that changes no row says
#            nothing about rows
#   V2086-4  the cure of the line followed; a viewer whose rows are all of
#            the analysis in view: `u` and `U` say nothing
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_wave_undo_row_rule_2086
#   tests/headless/run_suites.sh test_wave_undo_row_rule_2086
#   tests/headless/run_suites.sh --logdir test_wave_undo_row_rule_2086

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
set scratch [test_scratch undo_row_rule_2086]

set R_LP   {name lp expr lp plot 1 save 0}
set R_PH   {name phlp expr ph(lp) plot 1 save 0}
set R_ACV  {name acv expr vf(lp) plot 1 save 0}
set R_TRV  {name trv expr vt(lp) plot 1 save 0}
set SEL_AC "select a result that holds an AC analysis in Results > Select and press ~ to plot the AC rows"

group V2086-1 {
    set b [info body wviewer::history_step]
    set ia [string first {wviewer::state_apply $token $snap $view} $b]
    set ir [string first {wviewer::step_rows $token $sr_was} $b]
    check "V2086-1 the door: u and U ask the reload's rule once the step is on screen (wviewer::history_step calls wviewer::step_rows after wviewer::state_apply)" \
        [expr {$ia >= 0 && $ir > $ia}] 1
    set s [info body wviewer::step_rows]
    check "V2086-1 ...and it is the reload's own rule that is asked, not a second one: the rows are refused by ase::ui::reload_refuse, what has no curve is found by wviewer::undrawn and said by wviewer::undrawn_say" \
        [list [expr {[string first {::ase::ui::reload_refuse $token $type} $s] >= 0}] \
              [expr {[string first {wviewer::undrawn $token} $s] >= 0}] \
              [expr {[string first {wviewer::undrawn_say $token $dead $rf $type} $s] >= 0}]] {1 1 1}
    rw_hush
    check "V2086-1 with no viewer and no data in view nothing is asked and nothing is said" \
        [list [pcall wviewer::step_rows no/such/viewer {}] [rw_said *]] {0 {}}
}

if {$GUI} {
    proc ur_close {key} {
        catch {wviewer::close $key}
        catch {ase::ui::close $key}
        update
        catch {ase::session_close $key}
    }
    ## a key on the viewer's plot, the keyboard there first; what was said since
    proc ur_key {key seq} {
        rw_hush
        return [rw_key $key $seq]
    }
    group V2086-2 {
        set key [rw_session v2 [list $R_LP $R_PH $R_ACV $R_TRV] $::RW_AC]
        set top [rw_window $key]
        rw_finished $key
        ## one undo step between the plot and the reload: a typed Y window
        set r [pcall wviewer::axes_apply $key 0 {y1 -100 y2 10}]
        update
        check "V2086-2 fixture: the run's AC plot draws the signal, the AC row `acv` and the phase; a Y range typed on the first strip (the command of Graph > Axes...) is one undo step" \
            [list $r [rw_cur $key] [rw_legend $key] [rw_cell $key acv] [lindex [pcall wviewer::history_depth $key] 0]] {1 ac {{lp acv} phlp} wave 1}
        rw_select $key $::rw_raw tran lastrun
        ur_key $key <Control-Key-r>
        check "V2086-2 Ctrl-R onto the transient takes the AC row out and says it (issue 2021)" \
            [list [rw_cur $key] [rw_legend $key] [llength [rw_said {ase: no curve after the reload for 'acv'*}]] [rw_cell $key acv]] {tran {lp phlp} 1 {no curve}}
        set had [ur_key $key <Key-u>]
        check "V2086-2 THE CARD: u puts the plot of before the typed Y back, LESS the AC row: `acv` is not drawn from the transient (it was, under its name: a wrong curve)" \
            [list $had [rw_cur $key] [rw_legend $key] [rw_texts $key]] {1 tran {lp phlp} {lp ph(lp)}}
        check "V2086-2 ...IT IS SAID, in the reload's own words, with what plots it again" \
            [rw_said {ase: no curve after the reload for 'acv'*}] \
            [list "ase: no curve after the reload for 'acv' (vf(lp)): Cannot plot vf(): the waveform viewer shows transient; $SEL_AC"]
        check "V2086-2 ...AND THE CELLS FOLLOW: the AC row and the phase row read `no curve`, the signal reads its figure" \
            [list [rw_cell $key acv] [rw_cell $key phlp] [expr {[rw_cell $key lp] ni {wave {no curve} {}}}]] {{no curve} {no curve} 1}
        check "V2086-2 no background error" $::rw_bg {}
        # V2086-3
        set d1 [pcall wviewer::history_depth $key]
        set seen {}
        set saidrows 0
        for {set i 0} {$i < 6} {incr i} {
            ur_key $key <Key-u>
            lappend seen [rw_texts $key]
            incr saidrows [llength [rw_said {ase: no curve after the reload for 'acv'*}]]
        }
        set d2 [pcall wviewer::history_depth $key]
        for {set i 0} {$i < 8} {incr i} {
            ur_key $key <Key-U>
            lappend seen [rw_texts $key]
            incr saidrows [llength [rw_said {ase: no curve after the reload for 'acv'*}]]
        }
        set d3 [pcall wviewer::history_depth $key]
        set wrong 0
        foreach s $seen { foreach strip $s { if {[lsearch -exact $strip v(lp)] >= 0} { incr wrong } } }
        check "V2086-3 THE WALK: u until nothing is left and U until nothing is left: no press draws the AC row's waveform from the transient" \
            [list $wrong [lindex $d2 0] [lindex $d3 1]] {0 0 0}
        check "V2086-3 ...the steps are the hand list's, one step (the typed Y): after the first u none is left to take and one to give; six more u change nothing; U gives the one step again and seven more change nothing" \
            [list $d1 $d2 $d3] {{0 1} {0 1} {1 0}}
        check "V2086-3 NO FLOOD: the presses of that walk that took no row out said nothing about the row" $saidrows 0
        check "V2086-3 no background error" $::rw_bg {}
        # V2086-4: the cure of the line, followed as written
        rw_select $key $::rw_raw ac lastrun
        rw_hush
        rw_plot $key
        check "V2086-4 THE CURE FOLLOWED AS WRITTEN (Results > Select of the AC result, the plot button): `acv` is drawn again and reads `wave`" \
            [list [rw_cur $key] [rw_legend $key] [rw_cell $key acv] [rw_said {ase: no curve*}]] {ac {{lp acv} phlp} wave {}}
        ur_close $key
    }
    group V2086-4 {
        set key [rw_session v4 [list $R_LP $R_TRV] $::RW_TR]
        set top [rw_window $key]
        rw_finished $key
        pcall wviewer::axes_apply $key 0 {y1 0 y2 1}
        update
        set l0 [rw_legend $key]
        set had [ur_key $key <Key-u>]
        set s1 [rw_said *]
        ur_key $key <Key-U>
        check "V2086-4 a viewer whose rows are all of the analysis in view: u and U walk as before and say nothing about rows; the rows stay drawn and their cells as they were" \
            [list $had $l0 [rw_legend $key] [lsearch -all -inline -glob $s1 {*no curve*}] [rw_said {*no curve*}] [rw_cell $key trv]] \
            [list 1 {{lp trv}} {{lp trv}} {} {} wave]
        check "V2086-4 no background error" $::rw_bg {}
        ur_close $key
    }
} else {
    puts "skip: V2086-2 to V2086-4 need a display (the real viewer and session window, real keys)"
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
