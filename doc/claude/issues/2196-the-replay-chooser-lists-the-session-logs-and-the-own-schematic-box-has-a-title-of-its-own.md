# 2196 — The replay chooser lists the session logs, and the box about a cell's own schematic has a title of its own

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-11 fix=taken open=1`

Item RA of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card `two-small-things-on-the-way-of-a-replayed-log`, option `build` ("Build both: the
chooser lists the session logs, the box gets a title of its own"). Found at the rehearsal of
the eleventh round's look cards (part b, F4 and F6). The first thing is also the second thing
of the card `three-small-things-of-the-replay-door-older` (issue 2230): built once, here.
Receipt: `doc/claude/left_1915_batch/receipts/R12-RA-fix.md`. Suite:
`tests/headless/test_replay_chooser_lists_session_logs_2196.tcl`.

## What a designer did and saw

1. Tools > `Replay action log...` opens a file chooser in the folder of the session's own
   log. Its file type read `Action logs (*.log)`. A session's log is named `Xschem.log` or,
   when that name is taken, `Xschem.log.1`, `Xschem.log.2` and so on: of the session logs of
   the folder the chooser listed the first alone. The others had to be typed into `File
   name:`, or `All files` picked.
2. On the way down into a block whose `schematic` attribute names a file that is not there,
   the question `Do you want to open this cell's own schematic instead?` came in a box whose
   title bar read `Ask Save`. Nothing is saved there.

## What it does now

1. The file type `Action logs` holds `.log` and `.log.*`; the chooser shows it as `Action
   logs (*.log,*.log.*)` and lists `Xschem.log` and every `Xschem.log.<n>` of the folder.
   `All files` is still the second file type. (`replay_action_log_filetypes`, read by
   `replay_action_log_dialog`.)
2. The box of that question has the title `Open the cell's own schematic?`. Its words, its
   two buttons and its keys are as they were. Every other box of `ask_save` is still titled
   `Ask Save` (the questions about unsaved changes at a close, a Quit, a way up, a reload).
   (`get_sch_from_sym()` in `src/actions.c` names the title for the length of its question
   in the Tcl variable `ask_save_title`; `ask_save` reads it.)

## Limits

- The file type also lists any other file whose name holds `.log.` (`notes.log.old`): the
  pattern is the one that names the session logs, not a list of them.
- The chooser is Tk's own on X11. On a platform whose chooser is the system's, what a
  pattern of two dots lists is that chooser's matter (not measured).
- A script that stands in for `ask_save` is still called with the two arguments it always
  had; the title is not an argument. A stand-in that wants the title reads
  `::ask_save_title`.
- A test or a script that finds this one box by the title `Ask Save` no longer finds it
  (none in the tree did: the receipt lists the search).

## Open (the user's to decide)

1. CONFIRM. The title's words, `Open the cell's own schematic?`: the box's own question,
   short. The alternative: a title that names the situation (`Schematic file not found`).
