## Issue 2014 -- the Simulation Log window's last line names the door that ended the run.
##
## A run ended by `Stop it and close`, in the box that File > Quit Xschem (or the main
## window's close button) shows while a simulation runs, closed its Simulation Log with
## `=== stopped: this run was ended with Simulation > Stop ===`: a menu entry that was not
## used. The line now names the door: Simulation > Stop, or `Stop it and close` at File >
## Quit Xschem, or at the (main window's) close button, in a line the window shows whole. The log FILE's
## last line (`=== stopped after ... s ===`) names no door and is as it was; a run that
## ends by itself, fails, or is killed from outside gets no `stopped` line in either.
##
## RED FIRST, on the code before the repair (this suite run with the binary of the
## unrepaired tree): C1 (the label takes no door), C2 C3 (no such proc; no `stophow`),
## D2 D3 (the window's line named Simulation > Stop). D1 D4 D5 are guards: Simulation >
## Stop, the simulator's own end and a kill from outside read as before. The rows D*
## need the session window: with no display the suite prints one `skip:` line for them.
##
## THE CLOSE BUTTON ON Quit's ROAD (issues 1997 and 1998). The main window's close button,
## when it ends xschem, takes Quit's road, and a run started while one of its questions is
## up is asked about by Quit's function: the line then named File > Quit Xschem for a press
## of the close button. The road now carries the door that was pressed. RED FIRST, on the
## Tcl before that repair: C4 (the box's sentences for such a door were the button's), D6
## D8 (the line named File > Quit Xschem). D7 is a guard: the same steps at File > Quit.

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
set scratch [test_scratch loglast2014]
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
proc t_rd {path} {
  if {![file isfile $path]} { return NOFILE }
  set f [::open $path r] ; set d [::read $f] ; ::close $f
  return $d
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
## the last line of a log ON DISK, its seconds left out
proc t_foot {path} {
  set t [string trimright [t_rd $path] "\n"]
  set l [lindex [split $t "\n"] end]
  regsub {after [0-9.]+ s} $l {after T s} l
  return $l
}
set STOP  {=== stopped: this run was ended with Simulation > Stop ===}
set QUIT  {=== stopped: this run was ended with Stop it and close, at File > Quit Xschem ===}
set CLOSE {=== stopped: this run was ended with Stop it and close, at the close button ===}

if {[catch {

## ── C1: the three lines (both arms) ─────────────────────────────────────────────
check "C1 the Simulation Log's last line of a stopped run names the door: Simulation >\
 Stop (also when no door is given, as before), `Stop it and close` at File > Quit\
 Xschem, `Stop it and close` at the close button" \
  [list [t_ans ase::ui::lbl_run_stopped_log] [t_ans ase::ui::lbl_run_stopped_log stop] \
     [t_ans ase::ui::lbl_run_stopped_log quit] [t_ans ase::ui::lbl_run_stopped_log close]] \
  [list $STOP $STOP $QUIT $CLOSE]

## ── C2: the run is named with its door, and the first door is kept ───────────────
set LOG2 [file join $scratch c2.log]
set ::execute(callback,987001) [list ase::run_done $LOG2 {} {} [dict create t0 4242]]
set c2 [list [t_ans ase::run_stop_how $LOG2 [dict create t0 4242]] \
  [t_ans ase::run_stop_mark 987001 quit] [t_ans ase::run_stop_how $LOG2 [dict create t0 4242]] \
  [t_ans ase::run_stop_mark 987001 stop] [t_ans ase::run_stop_how $LOG2 [dict create t0 4242]] \
  [t_ans ase::run_stop_how $LOG2 [dict create t0 4243]] \
  [t_ans ase::run_stop_take $LOG2 [dict create t0 4242]] [t_ans ase::run_stop_how $LOG2 [dict create t0 4242]] \
  [t_ans ase::run_stop_mark 987001] [t_ans ase::run_stop_how $LOG2 [dict create t0 4242]] \
  [t_ans ase::run_stop_take $LOG2 [dict create t0 4242]]]
unset ::execute(callback,987001)
check "C2 a run named as stopped keeps the door that named it first (the box of Quit,\
 then Stop pressed too: still the box); another run of the same log is not it; taken\
 once, it is named no more; with no door given it is Simulation > Stop" \
  $c2 {{} 1 quit 1 quit {} 1 {} 1 stop 1}

## ── C3: the run's end hands the door on, and the log FILE's last line is as it was ──
proc t_end {id how exit} {
  global scratch
  set log [file join $scratch c3-$id.log]
  set meta [dict create t0 [expr {[clock milliseconds] - 1500}] rawlock {}]
  set ::execute(callback,$id) [list ase::run_done $log {} {} $meta]
  if {$how ne {}} { catch {ase::run_stop_mark $id $how} }
  set ::execute(data,last) "the simulator's output\n"
  set ::execute(exitcode,last) $exit
  catch {unset ::execute(ownexit,last)}
  catch {ase::run_done $log {} {} $meta}
  unset -nocomplain ::execute(callback,$id)
  set e [ase::last_run_end]
  return [list [dict get $e stoprun] [t_ans dict get $e stophow] [t_foot $log]]
}
check "C3 at the run's end: stopped by the box of Quit, by the box of the close button,\
 by Simulation > Stop: the door is handed to the window that started the run, and the\
 log file closes `stopped after T s` as before; a run killed from outside (nobody\
 named it) and a run that ended well before the stop reached it are not stopped runs" \
  [list [t_end 987011 quit 137] [t_end 987012 close 137] [t_end 987013 stop 137] \
        [t_end 987014 {} 137] [t_end 987015 quit 0]] \
  [list {1 quit {=== stopped after T s ===}} {1 close {=== stopped after T s ===}} \
        {1 stop {=== stopped after T s ===}} {0 {} {=== exit 137 after T s ===}} \
        {0 {} {=== exit 0 after T s ===}}]

## ── C4: the close button on Quit's road hands its name on (both arms) ───────────────
set w4 [list [t_ans ase::ui::lbl_runquit_text {{{} 7}} quit_xschem] \
  [t_ans ase::ui::lbl_runquit_text {{{} 7}} {quit_xschem {} close}] \
  [t_ans ase::ui::lbl_runquit_text {{{} 7}} {eval [wm protocol . WM_DELETE_WINDOW]}]]
set q4 {} ; foreach w $w4 { lappend q4 [regexp {Quit again when it has ended; xschem does not end by itself\.} $w] }
check "C4 the box `A simulation is running` on Quit's road: its sentences are Quit's at\
 File > Quit Xschem and when the close button took that road (the script it is handed\
 then names the button), and the button's own at the close button's first question" \
  $q4 {1 1 0}

if {![info exists ::has_x] || [info commands winfo] eq {}} {
  puts "skip: D1 D2 D3 D4 D5 D6 D7 D8 the Simulation Log window's last line after each way a run ends (no DISPLAY)"
} else {

## ── THE STAND-IN SIMULATOR (as in test_ase_run_asks_at_close_1979): it writes its
## process number into `simpid` and lasts for as long as the file `hold` is there (two
## minutes at most); it never starts a process that outlives it by more than a tenth of
## a second. A run that ends well writes the canned results file.
set BIN [file join $scratch bin]
file mkdir $BIN
set RAW "Title: stand-in\nDate: Sat Sep 13 00:00:00  2026\nPlotname: Operating Point\nFlags: real\nNo. Variables: 1\nNo. Points: 1\nVariables:\n\t0\tv(a)\tvoltage\nValues:\n 0\t1.000000e+00\n"
set RAWF [t_wr [file join $scratch stub.raw] $RAW]
set HOLD [file join $scratch hold]
set SIMPID [file join $scratch simpid]
set STUB {#!/bin/sh
deck=
for a in "$@"; do
  if [ -f "$a" ]; then deck="$a"; fi
done
[ -z "$deck" ] && exit 0
case "$deck" in *bench_ase.spice) ;; *) exit 0 ;; esac
echo $$ > @SIMPID@
out=`grep -E '^[ 	]*write[ 	]' "$deck" | head -1 | sed -e 's/^[ 	]*write[ 	][ 	]*//' -e 's/[ 	]*$//'`
echo "LOG2014-STUB-STARTED"
n=0
while [ -f @HOLD@ ] && [ $n -lt 1200 ]; do sleep 0.1; n=`expr $n + 1`; done
if [ -n "$out" ]; then cat @RAW@ > "$out"; fi
echo LOG2014-STUB-RAN
exit 0
}
t_wr [file join $BIN stopsim] [string map [list @RAW@ $RAWF @HOLD@ $HOLD @SIMPID@ $SIMPID] $STUB] 0755
catch {ase::sim_register log2014 [file join $BIN stopsim]}
catch {ase::sim_select log2014}
proc t_simpid {} { return [string trim [t_rd $::SIMPID]] }

set GSCH {v {xschem version=3.4.8 file_version=1.3}
G {}
K {}
V {}
S {}
E {}
N 400 -300 500 -300 {lab=A}
C {devices/vsource} 600 -300 0 0 {name=V1 value=1}
C {devices/gnd} 510 -270 0 0 {name=GND1 lab=GND}
C {devices/lab_wire} 450 -330 0 0 {name=lA lab=A}
}
file mkdir [file join $scratch glib bench schematic]
t_wr [file join $scratch glib bench schematic bench.sch] $GSCH
set f [::open [file join $scratch library.defs] w]
puts $f "DEFINE glib [file join $scratch glib]"
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
::close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set SHARED [file join $scratch shared]
file mkdir $SHARED
set ::netlist_dir $SHARED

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
dict set st sim_entry {name log2014}
dict set st sweep {}
ase::session_update $gkey $st
set LOGF [file join $GRUN bench_ase.log]

ase::open_state glib bench ngspice_state1
update
set gtop [ase::ui::window_for $gkey]
if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
proc t_menu {top label} {
  set m $top.mb.sim
  $m invoke [$m index $label]
}
rename ::exit ::t_real_exit
proc ::exit {args} { incr ::t_exits }
set ::t_exits 0
set B .aserunquit
proc t_box {} {
  global B
  return [t_until [list expr "\[winfo exists $B\] && \[winfo ismapped $B\]"] 8000]
}
proc t_start {} {
  global HOLD SIMPID gtop
  t_wr $HOLD held ; catch {file delete $SIMPID}
  t_menu $gtop [ase::ui::lbl_netlist_and_run]
  return [t_until {expr {[ase::ui::run_busy $::gkey] ne {} && [t_simpid] ne {NOFILE}}} 60000]
}
proc t_ended {} {
  global gkey gtop
  t_until [list expr "\[ase::ui::run_busy $gkey\] eq {} && \[ase::session_getattr $gkey run_id {}\] eq {}"] 60000
  update
}
## the Simulation Log window as a designer reads it: its last line that is not empty,
## and how many of its lines say `=== stopped`
proc t_last {} {
  global gkey
  set t [ase::ui::log_widget $gkey]
  if {$t eq {}} { return NO-LOG-WINDOW }
  set last {} ; set n 0
  foreach l [split [$t get 1.0 end] "\n"] {
    if {[string trim $l] ne {}} { set last $l }
    if {[string match {=== stopped*} $l]} { incr n }
  }
  return [list $last $n]
}
## is the last `=== stopped` line in view to its last character (the log's text is not
## wrapped, and a line longer than the window is wide runs off its right edge)?
proc t_whole {} {
  global gkey
  set t [ase::ui::log_widget $gkey]
  if {$t eq {}} { return NO-LOG-WINDOW }
  update
  set i [$t search -backwards -- {=== stopped} end]
  if {$i eq {}} { return NO-LINE }
  set b0 [$t bbox $i] ; set b1 [$t bbox "$i lineend - 1 char"]
  if {$b0 eq {} || $b1 eq {}} { return 0 }
  lassign $b1 x y w h
  return [expr {$x + $w <= [winfo width $t] ? 1 : 0}]
}
## the session saved, so that only the run is asked about
catch {ase::ui::save_state $gkey}

## ── D1: Simulation > Stop (a guard: as before) ───────────────────────────────────
set live [t_start]
t_menu $gtop [ase::ui::lbl_stop] ; t_ended
puts "say: Simulation > Stop -> window {[t_last]} file {[t_foot $LOGF]} [$gtop.status.stat cget -text]"
check "D1 Netlist and Run, then Simulation > Stop: the window reads Stopped, the\
 Simulation Log window's last line names Simulation > Stop, the log file closes\
 `stopped after T s`" \
  [list $live [$gtop.status.stat cget -text] [t_last] [t_foot $LOGF]] \
  [list 1 {Status: Stopped} [list $STOP 1] {=== stopped after T s ===}]

## ── D2: File > Quit Xschem, `Stop it and close`, then Cancel at the sheet's question ─
## (the look card's steps: xschem stays open and the log window can be read)
rename ::ask_save ::t_real_ask_save
proc ::ask_save {args} { lappend ::t_asked 1 ; return {} }
set ::t_asked {}
catch {xschem set readonly 0}
## the edit is made on the bench of the scratch folder (the run above made it the sheet
## in the window): an edit of an untitled sheet would leave an autosave file in the
## folder xschem was started in
if {[file tail [xschem get schname]] ne {bench.sch}} { error "fixture: the sheet in the window is [xschem get schname], not the bench" }
xschem wire 2000 2000 2100 2000 ; update
set live [t_start]
set ::t_exits 0
catch {quit_xschem} ; update
set box [t_box]
catch {$B.btns.close invoke}
set asked [t_until {expr {[llength $::t_asked] >= 1}} 30000]
t_ended
puts "say: Quit, Stop it and close, Cancel -> window {[t_last]} file {[t_foot $LOGF]} [$gtop.status.stat cget -text]"
check "D2 Netlist and Run, File > Quit Xschem, `Stop it and close` in the box, Cancel at\
 the question about the edited sheet (xschem stays open): the window reads Stopped and\
 the Simulation Log window's last line names `Stop it and close` at File > Quit Xschem,\
 once, and is in view to its last character; the log file closes `stopped after T s`" \
  [list $live $box $asked $::t_exits [$gtop.status.stat cget -text] [t_last] [t_whole] [t_foot $LOGF]] \
  [list 1 1 1 0 {Status: Stopped} [list $QUIT 1] 1 {=== stopped after T s ===}]

rename ::ask_save {} ; rename ::t_real_ask_save ::ask_save
catch {xschem undo} ; catch {xschem set_modify 0}

## ── D3: the main window's close button, `Stop it and close` ──────────────────────
## (the sheet is clean, so the close asks nothing more; `exit` is stood in for, and
## the log window is read after it)
set live [t_start]
set ::t_exits 0
uplevel #0 [wm protocol . WM_DELETE_WINDOW] ; update
set box [t_box]
catch {$B.btns.close invoke}
set ended [t_until {expr {$::t_exits >= 1}} 30000]
t_ended
puts "say: the close button, Stop it and close -> window {[t_last]} file {[t_foot $LOGF]} exits $::t_exits"
check "D3 the same at the main window's close button: the Simulation Log window's last\
 line names `Stop it and close` at the close button, in view to its last character" \
  [list $live $box $ended [$gtop.status.stat cget -text] [t_last] [t_whole] [t_foot $LOGF]] \
  [list 1 1 1 {Status: Stopped} [list $CLOSE 1] 1 {=== stopped after T s ===}]

## the instrument itself, on a case known to be out of view: a line as long as the first
## wording of the close button's line was
catch {ase::ui::log_append $gkey "\n=== stopped: this run was ended with Stop it and close, in the box of the main window's close button ===\n"}
check "D3b (the measure) a `stopped` line longer than the Simulation Log window is wide\
 reads as not in view to its last character" [t_whole] 0

## ── D4: the simulator's own end (a guard: no `stopped` line) ──────────────────────
set live [t_start]
catch {file delete $HOLD}
t_ended
set l4 [t_last]
check "D4 a run that ends by itself: Ready, no `stopped` line in the Simulation Log\
 window, and the log file closes `exit 0 after T s`" \
  [list $live [$gtop.status.stat cget -text] [lindex $l4 1] [t_foot $LOGF]] \
  [list 1 {Status: Ready} 0 {=== exit 0 after T s ===}]

## ── D5: a kill from outside (a guard: a failed run, not a stopped one) ────────────
set live [t_start]
set pid [t_simpid]
## the stand-in of THIS run, by the number it wrote itself just now, and only while
## /proc says it is this suite's stand-in
set mine 0
catch {set mine [string match *stopsim* [t_rd /proc/$pid/cmdline]]}
if {$mine} { catch {exec kill -9 $pid} }
t_ended
set l5 [t_last]
puts "say: killed from outside -> window {$l5} file {[t_foot $LOGF]} [$gtop.status.stat cget -text]"
check "D5 a simulator killed from outside xschem: the window reads Error, there is no\
 `stopped` line in the Simulation Log window, and the log file closes with the exit\
 code, not `stopped`" \
  [list $live $mine [$gtop.status.stat cget -text] [lindex $l5 1] [string match {=== exit * after T s ===} [t_foot $LOGF]]] \
  [list 1 1 {Status: Error} 0 1]

## ── D6 D7 D8: a run started while a question of the close is up ───────────────────
## The session gets an unsaved change and the bench an edit. The door asks about the
## bench (No), then `Save State?` (Yes), and shows the form `Save State`, which leaves
## the session window free: Netlist and Run under it, then OK. The box `A simulation is
## running` comes for that run: `Stop it and close`, then Cancel at the bench's question,
## so that xschem stays open and the log window can be read. With `first`, a run is under
## way at the door and the box of the first question is answered `Stop it and close`.
rename ::ask_save ::t_real_ask_save
set ::t_ans {} ; set ::t_asked {} ; set ::t_nrun 0
proc ::ask_save {args} {
  lappend ::t_asked 1
  set a [lindex $::t_ans 0] ; set ::t_ans [lrange $::t_ans 1 end]
  return $a
}
proc t_form_poll {t0} {
  global gtop gkey
  foreach b [list $gtop.askclose $gtop.saveas $gtop.confirm] {
    if {![winfo exists $b] || ![winfo ismapped $b]} continue
    if {![info exists ::t_sight] || $::t_sight ne $b} { set ::t_sight $b ; after 200 [list t_form_poll $t0] ; return }
    unset ::t_sight
    switch -glob -- $b {
      *.askclose { $b.btns.yes invoke }
      *.saveas {
        if {!$::t_under} { set ::t_under 1 ; set ::t_live [t_start] ; update }
        ase::ui::save_state_ok $gkey
      }
      *.confirm { $b.btns.proceed invoke }
    }
    break
  }
  if {[clock milliseconds] - $t0 < 90000 && !$::t_done} { after 80 [list t_form_poll $t0] }
}
proc t_second {door {first 0}} {
  global B gtop gkey LOGF scratch
  set st [ase::session_state $gkey]
  set d [file join $scratch grun[incr ::t_nrun]] ; file mkdir $d
  dict set st rundir $d
  ase::session_update $gkey $st
  set LOGF [file join $d bench_ase.log]
  catch {xschem set readonly 0}
  xschem wire 2000 2000 2100 2000 ; update
  set ::t_under 0 ; set ::t_done 0 ; set ::t_live 0 ; set ::t_exits 0
  set ::t_asked {} ; set ::t_ans {no}
  set box1 -
  if {$first} {
    t_start
    catch {uplevel #0 $door} ; update
    set box1 [t_box]
    after 80 [list t_form_poll [clock milliseconds]]
    catch {$B.btns.close invoke}
    t_until {expr {$::t_under && $::t_live}} 90000
    update
  } else {
    after 80 [list t_form_poll [clock milliseconds]]
    catch {uplevel #0 $door} ; update
  }
  set box [t_box]
  set ::t_done 1
  set words {} ; catch {set words [string map [list \n { }] [$B.msg cget -text]]}
  set n [llength $::t_asked]
  catch {$B.btns.close invoke}
  set asked [t_until [list expr "\[llength \$::t_asked\] > $n"] 30000]
  t_ended
  set r [list $box1 $::t_live $box [regexp {Quit again when it has ended; xschem does not end by itself\.} $words] \
    $asked $::t_exits [$gtop.status.stat cget -text] [t_last] [t_whole] [t_foot $LOGF]]
  catch {xschem undo} ; catch {xschem set_modify 0}
  catch {ase::ui::save_state $gkey}
  return $r
}
set BTN {uplevel #0 [wm protocol . WM_DELETE_WINDOW]}
set r6 [t_second $BTN]
puts "say: the close button, a run started under the form Save State, Stop it and close -> $r6"
check "D6 the main window's close button with an unsaved session and the bench edited; No\
 for the bench, Yes at `Save State?`, and under the form `Save State` Netlist and Run,\
 then OK: the box `A simulation is running` comes for that run, with Quit's sentences\
 (the road behind the button is Quit's); `Stop it and close`, then Cancel at the bench's\
 question: the window reads Stopped and the Simulation Log window's last line names\
 `Stop it and close` at the close button, the door that was pressed, once and in view to\
 its last character; the log file closes `stopped after T s`" \
  $r6 [list - 1 1 1 1 0 {Status: Stopped} [list $CLOSE 1] 1 {=== stopped after T s ===}]
set r7 [t_second quit_xschem]
puts "say: Quit, a run started under the form Save State, Stop it and close -> $r7"
check "D7 the same steps at File > Quit Xschem: the line names `Stop it and close` at\
 File > Quit Xschem" \
  $r7 [list - 1 1 1 1 0 {Status: Stopped} [list $QUIT 1] 1 {=== stopped after T s ===}]
set r8 [t_second $BTN 1]
puts "say: the close button, Stop it and close, a run started under the form, Stop it and close -> $r8"
check "D8 a run under way at the close button, `Stop it and close` in its box (that run\
 is ended), then the same steps: the run started under the form is asked about (the\
 agreement answers only for the run the button stopped), and the line of that run names\
 the close button too" \
  $r8 [list 1 1 1 1 1 0 {Status: Stopped} [list $CLOSE 1] 1 {=== stopped after T s ===}]
rename ::ask_save {} ; rename ::t_real_ask_save ::ask_save

rename ::exit {} ; rename ::t_real_exit ::exit
catch {ase::ui::close $gkey}

}

} err]} {
  catch { if {[info commands ::t_real_exit] ne {}} { rename ::exit {} ; rename ::t_real_exit ::exit } }
  puts "FAIL: the suite raised -> $err : FAIL"
  puts $::errorInfo
  incr fail
}
catch {file delete $HOLD}
t_finish
