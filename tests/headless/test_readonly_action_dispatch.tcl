# GUI regression for the issue 0041 residual: the action-dispatch (keybinding) path must
# refuse a MUTATING action on a read-only buffer, while a non-mutating action still runs.
# This exercises dispatch_input_action -> action_id_mutates -> readonly_block, where
# action_id_mutates now reads the per-action `mutates` column of action_registry[]
# (callback.c) instead of a hand-maintained allowlist. The two actions driven here are
# C-BACKED (prop.toggle_ignore via Shift+T, sym.attach_net_labels via Shift+H): they do
# NOT go through the scheduler subcommand guards, so their read-only safety depends solely
# on the mutates flag -- making this the direct test of that flag.
#
# Needs a real X display (WSLg ok); has no meaning under --nogui. The read-only refusal
# pops a modal dialog, so tk_messageBox is stubbed to auto-dismiss.
#   REPO=<repo> src/xschem --rcfile tests/headless/minrc --pipe -q --nolog \
#       --script tests/headless/test_readonly_action_dispatch.tcl
# issue 2239 (card N51): on an arm without what it needs this suite says so and ends
# (tests/headless/arm_need.tcl); it used to die at the next line and the launcher said NORESULT.
source [file join [file dirname [info script]] arm_need.tcl]
arm_need test_readonly_action_dispatch {display}
# the stall bound of every registered suite that reaches the event loop (row W20h of
# test_suite_watchdog_1403): scratch.tcl arms the watchdog; nothing else of it is used here.
source [file join [file dirname [info script]] scratch.tcl]
proc tk_messageBox {args} { return ok }
update idletasks
focus -force .drw
update idletasks
# REPO env override kept for the documented invocation; default derives from the
# script location so full_audit (which sets no REPO) doesn't die with a blocking
# "can't read env(REPO)" popup.
if {![info exists env(REPO)]} {
  set env(REPO) [file normalize [file join [file dirname [info script]] .. ..]]
}
set sch $env(REPO)/xschem_library/examples/Q1.sch
set fail 0 ; set npass 0
proc check {name ok detail} { global fail npass; if {$ok} { puts "ok:   $name $detail"; incr npass } else { puts "FAIL: $name $detail"; incr fail } }

# ISSUE 2217: this check edits a cell OF THE TREE in memory. With the autosave on, the first
# edit wrote xschem_library/examples/Q1~.sch beside it and the check ended with the edit
# unsaved: the file stayed (git does not show it), and an xschem that opens Q1.sch there by
# hand offers it as unsaved work. So the autosave is off before the first load; rows
# X2217-Q1 and X2217-Q3 of test_no_untitled_litter hold this line and what it is for.
set ::autosave_backup 0

# CONTROL: Shift+T -> prop.toggle_ignore (C-backed, mutates) on a WRITABLE buffer must mutate
xschem load $sch
xschem select_all
set m0 [xschem get modified]
event generate .drw <Shift-Key-T>; update idletasks
check "control: toggle_ignore mutates writable" [expr {$m0 == 0 && [xschem get modified] == 1}] "(modified $m0 -> [xschem get modified])"

# TREATMENT: same key on a READ-ONLY buffer must NOT mutate
xschem load $sch
xschem set readonly 1
xschem select_all
event generate .drw <Shift-Key-T>; update idletasks
check "treatment: toggle_ignore refused read-only" [expr {[xschem get modified] == 0}] "(modified=[xschem get modified])"

# TREATMENT: Shift+H -> sym.attach_net_labels (C-backed, mutates) on read-only must NOT mutate
xschem load $sch
xschem set readonly 1
xschem select_all
event generate .drw <Shift-Key-H>; update idletasks
check "treatment: attach_labels refused read-only" [expr {[xschem get modified] == 0}] "(modified=[xschem get modified])"

# NON-MUTATING action must still run on read-only: Shift+Z -> view.zoom_in
set z0 [xschem get zoom]
event generate .drw <Shift-Key-Z>; update idletasks
check "treatment: zoom_in (non-mutating) still works read-only" [expr {[xschem get zoom] != $z0}] "(zoom $z0 -> [xschem get zoom])"

if {$fail == 0} { puts "ACTION_READONLY_TEST_PASS" } else { puts "ACTION_READONLY_TEST_FAIL ($fail)" }
# issue 2239: beside the suite's own word (tests/headless/test_readonly_action_dispatch.sh reads it), the
# gate's banner and `RESULT:` last: tests/headless/run_suites.sh said NORESULT on every arm without them.
if {$fail == 0} { puts "OVERALL: ok ($npass checks)" ; puts "RESULT: ALL PASS ($npass checks)" } else { puts "OVERALL: notok" ; puts "RESULT: $fail FAILED ($npass passed)" }
after 100
exit
