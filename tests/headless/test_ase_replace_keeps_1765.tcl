# tests/headless/test_ase_replace_keeps_1765.tcl -- the plot destination
# Replace takes out ASE-L's own traces only; what the user plotted by hand
# stays, and after a finished run it goes on showing the run it was plotted
# from until `~` (issue 1765).
#
# The user (2026-11-25): "When the plot mode ... says Replace, and simulation
# finishes or user presses the ~ Plot button, plotting should only replace the
# plots that are specified to be plotted in the Saves pane of ASE-L. That is,
# we don't blank the canvas in Waveform Viewer and only draw these waveforms.
# Those plots that the user plotted manually after the sim should be retained.
# Should they continue to show the waveforms from old sim ...? yes AND no - yes
# for the 'auto plot' that happens because sim finished (BTW, we need to insert
# an option item somewhere in the menu like Cadence ADE-L has - saying WHETHER
# ASE-L should automatically plot after simulation completes. Default can be
# yes.) -- and, no for the case of the user intentionally plotting using the ~
# button. In that case ... we also update the existing user-manually-plotted
# waveforms."
#
# Issue    doc/claude/issues/1765-*.md
# Code     src/wave_viewer.tcl wviewer::owned_indices, owned_drop, owned_clear,
#          auto_plot_strips, hold_manual, hold_release, held_pin, held_plain
#          src/ase_window.tcl ase::ui::auto_plot, auto_plot_idle,
#          set_plot_after_sim; src/ase.tcl ase::plot_after_sim_of
#          src/scheduler.c `xschem raw rekey`
# Fixture  a transient raw written here (rk_tran): v(a) rises 0..amp, v(b)
#          falls amp..0, v(c) = amp/2 + v(a)/4. A "run" is the file written
#          again with another amp and a later time, so v(b)'s first point
#          says which run a trace shows.
#
# Bands (both arms)
#   RP1  which traces are ASE-L's: the marked ones, and every trace of an auto
#        strip from before the marks
#   RP2  the kept names: made, parsed, pinned, and taken off again
#   RP3  the strips ASE-L's plot readies: a trace plotted by hand in an auto
#        strip stays; a surplus auto strip holding one stays as an ordinary
#        strip, an empty one goes; an auto strip from before the marks is
#        emptied; one of ASE-L's traces dragged to a hand strip leaves it;
#        another subwindow is untouched; a target on a strip that goes stays
#        in its subwindow; a strip left empty drops its stored Y and keeps X
#   RP4  the option: its default, the rc variable, the state key written only
#        when it is not the default, one log line on a change
#   RP5  a finished run plots only when the option says so and says `run`;
#        `~` says `user`
#   RP6  `xschem raw rekey`
#   RP7  a pasted copy of one of ASE-L's traces is the user's own
#   RP8  nothing of a kept run is saved
# Bands (display arm only)
#   RK1  the fixture: `~` plots the row; its trace is marked, its strip too
#   RK2  `~` again under Replace: the hand strip and the hand trace inside
#        ASE-L's strip stay, the row comes back once; one undo step
#   RK3  a finished run under Replace: the row shows the new run, what was
#        plotted by hand shows the old one (by the database, by the engine's
#        own fit, by the rect); the legend says so; a zoom on the hand strip
#        is kept; the saved state holds no kept name
#   RK4  a second finished run: a trace kept at the first run stays on the
#        first, one plotted by hand since stays on the second
#   RK5  `~`: every trace shows the result, the kept data is gone
#   RK6  a hand expression: kept with its run, evaluated again by `~`
#   RK7  undo back to a model holding a kept trace, after `~`: the trace comes
#        back as a plain one
#   RK8  the option off: a finished run changes nothing in the viewer; `~`
#        then brings everything to the new run
#   RK9  the menu entry: where it is, what a real click does, the tick
#        following a script; the state file
#   RK10 the other destinations after a run: nothing is kept (as before)
#   RK11 nothing ticked: a run changes nothing; `~` takes out ASE-L's traces,
#        keeps the hand strip and brings it to the result
#   RK12 multi-plot: the hand strip keeps its place among ASE-L's strips
#   RK13 a kept strip zoomed in X keeps X and Y through a finished run; then
#        `~`: the X window stays and Y is fitted to the result
#   RK14 a row whose net the new run lacks is refused as with nothing kept,
#        never drawn from the kept run; a hand expression that cannot be
#        evaluated is not kept, and the run that brings its net draws it
#   RK15 a run of another analysis keeps nothing, and what was kept follows it
#   RK16 a hand trace that names the result's own database, beside a plain
#        one: both are kept (the database is renamed once)
#   RK17 a finished run whose file cannot be read: the viewer is as it was
#        (the data under its own name, nothing kept), and the saved state
#        names no kept database
#   RK18 a results file read while it held no point is not kept
#   RK19 the time in a kept trace's legend is the time its data was written;
#        when the window does not know it, the legend says `@earlier`
# A strip whose waveforms all stay keeps its X and Y (the user's ruling on issue
# 1780, Open 7)
#   RK20 two hand strips of different ranges in multi-plot, through two
#        finished runs under Replace: each keeps X and Y, ASE-L's row is
#        fitted to each run; `~` fits both to the result
#   RK21 a strip a Direct Plot left on an earlier run, through a finished run
#        under Append, New SubWin and New Win: it keeps X and Y
#   RK22 a strip with one waveform kept and one that follows is fitted
# The review of the rulings of 2026-11-27 (issue 1780)
#   RK23 a kept strip whose X nobody zoomed follows the fit of its subwindow
#        at a finished run with a longer sweep, whether or not its Y was
#        dragged; its Y stays; and again at the run after it
#   RK24 the same at a Direct Plot from a run with a longer sweep: the picked
#        net and the kept strips on one time axis; and at the load after it
#   RK25 a finished run's plot that draws its rows into a window the shorter
#        run does not reach: the Command window names them, once; `f` then
#        fits; the plot button fits and says nothing; the rows alone are
#        fitted and nothing is said
#   RK26 the strip a finished run adds under Append beside a kept, zoomed
#        strip joins the X window its subwindow shows
#   RK27 a Ctrl-R, and a plot button, that read nothing leave every strip in
#        the X and Y it showed; so does the next finished run. The plot
#        button leaves a row's earlier version too, takes no undo step and
#        says that nothing was read; a finished run's plot goes on as it did.
#        Pressed with no row ticked the button takes ASE-L's rows out under
#        Replace, and its sentence then does not say that the viewer shows
#        what it showed; for the session's own file and for a picked one.
#        Where that press takes nothing out the words stay: under Append, New
#        SubWin and New Win, and under Replace with only a net made by hand
#        on screen (the review of the driver's repairs)
#   RK28 waveforms left on a transient, then a read of the AC analysis by a
#        Direct Plot, by a finished run under Replace, Append, New SubWin and
#        New Win, and by a Direct Plot or a difference that reads an AC file
#        picked by path in Results > Select: none stays on the transient, and
#        one line in the Command window says so, once; a read that finds
#        nothing leaves them where they were and says nothing. A row with
#        versions left on two earlier runs comes back as one trace: the line
#        counts the trace that stays and says that a version was taken out.
#        Under Replace the line counts no trace of ASE-L's own: with rows
#        alone kept nothing is said, and (h) a net made by hand with a later
#        version is counted alone (the review of the driver's repairs)
#   RK31 a net the file picked by path in Results > Select lacks, asked for
#        by a Direct Plot or a difference: the refusal names the file, and
#        Last run as the cure only in a session that has a run to select
# Bands (both arms)
#   RK29 the pure halves of RK23 to RK28
#   RK30 the line a plot says when kept waveforms follow its read: the
#        sentence, said once, with the versions taken out; which traces it
#        counts; which keep forgets an earlier note
#   RK32 the pure halves of RK31, and the Direct Plot click on a device pin
#        whose current the picked file lacks
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_ase_replace_keeps_1765
#   tests/headless/run_suites.sh test_ase_replace_keeps_1765

source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc pcall {args} {
    if {[catch {uplevel 1 $args} r]} { return "ERR:[string map [list \{ ( \} )] $r]" }
    return $r
}
proc group {name script} {
    if {[info exists ::env(ONLY)] && $name ni [split $::env(ONLY) ,]} { return }
    if {[catch {uplevel 1 $script} e]} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        incr ::fail
    }
}

set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch ase_replace_keeps_1765]

# THE DIFFERENCE `minuend` MINUS `subtrahend` by Plot Difference's own finish
# (ase::ui::pd_finish): the two picks, in the order the product turns into that
# difference, asked of its own label (ase::diff_label). The rows here use a
# difference to have one, and are not about which way round two picks are
# taken: test_ase_plot_difference_1727 fences that alone (the user's ruling of
# 2026-12-16, issue 1846, turned it to first minus second). A label of neither
# shape is no order at all, and raises.
proc pd_picks {an minuend subtrahend} {
    set l [ase::diff_label $an v(p) v(q)]
    foreach {as picks} [list v(p)-v(q) [list $minuend $subtrahend] mag(v(p)-v(q)) [list $minuend $subtrahend] \
                             v(q)-v(p) [list $subtrahend $minuend] mag(v(q)-v(p)) [list $subtrahend $minuend]] {
        if {$l eq $as} { return $picks }
    }
    error "pd_picks: ase::diff_label answered '$l', which is neither order"
}

set GUI [expr {[info commands toplevel] ne {} && [info commands winfo] ne {}}]

## every ase::echo and every viewer sentence is recorded
set ::rk_echoes {}
rename ::ase::echo ::rk_echo_orig
proc ::ase::echo {msg args} {
    lappend ::rk_echoes $msg
    return [::rk_echo_orig $msg {*}$args]
}

## A transient raw: time 0..tend, v(a) rising 0..amp, v(b) falling amp..0,
## v(c) = amp/2 + v(a)/4. Binary.
proc rk_tran {path tend amp {np 41}} {
    set f [open $path w]
    fconfigure $f -translation binary
    puts -nonewline $f "Title: rk fixture\nDate: Wed Nov 25 00:00:00  2026\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: 4\nNo. Points: $np\nVariables:\n\t0\ttime\ttime\n\t1\tv(a)\tvoltage\n\t2\tv(b)\tvoltage\n\t3\tv(c)\tvoltage\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set t [expr {$tend * $i / ($np - 1.0)}]
        set a [expr {$amp * $i / ($np - 1.0)}]
        puts -nonewline $f [binary format q4 [list $t $a [expr {$amp - $a}] [expr {$amp / 2.0 + $a / 4.0}]]]
    }
    close $f
}
## The same without v(c) (a run that no longer saves that net)
proc rk_tran_noc {path tend amp {np 41}} {
    set f [open $path w]
    fconfigure $f -translation binary
    puts -nonewline $f "Title: rk fixture\nDate: Wed Nov 25 00:00:00  2026\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: 3\nNo. Points: $np\nVariables:\n\t0\ttime\ttime\n\t1\tv(a)\tvoltage\n\t2\tv(b)\tvoltage\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set t [expr {$tend * $i / ($np - 1.0)}]
        set a [expr {$amp * $i / ($np - 1.0)}]
        puts -nonewline $f [binary format q3 [list $t $a [expr {$amp - $a}]]]
    }
    close $f
}
## An AC raw of the same vectors over 1 Hz .. 1 MHz (complex, as ngspice writes it)
proc rk_ac {path {np 21}} {
    set f [open $path w]
    fconfigure $f -translation binary
    puts -nonewline $f "Title: rk fixture\nDate: Wed Nov 25 00:00:00  2026\nPlotname: AC Analysis\nFlags: complex\nNo. Variables: 4\nNo. Points: $np\nVariables:\n\t0\tfrequency\tfrequency\n\t1\tv(a)\tvoltage\n\t2\tv(b)\tvoltage\n\t3\tv(c)\tvoltage\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set fr [expr {pow(10.0, 6.0 * $i / ($np - 1.0))}]
        set m [expr {1.0 / (1.0 + $i)}]
        puts -nonewline $f [binary format q8 [list $fr 0.0 $m 0.0 [expr {2 * $m}] 0.0 [expr {3 * $m}] 0.0]]
    }
    close $f
}
## A transient whose header says it holds no point yet: what a results file
## looks like while its run is writing it
proc rk_tran_empty {path} {
    set f [open $path w]
    fconfigure $f -translation binary
    puts -nonewline $f "Title: rk fixture\nDate: Wed Nov 25 00:00:00  2026\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: 4\nNo. Points: 0\nVariables:\n\t0\ttime\ttime\n\t1\tv(a)\tvoltage\n\t2\tv(b)\tvoltage\n\t3\tv(c)\tvoltage\nBinary:\n"
    close $f
}
## the file's time moved `dt` seconds on from what it was (after any writer)
proc rk_later {a0mtime dt} { file mtime $::rk_raw [expr {$a0mtime + $dt}] }
## A session on <scratch>/<sub> whose results file is written by rk_tran.
proc rk_session {sub cell outs amp} {
    set d [file join $::scratch $sub]
    file delete -force $d
    file mkdir $d
    set ::rk_raw [file join $d ${cell}_ase.raw]
    rk_tran $::rk_raw 10e-9 $amp
    set sf [file join $d s.state]
    set f [open $sf w]
    puts $f "version 1"
    puts $f "simulator ngspice"
    puts $f "design {lib rk cell $cell view schematic}"
    puts $f "rundir [list $d]"
    puts $f "temperature 27"
    puts $f "analyses [list {{type op enabled 1} {type dc enabled 0} {type ac enabled 0} {type tran enabled 1 stop 10n step 100p}}]"
    puts $f "outputs [list $outs]"
    close $f
    set key rk/$cell/$sub
    catch {ase::session_close $key}
    ase::session_open $key $sf
    return $key
}
## The "run": the results file written again with another amplitude, its time
## moved `dt` seconds on, so the move is certain on any file system clock.
proc rk_rerun {amp dt} {
    file stat $::rk_raw a0
    rk_tran $::rk_raw 10e-9 $amp
    file mtime $::rk_raw [expr {$a0(mtime) + $dt}]
    return [expr {[file mtime $::rk_raw] != $a0(mtime)}]
}
proc rk_outs {key outs} {
    set st [ase::session_state $key]
    dict set st outputs $outs
    ase::session_update $key $st
}
proc rk_gs {key} {
    if {[catch {dict get [wviewer::layout_for $key] graphs} gs]} { return {} }
    return $gs
}
## the strips as {auto {vec[*] ...}}: a `*` after a vector marks ASE-L's own
proc rk_strips {key} {
    lmap G [rk_gs $key] {
        list [wviewer::dget $G auto 0] [lmap t [wviewer::dget $G traces {}] {
            format %s%s [wviewer::dget $t vec [wviewer::dget $t expr ?]] [expr {[wviewer::dget $t byase 0] eq {1} ? {*} : {}}]
        }]
    }
}
## a hand strip / an auto strip of the model bands: one trace each
proc rk_tr {ex {own 0}} {
    set t [dict create expr $ex name {} vec $ex color 4]
    if {$own} { dict set t byase 1 }
    return $t
}
proc rk_strip {traces args} {
    dict merge [dict create traces $traces logx 0 logy 0 x1 {} x2 {} y1 {} y2 {}] $args
}
proc rk_lay {token mode gs tgt} {
    dict set ::wviewer::layouts $token [dict create sharedx 0 graphs $gs]
    dict set ::wviewer::windows $token top .rk_none
    set ::wviewer::mode($token) $mode
    set ::wviewer::target($token) $tgt
    set ::wviewer::wavehl($token) {}
}
proc rk_unlay {token} {
    catch {dict unset ::wviewer::layouts $token}
    catch {dict unset ::wviewer::windows $token}
    catch {unset ::wviewer::mode($token)}
    catch {unset ::wviewer::target($token)}
    catch {unset ::wviewer::wavehl($token)}
}
## One Direct Plot click on a device pin, in the mode as Direct Plot arms it.
## Naming a pin needs a schematic, so the namer alone answers a fixed current
## here, i(r9:n1); the file that is asked whether it holds that current, the
## queue and the sentence are the product's. -> what the click answered and
## what it queued
proc rk_pinclick {key} {
    rename ::ase::ui::sod_terminal_resolve ::ase::ui::rk_resolve_orig
    proc ::ase::ui::sod_terminal_resolve {key term} { return [dict create ok 1 tokens {r9:n1} label {R9 pin n1} caution {}] }
    array unset ::ase::ui::sod $key,*
    array set ::ase::ui::sod [list $key,flavor {save 0 plot 1} $key,mode plot $key,count 0 $key,queue {} $key,qcolors {}]
    set r [pcall ase::ui::sod_terminal_pick $key [dict create instname R9 pinname n1 inst 0 pin 0 others {}]]
    set q NOQUEUE
    catch {set q $::ase::ui::sod($key,queue)}
    array unset ::ase::ui::sod $key,*
    rename ::ase::ui::sod_terminal_resolve {}
    rename ::ase::ui::rk_resolve_orig ::ase::ui::sod_terminal_resolve
    return [list $r $q]
}

# =============================================================================
# RP1 -- WHICH TRACES ARE ASE-L'S
# =============================================================================
group RP1 {
    set own  [rk_strip [list [rk_tr v(a) 1] [rk_tr v(h)] [rk_tr v(b) 1]] auto 1 own 1]
    set old  [rk_strip [list [rk_tr v(a)] [rk_tr v(b)]] auto 1]
    set hand [rk_strip [list [rk_tr v(h)] [rk_tr v(a) 1]]]
    check "RP1 a marked auto strip: the marked traces, not the one plotted by hand" \
        [pcall wviewer::owned_indices $own] {0 2}
    check "RP1 an auto strip from before the marks: every trace" \
        [pcall wviewer::owned_indices $old] {0 1}
    check "RP1 a hand strip: only a trace that carries the mark (one dragged there)" \
        [pcall wviewer::owned_indices $hand] {1}
    check "RP1 a strip with no trace, and something that is no strip: none" \
        [list [pcall wviewer::owned_indices [rk_strip {} auto 1]] [pcall wviewer::owned_indices {not a dict at all x}]] {{} {}}
    check "RP1 owned_less hands back the strip without them, and an untouched strip as it is" \
        [list [lmap t [dict get [pcall wviewer::owned_less $own] traces] {dict get $t vec}] \
              [expr {[pcall wviewer::owned_less [rk_strip [list [rk_tr v(h)]]]] eq [rk_strip [list [rk_tr v(h)]]]}]] \
        {v(h) 1}
    check "RP1 owned_in counts them over a range of strips, and nothing outside it" \
        [list [pcall wviewer::owned_in [list $own $old $hand] 0 2] [pcall wviewer::owned_in [list $own $old $hand] 2 2] \
              [pcall wviewer::owned_in [list $own $old $hand] 1 9]] {5 1 3}
    check "RP1 all_graphs with `o<index>` leaves out ASE-L's traces of that strip only" \
        [pcall apply {{own hand} {
            rk_lay rp1 single [list $own $hand] 0
            set r [lmap G [wviewer::all_graphs rp1 {o0}] {lmap t [dict get $G traces] {dict get $t vec}}]
            rk_unlay rp1
            return $r
        }} $own $hand] {v(h) {v(h) v(a)}}
}

# =============================================================================
# RP2 -- THE KEPT NAMES
# =============================================================================
group RP2 {
    check "RP2 a kept name is the path and a number, and parses back" \
        [list [pcall wviewer::held_name /r/tb_ase.raw 3] [pcall wviewer::held_parse /r/tb_ase.raw@held3]] \
        {/r/tb_ase.raw@held3 {/r/tb_ase.raw 0 3}}
    check "RP2 one a trace named itself says so, and gives its path back" \
        [list [pcall wviewer::held_name /r/d.vcd 4 1] [pcall wviewer::held_parse /r/d.vcd@heldx4]] \
        {/r/d.vcd@heldx4 {/r/d.vcd 1 4}}
    check "RP2 a path the node grammar cannot carry is spelled so that it can, and any other name parses to nothing" \
        [list [pcall wviewer::db_path_safe [pcall wviewer::held_name {/r/my dir/x.raw} 1]] \
              [pcall wviewer::held_parse /r/tb_ase.raw] [pcall wviewer::held_parse /r/x@held] [pcall wviewer::held_parse {}]] \
        {1 {} {} {}}
    set gs [list [rk_strip [list [rk_tr v(a) 1] [rk_tr v(h)]] auto 1 own 1] \
                 [rk_strip [list [rk_tr v(g)] [dict merge [rk_tr d1] {rawfile /r/d.vcd sim_type vcd}] \
                                 [dict create expr v(x) name {} vec {} color 4]]]]
    set map [dict create {} {/r/tb.raw@held1 tran} {/r/d.vcd vcd} /r/d.vcd@heldx2]
    set pinned [pcall wviewer::held_pin $gs $map]
    check "RP2 held_pin: a hand trace of the current database takes the kept name and its analysis; ASE-L's own does not" \
        [lmap t [dict get [lindex $pinned 0] traces] {list [wviewer::dget $t rawfile -] [wviewer::dget $t sim_type -]}] \
        {{- -} {/r/tb.raw@held1 tran}}
    check "RP2 ...one that named a database takes that database's kept name; one with no vector is left" \
        [lmap t [dict get [lindex $pinned 1] traces] {list [wviewer::dget $t rawfile -] [wviewer::dget $t sim_type -]}] \
        {{/r/tb.raw@held1 tran} {/r/d.vcd@heldx2 vcd} {- -}}
    check "RP2 held_count counts the pinned traces" [pcall wviewer::held_count $pinned] 3
    check "RP2 with the vectors the kept database holds named, a trace of another vector is not pinned to it (it has nothing to show there); one that names its own database still is" \
        [list [lmap t [dict get [lindex [pcall wviewer::held_pin $gs $map {v(zz)}] 0] traces] {dict exists $t rawfile}] \
              [lmap t [dict get [lindex [pcall wviewer::held_pin $gs $map {v(zz)}] 1] traces] {dict exists $t rawfile}] \
              [lmap t [dict get [lindex [pcall wviewer::held_pin $gs $map {v(h)}] 0] traces] {dict exists $t rawfile}]] \
        {{0 0} {0 1 0} {0 1}}
    check "RP2 held_plain takes every pin off again: the strips are what they were, byte for byte" \
        [expr {[pcall wviewer::held_plain $pinned] eq $gs}] 1
    check "RP2 ...except the ones whose kept database is named as still loaded" \
        [pcall wviewer::held_count [pcall wviewer::held_plain $pinned [list {/r/tb.raw@held1 tran}]]] 2
    check "RP2 with no map for its database a trace is not pinned, and strips with no pin come back as they are" \
        [list [pcall wviewer::held_count [pcall wviewer::held_pin $gs [dict create]]] \
              [expr {[pcall wviewer::held_plain $gs] eq $gs}]] {0 1}
    check "RP2 a kept database is named by its file where a database is named, never by the kept name" \
        [list [regexp {^tb\.raw, earlier run \(tran\)$} [pcall wviewer::db_label /r/tb.raw@held1 tran]] \
              [pcall wviewer::db_label /r/tb.raw tran]] {1 {tb.raw (tran)}}
}

# =============================================================================
# RP3 -- THE STRIPS ASE-L'S PLOT READIES (the model alone)
# =============================================================================
group RP3 {
    ## single-plot: one auto strip holding a row and a trace plotted by hand
    rk_lay rp3 single [list [rk_strip [list [rk_tr v(a) 1] [rk_tr v(h)]] auto 1 own 1] \
                            [rk_strip [list [rk_tr v(g)]]]] 0
    set gis [pcall wviewer::auto_plot_strips rp3 2]
    check "RP3 single-plot: ASE-L's trace leaves its strip, the trace plotted by hand in it stays, the hand strip is untouched, and both rows are handed that strip" \
        [list [rk_strips rp3] $gis] {{{1 v(h)} {0 v(g)}} {0 0}}

    ## multi-plot: three auto strips, the last one also holding a hand trace;
    ## two rows now
    rk_lay rp3 multi [list [rk_strip [list [rk_tr v(c) 1]] auto 1 own 1] \
                           [rk_strip [list [rk_tr v(b) 1]] auto 1 own 1] \
                           [rk_strip [list [rk_tr v(a) 1] [rk_tr v(h)]] auto 1 own 1]] 0
    set gis [pcall wviewer::auto_plot_strips rp3 2]
    check "RP3 multi-plot, a row fewer: the surplus auto strip that holds a trace plotted by hand stays, as an ordinary strip" \
        [list [rk_strips rp3] $gis [lmap G [rk_gs rp3] {wviewer::dget $G own -}]] \
        {{{1 {}} {1 {}} {0 v(h)}} {1 0} {1 1 -}}
    rk_lay rp3 multi [list [rk_strip [list [rk_tr v(c) 1]] auto 1 own 1] \
                           [rk_strip [list [rk_tr v(b) 1]] auto 1 own 1] \
                           [rk_strip [list [rk_tr v(a) 1]] auto 1 own 1]] 0
    set gis [pcall wviewer::auto_plot_strips rp3 2]
    check "RP3 ...and a surplus auto strip left empty is removed (no blank band)" \
        [list [rk_strips rp3] $gis] {{{1 {}} {1 {}}} {1 0}}

    ## an auto strip from before the marks: everything in it was the tool's
    rk_lay rp3 single [list [rk_strip [list [rk_tr v(a)] [rk_tr v(b)]] auto 1] \
                            [rk_strip [list [rk_tr v(g)]]]] 0
    pcall wviewer::auto_plot_strips rp3 1
    check "RP3 an auto strip from before the marks is emptied whole, and carries the marks from then on" \
        [list [rk_strips rp3] [wviewer::dget [lindex [rk_gs rp3] 0] own -]] {{{1 {}} {0 v(g)}} 1}

    ## one of ASE-L's traces dragged to a hand strip
    rk_lay rp3 single [list [rk_strip [list [rk_tr v(b) 1]] auto 1 own 1] \
                            [rk_strip [list [rk_tr v(g)] [rk_tr v(a) 1]]]] 0
    pcall wviewer::auto_plot_strips rp3 1
    check "RP3 one of ASE-L's traces dragged to a hand strip leaves it; the hand trace beside it stays" \
        [rk_strips rp3] {{1 {}} {0 v(g)}}

    ## another subwindow is not this plot's
    rk_lay rp3 single [list [rk_strip [list [rk_tr v(a) 1]] auto 1 own 1 sw 1] \
                            [rk_strip [list [rk_tr v(b) 1]] auto 1 own 1 sw 2]] 0
    pcall wviewer::auto_plot_strips rp3 1
    check "RP3 another subwindow keeps ASE-L's earlier plot, traces and all" \
        [rk_strips rp3] {{1 {}} {1 v(b)*}}

    ## the target on a strip that goes
    rk_lay rp3 multi [list [rk_strip [list [rk_tr v(c) 1]] auto 1 own 1 sw 1] \
                           [rk_strip [list [rk_tr v(b) 1]] auto 1 own 1 sw 1] \
                           [rk_strip [list [rk_tr v(g)]] sw 2]] 1
    pcall wviewer::auto_plot_strips rp3 1
    check "RP3 a target on a surplus strip that goes stays in its subwindow, on the auto strip kept" \
        [list [rk_strips rp3] [wviewer::target_index rp3]] {{{1 {}} {0 v(g)}} 0}

    ## a strip left empty: nothing of its Y, its X kept
    rk_lay rp3 single [list [rk_strip [list [rk_tr v(a) 1]] auto 1 own 1 x1 1n x2 2n y1 0.2 y2 0.4 logy 1 yunit V] \
                            [rk_strip [list [rk_tr v(g)] [rk_tr v(b) 1]] x1 3n x2 4n y1 0.5 y2 0.6]] 0
    pcall wviewer::owned_drop rp3 0 1
    set gs [rk_gs rp3]
    check "RP3 a strip the removal leaves empty keeps its stored X and nothing of its Y; one that still holds a hand trace keeps its whole stored view" \
        [list [lmap k {x1 x2 y1 y2 logy yunit} {wviewer::dget [lindex $gs 0] $k -}] \
              [lmap k {x1 x2 y1 y2} {wviewer::dget [lindex $gs 1] $k -}]] \
        {{1n 2n {} {} 0 -} {3n 4n 0.5 0.6}}
    rk_unlay rp3
}

# =============================================================================
# RP4 -- THE OPTION
# =============================================================================
group RP4 {
    set saved [expr {[info exists ::ase_plot_after_sim] ? [list $::ase_plot_after_sim] : {}}]
    set ::ase_plot_after_sim {}
    check "RP4 the default is yes: an empty rc variable, an unset one" \
        [list [pcall ase::plot_after_sim_default] [pcall apply {{} { unset ::ase_plot_after_sim ; set r [ase::plot_after_sim_default] ; set ::ase_plot_after_sim {} ; return $r }}]] {1 1}
    check "RP4 norm reads any Tcl boolean and nothing else" \
        [lmap v {1 0 yes off true {} maybe 2} {pcall ase::plot_after_sim_norm $v}] {1 0 1 0 1 {} {} {}}
    set ::ase_plot_after_sim 0
    check "RP4 the rc variable sets the default" [pcall ase::plot_after_sim_default] 0
    set ::rk_echoes {}
    set ::ase_plot_after_sim perhaps
    set d1 [pcall ase::plot_after_sim_default]
    set d2 [pcall ase::plot_after_sim_default]
    check "RP4 a bad rc value reads yes and is said once" \
        [list $d1 $d2 [llength [lsearch -all -glob $::rk_echoes {*bad ase_plot_after_sim*}]]] {1 1 1}
    set ::ase_plot_after_sim {}
    check "RP4 a state's own key wins over the default, either way; a garbage one reads the default" \
        [list [pcall ase::plot_after_sim_of {plot_after_sim 0}] [pcall ase::plot_after_sim_of {plot_after_sim 1}] \
              [pcall ase::plot_after_sim_of {plot_after_sim nah}] [pcall ase::plot_after_sim_of {}]] {0 1 1 1}
    check "RP4 the key is a schema key that is omitted when empty" \
        [list [expr {{plot_after_sim} in $::ase::schema_keys}] [expr {{plot_after_sim} in $::ase::omit_if_empty}]] {1 1}

    set key [rk_session rp4 tbrp4 {} 1.0]
    set ::rk_logged {}
    rename ::ase::ui::log_action ::rk_log_orig
    proc ::ase::ui::log_action {line} { lappend ::rk_logged $line }
    set st0 [ase::session_state $key]
    check "RP4 a fresh session reads yes and holds no key" \
        [list [pcall ase::ui::plot_after_sim $key] [dict exists $st0 plot_after_sim]] {1 0}
    check "RP4 set to the value it has: nothing written, nothing logged" \
        [list [pcall ase::ui::set_plot_after_sim $key 1] [expr {[ase::session_state $key] eq $st0}] $::rk_logged] {1 1 {}}
    check "RP4 set off: the state holds the key, and one line is logged" \
        [list [pcall ase::ui::set_plot_after_sim $key 0] [pcall dict get [ase::session_state $key] plot_after_sim] \
              [pcall ase::ui::plot_after_sim $key] $::rk_logged] \
        [list 0 0 0 [list [list ase::ui::set_plot_after_sim $key 0]]]
    check "RP4 ...and it is written as one state line" \
        [lsearch -all -inline [split [ase::state_serialize [ase::session_state $key]] \n] {plot_after_sim*}] {{plot_after_sim 0}}
    check "RP4 set back to the default: the key is gone, so the state is what it was" \
        [list [pcall ase::ui::set_plot_after_sim $key yes] [expr {[ase::session_state $key] eq $st0}] [llength $::rk_logged]] {1 1 2}
    check "RP4 a state at the default writes no line" \
        [lsearch -all -inline [split [ase::state_serialize [ase::session_state $key]] \n] {plot_after_sim*}] {}
    set ::rk_echoes {}
    check "RP4 junk is refused with a sentence, an unknown session answers nothing" \
        [list [pcall ase::ui::set_plot_after_sim $key sometimes] [llength [lsearch -all -glob $::rk_echoes {*bad value 'sometimes'*}]] \
              [pcall ase::ui::set_plot_after_sim no/such/key 0] [pcall ase::ui::plot_after_sim no/such/key]] {{} 1 {} 1}
    ## where the rc default is off, the choice that costs a key is ON
    set ::ase_plot_after_sim 0
    check "RP4 with the rc default off, choosing on is what is written, and choosing off again removes it" \
        [list [pcall ase::ui::set_plot_after_sim $key 1] [pcall dict get [ase::session_state $key] plot_after_sim] \
              [pcall ase::ui::set_plot_after_sim $key 0] [dict exists [ase::session_state $key] plot_after_sim]] {1 1 0 0}
    set ::ase_plot_after_sim {}
    check "RP4 the sentence a user change prints names the rc line" \
        [list [regexp {^ase: auto plot after simulation = off \(.*: set ase_plot_after_sim 0\)$} [pcall ase::ui::plot_after_sim_msg 0]] \
              [regexp {^ase: auto plot after simulation = on \(.*: set ase_plot_after_sim 1\)$} [pcall ase::ui::plot_after_sim_msg 1]]] {1 1}
    rename ::ase::ui::log_action {}
    rename ::rk_log_orig ::ase::ui::log_action
    catch {ase::session_close $key}
    if {[llength $saved]} { set ::ase_plot_after_sim [lindex $saved 0] } else { set ::ase_plot_after_sim {} }
}

# =============================================================================
# RP5 -- WHO ASKS FOR THE PLOT, AND WHEN
# =============================================================================
group RP5 {
    set key [rk_session rp5 tbrp5 {{name A expr v(a) save 1 plot 1}} 1.0]
    set ::rk_ap {}
    rename ::ase::ui::auto_plot ::rk_ap_orig
    proc ::ase::ui::auto_plot {key args} { lappend ::rk_ap $args }
    pcall ase::ui::auto_plot_idle $key
    check "RP5 a finished run asks for the plot once, as a run" $::rk_ap {run}
    set ::rk_ap {}
    pcall ase::ui::set_plot_after_sim $key 0
    pcall ase::ui::auto_plot_idle $key
    check "RP5 with the option off a finished run asks for no plot" $::rk_ap {}
    pcall ase::ui::plot_outputs $key
    check "RP5 ...and ~ still does, as the user" $::rk_ap {user}
    pcall ase::ui::set_plot_after_sim $key 1
    rename ::ase::ui::auto_plot {}
    rename ::rk_ap_orig ::ase::ui::auto_plot
    check "RP5 the plot's second argument defaults to the user's" \
        [list [info args ::ase::ui::auto_plot] [info default ::ase::ui::auto_plot why d] $d] {{key why} 1 user}
    catch {ase::session_close $key}
}

# =============================================================================
# RP6 -- `xschem raw rekey`
# =============================================================================
group RP6 {
    set f [file join $::scratch rp6.raw]
    rk_tran $f 10e-9 1.0
    catch {xschem raw clear}
    check "RP6 fixture: the file is read as slot 0" \
        [list [pcall xschem raw read $f tran] [string trim [pcall xschem raw info]]] [list 1 "0 current\n0 $f tran"]
    check "RP6 a bad index, an empty name: 0, and nothing changes" \
        [list [pcall xschem raw rekey 7 x] [pcall xschem raw rekey 0 {}] [pcall xschem raw rekey zero x] \
              [string trim [pcall xschem raw info]]] [list 0 0 0 "0 current\n0 $f tran"]
    check "RP6 the slot takes the name, and its data stays" \
        [list [pcall xschem raw rekey 0 ${f}@held1] [pcall xschem raw rawfile] [pcall format %.4g [pcall xschem raw value v(b) 0]]] \
        [list 1 ${f}@held1 1]
    rk_tran $f 10e-9 2.0
    check "RP6 the file read again is then a second slot, holding the new data" \
        [list [pcall xschem raw read $f tran] [string trim [pcall xschem raw info]] [pcall format %.4g [pcall xschem raw value v(b) 0]]] \
        [list 1 "1 current\n0 ${f}@held1 tran\n1 $f tran" 2]
    check "RP6 a name another slot of the same analysis has is refused" \
        [list [pcall xschem raw rekey 1 ${f}@held1] [pcall xschem raw rawfile]] [list 0 $f]
    check "RP6 the renamed slot is still switched to by its name, with the data it had" \
        [list [pcall xschem raw switch ${f}@held1 tran] [pcall format %.4g [pcall xschem raw value v(b) 0]]] {1 1}
    catch {xschem raw clear}
}

# =============================================================================
# RP7 -- A PASTED COPY IS THE USER'S OWN
# =============================================================================
group RP7 {
    set gs [list [rk_strip {}]]
    set out [pcall wviewer::paste_traces_in_graphs $gs [list [list [rk_tr v(a) 1] [rk_tr v(h)]]] {0} {{5 6}}]
    check "RP7 a copy of one of ASE-L's traces lands without the mark, in the colour it was given" \
        [lmap t [dict get [lindex $out 0] traces] {list [dict get $t vec] [dict exists $t byase] [dict get $t color]}] \
        {{v(a) 0 5} {v(h) 0 6}}
    set kept [dict merge [rk_tr v(k)] {rawfile /r/tb.raw@held1 sim_type tran}]
    set named [dict merge [rk_tr d1] {rawfile /r/d.vcd@heldx2 sim_type vcd}]
    set out [pcall wviewer::paste_traces_in_graphs $gs [list [list $kept $named]] {0} {{5 6}}]
    check "RP7 a copy of a trace kept on an earlier run lands as the plain trace it was: no kept name, a database it named itself named again" \
        [lmap t [dict get [lindex $out 0] traces] {list [dict get $t vec] [wviewer::dget $t rawfile -] [wviewer::dget $t sim_type -]}] \
        {{v(k) - -} {d1 /r/d.vcd vcd}}
}

# =============================================================================
# RP8 -- NOTHING OF A KEPT RUN IS SAVED
# =============================================================================
group RP8 {
    set lay [dict create sharedx 0 graphs [list [rk_strip [list [dict merge [rk_tr v(h)] {rawfile /r/tb.raw@held1 sim_type tran}] [rk_tr v(a) 1]]]]]
    set plain [pcall wviewer::layout_held_plain $lay]
    check "RP8 a layout is written with a kept trace as the plain trace it was, the rest as it is" \
        [list [string match *@held* $plain] [lmap t [dict get [lindex [dict get $plain graphs] 0] traces] {dict keys $t}]] \
        {0 {{expr name vec color} {expr name vec color byase}}}
    set clean [dict create sharedx 0 graphs [list [rk_strip [list [rk_tr v(h)]]]]]
    check "RP8 a layout with nothing kept is handed back byte for byte" \
        [expr {[pcall wviewer::layout_held_plain $clean] eq $clean}] 1
}

# =============================================================================
# THE DISPLAY ARM: the real viewer
# =============================================================================
proc rk_ready {key} {
    set top [wviewer::window_for $key]
    for {set i 0} {$i < 300} {incr i} {
        update
        if {$top ne {} && [winfo exists $top.drw] && [winfo ismapped $top.drw]} { return 1 }
        after 20
    }
    return 0
}
proc rk_drw {key} {
    if {[catch {wviewer::window_for $key} w]} { return {} }
    return $w.drw
}
## the viewer's registry: `{path-tail type}` per loaded database, kept names
## shown as <tail>@held
proc rk_dbs {key} {
    if {[catch {xschem new_schematic switch [rk_drw $key]} e]} { return ERR:$e }
    set o {}
    foreach d [dict get [wviewer::rawinfo_parse [xschem raw info]] dbs] {
        set p [dict get $d path]
        set h [wviewer::held_parse $p]
        lappend o [list [expr {$h eq {} ? [file tail $p] : "[file tail [lindex $h 0]]@held"}] [dict get $d type]]
    }
    return [lsort $o]
}
## Which run trace `vec` of strip `gi` shows: v(b)'s first point (the run's
## amplitude) in the database that trace names, read in the viewer's context
## and the current database put back.
proc rk_run_of {key gi vec} {
    set tr {}
    foreach t [wviewer::dget [lindex [rk_gs $key] $gi] traces {}] {
        if {[wviewer::dget $t vec {}] eq $vec} { set tr $t }
    }
    if {$tr eq {}} { return NOTRACE }
    if {[catch {xschem new_schematic switch [rk_drw $key]} e]} { return ERR:$e }
    set cur [dict get [wviewer::rawinfo_parse [xschem raw info]] cur]
    if {[dict exists $tr rawfile]} {
        if {[catch {xschem raw switch [dict get $tr rawfile] [dict get $tr sim_type]} r] || $r ne {1}} {
            catch {xschem raw switch $cur}
            return NODB
        }
    }
    set v ERR
    catch {set v [format %.4g [xschem raw value v(b) 0]]}
    catch {xschem raw switch $cur}
    return $v
}
## the strip index holding vector `vec` (first), -1 for none
proc rk_gi {key vec} {
    set gi 0
    foreach G [rk_gs $key] {
        foreach t [wviewer::dget $G traces {}] { if {[wviewer::dget $t vec {}] eq $vec} { return $gi } }
        incr gi
    }
    return -1
}
## What the ENGINE fits strip gi's Y to (its largest value, 4 digits), the
## rect put back as it was: the amplitude of the data the strip really draws.
proc rk_ytop {key gi} {
    if {[catch {
        xschem new_schematic switch [rk_drw $key]
        set o1 [xschem getprop rect 2 $gi y1]
        set o2 [xschem getprop rect 2 $gi y2]
        wviewer::with_edit $key [list xschem setprop -fast rect 2 $gi fullyzoom]
        xschem new_schematic switch [rk_drw $key]
        set top [xschem getprop rect 2 $gi y2]
        wviewer::with_edit $key [list xschem setprop -fast rect 2 $gi y1 $o1]
        wviewer::with_edit $key [list xschem setprop -fast rect 2 $gi y2 $o2]
    } e]} { return ERR:$e }
    return [format %.4g $top]
}
proc rk_x {key gi} {
    if {[catch {
        xschem new_schematic switch [rk_drw $key]
        set r [list [expr {double([xschem getprop rect 2 $gi x1])}] [expr {double([xschem getprop rect 2 $gi x2])}]]
    } e]} { return ERR:$e }
    return $r
}
proc rk_node {key gi} {
    if {[catch {
        xschem new_schematic switch [rk_drw $key]
        set r [xschem getprop rect 2 $gi node]
    } e]} { return ERR:$e }
    return $r
}
## the Y window strip gi shows, and what the engine fits it to over the X it shows
proc rk_y {key gi} {
    if {[catch {
        xschem new_schematic switch [rk_drw $key]
        set r [list [format %.4g [xschem getprop rect 2 $gi y1]] [format %.4g [xschem getprop rect 2 $gi y2]]]
    } e]} { return ERR:$e }
    return $r
}
proc rk_yfit {key gi} {
    if {[catch {
        xschem new_schematic switch [rk_drw $key]
        set o1 [xschem getprop rect 2 $gi y1]
        set o2 [xschem getprop rect 2 $gi y2]
        wviewer::with_edit $key [list xschem setprop -fast rect 2 $gi fullyzoom]
        xschem new_schematic switch [rk_drw $key]
        set r [list [format %.4g [xschem getprop rect 2 $gi y1]] [format %.4g [xschem getprop rect 2 $gi y2]]]
        wviewer::with_edit $key [list xschem setprop -fast rect 2 $gi y1 $o1]
        wviewer::with_edit $key [list xschem setprop -fast rect 2 $gi y2 $o2]
    } e]} { return ERR:$e }
    return $r
}
proc rk_zoom {key gi a b} {
    catch {
        xschem new_schematic switch [rk_drw $key]
        xschem graph_axis_zoom $gi x $a $b
    }
    update
}
## the strip index holding a trace of `vec` that is left on an earlier run (the
## trace names the database it is kept on), -1 for none
proc rk_gi_held {key vec} {
    set gi 0
    foreach G [rk_gs $key] {
        foreach t [wviewer::dget $G traces {}] {
            if {[wviewer::dget $t vec {}] eq $vec && [dict exists $t rawfile]} { return $gi }
        }
        incr gi
    }
    return -1
}
## what strip gi shows of `vec`: its X window, its Y window, and the run
proc rk_shown {key gi vec} {
    return [list [rk_x $key $gi] [rk_y $key $gi] [rk_run_of $key $gi $vec]]
}

if {$GUI} {
set ::rk_bg {}
interp bgerror {} [list apply {{m o} { lappend ::rk_bg $m }}]

group RK1 {
    set ::rk_key [rk_session rk tbrk {{name A expr v(a) save 1 plot 1}} 1.0]
    set key $::rk_key
    check "RK1 fixture: the session's results are the transient written here, the destination reads Replace, a finished run plots" \
        [list [pcall ase::last_rawfile $key] [pcall ase::plot_sim_type [ase::session_state $key]] \
              [pcall ase::ui::plot_dest $key] [pcall ase::ui::plot_after_sim $key]] [list $::rk_raw tran replace 1]
    check "RK1 fixture: the viewer opens and maps" [list [pcall wviewer::open $key] [rk_ready $key]] {1 1}
    pcall wviewer::set_plot_mode single $key
    pcall wviewer::clear_all $key
    check "RK1 ~ plots the row: one auto strip, its trace marked as ASE-L's own, the strip as carrying the marks" \
        [list [pcall ase::ui::plot_outputs $key] [rk_strips $key] [wviewer::dget [lindex [rk_gs $key] 0] own -]] \
        {1 {{1 v(a)*}} 1}
    update
}

group RK2 {
    set key $::rk_key
    ## by hand: a real Direct Plot of v(b) (a strip of its own), and v(c) added
    ## to ASE-L's strip through the Add Trace door
    pcall ase::ui::dp_finish $key {v(b)}
    update
    check "RK2 fixture: a real Direct Plot lands in a strip of its own, unmarked" \
        [rk_strips $key] {{1 v(a)*} {0 v(b)}}
    check "RK2 fixture: a trace added by hand to ASE-L's strip is unmarked too" \
        [list [pcall wviewer::add_trace $key 0 v(c)] [rk_strips $key]] {{} {{1 {v(a)* v(c)}} {0 v(b)}}}
    update
    set u0 [lindex [wviewer::history_depth $key] 0]
    pcall ase::ui::plot_outputs $key
    update
    check "RK2 ~ under Replace: the hand strip stays, the hand trace in ASE-L's strip stays, and the row is there once" \
        [rk_strips $key] {{1 {v(c) v(a)*}} {0 v(b)}}
    check "RK2 ...as ONE undo step, and undo brings the replaced trace back where it was" \
        [list [expr {[lindex [wviewer::history_depth $key] 0] - $u0}] [pcall wviewer::undo $key] [rk_strips $key]] \
        {1 1 {{1 {v(a)* v(c)}} {0 v(b)}}}
    pcall ase::ui::plot_outputs $key
    update
    check "RK2 nothing was kept: `~` is not a run (every trace on the one database)" \
        [list [pcall wviewer::held_traces $key] [rk_dbs $key]] {0 {{tbrk_ase.raw tran}}}
    ## the run-end plot asked for again with the results file as it is: the
    ## data is what every trace already shows, so there is nothing to keep
    pcall ase::ui::auto_plot_idle $key
    update
    check "RK2 the plot a finished run makes, on the data the window already shows, keeps nothing either: no second copy of that data, the strips as they were" \
        [list [pcall wviewer::held_traces $key] [rk_dbs $key] [rk_strips $key]] \
        {0 {{tbrk_ase.raw tran}} {{1 {v(c) v(a)*}} {0 v(b)}}}
    check "RK2 no background error" $::rk_bg {}
}

group RK3 {
    set key $::rk_key
    set hb [rk_gi $key v(b)]
    rk_zoom $key $hb 2e-9 5e-9
    check "RK3 fixture: the hand strip zoomed to 2n..5n; every trace shows run 1 (amplitude 1)" \
        [list [lrange [rk_x $key $hb] 0 1] [rk_run_of $key 0 v(a)] [rk_run_of $key 0 v(c)] [rk_run_of $key $hb v(b)]] \
        [list [list 2e-9 5e-9] 1 1 1]
    check "RK3 fixture: the bench run again (amplitude 2, a later time)" [rk_rerun 2.0 7] 1
    set ::rk_echoes {}
    pcall ase::ui::auto_plot_idle $key
    update
    check "RK3 a finished run under Replace: the same strips, the row once, the hand traces where they were" \
        [rk_strips $key] {{1 {v(c) v(a)*}} {0 v(b)}}
    check "RK3 ...the row shows the NEW run, what was plotted by hand shows the OLD one" \
        [list [rk_run_of $key 0 v(a)] [rk_run_of $key 0 v(c)] [rk_run_of $key $hb v(b)]] {2 1 1}
    check "RK3 ...and two traces are kept on the old run's data, which is loaded beside the new" \
        [list [pcall wviewer::held_traces $key] [rk_dbs $key]] {2 {{tbrk_ase.raw tran} {tbrk_ase.raw@held tran}}}
    ## the engine fits a strip's Y over the X window it shows, 2n..5n here.
    ## The hand strip: v(b) falls from the amplitude, so its largest value is
    ## at 2n: 0.8 on run 1 (1.6 on run 2). ASE-L's strip: v(a) of run 2 is 1.0
    ## at 5n (on run 1 it would be 0.5, under the kept v(c)'s 0.625).
    check "RK3 ...by the engine's own fit too: the hand strip's largest value is run 1's, ASE-L's strip reaches run 2's" \
        [list [rk_ytop $key $hb] [rk_ytop $key 0]] {0.8 1}
    check "RK3 ...the hand strip's rect names the kept database, and its legend says which run it shows; ASE-L's trace names none" \
        [list [regexp {v\(b\)@[0-9][0-9]:[0-9][0-9];v\(b\)%\S+@held[0-9]+ tran} [rk_node $key $hb]] \
              [regexp {@held} [rk_node $key 0]] [string match {*A;v(a)*} [rk_node $key 0]] \
              [string match {*A;v(a)%*} [rk_node $key 0]]] {1 1 1 0}
    check "RK3 ...the zoom on the hand strip is kept" [lrange [rk_x $key $hb] 0 1] [list 2e-9 5e-9]
    check "RK3 ...and the saved state names no kept database: the hand traces are written as plain ones" \
        [list [string match *@held* [pcall wviewer::snapshot $key {}]] \
              [lmap t [dict get [lindex [dict get [pcall wviewer::snapshot $key {}] graphs] $hb] traces] {dict exists $t rawfile}]] \
        {0 0}
    check "RK3 no sentence of an error, no background error" \
        [list [lsearch -all -inline -glob $::rk_echoes {*cannot*}] $::rk_bg] {{} {}}
}

group RK4 {
    set key $::rk_key
    ## a trace plotted by hand AFTER run 2 shows run 2
    pcall wviewer::set_plot_mode multi $key
    pcall ase::ui::dp_finish $key {v(c)}
    update
    pcall wviewer::set_plot_mode single $key
    set gc -1
    set gi 0
    foreach G [rk_gs $key] {
        if {[lmap t [wviewer::dget $G traces {}] {wviewer::dget $t vec {}}] eq {v(c)}} { set gc $gi }
        incr gi
    }
    set hb [rk_gi $key v(b)]
    check "RK4 fixture: a Direct Plot after run 2 gives v(c) a strip of its own, showing run 2" \
        [list [expr {$gc >= 0}] [pcall apply {{key gc} {
            set tr [lindex [wviewer::dget [lindex [rk_gs $key] $gc] traces {}] 0]
            return [dict exists $tr rawfile]
        }} $key $gc]] {1 0}
    check "RK4 fixture: the bench run a third time (amplitude 3)" [rk_rerun 3.0 14] 1
    pcall ase::ui::auto_plot_idle $key
    update
    set hb [rk_gi $key v(b)]
    check "RK4 a second finished run: the row shows run 3, the trace kept at run 1 still shows run 1" \
        [list [rk_run_of $key [rk_gi $key v(a)] v(a)] [rk_run_of $key $hb v(b)]] {3 1}
    check "RK4 ...and the trace plotted by hand between the runs shows run 2" \
        [pcall apply {{key gc} {
            set tr [lindex [wviewer::dget [lindex [rk_gs $key] $gc] traces {}] 0]
            if {![dict exists $tr rawfile]} { return PLAIN }
            xschem new_schematic switch [rk_drw $key]
            set cur [dict get [wviewer::rawinfo_parse [xschem raw info]] cur]
            xschem raw switch [dict get $tr rawfile] [dict get $tr sim_type]
            set v [format %.4g [xschem raw value v(b) 0]]
            xschem raw switch $cur
            return $v
        }} $key $gc] 2
    check "RK4 ...three databases are loaded: the result and the two runs kept" \
        [rk_dbs $key] {{tbrk_ase.raw tran} {tbrk_ase.raw@held tran} {tbrk_ase.raw@held tran}}
    set ::rk_gc $gc
}

group RK5 {
    set key $::rk_key
    set ::rk_echoes {}
    pcall ase::ui::plot_outputs $key
    update
    set hb [rk_gi $key v(b)]
    set ga [rk_gi $key v(a)]
    ## the hand strip still shows 2n..5n, where run 3's v(b) is 2.4 at most
    check "RK5 ~: every trace shows the result (run 3), ASE-L's and the ones plotted by hand" \
        [list [rk_run_of $key $ga v(a)] [rk_run_of $key $ga v(c)] [rk_run_of $key $hb v(b)] [rk_ytop $key $hb]] {3 3 3 2.4}
    check "RK5 ...no trace is kept any more, and the kept data is gone from memory" \
        [list [pcall wviewer::held_traces $key] [rk_dbs $key]] {0 {{tbrk_ase.raw tran}}}
    check "RK5 ...the strips are the ones that were there, the row once" \
        [lsort [rk_strips $key]] [lsort {{1 {v(c) v(a)*}} {0 v(b)} {0 v(c)}}]
    check "RK5 ...and the hand strip's legend is plain again" \
        [regexp {@} [rk_node $key $hb]] 0
    check "RK5 no background error" $::rk_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group RK6 {
    set key [rk_session rk6 tbrk6 {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    ## an expression by hand: v(a) + v(b) is the run's amplitude at every point
    pcall wviewer::add_graph $key
    set err [pcall wviewer::add_trace $key 1 {v(a) v(b) +} hsum]
    update
    check "RK6 fixture: a hand expression in a strip of its own, its vector computed on run 1" \
        [list $err [rk_strips $key] [pcall apply {{key} { xschem new_schematic switch [rk_drw $key] ; format %.4g [xschem raw value hsum 5] }} $key]] \
        {{} {{1 v(a)*} {0 hsum}} 1}
    rk_rerun 2.0 7
    set ::rk_echoes {}
    pcall ase::ui::auto_plot_idle $key
    update
    check "RK6 a finished run: the expression is kept with the run it was computed on (its vector still reads run 1 there, and the new data holds none of that name)" \
        [pcall apply {{key} {
            set tr [lindex [wviewer::dget [lindex [rk_gs $key] 1] traces {}] 0]
            xschem new_schematic switch [rk_drw $key]
            set cur [dict get [wviewer::rawinfo_parse [xschem raw info]] cur]
            set here [xschem raw index hsum]
            if {![dict exists $tr rawfile]} { return [list PLAIN $here] }
            xschem raw switch [dict get $tr rawfile] [dict get $tr sim_type]
            set v [format %.4g [xschem raw value hsum 5]]
            xschem raw switch $cur
            return [list $v [expr {$here < 0}]]
        }} $key] {1 1}
    check "RK6 ...and nothing is said about a trace that could not be evaluated" \
        [lsearch -all -inline -glob $::rk_echoes {*empty*}] {}
    pcall ase::ui::plot_outputs $key
    update
    check "RK6 ~: the expression is evaluated on the result (run 2) and its trace is plain again" \
        [pcall apply {{key} {
            set tr [lindex [wviewer::dget [lindex [rk_gs $key] [rk_gi $key hsum]] traces {}] 0]
            xschem new_schematic switch [rk_drw $key]
            return [list [dict exists $tr rawfile] [format %.4g [xschem raw value hsum 5]]]
        }} $key] {0 2}
    check "RK6 no background error" $::rk_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group RK7 {
    set key [rk_session rk7 tbrk7 {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    rk_rerun 2.0 7
    pcall ase::ui::auto_plot_idle $key
    update
    check "RK7 fixture: after a finished run the hand trace is kept on run 1" \
        [list [pcall wviewer::held_traces $key] [rk_run_of $key [rk_gi $key v(b)] v(b)]] {1 1}
    ## an edit that takes an undo point while the trace is kept
    pcall wviewer::add_graph $key
    update
    pcall ase::ui::plot_outputs $key
    update
    check "RK7 fixture: ~ put it back on the result and dropped the kept data" \
        [list [pcall wviewer::held_traces $key] [rk_dbs $key]] {0 {{tbrk7_ase.raw tran}}}
    ## undo twice: past the Replace of `~`, back to the model before add_graph,
    ## which held the trace pinned to data that is gone now
    pcall wviewer::undo $key
    pcall wviewer::undo $key
    update
    check "RK7 undo back to a model that held the kept trace: it comes back as a plain trace on the result, never pinned to data that is gone" \
        [list [pcall wviewer::held_traces $key] [expr {[rk_gi $key v(b)] >= 0}] [rk_run_of $key [rk_gi $key v(b)] v(b)]] {0 1 2}
    check "RK7 no background error" $::rk_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group RK8 {
    set key [rk_session rk8 tbrk8 {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    pcall ase::ui::set_plot_after_sim $key 0
    set lay0 [wviewer::layout_for $key]
    set rec0 [pcall wviewer::attach_record $key]
    rk_rerun 2.0 7
    pcall ase::ui::auto_plot_idle $key
    update
    check "RK8 the option off: a finished run changes nothing in the viewer (the layout, the record of what it read, the data every trace shows)" \
        [list [expr {[wviewer::layout_for $key] eq $lay0}] [expr {[pcall wviewer::attach_record $key] eq $rec0}] \
              [rk_run_of $key [rk_gi $key v(a)] v(a)] [rk_run_of $key [rk_gi $key v(b)] v(b)] [rk_dbs $key]] \
        {1 1 1 1 {{tbrk8_ase.raw tran}}}
    pcall ase::ui::plot_outputs $key
    update
    check "RK8 ~ then brings every trace to the new run" \
        [list [rk_run_of $key [rk_gi $key v(a)] v(a)] [rk_run_of $key [rk_gi $key v(b)] v(b)] [pcall wviewer::held_traces $key]] {2 2 0}
    pcall ase::ui::set_plot_after_sim $key 1
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group RK9 {
    set saved [expr {[info exists ::ase_plot_after_sim] ? [list $::ase_plot_after_sim] : {}}]
    set ::ase_plot_after_sim {}
    set key [rk_session rk9 tbrk9 {{name A expr v(a) save 1 plot 1}} 1.0]
    set top [pcall ase::ui::open $key rk tbrk9 rk9]
    update
    set m $top.mb.results
    set lab [pcall ase::ui::lbl_plot_after_sim_menu]
    check "RK9 fixture: the session's window is up" [winfo exists $m] 1
    set labels {}
    for {set i 0} {$i <= [$m index end]} {incr i} {
        lappend labels [expr {[$m type $i] eq {separator} ? {--} : [$m entrycget $i -label]}]
    }
    check "RK9 Results holds the entry, a checkbutton below Direct Plot, and the menu is results_menu_labels" \
        [list $lab [expr {$labels eq [ase::ui::results_menu_labels]}] \
              [lindex $labels [expr {[lsearch -exact $labels {Direct Plot}] + 1}]] [pcall $m type $lab]] \
        [list {Auto Plot Outputs After Simulation} 1 $lab checkbutton]
    check "RK9 the tick starts at what the session says: on" \
        [list [set [$m entrycget $lab -variable]] [pcall ase::ui::plot_after_sim $key]] {1 1}
    set ::rk_echoes {}
    $m invoke $lab
    update
    check "RK9 a real click on the entry turns it off: the session says off, the tick is off, one sentence names the rc line" \
        [list [pcall ase::ui::plot_after_sim $key] [set [$m entrycget $lab -variable]] \
              [llength [lsearch -all -glob $::rk_echoes {ase: auto plot after simulation = off (*set ase_plot_after_sim 0)}]]] {0 0 1}
    set sf [file join $::scratch rk9 saved.state]
    pcall ase::state_save $sf [ase::session_state $key]
    set fh [open $sf] ; set txt [read $fh] ; close $fh
    check "RK9 ...and the saved state holds the one line, and reads back off" \
        [list [lsearch -all -inline [split $txt \n] {plot_after_sim*}] [pcall ase::plot_after_sim_of [ase::state_load $sf]]] \
        {{{plot_after_sim 0}} 0}
    set ::rk_echoes {}
    pcall ase::ui::set_plot_after_sim $key 1
    update
    check "RK9 a script's change moves the tick and prints nothing" \
        [list [set [$m entrycget $lab -variable]] [lsearch -all -inline -glob $::rk_echoes {*auto plot after simulation*}]] {1 {}}
    ## the state changed under the window (what Load State and Revert do):
    ## the status refresh moves the tick with it, both ways
    set st9 [ase::session_state $key]
    dict set st9 plot_after_sim 0
    ase::session_update $key $st9
    pcall ase::ui::refresh_status $key
    set t0 [set [$m entrycget $lab -variable]]
    dict unset st9 plot_after_sim
    ase::session_update $key $st9
    pcall ase::ui::refresh_status $key
    check "RK9 a state changed under the window (Load State, Revert) moves the tick at the status refresh, off and back on" \
        [list $t0 [set [$m entrycget $lab -variable]]] {0 1}
    $m invoke $lab
    $m invoke $lab
    update
    check "RK9 two more clicks: off and on again, a sentence each, and the state is back without the key" \
        [list [pcall ase::ui::plot_after_sim $key] [llength [lsearch -all -glob $::rk_echoes {ase: auto plot after simulation = *}]] \
              [dict exists [ase::session_state $key] plot_after_sim]] {1 2 0}
    catch {ase::ui::close $key}
    catch {ase::session_close $key}
    if {[llength $saved]} { set ::ase_plot_after_sim [lindex $saved 0] } else { set ::ase_plot_after_sim {} }
}

group RK10 {
    set key [rk_session rk10 tbrk10 {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    set amp 1.0
    set dt 0
    set got {}
    foreach d {append newsubwin newtab} {
        pcall ase::ui::set_plot_dest $key $d
        set amp [expr {$amp + 1.0}]
        incr dt 7
        rk_rerun $amp $dt
        pcall ase::ui::auto_plot_idle $key
        update
        lappend got [list $d [pcall wviewer::held_traces $key] [llength [rk_dbs $key]]]
    }
    check "RK10 a finished run under Append, New SubWin and New Win keeps nothing: every trace follows the run, as before" \
        $got {{append 0 1} {newsubwin 0 1} {newtab 0 1}}
    pcall ase::ui::set_plot_dest $key replace
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group RK11 {
    set key [rk_session rk11 tbrk11 {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode single $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    rk_outs $key {{name A expr v(a) save 1 plot 0}}
    set lay0 [wviewer::layout_for $key]
    rk_rerun 2.0 7
    pcall ase::ui::auto_plot_idle $key
    update
    check "RK11 nothing ticked, a finished run: ASE-L's trace leaves, the hand strip stays, and nothing is read (the hand trace shows what it showed)" \
        [list [rk_strips $key] [rk_run_of $key [rk_gi $key v(b)] v(b)] [rk_dbs $key]] \
        {{{1 {}} {0 v(b)}} 1 {{tbrk11_ase.raw tran}}}
    pcall ase::ui::plot_outputs $key
    update
    check "RK11 nothing ticked, ~: the hand strip stays and is brought to the result" \
        [list [rk_strips $key] [rk_run_of $key [rk_gi $key v(b)] v(b)] [rk_ytop $key [rk_gi $key v(b)]]] \
        {{{1 {}} {0 v(b)}} 2 2}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group RK12 {
    set key [rk_session rk12 tbrk12 {{name A expr v(a) save 1 plot 1} {name C expr v(c) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    ## a hand strip moved between ASE-L's two
    pcall ase::ui::dp_finish $key {v(b)}
    update
    pcall wviewer::move_strip [rk_gi $key v(b)] 1 $key
    update
    check "RK12 fixture: multi-plot, a strip per row, the hand strip between them" \
        [rk_strips $key] {{1 v(c)*} {0 v(b)} {1 v(a)*}}
    rk_rerun 2.0 7
    pcall ase::ui::auto_plot_idle $key
    update
    check "RK12 a finished run in multi-plot: each row back in its strip, the hand strip in its place between them, showing the old run" \
        [list [rk_strips $key] [rk_run_of $key 1 v(b)] [rk_run_of $key 0 v(c)] [rk_run_of $key 2 v(a)]] \
        {{{1 v(c)*} {0 v(b)} {1 v(a)*}} 1 2 2}
    rk_outs $key {{name A expr v(a) save 1 plot 1} {name C expr v(c) save 1 plot 0}}
    pcall ase::ui::plot_outputs $key
    update
    ## one row needs one auto strip: the upper one is kept (auto_plot_strips'
    ## order since R-OUT14), the lower one is empty and goes
    check "RK12 a row unticked, ~: one of ASE-L's strips goes, the hand strip and the other row stay, every trace on the result" \
        [list [rk_strips $key] [rk_run_of $key [rk_gi $key v(b)] v(b)] [pcall wviewer::held_traces $key]] \
        {{{1 v(a)*} {0 v(b)}} 2 0}
    check "RK12 no background error" $::rk_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group RK13 {
    set key [rk_session rk13 tbrk13 {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode single $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    set hb [rk_gi $key v(b)]
    rk_zoom $key $hb 2e-9 5e-9
    check "RK13 fixture: a hand strip zoomed in X only shows 2n..5n in the Y window of the whole sweep (0 to 1), not what the engine fits there (0.5 to 0.8)" \
        [list [rk_x $key $hb] [rk_y $key $hb] [rk_yfit $key $hb]] [list [list 2e-9 5e-9] {0 1} {0.5 0.8}]
    rk_rerun 3.0 7
    pcall ase::ui::auto_plot_idle $key
    update
    set hb [rk_gi $key v(b)]
    check "RK13 kept through a finished run it shows what it showed: run 1, X and Y exactly (Y was fitted again over the zoomed X: 0.5 to 0.8)" \
        [list [rk_x $key $hb] [rk_y $key $hb] [rk_run_of $key $hb v(b)]] [list [list 2e-9 5e-9] {0 1} 1]
    pcall ase::ui::plot_outputs $key
    update
    set hb [rk_gi $key v(b)]
    check "RK13 ~ brings it to the result: the X window stays, and its Y window is the engine's fit of the new data there (1.5 to 2.4), not the earlier run's" \
        [list [rk_x $key $hb] [rk_y $key $hb] [expr {[rk_y $key $hb] eq [rk_yfit $key $hb]}] [rk_run_of $key $hb v(b)]] \
        [list [list 2e-9 5e-9] {1.5 2.4} 1 3]
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group RK14 {
    set key [rk_session rk14 tbrk14 {{name A expr v(a) save 1 plot 1} {name C expr v(c) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode single $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    pcall wviewer::add_graph $key
    set eh [pcall wviewer::add_trace $key [expr {[llength [rk_gs $key]] - 1}] {v(a) v(c) +} hs]
    update
    check "RK14 fixture: ASE-L's two rows in one strip, a hand strip, and a hand expression of v(a) and v(c)" \
        [list $eh [rk_strips $key]] {{} {{1 {v(a)* v(c)*}} {0 v(b)} {0 hs}}}
    ## run 2 no longer holds v(c)
    file stat $::rk_raw a0
    rk_tran_noc $::rk_raw 10e-9 2.0
    rk_later $a0(mtime) 7
    set ::rk_echoes {}
    pcall ase::ui::auto_plot_idle $key
    update
    check "RK14 a finished run that lacks a row's net: the row is refused with its sentence, as with nothing kept, and no trace of ASE-L's is drawn from the kept run" \
        [list [llength [lsearch -all -glob $::rk_echoes {ase: cannot auto-plot 'C' (v(c)):*}]] [rk_strips $key] \
              [lmap G [rk_gs $key] {lmap t [wviewer::dget $G traces {}] {expr {[wviewer::dget $t byase 0] eq {1} && [dict exists $t rawfile]}}}]] \
        {1 {{1 v(a)*} {0 v(b)} {0 hs}} {0 0 0}}
    check "RK14 ...the hand traces are kept on run 1, the expression with its vector" \
        [list [pcall wviewer::held_traces $key] [rk_run_of $key [rk_gi $key v(b)] v(b)]] {2 1}
    set ::rk_echoes {}
    rename ::wviewer::echo ::wviewer::rk_wecho
    proc ::wviewer::echo {msg {tag {}}} { lappend ::rk_echoes $msg ; return [::wviewer::rk_wecho $msg $tag] }
    pcall ase::ui::plot_outputs $key
    update
    check "RK14 ~ on that result: the expression cannot be evaluated (v(c) is gone) and one sentence says so; it is a plain trace again" \
        [list [llength [lsearch -all -glob $::rk_echoes {wviewer: trace 'hs' is empty: v(c) is not in the results*}]] \
              [pcall wviewer::held_traces $key]] {1 0}
    ## run 3 holds v(c) again: the empty expression must follow the load
    rk_rerun 3.0 14
    pcall ase::ui::auto_plot_idle $key
    update
    check "RK14 the run that brings the net back draws the expression from it (it had nothing to show, so it was not kept): hs reads run 3's v(a)+v(c), and v(b), which had data, is kept on run 2" \
        [list [pcall apply {{key} {
                  set tr [lindex [wviewer::dget [lindex [rk_gs $key] [rk_gi $key hs]] traces {}] 0]
                  xschem new_schematic switch [rk_drw $key]
                  return [list [dict exists $tr rawfile] [format %.4g [xschem raw value hs 40]]]
              }} $key] [rk_run_of $key [rk_gi $key v(b)] v(b)] [pcall wviewer::held_traces $key]] \
        {{0 5.25} 2 1}
    rename ::wviewer::echo {}
    rename ::wviewer::rk_wecho ::wviewer::echo
    check "RK14 no background error" $::rk_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group RK15 {
    set key [rk_session rk15 tbrk15 {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    rk_rerun 2.0 7
    pcall ase::ui::auto_plot_idle $key
    update
    check "RK15 fixture: a hand trace kept on the first transient run" \
        [list [pcall wviewer::held_traces $key] [rk_dbs $key]] {1 {{tbrk15_ase.raw tran} {tbrk15_ase.raw@held tran}}}
    ## the session now runs an AC analysis
    set st [ase::session_state $key]
    dict set st analyses {{type op enabled 1} {type dc enabled 0} {type ac enabled 1 start 1 stop 1e6 points 10} {type tran enabled 0 stop 10n step 100p}}
    ase::session_update $key $st
    file stat $::rk_raw a0
    rk_ac $::rk_raw
    rk_later $a0(mtime) 14
    pcall ase::ui::auto_plot_idle $key
    update
    check "RK15 a finished run of another analysis: nothing is kept, the trace kept before follows the load, and one database is loaded (no transient beside the AC run on one X window)" \
        [list [pcall ase::plot_sim_type [ase::session_state $key]] [pcall wviewer::held_traces $key] [rk_dbs $key]] \
        {ac 0 {{tbrk15_ase.raw ac}}}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group RK16 {
    set key [rk_session rk16 tbrk16 {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode single $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    ## a hand trace that NAMES the result's database (as one picked under that
    ## database's header in the Signal Browser while another file was current)
    set gs [rk_gs $key]
    set hb [rk_gi $key v(b)]
    set G [lindex $gs $hb]
    dict lappend G traces [dict create expr v(c) name {} vec v(c) color 6 rawfile $::rk_raw sim_type tran]
    wviewer::set_graphs $key [lreplace $gs $hb $hb $G]
    wviewer::regenerate $key
    update
    rk_rerun 2.0 7
    pcall ase::ui::auto_plot_idle $key
    update
    set hb [rk_gi $key v(b)]
    check "RK16 a plain hand trace and one that names the result's own database, through a finished run: both show the earlier run (neither is blank), on ONE kept database" \
        [list [rk_run_of $key $hb v(b)] [rk_run_of $key $hb v(c)] [pcall wviewer::held_traces $key] [rk_dbs $key] \
              [rk_run_of $key [rk_gi $key v(a)] v(a)]] \
        {1 1 2 {{tbrk16_ase.raw tran} {tbrk16_ase.raw@held tran}} 2}
    pcall ase::ui::plot_outputs $key
    update
    check "RK16 ~: both show the result" \
        [list [rk_run_of $key [rk_gi $key v(b)] v(b)] [rk_run_of $key [rk_gi $key v(c)] v(c)] [pcall wviewer::held_traces $key]] {2 2 0}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group RK17 {
    set key [rk_session rk17 tbrk17 {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode single $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    set lay0 [rk_strips $key]
    ## the "run" leaves a file that holds no transient at all
    file stat $::rk_raw a0
    rk_ac $::rk_raw
    rk_later $a0(mtime) 7
    pcall ase::ui::auto_plot_idle $key
    update
    check "RK17 a finished run whose file cannot be read as the analysis shown: the viewer is as it was: the same traces, every one on the data it showed, that data under its own name, nothing kept" \
        [list [expr {[rk_strips $key] eq $lay0}] [rk_run_of $key [rk_gi $key v(a)] v(a)] [rk_run_of $key [rk_gi $key v(b)] v(b)] \
              [pcall wviewer::held_traces $key] [rk_dbs $key]] \
        {1 1 1 0 {{tbrk17_ase.raw tran}}}
    check "RK17 ...and a state saved now names no kept database, in its traces or as its result" \
        [string match *@held* [pcall wviewer::snapshot $key {}]] 0
    ## the next good run plots and keeps as usual
    rk_rerun 2.0 14
    pcall ase::ui::auto_plot_idle $key
    update
    check "RK17 the next good run: the row shows it, the hand trace is kept on run 1" \
        [list [rk_run_of $key [rk_gi $key v(a)] v(a)] [rk_run_of $key [rk_gi $key v(b)] v(b)] [pcall wviewer::held_traces $key]] {2 1 1}
    ## the kept database made the viewer's current one (a load that read
    ## nothing used to leave it so): the result a saved state names is the
    ## file that data was read from, never the kept name
    set sel [pcall apply {{key} {
        xschem new_schematic switch [rk_drw $key]
        set info [wviewer::rawinfo_parse [xschem raw info]]
        set cur [dict get $info cur]
        foreach d [dict get $info dbs] {
            if {[wviewer::held_parse [dict get $d path]] ne {}} { xschem raw switch [dict get $d idx] }
        }
        set now [xschem raw rawfile]
        set r [list [expr {[wviewer::held_parse $now] ne {}}] [lindex [wviewer::selected_rawfile $key] 0]]
        xschem new_schematic switch [rk_drw $key]
        xschem raw switch $cur
        return $r
    }} $key]
    check "RK17 with the kept database current, the result a saved state names is the file it was read from, not the kept name" \
        $sel [list 1 $::rk_raw]
    check "RK17 no background error" $::rk_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group RK18 {
    set key [rk_session rk18 tbrk18 {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode single $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    ## the file as it is while a run writes it: a header and no point, read
    ## into the viewer (a Direct Plot made at that moment does this)
    file stat $::rk_raw a0
    rk_tran_empty $::rk_raw
    rk_later $a0(mtime) 7
    pcall wviewer::attach_raw $key $::rk_raw tran
    update
    set np [pcall apply {{key} { xschem new_schematic switch [rk_drw $key] ; xschem raw points }} $key]
    rk_rerun 2.0 14
    pcall ase::ui::auto_plot_idle $key
    update
    check "RK18 a results file read while it held no point is not kept at the end of the run: the hand trace follows the run, with one database loaded" \
        [list $np [pcall wviewer::held_traces $key] [rk_run_of $key [rk_gi $key v(b)] v(b)] [rk_dbs $key]] \
        {0 0 2 {{tbrk18_ase.raw tran}}}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group RK19 {
    set key [rk_session rk19 tbrk19 {{name A expr v(a) save 1 plot 1}} 1.0]
    ## the first run's file was written at 01:02:03 today
    set t0 [clock scan 01:02:03]
    file mtime $::rk_raw $t0
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode single $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    rk_tran $::rk_raw 10e-9 2.0
    file mtime $::rk_raw [expr {$t0 + 3600}]
    pcall ase::ui::auto_plot_idle $key
    update
    check "RK19 the time in a kept trace's legend (hours and minutes: one kept run is on screen), and in its database's label (with its seconds), is the time its data was written (01:02:03), not the time of the run that followed" \
        [list [regexp {v\(b\)@01:02;} [rk_node $key [rk_gi $key v(b)]]] \
              [pcall apply {{key} {
                  set tr [lindex [wviewer::dget [lindex [rk_gs $key] [rk_gi $key v(b)]] traces {}] 0]
                  return [wviewer::db_label [dict get $tr rawfile] tran]
              }} $key]] \
        {1 {tbrk19_ase.raw of 01:02:03 (tran)}}
    ## data of which the window knows nothing carries no time. Since issue 1780
    ## every door that reads a file into the viewer notes the file's state (the
    ## Location bar and Results > Select too), and a kept trace's time is read
    ## from that note; a database the engine loaded by a door that takes none
    ## has neither a note nor a time, which is what is made here.
    pcall ase::ui::plot_outputs $key
    pcall wviewer::attach_forget $key
    catch {unset ::wviewer::dbstamps($key)}
    rk_tran $::rk_raw 10e-9 3.0
    file mtime $::rk_raw [expr {$t0 + 7200}]
    pcall ase::ui::auto_plot_idle $key
    update
    check "RK19 when the window does not know when its data was written (a database loaded by a door that notes nothing), the legend says `@earlier` and the label `earlier run`, never a time" \
        [list [pcall wviewer::held_traces $key] [regexp {v\(b\)@earlier;} [rk_node $key [rk_gi $key v(b)]]] \
              [pcall apply {{key} {
                  set tr [lindex [wviewer::dget [lindex [rk_gs $key] [rk_gi $key v(b)]] traces {}] 0]
                  return [wviewer::db_label [dict get $tr rawfile] tran]
              }} $key]] \
        {1 1 {tbrk19_ase.raw, earlier run (tran)}}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

# =============================================================================
# RK20 to RK22 -- A STRIP WHOSE WAVEFORMS ALL STAY KEEPS ITS X AND Y (the user's
# ruling on issue 1780, Open 7). The zoom is the engine's own, on the strips (X
# only, by `xschem graph_axis_zoom`): Y is the window of the whole sweep, which
# nobody moved, and which a strip judged as new data has fitted again over the
# zoomed X. Each row gives the engine's fit beside the window it expects, so
# "kept" and "fitted again" are two different pairs of numbers.
# =============================================================================
group RK20 {
    set key [rk_session rk20 tbrk20 {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b) v(c)}
    update
    rk_zoom $key [rk_gi $key v(b)] 2e-9 5e-9
    set hb [rk_gi $key v(b)]
    set hc [rk_gi $key v(c)]
    check "RK20 fixture: multi-plot, two hand strips of different ranges beside ASE-L's row, every strip at 2n..5n by one zoom in X; each hand strip shows the Y window of its whole sweep (0.5 to 0.75, 0 to 1), not the engine's fit over 2n..5n (0.55 to 0.63, 0.5 to 0.8)" \
        [list [rk_strips $key] [rk_x $key $hc] [rk_y $key $hc] [rk_yfit $key $hc] [rk_x $key $hb] [rk_y $key $hb] [rk_yfit $key $hb]] \
        [list {{0 v(c)} {0 v(b)} {1 v(a)*}} [list 2e-9 5e-9] {0.5 0.75} {0.55 0.63} [list 2e-9 5e-9] {0 1} {0.5 0.8}]
    set amp 2.0
    foreach rowy {{0.6 1.5} {0.8 2}} {
        set amp [expr {$amp + 1.0}]
        set run [format %.4g $amp]
        rk_rerun $amp 7
        pcall ase::ui::auto_plot_idle $key
        update
        set ha [rk_gi $key v(a)]
        check "RK20 a finished run (amplitude $run): both hand strips show what they showed, run 1, X and Y exactly, each in its own Y window (each was fitted again over the zoomed X)" \
            [list [rk_shown $key [rk_gi $key v(c)] v(c)] [rk_shown $key [rk_gi $key v(b)] v(b)]] \
            [list [list [list 2e-9 5e-9] {0.5 0.75} 1] [list [list 2e-9 5e-9] {0 1} 1]]
        check "RK20 ...and ASE-L's row, which follows the run, keeps the X window and is fitted to run $run there ($rowy)" \
            [list [rk_shown $key $ha v(a)] [rk_yfit $key $ha]] [list [list [list 2e-9 5e-9] $rowy $run] $rowy]
    }
    pcall ase::ui::plot_outputs $key
    update
    set hb [rk_gi $key v(b)]
    set hc [rk_gi $key v(c)]
    check "RK20 ~ brings both hand strips to the result (run 4): the X window stays and each Y window is the engine's fit of the new data there (2.2 to 2.5, 2 to 3.2); nothing is kept" \
        [list [rk_shown $key $hc v(c)] [rk_yfit $key $hc] [rk_shown $key $hb v(b)] [rk_yfit $key $hb] [pcall wviewer::held_traces $key]] \
        [list [list [list 2e-9 5e-9] {2.2 2.5} 4] {2.2 2.5} [list [list 2e-9 5e-9] {2 3.2} 4] {2 3.2} 0]
    check "RK20 no background error" $::rk_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group RK21 {
    set key [rk_session rk21 tbrk21 {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    rk_rerun 2.0 7
    pcall ase::ui::dp_finish $key {v(b)}
    update
    set hk [rk_gi_held $key v(a)]
    rk_zoom $key $hk 2e-9 5e-9
    check "RK21 fixture: a Direct Plot after run 2 left ASE-L's row on run 1; zoomed in X only, its strip shows 2n..5n in the Y window of the whole sweep (0 to 1), not the engine's fit there (0.2 to 0.5)" \
        [list [rk_strips $key] [rk_shown $key $hk v(a)] [rk_yfit $key $hk]] \
        [list {{0 v(b)} {1 v(a)*}} [list [list 2e-9 5e-9] {0 1} 1] {0.2 0.5}]
    ## under each destination a finished run leaves that strip as it is. Before
    ## each run the X window is moved again, so the engine's fit of the kept
    ## strip is another pair of numbers at every leg, and never its Y window
    pcall ase::ui::set_plot_dest $key append
    rk_rerun 3.0 7
    pcall ase::ui::auto_plot_idle $key
    update
    set hk [rk_gi_held $key v(a)]
    set hb [rk_gi $key v(b)]
    check "RK21 a finished run under Append: the strip left on run 1 shows what it showed, X and Y exactly; the hand strip, which follows the run, keeps the X window and is fitted to run 3 there (1.5 to 2.4)" \
        [list [rk_shown $key $hk v(a)] [rk_shown $key $hb v(b)] [rk_yfit $key $hb]] \
        [list [list [list 2e-9 5e-9] {0 1} 1] [list [list 2e-9 5e-9] {1.5 2.4} 3] {1.5 2.4}]
    rk_zoom $key $hk 4e-9 7e-9
    set fx [list [rk_shown $key $hk v(a)] [rk_yfit $key $hk]]
    pcall ase::ui::set_plot_dest $key newsubwin
    rk_rerun 4.0 7
    pcall ase::ui::auto_plot_idle $key
    update
    set hk [rk_gi_held $key v(a)]
    set hb [rk_gi $key v(b)]
    check "RK21 the X window moved to 4n..7n (the engine's fit of the kept strip there is 0.4 to 0.68), then a finished run under New SubWin: the strip left on run 1 shows what it showed, X and Y exactly; the hand strip is fitted to run 4 there (1.2 to 2.4)" \
        [list $fx [rk_shown $key $hk v(a)] [rk_shown $key $hb v(b)] [rk_yfit $key $hb]] \
        [list [list [list [list 4e-9 7e-9] {0 1} 1] {0.4 0.68}] [list [list 4e-9 7e-9] {0 1} 1] [list [list 4e-9 7e-9] {1.2 2.4} 4] {1.2 2.4}]
    rk_zoom $key $hk 1e-9 4e-9
    set fx [list [rk_shown $key $hk v(a)] [rk_yfit $key $hk]]
    pcall ase::ui::set_plot_dest $key newtab
    rk_rerun 5.0 7
    pcall ase::ui::auto_plot_idle $key
    update
    set ids [lmap r [wviewer::tab_records $key] {dict get $r id}]
    set ontab [list [llength $ids] [rk_strips $key]]
    pcall wviewer::select_tab [lindex $ids 0] $key
    update
    set hk [rk_gi_held $key v(a)]
    check "RK21 the X window moved to 1n..4n (fit 0.1 to 0.4), then a finished run under New Win: the run's row is alone in a new tab, and back on the first tab the strip left on run 1 shows what it showed, X and Y exactly" \
        [list $fx $ontab [rk_shown $key $hk v(a)]] \
        [list [list [list [list 1e-9 4e-9] {0 1} 1] {0.1 0.4}] {2 {{1 v(a)*}}} [list [list 1e-9 4e-9] {0 1} 1]]
    check "RK21 no background error" $::rk_bg {}
    pcall ase::ui::set_plot_dest $key replace
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group RK22 {
    set key [rk_session rk22 tbrk22 {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode single $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    rk_rerun 2.0 7
    pcall ase::ui::dp_finish $key {v(c)}
    update
    set hm [rk_gi $key v(c)]
    rk_zoom $key $hm 2e-9 5e-9
    set hk [rk_gi_held $key v(a)]
    check "RK22 fixture: one hand strip holds v(b), left on run 1 by the Direct Plot after run 2, and v(c), which shows run 2; ASE-L's row is left on run 1 in its own strip. Zoomed in X only, the mixed strip shows 0 to 1.5 (the engine's fit there is 0.5 to 1.3) and the row's strip 0 to 1" \
        [list [rk_strips $key] [rk_run_of $key $hm v(b)] [rk_run_of $key $hm v(c)] [rk_x $key $hm] [rk_y $key $hm] [rk_yfit $key $hm] [rk_shown $key $hk v(a)]] \
        [list {{1 v(a)*} {0 {v(b) v(c)}}} 1 2 [list 2e-9 5e-9] {0 1.5} {0.5 1.3} [list [list 2e-9 5e-9] {0 1} 1]]
    ## New SubWin, so that no row of the run lands in the mixed strip: what
    ## changes there is v(c) alone, which follows the run
    pcall ase::ui::set_plot_dest $key newsubwin
    rk_rerun 3.0 7
    pcall ase::ui::auto_plot_idle $key
    update
    set hm [rk_gi $key v(c)]
    set hk [rk_gi_held $key v(a)]
    check "RK22 a finished run under New SubWin: the strip with ONE waveform that follows the run is fitted to what it now draws (v(b) of run 1 and v(c) of run 3, which lies above 1.5 over 2n..5n), not left at 0 to 1.5; the strip whose every waveform stays keeps X and Y" \
        [list [rk_run_of $key $hm v(b)] [rk_run_of $key $hm v(c)] [rk_x $key $hm] [rk_y $key $hm] [rk_yfit $key $hm] [rk_shown $key $hk v(a)]] \
        [list 1 3 [list 2e-9 5e-9] {0.5 1.9} {0.5 1.9} [list [list 2e-9 5e-9] {0 1} 1]]
    check "RK22 no background error" $::rk_bg {}
    pcall ase::ui::set_plot_dest $key replace
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

# =============================================================================
# RK23 to RK28 -- THE REVIEW OF THE RULINGS OF 2026-11-27 (issue 1780): what a
# strip keeps at a load when nobody zoomed its X, the Command window's line for
# data outside the window shown at a finished run's plot, the strip a run adds
# beside kept ones, a reload that reads nothing, and a read of another analysis.
# Every run is written with its sweep and its amplitude, so the X window says
# which sweep a strip was fitted to and v(b)'s first point which run it shows.
# =============================================================================
## the results file written again as a run of `tend` seconds, amplitude `amp`,
## its time moved `dt` seconds on
proc rk_rerun_t {amp dt tend} {
    file stat $::rk_raw a0
    rk_tran $::rk_raw $tend $amp
    file mtime $::rk_raw [expr {$a0(mtime) + $dt}]
    return [expr {[file mtime $::rk_raw] != $a0(mtime)}]
}
## the engine's own move of strip gi's Y axis (what a drag on the axis writes)
proc rk_zoom_y {key gi a b} {
    catch {
        xschem new_schematic switch [rk_drw $key]
        xschem graph_axis_zoom $gi y $a $b
    }
    update
}
## the X window strip gi shows, to four digits
proc rk_xw {key gi} {
    if {[catch {
        xschem new_schematic switch [rk_drw $key]
        set r [list [format %.4g [xschem getprop rect 2 $gi x1]] [format %.4g [xschem getprop rect 2 $gi x2]]]
    } e]} { return ERR:$e }
    return $r
}
## every strip's X window, top first
proc rk_xws {key} {
    set o {}
    for {set i 0} {$i < [llength [rk_gs $key]]} {incr i} { lappend o [rk_xw $key $i] }
    return $o
}
## the strip index holding a trace of `vec` that follows the result in view
## (it names no database), -1 for none
proc rk_gi_free {key vec} {
    set gi 0
    foreach G [rk_gs $key] {
        foreach t [wviewer::dget $G traces {}] {
            if {[wviewer::dget $t vec {}] eq $vec && ![dict exists $t rawfile]} { return $gi }
        }
        incr gi
    }
    return -1
}
## A real key on the viewer canvas, the keyboard there first. Answers whether
## the canvas had the keyboard when the key went in.
proc rk_key {key seq} {
    set drw [rk_drw $key]
    catch {raise [winfo toplevel $drw]}
    focus -force $drw
    update
    set had [expr {[test_keyboard_where $drw] eq $drw}]
    event generate $drw $seq
    update
    return $had
}
## a real `f` with the pointer over the middle of strip gi (the strips stand
## one above the other, equally high)
proc rk_fkey {key gi} {
    set drw [rk_drw $key]
    catch {raise [winfo toplevel $drw]}
    focus -force $drw
    update
    set had [expr {[test_keyboard_where $drw] eq $drw}]
    set n [llength [rk_gs $key]]
    if {$n < 1 || $gi < 0} { return NOSTRIP }
    set px [expr {[winfo width $drw] / 2}]
    set py [expr {int([winfo height $drw] * ($gi + 0.5) / $n)}]
    event generate $drw <Motion> -x $px -y $py -when now
    update
    event generate $drw <KeyPress> -keysym f -x $px -y $py -when now
    event generate $drw <KeyRelease> -keysym f -x $px -y $py -when now
    update
    return $had
}
## the lines about a window the data does not reach, said since ::rk_echoes
## was emptied
proc rk_unseen {} { return [lsearch -all -inline -glob $::rk_echoes {*no data in the window shown*}] }

group RK23 {
    set key [rk_session rk23 tbrk23 {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b) v(c)}
    update
    rk_zoom_y $key [rk_gi $key v(b)] -0.2 1.4
    set hb [rk_gi $key v(b)]
    set hc [rk_gi $key v(c)]
    check "RK23 fixture: ASE-L's row and two hand strips of a run of 10 ns, nobody zoomed in X (every strip at 0..10n); the Y of v(b)'s strip dragged to -0.2..1.4 (the engine's fit is 0 to 1), v(c)'s as fitted (0.5 to 0.75)" \
        [list [rk_strips $key] [rk_xws $key] [rk_y $key $hb] [rk_yfit $key $hb] [rk_y $key $hc]] \
        [list {{0 v(c)} {0 v(b)} {1 v(a)*}} {{0 1e-08} {0 1e-08} {0 1e-08}} {-0.2 1.4} {0 1} {0.5 0.75}]
    ## each later run sweeps further: an X that is still automatic follows it
    foreach {amp tend xw} {2.0 20e-9 {0 2e-08} 3.0 30e-9 {0 3e-08}} {
        set run [format %.4g $amp]
        rk_rerun_t $amp 7 $tend
        pcall ase::ui::auto_plot_idle $key
        update
        set hb [rk_gi $key v(b)]
        set hc [rk_gi $key v(c)]
        set ha [rk_gi $key v(a)]
        check "RK23 a finished run of $tend s under Replace (run $run): EVERY strip shows $xw, the two hand strips left on run 1 beside the row, whether or not their Y was dragged (the strip with the dragged Y stayed at 0..10n: stacked strips on two time axes)" \
            [list [rk_xws $key] [rk_run_of $key $hc v(c)] [rk_run_of $key $hb v(b)] [rk_run_of $key $ha v(a)]] \
            [list [list $xw $xw $xw] 1 1 $run]
        check "RK23 ...the dragged Y stays as dragged and the other hand strip's Y as it was; the row is fitted to run $run" \
            [list [rk_y $key $hb] [rk_y $key $hc] [rk_y $key $ha]] [list {-0.2 1.4} {0.5 0.75} [list 0 $run]]
    }
    check "RK23 no background error" $::rk_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group RK24 {
    set key [rk_session rk24 tbrk24 {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    rk_zoom_y $key [rk_gi $key v(b)] -0.2 1.4
    ## run 2 sweeps 20 ns; no plot of the run, a Direct Plot of v(c) reads it
    rk_rerun_t 2.0 7 20e-9
    pcall ase::ui::dp_finish $key {v(c)}
    update
    set hb [rk_gi $key v(b)]
    set hc [rk_gi $key v(c)]
    set ha [rk_gi $key v(a)]
    check "RK24 a Direct Plot of v(c) from a run of 20 ns, the Y of v(b)'s strip dragged and no X zoomed: v(c) shows run 2, the row and v(b) stay on run 1, and EVERY strip shows 0..20n (the picked net came up at 0..10n, joined to the strip whose Y had been dragged, beside the row at 0..20n)" \
        [list [rk_strips $key] [rk_run_of $key $hc v(c)] [rk_run_of $key $hb v(b)] [rk_run_of $key $ha v(a)] [pcall wviewer::held_traces $key] [rk_xws $key]] \
        [list {{0 v(c)} {0 v(b)} {1 v(a)*}} 2 1 1 2 {{0 2e-08} {0 2e-08} {0 2e-08}}]
    check "RK24 ...the dragged Y as dragged, the row's Y as it was, the picked net fitted to run 2 (1 to 1.5)" \
        [list [rk_y $key $hb] [rk_y $key $ha] [rk_y $key $hc]] [list {-0.2 1.4} {0 1} {1 1.5}]
    ## the load after it: a finished run of 30 ns under Replace
    rk_rerun_t 3.0 7 30e-9
    pcall ase::ui::auto_plot_idle $key
    update
    set hb [rk_gi $key v(b)]
    set hc [rk_gi $key v(c)]
    set ha [rk_gi $key v(a)]
    check "RK24 the load after it, a finished run of 30 ns under Replace: every strip shows 0..30n (the X fitted at the Direct Plot still counts as automatic); v(b) on run 1 with its dragged Y, v(c) on run 2 in the Y it had, the row fitted to run 3" \
        [list [rk_xws $key] [rk_shown $key $hb v(b)] [rk_shown $key $hc v(c)] [rk_y $key $ha] [rk_run_of $key $ha v(a)]] \
        [list {{0 3e-08} {0 3e-08} {0 3e-08}} [list [list 0.0 3e-8] {-0.2 1.4} 1] [list [list 0.0 3e-8] {1 1.5} 2] {0 3} 3]
    check "RK24 no background error" $::rk_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group RK25 {
    set outs {{name A expr v(a) save 1 plot 1} {name C expr v(c) save 1 plot 1}}
    ## control: the rows alone. A window the shorter run does not reach is not
    ## kept (issue 1733), so the rows are fitted and there is nothing to say
    set key [rk_session rk25c tbrk25c $outs 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode single $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    rk_zoom $key 0 6e-9 8e-9
    rk_rerun_t 2.0 7 4e-9
    set ::rk_echoes {}
    pcall ase::ui::auto_plot_idle $key
    update
    check "RK25 control: the rows alone zoomed to 6n..8n, a finished run that ends at 4 ns: their strip is fitted to 0..4n, and the Command window gets no line about the window" \
        [list [rk_strips $key] [rk_xws $key] [rk_unseen]] [list {{1 {v(a)* v(c)*}}} {{0 4e-09}} {}]
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    ## the same with a strip plotted by hand beside the rows: it stays on run 1
    ## and keeps the window (ruling F), and the rows join it. Made twice, for
    ## the two things a user does next: the key the line names, and the plot
    ## button (each on strips nothing else has touched: `f` stores its window)
    foreach next {f plot} {
        set key [rk_session rk25$next tbrk25$next $outs 1.0]
        pcall wviewer::open $key
        rk_ready $key
        pcall wviewer::set_plot_mode single $key
        pcall wviewer::clear_all $key
        pcall ase::ui::plot_outputs $key
        pcall ase::ui::dp_finish $key {v(b)}
        update
        rk_zoom $key 0 6e-9 8e-9
        rk_rerun_t 2.0 7 4e-9
        set ::rk_echoes {}
        pcall ase::ui::auto_plot_idle $key
        update
        set hb [rk_gi $key v(b)]
        set ha [rk_gi $key v(a)]
        check "RK25 ($next) a hand strip beside the rows, every strip at 6n..8n, a finished run that ends at 4 ns: the hand strip stays on run 1 in its window and the rows, now of run 2, are drawn in that window, where run 2 has no data" \
            [list [rk_strips $key] [rk_xws $key] [rk_run_of $key $hb v(b)] [rk_run_of $key $ha v(a)] [rk_run_of $key $ha v(c)]] \
            [list {{1 {v(a)* v(c)*}} {0 v(b)}} {{6e-09 8e-09} {6e-09 8e-09}} 1 2 2]
        check "RK25 ($next) ...and the Command window names both rows, once, in the line of a picked net with the key that fits (it said nothing)" \
            [rk_unseen] [list {A, C have no data in the window shown, press f in the viewer to fit.}]
        if {$next eq {f}} {
            set had [rk_fkey $key $ha]
            set x [rk_x $key $ha]
            check "RK25 ...a real f with the pointer over the rows' strip then fits: the window holds the whole of run 2's sweep, 0 to 4 ns" \
                [list $had [expr {[llength $x] == 2 && [lindex $x 0] <= 0 && [lindex $x 1] >= 4e-9}]] {1 1}
        } else {
            ## the plot button brings every waveform to the result and fits
            set ::rk_echoes {}
            pcall ase::ui::plot_outputs $key
            update
            check "RK25 ...the plot button instead: every waveform shows run 2, both strips are fitted to 0..4n, and no line about the window is said" \
                [list [pcall wviewer::held_traces $key] [rk_xws $key] [rk_unseen]] [list 0 {{0 4e-09} {0 4e-09}} {}]
        }
        check "RK25 ($next) no background error" $::rk_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
}

group RK26 {
    set key [rk_session rk26 tbrk26 {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    rk_rerun 2.0 7
    pcall ase::ui::dp_finish $key {v(b)}
    update
    ## v(b) goes with the undo: every strip left on screen is kept
    pcall wviewer::undo $key
    update
    set hk [rk_gi_held $key v(a)]
    rk_zoom $key $hk 2e-9 5e-9
    check "RK26 fixture: a Direct Plot after run 2 left ASE-L's row on run 1 and was undone, so the one strip on screen is kept; zoomed in X to 2n..5n it shows the Y of the whole sweep" \
        [list [rk_strips $key] [pcall wviewer::held_traces $key] [rk_shown $key $hk v(a)]] \
        [list {{1 v(a)*}} 1 [list [list 2e-9 5e-9] {0 1} 1]]
    pcall ase::ui::set_plot_dest $key append
    rk_rerun 3.0 7
    pcall ase::ui::auto_plot_idle $key
    update
    set hk [rk_gi_held $key v(a)]
    set hn [rk_gi_free $key v(a)]
    check "RK26 a finished run under Append beside it: the strip the run adds joins the window its subwindow shows, 2n..5n, and is fitted to run 3 there (0.6 to 1.5); it came up at the full sweep beside the kept strip, which stays as it was" \
        [list [llength [rk_gs $key]] [rk_shown $key $hn v(a)] [rk_yfit $key $hn] [rk_shown $key $hk v(a)]] \
        [list 2 [list [list 2e-9 5e-9] {0.6 1.5} 3] {0.6 1.5} [list [list 2e-9 5e-9] {0 1} 1]]
    check "RK26 no background error" $::rk_bg {}
    pcall ase::ui::set_plot_dest $key replace
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group RK27 {
    ## the two doors that bring every waveform to the result, each on strips
    ## the other has not touched: Ctrl-R in the viewer, the plot button in ASE-L
    foreach door {reload plot} {
        set key [rk_session rk27$door tbrk27$door {{name A expr v(a) save 1 plot 1}} 1.0]
        pcall wviewer::open $key
        rk_ready $key
        pcall wviewer::set_plot_mode single $key
        pcall wviewer::clear_all $key
        pcall ase::ui::plot_outputs $key
        pcall ase::ui::dp_finish $key {v(b)}
        update
        rk_zoom $key [rk_gi $key v(b)] 2e-9 5e-9
        rk_rerun 2.0 7
        pcall ase::ui::auto_plot_idle $key
        update
        set hb [rk_gi $key v(b)]
        set ha [rk_gi $key v(a)]
        set was [list [rk_shown $key $hb v(b)] [rk_shown $key $ha v(a)]]
        check "RK27 ($door) fixture: after run 2's plot the hand strip is left on run 1 at 2n..5n in the Y of its whole sweep (0 to 1; run 2's v(b) lies between 1 and 1.6 there), and the row shows run 2" \
            $was [list [list [list 2e-9 5e-9] {0 1} 1] [list [list 2e-9 5e-9] {0.4 1} 2]]
        ## the results file then holds no transient (a run that wrote another
        ## analysis): nothing can be read as the analysis shown
        file stat $::rk_raw a0
        rk_ac $::rk_raw
        rk_later $a0(mtime) 7
        set ::rk_echoes {}
        if {$door eq {reload}} {
            rename ::wviewer::echo ::wviewer::rk_wecho
            proc ::wviewer::echo {msg {tag {}}} { lappend ::rk_echoes $msg ; return [::wviewer::rk_wecho $msg $tag] }
            set had [rk_key $key <Control-Key-r>]
            rename ::wviewer::echo {}
            rename ::wviewer::rk_wecho ::wviewer::echo
            set said [llength [lsearch -all -glob $::rk_echoes {wviewer: could not reload *the viewer shows what it showed}]]
            set hb [rk_gi $key v(b)]
            set ha [rk_gi $key v(a)]
            check "RK27 a real Ctrl-R that reads nothing says the viewer shows what it showed, and it does: the hand strip still on run 1, kept, with the X and Y it had (it was left in the Y fitted to run 2, its waveform outside), and the row's strip as it was" \
                [list $had $said [pcall wviewer::held_traces $key] [rk_shown $key $hb v(b)] [rk_shown $key $ha v(a)]] \
                [list 1 1 1 {*}$was]
        } else {
            pcall ase::ui::plot_outputs $key
            update
            set hb [rk_gi $key v(b)]
            set ha [rk_gi $key v(a)]
            check "RK27 the plot button on a file that holds no transient reads nothing either: the hand strip still on run 1, kept, with the X and Y it had, and the row's strip as it was" \
                [list [pcall wviewer::held_traces $key] [rk_shown $key $hb v(b)] [rk_shown $key $ha v(a)]] [list 1 {*}$was]
        }
        ## the next good run
        rk_rerun 3.0 14
        pcall ase::ui::auto_plot_idle $key
        update
        set hb [rk_gi $key v(b)]
        set ha [rk_gi $key v(a)]
        check "RK27 ($door) the next finished run: the hand strip still shows run 1 in the X and Y it had, and the row is fitted to run 3 in that X window (0.6 to 1.5)" \
            [list [rk_shown $key $hb v(b)] [rk_shown $key $ha v(a)]] \
            [list [list [list 2e-9 5e-9] {0 1} 1] [list [list 2e-9 5e-9] {0.6 1.5} 3]]
        check "RK27 ($door) no background error" $::rk_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    ## ...and the plot button where the ROW has an earlier version too (the
    ## second review: the row above has none, and a redraw from the copy in
    ## memory gave the same picture). Row A and v(b), each with a version on run
    ## 1 and one on run 2 (Alt-Shift-P), zoomed; then a file with no transient
    set key [rk_session rk27v tbrk27v {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    pcall ase::ui::set_plot_after_sim $key 0
    rk_rerun 2.0 7
    pcall wviewer::overlay_latest $key
    update
    rk_zoom $key 0 2e-9 5e-9
    ## each strip: its traces (`@H` on one kept on an earlier run), its X and Y
    proc rk27_seen {key} {
        set o {}
        set gi 0
        foreach G [rk_gs $key] {
            lappend o [list [lmap t [wviewer::dget $G traces {}] {
                format %s%s [wviewer::dget $t vec ?] [expr {[dict exists $t rawfile] ? {@H} : {}}]
            }] [rk_xw $key $gi] [rk_y $key $gi]]
            incr gi
        }
        return [list $o [pcall wviewer::held_traces $key] [rk_dbs $key] [llength $::wviewer::undo_hist($key)]]
    }
    set was [rk27_seen $key]
    check "RK27 fixture: row A and v(b) each with a version on run 1 and one on run 2, both strips at 2n..5n; two results loaded" \
        [list [lindex $was 0] [lindex $was 1] [lindex $was 2]] \
        [list {{{v(b)@H v(b)} {2e-09 5e-09} {0 2}} {{v(a)@H v(a)} {2e-09 5e-09} {0 2}}} 2 {{tbrk27v_ase.raw tran} {tbrk27v_ase.raw@held tran}}]
    file stat $::rk_raw a0
    rk_ac $::rk_raw
    rk_later $a0(mtime) 7
    set ::rk_echoes {}
    pcall ase::ui::plot_outputs $key
    update
    check "RK27 the plot button on a file that holds no transient: the row's strip keeps its version on run 1 (it lost it, and row A was drawn again from the copy in memory), every strip has the X and Y it had, no undo step is taken, and one sentence says that nothing was read, with the cure" \
        [list [rk27_seen $key] [lsearch -all -inline -glob $::rk_echoes {ase: could not plot*}]] \
        [list $was [list {ase: could not plot from tbrk27v_ase.raw: nothing was read as its tran analysis; the viewer shows what it showed. Run the simulation again, or pick a result in Results > Select.}]]
    ## the next gesture: u takes Alt-Shift-P's versions out, as it would have
    ## before the press, and the waveforms are back on run 1 alone
    set r [pcall wviewer::undo $key]
    update
    check "RK27 ...and a u after it undoes the step before the press (Alt-Shift-P's versions go), not a step of the press" \
        [list $r [lmap e [lindex [rk27_seen $key] 0] {lindex $e 0}] [pcall wviewer::held_traces $key]] {1 {v(b)@H v(a)@H} 2}
    ## the next good run's plot button
    rk_rerun 3.0 14
    set ::rk_echoes {}
    pcall ase::ui::plot_outputs $key
    update
    check "RK27 ...the file written again as a transient (run 3), the plot button: every waveform shows it, none is kept, and nothing is said of a file that could not be plotted" \
        [list [rk_run_of $key [rk_gi $key v(a)] v(a)] [rk_run_of $key [rk_gi $key v(b)] v(b)] [pcall wviewer::held_traces $key] \
              [lsearch -all -inline -glob $::rk_echoes {ase: could not plot*}]] {3 3 0 {}}
    check "RK27 no background error" $::rk_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    ## that return is the plot button's alone. A FINISHED RUN's plot on a file
    ## that gives nothing to read goes on as it did: the run's row is put in
    ## the viewer, and the next read draws it
    set key [rk_session rk27r tbrk27r {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    file stat $::rk_raw a0
    rk_ac $::rk_raw
    rk_later $a0(mtime) 7
    set ::rk_echoes {}
    pcall ase::ui::auto_plot_idle $key
    update
    set first [list [rk_strips $key] [lsearch -all -inline -glob $::rk_echoes {ase: could not plot*}]]
    rk_rerun 2.0 14
    pcall ase::ui::auto_plot_idle $key
    update
    check "RK27 a finished run's plot into an empty viewer, on a file that holds no transient: the run's row is put in its strip all the same and nothing says a file could not be plotted; the next finished run draws it" \
        [list $first [rk_strips $key] [rk_run_of $key [rk_gi $key v(a)] v(a)]] [list [list {{1 v(a)*}} {}] {{1 v(a)*}} 2]
    check "RK27 no background error" $::rk_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    ## THE PLOT BUTTON WITH NO ROW TICKED (the check of the third round of
    ## repairs). Under Replace that press takes ASE-L's rows out before
    ## anything is read, so when the read then finds nothing its sentence may
    ## not say that the viewer shows what it showed. The same press with the
    ## row ticked comes first: there nothing moves and the words are true.
    ##
    ## what the viewer shows: its strips, the data loaded, the run v(b) shows
    proc rk27_shows {key} {
        return [list [rk_strips $key] [rk_dbs $key] [rk_run_of $key [rk_gi $key v(b)] v(b)]]
    }
    ## the press with the row ticked, then the press with no row ticked, then
    ## u -> for each press what the viewer shows after it, the undo steps it
    ## took and the sentence about a plot that could not be made; then what u
    ## answered and what the viewer shows after it
    proc rk27_presses {key} {
        set o {}
        foreach tick {1 0} {
            rk_outs $key [list [list name A expr v(a) save 1 plot $tick]]
            set u0 [lindex [wviewer::history_depth $key] 0]
            set ::rk_echoes {}
            pcall ase::ui::plot_outputs $key
            update
            lappend o [list [rk27_shows $key] [expr {[lindex [wviewer::history_depth $key] 0] - $u0}] \
                            [lsearch -all -inline -glob $::rk_echoes {ase: could not plot*}]]
        }
        lappend o [pcall wviewer::undo $key]
        update
        lappend o [rk27_shows $key]
        return $o
    }
    ## (a) the session's own results file: the session is set to its AC
    ## analysis and has not run, so the file holds the transient alone
    set key [rk_session rk27n tbrk27n {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    set st [ase::session_state $key]
    dict set st analyses {{type op enabled 1} {type dc enabled 0} {type ac enabled 1 start 1 stop 1e6 points 10} {type tran enabled 0 stop 10n step 100p}}
    ase::session_update $key $st
    check "RK27 fixture: ASE-L's row and a strip plotted by hand, both of the transient of run 1; the session is then set to its AC analysis, which its results file does not hold; the destination reads Replace" \
        [list [rk27_shows $key] [pcall ase::plot_sim_type [ase::session_state $key]] [pcall ase::ui::plot_dest $key]] \
        [list [list {{0 v(b)} {1 v(a)*}} {{tbrk27n_ase.raw tran}} 1] ac replace]
    check "RK27 the plot button there. With the row ticked nothing is read and nothing moves, no undo step is taken, and the sentence says that the viewer shows what it showed. With NO row ticked the press takes ASE-L's row out (one undo step; the hand strip stays on run 1) and the sentence leaves those words out (it said them over a viewer that had just lost the row). A u after it brings the row back" \
        [rk27_presses $key] \
        [list [list [list {{0 v(b)} {1 v(a)*}} {{tbrk27n_ase.raw tran}} 1] 0 \
                    [list {ase: could not plot from tbrk27n_ase.raw: nothing was read as its ac analysis; the viewer shows what it showed. Run the simulation again, or pick a result in Results > Select.}]] \
              [list [list {{0 v(b)} {1 {}}} {{tbrk27n_ase.raw tran}} 1] 1 \
                    [list {ase: could not plot from tbrk27n_ase.raw: nothing was read as its ac analysis. Run the simulation again, or pick a result in Results > Select.}]] \
              1 [list {{0 v(b)} {1 v(a)*}} {{tbrk27n_ase.raw tran}} 1]]
    check "RK27 no background error" $::rk_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    ## (b) a file picked by path in Results > Select, written again without
    ## the analysis it was picked as: the press says the sentence of a picked
    ## file, with those words or without them by the same rule
    set key [rk_session rk27p tbrk27p {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    set picked [file join [file dirname $::rk_raw] picked.raw]
    rk_tran $picked 10e-9 5.0
    pcall ase::ui::rsel_arm $key $picked tran path
    set r [pcall ase::ui::rsel_commit $key]
    update
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    set was [rk27_shows $key]
    file stat $picked a0
    rk_ac $picked
    file mtime $picked [expr {$a0(mtime) + 7}]
    check "RK27 fixture: a transient of amplitude 5 picked by path in Results > Select, ASE-L's row and a hand strip plotted from it; the file is then written again as an AC analysis alone, and it is still the file the plots read" \
        [list $r $was [file tail [pcall ase::ui::plot_picked $key]]] \
        [list 1 [list {{0 v(b)} {1 v(a)*}} {{picked.raw tran}} 5] picked.raw]
    check "RK27 the plot button there, the same two presses: with the row ticked nothing moves and the sentence of a picked file says that the viewer shows what it showed; with NO row ticked ASE-L's row goes and the sentence leaves those words out. A u after it brings the row back" \
        [rk27_presses $key] \
        [list [list [list {{0 v(b)} {1 v(a)*}} {{picked.raw tran}} 5] 0 \
                    [list {ase: could not plot from picked.raw, the file picked in Results > Select: nothing was read as its tran analysis; the viewer shows what it showed. Pick a result again in Results > Select.}]] \
              [list [list {{0 v(b)} {1 {}}} {{picked.raw tran}} 5] 1 \
                    [list {ase: could not plot from picked.raw, the file picked in Results > Select: nothing was read as its tran analysis. Pick a result again in Results > Select.}]] \
              1 [list {{0 v(b)} {1 v(a)*}} {{picked.raw tran}} 5]]
    check "RK27 no background error" $::rk_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    ## (c) WHERE THAT PRESS TAKES NOTHING OUT THE WORDS STAY (the review of the
    ## driver's repairs, R4-6). The words went whenever no row was ticked; but
    ## only Replace takes ASE-L's rows out before the read, and only when the
    ## subwindow the plot goes to holds one. Under Append, New SubWin and New
    ## Win the row stays on screen, and under Replace a viewer that holds only
    ## a net made by hand loses nothing: there the viewer does show what it
    ## showed, and the sentence says so. The fixture of (a): the session set to
    ## its AC analysis and not run, so its file holds the transient alone.
    ##
    ## the press with no row ticked under destination `dest` -> what the viewer
    ## showed before it, whether it shows the same after it, the undo steps the
    ## press took, the tabs it added, how often it said that no output has Plot
    ## ticked, and its sentence about a plot that could not be made
    proc rk27_noticked {key dest} {
        pcall ase::ui::set_plot_dest $key $dest
        rk_outs $key {{name A expr v(a) save 1 plot 0}}
        set was [rk27_shows $key]
        set u0 [lindex [wviewer::history_depth $key] 0]
        set t0 [pcall wviewer::tab_count $key]
        set ::rk_echoes {}
        pcall ase::ui::plot_outputs $key
        update
        return [list $was [expr {[rk27_shows $key] eq $was}] [expr {[lindex [wviewer::history_depth $key] 0] - $u0}] \
                     [expr {[pcall wviewer::tab_count $key] - $t0}] \
                     [llength [lsearch -all -glob $::rk_echoes {ase: no waveform output has Plot ticked*}]] \
                     [lsearch -all -inline -glob $::rk_echoes {ase: could not plot*}]]
    }
    ## the session set to its AC analysis, which its results file does not hold
    proc rk27_to_ac {key} {
        set st [ase::session_state $key]
        dict set st analyses {{type op enabled 1} {type dc enabled 0} {type ac enabled 1 start 1 stop 1e6 points 10} {type tran enabled 0 stop 10n step 100p}}
        ase::session_update $key $st
    }
    foreach dest {append newsubwin newtab} {
        set key [rk_session rk27c$dest tbrk27c$dest {{name A expr v(a) save 1 plot 1}} 1.0]
        pcall wviewer::open $key
        rk_ready $key
        pcall wviewer::set_plot_mode multi $key
        pcall wviewer::clear_all $key
        pcall ase::ui::plot_outputs $key
        pcall ase::ui::dp_finish $key {v(b)}
        update
        rk27_to_ac $key
        check "RK27 ($dest) ASE-L's row and a strip plotted by hand on screen, the session set to its AC analysis, which its file does not hold; the plot button with NO row ticked under $dest: the press takes nothing out (the row stays, no undo step, no tab added), so the viewer shows what it showed, and the sentence says so (the words were left out for every press with no row ticked, also where nothing had moved)" \
            [rk27_noticked $key $dest] \
            [list [list {{0 v(b)} {1 v(a)*}} [list [list tbrk27c${dest}_ase.raw tran]] 1] 1 0 0 1 \
                  [list "ase: could not plot from tbrk27c${dest}_ase.raw: nothing was read as its ac analysis; the viewer shows what it showed. Run the simulation again, or pick a result in Results > Select."]]
        check "RK27 ($dest) no background error" $::rk_bg {}
        pcall ase::ui::set_plot_dest $key replace
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    ## ...and under Replace with nothing of ASE-L's on screen: a net plotted by
    ## hand into an empty viewer, the session's one row never plotted
    set key [rk_session rk27ch tbrk27ch {{name A expr v(a) save 1 plot 0}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    rk27_to_ac $key
    check "RK27 (replace) only a net plotted by hand on screen, the same press with NO row ticked under Replace: there is no row of ASE-L's to take out, the viewer shows what it showed, and the sentence says so (under Replace the words go only when the press took rows out, as in (a) and (b) above)" \
        [rk27_noticked $key replace] \
        [list [list {{0 v(b)}} {{tbrk27ch_ase.raw tran}} 1] 1 0 0 1 \
              [list {ase: could not plot from tbrk27ch_ase.raw: nothing was read as its ac analysis; the viewer shows what it showed. Run the simulation again, or pick a result in Results > Select.}]]
    check "RK27 no background error" $::rk_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    ## ...and the sentence of a file picked by path keeps the words by the same
    ## rule. The fixture of (b): a transient picked by path, plotted, and
    ## written again as an AC analysis alone; the press under Append
    set key [rk_session rk27cp tbrk27cp {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    set picked [file join [file dirname $::rk_raw] picked.raw]
    rk_tran $picked 10e-9 5.0
    pcall ase::ui::rsel_arm $key $picked tran path
    set r [pcall ase::ui::rsel_commit $key]
    update
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    file stat $picked a0
    rk_ac $picked
    file mtime $picked [expr {$a0(mtime) + 7}]
    check "RK27 (append, a file picked by path) a transient picked by path in Results > Select, ASE-L's row and a hand strip plotted from it, the file then written again as an AC analysis alone; the plot button with NO row ticked under Append: the press takes nothing out, and the sentence of a picked file says that the viewer shows what it showed (it left the words out there too)" \
        [list $r [file tail [pcall ase::ui::plot_picked $key]] {*}[rk27_noticked $key append]] \
        [list 1 picked.raw [list {{0 v(b)} {1 v(a)*}} {{picked.raw tran}} 5] 1 0 0 1 \
              [list {ase: could not plot from picked.raw, the file picked in Results > Select: nothing was read as its tran analysis; the viewer shows what it showed. Pick a result again in Results > Select.}]]
    check "RK27 no background error" $::rk_bg {}
    pcall ase::ui::set_plot_dest $key replace
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group RK28 {
    set an_ac {{type op enabled 1} {type dc enabled 0} {type ac enabled 1 start 1 stop 1e6 points 10} {type tran enabled 0 stop 10n step 100p}}
    ## (a) a Direct Plot
    set key [rk_session rk28 tbrk28 {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    rk_rerun 2.0 7
    pcall ase::ui::dp_finish $key {v(b)}
    update
    set hk [rk_gi_held $key v(a)]
    rk_zoom $key $hk 2e-9 5e-9
    set was [rk_shown $key $hk v(a)]
    check "RK28 fixture: a Direct Plot after run 2 left ASE-L's row on the transient of run 1, at 2n..5n in the Y of its whole sweep; v(b) shows run 2" \
        [list [rk_strips $key] [pcall wviewer::held_traces $key] $was [rk_run_of $key [rk_gi $key v(b)] v(b)] [rk_dbs $key]] \
        [list {{0 v(b)} {1 v(a)*}} 1 [list [list 2e-9 5e-9] {0 1} 1] 2 {{tbrk28_ase.raw tran} {tbrk28_ase.raw@held tran}}]
    ## the session is set to its AC analysis and has not run: the file still
    ## holds the transient, and a plot reads nothing as AC
    set st [ase::session_state $key]
    dict set st analyses $an_ac
    ase::session_update $key $st
    pcall ase::ui::dp_finish $key {}
    update
    set hk [rk_gi_held $key v(a)]
    check "RK28 the session set to AC and not run, a Direct Plot with nothing picked: nothing is read, and the row stays on run 1 with the X and Y it had, its data loaded" \
        [list [pcall ase::plot_sim_type [ase::session_state $key]] [pcall wviewer::held_traces $key] [rk_shown $key $hk v(a)] [rk_dbs $key]] \
        [list ac 1 $was {{tbrk28_ase.raw tran} {tbrk28_ase.raw@held tran}}]
    check "RK28 ...and no line says that a waveform kept on an earlier run shows the result again: it was put back on its run" \
        [lsearch -all -inline -glob $::rk_echoes {*another analysis*}] {}
    ## the AC run
    file stat $::rk_raw a0
    rk_ac $::rk_raw
    rk_later $a0(mtime) 14
    set ::rk_echoes {}
    pcall ase::ui::dp_finish $key {v(c)}
    update
    check "RK28 the AC run, then a Direct Plot of v(c): no waveform stays on the transient (the row stayed there beside the AC result, seconds and hertz in one window), one database is loaded, and no line says that a waveform stays" \
        [list [rk_strips $key] [pcall wviewer::held_traces $key] [rk_dbs $key] [lsearch -all -inline -glob $::rk_echoes {Direct Plot:*stay*}]] \
        [list {{0 v(c)} {0 v(b)} {1 v(a)*}} 0 {{tbrk28_ase.raw ac}} {}]
    check "RK28 ...and one line in the CIW says that the waveform left on the earlier run shows the result read, in the words Ctrl-R has for it (the row went to the AC result without a word)" \
        [lsearch -all -inline -glob $::rk_echoes {*another analysis*}] \
        [list {Direct Plot: the result read is of another analysis, so 1 trace kept on an earlier run shows it again.}]
    ## the next gestures: u takes the picked net out and nothing more (the row
    ## stays on the AC result, as ruled), and the next Direct Plot says nothing
    set r [pcall wviewer::undo $key]
    update
    set ::rk_echoes {}
    pcall ase::ui::dp_finish $key {v(b)}
    update
    check "RK28 ...a u after it takes v(c) out and leaves the row on the AC result, not kept; a Direct Plot after that says the line no more" \
        [list $r [pcall wviewer::held_traces $key] [rk_dbs $key] [lsearch -all -inline -glob $::rk_echoes {*another analysis*}]] \
        [list 1 0 {{tbrk28_ase.raw ac}} {}]
    ## issue 1987 (the second pass): the strips that were there take the axis of
    ## the analysis the read brought them to; they stood on their linear X
    ## (1 to 1e6) beside the picked net's logarithmic one
    check "RK28 ...and every strip shows hertz on a logarithmic axis from 1 Hz to 1 MHz (0 to 6 decades): the picked net, and since issue 1987 the two strips that were there (they stood on their linear one, 1 to 1e6)" \
        [list [lmap G [rk_gs $key] {wviewer::dget $G logx 0}] [rk_xws $key]] [list {1 1 1} {{0 6} {0 6} {0 6}}]
    check "RK28 no background error" $::rk_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    ## (b) a finished run under Append
    set key [rk_session rk28b tbrk28b {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    rk_rerun 2.0 7
    pcall ase::ui::dp_finish $key {v(b)}
    update
    pcall ase::ui::set_plot_dest $key append
    set st [ase::session_state $key]
    dict set st analyses $an_ac
    ase::session_update $key $st
    set f0 [list [pcall wviewer::held_traces $key] [rk_dbs $key]]
    file stat $::rk_raw a0
    rk_ac $::rk_raw
    rk_later $a0(mtime) 14
    set ::rk_echoes {}
    pcall ase::ui::auto_plot_idle $key
    update
    check "RK28 ...and the finished run's plot says the line once, as Auto Plot's" \
        [lsearch -all -inline -glob $::rk_echoes {*another analysis*}] \
        [list {Auto Plot: the result read is of another analysis, so 1 trace kept on an earlier run shows it again.}]
    check "RK28 the same under Append: the row left on the transient of run 1, then a finished AC run: no waveform stays on the transient and one database is loaded (the row stayed there, in a window of 0 to 1e6)" \
        [list $f0 [rk_strips $key] [pcall wviewer::held_traces $key] [rk_dbs $key]] \
        [list {1 {{tbrk28b_ase.raw tran} {tbrk28b_ase.raw@held tran}}} {{0 v(a)*} {0 v(b)} {1 v(a)*}} 0 {{tbrk28b_ase.raw ac}}]
    # (issue 1971, the user's answer of 2026-12-07: "A strip the run does not
    # fill takes the axis of the analysis in view": the two strips that were
    # there stood on their linear X, 1 to 1e6, over the AC result until then)
    check "RK28 ...every strip shows hertz on a logarithmic axis (0 to 6 decades): the row the run added, and the strips that were there, which the run's plot did not fill and which take the axis of the analysis in view (issue 1971)" \
        [list [lmap G [rk_gs $key] {wviewer::dget $G logx 0}] [rk_xws $key]] [list {1 1 1} {{0 6} {0 6} {0 6}}]
    check "RK28 no background error" $::rk_bg {}
    pcall ase::ui::set_plot_dest $key replace
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    ## (b2) ...and under New SubWin and New Win, which let go the same way
    ## (the second review: with the release made under Append alone every row
    ## above stayed green)
    foreach dest {newsubwin newtab} {
        set key [rk_session rk28$dest tbrk28$dest {{name A expr v(a) save 1 plot 1}} 1.0]
        pcall wviewer::open $key
        rk_ready $key
        pcall wviewer::set_plot_mode multi $key
        pcall wviewer::clear_all $key
        pcall ase::ui::plot_outputs $key
        update
        rk_rerun 2.0 7
        pcall ase::ui::dp_finish $key {v(b)}
        update
        pcall ase::ui::set_plot_dest $key $dest
        set st [ase::session_state $key]
        dict set st analyses $an_ac
        ase::session_update $key $st
        set f0 [list [pcall wviewer::held_traces $key] [rk_dbs $key]]
        file stat $::rk_raw a0
        rk_ac $::rk_raw
        rk_later $a0(mtime) 14
        set ::rk_echoes {}
        pcall ase::ui::auto_plot_idle $key
        update
        ## every tab's strips: a kept trace anywhere, and the tab count
        set kept 0
        foreach G [wviewer::all_graphs $key] {
            foreach t [wviewer::dget $G traces {}] { if {[dict exists $t rawfile]} { incr kept } }
        }
        check "RK28 the same under $dest: the row left on the transient of run 1, then a finished AC run: no waveform of any tab stays on the transient, one database is loaded, and the line is said once" \
            [list $f0 $kept [pcall wviewer::held_traces $key] [rk_dbs $key] [lsearch -all -inline -glob $::rk_echoes {*another analysis*}]] \
            [list [list 1 [list [list tbrk28${dest}_ase.raw tran] [list tbrk28${dest}_ase.raw@held tran]]] 0 0 [list [list tbrk28${dest}_ase.raw ac]] \
                  [list {Auto Plot: the result read is of another analysis, so 1 trace kept on an earlier run shows it again.}]]
        check "RK28 ($dest) no background error" $::rk_bg {}
        pcall ase::ui::set_plot_dest $key replace
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    ## (b3) ...and under Replace, the default destination (the check of the
    ## third round of repairs: the other destinations said the line, and under
    ## this one the waveforms went to the new analysis without a word). Row A
    ## and v(b) are left on the transient of run 1 by a Direct Plot of v(c)
    ## after run 2
    set key [rk_session rk28r tbrk28r {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    rk_rerun 2.0 7
    pcall ase::ui::dp_finish $key {v(c)}
    update
    set st [ase::session_state $key]
    dict set st analyses $an_ac
    ase::session_update $key $st
    set f0 [list [pcall ase::ui::plot_dest $key] [rk_strips $key] [pcall wviewer::held_traces $key] [rk_dbs $key]]
    file stat $::rk_raw a0
    rk_ac $::rk_raw
    rk_later $a0(mtime) 14
    set ::rk_echoes {}
    pcall ase::ui::auto_plot_idle $key
    update
    check "RK28 the same under Replace, the default destination: row A and v(b) left on the transient of run 1 beside v(c) of run 2, then a finished AC run: no waveform stays on the transient, one database is loaded, and the line is said once, as Auto Plot's (the two went to the AC result without a word). It counts v(b) alone: row A is ASE-L's own, which Replace takes out and draws again whatever it was kept on (the review of the driver's repairs, R4-4)" \
        [list $f0 [rk_strips $key] [pcall wviewer::held_traces $key] [rk_dbs $key] [lsearch -all -inline -glob $::rk_echoes {*another analysis*}]] \
        [list [list replace {{0 v(c)} {0 v(b)} {1 v(a)*}} 2 {{tbrk28r_ase.raw tran} {tbrk28r_ase.raw@held tran}}] \
              {{0 v(c)} {0 v(b)} {1 v(a)*}} 0 {{tbrk28r_ase.raw ac}} \
              [list {Auto Plot: the result read is of another analysis, so 1 trace kept on an earlier run shows it again.}]]
    ## the next gestures, the record of what was said left running: u, then
    ## U, then a second finished run of the AC analysis, which keeps the two
    ## hand waveforms on the AC run before it as any run under Replace does
    set ru [pcall wviewer::undo $key]
    update
    set afteru [list $ru [rk_strips $key] [pcall wviewer::held_traces $key] [rk_dbs $key]]
    set rr [pcall wviewer::redo $key]
    update
    set afterr [list $rr [rk_strips $key] [pcall wviewer::held_traces $key] [rk_dbs $key]]
    file stat $::rk_raw a0
    rk_ac $::rk_raw
    rk_later $a0(mtime) 7
    pcall ase::ui::auto_plot_idle $key
    update
    check "RK28 ...u and then U leave every waveform on the AC result, none kept (the transient is gone for good); the next finished AC run leaves the hand waveforms on the AC run before it and says the line no more: from the first plot to here it was said once" \
        [list $afteru $afterr [pcall wviewer::held_traces $key] [rk_dbs $key] [lsearch -all -inline -glob $::rk_echoes {*another analysis*}]] \
        [list [list 1 {{0 v(c)} {0 v(b)} {1 v(a)*}} 0 {{tbrk28r_ase.raw ac}}] [list 1 {{0 v(c)} {0 v(b)} {1 v(a)*}} 0 {{tbrk28r_ase.raw ac}}] \
              2 {{tbrk28r_ase.raw ac} {tbrk28r_ase.raw@held ac}} \
              [list {Auto Plot: the result read is of another analysis, so 1 trace kept on an earlier run shows it again.}]]
    check "RK28 no background error" $::rk_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    ## (b4) ...and with NO waveform made by hand kept, nothing is said (the
    ## review of the driver's repairs, R4-4). Rows A and B are left on the
    ## transient of run 1 by a Direct Plot of v(c) after run 2; rows A and B are
    ## then unticked and row C is ticked, and the AC run finishes under Replace,
    ## which takes A and B out and draws C. The line counted the two all the
    ## same: "2 traces kept on an earlier run show it again", over a viewer
    ## that held neither
    set key [rk_session rk28r2 tbrk28r2 {{name A expr v(a) save 1 plot 1} {name B expr v(b) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    rk_rerun 2.0 7
    pcall ase::ui::dp_finish $key {v(c)}
    update
    rk_outs $key {{name A expr v(a) save 1 plot 0} {name B expr v(b) save 1 plot 0} {name C expr v(c) save 1 plot 1}}
    set st [ase::session_state $key]
    dict set st analyses $an_ac
    ase::session_update $key $st
    set f0 [list [pcall ase::ui::plot_dest $key] [rk_strips $key] [pcall wviewer::held_traces $key] [rk_dbs $key]]
    file stat $::rk_raw a0
    rk_ac $::rk_raw
    rk_later $a0(mtime) 14
    set ::rk_echoes {}
    pcall ase::ui::auto_plot_idle $key
    update
    check "RK28 under Replace with ASE-L's rows alone kept: rows A and B left on the transient of run 1 beside v(c) of run 2, rows A and B then unticked and row C ticked, and a finished AC run: Replace takes A and B out and draws C, the net made by hand and row C show the AC result, one database is loaded, and NO line speaks of a trace that shows the result again: neither of the two is on screen (the line counted them: 2 traces)" \
        [list $f0 [rk_strips $key] [pcall wviewer::held_traces $key] [rk_dbs $key] [lsearch -all -inline -glob $::rk_echoes {*another analysis*}]] \
        [list [list replace {{0 v(c)} {1 v(b)*} {1 v(a)*}} 2 {{tbrk28r2_ase.raw tran} {tbrk28r2_ase.raw@held tran}}] \
              {{0 v(c)} {1 v(c)*}} 0 {{tbrk28r2_ase.raw ac}} {}]
    check "RK28 no background error" $::rk_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    ## (c) with no waveform kept there is nothing to let go, and nothing is
    ## left behind for the load after this one: the mark that makes a load drop
    ## the copies the undo history names is Ctrl-R's, and is set only where the
    ## settle that follows takes it off again
    set key [rk_session rk28c tbrk28c {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    set st [ase::session_state $key]
    dict set st analyses $an_ac
    ase::session_update $key $st
    file stat $::rk_raw a0
    rk_ac $::rk_raw
    rk_later $a0(mtime) 14
    pcall ase::ui::dp_finish $key {v(c)}
    update
    check "RK28 no waveform kept, a Direct Plot that reads the AC analysis: every waveform follows it as before, and the viewer is not left marked to drop the undo history's copies at its next load" \
        [list [rk_strips $key] [pcall wviewer::held_traces $key] [rk_dbs $key] [info exists ::wviewer::histdrop($key)]] \
        [list {{0 v(c)} {1 v(a)*}} 0 {{tbrk28c_ase.raw ac}} 0]
    check "RK28 no background error" $::rk_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    ## (d) the other way round: the waveform kept is of the analysis the run
    ## brings, and it is the data in view that is of another one (a file of
    ## another analysis made current, as Results > Select makes one current
    ## and leaves the waveforms where they are). The run puts no second X unit
    ## in the window, and the kept waveform stays (the twelfth choice)
    set key [rk_session rk28d tbrk28d {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    rk_rerun 2.0 7
    pcall ase::ui::dp_finish $key {v(b)}
    update
    set other [file join [file dirname $::rk_raw] other_ac.raw]
    rk_ac $other
    set inview [pcall apply {{key other} {
        xschem new_schematic switch [rk_drw $key]
        xschem raw read $other ac
        return [xschem raw sim_type]
    }} $key $other]
    pcall ase::ui::set_plot_dest $key append
    rk_rerun 3.0 14
    pcall ase::ui::auto_plot_idle $key
    update
    set hk [rk_gi_held $key v(a)]
    check "RK28 the row left on the transient of run 1, an AC file made the data in view, then a finished transient run under Append: the row kept on run 1 stays on it (it is of the analysis the run brings), and the run's own row shows run 3" \
        [list $inview [pcall wviewer::held_traces $key] [expr {$hk >= 0}] [rk_run_of $key $hk v(a)] [rk_run_of $key [rk_gi_free $key v(a)] v(a)]] \
        [list ac 1 1 1 3]
    check "RK28 no background error" $::rk_bg {}
    pcall ase::ui::set_plot_dest $key replace
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    ## (e) the door Results > Select opens (the second review): a file that
    ## holds an AC analysis picked by path leaves the waveforms on the
    ## transient and makes the file the data in view, so the plot that reads
    ## the picked file has nothing to keep; the kept waveforms follow all the
    ## same. A Direct Plot, and the difference of two nets
    foreach plot {direct difference} {
        set key [rk_session rk28e$plot tbrk28e$plot {{name A expr v(a) save 1 plot 1}} 1.0]
        pcall wviewer::open $key
        rk_ready $key
        pcall wviewer::set_plot_mode multi $key
        pcall wviewer::clear_all $key
        pcall ase::ui::plot_outputs $key
        pcall ase::ui::dp_finish $key {v(b)}
        update
        set picked [file join [file dirname $::rk_raw] picked_ac.raw]
        rk_ac $picked
        pcall ase::ui::rsel_arm $key $picked ac path
        set r [pcall ase::ui::rsel_commit $key]
        update
        set f0 [list $r [pcall wviewer::held_traces $key] [rk_dbs $key] [rk_xws $key]]
        set ::rk_echoes {}
        if {$plot eq {direct}} {
            pcall ase::ui::dp_finish $key {v(c)}
        } else {
            pcall ase::ui::pd_finish $key ac {*}[pd_picks ac v(b) v(a)]
        }
        update
        set new [expr {$plot eq {direct} ? {v(c)} : {expr1}}]
        check "RK28 ($plot) row A and v(b) on the transient, a file that holds an AC analysis picked by path in Results > Select (they stay on the transient, 0 to 10n), then the plot: no waveform stays on the transient (both stayed there beside the AC net, in a window of 0 to 1e6), one database is loaded, and one line says they show the result read" \
            [list $f0 [rk_strips $key] [pcall wviewer::held_traces $key] [rk_dbs $key] [lsearch -all -inline -glob $::rk_echoes {*another analysis*}]] \
            [list [list 1 2 [list {picked_ac.raw ac} [list tbrk28e${plot}_ase.raw@held tran]] {{0 1e-08} {0 1e-08}}] \
                  [list [list 0 $new] {0 v(b)} {1 v(a)*}] 0 {{picked_ac.raw ac}} \
                  [list "[expr {$plot eq {direct} ? {Direct Plot} : {Plot Difference}}]: the result read is of another analysis, so 2 traces kept on an earlier run show it again."]]
        ## issue 1987 (the second pass): the two that were there follow too
        check "RK28 ($plot) ...every strip shows hertz on a logarithmic axis from 1 Hz to 1 MHz: the net the plot added (it began at 10^-9.6 Hz), and since issue 1987 the two that were there (they stood on their linear one, 1 to 1e6)" \
            [list [lmap G [rk_gs $key] {wviewer::dget $G logx 0}] [rk_xws $key]] [list {1 1 1} {{0 6} {0 6} {0 6}}]
        ## the next gestures
        set r [pcall wviewer::undo $key]
        update
        set afteru [list $r [rk_strips $key] [pcall wviewer::held_traces $key]]
        set ::rk_echoes {}
        set had [rk_key $key <Control-Key-r>]
        check "RK28 ($plot) ...a u after it takes the plotted net out and nothing more (since issue 1987 the two strips stay on the logarithmic axis they took before the plot's step); a real Ctrl-R then finds no waveform kept on an earlier run to bring back" \
            [list $afteru $had [pcall wviewer::held_traces $key] [rk_dbs $key] [rk_xws $key]] \
            [list [list 1 {{0 v(b)} {1 v(a)*}} 0] 1 0 {{picked_ac.raw ac}} {{0 6} {0 6}}]
        check "RK28 ($plot) no background error" $::rk_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    ## (f) the same pick of a file of the analysis the waveforms show moves
    ## nothing: they stay on the session's run beside the net read from the file
    set key [rk_session rk28f tbrk28f {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    set picked [file join [file dirname $::rk_raw] picked_tran.raw]
    rk_tran $picked 10e-9 5.0
    pcall ase::ui::rsel_arm $key $picked tran path
    pcall ase::ui::rsel_commit $key
    update
    set ::rk_echoes {}
    pcall ase::ui::dp_finish $key {v(c)}
    update
    check "RK28 control: a transient file picked by path, a Direct Plot of v(c): row A stays on the session's run, kept, and no line says it shows the result again" \
        [list [rk_strips $key] [pcall wviewer::held_traces $key] [rk_dbs $key] [lsearch -all -inline -glob $::rk_echoes {*another analysis*}]] \
        [list {{0 v(c)} {1 v(a)*}} 1 {{picked_tran.raw tran} {tbrk28f_ase.raw@held tran}} {}]
    check "RK28 no background error" $::rk_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    ## (g) A ROW WITH VERSIONS LEFT ON TWO EARLIER RUNS (the check of the third
    ## round of repairs). Row A of run 1; run 2 and Alt-Shift-P give it a
    ## version on each; run 3 and a Direct Plot of v(b) leave both where they
    ## are. A read of the AC analysis brings both to one result, where they
    ## are one curve drawn twice: the first stays and the later version goes.
    ## The line counts the trace that stays, not the two that were kept, and
    ## says that a version went, as Ctrl-R does. By a Direct Plot, by a
    ## finished run under Replace, and by one under Append.
    ##
    ## which run each trace of strip gi shows, in the strip's own order:
    ## v(b)'s first point in the database the trace names (the data in view
    ## for a trace that names none), the current database put back
    proc rk28_runs {key gi} {
        if {[catch {xschem new_schematic switch [rk_drw $key]} e]} { return ERR:$e }
        set cur [dict get [wviewer::rawinfo_parse [xschem raw info]] cur]
        set o {}
        foreach t [wviewer::dget [lindex [rk_gs $key] $gi] traces {}] {
            set v NODB
            if {![dict exists $t rawfile]
                || (![catch {xschem raw switch [dict get $t rawfile] [dict get $t sim_type]} r] && $r eq {1})} {
                set v ERR
                catch {set v [format %.4g [xschem raw value v(b) 0]]}
            }
            catch {xschem raw switch $cur}
            lappend o $v
        }
        return $o
    }
    foreach {door what after} {
        direct  {Direct Plot} {{0 v(c)} {0 v(b)} {1 v(a)*}}
        replace {Auto Plot}   {{0 v(b)} {1 v(a)*}}
        append  {Auto Plot}   {{0 v(a)*} {0 v(b)} {1 v(a)*}}
    } {
        set key [rk_session rk28g$door tbrk28g$door {{name A expr v(a) save 1 plot 1}} 1.0]
        pcall wviewer::open $key
        rk_ready $key
        pcall wviewer::set_plot_mode multi $key
        pcall wviewer::clear_all $key
        pcall ase::ui::plot_outputs $key
        update
        rk_rerun 2.0 7
        pcall wviewer::overlay_latest $key
        update
        rk_rerun 3.0 7
        pcall ase::ui::dp_finish $key {v(b)}
        update
        check "RK28 ($door) fixture: row A has a version on run 1 and one on run 2 in one strip, both left there by the Direct Plot of v(b) after run 3, which shows run 3; the legend names each version by the time of its run, two traces are kept, and three results are loaded" \
            [list [rk_strips $key] [rk28_runs $key [rk_gi $key v(a)]] [regexp -all {A@[^;]+;v\(a\)%} [rk_node $key [rk_gi $key v(a)]]] \
                  [pcall wviewer::held_traces $key] [rk_run_of $key [rk_gi $key v(b)] v(b)] [rk_dbs $key]] \
            [list {{0 v(b)} {1 {v(a)* v(a)*}}} {1 2} 2 2 3 \
                  [list [list tbrk28g${door}_ase.raw tran] [list tbrk28g${door}_ase.raw@held tran] [list tbrk28g${door}_ase.raw@held tran]]]
        pcall ase::ui::set_plot_dest $key [expr {$door eq {append} ? {append} : {replace}}]
        set st [ase::session_state $key]
        dict set st analyses $an_ac
        ase::session_update $key $st
        file stat $::rk_raw a0
        rk_ac $::rk_raw
        rk_later $a0(mtime) 7
        set ::rk_echoes {}
        if {$door eq {direct}} {
            pcall ase::ui::dp_finish $key {v(c)}
        } else {
            pcall ase::ui::auto_plot_idle $key
        }
        update
        set got [list [rk_strips $key] [pcall wviewer::held_traces $key] [rk_dbs $key] [lsearch -all -inline -glob $::rk_echoes {*another analysis*}]]
        set r [pcall wviewer::undo $key]
        update
        check "RK28 ($door) ...the read of the AC analysis: row A is one trace of the AC result where its two versions were, no waveform stays on a transient, and the line counts the ONE trace that stays and says that a version was taken out (a Direct Plot and a run under Append said nothing of the version). Under Replace nothing is said: the versions are of ASE-L's own row, which Replace takes out and draws again (the review of the driver's repairs, R4-4; a net made by hand with a version says both there, leg (h)). A u after it brings no earlier run back" \
            [list $got $r [pcall wviewer::held_traces $key] [rk_dbs $key]] \
            [list [list $after 0 [list [list tbrk28g${door}_ase.raw ac]] \
                        [expr {$door eq {replace} ? {} : [list "$what: the result read is of another analysis, so 1 trace kept on an earlier run shows it again; 1 later version of a waveform was taken out."]}]] \
                  1 0 [list [list tbrk28g${door}_ase.raw ac]]]
        check "RK28 ($door) no background error" $::rk_bg {}
        pcall ase::ui::set_plot_dest $key replace
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    ## (h) A NET MADE BY HAND WITH A LATER VERSION, BESIDE ASE-L'S ROW WITH ONE,
    ## under Replace (the review of the driver's repairs, R4-4). Row A and v(b)
    ## of run 1; run 2 plots nothing and a real Alt-Shift-P gives each a version
    ## on it. The finished AC run brings all four to one result. The net made
    ## by hand stays on screen as one trace, its later version taken out, and
    ## the line says both of it. Row A's two are ASE-L's own, which Replace
    ## takes out and draws again: the line does not count them
    set key [rk_session rk28h tbrk28h {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    rk_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    rk_rerun 2.0 7
    set had [rk_key $key <Alt-Shift-Key-P>]
    check "RK28 (h) fixture: row A, and v(b) plotted by hand, each have a version on run 1 and one on run 2 after a real Alt-Shift-P; the earlier version of each is kept on run 1, and the destination reads Replace" \
        [list $had [rk_strips $key] [rk28_runs $key [rk_gi $key v(b)]] [rk28_runs $key [rk_gi $key v(a)]] [pcall wviewer::held_traces $key] \
              [rk_dbs $key] [pcall ase::ui::plot_dest $key]] \
        [list 1 {{0 {v(b) v(b)}} {1 {v(a)* v(a)*}}} {1 2} {1 2} 2 {{tbrk28h_ase.raw tran} {tbrk28h_ase.raw@held tran}} replace]
    set st [ase::session_state $key]
    dict set st analyses $an_ac
    ase::session_update $key $st
    file stat $::rk_raw a0
    rk_ac $::rk_raw
    rk_later $a0(mtime) 7
    set ::rk_echoes {}
    pcall ase::ui::auto_plot_idle $key
    update
    set got [list [rk_strips $key] [pcall wviewer::held_traces $key] [rk_dbs $key] [lsearch -all -inline -glob $::rk_echoes {*another analysis*}]]
    set r [pcall wviewer::undo $key]
    update
    check "RK28 (h) ...a finished AC run under Replace: v(b) is one trace of the AC result where its two versions were, row A is drawn again as one, no waveform stays on a transient, and the line counts the ONE trace made by hand that stays and its ONE version taken out (it counted row A and row A's version with them: 2 traces, 2 later versions). A u after it brings no earlier run back" \
        [list $got $r [pcall wviewer::held_traces $key] [rk_dbs $key]] \
        [list [list {{0 v(b)} {1 v(a)*}} 0 {{tbrk28h_ase.raw ac}} \
                    [list {Auto Plot: the result read is of another analysis, so 1 trace kept on an earlier run shows it again; 1 later version of a waveform was taken out.}]] \
              1 0 {{tbrk28h_ase.raw ac}}]
    check "RK28 (h) no background error" $::rk_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

# =============================================================================
# RK31 -- UNDER A FILE PICKED BY PATH, A REFUSAL NAMES A CURE THAT CAN BE DONE
# (issue 1780, the check of the third round of repairs). While a file picked by
# path in Results > Select is what the plots read, a net the file lacks is
# refused in a sentence that names the file. In a session with a run of its
# own the sentence adds the cure, Last run in Results > Select. A session that
# never ran has no Last run to select, so there the sentence names the file
# and stops (it named that cure, and the dialog then refused it). The picked
# file is a transient without v(c).
# =============================================================================
group RK31 {
    set why {(not an operator/function, number or raw variable)}
    set from {; it was read from picked.raw, the file picked in Results > Select}
    set cure {: select Last run in Results > Select to plot from the session's run}
    set seen {}
    foreach ran {0 1} {
        set key [rk_session rk31$ran tbrk31$ran {{name A expr v(a) save 1 plot 1}} 1.0]
        ## a session that never ran has no results file of its own
        if {!$ran} { file delete -force $::rk_raw }
        pcall wviewer::open $key
        rk_ready $key
        pcall wviewer::set_plot_mode multi $key
        pcall wviewer::clear_all $key
        set picked [file join [file dirname $::rk_raw] picked.raw]
        rk_tran_noc $picked 10e-9 5.0
        pcall ase::ui::rsel_arm $key $picked tran path
        set r [pcall ase::ui::rsel_commit $key]
        update
        check "RK31 fixture (a session that [expr {$ran ? {ran} : {never ran}}]): [expr {$ran ? {its results file is on disk} : {no results file of its own}}]; a transient without v(c) picked by path in Results > Select is the file the plots read" \
            [list [pcall ase::has_results $key] [file tail [pcall ase::live_rawfile $key]] $r [file tail [pcall ase::ui::plot_picked $key]]] \
            [list $ran [expr {$ran ? {tbrk311_ase.raw} : {}}] 1 picked.raw]
        set ::rk_echoes {}
        pcall ase::ui::dp_finish $key {v(c)}
        update
        set dp [lsearch -all -inline -glob $::rk_echoes {ase: cannot plot*}]
        set ::rk_echoes {}
        set rd [pcall ase::ui::pd_finish $key tran {*}[pd_picks tran v(c) v(a)]]
        update
        set pd [lsearch -all -inline -glob $::rk_echoes {ase: Plot Difference*not plotted*}]
        ## what the user does next: Last run in the dialog, the row as the
        ## dialog lists it, and the same Direct Plot again
        set last [wviewer::dget [lindex [pcall ase::ui::rsel_saved_rows $key] 0] path {}]
        pcall ase::ui::rsel_arm $key $last tran lastrun
        set rl [pcall ase::ui::rsel_commit $key]
        update
        set ::rk_echoes {}
        pcall ase::ui::dp_finish $key {v(c)}
        update
        lappend seen [list $dp [list $rd $pd] [list [file tail $last] $rl [file tail [pcall ase::ui::plot_picked $key]]] \
                           [lsearch -all -inline -glob $::rk_echoes {ase: cannot plot*}] [rk_run_of $key [rk_gi $key v(c)] v(c)]]
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    set dp0 "ase: cannot plot 'v(c)': unknown token 'v(c)' $why$from"
    set pd0 "ase: Plot Difference (transient) — c minus a not plotted: Cannot plot: unknown token 'vt(c)' $why$from"
    check "RK31 a Direct Plot of a net the picked file lacks, and a difference with it. In the session that never ran both are refused in a sentence that names the picked file and stops (it went on to name Last run); the dialog's Last run row carries no file there, selecting it is refused, the pick stays, and the same Direct Plot says the same sentence. In the session that ran both sentences name Last run; selecting it ends the pick, and the same Direct Plot draws the net from the session's run (amplitude 1)" \
        $seen \
        [list [list [list $dp0] [list 0 [list $pd0]] [list {} 0 picked.raw] [list $dp0] NOTRACE] \
              [list [list $dp0$cure] [list 0 [list $pd0$cure]] [list tbrk311_ase.raw 1 {}] {} 1]]
    check "RK31 no background error" $::rk_bg {}
}
} else {
    puts "skip: RK1 RK2 RK3 RK4 RK5 RK6 RK7 RK8 RK9 RK10 RK11 RK12 RK13 RK14 RK15 RK16 RK17 RK18 RK19 RK20 RK21 RK22 RK23 RK24 RK25 RK26 RK27 RK28 RK31 need a display (no Tk on this arm)"
}

# =============================================================================
# RK29 -- THE PURE HALVES OF RK23 TO RK28 (both arms): which axes a strip takes
# from the view, the kept strip that gives its X window to a strip a plot
# adds, the question "another analysis", the one sentence of the line
# =============================================================================
group RK29 {
    set left {x1 0 x2 1e-8 y1 0 y2 1 ypos1 0 ypos2 2}
    set ymoved {x1 0 x2 1e-8 y1 -0.2 y2 1.4 ypos1 0 ypos2 2 dataset -1}
    set xmoved {x1 2e-9 x2 5e-9 y1 0 y2 1 ypos1 0 ypos2 2 dataset -1}
    set unmoved {x1 0 x2 1e-8 y1 0 y2 1 ypos1 0 ypos2 2 dataset -1}
    set tA [rk_tr v(a)]
    set tH [dict merge [rk_tr v(a)] {rawfile /r/tb.raw@held1 sim_type tran}]
    ## one strip on screen, auto on both axes, with the traces `tr`: its view
    ## record and its entry in the model about to be drawn
    proc rk29_view {cur left tr} { return [list [dict create x {{} {} 0} y {{} {} 0} tr $tr left $left cur $cur]] }
    proc rk29_sig {tr} { return [list [dict create x {{} {} 0} y {{} {} 0} tr $tr]] }
    check "RK29 view_entries, the strip as it was with its Y moved and its X not: Y is carried with what it was last fitted to, X is not (it is fitted again with its subwindow)" \
        [pcall wviewer::view_entries [rk29_view $ymoved $left [list $tA]] [rk29_sig [list $tA]]] \
        [list [dict create y1 -0.2 y2 1.4 ypos1 0 ypos2 2 dataset -1 left $left]]
    check "RK29 ...with its X moved: both axes are carried as shown, the Y nobody moved too" \
        [pcall wviewer::view_entries [rk29_view $xmoved $left [list $tA]] [rk29_sig [list $tA]]] \
        [list [dict replace $xmoved left $left]]
    ## a strip whose every trace is kept, through a load of new data
    set db {type tran x0 time cur {/r/tb.raw tran}}
    set ey [lindex [pcall wviewer::view_entries [wviewer::view_new_data [wviewer::view_mark_held [rk29_view $ymoved $left [list $tH]]] $db $db] [rk29_sig [list $tH]]] 0]
    set ex [lindex [pcall wviewer::view_entries [wviewer::view_new_data [wviewer::view_mark_held [rk29_view $xmoved $left [list $tH]]] $db $db] [rk29_sig [list $tH]]] 0]
    set en [lindex [pcall wviewer::view_entries [wviewer::view_new_data [wviewer::view_mark_held [rk29_view $unmoved $left [list $tH]]] $db $db] [rk29_sig [list $tH]]] 0]
    check "RK29 a strip whose every trace is kept, at a load of new data: with Y moved alone its entry carries Y and no X; with X moved it carries both, exactly (no test against the new sweep); with nothing moved it carries no axis" \
        [list [list [wviewer::dget $ey y1 -] [wviewer::dget $ey x1 -]] \
              [list [wviewer::dget $ex x1 -] [wviewer::dget $ex x2 -] [wviewer::dget $ex y2 -] [dict exists $ex xnew]] \
              [list [wviewer::dget $en x1 -] [wviewer::dget $en y1 -]]] \
        {{-0.2 -} {2e-9 5e-9 1 0} {- -}}
    ## the rebuild fits X to a run of 20 ns: what the record then says of X
    set fit {x1 0 x2 2e-8 y1 -0.2 y2 1.4 ypos1 0 ypos2 2}
    set rec [lindex [pcall wviewer::drawn_records [rk29_sig [list $tH]] [list $fit] [list $ey]] 0]
    check "RK29 ...and after the rebuild that fitted its X to 0..20n the strip's record holds that fit for X and the earlier one for Y: read again, Y alone counts as moved, so the next load fits X again" \
        [list [pcall wviewer::view_zoomed [dict merge $fit {dataset -1}] [wviewer::dget $rec left {}]] \
              [wviewer::dget [wviewer::dget $rec left {}] x2 -]] {y 2e-8}
    ## a subwindow of two strips: a kept, zoomed strip, and above it a strip a
    ## plot has just added, with the same net drawn from the result in view
    set tN [rk_tr v(a)]
    set sigs [concat [rk29_sig [list $tN]] [rk29_sig [list $tH]]]
    set live [concat [rk29_view $unmoved $left [list $tN]] [rk29_view $xmoved $left [list $tH]]]
    set before [rk29_view $xmoved $left [list $tH]]
    set xs [pcall wviewer::x_kept_resolve $sigs {/r/tb.raw tran}]
    check "RK29 view_within_x: the strip a plot adds above a kept, zoomed strip of the same net joins that strip's X window when the kept strip is read as a strip of the result in view (x_kept_resolve), and takes nothing else from it (no Y: the two are told apart by the traces as they are named); the kept strip carries X and Y" \
        [list [lmap e [pcall wviewer::view_within_x $live $before $sigs $xs {0 0} {0 1} {{0 1}}] {list [wviewer::dget $e x1 -] [wviewer::dget $e x2 -] [wviewer::dget $e y2 -]}] \
              [info args wviewer::view_within_x]] \
        [list {{2e-9 5e-9 -} {2e-9 5e-9 1}} {live view sigs xsigs old new runs skip nogive}]
    check "RK29 ...and compared as the strips are named (view_within, and a list of X strips that does not count the strips) the added strip joins nothing" \
        [list [lmap e [pcall wviewer::view_within $live $before $sigs {0 0} {0 1} {{0 1}}] {list [wviewer::dget $e x1 -] [wviewer::dget $e x2 -]}] \
              [lmap e [pcall wviewer::view_within_x $live $before $sigs [lrange $xs 0 0] {0 0} {0 1} {{0 1}}] {list [wviewer::dget $e x1 -] [wviewer::dget $e x2 -]}]] \
        [list {{- -} {2e-9 5e-9}} {{- -} {2e-9 5e-9}}]
    check "RK29 plot_other_type: a read brings another analysis than the data in view is of; not when both are one analysis, when the data in view is the result as it stands, when nothing is loaded, or when either analysis is not named" \
        [list [pcall wviewer::plot_other_type {/r/tb.raw tran} tran ac 0] [pcall wviewer::plot_other_type {/r/tb.raw tran} tran tran 0] \
              [pcall wviewer::plot_other_type {/r/tb.raw tran} tran ac 1] [pcall wviewer::plot_other_type {} tran ac 0] \
              [pcall wviewer::plot_other_type {/r/tb.raw tran} tran {} 0] [pcall wviewer::plot_other_type {/r/tb.raw tran} {} ac 0]] \
        {1 0 0 0 0 0}
    check "RK29 ...and where it says so, plot_keep_wanted keeps nothing" \
        [pcall wviewer::plot_keep_wanted {/r/tb.raw tran} tran ac 0] 0
    check "RK29 the line about a window the data does not reach is one sentence at every door: the viewer's words are ASE-L's, for one name, for several and for none" \
        [list [pcall wviewer::unseen_text {v(vb)}] [pcall wviewer::unseen_text {A C}] [pcall wviewer::unseen_text {}] \
              [expr {[pcall wviewer::unseen_text {A C}] eq [pcall ase::ui::plot_unseen_text {A C}]}]] \
        [list {v(vb) has no data in the window shown, press f in the viewer to fit.} \
              {A, C have no data in the window shown, press f in the viewer to fit.} {} 1]
    check "RK29 with no viewer to ask, nothing is let go, nothing is judged and nothing is said" \
        [list [pcall wviewer::kept_follow no_such_viewer ac] [pcall wviewer::load_other_release no_such_viewer /r/tb.raw ac] \
              [pcall wviewer::plot_unseen no_such_viewer {}] [pcall wviewer::unseen_after no_such_viewer [rk29_view $unmoved $left [list $tA]]] \
              [pcall wviewer::unseen_after no_such_viewer {}]] \
        [list 0 0 {} 0 0]
    ## the plot button's sentence (RK27): the words about the viewer are said
    ## unless the caller says the press changed what it shows
    set dflt -
    check "RK29 the plot button's sentence for a read that found nothing. Said of a press that moved nothing it says that the viewer shows what it showed; said of a press that had taken ASE-L's rows out it leaves those words out and keeps the cure, for the session's own file and for a picked one. The words are said unless the caller says otherwise" \
        [list [pcall ase::ui::lbl_plot_picked_unread /x/tb_ase.raw ac 0 1] [pcall ase::ui::lbl_plot_picked_unread /x/tb_ase.raw ac 0 0] \
              [pcall ase::ui::lbl_plot_picked_unread /x/picked.raw tran 1 1] [pcall ase::ui::lbl_plot_picked_unread /x/picked.raw tran 1 0] \
              [info args ase::ui::lbl_plot_picked_unread] [pcall info default ase::ui::lbl_plot_picked_unread same dflt] $dflt] \
        [list {ase: could not plot from tb_ase.raw: nothing was read as its ac analysis; the viewer shows what it showed. Run the simulation again, or pick a result in Results > Select.} \
              {ase: could not plot from tb_ase.raw: nothing was read as its ac analysis. Run the simulation again, or pick a result in Results > Select.} \
              {ase: could not plot from picked.raw, the file picked in Results > Select: nothing was read as its tran analysis; the viewer shows what it showed. Pick a result again in Results > Select.} \
              {ase: could not plot from picked.raw, the file picked in Results > Select: nothing was read as its tran analysis. Pick a result again in Results > Select.} \
              {path type picked same} 1 1]
}

# =============================================================================
# RK30 -- THE PURE HALVES OF THE LINE A PLOT SAYS WHEN THE WAVEFORMS LEFT ON AN
# EARLIER RUN FOLLOW ITS READ (both arms)
# =============================================================================
group RK30 {
    check "RK30 the line of a plot whose read brought another analysis than the waveforms left on an earlier run show: Ctrl-R's words, for one trace, for several, and none for no trace" \
        [list [pcall ase::ui::plot_follow_text {Direct Plot} 1] [pcall ase::ui::plot_follow_text {Auto Plot} 3] \
              [pcall ase::ui::plot_follow_text {Plot Difference} 0] [pcall ase::ui::plot_follow_text {Direct Plot} {}]] \
        [list {Direct Plot: the result read is of another analysis, so 1 trace kept on an earlier run shows it again.} \
              {Auto Plot: the result read is of another analysis, so 3 traces kept on an earlier run show it again.} {} {}]
    ## the viewer's note of how many it let go is handed out once
    set ::wviewer::followed(rk30_no_viewer) 2
    set ::rk_echoes {}
    set first [pcall ase::ui::plot_follow_say rk30_no_viewer {Direct Plot} 1]
    set again [pcall ase::ui::plot_follow_say rk30_no_viewer {Direct Plot} 1]
    check "RK30 the line is said once for a release: asked again there is nothing to say" \
        [list $first $again [lsearch -all -inline -glob $::rk_echoes {*another analysis*}] [info exists ::wviewer::followed(rk30_no_viewer)]] \
        [list 2 0 [list {Direct Plot: the result read is of another analysis, so 2 traces kept on an earlier run show it again.}] 0]
    set ::wviewer::followed(rk30_no_viewer) 2
    set ::rk_echoes {}
    set unread [pcall ase::ui::plot_follow_say rk30_no_viewer {Direct Plot} 0]
    check "RK30 ...and after a load that read nothing it is not said (the waveforms were put back on their run), and the note is taken all the same, so no later plot says it" \
        [list $unread [pcall wviewer::kept_followed rk30_no_viewer] [lsearch -all -inline -glob $::rk_echoes {*another analysis*}]] {0 0 {}}
    set ::wviewer::followed(rk30_no_viewer) 2
    check "RK30 a plot that asks whether to keep, or whether a run's read lets go, forgets what an earlier one let go" \
        [list [pcall wviewer::plot_keep rk30_no_viewer /r/none.raw tran] [info exists ::wviewer::followed(rk30_no_viewer)] \
              [set ::wviewer::followed(rk30_no_viewer) 2] [pcall wviewer::load_other_release rk30_no_viewer /r/none.raw tran] \
              [info exists ::wviewer::followed(rk30_no_viewer)]] {0 0 2 0 0}
    ## The check of the third round of repairs. A finished run's plot under
    ## Replace asks the viewer to keep what was plotted by hand (hold_manual
    ## with no kind), and that keep may note a release of its own: what an
    ## earlier plot let go is forgotten there too. The load's own keep of the
    ## versions of a waveform (kind 2) comes after such a note and before the
    ## line is said, and leaves it
    set ::wviewer::followed(rk30_no_viewer) {2 0}
    set k0 [list [pcall wviewer::hold_manual rk30_no_viewer /r/none.raw ac] [info exists ::wviewer::followed(rk30_no_viewer)]]
    set ::wviewer::followed(rk30_no_viewer) {2 0}
    set k2 [list [pcall wviewer::hold_manual rk30_no_viewer /r/none.raw ac {} 2] [info exists ::wviewer::followed(rk30_no_viewer)]]
    catch {unset ::wviewer::followed(rk30_no_viewer)}
    check "RK30 the keep of a finished run's plot under Replace forgets what an earlier plot let go, as the doors above do; the load's own keep of the versions leaves the note for the line that is still to be said" \
        [list $k0 $k2] {{0 0} {0 1}}
    ## THE VERSIONS. A waveform with versions left on two runs comes back as
    ## one trace when both follow a read, and the line says that a version
    ## went, as Ctrl-R does
    check "RK30 with later versions of a waveform taken out as the traces followed, the line says so in a second clause, for one version and for several; with none, and with a count that is no number, it is the line as above" \
        [list [pcall ase::ui::plot_follow_text {Direct Plot} 1 1] [pcall ase::ui::plot_follow_text {Auto Plot} 3 2] \
              [pcall ase::ui::plot_follow_text {Auto Plot} 3 0] [pcall ase::ui::plot_follow_text {Direct Plot} 1 {}] \
              [pcall ase::ui::plot_follow_text {Plot Difference} 0 2]] \
        [list {Direct Plot: the result read is of another analysis, so 1 trace kept on an earlier run shows it again; 1 later version of a waveform was taken out.} \
              {Auto Plot: the result read is of another analysis, so 3 traces kept on an earlier run show it again; 2 later versions of waveforms were taken out.} \
              {Auto Plot: the result read is of another analysis, so 3 traces kept on an earlier run show it again.} \
              {Direct Plot: the result read is of another analysis, so 1 trace kept on an earlier run shows it again.} {}]
    ## the viewer's note is then a pair: the traces that follow, and the later
    ## versions that went with them
    set ::wviewer::followed(rk30_no_viewer) {1 1}
    set gone -
    set n [pcall wviewer::kept_followed rk30_no_viewer gone]
    set gone2 -
    set n2 [pcall wviewer::kept_followed rk30_no_viewer gone2]
    set ::wviewer::followed(rk30_no_viewer) 2
    set gone3 -
    set n3 [pcall wviewer::kept_followed rk30_no_viewer gone3]
    check "RK30 the viewer's note of a release is a pair, the traces that follow and the later versions that went with them: handed out once, the versions in the variable the caller names; asked again both are 0; a note of the traces alone gives no version" \
        [list $n $gone $n2 $gone2 $n3 $gone3 [info exists ::wviewer::followed(rk30_no_viewer)]] {1 1 0 0 2 0 0}
    set ::wviewer::followed(rk30_no_viewer) {1 1}
    set ::rk_echoes {}
    set first [pcall ase::ui::plot_follow_say rk30_no_viewer {Auto Plot} 1]
    set again [pcall ase::ui::plot_follow_say rk30_no_viewer {Auto Plot} 1]
    check "RK30 ...and the line a plot says of that note names both, once" \
        [list $first $again [lsearch -all -inline -glob $::rk_echoes {*another analysis*}]] \
        [list 1 0 [list {Auto Plot: the result read is of another analysis, so 1 trace kept on an earlier run shows it again; 1 later version of a waveform was taken out.}]]
    ## WHICH TRACES THE LINE COUNTS: the kept traces that stay on screen once
    ## every pin is off, not every kept trace. Two versions of row A in one
    ## strip, marked as Alt-Shift-P marks them and each kept on its run, beside
    ## a hand trace kept on the first run and one that follows the data in view
    set v1 [dict merge [rk_tr v(a) 1] {rawfile /r/tb.raw@held1 sim_type tran ovl 1}]
    set v2 [dict merge [rk_tr v(a) 1] {ovl 1 ogen 1 shade +40 rawfile /r/tb.raw@held2 sim_type tran}]
    set hb [dict merge [rk_tr v(b)] {rawfile /r/tb.raw@held1 sim_type tran}]
    set gs [list [rk_strip [list $hb [rk_tr v(c)]]] [rk_strip [list $v1 $v2] auto 1 own 1]]
    check "RK30 held_stay, the count the line carries: of three kept traces, two of them the versions of one waveform in one strip, two stay (the later version goes once both show one result) where held_count counts three; of the versions alone one stays of two; a strip with no version keeps its kept trace; with nothing kept, and with no strip, none stays" \
        [list [pcall wviewer::held_stay $gs] [pcall wviewer::held_count $gs] [pcall wviewer::held_stay [lrange $gs 1 1]] [pcall wviewer::held_count [lrange $gs 1 1]] \
              [pcall wviewer::held_stay [lrange $gs 0 0]] [pcall wviewer::held_stay [list [rk_strip [list [rk_tr v(c)]]]]] [pcall wviewer::held_stay {}]] \
        {2 3 1 2 1 0 0}
}

# =============================================================================
# RK32 -- THE PURE HALVES OF RK31, AND THE CLICK ON A DEVICE PIN (both arms).
# The words a refusal gains under a file picked by path, the question whether
# the session has a Last run to select, and the Direct Plot click on a device
# pin whose current the picked file lacks: no viewer is needed for any of them.
# =============================================================================
group RK32 {
    check "RK32 the words a refusal gains under a file picked by path: with a run of the session's own to select they name the file and the cure; without one they name the file and stop; the cure is named unless the caller says there is no run" \
        [list [pcall ase::ui::lbl_plot_picked_from /x/picked.raw 1] [pcall ase::ui::lbl_plot_picked_from /x/picked.raw 0] \
              [pcall ase::ui::lbl_plot_picked_from /x/picked.raw] [info args ase::ui::lbl_plot_picked_from]] \
        [list {; it was read from picked.raw, the file picked in Results > Select: select Last run in Results > Select to plot from the session's run} \
              {; it was read from picked.raw, the file picked in Results > Select} \
              {; it was read from picked.raw, the file picked in Results > Select: select Last run in Results > Select to plot from the session's run} \
              {path lastrun}]
    set there {}
    set clicks {}
    foreach ran {0 1} {
        set key [rk_session rk32$ran tbrk32$ran {{name A expr v(a) save 1 plot 1}} 1.0]
        ## a session that never ran has no results file of its own
        if {!$ran} { file delete -force $::rk_raw }
        set row [lindex [pcall ase::ui::rsel_saved_rows $key] 0]
        lappend there [list [pcall ase::has_results $key] [wviewer::dget $row kind -] [file tail [wviewer::dget $row path {}]] \
                            [pcall ase::ui::plot_lastrun_there $key]]
        set picked [file join [file dirname $::rk_raw] picked.raw]
        rk_tran_noc $picked 10e-9 5.0
        pcall ase::ui::rsel_arm $key $picked tran path
        set r [pcall ase::ui::rsel_commit $key]
        set ::rk_echoes {}
        lappend clicks [list $r [file tail [pcall ase::ui::plot_picked $key]] [rk_pinclick $key] \
                             [lsearch -all -inline -glob $::rk_echoes {ase: terminal current*}]]
        catch {ase::session_close $key}
    }
    catch {xschem raw clear}
    check "RK32 plot_lastrun_there says whether Results > Select has a Last run to select: in a session that never ran the dialog's Last run row carries no file and the answer is 0; in one that ran the row carries the session's results file and the answer is 1" \
        $there [list {0 lastrun {} 0} {1 lastrun tbrk321_ase.raw 1}]
    check "RK32 a Direct Plot click on a device pin whose current the file picked by path lacks: nothing is queued and the click names the picked file. In a session that never ran it says to pick the current under Outputs and run (it said to select Last run, which that session does not have); in one that ran it names Last run" \
        $clicks \
        [list [list 1 picked.raw {{} {}} [list {ase: terminal current 'i(r9:n1)' is not in picked.raw, the file picked in Results > Select — pick it under Outputs > To Be Saved > Select On Design and run}]] \
              [list 1 picked.raw {{} {}} [list {ase: terminal current 'i(r9:n1)' is not in picked.raw, the file picked in Results > Select: select Last run in Results > Select to plot from the session's run}]]]
}

catch {test_scratch_drop $scratch}
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
