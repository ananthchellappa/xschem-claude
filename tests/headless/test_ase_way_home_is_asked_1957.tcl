# test_ase_way_home_is_asked_1957.tcl -- issue 1957: ASE-L's own way home is asked
# too: a trip that cannot leave the bench ends on the bench, with the edit, its `*`
# and a sentence (doc/claude/issues/1957-*.md; the card
# `ase-way-home-when-autosave-file-not-writable`, answered `cure`).
#
# The user's steps: an edit on the bench, not saved; down into a block; the bench's
# autosave file made read-only in a terminal; Simulation > Netlist > Recreate from
# inside the block; Ctrl-e. The bench came back as SAVED, without its `*`,
# read-only, and nothing was said: the edit was left only in the autosave file.
# The trip is driven as its callers drive it (ase::with_design_current with a
# script), and the rows read what the user has after their NEXT action.
#
#   A*   the card's case: where the trip ends, the sheet, the `*`, the mode, the
#        sentence, the file; the cure the sentence names, followed
#   B*   the user's own Ctrl-e onto a sheet whose autosave file is read-only
#   C*   the trips that came home before come home as before (a writable file, a
#        clean bench, the autosave off, an edited block under an edited bench,
#        another session's file beside an untouched bench)
#   D*   a trip that ends above for another reason does not give the block's
#        read-only mode to the sheet it ended on
#   G*   Netlist > Recreate pressed in a session window: where the sentence stands
#        (needs a display)
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R7-W-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name ase_way_home_asked_1957
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
# browse mode, as src/cadence_style_rc sets it: a block is opened read-only
proc start {} { fresh ; set ::descend_readonly 1 }
# what the script of a trip sees: the level it runs on and whether RD is on that sheet
proc seen {} { set ::seen [list [xschem get currsch] [has RD]] ; return ok }
proc trip {} { set ::seen {} ; set rc [catch {ase::with_design_current $::TB [list seen]} r] ; return [list $rc $r] }
# the user's next look at the bench: Ctrl-e when the window is in the block
proc bench {} {
    if {[xschem get currsch] > 0} { xschem go_back }
    return [list [at] [has RD] [xschem get modified] [xschem get readonly]]
}
set HAVE [expr {[info commands ::ase::with_design_current] ne {}}]
if {!$HAVE} { puts "FAIL: ase::with_design_current is not there : FAIL" ; incr fail }

group A {
    start
    del RD
    set r [down x1]
    check "A0 the bench edited, the window in the block (read-only, browse mode)" \
        [list $r [at] [xschem get readonly] [beside]] {1 {1 blk.sch} 1 tb~.sch}
    file attributes $TBB -permissions 0444
    if {[file writable $TBB]} {
        puts "skip: A1..A7 the autosave file is writable although read-only (a privileged user)"
    } else {
        set good [rbin $TBB]
        lassign [trip] rc msg
        check "A1 the trip's work was done on the bench as the user sees it (the edit on it)" $::seen {0 0}
        check "A2 the trip ends ON THE BENCH and says so (an error to its caller, which puts it over the status bar)" \
            [list $rc [at]] {1 {0 tb.sch}}
        check "A3 the bench the user has: the edit, its `*`, editable" \
            [list [has RD] [xschem get modified] [xschem get readonly]] {0 1 0}
        check "A4 the sentence says where the window is and why" \
            [regexp {^ase: this window is left on 'tb\.sch', above the sheet you were on: it was not taken back down into 'x1'} $msg] 1
        check "A5 ...and what to do: the save that works, or the file made writable, by its path" \
            [list [regexp {File > Save first} $msg] [regexp {make that file and its folder writable} $msg] \
                  [expr {[string first $TBB $msg] >= 0}]] {1 1 1}
        check "A6 the autosave file is as it was, byte for byte, still read-only, nothing else beside the cell" \
            [list [expr {[rbin $TBB] eq $good}] [file writable $TBB] [beside]] {1 0 tb~.sch}
        # the cure the sentence names, followed: the file made writable, then down again and back
        file attributes $TBB -permissions 0644
        set r [down x1]
        check "A7 the cure followed (the file made writable): down again, and Ctrl-e brings the bench with the edit and its `*`" \
            [list $r [bench]] {1 {{0 tb.sch} 0 1 0}}
    }
    catch {file attributes $TBB -permissions 0644}
}

group B {
    start
    del RD
    down x1
    file attributes $TBB -permissions 0444
    if {[file writable $TBB]} {
        puts "skip: B1 B2 B3 the autosave file is writable although read-only (a privileged user)"
    } else {
        check "B1 the user's own Ctrl-e onto a bench whose autosave file is read-only: the edit, its `*`, editable" \
            [bench] {{0 tb.sch} 0 1 0}
        if {$GUI} {
            update idletasks
            set t [wm title [winfo toplevel .drw]]
            check "B1b ...and the title says so: no read-only mark, the `*` of an unsaved sheet, the bench's own name" \
                [list [regexp -nocase {read-only} $t] [regexp {\*} $t] [regexp {tb\.sch} $t] [regexp {tb~\.sch} $t]] {0 1 1 0}
        } else {
            puts "skip: B1b the window title (no display on this arm)"
        }
        xschem unselect_all ; xschem select instance [idx x1]
        set r [xschem descend]
        check "B2 the way down from it is refused while the file cannot be written (issue 1952): the sheet is not left" \
            [list $r [xschem get descend_error] [at] [has RD] [xschem get modified]] {0 autosave-write-failed {0 tb.sch} 0 1}
        file attributes $TBB -permissions 0644
        set r [down x1]
        check "B3 with the file writable again: down, and back with the edit" [list $r [bench]] {1 {{0 tb.sch} 0 1 0}}
    }
    catch {file attributes $TBB -permissions 0644}
}

group C {
    # a writable file: the trip comes home, the bench keeps its edit
    start
    del RD
    down x1
    lassign [trip] rc msg
    check "C1 a writable autosave file: the trip is made on the edited bench and comes home, read-only as the block was" \
        [list $rc $::seen [at] [xschem get readonly]] {0 {0 0} {1 blk.sch} 1}
    check "C1b ...and Ctrl-e brings the bench with the edit and its `*`" [bench] {{0 tb.sch} 0 1 0}
    # a clean bench
    start
    down x1
    lassign [trip] rc msg
    check "C2 a clean bench: the trip comes home, nothing is written beside the cell, the bench comes back clean" \
        [list $rc $::seen [at] [beside] [bench]] {0 {0 1} {1 blk.sch} {} {{0 tb.sch} 1 0 0}}
    # the autosave switched off inside the block: refused before the trip, nothing moved
    start
    del RD
    down x1
    set ::autosave_backup 0
    lassign [trip] rc msg
    check "C3 the autosave off with the bench edited: refused before the trip (issue 1935), the window where it was" \
        [list $rc $::seen [at] [regexp {only with the autosave on} $msg]] {1 {} {1 blk.sch} 1}
    set ::autosave_backup 1
    check "C3b ...and Ctrl-e brings the bench with the edit and its `*`" [bench] {{0 tb.sch} 0 1 0}
    # an edited block under an edited bench
    start
    del RD
    down x1
    xschem set readonly 0
    del R1
    lassign [trip] rc msg
    check "C4 an edited block under an edited bench: the trip comes home to the block with its edit, its `*`, editable" \
        [list $rc $::seen [at] [has R1] [xschem get modified] [xschem get readonly]] {0 {0 0} {1 blk.sch} 0 1 0}
    xschem set_modify 0   ;# the block's own edit given up, so that the way up asks nothing
    check "C4b ...and the way up brings the bench with its edit and its `*`" [bench] {{0 tb.sch} 0 1 0}
    # another session's autosave file beside a bench this window did not edit
    start
    down x1
    wfile $TBB "v {xschem version=3.4.8RC file_version=1.3}\nC {devices/res} 900 900 0 0 {name=ROTHER value=1}"
    set other [rbin $TBB]
    lassign [trip] rc msg
    check "C5 another session's file beside an untouched bench: the trip comes home and the file is as it was" \
        [list $rc $::seen [at] [expr {[rbin $TBB] eq $other}]] {0 {0 1} {1 blk.sch} 1}
    check "C5b ...and the bench comes back as saved, the file still there" [list [bench] [beside]] {{{0 tb.sch} 1 0 0} tb~.sch}
}

group D {
    # a way home that fails for another reason: the block is no longer on the bench when the
    # trip comes back (the trip's script takes it off)
    start
    del RD
    down x1
    proc away {} { xschem unselect_all ; xschem select instance [idx x1] ; xschem delete ; xschem unselect_all ; return ok }
    set rc [catch {ase::with_design_current $::TB [list away]} msg]
    check "D1 a way home that cannot be made ends on the bench and says so" \
        [list $rc [at] [regexp {could not put you back where you were} $msg]] {1 {0 tb.sch} 1}
    check "D2 the bench is not given the block's read-only mode: its edits, its `*`, editable" \
        [list [has RD] [has x1] [xschem get modified] [xschem get readonly]] {0 0 1 0}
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
if {!$GUI} {
    puts "skip: G1 to G4 the session window at Netlist > Recreate and Netlist and Run (the trip of the netlist is made only with a display)"
} else {
    group G {
        start
        # a bench of its own in the layout a session needs (library / cell / view)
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
        ase::session_update $gkey $st
        ase::open_state mlib bench ngspice_state1
        update
        set gtop [ase::ui::window_for $gkey]
        ase::ui::design_window $gkey
        update
        set MB [file join $mlib bench schematic bench~.sch]
        set MNL [file join $scratch mrun bench.spice]
        # the Design Window opens the bench read-only; the user's bench is editable (their start
        # line opens it), so: Edit > Make Editable, then the edit
        xschem set readonly 0
        del RD
        set ::descend_readonly 1
        set r [down x1]
        file attributes $MB -permissions 0444
        if {[file writable $MB]} {
            puts "skip: G1 to G4 the autosave file is writable although read-only (a privileged user)"
        } else {
            set word0 [$gtop.status.stat cget -text]
            catch {ase::ui::do_netlist_recreate $gkey}
            update
            set line [seen $gtop.why]
            check "G1 NETLIST > RECREATE FROM INSIDE THE BLOCK, the bench's autosave file read-only: the window is on the bench with the edit, its `*`, editable; the netlist of the edited bench was written" \
                [list $r [at] [has RD] [xschem get modified] [xschem get readonly] [file exists $MNL] \
                      [expr {[file exists $MNL] && ![regexp -nocase {\mRD\M} [rbin $MNL]]}]] {1 {0 bench.sch} 0 1 0 1 1}
            check "G2 the sentence stands over the session window's status bar, on screen: where the window is, why, what to do, and that the netlist was written; the status word is as it was found (screen; left on the bench; the save; the file made writable; the netlist; the word)" \
                [list "[winfo screenwidth .]x[winfo screenheight .]" [expr {[string first {this window is left on 'bench.sch'} $line] >= 0}] \
                      [expr {[string first {File > Save first} $line] >= 0}] [expr {[string first {make that file and its folder writable} $line] >= 0}] \
                      [expr {[string first {The netlist was written} $line] >= 0}] [expr {[$gtop.status.stat cget -text] eq $word0}]] \
                [list "[winfo screenwidth .]x[winfo screenheight .]" 1 1 1 1 1]
            # NETLIST AND RUN: the run goes on from the netlist that was written (the simulator is
            # stood in for: what the run is handed is what the row reads)
            file attributes $MB -permissions 0644
            set r [down x1]
            file attributes $MB -permissions 0444
            file delete -force $MNL
            rename ::ase::run_deck ::ase::run_deck_1957
            proc ::ase::run_deck {args} { set ::ran [lindex $args 1] ; return ran }
            set ::ran {}
            set rc [catch {ase::run [ase::session_state $gkey] [list apply {{args} {}}]} id]
            rename ::ase::run_deck {} ; rename ::ase::run_deck_1957 ::ase::run_deck
            check "G3 NETLIST AND RUN from inside the block (ase::run): the run is started on the netlist that was written, of the edited bench; the window is on the bench with the edit and its `*`; the sentence is kept for the session window" \
                [list $r $rc $id [expr {$::ran eq $MNL}] [file exists $MNL] [at] [has RD] [xschem get modified] \
                      [expr {[string first {The netlist was written} $::ase::left_above_note] >= 0}]] \
                [list 1 0 ran 1 1 {0 bench.sch} 0 1 1]
            set ::ase::left_above_note {}
            # the ordinary trip through the same door: the file writable, the run handed its netlist
            file attributes $MB -permissions 0644
            set r [down x1]
            file delete -force $MNL
            rename ::ase::run_deck ::ase::run_deck_1957
            proc ::ase::run_deck {args} { set ::ran [lindex $args 1] ; return ran }
            set ::ran {}
            set rc [catch {ase::run [ase::session_state $gkey] [list apply {{args} {}}]} id]
            rename ::ase::run_deck {} ; rename ::ase::run_deck_1957 ::ase::run_deck
            check "G4 NETLIST AND RUN from inside the block with the bench's autosave file writable: the trip comes home, the run is started on the netlist of the edited bench, nothing is said" \
                [list $r $rc $id [expr {$::ran eq $MNL}] [file exists $MNL] [at] $::ase::left_above_note] \
                [list 1 0 ran 1 1 {1 mblk.sch} {}]
            xschem set_modify 0 ; xschem go_back 0
        }
        catch {file attributes $MB -permissions 0644}
        xschem set_modify 0
        catch {file delete -force $MB}
        catch {ase::ui::set_status $gkey idle}
    }
}

finish
