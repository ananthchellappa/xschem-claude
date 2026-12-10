## test_info_window_in_view_2156.tcl -- issue 2156: the `Info window` is kept inside
## the screen when it comes up.
##
## Run:  tests/headless/run_suites.sh [--nogui] test_info_window_in_view_2156
##
## WHAT THE USER MET (the rehearsal of the tenth round's look cards). A loose wire
## on a bench, then `n`: the `Info window` came in front with the netlister's
## remarks at its place `+0+400`, 90 by 24 characters. On a screen 768 pixels high
## its text and its `Dismiss` button reached 108 pixels below the screen.
##
## THE USER'S CHOICE (9 December 2026, card `fit`): the window is kept inside the
## screen when it comes up: moved up just far enough, as the product already does
## for a window that grows; a place that fits is kept.
##
## THE ROOM IS THE PRODUCT'S ONE PROC `screen_room`, AND THIS SUITE ANSWERS FOR IT
## (as the suite of issue 1955 does). Every row reads a window, so every row needs a
## display; without one the suite says `skip:` and asks only that the netlister's
## call raises nothing.
##
## I  the three doors the window comes up by (the netlister's call, View > Show /
##    Hide > `Show ERC Info window`, the start's own line), each in a room the
##    program's place does not fit in: `Dismiss` is in the room, the size is as it
##    was. A place that fits is kept to the pixel: the program's in a room it fits
##    in, and one the user left the window at. The tolerance of a place the user
##    left, and none for the program's own. A room lower than the window: `Dismiss`
##    first, and shown again nothing moves.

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
set ::autosave_backup 0
set no_recent_files 1

if {![info exists ::has_x] || [info commands winfo] eq {}} {
  check "N1 with no display the netlister's call for the window raises nothing" \
    [catch {show_infotext 1}] 0
  puts "skip: I1 I1b I2 I3 I4 I5 I6 I7 I8 I9 every row reads the Info window on a display (no DISPLAY)"
  b_finish
}

set ::room {0 0 1366 768}
catch {rename product_screen_room {}}
if {[llength [info commands screen_room]]} { rename screen_room product_screen_room }
proc screen_room {win} { return $::room }

proc settle {} { update ; update idletasks ; update }
proc pos_of {geom} {
  if {[regexp {\+(-?[0-9]+)\+(-?[0-9]+)$} $geom -> x y]} { return [list $x $y] }
  return {? ?}
}
proc in_room {w} {
  lassign $::room x0 y0 x1 y1
  set x [winfo rootx $w] ; set y [winfo rooty $w]
  expr {$x >= $x0 && $y >= $y0 && $x + [winfo width $w] <= $x1 && $y + [winfo height $w] <= $y1}
}
proc wait_for {script {bound_ms 6000}} {
  set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < $bound_ms} {
    settle
    if {[uplevel #0 $script]} { return 1 }
    after 40
  }
  return 0
}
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

set sw [winfo screenwidth .] ; set sh [winfo screenheight .]
if {![winfo exists .infotext]} { catch {infowindow} }
set z .infotext
# The window put away, at the place the row speaks about (the program's own
# unless the row says another), as its `Dismiss` leaves it.
proc put_away {{pos +0+400}} {
  wm withdraw .infotext ; set ::show_infowindow 0
  wait_for {expr {![winfo ismapped .infotext]}} 3000
  wm geometry .infotext 90x24$pos
  settle
}
# The three doors.
proc door {which} {
  switch -- $which {
    netlist { show_infotext 1 }
    menu    { .menubar.view.show invoke {Show ERC Info window} }
    start   { if {[set ::show_infowindow 1]} { wm deiconify .infotext } }
  }
  wait_for {expr {[winfo ismapped .infotext.f2.dismiss]}} 4000
  # the look comes once the window is on the screen: wait for it, with a bound
  wait_for {expr {[in_room .infotext.f2.dismiss]}} 5000
  stable .infotext
}
proc reads {} {
  list [winfo ismapped .infotext.f2.dismiss] [in_room .infotext.f2.dismiss] [in_room .infotext] \
       [regexp {^90x24\+} [wm geometry .infotext]]
}

# What the display reports as drawn round a window, and the window's own height.
set ::room [list 0 0 $sw 4000]
put_away ; door start
regexp {\+(-?[0-9]+)\+(-?[0-9]+)$} [wm geometry $z] -> gx gy
set ttl [expr {[winfo rooty $z] - $gy}] ; set bl [expr {[winfo rootx $z] - $gx}]
set framed [expr {$ttl >= 8}]
if {!$framed} { set ttl 0 ; set bl 0 }
set IH [winfo height $z] ; set IW [winfo width $z]
puts "note: screen ${sw}x${sh}; the Info window is ${IW}x${IH}, at [pos_of [wm geometry $z]]; [expr {$framed ? "a window manager draws a title bar of $ttl and a border of $bl" : "the frame's top reads as nothing: no window manager draws one"}]"
check "I4 the program's own place in a room it fits in is kept to the pixel" \
  [list [pos_of [wm geometry $z]] [regexp {^90x24\+} [wm geometry $z]]] {{0 400} 1}

# A room the program's place does not fit in, that ends inside the screen: the
# window's lower edge at +0+400 is far below it, and there is room above.
set low [expr {$IH + $ttl + 120}]
set ::room [list 0 0 $sw $low]
foreach {row which words} {
  I1 netlist "the netlister's call (what `n` on a sheet with a loose wire does)"
  I2 menu    "View > Show / Hide > `Show ERC Info window`"
  I3 start   "the start's own line for a window that was left shown"
} {
  put_away ; door $which
  check "$row $words, in a room that ends $low below the top: the window is on the screen, `Dismiss` in the room, the whole window in the room, its size 90 by 24 characters as it was" \
    [reads] {1 1 1 1}
}
check "I1b moved up just far enough: the lower edge stands where every moved window's does, a frame and a task bar above the room's edge" \
  [expr {$low - ([winfo rooty $z] + [winfo height $z])}] \
  [expr {$framed ? ($ttl + $bl > 30 ? $bl : 30 - $ttl) + 48 : 8 + 48}]

# A place the user left the window at, that fits: kept to the pixel.
put_away +150+30 ; door netlist
check "I5 a place the user left the window at, that fits in the room: kept to the pixel, the size too" \
  [list [pos_of [wm geometry $z]] [regexp {^90x24\+} [wm geometry $z]]] {{150 30} 1}

# The tolerance: the user's place may pass an edge by a few pixels, the
# program's own may not pass it at all.
set ::room [list 0 0 $sw [expr {30 + $ttl + $IH + $bl - 10}]]
put_away +150+30 ; door netlist
set user [pos_of [wm geometry $z]]
set ::room [list 0 0 $sw [expr {400 + $ttl + $IH + $bl - 10}]]
put_away ; door netlist
check "I6 past the room's lower edge by 10 pixels: a place the user left is kept; the program's own place is moved up" \
  [list $user [expr {[lindex [pos_of [wm geometry $z]] 1] < 400}] [in_room $z.f2.dismiss]] {{150 30} 1 1}

# A room the window just fits in, with no place left for a task bar's height
# below it: the rule's own answer (the top of the room) has `Dismiss` in the room.
set ::room [list 0 0 $sw [expr {$IH + $ttl + $bl + 20}]]
put_away ; door netlist
check "I9 a room the window just fits in: `Dismiss` is in the room[expr {$framed ? ", and the window's top too" : ""}]" \
  [list [in_room $z.f2.dismiss] [expr {!$framed || [winfo rooty $z] >= 0}]] {1 1}

# A room lower than the window: the button first.
set ::room [list 0 0 $sw [expr {$IH - 100}]]
put_away ; door netlist
set g1 [wm geometry $z]
check "I7 a room lower than the window: `Dismiss` is in the room, the window's top is what is past the edge, the size as it was" \
  [list [in_room $z.f2.dismiss] [expr {[winfo rooty $z] < 0}] [regexp {^90x24\+} $g1]] {1 1 1}
wm withdraw $z ; settle ; door netlist
check "I8 dismissed and shown again in that room: nothing moves" [wm geometry $z] $g1

put_away
b_finish
