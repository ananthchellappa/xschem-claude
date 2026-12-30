# issue 2432: the Cellview window (`cellview`) and the Hierarchy window (`traversal`) write only
# to the file their row names, and ask every open sheet first.
#
#   CR2432-C*  Cellview: a row was paired with the symbol of its NUMBER, so with a block deleted
#              or another tab in front `Update` wrote each line into the neighbour's symbol file
#   CR2432-H*  Hierarchy: `Upd` with another tab in front, with the file open unsaved in another
#              tab, with the device gone from the sheet
#   CR2432-R*  `Upd` in a read-only window is refused, and the level stays
#   CR2432-W*  the buttons and the line of a row stay in view in a narrow window
# With another sheet in front a press goes to the window the sheet is in first (C5, C6, H1), the
# window of a detached sheet too (C13, H6); the sentence comes where the sheet is not there (C8, H5).
# The files are compared byte for byte. The buttons are pressed by `invoke`; an error a button
# raises (what Tk's error box shows) is caught and is part of the row. A display suite.
# Run: tests/headless/run_suites.sh [--logdir] test_cellview_hierarchy_rows_by_name_2432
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
  puts "skip: CR2432-C, CR2432-H, CR2432-R, CR2432-W -- the two windows need a display (the display arm runs them)"
  ch_done
}

set W [test_scratch rows2432]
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

# ---- C: the Cellview window
ch_open ; cellview
ch_drop x1 ; ch_mark
set r [ch_press $upd]
check {CR2432-C1 a block deleted and the sheet saved, Update with nothing typed: no symbol file is written (three got the schematic of the row beside), no word, the window shows the blocks that are there} \
  [list $r [ch_diff] [ch_rows]] {{{} {}} {} {colib/sd.sch colib/se.sch colib/sw.sch}}
ch_type .cv $cSE colib/se2.sch
set r [ch_press $upd]
check {CR2432-C2 a line typed then, Update: that symbol's file names the schematic, and no other file is written} \
  [list $r [ch_diff] [ch_names se.sym] [ch_line .cv $cSE]] {{{} {}} se.sym schematic=colib/se2.sch colib/se2.sch}

ch_open ; cellview
ch_type .cv $cSD colib/sd2.sch ; ch_type .cv $cSE colib/se2.sch
ch_drop x6 ; ch_mark
set r [ch_press $upd]
check {CR2432-C3 lines typed for two blocks, one of them deleted from the sheet meanwhile: the other is applied, the lost line is said, no other file is written} \
  [list $r [ch_diff] [ch_names sd.sym] [ch_line .cv $cSD] [ch_line .cv $cSE]] \
  [list {{} {{.cv {Typed and not applied, and not in the window any more, because the block is not on the sheet or below it now: colib/se.sym: colib/se2.sch}}}} sd.sym schematic=colib/sd2.sch colib/sd2.sch {no row}]

ch_open tz.sch ; cellview
ch_type .cv $cSE colib/se2.sch
xschem instance colib/sa.sym 600 0 0 0 {name=x8} ; xschem save ; ch_mark
set r [ch_press $upd]
check {CR2432-C4 a block placed with the window up, Update: no error, the typed line is applied to its own symbol, and the new block has a row} \
  [list $r [ch_diff] [ch_names se.sym] [ch_rows]] [list {{} {}} se.sym schematic=colib/se2.sch {{defined in symbol spice_sym_def} colib/sd.sch colib/se2.sch colib/sw.sch}]

ch_open ; cellview
ch_type .cv $cSD colib/sd2.sch
ch_tab tz.sch
set r [ch_press $upd]
check {CR2432-C5 another tab in front, Update: the window's own sheet comes to the front, and the line is applied to its own symbol} \
  [list $r [ch_diff] [ch_names sd.sym] [ch_front]] {{{} {}} sd.sym schematic=colib/sd2.sch {.drw tf.sch}}
ch_to $tab2
set r [ch_press [ch_row .cv $cSA Sch]]
check {CR2432-C6 Sch there in the row of a block whose text is in its symbol: the same, and the text is edited} \
  [list $r [ch_diff] [regexp {R1 a 0 2k} [ch_get $L/sa.sym]] [ch_front]] {{{} {{editor OK}}} {sa.sym sd.sym} 1 {.drw tf.sch}}
ch_to $tab2
rename by_hand ch_by_hand
proc by_hand {s} { lappend ::boxes [list open [file tail [lindex [uplevel 1 [list subst $s]] end]]] }
set r [list [ch_press [ch_row .cv $cSW Sch]] [ch_press [ch_row .cv $cSW Sym]]]
rename by_hand {} ; rename ch_by_hand by_hand
check {CR2432-C7 Sch and Sym there in the row of another block: the row's own schematic and symbol are opened} \
  $r {{{} {{open sw.sch}}} {{} {{open sw.sym}}}}
ch_type .cv $cSE colib/se2.sch ; ch_mark
ch_to $tab2 ; xschem set semaphore 1
set r [ch_press $upd] ; set d [ch_diff]
xschem set semaphore 0
set r2 [ch_press $upd]
check {CR2432-C11 a command in hand in the tab in front, Update: one sentence, no file written; the command ended, Update again: applied} \
  [list $r $d $r2 [ch_diff] [ch_names se.sym]] \
  [list {{} {{.cv {NOT changed: a command is in hand in the window in front; finish it or press Escape there, then press Update again.}}}} {} {{} {}} se.sym schematic=colib/se2.sch]
ch_untab

ch_open ; cellview
ch_type .cv $cSD colib/sd2.sch
xschem load $L/tz.sch
set r [ch_press $upd] ; set d [ch_diff] ; set l [ch_line .cv $cSD]
set r2 [ch_press [ch_row .cv $cSA Sch]]
xschem load $L/tf.sch
set r3 [ch_press $upd]
check {CR2432-C8 the window's tab shows another sheet now, Update, and Sch of a text: one sentence each, no file written, the line as typed; the sheet opened again, Update again: applied} \
  [list $r $d $l $r2 $r3 [ch_diff] [ch_names sd.sym]] \
  [list {{} {{.cv {NOT changed: the Cellview window was made for the sheet tf.sch, and the sheet in front is tz.sch; bring tf.sch to the front, then press Update again.}}}} {} colib/sd2.sch \
    {{} {{.cv {NOT opened: the Cellview window was made for the sheet tf.sch, and the sheet in front is tz.sch; bring tf.sch to the front, then press Sch again.}}}} {{} {}} sd.sym schematic=colib/sd2.sch]

ch_open ; cellview
ch_type .cv $cSD colib/sd2.sch
ch_tab sd.sym ; xschem line 0 20 40 20 ; ch_to .drw
set r [ch_press $upd] ; set d [ch_diff] ; set l [ch_line .cv $cSD]
ch_to $tab2 ; xschem save ; ch_to .drw
set r2 [ch_press $upd]
check {CR2432-C9 the symbol open in another tab with an unsaved line, Update: one sentence, no file written; the symbol saved there, Update again: applied, and the drawn line is in the file} \
  [list $r $d $l $r2 [ch_names sd.sym] [regexp {0 20 40 20} [ch_get $L/sd.sym]]] \
  [list {{} {{.cv {NOT changed: the symbol sd.sym has unsaved edits in another tab or window; save it there, then press Update again (its line is left as typed).}}}} {} colib/sd2.sch {{} {}} schematic=colib/sd2.sch 1]
ch_untab

ch_open ; cellview
ch_put $L/sd.sym [ch_sym "schematic=colib/sd2.sch\n"] ; ch_mark
set r [ch_press $upd]
check {CR2432-C10 a symbol that got another schematic outside the window, Update with nothing typed: the file stays as it is and the row shows it (the window wrote its old line back)} \
  [list $r [ch_diff] [ch_line .cv $cSD]] {{{} {}} {} colib/sd2.sch}

# (the names are looked up from the working folder: there the file was made)
set pwd0 [pwd] ; cd $W
ch_open
ch_put $L/tf.sch [string map {name=x4 "name=x4 schematic=colib/sd2.sch"} [ch_get $L/tf.sch]]
xschem load $L/tf.sch ; ch_mark ; cellview derived_symbols
ch_type .cv colib/sd2.sym colib/se.sch
set r [ch_press $upd]
check {CR2432-C12 a line typed in the row of a symbol that has no file (a placement with a schematic of its own makes it), Update: one sentence, and no file of that name is made} \
  [list $r [file exists $L/sd2.sym] [ch_diff] [ch_line .cv colib/sd2.sym]] \
  [list {{} {{.cv {NOT changed: the symbol sd2.sym has no file of its own; change the schematic attribute on the placement itself (select the block on its sheet, then q) (its line is left as typed).}}}} 0 {} colib/se.sch]
file delete $L/sd2.sym
cd $pwd0

# a sheet in a window of its own; the pointer brings the main window to the front on its way over it
proc ch_detached {} {
  ch_open tz.sch ; ch_tab tf.sch
  set n [xschem get window_number]
  xschem new_schematic detach $::tab2 ; update ; after 300 ; update
  foreach w [xschem windows] { if {[lindex $w 5] == $n} { set ::tab2 [lindex $w 0] } }
  ch_to $::tab2
}
ch_detached ; cellview
ch_type .cv $cSD colib/sd2.sch
ch_to .drw
set r [ch_press $upd]
check {CR2432-C13 the sheet in a window of its own, the main window in front, Update: applied, and that window is current} \
  [list $r [ch_diff] [ch_names sd.sym] [ch_front]] [list {{} {}} sd.sym schematic=colib/sd2.sch [list $tab2 tf.sch]]
destroy .cv ; ch_untab

# ---- H: the Hierarchy window
set h4 {x4 colib/sd.sym} ; set h6 {x6 colib/se.sym} ; set hd {x1 colib/sd.sym}
ch_open ; traversal
ch_type .trav $h4 colib/sd2.sch
xschem wire 0 500 100 500
ch_tab tz.sch
set r [ch_press [ch_row .trav $h4 Upd]]
check {CR2432-H1 a wire not saved in the first tab, another tab in front, Upd of a changed line: that sheet comes to the front, one sentence, no file written (the sheet's file was, under the wire), the line as typed} \
  [list $r [ch_diff] [ch_line .trav $h4] [ch_front]] \
  [list {{} {{.trav {NOT changed: the sheet tf.sch has unsaved edits; save it, then press Upd again (the line of x4 is left as typed).}}}} {} colib/sd2.sch {.drw tf.sch}]
xschem save ; ch_to $tab2
set r [ch_press [ch_row .trav $h4 Upd]]
check {CR2432-H2 saved, the other tab in front again, Upd: the line is applied, the wire is in the file, the window is made again for its own sheet} \
  [list $r [ch_diff] [ch_names tf.sch] [regexp {N 0 500 100 500} [ch_get $L/tf.sch]] [ch_front] [ch_line .trav $h6]] \
  {{{} {}} tf.sch schematic=colib/sd2.sch 1 {.drw tf.sch} colib/se.sch}
ch_type .trav $h6 colib/se2.sch ; ch_mark
xschem load $L/sw.sch
set r [ch_press [ch_row .trav $h6 Upd]]
check {CR2432-H5 the window's tab shows another sheet now, Upd: one sentence, no file written, the line as typed} \
  [list $r [ch_diff] [ch_line .trav $h6]] \
  [list {{} {{.trav {NOT changed: the Hierarchy window was made for the sheet tf.sch, and the sheet in front is sw.sch; bring tf.sch to the front, then press Upd again.}}}} {} colib/se2.sch]
ch_untab

ch_open ; traversal
ch_type .trav $hd colib/sd2.sch
ch_tab sw.sch ; xschem wire 0 500 100 500 ; ch_to .drw
set r [ch_press [ch_row .trav $hd Upd]] ; set d [ch_diff] ; set l [ch_line .trav $hd]
ch_to $tab2 ; xschem save ; ch_to .drw
set r2 [ch_press [ch_row .trav $hd Upd]]
check {CR2432-H3 a sheet below open in another tab with a wire not saved, Upd of a line on it: one sentence that names it, no file written; saved there, Upd again: applied, and the wire is in the file} \
  [list $r $d $l $r2 [ch_names sw.sch] [regexp {N 0 500 100 500} [ch_get $L/sw.sch]]] \
  [list {{} {{.trav {NOT changed: the sheet sw.sch has unsaved edits in another tab or window; save it there, then press Upd again (the line of x1 is left as typed).}}}} {} colib/sd2.sch {{} {}} schematic=colib/sd2.sch 1]
ch_untab

ch_open ; traversal
ch_type .trav $h4 colib/sd2.sch ; ch_type .trav $h6 colib/se2.sch
ch_drop x4 ; ch_mark
set r [ch_press [ch_row .trav $h4 Upd]]
check {CR2432-H4 the device deleted and the sheet saved, Upd of its line: no error, no file written, the lost line is said, the other typed line stays} \
  [list $r [ch_diff] [ch_line .trav $h4] [ch_line .trav $h6] [ch_sheet]] \
  [list {{} {{.trav {Typed and not applied, and not in the window any more, because the device is not there now or its name is there twice: x4: colib/sd2.sch}}}} {} {no row} colib/se2.sch {tf.sch 0 0 4 1 0 tf.sch}]

ch_detached ; traversal
ch_type .trav $h4 colib/sd2.sch
ch_to .drw
set r [ch_press [ch_row .trav $h4 Upd]]
set r1 [list [ch_diff] [ch_names tf.sch] [ch_front]]
ch_type .trav $h6 colib/se2.sch
ch_to .drw
set r2 [ch_press [ch_row .trav $h6 Upd]]
check {CR2432-H6 the sheet in a window of its own, the main window in front at each of two presses of Upd: applied at the first press each time, and that window is current} \
  [list $r $r1 $r2 [ch_diff] [ch_names tf.sch] [ch_front]] \
  [list {{} {}} [list tf.sch schematic=colib/sd2.sch [list $tab2 tf.sch]] {{} {}} tf.sch {schematic=colib/sd2.sch schematic=colib/se2.sch} [list $tab2 tf.sch]]
destroy .trav ; ch_untab

# ---- R: a read-only window
ch_open ; xschem set readonly 1 ; traversal
ch_type .trav $h4 colib/sd2.sch
set r [ch_press [ch_row .trav $h4 Upd]] ; set s [ch_sheet] ; set d [ch_diff] ; set l [ch_line .trav $h4]
xschem set readonly 0
set r2 [ch_press [ch_row .trav $h4 Upd]]
check {CR2432-R1 Upd in a read-only window: one sentence, no file written, the window stays read-only, the line as typed; made editable, Upd again: applied} \
  [list $r $s $d $l $r2 [ch_names tf.sch]] \
  [list {{} {{.trav {NOT changed: the window of tf.sch is read-only; make it editable (Edit > Make Editable), then press Upd again (the line of x4 is left as typed).}}}} {tf.sch 0 1 5 1 0 {tf.sch (read-only)}} {} colib/sd2.sch {{} {}} schematic=colib/sd2.sch]
ch_open tg.sch ; xschem select instance x9 ; xschem descend ; update
xschem set readonly 1 ; traversal
ch_type .trav $h4 colib/sd2.sch
set r [ch_press [ch_row .trav $h4 Upd]]
check {CR2432-R2 the same one level down: the window stays on that level, and the way up is there} \
  [list $r [lrange [ch_sheet] 0 5] [ch_diff] [ch_line .trav $h4] [xschem go_back] [file tail [xschem get schname]]] \
  [list {{} {{.trav {NOT changed: the window of tf.sch is read-only; make it editable (Edit > Make Editable), then press Upd again (the line of x4 is left as typed).}}}} {tf.sch 0 1 5 1 1} {} colib/sd2.sch {} tg.sch]

# ---- W: a narrow window: {the button's right edge inside its window, nothing of it hidden}
proc ch_inside {top b} {
  if {$b eq {}} { return {no button} }
  return [expr {[winfo ismapped $b] && [winfo width $b] >= [winfo reqwidth $b]
    && [winfo rootx $b] + [winfo width $b] <= [winfo rootx $top] + [winfo width $top]}]
}
proc ch_wide {top e} {
  return [expr {$e ne {} && [winfo ismapped $e] && [winfo width $e] >= 300 && [winfo rootx $e] >= [winfo rootx $top]
    && [winfo rootx $e] + [winfo width $e] <= [winfo rootx $top] + [winfo width $top]}]
}
ch_open ; cellview ; wm geometry .cv 500x200 ; update ; after 200 ; update
check {CR2432-W1 the Cellview window 500 wide: Sym and Sch of a row are in view, and its line keeps 300 pixels} \
  [list [winfo width .cv] [ch_inside .cv [ch_row .cv $cSD Sym]] [ch_inside .cv [ch_row .cv $cSD Sch]] [ch_wide .cv [ch_row .cv $cSD Entry]]] {500 1 1 1}
ch_open ; traversal ; wm geometry .trav 700x300 ; update ; after 200 ; update
check {CR2432-W2 the Hierarchy window 700 wide: Sym, Sch and Upd of a row are in view, and its line keeps 300 pixels} \
  [list [winfo width .trav] [ch_inside .trav [ch_row .trav $h4 Sym]] [ch_inside .trav [ch_row .trav $h4 Sch]] [ch_inside .trav [ch_row .trav $h4 Upd]] [ch_wide .trav [ch_row .trav $h4 Entry]]] {700 1 1 1 1}
destroy .trav
# a window nobody moved: its place is the window manager's, and `wm geometry` answers +0+0 for it
proc ch_settle {} { update ; after 300 ; update ; after 200 ; update ; return [list [winfo rootx .cv] [winfo rooty .cv]] }
# (the main window in the upper left corner, so that this one is put beside it)
set g0 [wm geometry .] ; wm geometry . 600x500+0+0 ; update ; after 300 ; update
ch_open ; cellview ; set p0 [ch_settle]
ch_drop x1 ; ch_press $upd ; set p1 [ch_settle]
ch_drop x6 ; ch_press $upd ; set p2 [ch_settle]
proc ch_near {a b} { foreach i $a j $b { if {abs($i - $j) > 60} { return 0 } } ; return 1 }
check {CR2432-W3 the Cellview window made again by Update, twice, stays where the window manager had put it (within a title bar's height or two)} \
  [list [ch_near $p0 $p1] [ch_near $p1 $p2]] {1 1}
wm geometry . $g0
puts "note: the window stood at $p0, then $p1, then $p2"
ch_done
