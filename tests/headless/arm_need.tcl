# arm_need.tcl -- a suite that needs an arm it is not on SAYS SO (issue 2239, card N51).
#
#   source [file join [file dirname [info script]] arm_need.tcl]
#   arm_need test_select_at {display log}      ;# before the suite's first Tk command
#
# `needs` holds `display`, `log` or both. Where the start lacks one of them the suite
# prints ONE `skip:` line that names what it needs and the armed spelling, then the
# launchers' self-skip line, and ends with exit status 0:
#
#   no display            RESULT: SKIP (no X: <suite> needs a display)
#   a display, --nolog    RESULT: SKIP (no log)
#
# `RESULT: SKIP (no log)` is the line tests/headless/run_suites.sh answers by running
# the suite once more on the same arm with a private --logdir (issue 1919), so on a
# display the rows DO run there. Before this the suites that call it died at
# their first Tk command (`invalid command name "focus"`) or at the first read of a
# log that is not there, and the launcher said NORESULT.
#
# What it does NOT excuse: a start that asked for a log (`--logdir`, or neither flag)
# and has none. That is not a missing arm; the suite goes on and its own row
# `action log open` is red. Fenced by tests/headless/test_arm_need_2239.tcl.
proc arm_need {suite needs} {
  set wants_log [expr {[lsearch -exact $needs log] >= 0}]
  set wants_x   [expr {[lsearch -exact $needs display] >= 0}]
  set spell "tests/headless/run_suites.sh [expr {$wants_log ? {--logdir } : {}}]$suite"
  if {$wants_x && [info commands winfo] eq {}} {
    puts "skip: $suite -- every row needs a display[expr {$wants_log ? { and the session log} : {}}],\
and this start has no display (--nogui, or no X); the armed spelling is: $spell"
    puts "RESULT: SKIP (no X: $suite needs a display)"
    flush stdout
    exit 0
  }
  if {$wants_log && [xschem get actionlog_filename] eq {}
      && [info exists ::cli_opt_nolog] && $::cli_opt_nolog} {
    puts "skip: $suite -- every row needs the session log, and this start asked for none\
(--nolog); the armed spelling is: $spell"
    puts "RESULT: SKIP (no log)"
    flush stdout
    exit 0
  }
}
