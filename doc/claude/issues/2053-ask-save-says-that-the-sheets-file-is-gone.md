# 2053 — `Ask Save` says that the sheet's file is no longer on the disk

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=2`

Item J of the tenth round of the batch `doc/claude/left_1915_batch/`: the card
`no-at-ask-save-for-a-sheet-whose-file-is-gone-leaves-nothing-of-the-sheet` of the batch's
decision page, answered by the user on 2026-12-08 with `say` (found at the reading of issues
1997 and 1998; issue 1997, Limits). The receipt is
`doc/claude/left_1915_batch/receipts/R10-J-fix.md`; probes, logs and the runs in the user's form
are in `/home/analog/gbs15/R10/J/`.

## What a user did and saw

An edited sheet whose file had gone from the disk since it was opened (removed or moved by
another program), then File > `Quit Xschem` or the close button of the last window: `Ask Save`
asked as for any sheet, `Schematic "tb.sch" has unsaved changes.` / `Save changes before
quitting?`. `No` ended xschem and removed the autosave file: neither the saved file, nor the
edits, nor the autosave file was left, and nothing had said so.

Why: `hierarchy_ask` put the same question for every sheet; nothing looked at the file.

## What it does now

`Ask Save` for a sheet whose file was on the disk when this window read or wrote it, and is
not there now, carries one more paragraph between its first sentence and its question:

`Schematic "tb_bandgap.sch" has unsaved changes.`

`Its file is no longer on the disk: Yes writes it anew, No leaves nothing of this sheet.`

`Save changes before quitting?`

The answers do what they did: `Yes` writes the file anew with the edits, `No` drops them with
the autosave file, `Cancel` leaves all as it was.

Measured at the user's start line (`tb_bandgap`, one device deleted, the sheet's file removed
from the disk of a scratch workarea), at 1366x768 and at 1920x1080, at the close button with
two tabs and at File > `Quit Xschem`: the box is 413x181, whole on the screen with its three
buttons, and holds the keyboard. The cure the box names was followed by hand: `Yes` wrote the
file anew, it holds the edit, and no autosave file was left.

The box is shared, and the words are right at each of its doors, because at each of them `Yes`
saves the sheet and `No` drops this window's edits with their autosave file:

- File > `Quit Xschem` and the close button of the last window (`... before quitting?`);
- Ctrl-w, and the window's close button with another tab open (`... before closing?`, issue
  2050);
- for a sheet ABOVE the one on screen, also the doors that put another sheet in the window
  from inside a block (File > `Open`, File > `Clear Schematic`), with their own question.

Only "not on the disk" is looked at. A sheet whose file is there is asked about as before,
edited or not. So is a new sheet that never had a file (a cleared window, a cell opened under
a new name): its `No` was always the giving up of a sheet that was never saved.

Procs: `hierarchy_gone_words` (new), `hierarchy_ask` (src/xschem.tcl); the getter `file_gone`
of `xschem get` (`xschem()`, src/scheduler.c). Suite:
`tests/headless/test_ask_save_file_gone_2053.tcl` (both arms; the real box on a display).

## Limits

- The sentence looks at this window only. When another tab shows the same file, that tab's
  own copy of the sheet is left after a `No` here.
- A sheet above the one on screen is known to have had its file from the note the window made
  on its way down beside its autosave file; with the autosave off, or in a folder that could
  not be written, there is no note and the paragraph is not said for that sheet.
- A file that is there but cannot be read, that was replaced by another file, or that changed
  on the disk is not this paragraph's: only a file that is gone. Nor is a file in a folder
  that cannot be searched: the paragraph is said only when the file, or a folder of its path,
  is not there.
- With the sheet's FOLDER gone too, `Yes` cannot write the file anew: the save's own sentence
  says why (`'<cell>' was NOT saved: its file cannot be written. ...`) and the tab, or xschem,
  stays with the edit.
- A sheet in a window that was cleared carries the name only a clear gives (`untitled.sch`,
  `untitled-1.sch`); a sheet a designer saved under such a name and whose file then went is
  taken for a new one, and the paragraph is not said.
- A sheet that a script gave another name without a file (no menu does it) is taken for one
  whose file went.
- A sheet that reads edited with no answer noted, asked about only when the close walks up to
  it (the sheet above an edited embedded symbol), gets the question without the paragraph.
- The box `save file?` of File > `Open`, File > `Clear Schematic` and File > `Reload` for the
  sheet on screen, and the engine's box `<cell>: UNSAVED data: want to exit?` of a tab's `Close
  tab` and File > `Close schematic`, say nothing about a file that is gone, as before.

## Open (the user's to decide)

1. The other two boxes that drop a sheet (`save file?`, and the box with `OK` and `Cancel`)
   do not say that the file is gone (Limits); the card named `Ask Save`.
2. `No` still removes the autosave file of such a sheet (the card's option `keep` was not
   chosen).
