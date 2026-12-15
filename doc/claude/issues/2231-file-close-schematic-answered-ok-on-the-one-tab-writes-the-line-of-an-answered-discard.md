# 2231 — File > `Close schematic` answered `OK` on the one tab writes the line of a discard that was answered

**STAMP:** `v1 claim=fixed tree=971122bfe stamped=2026-12-14 fix=taken open=2`

Item R, part 1, of the second batch of the twelfth round of the batch
`doc/claude/left_1915_batch/`: the card
`file-close-schematic-answered-ok-on-the-one-tab-still-writes-a-live-xschem-exit-into-the-session-log`
(card N26 of the first batch's open cards), answered `build` ("A line of its own that says the
discard was answered") under the user's words of 2026-12-10, "just go with your recommendation
for all". First written down in issue 2171 (Open 5) and as the cards D-O1 and E-O6 of the first
batch. Receipt: `doc/claude/left_1915_batch/receipts/R12-R-fix.md`.

## What a user did and saw

One tab, a sheet with unsaved changes, the session log on (`--logdir`). File > `Close
schematic` asks its box, `<cell>: UNSAVED data: want to exit?`. Answered `OK` the sheet is
cleared and its autosave file removed: the edits were dropped, as answered. The session log
held the bare line

    xschem exit

That line, given back by Tools > `Replay action log...`, did not replay the answer:

- **on a display it asked the box again** (measured: a replay in a fresh xschem counted one
  box; answered `Cancel` there, the replay kept the edits the session had dropped);
- **without a display it kept the autosave file** of the edits the session had dropped
  (measured: `tb~.sch` stood beside the bench after the replay). Since issue 2173 an `xschem
  exit` that asked nothing keeps that file, which is right for a line that never asked.

## What it does now

Where the box was answered `OK` on the one tab, the entry writes a line of its own:

    xschem exit force

`force` is the word a door that has asked hands its answer on with. Replayed, the line asks
nothing, clears the sheet and removes its autosave file, on a display and without one, as the
session's `OK` did (rows `R2231-S4` and `R2231-S5`: the road replayed in a fresh xschem, on a
display and without one; the end is the session's, the files beside the cell included).

The entry tells it by what is there (`close_schematic_entry`, `src/xschem.tcl`): a display
(the box is asked only there), unsaved changes before the command, the sheet at the top
level, another state after the command, and no line written by the engine itself.

As before:

- `Cancel` writes `# declined: xschem exit` and keeps the sheet, its `*` and its autosave file;
- a sheet with nothing unsaved asks nothing and writes `xschem exit`;
- a tab that is not the only one writes the engine's own line of the tab that was closed;
- the bare `xschem exit` is not changed: typed or run by a script it asks on a display, and
  without a display it keeps the autosave file (issue 2173);
- without a display the entry itself asks nothing, keeps the autosave file and hands the log
  the bare `xschem exit` (row `R2231-U2`).

The same holds with the tabs off, in the one window (measured by hand).

## Limits

- One level down in a block, with the sheet above edited, the box names the sheets above
  too and `OK` removes their autosave files. `xschem exit force` given there clears the sheet
  and LEAVES the autosave file of the sheet above (row `R2231-S8`), so it is not the line of
  that `OK`: the line there is the bare `xschem exit`, as it was (row `R2231-S7`).
- A log written before this change holds the bare line and replays as it did.
- **`xschem exit force` takes what the sheet holds when it runs, whoever put it there.** In
  the session's own state (a fresh xschem on the bench, the log given again from its start)
  that is the edit the log itself made, and the end is the session's. Given again through
  the replay door in an xschem whose sheet in front held unsaved work BEFORE the replay
  began, the line is not carried out: the replay door refuses it with one sentence and stops
  there, and the sheet, its `*` and its autosave copy are kept (issue 2229, the door's
  `replay_quit_line_force`; row `R2231-S2` here and the rows `X` of
  `test_typed_replay_asks_at_quit_line_2229`). The refusal is the replay door's: the same
  line given by a script or by `source`, where no door runs, drops what the sheet holds
  with no box and removes that sheet's autosave copy, as `xschem exit force` always did.

## Open (the user's to decide)

1. **One level down, the sheet above edited, answered `OK`**: the log still holds the bare
   `xschem exit` (the Limit above). `build`: a word of its own for the command that drops
   the files of the sheets the box named, without asking. `leave`.
2. **Built in issue 2292** (2026-12-14). It was: **The tab menu's `Close tab` on the one tab, answered `OK`, writes no line at all**
   (measured; the same before): the sheet is cleared and the log holds nothing of it. A
   replay keeps the sheet and its edits. `build`: the entry's line as File > `Close schematic`
   writes it. `leave`.
3. **`xschem exit` typed in the Command window and answered `OK`** stays the live typed line
   (measured; the same before): a replay asks again. The card names the File menu's entry.
4. **Built in issue 2232** (it was: the FIRST of two tabs closed wrote `xschem new_schematic
   destroy .x1.drw`, the place the OTHER sheet came from, and a replay closed nothing). The
   close of the first tab's sheet with another tab open now writes what the session closed:
   `xschem exit force` where the close was answered, the bare `xschem exit` where nothing was
   asked (row `R2231-S9`, turned by issue 2232, and rows `R2232-S1` to `R2232-S3`). Given
   again, `xschem exit force` leaves the autosave copy the session's answer had removed:
   issue 2232's Limits and its Open list.

## Tests

`tests/headless/test_close_schematic_ok_writes_discard_line_2231.tcl` (both lists of
`tests/run_regression.tcl`). The rows that read the session log run with a display and
`--logdir`; the other arms print a `skip:` line for them.
