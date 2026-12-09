# tests/headless/test_wave_typed_x_kept_2083.tcl -- issue 2083: the X range
# typed on a strip whose kind the user set is kept at a run's plot.
#
# The user's card
# (`typed-x-range-of-your-own-strip-is-gone-after-other-results-and-a-new-run`,
# answered `keep`): "A range you typed on your own strip is kept at a run of
# the analysis it was typed over. The strip comes back on `X -9 .. -8`, as an
# empty strip of yours does today; over another analysis it shows nothing
# until the range is changed, as now."
#
# Issue    doc/claude/issues/2083-*.md
# Code     src/wave_viewer.tcl wviewer::sw_stored_apply, wviewer::strips_follow
# Fixture  tests/headless/wave_xy_lib.tcl (its header)
#
# Bands (both arms)
#   V2083-1  wviewer::sw_stored_apply: which strip a run's plot blanks
# Bands (display arm only)
#   V2083-2  the card's steps: another result in view, then a run of the
#            analysis the range was typed over
#   V2083-3  a run of ANOTHER analysis in between, and the transient again
#   V2083-4  an empty strip of the user's, as before; a strip whose kind
#            nobody set still loses its typed X (the ninth round's card, left)
#   V2083-5  the user's kind on the strip the run's plot FILLS: at a run of
#            another analysis no strip is empty that showed its curves before,
#            and no plain strip holds the window of the user's strip (both
#            directions)
#   V2083-6  THE JOIN with issue 2072: the same road with the destination
#            Append (the step of a plot under Append that reads another
#            analysis): the plain strip is handed no window, at the plot and
#            at its u and U
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_wave_typed_x_kept_2083
#   tests/headless/run_suites.sh test_wave_typed_x_kept_2083

source [file join [file dirname [info script]] scratch.tcl]
set scratch [test_scratch wave_typed_x_2083]
source [file join [file dirname [info script]] wave_xy_lib.tcl]

proc tx_t {vec} { return [dict create expr $vec name $vec vec $vec color 4] }
proc tx_g {vec logx x1 x2 {by {}}} {
    set G [dict create traces [list [tx_t $vec]] logx $logx x1 $x1 x2 $x2 y1 {} y2 {}]
    if {$by ne {}} { dict set G xkindby $by }
    return $G
}
proc tx_xs {gs} {
    if {[string match ERR:* $gs]} { return $gs }
    return [lmap G $gs {list [wviewer::dget $G x1 {}] [wviewer::dget $G x2 {}]}]
}

group V2083-1 {
    ## two strips that were there before the plot and are there after it with
    ## the traces they had; the data in view went from a noise result to a
    ## transient, so no stored view is "the same X" and none is handed back
    set gs [list [tx_g a 1 -9 -8 user] [tx_g b 1 -9 -8]]
    set had [wviewer::axis_sigs $gs]
    set was [dict create type noise x0 frequency cur {/x/n.raw noise}]
    set now [dict create type tran x0 time cur {/x/t.raw tran}]
    check "V2083-1 a run's plot over another analysis than the one in view before: the strip whose kind the USER set keeps the X it stores (it was blanked); the strip beside it, whose kind nobody set, is blanked as before" \
        [tx_xs [pcall wviewer::sw_stored_apply $gs 0 1 $had 1 $was $now]] {{-9 -8} {{} {}}}
    check "V2083-1 ...a viewer door (no drop) blanks neither, as before" \
        [tx_xs [pcall wviewer::sw_stored_apply $gs 0 1 $had 0 $was $now]] {{-9 -8} {-9 -8}}
    ## the strip the plot FILLS (it holds a trace of ASE-L's own) is blanked as
    ## before, whoever set its kind
    set own [dict create expr a name a vec a color 4 byase 1]
    set gsf [list [dict create traces [list $own] logx 1 x1 -9 x2 -8 y1 {} y2 {} xkindby user] [tx_g b 1 -9 -8]]
    check "V2083-1 ...a strip of the user's kind that the run's plot FILLS (it holds ASE-L's own trace) is blanked like the plain strip, as before the change: the plot's own curves must not land on a window of the other analysis" \
        [tx_xs [pcall wviewer::sw_stored_apply $gsf 0 1 [wviewer::axis_sigs $gsf] 1 $was $now]] {{{} {}} {{} {}}}
    set filled [dict create traces [list $own] logx 0 x1 1e2 x2 1e4 y1 {} y2 {} xkindby user]
    set plain [tx_g b 1 {} {}]
    check "V2083-1 THE FOLLOW TAKES NO WINDOW FROM A STRIP WHOSE KIND THE USER SET (wviewer::strips_follow): a plain strip beside the plot's strip, which is on the user's Linear X with 100 .. 10k, follows a transient: linear, X automatic (it took 100 .. 10k and was empty); from a filled strip nobody set it still takes the window" \
        [list [tx_xs [lindex [pcall wviewer::strips_follow [list $filled $plain] {0} tran] 0]] \
              [tx_xs [lindex [pcall wviewer::strips_follow [list [dict remove $filled xkindby] $plain] {0} tran] 0]]] \
        {{{1e2 1e4} {{} {}}} {{1e2 1e4} {1e2 1e4}}}
    set tr [dict create type tran x0 time cur {/x/t.raw tran}]
    check "V2083-1 ...and over the SAME analysis every strip takes its stored view back, as before" \
        [tx_xs [pcall wviewer::sw_stored_apply [list [tx_g a 1 {} {} user] [tx_g b 1 {} {}]] 0 1 $had 1 $tr $tr]] {{-9 -8} {-9 -8}}
}

if {$GUI} {
    ## a run's transient plot of the row A, and a strip by hand under it
    proc tx_start {sub {trace v(b)}} {
        set key [ms_session $sub tbms {{name A expr v(a) save 1 plot 1}}]
        ms_both $::ms_raw 1.0
        ms_finished $key
        ms_ready $key
        pcall wviewer::add_graph $key
        if {$trace ne {}} { pcall wviewer::add_trace $key 1 $trace }
        update
        return $key
    }
    ## a run of the session that ends, its results file written anew
    proc tx_run {key an} {
        pcall ase::session_update $key [dict replace [ase::session_state $key] analyses $an]
        file mtime $::ms_raw [expr {[file mtime $::ms_raw] + 5}]
        ms_finished $key
    }
    group V2083-2 {
        set key [tx_start v2]
        ms_axis $key 1 {Log X}
        set t [ms_axes $key 1 {x1 1e-9 x2 1e-8}]
        check "V2083-2 fixture: a run's transient plot, a trace on a strip added by hand, Log X chosen on it (the user's own kind) and X typed 1n .. 10n" \
            [list $t [ms_cur $key] [ms_strips $key]] {ok tran {{v(a) 0 {0 1e-08} -} {v(b) 1 {-9 -8} user}}}
        ms_select $key ac
        ms_key $key <Control-Key-r>
        check "V2083-2 another result in view (the AC analysis, by Ctrl-R): the strip keeps its range and shows nothing, as before" \
            [list [ms_cur $key] [ms_strips $key]] {ac {{v(a) 1 {0 6} -} {v(b) 1 {-9 -8} user}}}
        tx_run $key $::ms_an_both
        check "V2083-2 THE CARD: a run of the transient, the analysis the range was typed over: the strip comes back on X -9 .. -8 (it showed the whole run, -9.602 .. -8 on its logarithmic X, and the range was gone)" \
            [list [ms_cur $key] [ms_strips $key]] {tran {{v(a) 0 {0 1e-08} -} {v(b) 1 {-9 -8} user}}}
        check "V2083-2 ...and the range is still the strip's own in the model (Graph > Axes... shows it)" [ms_stored $key 1] {-9 -8}
        check "V2083-2 no background error" $::ms_bg {}
        # V2083-3
        tx_run $key $::ms_an_ac
        check "V2083-3 A RUN OF ANOTHER ANALYSIS (AC): the user's strip keeps its range and shows nothing until the range is changed, as at Ctrl-R (it showed the whole sweep, and the range was gone for the transient that followed)" \
            [list [ms_cur $key] [ms_strips $key]] {ac {{v(a) 1 {0 6} -} {v(b) 1 {-9 -8} user}}}
        tx_run $key $::ms_an_both
        check "V2083-3 ...and the transient run after it shows the range again" \
            [list [ms_cur $key] [ms_strips $key]] {tran {{v(a) 0 {0 1e-08} -} {v(b) 1 {-9 -8} user}}}
        check "V2083-3 no background error" $::ms_bg {}
        ms_done $key
    }
    group V2083-4 {
        set key [tx_start v4 {}]
        ms_axis $key 1 {Log X}
        ms_axes $key 1 {x1 1e-9 x2 1e-8}
        ms_select $key ac
        ms_key $key <Control-Key-r>
        tx_run $key $::ms_an_both
        check "V2083-4 an EMPTY strip of the user's keeps X -9 .. -8 through the same steps, as before" \
            [list [ms_cur $key] [lindex [ms_strips $key] 1] [ms_stored $key 1]] {tran {{} 1 {-9 -8} user} {-9 -8}}
        ms_done $key
        set key [tx_start v4b]
        set t [ms_axes $key 1 {x1 1e-9 x2 5e-9}]
        ms_select $key ac
        ms_key $key <Control-Key-r>
        set mid [ms_strips $key]
        tx_run $key $::ms_an_both
        check "V2083-4 A STRIP WHOSE KIND NOBODY SET: its typed X is dropped when it follows the AC result and does not come back at the transient run (the card the user left in the ninth round: unchanged)" \
            [list $t $mid [ms_strips $key]] {ok {{v(a) 1 {0 6} -} {v(b) 1 {0 6} -}} {{v(a) 0 {0 1e-08} -} {v(b) 0 {0 1e-08} -}}}
        check "V2083-4 no background error" $::ms_bg {}
        ms_done $key
    }
    group V2083-5 {
        ## the kind the user set is on the strip the run's plot fills
        set key [ms_session v5 tbms {{name A expr v(a) save 1 plot 1}}]
        ms_both $::ms_raw 1.0
        pcall ase::session_update $key [dict replace [ase::session_state $key] analyses $::ms_an_tran]
        ms_finished $key
        ms_ready $key
        pcall wviewer::add_graph $key
        pcall wviewer::add_trace $key 1 v(b)
        update
        ms_axis $key 0 {Log X}
        set t [ms_axes $key 0 {x1 1e-9 x2 1e-8}]
        check "V2083-5 fixture: a run's transient plot, Log X chosen on THE RUN'S OWN strip and X typed 1n .. 10n there, a plain strip by hand beside it" \
            [list $t [ms_cur $key] [ms_strips $key]] {ok tran {{v(a) 1 {-9 -8} user} {v(b) 0 {0 1e-08} -}}}
        tx_run $key $::ms_an_ac
        set a1 [list [ms_cur $key] [ms_strips $key] [ms_stored $key 0] [ms_stored $key 1]]
        tx_run $key $::ms_an_ac
        check "V2083-5 AN AC RUN, and a second one: the run's own strip shows its curve over the whole sweep and so does the plain strip beside it, which holds no window (both were empty on X -9 .. -8: the plot's curves landed on the range in seconds and the plain strip took it)" \
            [list $a1 [list [ms_cur $key] [ms_strips $key] [ms_stored $key 0] [ms_stored $key 1]]] \
            {{ac {{v(a) 1 {0 6} user} {v(b) 1 {0 6} -}} {{} {}} {{} {}}} {ac {{v(a) 1 {0 6} user} {v(b) 1 {0 6} -}} {{} {}} {{} {}}}}
        tx_run $key $::ms_an_tran
        check "V2083-5 ...and the transient run after it: both strips show the whole run on a linear X, as before the change" \
            [list [ms_cur $key] [ms_strips $key]] {tran {{v(a) 0 {0 1e-08} -} {v(b) 0 {0 1e-08} -}}}
        check "V2083-5 no background error" $::ms_bg {}
        ms_done $key
        ## the mirror: the run's AC strip on the user's Linear X
        set key [ms_session v5b tbms {{name A expr v(a) save 1 plot 1}}]
        ms_both $::ms_raw 1.0
        pcall ase::session_update $key [dict replace [ase::session_state $key] analyses $::ms_an_ac]
        ms_finished $key
        ms_ready $key
        pcall wviewer::add_graph $key
        pcall wviewer::add_trace $key 1 v(b)
        update
        ms_axis $key 0 {Linear X}
        set t [ms_axes $key 0 {x1 1e2 x2 1e4}]
        set f0 [ms_strips $key]
        tx_run $key $::ms_an_tran
        check "V2083-5 THE MIRROR: an AC plot, Linear X chosen on the run's own strip and X typed 100 .. 10k, a plain strip beside it; a transient run: both strips show the whole transient (both read 100 .. 1e+04 over a run of 10 ns and were empty)" \
            [list $t $f0 [ms_cur $key] [ms_strips $key] [ms_stored $key 1]] \
            {ok {{v(a) 0 {100 1e+04} user} {v(b) 1 {0 6} -}} tran {{v(a) 0 {0 1e-08} user} {v(b) 0 {0 1e-08} -}} {{} {}}}
        tx_run $key $::ms_an_ac
        check "V2083-5 ...and the AC run after it: both on the whole sweep, logarithmic" \
            [list [ms_cur $key] [ms_strips $key]] {ac {{v(a) 1 {0 6} -} {v(b) 1 {0 6} -}}}
        check "V2083-5 no background error" $::ms_bg {}
        ms_done $key
    }
    group V2083-6 {
        ## THE JOIN with issue 2072 (join row J5 of the tenth round): the road
        ## of V2083-5 with the session's destination on Append. A plot under
        ## Append that reads another analysis is that issue's step, marked a
        ## run's plot; the row lands on the strip whose kind the user set.
        set ::tx_said {}
        rename ::ase::echo ::tx_ase_echo_orig
        proc ::ase::echo {msg args} { lappend ::tx_said $msg ; return [::tx_ase_echo_orig $msg {*}$args] }
        set key [ms_session v6 tbms {{name A expr v(a) save 1 plot 1}}]
        ms_both $::ms_raw 1.0
        pcall ase::session_update $key [dict replace [ase::session_state $key] analyses $::ms_an_tran]
        ms_finished $key
        ms_ready $key
        pcall wviewer::add_graph $key
        pcall wviewer::add_trace $key 1 v(b)
        update
        ms_axis $key 0 {Log X}
        set t [ms_axes $key 0 {x1 1e-9 x2 1e-8}]
        pcall ase::ui::set_plot_dest $key append
        set ::tx_said {}
        tx_run $key $::ms_an_ac
        set mark {}
        catch {set mark [lindex [lindex $::wviewer::undo_hist($key) end] 3]}
        check "V2083-6 JOIN ROW (issue 2072's step): the fixture of V2083-5, the destination Append, an AC run: the plain strip beside the user's strip shows the whole sweep and stores no window (it is handed none from a strip whose kind the user set); the user's strip, which the row is appended to, keeps its kind and the range typed on it, as at Ctrl-R (issue 2082); the step is marked a run's plot" \
            [list $t [ms_cur $key] [ms_strips $key] [ms_stored $key 1] $mark] \
            {ok ac {{{v(a) v(a)} 1 {-9 -8} user} {v(b) 1 {0 6} -}} {{} {}} replace}
        check "V2083-6 ...and the run says of the curves on the user's strip that the window shown holds none of their data, with the key that fits" \
            [lsearch -all -inline -glob $::tx_said {*press f in the viewer to fit*}] {{A has no data in the window shown, press f in the viewer to fit.}}
        set k1 [ms_keyu $key]
        set s1 [ms_strips $key]
        set k2 [ms_keyU $key]
        check "V2083-6 ...u takes the appended row off and U gives it again: at both presses the plain strip is on the whole sweep and the user's strip on its own range" \
            [list $k1 $s1 $k2 [ms_strips $key]] \
            {ok {{v(a) 1 {-9 -8} user} {v(b) 1 {0 6} -}} ok {{{v(a) v(a)} 1 {-9 -8} user} {v(b) 1 {0 6} -}}}
        check "V2083-6 no background error" $::ms_bg {}
        pcall ase::ui::set_plot_dest $key replace
        ms_done $key
        rename ::ase::echo {}
        rename ::tx_ase_echo_orig ::ase::echo
    }
} else {
    puts "skip: V2083-2 to V2083-6 need a display (the real viewer, Graph > Axes..., a run's plot)"
}

ms_end
