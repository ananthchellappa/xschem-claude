# test_short_form_at_rerun_point_and_campaign_2275.tcl -- issue 2275: the short form about a
# selected result out of reach (issue 2236), DRIVEN at the two doors no row drove:
# `Re-run Point` of Campaign Results and `Run Campaign`.
#
# Run:  tests/headless/run_suites.sh test_short_form_at_rerun_point_and_campaign_2275
#       (and with --logdir; with --nogui it prints one `skip:` line and its two end rows)
#
# WHAT IS HELD. A saved result is selected and its folder is out of reach; a door that reads
# has read the last run in its place, said its line in the Command window and put the short
# form `Selected result not read; see the Command window` over the ASE-L window's status bar
# (ase::ui::viewaway_note: the mark and its short form; rows W2236-1 to W2236-5 of
# test_sel_away_short_form_2236 reach that state by each reading door). Then:
#   J2275-R1  `Re-run Point` on a row of Campaign Results. A point run again reads nothing
#             and leaves the selection where it is, so what the short form says is still
#             true: it stands while the point runs (the status word Running), and after the
#             point, when the status word has taken every line over the bar, it is over the
#             bar again (ase::ui::campres_rerun asks the mark right after its status word).
#             Until this row that call was read in the proc's body only (row W2236-6 of
#             test_sel_away_short_form_2236, which says so).
#   J2275-C1  `Run Campaign`. The launch, once committed, puts the selection back on the
#             last run (ase::result_view_reset) and makes the status word Running
#             (ase::ui::set_status, which puts the short form up again where the mark still
#             stands). Read WHILE the stand-in simulator holds the first point: the
#             selection is the last run, the mark is gone and no short form stands or is on
#             record; the same after the campaign. The row is red when the reset is taken
#             out of ase::ui::camp_run (the short form then stands through the campaign).
#             WHAT IT DOES NOT SEE: the ORDER of the two calls. With the status word
#             written first and the reset after it (turned in memory) the row reads the
#             same at both moments: something that repaints asks the mark again
#             (ase::ui::viewaway_is), finds the selection changed and takes the short form
#             down. Issue 2275 records it.
#   J2275-B1  no background error in either
#
# HOW THE STATE IS MADE HERE: the selection is noted on a results file of a folder that is
# not there (ase::result_sel_note) and the mark is set by its own call
# (ase::ui::viewaway_note 1), which is what ase::ui::sel_away_say does behind every reading
# door once the last run was read in the selection's place. No viewer is opened: the
# Waveforms window's row is rows W2236-1 to W2236-6's.
#
# Needs a display (the session window, Campaign Results, the Campaign form).
source [file join [file dirname [info script]] scratch.tcl]
set suite_name short_form_at_rerun_point_and_campaign_2275
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] campres_fixture_2087.tcl]
## a stand-in simulator is registered by the fixture: not into the user's own list
catch {test_sim_registry_isolate}

set SHORT "Selected result not read; see the Command window"
set ROWS {J2275-R1 J2275-C1 J2275-B1}
if {!$GUI} {
    puts "skip: $ROWS the short form about a selected result out of reach at Re-run Point and at Run Campaign (windows: only with a display)"
} else {
    group J2275 {
        cr_setup
        cr_results $gkey
        set ::AWAYF [file join $scratch away_saved tranres bench_ase.raw]
        ## A FILE OF THE STAND-IN SIMULATOR IS REMOVED ONLY BY ITS OWN NAME UNDER THE SUITE'S SCRATCH
        ## FOLDER: a name that is empty, or that is not one of the fixture's two files there, is
        ## refused (a delete by a name worked out elsewhere must not be able to reach another place).
        proc j_rm {f} {
            set d [file normalize $::scratch]
            if {$f eq {} || $::scratch eq {} || [lsearch -exact {simtally simhold} [file tail $f]] < 0
                || [file normalize $f] ne [file join $d [file tail $f]] || ![file isfile $f]} { return 0 }
            file delete $f
            return 1
        }
        ## the status word; the line over the status bar; the short form on record
        proc j_word {} { return [$::gtop.status.stat cget -text] }
        proc j_why {} { update ; return [ase::ui::status_why_up $::gkey] }
        proc j_rec {} {
            if {![info exists ::ase::ui::plotwhy($::gkey)]} { return {} }
            return $::ase::ui::plotwhy($::gkey)
        }
        ## what the selection names: {} for the last run, `saved` for the result out of reach
        proc j_sel {} {
            set s [lindex [ase::result_sel_get $::gkey] 1]
            return [expr {$s eq {} ? {} : ($s eq [file normalize $::AWAYF] ? {saved} : $s)}]
        }
        ## the state a reading door leaves when the selected result is out of reach
        proc j_mark_up {} {
            ase::result_sel_note $::gkey $::AWAYF
            ase::ui::viewaway_note $::gkey 1
            update
        }
        check "J2275-F the fixture: the product's words of the short form are the ones this suite reads" \
            "[ase::ui::viewaway_short_words]; see the Command window" $SHORT

        # --- R1: Re-run Point --------------------------------------------------------
        j_mark_up
        set up [list [j_why] [j_rec] [j_sel] [ase::ui::viewaway_is $gkey]]
        wfile $::HOLDF 1 ; j_rm $::TALLYF
        cr_when_sim { return [list [j_word] [j_why] [j_rec] [j_sel]] }
        set res {}
        set rc [catch {set res [ase::ui::campres_rerun $gkey]} e]
        update
        j_rm $::HOLDF
        set how [expr {$rc ? "RAISED:$e" : ([dict exists $res status] ? [dict get $res status] : $res)}]
        set after [list [j_word] [j_why] [j_rec] [j_sel] [ase::ui::viewaway_is $gkey]]
        puts "note: J2275-R1 while the point ran: $::simsaw"
        puts "note: J2275-R1 after the point: $after"
        check "J2275-R1 A SAVED RESULT SELECTED AND OUT OF REACH, ITS SHORT FORM OVER THE STATUS BAR, THEN Re-run Point ON A ROW OF CAMPAIGN RESULTS: the point runs and ends well; while the stand-in simulator holds it the status word is Running and the short form stands over the bar; after it the word is Ready and the short form is OVER THE BAR AGAIN, on record, the selection and the mark where they were ({the line; the record; the selection; the mark} before; how the point ended; {the word; the line; the record; the selection} while it ran; {the word; the line; the record; the selection; the mark} after)" \
            [list $up $how $::simsaw $after] \
            [list [list $SHORT $SHORT saved 1] done [list {Status: Running} $SHORT $SHORT saved] [list {Status: Ready} $SHORT $SHORT saved 1]]

        # --- C1: Run Campaign --------------------------------------------------------
        j_mark_up
        set up [list [j_why] [j_rec] [j_sel] [ase::ui::viewaway_is $gkey]]
        ase::ui::campaign_dialog $gkey
        t_until [list winfo ismapped $::gtop.camp] 8000 ; update
        wfile $::HOLDF 1 ; j_rm $::TALLYF
        ## the line and the record are read BEFORE the mark is asked: asking the mark
        ## (ase::ui::viewaway_is) takes a short form down that speaks of a selection gone
        cr_when_sim { set o [list [j_word] [j_why] [j_rec] [j_sel]] ; lappend o [ase::ui::viewaway_is $::gkey] ; return $o }
        set res {}
        set rc [catch {set res [ase::ui::camp_run $gkey]} e]
        update
        j_rm $::HOLDF
        set how [expr {$rc ? "RAISED:$e" : ([dict exists $res status] ? [dict get $res status] : $res)}]
        set after [list [j_why] [j_rec] [j_sel]]
        lappend after [ase::ui::viewaway_is $gkey]
        puts "note: J2275-C1 while the first point ran: $::simsaw"
        puts "note: J2275-C1 after the campaign: $after"
        check "J2275-C1 THE SAME STATE, THEN Run Campaign: the launch puts the selection back on the last run, and the short form goes with the mark: read while the stand-in simulator holds the first point, the word is Running, no short form stands over the bar or is on record, the selection is the last run and the mark is gone; the same after the campaign ({the line; the record; the selection; the mark} before; how the campaign ended; {the word; the line; the record; the selection; the mark} while the first point ran; {the line; the record; the selection; the mark} after)" \
            [list $up $how $::simsaw $after] \
            [list [list $SHORT $SHORT saved 1] done [list {Status: Running} {} {} {} 0] [list {} {} {} 0]]

        check "J2275-B1 no background error at either door" $::t_bg {}
        catch {ase::result_sel_note $gkey {}}
        catch {ase::ui::viewaway_note $gkey 0}
        cr_teardown
    }
}

finish
