# 2398 — No road of the Cellview window or of the Hierarchy window reads a sheet again from its file over its unsaved edits (three buttons lost them with no word)

**STAMP:** `v1 claim=fixed tree=5c4b0a0c4 stamped=2026-12-26 fix=taken open=4`

Found on 26 December 2026 while issue 2383 was measured (its Open 2); older than both.
Suite: `tests/headless/test_no_reload_over_unsaved_edits_2398.tcl` (registered, both lists).

## What a designer did and saw

Three buttons of the Cellview window (`cellview` at the prompt) and of the Hierarchy window
(`traversal`) change a file by loading it into the window, saving it, and loading the sheet
again FROM ITS FILE. Measured on the code before, on a private display, the buttons by the
X server's own pointer and the letters by real keys; the sheets are copies in a scratch
folder. The unsaved edit is one wire more on the sheet.

| the button | the state | what came |
|---|---|---|
| Cellview window, `Sch` of a block whose symbol carries its own subcircuit text; letters typed; OK | the wire drawn when the window stood; autosave off | the symbol's file is written, and **the wire is gone**; the unsaved mark reads 0 under a title that still shows `*`; `u` does not bring the wire back |
| the same | the wire drawn before the window was asked for; autosave on | the same; the autosave file is still beside the sheet |
| the same | the wire drawn while the editor stands | the same |
| the same | the window one level down | the same |
| Cellview window, a block's line changed to another schematic, `Update` | the wire; autosave off, and on | the symbol's file is written (it names the other schematic), and **the wire is gone**; the mark 0 under `*`; `u` does not bring it back |
| Hierarchy window, a block's line changed to another schematic, `Upd` | the wire; autosave off, and on | the sheet is read again from its file, the instance is changed and **the sheet's file is saved without the wire**; the mark 0; `u` does not bring it back; with the autosave on the autosave file is gone too |
| the same | the window one level down on a saved sheet, the sheet above with an unsaved wire, autosave on | the sheet in the window becomes the window's top sheet: the sheet above is left, its wire only in its autosave file |

Nothing is said on any of them.

## Why

`cellview_edit_item`, `cellview_setlabels` and `traversal_setlabels` each run `xschem load`
of another file into the window (the symbol; for the Hierarchy window the parent sheet),
change it, `xschem save fast`, and `xschem load` of the sheet again. The loads are a
script's: nothing is asked. The Hierarchy window's two loads also set the level to 0. No
other proc of `src/` has this shape.

## What it does now (`src/xschem.tcl`: `sheet_unsaved_edits`, `sheets_above_unsaved`, `unsaved_sheet_say`, `cellview_editor_reads`, `cellview_edit_item`, `cellview_setlabels`, `cellview`, `traversal_setlabels`, `hier_traversal`)

Each of the three roads asks first whether the sheet in the window has unsaved edits: the
engine's own mark (`xschem get modified`), at whatever level the window is. If it has,
nothing is loaded, changed or written, and one sentence names the cure.

- **The Cellview window's `Sch`** on such a sheet opens the editor FOR READING ONLY (the
  editor of issue 2383: no OK, `Close`, a text that takes no typing), and the sentence in
  it reads: `Read only: the sheet tf.sch has unsaved edits; save it, then press Sch again
  to change this text.`
- The sheet is asked again when the editor's OK comes back with an edit, because the
  editor holds no grab and the sheet can get an edit while it stands. Then nothing is
  saved: `NOT saved: the sheet tf.sch got unsaved edits while the editor was open, and the
  text typed in the editor is not kept; save the sheet, then press Sch again.`
- **The Cellview window's `Update`** with a changed line: `NOT changed: the sheet tf.sch
  has unsaved edits; save it, then press Update again (the changed lines of the Cellview
  window are left as typed).` One sentence for one press, however many lines were changed.
- **The Hierarchy window's `Upd`** with a changed line: `NOT changed: the sheet tf.sch has
  unsaved edits; save it, then press Upd again (the line of x4 is left as typed).` The
  Hierarchy window is not made again: it stands with the line as typed.
- **The Hierarchy window's `Upd` one or more levels down**, where a sheet ABOVE has unsaved
  edits (the engine's list `xschem get unsaved_levels`): `NOT changed: a sheet above tf.sch
  has unsaved edits, and Upd leaves the sheets above; go up and save, then press Upd again
  (the line of x4 is left as typed).`

**Where the sentences stand.** The editor's sentence is in the editor, above the text. The
other four are a box over the window whose button was pressed (the Cellview window, the
Hierarchy window), which is where the designer looks at that moment, and a line in the
Command window. The box and its OK are inside the screen at 1366x768 (the suite is run
there).

**On a saved sheet** every road does what it did: the files written, the marks, the
Hierarchy window made again (rows K1 to K3 are green before and after).

**The title's `*` and the unsaved mark** agree after every road, since nothing is read
again under them (each row reads both).

**Why this cure and not the other.** The other honest cure changes the symbol, or the
instance of another sheet, without loading it into the window. The three procs have no
way to write a symbol's or a sheet's file that is not in the window, so that cure is not
as small; it is not built.

## Limits

- **The text typed in the editor is not kept** when the sheet got an edit while the editor
  stood (row E3). The sentence says so.
- **A sheet above with unsaved edits and the two Cellview roads.** They keep the level
  (`-noundoreset`; row E4: the window stays one level down). With an unsaved sheet above
  them they were not driven.
- **The Hierarchy window's `Upd` one or more levels down with every sheet saved** still
  makes the sheet in the window the top sheet, as before: the place in the hierarchy is
  left, no edit is.
- **`Upd` with a line that was NOT changed** makes the Hierarchy window again, as before.
  On a sheet whose unsaved edits no autosave file holds, that making is refused by issue
  1936 after the window was destroyed: the Hierarchy window is gone and the walk's
  sentence comes in Tk's error box; the wire is kept and nothing is written (measured
  once, by a probe; no row). Not changed.
- **Another tab or a second window in front** when the button is pressed: the mark asked is
  the one of the window the engine then works in, which is also the one the loads would
  go to. Not driven.
- **Where no display is** the two windows cannot be made, as before (row N1).

## Open (the user's to decide)

1. **A box over the window and a Command window line**, as issue 2382's sentences, or the
   window's own bottom line (both windows have a label there that nothing writes).
2. **The text typed in the editor is dropped with a sentence** when the sheet got an edit
   meanwhile. The other way: the editor is opened again on the typed text.
3. **The words of the five sentences.**
4. **`Upd` one or more levels down** takes the window to the top sheet also when every
   sheet is saved. Older, a place lost and no edit; left.

## Tests

`tests/headless/test_no_reload_over_unsaved_edits_2398.tcl`. With a display, each row in a
fresh xschem with a home and a copy of the fixture of its own, the buttons by real clicks
and the letters by real keys where the display takes them. E: the Cellview window's `Sch`
on a sheet with an unsaved wire (the wire drawn when the window stood; before it, with the
autosave on; while the editor stands; one level down): the editor as it stands and its
sentence in view, or the box and its sentence; the wire, the unsaved mark and the title
after it; `u`; the files; the saves. L: `Update` with a changed line, autosave off and on.
U: `Upd` with a changed line, autosave off and on, and one level down under an unsaved
sheet (the way up then shows that sheet with its wire). C: the cure each sentence names,
followed by hand: the sheet saved by Ctrl-s, the button again: the change is in its file
and the wire is in the window and in the sheet's file. K: the three roads on a saved
sheet, as before. On every arm: where no display is the two windows raise as before, and
the question the roads ask answers as the engine's mark does; nothing is left behind; the
test home and the pointer as the suite found them.
