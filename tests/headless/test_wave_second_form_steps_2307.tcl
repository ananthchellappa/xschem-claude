# Issue 2307: A SECOND FORM OF ONE WAVEFORMS WINDOW STEPS DOWN AND RIGHT.
#
# What a designer saw: Graph > `Axes...` is up beside the Waveforms window; Graph >
# `Delete...` came up on the same corner, on top of it, and covered its title bar and its
# `OK`. Now a form that would come up on the corner of a form of the same window that is
# up comes up one title bar's height to the right and down of it, whole on the screen, so
# the forms stand as a stair, and where the steps go down every title bar stays in view. A
# first form keeps its place. Where the forms stand by their RIGHT edge (the Waveforms window
# in the right part of the screen, or nearly as wide as the screen) the corner that is
# compared is the upper right one, and the step goes LEFT and down.
#
#   D2307-A   both arms: the rule's own numbers (wviewer::form_step_xy) for the left corner
#             and for the right corner, where it is asked in the source, and that the
#             question boxes of issue 2306 are no forms
#   D2307-S   a display with a window manager: `Axes...`, then `Delete...`, then `Add
#             Trace...`; a form closed and opened again; a form opened while only a stepped
#             one is up; the first form alone; a question box up while a form is opened
#   D2307-R   the same display: the Waveforms window at the right of the screen (the forms
#             stand at its left, by their right edge), both orders of opening; the window
#             nearly as wide as the screen (the forms flush with the screen's right edge)
#
# REGISTERED IN `hcases` AND `dcases`.
# Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_wave_second_form_steps_2307
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set ::T_SCRATCH wavesecondform2307
source [file join $here run_doors_fixture_2122.tcl]

if {[catch {

## ── D2307-A: both arms ────────────────────────────────────────────────────────────
set got {}
foreach {xy taken fw fh sw sh step} {
  {745 60} {}                    494 257 1366 768 20
  {745 60} {{745 60}}            324 311 1366 768 20
  {745 60} {{745 60} {765 80}}   324 311 1366 768 20
  {745 60} {{765 80}}            494 257 1366 768 20
  {745 60} {{100 400}}           494 257 1366 768 20
  {745 60} {{785 100}}           494 257 1366 768 20
} { lappend got [t_ans wviewer::form_step_xy $xy $taken $fw $fh $sw $sh $step] }
check "D2307-A1 THE RULE'S OWN NUMBERS (wviewer::form_step_xy; the place, the outer corners of the\
 forms that are up, the form's size, the screen, the step): no form up: the place given; a\
 form on that corner: ONE STEP TO THE RIGHT AND DOWN; forms on the corner and on the first\
 step: two steps; only a stepped form up (the first was closed): one step beyond it, so\
 its title bar is not covered; a form dragged elsewhere: the place given; a form two steps\
 away: the place given" $got {{745 60} {765 80} {785 100} {785 100} {745 60} {745 60}}
set got {}
foreach {xy taken fw fh sw sh step} {
  {872 60}  {{872 60}}             494 257 1366 768 20
  {745 500} {{745 500}}            494 257 1366 768 20
  {872 511} {{872 511} {852 491}}  494 257 1366 768 20
  {0 0}     {{0 0}}                1366 768 1366 768 20
  {745 60}  {{745 60}}             494 257 1366 768 0
} {
  set r [t_ans wviewer::form_step_xy $xy $taken $fw $fh $sw $sh $step]
  lassign $r x y
  lappend got [list $r [expr {[string is integer -strict $x] && [string is integer -strict $y] && $x >= 0 && $y >= 0 && $x + $fw <= $sw && $y + $fh <= $sh}]]
}
check "D2307-A2 INSIDE THE SCREEN, AND A STEP UP WHERE THERE IS NO ROOM DOWN (the form is whole on the\
 screen; a form that stepped up lies over the title bar of the form it stepped away from):\
 with no room for a step to the right the step goes left; with none down it goes UP; in the\
 screen's lower right corner two steps go up and left; a form as large as the screen stays\
 where it is; a step of nothing moves nothing: {the place; whole on the screen} each" $got {{{852 80} 1} {{765 480} 1} {{832 471} 1} {{0 0} 1} {{745 60} 1}}
set fp [info body wviewer::form_place]
check "D2307-A3 WHERE THE STEP IS ASKED IN THE SOURCE: wviewer::form_place asks the rule once, after\
 issue 2272's place, for the forms it has placed itself (its note `formplaced`); the\
 question boxes of the Waveforms window (wviewer::ask_box) are placed by their own rule\
 and are never in that note: {the rule is asked once; after the first place; the note is\
 written; only noted forms count; the box's proc asks neither}" \
  [list [regexp -all {wviewer::form_step_xy} $fp] \
        [expr {[string first {wviewer::form_place_xy} $fp] >= 0 && [string first {wviewer::form_place_xy} $fp] < [string first {wviewer::form_step_xy} $fp]}] \
        [regexp -all {set formplaced\(\$w\) 1} $fp] [regexp -all {info exists formplaced\(\$f\)} $fp] \
        [regexp -all {form_place|formplaced} [t_ans info body wviewer::ask_box]]] {1 1 1 1 0}
check "D2307-A4 with no window (and with no display) the placing raises nothing and places nothing" \
  [t_ans wviewer::form_place .no.such.form] {}
## the right corner: a form that is up is given as {x y width}; the three forms are 494, 324 and 954 wide
set got {}
foreach {xy taken fw fh sw sh step} {
  {330 0}   {{160 0 494}}                324 311 1366 768  20
  {160 0}   {{330 0 324}}                494 257 1366 768  20
  {412 0}   {{872 0 494} {1022 20 324}}  954 421 1366 768  20
  {254 0}   {{714 0 494} {864 20 324}}   954 445 1920 1080 20
  {714 0}   {{254 0 954}}                494 253 1920 1080 20
  {180 40}  {{330 60 324}}               494 257 1366 768  20
  {290 100} {{330 60 324}}               324 311 1366 768  20
  {330 0}   {{160 0}}                    324 311 1366 768  20
  {745 60}  {{745 60 494}}               494 257 1366 768  20
} { lappend got [t_ans wviewer::form_step_xy $xy $taken $fw $fh $sw $sh $step] }
check "D2307-A5 THE RIGHT CORNER (forms that stand by their right edge; before: no step, the second\
 form level with the first and over its title bar): a narrower form whose upper right\
 corner would stand on that of a form that is up: ONE STEP TO THE LEFT AND DOWN; a wider\
 form opened second: the same; a third form with two up (one of them stepped): two steps;\
 the same three widths on the larger screen; the widest form up first, a narrower one\
 second; a form within a step up and right of the corner: one step beyond the corner; a form\
 two steps away: the place given; a form that is up given with no width: the place given;\
 both corners on one line (one width): the left corner's step, to the right and down" \
  $got {{310 20} {140 20} {372 40} {214 40} {694 20} {140 80} {290 100} {330 0} {765 80}}
set got {}
foreach {xy taken fw fh sw sh step} {
  {0 60}    {{630 60 324}}   954 421 1366 768 20
  {330 440} {{160 440 494}}  324 311 1366 768 20
  {1042 0}  {{872 0 494}}    324 311 1366 768 20
  {330 0}   {{160 0 494}}    324 311 1366 768 0
} {
  set r [t_ans wviewer::form_step_xy $xy $taken $fw $fh $sw $sh $step]
  lassign $r x y
  lappend got [list $r [expr {[string is integer -strict $x] && [string is integer -strict $y] && $x >= 0 && $y >= 0 && $x + $fw <= $sw && $y + $fh <= $sh}]]
}
check "D2307-A6 THE RIGHT CORNER, INSIDE THE SCREEN: with no room for a step to the left the step goes\
 right; with none down it goes up; a form flush with the screen's right edge steps left and\
 down; a step of nothing moves nothing: {the place; whole on the screen} each" \
  $got {{{20 80} 1} {{310 420} 1} {{1022 20} 1} {{330 0} 1}}

if {!$HAVEX} {
  puts "skip: D2307-S and D2307-R need a display (the Waveforms window and its forms)"
} else {
t_windows
if {!$HAVEWM} {
  puts "skip: D2307-S and D2307-R -- no window manager on this display (AUDIT_WM=none): the place of a window and its frame are the window manager's"
} else {
set tok $gkey
## a real click on a button: the pointer on it, Enter, press, release
proc s_click {b} {
  if {![winfo exists $b]} { return NOBUTTON }
  set x [expr {[winfo width $b] / 2}] ; set y [expr {[winfo height $b] / 2}]
  event generate $b <Motion> -warp 1 -x $x -y $y ; update
  incr ::t_time 2000
  event generate $b <Enter> ; update
  event generate $b <ButtonPress-1> -x $x -y $y -time $::t_time ; update
  incr ::t_time 80
  if {[winfo exists $b]} { event generate $b <ButtonRelease-1> -x $x -y $y -state 256 -time $::t_time ; update }
  return ok
}
## the outer rectangle of toplevel `w` with the frame the window manager drew: {x y w h top},
## `top` the height of the frame above the window's inside (its title bar); {} when not up
proc s_outer {w} {
  if {![winfo exists $w] || ![winfo ismapped $w]} { return {} }
  if {![regexp {^[0-9]+x[0-9]+\+(-?[0-9]+)\+(-?[0-9]+)$} [wm geometry $w] -> gx gy]} { return {} }
  set bl [expr {[winfo rootx $w] - $gx}] ; set bt [expr {[winfo rooty $w] - $gy}]
  return [list $gx $gy [expr {[winfo width $w] + 2 * $bl}] [expr {[winfo height $w] + $bt + $bl}] $bt]
}
proc s_whole {o} { lassign $o x y w h ; return [expr {$o ne {} && $x >= 0 && $y >= 0 && $x + $w <= [winfo screenwidth .] && $y + $h <= [winfo screenheight .]}] }
## an entry of the Graph menu of the Waveforms window, by its label; the form `form` waited for
proc s_form {label form} {
  set m [t_viewer].wvmenubar.graph
  set mi -1
  for {set i 0} {$i <= [$m index end]} {incr i} {
    if {[$m type $i] eq {command} && [$m entrycget $i -label] eq $label} { set mi $i }
  }
  if {$mi < 0} { return NOENTRY }
  $m invoke $mi ; update
  set w [t_viewer].$form
  t_until [list expr "\[winfo exists $w\] && \[winfo ismapped $w\]"] 5000
  t_until [list expr "\[lindex \[s_outer $w\] 2\] > 20"] 3000
  t_settle 250
  return [s_outer $w]
}
proc s_close {args} { foreach f $args { catch {destroy [t_viewer].$f} } ; update ; t_settle 200 }
## whether the point `x y` of the screen is inside rectangle `o`
proc s_in {o x y} { lassign $o ox oy ow oh ; return [expr {$x >= $ox && $x < $ox + $ow && $y >= $oy && $y < $oy + $oh}] }
## whether the widget at the centre of button `b` is `b` itself
proc s_seen {b} {
  if {![winfo exists $b] || ![winfo viewable $b]} { return 0 }
  return [expr {[winfo containing [expr {[winfo rootx $b] + [winfo width $b] / 2}] [expr {[winfo rooty $b] + [winfo height $b] / 2}]] eq $b}]
}

## ── the run that brings the Waveforms window up ───────────────────────────────────
raise $gtop ; update
for {set i 0} {$i < 200} {incr i} { catch {focus -force $gtop} ; update ; if {[focus -displayof .] eq $gtop} break ; after 50 }
set b $gtop.strip.netrun
event generate $b <Motion> -warp 1 -x [expr {[winfo width $b] / 2}] -y [expr {[winfo height $b] / 2}] ; update
s_click $b
t_until {t_running} 5000
set ended [t_until {expr {![t_running]}} 90000]
t_until {expr {[t_viewer] ne {} && [winfo exists [t_viewer]] && [winfo ismapped [t_viewer]]}} 20000
t_watch_over
set vtop [t_viewer]
set sw [winfo screenwidth .] ; set sh [winfo screenheight .]
## (the window's own size and place: the display lane's home hands the last window's on)
wm geometry $vtop 640x560+40+40 ; update
t_until [list expr "abs(\[lindex \[s_outer $vtop\] 0\] - 40) <= 3 && abs(\[winfo width $vtop\] - 640) <= 3"] 5000
t_settle 300
set win [s_outer $vtop]
puts "say: the screen is ${sw}x$sh ($WM); the Waveforms window (frame counted) is $win"

## ── Axes, then Delete, then Add Trace ─────────────────────────────────────────────
set a1 [s_form {Axes...} wvaxes]
lassign $a1 ax ay aw ah at
set base [t_ans wviewer::form_place_xy [lrange $win 0 3] $aw $ah $sw $sh]
check "D2307-S1 THE FIRST FORM KEEPS ITS PLACE (issue 2272's): Graph > Axes... alone comes up where\
 the one rule puts a form of its size beside the window, whole on the screen: {the run\
 ended; the form is up; at the rule's place; whole on the screen}" \
  [list $ended [expr {$a1 ne {}}] [expr {abs($ax - [lindex $base 0]) <= 3 && abs($ay - [lindex $base 1]) <= 3}] [s_whole $a1]] {1 1 1 1}
set d1 [s_form {Delete...} wvdel]
lassign $d1 dx dy dw dh dt
puts "say: Axes (frame counted) is ${aw}x$ah at $ax,$ay with a title bar of $at; Delete is ${dw}x$dh at $dx,$dy"
set dbase [t_ans wviewer::form_place_xy [lrange $win 0 3] $dw $dh $sw $sh]
check "D2307-S2 THE ISSUE: with Axes up, Graph > Delete... comes up ONE TITLE BAR'S HEIGHT TO THE RIGHT\
 AND DOWN of the corner it would have had (before: on that corner, over the title bar of\
 Axes and its OK), whole on the screen; Axes has not moved and its title bar is not under\
 Delete: {Delete is up; the corner both would have had is one corner; the title bar's\
 height is a real one; Delete stands a step from that corner both ways; whole on the\
 screen; Axes where it was; a point of the title bar of Axes is not under Delete; OK and\
 Cancel of Delete in view}" \
  [list [expr {$d1 ne {}}] [expr {abs([lindex $dbase 0] - $ax) <= 3 && abs([lindex $dbase 1] - $ay) <= 3}] \
        [expr {$at >= 8 && $at <= 80}] \
        [list [expr {abs(abs($dx - $ax) - $at) <= 3}] [expr {abs(abs($dy - $ay) - $at) <= 3}]] \
        [s_whole $d1] [expr {[lrange [s_outer $vtop.wvaxes] 0 1] eq [list $ax $ay]}] \
        [expr {![s_in $d1 [expr {$ax + $aw / 2}] [expr {$ay + $at / 2}]] || ![s_in $d1 [expr {$ax + 6}] [expr {$ay + $at / 2}]]}] \
        [list [s_seen $vtop.wvdel.btns.proceed] [s_seen $vtop.wvdel.btns.cancel]]] \
  {1 1 1 {1 1} 1 1 1 {1 1}}
set t1 [s_form {Add Trace...} wvadd]
lassign $t1 tx ty tw th tt
set tbase [t_ans wviewer::form_place_xy [lrange $win 0 3] $tw $th $sw $sh]
set near 0
foreach o [list [s_outer $vtop.wvaxes] [s_outer $vtop.wvdel]] {
  if {abs($tx - [lindex $o 0]) < $at - 3 && abs($ty - [lindex $o 1]) < $at - 3} { set near 1 }
}
puts "say: Add Trace is ${tw}x$th at $tx,$ty; the rule's place for its size is $tbase"
check "D2307-S3 A THIRD FORM, Graph > Add Trace... with both up: whole on the screen, and on the\
 corner of neither of the two: {the form is up; whole on the screen; it stands on a\
 corner of another form; the three forms are up}" \
  [list [expr {$t1 ne {}}] [s_whole $t1] $near \
        [list [expr {[s_outer $vtop.wvaxes] ne {}}] [expr {[s_outer $vtop.wvdel] ne {}}] [expr {[s_outer $vtop.wvadd] ne {}}]]] {1 1 0 {1 1 1}}
## Delete closed and opened again; Axes closed and opened again with only the stepped Delete up
s_close wvadd wvdel
set d2 [s_form {Delete...} wvdel]
s_close wvaxes
set a2 [s_form {Axes...} wvaxes]
lassign $a2 ax2 ay2 aw2 ah2
set d3 [s_outer $vtop.wvdel]
check "D2307-S4 A FORM CLOSED AND OPENED AGAIN: Delete, opened again beside Axes, takes its step\
 again; then Axes closed and opened again while only the stepped Delete is up: Axes comes\
 up a step beyond Delete (on the first corner it would lie over the title bar of Delete):\
 {Delete at its step again; Delete has not moved; Axes a step right and down of Delete;\
 whole on the screen; the title bar of Delete is not under Axes}" \
  [list [expr {[lrange $d2 0 1] eq [list $dx $dy]}] [expr {[lrange $d3 0 1] eq [list $dx $dy]}] \
        [list [expr {abs(abs($ax2 - $dx) - $at) <= 3}] [expr {abs(abs($ay2 - $dy) - $at) <= 3}]] [s_whole $a2] \
        [expr {![s_in $a2 [expr {$dx + $dw / 2}] [expr {$dy + $dt / 2}]] || ![s_in $a2 [expr {$dx + 6}] [expr {$dy + $dt / 2}]]}]] \
  {1 1 {1 1} 1 1}
## all closed: the first form is on the first corner again
s_close wvadd wvdel wvaxes
set d4 [s_form {Delete...} wvdel]
check "D2307-S5 ALL FORMS CLOSED, then Graph > Delete... alone: on the first corner (the rule's place\
 for its size), no step: {at the rule's place; whole on the screen}" \
  [list [expr {abs([lindex $d4 0] - [lindex $dbase 0]) <= 3 && abs([lindex $d4 1] - [lindex $dbase 1]) <= 3}] [s_whole $d4]] {1 1}
s_close wvdel
## a question box of the window is no form: a form opened while it waits takes the first corner
wviewer::new_tab $tok ; update
wviewer::add_trace $tok 0 lp ; update
set vcv [t_viewer_cv]
set up [t_ans wviewer::close_tab_ask $tok]
set qb $vtop.wvclosetab
t_until [list expr "\[winfo exists $qb\] && \[winfo ismapped $qb\]"] 4000
set listed [expr {[lsearch -exact [t_ans wviewer::forms_up $vtop] $qb] >= 0}]
## the box dragged onto the forms' own corner: a window that is tied and up and stands there, and is no form
proc s_at {w x y} { return [regexp "^\[0-9\]+x\[0-9\]+\\+$x\\+$y\$" [wm geometry $w]] }
wm geometry $qb +[lindex $base 0]+[lindex $base 1] ; update
t_until [list s_at $qb [lindex $base 0] [lindex $base 1]] 3000
t_settle 150
set onc [s_at $qb [lindex $base 0] [lindex $base 1]]
set a3 [s_form {Axes...} wvaxes]
set boxthere [expr {[winfo exists $qb] && [winfo ismapped $qb]}]
catch {uplevel #0 [wm protocol $qb WM_DELETE_WINDOW]} ; update
check "D2307-S6 THE QUESTION BOX OF ISSUE 2306 IS NO FORM: with the box `Close Tab?` up (it is tied\
 to the window as the forms are) AND DRAGGED ONTO THE FORMS' OWN CORNER, Graph > Axes... comes\
 up on the first corner, with no step for the box, and the box stays up: {the box came; it is\
 among the window's tied windows; it stands on the forms' corner; Axes at the rule's place;\
 the box is still up}" \
  [list $up $listed $onc [expr {abs([lindex $a3 0] - [lindex $base 0]) <= 3 && abs([lindex $a3 1] - [lindex $base 1]) <= 3}] $boxthere] {1 1 1 1 1}
s_close wvaxes
## ── the forms by their RIGHT edge ─────────────────────────────────────────────────
## the Waveforms window given a size and a place, waited for; its outer rectangle
proc s_window {w h x y} {
  global vtop
  s_close wvadd wvdel wvaxes
  wm geometry $vtop ${w}x${h}+$x+$y ; update
  t_until [list expr "abs(\[lindex \[s_outer $vtop\] 0\] - $x) <= 3 && abs(\[winfo width $vtop\] - $w) <= 3"] 5000
  t_settle 300
  return [s_outer $vtop]
}
## whether no point of the title bar of form `o` (its left end, its middle, its right end) is under form `n`
proc s_bar_free {o n} {
  lassign $o x y w h t
  foreach px [list [expr {$x + 6}] [expr {$x + $w / 2}] [expr {$x + $w - 6}]] { if {[s_in $n $px [expr {$y + $t / 2}]]} { return 0 } }
  return 1
}
## {form `n` ends a step LEFT of form `o`; it starts a step lower}, `at` the title bar's height
proc s_left_down {o n at} {
  lassign $o ox oy ow ; lassign $n nx ny nw
  return [list [expr {abs(($ox + $ow) - ($nx + $nw) - $at) <= 3}] [expr {abs($ny - $oy - $at) <= 3}]]
}
set winr [s_window 640 560 [expr {$sw - 640 - 14}] 40]
set ra [s_form {Axes...} wvaxes]
set rd [s_form {Delete...} wvdel]
lassign $ra rax ray raw rah rat
lassign $rd rdx rdy rdw rdh
puts "say: the Waveforms window at the right of the screen is $winr; Axes ${raw}x$rah at $rax,$ray; Delete ${rdw}x$rdh at $rdx,$rdy"
set rabase [t_ans wviewer::form_place_xy [lrange $winr 0 3] $raw $rah $sw $sh]
set rdbase [t_ans wviewer::form_place_xy [lrange $winr 0 3] $rdw $rdh $sw $sh]
set st1 [list [expr {$ra ne {} && $rd ne {}}] \
           [expr {abs($rax - [lindex $rabase 0]) <= 3 && abs($ray - [lindex $rabase 1]) <= 3 && abs($rax + $raw - [lindex $winr 0]) <= 3}] \
           [expr {abs([lindex $rdbase 0] + $rdw - ($rax + $raw)) <= 3 && abs([lindex $rdbase 1] - $ray) <= 3}] \
           [s_left_down $ra $rd $rat] [list [s_whole $ra] [s_whole $rd]] [expr {[lrange [s_outer $vtop.wvaxes] 0 1] eq [list $rax $ray]}] \
           [s_bar_free $ra $rd] [list [s_seen $vtop.wvdel.btns.proceed] [s_seen $vtop.wvdel.btns.cancel]]]
## the other order of opening: Delete, then the wider Axes
s_close wvadd wvdel wvaxes
set rd2 [s_form {Delete...} wvdel]
set ra2 [s_form {Axes...} wvaxes]
set st2 [list [expr {$ra2 ne {} && $rd2 ne {}}] [expr {abs([lindex $rd2 0] - [lindex $rdbase 0]) <= 3 && abs([lindex $rd2 1] - [lindex $rdbase 1]) <= 3}] \
           [s_left_down $rd2 $ra2 $rat] [list [s_whole $ra2] [s_whole $rd2]] [s_bar_free $rd2 $ra2]]
check "D2307-R1 THE WAVEFORMS WINDOW AT THE RIGHT OF THE SCREEN (its forms stand at its LEFT, every form's\
 right edge on the window's left edge): with Axes up, Graph > Delete... comes up ONE TITLE BAR'S\
 HEIGHT TO THE LEFT AND DOWN of the upper right corner it would have had (before: level with\
 Axes, its right edge on the same line, over 66 per cent of it); and opened the other way\
 round the wider Axes steps left and down of Delete (before: over the whole title bar of\
 Delete): {both forms up; Axes at the rule's place, its right edge at the window's left edge;\
 the place Delete would have had ends on that right edge, level with Axes; {Delete ends a\
 step left; starts a step lower}; both whole on the screen; Axes where it was; no point of\
 the title bar of Axes is under Delete; OK and Cancel of Delete in view} {both up; Delete at\
 the rule's place; {Axes ends a step left of Delete; starts a step lower}; both whole on the\
 screen; no point of the title bar of Delete is under Axes}" \
  [list $st1 $st2] {{1 1 1 {1 1} {1 1} 1 1 {1 1}} {1 1 {1 1} {1 1} 1}}
## the window nearly as wide as the screen: no room at either side, the forms flush with the screen's right edge
set winw [s_window [expr {$sw - 40}] 560 0 40]
set wa [s_form {Axes...} wvaxes]
set wd [s_form {Delete...} wvdel]
set wt [s_form {Add Trace...} wvadd]
lassign $wa wax way waw wah wat
puts "say: the Waveforms window nearly as wide as the screen is $winw; Axes at [lrange $wa 0 1], Delete at [lrange $wd 0 1], Add Trace at [lrange $wt 0 1]"
check "D2307-R2 THE WAVEFORMS WINDOW NEARLY AS WIDE AS THE SCREEN (no room beside it: every form comes up\
 flush with the screen's right edge): Axes, then Delete, then Add Trace stand as a stair to\
 the left and down, each whole on the screen with the title bar of the form before it free\
 (before: all three level on that edge, one over the other): {the three forms up; Axes flush\
 with the screen's right edge; {Delete ends a step left of Axes; starts a step lower}; {Add\
 Trace ends a step left of Delete; starts a step lower}; the three whole on the screen; the\
 title bar of Axes is not under Delete; the title bar of Delete is not under Add Trace}" \
  [list [expr {$wa ne {} && $wd ne {} && $wt ne {}}] [expr {abs($wax + $waw - $sw) <= 3}] \
        [s_left_down $wa $wd $wat] [s_left_down $wd $wt $wat] [list [s_whole $wa] [s_whole $wd] [s_whole $wt]] \
        [s_bar_free $wa $wd] [s_bar_free $wd $wt]] {1 1 {1 1} {1 1} {1 1 1} 1 1}
## (the window's size and place as the rows above had them)
s_window 640 560 40 40
check "D2307-S7 no background error in all of it" $::BG {}
}
}
} err]} {
  puts "FATAL-ERR: $err"
  catch {puts $::errorInfo}
  incr fail
}
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
  exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
