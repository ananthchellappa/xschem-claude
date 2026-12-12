## test_wave_clear_all_undo_2222.tcl -- issue 2222: in the Waveform Viewer
## `Clear All` makes one undo step, and only Ctrl-D itself is `Clear All`.
##
## WHAT THE USER MET: Ctrl-D and Graph > Clear All emptied the Waveforms window
## and no `u` brought the strips back: the one removal of the viewer with no
## way back. And a press of Ctrl-D that carried one more modifier (the Super
## or Windows key, AltGr) was still Clear All, because a key binding answers a
## press that carries more modifiers than it names.
## NOW wviewer::clear_all pushes one undo step that holds the selection, the
## markers and the windows the strips showed (wviewer::step_holds_view), and
## the default of Ctrl-D has beside it sequences that name Mod4 and Mod5 and
## only let the key go on (wviewer::install_default_binds), as the first batch
## did for Alt (issue 2161).
##
## Bands (both arms)
##   NA2222-A  the command asked of a viewer that is not there; the lines of
##             the step and of the bindings in the source; the key matcher
## Bands (display arm only)
##   NA2222-C  THE CHORDS, real keys on the plot: Ctrl-D with Mod4 or Mod5
##             (plain, Num Lock, Caps Lock) takes nothing away; Ctrl-D alone
##             and with Num Lock is Clear All; the user's road (the keyboard
##             in the schematic window, the pointer in the plot); a settings
##             file's own Ctrl-D keeps every chord
##   NA2222-D  THE CAPITAL (the repair pass): Ctrl-Shift-D, and with Caps Lock
##             on Ctrl and the D key, with Mod4 or Mod5 held take nothing
##             away on both roads; Ctrl-Shift-D itself is Clear SubWin still
##   NA2222-U  THE UNDO STEP: the menu's entry and the key, u and U, a zoom
##             and a selection come back, an automatic strip stays automatic,
##             an edit before, a window already empty
## Band (display arm with the session log on: --logdir)
##   NA2222-L  the line of the session log, and a replay with u
##
## REGISTERED IN `hcases` AND `dcases`.
##
## Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
##   tests/headless/run_suites.sh --nogui test_wave_clear_all_undo_2222
##   tests/headless/run_suites.sh test_wave_clear_all_undo_2222
##   tests/headless/run_suites.sh --logdir test_wave_clear_all_undo_2222

source [file join [file dirname [info script]] scratch.tcl]
set scratch [test_scratch wave_clear_all_undo_2222]
source [file join [file dirname [info script]] wave_xy_lib.tcl]
set repo [file normalize [file join [file dirname [info script]] .. ..]]
proc ca_slurp {f} { set fd [open $f r] ; set t [read $fd] ; close $fd ; return $t }
proc ca_body {src name} {
    set i [string first "\nproc $name " $src]
    if {$i < 0} { return {} }
    set j [string first "\nproc " $src [expr {$i + 5}]]
    return [string range $src $i [expr {$j < 0 ? [string length $src] : $j}]]
}
set ::ALT 8 ; set ::SHIFT 1 ; set ::LOCK 2 ; set ::CTRL 4 ; set ::NUM 16 ; set ::MOD4 64 ; set ::MOD5 128

group NA2222-A {
    check "NA2222-A1 Clear All asked of a viewer that is not there: an empty answer, no error" \
        [pcall wviewer::clear_all no/such/viewer] {}
    set wsrc [ca_slurp [file join $repo src wave_viewer.tcl]]
    set b [ca_body $wsrc wviewer::clear_all]
    set code {}
    foreach l [split $b \n] { if {![regexp {^\s*#} $l]} { append code $l \n } }
    set i1 [string first {wviewer::capture_live_view_state $token} $code]
    set i2 [string first {wviewer::push_undo $token} $code]
    set i3 [string first {wviewer::step_holds_view $token $view} $code]
    set i4 [string first {dict set lay graphs [list [wviewer::empty_graph]]} $code]
    check "NA2222-A2 Clear All takes its step BEFORE it empties the window: the fold of the selection and the markers, then the step, then the view beside the step, then the empty strip (the order in the source)" \
        [expr {$i1 >= 0 && $i1 < $i2 && $i2 < $i3 && $i3 < $i4}] 1
    set idb [ca_body $wsrc wviewer::install_default_binds]
    check "NA2222-A3 beside the default of Ctrl-D, and only there (inside its `if`), the three forms of the lower-case letter as typed are bound for Mod4 and for Mod5 to a script that only lets the key go on: {the loops over the two modifiers (this one, and the capital's since the repair pass); the three forms; the script}" \
        [list [regexp -all -line {^\s*foreach wv_mod \{Mod4 Mod5\} \{$} $idb] \
              [regexp -all {\[list <Control-\$wv_mod-Key-d> <Control-\$wv_mod-Shift-Lock-Key-d> <Control-\$wv_mod-Shift-Lock-Key-D>\]} $idb] \
              [regexp -all -line {^\s*bind WaveViewer \$wv_x \{continue\}$} $idb]] {2 1 1}
    check "NA2222-A3b beside the default of Ctrl-Shift-D (inside its `if`, the second loop over the two modifiers), the forms of the CAPITAL as typed are bound for Mod4 and for Mod5 to the same script (the repair pass), and with them the one form that names all five modifiers, Caps Lock on and Shift held with Ctrl and Alt (the second repair pass): {the forms; the script}" \
        [list [regexp -all {\[list <Control-\$wv_mod-Shift-Key-D> <Control-\$wv_mod-Shift-Key-d> <Control-\$wv_mod-Lock-Key-D> <Control-\$wv_mod-Lock-Key-d> <Control-\$wv_mod-Key-D> <Control-Alt-\$wv_mod-Shift-Lock-Key-d>\]} $idb] \
              [regexp -all -line {^\s*bind WaveViewer \$wv_up \{continue\}$} $idb]] {1 1}
    # the matcher of a key handed on from another window (wviewer::foreign_key) reads the tag as Tk does
    set seqs {<Control-Mod5-Key-d> <Control-Mod4-Key-d> <Control-Alt-Key-d> <Control-Key-d>}
    check "NA2222-A4 the matcher of a key handed on from another window picks, for the tag's sequences of the letter: Ctrl-D alone and with Num Lock the default, with Mod4 and with Mod5 the sequence that names it" \
        [list [pcall wviewer::tag_key_seq $seqs 2 100 d 4] [pcall wviewer::tag_key_seq $seqs 2 100 d 20] \
              [pcall wviewer::tag_key_seq $seqs 2 100 d 68] [pcall wviewer::tag_key_seq $seqs 2 100 d 132]] \
        {<Control-Key-d> <Control-Key-d> <Control-Mod4-Key-d> <Control-Mod5-Key-d>}
}

if {!$GUI} {
    puts "skip: NA2222-F, NA2222-C, NA2222-D and NA2222-U need a display (the real viewer and real keys)"
    puts "skip: NA2222-L rows need a display and the session log (--logdir)"
    ms_end
}

## four plain strips over the transient: {v(a)} {v(b) v(a)} {v(b)} {v(a)}; the
## fixture's run is 10 ns long and 1 V high; the history starts there
proc ca_base {sub} {
    set key [ms_session $sub tbca]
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
    pcall wviewer::clear_history $key
    return $key
}
proc ca_sel {key gi ni} {
    set r [pcall wviewer::with_edit $key [list xschem setprop -fast rect 2 $gi hilight_wave $ni]]
    update
    return $r
}
proc ca_pairs {key} { return [pcall wviewer::selection_pairs [ms_drw $key]] }
proc ca_hist {key} { return [pcall wviewer::history_depth $key] }
proc ca_stored {key} {
    set o {} ; set i -1
    foreach G [ms_gs $key] { incr i ; lappend o [list [ms_stored $key $i] [ms_ystored $key $i]] }
    return $o
}
proc ca_auto {n} { return [lrepeat $n {{{} {}} {{} {}}}] }
## a real key on the plot: the keyboard there first, the pointer over strip 0
proc ca_press {key ks st} {
    lassign [ms_inpix $key 0] px py
    if {![ms_focus $key]} { return NOFOCUS }
    ms_ev $key <Motion> -x $px -y $py -state 0
    ms_ctx $key
    ms_ev $key <KeyPress> -keysym $ks -state $st -x $px -y $py
    ms_ev $key <KeyRelease> -keysym $ks -state $st -x $px -y $py
    ms_ctx $key
    return ok
}
proc ca_pump {n} { for {set i 0} {$i < $n} {incr i} { update ; after 15 } }
## THE USER'S ROAD: the keyboard left in the schematic window, the pointer in
## the plot of the viewer (the viewer's context current)
proc ca_door {key} {
    set drw [ms_drw $key]
    set top [winfo toplevel $drw]
    lassign [ms_inpix $key 0] px py
    raise . ; update
    event generate .drw <Motion> -warp 1 -x 60 -y 60 ; ca_pump 6
    raise $top ; update
    event generate $drw <Motion> -warp 1 -x $px -y $py ; ca_pump 6
    for {set i 0} {$i < 100} {incr i} {
        focus -force .drw ; update
        if {[focus -displayof .drw] eq {.drw}} { break }
        after 50
    }
    catch {xschem new_schematic switch $drw}
    ca_pump 2
    return [list [focus -displayof .drw] [expr {[xschem get current_win_path] eq $drw}] \
                 [expr {[winfo containing {*}[winfo pointerxy .]] eq $drw}]]
}
proc ca_door_key {ks st} {
    event generate .drw <KeyPress> -keysym $ks -state $st -x 40 -y 40 -when now
    event generate .drw <KeyRelease> -keysym $ks -state $st -x 40 -y 40 -when now
    update
}
## Ctrl-D with one more modifier `m`, the lower-case letter as typed: plain,
## with Num Lock on, with Caps Lock on (the letter is then typed with Shift; a
## server hands either keysym: one press typed twice under `event generate`)
proc ca_forms {m} {
    return [list d [expr {$::CTRL | $m}] d [expr {$::CTRL | $m | $::NUM}] \
                 d [expr {$::CTRL | $m | $::SHIFT | $::LOCK}] D [expr {$::CTRL | $m | $::SHIFT | $::LOCK}]]
}

## THE SECOND REPAIR PASS (the closing reader's F5). This band runs BEFORE band
## C on purpose: rows C5 and C6 take nine sequences off the tag and bind them
## again, which makes them newer than the Caps Lock dispatcher's, and of two
## sequences neither of which names all the other's modifiers the newer one
## runs: after band C the chord below answers as it should by that accident
## and the row would prove nothing.
group NA2222-F {
    # the second repair pass (the closing reader's F5): Caps Lock on AND Shift
    # held, Ctrl, Alt and one of the two modifiers. The press is made with the
    # capital keysym, and with Shift and Caps Lock both in the state the key
    # Tk hands on is the small letter, as a keyboard gives it. Of the sequences
    # that matched none named all five modifiers, and the Caps Lock
    # dispatcher's own ran: Clear All
    set got {}
    foreach stt {79 95 143 159} {
        set k2 [ca_base f1]
        set p [ca_press $k2 D $stt]
        lappend got [list $p [llength [ms_gs $k2]] [ca_hist $k2]]
        ms_done $k2
    }
    check "NA2222-F1 CAPS LOCK ON AND SHIFT HELD, Ctrl-Alt-D with Mod4 and with Mod5, each with and without Num Lock (states 79, 95, 143, 159): no strip is taken away and no undo step is made, as before this issue (handed back: each was Clear All, one strip left and a step)" \
        $got [lrepeat 4 {ok 4 {0 0}}]
    check "NA2222-F no background error" $::ms_bg {}
}

group NA2222-C {
    foreach {name m} [list Mod4 $::MOD4 Mod5 $::MOD5] {
        set got {}
        foreach {ks st} [ca_forms $m] {
            set key [ca_base c1]
            set p [ca_press $key $ks $st]
            lappend got [list $p [llength [ms_gs $key]] [ca_hist $key]]
            ms_done $key
        }
        check "NA2222-C1 THE KEYBOARD IN THE PLOT, Ctrl-D with $name held (plain; with Num Lock on; with Caps Lock on, typed twice as keysym d and as keysym D): no strip is taken away and no undo step is made (before this issue each of these was Clear All)" \
            $got [lrepeat 4 {ok 4 {0 0}}]
    }
    set got {}
    foreach st [list $::CTRL [expr {$::CTRL | $::NUM}]] {
        set key [ca_base c2]
        set p [ca_press $key d $st]
        lappend got [list $p [ms_trs $key] [ca_hist $key]]
        ms_done $key
    }
    check "NA2222-C2 Ctrl-D ITSELF, and Ctrl-D with Num Lock on, is Clear All as it was: one strip with no waveform, and now one undo step" \
        $got [lrepeat 2 {ok {{}} {1 0}}]
    set key [ca_base c3]
    set st [ca_door $key]
    set got {}
    foreach m [list $::MOD4 $::MOD5] {
        foreach {ks stt} [ca_forms $m] {
            ca_door_key $ks $stt
            lappend got [list [llength [ms_gs $key]] [ca_hist $key]]
        }
    }
    check "NA2222-C3 THE USER'S ROAD: the keyboard left in the schematic window, the pointer in the viewer's plot, Ctrl-D with Mod4 and with Mod5 in the same forms: the four strips stay at every press and no undo step is made" \
        [list $st $got] [list {.drw 1 1} [lrepeat 8 {4 {0 0}}]]
    ca_door_key d $::CTRL
    ms_ctx $key
    check "NA2222-C4 ...and in that state Ctrl-D alone is still Clear All: one strip with no waveform, one undo step" \
        [list [ms_trs $key] [ca_hist $key]] {{{}} {1 0}}
    ms_done $key
    # A SETTINGS FILE'S OWN CTRL-D keeps every chord it had (made as band
    # N2161-C of test_wave_keep_selected_2161 makes it: the settings' binding
    # put on the tag, the one-shot guard reset, the defaults installed again)
    set key [ca_base c4]
    set ca_all {<Control-Alt-Key-d> <Control-Alt-Shift-Lock-Key-d> <Control-Alt-Shift-Lock-Key-D>
                <Control-Mod4-Key-d> <Control-Mod4-Shift-Lock-Key-d> <Control-Mod4-Shift-Lock-Key-D>
                <Control-Mod5-Key-d> <Control-Mod5-Shift-Lock-Key-d> <Control-Mod5-Shift-Lock-Key-D>}
    foreach q [concat <Control-Key-d> $ca_all] { bind WaveViewer $q {} }
    set ::ca_rc 0
    bind WaveViewer <Control-Key-d> {incr ::ca_rc; break}
    set ::wviewer::tagbinds 0
    pcall wviewer::install_default_binds
    set got {}
    foreach {ks st} [list d [expr {$::CTRL | $::MOD4}] d [expr {$::CTRL | $::MOD5}] d [expr {$::CTRL | $::MOD4 | $::NUM}]] {
        set ::ca_rc 0
        set p [ca_press $key $ks $st]
        lappend got [list $p $::ca_rc [llength [ms_gs $key]]]
    }
    set bound [lmap q $ca_all {bind WaveViewer $q}]
    # the shipped defaults again, for everything that runs after
    foreach q [concat <Control-Key-d> $ca_all] { bind WaveViewer $q {} }
    set ::wviewer::tagbinds 0
    pcall wviewer::install_default_binds
    check "NA2222-C5 A SETTINGS FILE THAT BINDS Ctrl-D ITSELF (on the tag before the defaults are installed): Ctrl-D with Mod4, with Mod5, and with Mod4 and Num Lock runs the settings' own script, once per press, as before this issue; none of the default's Alt, Mod4 and Mod5 forms is installed there" \
        [list $got $bound] [list [lrepeat 3 {ok 1 4}] [lrepeat 9 {}]]
    check "NA2222-C6 ...and the shipped defaults are back after it: Ctrl-D is Clear All, its nine forms with one more modifier are bound" \
        [list [string trim [bind WaveViewer <Control-Key-d>]] [lmap q $ca_all {string trim [bind WaveViewer $q]}]] \
        [list {wviewer::clear_all_at %W; break} [lrepeat 9 continue]]
    check "NA2222-C no background error" $::ms_bg {}
    ms_done $key
}

## THE CAPITAL D with one more modifier `m` (the repair pass): typed with Shift
## (a server hands either keysym), with Caps Lock on and no Shift (either
## keysym), that with Num Lock on as well, and the capital keysym with neither
## bit (a server that applies Caps Lock to the keysym alone)
proc ca_upforms {m} {
    return [list D [expr {$::CTRL | $m | $::SHIFT}] d [expr {$::CTRL | $m | $::SHIFT}] \
                 D [expr {$::CTRL | $m | $::LOCK}] d [expr {$::CTRL | $m | $::LOCK}] \
                 D [expr {$::CTRL | $m | $::LOCK | $::NUM}] D [expr {$::CTRL | $m}]]
}
group NA2222-D {
    foreach {name m} [list Mod4 $::MOD4 Mod5 $::MOD5] {
        set got {}
        foreach {ks st} [ca_upforms $m] {
            set key [ca_base d1]
            set p [ca_press $key $ks $st]
            lappend got [list $p [llength [ms_gs $key]] [ca_hist $key]]
            ms_done $key
        }
        check "NA2222-D1 THE KEYBOARD IN THE PLOT, THE CAPITAL D with Ctrl and $name held (with Shift in both keysyms; with Caps Lock on and no Shift in both keysyms; that with Num Lock on; the capital keysym alone): no strip is taken away and no undo step is made (handed back: each of these was Clear SubWin and took the strips of the target subwindow)" \
            $got [lrepeat 6 {ok 4 {0 0}}]
    }
    set got {}
    foreach {ks st} [list D [expr {$::CTRL | $::SHIFT}] D [expr {$::CTRL | $::LOCK}] D [expr {$::CTRL | $::SHIFT | $::NUM}]] {
        set key [ca_base d2]
        set p [ca_press $key $ks $st]
        lappend got [list $p [expr {[llength [ms_gs $key]] < 4}] [ca_hist $key]]
        ms_done $key
    }
    check "NA2222-D2 Ctrl-Shift-D ITSELF, with Caps Lock on Ctrl and the D key with no Shift, and Ctrl-Shift-D with Num Lock on, is Clear SubWin as it was: the strips of the target subwindow go, one undo step" \
        $got [lrepeat 3 {ok 1 {1 0}}]
    set key [ca_base d3]
    set st [ca_door $key]
    set got {}
    foreach m [list $::MOD4 $::MOD5] {
        foreach {ks stt} [ca_upforms $m] {
            ca_door_key $ks $stt
            lappend got [list [llength [ms_gs $key]] [ca_hist $key]]
        }
    }
    check "NA2222-D3 THE USER'S ROAD: the keyboard left in the schematic window, the pointer in the viewer's plot, the capital D with Ctrl and Mod4 and with Mod5 in the same forms: the four strips stay at every press and no undo step is made" \
        [list $st $got] [list {.drw 1 1} [lrepeat 12 {4 {0 0}}]]
    ca_door_key D [expr {$::CTRL | $::SHIFT}]
    ms_ctx $key
    check "NA2222-D4 ...and in that state Ctrl-Shift-D alone is still Clear SubWin: one undo step" \
        [list [expr {[llength [ms_gs $key]] < 4}] [ca_hist $key]] {1 {1 0}}
    set seqs [bind WaveViewer]
    check "NA2222-D5 Ctrl-Alt-Shift-D, the editor's dimming switch, with Mod4 or with Mod5 held as well is still the dimming's sequence (the product's matcher on the live tag; the capital's forms are registered before the dimming's on purpose, and of two sequences naming as many modifiers the later one runs): {typed with Shift; with Caps Lock on and no Shift}, for Mod4 and for Mod5" \
        [list [pcall wviewer::tag_key_seq $seqs 2 68 D 77] [pcall wviewer::tag_key_seq $seqs 2 68 D 78] \
              [pcall wviewer::tag_key_seq $seqs 2 68 D 141] [pcall wviewer::tag_key_seq $seqs 2 68 D 142]] \
        {<Control-Shift-Alt-Key-D> <Control-Lock-Alt-Key-D> <Control-Shift-Alt-Key-D> <Control-Lock-Alt-Key-D>}
    check "NA2222-D no background error" $::ms_bg {}
    ms_done $key
}

group NA2222-U {
    # the menu's entry, then u and U with real keys
    set key [ca_base u1]
    set full [ms_seen $key]
    set gm [wviewer::window_for $key].wvmenubar.graph
    pcall $gm invoke [pcall $gm index {Clear All}]
    update
    set cleared [list [ms_trs $key] [ca_hist $key]]
    set u [ms_keyu $key]
    set back [list [expr {[ms_seen $key] eq $full}] [ca_stored $key] [ca_hist $key]]
    set U [ms_keyU $key]
    set again [list [ms_trs $key] [ca_hist $key]]
    ms_keyu $key
    check "NA2222-U1 Graph > Clear All on four strips, then u, U and u with real keys: ONE undo step; u gives the four strips back as they were seen, automatic; U empties the window again; u gives them back once more (before: no step, and u gave nothing back): {after Clear All; u; after u; U; after U; after the last u}" \
        [list $cleared $u $back $U $again [expr {[ms_seen $key] eq $full}]] \
        [list {{{}} {1 0}} ok [list 1 [ca_auto 4] {0 1}] ok {{{}} {1 0}} 1]
    ms_done $key
    # a zoom and a selection come back; an automatic strip stays automatic
    set key [ca_base u2]
    ms_b3box $key 1
    set z [list [ms_x $key 1] [ms_y $key 1]]
    ca_sel $key 2 0
    set sel [ca_pairs $key]
    set full [ms_seen $key]
    set p [ca_press $key d $::CTRL]
    set n1 [llength [ms_gs $key]]
    set u [ms_keyu $key]
    check "NA2222-U2 A ZOOM AND A SELECTION BEFORE Ctrl-D (a right-button box in the second strip, the waveform of the third selected), then u: the four strips are back as they were seen, the second on the window of the box, the waveform selected again, and no window is stored in any strip: {the box moved the window; a waveform was selected; the key; strips after it; u; seen as before; the selection; stored}" \
        [list [expr {[lindex $z 0] ne {0 1e-08}}] [expr {[llength $sel] == 1}] $p $n1 $u [expr {[ms_seen $key] eq $full}] [expr {[ca_pairs $key] eq $sel}] [ca_stored $key]] \
        [list 1 1 ok 1 ok 1 1 [ca_auto 4]]
    ms_tran $::ms_raw 20e-9 2.0
    file mtime $::ms_raw [expr {[file mtime $::ms_raw] + 5}]
    set r [ms_ctrlr $key]
    update
    set seen1 [ms_seen $key]
    ms_done $key
    ## the same with no Clear All: what the strips show after that run (a
    ## right-button box moves the X of every strip of its subwindow)
    set key [ca_base u2n]
    ms_b3box $key 1
    ca_sel $key 2 0
    ms_tran $::ms_raw 20e-9 2.0
    file mtime $::ms_raw [expr {[file mtime $::ms_raw] + 5}]
    ms_ctrlr $key
    update
    check "NA2222-U3 ...and a run twice as long and twice as high, read with Ctrl-R after that u, is shown as it is with no Clear All at all: the zoom kept, what was automatic fitted to the new run (the step wrote no window into the strips)" \
        [list $r [expr {$seen1 eq [ms_seen $key]}]] {ok 1}
    ms_done $key
    # an edit before: u gives back exactly the Clear All, then the edit
    set key [ca_base u3]
    pcall wviewer::add_graph $key
    update
    set five [ms_trs $key]
    pcall wviewer::clear_all $key
    update
    set h [ca_hist $key]
    ms_keyu $key
    set u1 [ms_trs $key]
    ms_keyu $key
    check "NA2222-U4 AN EDIT BEFORE Clear All (a strip added): two steps; u gives back the five strips, a second u takes the added strip away: {steps; after u; after the second u}" \
        [list $h [expr {$u1 eq $five}] [ms_trs $key]] [list {2 0} 1 {v(a) {v(b) v(a)} v(b) v(a)}]
    ms_done $key
    # a window that is already empty: no step of nothing
    set key [ca_base u4]
    pcall wviewer::clear_all $key
    update
    set h1 [ca_hist $key]
    pcall wviewer::clear_all $key
    update
    set h2 [ca_hist $key]
    set u [ms_keyu $key]
    check "NA2222-U5 Clear All TWICE: the second, on a window that already is one empty strip, makes no step (a u that showed nothing would be a step of nothing), and one u gives the four strips back: {steps after the first; after the second; u; strips}" \
        [list $h1 $h2 $u [llength [ms_gs $key]]] {{1 0} {1 0} ok 4}
    ms_done $key
    # the undo list at its limit: the oldest step falls off, and the step of
    # the Clear All is still the one that holds its view (the last of the list)
    set key [ca_base u6]
    set lim $::wviewer::undo_depth
    for {set i 0} {$i < $lim + 3} {incr i} { pcall wviewer::add_graph $key }
    update
    set h0 [ca_hist $key]
    set n0 [llength [ms_gs $key]]
    pcall wviewer::clear_all $key
    update
    set h1 [ca_hist $key]
    set last [llength [lindex $::wviewer::undo_hist($key) end]]
    set u [ms_keyu $key]
    check "NA2222-U6 THE UNDO LIST AT ITS LIMIT (more strips added than the list holds steps), then Clear All: the list is still at its limit, the step of the Clear All is its last and holds its view, and u gives every strip back: {at the limit before; at the limit after; the last step's parts; u; the strips are the ones before; steps after u}" \
        [list [expr {[lindex $h0 0] == $lim}] [expr {[lindex $h1 0] == $lim}] $last $u [expr {[llength [ms_gs $key]] == $n0}] \
              [expr {[lindex [ca_hist $key] 0] == $lim - 1}]] {1 1 3 ok 1 1}
    check "NA2222-U no background error" $::ms_bg {}
    ms_done $key
}

set logf [pcall xschem get actionlog_filename]
if {$logf eq {} || [string match ERR:* $logf]} {
    puts "skip: NA2222-L rows -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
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
        set lf [file join $::scratch replay_2222.log]
        set f [open $lf w] ; puts $f [join $lines \n] ; close $f
        set r [pcall replay_action_log $lf]
        update
        file delete -force $lf
        return $r
    }
    group NA2222-L {
        set key [ca_base la]
        set full [ms_trs $key]
        set n0 [logsize]
        pcall wviewer::clear_all $key
        update
        set lines [loggained $n0]
        ms_keyu $key
        update
        set ulines [loggained $n0]
        ms_done $key
        check "NA2222-L1 Clear All writes the ONE line it wrote before this issue, and u after it is the viewer's own undo line" \
            [list $lines [lindex $ulines end]] [list [list [list wviewer::clear_all $key]] [list wviewer::undo $key]]
        set key [ca_base la]
        set r [replay_lines $ulines]
        check "NA2222-L2 A REPLAY of the two lines (Clear All, then u) on a viewer built the same way ends where the session ended: the four strips, nothing left to take back" \
            [list [string match ERR:* $r] [expr {[ms_trs $key] eq $full}] [ca_hist $key]] {0 1 {0 1}}
        ms_done $key
    }
}
ms_end
