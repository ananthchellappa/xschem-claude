# test_ase_campres_other_window_after_campaign_2088.tcl -- issue 2088: after `Run Campaign`
# every session window on that run directory paints its Campaign Results anew, as after
# `Re-run Point` (doc/claude/issues/2088-*.md; the card
# `campaign-results-of-another-session-window-is-not-painted-anew-after-run-campaign`).
#
# Run:  tests/headless/run_suites.sh test_ase_campres_other_window_after_campaign_2088
#
# Two session windows on one run directory, each with its Campaign Results open, and a
# third session window on another run directory. `Run Campaign` in the first: the table
# of the second window went on showing the campaign before.
#
#   W2088-P1  the second window's table is the file's after the campaign (the rows read
#             here from index.tsv, not by the product), as the pressing window's is, and
#             its line counts that table
#   W2088-P2  the third window, on another run directory, keeps its own table and line
#   W2088-P3  the second window's Campaign Results minimized: painted, still minimized;
#             nothing of the second or third window was raised (the stacking order of
#             the other windows is as it was)
#   W2088-P4  the second window's Campaign Results closed before the campaign: it is not
#             opened by the campaign
#   W2088-P5  the second session window closed while the campaign runs: nothing raised,
#             no window of it afterwards
#   W2088-P6  the row selected in the second window's table is still selected after the
#             repaint (the product's own proc, not the fixture's stand-in)
#   W2088-P7  the second window's Campaign Results shows no table yet and is minimized: it gets
#             the table in the window that is there (still minimized, the same window, the
#             stacking order and the keyboard as before; brought back it shows the file's rows)
#   W2088-P8  the same, not minimized, under the form: the same window with the table, its
#             place, the order and the keyboard as before
#   W2088-P10 the window painted in place works as one built the usual way: its selection, a
#             second campaign, its Close
#   W2088-P9  the same door at Re-run Point
#   W2088-P11 the pressing window's own Campaign Results without a table gets it in place too
#   W2088-P12 the join with issues 2068 and 2056: while a run of the session is under way,
#             Run Campaign and Re-run Point refuse in their first arms with issue 2068's
#             raise; no window is repainted or raised behind them and the table's file is
#             byte for byte what it was
#
# Needs a display (windows); rows P3 and P7 need a window manager too (they minimize a window).
source [file join [file dirname [info script]] scratch.tcl]
set suite_name ase_campres_other_window_after_campaign_2088
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] campres_fixture_2087.tcl]
## a stand-in simulator is registered below: not into the user's own list
catch {test_sim_registry_isolate}

set ROWS {W2088-P1 W2088-P2 W2088-P3 W2088-P4 W2088-P5 W2088-P6 W2088-P7 W2088-P8 W2088-P10 W2088-P9 W2088-P11 W2088-P12}
if {!$GUI} {
    puts "skip: $ROWS the other session windows' Campaign Results after Run Campaign (windows: only with a display)"
} else {
    group G {
        cr_setup
        set RUN2 [file join $scratch mrun2]
        set gkey2 [cr_session ngspice_state2 $::RUNDIR]
        set gkey3 [cr_session ngspice_state3 $RUN2]
        set top2 [ase::ui::window_for $gkey2] ; set top3 [ase::ui::window_for $gkey3]
        cr_results $gkey ; cr_results $gkey2 ; cr_results $gkey3
        ase::ui::campaign_dialog $gkey
        t_until [list winfo ismapped $::gtop.camp] 8000 ; update
        puts "note: window manager [cr_wm]; screen $SCREEN"
        # the campaign of the first window, its first point not started (its folder cannot
        # be written), so that the table on disk differs from the one in view
        set S1 [file join $::RUNDIR campaign shard-0001]
        proc campaign {} {
            upvar #0 S1 s1
            catch {file attributes $s1 -permissions 0755}
            file delete -force $s1 ; file mkdir $s1 ; file attributes $s1 -permissions 0555
            catch {file delete $::HOLDF}
            set res {}
            set rc [catch {set res [ase::ui::camp_run $::gkey]} e]
            update
            catch {file attributes $s1 -permissions 0755}
            return [list $rc [expr {[dict exists $res status] ? [dict get $res status] : $res}]]
        }
        if {![file writable [file dirname $S1]]} { file mkdir [file dirname $S1] }
        file mkdir $S1 ; file attributes $S1 -permissions 0555
        if {[file writable $S1]} {
            puts "skip: $ROWS a read-only folder is writable here (a privileged user)"
            file attributes $S1 -permissions 0755
        } else {
            file attributes $S1 -permissions 0755
            set l2_0 [seen $top2.campres.run] ; set r2_0 [cr_shown_rows $top2]
            set l3_0 [seen $top3.campres.run] ; set r3_0 [cr_shown_rows $top3]
            set d3_0 [cr_disk_rows $RUN2]
            # --- P1, P2 (P6: the second row is selected in the second window first)
            catch {$top2.campres.tv selection set 1} ; update
            set c [campaign]
            set disk [cr_disk_rows $::RUNDIR]
            set l1 [seen $::gtop.campres.run] ; set l2 [seen $top2.campres.run]
            puts "note: before the campaign the second window's line read: $l2_0"
            puts "note: after it the first window's line reads: $l1"
            puts "note: after it the second window's line reads: $l2"
            check "W2088-P1 RUN CAMPAIGN in the first session window, its first point not started (the point's folder read-only): the Campaign Results of the second session window on the same run directory shows the rows of the table's file as it is on disk now (read here from index.tsv), and its line above the table counts that table, no longer the campaign before; the pressing window's own line says why the point did not start (the campaign; the file has two rows; the second window's rows are the file's; the first window's too; the second window's line changed; it counts the table; the first window's line is the reason)" \
                [list $c [llength $disk] [expr {[cr_shown_rows $top2] eq $disk}] [expr {[cr_shown_rows $::gtop] eq $disk}] \
                    [expr {$l2 ne $l2_0}] [regexp {1 of 2 points ran, 1 failed} $l2] [regexp {did not start} $l1] $::t_bg] \
                {{0 done} 2 1 1 1 1 1 {}}
            check "W2088-P2 the third session window, on another run directory: its Campaign Results keeps its own table and line, and its file is untouched (the line as before; the rows as before; the rows are its own file's; that file as before)" \
                [list [expr {[seen $top3.campres.run] eq $l3_0}] [expr {[cr_shown_rows $top3] eq $r3_0}] \
                    [expr {[cr_shown_rows $top3] eq [cr_disk_rows $RUN2]}] [expr {[cr_disk_rows $RUN2] eq $d3_0}]] {1 1 1 1}
            # the selection of the other window's table, asked of the product's own proc (the
            # fixture's stand-in answers row 0 for every window)
            check "W2088-P6 the second row was selected in the second window's table before the campaign: it is still the selected row after the repaint (the product's own answer; the table's own selection)" \
                [list [::ase::ui::campres_selected_cr $gkey2] [$top2.campres.tv selection]] {1 1}
            # --- P3: the second window's Campaign Results minimized; the table of two points
            # that ran is put back first, in the file and in the windows
            if {[cr_wm] eq {}} {
                puts "skip: W2088-P3 the second window's Campaign Results minimized (no window manager is live: a window is minimized by the window manager)"
            } else {
            cr_leaves_index $gkey
            catch {ase::ui::campres_refresh $gkey} ; catch {ase::ui::campres_refresh $gkey2} ; update
            set l2_1 [$top2.campres.run cget -text]
            wm iconify $top2.campres ; update
            t_until {expr {[wm state $::top2.campres] eq {iconic}}} 3000
            set others {}
            foreach w [wm stackorder .] { if {[string match $top2* $w] || [string match $top3* $w]} { lappend others $w } }
            set c [campaign]
            set disk [cr_disk_rows $::RUNDIR]
            set others2 {}
            foreach w [wm stackorder .] { if {[string match $top2* $w] || [string match $top3* $w]} { lappend others2 $w } }
            check "W2088-P3 the same with the second window's Campaign Results minimized: its table is painted from the file all the same and it is still minimized; the windows of the second and the third session are stacked as they were (the campaign; its rows are the file's; its line changed; its state; the others' order as before)" \
                [list $c [expr {[cr_shown_rows $top2] eq $disk}] [expr {[$top2.campres.run cget -text] ne $l2_1}] \
                    [wm state $top2.campres] [expr {$others2 eq $others}] $::t_bg] {{0 done} 1 1 iconic 1 {}}
            }
            # --- P4: the second window's Campaign Results closed before the campaign
            destroy $top2.campres ; update
            set c [campaign]
            check "W2088-P4 the same with the second window's Campaign Results closed before the campaign: the campaign does not open it (the campaign; the window is there; nothing raised)" \
                [list $c [winfo exists $top2.campres] $::t_bg] {{0 done} 0 {}}
            # --- P7 to P11: the second window's Campaign Results opened before any campaign ran
            # in this run directory (it shows no table): the table is built into the window that
            # is there, where it stands
            proc notable {} {
                upvar #0 S1 s1 top2 t2 gkey2 k2
                catch {destroy $t2.campres} ; update
                catch {file attributes $s1 -permissions 0755}
                file delete -force [file join $::RUNDIR campaign]
                catch {ase::ui::campaign_results $k2} ; update
                t_until [list winfo exists $t2.campres.none] 5000
                return [list [winfo exists $t2.campres.none] [winfo exists $t2.campres.tv]]
            }
            # where the window stands (the +x+y of its geometry), read once it stands still:
            # two reads a little apart that agree; UNSETTLED if they never do within the bound
            proc place {w} {
                set end [expr {[clock milliseconds] + 5000}]
                set a {}
                while {[clock milliseconds] < $end} {
                    update
                    set b {} ; regexp {[+-]-?[0-9]+[+-]-?[0-9]+$} [wm geometry $w] b
                    if {$a ne {} && $a eq $b} { return $b }
                    set a $b
                    after 120
                }
                return UNSETTLED
            }
            # the X window of a toplevel: another one means the toplevel was made anew
            proc xid {w} { return [expr {[winfo exists $w] ? [winfo id $w] : {none}}] }
            if {[cr_wm] eq {}} {
                puts "skip: W2088-P7 a Campaign Results with no table yet, minimized (no window manager is live: a window is minimized by the window manager)"
            } else {
                set nt [notable]
                set id0 [xid $top2.campres]
                wm iconify $top2.campres ; update
                t_until {expr {[wm state $::top2.campres] eq {iconic}}} 3000
                raise $::gtop.camp ; focus -force $::gtop.camp ; update
                set f0 [test_keyboard_where $::gtop.camp] ; set st0 [wm stackorder .]
                set c [campaign]
                set p7 [list $nt $c [wm state $top2.campres] [winfo exists $top2.campres.tv] [expr {[xid $top2.campres] eq $id0}] [expr {[wm stackorder .] eq $st0}] [expr {[focus] eq $f0}]]
                wm deiconify $top2.campres ; update
                t_until [list winfo ismapped $top2.campres] 3000
                check "W2088-P7 the second window's Campaign Results opened before any campaign ran here (no table yet) and minimized, RUN CAMPAIGN in the first window: it is still minimized and is the same window, it holds the table now, the stacking order and the keyboard are as before the press; brought back it shows the rows of the file (no table before; the campaign; its state; a table; the same window; the order as before; the keyboard as before; brought back: its rows are the file's)" \
                    [list {*}$p7 [expr {[winfo exists $top2.campres.tv] && [cr_shown_rows $top2] eq [cr_disk_rows $::RUNDIR]}] $::t_bg] \
                    {{1 0} {0 done} iconic 1 1 1 1 1 {}}
            }
            set nt [notable]
            set id0 [xid $top2.campres]
            # at a place where it has room to grow (one that would grow past the screen's edge is
            # moved back in, by the rule of every Campaign Results that grows)
            wm geometry $top2.campres +40+0 ; update
            raise $::gtop.camp ; focus -force $::gtop.camp ; update
            set f0 [test_keyboard_where $::gtop.camp] ; set g0 [place $top2.campres]
            set others {}
            foreach w [wm stackorder .] { if {[string match $top2* $w] || [string match $top3* $w]} { lappend others $w } }
            set c [campaign]
            set others2 {}
            foreach w [wm stackorder .] { if {[string match $top2* $w] || [string match $top3* $w]} { lappend others2 $w } }
            puts "note: P8 the empty window stood at $g0; with its table it stands at [place $top2.campres], [wm geometry $top2.campres], on a screen of $SCREEN"
            check "W2088-P8 the same, not minimized, lying under the first window's form: after RUN CAMPAIGN it is the same window and holds the table of the file; it stands where it stood, the keyboard is where it was, the windows of the second and third session are stacked as they were and it is not above the form (no table before; the campaign; a table; the same window; its rows are the file's; the others' order as before and not above the form; the keyboard; its place)" \
                [list $nt $c [winfo exists $top2.campres.tv] [expr {[xid $top2.campres] eq $id0}] \
                    [expr {[winfo exists $top2.campres.tv] && [cr_shown_rows $top2] eq [cr_disk_rows $::RUNDIR]}] \
                    [expr {$others2 eq $others && ![above $top2.campres $::gtop.camp]}] [expr {[focus] eq $f0}] [expr {[place $top2.campres] eq $g0}] $::t_bg] \
                {{1 0} {0 done} 1 1 1 1 1 1 {}}
            # P10: the doors of the window that was painted in place: its selection, a second
            # campaign, its Close
            catch {$top2.campres.tv selection set 1} ; update
            set line10 {} ; catch {set line10 [$top2.campres.run cget -text]}
            set sel10 [list [::ase::ui::campres_selected_cr $gkey2] [regexp {points ran} $line10]]
            set c [campaign]
            set rows10 [expr {[winfo exists $top2.campres.tv] && [cr_shown_rows $top2] eq [cr_disk_rows $::RUNDIR]}]
            set sel10b [::ase::ui::campres_selected_cr $gkey2]
            set had10 [winfo exists $top2.campres.btns.close]
            catch {$top2.campres.btns.close invoke} ; update
            check "W2088-P10 the window that got its table in place works as one built the usual way: a row clicked is the selected row and the line above the table counts the points; a second campaign paints it again and keeps the selection; its Close closes it (the selection, the line; the campaign; its rows are the file's; the selection after; its Close button is there; the window after Close)" \
                [list $sel10 $c $rows10 $sel10b $had10 [winfo exists $top2.campres] $::t_bg] {{1 1} {0 done} 1 1 1 0 {}}
            # P9: the same door at Re-run Point (the same call since issue 1985)
            set nt [notable]
            set id0 [xid $top2.campres]
            cr_leaves_index $gkey
            catch {ase::ui::campres_refresh $gkey} ; update
            wm geometry $top2.campres +40+0 ; update
            raise $::gtop.camp ; focus -force $::gtop.camp ; update
            set g0 [place $top2.campres]
            set ::cr_mode product
            set res {} ; set rc [catch {set res [ase::ui::campres_rerun $::gkey]} e] ; update
            check "W2088-P9 the same at RE-RUN POINT in the first window (the same call): the second window's Campaign Results without a table is the same window and holds the table of the file afterwards; it stands where it stood, it is not above the pressing window's form, and the keyboard is not given to it (no table before; the press's status; a table; the same window; its rows are the file's; its place; above the form; the keyboard in it)" \
                [list $nt [expr {[dict exists $res status] ? [dict get $res status] : $res}] [winfo exists $top2.campres.tv] [expr {[xid $top2.campres] eq $id0}] \
                    [expr {[winfo exists $top2.campres.tv] && [cr_shown_rows $top2] eq [cr_disk_rows $::RUNDIR]}] \
                    [expr {[place $top2.campres] eq $g0}] [above $top2.campres $::gtop.camp] [string match $top2.campres* [focus]] $::t_bg] \
                {{1 0} done 1 1 1 1 0 0 {}}
            # P11: the pressing window's own Campaign Results without a table gets it in place too
            catch {destroy $::gtop.campres} ; update
            catch {file attributes $S1 -permissions 0755}
            file delete -force [file join $::RUNDIR campaign]
            catch {ase::ui::campaign_results $gkey} ; update
            t_until [list winfo exists $::gtop.campres.none] 5000
            wm geometry $::gtop.campres +60+0 ; update
            set id0 [xid $::gtop.campres] ; set g0 [place $::gtop.campres]
            raise $::gtop.camp ; focus -force $::gtop.camp ; update ; set f0 [test_keyboard_where $::gtop.camp]
            set c [campaign]
            check "W2088-P11 the pressing window's own Campaign Results opened before any campaign ran: after RUN CAMPAIGN it is the same window, holds the table of the file, stands where it stood, and the keyboard is where it was (the campaign; a table; the same window; its rows are the file's; its place; the keyboard)" \
                [list $c [winfo exists $::gtop.campres.tv] [expr {[xid $::gtop.campres] eq $id0}] \
                    [expr {[winfo exists $::gtop.campres.tv] && [cr_shown_rows $::gtop] eq [cr_disk_rows $::RUNDIR]}] \
                    [expr {[place $::gtop.campres] eq $g0}] [expr {[focus] eq $f0}] $::t_bg] \
                {{0 done} 1 1 1 1 1 {}}
            cr_results $gkey ; catch {ase::ui::campres_refresh $gkey} ; update
            cr_results $gkey2 ; update
            # --- P12 (the join with issues 2068 and 2056): a run of the first session is
            # under way (the product's own record of one, ase::run_lock_set, with a stand-in
            # for the simulator's pipe: issue 2068's suite measures the real run). Run Campaign
            # and Re-run Point refuse in their first arms, with issue 2068's raise of the
            # Command window; nothing of issues 2087 and 2088 runs behind them, and nothing
            # is written: the table's file is byte for byte what it was.
            set IDX12 [file join $::RUNDIR campaign index.tsv]
            set idx12 [rbin $IDX12] ; set r2_12 [cr_shown_rows $top2] ; set l2_12 [$top2.campres.run cget -text]
            set lk12 [ase::run_lock_key [ase::session_state $::gkey]]
            set ::execute(pipe,jkw12) 1
            ase::run_lock_set $lk12 jkw12
            array unset ::n12 ; array set ::n12 {ciw 0 w 0 k 0}
            proc ::n12_ciw {args} { incr ::n12(ciw) }
            proc ::n12_w {args} { incr ::n12(w) }
            proc ::n12_k {args} { incr ::n12(k) }
            set W12 {::ase::ui::campres_others_repaint ::ase::ui::campres_above_form ::ase::ui::campres_refresh ::ase::ui::campres_follow}
            set K12 {::ase::campaign_run ::ase::campaign_rerun ::ase::campaign_rerun_dash ::ase::campaign_index_write ::ase::campaign_point_defs_write ::ase::campaign_step}
            trace add execution ::ase::ui::ciw_front enter ::n12_ciw
            foreach p $W12 { trace add execution $p enter ::n12_w }
            foreach p $K12 { trace add execution $p enter ::n12_k }
            set ::said12 {}
            rename ::ase::echo ::ase::echo_12
            proc ::ase::echo {msg args} { lappend ::said12 $msg ; return [::ase::echo_12 $msg {*}$args] }
            set busy12 [expr {[ase::ui::run_busy $::gkey] ne {}}]
            set ::cr_mode product
            set res {} ; set rc [catch {set res [ase::ui::camp_run $::gkey]} e] ; update
            set a12 [list $rc [expr {[dict exists $res status] ? [dict get $res status] : $res}] $::n12(ciw) $::n12(w) $::n12(k)]
            set res {} ; set rc [catch {set res [ase::ui::campres_rerun $::gkey]} e] ; update
            set b12 [list $rc $res $::n12(ciw) $::n12(w) $::n12(k)]
            rename ::ase::echo {} ; rename ::ase::echo_12 ::ase::echo
            trace remove execution ::ase::ui::ciw_front enter ::n12_ciw
            foreach p $W12 { trace remove execution $p enter ::n12_w }
            foreach p $K12 { trace remove execution $p enter ::n12_k }
            ase::run_lock_clear $lk12 ; unset -nocomplain ::execute(pipe,jkw12)
            set s12 {}
            foreach m $::said12 {
                if {[string match {ase: a simulation is already running for *} $m]} { lappend s12 [regexp -inline {so (?:the campaign starts nothing|no point can be re-run) now} $m] }
                if {[string match {*definition changed*} $m] || [string match {*did not start*} $m]} { lappend s12 $m }
            }
            catch {ase::ui::door_done $::gkey} ; update
            check "W2088-P12 (the join with issues 2068 and 2056) a run of the first session is under way; RUN CAMPAIGN in its form, then RE-RUN POINT in its Campaign Results: each refuses with its sentence and asks for issue 2068's raise of the Command window once; nothing of issues 2087 and 2088 runs (no repaint of this or of the other window, no raise of Campaign Results), no campaign, point or table is started or written, nothing is said of a definition or of a point that did not start; the table's file is byte for byte what it was and the second window shows the rows and the line it showed; a press with the run over works again (a run under way; Run Campaign: raised, status, the raise asked, repaints and raises, the campaign's writers; Re-run Point: raised, answer, the raise asked twice by now, repaints and raises, writers; said; the file as it was; the second window's rows; its line; a run under way afterwards)" \
                [list $busy12 $a12 $b12 $s12 [expr {[rbin $IDX12] eq $idx12}] [expr {[cr_shown_rows $top2] eq $r2_12}] \
                    [expr {[$top2.campres.run cget -text] eq $l2_12}] [expr {[ase::ui::run_busy $::gkey] ne {}}] $::t_bg] \
                [list 1 {0 busy 1 0 0} {0 {} 2 0 0} {{{so the campaign starts nothing now}} {{so no point can be re-run now}}} 1 1 1 0 {}]
            # --- P5: the second session window closed while the campaign runs
            wfile $::HOLDF 1 ; catch {file delete $::TALLYF}
            catch {file attributes $S1 -permissions 0755}
            cr_when_sim { catch {ase::ui::close $::gkey2} ; update ; return [winfo exists $::top2] }
            set res {}
            set rc [catch {set res [ase::ui::camp_run $::gkey]} e]
            update
            catch {file delete $::HOLDF}
            check "W2088-P5 the second session window closed while the campaign's first point runs: the campaign ends as it would, the closed window is not there afterwards and nothing was raised (raised; the status; the window there at the close; there afterwards; its Campaign Results there; nothing raised)" \
                [list $rc [expr {[dict exists $res status] ? [dict get $res status] : $res}] $::simsaw \
                    [winfo exists $top2] [winfo exists $top2.campres] $::t_bg] {0 done 0 0 0 {}}
        }
        catch {destroy $top3.campres}
        catch {ase::ui::close $gkey3}
        cr_teardown
    }
}

finish
