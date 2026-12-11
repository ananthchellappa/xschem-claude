# 2173 — Without a display `xschem exit` in the last tab keeps the autosave file

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-11 fix=taken open=3`

Item E, part 1, of the twelfth round of the batch `doc/claude/left_1915_batch/`: the card
`without-a-display-xschem-exit-in-the-last-tab-removes-the-autosave-file` of the batch's
decision page, answered `keep` ("Keep the file, as `quit_xschem force` does") under the
user's words of 2026-12-10, "just go with your recommendation for all". First written down
in the Limits of issue 1978 and as the card `C-exit-removes-autosave` of the eleventh
round's item C. Receipt: `doc/claude/left_1915_batch/receipts/R12-E-fix.md`.

## What a user did and saw

A user with a display does not meet this; a script does. In a session started without a
display (`--nogui`), with the tabs on (the default), a script edits a sheet, the autosave on,
and calls `xschem exit` in the last tab. On a display that command asks about the unsaved
edits before it clears the sheet. Without a display nothing can be asked, and the command
cleared the sheet all the same.

Measured on the code before this change (`tb.sch` with one device deleted, its autosave file
`tb~.sch` beside it):

- `xschem exit`: the window shows an empty `untitled.sch`, nothing was asked, and `tb~.sch`
  is gone. The edit is in no window and in no file.
- `quit_xschem force`, the other way out of such a session: xschem ends and `tb~.sch` stays.

Why: without a display the `exit` branch of the dispatcher (`scheduler()` in
`src/scheduler.c`) skips the question and goes straight to the clear, and the clear removes
the autosave file this window wrote (`clear_schematic()`, `drop_owned_backup()`), as it must
after a discard that was answered.

## What it does now

Without a display, an `xschem exit` that asked nothing keeps the autosave file. The sheet is
cleared as before (an empty `untitled.sch`, nothing asked, xschem up, the undo list of the
cleared sheet gone), and the autosave file of its unsaved edits stays beside the cell, byte
for byte as it was: the window gives up its claim on the file before the clear, so no later
clear or close of this window removes it either. One level down in a block the same: the
block's autosave file stays, and so does the file of an edited sheet above.

The file is then what it is after `quit_xschem force`: an autosave file no window holds. An
open of the cell by hand on a display (File > Open, the start line) offers it with the box
`Recover unsaved changes?` (issue 1959).

Unchanged, measured before and after:

- `xschem exit force` clears the sheet and removes the file, with or without a display. It is
  the form a door uses after it has asked (Ctrl-w and the tab's Close ask first and then call
  it), so a discard that was answered still removes the file (issue 1980).
- A sheet with nothing unsaved: cleared, no file made or left.
- A tab that is not the last: the tab is closed, its autosave file stays (it did before).
- With the tabs off (`tabbed_interface 0`) the last window's `xschem exit` tries to ask its
  box also without a display; the box cannot come up, and nothing happens: the sheet, its
  edit and its file stay (issue 0363, open). With the question answered by a stand-in, OK
  removes the file and Cancel leaves all, as on a display.
- On a display: the last tab is asked about; OK clears the sheet and removes the file,
  Cancel leaves the sheet and the file.

## Limits

- Scripts only. Nothing is said: `quit_xschem force` says nothing either.
- With the autosave off there is no file to keep: the exit clears the sheet with nothing
  asked, and the edit is gone, as before.
- Without a display the offer of an autosave file is never made. A script that opens the
  cell again in the same session (`xschem load`) gets the saved sheet, the kept file still
  beside it; the first edit of that sheet then writes the autosave file anew, and the edits
  the file held are gone. That is what a session without a display does with any autosave
  file it finds (one left by a crash too); older, not changed.
- `xschem exit force` typed by a script in the last tab removes the file with nothing asked,
  with or without a display: the command cannot tell a door that has asked from a script
  that has not.
- An untitled sheet that was never saved (no file under its name) is left out: its autosave
  file, `untitled~.sch` in the folder xschem was started in, is removed at the exit as before.
  No open of a cell would offer that file again, so it would lie there for good (row
  `E2173-W13` of the suite, read in the folder where the file lands). The condition reads
  the sheet in front: an untitled top that was left by a way down keeps its file at an exit
  made in the block below, as it did before this change.
- A replayed session log: File > `Close schematic` writes the plain line `xschem exit` for an
  OK and for a Cancel alike, and replayed without a display that line now keeps the autosave
  file of an edit the designer discarded (before, it discarded what a Cancel had kept). The
  line cannot say what was answered: Open 3.

## Open (the user's to decide)

1. `xschem exit force` typed by a script (no door asked anything) removes the autosave file
   of the unsaved edits, with or without a display. Keep the file there too (the doors of the
   window would then say that their question was answered, in a word of their own), or leave
   it: `force` is the script's own word for "do not keep".
2. With the tabs off and no display `xschem exit` does nothing where the sheet has unsaved
   edits (issue 0363, open since August): clear and keep the file, as with the tabs on now,
   or leave it.
3. The session log's line of File > `Close schematic` is the plain `xschem exit` for an OK
   and for a Cancel alike (the Limits above; found by the second reading of this item, its
   finding F1). The cure is the session log's, not this command's, and it is the ground of
   the round's item D: a door that was stopped writes no live line, and a discard that was
   answered writes the forced form, so that a replay without a display does what was
   answered. Not built here.
