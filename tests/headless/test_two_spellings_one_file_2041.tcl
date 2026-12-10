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
  puts "skip: L1 L2 L3 L3b L4 L5 L6 B2101-S1 B2101-S1b B2101-S2 B2101-S3 B2101-S4 B2101-S5 B2101-S6 B2101-S7 -- a second tab needs a display; this suite runs on the display arm"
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
# issue 2101: tab 1 deletes V1 on the bench (opened by its own path) and STAYS on it; tab 2
# opens the bench by `file` and deletes R1. Leaves tab 2 in front. 1 when both hold an edit.
proc two_tabs_up {file} {
  fresh ; del V1 ; update
  set t [tab2 $file]
  del R1 ; update
  return [expr {$t ne {.drw} && [xschem get modified] && [file exists $::TBB]}]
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

# ISSUE 2101 (item B of the eleventh round; the card `two-spellings-of-one-bench-are-not-known-
# to-the-silent-close-and-the-new-words`, answered `build`): THE THREE PLACES THAT ASK WHETHER
# ANOTHER TAB HOLDS THE SHEET WITH EDITS OF ITS OWN (sheet_edits_held_elsewhere(), src/save.c)
# KNOW THE TWO SPELLINGS AS ONE FILE. They compared the two paths as spelled: the silent
# close of a block's tab asked about the bench (carried_levels_release()), the close of a
# block's tab with the block edited asked about it too (carried_level()), and the way down
# from a tab beside the other tab's file fell back to `File > Save first` (carry_check()).
# Each row drives the road twice, the second tab once through the linked folder and once by
# the bench's own path, and holds the two to the same answers.
#
# a block's tab that only CARRIES the bench: tab 1 holds the bench by its own path with an
# edit (V1 deleted); the bench is opened in a second tab by `file`, takes tab 1's edits from
# the autosave file as a door gives them, and goes down into x1. Leaves that tab in front.
proc carried_tab {file} {
  fresh ; del V1 ; update
  set t [tab2 $file]
  set name [xschem get schname]
  xschem load_backup $file ; update
  set took [list [has V1] [xschem get modified]]
  set a [down x1] ; update
  return [list $t $name $took $a]
}
group B2101 {
  set BRIEF_FILE {Not going down: File > Save first (autosave file not writable).}
  set BRIEF_TAB  {Not going down: save in the other tab and Reload here, or close it and Save here.}
  foreach {tag file} [list two $::TB2 one $::TB] {
    # S1: Ctrl-w in the block's tab, nothing edited there
    lassign [carried_tab $file] t name took a
    set f0 [rbin $::TBB]
    set n1 [xschem get ntabs]
    set r [press {cancel} {close_schematic_window}]
    set s1($tag) [list [expr {$t ne {.drw}}] [expr {$name eq $file}] $took $a [lindex $r 0] [expr {$n1 - [xschem get ntabs]}] \
                       [xschem get current_win_path] [at] [has V1] [xschem get modified] [kept $::TBB $f0]]
    xschem set_modify 0
    one_window
    # S2: the block edited in that tab, then Ctrl-w (No at the block's question, Cancel at any other)
    lassign [carried_tab $file] t name took a
    set f0 [rbin $::TBB]
    del R1 ; update
    set lvl 0 ; catch {set lvl [hierarchy_level_carried close 0]}
    set n1 [xschem get ntabs]
    set r [press {no cancel} {close_schematic_window}]
    set s2($tag) [list $a $lvl [lindex $r 0] [expr {$n1 - [xschem get ntabs]}] [kept $::TBB $f0]]
    xschem set_modify 0
    one_window
    # S3: a second tab that edits the bench itself; the autosave file read-only; its way down
    set two [two_tabs_up $file]
    file attributes $::TBB -permissions 0444
    if {[file writable $::TBB]} {
      set s3($tag) privileged
    } else {
      set f0 [rbin $::TBB]
      set ::descend_refused_brief {} ; set ::descend_refused_msg {}
      set a [down x1]
      set s3($tag) [list $two $a [xschem get descend_error] $::descend_refused_brief \
                         [string match {*another tab or window of this session*} $::descend_refused_msg] [kept $::TBB $f0]]
    }
    catch {file attributes $::TBB -permissions 0644}
    xschem set_modify 0
    one_window
  }
  check "B2101-S1 one xschem; tab 1 holds the bench by its own path with an edit; a block's tab that only CARRIES the bench, opened THROUGH THE LINKED FOLDER, is closed with Ctrl-w: no question (the bench is the other tab's to keep), the tab is closed, tab 1 is in front on the bench with its edit and its mark, and the autosave file is as it was ({a second tab, under the second spelling, {V1 there, mark} when it took the sheet, went down, questions, tabs closed, in front, level and sheet, V1, mark, the file as it was})" \
    $s1(two) [list 1 1 {0 1} {1 blk.sch} {} 1 .drw {0 tb.sch} 0 1 1]
  check "B2101-S1b ...and each of those answers is the one the same road gives with ONE spelling of the path (but for the spelling itself)" \
    [lreplace $s1(one) 1 1] [lreplace $s1(two) 1 1]
  check "B2101-S2 the same tab with the BLOCK edited in it, Ctrl-w: the bench is left out of the close's questions under the second spelling too: one question, about the block (No), the tab is closed and the autosave file is as it was ({went down, the bench is only carried, questions, tabs closed, the file as it was}); and the same with one spelling" \
    [list $s2(two) [expr {$s2(one) eq $s2(two)}]] [list [list {1 blk.sch} 1 save:blk.sch 1 1] 1]
  if {$s3(two) eq {privileged}} {
    puts "skip: B2101-S3 the autosave file is writable although read-only (a privileged user)"
  } else {
    check "B2101-S3 tab 2 opened the bench THROUGH THE LINKED FOLDER and edited it beside tab 1's edit; the autosave file read-only; the way down from tab 2 is refused in the words about the other tab, not with `File > Save first`, the save that would remove the file tab 1 relies on ({two tabs with an edit each, stayed on the bench, the reason, the short form, words about another tab, the file as it was}); and the same with one spelling" \
      [list $s3(two) [expr {$s3(one) eq $s3(two)}] [expr {[lindex $s3(two) 3] ne $BRIEF_FILE}]] \
      [list [list 1 {0 tb.sch} foreign-autosave-file $BRIEF_TAB 1 1] 1 1]
  }
  # two more spellings at the silent close: `..` in the path, and a path relative to the folder
  set here [pwd]
  cd $::real
  foreach {tag file} [list dd [file join $::real .. [file tail $::real] tb.sch] rel tb.sch] {
    lassign [carried_tab $file] t name took a
    set f0 [rbin $::TBB]
    set n1 [xschem get ntabs]
    set r [press {cancel} {close_schematic_window}]
    set s4($tag) [list [expr {$t ne {.drw}}] $took $a [lindex $r 0] [expr {$n1 - [xschem get ntabs]}] \
                       [xschem get current_win_path] [at] [has V1] [xschem get modified] [kept $::TBB $f0]]
    xschem set_modify 0
    one_window
  }
  cd $here
  check "B2101-S4 the block's tab that only carries the bench was opened by a path WITH `..` IN IT, Ctrl-w: no question, the tab is closed, tab 1 and the autosave file are as they were, as through the linked folder ({a second tab}; {V1 on the sheet, `*`} when it took the sheet; went down; questions; tabs closed; the tab in front; level and sheet; V1; `*`; the file as it was)" \
    $s4(dd) [list 1 {0 1} {1 blk.sch} {} 1 .drw {0 tb.sch} 0 1 1]
  check "B2101-S5 ...and by a RELATIVE path (from the bench's own folder): the same answers" \
    $s4(rel) [list 1 {0 1} {1 blk.sch} {} 1 .drw {0 tb.sch} 0 1 1]
  # issue 2100 under the second spelling: tab 1 (its own path) goes down with its edit; a tab
  # that took the sheet through the linked folder is cleared
  fresh ; del V1 ; update
  set d [down x1]
  set t [tab2 $::TB2]
  xschem load_backup $::TB2 ; update
  set took [list [has V1] [xschem get modified]]
  set f0 [rbin $::TBB]
  xschem clear force ; update
  set k [kept $::TBB $f0]
  back1
  xschem go_back ; update
  check "B2101-S6 THE CLEAR (issue 2100) UNDER THE SECOND SPELLING: tab 1 went down with its edit by the bench's own path; a tab that took the sheet THROUGH THE LINKED FOLDER is cleared: the autosave file stays, byte for byte, and tab 1 comes up with its edit (went down; a second tab; {V1, `*`} when it took the sheet; the file as it was; tab 1: level and sheet, V1, `*`)" \
    [list $d [expr {$t ne {.drw}}] $took $k [at] [has V1] [xschem get modified]] [list {1 blk.sch} 1 {0 1} 1 {0 tb.sch} 0 1]
  xschem set_modify 0
  one_window
  # issue 2099 under the second spelling: the sentence of an edit in the tab that holds the
  # bench through the linked folder, beside tab 1's edit, the autosave file read-only
  set two [two_tabs_up $::TB2]
  file attributes $::TBB -permissions 0444
  if {[file writable $::TBB]} {
    puts "skip: B2101-S7 the autosave file is writable although read-only (a privileged user)"
  } else {
    set ::autosave_failed_said {}
    del V1 ; update
    set s $::autosave_failed_said
    check "B2101-S7 THE SENTENCE OF AN EDIT (issue 2099) UNDER THE SECOND SPELLING: tab 2 holds the bench through the linked folder beside tab 1's edit, the autosave file read-only, one more edit in tab 2: the sentence speaks of the other tab and does not name File > Save as the way to keep the edits (both tabs hold an edit; the other tab named; the old way named)" \
      [list $two [string match {*That file holds the edits of another tab or window of this session on the same sheet*} $s] [string match {*To keep them: File > Save*} $s]] \
      [list 1 1 0]
  }
  catch {file attributes $::TBB -permissions 0644}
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
