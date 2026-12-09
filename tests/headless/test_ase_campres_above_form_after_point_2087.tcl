# test_ase_campres_above_form_after_point_2087.tcl -- issue 2087: after a point that ran,
# Campaign Results comes back above the Campaign form; while the point runs the form
# stays in front (doc/claude/issues/2087-*.md; the card
# `campaign-form-covers-the-line-above-the-table-while-a-point-runs-and-after-it`).
#
# Run:  tests/headless/run_suites.sh test_ase_campres_above_form_after_point_2087
#
# `Re-run Point` brings an open Campaign form above Campaign Results where Campaign
# Results lies over the form's Stop, so that the live Stop is in reach (issue 1965). When
# the point had ended the form stayed there, over the line above the table, which says
# how the point ended.
#
#   W2087-A1  the form open, Campaign Results over its Stop: while the point's simulator
#             runs the form is above Campaign Results; after the point has ended Campaign
#             Results is above the form, nothing lies over the line above the table, which
#             reads the table's own line; the keyboard is where it was; Ready on green
#   W2087-A2  a point that was stopped from the form: Campaign Results is above the form
#             after the stop too
#   W2087-A3  the form minimized: it stays minimized, Campaign Results is not touched
#   W2087-A4  Campaign Results minimized: it stays minimized
#   W2087-A5  a raise of the form by hand afterwards: the form is in front again (no rule
#             holds Campaign Results above it)
#   W2087-A6  the schematic window brought in front while the point runs stays in front of
#             both when the point has ended; the pointer's place on the sheet is not covered
#   W2087-A7  the two side by side (the form covers nothing): nothing moves at the point's end
#   W2087-A8  side by side, only the form clicked while the point runs: nothing moves
#   W2087-A9  the join with issues 2056 to 2058: a point that did NOT start (its folder
#             cannot be written). Campaign Results is above the form afterwards by issue
#             2018's raise (a press that ran no point), not by this issue's; the line above
#             the table is the sentence of the point that did not start, `ase:` once; the
#             other row's line in the table's file is byte for byte what it was
#   W2087-A10 the join with issue 2056: the press at which the Command window is told that
#             the other row's cells read - (a definition changed): the sentence brings no
#             window forward, Campaign Results is above the form after the point
#
# Needs a display (windows), and a window manager for the stacking order.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name ase_campres_above_form_after_point_2087
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] campres_fixture_2087.tcl]
## a stand-in simulator is registered below: not into the user's own list
catch {test_sim_registry_isolate}

set ROWS {W2087-A1 W2087-A2 W2087-A3 W2087-A4 W2087-A5 W2087-A6 W2087-A7 W2087-A8 W2087-A9 W2087-A10}
if {!$GUI} {
    puts "skip: $ROWS Campaign Results above the form after a point that ran (windows: only with a display)"
} elseif {[cr_wm] eq {}} {
    puts "skip: $ROWS Campaign Results above the form after a point that ran (no window manager is live: the stacking order is the window manager's)"
} else {
    group G {
        cr_setup
        cr_results $gkey
        set stopunder [cr_form_under_results]
        set RUNL $::gtop.campres.run
        puts "note: window manager [cr_wm]; screen $SCREEN; the form at [wm geometry $::gtop.camp], Campaign Results at [wm geometry $::gtop.campres]"
        # one press of Re-run Point with the simulator held; `during` is read while it runs
        proc press {{stop 0} {meanwhile {}}} {
            wfile $::HOLDF 1 ; catch {file delete $::TALLYF}
            set ::cr_mode product
            cr_when_sim [string map [list @STOP@ $stop @MEAN@ $meanwhile] {
                set o [list [above $::gtop.camp $::gtop.campres] [$::gtop.status.stat cget -text]]
                if {@STOP@} { catch {ase::ui::camp_stop $::gkey} }
                @MEAN@
                return $o
            }]
            set res {}
            set rc [catch {set res [ase::ui::campres_rerun $::gkey]} e]
            update
            catch {file delete $::HOLDF}
            return [list $rc [expr {[dict exists $res status] ? [dict get $res status] : $res}] $::simsaw]
        }
        # --- A1
        set f0 [focus]
        set p [press]
        set a1 [list $stopunder $p [above $::gtop.campres $::gtop.camp] [under $RUNL] \
            [regexp {2 of 2 points ran, 0 failed} [seen $RUNL]] [expr {[focus] eq $f0}] \
            [$::gtop.status.stat cget -text] [$::gtop.status.stat cget -background] $::t_bg]
        puts "note: after the point the line above the table reads: [seen $RUNL]"
        check "W2087-A1 RE-RUN POINT, the Campaign form open and Campaign Results over its Stop button: while the point's simulator runs the form is above Campaign Results (its Stop is live) and the status reads Running; after the point has ended Campaign Results is above the form, no window lies over the line above the table, which reads the table's own line, the keyboard is where it was, Ready on green, nothing raised (Results over Stop; the press: raised, status, {form above, word} meanwhile; Results above after; the windows over the line; the line; the keyboard; the status)" \
            $a1 [list 1 {0 done {1 {Status: Running}}} 1 {} 1 1 {Status: Ready} Green {}]
        # --- A5: a raise of the form by hand afterwards
        raise $::gtop.camp ; update
        t_until [list above $::gtop.camp $::gtop.campres] 3000
        check "W2087-A5 the form raised by hand after that: the form is above Campaign Results again (a later raise is the user's and is kept)" \
            [above $::gtop.camp $::gtop.campres] 1
        # --- A2: the point stopped from the form (the form is above, as A5 left it)
        set p [press 1]
        check "W2087-A2 RE-RUN POINT stopped while its simulator runs (the form's Stop): the form was above Campaign Results while the point ran; after the stop Campaign Results is above the form and no window lies over the line above the table, which counts the stopped point; nothing raised (the press: raised, status, {form above, word} meanwhile; Results above after; the windows over the line; the line)" \
            [list $p [above $::gtop.campres $::gtop.camp] [under $RUNL] [regexp {1 stopped} [seen $RUNL]] $::t_bg] [list {0 stopped {1 {Status: Running}}} 1 {} 1 {}]
        # the point run to its end again, so that the table holds two points that ran
        set p [press]
        # --- A9 (the join with issues 2056 to 2058): a point that did NOT start. No point
        # ran, so this is issue 2018's press: Campaign Results comes in front of the form by
        # that issue's own raise (not this issue's, which is for a point that ran), and the
        # line above the table is the sentence of the point that did not start, in the words
        # of issues 2057 and 2058. The table's file: the pressed row is the one of a point
        # that did not start, the other row's line is byte for byte what it was.
        set S1 [file join $::RUNDIR campaign shard-0001]
        set IDX [file join $::RUNDIR campaign index.tsv]
        proc idxline {k} {
            foreach l [split [rbin $::IDX] \n] { if {[string match "shard-000$k\t*" $l]} { return $l } }
            return NOLINE
        }
        file attributes $S1 -permissions 0555
        if {[file writable $S1]} {
            puts "skip: W2087-A9 a point that did not start (a read-only folder is writable here: a privileged user)"
            file attributes $S1 -permissions 0755
        } else {
            raise $::gtop.camp ; update
            t_until [list above $::gtop.camp $::gtop.campres] 3000
            set formup [above $::gtop.camp $::gtop.campres]
            set l2_0 [idxline 2] ; set l1_0 [idxline 1]
            set ::said9 {}
            rename ::ase::echo ::ase::echo_a9
            proc ::ase::echo {msg args} { lappend ::said9 $msg ; return [::ase::echo_a9 $msg {*}$args] }
            set ::n9 0
            proc ::a9_count {args} { incr ::n9 }
            trace add execution ::ase::ui::campres_above_form enter ::a9_count
            catch {file delete $::HOLDF} ; catch {file delete $::TALLYF}
            set ::cr_mode product
            set res {}
            set rc [catch {set res [ase::ui::campres_rerun $::gkey]} e]
            update ; after 100 ; update
            trace remove execution ::ase::ui::campres_above_form enter ::a9_count
            rename ::ase::echo {} ; rename ::ase::echo_a9 ::ase::echo
            file attributes $S1 -permissions 0755
            set WHY9 "the point's folder $S1 cannot be written: make it writable"
            set l9 [seen $RUNL]
            set ciw9 {}
            foreach m $::said9 { if {[string match {*did not start*} $m]} { lappend ciw9 $m } }
            puts "note: after a point that did not start the line above the table reads: $l9"
            puts "note: the Command window was told: $ciw9"
            puts "note: the table's file then: [idxline 1] | [idxline 2]"
            check "W2087-A9 (the join with issues 2056 to 2058) RE-RUN POINT on a point whose folder cannot be written, the form above Campaign Results at the press: the point does not start and no simulator is started; Campaign Results is above the form afterwards (issue 2018's raise for a press that ran no point: this issue's own, for a point that ran, is not asked), no window lies over the line above the table, which reads the sentence of the point that did not start with `ase:` once; the Command window was told the point's own line and that sentence, each once and each with `ase:` once; Error on red; in the table's file the pressed row is the one of a point that did not start and the other row's line is byte for byte what it was (the form above at the press; raised; the status and exit; a simulator started; Results above after; the windows over the line; the line; told; this issue's raise asked; the status; the pressed row was; is; the other row as it was)" \
                [list $formup $rc [expr {[dict exists $res status] ? [list [dict get $res status] [dict get $res exit]] : $res}] [file exists $::TALLYF] \
                    [above $::gtop.campres $::gtop.camp] [under $RUNL] \
                    [expr {$l9 eq "ase: point shard-0001 of the campaign did not start: $WHY9"}] \
                    [expr {$ciw9 eq [list "ase: campaign shard-0001 did not start: $WHY9" "ase: point shard-0001 of the campaign did not start: $WHY9"]}] $::n9 \
                    [$::gtop.status.stat cget -text] [$::gtop.status.stat cget -background] \
                    $l1_0 [idxline 1] [expr {[idxline 2] eq $l2_0}] $::t_bg] \
                [list 1 0 {done -1} 0 1 {} 1 1 0 {Status: Error} red \
                    "shard-0001\t1k\t0\tshard-0001/bench_ase.raw" "shard-0001\t1k\t-1\t-" 1 {}]
            # the point run to its end again, so that the table holds two points that ran
            set p [press]
        }
        # --- A10 (the join with issue 2056): the press at which the Command window is told
        # that cells of the other row read - (a measurement's definition changed since its
        # point ran). The sentence brings no window forward, so this issue's raise is still
        # made: Campaign Results above the form, the Command window (on screen, under the
        # two) not above it. Both points are run first with the measurement as an average
        # (core's campaign, the stand-in simulator), so that each folder holds its record.
        set M10 {name vavg kind avg enabled 1 analysis op target v(a)}
        set st10 [ase::session_state $::gkey]
        dict set st10 measurements [list $M10]
        ase::session_update $::gkey $st10
        catch {file delete $::HOLDF}
        set r10 {}
        set c10 [catch {set r10 [ase::campaign_run [ase::ui::camp_sim $::gkey] [ase::session_state $::gkey] "* bench\nv1 a 0 1\n.end\n" {} $::gkey]} e10]
        catch {ase::ui::campres_refresh $::gkey} ; update
        dict set st10 measurements [list [dict replace $M10 kind max]]
        ase::session_update $::gkey $st10
        if {![winfo exists .ciw.l.t]} { catch {ciw_create} }
        catch {wm deiconify .ciw} ; update
        t_until {expr {[winfo exists .ciw] && [winfo ismapped .ciw]}} 8000
        set ciw10 [expr {[winfo exists .ciw] && [winfo ismapped .ciw]}]
        raise $::gtop.campres ; update ; raise $::gtop.camp ; update
        t_until [list above $::gtop.camp $::gtop.campres] 3000
        set ::said10 {}
        rename ::ase::echo ::ase::echo_a10
        proc ::ase::echo {msg args} { lappend ::said10 $msg ; return [::ase::echo_a10 $msg {*}$args] }
        set p [press]
        rename ::ase::echo {} ; rename ::ase::echo_a10 ::ase::echo
        set told10 {}
        foreach m $::said10 { if {[string match {*definition changed*} $m]} { lappend told10 $m } }
        check "W2087-A10 (the join with issue 2056) both points ran with a measurement that was an average and is a maximum now; the Command window is on screen under the form and Campaign Results; RE-RUN POINT to its end: the Command window is told once that the other point's cells read -, and that sentence brings no window forward: Campaign Results is above the form after the point, the Command window is not above Campaign Results, no window lies over the line above the table (the campaign before: raised, its status; the Command window on screen; the press: raised, status, {form above, word} meanwhile; Results above after; the Command window above Results; the windows over the line; told)" \
            [list $c10 [expr {[dict exists $r10 status] ? [dict get $r10 status] : $r10}] $ciw10 $p [above $::gtop.campres $::gtop.camp] [above .ciw $::gtop.campres] [under $RUNL] $told10 $::t_bg] \
            [list 0 done 1 {0 done {1 {Status: Running}}} 1 0 {} \
                [list "ase: 1 other point of the campaign ran before a measurement's definition changed, so its cells under that measurement read - in the table: press Re-run Point on that row, or Run Campaign"] {}]
        # the bench and the windows as the rows below found them: no measurement, the
        # Command window off the screen, the table of two points that ran
        catch {wm withdraw .ciw} ; update
        dict set st10 measurements {}
        ase::session_update $::gkey $st10
        set p [press]
        # --- A6: the schematic window brought in front while the point runs stays in front
        raise $::gtop.campres ; update
        t_until [list above $::gtop.campres $::gtop.camp] 3000
        # the schematic window where Campaign Results lies, whatever place the start gave it
        wm geometry . 900x700+0+0 ; update
        t_until {hits [rect .] [rect $::gtop.campres]} 5000
        set p [press 0 {
            raise . ; focus -force .drw ; update ; after 200 ; update
            event generate .drw <Motion> -warp 1 -x 300 -y 300 ; update ; after 150 ; update
            lappend o [above . $::gtop.camp] [above . $::gtop.campres]
        }]
        set in6 {} ; catch {set in6 [winfo containing {*}[winfo pointerxy .]]}
        check "W2087-A6 the schematic window clicked while the point runs (it comes in front of the form and of Campaign Results, the pointer on the sheet), the point run to its end: the schematic window is still above Campaign Results and above the form, the pointer is still over the sheet, the keyboard is on the sheet; nothing raised (the press: raised, status, {form above Results, word, sheet above the form, sheet above Results} meanwhile; sheet above Results after; sheet above the form after; the window under the pointer; the keyboard; the two overlap)" \
            [list $p [above . $::gtop.campres] [above . $::gtop.camp] $in6 [focus] [hits [rect .] [rect $::gtop.campres]] $::t_bg] \
            [list {0 done {1 {Status: Running} 1 1}} 1 1 .drw .drw 1 {}]
        # --- A7: side by side, the form covers nothing of Campaign Results: nothing moves
        wm geometry $::gtop.camp +0+0 ; update
        wm geometry $::gtop.campres +[expr {[winfo width $::gtop.camp] + 60}]+0 ; update
        t_until {expr {![hits [rect $::gtop.camp] [rect $::gtop.campres]]}} 5000
        raise $::gtop.campres ; update
        if {[hits [rect $::gtop.camp] [rect $::gtop.campres]]
            || [winfo rootx $::gtop.campres] + [winfo width $::gtop.campres] > [winfo screenwidth .]} {
            puts "skip: W2087-A7 W2087-A8 the form and Campaign Results side by side (this screen, $SCREEN, is too small to put the two apart)"
        } else {
        set ::stk7 {}
        set p [press 0 {
            raise $::gtop.camp ; update ; after 150 ; update
            raise . ; focus -force .drw ; update ; after 150 ; update
            set ::stk7 [wm stackorder .]
        }]
        check "W2087-A7 the form and Campaign Results side by side (nothing of one over the other), the form clicked while the point runs, then the schematic window, the point run to its end: the stacking order is the one of before the point's end, nothing was raised (the two apart; the press's status; the order as it was; the sheet above Results)" \
            [list [expr {![hits [rect $::gtop.camp] [rect $::gtop.campres]]}] [lindex $p 1] [expr {$::stk7 ne {} && [wm stackorder .] eq $::stk7}] [above . $::gtop.campres] $::t_bg] \
            {1 done 1 1 {}}
        # --- A8: side by side, ONLY the form clicked while the point runs (it is above
        # Campaign Results in the stacking order and covers nothing of it): nothing moves
        raise $::gtop.campres ; focus -force $::gtop.campres.tv ; update
        t_until [list above $::gtop.campres $::gtop.camp] 3000
        set ::stk8 {}
        set p [press 0 {
            raise $::gtop.camp ; update ; after 200 ; update
            set ::stk8 [wm stackorder .]
        }]
        check "W2087-A8 the form and Campaign Results side by side, ONLY the form clicked while the point runs, the point run to its end: the stacking order is the one of while it ran (the form still above Campaign Results, which it does not cover) (the two apart; the press's status; the order as it was; the form above Results)" \
            [list [expr {![hits [rect $::gtop.camp] [rect $::gtop.campres]]}] [lindex $p 1] [expr {$::stk8 ne {} && [wm stackorder .] eq $::stk8}] [above $::gtop.camp $::gtop.campres] $::t_bg] \
            {1 done 1 1 {}}
        }
        # --- A3: the form minimized
        wm iconify $::gtop.camp ; update
        t_until {expr {[wm state $::gtop.camp] eq {iconic}}} 3000
        set st0 [wm stackorder .]
        set p [press]
        check "W2087-A3 the Campaign form minimized, RE-RUN POINT to its end: the form is still minimized and nothing was raised over Campaign Results (the press's status; the form's state; nothing raised)" \
            [list [lindex $p 1] [wm state $::gtop.camp] $::t_bg] {done iconic {}}
        wm deiconify $::gtop.camp ; update
        t_until [list winfo ismapped $::gtop.camp] 3000
        # --- A4: Campaign Results minimized
        wm iconify $::gtop.campres ; update
        t_until {expr {[wm state $::gtop.campres] eq {iconic}}} 3000
        set p [press]
        check "W2087-A4 Campaign Results minimized, RE-RUN POINT to its end: Campaign Results is still minimized (the press's status; its state; nothing raised)" \
            [list [lindex $p 1] [wm state $::gtop.campres] $::t_bg] {done iconic {}}
        wm deiconify $::gtop.campres ; update
        cr_teardown
    }
}

finish
