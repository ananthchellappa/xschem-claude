# ISSUES 2257 AND 2258, THE THIRD REPAIR PASS -- A REPLAY STARTS NO SIMULATION, STOPS NONE, AND
# CHANGES NO SETUP UNDER A RUN.
#
# A replay does not wait for a run (issue 2195), and a log is not a whole record of what a
# run is made of. Three rules that let a replayed run line start its run each left a road
# to an end with one setup's name over another setup's results, or to a run on another
# netlist than the session's. Now a replayed run line starts nothing, for every kind of
# session and for a line of an older log; a replayed Stop line stops nothing; and while a
# run is under way in the session's run directory the load's line, the kept state's line
# and the folder's line of a replay are not carried out. Each says one sentence, over the
# session window's status bar and in the Command window, and is counted by the replay
# door's end sentence. By hand, from a script and typed, outside a replay, every one of
# these commands does what it did.
#
#   D2257-X1U1  `ase::ui::replay_under_way` by its proc; the procs of the three rules that
#               were taken out are not there (both arms)
#   D2257-X1U2  the lines of a run and of a stop given again: nothing is started, nothing
#               is written, each says its sentence and is counted; the Stop by hand says
#               what it said (both arms)
#   D2257-X1U4  (the last pass) the run and the stop of a session named `(unsaved)` are
#               written under a name of their own, `ase::ui::unsaved_session_did <entry>
#               <session>`; that line starts nothing and stops nothing by hand, by
#               `source` and at a replay, and says the sentence (both arms)
#   D2257-X1U5  (the last pass) the run key's line of an older log given again with NO
#               session open names Tools > Launch ASE-L (both arms)
#   D2257-X1U3  under a run in the session's run directory the load's line, the kept
#               state's line and the folder's line of a replay are not carried out; by
#               hand they are; with no run under way a replay carries them out (both arms)
#   D2257-S7, SD7, SD8, SD9  kept from the suite of the note, which this pass takes out:
#               the folder's line with no such session; the pick of Save State writes no
#               line; the load's line gives the editor its window back; the replay
#               door's one question names a changed session (SD rows: a display)
#   D2257-X1L1  (the session log on) Launch, Load State, Run Directory, run, `85`, run, Save
#               State, run, by the menus: every run is the SAME live line
#   D2257-X1L2  ... Load State, run, Run Directory, run
#   D2257-X1L3  ... Load State, run, Save State of the same setup
#   D2257-X1L4  (the last pass) ... Load State, run, Stop while it is under way
#   D2257-X1S1  the log of L4, as the product wrote it, given by `source` in a fresh
#               xschem: 0 simulations, the two sentences
#   D2257-X1S2  the run's line and the stop's line as the product wrote them, given by
#               `source` while a run BY HAND is under way: it is not stopped, no second
#               run is started
#   D2257-X1R1  the log of L1 given again in a fresh xschem: 0 simulations, every file of
#               the run directories with its md5 and its time, three sentences, counted 3
#   D2257-X1R2  the log of L2 given again: 0 simulations, the folder set, two sentences
#   D2257-X1R3  the log of L3 given again: 0 simulations, the session named by its kept
#               state, one sentence
#   D2257-X1R4  two sessions in one log (a launched one, one opened on a state view)
#   D2257-X1R5  a session opened on a state view, one run and two, the form the tree
#               writes today; and with one entry of Simulation > LVS changed first
#   D2257-X1R6  a session closed and launched again on the same run directory
#   D2257-X1R7  load, run, load, run, Stop: nothing is started and nothing is stopped
#   D2257-X1R8  an older log's lines: the run key's own name, `Run` on the netlist that
#               is there: 0 simulations, the sentences, nothing left for an idle moment
#   D2257-X1R9  the stand-in simulator HELD: the log of L1 ends as row R1 spells it out
#   D2257-X1R11 (the last pass) the line of Netlist > Recreate given again: the netlist in
#               the run directory keeps its bytes and its time, one sentence, counted
#   D2257-X1R12 (the last pass) TWO SESSIONS, A RUN BY HAND UNDER WAY IN ONE: with the same
#               run directory the other's load and folder lines are held; with another
#               run directory they are carried out; the run is never stopped
#   D2257-X1R10 a run BY HAND under way while a log is given: its Stop line stops nothing,
#               its load, folder and kept state lines are not carried out; the hand's run
#               ends with its own deck under its own setup
#
# The L and R rows read the session log: they run with it on (`run_suites.sh --logdir`,
# the full regression's display arm); elsewhere they are one `skip:` line.
#
# Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_ase_replay_starts_no_simulation_2257
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set ::T_SCRATCH noreplay2257
source [file join $here run_doors_fixture_2122.tcl]
source [file join $here ase_state_lines_fixture_2257.tcl]

if {[catch {

set RDL [file join $scratch rd_loaded]
set RDT [file join $scratch rd_typed]
set RDK [file join $scratch rd_kept]
set RDB1 [file join $scratch rd_b1]
set RDB2 [file join $scratch rd_b2]
file mkdir $RDL $RDT $RDK $RDB1 $RDB2
set ST1 [s_state ngspice_state57 $RDL 41]
set ST2 [s_state ngspice_state63 $RDT 44]
set ST3 [s_state ngspice_state77 $RDL 77]
if {$HAVEX} { s_windows }
t_said_on
s_spy_on
## the sentences, word for word
proc x_run {key {entry {Netlist and Run}}} { return "ase: the simulation of $key was not run again: a replay starts no simulation. Press Simulation > $entry to run it." }
set X_KEY "ase: the simulation asked for by the run key's line was not run again: a replay starts no simulation. Press Simulation > Netlist and Run to run it."
set X_KEYNONE "ase: the simulation asked for by the run key's line was not run again: a replay starts no simulation. No ASE-L session is open for this design: use Tools > Launch ASE-L (or open its ngspice_state view), then press Simulation > Netlist and Run."
proc x_stop {key} { return "ase: Stop was not carried out for $key: a replay stops no simulation. Press Simulation > Stop to stop a run that is under way." }
set X_UNDER ": a simulation is running in its run directory, and a replay changes no setup under a run."
proc x_load {file key} { return "ase: the state $file was not put into $key$::X_UNDER Load it by hand when the run has ended." }
proc x_dir {key dir} { return "ase: the run directory of $key was not moved to $dir$::X_UNDER Set it by hand when the run has ended." }
## a count of the replay door, opened by a row and put back (replay_runs, src/xschem.tcl)
proc t_count_on {} {
  set ::t_door_keep [array get ::replay_runs]
  set ::replay_runs(counting) 1 ; set ::replay_runs(refused) 0
}
proc t_count_off {} { set n $::replay_runs(refused) ; array set ::replay_runs $::t_door_keep ; return $n }
## lines given again by the command a script calls (no door, no count of its own)
proc t_again {name text} {
  set f [t_wr [file join $::scratch $name.log] $text]
  return [t_ans replay_action_log $f]
}
set ::x_starts 0
proc ::x_tr {cmd op} { incr ::x_starts }
trace add execution ::ase::run_deck enter ::x_tr
proc t_files {dir} { return [llength [glob -nocomplain -directory $dir *]] }

## ── D2257-X1U1: the question, and what was taken out ──────────────────────────────────
set ::X_ANS {}
set u [list [t_ans ase::ui::replay_under_way]]
t_again u1 "lappend ::X_ANS \[ase::ui::replay_under_way\]\n"
lappend u $::X_ANS [t_ans ase::ui::replay_under_way]
set gone {}
foreach p {ase::ui::replay_ran_said ase::ui::replay_ran_up ase::ui::replay_serial ase::ui::setup_note_up ase::ui::setup_note_seen
           ase::ui::setup_note_mark ase::ui::setup_note_kept ase::ui::state_line_logged ase::ui::netlist_opts_said ase::netlist_opts_now
           ase::netlist_opts_diff ase::netlist_opt_names} {
  if {[llength [info commands ::$p]]} { lappend gone $p }
}
check "D2257-X1U1 `ase::ui::replay_under_way`: 0 by hand; 1 for a line of a file that\
 `replay_action_log` is giving again; 0 after it. And the procs of the three rules that\
 this pass takes out (the note that decided which run line is live, the mark of one run\
 per replay, the netlist's options on the run's line) are not there (by hand; inside; after;\
 the procs still there)" [list $u $gone] [list {0 1 0} {}]

## ── D2257-X1U2: the lines of a run and of a stop, given again ─────────────────────────
s_launch
t_ans ase::ui::load_state_answered $ukey $ST1
s_spied
set f0 [t_files $RDL] ; set s0 $::x_starts
t_count_on
set ::T_SAID {}
set ra [t_again u2 "[list ase::ui::do_run $ukey]\n[list ase::ui::do_run_existing $ukey]\nase::ui::run_for_current\n[list ase::ui::do_stop $ukey]\n"]
catch {update idletasks}
set n [t_count_off]
set said {}
foreach l $::T_SAID { if {[string match {ase: *a replay st*} $l]} { lappend said $l } }
set again [list $ra [expr {$::x_starts - $s0}] [expr {[t_files $RDL] - $f0}] $said $n [llength $::ase::ui::runlines] [s_spied]]
set ::T_SAID {}
t_ans ase::ui::do_stop $ukey
set byhand $::T_SAID
check "D2257-X1U2 a launched session with a state loaded. Given again (a file handed to\
 `replay_action_log`): the line of Netlist and Run, the line of Run, the run key's own\
 line of an older log and the line of Stop: no simulator is started, no file is made in\
 the run directory, each says its one sentence, the door counts four, no work is left for\
 an idle moment and nothing is written into the log (the key's sentence where the\
 session has no window, as without a display, is the one of no session: row X1U5). THE\
 STOP'S LINE BY HAND says what it\
 said (the answer; simulators started; files made; said; counted; work left; written; by\
 hand)" [list $again $byhand] \
  [list [list {} 0 0 [list [x_run $ukey] [x_run $ukey Run] [expr {$HAVEX ? $X_KEY : $X_KEYNONE}] [x_stop $ukey]] 4 0 {}] \
        [list "ase: no simulation running for this session"]]

## ── D2257-X1U4: the run and the stop of a session named `(unsaved)` ───────────────────
## (the last pass, on the user's answer `replayed-log-starts-no-simulation`: an older xschem
## and a `source` of the log carried out the live lines `ase::ui::do_run <session>` and
## `ase::ui::do_stop <session>` of such a session)
s_launch
t_ans ase::ui::load_state_answered $ukey $ST1
s_spied
set forms {}
foreach d {do_run do_run_existing do_stop} {
  ase::ui::run_line_logged 1 [list ase::ui::$d $ukey] $ukey
  lappend forms [s_spied]
}
set gkey4 glib/bench/ngspice_state57
ase::ui::run_line_logged 1 [list ase::ui::do_run $gkey4] $gkey4
lappend forms [s_spied]
set NRUN [s_runv $ukey] ; set NRUNX [s_runv $ukey do_run_existing] ; set NSTOP [s_runv $ukey do_stop]
set f0 [t_files $RDL] ; set s0 $::x_starts
## (a run under way, as ase::rundir_busy reads it: a stop that was carried out would end it)
set ::execute(pipe,987655) x
ase::session_setattr $ukey run_id 987655
set ::T_SAID {}
set h [list [t_ans {*}$NRUN] [t_ans {*}$NRUNX] [t_ans {*}$NSTOP]]
set hsaid $::T_SAID
set fsrc [t_wr [file join $scratch u4src.log] "$NRUN\n$NRUNX\n$NSTOP\n"]
set ::T_SAID {}
set rs [catch {uplevel #0 [list source $fsrc]} es]
set ssaid $::T_SAID
t_count_on
set ::T_SAID {}
set ra [t_again u4 "$NRUN\n$NRUNX\n$NSTOP\n"]
set n [t_count_off]
set rsaid $::T_SAID
set busy [t_ans ase::rundir_busy $ukey]
unset -nocomplain ::execute(pipe,987655)
ase::session_setattr $ukey run_id {}
set ::T_SAID {}
set NOK4 {glib/nosuch/(unsaved)}
set rn [t_ans ase::ui::unsaved_session_did do_run $NOK4]
set nsaid $::T_SAID
set bad [string match RAISED:* [t_ans ase::ui::unsaved_session_did do_plot $ukey]]
set three [list [x_run $ukey] [x_run $ukey Run] [x_stop $ukey]]
check "D2257-X1U4 THE RUN AND THE STOP OF A SESSION NAMED `(unsaved)` ARE WRITTEN UNDER A NAME\
 OF THEIR OWN: the one writer of a run entry's line writes `ase::ui::unsaved_session_did\
 <entry> <session>` for Netlist and Run, for Run and for Stop of a launched session, and\
 `ase::ui::do_run <session>` for a session opened on a state view. That line, with a run\
 marked under way in the session's run directory, STARTS NOTHING AND STOPS NOTHING BY ANY\
 ROAD: called by hand, given by `source`, given again by `replay_action_log`: each time\
 the three sentences, no simulator started, no file made, the run still under way; the\
 replay counts three. A session that is not open: the one sentence of the run doors. An\
 entry it does not know raises (the lines written; by hand: answers, said; by source:\
 raised, said; given again: answer, said, counted; simulators started; files made; the\
 run after; no session: answer, said; unknown entry raises)" \
  [list $forms [list $h $hsaid] [list $rs $ssaid] [list $ra $rsaid $n] [expr {$::x_starts - $s0}] [expr {[t_files $RDL] - $f0}] $busy \
        [list $rn $nsaid] $bad] \
  [list [list [list live:$NRUN] [list live:$NRUNX] [list live:$NSTOP] [list "live:ase::ui::do_run $gkey4"]] \
        [list {{} {} {}} $three] [list 0 $three] [list {} $three 3] 0 0 run \
        [list {} [list "ase: no ASE-L session named $NOK4 is open in this xschem; the line was not carried out."]] 1]
s_spied

## ── D2257-X1U5: the run key's line of an older log, no session open ───────────────────
s_close_all
t_count_on
set ::T_SAID {}
set ra [t_again u5 "ase::ui::run_for_current\n"]
catch {update idletasks}
set n [t_count_off]
set said {}
foreach l $::T_SAID { if {[string match {ase: *a replay st*} $l]} { lappend said $l } }
check "D2257-X1U5 the run key's own line of an older log (`ase::ui::run_for_current`) given\
 again with NO ASE-L session open for the design: nothing is started, no work is left\
 for an idle moment, the door counts one, and the sentence NAMES THE CURE THAT CAN BE\
 FOLLOWED: Tools > Launch ASE-L (there is no session window to press Netlist and Run in)\
 (the answer; said; counted; work left)" \
  [list $ra $said $n [llength $::ase::ui::runlines]] [list {} [list $X_KEYNONE] 1 0]

## ── D2257-X1U3: a setup's lines under a run in the session's run directory ────────────
s_launch
t_ans ase::ui::load_state_answered $ukey $ST1
s_spied
## (a run under way, as ase::rundir_busy reads it: the session's run and its pipe)
set ::execute(pipe,987654) x
ase::session_setattr $ukey run_id 987654
set busy [t_ans ase::rundir_busy $ukey]
t_count_on
set ::T_SAID {}
set ::X_ANS {}
t_again u3 "lappend ::X_ANS \[[list ase::ui::load_state_replay $ukey $ST2]\]\nlappend ::X_ANS \[[list ase::ui::state_kept_replay $ukey $ST2 glib bench ngspice_state63]\]\nlappend ::X_ANS \[[list ase::ui::set_rundir $ukey $RDT]\]\n"
set n [t_count_off]
set st [ase::session_state $ukey]
set said {}
foreach l $::T_SAID { if {[string match "*$X_UNDER*" $l]} { lappend said $l } }
set under [list $busy $::X_ANS [ase::state_get $st temperature] [ase::state_get $st rundir] [ase::session_path $ukey] $said $n]
## the same two by hand, the run still under way
set ::T_SAID {}
set h1 [t_ans ase::ui::load_state_replay $ukey $ST2]
set h2 [t_ans ase::ui::set_rundir $ukey $RDK]
set st [ase::session_state $ukey]
set said {}
foreach l $::T_SAID { if {[string match "*$X_UNDER*" $l]} { lappend said $l } }
set byhand [list $h1 $h2 [ase::state_get $st temperature] [ase::state_get $st rundir] $said]
## no run under way: a replay carries them out
unset -nocomplain ::execute(pipe,987654)
ase::session_setattr $ukey run_id {}
set ::T_SAID {}
set ::X_ANS {}
t_again u3b "lappend ::X_ANS \[[list ase::ui::load_state_replay $ukey $ST1]\]\nlappend ::X_ANS \[[list ase::ui::set_rundir $ukey $RDT]\]\n"
set st [ase::session_state $ukey]
set said {}
foreach l $::T_SAID { if {[string match "*$X_UNDER*" $l]} { lappend said $l } }
set free [list [t_ans ase::rundir_busy $ukey] $::X_ANS [ase::state_get $st temperature] [ase::state_get $st rundir] $said]
s_spied
check "D2257-X1U3 a launched session with a state loaded (41 degrees, its folder) and a run\
 under way in its run directory. GIVEN AGAIN, the load's line of another state, the kept\
 state's line and the folder's line are not carried out: each answers 0 (the folder's\
 line the folder that stands), the session keeps its temperature, its folder and no\
 state file of its own, each says its one sentence, the door counts three. BY HAND, the\
 run still under way, the load and the folder are done as before and nothing is said.\
 WITH NO RUN UNDER WAY a replay carries both out (under the run: busy, answers,\
 temperature, folder, own state file, said, counted; by hand: answers, temperature,\
 folder, said; no run: busy, answers, temperature, folder, said)" [list $under $byhand $free] \
  [list [list run [list 0 0 $RDL] 41 $RDL {} [list [x_load $ST2 $ukey] [x_load $ST2 $ukey] [x_dir $ukey $RDT]] 3] \
        [list 1 $RDK 44 $RDK {}] \
        [list {} [list 1 $RDT] 41 $RDT {}]]
s_close_all

## ── ROWS KEPT FROM THE SUITE OF THE NOTE (test_ase_run_line_live_by_logged_setup_2257, which
## the third repair pass takes out with the note): what these four hold is not the note's,
## and it stays. They keep their names.
## ── D2257-S7: the folder's line, a session that is not open ───────────────────────────
set NOK glib/bench/no_such_state
set ::T_SAID {}
s_spied
set r [t_ans ase::ui::set_rundir $NOK $RDT]
check "D2257-S7 the folder's line (ase::ui::set_rundir) given a session that is not open in\
 this xschem: the one sentence of the run doors, it answers 0 and does not raise, and\
 nothing is written (its answer; all it said; what it wrote)" \
  [list $r $::T_SAID [s_spied]] \
  [list 0 [list "ase: no ASE-L session named $NOK is open in this xschem; the line was not carried out."] {}]

set DROWS {D2257-SD7 D2257-SD8 D2257-SD9}
if {!$HAVEX} {
  puts "skip: $DROWS the doors of the session window (no DISPLAY: the forms are the session window's)"
} else {
## ── D2257-SD7: Session > Save State, the pick ─────────────────────────────────────────
s_launch
t_ans ase::ui::load_state_answered $ukey $ST1
s_spied
set w [s_pick_save]
set up [winfo exists $w]
set a [s_spied]
catch {s_press $w.btns.cancel}
check "D2257-SD7 Session > Save State picked in the session window: the form comes and the\
 pick writes NO line (the menu's wrapper is told so: a log given again leaves no form\
 open); Cancel closes it and writes nothing (the form came; what the pick wrote; the form\
 after Cancel; what Cancel wrote)" [list $up $a [winfo exists $w] [s_spied]] [list 1 nothing 0 {}]

## ── D2257-SD8: the editor's window round the load's line ──────────────────────────────
## a state that opens the Waveforms window when it is loaded (its `viewer` says open, and
## its run directory holds a results file: the stand-in simulator's own)
set RDV [file join $scratch rd_viewer]
file mkdir $RDV
set STV [s_state ngspice_state65 $RDV 41]
s_launch
set st [ase::state_load $STV]
ase::session_update $ukey $st
if {[winfo exists $utop.tb.temp]} { $utop.tb.temp delete 0 end ; $utop.tb.temp insert 0 41 ; update }
set ranv [s_run]
ase::ui::viewer_snapshot $ukey
set st [ase::session_state $ukey]
set vopen [ase::state_get [ase::state_get $st viewer] open]
ase::state_save $STV $st
s_close_all
s_launch
catch {xschem new_schematic switch $cv} ; update
set w0 [xschem get current_win_path]
set rw [t_ans ase::ui::do_load_state_from $ukey $STV]
set w1 [xschem get current_win_path]
t_settle 600
s_close_all
s_launch
catch {xschem new_schematic switch $cv} ; update
set w2 [xschem get current_win_path]
set rl [t_ans ase::ui::load_state_replay $ukey $STV]
set w3 [xschem get current_win_path]
t_settle 600
puts "say: D2257-SD8 the run that made the results: $ranv; viewer open in the state: $vopen; windows: worker $w0 -> $w1, line $w2 -> $w3"
check "D2257-SD8 a state whose load opens the Waveforms window, loaded into a launched\
 session while the editor stands on the bench's sheet: the worker of the load alone\
 leaves the editor on ANOTHER window (the Waveforms window it opened); the load's line\
 (ase::ui::load_state_replay) gives the editor back the window it stood in, so that the\
 next line of a log lands on the sheet (the state says its viewer is open; the worker's\
 answer; the editor's window after the worker is the bench's; the line's answer; the\
 editor's window after the line is the bench's)" \
  [list $vopen $rw [expr {$w1 eq $w0}] $rl [expr {$w3 eq $w2}]] [list 1 1 0 1 1]
s_close_all
catch {xschem new_schematic switch $cv} ; update

## ── D2257-SD9: the replay door's one question ─────────────────────────────────────────
s_launch
catch {xschem set_modify 0}
set a0 [list [replay_unsaved_due] [llength [replay_unsaved_windows]] [replay_unsaved_names]]
s_temp $ukey 55
set a1 [list [replay_unsaved_due] [expr {[lsearch -exact [replay_unsaved_windows] $utop] >= 0}] [replay_unsaved_names]]
set words [replay_unsaved_words [replay_unsaved_names]]
set seg [t_wr [file join $scratch sd9.log] "[list ase::ui::load_state_replay $ukey $ST1]\n"]
set ::sd9_asked {}
catch {rename ::ask_save ::sd9_real_ask_save}
proc ::ask_save {args} { lappend ::sd9_asked [lindex $args 0] ; return no }
s_type [list replay_action_log_run $seg] ; t_settle 400
rename ::ask_save {} ; catch {rename ::sd9_real_ask_save ::ask_save}
set st [ase::session_state $ukey]
puts "say: D2257-SD9 the question: $::sd9_asked"
check "D2257-SD9 the one question of the door of Tools > Replay action log...: with a\
 launched session that reads as unchanged and no unsaved sheet it is not due; with the\
 session's temperature changed by hand it is due, the session's window is among the\
 windows that hold unsaved work, and the question names the session (`ASE-L setup of\
 bench`); the door typed in the Command window with a log that holds the load's line asks\
 ONCE, and answered No nothing of the log is carried out: the session keeps its unsaved\
 figure (due, windows, names for the clean session; due, the session's window listed, the\
 names; the question's words; questions asked; they are those words; the temperature\
 after No; the session still reads as changed)" \
  [list $a0 $a1 $words [llength $::sd9_asked] [expr {[lindex $::sd9_asked 0] eq $words}] \
        [ase::state_get $st temperature] [ase::session_dirty $ukey]] \
  [list {0 0 {}} [list 1 1 [list {ASE-L setup of bench}]] \
        "This session holds unsaved work (ASE-L setup of bench). A replayed log can load other sheets over it. Replay here anyway?" \
        1 1 55 1]
s_close_all
catch {xschem set_modify 0}
}
s_spy_off

set LOGFN [t_ans xschem get actionlog_filename]
set LOGOK [expr {$LOGFN ne {} && ![string match RAISED:* $LOGFN] && [file exists $LOGFN]}]
set LROWS {D2257-X1L1 D2257-X1L2 D2257-X1L3 D2257-X1L4 D2257-X1S1 D2257-X1S2 D2257-X1R11 D2257-X1R12 D2257-X1R1 D2257-X1R2 D2257-X1R3 D2257-X1R4 D2257-X1R5 D2257-X1R6 D2257-X1R7 D2257-X1R8 D2257-X1R9 D2257-X1R10}
if {!$HAVEX} {
  puts "skip: $LROWS a replay starts no simulation, in the session log and given again (no DISPLAY: the entries are the session window's)"
} elseif {!$LOGOK} {
  puts "skip: $LROWS a replay starts no simulation, in the session log and given again need the session log (run with --logdir)"
} else {
set ::t_l0 0
proc t_mark {} { set ::t_l0 [string length [t_rd $::LOGFN]] }
proc t_tail {} { return [string range [t_rd $::LOGFN] $::t_l0 end] }
proc t_deck {} {
  set l [lindex [split [string trim [t_rd $::TALLY]] "\n"] end]
  if {$l eq {}} { return {none {}} }
  set t {}
  foreach ln [split [t_rd $l] \n] { if {[regexp -nocase {^\s*\.temp} $ln]} { lappend t [string trim $ln] } }
  return [list [file tail [file dirname $l]] $t]
}
proc s_field {temp} {
  if {[winfo exists $::utop.tb.temp]} { $::utop.tb.temp delete 0 end ; $::utop.tb.temp insert 0 $temp ; update }
}
proc t_seg {name text} { return [t_wr [file join $::scratch $name.log] $text] }
set LAUNCH "ase::launch_for_current\n"
s_launch
set LOADL [list ase::ui::load_state_replay $ukey $ST1]
set FOLDL [list ase::ui::set_rundir $ukey $RDT]
set RUNL  [s_runv $ukey]
set STOPL [s_runv $ukey do_stop]

## ── D2257-X1L1: three runs, one of them after a change that writes no line ────────────
s_launch
t_mark
set w [s_pick_load] ; s_choose_view ngspice_state57 ; s_press $w.b.ok
set w [s_pick_rundir] ; s_type_rundir $RDT ; s_press $w.btns.proceed
set ran1 [s_run]
s_field 85
set ran2 [s_run]
set w [s_pick_save] ; s_type_view ngspice_state71 ; s_press $w.btns.proceed
set ran3 [s_run]
set TA [t_tail]
set F71 [file normalize [file join $glib bench ngspice_state71 bench.state]]
set KEPT71 [list ase::ui::state_kept_replay $ukey $F71 glib bench ngspice_state71]
check "D2257-X1L1 a session made by Tools > Launch ASE-L; Session > Load State (41 degrees);\
 Setup > Run Directory…, another folder; Netlist and Run; `85` typed in `Temp`; Netlist and\
 Run; Session > Save State, a new view; Netlist and Run: the three runs are made (the last\
 deck is 85 degrees in the typed folder), and the log holds the load's line, the folder's\
 line, the kept state's line and THREE TIMES THE SAME LIVE LINE of the run\
 (`ase::ui::unsaved_session_did do_run <session>`, the name a launched session's run is\
 written under), with nothing after the session's name: no comment, also for the run\
 after the change that writes no line (the three runs; the last deck's folder and its temperature line; the part of the\
 log)" \
  [list $ran1 $ran2 $ran3 [t_deck] [s_part $TA]] \
  [list {0 1} {0 1} {0 1} {rd_typed {{.temp 85}}} [list $LOADL $FOLDL $RUNL $RUNL $KEPT71 $RUNL]]

## ── D2257-X1L2: load, run, folder, run ────────────────────────────────────────────────
s_launch
t_mark
set w [s_pick_load] ; s_choose_view ngspice_state57 ; s_press $w.b.ok
set ran1 [s_run]
set w [s_pick_rundir] ; s_type_rundir $RDT ; s_press $w.btns.proceed
set ran2 [s_run]
set TB [t_tail]
check "D2257-X1L2 ...Load State; Netlist and Run; Run Directory…, another folder; Netlist and\
 Run: the log holds four live lines (the runs; the last deck's folder and its temperature\
 line; the part of the log)" \
  [list $ran1 $ran2 [t_deck] [s_part $TB]] \
  [list {0 1} {0 1} {rd_typed {{.temp 41}}} [list $LOADL $RUNL $FOLDL $RUNL]]

## ── D2257-X1L3: load, run, Save State of the same setup ───────────────────────────────
s_launch
t_mark
set w [s_pick_load] ; s_choose_view ngspice_state57 ; s_press $w.b.ok
set ran1 [s_run]
set w [s_pick_save] ; s_type_view ngspice_state72 ; s_press $w.btns.proceed
set TC [t_tail]
set F72 [file normalize [file join $glib bench ngspice_state72 bench.state]]
set KEPT72 [list ase::ui::state_kept_replay $ukey $F72 glib bench ngspice_state72]
check "D2257-X1L3 ...Load State; Netlist and Run; Session > Save State, a new view, nothing\
 changed: the load's line, the run's live line, the kept state's line (the run; the part\
 of the log)" [list $ran1 [s_part $TC]] [list {0 1} [list $LOADL $RUNL $KEPT72]]

## ── D2257-X1L4: load, run, Stop while the run is under way ────────────────────────────
s_launch
t_mark
set w [s_pick_load] ; s_choose_view ngspice_state57 ; s_press $w.b.ok
t_hold
s_menu sim [ase::ui::lbl_netlist_and_run]
set live [t_until {s_urunning} 30000]
s_menu sim [ase::ui::lbl_stop]
set ended [t_until {expr {![s_urunning]}} 30000] ; t_settle 800
catch {file delete $::SLOWRUN}
catch {t_until {expr {!$::ase::ui::kbdback}} 8000} ; t_settle 800
catch {xschem new_schematic switch $::cv} ; catch {update}
set TD [t_tail]
set pd [s_part $TD]
## the run's line and the stop's line AS THE PRODUCT WROTE THEM (rows X1S1 and X1S2 give
## these, not lines the suite made up)
set RUNW [lindex $pd 1] ; set STOPW [lindex $pd 2]
check "D2257-X1L4 ...Load State; Netlist and Run; Simulation > Stop while the run is under\
 way: the log holds the load's line, the run's line and the stop's line, both under the\
 name that starts and stops nothing (`ase::ui::unsaved_session_did do_run <session>`,\
 `... do_stop <session>`) (the run was under way; it ended at the Stop; the part of the\
 log)" [list $live $ended $pd] [list 1 1 [list $LOADL $RUNL $STOPL]]
s_close_all

## ── D2257-X1R1 to R10: given again in a FRESH xschem ──────────────────────────────────
## A second xschem makes its own copy of the bench and its own stand-in simulator, stands
## on the bench with NO session, and is handed each part through the door of Tools >
## Replay action log... . The state files and the run directories are this xschem's (the
## lines name them by their full paths). What a step does before the door is given its
## part is said at the step.
set FOUT [file join $scratch fresh.out]
set FPR  [file join $scratch fresh_probe.tcl]
set BKEY glib/bench/ngspice_state63
set LOAD2 [list ase::ui::load_state_replay $ukey $ST2]
set LOAD3 [list ase::ui::load_state_replay $ukey $ST3]
set KEPT2 [list ase::ui::state_kept_replay $ukey $ST2 glib bench ngspice_state63]
set TWO "$LAUNCH[list ase::open_state glib bench ngspice_state63]\n$LOADL\n[list ase::ui::set_rundir $BKEY $RDB1]\n$RUNL\n$FOLDL\n[list ase::ui::set_rundir $BKEY $RDB2]\n[list ase::ui::do_run $BKEY]\n[list ase::ui::set_rundir $BKEY $RDB1]\n$RUNL\n"
set STEPS [list \
  road    [t_seg seg_road "$LAUNCH$TA"] \
  folder  [t_seg seg_folder "$LAUNCH$TB"] \
  kept    [t_seg seg_kept "$LAUNCH$TC"] \
  two     [t_seg seg_two $TWO] \
  view1   [t_seg seg_view1 "[list ase::ui::do_run $BKEY]\n"] \
  view2   [t_seg seg_view2 "[list ase::ui::do_run $BKEY]\n[list ase::ui::do_run $BKEY]\n"] \
  viewtick [t_seg seg_viewtick "[list ase::ui::do_run $BKEY]\n"] \
  closed  [t_seg seg_closed "$LAUNCH$LOADL\n$RUNL\n[list ase::ui::close_request $ukey]\n$LAUNCH$LOAD3\n$RUNL\n"] \
  stop    [t_seg seg_stop "$LAUNCH$LOADL\n$RUNL\n$LOAD2\n$RUNL\n$STOPL\n"] \
  older   [t_seg seg_older "$LAUNCH$LOADL\nase::ui::run_for_current\n[list ase::ui::do_run_existing $ukey]\n"] \
  roadheld [t_seg seg_roadheld "$LAUNCH$TA"] \
  byhand  [t_seg seg_byhand "$STOPL\n$LOAD2\n$FOLDL\n$KEPT2\n$RUNL\n"] \
  bysource [t_seg seg_bysource "$LAUNCH$TD"] \
  srchand [t_seg seg_srchand "$STOPW\n$RUNW\n"] \
  recreate [t_seg seg_recreate "[list ase::ui::do_netlist_recreate $BKEY]\n"] \
  twosame [t_seg seg_twosame "$LOAD2\n$FOLDL\n$RUNL\n[list ase::ui::do_stop $BKEY]\n"] \
  twoother [t_seg seg_twoother "$LOAD2\n$FOLDL\n$RUNL\n[list ase::ui::do_stop $BKEY]\n"]]
t_wr $FPR [string map [list @HERE@ $here @OUT@ $FOUT @STEPS@ $STEPS @UKEY@ $ukey @BKEY@ $BKEY @RDB@ $RDK \
                         @DIRS@ [list $RDL $RDT $RDK $RDB1 $RDB2] @ST1@ $ST1 @RDL@ $RDL] {
set here {@HERE@}
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set ::T_SCRATCH noreplay2257fresh
source [file join $here run_doors_fixture_2122.tcl]
source [file join $here ase_state_lines_fixture_2257.tcl]
set ::f_said {}
set out {}
## the decks handed to the stand-in simulator since line `n0` of its tally: folder and
## temperature line of each
proc f_decks {n0} {
  set o {}
  foreach l [lrange [split [string trim [t_rd $::TALLY]] "\n"] $n0 end] {
    if {$l eq {}} { continue }
    set t {}
    foreach ln [split [t_rd $l] \n] { if {[regexp -nocase {^\s*\.temp} $ln]} { lappend t [string trim $ln] } }
    lappend o [list [file tail [file dirname $l]] $t]
  }
  return $o
}
proc f_tally_n {} { return [llength [split [string trim [t_rd $::TALLY]] "\n"]] }
## every file of the run directories: its name, its time, its md5
proc f_snap {} {
  set o {}
  foreach d {@DIRS@} {
    set fs {}
    catch {set fs [exec find $d -type f]}
    foreach f [lsort [split [string trim $fs] \n]] {
      if {$f eq {}} { continue }
      lappend o [list $f [file mtime $f] [lindex [exec md5sum $f] 0]]
    }
  }
  return $o
}
## which of the rule's sentences a line is
proc f_kind {l} {
  if {[string match {ase: the simulation asked for by the run key's line was not run again: a replay starts no simulation.*} $l]} { return key }
  if {[regexp {^ase: the simulation of (\S+) was not run again: a replay starts no simulation\. Press Simulation > (.*) to run it\.$} $l -> k e]} {
    return [expr {$e eq {Run} ? "runx:$k" : "run:$k"}]
  }
  if {[regexp {^ase: Stop was not carried out for (\S+): a replay stops no simulation\.} $l -> k]} { return stop:$k }
  if {[regexp {^ase: the netlist of (\S+) was not written again: a replay writes no netlist\. Press Simulation > Netlist > Recreate to write it\.$} $l -> k]} { return netl:$k }
  if {[string match {ase: the state * was not put into *: a simulation is running in its run directory, and a replay changes no setup under a run.*} $l]} { return state }
  if {[string match {ase: the run directory of * was not moved to *: a simulation is running in its run directory, and a replay changes no setup under a run.*} $l]} { return folder }
  return {}
}
if {[catch {
  s_windows
  s_close_all
  catch {rename ::ciw_echo ::ciw_echo_f}
  proc ::ciw_echo {line {tag {}}} { lappend ::f_said $line ; return }
  t_said_on
  set ::f_starts 0
  proc ::f_tr_r {cmd op} { incr ::f_starts }
  trace add execution ::ase::run_deck enter ::f_tr_r
  set ukey {@UKEY@}
  set bkey {@BKEY@}
  proc f_busy {} {
    foreach k [list $::ukey $::bkey] { if {[ase::session_exists $k] && [ase::ui::run_busy $k] ne {}} { return 1 } }
    return 0
  }
  foreach {name seg} {@STEPS@} {
    s_close_all
    catch {file delete $SLOWRUN}
    catch {xschem new_schematic switch $cv} ; update
    set hand {}
    ## a state view of this xschem's own bench, for the session that is opened on it
    if {$name in {two view1 view2 viewtick recreate twoother}} { s_state ngspice_state63 {@RDB@} 44 }
    ## (the state view's session in the SAME run directory as the launched session's state)
    if {$name eq {twosame}} { s_state ngspice_state63 {@RDL@} 44 }
    ## (the form the tree writes today holds no line of the opening: the designer opens
    ## the state view first)
    if {$name in {view1 view2 viewtick recreate}} { ase::open_state glib bench ngspice_state63 ; update }
    set ticked {}
    if {$name eq {viewtick}} {
      set m .menubar.simulation.lvs
      $m invoke [$m index {Top level is a .subckt}] ; update
      set ticked $::top_is_subckt
    }
    if {$name in {roadheld bysource}} { t_hold }
    set st0 $::f_starts ; set tn0 [f_tally_n]
    if {$name eq {byhand}} {
      ## a run BY HAND, held: launch, the load, Netlist and Run, none of them a line of a log
      ase::launch_for_current ; update
      ase::ui::load_state_answered $ukey {@ST1@} ; update
      t_hold
      ase::ui::do_run $ukey
      lappend hand started [t_until {f_busy} 30000]
    }
    if {$name eq {srchand}} {
      ## the same run BY HAND, held; the lines are then given by `source`
      ase::launch_for_current ; update
      ase::ui::load_state_answered $ukey {@ST1@} ; update
      t_hold
      ase::ui::do_run $ukey
      lappend hand started [t_until {f_busy} 30000]
    }
    if {$name in {twosame twoother}} {
      ## a launched session with a state loaded by hand, a session opened on a state view
      ## beside it, and the run of THAT one by hand, held
      ase::launch_for_current ; update
      ase::ui::load_state_answered $ukey {@ST1@} ; update
      ase::open_state glib bench ngspice_state63 ; update
      t_hold
      ase::ui::do_run $bkey
      lappend hand started [t_until {f_busy} 30000]
    }
    if {$name eq {recreate}} {
      ## the netlist of the state view's session written BY HAND, and every file of the run
      ## directories made 1000 s older: a netlist written again has another time
      set nb [llength [f_snap]]
      ase::ui::do_netlist_recreate $bkey ; update
      lappend hand netl [expr {[llength [f_snap]] > $nb}]
      foreach e [f_snap] { catch {file mtime [lindex $e 0] [expr {[clock seconds] - 1000}]} }
    }
    set snap0 [f_snap]
    set n0 [llength $::f_said] ; set ::T_SAID {}
    set ans {}
    if {$name in {bysource srchand}} {
      ## NOT the replay door: the file handed to `source`, as a script or a typed line does
      set rc [catch {uplevel #0 [list source $seg]} e]
    } else {
      set rc [catch {set ans [replay_action_log_run $seg]} e]
    }
    catch {update} ; t_settle 1500
    set left [llength $::ase::ui::runlines]
    set during [expr {$::f_starts - $st0}]
    set utop {} ; catch {set utop [ase::ui::window_for $ukey]}
    set btop {} ; catch {set btop [ase::ui::window_for $bkey]}
    set kinds {}
    foreach l $::T_SAID { set k [f_kind $l] ; if {$k ne {}} { lappend kinds $k } }
    set endsaid {}
    # the door's end sentence names each kind with its count (issue 2299): the counts, added up
    foreach l [lrange $::f_said $n0 end] { if {[regexp {^# replay of \{[^\}]*\}: ([^.]*)\.} $l -> parts_]} { set n 0 ; foreach {m_ k_} [regexp -all -inline {(?:^|; )(\d+) } $parts_] { incr n $k_ } ; lappend endsaid $n } }
    set why {} ; catch {set why [f_kind [ase::ui::status_why_up $ukey]]}
    set bwhy {} ; catch {set bwhy [f_kind [ase::ui::status_why_up $bkey]]}
    set word {} ; catch {set word [$utop.status.stat cget -text]}
    set busy_now [f_busy]
    if {$name in {byhand srchand twosame twoother}} {
      lappend hand busy $busy_now
      catch {file delete $SLOWRUN}
      lappend hand ended [t_until {expr {![f_busy]}} 60000] ; t_settle 1200
    } else {
      catch {file delete $SLOWRUN}
      t_until {expr {![f_busy]}} 60000 ; t_settle 800
    }
    set snap1 [f_snap]
    set dlgs {}
    foreach d {loadst rundir saveas} { if {$utop ne {} && [winfo exists $utop.$d]} { lappend dlgs $d } }
    set st {} ; catch {set st [ase::session_state $ukey]}
    set bst {} ; catch {set bst [ase::session_state $bkey]}
    set title {} ; catch {set title [wm title $utop]}
    set field {} ; catch {set field [$utop.tb.temp get]}
    set bar {} ; catch {set bar [ase::ui::status_text $ukey]}
    set tC {} ; regexp {T=(\S+) C} $bar -> tC
    set sname {} ; regexp {State: (.*)$} $bar -> sname
    lappend out $name [list answer $ans raised $rc \
      stopped [llength [lsearch -all -glob [lrange $::f_said $n0 end] {*STOPPED*}]] \
      starts [expr {$::f_starts - $st0}] during $during left $left dialogs $dlgs \
      said $kinds endsaid $endsaid why $why bwhy $bwhy word $word \
      rundir [file tail [ase::state_get $st rundir]] temp [ase::state_get $st temperature] \
      own [expr {[catch {ase::session_path $ukey} sp] ? {GONE} : ($sp eq {} ? {} : [file tail [file dirname $sp]])}] unsaved [string match {*(unsaved)*} $title] \
      field $field barT $tC state $sname \
      brundir [file tail [ase::state_get $bst rundir]] decks [f_decks $tn0] same [expr {$snap0 eq $snap1}] files [llength $snap0] \
      session [ase::session_exists $ukey] ticked $ticked hand $hand]
    if {$name eq {viewtick}} {
      set m .menubar.simulation.lvs
      $m invoke [$m index {Top level is a .subckt}] ; update
    }
    t_until {expr {![f_busy]}} 60000 ; t_settle 500
  }
} err]} { lappend out RAISED $err }
set f [open {@OUT@} w] ; puts $f $out ; close $f
catch {xschem set_modify 0}
exit 0
}]
catch {file delete $FOUT}
set FBOUND 420
catch {exec timeout -k 10 $FBOUND [info nameofexecutable] --pipe -q --nolog --script $FPR >& [file join $scratch fresh.log]}
set fr [string trim [t_rd $FOUT]]
puts "say: D2257-X1R the fresh xschem answered: $fr"
## (the launcher shows a suite's verdict, its `FAIL:` and its `skip:` lines alone: a builder
## who wants the answers of the fresh xschem names a file for them)
if {[info exists ::env(D2257_MEASURE_OUT)]} { catch {t_wr $::env(D2257_MEASURE_OUT) $fr} }
proc t_fr {name keys} {
  set o {}
  foreach k $keys { if {[catch {dict get [dict get $::fr $name] $k} v]} { set v NO-ANSWER } ; lappend o $k $v }
  return $o
}
set RU run:$ukey
set RB run:$BKEY
check "D2257-X1R1 the log of row X1L1 (a launched session: load, folder, run, `85`, run, Save\
 State, run) given again in a fresh xschem: NO simulation is started, every file of the\
 run directories has the md5 and the time it had, the three run lines each say the\
 sentence, the door's end sentence counts 3, the sentence stands over the session\
 window's status bar and the status word is `Ready`; the load's line, the folder's line\
 and the kept state's line are carried out: the session ends named by its kept state, at\
 85 degrees, in the typed folder; no dialog open, no `replay STOPPED`" \
  [t_fr road {answer raised stopped starts left dialogs said endsaid why word rundir temp own unsaved field barT state decks same}] \
  [set R1END [list answer 1 raised 0 stopped 0 starts 0 left 0 dialogs {} said [list $RU $RU $RU] endsaid 3 why $RU word {Status: Ready} \
        rundir rd_typed temp 85 own ngspice_state71 unsaved 0 field 85 barT 85 state ngspice_state71 decks {} same 1]]
check "D2257-X1R2 the log of row X1L2 (load, run, folder, run) given again there: no simulation,\
 the files as they were, two sentences, counted 2; the folder's line is carried out" \
  [t_fr folder {answer raised stopped starts said endsaid why rundir temp decks same}] \
  [list answer 1 raised 0 stopped 0 starts 0 said [list $RU $RU] endsaid 2 why $RU rundir rd_typed temp 41 decks {} same 1]
check "D2257-X1R3 the log of row X1L3 (load, run, Save State of the same setup) given again\
 there: no simulation, one sentence, counted 1; the kept state's line is carried out: the\
 session is named by its kept state" \
  [t_fr kept {answer raised stopped starts said endsaid own unsaved temp decks same}] \
  [list answer 1 raised 0 stopped 0 starts 0 said $RU endsaid 1 own ngspice_state72 unsaved 0 temp 41 decks {} same 1]
check "D2257-X1R4 TWO SESSIONS IN ONE LOG, a launched one and one opened on a state view, their\
 lines mixed (folders set, a run of the first, a run of the second, a second run of the\
 first): no simulation, three sentences in the log's order, counted 3, each session's\
 window with its own sentence over its bar; every folder's line is carried out" \
  [t_fr two {answer raised stopped starts said endsaid why bwhy rundir brundir decks same}] \
  [list answer 1 raised 0 stopped 0 starts 0 said [list $RU $RB $RU] endsaid 3 why $RU bwhy $RB rundir rd_typed brundir rd_b1 decks {} same 1]
check "D2257-X1R5 A SESSION OPENED ON A STATE VIEW, opened by hand first, and the run's line as\
 the tree writes it today: with ONE run line: no simulation, one sentence, counted 1;\
 with TWO: two sentences, counted 2; and with Simulation > LVS > `Top level is a .subckt`\
 ticked in this xschem first: the same end, nothing made in the run directory (one; two;\
 ticked)" \
  [list [t_fr view1 {answer raised starts said endsaid bwhy decks same}] \
        [t_fr view2 {answer raised starts said endsaid bwhy decks same}] \
        [t_fr viewtick {ticked answer raised starts said endsaid bwhy decks same}]] \
  [list [list answer 1 raised 0 starts 0 said $RB endsaid 1 bwhy $RB decks {} same 1] \
        [list answer 1 raised 0 starts 0 said [list $RB $RB] endsaid 2 bwhy $RB decks {} same 1] \
        [list ticked 1 answer 1 raised 0 starts 0 said $RB endsaid 1 bwhy $RB decks {} same 1]]
check "D2257-X1R6 A SESSION CLOSED AND LAUNCHED AGAIN ON THE SAME RUN DIRECTORY inside the log\
 (launch, load 41 degrees, run, Session > Close, launch, load 77 degrees of the same\
 folder, run): no simulation, two sentences, counted 2, the files of the folder as they\
 were; the session that stands is the second, at 77 degrees, its status word `Ready`" \
  [t_fr closed {answer raised stopped starts said endsaid why word session rundir temp barT decks same}] \
  [list answer 1 raised 0 stopped 0 starts 0 said [list $RU $RU] endsaid 2 why $RU word {Status: Ready} session 1 \
        rundir rd_loaded temp 77 barT 77 decks {} same 1]
check "D2257-X1R7 load, run, load of another state, run, Stop: no simulation is started and\
 none is stopped; two run sentences and the Stop's, counted 3; both loads are carried out" \
  [t_fr stop {answer raised stopped starts said endsaid why temp decks same}] \
  [list answer 1 raised 0 stopped 0 starts 0 said [list $RU $RU stop:$ukey] endsaid 3 why stop:$ukey temp 44 decks {} same 1]
check "D2257-X1R8 AN OLDER LOG'S LINES: the run key's own name (as a log of before issue 2194's\
 repair pass holds it) and the line of Simulation > Run on the netlist that is there: no\
 simulation, the two sentences, counted 2, and no work left for an idle moment" \
  [t_fr older {answer raised starts left said endsaid decks same}] \
  [list answer 1 raised 0 starts 0 left 0 said [list key runx:$ukey] endsaid 2 decks {} same 1]
check "D2257-X1R9 the log of row X1L1 once more with the stand-in simulator HELD: the end that\
 row X1R1 spells out, field by field (a replay that starts nothing has nothing to wait\
 for). Until the last pass this row compared the held case with the answer of row X1R1's\
 step: a product that stops both replays at one unknown line passed it" \
  [t_fr roadheld {answer raised stopped starts left dialogs said endsaid why word rundir temp own unsaved field barT state decks same}] \
  $R1END
check "D2257-X1R10 A RUN BY HAND UNDER WAY (launch, load 41 degrees, Netlist and Run, the\
 stand-in held) while a log of that session is given: its Stop line stops nothing (the\
 run is still under way after the replay), its load's line, its folder's line and its\
 kept state's line are not carried out, its run line starts nothing: five sentences,\
 counted 5; let go, the hand's run ends: ONE deck, at 41 degrees, in the loaded folder,\
 and the session reads 41 degrees there (the hand's run; the rest)" \
  [t_fr byhand {hand answer raised stopped starts said endsaid rundir temp own decks}] \
  [list hand {started 1 busy 1 ended 1} answer 1 raised 0 stopped 0 starts 1 \
        said [list stop:$ukey state folder state $RU] endsaid 5 rundir rd_loaded temp 41 own {} decks {{rd_loaded {{.temp 41}}}}]
check "D2257-X1S1 THE LOG OF ROW X1L4, AS THE PRODUCT WROTE IT (launch, load, the run, the\
 Stop), GIVEN BY `source` in a fresh xschem, the stand-in simulator held: NO simulation\
 is started (a `source` is no replay door: the lines themselves start nothing), the\
 run's line and the stop's line each say the sentence, nothing is counted (no door), the\
 load is carried out, no file of the run directories changed" \
  [t_fr bysource {raised stopped starts left said endsaid why temp decks same}] \
  [list raised 0 stopped 0 starts 0 left 0 said [list $RU stop:$ukey] endsaid {} why stop:$ukey temp 41 decks {} same 1]
check "D2257-X1S2 A RUN BY HAND UNDER WAY (launch, load 41 degrees, Netlist and Run, the\
 stand-in held), then the stop's line and the run's line AS THE PRODUCT WROTE THEM in row\
 X1L4 given by `source`: the hand's run is NOT stopped (still under way after the lines)\
 and no second run is started; let go, the hand's run ends: ONE deck, at 41 degrees (the\
 hand's run; the rest)" \
  [t_fr srchand {hand raised stopped starts said endsaid decks}] \
  [list hand {started 1 busy 1 ended 1} raised 0 stopped 0 starts 1 said [list stop:$ukey $RU] endsaid {} decks {{rd_loaded {{.temp 41}}}}]
check "D2257-X1R11 THE LINE OF Simulation > Netlist > Recreate GIVEN AGAIN (the user's answer of\
 13 December 2026: a replay holds Netlist > Recreate too). A session opened on a state\
 view, its netlist written by hand, every file of its run directory made 1000 s older;\
 then the line `ase::ui::do_netlist_recreate <session>` through the replay door: the\
 netlist file has the bytes and the time it had (every file of the run directories:\
 name, time, md5), one sentence with the cure, counted 1, over the session's bar (the\
 netlist by hand; the rest)" \
  [t_fr recreate {hand answer raised stopped starts said endsaid bwhy decks same}] \
  [list hand {netl 1} answer 1 raised 0 stopped 0 starts 0 said netl:$BKEY endsaid 1 bwhy netl:$BKEY decks {} same 1]
check "D2257-X1R12 TWO SESSIONS, A RUN BY HAND UNDER WAY IN ONE OF THEM (a launched session with\
 a state loaded, 41 degrees; a session opened on a state view beside it, its run by hand,\
 held), then four lines through the replay door: the launched session's load of another\
 state, its folder's line, its run line, and the Stop line of the state view. THE STATE\
 VIEW IN THE SAME RUN DIRECTORY: all four are held, four sentences, the launched session\
 keeps 41 degrees and its folder. THE STATE VIEW IN ANOTHER RUN DIRECTORY: the load and\
 the folder's line are carried out (44 degrees, the typed folder), the run line and the\
 Stop are held, two sentences. Both ways the state view's run is still under way after\
 the replay and ends, let go, with its ONE deck (same folder; another folder)" \
  [list [t_fr twosame {hand answer raised stopped starts said endsaid why bwhy rundir temp decks}] \
        [t_fr twoother {hand answer raised stopped starts said endsaid why bwhy rundir temp decks}]] \
  [list [list hand {started 1 busy 1 ended 1} answer 1 raised 0 stopped 0 starts 1 said [list state folder $RU stop:$BKEY] endsaid 4 \
              why $RU bwhy stop:$BKEY rundir rd_loaded temp 41 decks {{rd_loaded {{.temp 44}}}}] \
        [list hand {started 1 busy 1 ended 1} answer 1 raised 0 stopped 0 starts 1 said [list $RU stop:$BKEY] endsaid 2 \
              why $RU bwhy stop:$BKEY rundir rd_typed temp 44 decks {{rd_kept {{.temp 44}}}}]]
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
catch {s_spy_off}
catch {file delete $SLOWRUN}
if {[llength $::BG]} { puts "FAIL: background errors: $::BG : FAIL" ; incr fail }
if {$fail} {
  puts "OVERALL: $fail FAILED ($npass checks passed)"
  puts "RESULT: FAILED ($fail)"
  exit 1
}
puts "OVERALL: ok ($npass checks)"
puts "RESULT: ALL PASS ($npass checks)"
exit 0
