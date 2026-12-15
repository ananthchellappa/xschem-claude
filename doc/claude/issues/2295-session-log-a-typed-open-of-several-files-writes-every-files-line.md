# 2295 — Session log: a typed open of several files writes every file's line; the symbol door stops a replay

**STAMP:** `v1 claim=fixed tree=971122bfe stamped=2026-12-14 fix=taken open=0`

Item C, part 2, of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`: two older faults on the same doors, found by part 1's closing read (`/home/analog/gbs15/driver/verify14_C2.md`, F1 HIGH and F7 LOW) and given to this part by the driver. Receipt: `doc/claude/left_1915_batch/receipts/R14-C-fix.md` (`## Part 2`).

## What a user did and saw

Measured on the tree as it stood (suite `test_typed_load_of_two_files_logs_both_2295`: 8
rows red).

- In an untouched window, `xschem load <A> <B>` typed in the Command window (which gives a
  typed plain load the flag `-gui`): A fills the window, B gets a tab. The log held
  `xschem load {<A>}` alone. Given again: one tab fewer, and the next line's wire on A.
- File > `Open selected symbol in new window` (`xschem symbol_in_new_window`) at a full
  house opened nothing and wrote its live line; a log whose line opened the symbol, given
  again at a full house, went on and drew the next line's wire on the bench.

## What it does now

- The dispatcher's `load` branch: where the engine wrote the first file's own line and the
  command held more files, every further file that made its tab or window is written as
  `xschem load -gui {<file>}`, the line of a file of several that made its tab.
- The dispatcher's `symbol_in_new_window` branch: where the door opened nothing and went
  nowhere, a line of a replayed log stops the replay with the sentence of a line that made
  no tab, and the session's own press leaves `# declined: xschem symbol_in_new_window`
  (`replay_tab_stop()`).

## Limits

- A further file that was given up at `Already open` writes no line, as before: the log
  given again has the session's tabs.
- With nothing selected the symbol door opens the bench's own symbol, in the session and at
  a replay alike; a log written by hand that lacks the selection's line is not told apart.

## Open (the user's to decide)

None.

## Tests

`tests/headless/test_typed_load_of_two_files_logs_both_2295.tcl` (display arm only): rows
`R2295-F1` to `F6`, `Y1` to `Y3`, `Z`.
