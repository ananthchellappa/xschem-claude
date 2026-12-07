## test_window_opens_inside_screen_1955.tcl -- issue 1955: a window or form that would
## open off the screen is brought inside it.
##
## Run:  tests/headless/run_suites.sh [--nogui] test_window_opens_inside_screen_1955
##
## THE USER'S CASE. A `geometry` file saved on a larger screen put the main window at
## a place whose right and lower edges are past a 1366x768 screen, and `Edit
## Properties`, which opens by the pointer, opened with `OK` past the edge.
##
## THE ROOM IS THE PRODUCT'S ONE PROC `screen_room`, AND THIS SUITE ANSWERS FOR IT. A
## suite cannot change the screen, and a window manager moves some windows by itself;
## a room that ends INSIDE the screen is one the window manager knows nothing about,
## so a row that is green is green for the product's reason. Every row sets the room
## it speaks about; the rows P are arithmetic and run on both arms, the rows D read
## windows and print `skip:` without a display.
##
## P  the rule: inside stays to the character, and so does a place a few pixels past
##    an edge (the product's tolerance); further out is moved, each axis for itself;
##    a window larger than the room keeps its top left corner; the size is never
##    changed; a second monitor reported as one wide screen is inside; a window that
##    has to move leaves a task bar's height below it, and a title bar's height above
##    it where the frame's top reads as nothing.
## U  the user's own saved positions (read only, from the real HOME the arm names):
##    every one that is inside a 1920x1080 screen comes back character for character,
##    and on a screen as large as the box that holds them all none moves.
## D  set_geom gives a saved place back inside the room; one that is inside is given
##    back as saved; a window brought inside does not overwrite the saved place until
##    the user moves it, and its note goes with the window; a form by the pointer has
##    its buttons in the room, also when it grows before it is shown, and is placed
##    before it is shown; Edit Properties, a pin's form, a question and the sheet's
##    own properties opened with the pointer in the room's corner are inside it, and
##    with room on every side they open by the pointer; the product's own
##    `screen_room`, `screen_frame` and `screen_menubar` on this display, on a window
##    with a menu bar and on one without. Run it with `AUDIT_WM=none` too: the frame's
##    top reads as nothing there, which is what rows D12 and D14 are about.

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc b_finish {} {
  global fail npass
  if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
    exit 0
  }
  puts "RESULT: $fail FAILED ($npass passed)"
  exit 1
}

set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]

# The room every row speaks about: set ::room, and the product reads it. The
# product's own proc is kept as `product_screen_room` for the row that runs it.
set ::room {0 0 1366 768}
set have_rule [llength [info commands geom_inside_screen]]
catch {rename product_screen_room {}}
if {[llength [info commands screen_room]]} { rename screen_room product_screen_room }
proc screen_room {win} { return $::room }
# The unrepaired code has no such proc: a row then reads the geometry untouched,
# which is what that code hands to the window manager.
# The rows P give the frame themselves ({fw fh top bottom}: by default a border
# of 4 on each side and a title bar, no margins) and the tolerance (0 unless
# the row is about it), so they read the same on both arms and whatever the
# product's own figures are. `inside_p` takes the product's tolerance.
proc inside {geom {w {}} {h {}} {frame {8 30 0 0}} {tol 0}} {
  if {!$::have_rule} { return $geom }
  if {[catch {geom_inside_screen . $geom $w $h $frame $tol} r]} { return "error: $r" }
  return $r
}
proc inside_p {geom {frame {8 30 30 48}}} {
  if {!$::have_rule} { return $geom }
  if {[catch {geom_inside_screen . $geom {} {} $frame} r]} { return "error: $r" }
  return $r
}
proc tol_p {} { if {[catch {screen_tolerance} t]} { return 0 } ; return $t }

## ---------------------------------------------------------------- P: the rule
set ::room {0 0 1366 768}
check "P1 a place saved on a larger screen is moved inside, the size kept" \
  [inside 1307x1040+844+183] 1307x1040+51+0
check "P2 a place that is inside comes back character for character" \
  [list [inside 800x600+15+15] [inside 800x600+566+168] [inside 1366x768+0+0]] \
  {800x600+15+15 800x600+566+168 1366x768+0+0}
check "P3 past the right edge only: moved left, the height untouched" \
  [inside 800x600+700+100] 800x600+558+100
check "P4 past the lower edge only: moved up, the column untouched" \
  [inside 800x600+100+400] 800x600+100+138
check "P5 a window larger than the room keeps its top left corner in it" \
  [inside 2000x1500+300+200] 2000x1500+0+0
check "P6 far left of the room, or far above it: brought to the edge" \
  [list [inside 800x600+-300+50] [inside 800x600+50+-40]] {800x600+0+50 800x600+50+0}
check "P7 a place with no size takes the size the caller gives" \
  [inside +1305+502 520 420] +838+318
check "P8 a geometry anchored to the right or lower edge is left alone" \
  [list [inside 800x600-5-5] [inside {}]] {800x600-5-5 {}}
set ::room {0 0 3840 1080}
check "P9 two monitors reported as one wide screen: a window on the second stays" \
  [inside 1307x1040+2200+10] 1307x1040+2200+10
# A place a few pixels past an edge is a place its user (or their window manager)
# chose: a maximised window with its border past the edges, one snapped to the
# left edge, 7 past the right edge, 8 past the lower edge (the second reader's
# four, on two monitors side by side). With the product's own tolerance.
set ::room {0 0 5120 1440}
check "P11 a place a few pixels past an edge stays to the character (four measured cases)" \
  [list [inside_p 2576x1416+-8+-8] [inside_p 1296x1400+-7+0] [inside_p 1287x1380+3840+31] \
        [inside_p 1000x800+404+648]] \
  {2576x1416+-8+-8 1296x1400+-7+0 1287x1380+3840+31 1000x800+404+648}
set t [tol_p]
check "P12 past an edge by the tolerance stays, by one pixel more is brought inside" \
  [list [inside_p 1000x800+[expr {4120 + $t}]+100] [inside_p 1000x800+[expr {4121 + $t}]+100] \
        [inside_p 1000x800+100+[expr {640 + $t}]] [inside_p 1000x800+-${t}+100] \
        [inside_p 1000x800+-[expr {$t + 1}]+100] [expr {$t >= 8 && $t < 30}]] \
  [list 1000x800+[expr {4120 + $t}]+100 1000x800+4112+100 1000x800+100+[expr {640 + $t}] \
        1000x800+-${t}+100 1000x800+0+100 1]
check "P13 each axis for itself: the one that is inside stays when the other moves" \
  [list [inside_p 1000x800+4500+300] [inside_p 1000x800+300+1300]] \
  {1000x800+4112+300 1000x800+300+562}
# The margins of a window that has to move: a task bar below it, and a title bar
# above it where the frame's top reads as nothing ({fw fh top bottom}).
set ::room {0 0 1366 768}
check "P14 moved up from the lower edge: a task bar's height is left free below" \
  [list [inside 800x400+100+700 {} {} {8 30 0 48}] [inside 800x400+100+700 {} {} {8 8 30 48}]] \
  {800x400+100+290 800x400+100+312}
check "P15 moved to the top edge: a title bar's height is left free where the frame reads as nothing" \
  [list [inside 1307x1040+844+183 {} {} {8 8 30 48}] [inside 800x400+100+-300 {} {} {8 8 30 48}] \
        [inside 1307x1040+844+183 {} {} {8 30 0 48}]] \
  {1307x1040+51+30 800x400+100+30 1307x1040+51+0}
check "P16 a window that does not move is not touched by the margins" \
  [list [inside 800x700+100+60 {} {} {8 8 30 48}] [inside 800x760+100+0 {} {} {8 8 30 48}]] \
  {800x700+100+60 800x760+100+0}
set ::room {0 0 1920 1080}
check "P10 at 1920x1080 a place inside stays, the card's main window is moved" \
  [list [inside 1110x713+0+0] [inside 900x700+1000+300] [inside 1307x1040+844+183]] \
  {1110x713+0+0 900x700+1000+300 1307x1040+605+10}

## ------------------------------------------- U: the user's own saved positions
set gfile [file join [test_real_home] .xschem geometry]
if {![file readable $gfile]} {
  puts "skip: U1 no saved window positions in the real HOME ($gfile): nothing to read"
} else {
  set ::room {0 0 1920 1080}
  set n_in 0 ; set n_out 0 ; set changed {} ; set all {} ; set bx 0 ; set by 0
  set fd [open $gfile r]
  while {[gets $fd line] >= 0} {
    if {[catch {llength $line} n] || $n < 2} continue
    set g [lindex $line 1]
    if {![regexp {^([0-9]+)x([0-9]+)\+(-?[0-9]+)\+(-?[0-9]+)$} $g -> w h x y]} continue
    if {$x >= 0 && $y >= 0} {
      lappend all $g
      if {$x + $w > $bx} { set bx [expr {$x + $w}] }
      if {$y + $h > $by} { set by [expr {$y + $h}] }
    }
    if {$x >= 0 && $y >= 0 && $x + $w <= 1920 && $y + $h <= 1080} {
      incr n_in
      if {[inside_p $g] ne $g} { lappend changed $g }
    } else {
      incr n_out
    }
  }
  close $fd
  if {$n_in == 0} {
    puts "skip: U1 none of the saved positions is inside 1920x1080 ($n_out are not): nothing to compare"
  } else {
    puts "note: U1 read $n_in saved positions inside 1920x1080, $n_out not inside"
    check "U1 every saved position that is inside 1920x1080 is given back as saved" $changed {}
  }
  # The screen (or the monitors side by side) the positions were saved on is at
  # least as large as the box that holds them all: on it nothing moves.
  if {![llength $all]} {
    puts "skip: U2 no saved position to read in $gfile"
  } else {
    set ::room [list 0 0 $bx $by]
    set changed {}
    foreach g $all { if {[inside_p $g] ne $g} { lappend changed $g } }
    puts "note: U2 [llength $all] saved positions, the box that holds them all is ${bx}x${by}"
    check "U2 on a screen as large as the box that holds every saved position, none moves" $changed {}
  }
}

## --------------------------------------------------------- D: windows (display)
if {![info exists ::has_x] || [info commands winfo] eq {}} {
  puts "skip: D1 D2 D3 D4 D5 D6 D7 D8 D9 D10 D11 D12 D13 D14 D15 D16 D17 D18 every row reads a window on a display (no DISPLAY)"
  b_finish
}

# A room that ends inside the screen whatever AUDIT_SCREEN is.
set sw [winfo screenwidth .] ; set sh [winfo screenheight .]
set rw [expr {$sw - 300}] ; set rh [expr {$sh - 200}]
set ::room [list 0 0 $rw $rh]
puts "note: screen ${sw}x${sh}, room ${rw}x${rh}, window manager: [expr {[catch {exec sh -c {command -v wmctrl >/dev/null && wmctrl -m | head -n1}} wm] ? {unknown} : $wm}]"

proc settle {} { update ; update idletasks ; update }
# Horizontally inside the room, the top in it, and the lower edge in it too
# unless the window is as high up as a moved window can be (it is then taller
# than the room allows).
proc in_room_or_top {w} {
  lassign $::room x0 y0 x1 y1
  set x [winfo rootx $w] ; set y [winfo rooty $w]
  expr {$x >= $x0 && $x + [winfo width $w] <= $x1 && $y >= $y0
        && ($y + [winfo height $w] <= $y1 || $y <= $y0 + 120)}
}
# The first place a form is SHOWN at (its own area on the root, at its first
# <Map>): {x y w h}, or {} while it has not appeared.
proc watch_map {w} {
  unset -nocomplain ::first_map($w)
  bind Dialog <Map> {+if {![info exists ::first_map(%W)] && [winfo toplevel %W] eq "%W"} {
    set ::first_map(%W) [list [winfo rootx %W] [winfo rooty %W] [winfo width %W] [winfo height %W]]
  }}
  bind Toplevel <Map> [bind Dialog <Map>]
}
proc first_in_room {w} {
  if {![info exists ::first_map($w)]} { return never-shown }
  lassign $::first_map($w) x y ww hh
  lassign $::room x0 y0 x1 y1
  expr {$x >= $x0 && $y >= $y0 && $x + $ww <= $x1 && $y + $hh <= $y1}
}
proc pos_of {geom} {
  if {[regexp {\+(-?[0-9]+)\+(-?[0-9]+)$} $geom -> x y]} { return [list $x $y] }
  return {? ?}
}
# 1 when the widget's rectangle on the root lies inside the room.
proc in_room {w} {
  lassign $::room x0 y0 x1 y1
  set x [winfo rootx $w] ; set y [winfo rooty $w]
  expr {$x >= $x0 && $y >= $y0 && $x + [winfo width $w] <= $x1 && $y + [winfo height $w] <= $y1}
}
# Poll with a bound: the window manager confirms a move in its own time.
proc wait_for {script {bound_ms 6000}} {
  set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < $bound_ms} {
    settle
    if {[uplevel #0 $script]} { return 1 }
    after 40
  }
  return 0
}

# Poll, with a bound, until the window has kept one geometry for 300 ms: a form
# can still grow while it is being shown.
proc stable {w {bound_ms 4000}} {
  set t0 [clock milliseconds] ; set last {} ; set since $t0
  while {[clock milliseconds] - $t0 < $bound_ms} {
    settle
    if {![winfo exists $w]} { return 0 }
    set g [wm geometry $w]
    if {$g ne $last} { set last $g ; set since [clock milliseconds] }
    if {[clock milliseconds] - $since >= 300} { return 1 }
    after 40
  }
  return 0
}

# The product's own room on this display: no virtual root here, so the whole screen.
check "D10 the product's own screen_room reads this display" \
  [expr {[catch {product_screen_room .} r] ? "no proc" : $r}] [list 0 0 $sw $sh]

# The frame, measured: a plain window and one WITH a menu bar, both on the screen.
# The distance from the place `wm geometry` answers to the window's own area is
# the title bar for the plain one, the title bar and the menu bar for the other.
catch {destroy .tn1955} ; catch {destroy .tm1955}
toplevel .tn1955 ; frame .tn1955.f -width 300 -height 160 ; pack .tn1955.f
toplevel .tm1955 ; menu .tm1955.mb
.tm1955.mb add cascade -label File -menu [menu .tm1955.mb.f -tearoff 0]
foreach e {One Two Three Four Five Six} { .tm1955.mb.f add command -label $e }
.tm1955 configure -menu .tm1955.mb
frame .tm1955.f -width 300 -height 160 ; pack .tm1955.f
wm geometry .tn1955 +120+140 ; wm geometry .tm1955 +520+140
wait_for {expr {[winfo ismapped .tn1955.f] && [winfo ismapped .tm1955.f]}} 4000
settle ; after 300 ; settle
proc above {w} { regexp {\+(-?[0-9]+)\+(-?[0-9]+)$} [wm geometry $w] -> gx gy ; expr {[winfo rooty $w] - $gy} }
set ttl [above .tn1955]
set bar [expr {[above .tm1955] - $ttl}]
set wm_live [expr {$ttl >= 8 ? "a window manager draws a title bar of $ttl" : "the frame's top reads as nothing ($ttl)"}]
puts "note: $wm_live ; the menu bar is $bar high ; main window: [above .] above its own area"
set fn [expr {[catch {screen_frame .tn1955} r] ? "error" : $r}]
set fm [expr {[catch {screen_frame .tm1955} r] ? "error" : $r}]
check "D11 a menu bar counts by its height on the screen, one row, not by its list" \
  [list [expr {$bar >= 16 && $bar <= 60}] \
        [expr {[catch {screen_menubar .tm1955 1} r] ? "no proc" : $r}] \
        [expr {[llength $fm] == 4 && [llength $fn] == 4 ? [lindex $fm 1] - [lindex $fn 1] : "frame $fm"}] \
        [expr {[catch {screen_menubar .} r] ? "no proc" : ($r >= 26 && $r <= 60)}]] \
  [list 1 $bar $bar 1]
check "D12 the margins: a title bar above only where the frame's top reads as nothing, a task bar below" \
  [list [lindex $fn 2] [lindex $fn 3] [expr {[lindex $fn 0] >= 8}]] \
  [list [expr {$ttl >= 8 ? 0 : 30}] 48 1]
# A window with a menu bar that has to come up from the lower edge: moved the
# least, not by the height of its menu's list.
set mh0 [winfo height .tm1955]
wm geometry .tm1955 +520+[expr {$rh + 200}]
settle
set moved 0
if {[llength [info commands place_inside_screen]]} { set moved [place_inside_screen .tm1955 0] }
wait_for {expr {[in_room .tm1955]}} 3000 ; stable .tm1955
set gap [expr {$rh - ([winfo rooty .tm1955] + [winfo height .tm1955])}]
check "D13 a window with a menu bar brought up from below ends a task bar above the edge, no higher" \
  [list $moved [in_room .tm1955] [expr {$gap >= 48 && $gap <= 48 + 40}]] {1 1 1}
# A window far above the top edge: brought to the top, a title bar's height
# below it where the frame's top reads as nothing.
wm geometry .tn1955 +120+-400
settle
if {[llength [info commands place_inside_screen]]} { place_inside_screen .tn1955 0 }
wait_for {expr {[in_room .tn1955]}} 3000 ; stable .tn1955
regexp {\+(-?[0-9]+)\+(-?[0-9]+)$} [wm geometry .tn1955] -> tx ty
check "D14 a window brought down from above the top edge: its title bar has room" \
  [list [in_room .tn1955] $ty] [list 1 [expr {$ttl >= 8 ? 0 : 30}]]
destroy .tn1955 ; destroy .tm1955

set fixture [test_scratch geom1955]
set saved_ucd $USER_CONF_DIR
set USER_CONF_DIR $fixture
unset -nocomplain initial_geometry
set saved_fullscreen $fullscreen
set fullscreen 0
set geom0 [wm geometry .]

# A window as large as fits the room, saved where a larger screen had space for it.
set bw [expr {$rw - 200}] ; set bh [expr {$rh - 150}]
set bx [expr {$rw - 400}] ; set by [expr {$rh - 300}]
set big ${bw}x${bh}+${bx}+${by}
# And one that is inside the room on any screen the suite is run at.
set ingeom [expr {$rw - 400}]x[expr {$rh - 250}]+115+120
proc write_fixture {} {
  set fd [open $::fixture/geometry w]
  puts $fd [list big.sch $::big 100]
  puts $fd [list in.sch $::ingeom 101]
  close $fd
}
proc saved_of {name} {
  set r {}
  set fd [open $::fixture/geometry r]
  while {[gets $fd line] >= 0} { if {[lindex $line 0] eq $name} { set r [lindex $line 1] } }
  close $fd
  return $r
}
write_fixture

set_geom . in.sch
wait_for {expr {[wm geometry .] eq $::ingeom}}
check "D1 a saved place that is inside is given back as saved, to the pixel" \
  [wm geometry .] $ingeom

set_geom . big.sch
wait_for {expr {[in_room .]}} 3000
settle
lassign [pos_of [wm geometry .]] gx gy
check "D2 a place saved on a larger screen: the window is inside the room, its size kept" \
  [list [in_room .] [winfo width .]x[winfo height .] [expr {$gx >= 0 && $gy >= 0}]] \
  [list 1 ${bw}x${bh} 1]

store_geom . big.sch
check "D3 the window brought inside does not, by itself, overwrite the saved place" \
  [list [in_room .] [saved_of big.sch]] [list 1 $big]

wm geometry . +40+60
wait_for {expr {[pos_of [wm geometry .]] eq {40 60}}}
store_geom . big.sch
check "D4 once the user moves it, the new place is what is saved" \
  [saved_of big.sch] ${bw}x${bh}+40+60

# The note of a window that was brought inside goes with the window.
catch {destroy .zz1955}
toplevel .zz1955 ; frame .zz1955.f -width 200 -height 100 ; pack .zz1955.f
write_fixture
set_geom .zz1955 big.sch
settle
set had [info exists ::geom_brought_inside(.zz1955)]
destroy .zz1955
settle
check "D15 the note of a window that was brought inside is gone when the window is" \
  [list $had [info exists ::geom_brought_inside(.zz1955)]] {1 0}

# A form by the pointer near the room's corner: built, placed, then shown.
catch {destroy .t1955}
watch_map .t1955
toplevel .t1955
frame .t1955.body -width 420 -height 300
button .t1955.ok -text OK
pack .t1955.body ; pack .t1955.ok -side bottom -anchor e
wm geometry .t1955 +[expr {$rw - 61}]+[expr {$rh - 100}]
set moved 0
if {[llength [info commands place_inside_screen]]} { set moved [place_inside_screen .t1955] }
wait_for {expr {[winfo ismapped .t1955.ok] && [in_room .t1955.ok]}} 3000
stable .t1955
check "D5 a form that would open past the corner: its OK button is in the room" \
  [list $moved [in_room .t1955.ok] [in_room .t1955]] {1 1 1}
check "D16 that form is first SHOWN inside the room (placed, then shown)" \
  [first_in_room .t1955] 1
set g1 [wm geometry .t1955]
set again 0
if {[llength [info commands place_inside_screen]]} { set again [place_inside_screen .t1955] }
settle
check "D6 asked again for a form that is inside: nothing moves" \
  [list $again [wm geometry .t1955]] [list 0 $g1]
destroy .t1955

# A form that grows between the call and the moment it is shown (a row that
# wraps, a scrollbar): it is looked at once more when it appears.
toplevel .t1955
frame .t1955.body -width 420 -height 300
button .t1955.ok -text OK
pack .t1955.body ; pack .t1955.ok -side bottom -anchor e
wm geometry .t1955 +[expr {$rw - 61}]+[expr {$rh - 100}]
if {[llength [info commands place_inside_screen]]} { place_inside_screen .t1955 }
frame .t1955.more -width 480 -height 90
pack .t1955.more -before .t1955.ok
wait_for {expr {[winfo ismapped .t1955.ok] && [in_room .t1955.ok]}} 3000
stable .t1955
check "D9 a form that grew before it was shown: its OK button is still in the room" \
  [list [in_room .t1955.ok] [in_room .t1955]] {1 1}
destroy .t1955

# Edit Properties, the user's way: an instance selected, the pointer in the room's
# lower right corner, `q`. The form is read once it has the size it is shown at.
wm geometry . 900x600+[expr {$rw - 900}]+40
settle
xschem load [file join $repo xschem_library examples cmos_inv.sch]
xschem zoom_full ; settle
set inst -1 ; set pin -1
for {set i 0} {$i < [xschem get instances]} {incr i} {
  set nm [xschem getprop instance $i name]
  if {$inst < 0 && [string match M* $nm]} { set inst $i }
  if {$pin < 0 && [string match p* $nm]} { set pin $i }
}
set px [expr {$rw - 2}] ; set py [expr {$rh - 2}]
event generate . <Motion> -warp 1 -x [expr {$px - [winfo rootx .]}] -y [expr {$py - [winfo rooty .]}]
set at [wait_for [list expr "abs(\[winfo pointerx .\] - $px) <= 2 && abs(\[winfo pointery .\] - $py) <= 2"] 3000]
if {$inst < 0 || !$at} {
  puts "skip: D7 the pointer could not be put at the room's edge (instance $inst, pointer [winfo pointerx .],[winfo pointery .]): Edit Properties not opened"
} else {
  xschem unselect_all
  xschem select instance $inst
  unset -nocomplain ::slickprop_geometry
  watch_map .dialog
  xschem edit_prop
  wait_for {expr {[winfo exists .dialog.fb.ok] && [winfo ismapped .dialog.fb.ok] && [in_room .dialog.fb.ok]}} 3000
  stable .dialog
  set ok_there [expr {[winfo exists .dialog.fb.ok] && [winfo ismapped .dialog.fb.ok]}]
  check "D7 Edit Properties opened with the pointer in the room's corner: OK is in the room" \
    [list $ok_there [expr {$ok_there && [in_room .dialog.fb.ok]}] [expr {$ok_there && [in_room .dialog]}]] \
    {1 1 1}
  puts "note: D7 Edit Properties first shown inside the room: [first_in_room .dialog] (its own code shows it before its size is known; not asserted)"
  catch {slickprop::cancel}
  catch {destroy .dialog}
  settle
}
# What must not change: with room on every side the form opens by the pointer.
# (near the top of the room: at 1366x768 the room is not much higher than the form)
set mx [expr {$rw / 3}] ; set my 80
event generate . <Motion> -warp 1 -x [expr {$mx - [winfo rootx .]}] -y [expr {$my - [winfo rooty .]}]
set atm [wait_for [list expr "abs(\[winfo pointerx .\] - $mx) <= 2 && abs(\[winfo pointery .\] - $my) <= 2"] 3000]
if {$inst < 0 || !$atm} {
  puts "skip: D18 the pointer could not be put in the middle of the room: Edit Properties not opened"
} else {
  set wantx [expr {[winfo pointerx .] - 60}] ; set wanty [expr {[winfo pointery .] - 35}]
  xschem unselect_all
  xschem select instance $inst
  unset -nocomplain ::slickprop_geometry
  xschem edit_prop
  wait_for {expr {[winfo exists .dialog.fb.ok] && [winfo ismapped .dialog.fb.ok]}} 3000
  stable .dialog
  set ep [expr {[winfo exists .dialog] ? [pos_of [wm geometry .dialog]] : "no form"}]
  catch {slickprop::cancel}
  catch {destroy .dialog}
  settle
  # and a question by the pointer (it is placed while hidden) is by the pointer too
  set ax [expr {[winfo pointerx .] - 70}] ; set ay [expr {[winfo pointery .] - 60}]
  catch {destroy .alert}
  alert_ "A question for the suite: nothing is reloaded." {} 1 1
  wait_for {expr {[winfo exists .alert.b1] && [winfo ismapped .alert.b1]}} 3000
  stable .alert
  set ap [expr {[winfo exists .alert] ? [pos_of [wm geometry .alert]] : "no form"}]
  catch {destroy .alert} ; settle
  check "D18 with room on every side Edit Properties and a question open by the pointer, as they did" \
    [list $ep $ap] [list [list $wantx $wanty] [list $ax $ay]]
}
event generate . <Motion> -warp 1 -x [expr {$px - [winfo rootx .]}] -y [expr {$py - [winfo rooty .]}]
set at [wait_for [list expr "abs(\[winfo pointerx .\] - $px) <= 2 && abs(\[winfo pointery .\] - $py) <= 2"] 3000]
if {$pin < 0 || !$at} {
  puts "skip: D8 no pin on the sheet, or the pointer is not at the room's edge: the pin form not opened"
} else {
  xschem unselect_all
  xschem select instance $pin
  xschem edit_prop
  wait_for {expr {[winfo exists .dialog.b.ok] && [winfo ismapped .dialog.b.ok] && [in_room .dialog.b.ok]}} 3000
  stable .dialog
  set ok_there [expr {[winfo exists .dialog.b.ok] && [winfo ismapped .dialog.b.ok]}]
  check "D8 a pin's form opened with the pointer in the room's corner: OK is in the room" \
    [list $ok_there [expr {$ok_there && [in_room .dialog.b.ok]}]] {1 1}
  catch {destroy .dialog}
  settle
}
xschem unselect_all

# The two doors the first cut left: a question by the pointer (`alert_` with an
# empty place) and `q` with nothing selected (the sheet's own properties). The
# second waits for its answer, so it is read from the event loop and closed.
if {!$at} {
  puts "skip: D17 the pointer is not in the room's corner: the two doors not opened"
} else {
  catch {destroy .alert}
  alert_ "A question for the suite: nothing is reloaded." {} 1 1
  wait_for {expr {[winfo exists .alert.b1] && [winfo ismapped .alert.b1] && [in_room .alert.b1]}} 3000
  stable .alert
  set al [list [winfo exists .alert] [expr {[winfo exists .alert] && [in_room .alert]}] \
               [expr {[winfo exists .alert.b2] && [in_room .alert.b2]}]]
  catch {destroy .alert} ; settle
  set ::tl never ; set ::tln 0 ; set ::tlg {}
  proc tl_poll {} {
    incr ::tln
    set there [expr {[winfo exists .dialog] && [winfo ismapped .dialog]}]
    set g [expr {$there ? [wm geometry .dialog] : {}}]
    if {($there && $g eq $::tlg && $::tln > 6) || $::tln > 120} {
      set ::tl [list $there [expr {$there && [in_room_or_top .dialog]}]]
      catch {destroy .dialog}
      return
    }
    set ::tlg $g
    after 60 tl_poll
  }
  xschem unselect_all
  after 60 tl_poll
  catch {xschem edit_prop}
  settle
  check "D17 a question by the pointer and the sheet's own properties, pointer in the corner: in the room" \
    [list $al $::tl] {{1 1 1} {1 1}}
}

# Leave the window as it was found (the exit path saves its place in the fixture).
unset -nocomplain ::geom_brought_inside(.)
catch {wm geometry . $geom0}
settle
set fullscreen $saved_fullscreen
set USER_CONF_DIR $saved_ucd
b_finish
