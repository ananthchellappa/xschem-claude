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
#   L6   the replay of a log of before (the bare live line): the run starts, as before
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
  puts "skip: L1 L2 L3 L4 L5 L6 L7 L8 L9 L0 the run key's line in the session log (no DISPLAY: the key needs the session window)"
} elseif {$LOGFN eq {} || [string match RAISED:* $LOGFN] || ![file exists $LOGFN]} {
  puts "skip: L1 L2 L3 L4 L5 L6 L7 L8 L9 L0 the run key's line in the session log needs the session log (run with --logdir)"
} else {
t_windows
catch {xschem new_schematic switch $cv}
set ::t_l0 0
proc t_mark {} { set ::t_l0 [string length [t_rd $::LOGFN]] }
proc t_tail {} { return [string range [t_rd $::LOGFN] $::t_l0 end] }
## {live lines of the key or the entry; comments of a refused press} in `text`
proc t_lines {text} {
  return [list [regexp -all -line {^ase::ui::run_for_current( \S+)?$} $text] \
               [regexp -all -line {^# refused: ase::ui::run_for_current( \S+)?$} $text]]
}
proc t_ciw_last {} {
  set l {}
  foreach x [split [string trim [.ciw.l.t get 1.0 end]] "\n"] { if {[string trim $x] ne {}} { set l $x } }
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
 the action's own command once, as a live line, and no comment of a refused press (the\
 run started; {live lines; comments})" [list $live [t_lines $T1]] {1 {1 0}}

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
## Before this issue every press wrote the bare live line. Such a log replays as it did:
## the line presses the key's command, and the run starts.
t_settle 2200
set F6 [file join $scratch older.log]
t_wr $F6 "ase::ui::run_for_current\n"
catch {xschem new_schematic switch $cv}
set t0 [t_tally]
t_mark
set r6 [t_ans replay_action_log_run $F6]
update
t_until {expr {[lindex [t_tally] 1] - [lindex $::t0 1] >= 1}} 30000
t_until {expr {![t_running]}} 60000
t_settle 2200
check "L6 a session log of before this issue (the bare live line of a press) replays as\
 before: the run starts and ends, and the replayed press writes no line of its own into\
 this session's log (a replay writes none); no background error (the replay's answer;\
 decks the simulator was handed; background errors; {live lines; comments} written)" \
  [list $r6 [expr {[lindex [t_tally] 1] - [lindex $t0 1]}] [llength $::BG] [t_lines [t_tail]]] {1 1 0 {0 0}}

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
check "L9 another door pressed inside the key's work (a stand-in for ase::ui::temp_take\
 presses the session window's Netlist and Run once): that door starts the run, one deck\
 is run, and the key's own line in the session log is the comment of a refused press, not\
 a live line (the door inside was pressed; a run is under way; {the key's live lines;\
 comments}; the run ended; decks)" \
  [list $::t_inner $live [t_lines $T9] $ended [expr {[lindex [t_tally] 1] - [lindex $t0 1]}]] {2 1 {0 1} 1 1}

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
