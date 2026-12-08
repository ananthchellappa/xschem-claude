# 2010 — The way down into a file that is not a schematic is refused, with a sentence that says so

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=4`

Item D of the ninth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`way-down-into-a-file-that-is-not-a-schematic-shows-an-empty-sheet`, option `refuse`; found beside
issue 1982). The receipt is `doc/claude/left_1915_batch/receipts/R9-D-fix.md`; probes and logs are
in `/home/analog/gbs15/R9/D/`. The other two cards of the item are issue 2009.

## What a user did and saw

A block whose schematic file is there, can be read and is not a schematic (a text, a netlist
saved under the cell's name). `e`, or `OK` in the form `Descend into xt`: the window went one
level down onto an empty sheet under that file's name, and nothing was said. At the form's `New
tab` the box `Already open` came first and a tab with that empty sheet was left.

## What it does now

The way down is refused like a missing file, at every door (`e`, the form's `OK`, `New tab` and
`New window`, File > `Open selected schematic in new window`, the toolbar, the typed command
with the fallback). The window stays on its sheet and level, with its edits, its `*`, its undo
list and its autosave file as they were; nothing is opened; no box comes, and `Already open` is
not asked before a tab that will not be made. The Command window has, once:

    Descend: not going down. The file of the schematic of block 'xt' (txt.sym) is there and is not a schematic (it holds no record of a schematic): /.../txt.sch. Name a schematic in the 'schematic' attribute of 'xt' (q), or put a schematic in that file's place, then go down again. Nothing was opened; the sheet is as it was.

and the status line of the window the user is on (or is back on), whole:

    Not going down: name a schematic in 'schematic' on 'xt' (q). txt.sch is there and is not a schematic.

A folder under the schematic's name says `(a folder)` behind it. Both cures were followed
right after the refusal (rows C1, C2): the attribute set to a schematic goes down, and so does a
schematic put in the file's place.

**Where it is the block's `schematic` attribute that names the file** (a text, a folder, a file
that cannot be read), the sentence says so, and the ways out are the attribute's or the file's:

    Descend: not going down. The 'schematic' attribute of block 'xn' names colib/notes.txt, and that file is there and is not a schematic (it holds no record of a schematic): /.../notes.txt. Correct the attribute (q) so that it names a schematic that can be opened, or clear it to go down into the cell's own schematic (blk.sch), or put a schematic in that file's place, then go down again. Nothing was opened; the sheet is as it was.

    Not going down: correct or clear 'schematic' on 'xn' (q). It names notes.txt, which is not a schematic.

For a folder the short form ends `which is a folder, not a schematic.`; for a file that cannot
be read it is `Not going down: make noread.sch readable, or correct or clear 'schematic' on 'xu' (q). It cannot be read.`
Clearing is named only where the cell's own schematic can be opened (row A5); cleared, the way
down goes at once (row A2). Where the attribute stands on the symbol, the way out is an
attribute of the block's own.

## What is refused, and what is not

Only what cannot be a schematic. A sheet is a list of records. The loader reads a letter, passing
over blanks and line ends, and then what belongs to it: an opening brace (`v G K V S E F T C`)
or numbers (`L B P A N`); it passes over lines that begin with `#` and over what it does not
know. The test follows that rule: a line begins as a record when, after blanks, it has one of
those letters and then an opening brace, or blanks and a number, or nothing more (the brace or
the numbers may stand on the next line). The file is refused when it is a folder, or when it
holds something and NO line of it begins as a record does. It is read on until a line says it;
a file of more than 16 MiB in which none has is not judged and goes down as before.

Goes down as before (rows E1 to E5, `split`, `late`, and the table of row S1): an empty file; a
new sheet that holds its header alone; a file of comment lines alone; a sheet of an older
version with no header line (it is read as it was: its wire and its device are there); a sheet
with some words before its first record, or with a byte order mark at its head; a sheet whose
records have their letter on one line and the brace or the numbers on the next; a sheet that
begins after more than 64 KiB of other text; an attribute that names a symbol file (the
schematic of that cell is opened, as before).

Refused (row S1 holds the table): a text, a netlist, a script, a page of markup, a file of bytes.

## Limits

- A text in which some line happens to begin like a record (`C {...`, `N 10 ...`, `A 3 dB`, a
  line that holds one of the letters alone) is not refused: it goes down onto whatever the
  loader makes of it, as before. The same holds for a schematic of another program whose net
  lines begin `N` and a number.
- A file of more than 16 MiB in which no line begins as a record does is not judged.
- The sentence does not name File > `Save as` under that name: it would write over the user's
  file.
- Only the doors that ask for the fallback refuse. The scripted verb with no fallback (`xschem
  descend`, the netlister's own walk) is not changed and still lands one level down on an empty
  sheet (row K1; the card `typed-descend-without-fallback-still-lands-on-an-empty-sheet` was
  left by the user), and so do three doors of a hand that go down by that verb, for a file that
  is not a schematic as for a missing one: the wave browser's row (`wviewer::hier_walk`), the
  walk of ASE-L's find of a variable (`ase::ui::var_find_walk`) and the search through the
  hierarchy (`descend_hierarchy`). Not built.
- Only a plain file is read for the test; a pipe or a device under the schematic's name is left
  to the load, as before.
- A refused `New tab`, `New window` or File > `Open selected schematic in new window` writes
  the bench's autosave file anew before it goes down, as it did before this issue for a missing
  file; the edits are in it. The rows of those doors compare the level, the sheet, the devices,
  the wires and the `*`.
- The short form is cut in the status line for long names; the way out comes first, so it
  stays, and the whole sentence is in the Command window. Measured in the user's form by the
  second reader: a text file under a block name of 22 letters is 881 px in a label of 867
  (1366x768) and 874 (1920x1080), and the last two letters are lost.
- File > `Open` of a file that is not a schematic is not this issue.
- The form's `View:` line shows such a file's path with no mark; the refusal says it at `OK`.
- The test is written twice: `descend_not_a_schematic()` (`src/actions.c`), which the way down
  asks, and `descend_file_not_a_schematic` (`src/xschem.tcl`), for the doors that ask a box
  before they make a tab. Row S1 runs both over one table.
- The two tests disagree for a text sized between 16 MiB and 16 MiB + 64 KiB with no record
  line (the Tcl test asks the limit once per part read): the test of the way down does not
  judge it and the way down goes, while the Tcl test says "refused", so at `New tab` and at
  File > `Open selected schematic in new window` the box `Already open` is left out before a
  tab that is then made. Measured by the second reader on a text of 16,777,300 bytes. Row S1
  holds the two tests together on small files only.
- The Tcl test is slow on a large file with no line end (it keeps what stands after the last
  line end and searches it again at every part read). Measured by the second reader: 15 MiB
  on one line takes about 8 s at `New tab` and at File > `Open selected schematic in new
  window`, and 0.35 s at `e` (the test of the way down); just over the limit (17 MiB on one
  line) it adds about 13 s before the way down goes. A text of 12.6 MB with line ends: 57 ms.

## Open (the user's to decide)

1. How wide "not a schematic" is: a file is refused only when no line of it begins as a record
   does. The alternatives: the FIRST record alone decides (refuses more, and would refuse a
   sheet with something before its first record, which opens today); or the file is loaded
   aside and refused when the loader took nothing from it. The second reader ran the test over
   the schematics of the tree: none is refused.
2. A folder under the schematic's name said `make dirb.sch readable` before (it was taken for
   a file that cannot be read); it now says it is a folder.
3. A symbol's drawing saved under a `.sch` name goes down (it is a list of the same records).
4. The form's line could mark such a file `(not a schematic)`.

## Tests

`tests/headless/test_way_down_not_a_schematic_2010.tcl`, registered on both arms. Rows T (a
text, every door), D (a folder), E (what still goes down), `split` and `late` (two shapes of a
sheet that the loader reads), A (the attribute's file: a text, a folder, a file that cannot be
read, and the cure `clear it`), S (the two
tests against one table), U (the refusal is no step of the undo list), L (inside a block, one
level down), C (the cures followed), K (the scripted verb).
