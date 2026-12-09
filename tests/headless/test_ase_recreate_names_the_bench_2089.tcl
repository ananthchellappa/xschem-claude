# test_ase_recreate_names_the_bench_2089.tcl -- issue 2089: Netlist > Recreate pressed from
# inside a block, the netlist cannot be written: the short form of the way-home words
# stands in front of the reason over the status bar (doc/claude/issues/2089-*.md; the card
# `netlist-recreate-from-inside-a-block-says-the-reason-alone-when-the-netlist-cannot-be-written`).
#
# Run:  tests/headless/run_suites.sh test_ase_recreate_names_the_bench_2089
#
# The road of issues 1957 and 1983: the bench edited and not saved, the window one level
# down in a block, the bench's autosave file read-only; and the session's run directory
# read-only. The trip for the netlist leaves the schematic window on the bench, the netlist
# cannot be written, and the one line this door has in view said the reason alone.
#
#   W2089-N1  the line over the status bar reads the short form of the way-home words in
#             front of the reason, in view, under Error on red; the Command window was
#             told the reason once and the whole way-home sentence once, not the short
#             form; the window is on the bench with its edit and its `*`; the session
#             window kept its size
#   W2089-N2  the cure followed (the run directory writable, Recreate again): the netlist
#             is written, the reason and the words are lifted, the status word is the
#             one of before
#   W2089-N3  pressed on the bench itself: the reason alone
#   W2089-N4  the autosave file writable (the trip comes home): the reason alone, the
#             window in the block
#   W2089-N5  a second session window on the same run directory shows none of it
#   W2089-N6  the way out the words name first, followed (File > Save, down again, Recreate
#             again): the words go at the way down, the second press says the reason alone
#
# Needs a display: the trip of the netlist is made only with one.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name ase_recreate_names_the_bench_2089
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] campres_fixture_2087.tcl]
## a stand-in simulator is registered below: not into the user's own list
catch {test_sim_registry_isolate}

set ROWS {W2089-N1 W2089-N2 W2089-N3 W2089-N4 W2089-N5 W2089-N6}
if {!$GUI} {
    puts "skip: $ROWS Netlist > Recreate from inside a block with a netlist that cannot be written (the trip of the netlist is made only with a display)"
} else {
    group G {
        cr_setup
        set gkey2 [cr_session ngspice_state2 $::RUNDIR]
        set top2 [ase::ui::window_for $gkey2]
        file mkdir $::RUNDIR
        # what the Command window is told, noted beside the product's own way of saying it
        set ::said {}
        rename ::ase::echo ::ase::echo_cr
        proc ::ase::echo {msg args} { lappend ::said $msg ; return [::ase::echo_cr $msg {*}$args] }
        proc saidn {pat} { set n 0 ; foreach m $::said { if {[string match $pat $m]} { incr n } } ; return $n }
        set WHY $::gtop.why
        set r [cr_road 1]
        if {[file writable $::MBF]} {
            puts "skip: $ROWS the autosave file is writable although read-only (a privileged user)"
        } else {
            # --- N1
            set word2 [$top2.status.stat cget -text]
            set h0 [winfo height $::gtop]
            file attributes $::RUNDIR -permissions 0555
            set ::said {}
            set res {}
            set rc [catch {set res [ase::ui::do_netlist_recreate $::gkey]} e]
            update
            file attributes $::RUNDIR -permissions 0755
            set l [seen $WHY]
            set reason {}
            foreach m $::said { if {[string match "ase: the run directory * cannot be written: make it writable, or set another in *" $m]} { set reason $m } }
            puts "note: screen $SCREEN; the line over the status bar: $l"
            check "W2089-N1 NETLIST > RECREATE from inside the block, the bench's autosave file read-only, the run directory read-only: nothing is written; the line over the status bar reads the short form of the way-home words in front of the reason, on screen inside the session window, which kept its height; Error on red; the Command window was told the reason once, the whole way-home sentence once and the short form never; the window is on the bench with the edit and its `*` (the road; raised; the answer; a reason was said; the line; the height; the status; told: the reason, the whole sentence, the short form; the window)" \
                [list $r $rc $res [expr {$reason ne {}}] [expr {$l eq "$HOMEWORDS $reason"}] [expr {[winfo height $::gtop] == $h0}] \
                    [$::gtop.status.stat cget -text] [$::gtop.status.stat cget -background] \
                    [saidn $reason] [saidn "*this window is left on 'bench.sch'*"] [saidn "*the schematic window is left on*"] \
                    [at] [has RD] [xschem get modified] $::t_bg] \
                [list 1 0 {} 1 1 1 {Status: Error} red 1 1 0 {0 bench.sch} 0 1 {}]
            # --- N5: the other session window on the same run directory
            check "W2089-N5 a second session window on the same run directory: no line over its status bar, its status word as it was" \
                [list [seen $top2.why] [expr {[$top2.status.stat cget -text] eq $word2}]] {NOT-SHOWN 1}
            # --- N2: the cure followed with the window as the press left it (on the bench)
            set ::said {}
            set nl {}
            set rc [catch {set nl [ase::ui::do_netlist_recreate $::gkey]} e]
            update
            check "W2089-N2 the cure followed (the run directory made writable, Netlist > Recreate again, the window on the bench as the press left it): the netlist is written, the reason and the way-home words are gone from the line over the status bar (the notice of a netlist without its cards may stand there: the autosave file is still read-only), the status word is the one of before the refusal (raised; the netlist's file is there; the reason or the words on the line; the status)" \
                [list $rc [expr {$nl ne {} && [file exists $nl]}] [regexp {left on|cannot be written} [seen $WHY]] [$::gtop.status.stat cget -text]] {0 1 0 {Status: Ready}}
            # --- N3: pressed on the bench itself
            file attributes $::RUNDIR -permissions 0555
            set ::said {}
            set rc [catch {set res [ase::ui::do_netlist_recreate $::gkey]} e]
            update
            file attributes $::RUNDIR -permissions 0755
            set l3 [seen $WHY]
            check "W2089-N3 pressed on the bench itself, the run directory read-only: the line reads the reason alone (the window; the line is the reason; no way-home words)" \
                [list [at] [string match "ase: the run directory * cannot be written: make it writable, or set another in *" $l3] [regexp {left on} $l3]] {{0 bench.sch} 1 0}
            catch {ase::ui::door_done $::gkey} ; update
            # --- N4: the autosave file writable: the trip comes home
            set r [cr_road 0]
            file attributes $::RUNDIR -permissions 0555
            set rc [catch {set res [ase::ui::do_netlist_recreate $::gkey]} e]
            update
            file attributes $::RUNDIR -permissions 0755
            set l4 [seen $WHY]
            check "W2089-N4 from inside the block with the bench's autosave file writable, the run directory read-only: the trip comes home into the block and the line reads the reason alone (the road; the line is the reason; no way-home words; the window)" \
                [list $r [string match "ase: the run directory * cannot be written: make it writable, or set another in *" $l4] [regexp {left on} $l4] [at]] {1 1 0 {1 mblk.sch}}
            catch {ase::ui::door_done $::gkey} ; update
            # --- N6: the way out the words name first, followed right after the failure with
            # the windows as it left them: File > Save on the bench (the autosave file still
            # read-only), down into the block again, Recreate again (the run directory still
            # read-only)
            set r [cr_road 1]
            file attributes $::RUNDIR -permissions 0555
            set rc [catch {set res [ase::ui::do_netlist_recreate $::gkey]} e]
            update
            set l6 [seen $WHY] ; set at6 [at]
            set saved [catch {xschem save} sv]
            set rd [down x1] ; update
            set l6b [seen $WHY]
            set rc2 [catch {set res [ase::ui::do_netlist_recreate $::gkey]} e]
            update
            file attributes $::RUNDIR -permissions 0755
            set l6c [seen $WHY]
            check "W2089-N6 the way out the words name first, followed (File > Save on the bench as the press left it, down into the block again, Recreate again with the run directory still read-only): the save works, the way down is made and takes the words off the line, and the second press comes home into the block and says the reason alone (the road; the words stood; the window was on the bench; saved; the way down; the line then is the reason alone; the second press's line is the reason alone; the window; modified)" \
                [list $r [string match "$HOMEWORDS ase: the run directory * cannot be written*" $l6] $at6 $saved $rd \
                    [expr {$l6b ne {} && "$HOMEWORDS $l6b" eq $l6}] [expr {$l6c eq $l6b}] [at] [xschem get modified]] \
                {1 1 {0 bench.sch} 0 1 1 1 {1 mblk.sch} 0}
            catch {ase::ui::door_done $::gkey} ; update
        }
        rename ::ase::echo {} ; rename ::ase::echo_cr ::ase::echo
        catch {ase::ui::close $gkey2}
        cr_teardown
    }
}

finish
