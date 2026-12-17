# tests/headless/test_wave_keep_selected_2161.tcl -- issue 2161: in the
# Waveform Viewer one key, Alt-Shift-D (Graph > `Keep Selected Only`), takes
# away every strip of the tab in view that holds no selected waveform. A strip
# that holds one stays whole. Nothing selected: nothing changes and the status
# line says so.
#
# The user's wish (10 December 2026): "if one (or more) waveforms is selected
# (nothing selected? then do nothing)), then when user presses the shortcut,
# leave only those strips hosting the selected waveforms and delete everything
# else". The key is the user's own choice: Alt-Shift-D when it does nothing in
# a viewer window, which bands N2161-A and N2161-K measure.
#
# Issue    doc/claude/issues/2161-*.md
# Code     src/wave_viewer.tcl wviewer::keep_selected_strips,
#          wviewer::keep_selected_strips_at, wviewer::keep_strips (the removal,
#          and the line of the session log), wviewer::install_default_binds,
#          wviewer::build_menubar
# Fixture  tests/headless/wave_xy_lib.tcl (its header)
#
# Bands (both arms)
#   N2161-A  the command asked of a viewer that is not there; the two binding
#            lines and where they stand; the profile's own lines of the chord
# Bands (display arm only)
#   N2161-K  THE KEY with real key presses on the plot: nothing selected, one
#            waveform selected, the walk of u and U, both keysym cases and Caps
#            Lock, the neighbours of the chord (Ctrl-Alt-Shift-D, Ctrl-Shift-D,
#            Ctrl-d, Alt-d) which do what they did
#   N2161-S  what stays: two strips of four, every strip selected, a waveform
#            selected by a real click, the zoom, the target strip, two
#            sub-windows, the markers, Shared X, and a strip nobody zoomed
#            stays automatic (a later, longer run is shown whole in it)
#   N2161-T  another tab and another viewer window are not read and not changed
#   N2161-M  the menu's entry, and a press that does nothing leaves the window
#            that was current
#   N2161-R  THE USER'S USE: a run plots the setup's outputs, the key keeps one
#            strip, the next run plots the setup again
#   N2161-F  a Graph > Axes... form left up on a strip the key takes away
#   N2161-P  the sentence stands on the status line, in view, with the readout;
#            it comes down when a waveform is clicked; a viewer dragged
#            narrower than the sentence shows it at once and keeps the
#            readout once the time it holds the line is over
#   N2161-C  Ctrl-D with Alt is no key of the viewer (stock settings): the
#            keyboard in the plot, and the user's road (the keyboard left in
#            the schematic window, the pointer in the plot), with Num Lock
#            and Caps Lock; Ctrl-D alone and Graph > Clear All as they were
#   N2161-D  THE USER'S SETTINGS (src/cadence_style_rc): on the schematic
#            window Alt-Shift-D is ASE-L's Plot Difference and Ctrl-Alt-D the
#            location note, exactly as before; in a viewer it is this key
# Band (display arm with the session log on: --logdir)
#   N2161-L  one line of the session log, none for a press of the key that did
#            nothing, the lines of the menu's entry, and a replay of each ends
#            on the same strips
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_wave_keep_selected_2161
#   tests/headless/run_suites.sh test_wave_keep_selected_2161
#   tests/headless/run_suites.sh --logdir test_wave_keep_selected_2161

source [file join [file dirname [info script]] scratch.tcl]
set scratch [test_scratch wave_keep_selected_2161]
source [file join [file dirname [info script]] wave_xy_lib.tcl]
set repo [file normalize [file join [file dirname [info script]] .. ..]]
proc ks_slurp {f} { set fd [open $f r] ; set t [read $fd] ; close $fd ; return $t }
proc ks_body {src name} {
    set i [string first "\nproc $name " $src]
    if {$i < 0} { return {} }
    set j [string first "\nproc " $src [expr {$i + 5}]]
    return [string range $src $i [expr {$j < 0 ? [string length $src] : $j}]]
}
set SENT_NONE {Keep Selected Only: click a waveform first}
set SENT_ALL  {Keep Selected Only: nothing else to remove}

group N2161-A {
    set r [pcall wviewer::keep_selected_strips no/such/viewer]
    check "N2161-A the command asked of a viewer that is not there: an empty answer, no error" $r {}
    check "N2161-A ...and by the canvas of no viewer: an empty answer" [pcall wviewer::keep_selected_strips_at .no.such.canvas] {}
    check "N2161-A ...and the command of the session log's line (wviewer::keep_strips) asked of a viewer that is not there: an empty answer, no error" \
        [pcall wviewer::keep_strips {0} no/such/viewer] {}
    set wsrc [ks_slurp [file join $repo src wave_viewer.tcl]]
    set idb [ks_body $wsrc wviewer::install_default_binds]
    set first {}
    foreach l [split $idb \n] {
        if {[regexp {^\s*bind WaveViewer (<[^>]*-Key-[dD]>|\$wv_keep)} $l -> s]} { lappend first $s }
    }
    check "N2161-A the tag's default for the chord is bound in both keysym cases, and the two are the FIRST bindings of the letter on the tag (a chord with Control that also matches them goes where it went: the later binding wins)" \
        [lrange $first 0 2] {<Alt-Shift-Key-D> {$wv_keep} <Control-Key-d>}
    check "N2161-A ...each runs the command for the canvas the key came to, and ends the event there" \
        [regexp -all {\{wviewer::keep_selected_strips_at %W; break\}} $idb] 3
    check "N2161-A Ctrl-D with Alt: three sequences that name the Alt (the lower-case letter as typed: plain, and with Caps Lock on, where it is typed with Shift, in either keysym) are bound on the tag to a script that only lets the key go on, so that the default of Ctrl-D (Clear All) does not answer them" \
        [list [regexp {foreach wv_alt \{<Control-Alt-Key-d> <Control-Alt-Shift-Lock-Key-d> <Control-Alt-Shift-Lock-Key-D>\}} $idb] \
              [regexp -all -line {^\s*bind WaveViewer \$wv_alt \{continue\}$} $idb] \
              [regexp -all {bind WaveViewer <Control-Key-d> \{wviewer::clear_all_at %W; break\}} $idb]] {1 1 1}
    set rc [ks_slurp [file join $repo src cadence_style_rc]]
    check "N2161-A the user's profile binds the chord on the SCHEMATIC canvas only (Plot Difference on Alt-Shift-D, the location note on Ctrl-Alt-D) and no key of the viewer's tag" \
        [list [regexp -all -line {^bind \.drw <Alt-Key-D>\s+\{ase::plot_difference_for_current tran; break\}$} $rc] \
              [regexp -all -line {^bind \.drw <Control-Alt-Key-d>\s+\{cadence::deeploc_note;\s+break\}$} $rc] \
              [regexp -all -line {^\s*bind WaveViewer} $rc]] {1 1 0}
}

if {!$GUI} {
    puts "skip: N2161-K, N2161-S, N2161-T, N2161-M, N2161-R, N2161-F, N2161-P, N2161-C and N2161-D need a display (the real viewer and real keys)"
    puts "skip: N2161-L rows need a display and the session log (--logdir)"
    ms_end
}

## four strips over the transient: {v(a)} {v(b) v(a)} {v(b), Log X} {v(a)};
## the history starts there
proc ks_base {sub} {
    set key [ms_session $sub tbms]
    ms_both $::ms_raw 1.0
    pcall wviewer::open $key
    ms_ready $key
    pcall wviewer::attach_raw $key $::ms_raw tran
    pcall wviewer::add_trace $key 0 v(a)
    foreach i {1 2 3} { pcall wviewer::add_graph $key }
    pcall wviewer::add_trace $key 1 v(b)
    pcall wviewer::add_trace $key 1 v(a)
    pcall wviewer::add_trace $key 2 v(b)
    pcall wviewer::add_trace $key 3 v(a)
    update
    ms_axis $key 2 {Log X}
    update
    pcall wviewer::clear_history $key
    return $key
}
## waveform ni of strip gi selected (-1: none), as a click on it leaves the strip
proc ks_sel {key gi ni} {
    set r [pcall wviewer::with_edit $key [list xschem setprop -fast rect 2 $gi hilight_wave $ni]]
    update
    return $r
}
proc ks_pairs {key} { return [pcall wviewer::selection_pairs [ms_drw $key]] }
## what a designer sees of the strips: per strip its traces and its Log X
proc ks_strips {key} { return [lmap s [ms_seen $key] {lrange $s 0 1}] }
proc ks_hist {key} { return [pcall wviewer::history_depth $key] }
## a real key on the plot: the keyboard there first, the pointer over strip 0
proc ks_press {key ks st} {
    lassign [ms_inpix $key 0] px py
    if {![ms_focus $key]} { return NOFOCUS }
    ms_ev $key <Motion> -x $px -y $py -state 0
    ms_ctx $key
    ms_ev $key <KeyPress> -keysym $ks -state $st -x $px -y $py
    ms_ev $key <KeyRelease> -keysym $ks -state $st -x $px -y $py
    ms_ctx $key
    return ok
}
## what the Command window was told (each line once, as it was handed over)
set ::ks_ciw {}
catch {trace add execution ::ciw_echo enter {apply {{cmd op} {lappend ::ks_ciw [lindex $cmd 1]}}}}
proc ks_told {pat} { return [llength [lsearch -all -glob $::ks_ciw $pat]] }
set ::ALT 8 ; set ::SHIFT 1 ; set ::LOCK 2 ; set ::CTRL 4 ; set ::NUM 16
## a pixel on the curve of the first waveform of strip gi ({}: none found)
proc ks_curve {key gi} {
    set drw [ms_drw $key]
    ms_ctx $key
    lassign [lindex [wviewer::strip_bands_px $drw] $gi] bx1 by1 bx2 by2
    foreach fx {0.50 0.40 0.60 0.30 0.70} {
        set x [expr {int($bx1 + $fx * ($bx2 - $bx1))}]
        for {set y [expr {int($by1) + 1}]} {$y < int($by2)} {incr y} {
            if {[wviewer::trace_at $drw $gi $x $y] == 0} { return [list $x $y] }
        }
    }
    return {}
}
## a pixel inside the plot box of strip gi with no curve within ten pixels above or below ({}: none found)
proc ks_empty {key gi} {
    set drw [ms_drw $key]
    ms_ctx $key
    lassign [lindex [wviewer::strip_bands_px $drw] $gi] bx1 by1 bx2 by2
    foreach fy {0.5 0.6 0.4 0.7 0.3} {
        foreach fx {0.2 0.8 0.3 0.7 0.5} {
            set x [expr {int($bx1 + $fx * ($bx2 - $bx1))}]
            set y [expr {int($by1 + $fy * ($by2 - $by1))}]
            if {![xschem get graph_plotbox_at $gi $x $y]} { continue }
            set free 1
            for {set dy -10} {$dy <= 10} {incr dy} {
                if {[wviewer::trace_at $drw $gi $x [expr {$y + $dy}]] >= 0} { set free 0 ; break }
            }
            if {$free} { return [list $x $y] }
        }
    }
    return {}
}
## a real click of the left button at a pixel of the plot (st: the modifiers held)
proc ks_click {key xy {st 0}} {
    lassign $xy x y
    ms_ev $key <Motion> -x $x -y $y -state $st
    ms_ev $key <ButtonPress-1> -x $x -y $y -state $st
    ms_ev $key <ButtonRelease-1> -x $x -y $y -state [expr {$st | 256}]
    ms_ctx $key
}
proc ks_pump {n} { for {set i 0} {$i < $n} {incr i} { update ; after 15 } }
## THE USER'S ROAD: the keyboard left in the schematic window, the pointer in
## the plot of the viewer (the viewer's context current). Answers where the
## keyboard is, whether the viewer's context is current, whether the pointer
## is over the viewer's canvas.
proc ks_door {key} {
    set drw [ms_drw $key]
    set top [winfo toplevel $drw]
    lassign [ms_inpix $key 0] px py
    raise . ; update
    event generate .drw <Motion> -warp 1 -x 60 -y 60 ; ks_pump 6
    raise $top ; update
    event generate $drw <Motion> -warp 1 -x $px -y $py ; ks_pump 6
    for {set i 0} {$i < 100} {incr i} {
        focus -force .drw ; update
        if {[focus -displayof .drw] eq {.drw}} { break }
        after 50
    }
    catch {xschem new_schematic switch $drw}
    ks_pump 2
    return [list [focus -displayof .drw] [expr {[xschem get current_win_path] eq $drw}] \
                 [expr {[winfo containing {*}[winfo pointerxy .]] eq $drw}]]
}
## a real key typed in that state: it goes to the schematic canvas
proc ks_door_key {ks st} {
    event generate .drw <KeyPress> -keysym $ks -state $st -x 40 -y 40 -when now
    event generate .drw <KeyRelease> -keysym $ks -state $st -x 40 -y 40 -when now
    update
}
## the five forms of Ctrl-Alt-D, the lower-case letter as typed: plain, with
## Num Lock on, with Caps Lock on (the letter is then typed with Shift; a
## server hands either keysym), with Caps Lock and Num Lock on.
## `event generate` takes the keysym from the state, so the two Caps Lock
## entries are ONE press typed twice; the sequence of the capital keysym is
## bound (row N2161-A reads it) and pressed by no row
set ::KS_CAD [list d [expr {$::CTRL | $::ALT}] d [expr {$::CTRL | $::ALT | $::NUM}] \
                   d [expr {$::CTRL | $::ALT | $::SHIFT | $::LOCK}] D [expr {$::CTRL | $::ALT | $::SHIFT | $::LOCK}] \
                   d [expr {$::CTRL | $::ALT | $::SHIFT | $::LOCK | $::NUM}]]
## Caps Lock on, Ctrl-Alt with the D key (Shift held and the lower-case keysym,
## Shift held and the capital, no Shift and the capital): what each press does,
## per press {did the dimming flip, the strips left, the undo steps}.
## With Shift held the letter as typed is the lower-case one (the Caps Lock
## rule of the viewer's Ctrl letters), so the press is Ctrl-Alt-d: on the code
## before this issue that was Clear All, which has no undo step
## ({0 {{{} 0}} {0 0}}, measured there). With this issue Ctrl-D with Alt is
## no key of the viewer: nothing happens. With
## no Shift the letter as typed is the capital: the editor's dimming flips, as
## before.
set ::KS_CAPS_CTRL_ALT {{0 {{v(a) 0} {{v(b) v(a)} 0} {v(b) 1} {v(a) 0}} {0 0}} {0 {{v(a) 0} {{v(b) v(a)} 0} {v(b) 1} {v(a) 0}} {0 0}} {1 {{v(a) 0} {{v(b) v(a)} 0} {v(b) 1} {v(a) 0}} {0 0}}}

group N2161-K {
    set key [ks_base k1]
    set all [ks_strips $key]
    check "N2161-K fixture: four strips, v(a) / v(b) and v(a) / v(b) on a Log X / v(a); nothing selected; no undo step" \
        [list $all [ks_pairs $key] [ks_hist $key]] {{{v(a) 0} {{v(b) v(a)} 0} {v(b) 1} {v(a) 0}} {} {0 0}}
    set seen [ms_seen $key]
    set ::ks_ciw {}
    set p [ks_press $key D [expr {$::ALT | $::SHIFT}]]
    check "N2161-K NOTHING SELECTED, a real Alt-Shift-D on the plot: every strip is as it was (traces, Log X, the X and Y windows drawn) and no undo step is made" \
        [list $p [expr {[ms_seen $key] eq $seen}] [ks_hist $key]] {ok 1 {0 0}}
    check "N2161-K ...ONE sentence says so and names the cure, on the viewer's status line and once in the Command window" \
        [list [ms_word $key] [ks_told "wviewer: $SENT_NONE"]] [list $SENT_NONE 1]
    foreach i {1 2 3} { ks_press $key D [expr {$::ALT | $::SHIFT}] }
    check "N2161-K ...the key pressed three times more with nothing selected (a key held down repeats): the sentence stands, the Command window is not told again, and nothing changes" \
        [list [ms_word $key] [ks_told "wviewer: $SENT_NONE"] [expr {[ms_seen $key] eq $seen}] [ks_hist $key]] [list $SENT_NONE 1 1 {0 0}]
    ks_sel $key 1 0
    set z1 [list [ms_x $key 1] [ms_y $key 1]]
    set ::ks_ciw {}
    set p [ks_press $key D [expr {$::ALT | $::SHIFT}]]
    check "N2161-K ONE WAVEFORM SELECTED (v(b) of the second strip), Alt-Shift-D: that strip alone is left, WHOLE (its v(a) too); the three others are gone" \
        [list $p [ks_strips $key]] {ok {{{v(b) v(a)} 0}}}
    check "N2161-K ...it keeps the X and Y windows it showed, its waveform is still the selected one, the press is ONE undo step, and the sentence of the press before is off the status line" \
        [list [expr {[list [ms_x $key 0] [ms_y $key 0]] eq $z1}] [ks_pairs $key] [ks_hist $key] [ms_word $key] [ks_told "wviewer: Keep Selected Only*"]] {1 {{0 0}} {1 0} {} 0}
    set k [ms_keyu $key]
    check "N2161-K u: every strip is back with its waveforms, its Log X and the windows it showed" \
        [list $k [expr {[ms_seen $key] eq $seen}] [ks_hist $key]] {ok 1 {0 1}}
    set k [ms_keyU $key]
    check "N2161-K U: the one strip again" [list $k [ks_strips $key] [ks_hist $key]] {ok {{{v(b) v(a)} 0}} {1 0}}
    ms_keyu $key
    set walk {}
    for {set i 0} {$i < 6} {incr i} {
        set b [list [ms_seen $key] [ks_hist $key]]
        ms_keyu $key
        if {[list [ms_seen $key] [ks_hist $key]] eq $b} { break }
        lappend walk $i
    }
    check "N2161-K the walk against a hand list: after that one u, u pressed until nothing changes takes no further step (the press was one step and left none of its own behind)" \
        [list $walk [expr {[ms_seen $key] eq $seen}]] {{} 1}
    ms_done $key
    # both keysym cases and Caps Lock: the chord is Alt and Shift and the D key
    foreach {name ks st does} [list \
        {Caps Lock on, Alt-Shift-D, the server hands the lower-case keysym} d [expr {$::ALT | $::SHIFT | $::LOCK}] 1 \
        {Caps Lock on, Alt-Shift-D, the server hands the capital}            D [expr {$::ALT | $::SHIFT | $::LOCK}] 1 \
        {Caps Lock on and NO Shift, Alt with the D key (not this chord, as for Alt-Shift-P)} D [expr {$::ALT | $::LOCK}] 0 \
        {Alt-d with no Shift (not this chord)}                              d $::ALT 0] {
        set key [ks_base k2]
        ks_sel $key 1 0
        set p [ks_press $key $ks $st]
        check "N2161-K $name: [expr {$does ? {the strip of the selected waveform alone is left} : {nothing changes}}]" \
            [list $p [llength [ms_gs $key]] [ks_hist $key]] [expr {$does ? {ok 1 {1 0}} : {ok 4 {0 0}}}]
        ms_done $key
    }
    # the neighbours of the chord go where they went
    set key [ks_base k3]
    ks_sel $key 1 0
    set d0 [expr {[info exists ::selection_dim] ? $::selection_dim : {-}}]
    set p [ks_press $key D [expr {$::CTRL | $::ALT | $::SHIFT}]]
    set d1 [expr {[info exists ::selection_dim] ? $::selection_dim : {-}}]
    check "N2161-K Ctrl-Alt-Shift-D in a viewer is still the editor's dimming switch (it flips) and takes no strip away" \
        [list $p [expr {$d0 ne $d1}] [llength [ms_gs $key]] [ks_hist $key]] {ok 1 4 {0 0}}
    ks_press $key D [expr {$::CTRL | $::ALT | $::SHIFT}]
    ms_done $key
    set got {}
    foreach {ks st} [list d [expr {$::CTRL | $::ALT | $::SHIFT | $::LOCK}] D [expr {$::CTRL | $::ALT | $::SHIFT | $::LOCK}] D [expr {$::CTRL | $::ALT | $::LOCK}]] {
        set key [ks_base k3c]
        ks_sel $key 1 0
        set dA [expr {[info exists ::selection_dim] ? $::selection_dim : {-}}]
        ks_press $key $ks $st
        set dB [expr {[info exists ::selection_dim] ? $::selection_dim : {-}}]
        lappend got [list [expr {$dA ne $dB}] [ks_strips $key] [ks_hist $key]]
        if {$dA ne $dB} { ks_press $key $ks $st }
        ms_done $key
    }
    check "N2161-K ...and with Caps Lock on, Ctrl-Alt with the D key: with Shift held (the lower-case letter as typed; typed twice, as keysym d and as keysym D, which `event generate` makes one press) NOTHING happens, where it was Clear All before this issue; with no Shift (the capital as typed) the dimming flips, as before: per press, did the dimming flip, the strips left, the undo steps" \
        $got $::KS_CAPS_CTRL_ALT
    set key [ks_base k4]
    ks_sel $key 1 0
    pcall wviewer::set_target_strip 3 $key
    set p [ks_press $key D [expr {$::CTRL | $::SHIFT}]]
    check "N2161-K Ctrl-Shift-D is still Clear SubWin: the one sub-window is emptied to one strip with no waveform (it does not keep the selected waveform's strip)" \
        [list $p [ks_strips $key]] {ok {{{} 0}}}
    ms_done $key
    set key [ks_base k5]
    ks_sel $key 1 0
    set p [ks_press $key d $::CTRL]
    check "N2161-K Ctrl-d is still Clear All" [list $p [ks_strips $key]] {ok {{{} 0}}}
    ms_done $key
    # the key held a moment too long, a waveform selected
    set key [ks_base k6]
    ks_sel $key 1 0
    set ::ks_ciw {}
    foreach i {1 2 3 4 5 6} { ks_press $key D [expr {$::ALT | $::SHIFT}] }
    check "N2161-K THE KEY HELD with one waveform selected (six presses, as a key held down repeats): the first press takes the three other strips away and that is the ONE undo step; the repeats find every strip left holding a selected waveform and say `nothing else to remove`, words that do not read as if the press had done nothing; the Command window is told once" \
        [list [ks_strips $key] [ks_hist $key] [ms_word $key] [ks_told "wviewer: $SENT_ALL"]] [list {{{v(b) v(a)} 0}} {1 0} $SENT_ALL 1]
    check "N2161-K no background error" $::ms_bg {}
    ms_done $key
}

group N2161-S {
    set key [ks_base s1]
    ks_sel $key 1 1
    ks_sel $key 3 0
    set p [ks_press $key D [expr {$::ALT | $::SHIFT}]]
    check "N2161-S TWO WAVEFORMS SELECTED on two strips of four (the second and the fourth): those two stay, in their order, each whole; one undo step" \
        [list $p [ks_strips $key] [ks_hist $key]] {ok {{{v(b) v(a)} 0} {v(a) 0}} {1 0}}
    set ::ks_ciw {}
    set p [ks_press $key D [expr {$::ALT | $::SHIFT}]]
    check "N2161-S EVERY STRIP HOLDS A SELECTED WAVEFORM, the key again: nothing changes, no second undo step, and one sentence says so" \
        [list $p [ks_strips $key] [ks_hist $key] [ms_word $key] [ks_told "wviewer: $SENT_ALL"]] [list ok {{{v(b) v(a)} 0} {v(a) 0}} {1 0} $SENT_ALL 1]
    ms_done $key
    # a waveform selected by a real click on its name in the strip's legend
    set key [ks_base s2]
    set drw [ms_drw $key]
    ms_ctx $key
    set hit {}
    lassign [lindex [wviewer::strip_bands_px $drw] 2] bx1 by1 bx2 by2
    foreach fx {0.50 0.40 0.60 0.30 0.70} {
        set x [expr {int($bx1 + $fx * ($bx2 - $bx1))}]
        for {set y [expr {int($by1) + 1}]} {$y < int($by2)} {incr y} {
            if {[wviewer::trace_at $drw 2 $x $y] == 0} { set hit [list $x $y] ; break }
        }
        if {$hit ne {}} { break }
    }
    if {$hit ne {}} {
        lassign $hit hx hy
        ms_ev $key <Motion> -x $hx -y $hy -state 0
        ms_ev $key <ButtonPress-1> -x $hx -y $hy -state 0
        ms_ev $key <ButtonRelease-1> -x $hx -y $hy -state 256
        ms_ctx $key
    }
    set sel [ks_pairs $key]
    set p [ks_press $key D [expr {$::ALT | $::SHIFT}]]
    check "N2161-S AS THE USER DOES IT: one click on the waveform of the third strip (the strip on a Log X) selects it, Alt-Shift-D: that strip alone is left, still on its Log X" \
        [list [expr {$hit ne {}}] $sel $p [ks_strips $key]] {1 {{2 0}} ok {{v(b) 1}}}
    ms_done $key
    # the zoom of a strip that stays, and of the step back
    set key [ks_base s3]
    ms_b3box $key 1
    set z [list [ms_x $key 1] [ms_y $key 1]]
    set full [ms_seen $key]
    ks_sel $key 1 0
    set h0 [ks_hist $key]
    set p [ks_press $key D [expr {$::ALT | $::SHIFT}]]
    check "N2161-S THE ZOOM: a right-button box drawn in the second strip, then the key: the strip that stays shows the window of the box, not the whole run" \
        [list $p [llength [ms_gs $key]] [expr {[list [ms_x $key 0] [ms_y $key 0]] eq $z}] [expr {[ms_x $key 0] ne {0 1e-08}}]] {ok 1 1 1}
    ms_keyu $key
    check "N2161-S ...and u gives the four strips back, the second on the window of the box, the others as they were" \
        [list [expr {[ms_seen $key] eq $full}] [expr {[lindex [ks_hist $key] 0] == [lindex $h0 0]}]] {1 1}
    ms_done $key
    # the target strip and the strip worked on last
    set key [ks_base s4]
    pcall wviewer::set_target_strip 0 $key
    ks_sel $key 1 0
    ks_sel $key 3 0
    ks_press $key D [expr {$::ALT | $::SHIFT}]
    check "N2161-S THE TARGET STRIP WENT (the first of four; the second and the fourth stay): the target is the strip that took its place, the first strip left" \
        [list [llength [ms_gs $key]] [pcall wviewer::target_index $key]] {2 0}
    ms_done $key
    set key [ks_base s5]
    pcall wviewer::set_target_strip 3 $key
    ks_sel $key 1 0
    ks_sel $key 3 0
    ks_press $key D [expr {$::ALT | $::SHIFT}]
    check "N2161-S THE TARGET STRIP STAYS (the fourth of four): it is still the target, now the second of two" \
        [list [llength [ms_gs $key]] [pcall wviewer::target_index $key]] {2 1}
    ms_done $key
    # two sub-windows: a sub-window with no selected waveform goes with its strips
    set key [ks_base s6]
    pcall wviewer::new_subwin $key
    update
    set ni [expr {[llength [ms_gs $key]] - 1}]
    pcall wviewer::add_trace $key $ni v(b)
    update
    pcall wviewer::clear_history $key
    ks_sel $key $ni 0
    set c0 [pcall wviewer::sw_count [ms_gs $key]]
    set p [ks_press $key D [expr {$::ALT | $::SHIFT}]]
    check "N2161-S TWO SUB-WINDOWS, the selected waveform in the second: the first sub-window goes with its four strips and the tab is one sub-window of one strip; u gives both back" \
        [list $c0 $p [ks_strips $key] [pcall wviewer::sw_count [ms_gs $key]] [ms_keyu $key] [llength [ms_gs $key]] [pcall wviewer::sw_count [ms_gs $key]]] \
        {2 ok {{v(b) 0}} 1 ok 5 2}
    ms_done $key
    # the markers: of a strip that stays, of a strip that goes
    set key [ks_base s7]
    set drw [ms_drw $key]
    ms_ctx $key
    pcall wviewer::with_edit $key {xschem graph_marker add_at 1 0 0 5}
    pcall wviewer::with_edit $key {xschem graph_marker add_at 3 0 0 9}
    update
    pcall wviewer::clear_history $key
    ## per strip the numbers of its markers in the model; then the strip whose
    ## rect carries marker 1 and the strip whose rect carries marker 2 (-1: none)
    proc ks_marks {key} { return [lmap G [ms_gs $key] {wviewer::markers_numbers [wviewer::dget $G markers {}]}] }
    set mk0 [list [ks_marks $key] [pcall wviewer::marker_graph_at $drw 1] [pcall wviewer::marker_graph_at $drw 2]]
    ks_sel $key 1 0
    set p [ks_press $key D [expr {$::ALT | $::SHIFT}]]
    set mk1 [list [ks_marks $key] [pcall wviewer::marker_graph_at $drw 1] [pcall wviewer::marker_graph_at $drw 2]]
    ms_keyu $key
    check "N2161-S THE MARKERS: a marker on the second strip and one on the fourth; the second strip's waveform selected, the key: the strip that stays keeps its marker (drawn on it, the first strip now) and the other marker is gone with its strip; u gives the four strips back with both markers where they were" \
        [list $mk0 $p $mk1 [list [ks_marks $key] [pcall wviewer::marker_graph_at $drw 1] [pcall wviewer::marker_graph_at $drw 2]]] \
        {{{{} 1 {} 2} 1 3} ok {1 0 -1} {{{} 1 {} 2} 1 3}}
    ms_done $key
    # Shared X on: the strips that stay keep the shared window
    set key [ks_base s8]
    ms_shared $key 1
    ms_b3box $key 0
    set full [ms_seen $key]
    set zx [ms_x $key 1]
    ks_sel $key 1 0
    ks_sel $key 3 0
    set p [ks_press $key D [expr {$::ALT | $::SHIFT}]]
    set now [ms_xs $key]
    ms_keyu $key
    check "N2161-S SHARED X ON, a right-button box drawn in the first strip (every strip follows it), then the key with the second and the fourth strip to keep: both still show the window of the box; u gives the four strips back on it" \
        [list $p [expr {$zx ne {0 1e-08}}] [expr {$now eq [list $zx $zx]}] [expr {[ms_seen $key] eq $full}]] {ok 1 1 1}
    ms_done $key
    # the axes of a strip nobody zoomed are not written: it stays automatic
    set key [ks_base s9]
    ks_sel $key 1 0
    set p [ks_press $key D [expr {$::ALT | $::SHIFT}]]
    set st [list [ms_stored $key 0] [ms_ystored $key 0]]
    ms_tran $::ms_raw 20e-9 2.0
    file mtime $::ms_raw [expr {[file mtime $::ms_raw] + 5}]
    set r [ms_ctrlr $key]
    update
    check "N2161-S A STRIP NOBODY ZOOMED STAYS AUTOMATIC: the key writes no X and no Y window into the strip that stays (the fixture's run is 10 ns long and 1 V high), and a run twice as long and twice as high, read with Ctrl-R, is shown whole in it (with the windows written, the strip showed the new run cut off at 10 ns and 1 V)" \
        [list $p [ks_strips $key] $st $r [ms_x $key 0] [ms_y $key 0]] {ok {{{v(b) v(a)} 0}} {{{} {}} {{} {}}} ok {0 2e-08} {0 2}}
    ms_done $key
    # ...and a strip somebody zoomed keeps the zoom across that run too
    set key [ks_base s10]
    ms_b3box $key 1
    set z [list [ms_x $key 1] [ms_y $key 1]]
    ks_sel $key 1 0
    set p [ks_press $key D [expr {$::ALT | $::SHIFT}]]
    set st [list [ms_stored $key 0] [ms_ystored $key 0]]
    ms_tran $::ms_raw 20e-9 2.0
    file mtime $::ms_raw [expr {[file mtime $::ms_raw] + 5}]
    set r [ms_ctrlr $key]
    update
    set seen1 [list [ms_x $key 0] [ms_y $key 0]]
    ms_done $key
    ## the same with no key: what a zoomed strip shows after that run
    set key [ks_base s10n]
    ms_b3box $key 1
    ms_tran $::ms_raw 20e-9 2.0
    file mtime $::ms_raw [expr {[file mtime $::ms_raw] + 5}]
    ms_ctrlr $key
    update
    set seen0 [list [ms_x $key 1] [ms_y $key 1]]
    check "N2161-S ...A STRIP SOMEBODY ZOOMED (a right-button box in the second strip), the key, then the longer run read with Ctrl-R: the key wrote no window into the model, and the strip shows after the run what it shows with no key pressed at all" \
        [list $p $st $r [expr {$seen1 eq $seen0}] [expr {[lindex $z 0] ne {0 1e-08}}]] {ok {{{} {}} {{} {}}} ok 1 1}
    ms_done $key
    # a selection across two strips made by hand
    set key [ks_base s12]
    set c2 [ks_curve $key 2]
    set c3 [ks_curve $key 3]
    if {$c2 ne {} && $c3 ne {}} { ks_click $key $c2 ; ks_click $key $c3 $::CTRL }
    set sel [ks_pairs $key]
    set p [ks_press $key D [expr {$::ALT | $::SHIFT}]]
    check "N2161-S A SELECTION ACROSS TWO STRIPS BY HAND: one click on the waveform of the third strip, then a Ctrl-click on the waveform of the fourth: both are selected, and the key leaves those two strips" \
        [list [expr {$c2 ne {} && $c3 ne {}}] $sel $p [ks_strips $key]] {1 {{2 0} {3 0}} ok {{v(b) 1} {v(a) 0}}}
    ms_done $key
    # the command of the session log's line, typed
    set key [ks_base s11]
    set ::ks_ciw {}
    set r1 [pcall wviewer::keep_strips {0 9} $key]
    set r2 [pcall wviewer::keep_strips {} $key]
    set r3 [pcall wviewer::keep_strips {3 2 1 0 0} $key]
    check "N2161-S THE COMMAND TYPED (wviewer::keep_strips, the line the session log holds): a number that is no strip is refused and said; no strip named, or every strip named, changes nothing; none of the three makes an undo step" \
        [list $r1 [ks_told "wviewer: bad strip index '9' (0..3)"] $r2 $r3 [llength [ms_gs $key]] [ks_hist $key]] {{} 1 0 0 4 {0 0}}
    set r4 [pcall wviewer::keep_strips {3 1 1} $key]
    update
    check "N2161-S ...the fourth and the second strip named, out of order and one twice: the two others are taken away and the two named stay in the order they stood in; one undo step" \
        [list $r4 [ks_strips $key] [ks_hist $key]] {2 {{{v(b) v(a)} 0} {v(a) 0}} {1 0}}
    check "N2161-S no background error" $::ms_bg {}
    ms_done $key
}

group N2161-T {
    set key [ks_base t1]
    ks_sel $key 1 0
    set id2 [pcall wviewer::new_tab $key]
    update
    pcall wviewer::add_trace $key 0 v(a)
    pcall wviewer::add_graph $key
    pcall wviewer::add_trace $key 1 v(b)
    update
    set t2 [ks_strips $key]
    set ::ks_ciw {}
    set p [ks_press $key D [expr {$::ALT | $::SHIFT}]]
    check "N2161-T A SELECTION IN ANOTHER TAB DOES NOT COUNT: the first tab holds a selected waveform, the second tab (in view, two strips) holds none: the key changes nothing and says its sentence" \
        [list $p [expr {[ks_strips $key] eq $t2}] [ms_word $key]] [list ok 1 $SENT_NONE]
    ks_sel $key 1 0
    set p [ks_press $key D [expr {$::ALT | $::SHIFT}]]
    set now [ks_strips $key]
    pcall wviewer::select_tab 1 $key
    update
    check "N2161-T ONLY THE TAB IN VIEW IS CHANGED: a waveform of the second tab's second strip selected, the key: that tab is one strip, and the first tab still has its four" \
        [list $p $now [ks_strips $key]] {ok {{v(b) 0}} {{v(a) 0} {{v(b) v(a)} 0} {v(b) 1} {v(a) 0}}}
    # a second viewer window
    set key2 [ks_base t2]
    ks_sel $key2 2 0
    ks_sel $key 1 -1
    update
    set ::ks_ciw {}
    set p [ks_press $key D [expr {$::ALT | $::SHIFT}]]
    check "N2161-T A SECOND VIEWER WINDOW with a selected waveform, the keyboard in the first (none selected there): nothing changes in either, and the first says its sentence" \
        [list $p [llength [ms_gs $key]] [llength [ms_gs $key2]] [ms_word $key] [ms_word $key2]] [list ok 4 4 $SENT_NONE {}]
    ks_sel $key 0 0
    set p [ks_press $key D [expr {$::ALT | $::SHIFT}]]
    check "N2161-T ...a waveform of the first window's first strip selected, the key there: the first window is one strip, the second keeps its four and its selection" \
        [list $p [ks_strips $key] [llength [ms_gs $key2]] [ks_pairs $key2] [ks_hist $key2]] {ok {{v(a) 0}} 4 {{2 0}} {0 0}}
    check "N2161-T no background error" $::ms_bg {}
    ms_done $key2
    ms_done $key
}

group N2161-M {
    set key [ks_base m1]
    set gm [wviewer::window_for $key].wvmenubar.graph
    set ix [pcall $gm index {Keep Selected Only}]
    check "N2161-M Graph > `Keep Selected Only` shows the key, Alt+Shift+D, and stands right above `Clear SubWin`" \
        [list [pcall $gm entrycget $ix -accelerator] [pcall $gm entrycget [expr {$ix + 1}] -label]] {Alt+Shift+D {Clear SubWin}}
    # with the schematic window current, as when the entry is typed in the Command window
    catch {xschem new_schematic switch .drw}
    set c0 [pcall xschem get current_win_path]
    set r [pcall $gm invoke $ix]
    check "N2161-M the entry with nothing selected: nothing changes, the sentence stands, and the window that was current (the schematic's) is current again" \
        [list $c0 [pcall xschem get current_win_path] [llength [ms_gs $key]] [ks_hist $key] [ms_word $key]] [list .drw .drw 4 {0 0} $SENT_NONE]
    # a command under way in the schematic window (its mark is up): the viewer is not read
    ks_sel $key 2 0
    catch {xschem new_schematic switch .drw}
    set ::ks_ciw {}
    xschem set semaphore 1
    set r [pcall wviewer::keep_selected_strips $key]
    set c1 [pcall xschem get current_win_path]
    xschem set semaphore 0
    check "N2161-M ANOTHER COMMAND UNDER WAY in the schematic window (the window current, its mark up), the entry with a waveform selected: nothing is read and nothing removed, the schematic window stays current, and one sentence in the Command window says so" \
        [list $r $c1 [llength [ms_gs $key]] [ks_hist $key] [ks_told {wviewer: Keep Selected Only: the viewer cannot be read while another command is under way, nothing removed - try again when it has ended}]] {{} .drw 4 {0 0} 1}
    pcall $gm invoke $ix
    update
    check "N2161-M the entry with a waveform of the third strip selected: that strip alone is left; one undo step" \
        [list [ks_strips $key] [ks_hist $key]] {{{v(b) 1}} {1 0}}
    check "N2161-M no background error" $::ms_bg {}
    ms_done $key
}

group N2161-R {
    set key [ms_session r1 tbms {{name A expr v(a) save 1 plot 1} {name B expr v(b) save 1 plot 1}}]
    ms_both $::ms_raw 1.0
    ms_finished $key
    ms_ready $key
    pcall wviewer::set_plot_mode multi $key
    file mtime $::ms_raw [expr {[file mtime $::ms_raw] + 5}]
    ms_finished $key
    set run1 [ms_seen $key]
    check "N2161-R fixture: a run of a setup with two outputs to plot, the viewer in multi-plot mode: its plot is two strips, v(b) and v(a)" \
        [lmap s $run1 {lindex $s 0}] {v(b) v(a)}
    ks_sel $key 1 0
    set p [ks_press $key D [expr {$::ALT | $::SHIFT}]]
    check "N2161-R THE USER'S USE: the waveform of interest (v(a), on the second strip) selected, Alt-Shift-D: its strip alone is left" \
        [list $p [lmap s [ms_seen $key] {lindex $s 0}]] {ok v(a)}
    file mtime $::ms_raw [expr {[file mtime $::ms_raw] + 10}]
    ms_finished $key
    check "N2161-R ...and THE NEXT RUN PLOTS THE SETUP AGAIN: the two strips of the first run, with the windows they showed then" \
        [list [expr {[ms_seen $key] eq $run1}] [lmap s [ms_seen $key] {lindex $s 0}]] {1 {v(b) v(a)}}
    ## a hold, green before this issue too: the fixture's stand-in for the run
    ## (ms_finished) drops the selection, as the real run's plot does on the
    ## bench of the look card
    check "N2161-R ...and that plot holds no selected waveform, as before this issue (a hold of what the papers say: the waveform of interest is clicked again at every run)" \
        [ks_pairs $key] {}
    check "N2161-R no background error" $::ms_bg {}
    ms_done $key
}

group N2161-F {
    # what the form answers after Graph > Delete... takes its strip away (the
    # reading before this issue), and after the key does
    set ans {}
    foreach how {delete key} {
        set key [ks_base f_$how]
        set aw [pcall wviewer::axes_dialog $key]
        update
        if {[winfo exists $aw] && [$aw.graph get] ne {3}} {
            $aw.graph set 3
            event generate $aw.graph <<ComboboxSelected>>
            update
        }
        if {$how eq {delete}} {
            pcall wviewer::delete_items {0 2 3} {} {} $key
        } else {
            ks_sel $key 1 0
            pcall wviewer::keep_selected_strips $key
        }
        update
        set up [winfo exists $aw]
        if {$up} {
            foreach {en v} {x1 2n x2 5n} { $aw.$en delete 0 end ; $aw.$en insert 0 $v }
            update
            $aw.btns.proceed invoke
            update
        }
        lappend ans [list $up [winfo exists $aw] [expr {[winfo exists $aw] ? [pcall $aw.err cget -text] : {}}] [llength [ms_gs $key]] [ms_x $key 0]]
        catch {wviewer::axes_cancel $key}
        ms_done $key
    }
    check "N2161-F A FORM LEFT UP (Graph > Axes... on the fourth strip) while the key takes that strip away: the form does after the key exactly what it does after Graph > Delete... of the same strips (not cured here, not made worse: issue 2142's open thing)" \
        [lindex $ans 1] [lindex $ans 0]
    check "N2161-F ...which is: the form stays up, its OK changes no strip and it says why" \
        [list [lindex $ans 1 0] [lindex $ans 1 1] [expr {[lindex $ans 1 2] ne {}}] [lindex $ans 1 3] [lindex $ans 1 4]] {1 1 1 1 {0 1e-08}}
    puts "note: N2161-F the form's answer after the key: [lindex $ans 1 2]"
    check "N2161-F no background error" $::ms_bg {}
}

group N2161-P {
    set key [ks_base p1]
    ks_press $key D [expr {$::ALT | $::SHIFT}]
    set l [wviewer::window_for $key].wvstatus.l
    set txt [$l cget -text]
    check "N2161-P THE SENTENCE IS IN VIEW, THE POINTER ON THE PLOT (where it is when the key is pressed): the status line of the viewer holds the plot mode, the sentence whole and the pointer's readout behind it, and asks for no more width than it has, on a [winfo screenwidth .]x[winfo screenheight .] screen (the viewer opens half the screen wide)" \
        [list [string match "Plot: * $SENT_NONE *x: * y: *" $txt] [expr {[winfo reqwidth $l] <= [winfo width $l]}] [winfo viewable $l]] {1 1 1}
    puts "note: N2161-P the status line reads: $txt (label [winfo reqwidth $l] px wide in [winfo width $l] px; viewer [winfo width [winfo toplevel $l]] px)"
    # a click that selects nothing leaves the instruction standing
    set e0 [ks_empty $key 0]
    if {$e0 ne {}} { ks_click $key $e0 }
    check "N2161-P a click on an empty place of the plot selects nothing, and the sentence stands (it has not been followed yet)" \
        [list [expr {$e0 ne {}}] [ks_pairs $key] [ms_word $key]] [list 1 {} $SENT_NONE]
    # THE CURE FOLLOWED: the instruction comes down. An instruction that has
    # been followed does not stand on: left up, it would tell the user to do
    # what they just did, until the next edit of the viewer
    set c0 [ks_curve $key 0]
    if {$c0 ne {}} { ks_click $key $c0 }
    check "N2161-P THE CURE FOLLOWED: one click on a waveform selects it, and `click a waveform first` comes down from the status line (an instruction that was followed does not stand on)" \
        [list [expr {$c0 ne {}}] [ks_pairs $key] [ms_word $key]] {1 {{0 0}} {}}
    ks_press $key D [expr {$::ALT | $::SHIFT}]
    check "N2161-P ...and the key again: the strips go and the status line carries no sentence" \
        [list [llength [ms_gs $key]] [ms_word $key]] {1 {}}
    ms_done $key
    # a limit, held: a viewer dragged narrower than the sentence
    set key [ks_base p2]
    set top [wviewer::window_for $key]
    wm geometry $top 400x[winfo height $top]
    for {set i 0} {$i < 100 && [winfo width $top] > 420} {incr i} { update ; after 20 }
    update
    set ::ks_ciw {}
    set p [ks_press $key D [expr {$::ALT | $::SHIFT}]]
    set txt [$top.wvstatus.l cget -text]
    ## the time the sentence holds the line is over (its end set, not waited
    ## for), and the pointer moves on over the plot
    set ::wviewer::sthold($key) [expr {[clock milliseconds] - 1}]
    lassign [ms_inpix $key 0] px py
    ms_ev $key <Motion> -x [expr {$px + 1}] -y $py -state 0
    set txt2 [$top.wvstatus.l cget -text]
    check "N2161-P A VIEWER DRAGGED NARROWER THAN THE SENTENCE (400 pixels wide), the pointer on a waveform, the key with nothing selected: the sentence has the status line at once, before the pointer's readout (a press says its sentence wherever the pointer is: issue 2335); once the time it holds the line is over the line keeps the pointer's readout and holds no sentence (the older rule: the word never costs the readout); nothing changes, and the Command window is told" \
        [list $p [expr {[winfo width $top] <= 420}] [string match "Plot: * $SENT_NONE*" $txt] [string match "Plot: * x: * y: *" $txt2] [string match "*Keep Selected Only*" $txt2] [llength [ms_gs $key]] [ks_told "wviewer: $SENT_NONE"]] {ok 1 1 1 0 4 1}
    check "N2161-P no background error" $::ms_bg {}
    ms_done $key
}

# Ctrl-D with Alt, stock settings. In the user's
# settings Ctrl-Alt-D is their location note on the sheet, and it is the
# fallback key they named for this issue: with the pointer over a viewer it
# was Clear All, which has no undo step.
group N2161-C {
    set got {}
    foreach {ks st} $::KS_CAD {
        set key [ks_base c1]
        ks_sel $key 1 0
        set dA [expr {[info exists ::selection_dim] ? $::selection_dim : {-}}]
        set p [ks_press $key $ks $st]
        set dB [expr {[info exists ::selection_dim] ? $::selection_dim : {-}}]
        lappend got [list $p [llength [ms_gs $key]] [ks_hist $key] [expr {$dA ne $dB}]]
        ms_done $key
    }
    check "N2161-C THE KEYBOARD IN THE PLOT, Ctrl-Alt-D (plain; with Num Lock on; with Caps Lock on, typed twice as keysym d and as keysym D, one press under `event generate`; with Caps Lock and Num Lock): no strip is taken away, no undo step is made and the dimming does not flip. Before this issue each of these was Clear All, which has no undo" \
        $got [lrepeat 5 {ok 4 {0 0} 0}]
    set key [ks_base c2]
    ks_sel $key 1 0
    set st [ks_door $key]
    set got {}
    foreach {ks stt} $::KS_CAD {
        ks_door_key $ks $stt
        lappend got [list [llength [ms_gs $key]] [ks_hist $key]]
    }
    check "N2161-C THE USER'S ROAD, stock settings: the keyboard left in the schematic window, the pointer in the viewer's plot, Ctrl-Alt-D (plain, Num Lock, Caps Lock typed twice as keysym d and D, one press under `event generate`, Caps Lock and Num Lock): the four strips stay at every press and no undo step is made" \
        [list $st $got] [list {.drw 1 1} [lrepeat 5 {4 {0 0}}]]
    ks_door_key d $::CTRL
    ms_ctx $key
    check "N2161-C ...and in that state Ctrl-D alone is still Clear All: one strip with no waveform" [ks_strips $key] {{{} 0}}
    ms_done $key
    set key [ks_base c3]
    set gm [wviewer::window_for $key].wvmenubar.graph
    pcall $gm invoke [pcall $gm index {Clear All}]
    update
    check "N2161-C Graph > Clear All is as it was: one strip with no waveform" [ks_strips $key] {{{} 0}}
    ms_done $key
    # A SETTINGS FILE'S OWN CTRL-D. A settings file is sourced before the first
    # viewer opens, so its binding of <Control-Key-d> on the tag is there when
    # the defaults are installed, and the default of Ctrl-D is then not
    # installed. Its Alt forms go with the default: where the settings bind
    # Ctrl-D themselves, a press that carries Alt runs the settings' script,
    # as it did before this issue. Made as test_wave_clear_all CG6 makes it:
    # the settings' binding put on the tag, the one-shot guard reset, the
    # defaults installed again.
    set key [ks_base c4]
    ks_sel $key 1 0
    set ks_alt {<Control-Alt-Key-d> <Control-Alt-Shift-Lock-Key-d> <Control-Alt-Shift-Lock-Key-D>}
    foreach q [concat <Control-Key-d> $ks_alt] { bind WaveViewer $q {} }
    set ::ks_rc 0
    bind WaveViewer <Control-Key-d> {incr ::ks_rc; break}
    set ::wviewer::tagbinds 0
    pcall wviewer::install_default_binds
    set got {}
    foreach {ks st} $::KS_CAD {
        set ::ks_rc 0
        set p [ks_press $key $ks $st]
        lappend got [list $p $::ks_rc [llength [ms_gs $key]]]
    }
    set alt [lmap q $ks_alt {bind WaveViewer $q}]
    # the shipped defaults again, for everything that runs after
    foreach q [concat <Control-Key-d> $ks_alt] { bind WaveViewer $q {} }
    set ::wviewer::tagbinds 0
    pcall wviewer::install_default_binds
    check "N2161-C A SETTINGS FILE THAT BINDS Ctrl-D ITSELF (on the tag before the defaults are installed): Ctrl-Alt-D in its five forms runs the settings' own script, once per press, as before this issue, and no strip goes; the default's three Alt forms are not installed there" \
        [list $got $alt] [list [lrepeat 5 {ok 1 4}] {{} {} {}}]
    check "N2161-C ...and the shipped defaults are back after it: Ctrl-D is Clear All again, its three Alt forms bound" \
        [list [string trim [bind WaveViewer <Control-Key-d>]] [lmap q $ks_alt {string trim [bind WaveViewer $q]}]] \
        [list {wviewer::clear_all_at %W; break} {continue continue continue}]
    check "N2161-C no background error" $::ms_bg {}
    ms_done $key
}

set logf [pcall xschem get actionlog_filename]
if {$logf eq {} || [string match ERR:* $logf]} {
    puts "skip: N2161-L rows -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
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
        set lf [file join $::scratch replay_2161.log]
        set f [open $lf w] ; puts $f [join $lines \n] ; close $f
        set r [pcall replay_action_log $lf]
        update
        file delete -force $lf
        return $r
    }
    group N2161-L {
        set key [ks_base la]
        set n0 [logsize]
        ks_press $key D [expr {$::ALT | $::SHIFT}]
        update
        check "N2161-L1 a press of the key with NOTHING SELECTED writes no live line into the session log (a replay has nothing to run for it)" \
            [loggained $n0] {}
        ks_sel $key 1 0
        ks_sel $key 3 0
        set n0 [logsize]
        ks_press $key D [expr {$::ALT | $::SHIFT}]
        update
        set lines [loggained $n0]
        set sess [list [ks_strips $key] [ks_hist $key]]
        check "N2161-L2 the key with two strips to keep: ONE live line, the two strips that stay BY NUMBER (so a replay does not rest on a selection the log does not hold)" \
            $lines [list [list wviewer::keep_strips {1 3} $key]]
        ms_keyu $key
        update
        set ulines [loggained $n0]
        ms_done $key
        check "N2161-L3 ...and u after it is the viewer's own undo line" [lindex $ulines end] [list wviewer::undo $key]
        set key [ks_base la]
        set r [replay_lines $lines]
        check "N2161-L4 A REPLAY of that line on a viewer built the same way, with NOTHING selected, ends on the session's strips and its one undo step" \
            [list [string match ERR:* $r] [expr {[list [ks_strips $key] [ks_hist $key]] eq $sess}]] {0 1}
        set r [replay_lines $ulines]
        ms_done $key
        # the menu's entry: every menu pick that logged nothing writes the entry's
        # own command (menu_invoke_logged, src/action_registry.tcl)
        set key [ks_base lb]
        set gm [wviewer::window_for $key].wvmenubar.graph
        set ix [pcall $gm index {Keep Selected Only}]
        set n0 [logsize]
        pcall $gm invoke $ix
        update
        set l1 [loggained $n0]
        ks_sel $key 2 0
        set n0 [logsize]
        pcall $gm invoke $ix
        update
        set l2 [loggained $n0]
        set sess [list [ks_strips $key] [ks_hist $key]]
        ms_done $key
        check "N2161-L5 THE MENU'S ENTRY: a pick with nothing selected writes the entry's own command, as every menu pick that changed nothing does; a pick with a waveform of the third strip selected writes the one line of the strip that stays, and no second line" \
            [list $l1 $l2] [list [list [list wviewer::keep_selected_strips $key]] [list [list wviewer::keep_strips 2 $key]]]
        set key [ks_base lb]
        set r [replay_lines [concat $l1 $l2]]
        check "N2161-L6 A REPLAY of both lines on a viewer built the same way (a replay selects nothing): the first changes nothing, the second ends on the session's strip and its one undo step" \
            [list [string match ERR:* $r] [expr {[list [ks_strips $key] [ks_hist $key]] eq $sess}]] {0 1}
        ms_done $key
    }
}

# THE USER'S SETTINGS. Last: the profile's lines stay bound for the rest of the run.
group N2161-D {
    set srcrc [catch {source [file join $repo src cadence_style_rc]} e]
    update
    set ::ks_pd 0 ; set ::ks_dl 0
    catch {trace add execution ::ase::plot_difference_for_current enter {apply {{cmd op} {incr ::ks_pd}}}}
    catch {trace add execution ::cadence::deeploc_note enter {apply {{cmd op} {incr ::ks_dl}}}}
    check "N2161-D fixture: src/cadence_style_rc sources, and binds Alt-Shift-D (as <Alt-Key-D>) and Ctrl-Alt-D on the schematic canvas" \
        [list $srcrc [string trim [bind .drw <Alt-Key-D>]] [string trim [bind .drw <Control-Alt-Key-d>]]] \
        {0 {ase::plot_difference_for_current tran; break} {cadence::deeploc_note;           break}}
    set key [ks_base d1]
    set drw [ms_drw $key]
    set top [winfo toplevel $drw]
    ks_sel $key 1 0
    ## the keyboard and the pointer on the schematic window, its own context
    proc ks_on_sheet {} {
        raise . ; update
        event generate .drw <Motion> -warp 1 -x 200 -y 200 ; ks_pump 6
        for {set i 0} {$i < 100} {incr i} {
            focus -force .drw ; update
            catch {xschem new_schematic switch .drw}
            if {[focus -displayof .drw] eq {.drw} && [xschem get current_win_path] eq {.drw}} { break }
            after 50
        }
        ks_pump 2
        return [list [focus -displayof .drw] [xschem get current_win_path]]
    }
    proc ks_sheet_key {ks st} {
        set ::ks_ciw {} ; set ::ks_pd 0 ; set ::ks_dl 0
        event generate .drw <KeyPress> -keysym $ks -state $st -x 200 -y 200 -when now
        event generate .drw <KeyRelease> -keysym $ks -state $st -x 200 -y 200 -when now
        update
    }
    set st [ks_on_sheet]
    ks_sheet_key D [expr {$::ALT | $::SHIFT}]
    set sod [info exists ::ase::ui::sod(active)]
    check "N2161-D THE USER'S KEY ON THE SCHEMATIC WINDOW, Alt-Shift-D (keyboard and pointer there): ASE-L's Plot Difference runs once and says what it said before this issue on a sheet of no registered library; the location note is not called" \
        [list $st $::ks_pd $::ks_dl [llength [lsearch -all -glob $::ks_ciw {ase: * is not under a registered library}]]] {{.drw .drw} 1 0 1}
    check "N2161-D ...and the viewer, with its selected waveform, is not touched: four strips, no undo step, nothing on its status line" \
        [list [llength [ms_gs $key]] [ks_hist $key] [ms_word $key]] {4 {0 0} {}}
    if {$sod} { event generate .drw <KeyPress> -keysym Escape -x 200 -y 200 ; update }
    set st [ks_on_sheet]
    ks_sheet_key d [expr {$::CTRL | $::ALT}]
    check "N2161-D Ctrl-Alt-D on the schematic window: the location note runs once and says what it said before; Plot Difference is not called; the viewer is not touched" \
        [list $st $::ks_dl $::ks_pd [llength [lsearch -all -glob $::ks_ciw {no remembered location*}]] [llength [ms_gs $key]] [ks_hist $key]] {{.drw .drw} 1 0 1 4 {0 0}}
    # the keyboard in the viewer, the user's settings on
    set ::ks_pd 0
    set p [ks_press $key D [expr {$::ALT | $::SHIFT}]]
    check "N2161-D WITH THE USER'S SETTINGS, the keyboard in the viewer, Alt-Shift-D: the strip of the selected waveform alone is left and Plot Difference is not called" \
        [list $p [ks_strips $key] $::ks_pd] {ok {{{v(b) v(a)} 0}} 0}
    ms_done $key
    # THE USER'S ROAD with the user's settings: the keyboard left in the
    # schematic window, the pointer in the viewer's plot. Ctrl-Alt-D first:
    # their location note's key, and the fallback they named for this issue.
    set key [ks_base d2]
    ks_sel $key 1 0
    set st [ks_door $key]
    set ::ks_dl 0
    set got {}
    foreach {ks stt} $::KS_CAD {
        ks_door_key $ks $stt
        lappend got [list [llength [ms_gs $key]] [ks_hist $key]]
    }
    check "N2161-D THE USER'S ROAD WITH THE USER'S SETTINGS (the keyboard left in the schematic window, the pointer in the viewer's plot), Ctrl-Alt-D (plain, Num Lock, Caps Lock typed twice as keysym d and D, one press under `event generate`, Caps Lock and Num Lock): the four strips stay at every press and no undo step is made (before this issue: Clear All, no undo); the location note does not run there, as before: the pointer is over the viewer, which takes every key typed in that state" \
        [list $st $got $::ks_dl] [list {.drw 1 1} [lrepeat 5 {4 {0 0}}] 0]
    ms_done $key
    # the dimming switch in that state: a viewer of its own, so that the row reads
    # the same on the code before this issue (green before and after, on purpose)
    set key [ks_base d3]
    ks_sel $key 1 0
    set st [ks_door $key]
    set dA [expr {[info exists ::selection_dim] ? $::selection_dim : {-}}]
    ks_door_key D [expr {$::CTRL | $::ALT | $::SHIFT}]
    set dB [expr {[info exists ::selection_dim] ? $::selection_dim : {-}}]
    check "N2161-D in that state Ctrl-Alt-Shift-D is the dimming switch, as it was before this issue: it flips, no strip goes and no undo step is made" \
        [list $st [expr {$dA ne $dB}] [llength [ms_gs $key]] [ks_hist $key]] [list {.drw 1 1} 1 4 {0 0}]
    ks_door_key D [expr {$::CTRL | $::ALT | $::SHIFT}]
    set ::ks_pd 0
    ks_door_key D [expr {$::ALT | $::SHIFT}]
    ms_ctx $key
    check "N2161-D THE POINTER RESTS IN THE VIEWER'S PLOT, THE KEYBOARD WAS LEFT IN THE SCHEMATIC WINDOW (the viewer takes every key typed so, as before): Plot Difference does not start, as before; the key is the viewer's and keeps the selected waveform's strip, one undo step" \
        [list $st $::ks_pd [ks_strips $key] [ks_hist $key]] [list {.drw 1 1} 0 {{{v(b) v(a)} 0}} {1 0}]
    check "N2161-D no background error" $::ms_bg {}
    ms_done $key
    catch {xschem new_schematic switch .drw ; xschem callback .drw 2 200 200 65307 0 0 0}
}
# Band N2161-D types on the untitled sheet of the schematic window: the sheet
# is as it was, and xschem's startup directory holds no autosave file of it.
catch {xschem new_schematic switch .drw}
check "N2161-E the suite leaves nothing behind: the schematic window's sheet is not marked modified, and the startup directory holds no autosave file" \
    [list [pcall xschem get modified] [lsort [glob -nocomplain -tails -directory [test_startup_dir] *~*]]] {0 {}}
check "N2161-E no error in the background" $::ms_bg {}
ms_end
