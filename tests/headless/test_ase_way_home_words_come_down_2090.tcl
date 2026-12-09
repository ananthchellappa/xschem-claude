# test_ase_way_home_words_come_down_2090.tcl -- issue 2090: the words `the schematic window
# is left on 'bench.sch', not back in 'x1'.` come down when the schematic window is no
# longer on the sheet they name (doc/claude/issues/2090-*.md; the card
# `way-home-words-stay-above-the-table-after-the-window-was-taken-back-down`).
#
# Run:  tests/headless/run_suites.sh test_ase_way_home_words_come_down_2090
#
# After a press from inside a block whose trip left the window on the bench, the short form
# of the way-home words stands in front of the reason: above the table of Campaign Results
# (`Re-run Point`), in the Campaign form's note (`Run Campaign`), over the status bar
# (Netlist > `Recreate`, issue 2089). With the window taken back down by hand the words
# stood on.
#
#   W2090-D2  a way down that is refused (the autosave file still read-only): the words stay
#   W2090-D3  a way down made in ANOTHER schematic window: the words stay
#   W2090-D1  the window taken back down into the block: the line above the table reads the
#             reason alone; the status word and the line over the bar are as they were
#   W2090-D6  a click on a point after that gives the line back to the table
#   W2090-D4  the same for the Campaign form's note
#   W2090-D5  the same for the line over the status bar at Netlist > Recreate; the entry
#             that then works lifts the reason
#   W2090-D7  the words written anew by a second press after the first were taken down
#             come down again at the next way down (the mark is this press's)
#   W2090-D14 the join with issues 2057 and 2058: the product's own point that did not start
#             (not the stand-in that raises): the words in front of that point's sentence,
#             and the sentence alone after the way down, word for word
#   W2090-D8  a sentence put over the words on the status bar, the way down, the sentence
#             lifted: the line given back is the reason alone
#   W2090-D9  the way into the block's symbol takes the words down
#   W2090-D13 a netlist from the bench and the same sheet loaded again leave them
#   W2090-D10 another sheet loaded into the window takes them down
#   W2090-D12 the way up from a bench that is itself a block of a sheet above takes them down
#   W2090-D11 the window they name closed: they come down
#
# Needs a display: the trip of the netlist is made only with one.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name ase_way_home_words_come_down_2090
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] campres_fixture_2087.tcl]
## a stand-in simulator is registered below: not into the user's own list
catch {test_sim_registry_isolate}

set ROWS {W2090-D2 W2090-D3 W2090-D1 W2090-D6 W2090-D4 W2090-D5 W2090-D7 W2090-D14 W2090-D8 W2090-D9 W2090-D13 W2090-D10 W2090-D12 W2090-D11}
if {!$GUI} {
    puts "skip: $ROWS the way-home words come down at a way down (the trip of the netlist is made only with a display)"
} else {
    group G {
        cr_setup
        cr_results $gkey
        ase::ui::campaign_dialog $gkey
        t_until [list winfo ismapped $::gtop.camp] 8000 ; update
        set RUNL $::gtop.campres.run ; set WHY $::gtop.why
        set W1 [xschem get current_win_path]
        # the way down the user makes after the cure the whole sentence names (the autosave
        # file made writable): 1 when the window is in the block
        proc back_down {} {
            catch {file attributes $::MBF -permissions 0644}
            set r [down x1] ; update
            return $r
        }
        set r [cr_road 1]
        if {[file writable $::MBF]} {
            puts "skip: $ROWS the autosave file is writable although read-only (a privileged user)"
        } else {
            # the press: a re-run that raises before its simulator starts
            set ::cr_mode raise
            set rc [catch {set res [ase::ui::campres_rerun $::gkey]} e]
            update
            set up0 [expr {[seen $RUNL] eq "$HOMEWORDS $REASON"}]
            set word0 [$::gtop.status.stat cget -text] ; set why0 [seen $WHY]
            # --- D2: a way down that is refused
            set rd [down x1] ; update
            check "W2090-D2 RE-RUN POINT from inside the block that ran no point (the words stand above the table), then a way down that is refused (the bench's autosave file still read-only): the window stays on the bench and the words stand (the road; the words went up; the way down's answer; the window; the line as it was)" \
                [list $r $up0 $rd [at] [expr {[seen $RUNL] eq "$HOMEWORDS $REASON"}]] {1 1 0 {0 bench.sch} 1}
            # --- D3: a way down made in another schematic window
            set TB3 [file join $scratch tb3.sch]
            file copy -force $::TB $TB3
            xschem new_schematic create_window {} $TB3 ; update
            set W2 [xschem get current_win_path]
            set rd3 [down x1] ; update
            set at3 [at]
            set l3 [seen $RUNL]
            catch {xschem set_modify 0} ; catch {xschem go_back 0}
            catch {xschem new_schematic destroy $W2 {}} ; update
            catch {xschem new_schematic switch $W1} ; update
            file delete -force $TB3
            check "W2090-D3 a way down made in another schematic window (a second window on another sheet): the words stand, they name the session's own window (another window; its way down; where it is; the line as it was; back in the first window on the bench)" \
                [list [expr {$W2 ne $W1}] $rd3 $at3 [expr {$l3 eq "$HOMEWORDS $REASON"}] [xschem get current_win_path] [at]] \
                [list 1 1 {1 blk.sch} 1 $W1 {0 bench.sch}]
            # --- D1: the window taken back down by hand
            set rd [back_down]
            check "W2090-D1 the autosave file made writable and the window taken back down into the block by hand: the line above the table reads the reason alone, on screen; the status word and the line over the status bar are as they were; nothing raised (the way down's answer; the window; the line; the status word as it was; the line over the bar as it was; the edit above is kept: not on this sheet)" \
                [list $rd [at] [expr {[seen $RUNL] eq $REASON}] [expr {[$::gtop.status.stat cget -text] eq $word0}] \
                    [expr {[seen $WHY] eq $why0}] $::t_bg] {1 {1 mblk.sch} 1 1 1 {}}
            # --- D6: a click on a point gives the line back to the table
            event generate $::gtop.campres.tv <<TreeviewSelect>> ; update
            check "W2090-D6 a click on a point after that: the line above the table is the table's own (no reason, no way-home words)" \
                [regexp {left on|did not start} [seen $RUNL]] 0
            catch {ase::ui::entry_done $::gkey} ; update
            # --- D7: a second press writes the words anew; they come down again
            set r [cr_road 1]
            set rc [catch {set res [ase::ui::campres_rerun $::gkey]} e]
            update
            set up7 [expr {[seen $RUNL] eq "$HOMEWORDS $REASON"}]
            set rd [back_down]
            check "W2090-D7 the same press again from inside the block (the words are written anew), and the window taken back down again: the words come down again (the road; the words went up; the way down; the line reads the reason alone)" \
                [list $r $up7 $rd [expr {[seen $RUNL] eq $REASON}]] {1 1 1 1}
            event generate $::gtop.campres.tv <<TreeviewSelect>> ; update
            catch {ase::ui::entry_done $::gkey} ; update
            # --- D14 (the join with issues 2057 and 2058; the card Look W4, steps 7 and 9): the
            # PRODUCT's own point that did not start (its folder read-only), not the stand-in
            # that raises. The reason is that point's sentence in the words of those issues
            # (`the point's folder ... cannot be written: make it writable`, `ase:` once);
            # the words stand in front of it and come down at the way down, word for word.
            set S14 [file join $::RUNDIR campaign shard-0001]
            file mkdir $S14 ; file attributes $S14 -permissions 0555
            if {[file writable $S14]} {
                puts "skip: W2090-D14 the product's own point that did not start (a read-only folder is writable here: a privileged user)"
            } else {
                set r [cr_road 1]
                set ::cr_mode product
                catch {file delete $::HOLDF} ; catch {file delete $::TALLYF}
                set res {}
                set rc [catch {set res [ase::ui::campres_rerun $::gkey]} e]
                update ; after 100 ; update
                set R14 "ase: point shard-0001 of the campaign did not start: the point's folder $S14 cannot be written: make it writable"
                set l14 [seen $RUNL] ; set at14 [at]
                set word14 [list [$::gtop.status.stat cget -text] [$::gtop.status.stat cget -background]]
                puts "note: D14 the line above the table after the press: $l14"
                set rd [back_down]
                puts "note: D14 the line above the table after the way down: [seen $RUNL]"
                check "W2090-D14 (the join with issues 2057 and 2058) RE-RUN POINT from inside the block on a point whose folder cannot be written, the product's own re-run: the point does not start and no simulator is started; the line above the table reads the way-home words and then that point's sentence with its one cure, `ase:` once; Error on red; the window is on the bench. The autosave file made writable and the window taken back down: the line reads that sentence alone, word for word (the road; raised; the status and exit; a simulator started; the line; the window; the status; the way down; the window; the line then)" \
                    [list $r $rc [expr {[dict exists $res status] ? [list [dict get $res status] [dict get $res exit]] : $res}] [file exists $::TALLYF] \
                        [expr {$l14 eq "$HOMEWORDS $R14"}] $at14 $word14 $rd [at] [expr {[seen $RUNL] eq $R14}] $::t_bg] \
                    {1 0 {done -1} 0 1 {0 bench.sch} {{Status: Error} red} 1 {1 mblk.sch} 1 {}}
                # the table and the folder as the rows below found them
                event generate $::gtop.campres.tv <<TreeviewSelect>> ; update
                catch {ase::ui::entry_done $::gkey} ; update
                catch {ase::campaign_nostart_reset $::gkey}
                set ::cr_mode raise
            }
            catch {file attributes $S14 -permissions 0755}
            file delete -force $S14
            cr_leaves_index $gkey ; catch {ase::ui::campres_refresh $gkey} ; update
            catch {ase::ui::set_status $::gkey idle}
            # --- D4: the Campaign form's note (Run Campaign, its netlist cannot be written)
            set r [cr_road 1]
            file attributes $::RUNDIR -permissions 0555
            set rc [catch {set res [ase::ui::camp_run $::gkey]} e]
            update
            file attributes $::RUNDIR -permissions 0755
            set l4 [seen $WHY] ; set n4 [$::gtop.camp.note cget -text]
            set rd [back_down]
            check "W2090-D4 RUN CAMPAIGN from inside the block, the run directory read-only (the form's note reads the words in front of the reason), then the window taken back down: the note reads the reason alone (the road; the note held the words; the way down; the note now; the line over the bar as it was)" \
                [list $r [expr {$l4 ne {} && $n4 eq "$HOMEWORDS $l4"}] $rd [expr {[$::gtop.camp.note cget -text] eq $l4}] [expr {[seen $WHY] eq $l4}]] {1 1 1 1 1}
            catch {ase::ui::door_done $::gkey} ; update
            # --- D5: the line over the status bar at Netlist > Recreate (issue 2089)
            set r [cr_road 1]
            file attributes $::RUNDIR -permissions 0555
            set rc [catch {set res [ase::ui::do_netlist_recreate $::gkey]} e]
            update
            file attributes $::RUNDIR -permissions 0755
            set l5 [seen $WHY]
            set rd [back_down]
            set l5b [seen $WHY] ; set word5 [$::gtop.status.stat cget -text]
            set nl {}
            set rc5 [catch {set nl [ase::ui::do_netlist_recreate $::gkey]} e]
            update
            check "W2090-D5 NETLIST > RECREATE from inside the block, the run directory read-only (the line over the status bar reads the words in front of the reason), then the window taken back down: the line reads the reason alone, still under Error; Recreate pressed again, the run directory writable: the netlist is written, the line is lifted and the status word is the one of before (the road; the line held the words; the way down; the line now is the reason alone; the word; the netlist written; the line; the word; the window)" \
                [list $r [string match "$HOMEWORDS ase: the run directory * cannot be written*" $l5] $rd \
                    [expr {$l5b ne {} && "$HOMEWORDS $l5b" eq $l5}] $word5 \
                    [expr {!$rc5 && $nl ne {} && [file exists $nl]}] [seen $WHY] [$::gtop.status.stat cget -text] [at]] \
                {1 1 1 1 {Status: Error} 1 NOT-SHOWN {Status: Ready} {1 mblk.sch}}
            # --- D8: a sentence put OVER the words on the status bar, the way down, that
            # sentence lifted: the line that is given back is the reason alone. With the
            # product's own answer about the selected row (the fixture's stand-in says row 0)
            catch {rename ::ase::ui::campres_selected ::ase::ui::campres_selected_stub ; rename ::ase::ui::campres_selected_cr ::ase::ui::campres_selected}
            set r [cr_road 1]
            file attributes $::RUNDIR -permissions 0555
            catch {ase::ui::do_netlist_recreate $::gkey} ; update
            file attributes $::RUNDIR -permissions 0755
            set l8 [seen $WHY]
            $::gtop.campres.tv selection set {} ; update
            catch {ase::ui::campres_rerun $::gkey} ; update
            set l8n [seen $WHY]
            set rd [back_down]
            set l8d [seen $WHY]
            $::gtop.campres.tv selection set 0 ; update
            t_until {expr {![string match {*select a point*} [$::gtop.why cget -text]]}} 3000
            set l8g [seen $WHY]
            check "W2090-D8 NETLIST > RECREATE from inside the block that wrote nothing (the words in front of the reason over the status bar), RE-RUN POINT with no point selected (its sentence stands over them), the window taken back down, a point selected (that sentence is lifted): the line that is given back is the reason alone, without the words (the road; the words stood; the sentence over them; the way down; the sentence still there; the line given back is the reason alone; way-home words in it; the window)" \
                [list $r [string match "$HOMEWORDS ase: the run directory * cannot be written*" $l8] [string match {*select a point*} $l8n] $rd \
                    [string match {*select a point*} $l8d] [expr {$l8g ne {} && "$HOMEWORDS $l8g" eq $l8}] [regexp {left on} $l8g] [at]] \
                {1 1 1 1 1 1 0 {1 mblk.sch}}
            catch {ase::ui::entry_done $::gkey} ; catch {ase::ui::door_done $::gkey} ; update
            catch {rename ::ase::ui::campres_selected ::ase::ui::campres_selected_cr ; rename ::ase::ui::campres_selected_stub ::ase::ui::campres_selected}
            # --- D9: the way into the block's SYMBOL
            set r [cr_road 1]
            set ::cr_mode raise
            catch {ase::ui::campres_rerun $::gkey} ; update
            set up9 [expr {[seen $RUNL] eq "$HOMEWORDS $REASON"}]
            catch {file attributes $::MBF -permissions 0644}
            xschem unselect_all ; xschem select instance [idx x1]
            set rc9 [catch {xschem descend_symbol} rs9] ; xschem unselect_all ; update
            check "W2090-D9 the words above the table, then the way into the block's SYMBOL: the window is on the symbol and the line reads the reason alone (the road; the words went up; raised; the window; the line)" \
                [list $r $up9 $rc9 [at] [expr {[seen $RUNL] eq $REASON}]] {1 1 0 {1 mblk.sym} 1}
            catch {xschem go_back} ; update
            event generate $::gtop.campres.tv <<TreeviewSelect>> ; update
            catch {ase::ui::entry_done $::gkey} ; update
            # --- D13: what does NOT take the words down: a netlist made from the bench (the
            # netlister walks through the block without a title), the same sheet loaded again
            set BENCH [file join $mlib bench schematic bench.sch]
            set r [cr_road 1]
            catch {ase::ui::campres_rerun $::gkey} ; update
            set up13 [expr {[seen $RUNL] eq "$HOMEWORDS $REASON"}]
            set nrc [catch {xschem netlist} ne] ; update
            set s13a [expr {[seen $RUNL] eq "$HOMEWORDS $REASON"}]
            catch {file attributes $::MBF -permissions 0644}
            catch {xschem set_modify 0}
            set lrc [catch {xschem load $BENCH} le] ; update
            check "W2090-D13 the words above the table, the window on the bench: a netlist made from the bench (its walk through the block writes no title) leaves the words; the SAME sheet loaded again leaves them (the road; the words went up; the netlist; the words after it; the load; the words after it; the window)" \
                [list $r $up13 $nrc $s13a $lrc [expr {[seen $RUNL] eq "$HOMEWORDS $REASON"}] [at]] {1 1 0 1 0 1 {0 bench.sch}}
            # --- D10: ANOTHER sheet loaded into the window the words name
            set TB3 [file join $scratch tb3.sch]
            file copy -force $::TB $TB3
            set lrc [catch {xschem load $TB3} le] ; update
            check "W2090-D10 another sheet loaded into the window the words name (File > Open): the line reads the reason alone (the load; the window; the line)" \
                [list $lrc [at] [expr {[seen $RUNL] eq $REASON}]] {0 {0 tb3.sch} 1}
            event generate $::gtop.campres.tv <<TreeviewSelect>> ; update
            catch {ase::ui::entry_done $::gkey} ; update
            # --- D12: the way UP where it leaves the sheet the words name: the bench is itself
            # a block of a sheet above (ttop > xb = bench > x1), the trip ends on the bench
            set BSYM [file join $mlib bench symbol bench.sym]
            file mkdir [file dirname $BSYM]
            file copy -force [file join $scratch blk.sym] $BSYM
            set TTOP [file join $scratch ttop.sch]
            wfile $TTOP "$head\nC {mlib/bench} 0 0 0 0 {name=xb}"
            catch {xschem set_modify 0}
            xschem load $TTOP ; update
            set ::descend_readonly 0
            set d1 [down xb]
            xschem set readonly 0
            del RD
            set ::descend_readonly 1
            set d2 [down x1]
            file attributes $::MBF -permissions 0444
            catch {ase::ui::set_status $::gkey idle}
            set ::ase::left_above_note {}
            catch {ase::ui::campres_rerun $::gkey} ; update
            set up12 [expr {[seen $RUNL] eq "$HOMEWORDS $REASON"}] ; set at12 [at]
            catch {xschem go_back 0} ; update
            check "W2090-D12 the bench is itself a block of a sheet above (the window two levels down in x1), RE-RUN POINT that ran no point: the trip ends on the bench, one level down, the words stand; the way UP from there: the window is on the sheet above and the line reads the reason alone (down into the bench; down into x1; the words went up; the window after the press; the window after the way up; the line)" \
                [list $d1 $d2 $up12 $at12 [at] [expr {[seen $RUNL] eq $REASON}]] {1 1 1 {1 bench.sch} {0 ttop.sch} 1}
            event generate $::gtop.campres.tv <<TreeviewSelect>> ; update
            catch {ase::ui::entry_done $::gkey} ; update
            # the bench again as the window's own sheet, with its edit
            catch {file attributes $::MBF -permissions 0644}
            catch {xschem set_modify 0}
            catch {xschem load $BENCH} ; update
            xschem set readonly 0
            del RD
            file delete -force $TB3 $TTOP $BSYM
            # --- D11 (the last row: it closes the window): the window the words name is closed
            set r [cr_road 1]
            catch {ase::ui::campres_rerun $::gkey} ; update
            set up11 [expr {[seen $RUNL] eq "$HOMEWORDS $REASON"}]
            catch {xschem set_modify 0}
            set crc [catch {xschem new_schematic destroy $W1 {}} ce] ; update
            check "W2090-D11 the words above the table, then the window they name is closed (a tab): the line reads the reason alone, it no longer names a window that is gone (the road; the words went up; the close; another window is current; the line; nothing raised)" \
                [list $r $up11 $crc [expr {[xschem get current_win_path] ne $W1}] [expr {[seen $RUNL] eq $REASON}] $::t_bg] {1 1 0 1 1 {}}
        }
        cr_teardown
    }
}

finish
