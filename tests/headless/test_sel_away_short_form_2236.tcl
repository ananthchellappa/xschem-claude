# tests/headless/test_sel_away_short_form_2236.tcl -- issue 2236: the line
# about a selected result out of reach also stands as a short form where the
# designer looks: over the ASE-L window's status bar and on the Waveforms
# window's status row, at every door that says the line.
#
# The user's card
# (`a-short-form-where-you-look-the-line-about-a-result-out-of-reach-is-in-the-command-window-alone`,
# answered `build`): "A short form over the session's status bar and on the
# Waveforms window's status row (`… see the Command window`). At these doors
# and at Ctrl-R alike."
#
# Issue    doc/claude/issues/2236-*.md (issues 2139 and 2188 have the line)
# Code     src/ase_window.tcl ase::ui::viewaway_note, ase::ui::viewaway_short,
#          ase::ui::viewaway_short_row, ase::ui::viewaway_short_is,
#          ase::ui::viewaway_short_words, ase::ui::dp_finish
# Fixture  tests/headless/ase_rows_lib.tcl, tests/headless/wave_sentences_lib.tcl
#
# Bands (both arms)
#   W2236-A  the short form's record follows the mark: up with the line, down
#            when the mark goes, down at the next run's start; the words
# Bands (display arm only)
#   W2236-1..5  each door (the plot button, a Direct Plot, Alt-Shift-P, a Plot
#            Difference, Ctrl-R): the folder moved away, the door: the line in
#            the Command window AND the short form in both places; the folder
#            put back, the door again: both gone, the result named again
#   W2236-6  when it goes: at the next run's start, both; at a change of the
#            selection, both; the newer short form takes the other's place;
#            another reason over the status bar is not written over
#   W2236-7  a folder without rights: the same short form, and the cure of
#            its line followed takes it down
#   W2236-8  the Waveforms window at the width it opens with on a 1366 pixel
#            screen: the word is on the row whole
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_sel_away_short_form_2236
#   tests/headless/run_suites.sh test_sel_away_short_form_2236
#   tests/headless/run_suites.sh --logdir test_sel_away_short_form_2236

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
source [file join [file dirname [info script]] wave_sentences_lib.tcl]
set scratch [test_scratch sel_away_short_form_2236]

set R_LP   {name lp expr lp plot 1 save 0}
set SHORT  "Selected result not read; see the Command window"
set WHY_NS "Nothing plotted: tick a spectrum row; see the Command window"

## the session's selection as the session records it: {} for the last run
proc pg_sel {key} { return [lindex [ase::result_sel_get $key] 1] }
## a saved result `name` of the session, selected: the saved copy's results file
proc pg_saved {key name} {
    set f [rw_save_as $key $name]
    rw_select $key $f tran saved
    return $f
}
proc pg_lock {dir} { file attributes $dir -permissions 0000 }
proc pg_unlock {dir} { catch {file attributes $dir -permissions 0755} }
proc pg_can_lock {} {
    set d [file join $::scratch locktry]
    file mkdir $d
    pg_lock $d
    set r [expr {![file readable $d]}]
    pg_unlock $d
    file delete -force $d
    return $r
}
set ::LOCKS [pg_can_lock]
## the short form on record for the session ({} for none)
proc pg_rec {key} {
    if {![info exists ::ase::ui::plotwhy($key)]} { return {} }
    return $::ase::ui::plotwhy($key)
}

group W2236-A {
    set key [rw_session a1 [list $R_LP] $::RW_TR]
    check "W2236-A the words of the short form (ase::ui::viewaway_short_words), as the one way a short form goes up ends them" \
        "[pcall ase::ui::viewaway_short_words]; see the Command window" $SHORT
    set f [pg_saved $key tranres]
    set dir [file dirname $f]
    file rename $dir [file join $::scratch a1_away]
    set gone [pcall ase::ui::reload_sel_gone $key]
    rw_hush
    set r0 [pcall ase::ui::sel_away_say $key $gone {} tran]
    set rec0 [pg_rec $key]
    set r1 [pcall ase::ui::sel_away_say $key $gone $::rw_raw tran]
    check "W2236-A THE SHORT FORM COMES WITH THE LINE: nothing read, nothing said and no short form; the last run read in the selection's place: the line is said and the short form is on record for the two status places (the line stood in the Command window alone)" \
        [list $r0 $rec0 $r1 [llength [rw_said {wviewer: the selected result 'tranres' is gone*}]] [pg_rec $key] [pcall ase::ui::viewaway_short_is $key]] \
        [list 0 {} 1 1 $SHORT 1]
    pcall ase::ui::viewaway_note $key 0
    check "W2236-A ...AND GOES WITH THE MARK (the selection read again, or changed)" \
        [list [pg_rec $key] [pcall ase::ui::viewaway_short_is $key] [pcall ase::ui::viewaway_is $key]] {{} 0 0}
    ## the short form of a plot that is not made is not taken down by the mark's going
    pcall ase::ui::sel_away_say $key $gone $::rw_raw tran
    pcall ase::ui::plot_why $key {Nothing plotted: tick a spectrum row}
    pcall ase::ui::viewaway_note $key 0
    check "W2236-A the mark's going takes down its own short form only: one of a plot that is not made, put up since, stays" [pg_rec $key] $WHY_NS
    pcall ase::ui::plot_why $key
    if {!$GUI} {
        rw_hush
        set e1 [catch {ase::ui::plot_outputs $key} m1]
        set e2 [catch {ase::ui::dp_finish $key {v(lp)}} m2]
        check "W2236-A WITHOUT A DISPLAY (no viewer reads anything): the plot button and a Direct Plot raise nothing, say no line and put up no short form" \
            [list $e1 $e2 [rw_said {wviewer: the *selected result*}] [pg_rec $key]] {0 0 {} {}}
    }
    ## a run's start, as ase::ui::run_started makes it: the selection is put
    ## back on the last run, then the status becomes Running
    pcall ase::ui::sel_away_say $key $gone $::rw_raw tran
    set up [pg_rec $key]
    pcall ase::result_view_reset $key
    pcall ase::ui::set_status $key running
    check "W2236-A ...AND AT THE NEXT RUN'S START (which puts the selection back on the last run first), as the short form of a plot that is not made does (issue 2211)" \
        [list $up [pg_rec $key] [pcall ase::ui::viewaway_is $key]] [list $SHORT {} 0]
    file rename [file join $::scratch a1_away] $dir
    catch {ase::session_close $key}
}

if {$GUI} {
    ## the line over the session's status bar
    proc pg_why {key} { update ; return [pcall ase::ui::status_why_up $key] }
    ## the word on the Waveforms window's own status row, behind `Plot: <mode>`
    proc pg_vnote {key} {
        update
        set top [wviewer::window_for $key]
        if {$top eq {} || ![winfo exists $top.wvstatus.l]} { return {(no status row)} }
        set t [$top.wvstatus.l cget -text]
        if {[regexp {^Plot: \S+\s*(.*)$} $t -> rest]} { return [string trim $rest] }
        return $t
    }
    proc pg_both {key} { return [list [pg_why $key] [pg_vnote $key]] }
    ## the pointer moved onto the plot (the row's whole text then), and off it
    proc pg_on {key} {
        set d [rw_drw $key]
        set x [expr {[winfo width $d] / 2}]
        set y [expr {[winfo height $d] / 2}]
        event generate $d <Motion> -x $x -y $y -state 0
        update
        event generate $d <Motion> -x [expr {$x + 12}] -y [expr {$y - 3}] -state 0
        update
        return [[wviewer::window_for $key].wvstatus.l cget -text]
    }
    proc pg_off {key} { event generate [rw_drw $key] <Leave> ; update ; return [pg_vnote $key] }
    ## the title bar and the status bar: does each name `tranres`
    proc pg_bars {key} {
        update
        set top [ase::ui::window_for $key]
        set st ?
        catch {set st [$top.status.state cget -text]}
        return [list [string match {*tranres*} [wm title $top]] [string match {*tranres*} $st]]
    }
    ## a transient plotted, saved as `tranres`, the saved result selected and reloaded
    proc pg_fixture {sub} {
        set key [rw_session $sub [list $::R_LP] $::RW_TR]
        rw_window $key
        rw_finished $key
        set f [pg_saved $key tranres]
        rw_key $key <Control-Key-r>
        return [list $key $f]
    }
    ## the doors, each as the user's press reaches it
    proc pg_door {key door} {
        switch -- $door {
            plot   { rw_plot $key }
            direct { pcall ase::ui::dp_finish $key {v(div)} ; update }
            diff   { pcall ase::ui::pd_finish $key tran v(lp) v(div) ; update }
            altp   { rw_key $key <Alt-Shift-Key-P> }
            ctrlr  { rw_key $key <Control-Key-r> }
        }
    }
    set ::pg_names {plot {THE PLOT BUTTON} direct {A DIRECT PLOT} altp {ALT-SHIFT-P} diff {A PLOT DIFFERENCE} ctrlr CTRL-R}
    set n 0
    foreach door {plot direct altp diff ctrlr} {
        incr n
        group W2236-$n {
            lassign [pg_fixture g$n] key f
            set dir [file dirname $f]
            set away [file join $::scratch g${n}_away]
            set b0 [pg_both $key]
            file rename $dir $away
            rw_hush
            pg_door $key $door
            check "W2236-$n THE SAVED RESULT'S FOLDER MOVED AWAY, [dict get $::pg_names $door]: the line is said in the Command window, and THE SHORT FORM STANDS WHERE THE DESIGNER LOOKS: over the ASE-L window's status bar and on the Waveforms window's status row (neither said anything: the title and the status bar lost the result's name and nothing in view said why)" \
                [list $b0 [llength [rw_said {wviewer: the selected result 'tranres' is gone*}]] [pg_both $key] [pg_bars $key]] \
                [list {{} {}} 1 [list $SHORT $SHORT] {0 0}]
            ## the folder put back: the door reads the saved result again
            file rename $away $dir
            rw_hush
            pg_door $key $door
            check "W2236-$n ...THE FOLDER PUT BACK, the door again: the saved result is read, the short form goes from both places and both bars name the result again" \
                [list [rw_said {wviewer: the *selected result*}] [pg_both $key] [pg_bars $key]] {{} {{} {}} {1 1}}
            check "W2236-$n no background error" $::rw_bg {}
            ws_close $key
        }
    }
    group W2236-6 {
        lassign [pg_fixture g6] key f
        set dir [file dirname $f]
        set away [file join $::scratch g6_away]
        file rename $dir $away
        pg_door $key ctrlr
        set up [pg_both $key]
        ## repair pass, ruling 2: the status becomes Running and the selection
        ## stays where it is (a Re-run Point's start; a sentence lifted while a
        ## run is under way)
        pcall ase::ui::set_status $key running
        set run1 [pg_both $key]
        set m1 [pcall ase::ui::viewaway_is $key]
        pcall ase::ui::set_status $key ok
        check "W2236-6 THE STATUS BECOMES Running WHILE THE SELECTED RESULT IS STILL NOT READ (a Re-run Point's start leaves the selection where it is): the short form stands in both places and the mark stands (it went from both, and nothing it says had changed); at the status word after it the session's line goes as every such line does and the Waveforms window's row keeps it" \
            [list $up $run1 $m1 [pg_both $key]] [list [list $SHORT $SHORT] [list $SHORT $SHORT] 1 [list {} $SHORT]]
        ## the last pass, ruling 1: a notice owed for the run has the line
        ## (ase::ui::nocards_show asks ase::ui::runstale_why among its causes;
        ## a stand-in gives the cause)
        set NOTE {this run went ahead without the unsaved edits of a block (a stand-in)}
        rename ::ase::ui::runstale_why ::pg_runstale_real
        proc ::ase::ui::runstale_why {key} { return $::pg_note }
        set ::pg_note $NOTE
        pcall ase::ui::set_status $key running
        set n6 [pg_both $key]
        set ::pg_note {}
        pcall ase::ui::set_status $key running
        set n7 [pg_both $key]
        rename ::ase::ui::runstale_why {}
        rename ::pg_runstale_real ::ase::ui::runstale_why
        pcall ase::ui::set_status $key ok
        check "W2236-6 ...A NOTICE OWED FOR THE RUN HAS THE LINE: the status becomes Running, the selected result still not read and a notice owed: the line over the status bar holds the notice and not the short form, and the Waveforms window's row says the short form (the short form took the line and the notice was not shown while the point ran); with no notice owed the short form is in both places" \
            [list [string match "*$NOTE*" [lindex $n6 0]] [expr {[string first $SHORT [lindex $n6 0]] < 0}] [lindex $n6 1] $n7] [list 1 1 $SHORT [list $SHORT $SHORT]]
        check "W2236-6 ...AND AFTER A Re-run Point HAS RUN the short form is over the status bar again (ase::ui::campres_rerun asks the mark right after its status word; read in its body: no row here drives a campaign)" \
            [ws_body ::ase::ui::campres_rerun "catch {ase::ui::set_status \$key \[expr {\$bad ? {fail} : {ok}}\]}\n    ## issue 2236, the last pass: a Re-run Point reads nothing and leaves the\n    ## selection where it is, so where the selected result is STILL not read\n    ## the short form is over the status bar again after the status word\n    ## took it, as the Waveforms window's row goes on saying it\n    catch {if {\[ase::ui::viewaway_is \$key\]} { ase::ui::viewaway_short \$key 1 }}"] 1
        ## a run's start: the selection is put back on the last run first
        ## (ase::ui::run_started), then the status becomes Running
        pg_door $key ctrlr
        set up1 [pg_both $key]
        pcall ase::result_view_reset $key
        pcall ase::ui::set_status $key running
        check "W2236-6 A RUN'S START TAKES BOTH (the one rule of issue 2211: the selection is the last run again, and the run's result is read)" \
            [list $up1 [pg_both $key] [pcall ase::ui::viewaway_is $key]] [list [list $SHORT $SHORT] {{} {}} 0]
        pcall ase::ui::set_status $key ok
        ## a change of the selection: the folder back, the saved result
        ## selected and read again, the folder away once more, Ctrl-R; then
        ## the last run picked by hand
        file rename $away $dir
        rw_select $key $f tran saved
        pg_door $key ctrlr
        file rename $dir $away
        pg_door $key ctrlr
        set up2 [pg_both $key]
        rw_select $key $::rw_raw tran lastrun
        check "W2236-6 A CHANGE OF THE SELECTION TAKES BOTH (the last run picked in Results > Select: nothing is out of reach any more)" \
            [list $up2 [pg_both $key] [pcall ase::ui::viewaway_is $key]] [list [list $SHORT $SHORT] {{} {}} 0]
        ## the newer short form takes the other's place (the folder back, the
        ## saved result selected and read again, the folder away once more)
        file rename $away $dir
        rw_select $key $f tran saved
        pg_door $key ctrlr
        file rename $dir $away
        pcall ase::ui::plot_why $key {Nothing plotted: tick a spectrum row}
        set old [pg_both $key]
        pg_door $key ctrlr
        check "W2236-6 ONE SHORT FORM AT A TIME, THE NEWER ONE: with `Nothing plotted: ...` up from an earlier plot, the press that reads the last run in the selection's place puts its own short form in both places" \
            [list $old [pg_both $key]] [list [list $WHY_NS $WHY_NS] [list $SHORT $SHORT]]
        ## another reason over the status bar is not written over
        pcall ase::ui::plot_why $key
        pcall ase::ui::status_why $key {a sentence of another door}
        pg_door $key ctrlr
        check "W2236-6 ANOTHER REASON THAT IS UP OVER THE STATUS BAR IS NOT WRITTEN OVER (the rule every short form has): the Waveforms window's row says it, the session's line stays the other door's" \
            [pg_both $key] [list {a sentence of another door} $SHORT]
        pcall ase::ui::status_why $key {}
        file rename $away $dir
        check "W2236-6 no background error" $::rw_bg {}
        ws_close $key
    }
    group W2236-7 {
        if {!$::LOCKS} {
            puts "skip: W2236-7 a folder without rights: this user reads a folder of mode 0000 (root?)"
        } else {
            lassign [pg_fixture g7] key f
            set dir [file dirname $f]
            pg_lock $dir
            rw_hush
            pg_door $key ctrlr
            set up [list [llength [rw_said {wviewer: the folder * cannot be read, so the selected result 'tranres' was not read: check that folder's rights, then press Ctrl-R again*}]] [pg_both $key]]
            ## the cure followed: the rights given back, Ctrl-R again
            pg_unlock $dir
            rw_hush
            pg_door $key ctrlr
            check "W2236-7 A FOLDER WITHOUT RIGHTS: the line with its cure, and the same short form in both places (the result was not read: true of a folder that is gone and of one that cannot be read); THE CURE FOLLOWED (the rights given back, Ctrl-R again) reads the result and takes the short form down" \
                [list $up [rw_said {wviewer: the *selected result*}] [pg_both $key] [pg_bars $key]] [list [list 1 [list $SHORT $SHORT]] {} {{} {}} {1 1}]
            pg_unlock $dir
            check "W2236-7 no background error" $::rw_bg {}
            ws_close $key
        }
    }
    group W2236-8 {
        lassign [pg_fixture g8] key f
        set dir [file dirname $f]
        set away [file join $::scratch g8_away]
        ## the width a viewer opens with on a 1366 pixel screen
        set w [rw_width $key 683]
        file rename $dir $away
        pg_door $key ctrlr
        update
        set lab [wviewer::window_for $key].wvstatus.l
        set txt [$lab cget -text]
        set need [expr {[font measure [$lab cget -font] $txt] + [winfo reqwidth $lab] - [font measure [$lab cget -font] [$lab cget -text]]}]
        check "W2236-8 THE WAVEFORMS WINDOW 683 PIXELS WIDE (as it opens on a 1366 pixel screen): the short form is on the row, and the row's text fits the label it is in" \
            [list $w [pg_vnote $key] [expr {$need <= [winfo width $lab]}]] [list 683 $SHORT 1]
        ## repair pass, ruling 3: a row too narrow for the word and the
        ## pointer's readout together (683 pixels is, in the user's fonts)
        set fnt [$lab cget -font]
        set pad [expr {[winfo reqwidth $lab] - [font measure $fnt [$lab cget -text]]}]
        rw_width $key [expr {[font measure $fnt "Plot: single    $SHORT"] + $pad + 40}]
        set t0 [pg_vnote $key]
        set t1 [pg_on $key]
        set t2 [pg_off $key]
        check "W2236-8 A ROW TOO NARROW FOR THE WORD AND THE POINTER'S READOUT TOGETHER: after Ctrl-R the word; with the pointer on the plot the readout, and the word gives way (issue 1971's rule, kept); THE POINTER LEFT THE PLOT: the word again (the readout of a pointer that was no longer there stood on until a redraw)" \
            [list $t0 [regexp {x: \S+ +y: \S+$} $t1] [expr {[string first $SHORT $t1] < 0}] $t2 [expr {[string first plot_why_left [bind [rw_drw $key] <Leave>]] >= 0}]] [list $SHORT 1 1 $SHORT 1]
        ## an edit of the viewer that takes an undo point takes the word off
        ## the row (wviewer::push_undo): the pointer's leaving brings it back
        rw_key $key <Key-f>
        set t3 [pg_vnote $key]
        pg_on $key
        set t4 [pg_off $key]
        ## (the last pass, ruling 5 turned the row's second half: `u` with
        ## nothing to undo says a note of its own, which a leave leaves; the
        ## owed word is back at a later leave, once an edit took that note)
        rw_key $key <Key-u>
        pg_on $key
        set t5 [pg_off $key]
        rw_key $key <Key-f>
        pg_on $key
        set t6 [pg_off $key]
        check "W2236-8 ...AFTER f (an edit of the viewer takes the word off its row): the pointer's leaving the plot brings it back while the result is still not read (it was gone from the row for good); AFTER u, which says a note of its own (nothing to undo), the leave leaves that note, and the word is back at the leave after the next edit" \
            [list $t3 $t4 [string match {u: nothing to undo*} $t5] $t6] [list {} $SHORT 1 $SHORT]
        file rename $away $dir
        pg_door $key ctrlr
        pg_on $key
        check "W2236-8 ...and once the selected result is read again (the folder back, Ctrl-R) the pointer's leaving brings no word back" [expr {[string first $SHORT [pg_off $key]] < 0}] 1
        check "W2236-8 no background error" $::rw_bg {}
        ws_close $key
    }
    ## the last pass, ruling 2: a Plot Difference that draws takes the short
    ## form of a plot that is not made down, as a Direct Plot that draws does
    group W2236-9 {
        set key [rw_session g9 [list $::R_LP] $::RW_TR]
        rw_window $key
        rw_finished $key
        pcall ase::ui::plot_why $key {Nothing plotted: tick a spectrum row}
        set b0 [pg_both $key]
        rw_hush
        set r0 [pcall ase::ui::pd_finish $key tran v(lp) v(nosuchnet)]
        update
        set n0 [llength [rw_said {*not plotted*}]]
        pg_on $key
        set w0 [list [pg_why $key] [expr {[string first $WHY_NS [pg_off $key]] >= 0}]]
        rw_hush
        set r1 [pcall ase::ui::pd_finish $key tran v(lp) v(div)]
        update
        set n1 [llength [rw_said {*Plot Difference*plotted*}]]
        set w1 [list [pg_why $key] [pg_vnote $key]]
        pg_on $key
        set w2 [expr {[string first $WHY_NS [pg_off $key]] < 0}]
        check "W2236-9 A PLOT DIFFERENCE THAT DRAWS NOTHING TAKES NOTHING DOWN: with `Nothing plotted: ...` up in both places, a difference of a net the result does not hold is refused, the line over the status bar stands and the Waveforms row says the word when the pointer has left the plot" \
            [list $b0 $r0 $n0 $w0] [list [list $WHY_NS $WHY_NS] 0 1 [list $WHY_NS 1]]
        check "W2236-9 A PLOT DIFFERENCE THAT DRAWS TAKES IT DOWN FROM BOTH PLACES, as a Direct Plot that draws does, and it is not back when the pointer leaves the plot (the line over the status bar kept it, and the Waveforms row said `Nothing plotted` again under the difference just drawn)" \
            [list $r1 $n1 [lindex $w1 0] [expr {[string first $WHY_NS [lindex $w1 1]] < 0}] $w2] {1 1 {} 1 1}
        check "W2236-9 no background error" $::rw_bg {}
        ws_close $key
    }
    ## the last pass, ruling 5: the pointer's leaving puts the owed word back
    ## only where the row's own note is empty or is that word
    group W2236-10 {
        set key [rw_session g10 [list $::R_LP] $::RW_TR]
        rw_window $key
        rw_finished $key
        pcall ase::ui::plot_why $key {Nothing plotted: tick a spectrum row}
        catch {wviewer::clear_history $key}
        rw_key $key <Key-u>
        set u1 [pg_vnote $key]
        set u2 [pg_off $key]
        rw_hush
        catch {wviewer::keep_selected_strips $key}
        set k1 [pg_vnote $key]
        set k2 [pg_off $key]
        catch {wviewer::keep_selected_strips $key}
        set said [llength [rw_said {wviewer: Keep Selected Only*}]]
        check "W2236-10 A NOTE SAID ON THE ROW AFTER THE WORD WENT UP STAYS WHEN THE POINTER LEAVES THE PLOT: `u` with nothing to undo says its own word, and a leave leaves it (the owed word took its place)" \
            [list [string match {u: nothing to undo*} $u1] [expr {$u2 eq $u1}]] {1 1}
        check "W2236-10 ...AND THE NOTE OF Keep Selected Only (nothing clicked): it stays at a leave, and the key pressed again says its line in the Command window once in all (the leave took the note, and the key said the line a second time)" \
            [list [string match {Keep Selected Only*} $k1] [expr {$k2 eq $k1}] $said] {1 1 1}
        ## the note goes by its own rule (the next edit), and the owed word is back at a later leave
        rw_key $key <Key-f>
        pg_on $key
        check "W2236-10 ...and once the note has gone by its own rule (an edit: f) the owed word is back when the pointer next leaves the plot" \
            [expr {[string first $WHY_NS [pg_off $key]] >= 0}] 1
        check "W2236-10 no background error" $::rw_bg {}
        ws_close $key
    }
    ## the last pass, ruling 6: a percent sign in a session's key (a state
    ## named `50%duty`): a binding's script is read for % fields
    group W2236-11 {
        set got {}
        set exp {}
        foreach sub {plain 50%duty gain%x a%Wb} {
            set key [rw_session $sub [list $::R_LP] $::RW_TR]
            rw_window $key
            rw_finished $key
            pcall ase::ui::plot_why $key {Nothing plotted: tick a spectrum row}
            rw_key $key <Key-f>
            set r0 [pg_vnote $key]
            set r1 [pg_on $key]
            set r2 [pg_off $key]
            lappend got [list $sub [string match "*/$sub" $key] [regexp {x: \S+ +y: \S+$} $r1] [expr {[string first $WHY_NS $r2] >= 0}]]
            lappend exp [list $sub 1 1 1]
            ws_close $key
        }
        check "W2236-11 A PERCENT SIGN IN A SESSION'S KEY (a state named `50%duty`, `gain%x`, `a%Wb`): after an edit took the word off the row, a motion over the plot shows the pointer's readout (the viewer's own binding: the readout was dead for such a key) and the pointer's leaving brings the owed word back (the word never came back for it)" \
            $got $exp
        check "W2236-11 no background error" $::rw_bg {}
    }
} else {
    puts "skip: W2236-1 to W2236-11 need a display (the line over the session's status bar and the Waveforms window's status row, at each door)"
}

rw_bgcheck
catch {xschem raw clear}
catch {test_scratch_drop $scratch}
puts "----"
puts "test_sel_away_short_form_2236: $npass passed, $fail failed"
# `RESULT:` stays last: the regression publishes a case's last `RESULT:` line.
if {$fail == 0} { puts "OVERALL: ok ($npass checks)"
                  puts "RESULT: ALL PASS ($npass checks)" } else { puts "RESULT: $fail FAILED ($npass passed)" }
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
