# test_tab_way_up_shows_own_bench_2040.tcl -- issue 2040: two TABS of one xschem on one bench.
# A tab's way back up looks at the bench's autosave file, shows its OWN bench and says so, as
# the way up beside another xschem session does since issue 1999.
#
# The user's answer of 8 December 2026: "Give two tabs of one xschem what two sessions now have:
# a tab's way up looks at the file and shows its own bench, and says so".
#
# Tab 1 deletes V1 on the bench and goes down into the block x1. Tab 2 opens the same bench and
# deletes R1 there (its sheet goes into the one autosave file the two tabs share).
#
#   T   tab 2 WROTE the file: tab 1's way up shows its own bench (V1 gone, R1 there) with its
#       mark, the file is left byte for byte, and the sentence speaks of another tab, never of
#       another xschem session. The next way down is refused in the words about the other tab.
#       The two cures the sentence names, followed.
#   S   tab 2 SAVED the bench (its save removes the file): from inside its block tab 1 counts
#       its bench, File > Quit Xschem asks about it, the way up shows tab 1's own bench and
#       says who removed the file, and File > Save there asks first.
#   SQ  ...and File > Quit Xschem answered Yes for that bench from inside the block: the save
#       asks first; No there stops the Quit, Yes writes tab 1's sheet.
#   C   tab 2 was CLOSED with its edit thrown away (OK at `UNSAVED data: want to exit?`): its
#       file goes with it, and tab 1's way up shows its own bench.
#   B   BOTH tabs a level down: each comes back to its own bench.
#   D   ONE LINE OF EDITS IN TWO TABS IS AS BEFORE: a tab that a door opened beside the bench
#       (File > Open selected schematic in new window) took the bench's edits with it and
#       holds nothing of its own above its block: after the first tab edited the bench again
#       and saved it, or did not save it, the block's tab counts nothing, is said nothing and
#       its way up reads the file or the saved cell. With an edit of ITS OWN on the bench the
#       block's tab comes back to its own bench, and says so.
#       After a SAVE and another edit in such a pair, in both directions, the other tab still
#       comes up to the bench as the editing tab has it (it is not told that its edits are
#       gone), and Ctrl-w's Yes in the block's tab saves that bench. Where the bench comes back
#       with edits another tab made since, ONE sentence says so, also for an edit that was
#       thrown away in the door's tab.
#   QN  File > Quit Xschem in tab 1 inside its block, both benches unsaved: a No for tab 1's
#       bench is not asked again after tab 2's Yes.
#   Q   as before: a tab made from inside the block that went up to the bench (the same line
#       of edits): the first tab's way up reads the file with nothing said; and one tab alone.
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
  puts "skip: T1 T2 T3 T3b T3c T3d T4 T5 S1 S2 S3 S3b S4 SQ1 SQ2 M1 C1 B1 D1 D2 D3 D4 D5 D6 D7 QN1 QN4 QN5 QN2 QN3 Q1 Q2 -- a second tab needs a display; this suite runs on the display arm"
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: SKIP (no X)"
  flush stdout
  exit 0
}

set ::autosave_backup 1
set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch tab_way_up_2040]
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
wfile [file join $scratch blk.sym] $t
wfile [file join $scratch leaf.sym] $t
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
puts $f "DEFINE colib $scratch"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir
set ::descend_readonly 0
set TB   [file join $scratch tb.sch]
set BLK  [file join $scratch blk.sch]
set LEAF [file join $scratch leaf.sch]
set TBB  [file join $scratch tb~.sch]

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
proc bak_names {} { return [lsort [glob -nocomplain -directory $::scratch -tails *~*]] }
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
  foreach f [glob -nocomplain -directory $::scratch *~*] { file delete -force $f }
  foreach f [glob -nocomplain -directory $::scratch .*.part] { file delete -force $f }
  wfile $::TB $::TBTEXT ; wfile $::BLK $::BLKTEXT ; wfile $::LEAF $::LEAFTEXT
  foreach f [list $::TB $::BLK $::LEAF] { file mtime $f [expr {[clock seconds] - 100}] }
  set ::autosave_backup 1
  set ::descend_readonly 0
  set ::way_up_file {} ; set ::way_up_file_msg {} ; set ::way_up_file_brief {}
  set ::way_up_shared_msg {} ; set ::walk_refused_msg {}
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
  lappend ::ASKED box:[lindex [split $m :] 0]
  set a [t_next]
  return [expr {$a eq {no} || $a eq {yes} || $a eq {ok} ? {ok} : {cancel}}]
}
# issue 2453: the save of these rows is a hand's; a script's is not asked and writes nothing over a changed file
proc ::save_file_changed_ask {f told} { if {$told} { return yes } ; return [save_changed_file_box [save_file_changed_words $f]] }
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
# the one sentence of a way up that comes back with another tab's edits (one line of edits)
set SHARED {Going up: 'tb.sch' comes back with the edits that another tab or window of this xschem has made to it since this tab went down.}
set SHAREDBRIEF {See the Command window: 'tb.sch' comes back with another tab's edits.}
proc shared {} { set m {} ; catch {set m $::way_up_shared_msg} ; return $m }
# tab 1 deletes V1 on the bench and goes down; tab 2 opens the bench and deletes R1. Leaves
# ::MINE (the file as tab 1 left it), ::THEIRS (as tab 2 wrote it) and ::TAB2.
proc two_tabs {} {
  fresh ; del V1 ; down x1 ; update
  set ::MINE [rbin $::TBB]
  set ::TAB2 [tab2 $::TB]
  del R1 ; update
  set ::THEIRS {} ; catch {set ::THEIRS [rbin $::TBB]}
  return [expr {$::TAB2 ne {.drw} && $::THEIRS ne {} && $::THEIRS ne $::MINE}]
}

set tab0 $::tabbed_interface
if {!$tab0} { set ::tabbed_interface 1 ; setup_tabbed_interface ; update }
if {![winfo exists .ciw.l.t]} { catch {ciw_create} ; catch {update} }

if {[catch {

# ── T: THE OTHER TAB WROTE THE BENCH'S FILE ──────────────────────────────────────
group T {
  set two [two_tabs]
  back1
  catch {.ciw.l.t configure -state normal ; .ciw.l.t delete 1.0 end ; .ciw.l.t configure -state disabled}
  xschem go_back 1 ; update
  check "T1 tab 1 deleted V1 on the bench and went down; tab 2 of the same xschem deleted R1 on the bench; tab 1's way back up shows its OWN bench (V1 gone, R1 there) with its mark, the file tab 2 wrote is as it was, byte for byte, and the sentence speaks of another tab of this xschem, not of another session" \
    [list $two [at] [has V1] [has R1] [xschem get modified] [kept $::TBB $::THEIRS] [said]] \
    [list 1 {0 tb.sch} 0 1 1 1 {kept 1}]
  set ciw {} ; catch {set ciw [.ciw.l.t get 1.0 end]}
  check "T2 AS SHOWN: the sentence names the two ways out, is in the Command window once, and the status line's label holds its short form" \
    [list [string match {Going up: the autosave file of 'tb.sch' (tb~.sch) is no longer the file this tab wrote when it went down: another tab or window of this xschem has written it since, and that tab's sheet is in it. That file was left as it is. This tab shows 'tb.sch' with its own unsaved edits, as it left them; they are in no file now.*either save in the other tab and take its sheet here (File > Reload, which gives up this tab's edits), or close the other tab without saving and then File > Save here.*} $::way_up_file_msg] \
       [regexp -all {Going up: the autosave file of 'tb.sch'} $ciw] [.statusbar.1 cget -text]] \
    [list 1 1 {See the Command window: 'tb.sch' shows this tab's own edits; its autosave file is another tab's.}]
  puts "note: T the sentence of the way up, as said: $::way_up_file_msg"
  # THE NEXT ACTION: the way down again, with no edit in between: refused in the words about
  # the other tab (issue 1992), and nothing is written over the other tab's file
  set a [down x1]
  check "T3 the next way down from that bench is refused in the words about the other tab, and the other tab's file is as it was" \
    [list $a [xschem get descend_error] $::descend_refused_brief [has V1] [xschem get modified] [kept $::TBB $::THEIRS]] \
    [list {0 tb.sch} foreign-autosave-file {Not going down: save in the other tab and Reload here, or close it and Save here.} 0 1 1]
  # THE DOOR INTO A NEW TAB from there (File > Open selected schematic in new window) writes
  # this sheet's autosave file too: refused as the way down is, by the same guard
  xschem unselect_all ; xschem select instance [idx x1]
  set ::walk_refused_msg {}
  set r [press {ok ok ok} {open_sub_schematic}]
  xschem unselect_all
  check "T3b ...and File > Open selected schematic in new window on the block is refused there too, with the way down's sentence about the other tab: no tab is made, the tab is on its bench as it was, and the other tab's file is as it was" \
    [list [llength [xschem windows]] [xschem get current_win_path] [at] [has V1] [xschem get modified] [kept $::TBB $::THEIRS] \
       [string match {Open in new window: not going down. 'tb.sch' has unsaved edits, and the autosave file beside it (tb~.sch) holds the edits of another tab or window of this session on the same sheet.*} $::walk_refused_msg]] \
    [list 2 .drw {0 tb.sch} 0 1 1 1]
  # THE DESCEND FORM'S DOORS there (the Cadence-style Ctrl-Shift-x runs `hi_descend
  # target=new_window mode=readonly`; the form's New tab is target=new_tab): the same guard
  set doors {}
  foreach target {new_window new_tab} {
    xschem unselect_all ; xschem select instance [idx x1]
    set ::walk_refused_msg {}
    set r [press {ok ok ok} [list hi_descend target=$target mode=readonly]]
    xschem unselect_all
    # TURNED AT THE JOIN WITH ISSUE 2075 (the first words of a refusal name the door the hand
    # used): at the Descend form's doors and the key the sentence begins `Descend:`, as that
    # door's other refusals do (newwin_refused_first); it began `Open in new window:` here,
    # the File menu's entry's words (row T3b keeps those).
    lappend doors [list [llength [xschem windows]] [xschem get current_win_path] [at] [kept $::TBB $::THEIRS] \
      [string match {Descend: not going down. 'tb.sch' has unsaved edits, and the autosave file beside it (tb~.sch) holds the edits of another tab or window of this session on the same sheet.*} $::walk_refused_msg]]
  }
  check "T3c ...and so are the Descend form's New window (the Cadence-style Ctrl-Shift-x) and New tab on that block: no window or tab is made, the other tab's file is as it was, the same sentence with the form's own first word (`Descend:`)" \
    $doors [list {2 .drw {0 tb.sch} 1 1} {2 .drw {0 tb.sch} 1 1}]
  # THE CADENCE-STYLE Ctrl-Shift-N runs `xschem schematic_in_new_window force window` itself:
  # it writes no autosave file, so there is nothing to refuse (a fence: the file stays)
  xschem unselect_all ; xschem select instance [idx x1]
  set r [press {ok ok ok} {xschem schematic_in_new_window force window}]
  set nw [llength [xschem windows]]
  set w3 [xschem get current_win_path]
  set shows [at]
  if {$w3 ne {.drw} && $w3 ne $::TAB2} { xschem set_modify 0 ; catch {xschem new_schematic destroy $w3 {} 0} }
  back1
  xschem unselect_all
  check "T3d (a fence) the block opened in a new window by the direct command (the Cadence-style Ctrl-Shift-N) from there writes nothing: the window opens on the block, and the other tab's file is as it was" \
    [list $nw $shows [at] [has V1] [xschem get modified] [kept $::TBB $::THEIRS]] [list 3 {0 blk.sch} {0 tb.sch} 0 1 1]
  # THE CURE THE SENTENCE NAMES FIRST, AS IT IS WRITTEN: save in the other tab, File > Reload here
  xschem new_schematic switch $::TAB2 ; update
  xschem save ; update
  back1
  reload_discard_backup ; update
  check "T4 the first cure, followed: File > Save in the other tab, then File > Reload (answered Yes) here: this tab shows the cell as the other tab saved it (V1 there, R1 gone), no mark, and no autosave file is left" \
    [list [at] [has V1] [has R1] [xschem get modified] [bak_names]] [list {0 tb.sch} 1 0 0 {}]
  xschem set_modify 0
  one_window

  # THE CURE THE SENTENCE NAMES SECOND: the other tab closed without saving, File > Save here
  set two [two_tabs]
  back1
  xschem go_back 1 ; update
  xschem new_schematic switch $::TAB2 ; update
  set r [press {ok} {xschem exit closewindow}]
  back1
  set left [list [llength [xschem windows]] [bak_names]]
  set r2 [press {} {xschem save}]
  check "T5 the second cure, followed: the other tab closed without saving (OK at its question; its autosave file goes with it), then File > Save here: nothing is asked, the cell on the disk holds this tab's edit (no V1, R1 there), no mark" \
    [list $two [lindex $r 0] $left [lindex $r2 0] [saved_has $::TB V1] [saved_has $::TB R1] [xschem get modified] [bak_names]] \
    [list 1 box:tb.sch {1 {}} {} 0 1 0 {}]
  xschem set_modify 0
  one_window
}

# ── S: THE OTHER TAB SAVED THE BENCH ─────────────────────────────────────────────
group S {
  set two [two_tabs]
  xschem save ; update
  set cell2 [rbin $::TB]
  back1
  set r [press {cancel} {quit_xschem}]
  check "S1 tab 2 saved the bench (V1 there, R1 gone in the cell; its save removed the autosave file): tab 1, inside its block, counts its bench, and File > Quit Xschem there asks about it; Cancel closes nothing" \
    [list $two [saved_has $::TB V1] [saved_has $::TB R1] [bak_names] [xschem get hierarchy_modified] [xschem get unsaved_levels] [lindex $r 0] [lindex $r 1] [at]] \
    [list 1 1 0 {} 1 0 save:tb.sch 0 {1 blk.sch}]
  xschem go_back 1 ; update
  check "S2 tab 1's way back up shows its OWN bench (V1 gone, R1 there) with its mark, and the sentence says that another tab of this xschem removed the file" \
    [list [at] [has V1] [has R1] [xschem get modified] [said] \
       [string match {Going up: the autosave file of 'tb.sch' (tb~.sch) is gone: another tab or window of this xschem has removed it, by a save there or when its own edits were thrown away. This tab shows 'tb.sch' with its own unsaved edits, as it left them, from the copy it kept; they are in no file now. File > Save writes them into the cell (it asks first*} $::way_up_file_msg] \
       [.statusbar.1 cget -text]] \
    [list {0 tb.sch} 0 1 1 {kept 1} 1 {See the Command window: 'tb.sch' shows this tab's own edits; its autosave file is gone.}]
  puts "note: S the sentence of the way up, as said: $::way_up_file_msg"
  # THE NEXT ACTION, as the sentence says: File > Save asks first, since the cell on the disk
  # is the one the other tab saved
  set r [press {no} {xschem save}]
  check "S3 File > Save there asks first (the cell on the disk has changed since this tab read it); No: the cell stays as the other tab saved it, and this tab keeps its edit and its mark" \
    [list [lindex $r 0] [expr {[rbin $::TB] eq $cell2}] [has V1] [xschem get modified]] [list save: 1 0 1]
  # ...and the question is not lost by another way down and up in between (the way up that
  # reads this tab's own file must not take the cell's time of that moment)
  set a [down x1]
  xschem go_back 1 ; update
  set r [press {no} {xschem save}]
  check "S3b after a way down and up again from that bench (the tab's own autosave file, written anew, is read), File > Save STILL asks first; No: the cell stays as the other tab saved it" \
    [list $a [at] [has V1] [xschem get modified] [lindex $r 0] [expr {[rbin $::TB] eq $cell2}]] [list {1 blk.sch} {0 tb.sch} 0 1 save: 1]
  set r [press {yes} {xschem save}]
  check "S4 ...and Yes there writes this tab's sheet into the cell (no V1, R1 there), no mark" \
    [list [lindex $r 0] [saved_has $::TB V1] [saved_has $::TB R1] [xschem get modified]] [list save: 0 1 0]
  xschem set_modify 0
  one_window
}

# ── SQ: QUIT'S Yes FOR THAT BENCH, FROM INSIDE THE BLOCK ─────────────────────────
group SQ {
  set two [two_tabs]
  xschem save ; update
  set cell2 [rbin $::TB]
  back1
  set r [press {yes no} {quit_xschem}]
  check "SQ1 tab 2 saved the bench; File > Quit Xschem from inside tab 1's block answered Yes for the bench: the walk shows tab 1's bench and the save asks first (the cell on the disk is the one tab 2 saved); No there: the Quit STOPS, nothing is closed, the cell is as tab 2 saved it, and tab 1 is on its bench with its edit (V1 gone, R1 there) and its mark" \
    [list $two [lindex $r 0] [lindex $r 1] [llength [xschem windows]] [at] [has V1] [has R1] [xschem get modified] [expr {[rbin $::TB] eq $cell2}]] \
    [list 1 {save:tb.sch save:} 0 2 {0 tb.sch} 0 1 1 1]
  xschem set_modify 0
  one_window

  set two [two_tabs]
  xschem save ; update
  back1
  set r [press {yes yes} {quit_xschem}]
  check "SQ2 the same Quit answered Yes, and Yes at the save's question: the cell holds tab 1's sheet (no V1, R1 there), no autosave file is left, xschem ends" \
    [list $two [lindex $r 0] [saved_has $::TB V1] [saved_has $::TB R1] [bak_names] [lindex $r 1]] \
    [list 1 {save:tb.sch save:} 0 1 {} 1]
  xschem set_modify 0
  one_window
}

# ── M: ASE-L'S REFUSAL SAYS WHERE SUCH A BENCH'S EDITS ARE ───────────────────────
group M {
  set two [two_tabs]
  xschem save ; update
  back1
  set ::autosave_backup 0
  set rc [catch {ase::with_design_current $::TB {at}} m]
  set ::autosave_backup 1
  set m [string map [list \n { }] $m]
  check "M1 tab 2 saved the bench (no autosave file beside the cell; tab 1 holds its bench); ASE-L's trip to the design from inside tab 1's block with the autosave off is refused, and its last sentence says that the edits are held by this window, not that they are in an autosave file that is not there" \
    [list $two $rc [bak_names] [string match {*are in that sheet's autosave file*} $m] \
       [string match {*Nothing was changed: that sheet's edits are held by this window (its autosave file is another tab's, or gone), and your own way up shows them.} $m] [at]] \
    [list 1 1 {} 0 1 {1 blk.sch}]
  xschem set_modify 0
  one_window
}

# ── C: THE OTHER TAB WAS CLOSED, ITS EDIT THROWN AWAY ────────────────────────────
group C {
  set two [two_tabs]
  set r [press {ok} {xschem exit closewindow}]
  back1
  set left [list [llength [xschem windows]] [bak_names]]
  xschem go_back 1 ; update
  check "C1 tab 2 closed with its edit of the bench thrown away (OK at `UNSAVED data: want to exit?`): its autosave file goes with it, and tab 1's way back up shows its OWN bench (V1 gone, R1 there) with its mark, not the sheet that was thrown away" \
    [list $two [lindex $r 0] $left [at] [has V1] [has R1] [xschem get modified] [said]] \
    [list 1 box:tb.sch {1 {}} {0 tb.sch} 0 1 1 {kept 1}]
  xschem set_modify 0
  one_window
}

# ── B: BOTH TABS A LEVEL DOWN ────────────────────────────────────────────────────
group B {
  set two [two_tabs]
  down x1 ; update
  back1
  xschem go_back 1 ; update
  set one [list [at] [has V1] [has R1] [xschem get modified] [said]]
  xschem new_schematic switch $::TAB2 ; update
  set ::way_up_file {} ; set ::way_up_file_msg {}
  xschem go_back 1 ; update
  check "B1 both tabs went down from the bench, each with its own edit: tab 1 comes back to its own bench (V1 gone, R1 there) and says so; tab 2 comes back to its own (V1 there, R1 gone), whose file it is, with nothing said" \
    [list $two $one [at] [has V1] [has R1] [xschem get modified] [lindex [said] 0]] \
    [list 1 {{0 tb.sch} 0 1 1 {kept 1}} {0 tb.sch} 1 0 1 {}]
  xschem set_modify 0
  one_window
}

# ── D: A TAB A DOOR OPENED BESIDE THE BENCH: ONE LINE OF EDITS, AS BEFORE ────────
# tab 1 deletes V1 on the bench; the block x1 is opened in a new tab by the door, which takes
# the bench with its edit along as the level above. Leaves the new tab's path, back in tab 1.
proc door_tab {} {
  fresh ; del V1 ; update
  xschem unselect_all ; xschem select instance [idx x1]
  set ::ANSWERS {ok ok ok}
  open_sub_schematic ; update
  set ::ANSWERS {}
  set ::TABB [xschem get current_win_path]
  set ::ATB [at]
  return [expr {$::TABB ne {.drw} && $::ATB eq {1 blk.sch}}]
}
group D {
  set door [door_tab]
  back1
  del R1 ; update
  xschem save ; update
  xschem new_schematic switch $::TABB ; update
  set in [list [xschem get hierarchy_modified] [xschem get unsaved_levels]]
  xschem go_back 1 ; update
  check "D1 as before: tab 1 deleted V1 on the bench, opened the block in a new tab, then deleted R1 and SAVED the bench: the block's tab holds nothing of its own above it, counts nothing (nothing would be asked at Quit), and its way up reads the saved cell (V1 and R1 gone), no mark, nothing said" \
    [list $door $in [at] [has V1] [has R1] [xschem get modified] [lindex [said] 0] [bak_names]] \
    [list 1 {0 {}} {0 tb.sch} 0 0 0 {} {}]
  xschem set_modify 0
  one_window

  set door [door_tab]
  back1
  del R1 ; update
  xschem new_schematic switch $::TABB ; update
  xschem go_back 1 ; update
  set up [list [at] [has V1] [has R1] [xschem get modified] [lindex [said] 0] [shared] [.statusbar.1 cget -text]]
  set a [down x1]
  check "D2 the same with the bench NOT saved: the block's tab comes up to the bench as tab 1 has it now (V1 and R1 gone, its mark), as before, with ONE sentence that says so (in the Command window; its short form on the status line), and goes down again" \
    [list $door $up $a] [list 1 [list {0 tb.sch} 0 0 1 {} $SHARED $SHAREDBRIEF] {1 blk.sch}]
  xschem set_modify 0
  one_window

  set door [door_tab]
  xschem go_back 1 ; update
  del l1 ; update
  down x1 ; update
  back1
  del R1 ; update
  set theirs [rbin $::TBB]
  xschem new_schematic switch $::TABB ; update
  set ::way_up_file {} ; set ::way_up_file_msg {}
  xschem go_back 1 ; update
  check "D3 the block's tab went up, made an edit of ITS OWN on the bench (l1 deleted) and went down again; tab 1 then deleted R1: the block's tab comes back to its own bench (V1 and l1 gone, R1 there) with its mark, tab 1's file is as it was, and it says so" \
    [list $door [at] [has V1] [has l1] [has R1] [xschem get modified] [kept $::TBB $theirs] [said]] \
    [list 1 {0 tb.sch} 0 0 1 1 1 {kept 1}]
  xschem set_modify 0
  one_window

  # A SAVE AND THEN ANOTHER EDIT IN ONE LINE OF EDITS: the save removes the autosave file, the
  # next edit writes it anew, and the other tab of the line still comes up to it
  set door [door_tab]
  back1
  del R1 ; update
  xschem save ; update
  del l1 ; update
  xschem new_schematic switch $::TABB ; update
  set in [list [xschem get hierarchy_modified] [xschem get unsaved_levels]]
  xschem go_back 1 ; update
  set up [list [at] [has V1] [has R1] [has l1] [xschem get modified] [lindex [said] 0] [shared]]
  back1
  set a [down x1]
  xschem go_back 1 ; update
  check "D4 tab 1 deleted V1, opened the block in a new tab, deleted R1, SAVED the bench and then deleted l1: the block's tab comes up to the bench as tab 1 has it now (V1, R1 and l1 gone, its mark), is NOT told that its edits are gone, and says the one sentence; tab 1's own next way down and up shows the same bench" \
    [list $door $in $up $a [at] [has V1] [has R1] [has l1] [xschem get modified] [lindex [said] 0]] \
    [list 1 {1 0} [list {0 tb.sch} 0 0 0 1 {} $SHARED] {1 blk.sch} {0 tb.sch} 0 0 0 1 {}]
  xschem set_modify 0
  one_window

  set door [door_tab]
  back1
  del R1 ; update
  xschem save ; update
  del l1 ; update
  xschem new_schematic switch $::TABB ; update
  # TURNED AT THE JOIN WITH ISSUE 2077 (Ctrl-w in a block's tab is silent about the bench
  # another tab still holds with its edits). This row expected ONE question about the bench,
  # answered Yes, which wrote the cell as tab 1's sheet shows it and removed the autosave
  # file while tab 1 still read `*`. By issue 2077's rule nothing is asked: the tab closes,
  # the cell stays as tab 1 SAVED it (V1 and R1 gone, l1 still there), and tab 1 keeps its
  # edit (l1 deleted), its `*` and its autosave file. The answers stay armed: none is taken.
  set r [press {yes yes} {close_schematic_window}]
  check "D5 the same road, then Ctrl-w in the block's tab from inside its block (issue 2077): NOTHING is asked and no alert stops the close, the tab closes, the cell holds what tab 1 SAVED (V1 and R1 gone, l1 there), and tab 1 is in front on the bench with its edit (l1 gone), its mark and its autosave file" \
    [list $door [lindex $r 0] [llength $::ALERTS] [llength [xschem windows]] [saved_has $::TB V1] [saved_has $::TB R1] [saved_has $::TB l1] \
          [xschem get current_win_path] [at] [has l1] [xschem get modified] [bak_names]] \
    [list 1 {} 0 1 0 0 1 .drw {0 tb.sch} 0 1 tb~.sch]
  xschem set_modify 0
  one_window

  # THE OTHER WAY ROUND: tab 1 is below; the door's tab comes up, saves the bench and edits it again
  set door [door_tab]
  back1
  del R1 ; update
  down x1 ; update
  xschem new_schematic switch $::TABB ; update
  xschem go_back 1 ; update
  xschem save ; update
  del l1 ; update
  back1
  set in [list [xschem get hierarchy_modified] [xschem get unsaved_levels]]
  set ::way_up_file {} ; set ::way_up_file_msg {} ; set ::way_up_shared_msg {}
  xschem go_back 1 ; update
  set up [list [at] [has V1] [has R1] [has l1] [xschem get modified] [lindex [said] 0] [shared]]
  xschem new_schematic switch $::TABB ; update
  set ::way_up_file {} ; set ::way_up_shared_msg {}
  set a [down x1]
  xschem go_back 1 ; update
  check "D6 the other way round: tab 1 went down from the bench (V1 and R1 deleted); the block's tab came up, SAVED the bench and then deleted l1: tab 1 comes up to the bench as the block's tab has it now (V1, R1 and l1 gone, its mark), is NOT told that its edits are gone (they are in the cell), and says the one sentence; the block's tab's own next way down and up shows the same bench, nothing said" \
    [list $door $in $up $a [at] [has V1] [has R1] [has l1] [xschem get modified] [lindex [said] 0] [shared]] \
    [list 1 {1 0} [list {0 tb.sch} 0 0 0 1 {} $SHARED] {1 blk.sch} {0 tb.sch} 0 0 0 1 {} {}]
  xschem set_modify 0
  one_window

  # AN EDIT THROWN AWAY IN THE DOOR'S TAB COMES BACK IN THE FIRST TAB (one line of edits, as
  # before): it is SAID now
  set door [door_tab]
  back1
  del R1 ; update
  down x1 ; update
  xschem new_schematic switch $::TABB ; update
  xschem go_back 1 ; update
  del l1 ; update
  set r [press {ok} {xschem exit closewindow}]
  back1
  set left [list [llength [xschem windows]] [bak_names]]
  set ::way_up_file {} ; set ::way_up_file_msg {} ; set ::way_up_shared_msg {}
  xschem go_back 1 ; update
  check "D7 tab 1 went down from the bench (V1 and R1 deleted); the block's tab came up, deleted l1 and was closed with that edit thrown away (OK at its question; the file stays for tab 1): tab 1's bench comes back with l1 gone too, marked, as before, and now ONE sentence says that it comes back with another tab's edits (the Command window; its short form on the status line)" \
    [list $door [lindex $r 0] $left [at] [has V1] [has R1] [has l1] [xschem get modified] [lindex [said] 0] [shared] [.statusbar.1 cget -text]] \
    [list 1 box:tb.sch {1 tb~.sch} {0 tb.sch} 0 0 0 1 {} $SHARED $SHAREDBRIEF]
  xschem set_modify 0
  one_window
}

# ── QN: QUIT WITH BOTH BENCHES UNSAVED, PRESSED IN TAB 1 INSIDE ITS BLOCK ─────────
group QN {
  set two [two_tabs]
  back1
  set r [press {no yes} {quit_xschem}]
  check "QN1 both benches unsaved; File > Quit Xschem in tab 1 inside its block: No for tab 1's bench, Yes for tab 2's: TWO questions and no third (a No is not asked again in the same Quit after the other tab's save removed the file), xschem ends, the cell holds tab 2's bench (V1 there, R1 gone), no autosave file is left" \
    [list $two [lindex $r 0] [lindex $r 1] [saved_has $::TB V1] [saved_has $::TB R1] [bak_names]] \
    [list 1 {save:tb.sch save:tb.sch} 1 1 0 {}]
  xschem set_modify 0
  one_window

  # the same answers when tab 2 edited the bench FIRST (both tabs showed it), and when tab 2
  # made its edit with the autosave off: tab 1's level is its own file at the No, and tab 2's
  # save removes that file
  fresh
  set t2 [tab2 $::TB]
  del R1 ; update
  back1
  del V1 ; update
  down x1 ; update
  set r [press {no yes} {quit_xschem}]
  check "QN4 tab 2 deleted R1 on the bench FIRST, then tab 1 deleted V1 and went down; File > Quit Xschem in tab 1: No for tab 1's bench, Yes for tab 2's: two questions and no third, xschem ends, the cell holds tab 2's bench (V1 there, R1 gone), nothing of tab 1's is written, no autosave file is left" \
    [list [expr {$t2 ne {.drw}}] [lindex $r 0] [lindex $r 1] [saved_has $::TB V1] [saved_has $::TB R1] [bak_names]] \
    [list 1 {save:tb.sch save:tb.sch} 1 1 0 {}]
  xschem set_modify 0
  one_window

  fresh ; del V1 ; down x1 ; update
  set t2 [tab2 $::TB]
  set ::autosave_backup 0
  del R1 ; update
  back1
  set r [press {no yes} {quit_xschem}]
  set ::autosave_backup 1
  check "QN5 tab 2 deleted R1 with the autosave OFF (it wrote no file) while tab 1 was in its block; the same Quit, No then Yes: two questions and no third, xschem ends, the cell holds tab 2's bench (V1 there, R1 gone), no autosave file is left" \
    [list [expr {$t2 ne {.drw}}] [lindex $r 0] [lindex $r 1] [saved_has $::TB V1] [saved_has $::TB R1] [bak_names]] \
    [list 1 {save:tb.sch save:tb.sch} 1 1 0 {}]
  xschem set_modify 0
  one_window

  set two [two_tabs]
  back1
  set r [press {yes no} {quit_xschem}]
  check "QN2 the same Quit answered Yes for tab 1's bench and No for tab 2's: two questions, xschem ends, the cell holds tab 1's bench (V1 gone, R1 there)" \
    [list $two [lindex $r 0] [lindex $r 1] [saved_has $::TB V1] [saved_has $::TB R1] [bak_names]] \
    [list 1 {save:tb.sch save:tb.sch} 1 0 1 {}]
  xschem set_modify 0
  one_window

  set two [two_tabs]
  back1
  set r [press {yes yes yes} {quit_xschem}]
  check "QN3 the same Quit answered Yes for both: tab 2's bench is saved, then tab 1's save asks first (Save anyway?); Yes there: three questions, the cell holds tab 1's bench" \
    [list $two [lindex $r 0] [lindex $r 1] [saved_has $::TB V1] [saved_has $::TB R1] [bak_names]] \
    [list 1 {save:tb.sch save:tb.sch save:} 1 0 1 {}]
  xschem set_modify 0
  one_window
}

# ── Q: AS BEFORE ────────────────────────────────────────────────────────────────
group Q {
  # a tab made from inside the block holds a copy of the levels above; it goes up to the bench
  # and takes tab 1's very sheet from the file: one line of edits in two tabs
  fresh ; del V1 ; down x1 ; update
  xschem unselect_all ; xschem select instance [idx x2]
  set ::ANSWERS {ok ok ok}
  open_sub_schematic ; update
  set ::ANSWERS {}
  set tabB [xschem get current_win_path]
  xschem go_back 1 ; xschem go_back 1 ; update
  set gotB [list [at] [has V1] [xschem get modified] [lindex [said] 0]]
  back1
  set ::way_up_file {} ; set ::way_up_file_msg {}
  xschem go_back 1 ; update
  set got1 [list [at] [has V1] [xschem get modified] [lindex [said] 0] [shared]]
  set a [down x1]
  check "Q1 as before: a tab made from inside the block (File > Open selected schematic in new window) that went up to the bench and holds the very sheet tab 1 left: tab 1's way up reads the file (V1 gone, its mark) with nothing said, and its next way down is made" \
    [list [expr {$tabB ne {.drw}}] $gotB $got1 $a] \
    [list 1 {{0 tb.sch} 0 1 {}} {{0 tb.sch} 0 1 {} {}} {1 blk.sch}]
  xschem set_modify 0
  one_window

  fresh ; del V1 ; down x1 ; update
  xschem go_back 1 ; update
  check "Q2 as before: one tab alone on the bench: the way up reads its file (V1 gone, its mark), nothing is said and no file is left over at a save" \
    [list [at] [has V1] [xschem get modified] [lindex [said] 0] [lindex [press {} {xschem save}] 0] [bak_names]] \
    [list {0 tb.sch} 0 1 {} {} {}]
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
