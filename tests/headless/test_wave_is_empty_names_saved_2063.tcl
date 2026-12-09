# tests/headless/test_wave_is_empty_names_saved_2063.tcl -- issue 2063: the
# lines `wviewer: trace '...' is empty` name a saved result as the reload's
# own line does; a results file that is not a saved result keeps its file name.
#
# The user's card
# (`is-empty-lines-name-a-saved-result-by-its-file-which-is-named-as-the-last-runs`,
# answered `name`): "These lines name a saved result as the reload's line does
# `... the viewer now shows the transient analysis of tranres; ...`; a results
# file that is not a saved result keeps its file name."
#
# Issue    doc/claude/issues/2063-*.md
# Code     src/wave_viewer.tcl wviewer::result_name, wviewer::expr_lost_msg
# Fixture  tests/headless/ase_rows_lib.tcl, tests/headless/wave_sentences_lib.tcl
#
# Bands (both arms)
#   P2063-1  the name a sentence calls a result by; the six sentences
# Bands (display arm only)
#   P2063-2  the card's steps: Results > Select of the saved transient, Ctrl-R
#   P2063-3  the last run's own file keeps its file name
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_wave_is_empty_names_saved_2063
#   tests/headless/run_suites.sh test_wave_is_empty_names_saved_2063

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
source [file join [file dirname [info script]] wave_sentences_lib.tcl]
set scratch [test_scratch wave_is_empty_names_saved_2063]

set R_LP   {name lp expr lp plot 1 save 0}
set R_DB   {expr db(vf(lp)) plot 1 save 0}

group P2063-1 {
    set key [rw_session p1 [list $R_LP $R_DB] $::RW_BOTH]
    set saved [rw_save_as $key tranres]
    check "P2063-1 fixture: the session's results saved under the name `tranres`; the file inside the saved result bears the name of the last run's file" \
        [list [expr {$saved ne {} && [file exists $saved]}] [file tail $saved] [expr {[file normalize $saved] ne [file normalize $::rw_raw]}]] {1 tbrw_ase.raw 1}
    check "P2063-1 the name a sentence calls a result by: a saved result by the name it was saved under, the last run's file by its file name, a file anywhere else by its file name" \
        [list [pcall wviewer::result_name $saved] [pcall wviewer::result_name $::rw_raw] [pcall wviewer::result_name /no/such/dir/x.raw] [pcall wviewer::result_name {}]] \
        {tranres tbrw_ase.raw x.raw {}}
    check "P2063-1 THE CARD'S LINE: an expression computed on the AC analysis, a saved transient in view: the line names the saved result (it named `tbrw_ase.raw`, the name of the last run's file)" \
        [pcall wviewer::expr_lost_msg analysis db(vf(lp)) ac tran $saved] \
        "wviewer: trace 'db(vf(lp))' is empty: it was computed on the AC analysis and the viewer now shows the transient analysis of tranres; it draws again when the viewer shows the AC analysis"
    check "P2063-1 ...and the same line over the last run's own file keeps the file's name" \
        [pcall wviewer::expr_lost_msg analysis db(vf(lp)) ac tran $::rw_raw] \
        "wviewer: trace 'db(vf(lp))' is empty: it was computed on the AC analysis and the viewer now shows the transient analysis of tbrw_ase.raw; it draws again when the viewer shows the AC analysis"
    check "P2063-1 the four other `is empty` lines that name the result name it the same way, and none of the six names the file inside the saved result" \
        [list [lmap k {missing unknown ambiguous failed} {string match {*(the transient analysis of tranres)*} [pcall wviewer::expr_lost_msg $k L v(x) tran $saved]}] \
              [lmap k {missing analysis trace unknown ambiguous failed} {string match *tbrw_ase.raw* [pcall wviewer::expr_lost_msg $k L v(x) tran $saved]}]] \
        {{1 1 1 1} {0 0 0 0 0 0}}
    catch {ase::session_close $key}
}

if {$GUI} {
    group P2063-2 {
        ## the card's steps: a run with the transient in view, saved as tranres;
        ## the transient unticked and the run's AC plot with an expression row
        set key [rw_session p2 [list $R_LP $R_DB] $::RW_BOTH]
        set top [rw_window $key]
        rw_finished $key
        set saved [rw_save_as $key tranres]
        rw_analyses $key $::RW_AC
        rw_finished $key
        ## (the names are read strip by strip and joined: which strip the dB row stands on is another issue's rule)
        check "P2063-2 fixture: the AC plot shows the signal and the dB row" [list [rw_cur $key] [concat {*}[rw_legend $key]]] {ac {lp db(vf(lp))}}
        rw_select $key $saved tran saved
        rw_hush
        set had [rw_key $key <Control-Key-r>]
        check "P2063-2 Results > Select of the saved transient and Ctrl-R on the waveforms: the reload's line and the `is empty` line name ONE result by ONE name, `tranres` (the second named `tbrw_ase.raw`, which is how the last run is named)" \
            [list $had [rw_cur $key] [rw_said {wviewer: reloaded*}] [rw_said {wviewer: trace*is empty*}]] \
            [list 1 tran [list "wviewer: reloaded tranres (tran) (1 trace kept on an earlier run shows it again)"] \
                  [list "wviewer: trace 'db(vf(lp))' is empty: it was computed on the AC analysis and the viewer now shows the transient analysis of tranres; it draws again when the viewer shows the AC analysis"]]
        check "P2063-2 no line of that reload names the file inside the saved result" [rw_said *tbrw_ase.raw*] {}
        ## the cure of the line followed right after: the AC analysis in view again
        rw_select $key $::rw_raw ac lastrun
        rw_hush
        rw_key $key <Control-Key-r>
        check "P2063-2 THE CURE FOLLOWED (the viewer shows the AC analysis again: Results > Select of the last run's AC row, Ctrl-R): the dB row draws and no `is empty` line is said" \
            [list [rw_cur $key] [rw_said {wviewer: trace*is empty*}] [lmap d [pcall wviewer::undrawn $key] {lindex $d 2}]] {ac {} {}}
        # P2063-3
        rw_select $key $::rw_raw tran lastrun
        rw_hush
        rw_key $key <Control-Key-r>
        check "P2063-3 the last run's own transient selected, Ctrl-R: a results file that is not a saved result keeps its file name, in the reload's line and in the `is empty` line alike" \
            [list [rw_cur $key] [rw_said {wviewer: reloaded*}] [rw_said {wviewer: trace*is empty*}]] \
            [list tran [list "wviewer: reloaded tbrw_ase.raw (tran) (1 trace kept on an earlier run shows it again)"] \
                  [list "wviewer: trace 'db(vf(lp))' is empty: it was computed on the AC analysis and the viewer now shows the transient analysis of tbrw_ase.raw; it draws again when the viewer shows the AC analysis"]]
        ws_close $key
    }
} else {
    puts "skip: P2063-2 and P2063-3 need a display (the real viewer and a real Ctrl-R on its canvas)"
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
