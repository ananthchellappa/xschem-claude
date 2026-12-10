# test_ase_way_home_sentence_comes_down_2127.tcl -- issue 2127: the whole way-home sentence
# over the status bar (`ase: this window is left on 'bench.sch', above the sheet you were on
# ...`, issues 1957 and 1983) comes down when the schematic window is no longer on the sheet
# it names (doc/claude/issues/2127-*.md; the card
# `whole-way-home-sentence-over-the-status-bar-outlives-a-way-down`, option `down`).
#
# Run:  tests/headless/run_suites.sh test_ase_way_home_sentence_comes_down_2127
#
# Netlist > Recreate pressed from inside a block, the bench above edited and its autosave
# file read-only: the netlist is written, the window is left on the bench and the whole
# sentence stands over the status bar beside the status word of before. With the file made
# writable and the window taken back down by hand the sentence stood on.
#
#   J2127-D1  the card: the window taken back down by hand: the sentence is down, the status
#             word and its colour are as they were, and what the notices say now stands
#   J2127-D2  a way down that is refused (the autosave file still read-only): it stays
#   J2127-D3  a way down in ANOTHER schematic window, a switch back to the first, the other
#             closed: it stays (the window it names is still on that sheet)
#   J2127-D4  pressed again after it came down: it goes up again and comes down again
#   J2127-D5  another sentence put over it, the way down, that sentence lifted: the whole
#             sentence does not come back
#   J2127-D6  said beside a run that goes on (as Netlist and Run says it): the way down takes
#             it down and the word stays `Running`
#   J2127-D7  a second session window on the same bench: its sentence comes down at the way
#             down; the first window, which reads none, is untouched
#   J2127-D8  the session window minimized at the way down: the sentence is down when the
#             window is shown again, and the window was not un-minimized
#   J2127-D11 a run first, then Recreate, then the way down: the word is Ready, not Running
#   J2127-D12 the same start, then an entry that works: the sentence stays, the word is Ready
#   J2127-D10 a netlist made from the bench (its walk through the block) leaves it
#   J2127-D9  another sheet loaded into the window the sentence names takes it down
#   J2127-D13 a campaign first (Run Campaign from inside the block), then Recreate, the way down: Ready
#   J2127-D14 a point run again first (Re-run Point from inside the block), the same: Ready
#
# Needs a display: the trip of the netlist is made only with one.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name ase_way_home_sentence_comes_down_2127
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] campres_fixture_2087.tcl]
## a stand-in simulator is registered below: not into the user's own list
catch {test_sim_registry_isolate}

set ROWS {J2127-D1 J2127-D2 J2127-D3 J2127-D4 J2127-D5 J2127-D6 J2127-D7 J2127-D8 J2127-D11 J2127-D12 J2127-D10 J2127-D9 J2127-D13 J2127-D14}
if {!$GUI} {
    puts "skip: $ROWS the whole way-home sentence comes down at a way down (the trip of the netlist is made only with a display)"
} else {
    group J {
        cr_setup
        set W1 [xschem get current_win_path]
        set HEADW "ase: this window is left on 'bench.sch', above the sheet you were on: it was not taken back down into 'x1'."
        set TAILW "The netlist was written, of the sheet as it is on screen."
        # the whole sentence, as the line over the status bar of `top` shows it now: 1 when
        # it is the way-home sentence (its first and its last words), else what is there
        proc whole {{top {}}} {
            if {$top eq {}} { set top $::gtop }
            set t [seen $top.why]
            if {[string match "$::HEADW *$::TAILW" $t]} { return 1 }
            return $t
        }
        proc word {{top {}}} {
            if {$top eq {}} { set top $::gtop }
            return [list [$top.status.stat cget -text] [$top.status.stat cget -background]]
        }
        # what the notices of the session say now, as the line shows it with nothing over it
        proc notice {key} {
            set n {}
            catch {set n [ase::ui::nocards_show $key]}
            return [expr {$n eq {} ? {NOT-SHOWN} : $n}]
        }
        # the press of the card: Netlist > Recreate from inside the block, the bench's
        # autosave file read-only, the run directory writable: {road, raised, netlist written}
        proc press {key} {
            set r [cr_road 1]
            set nl {}
            set rc [catch {set nl [ase::ui::do_netlist_recreate $key]} e]
            update
            return [list $r $rc [expr {$nl ne {} && [file exists $nl]}]]
        }
        # the way down the user makes after the cure the sentence names (the autosave file
        # made writable): 1 when the window is in the block
        proc back_down {} {
            catch {file attributes $::MBF -permissions 0644}
            set r [down x1] ; update
            return $r
        }
        set word0 [word]
        set p [press $::gkey]
        if {[file writable $::MBF]} {
            puts "skip: $ROWS the autosave file is writable although read-only (a privileged user)"
        } else {
            puts "note: the sentence as the product says it: [seen $::gtop.why]"
            set up1 [whole] ; set at1 [at] ; set word1 [word]
            # --- D2: a way down that is refused
            set rd2 [down x1] ; update
            check "J2127-D2 NETLIST > RECREATE from inside the block, the bench above edited and its autosave file read-only: the netlist is written, the window is left on the bench and the whole way-home sentence stands over the status bar, in view, beside the status word of before; a way down that is refused (the file still read-only) leaves the window on the bench and the sentence standing (the road, raised, the netlist written; the sentence; the window; the status word as before the press; the way down's answer; the window; the sentence)" \
                [list $p $up1 $at1 [expr {$word1 eq $word0}] $rd2 [at] [whole]] \
                {{1 0 1} 1 {0 bench.sch} 1 0 {0 bench.sch} 1}
            # --- D3: a way down in another schematic window; a switch to another tab and back
            set TB3 [file join $scratch tb3.sch]
            file copy -force $::TB $TB3
            xschem new_schematic create_window {} $TB3 ; update
            set W2 [xschem get current_win_path]
            set rd3 [down x1] ; update
            set at3 [at] ; set up3 [whole]
            catch {xschem set_modify 0} ; catch {xschem go_back 0}
            catch {xschem new_schematic switch $W1} ; update
            set up3b [whole] ; set at3b [at]
            catch {xschem new_schematic destroy $W2 {}} ; update
            catch {xschem new_schematic switch $W1} ; update
            file delete -force $TB3
            check "J2127-D3 another sheet opened in a SECOND schematic window and a way down made there: the sentence stands (it names the session's own window); a switch back to the first window: it stands; the second window closed: it stands, and the first window is on the bench (another window; its way down; where it is; the sentence; the sentence after the switch back; the first window; the sentence after the other window is closed; the window)" \
                [list [expr {$W2 ne $W1}] $rd3 $at3 $up3 $up3b $at3b [whole] [xschem get current_win_path] [at]] \
                [list 1 1 {1 blk.sch} 1 1 {0 bench.sch} 1 $W1 {0 bench.sch}]
            # --- D1: the card
            set want [notice $::gkey]
            set rd1 [back_down]
            puts "note: D1 the line over the bar after the way down: [seen $::gtop.why]"
            check "J2127-D1 the autosave file made writable and the window taken back down into the block by hand: the whole way-home sentence is DOWN; the line reads what the session's notices say now (or nothing); the status word and its colour are as they were; nothing raised an error (the way down's answer; the window; way-home words over the bar; the line is the notices' own; the status word as it was; errors)" \
                [list $rd1 [at] [regexp {left on} [seen $::gtop.why]] [expr {[seen $::gtop.why] eq $want}] [expr {[word] eq $word1}] $::t_bg] \
                {1 {1 mblk.sch} 0 1 1 {}}
            # --- D4: pressed again: up again, down again
            set p4 [press $::gkey]
            set up4 [whole]
            set rd4 [back_down]
            check "J2127-D4 the same press again from inside the block (the file read-only again): the sentence goes up again; the window taken back down again: it comes down again (the road, raised, the netlist; the sentence; the way down; way-home words over the bar)" \
                [list $p4 $up4 $rd4 [regexp {left on} [seen $::gtop.why]]] {{1 0 1} 1 1 0}
            # --- D5: another sentence OVER it, the way down, that sentence lifted
            set p5 [press $::gkey]
            set OTHER5 "ase: a sentence of another entry of the session window, said over the way-home sentence"
            catch {ase::ui::entry_refused $::gkey $OTHER5} ; update
            set l5a [seen $::gtop.why]
            set rd5 [back_down]
            set l5b [seen $::gtop.why]
            catch {ase::ui::entry_done $::gkey} ; update
            check "J2127-D5 the sentence stands, another entry's sentence is said over it, the window is taken back down (that other sentence still stands), and that entry then works (its sentence is lifted): the way-home sentence does NOT come back (the road, raised, the netlist; the other sentence over it; the way down; the other sentence still there; way-home words over the bar after its lift)" \
                [list $p5 [expr {$l5a eq $OTHER5}] $rd5 [expr {$l5b eq $OTHER5}] [regexp {left on} [seen $::gtop.why]]] \
                {{1 0 1} 1 1 1 0}
            # --- D6: said beside a run that goes on (ase::ui::left_above_said with `run` 1, as
            # Netlist and Run, Run Campaign and Re-run Point say it): the word is the run's
            set p6 [press $::gkey]
            set S6 [$::gtop.why cget -text]
            catch {ase::ui::set_status $::gkey running} ; update
            set ::ase::left_above_note $S6
            catch {ase::ui::left_above_said $::gkey 1} ; update
            set up6 [whole] ; set word6 [word]
            set rd6 [back_down]
            check "J2127-D6 the sentence said beside a run that goes on (the status word reads Running on orange): the window taken back down: the sentence is down and the word still reads Running on orange (the sentence; the word; the way down; way-home words over the bar; the word)" \
                [list $up6 $word6 $rd6 [regexp {left on} [seen $::gtop.why]] [word]] \
                {1 {{Status: Running} orange} 1 0 {{Status: Running} orange}}
            catch {ase::ui::set_status $::gkey idle} ; update
            # --- D7: a second session window on the same bench
            set RUN2 [file join $scratch mrun2] ; file mkdir $RUN2
            set key2 [cr_session ngspice_state2 $RUN2]
            set top2 [ase::ui::window_for $key2]
            set p7 [press $key2]
            set up7 [whole $top2] ; set first7 [seen $::gtop.why] ; set fword7 [word]
            set rd7 [back_down]
            check "J2127-D7 a SECOND session window on the same bench presses Netlist > Recreate from inside the block: its sentence stands, the first session window reads none; the window taken back down: the second's sentence is down, and the first window's line and status word are as they were (the road, raised, the netlist; the second's sentence; the first's line has way-home words; the way down; way-home words in the second; the first's line as it was; its word as it was)" \
                [list $p7 $up7 [regexp {left on} $first7] $rd7 [regexp {left on} [seen $top2.why]] [expr {[seen $::gtop.why] eq $first7}] [expr {[word] eq $fword7}]] \
                {{1 0 1} 1 0 1 0 1 1}
            # --- D8: the session window minimized at the way down
            set p8 [press $key2]
            set up8 [whole $top2]
            wm iconify $top2 ; update
            t_until [list expr "\[wm state $top2\] eq {iconic}"] 5000
            set st8 [wm state $top2]
            set rd8 [back_down]
            set st8b [wm state $top2]
            wm deiconify $top2 ; update
            t_until [list winfo ismapped $top2] 5000 ; update
            check "J2127-D8 the sentence stands in the second session window, that window is minimized, and the window is taken back down: the session window stays minimized; shown again, it reads no way-home sentence (the road, raised, the netlist; the sentence; minimized; the way down; still minimized; way-home words when shown again)" \
                [list $p8 $up8 $st8 $rd8 $st8b [regexp {left on} [seen $top2.why]]] \
                {{1 0 1} 1 iconic 1 iconic 0}
            catch {ase::ui::close $key2} ; update
            # --- D11 (repair pass 1): A RUN FIRST. Netlist and Run from inside the block says the
            # sentence beside the run and the run's end takes it down; the window is taken back
            # down; Netlist > Recreate from inside says the SAME sentence; the window is taken
            # back down: the status word is the present one, no `Running` of the run that ended
            proc runwait {key} {
                for {set i 0} {$i < 100} {incr i} {
                    update ; after 100 ; update
                    if {[catch {ase::ui::run_busy $key} b] || $b eq {}} { if {![string match *Running* [lindex [word] 0]]} break }
                }
            }
            set r11 [cr_road 1]
            set rc11 [catch {ase::ui::do_run $::gkey} e11] ; update
            runwait $::gkey
            set w11a [lindex [word] 0] ; set at11a [at]
            set d11a [back_down]
            set p11 [press $::gkey]
            set up11 [whole] ; set w11b [lindex [word] 0]
            set d11b [back_down]
            check "J2127-D11 a run first: Netlist and Run from inside the block (the sentence beside the run; the run ends and its end takes the line down), the window taken back down, Netlist > Recreate from inside the block (the same sentence, over Ready), the window taken back down: the sentence is down and the status word reads Ready, with no run going (the road; raised; the window after the run; the word after the run; the way down; the press; the sentence; the word beside it; the way down; way-home words over the bar; the WORD; a run going)" \
                [list $r11 $rc11 $at11a $w11a $d11a $p11 $up11 $w11b $d11b [regexp {left on} [seen $::gtop.why]] [lindex [word] 0] [ase::ui::run_busy $::gkey]] \
                {1 0 {0 bench.sch} {Status: Ready} 1 {1 0 1} 1 {Status: Ready} 1 0 {Status: Ready} {}}
            # --- D12: the older road to the same word: after a run that said the sentence and
            # ended, Recreate says it again and an entry of the session window then WORKS
            # (ase::ui::entry_done): it touches nothing that is not its own
            set r12 [cr_road 1]
            set rc12 [catch {ase::ui::do_run $::gkey} e12] ; update
            runwait $::gkey
            catch {file attributes $::MBF -permissions 0644} ; down x1 ; update
            set p12 [press $::gkey]
            set up12 [whole]
            catch {ase::ui::entry_done $::gkey} ; update
            check "J2127-D12 the same start (a run from inside the block that ended, the way down, Netlist > Recreate from inside: the sentence over Ready), then an entry of the session window that works (ase::ui::entry_done): the sentence is the door's and stays, the status word reads Ready, the window is on the bench (raised; the press; the sentence; the sentence after the entry; the WORD; the window)" \
                [list $rc12 $p12 $up12 [whole] [lindex [word] 0] [at]] {0 {1 0 1} 1 1 {Status: Ready} {0 bench.sch}}
            # --- D10: what does NOT take it down: a netlist made from the bench. The netlister
            # walks through the block and writes no title, and the notices that are asked
            # again at a netlist (issue 2126) are another matter: this sentence is no notice
            set p10 [press $::gkey]
            set up10 [whole]
            set nrc10 [catch {xschem netlist} ne] ; update ; after 150 ; update
            check "J2127-D10 the sentence stands and a netlist is made from the bench (the netlister walks through the block and writes no title; the session's notices that stand are asked again there, issue 2126): the sentence STANDS and the window is on the bench (the road, raised, the netlist; the sentence; the netlist command raised; the sentence after it; the window)" \
                [list $p10 $up10 $nrc10 [whole] [at]] {{1 0 1} 1 0 1 {0 bench.sch}}
            # --- D9: another sheet loaded into the window the sentence names
            set p9 [press $::gkey]
            set up9 [whole]
            set TB3 [file join $scratch tb3.sch]
            file copy -force $::TB $TB3
            catch {file attributes $::MBF -permissions 0644}
            catch {xschem set_modify 0}
            set lrc [catch {xschem load $TB3} le] ; update
            check "J2127-D9 the sentence stands, and another sheet is loaded into the window it names (File > Open): the sentence is down (the road, raised, the netlist; the sentence; the load; the window; way-home words over the bar)" \
                [list $p9 $up9 $lrc [at] [regexp {left on} [seen $::gtop.why]]] {{1 0 1} 1 0 {0 tb3.sch} 0}
            # the bench again as the window's own sheet
            set BENCH [file join $mlib bench schematic bench.sch]
            catch {xschem set_modify 0}
            catch {xschem load $BENCH} ; update
            file delete -force $TB3
            # --- D13, D14 (the last pass): THE SAME SENTENCE SAID BESIDE A CAMPAIGN, AND BESIDE A
            # POINT RUN AGAIN, each to its end; the way down; Netlist > Recreate from inside the
            # block says it again; the way down: the status word is the present one
            xschem set readonly 0
            del RD
            cr_results $::gkey
            ase::ui::campaign_dialog $::gkey ; update
            foreach {row door} {D13 camp_run D14 campres_rerun} {
                catch {ase::ui::set_status $::gkey idle} ; update
                set r13 [cr_road 1]
                set rc13 [catch {ase::ui::$door $::gkey} e13] ; update
                for {set i 0} {$i < 60} {incr i} { update ; after 100 ; update ; if {![string match *Running* [lindex [word] 0]]} break }
                set a13 [at] ; set w13 [lindex [word] 0]
                set d13 [back_down]
                set p13 [press $::gkey]
                set up13 [whole] ; set w13b [lindex [word] 0]
                set d13b [back_down]
                set got($row) [list $r13 $rc13 $a13 $w13 $d13 $p13 $up13 $w13b $d13b [regexp {left on} [seen $::gtop.why]] [lindex [word] 0] [ase::ui::status_resting $::gkey]]
            }
            check "J2127-D13 a campaign first: Run Campaign from inside the block (two points; the sentence beside the campaign) to its end, the window taken back down, Netlist > Recreate from inside the block (the same sentence, over Ready), the window taken back down: the sentence is down and the status word reads Ready, with nothing running (the road; raised; the window after the campaign; the word after it; the way down; the press; the sentence; the word beside it; the way down; way-home words over the bar; the WORD; what the session runs)" \
                $got(D13) {1 0 {0 bench.sch} {Status: Ready} 1 {1 0 1} 1 {Status: Ready} 1 0 {Status: Ready} idle}
            check "J2127-D14 a point run again first: Re-run Point from inside the block to its end, the window taken back down, Netlist > Recreate from inside the block, the window taken back down: the sentence is down and the status word reads Ready, with nothing running (the road; raised; the window after the point; the word after it; the way down; the press; the sentence; the word beside it; the way down; way-home words over the bar; the WORD; what the session runs)" \
                $got(D14) {1 0 {0 bench.sch} {Status: Ready} 1 {1 0 1} 1 {Status: Ready} 1 0 {Status: Ready} idle}
        }
        cr_teardown
    }
}

finish
