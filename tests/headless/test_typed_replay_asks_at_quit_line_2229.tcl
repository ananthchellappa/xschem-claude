# test_typed_replay_asks_at_quit_line_2229.tcl -- issue 2229: `replay_action_log <file>`
# typed in the Command window asks at a quit line as the door does.
#
# The door (Tools > `Replay action log...`, and replay_action_log_run typed or called) asks
# every question of File > `Quit Xschem` at a quit line of its file (issue 2169). The older
# command `replay_action_log <file>`, typed in the Command window, still ended xschem at the
# quit line with no question, over the unsaved edits of the session. Typed by hand it now
# asks as the door does; called by a script, by a proc, or met in a file given to `source`,
# it ends xschem as the line says, as before.
#
#   B1  both arms: the command called by a script: not asked, the line ends xschem (as before)
#   T1  a display: typed, an unsaved edit, Cancel: asked once, xschem is not ended, the
#       file's next line did not run, the edit and the autosave file (bytes) are as they
#       were, the door's sentence is in the Command window, nothing is raised
#   T2  ...the door is as it was after it (its flags, `exit`, no file listed as running)
#   T3  typed, No: asked once, xschem ends once
#   T4  typed, Yes: the sheet is saved, xschem ends once
#   T5  typed, nothing unsaved: no question, xschem ends once
#   T6  typed, a log that ends with a typed `exit`: asked once
#   T7  a line typed as `source <file>`: NOT asked (not built: the issue's Limits)
#   T8  a proc called by the typed line that calls the command: not asked (a script's road)
#   T9  the typed line's result with a file that has no quit line: what `source` answered
#   T10 a file whose line FAILS, typed: the command raises as before (the Command window's
#       red line), and the door's sentence is not said
#   L1  with the session log on: after Cancel the log holds a LIVE line for the typed one (not
#       `# failed:`), the door's own command with the file and its record (issue 2294), and
#       that part of the log, given again, asks again
#
# `Ask Save` and `exit` are stand-ins that record, as in the suite of issue 2169.
source [file join [file dirname [info script]] scratch.tcl]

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
    t_real_exit 0
  }
  puts "RESULT: $fail FAILED ($npass passed)"
  t_real_exit 1
}

set ::autosave_backup 1
set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch typed_replay_2229]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }

set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set TBTEXT "$head\nC {devices/res} 100 0 0 0 {name=R1 value=1k}\nC {devices/res} 300 0 0 0 {name=R2 value=2k}"
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set TB    [file join $scratch tb.sch]
set LOGQ  [file join $scratch session_quit.log]
set LOGE  [file join $scratch session_typed_exit.log]
set LOGA  [file join $scratch session_quit_then_more.log]
set LOGN  [file join $scratch no_quit_line.log]
set LOGF  [file join $scratch failing_line.log]
wfile $LOGQ "# xschem action log\nxschem unselect_all\nxschem exit closewindow force"
wfile $LOGE "# xschem action log\nxschem unselect_all\nexit"
wfile $LOGA "# xschem action log\nxschem unselect_all\nxschem exit closewindow force\nset ::T_AFTER 1"
wfile $LOGN "# xschem action log\nxschem unselect_all\nset ::T_LAST {the last line's value}"
wfile $LOGF "# xschem action log\nxschem unselect_all\nerror {the line that fails}\nset ::T_AFTER 1"

proc idx {nm} {
  set n [xschem get instances]
  for {set i 0} {$i < $n} {incr i} {
    if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
  }
  return -1
}
proc has {nm} { expr {[idx $nm] >= 0} }
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc saved_has {file nm} { return [regexp "name=$nm\\M" [rbin $file]] }
proc baks {} {
  set out {}
  foreach f [lsort [glob -nocomplain -directory $::scratch -tails *~*]] {
    lappend out $f [rbin [file join $::scratch $f]]
  }
  return $out
}
proc fresh {} {
  xschem set_modify 0
  xschem clear force
  foreach f [glob -nocomplain -directory $::scratch *~*] { file delete -force $f }
  wfile $::TB $::TBTEXT
  file mtime $::TB [expr {[clock seconds] - 100}]
  set ::autosave_backup 1
  xschem load $::TB
  xschem unselect_all
  unset -nocomplain ::T_AFTER ::T_LAST
}

# THE STAND-INS that record: `Ask Save` (ask_save) and the end of xschem (exit). Each question
# takes the next of ::ANSWERS; with none left: Cancel.
set ::ASKED {} ; set ::ANSWERS {} ; set ::EXITS 0
proc t_next {} {
  if {![llength $::ANSWERS]} { return {} }
  set a [lindex $::ANSWERS 0] ; set ::ANSWERS [lrange $::ANSWERS 1 end]
  return $a
}
rename ::ask_save ::t_real_ask_save
proc ::ask_save {{ask {save file?}} {cancel 1}} {
  ## issue 2240: THE DOOR'S OWN QUESTION, asked before the first line where the command was
  ## typed by hand over unsaved work (never in a script's call: a row of `press` that met it
  ## would show it here and fail). Recorded as {replay here} and answered Yes, taking none of
  ## ::ANSWERS: the typed rows over an unsaved edit expect it ONCE, in front of what they ask.
  if {[info exists ::ask_save_title] && $::ask_save_title eq {Replay action log}} { lappend ::ASKED {replay here} ; return yes }
  set cell {} ; regexp {"([^"]*)"} $ask -> cell
  lappend ::ASKED [list save $cell]
  set a [t_next]
  return [expr {$a eq {cancel} ? {} : $a}]
}
rename ::exit ::t_real_exit
proc ::exit {args} { incr ::EXITS ; return }
set T_EXIT_BODY [info body ::exit]
if {$GUI} { catch {ciw_create} ; update }
proc said_mark {} { if {$::GUI && [winfo exists .ciw.l.t]} { set ::T_CIW0 [.ciw.l.t index end-1c] } }
# the Command window's new lines: {the door's sentences; the red lines}
proc said {} {
  if {!($::GUI && [winfo exists .ciw.l.t])} { return {} }
  set out {}
  foreach l [split [.ciw.l.t get $::T_CIW0 end-1c] \n] { if {[string match {# replay*} $l]} { lappend out $l } }
  return $out
}
proc said_red {} {
  set out {}
  foreach {a b} [.ciw.l.t tag ranges error] {
    if {[.ciw.l.t compare $b <= $::T_CIW0]} continue
    foreach l [split [string trim [.ciw.l.t get $a $b]] \n] { lappend out $l }
  }
  return $out
}
# a script's call, with the answers its questions get: {the result, what was asked, the ends}
proc press {answers script} {
  set ::ASKED {} ; set ::ANSWERS $answers ; set ::EXITS 0
  said_mark
  if {[catch {uplevel #0 $script} r]} { set r "RAISED:[string range $r 0 160]" }
  catch {update}
  set ::ANSWERS {}
  return [list $r $::ASKED $::EXITS]
}
# a line TYPED in the Command window: {1 when ciw_exec raised, what was asked, the ends}
proc typed {answers line} {
  set ::ASKED {} ; set ::ANSWERS $answers ; set ::EXITS 0
  said_mark
  .ciw.c.e delete 1.0 end ; .ciw.c.e insert end $line
  set rc [catch {uplevel #0 ciw_exec} r]
  catch {update}
  set ::ANSWERS {}
  return [list $rc $::ASKED $::EXITS]
}
set SENT "# replay stopped at the quit line of {%s}: Quit was not carried out, xschem stays open; the lines before it have been applied"

if {[catch {

fresh ; del R2
set r [press {cancel} [list replay_action_log $LOGQ]]
check "B1 the command CALLED BY A SCRIPT, an unsaved edit: not asked, the quit line ends xschem as written, as before this issue (what was asked; ends of xschem)" \
  [list [lindex $r 1] [lindex $r 2]] [list {} 1]

# ---- ruling RA-7 (the last pass): A REPLAYED `xschem exit force` OVER WORK THAT WAS UNSAVED
# BEFORE THE REPLAY BEGAN is not carried out (replay_quit_line_force, src/xschem.tcl) --------
set OTHER [file join $scratch other.sch]
wfile $OTHER "$head\nC {devices/res} 100 0 0 0 {name=R7 value=7k}"
set LOGX [file join $scratch exit_force.log]
wfile $LOGX "# xschem action log\nxschem unselect_all\nxschem exit force\nset ::T_AFTER 1"
set LOGXE [file join $scratch edit_then_exit_force.log]
set LOGXC [file join $scratch edit_no_exit.log]
proc x_state {} { list [file tail [xschem get schname]] [xschem get modified] [has R1] [has R2] [info exists ::T_AFTER] }
proc x_baknames {} { set o {} ; foreach {n b} [baks] { lappend o $n } ; return $o }
proc x_tabs {} { set o {} ; foreach w [xschem windows] { lappend o [lindex $w 0]=[file tail [lindex $w 4]] } ; return $o }
proc x_one_window {} {
  foreach w [xschem windows] {
    set p [lindex $w 0]
    if {$p eq {.drw}} continue
    catch {xschem new_schematic switch $p {} 0} ; catch {xschem set_modify 0} ; catch {xschem new_schematic destroy $p {} 0}
  }
  catch {xschem new_schematic switch .drw {} 0}
}
set XSENT "# replay of {%s} stopped at its line 3, `xschem exit force`: the line was not carried out, because {%s} held unsaved work before the replay began and the line would discard it with no question; nothing is closed, the lines before it have been applied"

fresh ; del R2
set r [press {} [list uplevel #0 [list source $LOGX]]]
check "X6 A SCRIPT, no door (`source`, what `--script` does): `xschem exit force` over an unsaved edit is carried out as written, as before: the sheet is cleared, the file's next line ran, nothing asked (asked; the sheet, modified, R1, R2, the next line ran)" \
  [list [lindex $r 1] [x_state]] [list {} {untitled.sch 0 0 0 1}]
fresh ; del R2
set r [press {} [list replay_action_log $LOGX]]
check "X7 the older command CALLED BY A SCRIPT (it asks nothing, issue 2229): as before, carried out (asked; the sheet, modified, R1, R2, the next line ran)" \
  [list [lindex $r 1] [x_state]] [list {} {untitled.sch 0 0 0 1}]
if {!$GUI} {
  fresh ; del R2
  set r [press {} [list replay_action_log_run $LOGX]]
  check "X8 WITHOUT A DISPLAY the door carries the line out as written, as before (no box can come up there; the same rule as the quit line): the door's answer; asked; the sheet, modified, R1, R2, the next line ran" \
    [list [lindex $r 0] [lindex $r 1] [x_state]] [list 1 {} {untitled.sch 0 0 0 1}]
  puts "skip: X1 X2 X3 X4 X5 X9 X10 a replayed `xschem exit force` over unsaved work, on a display (no display: the line runs as written, row X8)"
} else {
  fresh ; del R2 ; update
  set b0 [x_baknames] ; set nm [xschem get schname]
  set r [press {} [list replay_action_log_run $LOGX]]
  check "X1 ONE TAB, an edit unsaved BEFORE the replay began; the door meets `xschem exit force`: NOT CARRIED OUT: the door answers 0, the sheet keeps its edit and its mark, its autosave copy is as it was, the file's next line did not run, no box, and ONE red sentence names the file, the line and the reason (the door's answer; asked; the sheet, modified, R1, R2, the next line ran; the autosave copies as before; the sentences; the red lines)" \
    [list [lindex $r 0] [lindex $r 1] [x_state] [expr {[x_baknames] eq $b0}] [said] [said_red]] \
    [list 0 {} {tb.sch 1 1 0 0} 1 [list [format $XSENT $LOGX $nm]] [list [format $XSENT $LOGX $nm]]]

  set r [typed {} "replay_action_log $LOGX"]
  check "X2 the same by the older command TYPED in the Command window (the road that asks as the door does): not carried out, the same one sentence (asked; the sheet, modified, R1, R2, the next line ran; the sentences)" \
    [list [lindex $r 1] [x_state] [said]] [list {{replay here}} {tb.sch 1 1 0 0} [list [format $XSENT $LOGX $nm]]]

  set tab0 $::tabbed_interface
  if {!$tab0} { set ::tabbed_interface 1 ; setup_tabbed_interface ; update }
  fresh ; del R2 ; update
  xschem new_schematic create {} $OTHER ; update
  xschem new_schematic switch .drw ; update
  set r [press {} [list replay_action_log_run $LOGX]]
  check "X3 TWO TABS, the edited bench in front: not carried out: both tabs are there, the bench in front with its edit and its mark, one sentence (the door's answer; the tabs; the tab in front; the sheet, modified, R1, R2, the next line ran; the sentences)" \
    [list [lindex $r 0] [x_tabs] [xschem get current_win_path] [x_state] [said]] \
    [list 0 {.drw=tb.sch .x1.drw=other.sch} .drw {tb.sch 1 1 0 0} [list [format $XSENT $LOGX $nm]]]
  xschem new_schematic switch .x1.drw ; update
  set r [press {} [list replay_action_log_run $LOGX]]
  catch {xschem new_schematic switch .drw} ; update
  check "X4 control, two tabs, the tab IN FRONT holds nothing unsaved (the edited bench is the other one): its `xschem exit force` is carried out as before: that tab is closed, no sentence but the door's own, the bench keeps its edit (the door's answer; the tabs; the bench: the sheet, modified, R1, R2, the next line ran; the sentences)" \
    [list [lindex $r 0] [x_tabs] [x_state] [said]] [list 1 {.drw=tb.sch} {tb.sch 1 1 0 1} [list "# replayed action log {$LOGX}"]]
  x_one_window
  if {!$tab0} { set ::tabbed_interface 0 ; setup_tabbed_interface ; update }

  fresh
  wfile $LOGXE "# xschem action log\nxschem unselect_all\nxschem select instance [idx R2]\nxschem delete\nxschem unselect_all\nxschem exit force\nset ::T_AFTER 1"
  set r [press {} [list replay_action_log_run $LOGXE]]
  check "X5 control (card N26, the reader's S-OK): the sheet was SAVED when the replay began and the replay itself made the edit: its `xschem exit force` is carried out as before, no box, no sentence but the door's own (the door's answer; asked; the sheet, modified, R1, R2, the next line ran; the sentences)" \
    [list [lindex $r 0] [lindex $r 1] [x_state] [said]] [list 1 {} {untitled.sch 0 0 0 1} [list "# replayed action log {$LOGXE}"]]

  fresh
  set r [press {} [list replay_action_log_run $LOGX]]
  check "X9 control (S-clean): nothing unsaved: `xschem exit force` is carried out as before (the door's answer; asked; the sheet, modified, R1, R2, the next line ran; the sentences)" \
    [list [lindex $r 0] [lindex $r 1] [x_state] [said]] [list 1 {} {untitled.sch 0 0 0 1} [list "# replayed action log {$LOGX}"]]

  fresh
  wfile $LOGXC "# xschem action log\nxschem unselect_all\nxschem select instance [idx R2]\nxschem delete\nxschem unselect_all\nset ::T_AFTER 1"
  set r [press {} [list replay_action_log_run $LOGXC]]
  check "X10 control (S-Cancel: the log of a close answered Cancel holds no close line): the edit is replayed, nothing else (the door's answer; asked; the sheet, modified, R1, R2, the next line ran; the sentences)" \
    [list [lindex $r 0] [lindex $r 1] [x_state] [said]] [list 1 {} {tb.sch 1 1 0 1} [list "# replayed action log {$LOGXC}"]]
}

if {!$GUI} {
  puts "skip: T1 T2 T3 T4 T5 T6 T7 T8 T9 T10 L1 the command typed in the Command window (no display: no Command window, and no box can come up)"
} else {
  fresh ; del R2
  set b0 [baks]
  ## (row B1 ended xschem through this suite's stand-in for `exit`: the `exit` branch of
  ## scheduler() raises replay_quit(asking) before its own end, and in a session the process
  ## is gone by then. Put down here, as a session that types the line has it.)
  set ::replay_quit(asking) 0
  set q0 [lsort -stride 2 [array get ::replay_quit]]
  set r [typed {cancel} "replay_action_log $LOGA"]
  check "T1 TYPED in the Command window, an unsaved edit, Cancel: asked once about the sheet, xschem is not ended, nothing is raised; the sheet, its edit, its mark and the autosave file (bytes) are as they were; the file's next line did not run; the door's sentence is in the Command window and no red line beside it (the typed line: raised, asked, ends; R2 on the sheet; modified; the autosave files as before; how many; the next line ran; R2 in the saved file; the sentences; the red lines)" \
    [list $r [has R2] [xschem get modified] [expr {[baks] eq $b0}] [expr {[llength $b0] / 2}] [info exists ::T_AFTER] [saved_has $TB R2] [said] [said_red]] \
    [list [list 0 {{replay here} {save tb.sch}} 0] 0 1 1 1 0 1 [list [format $SENT $LOGA]] [list [format $SENT $LOGA]]]
  check "T2 the door is as it was after it: its flags down and as they were before the line, `exit` the command it found, no file listed as running, the typed mark off" \
    [list [lsort -stride 2 [array get ::replay_quit]] [expr {[lsort -stride 2 [array get ::replay_quit]] eq $q0}] [expr {[info body ::exit] eq $T_EXIT_BODY}] [llength [info commands ::replay_quit_exit]] $::replay_quit_files [info exists ::typed_by_hand_in]] \
    [list {asking 0 live 0 stopped 0 taken 0} 1 1 0 {} 0]
  set r [typed {no} "replay_action_log $LOGQ"]
  check "T3 typed, No: asked once, xschem ends once, the saved file keeps the device the edit deleted, no autosave file is left (as at File > Quit Xschem)" \
    [list [lindex $r 1] [lindex $r 2] [saved_has $TB R2] [llength [baks]]] [list {{replay here} {save tb.sch}} 1 1 0]
  fresh ; del R2
  set r [typed {yes} "replay_action_log $LOGQ"]
  check "T4 typed, Yes: asked once, the sheet is saved with its edit, xschem ends once" \
    [list [lindex $r 1] [lindex $r 2] [saved_has $TB R2] [saved_has $TB R1]] [list {{replay here} {save tb.sch}} 1 0 1]
  fresh
  set r [typed {} "replay_action_log $LOGQ"]
  check "T5 typed, nothing unsaved: no question, xschem ends once" [list [lindex $r 1] [lindex $r 2]] [list {} 1]
  fresh ; del R2
  set r [typed {cancel} "replay_action_log $LOGE"]
  check "T6 typed, a log that ends with a typed `exit`, Cancel: asked once, xschem is not ended, the sentence said" \
    [list [lindex $r 1] [lindex $r 2] [said]] [list {{replay here} {save tb.sch}} 0 [list [format $SENT $LOGE]]]

  # issue 2294: the same command given in Tools > `Execute TCL command` (the dialog's own
  # evaluation of its text) asks at the quit line too
  proc t_tclcmd {line} {
    if {[catch {tclcmd} r] || ![winfo exists .tclcmd.t.t]} { return no-dialog }
    .tclcmd.t.t delete 1.0 end ; .tclcmd.t.t insert 1.0 $line
    set rc [catch {tclcmd_ok_button} r]
    catch {destroy .tclcmd}
    return $rc
  }
  fresh ; del R2
  set r [press {cancel} [list t_tclcmd "replay_action_log $LOGQ"]]
  check "T7 THE SAME COMMAND GIVEN IN Tools > `Execute TCL command`, an unsaved edit, Cancel at the quit line: behind the door's own question the quit line asks once about the sheet, xschem is not ended, the edit stays and the door's sentence is said (the quit line ended xschem there with no question) (the catch code of the dialog's button, what was asked, the ends; R2 is there; modified; the sentences)" \
    [list $r [has R2] [xschem get modified] [said]] [list [list 0 {{replay here} {save tb.sch}} 0] 0 1 [list [format $SENT $LOGQ]]]

  # NOT BUILT, and as before: `source <file>` typed; a proc that calls the command
  fresh ; del R2
  set r [typed {cancel} "source $LOGQ"]
  check "T7 the same file typed as `source <file>`: NOT asked, the quit line ends xschem as written (not built: the issue's Limits)" \
    [list [lindex $r 1] [lindex $r 2]] [list {} 1]
  fresh ; del R2
  proc ::t_script_replays {f} { return [replay_action_log $f] }
  set r [typed {cancel} "t_script_replays $LOGQ"]
  check "T8 a proc called by the typed line that calls the command (a script's road): not asked, the line ends xschem as written" \
    [list [lindex $r 1] [lindex $r 2]] [list {} 1]

  fresh
  .ciw.c.e delete 1.0 end ; .ciw.c.e insert end "set ::T_RES \[replay_action_log $LOGN\]"
  set ::T_RES {} ; catch {uplevel #0 ciw_exec} ; update
  check "T9 typed, a file with no quit line: the command answers what its last line answered, as before" \
    [list $::T_RES $::T_LAST] [list {the last line's value} {the last line's value}]
  fresh ; del R2
  set r [typed {cancel} "replay_action_log $LOGF"]
  check "T10 typed, a file whose line FAILS: nothing is asked, the Command window shows the failing line's own error in red, as before, the file's next line did not run, and the sentence of a quit line is not said (asked; ends; the red lines; the next line ran; the sentences)" \
    [list [lindex $r 1] [lindex $r 2] [said_red] [info exists ::T_AFTER] [said]] [list {{replay here}} 0 {{the line that fails}} 0 {}]

  # THE SESSION LOG after Cancel: the typed line is LIVE, and given again it asks again
  set LOGFN {} ; catch {set LOGFN [xschem get actionlog_filename]}
  if {$LOGFN eq {} || ![file exists $LOGFN]} {
    puts "skip: L1 the typed line in the session log after Cancel needs the session log (run with --logdir)"
  } else {
    fresh ; del R2
    set l0 [string length [rbin $LOGFN]]
    set r [typed {cancel} "replay_action_log $LOGA"]
    set tail [string range [rbin $LOGFN] $l0 end]
    set lines {}
    foreach l [split $tail \n] { if {$l ne {} && ([string index $l 0] ne {#} || [regexp {^# (failed|declined):} $l])} { lappend lines $l } }
    set PART [file join $scratch part_of_session.log]
    wfile $PART $tail
    set r2 [press {cancel} [list replay_action_log_run $PART]]
    check "L1 WITH THE SESSION LOG ON, typed, Cancel: the session's log holds a LIVE line for the typed one (not `# failed:`: the lines before the quit line were applied), and that line is the door's own command with the file and the record of its bytes (issue 2294: the typed line named the file alone); that part of the log given again through the door runs the file again and asks its Quit again, once, and ends nothing (the lines written; the replay's answer; asked; ends; the sentences)" \
      [list $lines [lindex $r2 0] [lindex $r2 1] [lindex $r2 2] [said]] \
      [list [list [concat [list replay_action_log_run $LOGA] [list [string length [rbin $LOGA]] [replay_log_sum [rbin $LOGA]]]]] 1 {{save tb.sch}} 0 [list [format $SENT $LOGA] "# replayed action log {$PART}"]]
  }
}

} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }
catch { fresh }
catch { xschem set_modify 0 }
t_finish
