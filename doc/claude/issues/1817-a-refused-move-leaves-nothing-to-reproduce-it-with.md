# 1817 — a refused move leaves nothing to reproduce it with

**STAMP:** `v1 claim=fixed tree=355bec419 stamped=2026-11-30 fix=taken open=0`

The user (2026-11-30): "For move-refused (currently the biggest complaint because it's mostly wrong) can
you include ability to capture info for debug using the debug-fluid-trace-turn-on thing? That way I can
hand you a test-case and you can figure out what is going on."

## Before

The FLUID trace said that a move was refused and never which net, label or pin was the problem: the
reasons went to stderr only, which a windowed launch sends to /dev/null. It did not hold the sheet, the
symbols, the selection or the anchor of the move.

## Now

While the trace is on, a refused move, or one with a wire held in place, writes a folder beside the log,
`<log without .log>_refused_<n>`: `before.sch`, `attempted.sch`, `symbols/`, `trace.log` (this move's part),
`why.txt` and `case.tcl`. The CIW line names the folder. `case.tcl` makes the same move again in a fresh
process, from the folder's own sheet and symbols, and says whether the verdict, the reasons and the
geometry are the recorded ones. Which moves are refused is not changed, and with the trace off nothing
runs but the line that says how to get a case.

`before.sch` is the sheet as it is in memory, so a wire split at its attachment points stays split (a save
joins it). A replay loads it that way too.

Code: `fluid_move_said()` and the block before it in `src/move.c`, `src/fluid_case.tcl`. Fence:
`tests/headless/test_fluid_capture_1817.tcl`. How to use a case: WIRING.md §0 rule 12.
