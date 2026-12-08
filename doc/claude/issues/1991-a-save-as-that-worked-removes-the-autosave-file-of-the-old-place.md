# 1991 — A Save as that worked removes the autosave file of the old place

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=3`

Item A of the ninth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`save-as-into-another-library-leaves-the-old-autosave-file`, option `remove`; issue 1978,
Limits). The receipt is `doc/claude/left_1915_batch/receipts/R9-A-fix.md`; the probes and logs
are in `/home/analog/gbs15/R9/A/`. This file describes the last state.

## What a user did and saw

A sheet with an unsaved edit, File > Save as into another Library. The edit was saved in the
new place, the window showed the new cell unmarked, and nothing was lost. But the autosave file
of the *old* place (`<cell>~.sch` beside the old cell) stayed on the disk, and Quit said nothing
about it. The next time the old cell was opened, `Recover unsaved changes?` offered an edit that
was already saved elsewhere. The alerts of a save that cannot be written name File > Save as as
the way out, so a designer who followed them left such a file behind. Measured on the code
before this change: after the Save as the old place's autosave file was still there, also for a
symbol, from one level down, and for a sheet that was never saved (`untitled~.sch` in the
folder xschem was started in).

## What it does now

A Save as that worked removes the autosave file of the old place, when it is this window's own.
The old cell then opens as it is saved, with nothing to offer.

"This window's own" is issue 1980's rule, with its test: the file is the one this window wrote
last, no other window or tab of this session relies on it, and nothing has replaced it since
(its place on the disk, its size and its time are looked at right before the removal). So:

- **another tab or window of this session on the same cell** that holds its own unsaved edits in
  that file: the file stays, for that tab;
- **a file another xschem session wrote meanwhile:** it stays, byte for byte;
- **a Save as that failed** (a folder that takes no file, a full disk): nothing is removed. The
  window keeps its name, its edit, its `*` and its autosave file (issue 1975);
- **Save as onto the same place** is the save it always was;
- **Save as from one level down:** the block's old autosave file goes; the autosave files of
  the sheets above, which hold edits that are still unsaved, stay, and the way back up reads
  them;
- **a symbol** and **a sheet that was never saved** (`untitled~.sch`): the same.

## Limits

- Only the file of the sheet that was saved goes. A file that is not this window's own (the
  three cases above) stays, and the next opening of the old cell offers it, as before.
- Nothing is put in the autosave file's place: the old cell on the disk is as it was saved
  last, and the edits are in the new cell only. That is what Save as means.

## Open (the user's to decide)

1. **A sheet that was never saved.** Its `untitled~.sch` goes at the Save as too. It held the
   sheet that is now saved under its first name.
2. **The file stays when another tab of this session relies on it.** The alternative would
   remove it and leave that tab's edits in its window only.
3. **Nothing is said** when the file goes, as nothing is said when File > Save removes one.

## Rows

`tests/headless/test_save_as_removes_old_autosave_1991.tcl`, registered on both arms. Rows A:
another folder, the old bench opened again, from one level down, a symbol, a sheet never saved.
Rows K, what must stay: a Save as that failed, a file replaced meanwhile, the same place,
another tab (on a display). A row of `tests/headless/test_backup_file.tcl` that read the
autosave file after a Save as reads it before, and checks that it is gone after.
