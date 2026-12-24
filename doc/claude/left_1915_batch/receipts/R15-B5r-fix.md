# R15-B5r: the overbar on pins and wire labels (issue 2389)

Built in a linked worktree at `785b782e3`; the tree of before is `5b01cb08e`. The records of
the runs are kept outside the tree, with the batch's other records. Issue file:
`doc/claude/issues/2389-the-overbar-on-pins-and-wire-labels.md`. Suite:
`tests/headless/test_overbar_2389.tcl` (registered in `hcases` and `dcases`).

## What was asked

The user, 23 December: "_NAME should display as NAME with a bar above it to indicate the
polarity. The property form (and create form) for label and pin will gain a checkbox for
'Overbar'. If checked, then any name with a leading underscore will cause the display of that
name to have a horizontal bar above the name. So, for a bus, name1,_name2,name3 will display as
name1,name2,name3 with bar only over name2." And the answers to four questions: the bar also
on the pin names of a block's symbol, carried over when the symbol is made from the schematic;
for `_data[3:0]` the bar over the name only; the create form remembers the last choice.

## "Today", measured first on the code before

- The tree held no word `overbar` but in `src/symgen.awk`, an import tool of its own that
  draws a line over a pin name written `\_NAME\_`. Untouched.
- A copy of the new suite run on the tree of before (`before/before_disp.log` in the records):
  every row of the rule, of the bar, of the exports, of the symbol roads and of the forms is
  red there; the rows that hold are the controls (the netlists, the twins with no tick, a
  ticked name with no underscore). The copy answers "no such command" where the question of
  the rule is not a command yet, and it ends at its timeout in the forms' later rows.

## What changed

**The rule, once** (`src/draw.c`): `overbar_split()` takes the name as it is shown and gives
back the string as drawn and the bars as byte places in it. `xschem overbar_split <name>`
(`scheduler()`, src/scheduler.c) answers it to a script. Every road below reads this one
function through `overbar_begin()` (a string function's own copy of the text, exchanged for
the string as drawn) or `overbar_shown()` (a box site's measure).

**The tick** is `overbar=true`, read as the tree's other true/false attributes:

- on an instance of a label or pin: `set_inst_flags()` sets `INST_OVERBAR`; it bars the
  symbol's text spelled `@lab` (`sym_text_overbar()`);
- on a text: `set_text_flags()` sets `TEXT_OVERBAR`; it bars that text wherever it is drawn
  (in an instance of its symbol, in the symbol's own window, on a sheet);
- on a symbol pin that owns its name: `pin_name_overbar()` reads the pin's own attributes.

**How a road learns it.** The string functions take no flags, so the caller arms the tick
around its one call (`overbar_arm()`), at the sites that already carry the stacked-label
transform and at the sheet's own text sites: `draw_symbol()`, `draw_temp_symbol_parts()`,
`draw_temp_string_parts()`, `inst_text_bbox()`, `draw()`, `create_text()` (src/draw.c,
src/actions.c); `draw_sel_entry()` (src/move.c); `select_text()`, `unselect_all()`,
`symbol_bbox_at()` (src/select.c); `svg_draw_symbol()`, `svg_draw()` (src/svgdraw.c);
`ps_draw_symbol()`, `create_ps()` (src/psprint.c). A road that is not armed draws the name as
written.

**The bar, per road.**

- Screen and PNG with cairo: `cairo_draw_overbars()`, called by `cairo_draw_string_line()`;
  `draw_string_cairo()` hands each line its bars. Ends from the font's own advances; height
  from the taller of the capitals and the name's ink; set on whole pixels.
- Screen without cairo and the exports in the vector font: `overbar_vector_bar()`, drawn by
  `draw_string()`, `old_svg_draw_string()`, `old_ps_draw_string()`.
- SVG with text as text: `svg_draw_string_line()` writes the text and then one path for each
  bar, in the form of every other line of the file (the layer's class, the page's own
  coordinates), measured by `overbar_measure()` with the font's own measures, not the ones
  fitted to this screen's pixels: the file is drawn by another program at another size. (In a
  window 600 wide the fitted measures set the bar 4.3 above a letter 2.5 high; row E4 holds
  the height against the font's size at every size.) `svg_draw_string()` asks
  `overbar_can_measure()` first and keeps the name as written where no font can be measured.
- PostScript and PDF with text as text: `ps_draw_string_line()` lets the printer measure the
  text before the name and the name in its own font and stroke the bar; `ps_draw_string()`.

**The forms** (`src/xschem.tcl`, `src/property_form.tcl`): `overbar_true`, `overbar_in_props`,
`overbar_first` (new); `addlabel::open`, `addlabel::arm`, `addlabel::on_overbar_change` (new);
`addpin::open`, `addpin::arm`, `addpin::on_overbar_change` (new); `schpin::edit_form`,
`schpin::apply`, `schpin::holds_typed`; `slickprop::inst_schema`; the setting
`overbar_default` (`set_ne`, shipped 0). The engine reads the forms' tick as it reads their
other choices: `place_wire_label()`, `place_sch_pin()` (src/actions.c, one more argument
each), the arms `add_wire_label -place`, `add_sch_pin -place`, `add_symbol_pin -place` of
`scheduler()`.

**Symbols**: `src/make_sym.awk`, `src/make_sym_lcc.awk` (`overbar_of()` new);
`modify_symbol_pins`, `schpins_to_sympins` (src/xschem.tcl). A symbol pin that owns its name:
`pin_overbar_set()` (new), `synth_pin_views()`, `pin_view_refresh()` (src/actions.c); the
scripted `add_symbol_pin x y name dir draw noline selected overbar` and the line
`end_move_copy_logged()` (src/callback.c) writes for a pin put down ticked.

`xwin_exit()` (src/xinit.c) frees the measure's buffer.

## Every choice built that the request does not spell out

1. A line end separates members as a comma does (a label drawn stacked has line ends where
   its commas were).
2. Blanks before a member are kept and looked past; blanks at its end are not under the bar.
3. A member that is only `_`, or `_` and a range, is drawn as written.
4. The attribute's name and value: `overbar=true`; `1`, `yes`, `on` read as true.
5. The setting's name: `overbar_default`.
6. Each of the two create forms keeps its own remembered tick.
7. A text of a sheet that carries the attribute is drawn by the rule too (it is the same
   flag that serves the symbol's pin-name text).
8. The symbol's pin record keeps `overbar=true` beside its name, as it keeps a pin's other
   attributes (the netlists are the same with it: row Y8).
9. The bar's measures: thickness 0.07 of the font's size (0.11 for a bold face), gap 0.09,
   one pixel at least each; where the letters are small the bar may lie one pixel above the
   line's box.
10. SVG with text as text: the bar is a line of the file's own, in the form of the file's
    other lines; with no font to measure the name stays as written.
11. A symbol pin that owns its name takes the tick on the pin, and the Add Pin form in a
    symbol's window writes it; its session-log line ends with the word `overbar`.

## Rows, and how each was seen red

On the tree of before (a copy of the suite, display arm): rows S1 to S14, A2, A4, E1 to E6,
E8, E9, Y1, Y3 to Y7, D1, D3 to D5, D7 to D9 and F1 to F7 are red; A1, A3, A5, A6, E0, N1 to
N3, Y2, Y8, D2, D6, D10 hold (controls). Rows Y9, D11, F15, F16 were written after that run.
There the suite does not end by itself: a form's later row waits for a widget that tree does
not have, and the run stops at its time limit.

Mutants (records, `mutants/`): one replacement each, the tree built again for a C mutant, the
suite run, the file put back.

| mutant | red rows |
|---|---|
| the underscore stays in the drawn name (`overbar_split()`) | S1 to S7, S10 to S13, A2, A4, E1, E2, E3, E5, Y6, Y6b, Y7, E8, E9 |
| the bar runs over the range too (`overbar_split()`) | S2, S3, S6, S11, S12, S13, E2, D3 |
| the bar where the tick is off (`sym_text_overbar()`) | A2, A4, E1 to E6, D2, D6, D10 |
| the screen's bar dropped (`cairo_draw_string_line()`) | D1, D3, D4, D5, D7, D8, D9, D11, E8, E9 |
| the SVG file's bar dropped (`svg_draw_string_line()`) | E1 to E4, Y6b; E8, E9 where a display is |
| the PostScript's bar dropped (`ps_draw_string_line()`) | E5, Y6, Y7, Y9 |
| Make symbol drops the tick (`make_sym.awk`) | Y1, Y6, Y6b, D8 |
| the symbol that carries its sheet drops it (`make_sym_lcc.awk`) | Y4 |
| pins added to a symbol drop it (`modify_symbol_pins`) | Y3 |
| symbol pins from selected pins drop it (`schpins_to_sympins`) | Y5 |
| the create form forgets its box (`addlabel::open`) | F2, and F3, F4, F7, F8 that build on it |
| a pin that owns its name ignores the tick (`pin_name_overbar()`) | Y7 |

Rows turned in a neighbour: `V25` and `V28` of `tests/headless/test_add_wire_label.tcl` held
"exactly one bool row for a label" and "the form owns `vjust`"; they now hold the two rows in
their order and the two owned tokens.

## Gaps I know of

- The screen without cairo and PostScript in the vector font were not run (no such build on
  the machine; no setting of a running xschem reaches the second). The changed C files were
  compiled for syntax with `HAS_CAIRO 0`.
- The place of the PostScript's bar is asserted as program text and was looked at through
  `gs`; no row measures it as pixels.
- The SVG file was looked at through two renderers. librsvg (through gdk-pixbuf's loader)
  draws it as the screen does, the turned texts and the block's pins too. ImageMagick's own
  renderer draws the bars thin (it takes the class's line width), a little long in its
  narrower font, and it draws turned texts elsewhere than the file says (the twins with no
  tick too). No browser was at hand. Rows E8 and E9 hold the file's coordinates against the
  screen's bar.
- The form of a symbol's own pin and the form of a text have no `Overbar` box. (The first of
  the two has it since the second commit: see below.)

## The second commit: what a second reading found, and what was done

A second reading of the first commit found no high fault, six of the middle kind and eight
low ones. What this commit does about each:

- **Selected, the bar lay on the box's edge.** In the look `Bright with box`, under the
  pointer and in hand the edge of the box ran along the bar (row 0, 1 and 2 of the box with
  letters 7, 17 and 58 pixels high). The box of a barred text now holds a strip above the
  bar (`overbar_grow_box()`), counted in pixels at measure time: the bar's far edge, the gap
  once more, a row for the edge and half the edge's width, less the font's ascent. Measured
  after: the bar is row 3, 4 and 7 of the box; a real click on the bar's own row picks the
  label and the pin at all three sizes (it picked nothing at 7 pixels before). The bar's own
  pixels did not move. Kept boxes are measured again when the zoom changes
  (`overbar_boxes_sync()`), and the wiring code reads the box without the strip
  (`INST_BARBOX`, `inst_wire_box()`). Not done by setting the bar lower: under it are the
  letters.
- **A tick on a line of its own was lost on the way to the symbol.** `schpins_to_sympins`
  took a pin's record to be its first line. It and `modify_symbol_pins` now read records
  whole (`sch_text_records`).
- **Tab stopped at the direction's box of Add Pin**, so the box `Overbar` under it could not
  be reached by the keyboard. The box's key binding lets Tab and Shift-Tab go on; the same
  binding stood in the form of a symbol's pin, behind which this commit puts its new box,
  and was cured the same way. The Calculator's two boxes with that binding are not part of
  this and were left.
- **Modify left a tick of the sheet's pin unsaid.** Modify keeps its rule; it now names the
  pins whose tick differs and the two cures.
- **The vector font's bar ran along the capitals' tops.** It lies above the letters' cell
  now, inside the strip.
- **Rows were missing where a draw site asks for the tick.** Eight one-line changes of the
  second reading stayed green on the first commit's suite. Each is red now in a row of its
  own; the table is below.
- **The form of a symbol's own pin** has the box (it was listed under Gaps above).
- The papers: undo of a tick alone; the Limits (angle brackets, thousands of barred members,
  a later member in a viewer with another font, Modify, the vector font, the strip in pixels,
  the look `Classic`); where a comma list is one label.

Each line was changed by itself in the built tree, the suite run, the file put back and
compared with its kept copy:

| the change | what it breaks | red rows |
|---|---|---|
| `draw_temp_symbol_parts()` never arms | a label in hand shows no bar | D13, D13b |
| `draw_sel_entry()` (move.c) never arms | a text of the sheet in hand shows no bar | D16 |
| `select_text()` and `unselect_all()` never arm | a selected text in the look `Classic` | D15c |
| `draw()` never arms a text of the sheet | no text of the sheet shows a bar | D14, D15, D15b, D16, D16b |
| `draw_symbol()` never arms a pin's own name | the screen | D17 |
| the same line of svgdraw.c | the SVG file | Y7b |
| the PostScript bar's lift turned downward | the bar under the text | E10 |
| the disarm after a symbol's text taken out | the tick stays armed | D18 |
| the box does not grow | the edge on the bar | D11, D12, D13, D15, D15b, D16 (and E6b: the vector bar then sticks out of the box) |
| records read line by line again | a tick on its own line | Y5b |
| Tab trapped in Add Pin's direction box | the keyboard | F17 |
| Tab trapped in the pin form's direction box | the keyboard | F18 |
| the pin form without its box | | Y10, Y11, Y12 |
| Modify says nothing | | Y13 |
| the vector bar back on the capitals' tops | | E6b |
| the text of a pin's name does not follow the pin | | Y12 |

Not built on purpose (older, each on a list of its own): a symbol with no text record shows
no pin's own name on the screen; Edit Pin takes one step of undo for each attribute changed in
one OK; a form that takes an attribute off leaves a blank before the record's closing brace;
that Modify follows the tick; PostScript's stacked label.

Still not run: a build without cairo. The rows that read a text of the SVG file or the
letters of the screen print `skip:` there; that was shown by running a copy of the suite with
the build's answer forced to "no cairo" (no red row, the `skip:` lines printed). The changed
C files were compiled for syntax with `HAS_CAIRO 0`.

## The third commit: the fit, the zoom, the undo in memory

What the second commit left wrong. It measured the whole NAME of every barred instance again
at every zoom, to bring the strip above the bar to the zoom. A name's width in sheet units
moves with the zoom (the letters are fitted to whole pixels), and Zoom full reads the kept
boxes of the zoom it leaves. On a sheet whose outermost thing on a side is a ticked name the
fit therefore followed the zooms before it. Measured on a sheet of four ticked labels at its
four edges, the scale of the view after Zoom full:

| | the second commit | this commit |
|---|---|---|
| after the load, then three more presses (a display) | 0.879190, 0.869162, 0.873241, 0.865446 | 0.879190 four times |
| the first press after twenty steps out (a display) | 1.136728 | 0.879190 |
| the first press after twenty steps out (no display) | 1.125361, and it stayed | 0.870398, as after the load |
| the SVG file of the fitted sheet after 6, 10 and 20 steps out | three other files | the same bytes |

What this commit does:

- **The name is measured when the instance is, never by a zoom.** The instance keeps beside
  its box how much of it is the strip (`bar_x`, `bar_y`). `overbar_boxes_sync()` no longer
  measures the instance: `symbol_bbox_strip()` takes the old strip off, measures at the zoom
  as it is into its own variables, and puts the strip side where that measure has it, never
  inward of the box without the strip. It writes nothing else of the instance.
- **The sheet's extent is taken without the strip** (`calc_drawing_bbox()`), so the fit and
  the exports of the whole sheet do not follow the zoom.
- **The box the wiring reads is written at a measure only.** It was written again at every
  zoom by the same call; it is now the same at every zoom.
- **The undo in memory** puts back each instance whole, with the strip of the zoom of its
  time: the restore makes the next draw bring the strips to the zoom.
- **A move, a copy or a placement given up after a zoom in hand** left the other barred
  instances' strips at the zoom before until the next draw: the give-up's own end now brings
  them.
- **Modify's sentence** says `those pins` and `each pin` for several pins, `that pin` for
  one.
- The row of the symbol pin's form asks every 100 ms whether the form's box is on the screen
  in place of one fixed wait.
- A constant of the vector font's bar that no code read is gone.

Rows: Z1 to Z5 with Z1b, F19, Y13c. Each of the Z rows and F19 was seen red on the binary of
the second commit, started with the tree's Tcl files, and on built changes of one line each:
the zoom measuring the instance whole again (Z1, Z1b, Z2, Z3, Z4), the extent reading the
kept box again (Z1b, Z2), the undo's restore without its line (Z5), the give-up's end without
its line (F19). The extent's change was green at first: on the sheet of four labels no
strip is the sheet's edge. Z1b is a second sheet, on which it is.

Looked at, off screen: the PNG, the PostScript and the SVG of a sheet whose top edge is a
level ticked label, fitted: the bar is whole, in the margin the fit leaves. One case is not:
the vector font's SVG at the fit of a sheet that holds one short barred label and nothing
else (the issue file's Limits).

The screen of a build without cairo was built once after the second commit and looked at:
the bar stands clear of the capitals, and the suite is green there with its `skip:` lines.
The pictures are kept with the records of that work. No row reads that screen. For this
commit a binary without cairo was built again from the same source files and the suite run
on it with the tree's Tcl files: green with a display and with none; the rows Z, Y13c and
F19 are among those that run there.

Cost, not changed in kind: a zoom step still measures every barred instance once, where the
second commit measured it twice. 2000 ticked labels, ten zoom steps in a row, the whole
sheet in view: 310 and 345 ms (the second commit 531 to 611, the same sheet with no tick
110, the tree before the feature 93 to 113); a part at reading size: 206 ms (the second
commit 411 to 467, no tick 40, before the feature 33). It is a Limit line of the issue.

## The fourth commit: the picture of a selection keeps the bar

What the third commit left wrong. The picture of a SELECTION (`xschem print png|svg|pdf|eps`
with something selected; the menu's `... Selection Export` entries) is cut at the
selection's extent with no margin, and since the third commit that extent is taken without
the strip above a bar. Fourteen kinds of ticked name, each exported alone beside its twin:
in 5 of the 14 the PNG had the twin's bytes, the name stood there with no bar (a label
turned by a quarter, the same flipped, the same off the grid, an output pin turned by a
quarter, a level label placed upside down); in the other nine the bar lay on the picture's
first row; in the SVG the bar's outer edge was 0.4 of a pixel inside the frame.

What this commit does: ONE helper, `print_selection_cut()` (src/scheduler.c), for the six
cuts of the three print branches (a size given, and none). It sets the view for the
extent, has the selected barred names measured at THAT zoom (`selection_bars_extent()`,
src/select.c: instances that show a name under a bar and ticked texts of the sheet, into
locals, no kept box written), and where the extent grew sets the view again, a few times at
most. So the cut holds the strip as it is at the picture's own zoom, and the picture is the
same file whatever zooms the session went through. `calc_drawing_bbox()` and its other
readers are as they were.

After it: 14 of 14 PNG pictures differ from the twin's and hold the bar by itself, three
to five clear lines from the edge with no size given, seven to thirteen with one; 14 of 14 EPS
pictures hold it; the PNG, SVG and EPS of each of the fourteen have the same bytes as
loaded, after twenty steps out and after ten steps in. The PDF of a turned name and the PDF
with a size given were looked at, one each: the bar is whole.

Rows Q1 to Q5 (and Q5b); row Z4 has a control that a strip is there. Q1 and Q5 were seen
red on the binary of the third commit, and on a built change in which the helper does not
ask for the strip. The other rows of Q hold on that binary too: they keep what the third
commit made true (the same file after any zooms, the kept boxes after a picture, the
selection's extent without the strip).

## Join

Places another item of the same batch may touch:

- `place_sch_pin()` and `place_wire_label()` (src/actions.c, src/xschem.h): one more argument
  each, appended on a line of its own after the line that builds the attributes; the label
  and symbol lookups above it are untouched.
- `scheduler()`: the arms `add_symbol_pin`, `add_sch_pin`, `add_wire_label`, and a new arm
  `overbar_split` after `origin`.
- `end_move_copy_logged()` (src/callback.c): the symbol pin's line may end with one more word.
- `slickprop::inst_schema` (src/property_form.tcl): a second row for `type=label`.
- `tests/run_regression.tcl`: one line in each list before `test_no_untitled_litter`.
- `src/startup_quiz_bank.tcl`: one entry appended, topic `Overbar`.
- `tests/headless/test_add_wire_label.tcl`: rows `V25`, `V28`.
- `doc/claude/issues/NUMBERING.md`: one line before the pointer.
