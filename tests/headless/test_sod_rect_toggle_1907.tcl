# A rectangle in a pick mode takes back what is picked (issue 1907), and a
# Direct Plot that ends with nothing to plot leaves the Waveform Viewer as it
# was (issue 1908).
#
# The user, 2026-12-04: "The select for save and for direct-plot, where we added
# support for selection rectangle - we DO want to be able to take-back using
# select as well. That is, there are some currently selected (for save or plot,
# irrelevant) and user may draw another selection rectangle and - now, those
# that WERE selected will be taken-back and those that weren't will be added.
# The other issue I found here - do Ctrl-4 in a linked schematic, select a
# signal, click again to take-back, press ESC - you get an empty strip added in
# Waveform Viewer".
#
# What is under test:
#   W*  the sentences (pure)
#   T*  Direct Plot: every net of a rectangle goes the way a click on it goes
#       (ase::ui::sod_toggle); the same rectangle twice leaves everything as it
#       was; one signal is toggled once; a bus; a pick whose colour was cleared
#   O*  the outputs flavours: the row goes, comes back whole, a changed row is
#       put back as it was; the colours on the sheet; the mode's last sentence
#   D*  a rectangle on a lower sheet after a descend
#   E*  the mode's end with nothing picked never asks for the plot; the end
#       of a mode whose session is gone (the ASE-L window closed)
#   H*  the highlight table after an unhighlight (issue 1911): no row of a net
#       label, or of a device lit through its net, outlives the net's
#   G*  the gesture through real pointer events                   (display arm)
#   V*  the Waveform Viewer after a plot that drew nothing, or only a part of
#       what was picked (issue 1908 and its sibling)              (display arm)
#   R*  Ctrl-4 pressed again while the mode is up (issue 1912)    (display arm)
#
# The session is a real one (ase::session_open on a state file written here)
# whose design is the fixture sheet and whose results file is written by hand,
# so nothing needs a simulator. What is stood in for: the bus dialog (an answer
# the row sets), the Outputs pane's refill (a counter) and the CIW (a list).
#
# Runs on both arms. Without a display the mode's records are made by hand
# (no canvas to seize) and the G and V rows are skipped by name:
#   tests/headless/run_suites.sh [--nogui] test_sod_rect_toggle_1907

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
# a call that may not exist on a tree without the change answers ERR, so its
# row fails and the rows after it still run
proc pcall {args} {
  if {[catch {uplevel 1 $args} r]} { return "ERR:[string map [list \{ ( \} )] $r]" }
  return $r
}

set no_recent_files 1
set GUI [expr {![catch {winfo exists .}] && [info exists ::has_x]}]
if {$GUI} { update idletasks ; focus -force .drw ; update idletasks }

set here    [file normalize [file dirname [info script]]]
set repo    [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
set scratch [test_scratch sod_rect_toggle_1907]
test_sim_registry_isolate

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc sx {u} { expr {int(round(($u + [xschem get xorigin]) / [xschem get zoom]))} }
proc sy {v} { expr {int(round(($v + [xschem get yorigin]) / [xschem get zoom]))} }

set ::bg {}
proc bgerror {msg} { lappend ::bg $msg }

if {[catch {

# --- fixture -------------------------------------------------------------------
# the design tlib/tb:  y=0 A, y=40 B (each with a net label at its left end),
#   y=80 an unnamed net, y=120 the bus D[1:0], y=160 a wire of its bit D[1];
#   x=300 NV, x=350 NW; R1 a resistor (it carries highlight=true, which does
#   nothing until row H2 turns the editor's option for it on), V1 a source;
#   x1 a block whose port A sits on net A
# the block (blk.sch): port A on a wire, a net INT, port B on a wire
# the results file holds v(a) and v(b) and nothing else
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set tbdir [file join $scratch tlib tb schematic]
file mkdir $tbdir
wfile [file join $scratch blk.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\nL 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\nB 5 -42.5 -2.5 -37.5 2.5 {name=A dir=in}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=out}"
wfile [file join $scratch blk.sch] "$head
N 0 0 100 0 {}
N 200 0 300 0 {}
N 0 60 100 60 {}
C {devices/ipin} 0 0 0 0 {name=p1 lab=A}
C {devices/opin} 300 0 0 0 {name=p2 lab=B}
C {devices/lab_pin} 0 60 0 0 {name=l1 lab=INT}"
set TOP [file join $tbdir tb.sch]
wfile $TOP "$head
N 0 0 200 0 {}
N 0 40 200 40 {}
N 0 80 200 80 {}
N 0 120 200 120 {}
N 0 160 200 160 {}
N 300 -40 300 160 {}
N 350 -40 350 160 {}
N 600 0 660 0 {}
C {devices/lab_pin} 0 0 0 0 {name=l1 lab=A}
C {devices/lab_pin} 0 40 0 0 {name=l2 lab=B}
C {devices/lab_pin} 0 120 0 0 {name=l3 lab=D\[1:0\]}
C {devices/lab_pin} 300 -40 0 0 {name=l4 lab=NV}
C {devices/lab_pin} 350 -40 0 0 {name=l5 lab=NW}
C {devices/lab_pin} 0 160 0 0 {name=l6 lab=D\[1\]}
C {devices/lab_pin} 600 0 0 0 {name=l7 lab=A}
C {devices/res} 500 -200 0 0 {name=R1 value=1k highlight=true}
C {devices/vsource} 500 300 0 0 {name=V1 value=1}
C {colib/blk.sym} 700 0 0 0 {name=x1}"

set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $scratch"
puts $f "DEFINE tlib [file join $scratch tlib]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
xschem load $TOP
xschem zoom_full
if {$GUI} { update idletasks }
set UN [xschem net_name_at -wire 2]
proc bbox_centre {inst} {
  lassign [lindex [split [xschem instance_bbox $inst] "\n"] 0] _ x1 y1 x2 y2
  list [expr {($x1+$x2)/2.0}] [expr {($y1+$y2)/2.0}]
}
lassign [bbox_centre V1] VX VY

# the results: a transient that holds v(a) and v(b)
proc mkraw {path {tend 10e-9} {amp 1.0} {np 41}} {
  set f [open $path w]
  fconfigure $f -translation binary
  puts -nonewline $f "Title: toggle fixture\nDate: Fri Dec  4 00:00:00  2026\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: 3\nNo. Points: $np\nVariables:\n\t0\ttime\ttime\n\t1\tv(a)\tvoltage\n\t2\tv(b)\tvoltage\nBinary:\n"
  for {set i 0} {$i < $np} {incr i} {
    set t [expr {$tend * $i / ($np - 1.0)}]
    set a [expr {$amp * $i / ($np - 1.0)}]
    puts -nonewline $f [binary format q3 [list $t $a [expr {$amp - $a}]]]
  }
  close $f
}
set AN_TRAN {{type op enabled 0} {type dc enabled 0} {type ac enabled 0} {type tran enabled 1 stop 10n step 100p}}
set AN_OP   {{type op enabled 1} {type dc enabled 0} {type ac enabled 0} {type tran enabled 0}}
set rundir [file join $scratch run]
file mkdir $rundir
set RAW [file join $rundir tb_ase.raw]
mkraw $RAW
set sf [file join $scratch s.state]
wfile $sf "version 1\nsimulator ngspice\ndesign {lib tlib cell tb view schematic}\nrundir [list $rundir]\ntemperature 27\nanalyses [list $AN_TRAN]\noutputs {}"
set K tlib/tb/toggle
ase::session_open $K $sf

# --- harness -------------------------------------------------------------------
set ::notices {}
rename ::ase::echo ::tg_echo_orig
proc ::ase::echo {msg args} { lappend ::notices $msg }
rename ase::ui::bus_dialog ase::ui::bus_dialog_real
set ::dlg_asked {} ; set ::dlg_answer all
proc ase::ui::bus_dialog {key token bits} {
  lappend ::dlg_asked [list $token $bits]
  if {$::dlg_answer eq {all}} { return $bits }
  if {$::dlg_answer eq {cancel}} { return {} }
  return $::dlg_answer
}
rename ase::ui::populate ase::ui::populate_real
set ::npop 0
proc ase::ui::populate {key} { incr ::npop }
rename ase::ui::outputs_tab ase::ui::outputs_tab_real
proc ase::ui::outputs_tab {key {tab {}}} { return }
# every call of the plot step, with what it was handed
set ::dpcalls {}
proc dp_spy {cmd op} { lappend ::dpcalls [lindex $cmd 2] }
trace add execution ase::ui::dp_finish enter dp_spy

proc set_outputs {rows} {
  set st [ase::session_state $::K]
  dict set st outputs $rows
  ase::session_update $::K $st
}
proc set_analyses {an} {
  set st [ase::session_state $::K]
  dict set st analyses $an
  ase::session_update $::K $st
}
proc rows {} { return [lmap o [ase::state_get [ase::session_state $::K] outputs] { list [ase::state_get $o name] [ase::state_get $o expr] [ase::state_get $o plot 0] [ase::state_get $o save 0] }] }

# Take a mode that is up away WITHOUT ending it: the canvas is given back and
# the records go, and nothing is plotted (the plot step is the real one here,
# and a queue left by the row before must not open a viewer).
proc drop {} {
  variable ::ase::ui::sod
  catch {ase::ui::sod_release $::K}
  array unset sod $::K,*
  unset -nocomplain sod(active)
  catch {xschem new_schematic switch .drw}
}
# Enter a mode on the design sheet, cleared of every highlight first (`keep`
# 1: the highlights that stand are left for the mode to set aside). With a
# display the real entry; without one the records the entry makes, by hand
# (there is no canvas to seize).
proc arm {{mode plot} {flavor {save 1 plot 0}} {keep 0}} {
  variable ::ase::ui::sod
  drop
  set ::notices {}
  if {!$keep} { xschem unhilight_all }
  if {$mode eq {plot}} { set flavor {save 0 plot 1} }
  if {$::GUI} {
    ase::ui::select_on_design $::K $flavor $mode 0
    update idletasks
  } else {
    set sod($::K,flavor) $flavor
    set sod($::K,mode) $mode
    if {$mode eq {plot}} { set sod($::K,queue) {} ; set sod($::K,qcolors) {} ; set sod($::K,qcues) {} }
    set sod($::K,count) 0
    set sod($::K,live) [ase::session_exists $::K]
    set sod($::K,canvas) .drw
    set sod(active) $::K
    ase::ui::sod_hi_take $::K
    if {$mode eq {outputs}} { catch {ase::ui::sod_hi_saved $::K} }
  }
  # what the entry said, for the rows that ask
  set ::armsaid $::notices
  set ::notices {} ; set ::dlg_asked {} ; set ::dlg_answer all
}
proc up {} { return [info exists ::ase::ui::sod($::K,flavor)] }
proc q {} { return $::ase::ui::sod($::K,queue) }
# the queue, how many colours and cues go with it, and the count: they move together
proc qall {} { list [q] [llength $::ase::ui::sod($::K,qcolors)] [llength $::ase::ui::sod($::K,qcues)] $::ase::ui::sod($::K,count) }
proc rect {x1 y1 x2 y2 {dir 0}} { set ::notices {} ; ase::ui::sod_rect $::K $x1 $y1 $x2 $y2 $dir ; if {$::GUI} { update idletasks } }
proc click {x y} { set ::notices {} ; ase::ui::sod_click $::K $x $y ; if {$::GUI} { update idletasks } }
proc said {} { return [lindex $::notices end] }
# WHAT THE SHEET SHOWS: every highlighted net and source of the sheet shown,
# with its value, from the engine's own table (a plain layer colour is its
# negative; an instance is named behind one blank), sorted. The table's rows
# for net labels and pins (named behind two blanks, inst_hilight_hash_lookup)
# are left out: a label is drawn in its net's colour, which the net's own row
# says (rows H1 and H2 read the table whole).
proc lit {} {
  set out {}
  set here [xschem get sch_path]
  foreach r [dict get [xschem hilight_snapshot] [xschem get current_win_path] nets] {
    if {[lindex $r 0] ne $here || [string match {  *} [lindex $r 1]]} { continue }
    lappend out [list [lindex $r 1] [lindex $r 2]]
  }
  return [lsort $out]
}
# ...and only which of them, without the colours
proc litn {} { return [lmap r [lit] { lindex $r 0 }] }
set SAVED [expr {-[ase::ui::sod_saved_layer]}]

# the boxes of the rows below
set BOX_AB  {-5 -5 205 45}           ;# the wires A and B and their labels, whole
set BOX_A   {-40 -10 205 15}         ;# the wire A and its label, whole
set BOX_NV  {290 -60 310 165}        ;# the wire NV and its label, whole
set BOX_BUS {-40 110 205 130}        ;# the bus wire and its label, whole
set BOX_BUSBIT {-40 110 205 170}     ;# the bus, and the wire and label of its bit D[1]

# the fixture, read once and asserted inside rows T1 and T3: the nets of the
# wires, the unnamed one, the session's results file; and what the engine
# answers for the box round the wire A and its label (two hits, one net)
set FIX [list [lmap i {0 1 3 4 5 6} { xschem net_name_at -wire $i }] [string match {#net*} $UN] [ase::last_rawfile $K]]
set FIX_A [list [lsort -unique [lmap h [xschem nets_in {*}$BOX_A] { lindex $h 0 }]] [llength [xschem nets_in {*}$BOX_A]]]

# =============================================================================
# W — the sentences
# =============================================================================
check "W1 the rectangle's sentence says how many were queued and how many taken back, in the words of the flavour, and how to put them back; with nothing taken back it reads as it did" \
  [list [pcall ase::ui::sod_rect_words {Direct Plot} 1 3 2 1 0 {}] \
        [pcall ase::ui::sod_rect_words {Select On Design} 0 2 0 2 0 {}] \
        [pcall ase::ui::sod_rect_words {Direct Plot} 1 2 2 0 0 {}] \
        [pcall ase::ui::sod_rect_words {Direct Plot} 1 2 1 0 1 {{D[1:0]}}]] \
  [list "ase: Direct Plot — the rectangle took 3 nets: 2 traces queued, 1 taken back — draw it again to put it back" \
        "ase: Select On Design — the rectangle took 2 nets: 0 outputs queued, 2 taken back — draw it again to put them back" \
        "ase: Direct Plot — the rectangle took 2 nets: 2 traces queued" \
        "ase: Direct Plot — the rectangle took 2 nets: 1 trace queued, 1 picked already, 1 bus left out (D\[1:0\])"]
check "W2 the mode says at its entry that a rectangle takes back too, and a Direct Plot that ends with nothing picked has one sentence that names the cure" \
  [list [string match {*click a picked one again, or drag a rectangle over it, to take it back*} [ase::ui::sod_entry_notice plot]] \
        [string match {*click a picked one again, or drag a rectangle over it, to take it back*} [ase::ui::sod_entry_notice outputs]] \
        [pcall ase::ui::dp_nothing_words]] \
  [list 1 1 "ase: Direct Plot — nothing picked, nothing plotted; the Waveform Viewer is left as it is (click a net and press ESC to plot it)"]

# =============================================================================
# T — Direct Plot: the rectangle toggles
# =============================================================================
arm plot
rect {*}$BOX_AB
set t1 [list [qall] [litn] [said]]
rect {*}$BOX_AB
check "T1 THE SAME RECTANGLE TWICE LEAVES EVERYTHING AS IT WAS: the first queues A and B and colours both; the second takes both back -- the queue, its colours, its cues and the count are empty again, no net of the sheet carries a colour, and the sentence says 2 taken back (the fixture: the wires' nets, an unnamed one, the session's results file; after the first: queue, lit, sentence; after the second the same)" \
  [list $FIX $t1 [list [qall] [litn] [said]]] \
  [list [list {A B {D[1:0]} {D[1]} NV NW} 1 $RAW] \
        [list {{v(a) v(b)} 2 2 2} {A B} "ase: Direct Plot — the rectangle took 2 nets: 2 traces queued"] \
        [list {{} 0 0 0} {} "ase: Direct Plot — the rectangle took 2 nets: 0 traces queued, 2 taken back — draw it again to put them back"]]

arm plot
click 100 0
set colA [lindex [lit] 0 1]
set t2 [list [q] [litn]]
rect {*}$BOX_AB
set t2b [list [q] [litn] [said]]
rect {*}$BOX_AB
check "T2 ONE RECTANGLE DOES BOTH: with A picked by a click, a rectangle round A and B takes A back and queues B; drawn again it queues A and takes B back, so what is picked is what was picked before the first (after the click; after the rectangle; after the second: queue and lit)" \
  [list $t2 $t2b [list [q] [litn]]] \
  [list {v(a) A} [list v(b) B "ase: Direct Plot — the rectangle took 2 nets: 1 trace queued, 1 taken back — draw it again to put it back"] {v(a) A}]
check "T2b ...and the take-back is the click's: a third click on A, which the second rectangle queued, takes it back and leaves nothing picked and nothing coloured" \
  [list [click 100 0] [q] [litn]] {{} {} {}}

arm plot
rect {*}$BOX_A
set t3 [list [q] [litn]]
rect {*}$BOX_A
check "T3 A NET SHOWN THROUGH ITS WIRE AND ITS LABEL IN ONE RECTANGLE IS ONE NET, TOGGLED ONCE: the engine answers the box with two hits of the one net A; the first rectangle queues A once, the second takes it back (the engine's answer: nets, hits; after the first; after the second)" \
  [list $FIX_A $t3 [list [q] [litn]]] {{A 2} {v(a) A} {{} {}}}

arm plot
rect {*}$BOX_BUSBIT
set t4 [list [q] $::dlg_asked [said]]
rect {*}$BOX_BUSBIT
check "T4 ONE SIGNAL IS TOGGLED ONCE IN A RECTANGLE: a rectangle round the bus D\[1:0\] and the wire of its bit D\[1\] queues both bits -- the bit's own wire does not take back what the bus just queued -- and drawn again takes both back (after the first: queue, the dialog asked once, the sentence; after the second: queue and lit)" \
  [list $t4 [list [q] [litn]]] \
  [list [list [list {v(d[1])} {v(d[0])}] {{{D[1:0]} {{D[1]} {D[0]}}}} "ase: Direct Plot — the rectangle took 2 nets: 2 traces queued"] {{} {}}]

arm plot
click 100 160
set t5 [q]
rect {*}$BOX_BUS
set t5b [list [q] [said]]
set t5n $::notices
rect {*}$BOX_BUS
set t5c [list [q] [said]]
set ::dlg_answer cancel
rect {*}$BOX_BUS
check "T5 A BUS FOLLOWS THE CLICK'S RULE: with only bit D\[1\] picked, a rectangle round the bus adds the other bit and says one was picked already; with both picked the next takes both back; and a dialog that is cancelled leaves the bus out and toggles nothing (after the click; first rectangle; second; cancelled)" \
  [list $t5 $t5b $t5c [list [q] [said]]] \
  [list [list {v(d[1])}] [list [list {v(d[1])} {v(d[0])}] "ase: Direct Plot — the rectangle took 1 net: 1 trace queued, 1 picked already"] \
        [list {} "ase: Direct Plot — the rectangle took 1 net: 0 traces queued, 2 taken back — draw it again to put them back"] \
        [list {} "ase: Direct Plot — the rectangle took 1 net: 0 traces queued, 1 bus left out (D\[1:0\])"]]

check "T5b ...AND THE BIT THAT WAS PICKED IS PASSED OVER WITHOUT A LINE OF ITS OWN: that first rectangle says one line for the bit it queued and then its sentence; a rectangle never says `already queued` for a picked signal of a net it does not take back (the lines it said)" \
  $t5n [list "ase: queued trace 'v(d\[0\])'" "ase: Direct Plot — the rectangle took 1 net: 1 trace queued, 1 picked already"]

arm plot
rect {*}$BOX_AB
set was [lit]
xschem unhilight_all
rect {*}$BOX_AB
set t6 [list [q] [expr {[lit] eq $was}] [said]]
rect {*}$BOX_AB
check "T6 A PICK WHOSE COLOUR WAS CLEARED FROM THE SHEET IS SHOWN AGAIN, NOT DROPPED, as a click does it: after the clear-all key a rectangle round the two picked nets takes nothing back, puts both colours back as they were and says 2 picked already; the next one takes them back (after the clear: queue, the colours as before, sentence; then queue and lit)" \
  [list $t6 [list [q] [litn]]] \
  [list [list {v(a) v(b)} 1 "ase: Direct Plot — the rectangle took 2 nets: 0 traces queued, 2 picked already"] {{} {}}]

arm plot
click $VX $VY
rect {*}$BOX_AB
set t7 [q]
rect -100 -250 760 400 1
check "T7 NETS ONLY, AS BEFORE: with the source V1 picked by a click and A and B by a rectangle, a rectangle dragged leftward across the whole sheet takes A and B back and queues the other nets it crosses; the source's trace stays and V1 keeps its colour (before; after: the queue, V1 still lit, A and B not)" \
  [list $t7 [q] [expr {{ V1} in [litn]}] [expr {{A} in [litn] || {B} in [litn]}]] \
  [list {i(v1) v(a) v(b)} [list i(v1) v(nv) v(nw) [ase::ui::sod_expr voltage $UN [ase::ui::sod_case_mode $K]] {v(d[1])} {v(d[0])}] 1 0]

# =============================================================================
# O — the outputs flavours
# =============================================================================
set ROWS0 {{name vb expr v(b) plot 0 save 1} {name nv expr v(nv) plot 1 save 0}}
set_outputs $ROWS0
arm outputs {save 1 plot 0}
set o0 [list [rows] [lit]]
set ::npop 0
rect {*}$BOX_AB
set o1 [list [rows] [lit] [said] [expr {$::npop > 0}]]
rect {*}$BOX_AB
check "O1 TO BE SAVED: B is saved by the session before the mode and shows the saved colour at entry; a rectangle round A and B queues A and takes B back -- B's row goes, A's comes, the colour moves from B to A on the sheet, the Outputs pane is refilled -- and the same rectangle again leaves the rows as they were before the first, B's name with it and in its place, and the colour back on B (at entry; after the first: rows, lit, sentence, pane refilled; after the second: rows, lit)" \
  [list $o0 $o1 [list [rows] [lit]]] \
  [list [list {{vb v(b) 0 1} {nv v(nv) 1 0}} [list [list B $SAVED]]] \
        [list {{nv v(nv) 1 0} {{} v(a) 0 1}} [list [list A $SAVED]] "ase: Select On Design — the rectangle took 2 nets: 1 output queued, 1 taken back — draw it again to put it back" 1] \
        [list {{vb v(b) 0 1} {nv v(nv) 1 0}} [list [list B $SAVED]]]]
rect {*}$BOX_NV
set o2 [list [rows] [lit]]
rect {*}$BOX_NV
check "O2 A ROW THE MODE CHANGED IS PUT BACK AS IT WAS: NV has a row with Plot alone; a rectangle round it adds Save and colours it, and the same rectangle again leaves the row with Plot alone, under its name, and takes the colour off (after the first; after the second)" \
  [list $o2 [list [rows] [lit]]] \
  [list [list {{vb v(b) 0 1} {nv v(nv) 1 1}} [list [list B $SAVED] [list NV $SAVED]]] \
        [list {{vb v(b) 0 1} {nv v(nv) 1 0}} [list [list B $SAVED]]]]
rect {*}$BOX_AB
set ::notices {}
ase::ui::sod_end $K
check "O3 THE MODE'S LAST SENTENCE COUNTS WHAT RECTANGLES DID: after one more rectangle round A and B (A queued, B taken back) the mode ends saying 1 queued, 1 taken back; the rows are as the rectangle left them and no net of the sheet carries the mode's colour" \
  [list [lsearch -all -inline $::notices {ase: Select On Design ended*}] [rows] [litn]] \
  [list [list "ase: Select On Design ended — 1 output(s) queued, 1 taken back"] {{nv v(nv) 1 0} {{} v(a) 0 1}} {}]

set_outputs {{name {} expr v(a) plot 1 save 1} {name vb expr v(b) plot 0 save 1}}
arm outputs {save 1 plot 1}
set o4 [list [rows] [lit]]
rect {*}$BOX_AB
set o4b [list [rows] [lit] [said]]
rect {*}$BOX_AB
check "O4 TO BE PLOTTED: a row counts as picked when it carries Plot and Save. A has both and is coloured, B has Save alone and is not; a rectangle round both takes A back (the row goes) and gives B its Plot; drawn again A's row comes back and B's is as it was (at entry; after the first; after the second)" \
  [list $o4 $o4b [list [rows] [lit]]] \
  [list [list {{{} v(a) 1 1} {vb v(b) 0 1}} [list [list A $SAVED]]] \
        [list {{vb v(b) 1 1}} [list [list B $SAVED]] "ase: Select On Design — the rectangle took 2 nets: 1 output queued, 1 taken back — draw it again to put it back"] \
        [list {{{} v(a) 1 1} {vb v(b) 0 1}} [list [list A $SAVED]]]]
drop
set_outputs {}

# =============================================================================
# D — a rectangle on a lower sheet
# =============================================================================
arm plot
rect {*}$BOX_A
set d0 [list [q] [litn]]
xschem unselect_all ; xschem select instance x1 ; xschem descend
xschem unselect_all
set d1 [list [xschem get currsch] [ase::ui::sod_base_level $K] [litn]]
rect -30 -10 105 70
set d2 [list [q] [litn] [said]]
rect -30 -10 105 70
set d3 [list [q] [litn]]
rect -30 50 105 70
xschem go_back
check "D1 ON A LOWER SHEET, MEASURED FROM THE SESSION'S DESIGN: A is picked on the top sheet; inside x1 the port wire A is the same signal and shows its colour, so a rectangle round it and the net INT takes v(a) back and queues v(x1.int); drawn again it queues v(a) and takes v(x1.int) back; a third round INT alone queues it, and back on the top sheet A shows its colour again (top: queue, lit; below: level, base level, lit; first rectangle: queue, lit, sentence; second: queue, lit; at the top again: queue, lit)" \
  [list $d0 $d1 $d2 $d3 [list [q] [litn]]] \
  [list {v(a) A} {1 0 A} [list v(x1.int) INT "ase: Direct Plot — the rectangle took 2 nets: 1 trace queued, 1 taken back — draw it again to put it back"] \
        {v(a) A} [list {v(a) v(x1.int)} A]]
drop
xschem unhilight_all

# =============================================================================
# H — the highlight table after an unhighlight (issue 1911)
# =============================================================================
# every row of the engine's table for the sheet shown, the rows of labels,
# pins and devices included (`lit` leaves the labels' out)
proc table {} {
  set out {}
  foreach r [dict get [xschem hilight_snapshot] [xschem get current_win_path] nets] { lappend out [lrange $r 1 2] }
  return [lsort $out]
}
drop
xschem unhilight_all
xschem hilight_netname -layer 4 A
set h1 [list [table] [xschem get hilight_nets]]
xschem unhilight_netname A
set h1b [list [table] [xschem get hilight_nets]]
# ...and by the editor's own gesture: the wire selected, highlighted, unhighlighted
xschem unselect_all ; xschem select wire 0 ; xschem hilight ; xschem unselect_all
set h1c [llength [table]]
xschem select wire 0 ; xschem unhilight ; xschem unselect_all
check "H1 THE ROW OF A NET LABEL GOES WITH ITS NET'S: net A carries two labels; highlighted, the table holds the net's row and one for each label; after the unhighlight (the command a take-back uses, and then the editor's own highlight and unhighlight of the selected wire) the table is empty and the engine says no highlight is present (lit: rows, present; off: rows, present; the editor's gesture: rows lit, then rows and present)" \
  [list $h1 $h1b $h1c [table] [xschem get hilight_nets]] \
  [list [list [list {A -4} {{  l1} -4} {{  l7} -4}] 1] {{} 0} 3 {} 0]
arm plot {} 1
set h1s [llength [lsearch -all -inline $::armsaid {*set aside*}]]
drop
xschem hilight_netname -layer 7 NW
arm plot {} 1
check "H1b ...SO THE NEXT PICK MODE DOES NOT SAY THAT HIGHLIGHTS WERE SET ASIDE WHEN NONE WAS TO BE SEEN: Direct Plot entered right after that highlight and unhighlight says nothing about highlights; entered with a net that is highlighted it says so once (how many of its entry sentences name them: after the unhighlight; with NW highlighted)" \
  [list $h1s [llength [lsearch -all -inline $::armsaid {*set aside*}]]] {0 1}
drop
xschem unhilight_all
# a picked net taken back and picked again in another colour: its labels' rows follow
arm plot
click 100 0
click 100 0
click 100 40
click 100 0
set h1d [lsort [lmap r [table] { expr {[lindex $r 0] in {A {  l1} {  l7}} ? $r : [continue]} }]]
check "H1c ...AND A LABEL'S ROW CARRIES ITS NET'S COLOUR: A picked, taken back, and picked again after B takes the next colour; the rows of its two labels hold that colour, not the one of the first pick (the three rows share one value; it is not the first colour)" \
  [list [llength $h1d] [llength [lsort -unique [lmap r $h1d { lindex $r 1 }]]] [expr {[lindex $h1d 0 1] ne {-4}}]] {3 1 1}
drop
xschem unhilight_all
# the same for a device that takes its net's colour (highlight=true on the
# instance, with the editor's option en_hilight_conn_inst on)
set h2opt [expr {[info exists ::en_hilight_conn_inst] ? $::en_hilight_conn_inst : 0}]
set ::en_hilight_conn_inst 1
# a wire on R1's upper pin, for a net to highlight; it is taken out again below
xschem wire 500 -230 500 -300
set R1W [expr {[xschem get wires] - 1}]
set R1NET [xschem net_name_at -wire $R1W]
xschem hilight_netname -layer 4 $R1NET
set h2 [list [lmap r [table] { lindex $r 0 }] [xschem get hilight_nets]]
xschem unhilight_netname $R1NET
check "H2 ...AND SO DOES THE ROW OF A DEVICE LIT THROUGH ITS NET: R1 carries highlight=true and the option that colours such a device with its net is on; its net highlighted, the table holds the net and R1; after the unhighlight it is empty and no highlight is present (lit: the rows' names, present; off: rows, present)" \
  [list $h2 [table] [xschem get hilight_nets]] \
  [list [list [list { R1} $R1NET] 1] {} 0]
set ::en_hilight_conn_inst $h2opt
xschem unhilight_all
xschem unselect_all ; xschem select wire $R1W ; xschem delete ; xschem unselect_all

# =============================================================================
# E — the mode's end with nothing picked
# =============================================================================
set_analyses $AN_OP
drop
xschem unhilight_all
xschem hilight_netname -layer 7 NW
set stood [lit]
arm plot {} 1
set e0 [litn]
rect {*}$BOX_AB
rect {*}$BOX_AB
set ::notices {} ; set ::dpcalls {}
ase::ui::sod_esc $K
check "E1 A RECTANGLE THAT TOOK BACK THE LAST PICK, THEN ESC: the mode ends, the plot step is not asked at all, one sentence says that nothing was picked and what to do, and the highlight that stood before the mode is back on the sheet (set aside at entry; then: the mode up, the calls of the plot step, the sentences, the sheet as it stood)" \
  [list $e0 [up] $::dpcalls $::notices [expr {[lit] eq $stood}]] \
  [list {} 0 {} [list "ase: Direct Plot — nothing picked, nothing plotted; the Waveform Viewer is left as it is (click a net and press ESC to plot it)"] 1]
arm plot
rect {*}$BOX_A
set ::notices {} ; set ::dpcalls {}
ase::ui::sod_esc $K
check "E2 ...and with a net picked the plot step is asked once, with that net: here the session's results are an operating point, so it plots nothing, says so, and opens no viewer (the calls; the two sentences; the viewer's window)" \
  [list $::dpcalls $::notices [wviewer::window_for $K]] \
  [list {v(a)} [list "ase: Direct Plot — 1 trace(s) queued" "ase: op results have no sweep — nothing to plot"] {}]
set_analyses $AN_TRAN
xschem unhilight_all

# THE SESSION IS GONE: what ase::ui::close does for a window closed with the
# mode up, in its order -- the session closed, then the mode ended. The session
# is opened again afterwards for the rows that follow.
xschem hilight_netname -layer 7 NW
set stood [lit]
arm plot {} 1
rect {*}$BOX_AB
set ::notices {} ; set ::dpcalls {}
ase::session_close $K
ase::ui::sod_end $K
set e3 [list [up] $::dpcalls $::notices [expr {[lit] eq $stood}]]
ase::session_open $K $sf
arm plot {} 1
set ::notices {} ; set ::dpcalls {}
ase::session_close $K
ase::ui::sod_end $K
set e3b [list [up] $::dpcalls $::notices [expr {[lit] eq $stood}]]
ase::session_open $K $sf
check "E3 THE ASE-L WINDOW CLOSED WHILE THE MODE IS UP: with two traces queued the mode ends with ONE sentence, which says they were not plotted because the window was closed and what to do; the plot step is not asked (it said `2 trace(s) queued` and then that the viewer could not be opened), and the highlight that stood is back. With nothing picked the sentence says so and advises nothing a closed session cannot do (each: the mode up, the calls of the plot step, the sentences, the sheet as it stood; then the pure sentence for one trace)" \
  [list $e3 $e3b [pcall ase::ui::dp_gone_words 1]] \
  [list [list 0 {} [list "ase: Direct Plot ended — the 2 queued traces were not plotted because the ASE-L window was closed while the mode was up (open the session again and pick them again to plot them)"] 1] \
        [list 0 {} [list "ase: Direct Plot ended — the ASE-L window was closed while the mode was up; nothing was picked, nothing plotted"] 1] \
        "ase: Direct Plot ended — the 1 queued trace was not plotted because the ASE-L window was closed while the mode was up (open the session again and pick it again to plot it)"]
xschem unhilight_all

# =============================================================================
# G — the gesture, through real pointer events
# =============================================================================
if {!$GUI} {
  puts "skip: G1 a real press, drag and release twice over the same nets (needs a display: real pointer events on the canvas)"
} else {
  set ::clk 100000
  proc ev_press {x y} {
    incr ::clk 2000
    event generate .drw <Motion> -x [sx $x] -y [sy $y]
    update
    event generate .drw <ButtonPress-1> -x [sx $x] -y [sy $y] -time $::clk
    update
  }
  proc ev_move {x y} {
    incr ::clk 20
    event generate .drw <Motion> -x [sx $x] -y [sy $y] -state 256 -time $::clk
    update
  }
  proc ev_release {x y} {
    incr ::clk 20
    event generate .drw <ButtonRelease-1> -x [sx $x] -y [sy $y] -state 256 -time $::clk
    update
  }
  # a drag through the midpoint; answers the prompt while the button is held
  proc ev_drag {x0 y0 x1 y1} {
    ev_press $x0 $y0
    ev_move [expr {($x0 + $x1) / 2.0}] [expr {($y0 + $y1) / 2.0}]
    ev_move $x1 $y1
    set p [ase::ui::sod_prompt_now $::K]
    ev_release $x1 $y1
    return $p
  }
  arm plot
  xschem unselect_all
  set p1 [ev_drag -20 -20 220 60]
  set g1 [list [q] [litn]]
  set p2 [ev_drag 220 60 150 -20]
  check "G1 THROUGH REAL POINTER EVENTS: a drag to the right round A and B queues both; a drag to the left that only crosses them takes both back; the prompt of each drag says that a picked net is taken back, and the editor's selection is never touched (prompt, queue and lit after the first; prompt, queue, lit and the selection after the second)" \
    [list $p1 $g1 $p2 [q] [litn] [xschem get lastsel]] \
    [list "select signals to plot — rectangle: the nets wholly inside it (a picked one is taken back)" {{v(a) v(b)} {A B}} \
          "select signals to plot — rectangle: every net it crosses (a picked one is taken back)" {} {} 0]
  drop
}

# =============================================================================
# V — the Waveform Viewer after a plot that drew nothing
# =============================================================================
if {!$GUI} {
  puts "skip: V1 pick, take back, ESC with no viewer open (needs a display: the Waveform Viewer is a window)"
  puts "skip: V2 the same with a viewer that shows strips (needs a display)"
  puts "skip: V3 every net refused, no viewer open (needs a display)"
  puts "skip: V4 every net refused under multi-plot, a viewer open (needs a display)"
  puts "skip: V5 a picked results file that cannot be read (needs a display)"
  puts "skip: V5b a script's plot with nothing to plot and a picked file that cannot be read (needs a display)"
  puts "skip: V6 a partly refused plot under multi-plot, by the real gesture (needs a display)"
  puts "skip: V7 the viewer's shared landing code with a partly and a wholly refused batch (needs a display)"
  puts "skip: V8 a partly refused plot under single-plot (needs a display)"
  puts "skip: V9a the landing strip of a refused batch under single-plot (needs a display)"
  puts "skip: V9 a refused plot that had moved the target keeps the bold trace (needs a display)"
  puts "skip: R1 Ctrl-4 pressed again with picks queued (needs a display: a real key on the canvas)"
} else {
  proc tops {} { set n 0 ; foreach c [winfo children .] { if {[winfo class $c] eq {Toplevel}} { incr n } } ; return $n }
  # what the viewer shows: its window, the strips of the tab shown with the
  # traces of each, how many tabs, the undo and redo depth, how many graph
  # rectangles the canvas really holds, and every trace of the model whole
  # (the data a trace is kept on is a field of it)
  proc vshow {} {
    set top [wviewer::window_for $::K]
    if {$top eq {}} { return {closed} }
    set gs [dict get [wviewer::layout_for $::K] graphs]
    set tr [lmap G $gs { lmap t [wviewer::dget $G traces {}] { wviewer::dget $t vec {} } }]
    set whole [lmap G $gs { wviewer::dget $G traces {} }]
    set rects {}
    catch {
      wviewer::switch_ctx $::K
      set rects [xschem get rects 2]
    }
    catch {xschem new_schematic switch .drw}
    set ntabs {}
    catch {set ntabs [wviewer::tab_count $::K]}
    return [list $top $tr $ntabs [wviewer::history_depth $::K] $rects $whole]
  }
  proc settle {} { for {set i 0} {$i < 8} {incr i} { update ; after 20 } ; catch {xschem new_schematic switch .drw} ; update }
  # a real Escape on the canvas, as the user presses it; 1 when the mode ended
  proc real_esc {} {
    for {set i 0} {$i < 100} {incr i} {
      if {![up]} { return 1 }
      focus -force .drw ; update
      if {[focus -displayof .drw] eq {.drw}} { event generate .drw <Key-Escape> ; update }
      if {![up]} { return 1 }
      after 30
    }
    return 0
  }
  catch {wviewer::close $K}
  settle
  set T0 [tops]

  # V1: the user's steps
  arm plot
  click 100 0
  set v1 [q]
  click 100 0
  set ::notices {} ; set ::dpcalls {}
  set ended [real_esc]
  settle
  set v1a [list $v1 $ended [vshow] [expr {[tops] - $T0}] $::dpcalls]
  arm plot
  rect {*}$BOX_AB
  rect {*}$BOX_AB
  set ended [real_esc]
  settle
  set v1b [list $ended [vshow] [expr {[tops] - $T0}]]
  arm plot
  set ended [real_esc]
  settle
  check "V1 THE USER'S STEPS, NO VIEWER OPEN: Ctrl-4, a click on A, a click on it again, a real ESC -- the mode ends and the Waveform Viewer is not opened: no window, no strip; the same after a rectangle took back everything, and after ESC with nothing ever clicked (the click queued, the mode ended, the viewer, toplevels more than before, the calls of the plot step; then the rectangle; then nothing clicked)" \
    [list $v1a $v1b [list $ended [vshow] [expr {[tops] - $T0}]]] \
    [list {v(a) 1 closed 0 {}} {1 closed 0} {1 closed 0}]

  # V2: a viewer that shows strips
  arm plot
  click 100 0
  real_esc
  settle
  set shown0 [vshow]
  # the results are written again, later: a plot step that read them now
  # would keep the waveform shown on the earlier run, under another name
  file stat $RAW st0
  mkraw $RAW 10e-9 2.0
  file mtime $RAW [expr {$st0(mtime) + 120}]
  arm plot
  click 100 40
  click 100 40
  real_esc
  settle
  set v2a [vshow]
  arm plot
  rect {*}$BOX_AB
  rect {*}$BOX_AB
  real_esc
  settle
  check "V2 WITH A VIEWER THAT SHOWS A STRIP, AND A NEWER RESULT ON DISK: after a real plot of A the viewer shows one strip with v(a); a pick of B taken back and ESC, and then a rectangle drawn twice and ESC, leave its strips, every trace of them whole (none is moved to, or kept off, the newer result), its tabs, its undo history and the graphs on its canvas as they were (the plot; then each time the same; toplevels more than before)" \
    [list [lrange $shown0 1 4] [expr {$v2a eq $shown0}] [expr {[vshow] eq $shown0}] [expr {[tops] - $T0}]] \
    [list {v(a) 1 {1 0} 1} 1 1 1]
  mkraw $RAW

  # V3: every net refused, no viewer open
  catch {wviewer::close $K}
  settle
  drop
  xschem unhilight_all
  xschem hilight_netname -layer 7 NW
  set stood [lit]
  arm plot {} 1
  rect {*}$BOX_NV
  set ::notices {} ; set ::dpcalls {}
  real_esc
  settle
  check "V3 EVERY NET REFUSED, NO VIEWER OPEN: NV is not in the results; picked and plotted, the plot step is asked, says why it cannot plot it, and the viewer it opened for the plot is closed again with a sentence, so no window with a blank strip is left; the highlight that stood before the mode is back (the calls, the viewer, toplevels more than before, the two sentences, the sheet as it stood, no background error)" \
    [list $::dpcalls [vshow] [expr {[tops] - $T0}] \
          [llength [lsearch -all -inline $::notices {ase: cannot plot 'v(nv)':*}]] \
          [lsearch -all -inline $::notices {ase: Direct Plot — nothing was plotted*}] [expr {[lit] eq $stood}] $::bg] \
    [list {v(nv)} closed 0 1 [list "ase: Direct Plot — nothing was plotted, so the Waveform Viewer it had opened is closed again"] 1 {}]
  xschem unhilight_all

  # V4: every net refused under multi-plot, a viewer open
  arm plot
  click 100 0
  real_esc
  settle
  wviewer::set_plot_mode multi $K
  wviewer::wavehl_remap_apply $K {{0 0 1}}
  set shown0 [vshow]
  arm plot
  rect 290 -60 360 165
  set v4q [q]
  set ::notices {}
  real_esc
  settle
  set v4 [vshow]
  set v4bold [wviewer::wave_hilights $K]
  # ...and what `u` then takes out is the plot before it
  wviewer::undo $K
  settle
  check "V4 EVERY NET REFUSED UNDER MULTI-PLOT, A VIEWER OPEN: NV and NW are not in the results; the plot makes a strip for each and both are refused -- the viewer shows the one strip it showed, its bold trace is still bold, the plot is no undo step (a `u` after it takes out the plot of A before it), and the viewer stays open (the picks; the viewer as before; the bold traces; after u: the strips)" \
    [list $v4q [lrange $shown0 1 4] [expr {$v4 eq $shown0}] $v4bold [lindex [vshow] 1]] \
    [list {v(nv) v(nw)} {v(a) 1 {1 0} 1} 1 {{0 0 1}} {{}}]
  wviewer::set_plot_mode single $K

  # V5: a picked results file that gives nothing to read
  catch {wviewer::close $K}
  settle
  set BAD [file join $scratch empty.raw]
  wfile $BAD "not a results file"
  rename ase::ui::plot_picked_as ase::ui::plot_picked_as_real
  proc ase::ui::plot_picked_as {key sim_t} { return [list $::BAD tran] }
  arm plot
  rect {*}$BOX_A
  set ::notices {} ; set ::dpcalls {}
  real_esc
  settle
  rename ase::ui::plot_picked_as {}
  rename ase::ui::plot_picked_as_real ase::ui::plot_picked_as
  check "V5 THE RESULTS FILE NOT READ: with a file picked in Results > Select that gives nothing to read, a pick of A and ESC plot nothing -- the viewer opened for it is closed again, and the sentence about the file is said once; no row of this band left a background error (the calls, the viewer, toplevels more than before, how many sentences name the file, the closing sentence, background errors)" \
    [list $::dpcalls [vshow] [expr {[tops] - $T0}] \
          [llength [lsearch -all -inline $::notices "*[file tail $BAD]*"]] \
          [llength [lsearch -all -inline $::notices {ase: Direct Plot — nothing was plotted*}]] $::bg] \
    [list {v(a)} closed 0 1 1 {}]
  catch {wviewer::close $K}
  settle

  # V5b: the same file, and a call of the plot step with NOTHING to plot (a
  # script's; the mode's end never makes it): the viewer it opens stays open
  drop
  rename ase::ui::plot_picked_as ase::ui::plot_picked_as_real
  proc ase::ui::plot_picked_as {key sim_t} { return [list $::BAD tran] }
  set ::notices {}
  set v5r [pcall ase::ui::dp_finish $K {}]
  settle
  rename ase::ui::plot_picked_as {}
  rename ase::ui::plot_picked_as_real ase::ui::plot_picked_as
  check "V5b ...BUT A CALL WITH NOTHING TO PLOT LEAVES THE VIEWER IT OPENED: a script's call of the plot step with an empty queue raises the viewer and reads (the suites of the plot's read use it so); with the picked file unreadable it says the sentence about the file, answers 0, and the viewer stays open -- closing it is for a plot that had nets (the answer, the viewer open, how many sentences name the file, how many say the viewer was closed)" \
    [list $v5r [expr {[wviewer::window_for $K] ne {}}] \
          [llength [lsearch -all -inline $::notices "*[file tail $BAD]*"]] \
          [llength [lsearch -all -inline $::notices {ase: Direct Plot — nothing was plotted*}]]] \
    {0 1 1 0}
  catch {wviewer::close $K}
  settle

  # what the plot step answered, each time it was asked
  set ::dprets {}
  proc dp_ret {cmd code result op} { lappend ::dprets $result }
  trace add execution ase::ui::dp_finish leave dp_ret
  # the strips of the tab shown: the traces of each by name; and every trace whole
  proc strips {} { return [lindex [vshow] 1] }
  proc whole {} { return [lindex [vshow] 5] }

  # V6: PARTLY refused under multi-plot, by the real gesture (issue 1908's sibling)
  drop
  xschem unhilight_all
  arm plot
  click 100 0
  real_esc
  settle
  wviewer::set_plot_mode multi $K
  set v6s0 [strips] ; set v6w0 [whole] ; set v6d0 [wviewer::history_depth $K]
  arm plot
  rect 290 -60 360 165
  click 100 40
  set v6q [q]
  set ::notices {} ; set ::dprets {}
  real_esc
  settle
  set v6 [list [strips] [lindex [vshow] 4] [wviewer::history_depth $K] $::dprets [litn] \
               [llength [lsearch -all -inline $::notices {ase: cannot plot *}]]]
  wviewer::undo $K
  settle
  check "V6 A PARTLY REFUSED PLOT UNDER MULTI-PLOT LEAVES NO EMPTY STRIP, BY THE REAL GESTURE: a viewer with one strip v(a); Ctrl-4, a rectangle round NV and NW (not in the results), a click on B, a real ESC -- the viewer shows the new strip of v(b) above v(a) and nothing else, on its canvas too; each refusal is said; the plot answers that it drew, so the picks keep their colours; it is ONE undo step, and `u` takes away exactly what it added (the picks; then: the strips, the graphs on the canvas, the undo and redo depth, the plot's answer, the nets lit, the refusals said; after u: the strips as before, every trace whole as before)" \
    [list $v6q $v6 [expr {[strips] eq $v6s0}] [expr {[whole] eq $v6w0}] $v6s0 $v6d0] \
    [list {v(nv) v(nw) v(b)} [list {v(b) v(a)} 2 {2 0} 1 {B NV NW} 2] 1 1 v(a) {1 0}]
  catch {wviewer::redo $K}
  settle

  # V7: the landing code the Signal Browser and the Calculator share with
  # Direct Plot, called as they call it. The viewer shows v(b) above v(a),
  # multi-plot; the bold trace is v(a)'s and the target its strip.
  drop
  xschem unhilight_all
  wviewer::set_target_strip 1 $K
  wviewer::wavehl_remap_apply $K {{1 0 1}}
  settle
  set v7s0 [strips]
  set v7e [llength [pcall wviewer::plot_signals $K {v(nosuch) v(a) v(nosuch2)}]]
  settle
  set v7a [list $v7e [strips] [lindex [vshow] 4] [wviewer::target_index $K] [wviewer::wave_hilights $K]]
  # ...every signal refused: nothing is left of the call
  set v7e [llength [pcall wviewer::plot_signals $K {v(nosuch) v(nosuch2)}]]
  settle
  set v7b [list $v7e [strips] [lindex [vshow] 4] [wviewer::target_index $K] [wviewer::wave_hilights $K]]
  # ...and an empty strip that was there before the call stays, also when the
  # signal sent to it is refused (the first signal of a batch takes it)
  wviewer::add_graph $K
  settle
  set v7g [strips]
  set v7e [llength [pcall wviewer::plot_signals $K {v(nosuch) v(b)}]]
  settle
  check "V7 THE SHARED LANDING CODE (wviewer::plot_signals, as the Signal Browser and the Calculator call it): of three signals under multi-plot two are refused -- one strip is added, for the one that drew, and the target and the bold trace are still on v(a)'s strip, which moved down by one; a batch refused whole leaves the strips, the canvas, the target and the bold trace as they were; an empty strip the user had made stays, though the signal sent to it was refused, and the strip made for the other signal stays with its trace (before; then each: refusals, strips, graphs on the canvas, target, bold traces; with the user's empty strip: before, refusals, after)" \
    [list $v7s0 $v7a $v7b $v7g $v7e [strips] [lindex [vshow] 4]] \
    [list {v(b) v(a)} [list 2 {v(a) v(b) v(a)} 3 2 {{2 0 1}}] [list 2 {v(a) v(b) v(a)} 3 2 {{2 0 1}}] \
          {v(a) v(b) v(a) {}} 1 {v(b) v(a) v(b) v(a) {}} 5]
  wviewer::wavehl_remap_apply $K {}

  # V8: PARTLY refused under single-plot
  catch {wviewer::close $K}
  settle
  drop
  xschem unhilight_all
  arm plot
  click 100 0
  real_esc
  settle
  set v8s0 [strips] ; set v8w0 [whole]
  arm plot
  rect {*}$BOX_NV
  click 100 40
  set ::notices {} ; set ::dprets {}
  real_esc
  settle
  set v8 [list [strips] [wviewer::history_depth $K] $::dprets [llength [lsearch -all -inline $::notices {ase: cannot plot *}]]]
  wviewer::undo $K
  settle
  check "V8 A PARTLY REFUSED PLOT KEEPS WHAT IT DREW, UNDER SINGLE-PLOT TOO: one net the results hold (B) and one they do not (NV) -- the trace of B is in the strip beside v(a), the plot answers that it drew and is ONE undo step, and `u` takes exactly that trace out again (before; then: the strips, the undo and redo depth, the plot's answer, the refusals said; after u: the strips as before, every trace whole as before)" \
    [list $v8s0 $v8 [expr {[strips] eq $v8s0}] [expr {[whole] eq $v8w0}]] \
    [list v(a) [list {{v(a) v(b)}} {2 0} 1 1] 1 1]

  # V9: a refused plot that had moved the target. A viewer whose first strip
  # is the one a finished run's plot keeps for itself (wviewer::auto_plot_strips
  # readies it), the target on it; single-plot then lands a plot from the
  # schematic in an empty strip if there is one, and moves the target there.
  catch {wviewer::close $K}
  settle
  drop
  xschem unhilight_all
  wviewer::open $K
  settle
  wviewer::auto_plot_strips $K 1
  arm plot
  click 100 0
  real_esc
  settle
  # first, with no empty strip to land in: the landing code makes one at the
  # bottom and takes the target there; called as the Signal Browser calls it
  wviewer::set_target_strip 0 $K
  set v9e [llength [pcall wviewer::plot_signals $K {v(nosuch)}]]
  settle
  check "V9a UNDER SINGLE-PLOT THE LANDING STRIP MADE FOR A REFUSED BATCH GOES TOO, AND THE TARGET IS BACK WHERE THE CALL FOUND IT: the target is the run's own strip, which takes no plot from outside, so the shared landing code makes a strip at the bottom and moves the target onto it; the one signal is refused -- no third strip is left and the target is the run's strip again, not the strip that took the place (refusals, strips, graphs on the canvas, target)" \
    [list $v9e [strips] [lindex [vshow] 4] [wviewer::target_index $K]] [list 1 {{} v(a)} 2 0]
  wviewer::add_graph $K
  wviewer::set_target_strip 0 $K
  wviewer::wavehl_remap_apply $K {{1 0 1}}
  settle
  set v9s0 [list [strips] [wviewer::target_index $K] [wviewer::history_depth $K]]
  arm plot
  rect {*}$BOX_NV
  set ::notices {} ; set ::dprets {}
  real_esc
  settle
  check "V9 A REFUSED PLOT THAT HAD MOVED THE TARGET PUTS IT BACK AND KEEPS THE BOLD TRACE: the run's own strip (the target), a strip with v(a) whose trace is bold, and an empty strip; under single-plot a plot of NV lands in the empty strip and takes the target there, and NV is refused -- the target is back on the run's strip, the plot is no undo step, and v(a) is still bold (before: strips, target, undo and redo depth; the plot's answer; after: the same three; the bold traces)" \
    [list $v9s0 $::dprets [list [strips] [wviewer::target_index $K] [wviewer::history_depth $K]] [wviewer::wave_hilights $K]] \
    [list [list {{} v(a) {}} 0 {2 0}] 0 [list {{} v(a) {}} 0 {2 0}] {{1 0 1}}]
  catch {trace remove execution ase::ui::dp_finish leave dp_ret}
  catch {wviewer::close $K}
  settle

  # ===========================================================================
  # R — Ctrl-4 pressed again while the mode is up with picks (issue 1912)
  # ===========================================================================
  # the Cadence profile's key, made by hand (the test home has no profile)
  set r1old [bind .drw <Control-Key-4>]
  bind .drw <Control-Key-4> {ase::direct_plot_for_current; break}
  proc real_ctrl4 {} {
    for {set i 0} {$i < 100} {incr i} {
      focus -force .drw ; update
      if {[focus -displayof .drw] eq {.drw}} { event generate .drw <Control-Key-4> ; update ; return 1 }
      after 30
    }
    return 0
  }
  drop
  xschem unhilight_all
  real_ctrl4
  set r1a [list [up] [expr {[up] ? $::ase::ui::sod($K,canvas) : {-}}]]
  rect {*}$BOX_AB
  set r1q [q]
  set ::notices {} ; set ::dpcalls {}
  real_ctrl4
  set r1b [list [up] [expr {[up] ? $::ase::ui::sod($K,canvas) : {-}}] [q] $::dpcalls \
                [string match {*sod_esc*} [bind .drw <Key-Escape>]] [strips] \
                [llength [lsearch -all -inline $::notices {ase: Direct Plot — 2 trace(s) queued}]] \
                [llength [lsearch -all -inline $::notices {ase: Direct Plot — click wires*}]]]
  settle
  set r1c [litn]
  set r1e [real_esc]
  settle
  check "R1 CTRL-4 PRESSED AGAIN WITH PICKS QUEUED: the mode that was up ends as at ESC -- its two traces are plotted and the CIW says so -- and the new mode comes up ON THE SCHEMATIC, not on the Waveform Viewer the plot left current: ESC is the mode's there, the colours of the plot are set aside while it is up, and a real ESC with nothing picked ends it and puts them back (first key: the mode up, its canvas; the picks; second key: the mode up, its canvas, its queue, what the plot step was handed, ESC bound to the mode on the schematic, the viewer's strips, the queued sentence, the entry sentence; the nets lit while it is up; ESC ended it; the nets lit after)" \
    [list $r1a $r1q $r1b $r1c $r1e [up] [litn]] \
    [list {1 .drw} {v(a) v(b)} [list 1 .drw {} {{v(a) v(b)}} 1 {{v(a) v(b)}} 1 1] {} 1 0 {A B}]
  bind .drw <Control-Key-4> $r1old
  catch {wviewer::close $K}
}

drop
xschem unhilight_all
xschem unselect_all
xschem set modified 0

} err]} { puts "FATAL: $err\n$::errorInfo" ; incr fail }

catch {trace remove execution ase::ui::dp_finish enter dp_spy}
catch {ase::session_close $K}

# The completion sentinel tests/banner_rule.tcl's banner_complete requires of a
# registered case, printed only when every check passed. The verdict line stays
# last: the regression driver carries a case's last verdict line into its block.
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
