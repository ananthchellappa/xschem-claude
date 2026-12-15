# Issue 2162 (item N2 of the twelfth round): ONE POSITION FOR THE HOVER OUTLINE AND FOR
# EVERY PRESS, THE ONE THE CROSSHAIR SHOWS.
#
# What a designer saw (crosshair drawn, `use_cursor_for_selection 1`): the dashed hover
# outline followed the raw pointer while the button-1 press took the object under the
# crosshair (the pointer snapped to the grid). The outline showed nothing, or another
# object, where a press and drag then took an object and moved it with its wires: a
# selection rectangle was meant. action_pos() (src/callback.c) is now the one answer to
# "where does this action happen"; the hover outline, the fly-line star, the button-1
# press (its object and its pin), the two re-selects of the release and the start of a
# Shift drag ask it. Without the crosshair it answers the raw pointer, as before.
#
#   P    both arms   the fixture is what the rows assume (pick distance, what lies where)
#   H    display     the hover outline is on the object under the crosshair; raw without it
#   F    display     the fly-line star is of the net under the crosshair
#   G    both arms   the user's steps: what the outline shows is what a press and drag
#                    takes; a rectangle where the crosshair is on nothing; the pin under the
#                    raw pointer is not taken; a Shift drag takes off what the press took;
#                    Ctrl and a click run the command of the object under the crosshair
#   L    both arms   the limit: an object between two snap points is not taken by a click
#                    at a crosshair, and a rectangle still takes it
#   K    both arms   after a key that changes the view or the snap with no pointer motion the
#                    crosshair's place is the pointer's snap point at once, and (display) the
#                    hover outline is on what lies there
#   R    --logdir    the click's line in the session log selects the same object again
#
# Every other site that asks "what is under the cursor" asks action_pos() too (the bands below
# stand after the ones above and bring their own objects):
#   Q    both arms   those objects lie where the rows read them
#   M    both arms   the net highlight mode and the deselect mode (an object, a pin)
#   A    both arms   the Alt click that takes one object off the selection
#   B    both arms   Ctrl or Shift and the right button
#   D    both arms   the double click (D3, D4: --nogui only, a property form would come up)
#   V    both arms   a command begun from a key with nothing selected takes its object at the
#                    next click (move, copy, rotate); the Descend pick names its instance
#   S    both arms   the chord that selects the whole net under the cursor, and its adding twin
#   E    both arms   which HANDLE of the taken object is pressed: a wire's free end, a box's
#                    corner and edge, a line's end, a polygon's point, an arc's end
#   W    both arms   with the snap cursor off, a snapped wire goes to the pin the crosshair, moved
#                    there by Shift, shows
#   T    both arms   Ctrl and a click on a launcher leaves nothing selected
#   C    both arms   `xschem closest_object`
#   Z    both arms   a curve is not taken because the pointer is on one of its control points
#   U    both arms   the release of a click whose move could not be taken back the short way
#   R2   --logdir    what the session log says of a Ctrl and right button pick, run again, picks
#                    the same
#   O    both arms   a wire end OFF the snap grid, the wire selected, the pointer on the end: the
#                    press takes the wire the crosshair is on, not the end
#   Y    both arms   the same position under the profile the Cadence-style keys ship in
#                    (src/cadence_style_rc), not under switches set by hand
#   X    display     two tabs: the position is the window's own
#   I    both arms   the picks written in Tcl: the object and the net of a pick are asked at the
#                    same position, through one getter; the pin rule is asked at the arrow
# In every band the last row is the control: WITHOUT a crosshair that stands for the pointer
# the raw pointer is read, as before.
#
# Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_action_pos_2162
#
# The suite edits the untitled sheet of its session: the autosave is off for the run, so
# no `untitled~.sch` is left in the startup folder (row G1 of test_no_untitled_litter).
set ::autosave_backup 0
set here [file normalize [file dirname [info script]]]
source [file join $here scratch.tcl]
set HAVEX [expr {[info exists ::has_x] && [info commands winfo] ne {}}]
if {$HAVEX} { update idletasks ; catch {focus -force .drw} ; update idletasks }

set fail 0
set npass 0
proc check {name ok {detail {}}} {
  if {$ok} { puts "ok:   $name $detail" ; incr ::npass } else { puts "FAIL: $name $detail" ; incr ::fail }
  flush stdout
}

# ── hands ────────────────────────────────────────────────────────────────────────────
set MOTION 6 ; set BP 4 ; set BR 5 ; set B1MASK 256 ; set SHIFT 1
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
# a press at (x,y), a drag by (dx,dy) in six steps, a release; returns ui_state in mid drag
proc drag {x y dx dy {state 0}} {
  motion $x $y $state
  press $x $y $state
  for {set i 1} {$i <= 6} {incr i} {
    motion [expr {$x + $dx * $i / 6.0}] [expr {$y + $dy * $i / 6.0}] [expr {$state | $::B1MASK}]
  }
  set mid [xschem get ui_state]
  release [expr {$x + $dx}] [expr {$y + $dy}] $state
  return $mid
}
proc click {x y {state 0}} { motion $x $y $state ; press $x $y $state ; release $x $y $state }
proc uiname {u} {
  set o {}
  foreach {b n} {1 STARTWIRE 8 SELECTION 16 STARTSELECT 32 STARTMOVE 64 STARTCOPY} { if {$u & $b} { lappend o $n } }
  return [expr {$o eq {} ? {idle} : [join $o +]}]
}
# one spelling for `xschem hover` (a dict) and `xschem object_at` (a row `type index layer id`)
proc okey {d} {
  if {$d eq {}} { return {} }
  if {[llength $d] == 4} { lassign $d t i c } else { set t [dict get $d type] ; set i [dict get $d index] ; set c [dict get $d layer] }
  if {$t in {wire instance text}} { return "$t#$i" }
  return "$t#$i/$c"
}
proc at {x y} { return [okey [xschem object_at $x $y]] }
proc hov {} { return [okey [xschem hover]] }
proc snapped {x y} { motion $x $y ; return [list [xschem get mousex_snap] [xschem get mousey_snap]] }
# is the snap point of a pointer at (x,y) the point (sx,sy): compared as numbers (the field can read -0)
proc snapis {x y sx sy} { lassign [snapped $x $y] a b ; return [expr {$a == $sx && $b == $sy}] }
# the crosshair's three states: off; on and standing for the pointer; on and not standing for it
proc xhair {on {ucs 0} {size 2}} { set ::draw_crosshair $on ; set ::use_cursor_for_selection $ucs ; set ::crosshair_size $size }
proc wires_now {} { set o {} ; for {set i 0} {$i < [xschem get wires]} {incr i} { lappend o [xschem wire_coord $i] } ; return $o }
proc quiet {} { catch {xschem abort_operation} ; xschem unselect_all ; if {$::HAVEX} { update idletasks } }

foreach v {draw_crosshair use_cursor_for_selection crosshair_size cadence_compat en_pin_select flylines hover_highlight cadsnap fluid_editing} {
  set keep($v) [expr {[info exists ::$v] ? [set ::$v] : {}}]
}

if {[catch {

# ── fixture, in memory: nothing is saved ─────────────────────────────────────────────
xschem set modified 0
xschem clear force schematic
xschem set cadsnap 10
xschem wire 20 20 80 20                          ;# wire 0, ON the grid
xschem wire 20 45 80 45                          ;# wire 1, between two grid rows
xschem rect 64 64 66 66                          ;# a small box in the middle of a grid cell
xschem instance res.sym 95 55 0 0 {name=R1 value=1k}   ;# its pins at (95,25) and (95,85): off the grid
xschem instance res.sym 165 50 0 0 {name=R3 value=1k}  ;# two resistors pin on pin at (165,80): a plain
xschem instance res.sym 165 110 0 0 {name=R4 value=1k} ;#   press on one makes a stub wire there
xschem instance lab_pin.sym 20 0 0 0 {name=l1 lab=CLK} ;# two labels of one net with no wire
xschem instance lab_pin.sym 110 0 0 0 {name=l2 lab=CLK} ;#  between them: a fly-line star
# (a device's box takes in its texts, whose size follows the font: the rows stand on the edges
# the symbol's own lines give, a resistor's top edge 32.5 above its origin, a label's right edge
# 1.25 right of its pin)
xschem unselect_all
proc fixture_view {} {
  xschem zoom_box 5 -14 212 146
  # a canvas too small for that box at the rows' scale: closer in (a place out of view is still
  # a place of the sheet for a row that hands the event over itself)
  for {set i 0} {$i < 12 && 12.0 * [xschem get zoom] * $::tks >= 3.0} {incr i} { xschem zoom_in }
  if {$::HAVEX} { update idletasks }
}
set tks [expr {$HAVEX ? [tk scaling] : 1.0}]
fixture_view
if {$HAVEX} { xschem callback .drw 7 100 100 0 0 0 0 }   ;# EnterNotify: the pointer is in the canvas
set ::hover_highlight 1 ; set ::flylines 0 ; set ::cadence_compat 0 ; set ::en_pin_select 0
xhair 0

# ── P: the fixture is what the rows assume ───────────────────────────────────────────
set t [expr {12.0 * [xschem get zoom] * $tks}]   ;# the pick distance in sheet units
check "N2162-P1 the pick distance is under 3.5 sheet units in this view, so a snap step of 10\
 is wider than it on both sides" [expr {$t < 3.5}] "(t=[format %.2f $t] zoom=[xschem get zoom] tk scaling=$tks)"
set RECT [at 64.2 65]                             ;# on the small box's left edge
check "N2162-P2 the wires, the small box, the resistor and the labels lie where the rows read them" \
  [expr {[at 50 20] eq {wire#0} && [at 50 24.5] eq {} && [at 50 45] eq {wire#1} && [at 50 45.8] eq {wire#1}
         && [at 50 50] eq {} && [at 50 40] eq {} && [string match rect#* $RECT]
         && [at 60 60] eq {} && [at 70 70] eq {} && [at 60 70] eq {} && [at 70 60] eq {}
         && [at 100 20] eq {} && [xschem pin_at 95.5 24.5] ne {} && [xschem pin_at 100 20] eq {}
         && [string match instance#* [at 170 20]] && [at 170.3 16] eq {}}] \
  "(50,20)=[at 50 20] (50,24.5)=[at 50 24.5] (50,45)=[at 50 45] (50,45.8)=[at 50 45.8] (50,50)=[at 50 50]\
 (64.2,65)=$RECT (60,60)=[at 60 60] (70,70)=[at 70 70] (100,20)=[at 100 20] pin at (95.5,24.5)=[xschem pin_at 95.5 24.5]\
 pin at (100,20)=[xschem pin_at 100 20] (170,20)=[at 170 20] (170.3,16)=[at 170.3 16]"
check "N2162-P3 a pointer at (50,24.5) has its snap point on wire 0, one at (50,45.8) has it at (50,50),\
 one at (95.5,24.5) at (100,20), one at (65.3,65.3) at (70,70)" \
  [expr {[snapis 50 24.5 50 20] && [snapis 50 45.8 50 50] && [snapis 95.5 24.5 100 20]
         && [snapis 65.3 65.3 70 70] && [snapis 170.3 16 170 20]}] \
  "([snapped 50 24.5] / [snapped 50 45.8] / [snapped 95.5 24.5] / [snapped 65.3 65.3])"
# a place beside label l1 whose snap point is the label and which itself is on nothing
set FLY {}
foreach {dx dy} {3 0.4 3 -0.4 4.4 0 3 3 3 -3} {
  set fx [expr {20 + $dx}] ; set fy [expr {0 + $dy}]
  if {[at $fx $fy] eq {} && [string match instance#* [at 20 0]] && [snapis $fx $fy 20 0]} { set FLY [list $fx $fy] ; break }
}
set LAB [at 20 0]
check "N2162-P4 there is a place beside the label where the pointer is on nothing and its snap point is the label" \
  [expr {$FLY ne {}}] "(place {$FLY}, the label is $LAB)"

# ── H: the hover outline ─────────────────────────────────────────────────────────────
if {!$HAVEX} {
  puts "skip: N2162-H1 H2 H3 H4 H5 H6 H7 the hover outline (no DISPLAY: nothing is outlined)"
  puts "skip: N2162-F1 F2 the fly-line star (no DISPLAY: nothing is drawn)"
} else {
  xhair 1 1 2
  motion 50 24.5
  check "N2162-H1 crosshair on wire 0, the pointer 4.5 units beside it: the hover outline is on wire 0,\
 the object a press takes" [expr {[hov] eq {wire#0}}] "(=> '[hov]')"
  motion 50 45.8
  check "N2162-H2 the pointer on wire 1, the crosshair 5 units away on nothing: no hover outline" \
    [expr {[hov] eq {}}] "(=> '[hov]')"
  motion 65.3 65.3
  check "N2162-H3 the pointer on the small box, the crosshair in the corner of its grid cell: no hover outline" \
    [expr {[hov] eq {}}] "(=> '[hov]')"
  xhair 0
  motion 50 24.5 ; set a [hov] ; motion 50 45.8 ; set b [hov] ; motion 65.3 65.3 ; set c [hov]
  check "N2162-H4 WITHOUT the crosshair the outline follows the raw pointer, as before: nothing beside\
 wire 0, wire 1, the small box" [expr {$a eq {} && $b eq {wire#1} && $c eq $RECT}] "(=> '$a' / '$b' / '$c')"
  xhair 1 0 2
  motion 50 24.5 ; set a [hov] ; motion 50 45.8 ; set b [hov]
  check "N2162-H5 a small crosshair that does not stand for the pointer (use_cursor_for_selection 0):\
 the raw pointer, as before" [expr {$a eq {} && $b eq {wire#1}}] "(=> '$a' / '$b')"
  xhair 1 0 0
  motion 50 24.5 ; set a [hov] ; motion 50 45.8 ; set b [hov]
  check "N2162-H6 the full-size crosshair hides the pointer and stands for it: the outline is on wire 0\
 and not on wire 1" [expr {$a eq {wire#0} && $b eq {}}] "(=> '$a' / '$b')"
  # everywhere: the outline is on the object under the place the press reads
  foreach {mode on ucs} {crosshair 1 1 pointer 0 0} {
    xhair $on $ucs 2
    set n 0 ; set bad 0 ; set first {} ; set endplaces {}
    for {set y -8.0} {$y < 144} {set y [expr {$y + 2.3}]} {
      for {set x 12.0} {$x < 210} {set x [expr {$x + 2.3}]} {
        motion $x $y ; incr n
        if {$on} { set want [at [xschem get mousex_snap] [xschem get mousey_snap]] } else { set want [at [xschem get mousex] [xschem get mousey]] }
        set h [hov]
        # the outline on an END of the wire the press reads (issue 2330): the press begins a wire there
        if {[regexp {^wire_end#([0-9]+)/[12]$} $h -> wn] && $want eq "wire#$wn"} { lappend endplaces [list $x $y] ; continue }
        if {$h ne $want} { incr bad ; if {$first eq {}} { set first "at ($x,$y): outline '$h', the press reads '$want'" } }
      }
    }
    set nend [llength $endplaces] ; set began 0 ; set w0 [xschem get wires]
    foreach pl $endplaces {
      # the PRESS is read (in the stock interface the release at the same place gives the wire up again)
      lassign $pl x y ; motion $x $y ; press $x $y
      if {([xschem get ui_state] & 1) && [llength [xschem selection]] == 0} { incr began }
      release $x $y
      for {set i 0} {$i < 3} {incr i} { catch {xschem abort_operation} }
      quiet
    }
    set M($mode) "$bad of $n places differ $first; the outline on a wire's end at $nend, a real press there began a wire\
 and selected nothing at $began, wires [xschem get wires] of $w0"
    set B($mode) [expr {$bad != 0 || $began != $nend || [xschem get wires] != $w0}]
    set E($mode) $nend
  }
  check "N2162-H7 over the whole fixture the outline is on the object the press reads: under the crosshair\
 when it stands for the pointer, under the raw pointer when there is none; where the outline is on a wire's END\
 the press reads that wire, such places are met, and a press done for real at each begins a wire and selects nothing" \
    [expr {$B(crosshair) == 0 && $B(pointer) == 0 && ($E(crosshair) + $E(pointer)) >= 1}] "(crosshair: $M(crosshair) ; pointer: $M(pointer))"

  # ── F: the fly-line star ───────────────────────────────────────────────────────────
  set ::flylines 1
  if {$FLY eq {}} { set FLY {23 0.4} }
  xhair 1 1 2
  motion 50 60 ; motion {*}$FLY
  set a [xschem flylines shown]
  check "N2162-F1 the crosshair on a label of net CLK, the pointer beside the label: the fly-line star\
 of CLK is shown" [expr {$a eq {CLK}}] "(shown '$a')"
  xhair 0
  motion 50 60 ; motion {*}$FLY ; set a [xschem flylines shown]
  motion 50 60 ; motion 20 0 ; set b [xschem flylines shown]
  check "N2162-F2 WITHOUT the crosshair the star follows the raw pointer, as before: none beside the\
 label, CLK on it" [expr {$a eq {} && $b eq {CLK}}] "(=> '$a' / '$b')"
  set ::flylines 0
  motion 50 60
}

# ── G: the user's steps ──────────────────────────────────────────────────────────────
set ::cadence_compat 1
xhair 1 1 2
quiet
set w0 [wires_now]
motion 50 24.5
set shown [hov]
set mid [drag 50 24.5 10 10]
set w1 [wires_now]
set moved {}
for {set i 0} {$i < [llength $w0]} {incr i} { if {[lindex $w0 $i] ne [lindex $w1 $i]} { lappend moved wire#$i } }
check "N2162-G1 crosshair on wire 0, the pointer beside it, a press and a drag: wire 0 is moved\
 (the press reads the crosshair, as it did)" [expr {($mid & 32) && $moved eq {wire#0}}] \
  "(drag: [uiname $mid]; moved: {$moved})"
if {$HAVEX} {
  check "N2162-G1b and the hover outline was on that wire before the press: what is outlined is what\
 the drag takes" [expr {$shown eq {wire#0}}] "(outline before the press: '$shown')"
} else { puts "skip: N2162-G1b the outline before the press (no DISPLAY)" }
if {$moved ne {}} { xschem undo }
quiet
check "N2162-G1c undo puts the wire back" [expr {[wires_now] eq $w0}] "([lindex [wires_now] 0])"

motion 50 45.8
set shown [hov]
set mid [drag 50 45.8 9 12]
check "N2162-G2 the crosshair on nothing, the pointer on wire 1, a press and a drag: a selection\
 rectangle, and nothing is moved" [expr {($mid & 16) && !($mid & 32) && [wires_now] eq $w0}] \
  "(drag: [uiname $mid])"
if {$HAVEX} {
  check "N2162-G2b and no hover outline stood there before the press" [expr {$shown eq {}}] "(outline: '$shown')"
} else { puts "skip: N2162-G2b the outline before the press (no DISPLAY)" }
quiet

set ::en_pin_select 1
set nw [xschem get wires]
set mid [drag 95.5 24.5 8 -9]
check "N2162-G3 pin selection on, the crosshair on nothing 7 units from a pin, the pointer on that\
 pin: a press and a drag are a selection rectangle, no wire is begun from the pin" \
  [expr {($mid & 16) && !($mid & 1)}] "(drag: [uiname $mid])"
quiet
xhair 0
set mid [drag 95.5 24.5 8 -9]
check "N2162-G4 WITHOUT the crosshair the same press takes the pin under the raw pointer, as before:\
 a wire is begun" [expr {($mid & 1) != 0}] "(drag: [uiname $mid])"
quiet
while {[xschem get wires] > $nw} { xschem undo }
check "N2162-G4b the fixture's wires are as they were" [expr {[wires_now] eq $w0}] "([xschem get wires] wires)"
set ::en_pin_select 0
set ::cadence_compat 0

# a plain click on a device whose pin lies on another device's pin: the press begins a move and
# makes a stub wire at the pin; the release with no motion gives the move up, which takes the
# selection away, and selects "what is under the cursor" again
set ::cadence_compat 1
xhair 1 1 2
quiet
set nw0 [xschem get wires]
click 170.3 16
set n [xschem get lastsel]
check "N2162-G8 a click with the crosshair on resistor R3 (its pin on R4's pin), the pointer just above\
 its box: R3 is selected after the release, and no stub wire is left (as before: the press read the\
 crosshair, and since issue 1976 the move that is given up no longer takes the selection away)" \
  [expr {$n == 1 && [xschem get wires] == $nw0}] "(selected: $n {[xschem selection]}; wires $nw0 -> [xschem get wires])"
quiet
set ::cadence_compat 0

# the start of a Shift drag takes "the object of the press" off the selection again
xhair 1 1 2
quiet
xschem select wire 1
set had [xschem get lastsel]
set mid [drag 50 45.8 8 11 $SHIFT]
set n [xschem get lastsel]
check "N2162-G5 wire 1 selected, then Shift, a press with the crosshair on nothing and the pointer on\
 wire 1, and a drag over empty sheet: wire 1 stays selected (the press did not take it, so the drag does\
 not take it off)" [expr {$had == 1 && $n == 1}] "(selected before: $had, after the release: $n; drag: [uiname $mid])"
quiet
set keep_ii [xschem get intuitive_interface]
xschem set intuitive_interface 0
set mid [drag 50 24.5 8 9 $SHIFT]
set n [xschem get lastsel]
check "N2162-G6 without the intuitive interface: Shift, a press with the crosshair on wire 0 and a drag\
 over empty sheet: the wire the press took is taken off the selection again when the drag begins" \
  [expr {$n == 0}] "(selected after the release: $n; drag: [uiname $mid])"
quiet
xhair 0
set mid [drag 50 21 8 12 $SHIFT]
set n [xschem get lastsel]
check "N2162-G7 the same WITHOUT the crosshair, the pointer on wire 0: taken off again, as before" \
  [expr {$n == 0}] "(selected after the release: $n; drag: [uiname $mid])"
quiet
xschem set intuitive_interface $keep_ii

# Ctrl and a click on a launcher (an object that carries a command): the press takes it in hand,
# the release with no motion gives that up, takes the selection away, selects "what is under the
# cursor" again and runs the command of the ONE object selected
set CTRL 4
xschem setprop wire 0 tclcommand {incr ::n2162_ran}
xhair 1 1 2
quiet
set ::n2162_ran 0
click 50 24.5 $CTRL
check "N2162-G9 Ctrl and a click with the crosshair on a wire that carries a command, the pointer beside\
 the wire: the release finds the wire the press took and its command runs once" \
  [expr {$::n2162_ran == 1}] "(the command ran $::n2162_ran time(s); selected [xschem get lastsel])"
quiet
xhair 0
set ::n2162_ran 0
click 50 24.5 $CTRL
set beside $::n2162_ran
quiet
set ::n2162_ran 0
click 50 21 $CTRL
check "N2162-G10 WITHOUT the crosshair the same click beside the wire runs nothing and one with the\
 pointer on the wire runs the command once, as before" [expr {$beside == 0 && $::n2162_ran == 1}] \
  "(beside the wire: $beside; on it: $::n2162_ran)"
quiet
xschem setprop wire 0 tclcommand
unset -nocomplain ::n2162_ran

# ── L: the limit ─────────────────────────────────────────────────────────────────────
xhair 1 1 2
click 65.3 65.3
set n [xschem get lastsel]
check "N2162-L1 the limit: with the crosshair standing for the pointer, a click with the pointer ON the\
 small box (2 units wide, in the middle of a grid cell, every snap point farther than the pick distance)\
 takes nothing" [expr {$n == 0}] "(selected: $n)"
quiet
set mid [drag 61.5 61.5 7 7]
set n [xschem get lastsel]
check "N2162-L2 a selection rectangle drawn around the small box takes it: the rectangle's corners are\
 the raw pointer's" [expr {$n == 1 && ($mid & 16)}] "(selected: $n {[xschem selection]}; drag: [uiname $mid])"
quiet
xhair 0
click 64.2 65
set n [xschem get lastsel]
check "N2162-L3 WITHOUT the crosshair the click on the small box takes it, as before" [expr {$n == 1}] "(selected: $n)"
quiet

# ── K: the crosshair's place after a key that changes the view or the snap ───────────
# the snap point, in the view and with the snap as they are NOW, of the canvas pixel (px,py)
proc pixsnap {px py} {
  set z [xschem get zoom] ; set s $::cadsnap
  set wx [expr {$px * $z - [xschem get xorigin]}] ; set wy [expr {$py * $z - [xschem get yorigin]}]
  return [list [expr {round($wx / $s) * $s}] [expr {round($wy / $s) * $s}]]
}
proc field_is {p} { lassign $p ex ey ; return [expr {[xschem get mousex_snap] == $ex && [xschem get mousey_snap] == $ey}] }
foreach {row on ucs} {K1 1 1 K2 0 0 K6 1 0} {
  xhair $on $ucs 2
  quiet
  xschem zoom_box 40 10 100 60
  if {$HAVEX} { update idletasks }
  motion 50 24.5
  lassign [px_of 50 24.5] px py
  set before [list [xschem get mousex_snap] [xschem get mousey_snap]]
  xschem callback .drw 2 $px $py 102 0 0 0       ;# the key f: the full view; the pointer does not move
  if {$HAVEX} { update idletasks }
  set want [pixsnap $px $py]
  set got [list [xschem get mousex_snap] [xschem get mousey_snap]]
  if {$on && $ucs} {
    check "N2162-K1 the key f (the whole sheet comes into view, the pointer does not move): the crosshair's\
 place is the snap point of the pointer in the new view at once, not the place it had in the old view" \
      [expr {[field_is $want] && !([lindex $want 0] == [lindex $before 0] && [lindex $want 1] == [lindex $before 1])}] "(before the key {$before}; after it {$got}; the pointer's snap point now {$want})"
    set shown [at {*}$got]                       ;# what the crosshair, as the key left it, is on
    xschem callback .drw 4 $px $py 0 1 0 0       ;# a press and a release at the same pixel: no motion
    xschem callback .drw 5 $px $py 0 1 0 256
    set n [xschem get lastsel]
    set took [expr {$n ? [okey [lindex [xschem selection] 0]] : {}}]
    check "N2162-K4 and a click right after that key, with no motion in between, takes what the crosshair\
 is on (the crosshair does not stand at one place while the click acts at another)" \
      [expr {$took eq $shown}] "(the crosshair after the key is on '$shown'; the click took '$took')"
    quiet
  } elseif {!$on} {
    check "N2162-K2 WITHOUT the crosshair the key f leaves the pointer's place as it was read before the\
 key, until the next event, as before" [expr {$got eq $before}] "(before the key {$before}; after it {$got})"
  } else {
    check "N2162-K6 with a small crosshair that an action does NOT follow (use_cursor_for_selection 0) the\
 key f leaves the pointer's place as it was read before the key, until the next event, as before" \
      [expr {$got eq $before}] "(before the key {$before}; after it {$got})"
  }
}
# the hover outline after such a key: the pointer AND the crosshair on wire 0, so that the outline
# is on the wire before the key wherever it is read from
if {$HAVEX} {
  xhair 1 1 2
  quiet
  xschem zoom_box 40 10 100 60
  update idletasks
  motion 50 20.5
  lassign [px_of 50 20.5] px py
  set was [hov]
  xschem callback .drw 2 $px $py 102 0 0 0       ;# the key f, no motion
  update idletasks
  set want [pixsnap $px $py]
  check "N2162-K5 the pointer and the crosshair on wire 0, then the key f with no motion: the hover\
 outline is on what lies at the pointer's snap point in the new view, not still on the wire" \
    [expr {$was eq {wire#0} && [hov] eq [at {*}$want]}] \
    "(outline before the key '$was', after it '[hov]'; at the pointer's snap point {$want} now: '[at {*}$want]')"
  quiet
} else { puts "skip: N2162-K5 the hover outline after the key (no DISPLAY: nothing is outlined)" }
xhair 1 1 2
fixture_view
catch {xschem bind key 65364 alt canvas view.snap_half}
motion 50 24.5
lassign [px_of 50 24.5] px py
set before [list [xschem get mousex_snap] [xschem get mousey_snap]]
xschem callback .drw 2 $px $py 65364 0 0 8       ;# Alt+Down as the Cadence-style keys bind it: the snap is halved
set got [list [xschem get mousex_snap] [xschem get mousey_snap]]
check "N2162-K3 a key that halves the snap (the pointer does not move): the crosshair's place is the\
 pointer's snap point with the new snap at once" \
  [expr {$::cadsnap == 5 && [field_is {50 25}]}] "(snap $::cadsnap; before the key {$before}; after it {$got})"
xschem set cadsnap 10
motion 50 60
quiet

# ── R: the click's line in the session log selects the same object again ─────────────
set LOGFN {}
catch {set LOGFN [xschem get actionlog_filename]}
if {$LOGFN eq {} || ![file exists $LOGFN]} {
  puts "skip: N2162-R1 the click's line in the session log (needs the session log: run with --logdir)"
} else {
  proc loglines {} { set fd [open $::LOGFN r] ; set b [read $fd] ; close $fd ; return [split [string trimright $b \n] \n] }
  xhair 1 1 2
  xschem set cadsnap 10
  set n0 [llength [loglines]]
  click 50 24.5
  set took [xschem get lastsel]
  xschem set cadsnap 10                          ;# a line of its own: the click's held line reaches the file
  set line {}
  foreach l [lrange [loglines] $n0 end] { if {[string match {xschem select_at *} $l]} { set line $l } }
  xschem unselect_all
  set again -1
  if {$line ne {}} { catch {uplevel #0 $line} ; set again [xschem get lastsel] }
  check "N2162-R1 a click with the crosshair on wire 0 and the pointer beside it selects the wire, and its\
 line in the session log, run again, selects the wire again" [expr {$took == 1 && $again == 1}] \
    "(the click took $took; the line {$line} took $again)"
  quiet
}

# ═════════════════════════════════════════════════════════════════════════════════════
# The other sites that ask "what is under the cursor": the pick modes, the Alt click, the
# right button with Ctrl or Shift, the double click, the pick-up of a command begun from a
# key, the same-net chord, which HANDLE of the taken object is pressed, the launcher's
# deselect, `xschem closest_object`, a curve's control points. Each asks action_pos() too.
# ═════════════════════════════════════════════════════════════════════════════════════
set ALT 8 ; set CTRL 4
proc keyat {x y ks {state 0}} {
  lassign [px_of $x $y] px py
  xschem callback .drw 2 $px $py $ks 0 0 $state
  if {$::HAVEX} { update idletasks }
}
proc b3 {x y state} {
  motion $x $y $state
  lassign [px_of $x $y] px py
  xschem callback .drw $::BP $px $py 0 3 0 $state
  xschem callback .drw $::BR $px $py 0 3 0 [expr {$state | 1024}]
  if {$::HAVEX} { update idletasks }
}
# press, release, the double, release: the stream Tk hands over for a double click
proc dbl {x y} {
  click $x $y
  lassign [px_of $x $y] px py
  xschem callback .drw -3 $px $py 0 1 0 0
  release $x $y
}
# one band's rows: a Tcl error in it is ONE failed row, and the bands after it still run
proc band {name body} {
  if {[catch {uplevel 1 $body} e]} { check "N2162-$name the rows of this band ran to their end" 0 "(raised: $e)" ; catch {quiet} }
}
proc selkeys {} { set o {} ; foreach d [xschem selection] { lappend o [okey $d] } ; return [lsort $o] }
proc modebits {} { return [expr {[xschem get ui_state] & (1048576 | 2097152 | 4194304)}] }

# objects of these rows' own, put on the sheet now: the rows above read none of these places
xschem rect 30 100 60 130                         ;# a box on the grid: corners and edges are handles
xschem line 20 140 80 140                         ;# a line on the grid: its ends are handles
xschem polygon 20 80 40 90 60 80                  ;# an open polygon, its middle point at (40,90)
xschem arc 40 170 20 0 90 4                       ;# a quarter arc that starts at (60,170)
xschem instance res.sym 300 -70 0 0 {name=R8 value=1k}   ;# its pins ON the grid: (300,-100), (300,-40)
set R8 [expr {[xschem get instances] - 1}]
xschem instance res.sym 305 50 0 0 {name=R9 value=1k lock=true}   ;# a locked device
set R9 [expr {[xschem get instances] - 1}]
xschem polygon 400 -300 420 -255 440 -300 {bezier=true}  ;# a curve; its control point (420,-255) is off it
xschem unselect_all
set ::cadence_compat 0 ; set ::en_pin_select 0
set keep_fluid [expr {[info exists ::fluid_editing] ? $::fluid_editing : 1}]
set ::fluid_editing 1
xhair 0
quiet
set W2 [wires_now]
set MARKS {30 115 60 115 45 100 45 130 20 115 70 115 25 140 75 140 12 140 30 85 50 85 20 80 60 80 30 80 54.14 155.86 54.14 165.86}
proc shape_marks {} { set o {} ; foreach {x y} $::MARKS { lappend o [expr {[at $x $y] ne {}}] } ; return $o }
set S2 [shape_marks]
# after a row that moved something: give it up, take it back, and say if the sheet is not as it was
set NOTBACK {}
proc putback {row} {
  quiet
  for {set i 0} {$i < 4 && ([wires_now] ne $::W2 || [shape_marks] ne $::S2)} {incr i} { xschem undo ; quiet }
  if {[wires_now] ne $::W2 || [shape_marks] ne $::S2} { lappend ::NOTBACK $row }
}
check "N2162-Q1 these rows' own objects lie where the rows read them: the box's edges, the line, the polygon,\
 the arc, the curve away from its control point, the resistor with pins on the grid" \
  [expr {$S2 eq {1 1 1 1 0 0 1 1 0 1 1 1 1 0 1 0} && [xschem pin_at 300 -40] ne {} && [xschem pin_at 303.5 -36.5] eq {}
         && [at 420 -250] eq {} && [snapis 421 -254 420 -250] && [snapis 303.5 -36.5 300 -40]
         && [snapis 310.3 16 310 20] && [snapis 32.6 102.6 30 100] && [snapis 44.5 90.4 40 90]}] \
  "(marks {$S2}; pin at (300,-40) '[xschem pin_at 300 -40]', at (303.5,-36.5) '[xschem pin_at 303.5 -36.5]'; (420,-250) '[at 420 -250]')"
motion 50 60                                      ;# off the curve's control point: without a crosshair it is read at the pointer
set R3KEY [at 170 20]

# ── M: the pick modes ────────────────────────────────────────────────────────────────
band M {
# the net highlight mode (keys 9 and 8 of the Cadence-style keys): a click acts on the net under
# the cursor and the mode stays
proc hi_click {x y} {
  catch {xschem unhilight_all}
  catch {xschem hilight_net_interactive}          ;# nothing selected: the mode
  set armed [expr {([xschem get ui_state] & 1048576) != 0}]
  click $x $y
  set h [xschem get hilight_nets]
  catch {xschem unhilight_all}
  return [list $armed $h]
}
xhair 1 1 2
quiet
set a [hi_click 50 24.5]
check "N2162-M1 net highlight mode, the crosshair on wire 0, the pointer beside it: the click highlights\
 the net of wire 0, the object the hover outline is on" [expr {$a eq {1 1}}] "(mode on, a net highlighted: {$a})"
set a [hi_click 50 45.8]
check "N2162-M2 the same mode, the crosshair on nothing, the pointer on wire 1: the click highlights nothing" \
  [expr {$a eq {1 0}}] "(mode on, a net highlighted: {$a})"
quiet
set left [modebits]
xhair 0
set a [hi_click 50 24.5] ; set b [hi_click 50 45.8]
quiet
check "N2162-M3 WITHOUT the crosshair the mode's click reads the raw pointer, as before: nothing beside\
 wire 0, the net of wire 1 on it; and the mode is left by the give-up" \
  [expr {$a eq {1 0} && $b eq {1 1} && $left == 0 && [modebits] == 0}] "(=> {$a} / {$b}; mode bits after the give-up: $left, [modebits])"

# the unhighlight mode: the net of wire 0 highlighted first (the pointer ON the wire), then the
# mode's click with the crosshair on the wire and the pointer beside it
proc unhi_click {x y} {
  catch {xschem unhilight_all}
  quiet
  catch {xschem hilight_net_interactive}
  click 50 20
  quiet
  set had [xschem get hilight_nets]
  catch {xschem unhilight_net_interactive}
  set armed [expr {([xschem get ui_state] & 2097152) != 0}]
  click $x $y
  set h [xschem get hilight_nets]
  quiet
  catch {xschem unhilight_all}
  return [list $had $armed $h]
}
xhair 1 1 2
set a [unhi_click 50 24.5]
xhair 0
set b [unhi_click 50 24.5] ; set c [unhi_click 50 20.4]
check "N2162-M8 net unhighlight mode, the net of wire 0 highlighted: a click with the crosshair on wire 0 (the\
 pointer beside it) takes the highlight off; WITHOUT the crosshair only a click with the pointer on the wire does" \
  [expr {$a eq {1 1 0} && $b eq {1 1 1} && $c eq {1 1 0}}] "(highlighted before, mode on, highlighted after: {$a}; no crosshair, beside {$b}, on it {$c})"

# the deselect mode (key d): a click takes the object under the cursor off the selection
proc desel_clicks {args} {
  quiet
  xschem select wire 0 ; xschem select wire 1
  catch {xschem deselect_mode}
  set armed [expr {([xschem get ui_state] & 4194304) != 0}]
  foreach {x y} $args { click $x $y }
  set s [selkeys]
  quiet
  return [list $armed $s]
}
xhair 1 1 2
set a [desel_clicks 50 24.5 50 45.8]
check "N2162-M4 deselect mode, wires 0 and 1 selected: a click with the crosshair on wire 0 (the pointer\
 beside it) takes wire 0 off, one with the crosshair on nothing (the pointer on wire 1) takes nothing off" \
  [expr {$a eq {1 wire#1}}] "(mode on, left selected: {$a})"
xhair 0
set a [desel_clicks 50 24.5 50 45.8]
check "N2162-M5 WITHOUT the crosshair the two clicks read the raw pointer, as before: wire 1 goes, wire 0 stays" \
  [expr {$a eq {1 wire#0}}] "(mode on, left selected: {$a})"
# a selected PIN in that mode
set ::cadence_compat 1 ; set ::en_pin_select 1
proc pin_desel {x y} {
  quiet
  click 300 -40                                   ;# a click on the pin selects the pin
  set had [selkeys]
  catch {xschem deselect_mode}
  click $x $y
  set s [selkeys]
  quiet
  return [list $had $s]
}
xhair 1 1 2
set a [pin_desel 303.5 -36.5]
check "N2162-M6 deselect mode with a selected pin: a click with the crosshair on the pin, the pointer 5 units\
 beside it, takes the pin off the selection" \
  [expr {[string match pin#* [lindex $a 0]] && [lindex $a 1] eq {}}] "(selected before: {[lindex $a 0]}; after the click: {[lindex $a 1]})"
xhair 0
set a [pin_desel 303.5 -36.5] ; set b [pin_desel 300.5 -40.5]
check "N2162-M7 WITHOUT the crosshair the pin goes only when the pointer itself is on it, as before" \
  [expr {[string match pin#* [lindex $a 1]] && [lindex $b 1] eq {}}] "(beside the pin: left {[lindex $a 1]}; on it: left {[lindex $b 1]})"
set ::cadence_compat 0 ; set ::en_pin_select 0
}

# ── A: the Alt click takes one object off the selection ──────────────────────────────
band A {
proc alt_clicks {args} {
  quiet
  xschem select wire 0 ; xschem select wire 1
  foreach {x y} $args { click $x $y $::ALT }
  set s [selkeys]
  quiet
  return $s
}
xhair 1 1 2
set a [alt_clicks 50 24.5 50 45.8]
check "N2162-A1 wires 0 and 1 selected, Alt and a click with the crosshair on wire 0 (the pointer beside it),\
 then one with the crosshair on nothing (the pointer on wire 1): wire 0 is taken off, wire 1 stays" \
  [expr {$a eq {wire#1}}] "(left selected: {$a})"
xhair 0
set a [alt_clicks 50 24.5 50 45.8]
check "N2162-A2 WITHOUT the crosshair the Alt click reads the raw pointer, as before: wire 1 goes, wire 0 stays" \
  [expr {$a eq {wire#0}}] "(left selected: {$a})"
}

# ── B: Ctrl or Shift and the right button select the object and what hangs on it ─────
band B {
proc b3_takes {x y state} { quiet ; b3 $x $y $state ; set s [selkeys] ; quiet ; return $s }
xhair 1 1 2
set a [b3_takes 50 24.5 $CTRL] ; set b [b3_takes 50 45.8 $CTRL]
check "N2162-B1 Ctrl and the right button: with the crosshair on wire 0 (the pointer beside it) wire 0 is\
 selected, with the crosshair on nothing (the pointer on wire 1) nothing is" \
  [expr {$a eq {wire#0} && $b eq {}}] "(=> {$a} / {$b})"
set a [b3_takes 50 24.5 $SHIFT] ; set b [b3_takes 50 45.8 $SHIFT]
check "N2162-B2 Shift and the right button: the same" [expr {$a eq {wire#0} && $b eq {}}] "(=> {$a} / {$b})"
xhair 0
set a [b3_takes 50 24.5 $CTRL] ; set b [b3_takes 50 45.8 $CTRL]
set c [b3_takes 50 24.5 $SHIFT] ; set d [b3_takes 50 45.8 $SHIFT]
check "N2162-B3 WITHOUT the crosshair both chords read the raw pointer, as before" \
  [expr {$a eq {} && $b eq {wire#1} && $c eq {} && $d eq {wire#1}}] "(Ctrl {$a} / {$b}; Shift {$c} / {$d})"
# the two other states of the crosshair, once for the sites of these bands (they all ask the one helper)
xhair 1 0 2
set a [b3_takes 50 24.5 $CTRL] ; set b [b3_takes 50 45.8 $CTRL]
xhair 1 0 0
set c [b3_takes 50 24.5 $CTRL] ; set d [b3_takes 50 45.8 $CTRL]
xhair 0
check "N2162-B4 a small crosshair that does NOT stand for the pointer (use_cursor_for_selection 0): the chord\
 reads the raw pointer, as before; the full-size crosshair stands for it: the chord reads the crosshair" \
  [expr {$a eq {} && $b eq {wire#1} && $c eq {wire#0} && $d eq {}}] "(small: {$a} / {$b}; full size: {$c} / {$d})"
}

# ── D: the double click ──────────────────────────────────────────────────────────────
band D {
set ::cadence_compat 1
xhair 1 1 2
quiet
dbl 50 45.8
set a [selkeys]
quiet
dbl 50 24.5
set b [selkeys]
quiet
check "N2162-D1 Cadence-style keys, a double click with the crosshair on nothing and the pointer on wire 1:\
 nothing is selected (the double click grows from the object the click took, and the click took none);\
 with the crosshair on wire 0 it is wire 0" [expr {$a eq {} && $b eq {wire#0}}] "(=> {$a} / {$b})"
xhair 0
dbl 50 45.8
set a [selkeys]
quiet
dbl 50 24.5
set b [selkeys]
quiet
check "N2162-D2 WITHOUT the crosshair the double click reads the raw pointer, as before" \
  [expr {$a eq {wire#1} && $b eq {}}] "(=> {$a} / {$b})"
set ::cadence_compat 0
# without the Cadence-style keys a double click opens the properties of the object under the cursor,
# a LOCKED one included: that second pick is the one read here. With a display the form would come
# up, so the row runs where there is none.
if {$HAVEX} {
  puts "skip: N2162-D3 D4 the double click on a locked device (with a DISPLAY its property form would come up: run with --nogui)"
} else {
  xhair 1 1 2
  quiet
  dbl 310.3 16
  set a [selkeys]
  quiet
  check "N2162-D3 a double click with the crosshair on a locked resistor, the pointer just above its box:\
 the locked resistor is the object whose properties are asked for" [expr {$a eq "instance#$R9"}] "(selected: {$a})"
  xhair 0
  dbl 310.3 16
  set a [selkeys]
  quiet
  dbl 310 21
  set b [selkeys]
  quiet
  check "N2162-D4 WITHOUT the crosshair: nothing with the pointer above the box, the resistor with the pointer\
 in it, as before" [expr {$a eq {} && $b eq "instance#$R9"}] "(=> {$a} / {$b})"
}
}

# ── V: a command begun from a key with nothing selected takes its object at the next click ──
band V {
# what the click took and what was in hand after the press
proc key_then_press {ks kstate x y} {
  quiet
  motion $x $y
  keyat $x $y $ks $kstate
  set armed [expr {([xschem get ui_state] & 65536) != 0}]
  press $x $y
  set u [xschem get ui_state]
  set s [selkeys]
  release $x $y
  return [list $armed [expr {($u & 32) ? {move} : (($u & 64) ? {copy} : {none})}] $s]
}
xhair 1 1 2
set a [key_then_press 109 0 50 24.5] ; putback V1
set b [key_then_press 109 0 50 45.8] ; putback V1
check "N2162-V1 the key m with nothing selected, then a click: with the crosshair on wire 0 (the pointer\
 beside it) wire 0 is picked up for the move; with the crosshair on nothing (the pointer on wire 1)\
 nothing is picked up" [expr {$a eq {1 move wire#0} && [lindex $b 1] eq {none} && [lindex $b 2] eq {}}] "(=> {$a} / {$b})"
set a [key_then_press 99 0 50 24.5] ; putback V2
set b [key_then_press 99 0 50 45.8] ; putback V2
check "N2162-V2 the key c: the same for the copy" \
  [expr {$a eq {1 copy wire#0} && [lindex $b 1] eq {none} && [lindex $b 2] eq {}}] "(=> {$a} / {$b})"
quiet
motion 50 24.5
keyat 50 24.5 82 $SHIFT                            ;# Shift+R with nothing selected: click an object to rotate
set armed [expr {([xschem get ui_state] & 65536) != 0}]
click 50 24.5
set a [xschem wire_coord 0]
putback V3
check "N2162-V3 Shift+R with nothing selected, then a click with the crosshair on wire 0 and the pointer\
 beside it: wire 0 is the object rotated" [expr {$armed && $a ne [lindex $W2 0]}] "(armed $armed; wire 0 after the click: {$a})"
xhair 0
set a [key_then_press 109 0 50 24.5] ; putback V4
set b [key_then_press 109 0 50 45.8] ; putback V4
check "N2162-V4 WITHOUT the crosshair the pick-up reads the raw pointer, as before: nothing beside wire 0,\
 wire 1 on it" [expr {[lindex $a 1] eq {none} && $b eq {1 move wire#1}}] "(=> {$a} / {$b})"
# the Descend pick: the click names the instance and selects nothing
if {[info commands hi_descend_pick_done] eq {} || [info commands hi_descend_pick_cancel] eq {}} {
  puts "skip: N2162-V5 V6 the Descend pick (its two procs are not in this session)"
} else {
  rename hi_descend_pick_done n2162_done_real
  rename hi_descend_pick_cancel n2162_cancel_real
  proc hi_descend_pick_done {name} { set ::n2162_pick $name }
  proc hi_descend_pick_cancel {} { set ::n2162_pick {(cancelled)} }
  proc descend_click {x y} {
    quiet
    set ::n2162_pick {(no answer)}
    xschem descend_pick
    motion $x $y ; press $x $y ; release $x $y
    set p $::n2162_pick
    quiet
    return $p
  }
  xhair 1 1 2
  set a [descend_click 170.3 16]
  check "N2162-V5 the Descend pick with the crosshair on resistor R3, the pointer just above its box: R3 is\
 the instance named" [expr {$a eq {R3}}] "(=> '$a')"
  xhair 0
  set a [descend_click 170.3 16] ; set b [descend_click 170 21]
  check "N2162-V6 WITHOUT the crosshair: no instance with the pointer above the box, R3 with the pointer in\
 it, as before" [expr {$a eq {(cancelled)} && $b eq {R3}}] "(=> '$a' / '$b')"
  rename hi_descend_pick_done {}
  rename hi_descend_pick_cancel {}
  rename n2162_done_real hi_descend_pick_done
  rename n2162_cancel_real hi_descend_pick_cancel
  unset -nocomplain ::n2162_pick
}
}

# ── S: the chord that selects the whole net under the cursor ─────────────────────────
band S {
proc chord {x y st} {
  motion $x $y
  lassign [px_of $x $y] px py
  xschem callback .drw $::BP $px $py 0 1 0 $st
  xschem callback .drw $::BR $px $py 0 1 0 $st
  if {$::HAVEX} { update idletasks }
}
if {[catch {
  xschem bind button 1 ctrl+alt+shift canvas select.same_net_by_label
  xschem bind button 1 ctrl+alt canvas select.same_net_by_label_add
} berr]} {
  puts "skip: N2162-S1 S2 S3 the same-net chords (they could not be bound here: $berr)"
} else {
  xhair 1 1 2
  quiet
  chord 50 24.5 13
  set a [selkeys]
  quiet
  chord 50 45.8 13
  set b [selkeys]
  quiet
  check "N2162-S1 the chord that selects the whole net under the cursor: with the crosshair on wire 0 (the\
 pointer beside it) the net of wire 0, with the crosshair on nothing (the pointer on wire 1) nothing" \
    [expr {$a eq {wire#0} && $b eq {}}] "(=> {$a} / {$b})"
  xschem select wire 1
  chord 50 24.5 12
  set a [selkeys]
  quiet
  check "N2162-S2 its adding twin, wire 1 selected: the net of wire 0, under the crosshair, is added" \
    [expr {$a eq {wire#0 wire#1}}] "(=> {$a})"
  xhair 0
  chord 50 24.5 13
  set a [selkeys]
  quiet
  chord 50 45.8 13
  set b [selkeys]
  quiet
  check "N2162-S3 WITHOUT the crosshair the chord reads the raw pointer, as before" \
    [expr {$a eq {} && $b eq {wire#1}}] "(=> {$a} / {$b})"
  catch {xschem unbind button 1 ctrl+alt+shift canvas}
  catch {xschem unbind button 1 ctrl+alt canvas}
}
}

# ── E: which handle of the taken object is pressed ───────────────────────────────────
band E {
# In this view one snap step is wider than the handle's own zone, so a pointer can be in the grid
# cell of a handle and outside the zone. The crosshair is ON the handle in every row.
set ::cadence_compat 1 ; set ::en_pin_select 0 ; set ::fluid_editing 1
set ds [expr {3.7 * 2 * [xschem get zoom]}]
xhair 1 1 2
quiet
set mid [drag 23 23 -10 0]
putback E1
check "N2162-E1 the crosshair on the free end of wire 0, the pointer 3 units away in the same grid cell, a\
 press and a drag: the END is taken and stretched; no new wire is begun from it" \
  [expr {($mid & 32) && !($mid & 1)}] "(drag: [uiname $mid]; the handle's zone is +-[format %.2f $ds] units)"
xhair 0
set mid [drag 20.1 20.1 -10 0] ; putback E2
set mid2 [drag 22.5 20.3 -10 0] ; putback E2
check "N2162-E2 WITHOUT the crosshair the pointer decides, as before: on the end the end is stretched, on\
 the wire 2.5 units from the end a new wire is begun" \
  [expr {($mid & 32) && !($mid & 1) && ($mid2 & 1)}] "(on the end: [uiname $mid]; beside it: [uiname $mid2])"
xhair 1 1 2
drag 32.6 102.6 -10 0
set a [list [at 60 115] [at 20 115]]
putback E3
check "N2162-E3 the crosshair on a corner of the box, the pointer inside the box in the same grid cell, a\
 press and a drag to the left: the CORNER is stretched (the right edge stays), the box is not moved whole" \
  [expr {[lindex $a 0] ne {} && [lindex $a 1] ne {}}] "(right edge still at x=60: '[lindex $a 0]'; left edge now at x=20: '[lindex $a 1]')"
drag 57.4 122.6 10 0
set a [list [at 30 115] [at 70 115]]
putback E4
check "N2162-E4 the crosshair on the right edge of the box, the pointer inside the box: the EDGE is stretched\
 (the left edge stays)" [expr {[lindex $a 0] ne {} && [lindex $a 1] ne {}}] "(left edge still at x=30: '[lindex $a 0]'; right edge now at x=70: '[lindex $a 1]')"
drag 22.6 142.6 -10 0
set a [list [at 75 140] [at 12 140]]
putback E5
check "N2162-E5 the crosshair on an end of the line, the pointer beside it: the END is stretched (the other\
 end stays)" [expr {[lindex $a 0] ne {} && [lindex $a 1] ne {}}] "(near the other end, (75,140): '[lindex $a 0]'; at (12,140): '[lindex $a 1]')"
drag 44.5 90.4 0 -10
set a [list [at 20 80] [at 60 80] [at 30 80]]
putback E6
check "N2162-E6 the crosshair on the middle point of the polygon, the pointer 4.5 units beside it: that POINT\
 is moved (the two ends stay)" [expr {[lindex $a 0] ne {} && [lindex $a 1] ne {} && [lindex $a 2] ne {}}] \
  "(at the ends (20,80) '[lindex $a 0]' (60,80) '[lindex $a 1]'; on the flattened polygon (30,80) '[lindex $a 2]')"
# the angles (every 15 degrees) of the arc's own circle at which the arc is found
proc arc_cover {} {
  set o {}
  for {set g 0} {$g < 360} {incr g 15} {
    if {[at [expr {40 + 20 * cos($g * acos(-1) / 180)}] [expr {170 - 20 * sin($g * acos(-1) / 180)}]] ne {}} { lappend o $g }
  }
  return $o
}
set c0 [arc_cover]
drag 62.6 172.6 0 10
set a [list [at 54.14 155.86] [at 54.14 165.86] [arc_cover]]
putback E7
check "N2162-E7 the crosshair on the start of the arc, the pointer beside it: that END of the arc is turned\
 (the arc stays on its circle and covers other angles of it), the arc is not moved whole" \
  [expr {[lindex $a 0] ne {} && [lindex $a 1] eq {} && [lindex $a 2] ne $c0 && $c0 ne {}}] \
  "(the arc's old middle (54.1,155.9): '[lindex $a 0]'; where a whole move would put it (54.1,165.9): '[lindex $a 1]'; angles covered before {$c0}, after {[lindex $a 2]})"
xhair 0
drag 20.1 140.1 -10 0
set a [at 75 140]
putback E8
drag 23 140.3 -10 0
set b [at 75 140]
putback E8
drag 38 89 0 -10
set c [at 20 80]
putback E8
drag 44.5 87.75 0 -10
set d [at 20 80]
putback E8
check "N2162-E8 WITHOUT the crosshair the pointer decides, as before: on the line's end the end is stretched,\
 on the line 3 units from it the line is moved whole; on the polygon's point the point is moved, on the\
 polygon 4.5 units from it the polygon is moved whole" \
  [expr {$a ne {} && $b eq {} && $c ne {} && $d eq {}}] "(line: '$a' / '$b'; polygon: '$c' / '$d')"
check "N2162-E9 after each of these rows the wires and the shapes are back where they were" \
  [expr {$NOTBACK eq {}}] "(not back after: {$NOTBACK})"
set ::cadence_compat 0
}

# ── W: a snapped wire goes to the pin the Shift-moved crosshair shows ─────────────────
band W {
# With `snap_cursor` off, Shift moves the CROSSHAIR to the nearest pin, looking from the pointer's
# snap point; the key W begins a wire at the nearest pin. Here the pointer at (96,14) is nearest
# the pin of R1 at (95,25), and its snap point (100,10) is nearest the pin of the label l2 at
# (110,0). (Two pins, not a wire's end: the search offers the second end of a wire only when
# its first end is in view too.)
set keep_snapc [expr {[info exists ::snap_cursor] ? $::snap_cursor : 0}]
set ::cadence_compat 0
xschem zoom_box 60 -30 140 60
if {$HAVEX} { update idletasks }
proc snapwire_start {} {
  quiet
  motion 96 14 $::SHIFT
  keyat 96 14 87 $::SHIFT                         ;# the key W: a wire from the nearest pin
  set u [xschem get ui_state]
  motion 90 40
  press 90 40 ; release 90 40
  quiet
  set ends {}
  foreach w [wires_now] { if {$w ni $::W2} { lassign $w a b c d ; lappend ends "$a,$b" "$c,$d" } }
  for {set i 0} {$i < 4 && [wires_now] ne $::W2} {incr i} { xschem undo ; quiet }
  return [list [expr {($u & 1) != 0}] [expr {{110,0} in $ends}] [expr {{95,25} in $ends}]]
}
set ::snap_cursor 0
xhair 1 1 2
set a [snapwire_start]
check "N2162-W1 the snap cursor off, Shift held, the pointer nearest the pin of R1 and the crosshair (moved\
 by Shift to the pin nearest the pointer's snap point) on the pin of the label l2: the key W begins the\
 wire at the label's pin, where the crosshair is" [expr {$a eq {1 1 0}}] \
  "(a wire begun, an end of the piece put down on the label's pin, one on the pin of R1: {$a}; [snapis 96 14 100 10])"
xhair 0
set b [snapwire_start]
set ::snap_cursor 1
xhair 1 1 2
set c [snapwire_start]
check "N2162-W2 WITHOUT the crosshair, and with the snap cursor ON (the diamond is the aid, and it looks from\
 the pointer), the wire begins at the pin of R1, nearest the pointer, as before" \
  [expr {$b eq {1 0 1} && $c eq {1 0 1}}] "(a wire begun, an end on the label's pin, an end on the pin of R1; no crosshair: {$b}; snap cursor on: {$c})"
check "N2162-W3 after these rows the wires are back as they were" [expr {[wires_now] eq $W2}] "([xschem get wires] wires)"
set ::snap_cursor $keep_snapc
fixture_view
}

# ── T: Ctrl and a click on a launcher leaves nothing selected ────────────────────────
band T {
xschem setprop wire 0 tclcommand {incr ::n2162_ran}
xhair 1 1 2
quiet
set ::n2162_ran 0
click 50 24.5 $CTRL
set n [llength [selkeys]]
check "N2162-T1 Ctrl and a click with the crosshair on a wire that carries a command, the pointer beside it:\
 the command runs once and the wire is not left selected" [expr {$::n2162_ran == 1 && $n == 0}] \
  "(ran $::n2162_ran time(s); selected after: $n)"
quiet
xhair 0
set ::n2162_ran 0
click 50 21 $CTRL
set n [llength [selkeys]]
check "N2162-T2 WITHOUT the crosshair, the pointer on the wire: the same, as before" \
  [expr {$::n2162_ran == 1 && $n == 0}] "(ran $::n2162_ran time(s); selected after: $n)"
quiet
xschem setprop wire 0 tclcommand
unset -nocomplain ::n2162_ran
}

# ── C: `xschem closest_object` names the object the hover outline is on ──────────────
band C {
xhair 1 1 2
motion 50 24.5 ; set a [xschem closest_object]
motion 50 45.8 ; set b [xschem closest_object]
check "N2162-C1 `xschem closest_object` with the crosshair on wire 0 (the pointer beside it) names wire 0,\
 with the crosshair on nothing (the pointer on wire 1) names nothing" \
  [expr {[lindex $a 0] eq {wire} && [lindex $a 2] == 0 && $b eq {nosel}}] "(=> '$a' / '$b')"
xhair 0
motion 50 24.5 ; set a [xschem closest_object]
motion 50 45.8 ; set b [xschem closest_object]
check "N2162-C2 WITHOUT the crosshair it reads the raw pointer, as before" \
  [expr {$a eq {nosel} && [lindex $b 0] eq {wire} && [lindex $b 2] == 1}] "(=> '$a' / '$b')"
}

# ── Z: a curve is not taken because the POINTER is on one of its control points ──────
band Z {
xhair 1 1 2
quiet
motion 421 -254
set shown [hov]
click 421 -254
set n [xschem get lastsel]
quiet
check "N2162-Z1 the pointer on a control point of a curve (the point is off the curve), the crosshair 5 units\
 away on nothing: a click takes nothing[expr {$HAVEX ? { and no hover outline is on} : {}}]" \
  [expr {$n == 0 && $shown eq {}}] "(selected: $n; outline: '$shown')"
xhair 0
click 421 -254
set n [xschem get lastsel]
quiet
check "N2162-Z2 WITHOUT the crosshair the click with the pointer on the control point takes the curve, as before" \
  [expr {$n == 1}] "(selected: $n)"
}

# ── U: the release of a click whose move could not be taken back the short way ───────
band U {
# A plain click on a device whose pin lies on another's pin begins a move and makes a stub wire
# (a step in the undo list). The release with no motion gives the move up. When the undo list
# moved under the click, the give-up reloads the sheet, which takes the selection away, and the
# release selects "what is under the cursor" again: at the one position.
set ::cadence_compat 1
foreach {row on x y} {U1 1 170.3 16 U2 0 170 21} {
  xhair $on $on 2
  quiet
  set nw0 [xschem get wires]
  motion $x $y
  press $x $y
  xschem push_undo                                ;# the undo list moves while the button is down
  release $x $y
  set s [selkeys]
  set U($row) [list {} $s [expr {[xschem get wires] - $nw0}]]
  quiet
}
check "N2162-U1 a click with the crosshair on resistor R3 (its pin on R4's pin), the pointer just above its\
 box, the undo list moved while the button was down: after the release R3 is selected again and no stub\
 wire is left" [expr {[lindex $U(U1) 1] eq $R3KEY && [lindex $U(U1) 2] == 0}] \
  "(selected after the release {[lindex $U(U1) 1]}, R3 is $R3KEY; wires more than before: [lindex $U(U1) 2])"
check "N2162-U2 WITHOUT the crosshair, the pointer on R3: the same, as before" \
  [expr {[lindex $U(U2) 1] eq $R3KEY && [lindex $U(U2) 2] == 0}] \
  "(selected after the release {[lindex $U(U2) 1]}; wires more: [lindex $U(U2) 2])"
# The same releases after a pointer that moved a pixel or two with the button down: under the
# drag threshold, so the gesture is still a click, but across the middle between two snap points,
# so at the release the crosshair stands one snap step from where the press was made. The release
# asks the place of the PRESS.
# two pixels of the column of sheet x, one or two apart: the first nearest the grid row y1, the
# second nearest the row above it
proc jitter_px {x y1} {
  lassign [px_of $x [expr {$y1 - 5.0}]] px pm
  foreach d {1 2} {
    for {set a [expr {$pm + 3}]} {$a >= $pm - 3} {incr a -1} {
      xschem callback .drw $::MOTION $px $a 0 0 0 0
      if {[xschem get mousey_snap] != $y1} continue
      xschem callback .drw $::MOTION $px [expr {$a - $d}] 0 0 0 0
      if {[xschem get mousey_snap] == $y1 - 10} { return [list $px $a [expr {$a - $d}]] }
    }
  }
  return {}
}
xhair 1 1 2
quiet
set nw0 [xschem get wires]
set j [jitter_px 170.3 20]
set s {(no two such pixels in this view)} ; set dw -1
if {$j ne {}} {
  lassign $j px pa pb
  xschem callback .drw $::MOTION $px $pa 0 0 0 0
  xschem callback .drw $::BP $px $pa 0 1 0 0
  xschem push_undo
  xschem callback .drw $::MOTION $px $pb 0 0 0 $::B1MASK
  xschem callback .drw $::BR $px $pb 0 1 0 $::B1MASK
  set s [selkeys] ; set dw [expr {[xschem get wires] - $nw0}]
}
quiet
check "N2162-U3 the click of U1 with the pointer moved [expr {$j eq {} ? {?} : [lindex $j 1] - [lindex $j 2]}] pixel(s) while the button was down, to\
 where the crosshair is one snap step above resistor R3, on nothing: after the release R3, which the PRESS\
 took, is selected again and no stub wire is left" [expr {$j ne {} && $s eq $R3KEY && $dw == 0}] \
  "(pixels {$j}; selected after the release {$s}, R3 is $R3KEY; wires more than before: $dw)"
xschem setprop wire 0 tclcommand {incr ::n2162_ran}
set ::n2162_ran 0
set j [jitter_px 50.3 20]
if {$j ne {}} {
  lassign $j px pa pb
  xschem callback .drw $::MOTION $px $pa 0 0 0 $CTRL
  xschem callback .drw $::BP $px $pa 0 1 0 $CTRL
  xschem callback .drw $::MOTION $px $pb 0 0 0 [expr {$CTRL | $::B1MASK}]
  xschem callback .drw $::BR $px $pb 0 1 0 [expr {$CTRL | $::B1MASK}]
}
set s [selkeys]
check "N2162-U4 Ctrl and a click with the crosshair on a wire that carries a command, the pointer moved\
 a pixel or two while the button was down to where the crosshair is one snap step off the wire: the\
 command of the wire the PRESS took runs once and the wire is not left selected, as with no motion" \
  [expr {$j ne {} && $::n2162_ran == 1 && $s eq {}}] \
  "(pixels {$j}; the command ran $::n2162_ran time(s); selected after the release {$s})"
quiet
# the same in the stock interface (no Cadence-style gestures): the press selects the launcher, the
# release runs it and takes it off the selection again
set ::cadence_compat 0
set keep_ii_u [xschem get intuitive_interface]
xschem set intuitive_interface 0
set ::n2162_ran 0
set j [jitter_px 50.3 20]
if {$j ne {}} {
  lassign $j px pa pb
  xschem callback .drw $::MOTION $px $pa 0 0 0 $CTRL
  xschem callback .drw $::BP $px $pa 0 1 0 $CTRL
  xschem callback .drw $::MOTION $px $pb 0 0 0 [expr {$CTRL | $::B1MASK}]
  xschem callback .drw $::BR $px $pb 0 1 0 [expr {$CTRL | $::B1MASK}]
}
set s [selkeys]
check "N2162-U6 the same click in the stock interface: the command runs once and the wire is not left\
 selected" [expr {$j ne {} && $::n2162_ran == 1 && $s eq {}}] \
  "(pixels {$j}; the command ran $::n2162_ran time(s); selected after the release {$s})"
xschem set intuitive_interface $keep_ii_u
set ::cadence_compat 1
quiet
xschem setprop wire 0 tclcommand
unset -nocomplain ::n2162_ran
xhair 0
quiet
set nw0 [xschem get wires]
lassign [px_of 170 21] px pa
xschem callback .drw $::MOTION $px $pa 0 0 0 0
xschem callback .drw $::BP $px $pa 0 1 0 0
xschem push_undo
xschem callback .drw $::MOTION $px [expr {$pa - 1}] 0 0 0 $::B1MASK
xschem callback .drw $::BR $px [expr {$pa - 1}] 0 1 0 $::B1MASK
set s [selkeys] ; set dw [expr {[xschem get wires] - $nw0}]
quiet
check "N2162-U5 WITHOUT the crosshair, the pointer on R3 and moved one pixel while the button was down:\
 R3 is selected after the release and no stub wire is left, as before" [expr {$s eq $R3KEY && $dw == 0}] \
  "(selected after the release {$s}; wires more: $dw)"
set ::cadence_compat 0
set ::fluid_editing $keep_fluid
}

# ── R: what the session log says of such a pick, run again, picks the same ───────────
band R {
if {$LOGFN eq {} || ![file exists $LOGFN]} {
  puts "skip: N2162-R2 the line of a Ctrl and right button pick in the session log (needs the session log: run with --logdir)"
} else {
  xhair 1 1 2
  quiet
  xschem set cadsnap 10
  set n0 [llength [loglines]]
  b3 50 45.8 $CTRL
  set took1 [selkeys]
  xschem set cadsnap 10                           ;# a line of its own: a held line reaches the file
  set lines1 {}
  foreach l [lrange [loglines] $n0 end] { if {[string match {xschem select_at *} $l]} { lappend lines1 $l } }
  quiet
  set n1 [llength [loglines]]
  b3 50 24.5 $CTRL
  set took2 [selkeys]
  xschem set cadsnap 10
  set line {}
  foreach l [lrange [loglines] $n1 end] { if {[string match {xschem select_at *} $l]} { set line $l } }
  quiet
  set again {}
  if {$line ne {}} { catch {uplevel #0 $line} ; set again [selkeys] }
  quiet
  check "N2162-R2 Ctrl and the right button with the crosshair on nothing (the pointer on wire 1) selects nothing\
 and writes no pick into the session log; with the crosshair on wire 0 its line, run again, selects wire 0" \
    [expr {$took1 eq {} && $lines1 eq {} && $took2 eq {wire#0} && $again eq {wire#0}}] \
    "(first: took {$took1}, lines {$lines1}; second: took {$took2}, the line {$line} took {$again})"
}
}

# ── O: a wire END that lies off the snap grid, the wire selected, the pointer ON the end ──
# The crosshair cannot stand on such an end: it stands on a grid point, here 5 units from the
# end, which is farther than a handle reaches and nearer than a press picks from. So with the
# crosshair the press takes the WIRE the crosshair is on and the drag moves it whole; the end
# itself is reached with a finer snap (row K3's key) or with a rectangle. Without the crosshair
# the pointer is on the end and the end is taken, as before.
proc has_wire {w x1 y1 x2 y2} {
  foreach c $w {
    lassign $c a b c2 d
    if {($a == $x1 && $b == $y1 && $c2 == $x2 && $d == $y2) || ($a == $x2 && $b == $y2 && $c2 == $x1 && $d == $y1)} { return 1 }
  }
  return 0
}
band O {
set ::cadence_compat 1 ; set ::en_pin_select 0
set keep_fluid_o [expr {[info exists ::fluid_editing] ? $::fluid_editing : 1}]
set ::fluid_editing 1
xschem set cadsnap 10
xhair 0
quiet
xschem wire 500 -100 500 -205
xschem unselect_all
set WO [lsort [wires_now]]
xschem zoom_box 380 -330 620 -30
for {set i 0} {$i < 24 && [xschem get zoom] > 0.66} {incr i} { xschem zoom_in }
for {set i 0} {$i < 24 && [xschem get zoom] < 0.43} {incr i} { xschem zoom_out }
if {$HAVEX} { update idletasks }
set five [expr {5.0 / [xschem get zoom]}]
check "N2162-O0 in this view the 5 sheet units from the wire's end to the nearest grid point are more pixels\
 than a handle reaches (7.4) and fewer than a press picks from (12 times the scaling)" \
  [expr {$five > 7.4 && $five < 12.0 * $tks}] "(5 units = [format %.1f $five] pixels; zoom [xschem get zoom]; scaling $tks)"
foreach {row on} {O1 1 O2 0} {
  xhair $on $on 2
  quiet
  click 500 -150
  set s0 [selkeys]
  set snap [snapped 500 -205]
  set mid [drag 500 -205 30 0]
  set w [lsort [wires_now]]
  set O($row) [list $s0 $snap [uiname $mid] $w]
  quiet
  for {set i 0} {$i < 4 && [lsort [wires_now]] ne $WO} {incr i} { xschem undo ; quiet }
}
lassign $O(O1) s0 snap mid w
check "N2162-O1 the wire selected, the pointer exactly ON its off-grid end, the crosshair on the grid point\
 beside the end, a press and a drag of 30 units to the right: the WIRE the crosshair is on is moved whole;\
 its end is not taken by itself" \
  [expr {[llength $s0] == 1 && [has_wire $w 530 -100 530 -205] && ![has_wire $w 500 -100 500 -205] && [llength $w] == [llength $WO]}] \
  "(selected before the press {$s0}; the crosshair at {$snap}; drag: $mid; wires: [llength $WO] before, [llength $w] after;\
 at x=530 whole: [has_wire $w 530 -100 530 -205]; still at x=500: [has_wire $w 500 -100 500 -205])"
lassign $O(O2) s0 snap mid w
check "N2162-O2 WITHOUT the crosshair the same press takes the END under the pointer and the drag stretches\
 it; the wire's other end stays, as before" \
  [expr {[llength $s0] == 1 && ![has_wire $w 530 -100 530 -205] && [lsort [wires_now]] eq $WO && $w ne $WO}] \
  "(selected before the press {$s0}; drag: $mid; wires after the drag: [llength $w]; moved whole to x=530: [has_wire $w 530 -100 530 -205];\
 new or changed: [lmap c $w {expr {$c in $WO ? [continue] : $c}}])"
# the wire of this band is taken away again
xhair 0
quiet
click 500 -150
if {[llength [selkeys]] == 1} { xschem delete }
quiet
set ::cadence_compat 0
set ::fluid_editing $keep_fluid_o
fixture_view
}

# ── Y: the same position under the profile the Cadence-style keys ship in ────────────
# The rows above set `cadence_compat` and `en_pin_select` by hand in a stock session. Here every
# line of src/cadence_style_rc that sets a variable to a number is applied (the crosshair, the
# snap cursor, the persistent command, pin selection, ...), except the ones that reconfigure the
# libraries or the startup. The rc is not sourced: it also rebinds keys and sources helpers.
band Y {
set PROFILE {}
set fd [open [file join $here .. .. src cadence_style_rc] r]
foreach line [split [read $fd] \n] {
  if {![regexp {^set ([a-z_]+) (-?[0-9]+)[ \t]*$} $line -> pn pv]} continue
  if {[string match library_* $pn] || [string match launch_* $pn]} continue
  lappend PROFILE $pn $pv
}
close $fd
set PSAVE {} ; set PNEW {}
foreach {pn pv} $PROFILE { if {[info exists ::$pn]} { lappend PSAVE $pn [set ::$pn] } else { lappend PNEW $pn } }
quiet
fixture_view
foreach {pn pv} $PROFILE { set ::$pn $pv }
set stands [expr {$::draw_crosshair && ($::use_cursor_for_selection || $::crosshair_size == 0)}]
check "N2162-Y0 the profile read from src/cadence_style_rc turns on, by itself, a crosshair that stands for\
 the pointer, the Cadence-style gestures and pin selection" \
  [expr {$stands && $::cadence_compat == 1 && $::en_pin_select == 1}] \
  "(draw_crosshair $::draw_crosshair use_cursor_for_selection $::use_cursor_for_selection crosshair_size $::crosshair_size\
 cadence_compat $::cadence_compat en_pin_select $::en_pin_select; [expr {[llength $PROFILE] / 2}] switches applied)"
quiet
motion 50 24.5
set h1 [hov]
click 50 24.5
set s1 [selkeys]
quiet
motion 50 45.8
set h2 [hov]
click 50 45.8
set s2 [selkeys]
quiet
check "N2162-Y1 under that profile a click with the crosshair on wire 0 and the pointer beside the wire\
 takes wire 0, and a click with the pointer on wire 1 and the crosshair on nothing takes nothing[expr {$HAVEX ? {: what the outline showed before each click} : {}}]" \
  [expr {$s1 eq {wire#0} && $s2 eq {} && (!$HAVEX || ($h1 eq {wire#0} && $h2 eq {}))}] \
  "(first click took {$s1}, outline '$h1'; second took {$s2}, outline '$h2')"
set nwy [xschem get wires]
set mid [drag 23 23 -10 0]
set at12 [at 12 20]
set grabbed [string match wire#* $at12]
quiet
for {set i 0} {$i < 4 && ([xschem get wires] != $nwy || [at 12 20] ne {})} {incr i} { xschem undo ; quiet }
check "N2162-Y2 under that profile a press with the crosshair on the free end of wire 0 and the pointer 3\
 units away, and a drag: the END is taken and stretched; no new wire is begun from it" \
  [expr {($mid & 32) && !($mid & 1) && $grabbed}] "(drag: [uiname $mid]; at (12,20) after the drag: '$at12')"
foreach {pn pv} $PSAVE { set ::$pn $pv }
foreach pn $PNEW { unset -nocomplain ::$pn }
set ::hover_highlight 1 ; set ::flylines 0 ; set ::cadence_compat 0 ; set ::en_pin_select 0
xhair 0
quiet
}

# ── X: two tabs: the position is the window's own ────────────────────────────────────
band X {
if {!$HAVEX} {
  puts "skip: N2162-X1 two tabs (no DISPLAY: there is one sheet and no tab)"
} else {
  xhair 1 1 2
  quiet
  fixture_view
  motion 50 24.5
  set ap1 [xschem get action_pos]
  set w1 [xschem get current_win_path]
  set made [catch {xschem new_schematic create {} [file join $here .. .. xschem_library examples cmos_inv.sch]} mr]
  update
  set w2 [xschem get current_win_path]
  set ap2 {} ; set own2 0 ; set took2 {} ; set h2 {} ; set sel1 -1 ; set back {}
  if {!$made && $w2 ne $w1} {
    xschem zoom_full ; update idletasks
    # a pixel of the second tab where its crosshair is on a device: the first found on a coarse walk
    set px2 {} ; set py2 {}
    for {set py 40} {$py < 400 && $px2 eq {}} {incr py 7} {
      for {set px 40} {$px < 600 && $px2 eq {}} {incr px 7} {
        xschem callback $w2 $::MOTION $px $py 0 0 0 0
        set o [xschem object_at [xschem get mousex_snap] [xschem get mousey_snap]]
        if {$o ne {} && [okey $o] ne [okey [xschem object_at [xschem get mousex] [xschem get mousey]]]} { set px2 $px ; set py2 $py }
      }
    }
    if {$px2 ne {}} {
      xschem callback $w2 $::MOTION $px2 $py2 0 0 0 0 ; update idletasks
      set ap2 [xschem get action_pos]
      set own2 [expr {$ap2 eq [list [xschem get mousex_snap] [xschem get mousey_snap]]}]
      set h2 [hov]
      xschem callback $w2 $::BP $px2 $py2 0 1 0 0
      xschem callback $w2 $::BR $px2 $py2 0 1 0 $::B1MASK
      set took2 [selkeys]
      catch {xschem abort_operation} ; xschem unselect_all
    }
    catch {xschem set modified 0}
    catch {xschem new_schematic switch $w1 {} 0} ; update
    set back [xschem get current_win_path]
    set sel1 [xschem get lastsel]
    set ap1b [xschem get action_pos]
    catch {xschem new_schematic destroy $w2 {} 0} ; update
  }
  check "N2162-X1 a second tab on another sheet: its crosshair's point is the position of a click THERE (the\
 click takes what that tab's outline is on), and back on the first tab the position is the first tab's own,\
 as it was left, with nothing selected" \
    [expr {!$made && $w2 ne $w1 && $ap2 ne {} && $own2 && $ap2 ne $ap1 && $took2 eq [list $h2] && $h2 ne {}
           && $back eq $w1 && $sel1 == 0 && $ap1b eq $ap1}] \
    "(create: $made '$mr'; windows '$w1' '$w2'; first tab's position {$ap1}, second tab's {$ap2} (its own snap point: $own2);\
 outline there '$h2', the click took {$took2}; back on '$back': position {[expr {[info exists ap1b] ? $ap1b : {}}]}, selected $sel1)"
  xhair 0
  quiet
  fixture_view
}
}

# ── I: the picks written in Tcl ask the same position, through ONE getter ────────────
# The Calculator's pick, the results window's pick and plot difference default the coordinates
# of their object and net from `xschem get action_pos`. The PIN RULE (the Calculator's current
# pick and its words, the save and plot prompt's click and its words) is asked at the arrow, with
# or without a crosshair. Which DEVICE the results window's pick then takes is rows K13b of
# test_rdw_window_1245 and C3 of test_rdw_keys_1245, on the sheet of issue 1303.
band I {
fixture_view
set got {}
foreach {on ucs size} {0 0 2   1 1 2   1 0 0   1 0 2} {
  xhair $on $ucs $size
  motion 50 24.5
  set ap [xschem get action_pos]
  lappend got [expr {[llength $ap] != 2 ? {not a pair}
               : ([lindex $ap 0] == [xschem get mousex_snap] && [lindex $ap 1] == [xschem get mousey_snap]) ? {crosshair}
               : ([lindex $ap 0] == [xschem get mousex] && [lindex $ap 1] == [xschem get mousey]) ? {pointer} : {other}}]
}
xhair 0
check "N2162-I1 `xschem get action_pos` answers one pair: the pointer itself with no crosshair, the crosshair's\
 point with a small crosshair that stands for the pointer and with the full-size one, the pointer itself\
 with a small crosshair that an action does not follow" \
  [expr {$got eq {pointer crosshair crosshair pointer}}] "(the four answers: $got)"
# which pair each proc's text reads: the getter for the object and the net of a pick; the pointer
# pair for the PIN RULE of the save and plot prompt and of the Calculator's current pick, which
# reads the arrow with or without a crosshair (a device pin lies on a snap point: at the crosshair
# every click on a wire's end at a device would be that pin)
set bad {} ; set seen 0
foreach {p getter raw} {calc::pick_click 1 1   rdw::pick_click 1 0   ase::ui::pd_click 1 0
                        calc::pick_hover 0 1   ase::ui::sod_click 0 1   ase::ui::sod_prompt_now 0 1} {
  if {[info procs ::$p] eq {}} { catch {auto_load ::$p} }
  if {[info procs ::$p] eq {}} { catch {namespace eval :: [list auto_load $p]} }
  if {[info procs ::$p] eq {}} { lappend bad "$p (not loaded)" ; continue }
  incr seen
  set b [info body ::$p]
  set g [expr {[string first {xschem get action_pos]} $b] >= 0}]
  set r [expr {[string first {xschem get mousex]} $b] >= 0 && [string first {xschem get mousey]} $b] >= 0}]
  if {$g != $getter} { lappend bad "$p ([expr {$g ? {asks} : {does not ask}}] the getter)" }
  if {$r != $raw} { lappend bad "$p ([expr {$r ? {reads} : {does not read}}] the pointer pair)" }
}
check "N2162-I2 the text of the six picks written in Tcl: the three that take an object or a net ask that\
 one getter, and the pointer pair is read only where the pin rule is asked (the Calculator's click\
 reads both)" [expr {$bad eq {} && $seen == 6}] "(seen $seen of 6; not so: {$bad})"

# What each pick HANDS to its hit test on its default path (no coordinates passed), caught by
# stand-ins at the hit tests' callees, not read from the procs' text. The pointer is handed to the
# engine at a few hundred pixels of the fixture; at each, every pick is called for real.
#   the Calculator's click: the place of its net (ase::ui::sod_net_at), and for a current the
#     place of its pin rule (calc::pick_imeasure)
#   the Calculator's words: the place of the pin rule (ase::ui::sod_terminal_at)
#   the results window's click: rdw::_pick_at
#   the save and plot prompt's click: the place of its pin rule; its words: ase::ui::sod_prompt_text
#   plot difference's click: ase::ui::pd_pick
set ::N2162_STOOD {}
proc standin {name arglist body} {
  if {[info procs ::$name] ne {}} {
    set keep "::[namespace qualifiers $name]::n2162_real_[namespace tail $name]"
    rename ::$name $keep
    lappend ::N2162_STOOD [list $name $keep]
  } else { lappend ::N2162_STOOD [list $name {}] }
  proc ::$name $arglist $body
}
proc standins_off {} {
  foreach e [lreverse $::N2162_STOOD] {
    lassign $e name keep
    catch {rename ::$name {}}
    if {$keep ne {}} { catch {rename $keep ::$name} }
  }
  set ::N2162_STOOD {}
}
proc whichpair {c sx sy rx ry} {
  if {$c eq {}} { return none }
  lassign $c x y
  set cs [expr {$x == $sx && $y == $sy}] ; set ar [expr {$x == $rx && $y == $ry}]
  return [expr {$cs && $ar ? {both} : $cs ? {crosshair} : $ar ? {arrow} : {other}}]
}
set I3ERR {}
array set I3 {}
unset -nocomplain i3c
if {[catch {
  foreach p {calc::sel_rows calc::pick_kind calc::pick_msg calc::pick_classify ase::ui::sod_net_at ase::ui::sod_terminal_at
             ase::ui::sod_prompt_text ase::ui::pd_pick rdw::_pick_at calc::pick_imeasure} {
    if {[info procs ::$p] eq {}} { catch {auto_load ::$p} }
  }
  set rows [calc::sel_rows]
  set vid [lindex [lindex [lindex $rows 0] 0] 0] ; set iid [lindex [lindex [lindex $rows 1] 0] 0]
  set kinds [list [calc::pick_kind $vid] [calc::pick_kind $iid]]
  standin ase::ui::sod_net_at {x y args} { set ::N2162_CAP(net) [list $x $y] ; error caught }
  standin calc::pick_imeasure {key x y args} { set ::N2162_CAP(imeasure) [list $x $y] ; error caught }
  standin ase::ui::sod_terminal_at {key x y} { set ::N2162_CAP(term) [list $x $y] ; return {caught 1} }
  standin ase::ui::sod_terminal_pick {args} { return }
  standin ase::ui::sod_design_shown {key} { return 1 }
  standin ase::ui::sod_pointer_elsewhere {key} { return 0 }
  standin ase::ui::sod_prompt_text {key x y} { set ::N2162_CAP(prompt) [list $x $y] ; return words }
  standin ase::ui::pd_pick {key x y args} { set ::N2162_CAP(pd) [list $x $y] ; error caught }
  standin ase::echo {args} { return }
  standin rdw::_pick_at {x y} { set ::N2162_CAP(rdw) [list $x $y] ; return {} }
  standin rdw::_ciw {args} { return }
  standin rdw::show {args} { return }
  standin rdw::_refresh_pick_gate {args} { return }
  standin calc::pick_base {args} { return 0 }
  standin calc::pick_echo {args} { return }
  standin calc::pick_end {args} { return }
  standin calc::pick_analysis {args} { return tran }
  standin calc::pick_canvas {args} { return CV }
  standin calc::pick_hover_text {args} { return words }
  set ::ase::ui::sod(K,flavor) probe ; set ::ase::ui::sod(K,diffan) tran ; set ::ase::ui::sod(K,diffindex) 0
  set names {calc_net calc_pin calc_words rdw sod_pin sod_words pd}
  foreach tag {cross none small} {
    foreach n $names { foreach k {none both crosshair arrow other} { set I3($tag,$n,$k) 0 } }
    set I3($tag,places) 0 ; set I3($tag,apart) 0
  }
  # one motion a place (the engine's two pairs are the place's, whatever the crosshair's setting);
  # the three settings are asked at each
  for {set py 12} {$py < 330} {incr py 20} {
    for {set px 12} {$px < 420} {incr px 20} {
      xhair 0
      xschem callback .drw $::MOTION $px $py 0 0 0 0
      set sx [xschem get mousex_snap] ; set sy [xschem get mousey_snap]
      set rx [xschem get mousex] ; set ry [xschem get mousey]
      foreach {tag on ucs size} {cross 1 1 2   none 0 0 2   small 1 0 2} {
        xhair $on $ucs $size
        array set ::N2162_CAP {net {} imeasure {} term {} prompt {} pd {} rdw {}}
        unset -nocomplain ::calc::pick ; array set ::calc::pick [list id $vid design D token K canvas CV]
        catch {calc::pick_click} ; set i3c(calc_net) $::N2162_CAP(net)
        unset -nocomplain ::calc::pick ; array set ::calc::pick [list id $iid design D token K canvas CV]
        catch {calc::pick_click} ; set i3c(calc_pin) $::N2162_CAP(imeasure)
        unset -nocomplain ::calc::pick(hoverat) ::calc::pick(hover)
        set ::N2162_CAP(term) {} ; catch {calc::pick_hover} ; set i3c(calc_words) $::N2162_CAP(term)
        unset -nocomplain ::calc::pick
        catch {rdw::pick_click} ; set i3c(rdw) $::N2162_CAP(rdw)
        set ::N2162_CAP(term) {} ; unset -nocomplain ::ase::ui::sod(K,mode)
        catch {ase::ui::sod_click K} ; set i3c(sod_pin) $::N2162_CAP(term)
        unset -nocomplain ::ase::ui::sod(K,promptat) ::ase::ui::sod(K,prompttext)
        catch {ase::ui::sod_prompt_now K} ; set i3c(sod_words) $::N2162_CAP(prompt)
        unset -nocomplain ::ase::ui::sod(K,difffirst) ::ase::ui::sod(K,done)
        catch {ase::ui::pd_click K} ; set i3c(pd) $::N2162_CAP(pd)
        incr I3($tag,places)
        if {$sx != $rx || $sy != $ry} { incr I3($tag,apart) }
        foreach n $names { incr I3($tag,$n,[whichpair $i3c($n) $sx $sy $rx $ry]) }
      }
    }
  }
} I3ERR]} { set I3ERR "raised: $I3ERR" } else { set I3ERR {} }
standins_off
catch {unset ::calc::pick}
catch {array unset ::ase::ui::sod K,*}
catch {unset ::N2162_CAP}
xhair 0
quiet
# every place of a setting: the pick handed its hit test the pair named (or the two pairs are one)
proc i3_all {tag n want} {
  upvar #0 I3 I3
  if {![info exists I3($tag,places)] || $I3($tag,places) == 0} { return 0 }
  return [expr {$I3($tag,$n,$want) + $I3($tag,$n,both) == $I3($tag,places) && $I3($tag,$n,$want) > 0}]
}
proc i3_say {tag} {
  upvar #0 I3 I3
  if {![info exists I3($tag,places)]} { return {(not run)} }
  set o "$I3($tag,places) places, the arrow off the crosshair's point at $I3($tag,apart):"
  foreach n {calc_net calc_pin calc_words rdw sod_pin sod_words pd} {
    append o " $n"
    foreach k {crosshair arrow other none} { if {$I3($tag,$n,$k)} { append o " $k=$I3($tag,$n,$k)" } }
    append o ";"
  }
  return $o
}
check "N2162-I3 with a crosshair that stands for the pointer, each pick called for real on its default path at a\
 few hundred places: the Calculator's click, the results window's click and plot difference's click hand the\
 CROSSHAIR's point to the test of their object or net; the pin rule (the Calculator's current pick and its\
 words, the save and plot prompt's click and its words) is handed the ARROW" \
  [expr {$I3ERR eq {} && $kinds eq {voltage current} && $I3(cross,places) >= 300 && $I3(cross,apart) >= 200
         && [i3_all cross calc_net crosshair] && [i3_all cross rdw crosshair] && [i3_all cross pd crosshair]
         && [i3_all cross calc_pin arrow] && [i3_all cross calc_words arrow] && [i3_all cross sod_pin arrow]
         && [i3_all cross sod_words arrow]}] "($I3ERR; selector kinds {[expr {[info exists kinds] ? $kinds : {}}]}; [i3_say cross])"
set ok 1
foreach tag {none small} { foreach n {calc_net calc_pin calc_words rdw sod_pin sod_words pd} { if {![i3_all $tag $n arrow]} { set ok 0 } } }
check "N2162-I4 WITHOUT a crosshair, and with a small crosshair that an action does not follow, every one of\
 them is handed the arrow, as before" [expr {$I3ERR eq {} && $ok}] "(none: [i3_say none] // small: [i3_say small])"
}

} err]} {
  puts "FATAL-ERR: $err"
  catch {puts $::errorInfo}
  incr fail
}
catch {xschem abort_operation}
catch {xschem unselect_all}
foreach v [array names keep] { if {$keep($v) ne {}} { set ::$v $keep($v) } }
catch {xschem set cadsnap $keep(cadsnap)}
catch {xschem set modified 0}
catch {xschem clear force schematic}
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
  exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
