# test_descend_command_says_why_when_busy_2111.tcl -- issue 2111
# (doc/claude/issues/2111-*.md; the card `descend-forms-command-pressed-while-the-window-is-
# busy-says-nothing`, answered `say`).
#
# Before: the command of the Descend form (`hi_descend ...`, src/xschem.tcl) returned at once
# when the window was busy with more than one command (a count of 2 or more): nothing was
# asked or made, and nothing was said. Now it says the sentence of the doors into a new tab
# (newwin_busy_say) when its target is a new tab or a new window; with the target `current`
# and with no argument (the form itself) it stays silent, as before.
#
#   T2111-D1 D2  target=new_tab, target=new_window: the sentence, once, and nothing else
#   T2111-D3 D4  (guards) target=current and the bare command: silent, as before
#   T2111-D5     (guard) a window that is not busy: the command opens the tab, as before
#   T2111-L1 L2  the line typed in the Command window: the session log, and a replay of
#                that part of it (run with --logdir)
#   T2111-F1     two commands wait for real (a run's wait and the form of Tools > Insert text)
#
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R11-D-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name descend_busy_2111
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] new_tab_doors_fixture_2109.tcl]

set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
set ::tabbed_interface 1
if {$GUI} { catch {setup_tabbed_interface} ; update }
set SHORT {Close the dialog of the command under way first, or let it end (Descend)}

# the window busy with two commands (the count the command's own guard asks): on both arms
group D {
    foreach {row cmd name exp} {
        D1 {hi_descend target=new_tab inst=x1} {target=new_tab (the Descend form's New tab)} 1
        D2 {hi_descend target=new_window mode=readonly} {target=new_window mode=readonly (what the Cadence-style Ctrl-Shift-x runs)} 1
        D3 {hi_descend target=current inst=x1} {target=current} 0
        D4 {hi_descend} {no argument (the command that opens the form)} 0
    } {
        fresh ; del RD ; sel x1
        quiet
        set s0 [stands]
        set sem0 [xschem get semaphore]
        xschem set semaphore [expr {$sem0 + 2}]
        set rc [catch {uplevel #0 $cmd} r]
        xschem set semaphore $sem0
        upd
        set form 0 ; if {$GUI} { set form [winfo exists .hi_descend] ; catch {destroy .hi_descend} }
        if {$exp} {
            check "T2111-$row THE WINDOW BUSY WITH TWO COMMANDS, `$cmd`, $name: THE SENTENCE, once, in the Command window and its short form in the status line; nothing is asked, opened or changed (raised; answer; `Already open` asked; boxes; the sentence said; it names the door; the status line; the form up; everything as it was)" \
                [list $rc $r $::asked $::boxes [said $BUSY_CIW] [said {nothing was opened \(Descend\)$}] [expr {!$GUI || [sline] eq $SHORT}] $form [expr {[stands] eq $s0}]] \
                {0 {} 0 0 1 1 1 0 1}
        } else {
            check "T2111-$row (guard) THE WINDOW BUSY WITH TWO COMMANDS, `$cmd`, $name: silent, as before: nothing said, asked, opened or changed (raised; answer; `Already open` asked; boxes; lines said; the form up; everything as it was)" \
                [list $rc $r $::asked $::boxes [llength $::said] $form [expr {[stands] eq $s0}]] \
                {0 {} 0 0 0 0 1}
        }
        xschem set_modify 0
    }
}

group F {
    if {!$GUI} {
        puts "skip: T2111-F1 T2111-D5 a form that waits and a new tab need a display"
    } else {
        # two commands wait for real: a run's wait (`xschem wait_mark`, what a campaign's wait
        # puts on the window) and, inside it, the form of Tools > Insert text
        fresh ; del RD ; set w0 [cur]
        set sem0 [xschem get semaphore]
        set tok {} ; catch {set tok [xschem wait_mark]}
        set ::f1 {}
        set did [while_dialog {xschem place_text} {
            sel x1 ; quiet ; set s0 [stands]
            set ::f1_sem [xschem get semaphore]
            set rc [catch {by_hand {hi_descend target=new_tab inst=x1}} r]
            catch {update}
            set ::f1 [list $rc $r $::asked $::boxes [said $::BUSY_CIW] [sline] [expr {[stands] eq $s0}] [winfo exists .dialog]]
        }]
        catch {xschem wait_unmark $tok}
        check "T2111-F1 A RUN'S WAIT AND THE FORM OF Tools > Insert text BOTH WAIT, THEN `hi_descend target=new_tab inst=x1`: the sentence and nothing else ({the form came and the command ran}; the window's count there at least 2; {raised; answer; `Already open` asked; boxes; the sentence said; the status line; everything as it was; the form still up}; the window's mark afterwards)" \
            [list $did [expr {$::f1_sem >= 2}] $::f1 [expr {[xschem get semaphore] == $sem0}]] \
            [list done 1 [list 0 {} 0 0 1 $SHORT 1 1] 1]
        tabs_gone $w0 ; xschem set_modify 0
        # a window that is not busy: the command opens the tab
        fresh ; sel x1
        quiet ; set n0 [xschem get ntabs]
        set rc [catch {hi_descend target=new_tab inst=x1 mode=edit} r] ; update
        check "T2111-D5 (guard) A WINDOW THAT IS NOT BUSY: `hi_descend target=new_tab inst=x1` opens the block in a new tab, as before (raised; answer; the sentence said; tabs made; where the new tab stands)" \
            [list $rc $r [said $BUSY_CIW] [expr {[xschem get ntabs] - $n0}] [at]] {0 1 0 1 {1 blk.sch}}
        tabs_gone $w0 ; xschem set_modify 0
        # the line typed in the Command window while the window is busy: what the session log gets
        if {$LOG eq {}} {
            puts "skip: T2111-L1 T2111-L2 the session log is not open on this run (it runs with --logdir)"
        } else {
            fresh ; del RD ; sel x1
            quiet ; set s0 [stands]
            set sem0 [xschem get semaphore]
            xschem set semaphore [expr {$sem0 + 2}]
            set l0 [llength [loglines]] ; set c0 [logcount] ; set b0 [logsize]
            set how [ciw_type "hi_descend target=new_tab inst=x1"] ; update
            set added [list [lrange [loglines] $l0 end] [logdeclined $c0]]
            set slice [logslice $b0]
            xschem set semaphore $sem0
            check "T2111-L1 `hi_descend target=new_tab inst=x1` TYPED IN THE COMMAND WINDOW WHILE THE WINDOW IS BUSY WITH TWO COMMANDS: the sentence, nothing opened, and THE SESSION LOG gets no live line for it, and the line as a comment (typed; the sentence said; everything as it was; {the log's new lines that are no comment; the comment})" \
                [list [string match typed* $how] [said $BUSY_CIW] [expr {[stands] eq $s0}] $added] {1 1 1 {{} {{# declined: hi_descend target=new_tab inst=x1}}}}
            xschem set_modify 0
            # a replay ends where the session ended: that part of the log given back with
            # the window not busy
            fresh ; del RD ; set w0 [cur] ; sel x1
            quiet ; set s0 [stands]
            set ok [replay_slice $slice] ; update
            check "T2111-L2 A REPLAY OF THE PART OF THE LOG WRITTEN AT THAT LINE, the window not busy: it opens no tab the session never had; the bench is as it was (replayed; everything as it was)" \
                [list $ok [expr {[stands] eq $s0}]] {1 1}
            tabs_gone $w0 ; xschem set_modify 0
        }
        check "T2111-F9 NOTHING RAISED IN THE BACKGROUND" $::BG {}
    }
}

set ::tabbed_interface $tabs0
if {$GUI} { catch {setup_tabbed_interface} ; update }
finish
