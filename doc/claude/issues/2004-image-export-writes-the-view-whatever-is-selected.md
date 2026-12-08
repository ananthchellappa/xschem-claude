# 2004 — File > Image export writes the view whatever is selected; the cut-out has entries of its own

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=7`

Item M of the ninth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, `menu-export-with-a-selection-writes-only-the-selection` (looked into for issue
1972, Open 3; `/home/analog/gbs15/driver/look8_L.md`, F1), answered `view`: "The three menu
entries export the view and leave the selection alone; the cut-out gets entries of its own."
Receipt: `doc/claude/left_1915_batch/receipts/R9-M-fix.md`.

## What a designer did and saw

On the bench: a click on a source, `q`, a value typed over, `OK`; then File > Image export > `SVG
Export` at once. The picture held the edited source alone: 51x65 with 3 of the 55 texts, against
1307x972 with all 55 when nothing is selected. `PNG Export` and `PDF/PS Export` did the same, and
after each nothing was selected, so a second press wrote the whole view. The print keys wrote the
view and kept the selection. Measured again here on the code before this change
(`tests/headless/test_export_view_and_selection_2004.tcl` run on it: rows V2c to V4d).

Why: the three entries ran `xschem print svg`, `xschem print png` and `xschem print pdf` with no
file and no area, and the `print` branch of the `xschem` command (`xschem()` in
`src/scheduler.c`) takes the selection's area where something is selected and unselects it. The
property form's `OK` leaves the edited device selected. The stock editor has had that rule since
December 2023, as a way to export a cut-out; nothing in the menu said it, and each entry's
description begins `Export the view as`.

## What it does now

- File > Image export > `SVG Export`, `PNG Export` and `PDF/PS Export` write the view as the
  window shows it, whatever is selected, and leave the selection alone, as the print keys do. In
  the user's form: `q`, `1.9`, `OK`, `SVG Export`: a picture of 1307x972 with 55 texts, the
  source still selected; a second press: the same; `PNG Export` 1307x972; `PDF/PS Export` a
  landscape page of 18600 bytes, the size it has with nothing selected (1920x1080 and 1366x768,
  `/home/analog/gbs15/R9/M/logs/reh1920.A.txt`, `reh1366.A.txt`).
- The cut-out has entries of its own, beside the existing `EPS Selection Export`: `SVG Selection
  Export`, `PNG Selection Export` and `PDF Selection Export`, then a separator, then the
  entries of the view. With the source selected they wrote 51x65 with 3 texts, 51x65 pixels, and
  a page of 4956 bytes. Afterwards nothing is selected, as after `EPS Selection Export`.
- With nothing selected a Selection entry writes nothing and a box says, for the three:

      SVG Selection Export works only on a selection. Select what to export first, or use SVG Export for the whole view.
      PNG Selection Export works only on a selection. Select what to export first, or use PNG Export for the whole view.
      PDF Selection Export works only on a selection. Select what to export first, or use PDF/PS Export for the whole view.

  The box is on one line, in front of every other window (the Tip of the day too; with the
  ASE-L window minimized, and with it in front), its `OK` in view at 1920x1080 and at
  1366x768. Both ways on were followed right after the refusal: the source clicked and the
  entry again: the cut-out; `SVG Export`: the view. `EPS Selection Export` says what it said
  (`EPS export works only on a selection`).
- A Selection entry (the EPS one too) with something in hand, that is a move, a copy, a paste,
  a placement, a wire or a shape begun: it says no, and the thing in hand, the selection and
  the sheet stay as they are. In the Command window and on the status line:

      SVG Selection Export: something is in hand (a move, a copy, a paste, a placement or a wire begun). Put it down or press Escape first, then export again; nothing was written and nothing was changed (export)
      Put down what is in hand or press Escape first (SVG Selection Export)

  Before, the entry wrote the cut-out and put the thing down where the pointer was: a moved
  device stayed there with its wires stretched, a paste stayed on the sheet. The way out was
  followed in the user's form: Escape (every wire where it was, the sheet not marked edited),
  a click on the source, the entry again: the cut-out.
- A Selection entry unselects only after it has written. `Cancel` in the file chooser: nothing
  written, the device still selected. A folder that is not there, or a file that cannot be
  written: nothing written, the device still selected, and it is said in both places:

      Nothing was written: the folder /home/analog/gbs15/R9/M/no_such_folder is not there. Export again and choose another folder (export)
      Nothing was written: the folder is not there (export)

- `SVG Export` into a folder that is not there says the same two sentences, and the next
  press asks for a file again (it went to the first name again without asking, and so did a
  `PNG Export` pressed next).
- The view's entries mark nothing edited and add no undo step (after the edit and the exports,
  `u` once gives the old value back and a second `u` changes nothing), and with a move in hand
  they write the view and leave the move in hand. Neither an export nor a refusal touches the
  autosave file of an unsaved edit (its size and time read before and after). `Cancel` in the
  file chooser of a view's entry: nothing written, the device still selected. The box closed by
  its corner: nothing written.

The typed commands keep their rule, for scripts. What each typed form does:

| typed | nothing selected | something selected |
|---|---|---|
| `xschem print svg|png|pdf|ps <file>` | the view | the selection's area; then unselected (as before) |
| `xschem print svg|png|pdf|ps <file> <w> <h>` | the whole sheet, in that size | the selection's area, in that size; then unselected (as before) |
| `xschem print svg|png|pdf|ps <file> <w> <h> <x1> <y1> <x2> <y2>` | that area | the selection's area all the same; then unselected (as before) |
| `xschem print eps <file>` | refused: `EPS export works only on a selection` | the selection's area (as before) |
| `xschem print pdf_full|ps_full <file>` | the whole sheet | the whole sheet (as before) |
| `xschem print svg_view|png_view|pdf_view [<file>]` (new) | the view | the view; the selection is kept |
| `export_selection svg|png|pdf|eps [<file>]` (new) | refused, answers 0 | the selection's area, answers 1; then unselected (0 and nothing touched with something in hand, or where the file cannot be written) |

Every script of the tree that exports uses the first forms with a file, and none was changed.
With no file the engine asks for one, as it did.

## Limits

- Without a display: `xschem print svg_view <file>` and `pdf_view <file>` write the view of the
  window the engine keeps without a display (1000x700 in the suite); a PNG is drawn through the
  display and none is written, as before. `export_selection` with nothing selected prints its
  sentence on the terminal and answers 0. With no file and no display the engine writes its
  default plot file, as before.
- A Selection entry unselects after it has written, as the typed words do.
- For scripts the rule is as before, and it is not always the cut-out: a script that selects
  by command (`xschem select instance ...`) and prints at once gets the view and keeps the
  selection, because the typed word reads the count of selected things as it stands, and a
  selection by command does not refresh it (`xschem get lastsel` does).
- `xschem print eps` typed with something in hand still puts it down, as every typed word
  does; only the menu's entries look first.
- `PNG Export` and `PDF/PS Export` into a folder that is not there write nothing and say
  nothing, as before (measured by the second reader; their writers go through a file of their
  own and a converter). The Selection entries look before they ask the engine, for all four
  formats: at the file itself when it is there, at the folder for a new name and for a PDF.
- A wire tool pressed with no first point yet is not something in hand: a Selection entry is
  not refused then, the cut-out is written and the sheet is unchanged.
- The refusal with something in hand is a line on the status bar and in the Command window, not
  a box, so that nothing takes the keyboard from the thing in hand.
- `PDF Selection Export` writes PDF or PostScript by the name given, as `PDF/PS Export` does.
- The Command palette lists the three new entries too (it is built from the same table).
- `PDF/PS Export Full` and `Hierarchical PDF/PS Export` had no such rule and were not touched.
- The user's own X server was not looked at: a private display of 1920x1080 and 1366x768.

## Open (the user's to decide)

1. The three new entries: wanted at all, or only the first half (the view, with the cut-out left
   to `EPS Selection Export` and the typed words)? They are three rows of `src/actions.csv` and
   the proc `export_selection`; taking them out again changes nothing else.
2. A Selection entry unselects afterwards, as the EPS entry does. Keep the selection instead?
3. The refusal is a box, as the EPS entry's. A line on the status bar and in the Command window
   instead, with no click?
4. `EPS Selection Export` keeps its older sentence, which names no way on. Give it the new
   pattern?
5. The order in the menu: the four Selection entries first (the EPS entry was first), a
   separator, then the view's. The view's entries first?
6. The Command window shows `xschem print svg_view` for the view's entry (it showed `xschem
   print svg`). Left as the engine's own word.

7. The refusal with something in hand is said on the status line and in the Command window. A
   box instead, as for nothing selected? The second reader's facts for it: at the user's saved
   window size (the main window 1307x1040) the status line's lower edge is at y=1120 on a
   screen 1080 high and on one 768 high, and the Command window lies under the main window, so a
   designer who picks the entry with a move in hand sees the move stay in hand and nothing
   else until the Command window is raised.

## Suite

`tests/headless/test_export_view_and_selection_2004.tcl` (both arms; PNG rows and the menu need a
display).
