## Issue 2068 -- the run key's two other refusals bring the Command window forward the
## new way.
##
## The run key (Ctrl+Alt+Shift+R, or Tools > Netlist and Run (ASE-L) of a schematic
## window) is refused in two more ways than issue 2013's:
##   * while a run of the session is under way (`ase: a simulation is already running
##     for ...`): the Command window came forward the older way (ase::run_ciw_raise),
##     which maps it a second time whenever the window manager restacks a moment later,
##     and the second map gives it the keyboard: the next key meant for the sheet then
##     lands in the Command window;
##   * while the editor is in the middle of something (`ase: the editor is busy;
##     Netlist and Run was not started. Press the key again.`): said in the Command
##     window alone, and nothing was brought forward.
## Both now bring the Command window in front of the sheet the way issue 2013 built
## (ase::ui::ciw_front: a plain raise with a short wait, and the keyboard given back
## where the second map is still needed), and so does every other door of the session
## window that brought it forward the older way.
##
## RED FIRST, on the code before the repair (this suite run with a copy of that source
## folder, XSCHEM_SHAREDIR): G1 (no such proc), D1 (the doors named the older raise),
## R1 R2 (the keyboard on the Command window after the key during a run: of ten presses
## one was answered), R3 (a Command window the user closed), R4 (the plain raise stood
## in for as ignored: the keyboard was left on the Command window), R5 (the session's
## entries during a run: the keyboard went to the Command window), B1 B1m B3
## (the editor busy: the Command window stayed under the sheet). B1c (the cure the
## sentence names) and B2 (a box that holds the pointer and the keys) are guards.
## R6 (a box of the session that asks, standing where the Command window is, is put
## back above it) is red on the first cut of this issue too (that source folder kept:
## the box was left under the Command window).
## Rows J (the join of the tenth round: this issue and issue 2069 where they meet issues
## 2078 to 2081, the tab in front): J1 to J6 are guards, green on the merged code and seen
## red with stand-ins (a raise that gives the keyboard to the box it puts back above: J1 to
## J4, the Return typed then ran the box's command; an answer for a sheet with no session
## that goes to the first tab: J5; an end of a run that brings the Command window forward
## with the keyboard: J6). J7 and J8 were red on the merged code: the two menu entries of
## the schematic window that name the window went to the window's FIRST tab.
## R2, B1m, B3 and J1 need a window manager that minimizes a window: without one each
## prints its `skip:` line.
## The rows R* and B* need windows: with no display the suite prints one `skip:` line.

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc t_finish {} {
  global fail npass
  if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
    exit 0
  }
  puts "RESULT: $fail FAILED ($npass passed)"
  exit 1
}

set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
set scratch [test_scratch runkeykbd2068]
catch {test_sim_registry_isolate}
set no_recent_files 1

proc t_ans {args} {
  if {[catch {uplevel #0 $args} r]} { return "RAISED:$r" }
  return $r
}
proc t_wr {path text {perm 0644}} {
  set f [::open $path w] ; puts -nonewline $f $text ; ::close $f
  file attributes $path -permissions $perm
  return $path
}
## wait, with a bound, until `script` answers true (no fixed sleep is a deadline)
proc t_until {script {ms 20000}} {
  set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < $ms} {
    if {![catch {uplevel #0 $script} r] && $r} { return 1 }
    after 20 ; catch {update}
  }
  return 0
}

if {[catch {

## ── A SIMULATOR THAT STANDS IN: it holds for as long as the file `slowrun` is there ──
## (two minutes at most), then writes the canned results file where the deck's `write`
## line says. A deck that is not the bench's (the capability probe's) is not held.
set BIN [file join $scratch bin]
file mkdir $BIN
set RAWF [t_wr [file join $scratch stub.raw] "Title: stand-in\nDate: Sat Sep 13 00:00:00  2026\nPlotname: Operating Point\nFlags: real\nNo. Variables: 1\nNo. Points: 1\nVariables:\n\t0\tv(in)\tvoltage\nValues:\n 0\t1.000000e+00\n\n"]
set SLOWRUN [file join $scratch slowrun]
set STUB {#!/bin/sh
deck=
for a in "$@"; do
  if [ -f "$a" ]; then deck="$a"; fi
done
[ -z "$deck" ] && exit 0
out=`grep -E '^[ 	]*write[ 	]' "$deck" | head -1 | sed -e 's/^[ 	]*write[ 	][ 	]*//' -e 's/[ 	]*$//'`
case "$deck" in */bench_ase.spice)
  n=0
  while [ -f @SLOWRUN@ ] && [ $n -lt 1200 ]; do sleep 0.1; n=`expr $n + 1`; done ;;
esac
if [ -n "$out" ]; then cat @RAW@ > "$out"; fi
echo RK2068-STUB-RAN
exit 0
}
t_wr [file join $BIN rksim] [string map [list @RAW@ $RAWF @SLOWRUN@ $SLOWRUN] $STUB] 0755
catch {ase::sim_register rk2068 [file join $BIN rksim]}
catch {ase::sim_select rk2068}

## ── THE BENCH ─────────────────────────────────────────────────────────────────────
set glib [file join $scratch glib]
file mkdir [file join $glib bench schematic]
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
t_wr [file join $glib bench schematic bench.sch] "$head\nC {devices/vsource} 0 0 0 0 {name=V1 value=1}\nC {devices/lab_pin} 0 -30 0 0 {name=l1 lab=IN}\nC {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}\n"
set f [::open [file join $scratch library.defs] w]
puts $f "DEFINE glib $glib"
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
::close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set SHARED [file join $scratch shared]
file mkdir $SHARED
set ::netlist_dir $SHARED
set ::autosave_backup 1
set SCH [file join $glib bench schematic bench.sch]

library_new_view glib bench ngspice_state1 ngspice_state1
set gpath [xschem cellview_path glib/bench ngspice_state1]
if {$gpath eq {}} { error "fixture: state view did not resolve" }
set gkey [ase::session_key glib bench ngspice_state1]
ase::session_open $gkey [file normalize $gpath]
set GRUN [file join $scratch grun]
file mkdir $GRUN
set st [ase::session_state $gkey]
dict set st rundir $GRUN
dict set st analyses {{type op enabled 1}}
dict set st sim_entry {name rk2068}
dict set st sweep {}
dict set st variables {}
dict set st outputs {}
dict set st measurements {}
ase::session_update $gkey $st
set HAVEX [expr {[info exists ::has_x] && [info commands winfo] ne {}}]
if {$HAVEX} { xschem load -gui $SCH ; update } else { xschem load $SCH }

## ── G1: nothing without a Command window (both arms) ─────────────────────────────
## (a session started with the action log has a Command window from the start: there
## the new way has a window to bring forward and says so)
set haveciw [expr {$HAVEX && [winfo exists .ciw] ? 1 : 0}]
set g1 [list [t_ans ase::ui::ciw_front] [t_ans ase::ui::refusal_ciw_front no-such-session]]
check "G1 the new way raises nothing and answers 1 only where there is a Command window\
 to bring forward: none without a display, none in a session started without one; and\
 for no session nothing is done" $g1 [list $haveciw 0]

## ── D1: no door brings the Command window forward the older way ──────────────────
## (the older raise stays as the second map of the new way, and for a session whose
## window code is not loaded)
set d1 {}
foreach p [lsort [concat [info procs ::ase::ui::*] [info procs ::ase::*]]] {
  if {$p in {::ase::run_ciw_raise ::ase::ui::ciw_front}} { continue }
  if {[regexp {(^|[^:[:alnum:]_])(::)?ase::run_ciw_raise($|[^[:alnum:]_])} [regsub -all -line {^\s*#.*$} [info body $p] {}]]} {
    if {$p eq {::ase::run_refuse} && [string first {ase::ui::ciw_front} [info body $p]] >= 0} { continue }
    lappend d1 $p
  }
}
check "D1 no door calls the older raise by itself: every proc that names it is the new\
 way (ase::ui::ciw_front), or the refusal's own (ase::run_refuse) with the new way\
 asked first" $d1 {}

if {!$HAVEX} {
  puts "skip: R1 R2 R3 R4 R5 R6 B1 B1m B2 B3 J1 J2 J3 J4 J5 J6 J7 J8 the Command window, the sheet and the keyboard on a display (no DISPLAY)"
} else {

ase::open_state glib bench ngspice_state1
update
set gtop [ase::ui::window_for $gkey]
if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
catch {ase::ui::populate $gkey} ; catch {ase::ui::set_status $gkey idle} ; update
if {![winfo exists .ciw.l.t]} { catch {ciw_create} }
update
if {![winfo exists .ciw]} { error "fixture: no Command window" }
catch {wm deiconify .ciw} ; update
t_until {winfo ismapped .ciw} 8000
set cv [xschem get current_win_path]
set main [winfo toplevel $cv]
set WM {}
catch {set WM $::env(AUDIT_WM)}
puts "say: the screen is [winfo screenwidth .]x[winfo screenheight .]; AUDIT_WM is {$WM} (the launcher's default is openbox)"
## the sheet over the Command window, the keyboard on the sheet
proc t_sheet_front {} {
  global cv main
  raise $main ; update
  catch {focus -force $cv} ; update
  t_until [list expr "\[focus -displayof $cv\] eq {$cv}"] 15000
  t_until [list wm stackorder $main isabove .ciw] 15000
  return [wm stackorder $main isabove .ciw]
}
proc t_min {} {
  global gtop
  wm iconify $gtop ; update
  t_until [list expr "\[wm state $gtop\] eq {iconic} && !\[winfo ismapped $gtop\]"] 5000
  return [expr {[wm state $gtop] eq {iconic} && ![winfo ismapped $gtop]}]
}
## how many lines of the Command window hold `what`
proc t_count {what} {
  set n 0
  foreach l [split [.ciw.l.t get 1.0 end] "\n"] { if {[string first $what $l] >= 0} { incr n } }
  return $n
}
## the run key typed on the sheet, nothing clicked and no keyboard asked for: 1 when
## the Command window then shows `what` once more (the press was answered)
proc t_press {what} {
  global cv
  set ::t_c0 [t_count $what]
  event generate $cv <Control-Mod1-Shift-KeyPress-R> ; update
  event generate $cv <Control-Mod1-Shift-KeyRelease-R> ; update
  return [t_until [list expr "\[t_count {$what}\] > \$::t_c0"] 5000]
}
## the keyboard after it, once the product's own watch has ended (bounded); on code
## with no such watch, after the time a window manager takes to give it away
proc t_kbd {} {
  global cv
  if {[info exists ::ase::ui::kbdback] && [llength [info commands ::ase::ui::ciw_front]]} {
    t_until {expr {!$::ase::ui::kbdback}} 6000
    set t0 [clock milliseconds]
    while {[clock milliseconds] - $t0 < 200} { update ; after 20 }
  } else {
    set t0 [clock milliseconds]
    while {[clock milliseconds] - $t0 < 1500} { update ; after 20 }
  }
  return [expr {[focus -displayof $cv] eq $cv}]
}

if {[t_sheet_front] ne {1} || [focus -displayof $cv] ne $cv} {
  puts "skip: R1 R2 R3 R4 R5 R6 B1 B1m B2 B3 J1 J2 J3 J4 J5 J6 J7 J8 the sheet did not come over the Command window with the keyboard on this display"
} else {

## ── A RUN UNDER WAY: Netlist and Run of the session, held by the stand-in ─────────
t_wr $SLOWRUN held
t_ans ase::ui::do_run $gkey
set live [t_until {expr {[ase::ui::run_busy $::gkey] ne {}}} 60000]
puts "say: a run of the session is under way -> $live, status {[$gtop.status.stat cget -text]}"
if {!$live} { error "fixture: the stand-in's run did not start" }
set BUSY {a simulation is already running for}
## (a run that starts brings its own windows forward: the sheet in front again, with
## the keyboard, as the designer who presses the key on it has it)
t_sheet_front

## ── R1: the run key during a run, the session window in view; ten presses ─────────
set ans 0 ; set kbd 0 ; set front 0
for {set i 0} {$i < 10} {incr i} {
  raise $main ; update
  t_until [list wm stackorder $main isabove .ciw] 15000
  if {[t_press $BUSY]} { incr ans }
  if {[t_kbd]} { incr kbd }
  if {[wm stackorder .ciw isabove $main]} { incr front }
}
puts "say: the run key during a run, ten presses, the session window in view -> answered $ans of 10, the keyboard on the sheet after $kbd of 10, the Command window in front after $front of 10; still running [expr {[ase::ui::run_busy $gkey] ne {}}]"
check "R1 a run under way and the run key typed on the sheet ten times, the sheet put\
 over the Command window before each and nothing clicked: every press is refused in\
 the Command window, which is in front of the sheet after every one, and the keyboard\
 is on the sheet after every one; the run goes on" \
  [list $ans $kbd $front [expr {[ase::ui::run_busy $gkey] ne {}}]] {10 10 10 1}

## ── R2: the same with the session window minimized ────────────────────────────────
set min [t_min]
t_sheet_front
set a1 [t_press $BUSY] ; set k1 [t_kbd] ; set f1 [wm stackorder .ciw isabove $main]
raise $main ; update ; t_until [list wm stackorder $main isabove .ciw] 15000
set a2 [t_press $BUSY] ; set k2 [t_kbd] ; set f2 [wm stackorder .ciw isabove $main]
if {!$min} {
  puts "skip: R2 this display has no window manager that minimizes a window"
} else {
check "R2 the same with the session window minimized, the key twice: both refused in the\
 Command window, in front of the sheet, the keyboard on the sheet after each; the\
 session window stays minimized" \
  [list $min $a1 $k1 $f1 $a2 $k2 $f2 [wm state $gtop]] {1 1 1 1 1 1 1 iconic}
}
wm deiconify $gtop ; t_until [list winfo ismapped $gtop] 8000

## ── R3: a Command window the user closed (it opens again; the keyboard is given back) ─
t_sheet_front
wm withdraw .ciw ; update
t_until {expr {![winfo ismapped .ciw]}} 5000
set a1 [t_press $BUSY]
set m1 [t_until {winfo ismapped .ciw} 8000]
set k1 [t_kbd]
set a2 [t_press $BUSY] ; set k2 [t_kbd]
puts "say: the Command window closed, the key during a run -> answered $a1 $a2, on the screen again $m1, keyboard on the sheet after $k1 $k2"
check "R3 the Command window closed by the user, the key during a run: the Command\
 window is on the screen again, in front, and the keyboard is back on the sheet; the\
 key again, nothing clicked: answered, the keyboard on the sheet" \
  [list $a1 $m1 $k1 [wm stackorder .ciw isabove $main] $a2 $k2] {1 1 1 1 1 1}

## ── R4: a display that ignores a plain raise (stood in for) ───────────────────────
t_sheet_front
set had [llength [info commands ::ase::ui::ciw_raise_plain]]
catch {rename ::ase::ui::ciw_raise_plain ::t_real_plain}
proc ::ase::ui::ciw_raise_plain {kw} { return 0 }
set a1 [t_press $BUSY] ; set k1 [t_kbd]
set a2 [t_press $BUSY] ; set k2 [t_kbd]
rename ::ase::ui::ciw_raise_plain {}
catch {rename ::t_real_plain ::ase::ui::ciw_raise_plain}
check "R4 where the plain raise does not show (stood in for), the key during a run: the\
 Command window comes forward by the second map and the keyboard is given back: both\
 presses are answered and the keyboard is on the sheet after each" \
  [list $had $a1 $k1 $a2 $k2 [wm stackorder .ciw isabove $main]] {1 1 1 1 1 1}

## ── R6: a box of the session that asks (Results > Delete…'s) is not left under the
## Command window ────────────────────────────────────────────────────────────────────
## (the box stands where the Command window is; the key refused during the run)
catch {destroy $gtop.confirm}
set bx6 [t_ans ase::ui::confirm $gkey {Delete Results} {Delete 1 saved result?} {set ::t_never 1}]
set r6 [list [expr {$bx6 eq "$gtop.confirm"}]]
if {[winfo exists $gtop.confirm]} {
  t_until [list winfo ismapped $gtop.confirm] 8000
  wm geometry $gtop.confirm +[expr {[winfo rootx .ciw] + 30}]+[expr {[winfo rooty .ciw] + 30}] ; update
  t_until [list expr "abs(\[winfo rootx $gtop.confirm\] - \[winfo rootx .ciw\] - 30) < 30"] 5000
  t_sheet_front
  set a [t_press $BUSY] ; set k [t_kbd]
  lappend r6 $a $k [wm stackorder .ciw isabove $main] [wm stackorder $gtop.confirm isabove .ciw] [winfo exists $gtop.confirm]
  puts "say: a box of the session where the Command window is, the key during a run -> answered $a, keyboard on the sheet $k, Command window above the sheet [wm stackorder .ciw isabove $main], the box above the Command window [wm stackorder $gtop.confirm isabove .ciw]"
}
catch {destroy $gtop.confirm} ; update
check "R6 a box of the session that asks stands where the Command window is, and the run\
 key is refused during a run: the Command window comes in front of the sheet, the box is\
 put back above it (it asks without holding the pointer), the keyboard stays on the sheet" \
  $r6 {1 1 1 1 1 1}

## ── R5: the entries of the session that are refused during a run ─────────────────
## (each pressed in its own window, which has the keyboard: it keeps it; Run Campaign
## is pressed in the Campaign form)
proc t_kbd_top {top} {
  set f [focus -displayof $top]
  return [expr {$f ne {} && [winfo toplevel $f] eq $top}]
}
proc t_win_front {top} {
  raise $top ; update
  catch {focus -force $top} ; update
  return [t_until [list t_kbd_top $top] 15000]
}
proc t_kbd_in {top} {
  if {[info exists ::ase::ui::kbdback] && [llength [info commands ::ase::ui::ciw_front]]} {
    t_until {expr {!$::ase::ui::kbdback}} 6000
    set t0 [clock milliseconds]
    while {[clock milliseconds] - $t0 < 200} { update ; after 20 }
  } else {
    set t0 [clock milliseconds]
    while {[clock milliseconds] - $t0 < 1500} { update ; after 20 }
  }
  return [t_kbd_top $top]
}
catch {ase::ui::campaign_dialog $gkey} ; update
set gw [ase::ui::camp_win $gkey]
if {$gw eq {}} { error "fixture: no Campaign form" }
t_until [list winfo ismapped $gw] 8000
set r5 {}
foreach {door what top} [list \
    [list ase::ui::do_run $gkey] $BUSY $gtop \
    [list ase::ui::do_netlist_recreate $gkey] {so no netlist can be written now} $gtop \
    [list ase::ui::camp_run $gkey] {so the campaign starts nothing now} $gw] {
  t_sheet_front
  set had [t_win_front $top]
  set c0 [t_count $what]
  t_ans {*}$door ; update
  lappend r5 [list $had [expr {[t_count $what] > $c0}] [t_kbd_in $top] [wm stackorder .ciw isabove $main]]
}
catch {ase::ui::camp_cancel $gkey} ; update
puts "say: Netlist and Run, Netlist > Recreate (session window) and Run Campaign (Campaign form) asked during a run -> {keyboard in that window before, said, keyboard still there, Command window above the sheet}: $r5; still running [expr {[ase::ui::run_busy $gkey] ne {}}]"
check "R5 Netlist and Run and Netlist > Recreate asked in the session window, and Run\
 Campaign in the Campaign form, while a run is under way: each is refused in the Command\
 window, which comes above the sheet, and the keyboard stays in the window that was\
 pressed in; the run goes on" \
  [list $r5 [expr {[ase::ui::run_busy $gkey] ne {}}]] {{{1 1 1 1} {1 1 1 1} {1 1 1 1}} 1}

## the run ends
catch {file delete $SLOWRUN}
set ended [t_until {expr {[ase::ui::run_busy $::gkey] eq {}}} 90000]
update
puts "say: the run ended -> $ended, status {[$gtop.status.stat cget -text]}"

## ── B1: the editor busy, Tools > Netlist and Run (ASE-L) of the schematic window ───
## (the editor is put into that state as a designer can in the Command window; the key
## itself is not taken by a busy editor, the menu entry is)
set EB {the editor is busy; Netlist and Run was not started. Press the key again.}
proc t_busy_press {} {
  global cv EB
  set c0 [t_count $EB]
  set sem0 [xschem get semaphore]
  xschem set semaphore [expr {$sem0 + 1}]
  ase::ui::run_for_current $cv
  set ok [t_until [list expr "\[t_count {$EB}\] > $c0"] 8000]
  update
  xschem set semaphore $sem0
  return [list $sem0 $ok [expr {[t_count $EB] - $c0}]]
}
t_sheet_front
t_until [list wm stackorder $main isabove $gtop] 15000
set b1 [t_busy_press]
set k1 [t_kbd]
puts "say: the editor busy, the session window in view -> {$b1}, the Command window above the sheet [wm stackorder .ciw isabove $main], keyboard on the sheet $k1"
check "B1 the editor busy and Netlist and Run asked from the schematic window, the\
 session window in view: the sentence is said once, the Command window comes in front\
 of the sheet, the keyboard stays on the sheet, and nothing was started" \
  [list $b1 [wm stackorder .ciw isabove $main] $k1 [expr {[ase::ui::run_busy $gkey] eq {}}]] {{0 1 1} 1 1 1}
## the cure as written: the editor idle again, the key pressed again: the run starts
set RUNS {simulation finished}
set c0 [t_count $RUNS]
event generate $cv <Control-Mod1-Shift-KeyPress-R> ; update
event generate $cv <Control-Mod1-Shift-KeyRelease-R> ; update
set again [t_until [list expr "\[t_count {$RUNS}\] > $c0 || \[ase::ui::run_busy \$::gkey\] ne {}"] 30000]
t_until {expr {[ase::ui::run_busy $::gkey] eq {}}} 90000
update
check "B1c the cure as the sentence names it (the editor idle again, the key pressed\
 again with nothing clicked): the key is taken and the run starts" $again 1

## ── B1m: the same with the session window minimized ───────────────────────────────
set min [t_min]
t_sheet_front
set b1m [t_busy_press]
set k1 [t_kbd]
if {!$min} {
  puts "skip: B1m this display has no window manager that minimizes a window"
} else {
check "B1m the same with the session window minimized: said once, the Command window in\
 front of the sheet, the keyboard on the sheet, the session window still minimized" \
  [list $min $b1m [wm stackorder .ciw isabove $main] $k1 [wm state $gtop]] {1 {0 1 1} 1 1 iconic}
}

## ── B2: a box that holds the pointer and the keys is not covered ──────────────────
t_sheet_front
toplevel .t_asks ; wm geometry .t_asks 300x120+40+40
label .t_asks.l -text {a box that asks} ; pack .t_asks.l
update ; t_until {winfo ismapped .t_asks} 8000
raise .t_asks ; update
grab set .t_asks ; update
set ciw0 [wm stackorder .ciw isabove $main]
set b2 [t_busy_press]
set w [list $ciw0 $b2 [wm stackorder .ciw isabove $main] [wm stackorder .t_asks isabove .ciw]]
grab release .t_asks ; destroy .t_asks ; update
check "B2 while a box holds the pointer and the keys the sentence is said and the\
 Command window stays where it is, under the sheet and under the box" $w {0 {0 1 1} 0 1}

## ── B3: the box of a close that asks without holding them stays above ─────────────
t_sheet_front
set bx [ase::ui::runquit_win]
toplevel $bx ; wm geometry $bx 300x120+60+60
label $bx.l -text {a simulation is running (stand-in)} ; pack $bx.l
update ; t_until [list winfo ismapped $bx] 8000
raise $bx ; update
set b3 [t_busy_press]
set w [list $b3 [wm stackorder .ciw isabove $main] [wm stackorder $bx isabove .ciw] [wm state $gtop]]
destroy $bx ; update
if {!$min} {
  puts "skip: B3 this display has no window manager that minimizes a window (the row is driven with the session window minimized)"
} else {
check "B3 with the box `A simulation is running` up (it holds nothing): the Command\
 window comes in front of the sheet and the box stays above it" $w {{0 1 1} 1 1 iconic}
}
wm deiconify $gtop ; t_until [list winfo ismapped $gtop] 8000

## ══ J: WHERE THIS ISSUE AND ISSUE 2069 MEET ISSUES 2078 TO 2081 (the join J_UR of the
## tenth round) ═══════════════════════════════════════════════════════════════════════
## The new way (ase::ui::ciw_front) puts a session's question box back above the Command
## window. The box starts with the keyboard on its `OK` (`Delete`, `Overwrite`), so what
## must hold after every refusal of the key is: the keyboard is on the sheet and NOT in
## the box, and a Return typed then answers nothing. Issues 2078 to 2081 take the busy
## mark off the window that got the key, paint the status label from the record of the
## tab in front and leave the tab in view at a run's end: with two tabs the key in the
## other tab leaves both tabs unmarked, each tab's line in its own record, and the end
## of a run moves no window and no keyboard.
## A box of the session that asks (as Results > `Delete…`'s), where the Command window is
proc t_jbox {} {
  global gkey gtop
  catch {destroy $gtop.confirm} ; update
  unset -nocomplain ::t_j_did
  t_ans ase::ui::confirm $gkey {Delete Results} {Delete 1 saved result?} {set ::t_j_did 1}
  if {![winfo exists $gtop.confirm]} { return 0 }
  t_until [list winfo ismapped $gtop.confirm] 8000
  wm geometry $gtop.confirm +[expr {[winfo rootx .ciw] + 30}]+[expr {[winfo rooty .ciw] + 30}] ; update
  t_until [list expr "abs(\[winfo rootx $gtop.confirm\] - \[winfo rootx .ciw\] - 30) < 30"] 5000
  return [winfo ismapped $gtop.confirm]
}
## the keyboard after a key, as t_kbd reads it, for the canvas `cvw`
proc t_jkbd {cvw} {
  t_until {expr {!$::ase::ui::kbdback}} 6000
  set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < 200} { update ; after 20 }
  return [expr {[focus -displayof $cvw] eq $cvw}]
}
## what stands after a key typed on the canvas `cvw`: {the Command window above the
## schematic window; the box above the Command window; the keyboard on that canvas; the
## keyboard inside the box}; then a Return typed where the keyboard is: {the box's
## command ran; the box is still up}. With no box asked for: `-` in its places.
proc t_jafter {cvw box} {
  global gtop main
  set bx $gtop.confirm
  set kb [t_jkbd $cvw]
  set f [focus -displayof $cvw]
  set ab ? ; catch {set ab [wm stackorder $bx isabove .ciw]}
  set r [list [wm stackorder .ciw isabove $main] [expr {$box ? $ab : {-}}] $kb \
    [expr {$f ne {} && [winfo exists $bx] && [winfo toplevel $f] eq $bx}]]
  if {$f ne {}} {
    event generate $f <KeyPress-Return> ; update
    catch {event generate $f <KeyRelease-Return>} ; update
  }
  lappend r [info exists ::t_j_did] [expr {$box ? [winfo exists $bx] : {-}}]
  return $r
}
## the key refused one way: `run` (a run under way), `second` (the same where the plain
## raise does not show), `busy` (the editor busy, the menu entry), `older` (issue 2013:
## the run's own check refuses it, the session window minimized)
proc t_jway {way} {
  global cv gkey BUSY
  switch -- $way {
    run { return [t_press $BUSY] }
    second {
      catch {rename ::ase::ui::ciw_raise_plain ::t_real_plain}
      proc ::ase::ui::ciw_raise_plain {kw} { return 0 }
      set a [t_press $BUSY]
      t_until {expr {!$::ase::ui::kbdback}} 6000
      rename ::ase::ui::ciw_raise_plain {}
      catch {rename ::t_real_plain ::ase::ui::ciw_raise_plain}
      return $a
    }
    busy { return [lindex [t_busy_press] 1] }
    older {
      catch {ase::ui::set_status $gkey idle} ; update
      event generate $cv <Control-Mod1-Shift-KeyPress-R> ; update
      event generate $cv <Control-Mod1-Shift-KeyRelease-R> ; update
      set up [t_until {expr {[ase::ui::status_why_up $::gkey] ne {}}} 20000]
      update
      return $up
    }
  }
}
## one refusal: {the sheet was over the Command window with the keyboard; refused and
## said}, then what t_jafter reads
proc t_jrow {way box} {
  global cv gtop
  catch {destroy $gtop.confirm} ; update
  unset -nocomplain ::t_j_did
  if {$box && ![t_jbox]} { return {the box did not come up} }
  set under [t_sheet_front]
  set a [t_jway $way]
  set r [list $under $a {*}[t_jafter $cv $box]]
  catch {destroy $gtop.confirm} ; update
  return $r
}
set JNOBOX {1 1 1 - 1 0 0 -}
set JBOX {1 1 1 1 1 0 0 1}
## (what t_jafter alone reads with a box up)
set JAFT {1 1 1 0 0 1}

## ── J1: the older refusal (issue 2013), with and without a box ────────────────────
set st [ase::session_state $gkey]
set sim0 [dict get $st sim_entry]
catch {ase::sim_register rk2068gone [file join $scratch bin notthere]}
dict set st sim_entry {name rk2068gone}
ase::session_update $gkey $st
set min [t_min]
set j1 [list [t_jrow older 0] [t_jrow older 1]]
set st [ase::session_state $gkey]
dict set st sim_entry $sim0
ase::session_update $gkey $st
catch {ase::ui::set_status $gkey idle}
wm deiconify $gtop ; t_until [list winfo ismapped $gtop] 8000
puts "say: J1 the key refused by the run's own check, the session window minimized, without and with a box -> $j1"
if {!$min} {
  puts "skip: J1 this display has no window manager that minimizes a window"
} else {
check "J1 the run key refused the older way (the run's own check, the session window\
 minimized), without a box of the session and with one standing where the Command\
 window is: the Command window is in front of the sheet, the box above it, the keyboard\
 on the sheet and not in the box, and a Return typed then runs nothing: the box is\
 still up, unanswered" $j1 [list $JNOBOX $JBOX]
}

## ── J2: the editor busy (the menu entry), with and without a box ──────────────────
set j2 [list [t_jrow busy 0] [t_jrow busy 1]]
puts "say: J2 the editor busy, the menu entry, without and with a box -> $j2"
check "J2 the same for `the editor is busy` (Tools > Netlist and Run (ASE-L) of the\
 schematic window): the Command window in front, the box above it, the keyboard on the\
 sheet and not in the box, a Return typed then runs nothing" $j2 [list $JNOBOX $JBOX]

## ── J3: a run under way, the key; and the same where the plain raise does not show ─
t_wr $SLOWRUN held
t_ans ase::ui::do_run $gkey
set live [t_until {expr {[ase::ui::run_busy $::gkey] ne {}}} 60000]
if {!$live} { error "fixture: the stand-in's second run did not start" }
t_sheet_front
set j3 [list [t_jrow run 0] [t_jrow run 1] [t_jrow second 1]]
puts "say: J3 the key during a run, without and with a box, and with a box where the plain raise does not show -> $j3"
check "J3 the same for the key during a run, and with a box where the plain raise does\
 not show (the Command window mapped a second time, which gives it the keyboard, and\
 the box raised after it): the keyboard is back on the sheet and never in the box, a\
 Return typed then runs nothing; the run goes on" \
  [list $j3 [expr {[ase::ui::run_busy $gkey] ne {}}]] [list [list $JNOBOX $JBOX $JBOX] 1]

## ── J4 to J6: TWO TABS, the run still under way ───────────────────────────────────
set OTHER [t_wr [file join $scratch other.sch] "$head\nN 0 0 100 0 {lab=A}\n"]
set tabs0 $::tabbed_interface
set ::tabbed_interface 1
setup_tabbed_interface ; update
xschem load_new_window $OTHER ; update
set cv2 [xschem get current_win_path]
## (the tabs of the schematic window share its one canvas, `$cv`: a key typed there is the
## key of the tab in front; `$cv2` names the other tab to the editor)
if {$cv2 eq $cv || [xschem get top_path] ne {}} {
  puts "skip: J4 J5 J6 J7 J8 two tabs (this xschem opened the second sheet in a window of its own, or not at all: $cv2)"
} else {
## the tab `w` in front, the schematic window over the Command window, with the keyboard
proc t_tab_front {w} {
  global main cv
  if {[xschem get current_win_path] ne $w} { xschem new_schematic switch $w ; update }
  raise $main ; update
  catch {focus -force $cv} ; update
  t_until [list expr "\[focus -displayof $cv\] eq {$cv}"] 15000
  t_until [list wm stackorder $main isabove .ciw] 15000
  return [list [xschem get current_win_path] [wm stackorder $main isabove .ciw] [expr {[focus -displayof $cv] eq $cv}]]
}
## each tab's busy mark and record, read by a look that does not show the tab: for each
## {the look reached the tab; its mark; its record}
proc t_tabs_read {args} {
  set here [xschem get current_win_path]
  set r {}
  foreach w $args {
    xschem new_schematic switch $w {} 0
    lappend r [list [expr {[xschem get current_win_path] eq $w}] [xschem get semaphore] [xschem get statusmsg]]
  }
  xschem new_schematic switch $here {} 0
  return $r
}
proc t_lbl {} { if {[winfo exists .statusbar.1]} { return [.statusbar.1 cget -text] } ; return NO-LABEL }
set LA {the bench's tab says this}
set LB {the other tab says that}
proc t_say_both {} {
  global cv cv2 LA LB
  xschem new_schematic switch $cv ; update
  xschem statusmsg -hold $LA
  xschem new_schematic switch $cv2 ; update
  xschem statusmsg -hold $LB
}

## J4: the editor busy, the menu entry asked in the OTHER tab, a box up
t_say_both
set box [t_jbox]
set tf [t_tab_front $cv2]
set c0 [t_count $EB]
set sem0 [xschem get semaphore]
xschem set semaphore [expr {$sem0 + 1}]
ase::ui::run_for_current $cv
set ok [t_until [list expr "\[t_count {$EB}\] > $c0"] 8000]
update
xschem set semaphore $sem0
set aft [t_jafter $cv 1]
set j4 [list $box $tf $ok $aft [xschem get drw_front_win] [t_lbl] [t_tabs_read $cv2 $cv]]
catch {destroy $gtop.confirm} ; update
puts "say: J4 the editor busy, the menu entry in the other tab, a box up -> $j4"
check "J4 two tabs, the bench's and another sheet's, each with a line of its own, a box of\
 the session up; the editor busy and Netlist and Run asked in the OTHER tab: said, the\
 Command window in front with the box above it, the keyboard on that tab's sheet and not\
 in the box, a Return typed then runs nothing; the other tab is still the one in view,\
 the label reads its line, neither tab is left marked and each record holds its own line" \
  $j4 [list 1 [list $cv2 1 1] 1 $JAFT $cv2 $LB [list [list 1 0 $LB] [list 1 0 $LA]]]

## the Command window's lines as the rows read them: the line that says which window became
## active (`window <n> activated: <name>`) is written when the window manager hands the
## keyboard over, and on a loaded machine that can be between a row's count and its answer,
## or after the answer: it is no line of what a row did, and is neither counted nor the last
proc t_ciw_own {} {
  set o {}
  foreach l [split [string trimright [.ciw.l.t get 1.0 end]] "\n"] { if {![regexp {^window [0-9]+ activated: } $l]} { lappend o $l } }
  return $o
}
proc t_ciw_lines {} { return [llength [t_ciw_own]] }
proc t_ciw_last {} { return [lindex [t_ciw_own] end] }

## J5: the run key typed in the OTHER tab during the bench's run, a box up
t_say_both
set box [t_jbox]
set tf [t_tab_front $cv2]
set n0 [t_ciw_lines]
event generate $cv <Control-Mod1-Shift-KeyPress-R> ; update
event generate $cv <Control-Mod1-Shift-KeyRelease-R> ; update
set ans [t_until [list expr "\[t_ciw_lines\] > $n0"] 8000]
update
set said [t_ciw_last]
set aft [t_jafter $cv 1]
set j5 [list $box $tf $ans [lrange $aft 2 end] [xschem get drw_front_win] [t_lbl] [t_tabs_read $cv2 $cv] [expr {[ase::ui::run_busy $gkey] ne {}}]]
catch {destroy $gtop.confirm} ; update
puts "say: J5 the run key in the other tab during the bench's run, a box up -> $j5; the Command window's last line {$said}; Command window above the sheet [lindex $aft 0], the box above it [lindex $aft 1]"
check "J5 the run key typed in the OTHER tab while the bench's run is under way, a box of\
 the session up: the key is answered in the Command window (that sheet has no session),\
 the keyboard stays on that tab's sheet and is not in the box, a Return typed then runs\
 nothing; the other tab is still in view, the label reads its line, neither tab is left\
 marked, each record holds its own line; the run goes on" \
  $j5 [list 1 [list $cv2 1 1] 1 {1 0 0 1} $cv2 $LB [list [list 1 0 $LB] [list 1 0 $LA]] 1]

## J7, J8: the two entries of the schematic window's menu bar that name the window, asked
## with the OTHER tab in front and the editor idle. The tabs share the menu bar, which
## names the window by its first sheet: the entry is asked of the tab in front, as the key
## is and as every other menu of the main window is (issue 1720's rule). RED before the
## join: the bench's tab came in front and the entry was asked of the bench (Netlist and
## Run: `a simulation is already running`, and with no run under way it started one; Show
## in Signal Browser: the bench's browser came up).
set NOSESS {other.sch' is not under a registered library}
set j78 {}
foreach door {ase::ui::run_for_current ase::show_in_browser_for_current} {
  t_say_both
  set tf [t_tab_front $cv2]
  ## a line of the row's own before the door: what the door says is read after it, so the
  ## same sentence in the line of an earlier row cannot stand in for it
  ciw_echo "asking $door with the other tab in front"
  set n0 [t_ciw_lines]
  set w0 [lsort [wm stackorder .]]
  $door $cv
  set ans [t_until [list expr "\[t_ciw_lines\] > $n0"] 8000]
  set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < 300} { update ; after 20 }
  set own [lrange [t_ciw_own] $n0 end]
  lappend j78 [list $tf [xschem get drw_front_win] [xschem get current_win_path] [t_lbl] \
    $ans [expr {[string first $NOSESS [join $own "\n"]] >= 0}] [expr {[lsort [wm stackorder .]] eq $w0}] \
    [t_tabs_read $cv2 $cv]]
  puts "say: $door asked in the other tab, the editor idle -> [lindex $j78 end]; the Command window's lines after the row's own {$own}"
}
set j78x [list [list $cv2 1 1] $cv2 $cv2 $LB 1 1 1 [list [list 1 0 $LB] [list 1 0 $LA]]]
check "J7 Tools > Netlist and Run (ASE-L) chosen with the OTHER tab in front, the editor\
 idle, the bench's run under way: it is asked of the tab in front, as the key is (that\
 sheet has no session, and the Command window says so); the other tab stays in view with\
 the editor on it, the label reads its line, no window comes or goes, neither tab is\
 marked and each record holds its own line; the bench's run goes on" \
  [list [lindex $j78 0] [expr {[ase::ui::run_busy $gkey] ne {}}]] [list $j78x 1]
check "J8 the same for Tools > Show in Signal Browser of the schematic window: asked of\
 the tab in front, which stays in view; the bench's browser does not come up" \
  [lindex $j78 1] $j78x

## J6: the run ends with the other tab in front, a box up and in view
t_say_both
set box [t_jbox]
set tf [t_tab_front $cv2]
raise $gtop.confirm ; update
t_until [list wm stackorder $gtop.confirm isabove $main] 8000
catch {focus -force $cv} ; update
t_until [list expr "\[focus -displayof $cv\] eq {$cv}"] 15000
xschem statusmsg -hold $LB
set so0 [wm stackorder .] ; set f0 [focus -displayof $cv]
catch {file delete $SLOWRUN}
set ended [t_until {expr {[ase::ui::run_busy $::gkey] eq {}}} 90000]
set t0 [clock milliseconds]
while {[clock milliseconds] - $t0 < 600} { update ; after 20 }
set so1 [wm stackorder .] ; set f1 [focus -displayof $cv]
set j6 [list $box $ended [expr {$so1 eq $so0}] [expr {$f0 eq $cv && $f1 eq $cv}] \
  [info exists ::t_j_did] [winfo exists $gtop.confirm] [wm stackorder $gtop.confirm isabove $main] \
  [xschem get drw_front_win] [xschem get current_win_path] [t_lbl] [t_tabs_read $cv2 $cv]]
puts "say: J6 the run ends with the other tab in front, a box up -> $j6; status {[$gtop.status.stat cget -text]}; windows before {$so0} after {$so1}"
set aft [t_jafter $cv 1]
catch {destroy $gtop.confirm} ; update
check "J6 the run started from the bench's tab ends while the other tab is in front with\
 the keyboard, a box of the session up over the sheet: no window changes its place, the\
 keyboard stays on the sheet, the box is still up and unanswered above the sheet, the\
 other tab is still in view and the editor on it, the label reads its line, neither tab\
 is marked, and the bench's tab keeps its own line; a Return typed then runs nothing" \
  [list $j6 [lrange $aft 2 end]] \
  [list [list 1 1 1 1 0 1 1 $cv2 $cv2 $LB [list [list 1 0 $LB] [list 1 0 $LA]]] {1 0 0 1}]
}
catch {xschem new_schematic switch $cv2} ; catch {xschem set_modify 0}
catch {if {$cv2 ne $cv} { xschem new_schematic destroy $cv2 {} }} ; update
catch {xschem new_schematic switch $cv} ; update
set ::tabbed_interface $tabs0

}
catch {file delete $SLOWRUN}
catch {ase::ui::close $gkey}

}

} err]} {
  puts "FAIL: the suite raised -> $err : FAIL"
  puts $::errorInfo
  incr fail
}
catch {file delete [file join $scratch slowrun]}
t_finish
