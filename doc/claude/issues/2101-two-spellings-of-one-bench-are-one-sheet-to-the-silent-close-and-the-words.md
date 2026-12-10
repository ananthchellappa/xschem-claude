# 2101 — Two spellings of one bench are one sheet to the silent close and to the words about the other tab

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=1`

Item B of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`two-spellings-of-one-bench-are-not-known-to-the-silent-close-and-the-new-words` (the join
of the tenth round's tabs items, open card 4; issue 2041), answered `build` by the user on
2026-12-09. The receipt is `doc/claude/left_1915_batch/receipts/R11-B-fix.md`.

## What a designer did and saw

One xschem with one bench open under two spellings of its path (once by its own path, once
through a linked folder). Three places ask whether another tab holds the sheet with unsaved
edits of its own (`sheet_edits_held_elsewhere()`, `src/save.c`), and they compared the two
paths as they are spelled. Measured on the code before the change (rows B2101 of the suite
against that build):

1. Ctrl-w in a block's tab that only carries the bench, opened through the linked folder
   while the first tab holds the bench with its edit: the close asked about the bench
   (`Schematic "tb.sch" has unsaved changes.`). With one spelling it closes without a word.
2. The same tab with the block edited: the close asked about the block and then about the
   bench. With one spelling it asks about the block alone.
3. A second tab that opened the bench through the linked folder and edited it, the autosave
   file read-only: its way down was refused with `Not going down: File > Save first
   (autosave file not writable).`, the save that removes the file the first tab relies on.
   With one spelling it says `Not going down: save in the other tab and Reload here, or
   close it and Save here.`

## What it does now

The sheet is asked as issue 2041 asks the file: `sheet_same_file()` hands the two autosave
names to `backup_same_file()` (the same spelling; or both there and one file; or neither
there and the same name in one folder). At all three places the two spellings give the
answers one spelling gives: no question at the silent close, one question (about the block)
at the close of the edited block's tab, and the words about the other tab at the way down.
One more place asks that function since issue 2099: the sentence of an edit whose autosave
file could not be written (`autosave_file_is_another_tabs()`); it knows the two spellings
by the same test (row `B2101-S7`); the clear of issue 2100 knows them too (row `B2101-S6`).

## Limits

- File > `Quit Xschem` with two tabs on one bench asks as it did, for one spelling and for
  two (issue 2041, Open 1; issue 2040, Open 1).
- The box `Already open` through a linked folder is as it was (issue 2041, Open 2).
- A path that ends in a link to the cell itself has an autosave file of its own (issue
  2041, row L6): the two tabs do not meet, before and after.
- Without `__unix__` the spelling alone decides, as in `backup_same_file()`.

## Open (the user's to decide)

1. None of its own: the two open points of issue 2041 stay as they are.

## Suite

Rows `B2101-S1`, `B2101-S1b`, `B2101-S2`, `B2101-S3` and `B2101-S4` to `B2101-S7` of
`tests/headless/test_two_spellings_one_file_2041.tcl` (issue 2041's fixture, the display
arm: two tabs need a display). S1 to S3 each drive their road through the linked folder and
by the bench's own path and hold the two to the same answers. S4, S5: the silent close with
`..` in the path and with a relative path. S6: the clear of issue 2100 under the second
spelling. S7: the sentence of issue 2099 under the second spelling. The tip-of-the-day
question is `two-spellings-silent-close`.
