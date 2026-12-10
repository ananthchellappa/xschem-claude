# 2119 — After `Yes` at the own-schematic question the session log says that the cell's own schematic was taken

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=1`

Item F of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`replay-of-the-session-log-after-yes-goes-down-into-the-missing-file` of the round's decision
page, answered by the user on 2026-12-09 with `log` ("The log says that the cell's own
schematic was taken, so that a replay ends where the session stood"). First met beside issue
2038 at its reading. The receipt is `doc/claude/left_1915_batch/receipts/R11-F-fix.md`; the
probes and their logs are in `/home/analog/gbs15/R11/F/`. Suite:
`tests/headless/test_own_schematic_taken_is_logged_2119.tcl` (registered, both lists).

## What a user did and saw

A block whose `schematic` attribute names a file that is not there. `e` (or the toolbar, the
menu, the form `Descend into ...` and its `OK`), then `Yes` at `Do you want to open this
cell's own schematic instead?`: the window is on the cell's own schematic. The session was
right. Its log held the plain way down,

    xschem descend -inst x9

with no word that the cell's own schematic was taken. Tools > `Replay action log...` on that
log went down into the file the attribute names, which is not there: the replay ended one
level down on an empty sheet, and everything the log did after it was done on that empty
sheet. The same without a display, where nobody is asked and the cell's own schematic is
taken at once.

## What it does now

A way down that took the cell's own schematic in place of the file the attribute names writes

    xschem descend -own -inst x9

and that line, given again, takes the cell's own schematic with nothing asked. The replay ends
on the sheet the session stood on; a wire drawn there in the session is drawn there in the
replay.

- `No` at the question opens nothing and writes no line of a way down, as before.
- A block with no such attribute writes the plain line, as before.
- Where the cell's own schematic is not there either when the line is given again, the way
  down is refused as the user's own is (the sentence `Not going down: ...` in the status line),
  nothing is opened, no error is raised, and the replay goes on.
- A log written before this change replays as it did: its plain line goes down into the file
  that is not there.

`xschem descend -own` can be typed too (with `-inst <name>` or on the selected block): it is
the way down of a hand with that one question answered `Yes`.

## The cause

`descend_schematic()` (`src/actions.c`) writes the way down to the log after the load, and it
wrote the same line whichever file `get_sch_from_sym()` had answered. A replay is a script: its
`xschem descend` asks for no fallback and takes the attribute's file as it is named.

Now `get_sch_from_sym()` notes that it took the cell's own schematic (`descend_took_own`), the
log site writes `descend -own` for it, and the `descend` arm of `xschem()` (`src/scheduler.c`)
reads `-own` as the fallback of a hand with the question answered `Yes` (`fallback` 3).

Since the repair pass of issue 2118 (10 December 2026) ASE-L's trip uses the same word on
its way home: a block entered through the question is entered again with `xschem descend
-own`, and the question is not asked a second time in the middle of the trip
(`ase::hier_redescend`, src/ase.tcl; rows `F2118-O1` of
`tests/headless/test_undo_kept_across_ase_trip_2118.tcl`). Only the level `Yes` opened is
entered that way: a level on such a block that was entered through a view picked in the form
or through the symbol was never asked, and the trip asks there (rows `F2118-V1`, `F2118-V2`).

## Limits

- The line says what was taken, not which file: if the attribute's file has come into being by
  the time of the replay, `-own` goes down into that file, as the user's own way down then
  would.
- The file chooser of Tools > `Replay action log...` still lists `Action logs (*.log)` first,
  which does not show the session's own log (`Xschem.log.<n>`): the filter `All files (*)`
  does. That was the card's other option and was not chosen.
- An xschem of before this change that is given a log with `-own` reads the word as an instance
  number, finds nothing selected and opens nothing.
- The two rows of the suite for the way down without a display (`F2119-L-nogui`,
  `F2119-L-nogui-plain`) need the session log on and no display, which no arm of
  `tests/headless/run_suites.sh` and no lane of the full regression gives: they run by hand
  only (`tests/headless/gated_xschem.sh --nogui --pipe -q --logdir <dir> --script <suite>`).

## Open (the user's to decide)

1. `xschem descend -own` is now a form a script can use to take the cell's own schematic
   without the question. Keep it as a public form, or name it for the log alone?
