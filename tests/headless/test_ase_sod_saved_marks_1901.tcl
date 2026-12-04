# tests/headless/test_ase_sod_saved_marks_1901.tcl -- Select On Design shows what is
# already saved (issue 1901): entering either Outputs flavour of the mode marks, on the
# sheet shown, every pin whose terminal current the session already asks its simulator
# for, with the ellipse a pick leaves (layer 16, tag `save`).
#
# The sheet is the bench of tests/headless/probes_to_saves_fixture.tcl as it is built (its
# ammeters still in place: nothing here depends on them). The session's rows are set here.
#
#   SM0  the fixture: the bench in the window, a session on it, its rows
#   SM1  before the mode there is no marker
#   SM2  entering To Be Saved marks the pins the session asks for and no other: a Saves
#        row that is ticked, a pin of a block, every pin an expression row reads; not a
#        Saves row with both boxes off, not a source's own current, not a pin in a sheet
#        below; a row typed in capitals is the same pin
#   SM3  below the block the timer marks what is saved there, without a click
#   SM4  back above, the first sheet's markers are shown again and none is doubled
#   SM5  the mode ending takes every marker away
#   SM6  To Be Plotted marks the same pins; Direct Plot marks none on entry
#   SM7  a window that shows another design gets no marker
#   SM8  a session that asks for no terminal current marks nothing and names no pin
#   SM9  a pick made in the mode still marks its pin beside the ones marked on entry
#   SM10 which instance and which pin: a transistor whose netlist name carries a prefix
#        (M6 is xm6), two pins of one device, one bit of a bus of devices, and a device
#        whose name only CONTAINS a saved one's (M6 in xm60) is not marked
#   SM11 a pin that carries Direct Plot's marker shows the saved mark while the mode is
#        up and has Direct Plot's marker again after it (issue 1906)
#   SM12 each sheet is marked once: nothing on later ticks, nothing on the way back to a
#        sheet already marked; and marks that were swept away (unhilight_all) come back
#   SM13 an instance being selected does not hold the marks back
#
# Needs a display: the mode lives on the canvas.
# Run: tests/headless/run_suites.sh test_ase_sod_saved_marks_1901

set fail 0 ; set npass 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$want}) : FAIL" ; incr fail }
  flush stdout
}
set here [file normalize [file dirname [info script]]]
source [file join $here scratch.tcl]
source [file join $here probes_to_saves_fixture.tcl]
set repo [file normalize [file join $here .. ..]]
set scr [test_scratch sod_saved_marks]
proc pcall {args} { if {[catch {uplevel 1 $args} r]} { return "ERR:$r" } ; return $r }
proc settle {ms} { set ::_settle 0 ; after $ms {set ::_settle 1} ; vwait ::_settle }
# the markers on the sheet shown, each as <instance>:<pin index>, sorted; with `all`, every
# marker of the window with its path
proc marks {{all 0}} {
  set out {}
  foreach m [pcall xschem pin_marker list] {
    lassign $m path inst pin layer tag x y
    if {$all} { lappend out "$path$inst:$pin" ; continue }
    if {$x eq {}} { continue }
    lappend out "$inst:$pin/$layer/$tag"
  }
  return [lsort $out]
}

if {![info exists ::has_x] || [info commands winfo] eq {}} {
  puts "skip: SM0..SM9 -- no display: the mode lives on the canvas"
} else {

set wa [p2s_fixture $scr $repo]
set ::XSCHEM_LIBRARY_DEFS [file join $wa xschem_libs library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set key [ase::new_session tlib tb schematic]
set st [ase::session_state $key]
dict set st outputs {
  {name {} expr i(ra:n1) plot 0 save 1}
  {name {} expr I(RJ2:N1) plot 0 save 1}
  {name {} expr i(x1:out) plot 1 save 0}
  {name sum expr idc(rb:n1)+idc(rf:n1) plot 0 save 0}
  {name {} expr i(rk:n1) plot 0 save 0}
  {name {} expr i(v1) plot 0 save 1}
  {name {} expr i(x1.r1:n1) plot 0 save 1}
  {name {} expr i(r1:n1) plot 0 save 1}
  {name {} expr v(outn) plot 0 save 1}
}
ase::session_update $key $st
set top [ase::ui::design_path $key]
xschem load $top
check {SM0 the bench is in the window with its block, and the session asks for seven terminal currents (one of them, i(r1:n1), is of no device of the bench: the other bench has an R1)} \
  [list [file tail [xschem get schname]] [pcall xschem instance_net x1 OUT] \
        [lsort [dict keys [ase::ui::sod_saved_terminals $key]]]] \
  {tb.sch OUTN {i(r1:n1) i(ra:n1) i(rb:n1) i(rf:n1) i(rj2:n1) i(x1.r1:n1) i(x1:out)}}

check {SM1 before the mode there is no marker} [marks 1] {}

set want {RA:0/16/save RB:0/16/save RF:0/16/save RJ2:0/16/save x1:1/16/save}
check {SM2a entering To Be Saved: the mode is up} [pcall ase::ui::select_on_design $key {save 1 plot 0} outputs 0] 1
check {SM2b the pins the session asks for are marked, each once, on layer 16 with the tag save: the ticked Saves row, the row typed in capitals, the block's pin (ticked for Plot only), and both pins the expression reads} \
  [marks] $want
check {SM2c the Saves row with both boxes off, the source's own current and the pin inside the block mark nothing here} \
  [list [lsearch -glob [marks] RK:*] [lsearch -glob [marks] V1:*] [llength [marks 1]]] {-1 -1 5}

check {SM3a descending into the block} [list [pcall xschem descend -inst x1] [xschem get currsch]] {1 1}
settle 400
check {SM3b the timer marked what is saved on that sheet, without a click: R1's first pin} \
  [marks] {R1:0/16/save}
check {SM3c the sheet above keeps its five} [marks 1] {.RA:0 .RB:0 .RF:0 .RJ2:0 .x1.R1:0 .x1:1}
check {SM3d what the engine was asked: one pin of this sheet} [pcall ase::ui::sod_saved_pins $key] {{2 0}}

pcall xschem go_back
settle 400
check {SM4 back above: the first sheet's five are shown again and none is doubled} \
  [list [xschem get currsch] [marks] [llength [marks 1]]] [list 0 $want 6]

pcall ase::ui::sod_end $key
check {SM5 the mode ending takes every marker away, on both sheets} [marks 1] {}

check {SM6a To Be Plotted marks the same pins} \
  [list [pcall ase::ui::select_on_design $key {save 1 plot 1} outputs 0] [marks]] [list 1 $want]
pcall ase::ui::sod_end $key
check {SM6b Direct Plot marks none on entry} \
  [list [pcall ase::ui::select_on_design $key {save 1 plot 1} plot 0] [marks 1]] {1 {}}
pcall ase::ui::sod_end $key

xschem load [file join $wa xschem_libs tlib tb2 schematic tb2.sch]
check {SM7 a window that shows another design, which has a device called as a saved one (R1): the mode is entered and nothing is marked} \
  [list [pcall ase::ui::select_on_design $key {save 1 plot 0} outputs 0] [marks 1] [pcall ase::ui::sod_saved_pins $key]] {1 {} {}}
pcall ase::ui::sod_end $key
xschem load $top

set st2 [ase::session_state $key]
dict set st2 outputs {{name {} expr v(outn) plot 0 save 1} {name {} expr i(v1) plot 0 save 1}}
ase::session_update $key $st2
check {SM8 a session that asks for no terminal current: nothing is marked and no pin is named} \
  [list [pcall ase::ui::select_on_design $key {save 1 plot 0} outputs 0] [marks 1] [pcall ase::ui::sod_saved_pins $key] \
        [dict size [ase::ui::sod_saved_terminals $key]]] {1 {} {} 0}
pcall ase::ui::sod_end $key

ase::session_update $key $st
pcall ase::ui::select_on_design $key {save 1 plot 0} outputs 0
set rn [lsearch -exact [lmap {n s t} [xschem instance_list] {set n}] RN]
check {SM9 a pick made in the mode marks its pin beside the five marked on entry} \
  [list [pcall ase::ui::sod_mark_pin [list $rn 0]] [marks]] [list 1 [lsort [concat $want RN:0/16/save]]]
pcall ase::ui::sod_end $key
check {SM9b and all six go when the mode ends} [marks 1] {}

# ---- SM10: which instance, which pin
p2s_fx_write [file join $wa xschem_libs tlib mk schematic mk.sch] "${::P2S_FX_HEAD}C {devices/nmos4} 0 0 0 0 {name=M6 model=nmos w=5u l=0.18u m=1 spiceprefix=X}
C {devices/nmos4} 200 0 0 0 {name=M60 model=nmos w=5u l=0.18u m=1 spiceprefix=X}
C {devices/res} 400 0 0 0 {name=R2\[1:0\] value=1k m=1}
C {devices/lab_pin} 20 -30 0 0 {name=l1 lab=A}
C {devices/lab_pin} 220 -30 0 0 {name=l2 lab=A}
C {devices/lab_pin} 400 -30 0 0 {name=l3 lab=A}
"
set mkey [ase::new_session tlib mk schematic]
set mst [ase::session_state $mkey]
dict set mst outputs {{name {} expr i(xm6:d) plot 0 save 1} {name {} expr i(xm6:s) plot 0 save 1} {name {} expr {i(r2[1]:n2)} plot 0 save 1}}
ase::session_update $mkey $mst
xschem load [ase::ui::design_path $mkey]
pcall ase::ui::select_on_design $mkey {save 1 plot 0} outputs 0
check {SM10a a transistor that the netlist calls xm6 is marked on its drain and its source and nowhere else; one bit of the bus of resistors marks the bus's second pin; M60, whose name holds M6, is not marked} \
  [marks] {M6:0/16/save M6:2/16/save {R2[1:0]:1/16/save}}
pcall ase::ui::sod_end $mkey
dict set mst outputs {{name {} expr i(xm60:b) plot 0 save 1}}
ase::session_update $mkey $mst
pcall ase::ui::select_on_design $mkey {save 1 plot 0} outputs 0
check {SM10b and the other way round: a saved xm60 marks M60 alone, though M6's name is part of it} \
  [marks] {M60:3/16/save}
pcall ase::ui::sod_end $mkey

# ---- SM11: Direct Plot's marker on a saved pin
xschem load $top
pcall xschem pin_marker add -layer 7 -tag plot RA 0
pcall ase::ui::select_on_design $key {save 1 plot 0} outputs 0
check {SM11a a pin that carries Direct Plot's marker is set aside with the other highlights when the mode is entered (issue 1906): it shows the mark of a saved pin, as the other saved pins do} \
  [marks] {RA:0/16/save RB:0/16/save RF:0/16/save RJ2:0/16/save x1:1/16/save}
pcall ase::ui::sod_end $key
check {SM11b and when the mode has ended Direct Plot's marker is on it again, in its own colour, and the saved marks are gone} [marks] {RA:0/7/plot}
pcall xschem pin_marker clear -all

# ---- SM12: how often the marking pass runs
rename ase::ui::sod_mark_saved ase::ui::sod_mark_saved_real
set ::sm_calls 0
proc ase::ui::sod_mark_saved {key} { incr ::sm_calls ; return [ase::ui::sod_mark_saved_real $key] }
pcall ase::ui::select_on_design $key {save 1 plot 0} outputs 0
settle 500
set c_enter $::sm_calls
pcall xschem descend -inst x1
settle 500
set c_down $::sm_calls
pcall xschem go_back
settle 500
set c_back $::sm_calls
check {SM12a entering marks once and the later ticks do nothing; a descend marks the new sheet once; coming back to the sheet already marked marks nothing} \
  [list $c_enter $c_down $c_back [marks]] [list 1 2 2 $want]
pcall xschem unhilight_all
set swept [marks 1]
settle 500
check {SM12b marks swept away under the mode (unhilight_all) are back within a few ticks, by one more pass} \
  [list $swept [marks] $::sm_calls] [list {} $want 3]
pcall ase::ui::sod_end $key
rename ase::ui::sod_mark_saved {}
rename ase::ui::sod_mark_saved_real ase::ui::sod_mark_saved
check {SM12c and they go with the mode} [marks 1] {}

# ---- SM13: something is selected when the mode is entered
pcall xschem select instance RF
set sel_state [pcall xschem get ui_state]
pcall ase::ui::select_on_design $key {save 1 plot 0} outputs 0
check {SM13 with an instance selected (the editor's state says so and nothing else) the saved pins are marked on entry all the same} \
  [list [expr {$sel_state & 8}] [expr {$sel_state & ~8}] [marks]] [list 8 0 $want]
pcall ase::ui::sod_end $key
pcall xschem unselect_all
xschem clear force schematic

}

puts "npass=$npass fail=$fail"
if {$fail == 0} { puts "OVERALL: ok ($npass checks)" } else { puts "OVERALL: FAIL ($fail of [expr {$npass + $fail}])" }
puts [expr {$fail == 0 ? "RESULT: ALL PASS" : "RESULT: $fail FAILED"}]
flush stdout
exit [expr {$fail != 0}]
