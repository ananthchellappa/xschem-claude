# test_two_spellings_one_file_2041.tcl -- issue 2041: one xschem, the same bench in two tabs
# under TWO SPELLINGS OF ITS PATH (once by its own path, once through a linked folder). Whose
# an autosave file is, is asked of the file itself and not of the path as it is spelled, so
# the two tabs do what two tabs on one spelling do.
#
# The user's answer of 8 December 2026: "Tell the two spellings as one file, by the file itself
# and not by its path, so that nothing is asked there, as with one spelling". (With issue 2040
# of the same day a tab keeps its own bench, so what one spelling does has changed: rows L1 and
# L2 hold the two spellings to the SAME answers, whatever they are.)
#
#   L1  tab 2, through the link, edits the bench and SAVES it: tab 1 is told that a tab of this
#       xschem removed the file (the sentence does not say "this xschem did not remove it").
#   L2  ...and every answer is the one a single spelling gives.
#   L3  tab 2, through the link, edits the bench: tab 1's way up speaks of another tab, and its
#       next way down is refused in the words about the other tab, not about another session.
#   L4  the offer of an earlier session's file is not made in tab 2 for a file tab 1 holds.
#   L5  a file that is not there yet: saved through the link (the file gone), then edited
#       again there (the file made anew): tab 1 is told that a tab wrote it.
#   L6  a path that ends in a link (a link to the cell itself): its autosave file is another
#       file, the two tabs do not meet, and tab 1's way up reads its own file with nothing said.
#
# Rows read the sheet, the level and the FILES beside the cells from disk. Two tabs need a
# display: this suite runs on the display arm.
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

set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
if {!$GUI} {
  puts "skip: L1 L2 L3 L3b L4 L5 L6 -- a second tab needs a display; this suite runs on the display arm"
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: SKIP (no X)"
  flush stdout
  exit 0
}

set ::autosave_backup 1
set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch one_file_2041]
# the cells are in `real`; `lnk` is a symbolic link to that folder: a second spelling of every path
set real [file join $scratch real]
file mkdir $real
set lnk [file join $scratch lnk]
file link -symbolic $lnk $real
catch {test_sim_registry_isolate}

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }

# THE FIXTURE, in the scratch folder: tb (V1, R1, x1 of blk), blk (R1, x2 of leaf), leaf (R9).
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append t "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append t "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append t "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append t "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
wfile [file join $real blk.sym] $t
wfile [file join $real leaf.sym] $t
set LEAFTEXT "$head
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R9 value=9k}"
set BLKTEXT "$head
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}
C {colib/leaf.sym} 400 0 0 0 {name=x2}"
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
puts $f "DEFINE colib $real"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir
set ::descend_readonly 0
set TB   [file join $real tb.sch]
set BLK  [file join $real blk.sch]
set LEAF [file join $real leaf.sch]
set TBB  [file join $real tb~.sch]
set TB2  [file join $lnk tb.sch]  ;# the bench under its second spelling
set LTB  [file join $real lnk_tb.sch] ;# a path that ends in a link: a link to the cell itself

proc at {} { list [xschem get currsch] [file tail [xschem get schname]] }
proc idx {nm} {
  set n [xschem get instances]
  for {set i 0} {$i < $n} {incr i} {
    if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
  }
  return -1
}
proc has {nm} { expr {[idx $nm] >= 0} }
proc saved_has {file nm} { return [regexp "name=$nm\\M" [rbin $file]] }
proc bak_names {} { return [lsort [glob -nocomplain -directory $::real -tails *~*]] }
proc kept {f theirs} { return [expr {$theirs ne {} && [file exists $f] && [rbin $f] eq $theirs}] }
proc one_window {} {
  foreach w [xschem windows] {
    set p [lindex $w 0]
    if {$p eq {.drw}} continue
    catch {xschem new_schematic switch $p {} 0}
    # up to its top sheet first: a tab inside a block holds the marks of the sheets above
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
  foreach f [glob -nocomplain -directory $::real *~*] { file delete -force $f }
  foreach f [glob -nocomplain -directory $::real .*.part] { file delete -force $f }
  catch {file delete $::LTB}
  wfile $::TB $::TBTEXT ; wfile $::BLK $::BLKTEXT ; wfile $::LEAF $::LEAFTEXT
  foreach f [list $::TB $::BLK $::LEAF] { file mtime $f [expr {[clock seconds] - 100}] }
  set ::autosave_backup 1
  set ::descend_readonly 0
  set ::way_up_file {} ; set ::way_up_file_msg {} ; set ::way_up_file_brief {}
  set ::descend_refused_brief {}
  xschem load $::TB
  xschem unselect_all
  return [at]
}
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc down {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem descend ; xschem unselect_all ; return [at] }

# THE STAND-INS that record: `Ask Save`, the editor's older box, the alert and the end of
# xschem. Each question takes the next of ::ANSWERS; with none left: Cancel.
set ::ASKED {} ; set ::ANSWERS {} ; set ::EXITS 0 ; set ::ALERTS {}
proc t_next {} {
  if {![llength $::ANSWERS]} { return {} }
  set a [lindex $::ANSWERS 0] ; set ::ANSWERS [lrange $::ANSWERS 1 end]
  return $a
}
rename ::ask_save ::t_real_ask_save
proc ::ask_save {{ask {save file?}} {cancel 1}} {
  set cell {} ; regexp {"([^"]*)"} $ask -> cell
  lappend ::ASKED save:$cell
  set a [t_next]
  return [expr {$a eq {cancel} ? {} : $a}]
}
if {[llength [info commands ::tk_messageBox]]} { rename ::tk_messageBox ::t_real_box }
proc ::tk_messageBox {args} {
  set m {} ; catch { set m [dict get $args -message] }
  set t {} ; catch { set t [dict get $args -title] }
  lappend ::ASKED box:[expr {$t ne {} ? $t : [lindex [split $m :] 0]}]
  set a [t_next]
  return [expr {$a eq {no} || $a eq {yes} || $a eq {ok} ? {ok} : {cancel}}]
}
rename ::exit ::t_real_exit
proc ::exit {args} { incr ::EXITS ; return }
if {[llength [info commands ::alert_]]} { rename ::alert_ ::t_real_alert }
proc ::alert_ {args} { lappend ::ALERTS [string map [list \n { }] [lindex $args 0]] ; return 1 }
proc press {answers script} {
  set ::ASKED {} ; set ::ANSWERS $answers ; set ::EXITS 0 ; set ::ALERTS {}
  if {[catch {uplevel #0 $script} r]} { return "RAISED:$r" }
  catch {update}
  set ::ANSWERS {}
  return [list $::ASKED $::EXITS]
}
# the bench opened in a second tab (the box `Already open` answered OK); the tab's path
proc tab2 {file} {
  set ::ANSWERS {ok ok ok}
  xschem new_schematic create {} $file ; update
  set ::ANSWERS {}
  return [xschem get current_win_path]
}
proc back1 {} { xschem new_schematic switch .drw ; update }
# what the way up said: kept or lost, and whether the sentence speaks of a tab of this xschem
# (1) or of another session (2); 0 when it speaks of neither
proc said {} {
  set m {} ; catch {set m $::way_up_file_msg}
  set w {} ; catch {set w $::way_up_file}
  set who 0
  if {[string match {*another tab or window of this xschem*} $m]} { set who 1 }
  if {[string match {*another xschem session*} $m]} { set who 2 }
  return [list $w $who]
}
# tab 1 deletes V1 on the bench (opened by its own path) and goes down; tab 2 opens the bench
# by `file` (the second spelling, or the same one) and deletes R1. Leaves ::MINE, ::THEIRS, ::TAB2.
proc two_tabs {file} {
  fresh ; del V1 ; down x1 ; update
  set ::MINE [rbin $::TBB]
  set ::TAB2 [tab2 $file]
  set ::NAME2 [xschem get schname]
  del R1 ; update
  set ::THEIRS {} ; catch {set ::THEIRS [rbin $::TBB]}
  return [expr {$::TAB2 ne {.drw} && $::THEIRS ne {} && $::THEIRS ne $::MINE}]
}
# what tab 1 does after tab 2 (on `file`) saved the bench: what it counts from inside its
# block, what Quit asks, and what its way up shows and says
proc after_the_save {file} {
  set two [two_tabs $file]
  xschem save ; update
  back1
  set r [press {cancel} {quit_xschem}]
  set in [list [xschem get hierarchy_modified] [xschem get unsaved_levels] [lindex $r 0]]
  xschem go_back 1 ; update
  set got [list $two [saved_has $::TB V1] [saved_has $::TB R1] [bak_names] $in [at] [has V1] [has R1] [xschem get modified] [said]]
  xschem set_modify 0
  one_window
  return $got
}

set tab0 $::tabbed_interface
if {!$tab0} { set ::tabbed_interface 1 ; setup_tabbed_interface ; update }

if {[catch {

group L {
  set two [after_the_save $::TB2]
  set spelled [expr {$::NAME2 eq $::TB2 && $::TB2 ne $::TB}]
  check "L1 one xschem; tab 1 deleted V1 on the bench and went down; tab 2 opened the SAME bench through a linked folder, deleted R1 and saved (the cell: V1 there, R1 gone; no autosave file left): tab 1 counts its bench, Quit asks about it, its way up shows its own bench (V1 gone, R1 there) with its mark, and the sentence says that another tab of THIS xschem removed the file" \
    [list $spelled $two] [list 1 [list 1 1 0 {} {1 0 save:tb.sch} {0 tb.sch} 0 1 1 {kept 1}]]
  set one [after_the_save $::TB]
  check "L2 ...and each of those answers is the one the same road gives with ONE spelling of the path" \
    [list [expr {$::NAME2 eq $::TB}] [expr {$one eq $two}]] [list 1 1]

  set two [two_tabs $::TB2]
  set drop [file tail [xschem backup droppable]]
  back1
  xschem go_back 1 ; update
  check "L3 tab 2, through the link, deleted R1 on the bench (not saved): the file it wrote is its own to drop, tab 1's way up shows its own bench (V1 gone, R1 there), the file is as tab 2 wrote it, and the sentence speaks of another tab of this xschem, not of another session" \
    [list $two $drop [at] [has V1] [has R1] [xschem get modified] [kept $::TBB $::THEIRS] [said]] \
    [list 1 tb~.sch {0 tb.sch} 0 1 1 1 {kept 1}]
  set a [down x1]
  check "L3b ...and the next way down from there is refused in the words about the other tab" \
    [list $a $::descend_refused_brief [kept $::TBB $::THEIRS]] \
    [list {0 tb.sch} {Not going down: save in the other tab and Reload here, or close it and Save here.} 1]
  xschem set_modify 0
  one_window

  fresh ; del V1 ; down x1 ; update
  set mine [rbin $::TBB]
  set t2 [tab2 $::TB2]
  set ::ASKED {}
  set m {} ; catch {set m [xschem backup mine]}
  set r [xschem_recover_backup $::TB2]
  check "L4 tab 2 opened the bench through the link while tab 1 holds it above its block: the autosave file is told as one a tab of this xschem holds, the offer of an earlier session's file is not made for it (nothing asked), and the file is as tab 1 left it" \
    [list [expr {$t2 ne {.drw}}] $m $r $::ASKED [kept $::TBB $mine]] [list 1 1 0 {} 1]
  xschem set_modify 0
  one_window

  set two [two_tabs $::TB2]
  xschem save ; update
  set gone [bak_names]
  del V1 ; update
  set again [bak_names]
  back1
  xschem go_back 1 ; update
  check "L5 a file that is not there yet: tab 2, through the link, saved the bench (the autosave file gone) and then edited it again (the file made anew): tab 1's way up shows its own bench (V1 gone, R1 there) and the sentence speaks of another tab of this xschem" \
    [list $two $gone $again [at] [has V1] [has R1] [xschem get modified] [said]] \
    [list 1 {} tb~.sch {0 tb.sch} 0 1 1 {kept 1}]
  xschem set_modify 0
  one_window

  fresh ; del V1 ; down x1 ; update
  set mine [rbin $::TBB]
  file link -symbolic $::LTB tb.sch
  set t2 [tab2 $::LTB]
  del R1 ; update
  set baks [bak_names]
  back1
  xschem go_back 1 ; update
  check "L6 a path that ends in a link (a link to the cell itself, opened in tab 2 and edited there): its autosave file is another file, tab 1's file is as tab 1 left it, and tab 1's way up reads it (V1 gone, R1 there, its mark) with nothing said" \
    [list [expr {$t2 ne {.drw}}] $baks [kept $::TBB $mine] [at] [has V1] [has R1] [xschem get modified] [lindex [said] 0]] \
    [list 1 {lnk_tb~.sch tb~.sch} 1 {0 tb.sch} 0 1 1 {}]
  xschem set_modify 0
  one_window
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
catch {fresh}
catch {xschem set_modify 0}
if {!$tab0} { set ::tabbed_interface 0 ; setup_tabbed_interface ; update }
rename ::exit {} ; rename ::t_real_exit ::exit
t_finish
