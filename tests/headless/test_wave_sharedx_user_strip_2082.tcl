# tests/headless/test_wave_sharedx_user_strip_2082.tcl -- issue 2082: under
# Shared X Axis a first strip whose X kind the user set hands its window to no
# strip whose kind the user did not set.
#
# The user's card
# (`shared-x-axis-with-a-stale-typed-range-on-your-first-strip-empties-every-strip`,
# answered `hold`): "Under Shared X a strip of another kind than the first
# strip's is not given the first strip's window when you set that kind."
#
# Issue    doc/claude/issues/2082-*.md
# Code     src/wave_viewer.tcl wviewer::shared_graphs, wviewer::sharedx_keep
# Fixture  tests/headless/wave_xy_lib.tcl (its header)
#
# Bands (both arms)
#   V2082-1  wviewer::shared_graphs: who is handed the first strip's window
#   V2082-2  wviewer::sharedx_keep: the same at the toggle and after `u`
# Bands (display arm only)
#   V2082-3  the card's steps: Ctrl-R onto an AC result, a new strip
#   V2082-4  a range typed under Shared X still moves every strip, and `u`
#   V2082-5  the user's strip last; nobody's kind set: as before
#   V2082-6  Shared X switched off and on again; the way back to the transient
#   V2082-7  what the rule does on a FRESH window, in either kind, as made and
#            in a viewer state saved and read back (the confirm card's steps)
#   V2082-8  two tabs
#   V2082-9  one edit before the Ctrl-R, then `u`, `u`, `U`, `U`: no strip
#            nobody set is ever on the window of the user's strip
#   V2082-10 THE JOIN with issue 2072: the same road through a step of each
#            kind that issue names (a run's plot, a plot under Append, a plot
#            typed in the Command window) and an ordinary one
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_wave_sharedx_user_strip_2082
#   tests/headless/run_suites.sh test_wave_sharedx_user_strip_2082

source [file join [file dirname [info script]] scratch.tcl]
set scratch [test_scratch wave_sharedx_2082]
source [file join [file dirname [info script]] wave_xy_lib.tcl]

proc sx_t {vec} { return [dict create expr $vec name $vec vec $vec color 4] }
## a strip of the model: a trace, the kind, the stored X, the mark
proc sx_g {vec logx x1 x2 {by {}} {sw {}}} {
    set G [dict create traces [list [sx_t $vec]] logx $logx x1 $x1 x2 $x2 y1 {} y2 {}]
    if {$sw ne {}} { dict set G sw $sw }
    if {$by ne {}} { dict set G xkindby $by }
    return $G
}
## the stored X of each strip of a strip list
proc sx_xs {gs} {
    if {[string match ERR:* $gs]} { return $gs }
    return [lmap G $gs {list [wviewer::dget $G x1 {}] [wviewer::dget $G x2 {}]}]
}
## the X each entry of a `keep` list names, `-` for none
proc sx_kx {keep} {
    if {[string match ERR:* $keep]} { return $keep }
    return [lmap e $keep {expr {![catch {dict size $e}] && [dict exists $e x1] ? [list [dict get $e x1] [dict get $e x2]] : {-}}}]
}

group V2082-1 {
    set gs [list [sx_g a 1 -9 -8 user] [sx_g b 1 {} {}] [sx_g c 1 {} {}]]
    check "V2082-1 the card on the model: Shared X on, the first strip on a Log X the user set and X -9 .. -8 stored, two strips beside it that followed the AC result (logarithmic, automatic): they are NOT handed the window (they were: -9 .. -8 over the sweep, empty)" \
        [sx_xs [pcall wviewer::shared_graphs [dict create sharedx 1 graphs $gs]]] {{-9 -8} {{} {}} {{} {}}}
    set gs [list [sx_g a 1 -9 -8 user] [sx_g b 0 {} {}] [sx_g c 0 2e-9 4e-9]]
    check "V2082-1 ...nor a linear strip beside it: each strip the user did not set shows its own window, the stored one where it stores one" \
        [sx_xs [pcall wviewer::shared_graphs [dict create sharedx 1 graphs $gs]]] {{-9 -8} {{} {}} {2e-9 4e-9}}
    set gs [list [sx_g a 1 -9 -8 user] [sx_g b 0 {} {} user] [sx_g c 1 {} {} user]]
    check "V2082-1 a strip whose kind the user set TOO still takes the first strip's window, in its own unit" \
        [sx_xs [pcall wviewer::shared_graphs [dict create sharedx 1 graphs $gs]]] {{-9 -8} {1e-9 1e-8} {-9 -8}}
    set gs [list [sx_g a 1 3 5] [sx_g b 1 {} {} user] [sx_g c 0 {} {}]]
    check "V2082-1 a first strip whose kind NOBODY set hands its window to every strip of its subwindow, as before (the user's own too)" \
        [sx_xs [pcall wviewer::shared_graphs [dict create sharedx 1 graphs $gs]]] {{3 5} {3 5} {1e3 1e5}}
    set gs [list [sx_g a 1 -9 -8 user 1] [sx_g b 1 {} {} {} 1] [sx_g c 1 3 5 {} 2] [sx_g d 1 {} {} {} 2]]
    check "V2082-1 by subwindow: the second subwindow, whose first strip nobody set, shares as before" \
        [sx_xs [pcall wviewer::shared_graphs [dict create sharedx 1 graphs $gs]]] {{-9 -8} {{} {}} {3 5} {3 5}}
    set gs [list [sx_g a 1 -9 -8 user] [sx_g b 1 {} {}]]
    check "V2082-1 Shared X off: every strip its own, as before" \
        [sx_xs [pcall wviewer::shared_graphs [dict create sharedx 0 graphs $gs]]] {{-9 -8} {{} {}}}
}
group V2082-2 {
    set gs [list [sx_g a 1 -9 -8 user] [sx_g b 1 {} {}] [sx_g c 1 {} {} user]]
    set keep [list {x1 -9 x2 -8} {x1 0 x2 6} {x1 0 x2 6}]
    check "V2082-2 Shared X switched ON (and a step put back by u or U): the strip the user did not set keeps the X it shows; the strip the user set too takes the first strip's (before: both took it)" \
        [sx_kx [pcall wviewer::sharedx_keep $gs $keep 0 1]] {{-9 -8} {0 6} {-9 -8}}
    set gs [list [sx_g a 1 3 5] [sx_g b 1 {} {}] [sx_g c 0 {} {} user]]
    check "V2082-2 ...with a first strip nobody set, every strip takes its window, as before" \
        [sx_kx [pcall wviewer::sharedx_keep $gs [list {x1 3 x2 5} {x1 0 x2 6} {x1 1 x2 1e6}] 0 1]] {{3 5} {3 5} {1e3 1e5}}
    set gs [list [sx_g a 1 -9 -8 user] [sx_g b 1 {} {}]]
    check "V2082-2 switched OFF: as before (a strip that stores another window than the first loses the X it shows)" \
        [sx_kx [pcall wviewer::sharedx_keep $gs [list {x1 -9 x2 -8} {x1 0 x2 6}] 1 0]] {{-9 -8} -}
}

if {$GUI} {
    group V2082-3 {
        set key [ms_base v3 tran]
        ms_axis $key 0 {Log X}
        set t [ms_axes $key 0 {x1 1e-9 x2 1e-8}]
        ms_shared $key 1
        check "V2082-3 fixture: a transient on three strips, Log X chosen on the first (the user's own kind) and X typed 1n .. 10n there, then Graph > Shared X Axis" \
            [list $t [ms_cur $key] [lindex [ms_strips $key] 0]] {ok tran {v(a) 1 {-9 -8} user}}
        ms_select $key ac
        set had [ms_key $key <Control-Key-r>]
        check "V2082-3 THE CARD: an AC result brought into view by Ctrl-R: the two strips that follow show the whole sweep (they read -9 .. -8 over it and were empty); the user's own strip keeps its kind and its range" \
            [list $had [ms_cur $key] [ms_strips $key]] {1 ac {{v(a) 1 {-9 -8} user} {v(b) 1 {0 6} -} {v(b) 1 {0 6} -}}}
        pcall wviewer::add_graph $key
        set r [pcall wviewer::add_trace $key 3 v(a)]
        update
        check "V2082-3 ...a trace on a new strip: it shows the whole sweep too (it read -9 .. -8, empty)" \
            [list $r [lindex [ms_strips $key] 3]] {{} {v(a) 1 {0 6} -}}
        check "V2082-3 no background error" $::ms_bg {}
        # V2082-4
        set d0 [pcall wviewer::history_depth $key]
        set t [ms_axes $key 1 {x1 1e3 x2 1e5}]
        check "V2082-4 A RANGE TYPED UNDER SHARED X STILL MOVES EVERY STRIP of the subwindow, the user's own included: X 1k .. 100k typed on the second strip, one undo step" \
            [list $t [ms_xs $key] [expr {[lindex [pcall wviewer::history_depth $key] 0] - [lindex $d0 0]}]] {ok {{3 5} {3 5} {3 5} {3 5}} 1}
        set k [ms_keyu $key]
        check "V2082-4 ...u takes that range back: the user's strip on its own range again, the others on the whole sweep" \
            [list $k [ms_xs $key]] {ok {{-9 -8} {0 6} {0 6} {0 6}}}
        set k [ms_keyU $key]
        check "V2082-4 ...and U gives it again to every strip" [list $k [ms_xs $key]] {ok {{3 5} {3 5} {3 5} {3 5}}}
        ms_keyu $key
        # V2082-6
        ms_shared $key 0
        set off [ms_xs $key]
        ms_shared $key 1
        check "V2082-6 Shared X switched off and on again changes nothing in the picture: each strip showed its own window already" \
            [list $off [ms_xs $key]] {{{-9 -8} {0 6} {0 6} {0 6}} {{-9 -8} {0 6} {0 6} {0 6}}}
        ms_select $key tran
        ms_key $key <Control-Key-r>
        check "V2082-6 THE WAY BACK, Ctrl-R onto the transient the range was typed over: the user's strip shows 1n .. 10n on its Log X, the strips that follow the whole run on a linear X (they are not handed the window: the issue's Limits)" \
            [list [ms_cur $key] [ms_strips $key]] {tran {{v(a) 1 {-9 -8} user} {v(b) 0 {0 1e-08} -} {v(b) 0 {0 1e-08} -} {v(a) 0 {0 1e-08} -}}}
        check "V2082-6 no background error" $::ms_bg {}
        ms_done $key
    }
    group V2082-5 {
        set key [ms_three v5]
        ms_axes $key 2 {x1 1e-9 x2 1e-8}
        ms_shared $key 1
        ms_select $key ac
        ms_key $key <Control-Key-r>
        check "V2082-5 the user's strip LAST in its subwindow: every strip shows the sweep, the user's too, as before" \
            [list [ms_cur $key] [ms_strips $key]] {ac {{v(a) 1 {0 6} -} {v(b) 1 {0 6} -} {v(b) 1 {0 6} user}}}
        ms_done $key
        set key [ms_base v5b ac]
        set t [ms_axes $key 0 {x1 1e3 x2 1e5}]
        ms_shared $key 1
        check "V2082-5 WHERE NOBODY SET A KIND nothing changed: X typed 1k .. 100k on the first strip, Shared X switched on: every strip shows that window" \
            [list $t [ms_xs $key] [ms_by $key]] {ok {{3 5} {3 5} {3 5}} {- - -}}
        check "V2082-5 no background error" $::ms_bg {}
        ms_done $key
    }
    group V2082-7 {
        ## a viewer state as a saved ASE-L state holds it, made and read back
        proc sx_roundtrip {key inview} {
            set vd [pcall wviewer::snapshot $key {}]
            catch {wviewer::close $key}
            update
            pcall wviewer::open $key
            ms_ready $key
            set r [pcall wviewer::restore $key $vd $::ms_raw $inview]
            update
            return $r
        }
        set key [ms_base v7 tran]
        ms_axis $key 0 {Log X}
        ms_axes $key 0 {x1 1e-9 x2 1e-8}
        ms_shared $key 1
        set made [ms_xs $key]
        set r [sx_roundtrip $key tran]
        check "V2082-7 ONE ANALYSIS, A FRESH WINDOW (the confirm card's first steps): the transient, Log X and 1n .. 10n on the first strip, Shared X switched on: the two strips nobody set are NOT handed that window and show the whole run (before this issue they showed 1n .. 10n), as made and in the viewer state read back (a state saved before the change draws so too)" \
            [list $made $r [ms_xs $key] [ms_by $key]] {{{-9 -8} {0 1e-08} {0 1e-08}} 1 {{-9 -8} {0 1e-08} {0 1e-08}} {user - -}}
        set t [ms_axes $key 1 {x1 2e-9 x2 6e-9}]
        check "V2082-7 ...a range typed under Shared X on a strip nobody set is every strip's, the user's own too, in each strip's unit" \
            [list $t [ms_xs $key]] {ok {{-8.699 -8.222} {2e-09 6e-09} {2e-09 6e-09}}}
        ms_done $key
        set key [ms_base v7b ac]
        ms_axis $key 0 {Linear X}
        ms_axes $key 0 {x1 1e2 x2 1e4}
        ms_shared $key 1
        check "V2082-7 the mirror (the confirm card's second steps): an AC plot, Linear X and 100 .. 10k on the first strip, Shared X switched on: the logarithmic strips are not handed that window and show the whole sweep (before this issue: the powers 2 .. 4)" \
            [list [ms_xs $key] [ms_by $key]] {{{100 1e+04} {0 6} {0 6}} {user - -}}
        check "V2082-7 no background error" $::ms_bg {}
        ms_done $key
    }
    group V2082-8 {
        set key [ms_base v8 tran]
        ms_axis $key 0 {Log X}
        ms_axes $key 0 {x1 1e-9 x2 1e-8}
        ms_shared $key 1
        set id2 [pcall wviewer::new_tab $key]
        update
        pcall wviewer::add_trace $key 0 v(a)
        update
        ms_select $key ac
        ms_key $key <Control-Key-r>
        set t2 [list [ms_cur $key] [ms_logs $key]]
        set sel [pcall wviewer::select_tab 1 $key]
        update
        check "V2082-8 TWO TABS: the user's first strip with its typed range and Shared X in the first tab, a second tab made, Ctrl-R onto the AC result with the second tab shown; back in the first tab the two strips that followed show the whole sweep, not the user's range" \
            [list $t2 $sel [ms_cur $key] [ms_strips $key]] {{ac 1} 1 ac {{v(a) 1 {-9 -8} user} {v(b) 1 {0 6} -} {v(b) 1 {0 6} -}}}
        check "V2082-8 no background error" $::ms_bg {}
        ms_done $key
    }
    group V2082-9 {
        ## the X window drawn on every strip nobody set that holds a trace
        proc sx_plain {key} {
            set o {}
            foreach st [ms_strips $key] {
                lassign $st trs lx x by
                if {[llength $trs] && $by ne {user}} { lappend o $x }
            }
            return $o
        }
        set key [ms_base v9 tran]
        ms_axis $key 0 {Log X}
        ms_axes $key 0 {x1 1e-9 x2 1e-8}
        ms_shared $key 1
        ## one edit BEFORE the load: its step holds the user's strip with its window
        pcall wviewer::add_graph $key
        update
        ms_select $key ac
        ms_key $key <Control-Key-r>
        set after [list [ms_cur $key] [lindex [ms_strips $key] 0] [sx_plain $key]]
        set walk {}
        foreach k {u u U U} {
            lappend walk [ms_key$k $key] [sx_plain $key]
        }
        check "V2082-9 THE CARD'S ROAD WITH ONE EDIT BEFORE THE Ctrl-R (a strip added), then u, u, U, U: after the load and after EVERY press the two strips nobody set show the whole sweep; none is ever on the user's strip's -9 .. -8 (a rule that marked the strips on screen alone put both there at the first u and at the first U: every strip empty)" \
            [list $after $walk] {{ac {v(a) 1 {-9 -8} user} {{0 6} {0 6}}} {ok {{0 6} {0 6}} ok {{0 6} {0 6}} ok {{0 6} {0 6}} ok {{0 6} {0 6}}}}
        check "V2082-9 ...and the walk is the hand list's: after u, u the added strip and the typed range are taken back; U, U give both again; nothing is left to give" \
            [list [llength [ms_gs $key]] [ms_stored $key 0] [lindex [pcall wviewer::history_depth $key] 1]] {4 {-9 -8} 0}
        check "V2082-9 no background error" $::ms_bg {}
        ms_done $key
    }
    group V2082-10 {
        ## THE JOIN with issue 2072 (join row J6 of the tenth round). That
        ## issue names the steps of ASE-L's plots: `replace` (the plot button
        ## or a run under Replace), `plot` (a plot under Append that kept the
        ## data in view) and `replace-live` (a plot typed in the Command
        ## window). The road of V2082-9 with one step of each kind and an
        ## ordinary one in the list before the load.
        proc sx_plot {key} { pcall ase::ui::plot_outputs $key ; ms_ready $key ; update }
        set key [ms_session v10 tbms {{name B expr v(b) save 1 plot 1}}]
        ms_both $::ms_raw 1.0
        pcall ase::session_update $key [dict replace [ase::session_state $key] analyses $::ms_an_tran]
        pcall wviewer::open $key
        ms_ready $key
        pcall wviewer::attach_raw $key $::ms_raw tran
        pcall wviewer::add_trace $key 0 v(a)
        pcall wviewer::add_graph $key
        pcall wviewer::set_target_strip 1 $key
        update
        pcall wviewer::clear_history $key
        ms_axis $key 0 {Log X}
        ms_axes $key 0 {x1 1e-9 x2 1e-8}
        ms_shared $key 1
        sx_plot $key
        sx_plot $key
        pcall ase::ui::set_plot_dest $key append
        sx_plot $key
        pcall ase::ui::set_plot_dest $key replace
        ## (a plot typed in the Command window: wviewer::typed_live asks for
        ## the Command window's capture of `puts`, in place while it evaluates)
        set mine [expr {[info commands ::ciw_saved_puts] eq {}}]
        if {$mine} { proc ::ciw_saved_puts {args} {} }
        sx_plot $key
        if {$mine} { rename ::ciw_saved_puts {} }
        pcall wviewer::add_graph $key
        update
        set marks {}
        catch {set marks [lmap s $::wviewer::undo_hist($key) {lindex $s 3}]}
        check "V2082-10 fixture: the user's first strip (Log X, X typed 1n .. 10n), Shared X, the session's row plotted on a strip of its own; in the undo list, after the two edits, a step named a plot's (the plot button into the viewer with none of ASE-L's rows, issue 2140), a step marked a run's plot (the plot button again), one named a plot's (Append), one of a plot typed in the Command window, and an ordinary one (a strip added)" \
            [list $marks [lindex [ms_strips $key] 0] [sx_plain $key]] {{{} {} plot replace plot replace-live {}} {v(a) 1 {-9 -8} user} {{0 1e-08}}}
        ## (issue 2140: one step more than before it, at the head of the plots:
        ## the fixture's first press of the plot button, into a viewer that is
        ## up and holds none of ASE-L's rows, is a step of its own now, named a
        ## plot's step because it kept the transient in view)
        ms_select $key ac
        ms_key $key <Control-Key-r>
        set seen [list [sx_plain $key]]
        set oks {}
        foreach k {u u u u u u U U U U U U} {
            lappend oks [ms_key$k $key]
            lappend seen [sx_plain $key]
        }
        check "V2082-10 JOIN ROW (issue 2072's steps): Ctrl-R onto the AC result, then u six times and U six times, through the ordinary step, the typed plot's, the plot's under Append and the run's plot: after the load and after EVERY press each strip nobody set that holds a trace shows the whole sweep; none is ever on the user's strip's -9 .. -8, and none is left on the transient's linear X" \
            [list [ms_cur $key] [lsort -unique $oks] [llength $seen] [lsort -unique [concat {*}$seen]] [lindex [pcall wviewer::history_depth $key] 1]] {ac ok 13 {{0 6}} 0}
        check "V2082-10 no background error" $::ms_bg {}
        ms_done $key
    }
} else {
    puts "skip: V2082-3 to V2082-10 need a display (the real viewer, Graph > Axes..., a real Ctrl-R)"
}

ms_end
