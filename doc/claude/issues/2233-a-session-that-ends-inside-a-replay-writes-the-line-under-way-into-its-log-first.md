# 2233 — A session that ends inside a replay writes the line under way into its log first

**STAMP:** `v1 claim=fixed tree=971122bfe stamped=2026-12-14 fix=taken open=0`

Item RA of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card `older-a-session-that-ends-inside-a-replay-leaves-nothing-of-the-replay-in-its-own-log`,
option `write-first` ("Where the Quit is about to end xschem, write the line that is under
way into the log first"); card JD-O1 of the first batch's join (`R12-JOIN-JD.md`), issue
2169's Limits. Older than the round. Receipt:
`doc/claude/left_1915_batch/receipts/R12-RA-fix.md`. Suite:
`tests/headless/test_session_ending_in_replay_writes_line_2233.tcl`.

## What a designer did and saw

A file given to Tools > `Replay action log...`, or typed as `replay_action_log_run <file>`,
whose quit line goes through (nothing to ask, or the box answered `Yes` or `No`) ends xschem
inside that line. The Command window and the menu write a line into the session's log when
its command comes back, and here it never came back; the Quit's own line is not written from
inside a replay. The session's log held neither: given again, that log did not do what the
file had done and did not end.

## What it does now

Where the Quit that a quit line asked is about to end xschem, the line under way is written
into the session's log first, as the Command window writes a typed `exit` before it runs it:

- typed in the Command window: the line as it was typed (`replay_action_log_run <file>`,
  and the older `replay_action_log <file>` of issue 2229);
- Tools > `Replay action log...`: the door's own command with the file the chooser gave,
  `replay_action_log_run <file>` (a Tcl list: a path with a blank is in braces). The menu
  entry's own command, `replay_action_log_dialog`, names no file: written first, it made
  the log, given again, open a chooser with nobody to answer it (the second reader's
  measure of the first pass).

The Quit's own line is still not written. A replay of that log runs the file again and asks
its Quit again (the card's own word), on the three roads.

Measured in a second xschem that writes its own log and really ends: the typed line, the
menu, the older typed command, a file with nothing to ask about; then the log of the first
of them given again in a fresh xschem through the door: the file's wire is drawn, the Quit
asks once, `No` ends xschem at the quit line, and the saved bench is as the session left it.
After `Cancel` the line is written by its wrapper as before, once. In the start as typed
(`./sky130A/run.sh <bench> --norecent`, off screen): the log of a session ended by `n`
at the box of the menu's replay ends with `replay_action_log_run <the file chosen>`.

(`replay_quit_write_first`, called by `replay_quit_line`; the line is noted by
`replay_quit_line_under_way` before the question is asked: `door_press_wrapper`'s word, or
for the menu entry's command the file that `replay_action_log_dialog` noted.)

## Limits

- Only where a wrapper would have written the line: the Command window and the menus. A
  replay started by a key, a script or the Execute TCL dialog writes nothing, as before.
- Without a display the quit line is not asked and runs as written (issue 2169): nothing is
  written there (no Command window, no menu), as before.
- A session ended inside a replay by something else than the file's quit line (a line
  `quit_xschem` of the file; File > `Quit Xschem` pressed by hand while a line of the
  replay waits) writes nothing of the replay, as before (by reading; no row).
- The line the menu entry writes when a replay CAME BACK is still its own command,
  `replay_action_log_dialog`, with no file (older; a replay of it opens the chooser): not
  changed here (Open 1; item R's ground).
- **The command palette's road writes no line** (measured by the closing reader, its probe
  `nm.tcl`, `THE PALETTE'S CALL`; corrected in the last pass: an earlier sentence here said
  "named the same way by reading", which was untrue). The palette runs the action as
  `by_hand replay_action_log_dialog` and calls no wrapper of the menus, so
  `door_press_wrapper` names nothing and nothing is written first: a session ended inside
  a replay begun from the palette holds no line of it, as before the batch (Open 2).
- A file whose name holds a blank, a `$`, a brace or a bracket is written as one word of
  a Tcl list and is given again (rows W8, W9; the closing reader measured nine such names).
  A name with a non-ASCII letter is not given again: the log's writer encodes such a
  letter twice, on every logged line, before and after the batch (the driver's card).

## Open (the user's to decide)

1. **Built in issue 2294** (2026-12-14). It was: OPEN (item R's ground, part 2). The line Tools > `Replay action log...` writes when its
   replay CAME BACK is the entry's command, with no file: a replay of such a log opens the
   chooser and waits for a file. Options: `name-the-file` there too, `leave`. The line
   written FIRST names the file since the repair pass (ruling 1 of `rulings13_RA.md`).
2. **Built in issue 2294** (2026-12-14). It was: OPEN, low. The door reached by the command palette writes no line when its replay ends
   the session (Limits). Options: `name-the-file` there too (the palette's run would go
   through a wrapper that `door_press_wrapper` knows), `leave`.
