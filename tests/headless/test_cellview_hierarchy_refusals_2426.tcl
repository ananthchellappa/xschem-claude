# issue 2426: the Cellview window (`cellview`) and the Hierarchy window (`traversal`) refuse in
# one plain sentence, keep their windows, the sheet and the typed lines.
#
#   CH2426-C*  the Cellview window's `Sch` and `Update` in a read-only window, and for a symbol
#              whose file cannot be written: Tk's error box came (or the save's alert, about
#              edits that were not there), and the symbol stood under the sheet's title
#   CH2426-H*  the Hierarchy window's `Upd`: refused after the window was destroyed (autosave
#              off, an unsaved wire); on a sheet whose file cannot be written
#   CH2426-T*  `Upd` of one row makes the window again: lines typed in other rows stay
# Each cure a sentence names is followed. The buttons are pressed by `invoke`; an error a
# button raises (what Tk's error box shows) is caught and is part of the row. A display suite.
# Run: tests/headless/run_suites.sh [--logdir] test_cellview_hierarchy_refusals_2426
set ::autosave_backup 0
source [file join [file dirname [info script]] scratch.tcl]
set fail 0 ; set npass 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$want}) : FAIL" ; incr fail }
}
proc ch_done {} {
  global fail npass
  if {$fail == 0} { puts "OVERALL: ok ($npass checks)" ; puts "RESULT: ALL PASS ($npass checks)" } \
  else { puts "RESULT: $fail FAILED of [expr {$fail + $npass}]" }
  exit [expr {$fail != 0}]
}
if {![info exists ::has_x] || !$::has_x} {
  puts "skip: CH2426-C, CH2426-H, CH2426-T -- the two windows need a display (the display arm runs them)"
  ch_done
}

set W [test_scratch refusals2426]
set L $W/colib ; file mkdir $L
proc ch_put {f t} { catch {file attributes $f -permissions 0644} ; set h [open $f w] ; puts -nonewline $h $t ; close $h }
proc ch_get {f} { set h [open $f] ; set t [read $h] ; close $h ; return $t }
set H "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}\n"
proc ch_sym {{extra {}}} {
  return "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"\n$extra}\nV {}\nS {}\nF {}\nE {}\nL 4 0 0 40 0 {}\nB 5 -2.5 -2.5 2.5 2.5 {name=a dir=inout}\n"
}
# tf.sch: a wire, x1 of sa (its text in the symbol), x4 and x5 of sd, x6 of se, x7 of sw, whose
# sheet holds x1 of sd; tg.sch: x9 whose schematic is tf.sch
proc ch_fixture {} {
  global L H
  ch_put $L/sa.sym [ch_sym "spice_sym_def=\".subckt sa a\nR1 a 0 1k\n.ends\"\n"]
  foreach s {sd se sw tf} { ch_put $L/$s.sym [ch_sym] }
  foreach s {sd sd2 se se2 sw2} { ch_put $L/$s.sch "${H}C {devices/iopin.sym} 0 0 0 0 {name=p1 lab=a}\n" }
  ch_put $L/sw.sch "${H}C {devices/iopin.sym} 0 0 0 0 {name=p1 lab=a}\nC {colib/sd.sym} 300 0 0 0 {name=x1}\n"
  set t "${H}N 0 50 100 50 {lab=w}\n" ; set y 0
  foreach {i c} {x1 sa x4 sd x5 sd x6 se x7 sw} { append t "C {colib/$c.sym} 300 $y 0 0 {name=$i}\n" ; incr y 200 }
  ch_put $L/tf.sch $t
  ch_put $L/tg.sch "${H}C {colib/tf.sym} 300 0 0 0 {name=x9}\n"
}
set XSCHEM_LIBRARY_PATH $XSCHEM_LIBRARY_PATH:$W
rename tk_messageBox ch_box ; rename alert_ ch_alert ; rename editdata ch_editdata
proc tk_messageBox {args} { lappend ::boxes [list [dict get $args -parent] [dict get $args -message]] ; return ok }
proc alert_ {args} { lappend ::boxes [list alert [lindex $args 0]] ; return 1 }
# the editor: OK with the text edited, or, opened for reading, its sentence
proc editdata {data title {wrap none} {ro 1} {reads {}}} {
  if {$reads ne {}} { lappend ::boxes [list editor $reads] ; return $data }
  lappend ::boxes {editor OK}
  uplevel #0 $::meanwhile
  return [string map {1k 2k} $data]
}
set meanwhile {}
proc ch_walk {w} { set r $w ; foreach k [expr {[winfo exists $w] ? [winfo children $w] : {}}] { set r [concat $r [ch_walk $k]] } ; return $r }
# the button or the Entry of a row, found by the row's first labels: in the Cellview window the
# symbol, in the Hierarchy window the instance (with its stars) and the symbol
proc ch_row {top labels what} {
  foreach f [ch_walk $top] {
    if {![winfo exists $f] || [winfo class $f] ne {Frame}} continue
    set l {} ; set hit {}
    foreach k [winfo children $f] {
      switch -- [winfo class $k] {
        Label  { lappend l [string trim [$k cget -text] { *}] }
        Entry  { if {$what eq {Entry}} { set hit $k } }
        Button { if {[$k cget -text] eq $what} { set hit $k } }
      }
    }
    if {$l eq $labels && $hit ne {}} { return $hit }
  }
  return {}
}
proc ch_line {top labels} { set e [ch_row $top $labels Entry] ; if {$e eq {}} { return {no row} } ; return [$e get] }
proc ch_type {top labels v} { set e [ch_row $top $labels Entry] ; if {$e eq {}} { return } ; $e delete 0 end ; $e insert 0 $v }
# pressed: {raised? what came}
proc ch_press {b} {
  set ::boxes {}
  set rc [catch {uplevel #0 [list $b invoke]} e]
  update
  return [list [expr {$rc ? "RAISED $e" : {}}] $::boxes]
}
proc ch_title {} { return [string map {{xschem [3] - } {} {xschem - } {}} [regsub {^xschem \[\d+\] - } [wm title .] {}]] }
# the sheet in the window: its name, unsaved, read-only, instances, wires, level, the title
proc ch_sheet {} {
  return [list [file tail [xschem get schname]] [xschem get modified] [xschem get readonly] \
    [xschem get instances] [xschem get wires] [xschem get currsch] [ch_title]]
}
proc ch_files {} { set o {} ; foreach f {sa.sym sd.sym se.sym sw.sym tf.sch sw.sch} { lappend o [ch_get $::L/$f] } ; return $o }
proc ch_open {{f tf.sch}} {
  catch {destroy .cv} ; catch {destroy .trav}
  xschem set_modify 0 ; ch_fixture ; xschem load $::L/$f ; set ::files0 [ch_files] ; set ::boxes {}
}
proc ch_same {} { return [expr {[ch_files] eq $::files0}] }
set RO {tf.sch 0 1 5 1 0 {tf.sch (read-only)}}
set RW {tf.sch 0 0 5 1 0 tf.sch}
set cSA {colib/sa.sym} ; set cSD {colib/sd.sym} ; set cSE {colib/se.sym}
set roSay "the window of tf.sch is read-only"
set mk "make it editable (Edit > Make Editable), then press"

# ---- C: the Cellview window
ch_open ; xschem set readonly 1 ; cellview
set r [ch_press [ch_row .cv $cSA Sch]]
check {CH2426-C1 Sch in a read-only window: the editor opens for reading with the sentence that names the cure; no error, the sheet in the window, no file written} \
  [list $r [ch_sheet] [ch_same]] \
  [list [list {} [list [list editor "Read only: $roSay. Close this window, $mk Sch again to change this text."]]] $RO 1]
xschem set readonly 0
set r [ch_press [ch_row .cv $cSA Sch]]
check {CH2426-C2 made editable, Sch again: the edit is in the symbol's file and the sheet in the window} \
  [list $r [ch_sheet] [regexp {R1 a 0 2k} [ch_get $L/sa.sym]]] [list {{} {{editor OK}}} $RW 1]

ch_open ; cellview
set meanwhile {xschem set readonly 1}
set r [ch_press [ch_row .cv $cSA Sch]]
set meanwhile {}
check {CH2426-C3 the window made read-only while the editor stood, then OK: one sentence, nothing written, the sheet in the window} \
  [list $r [ch_sheet] [ch_same]] \
  [list [list {} [list {editor OK} [list .cv "NOT saved: $roSay, and the text typed in the editor is not kept; $mk Sch again."]]] $RO 1]

ch_open ; xschem set readonly 1 ; cellview
ch_type .cv $cSD colib/sd2.sch ; ch_type .cv $cSE colib/se2.sch
set r [ch_press .cv.bottom.update]
check {CH2426-C4 Update with two changed lines in a read-only window: ONE sentence, both lines as typed, the sheet in the window, no file written} \
  [list $r [ch_sheet] [ch_same] [ch_line .cv $cSD] [ch_line .cv $cSE]] \
  [list [list {} [list [list .cv "NOT changed: $roSay; $mk Update again (the changed lines of the Cellview window are left as typed)."]]] $RO 1 colib/sd2.sch colib/se2.sch]
xschem set readonly 0
set r [ch_press .cv.bottom.update]
check {CH2426-C5 made editable, Update again: both lines are in the symbols' files} \
  [list $r [ch_sheet] [regexp {schematic=colib/sd2.sch} [ch_get $L/sd.sym]] [regexp {schematic=colib/se2.sch} [ch_get $L/se.sym]]] [list {{} {}} $RW 1 1]

ch_open tg.sch
xschem unselect_all ; xschem select instance 0 ; xschem descend ; xschem set readonly 1
cellview ; ch_type .cv $cSD colib/sd2.sch
set r [list [ch_press [ch_row .cv $cSA Sch]] [ch_press .cv.bottom.update]]
check {CH2426-C6 the same two buttons in a block one level down, opened read-only: a sentence each, the block in the window at its level} \
  [list [lindex $r 0 0] [llength [lindex $r 0 1]] [lindex $r 1 0] [llength [lindex $r 1 1]] [ch_sheet] [ch_same]] \
  [list {} 1 {} 1 {tf.sch 0 1 5 1 1 {tf.sch (read-only)}} 1]

ch_open ; cellview
foreach s {sa sd se} { file attributes $L/$s.sym -permissions 0444 }
if {[file writable $L/sa.sym]} {
  puts "skip: CH2426-C7, CH2426-C8, CH2426-H4 -- this user writes a file of mode 0444 (root)"
} else {
  set r [ch_press [ch_row .cv $cSA Sch]]
  check {CH2426-C7 Sch where the symbol's file cannot be written: the editor opens for reading and says so; the sheet is not marked unsaved} \
    [list $r [ch_sheet] [ch_same]] \
    [list {{} {{editor {Read only: the file of the symbol sa.sym cannot be written on the disk. Close this window, make the file writable, then press Sch again to change this text.}}}} $RW 1]
  ch_type .cv $cSD colib/sd2.sch ; ch_type .cv $cSE colib/se2.sch ; ch_type .cv {colib/sw.sym} colib/sw2.sch
  set r [ch_press .cv.bottom.update]
  check {CH2426-C8 Update with three changed lines, two of symbols whose files cannot be written: one sentence names the two and their lines stay, the third is applied, the sheet is not marked unsaved} \
    [list $r [ch_sheet] [ch_line .cv $cSD] [ch_line .cv $cSE] [regexp {schematic=} "[ch_get $L/sd.sym][ch_get $L/se.sym]"] [regexp {schematic=colib/sw2.sch} [ch_get $L/sw.sym]]] \
    [list {{} {{.cv {NOT changed: the files of the symbols sd.sym, se.sym cannot be written on the disk; make the files writable, then press Update again (their lines are left as typed).}}}} $RW colib/sd2.sch colib/se2.sch 0 1]
}
# a save that raises for a reason nobody asked about before it
ch_open ; cellview
rename xschem ch_xschem
proc xschem {args} { if {$args eq {save fast}} { error {no save today} } ; uplevel 1 [list ch_xschem {*}$args] }
set r [ch_press [ch_row .cv $cSA Sch]]
rename xschem {} ; rename ch_xschem xschem
check {CH2426-C9 whatever stops the save in the symbol: the sheet is read again, its mark as it was, and the reason is said} \
  [list $r [ch_sheet] [ch_same]] [list {{} {{editor OK} {.cv {NOT saved: no save today}}}} $RW 1]
catch {destroy .cv}

# ---- H: the Hierarchy window refused
set h4 {x4 colib/sd.sym} ; set h5 {x5 colib/sd.sym} ; set h6 {x6 colib/se.sym} ; set h7 {x7 colib/sw.sym} ; set h71 {x1 colib/sd.sym}
set notagain "The Hierarchy window is NOT made again: the sheet tf.sch has unsaved edits that no autosave file holds; save it, then press Upd again."
ch_open ; traversal
xschem wire 0 500 100 500
ch_type .trav $h6 colib/typed.sch
set id [winfo id .trav]
set r [ch_press [ch_row .trav $h4 Upd]]
check {CH2426-H1 autosave off, an unsaved wire, Upd in a row whose line was not changed: one sentence over the window, the SAME window stands, a line typed in another row too, the wire and its mark are there} \
  [list $r [winfo exists .trav] [expr {[winfo exists .trav] && [winfo id .trav] eq $id}] [ch_line .trav $h6] [ch_sheet] [ch_same]] \
  [list [list {} [list [list .trav $notagain]]] 1 1 colib/typed.sch {tf.sch 1 0 5 2 0 tf.sch*} 1]
xschem save
set r [ch_press [ch_row .trav $h4 Upd]]
check {CH2426-H2 the sheet saved, Upd again: the window is made again, with the typed line} \
  [list $r [winfo exists .trav] [ch_line .trav $h6] [ch_sheet]] [list {{} {}} 1 colib/typed.sch {tf.sch 0 0 5 2 0 tf.sch}]
set ::autosave_backup 1
ch_open ; traversal
xschem wire 0 500 100 500
ch_type .trav $h6 colib/typed.sch
set r [ch_press [ch_row .trav $h4 Upd]]
check {CH2426-H3 the same with the autosave on: the window is made again as before, the wire and its mark are there, the typed line too} \
  [list $r [winfo exists .trav] [ch_line .trav $h6] [ch_sheet] [ch_same]] [list {{} {}} 1 colib/typed.sch {tf.sch 1 0 5 2 0 tf.sch*} 1]
xschem save
set ::autosave_backup 0
ch_open ; file attributes $L/tf.sch -permissions 0444
if {![file writable $L/tf.sch]} {
  xschem load $L/tf.sch ; traversal
  ch_type .trav $h4 colib/sd2.sch
  set r [ch_press [ch_row .trav $h4 Upd]]
  set s1 [ch_sheet] ; set l1 [ch_line .trav $h4] ; set same [ch_same]
  file attributes $L/tf.sch -permissions 0644
  xschem set readonly 0 ;# Edit > Make Editable
  set r2 [ch_press [ch_row .trav $h4 Upd]]
  check {CH2426-H4 Upd with a changed line where the sheet's file cannot be written: one sentence, the line as typed; the file made writable and the window editable, Upd again: the line is applied} \
    [list $r $s1 $l1 $same $r2 [ch_line .trav $h4] [regexp {name=x4 *\n?schematic=colib/sd2.sch} [ch_get $L/tf.sch]]] \
    [list {{} {{.trav {NOT changed: the file of the sheet tf.sch cannot be written on the disk; make the file writable and the window editable (Edit > Make Editable), then press Upd again (the line of x4 is left as typed).}}}} $RO colib/sd2.sch 1 {{} {}} colib/sd2.sch 1]
}

# ---- T: the typed lines of the other rows
ch_open ; traversal
ch_type .trav $h4 colib/sd2.sch ; ch_type .trav $h5 colib/typed.sch ; ch_type .trav $h71 colib/below.sch
set r [ch_press [ch_row .trav $h4 Upd]]
check {CH2426-T1 Upd of x4 is applied; the lines typed for x5 and for x1 inside x7 stay as typed, the rows nobody typed in read as the sheet says, and nothing typed was written} \
  [list $r [ch_line .trav $h4] [ch_line .trav $h5] [ch_line .trav $h71] [ch_line .trav $h6] [regexp -all {schematic=} [ch_get $L/tf.sch]] [regexp {schematic=} [ch_get $L/sw.sch]]] \
  {{{} {}} colib/sd2.sch colib/typed.sch colib/below.sch colib/se.sch 1 0}
ch_type .trav $h5 colib/sd2.sch
set r [ch_press [ch_row .trav $h5 Upd]]
check {CH2426-T2 then Upd of x5: its line is applied to x5, and the line for x1 inside x7 still stands} \
  [list $r [ch_line .trav $h5] [ch_line .trav $h71] [regexp -all {schematic=colib/sd2.sch} [ch_get $L/tf.sch]]] {{{} {}} colib/sd2.sch colib/below.sch 2}
ch_type .trav $h7 colib/sw2.sch
set r [ch_press [ch_row .trav $h7 Upd]]
check {CH2426-T3 Upd of x7 to a schematic with no block in it: the row of x1 inside is gone, and its typed line is said} \
  [list $r [ch_line .trav $h71]] \
  {{{} {{.trav {Typed and not applied, and not in the window any more, because the device is not there now or its name is there twice: x7.x1: colib/below.sch}}}} {no row}}
ch_open tg.sch
xschem unselect_all ; xschem select instance 0 ; xschem descend
traversal
ch_type .trav $h4 colib/sd2.sch ; ch_type .trav $h71 colib/below.sch
set r [ch_press [ch_row .trav $h4 Upd]]
check {CH2426-T4 the window made one level down: the same (the sheet stays one level down after an applied line, issue 2442)} \
  [list $r [ch_line .trav $h4] [ch_line .trav $h71] [xschem get currsch]] {{{} {}} colib/sd2.sch colib/below.sch 1}
ch_open ; ch_put $L/tf.sch [string map {name=x5 name=x4} [ch_get $L/tf.sch]] ; xschem load $L/tf.sch
traversal
set twins {}
foreach f [winfo children .trav.center.f.scrl] { if {[string trim [$f.i cget -text]] eq {x4}} { lappend twins $f.s } }
catch { [lindex $twins 1] delete 0 end ; [lindex $twins 1] insert 0 colib/typed.sch }
set r [ch_press [ch_row .trav $h6 Upd]]
set now {}
foreach f [winfo children .trav.center.f.scrl] { if {[string trim [$f.i cget -text]] eq {x4}} { lappend now [$f.s get] } }
check {CH2426-T5 two devices of one name: the typed line is put into neither, and is said} \
  [list [llength $twins] [lindex $r 0] [llength [lindex $r 1]] [string match {*x4: colib/typed.sch} [lindex $r 1 0 1]] $now] {2 {} 1 1 {colib/sd.sch colib/sd.sch}}

catch {destroy .trav} ; catch {destroy .cv}
foreach p {tk_messageBox alert_ editdata} o {ch_box ch_alert ch_editdata} { rename $p {} ; rename $o $p }
foreach f [glob -nocomplain $L/*] { catch {file attributes $f -permissions 0644} }
xschem set_modify 0
ch_done
