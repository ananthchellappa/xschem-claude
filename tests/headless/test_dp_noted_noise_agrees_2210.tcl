# tests/headless/test_dp_noted_noise_agrees_2210.tcl -- issue 2210: a Direct
# Plot agrees with the plot button and Ctrl-R on a result noted `noise`, and a
# Direct Plot of nets that is refused over a noise result does not move the
# viewer first.
#
# The user's card
# (`the-doors-disagree-on-a-saved-result-noted-noise-and-a-refused-direct-plot-moves-the-viewer`,
# answered `build`): its first two things. The third (a click on a net's label
# in Results > Direct Plot) is looked into by hand and not built.
#
# Issue    doc/claude/issues/2210-*.md (issue 2148 has the doors' other states)
# Code     src/ase_window.tcl ase::ui::dp_finish, ase::ui::dp_noise_unread
# Fixture  tests/headless/ase_rows_lib.tcl, tests/headless/wave_sentences_lib.tcl,
#          tests/headless/data/dcnoise_stock_ngspice_2147.raw (a DC sweep and
#          the noise spectra in one file, as stock ngspice writes them)
#
# Bands (both arms)
#   W2210-A  the question a Direct Plot asks before its read
#            (ase::ui::dp_noise_unread) answers nothing wherever the plot goes
#            on as before: another analysis than noise, no signal, a digital
#            database beside the result, no viewer that shows data
# Bands (display arm only)
#   W2210-1  THE DOORS AGREE: the sweep shown, a saved result noted `noise`
#            selected whose file holds the sweep too: a Direct Plot of a net
#            is refused with the sentence the user kept in issue 2067 and the
#            viewer stays on the sweep (it drew the net from the sweep, with
#            no word); a Direct Plot of a spectrum reads the result as noise;
#            Ctrl-R and the plot button read noise; the refusal said with the
#            noise result in view is the same line, byte for byte
#   W2210-2  the same with the LAST RUN noted `noise`
#   W2210-3  A REFUSED DIRECT PLOT DOES NOT MOVE THE VIEWER: a saved sweep in
#            view and the last run read as noise: the line, the viewer as it
#            was (the strips, the analysis, no undo step); one signal that
#            draws beside a net: the read is made as before
#   W2210-4  what still reads first: a net that a result of another analysis
#            does not hold; a result noted as another analysis is read as
#            noted as before
#   W2210-5  the lines before the read are the lines after it, byte for byte:
#            the same press with the question taken out, over the run's own
#            result, a saved one and a file picked by path
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_dp_noted_noise_agrees_2210
#   tests/headless/run_suites.sh test_dp_noted_noise_agrees_2210
#   tests/headless/run_suites.sh --logdir test_dp_noted_noise_agrees_2210

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
source [file join [file dirname [info script]] wave_sentences_lib.tcl]
set scratch [test_scratch dp_noted_noise_agrees_2210]

set D [file join [file normalize [file dirname [info script]]] data]
set F_DCNZ  [file join $D dcnoise_stock_ngspice_2147.raw]
set NZ     {type noise enabled 1 out v(out) insrc V1 sweep dec points 10 start 1 stop 1e6}
set A_OFF  {{type op enabled 0} {type dc enabled 0} {type ac enabled 0 start 1 stop 1e6 points 5} {type tran enabled 0 stop 10m step 100u}}
set A_DC   [lreplace $A_OFF 1 1 {type dc enabled 1}]
set A_DCNZ [concat $A_DC [list $NZ]]
set R_ON  {name on expr onoise_spectrum plot 1 save 0}
set R_O   {name o expr v(out) plot 1 save 0}
set UNK   "(not an operator/function, number or raw variable)"
set SAY67 "is not in a noise result, which holds noise spectra and no nets or currents: the row needs a result of another analysis in view (select a result of another analysis in Results > Select… and press ~)"
set OWN_DC "is not in a noise result, which holds noise spectra and no nets or currents: the DC sweep ticked beside noise is shown when no row that names a noise spectrum is ticked Plot (untick the Plot of those rows and run); then make the Direct Plot again"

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
## what the viewer shows: the legend of each strip, each strip's X kind, the analysis
proc np_view {key} { return [list [rw_legend $key] [rw_logs $key] [rw_cur $key]] }
proc np_saved_row {key name} {
    foreach e [pcall ase::ui::rsel_saved_rows $key] { if {[wviewer::dget $e name {}] eq $name} { return $e } }
    return {}
}
## the undo steps the viewer holds
proc np_undo {key} {
    if {[catch {llength $::wviewer::undo_hist($key)} n]} { return 0 }
    return $n
}
## the two status places: the line over the session's status bar, and the
## word on the Waveforms window's status row behind `Plot: <mode>`
set SHORT36 "Selected result not read; see the Command window"
set WHY_NS  "Nothing plotted: tick a spectrum row; see the Command window"
proc np_both {key} {
    update
    set t {}
    catch {set t [[wviewer::window_for $key].wvstatus.l cget -text]}
    regexp {^Plot: \S+\s*(.*)$} $t -> t
    return [list [pcall ase::ui::status_why_up $key] [string trim $t]]
}
## a Direct Plot as the mode's end makes it
proc np_dp {key sigs} {
    set r [pcall ase::ui::dp_finish $key $sigs]
    if {$::GUI} { rw_ready $key ; update }
    return $r
}

# ---------------------------------------------------------------------------
# A -- the question asked before the read answers nothing outside its one case
# ---------------------------------------------------------------------------
group W2210-A {
    set key [rw_session a [list $R_O $R_ON] $A_DCNZ]
    np_file $key $F_DCNZ
    check "W2210-A the question a Direct Plot asks before its read is there (ase::ui::dp_noise_unread), and ase::ui::dp_finish asks it before wviewer::plot_keep and wviewer::attach_raw" \
        [list [expr {[info commands ::ase::ui::dp_noise_unread] ne {}}] \
              [expr {[string first {ase::ui::dp_noise_unread $key $pf $rf $sim_t $vcds $queue} [info body ::ase::ui::dp_finish]] > 0
                     && [string first {ase::ui::dp_noise_unread $key} [info body ::ase::ui::dp_finish]] < [string first {wviewer::plot_keep $key} [info body ::ase::ui::dp_finish]]
                     && [string first {ase::ui::dp_noise_unread $key} [info body ::ase::ui::dp_finish]] < [string first {wviewer::attach_raw $key} [info body ::ase::ui::dp_finish]]}]] {1 1}
    check "W2210-A it answers nothing wherever the plot goes on as before: a result read as another analysis than noise, no signal, a digital database beside the result, a file that holds no spectrum, no results file" \
        [list [pcall ase::ui::dp_noise_unread $key {} $::rw_raw dc {} {v(out)}] \
              [pcall ase::ui::dp_noise_unread $key {} $::rw_raw noise {} {}] \
              [pcall ase::ui::dp_noise_unread $key {} $::rw_raw noise {/x/y.vcd} {v(out)}] \
              [pcall ase::ui::dp_noise_unread $key {} $::rw_fixture noise {} {v(out)}] \
              [pcall ase::ui::dp_noise_unread $key {} {} noise {} {v(out)}]] {{} {} {} {} {}}
    if {!$GUI} {
        rw_hush
        set e [catch {ase::ui::dp_finish $key {v(out)}} m]
        check "W2210-A WITHOUT A DISPLAY (no viewer shows data): the question answers nothing and a Direct Plot raises nothing" \
            [list [pcall ase::ui::dp_noise_unread $key {} $::rw_raw noise {} {v(out)}] $e [expr {$e ? $m : {}}]] {{} 0 {}}
    }
    catch {ase::session_close $key}
}

if {$GUI} {
    # -----------------------------------------------------------------------
    # 1, 2 -- the doors agree on a result noted `noise`
    # -----------------------------------------------------------------------
    foreach {n who} {1 saved 2 lastrun} {
        group W2210-$n {
            set key [np_open g$n [list $R_O $R_ON] $A_DCNZ]
            np_file $key $F_DCNZ
            rw_finished $key
            set c0 [rw_cur $key]
            if {$who eq {saved}} { rw_save_as $key nzs }
            rw_row_set $key on plot 0
            if {$who eq {saved}} {
                ## a run that shows the sweep; then the saved noise result selected
                rw_finished $key
                set row [np_saved_row $key nzs]
                set sel [rw_select $key [wviewer::dget $row path {}] [wviewer::dget $row type {}] saved]
                set name nzs
            } else {
                ## the last run picked as its (noise) row, the spectrum's row unticked since
                set sel [rw_select $key $::rw_raw noise loaded]
                set name tbrw_ase.raw
            }
            set lines [list "ase: cannot plot 'v(out)': unknown token 'v(out)' $UNK; 'v(out)' $SAY67; then make the Direct Plot again" \
                            "ase: cannot plot 'in': unknown token 'in' $UNK; 'in' $SAY67; then make the Direct Plot again"]
            set shown [pcall ase::plot_shown_type [ase::session_state $key] $::rw_raw]
            set v1 [np_view $key]
            set u1 [np_undo $key]
            rw_hush
            set dp1 [np_dp $key [list v(out) in]]
            set s1 [rw_said {ase: cannot plot*}]
            set label [expr {$who eq {saved} ? {A SAVED RESULT NOTED noise SELECTED WHOSE FILE HOLDS THE SWEEP TOO} : {THE LAST RUN NOTED noise}}]
            check "W2210-$n THE DOORS AGREE, THE SESSION SHOWS THE SWEEP AND $label: a Direct Plot of nets reads the result as noted, as the plot button and Ctrl-R do, and is refused with the sentence the user kept in issue 2067 and `; then make the Direct Plot again` (it read the sweep and drew the net from it, with no word); the viewer stays as it was, strips and analysis, and no undo step is taken" \
                [list $c0 $sel $shown $dp1 $s1 [expr {[np_view $key] eq $v1}] [expr {[np_undo $key] == $u1}]] \
                [list noise 1 dc 0 $lines 1 1]
            ## Ctrl-R and the plot button read noise
            rw_hush
            rw_key $key <Control-Key-r>
            set cr [list [rw_cur $key] [llength [rw_said "wviewer: reloaded $name (noise)*"]]]
            rw_plot $key
            check "W2210-$n ...CTRL-R AND THE PLOT BUTTON READ NOISE (`reloaded $name (noise)`)" [list $cr [rw_cur $key]] {{noise 1} noise}
            ## ANOTHER RESULT IN VIEW (the last run's sweep, read by the viewer):
            ## the refusal comes before the read, the same line, byte for byte
            pcall wviewer::attach_raw $key $::rw_raw dc {}
            rw_ready $key ; update
            set v2 [np_view $key]
            set u2 [np_undo $key]
            rw_hush
            set dp2 [np_dp $key [list v(out) in]]
            check "W2210-$n ...WITH ANOTHER RESULT IN VIEW (the last run's sweep) the Direct Plot of the same nets is refused BEFORE ITS READ: the same lines, byte for byte, nothing else said, and the viewer stays on the sweep, strips and analysis, with no undo step" \
                [list [lindex $v2 2] $dp2 [expr {$::rw_said eq $s1}] [expr {[np_view $key] eq $v2}] [expr {[np_undo $key] == $u2}]] {dc 0 1 1 1}
            ## a spectrum draws: the result is read as noise from the sweep too
            rw_hush
            set dp3 [np_dp $key [list onoise_spectrum]]
            check "W2210-$n ...and a Direct Plot of a SPECTRUM in that state reads the result as noise and draws it (read as the sweep it was refused: the sweep holds no spectrum)" \
                [list $dp3 [rw_cur $key] [llength [rw_said {ase: cannot plot*}]]] {1 noise 0}
            check "W2210-$n no background error" $::rw_bg {}
            np_close $key
        }
    }
    # -----------------------------------------------------------------------
    # 3 -- a refused Direct Plot does not move the viewer
    # -----------------------------------------------------------------------
    group W2210-3 {
        ## a DC sweep alone, saved; then noise beside it and the spectrum's
        ## row ticked: the last run shows noise
        set key [np_open g3 [list $R_O [dict replace $R_ON plot 0]] $A_DC]
        np_file $key $F_DCNZ
        rw_finished $key
        rw_save_as $key dcs
        rw_analyses $key $A_DCNZ
        rw_row_set $key on plot 1
        rw_finished $key
        ## the saved sweep selected and brought in view with ~
        set row [np_saved_row $key dcs]
        rw_select $key [wviewer::dget $row path {}] [wviewer::dget $row type {}] saved
        rw_plot $key
        set c1 [rw_cur $key]
        ## the last run selected again (noted `op`: its analysis is the session's)
        set sel [rw_select $key $::rw_raw op lastrun]
        set v1 [np_view $key]
        set u1 [np_undo $key]
        rw_hush
        set dp1 [np_dp $key [list v(out) v(in)]]
        set s1 [rw_said {ase: cannot plot*}]
        set said1 [llength $::rw_said]
        check "W2210-3 A REFUSED DIRECT PLOT DOES NOT MOVE THE VIEWER FIRST: a saved sweep in view, the last run selected again and read as noise: a Direct Plot of two nets answers 0 with one line a signal and nothing else said; the viewer shows the saved sweep's trace as before, strips and data, and no undo step is taken (it read the last run's noise first: the sweep's traces lost their curves, then the line came)" \
            [list $c1 $sel $dp1 $s1 [expr {$said1 == [llength $s1]}] [expr {[np_view $key] eq $v1}] [lindex $v1 0] [expr {[np_undo $key] == $u1}]] \
            [list dc 1 0 [list "ase: cannot plot 'v(out)': unknown token 'v(out)' $UNK; 'v(out)' $OWN_DC" "ase: cannot plot 'v(in)': unknown token 'v(in)' $UNK; 'v(in)' $OWN_DC"] 1 1 o 1]
        ## one signal that draws beside a net: the read is made, as before
        rw_hush
        set dp2 [np_dp $key [list v(out) onoise_spectrum]]
        set s2 [rw_said {ase: cannot plot*}]
        check "W2210-3 ...ONE SIGNAL THAT DRAWS BESIDE A NET: the read is made as before: the spectrum lands (answer 1, the viewer on the noise result) and the net is refused with the line it was told before the read" \
            [list $dp2 [rw_cur $key] $s2 [expr {{onoise_spectrum} in [concat {*}[rw_legend $key]]}]] [list 1 noise [list [lindex $s1 0]] 1]
        ## a net picked twice: one line, as the viewer's own refusal gives
        rw_hush
        set dp3 [np_dp $key [list v(out) v(out)]]
        check "W2210-3 a net picked twice is one line, as it is after a read" [list $dp3 [rw_said {ase: cannot plot*}]] [list 0 [list [lindex $s1 0]]]
        ## repair pass, ruling 4: a short form an earlier door left in the two
        ## status places goes at a Direct Plot refused before the read
        ## (issue 2276 turned this row: the Direct Plot's own short form takes
        ## its place in both; before it both places were left clear. The
        ## earlier door's form is put up as the product's doors do, the one
        ## before taken down first)
        pcall ase::ui::plot_why $key
        pcall ase::ui::plot_why $key {Nothing plotted: tick a spectrum row}
        set b0 [np_both $key]
        rw_hush
        set dp4 [np_dp $key [list v(out)]]
        set dps "[pcall ase::ui::dp_refused_short_words]; see the Command window"
        check "W2210-3 A SHORT FORM AN EARLIER DOOR LEFT (`Nothing plotted: ...` over the session's status bar and on the Waveforms window's row) GOES AT A DIRECT PLOT REFUSED BEFORE THE READ: the refusal is said and the Direct Plot's own short form stands in both places (issue 2276; the earlier one stood on in both and read as the answer to the press)" \
            [list $b0 $dp4 [llength [rw_said {ase: cannot plot 'v(out)'*}]] [np_both $key]] [list [list $WHY_NS $WHY_NS] 0 1 [list $dps $dps]]
        check "W2210-3 no background error" $::rw_bg {}
        np_close $key
    }
    # -----------------------------------------------------------------------
    # 4 -- what is not changed
    # -----------------------------------------------------------------------
    group W2210-4 {
        ## a result noted as another analysis is read as noted, as before
        set key [np_open g4 [list $R_O [dict replace $R_ON plot 0]] $A_DC]
        np_file $key $F_DCNZ
        rw_finished $key
        rw_save_as $key dcs
        rw_analyses $key $A_DCNZ
        rw_row_set $key on plot 1
        rw_finished $key
        set c0 [rw_cur $key]
        set row [np_saved_row $key dcs]
        rw_select $key [wviewer::dget $row path {}] [wviewer::dget $row type {}] saved
        rw_hush
        set dp1 [np_dp $key [list v(out)]]
        check "W2210-4 A RESULT NOTED AS ANOTHER ANALYSIS IS READ AS NOTED, as before (the saved sweep selected while the viewer shows the last run's noise): the net is drawn from the sweep, nothing refused" \
            [list $c0 $dp1 [rw_cur $key] [llength [rw_said {ase: cannot plot*}]]] {noise 1 dc 0}
        ## a net the sweep does not hold: refused after the read, as before
        ## (the question is asked of a noise result alone)
        rw_hush
        set dp2 [np_dp $key [list v(nosuchnet)]]
        check "W2210-4 a net that a result of ANOTHER analysis does not hold is refused by the viewer after its read, as before, in the words it had (the question before the read is asked of a noise result alone)" \
            [list $dp2 [llength [rw_said {ase: cannot plot 'v(nosuchnet)': unknown token*}]] [llength [rw_said {*is not in a noise result*}]]] {0 1 0}
        check "W2210-4 no background error" $::rw_bg {}
        np_close $key
    }
    # -----------------------------------------------------------------------
    # 5 -- the lines before the read are the lines after it
    # -----------------------------------------------------------------------
    ## the same press with the question before the read taken out: what the
    ## viewer's own refusal says after its read -> {answer lines}
    proc np_after_read {key sigs} {
        rename ::ase::ui::dp_noise_unread ::np_unread_real
        proc ::ase::ui::dp_noise_unread {args} { return {} }
        rw_hush
        set r [np_dp $key $sigs]
        set s [rw_said {ase: cannot plot*}]
        rename ::ase::ui::dp_noise_unread {}
        rename ::np_unread_real ::ase::ui::dp_noise_unread
        return [list $r $s]
    }
    group W2210-5 {
        set got {} ; set exp {}
        foreach state {own saved path} {
            set key [np_open g5$state [list $R_O $R_ON] $A_DCNZ]
            np_file $key $F_DCNZ
            rw_finished $key
            switch -- $state {
                saved {
                    rw_save_as $key nzs
                    set row [np_saved_row $key nzs]
                    rw_select $key [wviewer::dget $row path {}] [wviewer::dget $row type {}] saved
                }
                path {
                    set pf [file join $scratch picked.raw]
                    file copy -force $F_DCNZ $pf
                    rw_select $key $pf noise path
                }
            }
            rw_hush
            set dp1 [np_dp $key [list v(out) in]]
            set s1 [rw_said {ase: cannot plot*}]
            set n1 [llength $::rw_said]
            lassign [np_after_read $key [list v(out) in]] dp2 s2
            lappend got [list $state $dp1 [llength $s1] $n1 $dp2 [expr {$s1 eq $s2}] \
                              [expr {$state ne {path} || [string match {*picked.raw, the file picked in Results > Select*} [lindex $s1 0]]}]]
            lappend exp [list $state 0 2 2 0 1 1]
            np_close $key
        }
        check "W2210-5 THE LINES BEFORE THE READ ARE THE LINES AFTER IT, byte for byte, over the run's own noise result, over a saved one selected and over a file picked by path (which names the picked file): the same press with the question taken out reads first and says the same refusals" \
            $got $exp
        check "W2210-5 no background error" $::rw_bg {}
    }
    # -----------------------------------------------------------------------
    # 6 -- the selected result out of reach: the read is made, as before
    # -----------------------------------------------------------------------
    group W2210-6 {
        ## a sweep saved; noise beside it and the spectrum's row ticked: the
        ## last run shows noise; the saved sweep selected and read
        set key [np_open g6 [list $R_O [dict replace $R_ON plot 0]] $A_DC]
        np_file $key $F_DCNZ
        rw_finished $key
        rw_save_as $key dcs
        rw_analyses $key $A_DCNZ
        rw_row_set $key on plot 1
        rw_finished $key
        set row [np_saved_row $key dcs]
        set sf [wviewer::dget $row path {}]
        rw_select $key $sf [wviewer::dget $row type {}] saved
        rw_plot $key
        set t0 [string match {*dcs*} [wm title [ase::ui::window_for $key]]]
        ## the saved result's folder moved away, then a Direct Plot of a net
        set dir [file dirname $sf]
        set away [file join $scratch g6_away]
        file rename $dir $away
        rw_hush
        set dp1 [np_dp $key [list v(out)]]
        check "W2210-6 THE SELECTED RESULT OUT OF REACH, THE LAST RUN A NOISE RUN, A DIRECT PLOT OF A NET: the question before the read is not asked: the last run is read in the selection's place and the sentence of issue 2188 says so, the mark stands and the title drops the result's name; then the net is refused (it was refused before the read: no line about the selection, no mark, the title still naming a result that was not read)" \
            [list $t0 $dp1 [llength [rw_said {wviewer: the selected result 'dcs' is gone*the last run was read instead*}]] [llength [rw_said {ase: cannot plot 'v(out)'*}]] [pcall ase::ui::viewaway_is $key] [string match {*dcs*} [wm title [ase::ui::window_for $key]]]] \
            {1 0 1 1 1 0}
        check "W2210-6 ...and the short form of issue 2236 is in both status places, as at the plot button and Ctrl-R" [np_both $key] [list $SHORT36 $SHORT36]
        file rename $away $dir
        check "W2210-6 no background error" $::rw_bg {}
        np_close $key
    }
} else {
    puts "skip: W2210-1, W2210-2, W2210-3, W2210-4, W2210-5, W2210-6 need a display (the real viewer: a saved and a noted result, a Direct Plot, Ctrl-R)"
}

rw_bgcheck
catch {xschem raw clear}
catch {test_scratch_drop $scratch}
puts "----"
puts "test_dp_noted_noise_agrees_2210: $npass passed, $fail failed"
# `RESULT:` stays last: the regression publishes a case's last `RESULT:` line.
if {$fail == 0} { puts "OVERALL: ok ($npass checks)"
                  puts "RESULT: ALL PASS ($npass checks)" } else { puts "RESULT: $fail FAILED ($npass passed)" }
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
