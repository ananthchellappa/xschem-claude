# test_ase_rerun_point_bench_words_2018.tcl -- issue 2018: `Re-run Point` pressed from
# inside a block that runs no point says above the table that the schematic window was
# left on the bench (doc/claude/issues/2018-*.md; the card
# `point-that-does-not-start-from-inside-a-block-says-nothing-of-the-bench`).
#
# Run:  tests/headless/run_suites.sh test_ase_rerun_point_bench_words_2018
#
# The road of issues 1957 and 1983: the bench edited and not saved, the window one level
# down in a block, the bench's autosave file read-only. `Re-run Point` from there takes
# its netlist, of the edited bench, and the window is left on the bench. While a point
# runs the short form of the way-home words stands in front of the point's line above
# the table. A press that runs no point has no wait: the words went up and came down
# within the press, the reason took their place, and nothing in view said that the
# window had changed its sheet.
#
#   B1   a re-run that raises before its simulator starts: the short form in front of the
#        reason above the table, the reason alone over the status bar (B1b: a click on a
#        point gives the line back; an entry that works lifts the bar)
#   B2   the product's own re-run, the point's folder read-only (with the point's files
#        in it, and empty: issue 2016): the same in front of issue 1968's sentence
#   B3   the campaign's checks refuse after the netlist was written (no analysis
#        enabled): the same in front of the refusal; the cure followed lifts both lines
#   B4   pressed on the bench itself: the reason alone (no trip ended above)
#   B5   the autosave file writable (the trip comes home): the reason alone
#   F1   the Campaign form open over the line: Campaign Results is put back above it at
#        the three ends of a press that ran no point (the line is in view when it is said)
#   B6   a second session window on the same run directory shows none of it
#   B7   the cure of the point followed right after (the folder made writable, the
#        button again from inside the block): the point runs, the words in front of its
#        line meanwhile, gone when it has ended
#   B9   the fourth end: the netlist cannot be written (the run directory read-only), from
#        inside the block: the words in front of the netlist's reason, the line in view
#   B10  Run Campaign at that fourth end: the words in front of the reason in the form's note
#   B8   the way out the words name first, followed (File > Save, down again, the button):
#        the trip comes home and the reason stands alone
#
# Needs a display: the trip of the netlist is made only with one.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name ase_rerun_point_bench_words_2018
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
## a stand-in simulator is registered below: not into the user's own list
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
proc shown {w} { return [expr {[seen $w] ni {NOT-SHOWN OUT-OF-ITS-WINDOW OFF-SCREEN}}] }
# the windows that lie over the widget `w` now: those above its window in the stacking
# order whose rectangle meets the widget's; {} when nothing covers it
proc rect {w} { list [winfo rootx $w] [winfo rooty $w] [expr {[winfo rootx $w] + [winfo width $w]}] [expr {[winfo rooty $w] + [winfo height $w]}] }
proc hits {a b} { lassign $a a0 a1 a2 a3 ; lassign $b b0 b1 b2 b3 ; expr {$a0 < $b2 && $b0 < $a2 && $a1 < $b3 && $b1 < $a3} }
proc under {w} {
    update idletasks
    set st [wm stackorder .]
    set i [lsearch -exact $st [winfo toplevel $w]]
    if {$i < 0} { return NOT-STACKED }
    set o {}
    foreach t [lrange $st [expr {$i + 1}] end] { if {[hits [rect $w] [rect $t]]} { lappend o $t } }
    return $o
}
# the whole way-home sentence's parts in a text: left on the bench; the save; the netlist
proc parts {t} {
    list [expr {[string first {this window is left on 'bench.sch'} $t] >= 0}] \
         [expr {[string first {File > Save first} $t] >= 0}] \
         [expr {[string first {The netlist was written, of the sheet} $t] >= 0}]
}
if {!$GUI} {
    puts "skip: B1 B1b B2 B3 F1 B3b B4 B5 B6 B7 B9 B10 B8 Re-run Point from inside a block that runs no point (the trip of the netlist is made only with a display)"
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
        # the stand-in simulator: a point's deck is noted, and held while the file HOLDF is there
        set ::TALLYF [file join $scratch simtally] ; set ::HOLDF [file join $scratch simhold]
        set RAWF [file join $scratch stub.raw]
        wfile $RAWF "Title: bench-words stand-in\nDate: Sat Sep 13 00:00:00  2026\nPlotname: Operating Point\nFlags: real\nNo. Variables: 1\nNo. Points: 1\nVariables:\n\t0\tv(a)\tvoltage\nValues:\n 0\t1.000000e+00"
        file mkdir [file join $scratch simbin]
        set SIMB [file join $scratch simbin benchsim]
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
        catch {ase::sim_register bench2018 $SIMB}
        library_new_view mlib bench ngspice_state1 ngspice_state1
        set gkey [ase::session_key mlib bench ngspice_state1]
        ase::session_open $gkey [file normalize [xschem cellview_path mlib/bench ngspice_state1]]
        set st [ase::session_state $gkey]
        dict set st rundir [file join $scratch mrun]
        dict set st analyses {{type op enabled 1}}
        dict set st sweep {enabled 1 axes {{kind var name myres values {1k 2k}}}}
        dict set st sim_entry {name bench2018}
        ase::session_update $gkey $st
        ase::open_state mlib bench ngspice_state1
        update
        set ::gtop [ase::ui::window_for $gkey]
        ase::ui::design_window $gkey
        update
        set MB [file join $mlib bench schematic bench~.sch]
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
        # what the windows show at the start of the point's run: the line over the status
        # bar, the status word, the line above the table, where the schematic window is
        proc meanwhile {} {
            update
            set ::during [list [parts [seen $::gtop.why]] [$::gtop.status.stat cget -text] [seen $::gtop.campres.run] [at] \
                [expr {![catch {wm stackorder $::gtop.camp isabove $::gtop.campres} up] && $up}]]
        }
        # Campaign Results above the Campaign form now (1), under it (0)
        proc resfront {} { return [expr {![catch {wm stackorder $::gtop.campres isabove $::gtop.camp} up] && $up}] }
        # the table a campaign leaves, by the product's own row builder and writer
        proc leaves_index {sim state} {
            set state [ase::campaign_ticked $state]
            set rows {}
            for {set i 0} {$i < [ase::campaign_count $state]} {incr i} {
                lappend rows [ase::campaign_index_row $sim $state $i 0]
            }
            ase::campaign_index_write $sim $state $rows
        }
        set REASON "ase: point shard-0001 of the campaign did not start: its folder cannot be written"
        set ::REASONV $REASON
        rename ::ase::campaign_rerun ::ase::campaign_rerun_2018
        # raise: the re-run raises before its simulator starts; own: the product's own
        # re-run, the windows read first; product: the product's own, nothing read first
        # (a reading runs the event loop, and the repaint queued for the point's start)
        set ::rerun_mode raise
        proc ::ase::campaign_rerun {sim state nl idx args} {
            if {$::rerun_mode eq {product}} { return [::ase::campaign_rerun_2018 $sim $state $nl $idx {*}$args] }
            meanwhile
            if {$::rerun_mode eq {raise}} { error $::REASONV }
            return [::ase::campaign_rerun_2018 $sim $state $nl $idx {*}$args]
        }
        leaves_index [ase::ui::camp_sim $gkey] [ase::session_state $gkey]
        catch {ase::ui::campaign_results $gkey}
        t_until [list winfo ismapped $::gtop.campres] 8000
        # the Campaign form open, and Campaign Results placed over the form's Stop button: the
        # press then brings the form above Campaign Results, so that a live Stop is in reach
        ase::ui::campaign_dialog $gkey
        t_until [list winfo ismapped $::gtop.camp] 8000 ; update
        wm geometry $::gtop.camp +0+0 ; update
        t_until {expr {[winfo rooty $::gtop.camp.btns2.stop] > 0}} 3000
        set sx [winfo rootx $::gtop.camp.btns2.stop] ; set sy [winfo rooty $::gtop.camp.btns2.stop]
        wm geometry $::gtop.campres +[expr {max(0, $sx - 40)}]+[expr {max(0, $sy - [winfo height $::gtop.campres] + 60)}]
        t_until [list ase::ui::camp_stop_under $gkey $::gtop.campres] 5000 ; update
        set ::STOPUNDER [ase::ui::camp_stop_under $gkey $::gtop.campres]
        rename ::ase::ui::campres_selected ::ase::ui::campres_selected_2018
        proc ::ase::ui::campres_selected {key} { return 0 }
        set ::t_bg {}
        proc ::bgerror {msg} { lappend ::t_bg $msg }
        set HOMEWORDS "File > Save first (autosave file not writable): the schematic window is left on 'bench.sch', not back in 'x1'."
        set WAYHOME "$HOMEWORDS Point 1 of 2 is being run again; to stop it *"
        set SCREEN "[winfo screenwidth .]x[winfo screenheight .]"
        set RUNL $::gtop.campres.run ; set BTN $::gtop.campres.btns.rerun

        set r [road 1]
        if {[file writable $MB]} {
            puts "skip: B1 B1b B2 B3 F1 B3b B4 B5 B6 B7 B9 B10 B8 the autosave file is writable although read-only (a privileged user)"
        } else {
            # --- B1: a re-run that raises before its simulator starts
            set ::rerun_mode raise
            set res {}
            set rc [catch {set res [ase::ui::campres_rerun $gkey]} e]
            update
            set tl [seen $RUNL] ; set l [seen $::gtop.why]
            set fronts [list [list raise $::STOPUNDER [lindex $::during 4] [resfront] [under $RUNL]]]
            puts "note: screen $SCREEN; the line above the table: $tl"
            check "B1 RE-RUN POINT from inside the block, the bench's autosave file read-only, the re-run raises before its simulator starts: at its start the way-home words stood in front of the point's line above the table and over the status bar; after it the line above the table reads the short form of the way-home words in front of the reason, on screen with the button; the line over the status bar reads the reason alone, under Error; the window is on the bench with the edit and its `*` (screen; the road; raised; the words meanwhile; the line above the table; the line over the bar; the button; the status; the window)" \
                [list $SCREEN $r $rc [string match $WAYHOME [lindex $::during 2]] [lindex $::during 0] \
                    [expr {$tl eq "$HOMEWORDS $REASON"}] [expr {$l eq $REASON}] [shown $BTN] \
                    [$::gtop.status.stat cget -text] [at] [has RD] [xschem get modified]] \
                [list $SCREEN 1 0 1 {1 1 1} 1 1 1 {Status: Error} {0 bench.sch} 0 1]
            # --- B1b: a click on a point gives the line above the table back to the window;
            # an entry that works lifts the reason over the bar, to the word of before the press
            event generate $::gtop.campres.tv <<TreeviewSelect>> ; update
            set tlb [seen $RUNL]
            ase::ui::entry_done $gkey ; update
            check "B1b a click on a point gives the line above the table back to the window (no reason, no way-home words); an entry that then works lifts the reason over the status bar: Ready, not Running" \
                [list [regexp {left on|did not start} $tlb] [$::gtop.status.stat cget -text] \
                    [expr {[string first {did not start} [seen $::gtop.why]] >= 0}]] {0 {Status: Ready} 0}
            # --- B2: the product's own re-run, the point's own folder read-only: with the
            # point's files in it (issue 1968's sentence), and empty (issue 2016)
            set S1 [file join $scratch mrun campaign shard-0001]
            set b2 {}
            foreach how {files empty} {
                catch {file attributes $S1 -permissions 0755}
                file delete -force $S1 ; file mkdir $S1
                if {$how eq {files}} { wfile [file join $S1 bench.spice] "* the point's earlier netlist" }
                file attributes $S1 -permissions 0555
                set ::rerun_mode own
                set r [road 1]
                set res {}
                set rc [catch {set res [ase::ui::campres_rerun $gkey]} e]
                update
                t_until {expr {[string first {did not start} [$::gtop.campres.run cget -text]] >= 0}} 8000
                set tl2 [seen $RUNL] ; set l2 [seen $::gtop.why]
                lappend fronts [list nostart-$how [ase::ui::camp_stop_under $gkey $::gtop.campres] [lindex $::during 4] [resfront] [under $RUNL]]
                file attributes $S1 -permissions 0755
                lappend b2 [list $how $r $rc [expr {[dict exists $res status] ? [dict get $res status] : $res}] \
                    [string match $WAYHOME [lindex $::during 2]] \
                    [string match "ase: point shard-0001 of the campaign did not start: the point's folder * cannot be written: make it writable" $l2] \
                    [parts $l2] [expr {$tl2 eq "$HOMEWORDS $l2"}] [shown $BTN] \
                    [$::gtop.status.stat cget -text] [$::gtop.status.stat cget -background] [at] [has RD] [xschem get modified]]
                event generate $::gtop.campres.tv <<TreeviewSelect>> ; update
                catch {ase::campaign_nostart_reset $gkey}
            }
            check "B2 RE-RUN POINT from inside the block, the product's own re-run, the point's own folder read-only (with the point's files in it; empty): the point did not start; the line over the status bar says why with the cure and nothing of the way-home words; the line above the table reads the short form of the way-home words in front of that sentence, on screen with the button; Error on red; the window is on the bench with the edit and its `*`" \
                $b2 [list {files 1 0 done 1 1 {0 0 0} 1 1 {Status: Error} red {0 bench.sch} 0 1} \
                          {empty 1 0 done 1 1 {0 0 0} 1 1 {Status: Error} red {0 bench.sch} 0 1}]
            # --- B3: the campaign's checks refuse after the netlist was written
            set st0 [ase::session_state $gkey]
            set stn $st0 ; dict set stn analyses {{type op enabled 0}}
            ase::session_update $gkey $stn
            set REF {}
            catch {set REF [ase::ui::camp_refusal_text [lindex [ase::campaign_refusals [ase::ui::camp_sim $gkey] [ase::campaign_ticked $stn]] 0]]}
            set ::rerun_mode own
            set r [road 1]
            set res {}
            set rc [catch {set res [ase::ui::campres_rerun $gkey]} e]
            update
            set tl3 [seen $RUNL] ; set l3 [seen $::gtop.why]
            lappend fronts [list refused [ase::ui::camp_stop_under $gkey $::gtop.campres] [lindex $::during 4] [resfront] [under $RUNL]]
            check "B3 RE-RUN POINT from inside the block with no analysis enabled (the campaign's checks refuse after the netlist was written): the line over the status bar reads the refusal alone; the line above the table the short form of the way-home words in front of it, on screen with the button; the window is on the bench with the edit and its `*`" \
                [list $r $rc [expr {$REF ne {}}] [expr {[dict exists $res status] ? [dict get $res status] : $res}] \
                    [expr {$l3 eq $REF}] [expr {$tl3 eq "$HOMEWORDS $REF"}] [shown $BTN] [at] [has RD] [xschem get modified]] \
                {1 0 1 refused 1 1 1 {0 bench.sch} 0 1}
            # --- F1: the line is in view when it is said. The Campaign form is open and Campaign
            # Results lies over its Stop button, so the press brings the form above Campaign
            # Results (the Stop is live while a point runs). A press that ran no point puts
            # Campaign Results back above the form, with the reason and the way-home words
            check "F1 the Campaign form open, Campaign Results placed over its Stop button, at the three ends of a press that ran no point (the re-run raises; the point does not start, its folder with files and empty; the checks refuse): at the start of the press the form is above Campaign Results, after it Campaign Results is above the form again and no window lies over the line above the table (the end; Results over the form's Stop; the form above at the start; Results above after; the windows over the line, by their rectangles)" \
                $fronts {{raise 1 1 1 {}} {nostart-files 1 1 1 {}} {nostart-empty 1 1 1 {}} {refused 1 1 1 {}}}
            # the cure the refusal names, followed: the analysis enabled again
            ase::ui::toggle_flag $gkey analyses 0 enabled ; update
            check "B3b the analysis enabled again as the refusal says: both lines are lifted (neither the refusal nor the way-home words above the table or over the bar)" \
                [list [expr {$REF ne {} && [string first $REF [seen $RUNL]] >= 0}] [regexp {left on} [seen $RUNL]] \
                    [expr {$REF ne {} && [string first $REF [seen $::gtop.why]] >= 0}]] {0 0 0}
            ase::session_update $gkey $st0 ; update
            # --- B4: pressed on the bench itself (no trip ended above): the reason alone
            catch {ase::ui::set_status $gkey idle}
            set ::during {} ; set ::ase::left_above_note {}
            set ::rerun_mode raise
            set lvl [at]
            set rc [catch {set res [ase::ui::campres_rerun $gkey]} e]
            update
            check "B4 RE-RUN POINT pressed on the bench itself, the re-run raises: the line above the table and the line over the status bar read the reason alone (the window; the two lines)" \
                [list $lvl [expr {[seen $RUNL] eq $REASON}] [expr {[seen $::gtop.why] eq $REASON}]] {{0 bench.sch} 1 1}
            event generate $::gtop.campres.tv <<TreeviewSelect>> ; update
            # --- B5: the autosave file writable: the trip comes home, the reason alone
            set r [road 0]
            set rc [catch {set res [ase::ui::campres_rerun $gkey]} e]
            update
            check "B5 RE-RUN POINT from inside the block with the bench's autosave file writable, the re-run raises: the trip came home into the block and the line above the table reads the reason alone" \
                [list $r [expr {[seen $RUNL] eq $REASON}] [at]] {1 1 {1 mblk.sch}}
            event generate $::gtop.campres.tv <<TreeviewSelect>> ; update
            # --- B6, B7: a second session window on the same run directory, its Campaign
            # Results open; the point's folder read-only, then the cure followed
            library_new_view mlib bench ngspice_state2 ngspice_state2
            set gkey2 [ase::session_key mlib bench ngspice_state2]
            ase::session_open $gkey2 [file normalize [xschem cellview_path mlib/bench ngspice_state2]]
            set st2 [ase::session_state $gkey2]
            foreach k {rundir analyses sweep sim_entry} { dict set st2 $k [dict get $st0 $k] }
            ase::session_update $gkey2 $st2
            ase::open_state mlib bench ngspice_state2 ; update
            set ::gtop2 [ase::ui::window_for $gkey2]
            leaves_index [ase::ui::camp_sim $gkey] [ase::session_state $gkey]
            catch {ase::ui::campaign_results $gkey2}
            t_until [list winfo ismapped $::gtop2.campres] 8000 ; update
            catch {ase::ui::campres_refresh $gkey} ; catch {ase::ui::campres_refresh $gkey2} ; update
            set word2 [$::gtop2.status.stat cget -text]
            catch {file attributes $S1 -permissions 0755}
            file delete -force $S1 ; file mkdir $S1 ; file attributes $S1 -permissions 0555
            set ::rerun_mode own
            set r [road 1]
            set rc [catch {set res [ase::ui::campres_rerun $gkey]} e]
            update
            t_until {expr {[string first {did not start} [$::gtop.campres.run cget -text]] >= 0}} 8000
            set tl6 [seen $RUNL]
            check "B6 the same failure with a second session window on the same run directory, its Campaign Results open: the pressing window reads the way-home words in front of the reason; the other reads nothing of them above its table or over its status bar, and its status word is as it was" \
                [list $r [string match "$HOMEWORDS ase: point shard-0001 of the campaign did not start: *" $tl6] \
                    [regexp {left on} [seen $::gtop2.campres.run]] [parts [seen $::gtop2.why]] \
                    [expr {[$::gtop2.status.stat cget -text] eq $word2}]] {1 1 0 {0 0 0} 1}
            # --- B7: the cure of the point followed right after the failure, with the windows
            # as it left them: the folder made writable, the button again from inside the block
            file attributes $S1 -permissions 0755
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
            set ::WAYHOMEV $WAYHOME
            set ::rerun_mode product
            set r [road 1]
            wfile $::HOLDF 1 ; catch {file delete $::TALLYF}
            when_sim {
                list [$::gtop.status.stat cget -text] [parts [seen $::gtop.why]] \
                    [string match $::WAYHOMEV [seen $::gtop.campres.run]] [at] \
                    [expr {![catch {wm stackorder $::gtop.camp isabove $::gtop.campres} up] && $up}]
            }
            set res {}
            set rc [catch {set res [ase::ui::campres_rerun $gkey]} e]
            update
            catch {file delete $::HOLDF}
            check "B7 the cure of the point followed right after (its folder made writable, Re-run Point again from inside the block): the point runs; while its simulator runs the status reads Running, the way-home sentence stands over the status bar and its short form in front of the point's line above the table, and the Campaign form is above Campaign Results (its Stop is live: as before this issue); after it Ready on green, neither the reason nor the way-home words above the table or over the bar; the window is on the bench with the edit and its `*`; nothing was raised" \
                [list $r $rc [expr {[dict exists $res status] ? [dict get $res status] : $res}] $::simsaw \
                    [$::gtop.status.stat cget -text] [$::gtop.status.stat cget -background] \
                    [regexp {left on|did not start|run again} [seen $RUNL]] [parts [seen $::gtop.why]] \
                    [expr {[string first {did not start} [seen $::gtop.why]] >= 0}] [at] [has RD] [xschem get modified] $::t_bg] \
                [list 1 0 done [list {Status: Running} {1 1 1} 1 {0 bench.sch} 1] \
                    {Status: Ready} Green 0 {0 0 0} 0 {0 bench.sch} 0 1 {}]
            # --- B9: the fourth end of a press that ran no point: the netlist cannot be written
            # (the session's run directory read-only), pressed from inside the block. The trip
            # was made before the write failed: the window is on the bench. Pressed with the
            # windows as B7 left them (after a point that ran: Campaign Results above the form
            # since issue 2087, the form above it before)
            set RD9 [file join $scratch mrun]
            set r [road 1]
            file attributes $RD9 -permissions 0555
            set ::rerun_mode product
            set res {}
            set rc [catch {set res [ase::ui::campres_rerun $gkey]} e]
            update
            set tl9 [seen $RUNL] ; set l9 [seen $::gtop.why] ; set u9 [under $RUNL]
            set st9 [list [$::gtop.status.stat cget -text] [$::gtop.status.stat cget -background]]
            file attributes $RD9 -permissions 0755
            set at9 [list [at] [has RD] [xschem get modified]]
            event generate $::gtop.campres.tv <<TreeviewSelect>> ; update
            set tl9b [seen $RUNL]
            ase::ui::entry_done $gkey ; update
            check "B9 RE-RUN POINT from inside the block, the run directory read-only (the netlist cannot be written): the line over the status bar says why with the cure and nothing of the way-home words; the line above the table reads the short form of the way-home words in front of that sentence, on screen with the button, no window over it; Error on red; the window is on the bench with the edit and its `*`. A click on a point gives the line above the table back; an entry that then works lifts the reason: Ready, and neither the reason nor the way-home words over the bar" \
                [list $r $rc [string match "ase: the run directory * cannot be written: make it writable, or set another in *" $l9] [parts $l9] \
                    [expr {$tl9 eq "$HOMEWORDS $l9"}] $u9 [shown $BTN] $st9 $at9 \
                    [regexp {left on|cannot be written} $tl9b] [$::gtop.status.stat cget -text] \
                    [expr {[string first {cannot be written} [seen $::gtop.why]] >= 0}] [parts [seen $::gtop.why]]] \
                {1 0 1 {0 0 0} 1 {} 1 {{Status: Error} red} {{0 bench.sch} 0 1} 0 {Status: Ready} 0 {0 0 0}}
            # --- B10: RUN CAMPAIGN at the same end (its netlist cannot be written, pressed from
            # inside the block): the short form of the way-home words in front of the reason in
            # the Campaign form's note, where the button is; the line over the bar the reason alone
            set r [road 1]
            file attributes $RD9 -permissions 0555
            set res {}
            set rc [catch {set res [ase::ui::camp_run $gkey]} e]
            update
            set n10 [$::gtop.camp.note cget -text] ; set l10 [seen $::gtop.why]
            file attributes $RD9 -permissions 0755
            check "B10 RUN CAMPAIGN from inside the block, the run directory read-only (the netlist cannot be written): the line over the status bar says why with the cure and nothing of the way-home words; the form's note reads the short form of the way-home words in front of that sentence, the form's Run Campaign button still on screen; the window is on the bench with the edit and its `*`" \
                [list $r $rc [expr {[dict exists $res status] ? [dict get $res status] : $res}] \
                    [string match "ase: the run directory * cannot be written: make it writable, or set another in *" $l10] [parts $l10] \
                    [expr {$n10 eq "$HOMEWORDS $l10"}] [shown $::gtop.camp.btns2.run] [at] [has RD] [xschem get modified]] \
                {1 0 nonetlist 1 {0 0 0} 1 1 {0 bench.sch} 0 1}
            catch {ase::ui::door_done $gkey} ; update
            # --- B8: the way out the words name first, followed with the window as the press
            # left it (on the bench, edited): File > Save, down into the block again, the button
            catch {file attributes $MB -permissions 0644}
            set saved [catch {xschem save} sv]
            set r [down x1]
            catch {ase::ui::set_status $gkey idle}
            set ::during {} ; set ::ase::left_above_note {}
            set ::rerun_mode raise
            set rc [catch {set res [ase::ui::campres_rerun $gkey]} e]
            update
            check "B8 the way out the words name first, followed (File > Save on the bench, down into the block again, Re-run Point, the re-run raises): the trip comes home into the block, the line above the table reads the reason alone, the bench is saved (saved; the road; the line; the window; modified)" \
                [list $saved $r [expr {[seen $RUNL] eq $REASON}] [at] [xschem get modified]] {0 1 1 {1 mblk.sch} 0}
            catch {destroy $::gtop2.campres}
        }
        rename ::ase::ui::campres_selected {} ; rename ::ase::ui::campres_selected_2018 ::ase::ui::campres_selected
        rename ::ase::campaign_rerun {} ; rename ::ase::campaign_rerun_2018 ::ase::campaign_rerun
        catch {ase::campaign_nostart_reset $gkey}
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
