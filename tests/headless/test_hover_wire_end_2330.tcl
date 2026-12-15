# Issue 2330: WHERE A PRESS WOULD BEGIN A WIRE FROM A WIRE'S END, THE DASHED OUTLINE IS ON THAT END.
#
# On the point where two, three or four wires end with no pin on it, a plain press begins a
# wire (the stock gesture: a click leaves the wire in hand, a drag draws it) before anything is
# selected. The dashed hover outline was on one of the wires there, which that press does not
# take. draw_hover() (src/callback.c) now asks the press's own question, press_wire_end(), the
# function handle_button_press() calls for its two wire arms, and where a wire would be begun
# the outline is a dashed box about the END's point, the box a pin's outline is
# (draw_hover_shape(), src/draw.c). The press, the click and the drag are what they were.
#
#   P    both arms   the fixture is what the rows assume (P1), and stands as built at the end (P9)
#   N    both arms   CONTROLS, green before the change too: what a click and a press-and-drag do
#                    at every kind of end, with fluid editing off, pin selection off, the wire
#                    selected, another thing selected, a read-only window
#   T    both arms   the source: the outline's test and the press's test are one function
#   K    display     the outline at every kind of end: on the END where the press begins a wire
#                    (a corner of two, a T of three, a cross of four, a bus corner), on the wire
#                    or the pin where the press takes those (a free end, an end on a pin, on a
#                    net label's pin, under a device's body, one step from a pin, a wire's
#                    middle, a crossing); `xschem hover` names the end
#   V    display     the settings and states: fluid editing off (a free end begins a wire), pin
#                    selection off (an end on a pin begins a wire), no crosshair (the arrow on
#                    and beside a free end), the wire selected, another thing selected, a
#                    read-only window, the stock interface, the net highlight mode, the
#                    persistent wire tool at rest, a pick written in Tcl, a coarser snap
#   W    display     outline and click agree at every place of a walk: over the fixture with
#                    fluid editing and pin selection on and off, and over a sheet of the tree
#   X    display     the pixels: a dashed box in the hover colour about the end's point, nothing
#                    left when the pointer leaves, after a press, a zoom, a pan, a redraw, a tab
#                    change; in the classic and in a styled selection look; the outline after a
#                    focus change, which carries no pointer place
#
# CONTROLS, green on the code before the change too (each holds something that must not change):
# P1, P9, N1 to N6, K2, V5, L1. T1 reads the source.
#   L    --logdir    CONTROL: the lines a click and a drag on a corner write in the session log
#
# ONLY THE ARMS WITH A WINDOW TELL A BINARY BUILT BEFORE THE CHANGE FROM THIS ONE. With no
# display nothing is outlined, so on --nogui the rows P, N and T alone run: P and N are controls
# and T reads the text of src/callback.c, not the binary, so the older binary beside this
# tree's source is green there. The rows that go red on it are among K, V, W and X (every one
# of them but the controls K2 and V5), and they run on the display arm and on --logdir.
#
# Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_hover_wire_end_2330
#
# The suite edits the untitled sheet of its session and reads a sheet of the tree: the autosave
# is off for the run, so no `untitled~.sch` and no autosave file beside the tree's sheet is
# left. Its places are worked out in sheet units from the zoom it sets itself, whatever size
# the window came up in.
set ::autosave_backup 0
set here [file normalize [file dirname [info script]]]
source [file join $here scratch.tcl]
set HAVEX [expr {[info exists ::has_x] && [info commands winfo] ne {}}]
if {$HAVEX} { catch {wm geometry . {}} ; update ; catch {focus -force .drw} ; update idletasks }

set fail 0
set npass 0
# (the launchers print only a red row's line: with C2330_OUT set every row's line goes to that file too)
proc check {name ok {detail {}}} {
  set line "[expr {$ok ? {ok:  } : {FAIL:}}] $name $detail"
  if {$ok} { incr ::npass } else { incr ::fail }
  puts $line ; flush stdout
  if {[info exists ::env(C2330_OUT)]} { catch { set fd [open $::env(C2330_OUT) a] ; puts $fd $line ; close $fd } }
}

# ── hands ────────────────────────────────────────────────────────────────────────────
set MOTION 6 ; set BP 4 ; set BR 5 ; set B1MASK 256
proc px_of {x y} {
  set xo [xschem get xorigin] ; set yo [xschem get yorigin] ; set z [xschem get zoom]
  return [list [expr {int(round(($x + $xo) / $z))}] [expr {int(round(($y + $yo) / $z))}]]
}
proc motion {x y {state 0}} {
  lassign [px_of $x $y] px py
  xschem callback .drw $::MOTION $px $py 0 0 0 $state
  if {$::HAVEX} { update idletasks }
}
proc press {x y {state 0}} { lassign [px_of $x $y] px py ; xschem callback .drw $::BP $px $py 0 1 0 $state }
proc release {x y {state 0}} {
  lassign [px_of $x $y] px py
  xschem callback .drw $::BR $px $py 0 1 0 [expr {$state | $::B1MASK}]
  if {$::HAVEX} { update idletasks }
}
# everything in hand is given up and nothing is selected (a wire tool left armed goes off too)
proc quiet {} {
  for {set k 0} {$k < 4} {incr k} {
    if {([xschem get ui_state] & ~8) == 0 && [xschem get last_command] == 0} break
    catch {xschem abort_operation}
  }
  xschem unselect_all
  if {$::HAVEX} { update idletasks }
}
# one spelling for `xschem hover` (a dict), `xschem object_at` and a row of `xschem selection`
proc okey {d} {
  if {$d eq {}} { return {} }
  if {[llength $d] == 4} { lassign $d t i c } else { set t [dict get $d type] ; set i [dict get $d index] ; set c [dict get $d layer] }
  if {$t in {wire instance text}} { return "$t#$i" }
  return "$t#$i/$c"
}
proc at {x y} { return [okey [xschem object_at $x $y]] }
proc selkeys {} { set o {} ; foreach d [xschem selection] { lappend o [okey $d] } ; return [lsort $o] }
proc pinkey {x y} { set p [xschem pin_at $x $y] ; return [expr {$p eq {} ? {} : "pin#[lindex $p 0]/[lindex $p 1]"}] }
# the outline with the pointer brought to (x,y) from a place beside it
proc hov {x y} { motion [expr {$x + 3}] [expr {$y + 3}] ; motion $x $y ; return [okey [xschem hover]] }
# the point of the end an outline `wire_end#<wire>/<end>` is on
proc end_point {h} {
  if {![regexp {^wire_end#(\d+)/([12])$} $h -> w e]} { return {} }
  lassign [xschem wire_coord $w] a b c d
  return [expr {$e == 1 ? [list [expr {double($a)}] [expr {double($b)}]] : [list [expr {double($c)}] [expr {double($d)}]]}]
}
proc on_end {h x y} { set p [end_point $h] ; return [expr {$p ne {} && [lindex $p 0] == $x && [lindex $p 1] == $y}] }
# a click: what is selected after the release, and whether a wire is in hand; then all is given up
proc clickres {x y} {
  motion $x $y ; press $x $y ; release $x $y
  set r "[join [selkeys] ,]|[expr {([xschem get ui_state] & 1) ? {WIRE-IN-HAND} : {-}}]"
  quiet
  return $r
}
# a press at (x,y) and a drag by 30 units to the right in six steps: what is in hand in mid drag.
# The gesture is GIVEN UP before the button comes up, so no wire is left and nothing has moved.
proc dragres {x y} {
  motion $x $y
  press $x $y
  for {set i 1} {$i <= 6} {incr i} { motion [expr {$x + 30.0 * $i / 6.0}] $y $::B1MASK }
  set u [xschem get ui_state]
  catch {xschem abort_operation}
  release [expr {$x + 30.0}] $y
  quiet
  return [expr {($u & 32) ? {MOVE} : (($u & 16) ? {RECT} : (($u & 1) ? {WIRE} : "OTHER$u"))}]
}
# the user's rule: the outline shows what the click takes. An outline on an END is true when the
# click leaves a wire in hand and selects nothing; any other outline when the click selects
# exactly that and leaves no wire in hand.
proc agrees {h c} {
  lassign [split $c |] s w
  if {[string match wire_end#* $h]} { return [expr {$s eq {} && $w eq {WIRE-IN-HAND}}] }
  return [expr {$w eq {-} && $s eq $h}]
}
proc xhair {on {ucs 0} {size 2}} { set ::draw_crosshair $on ; set ::use_cursor_for_selection $ucs ; set ::crosshair_size $size }
proc wires_now {} { set o {} ; for {set w 0} {$w < [xschem get wires]} {incr w} { lappend o [xschem wire_coord $w] } ; return $o }
proc band {name body} {
  if {[catch {uplevel 1 $body} e]} { check "C2330-$name the rows of this band ran to their end" 0 "(raised: $e)" ; catch {quiet} }
}
proc few {l {n 6}} { return "[lrange $l 0 [expr {$n - 1}]][expr {[llength $l] > $n ? " ... ([llength $l])" : {}}]" }

foreach v {draw_crosshair use_cursor_for_selection crosshair_size cadence_compat en_pin_select flylines hover_highlight
           snap_cursor persistent_command selection_style fluid_editing} {
  set keep($v) [expr {[info exists ::$v] ? [set ::$v] : {}}]
}
set keep(cadsnap) [expr {[info exists ::cadsnap] ? $::cadsnap : 10}]
set keep(intuitive) [xschem get intuitive_interface]
set tks [expr {$HAVEX ? [tk scaling] : 1.0}]

# ── fixture, in memory: nothing is saved ─────────────────────────────────────────────
# Every wire is stored as the editor itself keeps it (no wire runs through another one's end,
# no two wires in one line meet with nothing else there), so no tidying changes the list.
proc fixture {} {
  xschem set_modify 0
  xschem clear force schematic
  xschem set cadsnap 10
  xschem wire 0 0 100 0                                     ;# 0: a free end (0,0); a corner of two at (100,0)
  xschem wire 100 0 100 100                                 ;# 1
  xschem wire 300 0 400 0                                   ;# 2: a T of three at (400,0)
  xschem wire 400 0 500 0                                   ;# 3
  xschem wire 400 0 400 100                                 ;# 4
  xschem wire 600 0 700 0                                   ;# 5: a cross of four at (700,0)
  xschem wire 700 0 800 0                                   ;# 6
  xschem wire 700 -100 700 0                                ;# 7
  xschem wire 700 0 700 100                                 ;# 8
  xschem instance res.sym 0 300 0 0 {name=R1 value=1k}      ;# pins (0,270) and (0,330)
  xschem wire 0 200 0 270                                   ;# 9: an end ON R1's upper pin
  xschem instance lab_pin.sym 300 300 0 0 {name=l1 lab=NA}  ;# a net label, its pin at (300,300)
  xschem wire 300 300 400 300                               ;# 10: an end on the label's pin
  xschem instance res.sym 600 300 0 0 {name=R2 value=1k}    ;# pins (600,270) and (600,330)
  xschem wire 600 300 700 300                               ;# 11: a free end under R2's body
  xschem wire 0 500 100 500 -1 {bus=true}                   ;# 12: a bus corner at (100,500)
  xschem wire 100 500 100 600 -1 {bus=true}                 ;# 13
  xschem wire 300 500 500 500                               ;# 14: a crossing at (400,500): no end there
  xschem wire 400 400 400 600                               ;# 15
  xschem instance res.sym 700 530 0 0 {name=R3 value=1k}    ;# pins (700,500) and (700,560)
  xschem wire 710 500 800 500                               ;# 16: a corner one snap step from R3's upper pin
  xschem wire 710 500 710 600                               ;# 17
  xschem unselect_all
  xschem set_modify 0
}
# the view: the screen's pick distance in sheet units is SET (the zoom is not taken from the
# window), so both arms and every window size run the same rows
proc view {t} {
  xschem origin 150 150 [expr {$t / (12.0 * $::tks)}]
  if {$::HAVEX} { update idletasks ; xschem callback .drw 7 100 100 0 0 0 0 }   ;# EnterNotify: the pointer is in the canvas
  return [expr {12.0 * [xschem get zoom] * $::tks}]
}
proc settings {} {
  set ::hover_highlight 1 ; set ::flylines 0 ; set ::snap_cursor 0 ; set ::persistent_command 0
  set ::cadence_compat 1 ; set ::en_pin_select 1 ; set ::fluid_editing 1
  xschem set readonly 0
  xhair 1 1 2          ;# the crosshair stands for the pointer: every action is at a snap point
}

# the places of the fixture, by kind: name x y
set PLACES {
  corner 100 0   tee 400 0   cross 700 0   buscorner 100 500
  free 0 0   onpin 0 270   onlabel 300 300   underbody 600 300   nearpin 710 500
  middle 50 0   crossing 400 500
}
set ENDS {corner tee cross buscorner}

if {[catch {

fixture
set MID [view 18.0]
settings
set WIRES0 [wires_now]
set R1 [at 0 300] ; set R3 [at 700 530]

# ── P: the fixture is what the rows assume ───────────────────────────────────────────
set kinds {}
foreach {nm x y} $PLACES {
  set e 0
  foreach w $WIRES0 { lassign $w a b c d ; if {($a == $x && $b == $y) || ($c == $x && $d == $y)} { incr e } }
  lappend kinds "$nm:$e:[expr {[pinkey $x $y] ne {} ? {pin} : {-}}]"
}
check "C2330-P1 the fixture: eighteen wires as stored; two, three and four wires end at the corner, the T and the cross,\
 two at the bus corner; one wire ends at the free end, on R1's pin, on the label's pin and under R2's body; none at the\
 middle and at the crossing; a pin answers on R1's pin, on the label's pin and one step from R3's pin, and at no other place" \
  [expr {[llength $WIRES0] == 18 && $kinds eq {corner:2:- tee:3:- cross:4:- buscorner:2:- free:1:- onpin:1:pin\
 onlabel:1:pin underbody:1:- nearpin:2:pin middle:0:- crossing:0:-} && $MID > 17.9 && $MID < 18.1
         && [xschem getprop wire 12 bus] eq {true} && [at 600 300] eq {wire#11}}] \
  "(wires [llength $WIRES0]; kinds {$kinds}; the screen's distance [format %.4g $MID] units; under R2's body [at 600 300])"

# ── N: CONTROLS: the click and the press-and-drag at every kind of end ───────────────
band N {
  proc table {places} { set o {} ; foreach {nm x y} $places { lappend o "$nm=[clickres $x $y]/[dragres $x $y]" } ; return $o }
  quiet
  set got [table $PLACES]
  set want [list "corner=|WIRE-IN-HAND/WIRE" "tee=|WIRE-IN-HAND/WIRE" "cross=|WIRE-IN-HAND/WIRE" "buscorner=|WIRE-IN-HAND/WIRE" \
    "free=wire#0|-/MOVE" "onpin=[pinkey 0 270]|-/WIRE" "onlabel=[pinkey 300 300]|-/WIRE" "underbody=wire#11|-/MOVE" \
    "nearpin=[pinkey 700 500]|-/WIRE" "middle=wire#0|-/MOVE" "crossing=[at 400 500]|-/MOVE"]
  check "C2330-N1 CONTROL (the press is not changed): a plain click on a corner of two wires, a T of three, a cross of four\
 and a bus corner selects nothing and leaves a wire in hand, and a press-and-drag there draws a wire; a free end, a wire's\
 middle and a crossing: the click selects the wire, the drag moves it (the free end: its end); an end on a pin or one step\
 from it: the click selects the pin, the drag draws a wire from it" [expr {$got eq $want}] "(got {$got}; wanted {$want})"
  set ::fluid_editing 0
  set g2 [table {free 0 0 underbody 600 300 corner 100 0 middle 50 0}]
  set ::fluid_editing 1
  check "C2330-N2 CONTROL: with fluid editing off a FREE end begins a wire too (the click leaves it in hand); the corner\
 and the middle are as with it on" \
    [expr {$g2 eq [list "free=|WIRE-IN-HAND/WIRE" "underbody=|WIRE-IN-HAND/WIRE" "corner=|WIRE-IN-HAND/WIRE" "middle=wire#0|-/MOVE"]}] "(got {$g2})"
  set ::en_pin_select 0
  set g3 [table {onpin 0 270 onlabel 300 300 nearpin 710 500 free 0 0}]
  set ::en_pin_select 1
  check "C2330-N3 CONTROL: with pin selection off the wire's end ON a pin, on a label's pin and the corner one step from a\
 pin begin a wire; the free end is grabbed as before" \
    [expr {$g3 eq [list "onpin=|WIRE-IN-HAND/WIRE" "onlabel=|WIRE-IN-HAND/WIRE" "nearpin=|WIRE-IN-HAND/WIRE" "free=wire#0|-/MOVE"]}] "(got {$g3})"
  # the wire under the corner already selected; another thing selected
  set w [at 100 0]
  xschem select wire [string range $w 5 end] ; set c1 [clickres 100 0]
  xschem select wire [string range $w 5 end] ; set d1 [dragres 100 0]
  xschem select instance 0 ; motion 100 0 ; press 100 0 ; set s2 [selkeys] ; set u2 [expr {[xschem get ui_state] & 1}] ; release 100 0 ; quiet
  check "C2330-N4 CONTROL: with the wire at the corner SELECTED a click there keeps it and begins no wire, and a drag moves\
 it; with ANOTHER thing selected the press at the corner lets it go and begins the wire" \
    [expr {$w ne {} && $c1 eq "$w|-" && $d1 eq {MOVE} && $s2 eq {} && $u2 == 1}] \
    "(the wire under the corner '$w'; click '$c1', drag '$d1'; with R1 selected: after the press selected {$s2}, a wire begun $u2)"
  xschem set readonly 1
  set c3 [clickres 100 0] ; set d3 [dragres 100 0] ; set c4 [clickres 0 0]
  xschem set readonly 0
  check "C2330-N5 CONTROL: in a READ-ONLY window a click on the corner and on a free end selects the wire, no wire is begun,\
 and a drag from the corner is a selection rectangle" [expr {$c3 eq "$w|-" && $d3 eq {RECT} && $c4 eq "wire#0|-"}] \
    "(corner: click '$c3', drag '$d3'; free end: click '$c4')"
  # the Cadence-style settings off, the intuitive interface on: the release at the press's place
  # gives the wire up again (there the box says what a press and a drag does)
  set ::cadence_compat 0 ; xschem set intuitive_interface 1
  motion 100 0 ; press 100 0 ; set s6 [selkeys] ; set u6 [expr {[xschem get ui_state] & 1}] ; release 100 0
  set a6 "[join [selkeys] ,]|[expr {([xschem get ui_state] & 1) ? {WIRE-IN-HAND} : {-}}]" ; quiet
  set d6 [dragres 100 0] ; set f6 [clickres 0 0]
  xschem set intuitive_interface $keep(intuitive) ; set ::cadence_compat 1 ; quiet
  check "C2330-N6 CONTROL: the Cadence-style settings off and the intuitive interface on (`persistent_command` off): the press\
 at the corner begins a wire and selects nothing, the release at the same place gives that wire up (nothing selected, nothing\
 in hand), a press-and-drag draws a wire; a click on a free end selects the wire" \
    [expr {$s6 eq {} && $u6 == 1 && $a6 eq {|-} && $d6 eq {WIRE} && $f6 eq {wire#0|-}}] \
    "(corner: after the press selected {$s6}, a wire begun $u6; after the release '$a6'; drag '$d6'; free end: click '$f6')"
}

# ── T: one test for the outline and the press ────────────────────────────────────────
band T {
  set fd [open [file join [file dirname [file dirname $here]] src callback.c] r] ; set SRC [read $fd] ; close $fd
  # the text of one C function, from its definition line to its closing brace, comments taken out
  proc cbody {head} {
    set i [string first "\n$head" $::SRC] ; if {$i < 0} { return {} }
    set j [string first "\n\}\n" $::SRC $i] ; if {$j < 0} { return {} }
    regsub -all {/\*.*?\*/} [string range $::SRC $i $j] {} b
    return $b
  }
  set hb [cbody "static int hover_press_wire_end(const Selected *obj, Selected *esel)\n\{"]
  set pb [cbody "static void handle_button_press("]
  set db [cbody "void draw_hover(int force)\n\{"]
  set own {}
  foreach t {wire_end_on( wire_endpoint_is_free( wire_handle_at( fluid_editing add_wire_from_wire( grab_free_wire_vertex( mousex_snap} {
    if {[string first $t $hb] >= 0} { lappend own $t }
  }
  set calls [regexp -all {press_wire_end\(} $pb]
  set i1 [string first "press_wire_end(&sel, state, intuitive" $pb]
  set i2 [string first "grab_free_wire_vertex(&sel" $pb] ; set i3 [string first "add_wire_from_wire(&sel" $pb]
  check "C2330-T1 the outline's test and the press's test are ONE function: hover_press_wire_end() asks press_wire_end() and\
 holds no test of a wire's end of its own; handle_button_press() asks press_wire_end() once, before its two wire arms, and\
 calls each arm once; draw_hover() asks hover_press_wire_end()" \
    [expr {$hb ne {} && $pb ne {} && $db ne {} && [regexp -all {[^_]press_wire_end\(} $hb] == 1 && ![llength $own] && $calls == 1
           && $i1 >= 0 && $i2 > $i1 && $i3 > $i2
           && [regexp -all {grab_free_wire_vertex\(&sel} $pb] == 1 && [regexp -all {add_wire_from_wire\(&sel} $pb] == 1
           && [regexp -all {hover_press_wire_end\(} $db] == 1}] \
    "(found: the outline's function [expr {$hb ne {}}], the press [expr {$pb ne {}}], draw_hover [expr {$db ne {}}]; the outline's own tests {$own};\
 calls of the one test in the press $calls; order of the call and the two arms $i1 $i2 $i3)"
}

if {!$HAVEX} {
  puts "skip: C2330-K1 K2 K3 V1 V2 V3 V4 V5 V6 V7 V8 W1 W2 X1 X2 X3 X4 X5 X6 the dashed outline (needs a window: run without --nogui)"
} else {

# ── K: the outline at every kind of end ──────────────────────────────────────────────
band K {
  quiet
  set bad {} ; set seen {}
  foreach nm $ENDS {
    set i [lsearch -exact $PLACES $nm] ; set x [lindex $PLACES [expr {$i + 1}]] ; set y [lindex $PLACES [expr {$i + 2}]]
    set h [hov $x $y] ; set c [clickres $x $y] ; set d [dragres $x $y]
    lappend seen "$nm: '$h' click '$c' drag $d"
    if {![on_end $h $x $y] || $c ne {|WIRE-IN-HAND} || $d ne {WIRE}} { lappend bad $nm }
  }
  check "C2330-K1 the crosshair on a corner of two wires, on a T of three, on a cross of four and on a bus corner: the outline\
 is on the END there (`wire_end`, a wire that ends at that point and which of its ends), not on a wire; the click selects\
 nothing and leaves a wire in hand, the drag draws a wire: the outline says what the press does" \
    [expr {![llength $bad] && [llength $seen] == 4}] "($seen; wrong: {$bad})"
  set bad {} ; set seen {}
  foreach {nm x y want} [list free 0 0 wire#0 onpin 0 270 [pinkey 0 270] onlabel 300 300 [pinkey 300 300] underbody 600 300 wire#11 \
                              nearpin 710 500 [pinkey 700 500] middle 50 0 wire#0 crossing 400 500 [at 400 500]] {
    set h [hov $x $y] ; set c [clickres $x $y]
    lappend seen "$nm: '$h' click '$c'"
    if {$h ne $want || $want eq {} || ![agrees $h $c]} { lappend bad $nm }
  }
  check "C2330-K2 where the press does NOT begin a wire from a wire's end the outline is what it was: on the wire at a free end\
 (the press grabs the end), under a device's body, on a wire's middle and at a crossing; on the PIN where a wire ends on a\
 device's pin, on a net label's pin, and at the corner one snap step from a pin (the pin goes first); the click takes it" \
    [expr {![llength $bad] && [llength $seen] == 7}] "($seen; wrong: {$bad})"
  motion 103 3 ; motion 100 0 ; set d [xschem hover]
  set w -1 ; catch {set w [dict get $d index]}
  check "C2330-K3 `xschem hover` names the end: type wire_end, index a wire that ends at the point, layer which of its two\
 ends (1 or 2), id that wire's id, no name" \
    [expr {[dict exists $d type] && [dict get $d type] eq {wire_end} && $w >= 0 && [dict get $d layer] in {1 2}
           && [on_end [okey $d] 100.0 0.0] && [dict get $d id] == [dict get [xschem object wire #$w] id] && [dict get $d name] eq {}}] "({$d})"
  quiet
}

# ── V: the settings and the states ───────────────────────────────────────────────────
band V {
  quiet
  set ::fluid_editing 0
  set h1 [hov 0 0] ; set c1 [clickres 0 0] ; set h1b [hov 600 300] ; set c1b [clickres 600 300] ; set h1c [hov 50 0]
  set ::fluid_editing 1
  set h1d [hov 0 0]
  check "C2330-V1 fluid editing OFF: a FREE end is not grabbed, the press begins a wire there, and the outline is on that end\
 (also under a device's body); a wire's middle keeps the wire's outline; with fluid editing on again the free end's outline\
 is on the wire" [expr {[on_end $h1 0.0 0.0] && $c1 eq {|WIRE-IN-HAND} && [on_end $h1b 600.0 300.0] && $c1b eq {|WIRE-IN-HAND}
                        && $h1c eq {wire#0} && $h1d eq {wire#0}}] \
    "(free end '$h1' click '$c1'; under the body '$h1b' click '$c1b'; middle '$h1c'; fluid on again '$h1d')"
  set ::en_pin_select 0
  set h2 [hov 0 270] ; set c2 [clickres 0 270] ; set h2b [hov 710 500] ; set c2b [clickres 710 500] ; set h2c [hov 300 300]
  set ::en_pin_select 1
  check "C2330-V2 pin selection OFF: the wire's end ON a device's pin, on a net label's pin and the corner one step from a pin\
 begin a wire, and the outline is on the end" \
    [expr {[on_end $h2 0.0 270.0] && $c2 eq {|WIRE-IN-HAND} && [on_end $h2b 710.0 500.0] && $c2b eq {|WIRE-IN-HAND} && [on_end $h2c 300.0 300.0]}] \
    "(on R1's pin '$h2' click '$c2'; one step from R3's pin '$h2b' click '$c2b'; on the label's pin '$h2c')"
  # no crosshair: the arrow decides the object, the snap point the end. Zoomed in, the grab's
  # handle about a free end is narrower than half a snap step: beside it the press begins a wire.
  xhair 0
  set h3 [hov 100 0] ; set c3 [clickres 100 0]
  set NEAR [view 6.0]
  set in {} ; set out {} ; set bad {}
  foreach off {0.6 1.2 1.8 2.4 3.0 3.6 4.2 4.8} {
    motion 3 3 ; motion $off 0 ; set h [okey [xschem hover]]
    press $off 0 ; set u [xschem get ui_state] ; catch {xschem abort_operation} ; release $off 0 ; quiet
    if {$h eq {wire#0} && ($u & 32)} { lappend in $off } elseif {[on_end $h 0.0 0.0] && ($u & 1)} { lappend out $off } else { lappend bad "$off:'$h':$u" }
  }
  view 18.0 ; xhair 1 1 2
  check "C2330-V3 NO crosshair: with the arrow on the corner the outline is on the end and the click leaves a wire in hand.\
 Zoomed in, the arrow on a wire beside its FREE end: inside the grab's handle the outline is on the wire and the press grabs\
 the end; outside it (the snap point still on the end) the press begins a wire and the outline is on the end; both are met" \
    [expr {[on_end $h3 100.0 0.0] && $c3 eq {|WIRE-IN-HAND} && [llength $in] >= 1 && [llength $out] >= 1 && ![llength $bad]}] \
    "(corner '$h3' click '$c3'; a view of [format %.3g $NEAR] units: units from the free end where the end is grabbed {$in}, where a wire is begun {$out}; neither: {$bad})"
  set w [at 100 0] ; set wn [string range $w 5 end]
  xschem select wire $wn ; set h4 [hov 100 0] ; set c4 [clickres 100 0]
  xschem select instance 0 ; set h5 [hov 100 0] ; quiet
  check "C2330-V4 the wire under the corner SELECTED: the press picks it up, the outline is on that wire and the click keeps\
 it; ANOTHER thing selected: the press begins the wire, the outline is on the end" \
    [expr {$h4 eq $w && $c4 eq "$w|-" && [on_end $h5 100.0 0.0]}] "(selected wire: '$h4' click '$c4'; R1 selected: '$h5')"
  xschem set readonly 1 ; set h6 [hov 100 0] ; set c6 [clickres 100 0] ; xschem set readonly 0
  set ::cadence_compat 0 ; xschem set intuitive_interface 0
  set h7 [hov 100 0] ; set c7 [clickres 100 0]
  xschem set intuitive_interface $keep(intuitive) ; set ::cadence_compat 1 ; quiet
  check "C2330-V5 a READ-ONLY window and the stock interface (not the intuitive one): the press begins no wire, the outline is\
 on the wire and the click selects it" [expr {$h6 eq $w && $c6 eq "$w|-" && $h7 eq $w && [lindex [split $c7 |] 1] eq {-}}] \
    "(read-only '$h6' click '$c6'; stock interface '$h7' click '$c7')"
  set ::cadence_compat 0 ; xschem set intuitive_interface 1
  set h7b [hov 100 0] ; set h7c [hov 0 0] ; set h7d [hov 50 0]
  motion 100 0 ; press 100 0 ; set u7b [expr {[xschem get ui_state] & 1}] ; set s7b [selkeys] ; release 100 0 ; quiet
  xschem set intuitive_interface $keep(intuitive) ; set ::cadence_compat 1 ; quiet
  check "C2330-V8 the Cadence-style settings off and the intuitive interface on: the outline at the corner is on the END (the\
 press there begins a wire and selects nothing), at a free end and at a wire's middle on the wire" \
    [expr {[on_end $h7b 100.0 0.0] && $u7b == 1 && $s7b eq {} && $h7c eq {wire#0} && $h7d eq {wire#0}}] \
    "(corner '$h7b', the press began a wire $u7b and selected {$s7b}; free end '$h7c'; middle '$h7d')"
  # the net highlight mode waits for its click; the persistent wire tool rests; a pick written in Tcl holds the press
  xschem hilight_net_interactive ; set nh [xschem get ui_state]
  set h8 [hov 100 0] ; catch {xschem abort_operation} ; catch {xschem unhilight_all} ; quiet
  # the tool at rest, reached without drawing a wire: a wire begun from the corner is given up by
  # `xschem abort_operation`, which keeps the last command the first time and drops it the second
  set ::persistent_command 1
  motion 100 0 ; press 100 0
  for {set i 1} {$i <= 6} {incr i} { motion [expr {100 + 5 * $i}] [expr {0 + 2 * $i}] $::B1MASK }
  catch {xschem abort_operation}
  release 130 12
  set lc [xschem get last_command] ; set u9 [expr {[xschem get ui_state] & ~8}]
  set h9 [hov 100 0]
  set ::persistent_command 0 ; quiet
  proc c2330_held {} { return [list .drw <ButtonPress-1> c2330 {}] }
  cmdmode::register c2330_row list list c2330_held
  set h10 [hov 100 0]
  cmdmode::unregister c2330_row
  set h11 [hov 100 0]
  check "C2330-V6 no end's box where the press is not the editor's plain press: while the net highlight mode waits for its\
 click, while the persistent wire tool rests armed (it begins a wire at ANY place: a stated limit) and while a pick written in\
 Tcl holds the canvas's press, the outline is on the wire; with the pick gone it is on the end again" \
    [expr {$nh != 0 && $h8 eq $w && $lc != 0 && $u9 == 0 && $h9 eq $w && $h10 eq $w && [on_end $h11 100.0 0.0]}] \
    "(net highlight mode (state $nh) '$h8'; the tool at rest (last command $lc, state $u9) '$h9'; a pick holds '$h10'; after it '$h11')"
  xschem set cadsnap 20
  set h12 [hov 400 0] ; set c12 [clickres 400 0] ; set h13 [hov 710 500] ; set c13 [clickres 710 500]
  xschem set cadsnap 10
  check "C2330-V7 a snap of 20 units: on the T, which lies on that grid, the outline is on the end and the click leaves a wire\
 in hand; at the corner that lies between two snap points of that grid the outline and the click agree on what the snap\
 point takes" [expr {[on_end $h12 400.0 0.0] && $c12 eq {|WIRE-IN-HAND} && ![string match wire_end#* $h13] && [agrees $h13 $c13]}] \
    "(the T '$h12' click '$c12'; the corner off the grid '$h13' click '$c13')"
}

# ── W: outline and click agree at every place of a walk ──────────────────────────────
band W {
  # every end of every wire and every wire's middle snap point, each once
  proc walk_places {} {
    set o {} ; array set seen {}
    foreach w [wires_now] {
      lassign $w a b c d
      foreach {x y} [list $a $b $c $d [expr {round(($a + $c) / 20.0) * 10.0}] [expr {round(($b + $d) / 20.0) * 10.0}]] {
        set k "[expr {double($x)}],[expr {double($y)}]"
        if {fmod($x, 10) != 0 || fmod($y, 10) != 0 || [info exists seen($k)]} continue
        set seen($k) 1 ; lappend o $x $y
      }
    }
    return $o
  }
  proc walk {} {
    set n 0 ; set ends 0 ; set pins 0 ; set wires 0 ; set bad {}
    foreach {x y} [walk_places] {
      set h [hov $x $y] ; set c [clickres $x $y] ; incr n
      if {[string match wire_end#* $h]} { incr ends ; if {![on_end $h [expr {double($x)}] [expr {double($y)}]]} { lappend bad "($x,$y) the end is elsewhere: '$h'" } }
      if {[string match pin#* $h]} { incr pins }
      if {[string match wire#* $h]} { incr wires }
      if {![agrees $h $c]} { lappend bad "($x,$y) outline '$h' click '$c'" }
    }
    return [dict create n $n ends $ends pins $pins wires $wires bad $bad]
  }
  quiet
  set rep {} ; set ok 1
  foreach {fl ps} {1 1 0 1 1 0 0 0} {
    set ::fluid_editing $fl ; set ::en_pin_select $ps
    set r [walk]
    lappend rep "fluid $fl pins $ps: [dict get $r n] places, an end at [dict get $r ends], a pin at [dict get $r pins], a wire at [dict get $r wires], differ [few [dict get $r bad] 3]"
    if {[llength [dict get $r bad]] || ![dict get $r ends] || ![dict get $r wires] || ($ps && ![dict get $r pins]) || (!$ps && [dict get $r pins])} { set ok 0 }
  }
  set ::fluid_editing 1 ; set ::en_pin_select 1
  check "C2330-W1 over every wire end and every wire's middle of the fixture, with fluid editing and pin selection each on and\
 off: the outline shows what the click does at EVERY place (an end where the click leaves a wire in hand, else the thing the\
 click selects), and each of the kinds is met" $ok "([join $rep {; }])"
  xschem set_modify 0
  xschem load [file join [file dirname [file dirname $here]] xschem_library examples cmos_example.sch]
  xschem unselect_all
  view 18.0 ; settings
  set r [walk]
  set mod [xschem get modified]
  check "C2330-W2 a sheet of the tree (examples/cmos_example.sch), the user's kind of settings (the crosshair stands for the\
 pointer, pin selection and fluid editing on): at every wire end and every wire's middle the outline shows what the click\
 does; ends where a wire is begun, pins and wires are all met; the sheet is not edited" \
    [expr {![llength [dict get $r bad]] && [dict get $r ends] > 0 && [dict get $r pins] > 0 && [dict get $r wires] > 0 && $mod == 0}] \
    "([dict get $r n] places: an end at [dict get $r ends], a pin at [dict get $r pins], a wire at [dict get $r wires]; differ: [few [dict get $r bad]]; modified $mod)"
  xschem set_modify 0
  fixture ; view 18.0 ; settings
}

# ── X: the pixels ────────────────────────────────────────────────────────────────────
band X {
  proc snapw {s} { update ; after 40 ; update ; xschem window_snapshot take $s }
  proc hexof {c} { lassign [winfo rgb . $c] r g b ; return [format "#%02x%02x%02x" [expr {$r >> 8}] [expr {$g >> 8}] [expr {$b >> 8}]] }
  xhair 0                                       ;# no crosshair: nothing but the outline moves with the pointer
  set HC [hexof $::hover_highlight_color]
  set CW [winfo width .drw] ; set CH [winfo height .drw]
  set EMPTY {200 200}                           ;# a place on nothing
  set id 0
  foreach look {classic brightbox} {
    incr id
    set ::selection_style $look ; xschem build_colors ; xschem redraw
    quiet
    motion {*}$EMPTY ; snapw 0
    set h [hov 100 0] ; snapw 1
    motion {*}$EMPTY ; snapw 2
    set d01 [xschem window_snapshot diff 0 1] ; set d02 [xschem window_snapshot diff 0 2]
    set top [lindex [xschem window_snapshot colors 0 1] 0]
    xschem redraw ; snapw 3 ; set dr [xschem window_snapshot diff 2 3]
    # the box in pixels: 0.6 of the pick distance about the end's point, as a pin's; two pixels of slack
    lassign [px_of 100 0] cx cy ; set hp [expr {int(ceil(0.6 * 12.0 * $tks)) + 2}]
    set box [list [expr {$cx - $hp}] [expr {$cy - $hp}] [expr {$cx + $hp}] [expr {$cy + $hp}]]
    lassign $d01 n x1 y1 x2 y2
    check "C2330-X$id look $look, the arrow on the corner: the window gains a dashed box in the hover colour that lies about\
 the END's point and is as wide as a pin's outline; with the arrow gone the window is what it was, and what a fresh\
 redraw shows" \
      [expr {[on_end $h 100.0 0.0] && [lindex $box 0] > 0 && [lindex $box 1] > 0 && [lindex $box 2] < $CW && [lindex $box 3] < $CH
             && $n >= 12 && $x1 >= [lindex $box 0] && $y1 >= [lindex $box 1] && $x2 <= [lindex $box 2]
             && $y2 <= [lindex $box 3] && ($x2 - $x1) >= [lindex $box 2] - [lindex $box 0] - 8 && $top eq $HC
             && [lindex $d02 0] == 0 && [lindex $dr 0] == 0}] \
      "(outline '$h'; changed px and their box: {$d01}, the end's box {$box} in a canvas of ${CW}x$CH; their colour '$top', the hover colour $HC;\
 after the arrow left: {$d02}; against a fresh redraw: {$dr})"
  }
  if {$keep(selection_style) ne {}} { set ::selection_style $keep(selection_style) } else { set ::selection_style classic }
  xschem build_colors ; xschem redraw
  # after a press: the wire is in hand, no outline; given up, the outline is back with no motion needed but the one back
  quiet
  set h0 [hov 100 0]
  press 100 0 ; motion 101 0 $::B1MASK ; set hp1 [okey [xschem hover]]
  motion 100 0 $::B1MASK ; release 100 0 ; motion 101 0 ; set hp2 [okey [xschem hover]] ; set inhand [expr {[xschem get ui_state] & 1}]
  quiet
  motion {*}$EMPTY ; snapw 0 ; xschem redraw ; snapw 1 ; set dq [xschem window_snapshot diff 0 1]
  set h1 [hov 100 0]
  check "C2330-X3 a press on the corner: with the wire in hand the first motion takes the outline away; the wire given up and the arrow gone, the\
 window is what a fresh redraw shows; back on the corner the outline is on the end again" \
    [expr {[on_end $h0 100.0 0.0] && $hp1 eq {} && $hp2 eq {} && $inhand == 1 && [lindex $dq 0] == 0 && [on_end $h1 100.0 0.0]}] \
    "(before '$h0'; after the press '$hp1', after the release '$hp2', a wire in hand $inhand; against a fresh redraw {$dq}; back '$h1')"
  # a zoom, a pan and a redraw with the box on: nothing of the old box stays
  set rep {} ; set ok 1
  foreach {what cmd undo} [list zoom {xschem zoom_in} {xschem zoom_out} pan {xschem origin 250 190} {view 18.0} redraw {xschem redraw} {}] {
    quiet
    set hb [hov 100 0]
    uplevel #0 $cmd ; update idletasks
    lassign [px_of 200 200] ex ey
    xschem callback .drw 6 $ex $ey 0 0 0 0 ; update idletasks ; set ha [okey [xschem hover]]
    snapw 0 ; xschem redraw ; snapw 1 ; set dz [xschem window_snapshot diff 0 1]
    if {$undo ne {}} { uplevel #0 $undo ; update idletasks }
    view 18.0
    lappend rep "$what: before '$hb', after it and the arrow on nothing '$ha', against a fresh redraw {$dz}"
    if {![on_end $hb 100.0 0.0] || $ha ne {} || [lindex $dz 0] != 0} { set ok 0 }
  }
  check "C2330-X4 the box on the corner, then a zoom, a pan, a redraw, and the arrow taken to an empty place: no outline, and\
 the window is what a fresh redraw shows (nothing of the box stays)" $ok "([join $rep {; }])"
  # a tab change with the box on
  set t5 {not run} ; set ok5 0
  catch {
    quiet
    set hb [hov 100 0]
    set ex [file normalize [file join $here .. .. xschem_library examples nand2.sch]]
    xschem new_schematic create 1 $ex ; update ; after 200 ; update
    set w2 [xschem get current_win_path]
    if {$w2 eq {.drw}} { error "no second tab" }
    set h2 [okey [xschem hover]]
    snapw 0 ; xschem redraw ; snapw 1 ; set d2 [xschem window_snapshot diff 0 1]
    xschem new_schematic switch .drw ; update ; after 100 ; update
    set w1 [xschem get current_win_path]
    xschem new_schematic destroy $w2 force ; update
    motion {*}$EMPTY ; snapw 0 ; xschem redraw ; snapw 1 ; set d1 [xschem window_snapshot diff 0 1]
    set hc [hov 100 0]
    set ok5 [expr {[on_end $hb 100.0 0.0] && ![string match wire_end#* $h2] && [lindex $d2 0] == 0 && $w1 eq {.drw} && [lindex $d1 0] == 0 && [on_end $hc 100.0 0.0]}]
    set t5 "before '$hb'; in the second tab ($w2) the outline is '$h2' and the window against a fresh redraw {$d2}; back in the first tab ($w1), the arrow on nothing, against a fresh redraw {$d1}; on the corner again '$hc'"
  } e5
  if {!$ok5 && $t5 eq {not run}} { set t5 "raised: $e5" }
  catch {xschem window_snapshot free}
  check "C2330-X5 the box on the corner, then a second tab comes to the front: the second tab shows no end's box and nothing of\
 it; back in the first tab the window is what a fresh redraw shows and the outline comes back on the end" $ok5 "($t5)"
  # a focus change of the window (its events carry no pointer place) does not itself touch the
  # outline; a key at the pointer's place reads it there; a redraw with the arrow resting on the
  # corner reads it again with no motion
  quiet
  set hb [hov 100 0]
  xschem callback .drw 10 0 0 0 0 0 0 ; xschem callback .drw 9 0 0 0 0 0 0 ; update idletasks   ;# FocusOut, FocusIn
  set hf [okey [xschem hover]]
  lassign [px_of 100 0] kx ky
  xschem callback .drw 2 $kx $ky 65505 0 0 0 ; update idletasks ; set hk [okey [xschem hover]]     ;# the Shift key, at the pointer
  xschem redraw ; update idletasks ; set hr [okey [xschem hover]]
  check "C2330-X6 the box on the corner, then a focus change of the window, a key press at the pointer's place and a\
 redraw with the arrow resting there: the outline is on the end at the corner after each" \
    [expr {[on_end $hb 100.0 0.0] && $hf eq $hb && $hk eq $hb && $hr eq $hb}] \
    "(before '$hb'; after the focus change '$hf'; after the key '$hk'; after a redraw '$hr')"
  xhair 1 1 2
}
}

# ── L: the session log ───────────────────────────────────────────────────────────────
band L {
  set LOGFN {}
  catch {set LOGFN [xschem get actionlog_filename]}
  if {$LOGFN eq {} || ![file exists $LOGFN]} {
    puts "skip: C2330-L1 the lines of a click and a drag on a corner in the session log (needs the session log: run with --logdir)"
  } else {
    proc loglines {} { set fd [open $::LOGFN r] ; set b [read $fd] ; close $fd ; set o {} ; foreach l [split [string trimright $b \n] \n] { if {![string match #* $l]} { lappend o $l } } ; return $o }
    quiet
    xschem set cadsnap 10                         ;# a line of its own: the held lines reach the file
    set n0 [llength [loglines]]
    xschem select instance 0
    motion 100 0 ; press 100 0 ; release 100 0 ; quiet     ;# a click on the corner with R1 selected, the wire given up
    motion 0 0 ; press 0 0 ; release 0 0 ; quiet           ;# a click on a free end
    xschem set cadsnap 10
    set new [lrange [loglines] $n0 end]
    check "C2330-L1 CONTROL (no line of the session log changes): with R1 selected, a click on the corner writes the line that\
 lets the selection go and none that selects; the click on a free end writes its `xschem select_at` line" \
      [expr {[lsearch -glob $new {xschem unselect_all*}] >= 0 && [llength [lsearch -all -glob $new {xschem select_at 0 0*}]] == 1
             && [lsearch -glob $new {xschem select_at 100 0*}] < 0 && [lsearch -glob $new {xschem wire *}] < 0}] "(lines: {$new})"
  }
}

# the sheet is what the fixture made: no row left a wire or moved one
quiet
check "C2330-P9 at the end the sheet holds the fixture's wires, each where it was stored, and nothing is selected" \
  [expr {[lsort [wires_now]] eq [lsort $WIRES0] && [selkeys] eq {}}] "(wires [xschem get wires] of [llength $WIRES0]; selected {[selkeys]})"

} err]} {
  puts "FATAL-ERR: $err"
  catch {puts $::errorInfo}
  incr fail
}
catch {xschem abort_operation}
catch {xschem unselect_all}
foreach v {draw_crosshair use_cursor_for_selection crosshair_size cadence_compat en_pin_select flylines hover_highlight
           snap_cursor persistent_command selection_style fluid_editing} { if {$keep($v) ne {}} { set ::$v $keep($v) } }
catch {xschem set readonly 0}
catch {xschem set cadsnap $keep(cadsnap)}
catch {xschem set intuitive_interface $keep(intuitive)}
catch {xschem set_modify 0}
catch {xschem clear force schematic}
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
  exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
