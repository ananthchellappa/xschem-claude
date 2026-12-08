# 1975 — The other writes say what was not written, and a Save as that fails keeps the window's name

**STAMP:** `v1 claim=fixed tree=7d7b1da00 stamped=2026-12-08 fix=taken open=4`

Item S of the eighth round of the batch `doc/claude/left_1915_batch/`: two cards of the batch's
decision page, answered by the user on 2026-12-07: `other-writes-keep-the-old-four-words`
(option `say`; issue 1960, Limits and Open 4) and
`save-as-into-a-second-library-that-cannot-be-written` (option `keep`; issue 1960, Open 2). The
receipt is `doc/claude/left_1915_batch/receipts/R8-S-fix.md`; probes and logs are in
`/home/analog/gbs15/R8/S/`.

## What a user did and saw

- File > `Save as` into a folder that cannot be written: the alert of issue 1960 came, and the
  window had already taken the new name. It showed the sheet, read-only, under a name that has
  no file; File > `Save` after it could not write either.
- On the way back up from a block, the question answered `Save` on a file that cannot be
  written: the alert of the save, then a second alert `file opening for write failed! <cell>`,
  and the way up was made all the same, away from the edits the first alert had just called
  "still in the window".
- Make schematic from symbol on a schematic file that cannot be written, a copy or a cut whose
  clipboard file cannot be written, and the schematic made from a selection into a folder that
  cannot be written: `file opening for write failed!` and nothing else. The cut then deleted
  what it had not copied; the schematic made from a selection deleted the selection and put a
  symbol with no file in its place.

Why: `save_schematic()` took the new name before it opened the file. `go_back()` did not stop
when its save answered 0. `make_schematic()`, `create_sch_from_sym()` and `save_selection()` had
the old four words, and their callers did not ask whether the file was written.

## What it does now

- A Save as that does not write (a folder or a file that cannot be written, a full disk, the
  question of issue 1974 answered No) leaves the window under its old name, editable as it was,
  with its edits, its `*` and its autosave file. File > `Save` after it writes the old file. The
  name that has no file is not put on the list of recent files, and the folders the Save as
  form made for a new cell that was then not written are taken away again (only the ones that
  run of the form made, only while they are empty).
- The way back up answered `Save` whose save did not happen stays on the level, with the edits
  in the window. The save's own alert says what was not written, why and the way out; one line
  in the Command window and the status line adds:
  `Not going up: 'usmall.sch' was not saved, and its unsaved edits are still in the window. Save it under another name (File > Save as), or go up again and answer No to drop the edits.`
  Going up again and answering No was followed: it goes up.
- Make schematic from symbol:
  `The schematic 'usmall.sch' was NOT made: its file cannot be written. The file or its folder (<folder>) is read-only on the disk, or the disk is full. Nothing was changed.`
  `Make that folder writable, or save the symbol in a library that can be written first (File > Save as), then make the schematic again.`
  Over a schematic that is already there (the warning answered Yes) it takes the road of the
  save (issue 1974): written beside, checked, put in place; a write that fails leaves the
  schematic that was there byte for byte. (It used to be emptied by the open, and neither the
  write nor the close was checked.)
- Copy and cut:
  `Nothing was copied: the clipboard file cannot be written (<file>). The file or its folder is read-only on the disk, or the disk is full. The sheet is as it was.`
  `Make the file and its folder writable, or free some space there, then copy again.`
  A cut deletes nothing then. The write of the clipboard file is checked too (a full disk),
  and a clipboard file whose write failed is removed, so that a paste finds nothing instead of
  a part of the selection.
- The schematic made from a selection: the same alert as Make schematic from symbol, and the
  selection stays on the sheet; no symbol is put in its place and no undo step is taken. It
  takes the road of the save too: a schematic that was there under the chosen name is as it was
  when the write fails.
- With no display each of these sentences goes to the terminal, on one line.

## Limits

- The alert of the three other writes cannot tell a read-only folder from a full disk; it names
  both.
- The copy that a move with Ctrl held takes of the selection (the selection file) says the same
  kind of alert when it cannot be written; the copy under way is not stopped.
- Save as through its form was driven by the second reader in the user's form (a new cell, a
  cell that exists, a library that does not exist, a library with room) and again after the
  second pass (`/home/analog/gbs15/R8/S/logs/p2f.txt`).
- After a clipboard file's write failed the clipboard is empty: what was copied before is gone
  (the file was emptied at its open, as ever).

## Open (the user's to decide)

1. The way back up now STAYS when its `Save` failed (before: it went up, and the level's edits
   were in its autosave file only). The other reading of the card was to change the words alone.
2. A cut whose clipboard file cannot be written now deletes nothing (before: it deleted, and `u`
   brought the selection back).
3. The schematic made from a selection now leaves the selection when the file cannot be written
   (before: deleted, with a symbol that has no file).
4. Whether the line of the way back up should be a box of its own (it is one line under the
   save's alert).

## Rows

`tests/headless/test_other_writes_say_it_1975.tcl`, registered in both lists of
`tests/run_regression.tcl`. Bands K (Save as keeps the name), U (the way back up), M (Make
schematic from symbol, also over a schematic that is there), C (copy and cut; a clipboard file
whose write fails), S (the schematic made from a selection). The form's folders: row D1 of
`tests/headless/test_save_written_beside_and_renamed_1974.tcl`.
