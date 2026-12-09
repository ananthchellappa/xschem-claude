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
# Code     src/wave_viewer.tcl wviewer::step_rows, wviewer::history_step;
#          src/ase_window.tcl ase::ui::plot_rows_out (the join, V2086-6)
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
#   V2086-5  THE JOIN with issue 2064 (the other doors onto another result):
#            `u` after a file typed in the viewer's bar, the SECOND `u` after
#            a Direct Plot and after a Plot Difference, and the other way
#            round: the row is out, its line is said once, what stays is the
#            file's own numbers (tests/headless/raw_points.py)
#   V2086-6  THE JOIN with issue 2072 (a plot under Append is an undo step):
#            a plot under Append that reads another analysis takes the row of
#            the analysis of before out itself (both ways; the same under New
#            SubWin, New Win, and Replace with the row in a second subwindow);
#            the `u` of a step named a plot's, of one marked a run's plot and
#            of a plot typed in the Command window, after a Ctrl-R onto
#            another analysis: the row out, its line once, the log's line
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_wave_undo_row_rule_2086
#   tests/headless/run_suites.sh test_wave_undo_row_rule_2086
#   tests/headless/run_suites.sh --logdir test_wave_undo_row_rule_2086

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
source [file join [file dirname [info script]] wave_sentences_lib.tcl]
set scratch [test_scratch undo_row_rule_2086]
set ::UR_HERE [file dirname [file normalize [info script]]]

set R_LP   {name lp expr lp plot 1 save 0}
set R_PH   {name phlp expr ph(lp) plot 1 save 0}
set R_ACV  {name acv expr vf(lp) plot 1 save 0}
set R_TRV  {name trv expr vt(lp) plot 1 save 0}
set SEL_AC "select a result that holds an AC analysis in Results > Select and press ~ to plot the AC rows"
set R_SQ   {name sq expr sq plot 1 save 0}
set R_DIV2 {name div2 expr div plot 1 save 0}
set ACV_SEL "ase: no curve for 'acv' (vf(lp)): Cannot plot vf(): the waveform viewer shows transient; $SEL_AC"
set ACV_OWN "ase: no curve for 'acv' (vf(lp)): Cannot plot vf(): the waveform viewer shows transient; tick the AC analysis, untick the transient analysis and run to plot the AC rows"
set TRV_OWN "ase: no curve for 'trv' (vt(lp)): Cannot plot vt(): the waveform viewer shows AC; tick the transient analysis and run to plot the transient rows"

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
    ## THE JOIN with issue 2072 (join row J4): that issue writes the `u` and the
    ## `U` of a plot's step as a comment of the session log, in the place of
    ## the one log line that stood between the two statements of this issue
    set ic [string first {a plot of ASE-L's rows is} $b]
    set il [string first {wviewer::log_action [list wviewer::$dir $token]} $b]
    check "V2086-1 JOIN (issue 2072): the comment of a plot's step and the live line of an ordinary step both stand between the step going on screen and the rule, so the rule is asked after either (wviewer::history_step: wviewer::state_apply, the log's comment or line, wviewer::step_rows)" \
        [list [expr {$ic > $ia && $ic < $ir}] [expr {$il > $ia && $il < $ir}] [regexp {\n  catch \{wviewer::step_rows \$token \$sr_was\}\n} $b]] {1 1 1}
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
            [list [rw_cur $key] [rw_legend $key] [llength [rw_said {ase: no curve for 'acv'*}]] [rw_cell $key acv]] {tran {lp phlp} 1 {no curve}}
        set had [ur_key $key <Key-u>]
        check "V2086-2 THE CARD: u puts the plot of before the typed Y back, LESS the AC row: `acv` is not drawn from the transient (it was, under its name: a wrong curve)" \
            [list $had [rw_cur $key] [rw_legend $key] [rw_texts $key]] {1 tran {lp phlp} {lp ph(lp)}}
        check "V2086-2 ...IT IS SAID, in the reload's own words, with what plots it again" \
            [rw_said {ase: no curve for 'acv'*}] \
            [list "ase: no curve for 'acv' (vf(lp)): Cannot plot vf(): the waveform viewer shows transient; $SEL_AC"]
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
            incr saidrows [llength [rw_said {ase: no curve for 'acv'*}]]
        }
        set d2 [pcall wviewer::history_depth $key]
        for {set i 0} {$i < 8} {incr i} {
            ur_key $key <Key-U>
            lappend seen [rw_texts $key]
            incr saidrows [llength [rw_said {ase: no curve for 'acv'*}]]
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

    ## ---- THE JOIN ROWS (the tenth round: issues 2064 and 2072 meet this one) ----
    proc ur_has {key label} { expr {[lsearch -exact [concat {*}[rw_legend $key]] $label] >= 0} }
    ## the numbers the viewer holds for the waveform shown under `label` ({} when none is)
    proc ur_drawn {key label} {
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
    set ::UR_PY [auto_execok python3]
    proc ur_file {file word var args} {
        if {$::UR_PY eq {}} { return NOPYTHON }
        if {[catch {exec {*}$::UR_PY [file join $::UR_HERE raw_points.py] $file $word $var {*}$args} r]} { return ERR:$r }
        return $r
    }
    proc ur_same {a b} {
        if {$::UR_PY eq {}} { return same }
        if {[string match ERR:* $a] || [string match ERR:* $b]} { return "$a / $b" }
        if {![llength $a] || [llength $a] != [llength $b]} { return "[llength $a] values against [llength $b]" }
        foreach x $a y $b { if {abs($x - $y) > 1e-6 * (abs($y) > 1 ? abs($y) : 1)} { return "$x against $y" } }
        return same
    }
    if {$::UR_PY eq {}} {
        puts "skip: V2086-5 and V2086-6, the comparisons of what is drawn against the file's own bytes need python3 (every other claim of the bands is held: the row out, its cell, its line once)"
    }
    ## the fixture of the four rows of V2086-5: the session's rows, the run's
    ## plot, and ONE waveform added by hand, so that a step from before the
    ## door holds the row's waveform
    proc ur_fresh {sub rows an} {
        set key [rw_session $sub $rows $an]
        rw_window $key
        rw_finished $key
        pcall wviewer::add_graph $key
        pcall wviewer::add_trace $key [expr {[llength [rw_gs $key]] - 1}] v(div)
        update
        rw_hush
        return $key
    }
    ## the presses `seq` one after the other; of each: is the row `name` in the
    ## viewer (under its name, or as a waveform of the text `tex` it hands
    ## over), its Value cell, and the lines that name it
    proc ur_walk {key name tex seq} {
        set o {}
        foreach s $seq {
            ur_key $key $s
            set in [ur_has $key $name]
            foreach strip [rw_texts $key] { if {[lsearch -exact $strip $tex] >= 0} { set in 1 } }
            lappend o [list $in [rw_cell $key $name] [rw_said "ase: no curve for '$name'*"]]
        }
        return $o
    }
    group V2086-5 {
        ## T: a file typed in the viewer's own bar, then `u`
        set key [ur_fresh j5t [list $R_LP $R_ACV $R_PH] $::RW_AC]
        set f2 [file join [file dirname $::rw_raw] other_tran.raw]
        ws_tran_file $f2 60
        rw_hush
        pcall wviewer::rawbar_load $key $f2
        update
        check "V2086-5 fixture T: the AC plot and one waveform added by hand (one undo step, which holds the AC row); a transient typed in the viewer's bar takes the AC row out and says it (issue 2064)" \
            [list [rw_cur $key] [ur_has $key acv] [rw_cell $key acv] [rw_said {ase: no curve for 'acv'*}] [lindex [pcall wviewer::history_depth $key] 0]] [list tran 0 {no curve} [list $ACV_SEL] 1]
        check "V2086-5 JOIN ROW T: u after the typed file goes back to a step that holds the AC row: it is NOT drawn from the typed transient under its name, its cell reads `no curve`, and its line is said ONCE at this u, in the words that name no door; Shift-u, u and Shift-u again: out, and no second line (issue 2064 alone drew it at this u from the transient's 60 points, cell `no curve`)" \
            [ur_walk $key acv v(lp) {<Key-u> <Key-U> <Key-u> <Key-U>}] \
            [list [list 0 {no curve} [list $ACV_SEL]] {0 {no curve} {}} {0 {no curve} {}} {0 {no curve} {}}]
        check "V2086-5 ...and what stays under the row that names no analysis is the typed file's own numbers" \
            [ur_same [ur_drawn $key lp] [ur_file $f2 Transient v(lp)]] same
        ur_close $key
        ## P and Q: a Direct Plot, a Plot Difference, then `u` twice
        foreach {tag door what} {P {ase::ui::dp_finish $key {v(div)}} {a Direct Plot} Q {ase::ui::pd_finish $key tran v(lp) v(div)} {a Plot Difference}} {
            set key [ur_fresh j5[string tolower $tag] [list $R_LP $R_ACV $R_PH] $::RW_AC]
            rw_analyses $key $::RW_TR
            rw_hush
            pcall {*}[subst -nocommands -nobackslashes $door]
            update
            check "V2086-5 fixture $tag: the transient ticked alone, $what: the AC row leaves the viewer and is said, with the cure this state can follow (issue 2064)" \
                [list [rw_cur $key] [ur_has $key acv] [rw_said {ase: no curve for 'acv'*}] [lindex [pcall wviewer::history_depth $key] 0]] [list tran 0 [list $ACV_OWN] 2]
            check "V2086-5 JOIN ROW $tag: the first u takes the plot's own curve off and says nothing of the row; the SECOND u goes back to a step from before the door, which holds the AC row: it is not drawn from the transient, and its line is said once, there; Shift-u twice: out, no line (issue 2064 alone drew it at the second u from the transient's 101 points)" \
                [ur_walk $key acv v(lp) {<Key-u> <Key-u> <Key-U> <Key-U>}] \
                [list {0 {no curve} {}} [list 0 {no curve} [list $ACV_OWN]] {0 {no curve} {}} {0 {no curve} {}}]
            check "V2086-5 ...$tag: what stays under the row that names no analysis is the transient of the file" \
                [ur_same [ur_drawn $key lp] [ur_file $::rw_raw Transient v(lp)]] same
            ur_close $key
        }
        ## R: the other way round
        set key [ur_fresh j5r [list $R_LP $R_TRV] $::RW_TR]
        rw_analyses $key $::RW_AC
        rw_hush
        pcall ase::ui::dp_finish $key {v(div)}
        update
        check "V2086-5 fixture R, the other way: a transient plot with a transient row, the AC analysis ticked alone, a Direct Plot: the transient row leaves and is said (issue 2064)" \
            [list [rw_cur $key] [ur_has $key trv] [rw_said {ase: no curve for 'trv'*}]] [list ac 0 [list $TRV_OWN]]
        check "V2086-5 JOIN ROW R: the second u goes back to a step that holds the transient row: it is not drawn from the AC magnitude under its name, and its line is said once, there (issue 2064 alone drew it from the AC result's 20 points)" \
            [ur_walk $key trv v(lp) {<Key-u> <Key-u> <Key-U> <Key-U>}] \
            [list {0 {no curve} {}} [list 0 {no curve} [list $TRV_OWN]] {0 {no curve} {}} {0 {no curve} {}}]
        check "V2086-5 ...R: what stays under the row that names no analysis is the AC magnitude of the file" \
            [ur_same [ur_drawn $key lp] [ur_file $::rw_raw AC v(lp) mag]] same
        check "V2086-5 no background error" $::rw_bg {}
        ur_close $key
    }

    ## what the viewer hands the session log (issue 2072 writes a comment there
    ## for the u and the U of a plot's step)
    set ::ur_spy {}
    rename ::wviewer::log_action ::ur_wv_log_orig
    proc ::wviewer::log_action {line} { lappend ::ur_spy $line ; return [::ur_wv_log_orig $line] }
    ## the fourth word of the last step of a list (`undo_hist`, `redo_hist`)
    proc ur_mark {key {which undo_hist}} {
        upvar #0 ::wviewer::$which h
        if {![info exists h($key)]} { return - }
        return [lindex [lindex $h($key) end] 3]
    }
    proc ur_outs {key outs} { pcall ase::session_update $key [dict replace [ase::session_state $key] outputs $outs] }
    ## a key, and what the log got for it: the command of an ordinary line,
    ## the word `comment` for a comment
    proc ur_logkey {key seq} {
        set ::ur_spy {}
        ur_key $key $seq
        return [lmap l $::ur_spy {expr {[string index $l 0] eq {#} ? {comment} : [lindex $l 0]}}]
    }
    group V2086-6 {
        ## A PLOT UNDER APPEND THAT READS ANOTHER ANALYSIS (issue 2072's step
        ## marked a run's plot): the waveform of a ticked row written for the
        ## analysis of before stayed on the sheet and followed the data
        foreach {tag rows an an2 row tex word other} [list \
            a [list $R_SQ $R_TRV] $::RW_TR $::RW_AC trv v(lp) {AC v(lp) mag} "ase: cannot auto-plot 'trv' (vt(lp)): Cannot plot vt(): the waveform viewer shows AC; tick the transient analysis and run to plot the transient rows" \
            b [list $R_SQ $R_ACV] $::RW_AC $::RW_TR acv v(lp) {Transient v(lp)} "ase: cannot auto-plot 'acv' (vf(lp)): Cannot plot vf(): the waveform viewer shows transient; tick the AC analysis, untick the transient analysis and run to plot the AC rows"] {
            set key [rw_session j6$tag $rows $an]
            rw_window $key
            rw_plot $key
            set c0 [rw_cur $key]
            rw_analyses $key $an2
            pcall ase::ui::set_plot_dest $key append
            ur_outs $key [list [lindex $rows 1] $R_LP]
            rw_hush
            rw_plot $key
            check "V2086-6 JOIN, THE APPEND DOOR ($c0 first): the session then plots its other analysis under Append with the row `$row` still ticked: the row is NOT left drawn from the result this plot read under its own name: its waveform leaves the viewer BEFORE the plot's undo point, its cell reads `no curve`, and ONE line names it with its cure, the plot's own (it stayed, drawn from the other analysis, beside that line and that cell)" \
                [list [expr {[rw_cur $key] ne $c0}] [rw_legend $key] [rw_cell $key $row] [rw_said "ase: cannot auto-plot '$row'*"] [rw_said "ase: no curve for '$row'*"] [ur_mark $key]] \
                [list 1 {{sq lp}} {no curve} [list $other] {} replace]
            check "V2086-6 ...and the appended row is the numbers of the file for the analysis in view" \
                [ur_same [ur_drawn $key lp] [ur_file $::rw_raw {*}$word]] same
            set lg [ur_logkey $key <Key-u>]
            check "V2086-6 ...u takes the appended row off and brings no waveform of `$row` back; nothing is said of the row a second time; the log holds the comment of a plot's step (issue 2072), no `wviewer::undo`" \
                [list [rw_legend $key] [rw_said "ase: no curve for '$row'*"] [rw_cell $key $row] $lg] {sq {} {no curve} comment}
            set lg [ur_logkey $key <Key-U>]
            check "V2086-6 ...Shift-u brings the appended row back and not `$row`, without a line" \
                [list [rw_legend $key] [rw_said {*no curve*}] $lg] {{{sq lp}} {} comment}
            pcall ase::ui::set_plot_dest $key replace
            ur_close $key
        }
        ## THE SAME DOOR AT THE OTHER DESTINATIONS, and under Replace where the
        ## row's waveform is in another subwindow than the target (an earlier
        ## plot under New SubWin): the waveforms of every tab, strip by strip
        proc ur_all {key} { return [lmap G [wviewer::all_graphs $key] {lmap t [wviewer::dget $G traces {}] {wviewer::trace_label $t}}] }
        foreach {dest what all} {newsubwin {New SubWin} {sq lp} newtab {New Win} {lp sq} replace {Replace, the row's waveform in a second subwindow} {sq lp}} {
            set key [rw_session j6$dest [list $R_SQ $R_TRV] $::RW_TR]
            rw_window $key
            rw_plot $key
            if {$dest eq {replace}} { pcall ase::ui::set_plot_dest $key newsubwin ; rw_plot $key }
            rw_analyses $key $::RW_AC
            pcall ase::ui::set_plot_dest $key $dest
            ur_outs $key [list $R_TRV $R_LP]
            rw_hush
            rw_plot $key
            check "V2086-6 JOIN, THE SAME DOOR UNDER $what: after the plot of the AC analysis no strip of the viewer holds a waveform of the transient row `trv` (it stayed on the strip of the plot before, drawn from the AC result under its own name); its cell reads `no curve` and the plot's one line names it" \
                [list [rw_cur $key] [ur_all $key] [rw_cell $key trv] [llength [rw_said {ase: cannot auto-plot 'trv'*}]] [rw_said {ase: no curve for 'trv'*}]] [list ac $all {no curve} 1 {}]
            pcall ase::ui::set_plot_dest $key replace
            ur_close $key
        }
        ## A STEP NAMED A PLOT'S (Append that kept the data in view), then a
        ## Ctrl-R onto another analysis, then its u (join rows J1, J2, K2, K3)
        set key [rw_session j6p [list $R_LP $R_ACV] $::RW_AC]
        rw_window $key
        rw_plot $key
        pcall ase::ui::set_plot_dest $key append
        ur_outs $key [list $R_ACV $R_DIV2]
        rw_plot $key
        check "V2086-6 fixture: an AC plot with the AC row, a plot under Append on the same analysis: one step, named a plot's" \
            [list [rw_cur $key] [rw_legend $key] [ur_mark $key]] {ac {{lp acv acv div2}} plot}
        rw_select $key $::rw_raw tran lastrun
        ur_key $key <Control-Key-r>
        check "V2086-6 Ctrl-R onto the saved transient: the AC row's waveforms leave, said once (issue 2021); the step of the list is rewritten for the analysis in view and KEEPS its name (issue 2085 keeps the fourth word)" \
            [list [rw_cur $key] [rw_legend $key] [llength [rw_said {ase: no curve for 'acv'*}]] [ur_mark $key]] {tran {{lp div2}} 1 plot}
        set lg [ur_logkey $key <Key-u>]
        check "V2086-6 JOIN, u OF A PLOT'S STEP after that reload: the appended rows are off, the strip is on the X axis of the analysis in view, the AC row that the step holds is NOT drawn from the transient, its line is said once, its cell reads `no curve`" \
            [list [rw_cur $key] [rw_legend $key] [rw_logs $key] [rw_texts $key] [rw_said {ase: no curve for 'acv'*}] [rw_cell $key acv]] \
            [list tran lp 0 lp [list $ACV_SEL] {no curve}]
        check "V2086-6 ...the session log holds the COMMENT of a plot's step for that u, no `wviewer::undo` and no line of the rule's own; the step that went on the other list keeps the name" \
            [list $lg [ur_mark $key redo_hist]] {comment plot}
        set lg [ur_logkey $key <Key-U>]
        check "V2086-6 ...Shift-u: the appended row of no analysis is back, the AC row not, no line; and u again says nothing of the row (once)" \
            [list [rw_legend $key] [rw_said {*no curve*}] $lg [ur_walk $key acv v(lp) {<Key-u>}]] {{{lp div2}} {} comment {{0 {no curve} {}}}}
        pcall ase::ui::set_plot_dest $key replace
        ur_close $key
        ## A STEP MARKED A RUN'S PLOT (the plot button under Replace), the same road
        set key [rw_session j6r [list $R_LP $R_ACV] $::RW_AC]
        rw_window $key
        rw_plot $key
        pcall wviewer::add_graph $key
        update
        rw_plot $key
        check "V2086-6 fixture: an AC plot, a strip added by hand, the plot button again under Replace: the last step carries the mark of a run's plot" \
            [list [rw_legend $key] [ur_mark $key]] {{{lp acv} {}} replace}
        rw_select $key $::rw_raw tran lastrun
        ur_key $key <Control-Key-r>
        set l1 [ur_logkey $key <Key-u>]
        set s1 [list [ur_has $key acv] [rw_said {ase: no curve for 'acv'*}]]
        set l2 [ur_logkey $key <Key-u>]
        set s2 [list [ur_has $key acv] [rw_said {ase: no curve for 'acv'*}]]
        check "V2086-6 JOIN, u OF A RUN'S PLOT STEP after a Ctrl-R onto the transient: the step holds the AC row; it is not drawn, and is said once at that press (the log: a comment); the u of the ordinary step before it holds the row too: not drawn, said once there (the log: the live line)" \
            [list $l1 $s1 $l2 $s2] [list comment [list 0 [list $ACV_SEL]] wviewer::undo [list 0 [list $ACV_SEL]]]
        check "V2086-6 ...Shift-u twice: no press draws the row and none says a line" \
            [ur_walk $key acv v(lp) {<Key-U> <Key-U>}] {{0 {no curve} {}} {0 {no curve} {}}}
        ur_close $key
        ## THE SAME with the plot typed in the Command window: issue 2072 marks
        ## its step `replace-live`, and its u is a live line of the session log
        ## (wviewer::typed_live asks for the Command window's capture of
        ## `puts`, in place while it evaluates a typed line)
        set key [rw_session j6l [list $R_LP $R_ACV] $::RW_AC]
        rw_window $key
        rw_plot $key
        pcall wviewer::add_graph $key
        update
        set mine [expr {[info commands ::ciw_saved_puts] eq {}}]
        if {$mine} { proc ::ciw_saved_puts {args} {} }
        rw_plot $key
        if {$mine} { rename ::ciw_saved_puts {} }
        set m [ur_mark $key]
        rw_select $key $::rw_raw tran lastrun
        ur_key $key <Control-Key-r>
        set l1 [ur_logkey $key <Key-u>]
        check "V2086-6 JOIN, u OF THE STEP OF A PLOT TYPED IN THE COMMAND WINDOW after a Ctrl-R onto the transient: the AC row the step holds is not drawn, is said once and its cell reads `no curve`; the log holds the live line `wviewer::undo` (the typed plot is in the log) and no line of the rule's own" \
            [list $m $l1 [ur_has $key acv] [rw_said {ase: no curve for 'acv'*}] [rw_cell $key acv]] [list replace-live wviewer::undo 0 [list $ACV_SEL] {no curve}]
        check "V2086-6 no background error" $::rw_bg {}
        ur_close $key
    }
    rename ::wviewer::log_action {}
    rename ::ur_wv_log_orig ::wviewer::log_action
} else {
    puts "skip: V2086-2 to V2086-6 need a display (the real viewer and session window, real keys)"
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
