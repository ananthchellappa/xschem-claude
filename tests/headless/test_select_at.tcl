# `xschem select_at <x> <y> [add] [nodraw]` — replayable click-select
# (doc/claude/specs/select_at.md, issue 0005). A coordinate hit-select is the
# replayable form of a mouse click: replaying the logged `select_at x y` re-runs
# find_closest_obj() and reselects the same object. Interactive clicks funnel
# through select_object() and log the same line.
#
# Needs X + --logdir (established action-log harness) -> registered in
# full_audit.sh logdir_tests. It reads no file of the tree and runs from any working folder:
#   tests/headless/run_suites.sh --logdir test_select_at
# Without the flag the FIRST check ("action log open") reds and SA5/SA6b/SA7b/SA8b
# fall with it -- 5 FAILED, for want of a log rather than for want of the
# behaviour. That is what issue 0415 was: this file was absent from logdir_tests.
#
# RED-first: on a build without select_at, the command throws (caught -> FAIL)
# and the interactive funnel logs nothing (assert fails) -- every SA check reds.

# issue 2239 (card N51): on an arm without what it needs this suite says so and ends
# (tests/headless/arm_need.tcl); it used to die at the next line and the launcher said NORESULT.
source [file join [file dirname [info script]] arm_need.tcl]
arm_need test_select_at {display log}
# the stall bound of every registered suite that reaches the event loop (row W20h of
# test_suite_watchdog_1403): scratch.tcl arms the watchdog; nothing else of it is used here.
source [file join [file dirname [info script]] scratch.tcl]
# issue 2239: this suite edits the untitled sheet and ends without a save. With the autosave on
# that left `untitled~.sch` in the startup folder, which one display lane of the whole regression
# shares between its cases: row G1 of test_no_untitled_litter went red after it. The autosave is
# off before the first edit; the suite is in that suite's list `guarded`.
set ::autosave_backup 0
update idletasks
focus -force .drw
update idletasks

set ::fails 0 ; set ::npass 0
proc check {name ok {detail {}}} {
  puts "[expr {$ok ? {ok:  } : {FAIL:}}] $name $detail"; flush stdout
  if {!$ok} { incr ::fails } else { incr ::npass }
}
proc loglines {} {
  set fn [xschem get actionlog_filename]
  if {$fn eq {} || ![file exists $fn]} { return {} }
  set fd [open $fn r]; set body [read $fd]; close $fd
  return [split [string trimright $body \n] \n]
}
proc newlines {n0} { lrange [loglines] $n0 end }
proc has_select_at {n0} { expr {[lsearch -glob [newlines $n0] {xschem select_at *}] >= 0} }
# ⚠ A `select_at` LINE IS NOT IN THE FILE YET WHEN THE STASH RETURNS. It sits in
# the one-action HOLDING AREA (doc/claude/specs/action_log_absorb.md, the
# `actionlog_pending` single slot) so that a following outcome command -- descend
# is the only consumer today -- can ABSORB it and log the stable result instead of
# the coordinate gesture. It reaches the file when the NEXT log_action flushes it.
# So a row that reads the log right after a click must flush FIRST. `set cadsnap
# <the same value>` is the flush: it logs a line and touches no selection.
# ⚠ SA5 AND SA7b USED TO OMIT THIS AND PASSED BY ACCIDENT -- what they read was
# the PREVIOUS row's held line, flushed by the very stash they were testing. Issue
# 1620 gave `xschem unselect_all` a log line of its own; the held line then flushed
# one step earlier, and both rows went to {}. The product was right and the rows
# were reading one operation behind, which is exactly the failure a "read the last
# line of the log" technique produces. SA8b already did it correctly and is the
# model. Nothing about the absorb buffer changed.
proc log_flush {} { uplevel #0 {xschem set cadsnap $cadsnap} }
# schematic -> screen pixel: screen = (sch + origin) / zoom
proc sch_to_screen {sx sy} {
  set xo [xschem get xorigin]; set yo [xschem get yorigin]; set z [xschem get zoom]
  return [list [expr {int(($sx + $xo)/$z)}] [expr {int(($sy + $yo)/$z)}]]
}

check "action log open" [expr {[xschem get actionlog_filename] ne {}}]

# --- fixture: two known wires at known schematic coordinates (wires hit-test
# cleanly anywhere along the segment, unlike a symbol whose body is offset). -----
xschem clear force
xschem wire 0 0 200 0        ;# wire A, hit mid-segment at (100,0)
xschem wire 0 100 200 100    ;# wire B, hit mid-segment at (100,100)
xschem unselect_all
xschem redraw
update idletasks
set AX 100; set AY 0
set BX 100; set BY 100
check "fixture: 2 wires placed, nothing selected" \
  [expr {[llength [xschem selection]] == 0}] "(sel=[xschem selection])"

# --- SA1: command hits the object at its coordinate; return row = selection row
set rc [catch {xschem select_at $AX $AY} out]
check "SA1 select_at returns a hit row" \
  [expr {$rc == 0 && [llength $out] == 4 && [lindex $out 0] eq {wire}}] "(rc=$rc out={$out})"
# select_at returns a BARE single row; `selection` wraps each row in braces, so
# compare against the unwrapped single selection row.
check "SA1b return row matches the (unwrapped) xschem selection row" \
  [expr {$rc == 0 && [lindex [xschem selection] 0] eq $out}] "(sel=[xschem selection])"

# --- SA2: default REPLACES; `add` AUGMENTS ------------------------------------
catch {xschem select_at $BX $BY}                ;# select wire B
catch {xschem select_at $AX $AY}                ;# default => replaces with A
check "SA2 default mode replaces selection (1 selected)" \
  [expr {[llength [xschem selection]] == 1}] "(sel=[xschem selection])"
catch {xschem select_at $BX $BY add}            ;# add => now 2 selected
check "SA2b add mode augments selection (2 selected)" \
  [expr {[llength [xschem selection]] == 2}] "(sel=[xschem selection])"

# --- SA3: miss (empty space) selects nothing, returns "" ----------------------
xschem unselect_all
set rc [catch {xschem select_at 5000 5000} out]
check "SA3 miss returns empty, nothing selected" \
  [expr {$rc == 0 && $out eq {} && [llength [xschem selection]] == 0}] "(rc=$rc out={$out})"

# --- SA4: nodraw headless-safe, still updates selection ------------------------
xschem unselect_all
set rc [catch {xschem select_at $AX $AY nodraw} out]
check "SA4 nodraw selects without drawing" \
  [expr {$rc == 0 && [llength [xschem selection]] == 1}] "(rc=$rc)"

# --- SA5: command self-logs `xschem select_at x y` ----------------------------
xschem unselect_all
set n0 [llength [loglines]]
catch {xschem select_at $AX $AY}
log_flush                                       ;# the held line reaches the file
set logged [lsearch -inline -glob [newlines $n0] {xschem select_at *}]
check "SA5 command self-logs select_at" [string match {xschem select_at *} $logged] "(line={$logged})"

# --- SA6: replay round-trip: source the logged line -> same object reselected --
set target [xschem selection]
xschem unselect_all
check "SA6a cleared before replay" [expr {[llength [xschem selection]] == 0}] {}
catch {eval $logged}                            ;# replay the exact logged command
check "SA6b replay reselects the same object" \
  [expr {[xschem selection] eq $target}] "(want={$target} got={[xschem selection]})"

# --- SA7: a REAL click (via xschem callback) logs select_at at the funnel ------
xschem unselect_all
xschem redraw; update idletasks
set n0 [llength [loglines]]
lassign [sch_to_screen $AX $AY] mx my
xschem callback .drw 4 $mx $my 0 1 0 0        ;# ButtonPress   b1
xschem callback .drw 5 $mx $my 0 1 0 256      ;# ButtonRelease b1 (no motion)
update idletasks
check "SA7a interactive click selected the instance" \
  [expr {[llength [xschem selection]] >= 1}] "(sel=[xschem selection] screen=$mx,$my)"
log_flush                                       ;# the held line reaches the file
check "SA7b interactive click logged select_at" [has_select_at $n0] "(new=[newlines $n0])"

# --- SA8: interactive SHIFT-click AUGMENTS and logs the ` add` marker ----------
xschem unselect_all
xschem redraw; update idletasks
lassign [sch_to_screen $AX $AY] amx amy
xschem callback .drw 4 $amx $amy 0 1 0 0        ;# plain press on wire A
xschem callback .drw 5 $amx $amy 0 1 0 256      ;# release -> A selected
update idletasks
set n0 [llength [loglines]]
lassign [sch_to_screen $BX $BY] bmx bmy
xschem callback .drw 4 $bmx $bmy 0 1 0 1        ;# ShiftMask (1) on press -> augment
xschem callback .drw 5 $bmx $bmy 0 1 0 257      ;# Button1Mask|ShiftMask on release
update idletasks
check "SA8a shift-click augments selection (2 selected)" \
  [expr {[llength [xschem selection]] == 2}] "(sel=[xschem selection])"
# the shift-click line sits in the one-action holding area (absorb spec) until
# the NEXT logged action flushes it; `set cadsnap <same>` logs a line without
# touching the selection.
xschem set cadsnap $cadsnap
check "SA8b shift-click logs 'select_at ... add'" \
  [expr {[lsearch -glob [newlines $n0] {xschem select_at * add -pick *}] >= 0}] "(new=[newlines $n0])"
# issue 2250: with no crosshair standing for the pointer the line of a click goes on with the pick
# distance of the view, after `add`

# issue 2239: the gate's own banner (a whole line `OVERALL: ok (<n> checks)`), then `RESULT:` last.
if {$::fails} {
  puts "OVERALL: notok"
  puts "RESULT: $::fails FAILED ($::npass passed)"
} else {
  puts "OVERALL: ok ($::npass checks)"
  puts "RESULT: ALL PASS ($::npass checks)"
}
exit [expr {$::fails ? 1 : 0}]
