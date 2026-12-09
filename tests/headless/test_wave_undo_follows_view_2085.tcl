# tests/headless/test_wave_undo_follows_view_2085.tcl -- issue 2085: no `u` and
# no `U` leaves the result in view on the X kind of another analysis.
#
# The user's card
# (`two-u-after-a-zoom-and-a-ctrl-r-leave-the-transient-on-a-logarithmic-x`,
# answered `both`): "No `u` leaves the result in view on the X kind of another
# analysis. Where a `u` would put back a strip's kind of before a Ctrl-R onto
# another analysis, the strip takes the kind of the result in view: the
# transient stays on a linear X at the first `u` and at the second."
#
# Issue    doc/claude/issues/2085-*.md
# Code     src/wave_viewer.tcl wviewer::step_follow, wviewer::hist_follow,
#          wviewer::follow_moved
# Fixture  tests/headless/wave_xy_lib.tcl (its header)
#
# Bands (both arms)
#   V2085-1  wviewer::step_follow and wviewer::hist_follow: the steps of the
#            history at a load onto another analysis
# Bands (display arm only)
#   V2085-2  the card's steps: an AC plot, a box, Ctrl-R onto a transient,
#            `u` and `u`; the walk of `u` and `U` to both ends against a hand
#            list
#   V2085-3  a kind the user set comes back with its step; on the same
#            analysis a step comes back as it was
#   V2085-4  two tabs (the steps of the tab that is not shown follow too) and
#            two windows (a load in one leaves the other's steps alone)
#   V2085-5  nothing shown at the load (the waveforms cleared): the steps
#            follow all the same; not at a reload of the same analysis
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_wave_undo_follows_view_2085
#   tests/headless/run_suites.sh test_wave_undo_follows_view_2085

source [file join [file dirname [info script]] scratch.tcl]
set scratch [test_scratch wave_undo_follow_2085]
source [file join [file dirname [info script]] wave_xy_lib.tcl]

proc uf_t {vec args} { return [dict merge [dict create expr $vec name $vec vec $vec color 4] $args] }
proc uf_g {trs logx x1 x2 y1 y2 {by {}}} {
    set G [dict create traces $trs logx $logx x1 $x1 x2 $x2 y1 $y1 y2 $y2]
    if {$by ne {}} { dict set G xkindby $by }
    return $G
}
## a step: per strip its Log X and stored X; what stands behind the strips
proc uf_of {snap} {
    if {[string match ERR:* $snap]} { return $snap }
    return [list [lmap G [lindex $snap 0] {list [wviewer::dget $G logx 0] [wviewer::dget $G x1 {}] [wviewer::dget $G x2 {}]}] [lrange $snap 1 end]]
}

group V2085-1 {
    set a [uf_g [list [uf_t a]] 1 {} {} {} {}]
    set b [uf_g [list [uf_t b]] 1 3.4 6.9 {} {}]
    check "V2085-1 the card on the model: a step taken over an AC plot (two logarithmic strips, one storing a window) goes on screen over a transient: both strips linear, X automatic (they came back logarithmic: the transient over decades of time)" \
        [uf_of [pcall wviewer::step_follow [list [list $a $b] 0] tran]] {{{0 {} {}} {0 {} {}}} 0}
    set own [list {x1 3.4 x2 6.9 y1 25 y2 80 left {x1 0 x2 6}} {}]
    check "V2085-1 ...the window a step holds BESIDE its strips for a strip that follows (a box zoom, in decades) is left out; what else stands behind the strips (the target, the mark of a plot's step) is as it was" \
        [uf_of [pcall wviewer::step_follow [list [list $a $a] 1 $own replace] tran]] {{{0 {} {}} {0 {} {}}} {1 {{} {}} replace}}
    set mine [uf_g [list [uf_t c]] 1 -9 -8 {} {} user]
    set kept [uf_g [list [uf_t d rawfile /x/r.raw@held1 sim_type ac]] 1 3 5 {} {}]
    set empty [uf_g {} 1 {} {} {} {}]
    check "V2085-1 a strip whose kind the USER set comes back as the step holds it; so does a strip of traces kept on their own AC data, and an empty strip" \
        [uf_of [pcall wviewer::step_follow [list [list $mine $kept $empty] 0] tran]] {{{1 -9 -8} {1 3 5} {1 {} {}}} 0}
    set step [list [list $a $b] 0 $own]
    check "V2085-1 THE SAME ANALYSIS in view: the step is handed back as it is; and with nothing in view" \
        [list [expr {[pcall wviewer::step_follow $step ac] eq $step}] [expr {[pcall wviewer::step_follow $step {}] eq $step}]] {1 1}
    set lin [uf_g [list [uf_t a]] 0 1e-9 2e-9 {} {}]
    check "V2085-1 the other way round: a step taken over a transient goes on screen over an AC result: logarithmic, X automatic" \
        [uf_of [pcall wviewer::step_follow [list [list $lin] 0] ac]] {{{1 {} {}}} 0}
    ## the door: the load that brings another analysis rewrites both stacks
    set ::wviewer::undo_hist(uf/tok) [list [list [list $a $b] 0] [list [list $mine] 0]]
    set ::wviewer::redo_hist(uf/tok) [list [list [list $a $a] 1 $own replace]]
    set n [pcall wviewer::hist_follow uf/tok tran]
    check "V2085-1 THE DOOR: at a load onto another analysis the steps of BOTH stacks follow (wviewer::hist_follow): the two steps that hold a strip of the other kind are rewritten, the step of the user's own strip is left as it is" \
        [list $n [lmap st $::wviewer::undo_hist(uf/tok) {uf_of $st}] [lmap st $::wviewer::redo_hist(uf/tok) {uf_of $st}]] \
        {2 {{{{0 {} {}} {0 {} {}}} 0} {{{1 -9 -8}} 0}} {{{{0 {} {}} {0 {} {}}} {1 {{} {}} replace}}}}
    check "V2085-1 ...on the SAME analysis no step is touched, and a viewer with no history answers 0" \
        [list [pcall wviewer::hist_follow uf/tok tran] [pcall wviewer::hist_follow uf/none tran] [pcall wviewer::hist_follow uf/tok {}]] {0 0 0}
    ## the tabs that are not shown keep their steps in their records
    set ::wviewer::curtab(uf/tok) 0
    set ::wviewer::tabstash(uf/tok) [list [dict create undo [list [list [list $b] 0]]] [dict create undo [list [list [list $b] 0]] redo [list [list [list $mine] 0]]]]
    set n [pcall wviewer::hist_follow uf/tok tran]
    check "V2085-1 ...and the steps of a TAB THAT IS NOT SHOWN, which are in the tab's record: they follow too; the record of the tab shown is not read (its steps are the live lists)" \
        [list $n [lmap st [dict get [lindex $::wviewer::tabstash(uf/tok) 1] undo] {uf_of $st}] [lmap st [dict get [lindex $::wviewer::tabstash(uf/tok) 1] redo] {uf_of $st}] \
              [lmap st [dict get [lindex $::wviewer::tabstash(uf/tok) 0] undo] {uf_of $st}]] \
        {1 {{{{0 {} {}}} 0}} {{{{1 -9 -8}} 0}} {{{{1 3.4 6.9}} 0}}}
    unset ::wviewer::undo_hist(uf/tok) ::wviewer::redo_hist(uf/tok) ::wviewer::tabstash(uf/tok) ::wviewer::curtab(uf/tok)
    set fm [info body wviewer::follow_moved]
    check "V2085-1 ...WITH NOTHING SHOWN at the load the steps follow too, unless the follow before was on the analysis now in view (wviewer::follow_moved's second arm)" \
        [regexp -all {wviewer::hist_follow \$token} $fm] 2
    check "V2085-1 ...it is asked where a load owes the strips the follow (wviewer::follow_moved, when wviewer::follow_due), before the strips on screen follow; u and U themselves take a step as it stands" \
        [list [expr {[string first {wviewer::hist_follow $token} $fm] >= 0 && [string first {wviewer::hist_follow $token} $fm] < [string first {wviewer::run_follow $token} $fm]}] \
              [regexp -all {step_follow|hist_follow} [info body wviewer::history_step]]] {1 0}
}

if {$GUI} {
    ## a run of the session that ends, its results file written anew
    proc uf_run {key an} {
        pcall ase::session_update $key [dict replace [ase::session_state $key] analyses $an]
        file mtime $::ms_raw [expr {[file mtime $::ms_raw] + 5}]
        ms_finished $key
    }
    ## `u` (or `U`) pressed UNTIL NOTHING CHANGES: per press that changed
    ## something, each strip's traces and Log X (a bound of twenty presses)
    proc uf_walk {key which} {
        set out {}
        for {set i 0} {$i < 20} {incr i} {
            set b [list [ms_seen $key] [pcall wviewer::history_depth $key]]
            if {[ms_key$which $key] ne {ok}} { lappend out NOFOCUS ; break }
            if {[list [ms_seen $key] [pcall wviewer::history_depth $key]] eq $b} { break }
            lappend out [lmap s [ms_seen $key] {lrange $s 0 1}]
        }
        return $out
    }
    group V2085-2 {
        set key [ms_session v2 tbms {{name A expr v(a) save 1 plot 1} {name B expr v(b) save 1 plot 1}}]
        ms_both $::ms_raw 1.0
        ms_finished $key
        ms_ready $key
        set tr0 [ms_seen $key]
        uf_run $key $::ms_an_ac
        ms_b3box $key 0
        check "V2085-2 fixture: a run's transient plot, then its AC plot (the plot's own undo step) and a right-button box on it (a second step)" \
            [list [ms_cur $key] [ms_logs $key] [expr {[ms_x $key 0] ne {0 6}}] [lindex [pcall wviewer::history_depth $key] 0]] {ac 1 1 2}
        ms_select $key tran
        ms_key $key <Control-Key-r>
        set after [ms_seen $key]
        check "V2085-2 Ctrl-R onto the transient: the whole run on a linear X" [list [ms_cur $key] [ms_logs $key] [ms_xs $key]] {tran 0 {{0 1e-08}}}
        set k [ms_keyu $key]
        check "V2085-2 THE CARD, the first u (it takes the box back): the transient stays on a LINEAR X, the whole run (it went to a logarithmic X, -9.602 .. -8: decades of time)" \
            [list $k [ms_logs $key] [ms_xs $key]] {ok 0 {{0 1e-08}}}
        check "V2085-2 ...that press showed nothing new, and the status line says so" [list [expr {[ms_seen $key] eq $after}] [ms_word $key]] {1 {press u again: that step, no change}}
        set k [ms_keyu $key]
        check "V2085-2 THE CARD, the second u (it takes the plot back): still a linear X over the whole run" \
            [list $k [ms_logs $key] [ms_xs $key]] {ok 0 {{0 1e-08}}}
        check "V2085-2 ...u once more has nothing to take and says so; the strips are as they were" \
            [list [ms_keyu $key] [ms_word $key] [ms_logs $key]] {ok {u: nothing to undo} 0}
        set k [ms_keyU $key]
        set u1 [list [ms_logs $key] [ms_xs $key]]
        set k2 [ms_keyU $key]
        check "V2085-2 U and U give the two steps again: the transient on a linear X after each (the box of the AC plot, a window in decades, is not put over it)" \
            [list $k $u1 $k2 [ms_logs $key] [ms_xs $key] [pcall wviewer::history_depth $key]] {ok {0 {{0 1e-08}}} ok 0 {{0 1e-08}} {2 0}}
        check "V2085-2 THE WALK against a hand list: u until nothing changes takes two steps and U until nothing changes gives two; no press of it leaves a logarithmic strip" \
            [list [llength [uf_walk $key u]] [ms_logs $key] [pcall wviewer::history_depth $key] [llength [uf_walk $key U]] [ms_logs $key] [pcall wviewer::history_depth $key]] \
            {2 0 {0 2} 2 0 {2 0}}
        check "V2085-2 no background error" $::ms_bg {}
        ms_done $key
    }
    group V2085-3 {
        set key [ms_base v3 ac]
        ms_axis $key 1 {Linear X}
        ms_axis $key 1 {Log X}
        ms_axis $key 1 {Linear X}
        check "V2085-3 fixture: an AC result on three strips; Linear X, Log X and Linear X again chosen on the second (three steps); it is linear and the user's" \
            [list [ms_logs $key] [ms_by $key] [lindex [pcall wviewer::history_depth $key] 0]] {{1 0 1} {- user -} 3}
        ms_select $key tran
        ms_key $key <Control-Key-r>
        check "V2085-3 Ctrl-R onto the transient: the plain strips follow, the user's keeps its kind" [list [ms_cur $key] [ms_logs $key] [ms_by $key]] {tran {0 0 0} {- user -}}
        set k [ms_keyu $key]
        check "V2085-3 u puts the second strip's step back (logarithmic there, nobody's kind over the AC result): it takes the kind of the result in view, linear; no strip is logarithmic over the transient" \
            [list $k [ms_logs $key]] {ok {0 0 0}}
        set k [ms_keyu $key]
        check "V2085-3 ...the next u puts back the step where the USER had set Linear X over the AC result: the strip is linear and carries the user's mark, as the step held it" \
            [list $k [ms_logs $key] [ms_by $key]] {ok {0 0 0} {- user -}}
        ms_done $key
        set key [ms_base v3b ac]
        ms_b3box $key 0
        set z [ms_seen $key]
        set k [ms_keyu $key]
        set fit [ms_seen $key]
        set k2 [ms_keyU $key]
        check "V2085-3 THE SAME ANALYSIS: a box, u and U over the AC result walk as before: u shows the whole sweep, U the box again, every strip logarithmic" \
            [list $k $k2 [expr {$fit ne $z}] [lindex [lindex $fit 0] 2] [expr {[ms_seen $key] eq $z}] [ms_logs $key]] {ok ok 1 {0 6} 1 {1 1 1}}
        check "V2085-3 no background error" $::ms_bg {}
        ms_done $key
    }
    group V2085-4 {
        set key [ms_base v4 ac]
        ms_b3box $key 0
        set id2 [pcall wviewer::new_tab $key]
        update
        pcall wviewer::add_trace $key 0 v(a)
        update
        ms_select $key tran
        ms_key $key <Control-Key-r>
        set t2 [list [ms_cur $key] [ms_logs $key]]
        set sel [pcall wviewer::select_tab 1 $key]
        update
        set k [ms_keyu $key]
        check "V2085-4 TWO TABS: a box on the AC plot of the first tab (a step there), a second tab made, Ctrl-R onto the transient with the second tab shown; back in the first tab u takes the box back and the three strips stay on a linear X over the whole run (they came back logarithmic: the card's picture, one tab away)" \
            [list $t2 $sel $k [ms_cur $key] [ms_logs $key] [ms_xs $key]] {{tran 0} 1 ok tran {0 0 0} {{0 1e-08} {0 1e-08} {0 1e-08}}}
        check "V2085-4 no background error" $::ms_bg {}
        ms_done $key
        ## two windows: the load in one leaves the steps of the other alone
        set k1 [ms_base v4a ac]
        set raw1 $::ms_raw
        ms_b3box $k1 0
        set k2 [ms_base v4b ac]
        ms_b3box $k2 0
        set z2 [ms_seen $k2]
        set ::ms_raw $raw1
        ms_select $k1 tran
        ms_key $k1 <Control-Key-r>
        set ku [ms_keyu $k2]
        set fit2 [list [ms_logs $k2] [ms_xs $k2]]
        set kU [ms_keyU $k2]
        check "V2085-4 TWO WINDOWS: Ctrl-R onto the transient in the first window; in the second, still over its AC result, u takes its box back (the whole sweep, logarithmic) and U gives the box again, as before" \
            [list [ms_cur $k1] [ms_cur $k2] $ku $fit2 $kU [expr {[ms_seen $k2] eq $z2}]] {tran ac ok {{1 1 1} {{0 6} {0 6} {0 6}}} ok 1}
        check "V2085-4 no background error" $::ms_bg {}
        ms_done $k1
        ms_done $k2
    }
    group V2085-5 {
        set key [ms_base v5 ac]
        ms_b3box $key 0
        set c [pcall wviewer::clear_all $key]
        update
        set shown [ms_trs $key]
        ms_select $key tran
        ms_key $key <Control-Key-r>
        set k [ms_keyu $key]
        check "V2085-5 NOTHING SHOWN AT THE LOAD: an AC plot, a box, every waveform taken out (one step), Ctrl-R onto the transient, u: the three strips come back on a LINEAR X over the whole run (they came back logarithmic, -9.602 .. -8: decades of time)" \
            [list [llength [concat {*}$shown]] [ms_cur $key] $k [ms_trs $key] [ms_logs $key] [ms_xs $key]] {0 tran ok {v(a) v(b) v(b)} {0 0 0} {{0 1e-08} {0 1e-08} {0 1e-08}}}
        check "V2085-5 no background error" $::ms_bg {}
        ms_done $key
        set key [ms_base v5b ac]
        ms_b3box $key 0
        pcall wviewer::clear_all $key
        update
        ms_select $key ac
        ms_key $key <Control-Key-r>
        set k [ms_keyu $key]
        check "V2085-5 ...A RELOAD OF THE SAME ANALYSIS with nothing shown (Results > Select of the AC analysis, Ctrl-R) rewrites no step: u brings the three strips back logarithmic over the AC result, as they were taken" \
            [list [ms_cur $key] $k [ms_trs $key] [ms_logs $key]] {ac ok {v(a) v(b) v(b)} {1 1 1}}
        check "V2085-5 no background error" $::ms_bg {}
        ms_done $key
    }
} else {
    puts "skip: V2085-2 to V2085-5 need a display (the real viewer, a right-button box, real keys)"
}

ms_end
