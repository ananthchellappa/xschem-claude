# 2442 — The Hierarchy window keeps its place in the hierarchy and on the screen, and its long names can be read

**STAMP:** `v1 claim=fixed tree=9d72b3e01 stamped=2026-12-30 fix=taken open=1`

What was left of the older faults of the Cellview window (`cellview` typed at the prompt) and
the Hierarchy window (`traversal`) after issues 2426 and 2432, and two met since.

## What a designer did and saw

1. **`Upd` one or more levels down.** The block's sheet was the TOP sheet afterwards: Ctrl-E
   (the way up) did nothing and the bench above was no longer there.
2. **`Upd`, again and again.** The window stood a title bar lower each time, and so each time it
   was closed by Escape and opened again. The property form of a graph did the same.
3. **A long symbol name** was cut at about 30 letters in the widest window; in a narrow one the names
   gave way to nothing, and there was no way to read them.
4. **`traversal 0`, a schematic typed in the row of a device that is no block, `Upd`:** the text was
   written on the device as its `schematic` attribute, the row was empty again, no word. `Sch` in
   such a row opened an empty untitled sheet.
5. **A block whose symbol and whose instance both carry a subcircuit text:** the row named the
   instance's while the netlist holds the symbol's. Where the instance also names a schematic of
   its own the netlist holds the instance's, and `Sch` showed the symbol's.
6. **`Sch` of one block in the two windows** showed two texts where the text is a
   `tcleval(...)`: the Cellview window's as written, the Hierarchy window's worked out.

## What it does now (`src/xschem.tcl`)

- **`Upd` keeps the level** (`traversal_setlabels`): the sheet is read and saved the quiet way the
  Cellview window uses (`cellview_save_back`). The way up, the view and the undo steps stay; an
  applied line on the sheet in the window is one step that `u` takes back. A read-only block
  one level down is refused as before (issue 2432); made editable as the sentence says, `Upd`
  applies the line and the window is still one level down. With unsaved edits on a sheet
  above, which the autosave holds, `Upd` is no longer refused: they are there after the way up.
  A save that does not happen leaves the window as it stands, with the line as typed, and no
  step for `u` (the first `u` takes back the designer's own last act).
- **The rows are made again in the window that stands** (`traversal_upd`, `cellview_again`): it is not
  destroyed, so it does not move. The place kept for the next opening is the one `wm geometry`
  takes (`window_place`); the window closed by its corner is remembered too.
- **The columns are as wide as their longest name** (`rows_measure`, `rows_layout`). Both windows open
  wide enough for the names and the lines, at most as wide as the screen. Drawn narrower, a
  scrollbar comes under the rows (Shift and the wheel too): it moves the long names inside their
  columns, each to its own end, so that the short names stay in view. The line and the buttons
  keep their place, and a short window keeps its lower edge (the button `Update`).
- **A device that is no block**: `NOT changed: R1 is no block (its symbol is of type resistor):
  xschem does not go down into it, whatever schematic it names; to write the attribute all the same select it on
  the sheet tf.sch, then q (Properties > Edit) (the line of R1 is left as typed).` and `NOT opened: R1
  is no block (its symbol is of type resistor): there is no way down into it.`
- **A primitive** (type `primitive`) can be gone down into: its row shows the schematic it has, `Sch`
  opens it and `Upd` applies a typed one. With none: `NOT opened: P1 is a primitive and has no
  schematic.` **A symbol that is not found** is said to be not found, at both buttons.
- **The row names the text the netlist holds**, and `Sch` shows that one, as it is written.

## Looked at and left

- `Upd` with nothing typed in the row of a device with a schematic of its own took that attribute
  away: does not come back since issue 2432 (row N1 holds it).
- `Update` printed `new_sch=...` and `symbol=...` in the Command window: does not come back; the line
  is not in the code any more.
- `Sch` of the Hierarchy window is still for reading only and names where the text is edited.

## Limits

- A text on the INSTANCE alone, with no `schematic` attribute beside it, is not in the netlist (the
  block's own sheet is). The row said `defined in instance spice_sym_def`; since issue 2454 it names
  the sheet and says that the text is not used.
- `Upd` and `Update` take the highlights of nets off, as before.
- `Upd` in the row of a device on a sheet BELOW is no undo step of the sheet in the window: `u` then
  takes back the last edit of that sheet, not the `Upd`.
- After a save that failed, with the autosave on, the autosave file of the sheet (`tf~.sch`) holds the
  refused change and stays beside the sheet, as before.
- A primitive whose netlist line uses `@symname`: a schematic typed in its row changes the name on that
  line, and no `.subckt` of that name is written (a primitive's sheet is not netlisted). One that
  uses `@model` keeps its line. As before.
- A name that is not there, typed for a primitive with no schematic, or any line typed for one whose
  symbol carries a subcircuit text, is gone after `Upd` with no word.
- A redo that was held before a save that failed is gone.
- A very narrow window shows about 60 dots of each name at a time.

## Open (the user's to decide)

1. **The words of the new sentences.**
2. **A text on the instance alone** (the first limit): decided, both; built in issue 2454.

## Tests

`tests/headless/test_hierarchy_window_keeps_its_place_2442.tcl` (a display suite): `P` the place in
the hierarchy, `N` the device that is no block, `S` the texts, `M` the place on the screen, `W` the
long names. Row `U3` of `test_no_reload_over_unsaved_edits_2398` and row `T4` of
`test_cellview_hierarchy_refusals_2426` say what is so now.
