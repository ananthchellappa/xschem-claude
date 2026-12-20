# Issue 2306: IN THE WAVEFORMS WINDOW, Ctrl-w ASKS ONCE BEFORE IT CLOSES A TAB THAT HOLDS
# WORK A PLOT AT A RUN'S END DOES NOT MAKE AGAIN.
#
# What a designer saw: two tabs in the Waveforms window, the second with waveforms added by
# hand. Ctrl-w, typed in that window or on the sheet with the pointer over the plot, closed
# the tab in front with no question; its strips, waveforms, markers and undo list were gone
# and `u` brought nothing back. Now the key asks one question, and only when the tab holds
# a waveform that is not ASE-L's own, an expression that is not ASE-L's own, or a marker.
#
#   D2306-A   both arms: the rule (wviewer::tab_work), the box's words, the doors with no
#             window, where the question is asked in the source; without a display: the
#             door where no window can ask
#   D2306-K   a display: a tab that holds nothing, or only what the run's end plotted,
#             closes as before; a waveform added by hand asks, with the keyboard on the
#             sheet and in the Waveforms window; Return, Escape and the corner answer
#             Cancel and change nothing; one key further; `Close tab` closes that tab and
#             `u` brings nothing back
#   D2306-R   the same with REAL keys (real_keys.py): the keyboard on the sheet and in the
#             Waveforms window, where each key lands, which window is active after the box
#   D2306-N   the neighbours: an expression, a marker; a zoom, an empty strip and the undo
#             list alone do not ask; one tab; the box while it waits (a second press, the
#             tab changed, the tab gone); a line of the session log asks nothing; File >
#             Close Tab asks as the key does; the box's place, its buttons in view, dragged
#             short and narrow
#   D2306-W   the WINDOW: Ctrl-q, File > Close Window and the window's own corner ask one
#             question when any tab holds such work, and close as before when none does;
#             Return, Escape, Cancel and the box's corner change nothing; `Close window`
#             closes as the door closed before; one question box a window; the command
#             wviewer::close asks nothing
#   D2306-L   with the session log (--logdir): a question and its Cancel write no line, a
#             close the lines it always wrote
#
# REGISTERED IN `hcases` AND `dcases`.
# Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_wave_close_tab_asks_2306
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set ::T_SCRATCH wavecloseasks2306
source [file join $here run_doors_fixture_2122.tcl]

proc d_slurp {f} { set fd [::open $f r] ; set t [read $fd] ; ::close $fd ; return $t }
## a waveform of a strip's model (`own` 1: ASE-L's plot made it) and a strip
proc d_tr {ex {own 0}} {
  set t [dict create expr $ex name $ex vec $ex color 4]
  if {$own} { dict set t byase 1 }
  return $t
}
proc d_g {trs args} {
  return [dict merge [dict create traces $trs logx 0 logy 0 x1 {} x2 {} y1 {} y2 {}] $args]
}
set MK1 {1 0 0 5 1e-3 0.5 0 0.1 0.1}
set MK2 {2 0 0 7 2e-3 0.6 0 0.1 0.1}

if {[catch {

## ── D2306-A: both arms ────────────────────────────────────────────────────────────
set got {}
foreach gs [list \
    {} \
    [list [d_g {}]] \
    [list [d_g [list [d_tr lp 1]] auto 1 own 1]] \
    [list [d_g [list [d_tr lp] [d_tr lq]] auto 1]] \
    [list [d_g [list [d_tr {lp 2 *} 1]] auto 1 own 1]] \
    [list [d_g [list [d_tr lp 1]] auto 1 own 1 x1 1e-3 x2 2e-3 y1 0 y2 1] [d_g {}]]] {
  lappend got [t_ans wviewer::tab_work $gs]
}
check "D2306-A1 WHAT DOES NOT ASK (wviewer::tab_work answers no waveform, no expression, no\
 marker): no strip; an empty strip; a strip of ASE-L's own waveform; a strip from before\
 ASE-L marked its waveforms (every waveform of it counts as ASE-L's); an expression ASE-L's\
 plot made; ASE-L's waveform zoomed, with an empty strip beside it" \
  $got {{0 0 0} {0 0 0} {0 0 0} {0 0 0} {0 0 0} {0 0 0}}
set got {}
foreach gs [list \
    [list [d_g [list [d_tr lp]]]] \
    [list [d_g [list [d_tr lp 1] [d_tr lq]] auto 1 own 1]] \
    [list [d_g [list [d_tr {lp lq -}]]]] \
    [list [d_g [list [d_tr lp 1]] auto 1 own 1 markers $MK1]] \
    [list [d_g [list [d_tr lp 1]] auto 1 own 1 markers "$MK1\n$MK2"] [d_g [list [d_tr lp] [d_tr lq] [d_tr {lp 2 *}]]]]] {
  lappend got [t_ans wviewer::tab_work $gs]
}
check "D2306-A2 WHAT ASKS, counted as {waveforms expressions markers}: a waveform on a plain\
 strip; a waveform added to a strip of ASE-L's plot (ASE-L's own is not counted); an\
 expression; a marker on ASE-L's own waveform; two markers, two waveforms and an expression\
 together" $got {{1 0 0} {1 0 0} {0 1 0} {0 0 1} {2 1 2}}
check "D2306-A3 the box's words name the tab and what it holds, in the singular and in the\
 plural, and say what a close costs" \
  [list [t_ans wviewer::close_tab_words {Tab 2} {1 0 0}] [t_ans wviewer::close_tab_words {Tab 7} {2 1 3}]] \
  [list "Close tab 'Tab 2'?\n\nIt holds 1 waveform that a plot at a run's end does not make again. A closed tab cannot be brought back (u does not undo a close); only what a saved state holds comes back with Session > Load State." \
        "Close tab 'Tab 7'?\n\nIt holds 2 waveforms, 1 expression and 3 markers that a plot at a run's end does not make again. A closed tab cannot be brought back (u does not undo a close); only what a saved state holds comes back with Session > Load State."]
check "D2306-A4 WITH NO WAVEFORMS WINDOW (and with no display) the key's door, the question and\
 the answer raise nothing and close nothing: {the door; the question: nothing to ask; the\
 answer}" \
  [list [t_ans wviewer::close_tab_at .no.such.canvas] [t_ans wviewer::close_tab_ask no/such/view] \
        [t_ans wviewer::close_tab_answer no/such/view 1 {} {{Tab 1} {1 0 0}} close]] {{} 0 0}
set at [info body wviewer::close_tab_at]
set wd {} ; catch {set wd [info body wviewer::close_window_door]}
set mb [info body wviewer::build_menubar]
check "D2306-A5 WHERE THE TWO QUESTIONS ARE ASKED IN THE SOURCE. The tab's: wviewer::close_tab_at\
 asks before it closes, and File > Close Tab runs that door (wviewer::close_tab_menu);\
 wviewer::close_tab itself (a line of the session log, a script) asks nothing. The\
 window's: Ctrl-q's binding and File > Close Window run ONE door, wviewer::close_window_door,\
 which asks before it closes; wviewer::close itself asks nothing: {the tab's door asks; its\
 question stands before its close; close_tab asks nothing; the File entry runs the tab's\
 door; Ctrl-q's binding runs the window's door; the File entry runs it; the door asks\
 before it closes; wviewer::close asks nothing}" \
  [list [regexp -all {wviewer::close_tab_ask \$tok} $at] \
        [expr {[string first {wviewer::close_tab_ask $tok} $at] >= 0 &&
               [string first {wviewer::close_tab_ask $tok} $at] < [string first {wviewer::close_tab {} $tok} $at]}] \
        [regexp -all {close_tab_ask} [info body wviewer::close_tab]] \
        [expr {[string first {[list wviewer::close_tab_menu $token]} $mb] >= 0 &&
               [regexp -all {wviewer::close_tab_at} [t_ans info body wviewer::close_tab_menu]] == 1}] \
        [regexp -all {wviewer::close_window_door \$tok key} [info body wviewer::close_window_at]] \
        [expr {[string first {[list wviewer::close_window_door $token menu]} $mb] >= 0}] \
        [expr {[string first {wviewer::close_window_ask $token $via} $wd] >= 0 &&
               [string first {wviewer::close_window_ask $token $via} $wd] < [string first {wviewer::close_window_go $token $via} $wd]}] \
        [regexp -all {close_window_ask|ask_box} [info body wviewer::close]]] {1 1 0 1 1 1 1 0}
set WSAY {that a plot at a run's end does not make again. The tabs go with the window and cannot be brought back; only what a saved state holds comes back with Session > Load State.}
check "D2306-A7 THE WINDOW'S WORDS name how many tabs hold what (wviewer::close_window_words; one\
 {waveforms expressions markers} a tab): one tab; one of three; two of three, the counts\
 added up; and a window with nothing of the three in any tab has nothing to ask\
 (wviewer::close_window_ask with no window: 0)" \
  [list [t_ans wviewer::close_window_words {{1 0 0}}] [t_ans wviewer::close_window_words {{0 0 0} {0 1 0} {0 0 0}}] \
        [t_ans wviewer::close_window_words {{2 0 1} {0 0 0} {1 1 2}}] [t_ans wviewer::close_window_ask no/such/view key]] \
  [list "Close the Waveforms window?\n\nIts one tab holds 1 waveform $WSAY" \
        "Close the Waveforms window?\n\n1 of its 3 tabs holds 1 expression $WSAY" \
        "Close the Waveforms window?\n\n2 of its 3 tabs hold 3 waveforms, 1 expression and 3 markers $WSAY" 0]
check "D2306-A8 WITH NO WAVEFORMS WINDOW (and with no display) the window's doors raise nothing\
 and close nothing: {Ctrl-q's binding; the one door; the answer; the close itself}" \
  [list [t_ans wviewer::close_window_at .no.such.canvas] [t_ans wviewer::close_window_door no/such/view menu] \
        [t_ans wviewer::close_window_answer no/such/view key {} x close] [t_ans wviewer::close no/such/view]] {{} {} 0 0}

if {!$HAVEX} {
  ## WHERE NO WINDOW CAN ASK. No Waveforms window is made without a display, so the state is
  ## written into the viewer's own tables for this row and taken out again: a window's
  ## entry, two tabs, the second in front with a waveform that is not ASE-L's own.
  set ft glib/bench/d2306
  set ::D_ECHO {}
  rename ::wviewer::echo ::wviewer::d_echo_real
  proc ::wviewer::echo {msg {tag {}}} { lappend ::D_ECHO [list $msg $tag] ; return 1 }
  set had [info exists ::wviewer::tabstash($ft)]
  dict set ::wviewer::windows $ft [dict create top .d2306 win_path .d2306.drw]
  dict set ::wviewer::layouts $ft [dict create sharedx 0 graphs [list [d_g [list [d_tr lp]]]]]
  set ::wviewer::tabstash($ft) [list [dict create id 1 name {Tab 1} layout [dict create sharedx 0 graphs [list [d_g {}]]]] \
                                    [dict create id 2 name {Tab 2} layout [dict create sharedx 0 graphs [list [d_g {}]]]]]
  set ::wviewer::curtab($ft) 1
  set r [t_ans wviewer::close_tab_at .d2306.drw]
  set n [llength $::wviewer::tabstash($ft)]
  set said $::D_ECHO
  set ::D_ECHO {}
  set rw [t_ans wviewer::close_window_at .d2306.drw]
  set nw [llength $::wviewer::tabstash($ft)]
  set therew [dict exists $::wviewer::windows $ft]
  set saidw $::D_ECHO
  dict unset ::wviewer::windows $ft
  dict unset ::wviewer::layouts $ft
  unset -nocomplain ::wviewer::tabstash($ft) ::wviewer::curtab($ft)
  rename ::wviewer::echo {}
  rename ::wviewer::d_echo_real ::wviewer::echo
  check "D2306-A6 WHERE NO WINDOW CAN ASK (no display): the key's door closes nothing and says one\
 sentence, as an error, that names the tab, what it holds and the command that closes it\
 unasked: {the tables were free; the door's answer; tabs after; sentences; the sentence}" \
    [list $had $r $n [llength $said] [lindex $said 0]] \
    [list 0 {} 2 1 [list "wviewer: tab 'Tab 2' was not closed: no window can ask here. It holds 1 waveform that a plot at a run's end does not make again. A closed tab cannot be brought back (u does not undo a close); only what a saved state holds comes back with Session > Load State. wviewer::close_tab closes it with no question." error]]
  check "D2306-A9 WHERE NO WINDOW CAN ASK (no display): Ctrl-q's door closes nothing and says one\
 sentence, as an error, that says what the tabs hold and names the command that closes\
 unasked: {the door's answer; tabs after; the window's entry is there; sentences; the\
 sentence}" [list $rw $nw $therew [llength $saidw] [lindex $saidw 0]] \
    [list {} 2 1 1 [list "wviewer: the Waveforms window was not closed: no window can ask here. 1 of its 2 tabs holds 1 waveform $WSAY wviewer::close closes it with no question." error]]
  puts "skip: D2306-K, D2306-R, D2306-N, D2306-W and D2306-L need a display (the Waveforms window, the box and real keys)"
} else {

t_windows
set tok $gkey
set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
proc d_loglines {} {
  if {$::LOG eq {} || ![file isfile $::LOG]} { return {} }
  set o {}
  foreach ln [split [string trimright [d_slurp $::LOG] \n] \n] { if {![string match {#*} $ln]} { lappend o $ln } }
  return $o
}
## the keyboard on the session window, as a click on it leaves it (bounded)
proc d_on_session {} {
  global gtop
  raise $gtop ; update
  for {set i 0} {$i < 200} {incr i} {
    catch {focus -force $gtop} ; update
    if {[focus -displayof .] eq $gtop} { return 1 }
    after 50
  }
  return 0
}
## a real click on a button: the pointer on it, Enter, press, release
proc d_click {b} {
  if {![winfo exists $b]} { return NOBUTTON }
  set x [expr {[winfo width $b] / 2}] ; set y [expr {[winfo height $b] / 2}]
  event generate $b <Motion> -warp 1 -x $x -y $y ; update
  incr ::t_time 2000
  event generate $b <Enter> ; update
  event generate $b <ButtonPress-1> -x $x -y $y -time $::t_time ; update
  incr ::t_time 80
  if {[winfo exists $b]} { event generate $b <ButtonRelease-1> -x $x -y $y -state 256 -time $::t_time ; update }
  return ok
}
## the pointer taken onto the plot of the Waveforms window at a share of its width and
## height, no click; {the pointer is over the plot; the viewer's context is the current one}
proc d_onto_plot {{fx 0.5} {fy 0.33} {raise 1}} {
  set vcv [t_viewer_cv]
  if {$vcv eq {} || ![winfo exists $vcv]} { return NOVIEWER }
  if {$raise} { raise [t_viewer] ; update }
  event generate $vcv <Motion> -warp 1 -x [expr {int([winfo width $vcv] * $fx)}] -y [expr {int([winfo height $vcv] * $fy)}]
  update
  t_until [list expr "\[xschem get current_win_path\] eq {$vcv} && \[winfo containing {*}\[winfo pointerxy .\]\] eq {$vcv}"] 8000
  return [list [expr {[winfo containing {*}[winfo pointerxy .]] eq $vcv}] [expr {[xschem get current_win_path] eq $vcv}]]
}
## the keyboard given to widget `w` with the pointer left where it is (bounded); the widget
## that holds it afterwards
proc d_kbd_to {w} {
  if {$w eq {} || ![winfo exists $w]} { return {} }
  for {set i 0} {$i < 200} {incr i} {
    catch {focus -force $w} ; update
    if {[focus -displayof .] eq $w} { break }
    after 50
  }
  return [focus -displayof .]
}
## wait, with a bound, until the keyboard is on `w`; 1, or the widget that had it at the bound
proc d_kbd_on {w} {
  if {[t_until [list expr "\[focus -displayof .\] eq {$w}"] 6000]} { return 1 }
  return "the keyboard was on {[focus -displayof .]} at the bound"
}
## a key as a hand types it: the press goes to the widget that holds the keyboard, at the
## pointer's place and with a time; the release goes to the widget that holds the keyboard
## THEN (a press that takes a box down hands its release to the window behind, as the
## server does). Answers the widget the press went to.
proc d_key {k {state 0}} {
  set f [focus -displayof .]
  if {$f eq {}} { return NOKEYBOARD }
  lassign [winfo pointerxy .] X Y
  incr ::t_time 400
  event generate $f <KeyPress> -keysym $k -state $state -x [expr {$X - [winfo rootx $f]}] \
    -y [expr {$Y - [winfo rooty $f]}] -rootx $X -rooty $Y -time $::t_time
  update
  incr ::t_time 60
  set g [focus -displayof .]
  if {$g ne {} && [winfo exists $g]} {
    event generate $g <KeyRelease> -keysym $k -state $state -x [expr {$X - [winfo rootx $g]}] \
      -y [expr {$Y - [winfo rooty $g]}] -rootx $X -rooty $Y -time $::t_time
    update
  }
  t_settle 120
  return $f
}
## with no window manager on the display the rows about what a window manager carries
## out (which window is active, where the keyboard goes when a window leaves, a minimized
## window) say skip:, as the suites beside this one do
proc d_nowm {row what} { puts "skip: $row -- no window manager on this display (AUDIT_WM=none): $what" }
proc d_viewer_up {} { set v [t_viewer] ; return [expr {$v ne {} && [winfo exists $v]}] }
proc d_wbox {} { return [t_viewer].wvclosewin }
proc d_wbox_up {} { set b [d_wbox] ; return [expr {[winfo exists $b] && [winfo ismapped $b]}] }
proc d_wbox_wait {} { return [t_until d_wbox_up 4000] }
proc d_wbox_gone {} { return [t_until {expr {![winfo exists [d_wbox]]}} 4000] }
proc d_wbox_text {} { set t NOBOX ; catch {set t [[d_wbox].msg cget -text]} ; return $t }
## every toplevel of the program that is a question box of a Waveforms window, by its title
proc d_qtops {} {
  set o {} ; set todo [list .]
  while {[llength $todo]} {
    set w [lindex $todo 0] ; set todo [lrange $todo 1 end]
    foreach c [winfo children $w] {
      lappend todo $c
      if {[winfo class $c] eq {Toplevel} && [wm title $c] in {{Close Tab?} {Close Window?}}} { lappend o $c }
    }
  }
  return $o
}
## what each tab of the window holds, by the rule of a tab
proc d_per {} {
  set o {}
  foreach r [wviewer::tab_records $::gkey] { lappend o [t_ans wviewer::tab_work [t_ans wviewer::tab_graphs $::gkey [wviewer::dget $r id {}]]] }
  return $o
}
## whether button `w` of box `b` is whole (as wide and as high as it asks to be) and inside the box
proc d_whole {b w} {
  return [expr {[winfo ismapped $w] && [winfo width $w] >= [winfo reqwidth $w] && [winfo height $w] >= [winfo reqheight $w] &&
                [winfo rootx $w] >= [winfo rootx $b] && [winfo rootx $w] + [winfo width $w] <= [winfo rootx $b] + [winfo width $b] &&
                [winfo rooty $w] >= [winfo rooty $b] && [winfo rooty $w] + [winfo height $w] <= [winfo rooty $b] + [winfo height $b]}]
}
proc d_box {} { return [t_viewer].wvclosetab }
proc d_box_up {} { set b [d_box] ; return [expr {[winfo exists $b] && [winfo ismapped $b]}] }
proc d_box_wait {} { return [t_until d_box_up 4000] }
proc d_box_gone {} { return [t_until {expr {![winfo exists [d_box]]}} 4000] }
proc d_box_text {} { set t NOBOX ; catch {set t [[d_box].msg cget -text]} ; return $t }
proc d_ntabs {} { return [wviewer::tab_count $::gkey] }
proc d_tabname {} { return [wviewer::tab_name [wviewer::tab_id $::gkey] $::gkey] }
proc d_layout {} { return [wviewer::layout_for $::gkey] }
proc d_ntraces {} {
  set n 0
  foreach G [dict get [wviewer::layout_for $::gkey] graphs] { incr n [llength [dict get $G traces]] }
  return $n
}
proc d_nstrips {} { return [llength [dict get [wviewer::layout_for $::gkey] graphs]] }
proc d_nundo {} {
  if {![info exists ::wviewer::undo_hist($::gkey)]} { return 0 }
  return [llength $::wviewer::undo_hist($::gkey)]
}
proc d_work {} { return [t_ans wviewer::tab_work [dict get [wviewer::layout_for $::gkey] graphs]] }
proc d_grid {} { return [wviewer::grid_shown $::gkey] }
## Ctrl-w typed with the keyboard where it is; waits, with a bound, for the box, for a tab
## to go or for `also` to hold; 1 when the box is up
proc d_ctrl_w {{also 0}} {
  ## (with no Waveforms window the key would be the sheet's own Ctrl-w)
  if {![d_viewer_up]} { return 0 }
  set n [d_ntabs]
  d_key w 4
  t_until [list expr "\[d_box_up\] || \[d_ntabs\] != $n || ($also)"] 4000
  t_settle 150
  ## (a box that is up holds the keyboard on Cancel before the row's next key is typed:
  ## waited for with a bound, so the row does not rest on the machine's pace)
  if {[d_box_up]} { t_until {expr {[focus -displayof .] eq "[d_box].btns.cancel"}} 6000 }
  return [d_box_up]
}
## Ctrl-q typed with the keyboard where it is; waits, with a bound, for the window's box or
## for the window to go, and then for Cancel to hold the keyboard; 1 when the box is up
proc d_ctrl_q {} {
  ## (with no Waveforms window, or the pointer off its plot, the key would be the sheet's
  ## own Ctrl-q, which ends xschem)
  if {![d_viewer_up] || [winfo containing {*}[winfo pointerxy .]] ne [t_viewer_cv]} { return 0 }
  d_key q 4
  t_until {expr {[d_wbox_up] || ![d_viewer_up]}} 4000
  t_settle 150
  if {[d_wbox_up]} { t_until {expr {[focus -displayof .] eq "[d_wbox].btns.cancel"}} 6000 }
  return [d_wbox_up]
}
## the keyboard on the sheet, then the pointer taken onto the plot with nothing clicked:
## {the pointer is over the plot; the viewer's context is the current one; the keyboard is
## on the sheet}
proc d_sheet_kbd_plot_ptr {{fx 0.5} {fy 0.33}} {
  t_sheet_front
  d_onto_plot $fx $fy
  if {[focus -displayof .] ne $::cv} { d_kbd_to $::cv ; t_settle 100 }
  set vcv [t_viewer_cv]
  return [list [expr {[winfo containing {*}[winfo pointerxy .]] eq $vcv}] \
            [expr {[xschem get current_win_path] eq $vcv}] [expr {[focus -displayof .] eq $::cv}]]
}
## the box is answered Cancel by its own command when a row leaves one up
proc d_tidy {} {
  foreach b [list [d_box] [d_wbox]] {
    if {[winfo exists $b]} { catch {uplevel #0 [wm protocol $b WM_DELETE_WINDOW]} ; update }
    catch {destroy $b} ; update
  }
}
## a run started with the strip's N&> and waited for: the Waveforms window is up after it
proc d_rerun {} {
  global gtop
  d_on_session
  set b $gtop.strip.netrun
  event generate $b <Motion> -warp 1 -x [expr {[winfo width $b] / 2}] -y [expr {[winfo height $b] / 2}] ; update
  d_click $b
  t_until {t_running} 5000
  set ended [t_until {expr {![t_running]}} 90000]
  t_until {expr {[t_viewer] ne {} && [winfo exists [t_viewer]] && [winfo ismapped [t_viewer]]}} 20000
  t_watch_over
  return $ended
}
## the Waveforms window up (a run brings it back when a row's door closed it) with `n` tabs;
## `hand` 1: every tab holds at least one waveform added by hand. What each tab holds.
proc d_window {n {hand 1}} {
  global tok vtop vcv box
  d_tidy
  if {![d_viewer_up]} { d_rerun }
  set vtop [t_viewer] ; set vcv [t_viewer_cv] ; set box [d_box]
  while {[d_ntabs] < $n} { wviewer::new_tab $tok ; update }
  if {$hand} {
    foreach r [wviewer::tab_records $tok] {
      set id [wviewer::dget $r id {}]
      if {[t_ans wviewer::tab_work [t_ans wviewer::tab_graphs $tok $id]] eq {0 0 0}} {
        wviewer::select_tab $id $tok ; update
        wviewer::add_trace $tok 0 lp ; update
      }
    }
  }
  return [d_per]
}

## ── the run that brings the Waveforms window up, with ASE-L's own plot ─────────────
d_on_session
set b $gtop.strip.netrun
event generate $b <Motion> -warp 1 -x [expr {[winfo width $b] / 2}] -y [expr {[winfo height $b] / 2}] ; update
d_click $b
t_until {t_running} 5000
set ended [t_until {expr {![t_running]}} 90000]
t_until {expr {[t_viewer] ne {} && [winfo exists [t_viewer]] && [winfo ismapped [t_viewer]]}} 20000
t_watch_over
set vtop [t_viewer]
set vcv [t_viewer_cv]
puts "say: the Waveforms window is [winfo width $vtop]x[winfo height $vtop] at +[winfo rootx $vtop]+[winfo rooty $vtop]"
check "D2306-K1 THE STATE THE ROWS STAND ON: a run started with the strip's N&> ended and its\
 plot is in the Waveforms window: one tab, at least one waveform, and nothing of the three\
 things (the waveform is ASE-L's own): {the run ended; tabs; a waveform is there; the\
 three counts}" [list $ended [d_ntabs] [expr {[d_ntraces] >= 1}] [d_work]] {1 1 1 {0 0 0}}

## ── a tab that holds nothing closes as before ─────────────────────────────────────
wviewer::new_tab $tok ; update
set n0 [d_ntabs]
d_onto_plot
set kb [d_kbd_to $vcv]
set up [d_ctrl_w]
check "D2306-K2 AS BEFORE: a new tab with nothing in it, the keyboard in the Waveforms window,\
 Ctrl-w: the tab closes and no box comes up: {tabs before; the keyboard on the plot; a box\
 came; tabs after}" [list $n0 [expr {$kb eq $vcv}] $up [d_ntabs]] {2 1 0 1}
d_tidy

## ── a waveform added by hand: the key asks; the keyboard on the SHEET ─────────────
## (an empty tab stands between the first tab and the one the rows close: it is the tab
## that comes to the front then, and u typed there has no step to take back)
wviewer::new_tab $tok ; update
set idx [wviewer::tab_id $tok]
wviewer::new_tab $tok ; update
set idw [wviewer::tab_id $tok]
set namew [d_tabname]
set r [wviewer::add_trace $tok 0 lp] ; update
set work0 [d_work]
set lay0 [d_layout]
set und0 [d_nundo]
set said0 [t_count {wviewer: closed tab}]
set log0 [llength [d_loglines]]
set at [d_sheet_kbd_plot_ptr]
set up [d_ctrl_w]
set box [d_box]
check "D2306-K3 THE ISSUE: a second tab with one waveform added by hand; the keyboard on the\
 sheet, the pointer over the plot, nothing clicked; Ctrl-w: ONE BOX COMES UP AND THE TAB IS\
 STILL THERE (before: the tab was closed with no question): {the waveform went in; what\
 the tab holds; the pointer over the plot, the viewer's context current and the keyboard\
 on the sheet; the box came; tabs}" \
  [list $r $work0 $at $up [d_ntabs]] {{} {1 0 0} {1 1 1} 1 3}
check "D2306-K4 the box says which tab and what it holds, and its title asks: {the title; the\
 sentence}" [list [expr {$up ? [wm title $box] : {NOBOX}}] [d_box_text]] \
  [list {Close Tab?} "Close tab '$namew'?\n\nIt holds 1 waveform that a plot at a run's end does not make again. A closed tab cannot be brought back (u does not undo a close); only what a saved state holds comes back with Session > Load State."]
check "D2306-K5 CANCEL HOLDS THE KEYBOARD WHEN THE BOX COMES UP (waited for with a bound), so a\
 Return typed by habit closes nothing" [expr {$up ? [d_kbd_on $box.btns.cancel] : {NOBOX}}] 1
## where the box stands, read while it is up
if {$up} {
  set sw [winfo screenwidth .] ; set sh [winfo screenheight .]
  set bx [winfo rootx $box] ; set by [winfo rooty $box] ; set bw [winfo width $box] ; set bh [winfo height $box]
  puts "say: the screen is ${sw}x${sh}; the box is ${bw}x${bh} at +$bx+$by"
  set inview {}
  foreach k {close cancel} {
    set w $box.btns.$k
    set cx [expr {[winfo rootx $w] + [winfo width $w] / 2}] ; set cy [expr {[winfo rooty $w] + [winfo height $w] / 2}]
    lappend inview [expr {[winfo containing $cx $cy] eq $w}]
  }
  set over {}
  catch {set over [wm transient $box]}
  set geo [list [expr {$bx >= 0 && $by >= 0 && $bx + $bw <= $sw && $by + $bh <= $sh}] \
            [expr {$bx >= [winfo rootx $vtop] - 2 && $bx + $bw <= [winfo rootx $vtop] + [winfo width $vtop] + 2 &&
                   $by >= [winfo rooty $vtop] - 2 && $by + $bh <= [winfo rooty $vtop] + [winfo height $vtop] + 2}] \
            $inview [expr {$over eq $vtop}] [t_above $box $vtop]]
} else {
  set geo NOBOX
}
check "D2306-N1 WHERE THE BOX STANDS: whole on the screen; over the Waveforms window it asks\
 about; `Close tab` and `Cancel` are what is on the screen at their own centres; the box is\
 tied to the Waveforms window and above it: {on the screen; over its window; the two\
 buttons in view; tied; above}" $geo {1 1 {1 1} 1 1}
## Return, typed to the widget that holds the keyboard
set w1 [d_key Return 0]
set gone [d_box_gone]
check "D2306-K6 RETURN ANSWERS CANCEL: the box is gone, the tab and everything in it are as they\
 were, the undo list is as long as it was, the Command window was told of no close, and\
 the keyboard is back on the sheet: {the key went to Cancel; the box went; tabs; the tab's\
 strips and waveforms unchanged; undo steps unchanged; lines `closed tab` since; the\
 keyboard}" \
  [list [expr {$w1 eq "$box.btns.cancel"}] $gone [d_ntabs] [expr {[d_layout] eq $lay0}] [expr {[d_nundo] == $und0}] \
        [expr {[t_count {wviewer: closed tab}] - $said0}] [expr {$HAVEWM ? [d_kbd_on $cv] : {no window manager}}]] \
  [list 1 1 3 1 1 0 [expr {$HAVEWM ? 1 : {no window manager}}]]
if {!$HAVEWM} { d_nowm D2306-K6 "where the keyboard goes when the box leaves the screen is not read (the row's other parts are)" }
if {$LOG ne {}} {
  check "D2306-L1 (the session log) the key and its Cancel wrote no line" [expr {[llength [d_loglines]] - $log0}] 0
} else {
  puts "skip: D2306-L1 reads the session log (run with --logdir)"
}
## one key further on: the door still answers, and u takes back the step it always took
set at [d_sheet_kbd_plot_ptr 0.5 0.8]
set g0 [d_grid]
d_key g 4
set g1 [d_grid]
d_key g 4
wviewer::add_graph $tok ; update
set at2 [d_sheet_kbd_plot_ptr 0.5 0.8]
set n0 [d_nstrips]
d_key u 0
set n1 [d_nstrips]
d_key U 1
set n2 [d_nstrips]
d_key u 0
set n3 [d_nstrips]
check "D2306-K7 ONE KEY FURTHER ON, the keyboard on the sheet and the pointer over the plot:\
 Ctrl-G switches the viewer's grid as before the box; a strip added by the menu's command\
 is taken back by u, brought back by Shift-U and taken back by u again; the waveform added\
 by hand stays; no box for any of it: {the pointer, the context and the keyboard, twice;\
 the grid changed; strips with the new one, after u, after Shift-U, after u; waveforms; a\
 box is up}" [list $at $at2 [expr {$g1 != $g0}] [list $n0 $n1 $n2 $n3] [d_ntraces] [d_box_up]] \
  {{1 1 1} {1 1 1} 1 {2 1 2 1} 1 0}
set lay0 [d_layout]

## ── the keyboard in the Waveforms window; Escape and the corner ───────────────────
d_onto_plot
set kb0 [d_kbd_to $vcv]
set up [d_ctrl_w]
set onc [expr {$up ? [d_kbd_on $box.btns.cancel] : {NOBOX}}]
d_key Escape 0
set gone [d_box_gone]
check "D2306-K8 THE KEYBOARD IN THE WAVEFORMS WINDOW, Ctrl-w: the same box; ESCAPE answers\
 Cancel: the tab stays and the keyboard is back on the plot: {the keyboard on the plot;\
 the box came; Cancel held the keyboard; the box went; tabs; the tab unchanged; the\
 keyboard}" [list [expr {$kb0 eq $vcv}] $up $onc $gone [d_ntabs] [expr {[d_layout] eq $lay0}] [d_kbd_on $vcv]] \
  {1 1 1 1 3 1 1}
d_onto_plot
d_kbd_to $vcv
set up [d_ctrl_w]
if {$up} { catch {uplevel #0 [wm protocol $box WM_DELETE_WINDOW]} ; update }
set gone [d_box_gone]
check "D2306-K9 THE BOX CLOSED BY ITS CORNER answers Cancel too: {the box came; it went; tabs;\
 the tab unchanged}" [list $up $gone [d_ntabs] [expr {[d_layout] eq $lay0}]] {1 1 3 1}
d_onto_plot
d_kbd_to $vcv
set up [d_ctrl_w]
set onc [expr {$up ? [d_kbd_on $box.btns.cancel] : {NOBOX}}]
set w1 [d_key space 0]
set gone [d_box_gone]
check "D2306-K9b THE SPACE BAR, typed by habit when the box has come up, presses Cancel (the\
 button that holds the keyboard): {the box came; Cancel held the keyboard; the key went to\
 Cancel; the box went; tabs; the tab unchanged; the keyboard back on the plot}" \
  [list $up $onc [expr {$w1 eq "$box.btns.cancel"}] $gone [d_ntabs] [expr {[d_layout] eq $lay0}] [d_kbd_on $vcv]] \
  {1 1 1 1 3 1 1}

## ── the other roads to the same door ──────────────────────────────────────────────
set at [d_sheet_kbd_plot_ptr]
xschem callback $cv 2 400 300 119 0 0 4
t_until d_box_up 4000
set up [d_box_up]
set txt [d_box_text]
d_tidy
check "D2306-K12 THE ENGINE'S ROAD (a Ctrl-w the editor's own key entry is handed for the sheet's\
 window while the viewer's context is the current one and the pointer is over the plot)\
 comes through the same door: the box, and the tab stays: {the pointer, the context and\
 the keyboard; the box came; it names the tab; tabs}" \
  [list $at $up [string match "Close tab '$namew'?*" $txt] [d_ntabs]] {{1 1 1} 1 1 3}
set on [d_on_session]
set at [d_onto_plot]
set kb0 [focus -displayof .]
set up [d_ctrl_w]
set onc [expr {$up ? [d_kbd_on $box.btns.cancel] : {NOBOX}}]
d_key Escape 0
set gone [d_box_gone]
check "D2306-K13 THE KEYBOARD ON THE ASE-L SESSION WINDOW (where a run started there leaves it),\
 the pointer over the plot, Ctrl-w: the same box; Escape: the tab stays, the session window\
 is still there and has the keyboard again: {the keyboard put there; the pointer and the\
 context; the keyboard there before the key; the box came; Cancel held the keyboard; the\
 box went; tabs; the keyboard; the session window is there}" \
  [list $on $at [expr {$kb0 eq $gtop}] $up $onc $gone [d_ntabs] [expr {$HAVEWM ? [d_kbd_on $gtop] : {no window manager}}] [winfo exists $gtop]] \
  [list 1 {1 1} 1 1 1 1 3 [expr {$HAVEWM ? 1 : {no window manager}}] 1]
if {!$HAVEWM} { d_nowm D2306-K13 "where the keyboard goes when the box leaves the screen is not read (the row's other parts are)" }
d_onto_plot
set kb0 [d_kbd_to $vtop]
set up [d_ctrl_w]
d_key Escape 0
set gone [d_box_gone]
check "D2306-K14 THE KEYBOARD ON THE WAVEFORMS WINDOW ITSELF (where its opening leaves it), the\
 pointer over the plot, Ctrl-w: the same box; Escape gives the keyboard back to the window:\
 {the keyboard there; the box came; it went; tabs; the keyboard}" \
  [list [expr {$kb0 eq $vtop}] $up $gone [d_ntabs] [d_kbd_on $vtop]] {1 1 1 3 1}
## ── REAL keys (real_keys.py, XTEST): they go where a hand's keys go ───────────────
set RK [file join $here real_keys.py]
set REAL [expr {![catch {exec python3 $RK $::env(DISPLAY) probe} rkp] && [string match {real_keys: ok*} $rkp]}]
if {!$REAL} {
  puts "skip: D2306-R needs real keys (python3, the XTEST extension, an Xvfb of this machine): $rkp"
} elseif {!$HAVEWM} {
  d_nowm "D2306-R1, D2306-R2 and D2306-R3" "which window is the active one, and where a real key lands, are the window manager's"
} else {
  ## the title of the window the window manager says is the active one
  proc d_active {} {
    if {[catch {exec xprop -root _NET_ACTIVE_WINDOW} a] || ![regexp {(0x[0-9a-f]+)} $a -> id]} { return ? }
    if {[catch {exec xprop -id $id WM_NAME} t] || ![regexp {= "(.*)"} $t -> nm]} { return ?$id }
    return $nm
  }
  ## every key a widget that carries the tag is handed is noted
  set ::D_LANDED {}
  bind T_D2306 <KeyPress> {lappend ::D_LANDED [list %W %K]}
  proc d_land {args} {
    foreach w $args {
      if {[winfo exists $w] && [lsearch -exact [bindtags $w] T_D2306] < 0} { bindtags $w [linsert [bindtags $w] 0 T_D2306] }
    }
  }
  ## one real key (or chord); the widgets and keysyms it was handed to, waited for with a bound
  proc d_real {k {n 1}} {
    set n0 [llength $::D_LANDED]
    catch {exec python3 $::RK $::env(DISPLAY) key $k}
    t_until [list expr "\[llength \$::D_LANDED\] >= $n0 + $n"] 5000
    update ; t_settle 200
    return [lrange $::D_LANDED $n0 end]
  }
  ## the keyboard on widget `w` as a click gives it: Tk says so and the window manager
  ## says its window is the active one (bounded)
  proc d_kbd_real {w {raise 1}} {
    set t [winfo toplevel $w]
    if {$raise} { catch {raise $t} }
    for {set i 0} {$i < 120} {incr i} {
      catch {focus -force $w} ; update
      if {[focus -displayof .] eq $w && [d_active] eq [wm title $t]} { break }
      after 50
    }
    return [list [expr {[focus -displayof .] eq $w}] [expr {[d_active] eq [wm title $t]}]]
  }
  ## (the plot does not carry the tag yet: the door runs the plot's own bindings for a key
  ## the sheet was handed, and the note would name the plot too)
  d_land $cv $vtop $gtop
  ## (the pointer first: a plot takes the keyboard when the pointer comes into it. The
  ## keyboard is then given to the sheet with the pointer at rest over the plot, which is
  ## how a run's plot that comes up under the pointer leaves the two)
  d_onto_plot
  set k0 [d_kbd_real $cv 0]
  t_settle 200
  set at [list [expr {[winfo containing {*}[winfo pointerxy .]] eq $vcv}] [expr {[xschem get current_win_path] eq $vcv}]]
  set act0 [expr {[d_active] eq [wm title $main]}]
  set l1 [d_real Control_L+w 2]
  set up [d_box_wait]
  d_land $box $box.btns.cancel $box.btns.close
  set onc [expr {$up ? [d_kbd_on $box.btns.cancel] : {NOBOX}}]
  t_until [list expr "\[d_active\] eq {Close Tab?}"] 5000
  set act1 [d_active]
  set l2 [d_real Return]
  set gone [d_box_gone]
  t_until [list expr "\[d_active\] eq {[wm title $main]}"] 5000
  set act2 [expr {[d_active] eq [wm title $main]}]
  set g0 [d_grid]
  set at2 [list [expr {[winfo containing {*}[winfo pointerxy .]] eq $vcv}] [expr {[xschem get current_win_path] eq $vcv}]]
  set l3 [d_real Control_L+g 2]
  set g1 [d_grid]
  d_real Control_L+g 2
  check "D2306-R1 WITH REAL KEYS, the keyboard on the sheet (Tk and the window manager say so), the\
 pointer over the plot: Ctrl-w is handed to the sheet and the box comes up; the window\
 manager's active window is the box and Cancel has the keyboard; a real Return is handed\
 to Cancel: the box goes, the tab stays, the active window is the schematic window again:\
 {the keyboard on the sheet; the pointer and the context; the schematic window active;\
 where Ctrl and w landed; the box came; Cancel held the keyboard; the active window's\
 title; where Return landed; the box went; tabs; the schematic window active}" \
    [list $k0 $at $act0 $l1 $up $onc $act1 $l2 $gone [d_ntabs] $act2] \
    [list {1 1} {1 1} 1 [list [list $cv Control_L] [list $cv w]] 1 1 {Close Tab?} \
          [list [list $box.btns.cancel Return]] 1 3 1]
  check "D2306-R2 ...AND THE NEXT REAL KEY IS THE SHEET'S AGAIN: Ctrl-G with the pointer over the plot\
 (left where it was: the box that stood under it is gone) is handed to the sheet and switches\
 the viewer's grid, as before the box: {the pointer over the plot and the viewer's context\
 current; where Ctrl and g landed; the grid changed}" [list $at2 $l3 [expr {$g1 != $g0}]] \
    [list {1 1} [list [list $cv Control_L] [list $cv g]] 1]
  ## the keyboard in the Waveforms window, a real Ctrl-w, a real Escape
  d_land $vcv
  d_onto_plot
  set k0 [d_kbd_real $vcv]
  set l1 [d_real Control_L+w 2]
  set up [d_box_wait]
  d_land $box $box.btns.cancel $box.btns.close
  set onc [expr {$up ? [d_kbd_on $box.btns.cancel] : {NOBOX}}]
  set l2 [d_real Escape]
  set gone [d_box_gone]
  t_until [list expr "\[d_active\] eq {[wm title $vtop]}"] 5000
  set act2 [expr {[d_active] eq [wm title $vtop]}]
  d_onto_plot 0.5 0.8
  set g0 [d_grid]
  set l3 [d_real Control_L+g 2]
  set g1 [d_grid]
  d_real Control_L+g 2
  check "D2306-R3 WITH REAL KEYS, the keyboard in the Waveforms window: Ctrl-w, the box, a real Escape\
 handed to Cancel: the tab stays, the Waveforms window is the active window again and the\
 next real Ctrl-G is handed to its plot: {the keyboard on the plot; where Ctrl and w\
 landed; the box came; Cancel held the keyboard; where Escape landed; the box went; tabs;\
 the Waveforms window active; where Ctrl and g landed; the grid changed}" \
    [list $k0 $l1 $up $onc $l2 $gone [d_ntabs] $act2 $l3 [expr {$g1 != $g0}]] \
    [list {1 1} [list [list $vcv Control_L] [list $vcv w]] 1 1 [list [list $box.btns.cancel Escape]] 1 3 1 \
          [list [list $vcv Control_L] [list $vcv g]] 1]
}
## the session window lying over the middle of the Waveforms window, the keyboard on it,
## the pointer on a part of the plot that is not covered
set g0 [wm geometry $gtop]
d_on_session
wm geometry $gtop +[expr {[winfo rootx $vtop] + 150}]+[expr {[winfo rooty $vtop] + 40}] ; update
t_settle 300
raise $gtop ; update
d_on_session
set at [d_onto_plot 0.03 0.6 0]
set covered [expr {[winfo toplevel [winfo containing [expr {[winfo rootx $vtop] + [winfo width $vtop] / 2}] \
                                       [expr {[winfo rooty $vtop] + [winfo height $vtop] / 3}]]] eq $gtop}]
set up [d_ctrl_w]
set inview NOBOX
if {$up} {
  set inview {}
  foreach k {close cancel} {
    set w $box.btns.$k
    lappend inview [expr {[winfo containing [expr {[winfo rootx $w] + [winfo width $w] / 2}] \
                                            [expr {[winfo rooty $w] + [winfo height $w] / 2}]] eq $w}]
  }
}
set onc [expr {$up ? [d_kbd_on $box.btns.cancel] : {NOBOX}}]
d_key Escape 0
set gone [d_box_gone]
check "D2306-N13 THE BOX COMES UP IN VIEW WHEN ANOTHER WINDOW LIES OVER THE MIDDLE OF THE WAVEFORMS\
 WINDOW (the ASE-L session window, with the keyboard, over the place the box comes up at;\
 the pointer on a part of the plot left free): `Close tab` and `Cancel` are what is on the\
 screen at their own centres: {the pointer and the context; the session window covers the\
 middle; the box came; the two buttons in view; Cancel held the keyboard before the key;\
 the box went; the keyboard back on the session window}" \
  [list $at $covered $up $inview $onc $gone [expr {$HAVEWM ? [d_kbd_on $gtop] : {no window manager}}]] \
  [list {1 1} 1 1 {1 1} 1 1 [expr {$HAVEWM ? 1 : {no window manager}}]]
if {!$HAVEWM} { d_nowm D2306-N13 "where the keyboard goes when the box leaves the screen is not read (the row's other parts are)" }
catch {wm geometry $gtop $g0} ; update
## the session window minimized
if {!$HAVEWM} {
  d_nowm D2306-N14 "nothing minimizes a window here"
} else {
wm iconify $gtop ; update
t_until {expr {[wm state $gtop] eq {iconic}}} 4000
d_onto_plot
d_kbd_to $vcv
set up [d_ctrl_w]
set vis [expr {$up && [winfo viewable $box]}]
d_key Escape 0
set gone [d_box_gone]
check "D2306-N14 THE ASE-L SESSION WINDOW MINIMIZED: the box comes up all the same, and the\
 session window stays minimized: {the box came; it is on the screen; it went; the session\
 window's state; tabs}" [list $up $vis $gone [wm state $gtop] [d_ntabs]] {1 1 1 iconic 3}
wm deiconify $gtop ; update
t_until {winfo ismapped $gtop} 4000
}

## ── the box while it waits ────────────────────────────────────────────────────────
d_onto_plot
d_kbd_to $vcv
set up [d_ctrl_w]
set tl0 [lsort [wm stackorder .]]
## a second press: the keyboard back on the plot, the pointer on the plot beside the box
d_onto_plot 0.06 0.92
d_kbd_to $vcv
d_key w 4
t_settle 300
set up2 [d_box_up]
set tl1 [lsort [wm stackorder .]]
check "D2306-N2 A SECOND Ctrl-w WHILE THE BOX IS UP (the keyboard put back on the plot): still\
 one box, the tab still there: {the box came; it is up after the second press; no other\
 window came; tabs}" [list $up $up2 [expr {$tl1 eq $tl0}] [d_ntabs]] {1 1 1 3}
## the tab changes under the box, then `Close tab`
set r [wviewer::add_trace $tok 0 {lp 3 *}] ; update
set c1 [d_click $box.btns.close]
t_settle 300
set up3 [d_box_wait]
check "D2306-N3 THE TAB CHANGED WHILE THE BOX WAS UP (an expression added by a command), then\
 `Close tab`: NOTHING IS CLOSED ON WORDS THAT ARE NO LONGER TRUE; the box asks again and\
 names the waveform and the expression: {the expression went in; the click; the box is\
 up; tabs; its sentence names both}" \
  [list $r $c1 $up3 [d_ntabs] [string match {*It holds 1 waveform and 1 expression that*} [d_box_text]]] {{} ok 1 3 1}
set said0 [t_count "wviewer: closed tab '$namew'"]
set log0 [llength [d_loglines]]
set c2 [d_click $box.btns.close]
set gone [d_box_gone]
t_settle 200
check "D2306-K10 `Close tab`, CLICKED: that tab is closed, the Command window says so once, the\
 box is gone: {the click; the box went; tabs; the closed tab's id is gone; lines `closed\
 tab` of that name since}" \
  [list $c2 $gone [d_ntabs] [wviewer::tab_index_of_id [wviewer::tab_records $tok] $idw] \
        [expr {[t_count "wviewer: closed tab '$namew'"] - $said0}]] {ok 1 2 -1 1}
if {$LOG ne {}} {
  check "D2306-L2 (the session log) `Close tab` wrote the one line a close always wrote, with the\
 tab's id, and no other" [lrange [d_loglines] $log0 end] [list [list wviewer::close_tab $idw $tok]]
} else {
  puts "skip: D2306-L2 reads the session log (run with --logdir)"
}
d_onto_plot
d_kbd_to $vcv
d_key u 0
d_key u 0
check "D2306-K11 ONE KEY FURTHER ON: u, twice, over the plot brings no tab back (what the box\
 says); the empty tab that came to the front is the one in front: {tabs; the tab in\
 front; a box is up}" [list [d_ntabs] [expr {[wviewer::tab_id $tok] eq $idx}] [d_box_up]] {2 1 0}
## another tab brought to the front while the box waits: `Close tab` closes the tab the box names
wviewer::new_tab $tok ; update
set idv [wviewer::tab_id $tok]
wviewer::add_trace $tok 0 lp ; update
d_onto_plot
d_kbd_to $vcv
set up [d_ctrl_w]
wviewer::select_tab_click $tok $idx ; update
t_settle 200
set front [wviewer::tab_id $tok]
set c4 [d_click $box.btns.close]
set gone [d_box_gone]
t_settle 200
check "D2306-N15 ANOTHER TAB BROUGHT TO THE FRONT WHILE THE BOX WAITS (a click on its tab), then\
 `Close tab`: the tab the box names is the one closed, and the tab in front stays in\
 front: {the box came; the other tab is in front; the click; the box went; tabs; the named\
 tab's id is gone; the tab in front}" \
  [list $up [expr {$front eq $idx}] $c4 $gone [d_ntabs] [wviewer::tab_index_of_id [wviewer::tab_records $tok] $idv] \
        [expr {[wviewer::tab_id $tok] eq $idx}]] {1 1 ok 1 2 -1 1}
wviewer::close_tab $idx $tok ; update

## ── the tab gone while its box waits ──────────────────────────────────────────────
wviewer::new_tab $tok ; update
set idg [wviewer::tab_id $tok]
set nameg [d_tabname]
wviewer::add_trace $tok 0 lp ; update
d_onto_plot
d_kbd_to $vcv
set up [d_ctrl_w]
set r [wviewer::close_tab $idg $tok] ; update
set nt [d_ntabs]
set said0 [t_count "wviewer: tab '$nameg' is not there any more: nothing was closed"]
set c3 [d_click $box.btns.close]
set gone [d_box_gone]
t_settle 200
check "D2306-N4 A LINE OF THE SESSION LOG ASKS NOTHING, AND THE BOX OF A TAB THAT IS GONE CLOSES\
 NOTHING: with the box up, wviewer::close_tab <id> (what a replayed log gives) closes the\
 tab with no question; `Close tab` on the box that is\
 still up then closes no other tab and says one sentence: {the box came; the command\
 closed the tab; tabs after it; the click; the box went; tabs; the sentence, once}" \
  [list $up $r $nt $c3 $gone [d_ntabs] \
        [expr {[t_count "wviewer: tab '$nameg' is not there any more: nothing was closed"] - $said0}]] {1 1 1 ok 1 1 1}
d_tidy

## ── a run that ends and plots while the box waits ─────────────────────────────────
wviewer::new_tab $tok ; update
set idr [wviewer::tab_id $tok]
set namer [d_tabname]
wviewer::add_trace $tok 0 lp ; update
d_onto_plot
d_kbd_to $vcv
set up [d_ctrl_w]
d_on_session
d_click $gtop.strip.netrun
t_until {t_running} 5000
set ended [t_until {expr {![t_running]}} 90000]
t_watch_over
set up2 [d_box_up]
set inview NOBOX
if {$up2} {
  set inview {}
  foreach k {close cancel} {
    set w $box.btns.$k
    lappend inview [expr {[winfo containing [expr {[winfo rootx $w] + [winfo width $w] / 2}] \
                                            [expr {[winfo rooty $w] + [winfo height $w] / 2}]] eq $w}]
  }
}
set true [expr {[d_box_text] eq [t_ans wviewer::close_tab_words $namer [t_ans wviewer::tab_work [t_ans wviewer::tab_graphs $tok $idr]]]}]
set c5 [d_click $box.btns.close]
set gone [d_box_gone]
t_settle 200
check "D2306-N16 A RUN STARTED IN THE SESSION WINDOW ENDS AND PLOTS WHILE THE BOX WAITS: the box is\
 still up and in view, its sentence is still true of the tab, and `Close tab` closes that\
 tab: {the box came; the run ended; the box is up after it; the two buttons in view; the\
 sentence is what the tab holds now; the click; the box went; tabs; the tab's id is gone}" \
  [list $up $ended $up2 $inview $true $c5 $gone [d_ntabs] [wviewer::tab_index_of_id [wviewer::tab_records $tok] $idr]] \
  {1 1 1 {1 1} 1 ok 1 1 -1}
d_tidy

## ── File > Close Tab: the same command as the key, through the same door ──────────
wviewer::new_tab $tok ; update
set idm [wviewer::tab_id $tok]
wviewer::add_trace $tok 0 lp ; update
set m $vtop.wvmenubar.file
set mi -1
for {set i 0} {$i <= [$m index end]} {incr i} {
  if {[$m type $i] eq {command} && [$m entrycget $i -label] eq {Close Tab}} { set mi $i }
}
set n0 [d_ntabs]
set log0 [llength [d_loglines]]
if {$mi >= 0} { $m invoke $mi } ; update
set up [d_box_wait]
set onc [expr {$up ? [d_kbd_on $box.btns.cancel] : {NOBOX}}]
set n1 [d_ntabs]
set c1 [d_click $box.btns.cancel]
set gone [d_box_gone]
set n2 [d_ntabs]
set logc [expr {[llength [d_loglines]] - $log0}]
if {$mi >= 0 && [d_ntabs] > 1} { $m invoke $mi } ; update
set up2 [d_box_wait]
set c2 [d_click $box.btns.close]
set gone2 [d_box_gone]
t_settle 200
check "D2306-N5 File > Close Tab ASKS AS THE KEY DOES (the entry prints Ctrl+W: one command, one\
 behaviour; before: it closed the tab with no question): on a tab with a waveform added by\
 hand the box comes up and the tab stays; Cancel changes nothing; the entry again and\
 `Close tab` closes that tab: {the entry found; tabs before; the box came; Cancel holds the\
 keyboard; tabs; Cancel clicked; the box went; tabs; the entry again: the box; `Close tab`\
 clicked; the box went; tabs; the tab's id is gone}" \
  [list [expr {$mi >= 0}] $n0 $up $onc $n1 $c1 $gone $n2 $up2 $c2 $gone2 [d_ntabs] \
        [wviewer::tab_index_of_id [wviewer::tab_records $tok] $idm]] {1 2 1 1 2 ok 1 2 1 ok 1 1 -1}
if {$LOG ne {}} {
  check "D2306-L3 (the session log) File > Close Tab: the question and its Cancel wrote no line (the\
 entry's own command, given again from a log, would ask); `Close tab` wrote the one line a\
 close always wrote: {lines after Cancel; the lines after `Close tab`}" \
    [list $logc [lrange [d_loglines] $log0 end]] [list 0 [list [list wviewer::close_tab $idm $tok]]]
} else {
  puts "skip: D2306-L3 reads the session log (run with --logdir)"
}
d_tidy

## ── an expression; a marker on ASE-L's own waveform ───────────────────────────────
wviewer::new_tab $tok ; update
set namee [d_tabname]
set r [wviewer::add_trace $tok 0 {lp 2 *}] ; update
set worke [d_work]
d_onto_plot
d_kbd_to $vcv
set up [d_ctrl_w]
set txt [d_box_text]
d_key Escape 0
d_box_gone
check "D2306-N6 AN EXPRESSION ADDED BY HAND ASKS: {the expression went in; what the tab holds;\
 the box came; its sentence; tabs after Escape}" \
  [list $r $worke $up [string match "Close tab '$namee'?*It holds 1 expression that*" $txt] [d_ntabs]] {{} {0 1 0} 1 1 2}
## the first tab: ASE-L's own plot
set id1 [wviewer::dget [lindex [wviewer::tab_records $tok] 0] id {}]
wviewer::select_tab $id1 $tok ; update
set name1 [d_tabname]
set work1 [d_work]
set und1 [d_nundo]
set mk [t_ans wviewer::with_edit $tok {xschem graph_marker add_at 0 0 0 5}] ; update
t_settle 150
set workm [d_work]
d_onto_plot
d_kbd_to $vcv
set up [d_ctrl_w]
set txt [d_box_text]
set onc [expr {$up ? [d_kbd_on $box.btns.cancel] : {NOBOX}}]
set w1 [d_key Return 0]
d_box_gone
check "D2306-N7 A MARKER ON ASE-L'S OWN WAVEFORM ASKS (a marker put on the first tab's waveform\
 by the marker command; the tab held nothing of the three before): {the tab's counts\
 before; a marker was made; the counts with it; the box came; its sentence; Cancel held\
 the keyboard before the key; Return went to Cancel; tabs after}" \
  [list $work1 [expr {![string match RAISED:* $mk]}] $workm $up \
        [string match "Close tab '$name1'?*It holds 1 marker that*" $txt] $onc [expr {$w1 eq "$box.btns.cancel"}] [d_ntabs]] \
  {{0 0 0} 1 {0 0 1} 1 1 1 1 2}
## the marker taken back with u; then a zoom, an empty strip: no question
d_onto_plot 0.5 0.8
d_kbd_to $vcv
d_key u 0
set worku [d_work]
wviewer::add_graph $tok ; update
set zr [t_ans wviewer::zoom_step $tok up 0 40 50 x new] ; update
set workz [d_work]
set undz [d_nundo]
set nstr [llength [dict get [d_layout] graphs]]
d_onto_plot 0.5 0.8
d_kbd_to $vcv
set up [d_ctrl_w]
check "D2306-N8 A ZOOM, AN EMPTY STRIP AND THE UNDO LIST ALONE DO NOT ASK: u took the marker\
 back; then a strip added and a zoom step on ASE-L's waveform (undo steps on the list);\
 Ctrl-w closes the tab with no box, as before: {the counts after u; the counts with the\
 strip and the zoom; strips; undo steps on the list; a box came; tabs after; the closed\
 tab's id is gone}" \
  [list $worku $workz $nstr [expr {$undz > $und1}] $up [d_ntabs] \
        [wviewer::tab_index_of_id [wviewer::tab_records $tok] $id1]] {{0 0 0} {0 0 0} 2 1 0 1 -1}
d_tidy

## ── one tab: the key's refusal, as before ─────────────────────────────────────────
set said0 [t_count {wviewer: only one tab - nothing to close}]
set worko [d_work]
d_onto_plot
d_kbd_to $vcv
set up [d_ctrl_w "\[t_count {wviewer: only one tab - nothing to close}\] > $said0"]
check "D2306-N9 ONE TAB, with an expression of the hand in it: Ctrl-w says its refusal as before\
 and no box comes up (nothing would be closed): {what the tab holds; a box came; tabs; the\
 refusal, once}" \
  [list $worko $up [d_ntabs] [expr {[t_count {wviewer: only one tab - nothing to close}] - $said0}]] {{0 1 0} 0 1 1}

## the box up, then the tab changed AND the other tab closed: one tab is left at the answer
wviewer::new_tab $tok ; update
set idz [wviewer::tab_id $tok]
set ide [wviewer::dget [lindex [wviewer::tab_records $tok] 0] id {}]
wviewer::select_tab $ide $tok ; update
d_onto_plot
d_kbd_to $vcv
set up [d_ctrl_w]
wviewer::close_tab $idz $tok ; update
wviewer::add_trace $tok 0 lp ; update
set said0 [t_count {wviewer: only one tab - nothing to close}]
set c6 [d_click $box.btns.close]
set gone [d_box_gone]
t_settle 200
check "D2306-N9b THE BOX UP, THEN THE OTHER TAB CLOSED AND THE NAMED TAB CHANGED, then `Close tab`:\
 one tab is left, so there is nothing to ask and nothing to close: the box goes, the tab\
 stays and the key's old refusal is said once: {the box came; the click; the box went; a\
 box is up; tabs; the tab is there; the refusal, once}" \
  [list $up $c6 $gone [d_box_up] [d_ntabs] [expr {[wviewer::tab_index_of_id [wviewer::tab_records $tok] $ide] >= 0}] \
        [expr {[t_count {wviewer: only one tab - nothing to close}] - $said0}]] {1 ok 1 0 1 1 1}

## ── the box dragged short and narrow keeps its buttons ────────────────────────────
wviewer::new_tab $tok ; update
wviewer::add_trace $tok 0 lp ; update
d_onto_plot
d_kbd_to $vcv
set up [d_ctrl_w]
set short NOBOX
set narrow NOBOX
if {$up} {
  set h0 [winfo height $box]
  wm geometry $box [winfo width $box]x[expr {[winfo reqheight $box.btns] + 6}] ; update
  t_until [list expr "\[winfo height $box\] < $h0"] 3000
  set short {}
  foreach k {close cancel} {
    set w $box.btns.$k
    lappend short [expr {[winfo ismapped $w] && [winfo rooty $w] >= [winfo rooty $box] &&
                         [winfo rooty $w] + [winfo height $w] <= [winfo rooty $box] + [winfo height $box]}]
  }
  lappend short [expr {[winfo height $box] < $h0}]
  puts "say: the box dragged short is [winfo width $box]x[winfo height $box] (it was ${h0} high)"
  set w0 [winfo width $box]
  wm geometry $box 60x20 ; update
  t_until [list expr "\[winfo width $box\] < $w0"] 3000
  t_settle 200
  set narrow [list [d_whole $box $box.btns.close] [d_whole $box $box.btns.cancel] [expr {[winfo width $box] < $w0}]]
  puts "say: the box given 60x20 is [winfo width $box]x[winfo height $box] (it was ${w0} wide); Close tab [winfo width $box.btns.close] of [winfo reqwidth $box.btns.close] wide, Cancel [winfo width $box.btns.cancel] of [winfo reqwidth $box.btns.cancel]"
}
check "D2306-N10 THE BOX DRAGGED SHORT (to the height of its row of buttons) keeps `Close tab` and\
 `Cancel` whole inside it, the sentence is what is cut; MADE AS NARROW AND SHORT AS IT GOES\
 (60x20 asked for) it stops at its two buttons, both whole (before: `Cancel` was cut and\
 `Close tab` stayed whole): {short: Close tab in view; Cancel in view; the box is shorter\
 than it came up} {narrow: Close tab whole; Cancel whole; the box is narrower than it came\
 up}" [list $short $narrow] {{1 1 1} {1 1 1}}
d_tidy

## ── D2306-W: THE WINDOW'S THREE DOORS ─────────────────────────────────────────────
set WSAY2 "that a plot at a run's end does not make again. The tabs go with the window and cannot be brought back; only what a saved state holds comes back with Session > Load State."
## (every row starts from a Waveforms window that is up: where a door closed it, a run
## brings it back)
set per0 [d_window 2]
set lay0 [d_layout]
set said0 [t_count {wviewer: closed the waveform viewer}]
set log0 [llength [d_loglines]]
set at [d_sheet_kbd_plot_ptr]
set up [d_ctrl_q]
set wbox [d_wbox]
check "D2306-W1 THE ISSUE AT THE WINDOW: two tabs that each hold work of the hand; the keyboard on\
 the sheet, the pointer over the plot, nothing clicked; Ctrl-q: ONE BOX COMES UP AND THE\
 WINDOW IS STILL THERE WITH ITS TABS (before: the window was closed with every tab and no\
 question): {tabs that hold such work; the pointer, the context, the keyboard; the box\
 came; the window is there; tabs; the box's title; its sentence names how many tabs hold\
 what; the tab's box is not up}" \
  [list [llength [lsearch -all -not -exact $per0 {0 0 0}]] $at $up [d_viewer_up] [expr {[d_viewer_up] ? [d_ntabs] : 0}] \
        [expr {$up ? [wm title $wbox] : {NOBOX}}] \
        [expr {[d_wbox_text] eq [t_ans wviewer::close_window_words $per0] && [string match "Close the Waveforms window?\n\n2 of its 2 tabs hold * $WSAY2" [d_wbox_text]]}] \
        [d_box_up]] {2 {1 1 1} 1 1 2 {Close Window?} 1 0}
set geo NOBOX
if {$up} {
  set sw [winfo screenwidth .] ; set sh [winfo screenheight .]
  set bx [winfo rootx $wbox] ; set by [winfo rooty $wbox] ; set bw [winfo width $wbox] ; set bh [winfo height $wbox]
  puts "say: the window's box is ${bw}x${bh} at +$bx+$by"
  set inview {}
  foreach k {close cancel} {
    set w $wbox.btns.$k
    set cx [expr {[winfo rootx $w] + [winfo width $w] / 2}] ; set cy [expr {[winfo rooty $w] + [winfo height $w] / 2}]
    lappend inview [expr {[winfo containing $cx $cy] eq $w}]
  }
  set over {}
  catch {set over [wm transient $wbox]}
  set geo [list [expr {$bx >= 0 && $by >= 0 && $bx + $bw <= $sw && $by + $bh <= $sh}] \
            [expr {$bx >= [winfo rootx $vtop] - 2 && $bx + $bw <= [winfo rootx $vtop] + [winfo width $vtop] + 2 &&
                   $by >= [winfo rooty $vtop] - 2 && $by + $bh <= [winfo rooty $vtop] + [winfo height $vtop] + 2}] \
            $inview [expr {$over eq $vtop}] [t_above $wbox $vtop] [d_kbd_on $wbox.btns.cancel] \
            [list [$wbox.btns.close cget -text] [$wbox.btns.cancel cget -text] [$wbox.btns.cancel cget -default]]]
}
check "D2306-W2 WHERE THE WINDOW'S BOX STANDS AND WHO HOLDS THE KEYBOARD: whole on the screen; over\
 the Waveforms window it asks about; `Close window` and `Cancel` are what is on the screen\
 at their own centres; tied to the Waveforms window and above it; CANCEL HOLDS THE\
 KEYBOARD (waited for with a bound) and is the default button: {on the screen; over its\
 window; the two buttons in view; tied; above; Cancel holds the keyboard; the buttons}" \
  $geo {1 1 {1 1} 1 1 1 {{Close window} Cancel active}}
set w1 [expr {$up ? [d_key Return 0] : {NOBOX}}]
set gone [d_wbox_gone]
check "D2306-W3 RETURN ANSWERS CANCEL: the box is gone, the window, its tabs and everything in the\
 tab in front are as they were, the Command window was told of no close: {the key went to\
 Cancel; the box went; the window is there; tabs; the tab in front unchanged; lines `closed\
 the waveform viewer` since; the keyboard back on the sheet}" \
  [list [expr {$w1 eq "$wbox.btns.cancel"}] $gone [d_viewer_up] [expr {[d_viewer_up] ? [d_ntabs] : 0}] \
        [expr {[d_viewer_up] && [d_layout] eq $lay0}] [expr {[t_count {wviewer: closed the waveform viewer}] - $said0}] \
        [expr {$HAVEWM ? [d_kbd_on $cv] : {no window manager}}]] [list 1 1 1 2 1 0 [expr {$HAVEWM ? 1 : {no window manager}}]]
if {!$HAVEWM} { d_nowm D2306-W3 "where the keyboard goes when the box leaves the screen is not read (the row's other parts are)" }
if {$LOG ne {}} {
  check "D2306-L4 (the session log) Ctrl-q's question and its Cancel wrote no line" [expr {[llength [d_loglines]] - $log0}] 0
} else {
  puts "skip: D2306-L4 reads the session log (run with --logdir)"
}
## one key further on: the door still answers the viewer's keys, and u takes back what it took
d_window 2
set at [d_sheet_kbd_plot_ptr 0.5 0.8]
set g0 [d_grid]
d_key g 4
set g1 [d_grid]
d_key g 4
wviewer::add_graph $tok ; update
set n0 [d_nstrips]
d_sheet_kbd_plot_ptr 0.5 0.8
d_key u 0
set n1 [d_nstrips]
check "D2306-W4 ONE KEY FURTHER ON after the window's Cancel, the keyboard on the sheet and the\
 pointer over the plot: Ctrl-G switches the viewer's grid, a strip added by the menu's\
 command is taken back by u, no box for any of it: {the pointer, the context and the\
 keyboard; the grid changed; strips with the new one and after u; a question box is up}" \
  [list $at [expr {$g1 != $g0}] [list $n0 $n1] [llength [d_qtops]]] {{1 1 1} 1 {2 1} 0}
## the keyboard in the Waveforms window; Escape; the box's own corner
d_window 2
d_onto_plot
set kb0 [d_kbd_to $vcv]
set up [d_ctrl_q]
set onc [expr {$up ? [d_kbd_on [d_wbox].btns.cancel] : {NOBOX}}]
## a second press of the same key, the keyboard put back on the plot: still one box
set two NOBOX
if {$up} {
  d_onto_plot 0.06 0.92
  d_kbd_to $vcv
  set up2 [d_ctrl_q]
  set two [list $up2 [llength [d_qtops]] [expr {[d_viewer_up] ? [d_ntabs] : 0}]]
  d_key Escape 0
}
set gone [d_wbox_gone]
set st1 [list [expr {$kb0 eq $vcv}] $up $onc $gone [d_viewer_up] [expr {[d_viewer_up] ? [d_ntabs] : 0}] [expr {[d_viewer_up] ? [d_kbd_on $vcv] : {NO WINDOW}}]]
d_window 2
d_onto_plot
d_kbd_to $vcv
set up [d_ctrl_q]
if {$up} { catch {uplevel #0 [wm protocol [d_wbox] WM_DELETE_WINDOW]} ; update }
set gone [d_wbox_gone]
check "D2306-W5 THE KEYBOARD IN THE WAVEFORMS WINDOW, Ctrl-q: the same box; A SECOND Ctrl-q with the\
 keyboard put back on the plot: still one box and nothing closed; ESCAPE answers Cancel\
 and the keyboard is back on the plot; THE BOX CLOSED BY ITS OWN CORNER answers Cancel\
 too: {Escape: the keyboard on the plot; the box came; Cancel held the keyboard; the box\
 went; the window is there; tabs; the keyboard} {the second press: the box is up;\
 question boxes; tabs} {the corner: the box came; it went; the window is there; tabs}" \
  [list $st1 $two [list $up $gone [d_viewer_up] [expr {[d_viewer_up] ? [d_ntabs] : 0}]]] {{1 1 1 1 1 2 1} {1 1 2} {1 1 1 2}}
## File > Close Window
d_window 2
set m $vtop.wvmenubar.file
set mi -1
for {set i 0} {$i <= [$m index end]} {incr i} {
  if {[$m type $i] eq {command} && [$m entrycget $i -label] eq {Close Window}} { set mi $i }
}
set log0 [llength [d_loglines]]
if {$mi >= 0} { $m invoke $mi } ; update
set up [d_wbox_wait]
set there [d_viewer_up]
set txt [d_wbox_text]
set c1 [d_click [d_wbox].btns.cancel]
set gone [d_wbox_gone]
check "D2306-W6 File > Close Window ASKS THE SAME QUESTION (before: the window was closed with every\
 tab): the box comes up, the window stays; `Cancel`, clicked, changes nothing: {the entry\
 found; the box came; the window is there; the same sentence; Cancel clicked; the box\
 went; the window is there; tabs}" \
  [list [expr {$mi >= 0}] $up $there [expr {$txt eq [t_ans wviewer::close_window_words [d_per]]}] $c1 $gone \
        [d_viewer_up] [expr {[d_viewer_up] ? [d_ntabs] : 0}]] {1 1 1 1 ok 1 1 2}
if {$LOG ne {}} {
  check "D2306-L5 (the session log) File > Close Window: the question and its Cancel wrote no line\
 (the entry's own command, given again from a log, would ask)" [lrange [d_loglines] $log0 end] {}
} else {
  puts "skip: D2306-L5 reads the session log (run with --logdir)"
}
## the window's own corner (the script the window manager's close button runs)
d_window 2
d_onto_plot
d_kbd_to $vcv
set scr [wm protocol $vtop WM_DELETE_WINDOW]
catch {uplevel #0 $scr} ; update
set up [d_wbox_wait]
set there [d_viewer_up]
set txt [d_wbox_text]
if {$up} { d_kbd_on [d_wbox].btns.cancel ; d_key Escape 0 }
set gone [d_wbox_gone]
check "D2306-W7 THE WAVEFORMS WINDOW'S OWN CORNER ASKS THE SAME QUESTION (before: the window was\
 closed with every tab): the box comes up, the window stays; Escape changes nothing: {the\
 corner runs the one door; the box came; the window is there; the same sentence; the box\
 went; the window is there; tabs}" \
  [list [string match {wviewer::close_window_door * {corner *}} $scr] $up $there \
        [expr {$txt eq [t_ans wviewer::close_window_words [d_per]]}] $gone [d_viewer_up] [expr {[d_viewer_up] ? [d_ntabs] : 0}]] \
  {1 1 1 1 1 1 2}
## one question box a window: the tab's box up, then Ctrl-q; the window's box up, then Ctrl-w
d_window 2
d_onto_plot
d_kbd_to $vcv
set upt [d_ctrl_w]
d_onto_plot 0.06 0.92
d_kbd_to $vcv
set upw [d_ctrl_q]
set both1 [list $upt $upw [d_box_up] [llength [d_qtops]]]
if {$upw} { d_key Escape 0 }
d_wbox_gone
set kb1 [expr {[d_viewer_up] ? [d_kbd_on $vcv] : {NO WINDOW}}]
d_window 2
d_onto_plot
d_kbd_to $vcv
set upw [d_ctrl_q]
d_onto_plot 0.06 0.92
d_kbd_to $vcv
set upt [d_ctrl_w]
set both2 [list $upw $upt [d_wbox_up] [llength [d_qtops]]]
if {$upt} { d_key Escape 0 }
d_box_gone
check "D2306-W8 ONE QUESTION BOX A WINDOW: with the tab's box up (the keyboard put back on the plot)\
 Ctrl-q brings the window's box and the tab's is gone, unanswered; Escape then gives the\
 keyboard back to the plot; with the window's box up Ctrl-w brings the tab's box and the\
 window's is gone; nothing is closed by either: {the tab's box came; the window's box\
 came; the tab's box is still up; question boxes} {the keyboard after Escape} {the\
 window's box came; the tab's box came; the window's box is still up; question boxes}\
 {the window is there; tabs}" \
  [list $both1 $kb1 $both2 [list [d_viewer_up] [expr {[d_viewer_up] ? [d_ntabs] : 0}]]] {{1 1 0 1} 1 {1 1 0 1} {1 2}}
## the tabs change under the window's box, then `Close window`; then `Close window` again
d_window 2
d_onto_plot
d_kbd_to $vcv
set up [d_ctrl_q]
set txt0 [d_wbox_text]
set r [t_ans wviewer::add_trace $tok 0 {lp 3 *}] ; update
set c1 [d_click [d_wbox].btns.close]
t_settle 300
set up2 [d_wbox_wait]
set txt1 [d_wbox_text]
set ne0 0 ; regexp {(\d+) expression} $txt0 -> ne0
set ne1 0 ; regexp {(\d+) expression} $txt1 -> ne1
set st1 [list $up $r $c1 $up2 [d_viewer_up] [expr {$txt1 ne $txt0 && $txt1 eq [t_ans wviewer::close_window_words [d_per]]}] \
           [expr {$ne1 == $ne0 + 1}]]
set n0 [expr {[d_viewer_up] ? [d_ntabs] : 0}]
set said0 [t_count {wviewer: closed the waveform viewer}]
set saidn [t_count "wviewer: closed the waveform viewer ($n0 tab(s))"]
set log0 [llength [d_loglines]]
set wp $vcv
set c2 [d_click [d_wbox].btns.close]
t_until {expr {![d_viewer_up]}} 4000
t_settle 200
check "D2306-W9 THE TABS CHANGED WHILE THE WINDOW'S BOX WAS UP (an expression added by a command),\
 then `Close window`: NOTHING IS CLOSED ON WORDS THAT ARE NO LONGER TRUE, the box asks\
 again in the words of now; `Close window`, clicked again: the window is closed as Ctrl-q\
 closed it before, with the sentence it always said, once: {the box came; the expression\
 went in; the click; the box is up again; the window is there; its sentence is new and\
 true of the tabs; it counts one expression more} {the second click; the window is gone; no\
 question box is left; the viewer's entry is gone; lines `closed the waveform viewer` since;\
 of them with the tabs' count}" \
  [list $st1 [list $c2 [expr {![d_viewer_up]}] [llength [d_qtops]] [wviewer::window_for $tok] \
                   [expr {[t_count {wviewer: closed the waveform viewer}] - $said0}] \
                   [expr {[t_count "wviewer: closed the waveform viewer ($n0 tab(s))"] - $saidn}]]] \
  {{1 {} ok 1 1 1 1} {ok 1 0 {} 1 1}}
if {$LOG ne {}} {
  ## the one line of a Waveforms window's close, whatever door closes it (issue 2358; the key
  ## wrote the engine's destroy line and this one before, the menu entry the destroy line alone)
  check "D2306-L6 (the session log) `Close window` on the box Ctrl-q raised wrote the one line a\
 Waveforms window's close writes, and no other" [lrange [d_loglines] $log0 end] [list [list wviewer::close $tok]]
} else {
  puts "skip: D2306-L6 reads the session log (run with --logdir)"
}
## a window whose tabs hold only what the run's end plotted, or nothing: as before
d_window 2 0
set per1 [d_per]
set said0 [t_count {wviewer: closed the waveform viewer (2 tab(s))}]
set at [d_sheet_kbd_plot_ptr]
set up [d_ctrl_q]
t_until {expr {![d_viewer_up]}} 4000
check "D2306-W10 AS BEFORE: a window with the run's plot in one tab and nothing in the other, Ctrl-q:\
 the window closes at once with the sentence it always said, and no box comes up: {what\
 the tabs hold; the pointer, the context, the keyboard; a box came; question boxes; the\
 window is gone; the sentence, once}" \
  [list $per1 $at $up [llength [d_qtops]] [expr {![d_viewer_up]}] \
        [expr {[t_count {wviewer: closed the waveform viewer (2 tab(s))}] - $said0}]] {{{0 0 0} {0 0 0}} {1 1 1} 0 0 1 1}
## one tab with work of the hand: the menu's box, `Close window`
set per1 [d_window 1]
set m $vtop.wvmenubar.file
set mi -1
for {set i 0} {$i <= [$m index end]} {incr i} {
  if {[$m type $i] eq {command} && [$m entrycget $i -label] eq {Close Window}} { set mi $i }
}
set said0 [t_count {wviewer: closed the waveform viewer}]
set wp $vcv
if {$mi >= 0} { $m invoke $mi } ; update
set up [d_wbox_wait]
set txt [d_wbox_text]
set log0 [llength [d_loglines]]
set c1 [d_click [d_wbox].btns.close]
t_until {expr {![d_viewer_up]}} 4000
t_settle 200
check "D2306-W11 ONE TAB WITH A WAVEFORM OF THE HAND (where Ctrl-w has nothing to close), File > Close\
 Window: the box says `Its one tab holds`; `Close window`: the window is closed as the entry\
 closed it before (no sentence in the Command window): {what the tab holds; the box came;\
 its sentence; the click; the window is gone; question boxes; lines `closed the waveform\
 viewer` since}" \
  [list $per1 $up [string match "Close the Waveforms window?\n\nIts one tab holds 1 waveform $WSAY2" $txt] $c1 \
        [expr {![d_viewer_up]}] [llength [d_qtops]] [expr {[t_count {wviewer: closed the waveform viewer}] - $said0}]] \
  {{{1 0 0}} 1 1 ok 1 0 0}
if {$LOG ne {}} {
  check "D2306-L7 (the session log) `Close window` on the box File > Close Window raised wrote the one\
 line a Waveforms window's close writes, and no other" [lrange [d_loglines] $log0 end] [list [list wviewer::close $tok]]
} else {
  puts "skip: D2306-L7 reads the session log (run with --logdir)"
}
## the corner's box, `Close window`
d_window 2
d_onto_plot
d_kbd_to $vcv
catch {uplevel #0 [wm protocol $vtop WM_DELETE_WINDOW]} ; update
set up [d_wbox_wait]
set c1 [d_click [d_wbox].btns.close]
t_until {expr {![d_viewer_up]}} 4000
t_settle 200
check "D2306-W12 THE CORNER'S BOX, `Close window`: the window is closed and nothing of it is left:\
 {the box came; the click; the window is gone; question boxes; the viewer's entry}" \
  [list $up $c1 [expr {![d_viewer_up]}] [llength [d_qtops]] [wviewer::window_for $tok]] {1 ok 1 0 {}}
## the window's question with REAL keys: the keyboard on the sheet, a real Ctrl-q, a real Return
if {!$REAL} {
  puts "skip: D2306-R4 needs real keys (python3, the XTEST extension, an Xvfb of this machine): $rkp"
} elseif {!$HAVEWM} {
  d_nowm D2306-R4 "which window is the active one, and where a real key lands, are the window manager's"
} else {
  d_window 3
  d_land $cv $vtop $gtop
  d_onto_plot
  set k0 [d_kbd_real $cv 0]
  t_settle 200
  set at [list [expr {[winfo containing {*}[winfo pointerxy .]] eq $vcv}] [expr {[xschem get current_win_path] eq $vcv}]]
  set l1 [d_real Control_L+q 2]
  set up [d_wbox_wait]
  set wb [d_wbox]
  if {$up} { d_land $wb $wb.btns.cancel $wb.btns.close }
  set onc [expr {$up ? [d_kbd_on $wb.btns.cancel] : {NOBOX}}]
  t_until [list expr "\[d_active\] eq {Close Window?}"] 5000
  set act1 [d_active]
  set l2 [expr {$up ? [d_real Return] : {NOBOX}}]
  set gone [d_wbox_gone]
  t_until [list expr "\[d_active\] eq {[wm title $main]}"] 5000
  set act2 [expr {[d_active] eq [wm title $main]}]
  check "D2306-R4 THE WINDOW'S QUESTION WITH REAL KEYS, the keyboard on the sheet, the pointer over the\
 plot: Ctrl-q is handed to the sheet and ONE BOX COMES UP (before: the Waveforms window was\
 closed with every tab); the window manager's active window is the box and Cancel has the\
 keyboard; a real Return is handed to Cancel: the box goes, the window and its tabs stay,\
 the schematic window is the active one again: {the keyboard on the sheet; the pointer and\
 the context; where Ctrl and q landed; the box came; Cancel held the keyboard; the active\
 window's title; where Return landed; the box went; the window is there; tabs; the\
 schematic window active}" \
    [list $k0 $at $l1 $up $onc $act1 $l2 $gone [d_viewer_up] [expr {[d_viewer_up] ? [d_ntabs] : 0}] $act2] \
    [list {1 1} {1 1} [list [list $cv Control_L] [list $cv q]] 1 1 {Close Window?} \
          [list [list $wb.btns.cancel Return]] 1 1 3 1]
}
## ── a box that asks again: what is under the pointer that pressed the closing button ──
## what the pointer rests on: `button` (one of the two of box `b`), `sentence`, `box`, `elsewhere`
proc d_under {b} {
  set w [winfo containing {*}[winfo pointerxy .]]
  if {$w eq "$b.btns.close" || $w eq "$b.btns.cancel"} { return button }
  if {$w eq "$b.msg"} { return sentence }
  if {$w ne {} && [winfo toplevel $w] eq $b} { return box }
  return elsewhere
}
## {box `b` is whole on the screen; {its two buttons are what is on the screen at their own centres}}
proc d_box_view {b} {
  if {![winfo exists $b]} { return NOBOX }
  set inview {}
  foreach k {close cancel} {
    set w $b.btns.$k
    lappend inview [expr {[winfo containing [expr {[winfo rootx $w] + [winfo width $w] / 2}] [expr {[winfo rooty $w] + [winfo height $w] / 2}]] eq $w}]
  }
  return [list [expr {[winfo rootx $b] >= 0 && [winfo rooty $b] >= 0 && [winfo rootx $b] + [winfo width $b] <= [winfo screenwidth .] &&
                      [winfo rooty $b] + [winfo height $b] <= [winfo screenheight .]}] $inview]
}
d_window 2
d_onto_plot
d_kbd_to $vcv
set up [d_ctrl_q]
set r [t_ans wviewer::add_trace $tok 0 {lp 3 *}] ; update
set c1 [d_click [d_wbox].btns.close]
set up2 [d_wbox_wait]
t_until {expr {[d_under [d_wbox]] ne {elsewhere}}} 4000
t_settle 200
set again1 [list $up $c1 $up2 [d_under [d_wbox]] [d_box_view [d_wbox]] [d_viewer_up]]
d_window 2
d_onto_plot
d_kbd_to $vcv
set upt [d_ctrl_w]
set nt0 [d_ntabs]
set r [t_ans wviewer::add_trace $tok 0 {lp 3 *}] ; update
set c2 [d_click [d_box].btns.close]
set upt2 [d_box_wait]
t_until {expr {[d_under [d_box]] ne {elsewhere}}} 4000
t_settle 200
set again2 [list $upt $c2 $upt2 [d_under [d_box]] [d_box_view [d_box]] [expr {[d_ntabs] == $nt0}]]
## the Waveforms window low on the screen: its box stands at the screen's lower bound and cannot come lower
d_window 2
set g0 [wm geometry $vtop]
wm geometry $vtop +40+[expr {[winfo screenheight .] - 260}] ; update
t_until [list expr "abs(\[winfo rooty $vtop\] - ([winfo screenheight .] - 260)) < 80"] 5000
t_settle 300
d_onto_plot 0.5 0.1
d_kbd_to $vcv
set up [d_ctrl_q]
set r [t_ans wviewer::add_trace $tok 0 {lp 3 *}] ; update
set c3 [d_click [d_wbox].btns.close]
set up3 [d_wbox_wait]
if {$up3} { d_kbd_on [d_wbox].btns.cancel }
t_settle 300
set again3 [list $up $c3 $up3 [d_under [d_wbox]] [d_box_view [d_wbox]] [d_viewer_up]]
d_tidy
wm geometry $vtop $g0 ; update
t_settle 300
check "D2306-W13 A BOX THAT ASKS AGAIN COMES UP WITH NO BUTTON UNDER THE POINTER. The pointer is on\
 `Close window` (it pressed it); the tabs had changed under the box, so nothing is closed and\
 the box asks again in the words of now (before: on the same place, `Close window` under the\
 pointer again, and a second click by habit answered the new sentence unread): the new box\
 stands so that the pointer is over its SENTENCE, whole on the screen, both buttons in view;\
 the tab's box, asked again after `Close tab`, the same: {the box came; the click; the box is\
 up again; what the pointer rests on; {whole on the screen; {the two buttons in view}}; the\
 window is there} {the tab's box came; the click; up again; what the pointer rests on;\
 {whole; {in view}}; no tab was closed}; and WITH THE WAVEFORMS WINDOW LOW ON THE SCREEN, where\
 the box has no room to come lower, the new box stands ABOVE the pointer, which rests\
 outside it: {the box came; the click; up again; what the pointer rests on; {whole; {in\
 view}}; the window is there}" \
  [list $again1 $again2 $again3] \
  {{1 ok 1 sentence {1 {1 1}} 1} {1 ok 1 sentence {1 {1 1}} 1} {1 ok 1 elsewhere {1 {1 1}} 1}}
## ── a tab as a saved state brings it back ─────────────────────────────────────────
## (the row to turn if a tab that is unchanged since its state was loaded is to ask nothing)
## (a window of one tab: the one that is up goes by the command, a run brings a new one)
t_ans wviewer::close $tok ; update
set per0 [d_window 1]
set kept [t_ans ase::ui::viewer_snapshot $tok]
t_ans wviewer::close $tok ; update
t_settle 200
set gone [expr {![d_viewer_up]}]
set back [t_ans ase::ui::viewer_restore $tok] ; update
t_until {d_viewer_up} 8000
t_settle 300
set vtop [t_viewer] ; set vcv [t_viewer_cv]
set per1 [expr {[d_viewer_up] ? [d_per] : {NOWINDOW}}]
d_onto_plot
d_kbd_to $vcv
set upw [d_ctrl_q]
set txtw [d_wbox_text]
if {$upw} { d_key Escape 0 }
d_wbox_gone
set stw [list $upw [string match "Close the Waveforms window?\n\nIts one tab holds 1 waveform *" $txtw] [d_viewer_up]]
set id1 [wviewer::tab_id $tok]
wviewer::new_tab $tok ; update
wviewer::select_tab $id1 $tok ; update
d_onto_plot
d_kbd_to $vcv
set upt [d_ctrl_w]
set txtt [d_box_text]
if {$upt} { d_key Escape 0 }
d_box_gone
check "D2306-N17 A TAB AS A SAVED STATE BRINGS IT BACK ASKS, with nothing done by hand since: the\
 viewer's value as a state keeps it (ase::ui::viewer_snapshot, the fold of Save State; no file\
 is written), with one waveform kept as plotted by hand; the window closed by the command;\
 the value put back by Load State's own road (ase::ui::viewer_restore, wviewer::restore). THE\
 WINDOW'S DOOR ASKS (Ctrl-q: `Its one tab holds 1 waveform`), and with a second tab THE TAB'S\
 DOOR ASKS (Ctrl-w on the tab the state brought back); Escape each time, nothing is closed:\
 {what the tab held; the value was kept; the window went; the restore's answer; what the tab\
 holds after it} {the window's box came; its sentence; the window is there} {the tab's box\
 came; it names the tab and 1 waveform; tabs}" \
  [list [list $per0 $kept $gone $back $per1] $stw \
        [list $upt [string match "Close tab '*'?\n\nIt holds 1 waveform *" $txtt] [d_ntabs]]] \
  {{{{1 0 0}} 1 1 1 {{1 0 0}}} {1 1 1} {1 1 2}}
## ── the command asks nothing: the window closed while a box is up ─────────────────
d_window 2
d_onto_plot
d_kbd_to $vcv
set upt [d_ctrl_w]
set r1 [t_ans wviewer::close $tok] ; update
t_settle 200
set st1 [list $upt $r1 [expr {![d_viewer_up]}] [d_qtops]]
d_window 2
d_onto_plot
d_kbd_to $vcv
set upw [d_ctrl_q]
set r2 [t_ans wviewer::close $tok] ; update
t_settle 200
check "D2306-N11 THE COMMAND wviewer::close (a line of the session log given again, a script, the\
 session window's close) ASKS NOTHING, AND NO BOX OUTLIVES ITS WINDOW: with the tab's box\
 up, and again with the window's box up, the command closes the window at once; no\
 toplevel of the program is a question box after it (every toplevel is read, by its\
 title): {the tab's box came; the command's answer; the window is gone; question boxes\
 left} {the window's box came; the command's answer; the window is gone; question boxes\
 left}" [list $st1 [list $upw $r2 [expr {![d_viewer_up]}] [d_qtops]]] {{1 1 1 {}} {1 1 1 {}}}
check "D2306-N12 no background error in all of it" $::BG {}

}
} err]} {
  puts "FATAL-ERR: $err"
  catch {puts $::errorInfo}
  incr fail
}
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
  exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
