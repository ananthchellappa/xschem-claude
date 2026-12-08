# test_quit_asks_first_1978.tcl -- issue 1978: File > Quit Xschem and Ctrl-w ask all their
# questions first and close afterwards; the `Save State?` box names its session.
#
# The user's answers of 7 December 2026: "All the questions first, then the closing", "Cancel
# leaves the window on the sheet and the level it was on" and "The box says which session it
# asks about".
#
#   H   both arms: ONE WINDOW INSIDE A BLOCK. The question `Ask Save` is a stand-in that
#       records its words and gives the next answer. Ctrl-w's road (hierarchy_close) and File
#       > Quit (quit_xschem) from inside a block with the bench edited above: Cancel at any
#       question leaves the level, the sheet, its edit and every autosave file (read from
#       disk) as they were; No and Yes are carried out only when no question was cancelled.
#   T   on a display: TABS. Edited tabs that are not in front are asked with `Ask Save`
#       (Yes, Cancel, No), each in front while asked; Cancel leaves every tab, the tab in
#       front and every autosave file as they were. One row reads the real box on screen.
#   S   on a display: AN UNSAVED ASE-L SESSION. No at the sheet's question and Cancel at
#       `Save State?` leave the autosave file and the session window; the words of the box
#       name the state, the cell and the session window, and two sessions on one cell read
#       apart. S4 (the second pass): an edit made in another tab WHILE the form `Save State`
#       of Quit's own question is up (the form holds no grab) is asked about before
#       anything closes.
#   W   (the second pass) A SAVE THAT CANNOT HAPPEN IS FOUND BEFORE ANYTHING IS DROPPED. A
#       Yes for a sheet above the one on screen whose file cannot be written: the close
#       stops with the save's own sentence, the window where it was, every autosave file
#       there. W1, W2 both arms (one window); W3 on a display (the sheet answered No is in
#       another tab).
#   L   (the third pass) both arms: THE LOOK-AGAIN HAS A BOUND, AND AT IT THE QUIT STOPS. A
#       sheet that reads modified again after every answer: Quit asks a bounded number of
#       times, then ends like a Cancel and says why in the Command window; it used to go
#       on to close.
#   X   on a display: A REAL END. A second xschem is started on a folder of its own, edits
#       four sheets in three tabs, answers Yes, No, Yes, No at File > Quit Xschem and ends;
#       the files it left are read afterwards.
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
set scratch [test_scratch quit_asks_1978]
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
    # up to its top sheet first: a tab left inside a block holds the marks of the sheets above
    # and, since issue 1999, their bytes: its close is then asked about and the stand-in
    # answers Cancel, the tab stays, and once the autosave files are removed below (fresh)
    # the next Quit asks about that tab's bench (row T6 after row W3)
    set guard 0
    while {![catch {xschem get currsch} l] && $l > 0 && [incr guard] < 20} { catch {xschem set_modify 0} ; catch {xschem go_back 0} }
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

if {[catch {

# ── H: ONE WINDOW INSIDE A BLOCK, both arms ─────────────────────────────────────
group H {
  # the bench edited (V1 deleted), then down into the block, the block edited (R1 deleted)
  fresh ; del V1 ; down x1 ; del R1
  set b0 [baks] ; set a0 [at]
  set r [press {no cancel} {hierarchy_close close}]
  check "H1 Ctrl-w's road from inside an edited block with the bench edited above, No for the block and Cancel for the bench: both were asked where the window stands; the window is on the block still, the block keeps its edit and its mark, and the autosave files are as they were" \
    [list [kinds] [lindex [lindex $::ASKED 1] 2] $a0 [at] [has R1] [xschem get modified] [expr {[baks] eq $b0}] [llength $b0]] \
    [list {save:blk.sch save:tb.sch} 1 {1 blk.sch} {1 blk.sch} 0 1 1 4]
  set r [press {no cancel} {quit_xschem}]
  check "H2 the same at File > Quit Xschem: nothing is dropped, the window stays in the block, xschem is not ended" \
    [list [kinds] [at] [has R1] [xschem get modified] [expr {[baks] eq $b0}] [ended $r]] \
    [list {save:blk.sch save:tb.sch} {1 blk.sch} 0 1 1 $END0]
  set r [press {cancel} {quit_xschem}]
  check "H3 Cancel at the first question of Quit: one question, all as it was" \
    [list [kinds] [at] [has R1] [expr {[baks] eq $b0}] [ended $r]] [list {save:blk.sch} {1 blk.sch} 0 1 $END0]
  set r [press {no yes} {hierarchy_close close}]
  check "H4 No for the block and Yes for the bench: the walk is made after the answers; the window is on the bench, saved (its file holds no V1, no mark), the block's file was not written and no autosave file is left" \
    [list [kinds] [at] [xschem get modified] [saved_has $::TB V1] [saved_has $::BLK R1] [baks]] \
    [list {save:blk.sch save:tb.sch} {0 tb.sch} 0 0 1 {}]

  # the block clean, the bench edited above
  fresh ; del V1 ; down x1
  set b0 [baks]
  set r [press {cancel} {hierarchy_close close}]
  check "H5 Ctrl-w's road from inside a clean block with the bench edited above, Cancel: the bench was asked about, the window is in the block still, the bench's autosave file is as it was" \
    [list [kinds] [at] [expr {[baks] eq $b0}] [llength $b0]] [list {save:tb.sch} {1 blk.sch} 1 2]
  set r [press {cancel} {quit_xschem}]
  check "H6 the same at File > Quit Xschem" \
    [list [kinds] [at] [expr {[baks] eq $b0}] [ended $r]] [list {save:tb.sch} {1 blk.sch} 1 $END0]
  set r [press {no} {quit_xschem}]
  check "H7 No at that question of Quit: xschem ends, once, the bench's file keeps V1 and no autosave file is left" \
    [list [kinds] [ended $r] [saved_has $::TB V1] [baks]] [list {save:tb.sch} $END1 1 {}]

  # the autosave switched off inside the block
  fresh ; del V1 ; down x1 ; set ::autosave_backup 0 ; del R1
  set b0 [baks]
  set r [press {no cancel} {quit_xschem}]
  check "H8 the autosave switched off inside the block, Quit, No for the block and Cancel for the bench: both asked, the window in the block with its edit, the bench's autosave file as it was, xschem not ended" \
    [list [kinds] [at] [has R1] [xschem get modified] [expr {[baks] eq $b0}] [ended $r]] \
    [list {save:blk.sch save:tb.sch} {1 blk.sch} 0 1 1 $END0]
  set ::autosave_backup 1

  # nothing unsaved: nothing is asked
  fresh
  set r [press {} {quit_xschem}]
  check "H9 nothing unsaved: Quit asks nothing and ends xschem, once" [list [kinds] [ended $r]] [list {} $END1]
  fresh ; del V1
  set r [press {yes} {quit_xschem}]
  check "H10 one edited sheet, Yes: saved at once (its file holds no V1), xschem ends, once, no autosave file is left" \
    [list [kinds] [ended $r] [saved_has $::TB V1] [baks]] [list {save:tb.sch} $END1 0 {}]
}

# ── W: A SAVE THAT CANNOT HAPPEN, both arms for one window ──────────────────────
group W {
  # in the edited block, the bench edited above; the bench's file cannot be written
  fresh ; del V1 ; down x1 ; del R1
  file attributes $::TB -permissions 0444
  set b0 [baks] ; set ::ALERTS {}
  set r [press {no yes} {quit_xschem}]
  check "W1 inside the edited block, No for the block and Yes for the bench above, whose file cannot be written: Quit stops before anything is walked or dropped, with the save's own sentence; the window is in the block with its edit and its mark, both autosave files are as they were, the bench's file keeps V1, xschem is not ended" \
    [list [kinds] [llength $::ALERTS] [string match {'tb.sch' was NOT saved: its file cannot be written.*} [lindex $::ALERTS 0]] \
       [at] [has R1] [xschem get modified] [expr {[baks] eq $b0}] [llength $b0] [saved_has $::TB V1] [ended $r]] \
    [list {save:blk.sch save:tb.sch} 1 1 {1 blk.sch} 0 1 1 4 1 $END0]
  set ::ALERTS {}
  set r [press {no yes} {hierarchy_close close}]
  check "W2 the same at Ctrl-w's road: it answers that the close must stop, the save's sentence is said, the window is in the block with its edit, both autosave files are as they were" \
    [list [kinds] [lindex $r 1] [llength $::ALERTS] [at] [has R1] [xschem get modified] [expr {[baks] eq $b0}]] \
    [list {save:blk.sch save:tb.sch} 0 1 {1 blk.sch} 0 1 1]
  file attributes $::TB -permissions 0644
  # the same answers with the file writable: the save happens, and only then is the block's file removed
  set r [press {no yes} {hierarchy_close close}]
  check "W2b the file writable again, the same answers: the bench is saved (its file holds no V1), the block's file was not written, no autosave file is left, the window is on the bench" \
    [list [kinds] [at] [xschem get modified] [saved_has $::TB V1] [saved_has $::BLK R1] [baks]] \
    [list {save:blk.sch save:tb.sch} {0 tb.sch} 0 0 1 {}]
}

# ── L: THE LOOK-AGAIN AT ITS BOUND, both arms ───────────────────────────────────
group L {
  fresh ; del V1
  # the sessions' part of every look is stood in for: it asks nothing, and it edits the sheet
  # (a new wire each time), as a user does under a question that leaves the editor free. So
  # the sheet, saved at its Yes, reads modified again at every look.
  set had {}
  foreach q {close_ask_sessions close_ask_pending} {
    if {[info commands ::ase::ui::$q] ne {}} { rename ::ase::ui::$q ::ase::ui::t_real_$q ; lappend had $q }
  }
  namespace eval ::ase::ui {}
  set ::L_n 0
  proc ::ase::ui::close_ask_sessions {{skip {}}} { return 1 }
  proc ::ase::ui::close_ask_pending {{skip {}}} {
    incr ::L_n
    xschem wire [expr {3000 + 10 * $::L_n}] 3000 [expr {3000 + 10 * $::L_n}] 3100
    return {}
  }
  # what the Command window is told (the stand-in ends with return)
  set ::L_said {}
  set hadecho [llength [info commands ::ciw_echo]]
  if {$hadecho} { rename ::ciw_echo ::t_real_ciw_echo }
  proc ::ciw_echo {args} { lappend ::L_said [lindex $args 0] ; return }
  set w0 [xschem get wires]
  set r [press [lrepeat 400 yes] {quit_xschem}]
  set unused [llength $::ANSWERS]
  rename ::ciw_echo {}
  if {$hadecho} { rename ::t_real_ciw_echo ::ciw_echo }
  foreach q {close_ask_sessions close_ask_pending} { rename ::ase::ui::$q {} }
  foreach q $had { rename ::ase::ui::t_real_$q ::ase::ui::$q }
  set n [llength $::ASKED]
  # with the action log on, every command of the stand-in is told to the Command window too:
  # the row counts the lines that Quit itself says
  set ::L_said [lsearch -all -inline -glob $::L_said {Quit:*}]
  check "L1 a sheet that reads modified again after every answer (Yes each time): Quit asks a bounded number of times, once per look, and then STOPS: xschem is not ended, the window is on its sheet with the last edit unsaved, and the Command window is told once that sheets kept changing while Quit asked" \
    [list [expr {$n > 1 && $n < 400}] [expr {$n == $::L_n}] [lindex $r 1] [llength $::L_said] \
       [regexp {^Quit: stopped; nothing was closed and nothing answered No was dropped\. Sheets or sessions kept changing while Quit asked about them} [lindex $::L_said 0]] \
       [at] [xschem get modified] [expr {[xschem get wires] - $w0}] [saved_has $::TB V1]] \
    [list 1 1 0 1 1 {0 tb.sch} 1 $n 0]
  xschem set_modify 0
}

# ── J: WHERE THIS ISSUE MEETS ISSUES 1974 AND 1980, both arms ───────────────────
# J1  issue 1980's rule at Quit: an autosave file ANOTHER xschem has written since this window
#     wrote it is never removed, also not by the removal Quit makes after its saves. The other
#     xschem is a real one, still running (the way of rows X of
#     tests/headless/test_discard_removes_autosave_1980.tcl).
# J3  issue 1974's failed save at Quit: a Yes whose new file cannot be written in full (the
#     stand-in of tests/headless/test_save_written_beside_and_renamed_1974.tcl: the new
#     file, named in ::part_file_full_for_test, takes no byte) stops the Quit, the save's alert is said once, no
#     autosave file is removed and no part file is left; a sheet in a folder that takes no
#     new file is let through by the test before the closing and saved in place.
group J {
  # it loads the sheet, deletes one device (its first edit writes the autosave file over this
  # session's), says so in a flag file and stays alive; it ends by itself after a minute
  proc other_xschem {sheet inst} {
    set child [file join $::scratch other_1978.tcl]
    set flag  [file join $::scratch other_1978.flag]
    file delete -force $flag
    wfile $child "set ::autosave_backup 1
set no_recent_files 1
set ::XSCHEM_LIBRARY_DEFS {$::XSCHEM_LIBRARY_DEFS}
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set ::netlist_dir {$::netlist_dir}
xschem load {$sheet}
xschem unselect_all
xschem select instance $inst
xschem delete
set f \[open {$flag} w\] ; puts \$f \[xschem get modified\] ; close \$f
after 60000 {exit 0}
vwait ::forever_1978"
    set pid [exec [info nameofexecutable] --nogui -q --nolog --script $child >& [file join $::scratch other_1978.out] < /dev/null &]
    for {set i 0} {$i < 600 && ![file exists $flag]} {incr i} { after 100 }
    after 200
    return $pid
  }
  proc stop_other {pid} {
    catch {exec kill $pid}
    foreach e {tcl flag out} { file delete -force [file join $::scratch other_1978.$e] }
  }
  proc kept {f theirs} { return [expr {$theirs ne {} && [file exists $f] && [rbin $f] eq $theirs}] }
  proc bak_names {} { return [lsort [glob -nocomplain -directory $::scratch -tails *~*]] }
  proc parts {} { return [lsort [glob -nocomplain -directory $::scratch -tails .*.part]] }
  set BLKB [file join $scratch blk~.sch]
  set TBB  [file join $scratch tb~.sch]

  # the block's file replaced by the other xschem; No for the block, Yes for the bench: the
  # removal that waits for the save (hierarchy_carry_saves: `xschem backup droppable`)
  fresh ; del V1 ; down x1 ; del R1
  set mine [rbin $BLKB]
  set pid [other_xschem $::BLK p1]
  set theirs {} ; catch {set theirs [rbin $BLKB]}
  set r [press {no yes} {quit_xschem}]
  check "J1a inside the edited block with the bench edited above; another xschem, still running, has written the block's autosave file since; Quit, No for the block and Yes for the bench: the bench is saved (its file holds no V1) and the other xschem's file is still there, byte for byte" \
    [list [expr {$theirs ne {} && $theirs ne $mine}] [kinds] [saved_has $::TB V1] [kept $BLKB $theirs] [bak_names] [ended $r]] \
    [list 1 {save:blk.sch save:tb.sch} 0 1 blk~.sch $END1]
  stop_other $pid

  # the same, No for both: the removal on the way up (hierarchy_carry_drops: `xschem backup drop`)
  fresh ; del V1 ; down x1 ; del R1
  set pid [other_xschem $::BLK p1]
  set theirs {} ; catch {set theirs [rbin $BLKB]}
  set r [press {no no} {quit_xschem}]
  check "J1b the same, No for the block and No for the bench: xschem ends, both saved files are as they were, the bench's own autosave file is gone and the other xschem's file is still there, byte for byte" \
    [list [kinds] [saved_has $::TB V1] [saved_has $::BLK R1] [kept $BLKB $theirs] [bak_names] [ended $r]] \
    [list {save:blk.sch save:tb.sch} 1 1 1 blk~.sch $END1]
  stop_other $pid

  # Ctrl-w's road (hierarchy_carry), No for the block and Yes for the bench
  fresh ; del V1 ; down x1 ; del R1
  set pid [other_xschem $::BLK p1]
  set theirs {} ; catch {set theirs [rbin $BLKB]}
  set r [press {no yes} {hierarchy_close close}]
  check "J1e the same at Ctrl-w's road, No for the block and Yes for the bench: the window is on the bench, saved (its file holds no V1), and the other xschem's file is still there, byte for byte" \
    [list [kinds] [at] [xschem get modified] [saved_has $::TB V1] [kept $BLKB $theirs] [bak_names]] \
    [list {save:blk.sch save:tb.sch} {0 tb.sch} 0 0 1 blk~.sch]
  stop_other $pid

  # the other xschem writes the file AFTER Quit has noted it and BEFORE Quit removes it: it
  # is started when the saves of the close are done (a step that can take as long as a
  # question stands on screen)
  fresh ; del V1 ; down x1 ; del R1
  set ::J_pid {} ; set ::J_theirs {}
  proc j_replace {args} {
    set ::J_pid [other_xschem $::BLK p1]
    catch {set ::J_theirs [rbin [file join $::scratch blk~.sch]]}
  }
  trace add execution hierarchy_carry_saves leave j_replace
  set r [press {no yes} {quit_xschem}]
  trace remove execution hierarchy_carry_saves leave j_replace
  check "J1c the block's autosave file is this window's when Quit notes it for removal, and the other xschem writes it before Quit removes it (while the saves are made): the bench is saved and the other xschem's file is still there, byte for byte" \
    [list [expr {$::J_pid ne {}}] [kinds] [saved_has $::TB V1] [kept $BLKB $::J_theirs] [bak_names] [ended $r]] \
    [list 1 {save:blk.sch save:tb.sch} 0 1 blk~.sch $END1]
  stop_other $::J_pid

  # nothing replaced: the removal that waits still removes this window's own file (H4, X1),
  # also when the file was written more than once (each write is a new file put in place)
  fresh ; del V1 ; down x1 ; del R1 ; del p1
  set r [press {no yes} {quit_xschem}]
  check "J1d nobody else wrote it, the block edited twice: No for the block and Yes for the bench: the bench is saved and no autosave file is left" \
    [list [kinds] [saved_has $::TB V1] [saved_has $::BLK R1] [bak_names] [ended $r]] \
    [list {save:blk.sch save:tb.sch} 0 1 {} $END1]

  # the levels above (issue 1980's Limit, cured by issue 1999 and judged by its own suite),
  # read here and not judged: the BENCH's file replaced by the other xschem while this window
  # is one level down
  fresh ; del V1 ; down x1 ; del R1
  set pid [other_xschem $::TB R1]
  set theirs {} ; catch {set theirs [rbin $TBB]}
  set r [press {no no} {quit_xschem}]
  puts "note: J1 the BENCH's autosave file written by another xschem while this window is one level down, Quit, No, No: the other xschem's file kept=[kept $TBB $theirs] files=[bak_names] (since issue 1999 a level above has a note of what its file is: rows N of tests/headless/test_level_file_of_another_session_1999.tcl)"
  stop_other $pid

  if {![file exists /dev/full] || ![file writable /dev/full]} {
    puts "skip: J3a J3b no /dev/full on this machine to stand in for a full disk"
  } else {
    set PART [file join $scratch .tb.sch.[pid].part]
    fresh ; del V1 ; down x1 ; del R1
    set tb0 [rbin $::TB] ; set b0 [baks] ; set ::ALERTS {}
    set ::part_file_full_for_test $PART
    set r [press {no yes} {quit_xschem}]
    check "J3a inside the edited block, No for the block and Yes for the bench above, whose new file cannot be written in full (a full disk): the Quit stops, the save's alert is said once and says the disk is full, the bench's file is byte for byte the last good save, the window is on the bench with its edit and its mark, both autosave files are there (the block's holds its edit), no part file is left, xschem is not ended" \
      [list [kinds] [llength $::ALERTS] [string match {'tb.sch' was NOT saved: the new file could not be written in full.*is full*} [lindex $::ALERTS 0]] \
         [expr {[rbin $::TB] eq $tb0}] [at] [has V1] [xschem get modified] [expr {[baks] eq $b0}] [bak_names] \
         [regexp {name=R1\M} [rbin $BLKB]] [parts] [ended $r]] \
      [list {save:blk.sch save:tb.sch} 1 1 1 {0 tb.sch} 0 1 1 {blk~.sch tb~.sch} 0 {} $END0]
    # the next action: the disk has room again, Quit, Yes
    set ::ALERTS {}
    set r [press {yes} {quit_xschem}]
    check "J3a.2 THE NEXT ACTION, room on the disk again, Quit, Yes for the bench: saved (its file holds no V1), nothing more said, xschem ends, once" \
      [list [kinds] [llength $::ALERTS] [saved_has $::TB V1] [ended $r]] [list {save:tb.sch} 0 0 $END1]

    fresh ; del V1
    set tb0 [rbin $::TB] ; set b0 [baks] ; set ::ALERTS {}
    set ::part_file_full_for_test $PART
    set r [press {yes} {quit_xschem}]
    check "J3b one edited sheet, Yes, a full disk: the alert once, the file as it was, the sheet with its edit, its mark and its autosave file, no part file, xschem not ended" \
      [list [kinds] [llength $::ALERTS] [string match {'tb.sch' was NOT saved: the new file could not be written in full.*} [lindex $::ALERTS 0]] \
         [expr {[rbin $::TB] eq $tb0}] [at] [has V1] [xschem get modified] [expr {[baks] eq $b0}] [parts] [ended $r]] \
      [list {save:tb.sch} 1 1 1 {0 tb.sch} 0 1 1 {} $END0]
    file delete -force $PART
  }

  # a folder that takes no new file, the bench's own file writable: the test before the
  # closing (hierarchy_saves_can_write) lets the Yes through, and the save is made in place
  fresh ; del V1 ; down x1 ; del R1
  set ::ALERTS {}
  file attributes $scratch -permissions 0555
  set r [press {no yes} {quit_xschem}]
  file attributes $scratch -permissions 0755
  check "J3c the folder takes no new file and the bench's file can be written: No for the block, Yes for the bench: not stopped beforehand, the bench is saved in place (its file holds no V1), nothing is said, xschem ends" \
    [list [kinds] [llength $::ALERTS] [saved_has $::TB V1] [saved_has $::BLK R1] [ended $r]] \
    [list {save:blk.sch save:tb.sch} 0 0 1 $END1]
}

if {!$GUI} {
  puts "skip: T1 T2 T3 T4 T5 T6 T7 T7b W3 S1 S2 S3 S4 X1 tabs that are not in front, the real box, an unsaved ASE-L session (no display)"
} else {

# ── T: TABS ─────────────────────────────────────────────────────────────────────
group T {
  proc tabs {} { set o {} ; foreach w [xschem windows] { lappend o [file tail [lindex $w 4]] } ; return [lsort $o] }
  proc front {} { return [xschem get drw_front_win] }
  proc tab_of {file} {
    foreach w [xschem windows] { if {[lindex $w 4] eq $file} { return [lindex $w 0] } }
    return {}
  }
  proc edits_elsewhere {} {
    set o {} ; foreach e [xschem get unsaved_elsewhere] { lappend o [file tail [lindex $e 1]] } ; return [lsort $o]
  }
  set tab0 $::tabbed_interface
  if {!$tab0} { set ::tabbed_interface 1 ; setup_tabbed_interface ; update }
  # the bench in the first tab, clean and in front; `other` edited in a second tab
  fresh
  xschem new_schematic create {} $::OTHER ; update
  del R7 ; update
  xschem new_schematic switch .drw ; update
  set b0 [baks] ; set f0 [front] ; set t0 [tabs]
  set r [press {cancel} {quit_xschem}]
  check "T1 an edited tab that is not in front, Quit, Cancel: it was asked with `Ask Save` (not the box with OK and Cancel), in front while asked; afterwards both tabs are there, the tab Quit was pressed in is in front, the edit and its autosave file are as they were, xschem is not ended" \
    [list [kinds] [lindex [lindex $::ASKED 0] 3] $t0 [tabs] [expr {[front] eq $f0}] [edits_elsewhere] [expr {[baks] eq $b0}] [llength $b0] [lindex $r 1]] \
    [list {save:other.sch} other.sch {other.sch tb.sch} {other.sch tb.sch} 1 other.sch 1 2 0]
  # THE REAL BOX, on screen: read and answered by a poll
  rename ::ask_save ::t_stand_ask_save ; rename ::t_real_ask_save ::ask_save
  set ::t_box {}
  proc t_box_poll {t0} {
    if {[winfo exists .dialog] && [winfo ismapped .dialog]} {
      if {![info exists ::t_sight]} { set ::t_sight 1 ; after 150 [list t_box_poll $t0] ; return }
      unset ::t_sight
      set inview [expr {[winfo viewable .dialog] && [winfo rootx .dialog] >= 0 && [winfo rooty .dialog] >= 0
        && [winfo rootx .dialog] + [winfo width .dialog] <= [winfo screenwidth .]
        && [winfo rooty .dialog] + [winfo height .dialog] <= [winfo screenheight .] ? 1 : 0}]
      set btns {} ; foreach b {b1 b2 b3} { catch {lappend btns [.dialog.f1.$b cget -text]} }
      set ::t_box [list [wm title .dialog] $btns $inview [file tail [xschem get schname]] \
        [regexp {"other.sch" has unsaved changes} [.dialog.l1 cget -text]]]
      catch {.dialog.f1.b2 invoke}
      return
    }
    if {[winfo exists .dialog] && [clock milliseconds] - $t0 > 6000} {
      ## a box that is there and was never mapped: nobody could answer it
      set ::t_box UNSEEN
      catch {destroy .dialog}
      return
    }
    if {[clock milliseconds] - $t0 < 15000} { after 60 [list t_box_poll $t0] }
  }
  after 60 [list t_box_poll [clock milliseconds]]
  set r [press {} {quit_xschem}]
  check "T3 the real box for an edited tab that is not in front: title `Ask Save`, buttons Yes, Cancel, No, whole on the screen, the edited tab in front behind it, the cell named; Cancel: both tabs, the pressed one in front, the autosave file as it was, xschem not ended" \
    [list $::t_box [tabs] [expr {[front] eq $f0}] [expr {[baks] eq $b0}] [lindex $r 1]] \
    [list {{Ask Save} {Yes Cancel No} 1 other.sch 1} {other.sch tb.sch} 1 1 0]
  rename ::ask_save ::t_real_ask_save ; rename ::t_stand_ask_save ::ask_save
  # a third tab, edited too; the pressed tab's own sheet edited as well
  xschem new_schematic create {} $::THIRD ; update
  del R8 ; update
  xschem new_schematic switch .drw ; update
  del V1 ; update
  set b0 [baks] ; set t0 [tabs]
  set r [press {no no cancel} {quit_xschem}]
  check "T2 three tabs, all edited, Quit from the first: No, No, Cancel: each asked once with `Ask Save`, the pressed tab first; all three tabs, their edits and their three autosave files are as they were, the pressed tab is in front, xschem is not ended" \
    [list [kinds] $t0 [tabs] [expr {[front] eq $f0}] [xschem get modified] [has V1] [edits_elsewhere] [expr {[baks] eq $b0}] [llength $b0] [lindex $r 1]] \
    [list {save:tb.sch save:other.sch save:third.sch} {other.sch tb.sch third.sch} {other.sch tb.sch third.sch} 1 1 0 {other.sch third.sch} 1 6 0]
  # Yes for a tab behind saves it at once; a later Cancel keeps the save and closes nothing
  set r [press {no yes cancel} {quit_xschem}]
  check "T4 the same three, No for the pressed tab, Yes for the second, Cancel for the third: the second is saved at once (its file holds no R7, its autosave file is gone); the pressed tab and the third keep their edits and their autosave files, every tab is there, xschem is not ended" \
    [list [kinds] [saved_has $::OTHER R7] [xschem get modified] [has V1] [edits_elsewhere] [lsort [glob -nocomplain -directory $::scratch -tails *~*]] [tabs] [lindex $r 1]] \
    [list {save:tb.sch save:other.sch save:third.sch} 0 1 0 third.sch {tb~.sch third~.sch} {other.sch tb.sch third.sch} 0]
  set r [press {no no} {quit_xschem}]
  check "T5 No for both edited tabs that are left: each asked once, xschem ends, once, their files keep V1 and R8 and no autosave file is left" \
    [list [kinds] [lindex $r 1] [saved_has $::TB V1] [saved_has $::THIRD R8] [baks]] [list {save:tb.sch save:third.sch} 1 1 1 {}]
  # THE SECOND TAB IN FRONT, THE EDIT IN THE FIRST (the join with the items that close a tab)
  fresh ; del V1 ; update
  xschem new_schematic create {} $::OTHER ; update
  set pressed [xschem get current_win_path]
  set b0 [baks] ; set t0 [tabs] ; set f1 [front]
  set r [press {cancel} {quit_xschem}]
  check "T7 Quit pressed with the second tab in front and an edit in the first: `Ask Save` for the first, in front while asked; Cancel: both tabs are there, the second is in front and current again, the first keeps its edit and its autosave file, xschem is not ended" \
    [list [kinds] [lindex [lindex $::ASKED 0] 3] $t0 [tabs] [expr {[front] eq $f1}] [expr {[xschem get current_win_path] eq $pressed}] \
       [edits_elsewhere] [expr {[baks] eq $b0}] [llength $b0] [lindex $r 1]] \
    [list {save:tb.sch} tb.sch {other.sch tb.sch} {other.sch tb.sch} 1 1 tb.sch 1 2 0]
  # THE SAME FROM THE TAB Alt-2 MADE (issue 1981): the bench edited, down into the block,
  # Alt-2 as the key sends it: the block's symbol comes in a new tab, in front. Quit there.
  fresh ; del V1 ; update
  down x1 ; update
  xschem callback .drw 2 400 300 50 0 0 8 ; update
  set pressed [xschem get current_win_path] ; set shown [at]
  set b0 [baks] ; set n0 [llength [xschem windows]] ; set f1 [front]
  set r [press {cancel} {quit_xschem}]
  set got [list [expr {$pressed ne {.drw}}] $shown [kinds] [lindex [lindex $::ASKED 0] 2] [lindex [lindex $::ASKED 0] 3] \
    $n0 [llength [xschem windows]] [expr {[front] eq $f1}] [expr {[xschem get current_win_path] eq $pressed}] \
    [at] [expr {[baks] eq $b0}] [llength $b0] [lindex $r 1]]
  xschem new_schematic switch .drw ; update
  lappend got [at]
  check "T7b Quit pressed in the tab Alt-2 made (the block's symbol, in front) with the bench edited in the first tab, which is one level down: `Ask Save` for the bench, asked with the first tab in front where it stands, in the block; Cancel: both tabs are there, Alt-2's tab is in front and current again on the symbol, the first tab is in the block still, the bench's autosave file is as it was, xschem is not ended" \
    $got [list 1 {0 blk.sym} {save:tb.sch} 1 blk.sch 2 2 1 1 {0 blk.sym} 1 2 0 {1 blk.sch}]
  xschem go_back 0 ; update
  set got2 [list [at] [has V1] [xschem get modified]]
  check "T7c THE NEXT ACTION in the first tab, the way up: the bench with its edit and its mark" $got2 [list {0 tb.sch} 0 1]
  # W3: THE SHEET ANSWERED No IS IN ANOTHER TAB THAN THE SAVE THAT CANNOT HAPPEN
  fresh ; del R1 ; update
  set TB2 [file join $::scratch tb2.sch]
  wfile $TB2 $::TBTEXT
  xschem new_schematic create {} $TB2 ; update
  del V1 ; down x1
  set tab2 [xschem get current_win_path] ; set at2 [at]
  xschem new_schematic switch .drw ; update
  file attributes $TB2 -permissions 0444
  set b0 [baks] ; set ::ALERTS {} ; set f0b [front]
  set r [press {no yes} {quit_xschem}]
  set got [list [kinds] [llength $::ALERTS] [string match {'tb2.sch' was NOT saved*} [lindex $::ALERTS 0]] \
    [expr {[front] eq $f0b}] [xschem get modified] [has R1] [expr {[baks] eq $b0}] [llength $b0] [lindex $r 1]]
  xschem new_schematic switch $tab2 ; update
  lappend got [expr {[at] eq $at2}] [at]
  xschem new_schematic switch .drw ; update
  file attributes $TB2 -permissions 0644
  check "W3 two tabs: No for the pressed tab's sheet; the other tab is down in a block, Yes for its bench above, whose file cannot be written: Quit stops with the save's sentence before anything is dropped: the pressed tab is in front with its edit, its mark and its autosave file, the other tab is in its block still, both autosave files are as they were, xschem is not ended" \
    $got [list {save:tb.sch save:tb2.sch} 1 1 1 1 0 1 4 0 1 {1 blk.sch}]
  one_window ; file delete -force $TB2

  # A SEPARATE WINDOW THAT IS MINIMIZED (the tabbed interface off): its question comes up all
  # the same, and after Cancel the window is minimized as it was
  fresh
  set ::tabbed_interface 0 ; setup_tabbed_interface ; update
  xschem new_schematic create_window {} $::OTHER ; update
  set k [xschem get current_win_path] ; set ktop [winfo toplevel $k]
  del R7 ; update
  xschem new_schematic switch .drw ; update
  wm iconify $ktop ; update
  set t1 [clock milliseconds]
  while {[wm state $ktop] ne {iconic} && [clock milliseconds] - $t1 < 5000} { after 40 ; update }
  set st0 [wm state $ktop] ; set b0 [baks]
  rename ::ask_save ::t_stand_ask_save ; rename ::t_real_ask_save ::ask_save
  set ::t_box {}
  after 60 [list t_box_poll [clock milliseconds]]
  set r [press {} {quit_xschem}]
  rename ::ask_save ::t_real_ask_save ; rename ::t_stand_ask_save ::ask_save
  catch {xschem new_schematic switch .drw} ; catch {xschem set semaphore 0}
  set t1 [clock milliseconds]
  while {[wm state $ktop] ne {iconic} && [clock milliseconds] - $t1 < 5000} { after 40 ; update }
  check "T6 the tabbed interface off, a second window with an edit, minimized, Quit pressed in the main window: its `Ask Save` comes up whole on the screen (a box of a minimized window is never shown); Cancel: the window is there, minimized as it was, with its edit and its autosave file, xschem is not ended" \
    [list $st0 [lrange $::t_box 0 2] [winfo exists $ktop] [wm state $ktop] [edits_elsewhere] [expr {[baks] eq $b0}] [lindex $r 1]] \
    [list iconic {{Ask Save} {Yes Cancel No} 1} 1 iconic other.sch 1 0]
  set ::tabbed_interface 1 ; setup_tabbed_interface ; update
  one_window
  if {!$tab0} { set ::tabbed_interface 0 ; setup_tabbed_interface ; update }
}

# ── S: AN UNSAVED ASE-L SESSION ─────────────────────────────────────────────────
group S {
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
  set tops {}
  foreach view {ngspice_state1 ngspice_state2} {
    library_new_view glib bench $view $view
    set key [ase::session_key glib bench $view]
    ase::session_open $key [file normalize [xschem cellview_path glib/bench $view]]
    ase::open_state glib bench $view
    update
    set st [ase::session_state $key]
    dict set st rundir [file join $scratch run_$view] ; dict set st analyses {{type op enabled 1}}
    ase::session_update $key $st
    lappend tops [ase::ui::window_for $key]
    lappend keys $key
  }
  lassign $keys k1 k2 ; lassign $tops top1 top2
  # the `Save State?` box, read and answered by a poll: its words, then the next answer
  set ::t_words {}
  proc t_state_poll {t0} {
    foreach t $::t_tops {
      set a $t.askclose
      if {[winfo exists $a] && [winfo ismapped $a]} {
        if {![info exists ::t_sight]} { set ::t_sight 1 ; after 150 [list t_state_poll $t0] ; return }
        unset ::t_sight
        lappend ::t_words [string map [list \n { }] [$a.msg cget -text]]
        set b [t_next] ; if {$b eq {}} { set b cancel }
        catch {$a.btns.$b invoke}
      }
    }
    if {[clock milliseconds] - $t0 < 15000 && [llength $::ANSWERS]} { after 60 [list t_state_poll $t0] }
  }
  set ::t_tops $tops
  proc gbaks {} {
    set d [file dirname $::GB] ; set out {}
    foreach f [lsort [glob -nocomplain -directory $d -tails *~*]] { lappend out $f [file size [file join $d $f]] }
    return $out
  }
  set ::GB $GB
  del V1 ; update
  set b0 [gbaks]
  set ::t_words {}
  set ::ASKED {} ; set ::EXITS 0 ; set ::ANSWERS {no cancel}
  after 60 [list t_state_poll [clock milliseconds]]
  catch {quit_xschem} ; update
  set ::ANSWERS {}
  check "S1 an edited sheet and two unsaved sessions, Quit, No at the sheet's question, Cancel at the first `Save State?`: the sheet was asked first; its autosave file is as it was, the sheet keeps its edit and its mark, both session windows are open and unsaved, xschem is not ended" \
    [list [kinds] [llength $::t_words] [expr {[gbaks] eq $b0}] [llength $b0] [has V1] [xschem get modified] \
       [winfo exists $top1] [winfo exists $top2] [ase::session_dirty $k1] [ase::session_dirty $k2] $::EXITS] \
    [list {save:bench.sch} 1 1 2 0 1 1 1 1 1 0]
  xschem undo ; xschem set_modify 0 ; update
  set ::t_words {}
  set ::ASKED {} ; set ::EXITS 0 ; set ::ANSWERS {no cancel}
  after 60 [list t_state_poll [clock milliseconds]]
  catch {quit_xschem} ; update
  set ::ANSWERS {}
  set w1 [lindex $::t_words 0] ; set w2 [lindex $::t_words 1]
  check "S2 two unsaved sessions on one cell, Quit, No then Cancel: one `Save State?` for each, and the two read apart: each names its state, the cell and its session window; both windows stay open and unsaved, xschem is not ended" \
    [list [llength $::t_words] [expr {$w1 ne $w2}] \
       [regexp {“ngspice_state1” of “bench” \(ASE-L window [0-9]+\) has unsaved changes\. +Save changes before closing\?} $w1] \
       [regexp {“ngspice_state2” of “bench” \(ASE-L window [0-9]+\) has unsaved changes\. +Save changes before closing\?} $w2] \
       [winfo exists $top1] [winfo exists $top2] [ase::session_dirty $k1] [ase::session_dirty $k2] $::EXITS] \
    [list 2 1 1 1 1 1 1 1 0]
  set ::t_words {} ; set ::ANSWERS {cancel}
  after 60 [list t_state_poll [clock milliseconds]]
  catch {ase::ui::close_request $k2} ; update
  set ::ANSWERS {}
  check "S3 the session window's own close asks with the same words, naming its state" \
    [list [llength $::t_words] [regexp {“ngspice_state2” of “bench” \(ASE-L window [0-9]+\)} [lindex $::t_words 0]] [winfo exists $top2]] {1 1 1}
  # S4 (the second pass): AN EDIT MADE WHILE Quit's FORM `Save State` IS UP. The form holds
  # no grab: the user clicks another tab, clean until then, deletes a device, comes back and
  # presses OK. That sheet had no answer: it is asked about before anything closes.
  catch {ase::ui::close $k2} ; update
  xschem new_schematic create {} $::OTHER ; update
  set tab2 [xschem get current_win_path]
  xschem new_schematic switch .drw ; update
  set ::s4 {} ; set ::s4edited 0
  proc t_s4_poll {t0} {
    global top1 k1 tab2
    foreach b [list $top1.askclose $top1.saveas $top1.confirm] {
      if {![winfo exists $b] || ![winfo ismapped $b]} continue
      if {![info exists ::t_sight] || $::t_sight ne $b} { set ::t_sight $b ; after 200 [list t_s4_poll $t0] ; return }
      unset ::t_sight
      switch -glob -- $b {
        *.askclose { lappend ::s4 state? ; $b.btns.yes invoke }
        *.saveas {
          if {!$::s4edited} {
            set ::s4edited 1
            lappend ::s4 "form:grab=[grab current]"
            xschem new_schematic switch $tab2 ; update
            del R7 ; update
            xschem new_schematic switch .drw ; update
          }
          lappend ::s4 ok ; ase::ui::save_state_ok $k1
        }
        *.confirm { lappend ::s4 confirm ; $b.btns.proceed invoke }
      }
      break
    }
    if {[clock milliseconds] - $t0 < 25000 && !$::s4done} { after 80 [list t_s4_poll $t0] }
  }
  set ::s4done 0 ; set ::ASKED {} ; set ::EXITS 0 ; set ::ANSWERS {cancel}
  set d0 [ase::session_dirty $k1]
  after 80 [list t_s4_poll [clock milliseconds]]
  catch {quit_xschem} ; update
  set ::s4done 1 ; set ::ANSWERS {}
  set tabsnow {} ; foreach w [xschem windows] { lappend tabsnow [file tail [lindex $w 4]] }
  set else4 {} ; foreach e [xschem get unsaved_elsewhere] { lappend else4 [file tail [lindex $e 1]] }
  check "S4 a clean second tab and an unsaved session, Quit, Yes at `Save State?`; while its form `Save State` is up (no grab) the other tab is edited, then OK in the form: the state is saved, and the sheet edited meanwhile is asked about with `Ask Save` before anything closes; Cancel: both tabs are there, the edit is kept, xschem is not ended" \
    [list $d0 [lindex $::s4 0] [lindex $::s4 1] [kinds] [lsort $tabsnow] $else4 [ase::session_dirty $k1] $::EXITS] \
    [list 1 state? form:grab= {save:other.sch} {bench.sch other.sch} other.sch 0 0]
  catch {ase::ui::close $k1} ; catch {ase::ui::close $k2} ; update
  one_window
}

# ── X: A REAL END ───────────────────────────────────────────────────────────────
group X {
  set cd [file join $scratch child]
  file delete -force $cd ; file mkdir $cd ; file mkdir [file join $cd sim]
  file copy [file join $scratch blk.sym] [file join $cd blk.sym]
  wfile [file join $cd blk.sch] $BLKTEXT ; wfile [file join $cd tb.sch] $TBTEXT
  wfile [file join $cd other.sch] $OTHERTEXT ; wfile [file join $cd third.sch] $THIRDTEXT
  set f [open [file join $cd library.defs] w]
  puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
  puts $f "DEFINE colib $cd"
  close $f
  set CHILD {
    set d {@DIR@}
    set ::autosave_backup 1 ; set no_recent_files 1
    set ::XSCHEM_LIBRARY_DEFS [file join $d library.defs] ; set ::library_registry_defs_only 1
    set ::XSCHEM_LIBRARY_PATH {} ; set ::netlist_dir [file join $d sim] ; set ::descend_readonly 0
    proc note {name text} { set f [open [file join $::d $name] w] ; puts $f $text ; close $f }
    proc idx {nm} {
      set n [xschem get instances]
      for {set i 0} {$i < $n} {incr i} {
        if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
      }
      return -1
    }
    proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
    # the answers of this user, in the order Quit asks: Yes, No, Yes, No
    set ::ANS {yes no yes no} ; set ::ASKED {}
    rename ::ask_save ::real_ask_save
    proc ::ask_save {args} {
      set cell {} ; regexp {"([^"]*)"} [lindex $args 0] -> cell
      set a [lindex $::ANS 0] ; set ::ANS [lrange $::ANS 1 end]
      lappend ::ASKED $cell:$a
      note asked.txt $::ASKED
      return $a
    }
    if {[catch {
      xschem load [file join $d tb.sch] ; xschem unselect_all
      del V1
      xschem select instance [idx x1] ; xschem descend ; xschem unselect_all
      del R1
      xschem new_schematic create {} [file join $d other.sch] ; update ; del R7
      xschem new_schematic create {} [file join $d third.sch] ; update ; del R8
      xschem new_schematic switch .drw ; update
      note before.txt [lsort [glob -nocomplain -directory $d -tails *~*]]
      quit_xschem
      note stillhere.txt "File > Quit Xschem came back: $::ANS"
    } e]} { note raised.txt $e }
    exit 7
  }
  set cs [file join $cd child.tcl]
  wfile $cs [string map [list @DIR@ $cd] $CHILD]
  set rc [catch {exec timeout 90 [info nameofexecutable] --pipe -q --nolog --script $cs \
                   < /dev/null > [file join $cd out.txt] 2>@1} r]
  proc cread {name} { if {![file exists [file join $::cd $name]]} { return NOFILE } ; return [string trim [rbin [file join $::cd $name]]] }
  if {$rc} { puts "note: the second xschem said: [string range [cread out.txt] 0 600] ; exec: [string range $r 0 200]" }
  check "X1 a second xschem, three tabs: inside the edited block with the bench edited above, and two more edited tabs; File > Quit Xschem answered Yes (block), No (bench), Yes (second tab), No (third tab): it ends by itself with status 0, and on disk afterwards the block and the second tab's sheet are saved, the bench and the third tab's sheet are as they were, and no autosave file is left" \
    [list $rc [cread stillhere.txt] [cread raised.txt] [cread asked.txt] [cread before.txt] \
       [saved_has [file join $cd blk.sch] R1] [saved_has [file join $cd tb.sch] V1] \
       [saved_has [file join $cd other.sch] R7] [saved_has [file join $cd third.sch] R8] \
       [lsort [glob -nocomplain -directory $cd -tails *~*]]] \
    [list 0 NOFILE NOFILE {blk.sch:yes tb.sch:no other.sch:yes third.sch:no} {blk~.sch other~.sch tb~.sch third~.sch} 0 1 0 1 {}]
}
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
rename ::exit {} ; rename ::t_real_exit ::exit
t_finish
