# Issue 2125 (item G of the eleventh round, part 2; the card `comment`): THE RUN KEY'S LINE
# IN THE SESSION LOG IS LIVE ONLY WHEN THE PRESS STARTS THE SESSION'S RUN.
#
# What a designer saw: every press of the run key on the sheet, taken or refused, wrote
# the live line `ase::ui::run_for_current` into the session log (the key table wrote it
# when the key's command came back, and that command only notes the press). Tools >
# Replay action log... ran such a line again: a replay started a run where the session
# had refused the key. The menu entry Tools > Netlist and Run (ASE-L) did the same with
# its own line. Now the press writes nothing at once (ase::ui::run_for_current); the work
# at idle writes the line when it knows (ase::ui::run_for_window, ase::ui::run_key_logged):
# live when the run started, the comment `# refused: ...` when it did not.
#
# Every row reads the session log, so they run with it on (`run_suites.sh --logdir`,
# the full regression's display arm); elsewhere they are one `skip:` line.
#
#   Q1   both arms: a press notes its line and its work takes it; none under a replay
#   L1   a press that starts the run: one live line, no comment
#   L2   the key again during the run: the comment, no live line; the Command window's
#        last line is still the refusal's sentence
#   L3   the menu entry during the run: the comment with the entry's own command
#   L4   the key on a busy editor: the comment; five presses at once: no line more
#   L5   the replay of the part of the log that holds the refused presses: no run
#   L6   the replay of a log of before (the bare live line): no run starts (issue 2257,
#        the third repair pass: a replay starts no simulation), the line says so
#   R1 to R5  the join of the eleventh round, one road where the items meet at the run key
#        (issues 2121 to 2125 with 2126, 2113 to 2115 and 2117): the sentence of a netlist
#        of one level, the key refused on a busy editor, the netlist made whole; a line
#        begun, the key refused, `w`, a wire, a copy given up by `u`; the key taken, the
#        key and the session window's entry refused, the entry taken; the log given again;
#        the key typed inside the wait of a menu's pick
#
# Run:  tests/headless/run_suites.sh --logdir test_run_key_log_line_2125
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set ::T_SCRATCH runkeylog2125
source [file join $here run_doors_fixture_2122.tcl]

if {[catch {

## ── Q1: the queue of the presses whose work is still to do (both arms, no log needed) ──
## A press notes its line; the work that follows takes it. A call of the work that no
## press asked for writes nothing; after a press and its work nothing is left over for
## the next one; a press made while the log writes nothing (a replay) notes no line.
set q1 {}
lappend q1 [t_ans ase::ui::run_key_logged 1 {}] [t_ans ase::ui::run_key_logged 0 {}]
set ::ase::ui::runlines {}
catch {xschem new_schematic switch [xschem get current_win_path]}
t_ans ase::ui::run_for_current
lappend q1 [t_ans set ::ase::ui::runlines]
catch {update} ; t_settle 300
t_until {expr {![t_running]}} 60000
lappend q1 [t_ans set ::ase::ui::runlines]
xschem log_action -suppress push
t_ans ase::ui::run_for_current
xschem log_action -suppress pop
lappend q1 [t_ans set ::ase::ui::runlines]
catch {update} ; t_settle 300
t_until {expr {![t_running]}} 60000
lappend q1 [t_ans set ::ase::ui::runlines] [t_ans xschem get actionlog_suppress]
check "Q1 the work of a press that no press asked for writes no line (taken or refused); a press notes the action's command and its work takes it, so nothing is left for the next press; a press made while the log writes nothing notes an empty line; the log writes lines again after it (answers of the two; the queue after a press; after its work; after a press under a replay's scope; after its work; the scope's depth)"   $q1 [list {} {} ase::ui::run_for_current {} {{}} {} 0]
t_settle 1200

set LOGFN [t_ans xschem get actionlog_filename]
if {!$HAVEX} {
  puts "skip: L1 L2 L3 L4 L5 L6 L7 L8 L9 L0 R1 R2 R3 R4 R5 the run key's line in the session log (no DISPLAY: the key needs the session window)"
} elseif {$LOGFN eq {} || [string match RAISED:* $LOGFN] || ![file exists $LOGFN]} {
  puts "skip: L1 L2 L3 L4 L5 L6 L7 L8 L9 L0 R1 R2 R3 R4 R5 the run key's line in the session log needs the session log (run with --logdir)"
} else {
t_windows
catch {xschem new_schematic switch $cv}
set ::t_l0 0
proc t_mark {} { set ::t_l0 [string length [t_rd $::LOGFN]] }
proc t_tail {} { return [string range [t_rd $::LOGFN] $::t_l0 end] }
## {live lines of the key or the entry; comments of a refused press} in `text`
## (turned by issue 2194's repair pass: a press that starts the run is written as the
## line that names its session, `ase::ui::do_run <session>`, the line of the entry that
## does what the key did; the key's own name is no longer written live, and one that
## were counts as a hundred here, so that it turns every row that reads this red)
proc t_lines {text} {
  return [list [expr {[regexp -all -line {^ase::ui::do_run \S+$} $text]
                      + 100 * [regexp -all -line {^ase::ui::run_for_current( \S+)?$} $text]}] \
               [regexp -all -line {^# refused: ase::ui::run_for_current( \S+)?$} $text]]
}
# (the line that says which window became active, `window <n> activated: <name>`, is written
#  when the window manager hands the keyboard over, and on a loaded machine that can be after
#  the row's own line: it is no line of what a row did, and is left out here)
proc t_ciw_last {} {
  set l {}
  foreach x [split [string trim [.ciw.l.t get 1.0 end]] "\n"] { if {[string trim $x] ne {} && ![regexp {^window [0-9]+ activated: } $x]} { set l $x } }
  return $l
}

## ── L1: a press that starts the run ───────────────────────────────────────────────
t_hold
t_mark
t_callkey $cv ; update
set live [t_until {t_running} 30000]
t_settle 300
set T1 [t_tail]
check "L1 the run key pressed on the sheet starts the session's run: the session log holds\
 the press once, as the live line that names the session (`ase::ui::do_run <session>`,\
 since issue 2194's repair pass; not the key's own name), and no comment of a refused\
 press (the run started; {live lines; comments})" [list $live [t_lines $T1]] {1 {1 0}}

## ── L2: the key again during the run ──────────────────────────────────────────────
t_mark
t_callkey $cv ; update
t_settle 400
set T2 [t_tail]
check "L2 the key pressed again while that run is under way: the session log holds the\
 comment `# refused: ase::ui::run_for_current` and no live line, and the Command window's\
 last line is the refusal's sentence ({live lines; comments}; the comment's line; the\
 Command window's last line names the run under way)" \
  [list [t_lines $T2] [lindex [regexp -inline -line {^# refused: .*$} $T2] 0] \
        [string match {*a simulation is already running for*} [t_ciw_last]]] \
  [list {0 1} {# refused: ase::ui::run_for_current} 1]

## ── L3: the menu entry during the run ─────────────────────────────────────────────
t_mark
set m $main.menubar.tools
if {$main eq {.}} { set m .menubar.tools }
set r3 [t_ans $m invoke [$m index {Netlist and Run (ASE-L)}]]
update ; t_settle 400
set T3 [t_tail]
check "L3 Tools > Netlist and Run (ASE-L) picked while the run is under way: the comment\
 holds the entry's own command, and there is no live line (the pick raised; {live lines;\
 comments}; the comment's line)" \
  [list [string match RAISED:* $r3] [t_lines $T3] [lindex [regexp -inline -line {^# refused: .*$} $T3] 0]] \
  [list 0 {0 1} "# refused: ase::ui::run_for_current $cv"]
set ended [t_release]
t_settle 2200

## ── L4: the key on a busy editor; a key held down ─────────────────────────────────
catch {xschem new_schematic switch $cv}
t_mark
set s0 [xschem get semaphore]
xschem set semaphore [expr {$s0 + 1}]
for {set i 0} {$i < 5} {incr i} { catch {t_callkey $cv} ; catch {update} }
xschem set semaphore $s0
t_settle 300
set T4 [t_tail]
check "L4 the key pressed five times in a row while the editor is busy (a key held down):\
 one comment of a refused press and no live line (the run before it ended; {live lines;\
 comments})" [list $ended [t_lines $T4]] {1 {0 1}}

## ── L5: the replay of the refused presses ─────────────────────────────────────────
## The part of the session log that holds the three refusals (the second press, the
## menu entry, the busy editor), given to Tools > Replay action log... 's own proc with
## the run ended and the simulator not held: it starts no run.
set F5 [file join $scratch refused_part.log]
t_wr $F5 "$T2$T3$T4"
catch {xschem new_schematic switch $cv}
set t0 [t_tally]
set r5 [t_ans replay_action_log_run $F5]
update ; t_settle 1500
t_until {expr {![t_running]}} 60000
set n5 [expr {[lindex [t_tally] 1] - [lindex $t0 1]}]
puts "say: L5 the replayed part holds [llength [split [string trim $T2$T3$T4] \n]] lines, [lindex [t_lines $T2$T3$T4] 1] of them comments of a refused press; the replay answered $r5 and the simulator was handed $n5 deck(s)"
check "L5 the replay of the part of the session log that holds the three refused presses\
 starts no run (the replay's answer; decks the simulator was handed; a run under way)" \
  [list $r5 $n5 [t_running]] {1 0 0}

## ── L6: a log of before ───────────────────────────────────────────────────────────
## Before this issue every press wrote the bare live line. Given again, such a line starts
## no run (issue 2257, the third repair pass: a replay starts no simulation) and says one
## sentence (ase::ui::run_for_current).
t_settle 2200
set F6 [file join $scratch older.log]
t_wr $F6 "ase::ui::run_for_current\n"
catch {xschem new_schematic switch $cv}
set t0 [t_tally]
t_mark
set c6 [.ciw.l.t index end-1c]
set r6 [t_ans replay_action_log_run $F6]
update
t_settle 1500
set run6 [t_running]
t_until {expr {![t_running]}} 60000
t_settle 2200
check "L6 a session log of before this issue (the bare live line of a press) given again: NO\
 run is started (issue 2257, the third repair pass: a replay starts no simulation; until\
 it the run started and ended), the line says its sentence in the Command window, and the\
 replayed press writes no line of its own into this session's log (a replay writes none);\
 no background error (the replay's answer; a run under way; decks the simulator was\
 handed; the sentence, how often; background errors; {live lines; comments} written)" \
  [list $r6 $run6 [expr {[lindex [t_tally] 1] - [lindex $t0 1]}] \
        [regexp -all {was not run again: a replay starts no simulation\. Press Simulation > Netlist and Run to run it\.} [.ciw.l.t get $c6 end]] \
        [llength $::BG] [t_lines [t_tail]]] {1 0 0 1 0 {0 0}}

## ── L7, L8, L9: the verdict is "THIS press's work started the simulator" ────────────
## An error raised AFTER the start still gives the live line (the run ran); work that
## ends by an error BEFORE its verdict leaves no line in the queue for the next press.
## The errors are made by stand-ins of this suite, never by a change of the tree; while
## they stand the errors of the event loop are noted aside (they are still raised).
t_until {expr {![t_running]}} 60000 ; t_settle 500
catch {xschem new_schematic switch $cv} ; update
set ::T_BGQ {}
rename ::bgerror ::t_real_bg
proc ::bgerror {msg} { lappend ::T_BGQ $msg }
rename ::ase::ui::run_started ::t_real_rs
proc ::ase::ui::run_started {key id} { ::t_real_rs $key $id ; error "stand-in: raised after the simulator was started" }
t_hold
t_mark
t_callkey $cv ; update
set live [t_until {t_running} 30000]
t_settle 500
set T7 [t_tail]
rename ::ase::ui::run_started {} ; rename ::t_real_rs ::ase::ui::run_started
check "L7 an error raised after the simulator was started (a stand-in for\
 ase::ui::run_started that does its work and then raises): the run is under way and the\
 session log holds the press as a LIVE line, no comment; the stand-in's error is still\
 raised, once (the run started; {live lines; comments}; errors raised; the error is the\
 stand-in's)" \
  [list $live [t_lines $T7] [llength $::T_BGQ] \
        [string match {stand-in: raised after the simulator was started*} [lindex $::T_BGQ 0]]] {1 {1 0} 1 1}
t_release
t_until {expr {![t_running]}} 60000 ; t_settle 2200
catch {xschem new_schematic switch $cv} ; update
set ::T_BGQ {}
rename ::ase::ui::last_used ::t_real_lu
proc ::ase::ui::last_used {keys} { error "stand-in: raised before the verdict" }
t_mark
t_callkey $cv ; update ; t_settle 500
set q8 [llength $::ase::ui::runlines]
set T8 [t_tail]
rename ::ase::ui::last_used {} ; rename ::t_real_lu ::ase::ui::last_used
rename ::bgerror {} ; rename ::t_real_bg ::bgerror
set ::ase::ui::runlines {}
check "L8 a press whose work ends by an error before its verdict (a stand-in for\
 ase::ui::last_used that raises): no line is left in the queue for the next press, and\
 none is written for it; the error is still raised (lines left in the queue; {live lines;\
 comments}; errors raised)" [list $q8 [t_lines $T8] [llength $::T_BGQ]] {0 {0 0} 1}

## L9: a run started by ANOTHER door inside the key's work is not the key's. A stand-in
## for ase::ui::temp_take presses the session window's Simulation > Netlist and Run once,
## while the key's ase::ui::do_run is on its way, then does its own work: that door starts
## the run, the key's own start is refused (a run is under way), and the key's line is the
## comment.
t_until {expr {![t_running]}} 60000 ; t_settle 2200
catch {xschem new_schematic switch $cv} ; update
set ::t_inner 0
rename ::ase::ui::temp_take ::t_real_tt
proc ::ase::ui::temp_take {args} {
  if {$::t_inner == 1} {
    set ::t_inner 2
    catch {$::gtop.mb.sim invoke [$::gtop.mb.sim index [ase::ui::lbl_netlist_and_run]]}
  }
  return [::t_real_tt {*}$args]
}
t_hold
t_mark
set t0 [t_tally]
set ::t_inner 1
t_callkey $cv ; update
set live [t_until {t_running} 30000]
t_settle 600
set T9 [t_tail]
rename ::ase::ui::temp_take {} ; rename ::t_real_tt ::ase::ui::temp_take
set ended [t_release]
t_until {expr {![t_running]}} 60000 ; t_settle 2200
## (turned by issue 2194's repair pass: the door inside is the session window's entry, and
## the run it started is now ITS live line, once (the netlist's own line, which stood for
## that pick before, is no longer written); the key's own press is still the comment. One
## live line and one comment: a replay starts the one run the session started.)
check "L9 another door pressed inside the key's work (a stand-in for ase::ui::temp_take\
 presses the session window's Netlist and Run once): that door starts the run, one deck\
 is run; the session log holds that entry's live line once, and the key's own press is\
 the comment of a refused press, not a second live line (the door inside was pressed; a\
 run is under way; {live lines that name the session; the key's comments}; the run ended;\
 decks)" \
  [list $::t_inner $live [t_lines $T9] $ended [expr {[lindex [t_tally] 1] - [lindex $t0 1]}]] {2 1 {1 1} 1 1}

## L0: work that no press asked for writes no line: ase::ui::run_for_window called with an
## empty queue starts the run (and is refused during it) and the log holds neither form.
catch {xschem new_schematic switch $cv} ; update
set ::ase::ui::runlines {}
t_hold
t_mark
set t0 [t_tally]
set r0a [t_ans ase::ui::run_for_window $cv] ; update
set live [t_until {t_running} 30000]
t_settle 400
set r0b [t_ans ase::ui::run_for_window $cv] ; update ; t_settle 400
set T0 [t_tail]
set ended [t_release]
t_until {expr {![t_running]}} 60000 ; t_settle 2200
check "L0 ase::ui::run_for_window called with no press before it (an empty queue), once\
 to start the run and once during it: the run starts, the second call is refused, and the\
 session log holds neither a live line nor a comment for them (the run started; {live\
 lines; comments}; the queue; the run ended)" \
  [list $live [t_lines $T0] [llength $::ase::ui::runlines] $ended] {1 {0 0} 0 1}

## ── R: THE JOIN OF THE ELEVENTH ROUND: ONE ROAD WHERE THE ITEMS MEET AT THE RUN KEY ──────
## Item G (issues 2121 to 2125: the key's sentence in each state, its late line in the
## session log), item J (issue 2126: a notice over the session window's status bar is asked
## again when a netlist has been written), item E (issues 2113 to 2115: the keys `w` and
## Shift-L, arms of the same handle_key_press() the run key's gate stands in) and item F
## (issue 2117: `u` on a thing in hand; every other line of the log). The rows read the
## screen and the session log on the way, then the log is given again.
## The bench gets a block for it, and the session a stand-in simulator that fails as a
## simulator does on a deck that calls a block it does not define (the sentence of a
## netlist of one level is said beside a run that failed, issue 2094); it can be held and
## it notes its decks as the fixture's own does.
t_until {expr {![t_running]}} 60000 ; t_settle 500
file mkdir [file join $glib mblk schematic] [file join $glib mblk symbol]
t_wr [file join $glib mblk schematic mblk.sch] "$head\nC {devices/iopin} 100 -100 0 0 {name=p1 lab=A}\nC {devices/iopin} 100 100 0 0 {name=p2 lab=B}\nC {devices/res} 100 0 0 0 {name=R1 value=1k}\nC {devices/lab_pin} 100 -30 0 0 {name=l3 lab=A}\nC {devices/lab_pin} 100 30 0 0 {name=l4 lab=B}\n"
t_wr [file join $glib mblk symbol mblk.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nB 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}\n"
t_wr $SCH "$head\nC {devices/vsource} 0 0 0 0 {name=V1 value=1}\nC {devices/lab_pin} 0 -30 0 0 {name=l1 lab=LP}\nC {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}\nC {glib/mblk} 500 0 0 0 {name=x1}\nC {devices/lab_pin} 460 0 0 0 {name=l5 lab=LP}\nC {devices/lab_pin} 540 0 0 2 {name=l6 lab=0}\n"
set STUBR {#!/bin/sh
deck=
for a in "$@"; do
  if [ -f "$a" ]; then deck="$a"; fi
done
[ -z "$deck" ] && exit 0
case "$deck" in *_ase.spice) echo "$deck" >> @TALLY@ ;; esac
if grep -qi '^x1 ' "$deck" && ! grep -qi '^\.subckt mblk' "$deck"; then
  echo "Error: unknown subckt: x1 in 0 mblk"
  exit 1
fi
out=`grep -E '^[ 	]*write[ 	]' "$deck" | head -1 | sed -e 's/^[ 	]*write[ 	][ 	]*//' -e 's/[ 	]*$//'`
case "$deck" in *_ase.spice)
  n=0
  while [ -f @SLOWRUN@ ] && [ $n -lt 900 ]; do sleep 0.1; n=`expr $n + 1`; done ;;
esac
if [ -n "$out" ]; then cat @RAW@ > "$out"; fi
echo G2122-STUB-RAN
exit 0
}
t_wr [file join $BIN jrsim] [string map [list @RAW@ $RAWF @SLOWRUN@ $SLOWRUN @TALLY@ $TALLY] $STUBR] 0755
catch {ase::sim_register jr2125 [file join $BIN jrsim]}
set st [ase::session_state $gkey] ; dict set st sim_entry {name jr2125} ; ase::session_update $gkey $st
catch {xschem new_schematic switch $cv}
xschem set_modify 0
t_ans xschem reload ; update
xschem zoom_full ; update
set ::netlist_dir $RUND
xschem set netlist_type spice
## the line over the session window's status bar ({}: none in view)
proc t_why {} {
  set w $::gtop.why
  update
  if {![winfo exists $w] || ![winfo ismapped $w]} { return {} }
  return [$w cget -text]
}
## 1 when that line is the sentence of a netlist of one level (issue 2094 owns the words)
proc t_one {} { return [string match {The netlist bench.spice is of one sheet alone: *} [t_why]] }
proc t_len {} { return [string length [t_rd $::LOGFN]] }
proc t_from {n} { return [string range [t_rd $::LOGFN] $n end] }
proc t_live {text} {
  set o {}
  foreach l [split $text \n] { if {[string trim $l] ne {} && [string index $l 0] ne {#}} { lappend o $l } }
  return $o
}
## the decks of ordinary runs the simulator was handed since `::t0`
proc t_decks {} { return [expr {[lindex [t_tally] 1] - [lindex $::t0 1]}] }
proc t_bit {b} { return [expr {([xschem get ui_state] & $b) != 0}] }
## a key, the pointer's move and a click as the editor gets them, at a place of the sheet
proc t_scr {x y} {
  set xo [xschem get xorigin] ; set yo [xschem get yorigin] ; set zm [xschem get zoom]
  return [list [expr {int(round(($x + $xo) / $zm))}] [expr {int(round(($y + $yo) / $zm))}]]
}
set ::t_at {400 300}
proc t_k {k {st 0}} { lassign $::t_at mx my ; xschem callback $::cv 2 $mx $my $k 0 0 $st ; catch {update idletasks} }
proc t_hover {x y} { set ::t_at [t_scr $x $y] ; lassign $::t_at mx my ; xschem callback $::cv 6 $mx $my 0 0 0 0 }
proc t_click {x y} {
  t_hover $x $y ; lassign $::t_at mx my
  xschem callback $::cv 4 $mx $my 0 1 0 0 ; xschem callback $::cv 5 $mx $my 0 1 0 256 ; catch {update idletasks}
}
## the run key pressed once while the editor is busy
proc t_busykey {} {
  set s0 [xschem get semaphore] ; xschem set semaphore [expr {$s0 + 1}]
  catch {t_callkey $::cv} ; catch {update}
  xschem set semaphore $s0 ; t_settle 400
}
set INHAND [expr {256 | 1024 | 8192 | 16384}]   ;# a paste, a text, a symbol or a pin on the pointer

## ── R1 (J and G): the sentence of a netlist of one level, the key refused, the file whole ──
xschem callback $cv 2 0 0 78 0 0 0 ; catch {update idletasks}   ;# the key for a netlist of this level alone
set t0 [t_tally]
$gtop.mb.sim invoke [$gtop.mb.sim index [ase::ui::lbl_run]] ; update
t_until {expr {![t_running]}} 60000 ; t_settle 800
set r1 [list [t_status] [t_one] [t_decks]]
set ROAD0 [t_len] ; set t0 [t_tally]
t_busykey
lappend r1 [t_lines [t_from $ROAD0]] [t_one] [t_decks] [t_status]
catch {xschem new_schematic switch $cv}
[xschem get top_path].menubar invoke Netlist ; catch {update}
t_until {expr {[t_why] eq {}}} 5000
lappend r1 [t_why] [t_status]
check "R1 the key for a netlist of this level alone, then Simulation > Run: the run fails and\
 the sentence of a netlist of one level stands over the session window's status bar; the run\
 key on a busy editor: refused, a comment in the log and no live line, and the sentence still\
 stands, true of the file, beside the red Error; the menu bar's Netlist of the schematic\
 window: the file is whole, the sentence is down at once and the word still reads Error (the\
 word; the sentence; decks; {live lines; comments} of the refused press; the sentence; decks;\
 the word; the line after Netlist; the word)" \
  $r1 [list {Status: Error} 1 1 {0 1} 1 0 {Status: Error} {} {Status: Error}]

## ── R2 (E, F and G): a line begun, the key refused, `w`, a wire, a copy given up by `u` ───
t_settle 1200
set infix_was [expr {[info exists ::infix_interface] ? $::infix_interface : 0}]
set ::infix_interface 0       ;# the user's form: a command starts at its first click
t_k 76 1                      ;# Shift-L
t_click 1000 -400 ; t_hover 1050 -400   ;# a line is begun and hangs on the pointer
set r2 [list [t_bit 4]]
set m2 [t_len]
t_busykey
lappend r2 [t_bit 4] [t_lines [t_from $m2]]
t_k 119                       ;# `w`: the line begun is given up (issue 2115)
lappend r2 [t_bit 4]
t_click 1000 -300 ; t_click 1100 -300 ; t_k 65307 ; t_k 65307
set wsess [xschem get wires]
lappend r2 [expr {$wsess > 0}]
xschem unselect_all ; xschem select instance 0
t_k 99 4 ; t_k 118 4 ; t_hover 1200 -200   ;# Ctrl-c, Ctrl-v: a copy on the pointer
lappend r2 [t_bit $INHAND]
t_k 117                       ;# `u`
lappend r2 [t_bit $INHAND] [expr {[xschem get wires] == $wsess}]
t_k 65307 ; t_k 65307
set ::infix_interface $infix_was
set T2 [t_from $m2]
lappend r2 [regexp -all -line {^xschem undo$} $T2] [regexp -all -line {^# undo:} $T2]
check "R2 Shift-L and a click (a line is begun); the run key on a busy editor: refused, the\
 comment and no live line, and the line is still begun (a refused press takes nothing from\
 the hand); `w`: the line is given up; two clicks and Escape: a wire; a device copied and\
 Ctrl-v (its copy on the pointer), `u`: the copy is given up, the wire stays, and the log\
 holds the comment of that press, not `xschem undo` (line begun; still begun; {live lines;\
 comments}; begun after `w`; a wire drawn; the copy in hand; in hand after `u`; the wire\
 kept; `xschem undo` lines; comments of `u`)" \
  $r2 [list 1 1 {0 1} 0 1 1 0 1 0 1]

## ── R3 (G and J): the key taken; the key and the session window's entry refused; taken ───
t_hold
set m3 [t_len] ; set t0 [t_tally]
t_callkey $cv ; update
set live [t_until {t_running} 30000] ; t_settle 400
set r3 [list $live [t_lines [t_from $m3]] [t_status] [t_why]]
set ROAD1 [t_len]
set m5 [t_len]
t_callkey $cv ; update ; t_settle 400
lappend r3 [t_lines [t_from $m5]] [string match {*a simulation is already running for*} [t_ciw_last]]
set m6 [t_len]
t_ans $gtop.mb.sim invoke [$gtop.mb.sim index [ase::ui::lbl_netlist_and_run]] ; update ; t_settle 400
set T6 [t_from $m6]
lappend r3 [string match {*a simulation is already running for*} [t_why]] [t_status] [t_decks]
set ended [t_release] ; t_settle 2200
lappend r3 $ended [t_why] [t_status]
set m8 [t_len] ; set t0 [t_tally]
t_ans $gtop.mb.sim invoke [$gtop.mb.sim index [ase::ui::lbl_netlist_and_run]] ; update
t_until {expr {[t_decks] >= 1}} 30000
t_until {expr {![t_running]}} 60000 ; t_settle 2200
lappend r3 [t_decks] [t_status] [t_why]
puts "say: R3 the session window's own Netlist and Run in the session log (the entry's own line, by the key's rule since issue 2194): refused -> {[t_live $T6]}; taken -> {[t_live [t_from $m8]]}"
check "R3 the run key on the sheet with the netlist whole: the run starts, the log holds the\
 key's live line once, the word reads Running and no line stands over the bar; the key again:\
 refused, the comment, the Command window's last line names the run; Simulation > Netlist and\
 Run in the session window: refused, its sentence stands over the status bar beside Running\
 and no deck more is run; the run ends: the line is down and the word reads Ready; the entry\
 again: one deck, Ready, no line (started; {live lines; comments}; the word; the line; {live\
 lines; comments} of the second press; the Command window; the refusal over the bar; the\
 word; decks; the run ended; the line; the word; decks of the entry; the word; the line)" \
  $r3 [list 1 {1 0} {Status: Running} {} {0 1} 1 1 {Status: Running} 1 1 {} {Status: Ready} 1 {Status: Ready} {}]

## ── R4 (all four): the log of the road given again ────────────────────────────────────
## From the first refused press (after the failed run of R1, whose own line starts a run)
## to the line of the press that started the run: on the bench as it is on disk the replay
## ends on the session's sheet (the wire; nothing in hand), the two refused presses start
## nothing, and the one taken press's line starts none either (issue 2257, the third repair
## pass: a replay starts no simulation): it says its sentence.
set ROADT [string range [t_rd $LOGFN] $ROAD0 [expr {$ROAD1 - 1}]]
set F4 [file join $scratch road.log]
t_wr $F4 $ROADT
catch {xschem new_schematic switch $cv} ; update
set sess [list [xschem get instances] [xschem get wires]]
xschem set_modify 0
t_ans xschem reload ; update
set base [list [xschem get instances] [xschem get wires]]
set t0 [t_tally] ; set ::BG {} ; set m4 [t_len]
set c4 [.ciw.l.t index end-1c]
set a4 [t_ans replay_action_log_run $F4]
update
t_settle 1500
t_until {expr {![t_running]}} 60000 ; t_settle 2200
catch {xschem new_schematic switch $cv} ; update
puts "say: R4 the replayed part holds [llength [split [string trim $ROADT] \n]] lines; live: {[t_live $ROADT]}"
check "R4 the session log of the road, from the first refused press to the line of the press\
 that started the run, given to Tools > Replay action log... 's own proc on the bench as it is\
 on disk: the replay ends on the session's sheet (the wire is there again, nothing in hand),\
 the refused presses start nothing, and the taken press's line starts NO run either and\
 says its sentence (issue 2257, the third repair pass: a replay starts no simulation;\
 until it that line started one run); no background error (the replay's answer; decks; the\
 sheet is the session's; it differed before the replay; something in hand; background\
 errors; {live lines; comments} of the key in the part; refusals of a run under way said\
 during the replay; the sentence of a run line not run again, how often)" \
  [list $a4 [t_decks] [expr {[list [xschem get instances] [xschem get wires]] eq $sess}] [expr {$base ne $sess}] \
        [t_bit $INHAND] [llength $::BG] [t_lines $ROADT] \
        [regexp -all {a simulation is already running} [t_from $m4]] \
        [regexp -all {was not run again: a replay starts no simulation} [.ciw.l.t get $c4 end]]] [list 1 0 1 1 0 0 {1 2} 0 1]

## ── R5 (G and F, where D's finding F5 lies): the run key typed inside the wait of a pick ──
## Tools > `Insert text` waits at its form. The run key typed meanwhile is answered there
## (the editor is busy): the comment of a refused press. The pick's own line is then not
## written (the log's "already written" flag is one for the session: older, a card of item
## D's receipt, said below and not checked), so the text's start is no line of the log, and
## `u` on the text in hand writes the comment, not `xschem undo`: the log given again takes
## no edit back.
t_until {expr {![t_running]}} 60000 ; t_settle 1200
rename ::enter_text ::t_real_et
proc ::enter_text {args} {
  set ::t_inwait 1
  after 300 { catch {t_callkey $::cv} }
  after 1500 { set ::t_go 1 }
  vwait ::t_go
  set ::tctx::retval hello ; set ::props {} ; return
}
catch {xschem new_schematic switch $cv} ; update
set ::t_go 0 ; set ::t_inwait 0
set m5 [t_len] ; set t0 [t_tally]
set mt [xschem get top_path].menubar.tools
t_ans $mt invoke [$mt index {Insert text}] ; update ; t_settle 400
rename ::enter_text {} ; rename ::t_real_et ::enter_text
set r5 [list $::t_inwait [t_lines [t_from $m5]] [t_decks] [t_bit $INHAND]]
t_k 117
lappend r5 [t_bit $INHAND]
t_k 65307 ; t_k 65307
set T5 [t_from $m5]
lappend r5 [regexp -all -line {^xschem undo$} $T5] [regexp -all -line {^# undo:} $T5]
puts "say: R5 lines of the pick's own command in the log: [regexp -all -line {^xschem place_text} $T5] (0: the key's record took the pick's line; item D's finding F5, older)"
check "R5 the run key typed while Tools > Insert text waits at its form: the press is refused\
 (the editor is busy), the comment and no live line, no deck; the form answered, the text is\
 on the pointer; `u`: it is given up and the log holds the comment of that press, not `xschem\
 undo` (the form waited; {live lines; comments}; decks; the text in hand; in hand after `u`;\
 `xschem undo` lines; comments of `u`)" \
  $r5 [list 1 {0 1} 0 1 0 0 1]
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
