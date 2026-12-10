## test_form_frame_in_view_2155.tcl -- issue 2155: the frame is counted in the test
## that keeps a form inside the screen, and Edit Properties has a smallest size.
##
## Run:  tests/headless/run_suites.sh [--nogui] test_form_frame_in_view_2155
##
## WHAT THE USER MET (look L of the tenth round, finding F1). `q` on a device with
## the pointer low on the sheet: the Edit Properties form came up with its lower
## edge 12 to 14 pixels below a 1920x1080 screen, `OK`, `Apply` and `Cancel` cut,
## and every later form of the session opened at that place. Dragged down to 150
## pixels the form drew no button at all.
##
## WHY. The rule of issue 1955 (`geom_inside_screen`) took the place `wm geometry`
## answers and the window's OWN height. Under a window manager that draws a frame
## that place is the frame's corner, and the window ends a title bar lower: a form
## whose lower edge was 1 to 20 pixels past the screen was judged inside.
##
## THE USER'S CHOICE (9 December 2026, card `frame`): the frame is counted in that
## one test, and the form has a smallest size.
##
## THE ROOM IS THE PRODUCT'S ONE PROC `screen_room`, AND THIS SUITE ANSWERS FOR IT
## (as the suite of issue 1955 does): a room that ends inside the screen is one the
## window manager knows nothing about, so a green row is green for the product's
## reason.
##
## P  the rule, by arithmetic, on both arms: the caller says the frame and what is
##    drawn. The three forms the look measured; every place of the band; the
##    tolerance; the right edge; a display that reports the window's own area (the
##    answers of issue 1955, character for character).
## D  windows, on a display: what the display reports as drawn; a form at three
##    places of the band is moved and its button is in the room; one whose frame
##    ends exactly at the room's edge is not touched; Edit Properties opened by the
##    pointer in the band, and the next form of the session; the smallest size,
##    of Edit Properties and of the form `q` opens on a pin.
##    Under `AUDIT_WM=none` the frame reads as nothing and there is no band: the
##    rows about it say `skip:`.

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

set ::room {0 0 1920 1080}
set have_rule [llength [info commands geom_inside_screen]]
catch {rename product_screen_room {}}
if {[llength [info commands screen_room]]} { rename screen_room product_screen_room }
proc screen_room {win} { return $::room }
# The code before this issue takes no "drawn" argument: it is then asked as it
# can be asked, and answers what it hands to the window manager.
set have_drawn [expr {$have_rule && [llength [info args geom_inside_screen]] >= 7}]
proc inside_d {geom w h {drawn {2 21}} {tol 0} {frame {8 30 0 48}}} {
  if {!$::have_rule} { return $geom }
  set c [list geom_inside_screen . $geom $w $h $frame $tol]
  if {$::have_drawn} { lappend c $drawn }
  if {[catch $c r]} { return "error: $r" }
  return $r
}

## ---------------------------------------------------------------- P: the rule
# A window manager that draws a border of 1 and a title bar of 20: {2 21} is what
# is drawn round the own area. A moved form keeps a frame of 30 and a task bar of
# 48 free: its own area ends 58 above the room's lower edge.
set ::room {0 0 1920 1080}
check "P1 the three forms the look measured (lower edge 13, 14 and 12 pixels below a 1920x1080 screen) are moved up" \
  [list [inside_d +1245+543 539 530] [inside_d +1217+775 539 299] [inside_d +1288+727 539 345]] \
  {+1245+472 +1217+703 +1288+657}
set moved 0 ; set kept {}
for {set k 1} {$k <= 21} {incr k} {
  if {[inside_d +1245+[expr {1080 - 530 - 21 + $k}] 539 530] eq {+1245+472}} { incr moved }
}
foreach k {0 -1 -57 -400} {
  set g +1245+[expr {1080 - 530 - 21 + $k}]
  lappend kept [expr {[inside_d $g 539 530] eq $g}]
}
check "P2 every place where the frame's lower edge is 1 to 21 pixels past the room is moved; a frame that ends at the edge or above it stays to the character" \
  [list $moved $kept] {21 {1 1 1 1}}
check "P3 a place the user left: the frame may pass the edge by the tolerance, not by one pixel more" \
  [list [inside_d +1245+[expr {1080 - 551 + 16}] 539 530 {2 21} 16] \
        [inside_d +1245+[expr {1080 - 551 + 17}] 539 530 {2 21} 16]] \
  [list +1245+[expr {1080 - 551 + 16}] +1245+472]
check "P4 the right edge: the border counts; a frame that ends at the edge stays" \
  [list [inside_d +1379+100 539 530] [inside_d +1380+100 539 530]] {+1379+100 +1373+100}
check "P5 a window taller than the room keeps its top left corner, the frame counted or not" \
  [list [inside_d 1307x1070+100+0 {} {}] [inside_d 1307x1040+100+0 {} {} {2 61}]] \
  {1307x1070+100+0 1307x1040+100+0}
# A display that reports the window's own area (the frame reads as nothing): what
# is drawn is {0 0}, and the answers are those of issue 1955's rows P14 and P16.
set ::room {0 0 1366 768}
check "P6 where the frame reads as nothing the answers are those of issue 1955, character for character" \
  [list [inside_d 800x400+100+700 {} {} {0 0} 0 {8 8 30 48}] [inside_d 800x700+100+60 {} {} {0 0} 0 {8 8 30 48}] \
        [inside_d 800x760+100+0 {} {} {0 0} 0 {8 8 30 48}] [inside_d 1307x1040+844+183 {} {} {0 0} 0 {8 8 30 48}]] \
  {800x400+100+312 800x700+100+60 800x760+100+0 1307x1040+51+30}
set ::room {0 0 1920 1080}
check "P7 there the form the look met (own area 543 to 1073) is inside and stays" \
  [inside_d +1245+543 539 530 {0 0} 0 {8 8 30 48}] +1245+543
check "P8 a caller that says the frame and not what is drawn is answered on the own size, as the rows of issue 1955 are" \
  [expr {$have_rule ? [list [geom_inside_screen . +1245+543 539 530 {8 30 0 48} 0] \
                            [geom_inside_screen . 800x600+1120+480 {} {} {8 30 0 0} 0]] : "no rule"}] \
  {+1245+543 800x600+1120+480}

## --------------------------------------------------------- D: windows (display)
if {![info exists ::has_x] || [info commands winfo] eq {}} {
  set ::room {0 0 1366 768}
  check "P9 with no display nothing of the rule asks a window: the usual sizes, no error" \
    [list [catch {geom_inside_screen . 800x600+700+100} r] $r] {0 800x600+558+100}
  puts "skip: D1 D2 D3 D4 D5 D6 D7 D8 D9 every row reads a window on a display (no DISPLAY)"
  b_finish
}

set sw [winfo screenwidth .] ; set sh [winfo screenheight .]
set rw [expr {$sw - 300}] ; set rh [expr {$sh - 200}]
set ::room [list 0 0 $rw $rh]

proc settle {} { update ; update idletasks ; update }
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
proc wait_for {script {bound_ms 6000}} {
  set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < $bound_ms} {
    settle
    if {[uplevel #0 $script]} { return 1 }
    after 40
  }
  return 0
}
# Poll, with a bound, until the window has kept one geometry for 300 ms.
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
# 1 when widget $b is drawn whole inside toplevel $top: on the screen, at the
# size it asks for, and inside the toplevel's own area.
proc whole_in {b top} {
  if {![winfo exists $b] || ![winfo viewable $b]} { return 0 }
  set x [winfo rootx $b] ; set y [winfo rooty $b]
  set tx [winfo rootx $top] ; set ty [winfo rooty $top]
  expr {[winfo width $b] >= [winfo reqwidth $b] && [winfo height $b] >= [winfo reqheight $b]
        && $x >= $tx && $y >= $ty && $x + [winfo width $b] <= $tx + [winfo width $top]
        && $y + [winfo height $b] <= $ty + [winfo height $top]}
}

# What this display reports for a plain window that has stood a moment: the
# distance from the place `wm geometry` answers to the window's own area.
catch {destroy .tn2155}
toplevel .tn2155 ; frame .tn2155.f -width 300 -height 160 ; pack .tn2155.f
wm geometry .tn2155 +120+140
wait_for {expr {[winfo ismapped .tn2155.f]}} 4000
settle ; after 300 ; settle
regexp {\+(-?[0-9]+)\+(-?[0-9]+)$} [wm geometry .tn2155] -> gx gy
set ttl [expr {[winfo rooty .tn2155] - $gy}] ; set bl [expr {[winfo rootx .tn2155] - $gx}]
set framed [expr {$ttl >= 8}]
puts "note: screen ${sw}x${sh}, room ${rw}x${rh}; [expr {$framed ? "a window manager draws a title bar of $ttl and a border of $bl" : "the frame's top reads as nothing ($ttl): no window manager draws one"}]"
check "D1 what is drawn round a window, as this display reports it: the border twice, the title bar and the lower border; nothing where the frame reads as nothing" \
  [expr {[catch {screen_frame_drawn .tn2155} r] ? "no proc" : $r}] \
  [expr {$framed ? [list [expr {2 * $bl}] [expr {$ttl + $bl}]] : {0 0}}]
destroy .tn2155

# A form with its button at its foot, at a place by the program (no tolerance).
# Built, given its place, then handed to the rule, which shows it (a form that
# is withdrawn and laid out BEFORE it is given a place loses the place: Tk).
proc form_at {y} {
  catch {destroy .t2155}
  toplevel .t2155
  frame .t2155.body -width 420 -height 300
  button .t2155.ok -text OK
  pack .t2155.body ; pack .t2155.ok -side bottom -anchor e
  wm geometry .t2155 +200+$y
  set moved 0
  if {[llength [info commands place_inside_screen]]} { set moved [place_inside_screen .t2155] }
  wait_for {expr {[winfo ismapped .t2155.ok]}} 3000
  stable .t2155
  return $moved
}
form_at 60
set H [winfo height .t2155]
if {!$framed} {
  puts "skip: D2 D4 D5 the frame's top reads as nothing on this display: there is no band of a title bar's height to open a form in"
} else {
  set r {}
  foreach k [list 1 [expr {$ttl / 2}] $ttl] {
    set moved [form_at [expr {$rh - $H - $ttl + $k}]]
    lappend r [list $moved [in_room .t2155.ok] \
      [expr {[winfo rooty .t2155] + [winfo height .t2155] + $bl <= $rh}]]
  }
  check "D2 a form whose own lower edge is 1, [expr {$ttl / 2}] and $ttl pixels past the room (the band that was left): moved, its button and its frame in the room" \
    $r {{1 1 1} {1 1 1} {1 1 1}}
}
set y0 [expr {$rh - $H - $ttl - ($framed ? $bl : 0)}]
set moved [form_at $y0]
check "D3 a form whose frame ends exactly at the room's lower edge is not moved: its place to the pixel" \
  [list $moved [pos_of [wm geometry .t2155]]] [list 0 [list 200 $y0]]
catch {destroy .t2155}

# Edit Properties, the user's way: an instance selected, the pointer low, `q`.
wm geometry . 900x600+[expr {$rw - 900}]+40
settle
xschem load [file join $repo xschem_library examples cmos_inv.sch]
xschem zoom_full ; settle
set inst -1
for {set i 0} {$i < [xschem get instances]} {incr i} {
  if {[string match M* [xschem getprop instance $i name]]} { set inst $i ; break }
}
proc pointer_at {px py} {
  event generate . <Motion> -warp 1 -x [expr {$px - [winfo rootx .]}] -y [expr {$py - [winfo rooty .]}]
  wait_for [list expr "abs(\[winfo pointerx .\] - $px) <= 2 && abs(\[winfo pointery .\] - $py) <= 2"] 3000
}
proc open_form {} {
  xschem unselect_all
  xschem select instance $::inst
  xschem edit_prop
  wait_for {expr {[winfo exists .dialog.fb.ok] && [winfo ismapped .dialog.fb.ok]}} 3000
  stable .dialog
  expr {[winfo exists .dialog.fb.ok] && [winfo ismapped .dialog.fb.ok]}
}
proc close_form {} {
  catch {slickprop::cancel}
  catch {destroy .dialog}
  settle
}
# The form's lower edge and its frame's, against the room.
proc form_reads {} {
  if {![winfo exists .dialog.fb.ok]} { return {no form} }
  lassign $::room x0 y0 x1 y1
  set foot [expr {[winfo rooty .dialog] + [winfo height .dialog]}]
  list [in_room .dialog.fb.ok] [in_room .dialog.fb.cancel] [expr {$foot + $::bl <= $y1}]
}
set FH 0
set at [pointer_at [expr {$rw / 3}] 60]
unset -nocomplain ::slickprop_geometry
if {$inst >= 0 && $at && [open_form]} { set FH [winfo height .dialog] }
if {$FH > 0} {
  set mins [wm minsize .dialog]
  lassign $mins mw mh
  check "D6 the form has a smallest size: no wider than the form, the button row whole in it, lower than the form asks for and higher than its fixed rows" \
    [list [expr {$mw > 1 && $mw <= [winfo reqwidth .dialog] && $mw >= [winfo reqwidth .dialog.fb]}] \
          [expr {$mh > 1 && $mh <= [winfo reqheight .dialog]
                 && $mh >= [winfo reqheight .dialog] - [winfo reqheight .dialog.fa.c]}]] {1 1}
  # Dragged short: 150 pixels high drew no button at all. A size asked for below
  # the smallest is the smallest; the three buttons are whole and the field
  # area, with its scrollbar, is what gave way.
  set w0 [winfo width .dialog]
  wm geometry .dialog ${w0}x150
  wait_for {expr {[winfo height .dialog] != $::FH}} 3000 ; stable .dialog
  set short [winfo height .dialog]
  check "D7 asked to be 150 pixels high the form stops at its smallest height: OK, Apply and Cancel whole, Prev and Next whole, the field area still there and scrolling" \
    [list [expr {$short == $mh ? 1 : "$short high, smallest $mh"}] \
          [whole_in .dialog.fb.ok .dialog] [whole_in .dialog.fb.apply .dialog] [whole_in .dialog.fb.cancel .dialog] \
          [whole_in .dialog.fnav.prev .dialog] [whole_in .dialog.fnav.next .dialog] \
          [expr {[winfo viewable .dialog.fa.c] && [winfo height .dialog.fa.c] >= 20}] \
          [expr {[lindex [.dialog.fa.c yview] 1] < 1.0 || [winfo height .dialog.fa.c] >= [winfo reqheight .dialog.fa.c.inner]}]] \
    {1 1 1 1 1 1 1 1}
  wm geometry .dialog 100x[expr {$FH}]
  wait_for {expr {[winfo width .dialog] != $::w0}} 3000 ; stable .dialog
  check "D8 asked to be 100 pixels wide the form stops at its smallest width: the three buttons whole" \
    [list [expr {[winfo width .dialog] == $mw ? 1 : "[winfo width .dialog] wide, smallest $mw"}] \
          [whole_in .dialog.fb.ok .dialog] [whole_in .dialog.fb.apply .dialog] [whole_in .dialog.fb.cancel .dialog]] \
    {1 1 1 1}
  close_form
} else {
  puts "skip: D6 D7 D8 Edit Properties could not be opened (instance $inst, pointer placed $at)"
}
# The form `q` opens on a pin: it has no part that can give way, and stops at the
# size it asks for.
set pin -1
for {set i 0} {$i < [xschem get instances]} {incr i} {
  if {[string match p* [xschem getprop instance $i name]]} { set pin $i ; break }
}
pointer_at [expr {$rw / 3}] 60
xschem unselect_all
if {$pin >= 0} { xschem select instance $pin ; xschem edit_prop }
if {$pin < 0 || ![wait_for {expr {[winfo exists .dialog.b.ok] && [winfo ismapped .dialog.b.ok]}} 3000]} {
  puts "skip: D9 the form of a pin could not be opened (pin $pin)"
} else {
  stable .dialog
  set ph [winfo height .dialog] ; set pw [winfo width .dialog]
  wm geometry .dialog ${pw}x40
  wait_for {expr {[winfo height .dialog] != $::ph}} 1500 ; stable .dialog
  check "D9 the form of a pin asked to be 40 pixels high stays as high as it asks for: OK, Apply and Cancel whole" \
    [list [expr {[winfo height .dialog] >= [winfo reqheight .dialog]}] [whole_in .dialog.b.ok .dialog] \
          [whole_in .dialog.b.apply .dialog] [whole_in .dialog.b.cancel .dialog]] {1 1 1 1}
  catch {destroy .dialog} ; settle
}
xschem unselect_all
if {!$framed} {
  # said above with D2
} elseif {$FH <= 0 || $FH + $ttl + 120 > $rh} {
  puts "skip: D4 D5 Edit Properties is $FH high, the room $rh: no place for the pointer that puts the form's lower edge in the band"
} else {
  # The pointer where the form (35 above the pointer) ends in the band.
  set k [expr {$ttl - 2}]
  set py [expr {$rh + $k - $FH - $ttl + 35}]
  set at [pointer_at [expr {$rw / 3}] $py]
  unset -nocomplain ::slickprop_geometry
  if {!$at || ![open_form]} {
    puts "skip: D4 D5 the pointer could not be put at $py, or the form did not open"
  } else {
    wait_for {expr {[lindex [form_reads] 2] == 1}} 3000 ; stable .dialog
    check "D4 Edit Properties opened by the pointer so that its lower edge would be $k pixels past the room: OK and Cancel in the room, the frame's lower edge in it" \
      [form_reads] {1 1 1}
    # Cancel keeps the place for the session's next form: it is not one past the edge.
    catch {slickprop::cancel} ; settle
    pointer_at [expr {$rw / 2}] 80
    if {![open_form]} {
      puts "skip: D5 the second form did not open"
    } else {
      check "D5 the next form of the session, the pointer elsewhere: where the first was left, in the room" \
        [form_reads] {1 1 1}
    }
    close_form
  }
}
unset -nocomplain ::slickprop_geometry
xschem unselect_all
b_finish
