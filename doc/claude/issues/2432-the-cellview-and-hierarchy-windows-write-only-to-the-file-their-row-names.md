# 2432 — The Cellview and the Hierarchy window write only to the file their row names

**STAMP:** `v1 claim=fixed tree=58ce35c25 stamped=2026-12-30 fix=taken open=1`

Older than issue 2426; found by the second reader of that repair. The first one is the worst:
symbol files got another cell's schematic with nothing typed and no word.

## What a designer did and saw

1. **Cellview window up, a block deleted from the sheet, saved, `Update` with nothing typed:**
   the symbol files of the blocks listed below the deleted one each got the `schematic` of the
   row beside. A row was paired with the symbol by its NUMBER in the program's list, and the
   delete had moved the numbers.
2. **Cellview window made for one tab, another tab in front, `Update`:** the same, into the
   symbols of the other tab's sheet. `Sch` there: Tk's error box, `Symbol not found`.
3. **A block placed and saved with the window up, `Update`:** Tk's error box, `invalid command
   name ".cv...f5.s"`.
4. **A symbol changed outside the window, `Update` with nothing typed:** the window wrote its
   old line back into the symbol's file.
5. **Hierarchy window made for one tab with a wire not saved, another tab in front, `Upd`:** the
   first tab's sheet file was written under the unsaved wire; the save of the tab then wrote
   over the change.
6. **`Upd` with a changed line in a read-only window** wrote the sheet's file, and the window
   was editable, at the top level, afterwards.

## What it does now (`src/xschem.tcl`)

**Cellview** (`cellview_update`, `cellview_blocks`, `cellview_again`)

- A row belongs to the symbol it NAMES.
- Only a line that does not read as the window wrote it is applied. With nothing typed
  `Update` writes no file; it shows what the symbols say now.
- Blocks that came or went: the window is made again where it stands, the typed lines that were
  not applied go back into the rows of the same symbols, and one whose block is gone is said.
- Another tab or window in front than the one the window was made for: a press of `Update` or
  `Sch` brings that one to the front first and works there, and it stays in front
  (`other_sheet_words`; ruled so: with a detached sheet the pointer brings the main window to the
  front on its way over it, so no hand could have the sheet in front at the press). A command in
  hand in the window in front: `NOT changed: a command is in hand in the window in front; finish
  it or press Escape there, then press Update again.`
- Where that tab is gone or shows another sheet: `NOT changed: the Cellview window was made for
  the sheet tf.sch, and the sheet in front is tz.sch; bring tf.sch to the front, then press
  Update again.` `Sch` there opens the schematic the row names; a row whose text is in the
  symbol says the same sentence with `NOT opened`.
- A symbol with no file of its own (a placement with a `schematic` of its own, a generator or
  the sheet itself makes it) is not written: a file of that name was made, which no netlist
  read. `NOT changed: the symbol sd2.sym has no file of its own; change the schematic attribute
  on the placement itself (select the block on its sheet, then q) (its line is left as typed).`
- A symbol open in another tab or window with unsaved edits is not written under them: `NOT
  changed: the symbol sd.sym has unsaved edits in another tab or window; save it there, then
  press Update again (its line is left as typed).` The other lines are applied.

**Hierarchy** (`traversal_upd`, `traversal_setlabels`, `traversal_row_there`)

- Another tab or window in front: the same, for `Upd` (and `Sch`).
- The sheet the row's device is on, open in another tab or window with unsaved edits: `NOT
  changed: the sheet sw.sch has unsaved edits in another tab or window; save it there, ...`.
- **A read-only window: refused as `Update` is** (the ruling on issue 2426's Open 1), before
  anything is loaded, so the window stays on its level and stays read-only.
- The sheet's FILE is asked for the row's device (one of that name, of that symbol) before
  anything is written. Gone, or its name there twice: nothing is written, the window is made
  again and the typed line is said.
- A line that reads as the window made it applies nothing, whatever the row.

**Both:** the row's buttons stay in view in a narrow window. The names give way first (in the
Hierarchy window the symbol's before the device's), then the line.

## Limits

- In a very narrow window the names of a row are not seen: widen it to read them.
- Where the window's own tab shows another sheet and a second tab shows the sheet, the sentence
  comes until that second tab is in front.
- `Upd` with a text typed into a row whose text is in the symbol or on the instance
  (`... defined in symbol spice_sym_def`): nothing is applied and the typed text goes with no
  word, as before. The same text and `Update` in the Cellview window: nothing is applied, the
  text stays, no word.
- Of two devices of one name on a sheet `Upd` changes neither (it changed the first).
- A tab that shows the file with NO unsaved edit is not asked: its window shows the sheet as it
  was until it is loaded again, as before.
- Unsaved edits in another running xschem are not seen.

## Open (the user's to decide)

1. **The words of the sentences.**

## Tests

`tests/headless/test_cellview_hierarchy_rows_by_name_2432.tcl` (a display suite): `C` the
Cellview window, `H` the Hierarchy window, `R` the read-only window, `W` the narrow windows. The
files are compared byte for byte; each cure a sentence names is followed. Row `U4` of
`test_no_reload_over_unsaved_edits_2398` and row `H4` of `test_cellview_hierarchy_refusals_2426`
say the new sentences.
