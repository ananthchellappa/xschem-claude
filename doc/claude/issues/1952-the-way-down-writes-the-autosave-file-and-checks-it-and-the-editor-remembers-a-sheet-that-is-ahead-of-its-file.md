# 1952 — The way down writes the autosave file and checks it, and the editor remembers a sheet that is ahead of its file

**STAMP:** `v1 claim=fixed tree=0104ce013 stamped=2026-12-07 fix=taken open=5`

One card of the decision page of the batch `doc/claude/left_1915_batch/`, answered by the user on
the morning of 2026-12-07 and built in its sixth round (a first cut, a repair pass and a closing
pass after the second reader, `/home/analog/gbs15/driver/verify6_D.md`): `autosave-write-fails-silently`
(chosen: `check`). It settles Open 3 and 4 of issue 1938 for the user's own way down; issue 1951
is its companion (the autosave switched off). Receipt:
`doc/claude/left_1915_batch/receipts/R6-D-fix.md`. Suite:
`tests/headless/test_autosave_write_checked_1952.tcl`.

## What a user did and saw

With the autosave on, every edit writes the sheet to its autosave file (`<cell>~.sch` beside the
cell). When that write failed because the file could not be written, nothing was said on screen:
the failure went to the terminal's error output only, and the title had its `*` as after any
edit. Ctrl-x into a block and Ctrl-e then brought back what the file held, an older sheet, or,
with no file, the SAVED sheet without its `*`. A device deleted since the last good write was
back on the sheet and nothing was asked or said.

## What it does now

- **The user's own way down writes the autosave file afresh and checks the write** before it
  leaves a sheet with unsaved edits (Ctrl-x, `e`, Edit > Push schematic, the toolbar button,
  `xschem descend` typed, and the way down into the symbol). A write that succeeded: it goes
  down, and the file is the sheet as it was on screen. A write that failed: it does not go
  down. The sheet, its `*` and its undo list are as they were. Measured with the autosave file
  made read-only, and with a folder standing in the file's place. The status line shows:

  `Not going down: File > Save first (autosave file not writable).`

  and the Command window holds the whole sentence (`<folder>` is where the cell is):

  `Descend: not going down. 'tb.sch' has unsaved edits and its autosave file cannot be written (<folder>/tb~.sch): File > Save first, or make that file and its folder writable, then go down again. The way back up would lose the edits. The sheet is as it was.`

  Both ways out were followed: File > Save writes the sheet (and removes the autosave file),
  then the way down and up show the saved sheet; with the file made writable the way down goes
  down, the file holds every edit, and the way up shows them with the `*`.
- **A sheet in a folder that cannot be written** opens read-only. After Edit > Make Editable and
  one edit the `*` is on and no autosave file can be written; the code before went down and
  dropped the edit. Now the way down is refused, and because File > Save answers `file opening
  for write failed!` there, the sentence names the ways out that work there. Status line:

  `Not going down: File > Save as (another library), or File > Reload (folder not writable).`

  Command window:

  `Descend: not going down. 'tbn.sch' has unsaved edits and its autosave file cannot be written (<folder>/nw/tbn~.sch): File > Save as, into another library that can be written (or File > Reload, which gives the edits up), then go down again. The way back up would lose the edits. The sheet is as it was.`

  How each was followed, and what it did:
  - File > Save as, in the suite: the typed command `xschem saveas <file>` into a folder that
    can be written: the window is the copy, without the deleted device, no `*`; down and up show
    it; the sheet in the first folder is as it was and nothing was written beside it.
  - File > Save as, the form itself, in the user's form on a scratch copy (closing pass, 1366x768):
    the entry puts up the form `Save As (schematic)` with the fields Library, Cell and View,
    filled with the sheet's own; it asks for no folder, which is why the sentence says "another
    library". Library `sky130_tests` and a new Cell name typed, `Save`: the window is the new
    cell, without the deleted device, no `*`, editable; all 25 instances find their symbols;
    Ctrl-x goes down and Ctrl-e comes back; the first file is as it was and nothing is beside
    it. With what the form proposes (the sheet's own library) `Save` answers `file opening for
    write failed!` and the sheet is read-only again, with its edit and its `*` (the second
    reader's run).
  - File > Reload (its question answered OK): the device is back and the `*` gone (the edit
    given up, as the sentence says), the way down goes down, the file is as it was.
- **The editor remembers that the sheet is ahead of its file**: from an edit whose autosave
  write was skipped (the autosave off) or failed, until a write succeeds or the sheet is saved.
  `xschem get backup_ahead` answers `1` meanwhile. Issue 1951's refusal reads it: with the
  autosave off, a sheet whose file this window wrote and that is not ahead of it may be left.
- **No box.** The refusal is a sentence and an answer: `xschem descend` gives `0` and `xschem
  get descend_error` gives `autosave-write-failed`. A script, a test or a walk is never made to
  wait for a hand, and no window is put up (row Q2 of the suite reads the windows before and
  after).

## The cause

`set_modify()` (`src/actions.c`) called `write_backup()` (`src/save.c`) after every edit and did
not read its answer; `descend_schematic()` and `descend_symbol()` asked only whether a file of
this window stood under the sheet's name (`level_backup_is_mine()`), which the file of an
EARLIER edit answers with yes. Now `set_modify()` notes an edit the file does not hold
(`xctx->backup_ahead`), and `descend_carry_check()` (`src/save.c`) writes the file and reads the
answer before the sheet is left.

## Limits

- **Measured with a file that cannot be written** (read-only, or a folder in its place), and
  with a folder that cannot be written. **A disk that fills was not measured**: the stand-in
  the second reader tried for it broke the editor on the code before as well. Read in the code,
  not run: on such a disk the check's own write opens the autosave file for writing first and
  can leave a cut file where the last good one stood (the sheet on screen is whole and is not
  left), and File > Save writes the saved file the same way.
- **ASE-L's own way home is not asked, and one case is left there** (measured by the second
  reader; the same before this issue). The bench edited, Ctrl-x into `x1`, the bench's autosave
  file made read-only, ASE-L's Netlist > Recreate from inside the block, Ctrl-e: the bench comes
  back as saved, the deleted source on it, no `*`, read-only in the editor, nothing said; the
  edit is only in the autosave file. The trip's way up reads the read-only file, the editor takes the sheet for
  read-only (the mode is taken from the file that was read, the autosave file, and not from the
  cell's), a read-only sheet is never flagged, so the way home has nothing to carry. Read in the
  code, not run: a file system that turns read-only under the session takes the same road. **A
  disk that fills takes another road, which was not measured**: there the file stays writable
  and the sheet flagged, the trip's own write on the way up cuts the file, the way home notes
  the sheet as carried, and the user's Ctrl-e would read the cut file back.
- The write after an ordinary edit still says nothing at the moment it fails; it is caught at
  the way down, which is where the edit used to leave the window.
- Not asked, and as they were: the quiet walks (`quiet_walk_refusal` asks `xschem backup write`
  itself since issue 1938).
- What `1` from the write cannot promise: a file system that takes the bytes and loses them later.

## Open (the user's to decide)

1. **No box.** The card said "writes the file and checks it, or asks". Built: it checks, and
   refuses with a sentence. The other choice: a box with `Save and go down` and `Cancel` where
   a hand is there to answer it (never "go down anyway"), and the sentence for scripts.
2. **ASE-L's own way home** (second Limit): cure it or leave it. Not built in this round: it
   takes four things together. The mode of a sheet read from its autosave file has to follow
   the cell's file (`load_backup_as_1()`, `src/save.c`), which also changes the user's own
   Ctrl-e in that state (today the sheet comes back read-only under the autosave file's name);
   the way home has to be asked like the user's own way down (`ase::hier_redescend`, `src/ase.tcl`,
   without the `9`), so that the trip ends on the bench with the edit and its `*`; the trip must
   then not give the block's read-only mode to the bench it ended on (`ase::with_design_current`
   sets the mode it found at the start whether or not it came home); and ASE-L has to say why
   the window is on the bench and what to do, over its status bar (the entries of issue 1940). With rows on the fixture of the suite of issue 1938, and the trips of issues
   1935 to 1938 measured again.
3. Nothing on screen shows that a sheet is ahead of its file before the way down is tried (the
   title's `*` is the same as after any edit). The other choice: a line in the status bar at the
   edit whose write failed.
4. A failed write can leave a cut autosave file (first Limit). The other choice: write beside
   it and rename, so the last good file stays.
5. The Command window is not raised by a refusal (issue 1951, Open 6).
