## test_wave_delete_keeps_windows_2221.tcl -- issue 2221: in the Waveform Viewer
## a delete (Graph > Delete..., the Delete key, a waveform's own Delete Trace)
## leaves the X and Y windows of the strips that stay as they were.
##
## WHAT THE USER MET: after a delete of any strip or waveform every strip that
## stayed had the X and Y window it showed written into it. A later run that
## was longer or higher, read with Ctrl-R, was drawn cut off where the old one
## ended (0 to 10 ns and 0 to 1 where the run reached 20 ns and 2), with no
## word: a curve that reads as a run that ended early.
## NOW the delete carries the view as Graph > Close SubWin and Graph > Keep
## Selected Only carry it (wviewer::delete_items: wviewer::view_take,
## wviewer::view_keep, wviewer::step_holds_view): an automatic strip stays
## automatic, a strip somebody zoomed stays zoomed, and `u` shows every strip
## as it stood.
##
## Bands (both arms)
##   NA2221-A  the command asked of a viewer that is not there; the delete's
##             own lines in the source, Delete Empty Strips' and the marker
##             hook's
## Bands (display arm only)
##   NA2221-S  a whole strip deleted: the strips that stay are automatic, and
##             a longer and higher run read with Ctrl-R is shown whole
##   NA2221-K  the Delete key on a selected waveform: the same; a strip that
##             loses its tallest waveform is fitted to what is left
##   NA2221-Z  a strip somebody zoomed stays zoomed; a zoomed strip that goes
##             comes back zoomed with u, and nothing is written into the model
##   NA2221-U  the walk of u and U, with one edit before the delete
##   NA2221-D  the strip a delete empties goes on showing what it showed; a
##             box drawn in it; a waveform plotted into it; u; a longer run
##   NA2221-R  Shared X on and the emptied strip first, then a move, a marker
##   NA2221-E  Delete Empty Strips (the key e) leaves the windows as the
##             delete does
##   NA2221-M  a marker placed writes no window
## Band (display arm with the session log on: --logdir)
##   NA2221-L  the delete's line of the session log is the line it was, and a
##             replay of it ends on the same strips, automatic
##
## REGISTERED IN `hcases` AND `dcases`.
##
## Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
##   tests/headless/run_suites.sh --nogui test_wave_delete_keeps_windows_2221
##   tests/headless/run_suites.sh test_wave_delete_keeps_windows_2221
##   tests/headless/run_suites.sh --logdir test_wave_delete_keeps_windows_2221

source [file join [file dirname [info script]] scratch.tcl]
set scratch [test_scratch wave_delete_keeps_windows_2221]
source [file join [file dirname [info script]] wave_xy_lib.tcl]
set repo [file normalize [file join [file dirname [info script]] .. ..]]
proc dk_slurp {f} { set fd [open $f r] ; set t [read $fd] ; close $fd ; return $t }
proc dk_body {src name} {
    set i [string first "\nproc $name " $src]
    if {$i < 0} { return {} }
    set j [string first "\nproc " $src [expr {$i + 5}]]
    return [string range $src $i [expr {$j < 0 ? [string length $src] : $j}]]
}

group NA2221-A {
    check "NA2221-A1 the delete asked of a viewer that is not there: an empty answer, no error" \
        [pcall wviewer::delete_items {0} {} {} no/such/viewer] {}
    set b [dk_body [dk_slurp [file join $repo src wave_viewer.tcl]] wviewer::delete_items]
    set code {}
    foreach l [split $b \n] { if {![regexp {^\s*#} $l]} { append code $l \n } }
    check "NA2221-A2 the delete's own lines: the fold that writes no axis (not the full one), the view read before the step is pushed, the view beside the step, and the one rebuild handed the view of the strips that stay: {full folds; folds with no axis; the view read; the step given it; rebuilds that carry it; plain rebuilds}" \
        [list [regexp -all {wviewer::capture_live_graph_state \$token} $code] \
              [regexp -all {wviewer::capture_live_view_state \$token} $code] \
              [regexp -all {set view \[wviewer::view_take \$token\]} $code] \
              [regexp -all {wviewer::step_holds_view \$token \$view} $code] \
              [regexp -all {wviewer::regenerate \$token \[wviewer::emptied_carry_x \$token \\\n\s*\[wviewer::view_keep \$token \$view} $code] \
              [regexp -all -line {wviewer::regenerate \$token\s*$} $code]] {0 1 1 1 1 0}
    set b [dk_body [dk_slurp [file join $repo src wave_viewer.tcl]] wviewer::delete_empty_strips]
    set code {}
    foreach l [split $b \n] { if {![regexp {^\s*#} $l]} { append code $l \n } }
    check "NA2221-A3 Delete Empty Strips goes the delete's way (the repair pass): {full folds; folds with no axis; the view read; the step given it; rebuilds that carry it; plain rebuilds}" \
        [list [regexp -all {wviewer::capture_live_graph_state \$token} $code] \
              [regexp -all {wviewer::capture_live_view_state \$token} $code] \
              [regexp -all {set view \[wviewer::view_take \$token\]} $code] \
              [regexp -all {wviewer::step_holds_view \$token \$view} $code] \
              [regexp -all {wviewer::regenerate \$token \[wviewer::view_keep \$token \$view} $code] \
              [regexp -all -line {wviewer::regenerate \$token\s*$} $code]] {0 1 1 1 1 0}
    set b [dk_body [dk_slurp [file join $repo src wave_viewer.tcl]] wviewer::marker_changed]
    set code {}
    foreach l [split $b \n] { if {![regexp {^\s*#} $l]} { append code $l \n } }
    check "NA2221-A4 the hook of a marker writes no axis (the repair pass): {folds that write the ranges; the fold with no markers and no ranges; the view read; the step given it}" \
        [list [regexp -all -line {wviewer::capture_live_graph_state \$token( 1)?\s*$} $code] \
              [regexp -all -line {wviewer::capture_live_graph_state \$token 1 1\s*$} $code] \
              [regexp -all {set view \[wviewer::view_take \$token\]} $code] \
              [regexp -all {wviewer::step_holds_view \$token \$view} $code]] {0 1 1 1}
}

if {!$GUI} {
    puts "skip: NA2221-S, NA2221-K, NA2221-Z, NA2221-U, NA2221-D, NA2221-R, NA2221-E and NA2221-M need a display (the real viewer and real keys)"
    puts "skip: NA2221-L rows need a display and the session log (--logdir)"
    ms_end
}

## four plain strips over the transient: {v(a)} {v(b) v(a)} {v(b)} {v(a)}; the
## fixture's run is 10 ns long and 1 V high; the history starts there
proc dk_base {sub} {
    set key [ms_session $sub tbdk]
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
proc dk_sel {key gi ni} {
    set r [pcall wviewer::with_edit $key [list xschem setprop -fast rect 2 $gi hilight_wave $ni]]
    update
    return $r
}
proc dk_hist {key} { return [pcall wviewer::history_depth $key] }
## the windows the model stores, per strip {X Y} ({} {} is automatic)
proc dk_stored {key} {
    set o {} ; set i -1
    foreach G [ms_gs $key] { incr i ; lappend o [list [ms_stored $key $i] [ms_ystored $key $i]] }
    return $o
}
proc dk_auto {n} { return [lrepeat $n {{{} {}} {{} {}}}] }
## a run twice as long and twice as high, read with Ctrl-R
proc dk_longer {key} {
    ms_tran $::ms_raw 20e-9 2.0
    file mtime $::ms_raw [expr {[file mtime $::ms_raw] + 5}]
    set r [ms_ctrlr $key]
    update
    return $r
}
## a real key on the plot: the keyboard there first, the pointer over strip gi
proc dk_press {key ks st {gi 0}} {
    lassign [ms_inpix $key $gi] px py
    if {![ms_focus $key]} { return NOFOCUS }
    ms_ev $key <Motion> -x $px -y $py -state 0
    ms_ctx $key
    ms_ev $key <KeyPress> -keysym $ks -state $st -x $px -y $py
    ms_ev $key <KeyRelease> -keysym $ks -state $st -x $px -y $py
    ms_ctx $key
    return ok
}

group NA2221-S {
    set key [dk_base s1]
    set r [pcall wviewer::delete_items {3} {} {} $key]
    update
    set st [dk_stored $key]
    set h [dk_hist $key]
    set c [dk_longer $key]
    check "NA2221-S1 FOUR AUTOMATIC STRIPS, THE FOURTH DELETED (what OK of Graph > Delete... runs): no X and no Y window is written into the three strips that stay (before: 0 to 1e-08 and 0 to 1 in each), and a run twice as long and twice as high, read with Ctrl-R, is shown whole in every one (before: cut off at 10 ns and 1 V): {the delete's answer; the windows stored; Ctrl-R; the X drawn; the Y drawn}" \
        [list $r $st $c [ms_xs $key] [ms_ys $key]] [list 1 [dk_auto 3] ok {{0 2e-08} {0 2e-08} {0 2e-08}} {{0 2} {0 2} {0 2}}]
    check "NA2221-S2 ...the delete made one undo step, and u after that run gives the four strips back, automatic, on the run in view" \
        [list $h [ms_keyu $key] [llength [ms_gs $key]] [dk_stored $key] [ms_xs $key]] \
        [list {1 0} ok 4 [dk_auto 4] {{0 2e-08} {0 2e-08} {0 2e-08} {0 2e-08}}]
    check "NA2221-S no background error" $::ms_bg {}
    ms_done $key
}

group NA2221-K {
    set key [dk_base k1]
    dk_sel $key 1 1
    set sel [pcall wviewer::selection_pairs [ms_drw $key]]
    set p [dk_press $key Delete 0 1]
    update
    set st [dk_stored $key]
    set trs [ms_trs $key]
    set c [dk_longer $key]
    check "NA2221-K1 THE Delete KEY on a selected waveform of the second strip (a real key on the plot): the waveform is gone, no window is written into any strip, and the longer and higher run read with Ctrl-R is shown whole in all four: {a waveform was selected; the key; the strips' waveforms; the windows stored; Ctrl-R; the X drawn; the Y drawn}" \
        [list [expr {[llength $sel] == 1}] $p [lmap t $trs {llength $t}] $st $c [ms_xs $key] [ms_ys $key]] \
        [list 1 ok {1 1 1 1} [dk_auto 4] ok {{0 2e-08} {0 2e-08} {0 2e-08} {0 2e-08}} {{0 2} {0 2} {0 2} {0 2}}]
    check "NA2221-K no background error" $::ms_bg {}
    ms_done $key

    ## A STRIP THAT LOSES ITS TALLEST WAVEFORM: the first strip holds v(a) (0 to
    ## 1) and an expression three times as high. Nobody moved its Y, so it is
    ## fitted again to what is left (the viewer's rule for a strip whose
    ## waveforms changed, wviewer::view_entries); before this issue it kept 0 to
    ## 3, written into it, and held the next run on it too.
    set key [dk_base k2]
    set e [pcall wviewer::add_trace $key 0 {v(a) 3 *} tall]
    update
    pcall wviewer::clear_history $key
    set y0 [ms_y $key 0]
    dk_sel $key 0 1
    set sel [pcall wviewer::selection_pairs [ms_drw $key]]
    set p [dk_press $key Delete 0 0]
    update
    set st [dk_stored $key]
    set n1 [llength [lindex [ms_trs $key] 0]]
    set y1 [ms_y $key 0]
    set c [dk_longer $key]
    check "NA2221-K2 A STRIP THAT LOSES ITS TALLEST WAVEFORM (v(a) and an expression three times as high in the first strip; the Delete key on the expression): the strip showed 0 to 3, it is fitted to the waveform that is left (0 to 1; before: 0 to 3, written into it), nothing is stored, and the higher run read with Ctrl-R is shown whole (0 to 2; before: still 0 to 3): {the expression was added; Y before; a waveform was selected; the key; waveforms left in the strip; Y after the delete; the windows stored; Ctrl-R; Y after the run}" \
        [list $e $y0 [expr {[llength $sel] == 1}] $p $n1 $y1 $st $c [ms_y $key 0]] \
        [list {} {0 3} 1 ok 1 {0 1} [dk_auto 4] ok {0 2}]
    check "NA2221-K2 no background error" $::ms_bg {}
    ms_done $key
}

group NA2221-Z {
    # a strip somebody zoomed stays zoomed across the delete of another strip
    # (a right-button box moves the X of every strip of its subwindow, and the
    # Y of the strip it is drawn in)
    set key [dk_base z1]
    ms_b3box $key 1
    set z [list [ms_x $key 1] [ms_y $key 1]]
    set was [lrange [ms_seen $key] 0 2]
    set r [pcall wviewer::delete_items {3} {} {} $key]
    update
    check "NA2221-Z1 A STRIP SOMEBODY ZOOMED (a right-button box in the second strip), then the fourth strip deleted: the three strips that stay show what they showed (the second the window of the box), and the model holds no window for any of them: {the box moved the window; shown after the delete as before it; stored}" \
        [list [expr {[lindex $z 0] ne {0 1e-08}}] [expr {[ms_seen $key] eq $was}] [dk_stored $key]] \
        [list 1 1 [dk_auto 3]]
    dk_longer $key
    set seen1 [ms_seen $key]
    ms_done $key
    ## the same with no delete: what the zoomed strips show after that run
    set key [dk_base z1n]
    ms_b3box $key 1
    dk_longer $key
    set seen0 [lrange [ms_seen $key] 0 2]
    check "NA2221-Z1b ...and after the longer and higher run read with Ctrl-R the three strips show what they show with no delete at all (the zoom kept, what was automatic fitted to the new run)" \
        [expr {$seen1 eq $seen0}] 1
    ms_done $key
    # the zoomed strip itself goes, and comes back zoomed
    set key [dk_base z2]
    ms_b3box $key 1
    set z [list [ms_x $key 1] [ms_y $key 1]]
    set full [ms_seen $key]
    set r [pcall wviewer::delete_items {1} {} {} $key]
    update
    set after [llength [ms_gs $key]]
    set u [ms_keyu $key]
    check "NA2221-Z2 THE ZOOMED STRIP DELETED, then u: the four strips are back as they were seen, the second on the window of the box, and no window is stored in any (the step holds the view, the model does not): {strips after the delete; u; seen as before; stored}" \
        [list $after $u [expr {[ms_seen $key] eq $full}] [dk_stored $key]] [list 3 ok 1 [dk_auto 4]]
    set U [ms_keyU $key]
    check "NA2221-Z3 ...and U takes the strip away again: three strips, automatic" \
        [list $U [llength [ms_gs $key]] [dk_stored $key]] [list ok 3 [dk_auto 3]]
    check "NA2221-Z no background error" $::ms_bg {}
    ms_done $key
}

group NA2221-U {
    # one edit before the delete: u gives back exactly the delete, then the edit
    set key [dk_base u1]
    pcall wviewer::add_graph $key
    update
    set five [ms_trs $key]
    set r [pcall wviewer::delete_items {0} {{2 0}} {} $key]
    update
    set del [ms_trs $key]
    set h [dk_hist $key]
    ms_keyu $key
    set u1 [ms_trs $key]
    ms_keyu $key
    set u2 [ms_trs $key]
    ms_keyU $key ; ms_keyU $key
    set U2 [ms_trs $key]
    check "NA2221-U1 AN EDIT BEFORE THE DELETE (a strip added), then one delete of the first strip and of the third strip's waveform: one step; u gives back what the delete took and nothing else, a second u takes the added strip away, U twice ends where the delete ended: {things deleted; steps; after the delete; after u; after the second u; after U U}" \
        [list $r $h $del [expr {$u1 eq $five}] $u2 [expr {$U2 eq $del}]] \
        [list 2 {2 0} {{v(b) v(a)} {} v(a) {}} 1 {v(a) {v(b) v(a)} v(b) v(a)} 1]
    check "NA2221-U no background error" $::ms_bg {}
    ms_done $key
}

## --- THE REPAIR PASS (the second reading of the item) -----------------------
## 1 when every strip draws an X inside the first run's range (0 to 10 ns)
proc dk_in_data {key} {
    foreach x [ms_xs $key] {
        lassign $x a b
        if {![string is double -strict $a] || ![string is double -strict $b]} { return 0 }
        if {$a < -1e-12 || $b > 1.0001e-08 || $b <= $a} { return 0 }
    }
    return 1
}
proc dk_marks {key} { return [lmap G [ms_gs $key] {llength [wviewer::markers_numbers [wviewer::dget $G markers {}]]}] }

group NA2221-D {
    # the third strip's one waveform deleted: the strip stays and goes on
    # showing what it showed. Handed back after the build it came up on the
    # window of a strip with nothing in it (X 0 to 1e-05, Y 0 to 2), and the
    # designer's next action carried that window to every strip.
    set key [dk_base d1]
    set was [list [ms_x $key 2] [ms_y $key 2]]
    set r [pcall wviewer::delete_items {} {{2 0}} {} $key]
    update
    check "NA2221-D1 THE STRIP A DELETE EMPTIES (the third strip's one waveform deleted) goes on showing the X and Y it showed (handed back: X 0 to 1e-05 and Y 0 to 2); its X is carried and not stored, its Y is held in that one strip, and no other strip stores a window: {the answer; waveforms a strip; the emptied strip shows what it showed; the windows stored}" \
        [list $r [lmap t [ms_trs $key] {llength $t}] [expr {[list [ms_x $key 2] [ms_y $key 2]] eq $was}] [dk_stored $key]] \
        [list 1 {1 2 0 1} 1 [list {{{} {}} {{} {}}} {{{} {}} {{} {}}} {{{} {}} {0 1}} {{{} {}} {{} {}}}]]
    ms_b3box $key 2
    check "NA2221-D2 A RIGHT-BUTTON BOX DRAWN IN THE EMPTIED STRIP: every strip is on the place of the box INSIDE THE DATA'S RANGE (handed back: every strip a thousand times off, on 2.5e-06 to 4.6e-06, no waveform in the picture): {every X drawn lies in 0 to 10 ns; the four strips are on one X; it is a zoom}" \
        [list [dk_in_data $key] [llength [lsort -unique [ms_xs $key]]] [expr {[ms_x $key 0] ne {0 1e-08}}]] {1 1 1}
    ms_done $key
    set key [dk_base d3]
    pcall wviewer::delete_items {} {{2 0}} {} $key
    update
    ms_key $key <Control-Key-g>
    ms_key $key <Control-Key-g>
    ms_shared $key 1
    check "NA2221-D3 ...and it still shows them after the rebuilds that follow (Ctrl-G twice, Shared X ticked), with no X stored: {X; Y; the X the model holds}" \
        [list [ms_x $key 2] [ms_y $key 2] [lindex [dk_stored $key] 2 0]] [list {0 1e-08} {0 1} {{} {}}]
    ms_b3box $key 2
    check "NA2221-D3b ...and a right-button box drawn in it THEN, under Shared X: every strip is on the place of the box inside the data's range: {every X drawn lies in 0 to 10 ns; one X; a zoom}" \
        [list [dk_in_data $key] [llength [lsort -unique [ms_xs $key]]] [expr {[ms_x $key 0] ne {0 1e-08}}]] {1 1 1}
    ms_done $key
    set key [dk_base d3c]
    pcall wviewer::delete_items {} {{2 0}} {} $key
    update
    set t2 [pcall wviewer::new_tab $key]
    update
    set back [pcall wviewer::select_tab 1 $key]
    update
    check "NA2221-D3c ...and after a second tab was made and the first selected again: {the tab; selected; X; Y}" \
        [list [expr {$t2 ne {} && ![string match ERR:* $t2]}] $back [ms_x $key 2] [ms_y $key 2]] [list 1 1 {0 1e-08} {0 1}]
    ms_done $key
    set key [dk_base d4]
    pcall wviewer::delete_items {} {{2 0}} {} $key
    update
    set e [pcall wviewer::add_trace $key 2 {v(a) 3 *} tall]
    update
    # TURNED BY ISSUE 2279 (2026-12-13): until then this row held "the strip
    # keeps the Y window of the waveform that left" (0 to 1), which issue 1945,
    # Open 5 had left with the user. The user answered on 2026-12-12 that every
    # such strip is fitted, and the plot that fills the strip now gives the
    # held window up (wviewer::emptied_fit_y). The X is as it was.
    check "NA2221-D4 A WAVEFORM PLOTTED INTO THE EMPTIED STRIP IS FITTED IN Y (issue 2279, the user's answer on issue 1945, Open 5; until then the strip kept the Y window of the waveform that left, 0 to 1), and its X is the one the strip showed: {added; Y; X}" \
        [list $e [ms_y $key 2] [ms_x $key 2]] [list {} {0 3} {0 1e-08}]
    ms_done $key
    set key [dk_base d5]
    pcall wviewer::delete_items {} {{2 0}} {} $key
    update
    set u [ms_keyu $key]
    check "NA2221-D5 u after it: the four strips with their waveforms, automatic, nothing stored" \
        [list $u [lmap t [ms_trs $key] {llength $t}] [dk_stored $key] [ms_xs $key]] \
        [list ok {1 2 1 1} [dk_auto 4] {{0 1e-08} {0 1e-08} {0 1e-08} {0 1e-08}}]
    ms_done $key
    set key [dk_base d6]
    pcall wviewer::delete_items {} {{2 0}} {} $key
    update
    set c [dk_longer $key]
    check "NA2221-D6 the longer and higher run read with Ctrl-R: the three strips that hold a waveform show it whole, and the emptied strip stays on the window it showed, as before this issue: {Ctrl-R; X; Y}" \
        [list $c [ms_xs $key] [ms_ys $key]] \
        [list ok {{0 2e-08} {0 2e-08} {0 1e-08} {0 2e-08}} {{0 2} {0 2} {0 1} {0 2}}]
    ms_done $key
    # Shared X on: `u`, `U` and Graph > Axes... hand the first strip's X to the
    # other strips as the Shared X tick does, and a strip whose first strip
    # names none lost the X it carried; the emptied strip then came up on the
    # window of an empty strip
    set key [dk_base d7]
    ms_shared $key 1
    pcall wviewer::delete_items {} {{2 0}} {} $key
    update
    ms_b3box $key 2
    set u [ms_keyu $key]
    check "NA2221-D7 SHARED X ON, the third strip emptied, a right-button box drawn in it, then u: the emptied strip is back on the window it showed, with the three others (the repair pass's first cut: X 0 to 1e-05 in the emptied strip): {u; X of every strip; Y of the emptied strip}" \
        [list $u [ms_xs $key] [ms_y $key 2]] [list ok {{0 1e-08} {0 1e-08} {0 1e-08} {0 1e-08}} {0 1}]
    ms_b3box $key 2
    check "NA2221-D7b ...and a box drawn in it then: every strip is on the place of the box inside the data's range: {every X drawn lies in 0 to 10 ns; one X}" \
        [list [dk_in_data $key] [llength [lsort -unique [ms_xs $key]]]] {1 1}
    ms_done $key
    set key [dk_base d8]
    ms_shared $key 1
    pcall wviewer::delete_items {} {{2 0}} {} $key
    update
    set t [ms_axes $key 1 {y1 0.2 y2 0.8}]
    check "NA2221-D8 SHARED X ON, the third strip emptied, then Graph > Axes... gives the SECOND strip a Y window: the emptied strip stays on the X it showed (the repair pass's first cut: 0 to 1e-05): {the form; X of every strip; the second strip's Y}" \
        [list $t [ms_xs $key] [ms_y $key 1]] [list ok {{0 1e-08} {0 1e-08} {0 1e-08} {0 1e-08}} {0.2 0.8}]
    check "NA2221-D no background error" $::ms_bg {}
    ms_done $key
}

group NA2221-R {
    # SHARED X ON AND THE EMPTIED STRIP FIRST: the commands that store what
    # every strip shows (a move; issue 2221, Open 1) store the first strip's
    # window, and Shared X hands the first strip's stored X to every strip.
    # Handed back that was the window of an empty strip: every waveform on a
    # thousandth of its run at once.
    foreach {tag what script} {
        r1 {a waveform moved between two other strips} {wviewer::move_trace 1 1 2 %K}
        r2 {a strip moved (the third to the fourth place)} {wviewer::move_strip 2 3 %K}
    } {
        set key [dk_base $tag]
        ms_shared $key 1
        pcall wviewer::delete_items {} {{0 0}} {} $key
        update
        set cmd {}
        foreach w $script { lappend cmd [expr {$w eq "%K" ? $key : $w}] }
        set r [pcall {*}$cmd]
        update
        check "NA2221-R SHARED X ON, THE FIRST STRIP EMPTIED BY A DELETE, then $what: every strip stays on the data's range (handed back: every strip on 0 to 1e-05 at once): {the command answered; every X drawn lies in 0 to 10 ns; the second strip's X}" \
            [list [expr {$r ne {} && ![string match ERR:* $r]}] [dk_in_data $key] [ms_x $key 1]] {1 1 {0 1e-08}}
        ms_done $key
    }
    set key [dk_base r3]
    ms_shared $key 1
    pcall wviewer::delete_items {} {{0 0}} {} $key
    update
    ms_ctx $key
    set m [pcall wviewer::with_edit $key {xschem graph_marker add_at 1 0 0 5}]
    update
    ms_key $key <Control-Key-g>
    ms_key $key <Control-Key-g>
    set in [dk_in_data $key]
    set c [dk_longer $key]
    check "NA2221-R3 ...then a marker placed on the second strip and a rebuild (Ctrl-G twice): every strip stays on the data's range (handed back: every strip drawn on 0 to 1e-05), and the longer run read with Ctrl-R is shown whole in the strips that hold a waveform: {the marker; in the data's range; Ctrl-R; X of the second, third and fourth strip}" \
        [list $m $in $c [lrange [ms_xs $key] 1 3]] [list 1 1 ok {{0 2e-08} {0 2e-08} {0 2e-08}}]
    check "NA2221-R no background error" $::ms_bg {}
    ms_done $key
}

group NA2221-E {
    # Graph > Delete Empty Strips, the key `e`: the next key after a delete
    # that left an empty strip. It took the full fold as the delete had.
    set key [dk_base e1]
    pcall wviewer::delete_items {} {{2 0}} {} $key
    update
    set p [dk_press $key e 0 0]
    update
    set n [llength [ms_gs $key]]
    set st [dk_stored $key]
    set h [dk_hist $key]
    set c [dk_longer $key]
    check "NA2221-E1 Delete Empty Strips (the key e) AFTER A DELETE THAT LEFT AN EMPTY STRIP: the empty strip is gone, one more undo step, no window is written into the three strips that stay (handed back: 0 to 1e-08 and 0 to 1 in each), and the longer and higher run read with Ctrl-R is shown whole: {the key; strips; steps; the windows stored; Ctrl-R; X; Y}" \
        [list $p $n $h $st $c [ms_xs $key] [ms_ys $key]] \
        [list ok 3 {2 0} [dk_auto 3] ok {{0 2e-08} {0 2e-08} {0 2e-08}} {{0 2} {0 2} {0 2}}]
    ms_done $key
    set key [dk_base e2]
    ms_b3box $key 1
    set was [ms_seen $key]
    pcall wviewer::add_graph $key
    update
    set r [pcall wviewer::delete_empty_strips $key]
    update
    set after [ms_seen $key]
    set u [ms_keyu $key]
    check "NA2221-E2 A ZOOMED STRIP, a strip added and Delete Empty Strips: the four strips show what they showed, nothing stored; u gives the empty strip back: {the answer; shown as before; stored; u; strips}" \
        [list $r [expr {$after eq $was}] [dk_stored $key] $u [llength [ms_gs $key]]] [list 1 1 [dk_auto 5] ok 5]
    check "NA2221-E no background error" $::ms_bg {}
    ms_done $key
}

group NA2221-M {
    # a marker placed (what the key `m` runs): the hook wrote the window of
    # every strip into the model, as the delete had
    set key [dk_base m1]
    ms_ctx $key
    set m [pcall wviewer::with_edit $key {xschem graph_marker add_at 1 0 0 5}]
    update
    set mk [dk_marks $key]
    set st [dk_stored $key]
    set h [dk_hist $key]
    set c [dk_longer $key]
    check "NA2221-M1 A MARKER PLACED (the engine's own command): the marker is in the model, one undo step, and NO window is written into any strip (handed back: 0 to 1e-08 and 0 to 1 in each); the longer and higher run read with Ctrl-R is shown whole: {the command; markers a strip; steps; the windows stored; Ctrl-R; X; Y}" \
        [list $m $mk $h $st $c [ms_xs $key] [ms_ys $key]] \
        [list 1 {0 1 0 0} {1 0} [dk_auto 4] ok {{0 2e-08} {0 2e-08} {0 2e-08} {0 2e-08}} {{0 2} {0 2} {0 2} {0 2}}]
    set u [ms_keyu $key]
    check "NA2221-M2 ...u takes the marker away and leaves the strips automatic" \
        [list $u [dk_marks $key] [dk_stored $key]] [list ok {0 0 0 0} [dk_auto 4]]
    ms_done $key
    set key [dk_base m3]
    ms_b3box $key 1
    set was [ms_seen $key]
    ms_ctx $key
    pcall wviewer::with_edit $key {xschem graph_marker add_at 1 0 0 5}
    update
    ms_key $key <Control-Key-g>
    ms_key $key <Control-Key-g>
    set kept [expr {[ms_seen $key] eq $was}]
    set st [dk_stored $key]
    set u [ms_keyu $key]
    check "NA2221-M3 A ZOOM, THEN A MARKER, THEN TWO REBUILDS (Ctrl-G twice): the zoom is kept and nothing is stored; u (the marker taken back) shows the zoom still: {kept; stored; u; kept after u}" \
        [list $kept $st $u [expr {[ms_seen $key] eq $was}]] [list 1 [dk_auto 4] ok 1]
    check "NA2221-M no background error" $::ms_bg {}
    ms_done $key
}

## --- THE SECOND REPAIR PASS: the doors that carry nothing --------------------
## A result shown from the results bar, wviewer::display_raw and a saved state
## rebuild from the model alone. The X of the strip a delete emptied is on
## screen only, so the strip came up on the window of an empty strip (X 0 to
## 1e-05) and the designer's next action carried that window to every strip.
## At those doors the X it shows is written for it (wviewer::emptied_x_held):
## into the model at the two live doors, into the snapshot for a saved state.
proc dk_door {door key} {
    set r {}
    switch -- $door {
        rawbar {
            set o [file join [file dirname $::ms_raw] other.raw]
            ms_tran $o 10e-9 1.0
            set r [pcall wviewer::rawbar_load $key $o]
        }
        rawbar_same { set r [pcall wviewer::rawbar_load $key $::ms_raw] }
        display_raw { set r [pcall wviewer::display_raw $key $::ms_raw tran v(b)] }
        state {
            pcall ase::ui::viewer_snapshot $key
            set r [pcall ase::ui::viewer_restore $key]
        }
        close_restore {
            pcall ase::ui::viewer_snapshot $key
            pcall wviewer::close $key
            update
            set r [pcall ase::ui::viewer_restore $key]
            ms_ready $key
        }
    }
    update
    return $r
}
## four strips, the FIRST one made by the viewer and never given a waveform
proc dk_base_fresh {sub} {
    set key [ms_session $sub tbdk]
    ms_both $::ms_raw 1.0
    pcall wviewer::open $key
    ms_ready $key
    pcall wviewer::attach_raw $key $::ms_raw tran
    foreach i {1 2 3} { pcall wviewer::add_graph $key }
    pcall wviewer::add_trace $key 1 v(b)
    pcall wviewer::add_trace $key 1 v(a)
    pcall wviewer::add_trace $key 2 v(b)
    pcall wviewer::add_trace $key 3 v(a)
    update
    pcall wviewer::clear_history $key
    return $key
}
set ::dk_doors {
    rawbar        {the results bar, another file (wviewer::rawbar_load)}
    rawbar_same   {the results bar, the same file}
    display_raw   {wviewer::display_raw}
    state         {a saved state loaded (ase::ui::viewer_snapshot, ase::ui::viewer_restore)}
    close_restore {the window closed and its state restored}
}
group NA2221-X {
    foreach {door dname} $::dk_doors {
        foreach {var sx e vname} {
            A0 0 2 {Shared X off, the third strip emptied}
            A1 1 2 {Shared X ON, the third strip emptied}
            L  1 3 {Shared X ON, the LAST strip emptied, and after the door the longer run read with Ctrl-R}
        } {
            set key [dk_base x_${door}_[string tolower $var]]
            ms_shared $key $sx
            pcall wviewer::delete_items {} [list [list $e 0]] {} $key
            update
            set was [ms_x $key $e]
            set r [dk_door $door $key]
            set now [ms_x $key $e]
            if {$var eq {L}} { dk_longer $key }
            ms_b3box $key $e
            check "NA2221-X1 A DOOR THAT CARRIES NOTHING, $dname; $vname: the emptied strip shows after the door the X it showed before it (handed back: 0 to 1e-05), and a right-button box drawn in it THEN puts every strip on the place of the box inside the data's range (handed back: a thousand times off): {the door answered; the X as it was; that X; every X drawn lies in 0 to 10 ns; the four strips on one X; it is a zoom}" \
                [list [string match ERR:* $r] [expr {$now eq $was}] $was [dk_in_data $key] [llength [lsort -unique [ms_xs $key]]] [expr {[ms_x $key 0] ne {0 1e-08}}]] \
                [list 0 1 {0 1e-08} 1 1 1]
            ms_done $key
        }
        set key [dk_base x_${door}_c]
        ms_shared $key 1
        pcall wviewer::delete_items {} {{0 0}} {} $key
        update
        set r [dk_door $door $key]
        set m [pcall wviewer::move_strip 2 3 $key]
        update
        check "NA2221-X2 $dname; SHARED X ON, THE FIRST STRIP EMPTIED, the door, then a strip moved: every strip is on the data's range (handed back: every strip on 0 to 1e-05 at once): {the door answered; every X drawn lies in 0 to 10 ns}" \
            [list [string match ERR:* $r] [dk_in_data $key]] {0 1}
        ms_done $key
        # the control of every row above: a strip that never held a waveform
        set key [dk_base_fresh x_${door}_f]
        ms_shared $key 1
        ms_b3box $key 1
        set r [dk_door $door $key]
        # (wviewer::display_raw plots its node into the first strip, so there
        # that strip holds a waveform after the door and shows the run)
        check "NA2221-X3 $dname; THE CONTROL: Shared X on, the FIRST strip one that never held a waveform, the others zoomed by a box: after the door that strip is on the window of an empty strip and NOTHING is stored in it, as before this issue, and it hands that window to no strip: {the door answered; what its model stores; its X; the X of the three others}" \
            [list [string match ERR:* $r] [lindex [dk_stored $key] 0] [ms_x $key 0] [lsort -unique [lrange [ms_xs $key] 1 end]]] \
            [list 0 {{{} {}} {{} {}}} [expr {$door eq {display_raw} ? {0 1e-08} : {0 1e-05}}] {{0 1e-08}}]
        ms_done $key
    }
    foreach sx {0 1} {
        set key [dk_base x_save$sx]
        ms_shared $key $sx
        pcall wviewer::delete_items {} {{2 0}} {} $key
        update
        set g0 [ms_gs $key]
        set x0 [ms_xs $key]
        pcall ase::ui::viewer_snapshot $key
        update
        check "NA2221-X4 SAVING A STATE CHANGES NOTHING IN THE LIVE WINDOW (Shared X [expr {$sx ? {ON} : {off}}]): after the snapshot the model's strips are what they were to the letter (the emptied strip's X is written into the snapshot alone), and so is what they show: {the model; the picture; the X stored in the emptied strip; in the first strip}" \
            [list [expr {[ms_gs $key] eq $g0}] [expr {[ms_xs $key] eq $x0}] [lindex [dk_stored $key] 2 0] [lindex [dk_stored $key] 0 0]] [list 1 1 {{} {}} {{} {}}]
        ms_done $key
    }
    foreach door {rawbar_same state} {
        set key [dk_base x_typed_$door]
        set t [ms_axes $key 2 {x1 1e-9 x2 4e-9}]
        pcall wviewer::delete_items {} {{2 0}} {} $key
        update
        set was [ms_x $key 2]
        set r [dk_door $door $key]
        check "NA2221-X5 A STRIP WITH A TYPED X, emptied, then the door ($door): it shows the typed X before and after, as before this issue: {the form; the door answered; before; after}" \
            [list $t [string match ERR:* $r] $was [ms_x $key 2]] [list ok 0 {1e-09 4e-09} {1e-09 4e-09}]
        ms_done $key
    }
    # ---- the last pass (the second closing read: M2, M3, L2) --------------
    # M2: ONE typed Y end. The helper asked for both Y ends in the model and
    # passed this strip by: it came up on the window of an empty strip.
    foreach door {rawbar_same state} {
        set key [dk_base x_ty1_$door]
        set t [ms_axes $key 2 {y1 -1}]
        pcall wviewer::delete_items {} {{2 0}} {} $key
        update
        set was [ms_x $key 2]
        set r [dk_door $door $key]
        set now [ms_x $key 2]
        ms_b3box $key 2
        check "NA2221-X6 A STRIP WITH ONE TYPED Y END (Y min typed, Y max left blank), emptied, then the door ($door): it shows after the door the X it showed before it, and a right-button box drawn in it lands in the data (before the last pass: 0 to 1e-05, and the box a thousand times off): {the form; the door answered; before; after; every X drawn lies in 0 to 10 ns}" \
            [list $t [string match ERR:* $r] $was $now [dk_in_data $key]] [list ok 0 {0 1e-08} {0 1e-08} 1]
        ms_done $key
    }
    # M3: a tab that is NOT in view when the state is saved is written from
    # its stash, where the emptied strip's X lives in the view the tab was
    # left with.
    foreach sx {0 1} {
        set key [dk_base x_tab$sx]
        ms_shared $key $sx
        pcall wviewer::delete_items {} {{2 0}} {} $key
        update
        set was [ms_x $key 2]
        set nt [pcall wviewer::new_tab $key]
        update
        set r [dk_door state $key]
        set ids [lmap tr [wviewer::tab_records $key] {wviewer::dget $tr id ?}]
        set st [pcall wviewer::select_tab [lindex $ids 0] $key]
        update
        set now [ms_x $key 2]
        ms_b3box $key 2
        check "NA2221-X7 A TAB NOT IN VIEW AT SAVE STATE (Shared X [expr {$sx ? {ON} : {off}}]): a waveform deleted in the first tab, a second tab opened and in view, the state saved and restored, back to the first tab: the emptied strip shows the X it showed, and a right-button box drawn in it lands in the data (before the last pass: 0 to 1e-05, the box a thousand times off): {the restore answered; two tabs; before; after; every X drawn lies in 0 to 10 ns}" \
            [list [string match ERR:* $r] [llength $ids] $was $now [dk_in_data $key]] [list 0 2 {0 1e-08} {0 1e-08} 1]
        ms_done $key
    }
    # L2: a file the results bar refuses writes nothing into the model.
    set key [dk_base x_refused]
    ms_shared $key 1
    pcall wviewer::delete_items {} {{2 0}} {} $key
    update
    set g0 [ms_gs $key]
    set x0 [ms_xs $key]
    set bad [file join [file dirname $::ms_raw] garbage.raw]
    set bf [open $bad w] ; puts $bf "this is no results file" ; close $bf
    set r [pcall wviewer::rawbar_load $key $bad]
    update
    check "NA2221-X8 A FILE THE RESULTS BAR REFUSES WRITES NOTHING (Shared X on, a strip emptied): the door answers 0, the model's strips are what they were to the letter and so is what they show (before the last pass the first strip and the emptied strip held 0 to 1e-08 from then on): {the door's answer; the model; the picture; the X stored in the first strip; in the emptied strip}" \
        [list $r [expr {[ms_gs $key] eq $g0}] [expr {[ms_xs $key] eq $x0}] [lindex [dk_stored $key] 0 0] [lindex [dk_stored $key] 2 0]] [list 0 1 1 {{} {}} {{} {}}]
    catch {file delete -force $bad}
    ms_done $key
    check "NA2221-X no background error" $::ms_bg {}
}

set logf [pcall xschem get actionlog_filename]
if {$logf eq {} || [string match ERR:* $logf]} {
    puts "skip: NA2221-L rows -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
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
        set lf [file join $::scratch replay_2221.log]
        set f [open $lf w] ; puts $f [join $lines \n] ; close $f
        set r [pcall replay_action_log $lf]
        update
        file delete -force $lf
        return $r
    }
    group NA2221-L {
        set key [dk_base la]
        set n0 [logsize]
        pcall wviewer::delete_items {3} {{1 0}} {} $key
        update
        set lines [loggained $n0]
        set sess [list [ms_trs $key] [dk_stored $key] [dk_hist $key]]
        ms_done $key
        check "NA2221-L1 the delete writes the ONE line it wrote before this issue (the strips, the waveforms and the markers by number)" \
            $lines [list [list wviewer::delete_items {3} {{1 0}} {} $key]]
        set key [dk_base la]
        set r [replay_lines $lines]
        check "NA2221-L2 A REPLAY of that line on a viewer built the same way ends on the session's strips, automatic, with its one undo step" \
            [list [string match ERR:* $r] [expr {[list [ms_trs $key] [dk_stored $key] [dk_hist $key]] eq $sess}]] {0 1}
        ms_done $key
    }
}
ms_end
