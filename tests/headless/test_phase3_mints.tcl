# Phase 3 slice A: the 14 silent (empty-command) Layer A ids get minted
# subcommands -- `xschem scroll|pan|snap|toggle_*` -- whose bodies are the SAME
# C functions the bound chords run (view_pan_dir/view_scroll_dir/
# view_snap_change/toggle_*_cmd, callback.c), and the csv command column now
# carries them, so the dispatch logs a replayable line. Checks:
#   1. each subcommand's behavior (origin/var deltas, exact inverses)
#   2. a bound chord fires -> the canonical command lands in the log
#   3. the logged line replays through the same code (re-source = same delta)
# Run under X with --pipe and --logdir:
#   ./src/xschem --pipe -q --logdir $(mktemp -d) \
#       --script tests/headless/test_phase3_mints.tcl
update idletasks
focus -force .drw
update idletasks

proc check {name ok} {
  puts "[expr {$ok ? {ok:  } : {FAIL:}}] $name"
  flush stdout
  if {!$ok} {incr ::fails}
}
set ::fails 0

proc loglines {} {
  set fd [open [xschem get actionlog_filename] r]
  set body [read $fd]; close $fd
  return [split [string trimright $body \n] \n]
}
proc origin {} { list [xschem get xorigin] [xschem get yorigin] }
# float compare: the scroll/pan arithmetic leaves last-ULP residue
proc near {a b} { expr {abs($a - $b) < 1e-9 * (abs($a) + abs($b) + 1)} }
proc origin_near {o} {
  lassign $o ex ey
  expr {[near [xschem get xorigin] $ex] && [near [xschem get yorigin] $ey]}
}

# the two netlist/pixmap toggles pop an alert_ dialog (real GUI behavior kept
# verbatim); stub it so the smoke and the replay don't block
proc alert_ {txt {pos {}} {nowait 0} {yesno 0}} {}

check "action log open" [expr {[xschem get actionlog_filename] ne {}}]
xschem load xschem_library/examples/nand2.sch

# --- 1. subcommand behavior: exact inverses restore the origin --------------
set o0 [origin]
xschem scroll up; xschem scroll down; xschem scroll left; xschem scroll right
check "scroll up/down/left/right cancel out" [origin_near $o0]
xschem scroll up
check "scroll up moves the origin" [expr {![origin_near $o0]}]
xschem scroll down

xschem pan up; xschem pan down; xschem pan left; xschem pan right
check "pan dirs cancel out" [origin_near $o0]

# numeric form: shift by (dx, dy) schematic units
lassign $o0 x0 y0
xschem pan 50 -30
check "pan dx dy shifts origin exactly" \
  [origin_near [list [expr {$x0+50}] [expr {$y0-30}]]]
xschem pan -50 30
check "pan -dx -dy restores origin" [origin_near $o0]

check "scroll rejects a bad direction" [catch {xschem scroll sideways}]
check "pan rejects a bad direction" [catch {xschem pan sideways}]

set s0 $cadsnap
xschem snap half
check "snap half halves cadsnap" [expr {$cadsnap == $s0 / 2.0}]
xschem snap double
check "snap double restores cadsnap" [expr {$cadsnap == $s0}]
check "snap rejects a bad arg" [catch {xschem snap quarter}]

set v0 $enable_stretch
xschem toggle_stretch
check "toggle_stretch flips enable_stretch" [expr {$enable_stretch != $v0}]
xschem toggle_stretch

set v0 $netlist_show
xschem toggle_show_netlist
check "toggle_show_netlist flips netlist_show" [expr {$netlist_show != $v0}]
xschem toggle_show_netlist

set v0 $orthogonal_wiring
xschem toggle_orthogonal_wiring
check "toggle_orthogonal_wiring flips the var" [expr {$orthogonal_wiring != $v0}]
xschem toggle_orthogonal_wiring

xschem toggle_draw_pixmap; xschem toggle_draw_pixmap   ;# flip + restore, no error
check "toggle_draw_pixmap runs" 1

# --- 2. Layer A: bound chords now log the canonical command -----------------
# chord -> expected line (from the C binding table: arrows, Shift/Ctrl wheel,
# g/G/y/A/$). Fire through `xschem callback`, the real dispatch path.
proc fire_key {keysym state} { xschem callback .drw 2 200 200 $keysym 0 0 $state; update idletasks }
proc fire_wheel {button state} { xschem callback .drw 4 200 200 0 $button 0 $state; update idletasks }

# issue 2327: the key A changes a setting that the menu bar shows (Simulation > `Show netlist
# after netlist command`), and such a key writes the setting's line with the value it leaves,
# not the switch `xschem toggle_show_netlist` this row named before (a script's call of that
# command writes what it wrote: test_toggle_editmode_log.tcl).
set ::netlist_show 0
foreach {desc cmd fire} {
  "Up arrow"    {xschem scroll up}              {fire_key 65362 0}
  "Shift+wheel" {xschem pan left}               {fire_wheel 4 1}
  "key A"       {set ::netlist_show 1}          {fire_key 65 0}
  "key \$"      {xschem toggle_draw_pixmap}     {fire_key 36 0}
} {
  set n0 [llength [loglines]]
  eval $fire
  check "$desc logs '$cmd'" [expr {[lsearch -exact [loglines] $cmd] >= $n0}]
}
# The snap chords are no longer part of the loop above. Two reasons, both real:
#   1. keysyms 103 ('g') / 71 ('G') were UNBOUND when the snap/grid actions became
#      opt-in (doc/claude/specs/keybind_snap_grid_actions.md) -- these two rows
#      asserted a binding that no longer exists and had been failing ever since.
#      The shipped chord is now Alt+Up / Alt+Down, installed by cadence_style_rc
#      (65362/65364 + Mod1Mask), so bind them here to drive the same dispatch.
#   2. view_snap_change self-logs the ABSOLUTE resolved value, exactly like the
#      'y' / toggle_stretch case below: `xschem set cadsnap <new>`, never the
#      replay-fragile relative `xschem snap half|double` (the 0066 cadsnap rule).
#      The relative csv log_cmd copy dedups through the dispatch gate.
# Full coverage of the chords themselves lives in test_snap_bindkeys.tcl.
xschem bind key 65362 alt canvas view.snap_double
xschem bind key 65364 alt canvas view.snap_half
xschem set cadsnap 10
set n0 [llength [loglines]]
fire_key 65362 8                             ;# Alt+Up  -> 20
set added [lrange [loglines] $n0 end]
check "Alt+Up logs absolute 'xschem set cadsnap 20'" \
  [expr {[lsearch -exact $added {xschem set cadsnap 20}] >= 0}]
set n0 [llength [loglines]]
fire_key 65364 8                             ;# Alt+Down -> 10
set added [lrange [loglines] $n0 end]
check "Alt+Down logs absolute 'xschem set cadsnap 10'" \
  [expr {[lsearch -exact $added {xschem set cadsnap 10}] >= 0}]
check "snap chords do NOT log the relative 'xschem snap half|double'" \
  [expr {[lsearch -exact [loglines] {xschem snap half}] < 0 &&
         [lsearch -exact [loglines] {xschem snap double}] < 0}]
xschem unbind key 65362 alt canvas
xschem unbind key 65364 alt canvas
# key 'y' -> edit.toggle_stretch now self-logs the ABSOLUTE resolved state (atom 16 /
# 0062 tail): `xschem set enable_stretch <new>`, NOT the replay-fragile relative
# `xschem toggle_stretch` (which lands on the opposite value when replayed from a
# different start). The relative csv log_cmd copy dedups via the dispatch gate.
set exp [expr {!$enable_stretch}]          ;# value AFTER the flip the key performs
set n0 [llength [loglines]]
fire_key 121 0
set added [lrange [loglines] $n0 end]      ;# search the NEW tail: the absolute form recurs earlier
check "key y logs absolute 'xschem set enable_stretch $exp'" \
  [expr {[lsearch -exact $added "xschem set enable_stretch $exp"] >= 0}]
check "key y does NOT log the relative 'xschem toggle_stretch'" \
  [expr {[lsearch -exact [loglines] "xschem toggle_stretch"] < 0}]
# key 76 ('L') was rebound from edit.toggle_orthogonal_wiring to tools.insert_line
# (add_wire_label.md); insert_line starts a line-draw mode and logs no canonical command, so it
# is no longer a chord->log case here (toggle_orthogonal_wiring still has its direct-call check).
# undo the toggles the chords flipped (pairs: snap half+double cancel already)
xschem toggle_stretch; xschem toggle_show_netlist
xschem toggle_draw_pixmap
xschem scroll down; xschem pan right

# --- 3. replay: a logged line re-applies the same relative step -------------
set n0 [llength [loglines]]
fire_key 65362 0                       ;# Up arrow
set line [lindex [loglines] $n0]
set o1 [origin]
eval $line                             ;# replay the logged command
lassign $o1 x1 y1
lassign [origin] x2 y2
set dy1 [expr {[lindex $o1 1] - [lindex $o0 1]}]
check "replayed scroll line applies the same delta" \
  [expr {[near $x2 $x1] && [near [expr {$y2 - $y1}] $dy1]}]

check "log file is source-able" \
  [expr {![catch {uplevel #0 [list source [xschem get actionlog_filename]]} err]}]

catch {destroy .ciw}; update
puts [expr {$::fails == 0 ? "RESULT: ALL PASS" : "RESULT: $::fails FAILED"}]
flush stdout
exit [expr {$::fails != 0}]
