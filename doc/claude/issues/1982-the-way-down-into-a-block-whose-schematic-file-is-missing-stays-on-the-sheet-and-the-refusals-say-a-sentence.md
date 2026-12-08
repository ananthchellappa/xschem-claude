# 1982 — The way down into a block whose schematic file is missing stays on the sheet, and the refusals say a sentence

**STAMP:** `v1 claim=fixed tree=7d7b1da00 stamped=2026-12-07 fix=taken open=8`

Item W of the eighth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user late on 2026-12-07
(`way-down-into-a-block-whose-schematic-is-missing`, option `repair`; issue 1956, Open 3). The
receipt is `doc/claude/left_1915_batch/receipts/R8-W-fix.md`; probes and logs are in
`/home/analog/gbs15/R8/W/`. Read by a second reader (`/home/analog/gbs15/driver/verify8_W.md`) and repaired in a second
pass the same night (the receipt's `## Pass 2`).

## What a user did and saw

A block on the sheet whose schematic file is not there (the file was moved, or never made).
`e`, then OK in the form `Descend into x9` (or the toolbar's Push schematic):

- a box `Unable to open file: <path>/nosch.sch`;
- the window then stood ONE LEVEL DOWN on an empty sheet under the missing file's name;
- the Command window had `hi_descend: cannot descend into x9 (load-failed)`.

A device that is not a block (a resistor, a label) and a block whose symbol is not found stayed
on the sheet, and the Command window had only `hi_descend: cannot descend into R1
(not-descendable:resistor)` or `... (missing-symbol:<path>)`.

## What it does now

The window stays on the sheet and level it was on, with its edits, its `*`, its undo list and
its autosave file as they were. Nothing is opened and no box comes. One sentence, whole in the
Command window, and its short form (the way out first) in the schematic window's status line:

- the schematic file is missing. Command window: `Descend: not going down. The schematic of
  block 'x9' (nosch.sym) is not there: <path>/nosch.sch. Make that file (a new sheet, saved
  under that name) or put it back, or name a schematic that is there in the 'schematic'
  attribute of 'x9' (q), then go down again. Nothing was opened; the sheet is as it was.`
  Status line: `Not going down: save a new sheet as nosch.sch, or set 'schematic' on 'x9' (q).
  That file is not there.`
- the symbol is not found. Command window: `Descend: not going down. The symbol of 'x8' is not
  found: <path>/missing.sym. Give 'x8' a symbol that is there (q, the Symbol field), or put
  that symbol file back and open the sheet again, then go down again. Nothing was changed.`
  Status line: `Not going down: give 'x8' a symbol that is there (q), or put missing.sym back.
  Its symbol is not found.`
- the schematic file is there and cannot be read (its permissions). The window stays, as for a
  missing file. Command window: `Descend: not going down. The schematic of block 'x7'
  (unread.sym) is there and cannot be read: <path>/unread.sch. Make that file readable (its
  permissions), then go down again. Nothing was opened; the sheet is as it was.` Status line:
  `Not going down: make unread.sch readable, then go down again. It is there and cannot be
  read.`
- a primitive cell: a cell of a library that has a symbol and no schematic by design (a
  standard cell). It is not told to save a sheet. Command window: `Descend: not going down.
  'xinv' (inv_1.sym) is a primitive cell: a cell of a library that has a symbol and no
  schematic, so there is no sheet under it. Edit > Push symbol shows its symbol. Nothing was
  opened; the sheet is as it was.` Status line: `Not going down: 'xinv' (inv_1.sym) is a
  primitive cell, it has no schematic. Edit > Push symbol shows its symbol.`
- not a block (at the form's road). Command window: `Descend: not going down. 'R1' is not a
  block: its symbol is a 'resistor', and there is no sheet under it. Select a block (a symbol
  that has a schematic) and go down again. Nothing was changed.` Status line: `Not going down:
  select a block. 'R1' is a 'resistor', with no sheet under it.`

For a block of a library whose cells are folders, the path the whole sentence names is the
one File > `Save as` (Library, Cell, View `schematic`) makes and the way down then finds:
`<library>/<cell>/schematic/<cell>.sch`. Elsewhere it names the file alone.

A script still gets its answer: `xschem descend -fallback` answers 0 and `xschem get
descend_error` says `schematic-file-missing`, `schematic-file-unreadable`,
`primitive-no-schematic`, `missing-symbol:<name>` or `not-descendable:<type>`.

The doors: the form `Descend into ...` (the user's `e`, Edit > Push schematic), the toolbar's
Push schematic, the editor's own key `e` and its verbs, `xschem descend -fallback` typed, and
ASE-L's own way back down (read in the code, not run: it then says its sentence about a way
home that failed, with this reason, on the bench instead of on an empty sheet).

From the form with `New tab` or `New window` chosen, a refused way down no longer leaves the new
tab or window behind (it stood on a copy of the sheet; for a missing file it used to hold the
empty sheet): the tab or window that press made is taken down, and only that one (with every
place taken none is made, and none is closed); the user is back on the window they pressed in,
the block is selected again, and the short form is in its status line, for every refusal that
has one. File > `Open selected schematic in new window` ends the same way, on the sentence and
its short form, and no longer on `Open in new window: cannot descend into the selected
instance (<reason>)`. At these two doors the box `Already open` (issue 1961) is no longer asked
before a way down that is sure to be refused (a device that is not a block, a symbol not found,
the cell's own schematic missing or not readable): no tab is made, so there is nothing to warn
of. A block that has its schematic is asked as before. A walk that goes down quietly (the annotation of operating points)
tells the Command window nothing, as before.

## The cause

`descend_schematic()` (`src/actions.c`) pushed the level and only then loaded the file; a load
that failed left the level pushed. `descend_no_sch_file()` now asks for the file before
anything of the path is built or written (before the autosave write of the way down, too) and
refuses with a sentence (`descend_refusal_say()`). The raw line came from `hi_descend_finish`
(`src/xschem.tcl`); it now asks `descend_refusal_sentence` first.

## Limits

- Built and measured on the suite's bench (`tests/headless/test_way_down_refused_stays_1982.tcl`,
  both arms) and driven in the user's form (their start line on a scratch workarea with a copy
  of their settings) at 1366x768 and 1920x1080: the key `e` with the form, Edit > Push
  schematic, the form's `New tab` and `New window`, File > `Open selected schematic in new
  window`, the typed toolbar command; a block with no schematic, a standard cell, an unreadable
  schematic, a symbol not found, a voltage source; twenty tabs open. Not driven: two windows
  on one cell, a block one level down as the place of the refusal.
- In a narrow window (1000 px wide in the user's form) the end of a short form is cut; the way
  out, which comes first, is in view. Whole at the user's own window width and at 1300 px.
- With every place for a tab or window taken, the form's `New tab` on a block that is refused
  closes no tab. What the tab made last then holds is still written over with the bench before
  the way down is tried: older, the same on the code before this issue, and not this issue's
  (the eighth round's item N stops the press there).
- The box `Already open` is still asked before a refusal that is not sure beforehand: a block
  whose `schematic` attribute names a file that is not there, a view chosen in the form, the
  refusals for unsaved edits of issues 1951 and 1956, and every way down on a sheet read from
  the web.
- A block whose `schematic` attribute names a file that is not there, at the form's `New tab`:
  the boxes say it in words (`Already open`, then the question about the cell's own schematic,
  answered No); the tab is taken down and the block selected again, but the status line of the
  window the user is back on stays silent, and the Command window has the raw line
  `hi_descend: cannot descend into x9 (view-missing)`.
- The cures were followed: the file made through File > `Save as` and a symbol given in the
  `Symbol` field of `q`, in the user's form (the second reader); the `schematic` attribute, the
  file made readable, Edit > Push symbol (rows D1, D2, D4, U3, P3 of the suite). "Put that
  symbol file back and open the sheet again" was not followed.
- A schematic made by a generator or read from the web is not asked for as a file: as before.
- Without a display the Command window sentence is said by the form's road and by File > `Open
  selected schematic in new window` only.

## Open (the user's to decide)

1. **`xschem descend` typed with no `-fallback`** still goes one level down onto the empty
   sheet (`load-failed`): scripts and the walks that annotate rely on it (row A7 of
   `test_descend_doors_1228`). The other choice: it stays on the sheet too.
2. **A block's schematic can no longer be made by going down into the empty sheet** at these
   doors; the sentence names the other way. The other choice: a box that offers to make it.
3. **The box `Unable to open file` no longer comes** at these doors: the sentence is in the
   status line and the Command window. The other choice: a box with the sentence.
4. **The words for a primitive cell** (a standard cell): it says what it is and names Edit >
   Push symbol, and no way to make a schematic. The other choice: other words, or no way named.
5. **The raw line is kept** for the refusals that still have no sentence: the deepest level, a
   save that failed or was cancelled, a symbol with no schematic view at all.
6. **A label at the editor's own key and the toolbar says nothing**, as before (a rule of the
   editor, fenced by `test_descend_inert_class`); the sentence is said at the form's road.
7. **A refused way down takes the new tab or window its press made down**, for every refusal
   at that road (a device that is not a block and a symbol not found left a tab before; the
   refusals for unsaved edits of issues 1951 and 1956 too). The other choice: leave the tab.
8. **The box `Already open` is not asked before a way down that is sure to be refused.** The
   other choice: ask it at every press of those two doors, as before.
