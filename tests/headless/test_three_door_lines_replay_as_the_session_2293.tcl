# test_three_door_lines_replay_as_the_session_2293.tcl -- issue 2293: three door lines of the
# session log that did not replay as the session went.
#
# (a) `xschem load -inplace {<file>}` typed alone one level down in a block, the bench above
#     edited, answered at the question about the bench: the log held the walk's lines (the
#     way up, the save) and NOT the load, so the log given again ended on the bench. The
#     walk's lines are lines of the press; where the typed line is the load alone the record
#     is taken back and the Command window writes the load after them (the `load` branch of
#     the dispatcher, src/scheduler.c).
# (b) File > `Open in new window` left at the Load form wrote the live `xschem
#     load_new_window`, which opened the Load form and waited when the log was given again.
#     It now writes the comment of a door that was given up (the `load_new_window` branch).
# (c) a save answered `No` at `Save an empty sheet?` wrote the live `xschem save`; given
#     again, where nothing is asked, it wrote the empty sheet over the design. It now writes
#     the comment the save's other questions write (save_schematic(), src/save.c).
#
# Every row is a SECOND XSCHEM (a fresh one) with a session log of its own, on this suite's
# display; without a display the rows print a `skip:` line (the questions are the display's).
#   L1 L2  the typed load one level down, `Yes`: the log; given again on a fresh copy of the bench
#   L3 L4  the same answered `No`
#   N1 N2  File > `Open in new window`, the Load form left: the comment; given again no form waits
#   N3     a guard: the Load form answered with a file writes the live line with its file
#   S1 S2  a typed `xschem save` of an emptied sheet answered `No`: the comment; given again the
#          file on the disk still holds the design
#   S3 S4  the same by File > `Save`
#   S5     a guard: answered `Yes` the save is made and its line is live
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
set scratch [test_scratch three_door_lines_2293]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }

# THE FIXTURE: tb.sch (a resistor R1), t2.sch (R2), t3.sch (R3), a bench tbb.sch with a block
# x1 (cell blk) and a resistor xr. The scratch folder is new and empty at every run.
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $scratch fx] ; file mkdir $FX
wfile [file join $FX tb.sch] "$head\nC {devices/res} 200 0 0 0 {name=R1 value=1k}"
wfile [file join $FX t2.sch] "$head\nC {devices/res} 200 0 0 0 {name=R2 value=2k}"
wfile [file join $FX t3.sch] "$head\nC {devices/res} 200 0 0 0 {name=R3 value=3k}"
set SYM "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append SYM "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append SYM "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append SYM "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append SYM "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
wfile [file join $FX blk.sym] $SYM
wfile [file join $FX blk.sch] "$head\nC {devices/res} 100 0 0 0 {name=R1 value=1k}"
wfile [file join $FX tbb.sch] "$head\nC {devices/res} 200 0 0 0 {name=R1 value=1k}\nC {colib/blk.sym} 500 0 0 0 {name=x1}\nC {devices/res} 500 200 0 0 {name=xr value=1k}"
set f [open [file join $FX library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $FX"
close $f

# A SECOND XSCHEM on tb.sch (a fresh one), on this suite's display where there is one. <log>:
# 1 it writes a session log into <folder>/logdir. Its undo folders are made under its own
# folder. Returns {status, report lines}. Every second xschem runs under `timeout`.
set ::children {}
proc child {tag log body {from {}}} {
  set dir [file join $::scratch $tag]
  if {[file exists $dir]} { error "child: the folder of `$tag` is there already (a tag is used once in a run; nothing is deleted here)" }
  file mkdir $dir
  lappend ::children $tag
  set pre [string map [list @DIR@ $dir @FX@ $::FX @FROM@ $from] {
set d {@DIR@}
set fx {@FX@}
set from {@FROM@}
set tb [file join $fx tb.sch]
set t2 [file join $fx t2.sch]
set t3 [file join $fx t3.sch]
set tbb [file join $fx tbb.sch]
set no_recent_files 1 ; set ::autosave_backup 0 ; set ::tabbed_interface 1
file mkdir [file join $d tmp] ; set ::XSCHEM_TMP_DIR [file join $d tmp]
set ::XSCHEM_LIBRARY_DEFS [file join $fx library.defs] ; set ::library_registry_defs_only 1 ; set ::XSCHEM_LIBRARY_PATH {}
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
# the boxes, each counted and answered by a stand-in: `Already open` (::answer), every other
# message box (::manswer: the close's question), `save file?` (::sanswer: yes, no, {} for Cancel)
set ::boxes 0 ; set ::answer cancel
catch {rename ::already_open_question {}}
proc ::already_open_question {args} { incr ::boxes ; return $::answer }
set ::mboxes 0 ; set ::manswer ok
catch {rename ::tk_messageBox ::tk_messageBox_child}
proc ::tk_messageBox {args} { incr ::mboxes ; return $::manswer }
set ::sboxes 0 ; set ::sanswer yes
catch {rename ::ask_save ::ask_save_child}
proc ::ask_save {args} { incr ::sboxes ; return $::sanswer }
# the Load form: counted, answered with ::formfile ({}: the form is left)
set ::forms 0 ; set ::formfile {}
catch {rename ::load_file_dialog ::load_file_dialog_child}
proc ::load_file_dialog {args} { incr ::forms ; return $::formfile }
# a pick in a menu of the menu bar, by the entry's label: 1 where the entry was found
proc menu_pick {menu label} {
  set last [$menu index end]
  for {set k 0} {$k <= $last} {incr k} {
    if {![catch {$menu entrycget $k -label} l] && $l eq $label} { $menu invoke $k ; update ; return 1 }
  }
  return 0
}
# a step of this file is script text, which the questions asked of a hand alone do not ask: a
# pick is marked as a hand's with the mark the Command window sets for a typed line
proc as_hand {script} { set was [typed_mark_on] ; set c [catch {uplevel #0 $script} r] ; typed_mark_off $was ; return $r }
proc ciw_type {cmd} {
  if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
  set e .ciw.c.e ; set ::cli_opt_pipe 0
  catch {raise .ciw} ; focus -force $e ; update
  $e delete 1.0 end ; $e insert end $cmd
  set n [llength $::ciw_history]
  event generate $e <KeyPress> -keysym Return ; event generate $e <KeyRelease> -keysym Return ; update
  if {[llength $::ciw_history] == $n} { ciw_exec }
}
# where the session stands: the count of windows and tabs, the level, the tab in front with its
# sheet, every tab's sheet with its wires and its unsaved mark, the boxes asked (`Already
# open` / other message boxes / `save file?`)
proc ends {} {
  set front [xschem get current_win_path] ; set o {}
  foreach {w n} [xschem tab_list] { xschem new_schematic switch $w ; lappend o "[file tail $n]:[xschem get wires]:[xschem get modified]" }
  xschem new_schematic switch $front
  return "places [llength [xschem windows]] level [xschem get currsch] front $front [file tail [xschem get schname]] sheets {$o} boxes $::boxes/$::mboxes/$::sboxes"
}
# every tab but the first is let go without a question at the end; where there is no display
# every tab but the first is closed, and on every arm the first is in front at the end, so
# that this xschem takes every undo folder it made with it
proc leave {} {
  foreach {w n} [xschem tab_list] { catch { xschem new_schematic switch $w ; xschem set_modify 0 } }
  if {![info exists ::has_x] || !$::has_x} {
    foreach {w n} [xschem tab_list] { if {$w ne {.drw}} { catch { xschem new_schematic switch $w ; xschem new_schematic destroy $w } } }
  }
  catch { xschem new_schematic switch .drw }
  exit 0
}
xschem load [file join $fx tb.sch]
}]
  wfile [file join $dir child.tcl] "$pre\n$body"
  set cmd [list exec timeout 60 [info nameofexecutable]]
  if {!$::GUI} { lappend cmd --nogui }
  lappend cmd --pipe -q
  if {$log} { file mkdir [file join $dir logdir] ; lappend cmd --logdir [file join $dir logdir] } else { lappend cmd --nolog }
  lappend cmd --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null
  set st 0
  if {[catch {uplevel #0 $cmd}]} { set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}] }
  set rep {} ; catch {set rep [split [string trim [rbin [file join $dir report.txt]]] \n]}
  return [list $st $rep]
}
proc logfile {tag} { return [lindex [glob -nocomplain -directory [file join $::scratch $tag logdir] *] 0] }
# a child's log: its live lines, and the comments of a line that did not run (the fixture's
# folder cut from them); the answers' comments are left out
proc loglines {tag} {
  set o {}
  set lf [logfile $tag]
  if {$lf eq {}} { return {no log} }
  foreach l [split [rbin $lf] \n] {
    set l [string map [list $::FX/ {} [file join $::scratch $tag]/ {}] $l]
    if {$l eq {} || [regexp {^# (xschem action log|launch:|cwd:)} $l]} continue
    if {[string index $l 0] ne {#} || [regexp {^(# failed:|# declined:|# not saved)} $l]} { lappend o $l }
  }
  return $o
}
# the session's lines typed last: a wire where the session stands, its report, its end
set SESS "ciw_type {xschem wire 100 100 200 100}\nupdate\nrep \"session \[ends\]\"\nleave"
# a log given again through the door in a fresh xschem: the door's answer, where it stands
set AGAIN "set r \[replay_action_log_run \$from\]\nrep \"door \$r \[ends\]\"\nleave"
# what a child's Command window is told of a replay, kept in ::said (the folders cut from it)
set SAIDPRE "set ::said {}\ncatch {rename ::ciw_echo ::ciw_echo_child}\nproc ::ciw_echo {args} { if {\[string match {# replay*} \[lindex \$args 0\]\]} { lappend ::said \[string map \[list \$::fx/ {} \$::d/ {} \[file dirname \$::d\]/ {}\] \[lindex \$args 0\]\] } ; catch {::ciw_echo_child {*}\$args} }\n"
proc session_end {r} { return [string map {{session } {}} [lindex [lindex $r 1] end]] }
proc replay_end {r} { return [string map {{door 1 } {}} [lindex [lindex $r 1] end]] }

if {[catch {
if {!$GUI} {
  puts "skip: R2293-L1 to R2293-S5 the doors' questions in a second xschem on the display (no display)"
} else {
  # ── (a) a typed `xschem load -inplace` one level down, the bench above edited ──
  # the child's own copy of the bench with the block x1: the save of a `Yes` writes it
  set OWNB "file copy \$tbb \[file join \$d bench.sch\]\nxschem load \[file join \$d bench.sch\]\n"
  proc wires_in {p} { return [regexp -all -line {^N } [rbin $p]] }
  foreach {n ans tail lines disk} [list \
      L1 yes {yes}  [list {xschem wire 0 0 50 0} {xschem descend -inst x1} {xschem go_back 0} {xschem save} "xschem load -inplace {t2.sch}"] 1 \
      L3 no  {no}   [list {xschem wire 0 0 50 0} {xschem descend -inst x1} {xschem go_back 0} "xschem load -inplace {t2.sch}"] 0] {
    set tag [string tolower $n]
    set r [child $tag 1 "${OWNB}set ::autosave_backup 1\nciw_type {xschem wire 0 0 50 0}\nciw_type {xschem descend -inst x1}\nrep \"down: level \[xschem get currsch\] \[file tail \[xschem get schname\]\]\"\nset ::sanswer $ans\nciw_type \"xschem load -inplace {\$t2}\"\nupdate\nrep \"session \[ends\]\"\nleave"]
    check "R2293-$n THE SESSION: one level down in the block x1, the bench above edited, `xschem load -inplace {<file>}` typed alone and the question about the bench answered `$tail`: the window shows the file at the top level, and the log holds the walk's lines AND THEN THE LOAD (it held the walk alone, and the log given again ended on the bench) (status; the report; the log's lines; the wires in the bench's file on the disk)" \
      [list [lindex $r 0] [lindex $r 1] [loglines $tag] [wires_in [file join $scratch $tag bench.sch]]] \
      [list 0 [list {down: level 1 blk.sch} "session places 1 level 0 front .drw t2.sch sheets {t2.sch:0:0} boxes 0/0/1"] $lines $disk]
    set n2 [string map {L1 L2 L3 L4} $n] ; set tag2 [string tolower $n2]
    set r2 [child $tag2 0 "${OWNB}set ::autosave_backup 1\nset r \[replay_action_log_run \$from\]\nrep \"door \$r \[ends\]\"\nleave" [logfile $tag]]
    check "R2293-$n2 THAT LOG GIVEN AGAIN in a fresh xschem on a fresh copy of the bench is not stopped, asks nothing and ends as the session ended: the file in the window at the top level, the bench's file on the disk as the session left its own (status; the report; the wires in this copy of the bench's file)" \
      [list [lindex $r2 0] [lindex $r2 1] [wires_in [file join $scratch $tag2 bench.sch]]] \
      [list 0 [list "door 1 places 1 level 0 front .drw t2.sch sheets {t2.sch:0:0} boxes 0/0/0"] $disk]
  }

  # ── (b) File > `Open in new window` left at the Load form ──
  set r [child n1 1 "rep \"pick \[menu_pick .menubar.file {Open in new window}\] forms \$::forms\"\n$SESS"]
  check "R2293-N1 THE SESSION: File > `Open in new window`, the Load form LEFT, then a wire: no tab is made, and the log holds the COMMENT of the door (it held the live `xschem load_new_window`, which opened the Load form and waited when the log was given again) (status; the report; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [loglines n1]] \
    [list 0 [list {pick 1 forms 1} "session places 1 level 0 front .drw tb.sch sheets {tb.sch:1:1} boxes 0/0/0"] [list {# declined: xschem load_new_window} {xschem wire 100 100 200 100}]]
  set r2 [child n2 0 "set r \[replay_action_log_run \$from\]\nrep \"door \$r forms \$::forms \[ends\]\"\nleave" [logfile n1]]
  check "R2293-N2 THAT LOG GIVEN AGAIN in a fresh xschem opens NO Load form and ends as the session ended (status; the report)" \
    $r2 [list 0 [list "door 1 forms 0 places 1 level 0 front .drw tb.sch sheets {tb.sch:1:1} boxes 0/0/0"]]
  set r [child n3 1 "set ::formfile \$t2\nrep \"pick \[menu_pick .menubar.file {Open in new window}\] forms \$::forms\"\n$SESS"]
  check "R2293-N3 a guard: the Load form answered with a file makes the tab and writes the live line with its file, as before (status; the report; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [loglines n3]] \
    [list 0 [list {pick 1 forms 1} "session places 2 level 0 front .x1.drw t2.sch sheets {tb.sch:0:0 t2.sch:1:1} boxes 0/0/0"] [list "xschem load_new_window {t2.sch}" {xschem wire 100 100 200 100}]]

  # ── (c) a save answered `No` before an empty sheet goes over a design ──
  set OWN "file copy \$tb \[file join \$d own.sch\]\nxschem load \[file join \$d own.sch\]\n"
  proc holds_design {p} { return [regexp {name=R1} [rbin $p]] }
  foreach {n save what} [list \
      S1 "ciw_type {xschem save}" {a typed `xschem save`} \
      S3 "rep \"pick \[as_hand {menu_pick .menubar.file {Save}}\]\"" {File > `Save` (the pick marked as a hand's)}] {
    set tag [string tolower $n]
    set r [child $tag 1 "${OWN}ciw_type {xschem select_all}\nciw_type {xschem delete}\nset ::manswer no\n$save\nupdate\nrep \"session instances \[xschem get instances\] modified \[xschem get modified\] boxes \$::mboxes\"\nleave"]
    check "R2293-$n THE SESSION: the sheet emptied (select all, delete), $what, `Save an empty sheet?` answered `No`: nothing is written, and the log holds the save as the COMMENT of a save that was answered No (it held the live `xschem save`, which wrote the empty sheet over the design when the log was given again) (status; the report's last line; the log's last line; the file on the disk holds the design)" \
      [list [lindex $r 0] [lindex [lindex $r 1] end] [lindex [loglines $tag] end] [holds_design [file join $scratch $tag own.sch]]] \
      [list 0 {session instances 0 modified 1 boxes 1} {# not saved, answered No: xschem save} 1]
    set n2 [string map {S1 S2 S3 S4} $n] ; set tag2 [string tolower $n2]
    set r2 [child $tag2 0 "xschem load \[file join \[file dirname \[file dirname \$from\]\] own.sch\]\nset r \[replay_action_log_run \$from\]\nrep \"door \$r instances \[xschem get instances\] modified \[xschem get modified\] boxes \$::mboxes\"\nleave" [logfile $tag]]
    check "R2293-$n2 THAT LOG GIVEN AGAIN in a fresh xschem on the same file: the sheet is emptied as in the session and NOTHING IS WRITTEN: the file on the disk still holds the design (status; the report; the file holds the design)" \
      [list [lindex $r2 0] [lindex $r2 1] [holds_design [file join $scratch $tag own.sch]]] \
      [list 0 [list {door 1 instances 0 modified 1 boxes 0}] 1]
  }
  set r [child s5 1 "${OWN}ciw_type {xschem select_all}\nciw_type {xschem delete}\nset ::manswer yes\nciw_type {xschem save}\nupdate\nrep \"session instances \[xschem get instances\] modified \[xschem get modified\] boxes \$::mboxes\"\nleave"]
  check "R2293-S5 a guard: answered `Yes` the empty sheet is written and the save's line is live, as before (status; the report's last line; the log's last line; the file on the disk holds the design)" \
    [list [lindex $r 0] [lindex [lindex $r 1] end] [lindex [loglines s5] end] [holds_design [file join $scratch s5 own.sch]]] \
    [list 0 {session instances 0 modified 0 boxes 1} {xschem save} 0]
}
} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }

# nothing of this suite's second xschems is left: every undo folder they made was under their
# own folder, named here by child
set left {}
foreach tag $::children { foreach p [glob -nocomplain -directory [file join $::scratch $tag tmp] *] { lappend left $tag/[file tail $p] } }
if {!$GUI && ![llength $::children]} {
  puts "skip: R2293-Z no second xschem was started (no display)"
} else {
  check "R2293-Z nothing of this suite's second xschems is left under their own folders (the folders left, by child; the count of children is not 0)" \
    [list $left [expr {[llength $::children] > 0}]] [list {} 1]
}

catch { xschem set_modify 0 }
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
