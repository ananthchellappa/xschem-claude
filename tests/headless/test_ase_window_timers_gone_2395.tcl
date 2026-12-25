# test_ase_window_timers_gone_2395.tcl -- issue 2395: a window of ASE-L that goes takes
# its delayed calls with it (doc/claude/issues/2395-*.md).
#
# Run:  tests/headless/run_suites.sh [--nogui] test_ase_window_timers_gone_2395
#
# Campaign Results answers a new size a moment later (ase::ui::campres_resized), and its
# Close button is a plain destroy: the call stayed pending for a window that was gone. A
# row at a suite's end that reads "no timer is pending" was then red or green by the
# machine's pace. The Select Results window's preview and tip, and the poll of the box
# that asks at a close while a run is under way, had the same shape.
#
#   D2395-P1  the hook of Campaign Results by itself (both arms): a call noted as
#             ase::ui::campres_resized notes it is cancelled and its note cleared at the
#             window's own event, with the note there and with the note already cleared
#             (the session's end); a child's event cancels nothing
#   D2395-P2  the hook of Select Results by itself (both arms): the preview and the tip
#             of this window go, the tip of another window stays
#   D2395-P3  the hook of the box that asks at a close while a run is under way (both
#             arms): its poll goes at the box's own event, not at a child's
#   D2395-W0  a Campaign Results that stays: the pending call is carried out, and a
#             button of the window destroyed meanwhile cancels nothing
#   D2395-W1  Campaign Results given another size and closed at once by its Close button
#   D2395-W2  the same, closed by Escape
#   D2395-W3  the same, destroyed as the window manager's close destroys it
#   D2395-W4  the same, gone with its session (Session > Close)
#   D2395-W5  the same, gone with its parent (the session window destroyed)
#   D2395-W7  a window built again where it stands carries the rule's script once
#   D2395-W6  after them no call of the rule is pending and nothing was said in the
#             background
#   D2395-S1  Select Results with a preview and a tip pending, gone with its session:
#             no call of either is pending, and nothing is written for the closed
#             session afterwards
#   D2395-S2  the same, closed by its own Close: as before, nothing pending
#   D2395-Q1  the box that asks at a close while a run is under way, answered: its poll
#             is not pending
#
# No row waits a fixed time for the case: the size is asked of the window manager, its
# arrival is the event the row goes on at (with a bound that names itself), and the
# window is destroyed in the same turn, before the event loop runs again.
# The rows W*, S* and Q1 need a display.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name ase_window_timers_gone_2395
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] campres_fixture_2087.tcl]
## a stand-in simulator is registered below: not into the user's own list
catch {test_sim_registry_isolate}
proc t_ans {args} {
    if {[catch {uplevel #0 $args} r]} { return "RAISED:[lindex [split $r \n] 0]" }
    return $r
}
# the delayed calls pending now whose command is `cmd`: their scripts
proc t_pending {cmd} {
    set o {}
    foreach id [after info] {
        set s {}
        catch {set s [lindex [after info $id] 0]}
        if {![catch {lindex $s 0} c] && $c eq $cmd} { lappend o $s }
    }
    return $o
}
proc t_n {cmd} { return [llength [t_pending $cmd]] }
proc t_note {name} { return [info exists ::ase::ui::dlg($name)] }

group P {
    set k {t2395/bench/state} ; set w .t2395none.campres
    # the note there (a Close button, the window manager's close)
    set ::ase::ui::dlg($k,campres,mv) [after 60000 [list ase::ui::campres_onscreen_later $k $w]]
    set a0 [t_n ase::ui::campres_onscreen_later]
    set r1 [t_ans ase::ui::campres_gone $k $w $w.tv]
    set a1 [list [t_n ase::ui::campres_onscreen_later] [t_note $k,campres,mv]]
    set r2 [t_ans ase::ui::campres_gone $k $w $w]
    set a2 [list [t_n ase::ui::campres_onscreen_later] [t_note $k,campres,mv]]
    # the note already cleared (the session's end clears the entries first)
    after 60000 [list ase::ui::campres_onscreen_later $k $w]
    set r3 [t_ans ase::ui::campres_gone $k $w $w]
    set a3 [t_n ase::ui::campres_onscreen_later]
    foreach s [t_pending ase::ui::campres_onscreen_later] { after cancel $s }
    unset -nocomplain ::ase::ui::dlg($k,campres,mv)
    check "D2395-P1 the hook of Campaign Results by itself: one call noted as the product notes it is pending; the event of a child of the window answers 0 and leaves the call and its note; the window's own event answers 1, the call is not pending and the note is gone; with the note already cleared (the session's end) the call is cancelled all the same" \
        [list $a0 $r1 $a1 $r2 $a2 $r3 $a3] {1 0 {1 1} 1 {0 0} 1 0}

    set w .t2395none.rsel ; set o .t2395other.rsel
    set ::ase::ui::dlg($k,rselprevid) [after 60000 [list ase::ui::rsel_preview $k]]
    set ::ase::ui::dlg($k,rseltipid) [after 60000 [list ase::ui::rsel_tip_show $w.loaded.tv {a tip}]]
    after 60000 [list ase::ui::rsel_tip_show $o.loaded.tv {another window's tip}]
    set b0 [list [t_n ase::ui::rsel_preview] [t_n ase::ui::rsel_tip_show]]
    set r1 [t_ans ase::ui::rsel_gone $k $w $w.path.e]
    set b1 [list [t_n ase::ui::rsel_preview] [t_n ase::ui::rsel_tip_show]]
    set r2 [t_ans ase::ui::rsel_gone $k $w $w]
    set b2 [list [t_n ase::ui::rsel_preview] [t_pending ase::ui::rsel_tip_show] [t_note $k,rselprevid] [t_note $k,rseltipid]]
    foreach s [t_pending ase::ui::rsel_tip_show] { after cancel $s }
    foreach s [t_pending ase::ui::rsel_preview] { after cancel $s }
    unset -nocomplain ::ase::ui::dlg($k,rselprevid) ::ase::ui::dlg($k,rseltipid)
    check "D2395-P2 the hook of Select Results by itself: a preview and two tips pending (one of another window); a child's event leaves all three; the window's own event answers 1: the preview and this window's tip are not pending, the other window's tip is, both notes are gone" \
        [list $b0 $r1 $b1 $r2 $b2] \
        [list {1 2} 0 {1 2} 1 [list 0 [list [list ase::ui::rsel_tip_show $o.loaded.tv {another window's tip}]] 0 0]]

    set b .t2395none
    after 60000 ase::ui::runquit_follow
    set c0 [t_n ase::ui::runquit_follow]
    set r1 [t_ans ase::ui::runquit_gone $b $b.btns]
    set c1 [t_n ase::ui::runquit_follow]
    set r2 [t_ans ase::ui::runquit_gone $b $b]
    set c2 [t_n ase::ui::runquit_follow]
    after cancel ase::ui::runquit_follow
    check "D2395-P3 the hook of the box that asks at a close while a run is under way, by itself: its poll is pending; a child's event leaves it; the box's own event answers 1 and the poll is not pending" \
        [list $c0 $r1 $c1 $r2 $c2] {1 0 1 1 0}
}

set ROWS {D2395-W0 D2395-W1 D2395-W2 D2395-W3 D2395-W4 D2395-W5 D2395-W7 D2395-W6 D2395-S1 D2395-S2 D2395-Q1}
if {!$GUI} {
    puts "skip: $ROWS the windows as they go (windows: only with a display)"
} else {
    # 1 at the first event of the window `c` itself that finds the product's call noted
    proc t_saw {key c ev} {
        if {$ev eq $c && $::t_seen eq {0} && [t_note $key,campres,mv]} { set ::t_seen 1 }
    }
    # Campaign Results of `key` made anew, on the screen, given another size, and the
    # product's call for that size pending: 1, or a word that says what did not come
    proc t_arm {key c} {
        catch {destroy $c}
        cr_results $key
        if {![winfo exists $c] || ![winfo ismapped $c]} { return NO-WINDOW }
        # the time of the repaint is the product's own note, made where the window is
        # built; on a machine that took more than a second to show the window it is
        # noted again here, as a repaint that changed the columns notes it
        if {![t_note $key,campres,grew] || [clock milliseconds] - $::ase::ui::dlg($key,campres,grew) > 1000} {
            set ::ase::ui::dlg($key,campres,grew) [clock milliseconds]
            puts "note: the repaint's time noted again for $key (the window took more than a second to come up)"
        }
        if {![regexp {^([0-9]+)x([0-9]+)} [wm geometry $c] -> gw gh]} { return NO-SIZE }
        set ::t_seen 0
        bind $c <Configure> +[list t_saw $key $c %W]
        set tid [after 8000 {set ::t_seen NO-NEW-SIZE-IN-8-SECONDS}]
        wm geometry $c [expr {$gw + 24}]x$gh
        vwait ::t_seen
        after cancel $tid
        return $::t_seen
    }
    # the window `c` of `key` armed, then `way` run, and read in the same turn: was a
    # call pending before; is one pending after; is its note there; is the window there
    proc t_goes {key c way} {
        set armed [t_arm $key $c]
        set n0 [t_n ase::ui::campres_onscreen_later]
        set r [catch {uplevel #0 $way} e]
        if {$r} { puts "note: the way raised: [lindex [split $e \n] 0]" }
        return [list $armed $n0 [t_n ase::ui::campres_onscreen_later] [t_note $key,campres,mv] [winfo exists $c]]
    }
    proc t_escape {c} { uplevel #0 [bind $c <Key-Escape>] }
    proc t_wmclose {c} { set ::t_proto [wm protocol $c WM_DELETE_WINDOW] ; destroy $c }
    group W {
        cr_setup
        set gkey2 [cr_session ngspice_state2 $::RUNDIR]
        set gkey3 [cr_session ngspice_state3 $::RUNDIR]
        set top2 [ase::ui::window_for $gkey2] ; set top3 [ase::ui::window_for $gkey3]
        set c1 $::gtop.campres ; set c2 $top2.campres ; set c3 $top3.campres
        puts "note: window manager [cr_wm]; screen $SCREEN"

        # --- W0: a window that stays, and a child of it that goes
        set armed [t_arm $gkey $c1]
        set n0 [t_n ase::ui::campres_onscreen_later]
        destroy $c1.btns.export
        set kept [list [t_n ase::ui::campres_onscreen_later] [t_note $gkey,campres,mv]]
        set ran [t_until {expr {![t_note $::gkey,campres,mv] && ![t_n ase::ui::campres_onscreen_later]}} 5000]
        check "D2395-W0 a Campaign Results that stays, given another size inside a second and a half of its repaint: the product's call is pending; a button of the window destroyed in the same turn leaves the call and its note; the call is then carried out (no call pending, the note gone) and the window is there" \
            [list $armed $n0 $kept $ran [winfo exists $c1]] {1 1 {1 1} 1 1}

        check "D2395-W1 Campaign Results given another size and closed in the same turn by its Close button: a call was pending; none is after the close, its note is gone, the window is gone" \
            [t_goes $gkey $c1 [list $c1.btns.close invoke]] {1 1 0 0 0}

        check "D2395-W2 the same, closed by Escape (the script the window binds to the key)" \
            [t_goes $gkey $c1 [list t_escape $c1]] {1 1 0 0 0}

        set ::t_proto ?
        check "D2395-W3 the same, destroyed as the window manager's close destroys it (the product puts no handler of its own in that place: read first)" \
            [list [t_goes $gkey $c1 [list t_wmclose $c1]] $::t_proto] {{1 1 0 0 0} {}}

        check "D2395-W4 the same in a second session window, gone with its session (Session > Close's own proc, which clears the session's notes before it destroys the window)" \
            [list [t_goes $gkey2 $c2 [list ase::ui::close $gkey2]] [winfo exists $top2]] {{1 1 0 0 0} 0}

        check "D2395-W5 the same in a third session window, gone with its parent (the session window destroyed)" \
            [list [t_goes $gkey3 $c3 [list destroy $top3]] [winfo exists $top3]] {{1 1 0 0 0} 0}
        catch {ase::ui::close $gkey3}
        # --- W7: built again into the window that is there, the script stands once
        cr_results $gkey
        set h1 [regexp -all {ase::ui::campres_gone} [bind $c1 <Destroy>]]
        catch {ase::ui::campaign_results $gkey 1} ; update
        set h2 [regexp -all {ase::ui::campres_gone} [bind $c1 <Destroy>]]
        set h3 [winfo exists $c1.tv]
        destroy $c1
        check "D2395-W7 a Campaign Results made anew carries the script of the rule once in what it binds to its own end; built again into the window that is there (as a window that said no campaign has run gets its table) it still carries it once" \
            [list $h1 $h2 $h3] {1 1 1}
        check "D2395-W6 after the six windows no call of the rule is pending and nothing was said in the background" \
            [list [t_pending ase::ui::campres_onscreen_later] $::t_bg] {{} {}}
    }
    # Select Results of `key` open, a preview armed by the entry's own key binding and a
    # tip armed as ase::ui::rsel_tip_motion arms it: the two counts of pending calls
    proc t_rsel {key top} {
        catch {ase::ui::rsel_dialog $key}
        set w $top.rsel
        if {![t_until [list winfo ismapped $w] 8000]} { return NO-WINDOW }
        uplevel #0 [string map {%K a} [bind $w.path.e <KeyRelease>]]
        set ::ase::ui::dlg($key,rseltipid) [after 700 [list ase::ui::rsel_tip_show $w.loaded.tv {a tip}]]
        return [list [t_n ase::ui::rsel_preview] [t_n ase::ui::rsel_tip_show]]
    }
    group S {
        set gkey4 [cr_session ngspice_state4 $::RUNDIR]
        set top4 [ase::ui::window_for $gkey4]
        set armed [t_rsel $gkey4 $top4]
        ase::ui::close $gkey4
        set left [list [t_n ase::ui::rsel_preview] [t_n ase::ui::rsel_tip_show] [winfo exists $top4.rsel]]
        # what a call left pending would have written is read once nothing of it is pending
        t_until {expr {![t_n ase::ui::rsel_preview] && ![t_n ase::ui::rsel_tip_show]}} 3000
        update
        check "D2395-S1 Select Results with a preview and a tip pending, gone with its session: neither call is pending at once after the close, the window is gone; and afterwards nothing is noted for the closed session and nothing was said in the background" \
            [list $armed $left [lsort [array names ::ase::ui::dlg $gkey4,*]] $::t_bg] {{1 1} {0 0 0} {} {}}

        set armed [t_rsel $::gkey $::gtop]
        set r [t_ans $::gtop.rsel.btns.close invoke]
        check "D2395-S2 the same in the first session window, closed by its own Close button: neither call is pending, the notes of both are gone, the window is gone" \
            [list $armed [t_n ase::ui::rsel_preview] [t_n ase::ui::rsel_tip_show] [t_note $::gkey,rselprevid] [t_note $::gkey,rseltipid] [winfo exists $::gtop.rsel]] \
            {{1 1} 0 0 0 0 0}
    }
    group Q {
        # one run under way, stood in for; the door is never run (the answer is `Let it finish`)
        rename ::ase::ui::runs_under_way ::ase::ui::runs_under_way_t
        proc ::ase::ui::runs_under_way {} { return [list [list $::gkey 987654]] }
        set B [ase::ui::runquit_win]
        set asked [t_ans ase::ui::runquit_ask {error the-door-was-run}]
        set up [t_until [list winfo exists $B] 5000]
        set n0 [t_n ase::ui::runquit_follow]
        set ans [t_ans $B.btns.finish invoke]
        set n1 [t_n ase::ui::runquit_follow]
        rename ::ase::ui::runs_under_way {} ; rename ::ase::ui::runs_under_way_t ::ase::ui::runs_under_way
        check "D2395-Q1 the box that asks at a close while a run is under way: up, its poll pending; answered with its first button: the box is gone and its poll is not pending" \
            [list $asked $up $n0 $ans $n1 [winfo exists $B] $::t_bg] {0 1 1 finish 0 0 {}}
        catch {after cancel ase::ui::runquit_follow}
        cr_teardown
    }
}

finish
