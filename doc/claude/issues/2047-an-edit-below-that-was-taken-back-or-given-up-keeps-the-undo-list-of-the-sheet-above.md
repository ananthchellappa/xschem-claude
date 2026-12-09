# 2047 — An edit inside a block that was taken back or given up keeps the undo list of the sheet above

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-08 fix=taken open=1`

Item H of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on 2026-12-08
(`an-edit-below-that-was-taken-back-still-empties-the-list-of-the-sheet-above`, option
`compare`; issue 2008, Limits and Open 3). The receipt is
`doc/claude/left_1915_batch/receipts/R10-H-fix.md`; the probes and logs are in
`/home/analog/gbs15/R10/H/`.

## What a user did and saw

On the bench: click a source, Delete. Click the block, Ctrl-x (the block opens), Edit > `Make
Editable`, click a device there, Delete, then `u`: the device is back and the block is as it
was. Ctrl-e: the box `Ask Save`, `Schematic "bandgap" has unsaved changes.` / `Save changes
to this cell before returning to the upper level?`, answered `No`. Back on the bench `u` did nothing:
the source deleted before the look could no longer be brought back. The same when the edit in
the block was not taken back and only given up with `No`.

Why: issue 2008 keeps the bench's undo list across a look "when nothing was changed below",
and it read "changed" from the block's `*` and from the steps on the block's own undo list
(`undo_park_leave()`, `src/save.c`). After an edit and `u` the block still has its `*` and a
step to redo, though it is the sheet it was.

## What it does now

The sheet below is compared with what it was at the way down, not its `*`. What the window
holds of the block leaves the window at the way up: an edit taken back with `u`, or given up
with `No`, is gone, and the block is what its file holds. That file is compared with what it
was at the way down (the same file, of the same size, written at the same time): when it is,
nothing was changed below, and the list of the sheet above comes back with the sheet.

- An edit below taken back with `u`, then up and `No` at the question: `u` on the bench
  brings the deleted source back, Shift-u takes it away again.
- An edit below given up with `No` at the way up: the same.
- Both undo kinds (Options > `Undo buffer on Disk` ticked or not).
- Several levels: an edit two levels down that was taken back keeps the bench's list; a level
  between that has steps of its own gets them back; an edit one level down given up keeps
  the bench's list.
- A way down into a block's symbol (Edit > `Push symbol`): the same.
- An edit below that was SAVED (`Yes` at the way up, or File > `Save` in the block) wrote the
  block's file: the list of every sheet above is empty, as before. `u` there now says why
  (issue 2048).
- A way down into a new tab was never touched by this: each tab keeps its own list.

**A script's road: one shape closed with this issue.** After the user's way down a script can go up
and down again by the ways that keep the undo list in the window (`xschem go_back 2`, then
`xschem descend -inst x1 0`). The window then shows the block with the BENCH's list in it,
and `u` there put the bench's sheet into the block's window and wrote it to the block's
autosave file (older for a look with nothing changed; with this issue also after an edit
below, because the script's way up now gives the bench's list back). Now `u` and Shift-u in
that state take nothing back, put nothing again and write no file, and say so:

- status line: `Undo: nothing done: the undo list in this window is of a sheet above.`
- Command window (on the suite's bench, `tb.sch`): `Undo: not done, the sheet is as it was.
  The undo list in this window is not this sheet's: it is the list of tb.sch, a sheet
  above, left here by a way down that keeps it.`

Back on the bench (by the script's quiet way up) the list walks as the bench's own, as long
as nothing was edited in the block after the quiet way down; with an edit there it does not
(Limits, the third shape). No key, menu entry or form takes that road: the editor's own
quiet walks (the annotations') come back up before a key is read.

## How

`undo_park_leave()` (`src/save.c`), called by `go_back()` before its load: "changed below" is
now the answer of one comparison, the stamp of the file that was opened below
(`backup_file_stamp()`: device, inode, size, time) against the one noted by
`undo_park_level()` at the way down. Where the way down opened no file (nothing to compare
with) the rule of issue 2008 stays: a step on the list below or a sheet with unsaved edits
counts as a change. Steps that the block left in the window are emptied at every way up on
which the list of the sheet above does not come back (`undo_park_leave()`,
`undo_park_back()`), and replaced by that list when it does.

The script's road: `undo_park_other_level()` (`src/save.c`) is asked where a `u` or a
Shift-u starts its pop (`run_core()`, `src/scheduler.c`: one line in the `undo` arm, one in
the `redo` arm, after every give-up that returns early), and not inside `pop_undo()` or
`mem_pop_undo()`, which the netlister and the quiet walks call. It answers 1 when the list in
the window is the list of a level above the one shown (`Xschem_ctx.undo_level`, issue
2008's record) and holds something. A list of a level BELOW standing at the top (File >
`Clear Schematic` pressed inside a block keeps the block's steps, older; the round's item
about that entry empties them) is not refused: the new sheet's own steps sit on that list.

The compare costs nothing on a large sheet: it reads what the file is, not its bytes, and
the way up read that already. Measured on the bench of the user's start line: see the
receipt, "The time of the way up".

## What else changed, measured against the code before

- **A script's way up over an edit below** (`xschem go_back 2`, `xschem go_back 0`, which
  drop the block's edit unasked): the list of the sheet above now comes back; before, it was
  emptied. The block's own steps never reach the window of the sheet above, as before.
- Rows B6, B7, D6 and F1 of `tests/headless/test_undo_kept_across_a_look_2008.tcl` said the
  old rule and say the new one.

## Limits

- **You change something in the block, take it back with `u` and press Ctrl-e: the box
  `Ask Save` still comes** (`u` never takes the `*` off; older). **`No` keeps the bench's
  undo list. `Yes` empties it**, though the block is as it was: `Yes` writes the block's
  file, and the list of the sheets above is given up whenever a file below was written. `u`
  on the bench then says `... a sheet below, or its file, was changed.` The same after File
  > `Save` in the block. See Open 1.
- **After a SCRIPT's quiet way down or up `u` can still bring another level's sheet, as
  before this round.** No key, menu entry or form makes a quiet way (`xschem descend ... 0`,
  `xschem go_back 2`). Three shapes remain; a cure needs the list to know its SHEET, not its
  level (the second reader's rows E3, E4 and E2, `/home/analog/gbs15/R10/Hv/pE.tcl`):
  - A bench with no undo step; a quiet way down; an edit in the block; a quiet way up: `u`
    on the bench brings the BLOCK's sheet into the bench's window and writes it to the
    bench's autosave file. (The list there is of a sheet BELOW; the test of this issue asks
    for a sheet above.)
  - The same, then a quiet way down into ANOTHER block of the same depth: `u` there brings
    the first block's sheet into the second block's window and writes it to that block's
    autosave file.
  - The state this issue refuses (the bench's list in the window under the block), then an
    edit in the block and a quiet way up: the edit's step went onto the bench's list, and
    `u` on the bench brings the block's sheet before it walks the bench's own steps.
- **A wire or a line begun in the block stays in hand across the way up** (older, not
  changed). When the list of the sheet above comes back, the note of that run of pieces
  (issues 2007, 2045) is started anew (`undo_park_back()`, src/save.c): `u` on the sheet
  above gives the wire or the line up and takes nothing back, the next `u` takes the last
  edit of that sheet back. Before the join of this issue with those two, pieces put down
  below and answered `No`, on a bench whose list had as many steps as the run had noted,
  made `u` take an edit of the bench back with the line still in hand (once per piece).
  Rows J-5 and J-6 of `tests/headless/test_u_gives_up_a_line_or_a_shape_2045.tcl`.
- The forms of `xschem undo` that only scripts use (`xschem undo 4`, `xschem undo 2`) are
  not asked by the test: in the refused state they still put the sheet above into the
  block's window, as before.
- In the refused state the sentence names no way out. The way out is the user's own way up
  (Ctrl-e) and down again; that way up gives the bench's undo list up without a word, as
  before, and `u` on the bench then does nothing and says nothing.
- A file below that another program rewrites IN PLACE with its old size and its old time
  counts as unchanged, as before (the compare is of what the file is, not of its bytes).
- A script's `xschem go_back 0` over an edit below leaves the block's autosave file beside
  the block, as before.
- A file below that something else wrote, replaced or removed while the window was inside it
  counts as a change, as before.
- In the user's start the block of the bench opens read-only; an edit there needs Edit >
  `Make Editable` first.

## Open

1. **A save below of a sheet that is the same as before empties the list** (ruled as built
   for now, under the delegation of 8 December; it goes to a review card). The other ways:
   compare the bytes of the block's file (measured by the second reader: no help at the
   first such save of a file that is not in the editor's present form, the save rewrites
   it); or count a level whose every step was taken back as having nothing to save.

## Tests

`tests/headless/test_undo_kept_when_block_is_as_it_was_2047.tcl`, registered for both arms;
every group runs with the undo on disk and in memory; rows Q1 to Q4 are the script's road. A tip-of-the-day question
(`undo-kept-after-edit-below-taken-back`, topic `Undo and blocks`).
