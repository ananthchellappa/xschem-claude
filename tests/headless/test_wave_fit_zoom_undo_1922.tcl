# issue 1922 -- the Waveform Viewer: View > Fit leaves the axes automatic, and
# every zoom is a step of the viewer's undo and a line of the action log.
#
#   tests/headless/run_suites.sh [--nogui] test_wave_fit_zoom_undo_1922
#
# Two rulings of 2026-12-05 on issue 1917:
#
#   FF  "Repair: after Fit the axes are automatic". View > Fit and the `f` key
#       (wviewer::fit) used to read the engine's fit back into the model, four
#       numbers per strip, so the next run was drawn in the fitted windows of
#       the run before it. Now the model's ends are blank after Fit and the
#       next run is fitted by itself.
#   FU  "Every zoom: also the box, a drag on the axis numbers, and Fit". The
#       engine's three zooms (the right-button box, the right-button drag over
#       the Y numbers, the left-button drag over the axis numbers) and Fit are
#       steps of the undo: `u` takes that zoom back, `U` gives it again, an
#       automatic axis comes back as automatic. Pans stay out.
#   FL  each of these steps writes a line that replays it: `wviewer::zoom_to
#       <token> <windows>` for the engine's zooms (wviewer::zoom_note),
#       `wviewer::fit <token>` for Fit. A replayed session ends on the same
#       windows, the same model and the same undo depth.
#
#   FS  two subwindows: a zoom is the subwindow's, the walk through the undo
#       is the window's.
#
# The close pass of the stage (2026-12-06) added:
#
#   FX  a value that is not a finite number reaches no graph: Graph > Axes...
#       and wviewer::apply_range refuse it before anything is written, as
#       wviewer::zoom_to does (wviewer::finite_num), and say what to type.
#   FT  a tab that was not on screen when the next run arrived comes back with
#       its automatic axes fitted to that run.
#
# The repairs after the review pass (2026-12-06) added:
#
#   FT7, FT8, FP13  a tab that comes back is rebuilt as the tab on screen is
#       (wviewer::tab_keep, wviewer::tab_view_carry): an automatic Y on a
#       strip zoomed in X stays automatic across a tab switch, and a tab
#       hidden when a run arrives ends as the tab on screen ends.
#   FX4 to FX8, and rows in FP7 to FP10 and FL10  the two ends of an axis are
#       judged together (wviewer::ends_why: ends too far apart, equal ends,
#       ends the larger first), a whole number with a leading zero is the
#       decimal number it says (wviewer::num_plain), and a strip number has
#       one reading.
#   and rows in the bands above: what wviewer::zoom_to says when it refuses,
#   two ends typed the larger first, a zoom that would end on a window of no
#   width, a bold trace across `u`, the guards no row held.
#
# The repair pass after that review (R3, 2026-12-06) added:
#
#   FT9, FT10  the traces of a tab kept (wviewer::hold_manual) or released
#       (wviewer::hold_release) while the tab is not on screen: the view the
#       tab was left with follows the rewrite (wviewer::graphs_rewrite).
#   FT11  closing the tab on screen brings a hidden tab forward with its view.
#   FX9, FX12  Graph > Axes... judges and orders only a pair changed in it.
#   FX10, FX13  wviewer::apply_range judges one end with the end the model
#       holds.  FX11  the wheel's pan at the end of the number line is silent.
#   FX14 to FX16  the body zoom-out and the X pan from a window near the
#       largest number (wviewer::step_ends): LAST, they stall the tree before.
#
# FA, FP and FD rows run on both arms: the pure procs, and wviewer::zoom_note
# and wviewer::zoom_to with their callees replaced by recorders. FF, FU, FL,
# FX, FS and FT rows drive the real viewer's canvas and need a display.
#
# NO ROW WAITS. The clock of a burst is this suite's own (wviewer::zoom_clock
# replaced), every wheel event is preceded by a Motion to its pixel, and every
# "next run" is a result file written again and given a time of its own, so
# the load reads new data on a machine of any speed.
#
# The viewer's edits run with the autosave off already (wviewer::with_edit);
# the line below keeps the main window's untitled buffer from leaving a file
# in the directory the suite was started from.
set ::autosave_backup 0

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc check_true {name cond} { check $name [expr {$cond ? 1 : 0}] 1 }
proc pcall {script} {
  if {[catch {uplevel 1 $script} r]} { return "ERR:$r" }
  return $r
}

set no_recent_files 1
set here    [file normalize [file dirname [info script]]]
set repo    [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
set scratch [test_scratch wvfit1922]

set cellroot  [file join $repo sky130A xschem_libs sky130_tests test_nfet_final]
set statefile [file join $cellroot ngspice_state1 test_nfet_final.state]
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE sky130_tests [file join $repo sky130A xschem_libs sky130_tests]"
puts $f "DEFINE sky130_fd_pr [file join $repo sky130A xschem_libs sky130_fd_pr]"
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}

set ::arm display
if {[catch {set fd [open /proc/self/cmdline rb]; set cl [read $fd]; close $fd}]} { set cl {} }
if {[string first "--nogui" [string map {\x00 { }} $cl]] >= 0} { set ::arm nogui }
set ::want_x [expr {$::arm eq {display} && [info exists ::env(DISPLAY)] && $::env(DISPLAY) ne {}}]
set ::have_x [expr {[info exists ::has_x] && [info commands winfo] ne {}}]
check "FA0 the arm that ran is the arm that was asked for (arm=$::arm wanted-x=$::want_x have-x=$::have_x)" \
  [expr {$::want_x && !$::have_x ? {DISPLAY ARM ASKED, XSCHEM CAME UP WITHOUT ONE} : {ok}}] ok

# the clock of a burst is this suite's
set ::zclock 1000000
if {[info commands wviewer::zoom_clock] ne {}} { rename wviewer::zoom_clock wviewer::__f_zoom_clock }
proc wviewer::zoom_clock {} { return $::zclock }
set zgap [expr {[info exists ::wviewer::zoom_gap] ? $::wviewer::zoom_gap : {}}]
if {![string is integer -strict $zgap] || $zgap <= 0} { set zgap 500 }
proc tick {ms} { incr ::zclock $ms }
proc rest {} { tick [expr {$::zgap * 10}] }

if {[catch {

# ============================================================================
# FP* -- both arms: the pure procs
# ============================================================================
# two views of two strips, as wviewer::view_take answers them (the keys a row
# needs: `cur`, the rect's tokens, and `left`, what each axis was fitted to)
proc vrec {x1 x2 y1 y2 {lx1 0} {lx2 1} {ly1 1} {ly2 2}} {
  return [dict create tr {} \
    cur [list x1 $x1 x2 $x2 y1 $y1 y2 $y2 ypos1 0 ypos2 2 dataset -1] \
    left [list x1 $lx1 x2 $lx2 y1 $ly1 y2 $ly2 ypos1 0 ypos2 2]]
}
set v0 [list [vrec 0 1 1 2] [vrec 0 1 1 2]]
check "FP1 zoom_moved: two views that read the same windows: nothing moved" \
  [pcall {wviewer::zoom_moved $v0 $v0}] {}
check "FP2 zoom_moved: X moved on both strips and Y on the second: each strip's entry names both ends of each axis that moved, as the later view has them" \
  [pcall {wviewer::zoom_moved $v0 [list [vrec 0.2 0.5 1 2] [vrec 0.2 0.5 1.25 1.75]]}] \
  {0 {x1 0.2 x2 0.5} 1 {x1 0.2 x2 0.5 y1 1.25 y2 1.75}}
check "FP3 zoom_moved: one end of Y moved on the second strip alone: that strip, both ends of Y, nothing of X" \
  [pcall {wviewer::zoom_moved $v0 [list [vrec 0 1 1 2] [vrec 0 1 1 2.5]]}] {1 {y1 1 y2 2.5}}
check "FP4 zoom_moved: numbers are compared as numbers (1 and 1.0, 0 and 0e0): nothing moved" \
  [pcall {wviewer::zoom_moved $v0 [list [vrec 0e0 1.0 1.0 2.0] [vrec 0 1 1 2]]}] {}
check "FP5 zoom_moved: views of another number of strips, and a strip one side has no numbers of: nothing" \
  [list [pcall {wviewer::zoom_moved $v0 [list [vrec 0.2 0.5 1 2]]}] \
        [pcall {wviewer::zoom_moved $v0 [list [dict create cur {}] [vrec 0 1 1 2]]}]] {{} {}}
check "FP6 zoom_moved: what a strip was last fitted to (`left`) is not what is compared: a view that differs in that alone moved nothing" \
  [pcall {wviewer::zoom_moved $v0 [list [vrec 0 1 1 2 0 5 0 9] [vrec 0 1 1 2]]}] {}
set okrows {}
foreach {tag w n} {
  good        {0 {x1 0.2 x2 0.5} 1 {x1 0.2 x2 0.5 y1 1 y2 2}}  2
  empty       {}                                                2
  odd         {0 {x1 0.2 x2 0.5} 1}                             2
  strip-high  {2 {x1 0.2 x2 0.5}}                               2
  strip-neg   {-1 {x1 0.2 x2 0.5}}                              2
  strip-word  {a {x1 0.2 x2 0.5}}                               2
  strip-twice {0 {x1 0.2 x2 0.5} 0 {y1 1 y2 2}}                 2
  token       {0 {x1 0.2 x2 0.5 color 4}}                       2
  one-end     {0 {x1 0.2}}                                      2
  no-axis     {0 {}}                                            2
  inf         {0 {x1 0.2 x2 inf}}                               2
  nan         {0 {y1 NaN y2 2}}                                 2
  word        {0 {x1 0.2 x2 wide}}                              2
  band        {1 {ypos1 0 ypos2 4}}                             2
  no-width    {0 {x1 0.5 x2 0.5}}                               2
  no-height   {0 {x1 0.2 x2 0.5 y1 1 y2 1.0}}                   2
  reversed    {0 {x1 0.5 x2 0.2}}                               2
  overflow    {0 {x1 0 x2 1e400}}                               2
  hex         {0 {x1 0x0 x2 0x1}}                               2
  blank-in    {0 {x1 { 0.25} x2 0.75}}                          2
  lead-zero   {0 {x1 010 x2 20}}                                2
  far-apart   {0 {x1 -1e308 x2 1e308}}                          2
  far-apart-y {1 {y1 -1.5e308 y2 1.5e308}}                      2
  wide        {0 {x1 -8e307 x2 8e307}}                          2
  same-zeros  {0 {x1 010 x2 10}}                                2
  strip-hex   {0x1 {x1 0.2 x2 0.5}}                             2
  strip-zero  {01 {x1 0.2 x2 0.5}}                              2
  strip-plus  {+1 {x1 0.2 x2 0.5}}                              2
  strip-blank {{ 1} {x1 0.2 x2 0.5}}                            2
  strip-two   {1 {x1 0.2 x2 0.5} 01 {y1 1 y2 2}}                2
} { lappend okrows $tag [pcall {wviewer::zoom_wins_ok $w $n}] }
check "FP7 zoom_wins_ok: the windows a line may carry are whole: a strip on screen named once, an axis by both its ends, finite numbers, two ends that differ, the six axis tokens and no other" \
  $okrows {good 1 empty 0 odd 0 strip-high 0 strip-neg 0 strip-word 0 strip-twice 0 token 0 one-end 0 no-axis 0 inf 0 nan 0 word 0 band 1 no-width 0 no-height 0 reversed 1 overflow 0 hex 0 blank-in 0 lead-zero 1 far-apart 0 far-apart-y 0 wide 1 same-zeros 0 strip-hex 0 strip-zero 0 strip-plus 0 strip-blank 0 strip-two 0}
check "FP7 ...teeth: Tcl reads each of the strip numbers refused above as an integer, 010 as 8 where the engine reads 10, and the distance between -1e308 and 1e308 as no finite number although each end is one" \
  [list [lmap v {0x1 01 +1 { 1}} { string is integer -strict $v }] [expr {010}] [expr {abs(1e308 - -1e308) <= 1.7976931348623157e308}]] {{1 1 1 1} 8 0}

# ---- the close pass: one check of a value from outside, and what a refusal says
set nums {}
foreach v {0 1 -3 +2.5 .5 5. 1e-6 1E5 1.5e+06 0.0 -0 00.5
           {} 1e400 -1e400 inf -inf Infinity nan NaN 0x10 0b1 0o7 010 08 { 1} {1 } 1u abc 1e {1 2} --1} {
  lappend nums [pcall {wviewer::finite_num $v}]
}
check "FP8 finite_num: ONE finite decimal number and nothing else. Twelve plain spellings are taken, and a whole number with a leading zero (010, 08: the decimal number it says, as the engine reads it); refused are a blank, a value that overflows (1e400), inf and nan in any case, hex, binary and octal spellings, blanks around a number, a unit letter, a word, half an exponent, two numbers, two signs" \
  $nums {1 1 1 1 1 1 1 1 1 1 1 1 0 0 0 0 0 0 0 0 0 0 0 1 1 0 0 0 0 0 0 0}
check "FP8 num_plain: a number the check took, with the zeros in front of its whole part taken off, so Tcl reads the number the engine reads (010 is 10, not 8; 08 is 8, not an error); every other spelling as it is" \
  [lmap v {05 010 08 -007 +00.5 0 00 0.5 1e5 -0 .5 100 0e0} { pcall {wviewer::num_plain $v} }] {5 10 8 -7 +0.5 0 0 0.5 1e5 -0 .5 100 0e0}
check "FP8 ends_why: the two ends of an axis judged together: the same number however spelled (0.5 and 5e-1, 010 and 10); too far apart for the distance to be a number (-1e308 and 1e308) although each end is finite; nothing to say about 0 and 1, 08 and 9, or two ends as wide as -8e307 and 8e307" \
  [lmap {a b} {0.5 5e-1 010 10 -1e308 1e308 1.5e308 -1.5e308 0 1 08 9 -8e307 8e307} { pcall {wviewer::ends_why $a $b} }] {same same far far {} {} {}}
check "FP8 ...teeth: Tcl itself reads 1e400, inf, 0x10 and 010 as numbers, so `string is double` is not that check" \
  [lmap v {1e400 inf 0x10 010} { string is double -strict $v }] {1 1 1 1}
set whys {}
foreach {tag w pat} {
  good        {0 {x1 0.2 x2 0.5}}          {}
  not-a-list  "0 \{x1"                     {*not a list of strips*for example {0 {x1 0 x2 1}}*}
  strip-gone  {5 {x1 0.2 x2 0.5}}          {*strip '5' is not in this viewer*strips 0 to 1*name a strip that is on screen*}
  strip-twice {0 {x1 0.2 x2 0.5} 0 {y1 1 y2 2}} {*strip 0 is named twice*give each strip once*}
  token       {0 {z1 0 z2 1}}              {*'z1' is not an end of an axis*x1 x2, y1 y2*}
  one-end     {1 {y1 0.2}}                 {*strip 1: y1 is given without y2*both its ends*{y1 0 y2 1}*}
  word        {0 {x1 abc x2 0.5}}          {*strip 0: x1 'abc' is not a finite number*type a plain decimal number*}
  overflow    {0 {x1 0 x2 1e400}}          {*strip 0: x2 '1e400' is not a finite number*type a plain decimal number*}
  equal       {0 {x1 0.5 x2 5e-1}}         {*strip 0: x1 and x2 are the same number*give two ends that differ*}
  far-apart   {0 {x1 -1e308 x2 1e308}}     {strip 0: x1 '-1e308' and x2 '1e308' are further apart than a number can hold; give two ends closer together}
  strip-hex   {0x1 {x1 0.2 x2 0.5}}        {strip '0x1' is not written as a strip number (it has strips 0 to 1); write the number in plain decimal digits with no sign, blank or leading zero, for example {0 {x1 0 x2 1}}}
  strip-zero  {1 {x1 0.2 x2 0.5} 01 {y1 1 y2 2}} {strip '01' is not written as a strip number*plain decimal digits*}
} {
  set m [pcall {wviewer::zoom_wins_why $w 2}]
  lappend whys $tag [expr {$pat eq {} ? [expr {$m eq {}}] : [string match $pat $m]}]
}
check "FP9 zoom_wins_why: nothing to say about whole windows; for each kind of windows that are not whole, one sentence that names what is wrong (the strip, the end, the text as typed) and what to type in its place" \
  $whys {good 1 not-a-list 1 strip-gone 1 strip-twice 1 token 1 one-end 1 word 1 overflow 1 equal 1 far-apart 1 strip-hex 1 strip-zero 1}
check "FP9 ...a viewer of one strip is told so in words (`strip 0 alone`)" \
  [string match {*it has strip 0 alone*} [pcall {wviewer::zoom_wins_why {3 {x1 0 x2 1}} 1}]] 1
check "FP10 zoom_wins_order: two ends typed the larger first are put in order, axis by axis; ends in order stay as they are" \
  [list [pcall {wviewer::zoom_wins_order {0 {x1 0.8 x2 0.2 y1 2 y2 1} 1 {ypos1 3 ypos2 0}}}] \
        [pcall {wviewer::zoom_wins_order {0 {x1 0.2 x2 0.8} 1 {y1 1 y2 2}}}]] \
  {{0 {x1 0.2 x2 0.8 y1 1 y2 2} 1 {ypos1 0 ypos2 3}} {0 {x1 0.2 x2 0.8} 1 {y1 1 y2 2}}}
check "FP10 ...and every end is handed on as Tcl and the engine both read it: 010 and 05 are 10 and 5, put in order as those numbers (teeth: to Tcl 010 is 8)" \
  [pcall {wviewer::zoom_wins_order {0 {x1 010 x2 05 y1 09 y2 010}}}] {0 {x1 5 x2 10 y1 9 y2 10}}
check "FP11 zoom_wins_flat: 1 for windows with an axis of no width (two ends the same number, however spelled) or an end that is not finite; 0 for windows that show something" \
  [list [pcall {wviewer::zoom_wins_flat {0 {x1 0.25296327 x2 0.25296327} 1 {y1 1 y2 2}}}] \
        [pcall {wviewer::zoom_wins_flat {0 {x1 0.5 x2 5e-1}}}] \
        [pcall {wviewer::zoom_wins_flat {0 {x1 0 x2 inf}}}] \
        [pcall {wviewer::zoom_wins_flat {0 {x1 0.2 x2 0.5} 1 {x1 0.2 x2 0.5 y1 1 y2 2}}}] \
        [pcall {wviewer::zoom_wins_flat {}}]] {1 1 1 0 0}
check "FP12 zoom_wins_shown: 1 when every window named is the one the view shows, number for number (0.50 is 0.5); 0 when one end differs or the view has no numbers for the strip" \
  [list [pcall {wviewer::zoom_wins_shown {0 {x1 0 x2 1.0} 1 {y1 1 y2 2.00}} $v0}] \
        [pcall {wviewer::zoom_wins_shown {0 {x1 0 x2 0.9}} $v0}] \
        [pcall {wviewer::zoom_wins_shown {0 {x1 0 x2 1}} [list [dict create cur {}] [vrec 0 1 1 2]]}]] {1 0 0}
# what a tab hands its ONE rebuild when it comes back to the screen (the
# repairs after the review pass): the view it was left with, as a rebuild of
# the tab on screen carries it, and as a load of new data carries it when one
# arrived meanwhile
set view4 [list [vrec 0 1 1 2] [vrec 0.2 0.5 1 2] [vrec 0 1 1.2 1.6] [vrec 0.2 0.5 1.2 1.6]]
set dbdc {type dc x0 v-sweep cur {/r/a.raw dc}}
check "FP13 tab_view_carry: with no new data the view is handed on as the tab was left, every record whole" \
  [expr {[pcall {wviewer::tab_view_carry $view4 0 $dbdc $dbdc}] eq $view4}] 1
set carried [pcall {wviewer::tab_view_carry $view4 1 $dbdc $dbdc}]
check "FP13 ...with new data only an axis somebody MOVED is kept: a strip nobody moved keeps nothing; X moved: X alone, so its Y is fitted to the new run over that X; Y moved and X not: Y alone; both moved: both" \
  [lmap r $carried { expr {[catch {dict get $r cur} c] ? {NO RECORD} : $c} }] \
  {{} {x1 0.2 x2 0.5 xnew 1} {y1 1.2 y2 1.6 ypos1 0 ypos2 2} {x1 0.2 x2 0.5 xnew 1 y1 1.2 y2 1.6 ypos1 0 ypos2 2}}
check "FP13 ...and what each axis was last fitted to travels with its record, so a kept window is still known as moved after the rebuild" \
  [lmap r $carried { expr {[catch {dict get $r left} c] ? {NO RECORD} : $c} }] [lmap r $view4 { dict get $r left }]

# ============================================================================
# FD* -- both arms: wviewer::zoom_note and the doors, callees replaced
# ============================================================================
set fd_stubbed {capture_live_view_state view_take state_snapshot log_action echo}
foreach p $fd_stubbed { rename wviewer::$p wviewer::__fd_$p }
# what the viewer says (wviewer::echo), recorded: a refusal is read in the CIW
set ::fd_said {}
proc wviewer::echo {msg {tag {}}} { lappend ::fd_said $msg; return 1 }
set ::fd_state S0
set ::fd_view {}
set ::fd_log {}
set ::fd_throw 0
proc wviewer::capture_live_view_state {token} { return 1 }
proc wviewer::view_take {token} { return $::fd_view }
proc wviewer::state_snapshot {token} {
  if {$::fd_throw} { error "no snapshot today" }
  return [list $::fd_state 0]
}
proc wviewer::log_action {line} { lappend ::fd_log $line }
set Z __f1922
dict set ::wviewer::windows $Z top .$Z
dict set ::wviewer::windows $Z win_path .$Z.drw
proc zdepth {} { wviewer::history_depth $::Z }
proc zhist {} { expr {[info exists ::wviewer::undo_hist($::Z)] ? $::wviewer::undo_hist($::Z) : {}} }

# the view before: strip 1 had been zoomed by the engine (its X is not what it
# was fitted to); the view after: a box moved X on both and Y on strip 1
set vb [list [vrec 0 1 1 2] [vrec 0.1 0.9 1 2]]
set va [list [vrec 0.2 0.5 1 2] [vrec 0.2 0.5 1.25 1.75]]
set wexp {0 {x1 0.2 x2 0.5} 1 {x1 0.2 x2 0.5 y1 1.25 y2 1.75}}
set ::fd_view $va
set ::fd_log {}
set r [pcall {wviewer::zoom_note $Z $vb}]
check "FD1 zoom_note after a zoom that moved windows: answers them, ONE undo point, ONE line, and the line is wviewer::zoom_to with the windows the zoom ended on" \
  [list $r [zdepth] $::fd_log] [list $wexp {1 0} [list [list wviewer::zoom_to $Z $wexp]]]
check "FD2 ...the point is the model before (no range folded in) with, beside it, the windows the engine alone knew BEFORE the zoom: strip 0 none, strip 1 its earlier zoom and what it was fitted to" \
  [lindex [zhist] end] \
  [list S0 0 [list {} [list x1 0.1 x2 0.9 y1 1 y2 2 ypos1 0 ypos2 2 left {x1 0 x2 1 y1 1 y2 2 ypos1 0 ypos2 2}]]]
# something waits to be redone, then a gesture that moved nothing
set ::wviewer::redo_hist($Z) {R1}
set ::fd_view $va
set ::fd_log {}
set r [pcall {wviewer::zoom_note $Z $va}]
check "FD3 a gesture that moved no window (a click, a box given up): no point, no line, and what waits to be redone still waits" \
  [list $r [zdepth] $::fd_log] {{} {1 1} {}}
set ::fd_view [list [vrec 0.2 0.5 1 2] [vrec 0.2 0.5 1.5 1.6]]
set ::fd_log {}
set r [pcall {wviewer::zoom_note $Z $va}]
check "FD4 a zoom that moved a window while something waited to be redone: a new point, and nothing waits any more (a new step ends the redo side)" \
  [list $r [zdepth] [llength $::fd_log]] [list {1 {y1 1.5 y2 1.6}} {2 0} 1]
# a burst of wheel steps is ended by such a step
set ::wviewer::zoomstep($Z) [dict create step [lindex [zhist] end] t $::zclock]
set ::fd_view $va
pcall {wviewer::zoom_note $Z $vb}
check "FD5 a zoom of this kind ends a burst of wheel steps: the burst's record is gone, so the next wheel step is a point of its own" \
  [list [info exists ::wviewer::zoomstep($Z)] [pcall {wviewer::zoom_burst $Z}]] {0 new}
set ::fd_throw 1
set ::fd_log {}
set d0 [zdepth]
set ::fd_view $vb
set r [pcall {wviewer::zoom_note $Z $va}]
set ::fd_throw 0
check "FD6 the history never stops a zoom: when no point can be taken (the snapshot throws) the windows are answered and the line is written, with no point" \
  [list [expr {$r ne {} && ![string match ERR:* $r]}] [zdepth] [llength $::fd_log]] [list 1 $d0 1]
set ::fd_log {}
set d0 [zdepth]
check "FD7 zoom_note with an empty view before, or on an unknown token: nothing" \
  [list [pcall {wviewer::zoom_note $Z {}}] [pcall {wviewer::zoom_note __nobody $vb}] [zdepth] $::fd_log] [list {} {} $d0 {}]
# the door that replays a line, with the three things it does to the canvas
# replaced as well: the write bracket (wviewer::with_edit) is a recorder that
# makes the next view the "after" view, as the engine's write would
foreach p {with_edit in_ctx readout_refresh} { rename wviewer::$p wviewer::__fd_$p }
set ::fd_edits 0
set ::fd_after {}
# the windows the caller is about to write: wviewer::zoom_note's `back` (a zoom
# taken back), else wviewer::zoom_to's `wins`
set ::fd_wrote {}
set ::fd_ctx {}
set ::fd_readout 0
proc wviewer::with_edit {token script} {
  incr ::fd_edits
  set ::fd_wrote {}
  foreach v_ {back wins} {
    upvar 1 $v_ up_
    if {[info exists up_]} { set ::fd_wrote $up_; break }
  }
  set ::fd_view $::fd_after
  return 1
}
proc wviewer::in_ctx {token script} { lappend ::fd_ctx $script; return {} }
proc wviewer::readout_refresh {token} { incr ::fd_readout; return {} }
set ::fd_view $vb
set ::fd_after $va
set ::fd_log {}
check "FD8 zoom_to on an unknown token, and with windows that are not whole for the strips on screen (a strip the viewer does not have, one end of an axis, an end that is no number): 0 each, NOTHING IS WRITTEN to the canvas, no point, no line" \
  [list [pcall {wviewer::zoom_to __nobody $wexp}] \
        [pcall {wviewer::zoom_to $Z {5 {x1 0.2 x2 0.5}}}] \
        [pcall {wviewer::zoom_to $Z {0 {x1 0.2}}}] \
        [pcall {wviewer::zoom_to $Z {0 {x1 0.2 x2 nan}}}] $::fd_edits [zdepth] $::fd_log] [list 0 0 0 0 0 $d0 {}]
# the close pass: every refusal SAYS what is wrong and what to type, where a
# typed command's answer is read, and an end that overflows is one of them
# (Tcl reads 1e400 as a number: infinity; on a rect it stalled the redraw)
set said {}
foreach {tag tk w pat} {
  closed   __nobody {0 {x1 0.2 x2 0.5}}  {wviewer::zoom_to: no waveform viewer window is open for '__nobody'*open that session's viewer*Nothing was changed.}
  gone     Z        {5 {x1 0.2 x2 0.5}}  {wviewer::zoom_to: strip '5' is not in this viewer*name a strip that is on screen. Nothing was changed.}
  equal    Z        {0 {x1 0.5 x2 0.5}}  {wviewer::zoom_to: strip 0: x1 and x2 are the same number*give two ends that differ. Nothing was changed.}
  text     Z        {0 {x1 abc x2 0.5}}  {wviewer::zoom_to: strip 0: x1 'abc' is not a finite number; type a plain decimal number*Nothing was changed.}
  overflow Z        {0 {x1 0 x2 1e400}}  {wviewer::zoom_to: strip 0: x2 '1e400' is not a finite number; type a plain decimal number*Nothing was changed.}
  hex      Z        {0 {x1 0x0 x2 0x1}}  {wviewer::zoom_to: strip 0: x1 '0x0' is not a finite number; type a plain decimal number*Nothing was changed.}
} {
  if {$tk eq {Z}} { set tk $Z }
  set ::fd_said {}
  set ::fd_view $vb
  set r [pcall {wviewer::zoom_to $tk $w}]
  lappend said $tag [list $r [llength $::fd_said] [string match $pat [lindex $::fd_said 0]]]
}
check "FD8e zoom_to refusing says ONE sentence each time, naming the cure: the token of a closed window, a strip that is gone, two equal ends, text where a number belongs, an end that overflows (1e400), a hex spelling. 0 each, NOTHING WRITTEN, no point, no line" \
  [list $said $::fd_edits [zdepth] $::fd_log] \
  [list {closed {0 1 1} gone {0 1 1} equal {0 1 1} text {0 1 1} overflow {0 1 1} hex {0 1 1}} 0 $d0 {}]
set ::fd_view {}
set ::fd_said {}
set r [pcall {wviewer::zoom_to $Z $wexp}]
check "FD8f zoom_to while the viewer's strips cannot be read: 0, nothing written, and it says to give the command again" \
  [list $r $::fd_edits [llength $::fd_said] [string match {*cannot be read just now*give the command again*} [lindex $::fd_said 0]]] {0 0 1 1}
set ::fd_view $vb
set ::fd_said {}
set ::fd_ctx {}
set ::fd_readout 0
set r [pcall {wviewer::zoom_to $Z $wexp}]
check "FD8b zoom_to with whole windows: one write to the canvas, answers 1, one point more, and the line is the command itself with the windows that moved" \
  [list $r $::fd_edits [zdepth] $::fd_log] \
  [list 1 1 [list [expr {[lindex $d0 0] + 1}] 0] [list [list wviewer::zoom_to $Z $wexp]]]
check "FD8g ...and the picture follows the write: ONE redraw in the viewer's context, the readout bar refreshed once, and nothing said" \
  [list $::fd_ctx $::fd_readout $::fd_said] [list [list {xschem redraw}] 1 {}]
# two ends typed the larger first: put in order and taken, with no message
set ::fd_view $vb
set ::fd_after [list [vrec 0.3 0.6 1 2] [vrec 0.1 0.9 1 2]]
set ::fd_log {}
set ::fd_said {}
set e0 $::fd_edits
set r [pcall {wviewer::zoom_to $Z {0 {x1 0.6 x2 0.3}}}]
check "FD8h zoom_to with two ends typed the larger first: the window is WRITTEN the smaller end first, it is a step and a line as any zoom, and nothing is said" \
  [list $r [expr {$::fd_edits - $e0}] $::fd_wrote $::fd_log $::fd_said] \
  [list 1 1 {0 {x1 0.3 x2 0.6}} [list [list wviewer::zoom_to $Z {0 {x1 0.3 x2 0.6}}]] {}]
set ::fd_after $va
set ::fd_view $va
set ::fd_after $::fd_view
set ::fd_log {}
set d1 [zdepth]
set e0 $::fd_edits
set r [pcall {wviewer::zoom_to $Z $wexp}]
check "FD8c zoom_to to windows that are shown already: 0, no point, no line" \
  [list $r [zdepth] $::fd_log] [list 0 $d1 {}]
set r [pcall {wviewer::zoom_to $Z {0 {x1 0.20 x2 5e-1}}}]
check "FD8c ...and NOTHING IS WRITTEN for them, however the numbers are spelled (0.20 and 5e-1 for a strip that shows 0.2 to 0.5): the rect keeps the text it had" \
  [list $r [expr {$::fd_edits - $e0}] [zdepth] $::fd_log] [list 0 0 $d1 {}]
# a zoom of the engine that ended on a window of no width (a box inside a box
# inside a box: a rect keeps only the figures the engine's dtoa() writes) is
# taken back
set flat [list [vrec 0.25296327 0.25296327 1 2] [vrec 0.25296327 0.25296327 1.2605635 1.2605637]]
set ::fd_view $flat
set ::fd_after $vb
set ::fd_log {}
set ::fd_said {}
set ::fd_ctx {}
set e0 $::fd_edits
set ::wviewer::redo_hist($Z) {R1}
set d1 [zdepth]
set r [pcall {wviewer::zoom_note $Z $vb}]
check "FD10 zoom_note after a zoom that ended on two equal X ends: it answers nothing, takes NO point, writes NO line and what waits to be redone still waits (a replay has no such line to refuse)" \
  [list $r [zdepth] $::fd_log] [list {} $d1 {}]
check "FD10 ...the windows the gesture moved are written back as they were before it (both ends of X on both strips, Y of strip 1), the picture is drawn again, and the user is told why the box did nothing and what to do" \
  [list [expr {$::fd_edits - $e0}] $::fd_wrote $::fd_ctx [llength $::fd_said] \
        [string match {*deeper than an axis can show*The view is left as it was*zoom out with u or View > Fit*} [lindex $::fd_said 0]]] \
  [list 1 {0 {x1 0 x2 1} 1 {x1 0.1 x2 0.9 y1 1 y2 2}} [list {xschem redraw}] 1 1]
unset -nocomplain ::wviewer::redo_hist($Z)
foreach p {with_edit in_ctx readout_refresh} {
  rename wviewer::$p {}
  rename wviewer::__fd_$p wviewer::$p
}
check "FD9 fit on an unknown token: 0" [pcall {wviewer::fit __nobody}] 0

foreach p $fd_stubbed {
  rename wviewer::$p {}
  rename wviewer::__fd_$p wviewer::$p
}
set ::wviewer::windows [dict remove $::wviewer::windows $Z]
unset -nocomplain ::wviewer::undo_hist($Z) ::wviewer::redo_hist($Z) ::wviewer::zoomstep($Z)

# ============================================================================
# FF* FU* FL* FS* -- the real viewer (display arm)
# ============================================================================
if {$::have_x && [winfo exists .drw]} {
  proc viewer_ready {top} {
    for {set i 0} {$i < 300} {incr i} {
      update
      if {[winfo exists $top.drw] && [winfo ismapped $top.drw]} { return 1 }
      after 20
    }
    return 0
  }
  set ::evt 0
  proc ev {seq args} {
    set ::evt [expr {$::evt + 1000}]
    eval [list event generate $::vdrw $seq -time $::evt] $args
    update
  }
  # Tk hands a generated key to the window that has the focus, whichever window it
  # is generated on (doc/claude/TEST_LESSONS.md): give the canvas the focus and wait
  # until Tk says it has it, as send_key of test_wave_grid does. Without it the key
  # of FF5 went nowhere in a regression run on a busy machine.
  proc key_focus {} {
    for {set i 0} {$i < 200} {incr i} {
      catch {focus -force $::vdrw}
      update
      if {[focus -displayof $::vdrw] eq $::vdrw} { return 1 }
      after 50
    }
    puts "  key_focus: the keyboard focus never settled on $::vdrw"
    return 0
  }
  # a CONFIRMED switch to the viewer's context
  proc ctx {} {
    for {set i 0} {$i < 100} {incr i} {
      catch {xschem new_schematic switch $::vdrw}
      if {[pcall {xschem get current_win_path}] eq $::vdrw} { return 1 }
      catch {update}
      after 20
    }
    puts "  ctx: the context never settled on $::vdrw"
    return 0
  }
  proc lay {} { dict get [wviewer::layout_for $::tok] graphs }
  proc nstrips {} { llength [lay] }
  # every strip's drawn window, {x1 x2 y1 y2} each, off the rects
  proc wins {} {
    ctx
    set o {}
    for {set i 0} {$i < [nstrips]} {incr i} {
      set row {}
      foreach t {x1 x2 y1 y2} { lappend row [xschem getprop rect 2 $i $t] }
      lappend o $row
    }
    return $o
  }
  # every strip's window AS THE MODEL HOLDS IT: a blank end is an automatic one
  proc model {} {
    lmap G [lay] { lmap k {x1 x2 y1 y2} { wviewer::dget $G $k {} } }
  }
  proc depth {} { wviewer::history_depth $::tok }
  # every strip automatic (`auto` 1) or on one fixed window, no undo point
  proc stage {{auto 1}} {
    set out {}
    foreach G [lay] {
      if {$auto} {
        foreach kk {x1 x2 y1 y2} { dict set G $kk {} }
      } else {
        foreach {kk vv} {x1 0 x2 1.0 y1 0.1 y2 2.6} { dict set G $kk $vv }
      }
      foreach {kk vv} {logx 0 logy 0} { dict set G $kk $vv }
      lappend out $G
    }
    wviewer::set_graphs $::tok $out
    wviewer::regenerate $::tok
    update
    ctx
  }
  # the plot box of strip gi in canvas pixels, by asking the engine
  proc box {gi} {
    ctx
    set b {}
    foreach v [lindex [wviewer::strip_bands_px $::vdrw] $gi] { lappend b [expr {int($v)}] }
    if {[llength $b] != 4} { return {} }
    lassign $b ux1 uy1 ux2 uy2
    set sx {}; set sy {}
    for {set y [expr {$uy1 + 4}]} {$y <= $uy2} {incr y 4} {
      for {set x [expr {$ux1 + 4}]} {$x <= $ux2} {incr x 4} {
        if {[xschem get graph_plotbox_at $gi $x $y]} { set sx $x; set sy $y; break }
      }
      if {$sx ne {}} break
    }
    if {$sx eq {}} { return {} }
    set x1 $sx
    while {$x1 > $ux1 - 5 && [xschem get graph_plotbox_at $gi [expr {$x1 - 1}] $sy]} { incr x1 -1 }
    set x2 $sx
    while {$x2 < $ux2 + 5 && [xschem get graph_plotbox_at $gi [expr {$x2 + 1}] $sy]} { incr x2 }
    set cx [expr {($x1 + $x2) / 2}]
    set y1 $sy
    while {$y1 > $uy1 - 5 && [xschem get graph_plotbox_at $gi $cx [expr {$y1 - 1}]]} { incr y1 -1 }
    set y2 $sy
    while {$y2 < $uy2 + 5 && [xschem get graph_plotbox_at $gi $cx [expr {$y2 + 1}]]} { incr y2 }
    return [list $x1 $y1 $x2 $y2 $ux1 $uy1 $ux2 $uy2]
  }
  # a pixel inside strip gi's plot box: a quarter in from the left, a quarter up
  proc inpix {gi} {
    lassign [box $gi] x1 y1 x2 y2
    return [list [expr {$x1 + int(($x2 - $x1) * 0.25)}] [expr {$y2 - int(($y2 - $y1) * 0.25)}]]
  }
  # a pixel in the Y numbers left of strip gi's plot box at height py, {} for none
  proc ymargin_x {gi py} {
    lassign [box $gi] x1 y1 x2 y2 ux1 uy1 ux2 uy2
    for {set x [expr {$x1 - 2}]} {$x > $ux1} {incr x -1} {
      if {[pcall {xschem get graph_axis_at $gi $x $py}] eq {y}} { return $x }
    }
    return {}
  }
  # a pixel in the X numbers under strip gi's plot box, at fraction f of its width
  proc xmargin {gi f} {
    lassign [box $gi] x1 y1 x2 y2 ux1 uy1 ux2 uy2
    set x [expr {$x1 + int(($x2 - $x1) * $f)}]
    for {set y [expr {$y2 + 2}]} {$y < $uy2 + 5} {incr y} {
      if {[pcall {xschem get graph_axis_at $gi $x $y}] eq {x}} { return [list $x $y] }
    }
    return {}
  }
  proc near {a b tol} {
    if {![string is double -strict $a] || ![string is double -strict $b]} { return 0 }
    return [expr {abs($a - $b) <= $tol}]
  }
  proc same_wins {a b} {
    if {[llength $a] != [llength $b] || ![llength $a]} { return 0 }
    foreach ra $a rb $b {
      if {[llength $ra] != [llength $rb]} { return 0 }
      foreach va $ra vb $rb {
        if {![string is double -strict $va] || ![string is double -strict $vb]} { return 0 }
        if {abs($va - $vb) > 1e-9 * (abs($va) + abs($vb)) + 1e-12} { return 0 }
      }
    }
    return 1
  }
  # the wheel: a Motion to the pixel first, then the chord
  proc wheel {mods dir px py} {
    set st [dict get {plain 0 shift 1 ctrl 4 cs 5} $mods]
    ev <Motion> -x $px -y $py
    ev [expr {$dir eq {up} ? {<ButtonPress-4>} : {<ButtonPress-5>}}] -x $px -y $py -state $st
    update
  }
  # a right-button box from (px,py), `dx` to the right and `dy` up
  proc b3box {px py {dx 200} {dy 80}} {
    ev <Motion> -x $px -y $py -state 0
    ev <ButtonPress-3> -x $px -y $py -state 0
    ev <B3-Motion> -x [expr {$px + $dx / 3}] -y [expr {$py - $dy / 3}] -state 1024
    ev <B3-Motion> -x [expr {$px + $dx}] -y [expr {$py - $dy}] -state 1024
    ev <ButtonRelease-3> -x [expr {$px + $dx}] -y [expr {$py - $dy}] -state 1024
    ctx
    return [wins]
  }
  # a left-button drag over the X numbers of strip gi, from fraction f0 to f1
  # of the plot box; NOMARGIN when the engine names no X-number pixel there
  proc b1xdrag {gi f0 f1} {
    lassign [xmargin $gi $f0] xa ya
    lassign [xmargin $gi $f1] xb yb
    if {$xa eq {} || $xb eq {}} { return NOMARGIN }
    ev <Motion> -x $xa -y $ya -state 0
    ev <ButtonPress-1> -x $xa -y $ya -state 0
    if {$xb != $xa} {
      ev <B1-Motion> -x [expr {($xa + $xb) / 2}] -y $ya -state 256
      ev <B1-Motion> -x $xb -y $ya -state 256
    }
    ev <ButtonRelease-1> -x $xb -y $ya -state 256
    ctx
    return [wins]
  }
  # a right-button drag over the Y numbers of strip gi, `dy` pixels up from the
  # lower quarter; NOMARGIN when the engine names no Y-number pixel there
  proc b3ydrag {gi {dy 60}} {
    lassign [inpix $gi] px py
    set mx [ymargin_x $gi $py]
    if {$mx eq {}} { return NOMARGIN }
    ev <Motion> -x $mx -y $py -state 0
    ev <ButtonPress-3> -x $mx -y $py -state 0
    ev <B3-Motion> -x $mx -y [expr {$py - $dy / 2}] -state 1024
    ev <B3-Motion> -x $mx -y [expr {$py - $dy}] -state 1024
    ev <ButtonRelease-3> -x $mx -y [expr {$py - $dy}] -state 1024
    ctx
    return [wins]
  }
  proc u {} { set r [pcall {wviewer::undo $::tok}]; update; ctx; return $r }
  proc U {} { set r [pcall {wviewer::redo $::tok}]; update; ctx; return $r }
  # a rebuild that carries the view on screen, as a resize or the grid toggle
  # makes one: a window the engine moved stays, an automatic axis is fitted
  proc carry {} {
    set v [wviewer::view_take $::tok]
    wviewer::regenerate $::tok [wviewer::view_keep $::tok $v]
    update
    ctx
  }

  set ::f_bg {}
  set f_oldbg [interp bgerror {}]
  interp bgerror {} [list apply {{msg opts} { lappend ::f_bg $msg }}]

  # ---- the viewer of an ASE-L session ---------------------------------------
  set st [ase::state_load $statefile]
  dict set st rundir [file join $scratch run]
  set sstate [file join $scratch session.state]
  ase::state_save $sstate $st
  set tok [ase::session_key sky130_tests test_nfet_final ngspice_state1]
  ase::session_open $tok $sstate
  set opened [pcall {wviewer::open $tok}]
  set ::vtop [wviewer::window_for $tok]
  set ::vdrw $::vtop.drw
  check "FV0 the viewer of the session opens and its canvas is mapped" \
    [list $opened [viewer_ready $::vtop]] {1 1}
  ctx

  # ---- the result FILE: a run writes it again and the viewer loads it --------
  set ::frawf [file join $scratch run f1922run.raw]
  file mkdir [file dirname $::frawf]
  set ::frun 0
  proc fsame {} {
    set rec [pcall {wviewer::attach_record $::tok}]
    if {[catch {dict get $rec same} s]} { return "NO RECORD OF THE ATTACH: $rec" }
    return $s
  }
  # one run: a dc sweep 0..top in 11 points, every signal gain * (sweep + 1),
  # so X fits to 0..top and Y to gain..gain*(top+1). New data to the viewer on
  # a machine of any speed: every run's file is given a time of its own.
  # Answers {attach_raw's answer, that attach's own verdict "the same data"}.
  proc wrrun {top {gain 1.0}} {
    incr ::frun
    set n 11
    set b "Title: f1922 run $::frun\nDate: Sat Dec  5 12:00:00 2026\nPlotname: DC transfer characteristic\nFlags: real\n"
    append b "No. Variables: 4\nNo. Points: $n\nVariables:\n\t0\tv-sweep\tvoltage\n\t1\ta1\tvoltage\n\t2\ta2\tvoltage\n\t3\tb1\tvoltage\nValues:\n"
    for {set i 0} {$i < $n} {incr i} {
      set x [expr {$i * $top / ($n - 1.0)}]
      set v [expr {$gain * ($x + 1.0)}]
      append b "$i\t$x\n\t$v\n\t$v\n\t$v\n\n"
    }
    set f [open $::frawf w]; puts -nonewline $f $b; close $f
    file mtime $::frawf [expr {1700000000 + 100 * $::frun}]
  }
  proc realrun {top {gain 1.0}} {
    wrrun $top $gain
    set r [pcall {wviewer::attach_raw $::tok $::frawf dc}]
    update
    ctx
    return [list $r [fsame]]
  }
  # a run whose plot KEEPS every waveform on the data it shows (the keep of a
  # finished run under Replace, `every` 0, and of the key that draws the
  # result beside what is shown, `every` 1), as those doors make it: the keep,
  # the load, the settle. Answers how many traces are kept afterwards.
  proc keeprun {top gain every} {
    wrrun $top $gain
    pcall {wviewer::hold_manual $::tok $::frawf dc {} $every}
    pcall {wviewer::attach_raw $::tok $::frawf dc}
    pcall {wviewer::hold_settle $::tok}
    update
    ctx
    return [pcall {wviewer::held_traces $::tok}]
  }
  # the kept waveforms back on the result in view, then the next run (what
  # Ctrl-R does): the release, the load, the settle. Answers how many traces
  # are kept afterwards.
  proc releaserun {top gain} {
    pcall {wviewer::hold_release $::tok}
    realrun $top $gain
    pcall {wviewer::hold_settle $::tok}
    update
    ctx
    return [pcall {wviewer::held_traces $::tok}]
  }
  # 1 when every end of the windows `w` (a `wins` answer) is a finite number
  proc finite_all {w} {
    if {![llength $w]} { return 0 }
    foreach row $w {
      foreach v $row {
        if {![string is double -strict $v] || [string match -nocase *inf* $v] || [string match -nocase *nan* $v]} { return 0 }
      }
    }
    return 1
  }
  # the whole wave of a run, as every strip shows it when fitted
  proc fitwin {top gain} { list 0 $top $gain [expr {$gain * ($top + 1.0)}] }
  proc allfit {top gain} { lrepeat [nstrips] [fitwin $top $gain] }
  proc allauto {} { lrepeat [nstrips] {{} {} {} {}} }
  # two strips a1 and a2 on run (1, 1), both automatic, no history, no burst
  proc fresh {} {
    set r [realrun 1.0 1.0]
    wviewer::set_graphs $::tok {}
    wviewer::regenerate $::tok
    wviewer::set_plot_mode single $::tok
    wviewer::plot_signals $::tok {a1}
    wviewer::add_graph $::tok
    wviewer::set_target_strip 1 $::tok
    wviewer::plot_signals $::tok {a2}
    update
    stage 1
    wviewer::clear_history $::tok
    rest
    return $r
  }
  # the lines the viewer hands the action log
  set ::f_log {}
  proc f_logspy {cmd args} { lappend ::f_log [lindex $cmd 1] }
  trace add execution wviewer::log_action enter f_logspy
  # what the viewer says (wviewer::echo: the CIW pane)
  set ::f_said {}
  proc f_sayspy {cmd args} { lappend ::f_said [lindex $cmd 1] }
  trace add execution wviewer::echo enter f_sayspy
  # only the lines of this stage's steps: the zooms, Fit, u and U
  proc zlines {} {
    lmap l $::f_log { expr {[lindex $l 0] in {wviewer::zoom_to wviewer::fit wviewer::undo wviewer::redo wviewer::zoom_step} ? $l : [continue]} }
  }

  set r0 [fresh]
  check "FV1 fixture: two strips on a result file a run wrote (sweep 0 to 1, signals 1 to 2), read as new data, both automatic and both showing the whole wave" \
    [list $r0 [nstrips] [model] [same_wins [wins] [allfit 1.0 1.0]]] [list {1 0} 2 [allauto] 1]

  # ==========================================================================
  # FF -- after Fit the axes are automatic
  # ==========================================================================
  # Fit over what the viewer's own zooms and a range set by hand left in the
  # model: one X step of the wheel (X numbers on both strips) and a Y range on
  # strip 1
  fresh
  lassign [inpix 1] px py
  wheel cs up $px $py
  pcall {wviewer::apply_range $tok 1 {} {} 1.2 1.6}
  update
  set m0 [model]
  check_true "FF0 fixture: before Fit the model holds an X range on both strips and a Y range on strip 1, and no strip shows the whole wave" \
    [expr {[lindex $m0 0 0] ne {} && [lindex $m0 1 0] ne {} && [lrange [lindex $m0 1] 2 3] eq {1.2 1.6}
           && ![same_wins [wins] [allfit 1.0 1.0]]}]
  set r [pcall {wviewer::fit $tok}]
  update
  check "FF1 View > Fit: every strip shows the whole wave (X 0 to 1, Y 1 to 2), and the model holds NO number: both axes of both strips are automatic, the Y set by hand included" \
    [list $r [same_wins [wins] [allfit 1.0 1.0]] [model]] [list 1 1 [allauto]]
  set r [realrun 1.0 2.0]
  check "FF2 the next run after Fit, signals twice as high (2 to 4): read as new data, and every strip shows the whole of the new wave by itself" \
    [list $r [same_wins [wins] [allfit 1.0 2.0]] [model]] [list {1 0} 1 [allauto]]
  check_true "FF2 ...teeth: the windows Fit had fitted (Y 1 to 2) do not hold the new wave, so a fit read back into the model would show two empty strips" \
    [expr {[lindex [fitwin 1.0 1.0] 3] <= [lindex [fitwin 1.0 2.0] 2]}]
  pcall {wviewer::fit $tok}
  set r [realrun 1.0 0.5]
  check "FF3 Fit again, then a run with signals half as high (0.5 to 1): every strip shows the whole of it" \
    [list $r [same_wins [wins] [allfit 1.0 0.5]]] {{1 0} 1}
  pcall {wviewer::fit $tok}
  set r [realrun 2.0 1.0]
  check "FF4 Fit again, then a run with a sweep twice as long (0 to 2, signals 1 to 3): X and Y of every strip follow" \
    [list $r [same_wins [wins] [allfit 2.0 1.0]]] {{1 0} 1}

  # the `f` key is the same door
  fresh
  lassign [inpix 0] px py
  wheel cs up $px $py
  key_focus
  ev <Motion> -x $px -y $py -state 0
  ev <KeyPress-f> -x $px -y $py
  ev <KeyRelease-f> -x $px -y $py
  check "FF5 the f key over a strip, after one X step of the wheel: the whole wave again and no number in the model" \
    [list [same_wins [wins] [allfit 1.0 1.0]] [model]] [list 1 [allauto]]

  # a zoom step straight after Fit is measured against the fit
  fresh
  lassign [inpix 1] px py
  wheel cs up $px $py
  pcall {wviewer::fit $tok}
  rest
  wheel cs up $px $py
  set w [wins]
  check_true "FF6 one X step of the wheel straight after Fit: X is 0.8 of the whole sweep on both strips, Y still shows 1 to 2, and the model holds that X and no Y" \
    [expr {[near [expr {[lindex $w 0 1] - [lindex $w 0 0]}] 0.8 1e-9] && [near [expr {[lindex $w 1 1] - [lindex $w 1 0]}] 0.8 1e-9]
           && [lrange [lindex $w 0] 2 3] eq {1 2} && [lrange [lindex $w 1] 2 3] eq {1 2}
           && [lmap r_ [model] { lrange $r_ 2 3 }] eq {{{} {}} {{} {}}}
           && [lindex [model] 0 0] ne {}}]
  carry
  check "FF6 ...and a rebuild that carries the view (a resize) leaves those windows as they are" \
    [same_wins [wins] $w] 1
  # the engine's zoom after Fit is measured against the fit too
  fresh
  lassign [inpix 1] px py
  wheel cs up $px $py
  pcall {wviewer::fit $tok}
  set wb [b3box $px $py]
  carry
  check_true "FF7 a right-button box straight after Fit, then a rebuild that carries the view: the box's windows stay (the fit is what the box is measured against)" \
    [expr {![same_wins $wb [allfit 1.0 1.0]] && [same_wins [wins] $wb]}]
  pcall {wviewer::fit $tok}
  carry
  check "FF8 Fit after that box, then a rebuild that carries the view: the whole wave stays, the box does not come back" \
    [same_wins [wins] [allfit 1.0 1.0]] 1

  # a session saved after Fit, closed and restored
  fresh
  lassign [inpix 1] px py
  wheel cs up $px $py
  pcall {wviewer::apply_range $tok 1 {} {} 1.2 1.6}
  pcall {wviewer::fit $tok}
  update
  set snap [pcall {wviewer::snapshot $tok {}}]
  check "FF9 a session saved after Fit holds no range for either strip" \
    [lmap G [wviewer::dget $snap graphs {}] { lmap k {x1 x2 y1 y2} { wviewer::dget $G $k {} } }] [allauto]
  catch {wviewer::close $tok}
  update
  set r [pcall {wviewer::restore $tok $snap $::frawf dc}]
  update
  set ::vtop [wviewer::window_for $tok]
  set ::vdrw $::vtop.drw
  set rdy [viewer_ready $::vtop]
  ctx
  check "FF10 ...closed and restored on the same result: two strips, each showing the whole wave, both automatic" \
    [list $r $rdy [nstrips] [same_wins [wins] [allfit 1.0 1.0]] [model]] [list 1 1 2 1 [allauto]]
  set r [realrun 1.0 2.0]
  check "FF11 ...and the next run in the restored window, signals twice as high: every strip shows the whole of it" \
    [list [lindex $r 0] [same_wins [wins] [allfit 1.0 2.0]]] {1 1}

  # ==========================================================================
  # FU -- the box, the drags over the axis numbers and Fit are undo steps
  # ==========================================================================
  # one plot before each zoom, as a Direct Plot makes one: the edit that `u`
  # used to take back in the zoom's place
  proc primed {} {
    fresh
    set was [wviewer::plot_undo_open $::tok]
    wviewer::set_target_strip 1 $::tok
    wviewer::plot_signals $::tok {b1}
    wviewer::plot_undo_close $::tok $was
    update
    ctx
    rest
  }
  proc ntraces {} { lmap G [lay] { llength [dict get $G traces] } }

  primed
  check "FU0 fixture: a plot before the zoom is one undo point (strip 1 holds two traces), both strips automatic and fitted" \
    [list [depth] [ntraces] [model] [same_wins [wins] [allfit 1.0 1.0]]] [list {1 0} {1 2} [allauto] 1]
  set w0 [wins]
  lassign [inpix 1] px py
  set ::f_log {}
  set wb [b3box $px $py]
  check_true "FU1 a right-button box in strip 1: X moved on both strips and Y on strip 1 alone, the model untouched" \
    [expr {[lindex $wb 0 0] > 0 && [lindex $wb 0 1] < 1 && [lrange [lindex $wb 0] 0 1] eq [lrange [lindex $wb 1] 0 1]
           && [lrange [lindex $wb 0] 2 3] eq {1 2} && [lindex $wb 1 2] > 1 && [lindex $wb 1 3] < 2 && [model] eq [allauto]}]
  check "FU1 ...it is ONE undo step" [depth] {2 0}
  check "FU1 ...and ONE line of the log: wviewer::zoom_to with the windows the box ended on, X of both strips and Y of strip 1, as the strips read them" \
    [zlines] [list [list wviewer::zoom_to $tok \
      [list 0 [list x1 [lindex $wb 0 0] x2 [lindex $wb 0 1]] \
            1 [list x1 [lindex $wb 1 0] x2 [lindex $wb 1 1] y1 [lindex $wb 1 2] y2 [lindex $wb 1 3]]]]]
  set r [u]
  check "FU2 u after the box takes back THE BOX: the windows before it, and the plot before it stays (strip 1 still holds two traces)" \
    [list $r [same_wins [wins] $w0] [ntraces] [depth]] {1 1 {1 2} {1 1}}
  check "FU2 ...and both strips are automatic again" [model] [allauto]
  set r [realrun 1.0 2.0]
  check "FU3 ...the next run then, signals twice as high: every strip shows the whole of it (an automatic axis came back as automatic)" \
    [list [lindex $r 0] [same_wins [wins] [allfit 1.0 2.0]]] {1 1}

  primed
  lassign [inpix 1] px py
  set wb [b3box $px $py]
  u
  set r [U]
  check "FU4 u then U after a box: the box's windows again, and the step is back on the undo side" \
    [list $r [same_wins [wins] $wb] [depth] [model]] [list 1 1 {2 0} [allauto]]
  carry
  check "FU4 ...and they are still known as zoomed: a rebuild that carries the view keeps them" \
    [same_wins [wins] $wb] 1
  set r [u]
  set r2 [u]
  check "FU5 u, u: the box goes, then the plot before it (strip 1 back to one trace); nothing more to undo" \
    [list $r $r2 [ntraces] [depth] [same_wins [wins] [allfit 1.0 1.0]]] {1 1 {1 1} {0 2} 1}

  # ---- a left-button drag over the X numbers --------------------------------
  primed
  set w0 [wins]
  set ::f_log {}
  set wd [b1xdrag 1 0.25 0.75]
  if {$wd eq {NOMARGIN}} {
    puts "skip: FU6 FU7 -- the engine names no X-number pixel under strip 1's plot box; the left-button drag over the X numbers cannot be driven"
  } else {
    check_true "FU6 a left-button drag over the X numbers of strip 1, a quarter to three quarters: X of both strips is about the middle half of the sweep, Y as it was" \
      [expr {[near [lindex $wd 1 0] 0.25 0.02] && [near [lindex $wd 1 1] 0.75 0.02]
             && [lrange [lindex $wd 0] 0 1] eq [lrange [lindex $wd 1] 0 1]
             && [lrange [lindex $wd 0] 2 3] eq {1 2} && [lrange [lindex $wd 1] 2 3] eq {1 2}}]
    check "FU6 ...ONE undo step and ONE line, the X windows of both strips" \
      [list [depth] [zlines]] [list {2 0} [list [list wviewer::zoom_to $tok \
        [list 0 [list x1 [lindex $wd 0 0] x2 [lindex $wd 0 1]] 1 [list x1 [lindex $wd 1 0] x2 [lindex $wd 1 1]]]]]]
    set r [u]
    check "FU7 u after the drag takes back the drag: the windows before it, the plot stays, both strips automatic" \
      [list $r [same_wins [wins] $w0] [ntraces] [depth] [model]] [list 1 1 {1 2} {1 1} [allauto]]
    set r [U]
    check "FU7 ...U gives the drag's windows again" [list $r [same_wins [wins] $wd] [depth]] {1 1 {2 0}}
  }

  # ---- a right-button drag over the Y numbers -------------------------------
  primed
  set w0 [wins]
  set ::f_log {}
  set wy [b3ydrag 1]
  if {$wy eq {NOMARGIN}} {
    puts "skip: FU8 FU9 -- the engine names no Y-number pixel left of strip 1's plot box; the right-button drag over the Y numbers cannot be driven"
  } else {
    check_true "FU8 a right-button drag over the Y numbers of strip 1: Y of strip 1 moved, its X and all of strip 0 as they were" \
      [expr {[lrange [lindex $wy 1] 2 3] ne {1 2} && [lrange [lindex $wy 1] 0 1] eq {0 1} && [lindex $wy 0] eq [lindex $w0 0]}]
    check "FU8 ...ONE undo step and ONE line, the Y window of strip 1 and nothing else" \
      [list [depth] [zlines]] [list {2 0} [list [list wviewer::zoom_to $tok \
        [list 1 [list y1 [lindex $wy 1 2] y2 [lindex $wy 1 3]]]]]]
    set r [u]
    check "FU9 u after it takes back that drag: the windows before it, the plot stays, both strips automatic" \
      [list $r [same_wins [wins] $w0] [ntraces] [depth] [model]] [list 1 1 {1 2} {1 1} [allauto]]
    set r [U]
    check "FU9 ...U gives the drag's window again" [list $r [same_wins [wins] $wy] [depth]] {1 1 {2 0}}
  }

  # ---- Fit -------------------------------------------------------------------
  primed
  lassign [inpix 1] px py
  set wb [b3box $px $py]
  set d0 [depth]
  set ::f_log {}
  pcall {wviewer::fit $tok}
  update
  check "FU10 Fit after a box: the whole wave, ONE undo step more and ONE line, wviewer::fit with the token" \
    [list [same_wins [wins] [allfit 1.0 1.0]] $d0 [depth] [zlines]] [list 1 {2 0} {3 0} [list [list wviewer::fit $tok]]]
  set r [u]
  check "FU11 u after Fit takes back the Fit: the box's windows again, the plot stays" \
    [list $r [same_wins [wins] $wb] [ntraces] [depth]] {1 1 {1 2} {2 1}}
  carry
  check "FU11 ...and the box is still known as a zoom: a rebuild that carries the view keeps it" \
    [same_wins [wins] $wb] 1
  set r [U]
  check "FU12 U gives the Fit again: the whole wave, both strips automatic" \
    [list $r [same_wins [wins] [allfit 1.0 1.0]] [model] [depth]] [list 1 1 [allauto] {3 0}]

  # Fit ends a burst of wheel steps, as the engine's zooms do (row FD5)
  primed
  lassign [inpix 1] px py
  wheel cs up $px $py
  tick 40
  set b0 [pcall {wviewer::zoom_burst $tok}]
  pcall {wviewer::fit $tok}
  update
  check "FU12b a wheel step, then Fit inside the gap of its burst: before the Fit the next wheel step would join, after it the next one is a step of its own" \
    [list $b0 [pcall {wviewer::zoom_burst $tok}] [depth]] {join new {3 0}}

  # Fit over ranges the model holds
  primed
  pcall {wviewer::apply_range $tok 1 0.2 0.6 1.2 1.6}
  update
  wviewer::clear_history $tok
  set m0 [model]
  set w0 [wins]
  pcall {wviewer::fit $tok}
  update
  check "FU13 Fit over a range set by hand on strip 1 (X 0.2 to 0.6, Y 1.2 to 1.6): one step, the whole wave, no number in the model" \
    [list [lindex $m0 1] [depth] [same_wins [wins] [allfit 1.0 1.0]] [model]] [list {0.2 0.6 1.2 1.6} {1 0} 1 [allauto]]
  set r [u]
  check "FU14 u after that Fit: the range set by hand is back, in the model and on screen" \
    [list $r [model] [same_wins [wins] $w0]] [list 1 $m0 1]
  # the same windows, but a fixed range becomes an automatic one: still a step
  primed
  pcall {wviewer::apply_range $tok 1 0 1 1 2}
  update
  wviewer::clear_history $tok
  set ::f_log {}
  pcall {wviewer::fit $tok}
  update
  check "FU15 Fit over a range set by hand that IS the whole wave: no window moves, but the range becomes automatic, so it is a step and a line" \
    [list [depth] [zlines] [model]] [list {1 0} [list [list wviewer::fit $tok]] [allauto]]

  # ---- what is no step -------------------------------------------------------
  primed
  lassign [inpix 1] px py
  b3box $px $py
  u
  # now one step waits to be redone
  set d0 [depth]
  set ::f_log {}
  pcall {wviewer::fit $tok}
  update
  check "FU16 Fit when every strip is automatic and shows the whole wave already: no step, no line, and what waits to be redone still waits" \
    [list $d0 [depth] [zlines]] {{1 1} {1 1} {}}
  # Fit while the viewer's context cannot be had: the write bracket refuses
  # with an error, as it always did, and the point Fit took goes back
  rename wviewer::switch_ctx wviewer::__f_switch_ctx
  proc wviewer::switch_ctx {token} { return 0 }
  set r [pcall {wviewer::fit $tok}]
  rename wviewer::switch_ctx {}
  rename wviewer::__f_switch_ctx wviewer::switch_ctx
  ctx
  check "FU16b Fit while the viewer's context cannot be had (the switch is refused): the bracket's error, no undo point left behind, what waits to be redone still waits, no line" \
    [list [string match ERR:* $r] [depth] [zlines]] {1 {1 1} {}}
  # a right click (no travel): the menu is the viewer's, a recorder stands in
  rename wviewer::ctx_menu_post wviewer::__f_ctx_menu_post
  set ::f_menu 0
  proc wviewer::ctx_menu_post {args} { incr ::f_menu; return 1 }
  ev <Motion> -x $px -y $py -state 0
  ev <ButtonPress-3> -x $px -y $py -state 0
  ev <ButtonRelease-3> -x $px -y $py -state 1024
  check "FU17 a right click with no travel: the menu is asked for, no window moved, no step, no line, the redo side as it was" \
    [list $::f_menu [same_wins [wins] [allfit 1.0 1.0]] [depth] [zlines]] {1 1 {1 1} {}}
  # a box dragged out and back to where it began
  ev <ButtonPress-3> -x $px -y $py -state 0
  ev <B3-Motion> -x [expr {$px + 120}] -y [expr {$py - 50}] -state 1024
  ev <B3-Motion> -x $px -y $py -state 1024
  ev <ButtonRelease-3> -x $px -y $py -state 1024
  check "FU18 a box dragged out and let go where it began: no window moved, no step, no line" \
    [list [same_wins [wins] [allfit 1.0 1.0]] [depth] [zlines]] {1 {1 1} {}}
  rename wviewer::ctx_menu_post {}
  rename wviewer::__f_ctx_menu_post wviewer::ctx_menu_post
  # a box given up with Escape: whatever the engine makes of the release, a
  # step is taken exactly when a window moved
  set w0 [wins]
  set d0 [depth]
  key_focus
  ev <ButtonPress-3> -x $px -y $py -state 0
  ev <B3-Motion> -x [expr {$px + 120}] -y [expr {$py - 50}] -state 1024
  ev <KeyPress-Escape> -x [expr {$px + 120}] -y [expr {$py - 50}] -state 1024
  ev <KeyRelease-Escape> -x [expr {$px + 120}] -y [expr {$py - 50}] -state 1024
  ev <ButtonRelease-3> -x [expr {$px + 120}] -y [expr {$py - 50}] -state 1024
  ctx
  set moved [expr {![same_wins [wins] $w0]}]
  check "FU19 a box given up with Escape before the button comes up (windows moved: $moved): a step and a line exactly when a window moved" \
    [list [expr {[depth] ne $d0}] [llength [zlines]]] [list $moved $moved]
  # a press and a release on the X numbers with no travel
  primed
  set d0 [depth]
  set ::f_log {}
  set wc [b1xdrag 1 0.5 0.5]
  if {$wc eq {NOMARGIN}} {
    puts "skip: FU20 -- the engine names no X-number pixel under strip 1's plot box"
  } else {
    check "FU20 a click on the X numbers (no travel): no window moved, no step, no line" \
      [list [same_wins $wc [allfit 1.0 1.0]] [depth] [zlines]] [list 1 $d0 {}]
  }
  # the pans stay out
  set ::f_log {}
  lassign [inpix 1] px py
  wheel plain up $px $py
  wheel shift up $px $py
  ## issue 2207 turned this row: it held "and no line". The pans are still no
  ## step and write no line of a zoom; since that issue each writes ONE line
  ## of its own (`wviewer::apply_range ... pan`, `wviewer::pan_x`)
  check_true "FU21 control, the user's choice: the two wheel pans move the windows, are no step and write no zoom's line; each writes its own one line (issue 2207)" \
    [expr {![same_wins [wins] [allfit 1.0 1.0]] && [depth] eq $d0 && [zlines] eq {}
           && [lmap l $::f_log {lindex $l 0}] eq {wviewer::apply_range wviewer::pan_x}}]
  set r [u]
  check "FU21 ...and u after the pans does what it did: it takes back the edit before them, the plot (strip 1 back to one trace)" \
    [list $d0 $r [ntraces] [depth]] {{1 0} 1 {1 1} {0 1}}

  # ---- a mix, on two strips -------------------------------------------------
  primed
  set s0 [list [wins] [model]]
  lassign [inpix 0] px0 py0
  lassign [inpix 1] px1 py1
  rest
  wheel cs up $px1 $py1
  set s1 [list [wins] [model]]
  # the box inside the gap of the wheel's burst: it is its own step all the same
  tick 40
  b3box $px0 $py0 120 40
  set s2 [list [wins] [model]]
  tick 40
  wheel cs up $px1 $py1
  set s3 [list [wins] [model]]
  rest
  set wd [b1xdrag 0 0.3 0.6]
  set s4 [list [wins] [model]]
  pcall {wviewer::fit $tok}
  update
  ctx
  set s5 [list [wins] [model]]
  check "FU22 a wheel step, a box on strip 0 inside the gap of the wheel's burst, a wheel step inside the gap of that, a drag over strip 0's X numbers, Fit: five steps after the plot (the box ends the burst)" \
    [depth] {6 0}
  proc same_state {a b} { expr {[same_wins [lindex $a 0] [lindex $b 0]] && [lindex $a 1] eq [lindex $b 1]} }
  set back {}
  foreach s [list $s4 $s3 $s2 $s1 $s0] { u; lappend back [same_state [list [wins] [model]] $s] }
  check "FU23 five u walk them back one at a time: after each, the windows and the model are the ones that stood before that step" \
    [list $back [depth] [ntraces]] {{1 1 1 1 1} {1 5} {1 2}}
  set fwd {}
  foreach s [list $s1 $s2 $s3 $s4 $s5] { U; lappend fwd [same_state [list [wins] [model]] $s] }
  check "FU24 five U give them again one at a time" [list $fwd [depth]] {{1 1 1 1 1} {6 0}}
  u
  u
  U
  rest
  set wb [b3box $px1 $py1 100 40]
  check "FU25 u, u, U, then a new box: the step that still waited to be redone is gone, the box is the newest step" \
    [depth] {6 0}
  set r [U]
  check "FU25 ...U answers nothing and moves nothing" [list $r [same_wins [wins] $wb]] {{} 1}
  u
  check "FU25 ...u takes back that box alone: the windows after the drag" [same_wins [wins] [lindex $s4 0]] 1

  # a box over an earlier box: u gives the earlier one, not the fit
  primed
  lassign [inpix 1] px py
  set wb1 [b3box $px $py 300 120]
  lassign [inpix 1] px py
  set wb2 [b3box $px $py 80 30]
  u
  check_true "FU26 a box inside an earlier box, u: the earlier box's windows, not the whole wave" \
    [expr {![same_wins $wb1 $wb2] && [same_wins [wins] $wb1]}]

  # ---- the point of a zoom holds the live view state (the close pass) --------
  # A trace made bold by a click lives on the rect alone until something folds
  # it into the model (wviewer::capture_live_view_state). The point a box and a
  # Fit take folds first, as every undo point does, so u gives the bold trace
  # back with the windows.
  proc boldnow {} { list [pcall {xschem getprop rect 2 1 hilight_wave}] [wviewer::dget [lindex [lay] 1] hilight_wave {}] }
  fresh
  pcall {wviewer::with_edit $tok { xschem setprop rect 2 1 hilight_wave 0 }}
  pcall {wviewer::in_ctx $tok {xschem redraw}}
  ctx
  set bold0 [boldnow]
  lassign [inpix 1] px py
  b3box $px $py
  set d1 [depth]
  set r [u]
  check "FU27 a trace made bold in strip 1 (teeth: the rect holds it, the model does not yet), a right-button box, u: the box is taken back and the trace is STILL BOLD" \
    [list $bold0 $d1 $r [same_wins [wins] [allfit 1.0 1.0]] [pcall {xschem getprop rect 2 1 hilight_wave}]] [list {0 {}} {1 0} 1 1 0]
  fresh
  pcall {wviewer::apply_range $tok 1 {} {} 1.2 1.6}
  update
  wviewer::clear_history $tok
  pcall {wviewer::with_edit $tok { xschem setprop rect 2 1 hilight_wave 0 }}
  pcall {wviewer::in_ctx $tok {xschem redraw}}
  ctx
  set bold0 [boldnow]
  pcall {wviewer::fit $tok}
  update
  set d1 [depth]
  set r [u]
  check "FU28 the same over a Y range set by hand, then Fit, u: the range is back and the trace is STILL BOLD" \
    [list $bold0 $d1 $r [lrange [lindex [wins] 1] 2 3] [pcall {xschem getprop rect 2 1 hilight_wave}]] [list {0 {}} {1 0} 1 {1.2 1.6} 0]

  # ---- only an armed drag over the axis numbers is handed over unlogged ------
  # wviewer::strip_drag_release keeps the engine's own line out of the log for
  # the drag it makes a step of, and for that drag alone (it asks the engine,
  # wviewer::axis_grabbed): every other left-button release goes to the engine
  # as it always did, with whatever the engine logs for it.
  set ::f_unl {}
  proc f_unlspy {cmd args} { lappend ::f_unl [lindex $cmd 1] }
  trace add execution wviewer::unlogged enter f_unlspy
  fresh
  lassign [inpix 1] px py
  set ::f_unl {}
  ev <Motion> -x $px -y $py -state 0
  ev <ButtonPress-1> -x $px -y $py -state 0
  ev <ButtonRelease-1> -x $px -y $py -state 256
  ctx
  set body $::f_unl
  set ::f_unl {}
  set wd [b1xdrag 1 0.25 0.75]
  if {$wd eq {NOMARGIN}} {
    puts "skip: FU29 -- the engine names no X-number pixel under strip 1's plot box; the left-button drag over the X numbers cannot be driven"
  } else {
    check "FU29 a left click inside the plot is handed to the engine as it is (nothing runs unlogged); a left drag over the X numbers is handed over unlogged, once" \
      [list $body [llength $::f_unl] [string match {xschem callback *} [lindex $::f_unl 0]]] {{} 1 1}
  }
  trace remove execution wviewer::unlogged enter f_unlspy

  # ---- boxes inside each other, until the axis has no figures left -----------
  # A rect keeps the figures of a window's end that the engine's dtoa() writes,
  # so after a few boxes inside each other the next one would
  # end on two ends that read the same number. That box is taken back.
  fresh
  set ::f_log {}
  set ::f_said {}
  set deep {}
  set wlast {}
  for {set i 0} {$i < 14} {incr i} {
    lassign [inpix 1] px py
    set d0 [depth]
    set w0 [wins]
    b3box $px $py 12 12
    set w [wins]
    if {[depth] eq $d0} { set deep [list $i [same_wins $w $w0]] ; break }
    set wlast $w
  }
  set flat 0
  foreach r_ [wins] { if {[lindex $r_ 0] == [lindex $r_ 1] || [lindex $r_ 2] == [lindex $r_ 3]} { set flat 1 } }
  set dsess [depth]
  set wsess [wins]
  set lsess [zlines]
  check_true "FU30 small boxes drawn inside each other: after some of them a box takes NO step (box [lindex $deep 0] here), the strips show what they showed before it, and no strip reads two equal ends" \
    [expr {[llength $deep] == 2 && [lindex $deep 0] >= 1 && [lindex $deep 1] == 1 && !$flat}]
  check "FU30 ...one line per box that was a step and none for the one that was not, and the user is told once why that box did nothing and how to zoom out" \
    [list [expr {[llength $lsess] == [lindex $dsess 0]}] [llength $::f_said] \
          [string match {*deeper than an axis can show*zoom out with u or View > Fit*} [lindex $::f_said 0]]] {1 1 1}
  fresh
  set rans {}
  foreach l $lsess { lappend rans [pcall {uplevel #0 $l}] ; update }
  ctx
  check "FU31 the lines of that session run again from the same start: every line is taken (1 each), and the replay ends on the same windows and the same undo depth as the session" \
    [list [lsort -unique $rans] [same_wins [wins] $wsess] [depth]] [list 1 1 $dsess]

  # ==========================================================================
  # FL -- the lines replay the session
  # ==========================================================================
  proc session {} {
    lassign [inpix 1] px py
    b3box $px $py 300 120
    b1xdrag 0 0.3 0.7
    u
    b3ydrag 1 40
    set ::s_ydrag [wins]
    pcall {wviewer::fit $::tok}
    update
    u
    lassign [inpix 0] px0 py0
    rest
    wheel cs up $px0 $py0
    set ::s_wheel [wins]
    rest
    b3box $px0 $py0 90 30
    ctx
  }
  fresh
  set ::f_log {}
  session
  set lines [zlines]
  set wrun [wins]
  set mrun [model]
  set drun [depth]
  set run_ydrag $::s_ydrag
  set run_wheel $::s_wheel
  check "FL1 a session: a box, a drag over the X numbers, u, a drag over the Y numbers, Fit, u, a wheel step, a box. Eight lines, one per step and per u, in order" \
    [lmap l $lines { lindex $l 0 }] \
    {wviewer::zoom_to wviewer::zoom_to wviewer::undo wviewer::zoom_to wviewer::fit wviewer::undo wviewer::zoom_step wviewer::zoom_to}
  check "FL1 ...and four undo points with one step to redo given up by the steps after it" $drun {4 0}
  fresh
  set rerr {}
  foreach l $lines { if {[catch {uplevel #0 $l} e]} { lappend rerr $e } ; update }
  ctx
  check "FL2 the lines run again from the same start: no error, the same windows, the same model, the same undo depth" \
    [list $rerr [same_wins [wins] $wrun] [expr {[model] eq $mrun}] [depth]] [list {} 1 1 $drun]
  set ::f_log {}
  u
  set wu1 [wins]
  u
  set wu2 [wins]
  check "FL3 two u after the replay: the last box goes (the windows the session showed after its wheel step), then the wheel step (the windows it showed after the drag over the Y numbers)" \
    [list [same_wins $wu1 $run_wheel] [same_wins $wu2 $run_ydrag] \
          [expr {![same_wins $run_wheel $wrun] && ![same_wins $run_ydrag $run_wheel]}]] {1 1 1}
  # the run itself, two u: the same two pictures
  fresh
  session
  u
  set ru1 [wins]
  u
  set ru2 [wins]
  check "FL3 ...the same two pictures as two u after the session itself" \
    [list [same_wins $ru1 $wu1] [same_wins $ru2 $wu2]] {1 1}

  # the command by hand
  fresh
  set ::f_log {}
  set r [pcall {wviewer::zoom_to $tok {0 {x1 0.25 x2 0.5} 1 {x1 0.25 x2 0.5 y1 1.3 y2 1.6}}}]
  update
  check "FL4 wviewer::zoom_to typed: answers 1, the strips show those windows, the model is untouched, one step, one line (itself)" \
    [list $r [same_wins [wins] {{0.25 0.5 1 2} {0.25 0.5 1.3 1.6}}] [model] [depth] [zlines]] \
    [list 1 1 [allauto] {1 0} [list [list wviewer::zoom_to $tok {0 {x1 0.25 x2 0.5} 1 {x1 0.25 x2 0.5 y1 1.3 y2 1.6}}]]]
  carry
  check "FL4 ...and the windows count as zoomed by the engine: a rebuild that carries the view keeps them" \
    [same_wins [wins] {{0.25 0.5 1 2} {0.25 0.5 1.3 1.6}}] 1
  set ::f_log {}
  set r [pcall {wviewer::zoom_to $tok {0 {x1 0.25 x2 0.5}}}]
  check "FL5 zoom_to to the window a strip shows already: 0, no step, no line" \
    [list $r [depth] [zlines]] {0 {1 0} {}}
  # (an end that is no number is refused in row FD8, where nothing can reach
  # the engine: a window with such an end must never be written to a rect)
  set r [list [pcall {wviewer::zoom_to $tok {2 {x1 0.1 x2 0.2}}}] [pcall {wviewer::zoom_to $tok {0 {x1 0.1}}}]]
  check "FL6 zoom_to with a strip the viewer does not have, and with one end of an axis: 0 each, nothing written, no step, no line" \
    [list $r [same_wins [wins] {{0.25 0.5 1 2} {0.25 0.5 1.3 1.6}}] [depth] [zlines]] {{0 0} 1 {1 0} {}}
  set r [u]
  check "FL7 u after the typed zoom: the whole wave, both strips automatic" \
    [list $r [same_wins [wins] [allfit 1.0 1.0]] [model]] [list 1 1 [allauto]]

  # ---- the close pass: what the typed command refuses, and what it says ------
  # (an end that is not finite is handed to the real doors in rows FX, where
  # the model and the rebuild are recorders: on a rect it stalls the engine)
  proc rtext {} { lmap t {x1 x2 y1 y2} { pcall {xschem getprop rect 2 0 $t} } }
  fresh
  set t0 [rtext]
  set w0 [wins]
  set ::f_log {}
  set typed {}
  foreach {tag tk w pat} {
    gone   T        {7 {x1 0.2 x2 0.4}}  {wviewer::zoom_to: strip '7' is not in this viewer (it has strips 0 to 1*name a strip that is on screen. Nothing was changed.}
    closed no/such/token {0 {x1 0.2 x2 0.4}} {wviewer::zoom_to: no waveform viewer window is open for 'no/such/token'*open that session's viewer and give the command again. Nothing was changed.}
    equal  T        {0 {x1 0.5 x2 5e-1}} {wviewer::zoom_to: strip 0: x1 and x2 are the same number*give two ends that differ. Nothing was changed.}
    text   T        {0 {x1 abc x2 0.5}}  {wviewer::zoom_to: strip 0: x1 'abc' is not a finite number; type a plain decimal number such as*Nothing was changed.}
    hex    T        {0 {x1 0x0 x2 0x1}}  {wviewer::zoom_to: strip 0: x1 '0x0' is not a finite number; type a plain decimal number such as*Nothing was changed.}
    blanks T        {0 {x1 { 0.25} x2 {0.75 }}} {wviewer::zoom_to: strip 0: x1 ' 0.25' is not a finite number; type a plain decimal number such as*Nothing was changed.}
    hexstrip T      {0x1 {x1 0.2 x2 0.4}} {wviewer::zoom_to: strip '0x1' is not written as a strip number (it has strips 0 to 1); write the number in plain decimal digits*Nothing was changed.}
  } {
    if {$tk eq {T}} { set tk $tok }
    set ::f_said {}
    set r [pcall {wviewer::zoom_to $tk $w}]
    update
    ctx
    lappend typed $tag [list $r [llength $::f_said] [string match $pat [lindex $::f_said 0]]]
  }
  check "FL10 wviewer::zoom_to typed with a strip that is gone, the token of a closed window, two equal ends, text where a number belongs, a hex spelling, blanks around a number and a strip number spelled 0x1 (strip 1 to Tcl, strip 0 to the engine): 0 each, and ONE sentence each that names what is wrong and what to type" \
    $typed {gone {0 1 1} closed {0 1 1} equal {0 1 1} text {0 1 1} hex {0 1 1} blanks {0 1 1} hexstrip {0 1 1}}
  check "FL10 ...and NOTHING WAS WRITTEN OR STEPPED: strip 0's rect holds the text it held (not 0x0, not a blank), every strip shows what it showed, no undo point, no line" \
    [list [expr {[rtext] eq $t0}] [same_wins [wins] $w0] [depth] [zlines]] {1 1 {0 0} {}}
  # two ends typed the larger first
  set ::f_said {}
  set ::f_log {}
  set r [pcall {wviewer::zoom_to $tok {0 {x1 0.8 x2 0.2}}}]
  update
  check "FL11 wviewer::zoom_to typed the larger end first ({x1 0.8 x2 0.2}): taken as a box drawn from right to left is. Strip 0 shows 0.2 to 0.8, one step, the line holds the ends in order, and nothing is said" \
    [list $r [lrange [lindex [wins] 0] 0 1] [depth] [zlines] $::f_said] \
    [list 1 {0.2 0.8} {1 0} [list [list wviewer::zoom_to $tok {0 {x1 0.2 x2 0.8}}]] {}]
  set r [u]
  check "FL11 ...u takes it back: the whole wave" [list $r [same_wins [wins] [allfit 1.0 1.0]]] {1 1}

  # ==========================================================================
  # FX -- a value that is not a finite number reaches no graph
  # ==========================================================================
  # Graph > Axes... and wviewer::apply_range took any text Tcl reads as a
  # number: `inf` and `1e400` are such texts, and with one on a rect the
  # engine's redraw never came back. Here the model's write and the rebuild are
  # RECORDERS while a bad value is tried, so a door that lets one through
  # reddens a row and stalls nothing.
  fresh
  set w0 [wins]
  set m0 [model]
  foreach p_ {set_graphs regenerate} { rename wviewer::$p_ wviewer::__fx_$p_ }
  set ::fx_wrote {}
  proc wviewer::set_graphs {token gs} { lappend ::fx_wrote set_graphs; return 1 }
  proc wviewer::regenerate {token args} { lappend ::fx_wrote regenerate; return 1 }
  set dlg {}
  foreach {tag field val lbl} {
    inf      x2 inf     {X max}
    overflow y1 1e400   {Y min}
    neg-inf  x1 -Inf    {X min}
    nan      y2 NaN     {Y max}
    hex      x2 0x10    {X max}
    unit     x2 1V      {X max}
  } {
    set ::fx_wrote {}
    set aw [pcall {wviewer::axes_dialog $tok}]
    update
    # the first strip, picked in the box (issue 2142: the form opens on the last strip)
    $aw.graph set 0
    pcall {wviewer::axes_load $tok}
    update
    foreach {en v_} {x1 0 x2 1 y1 1 y2 2} { $aw.$en delete 0 end ; $aw.$en insert 0 $v_ }
    $aw.$field delete 0 end
    $aw.$field insert 0 $val
    set r [pcall {wviewer::axes_ok $tok}]
    update
    set up [winfo exists $aw]
    set msg [expr {$up ? [$aw.err cget -text] : {THE DIALOG CLOSED}}]
    lappend dlg $tag [list $up $::fx_wrote \
      [string match "$lbl: '$val' is not a finite number. Type a plain decimal number such as*or leave the field blank for an automatic axis." $msg]]
    pcall {wviewer::axes_cancel $tok}
    update
  }
  check "FX1 Graph > Axes... with inf, 1e400, -Inf, NaN, a hex spelling and a unit letter in one field, OK: each time the dialog STAYS UP, NOTHING reaches the model or the rebuild, and the dialog says WHICH FIELD is wrong, quotes what was typed and says what to type" \
    $dlg {inf {1 {} 1} overflow {1 {} 1} neg-inf {1 {} 1} nan {1 {} 1} hex {1 {} 1} unit {1 {} 1}}
  # the repairs after the review pass: the two limits of an axis judged together
  set dlg {}
  foreach {tag vals_ pat} {
    far-x   {x1 -1e308 x2 1e308 y1 1 y2 2}  {X min '-1e308' and X max '1e308' are further apart than a number can hold. Give two limits closer together, or leave both fields blank for an automatic axis.}
    far-y   {x1 0 x2 1 y1 -1e308 y2 1e308}  {Y min '-1e308' and Y max '1e308' are further apart than a number can hold. Give two limits closer together, or leave both fields blank for an automatic axis.}
    equal-x {x1 0.5 x2 5e-1 y1 1 y2 2}      {X min and X max are the same number (0.5), a window of no width. Give two limits that differ, or leave both fields blank for an automatic axis.}
    equal-y {x1 0 x2 1 y1 010 y2 10}        {Y min and Y max are the same number (10), a window of no width. Give two limits that differ, or leave both fields blank for an automatic axis.}
  } {
    set ::fx_wrote {}
    set aw [pcall {wviewer::axes_dialog $tok}]
    update
    # the first strip, picked in the box (issue 2142: the form opens on the last strip)
    $aw.graph set 0
    pcall {wviewer::axes_load $tok}
    update
    foreach {en v_} $vals_ { $aw.$en delete 0 end ; $aw.$en insert 0 $v_ }
    set r [pcall {wviewer::axes_ok $tok}]
    update
    set up [winfo exists $aw]
    lappend dlg $tag [list $up $::fx_wrote [expr {$up ? [$aw.err cget -text] eq $pat : {THE DIALOG CLOSED}}]]
    pcall {wviewer::axes_cancel $tok}
    update
  }
  check "FX4 Graph > Axes... with two limits each of which is a finite number and whose distance is none (-1e308 and 1e308: the engine's redraw never came back), on X and on Y, and with two equal limits (0.5 and 5e-1; 010 and 10), OK: each time the dialog STAYS UP, NOTHING reaches the model or the rebuild, and the dialog names the two fields and says what to type" \
    $dlg {far-x {1 {} 1} far-y {1 {} 1} equal-x {1 {} 1} equal-y {1 {} 1}}
  set rng {}
  foreach {tag a_ pat} {
    far-x   {-1e308 1e308 {} {}}  {wviewer::apply_range: x1 '-1e308' and x2 '1e308' are further apart than a number can hold; give two ends closer together. Nothing was changed.}
    far-y   {{} {} 1e308 -1e308}  {wviewer::apply_range: y1 '1e308' and y2 '-1e308' are further apart than a number can hold; give two ends closer together. Nothing was changed.}
    far-pan {{} {} -1e308 1e308 pan} {wviewer::apply_range: y1 '-1e308' and y2 '1e308' are further apart than a number can hold; give two ends closer together. Nothing was changed.}
    equal   {0.5 5e-1 {} {}}      {wviewer::apply_range: x1 and x2 are the same number (0.5), a window of no width; give two ends that differ (or {} for both to leave the axis as it is). Nothing was changed.}
  } {
    set ::fx_wrote {}
    set ::f_said {}
    set r [pcall {wviewer::apply_range $tok 0 {*}$a_}]
    lappend rng $tag [list $r $::fx_wrote [llength $::f_said] [expr {[lindex $::f_said 0] eq $pat}]]
  }
  check "FX5 wviewer::apply_range with two finite ends too far apart (X; Y; and as the wheel's pan hands them) and with two equal ends: 0 each, NOTHING reaches the model or the rebuild, and one sentence each names the two ends and what to type" \
    $rng {far-x {0 {} 1 1} far-y {0 {} 1 1} far-pan {0 {} 1 1} equal {0 {} 1 1}}
  # repair pass R3. The dialog judges only a pair the user changed in it. The
  # model of strip 1 is given two equal X limits (the real write, no rebuild:
  # the rect never holds them); the dialog opened on it and Y alone typed.
  set gs0 [lay]
  set G_ [lindex $gs0 1]
  dict set G_ x1 0.5
  dict set G_ x2 0.5
  wviewer::__fx_set_graphs $tok [lreplace $gs0 1 1 $G_]
  set ::fx_wrote {}
  set aw [pcall {wviewer::axes_dialog $tok}]
  update
  $aw.graph set 1
  pcall {wviewer::axes_load $tok}
  update
  set flds [list [$aw.x1 get] [$aw.x2 get]]
  foreach {en v_} {y1 1.2 y2 1.6} { $aw.$en delete 0 end ; $aw.$en insert 0 $v_ }
  pcall {wviewer::axes_ok $tok}
  update
  set up [winfo exists $aw]
  set msg [expr {$up ? [$aw.err cget -text] : {}}]
  pcall {wviewer::axes_cancel $tok}
  update
  # ...and the pair the user DID change there is judged as before
  set ::fx_wrote2 $::fx_wrote
  set ::fx_wrote {}
  set aw [pcall {wviewer::axes_dialog $tok}]
  update
  $aw.graph set 1
  pcall {wviewer::axes_load $tok}
  update
  foreach {en v_} {x1 0.7 x2 7e-1} { $aw.$en delete 0 end ; $aw.$en insert 0 $v_ }
  pcall {wviewer::axes_ok $tok}
  update
  set up2 [winfo exists $aw]
  set msg2 [expr {$up2 ? [$aw.err cget -text] : {THE DIALOG CLOSED}}]
  pcall {wviewer::axes_cancel $tok}
  update
  check "FX9 Graph > Axes... opened on a strip whose model holds two equal X limits (0.5 and 0.5), Y min 1.2 and Y max 1.6 typed and X not touched, OK: the dialog CLOSES and the write and the rebuild are made, nothing is said about X; the same strip with X changed to 0.7 and 7e-1: the dialog stays up with the sentence of two equal limits and nothing is written" \
    [list $flds $up $msg [expr {{regenerate} in $::fx_wrote2}] $up2 $::fx_wrote $msg2] \
    [list {0.5 0.5} 0 {} 1 1 {} {X min and X max are the same number (0.7), a window of no width. Give two limits that differ, or leave both fields blank for an automatic axis.}]
  # wviewer::apply_range handed ONE end of an axis whose other end the model
  # holds: the pair is judged as it will stand
  set rng {}
  foreach {tag held a_ pat} {
    far-x   {x1 -1e308 x2 1}  {{} 1e308 {} {}}  {wviewer::apply_range: x1 '-1e308' and x2 '1e308' are further apart than a number can hold; give two ends closer together. Nothing was changed.}
    far-y   {y1 -1 y2 1e308}  {{} {} -1e308 {}} {wviewer::apply_range: y1 '-1e308' and y2 '1e308' are further apart than a number can hold; give two ends closer together. Nothing was changed.}
    equal-x {x1 0.2 x2 0.5}   {0.5 {} {} {}}    {wviewer::apply_range: x1 and x2 are the same number (0.5), a window of no width; give two ends that differ (or {} for both to leave the axis as it is). Nothing was changed.}
    equal-y {y1 010 y2 2}     {{} {} {} 10}     {wviewer::apply_range: y1 and y2 are the same number (10), a window of no width; give two ends that differ (or {} for both to leave the axis as it is). Nothing was changed.}
  } {
    set G_ [lindex $gs0 0]
    foreach {k_ v_} $held { dict set G_ $k_ $v_ }
    wviewer::__fx_set_graphs $tok [lreplace $gs0 0 0 $G_]
    set ::fx_wrote {}
    set ::f_said {}
    set r [pcall {wviewer::apply_range $tok 0 {*}$a_}]
    lappend rng $tag [list $r $::fx_wrote [llength $::f_said] [expr {[lindex $::f_said 0] eq $pat}]]
  }
  # ...and an end beside an automatic one (the model holds no number for it)
  # is written as it comes
  wviewer::__fx_set_graphs $tok $gs0
  set ::fx_wrote {}
  set ::f_said {}
  lappend rng auto [list [pcall {wviewer::apply_range $tok 0 {} 1e308 {} {}}] [expr {{regenerate} in $::fx_wrote}] $::f_said]
  check "FX10 wviewer::apply_range handed ONE end of an axis whose other end the strip's model holds: an end too far from it (X: -1e308 held, 1e308 given, the window whose redraw never came back; Y the other way round) and an end equal to it (0.5 beside 0.5; 10 beside 010): 0 each, NOTHING reaches the model or the rebuild, one sentence each names the two ends; one end beside an automatic end is written and nothing is said" \
    $rng {far-x {0 {} 1 1} far-y {0 {} 1 1} equal-x {0 {} 1 1} equal-y {0 {} 1 1} auto {1 1 {}}}
  # a notch of the wheel's pan that would pass the end of the number line: the
  # window the wheel hands on has an end that is no finite number
  set rng {}
  foreach {tag a_} {
    top    {{} {} 1.7e308 Inf pan}
    bottom {{} {} -Inf -1.7e308 pan}
  } {
    set ::fx_wrote {}
    set ::f_said {}
    set r [pcall {wviewer::apply_range $tok 0 {*}$a_}]
    lappend rng $tag [list $r $::fx_wrote $::f_said]
  }
  check "FX11 the wheel's pan at the end of the number line (wviewer::apply_range with `pan` and an end that is Inf or -Inf): 0, NOTHING reaches the model or the rebuild, and NOTHING IS SAID (the sentence about a number to type is for a typed value, row FX2)" \
    $rng {top {0 {} {}} bottom {0 {} {}}}
  set rng {}
  foreach {tag a_} {
    overflow {0 1e400 {} {}}
    inf      {{} {} -inf 2}
    hex      {0x0 0x1 {} {}}
    word     {0 wide {} {}}
  } {
    set ::fx_wrote {}
    set ::f_said {}
    set r [pcall {wviewer::apply_range $tok 0 {*}$a_}]
    lappend rng $tag [list $r $::fx_wrote [llength $::f_said] \
      [string match {wviewer::apply_range: * is not a finite number; type a plain decimal number such as*Nothing was changed.} [lindex $::f_said 0]]]
  }
  check "FX2 wviewer::apply_range with an end that overflows (1e400), -inf, a hex spelling and a word: 0 each, NOTHING reaches the model or the rebuild, and one sentence each says which end and what to type" \
    $rng {overflow {0 {} 1 1} inf {0 {} 1 1} hex {0 {} 1 1} word {0 {} 1 1}}
  foreach p_ {set_graphs regenerate} {
    rename wviewer::$p_ {}
    rename wviewer::__fx_$p_ wviewer::$p_
  }
  ctx
  check "FX2 ...and with the recorders gone the viewer shows what it showed, and holds what it held" \
    [list [same_wins [wins] $w0] [expr {[model] eq $m0}]] {1 1}
  # control: the same two doors with numbers still do what they did
  set aw [pcall {wviewer::axes_dialog $tok}]
  update
  # the first strip, picked in the box (issue 2142: the form opens on the last strip)
  $aw.graph set 0
  pcall {wviewer::axes_load $tok}
  update
  foreach {en v_} {x1 0.25 x2 7.5e-1 y1 {} y2 {}} { $aw.$en delete 0 end ; $aw.$en insert 0 $v_ }
  pcall {wviewer::axes_ok $tok}
  update
  ctx
  set ::f_said {}
  check "FX3 control: the dialog with X min 0.25 and X max 7.5e-1, OK: it closes and strip 0 shows that X; apply_range with numbers answers 1 and strip 1 shows them; nothing is said" \
    [list [winfo exists $aw] [same_wins [list [lrange [lindex [wins] 0] 0 1]] {{0.25 0.75}}] \
          [pcall {wviewer::apply_range $tok 1 {} {} 1.2 1.6}] [lrange [lindex [wins] 1] 2 3] $::f_said] {0 1 1 {1.2 1.6} {}}
  # the repairs after the review pass: limits the larger first are put in
  # order, a whole number with a leading zero is the decimal number it says
  fresh
  set aw [pcall {wviewer::axes_dialog $tok}]
  update
  # the first strip, picked in the box (issue 2142: the form opens on the last strip)
  $aw.graph set 0
  pcall {wviewer::axes_load $tok}
  update
  foreach {en v_} {x1 0.75 x2 0.25 y1 05 y2 01} { $aw.$en delete 0 end ; $aw.$en insert 0 $v_ }
  pcall {wviewer::axes_ok $tok}
  update
  ctx
  set ::f_said {}
  check "FX6 the dialog with X min 0.75, X max 0.25, Y min 05 and Y max 01, OK: it closes, strip 0 shows X 0.25 to 0.75 and Y 1 to 5, and the model holds those four numbers in that order and spelling; apply_range with Y 1.6 and 1.2 answers 1 and strip 1 shows 1.2 to 1.6; with X 00.25 and 010 it answers 1 and strip 1 shows 0.25 to 10; nothing is said" \
    [list [winfo exists $aw] [same_wins [list [lindex [wins] 0]] {{0.25 0.75 1 5}}] [lindex [model] 0] \
          [pcall {wviewer::apply_range $tok 1 {} {} 1.6 1.2}] [lrange [lindex [wins] 1] 2 3] \
          [pcall {wviewer::apply_range $tok 1 00.25 010 {} {}}] [lrange [lindex [wins] 1] 0 1] [lrange [lindex [model] 1] 0 1] $::f_said] \
    {0 1 {0.25 0.75 1 5} 1 {1.2 1.6} 1 {0.25 10} {0.25 10} {}}
  check "FX6 ...and the wheel's pan hands apply_range the window as the strip shows it: two ends the larger first (an axis the engine reversed) are written as they come" \
    [list [pcall {wviewer::apply_range $tok 1 {} {} 1.6 1.2 pan}] [lrange [lindex [wins] 1] 2 3]] {1 {1.6 1.2}}
  # repair pass R3: strip 1 now holds Y the larger first (the pan row above).
  # The dialog opened on it, X alone typed: the Y nobody touched is not turned
  set aw [pcall {wviewer::axes_dialog $tok}]
  update
  $aw.graph set 1
  pcall {wviewer::axes_load $tok}
  update
  foreach {en v_} {x1 0.2 x2 0.8} { $aw.$en delete 0 end ; $aw.$en insert 0 $v_ }
  pcall {wviewer::axes_ok $tok}
  update
  ctx
  check "FX12 Graph > Axes... opened on a strip that holds Y the larger first (1.6 and 1.2, as the wheel's pan left it), X min 0.2 and X max 0.8 typed and Y not touched, OK: it closes, strip 1 shows X 0.2 to 0.8 and its Y STAYS 1.6 to 1.2 on the strip and in the model; nothing is said" \
    [list [winfo exists $aw] [same_wins [list [lindex [wins] 1]] {{0.2 0.8 1.6 1.2}}] [lindex [model] 1] $::f_said] \
    {0 1 {0.2 0.8 1.6 1.2} {}}
  # one end at a time at apply_range: the pair is put in order as when both
  # ends come in one call
  set r1 [pcall {wviewer::apply_range $tok 0 0.2 0.5 {} {}}]
  set r2 [pcall {wviewer::apply_range $tok 0 0.9 {} {} {}}]
  update
  ctx
  check "FX13 wviewer::apply_range with X 0.2 and 0.5, then with the ONE end x1 0.9 (larger than the x2 the strip holds): 1 each, strip 0 shows 0.5 to 0.9 and the model holds the two in that order, as when both are typed; then the one end x2 0.7: strip 0 shows 0.5 to 0.7; nothing is said" \
    [list $r1 $r2 [lrange [lindex [wins] 0] 0 1] [lrange [lindex [model] 0] 0 1] \
          [pcall {wviewer::apply_range $tok 0 {} 0.7 {} {}}] [lrange [lindex [wins] 0] 0 1] [lrange [lindex [model] 0] 0 1] $::f_said] \
    {1 1 {0.5 0.9} {0.5 0.9} 1 {0.5 0.7} {0.5 0.7} {}}
  set ::f_said {}
  set ::f_log {}
  fresh
  set r [pcall {wviewer::zoom_to $tok {1 {x1 00.25 x2 010}}}]
  update
  check "FX7 wviewer::zoom_to typed with x1 00.25 and x2 010: strip 1 shows 0.25 to 10 (the numbers the engine reads), one step, the line holds them in that spelling, nothing is said" \
    [list $r [lrange [lindex [wins] 1] 0 1] [depth] [zlines] $::f_said] \
    [list 1 {0.25 10} {1 0} [list [list wviewer::zoom_to $tok {1 {x1 0.25 x2 10}}]] {}]

  # ---- the session's own log file -------------------------------------------
  # The lines above are the ones the viewer hands wviewer::log_action. The
  # engine writes lines of its own straight to the file (an axis drag it
  # commits logs `xschem graph_axis_zoom ...`), and only the file shows them.
  # With no action log open (run_suites.sh passes --nolog on its default arms)
  # the rows cannot run; tests/run_regression.tcl starts the display cases
  # with --logdir, and so does `run_suites.sh --logdir`.
  set logf [pcall {xschem get actionlog_filename}]
  if {$logf eq {} || [string match ERR:* $logf] || ![file readable $logf]} {
    puts "skip: FL8 FL9 FL12 -- no action log is open in this run (started with --nolog); the rows read the session's log file and replay it (run_suites.sh --logdir test_wave_fit_zoom_undo_1922, or the display arm of tests/run_regression.tcl)"
  } else {
    proc logtail {off} {
      set fd [open $::logf r]
      seek $fd $off
      set t [read $fd]
      close $fd
      set out {}
      foreach l [split $t "\n"] {
        set l [string trim $l]
        if {$l ne {} && [string index $l 0] ne "#"} { lappend out $l }
      }
      return $out
    }
    fresh
    set off [file size $logf]
    set wd [b1xdrag 1 0.25 0.75]
    lassign [inpix 1] px py
    set wb [b3box $px $py 100 40]
    set wy [b3ydrag 1 30]
    pcall {wviewer::fit $tok}
    update
    u
    ctx
    set wrun [wins]
    set mrun [model]
    set drun [depth]
    set flines [logtail $off]
    set heads [lmap l $flines { lindex $l 0 }]
    if {$wd eq {NOMARGIN} || $wy eq {NOMARGIN}} {
      puts "skip: FL8 FL9 -- the engine names no axis-number pixel beside strip 1's plot box; the drags over the axis numbers cannot be driven"
    } else {
      check "FL8 the session's own log file after a drag over the X numbers, a box, a drag over the Y numbers, Fit and u: one line for each step and for the u, and NO line of the engine's own for the drag over the X numbers (xschem graph_axis_zoom), which would zoom at a replay with no undo point" \
        [list [lsearch -all -inline -glob $flines {xschem graph_axis_zoom*}] \
              [lmap h $heads { expr {$h in {wviewer::zoom_to wviewer::fit wviewer::undo} ? $h : [continue]} }]] \
        [list {} {wviewer::zoom_to wviewer::zoom_to wviewer::zoom_to wviewer::fit wviewer::undo}]
      fresh
      set rerr {}
      foreach l $flines { if {[catch {uplevel #0 $l} e]} { lappend rerr $e } ; update }
      ctx
      check "FL9 every line the file gained, run again from the same start: no error, the same windows, the same model, the same undo depth" \
        [list $rerr [same_wins [wins] $wrun] [expr {[model] eq $mrun}] [depth]] [list {} 1 1 $drun]
    }
    # the typed command writes the rects itself: the file gains its own line
    # and nothing of the engine's for that write
    fresh
    update
    set off [file size $logf]
    set r [pcall {wviewer::zoom_to $tok {0 {x1 0.25 x2 0.5} 1 {x1 0.25 x2 0.5 y1 1.3 y2 1.6}}}]
    update
    check "FL12 wviewer::zoom_to typed, read in the session's own log file: the file gains ONE line, the command itself" \
      [list $r [logtail $off]] [list 1 [list [list wviewer::zoom_to $tok {0 {x1 0.25 x2 0.5} 1 {x1 0.25 x2 0.5 y1 1.3 y2 1.6}}]]]
  }

  # ==========================================================================
  # FS -- two subwindows: a step is the subwindow's, the walk is the window's
  # ==========================================================================
  fresh
  set nsw [pcall {wviewer::new_subwin $tok}]
  pcall {wviewer::add_trace $tok 2 b1}
  update
  stage 1
  wviewer::clear_history $tok
  rest
  set t0 [list [wins] [model]]
  check "FS0 fixture: a second subwindow with one strip (b1): three strips, all automatic, each showing the whole wave" \
    [list $nsw [nstrips] [model] [same_wins [wins] [allfit 1.0 1.0]]] [list 2 3 [allauto] 1]
  lassign [inpix 2] px2 py2
  set ::f_log {}
  set wa [b3box $px2 $py2 120 40]
  set t1 [list [wins] [model]]
  check_true "FS1 a box in the second subwindow's strip: its window moved, the first subwindow's two strips did not, one step, and the one line names strip 2 alone" \
    [expr {![same_wins [list [lindex $wa 2]] [list [fitwin 1.0 1.0]]]
           && [same_wins [lrange $wa 0 1] [lrange [allfit 1.0 1.0] 0 1]]
           && [depth] eq {1 0} && [llength [zlines]] == 1 && [dict keys [lindex [zlines] 0 2]] eq {2}}]
  lassign [inpix 0] px0 py0
  b3box $px0 $py0 120 40
  set t2 [list [wins] [model]]
  wviewer::set_target_strip 2 $tok
  pcall {wviewer::fit $tok}
  update
  ctx
  set t3 [list [wins] [model]]
  check_true "FS2 a box in the first subwindow, then Fit with the second as the target: the second shows the whole wave again, the first keeps its box; three steps" \
    [expr {[same_wins [list [lindex $t3 0 2]] [list [fitwin 1.0 1.0]]]
           && ![same_wins [lrange [lindex $t2 0] 0 1] [lrange [allfit 1.0 1.0] 0 1]]
           && [same_wins [lrange [lindex $t3 0] 0 1] [lrange [lindex $t2 0] 0 1]] && [depth] eq {3 0}}]
  set back {}
  foreach s_ [list $t2 $t1 $t0] { u; lappend back [same_state [list [wins] [model]] $s_] }
  set fwd {}
  foreach s_ [list $t1 $t2 $t3] { U; lappend fwd [same_state [list [wins] [model]] $s_] }
  check "FS3 three u and three U walk the three steps one at a time, each to the windows and the model of both subwindows as they stood" \
    [list $back $fwd [depth]] {{1 1 1} {1 1 1} {3 0}}

  # ==========================================================================
  # FT -- a tab that is not on screen when the next run arrives
  # ==========================================================================
  # "After Fit the axes are automatic", and the next run is fitted by itself:
  # that holds for a tab the user comes back to. Tab 1: strip 0 fitted with
  # View > Fit after a box (automatic), strip 1 with a Y range set by hand.
  fresh
  wviewer::set_target_strip 0 $tok
  lassign [inpix 0] px py
  b3box $px $py
  pcall {wviewer::fit $tok}
  update
  pcall {wviewer::apply_range $tok 1 {} {} 1.2 1.6}
  update
  ctx
  set tab1 [pcall {wviewer::tab_id $tok}]
  set w1 [wins]
  set m1 [model]
  set tab2 [pcall {wviewer::new_tab $tok}]
  pcall {wviewer::plot_signals $tok {a1}}
  update
  ctx
  check "FT0 fixture: tab 1 holds a strip left automatic by Fit (the whole wave) and a strip with a Y range set by hand (1.2 to 1.6); a second tab with one automatic strip is on screen" \
    [list [expr {$tab2 ne {} && $tab2 ne $tab1}] [same_wins $w1 {{0 1 1 2} {0 1 1.2 1.6}}] $m1 [nstrips] [same_wins [wins] {{0 1 1 2}}]] \
    [list 1 1 {{{} {} {} {}} {{} {} 1.2 1.6}} 1 1]
  # control: no run arrives; tab 1 and back
  pcall {wviewer::select_tab $tab1 $tok}
  update
  ctx
  set back1 [list [same_wins [wins] $w1] [expr {[model] eq $m1}]]
  pcall {wviewer::select_tab $tab2 $tok}
  update
  ctx
  check "FT1 control: with no new run, tab 1 shown again reads as it was left, windows and model" $back1 {1 1}
  # the next run, signals twice as high, arrives while tab 2 is on screen
  set r [realrun 1.0 2.0]
  check "FT2 a run with signals twice as high arrives while tab 2 is on screen: tab 2's automatic strip shows the whole of it" \
    [list [lindex $r 0] [same_wins [wins] {{0 1 2 4}}]] {1 1}
  pcall {wviewer::select_tab $tab1 $tok}
  update
  ctx
  check "FT3 back on tab 1: the strip Fit left automatic SHOWS THE WHOLE OF THE NEW RUN (Y 2 to 4), fitted by itself; the Y range set by hand on strip 1 stays 1.2 to 1.6; the model is as it was left" \
    [list [same_wins [wins] {{0 1 2 4} {0 1 1.2 1.6}}] [expr {[model] eq $m1}]] {1 1}
  carry
  check "FT3 ...and the fitted strip is not taken for a zoomed one: a rebuild that carries the view leaves both strips as they are" \
    [same_wins [wins] {{0 1 2 4} {0 1 1.2 1.6}}] 1
  # a window the engine moved in a tab that is not on screen stays, as it stays
  # in the tab on screen: a box on strip 0, a drag over strip 1's Y numbers
  pcall {wviewer::fit $tok}
  update
  wviewer::set_target_strip 0 $tok
  lassign [inpix 0] px py
  set wb [b3box $px $py]
  pcall {wviewer::select_tab $tab2 $tok}
  update
  ctx
  realrun 1.0 0.5
  pcall {wviewer::select_tab $tab1 $tok}
  update
  ctx
  check_true "FT4 a box on tab 1 (X of both strips, Y of strip 0), tab 2, a run half as high, tab 1 again: the box's windows stay on the strip that was boxed, as they stay in a tab on screen" \
    [expr {![same_wins [list [lindex $wb 0]] {{0 1 2 4}}] && [same_wins [list [lindex [wins] 0]] [list [lindex $wb 0]]]}]
  # Y alone moved: Y stays, X follows the new sweep
  pcall {wviewer::fit $tok}
  update
  ctx
  set wy [b3ydrag 1 40]
  if {$wy eq {NOMARGIN}} {
    puts "skip: FT5 -- the engine names no Y-number pixel left of strip 1's plot box; the right-button drag over the Y numbers cannot be driven"
  } else {
    pcall {wviewer::select_tab $tab2 $tok}
    update
    ctx
    realrun 2.0 0.5
    pcall {wviewer::select_tab $tab1 $tok}
    update
    ctx
    set w [wins]
    check_true "FT5 a drag over strip 1's Y numbers on tab 1, tab 2, a run with a sweep twice as long, tab 1 again: strip 1 keeps the Y it was dragged to and its X shows the new sweep (0 to 2); strip 0, which nobody moved, shows the whole of the new run" \
      [expr {[same_wins [list [lrange [lindex $w 1] 2 3]] [list [lrange [lindex $wy 1] 2 3]]]
             && [same_wins [list [lrange [lindex $w 1] 0 1]] {{0 2}}]
             && [same_wins [list [lindex $w 0]] [list [fitwin 2.0 0.5]]]}]
  }
  # ---- the repairs after the review pass: a tab that comes back is rebuilt
  # as the tab on screen is. The judge of each row is the same gesture and the
  # same run with no tab switch.
  proc zoomed {} {
    lmap r_ [wviewer::view_take $::tok] { wviewer::view_zoomed [wviewer::dget $r_ cur {}] [wviewer::dget $r_ left {}] }
  }
  # one wheel step in X on both strips (issue 1917: Y is carried on screen and
  # stays automatic), then the next run with signals twice as high
  fresh
  lassign [inpix 0] px py
  pcall {wviewer::zoom_step $tok up 0 $px $py x new}
  update
  ctx
  set wz [wins]
  realrun 1.0 2.0
  set wctl [wins]
  check_true "FT7 the judge: one wheel step in X and the next run, signals twice as high, with no tab switch: both strips keep the X they were zoomed to and their Y is fitted to the new run (teeth: X narrower than the sweep, Y no longer 1 to 2)" \
    [expr {![same_wins $wz [allfit 1.0 1.0]] && [same_wins [lmap w_ $wctl {lrange $w_ 0 1}] [lmap w_ $wz {lrange $w_ 0 1}]]
           && ![same_wins [lmap w_ $wctl {lrange $w_ 2 3}] {{1 2} {1 2}}] && [zoomed] eq {x x}}]
  fresh
  lassign [inpix 0] px py
  pcall {wviewer::zoom_step $tok up 0 $px $py x new}
  update
  ctx
  set wz [wins]
  pcall {wviewer::select_tab $tab2 $tok}
  update
  ctx
  pcall {wviewer::select_tab $tab1 $tok}
  update
  ctx
  check "FT7 the same step, then tab 2 and tab 1 again with no run: the windows read as they were left, Y is automatic in the model, and each strip is known as zoomed in X alone" \
    [list [same_wins [wins] $wz] [lmap m_ [model] {lrange $m_ 2 3}] [zoomed]] [list 1 {{{} {}} {{} {}}} {x x}]
  realrun 1.0 2.0
  check "FT7 ...and the next run, signals twice as high: both strips show what they show with no tab switch, Y FITTED TO THE NEW RUN over the X they were zoomed to; Y is automatic still" \
    [list [same_wins [wins] $wctl] [lmap m_ [model] {lrange $m_ 2 3}] [zoomed]] [list 1 {{{} {}} {{} {}}} {x x}]
  # a box on strip 0 moves the X of both strips and the Y of strip 0 alone
  fresh
  lassign [inpix 0] px py
  b3box $px $py
  realrun 1.0 2.0
  set wctl [wins]
  check_true "FT8 the judge: a box on strip 0 and the next run, signals twice as high, with no tab switch: strip 1, whose Y nobody moved, is fitted to the new run over the X of the box (teeth: its Y is no longer 1 to 2)" \
    [expr {![same_wins [list [lrange [lindex $wctl 1] 2 3]] {{1 2}}] && [zoomed] eq {{x y} x}}]
  fresh
  lassign [inpix 0] px py
  b3box $px $py
  pcall {wviewer::select_tab $tab2 $tok}
  update
  ctx
  realrun 1.0 2.0
  pcall {wviewer::select_tab $tab1 $tok}
  update
  ctx
  check "FT8 the same box, then tab 2, the run arriving while tab 2 is on screen, tab 1 again: both strips show what they show in the tab on screen (strip 0 the box, strip 1 the new run over the box's X), and strip 1's Y is not taken for a moved one" \
    [list [same_wins [wins] $wctl] [zoomed]] [list 1 {{x y} x}]
  carry
  check "FT8 ...a rebuild that carries the view leaves both strips as they are" [same_wins [wins] $wctl] 1
  set r [pcall {wviewer::close_tab $tab2 $tok}]
  update
  ctx
  check "FT6 the second tab closed: one tab again, tab 1 on screen with its two strips" \
    [list $r [pcall {wviewer::tab_count $tok}] [nstrips]] {1 1 2}

  # ---- repair pass R3: the traces of a tab kept or released WHILE IT IS NOT
  # ON SCREEN. A keep and a release rewrite the traces of every tab; the view
  # the hidden tab was left with has to follow, or the tab comes back fitted
  # and the zoom made in it by hand is gone. The judge of each row is the same
  # gesture, keep or release and run with no tab switch.
  proc tabnew {sig} {
    set t [pcall {wviewer::new_tab $::tok}]
    pcall {wviewer::plot_signals $::tok [list $sig]}
    update
    ctx
    return $t
  }
  proc tabsel {t} { set r [pcall {wviewer::select_tab $t $::tok}]; update; ctx; return $r }
  proc tabclose {t} { set r [pcall {wviewer::close_tab $t $::tok}]; update; ctx; return $r }
  foreach {every door} {1 {the key that draws the result beside what is shown} 0 {the plot of a finished run under Replace}} {
    fresh
    lassign [inpix 0] px py
    set wb [b3box $px $py]
    set kept [keeprun 1.0 2.0 $every]
    set wctl [wins]
    set zctl [zoomed]
    check_true "FT9 the judge (hold_manual, every $every): a box on strip 0, then a run that KEEPS the waveforms on the data they show ($door), with no tab switch: both strips read as the box left them and are known as zoomed (teeth: traces are kept, strip 0 is not the fitted window, strip 1's X is the box's)" \
      [expr {$kept > 0 && [same_wins $wctl $wb] && ![same_wins [list [lindex $wctl 0]] [list [fitwin 1.0 1.0]]]
             && ![same_wins [list [lrange [lindex $wctl 1] 0 1]] {{0 1}}] && $zctl eq {{x y} x}}]
    fresh
    lassign [inpix 0] px py
    b3box $px $py
    set ta [pcall {wviewer::tab_id $tok}]
    set tb [tabnew a1]
    keeprun 1.0 2.0 $every
    tabsel $ta
    check "FT9 the same box, then a second tab, the keeping run arriving while that tab is on screen (every $every), tab 1 again: both strips show what they show with no tab switch, and each is known as zoomed as there" \
      [list [same_wins [wins] $wctl] [zoomed]] [list 1 $zctl]
    tabclose $tb
  }
  # the release: the waveforms were kept, a box, then the kept waveforms go
  # back on the result (what Ctrl-R does) and the next run arrives
  fresh
  keeprun 1.0 2.0 1
  lassign [inpix 0] px py
  set wb [b3box $px $py]
  set kept [releaserun 1.0 3.0]
  set wctl [wins]
  set zctl [zoomed]
  check_true "FT10 the judge (hold_release): waveforms kept, a box on strip 0, then the release and the next run, signals three times as high, with no tab switch: strip 0 keeps the box, strip 1 the box's X with its Y fitted to the new run, nothing is kept any more (teeth: strip 1's Y is no longer 1 to 2)" \
    [expr {$kept == 0 && [same_wins [list [lindex $wctl 0]] [list [lindex $wb 0]]]
           && [same_wins [list [lrange [lindex $wctl 1] 0 1]] [list [lrange [lindex $wb 1] 0 1]]]
           && ![same_wins [list [lrange [lindex $wctl 1] 2 3]] {{1 2}}] && $zctl eq {{x y} x}}]
  fresh
  keeprun 1.0 2.0 1
  lassign [inpix 0] px py
  b3box $px $py
  set ta [pcall {wviewer::tab_id $tok}]
  set tb [tabnew a1]
  releaserun 1.0 3.0
  tabsel $ta
  check "FT10 the same, with a second tab on screen at the release and the run, tab 1 again: both strips show what they show with no tab switch, and each is known as zoomed as there" \
    [list [same_wins [wins] $wctl] [zoomed]] [list 1 $zctl]
  tabclose $tb
  # closing the tab ON SCREEN brings a hidden tab forward: its view is kept as
  # the tab on screen keeps it (the judge: FT8's, a box and the next run)
  fresh
  lassign [inpix 0] px py
  b3box $px $py
  realrun 1.0 2.0
  set wctl [wins]
  set zctl [zoomed]
  fresh
  lassign [inpix 0] px py
  b3box $px $py
  set ta [pcall {wviewer::tab_id $tok}]
  set tb [tabnew a1]
  realrun 1.0 2.0
  set r [tabclose $tb]
  check "FT11 a box on tab 1, a second tab, the next run arriving there, and that tab (the one on screen) CLOSED: tab 1 comes forward, the one tab left, showing what it shows with no tab switch (strip 0 the box, strip 1 the new run over the box's X) and known as zoomed as there (teeth: the judge is not the fitted window)" \
    [list $r [pcall {wviewer::tab_count $tok}] [pcall {wviewer::tab_id $tok}] [same_wins [wins] $wctl] [zoomed] \
          [same_wins [list [lindex $wctl 0]] [list [fitwin 1.0 2.0]]]] \
    [list 1 1 $ta 1 $zctl 0]

  # LAST, because on a build without the check this row never comes back: the
  # typed door writes the rects itself, so no recorder stands in for it
  fresh
  set w0 [wins]
  set ::f_said {}
  set ::f_log {}
  set r [pcall {wviewer::zoom_to $tok {0 {x1 -1e308 x2 1e308}}}]
  update
  ctx
  check "FX8 wviewer::zoom_to typed with two finite ends too far apart ({x1 -1e308 x2 1e308}): 0, one sentence that names the two ends and what to type, every strip shows what it showed, no step, no line, and the viewer answers" \
    [list $r $::f_said [same_wins [wins] $w0] [depth] [zlines]] \
    [list 0 [list "wviewer::zoom_to: strip 0: x1 '-1e308' and x2 '1e308' are further apart than a number can hold; give two ends closer together. Nothing was changed."] 1 {0 0} {}]

  # ---- repair pass R3, AFTER FX8 AND LAST OF ALL, because on the tree before
  # it NONE of these rows comes back: a step of the viewer from a window near
  # the largest number wrote a window nobody judged, and the engine's redraw
  # does not end on it. Strip 0 is typed to X -8e307 to 8e307 (a window the
  # doors take: finite ends, a finite distance).
  fresh
  pcall {wviewer::zoom_to $tok {0 {x1 -8e307 x2 8e307}}}
  update
  ctx
  set w0 [wins]
  set ::f_said {}
  set ::f_log {}
  lassign [inpix 0] px py
  set r [pcall {wviewer::zoom_step $tok down 0 $px $py {} new}]
  update
  ctx
  set w [wins]
  check "FX14 (stalls on the tree before) strip 0 at X -8e307 to 8e307, one zoom-out step in the plot body (Ctrl+wheel down, the Z key, View > Zoom Out): the viewer ANSWERS, every end on every strip is a finite number, strip 0's X is left as it was (one step wider is more than a number can hold), strip 1's X and strip 0's Y took the step; one undo step, one line, nothing is said" \
    [list $r [finite_all $w] [same_wins [list [lrange [lindex $w 0] 0 1]] {{-8e307 8e307}}] \
          [same_wins [list [lrange [lindex $w 1] 0 1]] [list [lrange [lindex $w0 1] 0 1]]] \
          [same_wins [list [lrange [lindex $w 0] 2 3]] [list [lrange [lindex $w0 0] 2 3]]] \
          [depth] [llength [zlines]] $::f_said] \
    {1 1 1 0 0 {2 0} 1 {}}
  # every window the step would move is that wide: the X of both strips and the
  # Y of the pointed one. The gesture moves no strip, so it is no step
  fresh
  pcall {wviewer::zoom_to $tok {0 {x1 -8e307 x2 8e307 y1 -8e307 y2 8e307} 1 {x1 -8e307 x2 8e307}}}
  update
  ctx
  set w0 [wins]
  set m0 [model]
  set d0 [depth]
  set ::f_said {}
  set ::f_log {}
  lassign [inpix 0] px py
  set r [pcall {wviewer::zoom_step $tok down 0 $px $py {} new}]
  update
  ctx
  check "FX15 (stalls on the tree before) both strips at X -8e307 to 8e307 and strip 0 at that Y too, one zoom-out step in the body of strip 0: 0, every strip shows what it showed and the model holds what it held, NO undo step, NO line, nothing is said; and one zoom-IN step after it is a step as ever" \
    [list $r [same_wins [wins] $w0] [expr {[model] eq $m0}] [expr {[depth] eq $d0}] [zlines] $::f_said \
          [pcall {wviewer::zoom_step $tok up 0 $px $py {} new}] [finite_all [wins]] [expr {![same_wins [wins] $w0]}] [llength [zlines]]] \
    {0 1 1 1 {} {} 1 1 1 1}
  # the X pan, Shift+wheel, thirteen notches toward larger X from that window:
  # the thirteenth would put X max past the largest number
  fresh
  pcall {wviewer::zoom_to $tok {0 {x1 -8e307 x2 8e307} 1 {x1 -8e307 x2 8e307}}}
  update
  ctx
  set ::f_said {}
  lassign [inpix 0] px py
  for {set i_ 1} {$i_ <= 12} {incr i_} { wheel shift up $px $py }
  ctx
  set w12 [wins]
  wheel shift up $px $py
  ctx
  set w13 [wins]
  check "FX16 (stalls on the tree before) both strips at X -8e307 to 8e307, thirteen notches of the X pan (Shift+wheel up): the viewer ANSWERS after each, twelve move the window (X max past 1.7e308, still a finite number), the THIRTEENTH MOVES NOTHING, every end is a finite number, nothing is said; a notch the other way moves it back" \
    [list [finite_all $w12] [expr {[lindex $w12 0 1] > 1.7e308 && [lindex $w12 1 1] > 1.7e308}] [same_wins $w13 $w12] [finite_all $w13] $::f_said \
          [pcall {wviewer::pan_x $tok up 0}] [pcall {wviewer::pan_x $tok down 0}] [expr {[lindex [wins] 0 1] < [lindex $w12 0 1]}]] \
    {1 1 1 1 {} 0 1 1}

  trace remove execution wviewer::log_action enter f_logspy
  trace remove execution wviewer::echo enter f_sayspy
  check "FV9 no error reached Tk's background handler in any row" $::f_bg {}
  interp bgerror {} $f_oldbg
  catch {wviewer::close $tok}
  update
} else {
  puts "skip: FV* FF* FU* FL* FS* -- the real viewer needs a display (rows FV0, FV1, FV9, FF0 to FF11, FU0 to FU31, FL1 to FL12, FX1 to FX16, FS0 to FS3 and FT0 to FT11 did not run on this arm)"
}

} bigerr]} {
  puts "UNEXPECTED ERROR: $bigerr"
  puts $::errorInfo
  incr fail
}

if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
  exit 0
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
  exit 1
}
