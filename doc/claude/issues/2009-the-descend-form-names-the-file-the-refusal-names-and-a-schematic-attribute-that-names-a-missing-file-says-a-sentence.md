# 2009 — The Descend form names the file the refusal names, and a `schematic` attribute that names a missing file says a sentence

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=5`

Item D of the ninth round of the batch `doc/claude/left_1915_batch/`: two cards of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`descend-form-names-another-missing-file-than-the-refusal-does`, option `repair`, found while the
eighth round's look steps were rehearsed; `schematic-attribute-naming-a-missing-file-still-says-a-raw-line`,
option `say`, issue 1982, Limits). The receipt is `doc/claude/left_1915_batch/receipts/R9-D-fix.md`;
probes and logs are in `/home/analog/gbs15/R9/D/`. The third card of the item is issue 2010.

## What a user did and saw

**The form.** A block whose schematic is missing, in a library that keeps each cell in a folder;
the form `Descend into x9`. Its `View:` line read a path that ends in
`newblk/symbol/newblk.sch  (missing)`, while the refusal's sentence in the Command window named
a path that ends in `newblk/schematic/newblk.sch`, which is the file to make. For a voltage
source the line ended in `devices/vsource/symbol/vsource.sch  (missing)`: a schematic nobody is
to make.

**The attribute.** A block whose `schematic` attribute names a file that is not there. In the
window itself: a box asks whether to open the cell's own schematic instead; after `No` the
Command window had `hi_descend: cannot descend into x9 (view-missing)` and the status line a
sentence of two file names whose end was cut. At the form's `New tab`: the box `Already open`,
then that question; after `No` the tab was taken down and the status line of the window the
user was back on said nothing. At File > `Open selected schematic in new window` the status
line read `Open in new window: cannot descend into the selected instance (view-missing)`.
Where the cell's own schematic was not there either, the same boxes came before a refusal
that either answer led to.

## What it does now

**The form's `View:` line** says what the refusal says:

- the cell's own schematic is not there: the file to make, with `(missing)` behind it. In a
  library of cell folders that is `<library>/<cell>/schematic/<cell>.sch`, the file the refusal
  names and File > `Save as` makes; in a library of plain files the file beside the symbol, as
  before;
- a device that is not a block: no file. `not a block: 'V1' is a 'vsource' (Edit > Push symbol shows its symbol)`;
- a primitive cell with no schematic: no file.
  `no schematic: 'xp' is a primitive cell (Edit > Push symbol shows its symbol)`;
- a block whose symbol is not found: no file (the line named a schematic to make beside the
  missing symbol). `symbol not found: give 'xm' a symbol that is there (q), or put its symbol file back`,
  the cure its refusal names;
- the file a `schematic` attribute names and that is not there: that file with `(missing)`, as
  before; it is the file the new refusal names.

**The attribute's refusal** is said the way the other refusals of the way down are (issue
1982, with issue 1988's short form in the status line of the window the user is back on), at
every door: `e`, the form's `OK`, `New tab` and `New window`, File > `Open selected schematic in
new window`, the toolbar, the typed command with the fallback. The window stays on its sheet
with its edits, its `*`, its undo list and its autosave file as they were. The Command window
has, once (the paths are the user's own):

    Descend: not going down. The 'schematic' attribute of block 'x9' names colib/gone.sch, and that file is not there: /.../gone.sch. Correct the attribute (q) so that it names a schematic that is there, or clear it to go down into the cell's own schematic (blk.sch), then go down again. Nothing was opened; the sheet is as it was.

and the status line, whole:

    Not going down: correct or clear 'schematic' on 'x9' (q). It names gone.sch, which is not there.

The raw line `hi_descend: cannot descend into x9 (view-missing)` is no longer said.

- **The cell's own schematic can be opened**: the question `Do you want to open this cell's own
  schematic instead?` is asked as before. `Yes` goes down into it, as before; `No` is the
  refusal above.
- **The cell's own schematic cannot be opened either** (not there, cannot be read, not a
  schematic): no question and no box `Already open` come first, the way down is refused
  straight away, and the sentence names the one cure:
  `Not going down: correct 'schematic' on 'x8' (q). It names gone.sch, which is not there.`
  (the whole sentence adds `(The cell's own schematic, nosch.sch, cannot be opened either.)`).
- **The attribute stands on the symbol**, not on the block:
  `Not going down: set 'schematic' on 'xs' (q) to a file that is there. Its symbol names gone2.sch, which is not there.`

Each cure was followed right after its refusal (rows C1 to C3 and S2 of the suite): the
attribute cleared goes down into the cell's own schematic, the attribute corrected into the
file it names, with no question.

## Limits

- Without a display nobody can be asked: the way down with the fallback opens the cell's own
  schematic and the status line says `... Opened the cell's own schematic instead.`, as before
  (a script's road; row A7).
- The scripted verb with no fallback (`xschem descend`, the netlister's own walk of the
  hierarchy) is not changed.
- A value whose file is not found is looked for under the folder xschem was started in,
  whether it names the file alone (`blk2.sch`) or a library and a file (`colib/gone.sch`): the
  sentence and the form's line then name `<that folder>/colib/gone.sch`. A value that names a
  library and a file that is there (`colib/blk2.sch`) goes down.
- An attribute whose value is worked out by Tcl (`tcleval(...)`) is printed in the sentence as
  it comes out, not as it is written on the block.
- The form's line for a schematic file that is there and cannot be read, or is not a schematic
  (issue 2010), is the file's path with no mark; the refusal says it at `OK`.
- A view picked in the form whose file went away between the form's opening and `OK`: the
  refusal names the file the form's line named:
  `Not going down: pick another view of 'x7' in the form. gone_view.sch is not there.` (row V1;
  where the cell's own schematic can be opened, the question is asked first, as for an
  attribute). The cell's own view picked in the form, its file missing, is answered by the
  sentence of issue 1982, which names the file to make (row V2).
- A refused `New tab`, `New window` or File > `Open selected schematic in new window` writes
  the bench's autosave file anew before it goes down, as it did before this issue; the edits
  are in it. The rows of those doors compare the level, the sheet, the devices, the wires and
  the `*`.
- The short form is cut in the status line for long names; the way out comes first, so it
  stays, and the whole sentence is in the Command window. Measured in the user's form by the
  second reader: a block name of 20 letters whose attribute names a file name of 33 letters is
  1023 px in a label of 867 (1366x768) and 874 (1920x1080); the last 17 letters are lost. After
  `Yes` the older sentence (`... Opened the cell's own schematic instead.`) is cut from its
  second sentence on.
- Only on a display is the attribute's refusal made at all (first point), so the suite's rows
  for it run on the display arm; without one they are named in `skip:` lines.

## Open (the user's to decide)

1. **The question is kept where `Yes` has a sheet to open.** The alternative: no question at
   all, every way down into a block whose attribute names a missing file refused straight
   away; the cell's own schematic is then reached by clearing the attribute or by picking the
   view `schematic` in the form.
2. At the form's `New tab` and `New window` the box `Already open` still comes before that
   question (the way down is not sure to be refused while `Yes` can go down); after `No` no tab
   is left. The alternative: the question first, `Already open` only after `Yes`.
3. The form's line names the symbol's own type word (`vsource`), as the refusal's sentence for a
   device that is not a block does; a plainer word (`a voltage source`) needs a table of types.
4. Without a display the fallback is taken unasked (Limits). The alternative: the refusal on
   both arms, which changes what scripts get.
5. The form's line could also mark a file that is there and cannot be read or is not a schematic.

## Tests

`tests/headless/test_way_down_form_and_attribute_2009.tcl`, registered on both arms. Rows F
(the form's line, read from the form itself on a display), A (the question, `No` and `Yes`, at
every door), B (no box where the refusal is sure), V (a view picked in the form), S (the
symbol's attribute), C (the cures
followed), K (neighbours kept).
