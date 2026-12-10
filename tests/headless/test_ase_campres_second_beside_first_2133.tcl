# test_ase_campres_second_beside_first_2133.tcl -- issue 2133: the Campaign Results of a
# second session window comes up beside the first, or a step off it
# (doc/claude/issues/2133-*.md; the card
# `second-campaign-results-comes-up-exactly-where-the-first-one-lies`).
#
# Run:  tests/headless/run_suites.sh [--nogui] test_ase_campres_second_beside_first_2133
#
# At 1366x768 the window is as tall as the room and is brought to the room's right
# edge, so the Campaign Results of two session windows came up at one place
# (`663x690+679+0`), one covering the other whole.
#
#   K2133-P1  the place, by figures alone (both arms): at 1366x768 the second goes left of
#             the first, a third a step off; a window that lies on no other is left; on
#             a wide screen with no room beside, a step down and right
#   K2133-P2  six windows that each come up at the first one's place: every one is a
#             step clear of every other and whole inside the room (both arms)
#   K2133-A1  two session windows, each its Campaign Results, as this window manager
#             places them: the second's corner is a step clear of the first's, it is
#             whole inside the room, and the first has not moved
#   K2133-A2  the same with every new Campaign Results given the first one's place (a
#             window manager that puts them all at one place, stood in for)
#   K2133-A3  a third session window's, given that place too: clear of both
#   K2133-A4  the first one minimized: the second is still put a step clear of the place
#             the first comes back to, and the first stays minimized
#   K2133-A5  a place the user gives a window is the user's: the second dragged onto the
#             first (after its first second and a half on the screen), then painted anew
#             where it stands and raised: it stays there
#   K2133-A6  the first at the room's right edge and the second given a place past that
#             edge: the room rule of issue 1932 brings the second onto the first (what
#             happened at 1366x768 in the user's form); it is put a step clear
#   K2133-A7  the mark of a window made anew is gone when the window is closed, and when
#             its time is over with the window left alone (the second reading: it stayed)
#   K2133-J1  the join of the eleventh round (issues 2133, 2135 and 2127): two session
#             windows on one run directory whose table holds the count of a point that
#             reads `-`, the whole way-home sentence over the first window's status bar:
#             the second Campaign Results is put a step clear of the first, each line
#             above its table holds the count, the sentence stands; the way down takes
#             the sentence down and leaves the windows and their lines as they are
#
# RED FIRST on the code before the repair (this suite with a copy of that source folder
# as XSCHEM_SHAREDIR): P1 P2 (no such proc), A2 A3 A4 A6 (the windows at one place), at
# 1920x1080 and at 1366x768. A1 and A5 are guards, green before and after: on this
# bench, with its windows, openbox itself places the two apart at both screen sizes
# (the card's case, both at `663x690+679+0`, was measured in the user's form, where it
# does not; A2 to A4 and A6 stand in for that).
# The rows A* need a display; A4 needs a window manager too (it minimizes a window).
source [file join [file dirname [info script]] scratch.tcl]
set suite_name ase_campres_second_beside_first_2133
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] campres_fixture_2087.tcl]
## a stand-in simulator is registered below: not into the user's own list
catch {test_sim_registry_isolate}
proc t_ans {args} {
    if {[catch {uplevel #0 $args} r]} { return "RAISED:[lindex [split $r \n] 0]" }
    return $r
}
# 1 when no two of these corners are less than a step apart in both directions
proc clear {rects} {
    set n [llength $rects]
    for {set i 0} {$i < $n} {incr i} {
        for {set j [expr {$i + 1}]} {$j < $n} {incr j} {
            lassign [lindex $rects $i] ax ay ; lassign [lindex $rects $j] bx by
            if {abs($ax - $bx) < 32 && abs($ay - $by) < 32} { return 0 }
        }
    }
    return 1
}
group P {
    set R1366 {0 0 1350 720}
    set W {679 0 671 720}
    check "K2133-P1 the place by figures alone. At 1366x768 (the room 1350 by 720, the window with its frame 671 by 720 at +679+0): a second one that comes up there goes left of the first, to +8+0; a third goes a step off, to +647+0; a window that lies on no other is left where it is, and so is one with no other window; on a wide room with no width beside (1904 by 1032, both at +600+150) it goes a step down and right" \
        [list [t_ans ase::ui::campres_aside_place $W [list $W] $R1366] \
              [t_ans ase::ui::campres_aside_place $W [list $W {8 0 671 720}] $R1366] \
              [t_ans ase::ui::campres_aside_place {100 0 671 720} [list $W] $R1366] \
              [t_ans ase::ui::campres_aside_place $W {} $R1366] \
              [t_ans ase::ui::campres_aside_place {600 150 671 720} {{600 150 671 720}} {0 0 1904 1032}]] \
        {{8 0} {647 0} {} {} {632 182}}
    set all [list $W] ; set ok 1 ; set inside 1
    for {set i 0} {$i < 6} {incr i} {
        set p [t_ans ase::ui::campres_aside_place $W $all $R1366]
        if {[llength $p] != 2 || ![string is integer -strict [lindex $p 0]]} { set ok 0 ; break }
        lassign $p px py
        if {$px < 0 || $px + 671 > 1350 || $py < 0 || $py + 720 > 720} { set inside 0 }
        lappend all [list $px $py 671 720]
    }
    check "K2133-P2 six more windows that each come up at the first one's place at 1366x768: every one gets a place, a step clear of every other window's corner and whole inside the room" \
        [list $ok $inside [clear $all] [llength $all]] {1 1 1 7}
}

set ROWS {K2133-A1 K2133-A2 K2133-A3 K2133-A4 K2133-A5 K2133-A6 K2133-A7 K2133-J1}
if {!$GUI} {
    puts "skip: $ROWS the Campaign Results of two session windows (windows: only with a display)"
} else {
    group A {
        cr_setup
        set gkey2 [cr_session ngspice_state2 $::RUNDIR]
        set gkey3 [cr_session ngspice_state3 $::RUNDIR]
        set top2 [ase::ui::window_for $gkey2] ; set top3 [ase::ui::window_for $gkey3]
        puts "note: window manager [cr_wm]; screen $SCREEN"
        # where a window stands ({x y} of its geometry), read once it stands still
        proc place {w} {
            set end [expr {[clock milliseconds] + 6000}]
            set a {}
            while {[clock milliseconds] < $end} {
                update
                set b {}
                if {[regexp {\+(-?[0-9]+)\+(-?[0-9]+)$} [wm geometry $w] -> x y]} { set b [list $x $y] }
                if {$a ne {} && $a eq $b} { return $b }
                set a $b
                after 150
            }
            return UNSETTLED
        }
        # the same once it is a step clear of the windows `others` (or the bound is over)
        proc place_clear {w others} {
            t_until [list t_is_clear $w $others] 8000
            return [place $w]
        }
        proc t_is_clear {w others} {
            if {![winfo exists $w] || ![winfo ismapped $w]} { return 0 }
            set r [list [place1 $w]]
            foreach o $others { lappend r [place1 $o] }
            return [clear $r]
        }
        proc place1 {w} {
            if {[regexp {\+(-?[0-9]+)\+(-?[0-9]+)$} [wm geometry $w] -> x y]} { return [list $x $y] }
            return {0 0}
        }
        # whole inside the room, with the frame the product allows for
        proc inroom {w} {
            lassign [place1 $w] x y
            lassign [ase::ui::fit_room $w] y0 y1 ; lassign [ase::ui::fit_room_w $w] x0 x1
            return [expr {$x >= $x0 && $y >= $y0 && $x + [winfo width $w] + 8 <= $x1 && $y + [winfo height $w] + 30 <= $y1}]
        }
        # a window manager that puts every new Campaign Results at one place: the place is
        # given to the new window before it is shown
        set ::t_at {}
        rename ::ase::ui::dialog_frame ::ase::ui::dialog_frame_k
        proc ::ase::ui::dialog_frame {w title} {
            set r [::ase::ui::dialog_frame_k $w $title]
            if {$::t_at ne {} && [string match *.campres $w]} { wm geometry $w +[lindex $::t_at 0]+[lindex $::t_at 1] }
            return $r
        }
        set c1 $::gtop.campres ; set c2 $top2.campres ; set c3 $top3.campres

        # --- A1: as this window manager places them
        cr_results $gkey
        set p1 [place $c1]
        cr_results $gkey2
        set p2 [place_clear $c2 [list $c1]]
        puts "note: A1 as placed here: the first at $p1 ([wm geometry $c1]), the second at $p2 ([wm geometry $c2])"
        check "K2133-A1 two session windows on one bench, Campaign Results opened in the first and then in the second, as this window manager places them: the second's corner is a step clear of the first's, the second is whole inside the room, and the first is where it was" \
            [list [clear [list $p1 $p2]] [inroom $c2] [expr {[place $c1] eq $p1}]] {1 1 1}

        # --- A2: every new one given the first one's place
        destroy $c2 ; update
        set ::t_at $p1
        cr_results $gkey2
        set ::t_made [clock milliseconds]
        set p2 [place_clear $c2 [list $c1]]
        puts "note: A2 given the first one's place $p1: the second at $p2 ([wm geometry $c2])"
        check "K2133-A2 the second window's Campaign Results given the very place of the first (a window manager that puts them all at one place): it is moved a step clear of the first, whole inside the room; the first is where it was; nothing of the first session came to the front (the second's window is above the first's)" \
            [list [clear [list $p1 $p2]] [inroom $c2] [expr {[place $c1] eq $p1}] [above $c2 $c1]] {1 1 1 1}

        # --- A3: a third one
        cr_results $gkey3
        set p3 [place_clear $c3 [list $c1 $c2]]
        puts "note: A3 a third given the place $p1: at $p3 ([wm geometry $c3])"
        check "K2133-A3 a third session window's Campaign Results given that place too: a step clear of both, whole inside the room; the first two are where they were" \
            [list [clear [list $p1 $p2 $p3]] [inroom $c3] [expr {[place $c1] eq $p1}] [expr {[place $c2] eq $p2}]] {1 1 1 1}
        destroy $c3 ; update

        # --- A5: the user's place is kept
        # (a new window is looked at for a second and a half from its first look on the
        # screen, ase::ui::campres_aside_ms: the drag is made after that)
        t_until {expr {[clock milliseconds] - $::t_made > 1800}} 6000
        wm geometry $c2 +[lindex $p1 0]+[lindex $p1 1] ; update
        t_until [list expr "\[place1 $c2\] eq {$p1}"] 5000
        set q0 [place $c2]
        catch {ase::ui::campaign_results $gkey2 1} ; update
        raise $c2 ; update
        after 400 ; update
        set q1 [place $c2]
        check "K2133-A5 a place the user gives a window is the user's: the second dragged onto the first, then painted anew where it stands and raised: it stays where it was put" \
            [list [expr {$q0 eq $p1}] [expr {$q1 eq $q0}]] {1 1}

        # --- A4: the first one minimized
        destroy $c2 ; update
        if {[cr_wm] eq {}} {
            puts "skip: K2133-A4 the first Campaign Results minimized (no window manager is live: a window is minimized by the window manager)"
        } else {
            wm iconify $c1 ; update
            t_until {expr {[wm state $::gtop.campres] eq {iconic}}} 3000
            cr_results $gkey2
            set p2 [place_clear $c2 [list $c1]]
            set st [wm state $c1]
            wm deiconify $c1 ; update
            t_until [list winfo ismapped $c1] 3000
            set p1b [place $c1]
            puts "note: A4 the first minimized: the second at $p2; the first came back at $p1b"
            check "K2133-A4 the first Campaign Results minimized, the second given its place: the second is put a step clear of the place the first comes back to, the first stayed minimized meanwhile" \
                [list [clear [list $p1b $p2]] [inroom $c2] $st] {1 1 iconic}
        }
        # --- A6: the room rule brings the second onto the first
        catch {destroy $c2} ; update
        lassign [ase::ui::fit_room_w $c1] x0 x1 ; lassign [ase::ui::fit_room $c1] y0 y1
        set ex [expr {$x1 - [winfo width $c1] - 8}]
        wm geometry $c1 +$ex+$y0 ; update
        t_until [list expr "\[place1 $c1\] eq {$ex $y0}"] 5000
        set p1 [place $c1]
        set ::t_at [list [expr {$ex + 40}] $y0]
        cr_results $gkey2
        set p2 [place_clear $c2 [list $c1]]
        puts "note: A6 the first at the room's right edge $p1, the second given +[lindex $::t_at 0]+[lindex $::t_at 1]: it stands at $p2 ([wm geometry $c2])"
        check "K2133-A6 the first at the room's right edge, the second given a place 40 pixels past that edge, so that the room rule (issue 1932) brings it back onto the first, as at 1366x768 in the user's form: the second is put a step clear of the first, whole inside the room, and the first is where it was" \
            [list [clear [list $p1 $p2]] [inroom $c2] [expr {[place $c1] eq $p1}]] {1 1 1}
        set ::t_at {}
        # --- A7: the mark of a window made anew goes with the window, and when its time is over
        proc t_mark {k} { return [info exists ::ase::ui::dlg($k,campres,aside)] }
        proc t_unmarked {k} { return [expr {![t_mark $k]}] }
        catch {destroy $c2} ; update
        cr_results $gkey2
        t_until [list winfo ismapped $c2] 5000
        set m0 [t_mark $gkey2]
        destroy $c2 ; update
        set m1 [t_mark $gkey2]
        set t1 0
        foreach id [after info] { if {[string match *campres_aside* [lindex [after info $id] 0]]} { incr t1 } }
        cr_results $gkey2
        t_until [list winfo ismapped $c2] 5000
        set m2 [t_mark $gkey2]
        set gone [t_until [list t_unmarked $gkey2] 3000]
        set timers 0
        foreach id [after info] { if {[string match *campres_aside* [lindex [after info $id] 0]]} { incr timers } }
        check "K2133-A7 the mark that a Campaign Results made anew is looked at: set when the window is made; gone when the window is closed, and no timer of the rule left then; set again for the next one; gone within 3 seconds with the window left alone, and no timer of the rule left" \
            [list $m0 $m1 $t1 $m2 $gone [winfo exists $c2] $timers] {1 0 0 1 1 1 0}
        # --- J1: THE JOIN OF THE ELEVENTH ROUND, where three items meet in this window: where it
        # comes up (this issue), the count behind the line above its table (issue 2135,
        # ase::ui::campres_run_line) and the whole way-home sentence over the session
        # window's status bar (issue 2127, ase::ui::left_above_said), which comes down at
        # the way down by the rule that also reads the line above the table
        # (ase::ui::home_words_down).
        catch {destroy $c1} ; catch {destroy $c2} ; update
        set ::t_at {}
        # the table of two points with the count 1 in it, by the product's own writer
        set jsim [ase::ui::camp_sim $gkey]
        set jst [ase::campaign_ticked [ase::session_state $gkey]]
        set jrows {}
        for {set i 0} {$i < [ase::campaign_count $jst]} {incr i} { lappend jrows [ase::campaign_index_row $jsim $jst $i 0] }
        ase::campaign_index_write $jsim $jst $jrows {} 1
        set COUNT [ase::ui::lbl_campres_changed 1]
        set HEADW "ase: this window is left on 'bench.sch', above the sheet you were on: it was not taken back down into 'x1'."
        # Netlist > Recreate from inside the block, the bench's autosave file read-only: the
        # window is left on the bench and the whole sentence stands over the status bar
        set jroad [cr_road 1]
        set jrc [catch {ase::ui::do_netlist_recreate $gkey} jerr] ; update
        if {[file writable $::MBF]} {
            puts "skip: K2133-J1 the bench's autosave file is writable although read-only (a privileged user): the way-home sentence is not said"
        } else {
            set j0 [list $jroad $jrc [at] [string match "$HEADW *" [seen $::gtop.why]]]
            catch {ase::ui::campaign_results $gkey}
            t_until [list winfo ismapped $c1] 8000 ; update
            set p1 [place $c1]
            set ::t_at $p1
            catch {ase::ui::campaign_results $gkey2}
            t_until [list winfo ismapped $c2] 8000
            set p2 [place_clear $c2 [list $c1]]
            set ::t_at {}
            t_until [list expr "!\[info exists ::ase::ui::dlg($gkey,campres,aside)\] && !\[info exists ::ase::ui::dlg($gkey2,campres,aside)\]"] 4000
            set l1 [$c1.run cget -text] ; set l2 [$c2.run cget -text]
            puts "note: J1 the first at $p1 ([wm geometry $c1]), the second, given that place, at $p2 ([wm geometry $c2]); the line above the first table: $l1"
            set j1 [list [clear [list $p1 $p2]] [inroom $c2] [expr {[place $c1] eq $p1}] \
                         [string match "The run written *$COUNT" $l1] [string match "The run written *$COUNT" $l2] \
                         [string match "$HEADW *" [seen $::gtop.why]] [shown $c1.btns.close] [shown $c2.btns.close]]
            # the cure the sentence names, then the way down by hand
            catch {file attributes $::MBF -permissions 0644}
            set jd [down x1] ; update
            set j2 [list $jd [at] [regexp {left on} [seen $::gtop.why]] [expr {[place $c1] eq $p1}] [expr {[place $c2] eq $p2}] \
                         [expr {[$c1.run cget -text] eq $l1}] [expr {[$c2.run cget -text] eq $l2}] $::t_bg]
            check "K2133-J1 two session windows on one run directory whose table holds the count of one point that reads -; Netlist > Recreate from inside the block with the bench's autosave file read-only (the window left on the bench, the whole way-home sentence over the first window's status bar); Campaign Results opened in the first window and then in the second, which is given the first one's place: the second is put a step clear of the first and whole inside the room, the first is where it was, the line above EACH table reads the table's own line with the count behind it, the sentence still stands over the status bar and both Close buttons are in view; then the way down by hand: the sentence is down, both windows are where they were and both lines read as they did; nothing was raised" \
                [list $j0 $j1 $j2] [list {1 0 {0 bench.sch} 1} {1 1 1 1 1 1 1 1} {1 {1 mblk.sch} 0 1 1 1 1 {}}]
        }
        catch {destroy $c2} ; catch {destroy $c3}
        catch {ase::ui::close $gkey2} ; catch {ase::ui::close $gkey3}
        cr_teardown
    }
}

finish
