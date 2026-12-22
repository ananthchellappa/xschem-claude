# test_session_ending_in_replay_writes_line_2233.tcl -- issue 2233: a session that ends inside
# a replay writes the line under way into its own log first.
#
# A file given to Tools > `Replay action log...`, or typed as `replay_action_log_run <file>`,
# whose quit line goes through ends xschem inside that line. The wrapper of the line (the
# Command window, the menu) writes it when its command comes back, and the Quit's own line
# is not written from inside a replay: the session's log held neither, so that log, given
# again, neither did what the file did nor ended. Now, where the Quit that a quit line asked
# is about to end xschem, the line under way is written into the session's log first
# (replay_quit_write_first, called by replay_quit_line), as the Command window writes a
# typed `exit` before it runs it.
#
# Every row is a SECOND XSCHEM that writes a session log of its own and really ends.
#   W1  a display: the typed `replay_action_log_run <file>`, the box answered No: the new
#       log's last live line is the typed line; the Quit's own line is not in it
#   W2  the same by Tools > `Replay action log...`: the menu entry's command
#   W3  the older typed command `replay_action_log <file>` (issue 2229): the door's own
#       command with the file and its record (issue 2294)
#   W4  nothing unsaved (no box): the typed line
#   W5  Cancel: the line is written by its wrapper as before, once, with its answer
#   W6  A REPLAY OF W1's LOG IN A FRESH XSCHEM ends as that session ended: the file's wire
#       is drawn, the Quit asks, No ends xschem at the quit line, the saved file is as the
#       session left it
#   W10 a text of two commands evaluated in Tools > `Execute TCL command`, the second the
#       door with the file: the text's two lines are written first (issue 2372)
#   N1  without a display (both arms start it): the quit line runs as written, xschem ends,
#       and the log holds no line of the replay (no wrapper there; as before)
#   U1  both arms: with nothing noted nothing is written, and the scope in which a replay
#       writes nothing is as deep after the write as before
#
# Every second xschem runs under `timeout`; a stall is a red (its status).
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
set scratch [test_scratch session_ends_in_replay_2233]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set TBTEXT "$head\nC {devices/res} 100 0 0 0 {name=R1 value=1k}\nC {devices/res} 300 0 0 0 {name=R2 value=2k}"
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
close $f

# A SECOND XSCHEM. <opts>: words of `gui` (on this suite's display; else --nogui). It loads
# tb.sch of a folder of its own, writes its session log into <folder>/logdir, runs <body>.
# Returns {its status, the lines of its report, 1 when the saved bench holds a wire}.
proc child {tag opts body {from {}}} {
  set dir [file join $::scratch $tag] ; file delete -force $dir ; file mkdir $dir
  wfile [file join $dir tb.sch] $::TBTEXT
  file mtime [file join $dir tb.sch] [expr {[clock seconds] - 100}]
  wfile [file join $dir wire.log] "# xschem action log\nxschem wire 100 100 200 100\nxschem exit closewindow force"
  wfile [file join $dir quit.log] "# xschem action log\nxschem unselect_all\nxschem exit closewindow force"
  set pre [string map [list @DIR@ $dir @DEFS@ [file join $::scratch library.defs] @FROM@ $from] {
set d {@DIR@}
set from {@FROM@}
set no_recent_files 1 ; set ::autosave_backup 0 ; set ::tabbed_interface 1
set ::XSCHEM_LIBRARY_DEFS {@DEFS@} ; set ::library_registry_defs_only 1 ; set ::XSCHEM_LIBRARY_PATH {}
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
# every box `.dialog` that comes up within 30 s is written down and answered with <button>
proc poll {button t0} {
  if {[llength [info commands winfo]] && [winfo exists .dialog] && [winfo ismapped .dialog]} {
    if {![info exists ::sight]} { set ::sight 1 ; after 150 [list poll $button $t0] ; return }
    unset ::sight
    rep "box [wm title .dialog] wires [xschem get wires]"
    catch {.dialog.f1.$button invoke}
  }
  if {[clock milliseconds] - $t0 < 30000} { after 80 [list poll $button $t0] }
}
proc ciw_type {cmd} {
  if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
  set e .ciw.c.e ; set ::cli_opt_pipe 0
  catch {raise .ciw} ; focus -force $e ; update
  $e delete 1.0 end ; $e insert end $cmd
  set n [llength $::ciw_history]
  event generate $e <KeyPress> -keysym Return ; event generate $e <KeyRelease> -keysym Return ; update
  if {[llength $::ciw_history] == $n} { ciw_exec }
}
proc menu_pick {top label} {
  set n [.menubar index end]
  for {set i 0} {$i <= $n} {incr i} {
    if {[.menubar type $i] ne {cascade} || [.menubar entrycget $i -label] ne $top} continue
    set m [.menubar entrycget $i -menu] ; catch {uplevel #0 [$m cget -postcommand]}
    set k [$m index end]
    for {set j 0} {$j <= $k} {incr j} {
      if {[$m type $j] eq {command} && [$m entrycget $j -label] eq $label} { $m invoke $j ; return picked }
    }
  }
  return no-entry
}
xschem load [file join $d tb.sch]
}]
  wfile [file join $dir child.tcl] "$pre\n$body"
  set cmd [list exec timeout 60 [info nameofexecutable]]
  if {[lsearch $opts gui] < 0} { lappend cmd --nogui }
  lappend cmd --pipe -q
  file mkdir [file join $dir logdir]
  lappend cmd --logdir [file join $dir logdir]
  lappend cmd --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null
  set st 0
  if {[catch {uplevel #0 $cmd}]} { set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}] }
  set rep {} ; catch {set rep [split [string trim [rbin [file join $dir report.txt]]] \n]}
  return [list $st $rep [regexp -line {^N 100 100 200 100} [rbin [file join $dir tb.sch]]]]
}
# the file of a child's session log; its live lines, answers and comments of a line that
# did not run (the folder's own path cut from them)
proc logfile {tag} { return [lindex [glob -nocomplain -directory [file join $::scratch $tag logdir] *] 0] }
proc loglines {tag} {
  set o {}
  foreach f [glob -nocomplain -directory [file join $::scratch $tag logdir] *] {
    foreach l [split [rbin $f] \n] {
      set l [string map [list [file join $::scratch $tag]/ {}] $l]
      if {$l eq {} || [regexp {^# (xschem action log|launch:|cwd:)} $l]} continue
      if {[string index $l 0] ne {#} || [regexp {^(# failed:|# declined:|#= |#! )} $l]} { lappend o $l }
    }
  }
  return $o
}

if {[catch {

# U1: the write itself
set d0 [xschem get actionlog_suppress]
set ::replay_quit_under_way {}
set r1 [catch {replay_quit_write_first} e1]
xschem log_action -suppress push
set ::replay_quit_under_way [list ciw_exec {set ::t_2233_marker 1}]
set r2 [catch {replay_quit_write_first} e2]
set d1 [xschem get actionlog_suppress]
set r3 [catch {replay_quit_write_first} e3]
xschem log_action -suppress pop
check "U1 with no line noted nothing is raised; a noted line is written once (the note is taken); the scope in which a replay writes nothing is as deep after the write as before, and comes off as before (raised with nothing noted; raised with a line; the note after; the depth inside the scope after the write; raised at a second call; the depth at the end is the depth at the start)" \
  [list $r1 $r2 $::replay_quit_under_way $d1 $r3 [expr {[xschem get actionlog_suppress] == $d0}]] [list 0 0 {} [expr {$d0 + 1}] 0 1]
set LOGFN {} ; catch {set LOGFN [xschem get actionlog_filename]}
if {$LOGFN ne {} && [file exists $LOGFN]} {
  check "U2 with the session log on: the line noted was written into the log, once, from inside the scope" \
    [regexp -all -line {^set ::t_2233_marker 1$} [rbin $LOGFN]] 1
} else {
  puts "skip: U2 the line noted is in the session log (this session writes none: run with --logdir)"
}

# N1: without a display
# (issue 2294: the door's line carries the record of the log it read: the count of its bytes and
# their checksum, as the product works them out)
proc doorrec {text} { return [list [string length $text] [replay_log_sum $text]] }
set RW [doorrec "# xschem action log\nxschem wire 100 100 200 100\nxschem exit closewindow force\n"]
set RQ [doorrec "# xschem action log\nxschem unselect_all\nxschem exit closewindow force\n"]
set r [child n1 {} "xschem wire 300 300 400 300\nset r \[replay_action_log_run \[file join \$d quit.log\]\] ; rep \"after the door: \$r\"\nexit 9"]
check "N1 WITHOUT A DISPLAY (a second xschem, the door called by its script, an unsaved wire): the quit line runs as written, xschem ends at it with status 0, and its log holds no line of the replay (no wrapper writes there; as before this issue) (status; the report; the log's lines of the door or of a Quit)" \
  [list [lindex $r 0] [lindex $r 1] [lsearch -all -inline -regexp [loglines n1] {replay_action_log|exit}]] [list 0 {} {}]

if {!$GUI} {
  puts "skip: W1 W2 W3 W4 W5 W6 W7 W8 W9 W10 a second xschem on the display, the line typed or picked by the menu, the real box (no display)"
} else {
  set got {}
  foreach {tag button road} {
    w1_typed_no     b3 {ciw_type "replay_action_log_run [file join $d wire.log]"}
    w2_menu_no      b3 {proc ::tk_getOpenFile {args} { return [file join $::d wire.log] } ; menu_pick Tools {Replay action log...}}
    w3_older_no     b3 {ciw_type "replay_action_log [file join $d wire.log]"}
    w4_typed_clean  b3 {ciw_type "replay_action_log_run [file join $d quit.log]"}
    w5_typed_cancel b2 {ciw_type "replay_action_log_run [file join $d wire.log]"}
  } {
    set r [child $tag {gui} "set w0 \[xschem get wires\]\nafter 100 \[list poll $button \[clock milliseconds\]\]\n$road\nupdate\nrep \"after the door: wires \[expr {\[xschem get wires\] - \$w0}\] modified \[xschem get modified\]\"\nxschem set_modify 0\nexit 7"]
    lappend got [list [lindex $r 0] [lindex $r 1] [loglines $tag]]
  }
  check "W1 THE TYPED LINE, the Quit goes through (the box answered No): the process ends inside the line with status 0, and the new session's log holds the typed line as its last live line; the Quit's own line is not in it (status; the report; the log's lines)" \
    [lindex $got 0] [list 0 {{box Ask Save wires 1}} [list [concat {replay_action_log_run wire.log} $RW]]]
  check "W2 Tools > `Replay action log...`, the chooser answered with the file, No: status 0, and the log holds the door's own command WITH THE FILE THE CHOOSER GAVE (not the menu entry's command, which names no file)" \
    [lindex $got 1] [list 0 {{box Ask Save wires 1}} [list [concat {replay_action_log_run wire.log} $RW]]]
  check "W3 the older typed command `replay_action_log <file>` (issue 2229), No: status 0, and the log holds the door's own command with the file and its record in the place of the typed line (issue 2294: the typed line named the file alone)" \
    [lindex $got 2] [list 0 {{box Ask Save wires 1}} [list [concat {replay_action_log_run wire.log} $RW]]]
  check "W4 the typed line with NOTHING UNSAVED (no box): xschem ends at the quit line with status 0, and the log holds the typed line" \
    [lindex $got 3] [list 0 {} [list [concat {replay_action_log_run quit.log} $RQ]]]
  check "W5 CANCEL: xschem stays with the wire, and the line is written by its wrapper as before, ONCE, with its answer (status of the script's own end; the report; the log's lines)" \
    [lindex $got 4] [list 7 {{box Ask Save wires 1} {after the door: wires 1 modified 1}} [list [concat {replay_action_log_run wire.log} $RW] {#= 0}]]

  # W6: THE LOG OF W1's SESSION, GIVEN AGAIN IN A FRESH XSCHEM (on the files that session
  # started from). The session ended so: the wire drawn, one box `Ask Save`, No, xschem
  # ended with status 0 at the quit line, the saved bench without the wire.
  set LOG1 [logfile w1_typed_no]
  set saved1 [regexp -line {^N 100 100 200 100} [rbin [file join $scratch w1_typed_no tb.sch]]]
  set r [child w6_replay {gui} "after 100 \[list poll b3 \[clock milliseconds\]\]\nset r \[replay_action_log_run \$from\] ; rep \"after the door: \$r wires \[xschem get wires\]\"\nxschem set_modify 0\nexit 7" $LOG1]
  check "W6 THE LOG OF THAT SESSION, GIVEN AGAIN in a fresh xschem through the door: it ends as the session ended: the file's wire is drawn (the box sees it), the Quit asks once, No ends xschem at the quit line with status 0 (nothing after it runs), and the saved bench is as the session left it, without the wire (the log has lines; status; the report; the saved bench holds the wire: the session's, the replay's)" \
    [list [expr {$LOG1 ne {} && [file size $LOG1] > 0}] [lindex $r 0] [lindex $r 1] $saved1 [lindex $r 2]] \
    [list 1 0 {{box Ask Save wires 1}} 0 0]

  # W7: THE LOG OF W2's SESSION (the menu's road), GIVEN AGAIN IN A FRESH XSCHEM. A chooser
  # that came up there would have nobody to answer it: the stand-in counts its calls.
  set LOG2 [logfile w2_menu_no]
  set r [child w7_replay_menu {gui} "set ::t_ch 0\nproc ::tk_getOpenFile {args} { incr ::t_ch ; return {} }\nafter 100 \[list poll b3 \[clock milliseconds\]\]\nset r \[replay_action_log_run \$from\] ; rep \"after the door: \$r wires \[xschem get wires\] choosers \$::t_ch\"\nxschem set_modify 0\nexit 7" $LOG2]
  check "W7 THE LOG OF THE SESSION THAT ENDED INSIDE THE MENU'S REPLAY, GIVEN AGAIN in a fresh xschem: NO CHOOSER comes up; the file runs again (its wire is drawn, the box sees it), the Quit asks once, No ends xschem at the quit line with status 0, the saved bench without the wire (the log has lines; status; the report; the saved bench holds the wire)" \
    [list [expr {$LOG2 ne {} && [file size $LOG2] > 0}] [lindex $r 0] [lindex $r 1] [lindex $r 2]] \
    [list 1 0 {{box Ask Save wires 1}} 0]

  # W8, W9 (the last pass; the closing reader's F8): A FILE WHOSE NAME NEEDS QUOTING, a blank
  # and a `$`: the line written first is a Tcl list of two words, and it gives the file again
  set road {file copy -force [file join $d wire.log] [file join $d {wi re$.log}] ; proc ::tk_getOpenFile {args} { return [file join $::d {wi re$.log}] } ; menu_pick Tools {Replay action log...}}
  set r [child w8_menu_name {gui} "set w0 \[xschem get wires\]\nafter 100 \[list poll b3 \[clock milliseconds\]\]\n$road\nupdate\nrep \"after the door: wires \[expr {\[xschem get wires\] - \$w0}\] modified \[xschem get modified\]\"\nxschem set_modify 0\nexit 7"]
  set l8 [loglines w8_menu_name]
  set word {not one line of four words}
  if {[llength $l8] == 1 && ![catch {llength [lindex $l8 0]} n8] && $n8 == 4} { set word [lindex [lindex $l8 0] 1] }
  check "W8 A FILE NAME WITH A BLANK AND A `\$` (`wi re\$.log`), Tools > `Replay action log...`, No: status 0, and the line written first is ONE Tcl command of four words (the command, the file's name, the count of its bytes and their checksum: issue 2294) whose second word is the file's name, letter for letter (status; the report; the log's lines; the second word of the line)" \
    [list [lindex $r 0] [lindex $r 1] $l8 $word] [list 0 {{box Ask Save wires 1}} [list [concat [list replay_action_log_run {wi re$.log}] $RW]] {wi re$.log}]
  set LOG8 [logfile w8_menu_name]
  set r [child w9_replay_name {gui} "set ::t_ch 0\nproc ::tk_getOpenFile {args} { incr ::t_ch ; return {} }\nafter 100 \[list poll b3 \[clock milliseconds\]\]\nset r \[replay_action_log_run \$from\] ; rep \"after the door: \$r wires \[xschem get wires\] choosers \$::t_ch\"\nxschem set_modify 0\nexit 7" $LOG8]
  check "W9 THAT LOG GIVEN AGAIN in a fresh xschem: no chooser, the file with the blank and the `\$` in its name runs again (its wire is drawn, the box sees it), the Quit asks once, No ends xschem with status 0 (the log has lines; status; the report; the saved bench holds the wire)" \
    [list [expr {$LOG8 ne {} && [file size $LOG8] > 0}] [lindex $r 0] [lindex $r 1] [lindex $r 2]] \
    [list 1 0 {{box Ask Save wires 1}} 0]

  # W10: THE SAME THROUGH Tools > `Execute TCL command` (issue 2372: its text is a typed text
  # for the doors): a text of two commands, a variable set and then the door with the file.
  # The dialog is opened by its command, so that the pick of its menu entry leaves no line.
  set road {tclcmd ; update ; .tclcmd.t.t delete 1.0 end ; .tclcmd.t.t insert 1.0 "set ::t_2233_text 1\nreplay_action_log_run [file join $d wire.log]" ; .tclcmd.b.ok invoke}
  set r [child w10_text_no {gui} "set w0 \[xschem get wires\]\nafter 100 \[list poll b3 \[clock milliseconds\]\]\n$road\nupdate\nrep \"after the door: wires \[expr {\[xschem get wires\] - \$w0}\] modified \[xschem get modified\]\"\nxschem set_modify 0\nexit 7"]
  check "W10 A TEXT OF TWO COMMANDS EVALUATED IN Tools > `Execute TCL command` (a variable set, then the door with the file), the Quit goes through (No): the process ends inside the text with status 0, and the log holds the text's two lines, written first, as it holds a line typed in the Command window (status; the report; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [loglines w10_text_no]] [list 0 {{box Ask Save wires 1}} [list {set ::t_2233_text 1} {replay_action_log_run wire.log}]]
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
