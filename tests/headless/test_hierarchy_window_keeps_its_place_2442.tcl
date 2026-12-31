# issue 2442: the Hierarchy window (`traversal`) keeps its place: in the hierarchy, on the
# screen, and its long names are read; and what else was met in it and the Cellview window.
#
#   HP2442-P*  `Upd` one or more levels down: the sheet stays on its level, the way up is there
#   HP2442-N*  the row of a device that is no block: nothing is written on it, no empty tab
#   HP2442-S*  the subcircuit text a row names and shows is the one the netlist holds
#   HP2442-M*  the window does not move at `Upd` and `Update`, nor when it is opened again
#   HP2442-W*  long names: wide enough where the screen has the room, a scrollbar where not
# The files are compared byte for byte. The buttons are pressed by `invoke`; an error a button
# raises (what Tk's error box shows) is caught and is part of the row. A display suite.
# Run: tests/headless/run_suites.sh [--logdir] test_hierarchy_window_keeps_its_place_2442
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
  puts "skip: HP2442-P, HP2442-N, HP2442-S, HP2442-M, HP2442-W -- the two windows need a display (the display arm runs them)"
  ch_done
}

set W [test_scratch place2442]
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
  # tz.sch: another sheet, its blocks in other rows
  ch_put $L/tz.sch "${H}C {colib/se.sym} 0 0 0 0 {name=x1}\nC {colib/sw.sym} 0 200 0 0 {name=x2}\n"
  ch_put $L/tg.sch "${H}C {colib/tf.sym} 300 0 0 0 {name=x9}\n"
}
set XSCHEM_LIBRARY_PATH $XSCHEM_LIBRARY_PATH:$W
rename tk_messageBox ch_box ; rename alert_ ch_alert ; rename editdata ch_editdata
proc tk_messageBox {args} { lappend ::boxes [list [dict get $args -parent] [dict get $args -message]] ; return ok }
proc alert_ {args} { lappend ::boxes [list alert [lindex $args 0]] ; return 1 }
proc ask_save {args} { lappend ::boxes {ask_save} ; return yes }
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
    # (by name: the order of the children is the one they are stacked in)
    foreach k [lsort [winfo children $f]] {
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
proc ch_files {} { set o {} ; foreach f {sa.sym sd.sym se.sym sw.sym tf.sch sw.sch tz.sch} { lappend o [ch_get $::L/$f] } ; return $o }
proc ch_open {{f tf.sch}} {
  catch {destroy .cv} ; catch {destroy .trav}
  xschem set_modify 0 ; ch_fixture ; xschem load $::L/$f ; set ::files0 [ch_files] ; set ::boxes {}
}
proc ch_same {} { return [expr {[ch_files] eq $::files0}] }
set cSA {colib/sa.sym} ; set cSD {colib/sd.sym} ; set cSE {colib/se.sym} ; set cSW {colib/sw.sym}
# the files that differ from the fixture
proc ch_diff {} {
  set o {}
  foreach f {sa.sym sd.sym se.sym sw.sym tf.sch sw.sch tz.sch} was $::files0 { if {[ch_get $::L/$f] ne $was} { lappend o $f } }
  return $o
}
proc ch_mark {} { set ::files0 [ch_files] }
proc ch_names {f} { return [regexp -inline -all {schematic=[^\s\}]+} [ch_get $::L/$f]] }
# the sheet in the first tab, the sheet `f` in a second one
proc ch_tab {f} { xschem load_new_window $::L/$f ; update ; set ::tab2 [xschem get current_win_path] }
proc ch_to {win} { xschem new_schematic switch $win ; update }
proc ch_untab {} {
  if {![info exists ::tab2]} return
  ch_to $::tab2 ; xschem set_modify 0 ; xschem new_schematic destroy $::tab2 {} ; unset ::tab2
  ch_to .drw
}
proc ch_drop {inst} { xschem unselect_all ; xschem select instance $inst ; xschem delete ; xschem save }
# the window in front and its sheet
proc ch_front {} { return [list [xschem get current_win_path] [file tail [xschem get schname]]] }
proc ch_rows {} {
  set o {}
  foreach f [ch_walk .cv] {
    if {[winfo exists $f] && [winfo class $f] eq {Entry}} { lappend o [$f get] }
  }
  return $o
}
set upd .cv.bottom.update
set h4 {x4 colib/sd.sym} ; set h6 {x6 colib/se.sym} ; set hd {x1 colib/sd.sym}
proc ch_place {} { return [list [file tail [xschem get schname]] [xschem get currsch] [xschem get sch_path] [xschem get modified] [xschem get readonly]] }
proc ch_view {} { return [list [xschem get xorigin] [xschem get yorigin] [xschem get zoom]] }
proc ch_down {inst} { xschem unselect_all ; xschem select instance $inst ; xschem descend ; update }

# ---- P: the place in the hierarchy
ch_open tg.sch ; ch_down x9
xschem set readonly 0 ; xschem zoom_in ; set v [ch_view]
traversal ; ch_type .trav $h4 colib/sd2.sch
set r [ch_press [ch_row .trav $h4 Upd]]
check {HP2442-P1 one level down, Upd of a changed line: applied, the sheet is still one level down with its view and title, and the way up shows the sheet above (it was made the top sheet and the way up was gone)} \
  [list $r [ch_diff] [ch_names tf.sch] [ch_place] [ch_title] [expr {$v eq [ch_view]}] [ch_line .trav $h4] [xschem go_back] [ch_place]] \
  {{{} {}} tf.sch schematic=colib/sd2.sch {tf.sch 1 .x9. 0 0} tf.sch 1 colib/sd2.sch {} {tg.sch 0 . 0 0}}

ch_open tg.sch ; ch_down x9 ; xschem set readonly 1
traversal ; ch_type .trav $h4 colib/sd2.sch
set r [ch_press [ch_row .trav $h4 Upd]] ; set d [ch_diff] ; set p [ch_place]
xschem set readonly 0
set r2 [ch_press [ch_row .trav $h4 Upd]]
check {HP2442-P2 the block one level down is read-only: Upd says so and nothing moves; the window made editable as the sentence says, Upd again: applied, still one level down, the way up is there} \
  [list [lindex $r 0] [string match {*is read-only; make it editable*} [lindex $r 1 0 1]] $d $p $r2 [ch_diff] [ch_place] [xschem go_back] [ch_place]] \
  {{} 1 {} {tf.sch 1 .x9. 0 1} {{} {}} tf.sch {tf.sch 1 .x9. 0 0} {} {tg.sch 0 . 0 0}}
ch_open tg.sch ; ch_down x9 ; xschem set readonly 1
traversal ; set r [ch_press [ch_row .trav $h4 Upd]]
check {HP2442-P3 a read-only block one level down, Upd in a row nobody typed in: no word, the level and the mode stay} \
  [list $r [ch_diff] [ch_place]] {{{} {}} {} {tf.sch 1 .x9. 0 1}}

ch_open tg.sch ; ch_down x9 ; xschem set readonly 0
traversal ; ch_type .trav $hd colib/sd2.sch
set r [ch_press [ch_row .trav $hd Upd]]
check {HP2442-P4 one level down, the changed line is of a device on a sheet BELOW: that sheet's file names the schematic, the window stays on its own sheet and level} \
  [list $r [ch_diff] [ch_names sw.sch] [ch_place] [xschem go_back] [ch_place]] \
  {{{} {}} sw.sch schematic=colib/sd2.sch {tf.sch 1 .x9. 0 0} {} {tg.sch 0 . 0 0}}

ch_open tg.sch ; ch_down x9 ; xschem set readonly 0 ; ch_down x7 ; xschem set readonly 0
traversal ; ch_type .trav $hd colib/sd2.sch
set r [ch_press [ch_row .trav $hd Upd]]
set p [ch_place] ; xschem go_back ; set p1 [ch_place] ; xschem go_back
check {HP2442-P5 two levels down: the same, and both ways up} \
  [list $r [ch_diff] $p $p1 [ch_place]] \
  {{{} {}} sw.sch {sw.sch 2 .x9.x7. 0 0} {tf.sch 1 .x9. 0 0} {tg.sch 0 . 0 0}}

ch_open ; traversal ; ch_type .trav $h4 colib/sd2.sch
ch_press [ch_row .trav $h4 Upd]
set a [list [xschem getprop instance x4 schematic] [xschem get modified]]
xschem undo
check {HP2442-P6 `u` after Upd takes the changed schematic back in the window (there was no step to take back)} \
  [list $a [xschem getprop instance x4 schematic] [xschem get modified] [xschem get instances]] {{colib/sd2.sch 0} {} 1 5}
xschem set_modify 0

set ::autosave_backup 1
ch_open tg.sch ; xschem wire 0 500 100 500 ; ch_down x9 ; xschem set readonly 0
traversal ; ch_type .trav $h4 colib/sd2.sch
set r [ch_press [ch_row .trav $h4 Upd]] ; set p [ch_place] ; xschem go_back
check {HP2442-P7 a wire not saved on the sheet above (the autosave holds it), Upd one level down: applied, and the way up shows the sheet above with its wire, not saved} \
  [list $r [ch_diff] $p [lrange [ch_place] 0 3] [xschem get wires]] {{{} {}} tf.sch {tf.sch 1 .x9. 0 0} {tg.sch 0 . 1} 1}
xschem save ; set ::autosave_backup 0
catch {destroy .trav}

# the save of the applied line fails (answers 0), as on a full disk
ch_open ; xschem wire 0 500 100 500 ; xschem save ; ch_mark
traversal ; ch_type .trav $h4 colib/sd2.sch
rename xschem ch_xschem
proc xschem {args} { if {$args eq {save fast}} { return 0 } ; return [uplevel 1 [list ch_xschem {*}$args]] }
set r [ch_press [ch_row .trav $h4 Upd]]
rename xschem {} ; rename ch_xschem xschem
lappend r [ch_diff] [ch_line .trav $h4] [xschem getprop instance x4 schematic] [xschem get modified] [xschem get wires]
xschem undo ; lappend r [xschem get wires] [xschem get instances]
xschem redo ; lappend r [xschem get wires]
check {HP2442-P8 the save of an applied line fails: the line stays as typed, the sheet is as it was and not marked, and the first `u` takes back the last wire that was drawn, not a step of the press} \
  $r {{} {} {} colib/sd2.sch {} 0 2 1 5 2}
xschem set_modify 0 ; catch {destroy .trav}

# ---- N: a device that is no block (its symbol sr.sym is of type resistor)
ch_put $L/sr.sym [string map {type=subcircuit type=resistor} [ch_sym]]
proc ch_devices {} {
  ch_open
  ch_put $::L/tf.sch "[ch_get $::L/tf.sch]C {colib/sr.sym} 0 -200 0 0 {name=R1}\nC {colib/sr.sym} 0 -400 0 0 {name=R2 schematic=colib/sd.sch}\n"
  xschem load $::L/tf.sch ; ch_mark ; traversal 0
}
set r1 {R1 colib/sr.sym} ; set r2 {R2 colib/sr.sym}
ch_devices
check {HP2442-N1 Upd in the row of a device that is no block and names a schematic of its own, nothing typed: no file is written} \
  [list [ch_line .trav $r2] [ch_press [ch_row .trav $r2 Upd]] [ch_diff]] {{} {{} {}} {}}
ch_type .trav $r1 colib/sd2.sch
set r [ch_press [ch_row .trav $r1 Upd]]
check {HP2442-N2 a schematic typed there, Upd: one sentence, nothing is written, the line as typed (it was written on the device, and the row was empty again with no word)} \
  [list $r [ch_diff] [ch_line .trav $r1]] \
  [list {{} {{.trav {NOT changed: R1 is no block (its symbol is of type resistor): xschem does not go down into it, whatever schematic it names; to write the attribute all the same select it on the sheet tf.sch, then q (Properties > Edit) (the line of R1 is left as typed).}}}} {} colib/sd2.sch]
ch_type .trav $r1 {}
set n [llength [xschem windows]]
set r [ch_press [ch_row .trav $r1 Sch]]
check {HP2442-N3 Sch there: one sentence, no tab is opened (an empty untitled sheet came)} \
  [list $r [expr {[llength [xschem windows]] - $n}]] \
  [list {{} {{.trav {NOT opened: R1 is no block (its symbol is of type resistor): there is no way down into it.}}}} 0]
if {[xschem get current_win_path] ne {.drw}} { set tab2 [xschem get current_win_path] ; ch_untab }

# a primitive with a schematic (sp), one with none (sq), a symbol whose file is not there (nofile)
foreach s {sp sq} { ch_put $L/$s.sym [string map {type=subcircuit type=primitive} [ch_sym]] }
ch_put $L/sp.sch [ch_get $L/sd.sch]
ch_open
ch_put $L/tf.sch "[ch_get $L/tf.sch]C {colib/sp.sym} 0 -200 0 0 {name=P1}\nC {colib/sq.sym} 0 -400 0 0 {name=P2}\nC {colib/nofile.sym} 0 -600 0 0 {name=Z1}\n"
xschem load $L/tf.sch ; ch_mark ; traversal 0
set p1 {P1 colib/sp.sym} ; set p2 {P2 colib/sq.sym} ; set z1 {Z1 colib/nofile.sym}
rename by_hand ch_by_hand
proc by_hand {s} { lappend ::boxes [list open [file tail [lindex [uplevel 1 [list subst $s]] end]]] }
set r [list [ch_line .trav $p1] [ch_press [ch_row .trav $p1 Sch]]]
ch_type .trav $p1 colib/sd2.sch
lappend r [ch_press [ch_row .trav $p1 Upd]] [ch_diff] [ch_names tf.sch] [ch_line .trav $p1]
ch_type .trav $p2 colib/se2.sch
lappend r [ch_press [ch_row .trav $p2 Upd]] [ch_line .trav $p2]
foreach i {P1 P2} { ch_down $i ; lappend r [ch_front] ; xschem go_back }
check {HP2442-N4 a primitive is gone down into as a block is: its row names its schematic and Sch opens it, Upd of a typed line is applied and shown, also for one that had none, and the way down follows it} \
  $r {colib/sp.sch {{} {{open sp.sch}}} {{} {}} tf.sch schematic=colib/sd2.sch colib/sd2.sch {{} {}} colib/se2.sch {.drw sd2.sch} {.drw se2.sch}}
ch_open ; ch_put $L/tf.sch "[ch_get $L/tf.sch]C {colib/sq.sym} 0 -400 0 0 {name=P2}\nC {colib/nofile.sym} 0 -600 0 0 {name=Z1}\n"
xschem load $L/tf.sch ; ch_mark ; traversal 0
set r [list [ch_press [ch_row .trav $p2 Sch]] [ch_press [ch_row .trav $z1 Sch]]]
ch_type .trav $z1 colib/sd2.sch
lappend r [ch_press [ch_row .trav $z1 Upd]] [ch_diff] [ch_line .trav $z1]
rename by_hand {} ; rename ch_by_hand by_hand
check {HP2442-N5 Sch of a primitive that has no schematic says so; a symbol that is not found is said to be not found, at Sch and at Upd, and nothing is written} \
  $r [list {{} {{.trav {NOT opened: P2 is a primitive and has no schematic.}}}} {{} {{.trav {NOT opened: the symbol nofile.sym of Z1 is not found.}}}} \
    {{} {{.trav {NOT changed: the symbol nofile.sym of Z1 is not found; put its file back or place another symbol, then press Upd again (the line of Z1 is left as typed).}}}} {} colib/sd2.sch]
catch {destroy .trav}

# ---- S: a text of its own on the symbol, on the instance, on both
rename editdata ch_ed2
proc editdata {data title {wrap none} {ro 1} {reads {}}} { lappend ::boxes [list $title $data] ; return $data }
proc ch_text {sym attrs} {
  catch {destroy .trav} ; catch {destroy .cv} ; xschem set_modify 0
  ch_put $::L/tb.sch "${::H}C {colib/$sym.sym} 300 0 0 0 {name=x1$attrs}\n"
  xschem load $::L/tb.sch ; xschem reload_symbols
  set ::netlist_dir $::W ; xschem set netlist_type spice ; xschem netlist
  traversal
  set r [ch_press [ch_row .trav [list x1 colib/$sym.sym] Sch]]
  return [list [ch_line .trav [list x1 colib/$sym.sym]] $r]
}
set own "\nspice_sym_def=\".subckt own a\nRown a 0 3k\n.ends\""
set both [ch_text sa $own] ; set nl [ch_get $W/tb.spice]
check {HP2442-S1 the symbol and the instance both carry a text: the row names the symbol's and says that the instance's is not used (issue 2454), the one its Sch shows and the netlist holds (it named the instance's)} \
  [list $both [string match *R1* $nl] [string match *Rown* $nl]] \
  [list [list {sa defined in symbol spice_sym_def (spice_sym_def of x1 not used: x1 has no schematic attribute)} [list {} [list [list {Symbol spice_sym_def attribute: colib/sa.sym} ".subckt sa a\nR1 a 0 1k\n.ends"]]]] 1 0]
set both [ch_text sa " schematic=foo.sch$own"] ; set nl [ch_get $W/tb.spice]
check {HP2442-S2 the same, and the instance names a schematic of its own: the row names the instance's, the netlist holds it, and Sch shows it (it showed the symbol's)} \
  [list $both [string match *Rown* $nl]] \
  [list [list {foo defined in instance spice_sym_def} [list {} [list [list {Instance spice_sym_def attribute: x1} ".subckt own a\nRown a 0 3k\n.ends"]]]] 1]
ch_open
ch_put $L/sa.sym [ch_sym "spice_sym_def=\"tcleval(.subckt sa a\nR1 a 0 \[expr 1+1\]k\n.ends)\"\n"]
xschem load $L/tf.sch ; xschem reload_symbols
cellview ; set c [ch_press [ch_row .cv $cSA Sch]] ; destroy .cv
traversal ; set h [ch_press [ch_row .trav {x1 colib/sa.sym} Sch]]
check {HP2442-S3 a text that is worked out by a Tcl expression: the Sch of both windows shows the same text, the one that is written on the symbol (the Hierarchy window's showed it worked out, of another length)} \
  [list [lindex $h 1 0 1] [expr {[lindex $h 1 0 1] eq [lindex $c 1 0 1]}]] [list "tcleval(.subckt sa a\nR1 a 0 \[expr 1+1\]k\n.ends)" 1]
rename editdata {} ; rename ch_ed2 editdata

# ---- M: the place on the screen
proc ch_at {w} { update ; after 300 ; update ; after 200 ; update ; return [list [winfo rootx $w] [winfo rooty $w] [winfo width $w]] }
set g0 [wm geometry .] ; wm geometry . 600x500+0+0 ; update ; after 300 ; update
ch_open ; unset -nocomplain traversal(geom) ; traversal
set p0 [ch_at .trav] ; set id [winfo id .trav] ; set p {}
foreach k {1 2 3} { ch_press [ch_row .trav $h4 Upd] ; lappend p [expr {[ch_at .trav] eq $p0}] }
wm geometry .trav 900x150+300+250 ; set p1 [ch_at .trav]
foreach k {1 2} { ch_press [ch_row .trav $h6 Upd] ; lappend p [expr {[ch_at .trav] eq $p1}] }
check {HP2442-M1 Upd three times in a Hierarchy window nobody moved, twice in one that was moved and drawn narrower: it stays where it is and as wide, and it is the same window (it went down by a title bar each time)} \
  [list $p [expr {$p0 ne $p1}] [expr {[winfo id .trav] eq $id}]] {{1 1 1 1 1} 1 1}
set p {}
event generate .trav <Escape> ; update ; lappend p [winfo exists .trav] ; traversal ; lappend p [expr {[ch_at .trav] eq $p1}]
event generate .trav <Escape> ; update ; traversal ; lappend p [expr {[ch_at .trav] eq $p1}]
check {HP2442-M2 closed by Escape and opened again, twice: where it stood} $p {0 1 1}
wm geometry .trav 900x150+350+280 ; set p2 [ch_at .trav]
uplevel #0 [wm protocol .trav WM_DELETE_WINDOW] ; set e [winfo exists .trav] ; catch {destroy .trav} ; traversal
check {HP2442-M3 moved, closed by its corner and opened again: where it stood} [list $e [expr {[ch_at .trav] eq $p2}]] {0 1}
puts "note: the window stood at $p0, $p1, $p2"
destroy .trav
ch_open ; cellview ; set p0 [ch_at .cv] ; set id [winfo id .cv]
ch_drop x1 ; ch_press $upd ; set p [expr {[ch_at .cv] eq $p0}]
wm geometry .cv +300+250 ; set p1 [ch_at .cv]
ch_drop x6 ; ch_press $upd ; lappend p [expr {[ch_at .cv] eq $p1}]
check {HP2442-M4 the Cellview window whose rows are made again by Update, not moved and moved: where it is, the same window, as tall as its rows} \
  [list $p [expr {[winfo id .cv] eq $id}] [llength [ch_rows]] [expr {[winfo height .cv] <= [lindex [wm maxsize .cv] 1]}]] {{1 1} 1 2 1}
destroy .cv
proc ch_graph {} {
  after 700 { set ::gat [list [winfo rootx .graphdialog] [winfo rooty .graphdialog]] ; .graphdialog.bottom.cancel invoke }
  graph_edit_properties 0 ; if {[winfo exists .graphdialog]} { tkwait window .graphdialog }
  return $::gat
}
xschem set_modify 0 ; xschem load $L/tf.sch ; xschem set rectcolor 2
xschem rect 0 -600 400 -400 -1 {flags=graph}
set gp {} ; foreach k {1 2 3} { lappend gp [ch_graph] }
check {HP2442-M5 the graph's property form, opened three times and left by Cancel: the second and the third at one place (the same fault)} \
  [expr {[lindex $gp 1] eq [lindex $gp 2]}] 1
puts "note: the graph's form stood at $gp"
xschem set_modify 0
wm geometry . $g0 ; update

# ---- W: long names
set LN colib/a_long_symbol_name_of_a_bandgap_reference_with_trim.sym ; set LI x_bandgap_core_of_the_left_channel
# a name is read whole: its label is as wide as its letters (the width a label asks for is the one
# the program gave it, whatever its text) and between its neighbours
proc ch_name {top labels k} {
  set e [ch_row $top $labels Entry] ; if {$e eq {}} { return {no row} }
  set f [winfo parent $e] ; set l {}
  foreach c [winfo children $f] { if {[winfo class $c] eq {Label}} { lappend l $c } }
  set l [lsort $l] ; set n [lindex $l $k]
  set x0 [winfo rootx $f] ; if {$k > 0} { set b [lindex $l [expr {$k - 1}]] ; set x0 [expr {[winfo rootx $b] + [winfo width $b]}] }
  set x1 [expr {$k + 1 < [llength $l] ? [winfo rootx [lindex $l [expr {$k + 1}]]] : [winfo rootx $e]}]
  if {$x1 > [winfo rootx $e]} { set x1 [winfo rootx $e] }
  set a [winfo rootx $n] ; set z [expr {$a + [winfo width $n]}]
  # {its beginning is seen; its end is seen}
  return [list [expr {$a >= $x0}] [expr {[winfo width $n] >= [font measure [$n cget -font] [$n cget -text]] && $z <= $x1}]]
}
proc ch_buttons {top labels} {
  set o {}
  foreach t {Sym Sch Upd} {
    set b [ch_row $top $labels $t] ; if {$b eq {}} { continue }
    lappend o [expr {[winfo ismapped $b] && [winfo width $b] >= [winfo reqwidth $b] && [winfo rootx $b] + [winfo width $b] <= [winfo rootx $top] + [winfo width $top]}]
  }
  return $o
}
proc ch_long {} {
  ch_open ; ch_put $::L/[file tail $::LN] [ch_sym]
  ch_put [file rootname $::L/[file tail $::LN]].sch "${::H}C {devices/iopin.sym} 0 0 0 0 {name=p1 lab=a}\n"
  ch_put $::L/tf.sch "[ch_get $::L/tf.sch]C {$::LN} 900 0 0 0 {name=$::LI}\n"
  xschem load $::L/tf.sch
}
proc ch_scroll {w} { return [expr {[winfo exists $w] && [winfo ismapped $w]}] }
set hl [list $LI $LN]
ch_long ; unset -nocomplain traversal(geom) ; traversal ; ch_at .trav
check {HP2442-W1 the Hierarchy window opened: the longest instance and symbol names are read whole (a symbol's name ended at 30 letters in the widest window), the buttons are in view, no scrollbar} \
  [list [ch_name .trav $hl 0] [ch_name .trav $hl 1] [ch_buttons .trav $hl] [ch_scroll .trav.hs]] {{1 1} {1 1} {1 1 1} 0}
wm geometry .trav 700x300 ; ch_at .trav
set a [list [ch_name .trav $hl 1] [ch_buttons .trav $hl] [ch_scroll .trav.hs]]
catch {rows_xview .trav moveto 1.0} ; update
set b [list [ch_name .trav $hl 1] [ch_name .trav $h4 0] [ch_name .trav $h4 1] [ch_buttons .trav $hl]]
event generate .trav <Shift-ButtonPress-4> ; update
set c [ch_name .trav $hl 1]
for {set k 0} {$k < 60} {incr k} { event generate .trav <Shift-ButtonPress-4> } ; update
check {HP2442-W2 drawn to 700 wide: a scrollbar comes; the long name's beginning is seen, moved to the right its end, with the short names of the other rows still whole; Shift and the wheel move it back; the buttons stay in view} \
  [list $a $b $c [ch_name .trav $hl 1]] {{{1 0} {1 1 1} 1} {{0 1} {1 1} {1 1} {1 1 1}} {0 0} {1 0}}
catch {rows_xview .trav moveto 1.0} ; update
ch_type .trav $h4 colib/sd2.sch ; set r [ch_press [ch_row .trav $h4 Upd]] ; ch_at .trav
check {HP2442-W5 the names moved to their ends, Upd of a changed line: they are still there, and the scrollbar with them} \
  [list $r [ch_name .trav $hl 1] [ch_scroll .trav.hs] [expr {[lindex [.trav.hs get] 1] > 0.99}]] {{{} {}} {0 1} 1 1}
wm geometry .trav 1500x300 ; ch_at .trav
check {HP2442-W3 drawn wide again: the scrollbar is gone and the names are whole} \
  [list [ch_name .trav $hl 0] [ch_name .trav $hl 1] [ch_scroll .trav.hs]] {{1 1} {1 1} 0}
destroy .trav ; unset -nocomplain traversal(geom)
rename screen_room ch_room ; proc screen_room {w} { return {0 0 1366 768} }
traversal ; ch_at .trav
set a [list [expr {[winfo width .trav] <= 1366}] [ch_buttons .trav $hl]]
wm geometry .trav 700x110 ; ch_at .trav
set s .trav.bottom.status
set a [list {*}$a [ch_buttons .trav {x1 colib/sa.sym}] [expr {[winfo ismapped $s] && [winfo rooty $s] + [winfo height $s] <= [winfo rooty .trav] + [winfo height .trav]}]]
destroy .trav
cellview ; ch_at .cv
set b [list [expr {[winfo width .cv] <= 1366}] [ch_name .cv $LN 0] [ch_buttons .cv $LN]]
wm geometry .cv 500x90 ; ch_at .cv
set b [list {*}$b [ch_buttons .cv $LN] [ch_scroll .cv.hs] [expr {[winfo ismapped $upd] && [winfo height $upd] >= [winfo reqheight $upd] && [winfo rooty $upd] + [winfo height $upd] <= [winfo rooty .cv] + [winfo height .cv]}]]
rename screen_room {} ; rename ch_room screen_room
check {HP2442-W4 a screen of 1366x768: neither window opens wider than it, and the buttons are in view there and in a window drawn narrow and short} \
  [list $a $b] {{1 {1 1 1} {1 1 1} 1} {1 {1 1} {1 1} {1 1} 1 1}}
destroy .cv
# as wide as the screen and never moved: it stands near the upper left corner, and `wm geometry` answers +0+0
set LN2 colib/[string repeat a_long_name_ 20].sym
wm geometry . 300x100+0+650 ; update ; after 300 ; update
ch_open ; ch_put $L/[file tail $LN2] [ch_sym]
set t [ch_get $L/tf.sch] ; for {set i 0} {$i < 30} {incr i} { append t "C {$LN2} 900 [expr {$i * 100}] 0 0 {name=y$i}\n" }
ch_put $L/tf.sch $t ; xschem load $L/tf.sch
unset -nocomplain traversal(geom) ; traversal ; set a [ch_at .trav] ; set g [wm geometry .trav]
set p {}
foreach k {1 2} { event generate .trav <Escape> ; update ; traversal ; lappend p [expr {[ch_at .trav] eq $a}] }
check {HP2442-M6 a Hierarchy window as wide as the screen and never moved, closed and opened again, twice: where it stood} $p {1 1}
puts "note: it stood at $a (wm geometry $g), then at [ch_at .trav]"
destroy .trav ; wm geometry . $g0
ch_done
