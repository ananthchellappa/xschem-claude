# Issue 2305: a pin answers no further than one grid step of the sheet from itself: ten units,
# or the sheet's snap step where that is larger.
#
# With pin selection on (`en_pin_select 1`, the intuitive interface) a plain press looks for a
# PIN before it takes the object under it, and the dashed hover outline shows what that press
# takes (issue 2223). Both ask one function, pins_in_pick_radius() (src/findnet.c). A pin
# answered within a distance of the SCREEN (12 pixels times the display's scaling), which does
# not shrink when the drawing does: on a sheet seen from far away it reached from a small
# device's pin to its middle, and a click on the middle of the device took a pin. The reach is
# now the smaller of the screen's distance and one snap step of the sheet, where a snap step
# counts as ten units at least (the `cadsnap` of the window asked; a snap finer than ten units
# does not shrink the reach); the pin's own drawn square still answers.
#
#   P    both arms   the fixture is what the rows assume: three device sizes, three zooms
#   R    both arms   the one rule read through `xschem pin_at`: the pin's point, one grid step
#                    from it, just past it, the device's middle, the pin's own wide square; a
#                    snap coarser and a snap finer than ten units
#   B    both arms   the press on the middle of a small device seen from far away takes the
#                    device; on the pin it takes the pin (display: the outline says the same)
#   W    both arms   the walk: places laid over each device at each zoom; no place further than
#                    ten units from a pin takes it, every place nearer than the reach does, and
#                    zoomed in the reach is the screen's distance as before (display: the
#                    outline is on what the click takes, at every place)
#   X    both arms   a crosshair that stands for the pointer: the snap points that take a pin
#   S    both arms   pin selection off: the one snap point where a press begins a wire
#   N    both arms   one key further on: the Delete key, `u`, the redo, `u`; the key `q` (display)
#   D    both arms   the other doors of the one rule: Shift and a click, the deselect mode,
#                    `xschem select_same_net` at a place; a net label; a pin off a coarse snap;
#                    a read-only window; a device turned and flipped
#   K    both arms   a sheet of the tree under a snap coarser than ten units: every pin that the
#                    screen's distance alone lets a snap point take is taken by a snap point
#   L    --logdir    the click's line in the session log, given again here and in a fresh xschem
#
# Controls: rows that hold what the bound must NOT change, and so print the same line with and
# without it: P1, P2, P9 (the fixture), R3 (the pin's own square), R5, W7, W8, W9, X3 (zoomed in
# the screen's distance is the rule), B3 (a click on a pin), B5 (a drag from a pin), S1 (pin
# selection off).
#
# Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_pin_reach_one_grid_step_2305
#
# The suite edits the untitled sheet of its session: the autosave is off for the run, so no
# `untitled~.sch` is left in the startup folder. Its places are worked out in sheet units from
# the zoom it sets itself, whatever size the window came up in.
set ::autosave_backup 0
set here [file normalize [file dirname [info script]]]
source [file join $here scratch.tcl]
set HAVEX [expr {[info exists ::has_x] && [info commands winfo] ne {}}]
if {$HAVEX} { catch {wm geometry . {}} ; update ; catch {focus -force .drw} ; update idletasks }

set fail 0
set npass 0
# (the launchers print only a red row's line: with C2305_OUT set every row's line goes to that file too)
proc check {name ok {detail {}}} {
  set line "[expr {$ok ? {ok:  } : {FAIL:}}] $name $detail"
  if {$ok} { incr ::npass } else { incr ::fail }
  puts $line ; flush stdout
  if {[info exists ::env(C2305_OUT)]} { catch { set fd [open $::env(C2305_OUT) a] ; puts $fd $line ; close $fd } }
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
proc click {x y} { motion $x $y ; press $x $y ; release $x $y }
proc key {x y ks {state 0}} {
  lassign [px_of $x $y] px py
  xschem callback .drw 2 $px $py $ks 0 0 $state
  if {$::HAVEX} { update idletasks }
}
proc quiet {} { catch {xschem abort_operation} ; xschem unselect_all ; if {$::HAVEX} { update idletasks } }
# a press at (x,y) and a drag by (dx,dy) in six steps; returns what is in hand in mid drag. The
# gesture is then GIVEN UP before the button comes up, so no wire is left and no device moved.
proc drag_kind {x y dx dy} {
  motion $x $y
  press $x $y
  for {set i 1} {$i <= 6} {incr i} { motion [expr {$x + $dx * $i / 6.0}] [expr {$y + $dy * $i / 6.0}] $::B1MASK }
  set u [xschem get ui_state]
  catch {xschem abort_operation}
  release [expr {$x + $dx}] [expr {$y + $dy}]
  catch {xschem abort_operation}
  xschem unselect_all
  return [expr {($u & 32) ? {MOVE} : (($u & 16) ? {RECT} : (($u & 1) ? {WIRE} : "OTHER$u"))}]
}
# what is named, by what a designer sees: `R1` for a device, `R1.P` for a pin of it (the pin's
# name from the list the fixture holds, by its place in the symbol)
proc iname {i} { return [xschem getprop instance $i name] }
proc pinname {i c} { return [lindex $::PINS([iname $i]) [expr {3 * $c}]] }
proc okey {d} {
  if {$d eq {}} { return {} }
  if {[llength $d] == 4} { lassign $d t i c } else { set t [dict get $d type] ; set i [dict get $d index] ; set c [dict get $d layer] }
  if {$t eq {instance}} { return [iname $i] }
  if {$t eq {pin}} { return "[iname $i].[pinname $i $c]" }
  return "$t#$i/$c"
}
proc hov {} { return [okey [xschem hover]] }
proc pinkey {x y} { set p [xschem pin_at $x $y] ; return [expr {$p eq {} ? {} : "[lindex $p 2].[lindex $p 3]"}] }
proc selkeys {} { set o {} ; foreach d [xschem selection] { lappend o [okey $d] } ; return [lsort $o] }
proc names {} { set o {} ; for {set i 0} {$i < [xschem get instances]} {incr i} { lappend o [iname $i] } ; return [lsort $o] }
# the crosshair's states: off; on and standing for the pointer
proc xhair {on {ucs 0} {size 2}} { set ::draw_crosshair $on ; set ::use_cursor_for_selection $ucs ; set ::crosshair_size $size }
# the view: T is the screen's pick distance (12 pixels times the display's scaling) in units of
# the sheet. The zoom is SET, not taken from the window's size: the rows hand their events over
# in sheet units, so a place out of view is still a place of the sheet.
proc view {T} {
  xschem origin 0 0 [expr {$T / (12.0 * $::tks)}]
  if {$::HAVEX} { update idletasks ; xschem callback .drw 7 100 100 0 0 0 0 }   ;# EnterNotify: the pointer is in the canvas
  return [expr {12.0 * [xschem get zoom] * $::tks}]
}
proc band {name body} {
  if {[catch {uplevel 1 $body} e]} { check "C2305-$name the rows of this band ran to their end" 0 "(raised: $e)" ; catch {quiet} }
}
proc wfile {f t} { set fd [open $f w] ; puts -nonewline $fd $t ; close $fd }

# The walk. Places laid over the box (x1,y1)-(x2,y2) every `step` units; at each the pointer is
# moved there and a plain click made. Read at each place: where the action is (the arrow, or the
# crosshair's point), what `xschem pin_at` answers there (the read-only door of the one rule),
# the outline (display) and what the click selected. `dev` is the device the box lies over, T
# the screen's distance in this view. Answers a dict:
#   pin dev none other   how many places took a pin, the device, nothing, something else
#   far      places that took a pin from further than `reach` units (and outside its square)
#   missed   places nearer than `reach` to a pin of the device that did not take a pin
#   door     places where the click and `xschem pin_at` do not name the same pin
#   outline  places where the outline was not on what the click took (display)
#   seen     places where an outline was compared
#   snaps    the places of the action at which the pin `want` was taken (for the crosshair rows)
proc walk {dev x1 y1 x2 y2 step reach {want {}}} {
  set r [dict create pin 0 dev 0 none 0 other 0 far {} missed {} door {} outline {} seen 0 snaps {}]
  for {set x $x1} {$x <= $x2} {set x [expr {$x + $step}]} {
    for {set y $y1} {$y <= $y2} {set y [expr {$y + $step}]} {
      quiet
      motion $x $y
      lassign [xschem get action_pos] ax ay
      set door [pinkey $ax $ay]
      set h [expr {$::HAVEX ? [hov] : {-}}]
      press $x $y ; release $x $y
      set s [selkeys]
      set took [lindex $s 0]
      set where "([format %.5g $ax],[format %.5g $ay])"
      if {[llength $s] > 1} { dict incr r other ; dict lappend r door "$where took {$s}" ; continue }
      set ispin [expr {[string first . $took] >= 0}]
      if {$ispin} { dict incr r pin } elseif {$took eq $dev} { dict incr r dev } elseif {$took eq {}} { dict incr r none } else { dict incr r other }
      if {$::HAVEX} { dict incr r seen ; if {$h ne $took} { dict lappend r outline "$where outline '$h' click '$took'" } }
      if {($ispin ? $took : {}) ne $door} { dict lappend r door "$where click '$took' pin_at '$door'" }
      if {$ispin} {
        lassign [split $took .] in pn
        set k [lsearch -exact $::PINS($in) $pn]
        set px [lindex $::PINS($in) [expr {$k + 1}]] ; set py [lindex $::PINS($in) [expr {$k + 2}]]
        set d [expr {hypot($ax - $px, $ay - $py)}]
        set half $::HALF($in)
        if {$d > $reach + 1e-3 && !(abs($ax - $px) <= $half && abs($ay - $py) <= $half)} { dict lappend r far "$where took $took from [format %.4g $d]" }
        if {$took eq $want} { dict lappend r snaps [list [expr {double($ax)}] [expr {double($ay)}]] }
      } else {
        foreach {pn px py} $::PINS($dev) {
          set d [expr {hypot($ax - $px, $ay - $py)}]
          if {$d < $reach - 1e-3} { dict lappend r missed "$where is [format %.4g $d] from $dev.$pn and took '$took'" }
        }
      }
    }
  }
  quiet
  dict set r snaps [lsort -unique [dict get $r snaps]]
  return $r
}
proc few {l} { return "[llength $l][expr {[llength $l] ? ": [join [lrange $l 0 2] { ; }]" : {}}]" }

foreach v {draw_crosshair use_cursor_for_selection crosshair_size cadence_compat en_pin_select flylines hover_highlight
           snap_cursor persistent_command} {
  set keep($v) [expr {[info exists ::$v] ? [set ::$v] : {}}]
}
set keep(cadsnap) [expr {[info exists ::cadsnap] ? $::cadsnap : 10}]
set keep(intuitive) [xschem get intuitive_interface]

if {[catch {

# ── fixture, in memory: nothing is saved ─────────────────────────────────────────────
# pg: the shape of a pass gate, four pins 40 and 30 units from its middle. big: a block of 160
# by 120 with eight pins. wide: one pin whose drawn square is 24 units wide (wider than the
# reach on every side). The resistor is the tree's own: two pins 30 units from its middle.
set sd [test_scratch c2305]
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
set kk "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nF {}\nE {}\n"
set t "$head$kk"
append t "L 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\nL 4 -20 -20 20 -20 {}\nL 4 -20 20 20 20 {}\nL 4 0 -30 0 -20 {}\nL 4 0 20 0 30 {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\n"
append t "B 5 37.5 -2.5 42.5 2.5 {name=Z dir=inout}\nB 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 -2.5 -32.5 2.5 -27.5 {name=GP dir=in}\nB 5 -2.5 27.5 2.5 32.5 {name=GN dir=in}\n"
wfile [file join $sd pg2305.sym] $t
set t "$head$kk"
append t "L 4 -80 -60 80 -60 {}\nL 4 -80 60 80 60 {}\nL 4 -80 -60 -80 60 {}\nL 4 80 -60 80 60 {}\n"
set k 0
foreach {px py} {-100 -40 -100 0 -100 40 100 -40 100 0 100 40 0 -80 0 80} {
  append t "B 5 [expr {$px-2.5}] [expr {$py-2.5}] [expr {$px+2.5}] [expr {$py+2.5}] {name=P[incr k] dir=inout}\n"
}
wfile [file join $sd big2305.sym] $t
set t "$head$kk"
append t "L 4 -40 -40 40 -40 {}\nL 4 -40 40 40 40 {}\nL 4 -40 -40 -40 40 {}\nL 4 40 -40 40 40 {}\n"
append t "B 5 -12 -12 12 12 {name=W dir=inout}\n"
wfile [file join $sd wide2305.sym] $t
proc fixture {sd} {
  xschem set_modify 0
  xschem clear force schematic
  xschem set cadsnap 10
  xschem instance res.sym 100 100 0 0 {name=R1 value=1k}
  xschem instance [file join $sd pg2305.sym] 400 100 0 0 {name=XPG}
  xschem instance [file join $sd big2305.sym] 800 100 0 0 {name=XBIG}
  xschem instance [file join $sd wide2305.sym] 1200 100 0 0 {name=XW}
  xschem unselect_all
}
fixture $sd
# each device's pins {name x y ...} in the order of its symbol, and half the side of a pin's square
array set PINS {
  R1   {P 100 70 M 100 130}
  XPG  {Z 440 100 A 360 100 GP 400 70 GN 400 130}
  XBIG {P1 700 60 P2 700 100 P3 700 140 P4 900 60 P5 900 100 P6 900 140 P7 800 20 P8 800 180}
  XW   {W 1200 100}
}
array set HALF {R1 2.5 XPG 2.5 XBIG 2.5 XW 12}
array set MID {R1 {100 100} XPG {400 100} XBIG {800 100}}
set tks [expr {$HAVEX ? [tk scaling] : 1.0}]
set ::hover_highlight 1 ; set ::flylines 0 ; set ::snap_cursor 0 ; set ::persistent_command 0
set ::cadence_compat 1 ; set ::en_pin_select 1
xhair 0
# the three views, by the screen's distance in sheet units: NEAR 6 (zoomed in: the screen's
# distance is the smaller one), MID 18, FAR 30.3 (the distance the full zoom of a bench sheet
# gave on the display where the fault was measured: 1.82 units a pixel, scaling 1.388)
set NEAR 6.0 ; set MIDZ 18.0 ; set FAR 30.3
set REACH 10.0

# ── P: the fixture is what the rows assume ───────────────────────────────────────────
set ok 1 ; set say {}
foreach dev {R1 XPG XBIG XW} {
  foreach {pn px py} $PINS($dev) {
    set got [pinkey $px $py]
    if {$got ne "$dev.$pn"} { set ok 0 ; lappend say "($px,$py) is '$got', not $dev.$pn" }
  }
}
check "C2305-P1 the four devices stand where the rows read them: `xschem pin_at` on each pin's own point names that pin" \
  [expr {$ok && [names] eq {R1 XBIG XPG XW}}] "(devices {[names]}; [few $say])"
set ok 1 ; set say {}
foreach {nm T} [list NEAR $NEAR MID $MIDZ FAR $FAR] {
  set t [view $T] ; lappend say "$nm [format %.4g $t] units = [format %.4g [xschem get zoom]] units a pixel"
  if {abs($t - $T) > 1e-6} { set ok 0 }
}
check "C2305-P2 the three views: the screen's pick distance (12 pixels times the display's scaling $tks) is 6, 18 and\
 30.3 units of the sheet" $ok "([join $say {; }])"

# ── R: the one rule, read through `xschem pin_at` ────────────────────────────────────
band R {
  set bad {} ; set n 0
  foreach {nm T} [list MID $MIDZ FAR $FAR] {
    view $T
    foreach dev {R1 XPG XBIG} {
      foreach {pn px py} $PINS($dev) {
        foreach {dx dy want} {0 0 1   10 0 1   -10 0 1   0 10 1   0 -10 1   7 7 1   10.01 0 0   0 -10.01 0   7.2 7.2 0   12 0 0   0 14 0} {
          set got [expr {[pinkey [expr {$px + $dx}] [expr {$py + $dy}]] eq "$dev.$pn"}]
          incr n
          if {$got != $want} { lappend bad "$nm $dev.$pn at ($dx,$dy): [expr {$got ? {answers} : {does not answer}}]" }
        }
      }
    }
  }
  check "C2305-R1 seen from further away than the reach (the screen's distance 18 and 30.3 units): a pin answers on its\
 own point, exactly ten units from it and at (7,7) from it, and NOT at 10.01, at (7.2,7.2), at 12 or at 14 units, for\
 every pin of the three devices" [expr {$n > 0 && ![llength $bad]}] "($n places asked; wrong: [few $bad])"
  set bad {} ; set n 0
  foreach {nm T} [list MID $MIDZ FAR $FAR] {
    view $T
    foreach dev {R1 XPG XBIG} {
      lassign $MID($dev) mx my ; incr n
      set got [pinkey $mx $my]
      if {$got ne {}} { lappend bad "$nm the middle of $dev answers $got" }
    }
  }
  check "C2305-R2 the middle of each device answers NO pin in the two far views (the resistor's and the pass gate\
 shape's middle are 30 units from their nearest pins)" [expr {$n > 0 && ![llength $bad]}] "($n places asked; wrong: [few $bad])"
  set bad {} ; set n 0
  foreach {nm T} [list NEAR $NEAR MID $MIDZ FAR $FAR 2 2.0] {
    view $T
    foreach {dx dy want} {11 11 1   -11.9 11.9 1   12 -12 1   0 0 1} {
      incr n
      if {([pinkey [expr {1200 + $dx}] [expr {100 + $dy}]] eq {XW.W}) != $want} { lappend bad "$nm ($dx,$dy)" }
    }
  }
  check "C2305-R3 the pin's own square still answers: a pin drawn 24 units wide answers at (11,11), at (-11.9,11.9) and\
 on its corner (12,-12), which are further than ten units from its point, in every view (the screen's distance 2, 6,\
 18 and 30.3 units)" [expr {$n > 0 && ![llength $bad]}] "($n places asked; wrong: [few $bad])"
  set bad {} ; set n 0
  foreach {nm T} [list MID $MIDZ FAR $FAR] {
    view $T
    foreach {dx dy} {13 13   12.5 0   0 -13   14 -14} {
      incr n
      if {[pinkey [expr {1200 + $dx}] [expr {100 + $dy}]] ne {}} { lappend bad "$nm ($dx,$dy) answers [pinkey [expr {1200 + $dx}] [expr {100 + $dy}]]" }
    }
  }
  check "C2305-R4 outside that square and further than ten units from the pin's point (at (13,13), (12.5,0), (0,-13),\
 (14,-14)) the wide pin does not answer in the two far views" [expr {$n > 0 && ![llength $bad]}] "($n places asked; wrong: [few $bad])"
  # zoomed in, the screen's distance is the smaller one and is the rule, as before
  set bad {} ; set n 0
  set t [view $NEAR]
  foreach dev {R1 XPG XBIG} {
    foreach {pn px py} $PINS($dev) {
      foreach {dx dy want} {0 0 1   5.9 0 1   0 -5.9 1   4.2 4.2 1   6.1 0 0   0 6.1 0   4.4 4.4 0   8 0 0   10 0 0} {
        set got [expr {[pinkey [expr {$px + $dx}] [expr {$py + $dy}]] eq "$dev.$pn"}]
        incr n
        if {$got != $want} { lappend bad "$dev.$pn at ($dx,$dy): [expr {$got ? {answers} : {does not answer}}]" }
      }
    }
  }
  check "C2305-R5 zoomed in (the screen's distance 6 units, less than the reach) nothing changes: a pin answers up to 5.9\
 units from its point and NOT at 6.1, at 8 or at 10 units: the smaller of the two distances is the rule" \
    [expr {$n > 0 && ![llength $bad]}] "($n places asked, the screen's distance [format %.4g $t]; wrong: [few $bad])"
  set t1 [view 10.5] ; set a [pinkey 100 80] ; set b [pinkey 100 80.3]
  set t2 [view 9.5] ; set c [pinkey 100 79.4] ; set d [pinkey 100 79.6]
  check "C2305-R6 about where the two distances meet: with the screen's distance 10.5 units a place ten units from the\
 pin answers it and one 10.3 away does not (the reach is ten); with the screen's distance 9.5 a place 9.4 away answers\
 and one 9.6 away does not (the screen's distance is the rule)" \
    [expr {$a eq {R1.P} && $b eq {} && $c eq {R1.P} && $d eq {}}] "(view 10.5: at 10 '$a', at 10.3 '$b'; view 9.5: at 9.4 '$c', at 9.6 '$d')"
  # the snap step of the sheet: one step of it is the bound where it is larger than ten units, a
  # finer one does not shrink the reach, and the screen's distance stays the upper bound. Asked
  # above the resistor's upper pin (100,70), away from its other pin.
  set bad {} ; set n 0
  foreach {nm T snap in out} [list FAR $FAR 20 20 20.01   FAR $FAR 40 30.2 30.4   FAR $FAR 10 10 10.01   FAR $FAR 5 10 10.01 \
                                   FAR $FAR 2.5 10 10.01   MID $MIDZ 20 17.9 18.1   MID $MIDZ 15 15 15.01   NEAR $NEAR 20 5.9 6.1] {
    view $T
    xschem set cadsnap $snap
    set a [pinkey 100 [expr {70 - $in}]] ; set b [pinkey 100 [expr {70 - $out}]]
    incr n
    if {$a ne {R1.P} || $b ne {}} { lappend bad "$nm, snap $snap: at $in '$a', at $out '$b'" }
  }
  # the middle of the resistor, 30 units from its two pins, in the far view
  view $FAR
  xschem set cadsnap 20 ; set m20 [pinkey 100 100] ; quiet ; click 100 100 ; set s20 [selkeys] ; quiet
  xschem set cadsnap 40 ; set m40 [pinkey 100 100]
  # a snap that is no number above ten, put in the variable itself (no event is handed over
  # while it stands there): it counts as ten units
  set odd {}
  foreach v {0 -20 none} { set ::cadsnap $v ; lappend odd [list [pinkey 100 60] [pinkey 100 59.99]] }
  xschem set cadsnap 10
  check "C2305-R7 the sheet's snap step: seen from far away (the screen's distance 30.3 units) a pin answers up to 20 units\
 away under a snap of 20 and not at 20.01; under a snap of 40 up to the screen's distance and no further; under a snap\
 of 10, 5 and 2.5 up to ten units and not at 10.01 (a finer snap does not shrink the reach); in the middle view under a\
 snap of 15 up to 15 units and under a snap of 20 up to the screen's distance of 18; zoomed in (6 units) up to 5.9. The\
 middle of the resistor answers no pin under a snap of 20 and a click there selects the resistor; under a snap of 40\
 it answers the resistor's pin (a stated limit: there the screen's distance is the smaller of the two). A snap\
 variable holding 0, -20 or a word counts as ten units" \
    [expr {$n > 0 && ![llength $bad] && $m20 eq {} && $s20 eq {R1} && $m40 eq {R1.P} && $odd eq {{R1.P {}} {R1.P {}} {R1.P {}}}}] \
    "($n settings asked; wrong: [few $bad]; the middle under a snap of 20: pin_at '$m20', the click selected {$s20}; under a snap of 40: pin_at '$m40';\
 the variable at 0, -20 and a word: at 10 and at 10.01 units {$odd})"
}

# ── B: the press on the middle of a small device, on a pin, and the outline there ────
band B {
  xhair 0
  foreach {id dev} {1 R1 2 XPG} {
    lassign $MID($dev) mx my
    view $FAR
    quiet ; motion $mx $my ; set h [expr {$HAVEX ? [hov] : $dev}] ; click $mx $my ; set s [selkeys] ; quiet
    set k [drag_kind $mx $my 30 12]
    check "C2305-B$id seen from far away (the screen's distance 30.3 units), a click on the MIDDLE of $dev, 30 units from\
 its nearest pins: the click selects $dev, a press and a drag there moves it, and the outline is on $dev" \
      [expr {$s eq [list $dev] && $k eq {MOVE} && $h eq $dev}] "(the click selected {$s}; the drag: $k; the outline '$h'[expr {$HAVEX ? {} : { (no display: not read)}}])"
  }
  set bad {} ; set n 0
  foreach {nm T} [list NEAR $NEAR MID $MIDZ FAR $FAR] {
    view $T
    foreach dev {R1 XPG XBIG} {
      foreach {pn px py} $PINS($dev) {
        quiet ; motion $px $py ; set h [expr {$HAVEX ? [hov] : "$dev.$pn"}] ; click $px $py ; set s [selkeys] ; quiet
        incr n
        if {$s ne [list $dev.$pn] || $h ne "$dev.$pn"} { lappend bad "$nm $dev.$pn: the click selected {$s}, the outline '$h'" }
      }
    }
  }
  check "C2305-B3 a click ON a pin takes that pin, and the outline there is on it, for every pin of the three devices in\
 the three views" [expr {$n > 0 && ![llength $bad]}] "($n pins clicked; wrong: [few $bad])"
  view $MIDZ
  quiet ; motion 100 86 ; lassign [xschem get action_pos] ax ay
  set h [expr {$HAVEX ? [hov] : {R1}}] ; click 100 86 ; set s [selkeys] ; quiet
  set k [drag_kind 100 86 30 12]
  check "C2305-B4 in the middle view (the screen's distance 18 units) a click on the resistor's lead about 16 units from\
 its upper pin takes the resistor, a drag there moves it, and the outline is on the resistor" \
    [expr {$s eq {R1} && $k eq {MOVE} && $h eq {R1} && hypot($ax - 100, $ay - 70) > 10.5 && hypot($ax - 100, $ay - 70) < 18}] \
    "(the place read ($ax,$ay), [format %.4g [expr {hypot($ax - 100, $ay - 70)}]] units from the pin; the click selected {$s}; the drag: $k; the outline '$h')"
  quiet ; set k [drag_kind 100 70 30 -12]
  check "C2305-B5 a press on a pin and a drag still begins a wire from it (the middle view)" [expr {$k eq {WIRE}}] "(the drag: $k)"
}

# ── W: the walk over three devices at three zooms ────────────────────────────────────
band W {
  xhair 0
  set BOX(R1) {78 56 122 144 4} ; set BOX(XPG) {346 56 454 144 6} ; set BOX(XBIG) {686 6 914 194 12}
  set id 0
  foreach {nm T} [list FAR $FAR MID $MIDZ NEAR $NEAR] {
    set t [view $T]
    set reach [expr {$t < $REACH ? $t : $REACH}]
    foreach dev {R1 XPG XBIG} {
      incr id
      set r [walk $dev {*}$BOX($dev) $reach]
      set n [expr {[dict get $r pin] + [dict get $r dev] + [dict get $r none] + [dict get $r other]}]
      check "C2305-W$id $dev in the $nm view (the screen's distance [format %.4g $t] units, the reach [format %.4g $reach]): of the places\
 laid over it none takes a pin from further than the reach, every place nearer than the reach to a pin takes a pin,\
 the click takes the pin `xschem pin_at` names there[expr {$HAVEX ? {, and the outline is on what the click takes at every place} : {}}]" \
        [expr {[dict get $r pin] > 0 && [dict get $r dev] > 0 && ![llength [dict get $r far]] && ![llength [dict get $r missed]]
               && ![llength [dict get $r door]] && ![llength [dict get $r outline]] && (!$HAVEX || [dict get $r seen] == $n)}] \
        "($n places: [dict get $r pin] take a pin, [dict get $r dev] the device, [dict get $r none] nothing, [dict get $r other] something else;\
 from too far: [few [dict get $r far]]; not taken within the reach: [few [dict get $r missed]]; click and pin_at apart: [few [dict get $r door]];\
 outline and click apart: [few [dict get $r outline]] of [dict get $r seen] outlines read)"
      if {[info exists ::env(C2305_MAP)]} { catch { set fd [open $::env(C2305_MAP) a] ; puts $fd "$nm $dev pin [dict get $r pin] dev [dict get $r dev] none [dict get $r none] other [dict get $r other]" ; close $fd } }
    }
  }
}

# ── X: a crosshair that stands for the pointer ───────────────────────────────────────
band X {
  xhair 1 1 2
  set id 0
  foreach {nm T want} [list FAR $FAR {{90.0 70.0} {100.0 60.0} {100.0 70.0} {100.0 80.0} {110.0 70.0}} \
                            MID $MIDZ {{90.0 70.0} {100.0 60.0} {100.0 70.0} {100.0 80.0} {110.0 70.0}} \
                            NEAR $NEAR {{100.0 70.0}}] {
    set t [view $T] ; incr id
    set r [walk R1 74 44 126 96 4 [expr {$t < $REACH ? $t : $REACH}] R1.P]
    set n [expr {[dict get $r pin] + [dict get $r dev] + [dict get $r none] + [dict get $r other]}]
    check "C2305-X$id with a crosshair that stands for the pointer, the $nm view (the screen's distance [format %.4g $t] units):\
 the snap points at which a click takes the resistor's upper pin are [expr {[llength $want] == 1 ? {the pin's own alone} : {the pin's own and its four neighbours}}][expr {$HAVEX ? {, and the outline is on what the click takes at every place} : {}}]" \
      [expr {[dict get $r snaps] eq [lsort -unique $want] && ![llength [dict get $r far]] && ![llength [dict get $r door]] && ![llength [dict get $r outline]]}] \
      "($n places about the pin; the pin was taken with the crosshair at {[dict get $r snaps]}; from too far: [few [dict get $r far]];\
 click and pin_at apart: [few [dict get $r door]]; outline and click apart: [few [dict get $r outline]] of [dict get $r seen] read)"
  }
  xhair 0
}

# ── S: pin selection off: the one snap point where a press begins a wire ─────────────
band S {
  set ::en_pin_select 0
  set bad {} ; set n 0
  foreach {xh a b c} {off 0 0 2 on 1 1 2} {
    xhair $a $b $c
    foreach {nm T} [list NEAR $NEAR MID $MIDZ FAR $FAR] {
      view $T
      quiet ; set k1 [drag_kind 100 70 30 -12]       ;# the upper pin's own snap point
      quiet ; set k2 [drag_kind 100 80 30 12]        ;# one snap point down the lead
      quiet ; set k3 [drag_kind 100 100 30 12]       ;# the middle
      quiet ; click 100 100 ; set s [selkeys] ; quiet
      incr n
      if {$k1 ne {WIRE} || $k2 ne {MOVE} || $k3 ne {MOVE} || $s ne {R1}} { lappend bad "crosshair $xh, $nm: at the pin $k1, one step down the lead $k2, the middle $k3, a click on the middle selects {$s}" }
    }
  }
  set ::en_pin_select 1 ; xhair 0
  check "C2305-S1 with pin selection OFF a press on a pin's own snap point and a drag begins a wire, one snap point down\
 the lead and on the middle it moves the device, and a click on the middle selects the device: in the three views,\
 with and without the crosshair (unchanged: this press never asked the pin's reach)" [expr {$n > 0 && ![llength $bad]}] "($n settings; wrong: [few $bad])"
}

# ── N: one key further on ────────────────────────────────────────────────────────────
band N {
  xhair 0
  # the same keys after the same click, in the far view and zoomed in: they must end alike
  proc keys_after_click {T} {
    fixture $::sd
    view $T
    quiet ; click 100 100 ; set s0 [selkeys]
    key 100 100 65535 ; set a1 [list [names] [selkeys]]         ;# the Delete key
    key 100 100 117 ; set a2 [list [names] [pinkey 100 70] [selkeys]]   ;# u
    key 100 100 85 1 ; set a3 [list [names] [selkeys]]          ;# the redo, Shift-u
    key 100 100 117 ; set a4 [list [names] [pinkey 100 70] [selkeys]]   ;# u
    quiet
    return [list $s0 $a1 $a2 $a3 $a4]
  }
  set far [keys_after_click $FAR] ; set near [keys_after_click $NEAR]
  lassign $far s0 a1 a2 a3 a4
  check "C2305-N1 one key further on, in the far view: a click on the middle of the resistor selects R1; the Delete key\
 deletes R1 and nothing else; `u` puts it back with its pins; the redo deletes it again; `u` puts it back" \
    [expr {$s0 eq {R1} && [lindex $a1 0] eq {XBIG XPG XW} && [lrange $a2 0 1] eq {{R1 XBIG XPG XW} R1.P}
           && [lindex $a3 0] eq {XBIG XPG XW} && [lrange $a4 0 1] eq {{R1 XBIG XPG XW} R1.P}}] \
    "(the click selected {$s0}; after Delete {$a1}; after u {$a2}; after the redo {$a3}; after u {$a4})"
  check "C2305-N2 those keys end in the far view as they end zoomed in, where the click always took the device: the\
 devices, the pin and the selection after each key are the same" [expr {$far eq $near}] "(far {$far}; zoomed in {$near})"
  if {!$HAVEX} {
    puts "skip: C2305-N3 the form the key `q` asks for after the click (no DISPLAY: the key asks for no form)"
  } else {
  # the key `q`: the device's own property form, not the read-only form of a pin (both stood in for)
  fixture $sd ; view $FAR
  set ::C2305_forms {}
  rename ::edit_prop ::edit_prop_real_2305
  rename ::pin_property_viewer ::pin_property_viewer_real_2305
  proc ::edit_prop {args} { lappend ::C2305_forms [list device $::symbol] ; set ::tctx::rcode {} ; return {} }
  proc ::pin_property_viewer {args} { lappend ::C2305_forms [list pin $::pin_view(inst) $::pin_view(name)] ; return {} }
  set rc [catch { quiet ; click 100 100 ; set s [selkeys] ; key 100 100 113 } e]
  rename ::edit_prop {} ; rename ::edit_prop_real_2305 ::edit_prop
  rename ::pin_property_viewer {} ; rename ::pin_property_viewer_real_2305 ::pin_property_viewer
  set after [list [names] [selkeys]]
  quiet
  check "C2305-N3 in the far view, a click on the middle of the resistor and the key `q`: the form asked for is the\
 DEVICE's property form (for res.sym), not `Pin properties (read-only)`; with the form left unchanged the sheet and the\
 selection stand (both forms are stood in for here)" \
    [expr {!$rc && $s eq {R1} && [llength $::C2305_forms] == 1 && [lindex $::C2305_forms 0 0] eq {device}
           && [string match *res.sym [lindex $::C2305_forms 0 1]] && $after eq {{R1 XBIG XPG XW} R1}}] \
    "(raised $rc[expr {$rc ? ": $e" : {}}]; the click selected {$s}; forms asked for {$::C2305_forms}; after: $after)"
  }
}

# ── D: the other doors that ask the one rule ─────────────────────────────────────────
# A second resistor R9 with a wire on its upper pin (100,370). The place (100,392) is on its
# body, 22 units from that pin; (100,378) is on its lead, 8 units from it.
band D {
  fixture $sd
  xschem instance res.sym 100 400 0 0 {name=R9 value=1k}
  xschem wire 100 300 100 370
  xschem unselect_all
  set PINS(R9) {P 100 370 M 100 430} ; set HALF(R9) 2.5
  xhair 0
  view $FAR
  set SHIFT 1
  # Shift and a click
  quiet ; xschem select instance XW
  motion 100 392 $SHIFT ; press 100 392 $SHIFT ; release 100 392 $SHIFT ; set s1 [selkeys]
  motion 100 378 $SHIFT ; press 100 378 $SHIFT ; release 100 378 $SHIFT ; set s2 [selkeys]
  quiet
  check "C2305-D1 Shift and a click (it adds to the selection), the far view: on the body of a resistor 22 units from its\
 pin it adds the resistor and no pin; on the lead 8 units from the pin it adds the pin" \
    [expr {[lsearch -exact $s1 R9.P] < 0 && [lsearch -exact $s1 R9] >= 0 && [lsearch -exact $s1 XW] >= 0 && [lsearch -exact $s2 R9.P] >= 0}] \
    "(XW selected; after Shift and a click on the body {$s1}; after Shift and a click on the lead {$s2})"
  # the deselect mode: a click takes ONE selected thing off the selection
  quiet ; xschem select pin R9 0 ; set s0 [selkeys]
  xschem deselect_mode
  click 100 392 ; set s1 [selkeys]
  click 100 378 ; set s2 [selkeys]
  catch {xschem abort_operation} ; quiet
  check "C2305-D2 the deselect mode, the far view, the resistor's upper pin selected: a click on the body 22 units from\
 the pin leaves the pin selected; a click on the lead 8 units from it takes the pin off the selection" \
    [expr {$s0 eq {R9.P} && $s1 eq {R9.P} && $s2 eq {}}] "(selected {$s0}; after the click on the body {$s1}; after the click on the lead {$s2})"
  # the pick of a whole net by a place
  quiet ; set n1 [xschem select_same_net 100 392] ; set s1 [selkeys]
  quiet ; set n2 [xschem select_same_net 100 378] ; set s2 [selkeys]
  quiet
  check "C2305-D3 `xschem select_same_net` at a place, the far view: on the body 22 units from the pin it finds no net\
 (the place is on the device); on the lead 8 units from the pin it selects the wire on that pin" \
    [expr {$n1 == 0 && $s1 eq {} && $n2 == 1 && [llength $s2] == 1 && [string match wire* [lindex $s2 0]]}] \
    "(on the body: $n1 selected {$s1}; on the lead: $n2 selected {$s2})"
  # a net label carries its one pin on its tip: the far end of its text is the label
  xschem instance lab_pin.sym 400 400 0 0 {name=l9 lab=A_LONG_NET_NAME}
  xschem unselect_all
  set PINS(l9) {p 400 400} ; set HALF(l9) 2.5
  view $FAR
  catch {xschem update_all_sym_bboxes}
  set bb {}
  regexp {Instance: (\S+) (\S+) (\S+) (\S+)} [xschem instance_bbox l9] -> bx1 by1 bx2 by2
  # a place on the label's text 20 units from the tip, on the side the text lies
  set fx [expr {(400 - $bx1) > ($bx2 - 400) ? 380.0 : 420.0}] ; set fy [expr {($by1 + $by2) / 2.0}]
  if {!($bx1 < $fx - 3 && $fx + 3 < $bx2)} {
    puts "skip: C2305-D4 a click on a net label's text 20 units from its tip (the label's box $bx1 $by1 $bx2 $by2 does not reach that far here)"
  } else {
    quiet ; motion $fx $fy ; lassign [xschem get action_pos] ax ay ; click $fx $fy ; set s1 [selkeys]
    quiet ; click 400 400 ; set s2 [selkeys]
    quiet
    set d [expr {hypot($ax - 400, $ay - 400)}]
    check "C2305-D4 a net label, the far view: a click on its text about 20 units from the pin on its tip selects the\
 label; a click on the tip selects the label's pin" [expr {$s1 eq {l9} && $s2 eq {l9.p} && $d > 12 && $d < 28}] \
      "(the label's box $bx1 $by1 $bx2 $by2; the click at ([format %.4g $ax],[format %.4g $ay]), [format %.4g $d] units from the tip, selected {$s1}; the click on the tip {$s2})"
  }
  # a snap coarser than ten units, a crosshair that stands for the pointer, a pin OFF that snap's
  # grid: R8's upper pin (110,570) is 14.1 units from the four snap points of a snap of 20 about
  # it. One snap step is the bound, so those four take it; a snap point further away does not.
  xschem instance res.sym 110 600 0 0 {name=R8 value=1k}
  xschem unselect_all
  set PINS(R8) {P 110 570 M 110 630} ; set HALF(R8) 2.5
  view $FAR
  xschem set cadsnap 20 ; xhair 1 1 2
  set r20 [walk R8 84 544 136 596 4 20.0 R8.P]
  quiet ; set k20 [drag_kind 100 560 30 -12]
  quiet
  xhair 0
  quiet ; click 110 570 ; set sarrow [selkeys] ; quiet
  xschem set cadsnap 10 ; xhair 1 1 2
  set r10 [walk R8 84 544 136 596 4 $REACH R8.P]
  xhair 0
  check "C2305-D5 a snap of 20 units, a crosshair that stands for the pointer, a pin 14.1 units from every snap point, the\
 far view: a click at each of the four snap points about the pin takes that pin and at no other snap point[expr {$HAVEX ? {, the outline is on what the click takes} : {}}];\
 a press and a drag at one of the four begins a wire; without the crosshair a click with the arrow on the pin takes it;\
 with the snap back at 10 the crosshair takes it at the pin's own snap point and its four neighbours" \
    [expr {[dict get $r20 snaps] eq [lsort -unique {{100.0 560.0} {120.0 560.0} {100.0 580.0} {120.0 580.0}}]
           && ![llength [dict get $r20 far]] && ![llength [dict get $r20 missed]] && ![llength [dict get $r20 door]] && ![llength [dict get $r20 outline]]
           && $k20 eq {WIRE} && $sarrow eq {R8.P}
           && [dict get $r10 snaps] eq [lsort -unique {{110.0 570.0} {100.0 570.0} {120.0 570.0} {110.0 560.0} {110.0 580.0}}]}] \
    "(snap 20: the pin taken with the crosshair at {[dict get $r20 snaps]}, [dict get $r20 pin] places took a pin; from too far: [few [dict get $r20 far]];\
 not taken within the reach: [few [dict get $r20 missed]]; click and pin_at apart: [few [dict get $r20 door]]; outline and click apart: [few [dict get $r20 outline]];\
 the drag: $k20; the arrow on the pin selected {$sarrow};\
 snap 10: taken with the crosshair at {[dict get $r10 snaps]})"
  # a read-only window: there the press itself selects the pin (no wire can be begun)
  view $FAR ; xhair 0
  quiet
  xschem set readonly 1
  set ro {}
  catch {
    click 100 392 ; lappend ro [selkeys] ; xschem unselect_all
    click 100 378 ; lappend ro [selkeys] ; xschem unselect_all
    click 100 370 ; lappend ro [selkeys] ; xschem unselect_all
  } e
  xschem set readonly 0
  quiet
  check "C2305-D6 a read-only window, the far view: a click on the resistor's body 22 units from its pin selects the\
 resistor; on the lead 8 units from the pin and on the pin itself it selects the pin" [expr {$ro eq {R9 R9.P R9.P}}] \
    "(the three clicks selected {$ro}[expr {[llength $ro] == 3 ? {} : " (raised: $e)"}])"
  # a device turned a quarter and flipped: the bound is a distance to the pin's point, wherever the turn puts it
  xschem instance res.sym 700 400 1 1 {name=R7 value=1k}
  xschem unselect_all
  lassign [lrange [xschem instance_pin_coord R7 name P] 1 2] tx ty
  lassign [lrange [xschem instance_pin_coord R7 name M] 1 2] ux uy
  set PINS(R7) [list P $tx $ty M $ux $uy] ; set HALF(R7) 2.5
  view $FAR
  set sx [expr {$tx < 700 ? 1 : -1}]     ;# towards the middle, along the lead
  set a [pinkey [expr {$tx + 10 * $sx}] $ty] ; set b [pinkey [expr {$tx + 12 * $sx}] $ty] ; set c [pinkey $tx [expr {$ty + 10}]] ; set d [pinkey 700 400]
  quiet ; click 700 400 ; set s1 [selkeys]
  quiet ; click $tx $ty ; set s2 [selkeys]
  quiet
  check "C2305-D7 a resistor turned a quarter and flipped (its pins lie left and right of its middle), the far view: its\
 pin answers ten units along the lead and ten units across it, not twelve units along, and not on the middle; a\
 click on the middle selects the resistor and a click on the pin the pin" \
    [expr {abs($tx - 700) == 30 && $ty == 400 && $a eq {R7.P} && $b eq {} && $c eq {R7.P} && $d eq {} && $s1 eq {R7} && $s2 eq {R7.P}}] \
    "(its P pin at ($tx,$ty), M at ($ux,$uy); ten along '$a', twelve along '$b', ten across '$c', the middle '$d'; the click on the middle selected {$s1}, on the pin {$s2})"
  # a wire on a pin of the pass-gate shape. Where the pin no longer answers, the pick of an object
  # decides, and its own reach is still the screen's distance: a wire answers from that far, and a
  # device answers by the distance to the nearest edge of its box. The place (380,100) is on the
  # device's lead, 20 units from the pin and the wire's end, 22.5 from the box's nearest edge.
  xschem wire 300 100 360 100
  xschem unselect_all
  xhair 0
  view $FAR
  quiet ; motion 380 100 ; set h1 [expr {$HAVEX ? [hov] : {-}}] ; click 380 100 ; set s1 [selkeys]
  quiet ; click 400 100 ; set s2 [selkeys]
  quiet ; click 360 100 ; set s4 [selkeys]
  view $MIDZ
  quiet ; click 380 100 ; set s3 [selkeys]
  quiet
  view $FAR
  check "C2305-D8 a wire on a pin of the pass-gate shape, a click on the device's lead 20 units from that pin: the far view\
 takes the wire (the pick of an object reaches as far as the screen's distance: a stated limit) and the outline there\
 is on the wire; the middle view takes the device; the device's middle takes the device and the pin takes the pin" \
    [expr {[llength $s1] == 1 && [string match wire#* [lindex $s1 0]] && (!$HAVEX || [string match wire#* $h1])
           && $s2 eq {XPG} && $s3 eq {XPG} && $s4 eq {XPG.A}}] \
    "(the far view: the outline on '$h1', the click selected {$s1}; the click on the middle {$s2}, on the pin {$s4}; the middle view: {$s3})"
  unset PINS(R9) ; unset HALF(R9) ; unset PINS(l9) ; unset HALF(l9) ; unset PINS(R8) ; unset HALF(R8) ; unset PINS(R7) ; unset HALF(R7)
  fixture $sd
}

# ── K: a sheet of the tree under a snap coarser than ten units ───────────────────────
# With a crosshair that stands for the pointer every action is at a snap point. Which pins of
# the sheet do the snap points of a snap `s` take, in a view whose screen distance is T?
#   want   by the screen's distance alone, worked out here: at each snap point the nearest pin
#          no further than T from it (the first in the sheet's order where two are as near)
#   got    by asking `xschem pin_at` at each of those snap points
# Pins are told apart by their point (a label's pin on a device's pin is one point). Answers
# {points want got lost far}: `lost` names the pins in `want` that no snap point answers, `far`
# counts the points of `want` that lie further than ten units from every snap point.
proc snap_points_take {s T} {
  set pts {} ; set T2 [expr {$T * $T}]
  for {set i 0} {$i < [xschem get instances]} {incr i} {
    if {[string is true -strict [xschem getprop instance $i lock]]} continue
    set pn {} ; catch {set pn [xschem instance_pins $i]}
    foreach p $pn {
      set c {} ; catch {set c [xschem instance_pin_coord $i name $p]}
      if {[llength $c] >= 3} { lappend pts [list [expr {double([lindex $c 1])}] [expr {double([lindex $c 2])}] "[iname $i].$p"] }
    }
  }
  foreach pt $pts {
    lassign $pt x y nm
    set k "[format %.6g $x],[format %.6g $y]"
    lappend NAME($k) $nm
    set near($k) 1e30
    for {set gy [expr {ceil(($y - $T) / $s) * $s}]} {$gy <= $y + $T} {set gy [expr {$gy + $s}]} {
      for {set gx [expr {ceil(($x - $T) / $s) * $s}]} {$gx <= $x + $T} {set gx [expr {$gx + $s}]} {
        set d2 [expr {($gx - $x) * ($gx - $x) + ($gy - $y) * ($gy - $y)}]
        if {$d2 > $T2} continue
        if {$d2 < $near($k)} { set near($k) $d2 }
        set g [list $gx $gy]
        if {![info exists best($g)] || $d2 < [lindex $best($g) 0]} { set best($g) [list $d2 $k] }
      }
    }
  }
  foreach g [array names best] {
    set WANT([lindex $best($g) 1]) 1
    set a [xschem pin_at {*}$g]
    if {$a ne {}} { set GOT([format %.6g [lindex $a 4]],[format %.6g [lindex $a 5]]) 1 }
  }
  set lost {} ; set far 0
  foreach k [lsort [array names WANT]] {
    if {$near($k) > 100.0 + 1e-6} { incr far }
    if {![info exists GOT($k)]} { lappend lost "[join $NAME($k) /] at ($k)" }
  }
  return [dict create points [array size NAME] want [array size WANT] got [array size GOT] lost $lost far $far]
}
band K {
  xhair 0
  xschem set_modify 0
  xschem load [file join [file dirname [file dirname $here]] xschem_library examples cmos_example.sch]
  xschem unselect_all
  set id 0
  foreach snap {20 40} {
    incr id
    set t [view $FAR]
    xschem set cadsnap $snap
    set r [snap_points_take $snap $t]
    xschem set cadsnap 10
    check "C2305-K$id a sheet of the tree (examples/cmos_example.sch), a snap of $snap units, the far view: every pin that the\
 screen's distance alone lets a snap point take is answered by `xschem pin_at` at some snap point, the pins further\
 than ten units from every snap point among them" \
      [expr {[dict get $r want] > 0 && [dict get $r far] > 0 && ![llength [dict get $r lost]]}] \
      "(the sheet's pins lie on [dict get $r points] points; the screen's distance of [format %.4g $t] units alone takes [dict get $r want] of them, [dict get $r far] of those\
 from further than ten units only; `xschem pin_at` answers [dict get $r got]; lost: [few [dict get $r lost]])"
  }
  xschem set_modify 0
  fixture $sd
}

# ── L: the click's line in the session log ───────────────────────────────────────────
band L {
  set LOGFN {}
  catch {set LOGFN [xschem get actionlog_filename]}
  if {$LOGFN eq {} || ![file exists $LOGFN]} {
    puts "skip: C2305-L1 L2 the line of the click in the session log (needs the session log: run with --logdir)"
  } else {
    proc loglines {} { set fd [open $::LOGFN r] ; set b [read $fd] ; close $fd ; return [split [string trimright $b \n] \n] }
    fixture $sd ; view $FAR ; xhair 0
    quiet
    xschem set cadsnap 10                         ;# a line of its own: the held lines reach the file
    set n0 [llength [loglines]]
    click 100 100
    set took [selkeys]
    xschem set cadsnap 10
    set lines {}
    foreach l [lrange [loglines] $n0 end] { if {![string match {#*} $l] && ![string match {xschem set cadsnap*} $l] && [string trim $l] ne {}} { lappend lines $l } }
    quiet
    set again {} ; set rc [catch { foreach l $lines { uplevel #0 $l } } e] ; set again [selkeys]
    quiet
    check "C2305-L1 in the far view the click on the middle of the resistor writes the line of a click on an object\
 (`xschem select_at ...`), no line of a pin; given again here it selects R1" \
      [expr {$took eq {R1} && [llength $lines] >= 1 && [lsearch -glob $lines {xschem select_at *}] >= 0
             && [lsearch -glob $lines {xschem select pin *}] < 0 && !$rc && $again eq {R1}}] \
      "(the click selected {$took}; its lines {[join $lines { ;; }]}; given again: raised $rc, selected {$again})"
    # the same lines in a FRESH xschem (started with no display), on the fixture made anew
    set out [file join $sd fresh.out] ; set pr [file join $sd fresh.tcl] ; set lf [file join $sd fresh.log] ; set er [file join $sd fresh.err]
    wfile $lf "[join $lines \n]\n"
    set t "set ::autosave_backup 0\n"
    foreach p {fixture iname pinname okey selkeys} { append t [list proc $p [info args $p] [info body $p]] \n }
    append t "array set ::PINS [list [array get ::PINS]]\n"
    append t "fixture [list $sd]\n"
    append t "set rc \[catch {replay_action_log [list $lf]} err\]\n"
    append t "set f \[open [list $out] w\] ; puts \$f \[list raised \$rc sel \[selkeys\]\] ; close \$f\n"
    append t "xschem set_modify 0\nexit\n"
    wfile $pr $t
    catch {exec timeout 150 [info nameofexecutable] --nogui --pipe -q --nolog --script $pr >& $er}
    set fr {raised nofile sel {}}
    if {[file exists $out]} { set fd [open $out r] ; set fr [string trim [read $fd]] ; close $fd }
    check "C2305-L2 those lines given again in a fresh xschem (through the replay door, no display) select R1 there too" \
      [expr {[dict get $fr raised] eq {0} && [dict get $fr sel] eq {R1}}] "(the fresh xschem: $fr)"
  }
}

# the sheet is what the fixture made: no row left a wire or moved a device
quiet
check "C2305-P9 at the end the sheet holds the four devices where they stood and no wire" \
  [expr {[xschem get wires] == 0 && [names] eq {R1 XBIG XPG XW} && [pinkey 100 70] eq {R1.P} && [pinkey 440 100] eq {XPG.Z}
         && [pinkey 700 60] eq {XBIG.P1} && [pinkey 1200 100] eq {XW.W}}] "(wires [xschem get wires]; devices {[names]})"

} err]} {
  puts "FATAL-ERR: $err"
  catch {puts $::errorInfo}
  incr fail
}
catch {xschem abort_operation}
catch {xschem unselect_all}
foreach v {draw_crosshair use_cursor_for_selection crosshair_size cadence_compat en_pin_select flylines hover_highlight
           snap_cursor persistent_command} { if {$keep($v) ne {}} { set ::$v $keep($v) } }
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
