# 2120 — The pick of Results > `Select…` is a line of the session log

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=2`

Item F of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`replay-of-a-session-with-results-select-does-not-end-on-the-sessions-strips` of the round's
decision page, answered by the user on 2026-12-09 with `log-select` ("Write the pick of
Results > `Select…` into the log. A replay then reads the same result at each Ctrl-R"). First
written down as defect card D1 of item V of the tenth round and in issue 2085, Limits. The
receipt is `doc/claude/left_1915_batch/receipts/R11-F-fix.md`; the probes and their logs are
in `/home/analog/gbs15/R11/F/`. Suite: `tests/headless/test_results_select_is_logged_2120.tcl`
(registered, both lists).

## What a user did and saw

In the Waveforms window: a typed X, a zoom, Results > `Select…` of the AC analysis, Ctrl-R,
`u`, `u`, Shift-u, a typed X, `Select…` of the transient, Ctrl-R, `u`. The session was right.
Its log held a line for each Ctrl-R (`wviewer::reload ...`) and none for the two picks, only
comments. Tools > `Replay action log...` on a viewer built the same way read, at each Ctrl-R,
whatever was selected then, and ended on other strips and other undo steps than the session.

## What it does now

A pick that is taken writes one line, before the Ctrl-R that reads it:

    ase::ui::rsel_replay <session> <results file> <analysis> <kind of row>

and that line, given again, makes the same pick with no dialog. The replay of the session
above ends on the session's strips, on its data in view and with its undo steps. A saved
result (`saved`), the last run (`lastrun`) and a file picked by its path (`path`) are written
the same way.

- A pick that was refused (a file that is not there) or given up writes nothing.
- A result that is gone when the line is given again is no error. One sentence in the Command
  window says so and the replay goes on with the result in view:
  `ase: the replay did not select the result 'nothere.raw' again (No such result file 'nothere.raw' — nothing was selected); it goes on with the result that is in view, and Results > Select picks another.`
- The line of a session that is not open reads nothing into the window in front; the same
  sentence says `(its ASE-L session is not open)`.
- A log written before this change has no such line and replays as it did.

The line shows in the Command window when the pick is made, as every logged action does.

## The cause

`ase::ui::rsel_commit` (`src/ase_window.tcl`), where the `Select` button, a double click and
Return in the path entry all end, said its sentences through the notice channel (`#=`
comments in the log) and wrote no replayable line.

Now it writes the line through the log's seam (`ase::ui::log_action`) for a pick that the
engine took, and `ase::ui::rsel_replay` makes the pick again from the line: it arms the row
(`ase::ui::rsel_arm`) and commits it (`ase::ui::rsel_commit`), which need no dialog.

## Limits

- The line names the results file by its full path. A log replayed where that file is not
  (another machine, a run directory since removed) says the sentence above for each pick.
- The line is the session's: a replay in an xschem where that ASE-L session is not open says
  the sentence and selects nothing.
- With the dialog Results > `Select…` open at the replay, the line fills its path entry and
  its lists move, as a pick by hand does.
- What the Waveforms window shows after the pick is Ctrl-R's and the plot button's, as before
  (issue 1780): the line selects, it plots nothing.

## Open (the user's to decide)

1. The pick now adds its line to the Command window at every `Select`. Keep it there (as the
   run directory's and the plot destination's lines are), or write it to the log file alone?
2. The wording of the sentence for a result that is gone at a replay.
