# test_replayed_quit_line_asks_2169.tcl -- issue 2169: a quit line met by Tools > `Replay
# action log...` asks as File > `Quit Xschem` does.
#
# A session that ends writes its end as the last line of its log (`xschem exit closewindow
# force`; `exit` where that word was typed in the Command window). The log given again whole
# ended xschem at once and asked nothing, over the unsaved edits of the session it was given
# to; with a second tab open it closed the tab in front by force instead.
#
#   Q   ONE WINDOW. `Ask Save` and `exit` are stand-ins that record (the first gives the
#       next answer, the second counts). The door (replay_action_log_run) on a file with the
#       session's quit line and on one with a typed `exit`: nothing unsaved ends xschem with
#       no question; ON A DISPLAY an unsaved edit is asked about ONCE; Cancel leaves the
#       sheet, its edit and the autosave file (bytes read from disk), stops the replay before
#       the file's next line and says one sentence; No and Yes end xschem. The next Quit and
#       the next replay ask again. A script's own road (`source`, replay_action_log, a forced
#       exit) is not asked.
#   W   without a display no box can come up: the line is NOT asked about, it runs as
#       written, and the door says nothing (rows W1, W2 with the stand-ins).
#   N   A SECOND XSCHEM WITHOUT A DISPLAY, the real end of the process (both arms start it):
#       its status and whether it went past the quit line; without `-q` and with it, with an
#       edit and without, an edit in another tab, a typed `exit` line. No run stands; the
#       terminal holds no `winfo` and no sentence of the door.
#   X   A SECOND XSCHEM ON THE DISPLAY (the display arm): a timer's `exit 124` while a line
#       of the door's file waits ends xschem with 124 and raises no box, with an unsaved
#       edit too (a suite's watchdog; X5 a timer's `xschem exit closewindow force`); the real box
#       answered No ends the process at the quit
#       line; answered Cancel the process goes on and its own `exit 7` ends it with 7.
#       X6 (the join with issue 2171): what the NEW session's log holds after a file that
#       drew a wire met the quit line, by the typed line and by the Tools menu's entry.
#   T   on a display: TABS. The edit is in a tab that is not in front: the quit line asks about
#       it as File > Quit Xschem does; Cancel leaves both tabs. One row answers the real box.
#       T4: a line typed by hand without `force` asks its own box and is not asked again.
#       T5: with the Command window closed the sentence is in its pane.
#
# Every second xschem runs under `timeout`; a stall is a red (its status, the time it took).
# Every wait is a poll with a bound. Rows read the sheet, the tabs and the FILES from disk.
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc group {name script} {
  if {[catch {uplevel 1 $script} e] == 1} {
    puts "FAIL: group $name ABORTED -> $e : FAIL"
    puts $::errorInfo
    incr ::fail
  }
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
set scratch [test_scratch replayed_quit_2169]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }

# THE FIXTURE, in the scratch folder: tb (R1, R2), other (R7); two files as a session writes
# its log's end, one with a line after the end.
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set TBTEXT "$head\nC {devices/res} 100 0 0 0 {name=R1 value=1k}\nC {devices/res} 300 0 0 0 {name=R2 value=2k}"
set OTHERTEXT "$head\nC {devices/res} 100 0 0 0 {name=R7 value=7k}"
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set TB    [file join $scratch tb.sch]
set OTHER [file join $scratch other.sch]
set LOGQ  [file join $scratch session_quit.log]
set LOGE  [file join $scratch session_typed_exit.log]
set LOGA  [file join $scratch session_quit_then_more.log]
wfile $LOGQ "# xschem action log\nxschem unselect_all\nxschem exit closewindow force"
wfile $LOGE "# xschem action log\nxschem unselect_all\nexit"
wfile $LOGA "# xschem action log\nxschem unselect_all\nxschem exit closewindow force\nset ::T_AFTER 1"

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
# the autosave files beside the cells, each with its bytes: what a Cancel must leave
proc baks {} {
  set out {}
  foreach f [lsort [glob -nocomplain -directory $::scratch -tails *~*]] {
    lappend out $f [rbin [file join $::scratch $f]]
  }
  return $out
}
proc one_window {} {
  foreach w [xschem windows] {
    set p [lindex $w 0]
    if {$p eq {.drw}} continue
    catch {xschem new_schematic switch $p {} 0}
    catch {xschem set_modify 0}
    catch {xschem new_schematic destroy $p {} 0}
  }
  catch {xschem new_schematic switch .drw {} 0}
}
proc fresh {} {
  one_window
  xschem set_modify 0
  xschem clear force
  foreach f [glob -nocomplain -directory $::scratch *~*] { file delete -force $f }
  wfile $::TB $::TBTEXT ; wfile $::OTHER $::OTHERTEXT
  foreach f [list $::TB $::OTHER] { file mtime $f [expr {[clock seconds] - 100}] }
  set ::autosave_backup 1
  xschem load $::TB
  xschem unselect_all
  unset -nocomplain ::T_AFTER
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
proc ::t_stand_ask_save {{ask {save file?}} {cancel 1}} {
  set cell {} ; regexp {"([^"]*)"} $ask -> cell
  lappend ::ASKED [list save $cell [file tail [xschem get schname]]]
  set a [t_next]
  return [expr {$a eq {cancel} ? {} : $a}]
}
rename ::t_stand_ask_save ::ask_save
rename ::exit ::t_real_exit
proc ::exit {args} { incr ::EXITS ; return }
set T_EXIT_BODY [info body ::exit]
# what the door said: the Command window's new lines on a display; without one, any line
# `# replay...` that reached stderr (none is due: the door says nothing there)
if {$GUI} { catch {ciw_create} }
set ::ERRLINES {}
proc said_mark {} {
  set ::ERRLINES {}
  if {$::GUI && [winfo exists .ciw.l.t]} { set ::T_CIW0 [.ciw.l.t index end-1c] }
}
proc said {} {
  if {$::GUI && [winfo exists .ciw.l.t]} {
    set out {}
    foreach l [split [.ciw.l.t get $::T_CIW0 end-1c] \n] { if {[string match {# replay*} $l]} { lappend out $l } }
    return $out
  }
  return $::ERRLINES
}
rename ::puts ::t_real_puts
proc ::puts {args} {
  if {[llength $args] == 2 && [lindex $args 0] eq {stderr} && [string match {# replay*} [lindex $args 1]]} {
    lappend ::ERRLINES [lindex $args 1]
    return
  }
  uplevel 1 [linsert $args 0 ::t_real_puts]
}
# a door pressed with the answers its questions get: {what the door answered, what was asked,
# how often xschem ended}
proc press {answers script} {
  set ::ASKED {} ; set ::ANSWERS $answers ; set ::EXITS 0
  said_mark
  if {[catch {uplevel #0 $script} r]} { set r "RAISED:[string range $r 0 160]" }
  catch {update}
  set ::ANSWERS {}
  return [list $r $::ASKED $::EXITS]
}
set SENT "# replay stopped at the quit line of {%s}: Quit was not carried out, xschem stays open; the lines before it have been applied"

if {[catch {

# ── Q: ONE WINDOW (the questions on a display; rows W1, W2 without one) ─────────
group Q {
  fresh
  set r [press {} [list replay_action_log_run $LOGQ]]
  check "Q1 nothing unsaved, the session's quit line: no question, xschem ends once, the door answers 1" \
    $r [list 1 {} 1]

  if {!$GUI} {
    puts "skip: Q2 Q3 Q4 Q5 Q6 Q7 Q8 Q9 Q10 the questions at the quit line (no display: no box can come up, rows W1 W2 and N1 to N6)"
    fresh ; del R2
    set r [press {cancel} [list replay_action_log_run $LOGQ]]
    check "W1 WITHOUT A DISPLAY no box can come up: the quit line is not asked about, it runs as written (xschem ends once), the door says nothing; the door is as it was after it" \
      [list [lindex $r 1] [lindex $r 2] [said] [lsort -stride 2 [array get ::replay_quit]] [expr {[info body ::exit] eq $T_EXIT_BODY}] [llength [info commands ::replay_quit_exit]] $::replay_quit_files] \
      [list {} 1 {} {asking 0 live 0 stopped 0 taken 0} 1 0 {}]
    fresh ; del R2
    set r [press {cancel} [list replay_action_log_run $LOGE]]
    check "W2 ...and so is a typed `exit` line: not asked about, xschem ends once, nothing said" \
      [list [lindex $r 1] [lindex $r 2] [said]] [list {} 1 {}]
  } else {
  fresh ; del R2
  set b0 [baks]
  set r [press {cancel} [list replay_action_log_run $LOGA]]
  check "Q2 an unsaved edit, Cancel: asked once about the sheet, xschem is not ended, the door answers 0; the sheet, its edit, its mark and the autosave file (bytes) are as they were; the file's next line did not run" \
    [list $r [has R2] [has R1] [xschem get modified] [expr {[baks] eq $b0}] [llength $b0] [info exists ::T_AFTER] [saved_has $TB R2]] \
    [list [list 0 {{save tb.sch tb.sch}} 0] 0 1 1 1 2 0 1]
  check "Q3 ...and the door said one sentence, where it says its outcomes" \
    [said] [list [format $SENT $LOGA]]
  check "Q4 the door is as it was after it: its flags down, `exit` the command it found" \
    [list [lsort -stride 2 [array get ::replay_quit]] [expr {[info body ::exit] eq $T_EXIT_BODY}] [llength [info commands ::replay_quit_exit]] $::replay_quit_files] \
    [list {asking 0 live 0 stopped 0 taken 0} 1 0 {}]
  set r [press {cancel} {quit_xschem}]
  check "Q5 the NEXT File > Quit Xschem asks as ever (once; Cancel: nothing ended)" \
    [list [lindex $r 1] [lindex $r 2] [has R2] [xschem get modified]] [list {{save tb.sch tb.sch}} 0 0 1]
  set r [press {cancel} [list replay_action_log_run $LOGQ]]
  check "Q6 the log given a second time asks again, once" \
    [list [lindex $r 0] [lindex $r 1] [lindex $r 2]] [list 0 {{save tb.sch tb.sch}} 0]

  set r [press {no} [list replay_action_log_run $LOGQ]]
  check "Q7 No: asked once, xschem ends once, the saved file keeps the device the edit deleted, the autosave file is gone (as at File > Quit Xschem)" \
    [list [lindex $r 1] [lindex $r 2] [saved_has $TB R2] [llength [baks]]] [list {{save tb.sch tb.sch}} 1 1 0]

  fresh ; del R2
  set r [press {yes} [list replay_action_log_run $LOGQ]]
  check "Q8 Yes: asked once, the sheet is saved with its edit, xschem ends once" \
    [list [lindex $r 1] [lindex $r 2] [saved_has $TB R2] [saved_has $TB R1]] [list {{save tb.sch tb.sch}} 1 0 1]

  fresh ; del R2
  set b0 [baks]
  set r [press {cancel} [list replay_action_log_run $LOGE]]
  check "Q9 a log that ends with a typed `exit`, Cancel: asked once, xschem is not ended, the edit and the autosave file as they were, the sentence said" \
    [list $r [has R2] [xschem get modified] [expr {[baks] eq $b0}] [said]] \
    [list [list 0 {{save tb.sch tb.sch}} 0] 0 1 1 [list [format $SENT $LOGE]]]
  set r [press {no} [list replay_action_log_run $LOGE]]
  check "Q10 the typed `exit`, No: asked once, xschem ends once" \
    [list [lindex $r 1] [lindex $r 2]] [list {{save tb.sch tb.sch}} 1]

  # A FILE THAT GIVES A FILE TO THE DOOR: each quit line is a line of a file the door runs
  fresh ; del R2
  set LOGIN [file join $scratch session_inner.log] ; set LOGOUT [file join $scratch session_outer.log]
  wfile $LOGIN "# xschem action log\nxschem exit closewindow force"
  # (issue 2294: the door's line inside a file that is being replayed carries the record of the
  # log's bytes; a line without it stops the replay)
  wfile $LOGOUT "# xschem action log\nset ::T_INNER \[[replay_door_line $LOGIN [replay_log_record $LOGIN]]\]\nexit"
  set ::T_INNER {}
  set r [press {cancel cancel} [list replay_action_log_run $LOGOUT]]
  check "Q15 a file whose line gives another file to the door: the inner file's quit line asks (Cancel: the inner door answers 0) and the outer file's `exit` line asks (Cancel: the outer door answers 0): two questions, two sentences, xschem is not ended; after it `exit` is the command it found and no file is listed as running" \
    [list [lindex $r 0] $::T_INNER [llength [lindex $r 1]] [lindex $r 2] [said] [expr {[info body ::exit] eq $T_EXIT_BODY}] $::replay_quit_files] \
    [list 0 0 2 0 [list [format $SENT $LOGIN] [format $SENT $LOGOUT]] 1 {}]
  }
  fresh
  set r [press {} [list replay_action_log_run $LOGE]]
  check "Q11 the typed `exit` with nothing unsaved: no question, xschem ends once" \
    [list [lindex $r 1] [lindex $r 2]] [list {} 1]

  # A QUIT THAT IS NOT A LINE OF THE FILE IS NOT ASKED AGAIN AT ITS OWN END: the file's line is
  # `quit_xschem` (typed in a session and cancelled there, it is a live line of the log); the
  # same road is a File > Quit Xschem pressed by hand while a line of the replay waits
  fresh ; del R2
  set LOGT [file join $scratch session_typed_quit_proc.log]
  wfile $LOGT "# xschem action log\nquit_xschem"
  set r [press {no} [list replay_action_log_run $LOGT]]
  check "Q14 a file whose line is `quit_xschem`: that Quit asks once and is not asked a second time at its own end; No ends xschem once" \
    [list [lindex $r 1] [lindex $r 2]] [list {{save tb.sch tb.sch}} 1]

  # NOT THE DOOR: a script's own roads end xschem as the line says
  fresh ; del R2
  set r [press {cancel} [list replay_action_log $LOGQ]]
  check "Q12 the same file given to replay_action_log by a script: not asked, the line ends xschem as written" \
    [list [lindex $r 1] [lindex $r 2]] [list {} 1]
  fresh ; del R2
  set r [press {cancel} {xschem exit closewindow force}]
  check "Q13 a script's own `xschem exit closewindow force`: not asked" \
    [list [lindex $r 1] [lindex $r 2]] [list {} 1]
}

# ── N, X: A SECOND XSCHEM, the real end of the process ─────────────────────────
# <opts>: words of `gui` (on this suite's display; else --nogui) and `noq` (without -q).
# The child loads tb.sch of a folder of its own, then runs <body>. Returns {its status, the
# lines of its report, the files of its folder after it ended, 1 when its terminal holds
# `winfo` or a sentence of the door, the milliseconds it took}. Under `timeout 60`: a stall
# is status 124 after 60 s.
proc child {tag opts body} {
  set dir [file join $::scratch $tag] ; file delete -force $dir ; file mkdir $dir
  wfile [file join $dir tb.sch] $::TBTEXT ; wfile [file join $dir other.sch] $::OTHERTEXT
  foreach f {tb.sch other.sch} { file mtime [file join $dir $f] [expr {[clock seconds] - 100}] }
  wfile [file join $dir quit.log] "# xschem action log\nxschem unselect_all\nxschem exit closewindow force\nrep {the line after the quit line}"
  wfile [file join $dir typed_exit.log] "# xschem action log\nxschem unselect_all\nexit\nrep {the line after the quit line}"
  wfile [file join $dir waits.log] "# xschem action log\nxschem unselect_all\nvwait ::t_never"
  set pre [string map [list @DIR@ $dir @DEFS@ [file join $::scratch library.defs]] {
set d {@DIR@}
set no_recent_files 1 ; set ::autosave_backup 1 ; set ::tabbed_interface 1
set ::XSCHEM_LIBRARY_DEFS {@DEFS@} ; set ::library_registry_defs_only 1 ; set ::XSCHEM_LIBRARY_PATH {}
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
proc idx {nm} { set n [xschem get instances] ; for {set i 0} {$i < $n} {incr i} { if {![catch {xschem getprop instance $i name} g] && $g eq $nm} { return $i } } ; return -1 }
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
# every box `.dialog` that comes up within 30 s is written down and answered with <button>
proc poll {button t0} {
  if {[llength [info commands winfo]] && [winfo exists .dialog] && [winfo ismapped .dialog]} {
    if {![info exists ::sight]} { set ::sight 1 ; after 150 [list poll $button $t0] ; return }
    unset ::sight
    rep "box [wm title .dialog]"
    catch {.dialog.f1.$button invoke}
  }
  if {[clock milliseconds] - $t0 < 30000} { after 80 [list poll $button $t0] }
}
xschem load [file join $d tb.sch]
}]
  wfile [file join $dir child.tcl] "$pre\n$body"
  set cmd [list exec timeout 60 [info nameofexecutable]]
  if {[lsearch $opts gui] < 0} { lappend cmd --nogui }
  lappend cmd --pipe
  if {[lsearch $opts noq] < 0} { lappend cmd -q }
  # <opts> `log` (the join with issue 2171): the child writes a session log of its own
  if {[lsearch $opts log] >= 0} { file mkdir [file join $dir logdir] ; lappend cmd --logdir [file join $dir logdir] } else { lappend cmd --nolog }
  lappend cmd --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null
  set st 0 ; set t0 [clock milliseconds]
  if {[catch {uplevel #0 $cmd}]} { set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}] }
  set ms [expr {[clock milliseconds] - $t0}]
  set rep {} ; catch {set rep [split [string trim [rbin [file join $dir report.txt]]] \n]}
  set term 0 ; catch {set term [regexp {winfo|# replay} [rbin [file join $dir out.txt]]]}
  set files {} ; foreach f [lsort [glob -nocomplain -directory $dir -tails *.sch]] { lappend files $f }
  return [list $st $rep $files $term $ms]
}
# what a child's saved bench holds (R2 is the device the edit deletes)
proc child_saved {tag} { return [saved_has [file join $::scratch $tag tb.sch] R2] }

group N {
  set door {set r [replay_action_log_run [file join $d quit.log]] ; rep "after the door: $r"}
  set r [child n1 {noq} "del R2\n$door"]
  check "N1 THE REAL END, no display, started WITHOUT -q, an unsaved edit, the script ends after the door: xschem ENDS AT THE QUIT LINE with status 0 (nothing after that line runs, no run stands), the saved file is as it was, the autosave file of the edit is left beside it as the forced end always left it, the terminal holds no `winfo` and no sentence of the door" \
    [list [lindex $r 0] [lindex $r 1] [lindex $r 2] [lindex $r 3] [child_saved n1] [expr {[lindex $r 4] < 30000}]] \
    [list 0 {} {other.sch tb.sch tb~.sch} 0 1 1]
  set r [child n2 {} "del R2\n$door"]
  check "N2 the same started WITH -q: the same end" \
    [list [lindex $r 0] [lindex $r 1] [lindex $r 2] [lindex $r 3] [child_saved n2]] [list 0 {} {other.sch tb.sch tb~.sch} 0 1]
  set r [child n3 {noq} $door]
  check "N3 without -q, nothing unsaved: xschem ends at the quit line, status 0" \
    [list [lindex $r 0] [lindex $r 1] [lindex $r 2] [lindex $r 3]] [list 0 {} {other.sch tb.sch} 0]
  set r [child n4 {} $door]
  check "N4 with -q, nothing unsaved: the same" \
    [list [lindex $r 0] [lindex $r 1] [lindex $r 2]] [list 0 {} {other.sch tb.sch}]
  set r [child n5 {noq} "del R2\nset r \[replay_action_log_run \[file join \$d typed_exit.log\]\] ; rep \"after the door: \$r\""]
  check "N5 a log that ends with a typed `exit`, without -q, an unsaved edit: xschem ends at that line, status 0" \
    [list [lindex $r 0] [lindex $r 1] [lindex $r 3]] [list 0 {} 0]
  # AN EDIT IN ANOTHER TAB: the line as written closes the tab in front by force and the
  # other one, with its edit, is what stands: the script goes on (and ends itself here)
  set r [child n6 {noq} "xschem new_schematic create {} \[file join \$d other.sch\]\ndel R7\nxschem new_schematic switch .drw\n$door\nrep \"windows \[llength \[xschem windows\]\] sheet \[file tail \[xschem get schname\]\] modified \[xschem get modified\] R7 \[idx R7\]\"\nexit 5"]
  check "N6 without -q, the edit in ANOTHER tab: the line runs as written, as it did before this issue (the report's lines; the status is the script's own `exit 5`; no `winfo`, no sentence)" \
    [list [lindex $r 0] [lindex $r 1] [lindex $r 3]] \
    [list 5 {{the line after the quit line} {after the door: 1} {windows 1 sheet other.sch modified 1 R7 -1}} 0]
}

if {!$GUI} {
  puts "skip: X1 X2 X3 X4 X5 X6 a second xschem on the display: a timer's `exit` while the door runs a file, the real box at the real end (no display)"
} else {
group X {
  set wd {after 400 {rep {the timer fires} ; exit 124}
set r [replay_action_log_run [file join $d waits.log]] ; rep "after the door: $r"
exit 9}
  set r [child x1 {gui} "after 100 \[list poll b2 \[clock milliseconds\]\]\n$wd"]
  check "X1 a timer's `exit 124` while a line of the door's file waits (a suite's watchdog), nothing unsaved: xschem ends with status 124, no box comes up, well inside the bound" \
    [list [lindex $r 0] [lindex $r 1] [expr {[lindex $r 4] < 30000}]] [list 124 {{the timer fires}} 1]
  set r [child x2 {gui} "del R2\nafter 100 \[list poll b2 \[clock milliseconds\]\]\n$wd"]
  check "X2 the same with an UNSAVED EDIT: status 124, no box (a timer's `exit` is nobody's quit line), the saved file as it was" \
    [list [lindex $r 0] [lindex $r 1] [expr {[lindex $r 4] < 30000}] [child_saved x2]] [list 124 {{the timer fires}} 1 1]
  set r [child x5 {gui} "del R2\nafter 100 \[list poll b2 \[clock milliseconds\]\]\nafter 400 {rep {the timer fires} ; xschem exit closewindow force}\nset r \[replay_action_log_run \[file join \$d waits.log\]\] ; rep \"after the door: \$r\"\nexit 9"]
  check "X5 a timer's `xschem exit closewindow force` while a line of the door's file waits, an unsaved edit: it is nobody's quit line either: no box, xschem ends as that line always ended it (status 0, the autosave file left)" \
    [list [lindex $r 0] [lindex $r 1] [lindex $r 2] [expr {[lindex $r 4] < 30000}]] [list 0 {{the timer fires}} {other.sch tb.sch tb~.sch} 1]
  set door {set r [replay_action_log_run [file join $d quit.log]] ; rep "after the door: $r"}
  set r [child x3 {gui} "del R2\nafter 100 \[list poll b3 \[clock milliseconds\]\]\n$door\nexit 9"]
  check "X3 THE REAL END on a display, an unsaved edit, the real box answered No: one box `Ask Save`, then the process ENDS at the quit line with status 0 (nothing after it runs); the saved file keeps the device, no autosave file is left" \
    [list [lindex $r 0] [lindex $r 1] [lindex $r 2] [child_saved x3]] [list 0 {{box Ask Save}} {other.sch tb.sch} 1]
  set r [child x4 {gui} "del R2\nafter 100 \[list poll b2 \[clock milliseconds\]\]\n$door\nrep \"exit is the real command: \[expr {!\[llength \[info procs ::exit\]\] && !\[llength \[info commands ::replay_quit_exit\]\]}\] modified \[xschem get modified\]\"\nexit 7"]
  check "X4 ...answered Cancel: one box, the door answers 0, the process goes on with its edit and the autosave file, `exit` is the real command again and the script's own `exit 7` ends it with 7" \
    [list [lindex $r 0] [lindex $r 1] [lindex $r 2]] \
    [list 7 {{box Ask Save} {after the door: 0} {exit is the real command: 1 modified 1}} {other.sch tb.sch tb~.sch}]

  # THE JOIN WITH ISSUE 2171 (the doors write their lines; a typed line is a comment only where
  # the door is its one command). A file whose lines draw a wire and then meet the quit line,
  # given by the two real roads, each in a second xschem that writes a session log of its own
  # (the typed `replay_action_log_run <file>`; Tools > `Replay action log...`, the chooser
  # answered with the file). What that NEW session's log holds when it has ended:
  #   Cancel at the Quit's question: the door says its sentence and answers 0, it does not
  #     raise to the wrapper, so the line that did the work stays LIVE (the typed line with its
  #     answer `#= 0`; the menu's `replay_action_log_dialog`). It is not `# failed:`, the
  #     comment the Command window has always written for a typed line that raises (issue 0129:
  #     a typed `source <file>` with an error at its end, the same before the round), and not
  #     `# declined:`, which is for a door that is the line's one command.
  #   the Quit goes through: the process ends inside that line, before its wrapper writes it,
  #     and the Quit's own line is not written from inside a replay. Since issue 2233 the line
  #     under way is written FIRST, where the Quit is about to end xschem: the log holds the
  #     line that did the work (the typed line; the menu entry's command), not the Quit's own
  #     (until then it held neither; the suite of issue 2233 replays such a log).
  proc joinlog {tag} {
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
  set typer {
proc ciw_type {cmd} {
  if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
  set e .ciw.c.e ; set ::cli_opt_pipe 0
  catch {raise .ciw} ; focus -force $e ; update
  $e delete 1.0 end ; $e insert end $cmd
  set n [llength $::ciw_history]
  event generate $e <KeyPress> -keysym Return ; event generate $e <KeyRelease> -keysym Return ; update
  if {[llength $::ciw_history] == $n} { ciw_exec }
}
proc ::tk_getOpenFile {args} { return [file join $::d wire.log] }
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
set f [open [file join $d wire.log] w] ; puts $f "# xschem action log\nxschem wire 100 100 200 100\nxschem exit closewindow force" ; close $f
set w0 [xschem get wires]
}
  set got {}
  foreach {tag button road} {
    j_cancel_typed b2 {ciw_type "replay_action_log_run [file join $d wire.log]"}
    j_cancel_menu  b2 {menu_pick Tools {Replay action log...}}
    j_quit_typed   b3 {ciw_type "replay_action_log_run [file join $d wire.log]"}
    j_quit_menu    b3 {menu_pick Tools {Replay action log...}}
  } {
    set r [child $tag {gui log} "$typer\nafter 100 \[list poll $button \[clock milliseconds\]\]\n$road\nupdate\nrep \"after the door: wires \[expr {\[xschem get wires\] - \$w0}\] modified \[xschem get modified\]\"\nxschem set_modify 0\nexit 7"]
    lappend got [list [lindex $r 0] [lindex $r 1] [joinlog $tag]]
  }
  # (issue 2294: the door's line carries the record of the log it read)
  set t_w "# xschem action log\nxschem wire 100 100 200 100\nxschem exit closewindow force\n"
  set RW [list [string length $t_w] [replay_log_sum $t_w]]
  check "X6 (the join with issue 2171) A FILE WHOSE LINES DRAW A WIRE AND THEN MEET THE QUIT LINE, by the two real roads, each in a second xschem that writes its own session log. CANCEL at `Ask Save`: xschem stays with the wire, and the line that did the work is LIVE in the new log (typed: the line and its answer `#= 0`; the menu: the door's command with the file the chooser gave, issue 2294), not a `# failed:` or `# declined:` comment. THE QUIT GOES THROUGH (No): the process ends inside that line with status 0, and the new log holds that line, written first (issue 2233), and not the Quit's own (for each of Cancel typed, Cancel by the menu, No typed, No by the menu: the status; the report's lines; the new log's live lines, answers and comments of a line that did not run)" \
    $got \
    [list [list 7 {{box Ask Save} {after the door: wires 1 modified 1}} [list [concat {replay_action_log_run wire.log} $RW] {#= 0}]] \
          [list 7 {{box Ask Save} {after the door: wires 1 modified 1}} [list [concat {replay_action_log_run wire.log} $RW]]] \
          [list 0 {{box Ask Save}} [list [concat {replay_action_log_run wire.log} $RW]]] \
          [list 0 {{box Ask Save}} [list [concat {replay_action_log_run wire.log} $RW]]]]
}
}

# ── T: TABS, on a display ───────────────────────────────────────────────────────
if {!$GUI} {
  puts "skip: T1 T2 T3 T4 T5 the edit in a tab that is not in front, the real box, a typed line without `force` (no display)"
} else {
group T {
  proc tabs {} { set o {} ; foreach w [xschem windows] { lappend o [file tail [lindex $w 4]] } ; return [lsort $o] }
  set tab0 $::tabbed_interface
  if {!$tab0} { set ::tabbed_interface 1 ; setup_tabbed_interface ; update }
  # the bench in the first tab, clean and in front; `other` edited in a second tab
  fresh
  xschem new_schematic create {} $::OTHER ; update
  del R7 ; update
  xschem new_schematic switch .drw ; update
  set b0 [baks]
  set r [press {cancel} [list replay_action_log_run $LOGQ]]
  check "T1 two tabs, the edit in the one that is not in front, Cancel: its sheet is asked about, both tabs stand, the edit and its autosave file as they were, xschem is not ended" \
    [list [lindex $r 0] [lindex [lindex [lindex $r 1] 0] 1] [llength [lindex $r 1]] [lindex $r 2] [tabs] [expr {[baks] eq $b0}] [llength $b0]] \
    [list 0 other.sch 1 0 {other.sch tb.sch} 1 2]
  # an edit in the tab in front as well: the line used to close that tab by force
  del R2 ; update
  set b0 [baks]
  set r [press {cancel} [list replay_action_log_run $LOGQ]]
  check "T2 both tabs edited, Cancel at the first question: one question, both tabs stand with their edits and autosave files" \
    [list [lindex $r 0] [llength [lindex $r 1]] [lindex $r 2] [tabs] [has R2] [xschem get modified] [expr {[baks] eq $b0}] [llength $b0]] \
    [list 0 1 0 {other.sch tb.sch} 0 1 1 4]

  # THE REAL BOX, answered Cancel by a poll
  rename ::ask_save ::t_stand_ask_save ; rename ::t_real_ask_save ::ask_save
  set ::t_box {}
  proc t_box_poll {t0} {
    if {[winfo exists .dialog] && [winfo ismapped .dialog]} {
      if {![info exists ::t_sight]} { set ::t_sight 1 ; after 150 [list t_box_poll $t0] ; return }
      unset ::t_sight
      set btns {} ; foreach b {b1 b2 b3} { catch {lappend btns [.dialog.f1.$b cget -text]} }
      lappend ::t_box [list [wm title .dialog] $btns]
      catch {.dialog.f1.b2 invoke}
      return
    }
    if {[clock milliseconds] - $t0 < 15000} { after 60 [list t_box_poll $t0] }
  }
  after 60 [list t_box_poll [clock milliseconds]]
  set r [press {} [list replay_action_log_run $LOGQ]]
  rename ::ask_save ::t_real_ask_save ; rename ::t_stand_ask_save ::ask_save
  check "T3 the real box at the quit line: `Ask Save` with Yes, Cancel, No, once; Cancel: the door answers 0, both tabs stand, xschem is not ended" \
    [list $::t_box [lindex $r 0] [lindex $r 2] [tabs]] \
    [list {{{Ask Save} {Yes Cancel No}}} 0 0 {other.sch tb.sch}]
  # THE COMMAND WINDOW CLOSED (it is withdrawn, its pane stays): the sentence is in the pane
  set ciw_up [expr {[winfo exists .ciw] && [wm state .ciw] ne {withdrawn}}]
  catch {wm withdraw .ciw} ; update
  set r [press {cancel} [list replay_action_log_run $LOGQ]]
  check "T5 with the Command window closed: Cancel leaves all as it was, and the sentence is in the window's pane for when it is raised" \
    [list [lindex $r 0] [lindex $r 2] [tabs] [said]] [list 0 0 {other.sch tb.sch} [list [format $SENT $LOGQ]]]
  if {$ciw_up} { catch {wm deiconify .ciw} ; update }
  # A LINE TYPED BY HAND WITHOUT `force` asks its own box, the older one, and no second question
  fresh ; del R2
  set LOGU [file join $scratch session_typed_unforced.log]
  wfile $LOGU "# xschem action log\nxschem exit closewindow"
  if {[llength [info commands ::tk_messageBox]]} { rename ::tk_messageBox ::t_real_box }
  proc ::tk_messageBox {args} { lappend ::ASKED [list box] ; return [expr {[t_next] eq {ok} ? {ok} : {cancel}}] }
  set r [press {ok} [list replay_action_log_run $LOGU]]
  set r2 [press {cancel} [list replay_action_log_run $LOGU]]
  rename ::tk_messageBox {} ; if {[llength [info commands ::t_real_box]]} { rename ::t_real_box ::tk_messageBox }
  check "T4 a typed `xschem exit closewindow` (no `force`) in the file, an unsaved edit: its own box is asked and nothing else; OK ends xschem once, Cancel does not" \
    [list [lindex $r 1] [lindex $r 2] [lindex $r2 1] [lindex $r2 2]] [list {box} 1 {box} 0]
  fresh
  if {!$tab0} { set ::tabbed_interface 0 ; setup_tabbed_interface ; update }
}
}

} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }
catch { fresh }
catch { xschem set_modify 0 }
t_finish
