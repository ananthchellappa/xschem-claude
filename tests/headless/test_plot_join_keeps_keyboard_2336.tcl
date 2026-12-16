# Issue 2336: THE FIRST RUN OF A SESSION WINDOW ENDS AT ONCE AND ITS PLOT COMES UP: THE
# KEYBOARD IS WHERE IT WAS, NOT ON THE SIMULATION LOG WINDOW.
#
# What a designer saw: the keyboard on the ASE-L session window, the strip's `N&>` for
# the first run (the Simulation Log window not yet up), on a bench whose run is over
# almost as it starts. The plot came up and the Simulation Log window held the keyboard,
# for good: a key typed next went there.
#
# Three parties race. The run-start watch (ase::ui::kbd_back, asked by
# ase::ui::run_started) looks where the keyboard is at short intervals and takes it
# back from the Simulation Log window. The window manager gives each new window the
# keyboard when it shows it. The run's end starts the plot (ase::ui::auto_plot_idle),
# whose making of the Waveforms window runs the event loop. The fault needs this order:
# the plot begins while the keyboard is still on the log window (the watch has not
# looked yet), and the watch's look is served while the keyboard is on the new Waveforms
# window. On a machine at rest that order came by itself; on a busy one it did not.
#
# THE ROWS DO NOT STAND ON THE CLOCK. The watch asks for each look with `after`; this
# suite puts a command `after` of its own in the product's namespace that KEEPS the
# watch's look and serves it when the row says (j_look), and wraps wviewer::open so
# that the look is served there, once the Waveforms window has the keyboard. What the
# row found at each of those moments is part of its value: a row whose order did not
# come about is red, never green.
#
#   J2336-A   both arms: the plot asked for a session that is not there
#   J2336-F   a display with a window manager: the fault's order forced, from the
#             strip's `N&>` and by the run key; one key further on
#   J2336-L   the second order: the Simulation Log window is shown only after the plot
#             is made (the run's end was served before the window was on the screen)
#   J2336-P   a press on the Simulation Log window while the Waveforms window is being
#             made, before and after the watch's look: the keyboard stays there
#   J2336-C   the neighbours: the person put the keyboard on the sheet, on the Command
#             window, on the Simulation Log window while the run went on (it stays
#             there); a run of some seconds; a run that fails; a later run from the
#             menu and by the key with both windows up
#   J2336-N   no keyboard in xschem when the plot begins (the person is in another
#             program, a `wish` of the row's own): the keyboard ends on the session
#             window whether or not a look of the watch falls inside the making
#
# REGISTERED IN `hcases` AND `dcases`.
# Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_plot_join_keeps_keyboard_2336
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set ::T_SCRATCH plotjoin2336
source [file join $here run_doors_fixture_2122.tcl]

if {[catch {

## ── J2336-A: both arms ────────────────────────────────────────────────────────────
check "J2336-A1 the plot of a finished run asked for a session that is not there raises\
 nothing and begins no watch of the keyboard (with no display too): {raised; a watch\
 going on}" [list [string match RAISED:* [t_ans ase::ui::auto_plot_idle no/such/session]] $::ase::ui::kbdback] {0 0}

if {!$HAVEX} {
  puts "skip: J2336-F and J2336-C need a display (the session window, the Simulation Log window, the Waveforms window and where the keyboard is)"
} else {

t_windows
if {!$HAVEWM} {
  puts "skip: J2336-F and J2336-C need a window manager (it is the window manager that gives a new window the keyboard; AUDIT_WM=openbox)"
} else {

## ── the watch's looks, kept by the row ────────────────────────────────────────────
## ase::ui::kbd_back asks for its next look with `after <ms> <its own call>`. While
## ::j_hold is 1 that call is kept here and no clock gets it; j_look serves it, j_clock
## hands it to the clock again. Every other `after` of the namespace is Tcl's own.
set ::j_hold 0 ; set ::j_held {} ; set ::j_n 0
array set ::j_real {}
proc ::ase::ui::after {args} {
  if {$::j_hold && [llength $args] == 2 && [string is integer -strict [lindex $args 0]]
      && [lindex [lindex $args 1] 0] eq {ase::ui::kbd_back}} {
    set ::j_held [lindex $args 1]
    return j_look#[incr ::j_n]
  }
  if {[lindex $args 0] eq {cancel} && [string match j_look#* [lindex $args 1]]} {
    set id [lindex $args 1]
    if {$id eq "j_look#$::j_n"} { set ::j_held {} }
    if {[info exists ::j_real($id)]} { ::after cancel $::j_real($id) }
    return {}
  }
  return [uplevel 1 [linsert $args 0 ::after]]
}
proc j_look {} {
  set s $::j_held ; set ::j_held {}
  if {$s eq {}} { return 0 }
  uplevel #0 $s
  return 1
}
proc j_clock {} {
  set ::j_hold 0
  set s $::j_held ; set ::j_held {}
  if {$s ne {}} { set ::j_real(j_look#$::j_n) [::after 50 $s] }
}
## what the row finds when the plot begins: the window that holds the keyboard, and
## whether a watch is going on
set ::j_stage {} ; set ::j_obs {}
proc j_at_plot {cmd op} {
  if {$::j_stage ne {armed}} { return }
  lappend ::j_obs [t_kbd_top] $::ase::ui::kbdback
}
trace add execution ::ase::ui::auto_plot_idle enter j_at_plot
## the making of the Waveforms window: once the window has the keyboard (bounded), the
## look that was kept is served, before the plot goes on
## (`::j_inopen`, when a row sets it, is what happens there in place of the look alone)
set ::j_inopen {}
rename ::wviewer::open ::wviewer::j_open_real
proc ::wviewer::open {args} {
  set r [uplevel 1 [linsert $args 0 ::wviewer::j_open_real]]
  if {$::j_stage eq {armed}} {
    set ::j_stage served
    set in [t_until {expr {[t_viewer] ne {} && [t_kbd_top] eq [t_viewer]}} 8000]
    lappend ::j_obs $in
    if {$::j_inopen eq {}} { lappend ::j_obs [j_look] } else { uplevel #0 $::j_inopen }
  }
  return $r
}
## THE SECOND ORDER: the Simulation Log window kept off the screen until the plot is made.
## While ::j_late is 1 the window is taken off again as ase::ui::log_open returns (it was
## never shown); when ase::ui::auto_plot_idle returns it is shown, the row waits (bounded)
## until the window manager has given it the keyboard, and the next kept look is served.
set ::j_late 0
proc j_log_opened {cmd code res op} {
  if {$::j_late == 1} { catch {wm withdraw $::lw} ; set ::j_late 2 }
}
trace add execution ::ase::ui::log_open leave j_log_opened
proc j_plot_made {cmd code res op} {
  if {$::j_late != 2} { return }
  set ::j_late 0
  catch {wm deiconify $::lw}
  lappend ::j_obs [t_until {expr {[winfo ismapped $::lw] && [t_kbd_top] eq $::lw}} 8000] [j_look]
}
trace add execution ::ase::ui::auto_plot_idle leave j_plot_made

## the keyboard on widget `w`, as a click on it leaves it (bounded)
proc j_kbd_on {w} {
  raise [winfo toplevel $w] ; update
  for {set i 0} {$i < 200} {incr i} {
    catch {focus -force $w} ; update
    if {[focus -displayof .] eq $w} { return 1 }
    after 50
  }
  return 0
}
## a real press and release of the left button on `w`, the pointer taken there
proc j_click {w {x {}} {y {}}} {
  if {$x eq {}} { set x [expr {[winfo width $w] / 2}] ; set y [expr {[winfo height $w] / 2}] }
  event generate $w <Motion> -warp 1 -x $x -y $y ; update
  incr ::t_time 400
  event generate $w <Enter> ; update
  event generate $w <ButtonPress-1> -x $x -y $y -time $::t_time ; update
  incr ::t_time 80
  event generate $w <ButtonRelease-1> -x $x -y $y -state 256 -time $::t_time ; update
}
## a person goes to a window while the run is under way: the keyboard on `kw` (the
## window manager's part of a click) and the click itself on `cw`
proc j_person {kw cw {x {}} {y {}}} {
  set on [j_kbd_on $kw]
  j_click $cw $x $y
  t_until [list expr "\[t_kbd_top\] eq {[winfo toplevel $kw]}"] 4000
  return $on
}
proc j_strip {} { j_click $::gtop.strip.netrun }
## the Simulation Log window closed, as its own close button closes it
proc j_log_closed {} {
  if {[winfo exists $::lw]} { destroy $::lw }
  update
}
## the run ends, its plot is made, the watch is over
proc j_run_over {} {
  set e [t_until {expr {![t_running]}} 90000]
  t_until {expr {[t_viewer] ne {} && [winfo exists [t_viewer]] && [winfo ismapped [t_viewer]]}} 20000
  t_watch_over
  return $e
}
## A FIRST RUN WITH THE ORDER SET BY THE ROW. The Simulation Log window is not up; the
## keyboard is put on `home`; the run is held; `start` starts it; the row waits until
## the window manager has given the log window the keyboard (no look of the watch can
## come: they are kept); `mid` is what the person does then; the run is let go; the
## plot begins (j_at_plot notes the keyboard's window and the watch), the Waveforms
## window gets the keyboard and the kept look is served there (wviewer::open above);
## then the looks go back to the clock and the row waits for the watch's end.
## Answers {the keyboard was on `home`; the log window got it; {the keyboard's window
## when the plot began; a watch going on then; the Waveforms window had the keyboard
## when the look was served; a look was served}; the run ended; the widget that holds
## the keyboard at the end}
## `how` says where the keyboard is when the plot begins: `log` (above: on the log window,
## where the window manager put it), `late` (on `home`: the log window is not on the screen
## yet; it is shown when the plot is made, and the answer's inner list gains {the log window
## got the keyboard then; the next look was served}), `back` (on `home`: the log window got
## it and one look of the watch, served by the row, has put it back; the answer's second
## value is then {the log window got it; it is back on `home`}).
proc j_forced {home start {mid {}} {how log} {inopen {}}} {
  j_log_closed
  set on [j_kbd_on $home]
  t_hold
  set ::j_obs {} ; set ::j_held {} ; set ::j_hold 1 ; set ::j_stage armed ; set ::j_inopen $inopen
  set ::j_late [expr {$how eq {late}}]
  uplevel #0 $start
  if {$how eq {late}} {
    t_until {expr {$::j_late == 2 && [t_running]}} 8000
    t_settle 300
    set up [expr {[winfo exists $::lw] && ![winfo ismapped $::lw] && [focus -displayof .] eq $home}]
  } else {
    set up [t_until {expr {[winfo exists $::lw] && [winfo ismapped $::lw] && [t_kbd_top] eq $::lw}} 8000]
    if {$how eq {back}} {
      j_look
      set up [list $up [t_until [list expr "\[focus -displayof .\] eq {$home}"] 8000]]
    }
  }
  if {$mid ne {}} { uplevel #0 $mid }
  set ended [t_release]
  t_until {expr {$::j_stage eq {served}}} 20000
  set ::j_stage {} ; set ::j_inopen {} ; set ::j_late 0
  j_clock
  t_watch_over
  return [list $on $up $::j_obs $ended [focus -displayof .]]
}
## the pointer taken onto the plot, no click (the keyboard stays where it is)
proc j_onto_plot {} {
  set vcv [t_viewer_cv]
  if {$vcv eq {} || ![winfo exists $vcv]} { return NOVIEWER }
  raise [t_viewer] ; update
  event generate $vcv <Motion> -warp 1 -x [expr {[winfo width $vcv] / 2}] -y [expr {[winfo height $vcv] / 3}]
  update
  t_until [list expr "\[xschem get current_win_path\] eq {$vcv} && \[winfo containing {*}\[winfo pointerxy .\]\] eq {$vcv}"] 8000
  return [list [expr {[winfo containing {*}[winfo pointerxy .]] eq $vcv}] [expr {[xschem get current_win_path] eq $vcv}]]
}
## a key as a hand types it, given to the widget that holds the keyboard; answers it
proc j_key {k {state 0}} {
  set f [focus -displayof .]
  if {$f eq {}} { return NOKEYBOARD }
  t_key $k $state $f
  t_settle 150
  return $f
}
proc j_grid {} { return [wviewer::grid_shown $::gkey] }
## the stand-in simulator fails (no results file), or runs as the fixture made it
proc j_sim {how} {
  if {$how eq {fails}} {
    t_wr [file join $::BIN g2sim] "#!/bin/sh\necho J2336-STUB-FAILED\nexit 3\n" 0755
  } else {
    t_wr [file join $::BIN g2sim] [string map [list @RAW@ $::RAWF @SLOWRUN@ $::SLOWRUN @TALLY@ $::TALLY] $::STUB] 0755
  }
}
## ANOTHER PROGRAM on the same display: a `wish` of the row's own. It takes the keyboard
## when the row says (j_other_takes) and ends when its input closes (j_other_gone, or this
## process gone) or at a deadline of its own.
set ::j_oth {}
proc j_other_up {} {
  set sh [auto_execok wish]
  if {$sh eq {}} { return 0 }
  set up [file join $::BIN j_other.up]
  file delete $up
  set f [t_wr [file join $::BIN j_other.tcl] {
    wm title . J2336-OTHER ; wm geometry . 160x60+40+40
    after 240000 exit
    fileevent stdin readable { if {[gets stdin l] < 0} { exit } ; catch {eval $l} }
    update ; after 200 ; update
    close [open [lindex $argv 0] w]
  }]
  if {[catch {set ::j_oth [open "|[list {*}$sh $f $up] >/dev/null 2>/dev/null" w]}]} { set ::j_oth {} ; return 0 }
  set ok [t_until [list file exists $up] 8000]
  t_settle 200
  if {!$ok} { j_other_gone }
  return $ok
}
## the person goes to the other program: no window of xschem holds the keyboard (bounded)
proc j_other_takes {} {
  if {[catch {puts $::j_oth {raise . ; focus -force . ; update} ; flush $::j_oth}]} { return 0 }
  set out [t_until {expr {[focus -displayof .] eq {}}} 8000]
  t_settle 200
  return [expr {$out && [focus -displayof .] eq {}}]
}
proc j_other_gone {} {
  catch {close $::j_oth}
  set ::j_oth {}
}

## ── J2336-F: the fault's order, forced ────────────────────────────────────────────
set f1 [j_forced $gtop j_strip]
check "J2336-F1 THE USER'S ROAD WITH THE ORDER FORCED: the keyboard on the session window, the\
 Simulation Log window not up, a click on the strip's N&>; the run ends while the keyboard\
 is still on the log window, where the window manager put it, and the run-start watch looks\
 while the new Waveforms window has it: the keyboard ends on the session window's toplevel,\
 where it was (before: on the Simulation Log window, for good): {the keyboard there before;\
 the log window got it; {its window when the plot began; a watch going on; the Waveforms\
 window had it when the look was served; a look was served}; the run ended; where the\
 keyboard is at the end}" $f1 [list 1 1 [list $lw 1 1 1] 1 $gtop]
set at [j_onto_plot]
set g0 [j_grid]
set w1 [j_key g 4]
set g1 [j_grid]
set w2 [j_key g 4]
set g2 [j_grid]
check "J2336-F2 ONE KEY FURTHER ON: the pointer taken onto the plot, nothing clicked, Ctrl-G\
 typed twice: the key goes to the session window, which holds the keyboard, and the grid of\
 the Waveforms window is switched and switched back (before: the key went to the Simulation\
 Log window and nothing happened): {the pointer over the plot, the viewer's context current;\
 the key went to the session window; the grid changed; and is back}" \
  [list $at [expr {$w1 eq $gtop && $w2 eq $gtop}] [expr {$g1 != $g0}] [expr {$g2 == $g0}]] {{1 1} 1 1 1}
t_sheet_front
set f3 [j_forced $cv t_runkey]
check "J2336-F3 THE SAME ORDER BY THE RUN KEY: the keyboard on the sheet, the Simulation Log\
 window not up, Ctrl+Alt+Shift+R: the keyboard ends on the sheet's canvas (before: on the\
 Simulation Log window): {as F1}" $f3 [list 1 1 [list $lw 1 1 1] 1 $cv]

## ── J2336-L: the Simulation Log window is shown after the plot is made ────────────
set l1 [j_forced $gtop j_strip {} late]
check "J2336-L1 THE SECOND ORDER: the keyboard on the session window, a click on the strip's N&>,\
 the run ends and its plot begins BEFORE the Simulation Log window is on the screen (the\
 keyboard still on the session window, the run-start watch going on); the watch's look comes\
 while the Waveforms window has the keyboard; the log window is shown when the plot is made\
 and the window manager gives it the keyboard then: the keyboard ends on the session window's\
 toplevel (before: on the Simulation Log window, which the watch begun after the plot did\
 not know): {the keyboard there before; the log window made and not on the screen, the\
 keyboard still there; {the keyboard's window when the plot began; a watch going on; the\
 Waveforms window had it when the look was served; a look was served; the log window got\
 the keyboard when it was shown; the next look was served}; the run ended; where the\
 keyboard is at the end}" $l1 [list 1 1 [list $gtop 1 1 1 1 1] 1 $gtop]

## ── J2336-P: a press on the Simulation Log window while the plot's window is made ──
set p1 [j_forced $gtop j_strip {} log {lappend ::j_obs [j_look] [j_person $::lw $::lw.t]}]
check "J2336-P1 WHERE A PERSON PUT THE KEYBOARD IT STAYS: the first order (the plot begins with\
 the keyboard on the log window, where the window manager put it); while the Waveforms window\
 is being made the watch's look is served and THEN the person presses the left button in the\
 Simulation Log window's text: after the plot the keyboard is on the Simulation Log window\
 (the press counts for the watch that goes on after the plot): {the keyboard on the session\
 window before; the log window got it; {the keyboard's window when the plot began; a watch\
 going on; the Waveforms window had it; the look was served; the press put the keyboard on\
 the log window}; the run ended; the window that holds the keyboard at the end}" \
  [lreplace $p1 4 4 [winfo toplevel [lindex $p1 4]]] [list 1 1 [list $lw 1 1 1 1] 1 $lw]
set p2 [j_forced $gtop j_strip {} log {lappend ::j_obs [j_person $::lw $::lw.t] [j_look]}]
check "J2336-P2 ...and the press FIRST, the watch's look after it: the keyboard is on the\
 Simulation Log window after the plot: {as P1, the press before the look}" \
  [lreplace $p2 4 4 [winfo toplevel [lindex $p2 4]]] [list 1 1 [list $lw 1 1 1 1] 1 $lw]
set p3 [j_forced $gtop j_strip {} back {lappend ::j_obs [j_person $::lw $::lw.t] [j_look]}]
check "J2336-P3 ...and when the plot began with the keyboard already BACK on the session window\
 (the watch had looked once): the same press while the Waveforms window is being made keeps\
 the keyboard on the Simulation Log window, as before this issue: {the keyboard on the\
 session window before; {the log window got it; a look put it back}; {the keyboard's window\
 when the plot began; a watch going on; the Waveforms window had it; the press put the\
 keyboard on the log window; the look was served}; the run ended; the window that holds the\
 keyboard at the end}" \
  [lreplace $p3 4 4 [winfo toplevel [lindex $p3 4]]] [list 1 {1 1} [list $gtop 1 1 1 1] 1 $lw]

## ── J2336-C: the person went to a window while the run was under way ──────────────
set c1 [j_forced $gtop j_strip [list j_person $cv $cv 12 12]]
check "J2336-C1 A THIRD WINDOW KEEPS THE KEYBOARD: the same first run, and while it is under\
 way a click on the sheet (the keyboard on the sheet's canvas): after the plot the keyboard\
 is on the sheet's canvas, where the person put it: {the keyboard on the session window\
 before; the log window got it; {the keyboard's window when the plot began; a watch going on;\
 the Waveforms window had it when the look was served; a look was served}; the run ended;\
 where the keyboard is at the end}" $c1 [list 1 1 [list $main 1 1 1] 1 $cv]
set c2 [j_forced $gtop j_strip [list j_person .ciw.c.e .ciw.c.e]]
check "J2336-C2 ...and a click in the Command window's entry: the keyboard stays in the Command\
 window: {as C1}" [lreplace $c2 4 4 [winfo toplevel [lindex $c2 4]]] [list 1 1 [list .ciw 1 1 1] 1 .ciw]
set c3 [j_forced $gtop j_strip [list j_person $lw $lw.t]]
check "J2336-C3 THE PERSON CLICKED THE SIMULATION LOG WINDOW while the run was under way (the\
 window's own record of a button pressed in it tells that from the window manager's\
 hand-over): the keyboard stays on the Simulation Log window: {as C1}" \
  [lreplace $c3 4 4 [winfo toplevel [lindex $c3 4]]] [list 1 1 [list $lw 1 1 1] 1 $lw]

## ── a run of some seconds: the watch is long over when the plot comes ─────────────
j_log_closed
set on [j_kbd_on $gtop]
t_hold
j_strip
t_settle 2500
set mid [list [t_running] $::ase::ui::kbdback [expr {[focus -displayof .] eq $gtop}]]
t_release
set ended [j_run_over]
check "J2336-C4 A RUN OF SOME SECONDS, the Simulation Log window made anew: the keyboard is on\
 the session window while the run goes on and after its plot: {the keyboard there before;\
 {running; a watch going on; the keyboard on the session window} 2.5 s into the run; the run\
 ended; the keyboard on the session window at the end}" \
  [list $on $mid $ended [expr {[focus -displayof .] eq $gtop}]] {1 {1 0 1} 1 1}

## ── a run that fails: no plot ─────────────────────────────────────────────────────
j_log_closed
set on [j_kbd_on $gtop]
j_sim fails
j_strip
set ended [t_until {expr {![t_running]}} 90000]
t_watch_over
set kb [focus -displayof .]
j_sim runs
check "J2336-C5 A RUN THAT FAILS (no plot), the Simulation Log window made anew: the keyboard is\
 on the session window after it: {the keyboard there before; the run ended; the keyboard on\
 the session window}" [list $on $ended [expr {$kb eq $gtop}]] {1 1 1}

## ── a later run, the Simulation Log window and the Waveforms window up ────────────
set on [j_kbd_on $gtop]
set mi -1
for {set i 0} {$i <= [$gtop.mb.sim index end]} {incr i} {
  if {[$gtop.mb.sim type $i] eq {command} && [$gtop.mb.sim entrycget $i -label] eq [ase::ui::lbl_netlist_and_run]} { set mi $i }
}
set up [list [winfo ismapped $lw] [winfo ismapped [t_viewer]]]
if {$mi >= 0} { $gtop.mb.sim invoke $mi }
set ended [j_run_over]
check "J2336-C6 A LATER RUN FROM THE MENU (Simulation > Netlist and Run), both windows up: the\
 keyboard is on the session window after it: {the keyboard there before; the entry found;\
 {the log window up; the Waveforms window up}; the run ended; the keyboard on the session\
 window}" [list $on [expr {$mi >= 0}] $up $ended [expr {[focus -displayof .] eq $gtop}]] {1 1 {1 1} 1 1}
set on [t_sheet_front]
t_runkey
set ended [j_run_over]
check "J2336-C7 A LATER RUN BY THE RUN KEY, the keyboard on the sheet, both windows up: the\
 keyboard is on the sheet after it: {the keyboard on the sheet before; the run ended; the\
 keyboard on the sheet}" [list $on $ended [t_on_sheet]] {1 1 1}

## ── J2336-N: no keyboard in xschem when the plot begins ───────────────────────────
if {![j_other_up]} {
  puts "skip: J2336-N1 needs a `wish` to stand for another program on the display"
} else {
  set n1 [j_forced $gtop j_strip {lappend ::j_obs [j_other_takes]}]
  j_other_gone
  check "J2336-N1 THE PERSON IS IN ANOTHER PROGRAM WHEN THE PLOT BEGINS: a first run from the\
 strip's N&>, the Simulation Log window made anew; while the run is under way another program\
 takes the keyboard (no window of xschem holds it); the Waveforms window takes the keyboard as\
 it comes forward and the run-start watch looks while it has it: the keyboard ends on the\
 session window, where it was at the run's start, as it does when no look falls inside the\
 making (before: on the Waveforms window when a look fell there, on the session window when\
 none did): {the keyboard on the session window before; the log window got it; {the other\
 program took it; no window of xschem had it when the plot began; a watch going on; the\
 Waveforms window had it when the look was served; a look was served}; the run ended; where\
 the keyboard is at the end}" $n1 [list 1 1 [list 1 {} 1 1 1] 1 $gtop]
}
check "J2336-C8 no background error in all of it" $::BG {}

}
}
} err]} {
  puts "FATAL-ERR: $err"
  catch {puts $::errorInfo}
  incr fail
}
catch {file delete $SLOWRUN}
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
  exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
