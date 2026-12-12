# 2246 — The last click of a session is in the session log at every orderly end

**STAMP:** `v1 claim=fixed tree=285294a47 stamped=2026-12-12 fix=taken open=0`

Item RD of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`
(finding F11 of the second reading of item RB; an older fault). Receipt:
`doc/claude/left_1915_batch/receipts/R12-RD-fix.md`. Suite:
`tests/headless/test_log_ends_as_session_2241.tcl` (rows E; with `--logdir`; each starts a
second xschem on the saved bench).

## What a user did and saw

A click's `xschem select_at` waits for the next line of the log (so that a way down can take
it into its own line). A session whose last action was a click and that ended with no line
after it lost the click: the log given again lacked the last selection.

Measured first, at each way out: File > `Quit Xschem` and `xschem exit closewindow force`
write their own line (`xschem exit closewindow force`), and that line writes the click
before it: the click was there, once (the main window's close button takes the same road;
read, not measured). An end by Tcl's `exit` (a script's) writes no line: there the click
was missing.

## What it does now

The end of xschem writes the click that is still held (`xwin_exit()`, `src/xinit.c`, which
every orderly end passes: `log_action_flush_pending()`), once: nothing is held after it. Rows
E1 (Tcl's `exit`: the click is the log's last line) and E2 (a Quit: the click stands once,
before the Quit's line).

## Limits

- An end that is not orderly (a signal, a crash) writes nothing: the click is lost there, as
  before.
- The click is written at the end, not at the click: a reader of the log file while xschem
  runs sees it with the next line, as before.

## Open (the user's to decide)

Nothing.
