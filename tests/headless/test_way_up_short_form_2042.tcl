# test_way_up_short_form_2042.tcl -- issue 2042: the short form a way back up puts on the status
# line begins with the pointer to the Command window, so that a narrow window, which cuts the
# line's end, cuts the reason and not the one part that says where the whole sentence is.
#
# The user's answer of 8 December 2026: "Shorten the short form, or put the pointer to the
# Command window first, so that a cut takes the words that are needed less".
#
# One xschem. A device is deleted on the bench and the window goes down into the block; then
# the bench's autosave file is written by something else, removed, made unreadable (each done
# here by hand, behind xschem's back), or the temporary folder takes no file.
#
#   P1 to P4  both arms: each short form begins with `See the Command window:`, names the cell
#             and ends with the reason; none ends with the pointer any more.
#   P5, P6    on a display: the status line's label holds it, and in the label's own font the
#             pointer and the words that say what is shown end inside 677 px, the label width
#             at which the pointer was cut (measured in pixels of the text, for the fixture's
#             bench and for one with a long name); the Command window holds the whole sentence.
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
set scratch [test_scratch way_up_short_form_2042]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
# issue 2102: the way up's short forms say `tab` wherever the schematic window shows tabs (the
# main window with its tab strip); `window` in a window of its own and with no display
proc b2102 {s} {
  set w window
  if {$::GUI && [winfo exists .tabs] && ![catch {xschem get top_path} t] && $t eq {}} { set w tab }
  return [string map [list @W@ $w] $s]
}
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
set LONG  [file join $scratch a_bench_with_a_long_name.sch]
set LONGB [file join $scratch a_bench_with_a_long_name~.sch]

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
  catch {file attributes $::scratch -permissions 0755}
  wfile $::TB $::TBTEXT ; wfile $::BLK $::BLKTEXT ; wfile $::LEAF $::LEAFTEXT ; wfile $::LONG $::TBTEXT
  foreach f [list $::TB $::BLK $::LEAF $::LONG] { file mtime $f [expr {[clock seconds] - 100}] }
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
  lappend ::ASKED box:[lindex [split $m :] 0]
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
if {$GUI && ![winfo exists .ciw.l.t]} { catch {ciw_create} ; catch {update} }

# the bytes a way up finds when something else has written the file: another sheet
set OTHER "$TBTEXT\nC {devices/res} 900 0 0 0 {name=R77 value=7k}"
# this window deletes V1 on `bench` and goes down into x1
proc below {{bench {}}} {
  fresh
  if {$bench ne {}} { xschem load $bench ; xschem unselect_all }
  del V1 ; down x1
  catch {update}
  return [at]
}
set PTR {See the Command window:}
# a short form: 1 when it begins with the pointer and does not end with it
proc ptr_first {b} { return [expr {[string first $::PTR $b] == 0 && ![string match -nocase {*(see the Command window).} $b]}] }

if {[catch {

group P {
  below
  wfile $::TBB $::OTHER
  xschem go_back 1 ; catch {update}
  check "P1 the bench's autosave file was written by something else while this window was in the block: the way up shows this window's bench (V1 gone) with its mark, and the short form begins with the pointer to the Command window and ends with the reason" \
    [list [at] [has V1] [has R77] [xschem get modified] $::way_up_file [ptr_first $::way_up_file_brief] $::way_up_file_brief] \
    [list {0 tb.sch} 0 0 1 kept 1 [b2102 {See the Command window: 'tb.sch' shows this @W@'s own edits; its autosave file is not this @W@'s.}]]
  set brief1 $::way_up_file_brief
  if {!$GUI} {
    puts "skip: P5 P6 the status line's label and the Command window are read on a display"
  } else {
    set f [.statusbar.1 cget -font]
    set ciw {} ; catch {set ciw [.ciw.l.t get 1.0 end]}
    set upto [string range $brief1 0 [expr {[string first {;} $brief1]}]]
    puts "note: P5 in the label's font: the pointer ends at [font measure $f $::PTR] px, `$upto` at [font measure $f $upto] px, the whole short form at [font measure $f $brief1] px; the label is [winfo width .statusbar.1] px wide on a screen of [winfo screenwidth .]x[winfo screenheight .]"
    check "P5 AS SHOWN: the status line's label holds that short form, the Command window holds the whole sentence, and in the label's font the pointer and the words up to `own edits;` end inside 677 px (the label width at which the pointer used to be cut)" \
      [list [.statusbar.1 cget -text] [expr {$::way_up_file_msg ne {} && [string first $::way_up_file_msg $ciw] >= 0}] \
         [ptr_first $brief1] [expr {[font measure $f $upto] <= 677}]] \
      [list $brief1 1 1 1]
  }
  xschem set_modify 0

  below
  file delete -force $::TBB
  xschem go_back 1 ; catch {update}
  check "P2 the file removed behind xschem's back: the short form begins with the pointer" \
    [list [has V1] [xschem get modified] $::way_up_file_brief] \
    [list 0 1 [b2102 {See the Command window: 'tb.sch' shows this @W@'s own edits; its autosave file is gone.}]]
  xschem set_modify 0

  below
  file attributes $::TBB -permissions 0000
  set unreadable [catch {close [open $::TBB r]}]
  xschem go_back 1 ; catch {update}
  catch {file attributes $::TBB -permissions 0644}
  if {!$unreadable} {
    puts "skip: P3 this user reads a file of mode 0000 (root): the row needs a file that cannot be read"
  } else {
    check "P3 the file made unreadable: the short form begins with the pointer" \
      [list [has V1] [xschem get modified] $::way_up_file_brief] \
      [list 0 1 [b2102 {See the Command window: 'tb.sch' shows this @W@'s own edits; its autosave file cannot be read.}]]
  }
  xschem set_modify 0

  below
  wfile $::TBB $::OTHER
  set keep $::XSCHEM_TMP_DIR
  set ::XSCHEM_TMP_DIR [file join $::scratch not_there]
  xschem go_back 1 ; catch {update}
  set ::XSCHEM_TMP_DIR $keep
  check "P4 the temporary folder takes no file, so the bench is shown as saved: that short form begins with the pointer too" \
    [list [has V1] [xschem get modified] $::way_up_file $::way_up_file_brief] \
    [list 1 0 lost [b2102 {See the Command window: 'tb.sch' is shown as saved; this @W@'s unsaved edits of it are not on the sheet.}]]
  xschem set_modify 0

  if {$GUI} {
    below $::LONG
    wfile $::LONGB $::OTHER
    xschem go_back 1 ; catch {update}
    set b $::way_up_file_brief
    set f [.statusbar.1 cget -font]
    set upto [string range $b 0 [expr {[string first {;} $b]}]]
    puts "note: P6 a long name: `$upto` ends at [font measure $f $upto] px, the whole short form at [font measure $f $b] px"
    check "P6 a bench with a long name: the pointer still stands first, and with the words up to `own edits;` it ends inside 677 px in the label's font" \
      [list [.statusbar.1 cget -text] [ptr_first $b] [expr {[font measure $f $upto] <= 677}]] \
      [list [b2102 {See the Command window: 'a_bench_with_a_long_name.sch' shows this @W@'s own edits; its autosave file is not this @W@'s.}] 1 1]
    xschem set_modify 0
  }
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
catch {file attributes $::TBB -permissions 0644}
catch {fresh}
catch {xschem set_modify 0}
rename ::exit {} ; rename ::t_real_exit ::exit
t_finish
