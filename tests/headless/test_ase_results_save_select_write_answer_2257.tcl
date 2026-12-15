# ISSUE 2257, PART 2 -- Results > `Save…` AND Results > `Select…` WRITE WHAT THEY WERE ANSWERED
# WITH INTO THE SESSION LOG, AND NOTHING WHEN THEY ONLY OPEN OR ARE GIVEN UP.
#
# Each entry returned when its dialog was up and the wrapper of the menu's pick wrote the
# entry's own command: the OPENING. The log given again left both dialogs open; the pick
# of a result was a line already (issue 2120), the save was none.
# Now the pick of the entry writes nothing; the save that was DONE writes
# `ase::ui::rsave_replay <session> <name> <Directory> <source> <the Comment's lines>`. Given
# again, that line saves only what can be the session's save (the same results file with
# the same time in view, no saved result of that name), never writes over a saved result,
# and takes the Directory as the dialog's `OK` took it. A replay starts no simulation (the
# third repair pass: ase::ui::replay_run_held), so neither line has a run of the replay
# to wait for: each is carried out or says why. The Directory is written as a whole path.
#
#   D2257-P2U1  the save's line by its proc: a new name is saved with its comment; the same
#               line again writes over nothing; other results in view are not saved under
#               the session's name; the Directory is taken either way; no session (both arms)
#   D2257-P2U2  with a replay's door under way: the save's line and the pick's line are
#               carried out, nothing is counted; with no door under way the same (both arms)
#   D2257-P2L1  (the session log on) Results > `Save…`, Cancel; Results > `Select…`, Close:
#               no line
#   D2257-P2L2  `Save…`, a name, a comment of two lines, OK; again, the question given up;
#               again, the question answered OK; a name that is refused: two lines
#   D2257-P2L3  `Select…`, a result picked, `Select`: the pick's line and no opening
#   D2257-P2L4  `Save…` into another Directory, then Netlist and Run: the save's line, the run's
#   D2257-P2L5  Netlist and Run, `Save…`, `Select…`: the run's line, the save's, the pick's
#   D2257-P2L6  `Save…` with a Directory typed without its root: the line holds the whole path
#   D2257-P2R1  the part of L2 given again in a fresh xschem: nothing is written over
#   D2257-P2R2  ... with the saved result taken away first: it is saved again, as it was
#   D2257-P2R3  ... with other results in view: nothing is saved
#   D2257-P2R4  the part of L3 given again: the result is selected, no dialog
#   D2257-P2R5  a log of before this issue (the two openings): the dialogs open, as they did
#   D2257-P2R6  the part of L4 given again: the Directory is the session's; no simulation,
#               the run line's sentence, counted 1
#   D2257-P2R7  the part of L5 given again: no simulation, the run line's sentence, counted
#               1; the save says why it is not made (other results in view); the pick is done
#
# The L and R rows read the session log: they run with it on (`run_suites.sh --logdir`,
# the full regression's display arm); elsewhere they are one `skip:` line.
#
# Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_ase_results_save_select_write_answer_2257
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set ::T_SCRATCH ressave2257
source [file join $here run_doors_fixture_2122.tcl]
source [file join $here ase_state_lines_fixture_2257.tcl]

if {[catch {

set RDL [file normalize [file join $scratch rd_loaded]]
set ELSE [file normalize [file join $scratch kept_elsewhere]]
file mkdir $RDL
set ST1 [s_state ngspice_state57 $RDL 41]
## the results of the session's last run, as the stand-in simulator writes them: there
## before any run of this suite
set RAW57 [file join $RDL bench_ase.raw]
file copy -force $RAWF $RAW57
set T0 [file mtime $RAW57]
set SRC [list $RAW57 $T0]
set SAVED [file join $RDL saved glib bench]
if {$HAVEX} { s_windows }
t_said_on
s_spy_on
set NOTS "ase: the replay did not save the results as '%s' again (%s); it goes on, and Results > Save saves them by hand."
set WHY_THERE "a saved result of that name is there, and a replay writes over none"
set WHY_OTHER "the results in view are not the ones the session saved"
proc t_door_on {id} {
  set ::t_door_keep [array get ::replay_runs]
  set ::replay_runs(depth) 1 ; set ::replay_runs(id) $id
  set ::replay_runs(counting) 1 ; set ::replay_runs(refused) 0
}
proc t_door_off {} { array set ::replay_runs $::t_door_keep }
## every file under a folder: its name, its time, its bytes' md5
proc t_tree {dir} {
  set o {} ; set fs {}
  catch {set fs [exec find $dir -type f]}
  foreach f [lsort [split [string trim $fs] \n]] {
    if {$f ne {}} { lappend o [list $f [file mtime $f] [lindex [exec md5sum $f] 0]] }
  }
  return $o
}
## the sentences of a save's line that was not carried out
proc t_notsaved {} { return [lsearch -all -inline -glob $::T_SAID {ase: the replay did not save*}] }
## a saved result of the launched session by its name: {} or {its comment; its results file is there}
proc t_saved {name {dir {}}} {
  set row [ase::saved_find $::ukey $name $dir]
  if {$row eq {}} { return {} }
  return [list [ase::state_get $row comment] [file isfile [file join [ase::state_get $row dir] bench_ase.raw]]]
}

## ── D2257-P2U1: the save's line by its proc ───────────────────────────────────────────
s_launch
t_ans ase::ui::load_state_answered $ukey $ST1
set mark [t_ans ase::ui::rsave_source_mark $ukey]
set ::T_SAID {}
set a [t_ans ase::ui::rsave_replay $ukey p2unit {} $SRC {{first line} {second line}}]
set u1a [list $mark $a [t_saved p2unit] [t_notsaved]]
set tree0 [t_tree [file join $RDL saved]]
set ::T_SAID {}
set b [t_ans ase::ui::rsave_replay $ukey p2unit {} $SRC {other}]
set u1b [list $b [t_notsaved] [expr {[llength $tree0] > 0 && [t_tree [file join $RDL saved]] eq $tree0}] [t_saved p2unit]]
set SRC2 [list $RAW57 [expr {$T0 - 1000}]]
set ::T_SAID {}
set c [t_ans ase::ui::rsave_replay $ukey p2other {} $SRC2 {}]
set u1c [list $c [t_notsaved] [t_saved p2other] [ase::state_get [ase::session_state $ukey] results_dir]]
set ::T_SAID {}
set d [t_ans ase::ui::rsave_replay $ukey p2other $ELSE $SRC2 {}]
set u1d [list $d [t_notsaved] [file exists $ELSE] [ase::state_get [ase::session_state $ukey] results_dir]]
set ::T_SAID {}
set e [t_ans ase::ui::rsave_replay $ukey p2else $ELSE $SRC {}]
set u1e [list $e [t_notsaved] [t_saved p2else $ELSE] [ase::state_get [ase::session_state $ukey] results_dir]]
set ::T_SAID {}
set f [t_ans ase::ui::rsave_replay no/such/session p2none {} $SRC {}]
set u1f [list $f $::T_SAID]
check "D2257-P2U1 the save's line, by its proc, on a launched session with a state loaded whose\
 run directory holds results. (a) A NEW name, the results in view the ones the line names:\
 saved, with its comment of two lines, and no sentence. (b) THE SAME LINE AGAIN: 0, one\
 sentence, every file of the saved results as it was (bytes and time), the comment the\
 first one. (c) OTHER RESULTS IN VIEW (the line names another time of the results file): 0,\
 one sentence, nothing saved, the Directory untouched. (d) the same with ANOTHER DIRECTORY\
 on the line: 0, the sentence, no folder made, and the session's Directory IS the line's.\
 (e) a new name into that Directory with the right results: saved there. (f) a session\
 that is not open: 0 and the one sentence of the run doors (a: what would be copied, the\
 answer, the saved result, said; b: answer, said, files as they were, the saved result; c;\
 d; e; f)" [list $u1a $u1b $u1c $u1d $u1e $u1f] \
  [list [list $SRC 1 [list "first line\nsecond line" 1] {}] \
        [list 0 [list [format $NOTS p2unit $WHY_THERE]] 1 [list "first line\nsecond line" 1]] \
        [list 0 [list [format $NOTS p2other $WHY_OTHER]] {} {}] \
        [list 0 [list [format $NOTS p2other $WHY_OTHER]] 0 [file normalize $ELSE]] \
        [list 1 {} [list {} 1] [file normalize $ELSE]] \
        [list 0 [list "ase: no ASE-L session named no/such/session is open in this xschem; the line was not carried out."]]]

## ── D2257-P2U2: with a replay's door under way ────────────────────────────────────────
s_launch
t_ans ase::ui::load_state_answered $ukey $ST1
set PICK [list ase::ui::rsel_replay $ukey $RAW57 tran lastrun]
set HELDS {ase: * was not * again*}
t_door_on 7101
set ::T_SAID {}
set r1 [t_ans ase::ui::rsave_replay $ukey p2under {} $SRC {}]
set r2 [t_ans {*}$PICK]
set n1 [t_ans ase::ui::rsel_noted $ukey]
set under [list $r1 $r2 [lsearch -all -inline -glob $::T_SAID $HELDS] $::replay_runs(refused) [t_saved p2under] \
  [file tail [lindex $n1 0]] [lrange $n1 1 2]]
t_door_off
set ::T_SAID {}
set h2 [t_ans {*}$PICK]
set n2 [t_ans ase::ui::rsel_noted $ukey]
set byhand [list $h2 [lsearch -all -inline -glob $::T_SAID $HELDS] [file tail [lindex $n2 0]] [lrange $n2 1 2]]
check "D2257-P2U2 the same session WITH A REPLAY'S DOOR UNDER WAY (the third repair pass: a\
 replay starts no simulation, so there is no run of the replay for the two lines to wait\
 for; until it, under the mark of such a run each answered 0 with a sentence, counted\
 two): the save's line and the pick's line are each carried out: they answer 1, nothing is\
 said of a line not carried out, the door counts none, the result is saved and the result\
 is selected. THE PICK'S LINE WITH NO DOOR UNDER WAY the same (under the door: the two\
 answers, said, counted, the saved result, the file selected, its analysis and kind of\
 row; by hand: the answer, said, the file selected, its analysis and kind of row)" [list $under $byhand] \
  [list [list 1 1 {} 0 [list {} 1] bench_ase.raw {tran lastrun}] \
        [list 1 {} bench_ase.raw {tran lastrun}]]
s_close_all
s_spy_off

set LOGFN [t_ans xschem get actionlog_filename]
set LOGOK [expr {$LOGFN ne {} && ![string match RAISED:* $LOGFN] && [file exists $LOGFN]}]
set LROWS {D2257-P2L1 D2257-P2L2 D2257-P2L3 D2257-P2L4 D2257-P2L5 D2257-P2L6 D2257-P2R1 D2257-P2R2 D2257-P2R3 D2257-P2R4 D2257-P2R5 D2257-P2R6 D2257-P2R7}
if {!$HAVEX} {
  puts "skip: $LROWS Results > Save and Select in the session log and given again (no DISPLAY: the entries are the session window's)"
} elseif {!$LOGOK} {
  puts "skip: $LROWS Results > Save and Select in the session log and given again need the session log (run with --logdir)"
} else {
set ::t_l0 0
proc t_mark {} { set ::t_l0 [string length [t_rd $::LOGFN]] }
proc t_tail {} { return [string range [t_rd $::LOGFN] $::t_l0 end] }
proc t_seg {name text} { return [t_wr [file join $::scratch $name.log] $text] }
## Results > `Save…` picked in the session window: the dialog's window; its fields typed
proc p_pick_save {} { s_menu results [ase::ui::lbl_rsave_menu] ; return $::utop.rsave }
proc p_type {w name {comment {}} {dir {}}} {
  $w.name delete 0 end ; $w.name insert 0 $name
  if {$comment ne {}} { $w.comment delete 1.0 end ; $w.comment insert 1.0 $comment }
  if {$dir ne {}} { $w.dir delete 0 end ; $w.dir insert 0 $dir }
  update
}
## Results > `Select…` picked there: the dialog's window; a result picked and `Select`
proc p_pick_sel {} { s_menu results [ase::ui::lbl_rsel_menu] ; return $::utop.rsel }
proc p_select {w path type kind} {
  ase::ui::rsel_arm $::ukey $path $type $kind ; update
  return [s_press $w.btns.select]
}
set LAUNCH "ase::launch_for_current\n"
s_launch
set LOADL [list ase::ui::load_state_replay $ukey $ST1]
set DDEF [file join $RDL saved]
set PICK [list ase::ui::rsel_replay $ukey $RAW57 tran lastrun]

## ── D2257-P2L1: the two entries picked and given up ───────────────────────────────────
s_launch
t_mark
set w [s_pick_load] ; s_choose_view ngspice_state57 ; s_press $w.b.ok
set w [p_pick_save]
set up1 [winfo exists $w]
s_press $w.btns.cancel
set w [p_pick_sel]
set up2 [winfo exists $w]
s_press $w.btns.close
check "D2257-P2L1 a session made by Tools > Launch ASE-L; Session > Load State; Results > `Save…`\
 picked in the menu, `Cancel`; Results > `Select…` picked, `Close`: both dialogs came up\
 and are gone, and the log holds the load's line and NOTHING for the two picks (the\
 dialogs came up; they are gone; the part of the log)" \
  [list $up1 $up2 [winfo exists $utop.rsave] [winfo exists $utop.rsel] [s_part [t_tail]]] \
  [list 1 1 0 0 [list $LOADL]]

## ── D2257-P2L2: the save that was done ────────────────────────────────────────────────
s_launch
t_mark
set w [s_pick_load] ; s_choose_view ngspice_state57 ; s_press $w.b.ok
set w [p_pick_save]
set dirshown [$w.dir get]
p_type $w p2first "first line\nsecond line"
s_press $w.btns.proceed
set s1 [list [winfo exists $w] [t_saved p2first]]
## the same name again: the question, given up
set w [p_pick_save] ; p_type $w p2first
s_press $w.btns.proceed
set bx $utop.confirm
set q1 [expr {[winfo exists $bx] ? [$bx.msg cget -text] : {no box}}]
catch {s_press $bx.btns.cancel}
catch {s_press $w.btns.cancel}
set s2 [list $q1 [t_saved p2first]]
## ...and answered OK
set w [p_pick_save] ; p_type $w p2first "written over"
s_press $w.btns.proceed
catch {s_press $bx.btns.proceed}
t_until [list expr "!\[winfo exists $w\]"] 5000
set s3 [list [winfo exists $w] [t_saved p2first]]
## a name that is refused
set w [p_pick_save] ; p_type $w bad/name
s_press $w.btns.proceed
set s4 [list [winfo exists $w] [$w.status cget -text]]
catch {s_press $w.btns.cancel}
set TB [t_tail]
set SAVE1 [list ase::ui::rsave_replay $ukey p2first $DDEF $SRC {{first line} {second line}}]
set SAVE3 [list ase::ui::rsave_replay $ukey p2first $DDEF $SRC {{written over}}]
check "D2257-P2L2 ...Load State; Results > `Save…`, a name and a comment of two lines typed,\
 `OK`: the result is saved, and the log holds ONE line for it: the name, the Directory the\
 dialog showed (the default, spelled out), the results file that was copied with its time,\
 and the comment's two lines. `Save…` again with that name, `OK`, the question `p2first\
 exists. Overwrite?` given up with `Cancel`: nothing is written, no line. `Save…` again,\
 `OK`, the question answered `OK`: the result is written over, and its line is in the log.\
 `Save…` with a name that is refused: the dialog stays and says why, no line. No line of\
 a pick of the entry (the Directory shown; the dialog gone and the saved result; the\
 question and the saved result; the dialog gone and the saved result; the dialog up and\
 its sentence; the part of the log)" \
  [list $dirshown $s1 $s2 $s3 $s4 [s_part $TB]] \
  [list $DDEF [list 0 [list "first line\nsecond line" 1]] \
        [list {p2first exists. Overwrite?} [list "first line\nsecond line" 1]] \
        [list 0 [list {written over} 1]] [list 1 [ase::ui::lbl_rsave_badname]] \
        [list $LOADL $SAVE1 $SAVE3]]

## ── D2257-P2L3: the pick of a result ──────────────────────────────────────────────────
s_launch
t_mark
set w [s_pick_load] ; s_choose_view ngspice_state57 ; s_press $w.b.ok
set w [p_pick_sel]
p_select $w $RAW57 tran lastrun
set n3 [t_ans ase::ui::rsel_noted $ukey]
s_press $w.btns.close
set TC [t_tail]
check "D2257-P2L3 ...Load State; Results > `Select…`, the transient of the last run picked,\
 `Select`, `Close`: the result is selected, and the log holds the load's line and the\
 pick's line (issue 2120), with NO line of the entry's pick (the file selected, its\
 analysis and kind of row; the part of the log)" \
  [list [file tail [lindex $n3 0]] [lrange $n3 1 2] [s_part $TC]] \
  [list bench_ase.raw {tran lastrun} [list $LOADL $PICK]]

## ── D2257-P2L4: a save into another Directory, then a run ─────────────────────────────
s_launch
t_mark
set w [s_pick_load] ; s_choose_view ngspice_state57 ; s_press $w.b.ok
set w [p_pick_save] ; p_type $w p2dir {} $ELSE
s_press $w.btns.proceed
set rdir [ase::state_get [ase::session_state $ukey] results_dir]
set ran4 [s_run]
set TD [t_tail]
set SAVE4 [list ase::ui::rsave_replay $ukey p2dir $ELSE $SRC {}]
check "D2257-P2L4 ...Load State; Results > `Save…` with ANOTHER Directory typed, `OK`; Netlist\
 and Run: the save changed the session (its Directory of saved results), the save's line\
 holds that Directory, and the run after it is the run's line, the session's name and\
 nothing else (the third repair pass; until it the line held the netlist's options) (the\
 session's Directory; the saved result there; the run; the part of the log)" \
  [list $rdir [t_saved p2dir $ELSE] $ran4 [s_part $TD]] \
  [list [file normalize $ELSE] [list {} 1] {0 1} [list $LOADL $SAVE4 [s_runv $ukey]]]

## ── D2257-P2L5: a run, then the save and the pick ─────────────────────────────────────
s_launch
t_mark
set w [s_pick_load] ; s_choose_view ngspice_state57 ; s_press $w.b.ok
set ran5 [s_run]
set T5 [file mtime $RAW57]
set w [p_pick_save] ; p_type $w p2after
s_press $w.btns.proceed
set w [p_pick_sel]
p_select $w $RAW57 tran lastrun
s_press $w.btns.close
set TE [t_tail]
set SAVE5 [list ase::ui::rsave_replay $ukey p2after $DDEF [list $RAW57 $T5] {}]
check "D2257-P2L5 ...Load State; Netlist and Run; Results > `Save…`, a name, `OK`; Results >\
 `Select…`, the transient of the last run, `Select`: the load's line, the run's line (the\
 session's name and nothing else: the third repair pass), the save's line (it names the\
 results file as the run left it) and the pick's line (the run; the saved result; the\
 part of the log)" \
  [list $ran5 [t_saved p2after] [s_part $TE]] \
  [list {0 1} [list {} 1] [list $LOADL [s_runv $ukey] $SAVE5 $PICK]]

## ── D2257-P2L6: a Directory typed without its root (the third repair pass) ────────────
s_launch
t_mark
set w [s_pick_load] ; s_choose_view ngspice_state57 ; s_press $w.b.ok
set T6 [file mtime $RAW57]
set KREL [file normalize [file join $scratch kept_rel]]
set cwd0 [pwd] ; cd $scratch
set w [p_pick_save] ; p_type $w p2rel {} kept_rel
s_press $w.btns.proceed
set rdir6 [ase::state_get [ase::session_state $ukey] results_dir]
cd $cwd0
set TF [t_tail]
check "D2257-P2L6 ...Load State; Results > `Save…` with a Directory typed WITHOUT ITS ROOT\
 (`kept_rel`, typed while xschem's working folder is the suite's scratch folder), `OK`: the\
 result is saved under that folder of the working folder, and the save's line holds the\
 WHOLE path of that folder, so that the log given again from another working folder names\
 the same place (until the third repair pass the line held the field's text) (the\
 session's Directory; the saved result there; the part of the log)" \
  [list $rdir6 [t_saved p2rel $KREL] [s_part $TF]] \
  [list $KREL [list {} 1] [list $LOADL [list ase::ui::rsave_replay $ukey p2rel $KREL [list $RAW57 $T6] {}]]]
s_close_all

## ── D2257-P2R1 to R7: the parts given again in a FRESH xschem ─────────────────────────
## A second xschem makes its own copy of the bench and its own stand-in simulator, stands
## on the bench with NO session, and is handed each part through the door of Tools >
## Replay action log... . The state file, the run directory and the saved results are this
## xschem's (the lines name them by their full paths). The results file is given the time
## it had when the session's first saves copied it (this suite's own runs wrote the same
## bytes into it since); step `other` gives it another; `again`, `other` and `after` take
## the saved result of their line away first.
set FOUT [file join $scratch fresh.out]
set FPR  [file join $scratch fresh_probe.tcl]
set OLD "$LAUNCH$LOADL\n[list ase::ui::rsave_dialog $ukey]\n[list ase::ui::rsel_dialog $ukey]\n"
set ONE "$LAUNCH$LOADL\n$SAVE1\n"
set STEPS [list saved [t_seg seg_saved "$LAUNCH$TB"] again [t_seg seg_again $ONE] other [t_seg seg_other $ONE] \
  select [t_seg seg_select "$LAUNCH$TC"] old [t_seg seg_old $OLD] dir [t_seg seg_dir "$LAUNCH$TD"] \
  after [t_seg seg_after "$LAUNCH$TE"]]
t_wr $FPR [string map [list @HERE@ $here @OUT@ $FOUT @STEPS@ $STEPS @UKEY@ $ukey @RAW@ $RAW57 @T0@ $T0 \
    @SAVED@ $SAVED @RDL@ $RDL @ELSE@ $ELSE] {
set here {@HERE@}
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set ::T_SCRATCH ressave2257fresh
source [file join $here run_doors_fixture_2122.tcl]
source [file join $here ase_state_lines_fixture_2257.tcl]
set ::f_said {}
set out {}
proc f_tree {} {
  set o {}
  foreach d [list [file join {@RDL@} saved] {@ELSE@}] {
    set fs {}
    catch {set fs [exec find $d -type f]}
    foreach f [lsort [split [string trim $fs] \n]] {
      if {$f ne {}} { lappend o [list $f [file mtime $f] [lindex [exec md5sum $f] 0]] }
    }
  }
  return $o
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
  proc f_busy {} { return [expr {[ase::session_exists $::ukey] && [ase::ui::run_busy $::ukey] ne {}}] }
  foreach {name seg} {@STEPS@} {
    s_close_all
    catch {file delete $SLOWRUN}
    catch {xschem new_schematic switch $cv} ; update
    file mtime {@RAW@} @T0@
    switch -- $name {
      again { file delete -force [file join {@SAVED@} p2first] }
      other { file delete -force [file join {@SAVED@} p2first] ; file mtime {@RAW@} [expr {@T0@ - 1000}] }
      after { file delete -force [file join {@SAVED@} p2after] }
    }
    set tree0 [f_tree]
    set st0 $::f_starts ; set n0 [llength $::f_said] ; set ::T_SAID {}
    set ans {} ; set rc [catch {set ans [replay_action_log_run $seg]} e]
    catch {update} ; t_settle 1200
    set ended [t_until {expr {![f_busy]}} 60000] ; t_settle 1000
    set utop {} ; catch {set utop [ase::ui::window_for $ukey]}
    set dlgs {}
    foreach d {loadst rsave rsel confirm} { if {$utop ne {} && [winfo exists $utop.$d]} { lappend dlgs $d } }
    set st {} ; catch {set st [ase::session_state $ukey]}
    set kinds {}
    foreach l $::T_SAID {
      if {[string match {ase: the replay did not save the results as *} $l]} {
        regexp {as '([^']*)' again \(([^)]*)\)} $l -> nm why
        lappend kinds [list notsaved $nm $why]
      } elseif {$l eq "ase: the simulation of $ukey was not run again: a replay starts no simulation. Press Simulation > Netlist and Run to run it."} { lappend kinds run-held
      } elseif {[string match {ase: * was not * again*} $l]} { lappend kinds other-held }
    }
    set endsaid {}
    foreach l [lrange $::f_said $n0 end] { if {[regexp {^# replay of \{[^\}]*\}: ([^.]*)\.} $l -> parts_]} { set n 0 ; foreach {m_ k_} [regexp -all -inline {(?:^|; )(\d+) } $parts_] { incr n $k_ } ; lappend endsaid $n } }
    set saved {}
    foreach nm {p2first p2dir p2after} {
      set row [ase::saved_find $ukey $nm [expr {$nm eq {p2dir} ? {@ELSE@} : [file join {@RDL@} saved]}]]
      if {$row ne {}} { lappend saved [list $nm [ase::state_get $row comment] [file isfile [file join [ase::state_get $row dir] bench_ase.raw]]] }
    }
    set noted {} ; catch {set noted [ase::ui::rsel_noted $ukey]}
    lappend out $name [list answer $ans raised $rc \
      stopped [llength [lsearch -all -glob [lrange $::f_said $n0 end] {*STOPPED*}]] \
      starts [expr {$::f_starts - $st0}] ended $ended dialogs $dlgs said $kinds endsaid $endsaid \
      same [expr {[f_tree] eq $tree0}] files [llength $tree0] saved $saved \
      resdir [ase::state_get $st results_dir] picked [list [file tail [lindex $noted 0]] [lrange $noted 1 2]]]
    foreach d {rsave rsel} { if {$utop ne {} && [winfo exists $utop.$d]} { catch {destroy $utop.$d} } }
    t_until {expr {![f_busy]}} 60000 ; t_settle 500
  }
} err]} { lappend out RAISED $err }
set f [open {@OUT@} w] ; puts $f $out ; close $f
catch {xschem set_modify 0}
exit 0
}]
catch {file delete $FOUT}
set FBOUND 170
catch {exec timeout -k 10 $FBOUND [info nameofexecutable] --pipe -q --nolog --script $FPR >& [file join $scratch fresh.log]}
set fr [string trim [t_rd $FOUT]]
puts "say: D2257-P2R the fresh xschem answered: $fr"
proc t_fr {name keys} {
  set o {}
  foreach k $keys { if {[catch {dict get [dict get $::fr $name] $k} v]} { set v NO-ANSWER } ; lappend o $k $v }
  return $o
}
set THERE [list notsaved p2first $WHY_THERE]
check "D2257-P2R1 the part of row P2L2 (the load's line, the two saves of one name) behind the\
 line of Tools > Launch ASE-L, given again in a fresh xschem, with the session's saved\
 result on the disk: NOTHING is written over: each of the two lines says its one sentence,\
 every file of the saved results has the bytes and the time it had (files were there to\
 compare), the saved result still holds the comment the session wrote last, no run is\
 started, no dialog is left open, and the replay goes on to its end" \
  [list [expr {[lindex [t_fr saved files] 1] > 0}] [t_fr saved {answer raised stopped starts dialogs said endsaid same saved resdir}]] \
  [list 1 [list answer 1 raised 0 stopped 0 starts 0 dialogs {} said [list $THERE $THERE] endsaid {} same 1 \
             saved {{p2first {written over} 1} {p2dir {} 1} {p2after {} 1}} resdir {}]]
check "D2257-P2R2 the load's line and the first save's line given again there with the saved\
 result of that name TAKEN AWAY first: it is saved again, with its comment of two lines\
 and its results file, and nothing is said" \
  [t_fr again {answer raised starts dialogs said saved}] \
  [list answer 1 raised 0 starts 0 dialogs {} said {} saved [list [list p2first "first line\nsecond line" 1] {p2dir {} 1} {p2after {} 1}]]
check "D2257-P2R3 the same two lines with OTHER RESULTS IN VIEW (the results file has another\
 time than the line names) and no saved result of that name: NOTHING is saved under the\
 session's name, and one sentence says why" \
  [t_fr other {answer raised starts dialogs said saved}] \
  [list answer 1 raised 0 starts 0 dialogs {} said [list [list notsaved p2first $WHY_OTHER]] saved {{p2dir {} 1} {p2after {} 1}}]
check "D2257-P2R4 the part of row P2L3 (the load's line, the pick's line) given again there: the\
 transient of the last run is selected, with no dialog" \
  [t_fr select {answer raised starts dialogs said picked}] \
  [list answer 1 raised 0 starts 0 dialogs {} said {} picked {bench_ase.raw {tran lastrun}}]
check "D2257-P2R5 a log of BEFORE this issue (the load's line, then the two openings\
 `ase::ui::rsave_dialog <session>` and `ase::ui::rsel_dialog <session>`) given again there\
 replays as it did: the two dialogs open and stay open, nothing is saved" \
  [t_fr old {answer raised starts dialogs said}] \
  [list answer 1 raised 0 starts 0 dialogs {rsave rsel} said {}]
check "D2257-P2R6 the part of row P2L4 (the load's line, a save into another Directory, the\
 run's line) given again there: the saved result of that name is there, so the save's line\
 says its sentence and writes nothing, the session's Directory of saved results IS the\
 line's, and NO simulation is started (the third repair pass; until it ONE run was\
 started): the run's line says its sentence and the door's end sentence counts 1" \
  [t_fr dir {answer raised stopped starts ended dialogs said endsaid resdir}] \
  [list answer 1 raised 0 stopped 0 starts 0 ended 1 dialogs {} said [list [list notsaved p2dir $WHY_THERE] run-held] endsaid 1 \
        resdir [file normalize $ELSE]]
check "D2257-P2R7 the part of row P2L5 (the load's line, the run's line, the save, the pick)\
 given again there, with the saved result of that name taken away first: NO simulation is\
 started (the third repair pass; until it ONE run was started and the save's line and the\
 pick's line waited for it, each with a sentence, counted 2): the run's line says its\
 sentence and the door's end sentence counts 1; the save's line names the results the\
 session's run left, which a replay does not make again, so it says that the results in\
 view are not the ones the session saved and nothing is saved under that name (the one\
 saved result left is the other Directory's); the pick's line is carried out: the\
 transient of the results that are there is selected; no dialog is open" \
  [t_fr after {answer raised stopped starts ended dialogs said endsaid saved picked}] \
  [list answer 1 raised 0 stopped 0 starts 0 ended 1 dialogs {} said [list run-held [list notsaved p2after $WHY_OTHER]] endsaid 1 saved {{p2dir {} 1}} picked {bench_ase.raw {tran lastrun}}]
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
