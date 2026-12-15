# TC9 (R12, Phase 5) — a dangling stub at a moved pin. The bad2-style shape: a moved
# component (res.sym R18 at 1360,-900; pin M=(1360,-870)) whose pin M is already served
# by the horizontal rail (1270,-870)-(1360,-870) ALSO carries a vertical stub
# (1360,-870)-(1360,-900) whose far end (1360,-900) hangs on nothing. Per the plan
# (option A) the fixture DRAWS that stub and then performs a stretch move.
#
# TURNED by issue 2326 (doc/claude/issues/2326-*.md). Until then the release-time
# move-scoped cleanup (remove_move_orphan_wires(), src/move.c) dropped the stub, and this
# suite asserted that. The cleanup could not tell a stub the move had made from a wire the
# user drew from a pin to nowhere, and removed drawn work wherever a label or a second wire
# stood at the pin. Now the grab notes which ends were free BEFORE the move, and a wire
# whose free end is one of those stays. This fixture's stub is drawn before the move, so
# its far end was free before it: it stays, and the rows below say so. What the cleanup
# still removes (a stub whose free end stood on other copper before the move and was left
# free by it) is rows S1 of
# tests/headless/test_free_end_stays_when_its_device_is_dragged_2326.tcl. The rail and the
# riser (anchored at the OUTI label) are preserved, as before.
source [file join [file dirname [info script]] fixtures.tcl]
# fluid_editing now defaults ON (0091-0096 reroute chain). This test pins the BASE
# (fluid-off) stretch mechanic it was written for; the fluid-on behavior for the same
# scene is covered by test_wireedit_20..51. See doc/claude/issues/0096 re-baseline.
uplevel #0 {set fluid_editing 0}
we_reset 1 1
we_device 1360 -900            ;# R18: pin M=(1360,-870), P=(1360,-930)
we_wire 1270 -870 1360 -870    ;# horizontal rail: serves pin M
we_wire 1270 -870 1270 -680    ;# riser
we_label 1270 -680 OUTI        ;# anchor the riser far end (a real net continuation)
we_wire 1360 -870 1360 -900    ;# dangling stub off pin M, drawn before the move (far end free)
# move the component (no-op delta): the stretch-move release cleanup runs and leaves the stub
xschem select instance 0
we_move_stretch 0 0
check "TC9 stub drawn before the move stays: its free end was free before it (issue 2326)" \
  [has_seg 1360 -900 1360 -870]
check "TC9 rail to pin M preserved"      [has_seg 1270 -870 1360 -870]
check "TC9 riser preserved"              [has_seg 1270 -870 1270 -680]
check "TC9 wire count is 3 (rail+riser+stub)" [expr {[nwires] == 3}]
we_result
