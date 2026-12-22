# ISSUE 2258 -- A SESSION MADE BY Tools > `Launch ASE-L` AND THEN KEPT BY Session > `Save
# State` IS NAMED IN THE SESSION LOG BY ITS STATE FILE.
#
# Such a session keeps its name `<library>/<cell>/(unsaved)` in this xschem, and the log
# held no line of the save: given again it left the session `(unsaved)`. The first save of
# such a session now writes `ase::ui::state_kept_replay <session> <state file> <library>
# <cell> <view>`. Given again, the line READS the file into the session and the session
# takes the file as its own; it writes no file. (The third repair pass of issue 2257: a
# run's line is the same live line before and after that save, and a replay starts no
# simulation: each run line says its sentence.)
#
#   D2258-U1   the first save of a launched session writes the line; the run's line is the
#              same live line before and after it
#   D2258-U2   a session opened on a state view: its own save and a save to another view
#              write no such line, as before
#   D2258-U3   the line given again in a launched session: the file is read, the session
#              takes it as its own, NO file is written (bytes and time as before)
#   D2258-U4   ... the file not there: it raises, the session stays unsaved, no folder made
#   D2258-U5   ... a session that is not open: the one sentence, no raise
#   D2258-U6   ... a session that has a state file of its own: read, and its own file kept
#   D2258-D1   (a display) Session > Save State in the launched session's window, a new
#              view typed, OK: the line; the title loses `(unsaved)`; the run line is live
#   D2258-D2   ... onto a state that exists: `Overwrite?` given up writes nothing; OK writes
#              the line
#   D2258-L1   (the session log on) the user's own start: launched, set up by hand, run,
#              Save State, run: the first run's live line, the kept line, the second run's
#   D2258-L2   kept through the question of Session > Close (the form waits inside the
#              pick): the kept line, then the close's own line
#   D2258-L3   the first save as the one command of a text of Tools > `Execute TCL command`:
#              the kept line and no line of the text; given again it reads, and writes no file
#   D2258-L4   the same save as a line typed in the Command window: the typed line as typed
#   D2258-R3   that part given again: the session reads the state and is closed, unasked
#   D2258-R1   that part given again in a fresh xschem: no simulation, two sentences; the
#              state file's bytes and time as before; the session named by its state
#   D2258-R2   the kept state's file not there at the replay: the replay stops there, no
#              run, no file or folder made
#
# The L and R rows read the session log: they run with it on (`run_suites.sh --logdir`,
# the full regression's display arm); elsewhere they are one `skip:` line.
#
# Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_ase_kept_state_named_in_log_2258
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set ::T_SCRATCH keptstate2258
source [file join $here run_doors_fixture_2122.tcl]
source [file join $here ase_state_lines_fixture_2257.tcl]

if {[catch {

set RDK [file join $scratch rd_kept]
set RDO [file join $scratch rd_other]
file mkdir $RDK $RDO
set STO [s_state ngspice_state57 $RDO 41]
if {$HAVEX} { s_windows }
## the path a view of the bench gets when it is made
proc s_view_file {view} { return [file join $::glib bench $view bench.state] }
## a launched session set up by hand (what the settings forms would leave): the stand-in
## simulator, a run directory, a transient analysis, and the temperature typed into the
## window's `Temp` field too (a door that starts a run takes that field's text first:
## issue 2121)
proc s_setup {rd} {
  global ukey
  set st [ase::session_state $ukey]
  dict set st rundir $rd
  dict set st temperature 33
  dict set st analyses {{type op enabled 1} {type tran enabled 1 stop 10m step 100u}}
  dict set st sim_entry {name g2122}
  dict set st outputs {{name lp expr lp plot 1 save 0}}
  dict set st save_op_params 0
  ase::session_update $ukey $st
  if {$::HAVEX && [info exists ::utop] && [winfo exists $::utop.tb.temp]} {
    $::utop.tb.temp delete 0 end ; $::utop.tb.temp insert 0 33 ; update
  }
}
proc s_title {} { update ; return [wm title $::utop] }
t_said_on
s_spy_on

## ── D2258-U1: the first save of a launched session ────────────────────────────────────
s_launch
s_setup $RDK
set RUNL [s_runv $ukey]
set F58 [file normalize [s_view_file ngspice_state58]]
set KEPT58 [list ase::ui::state_kept_replay $ukey $F58 glib bench ngspice_state58]
set before [s_runline]
set r [t_ans ase::ui::do_save_state_as $ukey glib bench ngspice_state58]
set w [s_spied]
set after [s_runline]
check "D2258-U1 a session made by Tools > Launch ASE-L, set up by hand, then saved for the\
 first time (the save of the Save State form, view ngspice_state58): the save answers 1,\
 the state's file is there, the session has it as its own, and the one line written is\
 `ase::ui::state_kept_replay <session> <state file> <library> <cell> <view>`; the run's\
 line of the session is the same live line before it and after it (the third repair pass\
 of issue 2257; until it the line before the save was a comment) (the run line before;\
 the save's answer; the file is there; the session's own file; what was written; the run\
 line after)" \
  [list $before $r [file isfile $F58] [expr {[file normalize [ase::session_path $ukey]] eq $F58}] $w $after] \
  [list [list live:$RUNL] 1 1 1 [list live:$KEPT58] [list live:$RUNL]]

## ── D2258-U2: a session opened on a state view ────────────────────────────────────────
s_close_all
set tkey [ase::session_key glib bench ngspice_state57]
ase::session_open $tkey $STO
s_spied
set r1 [t_ans ase::ui::do_save_state_as $tkey glib bench ngspice_state57]
set w1 [s_spied]
set r2 [t_ans ase::ui::do_save_state_as $tkey glib bench ngspice_state61]
set w2 [s_spied]
check "D2258-U2 a session opened on a state view: its save onto its own view and a save\
 to another view each answer 1 and write NO line of a kept state, as before (the answers;\
 what each wrote; the session's own file is still the first)" \
  [list $r1 $w1 $r2 $w2 [expr {[file normalize [ase::session_path $tkey]] eq $STO}]] {1 {} 1 {} 1}

## ── D2258-U3: the line given again ────────────────────────────────────────────────────
s_launch
## (the file is given an old time, so that a write of the same bytes would show too)
file mtime $F58 1000000000
set b0 [s_bytes $F58] ; set m0 [file mtime $F58]
set ::T_SAID {}
s_spied
set r [t_ans ase::ui::state_kept_replay $ukey $F58 glib bench ngspice_state58]
set st [ase::session_state $ukey]
check "D2258-U3 the kept state's line given again in a session newly made by Tools > Launch\
 ASE-L (the default setup): it answers 1, the session holds what the file holds (its run\
 directory, its temperature), has the file as its own, reads as unchanged and is no\
 longer `(unsaved)`; the FILE is as it was, byte for byte and by its time: the line\
 writes no state; and no line is written (its answer; the run directory; the temperature;\
 the session's own file; changed; the unsaved mark; the file's bytes as before; its time\
 as before; what was written)" \
  [list $r [ase::state_get $st rundir] [ase::state_get $st temperature] \
        [expr {[file normalize [ase::session_path $ukey]] eq $F58}] [ase::session_dirty $ukey] \
        [ase::session_getattr $ukey untitled 0] [expr {[s_bytes $F58] eq $b0}] [expr {[file mtime $F58] == $m0}] [s_spied]] \
  [list 1 $RDK 33 1 0 0 1 1 {}]

## ── D2258-U4: the file not there ──────────────────────────────────────────────────────
s_launch
set GONE [file normalize [s_view_file ngspice_state_gone]]
set ::T_SAID {}
set r [t_ans ase::ui::state_kept_replay $ukey $GONE glib bench ngspice_state_gone]
check "D2258-U4 ...given a state file that is not there: it raises with the one sentence\
 of the load's line, the session stays without a state file and `(unsaved)`, and no file\
 or folder of that view is made (its answer; the session's own file; the unsaved mark; the\
 view's folder is there)" \
  [list $r [ase::session_path $ukey] [ase::session_getattr $ukey untitled 0] [file exists [file dirname $GONE]]] \
  [list "RAISED:ase: the state file $GONE is not there; nothing was loaded. Put it back and give the log again in a fresh xschem." {} 1 0]

## ── D2258-U5: a session that is not open ──────────────────────────────────────────────
set NOK glib/bench/no_such_state
set ::T_SAID {}
set r [t_ans ase::ui::state_kept_replay $NOK $F58 glib bench ngspice_state58]
check "D2258-U5 ...given a session that is not open in this xschem: the one sentence that\
 no such session is open, it answers 0 and does not raise (its answer; all it said)" \
  [list $r $::T_SAID] \
  [list 0 [list "ase: no ASE-L session named $NOK is open in this xschem; the line was not carried out."]]

## ── D2258-U6: a session that has a state file of its own ──────────────────────────────
s_close_all
ase::session_open $tkey $STO
set r [t_ans ase::ui::state_kept_replay $tkey $F58 glib bench ngspice_state58]
check "D2258-U6 ...given a session that was opened on a state view: the file's setup is\
 read into it and the session keeps its OWN state file (its answer; the run directory\
 read; the session's own file is still its view's)" \
  [list $r [ase::state_get [ase::session_state $tkey] rundir] [expr {[file normalize [ase::session_path $tkey]] eq $STO}]] \
  [list 1 $RDK 1]
s_close_all

set DROWS {D2258-D1 D2258-D2}
if {!$HAVEX} {
  puts "skip: $DROWS the Save State form of the session window (no DISPLAY: the form is the session window's)"
} else {
## ── D2258-D1: the form, a new view ────────────────────────────────────────────────────
s_launch
s_setup $RDK
set RUNL [s_runv $ukey]
set F59 [file normalize [s_view_file ngspice_state59]]
set t0 [s_title]
s_spied
set w [s_pick_save]
set up [winfo exists $w]
set a [s_spied]
s_type_view ngspice_state59
s_press $w.btns.proceed
check "D2258-D1 Session > Save State picked in the launched session's window (the pick\
 writes NO line: the menu's wrapper is told so), the view ngspice_state59 typed, OK: the form\
 goes, the state's file is there, the one line written is the kept state's, the title\
 has lost `(unsaved)`, and a run line of the session is live (the title before; the form\
 came; what the pick wrote; the form after OK; the file; what was written; the title\
 after; the run line)" \
  [list [string match {*(unsaved)*} $t0] $up $a [winfo exists $w] [file isfile $F59] [s_spied] \
        [string match {*(unsaved)*} [s_title]] [s_runline]] \
  [list 1 1 nothing 0 1 \
        [list "live:[list ase::ui::state_kept_replay $ukey $F59 glib bench ngspice_state59]"] 0 [list live:$RUNL]]

## ── D2258-D2: onto a state that exists ────────────────────────────────────────────────
s_launch
s_setup $RDK
set w [s_pick_save]
s_type_view ngspice_state57
s_press $w.btns.proceed
set box $utop.confirm
set asked [winfo exists $box]
s_spied
if {$asked} { s_press $box.btns.cancel }
set d2 [list $asked [winfo exists $box] [s_spied] [s_runline] [ase::session_path $ukey]]
if {![winfo exists $w]} { set w [s_pick_save] ; s_type_view ngspice_state57 }
s_press $w.btns.proceed
s_spied
set asked2 [winfo exists $box]
if {$asked2} { s_press $box.btns.proceed }
lappend d2 $asked2 [s_spied] [s_runline]
check "D2258-D2 the same onto a state of the cell that exists (ngspice_state57): the form's\
 OK asks `State ... exists. Overwrite?`; Cancel there writes nothing and the session stays\
 without a state file; OK there writes the kept state's line; the run's line is the same\
 live line after either (the question came; it is gone; what was written; the run line;\
 the session's own file; then: the question came; what was written; the run line)" $d2 \
  [list 1 0 {} [list live:$RUNL] {} 1 \
        [list "live:[list ase::ui::state_kept_replay $ukey $STO glib bench ngspice_state57]"] [list live:$RUNL]]
}
s_spy_off

set LOGFN [t_ans xschem get actionlog_filename]
set LOGOK [expr {$LOGFN ne {} && ![string match RAISED:* $LOGFN] && [file exists $LOGFN]}]
set LROWS {D2258-L1 D2258-L2 D2258-L3 D2258-L4 D2258-R1 D2258-R2 D2258-R3}
if {!$HAVEX} {
  puts "skip: $LROWS the kept state's line in the session log (no DISPLAY: the form is the session window's)"
} elseif {!$LOGOK} {
  puts "skip: $LROWS the kept state's line in the session log need the session log (run with --logdir)"
} else {
set ::t_l0 0
proc t_mark {} { set ::t_l0 [string length [t_rd $::LOGFN]] }
proc t_tail {} { return [string range [t_rd $::LOGFN] $::t_l0 end] }

## ── D2258-L1: the user's own start ────────────────────────────────────────────────────
s_launch
s_setup $RDK
set RUNL [s_runv $ukey]
set F60 [file normalize [s_view_file ngspice_state60]]
set KEPT60 [list ase::ui::state_kept_replay $ukey $F60 glib bench ngspice_state60]
t_mark
set ran1 [s_run]
set w [s_pick_save]
s_type_view ngspice_state60
s_press $w.btns.proceed
set ran2 [s_run]
set dirty_end [ase::session_dirty $ukey]
set TOWN [t_tail]
set p1 [s_part $TOWN]
puts "say: D2258-L1 the part of the log: $p1"
check "D2258-L1 a session made by Tools > Launch ASE-L and set up by hand; Simulation >\
 Netlist and Run; Session > Save State, a new view typed, OK; Netlist and Run again: the\
 session log holds the first run's live line (the third repair pass of issue 2257: until\
 it, the comment `# not replayed: ...`), NO line of the form's opening, the kept state's\
 line, and the second run's live line, the same as the first (the runs: each raised,\
 started; the part of the log)" \
  [list $ran1 $ran2 $p1] \
  [list {0 1} {0 1} [list $RUNL $KEPT60 $RUNL]]
s_close_all

## ── D2258-L2: kept through the question of Session > Close ────────────────────────────
## The form of Save State then waits INSIDE the menu's pick of Close. The question `Save
## State?` is answered by a stand-in (Yes); the form is the real one, answered by a poll.
s_launch
s_setup $RDK
set F62 [file normalize [s_view_file ngspice_state62]]
set KEPT62 [list ase::ui::state_kept_replay $ukey $F62 glib bench ngspice_state62]
set CLOSEL [list ase::ui::close_request $ukey]
set ::s_asked 0
rename ::ase::ui::ask_save_close ::s_real_ask
proc ::ase::ui::ask_save_close {key} { incr ::s_asked ; return yes }
t_mark
after 300 [list s_form_poll ngspice_state62 60]
set r [s_menu session Close]
t_settle 600
rename ::ase::ui::ask_save_close {} ; rename ::s_real_ask ::ase::ui::ask_save_close
set TCLOSE [t_tail]
set p2 [s_part $TCLOSE]
puts "say: D2258-L2 the part of the log: $p2"
check "D2258-L2 the launched session, changed by hand, closed with Session > Close; `Save\
 State?` answered Yes (a stand-in for that box), the form of Save State that then waits\
 inside the pick of Close: a new view typed, OK: the state's file is there, the session\
 is closed, and the session log holds the kept state's line AND THEN the close's own line\
 (the kept line, written inside the wait, does not take the close's line out of the log)\
 (the pick raised; the question was asked; the file; a session of that name; the part of\
 the log)" [list [string match RAISED:* $r] $::s_asked [file isfile $F62] [ase::session_exists $ukey] $p2] \
  [list 0 1 1 0 [list $KEPT62 $CLOSEL]]
s_close_all

## ── D2258-L3: the first save as a text of Tools > `Execute TCL command` (issue 2372) ──
s_launch
s_setup $RDK
set F63 [file normalize [s_view_file ngspice_state63]]
set KEPT63 [list ase::ui::state_kept_replay $ukey $F63 glib bench ngspice_state63]
t_mark
set rc [catch {
  tclcmd ; update
  .tclcmd.t.t delete 1.0 end
  .tclcmd.t.t insert 1.0 [list ase::ui::do_save_state_as $ukey glib bench ngspice_state63]
  tclcmd_ok_button ; update
} e]
catch {destroy .tclcmd} ; update
set p3 [s_part [t_tail]]
puts "say: D2258-L3 the part of the log: $p3"
## that part given again in a session newly made; the file is given an old time first, so
## that a write of the same bytes would show too
s_launch
set b0 {} ; set m0 0
catch { file mtime $F63 1000000000 ; set b0 [s_bytes $F63] ; set m0 [file mtime $F63] }
set tops0 [winfo children .]
set ans {}
foreach l $p3 { lappend ans [t_ans {*}$l] }
update
set came {} ; foreach c [winfo children .] { if {$c ni $tops0} { lappend came $c } }
check "D2258-L3 the first save of a launched session as the one command of a text evaluated\
 in Tools > `Execute TCL command`: the session log holds the kept state's line, as for the\
 form's own press, and no line of the text; that part given again in a session newly made\
 answers 1, brings no window, and leaves the state's file as it was, by its bytes and its\
 time (the catch code of the dialog's button; the part of the log; the answers of its\
 lines given again; the windows that came; the file's bytes as before; its time as before)" \
  [list $rc $p3 $ans $came [expr {[s_bytes $F63] eq $b0}] [expr {[file mtime $F63] == $m0}]] \
  [list 0 [list $KEPT63] 1 {} 1 1]
s_close_all

## ── D2258-L4: the same save as a line typed in the Command window ─────────────────────
s_launch
s_setup $RDK
set F64 [file normalize [s_view_file ngspice_state64]]
set TYPED64 [list ase::ui::do_save_state_as $ukey glib bench ngspice_state64]
t_mark
set rc [catch { s_type $TYPED64 ; update } e]
set p4 [s_part [t_tail]]
puts "say: D2258-L4 the part of the log: $p4"
check "D2258-L4 the first save of a launched session as a line typed in the Command window:\
 the state's file is written and the session log holds the typed line as it was typed, and\
 no line of the kept state beside it (a typed line is written by the Command window; only a\
 text of Tools > `Execute TCL command` leaves the answer's line in its place) (the catch\
 code; the file; the part of the log)" \
  [list $rc [file isfile $F64] $p4] [list 0 1 [list $TYPED64]]
s_close_all

## ── D2258-R1, R2, R3: the parts given again in a FRESH xschem ──────────────────────────
set FOUT [file join $scratch fresh.out]
set FPR  [file join $scratch fresh_probe.tcl]
proc t_seg {name text} { return [t_wr [file join $::scratch $name.log] $text] }
set LAUNCH "ase::launch_for_current\n"
set GONE2 [file normalize [s_view_file ngspice_state_gone2]]
set STEPS [list \
  own   [t_seg seg_own "$LAUNCH$TOWN"] \
  closed [t_seg seg_closed "$LAUNCH$TCLOSE"] \
  gone  [t_seg seg_gone "$LAUNCH[list ase::ui::state_kept_replay $ukey $GONE2 glib bench ngspice_state_gone2]\n$RUNL\n"]]
t_wr $FPR [string map [list @HERE@ $here @OUT@ $FOUT @STEPS@ $STEPS @UKEY@ $ukey] {
set here {@HERE@}
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set ::T_SCRATCH keptstate2258fresh
source [file join $here run_doors_fixture_2122.tcl]
source [file join $here ase_state_lines_fixture_2257.tcl]
set ::f_said {}
set out {}
if {[catch {
  s_windows
  s_close_all
  catch {rename ::ciw_echo ::ciw_echo_f}
  proc ::ciw_echo {line {tag {}}} { lappend ::f_said $line ; return }
  set ::f_starts 0
  proc ::f_tr_r {cmd op} { incr ::f_starts }
  trace add execution ::ase::run_deck enter ::f_tr_r
  set ukey {@UKEY@}
  ## the box `Save State?`, should a line of a part ask it: counted and answered Cancel
  set ::f_asked 0
  catch {rename ::ase::ui::ask_save_close ::f_real_ask}
  proc ::ase::ui::ask_save_close {key} { incr ::f_asked ; return cancel }
  proc f_busy {} { return [expr {[ase::session_exists $::ukey] && [ase::ui::run_busy $::ukey] ne {}}] }
  foreach {name seg} {@STEPS@} {
    s_close_all
    catch {xschem new_schematic switch $cv} ; update
    set n0 [llength $::f_said] ; set st0 $::f_starts ; set a0 $::f_asked
    set ans {} ; set rc [catch {set ans [replay_action_log_run $seg]} e]
    catch {update} ; t_settle 700
    set ended [t_until {expr {![f_busy]}} 60000] ; t_settle 800
    set utop {} ; catch {set utop [ase::ui::window_for $ukey]}
    set title {} ; catch {set title [wm title $utop]}
    set st {} ; catch {set st [ase::session_state $ukey]}
    set deck {} ; catch {set deck [lindex [split [string trim [t_rd $TALLY]] "\n"] end]}
    set stopline {}
    foreach l [lrange $::f_said $n0 end] { if {[string match {*STOPPED*} $l]} { set stopline $l } }
    set endsaid {}
    # the door's end sentence names each kind with its count (issue 2299): the counts, added up
    foreach l [lrange $::f_said $n0 end] { if {[regexp {^# replay of \{[^\}]*\}: ([^.]*)\.} $l -> parts_]} { set n 0 ; foreach {m_ k_} [regexp -all -inline {(?:^|; )(\d+) } $parts_] { incr n $k_ } ; lappend endsaid $n } }
    set why {} ; catch {set why [ase::ui::status_why_up $ukey]}
    catch {xschem new_schematic switch $cv} ; update
    lappend out $name [list answer $ans raised $rc endsaid $endsaid why $why \
      stopped [llength [lsearch -all -glob [lrange $::f_said $n0 end] {*STOPPED*}]] \
      stopline $stopline \
      starts [expr {$::f_starts - $st0}] ended $ended \
      session [ase::session_exists $ukey] asked [expr {$::f_asked - $a0}] \
      rundir [ase::state_get $st rundir] temp [ase::state_get $st temperature] \
      own [ase::session_path $ukey] unsaved [string match {*(unsaved)*} $title] changed [ase::session_dirty $ukey] \
      saveform [expr {$utop ne {} && [winfo exists $utop.saveas]}] \
      deck [expr {$::f_starts - $st0 ? [file tail [file dirname $deck]] : {}}] \
      sheet [file tail [xschem get schname]]]
    t_until {expr {![f_busy]}} 60000 ; t_settle 800
  }
} err]} { lappend out RAISED $err }
set f [open {@OUT@} w] ; puts $f $out ; close $f
catch {xschem set_modify 0}
exit 0
}]
catch {file delete $FOUT}
file mtime $F60 1000000000
set b0 [s_bytes $F60] ; set m0 [file mtime $F60]
file mtime $F62 1000000000
set b2 [s_bytes $F62] ; set m2 [file mtime $F62]
set v0 [lsort [glob -nocomplain -directory [file join $glib bench] *]]
set FBOUND 150
catch {exec timeout -k 10 $FBOUND [info nameofexecutable] --pipe -q --nolog --script $FPR >& [file join $scratch fresh.log]}
set fr [string trim [t_rd $FOUT]]
puts "say: D2258-R the fresh xschem answered: $fr"
proc t_fr {name keys} {
  set o {}
  foreach k $keys { if {[catch {dict get [dict get $::fr $name] $k} v]} { set v NO-ANSWER } ; lappend o $k $v }
  return $o
}
check "D2258-R1 the part of row L1 behind the line of Tools > Launch ASE-L, given again in a\
 fresh xschem that stands on the bench with no session: NO simulation is started (the\
 third repair pass of issue 2257; until it ONE run was started, the run after the kept\
 state's line): the door's end sentence counts the two run lines, and the sentence of the\
 last stands over the session window's status bar; the kept state's line is carried out:\
 the session holds the setup the state's file holds (its run directory, its\
 temperature), has that file as its own, its title has no `(unsaved)` and it reads as\
 changed or not as the session did at its end; NO form of Save State is left open (its\
 opening is no line of the log); no `replay STOPPED`; and the state's FILE in this\
 xschem's library is as it was, byte for byte and by its time (the fresh xschem; the\
 file's bytes as before; its time as before)" \
  [list [t_fr own {answer raised stopped starts endsaid why rundir temp own unsaved changed saveform deck sheet}] \
        [expr {[s_bytes $F60] eq $b0}] [expr {[file mtime $F60] == $m0}]] \
  [list [list answer 1 raised 0 stopped 0 starts 0 endsaid 2 why "ase: the simulation of $ukey was not run again: a replay starts no simulation. Press Simulation > Netlist and Run to run it." rundir $RDK temp 33 own $F60 unsaved 0 changed $dirty_end saveform 0 deck {} sheet bench.sch] 1 1]
check "D2258-R3 the part of row L2 behind the line of Tools > Launch ASE-L, given again\
 there: the session is made, reads the kept state, and is CLOSED by the close's line with\
 no question (it reads as unchanged): no session of that name is left, the box `Save\
 State?` is not asked, no `replay STOPPED`; the state's file here is as it was (the fresh\
 xschem; the file's bytes as before; its time as before)" \
  [list [t_fr closed {answer raised stopped starts session asked sheet}] \
        [expr {[s_bytes $F62] eq $b2}] [expr {[file mtime $F62] == $m2}]] \
  [list [list answer 1 raised 0 stopped 0 starts 0 session 0 asked 0 sheet bench.sch] 1 1]
check "D2258-R2 the kept state's line naming a file that is NOT THERE, then a run line,\
 given again there: the replay STOPS at that line with the sentence that names the file,\
 NO run is started, the session stays\
 `(unsaved)` with no state file, and no file or folder is made in this xschem's library\
 (the fresh xschem; the views of the bench as before)" \
  [list [t_fr gone {answer raised stopped starts own unsaved stopline}] \
        [expr {[lsort [glob -nocomplain -directory [file join $glib bench] *]] eq $v0}]] \
  [list [list answer 0 raised 0 stopped 1 starts 0 own {} unsaved 1 \
           stopline "# replay STOPPED in {[file join $scratch seg_gone.log]}: ase: the state file $GONE2 is not there; nothing was loaded. Put it back and give the log again in a fresh xschem."] 1]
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
