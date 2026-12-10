# tests/headless/test_ase_row_other_kind_cause_2067.tcl -- issue 2067: a row
# of another kind than the result in view is told the true cause: a net row
# over a noise result that a noise result holds no nets, a noise row over
# another result that it needs a noise result in view.
#
# The user's card
# (`row-of-another-kind-than-the-result-in-view-is-told-a-wrong-cause`,
# answered `clauses`): "Two more sentences in the line: one for a noise result
# in view, one for a noise name over another result."
#
# Issue    doc/claude/issues/2067-*.md
# Code     src/ase_window.tcl ase::ui::plot_unknown_words (its `an`),
#          ase::ui::auto_plot (the call)
# Fixture  tests/headless/ase_rows_lib.tcl, tests/headless/wave_sentences_lib.tcl
#
# Bands (both arms)
#   P2067-1  the two sentences, and the neighbours that keep theirs
# Bands (display arm only)
#   P2067-2  one results file with a transient, an AC sweep and a noise sweep:
#            the plot button over each; each cure followed as written
#   P2067-3  a net row written as a bare name, and a net whose name holds the
#            word `noise`, over the noise sweep; the cure followed
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_ase_row_other_kind_cause_2067
#   tests/headless/run_suites.sh test_ase_row_other_kind_cause_2067

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
source [file join [file dirname [info script]] wave_sentences_lib.tcl]
set scratch [test_scratch ase_row_other_kind_cause_2067]

set HEAD "(not an operator/function, number or raw variable)"
set TO_OTHER "select a result of another analysis in Results > Select… and press ~"
set TO_NOISE "select a noise result in Results > Select… and press ~"
set NET_OVER_NOISE "'v(lp)' is not in a noise result, which holds noise spectra and no nets or currents: the row needs a result of another analysis in view ($TO_OTHER)"
proc p_noise_over {an} { return "'onoise_spectrum' is a vector of a noise result and the viewer shows $an analysis: the row needs a noise result in view ($::TO_NOISE)" }

group P2067-1 {
    set nz [dict create frequency frequency onoise_spectrum onoise_spectrum inoise_spectrum inoise_spectrum]
    set ac [dict create frequency frequency v(lp) v(lp) v(div) v(div)]
    check "P2067-1 A NET ROW OVER A NOISE RESULT, its Save ticked: it is told that a noise result holds no nets, and the door that brings another analysis in view (it was told `check the name against the design`)" \
        [pcall ase::ui::plot_unknown_words v(lp) $nz 1 measures 0 1 {} {} noise] $NET_OVER_NOISE
    check "P2067-1 ...the same whatever the row's Save, Save All for the nets and the result's place say, and for a current and a device's parameter" \
        [list [pcall ase::ui::plot_unknown_words v(lp) $nz 0 measures 1 1 {the saved result 'nzres'} {} noise] \
              [string match "'i(v1)' is not in a noise result, *" [pcall ase::ui::plot_unknown_words i(v1) $nz 1 saves 0 1 {} {} noise]] \
              [string match "'@m.xm1\\\[id\\\]' is not in a noise result, *" [pcall ase::ui::plot_unknown_words {@m.xm1[id]} $nz 1 measures 0 1 {} {} noise]]] \
        [list $NET_OVER_NOISE 1 1]
    check "P2067-1 A NOISE NAME OVER ANOTHER RESULT: it is told that the name is a noise result's and that the row needs one in view (it was told that it is a value a script computed, to be replaced by the row's formula)" \
        [list [pcall ase::ui::plot_unknown_words onoise_spectrum $ac 0 measures 0 1 {} {} ac] \
              [pcall ase::ui::plot_unknown_words onoise_spectrum $ac 0 measures 0 1 {} {} tran] \
              [string match "'inoise_spectrum' is a vector of a noise result *" [pcall ase::ui::plot_unknown_words inoise_spectrum $ac 0 measures 0 1 {} {} ac]] \
              [string match "'onoise.m1.id' is a vector of a noise result *" [pcall ase::ui::plot_unknown_words onoise.m1.id $ac 0 measures 0 1 {} {} ac]]] \
        [list [p_noise_over {an AC}] [p_noise_over {a transient}] 1 1]
    check "P2067-1 THE NEIGHBOURS KEEP THEIR SENTENCES: a net the run's own AC result lacks (Save ticked, and not), a bare name over it, a noise name a noise result lacks, a noise total over the spectra, and every call that names no analysis (as before this issue)" \
        [list [pcall ase::ui::plot_unknown_words v(c) $ac 1 measures 0 1 {} {} ac] \
              [pcall ase::ui::plot_unknown_words v(c) $ac 0 measures 0 1 {} {} ac] \
              [string match "'gain' names no vector of the results*" [pcall ase::ui::plot_unknown_words gain $ac 0 measures 0 1 {} {} ac]] \
              [string match "'onoise.m9.id' names no vector of the results*" [pcall ase::ui::plot_unknown_words onoise.m9.id $nz 0 measures 0 1 {} {} noise]] \
              [pcall ase::ui::plot_unknown_words v(onoise_total) $nz 0 measures 0 1 {} {} noise] \
              [pcall ase::ui::plot_unknown_words v(lp) $nz 1] \
              [string match "'onoise_spectrum' names no vector of the results*" [pcall ase::ui::plot_unknown_words onoise_spectrum $ac 0]]] \
        [list "'v(c)' is not in the results of this run though the row's Save is ticked: check the name against the design" \
              "'v(c)' is not in the results of this run: tick the row's Save and run again" 1 1 \
              "'v(onoise_total)' is not in the results of this run: tick the row's Save and run again" \
              "'v(lp)' is not in the results of this run though the row's Save is ticked: check the name against the design" 1]
    proc p_net {tok} { return "'$tok' is not in a noise result, which holds noise spectra and no nets or currents: the row needs a result of another analysis in view ($::TO_OTHER)" }
    check "P2067-1 A NET ROW OVER A NOISE RESULT WHATEVER ITS SPELLING: a bare name with its Save ticked, or in the Saves tab (`lp`: it was told that it is a value a script computed), and a net whose name holds the word (`v(noise_out)`, `v(vnoise)`: they were told to check the name against the design)" \
        [list [pcall ase::ui::plot_unknown_words lp $nz 1 measures 0 1 {} {} noise] [pcall ase::ui::plot_unknown_words lp $nz 0 saves 0 1 {} {} noise] \
              [pcall ase::ui::plot_unknown_words v(noise_out) $nz 1 measures 0 1 {} {} noise] [pcall ase::ui::plot_unknown_words v(vnoise) $nz 1 measures 0 1 {} {} noise] \
              [pcall ase::ui::plot_unknown_words v1#branch $nz 1 measures 0 1 {} {} noise]] \
        [list [p_net lp] [p_net lp] [p_net v(noise_out)] [p_net v(vnoise)] [p_net v1#branch]]
    check "P2067-1 ...a bare name with its Save unticked in the Measures tab may be a script's value and keeps that sentence; so does a phase column, which is no net" \
        [list [string match "'gain' names no vector of the results*" [pcall ase::ui::plot_unknown_words gain $nz 0 measures 0 1 {} {} noise]] \
              [string match "'ph(lp)' names no vector of the results*" [pcall ase::ui::plot_unknown_words ph(lp) $nz 1 measures 0 1 {} {} noise]]] {1 1}
    check "P2067-1 A NOISE NAME IS ONE THE SIMULATOR GIVES A NOISE VECTOR, not any name that begins so: `inoise_ref`, a script's value, over a transient keeps the script's sentence (it was told that it is a vector of a noise result); `v(onoise)` is a net; the totals and a device's share are noise names" \
        [list [string match "'inoise_ref' names no vector of the results*" [pcall ase::ui::plot_unknown_words inoise_ref $ac 0 measures 0 1 {} {} tran]] \
              [pcall ase::ui::plot_unknown_words v(onoise) $ac 1 measures 0 1 {} {} tran] \
              [string match "'onoise_total' is a vector of a noise result *" [pcall ase::ui::plot_unknown_words onoise_total $ac 0 measures 0 1 {} {} ac]] \
              [string match "'inoise_total_r1' is a vector of a noise result *" [pcall ase::ui::plot_unknown_words inoise_total_r1 $ac 0 measures 0 1 {} {} ac]] \
              [string match "'onoise_r1' is a vector of a noise result *" [pcall ase::ui::plot_unknown_words onoise_r1 $ac 0 measures 0 1 {} {} dc]]] \
        [list 1 "'v(onoise)' is not in the results of this run though the row's Save is ticked: check the name against the design" 1 1 1]
    ## (issue 2147: the call goes on after the analysis with one more word, the
    ## analysis of the session's own run where this plot reads that run; the
    ## pin read `$sim_t]`, the end of the call)
    check "P2067-1 the plot hands the line the analysis it reads" [ws_body ::ase::ui::auto_plot {[dict get $look2023 iq] $sim_t }] 1
}

if {$GUI} {
    proc p_lines {} { rw_said {ase: cannot auto-plot*} }
    group P2067-2 {
        set key [rw_session p2 [list {name lpv expr v(lp) plot 1 save 1} {name on expr onoise_spectrum plot 1 save 0}] $::RW_AC]
        ws_three_file $::rw_raw
        ws_results $key
        set top [rw_window $key]
        rw_hush
        rw_finished $key
        check "P2067-2 one results file with a transient, an AC sweep and a noise sweep; the run's AC plot: the net row is drawn, and the noise row is told that its name is a noise result's and what brings one in view" \
            [list [rw_cur $key] [concat {*}[rw_legend $key]] [p_lines]] \
            [list ac lpv [list "ase: cannot auto-plot 'on' (onoise_spectrum): unknown token 'onoise_spectrum' $HEAD; [p_noise_over {an AC}]"]]
        ## the cure followed as written: a noise result selected, the plot button
        set sel [rw_select $key $::rw_raw noise lastrun]
        rw_hush
        rw_plot $key
        check "P2067-2 THE CURE FOLLOWED (Results > Select of the noise sweep, the plot button): the noise row is drawn, and the net row, its Save ticked, is told that a noise result holds no nets and what brings another analysis in view" \
            [list $sel [rw_cur $key] [concat {*}[rw_legend $key]] [p_lines]] \
            [list 1 noise on [list "ase: cannot auto-plot 'lpv' (v(lp)): unknown token 'v(lp)' $HEAD; $NET_OVER_NOISE"]]
        ## and that cure followed: the transient selected, the plot button
        set sel [rw_select $key $::rw_raw tran lastrun]
        rw_hush
        rw_plot $key
        check "P2067-2 THAT CURE FOLLOWED (Results > Select of the transient, the plot button): the net row is drawn again, and the noise row's line names the transient" \
            [list $sel [rw_cur $key] [concat {*}[rw_legend $key]] [p_lines]] \
            [list 1 tran lpv [list "ase: cannot auto-plot 'on' (onoise_spectrum): unknown token 'onoise_spectrum' $HEAD; [p_noise_over {a transient}]"]]
        check "P2067-2 no background error" $::rw_bg {}
        ws_close $key
    }
    group P2067-3 {
        set key [rw_session p3 [list {name barelp expr lp plot 1 save 1} {name vnz expr v(noise_out) plot 1 save 1}] $::RW_AC]
        ws_three_file $::rw_raw
        ws_results $key
        set top [rw_window $key]
        rw_finished $key
        set sel [rw_select $key $::rw_raw noise lastrun]
        rw_hush
        rw_plot $key
        check "P2067-3 A NET ROW WRITTEN AS A BARE NAME (`lp`, Save ticked, as the rows of a saved state are) and A NET WHOSE NAME HOLDS THE WORD (`v(noise_out)`), plotted over the noise sweep: both are told that a noise result holds no nets (the first was told `a value that a script of a bench computed`, the second `check the name against the design`)" \
            [list $sel [rw_cur $key] [p_lines]] \
            [list 1 noise [list "ase: cannot auto-plot 'barelp' (lp): unknown token 'lp' $HEAD; [p_net lp]" \
                                "ase: cannot auto-plot 'vnz' (v(noise_out)): unknown token 'v(noise_out)' $HEAD; [p_net v(noise_out)]"]]
        set sel [rw_select $key $::rw_raw tran lastrun]
        rw_hush
        rw_plot $key
        check "P2067-3 THE CURE FOLLOWED (Results > Select of the transient, the plot button): the bare-name row is drawn; the net the design does not have is told that, over a result that holds nets" \
            [list $sel [rw_cur $key] [concat {*}[rw_legend $key]] [p_lines]] \
            [list 1 tran barelp [list "ase: cannot auto-plot 'vnz' (v(noise_out)): unknown token 'v(noise_out)' $HEAD; 'v(noise_out)' is not in the results of this run though the row's Save is ticked: check the name against the design"]]
        check "P2067-3 no background error" $::rw_bg {}
        ws_close $key
    }
} else {
    puts "skip: P2067-2 and P2067-3 need a display (the real viewer refuses the row; the plot button after Results > Select)"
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
