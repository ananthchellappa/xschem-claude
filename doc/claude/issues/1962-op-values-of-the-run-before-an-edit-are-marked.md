# 1962 — The OP values of the run before an edit stay on the sheet and are marked

**STAMP:** `v1 claim=fixed tree=ec5d5d852 stamped=2026-12-07 fix=taken open=7`

The card `old-op-values-after-an-edit` of the decision page of the batch
`doc/claude/left_1915_batch/`, answered by the user on the evening of 2026-12-07 with `mark`,
built in the batch's seventh round (a first cut, a second pass after the second reader,
`/home/analog/gbs15/driver/verify7_O.md`, with the ruling of that evening on what the mark
means, and a small closing pass). It settles Open 1 of issue 1953. Receipt:
`doc/claude/left_1915_batch/receipts/R7-O-fix.md`. Suite:
`tests/headless/test_op_values_marked_after_edit_1962.tcl` (registered, both arms).

## What a user did and saw

On the bandgap bench after `Netlist and Run` with Results > Annotate > `Operating Point info`
ticked: Delete `V4` (not saved). The sheet went on showing the currents of the run that still
had `V4`, across every trip down and up, and nothing said which run they were from.

## What it does now

The values stay. One line at the top left of the sheet says, as the product prints it:

  > Values of the run before an edit. Netlist and Run draws the new ones.

**What the line means: the sheet in this window is not the sheet of the netlist the drawn
values come from.** The two sheets are compared by what they hold for a netlist: every device
(its symbol, place, orientation, attributes) and every wire. Nothing is counted: no undo step,
no `*` in the title, no time of a sheet file.

**The reference is the netlist the run was started from**, not the run's end:
- An edit made while the simulation runs: the line comes with the edit and **stays** when the
  run ends and its values are drawn (they are of the sheet before the edit).
- A run started from the edited sheet: the line stays while the old values are on the sheet
  and goes when the new run's values are drawn.
- **New results that come with no new netlist keep the reference of the last netlist**:
  Simulation > `Run` (it runs the deck that is there), the next point of a campaign after its
  one netlist, a saved result of this deck displayed. After an edit and a `Run` the line
  stands; `Netlist and Run` takes it away.
- Only where nothing of the design was netlisted in this session (`Operating Point info` on a
  results file of an earlier day) is the reference the sheet as it is when the values are
  loaded; values loaded again by hand then take a line away.

**No line where no edit stands.**
- **Undo and redo.** `u` back to the sheet of the netlist takes the line away; Shift-u brings
  it back. An undo past that sheet shows the line; a redo back to it takes it away again.
- The edit dropped and the sheet loaded again from the disk, the same results drawn again: no
  line.
- **A gesture given up** (Ctrl-c, Ctrl-v, Escape; a wire, a move or a copy begun and ended
  with Escape) leaves no line: the sheet holds what it held.
- A way down and up alone never marks, on a bench with unsaved edits made before the run
  either.

**What brings it.** A device or a wire deleted, placed, moved (a move alone counts: it can
change what is connected) or given another attribute; in the window, or on the disk and then
loaded. A text or a drawn shape does not: they are not in a netlist.

**A save does not take it away**: the sheet is still not the netlist's. Nor do the same
results drawn again (ASE-L does that while it plots and measures), older results, or the tick
taken off and set again.

**The whole design, in every tab.** The references are kept by sheet for the whole session. A
tab or window opened on a bench that another tab holds marked shows the line too, also after
the bench was saved. An edit in a block below marks the block and, after the way up, the
bench; a block below an edited bench shows the line too (the values there come from the same
netlist). Another design in the window is never marked by this one.

**What it looks like.** One line of text in the pin layer's colour (red on the dark scheme),
8 pixels from the left edge of the sheet's window and 9 from its top, the same place and size
at every zoom (by construction; measured at the bench's full view). Measured by pixels on the
bandgap bench in the user's form, off screen, at 1920x1080 and 1366x768 (first cut): a box
550 wide and 12 high (x 8 to 557, y 9 to 20). In the second pass, at 1366x768, by a count of
red pixels in the sheet's top strip (791 with the line, 0 without): after the run and the
tick 0; a trip down and up 0; Ctrl-c, Ctrl-v, Escape 0; Delete `V4` while a second run was
under way 791, and still 791 when that run had ended; `u` 0; Shift-u 791; the next `Netlist
and Run` 0; Delete `V3` 791; File > `Save` 791; a tab opened on the block beside the saved
bench 791. The line is one for every kind of value (`Operating Point info`, `DC Node
Voltages`, the transient values): it is on the sheet when one of the three is switched on and
results are loaded.

**Prints.** The SVG print, the PDF and PostScript print and the PNG print hold the line when
the screen does, at the page's top left, in the same colour. SVG: at 8, 20 of a 1000 by 700
page, where the screen has it. PDF and PostScript: under the page's title line, 20 points from
the page's left edge and 34 from its top, in the title's font (the printed view is centred on
the page, so the view's corner is not the page's).

**OP Analyzer.** Tools > `OP Analyzer` opened on a sheet that shows the line says so where it
names the run: `the last run of tb_bandgap: values of the run before an edit`. `Apply to
sheet` is as it was. The tips of that window explain its fields and name no run. The block of
values beside each device on the sheet has the one line at the top left as its mark.

**Cost.** The sheet's number is worked out again only when the sheet changed (once per edit,
where the autosave file is written too) and at a load. A redraw compares integers and looks
up one name; nothing at a redraw grows with the sheet.

## Limits

- **After a restart of xschem nothing says it**: yesterday's values drawn on a bench that
  was saved after them carry no line (the reference is then the sheet as it is when the
  values are loaded). See Open 1.
- **A block's reference is the block as first shown** after the last new results, not the
  block the netlister read: a block edited before the run and not saved is not marked.
- **What is not in the comparison**: the sheet's own netlist text (the global attribute,
  edited with `q` on nothing) and a symbol edited in place change the netlist and bring no
  line; nor does a text or a drawn shape (those are not in a netlist).
- **The references are one set for the session, not one per window**: new results of ANOTHER
  design that come with a netlist of their own empty the list of edited sheets and let the
  references of blocks expire, so an edited block of the first design, shown again after
  that, has no line.
- **Results of another saved state** (another deck) drawn after a netlist of this session
  are held against that netlist's sheet, as every result with no new netlist is.
- **A netlist written again while a run is under way**, after an edit: by the rule the
  reference moves to the edited sheet. In the second reader's measurement (Simulation >
  `Netlist` during a run, after a Delete) the line stood when the run ended; not looked into.
- **A second tab that still shows the values of an earlier run** is compared with the netlist
  of the latest values drawn in the session.
- Two tabs that hold different content for one sheet (one with an unsaved edit, one as on
  disk): each shows its own state on that sheet; a third tab down in a block of the design
  follows the one that was asked last.
- OP Analyzer's sentence was read in the suite (with the ASE-L session stood in for), not in
  the window on the bench.
- A campaign and `Re-run Point` were not driven in ASE-L: the suite's rows give new results
  with no netlist, which is what a campaign's next point is. Simulation > `Run` was driven on
  the bench (Delete `V1`: 791; `Run`: 791; `Netlist and Run`: 0).
- The other two value switches, the line at other zooms and the pin layer switched off were
  not measured; the PDF line's place is read in the PostScript text, not on a rendered page. The hover tip on a device was not obtained (the second reader could not obtain
  one either).

## Open

1. **After a restart.** A rule on file times (the sheet file's against the results') would
   mark yesterday's values on a bench saved after them. Not built, by the ruling: the user's
   to decide.
2. **The look.** Built: one line at the top left of the sheet. The others, with what each
   would take: every value drawn in another colour or struck through (the three text
   renderers and the overlay's cache, per value); a mark after each value, such as `?` (the
   same places, and every width changes); the line in ASE-L's status bar as well (issue 1940's
   entries); the tick's label in the menu changed.
3. **The words** of the line, and of OP Analyzer's.
4. **A move alone** counts as an edit. The alternative: only edits that change the netlist
   (needs a netlist compare at the edit).
5. **A read-only block below an edited bench shows the line**: a designer reads "before an
   edit" on a sheet nobody edited. The alternative: the line only on the sheet that differs.
6. **The hover tips and `Apply to sheet`**: say there too that the values are of the run
   before an edit, or leave them. More than a line each.
7. **A block edited before the run and not saved** (the limit above): compare with the block
   the netlister read.
