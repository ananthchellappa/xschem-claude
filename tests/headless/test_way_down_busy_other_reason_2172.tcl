# test_way_down_busy_other_reason_2172.tcl -- issue 2172 (doc/claude/issues/2172-*.md; the card
# `a-way-down-pressed-in-a-window-busy-for-another-reason-says-nothing`, answered `cure`).
#
# Before: a way down pressed in a window that is busy with another command (the dialog of a
# key or of a menu's command waits in it, a wait of another feature holds it) was not entered
# and said nothing; issue 2103 gave the true reason only where a campaign of ASE-L, or a point
# of one, holds the window. A press that came through a wrapper of the session log (the command
# palette's `Push schematic`, a line typed in the Command window) left its live line there,
# and a replay of the log went down where the session had stayed. Now the rule of issue 2103
# holds there too (descend_busy_other_say, src/xschem.tcl; descend_busy_say() and
# descend_clear_error(), src/actions.c): the short form in the status line at every press, the
# whole sentence in the Command window once, and one comment in the session log.
#
#   D2172-U*  both arms: the window marked busy (`xschem wait_mark`), nothing of a campaign
#   D2172-D*  with a display: Shift+B's dialog `Text input` waits, and a way down is pressed
#   D2172-L*  the session log and its replay (a session started with --logdir, a display)
#
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R12-D-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name way_down_busy_other_2172
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] new_tab_doors_fixture_2109.tcl]

set BRIEF {Not going down: another command is under way in this window. Close its dialog or let it end, then go down again.}
set WHOLE {Descend: not going down. Another command is under way in this window: close its dialog, or let it end, then go down again. Nothing was changed.}
set WSYM  {Descend symbol: not going down. Another command is under way in this window: close its dialog, or let it end, then go down again. Nothing was changed.}
set B_POINT {Not going down: a point of a campaign is being run again. Wait for it to end, then go down again.}
# how often the whole sentence of this issue was given to the Command window
proc told {} { return [llength [lsearch -all -glob $::said {*: not going down. Another command is under way in this window: *}]] }
proc calm {} { quiet ; unset -nocomplain ::descend_busy_said ; set ::descend_busy_msg {} }

# ---- both arms: the busy mark, nothing of a campaign under way
group U {
    fresh
    del RD
    set f0 [rbin $TBB]
    calm
    set mark [xschem wait_mark]
    sel x1
    set d1 [xschem descend -fallback]
    set e1 [xschem get descend_error]
    set l1 [sline] ; set n1 [told]
    catch {xschem statusmsg { }}
    set d2 [xschem descend]
    set l2 [sline] ; set n2 [told]
    catch {xschem statusmsg { }}
    set d3 [xschem descend_symbol]
    set l3 [sline] ; set n3 [told]
    set m3 {} ; catch {set m3 $::descend_busy_msg}
    set s3 [lindex [xschem selected_set] 0]
    xschem wait_unmark $mark
    check "D2172-U1 THE WINDOW BUSY FOR ANOTHER REASON (a wait's mark, nothing of a campaign), THE WAY DOWN PRESSED THREE TIMES: not entered, as before (0, `busy`), and now one sentence: the short form in the status line at every press, the whole sentence in the Command window once (the first press: answer, reason, the status line, told so far; the second: answer, the status line, told so far; `Descend symbol`: answer, the status line, told so far, its own first words; level and sheet, `*`, the block still selected; the autosave file as it was)" \
        [list [list $d1 $e1 $l1 $n1] [list $d2 $l2 $n2] [list $d3 $l3 $n3 [expr {$m3 eq $WSYM}]] \
              [list [at] [xschem get modified] $s3] [expr {[rbin $TBB] eq $f0}]] \
        [list [list 0 busy $BRIEF 1] [list 0 $BRIEF 1] [list 0 $BRIEF 1 1] {{0 tb.sch} 1 x1} 1]
    check "D2172-U1b THE WHOLE SENTENCE AS THE COMMAND WINDOW WAS GIVEN IT at the first press (a literal)" \
        [lsearch -all -inline -glob $::said {*not going down*}] [list $WHOLE]

    # the keys of the engine's own arms
    foreach {row key verb name} {U2 101 Descend {the key `e`} U3 105 {Descend symbol} {the key `i`}} {
        calm
        set mark [xschem wait_mark]
        sel x1
        set rc [catch {xschem callback [xschem get current_win_path] 2 50 50 $key 0 0 0} r]
        upd
        set got [list $rc [sline] [told] [string match "$verb: not going down. Another command is under way*" $::descend_busy_msg] \
                      [at] [xschem get modified] [expr {[rbin $TBB] eq $f0}]]
        xschem wait_unmark $mark
        xschem unselect_all
        check "D2172-$row THE WINDOW BUSY FOR ANOTHER REASON, [string toupper $name] PRESSED (the engine's own arm of the key): not entered, and the sentence is said (raised; the status line; the whole sentence in the Command window once; it begins `$verb:`; level and sheet; `*`; the file as it was)" \
            $got [list 0 $BRIEF 1 1 {0 tb.sch} 1 1]
    }

    # the Descend form's OK (the way down of the Cadence-style keys and menus): the sentence,
    # and with a display not the form's own raw line under it, at the first press or later
    calm
    set mark [xschem wait_mark]
    sel x1
    set rc1 [catch {uplevel #0 {hi_descend_finish x1 schematic {} 0 here}} r1] ; upd
    set t1 [told] ; set raw1 [said {^hi_descend: cannot descend into x1 \(busy\)}] ; set l1 [sline]
    catch {xschem statusmsg { }}
    set rc2 [catch {uplevel #0 {hi_descend_finish x1 schematic {} 0 here}} r2] ; upd
    set t2 [told] ; set raw2 [said {^hi_descend: cannot descend into x1 \(busy\)}] ; set l2 [sline]
    xschem wait_unmark $mark
    xschem unselect_all
    set RAW [expr {$GUI ? 0 : 1}]
    check "D2172-U9 THE DESCEND FORM'S OK IN THE BUSY WINDOW, PRESSED TWICE: not entered, the sentence by its rule, and with a display the form's own line `hi_descend: cannot descend into x1 (busy)` is not said under it (without a display that line is still said, as for the other refusals) (the first press: raised, answer, the whole sentence told so far, the raw lines so far, the status line; the second: the same; level and sheet)" \
        [list [list $rc1 $r1 $t1 $raw1 $l1] [list $rc2 $r2 $t2 $raw2 $l2] [at]] \
        [list [list 0 0 1 $RAW $BRIEF] [list 0 0 1 [expr {2 * $RAW}] $BRIEF] {0 tb.sch}]

    # once in the Command window: again only after a way down was next entered
    calm
    set trail {}
    set mark [xschem wait_mark] ; sel x1
    xschem descend ; lappend trail [told]
    xschem descend ; lappend trail [told]
    xschem wait_unmark $mark
    catch {xschem statusmsg { }}
    set mark [xschem wait_mark]
    xschem descend ; lappend trail [told] [sline]
    xschem wait_unmark $mark
    set dn [down x1] ; set lvl [at] ; set stale [expr {[sline] eq $BRIEF}]
    xschem go_back 0
    set mark [xschem wait_mark] ; sel x1
    xschem descend ; lappend trail [told]
    xschem wait_unmark $mark
    xschem unselect_all
    check "D2172-U4 ONCE IN THE COMMAND WINDOW, AND AGAIN AFTER A WAY DOWN WAS ENTERED: two presses in one busy stretch, one press in a second stretch with no way down between (the status line says it there), then a way down that goes down, the way up, and a press in a third stretch (told after each of the first two presses; told and the status line in the second stretch; the way down between went down; told after the press in the third stretch)" \
        [list $trail $dn $lvl] [list [list 1 1 1 $BRIEF 2] 1 {1 blk.sch}]
    check "D2172-U4b THE CURE FOLLOWED: the window free again, the way down goes down, and the status line no longer says `Not going down` one level down (the short form still in the status line after the way down that went down)" \
        $stale 0

    # where a campaign holds THIS window the sentence is issue 2103's, as before; and the
    # two sentences do not hide each other
    set have [llength [info commands ::ase::campaign_under_way]]
    if {$have} { rename ::ase::campaign_under_way ::ase::campaign_under_way_2172 }
    set ::UNDER {what point n 2 at 0 session s sim 1}
    proc ::ase::campaign_under_way {} { return $::UNDER }
    set live0 {} ; catch {set live0 $::ase::campaign_live}
    set ::ase::campaign_live [dict create 81 $::UNDER]
    set ::ase::campaign_wait_win [xschem get current_win_path]
    calm
    set mark [xschem wait_mark] ; sel x1
    xschem descend ; set a [list [sline] [told] [llength [lsearch -all -glob $::said {*A point of a campaign is being run again*}]]]
    # the point has ended and the window is busy with something else
    set ::UNDER {} ; set ::ase::campaign_live [dict create]
    xschem descend ; set b [list [sline] [told]]
    xschem wait_unmark $mark
    check "D2172-U5 (guard) A POINT OF A CAMPAIGN HOLDS THIS WINDOW: the sentence is issue 2103's, not this one; when the point has ended and the window is still busy, this one is said whole (while the point runs: the status line, this sentence told, the point's sentence told; after it: the status line, this sentence told)" \
        [list $a $b] [list [list $B_POINT 0 1] [list $BRIEF 1]]
    # a point runs in ANOTHER window, this window is busy with a wait of its own
    set ::UNDER {what point n 2 at 0 session s sim 1}
    set ::ase::campaign_live [dict create 82 $::UNDER]
    set ::ase::campaign_wait_win .another.drw
    calm
    set mark [xschem wait_mark] ; sel x1
    set d [xschem descend -fallback]
    set got [list $d [xschem get descend_error] [sline] [told] [llength [lsearch -all -glob $::said {*point of a campaign*}]]]
    xschem wait_unmark $mark
    check "D2172-U6 THIS WINDOW BUSY WITH A WAIT OF ITS OWN WHILE A POINT RUNS IN ANOTHER WINDOW: not entered, and the sentence is this window's own reason, not the point (answer, reason, the status line, this sentence told, the point named)" \
        $got [list 0 busy $BRIEF 1 0]
    unset -nocomplain ::ase::campaign_wait_win
    set ::UNDER {} ; set ::ase::campaign_live [dict create]
    catch {set ::ase::campaign_live $live0}
    rename ::ase::campaign_under_way {}
    if {$have} { rename ::ase::campaign_under_way_2172 ::ase::campaign_under_way }

    # a walk of a feature or a script's own form is no press: nothing is said, as before
    calm
    set mark [xschem wait_mark] ; sel x1
    set walks {}
    foreach wform {{xschem descend -stay -inst x1} {xschem descend -inst x1} {xschem descend -own -inst x1} {xschem descend 0 2} {xschem descend_symbol -inst x1}} {
        catch {xschem statusmsg { }}
        set d [uplevel #0 $wform]
        lappend walks [list $d [xschem get descend_error] [told] [string match {Not going down*} [sline]]]
    }
    xschem wait_unmark $mark
    check "D2172-U8 (guard) A WALK'S FORM IN THE BUSY WINDOW (`-stay`, a block by name with `-inst`, `-own`, a sheet's number with a title word, `descend_symbol -inst`): not entered, 0 and `busy`, and NOTHING is said: nobody pressed a way down (for each form: answer, reason, told, a refusal in the status line)" \
        $walks [list {0 busy 0 0} {0 busy 0 0} {0 busy 0 0} {0 busy 0 0} {0 busy 0 0}]

    # not busy: the way down goes down and says nothing of this
    calm
    set d [down x1]
    check "D2172-U7 (guard) THE WINDOW NOT BUSY: the way down goes down and nothing of this is said (answer; level and sheet; told; the status line names no refusal)" \
        [list $d [at] [told] [string match {Not going down*} [sline]]] [list 1 {1 blk.sch} 0 0]
    xschem go_back 0
    xschem set_modify 0
}

# ---- with a display: the dialog of a key waits, and a way down is pressed by each door
proc d_press {door} {
    sel x1
    set f0 [focus]
    calm
    set s0 [stands]
    set ::d_before [list [expr {[xschem get semaphore] > 0}] [winfo exists .dialog]]
    set b0 [logsize]
    if {[catch {uplevel #0 $door} e]} { set ::d_rc "RAISED:$e" } else { set ::d_rc ran }
    catch {update}
    set first [list [sline] [told]]
    catch {uplevel #0 $door} ; catch {update}
    set ::d_seen [list $first [list [sline] [told]] $::boxes]
    set ::d_after [list [expr {[stands] eq $s0}] [winfo exists .dialog] [expr {[focus] eq $f0}]]
    set ::d_slice [logslice $b0]
}
group D {
    if {!$GUI} {
        puts "skip: D2172-D1 D2172-D2 D2172-D3 D2172-D4 D2172-D5 D2172-D9 a dialog that waits needs a display"
    } else {
        foreach {row door name kb} {
            D1 {xschem callback .drw 2 300 300 101 0 0 0} {the key `e` (the engine's arm)} 1
            D2 {menu_action_logged {xschem descend -fallback}} {`Push schematic` as the command palette and the toolbar run it} 1
            D3 {ciw_type {xschem descend}} {`xschem descend` typed in the Command window} -
            D4 {hi_descend_finish x1 schematic {} 0 here} {the Descend form's OK} 1
            D5 {ciw_type {xschem descend_symbol}} {`xschem descend_symbol` typed in the Command window} -
        } {
            fresh ; del RD ; set w0 [cur]
            set sem0 [xschem get semaphore]
            set ::d_rc {} ; set ::d_before {} ; set ::d_seen {} ; set ::d_after {} ; set ::d_slice {}
            set did [while_dialog $KEYB [list d_press $door]]
            set sem1 [expr {[xschem get semaphore] == $sem0}]
            # a line typed in the Command window takes the keyboard there: not read for those rows
            if {$kb eq {-}} { set ::d_after [lreplace $::d_after 2 2 -] }
            check "D2172-$row SHIFT+B'S DIALOG `Text input` WAITS, THEN $name, PRESSED TWICE: not entered, the short form in the status line at each press, the whole sentence in the Command window once, no box, and nothing else ({the dialog came and the press ran}; {the window marked, the dialog up}; {the first press: the status line, told; the second: the status line, told; boxes}; {everything as it was; the dialog still up; the keyboard where it was}; the window's mark after the dialog is closed; level and sheet)" \
                [list [list $did $::d_rc] $::d_before $::d_seen $::d_after $sem1 [at]] \
                [list {done ran} {1 1} [list [list $BRIEF 1] [list $BRIEF 1] 0] [list 1 1 $kb] 1 {0 tb.sch}]
            if {$row eq {D2}} { set ::slice_palette $::d_slice }
            if {$row eq {D3}} { set ::slice_typed $::d_slice }
            if {$row eq {D5}} { set ::slice_sym $::d_slice }
            tabs_gone $w0
            xschem set_modify 0
        }
        check "D2172-D9 NOTHING RAISED IN THE BACKGROUND" $::BG {}
    }
}

# ---- the session log: the way down that was not made is one comment, no live line
proc livelines {seg} {
    set o {}
    foreach l [split [string trim $seg] \n] { if {[string index $l 0] ne {#} && [string trim $l] ne {}} { lappend o $l } }
    return $o
}
proc notes {seg} {
    set o {}
    foreach l [split [string trim $seg] \n] { if {[string match {# declined: *} $l]} { lappend o $l } }
    return $o
}
group L {
    if {!$GUI || $LOG eq {}} {
        puts "skip: D2172-L1 D2172-L2 D2172-L3 D2172-L4 D2172-L5 the session log is not open on this run (it runs with --logdir, with a display)"
    } else {
        check "D2172-L1 THE SESSION LOG AFTER `Push schematic` WAS PRESSED TWICE THROUGH THE LOG'S WRAPPER WHILE THE DIALOG WAITED (row D2): no live line of a way down, and one comment, the form of a door that was stopped (live lines of a way down; the comments)" \
            [list [lsearch -all -inline -glob [livelines $::slice_palette] {*descend*}] [notes $::slice_palette]] \
            [list {} {{# declined: xschem descend}}]
        check "D2172-L2 THE SAME AFTER `xschem descend` WAS TYPED TWICE IN THE COMMAND WINDOW (row D3): no live line, one comment, and the Command window adds no line of its own (live lines; the comments)" \
            [list [livelines $::slice_typed] [notes $::slice_typed]] [list {} {{# declined: xschem descend}}]
        check "D2172-L3 THE SAME FOR `xschem descend_symbol` TYPED (row D5): the comment names that command (live lines; the comments)" \
            [list [livelines $::slice_sym] [notes $::slice_sym]] [list {} {{# declined: xschem descend_symbol}}]
        # a click selects the block, the window is busy, the way down is pressed: the click's
        # line stands before the comment, and a replay of that part ends on the bench
        fresh ; set w0 [cur] ; calm
        set n0 [logsize]
        xschem unselect_all
        set sx [expr {int((500 + [xschem get xorigin]) / [xschem get zoom])}]
        set sy [expr {int((0 + [xschem get yorigin]) / [xschem get zoom])}]
        catch {xschem callback $w0 4 $sx $sy 0 1 0 0 ; xschem callback $w0 5 $sx $sy 0 1 0 256}
        update
        set clicked [xschem get lastsel]
        set mark [xschem wait_mark]
        set rc [catch {menu_action_logged {xschem descend -fallback}} e]
        xschem wait_unmark $mark
        update
        set seg [logslice $n0]
        set order {}
        foreach l [split [string trim $seg] \n] {
            if {$l eq {# declined: xschem descend}} { lappend order note }
            if {[string match {xschem select_at *} $l]} { lappend order click }
        }
        check "D2172-L4 A CLICK ON THE BLOCK, THEN THE WAY DOWN THROUGH THE LOG'S WRAPPER IN THE BUSY WINDOW: the click's line stands before the comment, and no live line of a way down (the block selected by the click; raised; live lines of a way down; the order)" \
            [list $clicked $rc [lsearch -all -inline -glob [livelines $seg] {*descend*}] $order] [list 1 0 {} {click note}]
        fresh ; xschem unselect_all
        set ok [replay_slice $seg] ; update
        check "D2172-L5 A REPLAY OF THAT PART OF THE LOG, on the bench: it selects the block and ends on the bench, where the session stayed (the replay's answer; level and sheet; what is selected)" \
            [list $ok [at] [lindex [xschem selected_set] 0]] [list 1 {0 tb.sch} x1]
        xschem unselect_all
        xschem set_modify 0
    }
}

# ---- THE JOIN WITH ISSUE 2174 (a refusal's line comes down when its cause is gone): this
# line has a cause of its own, the fourth (`command`), which ends where the window's busy
# count is 0 again (window_mark_free(), src/xinit.c); and "the whole sentence was told" is a
# fact of the WINDOW (xctx->descend_busy_other_told), not of the program.
#   D2172-J1  both arms: the line stays while a second wait still holds the window and comes
#             down when the last one has ended
#   D2172-J2  a newer line stays
#   D2172-J3  the other three causes are not ended by the window's count, nor this one by theirs
#   D2172-J4  two tabs, both busy: each is told once; a way down entered in one does not make
#             the other, which was never free, be told again
#   D2172-J7  ASE-L's trip home (issue 2177) in a busy window: silent, nothing in the session log
#   D2172-J5  with a display: Shift+B's dialog is closed, and the line is gone at once
#   D2172-J6  with a display: a newer line said while the dialog waits stays after it
set NEWER {A newer line of another command}
group J {
    fresh ; calm
    set m1 [xschem wait_mark] ; set m2 [xschem wait_mark]
    sel x1
    set d [xschem descend]
    set a [sline]
    xschem wait_unmark $m1
    set b [list [xschem get semaphore] [sline]]
    xschem wait_unmark $m2
    set c [list [xschem get semaphore] [sline]]
    check "D2172-J1 (the join with issue 2174) THE LINE COMES DOWN WITH ITS CAUSE: two waits hold the window, the way down is pressed, one wait ends (the window is still busy: the line stays), the other ends (the window is free: the line is gone, with no move of the mouse and no wait for its hold) (the answer; the line after the press; {the count, the line} after the first wait ended; the same after the second)" \
        [list $d $a $b $c] [list 0 $BRIEF [list 1 $BRIEF] [list 0 {}]]

    calm
    set m [xschem wait_mark] ; sel x1
    xschem descend
    xschem statusmsg -hold $NEWER
    xschem wait_unmark $m
    check "D2172-J2 A NEWER LINE STAYS: after the press another line is said in the window; the end of the wait leaves it (the count; the line)" \
        [list [xschem get semaphore] [sline]] [list 0 $NEWER]

    set kept {}
    foreach cause {autosave down busy} {
        xschem statusmsg -hold -refusal $cause "a refusal's line of the cause $cause"
        set m [xschem wait_mark] ; xschem wait_unmark $m
        lappend kept [sline]
    }
    calm
    set m [xschem wait_mark] ; sel x1
    xschem descend
    set n [list [xschem statusmsg -down autosave] [xschem statusmsg -down down] [xschem statusmsg -down busy]]
    set l1 [sline]
    xschem wait_unmark $m
    check "D2172-J3 THE OTHER THREE CAUSES ARE UNTOUCHED: a line of `autosave`, of `down` and of `busy` each stands after a wait in its window has begun and ended; and the end of each of those causes leaves this line, which then comes down with the wait (the three lines after a wait; how many lines the three ends took down; this line after them; after the wait ended)" \
        [list $kept $n $l1 [sline]] \
        [list [list {a refusal's line of the cause autosave} {a refusal's line of the cause down} {a refusal's line of the cause busy}] {0 0 0} $BRIEF {}]

    # ASE-L's trip home (ase::hier_redescend, issue 2177: its forms are `-fallback -inst <name>
    # <form>` and, where the level was asked, the titled form) in a window busy for another
    # reason: a walk, not a press
    fresh ; calm
    set z0 [logsize]
    set m [xschem wait_mark]
    set trips {}
    foreach ask {0 1} {
        catch {xschem statusmsg { }}
        set rc [catch {ase::hier_redescend {x1} 1 {} $ask} e]
        lappend trips [list $rc [xschem get descend_error] [told] [string match {Not going down*} [sline]] [at]]
    }
    xschem wait_unmark $m
    set seg [logslice $z0]
    check "D2172-J7 (the join with issue 2177) ASE-L'S TRIP HOME IN A WINDOW BUSY FOR ANOTHER REASON (ase::hier_redescend, the plain trip and the one that asks): the way down is not entered (the trip's own error tells its caller), and NOTHING of this issue is said or written: no sentence in the Command window, no `Not going down` in the status line, no line and no comment in the session log (for each: the trip raised; the reason; told; a refusal in the status line; level and sheet; then the session log's live lines and its comments of a door that was stopped, both empty also where no log is open)" \
        [list $trips [livelines $seg] [notes $seg]] [list [list {1 busy 0 0 {0 tb.sch}} {1 busy 0 0 {0 tb.sch}}] {} {}]

    # two tabs, both busy with a wait of their own. A tab that is busy is not left by a
    # switch (switch_tab(), src/xinit.c), so the road is the one of issue 2078: a new tab is
    # made while the first is busy and comes in front
    set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
    set ::tabbed_interface 1
    if {$GUI} { catch {setup_tabbed_interface} ; update }
    fresh ; set w0 [cur] ; calm
    set trail {}
    set ma [xschem wait_mark] ; sel x1
    xschem descend ; lappend trail [told]
    xschem new_schematic create {} $OTH ; upd
    set w1 [cur]
    set mb [xschem wait_mark]
    xschem descend ; lappend trail [told]
    xschem descend ; lappend trail [told]
    # the second tab is free again: its line comes down, and a way down is entered there (a
    # resistor: entered, then refused for what it is); the first tab was never free
    xschem wait_unmark $mb
    set lb [sline]
    xschem select instance 0
    set d1 [xschem descend] ; set e1 [xschem get descend_error]
    xschem unselect_all
    to $w0
    set back [expr {[cur] eq $w0}]
    xschem descend ; lappend trail [told] ; set la [sline]
    xschem wait_unmark $ma
    set la2 [sline]
    # a way down entered in the first tab: the next busy stretch there is told again
    set dn [down x1] ; xschem go_back 0
    set ma [xschem wait_mark] ; sel x1
    xschem descend ; lappend trail [told]
    xschem wait_unmark $ma
    check "D2172-J4 TOLD ONCE PER WINDOW: the first tab is busy and the way down is pressed there; a second tab is made, is busy too, and the way down is pressed there twice; its wait ends and a way down is entered there; back in the first tab, which was never free, the way down is pressed again; then its wait ends, a way down goes down there and comes up, and a press in its next busy stretch ({two tabs; the first tab came back in front}; the whole sentence told so far after each of the five presses: one for each tab, none for the press that follows in the second, NONE for the first tab after the second was told and a way down was entered there, one more after the first tab's own way down; the second tab's line when its wait ended; its way down there: answer, entered (the reason is not `busy`); the first tab's line at its second press and when its wait ended; the way down between went down)" \
        [list [list [expr {$w1 ne $w0}] $back] $trail $lb [list $d1 [expr {$e1 ne {busy}}]] [list $la $la2] $dn] \
        [list {1 1} {1 2 2 2 3} {} {0 1} [list $BRIEF {}] 1]
    tabs_gone $w0
    xschem unselect_all ; xschem set_modify 0
    set ::tabbed_interface $tabs0
    if {$GUI} { catch {setup_tabbed_interface} ; update }

    if {!$GUI} {
        puts "skip: D2172-J5 D2172-J6 D2172-J9 a dialog that waits needs a display"
    } else {
        fresh ; set w0 [cur]
        set ::d_rc {} ; set ::d_before {} ; set ::d_seen {} ; set ::d_after {} ; set ::d_slice {}
        set did [while_dialog $KEYB [list d_press {xschem callback .drw 2 300 300 101 0 0 0}]]
        set l1 [sline]
        check "D2172-J5 SHIFT+B'S DIALOG `Text input` WAITS, THE KEY `e` IS PRESSED, THE DIALOG IS CLOSED: the line `Not going down: another command is under way ...` is gone at once: the command has ended (it stood for the rest of its hold and until the next move of the mouse) ({the dialog came and the press ran}; {the window marked, the dialog up}; the line at the second press; the window's count after the dialog is closed; the status line still says `Not going down`)" \
            [list [list $did $::d_rc] $::d_before [lindex $::d_seen 1 0] [xschem get semaphore] [string match {Not going down*} $l1]] \
            [list {done ran} {1 1} $BRIEF 0 0]
        tabs_gone $w0 ; xschem set_modify 0
        fresh ; set w0 [cur]
        set ::d_rc {} ; set ::d_before {} ; set ::d_seen {} ; set ::d_after {} ; set ::d_slice {}
        set did [while_dialog $KEYB {d_press {xschem callback .drw 2 300 300 101 0 0 0} ; xschem statusmsg -hold $::NEWER}]
        check "D2172-J6 A NEWER LINE SAID WHILE THE DIALOG WAITS STAYS after the dialog is closed ({the dialog came and the press ran}; the line at the second press; the window's count after the dialog is closed; the line then)" \
            [list [list $did $::d_rc] [lindex $::d_seen 1 0] [xschem get semaphore] [sline]] \
            [list {done ran} $BRIEF 0 $NEWER]
        tabs_gone $w0 ; xschem set_modify 0
        check "D2172-J9 NOTHING RAISED IN THE BACKGROUND" $::BG {}
    }
}

finish
