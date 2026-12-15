# 2293 — Session log: a typed load one level down, Open in new window left, a save answered No

**STAMP:** `v1 claim=fixed tree=971122bfe stamped=2026-12-14 fix=taken open=1`

Item C, part 2, of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`: things (4), (5) and (6) of the card `session-log-door-lines-that-still-do-not-replay-as-the-session-went` (open card 20, `build`: the card's own recommendation, taken under the user's words of 2026-12-10). Receipt: `doc/claude/left_1915_batch/receipts/R14-C-fix.md` (`## Part 2`).

## What a user did and saw

Measured on the tree as it stood (suite `test_three_door_lines_replay_as_the_session_2293`,
display arm, before the change).

- One level down in a block, the bench above edited: `xschem load -inplace {<file>}` typed
  alone, the question about the bench answered `Yes` or `No`. The log held the walk's lines
  (the way up, the save) and NOT the load: given again it ended on the bench.
- File > `Open in new window` left at the Load form wrote the live `xschem
  load_new_window`: given again, the Load form came up and waited.
- A sheet emptied (select all, delete), then a save answered `No` at `Save an empty
  sheet?`: the log held the live `xschem save`. Given again on the same file, THE EMPTY
  SHEET WAS WRITTEN OVER THE DESIGN (row `S2`: the file no longer held its device).

## What it does now

- The dispatcher's `load` branch: where the typed line is this load alone and the walk above
  the block wrote its lines, the record of "a line was written" is taken back, so the
  Command window writes the load's line after the walk's.
- The dispatcher's `load_new_window` branch, the Load form's road: a form that was left
  writes `# declined: xschem load_new_window`.
- The dispatcher's `save` branch and the save key (`callback.c`): a save that wrote nothing
  because `Save an empty sheet?` was answered `No` (`save_schematic_failed()` answers 2)
  writes `# not saved, answered No: xschem save`, the comment of every save answered No.
- Each such log, given again in a fresh xschem, ends as the session ended; the design's
  file is not written.

## Limits

- The save key's site is read, not driven: no row presses the key. File > `Save` is driven
  with the mark of a typed line around the pick (a pick made by a script's own text is not
  asked the question, by the rule of issue 1930).
- `xschem load -inplace` inside a typed line of several commands is as before (issue 2232).

## Open (the user's to decide)

1. CONFIRM. The comment's words for the save are those of every save answered No. Options:
   as built; `declined` (the word of a door given up).

## Tests

`tests/headless/test_three_door_lines_replay_as_the_session_2293.tcl` (display arm only):
rows `R2293-L1` to `L4`, `N1` to `N3`, `S1` to `S5`, `Z`.
