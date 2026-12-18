## test_restored_window_cut_to_screen_2339.tcl -- issue 2339: a schematic window
## restored larger than the screen is cut to the screen.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_restored_window_cut_to_screen_2339
##
## THE USER'S CASE. The `geometry` file holds the main window at 1307x1040, saved on
## a screen of 1440 lines. On a screen of 768 or of 1080 lines the window came back
## at that size: its foot, with the status line, was below the screen's lower edge.
##
## THE ROOM IS THE PRODUCT'S ONE PROC `screen_room`, AND THIS SUITE ANSWERS FOR IT (as
## the suite of issue 1955 does): a suite cannot change the screen. Rows P are
## arithmetic and run on every arm; rows D read the main window and print `skip:`
## without a display.
##
## P  the rule `geom_cut_to_screen`: an axis that the room cannot hold, with what is
##    kept round a window that has to move, is cut to what is left; one that the
##    room holds comes back to the character, and so does a window that is where
##    its user left it on this screen (inside by the product's tolerance), a
##    geometry it cannot read, and a cut that would leave next to nothing.
## D  set_geom on the main window: the status line is in the room at 1366x768 and
##    at 1920x1080; the saved line of the file is not rewritten by the cut; a size
##    the user then gives is saved; a saved size the room holds comes back to the
##    pixel; a window that is not the main window keeps its saved size.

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

set ::room {0 0 1366 768}
set have_rule [llength [info commands geom_cut_to_screen]]
catch {rename product_screen_room {}}
if {[llength [info commands screen_room]]} { rename screen_room product_screen_room }
proc screen_room {win} { return $::room }
# The code before the repair has no such proc: a row then reads the geometry
# untouched, which is what that code hands to the window manager.
# {fw fh top bottom} and {dw dh} as a window manager that draws a title bar of 20
# and a border of 1 gives them for a window with a menu bar of 29 (measured under
# openbox): the rows P say them, so they read the same on every arm.
set f_wm {8 59 0 48} ; set d_wm {2 51}
# and where the frame reads as nothing (no window manager)
set f_no {8 37 30 48} ; set d_no {0 0}
proc cut {geom {frame {}} {drawn {}} {tol 16}} {
  if {!$::have_rule} { return $geom }
  if {$frame eq {}} { set frame $::f_wm ; set drawn $::d_wm }
  if {[catch {geom_cut_to_screen . $geom $frame $drawn $tol} r]} { return "error: $r" }
  return $r
}
proc cut_placed {geom {frame {}} {drawn {}}} {
  if {$frame eq {}} { set frame $::f_wm ; set drawn $::d_wm }
  set g [cut $geom $frame $drawn]
  if {[catch {geom_inside_screen . $g {} {} $frame {} $drawn} r]} { return "error: $r" }
  return $r
}

## ------------------------------------------------------------ P: the rule
set ::room {0 0 1366 768}
check "P1 1366x768: the saved 1307x1040 is cut in its height to what the screen leaves, the width kept" \
  [cut 1307x1040+620+240] 1307x661+620+0
check "P2 1366x768: placed, the cut window ends a task bar above the lower edge" \
  [cut_placed 1307x1040+620+240] 1307x661+51+0
set ::room {0 0 1920 1080}
check "P3 1920x1080: the saved 1307x1040 is cut to 973 lines" \
  [list [cut 1307x1040+620+240] [cut_placed 1307x1040+620+240]] {1307x973+620+0 1307x973+620+0}
set ::room {0 0 2560 1440}
check "P4 2560x1440, the screen it was saved on: character for character" \
  [list [cut 1307x1040+620+240] [cut 1307x1040+844+183]] {1307x1040+620+240 1307x1040+844+183}
check "P5 a window maximised on this screen, its border past the edges, is where its user left it: not cut" \
  [list [cut 2576x1416+-8+-8 $f_no $d_no] [cut 2560x1339+0+24 $f_no $d_no] [cut 2558x1389+0+0]] \
  {2576x1416+-8+-8 2560x1339+0+24 2558x1389+0+0}
set ::room {0 0 1366 768}
check "P6 each axis for itself: too wide only, the height kept; too high only, the width kept" \
  [list [cut 2000x500+10+10] [cut 800x1500+10+10]] {1358x500+0+10 800x661+10+0}
check "P7 where the frame reads as nothing a title bar's height is kept above and the menu bar counted" \
  [list [cut 1307x1040+620+240 $f_no $d_no] [cut_placed 1307x1040+620+240 $f_no $d_no]] \
  {1307x653+620+30 1307x653+51+30}
set ::room {0 0 1366 1100}
check "P8 a screen that holds the saved size with its title bar and menu bar: nothing changes" \
  [cut 1307x1040+620+240] 1307x1040+620+240
set ::room {0 0 1366 1098}
check "P9 one line less than that and it is cut, with a task bar's room below" \
  [cut 1307x1040+620+240] 1307x991+620+0
set ::room {0 0 1366 768}
check "P10 a geometry this cannot read comes back as it was" \
  [list [cut 800x600-5-5] [cut +10+10] [cut {}] [cut 1307x1040]] {800x600-5-5 +10+10 {} 1307x1040}
set ::room {0 0 150 140}
check "P11 a cut that would leave next to nothing is not made" \
  [cut 1307x1040+620+240] 1307x1040+620+240
set ::room {0 0 1366 768}
set ::room {0 0 1920 1080}
check "P13 1920x1080: a window that with its title bar and menu bar is longer than the screen is cut\
 whatever its saved place: 1307x1040 saved at the top (y 0, 5, 16), and one too wide and too high" \
  [list [cut 1307x1040+300+0] [cut 1307x1040+300+5] [cut 1307x1040+300+16] [cut 3000x1040+100+0]] \
  {1307x973+300+0 1307x973+300+0 1307x973+300+0 1912x973+0+0}
proc foot_clear {y} {
  if {![regexp {^[0-9]+x([0-9]+)\+-?[0-9]+\+(-?[0-9]+)$} [cut_placed 1307x1040+300+$y] -> h py]} { return unread }
  lassign $::room x0 y0 x1 y1
  return [expr {$py + $h + [lindex $::d_wm 1] <= $y1 - [lindex $::f_wm 3]}]
}
check "P14 the foot of a cut window is clear of the band kept below, whatever place was saved (y 0, 5, 6,\
 16, 40, 240, 900)" \
  [list [foot_clear 0] [foot_clear 5] [foot_clear 6] [foot_clear 16] [foot_clear 40] [foot_clear 240] [foot_clear 900]] \
  {1 1 1 1 1 1 1}
check "P15 where the frame reads as nothing, a window inside at its saved place is left as it was" \
  [cut 1307x1040+300+0 $f_no $d_no] 1307x1040+300+0
set ::room {0 0 1366 768}
check "P12 the rule's proc is there, and set_geom asks it for the main window" \
  [list $have_rule [expr {[string first geom_cut_to_screen [info body set_geom]] >= 0}]] {1 1}

## --------------------------------------------------------- D: the main window (display)
if {![info exists ::has_x] || [info commands winfo] eq {}} {
  puts "skip: D1 D2 D3 D4 D5 D6 D7 D8 D9 every row reads the main window on a display (no DISPLAY)"
  b_finish
}
set sw [winfo screenwidth .] ; set sh [winfo screenheight .]
puts "note: screen ${sw}x${sh}, window manager: [expr {[catch {exec sh -c {command -v wmctrl >/dev/null && wmctrl -m | head -n1}} wm] ? {unknown} : $wm}]"
proc settle {} { update ; update idletasks ; update }
proc wait_for {script {bound_ms 6000}} {
  set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < $bound_ms} {
    update
    if {[uplevel #0 $script]} { return 1 }
    after 40
  }
  return 0
}
# the foot of the main window: its status line's label, against the room
proc foot {} {
  set w .statusbar.1
  if {![winfo exists $w] || ![winfo ismapped $w]} { return {no status line on the screen} }
  lassign $::room x0 y0 x1 y1
  set b [expr {[winfo rooty $w] + [winfo height $w]}]
  return [expr {$b <= $y1 && [winfo rooty $w] >= $y0 ? {in the room} : "rows [winfo rooty $w] to $b of $y1"}]
}
set fixture [test_scratch geom2339]
set saved_ucd $USER_CONF_DIR
set USER_CONF_DIR $fixture
unset -nocomplain initial_geometry
set saved_fullscreen $fullscreen
set fullscreen 0
set geom0 [wm geometry .]
set big 1307x1040+620+240
set small 800x500+100+100
proc write_fixture {} {
  set fd [open $::fixture/geometry w]
  puts $fd [list big.sch $::big 100]
  puts $fd [list small.sch $::small 101]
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

if {$sw < 1366 || $sh < 768} {
  puts "skip: D1 D2 D3 D7 D8 the screen (${sw}x${sh}) is smaller than 1366x768"
} else {
  set ::room {0 0 1366 768}
  set_geom . big.sch
  wait_for {expr {[winfo height .] < 1040 && [foot] eq {in the room}}} 4000
  settle
  check "D1 1366x768: the main window restored from 1307x1040 has its status line in the room, its width kept" \
    [list [foot] [winfo width .] [expr {[winfo height .] < 768}]] {{in the room} 1307 1}
  store_geom . big.sch
  check "D2 the cut does not rewrite the saved line: the large screen gets the large window again" \
    [saved_of big.sch] $big
  ## the cut window only MOVED, then saved
  set cutsize {} ; regexp {^([0-9]+x[0-9]+)} [wm geometry .] -> cutsize
  wm geometry . +120+40
  wait_for {string match {*+120+40} [wm geometry .]} 3000
  settle
  store_geom . big.sch
  set nowsize {} ; regexp {^([0-9]+x[0-9]+)} [wm geometry .] -> nowsize
  check "D7 the cut window only moved, then saved: the file keeps the size it was restored from, at the\
 new place ({the window still has the cut size; the file's line})" \
    [list [expr {$nowsize eq $cutsize && $cutsize ne {1307x1040}}] [saved_of big.sch]] [list 1 1307x1040+120+40]
  set ::room {0 0 2560 1440}
  unset -nocomplain ::geom_brought_inside(.)
  set_geom . big.sch
  wait_for {expr {[winfo height .] == 1040}} 4000
  settle
  check "D8 the next start, on a screen that holds it, gets the saved size again" \
    [list [winfo width .]x[winfo height .] [info exists ::geom_brought_inside(.)]] {1307x1040 0}
  ## cut again, then RESIZED
  write_fixture
  set ::room {0 0 1366 768}
  unset -nocomplain ::geom_brought_inside(.)
  set_geom . big.sch
  wait_for {expr {[winfo height .] < 1040 && [foot] eq {in the room}}} 4000
  settle
  wm geometry . 1000x600+40+60
  wait_for {expr {[winfo width .] == 1000 && [winfo height .] == 600}}
  settle
  store_geom . big.sch
  check "D3 a size the user then gives the window is what is saved" \
    [regexp {^1000x600\+} [saved_of big.sch]] 1
}
write_fixture
if {$sw != 1920 || $sh != 1080} {
  puts "skip: D4 the screen is ${sw}x${sh}, not 1920x1080 (AUDIT_SCREEN=1920x1080x24 runs it)"
} else {
  set ::room {0 0 1920 1080}
  unset -nocomplain ::geom_brought_inside(.)
  set_geom . big.sch
  wait_for {expr {[winfo height .] < 1040 && [foot] eq {in the room}}} 4000
  settle
  check "D4 1920x1080, the screen itself: the status line is on the screen, the width kept" \
    [list [foot] [winfo width .]] {{in the room} 1307}
}
set ::room [list 0 0 $sw $sh]
unset -nocomplain ::geom_brought_inside(.)
set_geom . small.sch
wait_for {expr {[winfo width .] == 800 && [winfo height .] == 500}}
settle
check "D5 a saved size the screen holds comes back to the pixel" \
  [list [winfo width .]x[winfo height .] [info exists ::geom_brought_inside(.)]] {800x500 0}

# Cut while the main window is not on the screen yet: no frame can be read then, and one may be
# drawn inside the span once the window is shown.
set ::room {0 0 1366 768}
wm withdraw . ; settle
set fr9 {} ; catch {set fr9 [screen_frame .]}
set g9 $big ; if {$have_rule} { catch {set g9 [geom_cut_to_screen . $big]} }
wm deiconify .
wait_for {winfo ismapped .} 4000
settle ; after 300 ; settle
set dh9 0 ; catch {set dh9 [lindex [screen_frame_drawn .] 1]}
set h9 {} ; set y9 {} ; regexp {^[0-9]+x([0-9]+)\+-?[0-9]+\+(-?[0-9]+)$} $g9 -> h9 y9
check "D9 cut before the window is on the screen: a title bar's height is kept inside the span too, and\
 with the $dh9 lines this display then draws round the window its foot is clear of the band\
 below ({the height asked for; the place; the foot is clear})" \
  [list $h9 $y9 [expr {$h9 ne {} && $y9 + $h9 + $dh9 <= 768 - 48}]] \
  [list [expr {768 - 30 - 48 - [lindex $fr9 1] - 30}] 30 1]

# A window that is not the main window: its saved size is not cut here.
set ::room {0 0 1366 768}
catch {destroy .zz2339}
toplevel .zz2339 ; frame .zz2339.f -width 200 -height 100 ; pack .zz2339.f
write_fixture
set_geom .zz2339 big.sch
wait_for {expr {[winfo height .zz2339] == 1040}} 3000
settle
check "D6 a window that is not the main window keeps the saved size" \
  [winfo width .zz2339]x[winfo height .zz2339] 1307x1040
destroy .zz2339
settle

# Leave the window as it was found (the exit path saves its place in the fixture).
unset -nocomplain ::geom_brought_inside(.)
catch {wm geometry . $geom0}
settle
set fullscreen $saved_fullscreen
set USER_CONF_DIR $saved_ucd
b_finish
