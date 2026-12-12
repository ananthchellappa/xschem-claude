# test_noise_other_doors_2148.tcl -- issue 2148: THE OTHER DOORS OF A NOISE RUN.
#
# Issue 2147 gave noise its place in the plot of a finished run. This suite
# holds the doors beside it, across the states (noise alone, beside a DC sweep,
# beside the operating point, beside AC; a spectrum's row ticked or not):
#   B   the plot button and Ctrl-R draw what the run drew, and Results >
#       Select lists the last run as what the viewer shows of it
#   S   a saved result of a noise run, selected under a session that plots AC
#   N   a result noted `noise` that is the LAST RUN, not a saved one
#   DP  a Direct Plot of a NET where the viewer shows noise is told the true
#       cause and a cure that can be followed (it was refused in the
#       Calculator's words alone): over the run's own result the DC sweep
#       beside noise; over a selected result issue 2067's kept sentence and
#       `; then make the Direct Plot again`; each cure followed
#   DA  the same over the run's own result with noise ALONE (tick AC or a
#       transient beside noise and run); the cure followed
#   G   the word that nothing is plotted: a Direct Plot that only queues its
#       traces leaves it; the next run's start takes it off the session
#       window and leaves it on the Waveforms window's row
#   R   a reload on a bench with a DC sweep beside noise gives a refused row
#       the run's own cure (ase::ui::reload_refuse), with a control
#   U   a reload that reads noise where the sweep was drawn says which row
#       has no curve (ase::ui::reload_undrawn)
#   J   the join of the eleventh round: the keyboard after a noise run's plot
#       (issue 2121), a plot that is not made leaves the undo list and the
#       Value cells' mark alone (issues 2137, 2140)
#   JL  the pick of a saved noise result is a line of the session log, and
#       that line with the Ctrl-R after it replays (issue 2120)
#
# Fixtures: data/noise_stock_ngspice_2146.raw, data/dcnoise_stock_ngspice_2147.raw
# and the rows library's calc_fixture.raw (a transient, AC, an operating point).
#
# Arms: the doors are the real viewer's, so most groups need a display and
# print a `skip:` line without one; group B's first row runs on both.
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_noise_other_doors_2148
#   tests/headless/run_suites.sh test_noise_other_doors_2148
#   tests/headless/run_suites.sh --logdir test_noise_other_doors_2148

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
source [file join [file dirname [info script]] wave_sentences_lib.tcl]
set scratch [test_scratch noise_other_doors_2148]

set D [file join [file normalize [file dirname [info script]]] data]
set F_NOISE [file join $D noise_stock_ngspice_2146.raw]
set F_DCNZ  [file join $D dcnoise_stock_ngspice_2147.raw]
set NZ     {type noise enabled 1 out v(out) insrc V1 sweep dec points 10 start 1 stop 1e6}
set A_OFF  {{type op enabled 0} {type dc enabled 0} {type ac enabled 0 start 1 stop 1e6 points 5} {type tran enabled 0 stop 10m step 100u}}
set A_NZ   [concat $A_OFF [list $NZ]]
set A_NZOP [concat [lreplace $A_OFF 0 0 {type op enabled 1}] [list $NZ]]
set A_DCNZ [concat [lreplace $A_OFF 1 1 {type dc enabled 1}] [list $NZ]]
set A_DC   [lreplace $A_OFF 1 1 {type dc enabled 1}]
set A_AC   [lreplace $A_OFF 2 2 {type ac enabled 1 start 1 stop 1e6 points 5}]
set A_ACNZ [concat $A_AC [list $NZ]]
set R_ON  {name on expr onoise_spectrum plot 1 save 0}
set R_IN  {name inz expr inoise_spectrum plot 1 save 0}
set R_O   {name o expr v(out) plot 1 save 0}
set R_I   {name i expr v(in) plot 1 save 0}
set R_LP  {name lp expr lp plot 1 save 0}
set R_PH  {name phlp expr ph(lp) plot 1 save 0}
set WHY_NS "Nothing plotted: tick a spectrum row; see the Command window"
## issue 2148, the cures a Direct Plot is told over the run's own noise result
set OWN_DC "is not in a noise result, which holds noise spectra and no nets or currents: the DC sweep ticked beside noise is shown when no row that names a noise spectrum is ticked Plot (untick the Plot of those rows and run); then make the Direct Plot again"
set OWN_AC "is not in a noise result, which holds noise spectra and no nets or currents: tick AC or a transient beside noise and run (the run then shows that analysis); then make the Direct Plot again"
set SAY67 "is not in a noise result, which holds noise spectra and no nets or currents: the row needs a result of another analysis in view (select a result of another analysis in Results > Select… and press ~)"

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
proc np_view {key} { return [list [rw_legend $key] [rw_logs $key]] }
proc np_why {key} { if {$::GUI} { update ; return [pcall ase::ui::status_why_up $key] } ; return - }
## the word on the Waveforms window's own status row, read from the label on
## screen behind `Plot: <mode>` (- without a display)
proc np_vnote {key} {
    if {!$::GUI} { return - }
    update
    set top [wviewer::window_for $key]
    if {$top eq {} || ![winfo exists $top.wvstatus.l]} { return {(no status row)} }
    set t [$top.wvstatus.l cget -text]
    if {[regexp {^Plot: \S+\s*(.*)$} $t -> rest]} { return [string trim $rest] }
    return $t
}
## what Results > Select lists the session's own results file as (the analysis
## of its loaded row: ase::ui::rsel_rows, ase::ui::rsel_type_for)
proc np_listed {key} {
    set r [pcall ase::ui::rsel_rows $key]
    if {[catch {dict get $r loaded} l]} { return ? }
    return [pcall ase::ui::rsel_type_for $l $::rw_raw]
}
proc np_saved_row {key name} {
    foreach e [pcall ase::ui::rsel_saved_rows $key] { if {[wviewer::dget $e name {}] eq $name} { return $e } }
    return {}
}

# ---------------------------------------------------------------------------
# B -- the plot button and Ctrl-R draw what the run drew, across the states
# ---------------------------------------------------------------------------
set STATES [list \
    nz    $A_NZ   $F_NOISE [list $R_ON $R_IN]        noise \
    dcnz  $A_DCNZ $F_DCNZ  [list $R_O $R_I]          dc \
    dcnzs $A_DCNZ $F_DCNZ  [list $R_O $R_ON]         noise \
    opnzs $A_NZOP $F_NOISE [list $R_LP $R_ON]        noise \
    acnz  $A_ACNZ $::rw_fixture [list $R_LP $R_ON]   ac]
group T2148-B {
    set got {} ; set exp {}
    foreach {tag an f outs shows} $STATES {
        set key [np_open b_$tag $outs $an]
        np_file $key $f
        rw_finished $key
        set v0 [np_view $key]
        rw_plot $key
        set v1 [np_view $key]
        lappend got [list $tag [expr {$v0 eq $v1}] [lindex [pcall ase::ui::reload_source $key] 1]]
        lappend exp [list $tag 1 $shows]
        np_close $key
    }
    check "T2148-B THE PLOT BUTTON DRAWS WHAT THE RUN DREW AND CTRL-R IS TOLD THE SAME ANALYSIS, across the states: noise alone with its spectra, a DC sweep beside noise with nets and with a spectrum's row, the operating point beside noise with a spectrum's row, AC beside noise" \
        $got $exp
    if {$GUI} {
        set got {} ; set exp {}
        foreach {tag an f outs shows} $STATES {
            set key [np_open c_$tag $outs $an]
            np_file $key $f
            rw_finished $key
            set v0 [list [np_view $key] [rw_cur $key]]
            set l0 [np_listed $key]
            rw_plot $key
            set v1 [list [np_view $key] [rw_cur $key]]
            rw_hush
            rw_key $key <Control-Key-r>
            set v2 [list [np_view $key] [rw_cur $key]]
            lappend got [list $tag [expr {$v0 eq $v1}] [expr {$v1 eq $v2}] [rw_cur $key] $l0 [np_listed $key] [llength [rw_said "wviewer: reloaded tbrw_ase.raw ($shows)*"]]]
            lappend exp [list $tag 1 1 $shows $shows $shows 1]
            np_close $key
        }
        check "T2148-B (display) IN THE REAL VIEWER THE RUN, THE PLOT BUTTON AND CTRL-R SHOW THE SAME STRIPS AND THE SAME ANALYSIS in each state, Ctrl-R says `reloaded ... (<that analysis>)`, and Results > Select lists the last run as that analysis (ase::ui::rsel_rows)" \
            $got $exp
        ## the operating point beside noise with nets: every door leaves the viewer
        set key [np_open c_opnz [list $R_LP $R_ON] $A_NZOP]
        np_file $key $F_NOISE
        rw_finished $key
        rw_row_set $key on plot 0
        set v0 [list [np_view $key] [rw_cur $key]]
        rw_hush
        rw_finished $key
        set v1 [list [np_view $key] [rw_cur $key]]
        rw_plot $key
        set v2 [list [np_view $key] [rw_cur $key]]
        rw_key $key <Control-Key-r>
        set v3 [list [np_view $key] [rw_cur $key]]
        check "T2148-B (display) the operating point beside noise with no spectrum's row: the run, the plot button and Ctrl-R all leave the viewer as it was, and the last run stays listed as what the viewer shows of it" \
            [list [expr {$v0 eq $v1}] [expr {$v1 eq $v2}] [expr {$v2 eq $v3}] [np_listed $key] [llength [rw_said {ase: op results have no sweep*}]]] {1 1 1 noise 2}
        check "T2148-B no background error" $::rw_bg {}
        np_close $key
    } else { puts "skip: T2148-B (display) needs a display (Ctrl-R in the real viewer and the list of Results > Select)" }
}

if {$GUI} {
    # -----------------------------------------------------------------------
    # S -- a saved result of a noise run
    # -----------------------------------------------------------------------
    group T2148-S {
        set key [np_open s [list $R_ON $R_LP] $A_NZ]
        np_file $key $F_NOISE
        rw_finished $key
        set drawn [np_view $key]
        set saved [rw_save_as $key nzs]
        set row [np_saved_row $key nzs]
        rw_analyses $key $A_AC
        np_file $key $::rw_fixture
        rw_finished $key
        set sel [rw_select $key [wviewer::dget $row path {}] [wviewer::dget $row type {}] saved]
        rw_hush
        rw_plot $key
        set v1 [list [np_view $key] [rw_cur $key]]
        rw_hush
        rw_key $key <Control-Key-r>
        check "T2148-S A SAVED RESULT OF A NOISE RUN is listed as noise in Results > Select; selected under a session that plots AC, the plot button draws its spectrum on a logarithmic X and Ctrl-R reads it again as noise (`reloaded nzs (noise)`), with nothing said of one point" \
            [list [wviewer::dget $row kind -] [wviewer::dget $row type -] $sel [lindex $v1 1] [expr {{on} in [concat {*}[lindex $v1 0 0]]}] [lindex $v1 0 1] \
                  [expr {[list [np_view $key] [rw_cur $key]] eq $v1}] [llength [rw_said {wviewer: reloaded nzs (noise)*}]] [llength [rw_said {*holds one point*}]]] \
            {saved noise 1 noise 1 1 1 1 0}
        check "T2148-S no background error" $::rw_bg {}
        np_close $key
    }
    # -----------------------------------------------------------------------
    # N -- a result noted `noise` that is the LAST RUN
    # -----------------------------------------------------------------------
    group T2148-N {
        set key [np_open n [list $R_ON $R_O {name pho expr ph(out) plot 1 save 0}] $A_DCNZ]
        np_file $key $F_DCNZ
        rw_finished $key
        set l0 [np_listed $key]
        rw_row_set $key on plot 0
        set sel [rw_select $key $::rw_raw noise loaded]
        set src [lrange [pcall ase::ui::reload_source $key] 0 1]
        rw_hush
        rw_key $key <Control-Key-r>
        set rl [llength [rw_said {wviewer: reloaded tbrw_ase.raw (noise)*}]]
        rw_hush
        rw_plot $key
        check "T2148-N THE LAST RUN PICKED AS ITS (noise) ROW IN RESULTS > SELECT, the spectrum's row unticked since, a DC sweep beside noise ticked: Ctrl-R and the plot button read it as noted (noise), the phase row gets the Select cure and the net issue 2067's sentence, not the run's own line" \
            [list $l0 $sel $src $rl [rw_cur $key] \
                  [llength [rw_said {*cannot auto-plot 'pho'*shows noise; select a result that holds an AC analysis in Results > Select*}]] \
                  [llength [rw_said "*cannot auto-plot 'o'*'v(out)' $SAY67"]] [llength [rw_said {*the DC sweep ticked beside noise draws the row*}]]] \
            [list noise 1 [list $::rw_raw noise] 1 noise 1 1 0]
        check "T2148-N no background error" $::rw_bg {}
        np_close $key
    }
    # -----------------------------------------------------------------------
    # DP -- a Direct Plot of a net where the viewer shows noise
    # -----------------------------------------------------------------------
    group T2148-DP {
        ## a DC sweep alone first, saved: a result of another analysis
        set key [np_open dp [list $R_O [dict replace $R_ON plot 0]] $A_DC]
        np_file $key $F_DCNZ
        rw_finished $key
        set saved [rw_save_as $key dcs]
        ## noise beside the sweep and the spectrum's row ticked: the viewer
        ## shows noise; that result saved too (a saved NOISE result)
        rw_analyses $key $A_DCNZ
        rw_row_set $key on plot 1
        rw_finished $key
        set savedn [rw_save_as $key nzs]
        set v0 [list [np_view $key] [rw_cur $key]]
        rw_hush
        set dp1 [pcall ase::ui::dp_finish $key [list v(out)]]
        rw_ready $key ; update
        set s1 [rw_said {ase: cannot plot*}]
        rw_hush
        set dp2 [pcall ase::ui::dp_finish $key [list out v(in)]]
        rw_ready $key ; update
        set s2 [rw_said {ase: cannot plot*}]
        check "T2148-DP A DIRECT PLOT OF A NET OVER THE RUN'S OWN NOISE RESULT, A DC SWEEP TICKED BESIDE NOISE, IS TOLD THE TRUE CAUSE AND A CURE THAT CAN BE FOLLOWED, behind the Calculator's words (it said `unknown token` alone; the first cut told it to select a result Results > Select does not offer): answer 0, one line a signal, the viewer as it was" \
            [list $dp1 $s1 $dp2 $s2 [expr {[list [np_view $key] [rw_cur $key]] eq $v0}] [lindex $v0 1]] \
            [list 0 [list "ase: cannot plot 'v(out)': unknown token 'v(out)' (not an operator/function, number or raw variable); 'v(out)' $OWN_DC"] \
                  0 [list "ase: cannot plot 'out': unknown token 'out' (not an operator/function, number or raw variable); 'out' $OWN_DC" \
                          "ase: cannot plot 'v(in)': unknown token 'v(in)' (not an operator/function, number or raw variable); 'v(in)' $OWN_DC"] 1 noise]
        rw_hush
        set dp3 [pcall ase::ui::dp_finish $key [list onoise.m9.id]]
        rw_ready $key ; update
        check "T2148-DP a noise name the result does not hold keeps the Calculator's words alone at a Direct Plot (the sentence is for a net)" \
            [list $dp3 [llength [rw_said {ase: cannot plot 'onoise.m9.id'*}]] [llength [rw_said {*is not in a noise result*}]]] {0 1 0}
        rw_hush
        set dp4 [pcall ase::ui::dp_finish $key [list onoise_spectrum]]
        rw_ready $key ; update
        check "T2148-DP a Direct Plot of a spectrum draws there as before" [list $dp4 [llength [rw_said {ase: cannot plot*}]]] {1 0}
        ## THE CURE FOLLOWED, as the line says it: the Plot of the row that
        ## names a spectrum unticked, a run, the Direct Plot again
        rw_row_set $key on plot 0
        rw_finished $key
        rw_hush
        set dp5 [pcall ase::ui::dp_finish $key [list v(out)]]
        rw_ready $key ; update
        check "T2148-DP THE CURE FOLLOWED (the run's own result, a DC sweep beside noise): the Plot of the spectrum's row unticked, a run (the sweep is shown), the Direct Plot made again draws the net: answer 1, the viewer on the sweep, the net on a strip, no refusal" \
            [list $dp5 [rw_cur $key] [expr {{v(out)} in [concat {*}[rw_legend $key]]}] [llength [rw_said {ase: cannot plot*}]]] \
            {1 dc 1 0}
        ## THE WIDENED CONDITION (CONFIRM 8): the spectrum's row ticked again and
        ## a run (noise); the saved sweep selected: the Direct Plot reads it as noted
        rw_row_set $key on plot 1
        rw_finished $key
        set c6 [rw_cur $key]
        set row [np_saved_row $key dcs]
        set sel [rw_select $key [wviewer::dget $row path {}] [wviewer::dget $row type {}] saved]
        rw_hush
        set dp6 [pcall ase::ui::dp_finish $key [list v(out)]]
        rw_ready $key ; update
        check "T2148-DP A SELECTED RESULT NOTED AS ANOTHER ANALYSIS IS READ AS NOTED AT A DIRECT PLOT, also where its file holds spectra and the spectrum's row is ticked (a saved sweep whose file holds spectra too): answer 1, the viewer on the sweep (it was read as noise again and refused)" \
            [list $c6 [wviewer::dget $row type -] $sel $dp6 [rw_cur $key] [expr {{v(out)} in [concat {*}[rw_legend $key]]}] [llength [rw_said {ase: cannot plot*}]]] \
            {noise dc 1 1 dc 1 0}
        ## THE KEPT SENTENCE: a saved NOISE result selected under a session
        ## that plots AC; a Direct Plot of a net reads noise and is refused
        rw_analyses $key $A_AC
        set rown [np_saved_row $key nzs]
        set seln [rw_select $key [wviewer::dget $rown path {}] [wviewer::dget $rown type {}] saved]
        rw_hush
        set dp7 [pcall ase::ui::dp_finish $key [list v(in)]]
        rw_ready $key ; update
        set s7 [rw_said {ase: cannot plot*}]
        check "T2148-DP OVER A RESULT SELECTED IN RESULTS > SELECT THE KEPT SENTENCE OF ISSUE 2067 IS SAID WORD FOR WORD, and after it, at a Direct Plot only, `; then make the Direct Plot again`" \
            [list [wviewer::dget $rown type -] $seln $dp7 $s7] \
            [list noise 1 0 [list "ase: cannot plot 'v(in)': unknown token 'v(in)' (not an operator/function, number or raw variable); 'v(in)' $SAY67; then make the Direct Plot again"]]
        ## ITS CURE FOLLOWED AS TYPED: a result of another analysis selected
        ## in Results > Select, `~`, the Direct Plot again
        set sel2 [rw_select $key [wviewer::dget $row path {}] [wviewer::dget $row type {}] saved]
        rw_hush
        rw_plot $key
        rw_ready $key ; update
        set after_tilde [expr {{v(in)} in [concat {*}[rw_legend $key]]}]
        rw_hush
        set dp8 [pcall ase::ui::dp_finish $key [list v(in)]]
        rw_ready $key ; update
        check "T2148-DP THE KEPT CURE FOLLOWED AS TYPED: the saved sweep selected in Results > Select, ~ pressed (it draws the ticked rows, not the picked net), the Direct Plot made again draws the net: answer 1, the viewer on the sweep, no refusal" \
            [list $sel2 $after_tilde $dp8 [rw_cur $key] [expr {{v(in)} in [concat {*}[rw_legend $key]]}] [llength [rw_said {ase: cannot plot*}]]] \
            {1 0 1 dc 1 0}
        check "T2148-DP no background error" $::rw_bg {}
        np_close $key
    }
    # -----------------------------------------------------------------------
    # DA -- a Direct Plot of a net over the run's own result, noise ALONE
    # -----------------------------------------------------------------------
    group T2148-DA {
        set key [np_open da [list $R_ON $R_LP] $A_NZ]
        np_file $key $F_NOISE
        rw_finished $key
        set v0 [list [np_view $key] [rw_cur $key]]
        rw_hush
        set dp1 [pcall ase::ui::dp_finish $key [list lp]]
        rw_ready $key ; update
        set s1 [rw_said {ase: cannot plot*}]
        check "T2148-DA A DIRECT PLOT OF A NET OVER THE RUN'S OWN NOISE RESULT, NOISE ALONE, is told to tick AC or a transient beside noise and run, then to make the Direct Plot again: answer 0, the viewer as it was" \
            [list $dp1 $s1 [expr {[list [np_view $key] [rw_cur $key]] eq $v0}] [lindex $v0 1]] \
            [list 0 [list "ase: cannot plot 'lp': unknown token 'lp' (not an operator/function, number or raw variable); 'lp' $OWN_AC"] 1 noise]
        ## THE CURE FOLLOWED: AC ticked beside noise, a run, the Direct Plot again
        rw_analyses $key $A_ACNZ
        np_file $key $::rw_fixture
        rw_finished $key
        rw_hush
        set dp2 [pcall ase::ui::dp_finish $key [list lp]]
        rw_ready $key ; update
        check "T2148-DA THE CURE FOLLOWED (noise alone): AC ticked beside noise, a run (it shows AC), the Direct Plot made again draws the net: answer 1, the viewer on AC, no refusal" \
            [list $dp2 [rw_cur $key] [llength [rw_said {ase: cannot plot*}]]] {1 ac 0}
        check "T2148-DA no background error" $::rw_bg {}
        np_close $key
    }
    # -----------------------------------------------------------------------
    # G -- the word that nothing is plotted, at the doors part 2 left open
    # -----------------------------------------------------------------------
    group T2148-G {
        set key [np_open g [list $R_LP $R_ON] $A_NZ]
        np_file $key $F_NOISE
        rw_finished $key
        rw_row_set $key on plot 0
        rw_hush
        rw_finished $key
        set up [list [np_why $key] [np_vnote $key]]
        ## the next run starts (its status word), and fails: no plot is made
        pcall ase::ui::set_status $key running
        set run [list [np_why $key] [np_vnote $key]]
        set ::execute(exitcode,last) 1
        catch {ase::session_setattr $key stopped 0}
        pcall ase::ui::run_finished $key
        update
        ## (issue 2211 turned this row: the Waveforms window's row kept the
        ## word through the run that failed, until the next plot; the user's
        ## answer `both-at-start` takes both at the next run's start)
        check "T2148-G THE WORD AT THE NEXT RUN: up in both places after a run that plots nothing; the next run's start takes it off the session window AND off the Waveforms window's row (issue 2211), and it stays off both after that run failed" \
            [list $up $run [np_vnote $key]] [list [list $WHY_NS $WHY_NS] [list {} {}] {}]
        rw_hush
        rw_plot $key
        check "T2148-G ...and where the results file is still the one that plotted nothing (the failure here is one the suite makes: no simulator ran and nothing was written), the next press of the plot button puts it up in both places again; after a REAL failed run the press says `simulation failed` and puts nothing back" \
            [list [np_why $key] [np_vnote $key]] [list $WHY_NS $WHY_NS]
        ## a Direct Plot that only queues its traces (the results file is gone)
        file delete -force $::rw_raw
        rw_hush
        set dp [pcall ase::ui::dp_finish $key [list onoise_spectrum]]
        ## the row right after the edit, before any event is served (issue
        ## 2236's repair pass turned this row: a pointer that leaves the plot
        ## brings a word that is still owed back to the row, and on a test
        ## display the pointer rests where the windows change places)
        set row0 {}
        regexp {^Plot: \S+\s*(.*)$} [[wviewer::window_for $key].wvstatus.l cget -text] -> row0
        update
        event generate [rw_drw $key] <Leave>
        check "T2148-G A DIRECT PLOT THAT ONLY QUEUES ITS TRACES (no results file to read) drew nothing and leaves the word over the session's status bar; the Waveforms window's row drops it at the viewer's own edit (the queued trace), as with every edit there, and says it again when the pointer has left the plot: no plot was made since (issue 2236, its repair pass)" \
            [list [llength [rw_said {ase: no simulation results yet*}]] [np_why $key] [string trim $row0] [np_vnote $key]] [list 1 $WHY_NS {} $WHY_NS]
        check "T2148-G no background error" $::rw_bg {}
        np_close $key
    }
    # -----------------------------------------------------------------------
    # R -- a reload on a bench with a DC sweep beside noise
    # -----------------------------------------------------------------------
    group T2148-R {
        ## an AC run draws a phase row; then the ticks move to a DC sweep
        ## beside noise and the file is the sweep's: Ctrl-R reads the sweep
        set key [np_open r [list $R_LP $R_PH] $A_AC]
        np_file $key $::rw_fixture
        rw_finished $key
        set ac [np_view $key]
        rw_analyses $key $A_DCNZ
        np_file $key $F_DCNZ
        rw_hush
        rw_key $key <Control-Key-r>
        set own [rw_said {*phlp*}]
        ## control: the rule taken out (the registry's order: noise stands above the sweep)
        rename ::ase::plot_state_shown ::ase::plot_state_shown_2148
        proc ::ase::plot_state_shown {state raw} { return $state }
        np_file $key $::rw_fixture
        rw_analyses $key $A_AC
        rw_finished $key
        rw_analyses $key $A_DCNZ
        np_file $key $F_DCNZ
        rw_hush
        rw_key $key <Control-Key-r>
        set ctl [rw_said {*phlp*}]
        rename ::ase::plot_state_shown {}
        rename ::ase::plot_state_shown_2148 ::ase::plot_state_shown
        check "T2148-R A RELOAD ON A BENCH WITH A DC SWEEP BESIDE NOISE GIVES A REFUSED ROW THE RUN'S OWN CURE (ase::ui::reload_refuse asks the rule): the phase row drawn by an AC run is told to tick the AC analysis and run, as before noise had its place; with the rule taken out (control) it is told to select a result" \
            [list [llength $own] [string match {*tick the AC analysis*and run to plot the AC rows*} [lindex $own 0]] [string match {*Results > Select*} [lindex $own 0]] \
                  [llength $ctl] [string match {*Results > Select*} [lindex $ctl 0]]] \
            {1 1 0 1 1}
        check "T2148-R no background error" $::rw_bg {}
        np_close $key
    }
    # -----------------------------------------------------------------------
    # U -- a reload that reads noise where the sweep was drawn
    # -----------------------------------------------------------------------
    group T2148-U {
        ## the sweep is drawn (nets only); then the last run is picked as its
        ## (noise) row and Ctrl-R reads noise: the net's trace has no curve there
        set key [np_open u [list [dict replace $R_ON plot 0] $R_O] $A_DCNZ]
        np_file $key $F_DCNZ
        rw_finished $key
        set c0 [rw_cur $key]
        set sel [rw_select $key $::rw_raw noise loaded]
        rw_hush
        rw_key $key <Control-Key-r>
        set said [rw_said {ase: no curve for*}]
        check "T2148-U A RELOAD THAT READS NOISE WHERE THE SWEEP WAS DRAWN SAYS WHICH ROW HAS NO CURVE (ase::ui::reload_undrawn on a noise bench): the sweep drawn, the last run picked as noise, Ctrl-R says `reloaded ... (noise)` and one `no curve for` line that names the net's row" \
            [list $c0 $sel [llength [rw_said {wviewer: reloaded tbrw_ase.raw (noise)*}]] [rw_cur $key] [llength $said] \
                  [string match {ase: no curve for 'o' (v(out)): the result in view does not hold the row's signal*} [lindex $said 0]]] \
            {dc 1 1 noise 1 1}
        check "T2148-U no background error" $::rw_bg {}
        np_close $key
    }
    # -----------------------------------------------------------------------
    # J -- THE JOIN OF THE ELEVENTH ROUND (J_VIEW): the plot of a noise run
    # where it meets issue 2121 (the keyboard stays where it was when a
    # finished run's plot brings the Waveforms window forward), issues 2137 and
    # 2140 (the Value cells' mark and the undo step of a plot: a plot that is
    # not made leaves both alone) and issue 2120 (the pick of Results > Select
    # is a line of the session log, and the line makes the pick again)
    # -----------------------------------------------------------------------
    ## the first calls of the keyboard's watch (it calls itself again by a timer
    ## with a start time; the call of a plot has none), and the watch over
    set ::nj_kb {}
    trace add execution ::ase::ui::kbd_back enter {apply {{cmd op} { if {[lindex $cmd 2] eq {}} { lappend ::nj_kb [lrange $cmd 1 end] } }}}
    proc nj_watch_over {} {
        for {set i 0} {$i < 400} {incr i} {
            update
            if {![info exists ::ase::ui::kbdback] || !$::ase::ui::kbdback} { break }
            after 25
        }
        after 250
        update
    }
    ## the keyboard and the pointer put on widget w of a window in front, as a
    ## hand that works there has them. THE POINTER TOO: a sheet's canvas takes
    ## the keyboard whenever the pointer comes into it (callback.c, the
    ## product's own rule between its canvases), and a pointer left at rest over
    ## the schematic window meets that rule when the Waveforms window comes up
    proc nj_kbd_on {w} {
        catch {raise [winfo toplevel $w]}
        update
        catch {event generate $w <Motion> -warp 1 -x 30 -y 30}
        update
        focus -force $w
        for {set i 0} {$i < 200 && [focus -displayof $w] ne $w} {incr i} { update ; after 10 }
        update
        return [expr {[focus -displayof $w] eq $w}]
    }
    ## a window manager is there when it minimizes a window that asks for it
    proc nj_wm {} {
        catch {destroy .nj2148wm}
        toplevel .nj2148wm ; update
        for {set i 0} {$i < 150 && ![winfo ismapped .nj2148wm]} {incr i} { update ; after 20 }
        catch {wm iconify .nj2148wm} ; update
        for {set i 0} {$i < 100 && [wm state .nj2148wm] ne {iconic}} {incr i} { update ; after 20 }
        set r [expr {[wm state .nj2148wm] eq {iconic}}]
        catch {destroy .nj2148wm} ; update
        return $r
    }
    group T2148-J {
        set key [np_open j [list $R_ON $R_IN $R_LP] $A_NZ]
        np_file $key $F_NOISE
        set top [pcall ase::ui::window_for $key]
        set kw $top.body.outs.tv
        set on0 [nj_kbd_on $kw]
        set ::nj_kb {}
        rw_finished $key
        nj_watch_over
        set vtop [wviewer::window_for $key]
        set calls $::nj_kb
        set kb1 [focus -displayof $top]
        if {![nj_wm]} {
            puts "skip: T2148-J the keyboard after a noise run's plot: no window manager on this display (which window gets the keyboard when the Waveforms window comes up is a window manager's doing)"
        } else {
            check "T2148-J THE KEYBOARD AFTER A NOISE RUN'S PLOT (issue 2121 on the road of issue 2147): the keyboard on the Outputs table of the session window, the run ends and plots its spectra, the Waveforms window is made and comes forward: the plot asked the keyboard's watch ONCE, for that window, and when the watch is over the keyboard is on the Outputs table still" \
                [list $on0 [rw_cur $key] [expr {{on} in [concat {*}[rw_legend $key]]}] [llength $calls] [expr {[lindex $calls 0 0] eq $kw}] [expr {[lindex $calls 0 4] eq [list $vtop]}] [expr {$kb1 eq $kw}]] \
                {1 noise 1 1 1 1 1}
        }
        ## the plot that is NOT made: no spectrum's row ticked on a bench with noise alone
        rw_row_set $key on plot 0
        rw_row_set $key inz plot 0
        set v0 [list [np_view $key] [rw_cur $key]]
        set d0 [pcall wviewer::history_depth $key]
        set c0 [rw_cell $key lp]
        set on1 [nj_kbd_on $kw]
        set ::nj_kb {}
        rw_hush
        rw_finished $key
        nj_watch_over
        set run [list [llength [rw_said {ase: nothing is plotted and the Waveform Viewer is left as it is: the viewer would show the noise analysis*}]] [llength $::nj_kb] [expr {[focus -displayof $top] eq $kw}] \
                      [expr {[list [np_view $key] [rw_cur $key]] eq $v0}] [expr {[pcall wviewer::history_depth $key] eq $d0}] [pcall ase::ui::nowave_is $key]]
        rw_hush
        rw_plot $key
        check "T2148-J A PLOT THAT IS NOT MADE CHANGES NOTHING OF ITS NEIGHBOURS' (noise alone and no spectrum's row ticked; the Waveforms window up with the spectra of the run before): at the run's end the sentence is said, the keyboard's watch is NOT asked and the keyboard stays, the viewer is as it was, no undo step is taken and the Value cells' mark of a plot with no row (issue 2137) is not set; at the plot button the same: the sentence, the viewer as it was, no step (issue 2140), no mark, the net's cell as it was" \
            [list $on1 $run [llength [rw_said {ase: nothing is plotted and the Waveform Viewer is left as it is: the viewer would show the noise analysis*}]] \
                  [expr {[list [np_view $key] [rw_cur $key]] eq $v0}] [expr {[pcall wviewer::history_depth $key] eq $d0}] [pcall ase::ui::nowave_is $key] [expr {[rw_cell $key lp] eq $c0}]] \
            {1 {1 0 1 1 1 0} 1 1 1 0 1}
        ## the other plot that is not made: the ticked analysis has no place in
        ## the viewer (a transfer function alone), the spectra of before still up
        rw_analyses $key [concat $A_OFF {{type tf enabled 1 out v(out) insrc V1}}]
        np_file $key [file join $D tf_stock_ngspice_2147.raw]
        set on2 [nj_kbd_on $kw]
        set ::nj_kb {}
        rw_hush
        rw_finished $key
        nj_watch_over
        set run [list [llength [rw_said {ase: nothing is plotted and the Waveform Viewer is left as it is: the tf analysis has no waveform for it*}]] [llength $::nj_kb] [expr {[focus -displayof $top] eq $kw}] \
                      [expr {[list [np_view $key] [rw_cur $key]] eq $v0}] [expr {[pcall wviewer::history_depth $key] eq $d0}] [pcall ase::ui::nowave_is $key]]
        rw_hush
        rw_plot $key
        check "T2148-J ...and the same for a run whose ticked analysis has no place in the viewer (a transfer function alone): its sentence at the run's end and at the plot button, no watch, the keyboard where it was, the viewer as it was, no undo step, no mark" \
            [list $on2 $run [llength [rw_said {ase: nothing is plotted and the Waveform Viewer is left as it is: the tf analysis has no waveform for it*}]] \
                  [expr {[list [np_view $key] [rw_cur $key]] eq $v0}] [expr {[pcall wviewer::history_depth $key] eq $d0}] [pcall ase::ui::nowave_is $key]] \
            {1 {1 0 1 1 1 0} 1 1 1 0}
        check "T2148-J no background error" $::rw_bg {}
        np_close $key
    }
    group T2148-JL {
        ## the seam: what a pick writes into the session log
        set ::nj_logged {}
        rename ::ase::ui::log_action ::nj_log_action
        proc ::ase::ui::log_action {line} { lappend ::nj_logged $line ; ::nj_log_action $line }
        set key [np_open jl [list $R_ON $R_LP] $A_NZ]
        np_file $key $F_NOISE
        rw_finished $key
        set saved [rw_save_as $key nzs]
        set row [np_saved_row $key nzs]
        rw_analyses $key $A_AC
        np_file $key $::rw_fixture
        rw_finished $key
        set start [list [np_view $key] [rw_cur $key]]
        ## the session: Select of the saved noise result, Ctrl-R
        set ::nj_logged {}
        set sel [rw_select $key [wviewer::dget $row path {}] [wviewer::dget $row type {}] saved]
        set line [lsearch -inline -glob $::nj_logged {ase::ui::rsel_replay *}]
        rw_hush
        rw_key $key <Control-Key-r>
        set sess [list [np_view $key] [rw_cur $key] [pcall ase::ui::rsel_noted $key] [llength [rw_said {wviewer: reloaded nzs (noise)*}]]]
        ## the same start again (the last run selected, the run's own plot), then
        ## the two lines given again by the door of Tools > `Replay action log...`
        rw_select $key $::rw_raw ac lastrun
        rw_finished $key
        set again [list [np_view $key] [rw_cur $key]]
        set lf [file join $scratch replay_2148.log]
        set fh [open $lf w] ; puts $fh $line ; puts $fh [list wviewer::reload $key] ; close $fh
        rw_hush
        set r [pcall replay_action_log $lf]
        update
        file delete -force $lf
        check "T2148-JL A REPLAY OF A SESSION LOG THAT HOLDS A PICK OF A NOISE RESULT (issue 2120's line on the road of issue 2148): Results > Select of a saved noise result under a session that plots AC writes ONE line, which names the file, `noise` and `saved`; that line and the line of the Ctrl-R after it, given again on the viewer as it stood before them, end on the session's strips, on the noise result in view, with the same result noted for the next Ctrl-R and the same `reloaded nzs (noise)` said, and with no dialog" \
            [list $sel [lrange $line 0 1] [file tail [lindex $line 2]] [lrange $line 3 4] [lindex $sess 1] [expr {$again eq $start}] [string match ERR:* $r] \
                  [expr {[list [np_view $key] [rw_cur $key] [pcall ase::ui::rsel_noted $key] [llength [rw_said {wviewer: reloaded nzs (noise)*}]]] eq $sess}] \
                  [llength [rw_said {ase: the replay did not select*}]] [winfo exists $top.rsel]] \
            [list 1 [list ase::ui::rsel_replay $key] [file tail $::rw_raw] {noise saved} noise 1 0 1 0 0]
        check "T2148-JL no background error" $::rw_bg {}
        rename ::ase::ui::log_action {}
        rename ::nj_log_action ::ase::ui::log_action
        np_close $key
    }
} else {
    puts "skip: T2148-S, T2148-N, T2148-DP, T2148-DA, T2148-G, T2148-R, T2148-U, T2148-J, T2148-JL need a display (the real viewer: a saved and a noted result, a Direct Plot, the status row, a reload, the keyboard, a replay)"
}

rw_bgcheck
catch {xschem raw clear}
catch {test_scratch_drop $scratch}
puts "----"
puts "test_noise_other_doors_2148: $npass passed, $fail failed"
# `RESULT:` stays last: the regression publishes a case's last `RESULT:` line.
if {$fail == 0} { puts "OVERALL: ok ($npass checks)"
                  puts "RESULT: ALL PASS ($npass checks)" } else { puts "RESULT: $fail FAILED ($npass passed)" }
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
