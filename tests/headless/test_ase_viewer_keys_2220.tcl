# Issue 2220 (item NA of the twelfth round's second batch): AFTER A RUN STARTED IN THE
# ASE-L WINDOW, A KEY OF THE WAVEFORMS WINDOW ANSWERS WITH THE POINTER ON THE PLOT AND
# NOTHING CLICKED.
#
# What a designer saw: the strip's `N&>` (or Simulation > Netlist and Run) in the ASE-L
# session window, the run ends, its plot is in the Waveforms window. The keyboard is on
# the session window, where it was (issues 2121 and 2122). The pointer taken onto the plot
# and a key of the viewer typed with no click (Alt-Shift-D, u, Ctrl-G ...): the key went
# to the session window, where it means nothing; no strip changed and nothing was said.
# Now the session window's toplevel carries the binding tag every schematic canvas
# carries (ase::ui::viewer_keys -> wviewer::key_door_attach): such a key is the viewer's
# while the pointer rests in the viewer's window. The keyboard is not moved.
#
#   NA2220-A   both arms: the two lines of the source, and the command with no window
#   NA2220-K   a display: the tag is the toplevel's own; after the run that brings the
#              Waveforms window up and after a later run, the keyboard on the session
#              window and the pointer on the plot: Ctrl-G, Alt-Shift-D and u answer in
#              the viewer; the keyboard and the windows stay
#   NA2220-N   the neighbours: the pointer NOT in the viewer (the key is nobody's, as
#              before); the keyboard in the Temp entry (the character goes into the
#              entry) and in a pane (as before: not handed on)
#
# REGISTERED IN `hcases` AND `dcases`.
# Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_ase_viewer_keys_2220
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set ::T_SCRATCH aseviewerkeys2220
source [file join $here run_doors_fixture_2122.tcl]

proc k_slurp {f} { set fd [::open $f r] ; set t [read $fd] ; ::close $fd ; return $t }
proc k_body {src name} {
  set i [string first "\nproc $name " $src]
  if {$i < 0} { return {} }
  set j [string first "\nproc " $src [expr {$i + 5}]]
  return [string range $src $i [expr {$j < 0 ? [string length $src] : $j}]]
}

if {[catch {

## ── NA2220-A: both arms ───────────────────────────────────────────────────────────
set asrc [k_slurp [file join $repo src ase_window.tcl]]
check "NA2220-A1 the session window is given the viewer's key door when it is built\
 (ase::ui::build calls ase::ui::viewer_keys for its toplevel, caught), and the door is the\
 schematic canvas's own (wviewer::key_door_attach): {the call in build; the attach in\
 viewer_keys}" \
  [list [regexp -all -line {^\s*catch \{ase::ui::viewer_keys \$top\}$} [k_body $asrc ase::ui::build]] \
        [regexp -all -line {^\s*return \[wviewer::key_door_attach \$top\]$} [k_body $asrc ase::ui::viewer_keys]]] {1 1}
check "NA2220-A2 asked for a window that is not there, the command answers 0 and raises\
 nothing (with no display too)" [t_ans ase::ui::viewer_keys .no.such.window] 0

if {!$HAVEX} {
  puts "skip: NA2220-K and NA2220-N need a display (the session window, the Waveforms window and real keys)"
} else {

t_windows
## this suite works out no click from a zoom; the pointer's places are asked of the
## windows themselves
set tag [wviewer::key_door_tag]
check "NA2220-K1 the session window's TOPLEVEL carries the door's tag first in its tag list,\
 and no widget inside it carries it (the Temp entry, the Outputs pane, the strip's N&>):\
 a key typed into one of them is not asked of the door" \
  [list [lindex [bindtags $gtop] 0] \
        [expr {$tag in [bindtags $gtop.tb.temp]}] [expr {$tag in [bindtags $gtop.body.outs.tv]}] \
        [expr {$tag in [bindtags $gtop.strip.netrun]}]] [list $tag 0 0 0]

## the keyboard on the session window, as a click on it leaves it (bounded)
proc k_on_session {} {
  global gtop
  raise $gtop ; update
  for {set i 0} {$i < 200} {incr i} {
    catch {focus -force $gtop} ; update
    if {[focus -displayof .] eq $gtop} { return 1 }
    after 50
  }
  return 0
}
## a real click on a button of the session window's strip, the pointer on it
proc k_strip {sfx} {
  global gtop
  set b $gtop.strip.$sfx
  set x [expr {[winfo width $b] / 2}] ; set y [expr {[winfo height $b] / 2}]
  event generate $b <Motion> -warp 1 -x $x -y $y ; update
  incr ::t_time 400
  event generate $b <Enter> ; update
  event generate $b <ButtonPress-1> -x $x -y $y -time $::t_time ; update
  incr ::t_time 80
  event generate $b <ButtonRelease-1> -x $x -y $y -state 256 -time $::t_time ; update
}
## the run ends, its plot is made, the product's watch of issue 2121 is over
proc k_run_over {} {
  t_until {t_running} 5000
  set e [t_until {expr {![t_running]}} 90000]
  t_until {expr {[t_viewer] ne {} && [winfo exists [t_viewer]] && [winfo ismapped [t_viewer]]}} 20000
  t_watch_over
  return $e
}
## the pointer taken onto the plot of the Waveforms window, no click; 1 when the pointer
## is over the plot and the viewer's context is the current one
proc k_onto_plot {} {
  set vcv [t_viewer_cv]
  if {$vcv eq {} || ![winfo exists $vcv]} { return NOVIEWER }
  ## (a window raised is not a window clicked: the keyboard stays where it is)
  raise [t_viewer] ; update
  event generate $vcv <Motion> -warp 1 -x [expr {[winfo width $vcv] / 2}] -y [expr {[winfo height $vcv] / 3}]
  update
  t_until [list expr "\[xschem get current_win_path\] eq {$vcv} && \[winfo containing {*}\[winfo pointerxy .\]\] eq {$vcv}"] 8000
  return [list [expr {[winfo containing {*}[winfo pointerxy .]] eq $vcv}] [expr {[xschem get current_win_path] eq $vcv}]]
}
## a key as a hand types it, given to the widget that holds the keyboard; answers that widget
proc k_key {k {state 0}} {
  set f [focus -displayof .]
  if {$f eq {}} { return NOKEYBOARD }
  t_key $k $state $f
  t_settle 150
  return $f
}
proc k_grid {} { return [wviewer::grid_shown $::gkey] }
proc k_word {} {
  set t {}
  catch {set t [[t_viewer].wvstatus.l cget -text]}
  return [expr {[string first {Keep Selected Only: click a waveform first} $t] >= 0}]
}
proc k_nstrips {} { return [llength [dict get [wviewer::layout_for $::gkey] graphs]] }

## ── NA2220-K: the run that brings the Waveforms window up ─────────────────────────
set on0 [k_on_session]
k_strip netrun
set ended [k_run_over]
set kb1 [focus -displayof .]
set there [expr {[t_viewer] ne {} && [winfo exists [t_viewer]]}]
check "NA2220-K2 THE USER'S ROAD: the keyboard on the session window, a click on the strip's\
 N&>, the run ends and brings the Waveforms window up: the keyboard is on the session\
 window's toplevel, where it was (issues 2121 and 2122; what the door stands on):\
 {the keyboard there before; the run ended; the Waveforms window is up; the keyboard on\
 the toplevel after}" [list $on0 $ended $there [expr {$kb1 eq $gtop}]] {1 1 1 1}
set at [k_onto_plot]
set g0 [k_grid]
set stack0 [wm stackorder .]
set w1 [k_key g 4]
set g1 [k_grid]
set w2 [k_key g 4]
set g2 [k_grid]
check "NA2220-K3 the pointer taken onto the plot, NOTHING CLICKED, Ctrl-G typed (the key goes\
 to the session window, which holds the keyboard): the grid of the Waveforms window is\
 switched, and switched back by the second press (before: the key did nothing):\
 {the pointer over the plot, the viewer's context current; the key went to the session\
 window; the grid changed; and is back}" \
  [list $at [expr {$w1 eq $gtop && $w2 eq $gtop}] [expr {$g1 != $g0}] [expr {$g2 == $g0}]] {{1 1} 1 1 1}
set w3 [k_key D 9]
check "NA2220-K4 ...Alt-Shift-D with no waveform selected: the viewer's status line says its\
 sentence (before: nothing was said anywhere)" [list [expr {$w3 eq $gtop}] [k_word]] {1 1}
set n0 [k_nstrips]
wviewer::add_graph $gkey ; update
set n1 [k_nstrips]
k_onto_plot
set w4 [k_key u 0]
set n2 [k_nstrips]
check "NA2220-K5 ...u takes back the last step of the Waveforms window (a strip added by the\
 menu's command is gone again): {strips before; with the strip added; after u}" \
  [list [expr {$w4 eq $gtop}] [expr {$n1 == $n0 + 1}] [expr {$n2 == $n0}]] {1 1 1}
check "NA2220-K6 THE KEY IS HANDED ON, NOTHING IS MOVED: after those keys the keyboard is\
 still on the session window's toplevel and the windows stand in the order they stood in" \
  [list [expr {[focus -displayof .] eq $gtop}] [expr {[wm stackorder .] eq $stack0}]] {1 1}

## ── a later run, the Waveforms window there: Simulation > Netlist and Run ──────────
set on1 [k_on_session]
set mi -1
for {set i 0} {$i <= [$gtop.mb.sim index end]} {incr i} {
  if {[$gtop.mb.sim type $i] eq {command} && [$gtop.mb.sim entrycget $i -label] eq [ase::ui::lbl_netlist_and_run]} { set mi $i }
}
if {$mi >= 0} { $gtop.mb.sim invoke $mi }
set ended [k_run_over]
set kb2 [focus -displayof .]
set at [k_onto_plot]
set g0 [k_grid]
set w1 [k_key g 4]
set g1 [k_grid]
k_key g 4
check "NA2220-K7 A LATER RUN, the Waveforms window there, started with Simulation > Netlist and\
 Run of the session window: the keyboard is on the session window after it, and Ctrl-G\
 typed with the pointer on the plot switches the viewer's grid: {the entry found; the run\
 ended; the keyboard on the toplevel; the pointer and the context; the key went there;\
 the grid changed}" \
  [list [expr {$mi >= 0}] $ended [expr {$kb2 eq $gtop}] $at [expr {$w1 eq $gtop}] [expr {$g1 != $g0}]] {1 1 1 {1 1} 1 1}

## ── a key the viewer has no use for goes on to the session window (the second
## repair pass). The door stopped EVERY key typed on the session window's frame
## while the pointer rested in the Waveforms window: Tab no longer moved the
## keyboard into the window's fields and F10 no longer reached its menu bar.
k_on_session
set at [k_onto_plot]
set g0 [k_grid]
set n0 [k_nstrips]
set ::k_f10 0
bind $gtop <KeyPress-F10> {incr ::k_f10 ; break}
set w1 [k_key F10 0]
bind $gtop <KeyPress-F10> {}
check "NA2220-K8 the keyboard on the session window's frame, the pointer over the plot, F10 (the\
 menu bar's key; the viewer binds nothing to it): THE KEY REACHES THE SESSION WINDOW'S OWN\
 BINDINGS (counted by a binding put on the window's path for this row, which stops it there:\
 a posted menu is not driven off screen), and the viewer is as it was (handed back: the\
 door stopped the key, the count stayed 0): {the pointer and the context; the key went to\
 the session window; presses that reached its bindings; the grid and the strips as they\
 were}" \
  [list $at [expr {$w1 eq $gtop}] $::k_f10 [expr {[k_grid] == $g0 && [k_nstrips] == $n0}]] {{1 1} 1 1 1}
k_on_session
set at [k_onto_plot]
set w1 [k_key Tab 0]
set kb [focus -displayof .]
check "NA2220-K9 ...and Tab: the keyboard goes into the session window's first field, the Temp\
 entry, as before this issue (handed back: nothing happened, the keyboard stayed on the\
 frame): {the pointer and the context; the key went to the session window; where the\
 keyboard is after it}" \
  [list $at [expr {$w1 eq $gtop}] [expr {$kb eq "$gtop.tb.temp"}]] {{1 1} 1 1}
## (Tab selects the text of the field it enters; left so, the next letter typed
## there would replace it)
catch {$gtop.tb.temp selection clear}
k_on_session
set at [k_onto_plot]
set g0 [k_grid]
set w1 [k_key g 4]
set g1 [k_grid]
set kb [focus -displayof .]
k_key g 4
check "NA2220-K10 ...and a key the viewer DOES take is still stopped there and moves nothing:\
 Ctrl-G after those two switches the viewer's grid and the keyboard is still on the\
 session window's frame: {the key went to the session window; the grid changed; the\
 keyboard}" [list [expr {$w1 eq $gtop}] [expr {$g1 != $g0}] [expr {$kb eq $gtop}]] {1 1 1}

## ── NA2220-N: the neighbours ──────────────────────────────────────────────────────
## the pointer on the session window itself: the key is not the viewer's
k_on_session
event generate $gtop.status.stat <Motion> -warp 1 -x 5 -y 5 ; update ; t_settle 200
set g0 [k_grid]
k_key g 4
check "NA2220-N1 THE POINTER NOT IN THE WAVEFORMS WINDOW (on the session window's status bar),\
 the keyboard on the session window, Ctrl-G: the viewer's grid is as it was (the key is\
 handed on only to a viewer under the pointer)" [expr {[k_grid] == $g0}] 1
## the keyboard in a field: the character stays in the field
set e $gtop.tb.temp
set had [$e get]
for {set i 0} {$i < 200} {incr i} { catch {focus -force $e} ; update ; if {[focus -displayof .] eq $e} { break } ; after 50 }
$e icursor end
set at [k_onto_plot]
set g0 [k_grid]
set w1 [k_key g 0]
set got1 [$e get]
set w2 [k_key g 4]
set g2 [k_grid]
$e delete 0 end ; $e insert 0 $had
check "NA2220-N2 THE KEYBOARD IN THE Temp ENTRY, the pointer on the plot: the letter g goes\
 into the entry, and Ctrl-G typed there does not switch the viewer's grid (a key typed\
 into a field of the session window stays there, whatever is under the pointer):\
 {the pointer and the context; the keys went to the entry; what the entry held after the\
 letter; the grid as it was}" \
  [list $at [expr {$w1 eq $e && $w2 eq $e}] [expr {$got1 eq "${had}g"}] [expr {$g2 == $g0}]] {{1 1} 1 1 1}
## the keyboard in a pane: not handed on (the narrow build; issue 2220, Open 1)
set tv $gtop.body.outs.tv
for {set i 0} {$i < 200} {incr i} { catch {focus -force $tv} ; update ; if {[focus -displayof .] eq $tv} { break } ; after 50 }
set at [k_onto_plot]
set g0 [k_grid]
set w1 [k_key g 4]
check "NA2220-N3 THE KEYBOARD IN THE OUTPUTS PANE (a row clicked before the run leaves it\
 there), the pointer on the plot, Ctrl-G: the key stays with the pane, the viewer's grid is\
 as it was (as before this issue: only the toplevel hands a key on)" \
  [list $at [expr {$w1 eq $tv}] [expr {[k_grid] == $g0}]] {{1 1} 1 1}
k_on_session
check "NA2220-N4 no background error in all of it" $::BG {}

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
