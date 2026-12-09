# test_close_button_quits_1997.tcl -- issue 1997: the close button of the last window asks as
# File > Quit Xschem does.
#
# The user's answer of 8 December 2026: "The close button of the last window asks as Quit
# does. When the close button would end xschem it takes Quit's road: `Ask Save` with `Yes`,
# `Cancel`, `No` for each sheet, then `Save State?`, and `Cancel` leaves all as it was. A
# tab's close button and File > `Close schematic` stay as they are."
#
# The close button is the window manager's delete request of the main window: its script is
# read with `wm protocol` and run, so every row needs a display (the suite is registered on
# the display arm alone).
#
#   A   ONE WINDOW, THE BENCH EDITED. The close button asks with `Ask Save` (a stand-in that
#       records its words and gives the next answer), not with the engine's box that cannot
#       save. Cancel: all as it was. No: xschem ends, the file is as it was, the autosave
#       file is gone. Yes: the file holds the edit, xschem ends. The road is quit_xschem.
#   B   INSIDE AN EDITED BLOCK, THE BENCH EDITED ABOVE: one `Ask Save` for each sheet; Cancel
#       at the second leaves the window in the block with both edits and both autosave files.
#   C   WITH A SECOND TAB the close button closes the tab in front and Quit's road is not
#       taken; since issue 2050 it asks there as Ctrl-w does, with `Ask Save` (its suite is
#       tests/headless/test_close_button_tab_asks_2050.tcl). THE DOORS THAT STAY: File >
#       `Close schematic` and `Close tab` ask with the engine's box, as before.
#   D   AN UNSAVED ASE-L SESSION: the sheet is asked about first, `Save State?` afterwards
#       (Quit's order); Cancel at `Save State?` leaves the sheet's autosave file and the
#       session window.
#   E   A Yes WHOSE SAVE DOES NOT HAPPEN (the file cannot be written): the close stops.
#   F   THE TABBED INTERFACE OFF: the same road.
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
set scratch [test_scratch close_button_quits_1997]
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

# the close button of the main window, pressed: the script of its delete request
set CLOSE {uplevel #0 [wm protocol . WM_DELETE_WINDOW]}
# how often Quit's one function ran
set ::QUITS 0
proc t_quit_counted {args} { incr ::QUITS }
proc tabs {} { set o {} ; foreach w [xschem windows] { lappend o [file tail [lindex $w 4]] } ; return [lsort $o] }

if {[catch {

if {!$GUI} {
  puts "skip: A1 A2 A3 A4 B1 B2 C1 C2 C3 C4 D1 D2 E1 F1 F2 the close button is a request of the window manager (no display)"
} else {

trace add execution quit_xschem enter t_quit_counted
set tab0 $::tabbed_interface
if {!$tab0} { set ::tabbed_interface 1 ; setup_tabbed_interface ; update }

# ── A: ONE WINDOW, THE BENCH EDITED ─────────────────────────────────────────────
group A {
  fresh ; del V1 ; update
  set b0 [baks] ; set ::QUITS 0
  set r [press {cancel} $CLOSE]
  check "A1 one window, the bench edited, the close button, Cancel: the question is `Ask Save` for the bench (it can save), not the box with OK and Cancel; the sheet keeps its edit and its mark, its autosave file is as it was, xschem is not ended" \
    [list [kinds] [at] [has V1] [xschem get modified] [expr {[baks] eq $b0}] [llength $b0] [lindex $r 1]] \
    [list {save:tb.sch} {0 tb.sch} 0 1 1 2 0]
  check "A2 that close button took Quit's road, the one function quit_xschem, once" $::QUITS 1
  set r [press {no} $CLOSE]
  check "A3 No at the close button: xschem ends; the file on disk is as it was (it holds V1) and the autosave file is gone" \
    [list [kinds] [lindex $r 1] [saved_has $::TB V1] [baks]] [list {save:tb.sch} 1 1 {}]
  fresh ; del V1 ; update
  set r [press {yes} $CLOSE]
  check "A4 Yes at the close button, the first button of the box: the edit is SAVED (the file holds no V1), no autosave file is left, xschem ends" \
    [list [kinds] [lindex $r 1] [saved_has $::TB V1] [baks]] [list {save:tb.sch} 1 0 {}]
}

# ── B: INSIDE AN EDITED BLOCK, THE BENCH EDITED ABOVE ───────────────────────────
group B {
  fresh ; del V1 ; down x1 ; del R1 ; update
  set b0 [baks]
  set r [press {no cancel} $CLOSE]
  check "B1 inside the edited block with the bench edited above, the close button, No for the block and Cancel for the bench: one `Ask Save` for each sheet, asked where the window stands; the window is in the block still, the block keeps its edit, the autosave files are as they were, xschem is not ended" \
    [list [kinds] [at] [has R1] [xschem get modified] [expr {[baks] eq $b0}] [llength $b0] [lindex $r 1]] \
    [list {save:blk.sch save:tb.sch} {1 blk.sch} 0 1 1 4 0]
  set r [press {yes no} $CLOSE]
  check "B2 Yes for the block and No for the bench: the block's file holds its edit (no R1), the bench's file is as it was (V1), no autosave file is left, xschem ends" \
    [list [kinds] [lindex $r 1] [saved_has $::BLK R1] [saved_has $::TB V1] [baks]] \
    [list {save:blk.sch save:tb.sch} 1 0 1 {}]
}

# ── C: THE DOORS THAT STAY AS THEY ARE ──────────────────────────────────────────
group C {
  fresh ; del V1 ; update
  xschem new_schematic create {} $::OTHER ; update
  xschem new_schematic switch .drw ; update
  set ::QUITS 0
  set ends [xschem get close_ends]
  set r [press {cancel} $CLOSE]
  check "C1 a second tab behind, the bench edited in front, the close button: it would close the tab in front only, so Quit's road is not taken; it asks as Ctrl-w does, with `Ask Save` (issue 2050); Cancel: both tabs are there, the bench keeps its edit" \
    [list $ends [kinds] $::QUITS [tabs] [has V1] [xschem get modified] [lindex $r 1]] \
    [list 0 {save:tb.sch} 0 {other.sch tb.sch} 0 1 0]
  set r [press {no} $CLOSE]
  check "C2 No there: the tab in front is closed, the other sheet is in the window, xschem is not ended" \
    [list [kinds] [tabs] [lindex $r 1]] [list {save:tb.sch} {other.sch} 0]
  fresh ; del V1 ; update
  set ::QUITS 0
  set r [press {cancel} {xschem exit}]
  check "C3 File > `Close schematic` on the last window, the bench edited: the box with OK and Cancel, as before; Cancel keeps the edit; Quit's road is not taken" \
    [list [kinds] $::QUITS [has V1] [xschem get modified] [lindex $r 1]] [list {box:tb.sch} 0 0 1 0]
  xschem new_schematic create {} $::OTHER ; update
  set tab2 [xschem get current_win_path]
  del R7 ; update
  set r [press {cancel} [list tab_ctx_cmd .tabs.x[string trim [file rootname $tab2] .x] close]]
  check "C4 `Close tab` of an edited tab: the box with OK and Cancel, as before; Cancel keeps the tab and its edit; Quit's road is not taken" \
    [list [kinds] $::QUITS [tabs] [has R7] [lindex $r 1]] [list {box:other.sch} 0 {other.sch tb.sch} 0 0]
  one_window
}

# ── D: AN UNSAVED ASE-L SESSION ─────────────────────────────────────────────────
group D {
  set GSCH {v {xschem version=3.4.8 file_version=1.3}
G {}
K {}
V {}
S {}
E {}
N 400 -300 500 -300 {lab=A}
C {devices/vsource} 600 -300 0 0 {name=V1 value=1}
C {devices/gnd} 510 -270 0 0 {name=GND1 lab=GND}
C {devices/lab_wire} 450 -330 0 0 {name=lA lab=A}
}
  file mkdir [file join $scratch glib bench schematic]
  set GB [file join $scratch glib bench schematic bench.sch]
  wfile $GB $GSCH
  set f [open [file join $scratch library.defs] w]
  puts $f "DEFINE glib [file join $scratch glib]"
  puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
  puts $f "DEFINE colib $scratch"
  close $f
  one_window ; xschem set_modify 0 ; xschem clear force
  foreach f [glob -nocomplain -directory $::scratch *~*] { file delete -force $f }
  xschem load $GB ; update
  library_new_view glib bench ngspice_state1 ngspice_state1
  set k1 [ase::session_key glib bench ngspice_state1]
  ase::session_open $k1 [file normalize [xschem cellview_path glib/bench ngspice_state1]]
  ase::open_state glib bench ngspice_state1
  update
  set st [ase::session_state $k1]
  dict set st rundir [file join $scratch run_d] ; dict set st analyses {{type op enabled 1}}
  ase::session_update $k1 $st
  set top1 [ase::ui::window_for $k1]
  # the `Save State?` box, read and answered by a poll: how many sheets had been asked about
  # when it came up, its words, then the next answer
  set ::t_words {} ; set ::t_before {}
  proc t_state_poll {t0} {
    set a $::t_top.askclose
    if {[winfo exists $a] && [winfo ismapped $a]} {
      if {![info exists ::t_sight]} { set ::t_sight 1 ; after 150 [list t_state_poll $t0] ; return }
      unset ::t_sight
      lappend ::t_before [kinds]
      lappend ::t_words [string map [list \n { }] [$a.msg cget -text]]
      set b [t_next] ; if {$b eq {}} { set b cancel }
      catch {$a.btns.$b invoke}
    }
    if {[clock milliseconds] - $t0 < 15000 && [llength $::ANSWERS]} { after 60 [list t_state_poll $t0] }
  }
  set ::t_top $top1
  proc gbaks {} {
    set d [file dirname $::GB] ; set out {}
    foreach f [lsort [glob -nocomplain -directory $d -tails *~*]] { lappend out $f [file size [file join $d $f]] }
    return $out
  }
  set ::GB $GB
  del V1 ; update
  set b0 [gbaks]
  set ::ASKED {} ; set ::EXITS 0 ; set ::ANSWERS {no cancel}
  after 60 [list t_state_poll [clock milliseconds]]
  catch {uplevel #0 $CLOSE} ; update
  set ::ANSWERS {}
  check "D1 an edited sheet and an unsaved session, the close button, No at the sheet's question, Cancel at `Save State?`: the sheet was asked about FIRST, with `Ask Save` (Quit's order), and `Save State?` after it; the sheet's autosave file is as it was, the sheet keeps its edit and its mark, the session window is open and unsaved, xschem is not ended" \
    [list [lindex $::t_before 0] [llength $::t_words] [kinds] [expr {[gbaks] eq $b0}] [llength $b0] [has V1] \
       [xschem get modified] [winfo exists $top1] [ase::session_dirty $k1] $::EXITS] \
    [list {save:bench.sch} 1 {save:bench.sch} 1 2 0 1 1 1 0]
  set ::t_words {} ; set ::t_before {}
  set ::ASKED {} ; set ::EXITS 0 ; set ::ANSWERS {no no}
  after 60 [list t_state_poll [clock milliseconds]]
  catch {uplevel #0 $CLOSE} ; update
  set ::ANSWERS {}
  check "D2 No at both: one question each, xschem ends, the bench's file is as it was (V1), its autosave file is gone" \
    [list [kinds] [llength $::t_words] $::EXITS [saved_has $GB V1] [gbaks]] [list {save:bench.sch} 1 1 1 {}]
  catch {ase::ui::close $k1} ; update
  one_window
}

# ── E: A Yes WHOSE SAVE DOES NOT HAPPEN ─────────────────────────────────────────
group E {
  fresh ; del V1 ; update
  file attributes $::TB -permissions 0444
  set ::ALERTS {}
  set r [press {yes} $CLOSE]
  file attributes $::TB -permissions 0644
  check "E1 Yes at the close button for a sheet whose file cannot be written: the close stops; the sheet keeps its edit and its mark, the file is as it was (V1), the save's own sentence was said, xschem is not ended" \
    [list [kinds] [has V1] [xschem get modified] [saved_has $::TB V1] [expr {[llength $::ALERTS] > 0}] [lindex $r 1]] \
    [list {save:tb.sch} 0 1 1 1 0]
}

# ── F: THE TABBED INTERFACE OFF ─────────────────────────────────────────────────
group F {
  fresh
  set ::tabbed_interface 0 ; setup_tabbed_interface ; update
  del V1 ; update
  set b0 [baks] ; set ::QUITS 0
  set r [press {cancel} $CLOSE]
  check "F1 the tabbed interface off, one window, the bench edited, the close button, Cancel: `Ask Save` by Quit's road; all as it was" \
    [list [kinds] $::QUITS [at] [has V1] [xschem get modified] [expr {[baks] eq $b0}] [lindex $r 1]] \
    [list {save:tb.sch} 1 {0 tb.sch} 0 1 1 0]
  set r [press {yes} $CLOSE]
  check "F2 Yes there: the edit is saved (the file holds no V1), xschem ends" \
    [list [kinds] [lindex $r 1] [saved_has $::TB V1] [baks]] [list {save:tb.sch} 1 0 {}]
  set ::tabbed_interface 1 ; setup_tabbed_interface ; update
}

if {!$tab0} { set ::tabbed_interface 0 ; setup_tabbed_interface ; update }
trace remove execution quit_xschem enter t_quit_counted
fresh
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
rename ::exit {} ; rename ::t_real_exit ::exit
t_finish
