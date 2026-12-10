# tests/headless/test_wave_axes_form_strip_2142.tcl -- issue 2142: Graph >
# `Axes...` and Graph > `Add Trace...` open on the strip worked on last (a
# press of any button in it, a wheel notch over it, its axis menu, the strip
# just made), and with no such strip on the last strip of the stack; the box
# `Graph:` stays.
#
# The user's card
# (`graph-axes-form-opens-on-the-first-strip-whatever-strip-was-clicked-last`,
# answered `last`): "`Axes...` opens on the strip you worked on last, as `Add
# Trace` does. Small: the form takes the strip its sibling form already takes.
# The box `Graph:` stays, so another strip is one pick away."
#
# Issue    doc/claude/issues/2142-*.md
# Code     src/wave_viewer.tcl wviewer::form_strip, wviewer::worked_strip,
#          wviewer::strip_worked, wviewer::axes_dialog,
#          wviewer::add_trace_dialog
# Fixture  tests/headless/wave_xy_lib.tcl (its header)
#
# Bands (both arms)
#   F2142-A  wviewer::form_strip and the record of a viewer that is not there
# Bands (display arm only)
#   F2142-1  the card's state: three strips, the axis menu's `Log X` on the
#            last one; both forms open on it; a range typed without a look at
#            the box lands on the strip the form shows
#   F2142-2  the box stays: another strip is one pick away
#   F2142-3  a strip removed since; a strip added since
#   F2142-4  a viewer with one strip
#   F2142-5  a second tab
#   F2142-6  a tab of two sub-windows: the strip Add Graph made, not the last
#            strip of the tab
#   F2142-W  THE STRIP WORKED ON LAST, for both forms, in a viewer of two and
#            of three strips: a left click, a right-button box, a middle-button
#            pan, a wheel notch and the axis menu on each strip in turn; the
#            marked (target) strip is another thing
#   F2142-D  the record through a delete (the strip itself, a strip above it,
#            a strip below it), a reorder, a tab switch, a change of the count
#            it does not know (an undo of Add Graph), and a second viewer
# Band (display arm with the session log on: --logdir)
#   F2142-L  OK writes one line that names the strip; a replay ends on the
#            same windows
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_wave_axes_form_strip_2142
#   tests/headless/run_suites.sh test_wave_axes_form_strip_2142
#   tests/headless/run_suites.sh --logdir test_wave_axes_form_strip_2142

source [file join [file dirname [info script]] scratch.tcl]
set scratch [test_scratch wave_axes_form_2142]
source [file join [file dirname [info script]] wave_xy_lib.tcl]

## Graph > Axes... opened: what its box `Graph:` reads, the strips it offers,
## its Log X tick and its X fields; the form is left up (its path in ::f_aw)
proc f_axes {key} {
    set ::f_aw [pcall wviewer::axes_dialog $key]
    update
    if {![winfo exists $::f_aw]} { return "NO FORM: $::f_aw" }
    return [list [$::f_aw.graph get] [$::f_aw.graph cget -values] \
                [expr {[string is true -strict $::wviewer::axl($key,x)] ? 1 : 0}]]
}
proc f_axes_close {key} {
    catch {wviewer::axes_cancel $key}
    update
}
## Graph > Add Trace... opened and closed again: what its box `Graph:` reads
proc f_add {key} {
    set w [pcall wviewer::add_trace_dialog $key]
    update
    if {![winfo exists $w]} { return "NO FORM: $w" }
    set r [$w.graph get]
    destroy $w
    update
    return $r
}
## the X fields of the Axes form typed, OK pressed, the box left as it came
proc f_type_ok {key x1 x2} {
    foreach {en v} [list x1 $x1 x2 $x2] {
        $::f_aw.$en delete 0 end
        $::f_aw.$en insert 0 $v
    }
    update
    $::f_aw.btns.proceed invoke
    update
    return [expr {[winfo exists $::f_aw] ? "STILL UP: [pcall $::f_aw.err cget -text]" : {ok}}]
}

## both forms opened and closed again: what the box `Graph:` of each reads
proc f_both {key} {
    set a [lindex [f_axes $key] 0]
    f_axes_close $key
    return [list $a [f_add $key]]
}
## a pixel inside the plot of strip gi (a quarter in from the left and the bottom)
proc f_pix {key gi} {
    ms_ctx $key
    return [ms_inpix $key $gi]
}
proc f_settle {key} { update ; after 60 ; update ; ms_ctx $key }
## the five ways a hand works on strip gi without a menu of the Graph bar:
##   left    a click of the left button in its plot
##   right   a right-button box in its plot (the engine's zoom)
##   middle  a middle-button drag in its plot (the engine's pan)
##   wheel   one notch of the wheel over it (a pan of its Y)
##   axis    its axis menu, posted at a pixel of its X numbers as a right
##           click there posts it (the popup itself is stood in for: a posted
##           menu would hold the pointer of the test display)
proc f_work {key gi how} {
    lassign [f_pix $key $gi] px py
    switch -- $how {
        left {
            ms_ev $key <Motion> -x $px -y $py -state 0
            ms_ev $key <ButtonPress-1> -x $px -y $py -state 0
            ms_ev $key <ButtonRelease-1> -x $px -y $py -state 256
        }
        right {
            ms_ev $key <Motion> -x $px -y $py -state 0
            ms_ev $key <ButtonPress-3> -x $px -y $py -state 0
            ms_ev $key <B3-Motion> -x [expr {$px + 40}] -y [expr {$py - 10}] -state 1024
            ms_ev $key <B3-Motion> -x [expr {$px + 120}] -y [expr {$py - 30}] -state 1024
            ms_ev $key <ButtonRelease-3> -x [expr {$px + 120}] -y [expr {$py - 30}] -state 1024
        }
        middle {
            ms_ev $key <Motion> -x $px -y $py -state 0
            ms_ev $key <ButtonPress-2> -x $px -y $py -state 0
            ms_ev $key <B2-Motion> -x [expr {$px + 20}] -y $py -state 512
            ms_ev $key <ButtonRelease-2> -x [expr {$px + 20}] -y $py -state 512
        }
        wheel {
            ms_ev $key <Motion> -x $px -y $py -state 0
            ms_ev $key <Button-4> -x $px -y $py -state 0
        }
        axis {
            set drw [ms_drw $key]
            set hit {}
            set W [winfo width $drw] ; set H [winfo height $drw]
            for {set y 1} {$y < $H && $hit eq {}} {incr y 3} {
                for {set x 1} {$x < $W} {incr x 5} {
                    if {[wviewer::strip_at_pixel $drw $x $y] != $gi} { continue }
                    if {[wviewer::axis_at $drw $gi $x $y] eq {x}} { set hit [list $x $y] ; break }
                }
            }
            if {$hit eq {}} { return NOAXIS }
            rename ::tk_popup ::f_real_popup
            proc ::tk_popup {args} {}
            set r [pcall wviewer::axis_menu_post $drw {*}$hit]
            rename ::tk_popup {}
            rename ::f_real_popup ::tk_popup
            catch {wviewer::axis_menu_unpost $key}
            if {$r ne {1}} { return "NOT POSTED: $r" }
        }
    }
    f_settle $key
    return ok
}

group F2142-A {
    check "F2142-A the strip a form opens on, asked of a viewer that is not there: 0, no error" \
        [pcall wviewer::form_strip no/such/viewer] 0
    check "F2142-A ...and it has no strip worked on last: an empty answer, and a record made for it is refused (no entry is left behind)" \
        [list [pcall wviewer::worked_strip no/such/viewer] [pcall wviewer::strip_worked no/such/viewer 1] [info exists ::wviewer::worked(no/such/viewer)]] {{} {} 0}
}

if {$GUI} {
    group F2142-1 {
        set key [ms_three f1]
        set t [ms_axes $key 0 {x1 1e-9 x2 4e-9}]
        check "F2142-1 fixture: three strips, the last made by Graph > Add Graph (so it is the strip worked on last) and set to Log X on its axis menu; X 1n .. 4n typed on the FIRST strip (the box `Graph:` picked for it)" \
            [list [llength [ms_gs $key]] [ms_logs $key] [pcall wviewer::form_strip $key] $t [ms_x $key 0]] {3 {0 0 1} 2 ok {1e-09 4e-09}}
        check "F2142-1 THE CARD: Graph > Axes... opens with its box `Graph:` on that last strip, 2 (it read 0, the first strip), offers every strip, and shows that strip's Log X tick" \
            [f_axes $key] {2 {0 1 2} 1}
        check "F2142-1 ...its X fields are that strip's, two blanks (an automatic axis), not the first strip's 1e-09 and 4e-09" \
            [list [$::f_aw.x1 get] [$::f_aw.x2 get]] {{} {}}
        f_axes_close $key
        check "F2142-1 Graph > Add Trace... opens on the same strip: one answer for the two forms" \
            [list [f_add $key] [pcall wviewer::form_strip $key]] {2 2}
        check "F2142-1 ...and the viewer's TARGET strip (the marked one, which a left-button press alone moves) is still the first strip in this state: the forms follow the strip worked on last, not the mark" \
            [pcall wviewer::target_index $key] 0
        set x0 [ms_x $key 0]
        f_axes $key
        set t [f_type_ok $key 2n 5n]
        check "F2142-1 A RANGE TYPED WITHOUT A LOOK AT THE BOX, 2n .. 5n, and OK: it lands on the strip the form shows, the last one (its powers -8.699 .. -8.301), and the first strip keeps its window (the range landed there)" \
            [list $t [ms_x $key 2] [expr {[ms_x $key 0] eq $x0}]] {ok {-8.699 -8.301} 1}
        check "F2142-1 no background error" $::ms_bg {}
        ms_done $key
    }
    group F2142-2 {
        set key [ms_three f2]
        f_axes $key
        $::f_aw.graph set 0
        event generate $::f_aw.graph <<ComboboxSelected>>
        update
        set x2 [ms_x $key 2]
        set t [f_type_ok $key 1n 4n]
        check "F2142-2 THE BOX STAYS: the first strip picked in it, a range typed, OK: the first strip takes it and the last strip keeps its window" \
            [list $t [ms_x $key 0] [expr {[ms_x $key 2] eq $x2}]] {ok {1e-09 4e-09} 1}
        check "F2142-2 no background error" $::ms_bg {}
        ms_done $key
    }
    group F2142-3 {
        set key [ms_three f3]
        pcall wviewer::delete_items [list 2] {} {} $key
        update
        check "F2142-3 THE STRIP WORKED ON LAST REMOVED (the last of three, made last, deleted): its record goes with it and both forms open on the strip that is last now, 1; the box offers the two strips there are" \
            [list [llength [ms_gs $key]] [f_axes $key] [list [f_axes_close $key] [f_add $key]]] {2 {1 {0 1} 0} {{} 1}}
        pcall wviewer::add_graph $key
        update
        check "F2142-3 ...and a strip added since (Graph > Add Graph): both forms open on the new strip" \
            [list [llength [ms_gs $key]] [lindex [f_axes $key] 0] [list [f_axes_close $key] [f_add $key]]] {3 2 {{} 2}}
        check "F2142-3 no background error" $::ms_bg {}
        ms_done $key
    }
    group F2142-4 {
        set key [ms_session f4 tbms]
        ms_both $::ms_raw 1.0
        pcall wviewer::open $key
        ms_ready $key
        pcall wviewer::attach_raw $key $::ms_raw tran
        pcall wviewer::add_trace $key 0 v(a)
        update
        check "F2142-4 A VIEWER WITH ONE STRIP: both forms are on strip 0, as before" \
            [list [llength [ms_gs $key]] [f_axes $key] [list [f_axes_close $key] [f_add $key]]] {1 {0 0 0} {{} 0}}
        check "F2142-4 no background error" $::ms_bg {}
        ms_done $key
    }
    group F2142-5 {
        set key [ms_three f5]
        set id2 [pcall wviewer::new_tab $key]
        update
        pcall wviewer::add_trace $key 0 v(a)
        update
        check "F2142-5 A SECOND TAB with one strip, shown: the form opens on that tab's strip 0 and offers that strip alone" \
            [list [llength [ms_gs $key]] [f_axes $key]] {1 {0 0 0}}
        f_axes_close $key
        set sel [pcall wviewer::select_tab 1 $key]
        update
        check "F2142-5 ...and back in the first tab, with its three strips: on the last of them" \
            [list $sel [llength [ms_gs $key]] [f_axes $key]] {1 3 {2 {0 1 2} 1}}
        f_axes_close $key
        set w [f_work $key 0 left]
        set b0 [f_both $key]
        pcall wviewer::select_tab $id2 $key
        update
        set b1 [f_both $key]
        pcall wviewer::select_tab 1 $key
        update
        check "F2142-5 A TAB SWITCH DROPS THE RECORD: the first strip of the first tab clicked (both forms on 0), the second tab shown (0, its one strip), the first tab again: both forms on its last strip, 2, until a strip of it is worked on again" \
            [list $w $b0 $b1 [f_both $key] [pcall wviewer::worked_strip $key]] {ok {0 0} {0 0} {2 2} {}}
        check "F2142-5 no background error" $::ms_bg {}
        ms_done $key
    }
    group F2142-6 {
        set key [ms_three f6]
        pcall wviewer::new_subwin $key
        update
        pcall wviewer::set_target_strip 0 $key
        pcall wviewer::add_graph $key
        update
        set gs [ms_gs $key]
        set empties {}
        set i -1
        foreach G $gs { incr i ; if {![llength [wviewer::dget $G traces {}]]} { lappend empties $i } }
        check "F2142-6 fixture: a tab of TWO sub-windows (three strips, then a new sub-window with its strip), the first strip made the target, then Graph > Add Graph: the new strip is the last of the FIRST sub-window (3), not the last of the tab (4)" \
            [list [llength $gs] $empties [pcall wviewer::sw_range $gs 0] [pcall wviewer::sw_range $gs 4]] {5 {3 4} {0 3} {4 4}}
        check "F2142-6 SEVERAL SUB-WINDOWS: both forms open on the strip Graph > Add Graph just made (3), not on the last strip of the tab (4)" \
            [f_both $key] {3 3}
        pcall wviewer::new_subwin $key
        update
        check "F2142-6 ...and after Graph > New SubWin on the strip that made (the last of the tab now, 5)" \
            [list [llength [ms_gs $key]] [f_both $key]] {6 {5 5}}
        check "F2142-6 no background error" $::ms_bg {}
        ms_done $key
    }
    group F2142-W {
        foreach ns {2 3} {
            set key [ms_session fw$ns tbms]
            ms_both $::ms_raw 1.0
            pcall wviewer::open $key
            ms_ready $key
            pcall wviewer::attach_raw $key $::ms_raw tran
            pcall wviewer::add_trace $key 0 v(a)
            for {set s 1} {$s < $ns} {incr s} {
                pcall wviewer::add_graph $key
                pcall wviewer::add_trace $key $s v(b)
            }
            update
            check "F2142-W $ns strips as made: both forms open on the strip made last, [expr {$ns - 1}]" \
                [f_both $key] [list [expr {$ns - 1}] [expr {$ns - 1}]]
            foreach how {left right middle wheel axis} {
                for {set s 0} {$s < $ns} {incr s} {
                    set w [f_work $key $s $how]
                    check "F2142-W $ns strips, strip $s worked on ($how): Graph > Axes... and Graph > Add Trace... both open on $s" \
                        [list $w [f_both $key]] [list ok [list $s $s]]
                }
            }
            if {$ns == 3} {
                f_work $key 1 left
                set t1 [pcall wviewer::target_index $key]
                f_work $key 2 right
                check "F2142-W the MARK is another thing: strip 1 clicked (the target strip, 1), then a right-button box on strip 2: the forms open on 2 and the target strip is still 1" \
                    [list $t1 [f_both $key] [pcall wviewer::target_index $key]] {1 {2 2} 1}
                f_work $key 0 left
                pcall wviewer::add_graph $key
                update
                check "F2142-W a strip MADE after work on the first strip (Graph > Add Graph): both forms open on the new strip, 3" \
                    [list [llength [ms_gs $key]] [f_both $key]] {4 {3 3}}
            }
            check "F2142-W $ns strips: no background error" $::ms_bg {}
            ms_done $key
        }
    }
    group F2142-D {
        set key [ms_three fd1]
        f_work $key 0 left
        pcall wviewer::delete_items [list 1] {} {} $key
        update
        check "F2142-D the first strip worked on, the MIDDLE strip deleted: both forms still open on the first strip (the reading before: on the last, 1)" \
            [list [llength [ms_gs $key]] [f_both $key]] {2 {0 0}}
        ms_done $key
        set key [ms_three fd2]
        f_work $key 2 right
        pcall wviewer::delete_items [list 0] {} {} $key
        update
        check "F2142-D the last strip worked on, a strip ABOVE it deleted: the record moves up with the strip, both forms on 1" \
            [list [llength [ms_gs $key]] [f_both $key] [pcall wviewer::worked_strip $key]] {2 {1 1} 1}
        ms_done $key
        set key [ms_three fd3]
        f_work $key 1 left
        pcall wviewer::delete_items [list 1] {} {} $key
        update
        check "F2142-D the strip worked on ITSELF deleted: no record, both forms on the last strip there is (1); the box never names a strip that is gone" \
            [list [llength [ms_gs $key]] [f_both $key] [pcall wviewer::worked_strip $key]] {2 {1 1} {}}
        ms_done $key
        set key [ms_three fd4]
        f_work $key 0 left
        pcall wviewer::move_strip 0 2 $key
        update
        check "F2142-D the first strip worked on and then moved to the bottom (a reorder): the record goes with the strip, both forms on 2" \
            [list [f_both $key] [pcall wviewer::worked_strip $key]] {{2 2} 2}
        pcall wviewer::add_graph $key
        update
        f_work $key 0 left
        set b0 [f_both $key]
        pcall wviewer::undo $key
        update
        check "F2142-D A CHANGE OF THE COUNT THE RECORD DOES NOT KNOW (a strip added, the first strip clicked: both forms on 0; then `u` takes the added strip away): the record answers only in the count it was taken in, so both forms open on the last strip (2) and never on an index that may name another strip" \
            [list $b0 [llength [ms_gs $key]] [pcall wviewer::worked_strip $key] [f_both $key]] {{0 0} 3 {} {2 2}}
        ms_done $key
        set key [ms_three fd5]
        set key2 [ms_three fd6]
        f_work $key2 0 left
        check "F2142-D TWO VIEWERS: work on the first strip of the second moves nothing in the first (its forms on 2, the second's on 0)" \
            [list [f_both $key] [f_both $key2]] {{2 2} {0 0}}
        ms_done $key2
        check "F2142-D ...and a viewer closed leaves no record behind" \
            [info exists ::wviewer::worked($key2)] 0
        ms_done $key
        check "F2142-D no background error" $::ms_bg {}
    }
} else {
    puts "skip: F2142-1 to F2142-6, F2142-W and F2142-D need a display (the real viewer and its two forms)"
}

set logf [pcall xschem get actionlog_filename]
if {!$GUI} {
    puts "skip: F2142-L rows need a display (the real viewer and its Axes form)"
} elseif {$logf eq {} || [string match ERR:* $logf]} {
    puts "skip: F2142-L rows -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
} else {
    proc logsize {} { return [file size $::logf] }
    # the live lines the log gained (the `#` lines are reports and comments, some by a timer)
    proc loggained {n} {
        set fd [open $::logf r] ; seek $fd $n ; set t [read $fd] ; close $fd
        set o {}
        foreach l [split $t \n] { if {[string trim $l] ne {} && ![string match {#*} $l]} { lappend o $l } }
        return $o
    }
    proc replay_lines {lines} {
        set lf [file join $::scratch replay_2142.log]
        set f [open $lf w] ; puts $f [join $lines \n] ; close $f
        set r [pcall replay_action_log $lf]
        update
        file delete -force $lf
        return $r
    }
    group F2142-L {
        set key [ms_three la]
        set n0 [logsize]
        f_axes $key
        set t [f_type_ok $key 2n 5n]
        update
        set sess [list [ms_xs $key] [pcall wviewer::history_depth $key]]
        set lines [loggained $n0]
        ms_done $key
        set ax [lsearch -all -inline -glob $lines {wviewer::axes_apply *}]
        check "F2142-L1 Axes... opened on the last strip, a range typed, OK: ONE line of the session log, and it names that strip (2), so the line does not rest on where the form opened" \
            [list $t [llength $ax] [lindex $ax 0 2]] {ok 1 2}
        set key [ms_three la]
        set r [replay_lines $lines]
        check "F2142-L2 those lines given again (Tools > `Replay action log...`) on a viewer built the same way end on the session's windows and its undo step" \
            [list [string match ERR:* $r] [expr {[list [ms_xs $key] [pcall wviewer::history_depth $key]] eq $sess}]] {0 1}
        ms_done $key
        # a line written before this issue names the strip it wrote to: read as it was
        set key [ms_three la]
        set r [replay_lines [list [list wviewer::axes_apply $key 0 {x1 1e-9 x2 4e-9}]]]
        check "F2142-L3 a line of a log written BEFORE this issue (a range typed on the first strip, where the form opened then) still writes the first strip" \
            [list [string match ERR:* $r] [ms_x $key 0]] {0 {1e-09 4e-09}}
        ms_done $key
    }
}
check "F2142-E no error in the background" $::ms_bg {}
ms_end
