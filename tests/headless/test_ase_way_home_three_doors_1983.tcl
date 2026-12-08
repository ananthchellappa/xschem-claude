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
#       a point that is stopped (R4) and one that does not start (R5)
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
        # the index a campaign leaves, written with the product's own writer (two points that
        # ran), so that Campaign Results has a table and its Re-run Point button
        proc leaves_index {sim state} {
            set hdr [ase::campaign_index_header $sim $state]
            set rows {}
            foreach k {1 2} {
                set r {} ; set i 0
                foreach c $hdr { lappend r [expr {$i == 0 ? "shard-000$k" : ($c eq {exit} ? 0 : {-})}] ; incr i }
                lappend rows $r
            }
            ase::campaign_index_write $sim $state $rows
        }
        rename ::ase::campaign_run ::ase::campaign_run_1983
        proc ::ase::campaign_run {sim state nl args} { meanwhile $nl ; leaves_index $sim $state ; return [dict create status done ran 2 of 2] }
        rename ::ase::campaign_rerun ::ase::campaign_rerun_1983
        # (pass 3: the point can end, be stopped, or not start: ::rerun_mode)
        set ::rerun_mode done
        proc ::ase::campaign_rerun {sim state nl idx args} {
            meanwhile $nl
            switch -- $::rerun_mode {
                stopped { return [dict create status stopped ran 0 of 1 stopped {shard-0001}] }
                raise   { error "ase: point shard-0001 of the campaign did not start: its folder cannot be written" }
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
            check "R5 RE-RUN POINT, the point does not start: meanwhile the way-home words stood on the line above the table and over the status bar; after it the line above the table says why the point did not start, and nothing of the way-home words or of the point being run again" \
                [list $r $rc [string match $WAYHOME [lindex $::during 4]] [lindex $::during 1] \
                    [regexp {left on|run again} $tl2] [expr {[string first {did not start} $tl2] >= 0}] [at] [has RD] [xschem get modified]] \
                {1 0 1 {1 1 1} 0 1 {0 bench.sch} 0 1}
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
