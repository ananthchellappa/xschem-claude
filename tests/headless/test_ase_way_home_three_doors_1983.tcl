# test_ase_way_home_three_doors_1983.tcl -- issue 1983: `Run Campaign`, `Re-run Point` and
# Export for Optimizer on the road that ends on the bench say their sentence over the
# session window's status bar too (doc/claude/issues/1983-*.md; the card
# `way-home-sentence-at-campaign-rerun-and-export`).
#
# The road of issue 1957: the bench edited and not saved, the window one level down in a
# block, the bench's autosave file read-only. A netlist asked from there is written, of
# the edited bench, and the window is left on the bench with the edit and its `*`. The
# three entries take their netlist the same way and went on with it, and their sentence
# about where the window is was in the Command window alone.
#
#   C*  Run Campaign, pressed with the Campaign form open: what the points are handed,
#       where the window is, the line over the status bar and the form's note while the
#       points run, the status word, and what stands when the campaign has ended
#   R*  Re-run Point: the same, and the short form on the line above the table of
#       Campaign Results, in front of issue 1965's line (R2b), gone with the point (R3);
#       a point that is stopped (R4) and one that does not start (R5); the word that
#       comes back when the reason of R5 is lifted (R5b: the join with issue 1985)
#   I1  the table the stand-in leaves is one of the session's campaign (issue 1985's check)
#   R6  the product's own re-run on this road: issue 1968's point that does not start
#       (R6, R6b); J1, J2: a point that runs, held, with a second session window on the
#       same run directory (the second commit of the join J1)
#   X*  Export for Optimizer: the folder written, where the window is, the line, the word
#   N*  the ordinary trip (the autosave file writable) says nothing at the three doors
#
# The simulator's work is stood in for (ase::campaign_run, ase::campaign_rerun): what the
# points are handed and what the windows show meanwhile is what the rows read. Needs a
# display: the trip of the netlist is made only with one. Seen red on the code before the
# cure: see the receipt doc/claude/left_1915_batch/receipts/R8-W-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name ase_way_home_three_doors_1983
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
## the rows that register a stand-in simulator must not reach the user's own list
## (~/.xschem/ase_simulators): row L1 of test_ase_simchoice_1395 reads this file for it
catch {test_sim_registry_isolate}

proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc t_until {script {ms 8000}} {
    set end [expr {[clock milliseconds] + $ms}]
    while {[clock milliseconds] < $end} {
        update
        if {![catch {uplevel #0 $script} v] && $v} { return 1 }
        after 50
    }
    return 0
}
# a widget's text as the user sees it: the text when the widget is mapped, inside its own
# window and inside the screen; a word that says what is wrong otherwise
proc seen {w} {
    update idletasks
    if {![winfo exists $w] || ![winfo ismapped $w]} { return NOT-SHOWN }
    set top [winfo toplevel $w]
    set y0 [expr {[winfo rooty $w] - [winfo rooty $top]}]
    if {$y0 < 0 || $y0 + [winfo height $w] > [winfo height $top]} { return OUT-OF-ITS-WINDOW }
    if {[winfo rooty $w] < 0 || [winfo rooty $w] + [winfo height $w] > [winfo screenheight $w]} { return OFF-SCREEN }
    if {[winfo rootx $w] < 0 || [winfo rootx $w] + [winfo width $w] > [winfo screenwidth $w]} { return OFF-SCREEN }
    return [$w cget -text]
}
# the sentence's parts in a text: left on the bench; the save; the netlist was written
proc parts {t} {
    list [expr {[string first {this window is left on 'bench.sch'} $t] >= 0}] \
         [expr {[string first {File > Save first} $t] >= 0}] \
         [expr {[string first {The netlist was written, of the sheet} $t] >= 0}]
}
if {!$GUI} {
    puts "skip: C R X N the three doors on the road that ends on the bench (the trip of the netlist is made only with a display)"
} else {
    group G {
        fresh ; set ::descend_readonly 1
        set mlib [file join $scratch mlib]
        file mkdir [file join $mlib bench schematic] [file join $mlib mblk schematic] [file join $mlib mblk symbol]
        wfile [file join $mlib bench schematic bench.sch] "$head
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -30 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}
C {devices/res} 350 0 0 0 {name=RD value=9k}
C {devices/lab_pin} 350 -30 0 0 {name=l9 lab=IN}
C {devices/lab_pin} 350 30 0 0 {name=l10 lab=0}
C {mlib/mblk} 500 0 0 0 {name=x1}
C {devices/lab_pin} 460 0 0 0 {name=l5 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=l6 lab=0}"
        file copy -force [file join $scratch blk.sch] [file join $mlib mblk schematic mblk.sch]
        file copy -force [file join $scratch blk.sym] [file join $mlib mblk symbol mblk.sym]
        library_new_view mlib bench ngspice_state1 ngspice_state1
        set gkey [ase::session_key mlib bench ngspice_state1]
        ase::session_open $gkey [file normalize [xschem cellview_path mlib/bench ngspice_state1]]
        set st [ase::session_state $gkey]
        dict set st rundir [file join $scratch mrun]
        dict set st analyses {{type op enabled 1}}
        dict set st sweep {enabled 1 axes {{kind var name myres values {1k 2k}}}}
        ase::session_update $gkey $st
        ase::open_state mlib bench ngspice_state1
        update
        set ::gtop [ase::ui::window_for $gkey]
        ase::ui::design_window $gkey
        update
        set MB [file join $mlib bench schematic bench~.sch]
        set MNL [file join $scratch mrun bench.spice]
        xschem set readonly 0
        del RD
        set ::descend_readonly 1
        # the road: into the block, the bench's autosave file read-only (ro 1) or not
        proc road {ro} {
            upvar #0 MBF mb
            catch {file attributes $mb -permissions 0644}
            if {[xschem get currsch] == 0} { set r [down x1] } else { set r 1 }
            if {$ro} { file attributes $mb -permissions 0444 }
            catch {ase::ui::set_status $::gkeyv idle}
            set ::during {} ; set ::ase::left_above_note {}
            return $r
        }
        set ::MBF $MB ; set ::gkeyv $gkey
        # the simulator's work, stood in for: what the points are handed, what the windows show meanwhile
        proc meanwhile {nl} {
            update
            set ::during [list [expr {![regexp -nocase {\mRD\M} $nl] && [regexp -nocase {\mV1\M} $nl]}] \
                [parts [seen $::gtop.why]] [$::gtop.status.stat cget -text] \
                [parts [seen $::gtop.camp.note]] \
                [expr {[winfo exists $::gtop.campres.run] ? [seen $::gtop.campres.run] : {NO-TABLE}}] [at] \
                [expr {[winfo exists $::gtop.campres.btns.rerun] ? [expr {[seen $::gtop.campres.btns.rerun] ni {NOT-SHOWN OUT-OF-ITS-WINDOW OFF-SCREEN}}] : {NO-TABLE}}]]
        }
        # the index a campaign leaves, its rows built by the product's own row builder
        # (ase::campaign_index_row: every point with ITS axis values, as having run and ended
        # well) and written by its own writer, so that Campaign Results has a table and its
        # Re-run Point button. The join of issues 1983 and 1985: a row made here by hand had
        # `-` where the axis value belongs; issue 1985's check (ase::campaign_rerun_other)
        # reads those cells, found a table that is not the campaign's and refused every
        # Re-run Point of this suite before the trip of the netlist. Row I1 below holds the
        # fixture to what that check asks.
        proc leaves_index {sim state} {
            set state [ase::campaign_ticked $state]
            set rows {}
            for {set i 0} {$i < [ase::campaign_count $state]} {incr i} {
                lappend rows [ase::campaign_index_row $sim $state $i 0]
            }
            ase::campaign_index_write $sim $state $rows
        }
        rename ::ase::campaign_run ::ase::campaign_run_1983
        proc ::ase::campaign_run {sim state nl args} { meanwhile $nl ; leaves_index $sim $state ; return [dict create status done ran 2 of 2] }
        rename ::ase::campaign_rerun ::ase::campaign_rerun_1983
        # (pass 3: the point can end, be stopped, or not start: ::rerun_mode)
        set ::rerun_mode done
        proc ::ase::campaign_rerun {sim state nl idx args} {
            # (mode `product`: the product's own, nothing read first: a reading here runs the
            # event loop, and the repaint the press has queued for the point's start with it)
            if {$::rerun_mode eq {product}} { return [::ase::campaign_rerun_1983 $sim $state $nl $idx {*}$args] }
            meanwhile $nl
            switch -- $::rerun_mode {
                stopped { return [dict create status stopped ran 0 of 1 stopped {shard-0001}] }
                raise   { error "ase: point shard-0001 of the campaign did not start: its folder cannot be written" }
                own     { return [::ase::campaign_rerun_1983 $sim $state $nl $idx {*}$args] }
            }
            return [dict create status done ran 1 of 1]
        }

        set r [road 1]
        if {[file writable $MB]} {
            puts "skip: C R X the autosave file is writable although read-only (a privileged user)"
        } else {
            # --- Run Campaign, the Campaign form open
            ase::ui::campaign_dialog $gkey
            t_until [list winfo ismapped $::gtop.camp] 8000
            set res {}
            catch {set res [ase::ui::camp_run $gkey]}
            update
            check "C1 RUN CAMPAIGN from inside the block, the bench's autosave file read-only: the campaign runs, its points handed the netlist of the edited bench; the window is on the bench with the edit and its `*`" \
                [list $r [expr {[dict exists $res status] ? [dict get $res status] : $res}] [lindex $::during 0] [lindex $::during 5] \
                    [at] [has RD] [xschem get modified]] {1 done 1 {0 bench.sch} {0 bench.sch} 0 1}
            check "C2 while the points run the sentence stands over the session window's status bar, on screen, the word left at Running, and in the form's note (screen; the line; the word; the note)" \
                [list "[winfo screenwidth .]x[winfo screenheight .]" [lindex $::during 1] [lindex $::during 2] [lindex $::during 3]] \
                [list "[winfo screenwidth .]x[winfo screenheight .]" {1 1 1} {Status: Running} {1 1 1}]
            check "C3 the form's buttons are still on screen under the note, and the campaign's end has written its word and taken the line down" \
                [list [expr {[seen $::gtop.camp.btns2.run] ni {NOT-SHOWN OUT-OF-ITS-WINDOW OFF-SCREEN}}] \
                    [$::gtop.status.stat cget -text] [parts [seen $::gtop.why]]] {1 {Status: Ready} {0 0 0}}
            # --- Re-run Point, Campaign Results open, its first point selected
            catch {ase::ui::campaign_results $gkey}
            t_until [list winfo ismapped $::gtop.campres] 8000
            rename ::ase::ui::campres_selected ::ase::ui::campres_selected_1983
            proc ::ase::ui::campres_selected {key} { return 0 }
            # the join of issues 1983 and 1985: the table the stand-in left reads as a table
            # of this session's campaign to issue 1985's check, as one a campaign wrote does
            check "I1 the table the campaign's stand-in left is one of this session's campaign: its axis cells hold the campaign's values (what differs, as ase::campaign_rerun_other answers; the first row's axis cell)" \
                [list [ase::campaign_rerun_other [ase::ui::camp_sim $gkey] [ase::campaign_ticked [ase::session_state $gkey]]] \
                    [lindex [ase::campaign_index_read [ase::session_state $gkey]] 1 1]] {{} 1k}
            set r [road 1]
            set res {}
            set rc [catch {set res [ase::ui::campres_rerun $gkey]} e]
            update
            check "R1 RE-RUN POINT from inside the block, the same road: the point runs, handed the netlist of the edited bench; the window is on the bench with the edit and its `*`" \
                [list $r $rc [expr {[dict exists $res status] ? [dict get $res status] : $res}] [lindex $::during 0] [at] [has RD] [xschem get modified]] \
                {1 0 done 1 {0 bench.sch} 0 1}
            check "R2 while the point runs the sentence stands over the session window's status bar, on screen" \
                [lindex $::during 1] {1 1 1}
            # repair pass 2 (the reader's F4): where the button is, in front of issue 1965's line
            set tl [lindex $::during 4]
            check "R2b ...and its short form stands on the line above the table of Campaign Results, on screen, the way out first, in front of the line that says the point is run again; the window's Re-run Point button is still on screen (screen; the way out first; where the window is; the point's line after it; the button)" \
                [list "[winfo screenwidth .]x[winfo screenheight .]" \
                    [string match "File > Save first (autosave file not writable): the schematic window is left on 'bench.sch', not back in 'x1'. Point 1 of 2 is being run again; to stop it *" $tl] \
                    [lindex $::during 6]] \
                [list "[winfo screenwidth .]x[winfo screenheight .]" 1 1]
            check "R3 the point's end has taken the line over the status bar down, and the line above the table is the window's own again" \
                [list [parts [seen $::gtop.why]] [regexp {left on|run again} [seen $::gtop.campres.run]]] {{0 0 0} 0}
            # pass 3 (the reader's C5): a point that is stopped, and a point that does not start
            set WAYHOME "File > Save first (autosave file not writable): the schematic window is left on 'bench.sch', not back in 'x1'. Point 1 of 2 is being run again; to stop it *"
            set ::rerun_mode stopped
            set r [road 1]
            set res {}
            set rc [catch {set res [ase::ui::campres_rerun $gkey]} e]
            update
            check "R4 RE-RUN POINT, the point stopped while it ran: meanwhile the way-home words stood on the line above the table and over the status bar; after it both are down and the window is on the bench with the edit and its `*`" \
                [list $r $rc [string match $WAYHOME [lindex $::during 4]] [lindex $::during 1] \
                    [regexp {left on|run again} [seen $::gtop.campres.run]] [parts [seen $::gtop.why]] [at] [has RD] [xschem get modified]] \
                {1 0 1 {1 1 1} 0 {0 0 0} {0 bench.sch} 0 1}
            set ::rerun_mode raise
            set r [road 1]
            set res {}
            set rc [catch {set res [ase::ui::campres_rerun $gkey]} e]
            update
            set tl2 [seen $::gtop.campres.run]
            # issue 2018: the short form of the way-home words stands in front of the reason
            # there (the window changed its sheet under the press), as it stood in front of
            # the point's line; the line over the status bar keeps the reason alone
            set HOMEWORDS "File > Save first (autosave file not writable): the schematic window is left on 'bench.sch', not back in 'x1'."
            check "R5 RE-RUN POINT, the point does not start: meanwhile the way-home words stood on the line above the table and over the status bar; after it the line above the table says why the point did not start, behind the short form of the way-home words (issue 2018), and nothing of the point being run again" \
                [list $r $rc [string match $WAYHOME [lindex $::during 4]] [lindex $::during 1] \
                    [regexp {run again} $tl2] [expr {$tl2 eq "$HOMEWORDS ase: point shard-0001 of the campaign did not start: its folder cannot be written"}] [at] [has RD] [xschem get modified]] \
                {1 0 1 {1 1 1} 0 1 {0 bench.sch} 0 1}
            # the join of issues 1983 and 1985: the word under the way-home sentence is
            # `Running` (the point's), and the reason a point did not start took that
            # sentence's record over: the next entry that worked gave `Running` back
            # with nothing running
            set after5 [list [$::gtop.status.stat cget -text] [expr {[string first {did not start} [seen $::gtop.why]] >= 0}]]
            ase::ui::entry_done $gkey ; update
            set l5 [seen $::gtop.why]
            check "R5b ...and over the status bar the reason stands under Error; an entry that then works lifts it: the status word of before the press, not Running, and neither the reason nor the way-home words over the bar (word and reason after the press; word, its colour as before the press, the reason, the way-home words after the lift)" \
                [list $after5 [list [$::gtop.status.stat cget -text] \
                    [expr {[$::gtop.status.stat cget -background] eq $::ase::ui::idlebg($gkey)}] \
                    [expr {[string first {did not start} $l5] >= 0}] [parts $l5]]] \
                {{{Status: Error} 1} {{Status: Ready} 1 0 {0 0 0}}}
            # ── the join J1, its second commit: THE PRODUCT'S OWN ase::campaign_rerun ON THIS ROAD ──
            # (mode `own`: the stand-in reads what stands at the start and hands on to the product)
            # J1, J2: a point that RUNS (a stand-in simulator, held while the rows read), pressed
            # from inside the block, with a second session window on the same run directory
            # whose Campaign Results is open
            set ::TALLYF [file join $scratch simtally] ; set ::HOLDF [file join $scratch simhold]
            set RAWF [file join $scratch stub.raw]
            wfile $RAWF "Title: way-home stand-in\nDate: Sat Sep 13 00:00:00  2026\nPlotname: Operating Point\nFlags: real\nNo. Variables: 1\nNo. Points: 1\nVariables:\n\t0\tv(a)\tvoltage\nValues:\n 0\t1.000000e+00"
            file mkdir [file join $scratch simbin]
            set SIMB [file join $scratch simbin waysim]
            wfile $SIMB [string map [list @RAW@ $RAWF @TALLY@ $::TALLYF @HOLDF@ $::HOLDF] {#!/bin/sh
deck=
for a in "$@"; do
  if [ -f "$a" ]; then deck="$a"; fi
done
[ -z "$deck" ] && exit 0
echo "$deck" >> @TALLY@
out=`grep -E '^[ 	]*write[ 	]' "$deck" | head -1 | sed -e 's/^[ 	]*write[ 	][ 	]*//' -e 's/[ 	]*$//'`
case "$deck" in *shard-*)
  n=0
  while [ -f @HOLDF@ ] && [ $n -lt 600 ]; do sleep 0.1; n=`expr $n + 1`; done ;;
esac
if [ -n "$out" ]; then cat @RAW@ > "$out"; fi
exit 0}]
            file attributes $SIMB -permissions 0755
            catch {ase::sim_register way1983 $SIMB}
            set st0 [ase::session_state $gkey]
            set stj $st0 ; dict set stj sim_entry {name way1983}
            ase::session_update $gkey $stj
            library_new_view mlib bench ngspice_state2 ngspice_state2
            set gkey2 [ase::session_key mlib bench ngspice_state2]
            ase::session_open $gkey2 [file normalize [xschem cellview_path mlib/bench ngspice_state2]]
            set st2 [ase::session_state $gkey2]
            foreach k {rundir analyses sweep sim_entry} { dict set st2 $k [dict get $stj $k] }
            ase::session_update $gkey2 $st2
            ase::open_state mlib bench ngspice_state2 ; update
            set ::gtop2 [ase::ui::window_for $gkey2]
            leaves_index [ase::ui::camp_sim $gkey] [ase::session_state $gkey]
            catch {ase::ui::campaign_results $gkey2}
            t_until [list winfo ismapped $::gtop2.campres] 8000 ; update
            catch {ase::ui::campres_refresh $gkey} ; catch {ase::ui::campres_refresh $gkey2} ; update
            # the exit cell of the first point: in the index on disk, and as a table shows it
            proc exit1 {} { return [lindex [ase::campaign_index_read [ase::session_state $::gkeyv]] 1 2] }
            proc shown1 {w} {
                set xi [lsearch -exact [lindex [ase::campaign_index_read [ase::session_state $::gkeyv]] 0] exit]
                return [lindex [$w.tv item [lindex [$w.tv children {}] 0] -values] $xi]
            }
            # runs `script` once, when the stand-in simulator has been handed the point's deck
            proc when_sim {script} {
                set ::simsaw {} ; set ::sim0 [clock milliseconds]
                proc ::sim_poll {} [string map [list @S@ $script] {
                    if {$::simsaw ne {}} { return }
                    if {[file exists $::TALLYF] && [string match *shard-* [rbin $::TALLYF]]} {
                        update
                        if {[catch {apply {{} {@S@}}} v]} { set v "RAISED:$v" }
                        set ::simsaw $v ; catch {file delete $::HOLDF}
                        return
                    }
                    if {[clock milliseconds] - $::sim0 < 60000} { after 30 ::sim_poll } else { catch {file delete $::HOLDF} }
                }]
                after 30 ::sim_poll
            }
            set ::WAYHOMEV $WAYHOME ; set ::gkey2v $gkey2
            set AG2 "Point 1 of 2 is being run again in another session window ($gkey); its row reads - until the point has ended"
            set before2 [list [regexp {of 2 points ran, 0 failed} [seen $::gtop2.campres.run]] [shown1 $::gtop2.campres] [$::gtop2.status.stat cget -text]]
            set ::rerun_mode product
            set r [road 1]
            wfile $::HOLDF 1 ; catch {file delete $::TALLYF}
            when_sim {
                list [$::gtop.status.stat cget -text] [$::gtop.status.stat cget -background] [parts [seen $::gtop.why]] \
                    [string match $::WAYHOMEV [seen $::gtop.campres.run]] [shown1 $::gtop.campres] [exit1] [at] \
                    [seen $::gtop2.campres.run] [shown1 $::gtop2.campres] [parts [seen $::gtop2.why]] [$::gtop2.status.stat cget -text]
            }
            set res {}
            set rc [catch {set res [ase::ui::campres_rerun $gkey]} e]
            update
            catch {file delete $::HOLDF}
            check "J1 RE-RUN POINT from inside the block, the product's own re-run with a simulator that is held: while the simulator runs the session window reads Running on orange with the way-home sentence over its status bar, the line above its table has the way-home words in front of the point's line, the row and the index on disk read - for the point, the window is on the bench; after it Ready on green, no way-home words over the bar or above the table, the row and the index read the point's exit code, the window on the bench with the edit and its `*`" \
                [list $r $rc [expr {[dict exists $res status] ? [dict get $res status] : $res}] [lrange $::simsaw 0 6] \
                    [$::gtop.status.stat cget -text] [$::gtop.status.stat cget -background] [parts [seen $::gtop.why]] \
                    [regexp {left on|run again} [seen $::gtop.campres.run]] [shown1 $::gtop.campres] [exit1] [at] [has RD] [xschem get modified]] \
                [list 1 0 done [list {Status: Running} orange {1 1 1} 1 - - {0 bench.sch}] \
                    {Status: Ready} Green {0 0 0} 0 0 0 {0 bench.sch} 0 1]
            check "J2 ...and the second session window on the same run directory, its Campaign Results open, with no hand on it: before, the table's own line and the point's exit code; while the simulator runs, that the point is being run again in the other session window and - in its row, nothing of the way-home words over its status bar, its status word as it was; after, the table's own line and the exit code again, its status word as it was" \
                [list $before2 [lrange $::simsaw 7 10] \
                    [regexp {of 2 points ran, 0 failed} [seen $::gtop2.campres.run]] [shown1 $::gtop2.campres] [parts [seen $::gtop2.why]] [$::gtop2.status.stat cget -text]] \
                [list [list 1 0 [lindex $before2 2]] [list $AG2 - {0 0 0} [lindex $before2 2]] 1 0 {0 0 0} [lindex $before2 2]]
            # R6: issue 1968's point that does not start, pressed from inside the block: the
            # point's own folder cannot be written (its files can: J1 has just run the point,
            # so the folder holds them; with no file there the netlist's own write raises first)
            catch {destroy $::gtop2.campres}
            set S1 [file join $scratch mrun campaign shard-0001]
            file mkdir $S1 ; file attributes $S1 -permissions 0555
            set ::rerun_mode own
            set r [road 1]
            set res {}
            set rc [catch {set res [ase::ui::campres_rerun $gkey]} e]
            update
            t_until {expr {[string first {did not start} [$::gtop.campres.run cget -text]] >= 0}} 8000
            set tl6 [seen $::gtop.campres.run] ; set l6 [seen $::gtop.why]
            file attributes $S1 -permissions 0755
            check "R6 RE-RUN POINT, the point's own folder cannot be written (issue 1968's point that does not start), the product's own re-run: at its start the way-home words stood on the line above the table and over the status bar; after it the line over the status bar says why the point did not start, with the cure, and nothing of the way-home words; the line above the table says the same behind the short form of the way-home words (issue 2018), and nothing of the point being run again; the status is the table's (a point that did not start reads as failed): Error on red; the window is on the bench with the edit and its `*`" \
                [list $r $rc [expr {[dict exists $res status] ? [dict get $res status] : $res}] [string match $WAYHOME [lindex $::during 4]] [lindex $::during 1] \
                    [regexp {run again} $tl6] [string match "ase: point shard-0001 of the campaign did not start: the run directory * cannot be written: make it writable, or set another in *" $l6] \
                    [parts $l6] [expr {$tl6 eq "$HOMEWORDS $l6"}] \
                    [$::gtop.status.stat cget -text] [$::gtop.status.stat cget -background] [at] [has RD] [xschem get modified]] \
                {1 0 done 1 {1 1 1} 0 1 {0 0 0} 1 {Status: Error} red {0 bench.sch} 0 1}
            ase::ui::entry_done $gkey ; update
            set l6b [seen $::gtop.why]
            check "R6b ...an entry that then works lifts the reason: the status stays the table's Error on red (issue 1965's rule), and neither the reason nor the way-home words stand over the bar" \
                [list [$::gtop.status.stat cget -text] [$::gtop.status.stat cget -background] [expr {[string first {did not start} $l6b] >= 0}] [parts $l6b]] \
                {{Status: Error} red 0 {0 0 0}}
            catch {ase::campaign_nostart_reset $gkey}
            ase::session_update $gkey $st0
            update
            set ::rerun_mode done
            rename ::ase::ui::campres_selected {} ; rename ::ase::ui::campres_selected_1983 ::ase::ui::campres_selected
            # --- Export for Optimizer, the folder chosen
            set XD [file join $scratch mexport]
            file delete -force $XD
            rename ::tk_chooseDirectory ::tk_chooseDirectory_1983
            proc ::tk_chooseDirectory {args} { return $::XDV }
            set ::XDV $XD
            set r [road 1]
            set word0 [$::gtop.status.stat cget -text]
            set rc [catch {ase::ui::optexport $gkey} e]
            update
            rename ::tk_chooseDirectory {} ; rename ::tk_chooseDirectory_1983 ::tk_chooseDirectory
            set line [seen $::gtop.why]
            check "X1 EXPORT FOR OPTIMIZER from inside the block, the same road: the folder is written; the window is on the bench with the edit and its `*`" \
                [list $r $rc [file exists [file join $XD README.txt]] [at] [has RD] [xschem get modified]] {1 0 1 {0 bench.sch} 0 1}
            check "X2 the sentence stands over the session window's status bar, on screen, the status word as it was found (the line; the word)" \
                [list [parts $line] [expr {[$::gtop.status.stat cget -text] eq $word0}]] {{1 1 1} 1}
            puts "note: the sentence over the status bar: [string map [list $scratch <scratch>] $line]"
            file delete -force $XD
        }
        # --- the ordinary trip: the autosave file writable: the trip comes home, nothing is said
        set r [road 0]
        set res {}
        catch {set res [ase::ui::camp_run $gkey]}
        update
        check "N1 Run Campaign with the bench's autosave file writable: the trip comes home into the block, the campaign runs, no line and no note of this kind" \
            [list $r [expr {[dict exists $res status] ? [dict get $res status] : $res}] [lindex $::during 0] [lindex $::during 1] [lindex $::during 3] [at]] \
            {1 done 1 {0 0 0} {0 0 0} {1 mblk.sch}}
        rename ::ase::campaign_run {} ; rename ::ase::campaign_run_1983 ::ase::campaign_run
        rename ::ase::campaign_rerun {} ; rename ::ase::campaign_rerun_1983 ::ase::campaign_rerun
        catch {ase::ui::camp_cancel $gkey}
        catch {destroy $::gtop.camp}
        catch {destroy $::gtop.campres}
        xschem set_modify 0 ; xschem go_back 0
        catch {file attributes $MB -permissions 0644}
        xschem set_modify 0
        catch {file delete -force $MB}
        catch {ase::ui::set_status $gkey idle}
    }
}

finish
