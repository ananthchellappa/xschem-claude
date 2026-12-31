# 2426 — The Cellview and the Hierarchy window refuse in one sentence, stay up, and keep the lines that were typed

**STAMP:** `v1 claim=fixed tree=58ce35c25 stamped=2026-12-30 fix=taken open=2`

Found beside issues 2383 and 2398 (their Limits name the first two).

## What a designer did and saw

1. **A read-only window** (`cellview` typed at the prompt; with the setting that opens every
   block one level down read-only, every such block). `Sch` of a block that carries its own
   subcircuit text, a change, OK: Tk's error box with `xschem save: schematic is read-only (use
   'saveas' to write a copy)`, and the window then showed the SYMBOL under the sheet's title.
   `Update` with a changed line: the same.
2. **The Hierarchy window** (`traversal`), the autosave off, a wire not saved: `Upd` in a row
   whose line was not changed closed the window, and the refusal came in Tk's error box.
3. **`Upd` in one row** made the window again, and a line typed in another row and not yet
   applied was back to the sheet's, with no word.

Two more of the same cause were met on the way. A symbol whose FILE cannot be written: the
save's alert spoke of unsaved edits that are still in the window, the window held none, and the
sheet was marked unsaved with nothing edited (the next `Update` then refused for "unsaved
edits"). `Upd` where the sheet's file cannot be written: Tk's error box with `xschem setprop:
schematic is read-only`.

## What it does now (`src/xschem.tcl`)

- **`Sch`** in a read-only window, or of a symbol whose file cannot be written, opens the
  editor for reading (as on a sheet with unsaved edits, issue 2398): `Read only: the window of
  tf.sch is read-only. Close this window, make it editable (Edit > Make Editable), then press
  Sch again to change this text.` Nobody types a change that cannot be saved. Made read-only
  while the editor stands: `NOT saved: ...` at OK, and the text is not kept, which it says.
- **`Update`**: `NOT changed: the window of tf.sch is read-only; make it editable (Edit > Make
  Editable), then press Update again (the changed lines of the Cellview window are left as
  typed).` Symbols whose files cannot be written are named together in one sentence, once a
  press; the other changed lines are applied (`cellview_stopped`).
- Whatever else stops the save, the sheet is read again and has no unsaved mark it did not
  have (`cellview_save_back`).
- **`Upd`** asks whether the window can be made again BEFORE it closes it (`traversal_upd`):
  `The Hierarchy window is NOT made again: the sheet tf.sch has unsaved edits that no autosave
  file holds; save it, then press Upd again.` The window stands as it was.
- **`Upd`** with a changed line where the sheet's file cannot be written: `NOT changed: the
  file of the sheet tf.sch cannot be written on the disk; make the file writable, then press
  Upd again (the line of x4 is left as typed).` (Where the window is read-only too, which it is
  when it was opened on such a file, the sentence adds that cure.)
- **The lines typed in the other rows** go back into the rows of the same blocks (the place in
  the hierarchy, the instance's name, its symbol and its sheet: `traversal_typed`,
  `traversal_retype`). They are not applied. A line whose row is gone, because the change took
  the block out of the hierarchy, is named in one sentence; so is one of two devices of one
  name on a sheet, which cannot be told apart.

The sentences are a box over the window whose button was pressed and a line in the Command
window, as issue 2398's.

## Limits

- `traversal` typed at the prompt on such a sheet is refused as before (issue 1936): there is
  no window yet.
- The line of the row whose `Upd` was pressed reads as the sheet says after the press, as before.
- Closing the Hierarchy window drops the typed lines, as before.

## Open (the user's to decide)

1. **The words of the sentences.**
2. **`Upd` one or more levels down** makes the sheet in the window the top sheet (issue 2398,
   Open 4): done, it stays on its level (issue 2442).

`Upd` with a changed line in a read-only WINDOW whose file can be written was the third
question; it is ruled and done: refused as `Update` is (issue 2432).

## Tests

`tests/headless/test_cellview_hierarchy_refusals_2426.tcl` (a display suite): `C` the Cellview
window, `H` the Hierarchy window refused, `T` the typed lines; each cure a sentence names is
followed.
