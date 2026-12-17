# 2310 — A text with its edge on a selection rectangle's edge is named by itself in the session log

**STAMP:** `v1 claim=fixed tree=87d1c663c stamped=2026-12-16 fix=taken open=2`

Item N of the fourth batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the decision `rectangle-line-with-its-edge-on-a-texts-edge` (taken by the batch's driver on the
live page of decisions, under the user's words of 11 December 2026; first written down as a
Limit of issue 2251: "the largest shape's ONE line ... can replay otherwise at another zoom
where its edge lies on the edge of a text"). Receipt:
`doc/claude/left_1915_batch/receipts/R15-N-fix.md`. Suite:
`tests/headless/test_text_edge_line_2310.tcl` (registered, both lists; row C runs on every
arm, rows M, T, B, S, K and L read the session log on a display and run with `--logdir`).
The rule below was made wider in the repair pass of 17 December, on the rulings of the
batch's driver after the second reading (`Repair pass (17 December)` in the receipt).

## What a user did and saw

A selection rectangle writes one line into the session log, `xschem select_inside` with the
rectangle's four figures (issue 2251). The line is proved before it is written: in the
session's view it selects what the hand's rectangle selected.

A text is held by its box, and the box of a text is measured with the font of the view: at
another zoom the box's edge lies a little elsewhere. So where the rectangle's edge lay
right on the edge of a text, the same line given again at another zoom did not select the
same:

- **A rectangle dragged out until its right edge passed the edge of a text, and back to a
  shape that holds nothing** (with `incremental_select` on the text stays taken). The log
  held the one line of the largest shape of the way. Given again in an xschem that showed
  the sheet at another zoom, the line took nothing: the session had the text selected, the
  replay had nothing, and the Delete key after it deleted the text in the session alone.
- **The same with a plain rectangle** whose release lay on the text's edge.
- **The other way round**: a rectangle that left a text out by a hair took that text when
  its line was given again at another zoom, and the Delete key then deleted a text the
  session had kept.
- **A rectangle dragged to the left** (it takes what it touches) that touched a text by a
  hair, and **a rectangle with Alt held** (it takes what it holds off the selection) with
  the text's edge on its edge: the same, each at another zoom.
- **A rectangle whose edge lay a pixel or two beyond a text's edge.** On the tree's
  `sky130_tests_ase/test_comparator` sheet (38 texts; a text of size 0.4 is 7 pixels high in
  its whole-sheet view) a rectangle dragged in a window of 1307x1040 with its right edge 6.07
  sheet units (1.8 pixels) past the right edge of the text `VCC` took 19 objects, `VCC` among
  them. Given again in a fresh xschem on a 1366x768 screen (window 1110x713) the text's box
  was 7.13 units wider, 0.178 of the box, and the line took 18: after the Delete key the
  session's sheet held 33 texts and the replay's 34 (the second reader's case).


## What it does now

**Behind the rectangle's line, the file of the session log names every text the rectangle
decided**, each with the mark the session ended with:

- every text the rectangle's area **holds** (the session took it, or with Alt held took it
  off the selection),
- every text the area **touches without taking**, and
- every text that lies outside the area within one eighth of the text's own width and height.

For the rectangle of the comparator sheet above the file holds eleven lines:

    xschem select_inside 3284.908037 -539.407039 3676.203125 -164.833963 replace nostretch
    xschem select text 6 clear
    xschem select text 7 clear
    xschem select text 9
    xschem select text 10
    xschem select text 12
    xschem select text 13 clear
    xschem select text 14 clear
    xschem select text 15
    xschem select text 16
    xschem select text 18 clear

A text named by its number is found at any zoom, in a window of any size, with any font and
without a display, so the log given again ends with that text selected, or not selected, as
the session did, and the next key acts on the same objects. That case now ends as the session
in the fresh xschem on the other screen: 19 objects selected, and after the Delete key 33
texts on both sides, `u` and the redo the same.

**A rectangle that takes what it HOLDS replays as the session at any view.** A text it holds
or touches is named. A text wholly outside it cannot be taken when the line is given again:
the box of a text holds the text's anchor at every view (measured at two views for each kind
of rows K1 to K5), the anchor does not move, and a rectangle takes a text only when it holds
the whole box. Rows K1 to K5: texts of size 0.2, 0.4 and 1, a centred one and a turned one,
each at the two zooms of the display that move an edge of its box most (0.31 to 0.54 of the
box, far beyond an eighth), the rectangle's edge between the two places of the text's edge,
the log given again at the other zoom in a window of another size: the text taken stays
taken, the text left out stays out. Rows T1 to T5: the text with its edge on the rectangle's
edge, given again at the other zoom in the same xschem, in a fresh xschem on a display and in
a fresh xschem without one, with the Delete key, `u` and the redo after it. Rows S1 to S3:
the same line from a rectangle with Shift held, on a sheet one level down, in a second tab.

**Which texts are named** is one test for each text of the sheet, in
`rect_line_edge_texts()`: the rectangle's area, made larger on every side by one eighth of
the text's own width and height, touches the text's box. A text further outside than that
gets no line (row B2), and a rectangle that reaches no text writes its one line as before
(row B1).

**What it costs.** One line for each text the rectangle reaches. Measured by the closing
read in the user's own form on two benches of the tree, with the rule as built:
`test_comparator` 68 lines in 5 of 23 rectangles (the quarters 3, 16 and 4, the left half 7,
the whole sheet 38; the 18 rectangles round single devices none), `tb_bandgap_opamp` 49
lines in 6 of 22 (3, 14, 6, 3, 22, and 1 round a label with a text near it). So about three
lines a rectangle over ALL rectangles, 8 to 14 for one that reaches texts, none for a
rectangle round a single device. The tree's sheets hold 41 texts at most; half an hour at
one rectangle a minute adds about 90 lines there. A rectangle round a whole sheet of 5000
texts writes 5000 lines, 119 kB, where it wrote 89 bytes; its release took 133 to 134 ms
where it took 128 to 134 ms (20000 texts: 20000 lines, 489 kB, 437 to 475 ms against 421 to
503 ms; one machine, a private display, three releases each). Given again, a line costs
about 0.1 ms, as the closing read measured it in a fresh xschem: the log of that whole-sheet
rectangle replays in 476 to 519 ms where the one line of before took 74 to 86 ms (20000
texts: 2.5 s against 0.3 s). The lines stay one for each text, with no line that holds a
list: an xschem of before reads each of them right.

**What the Command window shows is what it showed before**: the rectangle's line. The
texts' lines go to the log's file alone.

**The rectangle's own line is byte for byte what it was**, and where no one line gives the
session's end (issue 2251: the rectangle's line followed by lines that name single objects,
all in the file alone, and one count line shown) a text those lines do not name already is
named behind them and counted in the count line.

Wires, devices and shapes are held by their coordinates, which no zoom moves: nothing is
added for them.

## Limits

- **A rectangle that takes what it TOUCHES (dragged to the left) and a text that lay further
  from it than an eighth of the text's box at the session's view.** That text is not named;
  at a view where its box is larger the same area touches it, and the line given again there
  takes a text the session did not have (row L1 pins it: a text of size 0.4, the session's
  rectangle beyond the band, the replay takes the text). How far a box moves, as the second
  reader measured it on 58 texts at the whole-sheet zooms of four benches of the tree (the
  band is 0.125 of the box): the worst movement of an edge between neighbouring whole-sheet
  zooms below 2 is 0.457 of the box at size 0.2, 0.224 at size 0.3, 0.146 at size 0.4, 0.064
  at size 0.6 and 0.075 at size 1.0; between zooms 2 and 4 every size up to 1.0 is outside
  the band for some string (0.129 to 0.520), a Monospace text 0.214, while turned, mirrored,
  three-line, centred and Serif texts stay inside (0.035 to 0.069); between zooms 4 and 11
  every kind is outside. The whole-sheet zooms of the tree's benches lie in that range
  (`cmos_example` 2.09 / 1.78, `mos_power_ampli` 2.17 / 1.44, `test_comparator` 3.94 / 3.34,
  `tb_bandgap_opamp` 2.51 / 2.13: stock window / the user's window). It takes a replay at
  another window size or zoom than the session's: with the same settings on both sides the
  zoom is the session's and nothing moves. A text the touching rectangle touched, held or
  came within the band of is named, as for every rectangle.
- **An xschem without a display measures a text with a font too** (`create_memory_cairo_ctx()`),
  so its text boxes move with the zoom as a display's do. How far its figures lie from a
  display's at one zoom was not measured.
- **The text is named by its number on the sheet**, as the lines of issues 2225, 2243 and
  2251 name single objects: given again on a sheet whose texts stand in another order it
  names another text.
- **The file grows by a line for each text a rectangle reaches** (the figures above): a
  rectangle round a sheet of thousands of texts writes thousands of lines.
- **Only the rectangle of the hand.** A typed `xschem select_inside` writes the line that
  was typed and nothing behind it, as before; the band of a pick mode writes no line, as
  before.
- **A rectangle that changed nothing writes no line at all**, as before (issue 2251): a text
  near it is then not named either, and nothing of the log depends on the zoom.
- **A log written before this issue** has no such line and replays as it did; an xschem of
  before this issue reads the new line as it reads any `xschem select text`.
- **Not driven** (read): the fallback of issue 2251 with a text in the area (a way that is
  no one shape); a rectangle given up by Escape; the classic selection look; a text with a
  font of its own; a mirrored text; a second window (a second tab is row S3); a text of
  size 1 whose RIGHT edge moves beyond the band (on the suite's display its lower edge does).

## Open (the user's to decide)

Both are built as the batch's driver ruled on 17 December.

1. **The texts' lines are not shown in the Command window** (built: the file alone, and no
   count line). The other option: show them, or show one line that says how many texts are
   named in the file, as issue 2251 does where no one line gives the end.
2. **How far outside the rectangle a text is still named**, an eighth of the text's own box
   (built). It matters only for a rectangle that takes what it touches (the first Limit): a
   wider band names more texts for nothing; a narrower one misses more views.
