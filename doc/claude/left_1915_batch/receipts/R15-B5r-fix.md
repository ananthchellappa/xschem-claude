# R15-B5r: the overbar on pins and wire labels (issue 2389)

Built in the worktree `/home/analog/g15r` at `785b782e3`; the tree of before is `5b01cb08e`.
Records of the runs: `/home/analog/gbs15/R15/B5/r/`. Issue file:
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
- The form of a symbol's own pin and the form of a text have no `Overbar` box.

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
