## Issue 2013 -- the run key refused while the ASE-L session window is minimized.
##
## With the session window minimized, the run key (Ctrl+Alt+Shift+R) pressed in the
## schematic window and the run refused: the sentence went up over the status bar of a
## window that is not on the screen and into a Command window that lay under the sheet.
## Nothing on the screen answered the key. The Command window now comes in front of the
## sheet for such a refusal, the way it does for this key while a run is under way; the
## session window stays minimized. With the session window in view everything is as
## before (it comes over the sheet with the sentence, the Command window stays where it
## is); so is a refusal of an entry that is not the run key.
##
## RED FIRST, on the code before the repair (this suite run with the binary of the
## unrepaired tree): G1 (no such proc), W1 W1b W5 (the Command window stayed under the
## sheet), W4b (it did not come forward at all). W2 W3 W4 are guards: the session window
## in view, an entry that is not the run key, a box that holds the pointer and the keys.
## The rows W* need windows and a window manager that minimizes: with no display the
## suite prints one `skip:` line for them.
##
## THE KEYBOARD STAYS ON THE SHEET (rows G2 W6 W7 W8 W9). Brought forward through
## ase::run_ciw_raise alone, the Command window was mapped a second time in most presses
## and took the keyboard: the run key pressed again was then answered by nothing. Red on
## the code that did so (this suite run with a copy of that source folder): G2 (no such
## procs), W6 (the key pressed twice), W7 (ten presses, the sheet put over the Command
## window before each with nothing clicked), W8 (a Command window the user closed); W9
## (the plain raise stood in for as ignored) is red there whenever that race is lost.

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
set scratch [test_scratch runkeymin2013]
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

## ── THE BENCH, with a simulator that cannot be started (the run is refused) ───────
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
catch {ase::sim_register rk2013gone [file join $scratch bin notthere]}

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
dict set st sim_entry {name rk2013gone}
dict set st sweep {}
dict set st variables {}
dict set st outputs {}
dict set st measurements {}
ase::session_update $gkey $st
set HAVEX [expr {[info exists ::has_x] && [info commands winfo] ne {}}]
if {$HAVEX} { xschem load -gui $SCH ; update } else { xschem load $SCH }

## ── G1: nothing without a window (both arms) ─────────────────────────────────────
set ::ase::ui::runfrom sheet
set g1 [list [t_ans ase::ui::refusal_ciw_front $gkey] [t_ans ase::ui::refusal_ciw_front no-such-session]]
set ::ase::ui::runfrom window
check "G1 for a session with no window, and for no session, nothing is brought forward\
 and nothing is raised (this is the whole of it without a display)" $g1 {0 0}

set g2 [list [t_ans ase::ui::ciw_raise_plain {}] [t_ans ase::ui::kbd_back {}] [t_ans ase::ui::ciw_raise_plain .nosuch]]
check "G2 the plain raise and the keyboard's way back do nothing, and raise nothing, when\
 no window holds the keyboard or there is no Command window" $g2 {0 0 0}

if {!$HAVEX} {
  puts "skip: W1 W1b W2 W3 W4 W4b W5 W6 W7 W8 W9 the Command window, the sheet and the minimized session window on a display (no DISPLAY)"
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
## the Command window's text, as a designer reads it
proc t_ciw {} { return [.ciw.l.t get 1.0 end] }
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
## the run key, typed on the sheet (as row RK9 of test_ase_run_key_1764 types it), and
## the wait for the sentence over the session window's status bar
proc t_key {} {
  global cv gkey
  catch {ase::ui::set_status $gkey idle} ; update
  event generate $cv <Control-Mod1-Shift-KeyPress-R> ; update
  event generate $cv <Control-Mod1-Shift-KeyRelease-R> ; update
  set up [t_until {expr {[ase::ui::status_why_up $::gkey] ne {}}} 20000]
  update
  return $up
}
if {![t_min]} {
  catch {wm deiconify $gtop} ; update
  puts "skip: W1 W1b W2 W3 W4 W4b W5 W6 W7 W8 W9 this display has no window manager that minimizes a window"
} elseif {[t_sheet_front] ne {1} || [focus -displayof $cv] ne $cv} {
  catch {wm deiconify $gtop} ; update
  puts "skip: W1 W1b W2 W3 W4 W4b W5 W6 W7 W8 W9 the sheet did not come over the Command window with the keyboard on this display"
} else {

## (a measurement, not a row: where the keyboard is after the Command window was brought
## forward the way it is for this key while a run is under way, on this display)
catch {ase::run_ciw_raise} ; update
puts "say: the Command window brought forward as for the key during a run -> above the sheet [wm stackorder .ciw isabove $main], keyboard on [focus -displayof $cv]"
t_sheet_front

## ── W1: the session window minimized, the key typed on the sheet, the run refused ──
set under [wm stackorder $main isabove .ciw]
set up [t_key]
set why [ase::ui::status_why_up $gkey]
puts "say: the run key, refused, the session window minimized -> {[string range $why 0 90]…} Command window above the sheet [wm stackorder .ciw isabove $main], keyboard on [focus -displayof $cv]"
check "W1 the session window minimized, the Command window under the sheet, the run key\
 typed on the sheet and the run refused: the Command window is in front of the sheet\
 and shows the sentence; the session window is still minimized, and the sentence\
 stands over its status bar for when it is brought back" \
  [list $under $up [wm stackorder .ciw isabove $main] [expr {$why ne {} && [string first $why [t_ciw]] >= 0}] \
     [wm state $gtop] [winfo ismapped $gtop]] \
  {1 1 1 1 iconic 0}

## ── W1b: the same from Tools > Netlist and Run (ASE-L) of the schematic window ─────
t_sheet_front
set under [wm stackorder $main isabove .ciw]
catch {ase::ui::set_status $gkey idle} ; update
ase::ui::run_for_current $cv
set up [t_until {expr {[ase::ui::status_why_up $::gkey] ne {}}} 20000]
update
check "W1b the same for the menu entry of the schematic window that does what the key\
 does" [list $under $up [wm stackorder .ciw isabove $main] [wm state $gtop]] {1 1 1 iconic}

## ── W6: the key pressed TWICE with nothing clicked between ────────────────────────
## how often the Command window shows the refusal's sentence (this refusal is said in
## more than one line per press; what counts is that each press adds as many)
set WHY [string range [ase::ui::status_why_up $gkey] 0 60]
proc t_count {} {
  set n 0
  foreach l [split [.ciw.l.t get 1.0 end] "\n"] { if {[string first $::WHY $l] >= 0} { incr n } }
  return $n
}
## the run key typed on the sheet, nothing clicked and no keyboard asked for: 1 when
## the Command window then shows the sentence once more (the press was answered)
proc t_press {} {
  global cv
  set ::t_c0 [t_count]
  event generate $cv <Control-Mod1-Shift-KeyPress-R> ; update
  event generate $cv <Control-Mod1-Shift-KeyRelease-R> ; update
  return [t_until {expr {[t_count] > $::t_c0}} 5000]
}
## ...and the keyboard after it, once the product's own watch has ended (bounded); on
## code with no such watch, after the time a window manager takes to give it away
proc t_kbd {} {
  global cv
  if {[info exists ::ase::ui::kbdback]} {
    t_until {expr {!$::ase::ui::kbdback}} 6000
    set t0 [clock milliseconds]
    while {[clock milliseconds] - $t0 < 200} { update ; after 20 }
  } else {
    set t0 [clock milliseconds]
    while {[clock milliseconds] - $t0 < 1500} { update ; after 20 }
  }
  return [expr {[focus -displayof $cv] eq $cv}]
}
t_sheet_front
set c0 [t_count]
set a1 [t_press] ; set k1 [t_kbd] ; set c1 [t_count]
set a2 [t_press] ; set k2 [t_kbd] ; set c2 [t_count]
puts "say: the key twice -> answered $a1 $a2, keyboard on the sheet after $k1 $k2, sentence lines $c0 $c1 $c2"
check "W6 the run key refused, and pressed again with nothing clicked between: both\
 presses are answered (the Command window shows the sentence as often again), the\
 keyboard is on the sheet after each, the Command window is above the sheet and the\
 session window still minimized" \
  [list $a1 $k1 $a2 $k2 [expr {$c1 > $c0 && ($c2 - $c1) == ($c1 - $c0)}] [wm stackorder .ciw isabove $main] [wm state $gtop]] \
  {1 1 1 1 1 1 iconic}

## ── W7: ten presses, the sheet put over the Command window before each ────────────
## (by a raise alone: nothing is clicked and the keyboard is never asked for)
set ans 0 ; set kbd 0 ; set front 0
for {set i 0} {$i < 10} {incr i} {
  raise $main ; update
  t_until [list wm stackorder $main isabove .ciw] 15000
  if {[t_press]} { incr ans }
  if {[t_kbd]} { incr kbd }
  if {[wm stackorder .ciw isabove $main]} { incr front }
}
puts "say: ten presses on a [winfo screenwidth .]x[winfo screenheight .] screen -> answered $ans of 10, the keyboard on the sheet after $kbd of 10, the Command window in front after $front of 10"
check "W7 ten refused presses, the sheet over the Command window before each and nothing\
 clicked: every press is answered, the keyboard is on the sheet after every one, the\
 Command window in front after every one" [list $ans $kbd $front] {10 10 10}

## ── W8: a Command window the user closed (it opens again; the keyboard is given back) ─
t_sheet_front
wm withdraw .ciw ; update
t_until {expr {![winfo ismapped .ciw]}} 5000
set a1 [t_press]
set m1 [t_until {winfo ismapped .ciw} 8000]
set k1 [t_kbd]
set a2 [t_press] ; set k2 [t_kbd]
puts "say: the Command window closed -> answered $a1 $a2, mapped again $m1, keyboard on the sheet after $k1 $k2"
check "W8 the Command window closed by the user, the key refused: the Command window is\
 on the screen again, in front, and the keyboard is back on the sheet; the key again,\
 nothing clicked: answered, the keyboard on the sheet" \
  [list $a1 $m1 $k1 [wm stackorder .ciw isabove $main] $a2 $k2] {1 1 1 1 1 1}

## ── W9: a display that ignores a plain raise (stood in for) ───────────────────────
t_sheet_front
catch {rename ::ase::ui::ciw_raise_plain ::t_real_plain}
proc ::ase::ui::ciw_raise_plain {kw} { return 0 }
set a1 [t_press] ; set k1 [t_kbd]
set a2 [t_press] ; set k2 [t_kbd]
rename ::ase::ui::ciw_raise_plain {}
catch {rename ::t_real_plain ::ase::ui::ciw_raise_plain}
check "W9 where the plain raise does not show (stood in for), the Command window is\
 brought forward by the second map and the keyboard is given back: both presses are\
 answered and the keyboard is on the sheet after each" \
  [list $a1 $k1 $a2 $k2 [wm stackorder .ciw isabove $main]] {1 1 1 1 1}

## ── W4: a box that holds the pointer and the keys is not covered ──────────────────
t_sheet_front
toplevel .t_asks ; wm geometry .t_asks 300x120+40+40
label .t_asks.l -text {a box that asks} ; pack .t_asks.l
update ; t_until {winfo ismapped .t_asks} 8000
raise .t_asks ; update
grab set .t_asks ; update
catch {ase::ui::set_status $gkey idle} ; update
set ciw0 [wm stackorder .ciw isabove $main]
t_ans ase::ui::run_for_window $cv
update
set w4 [list $ciw0 [expr {[ase::ui::status_why_up $gkey] ne {}}] [wm stackorder .ciw isabove $main] \
  [wm stackorder .t_asks isabove .ciw] [wm state $gtop]]
grab release .t_asks ; destroy .t_asks ; update
check "W4 while a box holds the pointer and the keys the Command window stays where it\
 is (the sentence is over the minimized window's bar and in the Command window)" \
  $w4 {0 1 0 1 iconic}

## ── W4b: the box of a close that asks without holding them stays above ────────────
t_sheet_front
set bx [ase::ui::runquit_win]
toplevel $bx ; wm geometry $bx 300x120+60+60
label $bx.l -text {a simulation is running (stand-in)} ; pack $bx.l
update ; t_until [list winfo ismapped $bx] 8000
raise $bx ; update
catch {ase::ui::set_status $gkey idle} ; update
t_ans ase::ui::run_for_window $cv
update
set w4b [list [wm stackorder .ciw isabove $main] [wm stackorder $bx isabove .ciw] [wm state $gtop]]
destroy $bx ; update
check "W4b with the box `A simulation is running` up (it holds nothing): the Command\
 window comes in front of the sheet and the box stays above it" $w4b {1 1 iconic}

## ── W5: the other road of a refusal (one the run's check kept: ase::ui::kept_refusal) ──
## The sentence of a kept refusal is made as the run's check makes it, and the proc is
## called as the run key's road calls it.
t_sheet_front
catch {ase::ui::set_status $gkey idle} ; update
set ::ase::kept_raised "ase: the tran analysis has no stop time"
set ::ase::ui::runfrom sheet
set k [t_ans ase::ui::kept_refusal $gkey $::ase::kept_raised]
set ::ase::ui::runfrom window
update
set w5 [list $k [expr {[ase::ui::status_why_up $gkey] ne {}}] [wm stackorder .ciw isabove $main] [wm state $gtop]]
set ::ase::kept_raised {}
check "W5 a refusal the run's check kept, on the run key's road, the session window minimized: the Command window comes in front of the sheet all the same" $w5 {1 1 1 iconic}

## ── W3: an entry that is not the run key, the session window minimized ────────────
t_sheet_front
catch {ase::ui::set_status $gkey idle} ; update
t_ans ase::ui::do_run $gkey
update
check "W3 Netlist and Run asked of the session itself (not the key on the sheet) while\
 its window is minimized, refused: as before, the Command window stays under the sheet" \
  [list [expr {[ase::ui::status_why_up $gkey] ne {}}] [wm stackorder .ciw isabove $main] [wm state $gtop]] \
  {1 0 iconic}

## ── W2: the session window in view: everything as before ──────────────────────────
wm deiconify $gtop ; t_until [list winfo ismapped $gtop] 8000
t_sheet_front
t_until [list wm stackorder $main isabove $gtop] 15000
set under [list [wm stackorder $main isabove .ciw] [wm stackorder $main isabove $gtop]]
set up [t_key]
check "W2 the session window in view under the sheet, the key typed and the run\
 refused: the session window comes over the sheet with the sentence, as before, and\
 the Command window stays under the sheet; the keyboard stays on the sheet" \
  [list $under $up [wm stackorder $gtop isabove $main] [wm stackorder .ciw isabove $main] \
     [expr {[focus -displayof $cv] eq $cv}]] \
  {{1 1} 1 1 0 1}

}
catch {ase::ui::close $gkey}

}

} err]} {
  puts "FAIL: the suite raised -> $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
