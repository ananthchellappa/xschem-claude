# A crossing rectangle takes a net label or a schematic pin by its text (issue 1904).
#
# The user, trying the pick rectangle of issue 1902: "leftward drag is not selecting a wire
# label when I cross just the text of the wire label. So that issue belongs in another
# place." It did: the editor keeps two boxes for an instance, one with its texts (what a
# click is tested against) and one without (what a selection rectangle is tested against,
# so that the name and value beside a device are not the device). For a net label the box
# without texts is the small square at the end of its name, so a rectangle dragged across
# the name crossed nothing. The pick rectangle asks the engine by the same rule and
# inherited it.
#
# Now a CROSSING rectangle takes a net label and a schematic pin where it touches the text
# as well (inst_touched_by_rect() in src/select.c): in the editor's own leftward drag and in
# `xschem nets_in -touch`. A device is still crossed by its body only, and the rule for a
# rectangle that must hold an object whole is not changed.
#
# MUST run under X (real pointer events):
#   tests/headless/run_suites.sh test_select_label_text_1904
if {[catch {winfo exists .}]} { puts "RESULT: SKIP (needs Tk/X; real pointer events)"; flush stdout; exit 0 }
update idletasks
focus -force .drw
update idletasks

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}

set no_recent_files 1

set here    [file normalize [file dirname [info script]]]
set repo    [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
set scratch [test_scratch select_label_text_1904]
test_sim_registry_isolate

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc sx {u} { expr {int(round(($u + [xschem get xorigin]) / [xschem get zoom]))} }
proc sy {v} { expr {int(round(($v + [xschem get yorigin]) / [xschem get zoom]))} }

if {[catch {

# --- fixture -------------------------------------------------------------------
#   l1  a net label NA on the left end of a wire: its name stands left of x=0
#   p1  a schematic input pin INP at (0,100): its name stands left of its arrow
#   R1  a resistor at (300,0): its name and value stand beside its body
wfile [file join $scratch lt.sch] {v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N 0 0 200 0 {}
C {devices/lab_pin} 0 0 0 0 {name=l1 lab=NA}
C {devices/ipin} 0 100 0 0 {name=p1 lab=INP}
C {devices/res} 300 0 0 0 {name=R1 value=1k}}

set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
xschem load [file join $scratch lt.sch]
xschem zoom_full; update idletasks

# the two boxes of an instance, as `xschem instance_bbox` prints them: the box
# with its texts in sheet units, and the box of its shapes relative to its origin
proc boxes {inst} {
  set out {}
  foreach line [split [xschem instance_bbox $inst] "\n"] { lappend out [lrange $line 1 4] }
  return $out
}
lassign [boxes l1] L_ALL L_SYM
lassign [boxes p1] P_ALL P_SYM
lassign [boxes R1] R_ALL R_SYM
# real events: every press is three seconds later than the last on the event clock
set ::clk 300000
proc drag {x0 y0 x1 y1} {
  xschem unselect_all
  incr ::clk 3000
  event generate .drw <Motion> -x [sx $x0] -y [sy $y0] ; update
  event generate .drw <ButtonPress-1> -x [sx $x0] -y [sy $y0] -time $::clk ; update
  event generate .drw <Motion> -x [sx [expr {($x0 + $x1) / 2.0}]] -y [sy [expr {($y0 + $y1) / 2.0}]] -state 256 -time [incr ::clk 20] ; update
  event generate .drw <Motion> -x [sx $x1] -y [sy $y1] -state 256 -time [incr ::clk 20] ; update
  event generate .drw <ButtonRelease-1> -x [sx $x1] -y [sy $y1] -state 256 -time [incr ::clk 20] ; update
  return [lsort [xschem selected_set]]
}

# The boxes the drags below are drawn round, each over the TEXT of its object
# only: between x=-28 and x=-12 for the label and the pin's name (left of the
# shapes), and right of the resistor's body for its value. Every drag starts
# and ends on empty canvas, below or above the object's whole box.
check "F0 fixture: the label's and the pin's names reach left of their shapes, and the resistor's texts reach beyond its body on both sides (each: the box with its texts starts left of x=-28; the shapes start right of x=-20 -- the label's square at -1.25, the pin's arrow at -17.5; the resistor's body is 15 wide, its box with texts over 50)" \
  [list [expr {[lindex $L_ALL 0] < -28}] [lindex $L_SYM 0] [expr {[lindex $P_ALL 0] < -28}] [lindex $P_SYM 0] \
        [expr {[lindex $R_SYM 2] - [lindex $R_SYM 0]}] [expr {[lindex $R_ALL 2] - [lindex $R_ALL 0] > 50}]] \
  {1 -1.25 1 -17.5 15.0 1}
# (a press ON an object is a click on it, and the drag that follows moves it: a
# rectangle starts on empty canvas)
check "F0b ...a click on the label's name hits the label, as it always did, and every point a drag below starts from hits nothing" \
  [list [lindex [xschem object_at -20 0] 0] \
        [lmap {x y} {-12 24  -24 124  338 45  312 45  -28 -14  -6 -14  6 10} { xschem object_at $x $y }]] \
  {instance {{} {} {} {} {} {} {}}}

# =============================================================================
# S — the editor's own selection rectangle
# =============================================================================
check "S1 A LEFTWARD DRAG ACROSS THE NAME OF A NET LABEL SELECTS THE LABEL: from empty canvas below the name to above it, left of the label's square and clear of the wire -- the label is selected, and nothing else" \
  [drag -12 24 -28 -4] {l1}
check "S2 ...and so is a schematic pin, across its name" \
  [drag -24 124 -40 96] {p1}
check "S3 A DEVICE IS STILL CROSSED BY ITS BODY ONLY: a leftward drag across the resistor's value text, right of its body, selects nothing; the same drag across its body selects it" \
  [list [drag 338 45 318 -14] [drag 312 45 296 20]] {{} R1}
check "S4 THE RULE FOR A RECTANGLE THAT MUST HOLD THE OBJECT IS AS IT WAS: a box over the label's name dragged to the RIGHT selects nothing, and one that holds the label's square selects the label" \
  [list [drag -28 -14 -12 24] [drag -6 -14 6 6]] {{} l1}
set ::select_touch 0
set off [drag -12 24 -28 -4]
set ::select_touch 1
check "S5 with select_touch off a leftward drag holds, it does not cross: the drag across the name selects nothing" $off {}
check "S6 a crossing drag that touches the label's square and not its name selects it, as before, with the wire it sits on" \
  [drag 6 10 -1 -10] {l1}

# =============================================================================
# N — the pick rectangle's question to the engine
# =============================================================================
check "N1 `xschem nets_in -touch` answers the label for a box over its name only, and the pin for one over its name; without -touch the same boxes hold nothing" \
  [list [xschem nets_in -28 -4 -12 24 -touch] [xschem nets_in -40 96 -24 124 -touch] \
        [xschem nets_in -28 -4 -12 24] [xschem nets_in -40 96 -24 124]] \
  {{{NA 0 0 instance 0}} {{INP 0 100 instance 1}} {} {}}
check "N2 ...and a box over the resistor's value text answers nothing either way: a device is not a net, and its text is not the device" \
  [list [xschem nets_in 318 -14 338 45 -touch] [xschem nets_in 318 -14 338 45]] {{} {}}

# the pick mode, with the plot queue's neighbours stood in for as in test_sod_rect_1902
set ::notices {}
if {[info commands ciw_echo] ne {}} { rename ciw_echo real_ciw_echo }
proc ciw_echo {msg args} { lappend ::notices $msg }
proc wviewer::predict_colors {token n} { return [lrange {4 5 6 7 8 9 10 11} 0 [expr {$n - 1}]] }
rename ase::ui::dp_finish ase::ui::dp_finish_real
proc ase::ui::dp_finish {key queue {qcolors {}}} { set ::plotted [list $queue $qcolors] }
xschem unselect_all
ase::ui::select_on_design K {save 0 plot 1} plot 0
update idletasks
set ::notices {}
incr ::clk 3000
event generate .drw <Motion> -x [sx -12] -y [sy 24] ; update
event generate .drw <ButtonPress-1> -x [sx -12] -y [sy 24] -time $::clk ; update
event generate .drw <Motion> -x [sx -20] -y [sy 10] -state 256 -time [incr ::clk 20] ; update
event generate .drw <Motion> -x [sx -28] -y [sy -4] -state 256 -time [incr ::clk 20] ; update
event generate .drw <ButtonRelease-1> -x [sx -28] -y [sy -4] -state 256 -time [incr ::clk 20] ; update
check "N3 THE USER'S GESTURE: in Direct Plot a real rectangle dragged to the left across the name of the net label, and nothing else, queues the label's net and colours it (the queue; the net highlighted; the sentence; nothing selected)" \
  [list $::ase::ui::sod(K,queue) [xschem netname_hilighted NA] [lindex $::notices end] [xschem get lastsel]] \
  [list v(na) 1 "ase: Direct Plot — the rectangle took 1 net: 1 trace queued" 0]
catch {ase::ui::sod_end K}
xschem unhilight_all

# an instance whose symbol is not loaded has no type to read: it is crossed by its
# shapes' box and crashes nothing
xschem remove_symbols
set unb [list [catch {drag 312 45 296 20} r] [catch {xschem nets_in -28 -4 -12 24 -touch} r2] $r2]
xschem load [file join $scratch lt.sch]
check "S7 with the symbols out of memory the crossing drag and the engine's question run without a crash, and an unbound label is no net (the drag raised nothing; the question raised nothing and answered nothing)" \
  $unb {0 0 {}}

xschem unselect_all

} err]} { puts "FATAL: $err\n$::errorInfo" ; incr fail }

if {[info commands real_ciw_echo] ne {}} {
  catch {rename ciw_echo {}}
  catch {rename real_ciw_echo ciw_echo}
}

# The completion sentinel tests/banner_rule.tcl's banner_complete requires of a
# registered case, printed only when every check passed. The verdict line stays
# last: the regression driver carries a case's last verdict line into its block.
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
