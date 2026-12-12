# test_replay_door_says_chooser_error_2230.tcl -- issue 2230: the door of Tools > `Replay
# action log...` says the error of its file chooser.
#
# replay_action_log_dialog ran its chooser (tk_getOpenFile) inside a `catch` that kept
# nothing: when the chooser raised, the door answered 0 and said no word. It now says one
# sentence the way the door says its other outcomes (the Command window), with the error's
# own words and the way to give the file by name (replay_action_log_run <file>).
# (The card's second thing, the chooser's filter, is issue 2196's first thing and is in that
# issue's suite.)
#
#   E1  a display: the chooser raises (a stand-in): one sentence, the door answers 0, raises
#       nothing, the sheet is as it was
#   E2  a display: the chooser given up (it answers nothing): no sentence, as before
#   E3  a display: the chooser answers a file: the file is replayed, as before
#   E4  a display: the cure the sentence names is followed as it is written, typed in the
#       Command window: the file is replayed
#   E5  a display: with the Command window closed the sentence is in its pane
#   N1  without a display: the door answers 0 and raises nothing, as before (there is no
#       chooser and no Command window)
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
set no_recent_files 1
set ::autosave_backup 0
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch replay_chooser_error_2230]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }

set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set TB [file join $scratch tb.sch]
wfile $TB "$head\nC {devices/res} 100 0 0 0 {name=R1 value=1k}"
set WIRE [file join $scratch wire.log]
wfile $WIRE "# xschem action log\nxschem wire 100 100 200 100"
proc fresh {} { xschem set_modify 0 ; xschem clear force ; xschem load $::TB ; xschem unselect_all }
set SENT "# replay: the file chooser failed and nothing was replayed (%s). To give the file by name, type: replay_action_log_run <file>"

if {[catch {

if {!$GUI} {
  fresh
  set w0 [xschem get wires]
  set rc [catch {replay_action_log_dialog} r]
  check "N1 WITHOUT A DISPLAY the door has no chooser and no Command window: it answers 0 and raises nothing, as before; nothing was replayed (raised; the answer; wires drawn)" \
    [list $rc $r [expr {[xschem get wires] - $w0}]] [list 0 0 0]
  puts "skip: E1 E2 E3 E4 E5 the chooser's error said in the Command window (no display: no chooser, no Command window)"
} else {
  catch {ciw_create} ; update
  proc said_mark {} { set ::T_CIW0 [.ciw.l.t index end-1c] }
  proc said {} {
    set out {}
    foreach l [split [.ciw.l.t get $::T_CIW0 end-1c] \n] { if {[string match {# replay*} $l]} { lappend out $l } }
    return $out
  }
  rename ::tk_getOpenFile ::t_real_chooser
  set ::t_ch_args {}

  fresh
  set w0 [xschem get wires]
  proc ::tk_getOpenFile {args} { set ::t_ch_args $args ; error "stand-in: the chooser cannot come up" }
  said_mark
  set rc [catch {replay_action_log_dialog} r]
  update
  check "E1 the chooser RAISES (a stand-in): the door says ONE sentence in the Command window, with the error's own words and the way to give the file by name; it answers 0 and raises nothing; nothing was replayed and the sheet is not marked changed (raised; the answer; the lines said; wires drawn; modified)" \
    [list $rc $r [said] [expr {[xschem get wires] - $w0}] [xschem get modified]] \
    [list 0 0 [list [format $SENT {stand-in: the chooser cannot come up}]] 0 0]
  check "E1b the chooser was asked with the door's title and the door's own file types" \
    [list [dict get $::t_ch_args -title] [expr {![catch {replay_action_log_filetypes} t_ft] && [dict get $::t_ch_args -filetypes] eq $t_ft}]] \
    [list {Replay action log} 1]

  proc ::tk_getOpenFile {args} { return {} }
  said_mark
  set rc [catch {replay_action_log_dialog} r]
  update
  check "E2 the chooser GIVEN UP (it answers nothing): the door answers 0 and says nothing, as before (raised; the answer; the lines said)" \
    [list $rc $r [said]] [list 0 0 {}]

  proc ::tk_getOpenFile {args} { return $::WIRE }
  said_mark
  set rc [catch {replay_action_log_dialog} r]
  update
  check "E3 the chooser ANSWERS A FILE: the file is replayed (one wire) and the door says its `replayed` line, as before (raised; the answer; the lines said; wires drawn)" \
    [list $rc $r [said] [expr {[xschem get wires] - $w0}]] \
    [list 0 1 [list "# replayed action log {$WIRE}"] 1]

  # THE CURE THE SENTENCE NAMES, followed as written right after the failure: the line typed
  # in the Command window
  fresh
  set w0 [xschem get wires]
  proc ::tk_getOpenFile {args} { error "stand-in: the chooser cannot come up" }
  catch {replay_action_log_dialog}
  said_mark
  .ciw.c.e delete 1.0 end ; .ciw.c.e insert end "replay_action_log_run $WIRE"
  set rc [catch {ciw_exec} r]
  update
  check "E4 THE CURE AS IT IS WRITTEN, right after the failure: `replay_action_log_run <file>` typed in the Command window replays the file (raised; the lines said; wires drawn)" \
    [list $rc [said] [expr {[xschem get wires] - $w0}]] [list 0 [list "# replayed action log {$WIRE}"] 1]

  # the Command window closed: it is withdrawn, its pane stays
  fresh
  set up [expr {[wm state .ciw] ne {withdrawn}}]
  catch {wm withdraw .ciw} ; update
  said_mark
  set rc [catch {replay_action_log_dialog} r]
  update
  check "E5 with the Command window closed the sentence is in the window's pane for when it is raised (raised; the answer; the lines said)" \
    [list $rc $r [said]] [list 0 0 [list [format $SENT {stand-in: the chooser cannot come up}]]]
  if {$up} { catch {wm deiconify .ciw} ; update }

  rename ::tk_getOpenFile {} ; rename ::t_real_chooser ::tk_getOpenFile
}

} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }

catch { xschem set_modify 0 }
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
