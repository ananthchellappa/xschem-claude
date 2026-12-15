# Issues 2223 and 2224 (item NB of the twelfth round, second batch): the last two places of
# the one position of issue 2162.
#
# 2223  THE HOVER OUTLINE GOES TO THE PIN A PRESS WOULD TAKE. With pin selection on
#       (`en_pin_select 1`, intuitive interface) a plain press looks for a PIN before it takes
#       the object under the action position: a click selects the pin, a drag begins a wire
#       from it. The dashed hover outline knew nothing of pins: it was on the pin's own device,
#       on a wire or a label beside it, or on nothing. draw_hover() (src/callback.c) now asks
#       the press's own pin test (hover_press_pin()) and the outline is a dashed box about the
#       pin (draw_hover_shape(), src/draw.c).
# 2224  THE RELEASE THAT KEEPS ONLY THE CLICKED OBJECT ASKS THE POSITION ITS PRESS ASKED. In
#       the Cadence profile a click on one object of a larger selection keeps that object
#       alone. The release looked for "the clicked object" at the SNAPPED pointer whether or
#       not a crosshair stands for the pointer; without one the press had taken its object at
#       the arrow. handle_button_release() now asks action_pos().
#
#   P    both arms   the fixture is what the rows assume
#   H    display     the outline is on the pin a plain press takes; on the object where the
#                    press takes the object (the object selected, pin selection off, the stock
#                    interface, the net highlight mode) and where it begins a wire before any
#                    pin is looked for (the persistent wire tool at rest); `xschem hover` names
#                    the pin
#   K    display     a key held at a pin (Ctrl, Alt: limits, stated); a selected wire at a pin;
#                    the resting tool in a read-only window; the outline read again with NO
#                    pointer motion after a key or a click that changes the state (Ctrl-A, the
#                    net highlight mode, Escape with a wire in hand, pin selection switched);
#                    no pin's box while a pick written in Tcl holds the canvas's press
#   X    display     the pixels: a dashed box about the pin in the hover colour, nothing left
#                    when the pointer leaves, in the classic and in the styled selection look,
#                    over a selected pin too
#   S    both arms   the release: without a crosshair the click keeps the object under the
#                    arrow; with one, the object under the crosshair, as before
#   M    display     a key through another window's canvas (M1), a real pick's Escape key (M2), a key
#                    with the pointer off the canvas (M3), no cmdmode::holds (M4)
#   L    --logdir    the release's line in the session log: with a crosshair, run again, it
#                    selects what the session kept; without one it is the line a plain click
#                    at that place writes (the snapped place: the session log's own rule)
#
# Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_hover_pin_release_2223
#
# The suite edits the untitled sheet of its session: the autosave is off for the run, so no
# `untitled~.sch` is left in the startup folder (row G1 of test_no_untitled_litter). Its
# places are worked out in sheet units from the zoom it sets itself, whatever size the window
# came up in.
set ::autosave_backup 0
set here [file normalize [file dirname [info script]]]
source [file join $here scratch.tcl]
set HAVEX [expr {[info exists ::has_x] && [info commands winfo] ne {}}]
# (the window takes the size a fresh home shows, and takes it NOW: a size change that arrives
# between two window captures of band X would make them two different pictures)
if {$HAVEX} { catch {wm geometry . {}} ; update ; catch {focus -force .drw} ; update idletasks }

set fail 0
set npass 0
# (the launchers print only a red row's line: with NB2223_OUT set every row's line goes to that file too)
proc check {name ok {detail {}}} {
  set line "[expr {$ok ? {ok:  } : {FAIL:}}] $name $detail"
  if {$ok} { incr ::npass } else { incr ::fail }
  puts $line ; flush stdout
  if {[info exists ::env(NB2223_OUT)]} { catch { set fd [open $::env(NB2223_OUT) a] ; puts $fd $line ; close $fd } }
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
# one spelling for `xschem hover` (a dict), `xschem object_at` and a row of `xschem selection`
proc okey {d} {
  if {$d eq {}} { return {} }
  if {[llength $d] == 4} { lassign $d t i c } else { set t [dict get $d type] ; set i [dict get $d index] ; set c [dict get $d layer] }
  if {$t in {wire instance text}} { return "$t#$i" }
  return "$t#$i/$c"
}
proc at {x y} { return [okey [xschem object_at $x $y]] }
proc hov {} { return [okey [xschem hover]] }
proc pinkey {x y} { set p [xschem pin_at $x $y] ; return [expr {$p eq {} ? {} : "pin#[lindex $p 0]/[lindex $p 1]"}] }
proc selkeys {} { set o {} ; foreach d [xschem selection] { lappend o [okey $d] } ; return [lsort $o] }
# the crosshair's states: off; on and standing for the pointer
proc xhair {on {ucs 0} {size 2}} { set ::draw_crosshair $on ; set ::use_cursor_for_selection $ucs ; set ::crosshair_size $size }
# where the engine has the pointer after a motion to (x,y): the arrow, and its snap point
proc arrow_of {x y} { motion $x $y ; return [list [xschem get mousex] [xschem get mousey]] }
proc snap_of {x y} { motion $x $y ; return [list [xschem get mousex_snap] [xschem get mousey_snap]] }
proc band {name body} {
  if {[catch {uplevel 1 $body} e]} { check "NB2223-$name the rows of this band ran to their end" 0 "(raised: $e)" ; catch {quiet} }
}

foreach v {draw_crosshair use_cursor_for_selection crosshair_size cadence_compat en_pin_select flylines hover_highlight
           snap_cursor persistent_command selection_style} {
  set keep($v) [expr {[info exists ::$v] ? [set ::$v] : {}}]
}
set keep(cadsnap) [expr {[info exists ::cadsnap] ? $::cadsnap : 10}]
set keep(intuitive) [xschem get intuitive_interface]

if {[catch {

# ── fixture, in memory: nothing is saved ─────────────────────────────────────────────
xschem set_modify 0
xschem clear force schematic
xschem set cadsnap 10
xschem wire 20 20 80 20                                 ;# wire 0, ON the grid
xschem wire 20 24 80 24                                 ;# wire 1, 4 units beside it, between grid rows
xschem wire 20 45 80 45                                 ;# wire 2, between two grid rows, nothing at its snap points
xschem instance res.sym 140 50 0 0 {name=R1 value=1k}   ;# its pins ON the grid: (140,20) and (140,80)
xschem wire 140 20 200 20                               ;# wire 3 ends ON R1's upper pin
xschem instance res.sym 260 50 0 0 {name=R2 value=1k}   ;# a device by itself: pins (260,20) and (260,80)
xschem unselect_all
set NW [xschem get wires]
set tks [expr {$HAVEX ? [tk scaling] : 1.0}]
# the view: the pick distance (12 pixels times the display's scaling) is between 2.8 and 3.4
# sheet units, so a pin's own reach (that distance about its point) goes past its device's box
# (2.5 units about the point) and a snap step of 10 is wider than it on both sides
# (the zoom is SET, not taken from the window's size: the rows hand their events over in sheet
# units, so a place out of view is still a place of the sheet)
xschem origin 10 30 [expr {3.1 / (12.0 * $tks)}]
if {$HAVEX} { update idletasks ; xschem callback .drw 7 100 100 0 0 0 0 }   ;# EnterNotify: the pointer is in the canvas
set ::hover_highlight 1 ; set ::flylines 0 ; set ::snap_cursor 0 ; set ::persistent_command 0
set ::cadence_compat 1 ; set ::en_pin_select 1
xhair 0

# ── P: the fixture is what the rows assume ───────────────────────────────────────────
set t [expr {12.0 * [xschem get zoom] * $tks}]
check "NB2223-P1 the pick distance is between 2.8 and 3.4 sheet units in this view" [expr {$t >= 2.8 && $t < 3.4}] \
  "(t=[format %.3f $t] zoom=[xschem get zoom] tk scaling=$tks)"
set R1 [at 140 50] ; set R2 [at 260 50]
set PU1 [pinkey 140 20] ; set PL2 [pinkey 260 80] ; set PU2 [pinkey 260 20]
check "NB2223-P2 the wires, the two resistors and their pins lie where the rows read them" \
  [expr {[at 50 20] eq {wire#0} && [at 50 24.2] eq {wire#1} && [at 50 45.8] eq {wire#2} && [at 50 50] eq {} && [at 50 16] eq {}
         && [string match instance#* $R1] && [string match instance#* $R2] && $R1 ne $R2
         && [string match pin#* $PU1] && [string match pin#* $PL2] && [string match pin#* $PU2]
         && [at 140 20] ne {} && [at 260 80] eq $R2 && [pinkey 50 20] eq {} && [pinkey 260 50] eq {}
         && [at 230 50] eq {} && [pinkey 230 50] eq {}}] \
  "((50,20)=[at 50 20] (50,24.2)=[at 50 24.2] (50,45.8)=[at 50 45.8] (50,50)=[at 50 50] (50,16)=[at 50 16] R1=$R1 R2=$R2\
 pins: R1's upper $PU1, R2's lower $PL2, R2's upper $PU2; the object at R1's upper pin: [at 140 20]; at R2's lower pin: [at 260 80])"
# a place above R2's upper pin where the ARROW is on nothing and within the pin's reach
set PN {}
foreach dy {2.65 2.7 2.6 2.75} { foreach dx {0 0.3 -0.3} {
  lassign [arrow_of [expr {260 + $dx}] [expr {20 - $dy}]] rx ry
  if {[at $rx $ry] eq {} && [pinkey $rx $ry] eq $PU2} { set PN [list [expr {260 + $dx}] [expr {20 - $dy}]] ; break }
} ; if {$PN ne {}} break }
check "NB2223-P3 there is a place above R2's upper pin where the arrow is on nothing and the press's pin search finds that pin" \
  [expr {$PN ne {}}] "(place {$PN})"
set ok 1 ; set say {}
foreach {x y sx sy} {50 24.2 50 20   50 45.8 50 50   50 16 50 20   141.5 21.5 140 20   261.5 78.5 260 80} {
  lassign [snap_of $x $y] a b ; lappend say "($x,$y)->($a,$b)" ; if {!($a == $sx && $b == $sy)} { set ok 0 }
}
check "NB2223-P4 the snap points of the rows' pointer places: wire 0 for a pointer on wire 1, nothing for one on wire 2,\
 wire 0 for one beside it, R1's upper pin and R2's lower pin for a pointer a unit and a half off them" $ok "([join $say { }])"

# ── H: the outline is on the pin a plain press takes ─────────────────────────────────
if {!$HAVEX} {
  puts "skip: NB2223-H1 H2 H3 H4 H5 H6 H7 H8 H9 H10 the hover outline at a pin (no DISPLAY: nothing is outlined)"
  puts "skip: NB2223-K1 K2 K3 K4 K5 K6 K7 K8 K9 K10 a key held, a still pointer, a waiting pick (no DISPLAY: nothing is outlined)"
  puts "skip: NB2223-X1 X2 X3 X4 the pixels of the outline at a pin (no DISPLAY: nothing is drawn)"
} else {
band H {
  xhair 1 1 2
  quiet
  motion 141.5 21.5 ; set h [hov] ; click 141.5 21.5 ; set s [selkeys] ; quiet
  set k [drag_kind 141.5 21.5 30 -12]
  check "NB2223-H1 the crosshair on R1's upper pin, where wire 3 ends: the outline is on THAT PIN, the click selects\
 the pin and a press and a drag begins a wire" [expr {$h eq $PU1 && $s eq [list $PU1] && $k eq {WIRE}}] \
    "(outline '$h', the pin is $PU1; the click selected {$s}; the drag: $k)"
  motion 261.5 78.5 ; set h [hov] ; click 261.5 78.5 ; set s [selkeys] ; quiet
  check "NB2223-H2 the crosshair on the lower pin of R2, a device by itself: the outline is on that pin, not on R2,\
 and the click selects the pin" [expr {$h eq $PL2 && $s eq [list $PL2]}] "(outline '$h', the pin is $PL2, R2 is $R2; the click selected {$s})"
  xhair 0
  quiet
  set h {} ; set s {} ; set k {}
  if {$PN ne {}} {
    lassign $PN x y
    motion $x $y ; set h [hov] ; click $x $y ; set s [selkeys] ; quiet
    set k [drag_kind $x $y 30 -12]
  }
  check "NB2223-H3 WITHOUT the crosshair, the arrow above R2's upper pin and on nothing: the outline is on the pin\
 (there was none), the click selects the pin and a press and a drag begins a wire" \
    [expr {$PN ne {} && $h eq $PU2 && $s eq [list $PU2] && $k eq {WIRE}}] "(outline '$h', the pin is $PU2; the click selected {$s}; the drag: $k)"
  xhair 1 1 2
  quiet
  xschem select_at 260 50 ; set had [selkeys]
  motion 261.5 78.5 ; set h [hov]
  set k [drag_kind 261.5 78.5 30 12]
  check "NB2223-H4 R2 SELECTED, the crosshair on its lower pin: a press picks the selected device up, and the\
 outline is on R2, not on the pin" [expr {$had eq [list $R2] && $h eq $R2 && $k eq {MOVE}}] "(selected {$had}; outline '$h'; the drag: $k)"
  quiet
  set ::en_pin_select 0
  motion 260 50 ; motion 261.5 78.5 ; set h [hov] ; click 261.5 78.5 ; set s [selkeys] ; quiet
  set ::en_pin_select 1
  check "NB2223-H5 pin selection OFF, the crosshair on R2's lower pin: the outline is on R2, as before, and the click\
 selects no pin" [expr {$h eq $R2 && $PL2 ni $s}] "(outline '$h'; the click selected {$s})"
  set ::cadence_compat 0 ; xschem set intuitive_interface 0
  motion 260 50 ; motion 261.5 78.5 ; set h [hov] ; click 261.5 78.5 ; set s [selkeys] ; quiet
  set ::cadence_compat 1
  check "NB2223-H6 the stock interface (not intuitive, pin selection on): a press takes no pin there, the outline\
 is on R2 and the click selects R2, as before" [expr {$h eq $R2 && $s eq [list $R2]}] "(outline '$h'; the click selected {$s})"
  xschem set intuitive_interface $keep(intuitive)
  quiet
  set obj [at 140 20]
  xschem hilight_net_interactive
  motion 100 100 ; motion 141.5 21.5 ; set h [hov] ; set u [xschem get ui_state]
  click 141.5 21.5 ; set s [selkeys]
  catch {xschem abort_operation} ; catch {xschem unhilight_all} ; quiet
  check "NB2223-H7 while the net highlight mode waits for its click, the crosshair on R1's upper pin: the click takes\
 the net of the object there and no pin, and the outline is on that object" \
    [expr {$obj ne {} && $h eq $obj && $s eq {} && $u != 0}] "(the object there is $obj; outline '$h'; selected after the click {$s}; ui_state $u)"
  # the persistent wire tool AT REST (`persistent_command` on, as the Cadence-style settings
  # have it, a last command standing and nothing in hand: where a wire ended by a double click
  # leaves a session): the next plain press begins a wire at the snapped pointer before any
  # pin is looked for. Reached here without drawing a wire: a wire begun from a pin is given
  # up by `xschem abort_operation`, which keeps the last command the first time and drops it
  # the second (the Escape KEY of the Cadence profile drops it at once: escape_do()).
  xhair 1 1 2
  quiet
  set ::persistent_command 1
  motion 261.5 78.5 ; press 261.5 78.5
  for {set i 1} {$i <= 6} {incr i} { motion [expr {261.5 + 5 * $i}] [expr {78.5 + 2 * $i}] $::B1MASK }
  catch {xschem abort_operation}
  release 291.5 90.5
  set u [xschem get ui_state] ; set lc [xschem get last_command]
  motion 260 50 ; motion 261.5 78.5 ; set h [hov]
  click 261.5 78.5 ; set s [selkeys] ; set u2 [xschem get ui_state]
  for {set i 0} {$i < 3} {incr i} { catch {xschem abort_operation} }
  set lc2 [xschem get last_command] ; set u3 [xschem get ui_state]
  motion 260 50 ; motion 261.5 78.5 ; set h2 [hov]
  set ::persistent_command 0
  quiet
  check "NB2223-H10 the persistent wire tool at rest (`persistent_command` on, a last command standing, nothing in\
 hand): a press at R2's lower pin begins a wire and takes no pin, and the outline there is on R2, as before; with\
 the tool left the outline is on the pin" \
    [expr {$u == 0 && $lc != 0 && $h eq $R2 && $s eq {} && ($u2 & 1) && $u3 == 0 && $lc2 == 0 && $h2 eq $PL2}] \
    "(at rest: ui_state $u, last_command $lc; outline '$h'; the click selected {$s} and left ui_state $u2;\
 after the tool was left: ui_state $u3, last_command $lc2, outline '$h2')"
  # everywhere: the outline is on what a plain press takes first, the pin its search finds or the object
  foreach {mode on} {crosshair 1 pointer 0} {
    xhair $on $on 2
    quiet
    set n 0 ; set bad 0 ; set npin 0 ; set first {} ; set pinplaces {} ; set endplaces {}
    for {set y -12.0} {$y < 112} {set y [expr {$y + 1.7}]} {
      for {set x 12.0} {$x < 290} {set x [expr {$x + 1.7}]} {
        motion $x $y ; incr n
        lassign [xschem get action_pos] ax ay
        set want [pinkey $ax $ay]
        if {$want ne {}} { incr npin ; lappend pinplaces [list $x $y $want] } else { set want [at $ax $ay] }
        set h [hov]
        # the outline on an END of the wire the press reads (issue 2330): the press begins a wire there
        if {[regexp {^wire_end#([0-9]+)/[12]$} $h -> wn] && $want eq "wire#$wn"} { lappend endplaces [list $x $y] ; continue }
        if {$h ne $want} { incr bad ; if {$first eq {}} { set first "at ($x,$y): outline '$h', the press takes '$want'" } }
      }
    }
    set nclick 0 ; set took 0 ; set i 0
    foreach pl $pinplaces { if {([incr i] % 5) != 0} continue
      lassign $pl x y want ; click $x $y ; incr nclick ; if {[selkeys] eq [list $want]} { incr took } ; quiet }
    set nend [llength $endplaces] ; set began 0 ; set w0 [xschem get wires]
    foreach pl $endplaces {
      lassign $pl x y ; click $x $y
      if {([xschem get ui_state] & 1) && [selkeys] eq {}} { incr began }
      for {set i 0} {$i < 3} {incr i} { catch {xschem abort_operation} }
      quiet
    }
    set E($mode) $nend
    set M($mode) "$bad of $n places differ $first; a pin at $npin of them; a real click at $nclick of those selected the pin at $took;\
 the outline on a wire's end at $nend, a real click there began a wire and selected nothing at $began, wires [xschem get wires] of $w0"
    set B($mode) [expr {$bad == 0 && $npin >= 8 && $nclick >= 2 && $took == $nclick && $began == $nend && [xschem get wires] == $w0}]
  }
  check "NB2223-H8 over the whole fixture, nothing selected: the outline is on the pin where the press's search finds\
 one and on the object under the action position elsewhere, with a crosshair that stands for the pointer and\
 without one; the clicks done for real at the pin places select the pin; where the outline is on a wire's END the\
 press reads that wire, such places are met, and a click done for real at each begins a wire and selects nothing" \
    [expr {$B(crosshair) && $B(pointer) && ($E(crosshair) + $E(pointer)) >= 1}] "(crosshair: $M(crosshair) // pointer: $M(pointer))"
  xhair 1 1 2
  quiet
  motion 261.5 78.5
  set d [xschem hover]
  set want [list type pin index [string range $R2 9 end] layer [lindex [split $PL2 /] 1]]
  check "NB2223-H9 `xschem hover` names the pin as `xschem selection` names a selected one: type pin, the\
 instance's index, the pin's index, the instance's name" \
    [expr {[catch {dict get $d type} ty] == 0 && $ty eq {pin} && "instance#[dict get $d index]" eq $R2
           && "pin#[dict get $d index]/[dict get $d layer]" eq $PL2 && [dict get $d name] eq {R2}}] "(=> {$d}; wanted $want name R2)"
}

# ── K: a key held, the state changed under a still pointer, a pick written in Tcl ────
band K {
  proc key {x y ks {state 0}} {
    lassign [px_of $x $y] px py
    xschem callback .drw 2 $px $py $ks 0 0 $state
    if {$::HAVEX} { update idletasks }
  }
  proc leave_tool {} { for {set i 0} {$i < 3} {incr i} { catch {xschem abort_operation} } ; xschem unselect_all }
  proc rest_tool {} {
    motion 261.5 78.5 ; press 261.5 78.5
    for {set i 1} {$i <= 6} {incr i} { motion [expr {261.5 + 5 * $i}] [expr {78.5 + 2 * $i}] $::B1MASK }
    catch {xschem abort_operation}
    release 291.5 90.5
  }
  set CTRL 4 ; set ALT 8
  xhair 1 1 2
  leave_tool
  motion 260 50 $CTRL ; motion 261.5 78.5 $CTRL ; set h [hov]
  press 261.5 78.5 $CTRL ; release 261.5 78.5 $CTRL ; set s [selkeys] ; set u [xschem get ui_state]
  leave_tool
  check "NB2223-K1 a LIMIT, stated (issue 2223, Limits): with Ctrl held the box is on R2's lower pin, and the Ctrl click\
 there takes no pin: it begins a wire from the device's pin" [expr {$h eq $PL2 && $PL2 ni $s && ($u & 1)}] \
    "(outline '$h'; the Ctrl click selected {$s} and left ui_state $u)"
  motion 260 50 $ALT ; motion 261.5 78.5 $ALT ; set h [hov]
  press 261.5 78.5 $ALT ; release 261.5 78.5 $ALT ; set s [selkeys] ; set u [xschem get ui_state]
  leave_tool
  check "NB2223-K2 a LIMIT, stated (issue 2223, Limits): with Alt held the box is on the pin, and the Alt click takes\
 nothing" [expr {$h eq $PL2 && $s eq {}}] "(outline '$h'; the Alt click selected {$s} and left ui_state $u)"
  xschem select_at 170 20 ; set had [selkeys]
  motion 150 30 ; motion 141.5 21.5 ; set h [hov]
  set k [drag_kind 141.5 21.5 30 12]
  leave_tool
  check "NB2223-K3 wire 3 SELECTED, the crosshair on R1's upper pin where it ends: a press picks the selected wire up, and\
 the outline is on the wire, not on the pin" [expr {$had eq {wire#3} && $h eq {wire#3} && $k eq {MOVE}}] \
    "(selected {$had}; outline '$h'; the drag: $k)"
  set ::persistent_command 1
  rest_tool
  set lc [xschem get last_command]
  xschem set readonly 1
  motion 260 50 ; motion 261.5 78.5 ; set h [hov]
  click 261.5 78.5 ; set s [selkeys]
  xschem set readonly 0
  leave_tool
  set ::persistent_command 0
  check "NB2223-K4 the persistent wire tool at rest in a READ-ONLY window: a press there begins no wire, it takes the pin,\
 and the outline is on the pin" [expr {$lc != 0 && $h eq $PL2 && $s eq [list $PL2]}] \
    "(last_command $lc; outline '$h'; the click selected {$s})"
  # the state changes and the pointer does not move: the outline is read again at the key or the click
  motion 260 50 ; motion 261.5 78.5 ; set h0 [hov]
  key 261.5 78.5 97 $CTRL ; set n [llength [xschem selection]] ; set h [hov]
  press 261.5 78.5
  for {set i 1} {$i <= 6} {incr i} { motion [expr {261.5 + 5 * $i}] [expr {78.5 + 2 * $i}] $::B1MASK }
  set u [xschem get ui_state]
  catch {xschem abort_operation} ; release 291.5 90.5
  leave_tool
  check "NB2223-K5 the pointer still on R2's lower pin, Ctrl-A: with NO motion the outline goes from the pin to R2, and a\
 press and a drag there moves the selection, as the outline says" [expr {$h0 eq $PL2 && $n > 2 && $h eq $R2 && ($u & 32)}] \
    "(outline before '$h0'; $n selected after the key; outline after it, no motion: '$h'; in mid drag ui_state $u)"
  motion 150 30 ; motion 141.5 21.5 ; set h0 [hov] ; set obj [at 140 20]
  xschem hilight_net_interactive ; update idletasks
  set h [hov] ; set u [xschem get ui_state]
  catch {xschem abort_operation} ; catch {xschem unhilight_all}
  leave_tool
  check "NB2223-K6 the pointer still on R1's upper pin, the net highlight mode entered by its command (the Cadence-style\
 key 9 is a Tk binding to it): with NO motion the outline goes from the pin to the object whose net the mode's click\
 takes" [expr {$h0 eq $PU1 && $u != 0 && $obj ne {} && $h eq $obj}] \
    "(outline before '$h0'; in the mode, no motion: '$h'; the object there: $obj; ui_state $u)"
  set ::persistent_command 1
  rest_tool
  motion 260 50 ; motion 261.5 78.5 ; set h0 [hov]
  click 261.5 78.5 ; set u1 [xschem get ui_state]
  key 261.5 78.5 65307 ; set u2 [xschem get ui_state] ; set lc2 [xschem get last_command] ; set h [hov]
  leave_tool
  set ::persistent_command 0
  check "NB2223-K7 the persistent wire tool at rest, a wire begun by a click at R2's lower pin, then the Escape key: the wire\
 and the tool go (the Cadence profile), and with NO motion the outline is on the pin" \
    [expr {$h0 eq $R2 && ($u1 & 1) && $u2 == 0 && $lc2 == 0 && $h eq $PL2}] \
    "(at rest outline '$h0'; after the click ui_state $u1; after Escape ui_state $u2, last_command $lc2, outline '$h')"
  motion 260 50 ; motion 261.5 78.5 ; set h0 [hov]
  set ::en_pin_select 0 ; key 261.5 78.5 65505 ; set h1 [hov]
  set ::en_pin_select 1 ; key 261.5 78.5 65505 ; set h2 [hov]
  leave_tool
  check "NB2223-K8 the pointer still on R2's lower pin, pin selection switched off and a key press arriving (Shift; the\
 tree binds no key to the switch itself): with NO motion the outline goes to R2; switched on again and a key: the pin" \
    [expr {$h0 eq $PL2 && $h1 eq $R2 && $h2 eq $PL2}] "(outlines '$h0', '$h1', '$h2')"
  # a pick written in Tcl waits: the click is the pick's, the outline shows no pin's box
  set PLACES {140 20 143.4 20.6 141.2 23.5 260 20 262.5 22.5 258 16.5}
  proc outlines {places} { set o {} ; foreach {x y} $places { motion [expr {$x + 1}] [expr {$y + 1}] ; motion $x $y ; lappend o [hov] } ; return $o }
  set before [outlines $PLACES]
  set prevpress [bind .drw <ButtonPress-1>]
  set seized [expr {![catch {calc::_pick_seize .drw} e]}]
  set holds [cmdmode::holds .drw <ButtonPress-1>]
  set during {} ; set under {} ; set rule {}
  foreach {x y} $PLACES {
    motion [expr {$x + 1}] [expr {$y + 1}] ; motion $x $y ; lappend during [hov]
    lappend under [at [xschem get mousex_snap] [xschem get mousey_snap]]
    set t {} ; catch {set t [ase::ui::sod_terminal_at {} [xschem get mousex] [xschem get mousey]]}
    lappend rule [expr {$t eq {} ? {-} : "pin#[dict get $t inst]/[dict get $t pin]"}]
  }
  catch {calc::pick_end cancel}
  set holds2 [cmdmode::holds .drw <ButtonPress-1>] ; set back [expr {[bind .drw <ButtonPress-1>] eq $prevpress}]
  set after [outlines $PLACES]
  leave_tool
  check "NB2223-K9 while a pick written in Tcl waits (the Calculator's own seize of the canvas's press), at six places\
 within a snap step of a pin: no pin's box, the outline is the object under the crosshair, as before issue 2223;\
 before the pick and after its own end the box is on the pin. (A LIMIT, issue 2223: at the places where the pick's own\
 pin rule, asked at the arrow, takes the pin, the outline is the object too.)" \
    [expr {$seized && $holds == 1 && $holds2 == 0 && $back && $during eq $under && $before eq $after
           && [lsearch -not -glob $before pin#*] < 0 && [lsearch -glob $during pin#*] < 0
           && [llength [lsearch -all -glob $rule pin#*]] >= 2 && [llength [lsearch -all -exact $rule -]] >= 2}] \
    "(seized $seized, the registry says $holds then $holds2, the press binding back $back; outlines before {$before};\
 while the pick waits {$during}; the object under the crosshair {$under}; the pick's pin rule at the arrow {$rule};\
 after {$after})"
  proc nb_held {} { return [list .drw <ButtonPress-1> nb {}] }
  cmdmode::register nb2223_row list list nb_held
  motion 260 50 ; motion 261.5 78.5 ; set h1 [hov]
  cmdmode::unregister nb2223_row
  motion 260 50 ; motion 261.5 78.5 ; set h2 [hov]
  leave_tool
  check "NB2223-K10 the mark is the registry of command modes: any registered mode that holds the canvas's press takes the\
 pin's box away, and it is back when the mode is gone" [expr {$h1 eq $R2 && $h2 eq $PL2}] "(outlines '$h1', '$h2')"
}

# ── X: the pixels ────────────────────────────────────────────────────────────────────
band X {
  proc snapw {s} { update ; after 40 ; update ; xschem window_snapshot take $s }
  proc hexof {c} { lassign [winfo rgb . $c] r g b ; return [format "#%02x%02x%02x" [expr {$r >> 8}] [expr {$g >> 8}] [expr {$b >> 8}]] }
  xhair 0
  set HC [hexof $::hover_highlight_color]
  # R2 is brought into the window's upper left for these rows (its lower pin some 400 pixels
  # down: a short window still shows it); (230,50) is a place on nothing
  set ORG [list [xschem get xorigin] [xschem get yorigin]]
  xschem origin -220 -5
  update idletasks
  set CW [winfo width .drw] ; set CH [winfo height .drw]
  foreach {row look} {X1 classic X2 brightbox} {
    set ::selection_style $look ; xschem build_colors ; xschem redraw
    quiet
    set d01 {} ; set d02 {} ; set dr {} ; set top {} ; set box {} ; set h {}
    if {$PN ne {}} {
      lassign $PN x y
      motion 230 50 ; snapw 0
      motion $x $y ; set h [hov] ; snapw 1
      motion 230 50 ; snapw 2
      set d01 [xschem window_snapshot diff 0 1] ; set d02 [xschem window_snapshot diff 0 2]
      set top [lindex [xschem window_snapshot colors 0 1] 0]
      xschem redraw ; snapw 3 ; set dr [xschem window_snapshot diff 2 3]
      # the pin marker's box in pixels: 0.6 of the pick distance about the pin's point, two pixels of slack
      lassign [px_of 260 20] cx cy ; set hp [expr {int(ceil(0.6 * 12.0 * $tks)) + 2}]
      set box [list [expr {$cx - $hp}] [expr {$cy - $hp}] [expr {$cx + $hp}] [expr {$cy + $hp}]]
    }
    lassign $d01 n x1 y1 x2 y2
    check "NB2223-$row look $look, no crosshair, the arrow above R2's upper pin: the window gains a dashed box in the\
 hover colour that lies about the pin's point and is as wide as a selected pin's mark; with the arrow gone the\
 window is what it was, and what a fresh redraw shows" \
      [expr {$PN ne {} && $h eq $PU2 && [lindex $box 0] > 0 && [lindex $box 1] > 0 && [lindex $box 2] < $CW && [lindex $box 3] < $CH
             && $n >= 12 && $x1 >= [lindex $box 0] && $y1 >= [lindex $box 1] && $x2 <= [lindex $box 2]
             && $y2 <= [lindex $box 3] && ($x2 - $x1) >= [lindex $box 2] - [lindex $box 0] - 8 && $top eq $HC
             && [lindex $d02 0] == 0 && [lindex $dr 0] == 0}] \
      "(outline '$h'; changed px and their box: {$d01}, the pin's box {$box} in a canvas of ${CW}x$CH; their colour '$top', the hover colour $HC;\
 after the arrow left: {$d02}; against a fresh redraw: {$dr})"
  }
  foreach {row look} {X3 classic X4 brightbox} {
    set ::selection_style $look ; xschem build_colors ; xschem redraw
    quiet
    xhair 0                                     ;# no crosshair: nothing but the outline moves with the pointer
    click 260 80 ; set s [selkeys]              ;# the pin is selected: its mark is a box and a cross
    motion 230 50 ; snapw 0
    motion 260 80 ; set h [hov] ; snapw 1
    motion 230 50 ; snapw 2
    xschem redraw ; snapw 3
    set d01 [xschem window_snapshot diff 0 1] ; set d02 [xschem window_snapshot diff 0 2] ; set dr [xschem window_snapshot diff 2 3]
    set s2 [selkeys]
    lassign [px_of 260 80] cx cy
    check "NB2223-$row look $look, no crosshair, R2's lower pin SELECTED and the arrow brought back onto it: the outline is on the\
 pin; with the pointer gone the selected pin's mark is whole (the window is what it was, and what a fresh redraw\
 shows) and the pin is still selected" \
      [expr {$s eq [list $PL2] && $h eq $PL2 && $cx > 12 && $cy > 12 && $cx < $CW - 12 && $cy < $CH - 12
             && [lindex $d01 0] > 0 && [lindex $d02 0] == 0 && [lindex $dr 0] == 0 && $s2 eq [list $PL2]}] \
      "(selected {$s}; outline '$h'; the pin at pixel ($cx,$cy) of a canvas of ${CW}x$CH; with the outline on: {$d01}; after it left: {$d02}; against a fresh redraw: {$dr}; selected at the end {$s2})"
    quiet
  }
  catch {xschem window_snapshot free}
  xschem origin {*}$ORG
  if {$keep(selection_style) ne {}} { set ::selection_style $keep(selection_style) ; xschem build_colors ; xschem redraw }
}
}

# ── S: the release that keeps only the clicked object ────────────────────────────────
band S {
  set ::cadence_compat 1 ; set ::en_pin_select 1
  # the objects selected first, then one click at (x,y); what is selected after it
  proc keep_click {pre x y} {
    quiet
    foreach p $pre { xschem select_at [lindex $p 0] [lindex $p 1] add }
    set had [selkeys]
    xschem set_modify 0
    click $x $y
    set s [selkeys] ; set m [xschem get modified] ; set u [xschem get ui_state]
    quiet
    return [list $had $s $m $u]
  }
  xhair 0
  set r [keep_click {{50 20} {50 24}} 50 24.2]
  check "NB2224-S1 WITHOUT a crosshair, wires 0 and 1 selected, a click with the arrow on wire 1 (its snap point is on\
 wire 0): wire 1 alone is kept, the object under the arrow" \
    [expr {[lindex $r 0] eq {wire#0 wire#1} && [lindex $r 1] eq {wire#1}}] "(selected before {[lindex $r 0]}, after the click {[lindex $r 1]})"
  set r [keep_click {{50 20} {50 45}} 50 45.8]
  check "NB2224-S2 WITHOUT a crosshair, wires 0 and 2 selected, a click with the arrow on wire 2 (its snap point is on\
 nothing): wire 2 alone is kept" \
    [expr {[lindex $r 0] eq {wire#0 wire#2} && [lindex $r 1] eq {wire#2}}] "(selected before {[lindex $r 0]}, after the click {[lindex $r 1]})"
  set r [keep_click {{50 20} {50 45}} 50 20.3]
  check "NB2224-S3 WITHOUT a crosshair, the arrow and its snap point both on wire 0: wire 0 alone is kept, the sheet\
 is not modified and nothing is left in hand, as before" \
    [expr {[lindex $r 0] eq {wire#0 wire#2} && [lindex $r 1] eq {wire#0} && [lindex $r 2] eq {0} && ([lindex $r 3] & ~8) == 0}] \
    "(selected before {[lindex $r 0]}, after the click {[lindex $r 1]}; modified [lindex $r 2]; ui_state [lindex $r 3])"
  set r [keep_click {{50 20} {50 45}} 50 16]
  check "NB2224-S4 WITHOUT a crosshair, the arrow on nothing beside wire 0 (its snap point is on wire 0): the click\
 is one on nothing and leaves nothing selected, as before" \
    [expr {[lindex $r 0] eq {wire#0 wire#2} && [lindex $r 1] eq {}}] "(selected before {[lindex $r 0]}, after the click {[lindex $r 1]})"
  xhair 1 1 2
  set r [keep_click {{50 20} {50 24}} 50 24.2]
  check "NB2224-S5 WITH a crosshair that stands for the pointer, wires 0 and 1 selected, the arrow on wire 1 and the\
 crosshair on wire 0: wire 0 alone is kept, the object the press took, as before" \
    [expr {[lindex $r 0] eq {wire#0 wire#1} && [lindex $r 1] eq {wire#0}}] "(selected before {[lindex $r 0]}, after the click {[lindex $r 1]})"
  set r [keep_click {{50 20} {50 45}} 50 45.8]
  check "NB2224-S6 WITH the crosshair, wires 0 and 2 selected, the arrow on wire 2 and the crosshair on nothing: the\
 click is one on nothing and leaves nothing selected, as before" \
    [expr {[lindex $r 0] eq {wire#0 wire#2} && [lindex $r 1] eq {}}] "(selected before {[lindex $r 0]}, after the click {[lindex $r 1]})"
  xhair 1 0 2
  set r [keep_click {{50 20} {50 24}} 50 24.2]
  check "NB2224-S7 a small crosshair that does NOT stand for the pointer (use_cursor_for_selection 0): the arrow\
 decides, wire 1 alone is kept" \
    [expr {[lindex $r 0] eq {wire#0 wire#1} && [lindex $r 1] eq {wire#1}}] "(selected before {[lindex $r 0]}, after the click {[lindex $r 1]})"
  xhair 0
  set r [keep_click {{50 20} {50 24} {50 45} {260 50}} 50 24.2]
  check "NB2224-S8 WITHOUT a crosshair, three wires and R2 selected, a click with the arrow on wire 1: wire 1 alone\
 is kept" [expr {[llength [lindex $r 0]] == 4 && [lindex $r 1] eq {wire#1}}] "(selected before {[lindex $r 0]}, after the click {[lindex $r 1]})"
}

# ── L: the release's line in the session log ─────────────────────────────────────────
band L {
  set LOGFN {}
  catch {set LOGFN [xschem get actionlog_filename]}
  if {$LOGFN eq {} || ![file exists $LOGFN]} {
    puts "skip: NB2224-L1 L2 the line of the release in the session log (needs the session log: run with --logdir)"
  } else {
    proc loglines {} { set fd [open $::LOGFN r] ; set b [read $fd] ; close $fd ; return [split [string trimright $b \n] \n] }
    # the click of a row of band S; then the LAST select_at line it wrote, run again on an empty selection
    proc logged_click {pre x y} {
      quiet
      foreach p $pre { xschem select_at [lindex $p 0] [lindex $p 1] add }
      xschem set cadsnap 10                         ;# a line of its own: the held lines reach the file
      set n0 [llength [loglines]]
      click $x $y
      set took [selkeys]
      xschem set cadsnap 10
      set line {}
      foreach l [lrange [loglines] $n0 end] { if {[string match {xschem select_at *} $l]} { set line $l } }
      quiet
      set again {}
      if {$line ne {}} { catch {uplevel #0 $line} ; set again [selkeys] }
      quiet
      return [list $took $line $again]
    }
    xhair 1 1 2
    set r [logged_click {{50 20} {50 24}} 50 24.2]
    check "NB2224-L1 WITH the crosshair on wire 0 and the arrow on wire 1, both selected: the click keeps wire 0 and its\
 line in the session log, run again, selects wire 0, as before" \
      [expr {[lindex $r 0] eq {wire#0} && [lindex $r 1] ne {} && [lindex $r 2] eq {wire#0}}] \
      "(kept {[lindex $r 0]}; the line {[lindex $r 1]}; run again it selects {[lindex $r 2]})"
    # WITHOUT a crosshair a click's line names the place the click READ, the arrow's own place (issue 2225:
    # log_action_stash_select_at()), so the line given again selects the object the session kept. Until
    # that repair the line carried the SNAPPED place and, given again, took another object: this row stated
    # that limit (issue 2224, Open 1) and was turned at the join of the two items.
    xhair 0
    set r [logged_click {{50 20} {50 24}} 50 24.2]
    set p [logged_click {} 50 24.2]
    check "NB2224-L2 WITHOUT a crosshair, wires 0 and 1 selected, the arrow on wire 1: the click keeps wire 1, and its\
 line in the session log names the place the click read, as a plain click's line does: given again it selects\
 wire 1, the object the session kept (the join of issues 2224 and 2225)" \
      [expr {[lindex $r 0] eq {wire#1} && [lindex $p 0] eq {wire#1} && [lindex $r 1] ne {} && [lindex $r 1] eq [lindex $p 1]
             && [lindex $r 2] eq {wire#1}}] \
      "(kept {[lindex $r 0]}; its line {[lindex $r 1]}; a plain click there takes {[lindex $p 0]}, its line {[lindex $p 1]};\
 either line run again selects {[lindex $r 2]})"
  }
}

# ── M: a pick that really waits and its Escape key; a key with the pointer off the canvas; a share directory
#       without the registry; a key that arrives through ANOTHER window's canvas (display only; last, so that
#       its windows meet no other band) ──
if {!$HAVEX} {
  puts "skip: NB2223-M1 M2 M3 M4 a key through another window's canvas, a real pick's Escape, a key with the pointer off the canvas, no registry (no DISPLAY: nothing is outlined)"
} else {
band M {
  xhair 0 ; set ::cadence_compat 1 ; set ::en_pin_select 1 ; set ::hover_highlight 1 ; set ::persistent_command 0
  leave_tool ; xschem callback .drw 7 100 100 0 0 0 0
  set EDP [bind .drw <ButtonPress-1>]
  # M2: the Results window's pick armed by its own door, ended by the Escape KEY on the canvas
  catch {rdw::open} ; update
  motion 260 50 ; motion 260 20 ; set b0 [hov]
  set armed [expr {[catch {rdw::pick_start} r] ? "ERR:$r" : $r}] ; update idletasks
  set hd1 [cmdmode::holds .drw <ButtonPress-1>]
  motion 260 50 ; motion 260 20 ; set b1 [hov]
  catch {focus -force .drw} ; update ; event generate .drw <Key-Escape> ; update
  set hd2 [cmdmode::holds .drw <ButtonPress-1>] ; set bk [expr {[bind .drw <ButtonPress-1>] eq $EDP}]
  motion 260 50 ; motion 260 20 ; set b2 [hov]
  if {$hd2 ne {0}} { catch {rdw::pick_end} }
  catch {rdw::close} ; catch {destroy .rdw} ; update
  check "NB2223-M2 a pick that really waits (the Results window's, armed by rdw::pick_start): no pin's box while it\
 waits; after the Escape KEY on the canvas the registry says 0, the press is the editor's again and the pin's box is\
 back at the next read" \
    [expr {$b0 eq $PU2 && $armed eq {1} && $hd1 eq {1} && $b1 eq $R2 && $hd2 eq {0} && $bk && $b2 eq $PU2}] \
    "(before '$b0'; armed $armed, the registry $hd1; while it waits '$b1'; after Escape the registry $hd2, the press binding back $bk, the outline '$b2')"
  # M3: the pointer has left the canvas: a key draws no outline
  leave_tool ; xschem callback .drw 7 100 100 0 0 0 0
  motion 260 50 ; motion 260 80 ; set c0 [hov]
  lassign [px_of 260 80] ppx ppy
  xschem callback .drw 8 $ppx $ppy 0 0 0 0 ; update idletasks ; set c1 [hov]
  update ; after 40 ; update ; xschem window_snapshot take 0
  xschem callback .drw 2 $ppx $ppy 65505 0 0 0 ; set c2 [hov]
  xschem callback .drw 2 $ppx $ppy 65307 0 0 0 ; set c3 [hov]
  update ; after 40 ; update ; xschem window_snapshot take 1
  set dpx [lindex [xschem window_snapshot diff 0 1] 0]
  catch {xschem window_snapshot free}
  xschem callback .drw 7 $ppx $ppy 0 0 0 0 ; motion 260 50 ; motion 260 80 ; set c4 [hov]
  check "NB2223-M3 after the pointer left the canvas a key press draws no outline (a Shift and an Escape that carry\
 the pin's place: no outline, no pixel changed); with the pointer back the pin's box is there" \
    [expr {$c0 eq $PL2 && $c1 eq {} && $c2 eq {} && $c3 eq {} && $dpx == 0 && $c4 eq $PL2}] \
    "(on the pin '$c0'; after the leave '$c1'; after Shift '$c2'; after Escape '$c3'; pixels changed $dpx; back '$c4')"
  # M4: no cmdmode::holds (a share directory without it): the box stays and nothing is printed
  set sd [test_scratch nb2223m4] ; set lf [file join $sd err.log] ; set body {} ; set d1 ? ; set d2 ?
  rename ::cmdmode::holds ::cmdmode::nb2223_holds_away
  catch {
    xschem log $lf
    motion 260 50 ; motion 260 20 ; set d1 [hov] ; motion 260 50 ; motion 260 80 ; set d2 [hov]
    xschem log
  }
  rename ::cmdmode::nb2223_holds_away ::cmdmode::holds
  set had [file exists $lf]
  if {$had} { set fp [open $lf r] ; set body [read $fp] ; close $fp }
  catch {test_scratch_drop $sd}
  check "NB2223-M4 where cmdmode::holds is not there the pin's box stays (no mode holds) and nothing is printed" \
    [expr {$d1 eq $PU2 && $d2 eq $PL2 && $had && ![string match *cmdmode* $body]}] \
    "(outlines '$d1', '$d2'; the messages captured: $had; what was printed about the registry: {[string range [string trim $body] 0 160]})"
  # M1: two windows of their own; the REAL pointer rests on a pin of the second (the current one); a key press
  # arrives through the MAIN canvas, carrying a place measured from the main canvas
  leave_tool
  set ptr0 [winfo pointerxy .] ; set m1 {not run} ; set ok1 0
  set ex [file normalize [file join $here .. .. xschem_library examples nand2.sch]]
  catch {
    xschem new_schematic create_window {} $ex ; update ; after 400 ; update
    set cw [xschem get current_win_path]
    if {$cw eq {.drw} || ![winfo exists $cw]} { error "no second window ('$cw')" }
    set top [winfo toplevel $cw] ; wm geometry $top 600x450+380+140 ; update ; after 400 ; update ; raise $top ; update
    xschem zoom_full ; update ; after 200 ; update
    event generate $cw <Motion> -warp 1 -x 12 -y 12 ; update ; after 200 ; update
    set q1 {} ; set q2 {} ; set W [winfo width $cw] ; set Hh [winfo height $cw]
    for {set py 20} {$py < $Hh - 20 && $q2 eq {}} {incr py 7} { for {set px 20} {$px < $W - 20} {incr px 7} {
      xschem callback $cw 6 $px $py 0 0 0 0 ; set h [hov] ; if {$h eq {}} continue
      if {$q1 eq {}} { if {[string match pin#* $h]} { set q1 [list $px $py $h] } } \
      elseif {![string match pin#* $h] && abs($px - [lindex $q1 0]) + abs($py - [lindex $q1 1]) > 80} { set q2 [list $px $py $h] ; break } } }
    if {$q2 eq {}} { error "no two places found ($q1)" }
    lassign $q1 ax ay ah ; lassign $q2 bx by bh
    event generate $cw <Motion> -warp 1 -x [expr {$ax + 4}] -y [expr {$ay + 4}] ; update ; after 200 ; update
    event generate $cw <Motion> -warp 1 -x $ax -y $ay ; update ; after 300 ; update
    set kx [expr {[winfo pointerx .] - [winfo rootx .drw]}] ; set ky [expr {[winfo pointery .] - [winfo rooty .drw]}]
    set h0 [hov] ; update ; after 40 ; update ; xschem window_snapshot take 0
    xschem callback .drw 2 $kx $ky 65505 0 0 0 ; set w1 [xschem get current_win_path] ; set h1 [hov]
    xschem callback .drw 2 $bx $by 65505 0 0 0 ; set w2 [xschem get current_win_path] ; set h2 [hov]
    update ; after 40 ; update ; xschem window_snapshot take 1
    set dp1 [lindex [xschem window_snapshot diff 0 1] 0]
    xschem callback $cw 2 $ax $ay 65505 0 0 0 ; set h3 [hov]
    set ok1 [expr {[string match pin#* $h0] && $h1 eq $h0 && $h2 eq $h0 && $h3 eq $h0 && $w1 eq $cw && $w2 eq $cw && $dp1 == 0}]
    set m1 "the real pointer at $ax,$ay of $cw: the outline '$h0'; after a Shift key through .drw carrying $kx,$ky '$h1'\
 (current $w1); carrying $bx,$by, where that window holds '$bh', '$h2' (current $w2); pixels of the window changed $dp1;\
 the key through the window's own canvas '$h3'"
  } e1
  if {!$ok1 && $m1 eq {not run}} { set m1 "raised: $e1" }
  catch {xschem window_snapshot free}
  catch { set cw2 [xschem get current_win_path] ; if {$cw2 ne {.drw}} { xschem new_schematic destroy $cw2 {} } } ; update
  catch { event generate . <Motion> -warp 1 -x [expr {[lindex $ptr0 0] - [winfo rootx .]}] -y [expr {[lindex $ptr0 1] - [winfo rooty .]}] } ; update
  set backw [xschem get current_win_path]
  xschem callback .drw 7 100 100 0 0 0 0 ; leave_tool
  check "NB2223-M1 two windows of their own, the real pointer resting on a pin of the current one: a key press that\
 arrives through the OTHER window's canvas leaves the outline under the pointer as it was and draws nothing (the\
 outline is read again only for an event of the context's own canvas); the control, the key through the window's own\
 canvas, keeps it too" [expr {$ok1 && $backw eq {.drw}}] "($m1; back on '$backw')"
}
}

# the sheet is what the fixture made: no row left a wire or moved a device
quiet
check "NB2223-P9 at the end the sheet holds the fixture's wires and R2 stands where it stood" \
  [expr {[xschem get wires] == $NW && [at 260 50] eq $R2 && [pinkey 260 80] eq $PL2}] "(wires [xschem get wires] of $NW; (260,50)=[at 260 50])"

} err]} {
  puts "FATAL-ERR: $err"
  catch {puts $::errorInfo}
  incr fail
}
catch {xschem abort_operation}
catch {xschem unselect_all}
foreach v {draw_crosshair use_cursor_for_selection crosshair_size cadence_compat en_pin_select flylines hover_highlight
           snap_cursor persistent_command selection_style} { if {$keep($v) ne {}} { set ::$v $keep($v) } }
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
