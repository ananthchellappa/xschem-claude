# Action-log Layer B: right-click context-menu picks are recorded in the log.
# context_menu_action (callback.c) reads an int retval from the `context_menu`
# Tcl proc, switches it to a C action, and then logs the equivalent command
# (replayable), a '#' marker (dialog / object-ref gap), or nothing (gesture
# starts, deferred to Layer C). We test at that retval seam: stub `context_menu`
# to return a chosen pick, fire a Button3 release (the trigger), inspect the log.
# Run under X with --pipe and --logdir:
#   ./src/xschem --pipe -q --logdir $(mktemp -d) \
#       --script tests/headless/test_context_menu_log.tcl
# issue 2239 (card N51): on an arm without what it needs this suite says so and ends
# (tests/headless/arm_need.tcl); it used to die at the next line and the launcher said NORESULT.
source [file join [file dirname [info script]] arm_need.tcl]
arm_need test_context_menu_log {display log}
# the stall bound of every registered suite that reaches the event loop (row W20h of
# test_suite_watchdog_1403): scratch.tcl arms the watchdog; nothing else of it is used here.
source [file join [file dirname [info script]] scratch.tcl]
update idletasks
focus -force .drw
update idletasks
# The load-recent row opens a sheet. Where an autosave file stands beside a sheet, newer than
# it (left by a session that edited it and ended without a save), a load on a display asks
# `Recover unsaved changes?` in a box. This suite loaded the TREE's nand2.sch, and after a
# run of test_gesture_end_log (which left nand2~.sch beside it) it waited on that box until
# its timeout. The question is not this suite's subject: with the autosave off a load does
# not ask. The row now loads a COPY of the sheet with such a file planted beside it, so the
# case is proved here and nothing of the tree is opened
# (doc/claude/left_1915_batch/receipts/R12-RB-fix.md, "The chain's timeout").
set ::autosave_backup 0

proc check {name ok} {
  puts "[expr {$ok ? {ok:  } : {FAIL:}}] $name"
  if {!$ok} {incr ::fails} else {incr ::npass}
}
set ::fails 0 ; set ::npass 0

proc loglines {} {
  set fd [open [xschem get actionlog_filename] r]
  set body [read $fd]; close $fd
  return [split [string trimright $body \n] \n]
}
# choose context-menu pick N, then fire a Button3 release (ButtonRelease=5,
# state=Button3Mask=1024) at 100,100 -- the path that calls context_menu_action
proc ctxpick {n} {
  proc context_menu {} "return $n"
  xschem callback .drw 5 100 100 0 3 0 1024
  update idletasks
}

check "action log open" [expr {[xschem get actionlog_filename] ne {}}]

# 1) a replayable command: copy (retval 15) -> "xschem copy". copy on an empty
#    selection is a safe no-op, but the PICK is still recorded as its command.
set n0 [llength [loglines]]
ctxpick 15
check "copy pick logs 'xschem copy'" \
  [expr {[lsearch -exact [loglines] {xschem copy}] >= $n0}]

# 2) a non-replayable marker: descend (retval 12). `xschem descend` does NOT
#    match the case (descend_schematic(0,1,1,1) vs the subcommand's 0,0), and
#    descend needs an object reference (issue 0005) -> '#' marker, not a command.
set n0 [llength [loglines]]
ctxpick 12
set lines [loglines]
check "descend pick logs a '# ' marker" \
  [expr {[lsearch -glob $lines {# context-menu: descend*}] >= $n0}]
check "descend pick logs NO xschem command" \
  [expr {[lsearch -glob $lines {xschem descend*}] < 0}]

# 3) a gesture-start: place wire (retval 2) -> NOTHING logged in Layer B (its
#    replayable form is the gesture END, Layer C). Clean up the wire mode after.
set n0 [llength [loglines]]
ctxpick 2
check "gesture-start (place wire) logs no line" [expr {[llength [loglines]] == $n0}]
xschem abort_operation
update idletasks

# 4) dynamic command: load recent (retval 9) records the RESOLVED filename, not
#    the $tctx::recentfile lookup. Point it at the real fixture so the load
#    succeeds and is replayable.
set fixdir [file dirname [xschem get actionlog_filename]]
set fix [file normalize [file join $fixdir nand2.sch]]
# issue 2239: every file of the tree is found from this script's own place, never from the
# working folder: the whole regression starts a display case from tests/ with a relative
# script path, and from there `xschem_library/...` names nothing.
file copy -force [file normalize [file join [file dirname [info script]] .. .. xschem_library examples nand2.sch]] $fix
file copy -force $fix [file join $fixdir nand2~.sch]          ;# an autosave beside it ...
file mtime $fix [expr {[clock seconds] - 3600}]               ;# ... newer than the sheet
file mtime [file join $fixdir nand2~.sch] [clock seconds]     ;# (a copy keeps its source's time)
set tctx::recentfile [list $fix]
set n0 [llength [loglines]]
ctxpick 9
check "load-recent logs resolved 'xschem load {<file>}'" \
  [expr {[lsearch -exact [loglines] "xschem load {$fix}"] >= $n0}]
check "the sheet with an autosave file beside it was opened without a question (as saved; the file is left)" \
  [expr {[xschem get schname] eq $fix && [xschem get modified] == 0 && [file exists [file join $fixdir nand2~.sch]]}]

# 5) the whole file stays source-able (commands + '#' comments only)
check "log file is source-able" \
  [expr {![catch {uplevel #0 [list source [xschem get actionlog_filename]]} err]}]

# clean RAIL teardown (issue 0002): drop the auto-opened CIW before exit
catch {destroy .ciw}; update

# issue 2239: the gate's own banner (a whole line `OVERALL: ok (<n> checks)`), then `RESULT:` last.
puts [expr {$::fails == 0 ? "OVERALL: ok ($::npass checks)" : "OVERALL: notok"}]
puts [expr {$::fails == 0 ? "RESULT: ALL PASS ($::npass checks)" : "RESULT: $::fails FAILED ($::npass passed)"}]
flush stdout
exit [expr {$::fails != 0}]
