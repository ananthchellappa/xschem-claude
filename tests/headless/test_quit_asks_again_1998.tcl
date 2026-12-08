# test_quit_asks_again_1998.tcl -- issue 1998: File > Quit Xschem asks a second time about a
# sheet that changed after its `No`, and asks about a run started with the editor's own
# Simulate button with the box `A simulation is running`.
#
# The user's answers of 8 December 2026: "Ask again about a sheet that changed after its
# `No`: each window's own count of its edits is noted beside each `No`, and a sheet that
# changed since is asked about a second time; `Cancel` there keeps all" and, for a run of the
# Simulate button, "Ask about it too, with the same box".
#
#   M   both arms: THE MARK AND THE SECOND QUESTION, ONE WINDOW. `Ask Save` is a stand-in that
#       records its words, can make an edit while it is up (what a user does under a form that
#       leaves the editor free) and gives the next answer. `xschem get edit_marks` changes with
#       an edit and with an undo and with nothing else. Quit from inside a block with the
#       bench edited above, No for both, the block edited again while the second question is
#       up: the block, and only the block, is asked about a second time, and the box says why;
#       Cancel there keeps all, No drops, Yes saves. With no edit in between nothing is asked
#       twice.
#   N   on a display: THE SAME UNDER THE REAL FORM `Save State` of Quit's own `Save State?`
#       (it holds no grab): the bench answered No is edited again under the form and asked
#       about a second time; also with the autosave off, for a tab that is not in front, and
#       at the close button of the last window. A look into a block and back with nothing
#       edited: asked again with the plain sentence (M9 holds it on both arms); up, an edit,
#       down again: the box says the sheet changed. A tab closed by its own close (the real
#       box) and the same file opened again in a new tab: the new tab's edit is asked about.
#   R   on a display: A RUN OF THE EDITOR'S OWN Simulate BUTTON, a stand-in simulator that
#       prints a line five times a second. Quit and the close button put up the box `A
#       simulation is running`, which names the sheet and the button; `Let it finish` leaves
#       the run and xschem; `Stop it and close` ends the simulator and goes on with the
#       questions. A run in a terminal window (a stand-in terminal) is not asked about and
#       goes on. A run started while a question of Quit is up (under the form `Save State`)
#       is asked about before anything is closed, also when that Quit came through `Stop it
#       and close` of an earlier run.
#   K   on a display: the agreement of the campaign box's `Stop it and close` answers for the
#       campaign it stopped, not for one under way that was started since.
#
# `exit` is a stand-in that counts, so an end of xschem can be read. Every wait is a poll with
# a bound. Rows read the sheet, the level and the FILES beside the cells from disk.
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
    exit 0
  }
  puts "RESULT: $fail FAILED ($npass passed)"
  exit 1
}

set ::autosave_backup 1
set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch quit_asks_again_1998]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
proc wbin {p t} { set f [open $p w]; fconfigure $f -translation binary; puts -nonewline $f $t; close $f }

# THE FIXTURE, in the scratch folder: tb (V1, R1, x1 of blk), blk (R1), other (R7), third (R8).
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append t "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append t "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append t "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append t "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
wfile [file join $scratch blk.sym] $t
set BLKTEXT "$head
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}"
set OTHERTEXT "$head
C {devices/res} 100 0 0 0 {name=R7 value=7k}"
set THIRDTEXT "$head
C {devices/res} 100 0 0 0 {name=R8 value=8k}"
set TBTEXT "$head
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -30 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}
C {devices/res} 200 0 0 0 {name=R1 value=1k}
C {devices/lab_pin} 200 -30 0 0 {name=l3 lab=IN}
C {devices/lab_pin} 200 30 0 0 {name=l4 lab=0}
C {colib/blk.sym} 500 0 0 0 {name=x1}
C {devices/lab_pin} 460 0 0 0 {name=la1 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=lb1 lab=0}"
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $scratch"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir
set ::descend_readonly 0
set TB    [file join $scratch tb.sch]
set BLK   [file join $scratch blk.sch]
set OTHER [file join $scratch other.sch]
set THIRD [file join $scratch third.sch]

proc at {} { list [xschem get currsch] [file tail [xschem get schname]] }
proc idx {nm} {
  set n [xschem get instances]
  for {set i 0} {$i < $n} {incr i} {
    if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
  }
  return -1
}
proc has {nm} { expr {[idx $nm] >= 0} }
# the autosave files beside the cells, each with its size: what a Cancel must leave
proc baks {} {
  set out {}
  foreach f [lsort [glob -nocomplain -directory $::scratch -tails *~*]] {
    lappend out $f [file size [file join $::scratch $f]]
  }
  return $out
}
proc saved_has {file nm} { return [regexp "name=$nm\\M" [rbin $file]] }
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
  set guard 0
  while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back 0 }
  xschem set_modify 0
  xschem clear force
  foreach f [glob -nocomplain -directory $::scratch *~*] { file delete -force $f }
  wfile $::TB $::TBTEXT ; wfile $::BLK $::BLKTEXT ; wfile $::OTHER $::OTHERTEXT ; wfile $::THIRD $::THIRDTEXT
  foreach f [list $::TB $::BLK $::OTHER $::THIRD] { file mtime $f [expr {[clock seconds] - 100}] }
  set ::autosave_backup 1
  set ::descend_readonly 0
  xschem load $::TB
  xschem unselect_all
  return [at]
}
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc down {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem descend ; xschem unselect_all ; return [at] }

# THE STAND-INS that record: `Ask Save` (ask_save), the editor's older box (tk_messageBox) and
# the end of xschem (exit). Each question takes the next of ::ANSWERS; with none left: Cancel.
set ::ASKED {} ; set ::ANSWERS {} ; set ::EXITS 0
proc t_next {} {
  if {![llength $::ANSWERS]} { return {} }
  set a [lindex $::ANSWERS 0] ; set ::ANSWERS [lrange $::ANSWERS 1 end]
  return $a
}
rename ::ask_save ::t_real_ask_save
proc ::ask_save {{ask {save file?}} {cancel 1}} {
  set cell {} ; regexp {"([^"]*)"} $ask -> cell
  lappend ::ASKED [list save $cell [lindex [at] 0] [file tail [xschem get schname]]]
  set a [t_next]
  return [expr {$a eq {cancel} ? {} : $a}]
}
if {[llength [info commands ::tk_messageBox]]} { rename ::tk_messageBox ::t_real_box }
proc ::tk_messageBox {args} {
  set m {} ; catch { set m [dict get $args -message] }
  lappend ::ASKED [list box [lindex [split $m :] 0]]
  set a [t_next]
  # the older box has OK and Cancel only: a No stands for its OK
  return [expr {$a eq {no} || $a eq {yes} || $a eq {ok} ? {ok} : {cancel}}]
}
rename ::exit ::t_real_exit
proc ::exit {args} { incr ::EXITS ; return }
# the save's own sentence is an alert: recorded, never put on screen
set ::ALERTS {}
if {[llength [info commands ::alert_]]} { rename ::alert_ ::t_real_alert }
proc ::alert_ {args} { lappend ::ALERTS [string map [list \n { }] [lindex $args 0]] ; return }
# a door pressed with the answers its questions get: {what was asked, how often xschem ended}
proc press {answers script} {
  set ::ASKED {} ; set ::ANSWERS $answers ; set ::EXITS 0
  if {[catch {uplevel #0 $script} r]} { return "RAISED:$r" }
  catch {update}
  set ::ANSWERS {}
  return [list $::ASKED $::EXITS]
}
# how often xschem ended. Without a display quit_xschem never gets that far: its teardown asks
# Tk for a window (`winfo`) and raises, as it did before this issue; the rows then read what
# the answers did to the sheets and files, and the end of xschem is read on a display.
proc ended {r} {
  if {!$::GUI} { return no-display }
  return [lindex $r 1]
}
set END1 [expr {$GUI ? 1 : {no-display}}]
set END0 [expr {$GUI ? 0 : {no-display}}]
proc kinds {} { set o {} ; foreach a $::ASKED { lappend o [lindex $a 0]:[lindex $a 1] } ; return $o }

# `Ask Save` again, as the fixture's, with the first sentence of the box recorded and an edit
# that can be made WHILE question number n is up (::DURING(n), a script)
proc ::ask_save {{ask {save file?}} {cancel 1}} {
  set cell {} ; regexp {"([^"]*)"} $ask -> cell
  lappend ::ASKED [list save $cell [lindex [at] 0] [file tail [xschem get schname]] [lindex [split $ask \n] 0]]
  set n [llength $::ASKED]
  if {[info exists ::DURING($n)]} { set s $::DURING($n) ; unset ::DURING($n) ; uplevel #0 $s }
  set a [t_next]
  return [expr {$a eq {cancel} ? {} : $a}]
}
proc firsts {} { set o {} ; foreach a $::ASKED { lappend o [lindex $a 4] } ; return $o }
proc mark_of {win level} {
  foreach e [xschem get edit_marks] { if {[lindex $e 0] eq $win && [lindex $e 1] == $level} { return [lindex $e 2] } }
  return NONE
}
proc hierarchy_ask_t {answers {old {}}} { set ::ASKED {} ; set ::ANSWERS $answers ; set a [hierarchy_ask quit $old] ; set ::ANSWERS {} ; return $a }
set CHANGED {Schematic "blk.sch" has changed since you answered No for it.}
set UNSAVED {Schematic "blk.sch" has unsaved changes.}

if {[catch {

# ── M: THE MARK AND THE SECOND QUESTION, both arms ──────────────────────────────
group M {
  fresh ; del V1
  set m0 [mark_of .drw 0]
  xschem select instance [idx R1] ; xschem unselect_all ; xschem zoom_full
  set m1 [mark_of .drw 0]
  del R1 ; set m2 [mark_of .drw 0]
  xschem undo ; set m3 [mark_of .drw 0]
  check "M1 the mark of the sheet a window shows (`xschem get edit_marks`): a selection and a zoom leave it, an edit changes it, an undo changes it again" \
    [list [lindex $m0 0] [expr {$m0 eq $m1}] [expr {$m1 eq $m2}] [expr {$m2 eq $m3}] [expr {$m3 eq $m1}]] {edits 1 0 0 0}
  fresh ; del V1 ; down x1 ; del R1
  set f0 [mark_of .drw 0]
  check "M2 inside the block: the bench above is marked by its autosave file, the block on screen by the window's edits" \
    [list [lindex $f0 0] [expr {[llength $f0] > 1}] [lindex [mark_of .drw 1] 0]] {file 1 edits}

  # No for the block, No for the bench; the block is edited again while the bench's box is up
  set ::DURING(2) {del p1}
  set r [press {no no cancel} {quit_xschem}]
  check "M3 Quit inside an edited block with the bench edited above, No for both, and the block edited again while the second question is up: the block, and only the block, is asked about a SECOND time, and the box says why; Cancel there: the window is in the block with both its edits and its mark, the autosave files are there, xschem is not ended" \
    [list [kinds] [lindex [firsts] 0] [lindex [firsts] 2] [at] [has R1] [has p1] [xschem get modified] [llength [baks]] [ended $r]] \
    [list {save:blk.sch save:tb.sch save:blk.sch} $UNSAVED $CHANGED {1 blk.sch} 0 0 1 4 $END0]
  set r [press {no no} {quit_xschem}]
  check "M4 Quit again, nothing edited meanwhile, No for both: each sheet is asked about once; the files on disk are as they were (R1, p1, V1) and no autosave file is left" \
    [list [kinds] [firsts] [saved_has $::BLK R1] [saved_has $::BLK p1] [saved_has $::TB V1] [baks] [ended $r]] \
    [list {save:blk.sch save:tb.sch} [list $UNSAVED {Schematic "tb.sch" has unsaved changes.}] 1 1 1 {} $END1]

  fresh ; del V1 ; down x1 ; del R1
  set ::DURING(2) {del p1}
  set r [press {no no yes} {quit_xschem}]
  check "M5 the same, Yes at the second question about the block: the block's file holds both edits (no R1, no p1), the bench's file is as it was (V1), no autosave file is left" \
    [list [kinds] [saved_has $::BLK R1] [saved_has $::BLK p1] [saved_has $::TB V1] [baks] [ended $r]] \
    [list {save:blk.sch save:tb.sch save:blk.sch} 0 0 1 {} $END1]

  fresh ; del V1 ; down x1 ; del R1
  set ::DURING(2) {del p1}
  set r [press {no no no} {quit_xschem}]
  check "M5b the same, No at the second question about the block: both sheets are dropped as answered; the files on disk are as they were (R1, p1, V1), no autosave file is left" \
    [list [kinds] [saved_has $::BLK R1] [saved_has $::BLK p1] [saved_has $::TB V1] [baks] [ended $r]] \
    [list {save:blk.sch save:tb.sch save:blk.sch} 1 1 1 {} $END1]

  fresh ; del V1 ; down x1 ; del R1
  set ::DURING(2) {xschem undo}
  set r [press {no no cancel} {quit_xschem}]
  check "M6 the same with an Undo instead of an edit while the second question is up (R1 is back): the block is asked about a second time; Cancel keeps it" \
    [list [kinds] [lindex [firsts] 2] [at] [has R1] [ended $r]] \
    [list {save:blk.sch save:tb.sch save:blk.sch} $CHANGED {1 blk.sch} 1 $END0]

  fresh ; del V1
  set a [hierarchy_ask_t {no}]
  down x1 ; xschem go_back ; xschem unselect_all
  set a2 [hierarchy_ask_t {cancel} $a]
  check "M9 the bench answered No, then a look into its block and back up, nothing edited: the bench was loaded again, so its No does not stand and it is asked about a second time, with the PLAIN sentence (nothing says it changed)" \
    [list [at] [has V1] [kinds] [firsts] $a2] \
    [list {0 tb.sch} 0 {save:tb.sch} [list {Schematic "tb.sch" has unsaved changes.}] cancel]

  fresh ; del V1 ; down x1 ; del R1
  set a [hierarchy_ask_t {no no}]
  file attributes [file join $scratch tb~.sch] -permissions 0000
  set a3 [hierarchy_ask_t {cancel} $a]
  file attributes [file join $scratch tb~.sch] -permissions 0644
  check "M10 the bench above answered No from inside the block; its autosave file can no longer be opened (nothing was edited): what it holds is not known, so the bench is asked about a second time with the PLAIN sentence; the block, untouched, is not asked about again" \
    [list [kinds] [firsts] $a3] [list {save:tb.sch} [list {Schematic "tb.sch" has unsaved changes.}] cancel]

  fresh ; del V1 ; down x1 ; del R1
  set a [hierarchy_ask_t {no no}]
  check "M7 the answers of one window: a mark is noted beside each No, and both stand while nothing changes" \
    [list [dict get $a 1] [dict get $a 0] [lindex [dict get $a mark,1] 0] [lindex [dict get $a mark,0] 0] \
       [hierarchy_answer_stands $a 1 $::BLK] [hierarchy_answer_stands $a 0 $::TB] [hierarchy_answer_stands $a 0 $::TB .drw]] \
    {no no edits file 1 1 1}
  del p1
  check "M8 after an edit of the block its No no longer stands; the No of the bench above, which was not touched, stands" \
    [list [hierarchy_answer_stands $a 1 $::BLK] [hierarchy_answer_stands $a 0 $::TB]] {0 1}
  fresh
}

if {!$GUI} {
  puts "skip: N1 N2 N3 N4 N5 N6 N7 N8 N8b N9 R1 R2 R3 R4 R5 R5b R6 R7 R8 R9 R10 R11 K1 the form `Save State`, a tab that is not in front, the box of a running simulation (no display)"
} else {

set tab0 $::tabbed_interface
if {!$tab0} { set ::tabbed_interface 1 ; setup_tabbed_interface ; update }
set CLOSE {uplevel #0 [wm protocol . WM_DELETE_WINDOW]}

# ── N: UNDER THE REAL FORM `Save State` ─────────────────────────────────────────
group N {
  set GSCH {v {xschem version=3.4.8 file_version=1.3}
G {}
K {}
V {}
S {}
E {}
N 400 -300 500 -300 {lab=A}
C {devices/vsource} 600 -300 0 0 {name=V1 value=1}
C {colib/blk.sym} 1000 -300 0 0 {name=x1}
C {devices/gnd} 510 -270 0 0 {name=GND1 lab=GND}
C {devices/lab_wire} 450 -330 0 0 {name=lA lab=A}
}
  file mkdir [file join $scratch glib bench schematic]
  set GB [file join $scratch glib bench schematic bench.sch]
  set f [open [file join $scratch library.defs] w]
  puts $f "DEFINE glib [file join $scratch glib]"
  puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
  puts $f "DEFINE colib $scratch"
  close $f
  set ::GB $GB ; set ::GSCH $GSCH
  proc gbaks {} {
    set d [file dirname $::GB] ; set out {}
    foreach f [lsort [glob -nocomplain -directory $d -tails *~*]] { lappend out $f }
    return $out
  }
  # the bench with a session that has unsaved changes; the bench edited (V1 deleted)
  proc n_setup {} {
    foreach k [array names ::t_key] { catch {ase::ui::close $::t_key($k)} }
    one_window ; xschem set_modify 0 ; xschem clear force
    foreach f [glob -nocomplain -directory [file dirname $::GB] *~*] { file delete -force $f }
    foreach f [glob -nocomplain -directory $::scratch *~*] { file delete -force $f }
    wfile $::GB $::GSCH
    wfile $::OTHER "$::head\nC {devices/res} 100 0 0 0 {name=R7 value=7k}\nC {devices/res} 300 0 0 0 {name=R9 value=9k}"
    xschem load $::GB ; update
    incr ::t_n
    set view ngspice_state$::t_n
    library_new_view glib bench $view $view
    set key [ase::session_key glib bench $view]
    ase::session_open $key [file normalize [xschem cellview_path glib/bench $view]]
    ase::open_state glib bench $view
    update
    set st [ase::session_state $key]
    dict set st rundir [file join $::scratch run_$view] ; dict set st analyses {{type op enabled 1}}
    ase::session_update $key $st
    set ::t_key($view) $key
    set ::t_k $key ; set ::t_top [ase::ui::window_for $key]
    return $key
  }
  set ::t_n 0
  # Quit's `Save State?` is answered Yes; under the form `Save State` (no grab) the script
  # ::t_under is run once, as the user's hands; then OK in the form
  # ::t_busy: the hands under the form are still at work (a box of their own is up); the
  # form's OK waits for them. ::t_boxans: the answer the engine's own box gets, on the real box
  set ::t_busy 0 ; set ::t_boxans {}
  proc t_form_poll {t0} {
    set m .__tk__messagebox
    if {$::t_boxans ne {} && [winfo exists $m] && [winfo ismapped $m]} {
      lappend ::t_seen "box:[string map [list \n { }] [$m.msg cget -text]]"
      catch {$m.$::t_boxans invoke}
    }
    foreach b [list $::t_top.askclose $::t_top.saveas $::t_top.confirm] {
      if {![winfo exists $b] || ![winfo ismapped $b]} continue
      if {![info exists ::t_sight] || $::t_sight ne $b} { set ::t_sight $b ; after 200 [list t_form_poll $t0] ; return }
      unset ::t_sight
      switch -glob -- $b {
        *.askclose { lappend ::t_seen state? ; $b.btns.yes invoke }
        *.saveas {
          if {!$::t_edited} {
            set ::t_edited 1
            lappend ::t_seen "form:grab=[grab current]"
            uplevel #0 $::t_under ; update
          }
          if {$::t_busy} { break }
          lappend ::t_seen ok ; ase::ui::save_state_ok $::t_k
        }
        *.confirm { lappend ::t_seen confirm ; $b.btns.proceed invoke }
      }
      break
    }
    if {[clock milliseconds] - $t0 < 25000 && !$::t_done} { after 80 [list t_form_poll $t0] }
  }
  proc n_quit {answers under {door quit_xschem}} {
    set ::t_seen {} ; set ::t_edited 0 ; set ::t_done 0 ; set ::t_under $under
    set ::ASKED {} ; set ::EXITS 0 ; set ::ANSWERS $answers
    after 80 [list t_form_poll [clock milliseconds]]
    catch {uplevel #0 $door} ; update
    set ::t_done 1 ; set ::ANSWERS {}
  }

  n_setup ; del V1 ; update
  n_quit {no cancel} {del GND1}
  check "N1 the bench edited and an unsaved session, Quit, No for the bench, Yes at `Save State?`; under its form `Save State` (no grab) the bench is edited again, then OK in the form: the state is saved and the bench is asked about a SECOND time, the box saying it changed after its No; Cancel there: the bench holds both edits and its mark, its autosave file is there, xschem is not ended" \
    [list [lrange $::t_seen 0 1] [kinds] [lindex [firsts] 1] [has V1] [has GND1] [xschem get modified] [gbaks] [ase::session_dirty $::t_k] $::EXITS] \
    [list {state? form:grab=} {save:bench.sch save:bench.sch} {Schematic "bench.sch" has changed since you answered No for it.} 0 0 1 bench~.sch 0 0]

  n_setup ; del V1 ; update
  n_quit {no yes} {del GND1}
  check "N2 the same, Yes at the second question: the bench's file holds both edits (no V1, no GND1), no autosave file is left, xschem ends" \
    [list [kinds] [saved_has $GB V1] [saved_has $GB GND1] [gbaks] $::EXITS] [list {save:bench.sch save:bench.sch} 0 0 {} 1]

  n_setup ; del V1 ; update
  n_quit {no} {}
  check "N3 the same with nothing edited under the form: the bench is asked about once, its No stands; the file is as it was (V1, GND1), the autosave file is gone, xschem ends" \
    [list [kinds] [lindex $::t_seen 0] [saved_has $GB V1] [saved_has $GB GND1] [gbaks] $::EXITS] [list {save:bench.sch} state? 1 1 {} 1]

  n_setup
  set ::autosave_backup 0
  del V1 ; update
  n_quit {no cancel} {del GND1}
  set ::autosave_backup 1
  check "N4 with the autosave off (no autosave file to tell anything): the bench edited again under the form is asked about a second time all the same; Cancel keeps both edits" \
    [list [kinds] [lindex [firsts] 1] [has V1] [has GND1] [xschem get modified] $::EXITS] \
    [list {save:bench.sch save:bench.sch} {Schematic "bench.sch" has changed since you answered No for it.} 0 0 1 0]

  n_setup
  xschem new_schematic create {} $::OTHER ; update
  set ::t_tab2 [xschem get current_win_path]
  del R7 ; update
  xschem new_schematic switch .drw ; update
  n_quit {no cancel} {xschem new_schematic switch $::t_tab2 ; update ; del R9 ; update ; xschem new_schematic switch .drw}
  set tabsnow {} ; foreach w [xschem windows] { lappend tabsnow [file tail [lindex $w 4]] }
  set asked2 [lindex $::ASKED 1]
  xschem new_schematic switch $::t_tab2 ; update
  check "N5 an edited tab that is not in front, No for it, Yes at `Save State?`; under the form that tab is edited again: it is asked about a second time, in front while it is asked; Cancel: both tabs are there, the tab holds both its edits, xschem is not ended" \
    [list [kinds] [lindex $asked2 4] [lindex $asked2 3] [lsort $tabsnow] [has R7] [has R9] [xschem get modified] $::EXITS] \
    [list {save:other.sch save:other.sch} {Schematic "other.sch" has changed since you answered No for it.} other.sch {bench.sch other.sch} 0 0 1 0]
  foreach k [array names ::t_key] { catch {ase::ui::close $::t_key($k)} }
  update
  one_window

  n_setup ; del V1 ; update
  n_quit {no cancel} {del GND1} $CLOSE
  check "N6 the same at the close button of the last window (issue 1997: it takes Quit's road): the bench edited again under the form is asked about a second time; Cancel keeps both edits and the autosave file, xschem is not ended" \
    [list [lrange $::t_seen 0 1] [kinds] [lindex [firsts] 1] [has V1] [has GND1] [xschem get modified] [gbaks] $::EXITS] \
    [list {state? form:grab=} {save:bench.sch save:bench.sch} {Schematic "bench.sch" has changed since you answered No for it.} 0 0 1 bench~.sch 0]
  foreach k [array names ::t_key] { catch {ase::ui::close $::t_key($k)} }
  update
  one_window

  n_setup ; del V1 ; update
  n_quit {no cancel} {down x1 ; update ; xschem go_back ; update}
  check "N7 the bench answered No; under the form a look into its block and back up, nothing edited: the bench was loaded again, so it is asked about a second time, with the PLAIN sentence; Cancel keeps its edit" \
    [list [kinds] [lindex [firsts] 1] [at] [has V1] [has GND1] [xschem get modified] $::EXITS] \
    [list {save:bench.sch save:bench.sch} {Schematic "bench.sch" has unsaved changes.} {0 bench.sch} 0 1 1 0]

  n_setup ; del V1 ; update ; down x1 ; update
  n_quit {no cancel} {xschem go_back ; update ; del GND1 ; update ; down x1 ; update}
  check "N8 from inside the block, the bench above answered No; under the form up to the bench, an edit there, down again: the bench is asked about a second time and the box says it changed; Cancel: the window is in the block" \
    [list [kinds] [lindex [firsts] 1] [at] $::EXITS] \
    [list {save:bench.sch save:bench.sch} {Schematic "bench.sch" has changed since you answered No for it.} {1 blk.sch} 0]
  xschem go_back 0 ; update
  check "N8b and up on the bench both edits are there" [list [at] [has V1] [has GND1] [xschem get modified]] {{0 bench.sch} 0 0 1}

  # A TAB CLOSED AND THE SAME FILE OPENED AGAIN under the form, the designer's way: the tab's
  # own close with OK at the engine's box (the real box), the file in a new tab, ONE other edit
  n_setup
  xschem new_schematic create {} $::OTHER ; update
  set ::t_tab2 [xschem get current_win_path]
  del R7 ; update
  xschem new_schematic switch .drw ; update
  proc t_hands_reopen {} {
    catch {
      xschem new_schematic switch $::t_tab2 ; update
      xschem exit closewindow ; update
      xschem new_schematic create {} $::OTHER ; update
      set ::t_tab3 [xschem get current_win_path]
      del R9 ; update
      xschem new_schematic switch .drw ; update
    }
    set ::t_busy 0
  }
  rename ::tk_messageBox ::t_standin_box ; rename ::t_real_box ::tk_messageBox
  set ::t_boxans ok ; set ::t_tab3 {}
  n_quit {no cancel} {set ::t_busy 1 ; after 50 t_hands_reopen}
  set ::t_boxans {} ; set ::t_busy 0
  rename ::tk_messageBox ::t_real_box ; rename ::t_standin_box ::tk_messageBox
  set tabsnow {} ; foreach w [xschem windows] { lappend tabsnow [file tail [lindex $w 4]] }
  set box9 [lsearch -inline -glob $::t_seen box:*]
  catch {xschem new_schematic switch $::t_tab3 ; update}
  check "N9 an edited tab answered No; under the form that tab is closed by its own close (OK at the engine's box, its edit dropped), the same file is opened in a new tab and edited once, another device: the new tab's edit is asked about (the earlier No was another tab's), with the plain sentence; Cancel: both tabs are there, the new tab holds its edit and its autosave file, xschem is not ended" \
    [list $box9 [expr {$::t_tab3 eq $::t_tab2}] [kinds] [lindex [firsts] 1] [lsort $tabsnow] [has R7] [has R9] [xschem get modified] [lindex [baks] 0] $::EXITS] \
    [list {box:other.sch: UNSAVED data: want to exit?} 1 {save:other.sch save:other.sch} {Schematic "other.sch" has unsaved changes.} {bench.sch other.sch} 1 0 1 other~.sch 0]
  foreach k [array names ::t_key] { catch {ase::ui::close $::t_key($k)} }
  update
  one_window
}

# ── R: A RUN OF THE EDITOR'S OWN Simulate BUTTON ────────────────────────────────
group R {
  fresh
  set ::PIDF [file join $scratch simpid] ; set ::DONE [file join $scratch edsim.done]
  set stub [file join $scratch edsim.sh]
  wfile $stub "#!/bin/sh\necho \$\$ > \$1\nn=0\nwhile \[ \$n -lt 150 \]; do echo tick \$n; sleep 0.2; n=`expr \$n + 1`; done\necho done > \$2"
  file attributes $stub -permissions 0755
  # a stand-in terminal: it runs what follows -e and prints nothing, as a terminal window
  set term [file join $scratch edterm.sh]
  wfile $term "#!/bin/sh\nshift\nexec \"\$@\" > /dev/null"
  file attributes $term -permissions 0755
  set_sim_defaults
  set sim0 [array get ::sim spice,*] ; set term0 $::terminal
  set ::sim(spice,default) 0
  set ::sim(spice,0,cmd) "$stub $::PIDF $::DONE"
  set ::sim(spice,0,fg) 0 ; set ::sim(spice,0,st) 0
  catch {xschem set netlist_type spice}
  proc t_alive {pid} { expr {![catch {exec kill -0 $pid}]} }
  # the Simulate button, pressed; the process number the stand-in simulator wrote
  proc t_run_start {} {
    file delete $::PIDF $::DONE
    simulate_from_button
    set t0 [clock milliseconds]
    while {![file exists $::PIDF] && [clock milliseconds] - $t0 < 15000} { update ; after 50 }
    while {[file size $::PIDF] == 0 && [clock milliseconds] - $t0 < 15000} { update ; after 50 }
    return [string trim [rbin $::PIDF]]
  }
  proc t_until {script} {
    set t0 [clock milliseconds]
    while {![uplevel #0 $script] && [clock milliseconds] - $t0 < 15000} { update ; after 50 }
    return [uplevel #0 $script]
  }
  proc t_box {} { expr {[winfo exists .aserunquit] && [winfo ismapped .aserunquit]} }
  proc t_box_words {} { string map [list \n { }] [.aserunquit.msg cget -text] }

  set ::pid [t_run_start]
  set r [press {} {quit_xschem}]
  t_until {t_box}
  set w [expr {[t_box] ? [t_box_words] : {NO BOX}}]
  check "R1 a run started with the Simulate button is under way, File > Quit Xschem: the box `A simulation is running` comes up; it names the sheet and the button, and says the run is stopped as a second press of the button stops it; nothing is ended, the simulator runs on" \
    [list [t_box] [regexp {^A simulation is running: “tb” \(started with the Simulate button\)\.} $w] \
       [regexp {Let it finish: nothing is closed and the simulation goes on\. Quit again when it has ended; xschem does not end by itself\.} $w] \
       [regexp {Stop it and close: the simulation is stopped first, as a second press of the Simulate button stops it: it writes no more results\. Then the quit goes on} $w] \
       [lindex $r 1] [t_alive $::pid]] {1 1 1 1 0 1}
  catch {.aserunquit.btns.finish invoke} ; update
  check "R2 `Let it finish`: the box goes, xschem stays, the run goes on and is still listed" \
    [list [t_box] $::EXITS [t_alive $::pid] [llength [simulate_runs_under_way]]] {0 0 1 1}
  del V1 ; update
  set r [press {} {quit_xschem}]
  t_until {t_box}
  set ::ASKED {} ; set ::EXITS 0 ; set ::ANSWERS {cancel}
  catch {.aserunquit.btns.close invoke}
  t_until {expr {[llength $::ASKED] > 0}}
  update
  check "R3 Quit again with the sheet edited, `Stop it and close`: the simulator is ended before its end (it wrote no last line), and then the quit goes on with its question about the sheet; Cancel there keeps the edit, xschem is not ended, no run is listed" \
    [list [t_alive $::pid] [file exists $::DONE] [kinds] [has V1] [xschem get modified] $::EXITS [llength [simulate_runs_under_way]]] \
    [list 0 0 {save:tb.sch} 0 1 0 0]
  set ::ANSWERS {}
  fresh
  set ::pid [t_run_start]
  set r [press {} $CLOSE]
  t_until {t_box}
  set w [expr {[t_box] ? [t_box_words] : {NO BOX}}]
  set ::ASKED {} ; set ::EXITS 0
  catch {.aserunquit.btns.close invoke}
  t_until {expr {$::EXITS > 0}}
  check "R4 the close button of the last window with such a run under way: the same box, with the close button's words; `Stop it and close` ends the simulator and then xschem" \
    [list [regexp {^A simulation is running: “tb” \(started with the Simulate button\)\.} $w] \
       [regexp {Close again when it has ended; nothing closes by itself\.} $w] [lindex $r 1] [t_alive $::pid] $::EXITS] {1 1 0 0 1}
  fresh
  set w2 [ase::ui::lbl_runquit_text [list [list {} 5 button .drw tb] [list {} 6 button .x1.drw other]] quit_xschem]
  check "R5 two such runs: the box counts them, names both sheets, and its words are those of the button" \
    [list [regexp {^2 simulations are running: “tb” \(started with the Simulate button\), “other” \(started with the Simulate button\)\.} $w2] \
       [regexp {as a second press of the Simulate button stops a run: they write no more results\.} $w2] [regexp {Simulation > Stop} $w2]] {1 1 0}
  set w3 [ase::ui::lbl_runquit_text [list [list {} 5 button .drw tb] [list {} 7]] quit_xschem]
  check "R5b a run of the button and a run of ASE-L in one box: each is said to be stopped its own way" \
    [list [regexp {^2 simulations are running: “tb” \(started with the Simulate button\)\.} $w3] \
       [regexp {a run of ASE-L as Simulation > Stop stops it \(its log closes as stopped\), a run started with the Simulate button as a second press of that button stops it\. They write no more results\.} $w3]] {1 1}

  # a run in a terminal window: the command starts with the `terminal` setting
  set ::terminal $term
  set ::sim(spice,0,cmd) "\$terminal -e $stub $::PIDF $::DONE"
  set ::pid [t_run_start]
  set listed [llength [simulate_runs_under_way]]
  set r [press {} {quit_xschem}]
  update
  check "R6 a run in a terminal window (a stand-in terminal that prints nothing): it is not listed and not asked about; Quit goes on to its end, and the terminal with its simulator goes on, as before" \
    [list $listed [t_box] [lindex $r 1] [t_alive $::pid]] {0 0 1 1}
  # the stand-in is ended as the Simulate button ends its run: by the id of its open pipe
  set id {} ; catch {set id [set ::tctx::.drw_simulate_id]}
  if {$id ne {}} { catch {kill_running_cmds $id -15} }
  t_until {expr {![t_alive $::pid]}}
  t_until {expr {![info exists ::tctx::.drw_simulate_id]}}
  check "R7 the suite's stand-in simulator is ended and no run is left" [list [t_alive $::pid] [llength [get_running_cmds]]] {0 0}
  set ::terminal $term0
  set ::sim(spice,0,cmd) "$stub $::PIDF $::DONE"

  # A RUN STARTED WHILE A QUESTION OF Quit IS UP: under the form `Save State` (it leaves the
  # editor free) the Simulate button is pressed; then OK in the form
  n_setup ; del V1 ; update
  n_quit {no} {set ::pid [t_run_start]}
  t_until {t_box}
  check "R8 the bench edited and an unsaved session, Quit, No for the bench, Yes at `Save State?`; under its form the Simulate button starts a run, then OK in the form: before anything is closed or dropped the box `A simulation is running` comes up; xschem is not ended, the run goes on, the bench keeps its edit, its mark and its autosave file" \
    [list [kinds] [lindex $::t_seen 0] [t_box] $::EXITS [t_alive $::pid] [has V1] [xschem get modified] [gbaks]] \
    [list {save:bench.sch} state? 1 0 1 0 1 bench~.sch]
  catch {.aserunquit.btns.finish invoke} ; update
  set id {} ; catch {set id [set ::tctx::.drw_simulate_id]}
  if {$id ne {}} { catch {kill_running_cmds $id -15} }
  t_until {expr {![t_alive $::pid]}}
  t_until {expr {![info exists ::tctx::.drw_simulate_id]}}
  check "R9 `Let it finish` there, and the suite's stand-in simulator ended: the box is gone, no run is left" \
    [list [t_box] [t_alive $::pid] [llength [simulate_runs_under_way]]] {0 0 0}
  foreach k [array names ::t_key] { catch {ase::ui::close $::t_key($k)} }
  update
  one_window

  # `Stop it and close` AGREES TO THE RUN IT STOPPED, NOT TO ONE STARTED AFTERWARDS: a run under
  # way at the Quit is stopped by the box; under the form of that Quit another run is started
  n_setup ; del V1 ; update
  set ::pid1 [t_run_start]
  set r [press {} {quit_xschem}] ; t_until {t_box}
  set ::t_seen {} ; set ::t_edited 0 ; set ::t_done 0 ; set ::t_under {set ::pid [t_run_start]}
  set ::ASKED {} ; set ::EXITS 0 ; set ::ANSWERS {no}
  after 80 [list t_form_poll [clock milliseconds]]
  catch {.aserunquit.btns.close invoke}
  set t0 [clock milliseconds]
  while {!($::t_edited && "ok" in $::t_seen && ([t_box] || $::EXITS > 0)) && [clock milliseconds] - $t0 < 30000} { update ; after 50 }
  set ::t_done 1 ; set ::ANSWERS {}
  check "R10 a run under way and the bench edited, Quit, `Stop it and close` (that run is ended), No for the bench, Yes at `Save State?`; under the form the Simulate button starts ANOTHER run, then OK: the box comes up for the new run before anything is closed; xschem is not ended, the new run goes on, the bench keeps its edit, its mark and its autosave file" \
    [list [t_alive $::pid1] [kinds] [lindex $::t_seen 0] [t_box] $::EXITS [t_alive $::pid] [has V1] [xschem get modified] [gbaks]] \
    [list 0 {save:bench.sch} state? 1 0 1 0 1 bench~.sch]
  catch {.aserunquit.btns.finish invoke} ; update
  set id {} ; catch {set id [set ::tctx::.drw_simulate_id]}
  if {$id ne {}} { catch {kill_running_cmds $id -15} }
  t_until {expr {![t_alive $::pid]}}
  t_until {expr {![info exists ::tctx::.drw_simulate_id]}}
  check "R11 the suite's stand-in simulator is ended and no run is left" [list [t_box] [t_alive $::pid] [llength [simulate_runs_under_way]]] {0 0 0}
  foreach k [array names ::t_key] { catch {ase::ui::close $::t_key($k)} }
  update
  one_window
  array set ::sim $sim0
  fresh
}

# ── K: THE AGREEMENT OF THE CAMPAIGN'S `Stop it and close` ────────────────────
# What is under way stands in for a campaign (an entry of ::ase::campaign_live under a token
# of its own): a campaign started by the form or by ase::campaign_run holds the Quit in its
# own wait until it has ended, so two of them under one Quit are not driven here.
group K {
  set live0 $::ase::campaign_live
  set e [dict create what campaign n 2 at 1 session {} id {} dir {}]
  set ::ase::campaign_live [dict create 990001 $e]
  set ::ase::ui::campquit(agreed) 1 ; set ::ase::ui::campquit(stopped) {990001}
  set g1 [ase::ui::campquit_ask quit_xschem] ; set b1 [winfo exists .asecampquit]
  dict set ::ase::campaign_live 990002 $e
  set g2 [ase::ui::campquit_ask quit_xschem] ; set b2 [winfo exists .asecampquit]
  catch {ase::ui::campquit_answer finish}
  set ::ase::ui::campquit(agreed) 0 ; set ::ase::ui::campquit(stopped) {}
  set ::ase::campaign_live $live0
  check "K1 the agreement given at `Stop it and close` of the box `A campaign is running`: the campaign that button stopped, still under way at the bound, is not asked about again; a campaign under way that was started since brings the box" \
    [list $g1 $b1 $g2 $b2 [winfo exists .asecampquit]] {1 0 0 1 0}
}

if {!$tab0} { set ::tabbed_interface 0 ; setup_tabbed_interface ; update }
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
rename ::exit {} ; rename ::t_real_exit ::exit
t_finish
