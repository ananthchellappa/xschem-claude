# 2158 — An export that writes its file takes the line `Nothing was written` away

**STAMP:** `v1 claim=fixed tree=3dc409451 stamped=2026-12-10 fix=taken open=0`

Item Y of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`status-line-keeps-nothing-was-written-over-an-export-that-then-worked` (issue 2060, Limits;
Open 1), answered `clear`: "An export that writes its file takes the line away". Receipt:
`doc/claude/left_1915_batch/receipts/R11-Y-fix.md`.

## What a designer did and saw

File > Image export > `PNG Export` into a folder that is not there: the status line says
`Nothing was written: the folder is not there (export)`. The same entry again with a good
name, the pointer not moved into the sheet: the picture is written, and the status line went
on saying that nothing was written. Measured again on the code before the change (rows C1 to
C4 and W1 of the suite red on it).

## What it does now

An export that writes its file takes the line down (`export_wrote`,
`src/action_registry.tcl`, asked by the writers once the file is there: the engine's
`print_image()` and `svg_draw()`, and `convert_to_pdf` for a PDF or PostScript file). It does
so only when the line that stands in this tab's record of the status line is an export's own
(`Nothing was written: ... (export)`):

- a picture, an SVG file, a PostScript or a PDF file that is written, from the menu, the
  print key or the typed `xschem print`, after a refused export of any of these kinds;
- a sentence of another door that stands there stays, and so does a line that begins the same
  and is not an export's;
- each tab has its record: an export that writes in another tab leaves this tab's line as it
  was, and it is the line this tab shows when it comes back in front.

A refused export after one that wrote says its sentence again.

In the user's form off screen at 1366x768: `PNG Export` with `~/r11try_y/nowhere/x.png`, then
with `~/r11try_y/pics/x.png`: the status line is empty after the second; the same for
`PDF/PS Export`.

## Limits

- The Command window keeps the sentence of the refused export, as every line it was told.
- In a build without the cairo picture writer a PNG export that writes does not take the
  line down (the write's own answer is read from the cairo writer alone); the line goes with
  the next move of the pointer into the sheet, as before.
- A line of the Selection entries about something in hand (`Put down what is in hand ...`)
  is not this line and stays.
- An SVG export that fails while it is written (a device that is full) says nothing of its
  own: older. Since repair pass 1 `svg_draw()` reads the stream's state and what its close
  answers, and the line of a refused export before it stands (row D6, `/dev/full`).

## Suite

`tests/headless/test_export_that_writes_takes_line_away_2158.tcl` (both arms; the pictures
and the two tabs need a display).
