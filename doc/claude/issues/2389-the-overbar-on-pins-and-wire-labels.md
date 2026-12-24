# 2389 — The overbar: a pin or a wire label named `_NAME` is shown as NAME with a bar above it

**STAMP:** `v1 claim=fixed tree=5b01cb08e stamped=2026-12-23 fix=taken open=3`

An active-low signal is written with a bar over its name. A net label or a pin whose form has
the box **Overbar** ticked now shows every name that begins with an underscore without that
underscore and with a straight bar above it: `_RESET` is drawn as RESET under a bar. Only the
picture changes. The net is called `_RESET` as before in every netlist, in the Waveforms
window, in Find, in the status line and in the name field of the forms. Suite:
`tests/headless/test_overbar_2389.tcl` (registered, both lists).

## What was asked

The request, in the user's words: "_NAME should display as NAME with a bar above it to indicate
the polarity. The property form (and create form) for label and pin will gain a checkbox for
'Overbar'. If checked, then any name with a leading underscore will cause the display of that
name to have a horizontal bar above the name. So, for a bus, name1,_name2,name3 will display as
name1,name2,name3 with bar only over name2." Asked further, the user chose: the bar is shown
on the pin names of a block's symbol too, and is carried there when the symbol is made from
the schematic; for `_data[3:0]` the bar lies over the name only, not over the range; the create
form remembers the last choice.

## What it does now

**The rule.** The name is taken apart at its commas (a label drawn stacked has line ends where
its commas were; they separate the same way). A member that begins with ONE underscore is drawn
without it, with a bar from its first letter to its last letter before a `[`. Everything else
is drawn as written:

| the name | what is drawn |
|---|---|
| `_RESET` | RESET, bar over RESET |
| `name1,_name2,name3` | name1,name2,name3, bar over name2 only |
| `_data[3:0]` | data[3:0], bar over data, the range plain |
| `a,_b[7:0],c` | a,b[7:0],c, bar over b |
| `__x` | _x, bar over _x (one underscore is taken, the second belongs to the name) |
| `_` and `_[3:0]` | as written, no bar (nothing is left to put a bar over) |
| `a_b`, `c_` | as written (an underscore inside or at the end of a name is a letter of it) |

`xschem overbar_split <name>` answers the rule for any name: the string as drawn and the place
of each bar.

**The bar.** A straight line parallel to the text's baseline, just above the tops of the
letters, in the text's own colour and about as thick as the letters' strokes. It turns and
flips with the text, and it is drawn at every zoom: on the screen, in a PNG, in an SVG file and
in a PostScript or PDF file, also where a label is highlighted or selected. The box of the
label is the box of the name as drawn, bar included, with a strip above the bar: where a box is
drawn round the label (selected in the look `Bright with box`, under the pointer, in hand) its
edge lies above the bar with a clear row between the two. A click on the bar picks the label.
Wires and their routing read the box without the strip, and so does the extent of the sheet
(Zoom full, the exports of the whole sheet).

**Where the box is.**

- **Add Wire Label** (the key `l`) and **Add Pin**: a box `Overbar` under the other boxes. In
  Add Pin, Tab from the name's field goes to the direction's box and on to `Overbar`, where the
  space bar ticks it; a letter typed in the direction's box picks a direction, as before. The
  label or pin in hand follows the box at once. The form REMEMBERS the box: the next label of
  the same form, and the form opened again later in the session, come up as it was left. Each
  of the two forms keeps its own. In a new session the box is empty; with
  `set overbar_default 1` in the xschemrc it starts ticked.
- **Edit Properties of a label** (the key `q`): a row `Overbar` beside `Stack V`.
- **Edit Pin** (the key `q` on a pin of a schematic): a box `Overbar` beside the direction.
- **The form of a symbol's own pin** (the key `q` on a pin in a symbol's window): a box
  `Overbar` after `Show name`, reached by Tab from the name's field as in Add Pin. For a pin
  that owns its name the tick is the pin's; for a pin whose name is a text of the symbol, the
  text of that name takes the tick with the pin and gives it back with it.
- Ticking writes the attribute `overbar=true` on that label or pin; unticking removes it. A
  tick alone, set or taken off in a property form, is one step of undo. In Edit Pin a name, a
  direction and a tick changed in one OK are a step each, as a name and a direction were
  before. A label typed by hand with `overbar=1` or
  `overbar=yes` counts as ticked, `overbar=false` and `overbar=0` as not ticked, as the tree's
  other true/false attributes.

**Symbols.** The name of a pin in a block's symbol is a text of the symbol. That text carries
the same attribute, `overbar=true`, and an instance of the block then shows the pin's name by
the same rule. The tick of a schematic's pin is carried to that text by every road that writes
a symbol's pins from a sheet's pins:

- Symbol, Make symbol from schematic, and the same for a symbol that carries its sheet;
- the pins added to a symbol that is already there (the answer Modify);
- symbol pins made from the selected pins of the sheet, also where the tick stands on a line
  of its own in the pin's record (the record is read whole).

Modify adds the pins the symbol lacks and changes nothing of a pin it has. Where the tick of a
pin differs between the sheet and the symbol it says so in one sentence, in the Command window
and on the status line: the pins by name and the two cures (set the box `Overbar` of that pin
in the symbol, or make the symbol again and answer Replace).

A pin of a symbol that owns its name (the name is drawn from the pin's own attributes) takes
`overbar=true` on the pin itself; the Add Pin form in a symbol's window writes it there.

A text of a sheet that carries `overbar=true` in its own attributes is drawn by the same rule.

**Nothing but the picture.** The netlists of a sheet with every label and pin ticked are, byte
for byte, the netlists of the same sheet with no tick (spice, verilog, vhdl, tedax, spectre);
so are the netlists of a sheet that holds a block whose symbol was made from a ticked sheet.

## Limits

- **Where no tick is, nothing changes.** A label, a pin or a text without the attribute is
  drawn as before, underscore and all.
- **The names of annotations and probes** (the voltages and currents written beside a net, the
  texts of a probe) are not labels or pins: they show the net's name as it is.
- **A text that names a net through `@` other than the label's or pin's own name** (an
  attribute of a device that happens to hold a net name) is not barred.
- **`__NAME`** shows `_NAME` with a bar: only the first underscore is the mark.
- **A range in angle brackets** (`_d<3:0>`) is not a range for the bar: the bar runs over all
  of it. Only `[` ends a bar.
- **A comma list is one label where it is typed into the name field of the property form**
  (Edit Properties of a label). The create form, Add Wire Label, takes a comma as the end of a
  name, as it did (issue 1625): it makes one label of each member, each with the form's tick.
- **A label of thousands of barred members** is slow to draw, and its PostScript file is
  large: every bar is measured by the printer.
- **A member that begins with a count** (`2*_x`) is not barred: it does not begin with an
  underscore.
- **An SVG file with its text as text** leaves the letters to the program that shows the file,
  and the bar is a line of the file's own, placed by xschem's measure of the font the file
  names. A program that shows the file in another font shows the bar a little too long or too
  short over the name, and the bar of a LATER member of a list may stand beside its name: the
  members before it are as wide as that program's font makes them. The text's own centring
  has the same fault there. In a build of xschem
  without cairo no font can be measured: that road then writes the name AS TYPED, with its
  underscore and no bar, so that a name never loses both.
- **A PostScript or PDF file** lets the printer measure the name in its own font, so the bar
  fits the letters there.
- **Small letters.** Where the letters are a few pixels high the bar may lie one pixel above
  the line's box; it is drawn and erased with the text.
- **The strip above the bar is counted in pixels of the screen.** In units of the sheet the
  box of a barred label is therefore a little higher seen from far away than seen close. The
  strip alone follows the zoom: at the next draw, not while something is in hand, and when a
  move, a copy or a placement is given up. The name under the bar is measured when the label
  is (loaded, put down, edited, moved), as the name of a label with no tick, and never by a
  zoom. The extent of the sheet is taken without the strip, so Zoom full of a sheet whose
  outermost thing is a barred name gives one view whatever zooms went before, and an export
  of the whole sheet the same file. The bar itself then lies in the margin the fit leaves
  round the sheet: Zoom full, the zoom to the selection and the whole-sheet exports all have
  that margin.
- **The picture of a selection has no margin, and takes the strip itself.** The entries
  `... Selection Export`, and `xschem print png|svg|pdf|eps` with something selected, cut the
  picture at the selection. Where a barred name is in the selection the cut is made larger
  by its strip, as the strip is at the picture's own size and not at the window's zoom: the
  bar is inside the picture with clear rows round it, and for a selection made by a command
  the picture is the same file whatever zooms went before (rows Q). Not held by a row: a
  picture asked for by hand, the name picked by a click and the entry taken from the menu.
  There the cut was seen to move by a pixel between zooms, for a name with no tick as well
  and on the tree before this issue; what it follows is not established. Everything else
  that reads the extent of a selection
  (`xschem get bbox_selected`, the point a selected group is turned or flipped round) reads
  it without the strip, as for the same name with no tick.
- **A zoom step measures every barred name once,** on the screen or not, to bring its strip
  to the new zoom. On a sheet of 2000 ticked labels ten zoom steps in a row took about 310 to
  345 ms where the same sheet with no tick took 110 (the whole sheet in view), and about 206
  ms against 40 with a part of it at reading size.
- **A ticked text of the sheet keeps the box of the text as typed.** Its bar is drawn and
  its box holds the strip above it, but the box is as long as the text with its underscore:
  selected, the box is an underscore's width longer than the letters shown.
- **The look `Classic`** draws its own grey box round a selected label and round a selected
  text of the sheet: the text's box without the strip. There the bar lies right under the
  box's edge, in the text's colour.
- **The vector font** (a build without cairo, an SVG file written with the vector font): the
  bar lies above the cell of the letters, clear of the capitals and of `d f l t`, inside the
  strip the box holds above the line. In a build without cairo the thick edge of a selected
  label's box lies right under the bar, and no row reads the bar on the screen there: the
  rows read the vector font in the SVG file.
- **The vector font at the fit of a very small sheet.** An SVG file written with the vector
  font takes the frame of the view, and Zoom full fits the view to boxes measured in the
  screen's font. On a sheet that holds one short barred label and nothing else the vector
  letters are larger than that box: a part of the first letter and the bar, which lies above
  the letters' cell, fall outside the frame. With the font's own text (the screen, a PNG, an
  SVG file with its text as text, PostScript) the bar of such a sheet is whole.
- **Modify does not follow a tick.** A pin the symbol already has keeps its tick, set or not,
  whatever the sheet's pin says; Modify names the pins that differ and the two cures.
- **The property form writes the attribute on a line of its own** in the saved record, as it
  does for every attribute it adds; a label put down from the create form holds it on the same
  line as its name. Both read the same.
- **Each label and each pin has its own box.** Ticking a pin does not tick the labels of the
  same net on the sheet.

## Open

1. **Should ticking a pin tick the net labels of its net as well?** Renaming a pin of a sheet
   already renames the labels of its net (`propagate_pin_rename()`, src/editprop.c). That
   mechanism is driven by the old and the new name; a tick changes no name, so it never runs
   for one, and which labels would follow a tick is a choice of its own. Not built.
2. **The form of a text has no box yet:** there the attribute is typed by hand
   (`overbar=true`).
3. **Two roads have no row.** The screen of a build without cairo (the vector font; its bar
   is drawn by the same code as the SVG file's vector font, which is covered) was built once
   after the feature was written and looked at: the bar stands clear of the capitals, the
   suite is green there with its `skip:` lines (pictures kept with the records of that
   work). PostScript in the vector font, which no setting of a running xschem reaches, was
   not run.

## Rows

`tests/headless/test_overbar_2389.tcl`:

- **S** the rule, asked of the renderer itself (`xschem overbar_split`): the table above, a
  line end as a separator, a name with letters of several bytes.
- **A** who carries the tick: the box of a ticked label is the box of the name as drawn, with
  its strip, and the box the wiring reads has none; `1` and `yes` tick, `false` and `0` do
  not; a resistor that carries the attribute is unchanged.
- **E** the exports: the SVG file's bar is a path of its own after the text, never a
  decoration left to the viewer; it lies where the screen's bar lies, to three pixels, level,
  turned and flipped; the PostScript's bar is measured by the printer and lifted by a part of
  the font's size; the vector font's bar, clear of capitals and ascenders.
- **N** the netlists, ticked against not ticked, five netlisters.
- **Y** the symbol roads (also a tick on a line of its own), an instance of the block, a pin
  that owns its name in PostScript and SVG, the form of a symbol's pin (a pin that owns its
  name, a pin whose name is a text; one undo), what Modify says both ways round, for one pin
  and for several, and where nothing differs, the netlists of a sheet that holds the block.
- **Z** the fit and the zoom, on a sheet whose four edges are ticked names and on one whose
  top and left edge are the strip above a bar itself: Zoom full gives one view twice in a
  row, from twenty steps out and from ten steps in; the SVG and the PostScript of the fitted
  sheet are the same bytes after it; the wiring's box is the same at two zooms; a zoom moves
  the strip side of the kept box to where a measure has it and leaves the three other sides;
  the undo in memory.
- **Q** the picture of a selection, for three names whose bar is the edge of their own
  picture (a label and an output pin turned by a quarter, a level label upside down), each
  beside its twin: the SVG's bar inside the frame, a pixel or more from its edge, with a size
  given and with none; the PNG read as pixels (clear lines, the bar by itself, a clear line,
  the letters); the same file after twenty steps out and ten steps in; the kept boxes right
  after a picture; `bbox_selected` of the ticked name against its twin's at two zooms.
- **D** the bar as pixels of the window: two zooms and a sheet seen from far away, a label, a
  pin of each direction, the user's example, the bus, four rotations and both flips, the
  block's pins, each beside its twin with no tick; the box of a barred label and of a barred
  text of the sheet selected, under the pointer and in hand (the edge above the bar, a clear
  row between, the window afterwards what it was); a selected text's box in the look
  `Classic`; a pin's own name; nothing left armed.
- **F** the forms with real keys and a real pointer: the box ticked, remembered, taken off;
  the sheet as saved before and after; one `u`; the session's log given again in a second
  xschem ends with the same labels and pin; Add Pin by the keyboard alone; the form of a
  symbol's pin with a real `q`, Tab to its box, the space bar and one `u`; a label in hand by
  `m`, the wheel, Escape, and the strips of the other labels' boxes.
- A build without cairo prints `skip:` for the rows that read a text of the SVG file or the
  letters of the screen.

## Related

- Issue 1625: the `Stack V` row of the same property form, the neighbour of `Overbar`.
- `doc/claude/specs/cadence_pin_name_text.md`: a symbol pin that owns its name.
