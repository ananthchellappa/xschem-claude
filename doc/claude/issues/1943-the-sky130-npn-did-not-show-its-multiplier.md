# 1943 — The sky130 npn did not show its multiplier

**STAMP:** `v1 claim=fixed tree=69c1848f5 stamped=2026-12-07 fix=taken open=4`

Item S of the fifth round of the batch `doc/claude/left_1915_batch/`, added by a typed
request of the user on 2026-12-07. The receipt is
`doc/claude/left_1915_batch/receipts/R5-S-fix.md`; the probes, logs and pictures of this
item are in `/home/analog/gbs15/R5/S/`, the second reader's in `/home/analog/gbs15/R5/Sv/`.
Older than the batch: the symbol came this way.

## What a user did and saw

The user's words: "sky130_fd_pr/npn_05v5 does not display the value of m (property) when
it is non-default (>1) - which is very user-unfriendly".

Place `sky130_fd_pr/npn_05v5`, press `q`, set `m=4`, OK. The netlist line says
`m=4 mult=4`, and the sheet shows the same transistor as before: its name and its model
and nothing else. A device drawn once and netlisted four times looked like one.

## Why

The symbol's template carries `m=1` and its `format` netlists `m=@m mult=@m`, but no text
of the symbol named `@m`. Its sibling `pnp_05v5` has the text `m=@m`; every FET of the
library shows `@mult` and `nf=@nf`. Of the symbols of `sky130A/xschem_libs/sky130_fd_pr`
whose template carries a multiplier (`m`, `mult` or `nf`), the npn was the only one where
no text named it (row MS2 derives this each run).

## What it does now

- The npn's model line ends with the multiplier: the record that read `@model` now reads
  `@model m=@m`, so the sheet shows, for example, `npn_05v5_w1p00l2p00 m=4`, on screen and
  in every export. On an npn drawn unflipped the model's start is where it was and the
  multiplier is the far end of the line.
- **On a flipped npn the line is right-aligned**, as every text of a flipped instance is:
  it still reads left to right, so the multiplier stands next to the transistor and the
  model name has moved outward by the multiplier's length (row MS11's fixture reads both).
  The same holds for an npn turned upside down without a flip.
- **An instance with no `m` of its own** (the line deleted in the property form, or an
  older sheet) reads `m=1`, the symbol's default, never `m=` with nothing after it. The
  editor's text expansion (`translate()`, `src/token.c`) falls back to the symbol's
  template, as the netlister does, so the number on the sheet is the number in the
  netlist. The same holds for `pnp_05v5` and for a FET's `mult` and `nf` (row MS6);
  nothing had to be cured there.
- **Nothing else moved.** The `format` lines are untouched. The netlists of the four
  sheets of the tree that hold the symbol are the same bytes before and after.
- **The OP annotation** draws nothing on a bipolar by itself: no descriptor is registered
  for the type `npn`, and the annotator (`devices/annotate_params`) sits where the designer
  places it.

## Why there, and not where the pnp has it

The first cut put `m=@m` on a line of its own where the pnp has it, right of the
transistor under the row of the `s` pin. The npn has that fourth pin and the pnp does not:
a net label placed on `s` points straight into that place and ran into the text, and so
did a ground symbol on `s`. The second reader found it, and found that most of the npn of
the user's own sheets carry exactly such a label.

Six places were then measured with the text boxes, in the eight orientations, against a
designer's table: a label on each of the four pins with its text either way, a ground on
`s` and on `e`, a supply on `c`, wires from each pin in the directions they are drawn, and
a second npn beside, above and below. The same count was made, read-only, on the user's
own instances and on the four sheets of the tree.

- **The end of the model's line (taken)**. A label on `s`, the case of the user's sheets,
  is clear of the whole line in every orientation, with its text outward or inward (rows
  MS11 to MS13). Unflipped, the multiplier meets nothing of the table. Flipped, where it
  stands next to the transistor, it meets by the boxes what the end of the model name met
  there before: a label on `e` pointing outward, a wire from `s` that turns down close to
  the pin, and the corner of a ground symbol on `s`. Nothing lies on it on any of the
  user's instances or the tree's sheets. It has the fewest cases of the places that need
  no change to the engine.
- **Left of the bar, under the base (the runner-up)**: clear on the user's instances and
  the tree's sheets too, and close to the transistor; in the table it meets a label on the
  base pin and a base wire that goes straight down.
- Where the pnp has it, under the model, above the name: each meets a label, a wire or a
  supply symbol that designers do place.
- On the name's line: not taken. A text is "the name" to `annot_name_token`
  (`src/actions.c`) only when it is `@name` and nothing else, and the settings that keep
  the name while hiding other texts would stop keeping it.

## Rows

`tests/headless/test_sky130_multiplier_shown_1943.tcl`, registered in `hcases`. It passes
with and without a display; the rows that measure the place need a display and print a
`skip:` line without one.

- **MS1 to MS3**: the symbol files. Every multiplier key a template of the library carries
  is named by a text that is on the sheet (not a hidden one); `@model` and `@mult` are not
  taken for `@m`. The next symbol cannot repeat this defect.
- **MS4 to MS8**: a scratch sheet. An npn with `m=4` reads `m=4` after its model; with no
  `m` it reads `m=1`, as do the pnp and a FET for their own keys; an export paints exactly
  those; after `m` is set to 16 the sheet follows.
- **MS9, MS10**: a scratch copy of the bench `test_bipolar` netlists to the same bytes with
  the library as shipped and with a copy whose npn has no multiplier; the npn's line says
  `m=1 mult=1`, and `m=4 mult=4` with `m=4` on the instance. The bench of the tree is
  read, never written.
- **MS11 to MS13** (display): the place, measured where the text is DRAWN. For each
  orientation the rows read the editor's own box of a copy of the record placed and turned
  as the instance draws it, and take the multiplier as the end of that line in reading
  direction. The line meets no label on `s` turned with the npn, text outward or inward,
  no wire leaving `s` straight out and no other text of the symbol, in the eight
  orientations, at the zoom a bench opens with and at three other zooms, with `m=8` and
  with `m=mult_total`; unflipped and flipped, a ground on `s` does not reach into the
  multiplier's box by more than the white margin the boxes carry. The record moved up under the `s` pin turns them red, and so does the first
  cut's own line there.

A tip-of-the-day question, `sky-npn-multiplier` (topic `sky130 symbols`), reads both
symbols in its proof.

## Limits

- **A long value makes a long line.** `m` may be a number, a parameter name or an
  expression; it shows as typed. Unflipped the line grows to the right; flipped the
  multiplier stays next to the transistor and pushes the model name further out.
- **A wire from `s` that goes out and then turns down.** Unflipped it crosses the model
  name wherever it turns within the name, as before, and the multiplier only when it turns
  past the end of the model name. Flipped it is the other way round: a turn close to the
  pin comes down through the multiplier (through the end of the model name before), and
  the longer the value, the further out a turn still crosses it. Measured with the drawn
  boxes; no row holds it.
- **A second npn on the same row.** The line is longer than the model name was by the
  multiplier, so it runs further into a neighbour that stands within the line's length;
  the second reader saw a neighbour at a pitch of 150 run into further than before, and
  one at 200 clear. No row holds a pitch.
- **A label on the emitter with its text outward.** It already lay on the model name.
  Flipped, and on an npn turned upside down without a flip, it now lies on the multiplier,
  which stands where the end of the model name was (the second reader saw it by pixels on
  the upside-down npn). A label on `s` does not (rows MS11 to MS13).
- **On a turned npn (the line is vertical)** the rows hold a label that is turned with the
  transistor; a label left horizontal on `s` there meets the vertical line as it met the
  model name.
- The stock symbols of `xschem_library/devices` (upstream's `npn`, `pnp`, `nmos`, `pmos`
  and others) carry `m` in their template and show it in no text. They are upstream's and
  were not changed; the receipt lists them.

## Open

1. **The place.** The end of the model's line is taken; left of the bar under the base is
   the runner-up. On a flipped npn the line of the taken place is right-aligned: the
   multiplier stands next to the transistor and the model name moves outward. Pictures of
   both places, each with a label on `s`, a ground on `e` and `m=8`, unflipped and
   flipped, are named in the receipt. The user's pick, and their look on their own screen.
2. **It shows at 1 too.** Every npn now reads `m=1` after its model, as the pnp shows
   `m=1` and the FETs their `1 x W / L`. "Only when it is not 1" needs an expression in
   the text instead of a plain attribute. The user's to confirm.
3. **The pnp keeps `m=@m` on a line of its own.** It has no `s` pin, so nothing points
   into that place; the two bipolars now differ. Alike or not is the user's choice.
4. **The stock symbols are unchanged**: upstream's `devices` symbols with a multiplier no
   text shows, and two test cells of the sky130 test libraries (`lvnand`,
   `diode_ngspice`). Leave them, or give this tree's copies a text. Listed in the receipt.
