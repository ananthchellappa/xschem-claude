## test_wave_emptied_undo_plot_2270.tcl -- issue 2270: in the Waveform Viewer
## the strip a delete emptied goes on showing the X it showed after `u` takes
## back a later plot into it.
##
## WHAT WAS FOUND (the rehearsal of issue 2221's look card): a waveform
## deleted so that its strip is empty, a later run that plots into that strip
## again, `u`: the strip is empty again and reads X 0 to 10u beside strips on
## the data's range. Before issue 2221 the delete had stored the X in the
## strip and the step of the plot held it.
## NOW the delete notes the X the strip showed in the strip itself
## (wviewer::emptied_note_x, the key `xemptied`), and a step of the history
## that brings the strip back emptied, with no X from the screen or the step's
## own view, shows that X (wviewer::emptied_back_x, in wviewer::state_apply).
##
## Bands (both arms)
##   H2270-A  the four pure helpers (a strip on Log X among them); where the
##            viewer's code calls them
## Bands (display arm only)
##   H2270-P  the card's steps: a delete that empties a strip, a later run's
##            plot into it, `u`, `u`; the first strip emptied; a box after;
##            a strip on Log X
##   H2270-S  the same under Shared X, the emptied strip second and first
##   H2270-K  one key further on: U, u, f, Ctrl-R with a longer run, a new
##            run; the redo of the delete itself
##   H2270-O  `u` of something else leaves an emptied strip on what it shows;
##            a zoom between the delete and the plot; the note comes and goes
##   H2270-W  the keyboard this suite's keys rely on: a tick of the watch
##            that a run's plot starts (ase::ui::kbd_back), put between the
##            helper's answer and the key, leaves the keyboard on the plot;
##            without the click's sign the same tick takes it away
## Band (display arm with the session log on: --logdir)
##   H2270-L  the delete, `u` and `U` given again from the log end on the same
##            picture
##
## REGISTERED IN `hcases` AND `dcases`.
##
## Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
##   tests/headless/run_suites.sh --nogui test_wave_emptied_undo_plot_2270
##   tests/headless/run_suites.sh test_wave_emptied_undo_plot_2270
##   tests/headless/run_suites.sh --logdir test_wave_emptied_undo_plot_2270

source [file join [file dirname [info script]] scratch.tcl]
set scratch [test_scratch wave_emptied_undo_plot_2270]
source [file join [file dirname [info script]] wave_xy_lib.tcl]
set repo [file normalize [file join [file dirname [info script]] .. ..]]
proc hu_slurp {f} { set fd [open $f r] ; set t [read $fd] ; close $fd ; return $t }
## the lines of proc `name` that are no comment
proc hu_code {src name} {
    set i [string first "\nproc $name " $src]
    if {$i < 0} { return {} }
    set j [string first "\nproc " $src [expr {$i + 5}]]
    set code {}
    foreach l [split [string range $src $i [expr {$j < 0 ? [string length $src] : $j}]] \n] {
        if {![regexp {^\s*#} $l]} { append code $l \n }
    }
    return $code
}

group H2270-A {
    set T [dict create traces {t1} logx 0 logy 0 x1 {} x2 {} y1 {} y2 {}]
    set E [dict create traces {} logx 0 logy 0 x1 {} x2 {} y1 0 y2 1]
    set rec [dict create cur [dict create x1 0 x2 2e-4 y1 0 y2 1]]
    set view [list $rec $rec $rec]
    set n [pcall wviewer::emptied_note_x [list $T $E $T] $view {1 1} 0]
    check "H2270-A1 the delete's note: the strip a delete emptied (the second of three) gets the X its rect showed under the key xemptied, and no other strip does: {the note; strips that hold one}" \
        [list [wviewer::dget [lindex $n 1] xemptied -] [llength [lsearch -all -inline -regexp $n xemptied]]] [list {0 2e-4} 1]
    set Ex [dict replace $E x1 1e-5 x2 3e-5]
    set Tx [dict replace $T x1 1e-5 x2 3e-5]
    check "H2270-A2 ...and none where the strip's X is the model's as it will be drawn: a strip that names an X end itself; under Shared X a strip whose first strip names one; no note either with no emptied strip or a rect that answered no number: {typed X; Shared X, the first strip names X; Shared X, the first strip automatic; nothing emptied; no numbers}" \
        [list [dict exists [lindex [pcall wviewer::emptied_note_x [list $T $Ex $T] $view {1 1} 0] 1] xemptied] \
              [dict exists [lindex [pcall wviewer::emptied_note_x [list $Tx $E $T] $view {1 1} 1] 1] xemptied] \
              [dict exists [lindex [pcall wviewer::emptied_note_x [list $T $E $T] $view {1 1} 1] 1] xemptied] \
              [expr {[pcall wviewer::emptied_note_x [list $T $E $T] $view {} 0] eq [list $T $E $T]}] \
              [dict exists [lindex [pcall wviewer::emptied_note_x [list $T $E $T] [list {} {} {}] {1 1} 0] 1] xemptied]] \
        {0 0 1 1 0}
    set N [dict replace $E xemptied {0 2e-4}]
    check "H2270-A3 reading the note (wviewer::emptied_x_of): the two numbers of an empty strip that names no X end; nothing for a strip that holds a waveform, names an X end, holds no note, or a note that is not two numbers" \
        [list [pcall wviewer::emptied_x_of $N] \
              [pcall wviewer::emptied_x_of [dict replace $N traces {t1}]] \
              [pcall wviewer::emptied_x_of [dict replace $N x1 0]] \
              [pcall wviewer::emptied_x_of $E] \
              [pcall wviewer::emptied_x_of [dict replace $N xemptied {0 abc}]] \
              [pcall wviewer::emptied_x_of [dict replace $N xemptied 5]]] \
        [list {0 2e-4} {} {} {} {} {}]
    set full [dict replace $N traces {t1}]
    check "H2270-A4 a strip that holds a waveform holds no note (wviewer::emptied_note_tidy, at every write of the model): the note goes from that strip alone, and strips with nothing to tidy come back to the letter: {the filled strip's note; the empty strip's; untouched list handed back as it is}" \
        [list [dict exists [lindex [pcall wviewer::emptied_note_tidy [list $full $N]] 0] xemptied] \
              [dict exists [lindex [pcall wviewer::emptied_note_tidy [list $full $N]] 1] xemptied] \
              [expr {[pcall wviewer::emptied_note_tidy [list $T $N $E]] eq [list $T $N $E]}]] {0 1 1}
    set k [pcall wviewer::emptied_back_x [list $T $N $T] [list {} {} {}]]
    check "H2270-A5 a step that brings the strip back emptied (wviewer::emptied_back_x): the strip's entry gets the note as its X, known as moved (blank ends in left), so the next rebuild carries it; the other strips' entries are as they were: {the entry; the others}" \
        [list [lindex $k 1] [list [lindex $k 0] [lindex $k 2]]] \
        [list [dict create x1 0 x2 2e-4 left [dict create x1 {} x2 {}]] {{} {}}]
    set own [dict create x1 3e-5 x2 6e-5 left [dict create x1 {} x2 {}]]
    check "H2270-A6 ...an entry that names an X already (the screen's or the step's own view: the strip was empty on screen) keeps it; a keep that is not one entry a strip counts as blank ones; with no note in any strip the keep is handed back as it is: {an X from the screen stays; a short keep; no note}" \
        [list [expr {[lindex [pcall wviewer::emptied_back_x [list $T $N $T] [list {} $own {}]] 1] eq $own}] \
              [lindex [pcall wviewer::emptied_back_x [list $T $N $T] {}] 1] \
              [pcall wviewer::emptied_back_x [list $T $E $T] {}]] \
        [list 1 [dict create x1 0 x2 2e-4 left [dict create x1 {} x2 {}]] {}]
    set L [dict replace $E logx 1]
    set recl [dict create cur [dict create x1 -9.6 x2 -8 y1 0 y2 1]]
    set nl [lindex [pcall wviewer::emptied_note_x [list $T $L $T] [list $rec $recl $rec] {1 1} 0] 1]
    check "H2270-A8 THE NOTE SPEAKS IN THE AXIS KIND THE STRIP HAD AT THE DELETE: a strip on Log X gets its two logs and a third word that says so, and reads them back; once its X is turned to linear the note says nothing, and so does a linear strip's note once the strip is on Log X (a door then writes the X on screen, as before this issue): {the note of a Log X strip; read on that strip; read after Log X is turned off; a linear note read on a Log X strip; a note of four words}" \
        [list [wviewer::dget $nl xemptied -] [pcall wviewer::emptied_x_of $nl] \
              [pcall wviewer::emptied_x_of [dict replace $nl logx 0]] \
              [pcall wviewer::emptied_x_of [dict replace $N logx 1]] \
              [pcall wviewer::emptied_x_of [dict replace $N xemptied {0 2e-4 0 9}]]] \
        [list {-9.6 -8 1} {-9.6 -8} {} {} {}]
    set src [hu_slurp [file join $repo src wave_viewer.tcl]]
    check "H2270-A7 where the viewer's code calls them: the delete notes the X once, beside the Y it holds; wviewer::state_apply asks for the note once, before Shared X hands the first strip's X on; every write of the model tidies: {wviewer::delete_items; wviewer::state_apply; the note's call lies before the Shared X block; wviewer::set_graphs}" \
        [list [regexp -all {wviewer::emptied_note_x \$out \$view \$emp} [hu_code $src wviewer::delete_items]] \
              [regexp -all {wviewer::emptied_back_x \$gsn \$keep} [hu_code $src wviewer::state_apply]] \
              [expr {[string first {wviewer::emptied_back_x} [hu_code $src wviewer::state_apply]] < [string first {wviewer::sharedx_keep} [hu_code $src wviewer::state_apply]]}] \
              [regexp -all {wviewer::emptied_note_tidy \$gs} [hu_code $src wviewer::set_graphs]]] {1 1 1 1}
}

if {!$GUI} {
    puts "skip: H2270-P, H2270-S, H2270-K, H2270-O and H2270-W need a display (the real viewer and real keys)"
    puts "skip: H2270-L rows need a display and the session log (--logdir)"
    ms_end
}

## four plain strips over the transient: {v(a)} {v(b) v(a)} {v(b)} {v(a)}; the
## fixture's run is 10 ns long and 1 V high; the history starts there
proc hu_base {sub} {
    set key [ms_session $sub tbhu]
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
## a session whose setup plots two outputs, run and plotted in multi-plot
## mode: two strips, v(b) and v(a); the history starts there
proc hu_run_base {sub} {
    set key [ms_session $sub tbhu {{name A expr v(a) save 1 plot 1} {name B expr v(b) save 1 plot 1}}]
    ms_both $::ms_raw 1.0
    ms_finished $key
    ms_ready $key
    pcall wviewer::set_plot_mode multi $key
    file mtime $::ms_raw [expr {[file mtime $::ms_raw] + 5}]
    ms_finished $key
    update
    pcall wviewer::clear_history $key
    return $key
}
## the next run of that session ends well and is plotted
proc hu_run {key} {
    file mtime $::ms_raw [expr {[file mtime $::ms_raw] + 5}]
    ms_finished $key
    update
}
## a click on an empty place of the plot of strip gi (above the rising v(a),
## under the falling v(b)); the keyboard goes there as a designer's click
## gives it
proc hu_click_empty {key gi} {
    set b {}
    for {set i 0} {$i < 200} {incr i} {
        set b [ms_box $key $gi]
        if {[llength $b] == 4} { break }
        update
        after 20
    }
    if {[llength $b] != 4} { return NOBOX }
    lassign $b x1 y1 x2 y2
    set first [lindex [lindex [ms_trs $key] $gi] 0]
    set px [expr {$x1 + int(($x2 - $x1) * 0.25)}]
    set py [expr {$first eq {v(b)} ? $y2 - int(($y2 - $y1) * 0.1) : $y1 + int(($y2 - $y1) * 0.1)}]
    if {![ms_focus $key]} { return NOFOCUS }
    ms_ev $key <Motion> -x $px -y $py -state 0
    ms_ev $key <ButtonPress-1> -x $px -y $py -state 0
    ms_ev $key <ButtonRelease-1> -x $px -y $py -state 256
    ms_ctx $key
    return ok
}
## the X window the model stores, per strip ({} {} is automatic)
proc hu_xstored {key} { set o {} ; set i -1 ; foreach G [ms_gs $key] { incr i ; lappend o [ms_stored $key $i] } ; return $o }
## the note of each strip as two numbers in the engine's short form, - for none
proc hu_notes {key} {
    set o {}
    foreach G [ms_gs $key] {
        if {![dict exists $G xemptied]} { lappend o - ; continue }
        set m [dict get $G xemptied]
        if {[llength $m] != 2 || [catch {list [format %.4g [lindex $m 0]] [format %.4g [lindex $m 1]]} f]} { lappend o BAD:$m } else { lappend o $f }
    }
    return $o
}
proc hu_hist {key} { return [pcall wviewer::history_depth $key] }
## 1 when every strip draws an X inside the first run's range (0 to 10 ns)
proc hu_in_data {key} {
    foreach x [ms_xs $key] {
        lassign $x a b
        if {![string is double -strict $a] || ![string is double -strict $b]} { return 0 }
        if {$a < -1e-12 || $b > 1.0001e-08 || $b <= $a} { return 0 }
    }
    return 1
}
## a run twice as long and twice as high, read with Ctrl-R
proc hu_longer {key} {
    ms_tran $::ms_raw 20e-9 2.0
    file mtime $::ms_raw [expr {[file mtime $::ms_raw] + 5}]
    set r [ms_ctrlr $key]
    update
    return $r
}
## the key f on the plot (View > Fit), the pointer over strip 0
proc hu_keyf {key} {
    lassign [ms_inpix $key 0] px py
    if {![ms_focus $key]} { return NOFOCUS }
    ms_ev $key <Motion> -x $px -y $py -state 0
    ms_ev $key <KeyPress-f> -x $px -y $py
    ms_ev $key <KeyRelease-f> -x $px -y $py
    ms_ctx $key
    return ok
}

group H2270-P {
    # THE CARD'S OWN STEPS, with a run's plot
    set key [hu_run_base p1]
    set t0 [ms_trs $key]
    set r [pcall wviewer::delete_items {} {{1 0}} {} $key]
    update
    set t1 [ms_trs $key]
    set x1 [ms_xs $key]
    hu_run $key
    set t2 [ms_trs $key]
    set c [hu_click_empty $key 0]
    set u [ms_keyu $key]
    check "H2270-P1 fixture: the setup's run plotted two strips, the delete emptied the second, and the later run plotted into it again: {after the first runs; after the delete; after the later run}" \
        [list $t0 $t1 $t2] {{v(b) v(a)} {v(b) {}} {v(b) v(a)}}
    check "H2270-P2 THE CARD: a waveform deleted so that its strip is empty, a later run that plots into that strip again, a click on an empty place of the plot, u: the strip is empty again and GOES ON SHOWING THE X IT SHOWED, 0 to 10 ns, beside the other strip (before: 0 to 1e-05 beside a strip on 0 to 1e-08); no X is stored in any strip: {the delete; the X after the delete; the click; u; the waveforms; the X drawn; the X stored}" \
        [list $r $x1 $c $u [ms_trs $key] [ms_xs $key] [hu_xstored $key]] \
        [list 1 {{0 1e-08} {0 1e-08}} ok ok {v(b) {}} {{0 1e-08} {0 1e-08}} {{{} {}} {{} {}}}]
    set u2 [ms_keyu $key]
    check "H2270-P3 ...and a second u gives the deleted waveform back whole: two strips, each with its waveform on the run's range, nothing stored: {u; the waveforms; the X drawn; the X stored}" \
        [list $u2 [ms_trs $key] [ms_xs $key] [hu_xstored $key]] [list ok {v(b) v(a)} {{0 1e-08} {0 1e-08}} {{{} {}} {{} {}}}]
    check "H2270-P1 no background error" $::ms_bg {}
    ms_done $key

    # the FIRST strip emptied, and a box drawn in it after u
    set key [hu_run_base p4]
    pcall wviewer::delete_items {} {{0 0}} {} $key
    update
    hu_run $key
    set t2 [ms_trs $key]
    set c [hu_click_empty $key 1]
    set u [ms_keyu $key]
    check "H2270-P4 THE FIRST STRIP emptied by a delete, a later run that plots into it again, a click on an empty place of the other strip, u: the first strip is empty again on the X it showed (before: 0 to 1e-05 beside a strip on 0 to 1e-08): {the later run plotted; the click; u; the waveforms; the X drawn; the X stored}" \
        [list $t2 $c $u [ms_trs $key] [ms_xs $key] [hu_xstored $key]] \
        [list {v(b) v(a)} ok ok {{} v(a)} {{0 1e-08} {0 1e-08}} {{{} {}} {{} {}}}]
    ms_b3box $key 0
    check "H2270-P5 ...and a right-button box drawn in it then lands in the data's range, every strip on one X: {every X drawn lies in 0 to 10 ns; one X; it is a zoom}" \
        [list [hu_in_data $key] [llength [lsort -unique [ms_xs $key]]] [expr {[ms_x $key 0] ne {0 1e-08}}]] {1 1 1}
    check "H2270-P4 no background error" $::ms_bg {}
    ms_done $key

    # a strip on Log X
    set key [hu_run_base p6]
    ms_axis $key 1 {Log X}
    update
    pcall wviewer::clear_history $key
    pcall wviewer::delete_items {} {{1 0}} {} $key
    update
    set xd [ms_x $key 1]
    hu_run $key
    set u [ms_keyu $key]
    check "H2270-P6 THE SECOND STRIP ON Log X, emptied by a delete, a later run that plots into it again, u: the strip is empty again on the log range it showed after the delete (before: 0 to 1e-05): {the range after the delete is a log range (negative ends); u; the strip holds no waveform; its X is the one it showed}" \
        [list [expr {[string is double -strict [lindex $xd 0]] && [lindex $xd 0] < 0 && [lindex $xd 1] < 0}] $u [llength [lindex [ms_trs $key] 1]] [expr {[ms_x $key 1] eq $xd}]] {1 ok 0 1}
    check "H2270-P6 no background error" $::ms_bg {}
    ms_done $key
}

group H2270-S {
    foreach {tag e what} {
        s2 1 {the SECOND strip emptied}
        s1 0 {the FIRST strip emptied}
    } {
        set key [hu_run_base $tag]
        ms_shared $key 1
        pcall wviewer::delete_items {} [list [list $e 0]] {} $key
        update
        hu_run $key
        set t2 [lmap t [ms_trs $key] {llength $t}]
        set u [ms_keyu $key]
        set xs [ms_xs $key]
        ms_b3box $key $e
        check "H2270-S SHARED X ON, $what by a delete, a later run that plots into it again, u: both strips are on the run's range, the emptied one too (before: the emptied strip on 0 to 1e-05), and a right-button box drawn in it then lands in the data: {the later run plotted; u; the strip holds no waveform; the X drawn; after the box every X lies in 0 to 10 ns; one X}" \
            [list $t2 $u [llength [lindex [ms_trs $key] $e]] $xs [hu_in_data $key] [llength [lsort -unique [ms_xs $key]]]] \
            [list {1 1} ok 0 {{0 1e-08} {0 1e-08}} 1 1]
        ms_done $key
    }
    check "H2270-S no background error" $::ms_bg {}
}

group H2270-K {
    # ONE KEY FURTHER ON after the cure's u
    set key [hu_run_base k1]
    pcall wviewer::delete_items {} {{1 0}} {} $key
    update
    hu_run $key
    set plotted [ms_seen $key]
    ms_keyu $key
    set emptied [ms_seen $key]
    set U [ms_keyU $key]
    check "H2270-K1 after that u, U: the plot is back as it was seen: {U; seen as after the plot}" \
        [list $U [expr {[ms_seen $key] eq $plotted}]] {ok 1}
    set u [ms_keyu $key]
    check "H2270-K2 ...u again: the strip is emptied again and seen as after the first u (X 0 to 10 ns): {u; seen as after the first u; its X}" \
        [list $u [expr {[ms_seen $key] eq $emptied}] [ms_x $key 1]] {ok 1 {0 1e-08}}
    set f [hu_keyf $key]
    check "H2270-K3 ...f (View > Fit): both strips stay on the run's range, the emptied one on the X it showed; nothing is stored: {f; the X drawn; the X stored}" \
        [list $f [ms_xs $key] [hu_xstored $key]] [list ok {{0 1e-08} {0 1e-08}} {{{} {}} {{} {}}}]
    set c [hu_longer $key]
    check "H2270-K4 ...a run twice as long read with Ctrl-R: the strip that holds a waveform shows it whole, and the emptied strip stays on the X it showed, as after a delete alone (issue 2221): {Ctrl-R; the X drawn}" \
        [list $c [ms_xs $key]] [list ok {{0 2e-08} {0 1e-08}}]
    check "H2270-K1 no background error" $::ms_bg {}
    ms_done $key

    # a new run after the cure's u (the card's own bench)
    set key [hu_run_base k5]
    pcall wviewer::delete_items {} {{1 0}} {} $key
    update
    hu_run $key
    ms_keyu $key
    set emptied [ms_trs $key]
    hu_run $key
    check "H2270-K5 the card's steps, then a NEW RUN: it plots into the emptied strip again, both strips on the run's range: {after u; after the new run; the X drawn}" \
        [list $emptied [ms_trs $key] [ms_xs $key]] [list {v(b) {}} {v(b) v(a)} {{0 1e-08} {0 1e-08}}]
    check "H2270-K5 no background error" $::ms_bg {}
    ms_done $key

    # the redo of the delete itself
    set key [hu_base k6]
    pcall wviewer::delete_items {} {{2 0}} {} $key
    update
    set u [ms_keyu $key]
    set tu [lmap t [ms_trs $key] {llength $t}]
    set U [ms_keyU $key]
    check "H2270-K6 THE REDO OF THE DELETE (four strips; the third emptied, u, U): u gives the waveform back and U empties the strip again, on the X it showed: {u; waveforms a strip; U; waveforms a strip; the X drawn}" \
        [list $u $tu $U [lmap t [ms_trs $key] {llength $t}] [ms_xs $key]] \
        [list ok {1 2 1 1} ok {1 2 0 1} {{0 1e-08} {0 1e-08} {0 1e-08} {0 1e-08}}]
    check "H2270-K6 no background error" $::ms_bg {}
    ms_done $key
}

group H2270-O {
    # u of something else: the emptied strip shows what it shows (a zoom made
    # after the delete), the note is not asked
    set key [hu_base o1]
    pcall wviewer::delete_items {} {{2 0}} {} $key
    update
    ms_b3box $key 0
    set z [ms_x $key 2]
    pcall wviewer::add_graph $key
    update
    set u [ms_keyu $key]
    check "H2270-O1 u OF SOMETHING ELSE leaves the emptied strip on what it shows: the third strip emptied, a right-button box in the first strip (every strip on the box, the emptied one too), a strip added, u: the emptied strip is on the box still, as before this issue: {the box moved it; u; strips; its X is the box's}" \
        [list [expr {$z ne {0 1e-08}}] $u [llength [ms_gs $key]] [expr {[ms_x $key 2] eq $z}]] {1 ok 4 1}
    ms_done $key
    # a zoom between the delete and the plot
    set key [hu_run_base o2]
    pcall wviewer::delete_items {} {{1 0}} {} $key
    update
    ms_b3box $key 0
    set z [ms_x $key 1]
    hu_run $key
    set u [ms_keyu $key]
    check "H2270-O2 A ZOOM BETWEEN THE DELETE AND THE PLOT, then u: the emptied strip comes back on the X it had when it was emptied, 0 to 10 ns, not on the zoom and not off the data (before: 0 to 1e-05): {the zoom moved it; u; the emptied strip holds no waveform; its X; every X drawn lies in 0 to 10 ns}" \
        [list [expr {$z ne {0 1e-08}}] $u [llength [lindex [ms_trs $key] 1]] [ms_x $key 1] [hu_in_data $key]] {1 ok 0 {0 1e-08} 1}
    ms_done $key
    # the note comes with the delete, goes with a waveform, comes back with u
    set key [hu_run_base o3]
    set n0 [hu_notes $key]
    pcall wviewer::delete_items {} {{1 0}} {} $key
    update
    set n1 [hu_notes $key]
    hu_run $key
    set n2 [hu_notes $key]
    ms_keyu $key
    set n3 [hu_notes $key]
    ms_keyu $key
    set n4 [hu_notes $key]
    check "H2270-O3 THE NOTE (the key xemptied of a strip): none before the delete; the emptied strip's X after it; none once a waveform is in the strip; back with the u that empties the strip again; none after the u that gives the deleted waveform back: {before; after the delete; after the plot; after u; after the second u}" \
        [list $n0 $n1 $n2 $n3 $n4] [list {- -} {- {0 1e-08}} {- -} {- {0 1e-08}} {- -}]
    ms_done $key
    # the walk of u and U
    set key [hu_run_base o4]
    pcall wviewer::delete_items {} {{1 0}} {} $key
    update
    hu_run $key
    set h0 [hu_hist $key]
    set walk {}
    foreach k {u u u U U U} {
        if {$k eq {u}} { ms_keyu $key } else { ms_keyU $key }
        lappend walk [list [lmap t [ms_trs $key] {llength $t}] [ms_x $key 1]]
    }
    check "H2270-O4 THE WALK OF u AND U over the delete and the later run's plot: two steps; u u u and U U U walk them and stop, and the second strip is on 0 to 10 ns at every stop, emptied or not: {steps after the plot; per key: waveforms a strip, the second strip's X}" \
        [list $h0 $walk] \
        [list {2 0} {{{1 0} {0 1e-08}} {{1 1} {0 1e-08}} {{1 1} {0 1e-08}} {{1 0} {0 1e-08}} {{1 1} {0 1e-08}} {{1 1} {0 1e-08}}}]
    check "H2270-O no background error" $::ms_bg {}
    ms_done $key
}

set logf [pcall xschem get actionlog_filename]
## The keyboard under every `u` of this suite (ms_keyu, ms_focus in
## wave_xy_lib.tcl). A watch is started as the plot of a run starts it, the
## keyboard on the sheet; its next tick is taken out of the event loop and run
## by hand right after the helper answered that the plot has the keyboard,
## which is where the clock put it when two rows of this suite failed at a
## gate. hw_tick answers {the helper's answer, the keyboard is on the plot
## after the tick, the watch goes on}; `forget` 1 takes the click's sign away
## again before the tick, which is the helper as it was.
proc hw_tick {key forget} {
    set drw [ms_drw $key]
    set top [winfo toplevel $drw]
    catch {raise .} ; focus -force .drw ; update
    pcall ase::ui::kbd_back .drw {} 0 0 [list $top]
    set id [lindex $::ase::ui::kbdwatch 2]
    set tick [lindex [after info $id] 0]
    after cancel $id
    set a [ms_focus $key]
    if {$forget} { array unset ::ase::ui::kbdclick }
    uplevel #0 $tick
    set r [list $a [expr {[focus -displayof $drw] eq $drw}] $::ase::ui::kbdback]
    catch {after cancel [lindex $::ase::ui::kbdwatch 2]}
    set ::ase::ui::kbdwatch {} ; set ::ase::ui::kbdback 0
    return $r
}
group H2270-W {
    if {![winfo exists .drw]} {
        puts "skip: H2270-W -- no sheet canvas .drw here to hold the keyboard before the plot"
    } else {
        set key [hu_run_base w1]
        check "H2270-W1 THE KEYBOARD UNDER THIS SUITE'S KEYS: a tick of the watch a run's plot starts, put between the helper's answer and the key, leaves the keyboard on the plot and the watch ends (the helper gives the sign a click on the window gives): {the helper's answer; the keyboard is on the plot after the tick; the watch goes on}" \
            [hw_tick $key 0] {1 1 0}
        check "H2270-W2 ...and the row can fail: with the click's sign taken away again the same tick takes the keyboard back to the sheet and the watch goes on, which is what the two rows met: {the helper's answer; the keyboard is on the plot after the tick; the watch goes on}" \
            [hw_tick $key 1] {1 0 1}
        hu_run $key
        set h0 [hu_hist $key]
        set u [ms_keyu $key]
        check "H2270-W3 ...and after a run's plot the key the helper sends lands in the plot: u takes back that plot: {steps to take back and to give again before; u; after}" \
            [list $h0 $u [hu_hist $key]] {{1 0} ok {0 1}}
        check "H2270-W no background error" $::ms_bg {}
        ms_done $key
    }
}

if {$logf eq {} || [string match ERR:* $logf]} {
    puts "skip: H2270-L rows -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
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
        set lf [file join $::scratch replay_2270.log]
        set f [open $lf w] ; puts $f [join $lines \n] ; close $f
        set r [pcall replay_action_log $lf]
        update
        file delete -force $lf
        return $r
    }
    group H2270-L {
        set key [hu_base la]
        set n0 [logsize]
        pcall wviewer::delete_items {} {{2 0}} {} $key
        update
        ms_keyu $key
        ms_keyU $key
        set lines [loggained $n0]
        set sess [list [ms_trs $key] [ms_xs $key] [hu_xstored $key] [hu_hist $key]]
        ms_done $key
        check "H2270-L1 the delete, u and U write the lines they wrote before this issue: {lines; the delete's; the second; the last}" \
            [list [llength $lines] [lindex $lines 0] [lindex [lindex $lines 1] 0] [lindex [lindex $lines end] 0]] \
            [list 3 [list wviewer::delete_items {} {{2 0}} {} $key] wviewer::undo wviewer::redo]
        set key [hu_base la]
        set r [replay_lines $lines]
        check "H2270-L2 THOSE LINES GIVEN AGAIN on a viewer built the same way end on the session's picture: the third strip emptied by the redo, every strip on 0 to 10 ns, nothing stored, the same steps: {the replay answered; as the session; the X drawn}" \
            [list [string match ERR:* $r] [expr {[list [ms_trs $key] [ms_xs $key] [hu_xstored $key] [hu_hist $key]] eq $sess}] [ms_xs $key]] \
            [list 0 1 {{0 1e-08} {0 1e-08} {0 1e-08} {0 1e-08}}]
        ms_done $key
        # THE CARD'S OWN ROAD in the log: the delete, a later run's plot into
        # the emptied strip, u. The run and the u of its plot are comments in
        # the log (a replay does not run a simulation), so the lines given
        # again end with the strip emptied by the delete, on the X the delete
        # left: the picture the session itself now ends on.
        set key [hu_run_base lb]
        set n0 [logsize]
        pcall wviewer::delete_items {} {{1 0}} {} $key
        update
        hu_run $key
        hu_click_empty $key 0
        ms_keyu $key
        set lines [loggained $n0]
        set sess [list [ms_trs $key] [ms_xs $key]]
        ms_done $key
        set key [hu_run_base lb]
        set r [replay_lines $lines]
        check "H2270-L3 THE CARD'S ROAD GIVEN AGAIN (the delete, a later run's plot, a click on an empty place of the first strip, u): the live lines are the delete and the click (the strip clicked is the one a plot goes to), and on a viewer built the same way they end on what the session showed at its end: the second strip empty on 0 to 10 ns beside the first (before: the session ended on 0 to 10 us and its replay on 0 to 10 ns): {the live lines; the replay answered; the session's end: waveforms, X drawn; the replay's end}" \
            [list $lines [string match ERR:* $r] $sess [list [ms_trs $key] [ms_xs $key]]] \
            [list [list [list wviewer::delete_items {} {{1 0}} {} $key] [list wviewer::set_target_strip 0 $key]] 0 {{v(b) {}} {{0 1e-08} {0 1e-08}}} {{v(b) {}} {{0 1e-08} {0 1e-08}}}]
        ms_done $key
        # A DOOR OF ISSUE 2271 in the log: the delete, a right-button box drawn
        # in the emptied strip, the same result shown again from the results bar
        set key [hu_base lc]
        set n0 [logsize]
        pcall wviewer::delete_items {} {{2 0}} {} $key
        update
        ms_b3box $key 2
        pcall wviewer::rawbar_load $key $::ms_raw
        update
        set lines [loggained $n0]
        set sess [list [lmap t [ms_trs $key] {llength $t}] [ms_xs $key] [hu_xstored $key]]
        ms_done $key
        set key [hu_base lc]
        set r [replay_lines $lines]
        check "H2270-L4 A DOOR OF ISSUE 2271 GIVEN AGAIN (the delete, a box drawn in the emptied strip, the same result from the results bar): the replay ends on the session's picture, every strip on 0 to 10 ns, the box dropped in the emptied strip as in the others (before: the session and its replay both ended with the emptied strip held on the box): {live lines; the replay answered; as the session; waveforms a strip; the X drawn}" \
            [list [llength $lines] [string match ERR:* $r] [expr {[list [lmap t [ms_trs $key] {llength $t}] [ms_xs $key] [hu_xstored $key]] eq $sess}] [lmap t [ms_trs $key] {llength $t}] [ms_xs $key]] \
            [list 3 0 1 {1 2 0 1} {{0 1e-08} {0 1e-08} {0 1e-08} {0 1e-08}}]
        check "H2270-L no background error" $::ms_bg {}
        ms_done $key
    }
}

ms_end
