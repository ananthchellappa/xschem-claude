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
| `traversal 0` typed (a row for every device, not only for the blocks) | a sheet with two devices that are no blocks and an unsaved wire, drawn before, autosave on | no button is pressed: while the window is made the sheet is read again from its file and saved, once for each such device, and **the wire is gone**; the mark 0; `u` does not bring it back (the suite's fixture: stock settings, the wire drawn by a command). The outcome differs with the settings: measured twice with a probe under the Cadence key file, the wire drawn by hand, a form is left standing, the walk is cut short, nothing is written, the wire is still in the window with its mark, and `u` no longer takes it back |
| the same | the sheet saved | the sheet's file is saved once for each such device: the same bytes, a new time stamp (the older issue 0610, open since August) |

Nothing is said on any of them.

## Why

`cellview_edit_item`, `cellview_setlabels` and `traversal_setlabels` each run `xschem load`
of another file into the window (the symbol; for the Hierarchy window the parent sheet),
change it, `xschem save fast`, and `xschem load` of the sheet again. The loads are a
script's: nothing is asked. The Hierarchy window's two loads also set the level to 0. No
other proc of `src/` has this shape.

`traversal_setlabels` is also called for every row WHILE THE WINDOW IS MADE (the walk makes
a row and calls it). It took its write branch whenever the row's line differed from the
device's schematic; a device that is no block has an empty line and a schematic name of its
own, so with `traversal 0` every such device took the branch: the sheet loaded, an empty
`schematic=` set, the sheet saved, the sheet loaded again (issue 0610).

## What it does now (`src/xschem.tcl`: `sheet_unsaved_edits`, `sheets_above_unsaved`, `unsaved_sheet_say`, `cellview_editor_reads`, `cellview_edit_item`, `cellview_setlabels`, `cellview`, `traversal_setlabels`, `hier_traversal`)

Each of the three roads asks first whether the sheet in the window has unsaved edits: the
engine's own mark (`xschem get modified`), at whatever level the window is. If it has,
nothing is loaded, changed or written, and one sentence names the cure.

- **The Cellview window's `Sch`** on such a sheet opens the editor FOR READING ONLY (the
  editor of issue 2383: no OK, `Close`, a text that takes no typing), and the sentence in
  it reads: `Read only: the sheet tf.sch has unsaved edits. Close this window, save the
  sheet, then press Sch again to change this text.` Close is named first because the
  sheet's window takes no key while an editor stands (the editor holds the window's busy
  mark, as it always did): with the editor in view the sheet cannot be saved (row C1 tries
  it first: a click on the sheet and Ctrl-s under the standing editor save nothing).
- The sheet is asked again when the editor's OK comes back with an edit, because the
  editor holds no grab and the sheet can get an edit while it stands. Then nothing is
  saved: `NOT saved: the sheet tf.sch got unsaved edits while the editor was open, and the
  text typed in the editor is not kept; save the sheet, then press Sch again.`
- **The Cellview window's `Update`** with a changed line: `NOT changed: the sheet tf.sch
  has unsaved edits; save it, then press Update again (the changed lines of the Cellview
  window are left as typed).` One sentence for one press, however many lines were changed.
- **The Hierarchy window's `Upd`** with a changed line: `NOT changed: the sheet tf.sch has
  unsaved edits; save it, then press Upd again (the line of x4 is left as typed).` The
  Hierarchy window is not made again: it stands with the line as typed. The words in the
  brackets are said only where the line holds something: where it is empty (the row of a
  device that is no block, as the window made it; a line that was emptied) the sentence
  ends `... then press Upd again.` (row U4), here and in the sentence below.
- **The Hierarchy window's `Upd` one or more levels down**, where a sheet ABOVE has unsaved
  edits (the engine's list `xschem get unsaved_levels`): `NOT changed: a sheet above tf.sch
  has unsaved edits, and Upd leaves the sheets above; go up and save, then press Upd again
  (the line of x4 is left as typed).` (Since issue 2442 `Upd` keeps the level and is not refused
  there: `sheets_above_unsaved` is gone.)
- **A line is applied only by a press of `Upd`, never while the window is made**
  (`traversal_setlabels` is told by the button that it was pressed): `traversal 0` on a
  sheet with devices that are no blocks writes no file, reads no sheet again and puts up
  no box, on a saved sheet and on an unsaved one (rows T1, T2), also where such a device
  carries a `schematic` of its own (row T3: the walk took it away). Between the commit of
  this issue and this change, `traversal 0` on an unsaved sheet put up one box for every
  such device, about a line nobody typed; the wire was kept.
- **A press of `Upd` with an EMPTY line applies nothing where the instance names no
  schematic of its own** (the guard issue 0610 named; row K4: the sheet's file was saved
  there, with the same bytes). **Where the instance names one, the emptied line takes the
  name away**, as before: the instance is back on the symbol's schematic (row K5, the same
  on the code before). The guard by its letter, no empty line ever applied, would have
  made that press do nothing with no word.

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
  (`-noundoreset`; row E4: the window stays one level down), so they do not ask about the
  sheets above. Measured once with a probe (no row): with the stock keys,
  the sheet above with an unsaved wire, `Update` one level down with a changed line: no
  box (the sheet in the window is saved), the symbol's file written, the window stays one
  level down, and the way up shows the sheet above with its wire and its mark. Nothing of
  the sheet above is lost. Where a block one level down is READ-ONLY (a setting; also a
  sheet opened read-only), both roads end in Tk's error box of the save (`schematic is
  read-only`) and leave the window showing the symbol under the sheet's title; nothing is
  written and nothing of the sheet above is lost. That is older than this issue, the same
  before and after it, and not changed here.
- **The Hierarchy window's `Upd` one or more levels down with every sheet saved** still
  makes the sheet in the window the top sheet, as before: the place in the hierarchy is
  left, no edit is.
- **`Upd` with a line that was NOT changed** makes the Hierarchy window again, as before.
  On a sheet whose unsaved edits no autosave file holds, that making is refused by issue
  1936 after the window was destroyed: the Hierarchy window is gone and the walk's
  sentence comes in Tk's error box; the wire is kept and nothing is written (measured
  once, by a probe; no row). Not changed.
- **Another tab or a second window in front** when the button is pressed: the mark asked is
  the one of the window the engine then works in, which is also the one the loads go to.
  Measured once with a probe and two tabs (no row): the tab in front saved
  and the first tab unsaved: `Sch` has its OK, the symbol is written, the loads go to the
  tab in front, and the first tab keeps its wire and its mark; the tab in front unsaved:
  the editor for reading and the box name that tab's sheet. The Hierarchy window's `Upd`
  pressed with ANOTHER saved tab in front writes the file of the sheet the window was made
  from (read from its file, the instance changed, saved) also when the first tab holds
  that sheet with unsaved edits: the first tab keeps its edit in its window and its mark,
  and its own Save then asks before it writes over the changed file. No edit is lost.
- **`traversal 0` on a bench with many devices** makes a row for each, as before; no row
  applies anything while the window is made (above).
- **`Upd` pressed in the row of a device that is no block** and carries a `schematic` of
  its own, its line empty as the window made it: the name is taken away and the sheet's
  file is saved, with no box and no word. Measured with a probe on a saved sheet (no row):
  the file then has the same bytes as the code before wrote, unasked, while the window
  was made. On a sheet with unsaved edits that press is refused with the sentence (row
  U4). Not changed.
- **Where no display is** the two windows cannot be made, as before (row N1).

## Open (the user's to decide)

1. **A box over the window and a Command window line**, as issue 2382's sentences, or the
   window's own bottom line (both windows have a label there that nothing writes).
2. **The text typed in the editor is dropped with a sentence** when the sheet got an edit
   meanwhile. The other way: the editor is opened again on the typed text.
3. **The words of the five sentences.**
4. **`Upd` one or more levels down** takes the window to the top sheet also when every
   sheet is saved. Older, a place lost and no edit; left. (Done: issue 2442.)

## Tests

`tests/headless/test_no_reload_over_unsaved_edits_2398.tcl`. With a display, each row in a
fresh xschem with a home and a copy of the fixture of its own, the buttons by real clicks
and the letters by real keys where the display takes them. E: the Cellview window's `Sch`
on a sheet with an unsaved wire (the wire drawn when the window stood; before it, with the
autosave on; while the editor stands; one level down): the editor as it stands and its
sentence in view, or the box and its sentence; the wire, the unsaved mark and the title
after it; `u`; the files; the saves. L: `Update` with a changed line, autosave off and on.
L3: `Update` with the lines of TWO blocks changed: one box, both lines as typed, nothing
written. U: `Upd` with a changed line, autosave off and on, and one level down under an
unsaved sheet (the way up then shows that sheet with its wire). C: the cure each sentence
names, followed by hand: for the editor's sentence its first step first (with the editor
standing a click on the sheet and Ctrl-s save nothing; then Close), the sheet saved by
Ctrl-s, the button again: the change is in its file and the wire is in the window and in
the sheet's file. T: `traversal 0` typed on a sheet with two devices that are no blocks,
unsaved (no box, a row for each, the wire there, nothing written) and saved (nothing
saved, the file's time stamp as it was), and on a sheet whose device that is no block
carries a schematic of its own (it keeps it). U4: `Upd` in such a device's row on an
unsaved sheet: refused, and the sentence names no typed line. K4, K5: `Upd` after a block's line was
emptied: nothing where the instance names no schematic of its own; the name taken away
where it names one. K: the three roads on a saved
sheet, as before. On every arm: where no display is the two windows raise as before, and
the question the roads ask answers as the engine's mark does; nothing is left behind; the
test home and the pointer as the suite found them.
