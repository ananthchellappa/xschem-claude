# 1960 — A Save where the file cannot be written says so and names File > Save as with another Library

**STAMP:** `v1 claim=fixed tree=ec5d5d852 stamped=2026-12-07 fix=taken open=4`

Two cards of the decision page of the batch `doc/claude/left_1915_batch/`, answered by the user
on the evening of 2026-12-07 and built in its seventh round:
`save-as-proposes-the-library-that-cannot-be-written` (option `say`; found beside issue 1952) and
`save-on-file-read-only-on-disk-ends-at-alert` (option `disk`; issue 1950, Open 3 and 5).
Receipt: `doc/claude/left_1915_batch/receipts/R7-F-fix.md`.
Suite: `tests/headless/test_save_unwritable_says_1960.tcl` (registered, both arms).

## What a user did and saw

1. A sheet whose file is read-only on the disk opens read-only. Made editable (Edit > `Make
   Editable`) and edited, File > `Save` or Ctrl-s ended at the box `Alert` with `file opening for
   write failed!` and nothing else.
2. File > `Save as` on such a sheet: the form comes up filled with the sheet's own Library, Cell
   and View. `Save` pressed with what it proposes: the same alert, the same four words.
3. The sheet made read-only again with its edit: File > `Save` said the sentence of issue 1950,
   which names Edit > `Make Editable` and then File > `Save`: a cure that ends at that alert.
4. File > `Check and Save` on that sheet said `Check and Save: read-only, NOT saved` and named
   no way out.

Measured on the code before this issue (the suite run against the Tcl of before): the alert's
words at 1 and 2, the sentence at 3, the line at 4.

## Why

The save writes through `save_schematic()`, whose answer to a file it cannot open was that
alert, whatever the door. The sentence of a read-only sheet (`save_readonly_sentence`) did not
look at the file.

## What it does now

**The alert** (File > `Save`, Ctrl-s, the toolbar, the tab menu and Check and Save on a sheet
made editable; the Save as form pressed on a library that cannot be written) names the sheet,
says why, and names the way out. As the product prints it, on a fixture sheet `tb.sch`:

> 'tb.sch' was NOT saved: its file cannot be written. The file or its folder (<the folder>) is read-only on the disk. The unsaved edits are still in the window.
>
> To keep them, save the sheet in a library that can be written: File > Save as, and choose another Library in the form.

The same sentence goes to the Command window. The sheet keeps its edit and its `*`; the file is
as it was. After the Save as form's alert the sheet is as it was before the form: editable, with its edit
(since issue 2033 a Save as that wrote nothing leaves the mode; it used to come back read-only).

**The sentence on a read-only sheet with unsaved edits whose file cannot be written** (File >
`Save`, Ctrl-s, the toolbar, the tab menu, and `xschem save` typed, which raises with it):

> 'ro.sch' is read-only and its file cannot be written on the disk, so it was not saved; its unsaved edits are still in the window. To keep them, save the sheet in a library that can be written: File > Save as, and choose another Library in the form. Nothing was changed.

and the status line of the window:
`NOT saved: File > Save as, choose another Library (file not writable: 'ro.sch')`.

**Check and Save there** puts the same sentence in the Command window (with `Check and Save: `
in front) and this in the status line:
`Check and Save: NOT saved: File > Save as, choose another Library (file not writable: 'ro.sch')`.

**Where the file can be written** nothing changed: the sentence of issue 1950 with Edit >
`Make Editable`, and `Check and Save: read-only, NOT saved`.

**The way out followed.** Save as with a library that can be written: the copy is written with
the edit, the window shows that copy, unmarked and editable, and the first file is as it was
(row W1).

**What "cannot be written" asks** (`save_file_unwritable`): the file's own permission when the
file is there, else whether its folder can be written. That is what the save itself meets.

## Limits

- The alert is the editor's own `Alert` box, as before: it wraps its text (measured at
  1366x768: 726 by 169 pixels, its `OK` ending at y=513).
- Other writes that are not a Save of the sheet keep the old four words: Make schematic from
  symbol, the save of a selection, and the way back up answered Save on a file that cannot be
  written.

## Open (the user's to decide)

1. Check and Save on a read-only sheet whose file CAN be written keeps its old line, which names
   no way out. The card offered that as its option `also`, which was not chosen.
2. Save as with ANOTHER library that cannot be written either: the alert comes with the same way
   out, and the window has already taken the new name (as before this issue: the name is taken
   before the file is opened). The other way: keep the old name when the write fails.
3. The alert does not name a library that can be written; it says to choose one. The other
   way: have the Save as form open on the first library that can be written.
4. The other writes with the old four words (see Limits).
