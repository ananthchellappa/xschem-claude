# test_replay_says_refused_run_lines_2195.tcl -- issue 2195: the replay of a session log says
# at its end how many run lines were refused because a run was under way.
#
# A replay does not wait for a run that one of its lines started: the lines of the log run
# back to back, so the second run line met the first run still under way and was refused (`a
# simulation is already running ...`). A log of a session with several runs, given again,
# ended with fewer runs than the session made, and nothing said so at its end. Now the door
# (replay_action_log_run) counts the refusals of a run under way (ase::run_refuse calls
# replay_run_refused) from its start until the work of its file's run lines is done, and
# then says ONE sentence in the Command window. It still does not wait.
#
# ISSUE 2257, THE THIRD REPAIR PASS: A REPLAY STARTS NO SIMULATION. A run line given again
# starts nothing and says one sentence (ase::ui::replay_run_held; the run key's line:
# ase::ui::run_for_current), counted by this door through the same hook. So the rows that
# held "the first run line of a replayed log starts a run and the later ones are refused by
# it" are TURNED: every run line of the log says its sentence (HELD below) and is counted;
# the refusal of a run under way (REFUSED) is what a press BY HAND says, as before.
#
#   U1  both arms: the count is open only while a door counts; a refusal outside a replay is
#       not counted; a door inside a door is counted by the outer one; with nothing refused
#       and no run line's work left the door leaves no timer and says nothing
#   S1  a display: a log of FOUR run lines (the run key's): no run starts, each line says
#       its sentence, and the door says once: 4 requests
#   S2  ...the sentence comes last, after the four and the door's own line, and the count
#       is closed after it
#   S3  a log of ONE run line: no run starts; its sentence, then `1 request`
#   S4  a log whose one run line (the session window's own entry) meets a run BY HAND
#       under way: not run again, the hand's run goes on, `1 request`
#   S5  a log with no run line: nothing is said, no timer is left
#   S6  the key pressed by hand during a run, outside any replay: the refusal's line as
#       before and no sentence of a replay
#
# The fixture is the one of the suites of the run doors (a stand-in simulator that can be
# held). Every wait is a poll with a bound.
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set ::T_SCRATCH replayrefused2195
source [file join $here run_doors_fixture_2122.tcl]

# the door's end sentence names each kind it counted with its own words (issue 2299): run lines
# that a replay did not start, and requests refused because a simulation was already running
set TAIL { A replay starts no simulation, stops none and writes no netlist. The results in the run directory are those of earlier runs, not of this replay.}
set ONE "# replay of {%s}: 1 simulation of ASE-L was not started (its line above says what to press).$TAIL"
set MANY "# replay of {%s}: %d simulations of ASE-L were not started (their lines above say what to press).$TAIL"
set MIXED "# replay of {%s}: 1 simulation of ASE-L was not started (its line above says what to press); 2 requests were refused because a simulation was already running (give them again by hand when that simulation has ended).$TAIL"

## the timers of the door's count that are waiting now
proc t_door_timers {} {
  set n 0
  foreach id [after info] { if {![catch {after info $id} i] && [string match {*replay_runs_end*} [lindex $i 0]]} { incr n } }
  return $n
}

if {[catch {

## ── U1: the count itself (both arms; no run is made) ─────────────────────────────────
set u {}
lappend u [t_ans replay_run_refused] [t_ans set ::replay_runs(refused)] [t_ans set ::replay_runs(counting)]
set F0 [file join $scratch nothing.log]
t_wr $F0 "# xschem action log\nxschem unselect_all\n"
lappend u [t_ans replay_action_log_run $F0] [t_ans set ::replay_runs(counting)] [t_door_timers] [t_ans set ::replay_runs(depth)]
## a door inside a door, and a refusal counted while the outer one runs its file
set FIN [file join $scratch inner.log] ; set FOUT [file join $scratch outer.log]
t_wr $FIN "# xschem action log\nreplay_run_refused\n"
## (issue 2294: the door's line inside a replayed file carries the record of the log's bytes)
t_wr $FOUT "# xschem action log\nset ::T_INNER \[[replay_door_line $FIN [replay_log_record $FIN]]\]\nset ::T_MID \[list \$::replay_runs(counting) \$::replay_runs(refused) \$::replay_runs(depth)\]\n"
set ::T_INNER {} ; set ::T_MID {}
lappend u [t_ans replay_action_log_run $FOUT] $::T_INNER $::T_MID [t_ans set ::replay_runs(depth)]
set said1 [t_ans replay_runs_say]
lappend u $said1 [t_ans set ::replay_runs(counting)] [t_ans replay_runs_say]
check "U1 a refusal outside a replay is not counted (the count is closed); a door over a file with no run line counts nothing, leaves no timer and is closed at its end; a refusal made by a line of a file that a line of the door's file gave to the door is counted by the OUTER door, whose count is still open inside its file and is said once: with a display by the call made here after the door, with no display when the door comes back, so that the call here finds the count closed (issue 2298) (answers: the hook outside a door; refused; counting; the plain door; counting after it; timers it left; doors under way; the outer door; the inner door; {counting refused depth} after the inner one; doors under way at the end; the count said; counting after it; said a second time)" \
  $u [list {} 0 0 1 0 0 0 1 1 {1 1 1} 0 [expr {[info exists ::has_x] && $::has_x ? 1 : 0}] 0 0]
foreach id [after info] { if {![catch {after info $id} i] && [string match {*replay_runs_end*} [lindex $i 0]]} { after cancel $id } }

## ── U2: the bound of the count's wait is what the code counts (both arms) ────────────
## The work of the run lines never done (a stand-in), the bound set to three asks: the count
## is closed after the door's own ask and three more, and no timer is left.
set u2 {}
if {[catch {
  set a0 $::replay_runs(asks) ; set e0 $::replay_runs(every)
  set ::replay_runs(asks) 3 ; set ::replay_runs(every) 20
  rename ::replay_runs_work_left ::t_real_work_left
  set ::t_wl 0
  proc ::replay_runs_work_left {} { incr ::t_wl ; return 1 }
  set r [t_ans replay_action_log_run $F0]
  set open1 $::replay_runs(counting)
  set t0 [clock milliseconds]
  while {$::replay_runs(counting) && [clock milliseconds] - $t0 < 5000} { set ::t_w 0 ; after 30 {set ::t_w 1} ; vwait ::t_w }
  set u2 [list $r $open1 $::t_wl $::replay_runs(counting) [t_door_timers]]
  rename ::replay_runs_work_left {} ; rename ::t_real_work_left ::replay_runs_work_left
  set ::replay_runs(asks) $a0 ; set ::replay_runs(every) $e0
} e]} { set u2 "RAISED:[string range $e 0 120]" }
check "U2 THE BOUND OF THE WAIT IS WHAT THE CODE COUNTS: with the work of the run lines never done and replay_runs(asks) set to 3, the count is open when the door ends, the work is asked about once by the door and three times more, and then the count is closed and no timer is left (the door's answer; the count open at the door's end; asks; the count open after; timers left)" \
  $u2 [list 1 1 4 0 0]

if {!$HAVEX} {
  puts "skip: S1 S2 S3 S4 S5 S6 S7 S8 C1 the run lines of a replayed log and the sentence at its end (no DISPLAY: the run key needs the session window, the sentence the Command window)"
} else {
t_windows
catch {xschem new_schematic switch $cv}
proc t_ciw_mark {} { set ::T_CIW0 [.ciw.l.t index end-1c] }
## the Command window's new lines that are a sentence of the door, or a refusal of a run
## (issue 2257, the third repair pass: HELD is the sentence of a run line of a replay,
## which starts no simulation; REFUSED is the run door's refusal of a press by hand)
proc t_ciw_new {} {
  set out {}
  foreach l [split [.ciw.l.t get $::T_CIW0 end-1c] \n] {
    if {[string match {# replay*} $l]} { lappend out $l } \
    elseif {[string match {*a simulation is already running for*} $l]} { lappend out REFUSED } \
    elseif {[string match {*was not run again: a replay starts no simulation.*} $l]} { lappend out HELD }
  }
  return $out
}
## (code with no count at all counts nothing and has no count open: 0, so that the rows
## that say "as before" are controls there too)
proc t_rr {k} { return [expr {[info exists ::replay_runs($k)] ? $::replay_runs($k) : 0}] }
proc t_count_closed {} { return [expr {[t_rr counting] ne {1}}] }

## ── S1, S2: four run lines, one after the other ──────────────────────────────────────
set F4 [file join $scratch four_runs.log]
t_wr $F4 "# xschem action log\nase::ui::run_for_current\nase::ui::run_for_current\nase::ui::run_for_current\nase::ui::run_for_current\n"
t_hold
set t0 [t_tally]
t_ciw_mark
set r1 [t_ans replay_action_log_run $F4]
update
t_settle 1500
set live [t_running]
set closed [t_until {t_count_closed} 30000]
t_settle 400
set new [t_ciw_new]
puts "say: S1 the Command window after the replay of four run lines: $new"
check "S1 A LOG OF FOUR RUN LINES given to the door: the door answers 1, NO run is under way, the simulator was handed no deck, each of the four lines says that a replay starts no simulation, none is the run door's refusal, and the door says once that 4 requests were not carried out (issue 2257, the third repair pass; until it ONE run was started and three lines were refused by it) (the door's answer; a run under way; decks handed; the lines' sentences; refusals of a run under way; the sentence, how often)" \
  [list $r1 $live [expr {[lindex [t_tally] 1] - [lindex $t0 1]}] [llength [lsearch -all -exact $new HELD]] [llength [lsearch -all -exact $new REFUSED]] [llength [lsearch -all -exact $new [format $MANY $F4 4]]]] \
  [list 1 0 0 4 0 1]
check "S2 the sentence is the LAST of those lines, after the four lines' own sentences (said while the file is carried out) and after the door's own `replayed` line; the count is closed and no timer of it is left (the lines before the door's; the door's line; the last line; the count closed; timers of the count)" \
  [list [lrange $new 0 end-2] [lindex $new end-1] [lindex $new end] $closed [t_door_timers]] \
  [list {HELD HELD HELD HELD} "# replayed action log {$F4}" [format $MANY $F4 4] 1 0]
t_release
t_until {expr {![t_running]}} 60000 ; t_settle 2200

## ── S3: one run line ─────────────────────────────────────────────────────────────────
catch {xschem new_schematic switch $cv}
set F1 [file join $scratch one_run.log]
t_wr $F1 "# xschem action log\nase::ui::run_for_current\n"
set t0 [t_tally]
t_ciw_mark
set r3 [t_ans replay_action_log_run $F1]
update
t_settle 1500
set live3 [t_running]
set closed [t_until {t_count_closed} 30000]
t_settle 400
check "S3 a log of ONE run line: NO run starts (issue 2257, the third repair pass; until it the run started and ended and the door said its `replayed` line alone): the line says its sentence, and the door says after its own line that 1 request was not carried out (the door's answer; a run under way; decks handed; the lines; the count closed)" \
  [list $r3 $live3 [expr {[lindex [t_tally] 1] - [lindex $t0 1]}] [t_ciw_new] $closed] [list 1 0 0 [list HELD "# replayed action log {$F1}" [format $ONE $F1]] 1]

## ── S4: a run line met by a run BY HAND (the session window's own entry) ─────────────
catch {xschem new_schematic switch $cv}
t_hold
t_callkey $cv ; update
set live [t_until {t_running} 30000]
t_settle 300
set FS [file join $scratch session_entry.log]
t_wr $FS "# xschem action log\nase::ui::do_run [list $gkey]\n"
set t0 [t_tally]
t_ciw_mark
set r4 [t_ans replay_action_log_run $FS]
update
set closed [t_until {t_count_closed} 30000]
t_settle 400
set live4 [t_running]
check "S4 a log whose one run line is the session window's own entry, met by a run BY HAND already under way: the line is not run again and says that a replay starts no simulation (issue 2257, the third repair pass; until it the line said the run door's refusal of a run under way), no deck is handed, the hand's run is still under way, and the door says after its own line that 1 request was not carried out (a run under way before; the door's answer; decks handed; the lines; the count closed; the hand's run under way after)" \
  [list $live $r4 [expr {[lindex [t_tally] 1] - [lindex $t0 1]}] [t_ciw_new] $closed $live4] \
  [list 1 1 0 [list HELD "# replayed action log {$FS}" [format $ONE $FS]] 1 1]

## ── S6: the key by hand during the run, outside any replay ───────────────────────────
t_ciw_mark
t_callkey $cv ; update
t_settle 500
check "S6 the run key pressed by hand while that run is under way, outside any replay: the refusal's own line, as before, and no sentence of a replay; nothing is counted (the lines; refusals counted; a count open)" \
  [list [t_ciw_new] [t_rr refused] [t_rr counting]] [list REFUSED 0 0]

## ── S7: the hand's presses while the count is open: the words are true whoever pressed
t_ciw_mark
set r7 [t_ans replay_action_log_run $FS]
t_callkey $cv ; t_callkey $cv
update
set closed [t_until {t_count_closed} 30000]
t_settle 400
check "S7 WHOEVER PRESSED: a log of one run line, which a replay does not run again (issue 2257; until it the line was refused by the run under way), and the run key pressed TWICE BY HAND before the next idle moment, each press refused by the hand's run that is under way: three requests were not carried out while the replay was, and the sentence names each by its kind (issue 2299): 1 simulation not started and 2 requests refused, whoever asked (the door's answer; the lines; the count closed)" \
  [list $r7 [t_ciw_new] $closed] [list 1 [list HELD "# replayed action log {$FS}" REFUSED REFUSED [format $MIXED $FS]] 1]

## ── S8: the older command typed in the Command window counts as the door does ────────
t_ciw_mark
## issue 2257: the door given by hand asks its one question (issue 2240) also when an ASE-L
## session reads as changed, as this suite's session does here; the question is answered
## Yes by a stand-in, and the row says how often it was asked
set due8 [expr {[llength [ase::ui::close_ask_pending]] > 0 || [llength [replay_unsaved_windows]] > 0}]
set ::t_asked8 0
rename ::ask_save ::t_real_ask_save8
proc ::ask_save {args} { incr ::t_asked8 ; return yes }
.ciw.c.e delete 1.0 end ; .ciw.c.e insert end "replay_action_log $FS"
set rc8 [catch {uplevel #0 ciw_exec} e8]
rename ::ask_save {} ; rename ::t_real_ask_save8 ::ask_save
update
set closed [t_until {t_count_closed} 30000]
t_settle 400
check "S8 `replay_action_log <file>` TYPED in the Command window over the same log (issue 2229 calls it the same act as the door): the door's one question about unsaved work is asked once where this session holds some (an ASE-L session that reads as changed counts: issue 2257) and answered Yes; then the run line's sentence (a replay starts no simulation: issue 2257, the third repair pass; until it, the run door's refusal), then the one sentence with the file's name; the count closed, no timer left (raised; the question was due; it was asked as often as it was due; the lines; the count closed; timers)" \
  [list $rc8 [expr {$due8 > 0}] [expr {$::t_asked8 == $due8}] [t_ciw_new] $closed [t_door_timers]] [list 0 1 1 [list HELD [format $ONE $FS]] 1 0]
t_release
t_until {expr {![t_running]}} 60000 ; t_settle 2200

## ── C1: a second door begun while the first's count is open ──────────────────────────
catch {xschem new_schematic switch $cv}
set F2 [file join $scratch two_runs.log]
t_wr $F2 "# xschem action log\nase::ui::run_for_current\nase::ui::run_for_current\n"
t_hold
set t0 [t_tally]
t_ciw_mark
set rc1 [t_ans replay_action_log_run $F2]
set open1 [t_rr counting]
set rc2 [t_ans replay_action_log_run $F0]
set after2 [list [t_rr counting] [t_door_timers]]
update
t_settle 1500
set live [t_running]
## (issue 2257, the third repair pass: a replay starts no simulation, so each of the first
## file's two run lines says its sentence, HELD, while the file is carried out, and both
## are counted; no run is started and no deck is handed)
check "C1 A SECOND DOOR BEGUN AT ONCE, while the count of the first is open (a log of two run lines, then a log with none): the first count is closed there and then, and it is said WITH THE FIRST FILE'S NAME before the second file's line: 2 requests, the two run lines, neither of which a replay runs again (issue 2257, the third repair pass; until it ONE run was started and one line counted); the second door counts nothing and leaves no timer (the doors' answers; the first count open at its end; {count open, timers} after the second; a run under way; decks handed; the lines)" \
  [list $rc1 $open1 $rc2 $after2 $live [expr {[lindex [t_tally] 1] - [lindex $t0 1]}] [t_ciw_new]] \
  [list 1 1 1 {0 0} 0 0 [list HELD HELD "# replayed action log {$F2}" [format $MANY $F2 2] "# replayed action log {$F0}"]]
t_release
t_until {expr {![t_running]}} 60000 ; t_settle 2200

## ── S5: no run line ──────────────────────────────────────────────────────────────────
catch {xschem new_schematic switch $cv}
t_ciw_mark
set r5 [t_ans replay_action_log_run $F0]
check "S5 a log with no run line: the door says its `replayed` line alone, at once, and leaves no timer (the door's answer; the lines; timers it left; a count open)" \
  [list $r5 [t_ciw_new] [t_door_timers] [t_rr counting]] [list 1 [list "# replayed action log {$F0}"] 0 0]
}

} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }

catch {file delete $::SLOWRUN}
catch {xschem set_modify 0}
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
