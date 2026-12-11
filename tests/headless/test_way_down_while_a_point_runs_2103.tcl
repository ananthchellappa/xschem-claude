# test_way_down_while_a_point_runs_2103.tcl -- issue 2103 (doc/claude/issues/2103-*.md; the card
# `way-down-refused-while-a-point-runs-says-the-autosave-file-cannot-be-written-when-it-can`,
# answered `true`).
#
# While ASE-L runs a campaign, or one of its points again (Re-run Point), the schematic
# window is marked busy and a way down pressed in it is not entered. Nothing was said, and
# the status line went on showing the reason of an EARLIER refusal: after the trip of a
# point started from inside a block could not come back down beside a read-only autosave
# file, it read `Not going down: File > Save first (autosave file not writable).` through
# the whole point, also once the file could be written again. The press now says the true
# reason (descend_busy_say(), src/actions.c; descend_busy_say, src/xschem.tcl); the refusal
# itself stays.
#
#   B2103-U*  both arms: the window marked busy (`xschem wait_mark`) with ASE-L's record of
#             what is under way stood in for: a point run again, a campaign, nothing
#   B2103-P*  with a display: the card's road on the campaign fixture of issue 2087, a point
#             run again by the product's own Re-run Point with a stand-in simulator that
#             holds the point while the rows press
#
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R11-B-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name way_down_point_runs_2103
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] campres_fixture_2087.tcl]
catch {test_sim_registry_isolate}

set ::said {}
if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::ciw_echo_2103 }
proc ::ciw_echo {line {tag {}}} { lappend ::said $line ; return }
proc said {pat} { return [llength [lsearch -all -glob $::said $pat]] }
proc sline {} {
    set t {}
    if {$::GUI} { catch {set t [[xschem get top_path].statusbar.1 cget -text]} } \
    else { catch {set t [xschem get statusmsg]} }
    return [string trim $t]
}
proc sel {nm} { xschem unselect_all ; xschem select instance [idx $nm] }

set B_POINT {Not going down: a point of a campaign is being run again. Wait for it to end, then go down again.}
set B_CAMP  {Not going down: a campaign is running. Wait for it to end, then go down again.}
set M_POINT {Descend: not going down. A point of a campaign is being run again in ASE-L, and the schematic window stays where it is until the point has ended: wait for it to end, then go down again. Nothing was changed.}
set M_CAMP  {Descend: not going down. A campaign is running in ASE-L, and the schematic window stays where it is until the campaign has ended: wait for it to end, then go down again. Nothing was changed.}
set STALE   {Not going down: File > Save first (autosave file not writable).}

# ---- both arms: the busy mark, ASE-L's record stood in for
group U {
    fresh
    del RD
    set f0 [rbin $TBB]
    set have [llength [info commands ::ase::campaign_under_way]]
    if {$have} { rename ::ase::campaign_under_way ::ase::campaign_under_way_2103 }
    set ::UNDER {}
    proc ::ase::campaign_under_way {} { return $::UNDER }
    set live0 {} ; catch {set live0 $::ase::campaign_live}
    foreach {row under tok brief whole name} [list \
        U1 {what point n 2 at 0 session s sim 1}    71 $B_POINT $M_POINT {a point of a campaign is being run again} \
        U2 {what campaign n 2 at 1 session s sim 1} 72 $B_CAMP  $M_CAMP  {a campaign is running}] {
        set ::UNDER $under
        set ::ase::campaign_live [dict create $tok $under]
        set ::ase::campaign_wait_win [xschem get current_win_path]
        catch {xschem statusmsg { }} ; set ::said {}
        set mark [xschem wait_mark]
        sel x1
        set d1 [xschem descend -fallback]
        set e1 [xschem get descend_error]
        set l1 [sline]
        set d2 [xschem descend]
        set n2 [said $whole]
        catch {xschem statusmsg { }}
        set d3 [xschem descend_symbol]
        set l3 [sline]
        set m3 {} ; catch {set m3 $::descend_busy_msg}
        xschem wait_unmark $mark
        xschem unselect_all
        check "B2103-$row THE WINDOW BUSY WHILE [string toupper $name], THE WAY DOWN PRESSED: not entered, as before (0, `busy`), and now the true reason: the short form in the status line at every press, the whole sentence in the Command window once (the first press: answer, reason, the status line; the second press: answer, the sentence said so far; Descend symbol: answer, the status line, its sentence begins with its own name; still on the bench with its `*`; the autosave file as it was)" \
            [list [list $d1 $e1 $l1] [list $d2 $n2] [list $d3 $l3 [string match {Descend symbol: not going down. *} $m3]] \
                  [list [at] [xschem get modified]] [expr {[rbin $TBB] eq $f0}]] \
            [list [list 0 busy $brief] {0 1} [list 0 $brief 1] {{0 tb.sch} 1} 1]
    }
    # the key `i` (Descend symbol by its key) and the Descend form's OK, while a point runs
    set ::UNDER {what point n 2 at 0 session s sim 1}
    foreach {row tok press verb name} [list \
        U5 75 {xschem callback [xschem get current_win_path] 2 50 50 105 0 0 0} {Descend symbol} {the key `i`} \
        U6 76 {hi_descend_finish x1 schematic {} 0 here}                       {Descend}        {the Descend form's OK}] {
        set ::ase::campaign_live [dict create $tok $::UNDER]
        set ::ase::campaign_wait_win [xschem get current_win_path]
        catch {xschem statusmsg { }} ; set ::said {} ; set ::descend_busy_msg {}
        set mark [xschem wait_mark]
        sel x1
        set rc [catch {uplevel #0 $press} r]
        if {$::GUI} { update }
        set got [list $rc [sline] [said {*not going down*}] [string match "$verb: not going down. A point of a campaign is being run again in ASE-L*" $::descend_busy_msg] \
                      [at] [xschem get modified] [expr {[rbin $TBB] eq $f0}]]
        xschem wait_unmark $mark
        xschem unselect_all
        check "B2103-$row THE WINDOW BUSY WHILE A POINT OF A CAMPAIGN IS BEING RUN AGAIN, [string toupper $name] PRESSED: not entered, and the true reason is said (raised; the status line; the whole sentence in the Command window once; it begins `$verb:`; level and sheet; `*`; the file as it was)" \
            $got [list 0 $B_POINT 1 1 {0 tb.sch} 1 1]
    }
    # busy for another reason (a dialog of another command, a wait). Until issue 2172 nothing
    # was said there, and this row held that; that issue's card (`cure`) gives the press one
    # sentence of its own (descend_busy_other_say), and the row now holds that the sentence
    # is NOT the campaign's. Its own rows: test_way_down_busy_other_reason_2172.tcl.
    set ::UNDER {}
    set ::ase::campaign_live [dict create]
    unset -nocomplain ::ase::campaign_wait_win
    unset -nocomplain ::descend_busy_said
    catch {xschem statusmsg { }} ; set ::said {}
    set mark [xschem wait_mark]
    sel x1
    set d [xschem descend -fallback]
    set got [list $d [xschem get descend_error] [string match {Not going down: another command is under way*} [sline]] [said {*not going down. Another command is under way*}] [said {*campaign*}]]
    xschem wait_unmark $mark
    check "B2103-U3 THE WINDOW BUSY FOR ANOTHER REASON (no campaign, no point): not entered, and the sentence is issue 2172's, with nothing of a campaign in it (answer, reason, that refusal in the status line, its sentence in the Command window, a campaign named)" \
        $got [list 0 busy 1 1 0]
    # ...and the same while a point runs whose wait holds ANOTHER window: this window's own
    # reason is not the point, and nothing is said about the point here
    set ::UNDER {what point n 2 at 0 session s sim 1}
    set ::ase::campaign_live [dict create 74 $::UNDER]
    set ::ase::campaign_wait_win .another.drw
    unset -nocomplain ::descend_busy_said
    catch {xschem statusmsg { }} ; set ::said {}
    set mark [xschem wait_mark]
    sel x1
    set d [xschem descend -fallback]
    set got [list $d [xschem get descend_error] [string match {Not going down: another command is under way*} [sline]] [said {*not going down. Another command is under way*}] [said {*campaign*}]]
    xschem wait_unmark $mark
    check "B2103-U3b THIS WINDOW BUSY WITH A WAIT OF ITS OWN WHILE A POINT RUNS IN ANOTHER WINDOW: not entered, and nothing is said about the point here: the sentence is issue 2172's (answer, reason, that refusal in the status line, its sentence in the Command window, a campaign named)" \
        $got [list 0 busy 1 1 0]
    unset -nocomplain ::ase::campaign_wait_win
    set ::UNDER {}
    set ::ase::campaign_live [dict create]
    # the session log (a session started with --logdir): a way down that was not entered is
    # no live line, by the key's command and by the menu's entry
    set ::LF {} ; catch {set ::LF [xschem get actionlog_filename]}
    if {$::LF eq {} || ![file exists $::LF]} {
        puts "skip: B2103-L1 B2103-L2 the session log is read only in a session started with --logdir (run_suites.sh --logdir)"
    } else {
        set ::UNDER {what point n 2 at 0 session s sim 1}
        set ::ase::campaign_live [dict create 73 $::UNDER]
        set ::ase::campaign_wait_win [xschem get current_win_path]
        set n0 [file size $::LF]
        # the block selected by a click on it, as a hand selects it (the click is a line of the log)
        xschem unselect_all
        set w [xschem get current_win_path]
        set sx [expr {int((500 + [xschem get xorigin]) / [xschem get zoom])}]
        set sy [expr {int((0 + [xschem get yorigin]) / [xschem get zoom])}]
        catch {xschem callback $w 4 $sx $sy 0 1 0 0 ; xschem callback $w 5 $sx $sy 0 1 0 256}
        if {$GUI} { update }
        set clicked [xschem get lastsel]
        set mark [xschem wait_mark]
        set d1 [xschem descend -fallback]
        set rc [catch {menu_action_logged {xschem descend -fallback}} e]
        xschem wait_unmark $mark
        if {$GUI} { update }
        set seg [string range [rbin $::LF] $n0 end]
        set live {} ; set notes 0 ; set order {}
        foreach l [split [string trim $seg] \n] {
            if {[string index $l 0] ne {#} && [string match {*descend*} $l]} { lappend live $l }
            if {$l eq {# not going down while a point of a campaign runs: xschem descend}} { incr notes ; lappend order note }
            if {[string match {xschem select_at *} $l]} { lappend order click }
        }
        check "B2103-L1 THE SESSION LOG AFTER TWO WAYS DOWN THAT WERE NOT ENTERED (the key's command, the menu's entry) while a point runs: no live line of a way down; one comment says what was not done (the block selected by the click; the command's answer; the menu's entry raised; live lines of a way down; comments; the click's line stands before the comment)" \
            [list $clicked $d1 $rc $live $notes $order] [list 1 0 0 {} 1 {click note}]
        set sf [file join $scratch seg.log]
        set f [open $sf w] ; fconfigure $f -translation binary ; puts -nonewline $f $seg ; close $f
        xschem unselect_all
        set ok 0 ; catch {set ok [replay_action_log_run $sf]}
        if {$GUI} { update }
        check "B2103-L2 A REPLAY OF THAT PART OF THE LOG, on the bench: it selects the block and ends on the bench, where the session stayed (the replay's answer; level and sheet)" \
            [list $ok [at]] [list 1 {0 tb.sch}]
        set g 0
        while {[xschem get currsch] > 0 && [incr g] < 5} { xschem go_back 0 }
        xschem unselect_all
        file delete -force $sf
        set ::UNDER {}
        set ::ase::campaign_live [dict create]
        unset -nocomplain ::ase::campaign_wait_win
    }
    # not busy: the way down goes down and says nothing of this
    set ::UNDER {what point n 2 at 0 session s sim 1}
    set ::said {}
    set d [down x1]
    check "B2103-U4 THE WINDOW NOT BUSY: the way down goes down, whatever ASE-L runs (answer; level and sheet; the sentence said)" \
        [list $d [at] [said {*not going down*}]] [list 1 {1 blk.sch} 0]
    xschem go_back 0
    catch {set ::ase::campaign_live $live0}
    unset -nocomplain ::ase::campaign_wait_win
    rename ::ase::campaign_under_way {}
    if {$have} { rename ::ase::campaign_under_way_2103 ::ase::campaign_under_way }
    xschem set_modify 0
}

# ---- with a display: the card's road, the product's own Re-run Point
if {!$GUI} {
    puts "skip: B2103-P1 B2103-P2 B2103-P3 B2103-P4 B2103-P9 a point run again from Campaign Results needs a display (the windows of ASE-L)"
} else {
group P {
    cr_setup
    cr_results $gkey
    ase::ui::campaign_dialog $gkey
    t_until [list winfo ismapped $::gtop.camp] 8000 ; update
    set ::cr_mode product
    # from inside the block, the bench's autosave file read-only: the trip of the point ends
    # above, on the bench, and its sentence stands in the status line
    set road [cr_road 1]
    wfile $::HOLDF 1 ; catch {file delete $::TALLYF}
    cr_when_sim {
        set a [dict create]
        dict set a at0 [at]
        dict set a stale [sline]
        dict set a sem [xschem get semaphore]
        # the file can be written again: the reason that stands is no longer true
        catch {file attributes $::MBF -permissions 0644}
        dict set a writable [file writable $::MBF]
        set f0 [rbin $::MBF]
        set ::said {} ; set ::descend_refused_msg {} ; set ::descend_refused_brief {}
        # the user's key (Ctrl-x in the Cadence-style keys runs this command)
        sel x1
        dict set a d1 [xschem descend -fallback] ; update
        dict set a e1 [xschem get descend_error]
        dict set a l1 [sline]
        dict set a n1 [said $::M_POINT]
        dict set a old [list $::descend_refused_msg $::descend_refused_brief]
        # pressed again; then the key `e` of the default keys, through the engine's key arm
        dict set a d2 [xschem descend -fallback] ; update
        dict set a n2 [said $::M_POINT]
        catch {xschem statusmsg { }}
        catch {xschem callback [xschem get current_win_path] 2 50 50 101 0 0 0} ; update
        dict set a l3 [sline]
        dict set a n3 [said $::M_POINT]
        dict set a at1 [list [at] [xschem get modified] [expr {[rbin $::MBF] eq $f0}] [xschem get semaphore]]
        xschem unselect_all
        return $a
    }
    set res {} ; set rc [catch {set res [ase::ui::campres_rerun $::gkey]} e] ; update
    t_until {expr {[xschem get semaphore] == 0}} 8000 ; update
    set a $::simsaw
    if {[string match RAISED:* $a] || $a eq {}} {
        check "B2103-P1 THE POINT WAS HELD AND THE PRESSES WERE MADE WHILE IT RAN" [list $rc $a] [list 0 held]
    } else {
        check "B2103-P1 A POINT OF A CAMPAIGN RUN AGAIN FROM INSIDE A BLOCK (the bench edited, its autosave file read-only: the window is on the bench meanwhile), THE FILE MADE WRITABLE WHILE THE POINT RUNS, THE WAY DOWN PRESSED: before the press the status line still reads the earlier refusal about the autosave file; the press is not entered and says the true reason, a point is running ({went into the block before, the point ran}; on the bench, busy; the line that stood; the file writable; the press: answer, reason, the status line, the sentence in the Command window; the earlier refusal's sentence not said anew)" \
            [list [list $road $rc] [list [dict get $a at0] [expr {[dict get $a sem] > 0}]] [dict get $a stale] [dict get $a writable] \
                  [list [dict get $a d1] [dict get $a e1] [dict get $a l1] [dict get $a n1]] [dict get $a old]] \
            [list {1 0} {{0 bench.sch} 1} $STALE 1 [list 0 busy $B_POINT 1] {{} {}}]
        check "B2103-P2 ...PRESSED AGAIN, AND THE KEY `e`: the status line says it at every press, the Command window once for the point; the window stays on the bench with its `*`, the autosave file byte for byte, the window still busy (the second press: answer, the sentence so far; the key: the status line, the sentence so far; {level and sheet, `*`, the file as it was, busy})" \
            [list [list [dict get $a d2] [dict get $a n2]] [list [dict get $a l3] [dict get $a n3]] \
                  [lreplace [dict get $a at1] 3 3 [expr {[lindex [dict get $a at1] 3] > 0}]]] \
            [list {0 1} [list $B_POINT 1] {{0 bench.sch} 1 1 1}]
    }
    # the point has ended: the way down goes down, and nothing more is said about a point
    set ::said {} ; set ::descend_refused_msg {}
    set d [down x1] ; update
    check "B2103-P3 THE POINT HAS ENDED: the window is not busy, the way down goes down and nothing is refused (the point's status; busy; the answer; level and sheet; a refusal said)" \
        [list [expr {[dict exists $res status] ? [dict get $res status] : $e}] [xschem get semaphore] $d [at] \
              [list [said {*not going down*}] $::descend_refused_msg]] \
        [list done 0 1 {1 mblk.sch} {0 {}}]
    # the same point run again later: said again (it is another run)
    set road [cr_road 0]
    wfile $::HOLDF 1 ; catch {file delete $::TALLYF}
    cr_when_sim {
        set ::said {}
        xschem unselect_all
        set d [xschem descend -fallback] ; update
        return [list [at] $d [xschem get descend_error] [said "Descend: not going down. A point of a campaign is being run again*"] [sline]]
    }
    set res {} ; set rc [catch {set res [ase::ui::campres_rerun $::gkey]} e] ; update
    t_until {expr {[xschem get semaphore] == 0}} 8000 ; update
    check "B2103-P4 THE SAME POINT RUN AGAIN LATER, from inside the block with the autosave file writable (the window is in the block while the point runs), THE WAY DOWN PRESSED THERE: the sentence is said again for this run ({level and sheet, answer, reason, the sentence in the Command window, the status line} while it ran)" \
        [list $rc $::simsaw] [list 0 [list {1 mblk.sch} 0 busy 1 $B_POINT]]
    check "B2103-P9 NOTHING RAISED IN THE BACKGROUND" $::t_bg {}
    cr_teardown
}
}
finish
