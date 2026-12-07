# 1944 — The sky130 npn shows its multiplier only when it is not 1, left of the bar under the base

**STAMP:** `v1 claim=fixed tree=0104ce013 stamped=2026-12-07 fix=taken open=6`

Item P of the sixth round of the batch `doc/claude/left_1915_batch/`: two cards of the
batch's decision page, answered by the user on the morning of 2026-12-07 (Open 1 and 2 of
issue 1943). The receipt is `doc/claude/left_1915_batch/receipts/R6-P-fix.md`; the probes,
logs and pictures are in `/home/analog/gbs15/R6/P/`.

## What a user did and saw

Issue 1943 made `sky130_fd_pr/npn_05v5` show its multiplier: after the model name, on the
model's line, and at 1 too. So every npn on every sheet read `npn_05v5_w1p00l2p00 m=1`.
The user's answer: "We don't display ns=1 for resistors. So, this (display even m=1) was a
poor call. Why add clutter? Only display when m>1". And for the place they chose the
runner-up: left of the bar, under the base, on a line of its own, close to the transistor.

## What it does now

- **An npn whose multiplier is 1 shows no multiplier.** The model's line is the model
  alone again. That holds for `m=1`, for an npn with no `m` of its own (the line deleted
  in the property form, or an older sheet), for `m=` left blank, and for another decimal
  spelling of one (`1.0`, `01`). `1.`, `1.00` and ` 1 ` (blanks around it) are hidden
  too; `+1` and `1e0` show as typed. Never `m=` with nothing after it. The netlist gets
  `m=1 mult=1` in the first three cases and the spelling as typed otherwise.
- **Anything else shows as typed**, as `m=` and the value: `m=4`, `m=0`, `m=0.5`, a
  parameter name (`m=mult_total`), an expression in braces or quotes (`m={2*N}`,
  `m='2*N'`), `m=1e0`, `m=08`. It is not known to be 1, so it is on the sheet. The value
  on the sheet is the value in the netlist line.
- **Where**: on a line of its own left of the bar, under the base line, ending at the bar.
  On a flipped npn it is the mirror image: right of the bar, where the base then is. Turned
  npn follow. Set `m=4` in the property form (`q`), OK: the sheet reads `m=4` there; set it
  back to 1: the line is gone; `u` twice walks back the two edits.
- **Screen and exports alike**: the picture on screen, SVG and PostScript carry `m=4` once
  and nothing for an npn at 1 (measured on a copy of the bench `test_bipolar`); PNG shows
  the same picture; PDF is made and was not read back as text.
- **Nothing else moved.** The `format` lines are untouched: the netlist of `test_bipolar`
  is the same bytes with the symbol as it is and with a copy that has no multiplier text.
  `pnp_05v5` is unchanged and still shows `m=1` (the user's answer on the card about the
  two bipolars).

## How

One text record of the symbol, an expression the editor evaluates when it draws the sheet:
the form the library's resistors already use to leave out `ns=1`. No C and no Tcl of the
tree changed. The expression is evaluated by `tcl_hook2` (`src/token.c`) through
`tclpropeval2` (`src/xschem.tcl`), as every `tcleval(` text of the library is.

## What it costs

The expression runs at every redraw, once per npn. On a scratch sheet with 200 npn, all in
view with their texts drawn (private display, the machine shared, medians of 15 redraws,
three rounds each): a full redraw took 7.5 to 9.2 ms before and 12.1 to 12.2 ms after; a
turn of the mouse wheel 8.2 to 10.8 ms before and 13.4 ms after; a move of a middle-button
drag 7.5 to 9.9 ms before and 12.7 ms after: 3 to 4.5 ms more per redraw, with the load
average at 3.4 to 5.3. The second reader, on the same sheet size with the load average at 8
to 18 (three rounds alternating before and after, medians of 25 redraws): 10.3 to 15.1 ms
before, 15.6 to 22.3 ms after, 4 to 11 ms more per redraw. Together: 3 to 11 ms more for
200 npn, 15 to 55 microseconds per npn per redraw, more on a busy machine. Not felt at
200, by either measure.

## The place, measured

- **By pixels** (row MS14): one npn per orientation with a wire straight out of every pin,
  a label on `s` and a ground on `e`, pictured with `m=8`, with `m=mult_total` and with
  `m=1`. In the eight orientations the ink the multiplier adds lies on the base's side of
  the bar, under the base line, and its box holds no other pixel. At `m=1` the picture is,
  pixel for pixel, the picture of the symbol with no multiplier record.
- **The record stands 5 units under the base line, not 2.5** as the fifth round's sketch
  of this place had it. At 2.5, on an npn turned upside down, the underside of a name with
  an underscore came inside the edge of the red square that marks the base pin (seen by
  pixels). At 5 it is clear.
- **Against the fifth round's table** of 224 cases (labels on each pin both ways, grounds,
  a supply, wires from each pin, a second npn; by the boxes of the drawn texts, the eight
  orientations): it meets 26 with `m=8` and 34 with a parameter name, the figures the card
  gave. They are: a label on the base pin (12), a base wire that goes straight down from
  the pin (8), a label on `s` with its text turned inward over the transistor (4), the
  corner of a ground on `s` and on `e` (1 each); with a long name also a base wire that
  goes out and then down close to the pin (8).
- **On the user's own sheets**, read as text, counts only: of 14 npn, 9 carry a multiplier
  that is not 1 and now show it in the new place; 5 show none. Nothing lies in that place
  on any of the 14, nor on the four npn of the tree's sheets (all four at 1: they show
  none).
- **The OP annotation** draws nothing on a bipolar by itself (no descriptor is registered
  for the type `npn`, issue 1943); the annotator sits where the designer places it.

## Rows

`tests/headless/test_sky130_multiplier_shown_1943.tcl` (changed; registered in `hcases`
since issue 1943). MS1 and MS2 are as they were: every sky130 symbol with a multiplier key
names it in a text that is on the sheet, and a symbol without one is caught. MS3 and MS5
to MS10 changed with the choice (they said `m=1` after the model; they now say nothing at
1 and `m=4` on a line of its own). MS11 to MS13 measure the new place with the boxes; MS14
is new and measures it with pixels. The rows about the place need a display and print a
`skip:` line without one. MS15 holds a limit as it is (an unbalanced brace in the value,
below): it was red on the fifth round's symbol, which drew the value as typed.

Two tip-of-the-day questions: `sky-npn-multiplier` (corrected) and
`sky-npn-multiplier-place` (new), topic `sky130 symbols`. The second one says only what
rows MS11 to MS14 check (clear of a label on `s` with its text outward and of a wire that
leaves a pin straight out); its sentence about a label on the base pin and a base wire
going down was taken out, because no row holds those two.

## Limits

- **A label on the base pin, and a base wire that goes straight down from the pin**, run
  into the multiplier (the table above). By pixels (the second reader): the wire runs
  through the text in 8 of the 8 orientations; a label on the base pin is within one unit
  of `m=8` in 4 of 8, and a ten-letter name lies on the label in 8 of 8. The user chose
  the place knowing it. No row holds these two cases.
- **A long value runs out under the base wire**, past the base pin: a parameter name of
  ten letters ends about 50 units left of the pin. A wire or a symbol placed just under
  the base wire there meets it.
- **A value of `m` with an unbalanced brace (`2*{N`, `a}b`) draws no multiplier, and
  nothing is said.** The property form takes the value. The npn then looks as it does at
  1, while the attribute and the netlist line carry the value as typed. The fifth round
  drew it as typed. There is no box and no line in the Command window; started with
  `--pipe`, one error line per such npn per redraw goes to the terminal. The rest of the
  sheet is drawn. The resistors do the same for `ns`, before and after this item. Row
  MS15 holds it as it is. See Open 4.
- **An attribute value can run Tcl when the sheet is drawn. That is not new with this
  item: the npn joins the library's standing form, and a narrower one than the
  resistors'.** Measured by the second reader on the code before this item: a resistor's
  `ns="[cmd]"` and `L="[cmd]"` already run the command at every draw, with no trick (the
  value goes through the resistor's `R=` text), and any attribute value that starts with
  `tcleval(` runs, on the npn's `m` too. A plain text object placed on the sheet and a
  FET's plain texts run nothing. After this item the npn's `m` runs a command only when
  the value closes a brace first (`1} + [cmd] + {1`, or `}}}; cmd; #`); `m="[cmd]"` is
  drawn as typed and nothing runs. See Open 3.
- **The npn's own symbol view shows the expression as a line of code**, and its
  zoom-to-fit is about 3.9 times smaller for it (0.121 units per pixel before, 0.475
  after; the second reader's measure), as the resistors' view already is (0.380). The
  insert dialog's preview fits the symbol the same way: read, not measured. See Open 5.
- **A spelling of one that is not plain decimal shows as typed**: `m=1e0`, `m=0x1`, `m=+1`.
- **An older release of xschem** evaluates the record the same way if it evaluates
  `tcleval(` texts at all (the expression uses only `string trim`, `expr` and `regexp`).
  Read in this tree's `tcl_hook2` and `tclpropeval2`; not measured, no other release is at
  hand. A tool that does not evaluate such texts would draw the expression itself.
- The stock symbols of `xschem_library/devices` are unchanged, as in issue 1943.

## Open

1. **Other spellings of one.** `m=1.0` and `m=01` show nothing, because they are 1. The
   resistors compare the text itself, so `ns=1.0` shows `ns=1.0`. The other way for the
   npn would be the resistors' way: only the plain `1` is left out.
2. **The pnp.** It stays as it is, by the user's answer. With the same record in place of
   its `m=@m`, a pnp at 1 would show no multiplier and every sheet with a pnp would lose
   its `m=1`; it takes one record, one row and the proof of one quiz question. To ask.
3. **An attribute value that runs Tcl at the redraw** (Limits). Leave the door as the
   library has it (the resistors, and with this item the npn for a brace-closing value),
   or close it for all evaluated texts: a guard in the editor where an attribute's value
   is put into an evaluated text (`translate()`, `tcl_hook2`, `src/token.c`), which
   reaches every library. Not built.
4. **The unbalanced brace** (Limits). Accept it as the resistors have it, or have the
   editor say something when an evaluated text cannot be evaluated: a change in the
   engine, which reaches every library. Not built.
5. **The symbol's own view and the insert preview carry a line of code** (Limits), as
   the resistors' do. The user's to accept; the symbol was not changed for it.
6. **The user's look on their own screen.** Pictures taken off screen are named in the
   receipt: unflipped and flipped, the six turned ones, with `m=8`, with a parameter name
   and with `m=1`, close up and at the zoom a bench opens with.
