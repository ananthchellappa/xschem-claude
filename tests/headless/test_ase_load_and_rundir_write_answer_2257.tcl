# ISSUE 2257 -- Session > `Load State` AND Setup > `Run Directory…` WRITE WHAT THEY WERE
# ANSWERED WITH INTO THE SESSION LOG, AND NOTHING WHEN THEY ONLY OPEN OR ARE GIVEN UP.
#
# Each of the two entries of the ASE-L window returned when its dialog was up, so the
# wrapper of the menu's pick wrote the OPENING (`ase::ui::load_state_dialog <session>`,
# `ase::ui::rundir_dialog <session>`); the log given again left both dialogs standing open
# and loaded no state. Now the opening is no line, the load is the line
# `ase::ui::load_state_replay <session> <state file>` (the run directory's line was there:
# `ase::ui::set_rundir <session> <folder>`), and a session made by Tools > `Launch ASE-L`
# whose loaded state is a line of the log has live run lines from that line on.
#
#   D2257-U1   the load's line given a session that is not open: the one sentence, no raise
#   D2257-U2   ... given a state file that is not there: it raises with one sentence, the
#              session is as it was
#   D2257-U2b  ... given a file that is no state: the loader's own sentence, and it raises
#   D2257-U3   ... given a state that is there: loaded, the editor's window as it was, no
#              line written
#   D2257-U4   the load of the dialog's `OK` writes the line; a load that fails writes none;
#              the run's line of the launched session is the same live line before and after
#   D2257-U4b  the same load in a session opened on a state view: the line names that
#              session and the loaded file; its own state file is kept
#   D2257-U5   the load's line through the replay's door in this xschem, both arms: a
#              file that is not there stops the log; a state that is there is loaded
#   D2257-D1   (a display) Session > Load State picked and given up by Cancel: no line
#   D2257-D2   ... a state chosen, OK: the load's line alone
#   D2257-D3   ... over unsaved edits of the session: the question given up writes nothing
#              and loads nothing; answered OK it loads and writes the line
#   D2257-D4   Setup > Run Directory… picked and given up, OK on the folder that stands, OK
#              on another folder: the folder's line at the last alone
#   D2257-L1   (the session log on) the card's session: a launched session, Load State, Run
#              Directory, Netlist and Run: three live lines, no opening
#   D2257-T1   the door's name typed in the Command window: written as typed, as before
#   D2257-R1   that part given again in a fresh xschem: the state loaded, the folder set,
#              no simulation started (the run's line says its sentence), no dialog left
#              open, on the bench's sheet
#   D2257-R2   a log of before (the two openings): it replays as it did, two dialogs up
#   D2257-R3   the state file not there at the replay: the replay stops at that line, with
#              the sentence; no run, the folder's line after it not carried out
#   D2257-R4   the run directory not there at the replay: the replay goes on, the folder
#              is the session's and is there, empty (no simulation is started)
#   D2257-R5   the part given where no such session is open: nothing is loaded or run, the
#              replay goes on
#
# The L and R rows read the session log: they run with it on (`run_suites.sh --logdir`,
# the full regression's display arm); elsewhere they are one `skip:` line.
#
# Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_ase_load_and_rundir_write_answer_2257
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set ::T_SCRATCH loadrundir2257
source [file join $here run_doors_fixture_2122.tcl]
source [file join $here ase_state_lines_fixture_2257.tcl]

if {[catch {

set RDL [file join $scratch rd_loaded]
set RDT [file join $scratch rd_typed]
file mkdir $RDL $RDT
set ST1 [s_state ngspice_state57 $RDL 41]
if {$HAVEX} { s_windows }
s_launch
t_said_on
s_spy_on

## ── D2257-U1: the load's line, a session that is not open ─────────────────────────────
set NOK glib/bench/no_such_state
set ::T_SAID {}
set r [t_ans ase::ui::load_state_replay $NOK $ST1]
check "D2257-U1 the line of a load (ase::ui::load_state_replay) given a session that is not\
 open in this xschem: the one sentence of the run doors, it answers 0 and does not raise,\
 and nothing is written (its answer; all it said; what it wrote)" \
  [list $r $::T_SAID [s_spied]] \
  [list 0 [list "ase: no ASE-L session named $NOK is open in this xschem; the line was not carried out."] {}]

## ── D2257-U2: a state file that is not there ──────────────────────────────────────────
set GONE [file join $scratch no_such_view bench.state]
set s0 [ase::state_serialize [ase::session_state $ukey]]
set ::T_SAID {}
set r [t_ans ase::ui::load_state_replay $ukey $GONE]
check "D2257-U2 ...given a state file that is not there: it raises with the one sentence\
 that names the file and the way on, says nothing else, and the session is as it was (its\
 answer; the session's setup unchanged; all it said besides; what it wrote)" \
  [list $r [expr {[ase::state_serialize [ase::session_state $ukey]] eq $s0}] $::T_SAID [s_spied]] \
  [list "RAISED:ase: the state file $GONE is not there; nothing was loaded. Put it back and give the log again in a fresh xschem." 1 {} {}]

## ── D2257-U2b: a file that is no state ────────────────────────────────────────────────
set BAD [t_wr [file join $scratch bad.state] "a b c"]
set ::T_SAID {}
set r [t_ans ase::ui::load_state_replay $ukey $BAD]
check "D2257-U2b ...given a file that is there and is no state: the loader says its own\
 sentence, the line raises, and the session is as it was (its answer; the session's setup\
 unchanged; all it said)" \
  [list $r [expr {[ase::state_serialize [ase::session_state $ukey]] eq $s0}] $::T_SAID] \
  [list "RAISED:ase: the state $BAD was not loaded." 1 \
        [list "ase: malformed state file (odd-length list): $BAD"]]

## ── D2257-U3: a state that is there ───────────────────────────────────────────────────
## (the session is first changed by hand: the line asks nothing about that, by the card:
## no dialog is left open by a log given again. The receipt's finding F1 is about this.)
s_temp $ukey 55
set d0 [ase::session_dirty $ukey]
set w0 [xschem get current_win_path]
s_spied
set r [t_ans ase::ui::load_state_replay $ukey $ST1]
set st [ase::session_state $ukey]
check "D2257-U3 ...given a state that is there, in a session that was changed by hand since\
 its launch (its temperature): it answers 1 and asks nothing, the session holds the file's\
 setup (its run directory, its temperature) and reads as unchanged, the editor stands in\
 the window it stood in, and no line is written (the line was carried out, not written)\
 (changed before; its answer; the run directory; the temperature; changed after; the\
 window as before; what was written)" \
  [list $d0 $r [ase::state_get $st rundir] [ase::state_get $st temperature] [ase::session_dirty $ukey] \
        [expr {[xschem get current_win_path] eq $w0}] [s_spied]] \
  [list 1 1 $RDL 41 0 1 {}]

## ── D2257-U4: the load of the dialog's OK ─────────────────────────────────────────────
s_launch
set RUNL [s_runv $ukey]
set LOADL [list ase::ui::load_state_replay $ukey $ST1]
set before [s_runline]
set bad [t_ans ase::ui::load_state_answered $ukey $GONE]
set badw [s_spied]
set still [s_runline]
set good [t_ans ase::ui::load_state_answered $ukey $ST1]
set goodw [s_spied]
set after [s_runline]
check "D2257-U4 the load the dialog's OK makes (ase::ui::load_state_answered) in a session\
 made by Tools > Launch ASE-L: a load that fails (a file that is not there) answers 0 and\
 writes no line; the load that is done answers 1 and writes the one line\
 `ase::ui::load_state_replay <session> <state file>`. THE RUN'S LINE OF THAT SESSION IS THE\
 SAME LIVE LINE before the load, after the failed one and after the one that was done\
 (`ase::ui::unsaved_session_did do_run <session>`, the name a launched session's run is\
 written under: the last pass; until the third repair pass the line\
 was a comment before the load) (the run line before; the failed load's answer, what it\
 wrote, the run line; the load's answer, what it wrote, the run line)" \
  [list $before $bad $badw $still $good $goodw $after] \
  [list [list live:$RUNL] 0 {} [list live:$RUNL] 1 [list live:$LOADL] [list live:$RUNL]]

## ── D2257-U4b: the same load in a session opened on a state view ──────────────────────
s_close_all
set ST2 [s_state ngspice_state63 $RDT 44]
set tkey [ase::session_key glib bench ngspice_state57]
ase::session_open $tkey $ST1
set TRUNL [list ase::ui::do_run $tkey]
s_spied
ase::ui::run_line_logged 1 $TRUNL $tkey
set tb [s_spied]
set r [t_ans ase::ui::load_state_answered $tkey $ST2]
set tw [s_spied]
ase::ui::run_line_logged 1 $TRUNL $tkey
set ta [s_spied]
set st [ase::session_state $tkey]
check "D2257-U4b the same load in a session that was opened on a state view: it answers 1, the session holds the other state's setup, keeps its own\
 state file, and the one line written names THIS session and the file that was loaded, so\
 that a replay loads what the session loaded (the run line before; the load's answer; what it\
 wrote; the run line after; the temperature; the session's own file is still its view's)" \
  [list $tb $r $tw $ta [ase::state_get $st temperature] [expr {[file normalize [ase::session_path $tkey]] eq $ST1}]] \
  [list [list live:$TRUNL] 1 [list "live:[list ase::ui::load_state_replay $tkey $ST2]"] [list live:$TRUNL] 44 1]
s_close_all

## ── D2257-U5: the lines through the replay's door, in this xschem ─────────────────────
s_launch
set segno [t_wr [file join $scratch u5_no.log] "[list ase::ui::load_state_replay $ukey $GONE]\n[list ase::ui::set_rundir $ukey $RDT]\n"]
set segok [t_wr [file join $scratch u5_ok.log] "$LOADL\n[list ase::ui::set_rundir $ukey $RDT]\n"]
set r1 [t_ans replay_action_log_run $segno]
set st [ase::session_state $ukey]
set u5 [list $r1 [ase::state_get $st rundir] [ase::state_get $st temperature]]
set r2 [t_ans replay_action_log_run $segok]
set st [ase::session_state $ukey]
lappend u5 $r2 [ase::state_get $st rundir] [ase::state_get $st temperature]
s_spied
check "D2257-U5 two small logs given to the door of Tools > Replay action log... in this\
 xschem, with and without a display: the load's line naming a file that is not there and\
 then the folder's line: the door answers 0 and the folder's line is not carried out (the\
 session's run directory and temperature are the launch's); the load's line of a state\
 that is there and then the folder's line: the door answers 1, the state is loaded and\
 the folder set (the door's answer, the run directory, the temperature, twice)" $u5 \
  [list 0 {} 27 1 $RDT 41]

set DROWS {D2257-D1 D2257-D2 D2257-D3 D2257-D4}
if {!$HAVEX} {
  puts "skip: $DROWS the two dialogs of the session window (no DISPLAY: the entries are the session window's)"
} else {
## ── D2257-D1: Session > Load State picked, and given up ───────────────────────────────
s_launch
s_spied
set w [s_pick_load]
set up [winfo exists $w]
set a [s_spied]
s_press $w.b.cancel
check "D2257-D1 Session > Load State picked in the launched session's window: the browser\
 comes and the pick writes NO line (the menu's wrapper is told so); Cancel closes it and\
 writes nothing (the browser came; what the pick wrote; the browser after Cancel; what\
 Cancel wrote)" [list $up $a [winfo exists $w] [s_spied]] [list 1 nothing 0 {}]

## ── D2257-D2: a state chosen, OK ──────────────────────────────────────────────────────
set m0 [xschem get modified]
set w [s_pick_load]
s_spied
set f [s_choose_view ngspice_state57]
s_press $w.b.ok
set st [ase::session_state $ukey]
check "D2257-D2 ...picked again, the state view chosen, OK: the browser goes, the session\
 holds the state, the one line written is `ase::ui::load_state_replay <session> <state\
 file>`, a run line of the session is the live line it was, and the sheet is as it was (the\
 view was listed; the browser after OK; the session's run directory; what was written;\
 the run line; the sheet's modified mark as before)" \
  [list $f [winfo exists $w] [ase::state_get $st rundir] [s_spied] [s_runline] [expr {[xschem get modified] eq $m0}]] \
  [list 1 0 $RDL [list live:$LOADL] [list live:$RUNL] 1]

## ── D2257-D3: over unsaved edits of the session ───────────────────────────────────────
s_launch
s_temp $ukey 55
set w [s_pick_load]
s_choose_view ngspice_state57
s_press $w.b.ok
set box $utop.confirm
set asked [winfo exists $box]
s_spied
if {$asked} { s_press $box.btns.cancel }
set d3 [list $asked [winfo exists $box] [ase::state_get [ase::session_state $ukey] temperature] [s_spied] [s_runline]]
set w [s_pick_load]
s_choose_view ngspice_state57
s_press $w.b.ok
s_spied
set asked2 [winfo exists $box]
if {$asked2} { s_press $box.btns.proceed }
lappend d3 $asked2 [winfo exists $box] [ase::state_get [ase::session_state $ukey] temperature] [s_spied] [s_runline]
check "D2257-D3 Load State with unsaved edits of the session (the temperature changed by\
 hand): OK in the browser asks `Discard unsaved edits ...?`; Cancel there loads nothing and\
 writes nothing; asked again and answered OK the state is loaded and the line is written;\
 the run's line is the same live line after either (the question came; it is gone; the\
 temperature; what was written; the run line; then the same five for the answer OK)" $d3 \
  [list 1 0 55 {} [list live:$RUNL] 1 0 41 [list live:$LOADL] [list live:$RUNL]]

## ── D2257-D4: Setup > Run Directory… ──────────────────────────────────────────────────
set w [s_pick_rundir]
set up [winfo exists $w]
set a [s_spied]
s_press $w.btns.cancel
set d4 [list $up $a [winfo exists $w] [s_spied]]
set w [s_pick_rundir] ; s_spied
s_press $w.btns.proceed
lappend d4 [winfo exists $w] [s_spied]
set w [s_pick_rundir] ; s_spied
s_type_rundir $RDT
s_press $w.btns.proceed
lappend d4 [winfo exists $w] [s_spied] [ase::state_get [ase::session_state $ukey] rundir]
check "D2257-D4 Setup > Run Directory… picked: the dialog comes and the pick writes NO\
 line; Cancel writes nothing; picked again and OK pressed on the folder that stands:\
 nothing; picked again, another folder typed, OK: the one line `ase::ui::set_rundir\
 <session> <folder>` (the dialog came; what the pick wrote; the dialog after Cancel; what\
 Cancel wrote; the dialog after the untouched OK; what it wrote; the dialog after the\
 typed OK; what it wrote; the session's run directory)" $d4 \
  [list 1 nothing 0 {} 0 {} 0 [list "live:[list ase::ui::set_rundir $ukey $RDT]"] $RDT]
}
s_spy_off

set LOGFN [t_ans xschem get actionlog_filename]
set LOGOK [expr {$LOGFN ne {} && ![string match RAISED:* $LOGFN] && [file exists $LOGFN]}]
set LROWS {D2257-L1 D2257-T1 D2257-R1 D2257-R2 D2257-R3 D2257-R4 D2257-R5}
if {!$HAVEX} {
  puts "skip: $LROWS the dialogs' lines in the session log (no DISPLAY: the entries are the session window's)"
} elseif {!$LOGOK} {
  puts "skip: $LROWS the dialogs' lines in the session log need the session log (run with --logdir)"
} else {
set ::t_l0 0
proc t_mark {} { set ::t_l0 [string length [t_rd $::LOGFN]] }
proc t_tail {} { return [string range [t_rd $::LOGFN] $::t_l0 end] }

## ── D2257-L1: the card's session ──────────────────────────────────────────────────────
s_launch
t_mark
set w [s_pick_load]
set f [s_choose_view ngspice_state57]
s_press $w.b.ok
set w [s_pick_rundir]
s_type_rundir $RDT
s_press $w.btns.proceed
set ran [s_run]
set TCARD [t_tail]
set p1 [s_part $TCARD]
puts "say: D2257-L1 the part of the log: $p1"
check "D2257-L1 a session made by Tools > Launch ASE-L; Session > Load State, the state\
 chosen, OK; Setup > Run Directory…, another folder typed, OK; Simulation > Netlist and\
 Run: the session log holds the load's line, the folder's line and the run's LIVE line,\
 and no line of a dialog's opening (the view was listed; the run: it raised, it started;\
 the part of the log)" [list $f $ran $p1] \
  [list 1 {0 1} [list $LOADL [list ase::ui::set_rundir $ukey $RDT] [s_runv $ukey]]]

## ── D2257-T1: the door's name typed in the Command window ─────────────────────────────
t_mark
s_type [list ase::ui::load_state_dialog $ukey] ; t_settle 400
set up [winfo exists $utop.loadst]
catch {s_press $utop.loadst.b.cancel}
set TT1 [s_part [t_tail]]
check "D2257-T1 the door's name typed in the Command window (not the menu's pick): the\
 browser comes, and the typed line is in the session log as typed, as before this issue\
 (the browser came; the part of the log)" [list $up $TT1] \
  [list 1 [list [list ase::ui::load_state_dialog $ukey]]]
s_close_all

## ── D2257-R1 to R5: the parts given again in a FRESH xschem ───────────────────────────
## A second xschem makes its own copy of the bench and its own stand-in simulator (the
## fixture, in a scratch folder of its own), stands on the bench with NO session, and is
## handed each part through the door of Tools > Replay action log... . The state file
## and the run directories are this xschem's (the lines name them by their full paths).
set FOUT [file join $scratch fresh.out]
set FPR  [file join $scratch fresh_probe.tcl]
proc t_seg {name text} { return [t_wr [file join $::scratch $name.log] $text] }
set LAUNCH "ase::launch_for_current\n"
set RDX [file join $scratch rd_not_there]
set RDT2 [file join $scratch rd_typed2]
file mkdir $RDT2
set STEPS [list \
  card      [t_seg seg_card "$LAUNCH$TCARD"] \
  older     [t_seg seg_older "$LAUNCH[list ase::ui::load_state_dialog $ukey]\n[list ase::ui::rundir_dialog $ukey]\n[list ase::ui::set_rundir $ukey $RDT2]\n"] \
  nostate   [t_seg seg_nostate "$LAUNCH[list ase::ui::load_state_replay $ukey $GONE]\n[list ase::ui::set_rundir $ukey $RDT2]\n$RUNL\n"] \
  nodir     [t_seg seg_nodir "$LAUNCH$LOADL\n[list ase::ui::set_rundir $ukey $RDX]\n$RUNL\n"] \
  nosession [t_seg seg_nosession "$LOADL\n[list ase::ui::set_rundir $ukey $RDT2]\n$RUNL\n"]]
t_wr $FPR [string map [list @HERE@ $here @OUT@ $FOUT @STEPS@ $STEPS @UKEY@ $ukey @RDX@ $RDX] {
set here {@HERE@}
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set ::T_SCRATCH loadrundir2257fresh
source [file join $here run_doors_fixture_2122.tcl]
source [file join $here ase_state_lines_fixture_2257.tcl]
set ::f_said {}
set out {}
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
  proc f_busy {} { return [expr {[ase::session_exists $::ukey] && [ase::ui::run_busy $::ukey] ne {}}] }
  foreach {name seg} {@STEPS@} {
    s_close_all
    catch {xschem new_schematic switch $cv} ; update
    set n0 [llength $::f_said] ; set st0 $::f_starts ; set ::T_SAID {}
    set ans {} ; set rc [catch {set ans [replay_action_log_run $seg]} e]
    catch {update} ; t_settle 700
    set ended [t_until {expr {![f_busy]}} 60000] ; t_settle 800
    set utop {} ; catch {set utop [ase::ui::window_for $ukey]}
    set dlgs {}
    foreach d {loadst rundir} { if {$utop ne {} && [winfo exists $utop.$d]} { lappend dlgs $d } }
    set st {} ; catch {set st [ase::session_state $ukey]}
    set deck {} ; catch {set deck [lindex [split [string trim [t_rd $TALLY]] "\n"] end]}
    set stopline {}
    foreach l [lrange $::f_said $n0 end] { if {[string match {*STOPPED*} $l]} { set stopline $l } }
    set nos 0
    foreach l $::T_SAID { if {[string match {ase: no ASE-L session named *} $l]} { incr nos } }
    set held 0
    foreach l $::T_SAID { if {[string match {ase: the simulation of * was not run again: a replay starts no simulation. Press Simulation > Netlist and Run to run it.} $l]} { incr held } }
    set endsaid {}
    # the door's end sentence names each kind with its count (issue 2299): the counts, added up
    foreach l [lrange $::f_said $n0 end] { if {[regexp {^# replay of \{[^\}]*\}: ([^.]*)\.} $l -> parts_]} { set n 0 ; foreach {m_ k_} [regexp -all -inline {(?:^|; )(\d+) } $parts_] { incr n $k_ } ; lappend endsaid $n } }
    catch {xschem new_schematic switch $cv} ; update
    lappend out $name [list answer $ans raised $rc \
      stopped [llength [lsearch -all -glob [lrange $::f_said $n0 end] {*STOPPED*}]] \
      starts [expr {$::f_starts - $st0}] ended $ended dialogs $dlgs \
      session [ase::session_exists $ukey] rundir [ase::state_get $st rundir] temp [ase::state_get $st temperature] \
      deck [expr {$::f_starts - $st0 ? [file tail [file dirname $deck]] : {}}] \
      rdx [file isdirectory {@RDX@}] rdxfiles [llength [glob -nocomplain -directory {@RDX@} *]] nosession $nos stopline $stopline runsaid $held endsaid $endsaid \
      sheet [file tail [xschem get schname]]]
    t_until {expr {![f_busy]}} 60000 ; t_settle 800
  }
} err]} { lappend out RAISED $err }
set f [open {@OUT@} w] ; puts $f $out ; close $f
catch {xschem set_modify 0}
exit 0
}]
catch {file delete $FOUT}
set FBOUND 150
catch {exec timeout -k 10 $FBOUND [info nameofexecutable] --pipe -q --nolog --script $FPR >& [file join $scratch fresh.log]}
set fr [string trim [t_rd $FOUT]]
puts "say: D2257-R the fresh xschem answered: $fr"
proc t_fr {name keys} {
  set o {}
  foreach k $keys { if {[catch {dict get [dict get $::fr $name] $k} v]} { set v NO-ANSWER } ; lappend o $k $v }
  return $o
}
check "D2257-R1 the part of row L1 behind the line of Tools > Launch ASE-L, given again in a\
 fresh xschem that stands on the bench with no session: the session is made, the state is\
 loaded (its temperature), the run directory is the typed one, NO simulation is started\
 (the third repair pass: the run's line says its one sentence, counted 1; until it ONE\
 run was started), no dialog is left open, no `replay STOPPED`, and the replay ends on\
 the bench's sheet" \
  [t_fr card {answer raised stopped starts runsaid endsaid dialogs session rundir temp deck sheet}] \
  [list answer 1 raised 0 stopped 0 starts 0 runsaid 1 endsaid 1 dialogs {} session 1 rundir $RDT temp 41 deck {} sheet bench.sch]
check "D2257-R2 a log of before this issue (the launch, the two OPENINGS, the folder's\
 line), given again there: it replays as it did: the two dialogs stand open, no state is\
 loaded, the folder is set, nothing runs, no `replay STOPPED`" \
  [t_fr older {answer raised stopped starts dialogs rundir temp sheet}] \
  [list answer 1 raised 0 stopped 0 starts 0 dialogs {loadst rundir} rundir $RDT2 temp 27 sheet bench.sch]
check "D2257-R3 the load's line naming a state file that is NOT THERE, then the folder's\
 line and a run line, given again there: the replay STOPS at the load's line with the\
 sentence that names the file; the folder's line after it is not carried out and NO run\
 is started (the door's answer; `replay STOPPED` lines; runs started; the session's run\
 directory; the line that says it)" \
  [t_fr nostate {answer raised stopped starts rundir stopline}] \
  [list answer 0 raised 0 stopped 1 starts 0 rundir {} stopline "# replay STOPPED in {[file join $scratch seg_nostate.log]}: ase: the state file $GONE is not there; nothing was loaded. Put it back and give the log again in a fresh xschem."]
check "D2257-R4 the folder's line naming a run directory that is NOT THERE, then a run\
 line, given again there: the replay goes on, the folder is the session's, and no\
 simulation is started: the run's line says its sentence (the third repair pass; until\
 it the run ran in that folder). The folder is there afterwards and EMPTY: a session\
 whose run directory is set makes the folder, by hand or by a line, as before; no deck\
 and no results are in it (no `replay STOPPED`; runs started; the sentence; the\
 session's run directory; the deck's folder; the folder is there afterwards; files in it)" \
  [t_fr nodir {answer raised stopped starts runsaid rundir deck rdx rdxfiles}] \
  [list answer 1 raised 0 stopped 0 starts 0 runsaid 1 rundir $RDX deck {} rdx 1 rdxfiles 0]
check "D2257-R5 the load's line, the folder's line and a run line given again where NO\
 session of that name is open (no line of a launch before them): nothing is loaded and\
 nothing runs, the load's line, the folder's line and the run's line each say that no such\
 session is open, and the replay goes on to its end (the door's answer; `replay STOPPED` lines; runs\
 started; a session of that name; how often the sentence was said)" \
  [t_fr nosession {answer raised stopped starts session nosession}] \
  [list answer 1 raised 0 stopped 0 starts 0 session 0 nosession 3]
catch {file delete -force $RDX}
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
