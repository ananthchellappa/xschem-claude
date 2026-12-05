# A rectangle picks nets in Direct Plot and Select On Design (issue 1902).
#
# The user's request: in the Ctrl-4 "select signals to plot" mode only a click
# could choose. A press and a drag must choose too, by the editor's own rule for
# its selection rectangle: dragged to the right the nets wholly inside, dragged
# to the left every net the rectangle crosses. Nets only -- a pin and a source
# are a click's. (Until issue 1907 a rectangle only ever added; since then a net
# it takes that is picked already is taken back, as a click on it does. Rows
# R7, R8, R12 and R12b hold the new rule here; test_sod_rect_toggle_1907 the
# rest of it.)
#
# What is under test, in three layers:
#   E*  the engine: `xschem nets_in` (which wires and net labels a box takes, by
#       select_inside()'s and select_touch()'s own tests, read-only) and `xschem
#       pick_band` (the area select's rubber band with the selecting taken out)
#   R*  ase::ui::sod_rect, called with a box: order, one row per net, what is
#       picked already, buses, the sentences, the outputs flavour
#   G*  the gesture, through real Tk events on the canvas: the press notes, the
#       drag draws, the release picks; a click is taken at the release; ESC
#       cancels a rectangle; the editor's selection is never touched
#
# MUST run under X (real pointer and key events):
#   tests/headless/run_suites.sh test_sod_rect_1902
if {[catch {winfo exists .}]} { puts "RESULT: SKIP (needs Tk/X; real pointer events)"; flush stdout; exit 0 }
update idletasks
focus -force .drw
update idletasks

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}

set no_recent_files 1

set here    [file normalize [file dirname [info script]]]
set repo    [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
set scratch [test_scratch sod_rect_1902]
test_sim_registry_isolate

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc sx {u} { expr {int(round(($u + [xschem get xorigin]) / [xschem get zoom]))} }
proc sy {v} { expr {int(round(($v + [xschem get yorigin]) / [xschem get zoom]))} }
proc selstate {} { list [xschem selected_set] [xschem get lastsel] }

if {[catch {

# --- fixture -------------------------------------------------------------------
# five horizontal wires, 40 units apart, each 200 long, and two vertical ones:
#   y=0    NA       a net label at its left end
#   y=40   NB       a net label at its left end
#   y=80   (none)   an unnamed net
#   y=120  D[1:0]   a bus
#   y=200  NL       a wire with lock=true
#   x=300  NV, x=350 NW   vertical, from y=-40 to y=160
# and two devices away from every wire: R1 (a resistor) and V1 (a source).
wfile [file join $scratch rc.sch] {v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N 0 0 200 0 {}
N 0 40 200 40 {}
N 0 80 200 80 {}
N 0 120 200 120 {}
N 300 -40 300 160 {}
N 350 -40 350 160 {}
N 0 200 200 200 {lock=true}
C {devices/lab_pin} 0 0 0 0 {name=l1 lab=NA}
C {devices/lab_pin} 0 40 0 0 {name=l2 lab=NB}
C {devices/lab_pin} 0 120 0 0 {name=l3 lab=D[1:0]}
C {devices/lab_pin} 300 -40 0 0 {name=l4 lab=NV}
C {devices/lab_pin} 350 -40 0 0 {name=l5 lab=NW}
C {devices/lab_pin} 0 200 0 0 {name=l6 lab=NL}
C {devices/res} 500 -200 0 0 {name=R1 value=1k}
C {devices/vsource} 500 300 0 0 {name=V1 value=1}}

set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
xschem load [file join $scratch rc.sch]
xschem zoom_full; update idletasks
set UN [xschem net_name_at -wire 2]      ;# the unnamed net's token, `#net<n>`

# --- harness -------------------------------------------------------------------
# The plot queue is the real one. The viewer is stood in for by a fixed palette
# (the mode asks it for the colours of the next n traces), the plot by a
# recorder, the bus dialog by an answer the row sets, and the session of the
# outputs flavour by one dict.
set ::notices {}
if {[info commands ciw_echo] ne {}} { rename ciw_echo real_ciw_echo }
proc ciw_echo {msg args} { lappend ::notices $msg }
proc wviewer::predict_colors {token n} { return [lrange {4 5 6 7 8 9 10 11 12 13 14 15} 0 [expr {$n - 1}]] }
rename ase::ui::dp_finish ase::ui::dp_finish_real
proc ase::ui::dp_finish {key queue {qcolors {}}} { set ::plotted [list $queue $qcolors] ; incr ::nplot }
set ::plotted {} ; set ::nplot 0
rename ase::ui::bus_dialog ase::ui::bus_dialog_real
set ::dlg_asked {} ; set ::dlg_answer all
proc ase::ui::bus_dialog {key token bits} {
  lappend ::dlg_asked [list $token $bits]
  set a [lindex $::dlg_answer 0]
  if {[llength $::dlg_answer] > 1} { set ::dlg_answer [lrange $::dlg_answer 1 end] }
  if {$a eq {all}} { return $bits }
  if {$a eq {cancel}} { return {} }
  return $a
}
set ::ST [dict create outputs {}]
rename ase::session_state ase::session_state_real
proc ase::session_state {key} { if {$key eq {K}} { return $::ST } ; return [ase::session_state_real $key] }
rename ase::session_update ase::session_update_real
proc ase::session_update {key st} { if {$key eq {K}} { set ::ST $st ; return } ; return [ase::session_update_real $key $st] }
rename ase::ui::populate ase::ui::populate_real
proc ase::ui::populate {key} { incr ::npop }
rename ase::ui::outputs_tab ase::ui::outputs_tab_real
proc ase::ui::outputs_tab {key {tab {}}} { return }
set ::npop 0

# the expression a pick of net token `tok` queues, as the click path spells it
proc ex {tok} {
  return [ase::ui::sod_expr voltage [ase::ui::sod_qualify voltage $tok [ase::ui::sod_base_level K]] [ase::ui::sod_case_mode K]]
}
proc arm {{mode plot} {flavor {save 1 plot 0}}} {
  catch {ase::ui::sod_end K}
  array unset ::ase::ui::sod K,*
  unset -nocomplain ::ase::ui::sod(active)
  xschem unhilight_all
  if {$mode eq {plot}} {
    ase::ui::select_on_design K {save 0 plot 1} plot 0
  } else {
    ase::ui::select_on_design K $flavor outputs 0
  }
  set ::notices {} ; set ::dlg_asked {} ; set ::dlg_answer all
  update idletasks
}
proc q {} { return $::ase::ui::sod(K,queue) }
proc qc {} { return $::ase::ui::sod(K,qcolors) }
proc rows {} { return [lmap o [ase::state_get $::ST outputs] { list [ase::state_get $o expr] [ase::state_get $o plot] [ase::state_get $o save] }] }
# the last sentence the mode said
proc said {} { return [lindex $::notices end] }

# real events: every press is two seconds later than the last on the event
# clock, so no two of them are a double click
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
# what the editor and the mode hold with the button down: the rectangle's bit of
# the editor's state word, the mode's rectangle, the number of objects selected
proc held {} { list [expr {([xschem get ui_state] & 16) ? 1 : 0}] [xschem pick_band active] [xschem get lastsel] }
# a drag from (x0,y0) to (x1,y1) through the midpoint; answers {held at the end, the prompt then}
proc ev_drag {x0 y0 x1 y1} {
  ev_press $x0 $y0
  ev_move [expr {($x0 + $x1) / 2.0}] [expr {($y0 + $y1) / 2.0}]
  ev_move $x1 $y1
  set mid [list [held] [ase::ui::sod_prompt_now K]]
  ev_release $x1 $y1
  return $mid
}

# =============================================================================
# E — the engine
# =============================================================================
check "E0 fixture: the seven wires carry the nets the rows below name, the third an unnamed one" \
  [list [lmap i {0 1 3 4 5 6} { xschem net_name_at -wire $i }] [string match {#net*} $UN]] \
  {{NA NB {D[1:0]} NV NW NL} 1}
check "E1 nets_in, the box rule: a box that holds the NA and NB wires whole answers those two wires, upper left end first, and then the two net labels on their ends, which it holds too" \
  [xschem nets_in -5 -5 205 45] {{NA 0 0 wire 0} {NB 0 40 wire 1} {NA 0 0 instance 0} {NB 0 40 instance 1}}
check "E1b ...and a box that only crosses them answers nothing" \
  [xschem nets_in 50 -5 150 85] {}
check "E2 nets_in -touch, the crossing rule: the same box answers every wire it crosses, each with the upper left end of the part inside the box" \
  [xschem nets_in 50 -5 150 85 -touch] [list {NA 50 0 wire 0} {NB 50 40 wire 1} [list $UN 50 80 wire 2]]
check "E2b ...vertical wires the same way: the point is where the wire enters the box from above" \
  [xschem nets_in 290 0 360 10 -touch] {{NV 300 0 wire 4} {NW 350 0 wire 5}}
check "E3 the corners may come in any order" \
  [list [xschem nets_in 150 85 50 -5 -touch] [xschem nets_in 205 45 -5 -5]] \
  [list [list {NA 50 0 wire 0} {NB 50 40 wire 1} [list $UN 50 80 wire 2]] {{NA 0 0 wire 0} {NB 0 40 wire 1} {NA 0 0 instance 0} {NB 0 40 instance 1}}]
check "E4 a net label wholly inside the box answers with its net and its origin, as an instance; the wire it sits on, which reaches out of the box, does not" \
  [xschem nets_in -40 -10 5 15] {{NA 0 0 instance 0}}
check "E4b ...and under -touch a label the box touches answers beside the wire" \
  [xschem nets_in -40 -10 5 15 -touch] {{NA 0 0 wire 0} {NA 0 0 instance 0}}
check "E5 a lock=true wire answers like any other: a lock gates edits (the wire, then the label on its end)" \
  [xschem nets_in -5 195 205 205] {{NL 0 200 wire 6} {NL 0 200 instance 5}}
check "E6 a device is not a net: a box round the resistor and one round the source answer nothing, by either rule" \
  [list [xschem nets_in 470 -240 550 -160] [xschem nets_in 470 -240 550 -160 -touch] [xschem nets_in 470 260 550 340 -touch]] {{} {} {}}
xschem unselect_all
xschem select instance R1
set sel0 [selstate]
xschem set modified 0
set m0 [xschem get modified]
xschem nets_in -100 -100 400 300 -touch
check "E7 nets_in is read-only: the selection and the modified flag are what they were" \
  [list [expr {[selstate] eq $sel0 ? {as before} : [selstate]}] [expr {[xschem get modified] eq $m0 ? {as before} : [xschem get modified]}]] \
  {{as before} {as before}}
check "E7b its usage is said for too few words and for a seventh word that is not -touch, and a corner that is no number is an error, not a zero" \
  [list [catch {xschem nets_in 1 2 3} e] $e [catch {xschem nets_in 0 0 1 1 -tuch} e2] $e2 \
        [catch {xschem nets_in a 0 1 1} e3] [string match {expected floating-point number*} $e3]] \
  {1 {usage: xschem nets_in x1 y1 x2 y2 [-touch]} 1 {usage: xschem nets_in x1 y1 x2 y2 [-touch]} 1 1}

# the band, by its commands: the pointer is put where the free corner should be
# with a plain pointer motion, as the mode does
set ui0 [xschem get ui_state]
check "E8 pick_band: none up at first; `end` and `cancel` with none up answer nothing and 0; `rubber` 0" \
  [list [xschem pick_band active] [xschem pick_band end] [xschem pick_band cancel] [xschem pick_band rubber]] {0 {} 0 0}
set st [xschem pick_band start 150 85]
set st2 [xschem pick_band start 1 1]
set up [list [xschem pick_band active] [expr {([xschem get ui_state] & 16) ? 1 : 0}]]
event generate .drw <Motion> -x [sx 50] -y [sy -10] ; update
set rb [xschem pick_band rubber]
set mid [selstate]
set box [xschem pick_band end]
check "E8b a band is started at a point, a second start while it is up is refused, the band is the area select's (its bit is in the editor's state word), it follows the pointer, and `end` answers the box in order with the side it was dragged to -- here to the LEFT (started; the second start; up and the bit; rubber; the box to within a pixel; the direction)" \
  [list $st $st2 $up $rb \
        [expr {abs([lindex $box 0] - 50) < 2 && abs([lindex $box 1] + 10) < 2 && [lindex $box 2] == 150 && [lindex $box 3] == 85}] [lindex $box 4]] \
  {1 0 {1 1} 1 1 1}
check "E8c THE BAND SELECTS NOTHING: with a device selected before it and three wires inside it, the selection while it was up and after it is what it was, and the editor's state word is as before" \
  [list [expr {$mid eq $sel0 ? {as before} : $mid}] [expr {[selstate] eq $sel0 ? {as before} : [selstate]}] \
        [expr {[xschem get ui_state] == $ui0 ? {as before} : [xschem get ui_state]}] [xschem pick_band active]] \
  {{as before} {as before} {as before} 0}
xschem pick_band start 0 0
event generate .drw <Motion> -x [sx 120] -y [sy 60] ; update
xschem pick_band rubber
set boxr [xschem pick_band end]
xschem pick_band start 0 0
set cn [xschem pick_band cancel]
check "E8d dragged to the RIGHT the direction is 0; and `cancel` takes a band away and answers 1 (the direction; cancel; up after it; the state word)" \
  [list [lindex $boxr 4] $cn [xschem pick_band active] [expr {[xschem get ui_state] == $ui0 ? {as before} : [xschem get ui_state]}]] \
  {0 1 0 {as before}}
check "E8e its usage is said for an unknown word and for a start with no point" \
  [list [catch {xschem pick_band nope} e] $e [catch {xschem pick_band start 1} e2] $e2] \
  {1 {usage: xschem pick_band start x y | rubber | end | cancel | active} 1 {usage: xschem pick_band start x y}}
xschem unselect_all

# the editor's own rectangle, with no mode up: it still selects, a band of the
# mode's cannot be started over it, and it is no band of the mode's
set ::clk 50000
event generate .drw <Motion> -x [sx -20] -y [sy -20] ; update
event generate .drw <ButtonPress-1> -x [sx -20] -y [sy -20] -time $::clk ; update
event generate .drw <Motion> -x [sx 100] -y [sy 30] -state 256 -time [incr ::clk 20] ; update
event generate .drw <Motion> -x [sx 210] -y [sy 60] -state 256 -time [incr ::clk 20] ; update
set ed_up [expr {([xschem get ui_state] & 16) ? 1 : 0}]
set ed_start [xschem pick_band start 0 0]
set ed_band [xschem pick_band active]
event generate .drw <ButtonRelease-1> -x [sx 210] -y [sy 60] -state 256 -time [incr ::clk 20] ; update
check "E9 THE EDITOR'S OWN RECTANGLE IS AS IT WAS: with no mode up a real drag starts it, a band of the mode's is refused over it and it is none itself, and its release selects what it holds -- the NA and NB wires and their labels (its bit; the refused start; no band; objects selected after the release, more than three)" \
  [list $ed_up $ed_start $ed_band [expr {[xschem get lastsel] > 3 ? 1 : [xschem get lastsel]}]] {1 0 0 1}
xschem unselect_all
update idletasks
# a band of the mode's left up in a window (its release never came to the mode):
# the editor's own left press there ends it, and is an ordinary click
xschem pick_band start 0 0
event generate .drw <Motion> -x [sx 120] -y [sy 60] ; update
xschem pick_band rubber
set stale [list [xschem pick_band active] [expr {([xschem get ui_state] & 16) ? 1 : 0}]]
event generate .drw <Motion> -x [sx 100] -y [sy 80] ; update
event generate .drw <ButtonPress-1> -x [sx 100] -y [sy 80] -time [incr ::clk 3000] ; update
event generate .drw <ButtonRelease-1> -x [sx 100] -y [sy 80] -state 256 -time [incr ::clk 20] ; update
check "E10 A BAND LEFT UP IS ENDED BY THE EDITOR'S OWN LEFT PRESS: with a band of the mode's up and no mode holding the canvas, a real click on the unnamed wire ends the band and selects that wire, as a click does (the band up and its bit before; the band and the bit after; objects selected)" \
  [list $stale [list [xschem pick_band active] [expr {([xschem get ui_state] & 16) ? 1 : 0}]] [xschem get lastsel]] \
  {{1 1} {0 0} 1}
xschem unselect_all
update idletasks

# =============================================================================
# R — the nets of a rectangle, by the proc
# =============================================================================
set EA [ex NA] ; set EB [ex NB] ; set EU [ex $UN] ; set EV [ex NV] ; set EW [ex NW]
check "R0 fixture: the expressions the rows name are the click path's own" \
  [list $EA $EB $EV $EW [string match {v(net*)} $EU]] {v(na) v(nb) v(nv) v(nw) 1}

arm
ase::ui::sod_rect K -5 -5 205 45 0
check "R1 DRAGGED TO THE RIGHT, THE NETS WHOLLY INSIDE: a box that holds the NA and NB wires whole queues those two, the upper one first, each in the colour of its place in the queue, and one sentence says what the rectangle did" \
  [list [q] [qc] [said]] \
  [list [list $EA $EB] {4 5} "ase: Direct Plot — the rectangle took 2 nets: 2 traces queued"]
check "R1b ...and each is coloured on the schematic, as a click colours it" \
  [list [xschem netname_hilighted NA] [xschem netname_hilighted NB] [xschem netname_hilighted $UN]] {1 1 0}

arm
ase::ui::sod_rect K 50 -5 150 85 0
check "R2 a box dragged to the right that only CROSSES wires takes nothing and says so, with what to do instead" \
  [list [q] $::notices] \
  [list {} [list "ase: Direct Plot — no net lies wholly inside that rectangle; drag it leftward to take every net it crosses"]]

arm
ase::ui::sod_rect K 50 -5 150 85 1
check "R3 DRAGGED TO THE LEFT, EVERY NET IT CROSSES: the same box queues the three nets it crosses, top to bottom, the unnamed one among them" \
  [list [q] [qc] [said]] \
  [list [list $EA $EB $EU] {4 5 6} "ase: Direct Plot — the rectangle took 3 nets: 3 traces queued"]

arm
set ::select_touch 0
ase::ui::sod_rect K 50 -5 150 85 1
set off_q [q] ; set off_said $::notices
ase::ui::sod_rect K -5 -5 205 45 1
set ::select_touch 1
check "R4 THE EDITOR'S OWN SETTING DECIDES: with select_touch off a rectangle dragged to the left takes the nets wholly inside it, as the editor's does -- the crossing box takes nothing and the sentence says which setting would change that; the box that holds two wires takes them" \
  [list $off_q $off_said [q]] \
  [list {} [list "ase: Direct Plot — no net lies wholly inside that rectangle (with the editor's select_touch on, a rectangle dragged leftward takes every net it crosses)"] [list $EA $EB]]

arm
ase::ui::sod_rect K -40 -10 205 15 1
check "R5 ONE NET IS TAKEN ONCE: a box that crosses the NA wire and touches its label queues one trace" \
  [list [q] [said]] [list [list $EA] "ase: Direct Plot — the rectangle took 1 net: 1 trace queued"]

arm
ase::ui::sod_rect K 290 0 360 10 1
check "R6 AT ONE HEIGHT, LEFT TO RIGHT: two vertical wires crossed by one box are queued in the order they stand" \
  [q] [list $EV $EW]

arm
ase::ui::sod_click K 100 40
set c1 [list [q] [qc]]
set ::notices {}
ase::ui::sod_rect K 50 -5 150 85 1
check "R7 A NET THAT IS PICKED ALREADY IS TAKEN BACK, AS A CLICK ON IT WOULD (issue 1907; until then it stayed as it was): with NB queued by a click, a box that crosses NA, NB and the unnamed net queues the other two and takes NB back -- NB's colour comes free and the unnamed net, queued after it, gets it -- and the sentence counts both (after the click; the queue; the colours; what was said)" \
  [list $c1 [q] [qc] $::notices] \
  [list [list [list $EB] 4] [list $EA $EU] {5 4} \
        [list "ase: queued trace '$EA'" "ase: took back trace '$EB' — click it again to queue it" "ase: queued trace '$EU'" \
              "ase: Direct Plot — the rectangle took 3 nets: 2 traces queued, 1 taken back — draw it again to put it back"]]
set ::notices {}
ase::ui::sod_rect K 50 -5 150 85 1
check "R8 THE SAME RECTANGLE AGAIN PUTS BACK WHAT WAS PICKED BEFORE THE FIRST (issue 1907; until then a rectangle never took back): NA and the unnamed net are taken back and NB is queued again, alone as it was after the click, and only NB carries a colour (the queue; what was said; NA and NB highlighted)" \
  [list [q] $::notices \
        [xschem netname_hilighted NA] [xschem netname_hilighted NB]] \
  [list [list $EB] [list "ase: took back trace '$EA' — click it again to queue it" "ase: queued trace '$EB'" "ase: took back trace '$EU' — click it again to queue it" \
                         "ase: Direct Plot — the rectangle took 3 nets: 1 trace queued, 2 taken back — draw it again to put them back"] 0 1]

# buses
arm
set ::dlg_answer {{D[0]}}
ase::ui::sod_rect K 50 75 150 125 1
set bus_q [q] ; set bus_asked $::dlg_asked ; set bus_said [said]
arm
set ::dlg_answer cancel
ase::ui::sod_rect K 50 75 150 125 1
check "R9 A BUS OPENS ITS BIT DIALOG, AS A CLICK ON IT DOES: a box that crosses the unnamed net and the bus asks once, for the bus with its two bits, and queues the net and the bit chosen; with the dialog cancelled the bus is left out, the net is still taken and the sentence names the bus (the queue; what was asked; the sentence; then with Cancel: the queue, the sentence)" \
  [list $bus_q $bus_asked $bus_said [q] [said]] \
  [list [list $EU [ex {D[0]}]] {{{D[1:0]} {{D[1]} {D[0]}}}} "ase: Direct Plot — the rectangle took 2 nets: 2 traces queued" \
        [list $EU] "ase: Direct Plot — the rectangle took 2 nets: 1 trace queued, 1 bus left out (D\[1:0\])"]
set w [ase::ui::bus_dialog_build {} {D[1:0]} {{D[1]} {D[0]}}]
update
set all_there [list [winfo exists $w.btns.all] [$w.btns.all cget -text]]
set none [ase::ui::bus_dialog_selected $w]
$w.btns.all invoke
set every [ase::ui::bus_dialog_selected $w]
destroy $w
update
check "R9b THE BIT DIALOG HAS A BUTTON THAT SELECTS EVERY BIT (the user's condition for the dialog in a rectangle): it is there, it is called All, nothing is selected when the dialog opens, and pressing it selects both bits" \
  [list $all_there $none $every] {{1 All} {} {{D[1]} {D[0]}}}

# devices
arm
ase::ui::sod_rect K 470 -240 550 340 1
set dev_only [list [q] $::notices]
arm
ase::ui::sod_rect K 280 -50 560 340 1
check "R10 NETS ONLY: a box round the resistor and the source alone crosses no net and queues nothing -- no terminal current and no source current; a box that also crosses the two vertical wires queues those two nets and nothing of the devices" \
  [list $dev_only [q]] \
  [list [list {} [list "ase: Direct Plot — the rectangle crosses no net"]] [list $EV $EW]]

# a window that does not show the session's design
arm
rename ase::ui::sod_design_shown ase::ui::sod_design_shown_real
proc ase::ui::sod_design_shown {key} { return 0 }
ase::ui::sod_rect K 50 -5 150 85 1
set else_q [q] ; set else_said $::notices
rename ase::ui::sod_design_shown {}
rename ase::ui::sod_design_shown_real ase::ui::sod_design_shown
check "R11 A RECTANGLE IN A WINDOW THAT DOES NOT SHOW THE SESSION'S DESIGN queues nothing and says what a click there says" \
  [list $else_q [llength $else_said] [string match {ase: nothing queued — this window shows neither the session's design*} [lindex $else_said 0]]] \
  {{} 1 1}

# the outputs flavour
set ::ST [dict create outputs [list [dict create name mine expr $EB plot 0 save 1]]]
arm outputs {save 1 plot 0}
ase::ui::sod_rect K 50 -5 150 85 1
check "R12 IN SELECT ON DESIGN THE RECTANGLE WRITES ROWS: To Be Saved's flavour, with a row for NB saved before the mode -- the box that crosses NA, NB and the unnamed net adds a saved row for each of the other two and takes the NB row back, as a click on NB would (issue 1907; until then it was left), and the sentence speaks of outputs (the rows as expression, Plot, Save; the first row whole; what was said last; the count the mode will report)" \
  [list [rows] [lindex [ase::state_get $::ST outputs] 0] [said] $::ase::ui::sod(K,count)] \
  [list [list [list $EA 0 1] [list $EU 0 1]] [dict create name {} expr $EA plot 0 save 1] \
        "ase: Select On Design — the rectangle took 3 nets: 2 outputs queued, 1 taken back — draw it again to put it back" 2]
ase::ui::sod_rect K 50 -5 150 85 1
check "R12b ...and the same rectangle again leaves the rows as they were before the first: the two rows it added go and the NB row is back whole, its name with it (the rows; the first row whole)" \
  [list [rows] [lindex [ase::state_get $::ST outputs] 0]] \
  [list [list [list $EB 0 1]] [dict create name mine expr $EB plot 0 save 1]]
catch {ase::ui::sod_end K}
set ::ST [dict create outputs {}]

# =============================================================================
# G — the gesture, through real events
# =============================================================================
focus -force .drw
update
set pre {}
foreach s {<ButtonPress-1> <Double-Button-1> <ButtonRelease-1> <B1-Motion> <Key-Escape>} { lappend pre [bind .drw $s] }
arm
set now {}
foreach s {<ButtonPress-1> <Double-Button-1> <ButtonRelease-1> <B1-Motion> <Key-Escape>} { lappend now [bind .drw $s] }
check "G1 THE SLOTS OF A MODE THAT TAKES A RECTANGLE: the press notes where it is, the double click is that press marked as a further one, the release picks, the motion with the button held draws the rectangle, ESC cancels a rectangle or ends the mode -- and each is known as the mode's own script" \
  [list [expr {$now eq [list [ase::ui::sod_down_script K] [ase::ui::sod_down_script K 1] [ase::ui::sod_up_script K] [ase::ui::sod_drag_script K] [ase::ui::sod_esc_script K]]}] \
        [lmap s $now { ase::ui::sod_own_script $s }]] \
  {1 {1 1 1 1 1}}
set ::ase::ui::sod(KD,mode) diff
check "G1b the difference flavour takes one net per click and no rectangle: its press and double click are the pick, its release and held motion are swallowed, its ESC ends the mode" \
  [list [ase::ui::sod_takes_rect KD] [ase::ui::sod_takes_rect K] \
        [lmap {r s scr} [ase::ui::sod_slots KD] { expr {$r eq {prevdestroy} ? [continue] : $scr} }]] \
  [list 0 1 [list [ase::ui::sod_press_script KD] [ase::ui::sod_press_script KD] break break "ase::ui::sod_end KD; break"]]
array unset ::ase::ui::sod KD,*

# a click is taken at the release
xschem unselect_all
xschem select instance R1
set gsel [selstate]
arm
ev_press 100 0
set at_press [list [q] [info exists ::ase::ui::sod(K,press)]]
ev_release 100 0
check "G2 A CLICK IS TAKEN AT THE RELEASE: the press on the NA wire queues nothing and is on record; the release queues the net, once, and the press is forgotten (at the press; the queue; the press on record after)" \
  [list $at_press [q] [info exists ::ase::ui::sod(K,press)]] [list {{} 1} [list $EA] 0]

arm
ev_press 100 40
ev_move [expr {100 + 4 * [xschem get zoom]}] [expr {40 + 5 * [xschem get zoom]}]
set drift [held]
ev_release [expr {100 + 4 * [xschem get zoom]}] [expr {40 + 5 * [xschem get zoom]}]
check "G3 A HAND THAT DRIFTS IS STILL A CLICK: a press on the NB wire, the pointer moved five pixels with the button down -- inside the drift a click is allowed -- and the release: no rectangle was started, and the click is taken at the point of the PRESS, on NB (the allowance; the editor's rectangle bit, the mode's rectangle and the selection count with the button down; the queue)" \
  [list [ase::ui::sod_drag_slop] $drift [q]] [list 8 [list 0 0 [lindex $gsel 1]] [list $EB]]

arm
set g4 [ev_drag -10 -15 210 55]
check "G4 A DRAG TO THE RIGHT TAKES THE NETS WHOLLY INSIDE: from above and left of the NA wire to below and right of the NB wire -- with the button down the mode's rectangle is up, the editor's state word carries the rectangle's bit, the selection is what it was and the prompt says what the release will take; the release queues the two nets (held; the prompt; the queue; the sentence)" \
  [list [lindex $g4 0] [lindex $g4 1] [q] [said]] \
  [list [list 1 1 [lindex $gsel 1]] {select signals to plot — rectangle: the nets wholly inside it (a picked one is taken back)} [list $EA $EB] \
        "ase: Direct Plot — the rectangle took 2 nets: 2 traces queued"]
check "G4b ...and after the release nothing of the rectangle is left: no band, the editor's state word without its bit, the press forgotten, and the device selected before the mode still the selection" \
  [list [held] [info exists ::ase::ui::sod(K,press)] [info exists ::ase::ui::sod(K,band)] [expr {[selstate] eq $gsel ? {as before} : [selstate]}]] \
  [list [list 0 0 [lindex $gsel 1]] 0 0 {as before}]

arm
set g5 [ev_drag 150 95 50 -10]
check "G5 A DRAG TO THE LEFT TAKES EVERY NET IT CROSSES, which is how several nets are picked in one stroke: from below the unnamed net to above NA, across three wires -- the prompt says so with the button down, and the release queues the three, top to bottom (held; the prompt; the queue; the sentence; the selection)" \
  [list [lindex $g5 0] [lindex $g5 1] [q] [said] [expr {[selstate] eq $gsel ? {as before} : [selstate]}]] \
  [list [list 1 1 [lindex $gsel 1]] {select signals to plot — rectangle: every net it crosses (a picked one is taken back)} [list $EA $EB $EU] \
        "ase: Direct Plot — the rectangle took 3 nets: 3 traces queued" {as before}]

# ESC with the button down
arm
focus -force .drw ; update
set ::nplot 0
ev_press 150 95
ev_move 100 40
ev_move 50 -10
set up [held]
event generate .drw <Key-Escape> ; update
set after_esc [list [held] [info exists ::ase::ui::sod(active)] [ase::ui::sod_own_script [bind .drw <ButtonPress-1>]] [said]]
ev_move 40 -20
set still [held]
ev_release 40 -20
check "G6 ESC WITH THE BUTTON DOWN CANCELS THE RECTANGLE AND NOT THE MODE: a rectangle dragged across three wires, then a real Escape -- the rectangle is gone, the mode is still up and still holds the canvas, and one sentence says nothing was taken; a further motion draws no new rectangle and the release picks nothing (up before; after the key: held, the mode, the press slot, the sentence; after the motion; the queue; nothing plotted)" \
  [list $up $after_esc $still [q] $::nplot] \
  [list [list 1 1 [lindex $gsel 1]] [list [list 0 0 [lindex $gsel 1]] 1 1 "ase: Direct Plot — rectangle cancelled, nothing taken"] \
        [list 0 0 [lindex $gsel 1]] {} 0]
ev_press 100 0
ev_release 100 0
set q6 [q]
event generate .drw <Key-Escape> ; update
set now {}
foreach s {<ButtonPress-1> <Double-Button-1> <ButtonRelease-1> <B1-Motion> <Key-Escape>} { lappend now [bind .drw $s] }
check "G6b ...the mode goes on: a click then queues its net, and Escape with no rectangle up ends the mode, plots what is queued and hands the five slots back as they were before the mode (the queue; plotted; the mode; the slots)" \
  [list $q6 $::plotted [info exists ::ase::ui::sod(active)] [expr {$now eq $pre ? {as before} : $now}]] \
  [list [list $EA] [list [list $EA] 4] 0 {as before}]

# the mode ended, and paused, with a rectangle up
arm
ev_press 150 95
ev_move 100 40
set up [held]
ase::ui::sod_end K
set ended [list [held] [info exists ::ase::ui::sod(active)]]
ev_release 100 40
check "G7 THE MODE ENDED WITH A RECTANGLE UP TAKES THE RECTANGLE WITH IT: no band and no bit are left in the editor, and the release that follows -- the editor's now -- selects nothing new (up before; after the end; the selection after the release)" \
  [list $up $ended [expr {[selstate] eq $gsel ? {as before} : [selstate]}]] \
  [list [list 1 1 [lindex $gsel 1]] [list [list 0 0 [lindex $gsel 1]] 0] {as before}]
arm
ev_press 150 95
ev_move 100 40
set up [held]
set sus [cmdmode::suspend_all]
set paused [list [held] [info exists ::ase::ui::sod(K,suspended)] [info exists ::ase::ui::sod(K,press)]]
ev_release 100 40
set paused_sel [expr {[selstate] eq $gsel ? {as before} : [selstate]}]
set res [cmdmode::resume_all .drw]
ev_press 100 0
ev_release 100 0
check "G8 A MODE PAUSED WITH A RECTANGLE UP (a descend) loses the rectangle and the press, and comes back whole: no band while paused, the release that follows -- the editor's -- changes no selection, and after the resume a click queues its net (up before; modes paused; while paused: held, paused, the press on record; the selection after the release; modes resumed; the queue)" \
  [list $up $sus $paused $paused_sel $res [q]] \
  [list [list 1 1 [lindex $gsel 1]] 1 [list [list 0 0 [lindex $gsel 1]] 1 0] {as before} 1 [list $EA]]

# another click mode seized over this one in the middle of a drag: the release
# goes to that mode. It is stood in for by a mode of this file's own, which
# holds the press and the release and tells src/cmdmode.tcl so.
arm
ev_press 150 95
ev_move 100 40
set up [held]
namespace eval tfake {}
set ::tfake_prev [list [bind .drw <ButtonPress-1>] [bind .drw <ButtonRelease-1>]]
proc tfake::held {} {
  return [list .drw <ButtonPress-1> {tfake::click; break} [lindex $::tfake_prev 0] \
               .drw <ButtonRelease-1> {break} [lindex $::tfake_prev 1]]
}
cmdmode::register tfake {expr 0} {expr 0} tfake::held
bind .drw <ButtonPress-1> {tfake::click; break}
bind .drw <ButtonRelease-1> {break}
ev_release 100 40
set left_up [list [held] [info exists ::ase::ui::sod(K,band)]]
set deadline [expr {[clock milliseconds] + 3000}]
while {[info exists ::ase::ui::sod(K,band)] && [clock milliseconds] < $deadline} { after 40 ; update }
set swept [list [held] [info exists ::ase::ui::sod(K,band)] [info exists ::ase::ui::sod(K,press)] [q]]
bind .drw <ButtonPress-1> [lindex $::tfake_prev 0]
bind .drw <ButtonRelease-1> [lindex $::tfake_prev 1]
cmdmode::unregister tfake
ev_press 100 0
ev_release 100 0
check "G11 ANOTHER CLICK MODE SEIZED OVER THIS ONE IN THE MIDDLE OF A DRAG: the release is that mode's and the rectangle is left up; within a tick of the prompt's timer this mode takes it away with the press it started with, and picks nothing; with the other mode gone a click queues its net (up before; straight after the release: held, the band on record; after the timer: held, the band, the press, the queue; then the queue)" \
  [list $up $left_up $swept [q]] \
  [list [list 1 1 [lindex $gsel 1]] [list [list 1 1 [lindex $gsel 1]] 1] [list [list 0 0 [lindex $gsel 1]] 0 0 {}] [list $EA]]

# another window or tab made the current one under the drag
arm
ev_press 150 95
ev_move 100 40
set up [held]
lset ::ase::ui::sod(K,press) 6 .another.drw
set ::notices {}
ev_move 50 -10
set moved [list [held] $::ase::ui::sod(K,band)]
ev_release 50 -10
set after_rel [list [held] [q] $::notices]
ev_press 150 95
ev_move 100 40
ev_move 50 -10
set again [held]
ev_release 50 -10
check "G12 THE WINDOW CHANGED UNDER THE DRAG: with the press on record as another window's, the next motion does not move the band and the drag is dead, the release picks nothing and ends nothing -- the band of this window is not that drag's to end; the next rectangle started here takes the band that was left away first and picks as usual (up before; after the motion: held, the drag; after the release: held, the queue, said; the next drag: held; its queue)" \
  [list $up $moved $after_rel $again [q]] \
  [list [list 1 1 [lindex $gsel 1]] [list [list 1 1 [lindex $gsel 1]] dead] [list [list 1 1 [lindex $gsel 1]] {} {}] \
        [list 1 1 [lindex $gsel 1]] [list $EA $EB $EU]]

# the editor ends the band behind the mode's back
arm
ev_press 150 95
ev_move 100 40
xschem pick_band cancel
set ::notices {}
ev_release 100 40
check "G13 THE BAND ENDED BY ANOTHER COMMAND BEFORE THE RELEASE: the release picks nothing and says so, instead of picking nothing without a word" \
  [list [q] $::notices [held]] \
  [list {} [list "ase: Direct Plot — the rectangle was ended by another command before the button was released; nothing taken"] [list 0 0 [lindex $gsel 1]]]

# scripts of a mode that is gone, in the new spelling, beside a press that is the editor's
catch {ase::ui::sod_end K}
array unset ::ase::ui::sod K,*
unset -nocomplain ::ase::ui::sod(active)
set clean [list [bind .drw <ButtonRelease-1>] [bind .drw <B1-Motion>]]
bind .drw <ButtonRelease-1> [ase::ui::sod_up_script gone]
bind .drw <B1-Motion> [ase::ui::sod_drag_script gone]
ase::ui::select_on_design K {save 0 plot 1} plot 0
catch {ase::ui::sod_end K}
check "G14 DEAD SCRIPTS OF THE MODE ARE NEVER KEPT AS WHAT THE CANVAS HAD, also beside a press that is not the mode's: a canvas left carrying the release and the held-motion script of a mode that is gone, its press the editor's -- the mode entered and ended leaves neither on the canvas (the two slots against a canvas with no mode)" \
  [expr {[list [bind .drw <ButtonRelease-1>] [bind .drw <B1-Motion>]] eq $clean ? {as with no mode} : [list [bind .drw <ButtonRelease-1>] [bind .drw <B1-Motion>]]}] \
  {as with no mode}
bind .drw <ButtonRelease-1> [lindex $clean 0]
bind .drw <B1-Motion> [lindex $clean 1]

# a release that is not the mode's
arm
set ::notices {}
event generate .drw <ButtonRelease-1> -x [sx 100] -y [sy 0] -state 256 -time [incr ::clk 3000] ; update
event generate .drw <Motion> -x [sx 120] -y [sy 20] -state 256 -time [incr ::clk 20] ; update
check "G9 A RELEASE AND A HELD MOTION WHOSE PRESS THE MODE DID NOT SEE do nothing: nothing queued, nothing said, no rectangle" \
  [list [q] $::notices [held]] [list {} {} [list 0 0 [lindex $gsel 1]]]

# the entry sentence
arm
catch {ase::ui::sod_end K}
set ::notices {}
ase::ui::select_on_design K {save 0 plot 1} plot 0
set n_on [lindex $::notices 0]
catch {ase::ui::sod_end K}
set ::select_touch 0
set ::notices {}
ase::ui::select_on_design K {save 1 plot 0} outputs 0
set n_off [lindex $::notices 0]
set ::select_touch 1
catch {ase::ui::sod_end K}
check "G10 THE MODE SAYS SO WHEN IT IS ENTERED: Direct Plot's sentence names the rectangle and what a leftward drag takes; with select_touch off Select On Design's names the rectangle and promises no crossing" \
  [list $n_on $n_off] \
  [list "ase: Direct Plot — click wires/net labels for voltage traces, pins for terminal currents, sources for current traces; drag a rectangle for the nets inside it (dragged leftward: every net it crosses); click a picked one again, or drag a rectangle over it, to take it back; ESC plots" \
        "ase: Select On Design — click wires/net labels for voltages, pins for terminal currents, sources for currents; drag a rectangle for the nets inside it; click a picked one again, or drag a rectangle over it, to take it back; ESC ends"]

# whatever a failing build left behind
catch {ase::ui::sod_end K}
catch {xschem pick_band cancel}
xschem unselect_all
xschem unhilight_all

} err]} { puts "FATAL: $err\n$::errorInfo" ; incr fail }

if {[info commands real_ciw_echo] ne {}} {
  catch {rename ciw_echo {}}
  catch {rename real_ciw_echo ciw_echo}
}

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
