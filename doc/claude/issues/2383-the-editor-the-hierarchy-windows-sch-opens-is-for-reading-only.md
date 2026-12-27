# 2383 — The editor that the Hierarchy window's `Sch` opens is for reading only and says where the text is edited (an edit typed into it and confirmed by OK was dropped with no word)

**STAMP:** `v1 claim=fixed tree=5c4b0a0c4 stamped=2026-12-26 fix=taken open=2`

Written down on 20 December 2026 as a limit of issue 2368 and as entry 4 of its open list;
older than that issue. The Hierarchy window (`traversal` typed at the prompt) has a button
`Sch` beside every block; for a block that carries its own subcircuit text
(`spice_sym_def`) it opens an editor on that text. Suite:
`tests/headless/test_hierarchy_editor_reads_only_2383.tcl` (registered, both lists).

## What a designer did and saw

Measured on the code before (26 December 2026, a private display, the buttons by the X
server's own pointer, the letters by real keys; the sheets are copies in a scratch folder):

| what was done | what came |
|---|---|
| Hierarchy window, `Sch` of a block whose SYMBOL carries the text; letters typed into the editor; OK | the symbol file byte for byte as it was, the text in memory as it was, nothing saved, no unsaved mark, and nothing said: no line in the Command window, none on the status line, no box |
| Hierarchy window, `Sch` of a block whose INSTANCE carries its own text; letters typed; OK | the same: the sheet in memory and on the disk as it was, nothing said |
| Cellview window (`cellview`), `Sch` of the same block; letters typed; OK | the symbol file is written (saved once) and the text in memory is the new one; the sheet's unsaved mark reads 0; the key `u` changes nothing of it |
| the same with a wire drawn on the sheet and not saved after the Cellview window was opened | the symbol file is written, **and the wire is gone**: the sheet is read again from its file; the unsaved mark reads 0 under a title that still shows `*`, and `u` does not bring the wire back. With the autosave on, the same; the autosave file beside the sheet still holds the wire |

The last line is a fault of the Cellview window's road, older, not this issue's; it decided
what was built here (below). It is issue 2398 now.

## Why

The two calls of the editor that the Hierarchy window's `Sch` makes (one for a symbol's
text, one for an instance's) read no answer. The Cellview window's `Sch`
(`cellview_edit_item`) takes the answer of the same editor, loads the symbol into the
window, changes it, saves it and reads the sheet again from its file.

## What it does now (`src/xschem.tcl`: `editdata`, `hier_traversal`, `traversal_editor_reads`, `editdata_other_text_say`)

The editor opened from the Hierarchy window is for reading only:

- its text takes no typing; `Copy to clipboard` is there as before and gives the text as
  the button showed it;
- it has no OK; the button that leaves it says `Close`; Escape and the window's corner
  leave it as before;
- one sentence in it, above the text, says where the text is edited. For a symbol's text:
  `Read only: this window saves no edit. To change the text: Sym in the block's row, then q
  (Properties > Edit) in the symbol's window with nothing selected; change spice_sym_def
  there and save the symbol.`
  For an instance's own text, here the instance `x7` of the sheet `tc.sch` (the sheet by
  the last part of its file's name):
  `Read only: this window saves no edit. To change the text: Close this window first; then
  on the sheet tc.sch select the instance x7 and press q (Properties > Edit); change
  spice_sym_def there and save the sheet.`
  (Close comes first there because the sheet's window takes no key while the editor
  stands: the editor holds the window's busy mark, as every editor of this kind does.
  The symbol's road needs no Close: `Sym` opens a tab of its own, which takes keys while
  the editor stands; row R4 follows it that way and the symbol's file is written.)
- the sentence wraps with the window and stays whole when the window is dragged short (the
  text gives way).

Nothing is changed, saved or said when the editor is left. Asked for again while it stands
it comes to the front as issue 2368 made it; asked for ANOTHER text, the sentence of that
issue names the button this editor has: `... close it with Close, then ask again.`

The Cellview window's editor and the editor of a typed line (`editdata <text>`) are as they
were: OK and Cancel, a text that takes typing.

**Why reading only, and not an OK that writes the edit back.** Writing back would be the
Cellview window's road, and that road reads the sheet again from its file: an unsaved edit
of the sheet is lost with no word (measured, the table above). The text of an instance
lives on a sheet that need not be the one in the window (a block one level down); writing
it back means loading that sheet, saving it and reading the window's sheet again, the same
road (row H9 shows such a block: the window holds `td.sch`, the instance is on `tc.sch`,
and the sentence names `tc.sch`). And the text the button shows is the text the walk read
when the Hierarchy window was made, which can be older than the file. So the text cannot
be written back rightly to what the button showed, and nothing can now be typed and lost.

## Limits

- **The text shown is the text of the walk** that made the Hierarchy window. A symbol
  changed since shows its older text until the window is made again (`traversal` typed
  again). As before.
- **The sentence names one road** for each kind of text. Other roads exist (the Cellview
  window's `Sch`, whose OK saves into the symbol file: see Open 2).
- **A block whose symbol and whose instance both carry a text**: the button shows the
  symbol's, as before, and the sentence names the symbol's road (row H8). The netlist of
  such a block holds the symbol's text where the instance names no schematic of its own
  (row N2); where it names one, which text the netlist holds was not measured.
- **The instance's sentence names its sheet by the last part of the file's name.** Two
  sheets of one name in two folders read the same there.
- **`Show resulting XSCHEM_LIBRARY_PATH`** of the library paths' form opens the same editor
  with OK, Cancel and `Save a copy`, and reads no answer either: its OK closes the window
  and applies nothing. Its text is a line to copy or to save with `Save a copy`, which read
  what was typed. Not changed.
- **Where no display is** the editor raises at the making of its window and the busy mark
  it took stays, as issue 2368 states it; also when it is asked for reading only (row N1).

## Open (the user's to decide)

1. **Reading only, or an OK that writes back.** Built: reading only, for both kinds of
   text. The other way: OK writes the edit back as the Cellview window's does, once that
   road keeps the sheet's unsaved edits (Open 2).
2. ~~**The Cellview window's `Sch`, an edit and OK lose the sheet's unsaved edits**~~ (the
   table above). No longer open: it is issue 2398, which cures it and the two other roads
   of the same shape (on a sheet with unsaved edits nothing is read again, and one
   sentence says to save first).
3. **The words of the two sentences**, and whether the title should say that the editor
   reads only.

## Tests

`tests/headless/test_hierarchy_editor_reads_only_2383.tcl`. With a display, each row in a
fresh xschem with a home and a copy of the fixture of its own, the buttons by real clicks
and the letters by real keys where the display takes them. The Hierarchy window's `Sch` of
a block whose symbol carries the text, and of one whose instance carries its own: the
editor as it stands (no OK, `Close`, a text that takes no typing, the sentence word for
word), letters typed into it after a click (they are not in the text), the sentence and
the button in view as the editor comes and with the window dragged short; after the editor
is left by its button, by Escape and by its corner: the sheet in memory, the files, the
autosave files, the saves and the Command window. A wire drawn and not saved while the
Hierarchy window stands: it and the unsaved mark stay, and `u` then takes back the wire
and nothing else. The `Sch` of another block under the editor: the sentence of issue 2368
with this editor's button. `Copy to clipboard` pressed after the letters: the clipboard
holds the block's text and none of the letters. A block whose symbol and whose instance
both carry a text: the symbol's text and the symbol's sentence. A block one level down:
the sentence names the sheet the instance is on, not the sheet in the window. The roads the two
sentences name, followed by hand; the instance's also with the editor standing first (a
click on the instance and q then select nothing and bring no form; after Close they do,
row R3). Controls: the Cellview window's editor takes typing and
its OK saves; the editor of a typed line takes typing. On every arm: where no display is
the editor raises as before, also when it is asked for reading only; the netlist of the
block that carries both texts holds the symbol's; nothing is left behind; the test home
and the pointer as the suite found them.
