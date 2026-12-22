# tests/headless/test_wave_overlay_latest_1780.tcl -- Alt-Shift-P in the
# Waveform Viewer draws the result in view beside what each waveform shows,
# and Results > Select plots nothing (issue 1780).
#
# The user (2026-11-26): "add support for Alt-Shift-P in Waveform Viewer which
# will plot the latest waveforms from currently loaded [result] ... in OVERLAY
# mode ... Overlay means that, in each strip, the new version of the waveform
# will be plotted in a slightly different color." Asked: pressed again after
# another run, every version stays; only the waveforms shown get a version;
# and "Selecting a simulation result using Results > Select should NOT
# automatically plot waveforms ... Alt-Shift-P then overlays the saved result
# on it, and Ctrl-R replaces with it".
#
# Issue    doc/claude/issues/1780-*.md
# Spec     doc/claude/specs/waveform_viewer.md, "Overlay Latest"
# Code     src/wave_viewer.tcl wviewer::overlay_latest, ovl_versions, ovl_tidy,
#          select_keep_pre, select_keep_post, plot_keep, plot_keep_wanted,
#          graph_props; src/ase_window.tcl ase::ui::rsel_commit,
#          ase::ui::dp_finish, ase::ui::pd_finish; src/draw.c draw_graph();
#          src/xinit.c graph_shade()
# Fixture  a transient raw written here (ov_tran): v(a) rises 0..amp, v(b)
#          falls amp..0. A "run" is the file written again with another amp
#          and a later time, so v(b)'s first point says which run a trace
#          shows.
#
# Bands (both arms)
#   OP1  the shades: the default list, an rc list, a list that is no list
#   OP2  a trace's shade rides its colour token on the strip, and only then
#   OP3  which waveforms get a later version (wviewer::ovl_versions)
#   OP4  the later versions go when every version shows the same data
#        (wviewer::ovl_tidy), and what is saved holds none
#   OP5  the ending of a kept waveform's legend name: hours and minutes, the
#        seconds between two that would read the same or by the setting
#        `wviewer_legend_seconds`, a saved result's name, a file's name
# Bands (display arm only)
#   OV1  the key and the menu entry
#   OV2  after a run that plotted nothing: a real Alt-Shift-P adds the new run
#        beside the old one in every strip, in a shade
#   OV3  pressed again with nothing new: a small window says so, nothing
#        changes, nothing is logged
#   OV4  another run and the key again: three versions
#   OV5  the screen: the later version is painted in the shade
#   OV6  `u` takes the versions of the last press out
#   OV7  Ctrl-R goes back to one version of each, in its own colour
#   OV8  after a finished run that plotted: ASE-L's row is on the run, the
#        trace made by hand gets the version; with nothing left to add the
#        window names ASE-L's menu entry
#   OV9  ASE-L's plot button after an overlay: one version of each
#   OV10 Results > Select plots nothing; Alt-Shift-P then overlays the saved
#        result; Ctrl-R replaces with it
#   OV11 selecting the result the plots show again takes the pins off
#   OV12 another analysis, a live run, no result, no waveform, no window
#   OV13 a zoom is kept; an expression gets its version; a net the result
#        lacks is left
#   OV14 a second tab gets its versions too; a saved state holds one version
#   OV15 the doors that read a file into the viewer by hand: the key knows
#        what they read
#   OV16 a trace highlight and the bold trace follow their trace when a later
#        version before it goes
#   OV17 another file with the result's time and size is not the result
# The rows of the review (the issue file's section "The review")
#   OV18 back and forth between a saved result and the last run adds no
#        duplicate, and no copy of a result is left in memory
#   OV19 a file picked by path in the dialog is what the keys read
#   OV20 the analysis the waveforms show decides how the result is read
#   OV21 a later version left alone is an ordinary trace again; a pasted one;
#        a finished run of another analysis
#   OV22 a Direct Plot after another run leaves every waveform on its data; a
#        load that keeps the versions alone (wviewer::attach_raw, as a
#        finished run's plot under Append loads) leaves the versions on their
#        data, and a waveform with one version follows it
#   OV23 the legend cue after a failed read; the read-out and the Delete
#        dialog; a press that only read; the undo point; the scripting door
#   OV24 a colour with no room towards white or black
#   OV25 what the small window blames; its keyboard; a trace with no data at
#        a select
# The rows of the second review
#   OP6  what the dialog chose last: while it is the session's selection
#   OV26 `u` after a select round trip; the dialog's Loaded list; the Signal
#        Browser; the viewer's Location bar after a select
#   OV27 Ctrl-R, the key and the plot button read one analysis; a window that
#        shows two; a saved result of another analysis
#   OV28 a version in a tab that is not shown at a finished run; who is blamed
#        after a Direct Plot; a saved copy of the kept run
# The user's ruling of 2026-11-26 on the builder's fifth choice: a Direct Plot
# after another run leaves the waveforms where they are
#   OP8  (both arms) whether a plot sent from the schematic keeps the
#        waveforms before it reads (wviewer::plot_keep_wanted)
#   OV30 the user's own scenario: OUT and IN from run 1, Auto Plot off, run 2,
#        a Direct Plot of VB; `u` and `U`; Alt-Shift-P; Ctrl-R; the viewer on
#        the latest run already, after a select of the last run too; an empty
#        viewer; a read that finds nothing; another analysis; no run yet, with
#        nothing loaded and with a file loaded by hand; the difference of two
#        nets (ase::ui::pd_finish)
#   OV31 the same by the real gesture: src/cadence_style_rc's Ctrl-4 on the
#        design canvas, a real click on a wire, ESC; a real `u` on the viewer.
#        Last, for the profile it sources stays sourced
# The rows of the review of the fifth choice
#   OP9  (both arms) the analysis a read brings (wviewer::plot_read_type); the
#        X of a kept strip (wviewer::x_kept_resolve); a kept strip's view at
#        new data (wviewer::view_new_data); the undo steps pinned as the model
#        (wviewer::hist_pin_stack)
#   OV32 a fresh strip joins the zoom the kept strips show, whose Y does not
#        move, at that plot or at any later load (Open 7 as ruled: a load by
#        another door, a Direct Plot that finds nothing to keep); a re-run
#        whose file has the time and size of the run before it
#        (ase::ui::run_after_read), for a Direct Plot and a difference; two
#        `u` past the keep, a load, two `U`; a session that names no analysis;
#        Alt-Shift-P where a strip gets no version: it keeps X and Y
# The rows of the repairs made when the fifth choice was brought into this tree
#   OP9  (both arms, further checks) a step pinned to a kept copy that is
#        gone (wviewer::hist_pin_stack's `loaded`); a results path the node
#        grammar cannot carry (wviewer::x_kept_resolve)
#   OV33 `u` past a second keep, with a reload between the two and with none;
#        a results directory with a space in its name; a load made by hand,
#        which is not timed; the records a closed window and a closed session
#        leave; two differences that take one vector name
# The user's ruling on Open 5: `u` brings a waveform back on the run it showed,
# whichever gesture left it there
#   OP10 (both arms) the procs that read and rewrite the undo steps of every
#        tab (wviewer::hist_stacks, hist_vecs, hist_dbs, hist_rewrite_stack,
#        hist_rewrite), which of the history's kept copies a load keeps
#        (wviewer::hist_keep), and the pin's signature
#   OV34 `u` past Alt-Shift-P; `u` after Results > Select of a saved result,
#        and after going back to the last run; a Direct Plot, Alt-Shift-P and a
#        difference that find every waveform on screen kept already, where a
#        deleted net comes back on its run; the same after a Ctrl-R in one
#        window; Ctrl-R and ASE-L's plot button let the kept runs go; a select
#        by path with every waveform kept, and of a file that lacks a net; the
#        step that holds the waveform frozen with a tab that is not shown, at
#        a Direct Plot and at a select and back; a window closed between a
#        release and its settle
# The user's ruling on the ending of a legend name
#   OV35 on the strips: one earlier run, two of one minute, a version deleted
#        and brought back by `u`, two of different minutes, the setting; a
#        file loaded by hand, two kept states of it, one written in the
#        second of the session's own run, one picked by path in the session's
#        run directory
# The user's rulings on what a plot sent from the schematic says and undoes
#   OP11 (both arms) whether a sweep lies outside a window
#        (wviewer::x_outside); the traces a plot added
#        (wviewer::traces_added); the waveforms left on an earlier result and
#        the words for what they are left on (wviewer::held_waves); the two
#        sentences (ase::ui::plot_stay_text, ase::ui::plot_unseen_text)
#   OV37 every Direct Plot and every difference of two nets is one `u`: with
#        nothing kept, as the first thing done in a viewer, a batch, a plot
#        that changed nothing (the redo side stays), a plot that found every
#        waveform kept already; a trace made bold before the plot is bold
#        after `u`; the CIW line that says how many waveforms stay on which
#        run, with the endings the legend shows, counting a waveform with two
#        versions once and the waveforms of a tab that is not shown, and not
#        said when no new run was read; the CIW line that names a picked net
#        with no data in the window its strip shows, on a linear and on a
#        logarithmic X, and `f` fits
# The user's ruling on the file picked by path: the plot button reads it
#   OP6  (both arms, further checks) which file the plot button reads in place
#        of the session's own (ase::ui::plot_picked); what it says when that
#        file is gone, and when the session's own run failed
#   OV36 a file picked by path in Results > Select, then the plot button: the
#        rows and the nets plotted by hand show the file, a row the file lacks
#        is empty, the Values stay the session's own run's and the CIW says
#        so; Alt-Shift-P after it; the session's own run failed, or never
#        made; the file deleted, and written again; the next run; the
#        session's own file picked from the loaded list; a finished run's
#        plot; no row ticked; a run with a digital database; a saved result's
#        file given as a path; a file of another analysis
# The rows of the review of those rulings (four repairs, 2026-11-27)
#   OP5  (further checks) a file's name as the legend ends with it
#        (wviewer::file_end); the session's own run told by the path it writes
#        (wviewer::own_result); a kept name numbered over every window
#        (wviewer::held_number)
#   OP6  (further checks) which file a Direct Plot and a difference read under
#        a pick (ase::ui::plot_picked_as); whether the two keys read what the
#        plot read (ase::ui::plot_keys_read)
#   OP10 (further checks) the pin by the kind of a keep
#        (wviewer::hist_pin_kind); the runs the history alone keeps loaded
#        (wviewer::hist_keep's bound, wviewer::hist_let)
#   OV32 (f) (g) Alt-Shift-P into a window the result in view does not reach
#        says so and names the key that fits; it names the versions it added
#        and no waveform that was in that window before it
#   OV34 (k) to (t) `u` after Results > Select where the earlier data lacks a
#        waveform; a select and back lets the history's copy of the result in
#        view go; a finished run's plot pins the history; the history alone
#        keeps two runs loaded; the Signal Browser after a copy is let go
#   OV36 (further checks) a Direct Plot and a difference under a pick read the
#        picked file, and the CIW line names the two keys only when they read
#        it too; a session that never ran; the picked file written again
#        without its analysis; a run's digital waveforms under a pick
#   OV38 the ending of a legend name: the session's own run when its results
#        file is off disk at the keep; an earlier state of a file beside the
#        newer state in view; one mixed-signal run is one run; the heading of
#        the right-button menu; two sessions on one results file
# The rows of the second review (three repairs, 2026-11-27)
#   OP5  (further checks) a name that ends in a time gains its seconds beside
#        any other kept run on screen, a name that ends in a file name only
#        beside another state of that file (wviewer::held_tell); a digital
#        result takes the time of the results file it was read with
#        (wviewer::run_when); whose a result is, as noted at its read
#        (wviewer::own_result, wviewer::read_noted)
#   OP6  (further checks) the sentences of a plot under a pick: the run's
#        digital waveforms, a file that gave nothing, a net the picked file
#        lacks. (The line when kept waveforms follow a read of another
#        analysis is not one of them: its rows of that review are RK28 and
#        RK30 of tests/headless/test_ase_replace_keeps_1765.tcl, and in this
#        suite OV36 held only that it is not said for a kept digital
#        waveform)
#   OP10 (further checks) the history's bound orders by when a copy was kept
#        last (wviewer::hist_newest, wviewer::held_order)
#   OV26 (further checks) a select and back in a run directory with a space
#   OV34 (u) to (z) the release in a run directory with a space; a kept copy of
#        the digital result in the state just read; the bound by the last
#        keep; a waveform deleted before a finished run's plot comes back on
#        its run; Alt-Shift-P in a run directory with a space
#   OV36 (further checks) a picked file of another analysis under a Direct
#        Plot and a difference; the release and the expression waveforms after
#        a load that read; a file on disk that gave nothing; a click on a
#        device pin under a pick
#   OV38 (l) to (s) two runs of one minute shown by an analog and a digital
#        waveform; one run is one run when its results file is not in view; a
#        run directory changed between two runs; two files of one name
# The rows of the check of the third round (driver's repairs, 2026-11-27)
#   OP5  (further check) the session's answer of today alone, whatever a load
#        noted (wviewer::own_today)
#   OP6  (further checks) how many kept traces stay once the pins are off
#        (wviewer::held_stay); the note of how many followed a read, with the
#        later versions taken out (wviewer::kept_followed), the line that says
#        both (ase::ui::plot_follow_text) and its sayer; what a refusal gains
#        under a pick with and without a Last run to select
#        (ase::ui::lbl_plot_picked_from, ase::ui::plot_lastrun_there); the
#        sentence of a file that gave nothing, after a press that left the
#        viewer as it was and after one that took rows out
#        (ase::ui::lbl_plot_picked_unread)
#   OP10 (further checks) the history's stacks without the redo stack of the
#        tab shown (wviewer::hist_stacks_of), and its vectors read in the
#        stacks handed in (wviewer::hist_vecs_in)
#   OV30 (its last rows, unchanged) a row Results > Select noted is left
#        standing over a file written again with another analysis alone: a
#        Direct Plot reads what the session plots, not the row
#   OV34 (y) a net plotted by hand and taken out with `u` before a finished
#        run's plot under Replace: nothing is kept for the step that plot
#        throws away, and a net deleted before it still comes back on its run;
#        (z) the label of a database kept on a saved result, in a plain run
#        directory and in one with a space
#   OV36 (further checks) a saved result of another analysis selected, then a
#        Direct Plot; the last run's AC row selected at a result that holds the
#        transient too, where a Direct Plot stays on the transient; the control
#        with a saved result of the same analysis; in a session that never
#        ran, a refusal under a pick and the click on a device pin name no
#        Last run to select; the plot button with no row ticked does not say
#        the viewer shows what it showed
#   OV38 (o) the run directory changed between two runs, then a Direct Plot
#        and a difference of two nets
#   and, from the review of the driver's repairs: OV34 (y) into an empty
#        viewer, where the run's plot takes no step and `U` brings the net back
#        on its run; (z) a kept saved result whose folder has gone from the
#        disk; OV36 a file of another analysis inside a saved result's folder,
#        then a Direct Plot; a finished run of the analysis the kept waveforms
#        show, with a result of another analysis in view, says no line
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_wave_overlay_latest_1780
#   tests/headless/run_suites.sh test_wave_overlay_latest_1780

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
set scratch [test_scratch wave_overlay_1780]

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

## every sentence the viewer and ASE-L say, and every viewer log line
set ::ov_said {}
rename ::ase::echo ::ov_echo_orig
proc ::ase::echo {msg args} { lappend ::ov_said $msg ; return [::ov_echo_orig $msg {*}$args] }
rename ::wviewer::echo ::wviewer::ov_wecho_orig
proc ::wviewer::echo {msg {tag {}}} { lappend ::ov_said $msg ; return [::wviewer::ov_wecho_orig $msg $tag] }
set ::ov_logged {}
rename ::wviewer::log_action ::wviewer::ov_log_orig
proc ::wviewer::log_action {line} { lappend ::ov_logged $line ; return [::wviewer::ov_log_orig $line] }

proc ov_tran {path tend amp {np 41} {extra 0}} {
    set f [open $path w]
    fconfigure $f -translation binary
    set nv [expr {3 + ($extra ? 1 : 0)}]
    set hdr "Title: ov fixture\nDate: Thu Nov 26 00:00:00  2026\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: $nv\nNo. Points: $np\nVariables:\n\t0\ttime\ttime\n\t1\tv(a)\tvoltage\n\t2\tv(b)\tvoltage\n"
    if {$extra} { append hdr "\t3\tv(c)\tvoltage\n" }
    append hdr "Binary:\n"
    puts -nonewline $f $hdr
    for {set i 0} {$i < $np} {incr i} {
        set t [expr {$tend * $i / ($np - 1.0)}]
        set a [expr {$amp * $i / ($np - 1.0)}]
        set row [list $t $a [expr {$amp - $a}]]
        if {$extra} { lappend row [expr {0.5 * $amp}] }
        puts -nonewline $f [binary format q$nv $row]
    }
    close $f
}
proc ov_ac {path {np 21}} {
    set f [open $path w]
    fconfigure $f -translation binary
    puts -nonewline $f "Title: ov fixture\nDate: Thu Nov 26 00:00:00  2026\nPlotname: AC Analysis\nFlags: complex\nNo. Variables: 3\nNo. Points: $np\nVariables:\n\t0\tfrequency\tfrequency\n\t1\tv(a)\tvoltage\n\t2\tv(b)\tvoltage\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set fr [expr {pow(10.0, 6.0 * $i / ($np - 1.0))}]
        set m [expr {1.0 / (1.0 + $i)}]
        puts -nonewline $f [binary format q6 [list $fr 0.0 $m 0.0 [expr {2 * $m}] 0.0]]
    }
    close $f
}
proc ov_session {sub cell outs amp {an {}} {extra 0}} {
    if {$an eq {}} {
        set an {{type op enabled 1} {type dc enabled 0} {type ac enabled 0} {type tran enabled 1 stop 10n step 100p}}
    }
    set d [file join $::scratch $sub]
    file delete -force $d
    file mkdir $d
    set ::ov_raw [file join $d ${cell}_ase.raw]
    if {$amp ne {}} { ov_tran $::ov_raw 10e-9 $amp 41 $extra }
    set sf [file join $d s.state]
    set f [open $sf w]
    puts $f "version 1"
    puts $f "simulator ngspice"
    puts $f "design {lib ov cell $cell view schematic}"
    puts $f "rundir [list $d]"
    puts $f "temperature 27"
    puts $f "analyses [list $an]"
    puts $f "outputs [list $outs]"
    close $f
    set key ov/$cell/$sub
    catch {ase::session_close $key}
    ase::session_open $key $sf
    return $key
}
## the file written again: another amplitude, a later time
proc ov_rerun {amp dt {extra 0}} {
    file stat $::ov_raw a0
    ov_tran $::ov_raw 10e-9 $amp 41 $extra
    file mtime $::ov_raw [expr {$a0(mtime) + $dt}]
    return [expr {[file mtime $::ov_raw] != $a0(mtime)}]
}
proc ov_read {path} {
    set f [open $path r]
    set d [read $f]
    close $f
    return $d
}
## a trace dict of the model, by its fields
proc tr {vec args} { return [dict create expr $vec name {} vec $vec color 4 {*}$args] }
proc strip {args} { return [dict create traces $args] }
## the fields of every trace of strips `gs` that the overlay is about
proc ov_marks {gs} {
    lmap G $gs {
        lmap t [wviewer::dget $G traces {}] {
            list [wviewer::dget $t vec {}] [wviewer::dget $t rawfile {}] [wviewer::dget $t ovl {}] \
                 [wviewer::dget $t ogen {}] [wviewer::dget $t shade {}]
        }
    }
}

# =============================================================================
# OP1 -- THE SHADES
# =============================================================================
group OP1 {
    catch {unset ::wviewer_overlay_shades}
    check "OP1 with no rc line: the first later version 40 towards white, the next 35 towards black, then 65 and 60" \
        [pcall wviewer::overlay_shades] {40 -35 65 -60}
    check "OP1 ...as the tokens a trace carries; past the end the list starts again; version 0 has none" \
        [lmap g {1 2 3 4 5 0} {pcall wviewer::overlay_shade $g}] {+40 -35 +65 -60 +40 {}}
    set ::wviewer_overlay_shades {25 -50}
    check "OP1 an rc list is read" [list [pcall wviewer::overlay_shades] [pcall wviewer::overlay_shade 2] [pcall wviewer::overlay_shade 3]] \
        {{25 -50} -50 +25}
    foreach {what bad} {{a word} {40 lighter} {a zero} {40 0} {a percent past 95} {40 96} {an empty list} {} {a fraction} {40 12.5} {an open brace} "\{40"} {
        set ::wviewer_overlay_shades $bad
        check "OP1 a list with $what reads as the default" [pcall wviewer::overlay_shades] {40 -35 65 -60}
    }
    set ::wviewer_overlay_shades {+30 -9}
    check "OP1 a sign and a single digit are read" [pcall wviewer::overlay_shades] {30 -9}
    catch {unset ::wviewer_overlay_shades}
    check "OP1 the default the viewer declares is the one the reader falls back to" \
        [regexp {\nset_ne wviewer_overlay_shades \{40 -35 65 -60\}\n} [ov_read [file join $repo src wave_viewer.tcl]]] 1
}

# =============================================================================
# OP2 -- THE SHADE RIDES THE COLOUR TOKEN
# =============================================================================
proc ov_color_prop {G} {
    if {![regexp {color="([^"]*)"} [wviewer::graph_props $G] -> c]} {
        if {![regexp {color=(\S+)} [wviewer::graph_props $G] -> c]} { return NOCOLOR }
    }
    return $c
}
group OP2 {
    set plainG [strip [tr v(a)] [tr v(b) color 5]]
    check "OP2 traces without a shade: the colour token is the layer alone" [ov_color_prop $plainG] {4 5}
    set G [strip [tr v(a)] [tr v(a) color 4 shade +40 ovl 1 ogen 1] [tr v(b) color 5 shade -35 ovl 2 ogen 1]]
    check "OP2 a shade follows its trace's layer in the same token" [ov_color_prop $G] {4 4+40 5-35}
    foreach {what s} {{no sign} 40 {three digits} +400 {a word} light {a zero} +0 {a blank} { }} {
        check "OP2 a shade with $what is not written: the layer alone" \
            [ov_color_prop [strip [tr v(a) shade $s]]] 4
    }
    check "OP2 the marks ovl and ogen change nothing on the strip" \
        [expr {[wviewer::graph_props [strip [tr v(a) ovl 3 ogen 2]]] eq [wviewer::graph_props [strip [tr v(a)]]]}] 1
}

# =============================================================================
# OP3 -- WHICH WAVEFORMS GET A LATER VERSION
# =============================================================================
proc ov_run {info gs} {
    array unset ::wviewer::ovldone
    array set ::wviewer::ovldone {added 0 same 0 other 0 absent 0}
    set out [wviewer::ovl_versions $info $gs]
    set c [list $::wviewer::ovldone(added) $::wviewer::ovldone(same) $::wviewer::ovldone(other) $::wviewer::ovldone(absent)]
    array unset ::wviewer::ovldone
    return [list $out $c]
}
group OP3 {
    set R /x/r.raw
    set K1 [wviewer::held_name $R 1]
    set K2 [wviewer::held_name $R 2]
    set info [dict create cur [list $R tran] loaded [dict create [list $R tran] 0 [list $K1 tran] 1 [list $K2 tran] 2] \
                stamps [dict create [list $R tran] {200 10} [list $K1 tran] {100 10} [list $K2 tran] {150 10}] \
                have {v(a) v(b)} maxid 0 shades {40 -35}]
    ## a first press: both traces are kept on the earlier run
    set gs [list [strip [tr v(a) rawfile $K1 sim_type tran] [tr v(b) color 5 rawfile $K1 sim_type tran]]]
    lassign [ov_run $info $gs] out c
    check "OP3 two waveforms kept on an earlier run: each gets one later version, appended, on the result, in the first shade and its own layer; the first traces take a family mark and stay where they are" \
        [list $c [ov_marks $out] [lmap t [dict get [lindex $out 0] traces] {dict get $t color}]] \
        [list {2 0 0 0} [list [list [list v(a) $K1 1 {} {}] [list v(b) $K1 2 {} {}] {v(a) {} 1 1 +40} {v(b) {} 2 1 +40}]] {4 5 4 5}]
    ## a second press after another run: the first later versions are kept on run 2
    set gs2 [list [strip [tr v(a) rawfile $K1 sim_type tran ovl 1] [tr v(a) rawfile $K2 sim_type tran ovl 1 ogen 1 shade +40]]]
    lassign [ov_run [dict replace $info maxid 1] $gs2] out c
    check "OP3 a waveform with two versions, the later one kept: a third, in the second shade; the two earlier ones as they were" \
        [list $c [ov_marks $out]] \
        [list {1 0 0 0} [list [list [list v(a) $K1 1 {} {}] [list v(a) $K2 1 1 +40] {v(a) {} 1 2 -35}]]]
    ## nothing to add: the latest version follows the result already
    set gs3 [list [strip [tr v(a) rawfile $K1 sim_type tran ovl 1] [tr v(a) ovl 1 ogen 1 shade +40] [tr v(b) color 5]]]
    lassign [ov_run $info $gs3] out c
    check "OP3 a waveform whose latest version follows the result, and a trace that follows it: nothing is added and the strips are the ones handed in" \
        [list $c [expr {$out eq $gs3}]] {{0 0 0 0} 1}
    ## D1 of the review: an EARLIER version follows the result, the later one is kept
    set gs3b [list [strip [tr v(a) ovl 1] [tr v(a) rawfile $K2 sim_type tran ovl 1 ogen 1 shade +40]]]
    lassign [ov_run $info $gs3b] out c
    check "OP3 a waveform whose FIRST trace follows the result while its later version is kept (a select went back to the data the first trace showed): nothing is added" \
        [list $c [expr {$out eq $gs3b}]] {{0 0 0 0} 1}
    ## every version kept, an earlier one on the very data that is loaded again
    set infoS2 [dict replace $info stamps [dict create [list $R tran] {100 10} [list $K1 tran] {100 10} [list $K2 tran] {150 10}]]
    lassign [ov_run $infoS2 $gs2] out c
    check "OP3 every version kept, the FIRST one on the very data that is loaded again: its pin comes off and nothing is added" \
        [list $c [ov_marks $out]] [list {0 1 0 0} [list [list {v(a) {} 1 {} {}} [list v(a) $K2 1 1 +40]]]]
    ## the same data: the pin comes off
    set infoS [dict replace $info stamps [dict create [list $R tran] {100 10} [list $K1 tran] {100 10}]]
    lassign [ov_run $infoS $gs] out c
    check "OP3 traces kept on the very data that is loaded again under its name: the pins come off, nothing is added" \
        [list $c [ov_marks $out]] [list {0 2 0 0} [list [list {v(a) {} {} {} {}} {v(b) {} {} {} {}}]]]
    lassign [ov_run [dict replace $info stamps {}] $gs] out c
    check "OP3 with nothing known of either data they count as different: a version each" [lindex $c 0] 2
    ## another analysis, and a net the result lacks
    set gsO [list [strip [tr v(a) rawfile $K1 sim_type ac] [tr v(c) rawfile $K1 sim_type tran] [tr v(b) color 5 rawfile $K1 sim_type tran]]]
    lassign [ov_run $info $gsO] out c
    check "OP3 a trace kept on another analysis and one of a net the result lacks are left as they are, and counted; the third gets its version" \
        [list $c [ov_marks $out]] \
        [list {1 0 1 1} [list [list [list v(a) $K1 {} {} {}] [list v(c) $K1 {} {} {}] [list v(b) $K1 1 {} {}] {v(b) {} 1 1 +40}]]]
    ## an expression is computed by the load, so it is not held to the vector list
    set gsE [list [strip [dict create expr {v(a) v(b) -} name diff vec expr1 color 4 rawfile $K1 sim_type tran]]]
    lassign [ov_run $info $gsE] out c
    check "OP3 an expression whose vector the result does not hold yet gets its version all the same" \
        [list $c [lindex [ov_marks $out] 0 1]] [list {1 0 0 0} {expr1 {} 1 1 +40}]
    ## a trace that named a file of its own (a digital database)
    set V /x/d.vcd
    set KV [wviewer::held_name $V 3 1]
    set infoV [dict replace $info loaded [dict create [list $R tran] 0 [list $KV vcd] 1 [list $V vcd] 2] \
                 stamps [dict create [list $KV vcd] {100 5} [list $V vcd] {200 5}]]
    set gsV [list [strip [tr TOP.q rawfile $KV sim_type vcd]]]
    lassign [ov_run $infoV $gsV] out c
    check "OP3 a trace of a file of its own, kept: its later version names that file again" \
        [list $c [ov_marks $out]] [list {1 0 0 0} [list [list [list TOP.q $KV 1 {} {}] [list TOP.q $V 1 1 +40]]]]
    lassign [ov_run [dict replace $infoV loaded [dict create [list $R tran] 0 [list $KV vcd] 1]] $gsV] out c
    check "OP3 ...and none when that file is not loaded any more" [list $c [expr {$out eq $gsV}]] {{0 0 0 0} 1}
    ## ASE-L's own trace keeps its mark on the version
    set gsB [list [strip [tr v(a) rawfile $K1 sim_type tran byase 1]]]
    lassign [ov_run $info $gsB] out c
    check "OP3 the version of a trace of ASE-L's is ASE-L's too" \
        [lmap t [dict get [lindex $out 0] traces] {wviewer::dget $t byase 0}] {1 1}
    ## the family numbers go on from the largest in the window
    lassign [ov_run [dict replace $info maxid 7] $gs] out c
    check "OP3 a new family takes the number after the largest in use" \
        [lmap t [dict get [lindex $out 0] traces] {dict get $t ovl}] {8 9 8 9}
    check "OP3 the largest in use is read over the strips (none: 0)" \
        [list [pcall wviewer::ovl_gen [tr v(a) ogen 2]] [pcall wviewer::ovl_gen [tr v(a)]] [pcall wviewer::ovl_gen [tr v(a) ogen x]]] {2 0 0}
}

# =============================================================================
# OP4 -- THE LATER VERSIONS GO WHEN EVERY VERSION SHOWS THE SAME DATA
# =============================================================================
group OP4 {
    set K1 [wviewer::held_name /x/r.raw 1]
    set gs [list [strip [tr v(a) ovl 1] [tr v(b) color 5 ovl 2] [tr v(c) color 7] [tr v(a) ovl 1 ogen 1 shade +40] [tr v(b) color 5 ovl 2 ogen 1 shade +40] [tr v(a) ovl 1 ogen 2 shade -35]]]
    lassign [wviewer::ovl_tidy $gs] out gone n delt
    check "OP4 every version on the result: the later ones go, the first traces stay in place with no mark left, a trace with no version is untouched" \
        [list $n [ov_marks $out] [dict get $delt 0]] \
        [list 3 [list [list {v(a) {} {} {} {}} {v(b) {} {} {} {}} {v(c) {} {} {} {}}]] {3 5 4}]
    set gsH [list [strip [tr v(a) rawfile $K1 sim_type tran ovl 1] [tr v(a) ovl 1 ogen 1 shade +40]]]
    lassign [wviewer::ovl_tidy $gsH] out gone n
    check "OP4 a first trace still kept on an earlier result, one later version on the result: nothing goes, and the strips are the ones handed in" \
        [list $n [expr {$out eq $gsH}]] {0 1}
    set gsL [list [strip [tr v(a) ovl 1 ogen 1 shade +40] [tr v(a) ovl 1 ogen 2 shade -35]]]
    lassign [wviewer::ovl_tidy $gsL] out gone n
    check "OP4 the first trace deleted by hand, two later versions on the result: the earlier of the two stays, as an ordinary trace with no mark and no shade" \
        [list $n [ov_marks $out]] [list 1 [list [list {v(a) {} {} {} {}}]]]
    set gsM [list [strip [tr v(a) ovl 1 ogen 1 shade +40] [tr v(b) color 5]]]
    lassign [wviewer::ovl_tidy $gsM] out gone n
    check "OP4 a later version that stands alone and follows the result (its first trace deleted, or it was moved to this strip): nothing goes, and it loses its marks and its shade" \
        [list $n [ov_marks $out]] [list 0 [list [list {v(a) {} {} {} {}} {v(b) {} {} {} {}}]]]
    set gsK [list [strip [tr v(a) rawfile $K1 sim_type tran ovl 1 ogen 1 shade +40]]]
    lassign [wviewer::ovl_tidy $gsK] out gone n
    check "OP4 a later version that stands alone and is kept on earlier data keeps its marks: the next version counts on from it" \
        [list $n [expr {$out eq $gsK}]] {0 1}
    check "OP4 a trace with a shade and no family loses it" \
        [ov_marks [lindex [wviewer::ovl_tidy [list [strip [tr v(a) ogen 1 shade +40]]]] 0]] [list [list {v(a) {} {} {} {}}]]
    set gsN [list [strip [tr v(a)] [tr v(b) color 5]]]
    lassign [wviewer::ovl_tidy $gsN] out gone n
    check "OP4 strips with no version at all are handed back as they are" [list $n [expr {$out eq $gsN}]] {0 1}
    ## the selection and the bold trace follow the traces that stay
    set G [dict create traces [list [tr v(a) ovl 1] [tr v(a) ovl 1 ogen 1 shade +40] [tr v(b) color 5]] hilight_wave 2]
    lassign [wviewer::ovl_tidy [list $G]] out gone n
    check "OP4 a bold trace that stood after a version that went is still the bold one" \
        [list $n [wviewer::dget [lindex $out 0] hilight_wave {}]] {1 1}
    ## what a state file holds
    set gsS [list [strip [tr v(a) rawfile $K1 sim_type tran ovl 1] [tr v(a) ovl 1 ogen 1 shade +40] [tr v(b) color 5]]]
    check "OP4 what is saved holds one version of each waveform, kept on nothing, with no mark" \
        [ov_marks [pcall wviewer::saved_graphs $gsS]] [list [list {v(a) {} {} {} {}} {v(b) {} {} {} {}}]]
    check "OP4 ...and strips with nothing of this are saved as they are" [expr {[pcall wviewer::saved_graphs $gsN] eq $gsN}] 1
    check "OP4 the snapshot and the tab records are written through it" \
        [list [regexp {graphs  \[wviewer::saved_graphs \[wviewer::dget \$lay graphs \{\}\]\]} [info body wviewer::snapshot]] \
              [regexp {wviewer::saved_graphs \$gs} [info body wviewer::layout_held_plain]]] {1 1}
}

# =============================================================================
# OP5 -- THE ENDING OF A KEPT WAVEFORM'S LEGEND NAME
# =============================================================================
## The user's ruling on issue 1780: a time has no seconds unless two kept data
## sets on screen in one viewer window would read the same, or the setting
## `wviewer_legend_seconds` asks for them; a file loaded by hand says its name.
## The records are planted for a token that has no window, so every one of
## them counts as on screen (wviewer::held_shown); band OV35 reads the same
## from the strips of a real window.
group OP5 {
    set now [clock scan {2026-11-26 15:00:00} -format {%Y-%m-%d %H:%M:%S}]
    set t1 [clock scan {2026-11-26 14:02:11} -format {%Y-%m-%d %H:%M:%S}]
    set t2 [clock scan {2026-11-25 09:30:00} -format {%Y-%m-%d %H:%M:%S}]
    catch {unset ::wviewer_legend_seconds}
    check "OP5 data written today says its hours and minutes; data of another day its day before them; with the seconds asked for, both carry them" \
        [list [pcall wviewer::when_text $t1 $now] [pcall wviewer::when_text $t2 $now] \
              [pcall wviewer::when_text $t1 $now 1] [pcall wviewer::when_text $t2 $now 1]] {14:02 Nov25_09:30 14:02:11 Nov25_09:30:00}
    ## what each record is: K(a) a run, K(b) a run 29 s later in the same
    ## minute, K(c) a run of the next minute, K(g) a saved result, K(n) data of
    ## which no time is known under a saved name the strip cannot carry, K(f) a
    ## file loaded by hand, K(d) and K(e) two runs of another day 29 s apart,
    ## K(p) and K(q) two states of one file loaded by hand in one minute, K(r)
    ## and K(s) two states of another such file a minute apart
    set recs [list \
        a [dict create path /x/r.raw type tran when $t1 saved {} file {}] \
        b [dict create path /x/r.raw type tran when [expr {$t1 + 29}] saved {} file {}] \
        c [dict create path /x/r.raw type tran when [expr {$t1 + 60}] saved {} file {}] \
        g [dict create path /x/s/r.raw type tran when $t1 saved golden file {}] \
        n [dict create path /x/t/r.raw type tran when {} saved {a "quoted" name} file {}] \
        f [dict create path /y/f12foo.raw type tran when $t1 saved {} file f12foo] \
        d [dict create path /x/r.raw type tran when $t2 saved {} file {}] \
        e [dict create path /x/r.raw type tran when [expr {$t2 + 29}] saved {} file {}] \
        p [dict create path /y/f12bar.raw type tran when $t1 saved {} file f12bar] \
        q [dict create path /y/f12bar.raw type tran when [expr {$t1 + 29}] saved {} file f12bar] \
        r [dict create path /y/f12baz.raw type tran when $t1 saved {} file f12baz] \
        s [dict create path /y/f12baz.raw type tran when [expr {$t1 + 60}] saved {} file f12baz]]
    set tok ov_cue_token
    set ::wviewer::held($tok) [dict create]
    set n 0
    foreach {k rec} $recs {
        set K($k) [wviewer::held_name [dict get $rec path] [incr n]]
        dict set ::wviewer::held($tok) $K($k) $rec
    }
    check "OP5 two kept runs of one minute say their seconds and a run of the next minute does not; a saved result says its name; data with no time says `earlier`; a file loaded by hand says its file name" \
        [lmap k {a b c g n f} {pcall wviewer::held_end $K($k) $now}] {14:02:11 14:02:40 14:03 golden earlier f12foo}
    check "OP5 two runs of another day within one minute are told apart by their seconds" \
        [lmap k {d e} {pcall wviewer::held_end $K($k) $now}] {Nov25_09:30:00 Nov25_09:30:29}
    check "OP5 two kept states of one file loaded by hand add their time to the file's name: with seconds inside one minute, without them a minute apart" \
        [lmap k {p q r s} {pcall wviewer::held_end $K($k) $now}] {f12bar_14:02:11 f12bar_14:02:40 f12baz_14:02 f12baz_14:03}
    ## two kept copies of the data of one second are one data set under two
    ## names: they read the same, and rightly
    set S1 [wviewer::held_name /x/r.raw 101]
    set S2 [wviewer::held_name /x/r.raw 102]
    set S3 [wviewer::held_name /x/r.raw 103]
    set ::wviewer::held(ov_cue_same) [dict create $S1 [dict get $recs a] $S2 [dict get $recs a] $S3 [dict get $recs c]]
    check "OP5 two kept copies of the data of one second, beside a run of the next minute: no name gets seconds" \
        [lmap k [list $S1 $S2 $S3] {pcall wviewer::held_end $k $now}] {14:02 14:02 14:03}
    unset ::wviewer::held(ov_cue_same)
    check "OP5 for a sentence that names the data: the kind of each and its ending as the legend spells it; nothing for a name that is not a kept one" \
        [list [lmap k {a c g n f p} {pcall wviewer::held_kind_text $K($k) $now}] [pcall wviewer::held_kind_text /x/r.raw $now]] \
        {{{when 14:02:11} {when 14:03} {saved golden} {none earlier} {file f12foo} {file f12bar_14:02:11}} {}}
    set ::wviewer_legend_seconds 1
    check "OP5 with `wviewer_legend_seconds 1` every time has its seconds, the lone run of 14:03 too; a name that is no time is what it was" \
        [lmap k {a b c g n f r} {pcall wviewer::held_end $K($k) $now}] {14:02:11 14:02:40 14:03:11 golden earlier f12foo f12baz_14:02:11}
    foreach bad {yes_please 2 {}} {
        set ::wviewer_legend_seconds $bad
        check "OP5 a setting of `$bad`, which is no boolean, reads as off" [pcall wviewer::held_end $K(c) $now] 14:03
    }
    catch {unset ::wviewer_legend_seconds}
    check "OP5 ...and so does no setting at all" [pcall wviewer::held_end $K(c) $now] 14:03
    set ::wviewer_legend_seconds 0
    check "OP5 the default the viewer declares is off, and src/cadence_style_rc shows the line to change" \
        [list [regexp {\nset_ne wviewer_legend_seconds 0\n} [ov_read [file join $repo src wave_viewer.tcl]]] \
              [regexp {\n# set wviewer_legend_seconds 0\n} [ov_read [file join $repo src cadence_style_rc]]]] {1 1}
    ## the legend's own door (wviewer::held_cue reads the clock, so the day may
    ## stand before the time of K(d))
    dict unset ::wviewer::held($tok) $K(e)
    check "OP5 on a trace: one kept on a saved result ends in `@` and the saved name; one kept on a lone run in `@` and its hours and minutes; a saved name the strip cannot carry falls back; a trace kept on nothing gets no ending" \
        [list [pcall wviewer::held_cue [tr v(a) rawfile $K(g) sim_type tran]] \
              [regexp {^@([A-Z][a-z][a-z][0-9][0-9]_)?09:30$} [pcall wviewer::held_cue [tr v(a) rawfile $K(d) sim_type tran]]] \
              [pcall wviewer::held_cue [tr v(a) rawfile $K(n) sim_type tran]] \
              [pcall wviewer::held_cue [tr v(a)]]] {@golden 1 @earlier {}}
    unset ::wviewer::held($tok)
    check "OP5 a file's name as an ending: no directory and no extension, `_` for a blank and for what a strip's node token cannot carry, the whole name when it is all extension" \
        [list [pcall wviewer::file_end /a/b/f12foo.raw] [pcall wviewer::file_end "/a/side file.x.raw"] \
              [pcall wviewer::file_end /a/.raw] [pcall wviewer::file_end {/a/q"u;o%te.raw}]] {f12foo side_file.x .raw q_u_o_te}
    ## which file is the session's own: a kept record made as the keep makes it
    ## (wviewer::held_rec), then the ending a trace kept on it gets
    set key [ov_session op5 tbop5 {} 1.0]
    set other [file join $::scratch op5 f12foo.raw]
    ov_tran $other 10e-9 3.0
    set ::wviewer::held($key) [dict create \
        $K(a) [pcall wviewer::held_rec $::ov_raw tran $t2 $key] \
        $K(f) [pcall wviewer::held_rec $other tran $t2 $key] \
        $K(c) [pcall wviewer::held_rec $::ov_raw tran {} $key]]
    set ::wviewer::held(ov_no_session) [dict create $K(g) [pcall wviewer::held_rec $::ov_raw tran $t2 ov_no_session]]
    check "OP5 in the window of an ASE-L session a trace kept on the session's own results file ends in its time (`@earlier` with no time known), and one kept on another file in that file's name; in a window with no session every kept file is named by its file name" \
        [list [regexp {^@([A-Z][a-z][a-z][0-9][0-9]_)?09:30$} [pcall wviewer::held_cue [tr v(a) rawfile $K(a) sim_type tran]]] \
              [pcall wviewer::held_cue [tr v(a) rawfile $K(f) sim_type tran]] \
              [pcall wviewer::held_cue [tr v(a) rawfile $K(c) sim_type tran]] \
              [pcall wviewer::held_cue [tr v(a) rawfile $K(g) sim_type tran]]] {1 @f12foo @earlier @tbop5_ase}
    unset ::wviewer::held($key)
    unset ::wviewer::held(ov_no_session)
    catch {ase::session_close $key}

    ## --- the rows of the review of the rulings (band OV38 reads the same from
    ## the strips of real windows)
    ## KT(a) and KT(v): the results file of a run and its digital result, kept
    ## under the run's one time, as a keep records them (wviewer::run_when;
    ## under two times they are two runs since the second review: the rows at
    ## the end of this group). KT(y) and KT(z): two files of one name in two
    ## directories, loaded by hand and written in one minute; a twin of a file
    ## loaded by hand is another kept copy of the SAME file
    set tok2 ov_cue_twins
    set ::wviewer::held($tok2) [dict create]
    foreach {k path explicit rec} [list \
        a /x/r.raw 0 [dict create path /x/r.raw type tran when $t1 saved {} file {}] \
        v /x/r_evt.vcd 1 [dict create path /x/r_evt.vcd type vcd when $t1 saved {} file {}] \
        y /y/f12foo.raw 0 [dict create path /y/f12foo.raw type tran when $t1 saved {} file f12foo] \
        z /z/f12foo.raw 0 [dict create path /z/f12foo.raw type tran when [expr {$t1 + 29}] saved {} file f12foo]] {
        set KT($k) [wviewer::held_name $path [incr n] $explicit]
        dict set ::wviewer::held($tok2) $KT($k) $rec
    }
    check "OP5 a run's results file and its digital result, kept under the run's one time, are no twins: neither name gets seconds; two files of one name in two directories read the same, by the file's name" \
        [lmap k {a v y z} {pcall wviewer::held_end $KT($k) $now}] {14:02 14:02 f12foo f12foo}
    unset ::wviewer::held($tok2)
    check "OP5 a file's name as an ending keeps an ending that is no results extension, drops `.raw` and `.vcd` in any case, and has no `./` before a name that starts with `~`, also when the path is that name alone" \
        [lmap p {/a/~b.raw /a/run.1 /a/run.2 /a/x.tar.gz /a/B.RAW /a/d.vcd /a/notes.txt ~b.raw} {pcall wviewer::file_end $p}] \
        {~b run.1 run.2 x.tar.gz B d notes.txt ~b}
    ## which file is the session's own is asked of the path, not of the disk
    set key [ov_session op5w tbop5w {} 1.0]
    set d [file dirname $::ov_raw]
    set evt [file join $d tbop5w_ase_evt.vcd]
    set top [pcall ase::event_vcd_max]
    set asked [list $::ov_raw $evt [file join $d tbop5w_ase_evt_2.vcd] [file join $d tbop5w_ase_evt_$top.vcd] \
                    [file join $d tbop5w_ase_evt_[expr {$top + 1}].vcd] [file join $d tbop5w_ase_evt_x.vcd] \
                    [file join $d f12foo.raw] [file join $d sub tbop5w_ase.raw] {}]
    set on [lmap p $asked {pcall wviewer::own_result $key $p}]
    file delete $::ov_raw
    check "OP5 the files a session's run writes are its own whether they are on disk or not: its results file, before and after it is deleted, and its digital results by their numbers up to the bound; not a number past the bound, another name, another file of the run directory, the results file's name in another directory, or no path; and no file at all for a token with no session" \
        [list [expr {$top > 2}] [pcall ase::live_rawfile $key] [expr {[pcall ase::live_rawpath $key] eq $::ov_raw}] $on \
              [lmap p $asked {pcall wviewer::own_result $key $p}] [pcall wviewer::own_result ov_no_session $::ov_raw] \
              [pcall ase::live_writes ov_no_session $::ov_raw] [pcall ase::live_rawpath ov_no_session]] \
        {1 {} 1 {1 1 1 1 0 0 0 0 0} {1 1 1 1 0 0 0 0 0} 0 0 {}}
    set ::wviewer::held($key) [dict create $K(a) [pcall wviewer::held_rec $::ov_raw tran $t2 $key] \
                                           $K(c) [pcall wviewer::held_rec $evt vcd $t2 $key]]
    check "OP5 ...so a waveform kept on either while the file is off disk ends in a time, not in a file's name" \
        [lmap k {a c} {regexp {^@([A-Z][a-z][a-z][0-9][0-9]_)?09:30$} [pcall wviewer::held_cue [tr v(a) rawfile $K($k) sim_type tran]]}] {1 1}
    ## the digital results of a co-simulation are the ones the run's map names,
    ## as ase::last_vcdfiles serves them: not one two blocks write together, and
    ## none when the session does not attach its digital results
    set va [file join $d blockA.vcd]
    set vb [file join $d blockB.vcd]
    pcall ase::cosim_save_map [ase::session_state $key] [list [dict create vcd $va] [dict create vcd $vb multi 1]]
    set mapped [lmap p [list $va $vb $evt] {pcall wviewer::own_result $key $p}]
    pcall ase::session_update $key [dict replace [ase::session_state $key] cosim {attach 0}]
    check "OP5 a co-simulation's digital result that the run's map names is the session's own, off disk too; not one the map marks as written by two blocks; and with the session set not to attach its digital results none is, while its results file still is" \
        [list $mapped [lmap p [list $va $vb $evt $::ov_raw] {pcall wviewer::own_result $key $p}]] {{1 0 1} {0 0 0 1}}
    ## when the run in the window was written, for its digital result: the
    ## time noted for the session's results file as the window holds it
    set kr [list $::ov_raw tran]
    set kv [list $evt vcd]
    set ko [list [file join $d f12foo.raw] tran]
    pcall wviewer::stamp_note $key $kr [list $t1 10]
    pcall wviewer::stamp_note $key $kv [list [expr {$t1 + 49}] 5]
    pcall wviewer::stamp_note $key $ko [list [expr {$t1 + 99}] 10]
    set hk [wviewer::held_name $::ov_raw 5]
    set ::wviewer::held($key) [dict create $hk [dict create path $::ov_raw type tran when $t2 saved {} file {}]]
    set loaded [dict create $kr 0 $kv 1 $ko 2]
    check "OP5 the time of the run in the window: the one noted for the session's results file when that is the current database, and when another database is; the window's own word when nothing is noted of the current one; the time of a kept copy of it that is current; none when the window holds no results file of the session but a kept copy that is not current; none for a token with no session" \
        [list [pcall wviewer::run_when $key $kr {} $loaded] [pcall wviewer::run_when $key $ko {} $loaded] \
              [pcall wviewer::run_when $key [list $::ov_raw ac] 77 [dict create [list $::ov_raw ac] 0 $kv 1]] \
              [pcall wviewer::run_when $key [list $hk tran] {} [dict create [list $hk tran] 0 $kv 1]] \
              [pcall wviewer::run_when $key $ko {} [dict create [list $hk tran] 0 $kv 1 $ko 2]] \
              [pcall wviewer::run_when ov_no_session $kr {} $loaded]] \
        [list $t1 $t1 77 $t2 {} {}]
    unset ::wviewer::held($key)
    catch {unset ::wviewer::dbstamps($key)}
    catch {ase::session_close $key}
    ## a kept name is numbered over every window
    set save {}
    if {[array exists ::wviewer::heldn]} { set save [array get ::wviewer::heldn] }
    array unset ::wviewer::heldn
    set ::wviewer::heldn(ov_win_a) 4
    check "OP5 a new kept name takes the number after the largest any window has used, and notes it as its window's, so two windows never hold one kept name" \
        [list [pcall wviewer::held_number ov_win_b] [pcall wviewer::held_number ov_win_a] \
              [pcall wviewer::held_name_new ov_win_c /x/r.raw tran] [pcall wviewer::held_name_new ov_win_b /x/r.raw tran] \
              [lsort -stride 2 [array get ::wviewer::heldn]]] \
        {5 6 /x/r.raw@held7 /x/r.raw@held8 {ov_win_a 6 ov_win_b 8 ov_win_c 7}}
    array unset ::wviewer::heldn
    array set ::wviewer::heldn $save

    ## --- the rows of the second review of the rulings (band OV38 reads the
    ## same from the strips of real windows)
    ## A twin of a run is any other kept run of the window with another time,
    ## whichever file shows it. KU(v): the digital result of the run of
    ## 14:02:11. KU(b): the results file of the run of 14:02:40. KU(a): the
    ## results file of the first run, under that run's time. KU(u): a results
    ## file of which no time is known. KU(f): a file loaded by hand, written in
    ## the same minute
    set tok3 ov_cue_runs
    set ::wviewer::held($tok3) [dict create]
    foreach {k path explicit rec} [list \
        v /x/r_evt.vcd 1 [dict create path /x/r_evt.vcd type vcd when $t1 saved {} file {}] \
        b /x/r.raw 0 [dict create path /x/r.raw type tran when [expr {$t1 + 29}] saved {} file {}]] {
        set KU($k) [wviewer::held_name $path [incr n] $explicit]
        dict set ::wviewer::held($tok3) $KU($k) $rec
    }
    check "OP5 two runs of one minute, the first kept by its digital result alone and the second by its results file alone: each name says its seconds, and a sentence names two runs" \
        [list [lmap k {v b} {pcall wviewer::held_end $KU($k) $now}] [lmap k {v b} {pcall wviewer::held_words $KU($k) $now}]] \
        {{14:02:11 14:02:40} {{the run of 14:02:11} {the run of 14:02:40}}}
    foreach {k path explicit rec} [list \
        a /x/r.raw 0 [dict create path /x/r.raw type tran when $t1 saved {} file {}] \
        u /x/r.raw 0 [dict create path /x/r.raw type tran when {} saved {} file {}] \
        f /y/f12foo.raw 0 [dict create path /y/f12foo.raw type tran when [expr {$t1 + 5}] saved {} file f12foo]] {
        set KU($k) [wviewer::held_name $path [incr n] $explicit]
        dict set ::wviewer::held($tok3) $KU($k) $rec
    }
    check "OP5 ...with the first run's results file kept too, under that run's time: the two files of the first run read the same, seconds included; the three waveforms are left on two runs, each named once; data with no time and a file loaded by hand in that minute are no twins of a run" \
        [list [lmap k {a v b u f} {pcall wviewer::held_end $KU($k) $now}] \
              [pcall wviewer::held_waves [list [strip [tr v(a) rawfile $KU(a) sim_type tran]] [strip [tr top.dq rawfile $KU(v) sim_type vcd]] \
                                               [strip [tr v(b) rawfile $KU(b) sim_type tran]]] $now]] \
        {{14:02:11 14:02:11 14:02:40 earlier f12foo} {3 {{the run of 14:02:11} {the run of 14:02:40}}}}
    dict unset ::wviewer::held($tok3) $KU(b)
    check "OP5 ...and with the second run's record gone the first run reads without seconds, in both its files" \
        [lmap k {a v} {pcall wviewer::held_end $KU($k) $now}] {14:02 14:02}
    unset ::wviewer::held($tok3)
    ## a kept name of a database whose file state is on record (a finished
    ## run's plot under Replace, Alt-Shift-P, Results > Select) is numbered
    ## over every window too, and the same state kept again by its window
    ## takes the name it had
    set save {}
    if {[array exists ::wviewer::heldn]} { set save [array get ::wviewer::heldn] }
    array unset ::wviewer::heldn
    set ::wviewer::heldn(ov_win_a) 4
    pcall wviewer::stamp_note ov_win_d [list /x/r.raw tran] [list $t1 10]
    pcall wviewer::stamp_note ov_win_e [list /x/r.raw tran] [list [expr {$t1 + 190}] 10]
    check "OP5 a kept name of a database whose file state is on record takes the number after the largest any window has used, in two windows on one file two names; the same state kept again by its window takes the name it had" \
        [list [pcall wviewer::held_name_new ov_win_d /x/r.raw tran] [pcall wviewer::held_name_new ov_win_e /x/r.raw tran] \
              [pcall wviewer::held_name_new ov_win_d /x/r.raw tran] [lsort -stride 2 [array get ::wviewer::heldn]]] \
        {/x/r.raw@held5 /x/r.raw@held6 /x/r.raw@held5 {ov_win_a 4 ov_win_d 5 ov_win_e 6}}
    foreach w {ov_win_d ov_win_e} {
        catch {unset ::wviewer::dbstamps($w)}
        catch {unset ::wviewer::heldname($w)}
    }
    array unset ::wviewer::heldn
    array set ::wviewer::heldn $save
    ## whose result a database is, as the load that read it noted
    ## (wviewer::read_note). The session writes tbop5n_ase.raw in its run
    ## directory today; `was` and `wasv` are the results file and the digital
    ## result of a run it wrote in another directory, read then as its own;
    ## `$::ov_raw` was read on a day the session did not write it
    set key [ov_session op5n tbop5n {} 1.0]
    set was [file join $::scratch op5n_was tbop5n_ase.raw]
    set wasv [file join $::scratch op5n_was tbop5n_ase_evt.vcd]
    set kw [list $was tran]
    set kv [list $wasv vcd]
    set kr [list $::ov_raw tran]
    set ko [list [file join $::scratch op5n_was f12foo.raw] tran]
    set kx [list [file join $::scratch op5n_was f12foo.vcd] vcd]
    pcall wviewer::stamp_note $key $kw [list $t1 10]
    pcall wviewer::stamp_note $key $kv [list [expr {$t1 + 49}] 5]
    pcall wviewer::stamp_note $key $kr [list $t2 10]
    pcall wviewer::stamp_note $key $kx [list $t2 5]
    set before [list [pcall wviewer::own_result $key $was] [pcall wviewer::own_result $key $wasv] [pcall wviewer::own_result $key $::ov_raw]]
    set ::wviewer::readnote($key) [dict create \
        $kw [dict create stamp [list $t1 10] own 1 run $t1] \
        $kv [dict create stamp [list [expr {$t1 + 49}] 5] own 1 run $t1] \
        $kr [dict create stamp [list $t2 10] own 0 run $t2] \
        $kx [dict create stamp [list $t2 5] own 0 run $t2]]
    check "OP5 whose result a database is: with nothing noted, the file the session writes today and no other; with the note of the load that read it, what that load found, for the results file and the digital result of a run written in another directory (the session's own) and for today's file read on a day the session did not write it (not its own); a kept record names the first two by a time and the third by its file's name; a note of another analysis of the file is none" \
        [list $before [pcall wviewer::own_result $key $was] [pcall wviewer::own_result $key $wasv] [pcall wviewer::own_result $key $::ov_raw] \
              [lmap p [list $was $wasv $::ov_raw] {wviewer::dget [pcall wviewer::held_rec $p tran $t1 $key] file ?}] \
              [pcall wviewer::read_noted $key $was ac] [wviewer::dget [pcall wviewer::read_noted $key $was tran] run {}]] \
        [list {0 0 1} 1 1 0 {{} {} tbop5n_ase} {} $t1]
    ## the check of the third round (N3-1): which files a run that just
    ## finished wrote again is the session's answer of today, whatever a load
    ## noted. The same three files, with the same notes standing
    check "OP5 the session's answer of today alone (wviewer::own_today), beside what the notes say of the same three files: the two files of the other directory, noted as the session's own, are no files it writes today; today's file, noted as not its own, is one; a window with no session writes none" \
        [list [list [pcall wviewer::own_result $key $was] [pcall wviewer::own_result $key $wasv] [pcall wviewer::own_result $key $::ov_raw]] \
              [list [pcall wviewer::own_today $key $was] [pcall wviewer::own_today $key $wasv] [pcall wviewer::own_today $key $::ov_raw]] \
              [pcall wviewer::own_today ov_no_session $::ov_raw] [pcall info args wviewer::own_today]] \
        {{1 1 0} {0 0 1} 0 {token path}}
    ## when the run in the window was written, for a digital result about to
    ## be kept: the time of the results file that digital result was read
    ## with, whether the session's results file is in the window or not, and
    ## whatever state of it is. `kx` is a digital file a load read on a day it
    ## was not the session's own
    set loaded [dict create $ko 0 $kv 1 $kx 2]
    set rw [list [pcall wviewer::run_when $key $ko {} $loaded [list $kx $kv]] [pcall wviewer::run_when $key $ko {} $loaded] \
                 [pcall wviewer::run_when $key $ko {} $loaded [list $ko $kx]] \
                 [pcall wviewer::run_when $key $kr {} [dict create $kr 0 $kv 1] [list $kv]] \
                 [pcall wviewer::run_when ov_no_session $ko {} $loaded [list $kv]]]
    ## the two files of the other directory read again by hand: another file
    ## state is on record for each, and the notes say nothing of them
    pcall wviewer::stamp_note $key $kw [list [expr {$t1 + 600}] 10]
    pcall wviewer::stamp_note $key $kv [list [expr {$t1 + 601}] 5]
    check "OP5 the time of the run in the window, for a digital result about to be kept: the time of the results file it was read with, when the session's results file is not in the window; none when no such result is named, or the ones named are a file no load noted and one a load read as not the session's own; the same time when the session's results file is the current database in another state (read again by hand after a later run); none for a token with no session. A file read again by hand since is asked as any file loaded by hand: not the session's own, and no run's time" \
        [list $rw [pcall wviewer::own_result $key $was] [pcall wviewer::own_result $key $wasv] [pcall wviewer::run_when $key $ko {} $loaded [list $kv]]] \
        [list [list $t1 {} {} $t1 {}] 0 0 {}]
    catch {unset ::wviewer::readnote($key)}
    catch {unset ::wviewer::dbstamps($key)}
    catch {ase::session_close $key}
}

# =============================================================================
# OP6 -- WHAT THE DIALOG CHOSE LAST
# =============================================================================
group OP6 {
    set key [ov_session op6 tbop6 {} 1.0]
    set other [file join $::scratch op6_other.raw]
    ov_tran $other 10e-9 5.0
    check "OP6 a session whose dialog chose nothing: no note, and the keys read the session's own result as the analysis it plots" \
        [list [pcall ase::ui::rsel_noted $key] [pcall ase::ui::reload_noted $key] [pcall ase::ui::reload_source $key]] \
        [list {} 0 [list $::ov_raw tran {}]]
    ## a file picked by path: the dialog's own two records, as its commit writes them
    pcall ase::result_sel_note $key $other
    pcall ase::ui::rsel_note $key $other tran path
    check "OP6 a file picked by path: it is the note, and what the keys read" \
        [list [pcall ase::ui::rsel_noted $key] [pcall ase::ui::reload_noted $key] [pcall ase::ui::reload_source $key]] \
        [list [list $other tran path] 1 [list $other tran {}]]
    pcall ase::result_sel_note $key [file join $::scratch op6_elsewhere.raw]
    check "OP6 the session's selection moved by another door: the note is not its selection any more" \
        [list [pcall ase::ui::rsel_noted $key] [lindex [pcall ase::ui::reload_source $key] 0]] [list {} $::ov_raw]
    ## the last run with a row's analysis
    pcall ase::result_sel_note $key {}
    pcall ase::ui::rsel_note $key $::ov_raw ac lastrun
    check "OP6 the AC row of the last run: the keys read the last run as that analysis" \
        [list [pcall ase::ui::rsel_noted $key] [pcall ase::ui::reload_source $key]] \
        [list [list $::ov_raw ac lastrun] [list $::ov_raw ac {}]]
    pcall ase::result_sel_note $key $other
    check "OP6 ...until another selection is made: a last-run note under a selection that names a file is over" \
        [pcall ase::ui::rsel_noted $key] {}
    pcall ase::result_sel_note $key {}
    pcall ase::result_view_reset $key
    check "OP6 a new run forgets the note" [list [pcall ase::ui::rsel_noted $key] [pcall ase::ui::reload_source $key]] \
        [list {} [list $::ov_raw tran {}]]
    pcall ase::result_sel_note $key $other
    pcall ase::ui::rsel_note $key $other tran path
    file delete -force $other
    check "OP6 a noted file that is gone is no note" [pcall ase::ui::rsel_noted $key] {}
    pcall ase::ui::rsel_note $key $::ov_raw op lastrun
    pcall ase::result_sel_note $key {}
    check "OP6 an operating-point row is no analysis to plot: the session's own is read" \
        [list [pcall ase::ui::reload_noted $key] [lindex [pcall ase::ui::reload_source $key] 1]] {0 tran}
    pcall ase::result_sel_forget $key
    check "OP6 a state loaded or a session closed forgets both records" \
        [list [pcall ase::result_sel_get $key] [pcall ase::ui::rsel_noted $key]] {{0 {}} {}}
    check "OP6 which gestures the dialog names: all three for a saved result, the last run or a file by path, of the analysis the session plots; the two keys for a result of another analysis than the session's; Ctrl-R alone when the waveforms show another analysis" \
        [list [pcall ase::ui::rsel_kept_how $key saved tran {tran}] [pcall ase::ui::rsel_kept_how $key lastrun tran {}] \
              [pcall ase::ui::rsel_kept_how $key path tran {tran}] [pcall ase::ui::rsel_kept_how $key saved ac {ac}] \
              [pcall ase::ui::rsel_kept_how $key saved ac {tran}] [pcall ase::ui::rsel_kept_how $key lastrun ac {tran ac}]] \
        {all all all keys reload keys}
    ## THE USER'S RULING: THE PLOT BUTTON READS A FILE PICKED BY PATH. Which
    ## file that is, per kind of row, as the dialog's commit writes its two
    ## records (the last run's record names no path)
    ov_tran $other 10e-9 5.0
    set picks {}
    foreach kind {path loaded recent saved lastrun} {
        pcall ase::result_sel_note $key [expr {$kind eq {lastrun} ? {} : $other}]
        pcall ase::ui::rsel_note $key [expr {$kind eq {lastrun} ? $::ov_raw : $other}] tran $kind
        lappend picks [pcall ase::ui::plot_picked $key] [pcall ase::ui::plot_picked_gone $key]
    }
    check "OP6 the file the plot button reads in place of the session's own: one picked by path, from the loaded list or from the recent list; not a saved result and not the last run; and none of them is gone" \
        $picks [list $other {} $other {} $other {} {} {} {} {}]
    pcall ase::result_sel_note $key $::ov_raw
    pcall ase::ui::rsel_note $key $::ov_raw tran loaded
    set own [list [pcall ase::ui::rsel_noted $key] [pcall ase::ui::plot_picked $key]]
    pcall ase::ui::rsel_note $key $other tran path
    check "OP6 the session's own results file picked from the loaded list is noted and is no such file; nor is a file by path once another door moved the session's selection" \
        [list $own [pcall ase::ui::plot_picked $key] [pcall ase::ui::plot_picked_gone $key]] \
        [list [list [list $::ov_raw tran loaded] {}] {} {}]
    ## the plot button itself, on a session with no row and no viewer: what it
    ## answers and what the CIW then reads. The session's own run failed
    ## (fixture: its log ends in a nonzero exit)
    set st [ase::session_state $key]
    set lf [[ase::backend_hook [ase::state_get $st simulator] log_file] $st]
    set f [open $lf w] ; puts $f "=== exit 1 after 0.5 s ===" ; close $f
    pcall ase::result_sel_note $key $other
    set ::ov_said {}
    set r [pcall ase::ui::plot_outputs $key]
    check "OP6 fixture: the session's own run reads as failed; a file is picked by path. The plot button: it does not refuse and says nothing of the failed run (it used to answer 0 with that sentence); with no row ticked and no viewer nothing was plotted, and it does not say the file was" \
        [list [expr {[pcall ase::run_failed $key] ne {}}] $r [llength [lsearch -all -glob $::ov_said {ase: simulation failed*}]] \
              [lsearch -all -inline -glob $::ov_said {*picked in Results > Select*}]] {1 1 0 {}}
    file delete -force $other
    set ::ov_said {}
    set r [pcall ase::ui::plot_outputs $key]
    check "OP6 the picked file gone as well: the plot button is back on the session's own run, which failed: it answers 0, says the run failed, and says the file is no longer there without saying the last run is plotted" \
        [list $r [llength [lsearch -all -glob $::ov_said {ase: simulation failed*}]] \
              [lsearch -all -inline -glob $::ov_said {*picked in Results > Select*}]] \
        [list 0 1 [list {ase: op6_other.raw, picked in Results > Select, is no longer there. Pick a result again in Results > Select.}]]
    file delete -force $lf
    set ::ov_said {}
    set r [pcall ase::ui::plot_outputs $key]
    check "OP6 ...and with the session's own run good: it answers 1; no row is ticked and no viewer is up, so nothing is plotted and the sentence does not say the last run is plotted (it did); it names the cure" \
        [list $r [lsearch -all -inline -glob $::ov_said {*picked in Results > Select*}]] \
        [list 1 [list {ase: op6_other.raw, picked in Results > Select, is no longer there. Pick a result again in Results > Select.}]]
    set gones {}
    foreach kind {path loaded recent saved} {
        pcall ase::ui::rsel_note $key $other tran $kind
        lappend gones [pcall ase::ui::plot_picked $key] [pcall ase::ui::plot_picked_gone $key]
    }
    check "OP6 a picked file that is gone is none to plot, and is the one told of when it was picked by path, from the loaded list or from the recent list; a saved result is not" \
        $gones [list {} $other {} $other {} $other {} {}]
    pcall ase::ui::rsel_note $key $other tran path
    pcall ase::result_sel_note $key $::ov_raw
    set ::ov_said {}
    set r [pcall ase::ui::plot_outputs $key]
    check "OP6 the session's selection moved by another door after the pick, the picked file gone: the plot button says nothing of that file" \
        [list $r [lsearch -all -inline -glob $::ov_said {*picked in Results > Select*}]] {1 {}}
    ## the last run's own row is no picked file: the failed run stops the button
    set f [open $lf w] ; puts $f "=== exit 1 after 0.5 s ===" ; close $f
    ov_tran $other 10e-9 5.0
    pcall ase::result_sel_note $key {}
    pcall ase::ui::rsel_note $key $::ov_raw tran lastrun
    set ::ov_said {}
    set r [pcall ase::ui::plot_outputs $key]
    check "OP6 the last run's row chosen in the dialog, its run failed: the plot button answers 0 and says the run failed, as with nothing chosen" \
        [list $r [llength [lsearch -all -glob $::ov_said {ase: simulation failed*}]] \
              [lsearch -all -inline -glob $::ov_said {*picked in Results > Select*}]] {0 1 {}}
    file delete -force $lf
    catch {ase::session_close $key}

    ## THE REVIEW OF THE BUILD OF THAT RULING: ONE RULE FOR EVERY GESTURE. The
    ## file a plot reads while a picked file is in force, and as which
    ## analysis, per kind of row, as the dialog's commit writes its two records
    set key [ov_session op6b tbop6b {} 1.0]
    set as [list [pcall ase::ui::plot_picked_as $key tran]]
    pcall ase::result_sel_note $key $other
    foreach {type kind mine} {tran path tran  ac path tran  op path tran  {} loaded ac  ac saved tran} {
        pcall ase::ui::rsel_note $key $other $type $kind
        lappend as [pcall ase::ui::plot_picked_as $key $mine]
    }
    pcall ase::result_sel_note $key {}
    pcall ase::ui::rsel_note $key $::ov_raw ac lastrun
    lappend as [pcall ase::ui::plot_picked_as $key tran]
    check "OP6 the file a plot reads in place of the session's own, and as which analysis: none with nothing chosen; a file picked by path as the analysis of its row; as the caller's own analysis when the row names an operating point or none; and a saved result or the last run is no such file, whatever its row's analysis" \
        $as [list {{} tran} [list $other tran] [list $other ac] [list $other tran] [list $other ac] {{} tran} {{} tran}]
    check "OP6 which gestures the dialog names for a file picked by path, from the loaded list or from the recent list, of another analysis than the session plots (the plot button reads it as the analysis of its row): all three when the waveforms show that analysis or the viewer shows none; the plot button and Ctrl-R when they show another; a saved result and the last run as before" \
        [list [pcall ase::ui::rsel_kept_how $key path ac {ac}] [pcall ase::ui::rsel_kept_how $key loaded ac {}] \
              [pcall ase::ui::rsel_kept_how $key recent ac {tran ac}] [pcall ase::ui::rsel_kept_how $key path ac {tran}] \
              [pcall ase::ui::rsel_kept_how $key path tran {ac}] [pcall ase::ui::rsel_kept_how $key saved ac {tran}] \
              [pcall ase::ui::rsel_kept_how $key lastrun ac {ac}] [pcall ase::ui::rsel_kept_how $key saved tran {ac}]] \
        {all all all button button reload keys reload}
    check "OP6 ...and the sentence for the plot button and Ctrl-R names both and no overlay" \
        [pcall ase::ui::lbl_rsel_plots_kept button] \
        {The Waveform Viewer still shows the waveforms it showed, which are of another analysis. The plot button (~) here, or Ctrl-R in the viewer, brings them to this result.}
    catch {ase::session_close $key}
    ## the sentences, each variant
    check "OP6 what the plot button says of a picked file it plotted: whose the Values are; that there are none when the session has no results of its own (it spoke of a last run); and, when the session's run left digital results, that those waveforms are not drawn from a picked file and how to get them back" \
        [list [pcall ase::ui::lbl_plot_picked /x/f12foo.raw] [pcall ase::ui::lbl_plot_picked /x/f12foo.raw 0] \
              [pcall ase::ui::lbl_plot_picked /x/f12foo.raw 1 1]] \
        [list {ase: plotted from f12foo.raw, the file picked in Results > Select; the Values are the last run's} \
              {ase: plotted from f12foo.raw, the file picked in Results > Select; there are no Values, because the session has no results of its own} \
              {ase: plotted from f12foo.raw, the file picked in Results > Select; the Values are the last run's. The run's digital waveforms are not drawn from a picked file: select Last run in Results > Select and plot again to see them}]
    check "OP6 ...of a picked file that is there and gave the viewer nothing to read: Ctrl-R's words for that state, and the cure" \
        [pcall ase::ui::lbl_plot_picked_unread /x/chg.raw tran] \
        {ase: could not plot from chg.raw, the file picked in Results > Select: nothing was read as its tran analysis; the viewer shows what it showed. Pick a result again in Results > Select.}
    check "OP6 the line of a plot that leaves waveforms on an earlier run, when the two keys would read another result than the plot read: it ends after what the waveforms stay on; with the keys it is the sentence as ruled" \
        [list [pcall ase::ui::plot_stay_text {Direct Plot} 2 {{the run of 14:02}} 0] \
              [pcall ase::ui::plot_stay_text {Plot Difference} 1 {{the file f12foo}} 0] \
              [pcall ase::ui::plot_stay_text {Direct Plot} 1 {{the run of 14:02}} 1] \
              [pcall ase::ui::plot_stay_text {Direct Plot} 0 {} 0]] \
        [list {Direct Plot: 2 waveforms stay on the run of 14:02.} {Plot Difference: 1 waveform stays on the file f12foo.} \
              {Direct Plot: 1 waveform stays on the run of 14:02. In the viewer, Alt-Shift-P draws the new run beside it and Ctrl-R moves it to it.} {}]
    ## the second review: the sentences the two plots sent from the schematic
    ## and the plot button gained
    check "OP6 ...of the session's own results file that gave nothing to read: no word of a picked file, and the cure is a run" \
        [list [pcall ase::ui::lbl_plot_picked_unread /x/tb_ase.raw tran 0] [pcall ase::ui::lbl_plot_picked_unread /x/tb_ase.raw {} 0]] \
        [list {ase: could not plot from tb_ase.raw: nothing was read as its tran analysis; the viewer shows what it showed. Run the simulation again, or pick a result in Results > Select.} \
              {ase: could not plot from tb_ase.raw: nothing was read; the viewer shows what it showed. Run the simulation again, or pick a result in Results > Select.}]
    check "OP6 the digital clause is one sentence for the plot button and for the two plots sent from the schematic, and what a refusal gains under a pick names the file and the cure" \
        [list [pcall ase::ui::lbl_plot_picked_digital] \
              [expr {[pcall ase::ui::lbl_plot_picked /x/f12foo.raw 1 1] eq "[pcall ase::ui::lbl_plot_picked /x/f12foo.raw]. [pcall ase::ui::lbl_plot_picked_digital]"}] \
              [pcall ase::ui::lbl_plot_picked_from /x/f12foo.raw]] \
        [list {The run's digital waveforms are not drawn from a picked file: select Last run in Results > Select and plot again to see them} 1 \
              {; it was read from f12foo.raw, the file picked in Results > Select: select Last run in Results > Select to plot from the session's run}]
    set key [ov_session op6d tbop6d {} 1.0]
    set ::ov_said {}
    set r [pcall ase::ui::plot_picked_digital_say $key {Direct Plot} /x/f12foo.raw]
    check "OP6 ...and a session whose run left no digital result says nothing of digital waveforms" \
        [list [llength [pcall ase::last_vcdfiles $key]] $r [lsearch -all -inline -glob $::ov_said {*digital waveforms*}]] {0 0 {}}
    set ::ov_said {}
    set r [pcall ase::ui::plot_outputs $key]
    check "OP6 the plot button with no viewer up and no row ticked reads nothing, and that is not a file that could not be plotted: nothing says so" \
        [list $r [pcall wviewer::window_for $key] [lsearch -all -inline -glob $::ov_said {ase: could not plot*}]] {1 {} {}}
    catch {ase::session_close $key}
    ## the key of Plot Difference on a session that never ran (the mode it may
    ## arm on an arm with a display is ended at once)
    set key [ov_session op6c tbop6c {} {}]
    set ::ov_said {}
    pcall ase::ui::plot_difference $key tran
    catch {ase::ui::sod_end $key}
    set first [llength [lsearch -all -glob $::ov_said {*no simulation results yet*run first*}]]
    pcall ase::result_sel_note $key $other
    pcall ase::ui::rsel_note $key $other tran path
    set ::ov_said {}
    set r [pcall ase::ui::plot_difference $key tran]
    catch {ase::ui::sod_end $key}
    check "OP6 the key of Plot Difference on a session that never ran says to run first; with a file picked by path it does not (it did): it asks that file, and arms where there is a canvas to arm on" \
        [list $first [llength [lsearch -all -glob $::ov_said {*run first*}]] [expr {$r eq $GUI}]] {1 0 1}
    catch {ase::session_close $key}

    ## --- the check of the third round of repairs (the driver's repairs) ------
    check "OP6 the signatures of what those repairs added or widened: how many kept traces stay; the note of how many followed, which fills a variable when one is named; the line of a plot whose kept waveforms follow, with how many later versions went (none unless said); what a refusal gains under a pick, with a Last run to select unless said; the sentence of a file that gave nothing, where the viewer shows what it showed unless said; whether a session has a Last run to select" \
        [list [pcall info args wviewer::held_stay] [pcall info args wviewer::kept_followed] \
              [pcall apply {{} { list [info default wviewer::kept_followed goneVar d] $d }}] \
              [pcall info args ase::ui::plot_follow_text] [pcall apply {{} { list [info default ase::ui::plot_follow_text gone d] $d }}] \
              [pcall info args ase::ui::lbl_plot_picked_from] [pcall apply {{} { list [info default ase::ui::lbl_plot_picked_from lastrun d] $d }}] \
              [pcall info args ase::ui::lbl_plot_picked_unread] [pcall apply {{} { list [info default ase::ui::lbl_plot_picked_unread same d] $d }}] \
              [pcall info args ase::ui::plot_lastrun_there]] \
        {all {token goneVar} {1 {}} {what n gone} {1 0} {path lastrun} {1 1} {path type picked same} {1 1} key}
    ## how many kept traces stay on screen once every pin is off. `sa`: a
    ## waveform kept alone. `sb`: a waveform with a version kept on each of two
    ## earlier runs. `sc`: a waveform kept on an earlier run, with a later
    ## version that follows the result. `sd`: a trace that follows the result
    set h1 /r/tb_ase.raw@held1
    set h2 /r/tb_ase.raw@held2
    set sa [strip [tr v(a) rawfile $h1 sim_type tran]]
    set sb [strip [tr v(b) rawfile $h1 sim_type tran ovl 1] [tr v(b) rawfile $h2 sim_type tran ovl 1 ogen 1 shade +40]]
    set sc [strip [tr v(c) rawfile $h1 sim_type tran ovl 1] [tr v(c) ovl 1 ogen 1 shade +40]]
    set sd [strip [tr v(d)]]
    check "OP6 held_stay, how many kept traces stay once every pin is off: a waveform kept alone stays; of two versions kept on two earlier runs the first stays and the later one goes with its pin; a kept version stays when the version that goes is the one that followed the result; a trace that follows the result is none; the four strips together, of which four traces are kept; no strip, none" \
        [list [pcall wviewer::held_stay [list $sa]] [pcall wviewer::held_stay [list $sb]] [pcall wviewer::held_stay [list $sc]] \
              [pcall wviewer::held_stay [list $sd]] [pcall wviewer::held_stay [list $sa $sb $sc $sd]] \
              [pcall wviewer::held_count [list $sa $sb $sc $sd]] [pcall wviewer::held_stay {}]] \
        {1 1 1 0 3 4 0}
    ## the note of how many kept traces followed a read, as its two writers
    ## leave it (wviewer::kept_follow, wviewer::hold_manual): `{traces versions}`
    set tok op6/followed
    set ::wviewer::followed($tok) {2 1}
    set gone ?
    set pair [list [pcall wviewer::kept_followed $tok gone] $gone]
    set gone ?
    lappend pair [pcall wviewer::kept_followed $tok gone] $gone
    set ::wviewer::followed($tok) 3
    set gone ?
    set plain [list [pcall wviewer::kept_followed $tok gone] $gone [info exists ::wviewer::followed($tok)]]
    set ::wviewer::followed($tok) {2 1}
    set bare [list [pcall wviewer::kept_followed $tok] [pcall wviewer::kept_followed $tok]]
    set ::wviewer::followed($tok) {4 many}
    set gone ?
    set odd [list [pcall wviewer::kept_followed $tok gone] $gone]
    check "OP6 kept_followed, the note of how many kept traces followed a read: a note of two traces and one later version taken out gives both, and the note is taken: asked again, none of either; a note that is a plain number gives it, and no version; asked with no variable to fill, the traces alone, once; a count of versions that is no number reads as none" \
        [list $pair $plain $bare $odd] {{2 1 0 0} {3 0 0} {2 0} {4 0}}
    check "OP6 the line a plot says when kept waveforms follow a read of another analysis: for one trace and for two; with one later version taken out and with two, in a second clause as Ctrl-R says it; no trace, no line, whatever went; a count of versions that is no number adds nothing" \
        [list [pcall ase::ui::plot_follow_text {Direct Plot} 1] [pcall ase::ui::plot_follow_text {Auto Plot} 2 0] \
              [pcall ase::ui::plot_follow_text {Direct Plot} 1 1] [pcall ase::ui::plot_follow_text {Plot Difference} 2 2] \
              [pcall ase::ui::plot_follow_text {Auto Plot} 0 2] [pcall ase::ui::plot_follow_text {Auto Plot} 1 many]] \
        [list {Direct Plot: the result read is of another analysis, so 1 trace kept on an earlier run shows it again.} \
              {Auto Plot: the result read is of another analysis, so 2 traces kept on an earlier run show it again.} \
              {Direct Plot: the result read is of another analysis, so 1 trace kept on an earlier run shows it again; 1 later version of a waveform was taken out.} \
              {Plot Difference: the result read is of another analysis, so 2 traces kept on an earlier run show it again; 2 later versions of waveforms were taken out.} \
              {} {Auto Plot: the result read is of another analysis, so 1 trace kept on an earlier run shows it again.}]
    ## ...and the two together, as a plot says it after its load: the note
    ## planted for a session with no viewer
    set key [ov_session op6f tbop6f {} 1.0]
    set ::wviewer::followed($key) {2 1}
    set ::ov_said {}
    set r [list [pcall ase::ui::plot_follow_say $key {Auto Plot} 1] [pcall ase::ui::plot_follow_say $key {Auto Plot} 1]]
    set said $::ov_said
    set ::wviewer::followed($key) {2 1}
    set ::ov_said {}
    lappend r [pcall ase::ui::plot_follow_say $key {Auto Plot} 0] [info exists ::wviewer::followed($key)]
    check "OP6 ...said after a plot's load: a note of two traces and one version is one line with both, said once (the second asking finds no note); after a load that read nothing the note is taken and nothing is said" \
        [list $r $said $::ov_said] \
        [list {2 0 0 0} [list {Auto Plot: the result read is of another analysis, so 2 traces kept on an earlier run show it again; 1 later version of a waveform was taken out.}] {}]
    ## the sentences that named a cure which could not be done, or a state that
    ## was not so
    set has [pcall ase::ui::plot_lastrun_there $key]
    file delete $::ov_raw
    check "OP6 what a refusal gains under a pick: with a Last run to select, the picked file and that cure, as it was; for a session with no results file of its own on disk, the picked file alone. A session has a Last run to select while its results file is on disk, and a token with no session has none" \
        [list [pcall ase::ui::lbl_plot_picked_from /x/f12foo.raw 1] [pcall ase::ui::lbl_plot_picked_from /x/f12foo.raw 0] \
              $has [pcall ase::ui::plot_lastrun_there $key] [pcall ase::ui::plot_lastrun_there ov_no_session]] \
        [list {; it was read from f12foo.raw, the file picked in Results > Select: select Last run in Results > Select to plot from the session's run} \
              {; it was read from f12foo.raw, the file picked in Results > Select} 1 0 0]
    catch {ase::session_close $key}
    check "OP6 the sentence of a file that gave nothing to read, said after a press that took ASE-L's rows out (no row was ticked): it does not say the viewer shows what it showed, for a picked file and for the session's own; said with a row ticked, both say it, as they did" \
        [list [pcall ase::ui::lbl_plot_picked_unread /x/chg.raw tran 1 0] [pcall ase::ui::lbl_plot_picked_unread /x/tb_ase.raw ac 0 0] \
              [pcall ase::ui::lbl_plot_picked_unread /x/chg.raw tran 1 1] [pcall ase::ui::lbl_plot_picked_unread /x/tb_ase.raw ac 0 1]] \
        [list {ase: could not plot from chg.raw, the file picked in Results > Select: nothing was read as its tran analysis. Pick a result again in Results > Select.} \
              {ase: could not plot from tb_ase.raw: nothing was read as its ac analysis. Run the simulation again, or pick a result in Results > Select.} \
              {ase: could not plot from chg.raw, the file picked in Results > Select: nothing was read as its tran analysis; the viewer shows what it showed. Pick a result again in Results > Select.} \
              {ase: could not plot from tb_ase.raw: nothing was read as its ac analysis; the viewer shows what it showed. Run the simulation again, or pick a result in Results > Select.}]
}

# =============================================================================
# OP7 -- TWO PURE HELPERS OF THE LAST CHECK'S REPAIRS
# =============================================================================
group OP7 {
    check "OP7 a modifier or a lock key pressed alone: either Shift, Control, Alt, Meta, Super and Hyper, the lock keys, AltGr and its kin, the group keys, Mode_switch, the compose key" \
        [lmap k {Shift_L Shift_R Control_L Control_R Alt_L Alt_R Meta_L Meta_R Super_L Super_R Hyper_L Hyper_R
                 Caps_Lock Num_Lock Scroll_Lock Shift_Lock ISO_Level3_Shift ISO_Level5_Shift ISO_Level3_Latch
                 ISO_Group_Shift ISO_Next_Group ISO_Prev_Group_Lock ISO_Lock Mode_switch Multi_key} {wviewer::key_is_modifier $k}] \
        {1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1}
    check "OP7 ...and what is none: what Shift-Tab sends, Tab, a letter, Return, Escape, a function key, a key the keymap does not name" \
        [lmap k {ISO_Left_Tab Tab a Return Escape F5 ?? Shift Lock ISO_Enter Super} {wviewer::key_is_modifier $k}] \
        {0 0 0 0 0 0 0 0 0 0 0}
    ## the strip records of a view, for the strip ASE-L's row comes back to
    set kept [tr v(a) byase 1 rawfile /r/x.raw@held2 sim_type tran ovl 1]
    set keptv [tr v(a) byase 1 rawfile /r/x.raw@held3 sim_type tran ovl 1 ogen 1 shade +40]
    set hand [tr v(b) rawfile /r/x.raw@held2 sim_type tran]
    set own [tr v(c) byase 1]
    set file [tr v(d) byase 1 rawfile /r/other.raw sim_type tran]
    set recs [list [dict create x {1 2 0} tr [list $kept $keptv $hand]] [dict create x {3 4 0} tr [list $own $file]] \
                   [dict create x {5 6 0} tr [list $kept]]]
    set got [wviewer::recs_owned_plain $recs]
    check "OP7 ASE-L's own traces that are kept are named as before the pin, and marked; a kept trace made by hand, ASE-L's trace that is not kept and one on a file of its own are left" \
        [list [lmap t [dict get [lindex $got 0] tr] {list [dict exists $t rawfile] [dict exists $t sim_type] [wviewer::dget $t waskept {}]}] \
              [expr {[dict get [lindex $got 1] tr] eq [list $own $file]}] [dict get [lindex $got 0] x]] \
        {{{0 0 1} {0 0 1} {1 1 {}}} 1 {1 2 0}}
    check "OP7 ...so the row that comes back is the same trace to the view's matching, and its strip one whose traces changed, never the same strip" \
        [list [expr {[wviewer::trace_key [lindex [dict get [lindex $got 0] tr] 0]] eq [wviewer::trace_key [tr v(a) byase 1]]}] \
              [wviewer::view_map [list [dict get [lindex $got 2] tr]] [list [list [tr v(a) byase 1]]]] \
              [wviewer::view_map [list [dict get [lindex $recs 2] tr]] [list [list [tr v(a) byase 1]]]]] \
        {1 {{0 changed}} {{-1 {}}}}
    check "OP7 a range of records: the others are left; a range that is no two integers leaves all" \
        [list [expr {[lindex [wviewer::recs_owned_plain $recs 2 2] 0] eq [lindex $recs 0]}] \
              [expr {[lindex [wviewer::recs_owned_plain $recs 2 2] 2] ne [lindex $recs 2]}] \
              [expr {[wviewer::recs_owned_plain $recs x 2] eq $recs}] [wviewer::recs_owned_plain {}] \
              [expr {[wviewer::recs_owned_plain [list {} notadict(] 0 1] eq [list {} notadict(]}]] \
        {1 1 1 {} 1}
}

# =============================================================================
# OP8 -- THE USER'S RULING OF 2026-11-26: WHETHER A PLOT SENT FROM THE
# SCHEMATIC KEEPS THE WAVEFORMS BEFORE IT READS (the act is OV30 and OV31)
# =============================================================================
group OP8 {
    check "OP8 the decision's arguments, by info args: the database in view, its analysis, the analysis read, whether the data in view is the result; and the keep's, whose digital databases may be left out and whose run since the read is not known unless said" \
        [list [info args wviewer::plot_keep_wanted] [info args wviewer::plot_keep] \
              [pcall apply {{} { list [info default wviewer::plot_keep vcdfiles d] $d }}] \
              [pcall apply {{} { list [info default wviewer::plot_keep newer d] $d }}]] \
        {{cur ct sim_type shows} {token rawfile sim_type vcdfiles newer} {1 {}} {1 0}}
    set db {/r/tb_ase.raw tran}
    check "OP8 another run of the analysis in view is kept; the result in view, nothing loaded and another analysis are not" \
        [list [wviewer::plot_keep_wanted $db tran tran 0] [wviewer::plot_keep_wanted $db tran tran 1] \
              [wviewer::plot_keep_wanted {} {} tran 0] [wviewer::plot_keep_wanted $db tran ac 0]] {1 0 0 0}
    ## (the review of the fifth choice: an analysis the session does not name is
    ## resolved before the decision, by wviewer::plot_read_type below, so {} here
    ## is a read whose analysis cannot be told at all, which hold_settle settles)
    check "OP8 ...and an analysis that cannot be told before the read, or that the data in view does not name, does not count as another" \
        [list [wviewer::plot_keep_wanted $db tran {} 0] [wviewer::plot_keep_wanted $db {} tran 0]] {1 1}
}

# =============================================================================
# OP9 -- THE REVIEW OF THE FIFTH CHOICE: the analysis a read brings, the X of a
# kept strip, the view of a kept strip at new data, and the undo history
# pinned as the model (the acts are OV32's)
# =============================================================================
proc op9_sig {args} { return [dict create x {{} {} 0} y {{} {} 0} tr $args] }
group OP9 {
    check "OP9 the signatures of the procs the review added" \
        [list [pcall info args wviewer::plot_read_type] [pcall info args wviewer::x_kept_resolve] \
              [pcall info args wviewer::hist_pin_stack] [pcall info args wviewer::hist_pin] \
              [pcall info args wviewer::result_rewritten] [pcall info args wviewer::read_ms] \
              [pcall info args ase::ui::run_after_read] [pcall info args wviewer::view_mark_held]] \
        {{sim_type analyses} {sigs cur} {st map have loaded texts} {token map given} {token rf} token key view}
    check "OP9 the analysis a read brings: the one it names; else the first the file holds, which the engine reads; else none" \
        [list [pcall wviewer::plot_read_type tran {ac tran}] [pcall wviewer::plot_read_type {} {ac tran}] \
              [pcall wviewer::plot_read_type {} {}]] {tran ac {}}
    set rt [pcall wviewer::plot_read_type {} {ac}]
    check "OP9 ...so a read that names no analysis of a file that holds AC alone, while a transient is in view, keeps nothing (it kept, asked about {})" \
        [list $rt [pcall wviewer::plot_keep_wanted {/r/tb_ase.raw tran} tran $rt 0]] {ac 0}
    set cur {/r/tb_ase.raw tran}
    set kept [tr v(out) rawfile /r/tb_ase.raw@held1 sim_type tran]
    set plain [tr v(vb)]
    set rs [pcall wviewer::x_kept_resolve [list [op9_sig $kept] [op9_sig $plain]] $cur]
    check "OP9 x_kept_resolve: a trace kept on an earlier run of the data now current reads as a trace of it, which names none; the strip of a trace that names none is handed back as it is" \
        [list [pcall dict get [lindex [pcall dict get [lindex $rs 0] tr] 0] expr] \
              [pcall dict exists [lindex [pcall dict get [lindex $rs 0] tr] 0] rawfile] \
              [pcall dict exists [lindex [pcall dict get [lindex $rs 0] tr] 0] sim_type] \
              [expr {[lindex $rs 1] eq [op9_sig $plain]}]] {v(out) 0 0 1}
    check "OP9 ...so the kept strip and a strip of a net picked from the new run have the same X (x_same), which they had not before it" \
        [list [pcall wviewer::x_same [lindex $rs 0] [lindex $rs 1]] \
              [pcall wviewer::x_same [op9_sig $kept] [op9_sig $plain]]] {1 0}
    set other [list [tr v(out) rawfile /r/b.raw@held1 sim_type tran] [tr v(out) rawfile /r/tb_ase.raw@held2 sim_type ac] \
                    [tr v(out) rawfile /r/tb_ase.raw@heldx3 sim_type tran] [tr v(out) rawfile /r/tb_ase.raw sim_type tran]]
    check "OP9 ...a trace kept on another file, of another analysis, one that named its file itself, and one of a file that is not kept stay as they are; nothing changes with no data current" \
        [list [expr {[pcall wviewer::x_kept_resolve [list [op9_sig {*}$other]] $cur] eq [list [op9_sig {*}$other]]}] \
              [expr {[pcall wviewer::x_kept_resolve [list [op9_sig $kept]] {}] eq [list [op9_sig $kept]]}]] {1 1}
    ## view_new_data: a strip whose every trace is kept keeps its whole view
    set vcur {x1 6e-9 x2 8e-9 y1 0.5 y2 1 ypos1 0 ypos2 1 dataset -1}
    set vleft {x1 0 x2 1e-8 y1 0.5 y2 1 ypos1 0 ypos2 1}
    set was {type tran x0 time cur {/r/tb_ase.raw@held1 tran}}
    set now {type tran x0 time cur {/r/tb_ase.raw tran}}
    set rk [dict create x {{} {} 0} y {{} {} 0} tr [list $kept] left $vleft cur $vcur]
    set rm [dict create x {{} {} 0} y {{} {} 0} tr [list $kept [tr v(in)]] left $vleft cur $vcur]
    set mk [pcall wviewer::view_mark_held [list $rk $rm [dict create tr {}] {a b c}]]
    check "OP9 view_mark_held: the record whose every trace is kept is marked; one with a trace that follows the read, one with no trace and one that is no dict are not" \
        [list [pcall dict get [pcall lindex $mk 0] heldsame] [pcall dict exists [pcall lindex $mk 1] heldsame] \
              [pcall dict exists [pcall lindex $mk 2] heldsame] [pcall lindex $mk 3]] {1 0 0 {a b c}}
    set nd [pcall wviewer::view_new_data [list [dict replace $rk heldsame 1] $rk $rm] $was $now]
    check "OP9 view_new_data: a marked strip is handed back as it is, less the mark (its Y, which nobody moved, is not fitted again over its zoomed X); the same record with no mark (every load of new data marks such a strip, wviewer::attach_raw) and a strip with a trace that follows the read are judged as new data (X with xnew, no Y)" \
        [list [expr {[pcall lindex $nd 0] eq $rk}] [pcall dict get [pcall lindex $nd 1] cur] [pcall dict get [pcall lindex $nd 2] cur]] \
        [list 1 {x1 6e-9 x2 8e-9 xnew 1} {x1 6e-9 x2 8e-9 xnew 1}]
    ## hist_pin_stack: the undo steps pinned as the model
    set map [dict create {} {/r/tb_ase.raw@held1 tran} {/r/tb_ase.raw tran} /r/tb_ase.raw@held1]
    set snap [list [list [strip [tr v(out)] [tr v(gone)]] [strip [tr v(in) rawfile /r/tb_ase.raw sim_type tran]]] 0]
    set ps [pcall wviewer::hist_pin_stack [list $snap [list {} 0]] $map {v(out)}]
    check "OP9 hist_pin_stack: in each undo step a trace that names no database is pinned to the kept name when the kept data holds its vector, one that named the kept file follows its name; a trace of a vector the data lacks, and a step with nothing to pin, stay" \
        [list [pcall ov_marks [pcall lindex $ps 0 0 0]] [pcall lindex $ps 0 1] [pcall lindex $ps 1]] \
        [list [list [list {v(out) /r/tb_ase.raw@held1 {} {} {}} {v(gone) {} {} {} {}}] [list {v(in) /r/tb_ase.raw@held1 {} {} {}}]] \
              [list {} 0] 1]
    ## --- the repairs made when the change was brought into this tree (the
    ## acts are OV33's) ---
    ## a step pinned at an earlier keep, whose kept copy is gone
    set map2 [dict create {} {/r/tb_ase.raw@held2 tran}]
    set snap2 [list [list [strip [tr v(out) rawfile /r/tb_ase.raw@held1 sim_type tran] [tr v(in) rawfile /r/tb_ase.raw@held2 sim_type tran] \
                                 [tr v(vb) rawfile /r/tb_ase.raw@held3 sim_type tran]]] 0]
    set ps2 [pcall wviewer::hist_pin_stack [list $snap2] $map2 {v(out) v(in) v(vb)} [list {/r/tb_ase.raw@held2 tran} {/r/tb_ase.raw@held3 tran}]]
    set ps3 [pcall wviewer::hist_pin_stack [list $snap2] $map2 {v(out) v(in) v(vb)}]
    check "OP9 hist_pin_stack: a trace an earlier keep pinned to a copy that is not loaded any more is pinned to this keep's copy (it stayed on the name that is gone, and came back at u on the result read since), a trace pinned to a copy still loaded stays on it, this keep's own copy or the copy of an earlier keep; with no list of what is loaded every pin is left as it is" \
        [list [pcall ov_marks [pcall lindex $ps2 0 0 0]] [pcall lindex $ps2 1] [expr {[pcall lindex $ps3 0] eq [list $snap2]}] [pcall lindex $ps3 1]] \
        [list [list [list {v(out) /r/tb_ase.raw@held2 {} {} {}} {v(in) /r/tb_ase.raw@held2 {} {} {}} {v(vb) /r/tb_ase.raw@held3 {} {} {}}]] 1 1 0]
    ## an expression trace is pinned only when its vector still holds its postfix
    set d1 [tr expr1 expr {v(vb) v(in) -}]
    set snap3 [list [list [strip $d1 [tr v(out)]]] 0]
    set po [pcall wviewer::hist_pin_stack [list $snap3] $map2 {expr1 v(out)} - [dict create expr1 {v(vb) v(out) -}]]
    set pt [pcall wviewer::hist_pin_stack [list $snap3] $map2 {expr1 v(out)} - [dict create expr1 {v(vb) v(in) -}]]
    set pn [pcall wviewer::hist_pin_stack [list $snap3] $map2 {expr1 v(out)}]
    check "OP9 hist_pin_stack: an expression trace of a step is left as it is when the vector of its name holds another expression now (it was pinned by the name, and came back drawing the other expression's numbers under its own legend name); it is pinned when the vector holds its own postfix, and when no record names the vector; a trace that is no expression is pinned by its name" \
        [list [pcall info args wviewer::hist_pin_own] [pcall ov_marks [pcall lindex $po 0 0 0]] [pcall ov_marks [pcall lindex $pt 0 0 0]] [pcall ov_marks [pcall lindex $pn 0 0 0]]] \
        [list {before after texts} [list [list {expr1 {} {} {} {}} {v(out) /r/tb_ase.raw@held2 {} {} {}}]] \
              [list [list {expr1 /r/tb_ase.raw@held2 {} {} {}} {v(out) /r/tb_ase.raw@held2 {} {} {}}]] \
              [list [list {expr1 /r/tb_ase.raw@held2 {} {} {}} {v(out) /r/tb_ase.raw@held2 {} {} {}}]]]
    ## a results path the node grammar cannot carry: its kept name spells it with `_`
    set skn [pcall wviewer::held_name {/r/my sims/tb_ase.raw} 1]
    set srs [pcall wviewer::x_kept_resolve [list [op9_sig [tr v(out) rawfile $skn sim_type tran]]] [list {/r/my sims/tb_ase.raw} tran]]
    check "OP9 x_kept_resolve: a trace kept on an earlier run of a results file in a directory with a space in its name is read as a trace of that data too (the kept name spells the path with _, and it was compared with the path as it is)" \
        [list $skn [pcall dict exists [lindex [pcall dict get [lindex $srs 0] tr] 0] rawfile]] {/r/my_sims/tb_ase.raw@held1 0}
}

# =============================================================================
# OP10 -- THE USER'S RULING ON OPEN 5: THE UNDO HISTORY AT EVERY DOOR THAT
# KEEPS. The procs that read and rewrite the steps of every tab (the acts are
# OV34's). The stacks are planted for a token that has no window: the tab
# shown is its second of two, so the first tab's stacks are the frozen ones.
# =============================================================================
group OP10 {
    check "OP10 the signatures: the pin takes the vectors a door found before its data moved, and asks the data itself when none are given; the stacks, the vectors and the kept copies of the history are asked by window; a rewrite takes a command over strips" \
        [list [pcall info args wviewer::hist_pin] [pcall apply {{} { list [info default wviewer::hist_pin given d] $d }}] \
              [pcall info args wviewer::hist_stacks] [pcall info args wviewer::hist_vecs] [pcall info args wviewer::hist_dbs] \
              [pcall info args wviewer::hist_rewrite_stack] [pcall info args wviewer::hist_rewrite] [pcall info args wviewer::hist_keep]] \
        {{token map given} {1 ?} token {token loaded} token {st fn} {token fn} {dbs sim_type order}}
    set k1 {/r/tb_ase.raw@held1 tran}
    set k2 {/r/tb_ase.raw@held2 tran}
    set o1 [tr v(out) rawfile /r/tb_ase.raw@held1 sim_type tran]
    set i2 [tr v(in) rawfile /r/tb_ase.raw@held2 sim_type tran]
    set x3 [tr v(d) rawfile /r/dig.vcd@heldx3 sim_type vcd]
    ## a step is {strips target} and may carry more after them
    set s1 [list [list [strip $o1 [tr v(vb)]] [strip $i2]] 0]
    set s2 [list [list [strip $x3] notadict(] 1 {a view}]
    set s3 [list [list [strip [tr v(vb)] [tr v(gone)]]] 0]
    ## hist_rewrite_stack, pure
    set rw [pcall wviewer::hist_rewrite_stack [list $s1 $s2 $s3] [list wviewer::held_plain_fn [list $k2]]]
    check "OP10 hist_rewrite_stack with held_plain_fn: in each step a trace pinned to a copy that is not to stay is made plain (one that named no database names none again, one that named a file names it again), a trace pinned to a copy that stays is left; what a step carries after its strips is kept, and the count is of the steps that changed" \
        [list [pcall ov_marks [pcall lindex $rw 0 0 0]] [pcall ov_marks [pcall lindex $rw 0 1 0]] \
              [pcall lrange [pcall lindex $rw 0 1] 1 end] [expr {[pcall lindex $rw 0 2] eq $s3}] [pcall lindex $rw 1]] \
        [list [list [list {v(out) {} {} {} {}} {v(vb) {} {} {} {}}] [list {v(in) /r/tb_ase.raw@held2 {} {} {}}]] \
              [list [list {v(d) /r/dig.vcd {} {} {}}] {}] {1 {a view}} 1 2]
    check "OP10 ...a rewrite that changes nothing hands the steps back as they are and counts none; no step, none" \
        [list [expr {[pcall wviewer::hist_rewrite_stack [list $s1 $s2 $s3] [list wviewer::held_plain_fn [list $k1 $k2 {/r/dig.vcd@heldx3 vcd}]]] eq [list [list $s1 $s2 $s3] 0]}] \
              [pcall wviewer::hist_rewrite_stack {} [list wviewer::held_plain_fn {}]]] {1 {{} 0}}
    ## hist_keep, pure: which of the history's kept copies a load keeps
    set hk [list $k1 {/r/tb_ase.raw@held4 ac} {/r/dig.vcd@heldx3 vcd} {/r/side.raw@heldx5 ac}]
    check "OP10 hist_keep: a load that reads a transient keeps the history's copies of the transient that was in view and lets a copy of its AC analysis go; a load that reads AC, the other way round; a copy of a database a trace named itself (a digital one, a file loaded beside the result) stays at both; a load that names no analysis keeps them all; no copy, none" \
        [list [pcall wviewer::hist_keep $hk tran] [pcall wviewer::hist_keep $hk ac] \
              [expr {[pcall wviewer::hist_keep $hk {}] eq $hk}] [pcall wviewer::hist_keep {} tran]] \
        [list [list $k1 {/r/dig.vcd@heldx3 vcd} {/r/side.raw@heldx5 ac}] \
              [list {/r/tb_ase.raw@held4 ac} {/r/dig.vcd@heldx3 vcd} {/r/side.raw@heldx5 ac}] 1 {}]
    ## the stacks of every tab, planted
    set tok op10/no/window
    catch {unset ::wviewer::undo_hist($tok)}
    catch {unset ::wviewer::redo_hist($tok)}
    check "OP10 a window with no history: no stack, no vector, no kept copy, and a rewrite changes no step" \
        [list [pcall wviewer::hist_stacks $tok] [pcall wviewer::hist_vecs $tok {}] [pcall wviewer::hist_dbs $tok] \
              [pcall wviewer::hist_rewrite $tok [list wviewer::held_plain_fn {}]]] {{} {} {} 0}
    set ::wviewer::undo_hist($tok) [list $s1]
    set ::wviewer::redo_hist($tok) [list $s3]
    set s4 [list [list [strip [tr v(x)]]] 0]
    set fro [dict create id 1 name one layout {sharedx 0 graphs {}} undo [list $s2] redo [list $s4]]
    set shn [dict create id 2 name two layout {sharedx 0 graphs {}} undo [list [list [list [strip [tr v(stale)]]] 0]] redo {}]
    set ::wviewer::tabstash($tok) [list $fro $shn]
    set ::wviewer::curtab($tok) 1
    check "OP10 hist_stacks: the undo and the redo stack of the tab shown, then the two frozen with each other tab; the record of the tab shown, whose stacks are the live ones, is passed over" \
        [pcall wviewer::hist_stacks $tok] [list [list $s1] [list $s3] [list $s2] [list $s4]]
    check "OP10 hist_vecs, the vectors of the steps' traces that would draw from the data in view: with nothing said to be loaded, every trace that names no database or is pinned to a copy of the data that was in view, each vector once, the frozen tab's too (a trace that named a file itself would name it again, and does not count); with every copy loaded, only the traces that name no database; with one copy gone, the trace pinned to it too" \
        [list [pcall wviewer::hist_vecs $tok {}] [pcall wviewer::hist_vecs $tok [list $k1 $k2 {/r/dig.vcd@heldx3 vcd}]] \
              [pcall wviewer::hist_vecs $tok [list $k2 {/r/dig.vcd@heldx3 vcd}]]] \
        {{v(gone) v(in) v(out) v(vb) v(x)} {v(gone) v(vb) v(x)} {v(gone) v(out) v(vb) v(x)}}
    check "OP10 hist_dbs: the kept copies the steps are pinned to, each once, with the analysis, the frozen tab's too" \
        [pcall wviewer::hist_dbs $tok] [list $k1 $k2 {/r/dig.vcd@heldx3 vcd}]
    set n [pcall wviewer::hist_rewrite $tok [list wviewer::held_plain_fn [list $k2]]]
    check "OP10 hist_rewrite: the same over every stack of every tab: the step of the tab shown and the step frozen with the other tab are rewritten, the record of the tab shown is left, and two steps changed" \
        [list $n [pcall wviewer::hist_dbs $tok] [pcall ov_marks [pcall lindex $::wviewer::undo_hist($tok) 0 0]] \
              [pcall ov_marks [pcall lindex [pcall dict get [pcall lindex $::wviewer::tabstash($tok) 0] undo] 0 0]] \
              [expr {[pcall lindex $::wviewer::tabstash($tok) 1] eq $shn}] [expr {$::wviewer::redo_hist($tok) eq [list $s3]}]] \
        [list 2 [list $k2] [list [list {v(out) {} {} {} {}} {v(vb) {} {} {} {}}] [list {v(in) /r/tb_ase.raw@held2 {} {} {}}]] \
              [list [list {v(d) /r/dig.vcd {} {} {}}] {}] 1 1]
    catch {unset ::wviewer::undo_hist($tok)}
    catch {unset ::wviewer::redo_hist($tok)}
    catch {unset ::wviewer::tabstash($tok)}
    catch {unset ::wviewer::curtab($tok)}

    ## --- the repairs of the review of the rulings (H1, H3, W6) ----------------
    check "OP10 the signatures of the procs the repairs added: the pin by the kind of a keep, over a window and over a stack; the pin with the map the last keep left; the two halves of hist_keep; the copies the bound let go; the history after a load; the sweep of the table of kept names" \
        [list [pcall info args wviewer::hist_pin_kind] [pcall info args wviewer::hist_pin_stack_kind] \
              [pcall info args wviewer::hist_pin_last] [pcall apply {{} { list [info default wviewer::hist_pin_last kind d] $d }}] \
              [pcall info args wviewer::hist_of_type] [pcall info args wviewer::hist_newest] [pcall info args wviewer::hist_let] \
              [pcall info args wviewer::hist_after_load] [pcall info args wviewer::held_forget_gone]] \
        {{kind token map given} {kind st map have loaded texts} {token kind} {1 1} {dbs sim_type} {dbs n order} token {token let dropall} {token loaded}}
    set mp [dict create {} {/r/tb_ase.raw@held7 tran}]
    ## H3: the steps pinned by the kind of the keep. A strip of ASE-L's (`auto`
    ## and `own`) with ASE-L's row and a trace made by hand, and a strip with
    ## the two versions of a waveform, the later one following the result
    set own [dict create auto 1 own 1 traces [list [tr v(out) byase 1] [tr v(vb)]]]
    set ver [strip [tr v(in) rawfile /r/tb_ase.raw@held1 sim_type tran ovl 1] [tr v(in) ovl 1 ogen 1 shade +40]]
    set sk [list [list $own $ver] 0]
    set hv {v(out) v(vb) v(in)}
    set k0 [pcall wviewer::hist_pin_stack_kind 0 [list $sk] $mp $hv]
    set k2 [pcall wviewer::hist_pin_stack_kind 2 [list $sk] $mp $hv]
    set k1 [pcall wviewer::hist_pin_stack_kind 1 [list $sk] $mp $hv]
    check "OP10 hist_pin_stack_kind, the steps pinned AS THE MODEL WAS. Kind 0 (the plot of a finished run under Replace): the trace made by hand and the version that follows are pinned, ASE-L's own row is left to follow the run. Kind 2 (a load that keeps the versions alone): the version only. Kind 1 (a Direct Plot, Alt-Shift-P, Results > Select): every trace, which is what hist_pin_stack answers" \
        [list [pcall ov_marks [pcall lindex $k0 0 0 0]] [pcall ov_marks [pcall lindex $k2 0 0 0]] [pcall ov_marks [pcall lindex $k1 0 0 0]] \
              [expr {$k1 eq [pcall wviewer::hist_pin_stack [list $sk] $mp $hv]}]] \
        [list [list [list {v(out) {} {} {} {}} {v(vb) /r/tb_ase.raw@held7 {} {} {}}] [list {v(in) /r/tb_ase.raw@held1 1 {} {}} {v(in) /r/tb_ase.raw@held7 1 1 +40}]] \
              [list [list {v(out) {} {} {} {}} {v(vb) {} {} {} {}}] [list {v(in) /r/tb_ase.raw@held1 1 {} {}} {v(in) /r/tb_ase.raw@held7 1 1 +40}]] \
              [list [list {v(out) /r/tb_ase.raw@held7 {} {} {}} {v(vb) /r/tb_ase.raw@held7 {} {} {}}] [list {v(in) /r/tb_ase.raw@held1 1 {} {}} {v(in) /r/tb_ase.raw@held7 1 1 +40}]] 1]
    ## W6: the bound. Five runs kept in turn, a saved result between them, and
    ## the digital database of three of the runs
    set r3 {/r/tb_ase.raw@held3 tran}
    set r5 {/r/tb_ase.raw@held5 tran}
    set r8 {/r/tb_ase.raw@held8 tran}
    set g6 {/r/saved/gold/tb_ase.raw@held6 tran}
    set d4 {/r/dig.vcd@heldx4 vcd}
    set d7 {/r/dig.vcd@heldx7 vcd}
    set d9 {/r/dig.vcd@heldx9 vcd}
    set e2 {/r/side.raw@heldx2 tran}
    set all [list $r3 $d4 $r5 $g6 $d7 $r8 $d9 $e2 {/r/plain.raw tran}]
    check "OP10 hist_newest, the bound: of the copies of results that were in view the two newest stay, whichever file they were read from (a saved result counts with the runs); of the copies of a database a trace named itself the two newest of each file; a name that is no kept name stays; the order is the one given" \
        [pcall wviewer::hist_newest $all 2] [list $g6 $d7 $r8 $d9 $e2 {/r/plain.raw tran}]
    check "OP10 ...one: the newest of each; none: only what is no kept name; a bound that is no whole number of 0 or more, and fewer copies than the bound: all of them; no copy, none" \
        [list [pcall wviewer::hist_newest $all 1] [pcall wviewer::hist_newest $all 0] \
              [expr {[pcall wviewer::hist_newest $all {}] eq $all}] [expr {[pcall wviewer::hist_newest $all -1] eq $all}] \
              [expr {[pcall wviewer::hist_newest $all 9] eq $all}] [pcall wviewer::hist_newest {} 2]] \
        [list [list $r8 $d9 $e2 {/r/plain.raw tran}] [list {/r/plain.raw tran}] 1 1 1 {}]
    check "OP10 the bound is a namespace variable beside the undo depth, and stands at two" \
        [list [info exists ::wviewer::hist_copies] [pcall set ::wviewer::hist_copies] [info exists ::wviewer::undo_depth]] {1 2 1}
    set was $::wviewer::hist_copies
    set ac [list $r3 {/r/tb_ase.raw@held4 ac} $r5 $r8]
    set h2 [pcall wviewer::hist_keep $ac tran]
    set ::wviewer::hist_copies 1
    set h1 [pcall wviewer::hist_keep $ac tran]
    set ::wviewer::hist_copies {}
    set h0 [pcall wviewer::hist_keep $ac tran]
    set ::wviewer::hist_copies $was
    check "OP10 hist_keep reads it: of the history's own copies of the analysis the load reads, the two newest; with the variable at one, the newest; with no bound set, all of that analysis (hist_of_type, the rule of the analysis alone)" \
        [list $h2 $h1 $h0 [expr {$h0 eq [pcall wviewer::hist_of_type $ac tran]}]] \
        [list [list $r5 $r8] [list $r8] [list $r3 $r5 $r8] 1]
    ## the copies the bound let go, and what a later keep makes of their steps
    set tok op10/let/go
    set ::wviewer::held($tok) [dict create \
        /r/tb_ase.raw@held3 [dict create path /r/tb_ase.raw type tran when 1 saved {} file {} let 1] \
        /r/tb_ase.raw@held5 [dict create path /r/tb_ase.raw type tran when 2 saved {} file {}]]
    set s3 [list [list [strip [tr v(a3) rawfile /r/tb_ase.raw@held3 sim_type tran]]] 0]
    set s5 [list [list [strip [tr v(a5) rawfile /r/tb_ase.raw@held5 sim_type tran]]] 0]
    set s9 [list [list [strip [tr v(a9) rawfile /r/tb_ase.raw@held9 sim_type tran] [tr v(p)]]] 0]
    set ::wviewer::undo_hist($tok) [list $s3 $s5 $s9]
    check "OP10 hist_let: the records the bound marked, with their analysis; a window with no table, none" \
        [list [pcall wviewer::hist_let $tok] [pcall wviewer::hist_let op10/no/table]] [list [list $r3] {}]
    check "OP10 hist_vecs passes over a trace pinned to a copy the bound let go: with nothing said to be loaded, the vectors of the traces that name no database and of the ones pinned to any other copy that is gone; with that other copy loaded, of the plain trace alone" \
        [list [pcall wviewer::hist_vecs $tok {}] [pcall wviewer::hist_vecs $tok [list $r5 {/r/tb_ase.raw@held9 tran}]]] {{v(a5) v(a9) v(p)} v(p)}
    ## the sweep of the table: nothing is loaded here, so a record stays only
    ## while a step names its copy
    set n1 [pcall wviewer::held_forget_gone $tok {}]
    set left1 [pcall dict keys $::wviewer::held($tok)]
    set ::wviewer::undo_hist($tok) [list $s9]
    set n2 [pcall wviewer::held_forget_gone $tok [list $r5]]
    set left2 [pcall dict keys $::wviewer::held($tok)]
    set n3 [pcall wviewer::held_forget_gone $tok {}]
    check "OP10 held_forget_gone: while a step names each copy no record goes; with the steps gone, the record of a copy that is not loaded goes and the record of one that is loaded stays; with that one unloaded too, the table is empty" \
        [list $n1 $left1 $n2 $left2 $n3 [pcall dict size $::wviewer::held($tok)]] \
        {0 {/r/tb_ase.raw@held3 /r/tb_ase.raw@held5} 1 /r/tb_ase.raw@held5 1 0}
    catch {unset ::wviewer::held($tok)}
    catch {unset ::wviewer::undo_hist($tok)}

    ## --- the repairs of the second review of the rulings (H2-1, H2-3) ---------
    check "OP10 the signatures of what the second round of repairs added: the vectors of the history by the kind of a keep; which keep of its window made each kept copy, and the count for the next keep; the bound and hist_keep take that order, and none is given unless a caller hands it in" \
        [list [pcall info args wviewer::hist_vecs_kind] [pcall info args wviewer::held_order] [pcall info args wviewer::held_seq] \
              [pcall apply {{} { list [info default wviewer::hist_newest order d] $d }}] \
              [pcall apply {{} { list [info default wviewer::hist_keep order d] $d }}]] \
        {{kind token loaded} token token {1 {}} {1 {}}}
    ## H2-3: a file state kept a second time answers to the name it had, so the
    ## copy kept last can carry the lowest number. Three runs kept in turn
    ## (held3, held5, held8), then a saved result kept again under held2
    set g2 {/r/saved/gold/tb_ase.raw@held2 tran}
    set seen [list $r3 $r5 $g2 $r8]
    set ord [dict create /r/tb_ase.raw@held3 1 /r/tb_ase.raw@held5 2 /r/tb_ase.raw@held8 3 /r/saved/gold/tb_ase.raw@held2 4]
    check "OP10 hist_newest with the order the copies were kept in: the two kept last stay, and the saved result that was kept last of all is one of them although its name carries the lowest number (counted by the number in the name it went, and the run kept before the newest stayed: what the answer is when no order is given); with a bound of one, the copy kept last alone; a name the order does not hold counts by the number in its name; hist_keep hands the order on" \
        [list [pcall wviewer::hist_newest $seen 2 $ord] [pcall wviewer::hist_newest $seen 2] [pcall wviewer::hist_newest $seen 1 $ord] \
              [pcall wviewer::hist_newest $seen 2 [dict remove $ord /r/tb_ase.raw@held8]] [pcall wviewer::hist_keep $seen tran $ord]] \
        [list [list $g2 $r8] [list $r5 $r8] [list $g2] [list $g2 $r8] [list $g2 $r8]]
    set tok op10/seq
    set ::wviewer::held($tok) [dict create \
        /r/tb_ase.raw@held3 [dict create path /r/tb_ase.raw type tran when 1 saved {} file {} seq 3] \
        /r/tb_ase.raw@held2 [dict create path /r/tb_ase.raw type tran when 2 saved {} file {} seq 7] \
        /r/tb_ase.raw@held9 [dict create path /r/tb_ase.raw type tran when 3 saved {} file {}]]
    check "OP10 held_order: the count each kept copy's record carries, by its kept name, a record with none left out; held_seq, the count for the keep being made: one more than the largest in the table, and one for a window with no table" \
        [list [pcall wviewer::held_order $tok] [pcall wviewer::held_seq $tok] [pcall wviewer::held_order op10/no/table] [pcall wviewer::held_seq op10/no/table]] \
        {{/r/tb_ase.raw@held3 3 /r/tb_ase.raw@held2 7} 8 {} 1}
    catch {unset ::wviewer::held($tok)}
    ## H2-1: the vectors of the history by the kind of a keep. One step: the
    ## strip of ASE-L's with its row and a trace made by hand, the strip with
    ## the two versions, and a trace made by hand whose kept copy is gone
    set tok op10/kind
    set ::wviewer::undo_hist($tok) [list [list [list $own $ver [strip [tr v(gone) rawfile /r/tb_ase.raw@held4 sim_type tran]]] 0]]
    set ld [list {/r/tb_ase.raw@held1 tran}]
    check "OP10 hist_vecs_kind, the vectors of the steps' traces that would draw from the data in view AND that a keep of the kind pins. Kind 0 (the plot of a finished run under Replace): the traces made by hand and the version that follows, not ASE-L's own row. Kind 2 (a load that keeps the versions alone): the version only. Kind 1: every such trace, which is what hist_vecs answers. A window with no history: none" \
        [list [pcall wviewer::hist_vecs_kind 0 $tok $ld] [pcall wviewer::hist_vecs_kind 2 $tok $ld] [pcall wviewer::hist_vecs_kind 1 $tok $ld] \
              [expr {[pcall wviewer::hist_vecs_kind 1 $tok $ld] eq [pcall wviewer::hist_vecs $tok $ld]}] [pcall wviewer::hist_vecs_kind 0 op10/no/window {}]] \
        {{v(gone) v(in) v(vb)} v(in) {v(gone) v(in) v(out) v(vb)} 1 {}}
    catch {unset ::wviewer::undo_hist($tok)}

    ## --- the check of the third round of repairs (H3-3) -----------------------
    check "OP10 the signatures of what that check added: the stacks of the history with or without the redo stack of the tab shown, and the vectors of the history read in the stacks handed in; the two procs they were cut from take what they took" \
        [list [pcall info args wviewer::hist_stacks_of] [pcall info args wviewer::hist_vecs_in] \
              [pcall info args wviewer::hist_stacks] [pcall info args wviewer::hist_vecs_kind]] \
        {{token redo} {kind token loaded stacks} token {kind token loaded}}
    ## a window of two tabs, the second one shown. The tab shown: a step to
    ## undo that holds v(u), made by hand, and a step to redo that holds the
    ## strip of ASE-L's and the two versions of the rows above. The first tab is
    ## frozen with a step to undo that holds v(fu) and one to redo with v(fr)
    set tok op10/redo
    set su [list [list [strip [tr v(u)]]] 0]
    set sr [list [list $own $ver] 0]
    set sfu [list [list [strip [tr v(fu)]]] 0]
    set sfr [list [list [strip [tr v(fr)]]] 0]
    set ::wviewer::undo_hist($tok) [list $su]
    set ::wviewer::redo_hist($tok) [list $sr]
    set ::wviewer::tabstash($tok) [list [dict create id 1 name one layout {sharedx 0 graphs {}} undo [list $sfu] redo [list $sfr]] \
                                        [dict create id 2 name two layout {sharedx 0 graphs {}} undo {} redo {}]]
    set ::wviewer::curtab($tok) 1
    check "OP10 hist_stacks_of: with the redo stack of the tab shown it is hist_stacks' answer; without it, the undo stack of the tab shown and both stacks frozen with the other tab (a step taken in the tab shown drops no step of another tab); a window with no history has no stack either way" \
        [list [pcall wviewer::hist_stacks_of $tok 1] [expr {[pcall wviewer::hist_stacks_of $tok 1] eq [pcall wviewer::hist_stacks $tok]}] \
              [pcall wviewer::hist_stacks_of $tok 0] [pcall wviewer::hist_stacks_of op10/no/window 0] [pcall wviewer::hist_stacks_of op10/no/window 1]] \
        [list [list [list $su] [list $sr] [list $sfu] [list $sfr]] 1 [list [list $su] [list $sfu] [list $sfr]] {} {}]
    set every [pcall wviewer::hist_stacks $tok]
    set left [pcall wviewer::hist_stacks_of $tok 0]
    check "OP10 hist_vecs_in, read in every stack: hist_vecs_kind's answer for each kind of keep (kind 0, kind 2, kind 1). Read without the redo stack of the tab shown: the vectors of the step to redo there are not among them, the frozen tab's step to redo still is; in no stack, none" \
        [list [lmap k {0 2 1} {pcall wviewer::hist_vecs_in $k $tok $ld $every}] \
              [lmap k {0 2 1} {expr {[pcall wviewer::hist_vecs_in $k $tok $ld $every] eq [pcall wviewer::hist_vecs_kind $k $tok $ld]}}] \
              [lmap k {0 2 1} {pcall wviewer::hist_vecs_in $k $tok $ld $left}] [pcall wviewer::hist_vecs_in 1 $tok $ld {}]] \
        {{{v(fr) v(fu) v(in) v(u) v(vb)} v(in) {v(fr) v(fu) v(in) v(out) v(u) v(vb)}} {1 1 1} {{v(fr) v(fu) v(u)} {} {v(fr) v(fu) v(u)}} {}}
    ## the state the repair is about: the one step of the window is a step to
    ## redo in the tab shown
    unset ::wviewer::undo_hist($tok)
    unset ::wviewer::tabstash($tok)
    unset ::wviewer::curtab($tok)
    check "OP10 ...a window whose one step is a step to redo: counted, the history names the trace made by hand and the version that follows; left out, as the plot of a finished run under Replace asks (the step it takes drops that side), the history names no vector, so no data is kept for it" \
        [list [pcall wviewer::hist_vecs_in 0 $tok $ld [pcall wviewer::hist_stacks_of $tok 1]] [pcall wviewer::hist_stacks_of $tok 0] \
              [pcall wviewer::hist_vecs_in 0 $tok $ld [pcall wviewer::hist_stacks_of $tok 0]]] \
        {{v(in) v(vb)} {} {}}
    catch {unset ::wviewer::redo_hist($tok)}
}

# =============================================================================
# OP11 -- THE USER'S RULINGS ON WHAT A PLOT SENT FROM THE SCHEMATIC SAYS: "One
# line in the CIW", when waveforms stay on an earlier run and when a picked net
# has no data in the window shown. The pure parts: whether a sweep lies
# outside a window, which traces a plot added, how the waveforms left on an
# earlier result are counted and worded, and the two sentences.
# =============================================================================
group OP11 {
    check "OP11 x_outside: a sweep that ends before the window begins, or begins after it ends, lies outside it, whichever way round the window is written" \
        [list [pcall wviewer::x_outside 6e-9 8e-9 0 4e-9] [pcall wviewer::x_outside 8e-9 6e-9 0 4e-9] [pcall wviewer::x_outside 6e-9 8e-9 9e-9 12e-9]] {1 1 1}
    check "OP11 ...a sweep that reaches into the window, one that only touches an edge of it, and a sweep of one point inside it do not (wviewer::x_overlaps calls that one point no overlap, so it is not the test)" \
        [list [pcall wviewer::x_outside 6e-9 8e-9 0 10e-9] [pcall wviewer::x_outside 6e-9 8e-9 0 6e-9] [pcall wviewer::x_outside 6e-9 8e-9 8e-9 9e-9] \
              [pcall wviewer::x_outside 0 1 0.5 0.5] [pcall wviewer::x_overlaps 0 1 0.5 0.5]] {0 0 0 0 0}
    check "OP11 ...and where a side is not a number nothing is judged" \
        [list [pcall wviewer::x_outside {} {} 0 1] [pcall wviewer::x_outside 0 1 {} 2] [pcall wviewer::x_outside a 1 0 2]] {0 0 0}
    ## the traces a plot added: what the strips hold that the list taken
    ## before the plot does not account for
    set a [tr v(a)]
    set b [tr v(b)]
    set c [tr v(c) color 7]
    check "OP11 traces_added: a trace in a new strip above the two that were there is the one added, with its strip's index" \
        [pcall wviewer::traces_added [list [strip $c] [strip $a $b]] [list $a $b]] [list [list 0 $c]]
    check "OP11 ...a net plotted a second time into the strip that holds it already is told once; strips that hold what they held, in any order, add nothing" \
        [list [pcall wviewer::traces_added [list [strip $a $a $b]] [list $a $b]] [pcall wviewer::traces_added [list [strip $b] [strip $a]] [list $a $b]]] \
        [list [list [list 0 $a]] {}]
    ## the waveforms left on an earlier result. K(a) a run, K(c) a run of the
    ## next minute, K(g) a saved result, K(f) a file loaded by hand, K(n) data
    ## of which no time is known
    set now [clock scan {2026-11-26 15:00:00} -format {%Y-%m-%d %H:%M:%S}]
    set t1 [clock scan {2026-11-26 14:02:11} -format {%Y-%m-%d %H:%M:%S}]
    set tok ov_stay_token
    set ::wviewer::held($tok) [dict create]
    set n 0
    foreach {k rec} [list \
        a [dict create path /x/r.raw type tran when $t1 saved {} file {}] \
        c [dict create path /x/r.raw type tran when [expr {$t1 + 60}] saved {} file {}] \
        g [dict create path /x/s/r.raw type tran when $t1 saved golden file {}] \
        f [dict create path /y/f12foo.raw type tran when $t1 saved {} file f12foo] \
        n [dict create path /x/t/r.raw type tran when {} saved {} file {}]] {
        set K($k) [wviewer::held_name [dict get $rec path] [incr n]]
        dict set ::wviewer::held($tok) $K($k) $rec
    }
    check "OP11 held_waves: two waveforms kept on one run count two and name that run once, with the ending the legend shows; a trace beside them that follows the result is not counted" \
        [pcall wviewer::held_waves [list [strip [tr v(out) rawfile $K(a) sim_type tran]] [strip [tr v(in) rawfile $K(a) sim_type tran] [tr v(x)]]] $now] \
        {2 {{the run of 14:02}}}
    check "OP11 ...a waveform with two kept versions counts once and names both runs; one with a version that follows the result in view shows that result already and is not counted" \
        [list [pcall wviewer::held_waves [list [strip [tr v(out) rawfile $K(a) sim_type tran ovl 1] [tr v(out) rawfile $K(c) sim_type tran ovl 1 ogen 1 shade +40]]] $now] \
              [pcall wviewer::held_waves [list [strip [tr v(out) rawfile $K(a) sim_type tran ovl 1] [tr v(out) ovl 1 ogen 1 shade +40]]] $now]] \
        {{1 {{the run of 14:02} {the run of 14:03}}} {0 {}}}
    check "OP11 ...a saved result is worded by its name, a file loaded by hand by its file name, data of which no time is known as an earlier run; no strips, no waveform" \
        [list [pcall wviewer::held_waves [list [strip [tr v(a) rawfile $K(g) sim_type tran] [tr v(b) rawfile $K(f) sim_type tran] [tr v(c) rawfile $K(n) sim_type tran]]] $now] \
              [pcall wviewer::held_waves {} $now]] \
        {{3 {{the saved result golden} {the file f12foo} {an earlier run}}} {0 {}}}
    unset ::wviewer::held($tok)
    check "OP11 the line a plot says when one waveform stays" \
        [pcall ase::ui::plot_stay_text {Direct Plot} 1 {{the run of 14:02}}] \
        {Direct Plot: 1 waveform stays on the run of 14:02. In the viewer, Alt-Shift-P draws the new run beside it and Ctrl-R moves it to it.}
    check "OP11 ...when two stay, for the difference of two nets" \
        [pcall ase::ui::plot_stay_text {Plot Difference} 2 {{the run of 14:02}}] \
        {Plot Difference: 2 waveforms stay on the run of 14:02. In the viewer, Alt-Shift-P draws the new run beside them and Ctrl-R moves them to it.}
    check "OP11 ...when they stay on several results, joined with `and`; and no sentence when none stays" \
        [list [pcall ase::ui::plot_stay_text {Direct Plot} 3 {{the run of 14:02:11} {the saved result golden} {the file f12foo}}] \
              [pcall ase::ui::plot_stay_text {Direct Plot} 0 {}]] \
        [list {Direct Plot: 3 waveforms stay on the run of 14:02:11 and the saved result golden and the file f12foo. In the viewer, Alt-Shift-P draws the new run beside them and Ctrl-R moves them to it.} {}]
    check "OP11 the line for a picked net with no data in the window its strip shows: one net, several, none" \
        [list [pcall ase::ui::plot_unseen_text {v(vb)}] [pcall ase::ui::plot_unseen_text {v(in) v(out)}] [pcall ase::ui::plot_unseen_text {}]] \
        [list {v(vb) has no data in the window shown, press f in the viewer to fit.} \
              {v(in), v(out) have no data in the window shown, press f in the viewer to fit.} {}]
}

# =============================================================================
# THE DISPLAY ARM
# =============================================================================
proc ov_ready {key} {
    set top [wviewer::window_for $key]
    for {set i 0} {$i < 300} {incr i} {
        update
        if {$top ne {} && [winfo exists $top.drw] && [winfo ismapped $top.drw]} { return 1 }
        after 20
    }
    return 0
}
proc ov_drw {key} {
    if {[catch {wviewer::window_for $key} w]} { return {} }
    return $w.drw
}
proc ov_gs {key} {
    if {[catch {dict get [wviewer::layout_for $key] graphs} gs]} { return {} }
    return $gs
}
## which run a trace dict shows: v(b)'s first point (or `probe`'s) in the
## database it names
proc ov_run_of_tr {key tr {probe v(b)}} {
    if {[catch {xschem new_schematic switch [ov_drw $key]} e]} { return ERR:$e }
    set cur [dict get [wviewer::rawinfo_parse [xschem raw info]] cur]
    if {[dict exists $tr rawfile]} {
        if {[catch {xschem raw switch [dict get $tr rawfile] [dict get $tr sim_type]} r] || $r ne {1}} {
            catch {xschem raw switch $cur}
            return NODB
        }
    }
    set v ERR
    catch {set v [format %.4g [xschem raw value $probe 0]]}
    catch {xschem raw switch $cur}
    return $v
}
## per strip, per trace: `vec:run` and, for a later version, `:gen shade`
proc ov_shows {key {probe v(b)}} {
    lmap G [ov_gs $key] {
        lmap t [wviewer::dget $G traces {}] {
            set s "[wviewer::dget $t vec {}]:[ov_run_of_tr $key $t $probe]"
            if {[wviewer::dget $t ogen {}] ne {}} { append s ":[dict get $t ogen][wviewer::dget $t shade {}]" }
            set s
        }
    }
}
proc ov_ndbs {key} {
    if {[catch {xschem new_schematic switch [ov_drw $key]} e]} { return ERR:$e }
    return [llength [dict get [wviewer::rawinfo_parse [xschem raw info]] dbs]]
}
## the legend names strip gi is drawn with (the alias half of each node token)
proc ov_legend {key gi} {
    if {[catch {
        xschem new_schematic switch [ov_drw $key]
        set node [xschem getprop rect 2 $gi node]
    } e]} { return ERR:$e }
    set out {}
    foreach tok [split $node "\n"] {
        set tok [string trim $tok "\" "]
        if {$tok eq {}} { continue }
        lappend out [lindex [split $tok {;}] 0]
    }
    return $out
}
proc ov_x {key gi} {
    if {[catch {
        xschem new_schematic switch [ov_drw $key]
        set r [list [expr {double([xschem getprop rect 2 $gi x1])}] [expr {double([xschem getprop rect 2 $gi x2])}]]
    } e]} { return ERR:$e }
    return $r
}
proc ov_y {key gi} {
    if {[catch {
        xschem new_schematic switch [ov_drw $key]
        set r [list [format %.4g [xschem getprop rect 2 $gi y1]] [format %.4g [xschem getprop rect 2 $gi y2]]]
    } e]} { return ERR:$e }
    return $r
}
## A real key press on the viewer canvas, the keyboard there first. Answers
## whether the canvas had the keyboard when the key went in.
proc ov_key {key seq} {
    set drw [ov_drw $key]
    catch {raise [winfo toplevel $drw]}
    focus -force $drw
    update
    set had [expr {[test_keyboard_where $drw] eq $drw}]
    event generate $drw $seq
    update
    return $had
}
## a legend cue that says when: the hours and minutes, with the day before
## them when the fixture's later "run" falls on tomorrow (a suite started
## before midnight). No seconds: every row that reads a name through this has
## ONE kept run on screen (the rows with two pin their runs to a time of day
## and read the names whole, ov_noday).
set ::ov_when {([A-Z][a-z][a-z][0-9][0-9]_)?[0-9][0-9]:[0-9][0-9]}
## legend names with the day taken out of a time (`A@Nov27_01:02` reads
## `A@01:02`): a row that pins its runs to a time of day reads the same when
## midnight falls between the pin and the redraw
proc ov_noday {names} {
    lmap n $names { regsub -all {([@_])[A-Z][a-z][a-z][0-9][0-9]_([0-9][0-9]:[0-9][0-9])} $n {\1\2} }
}
## the small window that says there is nothing to overlay: its two sentences,
## {} when it is not up
proc ov_notice {key} {
    set w [wviewer::window_for $key].wvnotice
    if {![winfo exists $w]} { return {} }
    set out [list [$w.msg cget -text]]
    if {[winfo exists $w.detail]} { lappend out [$w.detail cget -text] }
    return $out
}
proc ov_notice_close {key} {
    set w [wviewer::window_for $key].wvnotice
    if {![winfo exists $w]} { return 0 }
    $w.btns.ok invoke
    update
    return [expr {![winfo exists $w]}]
}
## the colours on the viewer canvas after a fresh redraw: a dict #rrggbb -> how
## many pixels
proc ov_colors {key} {
    if {[catch {
        xschem new_schematic switch [ov_drw $key]
        xschem redraw
        update
        lassign [xschem window_snapshot take 6] w h
        set c [dict create]
        foreach p [string tolower [xschem window_snapshot pixels 6 0 0 $w $h]] { dict incr c $p }
        xschem window_snapshot free
    } e]} { return ERR:$e }
    return $c
}
proc ov_layer_col {l} { return [string tolower [lindex $tctx::colors $l]] }
## Is a CURVE painted in colour c? A curve across a strip is some hundreds of
## pixels. The edge of an antialiased legend letter blends the layer's colour
## with the background, and a few such pixels can land on a shade towards
## black, so the test is a count and not a presence.
proc ov_has {cols c} {
    set n 0
    catch {set n [dict get $cols [string tolower $c]]}
    if {[info exists ::env(OV_SHOW)]} { puts "note: $c x$n" }
    return [expr {$n >= 150}]
}

if {$GUI} {
set ::ov_bg {}
interp bgerror {} [list apply {{m o} { lappend ::ov_bg $m }}]

group OV1 {
    set ::ov_key [ov_session ov tbov {{name A expr v(a) save 1 plot 1}} 1.0]
    set key $::ov_key
    check "OV1 fixture: the viewer opens and maps" [list [pcall wviewer::open $key] [ov_ready $key]] {1 1}
    check "OV1 Alt-Shift-P is bound on the viewer's tag to the overlay, and stops there" \
        [string trim [bind WaveViewer <Alt-Shift-Key-P>]] {wviewer::overlay_latest_at %W; break}
    check "OV1 ...and so is the same chord as Caps Lock hands it over" \
        [string trim [bind WaveViewer <Alt-Shift-Key-p>]] {wviewer::overlay_latest_at %W; break}
    ## an rc that gave the key another job does not find the chord on the
    ## overlay under Caps Lock
    set k0 [bind WaveViewer <Alt-Shift-Key-P>]
    set k1 [bind WaveViewer <Alt-Shift-Key-p>]
    bind WaveViewer <Alt-Shift-Key-P> {set ::ov_other 1; break}
    bind WaveViewer <Alt-Shift-Key-p> {}
    ## (the defaults are installed once per process; the flag is put back so
    ## that they are installed again as at a start)
    set ::wviewer::tagbinds 0
    pcall wviewer::install_default_binds
    set got [list [string trim [bind WaveViewer <Alt-Shift-Key-P>]] [bind WaveViewer <Alt-Shift-Key-p>]]
    bind WaveViewer <Alt-Shift-Key-P> {}
    set ::wviewer::tagbinds 0
    pcall wviewer::install_default_binds
    lappend got [expr {[bind WaveViewer <Alt-Shift-Key-P>] eq $k0}] [expr {[bind WaveViewer <Alt-Shift-Key-p>] eq $k1}]
    ## whatever the row found, the rest of the suite needs the two lines
    bind WaveViewer <Alt-Shift-Key-P> $k0
    bind WaveViewer <Alt-Shift-Key-p> $k1
    check "OV1 with the key given another job by an rc, the defaults leave that job alone and do not bind the Caps Lock form; with the key free both are the overlay's again" \
        $got {{set ::ov_other 1; break} {} 1 1}
    check "OV1 Alt-P and plain Shift-P are not bound there" \
        [list [bind WaveViewer <Alt-Key-p>] [bind WaveViewer <Key-P>] [bind WaveViewer <Shift-Key-P>]] {{} {} {}}
    set m [wviewer::window_for $key].wvmenubar.file
    set at [pcall $m index {Overlay Latest}]
    check "OV1 File > Overlay Latest is in the menu, shows Alt+Shift+P, and stands between Reload and the separator" \
        [list [pcall $m entrycget {Overlay Latest} -accelerator] [pcall $m entrycget [expr {$at - 1}] -label] \
              [pcall $m type [expr {$at + 1}]]] {Alt+Shift+P Reload separator}
}

group OV2 {
    set key $::ov_key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    pcall ase::ui::set_plot_after_sim $key 0
    check "OV2 fixture: the bench run again (amplitude 2); with the option off the finished run plots nothing, so both strips still show run 1 (the net picked in the schematic on top, ASE-L's row under it)" \
        [list [ov_rerun 2.0 7] [pcall ase::ui::auto_plot_idle $key] [ov_shows $key]] {1 {} {v(b):1 v(a):1}}
    set ng0 [llength [ov_gs $key]]
    set tgt0 [wviewer::target_index $key]
    set h0 [lindex [wviewer::history_depth $key] 0]
    set ::ov_said {}
    set ::ov_logged {}
    set had [ov_key $key <Alt-Shift-Key-P>]
    check "OV2 a real Alt-Shift-P on the viewer canvas (which had the keyboard): each strip holds its waveform twice, the first trace still on run 1 and a later version on run 2, in the first shade" \
        [list $had [ov_shows $key]] {1 {{v(b):1 v(b):2:1+40} {v(a):1 v(a):2:1+40}}}
    check "OV2 ...in the layer of the first trace" \
        [lmap G [ov_gs $key] { lsort -unique [lmap t [dict get $G traces] {dict get $t color}] }] \
        [lmap G [ov_gs $key] { list [dict get [lindex [dict get $G traces] 0] color] }]
    check "OV2 ...the strips, the target and ASE-L's mark on its row are what they were, and the versions are one undo step" \
        [list [llength [ov_gs $key]] [expr {[wviewer::target_index $key] == $tgt0}] \
              [lmap G [ov_gs $key] { lmap t [dict get $G traces] {wviewer::dget $t byase 0} }] \
              [expr {[lindex [wviewer::history_depth $key] 0] - $h0}]] [list $ng0 1 {{0 0} {1 1}} 1]
    set lg [ov_legend $key 1]
    check "OV2 ...the earlier version's legend name ends in the time of its run, the later one's is the plain name" \
        [list [llength $lg] [regexp "^A@$::ov_when\$" [lindex $lg 0]] [lindex $lg 1]] {2 1 A}
    check "OV2 ...one sentence says what was overlaid and how to go back, and one line is logged" \
        [list [lsearch -all -inline -glob $::ov_said {wviewer: overlaid*}] $::ov_logged] \
        [list [list {wviewer: overlaid tbov_ase.raw (tran): 2 traces added beside the earlier versions. Ctrl-R goes back to one version of each.}] \
              [list [list wviewer::overlay_latest $key]]]
    check "OV2 ...the earlier run's data is kept beside the result, and no window came up" [list [ov_ndbs $key] [ov_notice $key]] {2 {}}
    check "OV2 no background error" $::ov_bg {}
}

group OV3 {
    set key $::ov_key
    set lay0 [wviewer::layout_for $key]
    set h0 [wviewer::history_depth $key]
    set ::ov_said {}
    set ::ov_logged {}
    ov_key $key <Alt-Shift-Key-P>
    check "OV3 pressed again with no new run: the model and the undo history are what they were and nothing is logged" \
        [list [expr {[wviewer::layout_for $key] eq $lay0}] [expr {[wviewer::history_depth $key] eq $h0}] $::ov_logged] {1 1 {}}
    check "OV3 ...a small window says every waveform shows the latest result already; with ASE-L's option off it blames nothing" \
        [ov_notice $key] [list {Every waveform in this window already shows the latest result (tbov_ase.raw (tran)).} {There is nothing newer to overlay.}]
    check "OV3 ...the sentence is in the CIW too, the window takes no grab, and OK closes it" \
        [list [expr {[lsearch -glob $::ov_said {wviewer: Every waveform in this window already shows the latest result*}] >= 0}] \
              [grab current] [ov_notice_close $key]] {1 {} 1}
    ## the same chord as Caps Lock hands it over: the lower-case keysym
    set ::ov_said {}
    ov_key $key <Alt-Shift-Key-p>
    check "OV3 the chord with Caps Lock on does the same: the window comes up again, one of it" \
        [list [llength [lsearch -all -glob [winfo children [wviewer::window_for $key]] *.wvnotice]] \
              [expr {[lsearch -glob $::ov_said {wviewer: Every waveform in this window already shows the latest result*}] >= 0}] \
              [ov_notice_close $key]] {1 1 1}
    check "OV3 no background error" $::ov_bg {}
}

group OV4 {
    set key $::ov_key
    ov_rerun 3.0 14
    set ::ov_said {}
    ov_key $key <Alt-Shift-Key-P>
    check "OV4 another run and the key again: three versions of each waveform, on runs 1, 2 and 3, the third in the second shade" \
        [ov_shows $key] {{v(b):1 v(b):2:1+40 v(b):3:2-35} {v(a):1 v(a):2:1+40 v(a):3:2-35}}
    check "OV4 ...the two earlier runs are kept beside the result, and the sentence counts the two new traces" \
        [list [ov_ndbs $key] [lsearch -all -inline -glob $::ov_said {wviewer: overlaid*}]] \
        [list 3 [list {wviewer: overlaid tbov_ase.raw (tran): 2 traces added beside the earlier versions. Ctrl-R goes back to one version of each.}]]
    set lg [ov_legend $key 0]
    check "OV4 ...each earlier version says its own run's time, and the two times differ" \
        [list [llength $lg] [expr {[lindex $lg 0] ne [lindex $lg 1]}] [regexp {^v\(b\)@} [lindex $lg 0]] [regexp {^v\(b\)@} [lindex $lg 1]] [lindex $lg 2]] \
        {3 1 1 1 v(b)}
}

group OV5 {
    set key $::ov_key
    set gs [ov_gs $key]
    set layer [dict get [lindex [dict get [lindex $gs 0] traces] 0] color]
    set own [ov_layer_col $layer]
    set s1 [pcall xschem get graph_shade_color $layer 40]
    set s2 [pcall xschem get graph_shade_color $layer -35]
    check "OV5 a shade is another colour than the layer's own, and the two shades differ" \
        [list [expr {$s1 ne $own}] [expr {$s2 ne $own}] [expr {$s1 ne $s2}] [regexp {^#[0-9a-f]{6}$} $s1]] {1 1 1 1}
    lassign [scan $own "#%2x%2x%2x"] r g b
    check "OV5 40 is that far towards white, -35 that far towards black, channel by channel" \
        [list $s1 $s2] \
        [list [format "#%02x%02x%02x" [expr {($r*60+255*40+50)/100}] [expr {($g*60+255*40+50)/100}] [expr {($b*60+255*40+50)/100}]] \
              [format "#%02x%02x%02x" [expr {($r*65+50)/100}] [expr {($g*65+50)/100}] [expr {($b*65+50)/100}]]]
    ## (no query between here and the screen: a shade the query left in the
    ## layer would paint the first trace, which the next row counts)
    set cols [ov_colors $key]
    check "OV5 on the screen: the layer's own colour and both shades are painted" \
        [list [ov_has $cols $own] [ov_has $cols $s1] [ov_has $cols $s2]] {1 1 1}
}

group OV6 {
    set key $::ov_key
    set before [ov_shows $key]
    ov_key $key <Key-u>
    check "OV6 u takes the versions of the last press out: two versions of each again, the earlier ones still on their runs" \
        [ov_shows $key] {{v(b):1 v(b):2:1+40} {v(a):1 v(a):2:1+40}}
    set cols [ov_colors $key]
    set layer [dict get [lindex [dict get [lindex [ov_gs $key] 0] traces] 0] color]
    check "OV6 ...and the second shade is gone from the screen while the first is still there" \
        [list [ov_has $cols [pcall xschem get graph_shade_color $layer -35]] \
              [ov_has $cols [pcall xschem get graph_shade_color $layer 40]]] {0 1}
    ov_key $key <Key-U>
    check "OV6 U puts them back" [ov_shows $key] $before
}

group OV7 {
    set key $::ov_key
    set ::ov_said {}
    set ::ov_logged {}
    ov_key $key <Control-Key-r>
    check "OV7 Ctrl-R: one version of each waveform, the first trace, on the result, with no mark and no shade" \
        [list [ov_shows $key] [ov_marks [ov_gs $key]]] \
        [list {v(b):3 v(a):3} [list [list {v(b) {} {} {} {}}] [list {v(a) {} {} {} {}}]]]
    check "OV7 ...the kept data is gone, and the sentence counts what was put back and what was taken out" \
        [list [ov_ndbs $key] [pcall wviewer::held_traces $key] [lsearch -all -inline -glob $::ov_said {wviewer: reloaded*}]] \
        [list 1 0 [list {wviewer: reloaded tbov_ase.raw (tran) (2 traces kept on an earlier run show it again) (4 later versions of waveforms taken out)}]]
    ## every strip, so a shade left in a layer by the frame before would show
    set cols [ov_colors $key]
    set got {}
    foreach G [ov_gs $key] {
        set layer [dict get [lindex [dict get $G traces] 0] color]
        lappend got [list [ov_has $cols [pcall xschem get graph_shade_color $layer -35]] \
                          [ov_has $cols [pcall xschem get graph_shade_color $layer 40]] [ov_has $cols [ov_layer_col $layer]]]
    }
    check "OV7 ...and in each strip no shade is left on the screen, while the layer's own colour is" $got {{0 0 1} {0 0 1}}
    ## the undo history still holds the model of the second press, whose
    ## versions were kept on data that is gone now
    ov_key $key <Key-u>
    check "OV7 u after that: the model of an earlier press comes back with its kept data gone, so one version of each on the result, not two that show the same" \
        [list [ov_shows $key] [pcall wviewer::held_traces $key]] {{v(b):3 v(a):3} 0}
    check "OV7 no background error" $::ov_bg {}
}

group OV8 {
    catch {wviewer::close $::ov_key}
    catch {ase::session_close $::ov_key}
    set key [ov_session ov8 tbov8 {{name A expr v(a) save 1 plot 1}} 1.0]
    set ::ov_key8 $key
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    ov_rerun 2.0 7
    pcall ase::ui::auto_plot_idle $key
    update
    check "OV8 fixture: ASE-L's option on (the default). A finished run's plot: ASE-L's row shows run 2, the net picked by hand is kept on run 1" \
        [list [pcall ase::ui::plot_after_sim $key] [ov_shows $key] [pcall wviewer::held_traces $key]] {1 {v(b):1 v(a):2} 1}
    set ::ov_said {}
    set ::ov_logged {}
    set m [wviewer::window_for $key].wvmenubar.file
    pcall $m invoke {Overlay Latest}
    update
    check "OV8 File > Overlay Latest: the trace made by hand gets its version on run 2; ASE-L's row, which is on run 2, gets none" \
        [list [ov_shows $key] $::ov_logged [ov_notice $key]] \
        [list {{v(b):1 v(b):2:1+40} v(a):2} [list [list wviewer::overlay_latest $key]] {}]
    check "OV8 ...and the sentence counts the one trace" \
        [lsearch -all -inline -glob $::ov_said {wviewer: overlaid*}] \
        [list {wviewer: overlaid tbov8_ase.raw (tran): 1 trace added beside the earlier version. Ctrl-R goes back to one version of each.}]
    set lay0 [wviewer::layout_for $key]
    set ::ov_logged {}
    ov_key $key <Alt-Shift-Key-P>
    check "OV8 the key again, with ASE-L plotting every finished run: nothing changes, nothing is logged, and the window says where that is set" \
        [list [expr {[wviewer::layout_for $key] eq $lay0}] $::ov_logged [ov_notice $key]] \
        [list 1 {} [list {Every waveform in this window already shows the latest result (tbov8_ase.raw (tran)).} \
                         {ASE-L plotted it when the simulation finished: Results > Auto Plot Outputs After Simulation is ticked in the ASE-L window. Untick it to keep the earlier waveforms until you ask for the new ones here.}]]
    check "OV8 the menu entry the window names is the one ASE-L's Results menu carries" \
        [list [pcall ase::ui::lbl_plot_after_sim_menu] \
              [expr {[string first "Results > [pcall ase::ui::lbl_plot_after_sim_menu] is ticked" [lindex [ov_notice $key] 1]] >= 0}]] \
        {{Auto Plot Outputs After Simulation} 1}
    check "OV8 Return closes the window" \
        [list [pcall event generate [wviewer::window_for $key].wvnotice <Return>] [update] [ov_notice $key]] {{} {} {}}
    ## a second window replaces the first: never two
    ov_key $key <Alt-Shift-Key-P>
    ov_key $key <Alt-Shift-Key-P>
    check "OV8 pressed twice: one window, and Escape closes it" \
        [list [llength [lsearch -all -glob [winfo children [wviewer::window_for $key]] *.wvnotice]] \
              [pcall event generate [wviewer::window_for $key].wvnotice <Escape>] [update] [ov_notice $key]] {1 {} {} {}}
    ## another finished run: its plot keeps the later version too
    ov_rerun 3.0 14
    pcall ase::ui::auto_plot_idle $key
    update
    check "OV8 another finished run: ASE-L's row moves to run 3, both versions of the hand trace stay on their runs" \
        [ov_shows $key] {{v(b):1 v(b):2:1+40} v(a):3}
    ov_key $key <Alt-Shift-Key-P>
    check "OV8 ...and the key gives the hand trace its third version, on run 3" \
        [ov_shows $key] {{v(b):1 v(b):2:1+40 v(b):3:2-35} v(a):3}
    check "OV8 no background error" $::ov_bg {}
}

group OV9 {
    set key $::ov_key8
    pcall ase::ui::plot_outputs $key
    update
    check "OV9 ASE-L's plot button after an overlay: one version of each waveform, on the result, no mark, no kept data" \
        [list [ov_shows $key] [ov_marks [ov_gs $key]] [pcall wviewer::held_traces $key] [ov_ndbs $key]] \
        [list {v(b):3 v(a):3} [list [list {v(b) {} {} {} {}}] [list {v(a) {} {} {} {}}]] 0 1]
    check "OV9 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group OV10 {
    set key [ov_session ov10 tbov10 {{name A expr v(a) save 1 plot 1}} 1.0]
    set ::ov_key10 $key
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    ## run 1 is saved as `gold`; then the bench is run again and reloaded
    pcall ase::saved_save $key gold {} {} 0
    set sraw {}
    foreach e [pcall ase::saved_list $key] {
        if {[ase::state_get [ase::saved_meta [dict get $e dir]] name] eq {gold}} {
            set sraw [file join [dict get $e dir] [file tail $::ov_raw]]
        }
    }
    set ::ov_sraw $sraw
    pcall ase::ui::set_plot_after_sim $key 0
    ov_rerun 2.0 7
    ov_key $key <Control-Key-r>
    check "OV10 fixture: run 1 saved as gold with its own results file; the viewer shows run 2, nothing kept" \
        [list [file isfile $sraw] [ov_shows $key] [pcall wviewer::held_traces $key]] {1 {v(b):2 v(a):2} 0}
    set gb 0
    catch {
        xschem new_schematic switch [ov_drw $key]
        xschem graph_axis_zoom $gb x 2e-9 5e-9
    }
    update
    set y0 [ov_y $key 0]
    set ::ov_said {}
    pcall ase::ui::rsel_arm $key $sraw tran saved
    set r [pcall ase::ui::rsel_commit $key]
    update
    check "OV10 Results > Select of the saved result goes through: ASE-L has it in view" \
        [list $r [pcall ase::last_rawfile $key]] [list 1 $sraw]
    check "OV10 ...and plots nothing: every waveform still shows run 2, kept on it, in the window it showed" \
        [list [ov_shows $key] [pcall wviewer::held_traces $key] [ov_x $key 0] [ov_y $key 0]] \
        [list {v(b):2 v(a):2} 2 [list 2e-9 5e-9] $y0]
    set lg [list [ov_legend $key 0] [ov_legend $key 1]]
    check "OV10 ...each legend name says which data it still shows" \
        [list [regexp "^v\\(b\\)@$::ov_when\$" [lindex $lg 0 0]] [regexp "^A@$::ov_when\$" [lindex $lg 1 0]]] {1 1}
    check "OV10 ...the dialog's status and the CIW say the waveforms did not move, and which keys move them" \
        [list [expr {[string first [pcall ase::ui::lbl_rsel_plots_kept] $::ase::ui::dlg($key,rselstatus)] > 0}] \
              [expr {[lsearch -exact $::ov_said [pcall ase::ui::lbl_rsel_plots_kept]] >= 0}] \
              [regexp {plot button \(~\) here, or Ctrl-R in the viewer.*Alt-Shift-P in the viewer} [pcall ase::ui::lbl_rsel_plots_kept]]] {1 1 1}
    set ::ov_said {}
    ov_key $key <Alt-Shift-Key-P>
    check "OV10 Alt-Shift-P then draws the saved result beside them: each waveform on run 2 and, in the shade, on the saved run 1" \
        [ov_shows $key] {{v(b):2 v(b):1:1+40} {v(a):2 v(a):1:1+40}}
    check "OV10 ...and the sentence names the saved result by its name" \
        [lsearch -all -inline -glob $::ov_said {wviewer: overlaid*}] \
        [list {wviewer: overlaid gold (tran): 2 traces added beside the earlier versions. Ctrl-R goes back to one version of each.}]
    ov_key $key <Control-Key-r>
    check "OV10 Ctrl-R replaces with it: one version of each, on the saved result" \
        [list [ov_shows $key] [pcall wviewer::held_traces $key]] {{v(b):1 v(a):1} 0}
    check "OV10 no background error" $::ov_bg {}
}

group OV11 {
    set key $::ov_key10
    set sraw $::ov_sraw
    ## back to the latest run in the dialog: the plots stay on the saved result
    pcall ase::ui::rsel_arm $key $::ov_raw tran lastrun
    set r [pcall ase::ui::rsel_commit $key]
    update
    check "OV11 Results > Select of the latest run: the plots stay on the saved result, and their legend names say its name" \
        [list $r [pcall ase::last_rawfile $key] [ov_shows $key] [lindex [ov_legend $key 1] 0]] \
        [list 1 $::ov_raw {v(b):1 v(a):1} A@gold]
    ## and the saved result again: the plots show the result in view, so nothing is kept
    pcall ase::ui::rsel_arm $key $sraw tran saved
    set ::ov_said {}
    set r [pcall ase::ui::rsel_commit $key]
    update
    check "OV11 the saved result selected again: the plots show the result in view, so their pins and their legend cue come off, and the dialog has nothing to add" \
        [list $r [ov_shows $key] [pcall wviewer::held_traces $key] [lindex [ov_legend $key 1] 0] \
              [expr {[string first [pcall ase::ui::lbl_rsel_plots_kept] $::ase::ui::dlg($key,rselstatus)] >= 0}]] \
        {1 {v(b):1 v(a):1} 0 A 0}
    ## and once more, with nothing kept: the data in view does not move
    set r [pcall ase::ui::rsel_commit $key]
    update
    check "OV11 the same result selected once more: the data in view did not move, so nothing is kept, one database stays current under its own name, and the dialog has nothing to add" \
        [list $r [ov_shows $key] [pcall wviewer::held_traces $key] [lindex [ov_legend $key 1] 0] \
              [expr {[string first [pcall ase::ui::lbl_rsel_plots_kept] $::ase::ui::dlg($key,rselstatus)] >= 0}]] \
        {1 {v(b):1 v(a):1} 0 A 0}
    set lay0 [wviewer::layout_for $key]
    ov_key $key <Alt-Shift-Key-P>
    check "OV11 ...and Alt-Shift-P finds nothing to overlay: the model is what it was and the window names the saved result" \
        [list [expr {[wviewer::layout_for $key] eq $lay0}] [lindex [ov_notice $key] 0]] \
        [list 1 {Every waveform in this window already shows the result in view (gold (tran)).}]
    ov_notice_close $key
    check "OV11 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group OV12 {
    ## another analysis: a session that shows its AC analysis, a transient
    ## attached to its viewer by hand
    set an {{type op enabled 1} {type dc enabled 0} {type ac enabled 1 points 10 start 1 stop 1e6} {type tran enabled 0 stop 10n step 100p}}
    set key [ov_session ov12 tbov12 {} {} $an]
    ov_ac $::ov_raw
    set f [file join $::scratch ov12_tran.raw]
    ov_tran $f 10e-9 1.0
    check "OV12 fixture: the session's result in view is its AC analysis; a transient is attached to its viewer by hand and v(b) plotted" \
        [list [pcall ase::ui::reload_source $key] [pcall wviewer::open $key] [ov_ready $key] \
              [pcall wviewer::attach_raw $key $f tran] [pcall wviewer::add_trace $key 0 v(b)]] \
        [list [list $::ov_raw ac {}] 1 1 1 {}]
    update
    set lay0 [wviewer::layout_for $key]
    set ::ov_logged {}
    ov_key $key <Alt-Shift-Key-P>
    check "OV12 waveforms of an analysis the result's file does not hold: nothing is overlaid, the viewer's data is what it was, nothing logged, and the window says which analysis is missing and what replaces" \
        [list [expr {[wviewer::layout_for $key] eq $lay0}] [ov_ndbs $key] $::ov_logged [ov_notice $key]] \
        [list 1 1 {} [list {The waveforms in this window are of the tran analysis, and tbov12_ase.raw (ac), which ASE-L has in view, holds none of it to draw beside them: nothing is overlaid.} \
                           {Ctrl-R replaces the waveforms with that result.}]]
    ov_notice_close $key
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## a live run, a file that cannot be read, no file, no waveform, no window
    set key [ov_session ov12b tbov12b {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    set lay00 [wviewer::layout_for $key]
    set ::ov_logged {}
    ov_key $key <Alt-Shift-Key-P>
    check "OV12 no waveform in the window: nothing is read, and the window says to plot first" \
        [list [expr {[wviewer::layout_for $key] eq $lay00}] $::ov_logged [ov_notice $key]] \
        [list 1 {} [list {No waveform is plotted in this window, so there is nothing to overlay tbov12b_ase.raw (tran) on.} \
                         {Plot the waveforms first: the plot button (~) in ASE-L, or pick nets in the schematic.}]]
    ov_notice_close $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    pcall ase::ui::set_plot_after_sim $key 0
    set ::ov_m0 [file mtime $::ov_raw]
    ov_rerun 2.0 7
    rename ::ase::ui::reload_busy ::ase::ui::ov_busy_orig
    proc ::ase::ui::reload_busy {key} { return 1 }
    set ::ov_said {}
    set ::ov_logged {}
    set lay0 [wviewer::layout_for $key]
    ov_key $key <Alt-Shift-Key-P>
    rename ::ase::ui::reload_busy {}
    rename ::ase::ui::ov_busy_orig ::ase::ui::reload_busy
    check "OV12 while the session's run is live the key reads nothing: one sentence says why, nothing changes, nothing is logged" \
        [list [lsearch -all -inline -glob $::ov_said {wviewer: a simulation of this session is running*}] \
              [expr {[wviewer::layout_for $key] eq $lay0}] [ov_shows $key] $::ov_logged] \
        [list [list {wviewer: a simulation of this session is running; overlay its result when it has finished}] 1 {v(b):1 v(a):1} {}]
    ## the file now holds no transient (what a read finds while a run writes it)
    file stat $::ov_raw a0
    ov_ac $::ov_raw
    file mtime $::ov_raw [expr {$a0(mtime) + 7}]
    set ::ov_said {}
    set ::ov_logged {}
    ov_key $key <Alt-Shift-Key-P>
    check "OV12 a file that cannot be read as the analysis shown: the viewer is as it was (run 1 on every trace, nothing kept, one database), one sentence says so, nothing is logged" \
        [list [ov_shows $key] [pcall wviewer::held_traces $key] [ov_ndbs $key] \
              [lsearch -all -inline -glob $::ov_said {wviewer: could not overlay*}] $::ov_logged] \
        [list {v(b):1 v(a):1} 0 1 [list "wviewer: could not overlay tbov12b_ase.raw: nothing was read as its tran analysis; the viewer shows what it showed"] {}]
    ## the file as the viewer read it: the same numbers, the same time
    ov_tran $::ov_raw 10e-9 1.0
    file mtime $::ov_raw $::ov_m0
    set lay0 [wviewer::layout_for $key]
    ov_key $key <Alt-Shift-Key-P>
    check "OV12 ...and with the file as it was read, the key knows the viewer shows it: nothing is read or added" \
        [list [expr {[wviewer::layout_for $key] eq $lay0}] [ov_ndbs $key] [lindex [ov_notice $key] 0]] \
        [list 1 1 {Every waveform in this window already shows the latest result (tbov12b_ase.raw (tran)).}]
    ov_notice_close $key
    file delete -force $::ov_raw
    set ::ov_said {}
    set r [pcall wviewer::overlay_latest $key]
    check "OV12 no result file: one sentence, 0, nothing changes" \
        [list $r [lsearch -all -inline -glob $::ov_said {wviewer: nothing to overlay*}] [ov_shows $key]] \
        [list 0 [list {wviewer: nothing to overlay: no result file is attached to this window}] {v(b):1 v(a):1}]
    check "OV12 a window that does not exist: a sentence and nothing else" \
        [list [pcall wviewer::overlay_latest no_such_viewer] [expr {[lsearch -glob $::ov_said {wviewer: no waveform viewer window to overlay a result in}] >= 0}]] {{} 1}
    check "OV12 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

## the value of vector `vec` at point 0 in the database trace `tr` names
proc ov_val_of_tr {key tr vec} {
    if {[catch {xschem new_schematic switch [ov_drw $key]} e]} { return ERR:$e }
    set cur [dict get [wviewer::rawinfo_parse [xschem raw info]] cur]
    if {[dict exists $tr rawfile]} {
        if {[catch {xschem raw switch [dict get $tr rawfile] [dict get $tr sim_type]} r] || $r ne {1}} {
            catch {xschem raw switch $cur}
            return NODB
        }
    }
    set v NOVEC
    catch {set v [format %.4g [xschem raw value $vec 0]]}
    catch {xschem raw switch $cur}
    return $v
}

group OV13 {
    ## the first result holds a third net, v(c); the later one does not
    set key [ov_session ov13 tbov13 {{name A expr v(a) save 1 plot 1}} 1.0 {} 1]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    pcall ase::ui::dp_finish $key {v(c)}
    update
    ## a difference of two nets, in a strip of its own
    pcall wviewer::add_graph $key
    set gd [expr {[llength [ov_gs $key]] - 1}]
    check "OV13 fixture: a difference v(a) - v(b) is plotted as an expression" \
        [pcall wviewer::add_trace $key $gd {v(a) v(b) -} dif] {}
    update
    set gb -1
    set gi 0
    foreach G [ov_gs $key] {
        foreach t [dict get $G traces] { if {[dict get $t vec] eq {v(b)}} { set gb $gi } }
        incr gi
    }
    catch {
        xschem new_schematic switch [ov_drw $key]
        xschem graph_axis_zoom $gb x 2e-9 5e-9
    }
    update
    pcall ase::ui::set_plot_after_sim $key 0
    ov_rerun 2.0 7 0
    set ::ov_said {}
    ov_key $key <Alt-Shift-Key-P>
    set byvec [dict create]
    set gi 0
    foreach G [ov_gs $key] {
        foreach t [dict get $G traces] {
            dict lappend byvec [dict get $t vec] [list $gi [wviewer::dget $t ogen 0] [ov_val_of_tr $key $t [dict get $t vec]]]
        }
        incr gi
    }
    check "OV13 the strip zoomed in X keeps its X window, and its Y is fitted over both versions (run 2 reaches 1.6 there)" \
        [list [ov_x $key $gb] [ov_y $key $gb]] [list [list 2e-9 5e-9] {0.5 1.6}]
    check "OV13 the difference gets its version, computed on the new result: -1 on run 1, -2 on run 2" \
        [lmap e [dict get $byvec dif] {lrange $e 1 2}] {{0 -1} {1 -2}}
    check "OV13 a net the new result lacks is left on the run it shows, with no version" \
        [lmap e [dict get $byvec v(c)] {lrange $e 1 2}] {{0 0.5}}
    check "OV13 ...and the sentence counts it" \
        [lsearch -all -inline -glob $::ov_said {wviewer: overlaid*}] \
        [list {wviewer: overlaid tbov13_ase.raw (tran): 3 traces added beside the earlier versions (1 trace with no data in this result left as it is). Ctrl-R goes back to one version of each.}]
    check "OV13 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group OV14 {
    set key [ov_session ov14 tbov14 {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    set id0 [pcall wviewer::tab_id $key]
    pcall wviewer::new_tab $key
    update
    pcall ase::ui::dp_finish $key {v(b)}
    update
    set id1 [pcall wviewer::tab_id $key]
    pcall wviewer::select_tab $id0 $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    ov_rerun 2.0 7
    check "OV14 fixture: two tabs, ASE-L's row in the first (shown), a net picked by hand in the second; both on run 1" \
        [list [pcall wviewer::tab_count $key] [expr {$id0 ne $id1}] [ov_shows $key]] {2 1 v(a):1}
    ov_key $key <Alt-Shift-Key-P>
    check "OV14 the key in the first tab: its waveform has two versions" [ov_shows $key] {{v(a):1 v(a):2:1+40}}
    pcall wviewer::select_tab $id1 $key
    update
    check "OV14 ...and so has the waveform of the tab that was not shown" [ov_shows $key] {{v(b):1 v(b):2:1+40}}
    ## what a saved state holds
    set snap [pcall wviewer::snapshot $key {}]
    set tabs [wviewer::dget $snap tabs {}]
    check "OV14 a saved state holds one version of each waveform in every tab, kept on nothing, with no mark" \
        [list [ov_marks [wviewer::dget $snap graphs {}]] \
              [lmap t $tabs {ov_marks [wviewer::dget [wviewer::dget $t layout {}] graphs {}]}]] \
        [list [list [list {v(b) {} {} {} {}}]] [list [list [list {v(a) {} {} {} {}}]] [list [list {v(b) {} {} {} {}}]]]]
    check "OV14 ...while the window still shows both versions" [ov_shows $key] {{v(b):1 v(b):2:1+40}}
    ## Ctrl-R in the first tab takes the later versions out of both
    pcall wviewer::select_tab $id0 $key
    update
    ov_key $key <Control-Key-r>
    set a [ov_shows $key]
    pcall wviewer::select_tab $id1 $key
    update
    check "OV14 Ctrl-R in the first tab: one version of each waveform there and in the tab that was not shown" \
        [list $a [ov_shows $key] [ov_marks [ov_gs $key]]] [list v(a):2 v(b):2 [list [list {v(b) {} {} {} {}}]]]
    check "OV14 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group OV16 {
    ## one strip, a waveform with a later version, and a trace added after it
    set key [ov_session ov16 tbov16 {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode single $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    ov_rerun 2.0 7
    ov_key $key <Alt-Shift-Key-P>
    pcall wviewer::add_trace $key 0 v(b)
    update
    check "OV16 fixture: one strip holds v(a), its later version, and v(b) plotted after the overlay" \
        [ov_shows $key] {{v(a):1 v(a):2:1+40 v(b):2}}
    ## the third trace is highlighted, and bold. The bold mark is written into
    ## the STRIP, as a click on the trace writes it: the model does not hold it
    ## until something folds the strips
    set ::wviewer::wavehl($key) {{0 2 1}}
    pcall wviewer::with_edit $key [list xschem setprop -fast rect 2 0 hilight_wave 2]
    check "OV16 fixture: the bold mark is on the strip and not in the model yet" \
        [list [pcall apply {{key} { xschem new_schematic switch [ov_drw $key] ; xschem getprop rect 2 0 hilight_wave }} $key] \
              [wviewer::dget [lindex [ov_gs $key] 0] hilight_wave {}]] {2 {}}
    ov_key $key <Control-Key-r>
    check "OV16 Ctrl-R takes the later version out from before it: the highlight and the bold mark follow v(b) to its new place" \
        [list [ov_shows $key] [pcall wviewer::wave_hilights $key] [wviewer::dget [lindex [ov_gs $key] 0] hilight_wave {}]] \
        {{{v(a):2 v(b):2}} {{0 1 1}} 1}
    ## the same with NOTHING kept: two versions of v(a) that both follow the
    ## result (what a finished run of another analysis leaves), then v(b)
    set G [dict remove [lindex [ov_gs $key] 0] hilight_wave sel_waves]
    set t0 [lindex [dict get $G traces] 0]
    set t1 [lindex [dict get $G traces] 1]
    pcall wviewer::set_graphs $key [list [dict replace $G traces \
        [list [dict replace $t0 ovl 1] [dict replace $t0 ovl 1 ogen 1 shade +40] $t1]]]
    pcall wviewer::regenerate $key [wviewer::live_axes $key]
    update
    set ::wviewer::wavehl($key) {{0 2 1}}
    pcall wviewer::with_edit $key [list xschem setprop -fast rect 2 0 hilight_wave 2]
    check "OV16 fixture: two versions of v(a) that both follow the result, nothing kept, v(b) after them bold on the strip" \
        [list [ov_shows $key] [pcall wviewer::held_traces $key] [wviewer::dget [lindex [ov_gs $key] 0] hilight_wave {}]] \
        {{{v(a):2 v(a):2:1+40 v(b):2}} 0 {}}
    ov_key $key <Control-Key-r>
    check "OV16 Ctrl-R with nothing kept: the later version goes all the same, and the highlight and the bold mark follow v(b)" \
        [list [ov_shows $key] [ov_marks [ov_gs $key]] [pcall wviewer::wave_hilights $key] [wviewer::dget [lindex [ov_gs $key] 0] hilight_wave {}]] \
        [list {{v(a):2 v(b):2}} [list [list {v(a) {} {} {} {}} {v(b) {} {} {} {}}]] {{0 1 1}} 1]
    check "OV16 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

## --- the rows of the review (issue 1780, "The review") ------------------------
## the saved result named `name` of session `key`: its results file
proc ov_saved_raw {key name} {
    foreach e [pcall ase::saved_list $key] {
        if {[ase::state_get [ase::saved_meta [dict get $e dir]] name] eq $name} {
            return [file join [dict get $e dir] [file tail $::ov_raw]]
        }
    }
    return {}
}
## the dialog's select of a row: the kind is saved, lastrun, path or loaded
proc ov_select {key path type kind} {
    pcall ase::ui::rsel_arm $key $path $type $kind
    set r [pcall ase::ui::rsel_commit $key]
    update
    return $r
}
## does the dialog's status carry the sentence that the waveforms stayed, and which
proc ov_status_how {key} {
    set st $::ase::ui::dlg($key,rselstatus)
    foreach how {all keys reload} {
        if {[string first [ase::ui::lbl_rsel_plots_kept $how] $st] >= 0} { return $how }
    }
    return none
}
## the file the viewer's context has current, and its analysis
proc ov_cur {key} {
    if {[catch {
        xschem new_schematic switch [ov_drw $key]
        set r [list [file tail [xschem raw rawfile]] [xschem raw sim_type]]
    } e]} { return ERR:$e }
    return $r
}
## a results file that holds a transient and an AC analysis, as a run of a bench
## with both writes it. v(b)'s first transient point is amp
proc ov_both {path amp} {
    ov_tran $path 10e-9 $amp
    set f [open $path a]
    fconfigure $f -translation binary
    set np 21
    puts -nonewline $f "Title: ov fixture\nDate: Thu Nov 26 00:00:00  2026\nPlotname: AC Analysis\nFlags: complex\nNo. Variables: 3\nNo. Points: $np\nVariables:\n\t0\tfrequency\tfrequency\n\t1\tv(a)\tvoltage\n\t2\tv(b)\tvoltage\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set fr [expr {pow(10.0, 6.0 * $i / ($np - 1.0))}]
        set m [expr {$amp / (1.0 + $i)}]
        puts -nonewline $f [binary format q6 [list $fr 0.0 $m 0.0 [expr {2 * $m}] 0.0]]
    }
    close $f
}

group OV18 {
    ## D1/U2/D6: back and forth between a saved result and the last run
    set key [ov_session ov18 tbov18 {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    pcall ase::saved_save $key gold {} {} 0
    set sraw [ov_saved_raw $key gold]
    pcall ase::ui::set_plot_after_sim $key 0
    ov_rerun 2.0 7
    ov_key $key <Control-Key-r>
    ov_select $key $sraw tran saved
    ov_key $key <Alt-Shift-Key-P>
    check "OV18 fixture: the viewer on run 2, the saved run 1 selected and overlaid" \
        [list [ov_shows $key] [ov_status_how $key]] {{{v(b):2 v(b):1:1+40} {v(a):2 v(a):1:1+40}} all}
    set r [ov_select $key $::ov_raw tran lastrun]
    check "OV18 the last run selected again: the first traces show it, so their pins come off; the dialog does not say the waveforms stayed, for every waveform has a trace on that result" \
        [list $r [ov_shows $key] [lindex [ov_legend $key 0] 0] [lindex [ov_legend $key 0] 1] [ov_status_how $key]] \
        {1 {{v(b):2 v(b):1:1+40} {v(a):2 v(a):1:1+40}} v(b) v(b)@gold none}
    set lay0 [wviewer::layout_for $key]
    set ::ov_logged {}
    ov_key $key <Alt-Shift-Key-P>
    check "OV18 Alt-Shift-P then adds nothing (it used to add the last run a second time): the model is what it was, nothing is logged, and the window says the result in view is shown" \
        [list [expr {[wviewer::layout_for $key] eq $lay0}] $::ov_logged [ov_notice $key]] \
        [list 1 {} [list {Every waveform in this window already shows the result in view (tbov18_ase.raw (tran)).} {There is nothing else to overlay.}]]
    ov_notice_close $key
    ov_select $key $sraw tran saved
    ov_key $key <Alt-Shift-Key-P>
    check "OV18 the saved result again, and the key: still two versions of each, and the window names the saved result" \
        [list [ov_shows $key] [ov_status_how $key] [lindex [ov_notice $key] 0]] \
        [list {{v(b):2 v(b):1:1+40} {v(a):2 v(a):1:1+40}} none {Every waveform in this window already shows the result in view (gold (tran)).}]
    ov_notice_close $key
    ## five more round trips: the databases in memory do not pile up
    set n0 [ov_ndbs $key]
    for {set i 0} {$i < 5} {incr i} {
        ov_select $key $::ov_raw tran lastrun
        ov_select $key $sraw tran saved
    }
    check "OV18 five more round trips: the databases in memory do not grow, the selected result is current and the waveforms show what they showed" \
        [list [expr {[ov_ndbs $key] <= $n0}] [ov_cur $key] [ov_shows $key]] \
        [list 1 [list [file tail $sraw] tran] {{v(b):2 v(b):1:1+40} {v(a):2 v(a):1:1+40}}]
    ## what the undo history is pinned to stays loaded for `u`; with no history
    ## nothing is left but the result in view and the copy the first traces are kept on
    pcall wviewer::clear_history $key
    ov_select $key $::ov_raw tran lastrun
    ov_select $key $sraw tran saved
    check "OV18 ...and with no undo history a round trip leaves two databases: the selected result and the run the first traces are kept on" \
        [list [ov_ndbs $key] [ov_shows $key]] {2 {{v(b):2 v(b):1:1+40} {v(a):2 v(a):1:1+40}}}
    check "OV18 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group OV19 {
    ## D2: a file picked by path in the dialog
    set key [ov_session ov19 tbov19 {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    set other [file join $::scratch ov19_other.raw]
    ov_tran $other 10e-9 5.0
    set r [ov_select $key $other tran path]
    check "OV19 a file picked by path in Results > Select: the waveform stays, and the dialog names the plot button and the two keys, which all reach that file" \
        [list $r [ov_shows $key] [ov_status_how $key] [ov_cur $key]] [list 1 v(a):1 all {ov19_other.raw tran}]
    check "OV19 ...and that file is what the viewer's keys read" [pcall ase::ui::reload_source $key] [list $other tran {}]
    set ::ov_said {}
    ov_key $key <Alt-Shift-Key-P>
    check "OV19 Alt-Shift-P draws it beside the waveform" \
        [list [ov_shows $key] [lsearch -all -inline -glob $::ov_said {wviewer: overlaid*}]] \
        [list {{v(a):1 v(a):5:1+40}} [list {wviewer: overlaid ov19_other.raw (tran): 1 trace added beside the earlier version. Ctrl-R goes back to one version of each.}]]
    ov_key $key <Control-Key-r>
    check "OV19 Ctrl-R brings the waveform to it" [ov_shows $key] v(a):5
    ## the next launch puts the session's own run in view again
    pcall ase::result_view_reset $key
    check "OV19 a new run of the session: its own result is what the keys read again" \
        [pcall ase::ui::reload_source $key] [list $::ov_raw tran {}]
    check "OV19 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group OV20 {
    ## D5/P3/U5: a bench with AC and transient; the waveforms are AC, ASE-L plots the transient
    set an {{type op enabled 1} {type dc enabled 0} {type ac enabled 1 points 10 start 1 stop 1e6} {type tran enabled 1 stop 10n step 100p}}
    set key [ov_session ov20 tbov20 {} {} $an]
    ov_both $::ov_raw 1.0
    pcall wviewer::open $key
    ov_ready $key
    check "OV20 fixture: the result's file holds a transient and an AC analysis, ASE-L plots the transient, and the viewer shows v(b) of the AC analysis" \
        [list [lindex [pcall ase::ui::reload_source $key] 1] [pcall wviewer::attach_raw $key $::ov_raw ac] \
              [pcall wviewer::add_trace $key 0 v(b)] [lindex [ov_cur $key] 1]] {tran 1 {} ac}
    update
    set v1 [ov_val_of_tr $key [lindex [dict get [lindex [ov_gs $key] 0] traces] 0] v(b)]
    file stat $::ov_raw a0
    ov_both $::ov_raw 3.0
    file mtime $::ov_raw [expr {$a0(mtime) + 7}]
    set ::ov_said {}
    ov_key $key <Alt-Shift-Key-P>
    set trs [dict get [lindex [ov_gs $key] 0] traces]
    check "OV20 the bench run again, Alt-Shift-P: the new run's AC analysis is drawn beside the AC waveform (the key used to refuse, saying the result held the transient)" \
        [list [llength $trs] [expr {[ov_val_of_tr $key [lindex $trs 0] v(b)] eq $v1}] \
              [expr {[ov_val_of_tr $key [lindex $trs 1] v(b)] ne $v1}] [wviewer::dget [lindex $trs 1] shade {}] [lindex [ov_cur $key] 1] \
              [lsearch -all -inline -glob $::ov_said {wviewer: overlaid*}] [ov_notice $key]] \
        [list 2 1 1 +40 ac [list {wviewer: overlaid tbov20_ase.raw (ac): 1 trace added beside the earlier version. Ctrl-R goes back to one version of each.}] {}]
    ## P3/D5: the dialog makes the transient of that file current; the waveforms are AC
    set r [ov_select $key $::ov_raw tran lastrun]
    check "OV20 Results > Select of the transient row of that file: the AC waveforms stay, and the dialog says they are of another analysis and names Ctrl-R alone" \
        [list $r [llength [dict get [lindex [ov_gs $key] 0] traces]] [ov_status_how $key] [lindex [ov_cur $key] 1]] {1 2 reload tran}
    set lay0 [wviewer::layout_for $key]
    ov_key $key <Alt-Shift-Key-P>
    check "OV20 ...and Alt-Shift-P judges by the waveforms: they are AC, the file's AC analysis is what they show, so nothing is added and no sentence about hertz and seconds is said" \
        [list [llength [dict get [lindex [ov_gs $key] 0] traces]] [pcall wviewer::held_traces $key] \
              [expr {[lsearch -glob $::ov_said {*do not share an X axis*}] >= 0}] [ov_notice $key]] {2 1 0 {}}
    ## the AC row of the last run chosen in the dialog, then a new run
    ov_select $key $::ov_raw ac lastrun
    set a [pcall ase::ui::reload_source $key]
    pcall ase::result_view_reset $key
    check "OV20 the AC row of the last run chosen in the dialog is what the keys read; a new run puts the analysis the session plots back" \
        [list $a [pcall ase::ui::reload_source $key]] [list [list $::ov_raw ac {}] [list $::ov_raw tran {}]]
    check "OV20 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## U1: a saved transient under a session that plots its AC analysis now
    set key [ov_session ov20b tbov20b {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall ase::saved_save $key gold {} {} 0
    set sraw [ov_saved_raw $key gold]
    set st [ase::session_state $key]
    dict set st analyses {{type op enabled 1} {type dc enabled 0} {type ac enabled 1 points 10 start 1 stop 1e6} {type tran enabled 0 stop 10n step 100p}}
    pcall ase::session_update $key $st
    ov_ac $::ov_raw
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    check "OV20 fixture: the session plots its AC analysis now, the viewer shows it, and a transient of an earlier day is saved as gold" \
        [list [pcall ase::plot_sim_type [ase::session_state $key]] [lindex [ov_cur $key] 1] [file isfile $sraw]] {ac ac 1}
    set r [ov_select $key $sraw tran saved]
    check "OV20 the saved transient selected: the AC waveform stays and the dialog names Ctrl-R alone" \
        [list $r [ov_status_how $key] [pcall ase::ui::reload_source $key]] [list 1 reload [list $sraw tran {}]]
    set ::ov_said {}
    ov_key $key <Control-Key-r>
    check "OV20 Ctrl-R brings the waveform to the saved transient, read as the transient it holds (it used to say nothing was read as its ac analysis)" \
        [list [lindex [ov_cur $key] 1] [ov_shows $key] [lsearch -all -inline -glob $::ov_said {wviewer: *reload*}]] \
        [list tran v(a):1 [list {wviewer: reloaded gold (tran) (1 trace kept on an earlier run shows it again)}]]
    check "OV20 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group OV21 {
    ## D8/P4/U6: a later version left alone; D7: a pasted version; D3: a run of another analysis
    set key [ov_session ov21 tbov21 {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    pcall ase::ui::set_plot_after_sim $key 0
    ov_rerun 2.0 7
    ov_key $key <Alt-Shift-Key-P>
    ## the first trace of the top strip is deleted by hand
    pcall wviewer::delete_items {} {{0 0}} {} $key
    update
    check "OV21 fixture: the first trace of v(b) deleted by hand: its later version stands alone, in its shade" \
        [list [ov_shows $key] [ov_color_prop [lindex [ov_gs $key] 0]]] {{v(b):2:1+40 {v(a):1 v(a):2:1+40}} 5+40}
    ov_key $key <Control-Key-r>
    set layer [dict get [lindex [dict get [lindex [ov_gs $key] 0] traces] 0] color]
    set cols [ov_colors $key]
    check "OV21 Ctrl-R: that trace is an ordinary one again: no mark, the layer alone on the strip, the layer's own colour on the screen and no shade" \
        [list [ov_marks [ov_gs $key]] [ov_color_prop [lindex [ov_gs $key] 0]] [ov_has $cols [ov_layer_col $layer]] \
              [ov_has $cols [pcall xschem get graph_shade_color $layer 40]]] \
        [list [list [list {v(b) {} {} {} {}}] [list {v(a) {} {} {} {}}]] 5 1 0]
    check "OV21 ...and a saved state holds no mark of it" \
        [ov_marks [wviewer::dget [pcall wviewer::snapshot $key {}] graphs {}]] [list [list {v(b) {} {} {} {}}] [list {v(a) {} {} {} {}}]]
    ## D7: a later version copied and pasted is a trace of its own
    ov_rerun 3.0 14
    ov_key $key <Alt-Shift-Key-P>
    pcall wviewer::with_edit $key [list xschem setprop -fast rect 2 0 hilight_wave 1]
    set c [pcall wviewer::copy_traces $key]
    set p [pcall wviewer::paste_traces $key]
    update
    set pasted {}
    foreach G [ov_gs $key] {
        foreach t [dict get $G traces] { lappend pasted [list [dict get $t vec] [wviewer::dget $t ovl {}] [wviewer::dget $t ogen {}] [wviewer::dget $t shade {}] [expr {[dict exists $t rawfile]}]] }
    }
    check "OV21 a later version copied and pasted: the copy carries no family, no version number and no shade" \
        [list [expr {$c > 0}] [expr {$p > 0}] [lsearch -all -inline -exact $pasted {v(b) {} {} {} 0}]] {1 1 {{v(b) {} {} {} 0}}}
    check "OV21 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## D3: Auto Plot on; a version; then a finished run of another analysis
    set key [ov_session ov21b tbov21b {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    ov_rerun 2.0 7
    pcall ase::ui::auto_plot_idle $key
    update
    ov_key $key <Alt-Shift-Key-P>
    check "OV21 fixture: Auto Plot on; the hand trace has two versions, on runs 1 and 2" [lindex [ov_shows $key] 0] {v(b):1 v(b):2:1+40}
    set st [ase::session_state $key]
    dict set st analyses {{type op enabled 1} {type dc enabled 0} {type ac enabled 1 points 10 start 1 stop 1e6} {type tran enabled 0 stop 10n step 100p}}
    pcall ase::session_update $key $st
    file stat $::ov_raw a0
    ov_ac $::ov_raw
    file mtime $::ov_raw [expr {$a0(mtime) + 7}]
    pcall ase::ui::auto_plot_idle $key
    update
    set vb {}
    foreach G [ov_gs $key] { foreach t [dict get $G traces] { if {[dict get $t vec] eq {v(b)}} { lappend vb [list [wviewer::dget $t ogen {}] [wviewer::dget $t shade {}] [dict exists $t rawfile]] } } }
    check "OV21 a finished run of another analysis: every trace follows it, so the two versions of the hand trace would be one curve drawn twice: the later one goes, the first stays with no mark" \
        [list [lindex [ov_cur $key] 1] $vb [pcall wviewer::held_traces $key]] {ac {{{} {} 0}} 0}
    check "OV21 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group OV22 {
    ## D4: a load made by another door leaves the versions on their data. A
    ## Direct Plot, since the user's ruling of 2026-11-26 (the builder's fifth
    ## choice), leaves every waveform on its data (the band OV30); the door that
    ## keeps the versions alone is wviewer::attach_raw itself, the load of a
    ## finished run's plot under Append
    set key [ov_session ov22 tbov22 {} 1.0 {} 1]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    pcall ase::ui::set_plot_after_sim $key 0
    ov_rerun 2.0 7 1
    ov_key $key <Alt-Shift-Key-P>
    ## a net plotted after the overlay has one version, on run 2
    pcall ase::ui::dp_finish $key {v(a)}
    update
    ov_rerun 3.0 14 1
    ## another run, and a net picked in the schematic reads it
    pcall ase::ui::dp_finish $key {v(c)}
    update
    proc ov_by {key} {
        set by [dict create]
        foreach G [ov_gs $key] { foreach t [dict get $G traces] { dict lappend by [dict get $t vec] "[ov_run_of_tr $key $t][expr {[wviewer::dget $t ogen {}] ne {} ? ":[dict get $t ogen]" : {}}]" } }
        return $by
    }
    set by [ov_by $key]
    check "OV22 v(b) has two versions (runs 1 and 2), v(a) one, on run 2; another run; a net picked in the schematic reads run 3: every waveform stays on the data it shows, v(a) with its one version too (the ruling; before it v(a) followed the read to run 3), and only the net picked is on run 3" \
        [list [dict get $by v(b)] [dict get $by v(a)] [dict get $by v(c)] [pcall wviewer::held_traces $key]] {{1 2:1} 2 3 3}
    ov_key $key <Alt-Shift-Key-P>
    set by [ov_by $key]
    check "OV22 ...and Alt-Shift-P then adds run 3 beside v(b) and v(a), each as its next version; v(c), on run 3 already, gets none" \
        [list [dict get $by v(b)] [dict get $by v(a)] [dict get $by v(c)]] {{1 2:1 3:2} {2 3:1} 3}
    ## another run, read by the door that keeps the versions alone
    ov_rerun 4.0 21 1
    pcall wviewer::attach_raw $key $::ov_raw tran
    update
    set by [ov_by $key]
    check "OV22 another run read by wviewer::attach_raw itself (the load of a finished run's plot under Append): the versions of v(b) and v(a) stay on runs 1 to 3, the ones that followed the result included, and v(c), a waveform with one version, follows the read to run 4" \
        [list [dict get $by v(b)] [dict get $by v(a)] [dict get $by v(c)]] {{1 2:1 3:2} {2 3:1} 4}
    ## a read that fails at that door: the versions are as they were
    ov_key $key <Alt-Shift-Key-P>
    file stat $::ov_raw a0
    ov_ac $::ov_raw
    file mtime $::ov_raw [expr {$a0(mtime) + 7}]
    set before [ov_by $key]
    set held0 [pcall wviewer::held_traces $key]
    set nd [ov_ndbs $key]
    pcall wviewer::attach_raw $key $::ov_raw tran
    update
    check "OV22 a load by that door that reads nothing: the versions, their pins and the data in memory are what they were" \
        [list [expr {[ov_by $key] eq $before}] [expr {[pcall wviewer::held_traces $key] == $held0}] [expr {[ov_ndbs $key] == $nd}]] {1 1 1}
    ## and the door still keeps the versions the next time it reads
    ov_tran $::ov_raw 10e-9 5.0 41 1
    file mtime $::ov_raw [expr {$a0(mtime) + 14}]
    pcall wviewer::attach_raw $key $::ov_raw tran
    update
    set by [ov_by $key]
    check "OV22 ...and the next load by that door keeps the versions again, none of them moved to run 5, and v(c), still a waveform with one version, follows it" \
        [list [dict get $by v(b)] [dict get $by v(a)] [dict get $by v(c)]] {{1 2:1 3:2 4:3} {2 3:1 4:2} 5}
    check "OV22 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group OV23 {
    ## D9: each kept version says when ITS data was written, a failed read in between or not
    ## (the first run is written at 01:02:10 today, the second 7 s later: two
    ## kept runs of one minute, which therefore carry their seconds)
    set key [ov_session ov23 tbov23 {{name A expr v(a) save 1 plot 1}} 1.0]
    file mtime $::ov_raw [clock scan 01:02:10]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    ov_rerun 2.0 7
    ov_key $key <Alt-Shift-Key-P>
    ## the file cannot be read as a transient; Ctrl-R fails; then the next run
    file stat $::ov_raw a0
    ov_ac $::ov_raw
    file mtime $::ov_raw [expr {$a0(mtime) + 7}]
    ov_key $key <Control-Key-r>
    ov_rerun 3.0 7
    ov_key $key <Alt-Shift-Key-P>
    set lg [ov_legend $key 0]
    check "OV23 a Ctrl-R that read nothing between two presses: the three versions still show runs 1, 2 and 3, and both earlier ones say the time of their own run (the second used to say @earlier)" \
        [list [ov_shows $key] [ov_noday $lg]] {{{v(a):1 v(a):2:1+40 v(a):3:2-35}} {A@01:02:10 A@01:02:17 A}}
    ## P2: the cursor read-out and the Delete dialog name the versions as the legend does
    set names [lmap e [pcall wviewer::readout_entries [ov_gs $key]] {lindex $e 1}]
    check "OV23 the cursor read-out names each version as its legend does" $names $lg
    pcall wviewer::delete_dialog $key
    update
    set dl {}
    catch {set dl [[wviewer::window_for $key].wvdel.items get 0 end]}
    catch {destroy [wviewer::window_for $key].wvdel}
    check "OV23 ...and so do the rows of the Delete dialog" \
        [lmap r [lsearch -all -inline -glob $dl {graph 0: *}] {lindex [split [string range $r 9 end] { }] 0}] $lg
    ## D11: a failed Ctrl-R with versions: the highlight and the bold trace are where they were
    set ::wviewer::wavehl($key) {{0 2 1}}
    pcall wviewer::with_edit $key [list xschem setprop -fast rect 2 0 hilight_wave 2]
    file stat $::ov_raw a0
    ov_ac $::ov_raw
    file mtime $::ov_raw [expr {$a0(mtime) + 7}]
    set before [ov_shows $key]
    ov_key $key <Control-Key-r>
    check "OV23 a Ctrl-R that reads nothing, with versions: they are all still there, the trace highlight is on its trace and the bold mark on its own" \
        [list [expr {[ov_shows $key] eq $before}] [pcall wviewer::wave_hilights $key] \
              [pcall apply {{key} { xschem new_schematic switch [ov_drw $key] ; xschem getprop rect 2 0 hilight_wave }} $key]] {1 {{0 2 1}} 2}
    check "OV23 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## D11: nothing to add but the result was read: it is logged; and the undo point
    set key [ov_session ov23b tbov23b {} 1.0 {} 1]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::dp_finish $key {v(c)}
    update
    pcall ase::ui::set_plot_after_sim $key 0
    ov_rerun 2.0 7 0
    set ::ov_logged {}
    ov_key $key <Alt-Shift-Key-P>
    check "OV23 the only waveform is of a net the new result lacks: the window says nothing was overlaid and why; the result was read, so the press is logged" \
        [list [ov_notice $key] $::ov_logged [pcall wviewer::held_traces $key]] \
        [list [list {Nothing was overlaid from tbov23b_ase.raw (tran): 1 trace with no data in it left as it is.} \
                    {Ctrl-R, or the plot button (~) in ASE-L, replaces every waveform with the result.}] \
              [list [list wviewer::overlay_latest $key]] 1]
    ov_notice_close $key
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    set key [ov_session ov23c tbov23c {} 1.0]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    set id0 [pcall wviewer::tab_id $key]
    pcall wviewer::new_tab $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    ov_rerun 2.0 7
    set h0 [wviewer::history_depth $key]
    ov_key $key <Alt-Shift-Key-P>
    set h1 [wviewer::history_depth $key]
    pcall wviewer::select_tab $id0 $key
    update
    check "OV23 the key in an empty tab while the waveform is in the tab that is not shown: that tab gets its version, and the tab shown takes no undo point for a change it did not see" \
        [list [expr {$h1 eq $h0}] [ov_shows $key]] {1 {{v(b):1 v(b):2:1+40}}}
    check "OV23 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## D9: a file loaded beside the result keeps its own time, not the result's
    set key [ov_session ov23e tbov23e {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    set side [file join $::scratch ov23e_side.raw]
    ov_tran $side 10e-9 9.0
    set sidx {}
    catch {
        xschem new_schematic switch [ov_drw $key]
        xschem raw read $side tran
        set sidx [dict get [wviewer::loaded_dbs] [list $side tran]]
        xschem raw switch $::ov_raw tran
    }
    pcall wviewer::add_graph $key
    set e [pcall wviewer::add_trace $key [expr {[llength [ov_gs $key]] - 1}] v(b) {} {} $sidx]
    update
    pcall ase::ui::set_plot_after_sim $key 0
    ov_rerun 2.0 7
    ov_key $key <Alt-Shift-Key-P>
    set lgA {}
    set lgS {}
    set gi 0
    foreach G [ov_gs $key] {
        foreach t [dict get $G traces] {
            if {[dict get $t vec] eq {v(a)}} { set lgA [ov_legend $key $gi] }
            if {[dict get $t vec] eq {v(b)}} { set lgS [ov_legend $key $gi] }
        }
        incr gi
    }
    check "OV23 a trace of a file loaded beside the result: the result's own waveform gets its version and its earlier trace says the run's time; the other file's trace, of whose data the window noted nothing, says the name of its file and never the result's time" \
        [list $e [llength $lgA] [regexp "^A@$::ov_when\$" [lindex $lgA 0]] $lgS] {{} 2 1 v(b)@ov23e_side}
    check "OV23 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## D10: the scripting door notes a file only when the engine read it
    set tok [ov_session ov23d tbov23d {} {}]
    set f [file join $::scratch ov23d.raw]
    ov_tran $f 10e-9 1.0
    pcall wviewer::open $tok
    ov_ready $tok
    pcall wviewer::display_raw $tok $f tran v(b)
    update
    file stat $f a0
    ov_tran $f 10e-9 4.0
    file mtime $f [expr {$a0(mtime) + 7}]
    pcall wviewer::display_raw $tok $f tran v(a)
    update
    ov_key $tok <Alt-Shift-Key-P>
    check "OV23 that door called again after the file was written: the engine switched to the copy in memory, so the key still knows the file is newer and draws it beside both traces" \
        [list [ov_shows $tok] [ov_notice $tok]] {{{v(b):1 v(a):1 v(b):4:1+40 v(a):4:1+40}} {}}
    check "OV23 no background error" $::ov_bg {}
    catch {wviewer::close $tok}
    catch {ase::session_close $tok}
}

group OV24 {
    ## P1: a colour with no room towards white or black
    set white -1
    set black -1
    for {set l 4} {$l < [llength $tctx::colors]} {incr l} {
        if {$white < 0 && [ov_layer_col $l] eq {#ffffff}} { set white $l }
        if {$black < 0 && [ov_layer_col $l] eq {#000000}} { set black $l }
    }
    if {$white >= 0} {
        set sh [lmap p {40 -35 65 -60} {pcall xschem get graph_shade_color $white $p}]
        check "OV24 a white layer: its four shades are four colours and none is white (a shade towards white used to be the trace's own colour)" \
            [list [llength [lsort -unique $sh]] [expr {{#ffffff} in $sh}] [join $sh ,]] {4 0 #cccccc,#a6a6a6,#8c8c8c,#666666}
    } else {
        puts "skip: OV24 the colour scheme has no white layer among the trace layers"
    }
    ## a black layer: no shipped scheme has one among the trace layers, so the
    ## suite makes layer 9 black for the row and puts its colour back
    set c0 $tctx::colors
    set d0 $::dark_colors
    set l0 $::light_colors
    set got {}
    if {[catch {
        lset ::dark_colors 9 #000000
        lset ::light_colors 9 #000000
        xschem build_colors
        set own [pcall xschem get graph_shade_color 9 0]
        set sh [lmap p {40 -35 65 -60} {pcall xschem get graph_shade_color 9 $p}]
        set got "$own [llength [lsort -unique $sh]] [expr {{#000000} in $sh}] [join $sh ,]"
    } e]} { set got ERR:$e }
    set ::dark_colors $d0
    set ::light_colors $l0
    set tctx::colors $c0
    catch {xschem build_colors}
    check "OV24 a black layer: its four shades are four colours and none is black (the fourth used to be the first one's grey)" \
        $got "#000000 4 0 #666666,#8c8c8c,#a6a6a6,#cccccc"
    check "OV24 ...and the layer has its own colour back" [pcall xschem get graph_shade_color 9 0] [ov_layer_col 9]
    check "OV24 a shade past 95 is held to 95, and a colour with room keeps its side" \
        [list [expr {[pcall xschem get graph_shade_color 5 400] eq [pcall xschem get graph_shade_color 5 95]}] \
              [expr {[pcall xschem get graph_shade_color 5 40] ne [pcall xschem get graph_shade_color 5 -40]}]] {1 1}
}

group OV25 {
    ## U3: the small window blames Auto Plot only when a finished run's plot is why
    set key [ov_session ov25 tbov25 {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::saved_save $key gold {} {} 0
    set sraw [ov_saved_raw $key gold]
    ov_rerun 2.0 7
    pcall ase::ui::auto_plot_idle $key
    update
    ov_key $key <Alt-Shift-Key-P>
    check "OV25 Auto Plot on, a finished run plotted: the window blames the option" \
        [regexp {^ASE-L plotted it when the simulation finished: Results > Auto Plot Outputs After Simulation is ticked} [lindex [ov_notice $key] 1]] 1
    ov_notice_close $key
    pcall ase::ui::set_plot_after_sim $key 0
    ov_key $key <Alt-Shift-Key-P>
    check "OV25 the option unticked since: the window does not say it is ticked" \
        [lindex [ov_notice $key] 1] {There is nothing newer to overlay.}
    ov_notice_close $key
    pcall ase::ui::set_plot_after_sim $key 1
    ov_key $key <Control-Key-r>
    ov_key $key <Alt-Shift-Key-P>
    check "OV25 the same, after a Ctrl-R: the reload is why the waveforms are on the latest result, and the window blames nothing" \
        [ov_notice $key] [list {Every waveform in this window already shows the latest result (tbov25_ase.raw (tran)).} {There is nothing newer to overlay.}]
    ov_notice_close $key
    ov_select $key $sraw tran saved
    pcall ase::ui::plot_outputs $key
    update
    ov_key $key <Alt-Shift-Key-P>
    check "OV25 a saved result selected and plotted with the plot button, Auto Plot still on: the window calls it the result in view, not the latest, and blames nothing" \
        [list [ov_shows $key] [ov_notice $key]] \
        [list v(a):1 [list {Every waveform in this window already shows the result in view (gold (tran)).} {There is nothing else to overlay.}]]
    ## U4: the keyboard. The window is up; the keys it recommends work on it
    set w [wviewer::window_for $key].wvnotice
    ov_rerun 3.0 14
    pcall ase::result_view_reset $key
    set ::ov_said {}
    event generate $w <Control-Key-r>
    update
    check "OV25 Ctrl-R typed while the small window has the keyboard: the window closes and the viewer reloads" \
        [list [winfo exists $w] [ov_shows $key] [llength [lsearch -all -glob $::ov_said {wviewer: reloaded*}]]] {0 v(a):3 1}
    ov_key $key <Alt-Shift-Key-P>
    set w [wviewer::window_for $key].wvnotice
    ## (whether the window manager hands the new window the keyboard is its
    ## own choice: openbox does. The rows type on the window for that case.)
    ov_rerun 4.0 21
    event generate $w <Alt-Shift-Key-P>
    update
    check "OV25 Alt-Shift-P typed on the window: it closes and the viewer overlays" \
        [list [winfo exists $w] [ov_shows $key]] {0 {{v(a):3 v(a):4:1+40}}}
    ov_key $key <Alt-Shift-Key-P>
    set w [wviewer::window_for $key].wvnotice
    event generate $w <Key-Shift_L>
    update
    set up [winfo exists $w]
    event generate $w <Key-a>
    update
    set drw25 [ov_drw $key]
    set kb25 [expr {$drw25 eq {} ? {} : [test_keyboard_first $drw25]}]
    check "OV25 a modifier alone leaves the window up; any other key closes it and the keyboard is the viewer's" \
        [list $up [winfo exists $w] [expr {$drw25 ne {} && $kb25 eq $drw25}]] {1 0 1}
    ## Tab typed on the window: Tk's own Tab binding must not run on a window that is gone
    ov_key $key <Alt-Shift-Key-P>
    set w [wviewer::window_for $key].wvnotice
    set bg0 [llength $::ov_bg]
    event generate $w <Key-Tab>
    update
    check "OV25 Tab typed on the small window closes it like any other key, with no background error" \
        [list [winfo exists $w] [expr {[llength $::ov_bg] - $bg0}]] {0 0}
    ## the window of one press does not outlive the next
    ov_key $key <Alt-Shift-Key-P>
    set up [winfo exists [wviewer::window_for $key].wvnotice]
    ov_rerun 5.0 28
    ov_key $key <Alt-Shift-Key-P>
    check "OV25 the window is up; another run, the key on the viewer: the versions are added and the window of the press before is gone" \
        [list $up [winfo exists [wviewer::window_for $key].wvnotice] [ov_shows $key]] {1 0 {{v(a):3 v(a):4:1+40 v(a):5:2-35}}}
    check "OV25 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## U8: a select plots nothing, a trace that had no data included
    set key [ov_session ov25b tbov25b {{name A expr v(a) save 1 plot 1}} 1.0 {} 1]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(c)}
    update
    pcall ase::saved_save $key gold {} {} 0
    set sraw [ov_saved_raw $key gold]
    pcall ase::ui::set_plot_after_sim $key 0
    ov_rerun 2.0 7 0
    ov_key $key <Control-Key-r>
    set tc {}
    foreach G [ov_gs $key] { foreach t [dict get $G traces] { if {[dict get $t vec] eq {v(c)}} { set tc $t } } }
    check "OV25 fixture: the latest run lacks v(c), so its trace draws nothing; the saved result holds it" \
        [ov_val_of_tr $key $tc v(c)] NOVEC
    ov_select $key $sraw tran saved
    set tc {}
    foreach G [ov_gs $key] { foreach t [dict get $G traces] { if {[dict get $t vec] eq {v(c)}} { set tc $t } } }
    check "OV25 the saved result selected: that trace still draws nothing (it used to be drawn from the saved result at once, under a sentence that said nothing moved)" \
        [list [ov_val_of_tr $key $tc v(c)] [wviewer::trace_held $tc] [ov_status_how $key]] {NOVEC 1 all}
    check "OV25 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

## --- the rows of the second review --------------------------------------------
## a session with row A and a net by hand, both plotted from run 1 (amplitude 1)
proc ov_two {sub cell {an {}} {extra 0}} {
    set key [ov_session $sub $cell {{name A expr v(a) save 1 plot 1}} 1.0 $an $extra]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    return $key
}

group OV26 {
    ## R2: `u` after a select round trip brings a trace back on the data it showed
    set key [ov_two ov26 tbov26]
    pcall ase::saved_save $key gold {} {} 0
    set sraw [ov_saved_raw $key gold]
    pcall ase::ui::set_plot_after_sim $key 0
    ov_rerun 2.0 7
    ov_key $key <Control-Key-r>
    ov_select $key $sraw tran saved
    ## an edit while the waveforms are kept on run 2: the hand trace is deleted
    pcall wviewer::delete_items {} {{0 0}} {} $key
    update
    ov_select $key $::ov_raw tran lastrun
    ov_select $key $sraw tran saved
    ov_key $key <Key-u>
    check "OV26 the waveforms kept on run 2 by a select, one of them deleted, the last run and the saved result selected again, then u: the trace comes back on run 2, kept, with its time (the copy it was kept on had been unloaded and kept again under another name, and the trace came back on the saved result)" \
        [list [ov_shows $key] [pcall wviewer::held_traces $key] [regexp "^v\\(b\\)@$::ov_when\$" [lindex [ov_legend $key 0] 0]]] \
        {{v(b):2 v(a):2} 2 1}
    ## R4: the dialog's Loaded list holds no row for a kept copy
    set rows [pcall ase::ui::rsel_rows $key]
    set lab [lmap r [ase::state_get $rows loaded] {ase::state_get $r label}]
    set pth [lmap r [ase::state_get $rows loaded] {ase::state_get $r path}]
    check "OV26 the dialog's Loaded list offers the selected result and no row for the copy the waveforms are kept on (a row that named no file)" \
        [list [expr {[llength $lab] >= 1}] [llength [lsearch -all -glob $pth *@held*]] [expr {[ov_ndbs $key] > [llength $lab]}]] {1 0 1}
    check "OV26 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## X4: a kept trace deleted by hand, selects, then u
    set key [ov_two ov26b tbov26b]
    pcall ase::saved_save $key gold {} {} 0
    set sraw [ov_saved_raw $key gold]
    ov_rerun 2.0 7
    pcall ase::ui::auto_plot_idle $key
    update
    pcall wviewer::delete_items {} {{0 0}} {} $key
    update
    ov_select $key $sraw tran saved
    ov_select $key $::ov_raw tran lastrun
    ov_key $key <Key-u>
    check "OV26 a hand trace kept on run 1 by a finished run, deleted, a select and back, then u: the trace is back on run 1, kept (the select used to unload the copy it was kept on)" \
        [list [lindex [ov_shows $key] 0] [regexp "^v\\(b\\)@$::ov_when\$" [lindex [ov_legend $key 0] 0]]] {v(b):1 1}
    check "OV26 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## X1: the Signal Browser reads its databases again after the keep
    set key [ov_two ov26c tbov26c]
    pcall ase::saved_save $key gold {} {} 0
    set sraw [ov_saved_raw $key gold]
    pcall ase::ui::set_plot_after_sim $key 0
    ov_rerun 2.0 7
    ov_key $key <Control-Key-r>
    set ::ov_br {}
    rename ::wviewer::browser_refresh ::wviewer::ov_br_orig
    proc ::wviewer::browser_refresh {token {reload 0}} {
        set names {}
        catch { foreach d [dict get [wviewer::rawinfo_parse [xschem raw info]] dbs] { lappend names [file tail [dict get $d path]] } }
        lappend ::ov_br [list $reload $names]
        return [::wviewer::ov_br_orig $token $reload]
    }
    ov_select $key $sraw tran saved
    set first [lindex $::ov_br end]
    set ::ov_br {}
    ov_select $key $::ov_raw tran lastrun
    set second [lindex $::ov_br end]
    rename ::wviewer::browser_refresh {}
    rename ::wviewer::ov_br_orig ::wviewer::browser_refresh
    check "OV26 a select that kept the waveforms: the Signal Browser reads its databases again AFTER the kept copy got its name; the select back, which unloads that copy: again after it went" \
        [list [lindex $first 0] [llength [lsearch -all -glob [lindex $first 1] *@held*]] \
              [lindex $second 0] [llength [lsearch -all -glob [lindex $second 1] *@held*]] [llength [lindex $second 1]]] {1 1 1 0 2}
    ## R3/X7: the viewer's own Location bar loads its file into the plots, after a select too
    ov_select $key $sraw tran saved
    set other [file join $::scratch ov26_other.raw]
    ov_tran $other 10e-9 5.0
    set held0 [pcall wviewer::held_traces $key]
    set bad [file join $::scratch ov26_not_a_raw.txt]
    set f [open $bad w] ; puts $f "not a results file" ; close $f
    set r0 [pcall wviewer::rawbar_load $key $bad]
    check "OV26 after a select the waveforms are kept on run 2; a file the engine cannot read, typed into the viewer's Location bar: they stay kept on it" \
        [list $held0 $r0 [ov_shows $key] [pcall wviewer::held_traces $key]] {2 0 {v(b):2 v(a):2} 2}
    set r1 [pcall wviewer::rawbar_load $key $other]
    update
    check "OV26 a results file typed there is loaded into the plots: every waveform shows it and nothing is kept (after a select it used to move no waveform)" \
        [list $r1 [ov_shows $key] [pcall wviewer::held_traces $key] [lindex [ov_legend $key 0] 0]] {1 {v(b):5 v(a):5} 0 v(b)}
    check "OV26 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## H2-2 (the second review of the rulings): R2's round trip in a run
    ## directory with a space in its name, which a kept name spells with `_`
    set key [ov_two {ov26 sp} tbov26sp]
    pcall ase::saved_save $key gold {} {} 0
    set sraw [ov_saved_raw $key gold]
    pcall ase::ui::set_plot_after_sim $key 0
    ov_rerun 2.0 7
    ov_key $key <Control-Key-r>
    ov_select $key $sraw tran saved
    pcall wviewer::delete_items {} {{0 0}} {} $key
    update
    ov_select $key $::ov_raw tran lastrun
    set back [list [ov_shows $key] [pcall wviewer::held_traces $key] [lindex [ov_legend $key 1] 0] [ov_ndbs $key]]
    ov_select $key $sraw tran saved
    set again [list [pcall wviewer::held_traces $key] [ov_ndbs $key]]
    ov_key $key <Key-u>
    check "OV26 in a run directory with a space in its name: the waveforms kept on run 2 by a select, the hand trace deleted, the last run selected again: row A shows the result in view under its plain name, nothing kept, and the copy went, two databases (the release compared the path the kept NAME spells, with `_` for the space, so the copy never was the file in view: A kept its time and a third database stayed). The saved result selected again and u: the trace is back on run 2, kept, with its time, and two databases are loaded" \
        [list $back $again [ov_shows $key] [pcall wviewer::held_traces $key] [regexp "^v\\(b\\)@$::ov_when\$" [lindex [ov_legend $key 0] 0]] [ov_ndbs $key]] \
        {{{{} v(a):2} 0 A 2} {1 2} {v(b):2 v(a):2} 2 1 2}
    ov_key $key <Key-U>
    check "OV26 ...and U takes the trace out again: row A alone, on run 2, kept" \
        [list [ov_shows $key] [pcall wviewer::held_traces $key] [ov_ndbs $key]] {{{} v(a):2} 1 2}
    check "OV26 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group OV27 {
    ## R5: Ctrl-R reads the analysis the waveforms show, as the key does
    set an {{type op enabled 1} {type dc enabled 0} {type ac enabled 1 points 10 start 1 stop 1e6} {type tran enabled 1 stop 10n step 100p}}
    set key [ov_session ov27 tbov27 {{name A expr v(a) save 1 plot 1}} {} $an]
    ov_both $::ov_raw 1.0
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::attach_raw $key $::ov_raw ac
    pcall wviewer::add_trace $key 0 v(b)
    update
    file stat $::ov_raw a0
    ov_both $::ov_raw 3.0
    file mtime $::ov_raw [expr {$a0(mtime) + 7}]
    ov_key $key <Alt-Shift-Key-P>
    set ::ov_said {}
    ov_key $key <Control-Key-r>
    check "OV27 an AC waveform with a later version from the new run, under a session that plots its transient: Ctrl-R goes back to one AC trace on the new run (it used to put the transient on that strip)" \
        [list [lindex [ov_cur $key] 1] [llength [dict get [lindex [ov_gs $key] 0] traces]] \
              [lsearch -all -inline -glob $::ov_said {wviewer: reloaded*}]] \
        [list ac 1 [list {wviewer: reloaded tbov27_ase.raw (ac) (1 trace kept on an earlier run shows it again) (1 later version of a waveform taken out)}]]
    ## X5: the row the dialog chose is what all three gestures read
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    check "OV27 fixture: the plot button plots the session's transient" [list [lindex [ov_cur $key] 1] [ov_shows $key]] {tran v(a):3}
    set va_t [ov_val_of_tr $key [lindex [dict get [lindex [ov_gs $key] 0] traces] 0] v(b)]
    ov_select $key $::ov_raw ac lastrun
    pcall ase::ui::plot_outputs $key
    update
    set va_a [ov_val_of_tr $key [lindex [dict get [lindex [ov_gs $key] 0] traces] 0] v(b)]
    check "OV27 the AC row of the last run chosen in the dialog, then the plot button: it plots that row's analysis" \
        [list [lindex [ov_cur $key] 1] [pcall wviewer::held_traces $key] [expr {$va_a ne $va_t}]] {ac 0 1}
    ov_key $key <Alt-Shift-Key-P>
    set n [lindex [ov_notice $key] 0]
    ov_notice_close $key
    set ::ov_said {}
    ov_key $key <Control-Key-r>
    check "OV27 ...and the key and Ctrl-R agree with it: the window says the AC analysis is shown, and Ctrl-R reads it again (the key used to say the transient was shown, and Ctrl-R then turned every waveform to AC)" \
        [list $n [lindex [ov_cur $key] 1] [lsearch -all -inline -glob $::ov_said {wviewer: reloaded*}]] \
        [list {Every waveform in this window already shows the result in view (tbov27_ase.raw (ac)).} ac [list {wviewer: reloaded tbov27_ase.raw (ac)}]]
    ## ...and Ctrl-R alone, while the waveforms still show the transient of a
    ## file that holds both analyses: the row the dialog chose rules
    pcall ase::result_view_reset $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    ov_select $key $::ov_raw ac lastrun
    set was [list [pcall wviewer::held_traces $key]]
    set ::ov_said {}
    ov_key $key <Control-Key-r>
    check "OV27 the AC row chosen while the waveform is kept on the transient: Ctrl-R reads the row the dialog chose, not the analysis shown" \
        [list [lindex $was 0] [lindex [ov_cur $key] 1] [pcall wviewer::held_traces $key] \
              [llength [lsearch -all -glob $::ov_said {wviewer: reloaded tbov27_ase.raw (ac)*}]]] {1 ac 0 1}
    ## R6: a window that shows two analyses
    pcall ase::result_view_reset $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    ov_select $key $::ov_raw ac lastrun
    pcall wviewer::add_graph $key
    pcall wviewer::add_trace $key [expr {[llength [ov_gs $key]] - 1}] v(b)
    update
    set ::ov_logged {}
    ov_key $key <Alt-Shift-Key-P>
    check "OV27 a window with a waveform kept on the transient and one that follows the AC analysis in view, nothing new: the window says nothing was overlaid and that one trace is of another analysis; nothing is logged" \
        [list [ov_notice $key] $::ov_logged] \
        [list [list {Nothing was overlaid from tbov27_ase.raw (ac): 1 trace of another analysis left as it is.} \
                    {Ctrl-R, or the plot button (~) in ASE-L, replaces every waveform with the result.}] {}]
    ov_notice_close $key
    file stat $::ov_raw a0
    ov_both $::ov_raw 5.0
    file mtime $::ov_raw [expr {$a0(mtime) + 7}]
    set ::ov_said {}
    ov_key $key <Alt-Shift-Key-P>
    check "OV27 the bench run again: the AC waveform gets its version, the transient one is left, and the sentence counts it" \
        [lsearch -all -inline -glob $::ov_said {wviewer: overlaid*}] \
        [list {wviewer: overlaid tbov27_ase.raw (ac): 1 trace added beside the earlier version (1 trace of another analysis left as it is). Ctrl-R goes back to one version of each.}]
    check "OV27 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## R1: a saved transient under a session that plots its AC analysis: the plot button
    set key [ov_session ov27b tbov27b {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall ase::saved_save $key gold {} {} 0
    set sraw [ov_saved_raw $key gold]
    set st [ase::session_state $key]
    dict set st analyses {{type op enabled 1} {type dc enabled 0} {type ac enabled 1 points 10 start 1 stop 1e6} {type tran enabled 0 stop 10n step 100p}}
    pcall ase::session_update $key $st
    ov_ac $::ov_raw
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    ov_select $key $sraw tran saved
    ov_key $key <Alt-Shift-Key-P>
    check "OV27 an AC window, the saved transient selected, Alt-Shift-P: the window names the saved result, says it holds none of the analysis shown, and promises Ctrl-R alone" \
        [ov_notice $key] [list {The waveforms in this window are of the ac analysis, and gold (tran), which ASE-L has in view, holds none of it to draw beside them: nothing is overlaid.} \
                               {Ctrl-R replaces the waveforms with that result.}]
    ov_notice_close $key
    pcall ase::ui::plot_outputs $key
    update
    check "OV27 the plot button then plots the saved result as the transient it holds: ASE-L's row and the net plotted by hand both show it, nothing is kept, and the strips are on its ten nanoseconds (the row used to be a sliver on the AC axis beside a hand trace left on the AC run)" \
        [list [lindex [ov_cur $key] 1] [ov_shows $key] [pcall wviewer::held_traces $key] \
              [expr {[lindex [ov_x $key 0] 1] < 1e-6}] [expr {[lindex [ov_x $key 1] 1] < 1e-6}]] {tran {v(b):1 v(a):1} 0 1 1}
    check "OV27 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group OV28 {
    ## X3: a later version of ASE-L's row in a tab that is not shown, a hand trace beside it, a finished run under Replace
    set key [ov_two ov28 tbov28]
    pcall ase::ui::set_plot_after_sim $key 0
    ov_rerun 2.0 7
    ov_key $key <Alt-Shift-Key-P>
    set id0 [pcall wviewer::tab_id $key]
    pcall wviewer::new_tab $key
    update
    pcall ase::ui::set_plot_after_sim $key 1
    ov_rerun 3.0 14
    pcall ase::ui::auto_plot_idle $key
    update
    pcall wviewer::select_tab $id0 $key
    update
    check "OV28 two versions of ASE-L's row and of a hand trace in one tab; a new tab; a finished run under Replace plots there: in the first tab every version is still on its run (the row's later version used to move to run 3 when a hand trace stood beside it)" \
        [ov_shows $key] {{v(b):1 v(b):2:1+40} {v(a):1 v(a):2:1+40}}
    check "OV28 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## X8: who is blamed after a Direct Plot (it leaves ASE-L's row on run 2
    ## since the ruling of the fifth choice; the load is recorded as made by hand)
    set key [ov_session ov28b tbov28b {{name A expr v(a) save 1 plot 1}} 1.0 {} 1]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    ov_rerun 2.0 7 1
    pcall ase::ui::auto_plot_idle $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    ov_rerun 3.0 14 1
    pcall ase::ui::dp_finish $key {v(c)}
    update
    pcall ase::ui::set_plot_after_sim $key 1
    ov_key $key <Alt-Shift-Key-P>
    check "OV28 a run that plotted; the option off, another run that plotted nothing, a net picked in the schematic reads it and leaves ASE-L's row on run 2 (the ruling of 2026-11-26; before it the row moved to run 3); the option on again; Alt-Shift-P draws run 3 beside the row, and no window comes up" \
        [list [ov_shows $key] [ov_notice $key]] {{v(c):3 {v(a):2 v(a):3:1+40}} {}}
    ov_key $key <Alt-Shift-Key-P>
    check "OV28 ...pressed again, every waveform has a version on run 3, which the Direct Plot read: the window says nothing is newer and does not blame the option" \
        [list [pcall wviewer::data_from $key] [lindex [ov_notice $key] 1]] {hand {There is nothing newer to overlay.}}
    ov_notice_close $key
    check "OV28 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## X9: a saved copy of the run a trace is kept on is that run's data
    set key [ov_two ov28c tbov28c]
    pcall ase::saved_save $key gold {} {} 0
    set sraw [ov_saved_raw $key gold]
    catch {file mtime $sraw [file mtime $::ov_raw]}
    ov_rerun 2.0 7
    pcall ase::ui::auto_plot_idle $key
    update
    check "OV28 fixture: run 1 saved as gold; a finished run leaves the hand trace kept on run 1 and puts ASE-L's row on run 2" \
        [list [ov_shows $key] [pcall wviewer::held_traces $key]] {{v(b):1 v(a):2} 1}
    ov_select $key $sraw tran saved
    ov_key $key <Alt-Shift-Key-P>
    check "OV28 the saved result selected and overlaid: the hand trace shows that very data already and gets no second curve of it; ASE-L's row, which is on run 2, gets its version" \
        [ov_shows $key] {v(b):1 {v(a):2 v(a):1:1+40}}
    check "OV28 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group OV29 {
    ## the last check's findings. 1: the session's analyses were changed and it
    ## ran again; Ctrl-R reads the result as the analysis ASE-L names
    set an_ac {{type op enabled 1} {type dc enabled 0} {type ac enabled 1 points 10 start 1 stop 1e6} {type tran enabled 0 stop 10n step 100p}}
    set an_tr {{type op enabled 1} {type dc enabled 0} {type ac enabled 0 points 10 start 1 stop 1e6} {type tran enabled 1 stop 10n step 100p}}
    set key [ov_session ov29 tbov29 {{name A expr v(a) save 1 plot 1}} {} $an_ac]
    ov_ac $::ov_raw
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    pcall ase::ui::set_plot_after_sim $key 0
    set st [ase::session_state $key]
    dict set st analyses $an_tr
    pcall ase::session_update $key $st
    file stat $::ov_raw a0
    ov_tran $::ov_raw 10e-9 2.0
    file mtime $::ov_raw [expr {$a0(mtime) + 7}]
    pcall ase::result_view_reset $key
    check "OV29 fixture: two AC waveforms; the session now runs a transient alone and its file holds no AC analysis" \
        [list [ov_cur $key] [pcall ase::ui::reload_source $key] [pcall wviewer::held_traces $key]] \
        [list {tbov29_ase.raw ac} [list $::ov_raw tran {}] 0]
    ov_key $key <Alt-Shift-Key-P>
    check "OV29 the key: nothing of the analysis shown to draw beside the waveforms, and the window names Ctrl-R" \
        [list [ov_cur $key] [lindex [ov_notice $key] 1]] \
        {{tbov29_ase.raw ac} {Ctrl-R replaces the waveforms with that result.}}
    ov_notice_close $key
    ## as a finished run's plot leaves the window: the reload has to say that it loaded
    pcall wviewer::data_from $key run
    set ::ov_said {}
    ov_key $key <Control-Key-r>
    check "OV29 ...and Ctrl-R does: the file holds none of the analysis shown, so it is read as the analysis ASE-L names (the read used to be refused and nothing moved)" \
        [list [ov_shows $key] [ov_cur $key] [lsearch -all -inline -glob $::ov_said {wviewer: *reload*}] [pcall wviewer::held_traces $key]] \
        {{v(b):2 v(a):2} {tbov29_ase.raw tran} {{wviewer: reloaded tbov29_ase.raw (tran)}} 0}
    pcall ase::ui::set_plot_after_sim $key 1
    ov_key $key <Alt-Shift-Key-P>
    check "OV29 ...and the key after it: nothing is newer, and the window does not name the Auto Plot option, for Ctrl-R loaded and not a finished run's plot" \
        [list [pcall wviewer::data_from $key] [lindex [ov_notice $key] 1]] {reload {There is nothing newer to overlay.}}
    ov_notice_close $key
    check "OV29 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## 2: the zoom of ASE-L's strip across a finished run under Replace, when
    ## its row had versions (issue 1733's ruling)
    foreach hand {1 0} zoom {engine model} {
        set key [ov_session ov29z$hand tbov29z$hand {{name A expr v(a) save 1 plot 1}} 1.0 {} 1]
        pcall wviewer::open $key
        ov_ready $key
        pcall wviewer::set_plot_mode multi $key
        pcall wviewer::clear_all $key
        pcall ase::ui::plot_outputs $key
        if {$hand} { pcall ase::ui::dp_finish $key {v(b)} }
        update
        pcall ase::ui::set_plot_after_sim $key 0
        ov_rerun 2.0 7 1
        ov_key $key <Alt-Shift-Key-P>
        set n [llength [ov_gs $key]]
        if {$zoom eq {engine}} {
            ## a zoom made on the strip itself: it lives in the rect
            catch {
                xschem new_schematic switch [ov_drw $key]
                for {set i 0} {$i < $n} {incr i} { xschem graph_axis_zoom $i x 2e-9 5e-9 }
            }
        } else {
            ## a range the viewer wrote: it lives in the model
            for {set i 0} {$i < $n} {incr i} { pcall wviewer::apply_range $key $i 2e-9 5e-9 {} {} }
        }
        update
        set before [lmap i [lrange {0 1} 0 [expr {$n - 1}]] {ov_x $key $i}]
        ov_rerun 3.0 14 1
        pcall ase::result_view_reset $key
        pcall ase::ui::set_plot_after_sim $key 1
        pcall ase::ui::auto_plot_idle $key
        update
        set ai [expr {$n - 1}]
        check "OV29 two versions of ASE-L's row[expr {$hand ? { and of a hand trace} : {}}], every strip zoomed in X ($zoom); a finished run under Replace: the row is alone on run 3, and its strip keeps the X window (it was fitted again), with Y fitted to the new run over it" \
            [list $before [ov_shows $key] [ov_x $key $ai] [ov_y $key $ai]] \
            [list [lrepeat $n {2e-9 5e-9}] [expr {$hand ? {{v(b):1 v(b):2:1+40} v(a):3} : {v(a):3}}] {2e-9 5e-9} {0.6 1.5}]
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    ## ...and the ranges the viewer wrote, one per strip, with two rows: each
    ## row's strip takes back the range that was set for it
    set key [ov_session ov29m tbov29m {{name A expr v(a) save 1 plot 1} {name B expr v(b) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    ov_rerun 2.0 7
    ov_key $key <Alt-Shift-Key-P>
    set gi 0
    foreach G [ov_gs $key] {
        set v [dict get [lindex [dict get $G traces] 0] vec]
        pcall wviewer::apply_range $key $gi 2e-9 5e-9 0 [expr {$v eq {v(a)} ? 5 : 7}]
        incr gi
    }
    update
    ov_rerun 3.0 14
    pcall ase::result_view_reset $key
    pcall ase::ui::set_plot_after_sim $key 1
    pcall ase::ui::auto_plot_idle $key
    update
    set got {}
    set gi 0
    foreach G [ov_gs $key] {
        lappend got [list [lmap t [dict get $G traces] {dict get $t vec}] [ov_x $key $gi] [ov_y $key $gi]]
        incr gi
    }
    check "OV29 two rows with versions, an X and a Y range written on each strip; a finished run under Replace: each row is alone on run 3 and its strip has the range that was set for it" \
        [list [ov_shows $key] [lsort $got]] [list {v(b):3 v(a):3} [lsort {{v(a) {2e-9 5e-9} {0 5}} {v(b) {2e-9 5e-9} {0 7}}}]]
    check "OV29 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## ...and when the row was kept by Results > Select
    set key [ov_session ov29s tbov29s {{name A expr v(a) save 1 plot 1}} 1.0 {} 1]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::saved_save $key gold {} {} 0
    set sraw [ov_saved_raw $key gold]
    pcall ase::ui::set_plot_after_sim $key 0
    ov_rerun 2.0 7 1
    ov_key $key <Control-Key-r>
    ov_select $key $sraw tran saved
    catch {
        xschem new_schematic switch [ov_drw $key]
        xschem graph_axis_zoom 0 x 2e-9 5e-9
    }
    update
    check "OV29 fixture: ASE-L's row kept on run 2 by a select of a saved result, its strip zoomed in X" \
        [list [ov_shows $key] [pcall wviewer::held_traces $key] [ov_x $key 0]] {v(a):2 1 {2e-9 5e-9}}
    ov_rerun 3.0 14 1
    pcall ase::result_view_reset $key
    pcall ase::ui::set_plot_after_sim $key 1
    pcall ase::ui::auto_plot_idle $key
    update
    check "OV29 a finished run under Replace: the row is on run 3, nothing kept, and its strip keeps the X window" \
        [list [ov_shows $key] [pcall wviewer::held_traces $key] [ov_x $key 0] [ov_y $key 0]] {v(a):3 0 {2e-9 5e-9} {0.6 1.5}}
    check "OV29 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## 3: `u` after a reload between two selects. The load of Ctrl-R drops the
    ## kept copy the undo history names; kept again at the next select, the
    ## same data answers to the name the history knows
    set key [ov_two ov29u tbov29u]
    pcall ase::saved_save $key gold {} {} 0
    set sraw [ov_saved_raw $key gold]
    pcall ase::ui::set_plot_after_sim $key 0
    ov_rerun 2.0 7
    ov_key $key <Control-Key-r>
    ov_select $key $sraw tran saved
    pcall wviewer::delete_items {} {{0 0}} {} $key
    update
    ov_select $key $::ov_raw tran lastrun
    ov_key $key <Control-Key-r>
    check "OV29 fixture: both waveforms kept on run 2 by a select of the saved run 1, the hand trace deleted, the last run selected again, Ctrl-R: one copy of the data is loaded" \
        [list [ov_shows $key] [pcall wviewer::held_traces $key] [ov_ndbs $key]] {{{} v(a):2} 0 1}
    ov_select $key $sraw tran saved
    check "OV29 fixture: the saved result selected once more: the row is kept on run 2 again" \
        [list [ov_shows $key] [pcall wviewer::held_traces $key]] {{{} v(a):2} 1}
    ov_key $key <Key-u>
    check "OV29 `u` brings the deleted trace back on the data it showed, and leaves the row on its own (both used to come back plain, drawing the saved result, with no cue)" \
        [list [ov_shows $key] [pcall wviewer::held_traces $key] \
              [regexp "^v\\(b\\)@$::ov_when\$" [lindex [ov_legend $key 0] 0]] [regexp "^A@$::ov_when\$" [lindex [ov_legend $key 1] 0]]] \
        {{v(b):2 v(a):2} 2 1 1}
    ov_key $key <Alt-Shift-Key-P>
    check "OV29 ...and the key then draws the saved result beside each" [ov_shows $key] {{v(b):2 v(b):1:1+40} {v(a):2 v(a):1:1+40}}
    check "OV29 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## ...and at the overlay's own keep: a saved result that the viewer shows
    ## is kept, dropped by a load, shown and kept again
    set key [ov_two ov29n tbov29n]
    pcall ase::saved_save $key gold {} {} 0
    set sraw [ov_saved_raw $key gold]
    pcall ase::ui::set_plot_after_sim $key 0
    set names {}
    foreach {amp dt} {2.0 7 3.0 14} {
        ov_rerun $amp $dt
        pcall ase::result_view_reset $key
        ov_key $key <Control-Key-r>
        ov_select $key $sraw tran saved
        ov_key $key <Control-Key-r>
        lappend names [list [ov_shows $key] [pcall wviewer::held_traces $key] [ov_ndbs $key]]
        ov_rerun [expr {$amp + 0.5}] [expr {$dt + 3}]
        pcall ase::result_view_reset $key
        ov_key $key <Alt-Shift-Key-P>
        lappend names [ov_shows $key] [wviewer::dget [lindex [dict get [lindex [ov_gs $key] 0] traces] 0] rawfile {}]
    }
    lassign $names f1 s1 n1 f2 s2 n2
    check "OV29 fixture: the saved result shown alone (selected, then Ctrl-R), twice, with a new run and the key after each" \
        [list $f1 $s1 $f2 $s2] \
        {{{v(b):1 v(a):1} 0 1} {{v(b):1 v(b):2.5:1+40} {v(a):1 v(a):2.5:1+40}} {{v(b):1 v(a):1} 0 1} {{v(b):1 v(b):3.5:1+40} {v(a):1 v(a):3.5:1+40}}}
    check "OV29 the saved result kept by the key the second time answers to the kept name it had the first time: the name the undo history knows" \
        [list [expr {$n1 eq $n2}] [regexp {@held[0-9]+$} $n1] [string match [file dirname $sraw]* $n1]] {1 1 1}
    check "OV29 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## 4: a modifier the first list did not name
    set key [ov_session ov29k tbov29k {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    ov_key $key <Alt-Shift-Key-P>
    set w [wviewer::window_for $key].wvnotice
    set ups {}
    foreach k {Super_L ISO_Level3_Shift ISO_Level5_Shift Control_L Alt_L} {
        if {[catch {event generate $w <Key-$k>} e]} { lappend ups ERR:$e ; continue }
        update
        lappend ups [winfo exists $w]
    }
    event generate $w <Key-ISO_Left_Tab>
    update
    check "OV29 the Super key, AltGr and its kin typed alone on the small window leave it up, as Control and Alt do; Shift-Tab closes it" \
        [list $ups [winfo exists $w]] {{1 1 1 1 1} 0}
    check "OV29 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group OV17 {
    ## a saved copy of the run in view has the run file's size and, here, its
    ## time: the two files are told apart by their names
    set key [ov_session ov17 tbov17 {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::saved_save $key twin {} {} 0
    set sraw {}
    foreach e [pcall ase::saved_list $key] {
        if {[ase::state_get [ase::saved_meta [dict get $e dir]] name] eq {twin}} {
            set sraw [file join [dict get $e dir] [file tail $::ov_raw]]
        }
    }
    catch {file mtime $sraw [file mtime $::ov_raw]}
    check "OV17 fixture: the saved copy has the run file's time and size" \
        [expr {[wviewer::file_stamp $sraw] eq [wviewer::file_stamp $::ov_raw] && [llength [wviewer::file_stamp $sraw]] == 2}] 1
    pcall ase::ui::rsel_arm $key $sraw tran saved
    pcall ase::ui::rsel_commit $key
    update
    ## ASE-L goes back to the latest run, and the viewer is not told
    pcall ase::result_sel_note $key {}
    check "OV17 fixture: the viewer's data is the saved copy, ASE-L has the latest run in view; the copy is the run's own data, so the select kept nothing" \
        [list [file tail [file dirname [pcall apply {{key} { xschem new_schematic switch [ov_drw $key] ; xschem raw rawfile }} $key]]] \
              [pcall ase::last_rawfile $key] [pcall wviewer::held_traces $key]] [list twin $::ov_raw 0]
    set ::ov_said {}
    ov_key $key <Alt-Shift-Key-P>
    check "OV17 the key reads the run's own file, though the copy in the viewer has its time and size: the viewer's data is the run again, the trace shows it with no pin and no second version" \
        [list [pcall apply {{key} { xschem new_schematic switch [ov_drw $key] ; xschem raw rawfile }} $key] \
              [ov_shows $key] [pcall wviewer::held_traces $key] [ov_notice $key]] \
        [list $::ov_raw v(a):1 0 {}]
    check "OV17 ...and the sentence says the result is shown and that nothing had an earlier version" \
        [lsearch -all -inline -glob $::ov_said {wviewer: *is shown; no waveform*}] \
        [list {wviewer: tbov17_ase.raw (tran) is shown; no waveform had an earlier version to keep beside it}]
    check "OV17 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

group OV15 {
    ## a session with no results file of its own; a file typed into the
    ## viewer's Location bar is the result the key reads
    set tok [ov_session ov15 tbov15 {} {}]
    set f [file join $::scratch ov15.raw]
    ov_tran $f 10e-9 1.0
    check "OV15 fixture: the session answers nothing; a file is loaded through the viewer's Location bar and v(b) plotted from it" \
        [list [pcall ase::ui::reload_source $tok] [pcall wviewer::open $tok] [ov_ready $tok] \
              [pcall wviewer::rawbar_load $tok $f] [pcall wviewer::add_trace $tok 0 v(b)]] {{} 1 1 1 {}}
    update
    set lay0 [wviewer::layout_for $tok]
    ov_key $tok <Alt-Shift-Key-P>
    check "OV15 the key right after: the window shows that very file, so nothing changes and the small window says so" \
        [list [expr {[wviewer::layout_for $tok] eq $lay0}] [ov_ndbs $tok] [lindex [ov_notice $tok] 0]] \
        [list 1 1 {Every waveform in this window already shows the latest result (ov15.raw (tran)).}]
    ov_notice_close $tok
    file stat $f a0
    ov_tran $f 10e-9 4.0
    file mtime $f [expr {$a0(mtime) + 7}]
    ov_key $tok <Alt-Shift-Key-P>
    check "OV15 the file written again: the key draws it beside what was shown" [ov_shows $tok] {{v(b):1 v(b):4:1+40}}
    ## a state restored into a window that has read nothing yet
    set snap [pcall wviewer::snapshot $tok {}]
    dict set snap graphs [list [dict create traces [list [tr v(b)]]]]
    catch {wviewer::close $tok}
    catch {ase::session_close $tok}
    set tok [ov_session ov15r tbov15r {} {}]
    pcall wviewer::open $tok
    ov_ready $tok
    check "OV15 fixture: a saved state is restored into a fresh window on that file" \
        [list [pcall wviewer::restore $tok $snap $f tran] [ov_shows $tok]] {1 v(b):4}
    update
    ov_key $tok <Alt-Shift-Key-P>
    check "OV15 the key after a restore: the window shows the file as it stands, nothing is read or added" \
        [list [ov_shows $tok] [ov_ndbs $tok] [lindex [ov_notice $tok] 0]] \
        [list v(b):4 1 {Every waveform in this window already shows the latest result (ov15.raw (tran)).}]
    ov_notice_close $tok
    catch {wviewer::close $tok}
    catch {ase::session_close $tok}
    set tok [ov_session ov15b tbov15b {} {}]
    pcall wviewer::open $tok
    ov_ready $tok
    check "OV15 fixture: a file attached with its trace by the scripting door" [pcall wviewer::display_raw $tok $f tran v(b)] 1
    update
    ov_key $tok <Alt-Shift-Key-P>
    check "OV15 the key after that door: nothing is read or added either" \
        [list [ov_shows $tok] [ov_ndbs $tok] [lindex [ov_notice $tok] 0]] \
        [list v(b):4 1 {Every waveform in this window already shows the latest result (ov15.raw (tran)).}]
    check "OV15 no background error" $::ov_bg {}
    catch {wviewer::close $tok}
    catch {ase::session_close $tok}
}

# =============================================================================
# THE USER'S RULING OF 2026-11-26 (the builder's fifth choice), asked "Direct
# Plot (Ctrl-4) after a second run: should the waveforms already in the viewer
# switch to the new run?": "Stay on run 1 -- Direct Plot adds only the net you
# clicked. OUT and IN keep showing run 1, with names like OUT@14:02:11.
# Alt-Shift-P can then overlay run 2 on them, and Ctrl-R moves everything to
# run 2."
# =============================================================================
## the fixture of that scenario: a transient of v(out), v(in) and v(vb), where
## v(vb) stands at `amp` throughout, so its first point in the database a
## trace names says which run the trace shows (ov_shows with the probe v(vb)).
## `tend` is where the sweep ends
proc ov_oiv {path amp {np 41} {tend 10e-9}} {
    set f [open $path w]
    fconfigure $f -translation binary
    puts -nonewline $f "Title: ov fixture\nDate: Thu Nov 26 00:00:00  2026\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: 4\nNo. Points: $np\nVariables:\n\t0\ttime\ttime\n\t1\tv(out)\tvoltage\n\t2\tv(in)\tvoltage\n\t3\tv(vb)\tvoltage\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set u [expr {$i / ($np - 1.0)}]
        puts -nonewline $f [binary format q4 [list [expr {$tend * $u}] [expr {$amp * (1.0 + $u)}] [expr {$amp * (1.0 - 0.5 * $u)}] $amp]]
    }
    close $f
}
## ...written again: another amplitude, a later time
proc ov_oiv_rerun {amp dt {tend 10e-9}} {
    file stat $::ov_raw a0
    ov_oiv $::ov_raw $amp 41 $tend
    file mtime $::ov_raw [expr {$a0(mtime) + $dt}]
    return [expr {[file mtime $::ov_raw] != $a0(mtime)}]
}
## ...the same nets as an AC analysis alone
proc ov_oiv_ac {path {np 21}} {
    set f [open $path w]
    fconfigure $f -translation binary
    puts -nonewline $f "Title: ov fixture\nDate: Thu Nov 26 00:00:00  2026\nPlotname: AC Analysis\nFlags: complex\nNo. Variables: 4\nNo. Points: $np\nVariables:\n\t0\tfrequency\tfrequency\n\t1\tv(out)\tvoltage\n\t2\tv(in)\tvoltage\n\t3\tv(vb)\tvoltage\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set fr [expr {pow(10.0, 6.0 * $i / ($np - 1.0))}]
        set m [expr {1.0 / (1.0 + $i)}]
        puts -nonewline $f [binary format q8 [list $fr 0.0 $m 0.0 [expr {2 * $m}] 0.0 0.5 0.0]]
    }
    close $f
}
## ...a transient of the same nets without v(in): a run that no longer saves it
proc ov_oiv_noin {path amp {np 41}} {
    set f [open $path w]
    fconfigure $f -translation binary
    puts -nonewline $f "Title: ov fixture\nDate: Thu Nov 26 00:00:00  2026\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: 3\nNo. Points: $np\nVariables:\n\t0\ttime\ttime\n\t1\tv(out)\tvoltage\n\t2\tv(vb)\tvoltage\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set u [expr {$i / ($np - 1.0)}]
        puts -nonewline $f [binary format q3 [list [expr {10e-9 * $u}] [expr {$amp * (1.0 + $u)}] $amp]]
    }
    close $f
}
## every legend name of the window, strip after strip
proc ov_names {key} {
    set out {}
    for {set i 0} {$i < [llength [ov_gs $key]]} {incr i} { lappend out {*}[ov_legend $key $i] }
    return $out
}
## how many of `names` are `base` with the legend cue of a kept trace after it
proc ov_cued {names base} {
    return [llength [lsearch -all -regexp $names "^[string map {( \\( ) \\)} $base]@$::ov_when\$"]]
}
## vec -> the runs its traces show, in the order of the strips
proc ov_runs_by {key probe} {
    set by [dict create]
    foreach G [ov_gs $key] { foreach t [dict get $G traces] { dict lappend by [dict get $t vec] [ov_run_of_tr $key $t $probe] } }
    return $by
}

group OV30 {
    ## the user's own scenario: OUT and IN plotted from run 1, Auto Plot off,
    ## run 2, a Direct Plot of VB
    set an_ac {{type op enabled 1} {type dc enabled 0} {type ac enabled 1 points 10 start 1 stop 1e6} {type tran enabled 0 stop 10n step 100p}}
    set outs {{name OUT expr v(out) save 1 plot 1} {name IN expr v(in) save 1 plot 1}}
    set key [ov_session ov30 tbov30 $outs {}]
    ov_oiv $::ov_raw 1.0
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    check "OV30 fixture: OUT and IN plotted from run 1 by ASE-L's plot button; Auto Plot off, so run 2 plots nothing" \
        [list [ov_oiv_rerun 2.0 7] [pcall ase::ui::auto_plot_idle $key] [ov_shows $key v(vb)] [pcall wviewer::held_traces $key]] \
        {1 {} {v(in):1 v(out):1} 0}
    ## a zoom on IN's strip, which the Direct Plot below must leave (issue 1733)
    catch {
        xschem new_schematic switch [ov_drw $key]
        xschem graph_axis_zoom 0 x 2e-9 5e-9
    }
    update
    set h0 [lindex [wviewer::history_depth $key] 0]
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    set s1 [ov_shows $key v(vb)]
    set gin -1
    set gi 0
    foreach G [ov_gs $key] { foreach t [dict get $G traces] { if {[dict get $t vec] eq {v(in)}} { set gin $gi } } ; incr gi }
    check "OV30 ...IN's strip, zoomed in X before the Direct Plot, keeps its window (issue 1733) with its trace kept on run 1" \
        [list [ov_x $key $gin] [ov_run_of_tr $key [lindex [dict get [lindex [ov_gs $key] $gin] traces] 0] v(vb)]] [list {2e-9 5e-9} 1]
    check "OV30 a Direct Plot of VB after run 2: OUT and IN stay on run 1, kept there, and VB is drawn from run 2 beside them (before the ruling OUT and IN followed the read to run 2); the keep is settled, so no record of it is left for the next load" \
        [list $s1 [pcall wviewer::held_traces $key] [ov_ndbs $key] [info exists ::wviewer::holdundo($key)]] {{v(vb):2 v(in):1 v(out):1} 2 2 0}
    set nm [ov_names $key]
    check "OV30 ...the legend names of OUT and IN end in the time of run 1's data, and VB's is its plain name" \
        [list [ov_cued $nm OUT] [ov_cued $nm IN] [lsearch -all -inline -exact $nm v(vb)] [llength $nm]] {1 1 v(vb) 3}
    check "OV30 ...the Direct Plot is one undo step" [expr {[lindex [wviewer::history_depth $key] 0] - $h0}] 1
    ov_key $key <Key-u>
    set nm [ov_names $key]
    check "OV30 a real u on the viewer takes the Direct Plot back as one step: VB goes, OUT and IN stay on run 1, kept, with the cue" \
        [list [ov_shows $key v(vb)] [pcall wviewer::held_traces $key] [ov_cued $nm OUT] [ov_cued $nm IN]] {{v(in):1 v(out):1} 2 1 1}
    ov_key $key <Key-U>
    check "OV30 ...and U puts VB back on run 2" [ov_shows $key v(vb)] $s1
    set ::ov_said {}
    ov_key $key <Alt-Shift-Key-P>
    check "OV30 Alt-Shift-P then draws run 2 beside OUT and IN, each in the first shade, and nothing beside VB, which shows run 2 already" \
        [list [ov_shows $key v(vb)] [lsearch -all -inline -glob $::ov_said {wviewer: overlaid*}]] \
        [list {v(vb):2 {v(in):1 v(in):2:1+40} {v(out):1 v(out):2:1+40}} \
              [list {wviewer: overlaid tbov30_ase.raw (tran): 2 traces added beside the earlier versions. Ctrl-R goes back to one version of each.}]]
    ov_key $key <Control-Key-r>
    check "OV30 Ctrl-R: one trace of each waveform, all on run 2, nothing kept, one database, and no legend name with a cue" \
        [list [ov_shows $key v(vb)] [ov_marks [ov_gs $key]] [pcall wviewer::held_traces $key] [ov_ndbs $key] [lsearch -all -inline -glob [ov_names $key] *@*]] \
        [list {v(vb):2 v(in):2 v(out):2} [list [list {v(vb) {} {} {} {}}] [list {v(in) {} {} {} {}}] [list {v(out) {} {} {} {}}]] 0 1 {}]
    ## the viewer shows the latest run already: Ctrl-R read it
    pcall ase::ui::dp_finish $key {v(out)}
    update
    check "OV30 a Direct Plot when the viewer shows the latest run already: nothing is kept, no legend name gets a cue, and the net is drawn from run 2" \
        [list [dict get [ov_runs_by $key v(vb)] v(out)] [pcall wviewer::held_traces $key] [ov_ndbs $key] [lsearch -all -inline -glob [ov_names $key] *@*]] \
        {{2 2} 0 1 {}}
    ## ...also when the window has forgotten its last read: Results > Select of
    ## the last run, which the viewer shows, drops that record (issue 1733)
    ov_select $key $::ov_raw tran lastrun
    pcall ase::ui::dp_finish $key {v(in)}
    update
    check "OV30 a select of the last run the viewer shows, then a Direct Plot: the data in view is the file as it stands, so nothing is kept and no name gets a cue" \
        [list [dict get [ov_runs_by $key v(vb)] v(in)] [pcall wviewer::held_traces $key] [ov_ndbs $key] [lsearch -all -inline -glob [ov_names $key] *@*]] \
        {{2 2} 0 1 {}}
    ## an empty viewer
    pcall wviewer::clear_all $key
    ov_oiv_rerun 3.0 14
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    ## no waveform is on screen to keep. The undo history still holds VB, IN
    ## and OUT (the step Alt-Shift-P took above, and since issue 2222 the step
    ## of the Clear All itself; Ctrl-R has brought their
    ## waveforms to run 2 since), and they would draw the data in view: run 2
    ## stays loaded for them (the user's ruling on Open 5), so two databases
    check "OV30 a Direct Plot into an empty viewer after another run: VB is drawn from run 3, no waveform on screen is kept, and run 2 stays loaded beside run 3 for the waveforms the undo history holds (it was dropped: one database)" \
        [list [ov_runs_by $key v(vb)] [pcall wviewer::held_traces $key] [ov_ndbs $key]] {{v(vb) 3} 0 2}
    set n 0
    while {$n < 4 && ![dict exists [ov_runs_by $key v(vb)] v(out)]} { ov_key $key <Key-u> ; incr n }
    set nm [ov_names $key]
    ## SINCE ISSUE 2222 THE CLEAR ALL ABOVE IS AN UNDO STEP ITSELF: the second u
    ## takes it back and shows the strips as they stood before it, the IN of the
    ## last Direct Plot among them (five waveforms). Until then the Clear All
    ## took no step and the second u went one step further back, to the four
    ## waveforms before that Direct Plot of IN; this row held that way.
    check "OV30 ...real u until OUT is back (one takes VB out, one takes the Clear All back, a step of its own since issue 2222): the strips as they stood before the Clear All, the OUT plotted by hand, VB, and IN and OUT with their Direct Plots, show run 2, which they would have shown just before this Direct Plot, kept, each legend name ending in run 2's time (they came back on run 3 with no cue)" \
        [list $n [ov_runs_by $key v(vb)] [pcall wviewer::held_traces $key] \
              [llength [lsearch -all -regexp $nm "@$::ov_when\$"]] [llength $nm]] {2 {v(in) {2 2} v(out) {2 2} v(vb) 2} 5 5 5}
    ov_key $key <Key-U>
    ov_key $key <Key-U>
    check "OV30 ...and two real U: the viewer holds VB alone again, on run 3" [ov_runs_by $key v(vb)] {v(vb) 3}
    ## a read that finds nothing: the file written again with an AC analysis
    ## alone, of which the session's transient finds nothing
    file stat $::ov_raw a0
    ov_oiv_ac $::ov_raw
    file mtime $::ov_raw [expr {$a0(mtime) + 7}]
    set h0 [lindex [wviewer::history_depth $key] 0]
    set nd0 [ov_ndbs $key]
    pcall ase::ui::dp_finish $key {v(out)}
    update
    check "OV30 a Direct Plot whose read finds nothing: VB is not kept and shows run 3 as before, no legend name has a cue, no database was added, and the net picked is drawn from the data in view, as before the ruling; the plot is one undo step all the same (every Direct Plot is, as ruled; until then this one took none)" \
        [list [lsort -stride 2 -index 0 [ov_runs_by $key v(vb)]] [pcall wviewer::held_traces $key] [expr {[ov_ndbs $key] - $nd0}] [lsearch -all -inline -glob [ov_names $key] *@*] \
              [expr {[lindex [wviewer::history_depth $key] 0] - $h0}]] {{v(out) 3 v(vb) 3} 0 0 {} 1}
    ov_key $key <Key-u>
    check "OV30 ...and a real u takes the picked net out and leaves VB on run 3, not kept" \
        [list [ov_runs_by $key v(vb)] [pcall wviewer::held_traces $key] [ov_names $key]] {{v(vb) 3} 0 v(vb)}
    ## another analysis: the session runs an AC analysis alone, and the file holds it.
    ## NO LAUNCH IS MADE HERE, so the row Results > Select noted above (the last
    ## run, as a transient) still stands, and the file was written again with AC
    ## alone by something that is not this session's run. A Direct Plot follows
    ## a noted row only where the file holds the row's analysis and not the one
    ## the session plots (the review of the driver's repairs, R4-2): here it
    ## reads the AC the session plots. Following the row, it read this file "as
    ## tran", found nothing, and the two rows below were red
    set st [ase::session_state $key]
    dict set st analyses $an_ac
    pcall ase::session_update $key $st
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    check "OV30 a Direct Plot of another analysis than the waveforms show (the session now runs AC alone): nothing is kept beside it, the waveforms follow the read as before the ruling (a transient kept beside it would put seconds and hertz on one axis), and one database is loaded: run 2, which was kept for the undo history, is a transient and goes at this load" \
        [list [ov_cur $key] [pcall wviewer::held_traces $key] [ov_ndbs $key] [lsearch -all -inline -glob [ov_names $key] *@*]] \
        {{tbov30_ase.raw ac} 0 1 {}}
    set n 0
    while {$n < 4 && ![dict exists [ov_runs_by $key v(vb)] v(in)]} { ov_key $key <Key-u> ; incr n }
    check "OV30 ...real u until IN is back (one takes this Direct Plot out, one the Direct Plot into the empty viewer, one takes the Clear All back, a step since issue 2222; until then the third went to the step the Direct Plot of IN took): the waveforms that stood before the Clear All come back on the AC result in view (v(vb) stands at 0.5 there), not kept, with no cue, as a step whose run is gone always did (left loaded, run 2 would have come back beside the AC result, seconds and hertz on one X window)" \
        [list $n [ov_runs_by $key v(vb)] [pcall wviewer::held_traces $key] [lsearch -all -inline -glob [ov_names $key] *@*] [ov_ndbs $key]] \
        {3 {v(in) {0.5 0.5} v(out) {0.5 0.5} v(vb) 0.5} 0 {} 1}
    check "OV30 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## no run yet and nothing loaded: the trace is queued, and resolves after the run
    set key [ov_session ov30q tbov30q {} {}]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::clear_all $key
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    set vq [lmap G [ov_gs $key] { lmap t [dict get $G traces] {dict get $t vec} }]
    check "OV30 a Direct Plot with no run yet and nothing loaded: the trace is recorded in the model, nothing is kept and nothing loaded" \
        [list [lsearch -all -inline -exact [join $vq] v(vb)] [pcall wviewer::held_traces $key] [ov_ndbs $key]] {v(vb) 0 0}
    ov_oiv $::ov_raw 1.0
    pcall ase::ui::plot_outputs $key
    update
    check "OV30 ...the run comes, and the plot button brings the queued trace to it with no cue" \
        [list [ov_runs_by $key v(vb)] [pcall wviewer::held_traces $key] [lsearch -all -inline -glob [ov_names $key] *@*]] {{v(vb) 1} 0 {}}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## no run yet: a session with no results file; a trace of a file read
    ## through the viewer's Location bar
    set key [ov_session ov30n tbov30n {} {}]
    set f [file join $::scratch ov30n.raw]
    ov_oiv $f 1.0
    check "OV30 fixture: a session with no results yet; a file read through the viewer's Location bar, and v(out) plotted from it" \
        [list [pcall ase::last_rawfile $key] [pcall wviewer::open $key] [ov_ready $key] [pcall wviewer::rawbar_load $key $f] [pcall wviewer::add_trace $key 0 v(out)]] {{} 1 1 1 {}}
    update
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    check "OV30 a Direct Plot with no run yet says so and keeps nothing: v(out) shows the file it was plotted from, with its plain name" \
        [list [expr {[lsearch -glob $::ov_said {ase: no simulation results yet*}] >= 0}] [dict get [ov_runs_by $key v(vb)] v(out)] \
              [pcall wviewer::held_traces $key] [lsearch -all -inline -glob [ov_names $key] *@*]] {1 1 0 {}}
    check "OV30 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## the difference of two nets picked on the schematic reads the result
    ## through the same load, and lands where a Direct Plot lands
    set key [ov_session ov30d tbov30d $outs {}]
    ov_oiv $::ov_raw 1.0
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    ov_oiv_rerun 2.0 7
    pcall ase::ui::auto_plot_idle $key
    update
    set h0 [lindex [wviewer::history_depth $key] 0]
    set r [pcall ase::ui::pd_finish $key tran {*}[pd_picks tran v(vb) v(out)]]
    update
    set by [ov_runs_by $key v(vb)]
    set dv [lsearch -all -inline -not -regexp [dict keys $by] {^v\((out|in)\)$}]
    check "OV30 the difference of two nets after run 2 (ase::ui::pd_finish): OUT and IN stay on run 1, kept, the difference is drawn from run 2, the plot is one undo step, the keep is settled, and the difference is recorded as the one that loaded" \
        [list $r [dict get $by v(out)] [dict get $by v(in)] [llength $dv] [dict get $by [lindex $dv 0]] [pcall wviewer::held_traces $key] \
              [expr {[lindex [wviewer::history_depth $key] 0] - $h0}] [info exists ::wviewer::holdundo($key)] [pcall wviewer::data_from $key]] {1 1 1 1 2 2 1 0 hand}
    ov_key $key <Key-u>
    set by [ov_runs_by $key v(vb)]
    check "OV30 ...u takes the difference back, and OUT and IN stay on run 1, kept" \
        [list [lsort [dict keys $by]] [dict get $by v(out)] [dict get $by v(in)] [pcall wviewer::held_traces $key]] {{v(in) v(out)} 1 1 2}
    check "OV30 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

# =============================================================================
# OV32 -- THE REVIEW OF THE FIFTH CHOICE: the zoom a fresh strip joins and the
# Y of a kept strip, at that plot and at every later load; a re-run whose file
# has the same time and size; `u` past the keep and a load after it; a session
# that names no analysis; Alt-Shift-P where a strip gets no version
# =============================================================================
## the index of the strip holding a trace of `vec`, -1 for none
proc ov_gi_of {key vec} {
    set gi 0
    foreach G [ov_gs $key] {
        foreach t [dict get $G traces] { if {[dict get $t vec] eq $vec} { return $gi } }
        incr gi
    }
    return -1
}
## `{x1 x2} {y1 y2}` of the strip holding `vec`
proc ov_xy_of {key vec} {
    set gi [ov_gi_of $key $vec]
    if {$gi < 0} { return NOSTRIP }
    return [list [ov_x $key $gi] [ov_y $key $gi]]
}
## a finished run of the session, as the run's own callback says it (exit 0);
## the annotation it schedules is not this suite's
proc ov_finished {key} {
    set ::execute(exitcode,last) 0
    set ::execute(data,last) {}
    catch {ase::session_setattr $key stopped 0}
    pcall ase::ui::run_finished $key
    catch {after cancel [list ase::ui::annot_refresh_idle $key]}
    update
}
group OV32 {
    set outs {{name OUT expr v(out) save 1 plot 1} {name IN expr v(in) save 1 plot 1}}
    ## (a) the zoom: X zoomed on every strip (the X link), Y left as fitted
    set key [ov_session ov32a tbov32a $outs {}]
    ov_oiv $::ov_raw 1.0
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    catch {
        xschem new_schematic switch [ov_drw $key]
        xschem graph_axis_zoom 0 x 6e-9 8e-9
    }
    update
    set out0 [ov_xy_of $key v(out)]
    set in0 [ov_xy_of $key v(in)]
    check "OV32 fixture: OUT and IN from run 1, the X of both strips zoomed to 6n..8n by one zoom (the X link), their Y as fitted, and Y not the same window on the two" \
        [list [lindex $out0 0] [lindex $in0 0] [expr {[lindex $out0 1] ne [lindex $in0 1]}] [ov_oiv_rerun 2.0 7]] {{6e-9 8e-9} {6e-9 8e-9} 1 1}
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    check "OV32 a Direct Plot of VB after run 2 into the zoomed window: VB's strip comes up at the window the kept strips show (the user's report of 2026-11-16, which held before the ruling); OUT and IN kept on run 1" \
        [list [lindex [ov_xy_of $key v(vb)] 0] [ov_shows $key v(vb)] [pcall wviewer::held_traces $key]] \
        {{6e-9 8e-9} {v(vb):2 v(in):1 v(out):1} 2}
    check "OV32 ...and the kept strips draw what they drew: X and Y exactly as before the Direct Plot (their Y, which nobody moved, is not fitted again over the zoomed X)" \
        [list [ov_xy_of $key v(out)] [ov_xy_of $key v(in)]] [list $out0 $in0]
    ov_key $key <Key-u>
    check "OV32 ...a real u takes VB out and the kept strips' X and Y stay as they were" \
        [list [ov_gi_of $key v(vb)] [ov_xy_of $key v(out)] [ov_xy_of $key v(in)]] [list -1 $out0 $in0]
    ## every later load of new data leaves the kept strips as they are, whichever
    ## door makes it (the user's ruling on issue 1780, Open 7): a strip whose
    ## every trace is kept draws what it drew. First the load a finished run's
    ## plot under Append makes (wviewer::attach_raw), after another run
    ov_oiv_rerun 3.0 7
    pcall wviewer::attach_raw $key $::ov_raw tran
    update
    check "OV32 ...and a later load by another door after run 3 (as a finished run's plot under Append loads) leaves OUT and IN on run 1 with X and Y exactly as they were (their Y was fitted again over the zoomed X)" \
        [list [dict get [ov_runs_by $key v(vb)] v(out)] [dict get [ov_runs_by $key v(vb)] v(in)] [ov_xy_of $key v(out)] [ov_xy_of $key v(in)]] \
        [list 1 1 {{6e-9 8e-9} {1 2}} {{6e-9 8e-9} {0.5 1}}]
    ## ...then a Direct Plot that finds nothing to keep, because every waveform
    ## on screen is kept already (VB went with the `u`): it reads run 4, and
    ## the strips kept earlier stay as they are
    ov_oiv_rerun 4.0 7
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    check "OV32 ...and a Direct Plot of VB after run 4, when every waveform on screen is kept already: VB is drawn from run 4 at the window the kept strips show, and OUT and IN stay on run 1 with X and Y exactly as they were" \
        [list [lindex [ov_xy_of $key v(vb)] 0] [ov_shows $key v(vb)] [ov_xy_of $key v(out)] [ov_xy_of $key v(in)]] \
        [list {6e-9 8e-9} {v(vb):4 v(in):1 v(out):1} {{6e-9 8e-9} {1 2}} {{6e-9 8e-9} {0.5 1}}]
    check "OV32 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (b) a re-run whose file has the time and the size of the run before it
    set key [ov_session ov32b tbov32b $outs {}]
    ov_oiv $::ov_raw 1.0
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    set st1 [wviewer::file_stamp $::ov_raw]
    after 5
    ov_oiv_rerun 2.0 0
    check "OV32 fixture: run 2 written with run 1's time and size (one file state), other data" \
        [list [expr {[wviewer::file_stamp $::ov_raw] eq $st1}] [llength $st1]] {1 2}
    ## no run of the session is known to have finished: the file state alone
    ## says the data in view is the result (issue 1780's Known list)
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    check "OV32 control: with no finished run on record, the file state alone decides, and calls the data in view the result: nothing is kept" \
        [list [pcall ase::ui::run_after_read $key] [pcall wviewer::held_traces $key]] {0 0}
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    after 5
    ov_oiv_rerun 3.0 0
    ov_finished $key
    check "OV32 fixture: run 3 written with the time and size of the run in view, and the session's run finished after the viewer read" \
        [list [expr {[wviewer::file_stamp $::ov_raw] eq $st1}] [pcall ase::ui::run_after_read $key] [ov_shows $key v(vb)]] \
        {1 1 {v(in):2 v(out):2}}
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    set nm [ov_names $key]
    check "OV32 a Direct Plot after that run: OUT and IN stay on run 2, kept, with the cue, and VB is drawn from run 3 (the waveforms followed it: the time and size said the data in view was the result)" \
        [list [ov_shows $key v(vb)] [pcall wviewer::held_traces $key] [ov_cued $nm OUT] [ov_cued $nm IN] [pcall ase::ui::run_after_read $key]] \
        {{v(vb):3 v(in):2 v(out):2} 2 1 1 0}
    set ::ov_said {}
    ov_key $key <Alt-Shift-Key-P>
    check "OV32 ...Alt-Shift-P then draws run 3 beside OUT and IN, as after a run of another second" \
        [list [ov_shows $key v(vb)] [lsearch -all -inline -glob $::ov_said {wviewer: overlaid*}]] \
        [list {v(vb):3 {v(in):2 v(in):3:1+40} {v(out):2 v(out):3:1+40}} \
              [list {wviewer: overlaid tbov32b_ase.raw (tran): 2 traces added beside the earlier versions. Ctrl-R goes back to one version of each.}]]
    ov_key $key <Control-Key-r>
    after 5
    ov_oiv_rerun 4.0 0
    ov_finished $key
    set r [pcall ase::ui::pd_finish $key tran {*}[pd_picks tran v(vb) v(out)]]
    update
    set by [ov_runs_by $key v(vb)]
    set dv [lsearch -all -inline -not -regexp [dict keys $by] {^v\((out|in|vb)\)$}]
    check "OV32 the difference of two nets after another such run: OUT, IN and VB stay on run 3, kept, and the difference is read from run 4 (it was drawn from the data in view)" \
        [list $r [dict get $by v(out)] [dict get $by v(in)] [dict get $by v(vb)] [llength $dv] [dict get $by [lindex $dv 0]] [pcall wviewer::held_traces $key]] \
        {1 3 3 3 1 4 3}
    check "OV32 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (c) `u` past the keep, and a load after it
    set key [ov_session ov32c tbov32c $outs {}]
    ov_oiv $::ov_raw 1.0
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    pcall wviewer::add_graph $key
    update
    ov_oiv_rerun 2.0 7
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    check "OV32 fixture: OUT and IN from run 1, an undo step taken by a new empty strip, run 2, then a Direct Plot of VB (into that strip) that kept them" \
        [list [dict get [ov_runs_by $key v(vb)] v(out)] [dict get [ov_runs_by $key v(vb)] v(in)] [dict get [ov_runs_by $key v(vb)] v(vb)] \
              [pcall wviewer::held_traces $key] [expr {[lindex [wviewer::history_depth $key] 0] >= 2}]] {1 1 2 2 1}
    ov_key $key <Key-u>
    ov_key $key <Key-u>
    set nm [ov_names $key]
    check "OV32 two real u, past the keep, to the step before the new strip: OUT and IN still show run 1, kept, with the cue (they came back as traces that follow the result, and drew run 2)" \
        [list [ov_shows $key v(vb)] [pcall wviewer::held_traces $key] [ov_cued $nm OUT] [ov_cued $nm IN]] {{v(in):1 v(out):1} 2 1 1}
    ## a load that keeps nothing of its own (a finished run's plot under Append
    ## loads so): the kept copy is named by the traces, so it stays
    pcall wviewer::attach_raw $key $::ov_raw tran
    update
    ov_key $key <Key-U>
    ov_key $key <Key-U>
    check "OV32 ...a load, then two real U: VB is back on run 2, and OUT and IN still on run 1 (the kept copy had been dropped by the load, for good)" \
        [list [ov_shows $key v(vb)] [pcall wviewer::held_traces $key] [ov_ndbs $key]] {{v(in):1 v(out):1 v(vb):2} 2 2}
    check "OV32 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (d) a session that enables no analysis the viewer plots: the engine reads
    ## the file's first analysis, AC here, while a transient is in view
    set key [ov_session ov32d tbov32d $outs {}]
    ov_oiv $::ov_raw 1.0
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    file stat $::ov_raw a0
    ov_oiv_ac $::ov_raw
    file mtime $::ov_raw [expr {$a0(mtime) + 7}]
    set st [ase::session_state $key]
    dict set st analyses {{type op enabled 0} {type dc enabled 0} {type ac enabled 0 points 10 start 1 stop 1e6} {type tran enabled 0 stop 10n step 100p}}
    pcall ase::session_update $key $st
    check "OV32 fixture: the session names no analysis to plot, the results file holds AC alone, a transient in view" \
        [list [pcall ase::plot_sim_type [ase::session_state $key]] [pcall calc::raw_analyses $::ov_raw] [ov_cur $key]] \
        [list {} ac {tbov32d_ase.raw tran}]
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    check "OV32 a Direct Plot then reads AC, and nothing is kept beside it: the waveforms follow the read, no legend name has a cue (OUT and IN were kept on the transient beside a net drawn from AC)" \
        [list [ov_cur $key] [pcall wviewer::held_traces $key] [ov_ndbs $key] [lsearch -all -inline -glob [ov_names $key] *@*]] \
        {{tbov32d_ase.raw ac} 0 1 {}}
    check "OV32 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (e) Alt-Shift-P where one strip gets no version: the result in view lacks
    ## its net, so its one trace is kept and no other joins it. The strip draws
    ## what it drew, and keeps X and Y (the user's ruling on issue 1780, Open 7)
    set key [ov_session ov32e tbov32e {{name OUT expr v(out) save 1 plot 1}} {}]
    ov_oiv $::ov_raw 1.0
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(in)}
    update
    pcall ase::ui::set_plot_after_sim $key 0
    catch {
        xschem new_schematic switch [ov_drw $key]
        xschem graph_axis_zoom 0 x 6e-9 8e-9
    }
    update
    check "OV32 fixture: OUT (ASE-L's row) and IN (by hand) from run 1, both strips at 6n..8n by one zoom in X, each in the Y window of its whole sweep (OUT 1 to 2, IN 0.5 to 1, where IN runs from 0.7 down to 0.6 over 6n..8n)" \
        [list [ov_shows $key v(vb)] [ov_xy_of $key v(out)] [ov_xy_of $key v(in)]] \
        [list {v(in):1 v(out):1} {{6e-9 8e-9} {1 2}} {{6e-9 8e-9} {0.5 1}}]
    ## run 2 no longer saves IN
    file stat $::ov_raw a0
    ov_oiv_noin $::ov_raw 2.0
    file mtime $::ov_raw [expr {$a0(mtime) + 7}]
    set ::ov_said {}
    ov_key $key <Alt-Shift-Key-P>
    set nm [ov_names $key]
    check "OV32 Alt-Shift-P on run 2, which lacks IN: OUT gets its version from run 2; IN gets none, the Command window says it is left as it is, it stays on run 1 with the cue, and its strip shows what it showed, X and Y exactly (its Y was fitted again over the zoomed X)" \
        [list [ov_shows $key v(vb)] [lsearch -all -inline -glob $::ov_said {wviewer: overlaid*}] [ov_cued $nm v(in)] [ov_xy_of $key v(in)]] \
        [list {v(in):1 {v(out):1 v(out):2:1+40}} \
              [list {wviewer: overlaid tbov32e_ase.raw (tran): 1 trace added beside the earlier version (1 trace with no data in this result left as it is). Ctrl-R goes back to one version of each.}] \
              1 {{6e-9 8e-9} {0.5 1}}]
    check "OV32 ...OUT's strip, which got a version, keeps the X window and is fitted over both versions there (run 1 from 1.6, run 2 up to 3.6)" \
        [ov_xy_of $key v(out)] {{6e-9 8e-9} {1.6 3.6}}
    check "OV32 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (f) Alt-Shift-P into a window the result in view does not reach (the
    ## review of the rulings of 2026-11-27): the versions it adds draw nothing
    ## there, and the Command window names them with the key that fits, as it
    ## names a picked net ("Leave it, but say so")
    proc ov32_unseen {} { return [lsearch -all -inline -glob $::ov_said {*no data in the window shown*}] }
    ## a real `f` with the pointer over the middle of strip `gi`
    proc ov32_fkey {key gi} {
        set drw [ov_drw $key]
        catch {raise [winfo toplevel $drw]}
        focus -force $drw
        update
        set had [expr {[test_keyboard_where $drw] eq $drw}]
        set n [llength [ov_gs $key]]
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
    set key [ov_session ov32f tbov32f $outs {}]
    ov_oiv $::ov_raw 1.0
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    catch {
        xschem new_schematic switch [ov_drw $key]
        xschem graph_axis_zoom 0 x 6e-9 8e-9
    }
    update
    ## control: a run of the same 10 ns has data in the window
    ov_oiv_rerun 2.0 7
    set ::ov_said {}
    ov_key $key <Alt-Shift-Key-P>
    check "OV32 control: OUT and IN zoomed to 6n..8n, a run of the same 10 ns, Alt-Shift-P: each gets its version in that window, where run 2 has data, and the Command window gets the sentence of the overlay and no line about the window" \
        [list [ov_shows $key v(vb)] [ov_x $key 0] [ov_x $key 1] [llength [lsearch -all -glob $::ov_said {wviewer: overlaid*}]] [ov32_unseen]] \
        [list {{v(in):1 v(in):2:1+40} {v(out):1 v(out):2:1+40}} {6e-9 8e-9} {6e-9 8e-9} 1 {}]
    ## a run that ends at 4 ns
    ov_oiv_rerun 3.0 7 4e-9
    set ::ov_said {}
    ov_key $key <Alt-Shift-Key-P>
    check "OV32 a run that ends at 4 ns, Alt-Shift-P again: each waveform gets a third version, from run 3, in the window its strip shows, 6n..8n, which run 3 does not reach" \
        [list [ov_shows $key v(vb)] [ov_x $key 0] [ov_x $key 1]] \
        [list {{v(in):1 v(in):2:1+40 v(in):3:2-35} {v(out):1 v(out):2:1+40 v(out):3:2-35}} {6e-9 8e-9} {6e-9 8e-9}]
    check "OV32 ...and after the sentence of the overlay the Command window names the two versions added, once, with the key that fits (it said that 2 traces were added, and nothing of the window)" \
        [lsearch -all -inline -regexp $::ov_said {^wviewer: overlaid|no data in the window}] \
        [list {wviewer: overlaid tbov32f_ase.raw (tran): 2 traces added beside the earlier versions. Ctrl-R goes back to one version of each.} \
              {IN, OUT have no data in the window shown, press f in the viewer to fit.}]
    set had [ov32_fkey $key 0]
    set x0 [ov_x $key 0]
    set x1 [ov_x $key 1]
    check "OV32 ...a real f with the pointer over a strip then fits: both strips (the X link) hold the whole of run 3's sweep, 0 to 4 ns" \
        [list $had [expr {[lindex $x0 0] <= 0 && [lindex $x0 1] >= 4e-9}] [expr {[lindex $x1 0] <= 0 && [lindex $x1 1] >= 4e-9}]] {1 1 1}
    check "OV32 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (g) the key names the versions IT added, and no waveform that was in
    ## that window before it: here the row of a finished run, which that run's
    ## own plot drew there and named
    set key [ov_session ov32g tbov32g {{name OUT expr v(out) save 1 plot 1}} {}]
    ov_oiv $::ov_raw 1.0
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    catch {
        xschem new_schematic switch [ov_drw $key]
        xschem graph_axis_zoom 0 x 6e-9 8e-9
    }
    update
    ## run 2 ends at 4 ns and finishes under Replace: VB, plotted by hand, stays
    ## on run 1 in its window, and the row is drawn from run 2 in that window
    ov_oiv_rerun 2.0 7 4e-9
    set ::ov_said {}
    ov_finished $key
    check "OV32 fixture: the row OUT and VB by hand at 6n..8n, a run that ends at 4 ns finishes under Replace: VB stays on run 1, the row shows run 2 in that window, which run 2 does not reach, and the run's plot names the row" \
        [list [ov_shows $key v(vb)] [ov_x $key 0] [ov_x $key 1] [ov32_unseen]] \
        [list {v(vb):1 v(out):2} {6e-9 8e-9} {6e-9 8e-9} [list {OUT has no data in the window shown, press f in the viewer to fit.}]]
    set ::ov_said {}
    ov_key $key <Alt-Shift-Key-P>
    check "OV32 Alt-Shift-P then: VB gets its version from run 2, and the line names that version alone; the row, which the key did not touch, is not named again" \
        [list [ov_shows $key v(vb)] [ov32_unseen]] \
        [list {{v(vb):1 v(vb):2:1+40} v(out):2} [list {v(vb) has no data in the window shown, press f in the viewer to fit.}]]
    ## the proc that says it, asked with no view to tell the versions by (a
    ## key whose read of the strips failed): it names nothing, where every
    ## waveform in that window would otherwise be named as added
    set ::ov_said {}
    check "OV32 ...and asked with nothing to tell the added versions by, the line is not said at all" \
        [list [pcall wviewer::unseen_after $key {}] [ov32_unseen]] {0 {}}
    check "OV32 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

# =============================================================================
# OV33 -- THE REPAIRS MADE WHEN THE FIFTH CHOICE WAS BROUGHT INTO THIS TREE: `u`
# past a second keep; a results directory with a space in its name; a load
# made by hand, which is not timed; the records a closed window and a closed
# session leave; two differences that take one vector name
# =============================================================================
## OUT and IN of a new session plotted from run 1, Auto Plot off
proc ov33_open {sub cell} {
    set outs {{name OUT expr v(out) save 1 plot 1} {name IN expr v(in) save 1 plot 1}}
    set key [ov_session $sub $cell $outs {}]
    ov_oiv $::ov_raw 1.0
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    return $key
}
## the value at the last point of trace `tr`'s vector in the database it names
proc ov33_last {key tr} {
    if {[catch {xschem new_schematic switch [ov_drw $key]} e]} { return ERR:$e }
    set cur [dict get [wviewer::rawinfo_parse [xschem raw info]] cur]
    if {[dict exists $tr rawfile]} {
        if {[catch {xschem raw switch [dict get $tr rawfile] [dict get $tr sim_type]} r] || $r ne {1}} {
            catch {xschem raw switch {*}$cur}
            return NODB
        }
    }
    set v NOVEC
    catch {set v [format %.4g [xschem raw value [dict get $tr vec] 40]]}
    catch {xschem raw switch {*}$cur}
    return $v
}
## the expression traces of the window: `{postfix kept last-point}` each
proc ov33_exprs {key} {
    set o {}
    foreach G [ov_gs $key] {
        foreach t [dict get $G traces] {
            set e [wviewer::dget $t expr {}]
            if {[llength $e] > 1} { lappend o [list $e [dict exists $t rawfile] [ov33_last $key $t]] }
        }
    }
    return $o
}
group OV33 {
    ## (a) run, Direct Plot, Ctrl-R, run, Direct Plot, u, u
    set key [ov33_open ov33a tbov33a]
    pcall wviewer::add_graph $key
    update
    ov_oiv_rerun 2.0 7
    ov_finished $key
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    ov_key $key <Control-Key-r>
    ov_oiv_rerun 3.0 7
    ov_finished $key
    pcall ase::ui::dp_finish $key {v(in)}
    update
    check "OV33 fixture: OUT and IN from run 1 and an undo step; run 2, a Direct Plot of VB that kept them; a real Ctrl-R (everything on run 2, the kept copy of run 1 dropped); run 3, a Direct Plot of IN that kept OUT, IN and VB on run 2" \
        [list [ov_runs_by $key v(vb)] [pcall wviewer::held_traces $key] [ov_ndbs $key]] \
        {{v(in) {3 2} v(out) 2 v(vb) 2} 3 2}
    ov_key $key <Key-u>
    ov_key $key <Key-u>
    set nm [ov_names $key]
    check "OV33 two real u, past the second keep, to the step the first Direct Plot took: OUT and IN come back on run 2, kept, with the cue, as they were just before the second Direct Plot (that step named the copy Ctrl-R dropped, the second keep passed it over, and they came back on run 3 with no cue)" \
        [list [ov_runs_by $key v(vb)] [pcall wviewer::held_traces $key] [ov_cued $nm OUT] [ov_cued $nm IN]] \
        {{v(in) 2 v(out) 2} 2 1 1}
    check "OV33 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## ...and with no Ctrl-R between the two Direct Plots: the copy of run 1 is
    ## still loaded at the second keep, so the step stays on it
    set key [ov33_open ov33a2 tbov33a2]
    pcall wviewer::add_graph $key
    update
    ov_oiv_rerun 2.0 7
    ov_finished $key
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    ov_oiv_rerun 3.0 7
    ov_finished $key
    pcall ase::ui::dp_finish $key {v(in)}
    update
    ov_key $key <Key-u>
    ov_key $key <Key-u>
    set nm [ov_names $key]
    check "OV33 the same with no Ctrl-R between the two Direct Plots: after two real u OUT and IN are on run 1, kept, with the cue (the copy of run 1 was still loaded at the second keep, so the step of the first Direct Plot stays pinned to it and is not pinned again to run 2)" \
        [list [ov_runs_by $key v(vb)] [pcall wviewer::held_traces $key] [ov_cued $nm OUT] [ov_cued $nm IN]] \
        {{v(in) 1 v(out) 1} 2 1 1}
    check "OV33 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (b) OV32 (a)'s act in a results directory with a space in its name
    set key [ov33_open {ov33 sp} tbov33s]
    catch {
        xschem new_schematic switch [ov_drw $key]
        xschem graph_axis_zoom 0 x 6e-9 8e-9
    }
    update
    ov_oiv_rerun 2.0 7
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    check "OV33 a results file in a directory with a space in its name (a path the node grammar cannot carry): a Direct Plot of VB after run 2 into the window zoomed to 6n..8n comes up at that window too, OUT and IN kept on run 1 (VB came up at the full sweep)" \
        [list [pcall wviewer::db_path_safe $::ov_raw] [lindex [ov_xy_of $key v(vb)] 0] [ov_shows $key v(vb)] [pcall wviewer::held_traces $key]] \
        {0 {6e-9 8e-9} {v(vb):2 v(in):1 v(out):1} 2}
    check "OV33 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (c) a load made by hand is not timed: after one the file state alone
    ## says whether the result is new (issue 1780, choice 19)
    set key [ov33_open ov33d tbov33d]
    set st1 [wviewer::file_stamp $::ov_raw]
    set t0 [expr {[pcall wviewer::read_ms $key] ne {}}]
    set r [pcall wviewer::rawbar_load $key $::ov_raw]
    update
    set t1 [expr {[pcall wviewer::read_ms $key] ne {}}]
    after 5
    ov_oiv_rerun 2.0 0
    ov_finished $key
    set nr [pcall ase::ui::run_after_read $key]
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    check "OV33 a load by the viewer's Location bar is not timed: the read of the plot button was, the load by hand drops that, so a run that finished since with the time and size of the data in view is not told from it and a Direct Plot keeps nothing (choice 19)" \
        [list $t0 $t1 [expr {[wviewer::file_stamp $::ov_raw] eq $st1}] $nr [pcall wviewer::held_traces $key]] {1 0 1 0 0}
    ## (d) what a closed window and a closed session leave: another run, and a
    ## keep made by the key (its record of the names it pinned to stays set)
    ov_oiv_rerun 3.0 7
    ov_finished $key
    ov_key $key <Alt-Shift-Key-P>
    set had [list [expr {[pcall wviewer::read_ms $key] ne {}}] [info exists ::wviewer::holdmap($key)] [info exists ::ase::ui::rundone($key)]]
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    pcall ase::ui::close $key
    check "OV33 the records of the fifth choice go with the window and the session: the time of the window's last read, the names its last keep pinned to, and the time the session's last run finished (all three stayed)" \
        [list $had [pcall wviewer::read_ms $key] [info exists ::wviewer::holdmap($key)] [info exists ::ase::ui::rundone($key)]] \
        {{1 1 1} {} 0 0}
    ov_finished $key
    check "OV33 ...and a run that ends after its session was closed records no finish (the callback of the run still comes, and put the time back)" \
        [list [pcall ase::session_exists $key] [info exists ::ase::ui::rundone($key)]] {0 0}
    check "OV33 no background error" $::ov_bg {}

    ## (e) two differences that take one vector name: D1 = VB-IN (0.5 x the run's
    ## amplitude at the last point), deleted; D2 = VB-OUT (-1 x) takes the name
    set key [ov33_open ov33e tbov33e]
    set r1 [pcall ase::ui::pd_finish $key tran {*}[pd_picks tran v(vb) v(in)]]
    update
    ov_oiv_rerun 2.0 7
    ov_finished $key
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    set e1 [ov33_exprs $key]
    set gd -1 ; set gi 0
    foreach G [ov_gs $key] { foreach t [dict get $G traces] { if {[llength [wviewer::dget $t expr {}]] > 1} { set gd $gi } } ; incr gi }
    pcall wviewer::delete_items {} [list [list $gd 0]] {} $key
    update
    ov_key $key <Control-Key-r>
    set r2 [pcall ase::ui::pd_finish $key tran {*}[pd_picks tran v(vb) v(out)]]
    update
    set e2 [ov33_exprs $key]
    ov_oiv_rerun 3.0 7
    ov_finished $key
    pcall ase::ui::dp_finish $key {v(in)}
    update
    check "OV33 fixture: a difference of VB and IN on run 1, kept there by the Direct Plot after run 2; it is deleted, a real Ctrl-R, a difference of VB and OUT takes the vector's name on run 2, and the Direct Plot after run 3 keeps that one on run 2" \
        [list $r1 $r2 $e1 $e2 [ov33_exprs $key]] \
        {1 1 {{{v(vb) v(in) -} 1 0.5}} {{{v(vb) v(out) -} 0 -2}} {{{v(vb) v(out) -} 1 -2}}}
    ov_key $key <Key-u>
    ov_key $key <Key-u>
    set two [ov33_exprs $key]
    ov_key $key <Key-u>
    check "OV33 three real u bring the first difference back (the Direct Plot of IN, the second difference, which is a step of its own as ruled, and the delete; after two the viewer holds no difference): it is evaluated on the data in view (run 3: 1.5 at the last point) and is not kept (it was pinned by its vector's name to the copy of run 2, where that vector holds the other difference, and drew -2 under its own name and run 2's time)" \
        [list $two [ov33_exprs $key] [llength [lsearch -all -glob [ov_names $key] {*v(in)@*}]]] \
        {{} {{{v(vb) v(in) -} 0 1.5}} 0}
    check "OV33 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

# =============================================================================
# OV34 -- THE USER'S RULING ON OPEN 5, "Same rule everywhere": "`u` brings a
# waveform back on the run it showed, whichever gesture left it there. This
# also closes the corner of Direct Plot named above." After Alt-Shift-P; after
# Results > Select, of a saved result and of a file by its path; after a
# Direct Plot, Alt-Shift-P or a difference that finds every waveform on screen
# kept already; what Ctrl-R and ASE-L's plot button let go of; a history frozen
# with a tab that is not shown; a window closed before a release was settled
# =============================================================================
## how many of `names` are `base` with the time of a kept run after it, with
## its seconds or without: `u` can bring a second kept run onto the screen, and
## two of one minute then both show their seconds (band OV35 owns that rule)
proc ov34_cued {names base} {
    return [llength [lsearch -all -regexp $names "^[string map {( \\( ) \\)} $base]@$::ov_when\(:\[0-9\]\[0-9\])?\$"]]
}
## what OUT and IN show: the run of each waveform, how many traces are kept,
## and how many legend names of OUT and of IN end in a run's time
proc ov34_seen {key} {
    set nm [ov_names $key]
    list [ov_runs_by $key v(vb)] [pcall wviewer::held_traces $key] [ov34_cued $nm OUT] [ov34_cued $nm IN]
}
## real `u` on the viewer until `want` traces of `vec` are on screen; answers
## how many presses it took. It gives up after a few, so a row that expects
## fewer reads a count it did not ask for, not a hang
proc ov34_u_until {key vec {want 1}} {
    set n 0
    while {$n < 4 && [llength [wviewer::dget [ov_runs_by $key v(vb)] $vec {}]] < $want} { ov_key $key <Key-u> ; incr n }
    return $n
}
## the first trace of `vec`, in the order of the strips, deleted as the Delete
## dialog deletes it
proc ov34_delete {key vec} {
    set r [pcall wviewer::delete_items {} [list [list [ov_gi_of $key $vec] 0]] {} $key]
    update
    return $r
}
## OUT and IN from run 1; run 2 and a Direct Plot of VB, which keeps them and
## draws VB from run 2; VB deleted; run 3. Every waveform on screen is then
## kept, and the step the delete took holds VB as a trace of the data in view
proc ov34_all_kept {sub cell} {
    set key [ov33_open $sub $cell]
    ov_oiv_rerun 2.0 7
    ov_finished $key
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    ov34_delete $key v(vb)
    ov_oiv_rerun 3.0 7
    ov_finished $key
    return $key
}
## --- for the rows of the review of the rulings (sub-bands (k) and up) ---------
## per trace, in the order of the strips: `{vec run kept last}`: the run of the
## database it names, whether it is kept, and its own value at the last point
## there (NOVEC: the database holds no such vector, so nothing is drawn)
proc ov34_draws {key} {
    set o {}
    foreach G [ov_gs $key] {
        foreach t [dict get $G traces] {
            lappend o [list [dict get $t vec] [ov_run_of_tr $key $t v(vb)] [dict exists $t rawfile] [ov33_last $key $t]]
        }
    }
    return $o
}
## the run of every database loaded in the viewer's context (v(vb)'s first
## point in each), in order
proc ov34_dbruns {key} {
    if {[catch {xschem new_schematic switch [ov_drw $key]} e]} { return ERR:$e }
    set info [wviewer::rawinfo_parse [xschem raw info]]
    set cur [dict get $info cur]
    set o {}
    foreach d [dict get $info dbs] {
        set v ERR
        catch {
            xschem raw switch [dict get $d path] [dict get $d type]
            set v [format %g [xschem raw value v(vb) 0]]
        }
        lappend o $v
    }
    catch {xschem raw switch {*}$cur}
    return [lsort -dictionary $o]
}
## the legend names, the run of each waveform, how many traces are kept, how
## many databases are loaded
proc ov34_state {key} {
    list [ov_noday [ov_names $key]] [ov_runs_by $key v(vb)] [pcall wviewer::held_traces $key] [ov_ndbs $key]
}
## the Signal Browser's refresh, spied on as row OV26 spies on it: each call
## notes `{reload {the engine's databases at that moment}}` in ::ov_br
proc ov34_spy_on {} {
    set ::ov_br {}
    rename ::wviewer::browser_refresh ::wviewer::ov_br_orig
    proc ::wviewer::browser_refresh {token {reload 0}} {
        set names {}
        catch { foreach d [dict get [wviewer::rawinfo_parse [xschem raw info]] dbs] { lappend names [file tail [dict get $d path]] } }
        lappend ::ov_br [list $reload $names]
        return [::wviewer::ov_br_orig $token $reload]
    }
}
proc ov34_spy_off {} {
    if {[info commands ::wviewer::ov_br_orig] eq {}} { return }
    rename ::wviewer::browser_refresh {}
    rename ::wviewer::ov_br_orig ::wviewer::browser_refresh
}
## --- for the rows of the check of the third round ------------------------------
## how many kept copies the window has on record
proc ov34_nrecs {key} {
    if {![info exists ::wviewer::held($key)]} { return 0 }
    return [dict size $::wviewer::held($key)]
}
## the kept copies loaded in the viewer's context that neither a waveform of
## any tab nor a step of the undo history names, by file name, the number of
## the kept name taken off
proc ov34_unnamed {key} {
    if {[catch {xschem new_schematic switch [ov_drw $key]} e]} { return ERR:$e }
    set named {}
    foreach G [wviewer::all_graphs $key] {
        foreach t [wviewer::dget $G traces {}] {
            if {![catch {dict size $t}] && [dict exists $t rawfile]} { lappend named [dict get $t rawfile] }
        }
    }
    foreach k [pcall wviewer::hist_dbs $key] { lappend named [lindex $k 0] }
    set o {}
    foreach d [dict get [wviewer::rawinfo_parse [xschem raw info]] dbs] {
        set p [dict get $d path]
        if {[wviewer::held_parse $p] eq {} || [lsearch -exact $named $p] >= 0} { continue }
        lappend o [regsub {@held(x?)[0-9]+$} [file tail $p] {@held\1}]
    }
    return $o
}
## what the Signal Browser heads each database of the window with
## (wviewer::signal_list_all: the result in view first), the day taken out of
## a time
proc ov34_labels {key} {
    set labs {}
    if {[catch { foreach e [wviewer::signal_list_all $key] { lappend labs [dict get $e label] } } e]} { return ERR:$e }
    return [lmap l $labs { regsub { of [A-Z][a-z][a-z][0-9][0-9]_} $l { of } }]
}
group OV34 {
    ## (a) Alt-Shift-P, then `u` past it
    set key [ov33_open ov34a tbov34a]
    pcall wviewer::add_graph $key
    update
    ov_oiv_rerun 2.0 7
    ov_finished $key
    ov_key $key <Alt-Shift-Key-P>
    check "OV34 fixture: OUT and IN from run 1, an undo step taken by a new empty strip, run 2, and a real Alt-Shift-P that drew run 2 beside each" \
        [list [ov_shows $key v(vb)] [ov_ndbs $key]] {{{v(in):1 v(in):2:1+40} {v(out):1 v(out):2:1+40} {}} 2}
    ov_key $key <Key-u>
    set one [ov34_seen $key]
    ov_key $key <Key-u>
    check "OV34 two real u past Alt-Shift-P: the first takes the versions out, and after the second, at the step before the new strip, OUT and IN still show run 1, kept, each name ending in run 1's time (they came back as traces that follow the result: on run 2, with no cue)" \
        [list $one [ov34_seen $key] [llength [ov_gs $key]]] {{{v(in) 1 v(out) 1} 2 1 1} {{v(in) 1 v(out) 1} 2 1 1} 2}
    ov_key $key <Key-U>
    ov_key $key <Key-U>
    check "OV34 ...two real U put the strip and the versions back: run 2 beside run 1 for OUT and for IN" \
        [ov_shows $key v(vb)] {{v(in):1 v(in):2:1+40} {v(out):1 v(out):2:1+40} {}}
    ov_key $key <Control-Key-r>
    set rel [list [ov_runs_by $key v(vb)] [pcall wviewer::held_traces $key] [ov_ndbs $key]]
    ov_key $key <Key-u>
    check "OV34 ...a real Ctrl-R is the release: every waveform on run 2, nothing kept, one database (the copy of run 1 the history named went with the pins); a real u after it brings nothing back on run 1, and no name has a cue" \
        [list $rel [ov_runs_by $key v(vb)] [pcall wviewer::held_traces $key] [ov_ndbs $key] [lsearch -all -inline -glob [ov_names $key] *@*]] \
        {{{v(in) 2 v(out) 2} 0 1} {v(in) 2 v(out) 2} 0 1 {}}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (b) Results > Select of a saved result, then `u`; and back
    set key [ov33_open ov34b tbov34b]
    pcall ase::saved_save $key gold {} {} 0
    set sraw [ov_saved_raw $key gold]
    ov_oiv_rerun 2.0 7
    ov_finished $key
    ov_key $key <Control-Key-r>
    pcall wviewer::add_graph $key
    update
    set r [ov_select $key $sraw tran saved]
    check "OV34 fixture: run 1 saved as `gold`; run 2 and a real Ctrl-R, so OUT and IN show run 2; an undo step taken by a new empty strip; Results > Select of `gold` leaves them on run 2, kept, with the cue" \
        [list $r [ov34_seen $key] [ov_ndbs $key] [llength [ov_gs $key]]] {1 {{v(in) 2 v(out) 2} 2 1 1} 2 3}
    ov_key $key <Key-u>
    check "OV34 a real u after Results > Select, to the step before the new strip: OUT and IN still show run 2, kept, each name ending in run 2's time (they came back as traces that follow the result: on the saved run 1, with no cue)" \
        [list [ov34_seen $key] [llength [ov_gs $key]]] {{{v(in) 2 v(out) 2} 2 1 1} 2}
    ov_key $key <Key-U>
    ov_select $key $::ov_raw tran lastrun
    set back [list [ov34_seen $key] [ov_ndbs $key]]
    ov_key $key <Key-u>
    check "OV34 ...a real U, then the select of the last run again: OUT and IN show the result in view, so nothing is kept, no name has a cue and two databases are loaded; a real u after it brings them back the same way (the history lets go of the copy when the waveforms do: with its steps left pinned a third database stayed loaded, and u brought OUT and IN back kept, with run 2's time on the data in view)" \
        [list $back [ov34_seen $key] [ov_ndbs $key] [lsearch -all -inline -glob [ov_names $key] *@*]] \
        {{{{v(in) 2 v(out) 2} 0 0 0} 2} {{v(in) 2 v(out) 2} 0 0 0} 2 {}}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (c) a Direct Plot that finds every waveform on screen kept already
    set key [ov34_all_kept ov34c tbov34c]
    check "OV34 fixture: OUT and IN kept on run 1 by the Direct Plot of VB after run 2; VB, drawn from run 2, deleted; run 3. No waveform on screen follows the data in view" \
        [list [ov34_seen $key] [ov_ndbs $key]] {{{v(in) 1 v(out) 1} 2 1 1} 2}
    pcall ase::ui::dp_finish $key {v(in)}
    update
    set p [list [ov_runs_by $key v(vb)] [ov_ndbs $key]]
    set n [ov34_u_until $key v(vb)]
    set nm [ov_names $key]
    check "OV34 a Direct Plot of IN then: IN is drawn from run 3 beside the IN kept on run 1, and run 2 stays loaded for the step that holds VB. Real u until VB is back (one takes the Direct Plot out, one takes the delete back): VB shows run 2, as it did when it was deleted, its name ends in run 2's time, and three runs are loaded (the plot kept nothing and took no step: one u brought VB back on run 3 with no cue)" \
        [list $p $n [ov_runs_by $key v(vb)] [ov34_cued $nm v(vb)] [ov_ndbs $key]] \
        {{{v(in) {3 1} v(out) 1} 3} 2 {v(vb) 2 v(in) 1 v(out) 1} 1 3}
    ov_key $key <Control-Key-r>
    check "OV34 ...a real Ctrl-R: every waveform on run 3, nothing kept, one database" \
        [list [ov_runs_by $key v(vb)] [pcall wviewer::held_traces $key] [ov_ndbs $key]] {{v(vb) 3 v(in) 3 v(out) 3} 0 1}
    ## ...and the same act again in this window. The release of that Ctrl-R
    ## ends with its own load: the loads after it keep for the history again
    ov_oiv_rerun 4.0 7
    ov_finished $key
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    set f [list [dict get [ov_runs_by $key v(vb)] v(vb)] [pcall wviewer::held_traces $key]]
    ov34_delete $key v(vb)
    ov_oiv_rerun 5.0 7
    ov_finished $key
    pcall ase::ui::dp_finish $key {v(in)}
    update
    set n [ov34_u_until $key v(vb) 2]
    set nm [ov_names $key]
    check "OV34 the same again in this window after that Ctrl-R: run 4 and a Direct Plot of VB, which keeps the three waveforms on run 3 and draws a second VB from run 4; that VB deleted; run 5 and a Direct Plot of IN; real u until both VB are back. The one that was deleted shows run 4 and its name ends in a time, beside the one kept on run 3; three runs are loaded (were the release of Ctrl-R still in force, run 4 would have been dropped by the load of run 5 and that VB would be back on run 5 with no cue)" \
        [list $f $n [dict get [ov_runs_by $key v(vb)] v(vb)] [ov34_cued $nm v(vb)] [ov_ndbs $key]] {{{4 3} 3} 2 {4 3} 2 3}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (d) the same corner by the key, and then ASE-L's plot button
    set key [ov34_all_kept ov34d tbov34d]
    ov_key $key <Alt-Shift-Key-P>
    set p [list [ov_shows $key v(vb)] [ov_ndbs $key]]
    set n [ov34_u_until $key v(vb)]
    set nm [ov_names $key]
    check "OV34 a real Alt-Shift-P where every waveform on screen is kept already: run 3 is drawn beside OUT and IN, and run 2 stays loaded for the step that holds VB. Real u until VB is back (one takes the versions out, one takes the delete back): VB shows run 2, its name ends in run 2's time, three runs are loaded (VB came back on run 3 with no cue)" \
        [list $p $n [ov_runs_by $key v(vb)] [ov34_cued $nm v(vb)] [ov_ndbs $key]] \
        {{{{} {v(in):1 v(in):3:1+40} {v(out):1 v(out):3:1+40}} 3} 2 {v(vb) 2 v(in) 1 v(out) 1} 1 3}
    pcall ase::ui::plot_outputs $key
    update
    set rel [list [ov_runs_by $key v(vb)] [pcall wviewer::held_traces $key] [ov_ndbs $key]]
    ov_key $key <Key-u>
    check "OV34 ...ASE-L's plot button is a release as Ctrl-R is: every waveform on run 3, nothing kept, one database; a real u after it brings nothing back kept, and no name has a cue" \
        [list $rel [pcall wviewer::held_traces $key] [ov_ndbs $key] [lsearch -all -inline -glob [ov_names $key] *@*]] \
        {{{v(vb) 3 v(in) 3 v(out) 3} 0 1} 0 1 {}}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (e) the same corner by the difference of two nets
    set key [ov34_all_kept ov34e tbov34e]
    set r [pcall ase::ui::pd_finish $key tran {*}[pd_picks tran v(in) v(out)]]
    update
    set p [list $r [pcall wviewer::held_traces $key] [ov_ndbs $key]]
    set n [ov34_u_until $key v(vb)]
    set nm [ov_names $key]
    check "OV34 the difference of two nets (ase::ui::pd_finish) where every waveform on screen is kept already: it is drawn from run 3, OUT and IN stay kept, and run 2 stays loaded for the step that holds VB. Real u until VB is back: VB shows run 2, its name ends in run 2's time, three runs are loaded (VB came back on run 3 with no cue)" \
        [list $p $n [dict get [ov_runs_by $key v(vb)] v(vb)] [ov34_cued $nm v(vb)] [ov_ndbs $key]] {{1 2 3} 2 2 1 3}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (f) Results > Select where every waveform on screen is kept already: a
    ## file picked by its path, which holds the same nets at another amplitude
    set key [ov34_all_kept ov34f tbov34f]
    set g [file join $::scratch ov34f picked.raw]
    ov_oiv $g 9.0
    set r [ov_select $key $g tran path]
    check "OV34 fixture: OUT and IN kept on run 1, VB (run 2) deleted, then Results > Select of another file by its path: OUT and IN stay on run 1" \
        [list $r [ov34_seen $key] [ov_ndbs $key]] {1 {{v(in) 1 v(out) 1} 2 1 1} 3}
    set n [ov34_u_until $key v(vb)]
    set nm [ov_names $key]
    check "OV34 a real u after that select brings VB back on run 2, as it was when it was deleted, its name ending in run 2's time (no waveform on screen followed the data in view, so the select kept nothing: VB came back drawing the picked file, with no cue)" \
        [list $n [ov_runs_by $key v(vb)] [pcall wviewer::held_traces $key] [ov34_cued $nm v(vb)] [ov_ndbs $key]] \
        {1 {v(vb) 2 v(in) 1 v(out) 1} 3 1 3}
    ## which file the plot button reads after a pick by path is not this band's
    ## to say: the check counts the results the waveforms show, and names none
    pcall ase::ui::plot_outputs $key
    update
    set rel [list [llength [lsort -unique [join [dict values [ov_runs_by $key v(vb)]]]]] [pcall wviewer::held_traces $key] [ov_ndbs $key]]
    ov_key $key <Key-u>
    check "OV34 ...ASE-L's plot button after the pick by path is a release too: the three waveforms show one result, nothing is kept, one database; a real u after it brings nothing back kept, and no name has a cue" \
        [list $rel [pcall wviewer::held_traces $key] [ov_ndbs $key] [lsearch -all -inline -glob [ov_names $key] *@*]] \
        {{1 0 1} 0 1 {}}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (g) the history is pinned by what the data that WAS in view holds: the
    ## file picked does not hold IN
    set key [ov33_open ov34g tbov34g]
    pcall wviewer::add_graph $key
    update
    set g [file join $::scratch ov34g noin.raw]
    ov_oiv_noin $g 9.0
    set r [ov_select $key $g tran path]
    ov_key $key <Key-u>
    check "OV34 Results > Select by path of a file that does not hold IN, after an undo step (a new empty strip), then a real u: OUT and IN both show run 1, kept, each name ending in run 1's time (both came back drawing the picked file, with no cue; and with the history pinned by what the picked file holds, the data in view by then, IN alone still would)" \
        [list $r [ov34_seen $key] [llength [ov_gs $key]]] {1 {{v(in) 1 v(out) 1} 2 1 1} 2}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (h) the step that holds the waveform is frozen with a tab that is not shown
    set key [ov33_open ov34h tbov34h]
    set id0 [pcall wviewer::tab_id $key]
    ov_oiv_rerun 2.0 7
    ov_finished $key
    pcall wviewer::new_tab $key
    update
    set id1 [pcall wviewer::tab_id $key]
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    ov34_delete $key v(vb)
    pcall wviewer::select_tab $id0 $key
    update
    ov_oiv_rerun 3.0 7
    ov_finished $key
    check "OV34 fixture: two tabs. OUT and IN from run 1 in the first; run 2, and in the second a Direct Plot of VB (which keeps OUT and IN on run 1), then VB deleted; the first tab shown again; run 3" \
        [list [pcall wviewer::tab_count $key] [expr {$id0 ne $id1}] [ov34_seen $key]] {2 1 {{v(in) 1 v(out) 1} 2 1 1}}
    pcall ase::ui::dp_finish $key {v(in)}
    update
    pcall wviewer::select_tab $id1 $key
    update
    set n [ov34_u_until $key v(vb)]
    set nm [ov_names $key]
    check "OV34 a Direct Plot of IN in the first tab, then the second tab and a real u there: VB is back on run 2, as it was when it was deleted, its name ending in run 2's time, three runs loaded (the only step that holds a waveform of the data in view is the other tab's: passed over, VB came back on run 3 with no cue)" \
        [list $n [ov_runs_by $key v(vb)] [ov34_cued $nm v(vb)] [ov_ndbs $key]] {1 {v(vb) 2} 1 3}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (i) Results > Select and back, where the step is frozen with the other
    ## tab: VB plotted from run 2 in a second tab, and an undo step taken there
    set key [ov33_open ov34i tbov34i]
    pcall ase::saved_save $key gold {} {} 0
    set sraw [ov_saved_raw $key gold]
    ov_oiv_rerun 2.0 7
    ov_finished $key
    ov_key $key <Control-Key-r>
    set id0 [pcall wviewer::tab_id $key]
    pcall wviewer::new_tab $key
    update
    set id1 [pcall wviewer::tab_id $key]
    pcall ase::ui::dp_finish $key {v(vb)}
    pcall wviewer::add_graph $key
    update
    pcall wviewer::select_tab $id0 $key
    update
    set r [ov_select $key $sraw tran saved]
    set kept [list [ov34_seen $key] [ov_ndbs $key]]
    ov_select $key $::ov_raw tran lastrun
    set nd [ov_ndbs $key]
    pcall wviewer::select_tab $id1 $key
    update
    ov_key $key <Key-u>
    check "OV34 two tabs, every waveform on run 2, an undo step in the second (a new empty strip beside VB); in the first, Results > Select of the saved run 1 keeps the waveforms on run 2, and the select of the last run again lets them go: two databases; then a real u in the second tab brings VB back on the result in view with no cue (the step frozen with that tab lets go too: left pinned, a third database stayed loaded and VB came back kept, with a time on the data in view)" \
        [list $r $kept $nd [ov_runs_by $key v(vb)] [pcall wviewer::held_traces $key] [lsearch -all -inline -glob [ov_names $key] *@*] [llength [ov_gs $key]]] \
        {1 {{{v(in) 2 v(out) 2} 3 1 1} 2} 2 {v(vb) 2} 0 {} 1}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (j) a release whose load was never settled leaves nothing for the window
    ## opened next. Fixture: the mark wviewer::hold_release leaves until
    ## wviewer::hold_settle, planted as a load that failed between the two
    ## would leave it. The window opened next has no waveform when the Direct
    ## Plot comes, so the run is kept for the undo history alone
    set key [ov33_open ov34j tbov34j]
    set ::wviewer::histdrop($key) 1
    catch {wviewer::close $key}
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    set f [list [ov_runs_by $key v(vb)] [pcall wviewer::held_traces $key]]
    ov34_delete $key v(vb)
    ov_oiv_rerun 2.0 7
    ov_finished $key
    pcall ase::ui::dp_finish $key {v(in)}
    update
    set p [list [ov_runs_by $key v(vb)] [ov_ndbs $key]]
    set n [ov34_u_until $key v(vb)]
    set nm [ov_names $key]
    check "OV34 a window closed with a release not settled, and the session's viewer opened again: VB plotted from run 1 and deleted, run 2, a Direct Plot of IN into the empty viewer, real u until VB is back: VB shows run 1, its name ends in run 1's time, two runs are loaded (the closed window's release would have dropped run 1 at the load of run 2)" \
        [list $f $p $n [ov_runs_by $key v(vb)] [ov34_cued $nm v(vb)] [ov_ndbs $key]] {{{v(vb) 1} 0} {{v(in) 2} 2} 2 {v(vb) 1} 1 2}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## ---- the rows of the review of the rulings --------------------------------
    ## (k) H1, the mirror of (g): the data that WAS in view holds no IN (the
    ## last run no longer saves it), so IN's strip is empty before the select
    set key [ov33_open ov34k tbov34k]
    pcall ase::saved_save $key gold {} {} 0
    set sraw [ov_saved_raw $key gold]
    file stat $::ov_raw a0
    ov_oiv_noin $::ov_raw 2.0
    file mtime $::ov_raw [expr {$a0(mtime) + 7}]
    ov_finished $key
    ov_key $key <Control-Key-r>
    pcall wviewer::add_graph $key
    update
    set fx [list [ov34_draws $key] [llength [ov_gs $key]]]
    set r [ov_select $key $sraw tran saved]
    set sel [list [ov34_draws $key] [ov34_cued [ov_names $key] OUT] [ov34_cued [ov_names $key] IN] [llength [ov_gs $key]]]
    check "OV34 fixture: run 1 saved as `gold`; run 2 no longer saves v(in); a real Ctrl-R, so OUT shows run 2 and IN's strip is empty; an undo step taken by a new empty strip; Results > Select of `gold` plots nothing: OUT and IN are kept on run 2, each name ending in its time, IN still empty" \
        [list $fx $r $sel] {{{{v(in) 2 0 NOVEC} {v(out) 2 0 4}} 3} 1 {{{v(in) 2 1 NOVEC} {v(out) 2 1 4}} 1 1 3}}
    ov_key $key <Key-u>
    set u1 [list [ov34_draws $key] [ov34_cued [ov_names $key] OUT] [ov34_cued [ov_names $key] IN] [llength [ov_gs $key]]]
    ov_key $key <Key-U>
    check "OV34 a real u after that select takes the empty strip out and nothing else: IN is still kept on run 2 and still empty, its name still ending in run 2's time (pinned only where the data in view held the vector, IN came back plain and was drawn from the selected result); a real U puts the strip back and leaves IN as it was (it emptied IN again, so u and U flipped it)" \
        [list $u1 [list [ov34_draws $key] [ov34_cued [ov_names $key] OUT] [ov34_cued [ov_names $key] IN] [llength [ov_gs $key]]]] \
        {{{{v(in) 2 1 NOVEC} {v(out) 2 1 4}} 1 1 2} {{{v(in) 2 1 NOVEC} {v(out) 2 1 4}} 1 1 3}}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (l) ...the same where NO waveform on screen follows the data in view:
    ## the session plots IN alone, the last run does not save it, and IN's
    ## empty trace is deleted. Only a step of the history holds it
    set key [ov_session ov34l tbov34l {{name IN expr v(in) save 1 plot 1}} {}]
    ov_oiv $::ov_raw 1.0
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    pcall ase::saved_save $key gold {} {} 0
    set sraw [ov_saved_raw $key gold]
    set fx0 [ov34_draws $key]
    file stat $::ov_raw a0
    ov_oiv_noin $::ov_raw 2.0
    file mtime $::ov_raw [expr {$a0(mtime) + 7}]
    ov_finished $key
    ov_key $key <Control-Key-r>
    set fx1 [ov34_draws $key]
    ov34_delete $key v(in)
    set r [ov_select $key $sraw tran saved]
    set n [ov34_u_until $key v(in)]
    check "OV34 IN alone, plotted from run 1 and saved as `gold`; run 2 no longer saves v(in); a real Ctrl-R empties IN; that empty trace deleted; Results > Select of `gold`; a real u: IN is back kept on run 2 and empty, its name ending in run 2's time (no trace on screen and no step held a vector of the data in view, so nothing was kept: IN came back plain, drawn from the selected result)" \
        [list $fx0 $fx1 $r $n [ov34_draws $key] [ov34_cued [ov_names $key] IN]] \
        {{{v(in) 1 0 0.5}} {{v(in) 2 0 NOVEC}} 1 1 {{v(in) 2 1 NOVEC}} 1}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (m) ...and a difference of two nets: its vector is computed in the data
    ## in view, so the saved result selected holds none
    set key [ov33_open ov34m tbov34m]
    pcall ase::saved_save $key gold {} {} 0
    set sraw [ov_saved_raw $key gold]
    pcall ase::ui::pd_finish $key tran {*}[pd_picks tran v(in) v(out)]
    update
    pcall wviewer::add_graph $key
    update
    ov_oiv_rerun 2.0 7
    ov_finished $key
    ov_select $key $sraw tran saved
    ov_select $key $::ov_raw tran lastrun
    set kept [list [ov_noday [ov_names $key]] [lmap e [ov33_exprs $key] {lindex $e 1}] [llength [ov_gs $key]]]
    set ex0 [ov33_exprs $key]
    ov_key $key <Key-u>
    set u1 [list [ov_noday [ov_names $key]] [lmap e [ov33_exprs $key] {lindex $e 1}] [llength [ov_gs $key]] [expr {[ov33_exprs $key] eq $ex0}]]
    ov_key $key <Key-U>
    check "OV34 a difference of OUT and IN, an undo step (a new empty strip), run 2, Results > Select of the saved run 1 and of the last run again: the difference, IN and OUT are kept on `gold`; a real u takes the strip out and leaves the difference kept on `gold`, showing what it showed (it came back plain and was computed on run 2 beside its two nets left on `gold`); a real U puts the strip back" \
        [list $kept $u1 [list [ov_noday [ov_names $key]] [lmap e [ov33_exprs $key] {lindex $e 1}] [llength [ov_gs $key]] [expr {[ov33_exprs $key] eq $ex0}]]] \
        {{{v(in)-v(out)@gold IN@gold OUT@gold} 1 4} {{v(in)-v(out)@gold IN@gold OUT@gold} 1 3 1} {{v(in)-v(out)@gold IN@gold OUT@gold} 1 4 1}}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (n) H2: every waveform deleted, a select and back, then u
    set key [ov33_open ov34n tbov34n]
    pcall ase::saved_save $key gold {} {} 0
    set sraw [ov_saved_raw $key gold]
    ov_oiv_rerun 2.0 7
    ov_finished $key
    ov_key $key <Control-Key-r>
    ov34_delete $key v(in)
    ov34_delete $key v(out)
    set r1 [ov_select $key $sraw tran saved]
    set nsel [ov_ndbs $key]
    set r2 [ov_select $key $::ov_raw tran lastrun]
    set back [ov34_state $key]
    ov_key $key <Key-u>
    ov_key $key <Key-u>
    check "OV34 OUT and IN on run 2 (a real Ctrl-R), both deleted, Results > Select of the saved run 1 (run 2 is kept for the two steps) and of the last run again: two databases, the copy of run 2 went (the steps stayed pinned to it and a third stayed loaded). Two real u: IN and OUT are back on run 2 under their plain names, nothing kept (they came back with run 2's time in their names, kept, on the very result in view)" \
        [list $r1 $nsel $r2 $back [ov34_state $key]] {1 2 1 {{} {} 0 2} {{IN OUT} {v(in) 2 v(out) 2} 0 2}}
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    check "OV34 ...a Direct Plot of VB then, with no new run: three waveforms of run 2, none with a time in its name, nothing kept, one database (IN and OUT read as left on an earlier run beside it)" \
        [ov34_state $key] {{v(vb) IN OUT} {v(vb) 2 v(in) 2 v(out) 2} 0 1}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (o) ...the same with waveforms on screen that are kept on another run:
    ## OUT and IN left on run 1, VB of run 2 deleted, a file picked by path
    set key [ov33_open ov34o tbov34o]
    ov_oiv_rerun 2.0 7
    ov_finished $key
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    ov34_delete $key v(vb)
    set g [file join $::scratch ov34o picked.raw]
    ov_oiv $g 9.0
    set r1 [ov_select $key $g tran path]
    set sel [list [ov34_seen $key] [ov_ndbs $key]]
    set r2 [ov_select $key $::ov_raw tran lastrun]
    set back [list [ov34_seen $key] [ov_ndbs $key]]
    set n [ov34_u_until $key v(vb)]
    check "OV34 OUT and IN left on run 1 by a Direct Plot of VB after run 2, VB deleted, Results > Select of a file by its path (run 2 is kept for the step that holds VB: three databases) and of the last run again: OUT and IN stay on run 1, and the copy of run 2 went, three databases (four stayed). A real u: VB is back on run 2 under its plain name, the result in view (it came back kept, with run 2's time)" \
        [list $r1 $sel $r2 $back $n [ov_runs_by $key v(vb)] [pcall wviewer::held_traces $key] \
              [lsearch -all -inline -glob [ov_names $key] v(vb)*] [ov_ndbs $key]] \
        {1 {{{v(in) 1 v(out) 1} 2 1 1} 3} 1 {{{v(in) 1 v(out) 1} 2 1 1} 3} 1 {v(vb) 2 v(in) 1 v(out) 1} 2 v(vb) 3}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (p) H3: the plot a finished run makes under Replace leaves a waveform
    ## plotted by hand on run 1. The runs are a minute apart, at times set here
    set key [ov33_open ov34p tbov34p]
    file mtime $::ov_raw [clock scan 01:02:10]
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    pcall wviewer::add_graph $key
    update
    pcall ase::ui::set_plot_dest $key replace
    pcall ase::ui::set_plot_after_sim $key 1
    ov_oiv_rerun 2.0 60
    ov_finished $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    set fin [list [ov34_state $key] [llength [ov_gs $key]]]
    ov_key $key <Key-u>
    ov_key $key <Key-u>
    set uu [list [ov34_state $key] [llength [ov_gs $key]]]
    ov_key $key <Key-U>
    ov_key $key <Key-U>
    check "OV34 OUT and IN by ASE-L and VB by a Direct Plot, all from run 1; an undo step (a new empty strip); Auto Plot on, Replace; run 2 finishes: OUT and IN show run 2 and VB is left on run 1, its name ending in run 1's time. Two real u, to the step before the new strip: VB still shows run 1 under that name, OUT and IN run 2 (the keep of a finished run's plot did not pin the history: VB came back plain, on run 2); two real U put it all back" \
        [list $fin $uu [list [ov34_state $key] [llength [ov_gs $key]]]] \
        {{{{v(vb)@01:02 IN OUT} {v(vb) 1 v(in) 2 v(out) 2} 1 2} 4} {{{v(vb)@01:02 IN OUT} {v(vb) 1 v(in) 2 v(out) 2} 1 2} 3} {{{v(vb)@01:02 IN OUT} {v(vb) 1 v(in) 2 v(out) 2} 1 2} 4}}
    ## ...and after a later Direct Plot, which keeps OUT and IN on run 2
    ov_oiv_rerun 3.0 60
    ov_finished $key
    pcall ase::ui::dp_finish $key {v(in)}
    update
    set dp [ov34_state $key]
    ov_key $key <Key-u>
    ov_key $key <Key-u>
    ov_key $key <Key-u>
    check "OV34 ...Auto Plot off, run 3, a Direct Plot of IN: VB stays on run 1, OUT and IN on run 2, the new IN on run 3. Three real u, to the step before the new strip: VB shows run 1 under run 1's time, beside OUT and IN on run 2 under run 2's (that Direct Plot pinned the step's VB, still plain, to run 2: it came back on run 2 under run 2's time, a run it never showed)" \
        [list $dp [ov34_state $key] [llength [ov_gs $key]]] \
        {{{v(vb)@01:02 IN@01:03 OUT@01:03 v(in)} {v(vb) 1 v(in) {2 3} v(out) 2} 3 3} {{v(vb)@01:02 IN@01:03 OUT@01:03} {v(vb) 1 v(in) 2 v(out) 2} 3 3} 3}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (q) H3: the versions of a waveform, kept by the load a finished run's
    ## plot makes under Append
    set key [ov33_open ov34q tbov34q]
    file mtime $::ov_raw [clock scan 01:02:10]
    pcall ase::ui::plot_outputs $key
    update
    ov_oiv_rerun 2.0 60
    ov_finished $key
    ov_key $key <Alt-Shift-Key-P>
    ## ...and VB by the viewer's own door, a waveform with one version: it
    ## follows that load on screen
    pcall wviewer::plot_signals $key [list v(vb)]
    update
    pcall wviewer::add_graph $key
    update
    pcall ase::ui::set_plot_dest $key append
    pcall ase::ui::set_plot_after_sim $key 1
    ov_oiv_rerun 3.0 60
    ov_finished $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    set fin [ov_shows $key v(vb)]
    ov_key $key <Key-u>
    ## (issue 2072: the run's plot under Append is an undo step of its own: the
    ## first u takes the rows it drew off, the second is the step before the
    ## new strip)
    set u2072 [ov_shows $key v(vb)]
    ov_key $key <Key-u>
    check "OV34 OUT and IN from run 1, run 2 and a real Alt-Shift-P (run 2 beside run 1 in each strip), VB plotted from run 2, an undo step (a new empty strip); Auto Plot on, Append; run 3 finishes: the versions stay on runs 1 and 2, VB follows to run 3 and ASE-L's rows are drawn again from run 3. A real u takes just the rows that plot drew off (issue 2072); a second, to the step before the new strip: the version that showed run 2 still shows run 2, its name ending in run 2's time (that keep did not pin the history: it came back plain, on run 3); and VB, which that keep left to follow the run, still shows run 3 under its plain name (pinned as a Direct Plot pins, every trace, the step's VB went back to run 2 at a u that only takes a strip out)" \
        [list $fin $u2072 [ov_shows $key v(vb)] [ov_noday [ov_names $key]] [pcall wviewer::held_traces $key]] \
        {{v(in):3 v(vb):3 {v(in):1 v(in):2:1+40} {v(out):1 v(out):2:1+40} v(out):3} {v(vb):3 {v(in):1 v(in):2:1+40} {v(out):1 v(out):2:1+40} {}} {v(vb):3 {v(in):1 v(in):2:1+40} {v(out):1 v(out):2:1+40}} {v(vb) IN@01:02 IN@01:03 OUT@01:02 OUT@01:03} 4}
    ov_key $key <Key-U>
    ## (issue 2072: two steps came off, so two come back)
    ov_key $key <Key-U>
    check "OV34 ...two real U put the strip and run 3's rows back" [ov_shows $key v(vb)] $fin
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (r) W6: thirty rounds of a run, a Direct Plot of VB, VB deleted. Each
    ## round leaves the run before it loaded for the step that holds VB
    set key [ov33_open ov34r tbov34r]
    file mtime $::ov_raw [clock scan 01:02:10]
    pcall ase::ui::plot_outputs $key
    update
    set most 0
    for {set i 2} {$i <= 31} {incr i} {
        ov_oiv_rerun $i.0 60
        ov_finished $key
        pcall ase::ui::dp_finish $key {v(vb)}
        update
        ov34_delete $key v(vb)
        set nd [ov_ndbs $key]
        if {$nd > $most} { set most $nd }
    }
    check "OV34 OUT and IN from run 1, then thirty rounds of: a run finishes, a Direct Plot of VB, VB deleted. The screen shows OUT and IN on run 1, and never more than four databases were loaded: at the end run 1 (on screen), the result in view (run 31) and the two newest runs that only steps of the history show, 29 and 30 (with no bound one more stayed loaded at every round, as many as the history is deep)" \
        [list [ov_noday [ov_names $key]] $most [ov34_dbruns $key] [lindex [pcall wviewer::history_depth $key] 0]] \
        {{IN@01:02 OUT@01:02} 4 {1 29 30 31} 50}
    ## the steps, newest first: VB of run 31 deleted, the Direct Plot before it,
    ## VB of run 30 deleted, ... Odd presses bring a VB back
    set got {}
    for {set i 1} {$i <= 11} {incr i} {
        ov_key $key <Key-u>
        if {$i % 2} { lappend got [list [lsearch -all -inline -glob [ov_noday [ov_names $key]] v(vb)*] [wviewer::dget [ov_runs_by $key v(vb)] v(vb) {}]] }
    }
    check "OV34 ...eleven real u. The VB deleted last is back on the result in view (run 31); the VB of the two rounds before it on the run each showed, run 30 and run 29, under that run's time; the VB of each of the three rounds before those, whose run the history let go, on the result in view under its plain name, as before the ruling (a later keep does not pin such a step again: pinned again, the two oldest came back on runs 30 and 29 under those runs' times, runs they never showed)" \
        $got {{v(vb) 31} {v(vb)@01:31 30} {v(vb)@01:30 29} {v(vb) 31} {v(vb) 31} {v(vb) 31}}
    ov_key $key <Control-Key-r>
    check "OV34 ...a real Ctrl-R: every waveform on run 31, one database, no name with a time, and the table of kept names is empty (a record stayed for every run that had been kept)" \
        [list [ov_runs_by $key v(vb)] [ov_ndbs $key] [lsearch -all -inline -glob [ov_names $key] *@*] [pcall dict size $::wviewer::held($key)]] \
        {{v(vb) 31 v(in) 31 v(out) 31} 1 {} 0}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    ## ...the bound is on the runs that ONLY steps show. Runs 2 and 3: a
    ## Direct Plot of VB, deleted. Run 4: a Direct Plot of VB, left on screen.
    ## Run 5: a Direct Plot of IN, which keeps that VB on run 4. Run 6: a
    ## Direct Plot of OUT, which keeps that IN on run 5
    set key [ov33_open ov34r2 tbov34r2]
    file mtime $::ov_raw [clock scan 01:02:10]
    pcall ase::ui::plot_outputs $key
    update
    foreach i {2 3 4} {
        ov_oiv_rerun $i.0 60
        ov_finished $key
        pcall ase::ui::dp_finish $key {v(vb)}
        update
        if {$i < 4} { ov34_delete $key v(vb) }
    }
    ov_oiv_rerun 5.0 60
    ov_finished $key
    pcall ase::ui::dp_finish $key {v(in)}
    update
    ov_oiv_rerun 6.0 60
    ov_finished $key
    pcall ase::ui::dp_finish $key {v(out)}
    update
    set fx [list [ov_runs_by $key v(vb)] [ov34_dbruns $key]]
    set got {}
    foreach i {1 2 3 4 5 6} {
        ov_key $key <Key-u>
        if {$i in {4 6}} { lappend got [list [lsearch -all -inline -glob [ov_noday [ov_names $key]] v(vb)*] [wviewer::dget [ov_runs_by $key v(vb)] v(vb) {}]] }
    }
    check "OV34 three runs that waveforms on screen show (run 1: OUT and IN; run 4: VB; run 5: the IN picked) and two older ones that only steps of the history show (runs 2 and 3, the VB of each deleted): all five stay loaded beside the result in view, and real u, past the three Direct Plots left on screen, bring the VB of run 3 and then the VB of run 2 back, each on its run under that run's time (counted with the runs on screen, the two newest of all were kept and run 2 went: its VB came back on the result in view)" \
        [list $fx $got] \
        {{{v(out) {6 1} v(in) {5 1} v(vb) 4} {1 2 3 4 5 6}} {{v(vb)@01:04 3} {v(vb)@01:03 2}}}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (s) R6: Ctrl-R and the plot button let the kept runs go when NOTHING on
    ## screen is kept: OUT and IN deleted (two steps hold them, on run 1), run
    ## 2, a Direct Plot of VB
    set key [ov33_open ov34s tbov34s]
    ov34_delete $key v(out)
    ov34_delete $key v(in)
    ov_oiv_rerun 2.0 7
    ov_finished $key
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    set fx [ov34_state $key]
    ov_key $key <Control-Key-r>
    set rel [ov34_state $key]
    set n [ov34_u_until $key v(out)]
    check "OV34 OUT and IN from run 1, both deleted; run 2 and a Direct Plot of VB: no waveform on screen is kept, and run 1 stays loaded for the two steps. A real Ctrl-R is the release all the same: one database. Real u until OUT is back: OUT and IN show the result in view, run 2, with no time in their names (were the release marked only where a waveform on screen is kept, run 1 stayed loaded and they came back on it, with its time)" \
        [list $fx $rel $n [ov34_state $key]] \
        {{v(vb) {v(vb) 2} 0 2} {v(vb) {v(vb) 2} 0 1} 3 {{IN OUT} {v(in) 2 v(out) 2} 0 1}}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    ## ...and once ASE-L's plot button
    set key [ov33_open ov34s2 tbov34s2]
    ov34_delete $key v(out)
    ov34_delete $key v(in)
    ov_oiv_rerun 2.0 7
    ov_finished $key
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    pcall ase::ui::plot_outputs $key
    update
    set rel [ov34_state $key]
    set seq {}
    set n 0
    ## issue 2140: under Replace the plot button's plot into a viewer that is
    ## up and holds none of ASE-L's rows is an undo step of its own. Two of
    ## this walk's plots are such: the fixture's first plot (after Clear All)
    ## and the plot pressed for the release (the rows were deleted by hand). So
    ## the walk is two presses longer: the release plot's rows go first, and
    ## the empty viewer of before the first plot is its last step. What the
    ## step that holds IN and OUT shows is read while it is on screen.
    set io_runs {}
    while {$n < 12 && [lindex [pcall wviewer::history_depth $key] 0] > 0} {
        ov_key $key <Key-u>
        incr n
        lappend seq [ov_noday [ov_names $key]]
        if {[lindex $seq end] eq {IN OUT}} { set io_runs [ov_runs_by $key v(vb)] }
    }
    check "OV34 ...the same, and ASE-L's plot button for the release: its rows are drawn from run 2 beside VB, nothing kept, one database. Real u down to the first step: the release plot's rows go (issue 2140: that plot is a step), the Direct Plot is taken back (the viewer as it was after the two deletes, empty), then the step that holds IN and the step that holds IN and OUT come back, on run 2, with no time in a name, nothing kept, one database (with run 1 left loaded they came back on it, with its time); last the empty viewer of before the first plot" \
        [list $rel $seq $io_runs [pcall wviewer::held_traces $key] [ov_ndbs $key]] \
        {{{v(vb) IN OUT} {v(vb) 2 v(in) 2 v(out) 2} 0 1} {v(vb) {} IN {IN OUT} {}} {v(in) 2 v(out) 2} 0 1}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (t) R8: the Signal Browser's list of databases is read again after a
    ## select that gave a database a kept name for the undo history alone, and
    ## after the select back that unloads that copy
    set key [ov33_open ov34t tbov34t]
    ov_oiv_rerun 2.0 7
    ov_finished $key
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    ov34_delete $key v(vb)
    set g [file join $::scratch ov34t picked.raw]
    ov_oiv $g 9.0
    ov34_spy_on
    catch {
        ov_select $key $g tran path
        set first [lindex $::ov_br end]
        set ::ov_br {}
        ov_select $key $::ov_raw tran lastrun
        set second [lindex $::ov_br end]
    }
    ov34_spy_off
    check "OV34 OUT and IN left on run 1, VB of run 2 deleted; Results > Select of a file by its path keeps run 2 for the step that holds VB, and no waveform on screen is pinned by it: the Signal Browser reads its databases again AFTER that copy got its name (two kept copies in the engine at that refresh). The select of the last run again unloads that copy: read again after it went (one kept copy, three databases)" \
        [list [lindex $first 0] [llength [lsearch -all -glob [lindex $first 1] *@held*]] \
              [lindex $second 0] [llength [lsearch -all -glob [lindex $second 1] *@held*]] [llength [lindex $second 1]]] {1 2 1 1 3}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## ===== the second review of the rulings: H2-2 and H2-4 (u) (v), P2-5 (w),
    ## H2-3 (x), H2-1 (y) =====
    ## (u) H2-2: (n) again in a run directory with a space in its name, which a
    ## kept name spells with `_`
    set key [ov33_open {ov34 u} tbov34u]
    pcall ase::saved_save $key gold {} {} 0
    set sraw [ov_saved_raw $key gold]
    ov_oiv_rerun 2.0 7
    ov_finished $key
    ov_key $key <Control-Key-r>
    ov34_delete $key v(in)
    ov34_delete $key v(out)
    set r1 [ov_select $key $sraw tran saved]
    set nsel [ov_ndbs $key]
    set r2 [ov_select $key $::ov_raw tran lastrun]
    set back [ov34_state $key]
    ov_key $key <Key-u>
    ov_key $key <Key-u>
    check "OV34 in a run directory with a space in its name: OUT and IN on run 2, both deleted, Results > Select of the saved run 1 and of the last run again: two databases, the copy of run 2 went. Two real u: IN and OUT are back on run 2 under their plain names, nothing kept (the release compared the path the kept NAME spells, with `_` for the space, with the real path: the copy stayed, three databases, and they came back with run 2's time in their names, kept, on the very result in view)" \
        [list $r1 $nsel $r2 $back [ov34_state $key]] {1 2 1 {{} {} 0 2} {{IN OUT} {v(in) 2 v(out) 2} 0 2}}
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    set dp [ov34_state $key]
    set ::ov_said {}
    ov_key $key <Alt-Shift-Key-P>
    ov_notice_close $key
    check "OV34 ...a Direct Plot of VB then, with no new run: three waveforms of run 2, none with a time in its name, nothing kept, one database; and a real Alt-Shift-P after it adds no version (IN and OUT read as left on an earlier run, and the key drew run 2 beside run 2)" \
        [list $dp [ov34_state $key] [llength [lsearch -all -glob $::ov_said {*added beside*}]]] \
        {{{v(vb) IN OUT} {v(vb) 2 v(in) 2 v(out) 2} 0 1} {{v(vb) IN OUT} {v(vb) 2 v(in) 2 v(out) 2} 0 1} 0}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (v) H2-2: (o) and (t) again in such a directory: OUT and IN left on run 1,
    ## VB of run 2 deleted, a file picked by path and the last run again
    set key [ov33_open {ov34 v} tbov34v]
    ov_oiv_rerun 2.0 7
    ov_finished $key
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    ov34_delete $key v(vb)
    set g [file join $::scratch {ov34 v} picked.raw]
    ov_oiv $g 9.0
    ov34_spy_on
    catch {
        set r1 [ov_select $key $g tran path]
        set first [lindex $::ov_br end]
        set ::ov_br {}
        set r2 [ov_select $key $::ov_raw tran lastrun]
        set second [lindex $::ov_br end]
    }
    ov34_spy_off
    set back [list [ov34_seen $key] [ov_ndbs $key]]
    set n [ov34_u_until $key v(vb)]
    check "OV34 in a run directory with a space in its name: OUT and IN left on run 1 by a Direct Plot of VB after run 2, VB deleted, Results > Select of a file by its path and of the last run again: OUT and IN stay on run 1 and the copy of run 2 went, three databases (four stayed). A real u: VB is back on run 2 under its plain name, the result in view (it came back kept, with run 2's time)" \
        [list $r1 $r2 $back $n [ov_runs_by $key v(vb)] [pcall wviewer::held_traces $key] \
              [lsearch -all -inline -glob [ov_names $key] v(vb)*] [ov_ndbs $key]] \
        {1 1 {{{v(in) 1 v(out) 1} 2 1 1} 3} 1 {v(vb) 2 v(in) 1 v(out) 1} 2 v(vb) 3}
    check "OV34 ...and the Signal Browser read its databases again after the copy of run 2 got its name (two kept copies at that refresh) and again after the select back unloaded it (one kept copy, three databases; in such a directory the copy stayed, so there was nothing to read again)" \
        [list [lindex $first 0] [llength [lsearch -all -glob [lindex $first 1] *@held*]] \
              [lindex $second 0] [llength [lsearch -all -glob [lindex $second 1] *@held*]] [llength [lindex $second 1]]] {1 2 1 1 3}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (w) P2-5: a digital waveform left on a copy of the very digital result a
    ## plot reads again. A digital result of one signal, top.dq, that rises at
    ## `edge` ns, written at `t`; and where top.dq rises in the database its
    ## trace names
    proc ov34_vcd {path edge t} {
        set f [open $path w]
        puts -nonewline $f "\$timescale 1ns \$end\n\$scope module top \$end\n\$var wire 1 ! dq \$end\n\$upscope \$end\n\$enddefinitions \$end\n#0\n0!\n#$edge\n1!\n#10\n0!\n"
        close $f
        file mtime $path $t
    }
    proc ov34_edge {key} {
        set o {}
        foreach G [ov_gs $key] {
            foreach t [dict get $G traces] {
                if {[dict get $t vec] ne {top.dq}} { continue }
                set v ERR
                catch {
                    xschem new_schematic switch [ov_drw $key]
                    set cur [dict get [wviewer::rawinfo_parse [xschem raw info]] cur]
                    xschem raw switch [dict get $t rawfile] [dict get $t sim_type]
                    set v NOEDGE
                    set np [xschem raw points]
                    for {set i 0} {$i < $np} {incr i} {
                        if {[xschem raw value top.dq $i] > 0.5} { set v [format %g [xschem raw value time $i]] ; break }
                    }
                    xschem raw switch {*}$cur
                }
                lappend o $v
            }
        }
        return $o
    }
    ## row A and top.dq of a mixed-signal run of 01:02:10, Auto Plot off
    proc ov34_mixed {sub cell} {
        set key [ov_session $sub $cell {{name A expr v(a) save 1 plot 1}} 1.0]
        file mtime $::ov_raw [clock scan 01:02:10]
        set ::ov34_vcdfile [file join [file dirname $::ov_raw] ${cell}_ase_evt.vcd]
        ov34_vcd $::ov34_vcdfile 5 [clock scan 01:02:10]
        pcall wviewer::open $key
        ov_ready $key
        pcall wviewer::set_plot_mode multi $key
        pcall wviewer::clear_all $key
        pcall ase::ui::plot_outputs $key
        update
        pcall wviewer::plot_signals $key {top.dq} {} append
        update
        pcall ase::ui::set_plot_after_sim $key 0
        return $key
    }
    set key [ov34_mixed ov34w tbov34w]
    set f2 [file join $::scratch ov34w picked.raw]
    ov_tran $f2 10e-9 5.0
    set r1 [ov_select $key $f2 tran path]
    set sel [list [ov_noday [ov_names $key]] [pcall wviewer::held_traces $key]]
    file delete -force $f2
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(b)}
    update
    set dp [list [ov_noday [ov_names $key]] [pcall wviewer::held_traces $key] [ov34_edge $key] [ov_ndbs $key] \
                 [llength [lsearch -all -glob $::ov_said {Direct Plot:*}]]]
    ov_key $key <Alt-Shift-Key-P>
    ov_notice_close $key
    check "OV34 row A and the digital top.dq of a mixed-signal run; Results > Select of a file by its path leaves row A on the run; the file deleted, a Direct Plot of v(b), which reads the run again: row A and top.dq both show the result just read under their plain names, nothing is kept, the run's two databases are loaded and no line says a waveform stays (top.dq was left on a copy of the very digital result just read, with the run's time in its name, a third database stayed, and the CIW said 1 waveform stays on that run and offered the new run, which is that run). A real Alt-Shift-P: the same" \
        [list $r1 $sel $dp [ov_noday [ov_names $key]] [pcall wviewer::held_traces $key] [ov34_edge $key] [ov_ndbs $key]] \
        {1 {{top.dq A@01:02} 1} {{v(b) top.dq A} 0 5e-09 2 0} {v(b) top.dq A} 0 5e-09 2}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    ## ...a NEW run is another matter, also when its digital result has the
    ## size and the second of the one before: the edge moves from 5 ns to 7 ns
    set key [ov34_mixed ov34w2 tbov34w2]
    ov_rerun 2.0 60
    ov34_vcd $::ov34_vcdfile 7 [clock scan 01:02:10]
    ov_finished $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    set dp [list [ov_noday [ov_names $key]] [pcall wviewer::held_traces $key] [ov34_edge $key] [ov_shows $key]]
    ov_key $key <Key-u>
    check "OV34 a second run of that bench finishes, its digital result of the size and the second of the first run's, and a Direct Plot of v(b): row A and top.dq both stay on run 1, each name ending in its time, and top.dq still rises where run 1's did (taken for the digital result just read, top.dq alone went to run 2 beside row A left on run 1). A real u takes v(b) out and leaves both where they are" \
        [list $dp [ov_noday [ov_names $key]] [pcall wviewer::held_traces $key] [ov34_edge $key]] \
        {{{v(b) top.dq@01:02 A@01:02} 2 5e-09 {v(b):2 top.dq:ERR v(a):1}} {top.dq@01:02 A@01:02} 2 5e-09}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (x) H2-3: the history's bound goes by which copy was kept LAST. Run 1 is
    ## saved as `gold`. VB is plotted from gold and deleted twice, once before
    ## runs 3 to 5 and once after them: the second time gold's data is kept
    ## under the name it had the first time, the lowest number of all
    set key [ov33_open ov34x tbov34x]
    file mtime $::ov_raw [clock scan 01:02:10]
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::saved_save $key gold {} {} 0
    set sraw [ov_saved_raw $key gold]
    ov_oiv_rerun 2.0 60
    ov_finished $key
    ov_key $key <Control-Key-r>
    foreach trip {1 2} {
        ov_select $key $sraw tran saved
        pcall wviewer::plot_signals $key [list v(vb)]
        update
        ov34_delete $key v(vb)
        ov_select $key $::ov_raw tran lastrun
        if {$trip == 1} {
            ov_key $key <Control-Key-r>
            foreach i {3 4 5} {
                ov_oiv_rerun $i.0 60
                ov_finished $key
                pcall ase::ui::dp_finish $key {v(vb)}
                update
                ov34_delete $key v(vb)
            }
        }
    }
    ov_oiv_rerun 6.0 60
    ov_finished $key
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    ov34_delete $key v(vb)
    set runs [ov34_dbruns $key]
    set got {}
    foreach i {1 2 3 4 5 6} {
        ov_key $key <Key-u>
        if {$i in {1 3 4 6}} { lappend got [list [lsearch -all -inline -glob [ov_noday [ov_names $key]] v(vb)*] [wviewer::dget [ov_runs_by $key v(vb)] v(vb) {}]] }
    }
    check "OV34 OUT and IN left on run 2; VB plotted from the saved run 1 and deleted, then runs 3 to 5, each with a Direct Plot of VB that is deleted; VB plotted from the saved run 1 and deleted once more; run 6 and a Direct Plot of VB, deleted. The history alone keeps the two results kept last, the saved run 1 and run 5, beside run 2 on screen and run 6 in view. Real u: the VB deleted last is back on run 6; the VB of the saved result on it, named by it; the VB of run 5 on run 5 under its time; the VB of run 4, whose run the bound let go, on the result in view under its plain name (the bound counted by the number in the kept name, and the saved result, kept last but one under the name it had first, went while run 4 stayed: its VB came back plain on run 6)" \
        [list $runs $got] {{1 2 5 6} {{v(vb) 6} {v(vb)@gold 1} {v(vb)@01:06 5} {v(vb) 6}}}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (y) H2-1: a waveform deleted BEFORE a finished run's plot. VB by a Direct
    ## Plot from run 1, deleted; Auto Plot on, Replace; run 2 finishes. No
    ## waveform made by hand is on screen at that plot
    set key [ov33_open ov34y tbov34y]
    file mtime $::ov_raw [clock scan 01:02:10]
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    ov34_delete $key v(vb)
    pcall ase::ui::set_plot_dest $key replace
    pcall ase::ui::set_plot_after_sim $key 1
    ov_oiv_rerun 2.0 60
    ov_finished $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    set fin [ov34_state $key]
    set n [ov34_u_until $key v(vb)]
    set uu [ov34_state $key]
    for {set i 0} {$i < $n} {incr i} { ov_key $key <Key-U> }
    check "OV34 OUT and IN by ASE-L and VB by a Direct Plot, all from run 1; VB deleted; Auto Plot on, Replace; run 2 finishes: OUT and IN show run 2, and run 1 stays loaded for the step that holds VB. Real u until VB is back: it shows run 1, its name ending in run 1's time, beside OUT and IN on run 2 (with no other waveform made by hand on screen the plot kept nothing: VB came back plain, on run 2). As many real U put the screen back" \
        [list $fin $n $uu [ov34_state $key]] \
        {{{IN OUT} {v(in) 2 v(out) 2} 0 2} 2 {{v(vb)@01:02 IN OUT} {v(vb) 1 v(in) 2 v(out) 2} 1 2} {{IN OUT} {v(in) 2 v(out) 2} 0 2}}
    ## ...and after a later Direct Plot, which keeps OUT and IN on run 2
    ov_oiv_rerun 3.0 60
    ov_finished $key
    pcall ase::ui::dp_finish $key {v(in)}
    update
    set dp [ov34_state $key]
    set n [ov34_u_until $key v(vb)]
    check "OV34 ...Auto Plot off, run 3, a Direct Plot of IN: OUT and IN stay on run 2 beside the new IN on run 3, and runs 1 and 2 stay loaded. Real u until VB is back: it shows run 1 under run 1's time (it came back on run 2 under run 2's time, a run it never showed)" \
        [list $dp $n [ov34_state $key]] \
        {{{v(in) IN@01:03 OUT@01:03} {v(in) {3 2} v(out) 2} 2 3} 3 {{v(vb)@01:02 IN@01:03 OUT@01:03} {v(vb) 1 v(in) 2 v(out) 2} 3 3}}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    ## ...in the usual loop, where another waveform made by hand IS on screen
    ## and kept already: VB left on run 1 by run 2's plot; v(in) plotted by hand
    ## from run 2 and deleted; run 3 finishes
    set key [ov33_open ov34y2 tbov34y2]
    file mtime $::ov_raw [clock scan 01:02:10]
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    pcall ase::ui::set_plot_dest $key replace
    pcall ase::ui::set_plot_after_sim $key 1
    ov_oiv_rerun 2.0 60
    ov_finished $key
    update
    pcall wviewer::plot_signals $key [list v(in)]
    update
    set hand [ov_noday [ov_names $key]]
    pcall wviewer::delete_items {} [list [list 0 0]] {} $key
    update
    ov_oiv_rerun 3.0 60
    ov_finished $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    set fin [list [ov_noday [ov_names $key]] [ov34_dbruns $key]]
    set n 0
    while {$n < 4 && [llength [lsearch -all -glob [ov_names $key] v(in)*]] < 1} { ov_key $key <Key-u> ; incr n }
    check "OV34 VB left on run 1 by the plot of run 2 (Auto Plot on, Replace); v(in) plotted by hand from run 2 and deleted; run 3 finishes: VB stays on run 1, and run 2 stays loaded for the step that holds v(in). Real u until v(in) is back: it shows run 2, its name ending in run 2's time, beside VB on run 1 and ASE-L's rows on run 3 (every waveform made by hand on screen was kept already, so the plot kept nothing and pinned no step: v(in) came back plain, on run 3)" \
        [list $hand $fin $n [ov_noday [ov_names $key]] [ov_shows $key v(vb)] [pcall wviewer::held_traces $key]] \
        {{v(in) v(vb)@01:02 IN OUT} {{v(vb)@01:02 IN OUT} {1 2 3}} 2 {v(in)@01:03 v(vb)@01:02 IN OUT} {v(in):2 v(vb):1 v(in):3 v(out):3} 2}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    ## ...and the versions of a waveform, both deleted before the run: OUT from
    ## run 1, run 2 and a real Alt-Shift-P; then run 3 finishes, once under
    ## Append and once under Replace
    foreach dest {append replace} {
        set key [ov_session ov34y$dest tbov34y$dest {{name OUT expr v(out) save 1 plot 1}} {}]
        ov_oiv $::ov_raw 1.0
        file mtime $::ov_raw [clock scan 01:02:10]
        pcall wviewer::open $key
        ov_ready $key
        pcall wviewer::set_plot_mode multi $key
        pcall wviewer::clear_all $key
        pcall ase::ui::plot_outputs $key
        update
        pcall ase::ui::set_plot_after_sim $key 0
        ov_oiv_rerun 2.0 60
        ov_finished $key
        ov_key $key <Alt-Shift-Key-P>
        set gi [ov_gi_of $key v(out)]
        pcall wviewer::delete_items {} [list [list $gi 0] [list $gi 1]] {} $key
        update
        pcall ase::ui::set_plot_dest $key $dest
        pcall ase::ui::set_plot_after_sim $key 1
        ov_oiv_rerun 3.0 60
        ov_finished $key
        update
        pcall ase::ui::set_plot_after_sim $key 0
        set fin [list [ov_noday [ov_names $key]] [ov34_dbruns $key]]
        ov_key $key <Key-u>
        ## (issue 2072: under Append the run's plot is an undo step of its own,
        ## taken off first; the step that holds the versions is the next. Under
        ## Replace that plot replaced nothing and is no step, as before)
        if {$dest eq {append}} { ov_key $key <Key-u> }
        set u1 [list [ov_noday [ov_names $key]] [ov_shows $key v(vb)] [pcall wviewer::held_traces $key]]
        ov_key $key <Key-U>
        if {$dest eq {append}} { ov_key $key <Key-U> }
        check "OV34 OUT from run 1, run 2 and a real Alt-Shift-P (run 2 beside run 1), both versions deleted; Auto Plot on, $dest; run 3 finishes: ASE-L's row is drawn from run 3, and runs 1 and 2 stay loaded for the step that holds the versions. A real u: the version that showed run 2 shows run 2, its name ending in run 2's time, beside the one on run 1 (no version was on screen at that plot, so nothing was kept: it came back drawing run 3 in the second version's shade); a real U puts run 3's row back" \
            [list $fin $u1 [ov_noday [ov_names $key]] [lindex [ov_shows $key v(vb)] 0]] \
            {{OUT {1 2 3}} {{OUT@01:02 OUT@01:03} {{v(out):1 v(out):2:1+40}} 2} OUT v(out):3}
        check "OV34 no background error" $::ov_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    ## ...but not when the load reads the very result in view: both versions
    ## deleted, a saved result selected and the last run again (the window then
    ## holds no record of its last read), and a Direct Plot with no new run
    set key [ov_session ov34y3 tbov34y3 {{name OUT expr v(out) save 1 plot 1}} {}]
    ov_oiv $::ov_raw 1.0
    file mtime $::ov_raw [clock scan 01:02:10]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    pcall ase::saved_save $key gold {} {} 0
    set sraw [ov_saved_raw $key gold]
    ov_oiv_rerun 2.0 60
    ov_finished $key
    ov_key $key <Alt-Shift-Key-P>
    set gi [ov_gi_of $key v(out)]
    pcall wviewer::delete_items {} [list [list $gi 0] [list $gi 1]] {} $key
    update
    ov_select $key $sraw tran saved
    ov_select $key $::ov_raw tran lastrun
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    set dp [list [ov_noday [ov_names $key]] [ov34_dbruns $key]]
    ov_key $key <Key-u>
    ov_key $key <Key-u>
    check "OV34 OUT from run 1, run 2 and a real Alt-Shift-P, both versions deleted; Results > Select of the saved run 1 and of the last run again; a Direct Plot of VB with no new run: VB is drawn from run 2 and nothing is kept for the step that holds the versions, runs 1 and 2 are loaded once each. Two real u: the version that showed run 2 is back under its plain name on run 2, the result in view, beside the one on run 1 (kept for that step, a second copy of run 2 stayed loaded and the version came back with run 2's time in its name on the very result in view)" \
        [list $dp [ov_noday [ov_names $key]] [ov_shows $key v(vb)] [pcall wviewer::held_traces $key] [ov34_dbruns $key]] \
        {{v(vb) {1 2}} {OUT@01:02 OUT} {{v(out):1 v(out):2:1+40}} 1 {1 2}}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    ## ...and nothing is kept for a step the run's plot throws away (the check
    ## of the third round, H3-3). VB is plotted by hand and taken out again
    ## with `u`, so the step that holds it is on the redo side; the plot of a
    ## finished run under Replace takes a step of its own, which drops that side
    set key [ov33_open ov34y4 tbov34y4]
    file mtime $::ov_raw [clock scan 01:02:10]
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::ui::set_plot_dest $key replace
    pcall ase::ui::set_plot_after_sim $key 1
    pcall wviewer::plot_signals $key [list v(vb)]
    update
    set hand [list [ov_noday [ov_names $key]] [pcall wviewer::history_depth $key]]
    ov_key $key <Key-u>
    set undone [list [ov_noday [ov_names $key]] [pcall wviewer::history_depth $key]]
    ov_oiv_rerun 2.0 60
    ov_finished $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    check "OV34 OUT and IN by ASE-L from run 1; VB plotted by hand in the viewer and taken out with a real u (one step to redo); Auto Plot on, Replace; run 2 finishes: OUT and IN show run 2, the step to redo is gone, and one database is loaded, with no kept copy on record and none loaded that neither a waveform nor a step names; the Signal Browser lists the result alone (run 1 stayed loaded under a kept name for the step the plot threw away, and the Signal Browser listed it by its time)" \
        [list $hand $undone [ov34_state $key] [pcall wviewer::history_depth $key] [ov34_nrecs $key] [ov34_unnamed $key] [ov34_labels $key]] \
        {{{v(vb) IN OUT} {2 0}} {{IN OUT} {1 1}} {{IN OUT} {v(in) 2 v(out) 2} 0 1} {2 0} 0 {} {{tbov34y4_ase.raw (tran)}}}
    ## (issue 2140: every count of undo steps in this row and the next is one
    ## more than before it: the fixture's first plot, the plot button into the
    ## viewer emptied by Clear All, is a step of its own now)
    ## the next gestures: U, u; then VB plotted by hand again and DELETED, which
    ## leaves its step on the undo side, and run 3
    ov_key $key <Shift-Key-U>
    set uu [list [pcall wviewer::history_depth $key]]
    ov_key $key <Key-u>
    lappend uu [pcall wviewer::history_depth $key] [ov34_state $key] [ov34_nrecs $key]
    pcall wviewer::plot_signals $key [list v(vb)]
    update
    ov34_delete $key v(vb)
    pcall ase::ui::set_plot_after_sim $key 1
    ov_oiv_rerun 3.0 60
    ov_finished $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    set fin [list [ov34_state $key] [ov34_nrecs $key] [ov34_unnamed $key]]
    set n [ov34_u_until $key v(vb)]
    check "OV34 ...a real U finds no step to redo, and a real u takes the run's plot back: still one database and no kept copy on record. VB plotted by hand again and deleted this time (its step can still be reached by u), run 3 finishes: run 2 stays loaded for that step, one kept copy, which a step names. Real u until VB is back: it shows run 2, its name ending in run 2's time, beside OUT and IN on run 3" \
        [list $uu $fin $n [ov34_state $key]] \
        {{{2 0} {1 1} {{IN OUT} {v(in) 2 v(out) 2} 0 1} 0} {{{IN OUT} {v(in) 3 v(out) 3} 0 2} 1 {}} 2 {{v(vb)@01:03 IN OUT} {v(vb) 2 v(in) 3 v(out) 3} 1 2}}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    ## ...but only where the run's plot does take a step (the review of the
    ## driver's repairs, R4-5). An EMPTY viewer: VB by a Direct Plot from run 1,
    ## taken out with a real `u`, so the step that holds it is on the redo
    ## side. No trace of ASE-L's is on screen, so the plot of run 2 under
    ## Replace has nothing to take out and takes no undo point: the redo side
    ## stands, and run 1 has to stay loaded for the step a `U` still reaches.
    ## (With a row of ASE-L's on screen the plot takes its point and one
    ## database is loaded: the rows just above)
    set key [ov_session ov34y5 tbov34y5 {{name OUT expr v(out) save 1 plot 1} {name IN expr v(in) save 1 plot 1}} {}]
    ov_oiv $::ov_raw 1.0
    file mtime $::ov_raw [clock scan 01:02:10]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    set hand [list [ov34_state $key] [pcall wviewer::history_depth $key]]
    ov_key $key <Key-u>
    set undone [list [ov_noday [ov_names $key]] [pcall wviewer::history_depth $key]]
    pcall ase::ui::set_plot_dest $key replace
    pcall ase::ui::set_plot_after_sim $key 1
    ov_oiv_rerun 2.0 60
    ov_finished $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    set fin [list [ov34_state $key] [pcall wviewer::history_depth $key] [ov34_dbruns $key]]
    ov_key $key <Shift-Key-U>
    set redone [list [ov34_state $key] [pcall wviewer::history_depth $key]]
    ov_key $key <Key-u>
    check "OV34 an empty viewer; VB by a Direct Plot from run 1, taken out with a real u (one step to redo); Auto Plot on, Replace; run 2 finishes and its plot draws OUT and IN from run 2: it took no undo point, so the step to redo stands, and run 1 stays loaded for it. A real U: VB is back on run 1, its name ending in run 1's time (nothing was kept for the redo side: one database, and VB came back under its plain name drawing run 2). A real u after it puts OUT and IN back, on run 2" \
        [list $hand $undone $fin $redone [ov34_state $key] [pcall wviewer::history_depth $key]] \
        {{{v(vb) {v(vb) 1} 0 1} {1 0}} {{} {0 1}} {{{IN OUT} {v(in) 2 v(out) 2} 0 2} {0 1} {1 2}} {{v(vb)@01:02 {v(vb) 1} 1 2} {1 0}} {{IN OUT} {v(in) 2 v(out) 2} 0 2} {0 1}}
    check "OV34 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (z) the sibling door of (u): Alt-Shift-P's own test for "kept on the very
    ## data now loaded" (wviewer::ovl_member), in a run directory with a space
    ## in its name. OUT and IN are left on run 1 by a select of a file by its
    ## path; the file goes, so the key reads the last run: the very result they
    ## are kept on. The plain directory is the control
    foreach sub {ov34z {ov34 z}} {
        set key [ov33_open $sub tbov34z]
        file mtime $::ov_raw [clock scan 01:02:10]
        pcall ase::ui::plot_outputs $key
        update
        set g [file join $::scratch "picked34z[string length $sub].raw"]
        ov_oiv $g 9.0
        file mtime $g [clock scan 01:20:00]
        set r1 [ov_select $key $g tran path]
        set sel [list [ov_noday [ov_names $key]] [pcall wviewer::held_traces $key] [ov_ndbs $key]]
        file delete $g
        set ::ov_said {}
        ov_key $key <Alt-Shift-Key-P>
        check "OV34 run directory `$sub`: OUT and IN left on run 1 by Results > Select of a file by its path, the file deleted, a real Alt-Shift-P: the key reads the last run, which IS the data they are kept on, so they show it under their plain names, nothing kept and nothing added beside them (in a directory with a space the path the kept NAME spells, with `_`, was compared: run 1 was drawn beside run 1, `2 traces added`)" \
            [list $r1 $sel [ov_noday [ov_names $key]] [ov_runs_by $key v(vb)] [pcall wviewer::held_traces $key] [ov_ndbs $key] \
                  [llength [lsearch -all -glob $::ov_said {*no waveform had an earlier version*}]] [llength [lsearch -all -glob $::ov_said {*traces added*}]]] \
            {1 {{IN@01:02 OUT@01:02} 2 2} {IN OUT} {v(in) 1 v(out) 1} 0 2 1 0}
        check "OV34 no background error" $::ov_bg {}
        ov_notice_close $key
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }

    ## (z) once more, for the label a kept database is listed under (the check
    ## of the third round, X3-6): it asked the path the kept NAME spells
    ## whether that is a saved result. Run 1 is saved as `golden`; run 2; the
    ## saved result is selected and a real Ctrl-R brings OUT and IN to it; the
    ## last run is selected again, which leaves them on the saved result. The
    ## plain directory is the control
    set got {}
    foreach sub {ov34zl {ov34 zl}} {
        set key [ov33_open $sub tbov34zl]
        file mtime $::ov_raw [clock scan 01:02:10]
        pcall ase::ui::plot_outputs $key
        update
        pcall ase::saved_save $key golden {} {} 0
        set sraw [ov_saved_raw $key golden]
        ov_oiv_rerun 2.0 60
        ov_finished $key
        set r1 [ov_select $key $sraw tran saved]
        ov_key $key <Control-Key-r>
        set r2 [ov_select $key $::ov_raw tran lastrun]
        set kept {}
        foreach G [ov_gs $key] { foreach t [dict get $G traces] { if {[dict exists $t rawfile]} { lappend kept [pcall wviewer::db_label [dict get $t rawfile] [dict get $t sim_type]] } } }
        lappend got [list [expr {$sraw ne {}}] $r1 $r2 [ov_noday [ov_names $key]] [ov_runs_by $key v(vb)] [pcall wviewer::held_traces $key] \
                          [ov34_labels $key] [lsort -unique $kept]]
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    set want {1 1 1 {IN@golden OUT@golden} {v(in) 1 v(out) 1} 2 {{tbov34zl_ase.raw (tran)} {golden (tran)}} {{golden (tran)}}}
    check "OV34 OUT and IN left on a saved result by Results > Select of the last run, in a plain run directory and in one with a space in its name: the legend names end in the saved result's name, and the database they are kept on is listed under that name too, in the Signal Browser's list and as the label of the database each waveform names (in the directory with a space it was listed as the session's results file of 01:02:10, while the legend said `golden`)" \
        $got [list $want $want]
    ## ...and the two still say one name when the saved result has gone from
    ## the disk since (the review of the driver's repairs, R4-7). The legend
    ## reads the name the copy was kept under; the label asked the disk whether
    ## the copy's path is a saved result's, and with the folder removed it fell
    ## back to the session's file and a time. Run 1 is saved as `golden`; run
    ## 2; the saved result is selected and the last run again, which leaves OUT
    ## and IN on the saved result; its folder is removed, and the strips are
    ## drawn again
    set got {}
    foreach sub {ov34zg {ov34 zg}} {
        set key [ov33_open $sub tbov34zg]
        file mtime $::ov_raw [clock scan 01:02:10]
        pcall ase::ui::plot_outputs $key
        update
        pcall ase::saved_save $key golden {} {} 0
        set sraw [ov_saved_raw $key golden]
        set sdir [file dirname $sraw]
        ov_oiv_rerun 2.0 60
        ov_finished $key
        set r1 [ov_select $key $sraw tran saved]
        set r2 [ov_select $key $::ov_raw tran lastrun]
        set there [list [ov_noday [ov_names $key]] [ov34_labels $key]]
        if {$sraw ne {} && [string first $::scratch $sdir] == 0} { file delete -force $sdir }
        pcall wviewer::regenerate $key [wviewer::live_axes $key]
        update
        set kept {}
        foreach G [ov_gs $key] { foreach t [dict get $G traces] { if {[dict exists $t rawfile]} { lappend kept [pcall wviewer::db_label [dict get $t rawfile] [dict get $t sim_type]] } } }
        lappend got [list [expr {$sraw ne {}}] $r1 $r2 $there [file exists $sdir] [ov_noday [ov_names $key]] [ov_runs_by $key v(vb)] [pcall wviewer::held_traces $key] \
                          [ov34_labels $key] [lsort -unique $kept]]
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    set want {1 1 1 {{IN@golden OUT@golden} {{tbov34zg_ase.raw (tran)} {golden (tran)}}} 0 {IN@golden OUT@golden} {v(in) 1 v(out) 1} 2 {{tbov34zg_ase.raw (tran)} {golden (tran)}} {{golden (tran)}}}
    check "OV34 OUT and IN left on a saved result, in a plain run directory and in one with a space in its name; the saved result's folder is then removed from the disk and the strips are drawn again: the waveforms still show its data, the legend names still end in the saved result's name, and the database is still listed under that name, in the Signal Browser's list and as the label of the database each waveform names (with the folder gone the label read the session's results file of 01:02:10, beside a legend that said `golden`)" \
        $got [list $want $want]
    check "OV34 no background error" $::ov_bg {}
}

# =============================================================================
# OV35 -- THE ENDING OF A LEGEND NAME, ON THE STRIPS (the user's ruling on
# issue 1780: no seconds unless two kept data sets on screen would read the
# same or `wviewer_legend_seconds` asks for them; a file loaded by hand says
# its file name). Every run is pinned to a time of day, counted from 01:02:10.
# =============================================================================
## the names a sentence would use for the data strip 0's kept traces show
## (wviewer::held_kind_text), as `kind@ending`
proc ov35_said {key} {
    set out {}
    foreach t [wviewer::dget [lindex [ov_gs $key] 0] traces {}] {
        if {[dict exists $t rawfile]} { lappend out [join [pcall wviewer::held_kind_text [dict get $t rawfile]] @] }
    }
    return $out
}
group OV35 {
    set t0 [clock scan 01:02:10]
    ## --- the session's own runs
    set key [ov_session ov35 tbov35 {{name A expr v(a) save 1 plot 1}} 1.0]
    file mtime $::ov_raw $t0
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    check "OV35 fixture: row A plotted from the run written at 01:02:10; the next run is written at 01:02:17 and plots nothing" \
        [list [ov_rerun 2.0 7] [pcall ase::ui::auto_plot_idle $key] [ov_shows $key] [ov_names $key]] {1 {} v(a):1 A}
    ov_key $key <Alt-Shift-Key-P>
    set one [ov_noday [ov_names $key]]
    check "OV35 Alt-Shift-P: one earlier run on screen, and its name ends in hours and minutes with no seconds" $one {A@01:02 A}
    ov_rerun 3.0 7
    ov_key $key <Alt-Shift-Key-P>
    set nm [ov_names $key]
    check "OV35 a run later and the key again: a second earlier run of the same minute is on screen, so the name that read `A@01:02` gains its seconds and the new one has them" \
        [list $one [ov_noday $nm]] {{A@01:02 A} {A@01:02:10 A@01:02:17 A}}
    pcall wviewer::delete_dialog $key
    update
    set dl {}
    catch {set dl [[wviewer::window_for $key].wvdel.items get 0 end]}
    catch {destroy [wviewer::window_for $key].wvdel}
    check "OV35 ...the cursor read-out and the rows of the Delete dialog name them the same way" \
        [list [lmap e [pcall wviewer::readout_entries [ov_gs $key]] {lindex $e 1}] \
              [lmap r [lsearch -all -inline -glob $dl {graph 0: *}] {lindex [split [string range $r 9 end] { }] 0}]] [list $nm $nm]
    check "OV35 ...and a sentence that names the data of the two gets the kind `when` and the endings of the legend" \
        [ov_noday [ov35_said $key]] {when@01:02:10 when@01:02:17}
    pcall wviewer::delete_items {} {{0 1}} {} $key
    update
    check "OV35 fixture: the second of them is deleted, and its data stays on record for the undo history" \
        [list [ov_shows $key] [expr {[dict size $::wviewer::held($key)] >= 2}]] {{{v(a):1 v(a):3:2-35}} 1}
    set left [ov_noday [ov_names $key]]
    check "OV35 ...the one left on screen drops its seconds: data no trace shows does not count" $left {A@01:02 A}
    ov_key $key <Key-u>
    check "OV35 a real u brings the deleted version back, and the name that had dropped its seconds has them again" \
        [list $left [ov_noday [ov_names $key]]] {{A@01:02 A} {A@01:02:10 A@01:02:17 A}}
    ov_key $key <Control-Key-r>
    ov_rerun 4.0 60
    ov_key $key <Alt-Shift-Key-P>
    ov_rerun 5.0 7
    ov_key $key <Alt-Shift-Key-P>
    check "OV35 Ctrl-R (everything on the run of 01:02:24), a run a minute later, the key, another run, the key: two earlier runs of different minutes are on screen and neither name has seconds" \
        [list [ov_shows $key] [ov_noday [ov_names $key]]] {{{v(a):3 v(a):4:1+40 v(a):5:2-35}} {A@01:02 A@01:03 A}}
    set ::wviewer_legend_seconds 1
    ov_key $key <Control-Key-g>
    set on [ov_noday [ov_names $key]]
    set ::wviewer_legend_seconds 0
    ov_key $key <Control-Key-g>
    check "OV35 with `wviewer_legend_seconds 1`, at the next redraw (a real Ctrl-G, which hides the grid) both carry their seconds; with the setting off again they are gone at the one after" \
        [list $on [ov_noday [ov_names $key]]] {{A@01:02:24 A@01:03:24 A} {A@01:02 A@01:03 A}}
    check "OV35 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## --- a file loaded by hand in a session that has no result of its own
    set tok [ov_session ov35g tbov35g {} {}]
    set f [file join $::scratch ov35g f12foo.raw]
    ov_tran $f 10e-9 1.0
    file mtime $f $t0
    pcall wviewer::open $tok
    ov_ready $tok
    check "OV35 fixture: a session with no result; f12foo.raw, written at 01:02:10, read through the viewer's Location bar and v(b) plotted from it" \
        [list [pcall ase::last_rawfile $tok] [pcall wviewer::rawbar_load $tok $f] [pcall wviewer::add_trace $tok 0 v(b)]] {{} 1 {}}
    update
    ov_tran $f 10e-9 4.0
    file mtime $f [expr {$t0 + 7}]
    ov_key $tok <Alt-Shift-Key-P>
    check "OV35 the file written again and Alt-Shift-P: the earlier state's name ends in the file's name and, as the state in view is that same file, in its time after it" \
        [list [ov_shows $tok] [ov_noday [ov_names $tok]]] {{{v(b):1 v(b):4:1+40}} {v(b)@f12foo_01:02 v(b)}}
    ov_tran $f 10e-9 5.0
    file mtime $f [expr {$t0 + 14}]
    ov_key $tok <Alt-Shift-Key-P>
    check "OV35 written once more and the key again: two kept states of the one file are on screen, and each adds its time to the file's name" \
        [list [ov_shows $tok] [ov_noday [ov_names $tok]]] \
        {{{v(b):1 v(b):4:1+40 v(b):5:2-35}} {v(b)@f12foo_01:02:10 v(b)@f12foo_01:02:17 v(b)}}
    check "OV35 ...and a sentence that names them gets the kind `file` and the same endings" \
        [ov_noday [ov35_said $tok]] {file@f12foo_01:02:10 file@f12foo_01:02:17}
    check "OV35 no background error" $::ov_bg {}
    catch {wviewer::close $tok}
    catch {ase::session_close $tok}

    ## --- a file loaded by hand beside the session's own run, written in the
    ## same second: the two used to read alike
    set key [ov_session ov35s tbov35s {{name A expr v(a) save 1 plot 1}} 1.0]
    file mtime $::ov_raw $t0
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    set g [file join $::scratch ov35s "side file.raw"]
    ov_tran $g 10e-9 9.0
    file mtime $g $t0
    set r [pcall wviewer::rawbar_load $key $g]
    pcall wviewer::add_graph $key
    set e [pcall wviewer::add_trace $key [expr {[llength [ov_gs $key]] - 1}] v(b)]
    update
    check "OV35 fixture: row A from the session's run of 01:02:10; `side file.raw`, written in the same second, read through the Location bar and v(b) plotted from it by hand" \
        [list $r $e [ov_shows $key]] {1 {} {v(a):9 v(b):9}}
    ov_rerun 2.0 7
    ov_finished $key
    pcall ase::ui::auto_plot_idle $key
    update
    set nm [ov_names $key]
    check "OV35 a finished run under Replace: ASE-L's row follows it, and the hand trace, left on the file it was plotted from, ends in that file's name with `_` for the blank (it ended in 01:02:10, which is the time of the session's own run too)" \
        [list [ov_shows $key] $nm] {{v(a):2 v(b):9} {A v(b)@side_file}}
    check "OV35 ...in the cursor read-out as in the legend (the read-out's names are the legend's, whatever the ending)" \
        [lmap e [pcall wviewer::readout_entries [ov_gs $key]] {lindex $e 1}] $nm
    check "OV35 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## --- which file is the session's own is asked of the file, not of its
    ## directory: a file picked by path in the session's run directory
    set key [ov_session ov35p tbov35p {{name A expr v(a) save 1 plot 1}} 1.0]
    file mtime $::ov_raw $t0
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    set g [file join $::scratch ov35p f12foo.raw]
    ov_tran $g 10e-9 9.0
    file mtime $g [expr {$t0 + 3}]
    check "OV35 fixture: a hand trace of v(b) and row A on the session's run, written at 01:02:10" [ov_shows $key] {v(b):1 v(a):1}
    check "OV35 Results > Select of f12foo.raw by its path, a file in the session's own run directory: the waveforms stay on the session's run, and their names end in its time" \
        [list [ov_select $key $g tran path] [ov_shows $key] [ov_noday [ov_names $key]]] {1 {v(b):1 v(a):1} {v(b)@01:02 A@01:02}}
    ov_key $key <Control-Key-r>
    check "OV35 fixture: Ctrl-R brings the picked file to every waveform" [list [ov_shows $key] [ov_names $key]] {{v(b):9 v(a):9} {v(b) A}}
    ov_rerun 2.0 7
    ov_finished $key
    pcall ase::ui::auto_plot_idle $key
    update
    check "OV35 a finished run under Replace: ASE-L's row follows it, and the hand trace, left on the picked file, ends in that file's name though the file lies in the run directory" \
        [list [ov_shows $key] [ov_names $key]] {{v(b):9 v(a):2} {v(b)@f12foo A}}
    check "OV35 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

# =============================================================================
# OV38 -- THE ENDING OF A LEGEND NAME: THE ROWS OF THE REVIEW OF THE RULINGS
# (issue 1780). What a kept waveform is named by when the session's results
# file is off disk at the keep; an earlier state of a file while its later
# state is the result in view; one mixed-signal run, whose two files are
# written a moment apart; the heading of the right-button menu; file names
# with `~` and with an ending that is no results extension; two sessions on
# one results file; ruling G through Results > Select; two kept runs of one
# minute in two tabs. Every run is pinned to a time of day, counted from
# 01:02:10, and no row asks the clock which of two files is the newer.
# =============================================================================
## the lines the CIW got since `::ov_said` was emptied that match `pat`, with
## the day taken out of a time, as ov_noday does for a legend name
proc ov38_said {pat} {
    lmap l [lsearch -all -inline -glob $::ov_said $pat] {
        regsub -all {( of |_)[A-Z][a-z][a-z][0-9][0-9]_([0-9][0-9]:[0-9][0-9])} $l {\1\2}
    }
}
## what a sentence would call the data of every kept trace of the window, as
## `kind@ending` (wviewer::held_kind_text), strip after strip
proc ov38_kinds {key} {
    set out {}
    foreach G [ov_gs $key] {
        foreach t [wviewer::dget $G traces {}] {
            if {[dict exists $t rawfile]} { lappend out [join [pcall wviewer::held_kind_text [dict get $t rawfile]] @] }
        }
    }
    return [ov_noday $out]
}
## a digital result of one signal, top.dq, written at `t`
proc ov38_vcd {path t} {
    set f [open $path w]
    puts -nonewline $f "\$timescale 1ns \$end\n\$scope module top \$end\n\$var wire 1 ! dq \$end\n\$upscope \$end\n\$enddefinitions \$end\n#0\n0!\n#5\n1!\n#10\n0!\n"
    close $f
    file mtime $path $t
}
## a session whose run wrote its results file at `traw` and its digital result
## at `tvcd`: row A plotted, top.dq added by hand in a strip of its own
proc ov38_mixed {sub cell traw tvcd} {
    set key [ov_session $sub $cell {{name A expr v(a) save 1 plot 1}} 1.0 {} 1]
    file mtime $::ov_raw $traw
    set ::ov38_vcdfile [file join [file dirname $::ov_raw] ${cell}_ase_evt.vcd]
    ov38_vcd $::ov38_vcdfile $tvcd
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    pcall wviewer::add_graph $key
    pcall wviewer::add_trace $key [expr {[llength [ov_gs $key]] - 1}] top.dq
    update
    return $key
}
## the heading of the right-button menu on trace `ti` of strip `gi`
proc ov38_heading {key gi ti} {
    set m [pcall wviewer::trace_menu_build $key $gi $ti]
    set l NOMENU
    catch {set l [$m entrycget 0 -label]}
    catch {wviewer::trace_menu_unpost $key}
    return $l
}
set ::ov38_tail {In the viewer, Alt-Shift-P draws the new run beside them and Ctrl-R moves them to it.}
group OV38 {
    set t0 [clock scan 01:02:10]

    ## (a) N1: the session's own run, kept through Results > Select while the
    ## session's results file is off disk. A launch deletes that file
    ## (ase::run_deck) and a run that fails writes none
    set key [ov_session ov38a tbov38a {{name A expr v(a) save 1 plot 1}} 1.0 {} 1]
    file mtime $::ov_raw $t0
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    pcall ase::ui::set_plot_after_sim $key 0
    pcall ase::saved_save $key gold {} {} 0
    set sraw [ov_saved_raw $key gold]
    ov_rerun 2.0 7 1
    ov_key $key <Control-Key-r>
    set on2 [list [ov_shows $key] [ov_names $key]]
    file delete $::ov_raw
    check "OV38 fixture: v(b) by hand and row A on the session's run of 01:02:17, a result saved before it, and the session's results file deleted as a launch deletes it: the session has no results file on disk and still says where it writes one" \
        [list $on2 [expr {$sraw ne {}}] [pcall ase::live_rawfile $key] [expr {[pcall ase::live_rawpath $key] eq $::ov_raw}]] \
        {{{v(b):2 v(a):2} {v(b) A}} 1 {} 1}
    set r [ov_select $key $sraw tran saved]
    pcall wviewer::delete_dialog $key
    update
    set dl {}
    catch {set dl [[wviewer::window_for $key].wvdel.items get 0 end]}
    catch {destroy [wviewer::window_for $key].wvdel}
    check "OV38 Results > Select of the saved result while that file is off disk: the waveforms stay on the session's run and are named by its time, in the legend, in a sentence and in the Delete dialog, not as a file loaded by hand" \
        [list $r [ov_shows $key] [ov_noday [ov_names $key]] [ov38_kinds $key] \
              [ov_noday [lmap l [lsearch -all -inline -glob $dl {graph ?: *}] {lindex [split [string range $l 9 end] { }] 0}]]] \
        {1 {v(b):2 v(a):2} {v(b)@01:02 A@01:02} {when@01:02 when@01:02} {v(b)@01:02 A@01:02}}
    ## the run that was launched finishes: the file is back, written at 01:05:10
    ov_tran $::ov_raw 10e-9 5.0 41 1
    file mtime $::ov_raw [expr {$t0 + 180}]
    set r [ov_select $key $::ov_raw tran lastrun]
    check "OV38 ...the file is back (the run of 01:05:10) and the last run is selected again: they still show the run of 01:02:17 under its time" \
        [list $r [ov_shows $key] [ov_noday [ov_names $key]]] {1 {v(b):2 v(a):2} {v(b)@01:02 A@01:02}}
    ov_rerun 6.0 60 1
    ov_finished $key
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(c)}
    update
    check "OV38 ...and one more run and a Direct Plot of v(c): the CIW says they stay on the run of 01:02, and the legend says the same" \
        [list [ov38_said {Direct Plot:*}] [lsort [ov_noday [ov_names $key]]]] \
        [list [list "Direct Plot: 2 waveforms stay on the run of 01:02. $::ov38_tail"] {A@01:02 v(b)@01:02 v(c)}]
    check "OV38 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (b) N1, the digital half: the run's digital result is off disk at the
    ## keep (the next run's analog half wrote its file, its digital half none)
    set key [ov38_mixed ov38b tbov38b $t0 $t0]
    file delete $::ov38_vcdfile
    ov_rerun 2.0 1200 1
    ov_finished $key
    pcall ase::ui::auto_plot_idle $key
    update
    check "OV38 a mixed-signal run of 01:02:10, top.dq by hand; the next run writes its results file and no digital result, and is plotted under Replace: row A follows, and top.dq, left on the digital result of the run before, is named by that run's time, not by the file's name" \
        [list [pcall ase::last_vcdfiles $key] [ov_noday [ov_names $key]] [ov38_kinds $key]] {{} {A top.dq@01:02} when@01:02}
    check "OV38 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (c) N3: one run is one run. Its results file is written at 01:02:59 and
    ## its digital result at 01:03:00, a second later and in the next minute
    set key [ov38_mixed ov38c tbov38c [expr {$t0 + 49}] [expr {$t0 + 50}]]
    ov_rerun 2.0 1200 1
    ov38_vcd $::ov38_vcdfile [expr {$t0 + 50 + 1200}]
    ov_finished $key
    pcall ase::ui::auto_plot_idle $key
    update
    check "OV38 one run whose results file was written at 01:02:59 and whose digital result at 01:03:00; top.dq by hand; the next run plotted under Replace: top.dq is left on the run of 01:02, the time of the run's results file (no results file is kept at that plot: row A follows the new run)" \
        [list [ov_noday [ov_names $key]] [ov38_kinds $key]] {{A top.dq@01:02} when@01:02}
    ## the same with a waveform of the results file kept at the same plot
    pcall ase::ui::dp_finish $key {v(b)}
    update
    ov_rerun 3.0 1200 1
    ov38_vcd $::ov38_vcdfile [expr {$t0 + 50 + 2400}]
    ov_finished $key
    pcall ase::ui::auto_plot_idle $key
    update
    check "OV38 ...v(b) added by hand from that next run (01:22:59, its digital result 01:23:00), a third run plotted under Replace: v(b) is left on the run of 01:22 and top.dq stays on the run of 01:02" \
        [list [lmap v {v(a) v(b)} {dict get [ov_runs_by $key v(b)] $v}] [lsort [ov_noday [ov_names $key]]]] {{3 2} {A top.dq@01:02 v(b)@01:22}}
    check "OV38 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (d) R2 and W10: two earlier runs on screen, each with an analog and a
    ## digital waveform. Run 1: 01:02:59 and 01:03:00. Run 2: 01:07:10 and
    ## 01:07:12. Run 3 is read by a Direct Plot
    set key [ov38_mixed ov38d tbov38d [expr {$t0 + 49}] [expr {$t0 + 50}]]
    pcall ase::ui::set_plot_after_sim $key 0
    ov_rerun 2.0 251 1
    ov38_vcd $::ov38_vcdfile [expr {$t0 + 302}]
    ov_finished $key
    ov_key $key <Alt-Shift-Key-P>
    check "OV38 a mixed-signal run (01:02:59, its digital result 01:03:00), the next run (01:07:10 and 01:07:12) and Alt-Shift-P: the analog and the digital waveform left on the first run read the same hours and minutes, with no seconds" \
        [ov_noday [ov_names $key]] {A@01:02 A top.dq@01:02 top.dq}
    ov_rerun 3.0 900 1
    ov38_vcd $::ov38_vcdfile [expr {$t0 + 302 + 900}]
    ov_finished $key
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(b)}
    update
    check "OV38 ...a third run and a Direct Plot of v(b): two earlier runs are on screen, each read the same by its analog and its digital waveform, and the CIW names two runs, each once" \
        [list [lsort [ov_noday [ov_names $key]]] [ov38_said {Direct Plot:*}]] \
        [list {A@01:02 A@01:07 top.dq@01:02 top.dq@01:07 v(b)} \
              [list "Direct Plot: 2 waveforms stay on the run of 01:02 and the run of 01:07. $::ov38_tail"]]
    check "OV38 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (e) N4: the right-button menu on a waveform is headed by the legend name
    ## of the version under the pointer
    set key [ov_session ov38e tbov38e {{name A expr v(a) save 1 plot 1}} 1.0]
    file mtime $::ov_raw $t0
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    ov_rerun 2.0 7
    ov_key $key <Alt-Shift-Key-P>
    ov_rerun 3.0 7
    ov_key $key <Alt-Shift-Key-P>
    set nm [ov_names $key]
    check "OV38 three versions of A in one strip (the runs of 01:02:10, 01:02:17 and the one in view): the right-button menu on each is headed by that version's legend name, ending included" \
        [list [ov_noday $nm] [lmap ti {0 1 2} {ov38_heading $key 0 $ti}]] [list {A@01:02:10 A@01:02:17 A} $nm]
    ## the menu's own Delete Trace, on the second version
    set m [pcall wviewer::trace_menu_build $key 0 1]
    set inv [pcall $m invoke {Delete Trace}]
    catch {wviewer::trace_menu_unpost $key}
    update
    set nm [ov_names $key]
    check "OV38 ...Delete Trace under the heading `A@01:02:17` takes that version out; the one left on an earlier run then reads without seconds, in the legend and in the menu's heading" \
        [list $inv [ov_shows $key] [ov_noday $nm] [lmap ti {0 1} {ov38_heading $key 0 $ti}]] \
        [list 1 {{v(a):1 v(a):3:2-35}} {A@01:02 A} $nm]
    check "OV38 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (f) N2: an earlier state of a file picked by path, left on screen while
    ## the file as it was written later is the result in view
    set key [ov_session ov38f tbov38f {{name A expr v(a) save 1 plot 1}} 1.0]
    file mtime $::ov_raw $t0
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    set g [file join $::scratch ov38f f12foo.raw]
    ov_tran $g 10e-9 9.0
    file mtime $g [expr {$t0 + 3}]
    set r [ov_select $key $g tran path]
    pcall ase::ui::plot_outputs $key
    update
    set on [list $r [ov_cur $key] [ov_shows $key] [ov_names $key]]
    ov_tran $g 10e-9 7.0
    file mtime $g [expr {$t0 + 3603}]
    ov_key $key <Alt-Shift-Key-P>
    check "OV38 f12foo.raw (written at 01:02:13) picked by path and plotted with the plot button, the file written again an hour later, Alt-Shift-P: the earlier state says the file's name and its time, beside the plain name of the state in view" \
        [list $on [ov_cur $key] [ov_shows $key] [ov_noday [ov_names $key]] [ov38_kinds $key]] \
        {{1 {f12foo.raw tran} v(a):9 A} {f12foo.raw tran} {{v(a):9 v(a):7:1+40}} {A@f12foo_01:02 A} file@f12foo_01:02}
    set ::wviewer_legend_seconds 1
    ov_key $key <Control-Key-g>
    set on [ov_noday [ov_names $key]]
    set ::wviewer_legend_seconds 0
    ov_key $key <Control-Key-g>
    check "OV38 ...with `wviewer_legend_seconds 1`, at the next redraw, that time has its seconds; with the setting off again they are gone" \
        [list $on [ov_noday [ov_names $key]]] {{A@f12foo_01:02:13 A} {A@f12foo_01:02 A}}
    ## the question behind it, asked from the design window: the viewer's
    ## context is borrowed and given back
    set rec [dict get $::wviewer::held($key) [dict get [lindex [dict get [lindex [ov_gs $key] 0] traces] 0] rawfile]]
    catch {xschem new_schematic switch .drw}
    set ctx [xschem get current_win_path]
    check "OV38 ...asked from the design window (wviewer::held_in_view): the result in view is that file in another state than the kept one; not for a record of the very state in view, of another file, or of a token with no window; a sentence spells the name as the legend does; and the design window's context is the current one afterwards" \
        [list [expr {$ctx ne [ov_drw $key]}] [pcall wviewer::held_in_view $key $rec] \
              [pcall wviewer::held_in_view $key [dict replace $rec when [expr {$t0 + 3603}]]] \
              [pcall wviewer::held_in_view $key [dict replace $rec path [file join $::scratch ov38f other.raw]]] \
              [pcall wviewer::held_in_view ov_no_window $rec] [ov38_kinds $key] \
              [expr {[xschem get current_win_path] eq $ctx}]] \
        {1 1 0 0 0 file@f12foo_01:02 1}
    set r [ov_select $key $::ov_raw tran lastrun]
    check "OV38 ...Results > Select of the last run: both versions stay where they are, two kept states of the one file, and each says its time" \
        [list $r [ov_cur $key] [ov_shows $key] [ov_noday [ov_names $key]]] \
        {1 {tbov38f_ase.raw tran} {{v(a):9 v(a):7:1+40}} {A@f12foo_01:02 A@f12foo_02:02}}
    check "OV38 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (g) N5: a file whose name starts with `~`, and one whose ending is no
    ## results extension
    foreach {sub fname want} {ov38g1 ~b.raw v(b)@~b ov38g2 run.1 v(b)@run.1} {
        set key [ov_session $sub tb$sub {{name A expr v(a) save 1 plot 1}} 1.0]
        file mtime $::ov_raw $t0
        pcall wviewer::open $key
        ov_ready $key
        pcall wviewer::set_plot_mode multi $key
        pcall wviewer::clear_all $key
        pcall ase::ui::plot_outputs $key
        update
        set g [file dirname $::ov_raw]/$fname
        ov_tran $g 10e-9 9.0
        file mtime $g [expr {$t0 + 3}]
        set r [pcall wviewer::rawbar_load $key $g]
        pcall wviewer::add_graph $key
        pcall wviewer::add_trace $key [expr {[llength [ov_gs $key]] - 1}] v(b)
        update
        ov_rerun 2.0 60
        ov_finished $key
        pcall ase::ui::auto_plot_idle $key
        update
        check "OV38 `$fname` read through the Location bar, v(b) plotted from it by hand, a finished run under Replace: the hand trace is named by the file's name as it is" \
            [list $r [ov_shows $key] [ov_names $key]] [list 1 {v(a):2 v(b):9} [list A $want]]
        check "OV38 no background error" $::ov_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }

    ## (h) R4: two ASE-L sessions of one cell write one results file, and each
    ## has a viewer. Each legend and each CIW line names the run ITS window
    ## kept
    set d [file join $::scratch ov38h]
    file delete -force $d
    file mkdir $d
    set ::ov_raw [file join $d tbov38h_ase.raw]
    set keys {}
    foreach tag {s1 s2} {
        set sf [file join $d $tag.state]
        set f [open $sf w]
        puts $f "version 1\nsimulator ngspice\ndesign {lib ov cell tbov38h view schematic}\nrundir [list $d]\ntemperature 27"
        puts $f "analyses [list {{type op enabled 1} {type dc enabled 0} {type ac enabled 0} {type tran enabled 1 stop 10n step 100p}}]"
        puts $f "outputs [list {{name OUT expr v(out) save 1 plot 1}}]"
        close $f
        catch {ase::session_close ov/tbov38h/$tag}
        ase::session_open ov/tbov38h/$tag $sf
        lappend keys ov/tbov38h/$tag
    }
    lassign $keys k1 k2
    ov_oiv $::ov_raw 1.0
    file mtime $::ov_raw $t0
    foreach k $keys {
        pcall wviewer::open $k
        ov_ready $k
        pcall wviewer::set_plot_mode multi $k
        pcall wviewer::clear_all $k
        pcall ase::ui::set_plot_after_sim $k 0
    }
    ## run 1 (01:02:10): window 1 plots OUT. Run 2 (01:05:20): a Direct Plot in
    ## window 1 leaves OUT on run 1; window 2 plots OUT from run 2. Run 3
    ## (01:09:30): a Direct Plot in window 2 leaves OUT on run 2
    pcall ase::ui::plot_outputs $k1
    update
    ov_oiv_rerun 2.0 190
    ov_finished $k1
    set ::ov_said {}
    pcall ase::ui::dp_finish $k1 {v(vb)}
    update
    set w1 [list [ov38_said {Direct Plot:*}] [ov_shows $k1 v(vb)] [lsort [ov_noday [ov_names $k1]]]]
    pcall ase::ui::plot_outputs $k2
    update
    ov_oiv_rerun 3.0 250
    ov_finished $k2
    set ::ov_said {}
    pcall ase::ui::dp_finish $k2 {v(vb)}
    update
    check "OV38 two sessions on one results file, a viewer each: a Direct Plot in the first window after run 2 leaves OUT on run 1 and says so; a Direct Plot in the second after run 3 leaves ITS OUT on run 2, and that window's CIW line and legend name the run of 01:05, the one it shows (they named the first window's run of 01:02)" \
        [list $w1 [ov38_said {Direct Plot:*}] [ov_shows $k2 v(vb)] [lsort [ov_noday [ov_names $k2]]] [lsort [ov_noday [ov_names $k1]]]] \
        [list [list [list "Direct Plot: 1 waveform stays on the run of 01:02. In the viewer, Alt-Shift-P draws the new run beside it and Ctrl-R moves it to it."] {v(vb):2 v(out):1} {OUT@01:02 v(vb)}] \
              [list "Direct Plot: 1 waveform stays on the run of 01:05. In the viewer, Alt-Shift-P draws the new run beside it and Ctrl-R moves it to it."] \
              {v(vb):3 v(out):2} {OUT@01:05 v(vb)} {OUT@01:02 v(vb)}]
    set kn {}
    foreach k $keys {
        foreach G [ov_gs $k] { foreach t [dict get $G traces] { if {[dict exists $t rawfile]} { lappend kn [dict get $t rawfile] } } }
    }
    check "OV38 ...the two windows keep their runs under two names" [list [llength $kn] [llength [lsort -unique $kn]]] {2 2}
    check "OV38 no background error" $::ov_bg {}
    foreach k $keys {
        catch {wviewer::close $k}
        catch {ase::session_close $k}
    }

    ## (i) R5: ruling G through Results > Select. Every waveform on a file
    ## picked by path, then the last run selected again
    set key [ov_session ov38i tbov38i {{name A expr v(a) save 1 plot 1}} 1.0 {} 1]
    file mtime $::ov_raw $t0
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    pcall ase::ui::set_plot_after_sim $key 0
    set g [file join $::scratch ov38i f12foo.raw]
    ov_tran $g 10e-9 9.0
    file mtime $g [expr {$t0 + 1670}]
    set r [ov_select $key $g tran path]
    ov_key $key <Control-Key-r>
    set on [list $r [ov_shows $key] [ov_names $key]]
    set r [ov_select $key $::ov_raw tran lastrun]
    check "OV38 f12foo.raw picked by path, a real Ctrl-R (every waveform on the file), Results > Select of the last run again: the waveforms stay on the file and are named by its name, in the legend and in a sentence" \
        [list $on $r [ov_cur $key] [ov_shows $key] [ov_names $key] [ov38_kinds $key]] \
        {{1 {v(b):9 v(a):9} {v(b) A}} 1 {tbov38i_ase.raw tran} {v(b):9 v(a):9} {v(b)@f12foo A@f12foo} {file@f12foo file@f12foo}}
    ov_rerun 2.0 2400 1
    ov_finished $key
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(c)}
    update
    check "OV38 ...a run and a Direct Plot of v(c): the CIW says they stay on the file f12foo" \
        [list [ov38_said {Direct Plot:*}] [lsort [ov_names $key]]] \
        [list [list "Direct Plot: 2 waveforms stay on the file f12foo. $::ov38_tail"] {A@f12foo v(b)@f12foo v(c)}]
    check "OV38 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (j) R7: two kept runs of one minute in two tabs of one window. Tab 1:
    ## v(b) left on the run of 01:02:10. Tab 2: v(a) left on the run of 01:02:17
    set key [ov_session ov38j tbov38j {} 1.0 {} 1]
    file mtime $::ov_raw $t0
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::set_plot_after_sim $key 0
    pcall ase::ui::dp_finish $key {v(b)}
    update
    set id1 [pcall wviewer::tab_id $key]
    pcall wviewer::new_tab $key
    update
    set id2 [pcall wviewer::tab_id $key]
    ov_rerun 2.0 7 1
    ov_finished $key
    pcall ase::ui::dp_finish $key {v(a)}
    update
    ov_rerun 3.0 23 1
    ov_finished $key
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(c)}
    update
    set said [ov38_said {Direct Plot:*}]
    set tab2 [lsort [ov_noday [ov_names $key]]]
    pcall wviewer::select_tab $id1 $key
    update
    set tab1 [ov_noday [ov_names $key]]
    pcall wviewer::select_tab $id2 $key
    update
    check "OV38 v(b) left on the run of 01:02:10 in a first tab, v(a) on the run of 01:02:17 in a second, a Direct Plot of v(c) into the second: the two runs of one minute are told apart by their seconds in the tab shown and in the one that is not, each read after selecting its tab, and the CIW line spells the two times as the legends do" \
        [list [expr {$id1 ne $id2}] $tab2 $tab1 [lsort [ov_noday [ov_names $key]]] \
              [lsort [regexp -all -inline {the run of [0-9:]+} [lindex $said 0]]] [llength $said]] \
        {1 {v(a)@01:02:17 v(c)} v(b)@01:02:10 {v(a)@01:02:17 v(c)} {{the run of 01:02:10} {the run of 01:02:17}} 1}
    check "OV38 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (k) N3, the other side: at a keep only the session's own digital result
    ## takes the time of the run's results file. A file loaded by hand that a
    ## trace names itself keeps the time of ITS file. The run: 01:02:10, its
    ## digital result 01:02:11. The file side.raw, picked by path and left
    ## loaded when the last run is selected again: 01:04:15
    set key [ov38_mixed ov38k tbov38k $t0 [expr {$t0 + 1}]]
    set g [file join $::scratch ov38k side.raw]
    ov_tran $g 10e-9 9.0
    file mtime $g [expr {$t0 + 125}]
    set r [list [ov_select $key $g tran path] [ov_select $key $::ov_raw tran lastrun]]
    set sidx {}
    catch {
        xschem new_schematic switch [ov_drw $key]
        set sidx [dict get [wviewer::loaded_dbs] [list $g tran]]
    }
    pcall wviewer::add_graph $key
    set e [pcall wviewer::add_trace $key [expr {[llength [ov_gs $key]] - 1}] v(b) {} {} $sidx]
    update
    set on [list $r $e [ov_names $key]]
    ov_rerun 2.0 1200 1
    ov38_vcd $::ov38_vcdfile [expr {$t0 + 1201}]
    ov_finished $key
    pcall ase::ui::auto_plot_idle $key
    update
    set labs {}
    catch {
        xschem new_schematic switch [ov_drw $key]
        foreach dd [dict get [wviewer::rawinfo_parse [xschem raw info]] dbs] {
            if {[wviewer::held_parse [dict get $dd path]] eq {}} { continue }
            lappend labs [regsub { of [A-Z][a-z][a-z][0-9][0-9]_} [wviewer::db_label [dict get $dd path] [dict get $dd type]] { of }]
        }
    }
    check "OV38 top.dq of a run (01:02:10, its digital result 01:02:11) and v(b) of side.raw (01:04:15), each plotted by hand from a database it names; a finished run under Replace leaves both: top.dq reads the run's time, v(b) the file's name, and the two kept databases are labelled with the time of the run's results file and with the time of the file" \
        [list $on [ov_noday [ov_names $key]] [ov38_kinds $key] [lsort $labs]] \
        {{{1 1} {} {A top.dq v(b)}} {A top.dq@01:02 v(b)@side} {when@01:02 file@side} {{side.raw of 01:04:15 (tran)} {tbov38k_ase_evt.vcd of 01:02:10 (vcd)}}}
    check "OV38 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## --- the rows of the second review of the rulings
    ## (l) two runs of one minute of a mixed-signal bench. Run 1 (01:02:10,
    ## its digital result 01:02:11): row A and top.dq. Run 2 (01:02:40): a
    ## Direct Plot of v(b) leaves both on run 1. Run 3 (01:10:10): a Direct
    ## Plot of v(c) leaves v(b) on run 2
    set key [ov38_mixed ov38l tbov38l $t0 [expr {$t0 + 1}]]
    pcall ase::ui::set_plot_after_sim $key 0
    ov_rerun 2.0 30 1
    ov38_vcd $::ov38_vcdfile [expr {$t0 + 31}]
    ov_finished $key
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(b)}
    update
    set on [list [lsort [ov_noday [ov_names $key]]] [ov38_said {Direct Plot:*}]]
    ov_rerun 3.0 450 1
    ov38_vcd $::ov38_vcdfile [expr {$t0 + 481}]
    ov_finished $key
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(c)}
    update
    set said [ov38_said {Direct Plot:*}]
    pcall wviewer::delete_dialog $key
    update
    set dl {}
    catch {set dl [[wviewer::window_for $key].wvdel.items get 0 end]}
    catch {destroy [wviewer::window_for $key].wvdel}
    check "OV38 a mixed-signal run of 01:02:10 (its digital result 01:02:11) shown by row A and top.dq, a run of 01:02:40 and a Direct Plot of v(b), a run of 01:10:10 and a Direct Plot of v(c): the two runs of one minute are told apart by their seconds, the analog and the digital waveform of the first read the same, in the legend and in the Delete dialog, and the CIW names two runs, each once" \
        [list $on [lsort [ov_noday [ov_names $key]]] $said \
              [lsort [ov_noday [lmap l [lsearch -all -inline -glob $dl {graph ?: *}] {lindex [split [string range $l 9 end] { }] 0}]]]] \
        [list [list {A@01:02 top.dq@01:02 v(b)} [list "Direct Plot: 2 waveforms stay on the run of 01:02. $::ov38_tail"]] \
              {A@01:02:10 top.dq@01:02:10 v(b)@01:02:40 v(c)} \
              [list "Direct Plot: 3 waveforms stay on the run of 01:02:40 and the run of 01:02:10. $::ov38_tail"] \
              {A@01:02:10 top.dq@01:02:10 v(b)@01:02:40 v(c)}]
    ## the next gestures: the waveform of the second run deleted, `u`, and
    ## Alt-Shift-P
    ov34_delete $key v(b)
    set gone [lsort [ov_noday [ov_names $key]]]
    ov_key $key <Key-u>
    set back [lsort [ov_noday [ov_names $key]]]
    ov_key $key <Alt-Shift-Key-P>
    check "OV38 ...v(b) deleted: the first run is the one kept run on screen and reads without seconds; `u` brings v(b) back and the seconds with it; Alt-Shift-P draws the run in view beside each kept waveform and the kept names stay as they were" \
        [list $gone $back [lsort [ov_noday [ov_names $key]]]] \
        {{A@01:02 top.dq@01:02 v(c)} {A@01:02:10 top.dq@01:02:10 v(b)@01:02:40 v(c)} {A A@01:02:10 top.dq top.dq@01:02:10 v(b) v(b)@01:02:40 v(c)}}
    check "OV38 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (m) the same two runs, the first shown by its digital waveform alone
    ## (row A deleted) and the second by an analog waveform alone
    set key [ov38_mixed ov38m tbov38m $t0 [expr {$t0 + 1}]]
    pcall ase::ui::set_plot_after_sim $key 0
    ov34_delete $key v(a)
    ov_rerun 2.0 30 1
    ov38_vcd $::ov38_vcdfile [expr {$t0 + 31}]
    ov_finished $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    set on [lsort [ov_noday [ov_names $key]]]
    ov_rerun 3.0 450 1
    ov38_vcd $::ov38_vcdfile [expr {$t0 + 481}]
    ov_finished $key
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(c)}
    update
    check "OV38 the run of 01:02:10 shown by top.dq alone and the run of 01:02:40 by v(b) alone, a third run and a Direct Plot of v(c): the digital and the analog waveform say their seconds, and the CIW names two runs" \
        [list $on [lsort [ov_noday [ov_names $key]]] [ov38_said {Direct Plot:*}] [ov38_kinds $key]] \
        [list {top.dq@01:02 v(b)} {top.dq@01:02:10 v(b)@01:02:40 v(c)} \
              [list "Direct Plot: 2 waveforms stay on the run of 01:02:40 and the run of 01:02:10. $::ov38_tail"] \
              {when@01:02:40 when@01:02:10}]
    check "OV38 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (n) one run is one run, also when its results file is not the data in
    ## view at the keep of its digital result. The run: 01:02:59, its digital
    ## result 01:03:00. Results > Select of a file by path leaves A and v(b) on
    ## the run; top.dq is left on it by the plot of the next run (01:22:59)
    set key [ov38_mixed ov38n tbov38n [expr {$t0 + 49}] [expr {$t0 + 50}]]
    pcall ase::ui::dp_finish $key {v(b)}
    update
    set g [file join $::scratch ov38n other.raw]
    ov_tran $g 10e-9 9.0 41 1
    file mtime $g [expr {$t0 + 400}]
    set r [ov_select $key $g tran path]
    set on [list $r [lsort [ov_noday [ov_names $key]]]]
    pcall ase::result_view_reset $key
    ov_rerun 2.0 1200 1
    ov38_vcd $::ov38_vcdfile [expr {$t0 + 50 + 1200}]
    ov_finished $key
    pcall ase::ui::auto_plot_idle $key
    update
    set nm [lsort [ov_noday [ov_names $key]]]
    set kinds [ov38_kinds $key]
    set ::wviewer_legend_seconds 1
    ov_key $key <Control-Key-g>
    set secs [lsort [ov_noday [ov_names $key]]]
    set ::wviewer_legend_seconds 0
    ov_key $key <Control-Key-g>
    check "OV38 a run of 01:02:59 whose digital result was written at 01:03:00; a file picked by path in Results > Select leaves A and v(b) on the run, and the plot of the next run under Replace leaves top.dq on it: the three waveforms of the one run read the same time, the one of its results file, with `wviewer_legend_seconds 1` to the second" \
        [list $on $nm $kinds $secs] \
        {{1 {A@01:02 top.dq v(b)@01:02}} {A top.dq@01:02 v(b)@01:02} {when@01:02 when@01:02} {A top.dq@01:02:59 v(b)@01:02:59}}
    pcall ase::ui::set_plot_after_sim $key 0
    ov_rerun 3.0 600 1
    ov38_vcd $::ov38_vcdfile [expr {$t0 + 50 + 1800}]
    ov_finished $key
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(c)}
    update
    check "OV38 ...one more run and a Direct Plot of v(c): the CIW names the run of 01:02 once, beside the run of 01:22 that row A is left on" \
        [list [ov38_said {Direct Plot:*}] [lsort [ov_noday [ov_names $key]]]] \
        [list [list "Direct Plot: 3 waveforms stay on the run of 01:02 and the run of 01:22. $::ov38_tail"] {A@01:22 top.dq@01:02 v(b)@01:02 v(c)}]
    check "OV38 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (o) the session's own earlier run, after Setup > Run Directory. Run 1
    ## (01:02:10, its digital result 01:02:11) is written in the first run
    ## directory; the directory is changed as the dialog's OK changes it; run 2
    ## (01:22:10) is written in the new one and plotted under Replace
    set key [ov38_mixed ov38o tbov38o $t0 [expr {$t0 + 1}]]
    pcall ase::ui::dp_finish $key {v(b)}
    update
    set raw1 $::ov_raw
    set d2 [file join $::scratch ov38o_b]
    file delete -force $d2
    file mkdir $d2
    pcall ase::session_update $key [pcall ase::rundir_set [ase::session_state $key] $d2]
    set ::ov_raw [pcall ase::live_rawpath $key]
    set ::ov38_vcdfile [file join $d2 tbov38o_ase_evt.vcd]
    set moved [list [expr {[file dirname $::ov_raw] eq $d2}] [pcall ase::live_writes $key $raw1]]
    ov_tran $::ov_raw 10e-9 2.0 41 1
    file mtime $::ov_raw [expr {$t0 + 1200}]
    ov38_vcd $::ov38_vcdfile [expr {$t0 + 1201}]
    ov_finished $key
    pcall ase::ui::auto_plot_idle $key
    update
    check "OV38 the run directory changed between two runs, the run in the new directory plotted under Replace: v(b) and top.dq show the session's own earlier run and are named by its time, not as files loaded by hand, though the session does not write those files any more" \
        [list $moved [lrange [ov_shows $key] 0 1] [lsort [ov_noday [ov_names $key]]] [ov38_kinds $key]] \
        {{1 0} {v(b):1 v(a):2} {A top.dq@01:02 v(b)@01:02} {when@01:02 when@01:02}}
    pcall ase::ui::set_plot_after_sim $key 0
    ov_rerun 3.0 1200 1
    ov38_vcd $::ov38_vcdfile [expr {$t0 + 2401}]
    ov_finished $key
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(c)}
    update
    set said [ov38_said {Direct Plot:*}]
    set nm [lsort [ov_noday [ov_names $key]]]
    ov_key $key <Control-Key-r>
    check "OV38 ...one more run and a Direct Plot of v(c): the CIW says the run of 01:02 and the run of 01:22, no file; Ctrl-R then moves every waveform to the run in view and the names are plain" \
        [list $said $nm [lsort [ov_names $key]]] \
        [list [list "Direct Plot: 3 waveforms stay on the run of 01:02 and the run of 01:22. $::ov38_tail"] \
              {A@01:22 top.dq@01:02 v(b)@01:02 v(c)} {A top.dq v(b) v(c)}]
    check "OV38 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (o) again where the gesture after the directory change is a plot sent
    ## from the schematic (the check of the third round, N3-1). Run 1 (01:02:10,
    ## its digital result 01:02:11): row A, top.dq and v(b). The directory is
    ## changed; Auto Plot off; run 2 (01:22:10) finishes in the new one; then a
    ## Direct Plot of v(c), or the difference c minus a. That plot is told a
    ## run finished since the viewer's read, and asks which files that run
    ## wrote again: the files the session writes today, not run 1's
    foreach plot {direct difference} {
        set what [expr {$plot eq {direct} ? {Direct Plot} : {Plot Difference}}]
        set key [ov38_mixed ov38o$plot tbov38o$plot $t0 [expr {$t0 + 1}]]
        pcall ase::ui::dp_finish $key {v(b)}
        update
        set raw1 $::ov_raw
        set d2 [file join $::scratch ov38o${plot}_b]
        file delete -force $d2
        file mkdir $d2
        pcall ase::session_update $key [pcall ase::rundir_set [ase::session_state $key] $d2]
        set ::ov_raw [pcall ase::live_rawpath $key]
        set ::ov38_vcdfile [file join $d2 tbov38o${plot}_ase_evt.vcd]
        set moved [list [expr {[file dirname $::ov_raw] eq $d2}] [pcall ase::live_writes $key $raw1]]
        ov_tran $::ov_raw 10e-9 2.0 41 1
        file mtime $::ov_raw [expr {$t0 + 1200}]
        ov38_vcd $::ov38_vcdfile [expr {$t0 + 1201}]
        pcall ase::ui::set_plot_after_sim $key 0
        ov_finished $key
        set ::ov_said {}
        if {$plot eq {direct}} { pcall ase::ui::dp_finish $key {v(c)} } else { pcall ase::ui::pd_finish $key tran {*}[pd_picks tran v(c) v(a)] }
        update
        set said [ov38_said "$what:*"]
        pcall wviewer::delete_dialog $key
        update
        set dl {}
        catch {set dl [[wviewer::window_for $key].wvdel.items get 0 end]}
        catch {destroy [wviewer::window_for $key].wvdel}
        set labs {}
        catch {
            xschem new_schematic switch [ov_drw $key]
            foreach dd [dict get [wviewer::rawinfo_parse [xschem raw info]] dbs] {
                if {[wviewer::held_parse [dict get $dd path]] eq {}} { continue }
                lappend labs [regsub { of [A-Z][a-z][a-z][0-9][0-9]_} [wviewer::db_label [dict get $dd path] [dict get $dd type]] { of }]
            }
        }
        set new [expr {$plot eq {direct} ? {v(c)} : {v(c)-v(a)}}]
        check "OV38 ($plot) the run directory changed between two runs, Auto Plot off, the run in the new directory finishes, then the plot: row A, v(b) and top.dq stay on the session's own earlier run and are named by its time, in the legend, in the Delete dialog and in the CIW line, which says they stay on the run of 01:02; the two kept databases are labelled with that run's time (they read as files loaded by hand: A@tbov38o${plot}_ase, top.dq@tbov38o${plot}_ase_evt, 'stay on the file ... and the file ...')" \
            [list $moved [lsort [ov_noday [ov_names $key]]] [ov38_kinds $key] $said \
                  [lsort [ov_noday [lmap l [lsearch -all -inline -glob $dl {graph ?: *}] {lindex [split [string range $l 9 end] { }] 0}]]] [lsort $labs]] \
            [list {1 0} [lsort [list A@01:02 top.dq@01:02 v(b)@01:02 $new]] {when@01:02 when@01:02 when@01:02} \
                  [list "$what: 3 waveforms stay on the run of 01:02. $::ov38_tail"] \
                  [lsort [list A@01:02 top.dq@01:02 v(b)@01:02 $new]] \
                  [list "tbov38o${plot}_ase.raw of 01:02:10 (tran)" "tbov38o${plot}_ase_evt.vcd of 01:02:10 (vcd)"]]
        ## the next gestures: `u` takes the plot out, one more run (01:42:10)
        ## and a Direct Plot of v(a)
        ov_key $key <Key-u>
        set afteru [lsort [ov_noday [ov_names $key]]]
        ov_rerun 3.0 1200 1
        ov38_vcd $::ov38_vcdfile [expr {$t0 + 2401}]
        ov_finished $key
        set ::ov_said {}
        pcall ase::ui::dp_finish $key {v(a)}
        update
        check "OV38 ($plot) ...a real u takes the plot out and the three names keep the run's time; one more run and a Direct Plot of v(a): the CIW still names the run of 01:02 and no file" \
            [list $afteru [ov38_said {Direct Plot:*}] [lsort [ov_noday [ov_names $key]]]] \
            [list {A@01:02 top.dq@01:02 v(b)@01:02} [list "Direct Plot: 3 waveforms stay on the run of 01:02. $::ov38_tail"] \
                  {A@01:02 top.dq@01:02 v(a) v(b)@01:02}]
        check "OV38 no background error" $::ov_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }

    ## (p) (h) again where the file state is on record at the keep: each of
    ## the two windows keeps at a finished run's plot under Replace. Run 1
    ## (01:02:10): window 1 plots OUT and v(vb) by hand. Run 2 (01:05:20) is
    ## plotted in window 1; window 2 then plots OUT and v(vb) by hand from run
    ## 2. Run 3 (01:09:30) is plotted in window 2
    set d [file join $::scratch ov38p]
    file delete -force $d
    file mkdir $d
    set ::ov_raw [file join $d tbov38p_ase.raw]
    set keys {}
    foreach tag {s1 s2} {
        set sf [file join $d $tag.state]
        set f [open $sf w]
        puts $f "version 1\nsimulator ngspice\ndesign {lib ov cell tbov38p view schematic}\nrundir [list $d]\ntemperature 27"
        puts $f "analyses [list {{type op enabled 1} {type dc enabled 0} {type ac enabled 0} {type tran enabled 1 stop 10n step 100p}}]"
        puts $f "outputs [list {{name OUT expr v(out) save 1 plot 1}}]"
        close $f
        catch {ase::session_close ov/tbov38p/$tag}
        ase::session_open ov/tbov38p/$tag $sf
        lappend keys ov/tbov38p/$tag
    }
    lassign $keys k1 k2
    ov_oiv $::ov_raw 1.0
    file mtime $::ov_raw $t0
    foreach k $keys {
        pcall wviewer::open $k
        ov_ready $k
        pcall wviewer::set_plot_mode multi $k
        pcall wviewer::clear_all $k
    }
    pcall ase::ui::plot_outputs $k1
    pcall wviewer::add_graph $k1
    pcall wviewer::add_trace $k1 [expr {[llength [ov_gs $k1]] - 1}] v(vb)
    update
    ov_oiv_rerun 2.0 190
    ov_finished $k1
    pcall ase::ui::auto_plot_idle $k1
    update
    set w1 [list [ov_shows $k1 v(vb)] [ov_noday [ov_names $k1]]]
    pcall ase::ui::plot_outputs $k2
    pcall wviewer::add_graph $k2
    pcall wviewer::add_trace $k2 [expr {[llength [ov_gs $k2]] - 1}] v(vb)
    update
    ov_oiv_rerun 3.0 250
    ov_finished $k2
    pcall ase::ui::auto_plot_idle $k2
    update
    set kn {}
    foreach k $keys {
        foreach G [ov_gs $k] { foreach t [dict get $G traces] { if {[dict exists $t rawfile]} { lappend kn [dict get $t rawfile] } } }
    }
    check "OV38 two sessions on one results file, a viewer each, each keeping its hand-made v(vb) at a finished run's plot under Replace: the first window leaves it on run 1, the second on run 2, and the second window's legend names the run of 01:05, the one it shows; the two windows keep their runs under two names" \
        [list $w1 [ov_shows $k2 v(vb)] [ov_noday [ov_names $k2]] [ov_noday [ov_names $k1]] [llength $kn] [llength [lsort -unique $kn]]] \
        {{{v(out):2 v(vb):1} {OUT v(vb)@01:02}} {v(out):3 v(vb):2} {OUT v(vb)@01:05} {OUT v(vb)@01:02} 2 2}
    check "OV38 no background error" $::ov_bg {}
    foreach k $keys {
        catch {wviewer::close $k}
        catch {ase::session_close $k}
    }

    ## (q) two files of one name in two directories (the points of a sweep
    ## all write one name): a waveform left on the first while the second,
    ## written an hour later, is the result in view. The result in view is not
    ## "that very file", so the kept name gets no time
    set key [ov_session ov38q tbov38q {{name A expr v(a) save 1 plot 1}} 1.0]
    file mtime $::ov_raw $t0
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    set g [file join $::scratch ov38q f12foo.raw]
    ov_tran $g 10e-9 9.0
    file mtime $g [expr {$t0 + 3}]
    set g2 [file join $::scratch ov38q sub f12foo.raw]
    file mkdir [file dirname $g2]
    ov_tran $g2 10e-9 7.0
    file mtime $g2 [expr {$t0 + 3603}]
    set r [ov_select $key $g tran path]
    pcall ase::ui::plot_outputs $key
    update
    lappend r [ov_select $key $g2 tran path]
    set rec [dict get $::wviewer::held($key) [dict get [lindex [dict get [lindex [ov_gs $key] 0] traces] 0] rawfile]]
    set on [list $r [ov_shows $key] [ov_names $key] [ov38_kinds $key]]
    check "OV38 f12foo.raw of one directory (01:02:13) picked by path and plotted, then f12foo.raw of another directory (02:02:13) picked by path: row A stays on the first and is named by the file's name alone; asked of the kept record, the result in view is not that file, and it would be for a record of the file in view in another state" \
        [list $on [pcall wviewer::held_in_view $key $rec] [pcall wviewer::held_in_view $key [dict replace $rec path $g2]]] \
        {{{1 1} v(a):9 A@f12foo file@f12foo} 0 1}
    ov_key $key <Alt-Shift-Key-P>
    check "OV38 ...Alt-Shift-P draws the file in view beside it: the kept version still reads by the file's name alone" \
        [list [ov_shows $key] [ov_names $key]] {{{v(a):9 v(a):7:1+40}} {A@f12foo A}}
    check "OV38 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (r) the session's own run read by a door that notes nothing of whose
    ## result it is (Results > Select of the last run, after the file was
    ## written again), and kept while a saved result is in view: the session
    ## is asked then, and of its own state, not of the saved result's folder
    set key [ov_session ov38r tbov38r {{name A expr v(a) save 1 plot 1}} 1.0 {} 1]
    file mtime $::ov_raw $t0
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    pcall ase::saved_save $key gold {} {} 0
    set sraw [ov_saved_raw $key gold]
    ov_rerun 5.0 180 1
    set r [list [ov_select $key $sraw tran saved] [ov_select $key $::ov_raw tran lastrun]]
    pcall wviewer::add_graph $key
    pcall wviewer::add_trace $key [expr {[llength [ov_gs $key]] - 1}] v(c)
    update
    set on [list $r [ov_cur $key] [ov_shows $key v(c)] [ov_names $key]]
    lappend on [pcall wviewer::read_noted $key $::ov_raw]
    set r [ov_select $key $sraw tran saved]
    check "OV38 the run of 01:05:10 read by Results > Select of the last run (no load noted whose result it is), v(c) plotted from it by hand, then the saved result selected: v(c) stays on the session's run and is named by its time, not as a file loaded by hand" \
        [list $on $r [ov_shows $key v(c)] [lsearch -inline -glob [ov_noday [ov_names $key]] v(c)*] [lindex [ov38_kinds $key] end]] \
        {{{1 1} {tbov38r_ase.raw tran} {v(a):0.5 v(c):2.5} {A@gold v(c)} {}} 1 {v(a):0.5 v(c):2.5} v(c)@01:05 when@01:05}
    check "OV38 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (s) the digital result of a run stays loaded while the results file is
    ## read again by hand after the next run. Run 1 (01:02:10, its digital
    ## result 01:02:11): row A and top.dq. Run 2 (01:22:10) is not plotted; a
    ## file is picked by path and the last run selected again, which reads
    ## run 2's results file. Run 3 (01:42:10) is plotted under Replace
    set key [ov38_mixed ov38s tbov38s $t0 [expr {$t0 + 1}]]
    pcall ase::ui::set_plot_after_sim $key 0
    set g [file join $::scratch ov38s other.raw]
    ov_tran $g 10e-9 9.0 41 1
    file mtime $g [expr {$t0 + 400}]
    ov_rerun 2.0 1200 1
    ov38_vcd $::ov38_vcdfile [expr {$t0 + 1201}]
    ov_finished $key
    set r [list [ov_select $key $g tran path] [ov_select $key $::ov_raw tran lastrun]]
    set on [list $r [ov_cur $key] [ov_noday [ov_names $key]]]
    pcall ase::ui::set_plot_after_sim $key 1
    ov_rerun 3.0 1200 1
    ov38_vcd $::ov38_vcdfile [expr {$t0 + 2401}]
    ov_finished $key
    pcall ase::ui::auto_plot_idle $key
    update
    check "OV38 top.dq of the run of 01:02:10, the results file of the run of 01:22:10 read by Results > Select while that digital result stays loaded, a third run plotted under Replace: top.dq is left on the digital result it was drawing and says the run that result was read with, 01:02, not the run of the results file in view at the keep" \
        [list $on [ov_noday [ov_names $key]] [ov38_kinds $key]] \
        {{{1 1} {tbov38s_ase.raw tran} {A@01:02 top.dq}} {A top.dq@01:02} when@01:02}
    check "OV38 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

# =============================================================================
# OV37 -- THE USER'S RULINGS ON WHAT A PLOT SENT FROM THE SCHEMATIC UNDOES AND
# SAYS. "Every Direct Plot is one step": "`u` always takes out exactly the nets
# of the last Direct Plot, nothing more, also when that plot was the first
# thing done in the viewer. Plot Difference the same." "One line in the CIW"
# when waveforms stay on an earlier run: "Direct Plot: 2 waveforms stay on the
# run of 14:02:11. In the viewer, Alt-Shift-P draws the new run beside them and
# Ctrl-R moves them to it." (the time as the legend shows it: no seconds for
# one run). And for a picked net whose strip shows a window the new sweep does
# not reach: "Leave it, but say so": "v(vb) has no data in the window shown,
# press `f` in the viewer to fit."
# Every run is pinned to a time of day, counted from 01:02:10, so that a row
# can spell the whole sentence.
# =============================================================================
## the lines the CIW got since `::ov_said` was emptied that match `pat`, with
## the day taken out of a time (`the run of Nov27_01:02` reads `the run of
## 01:02`), as ov_noday does for a legend name
proc ov37_said {pat} {
    lmap l [lsearch -all -inline -glob $::ov_said $pat] {
        regsub -all {( of |_)[A-Z][a-z][a-z][0-9][0-9]_([0-9][0-9]:[0-9][0-9])} $l {\1\2}
    }
}
## how many strips the viewer's canvas shows
proc ov37_strips {key} {
    if {[catch {
        xschem new_schematic switch [ov_drw $key]
        set n [xschem get graph_rects]
    } e]} { return ERR:$e }
    return $n
}
## what a user sees of the strips: every legend name with the day taken out,
## and how many strips there are
proc ov37_seen {key} { return [list [ov_noday [ov_names $key]] [ov37_strips $key]] }
## a real `f` on the viewer with the pointer over the middle of strip `gi`
## (the strips stand one above the other, equally high). Answers whether the
## canvas had the keyboard.
proc ov37_fkey {key gi} {
    set drw [ov_drw $key]
    catch {raise [winfo toplevel $drw]}
    focus -force $drw
    update
    set had [expr {[test_keyboard_where $drw] eq $drw}]
    set n [llength [ov_gs $key]]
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
## a session whose rows `outs` are plotted from run 1, written at 01:02:10;
## multi-plot, Auto Plot off
proc ov37_open {sub cell {outs {{name OUT expr v(out) save 1 plot 1} {name IN expr v(in) save 1 plot 1}}}} {
    set key [ov_session $sub $cell $outs {}]
    ov_oiv $::ov_raw 1.0
    file mtime $::ov_raw [clock scan 01:02:10]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    return $key
}
## the same nets as an AC analysis from `f0` hertz over `dec` decades
proc ov37_ac {path f0 dec {np 21}} {
    set f [open $path w]
    fconfigure $f -translation binary
    puts -nonewline $f "Title: ov fixture\nDate: Thu Nov 26 00:00:00  2026\nPlotname: AC Analysis\nFlags: complex\nNo. Variables: 4\nNo. Points: $np\nVariables:\n\t0\tfrequency\tfrequency\n\t1\tv(out)\tvoltage\n\t2\tv(in)\tvoltage\n\t3\tv(vb)\tvoltage\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set fr [expr {$f0 * pow(10.0, $dec * $i / ($np - 1.0))}]
        set m [expr {1.0 / (1.0 + $i)}]
        puts -nonewline $f [binary format q8 [list $fr 0.0 $m 0.0 [expr {2 * $m}] 0.0 0.5 0.0]]
    }
    close $f
}
set ::ov37_stay2 {Direct Plot: 2 waveforms stay on the run of 01:02. In the viewer, Alt-Shift-P draws the new run beside them and Ctrl-R moves them to it.}
set ::ov37_nodata {v(vb) has no data in the window shown, press f in the viewer to fit.}
group OV37 {
    ## (a) a Direct Plot that keeps nothing is a step of its own
    set key [ov37_open ov37a tbov37a]
    pcall wviewer::add_graph $key
    update
    set s0 [ov37_seen $key]
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    set s1 [ov37_seen $key]
    check "OV37 fixture: OUT and IN from the run of 01:02:10, an empty strip added, and a Direct Plot of VB with no run since: nothing is kept, VB lands in the empty strip, and the CIW gets no line about waveforms that stay or about a window" \
        [list $s0 $s1 [pcall wviewer::held_traces $key] [ov37_said {Direct Plot:*}] [ov37_said {*no data in the window*}]] \
        {{{IN OUT} 3} {{IN OUT v(vb)} 3} 0 {} {}}
    ov_key $key <Key-u>
    set u1 [ov37_seen $key]
    ov_key $key <Key-u>
    set u2 [ov37_seen $key]
    ov_key $key <Key-U>
    ov_key $key <Key-U>
    check "OV37 a real u takes VB out and nothing more: the strip added before the plot is still there, empty (the plot took no step, so u went back to before the strip was added and took the strip with VB); a second u takes the strip; two real U put both back" \
        [list $u1 $u2 [ov37_seen $key]] [list $s0 {{IN OUT} 2} $s1]
    check "OV37 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (b) the first thing done in a viewer; a batch; nothing picked; the
    ## difference of two nets; a plot that changes nothing
    set key [ov_session ov37b tbov37b {} {}]
    ov_oiv $::ov_raw 1.0
    set open0 [expr {![catch {wviewer::window_for $key} w0] && $w0 ne {} && [winfo exists $w0]}]
    pcall ase::ui::dp_finish $key {v(vb)}
    ov_ready $key
    update
    set p [ov37_seen $key]
    set ::ov_said {}
    ov_key $key <Key-u>
    set u [list [ov37_seen $key] [ov37_said {wviewer: nothing to undo}]]
    ov_key $key <Key-U>
    check "OV37 a Direct Plot of VB that opens the viewer is a step too: a real u takes VB out and leaves the one empty strip, without saying there is nothing to undo, and a real U puts VB back" \
        [list $open0 $p $u [ov37_seen $key]] {0 {v(vb) 1} {{{} 1} {}} {v(vb) 1}}
    pcall ase::ui::dp_finish $key {v(in) v(out)}
    update
    pcall ase::ui::dp_finish $key {}
    update
    set p [ov_names $key]
    ov_key $key <Key-u>
    check "OV37 a Direct Plot of two nets, then one with nothing picked: one real u takes both nets of the batch out and leaves VB (the plot with nothing picked is no step)" \
        [list $p [ov_names $key]] {{v(vb) v(in) v(out)} v(vb)}
    set r [pcall ase::ui::pd_finish $key tran {*}[pd_picks tran v(vb) v(out)]]
    update
    set p [ov_names $key]
    ov_key $key <Key-u>
    set u [ov_names $key]
    ov_key $key <Key-U>
    check "OV37 the difference of two nets is one step: a real u takes `v(vb)-v(out)` out and leaves VB, a real U puts it back" \
        [list $r $p $u [ov_names $key]] {1 {v(vb) v(vb)-v(out)} v(vb) {v(vb) v(vb)-v(out)}}
    ## the step holds the strips as they are on screen: a trace made bold by
    ## a click is bold on its strip only, until something folds the strips
    pcall wviewer::with_edit $key [list xschem setprop -fast rect 2 0 hilight_wave 0]
    set m0 [wviewer::dget [lindex [ov_gs $key] 0] hilight_wave {}]
    set r [pcall ase::ui::pd_finish $key tran {*}[pd_picks tran v(vb) v(in)]]
    update
    set p [ov_names $key]
    ov_key $key <Key-u>
    set hw {}
    catch {
        xschem new_schematic switch [ov_drw $key]
        set hw [xschem getprop rect 2 0 hilight_wave]
    }
    check "OV37 VB made bold as a click makes it (on its strip; the model does not hold that yet), a second difference, which loads nothing here, and a real u: the difference goes and VB is still bold (the step took the strips as they were on screen)" \
        [list $m0 $r $p [ov_names $key] $hw] {{} 1 {v(vb) v(vb)-v(out) v(vb)-v(in)} {v(vb) v(vb)-v(out)} 0}
    ## a difference the result cannot give is refused after its undo point
    ## was taken, and gives the point back
    set ::ov_said {}
    set r [pcall ase::ui::pd_finish $key tran {*}[pd_picks tran v(nonesuch) v(out)]]
    update
    set said [ov37_said {*not plotted*}]
    ov_key $key <Key-U>
    check "OV37 a difference with a net the result does not hold is refused and is no step: it leaves the redo side, so a real U still brings back the difference the last u took out" \
        [list $r [llength $said] [ov_names $key]] {0 1 {v(vb) v(vb)-v(out) v(vb)-v(in)}}
    ov_key $key <Key-u>
    ## a net the result does not hold changes nothing in single-plot
    ov_key $key <Key-u>
    set ::ov_said {}
    set ans_none [pcall ase::ui::dp_finish $key {v(nonesuch)}]
    update
    set said [llength [ov37_said {ase: cannot plot 'v(nonesuch)'*}]]
    set f1 [ov_names $key]
    ov_key $key <Key-U>
    set U [ov_names $key]
    pcall ase::ui::dp_finish $key {v(nonesuch)}
    update
    ov_key $key <Key-u>
    check "OV37 a Direct Plot of a net the result does not hold, in single-plot, is refused and is no step: after a real u that took the difference out it leaves the redo side, so a real U still brings the difference back; and after another such plot a real u takes the difference, the step before it (a step that changed nothing would have taken that u)" \
        [list [pcall wviewer::plot_mode $key] $said $f1 $U [ov_names $key]] {single 1 v(vb) {v(vb) v(vb)-v(out)} v(vb)}
    ## issue 1906: what the plot step answers decides whether Direct Plot's end
    ## keeps the colours of its picks or puts the earlier highlights back
    set ans_mixed [pcall ase::ui::dp_finish $key {v(nonesuch) v(out)}]
    update
    ov_key $key <Key-u>
    check "OV37 (issue 1906) THE PLOT STEP SAYS WHETHER THE VIEWER TOOK ANYTHING: 0 for a plot whose only net the result does not hold, 0 for one with nothing picked, 1 for one of two nets of which the viewer took one" \
        [list $ans_none [pcall ase::ui::dp_finish $key {}] $ans_mixed] {0 0 1}
    check "OV37 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (c) the user's own scenario: the line, with the ending the legend shows
    set key [ov37_open ov37c tbov37c]
    ov_oiv_rerun 2.0 7
    ov_finished $key
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    check "OV37 OUT and IN from the run of 01:02:10, a run that plots nothing, a Direct Plot of VB: the CIW gets one line, which says how many waveforms stay, on which run, and the two keys that follow them up; the legend names of the two end in the same time; and no line about a window" \
        [list [ov37_said *] [ov37_seen $key] [ov_shows $key v(vb)]] \
        [list [list $::ov37_stay2] {{v(vb) IN@01:02 OUT@01:02} 3} {v(vb):2 v(in):1 v(out):1}]
    set ::ov_said {}
    ov_key $key <Alt-Shift-Key-P>
    set ovl [ov37_said {wviewer: overlaid*}]
    ov_key $key <Control-Key-r>
    check "OV37 ...and the two keys do what the line says: a real Alt-Shift-P draws the new run beside those two, a real Ctrl-R moves them to it" \
        [list $ovl [ov_shows $key v(vb)] [ov_names $key]] \
        [list [list {wviewer: overlaid tbov37c_ase.raw (tran): 2 traces added beside the earlier versions. Ctrl-R goes back to one version of each.}] \
              {v(vb):2 v(in):2 v(out):2} {v(vb) IN OUT}]
    ## the viewer shows the latest run: nothing stays behind
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(in)}
    update
    check "OV37 control: a Direct Plot when every waveform shows the latest run says no such line" \
        [list [ov37_said {Direct Plot:*}] [pcall wviewer::held_traces $key]] {{} 0}
    check "OV37 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (d) one waveform; and a read that finds nothing while waveforms stay
    ## from an earlier plot
    set key [ov37_open ov37d tbov37d {{name OUT expr v(out) save 1 plot 1}}]
    ov_oiv_rerun 2.0 7
    ov_finished $key
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    check "OV37 one waveform left on the earlier run: the line says `1 waveform stays`, `beside it` and `moves it to it`" \
        [list [ov37_said *] [ov37_seen $key]] \
        [list [list {Direct Plot: 1 waveform stays on the run of 01:02. In the viewer, Alt-Shift-P draws the new run beside it and Ctrl-R moves it to it.}] \
              {{v(vb) OUT@01:02} 2}]
    file stat $::ov_raw a0
    ov_oiv_ac $::ov_raw
    file mtime $::ov_raw [expr {$a0(mtime) + 7}]
    ov_finished $key
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(in)}
    update
    check "OV37 control: the file written again with an AC analysis alone, of which the session's transient reads nothing, and a Direct Plot of IN: OUT is still left on the run of 01:02, but no new run was read, so the CIW gets no line that says a waveform stays" \
        [list [ov37_said {Direct Plot:*}] [ov37_seen $key] [ov_shows $key v(vb)]] {{} {{v(in) v(vb) OUT@01:02} 3} {v(in):2 v(vb):2 v(out):1}}
    check "OV37 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (e) two earlier runs on screen, and a waveform with two kept versions
    set key [ov37_open ov37e tbov37e]
    ov_oiv_rerun 2.0 7
    ov_finished $key
    ov_key $key <Alt-Shift-Key-P>
    ov_oiv_rerun 3.0 60
    ov_finished $key
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    check "OV37 OUT and IN with a version from the run of 01:02:17 beside the one of 01:02:10, a third run, a Direct Plot of VB: each of the two waveforms is counted once though two traces of it stay, both runs are named, and with the seconds, as the legend names show them" \
        [list [ov37_said {Direct Plot:*}] [ov37_seen $key]] \
        [list [list {Direct Plot: 2 waveforms stay on the run of 01:02:10 and the run of 01:02:17. In the viewer, Alt-Shift-P draws the new run beside them and Ctrl-R moves them to it.}] \
              {{v(vb) IN@01:02:10 IN@01:02:17 OUT@01:02:10 OUT@01:02:17} 3}]
    set ::ov_said {}
    ov_key $key <Alt-Shift-Key-P>
    check "OV37 ...and a real Alt-Shift-P draws the new run beside those two waveforms: two traces" \
        [ov37_said {wviewer: overlaid*}] \
        [list {wviewer: overlaid tbov37e_ase.raw (tran): 2 traces added beside the earlier versions. Ctrl-R goes back to one version of each.}]
    check "OV37 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (f) the difference of two nets says it too, before it says what it plotted
    set key [ov37_open ov37f tbov37f]
    ov_oiv_rerun 2.0 7
    ov_finished $key
    set ::ov_said {}
    set r [pcall ase::ui::pd_finish $key tran {*}[pd_picks tran v(vb) v(out)]]
    update
    check "OV37 the difference of two nets after a run that plotted nothing: the same line, opening `Plot Difference:`, then the line that says what was plotted" \
        [list $r [ov37_said *] [ov37_seen $key]] \
        [list 1 [list {Plot Difference: 2 waveforms stay on the run of 01:02. In the viewer, Alt-Shift-P draws the new run beside them and Ctrl-R moves them to it.} \
                      {ase: Plot Difference (transient) — plotted vb minus out as trace 'v(vb)-v(out)'}] \
              {{v(vb)-v(out) IN@01:02 OUT@01:02} 3}]
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    check "OV37 control: a Direct Plot of VB with no run since, while OUT and IN stay on the earlier run: the viewer shows the latest result already, nothing new is read, and the CIW gets no line" \
        [list [ov37_said *] [ov37_seen $key]] {{} {{v(vb) v(vb)-v(out) IN@01:02 OUT@01:02} 4}}
    check "OV37 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (g) a Direct Plot that finds every waveform on screen kept already
    set key [ov37_open ov37g tbov37g]
    ov_oiv_rerun 2.0 7
    ov_finished $key
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    ov_key $key <Key-u>
    ov_oiv_rerun 3.0 60
    ov_finished $key
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    set p [list [ov37_said {Direct Plot:*}] [ov37_seen $key] [ov_shows $key v(vb)]]
    ov_key $key <Key-u>
    check "OV37 a Direct Plot of VB, a real u that takes it out, another run, a Direct Plot of VB again: OUT and IN were left on the run of 01:02 already, a new run was read, and the line says so; a real u takes VB out and leaves them there" \
        [list $p [ov37_seen $key]] \
        [list [list [list $::ov37_stay2] {{v(vb) IN@01:02 OUT@01:02} 3} {v(vb):3 v(in):1 v(out):1}] {{IN@01:02 OUT@01:02} 2}]
    ## ...and the same where the undo history holds no waveform that follows
    ## the data in view either: the u, then an edit, which drops the redo side
    pcall wviewer::add_graph $key
    update
    set s0 [ov37_seen $key]
    ov_oiv_rerun 4.0 60
    ov_finished $key
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    set p [list [ov37_said {Direct Plot:*}] [ov37_seen $key] [ov_shows $key v(vb)]]
    ov_key $key <Key-u>
    check "OV37 ...a strip added (which drops the redo side, so no step holds VB any more), another run, a Direct Plot of VB: nothing on screen or in the history is left to keep, and the line still says that OUT and IN stay (it said nothing); a real u takes VB out and leaves the added strip (the plot took no step, so u went back to before the strip was added)" \
        [list $s0 $p [ov37_seen $key]] \
        [list {{IN@01:02 OUT@01:02} 3} [list [list $::ov37_stay2] {{IN@01:02 OUT@01:02 v(vb)} 3} {v(in):1 v(out):1 v(vb):4}] {{IN@01:02 OUT@01:02} 3}]
    check "OV37 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (h) a picked net with no data in the window its strip shows
    set key [ov37_open ov37h tbov37h]
    catch {
        xschem new_schematic switch [ov_drw $key]
        xschem graph_axis_zoom 0 x 6e-9 8e-9
    }
    update
    ov_oiv_rerun 2.0 7
    ov_finished $key
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    check "OV37 control: OUT and IN zoomed to 6n..8n, a run of the same 10 ns, a Direct Plot of VB: its strip comes up at that window, where it has data, and the CIW gets the line about the waveforms that stay and none about the window" \
        [list [lindex [ov_xy_of $key v(vb)] 0] [ov37_said *]] [list {6e-9 8e-9} [list $::ov37_stay2]]
    ov_key $key <Key-u>
    ov_oiv_rerun 3.0 60 4e-9
    ov_finished $key
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    check "OV37 fixture: VB taken out again by a real u; a run that ends at 4 ns and a Direct Plot of VB: its strip shows 6n..8n, which that run does not reach" \
        [list [lindex [ov_xy_of $key v(vb)] 0] [ov_shows $key v(vb)]] {{6e-9 8e-9} {v(vb):3 v(in):1 v(out):1}}
    check "OV37 the CIW names the net and the key that fits, once, after the line about the waveforms that stay" \
        [ov37_said *] [list $::ov37_stay2 $::ov37_nodata]
    set ::ov_said {}
    set r [pcall ase::ui::pd_finish $key tran {*}[pd_picks tran v(vb) v(out)]]
    update
    check "OV37 the difference of two nets into that window: its strip shows 6n..8n too, and the CIW names the difference as the legend does, after the line that says what was plotted" \
        [list $r [ov_x $key 0] [ov_legend $key 0] [ov37_said *]] \
        [list 1 {6e-9 8e-9} v(vb)-v(out) \
              [list {ase: Plot Difference (transient) — plotted vb minus out as trace 'v(vb)-v(out)'} \
                    {v(vb)-v(out) has no data in the window shown, press f in the viewer to fit.}]]
    set had [ov37_fkey $key [ov_gi_of $key v(vb)]]
    set x [lindex [ov_xy_of $key v(vb)] 0]
    check "OV37 ...and a real f with the pointer over VB's strip fits: the window then holds the whole of VB's sweep, 0 to 4 ns" \
        [list $had [expr {[llength $x] == 2 && [lindex $x 0] <= 0 && [lindex $x 1] >= 4e-9}]] {1 1}
    check "OV37 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (i) single-plot: the net joins a strip plotted by hand and zoomed
    set key [ov_session ov37i tbov37i {} {}]
    ov_oiv $::ov_raw 1.0
    file mtime $::ov_raw [clock scan 01:02:10]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode single $key
    pcall wviewer::clear_all $key
    pcall ase::ui::dp_finish $key {v(in)}
    update
    catch {
        xschem new_schematic switch [ov_drw $key]
        xschem graph_axis_zoom 0 x 6e-9 8e-9
    }
    update
    ov_oiv_rerun 2.0 7 4e-9
    ov_finished $key
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    check "OV37 single-plot: IN plotted by hand and zoomed to 6n..8n, a run that ends at 4 ns, a Direct Plot of VB: VB joins IN's strip, which keeps its window, and the CIW says that one waveform stays and that VB has no data in the window shown" \
        [list [ov37_seen $key] [ov_x $key 0] [ov37_said *]] \
        [list {{v(in)@01:02 v(vb)} 1} {6e-9 8e-9} \
              [list {Direct Plot: 1 waveform stays on the run of 01:02. In the viewer, Alt-Shift-P draws the new run beside it and Ctrl-R moves it to it.} $::ov37_nodata]]
    check "OV37 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (j) a logarithmic X: an AC analysis from 1 Hz to 1 MHz, the strips
    ## zoomed to 10 kHz..100 kHz (4..5 on the axis, which counts decades)
    set an_ac {{type op enabled 1} {type dc enabled 0} {type ac enabled 1 points 10 start 1 stop 1e6} {type tran enabled 0 stop 10n step 100p}}
    set key [ov_session ov37j tbov37j {{name OUT expr v(out) save 1 plot 1} {name IN expr v(in) save 1 plot 1}} {} $an_ac]
    ov37_ac $::ov_raw 1.0 6.0
    file mtime $::ov_raw [clock scan 01:02:10]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    set x0 [ov_x $key 0]
    catch {
        xschem new_schematic switch [ov_drw $key]
        xschem graph_axis_zoom 0 x 4 5
    }
    update
    ## a run from 1 kHz to 10 GHz: 10 kHz..100 kHz lies inside it, though
    ## 4..5 read as hertz would lie below it
    ov37_ac $::ov_raw 1e3 7.0
    file mtime $::ov_raw [clock scan 01:02:17]
    ov_finished $key
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    check "OV37 fixture: OUT and IN of an AC analysis from 1 Hz to 1 MHz on a logarithmic X, which counts decades (0..6), zoomed to 4..5" \
        [list [wviewer::dget [lindex [ov_gs $key] end] logx 0] $x0 [ov_x $key [ov_gi_of $key v(out)]]] {1 {0.0 6.0} {4.0 5.0}}
    check "OV37 control on a logarithmic X: a run from 1 kHz to 10 GHz and a Direct Plot of VB: its strip shows 10 kHz..100 kHz, where it has data, and the CIW gets no line about the window (the sweep read as plain numbers against 4..5 would lie outside)" \
        [list [ov_x $key [ov_gi_of $key v(vb)]] [ov37_said *]] [list {4.0 5.0} [list $::ov37_stay2]]
    ov_key $key <Key-u>
    ## a run from 1 Hz to 100 Hz: it ends below the window, though 1..100
    ## read against 4..5 would reach into it
    ov37_ac $::ov_raw 1.0 2.0
    file mtime $::ov_raw [clock scan 01:03:17]
    ov_finished $key
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    check "OV37 a run from 1 Hz to 100 Hz and a Direct Plot of VB again: its strip shows 10 kHz..100 kHz, which that run does not reach, and the CIW says so (the sweep read as plain numbers against 4..5 would reach into the window)" \
        [list [ov_x $key [ov_gi_of $key v(vb)]] [ov37_said *]] [list {4.0 5.0} [list $::ov37_stay2 $::ov37_nodata]]
    check "OV37 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## (k) the waveforms of a tab that is not shown count too
    set key [ov37_open ov37k tbov37k]
    set id0 [pcall wviewer::tab_id $key]
    pcall wviewer::new_tab $key
    update
    ov_oiv_rerun 2.0 7
    ov_finished $key
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(vb)}
    update
    set shown [list [ov37_said *] [ov37_seen $key]]
    pcall wviewer::select_tab $id0 $key
    update
    check "OV37 OUT and IN in a first tab, a second tab opened and shown, a run, a Direct Plot of VB into the second tab: the line counts the two waveforms of the tab that is not shown (Alt-Shift-P and Ctrl-R reach every tab), and the first tab, shown again, has them on the run of 01:02" \
        [list {*}$shown [ov37_seen $key]] [list [list $::ov37_stay2] {v(vb) 1} {{IN@01:02 OUT@01:02} 2}]
    check "OV37 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

# =============================================================================
# OV36 -- THE PLOT BUTTON READS A FILE PICKED BY PATH IN RESULTS > SELECT, until
# the next run (the user's ruling). `~` is the button's own command,
# ase::ui::plot_outputs. The picked file's v(b) starts at 5 (7 once it is
# written again), the session's own run's at 1 (2 after its re-run), and the
# picked file holds no v(c).
# =============================================================================
## the Value cell of every Outputs row, as the pane's column reads it
proc ov36_values {key} {
    set res [pcall ase::session_getattr $key results]
    lmap o [ase::state_get [ase::session_state $key] outputs] { pcall ase::ui::output_value $o $res }
}
## the footer the session's own run log ends with: exit `code`, or no log for {}
proc ov36_log {key code} {
    set st [ase::session_state $key]
    set lf [[ase::backend_hook [ase::state_get $st simulator] log_file] $st]
    file delete -force $lf
    if {$code eq {}} { return }
    set f [open $lf w]
    puts $f "=== exit $code after 0.5 s ==="
    close $f
}
## the sentences said since ::ov_said was emptied that match a pattern
proc ov36_said {pat} { return [lsearch -all -inline -glob $::ov_said $pat] }
## the file names of the databases the viewer's context holds
proc ov36_dbs {key} {
    if {[catch {xschem new_schematic switch [ov_drw $key]} e]} { return ERR:$e }
    lsort [lmap d [dict get [wviewer::rawinfo_parse [xschem raw info]] dbs] { file tail [dict get $d path] }]
}
## `path` written again as another run of the same shape: v(b) starts at amp
proc ov36_again {path amp} {
    file stat $path a0
    ov_tran $path 10e-9 $amp
    file mtime $path [expr {$a0(mtime) + 7}]
}

group OV36 {
    set key [ov_session ov36 tbov36 {{name A expr v(a) save 1 plot 1} {name C expr v(c) save 1 plot 1}} 1.0 {} 1]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    set other [file join $::scratch ov36_f12foo.raw]
    ov_tran $other 10e-9 5.0
    set picked {ase: plotted from ov36_f12foo.raw, the file picked in Results > Select; the Values are the last run's}
    set r [ov_select $key $other tran path]
    check "OV36 fixture: rows A and C and a net plotted by hand, all on the session's own run; a file that holds no v(c) is picked by path in Results > Select: the waveforms stay, and the dialog names the plot button with the two keys" \
        [list $r [ov_shows $key] [ov_status_how $key] [ov_cur $key]] [list 1 {v(b):1 v(c):1 v(a):1} all {ov36_f12foo.raw tran}]
    set ::ov_said {}
    set r [pcall ase::ui::plot_outputs $key]
    update
    check "OV36 the plot button then draws from the picked file: row A and the net plotted by hand show it and none is kept on the run; row C's strip is empty, for the file holds no v(c)" \
        [list $r [ov_shows $key] [ov_cur $key] [pcall wviewer::held_traces $key]] [list 1 {v(b):5 {} v(a):5} {ov36_f12foo.raw tran} 0]
    check "OV36 ...the CIW says which file was plotted and whose the Values are, and that v(c) could not be plotted; the Values are still the session's own run's (row C, which the file lacks, reads a wave)" \
        [list [ov36_said {ase: plotted from*}] [llength [ov36_said {ase: cannot auto-plot 'C' (v(c)): unknown token 'v(c)'*}]] [ov36_values $key]] \
        [list [list $picked] 1 {wave wave}]
    set lay0 [wviewer::layout_for $key]
    ov_key $key <Alt-Shift-Key-P>
    check "OV36 Alt-Shift-P after it adds nothing: the window says every waveform already shows the picked file" \
        [list [expr {[wviewer::layout_for $key] eq $lay0}] [ov_notice $key]] \
        [list 1 [list {Every waveform in this window already shows the result in view (ov36_f12foo.raw (tran)).} {There is nothing else to overlay.}]]
    ov_notice_close $key
    ## the session's own run failed; the picked file is written again, so that
    ## a button that plotted nothing would leave the waveforms on 5
    ov36_log $key 1
    ov36_again $other 7.0
    set ::ov_said {}
    set r [pcall ase::ui::plot_outputs $key]
    update
    check "OV36 the session's own run failed (fixture: its log ends in a nonzero exit) and the picked file was written again: the plot button still draws the picked file and says nothing of the failed run (it used to plot nothing and say the run failed); every Value reads that the run failed" \
        [list [expr {[pcall ase::run_failed $key] ne {}}] $r [ov_shows $key] \
              [llength [concat [ov36_said {ase: simulation failed*}] [ov36_said {ase: no waveform output*}]]] \
              [ov36_said {ase: plotted from*}] [ov36_values $key]] \
        [list 1 1 {v(b):7 {} v(a):7} 0 [list $picked] {{Run failed (exit 1); see the log} {Run failed (exit 1); see the log}}]
    ov36_log $key {}
    ## the picked file is gone
    file delete -force $other
    set ::ov_said {}
    set r [pcall ase::ui::plot_outputs $key]
    update
    check "OV36 the picked file deleted: the plot button says it is no longer there and names the cure, and plots the session's own run, row C too" \
        [list $r [ov_shows $key] [ov_cur $key] [ov36_said {*picked in Results > Select*}]] \
        [list 1 {v(b):1 v(c):1 v(a):1} {tbov36_ase.raw tran} \
              [list {ase: ov36_f12foo.raw, picked in Results > Select, is no longer there; the last run is plotted. Pick a result again in Results > Select.}]]
    ## ...and written again; then the next run is launched (every launch door
    ## calls ase::result_view_reset once the launch succeeded)
    ov_tran $other 10e-9 5.0
    set ::ov_said {}
    pcall ase::ui::plot_outputs $key
    update
    set back [list [ov_shows $key] [ov36_said {*picked in Results > Select*}]]
    pcall ase::result_view_reset $key
    set ::ov_said {}
    pcall ase::ui::plot_outputs $key
    update
    check "OV36 the file written again is read again; after the next run's launch the plot button draws the session's own run and says nothing of a picked file" \
        [list $back [ov_shows $key] [ov_cur $key] [ov36_said {*picked in Results > Select*}]] \
        [list [list {v(b):5 {} v(a):5} [list $picked]] {v(b):1 v(c):1 v(a):1} {tbov36_ase.raw tran} {}]
    ## the session's own results file picked from the dialog's loaded list is
    ## the session's own run: a failed run stops the button as it always did
    set r [ov_select $key $::ov_raw tran loaded]
    ov36_log $key 1
    set ::ov_said {}
    set r2 [pcall ase::ui::plot_outputs $key]
    update
    check "OV36 the session's own results file picked from the loaded list, its run failed: the plot button plots nothing and says the run failed" \
        [list $r $r2 [llength [ov36_said {ase: simulation failed*}]] [ov36_said {*picked in Results > Select*}]] {1 0 1 {}}
    ov36_log $key {}
    ## a finished run's plot is of that run, whatever the dialog chose before
    ## it: the session's run again (v(b) starts at 2), the file picked by path,
    ## and the plot a finished run makes (ase::ui::auto_plot_idle), under
    ## Replace: the rows are on the run, the net plotted by hand stays where it was
    pcall ase::ui::plot_outputs $key
    update
    ov_rerun 2.0 7 1
    ov_select $key $other tran path
    set ::ov_said {}
    pcall ase::ui::auto_plot_idle $key
    update
    check "OV36 a finished run's plot with a file picked by path: the rows are drawn from the run, not from the picked file, and nothing is said of the picked file" \
        [list [ov_shows $key] [ov_cur $key] [ov36_said {*picked in Results > Select*}]] \
        [list {v(b):1 v(c):2 v(a):2} {tbov36_ase.raw tran} {}]
    check "OV36 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## a session that has no result of its own
    set key [ov_session ov36n tbov36n {{name A expr v(a) save 1 plot 1}} {}]
    pcall wviewer::open $key
    ov_ready $key
    ov_select $key $other tran path
    set ::ov_said {}
    set r [pcall ase::ui::plot_outputs $key]
    update
    check "OV36 a session with no result of its own, a file picked by path: the plot button draws it (it used to say there are no results and plot nothing); the row's Value is empty, and the CIW says there are no Values because the session has no results of its own (it called them the last run's)" \
        [list $r [ov_shows $key] [ov_cur $key] [llength [ov36_said {ase: no results*}]] [ov36_said {ase: plotted from*}] \
              [pcall ase::has_results $key] [ov36_values $key]] \
        [list 1 v(a):5 {ov36_f12foo.raw tran} 0 \
              [list {ase: plotted from ov36_f12foo.raw, the file picked in Results > Select; there are no Values, because the session has no results of its own}] 0 {{}}]
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## no row ticked: the button still brings what was plotted by hand to the
    ## picked file
    set key [ov_session ov36z tbov36z {{name A expr v(a) save 1 plot 0}} 1.0]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::clear_all $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    set was [ov_shows $key]
    ov_select $key $other tran path
    set ::ov_said {}
    set r [pcall ase::ui::plot_outputs $key]
    update
    check "OV36 no row ticked, a net plotted by hand from the session's own run, a file picked by path: the plot button brings that net to the picked file and says so" \
        [list $was $r [ov_shows $key] [ov_cur $key] [ov36_said {ase: plotted from*}]] \
        [list v(b):1 1 v(b):5 {ov36_f12foo.raw tran} [list $picked]]
    catch {wviewer::close $key}
    set ::ov_said {}
    set r [pcall ase::ui::plot_outputs $key]
    update
    check "OV36 ...and with the viewer closed nothing is plotted (no row is ticked, so no viewer is opened): the button does not say the file was plotted" \
        [list $r [pcall wviewer::window_for $key] [ov36_said {ase: plotted from*}]] {1 {} {}}
    catch {ase::session_close $key}

    ## a run that left a digital database beside its results file: the picked
    ## file is read without it
    set key [ov_session ov36v tbov36v {{name A expr v(a) save 1 plot 1}} 1.0]
    set vcd [file join [file dirname $::ov_raw] tbov36v_ase_evt.vcd]
    set f [open $vcd w]
    puts -nonewline $f "\$timescale 1ns \$end\n\$scope module top \$end\n\$var wire 1 ! dq \$end\n\$upscope \$end\n\$enddefinitions \$end\n#0\n0!\n#5\n1!\n#10\n0!\n"
    close $f
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    set own [ov36_dbs $key]
    ov_select $key $other tran path
    pcall ase::ui::plot_outputs $key
    update
    check "OV36 fixture: the session's run left a digital database, and the plot button reads it beside the results file. With a file picked by path the button reads that file alone: the run's digital database is not put beside another result" \
        [list [llength [pcall ase::last_vcdfiles $key]] $own [ov_shows $key] [ov36_dbs $key]] \
        [list 1 {tbov36v_ase.raw tbov36v_ase_evt.vcd} v(a):5 ov36_f12foo.raw]
    set st [ase::session_state $key]
    dict set st outputs {{name A expr v(a) save 1 plot 0}}
    pcall ase::session_update $key $st
    pcall ase::ui::plot_outputs $key
    update
    check "OV36 ...nor with the row's Plot box unticked: the button reads the picked file alone" \
        [list [ov_cur $key] [ov36_dbs $key]] [list {ov36_f12foo.raw tran} ov36_f12foo.raw]
    check "OV36 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## a saved result's own file given as a path: the session's view follows it
    ## as it follows the saved row, so the button reads it the way it always
    ## did, the Values with it, and says nothing of a picked file
    set key [ov_session ov36s tbov36s {{name A expr v(a) save 1 plot 1}} 1.0]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::saved_save $key gold {} {} 0
    set sraw [ov_saved_raw $key gold]
    ov_rerun 2.0 7
    pcall ase::ui::plot_outputs $key
    update
    set was [ov_shows $key]
    set r [ov_select $key $sraw tran path]
    set ::ov_said {}
    set r2 [pcall ase::ui::plot_outputs $key]
    update
    check "OV36 fixture: row A on the session's second run, and the file of a saved result of its first run given as a path, so that the session has the saved result in view. The plot button draws the saved result and does not call it a picked file whose Values are the last run's" \
        [list $was $r [expr {[pcall ase::result_view $key] eq [file dirname $sraw]}] $r2 [ov_shows $key] [ov36_said {ase: plotted from*}]] \
        [list v(a):2 1 1 1 v(a):1 {}]
    ## a picked file of another analysis than the session plots is read as the
    ## analysis of the row the dialog chose (ov_ac: v(b) starts at 2)
    set acf [file join $::scratch ov36_ac.raw]
    ov_ac $acf
    set r [ov_select $key $acf ac path]
    set ::ov_said {}
    set r2 [pcall ase::ui::plot_outputs $key]
    update
    check "OV36 a file that holds an AC analysis picked by path, under a session that plots its transient: the plot button reads it as the AC analysis the dialog's row named, and row A is drawn from it" \
        [list $r $r2 [ov_cur $key] [ov_shows $key] [ov36_said {ase: plotted from*}]] \
        [list 1 1 {ov36_ac.raw ac} v(a):2 [list {ase: plotted from ov36_ac.raw, the file picked in Results > Select; the Values are the last run's}]]
    check "OV36 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## -------------------------------------------------------------------------
    ## THE REVIEW OF THE BUILD OF THAT RULING. ONE RULE FOR EVERY GESTURE: while
    ## a picked file is in force a Direct Plot and the difference of two nets
    ## read it too, so the net just picked, the rows and the two keys all show
    ## one result. The files picked start v(b) at 5; the session's own run, of
    ## 01:02:10, starts it at 1. Every time of day a row reads is set here.
    ## -------------------------------------------------------------------------
    ## a session whose row A is plotted from its own run of 01:02:10; Auto Plot off
    proc ov36_own {sub cell {outs {{name A expr v(a) save 1 plot 1}}}} {
        set key [ov_session $sub $cell $outs 1.0]
        file mtime $::ov_raw [clock scan 01:02:10]
        pcall wviewer::open $key
        ov_ready $key
        pcall wviewer::set_plot_mode multi $key
        pcall wviewer::clear_all $key
        pcall ase::ui::plot_outputs $key
        update
        pcall ase::ui::set_plot_after_sim $key 0
        return $key
    }
    ## how many of the viewer's databases are kept copies
    proc ov36_copies {key} { return [llength [lsearch -all -glob [ov36_dbs $key] *@held*]] }
    set f1 [file join $::scratch ov36_pick.raw]
    ov_tran $f1 10e-9 5.0
    file mtime $f1 [clock scan 01:30:00]

    ## the pick, the plot button, a Direct Plot, the two keys, a difference
    set key [ov36_own ov36d tbov36d]
    ov_select $key $f1 tran path
    pcall ase::ui::plot_outputs $key
    update
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(b)}
    update
    check "OV36 a file picked by path, the plot button, then a Direct Plot of v(b): the net is drawn from the picked file like row A (it was drawn from the session's own run, with row A left behind on the file), nothing is kept, and the CIW has no line about waveforms that stay" \
        [list [ov_shows $key] [ov_noday [ov_names $key]] [ov_cur $key] [pcall wviewer::held_traces $key] [ov37_said {Direct Plot:*}]] \
        [list {v(b):5 v(a):5} {v(b) A} {ov36_pick.raw tran} 0 {}]
    set lay0 [wviewer::layout_for $key]
    ov_key $key <Alt-Shift-Key-P>
    set n1 [list [expr {[wviewer::layout_for $key] eq $lay0}] [lindex [ov_notice $key] 0]]
    ov_notice_close $key
    ov_key $key <Control-Key-r>
    check "OV36 ...and the two keys read what the plot read: a real Alt-Shift-P finds every waveform on the picked file already, and after a real Ctrl-R both still show it" \
        [list $n1 [ov_shows $key] [ov_cur $key]] \
        [list [list 1 {Every waveform in this window already shows the result in view (ov36_pick.raw (tran)).}] {v(b):5 v(a):5} {ov36_pick.raw tran}]
    set ::ov_said {}
    set r [pcall ase::ui::pd_finish $key tran {*}[pd_picks tran v(b) v(a)]]
    update
    check "OV36 ...the difference of two nets is read from the picked file too (it read the session's own run): nothing is kept, and no line about waveforms that stay" \
        [list $r [ov_shows $key] [ov_cur $key] [pcall wviewer::held_traces $key] [ov37_said {Plot Difference:*}]] \
        [list 1 {expr1:5 v(b):5 v(a):5} {ov36_pick.raw tran} 0 {}]
    ## a finished run ends the pick for the plots sent from the schematic too
    ## (run 2, of 01:05:10, starts v(b) at 2)
    ov_rerun 2.0 180
    ov_finished $key
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(a)}
    update
    check "OV36 control: a run finished since (Auto Plot off), a Direct Plot of v(a): it reads the run, the three waveforms stay on the picked file under its name, and the line names the two keys, which now read that run" \
        [list [lindex [ov_shows $key] 0] [ov_cur $key] [file tail [lindex [pcall ase::ui::reload_source $key] 0]] [ov37_said {Direct Plot:*}]] \
        [list v(a):2 {tbov36d_ase.raw tran} tbov36d_ase.raw \
              [list {Direct Plot: 3 waveforms stay on the file ov36_pick. In the viewer, Alt-Shift-P draws the new run beside them and Ctrl-R moves them to it.}]]
    check "OV36 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## the pick and no plot button: the dialog left row A on the session's run
    set key [ov36_own ov36e tbov36e]
    ov_select $key $f1 tran path
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(b)}
    update
    check "OV36 a file picked by path and no plot button, then a Direct Plot of v(b): the net is drawn from the picked file; row A stays on the session's run under its time, as the dialog left it; the CIW has no line (it said row A stays on the run of 01:02 and called that very run the new run, for the plot read it)" \
        [list [ov_shows $key] [ov_noday [ov_names $key]] [ov_cur $key] [ov37_said {Direct Plot:*}]] \
        [list {v(b):5 v(a):1} {v(b) A@01:02} {ov36_pick.raw tran} {}]
    ov_key $key <Alt-Shift-Key-P>
    set over [ov_shows $key]
    ov_notice_close $key
    ov_key $key <Control-Key-r>
    check "OV36 ...a real Alt-Shift-P then draws the picked file beside row A alone, and a real Ctrl-R moves row A to it" \
        [list $over [ov_shows $key] [ov_noday [ov_names $key]]] [list {v(b):5 {v(a):1 v(a):5:1+40}} {v(b):5 v(a):5} {v(b) A}]
    check "OV36 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## a waveform kept on a copy of the very result a plot reads: the pick, no
    ## plot button, and the picked file deleted, so the plot reads the session's
    ## run, which is the run row A is kept on
    set f2 [file join $::scratch ov36_pick2.raw]
    foreach plot {direct difference none} {
        set key [ov36_own ov36g$plot tbov36g$plot]
        ov_tran $f2 10e-9 5.0
        ov_select $key $f2 tran path
        set was [list [ov_noday [ov_names $key]] [pcall wviewer::held_traces $key] [ov36_copies $key]]
        file delete -force $f2
        set ::ov_said {}
        ## what the Signal Browser is told to read, and which databases are loaded then
        set ::ov_br {}
        rename ::wviewer::browser_refresh ::wviewer::ov_br_orig
        proc ::wviewer::browser_refresh {token {reload 0}} {
            set names {}
            catch { foreach d [dict get [wviewer::rawinfo_parse [xschem raw info]] dbs] { lappend names [file tail [dict get $d path]] } }
            lappend ::ov_br [list $reload $names]
            return [::wviewer::ov_br_orig $token $reload]
        }
        switch -- $plot {
            direct     { pcall ase::ui::dp_finish $key {v(b)} }
            difference { pcall ase::ui::pd_finish $key tran {*}[pd_picks tran v(b) v(a)] }
            none       { pcall ase::ui::dp_finish $key {} }
        }
        update
        rename ::wviewer::browser_refresh {}
        rename ::wviewer::ov_br_orig ::wviewer::browser_refresh
        check "OV36 fixture ($plot): row A left on the session's run of 01:02 by a pick, and the picked file deleted. The plot reads the session's run, the very data row A is kept on: row A goes back to its plain name on its strip, the kept copy is unloaded, and the CIW has no line about waveforms that stay (it said 1 waveform stays on the run of 01:02 and offered the new run, which is that run)" \
            [list $was [lindex [ov_shows $key] end] [lindex [ov_noday [ov_names $key]] end] [pcall wviewer::held_traces $key] [ov36_copies $key] \
                  [ov_cur $key] [concat [ov37_said {Direct Plot:*}] [ov37_said {Plot Difference:*}]]] \
            [list {A@01:02 1 1} v(a):1 A 0 0 [list tbov36g${plot}_ase.raw tran] {}]
        check "OV36 ...($plot) and the Signal Browser reads its databases again after the kept copy went: its last read is a full one and finds the session's results file alone" \
            [lindex $::ov_br end] [list 1 tbov36g${plot}_ase.raw]
        if {$plot ne {none}} {
            ov_key $key <Key-u>
            set afteru [list [ov_shows $key] [ov_noday [ov_names $key]] [pcall wviewer::held_traces $key]]
            ov_key $key <Alt-Shift-Key-P>
            check "OV36 ...($plot) a real u takes what was plotted out and leaves row A plain on the run; a real Alt-Shift-P finds nothing newer to draw beside it" \
                [list $afteru [lindex [ov_notice $key] 0]] \
                [list {v(a):1 A 0} "Every waveform in this window already shows the latest result (tbov36g${plot}_ase.raw (tran))."]
            ov_notice_close $key
        }
        check "OV36 no background error" $::ov_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }

    ## where the plot and the two keys still part: a file that lies in a saved
    ## result's folder and is not that result's own file, given as a path. The
    ## session then has the saved result in view, which the plots read; the keys
    ## read the file given
    set key [ov36_own ov36k tbov36k]
    pcall ase::saved_save $key gold {} {} 0
    set sraw [ov_saved_raw $key gold]
    ov_rerun 2.0 180
    ov_finished $key
    pcall ase::ui::plot_outputs $key
    update
    set extra [file join [file dirname $sraw] extra.raw]
    ov_tran $extra 10e-9 5.0
    set r [ov_select $key $extra tran path]
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(b)}
    update
    check "OV36 fixture: row A on the session's second run (of 01:05, v(b) starts at 2); a file in the folder of a saved result of the first run, not that result's own, given as a path. A Direct Plot of v(b) reads the saved result (v(b) starts at 1), and the two keys would read the file given: the CIW says row A stays on the run of 01:05 and does not name the two keys (it promised that Alt-Shift-P draws the new run beside it and Ctrl-R moves it there)" \
        [list $r [expr {[pcall ase::result_view $key] eq [file dirname $sraw]}] [file tail [lindex [pcall ase::ui::reload_source $key] 0]] \
              [ov_shows $key] [ov_noday [ov_names $key]] [ov37_said {Direct Plot:*}]] \
        [list 1 1 extra.raw {v(b):1 v(a):2} {v(b) A@01:05} [list {Direct Plot: 1 waveform stays on the run of 01:05.}]]
    ov_key $key <Control-Key-r>
    check "OV36 ...and a real Ctrl-R does read the file given, not the result the plot read" \
        [list [ov_shows $key] [ov_cur $key]] [list {v(b):5 v(a):5} {extra.raw tran}]
    check "OV36 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## a session that never ran: the three gestures agree
    set key [ov_session ov36m tbov36m {{name A expr v(a) save 1 plot 1}} {}]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    ov_select $key $f1 tran path
    pcall ase::ui::plot_outputs $key
    update
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(b)}
    update
    set dp [list [ov_shows $key] [llength [ov36_said {*run first*}]]]
    set armed [pcall ase::ui::plot_difference $key tran]
    catch {ase::ui::sod_end $key}
    set r [pcall ase::ui::pd_finish $key tran {*}[pd_picks tran v(b) v(a)]]
    update
    check "OV36 a session that never ran, a file picked by path, the plot button: a Direct Plot of v(b) draws the net from the picked file and does not say to run first (it said so while it drew the net); the key of Plot Difference arms (it said to run first), and the difference is plotted from the picked file (it was refused: the session's results file is gone; run again)" \
        [list $dp $armed $r [ov_shows $key] [ov_cur $key] [llength [ov36_said {*run first*}]] [llength [ov36_said {*run again*}]] \
              [ov36_said {ase: Plot Difference (transient) — plotted*}]] \
        [list {{v(b):5 v(a):5} 0} 1 1 {expr1:5 v(b):5 v(a):5} {ov36_pick.raw tran} 0 0 \
              [list {ase: Plot Difference (transient) — plotted b minus a as trace 'v(b)-v(a)'}]]
    ov_key $key <Control-Key-r>
    check "OV36 ...and after a real Ctrl-R the three waveforms still show the picked file" \
        [list [ov_shows $key] [ov_cur $key]] [list {expr1:5 v(b):5 v(a):5} {ov36_pick.raw tran}]
    ## a net the picked file lacks, in that session (the check of the third
    ## round, P3-4): the refusal names the file and no Last run to select
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(c)}
    update
    set dp [ov36_said {ase: cannot plot*}]
    set ::ov_said {}
    set r [pcall ase::ui::pd_finish $key tran {*}[pd_picks tran v(c) v(a)]]
    update
    check "OV36 ...a Direct Plot of a net the picked file lacks, and a difference with it, in that session that never ran: each refusal names the picked file and stops there (it went on to say select Last run in Results > Select, which such a session has not)" \
        [list $dp $r [ov36_said {ase: Plot Difference*not plotted*}]] \
        [list [list {ase: cannot plot 'v(c)': unknown token 'v(c)' (not an operator/function, number or raw variable); it was read from ov36_pick.raw, the file picked in Results > Select}] 0 \
              [list {ase: Plot Difference (transient) — c minus a not plotted: Cannot plot: unknown token 'vt(c)' (not an operator/function, number or raw variable); it was read from ov36_pick.raw, the file picked in Results > Select}]]
    check "OV36 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    ## ...and a session whose only run failed and left no results file: its
    ## Values say so, and they are that run's
    set key [ov_session ov36r tbov36r {{name A expr v(a) save 1 plot 1}} {}]
    ov36_log $key 1
    pcall wviewer::open $key
    ov_ready $key
    ov_select $key $f1 tran path
    set ::ov_said {}
    pcall ase::ui::plot_outputs $key
    update
    check "OV36 a session whose only run failed and left no results file (fixture: its log ends in a nonzero exit), a file picked by path, the plot button: row A is drawn from the picked file; its Value reads that the run failed, so the CIW calls the Values the last run's and does not say there are none" \
        [list [expr {[pcall ase::run_failed $key] ne {}}] [pcall ase::has_results $key] [ov_shows $key] [ov36_values $key] [ov36_said {ase: plotted from*}]] \
        [list 1 0 v(a):5 {{Run failed (exit 1); see the log}} \
              [list {ase: plotted from ov36_pick.raw, the file picked in Results > Select; the Values are the last run's}]]
    ov36_log $key {}
    check "OV36 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## what the plot button says when no row is ticked: with the viewer closed,
    ## with a viewer that shows nothing, and with a net plotted by hand in it
    set f3 [file join $::scratch ov36_gone.raw]
    foreach how {closed empty hand} {
        set key [ov_session ov36p$how tbov36p$how {{name A expr v(a) save 1 plot 0}} 1.0]
        ov_tran $f3 10e-9 5.0
        pcall wviewer::open $key
        ov_ready $key
        pcall wviewer::clear_all $key
        if {$how eq {hand}} { pcall ase::ui::dp_finish $key {v(b)} ; update }
        ov_select $key $f3 tran path
        if {$how eq {closed}} { catch {wviewer::close $key} }
        set ::ov_said {}
        pcall ase::ui::plot_outputs $key
        update
        set ov36in($how) [list [llength [ov36_said {ase: plotted from ov36_gone.raw*}]] [llength [ov36_said {ase: no waveform output*}]]]
        file delete -force $f3
        set ::ov_said {}
        set r [pcall ase::ui::plot_outputs $key]
        update
        set up [expr {[pcall wviewer::window_for $key] ne {}}]
        set ov36gone($how) [list $r $up [expr {$up ? [join [ov_shows $key]] : {}}] [ov36_said {*picked in Results > Select*}]]
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    check "OV36 no row ticked, a file picked by path: the plot button says the file was plotted only when a waveform is there to show it (a net plotted by hand), not with the viewer closed and not with a viewer that shows nothing (there it said so)" \
        [list $ov36in(closed) $ov36in(empty) $ov36in(hand)] {{0 1} {0 1} {1 1}}
    set nolast {ase: ov36_gone.raw, picked in Results > Select, is no longer there. Pick a result again in Results > Select.}
    check "OV36 ...and with the picked file deleted: with the viewer closed, or showing nothing, nothing is plotted, no viewer is opened for it, and the sentence does not say the last run is plotted (it did); with a net plotted by hand the net is brought to the session's run and the sentence says so" \
        [list $ov36gone(closed) $ov36gone(empty) $ov36gone(hand)] \
        [list [list 1 0 {} [list $nolast]] [list 1 1 {} [list $nolast]] \
              [list 1 1 v(b):1 [list {ase: ov36_gone.raw, picked in Results > Select, is no longer there; the last run is plotted. Pick a result again in Results > Select.}]]]
    ## ...and a session that plots an operating point only: the button plotted
    ## the picked transient, and with the file deleted it has no sweep to plot
    set key [ov_session ov36o tbov36o {{name A expr v(a) save 1 plot 1}} 1.0 \
               {{type op enabled 1} {type dc enabled 0} {type ac enabled 0} {type tran enabled 0 stop 10n step 100p}}]
    ov_tran $f3 10e-9 5.0
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::clear_all $key
    ov_select $key $f3 tran path
    set ::ov_said {}
    pcall ase::ui::plot_outputs $key
    update
    set drew [list [ov_shows $key] [llength [ov36_said {ase: plotted from ov36_gone.raw*}]]]
    file delete -force $f3
    set ::ov_said {}
    set r [pcall ase::ui::plot_outputs $key]
    update
    check "OV36 a session that plots an operating point only: the plot button draws row A from the picked transient and says so; with the file deleted the button has no sweep to plot and reads nothing, row A stays as drawn, and the sentence does not say the last run is plotted" \
        [list [pcall ase::plot_sim_type [ase::session_state $key]] $drew $r [ov_shows $key] [ov36_said {*picked in Results > Select*}] [llength [ov36_said {*no sweep*}]]] \
        [list op {v(a):5 1} 1 v(a):5 [list $nolast] 1]
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    check "OV36 no background error" $::ov_bg {}

    ## the picked file written again without the analysis it was picked as
    set key [ov36_own ov36q tbov36q]
    set f4 [file join $::scratch ov36_chg.raw]
    ov_tran $f4 10e-9 5.0
    ov_select $key $f4 tran path
    file stat $f4 chg0
    ov_ac $f4
    file mtime $f4 [expr {$chg0(mtime) + 30}]
    set ::ov_said {}
    set r [pcall ase::ui::plot_outputs $key]
    update
    check "OV36 the picked file written again with an AC analysis alone, where it was picked as a transient: the plot button moves nothing, row A stays on the run under its time (it was drawn again from the copy of the file still in memory, v(b) at 5, and nothing was said), and the CIW says what Ctrl-R says in that state, with the cure" \
        [list $r [ov_shows $key] [ov_noday [ov_names $key]] [ov36_said {ase: plotted from*}] [ov36_said {ase: could not plot*}]] \
        [list 1 v(a):1 A@01:02 {} [list {ase: could not plot from ov36_chg.raw, the file picked in Results > Select: nothing was read as its tran analysis; the viewer shows what it showed. Pick a result again in Results > Select.}]]
    set ::ov_said {}
    ov_key $key <Control-Key-r>
    check "OV36 ...a real Ctrl-R after it says the same of the file, and row A is still on the run" \
        [list [ov_shows $key] [ov_noday [ov_names $key]] [ov36_said {wviewer: could not reload*}]] \
        [list v(a):1 A@01:02 [list {wviewer: could not reload ov36_chg.raw: nothing was read as its tran analysis; the viewer shows what it showed}]]
    set ::ov_said {}
    set r [pcall ase::ui::pd_finish $key tran {*}[pd_picks tran v(b) v(a)]]
    update
    check "OV36 ...and the difference of two nets is refused with the picked file named as what no longer holds the transient (it spoke of the session's results)" \
        [list $r [ov36_said {ase: Plot Difference*}]] \
        [list 0 [list {ase: Plot Difference (transient) — b minus a not plotted: ov36_chg.raw, the file picked in Results > Select, no longer holds the transient analysis (it holds AC); press the key again}]]
    ov_tran $f4 10e-9 7.0
    file mtime $f4 [expr {$chg0(mtime) + 60}]
    set ::ov_said {}
    pcall ase::ui::plot_outputs $key
    update
    check "OV36 ...the file written again as a transient (v(b) starts at 7): the plot button draws row A from it and says so" \
        [list [ov_shows $key] [ov_noday [ov_names $key]] [llength [ov36_said {ase: plotted from ov36_chg.raw*}]]] {v(a):7 A 1}
    check "OV36 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## a run that left a digital database: what is said, and what the two plots
    ## sent from the schematic read
    set key [ov_session ov36w tbov36w {{name A expr v(a) save 1 plot 1}} 1.0]
    set f [open [file join [file dirname $::ov_raw] tbov36w_ase_evt.vcd] w]
    puts -nonewline $f "\$timescale 1ns \$end\n\$scope module top \$end\n\$var wire 1 ! dq \$end\n\$upscope \$end\n\$enddefinitions \$end\n#0\n0!\n#5\n1!\n#10\n0!\n"
    close $f
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    set own [ov36_dbs $key]
    ov_select $key $f1 tran path
    set ::ov_said {}
    pcall ase::ui::plot_outputs $key
    update
    check "OV36 a session whose run left a digital database, a file picked by path, the plot button: the CIW line adds that the run's digital waveforms are not drawn from a picked file, and how to see them again" \
        [list [llength [pcall ase::last_vcdfiles $key]] $own [ov36_dbs $key] [ov36_said {ase: plotted from*}]] \
        [list 1 {tbov36w_ase.raw tbov36w_ase_evt.vcd} ov36_pick.raw \
              [list {ase: plotted from ov36_pick.raw, the file picked in Results > Select; the Values are the last run's. The run's digital waveforms are not drawn from a picked file: select Last run in Results > Select and plot again to see them}]]
    ## the dialog's select once more, so the difference makes a load of its own
    ov_select $key $f1 tran path
    set r [pcall ase::ui::pd_finish $key tran {*}[pd_picks tran v(b) v(a)]]
    update
    set dbs1 [ov36_dbs $key]
    pcall ase::ui::dp_finish $key {v(b)}
    update
    check "OV36 ...and the difference of two nets and a Direct Plot read the picked file alone as well: the run's digital database is put beside it by neither" \
        [list $r $dbs1 [ov36_dbs $key] [lrange [ov_shows $key] 0 1]] [list 1 ov36_pick.raw ov36_pick.raw {v(b):5 expr1:5}]
    check "OV36 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## a picked file of another analysis than the session plots: what the
    ## dialog says, and as which analysis a Direct Plot reads it. The file holds
    ## a transient (v(b) starts at 3) and an AC analysis (v(b) starts at 6), and
    ## its AC row is the one picked
    set key [ov36_own ov36x tbov36x]
    set fb [file join $::scratch ov36_both.raw]
    ov_both $fb 3.0
    set ::ov_said {}
    set r [ov_select $key $fb ac path]
    set st $::ase::ui::dlg($key,rselstatus)
    set sentence {The Waveform Viewer still shows the waveforms it showed, which are of another analysis. The plot button (~) here, or Ctrl-R in the viewer, brings them to this result.}
    check "OV36 the AC row of a file picked by path while the waveforms show the transient: the dialog and the CIW name the plot button with Ctrl-R (they named Ctrl-R alone), and no overlay" \
        [list $r [expr {[string first $sentence $st] >= 0}] [expr {[lsearch -exact $::ov_said $sentence] >= 0}] [string match *Alt-Shift-P* $st]] {1 1 1 0}
    pcall ase::ui::plot_outputs $key
    update
    set tilde [list [ov_shows $key] [ov_cur $key]]
    pcall ase::ui::dp_finish $key {v(b)}
    update
    check "OV36 ...the plot button does bring row A to it, read as its AC analysis; and a Direct Plot of v(b) reads the picked file as that AC analysis too, not as the transient the session plots, which the file also holds" \
        [list $tilde [ov_shows $key] [ov_cur $key]] [list [list v(a):6 {ov36_both.raw ac}] {v(b):6 v(a):6} {ov36_both.raw ac}]
    set fc [file join $::scratch ov36_ac3.raw]
    ov_ac $fc
    set r [ov_select $key $fc ac path]
    set how [ov_status_how $key]
    pcall ase::ui::plot_outputs $key
    update
    check "OV36 another AC file picked by path while the waveforms show an AC analysis and the session plots its transient: the dialog names all three gestures (it left the plot button out), and the plot button brings the waveforms to it (v(b) starts at 2 there)" \
        [list $r $how [ov_shows $key] [ov_cur $key]] [list 1 all {v(b):2 v(a):2} {ov36_ac3.raw ac}]
    check "OV36 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## -------------------------------------------------------------------------
    ## THE SECOND REVIEW (of the repairs above). What the two plots sent from
    ## the schematic do and say under a pick, each with the gesture after it.
    ## -------------------------------------------------------------------------
    ## a version left on the picked file in view: the pick, Alt-Shift-P (row A
    ## on the run of 01:02 and on the picked file), then the plot
    foreach plot {direct difference} {
        set key [ov36_own ov36h$plot tbov36h$plot]
        ov_select $key $f1 tran path
        ov_key $key <Alt-Shift-Key-P>
        ov_notice_close $key
        set was [list [ov_shows $key] [ov_noday [ov_names $key]] [ov36_copies $key]]
        set ::ov_said {}
        if {$plot eq {direct}} { pcall ase::ui::dp_finish $key {v(b)} } else { pcall ase::ui::pd_finish $key tran {*}[pd_picks tran v(b) v(a)] }
        update
        check "OV36 ($plot) a file picked by path, Alt-Shift-P, then the plot: the version of row A that shows the picked file in view keeps its plain name (it was renamed A@ov36_pick, kept on a second copy of the file beside the net just drawn from it), one kept copy is loaded, the session's run, and nothing is said of waveforms that stay, nor of digital waveforms (the run left none)" \
            [list $was [lindex [ov_shows $key] end] [lrange [ov_noday [ov_names $key]] end-1 end] [ov36_copies $key] [llength [ov36_dbs $key]] \
                  [concat [ov37_said {Direct Plot:*}] [ov37_said {Plot Difference:*}] [ov36_said {*digital waveforms*}]]] \
            [list {{{v(a):1 v(a):5:1+40}} {A@01:02 A} 1} {v(a):1 v(a):5:1+40} {A@01:02 A} 1 2 {}]
        ov_key $key <Key-u>
        set afteru [list [ov_shows $key] [ov_noday [ov_names $key]] [ov36_copies $key]]
        set lay0 [wviewer::layout_for $key]
        ov_key $key <Alt-Shift-Key-P>
        set again [expr {[wviewer::layout_for $key] eq $lay0}]
        ov_notice_close $key
        ov_key $key <Control-Key-r>
        check "OV36 ($plot) ...a real u takes what was plotted out and leaves the two versions as they were; a real Alt-Shift-P adds nothing; a real Ctrl-R leaves row A alone on the picked file, and that file alone loaded" \
            [list $afteru $again [ov_shows $key] [ov_noday [ov_names $key]] [ov36_dbs $key]] \
            [list {{{v(a):1 v(a):5:1+40}} {A@01:02 A} 1} 1 v(a):5 A ov36_pick.raw]
        check "OV36 no background error" $::ov_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }

    ## an expression waveform among the ones let go: row A and the difference b
    ## minus a from the session's run (it ends at -1), both left on that run by
    ## a pick. Let go by the plot (the picked file deleted, so the plot reads
    ## the run), and by the dialog (the last run selected again)
    foreach door {plot dialog} {
        set key [ov36_own ov36j$door tbov36j$door]
        pcall ase::ui::pd_finish $key tran {*}[pd_picks tran v(b) v(a)]
        update
        ov_tran $f2 10e-9 5.0
        ov_select $key $f2 tran path
        set was [list [ov_noday [ov_names $key]] [ov33_exprs $key]]
        set ::ov_said {}
        if {$door eq {plot}} {
            file delete -force $f2
            pcall ase::ui::dp_finish $key {v(b)}
        } else {
            ov_select $key $::ov_raw tran lastrun
        }
        update
        check "OV36 ($door) fixture: row A and the difference of two nets, both left on the session's run by a pick. Let go again, the difference has its plain name and still draws (its strip stood empty until the next u, plot or Ctrl-R: the vector was made in the copy that went), and nothing says it is empty" \
            [list $was [lrange [ov_noday [ov_names $key]] end-1 end] [ov33_exprs $key] [pcall wviewer::held_traces $key] [ov36_said {*is empty*}]] \
            [list {{v(b)-v(a)@01:02 A@01:02} {{{v(b) v(a) -} 1 -1}}} {v(b)-v(a) A} {{{v(b) v(a) -} 0 -1}} 0 {}]
        ## the next gestures. After the plot, u takes the plotted net out; after
        ## the dialog, where nothing was plotted since, u takes the difference
        ## itself out (its own step) and U brings it back
        ov_key $key <Key-u>
        set afteru [ov33_exprs $key]
        ov_key $key <Shift-Key-U>
        check "OV36 ($door) ...and it draws after a real u (which, after the dialog, takes the difference out: its own step) and after a real U" \
            [list $afteru [ov33_exprs $key]] \
            [list [expr {$door eq {plot} ? {{{v(b) v(a) -} 0 -1}} : {}}] {{{v(b) v(a) -} 0 -1}}]
        check "OV36 no background error" $::ov_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }

    ## a run that left a digital database: the two plots sent from the
    ## schematic say what the plot button says of it, once for a plot that read
    set key [ov_session ov36y tbov36y {{name A expr v(a) save 1 plot 1}} 1.0]
    set f [open [file join [file dirname $::ov_raw] tbov36y_ase_evt.vcd] w]
    puts -nonewline $f "\$timescale 1ns \$end\n\$scope module top \$end\n\$var wire 1 ! dq \$end\n\$upscope \$end\n\$enddefinitions \$end\n#0\n0!\n#5\n1!\n#10\n0!\n"
    close $f
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    set own [ov36_dbs $key]
    ov_select $key $f1 tran path
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(b)}
    update
    ## (the databases with the number of a kept copy taken off its name)
    set dp [list [lmap d [ov36_dbs $key] {regsub {@held[0-9]+$} $d {@held}}] [ov36_said {*digital waveforms*}]]
    ## the viewer shows the picked file now: the difference makes no load
    set ::ov_said {}
    pcall ase::ui::pd_finish $key tran {*}[pd_picks tran v(b) v(a)]
    update
    set noload [ov36_said {*digital waveforms*}]
    ## the dialog's select once more, so the difference makes a load of its own
    ov_select $key $f1 tran path
    set ::ov_said {}
    pcall ase::ui::pd_finish $key tran {*}[pd_picks tran v(a) v(b)]
    update
    set digital {The run's digital waveforms are not drawn from a picked file: select Last run in Results > Select and plot again to see them}
    check "OV36 a session whose run left a digital database, a file picked by path, then a Direct Plot: the run's digital database goes, and the CIW says once that the run's digital waveforms are not drawn from a picked file and how to see them again (it said nothing); a difference that makes no load says nothing; one that reads the picked file says it once" \
        [list $own $dp $noload [ov36_said {*digital waveforms*}]] \
        [list {tbov36y_ase.raw tbov36y_ase_evt.vcd} \
              [list {ov36_pick.raw tbov36y_ase.raw@held} [list "ase: Direct Plot read ov36_pick.raw, the file picked in Results > Select. $digital"]] {} \
              [list "ase: Plot Difference read ov36_pick.raw, the file picked in Results > Select. $digital"]]
    ## the cure the sentence names (the select makes the difference read)
    ov_select $key $::ov_raw tran lastrun
    set ::ov_said {}
    pcall ase::ui::pd_finish $key tran {*}[pd_picks tran v(b) v(a)]
    update
    pcall ase::ui::dp_finish $key {v(a)}
    update
    check "OV36 ...and with Last run selected again a difference and a Direct Plot read the run with its digital database, and say nothing of digital waveforms" \
        [list [expr {[lsearch -exact [ov36_dbs $key] tbov36y_ase_evt.vcd] >= 0}] [ov_cur $key] [ov36_said {*digital waveforms*}]] \
        [list 1 {tbov36y_ase.raw tran} {}]
    check "OV36 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## the picked file written again without the analysis it was picked as: a
    ## Direct Plot draws nothing from the copy in memory
    set key [ov36_own ov36u tbov36u]
    set f5 [file join $::scratch ov36_chg2.raw]
    ov_tran $f5 10e-9 5.0
    ov_select $key $f5 tran path
    file stat $f5 chg0
    ov_ac $f5
    file mtime $f5 [expr {$chg0(mtime) + 30}]
    set steps [llength $::wviewer::undo_hist($key)]
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(b)}
    update
    check "OV36 the picked file written again with an AC analysis alone, then a Direct Plot of v(b): nothing is plotted (the net was drawn from the copy of the file still in memory, at 5, under a plain name), no undo step is taken, row A stays on the run under its time, and the CIW says what the plot button says in that state" \
        [list [ov_shows $key] [ov_noday [ov_names $key]] [expr {[llength $::wviewer::undo_hist($key)] - $steps}] [ov36_said {ase: could not plot*}]] \
        [list v(a):1 A@01:02 0 [list {ase: could not plot from ov36_chg2.raw, the file picked in Results > Select: nothing was read as its tran analysis; the viewer shows what it showed. Pick a result again in Results > Select.}]]
    ov_tran $f5 10e-9 7.0
    file mtime $f5 [expr {$chg0(mtime) + 60}]
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(b)}
    update
    check "OV36 ...the file written again as a transient (v(b) starts at 7): the same Direct Plot draws the net from it and says nothing of a file that could not be plotted" \
        [list [ov_shows $key] [ov36_said {ase: could not plot*}]] {{v(b):7 v(a):1} {}}
    check "OV36 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## a net the session's own run holds and the picked file lacks (the run
    ## holds v(c), the picked file does not)
    set key [ov_session ov36t tbov36t {{name A expr v(a) save 1 plot 1}} 1.0 {} 1]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    ov_select $key $f1 tran path
    set from {; it was read from ov36_pick.raw, the file picked in Results > Select: select Last run in Results > Select to plot from the session's run}
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(c)}
    update
    set dp [ov36_said {ase: cannot plot*}]
    set ::ov_said {}
    set r [pcall ase::ui::pd_finish $key tran {*}[pd_picks tran v(c) v(a)]]
    update
    check "OV36 a file picked by path that lacks a net the session's run holds: a Direct Plot of that net and a difference with it are refused in a sentence that names the picked file and the cure (they said 'unknown token' and nothing of the picked file)" \
        [list $dp $r [ov36_said {ase: Plot Difference*not plotted*}]] \
        [list [list "ase: cannot plot 'v(c)': unknown token 'v(c)' (not an operator/function, number or raw variable)$from"] 0 \
              [list "ase: Plot Difference (transient) — c minus a not plotted: Cannot plot: unknown token 'vt(c)' (not an operator/function, number or raw variable)$from"]]
    ## the cure it names, and the sentence with no pick
    ov_select $key $::ov_raw tran lastrun
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(c)}
    pcall ase::ui::dp_finish $key {v(zz)}
    pcall ase::ui::pd_finish $key tran {*}[pd_picks tran v(zz) v(a)]
    update
    check "OV36 ...with Last run selected again the same Direct Plot draws the net from the run; and a net no result holds is refused there, by a Direct Plot and by a difference, in the sentence as it was, with no word of a picked file" \
        [list [expr {[lsearch -exact [join [ov_shows $key]] v(c):1] >= 0}] [ov36_said {ase: cannot plot*}] [ov36_said {ase: Plot Difference*not plotted*}]] \
        [list 1 [list {ase: cannot plot 'v(zz)': unknown token 'v(zz)' (not an operator/function, number or raw variable)}] \
              [list {ase: Plot Difference (transient) — zz minus a not plotted: Cannot plot: unknown token 'vt(zz)' (not an operator/function, number or raw variable).}]]
    check "OV36 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## the click on a device pin in Direct Plot asks the file the plot will
    ## read whether it holds the current. Naming a pin needs a schematic, so
    ## the namer alone answers a fixed vector here; the gate, the queue and the
    ## sentence are the product's. `path` is written as a transient with v(a),
    ## v(b) and, when asked, the terminal current i(r9:n1)
    proc ov36_curfile {path withcur} {
        set f [open $path w]
        fconfigure $f -translation binary
        set nv [expr {3 + ($withcur ? 1 : 0)}]
        set hdr "Title: ov fixture\nDate: Thu Nov 26 00:00:00  2026\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: $nv\nNo. Points: 5\nVariables:\n\t0\ttime\ttime\n\t1\tv(a)\tvoltage\n\t2\tv(b)\tvoltage\n"
        if {$withcur} { append hdr "\t3\ti(r9:n1)\tcurrent\n" }
        puts -nonewline $f "${hdr}Binary:\n"
        for {set i 0} {$i < 5} {incr i} {
            set row [list [expr {2.5e-9 * $i}] [expr {0.25 * $i}] [expr {1.0 - 0.25 * $i}]]
            if {$withcur} { lappend row 1e-3 }
            puts -nonewline $f [binary format q$nv $row]
        }
        close $f
    }
    ## one click on the pin in the mode as Direct Plot arms it -> what it queued
    proc ov36_pinclick {key} {
        array unset ::ase::ui::sod $key,*
        array set ::ase::ui::sod [list $key,flavor {save 0 plot 1} $key,mode plot $key,count 0 $key,queue {} $key,qcolors {}]
        set ::ov_said {}
        pcall ase::ui::sod_terminal_pick $key [dict create instname R9 pinname n1 inst 0 pin 0 others {}]
        set q $::ase::ui::sod($key,queue)
        array unset ::ase::ui::sod $key,*
        return $q
    }
    rename ::ase::ui::sod_terminal_resolve ::ase::ui::ov36_resolve_orig
    proc ::ase::ui::sod_terminal_resolve {key term} { return [dict create ok 1 tokens {r9:n1} label {R9 pin n1} caution {}] }
    set fwith [file join $::scratch ov36_withcur.raw]
    set fwithout [file join $::scratch ov36_nocur.raw]
    ov36_curfile $fwith 1
    ov36_curfile $fwithout 0
    set key [ov_session ov36i tbov36i {{name A expr v(a) save 1 plot 1}} 1.0]
    set q0 [ov36_pinclick $key]
    set s0 [ov36_said {ase: terminal current*}]
    pcall ase::result_sel_note $key $fwith
    pcall ase::ui::rsel_note $key $fwith tran path
    set q1 [ov36_pinclick $key]
    set s1 [ov36_said {ase: terminal current*}]
    pcall ase::result_sel_note $key $fwithout
    pcall ase::ui::rsel_note $key $fwithout tran path
    ov36_curfile $::ov_raw 1
    set q2 [ov36_pinclick $key]
    rename ::ase::ui::sod_terminal_resolve {}
    rename ::ase::ui::ov36_resolve_orig ::ase::ui::sod_terminal_resolve
    check "OV36 a Direct Plot click on a device pin. No pick, the session's run does not hold the current: nothing is queued and the click says to save it and run again. The picked file holds it: it is queued (it was refused with 'run again'). The session's run holds it and the picked file does not: nothing is queued (it was, and the plot then failed), and the click names the picked file and the cure" \
        [list $q0 $s0 $q1 $s1 $q2 [ov36_said {ase: terminal current*}]] \
        [list {} [list {ase: terminal current 'i(r9:n1)' is not in this session's results — pick it under Outputs > To Be Saved > Select On Design and run again}] \
              {i(r9:n1)} {} {} \
              [list {ase: terminal current 'i(r9:n1)' is not in ov36_nocur.raw, the file picked in Results > Select: select Last run in Results > Select to plot from the session's run}]]
    check "OV36 no background error" $::ov_bg {}
    catch {ase::session_close $key}
    ## ...and in a session that never ran there is no Last run to select (the
    ## check of the third round, P3-4): the click names a cure that can be done
    rename ::ase::ui::sod_terminal_resolve ::ase::ui::ov36_resolve_orig
    proc ::ase::ui::sod_terminal_resolve {key term} { return [dict create ok 1 tokens {r9:n1} label {R9 pin n1} caution {}] }
    set key [ov_session ov36i2 tbov36i2 {{name A expr v(a) save 1 plot 1}} {}]
    pcall ase::result_sel_note $key $fwithout
    pcall ase::ui::rsel_note $key $fwithout tran path
    set q3 [ov36_pinclick $key]
    rename ::ase::ui::sod_terminal_resolve {}
    rename ::ase::ui::ov36_resolve_orig ::ase::ui::sod_terminal_resolve
    check "OV36 the same click in a session that never ran, the picked file without the current: nothing is queued, and the click names the picked file and what such a session can do, save the current and run (it said to select Last run, which the dialog does not offer there)" \
        [list [pcall ase::live_rawfile $key] [file tail [pcall ase::ui::plot_picked $key]] $q3 [ov36_said {ase: terminal current*}]] \
        [list {} ov36_nocur.raw {} \
              [list {ase: terminal current 'i(r9:n1)' is not in ov36_nocur.raw, the file picked in Results > Select — pick it under Outputs > To Be Saved > Select On Design and run}]]
    check "OV36 no background error" $::ov_bg {}
    catch {ase::session_close $key}

    ## a digital waveform left on an earlier run is no waveform of another
    ## analysis: a plot of the run in view lets nothing go. The run of 01:02
    ## with top.dq added by hand; the next run is plotted under Replace, which
    ## leaves top.dq on the run of 01:02; then a Direct Plot from the run in view
    set t0 [clock scan 01:02:10]
    set key [ov38_mixed ov36c tbov36c $t0 $t0]
    ov_rerun 2.0 1200 1
    ov38_vcd $::ov38_vcdfile [expr {$t0 + 1200}]
    ov_finished $key
    pcall ase::ui::auto_plot_idle $key
    update
    set was [ov_noday [ov_names $key]]
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(b)}
    update
    check "OV36 a digital waveform left on the run of 01:02 by the next run's plot, then a Direct Plot of v(b) from the run in view: the digital waveform stays on its run, and no line says that it shows the result again" \
        [list $was [lsort [ov_noday [ov_names $key]]] [ov36_said {*another analysis*}]] [list {A top.dq@01:02} {A top.dq@01:02 v(b)} {}]
    check "OV36 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## -------------------------------------------------------------------------
    ## THE CHECK OF THE THIRD ROUND (P3-2). A SAVED result selected in Results >
    ## Select, and no file picked by path: a Direct Plot reads it as the
    ## analysis of the row the dialog chose, as the plot button does.
    ## -------------------------------------------------------------------------
    ## per strip: whether its X is logarithmic, and the X window it shows
    proc ov36_xs {key} {
        set o {}
        set gi 0
        foreach G [ov_gs $key] {
            lappend o [list [wviewer::dget $G logx 0] {*}[ov_x $key $gi]]
            incr gi
        }
        return $o
    }
    ## the analyses the waveforms of the window show, each once
    proc ov36_types {key} {
        if {[catch {xschem new_schematic switch [ov_drw $key]} e]} { return ERR:$e }
        return [pcall wviewer::shown_types $key]
    }
    set an_ac {{type op enabled 1} {type dc enabled 0} {type ac enabled 1 start 1 stop 1e6 points 10} {type tran enabled 0 stop 10n step 100p}}
    set an_tr {{type op enabled 1} {type dc enabled 0} {type ac enabled 0 start 1 stop 1e6 points 10} {type tran enabled 1 stop 10n step 100p}}
    ## a saved result of ANOTHER analysis. The session's AC run of 01:10:00 is
    ## saved as `acgold` (v(b) starts at 2 there); the session then plots its
    ## transient again, and its run of 01:15:00 (v(b) starts at 3) is plotted
    set key [ov36_own ov36s tbov36s]
    pcall ase::session_update $key [dict replace [ase::session_state $key] analyses $an_ac]
    ov_ac $::ov_raw
    file mtime $::ov_raw [clock scan 01:10:00]
    ov_finished $key
    pcall ase::saved_save $key acgold {} {} 0
    set sraw [ov_saved_raw $key acgold]
    pcall ase::session_update $key [dict replace [ase::session_state $key] analyses $an_tr]
    ov_tran $::ov_raw 10e-9 3.0
    file mtime $::ov_raw [clock scan 01:15:00]
    ov_finished $key
    pcall ase::ui::plot_outputs $key
    update
    set r [ov_select $key $sraw ac saved]
    ## (the state the plot starts from: the saved result is there and was
    ## selected, row A stays on the run of 01:15, kept, the dialog names Ctrl-R
    ## alone, no file picked by path is in force, the row noted is the AC one
    ## and the session plots its transient)
    set sel [list [expr {$sraw ne {}}] $r [ov_shows $key] [ov_noday [ov_names $key]] [pcall wviewer::held_traces $key] [ov_status_how $key] \
                  [pcall ase::ui::plot_picked $key] [lindex [pcall ase::ui::rsel_noted $key] 1] [pcall ase::plot_sim_type [ase::session_state $key]]]
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(b)}
    update
    check "OV36 a session that plots its transient, row A on its run of 01:15; an AC result it saved earlier is selected in Results > Select, which leaves row A on the run (no file picked by path is in force); then a Direct Plot of v(b): the net and row A both show the saved AC result, no waveform is kept, every waveform is of one analysis and every strip shows hertz on a logarithmic axis over 0 to 6 decades (the net, and since issue 1987 row A's strip too, which stood on its linear X from 1 to 1e6), and one line in the CIW says that the waveform left on the earlier run shows the result read (read as the transient the session plots, the saved file gave nothing: the net was drawn from the AC data in view beside row A kept on the transient, hertz beside seconds in one window, and nothing was said)" \
        [list $sel [ov_shows $key] [ov_noday [ov_names $key]] [pcall wviewer::held_traces $key] [ov36_types $key] [ov36_xs $key] \
              [ov36_said {Direct Plot:*}]] \
        [list {1 1 v(a):3 A@01:15 1 reload {} ac tran} {v(b):2 v(a):2} {v(b) A} 0 ac {{1 0.0 6.0} {1 0.0 6.0}} \
              [list {Direct Plot: the result read is of another analysis, so 1 trace kept on an earlier run shows it again.}]]
    ## the next gestures
    ov_key $key <Key-u>
    set afteru [list [ov_shows $key] [ov_noday [ov_names $key]] [pcall wviewer::held_traces $key]]
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(b)}
    update
    check "OV36 ...a real u takes the net out and leaves row A on the AC result, not kept; the same Direct Plot again draws the net from it and says the line no more" \
        [list $afteru [ov_shows $key] [ov36_types $key] [ov36_said {*another analysis*}]] \
        [list {v(a):2 A 0} {v(b):2 v(a):2} ac {}]
    check "OV36 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    ## ...and NOT at a result that holds the analysis the session plots (the
    ## review of the driver's repairs, R4-2 and R4-8). The run of 01:15:00 wrote
    ## a transient (v(b) starts at 3) and an AC analysis (v(b) starts at 6);
    ## row A is plotted from the transient, and the AC row of the last run is
    ## the one selected. A Direct Plot reads the transient the session plots,
    ## as a Plot Difference does: following the row, the two gestures switched
    ## the viewer between the analyses by turns
    set key [ov36_own ov36s3 tbov36s3]
    ov_both $::ov_raw 3.0
    file mtime $::ov_raw [clock scan 01:15:00]
    ov_finished $key
    pcall ase::ui::plot_outputs $key
    update
    set r [ov_select $key $::ov_raw ac lastrun]
    set sel [list $r [ov_shows $key] [ov_noday [ov_names $key]] [pcall ase::ui::plot_picked $key] [lrange [pcall ase::ui::rsel_noted $key] 1 2]]
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(b)}
    update
    check "OV36 ...not at a result that holds the session's analysis too: a run that wrote a transient and an AC analysis, row A from its transient, the AC row of the last run selected in Results > Select, then a Direct Plot of v(b): the plot reads the transient the session plots, the net and row A both show it in seconds, no waveform is kept and nothing is said of another analysis (following the row here, a Direct Plot and a Plot Difference switched the viewer by turns)" \
        [list $sel [ov_shows $key] [ov_noday [ov_names $key]] [pcall wviewer::held_traces $key] [ov36_types $key] [ov36_xs $key] \
              [ov36_said {Direct Plot:*}]] \
        [list {1 v(a):3 A@01:15 {} {ac lastrun}} {v(b):3 v(a):3} {v(b) A} 0 tran {{0 0.0 1e-8} {0 0.0 1e-8}} {}]
    check "OV36 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    ## the control: a saved result of the SAME analysis. Run 1 (01:02:10, v(b)
    ## starts at 1) is saved as `trgold`; run 2 (01:15:10, v(b) starts at 3) is
    ## plotted; the saved result is selected, and then a Direct Plot of v(b)
    set key [ov36_own ov36s2 tbov36s2]
    pcall ase::saved_save $key trgold {} {} 0
    set sraw [ov_saved_raw $key trgold]
    ov_rerun 3.0 780
    ov_finished $key
    pcall ase::ui::plot_outputs $key
    update
    set r [ov_select $key $sraw tran saved]
    set sel [list $r [ov_shows $key] [ov_noday [ov_names $key]] [lindex [pcall ase::ui::rsel_noted $key] 1]]
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(b)}
    update
    check "OV36 control, as before the repair (this row passes on the tree before it too): a saved result of the analysis the session plots is selected, then a Direct Plot of v(b): the net is drawn from the saved result, row A stays on the run of 01:15 under its time, kept, every strip shows seconds, and no line says a waveform follows another analysis" \
        [list $sel [ov_shows $key] [ov_noday [ov_names $key]] [pcall wviewer::held_traces $key] [ov36_types $key] [ov36_xs $key] \
              [ov36_said {*another analysis*}]] \
        [list {1 v(a):3 A@01:15 tran} {v(b):1 v(a):3} {v(b) A@01:15} 1 tran {{0 0.0 1e-8} {0 0.0 1e-8}} {}]
    check "OV36 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    ## ...and NOT for a row of a file that lies inside a saved result's folder
    ## (the review of the driver's repairs, R4-2). Run 1 (01:02:10, v(b) starts
    ## at 1) is saved as `gold`; a file that holds an AC analysis is put into
    ## gold's folder and picked by its path; run 2 (01:15:10, v(b) starts at 3)
    ## is plotted. ASE-L takes such a path for the saved result it lies in: no
    ## file picked by path is in force and the plots read gold's own results
    ## file, while the row noted is the AC one. A Direct Plot reads gold's file
    ## as the transient it holds: following the row it read that file "as ac",
    ## found nothing, and drew the net from the AC data in view beside row A
    ## kept on the transient
    set key [ov36_own ov36s5 tbov36s5]
    pcall ase::saved_save $key gold {} {} 0
    set sraw [ov_saved_raw $key gold]
    set inside [file join [file dirname $sraw] other.raw]
    if {$sraw ne {}} {
        ov_ac $inside
        file mtime $inside [clock scan 01:05:00]
    }
    ov_rerun 3.0 780
    ov_finished $key
    pcall ase::ui::plot_outputs $key
    update
    set r [ov_select $key $inside ac path]
    set sel [list [expr {$sraw ne {}}] $r [ov_shows $key] [ov_noday [ov_names $key]] [pcall ase::ui::plot_picked $key] [lrange [pcall ase::ui::rsel_noted $key] 1 2] \
                  [expr {[pcall ase::last_rawfile $key] eq $sraw}] [pcall calc::raw_analyses $sraw] [ov_cur $key]]
    set ::ov_said {}
    pcall ase::ui::dp_finish $key {v(b)}
    update
    check "OV36 ...nor for a row of a file inside a saved result's folder: a saved transient result, a file of an AC analysis in its folder picked by path in Results > Select (no pick is in force: the plots read the saved result's own file, which holds the transient alone; the row noted is the AC one), then a Direct Plot of v(b): the saved result's file is read as the transient, the net shows the saved run beside row A on the run of 01:15, kept, every strip shows seconds, and nothing is said of another analysis (following the row, the saved file was read as an AC analysis and gave nothing: the net was drawn from the other file's AC data, hertz beside seconds in one window)" \
        [list $sel [ov_shows $key] [ov_noday [ov_names $key]] [pcall wviewer::held_traces $key] [ov36_types $key] [ov36_xs $key] [ov_cur $key] \
              [ov36_said {*another analysis*}]] \
        [list {1 1 v(a):3 A@01:15 {} {ac path} 1 tran {other.raw ac}} {v(b):1 v(a):3} {v(b) A@01:15} 1 tran {{0 0.0 1e-8} {0 0.0 1e-8}} {tbov36s5_ase.raw tran} {}]
    check "OV36 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    ## A FINISHED RUN OF THE ANALYSIS THE KEPT WAVEFORMS SHOW, while a result of
    ## another analysis is the data in view (the review of the driver's
    ## repairs, R4-3). The session's AC run of 01:10:00 is saved as `acgold`;
    ## its transient run of 01:15:00 (v(b) starts at 3) gives row A and a net
    ## plotted by hand; the saved AC result is selected, which leaves both on
    ## the transient. Then the transient run of 01:20:00 (v(b) starts at 4)
    ## finishes with Auto Plot on, under Replace. The keep of that plot asks
    ## the data in view, which is the AC result, and lets the two go to the new
    ## run: that is how it was before the line existed. The line "of another
    ## analysis" would be false of two transient waveforms shown a transient
    set key [ov36_own ov36s4 tbov36s4]
    pcall ase::session_update $key [dict replace [ase::session_state $key] analyses $an_ac]
    ov_ac $::ov_raw
    file mtime $::ov_raw [clock scan 01:10:00]
    ov_finished $key
    pcall ase::saved_save $key acgold {} {} 0
    set sraw [ov_saved_raw $key acgold]
    pcall ase::session_update $key [dict replace [ase::session_state $key] analyses $an_tr]
    ov_tran $::ov_raw 10e-9 3.0
    file mtime $::ov_raw [clock scan 01:15:00]
    ov_finished $key
    pcall ase::ui::plot_outputs $key
    pcall ase::ui::dp_finish $key {v(b)}
    update
    set r [ov_select $key $sraw ac saved]
    set sel [list [expr {$sraw ne {}}] $r [ov_shows $key] [ov_noday [ov_names $key]] [pcall wviewer::held_traces $key] [ov_cur $key]]
    pcall ase::ui::set_plot_dest $key replace
    pcall ase::ui::set_plot_after_sim $key 1
    ov_tran $::ov_raw 10e-9 4.0
    file mtime $::ov_raw [clock scan 01:20:00]
    set ::ov_said {}
    ov_finished $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    check "OV36 row A and a net plotted by hand, both of the transient run of 01:15; a saved AC result selected in Results > Select, which leaves them on that run with the AC result in view; Auto Plot on, Replace; the transient run of 01:20 finishes: both show the new run under their plain names, none kept. That move is older than the line (the keep asks the data in view) and stays; only the silence is new: NO line speaks of another analysis, for the waveforms showed a transient and the run read is a transient (the line was said of them: 2 traces)" \
        [list $sel [ov_shows $key] [ov_noday [ov_names $key]] [pcall wviewer::held_traces $key] [ov36_types $key] [ov36_xs $key] [ov_cur $key] \
              [ov36_said {*another analysis*}]] \
        [list {1 1 {v(b):3 v(a):3} {v(b)@01:15 A@01:15} 2 {tbov36s4_ase.raw ac}} {v(b):4 v(a):4} {v(b) A} 0 tran {{0 0.0 1e-8} {0 0.0 1e-8}} {tbov36s4_ase.raw tran} {}]
    check "OV36 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}

    ## two parts of the plot button's sentences (rows for the second review).
    ## A session that plots an operating point only: the analysis in the
    ## sentence is the picked row's, not the session's
    set key [ov_session ov36a tbov36a {{name A expr v(a) save 1 plot 1}} 1.0 \
               {{type op enabled 1} {type dc enabled 0} {type ac enabled 0} {type tran enabled 0 stop 10n step 100p}}]
    set f6 [file join $::scratch ov36_chg3.raw]
    ov_tran $f6 10e-9 5.0
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::clear_all $key
    ov_select $key $f6 tran path
    pcall ase::ui::plot_outputs $key
    update
    set drew [ov_shows $key]
    file stat $f6 chg0
    ov_ac $f6
    file mtime $f6 [expr {$chg0(mtime) + 30}]
    set ::ov_said {}
    set r [pcall ase::ui::plot_outputs $key]
    update
    check "OV36 a session that plots an operating point only, a transient picked by path and plotted, then written again with an AC analysis alone: the plot button moves nothing and says that nothing was read as the transient the file was picked as" \
        [list [pcall ase::plot_sim_type [ase::session_state $key]] $drew $r [ov_shows $key] [ov36_said {ase: could not plot*}]] \
        [list op v(a):5 1 v(a):5 [list {ase: could not plot from ov36_chg3.raw, the file picked in Results > Select: nothing was read as its tran analysis; the viewer shows what it showed. Pick a result again in Results > Select.}]]
    set ::ov_said {}
    ov_key $key <Control-Key-r>
    check "OV36 ...and a real Ctrl-R after it says the same of the file" \
        [list [ov_shows $key] [llength [ov36_said {wviewer: could not reload ov36_chg3.raw: nothing was read as its tran analysis*}]]] {v(a):5 1}
    check "OV36 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    ## ...and a session whose results are older than its netlist has no Values
    ## of its own to speak of (fixture: its netlist is written after its run)
    set key [ov36_own ov36b tbov36b]
    set deck [pcall ase::deck_file [ase::session_state $key]]
    set f [open $deck w] ; puts $f "* deck" ; close $f
    file mtime $deck [clock scan 01:10:00]
    ov_select $key $f1 tran path
    set ::ov_said {}
    set r [pcall ase::ui::plot_outputs $key]
    update
    check "OV36 a session whose results are older than its netlist, a file picked by path, the plot button: row A is drawn from the picked file, its Value is empty, and the CIW says there are no Values because the session has no results of its own (not that they are the last run's)" \
        [list [pcall ase::results_stale $key] [pcall ase::has_results $key] $r [ov_shows $key] [ov36_values $key] [ov36_said {ase: plotted from*}]] \
        [list 1 0 1 v(a):5 {{}} \
              [list {ase: plotted from ov36_pick.raw, the file picked in Results > Select; there are no Values, because the session has no results of its own}]]
    ## the next gesture: the netlist's run finishes (run 2), and the button
    ## plots it with its Values
    ov_rerun 2.0 600
    ov_finished $key
    set ::ov_said {}
    pcall ase::ui::plot_outputs $key
    update
    check "OV36 ...and after the next run the plot button draws that run and says nothing of a picked file" \
        [list [pcall ase::results_stale $key] [ov_shows $key] [ov36_said {*picked in Results > Select*}]] {0 v(a):2 {}}
    ## the session's own results file that gives nothing to read: the dialog's
    ## note names the AC row of the last run (the two records its commit
    ## writes), and the file holds a transient alone
    pcall ase::result_sel_note $key {}
    pcall ase::ui::rsel_note $key $::ov_raw ac lastrun
    set ::ov_said {}
    set r [pcall ase::ui::plot_outputs $key]
    update
    check "OV36 the session's own results file asked as the AC analysis the dialog's row names, which it does not hold: the plot button moves nothing and says so, naming that analysis and no picked file" \
        [list $r [ov_shows $key] [ov36_said {ase: could not plot*}]] \
        [list 1 v(a):2 [list {ase: could not plot from tbov36b_ase.raw: nothing was read as its ac analysis; the viewer shows what it showed. Run the simulation again, or pick a result in Results > Select.}]]
    ## ...the same press with no row ticked (the check of the third round,
    ## X3-5): under Replace such a press takes ASE-L's row out before anything
    ## is read, so the viewer does not show what it showed. The row is ticked
    ## again for the rows below
    set st [ase::session_state $key]
    pcall ase::session_update $key [dict replace $st outputs {{name A expr v(a) save 1 plot 0}}]
    set ::ov_said {}
    set r [pcall ase::ui::plot_outputs $key]
    update
    pcall ase::session_update $key $st
    check "OV36 ...the same press with row A's Plot unticked: the press takes row A out of the viewer, says that no output has Plot ticked, and its sentence about the file that gave nothing does not say that the viewer shows what it showed (it said so of a viewer it had just emptied)" \
        [list $r [ov_names $key] [llength [ov36_said {ase: no waveform output has Plot ticked*}]] [ov36_said {ase: could not plot*}]] \
        [list 1 {} 1 [list {ase: could not plot from tbov36b_ase.raw: nothing was read as its ac analysis. Run the simulation again, or pick a result in Results > Select.}]]
    ## ...and a session set to plot an operating point only has no sweep to
    ## read: that is not a file that could not be plotted
    pcall ase::result_sel_forget $key
    set st [ase::session_state $key]
    dict set st analyses {{type op enabled 1} {type dc enabled 0} {type ac enabled 0} {type tran enabled 0 stop 10n step 100p}}
    pcall ase::session_update $key $st
    set ::ov_said {}
    pcall ase::ui::plot_outputs $key
    update
    check "OV36 ...the same session set to plot an operating point only: the button says there is no sweep to plot, and not that the file could not be plotted" \
        [list [llength [ov36_said {*no sweep*}]] [ov36_said {ase: could not plot*}]] {1 {}}
    check "OV36 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}
# =============================================================================
# OV31 -- THE SAME, BY THE REAL GESTURE: the Cadence profile's Ctrl-4 on the
# design canvas, a real click on a net's wire and ESC; then a real u on the
# viewer. Last of the bands: the profile it sources stays sourced.
# =============================================================================
## a schematic point -> pixels of the design canvas (X_TO_SCREEN, src/xschem.h)
proc ov_px {x y} {
    set xo [xschem get xorigin] ; set yo [xschem get yorigin]
    set z [xschem get zoom]
    if {$z == 0} { return {0 0} }
    return [list [expr {int(round(($x + $xo) / $z))}] [expr {int(round(($y + $yo) / $z))}]]
}
## a real key on the design canvas, the keyboard put there first
proc ov_dkey {ks {st 0}} {
    catch {xschem new_schematic switch .drw}
    update
    for {set i 0} {$i < 40} {incr i} {
        focus -force .drw ; update
        if {[focus -displayof .drw] eq {.drw}} break
        after 25
    }
    event generate .drw <KeyPress> -keysym $ks -state $st -x 300 -y 300 -when now
    update
}
## one real click at a schematic point: a motion (read back), a press, a release
set ::OVET 900000
proc ov_click {x y} {
    set p [ov_px $x $y]
    update
    event generate .drw <Motion> -x [lindex $p 0] -y [lindex $p 1]
    update
    set gx [xschem get mousex] ; set gy [xschem get mousey]
    if {abs($gx - $x) > 2 || abs($gy - $y) > 2} { lappend ::OVMISSED "wanted $x,$y got $gx,$gy" }
    incr ::OVET 5000
    event generate .drw <ButtonPress-1> -x [lindex $p 0] -y [lindex $p 1] -time $::OVET
    update
    event generate .drw <ButtonRelease-1> -x [lindex $p 0] -y [lindex $p 1] -state 256 -time [expr {$::OVET + 80}]
    update
}

group OV31 {
    set ::ov_rcrc [catch {source [file join $::repo src cadence_style_rc]} ::ov_rcerr]
    ## a sheet of three labelled wires in a library of its own, read after the
    ## profile, as a user's rc is read before a session exists
    set lib [file join $::scratch ovlib]
    file mkdir $lib
    set top [file normalize [file join $lib ovdp_top.sch]]
    set f [open $top w]
    puts $f {v {xschem version=3.4.8RC file_version=1.3}}
    foreach k {G K V S F E} { puts $f "$k {}" }
    set y 0
    foreach n {out in vb} {
        puts $f "N 0 $y 200 $y {}"
        puts $f "C {devices/lab_pin} 0 $y 0 0 {name=l$y sig_type=std_logic lab=$n}"
        set ovat($n) [list 100 $y]
        incr y 100
    }
    close $f
    set f [open [file join $::scratch library.defs] w]
    puts $f "DEFINE ovlib $lib"
    puts $f "DEFINE devices [file join $::repo xschem_libs_newsym devices]"
    close $f
    set ::XSCHEM_LIBRARY_DEFS [file join $::scratch library.defs]
    set ::library_registry_defs_only 1
    set ::XSCHEM_LIBRARY_PATH {}
    check "OV31 fixture: src/cadence_style_rc sourced, and binds Direct Plot on the design canvas; the sheet loads and resolves to a registered cellview" \
        [list $::ov_rcrc [expr {[bind .drw <Control-Key-4>] ne {}}] [catch {xschem load $top}] [pcall ase::design_of_path $top]] \
        {0 1 0 {ovlib ovdp_top schematic}}
    xschem zoom_full
    update
    set key [pcall ase::new_session ovlib ovdp_top schematic]
    set rundir [file normalize [file join $::scratch ovdp_run]]
    file mkdir $rundir
    set st [pcall ase::session_state $key]
    catch {
        dict set st rundir $rundir
        set rows {}
        foreach a [dict get $st analyses] { lappend rows [dict replace $a enabled [expr {[dict get $a type] in {op tran} ? 1 : 0}]] }
        dict set st analyses $rows
        dict set st outputs {{name OUT expr v(out) save 1 plot 1} {name IN expr v(in) save 1 plot 1}}
    }
    pcall ase::session_update $key $st
    set ::ov_raw [file join $rundir ovdp_top_ase.raw]
    ov_oiv $::ov_raw 1.0
    check "OV31 fixture: a session bound to the sheet plots its transient and finds the results file where a run leaves it" \
        [list [expr {[lindex [pcall ase::session_for_current] 0] eq $key}] [pcall ase::plot_sim_type [pcall ase::session_state $key]] [pcall ase::last_rawfile $key]] \
        [list 1 tran $::ov_raw]
    pcall wviewer::open $key
    ov_ready $key
    pcall wviewer::set_plot_mode multi $key
    pcall wviewer::clear_all $key
    pcall ase::ui::plot_outputs $key
    update
    pcall ase::ui::set_plot_after_sim $key 0
    ov_oiv_rerun 2.0 7
    pcall ase::ui::auto_plot_idle $key
    update
    set before [ov_shows $key v(vb)]
    set ::OVMISSED {}
    ov_dkey 4 4
    set mode {}
    catch {set mode $::ase::ui::sod($key,mode)}
    ov_click {*}$ovat(vb)
    ov_dkey Escape
    update
    check "OV31 fixture: OUT and IN plotted from run 1, run 2 plotted nothing; the profile's Ctrl-4 armed Direct Plot, and the click landed on VB's wire" \
        [list $before $mode $::OVMISSED] [list {v(in):1 v(out):1} plot {}]
    set nm [ov_names $key]
    check "OV31 ESC: OUT and IN stay on run 1, kept, their legend names end in the time of run 1's data, and VB is drawn from run 2" \
        [list [ov_shows $key v(vb)] [pcall wviewer::held_traces $key] [ov_cued $nm OUT] [ov_cued $nm IN]] {{v(vb):2 v(in):1 v(out):1} 2 1 1}
    ov_key $key <Key-u>
    check "OV31 a real u on the viewer takes the Direct Plot back: VB goes, OUT and IN stay on run 1, kept" \
        [list [ov_shows $key v(vb)] [pcall wviewer::held_traces $key]] {{v(in):1 v(out):1} 2}
    check "OV31 no background error" $::ov_bg {}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}
} else {
    puts "skip: OV1 to OV38 need a display (no Tk on this arm)"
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
