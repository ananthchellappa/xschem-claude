# 2163 — A token that begins with a number and is not a number is refused, with one sentence

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-10 fix=taken open=2`

Item A of the twelfth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page (`a-token-that-begins-with-a-number-is-read-as-that-number-and-the-rest-is-dropped`,
option `refuse`; the user, 2026-12-10: "just go with your recommendation for all"). It closes
Open 2 of issue 2145. Receipt: `doc/claude/left_1915_batch/receipts/R12-A-fix.md`; probes and
logs in `/home/analog/gbs15/R12/A/`.
A second reading (`/home/analog/gbs15/driver/verify12_A1.md`) and a repair pass of 2026-12-11
on the driver's rulings changed items 1 and 2 below and added items 6 and 7 (the unit of a
number, the blanks the engine cuts at, the short sentence, the Add Trace form): the receipt's
`## Repair pass 2`.

## What a user did and saw

In an ASE-L output row, or typed in the Calculator window and `Eval`, on a transient where `out`
is 112 and `a` is 142 at 2 ms:

| the text | it read | right |
|---|---|---|
| `value(2*vt(out) 1 +, 2m)` | 3 | 225 |
| `value(vt(out) 2*vt(a) +, 2m)` | 114 | 396 |
| `value(2*nosuch 1 +, 2m)` | 3 | there is no `nosuch` |
| `value(vt(out) 1k5 *, 2m)` | 112000 | 168000, if 1k5 is 1500 |

A figure, and nothing said. The same in the window and in a row (measured on the code before the
round with `/home/analog/gbs15/R12/A/t1.tcl`: `t1_before.txt`).

Why: inside a postfix text every word is one token. The engine (`plot_raw_custom_data()`,
`src/save.c`) took a token as a number as soon as it BEGAN with one, and its reader
(`atof_spice()`) reads the leading number and one scale letter after it: `2*vt(out)` was 2, `1k5`
was 1000, and the rest of the token was dropped. The viewer's check of a text
(`wviewer::validate_rpn`), which the Calculator and the rows ask first, passed every token that
begins with a digit as a number.

## What it does now

1. **Such a text is refused, in the window and in a row, with one sentence that names the
   token.** The four texts above, `Eval` in the window and as a row:

       Cannot measure: '2*vt(out)' is not a number and not a vector; write 1.5k or 2ms.

   and the same with `'2*vt(a)'`, `'2*nosuch'` and `'1k5'`. A plain text (`vt(out) 1k5 *` as a
   row, or `Eval` of it) says `Cannot evaluate:` and the same sentence. The buffer keeps the
   text. The cure is to type it again: `1.5k` for 1500; `2 vt(out) *` for twice the signal (or
   the ordinary spelling `2*vt(out)` as the WHOLE argument, which issue 2145 reads).
   Where it stands: in the window on the status line, whole (for a token of eight characters
   in the window as it comes up at 1366x768; a longer token is shown cut in its middle, as
   `'1k5k5k5k...5k5k5'`, so that the sentence stays whole), in the history beside the line
   and in the Command window with the token whole; for a row in its Value cell of the Outputs
   pane, and, when the row's Plot box is ticked, once in the Command window at the plot:

       ase: not plotted: 'wcut' (vf(lp) 1k5 *): Cannot evaluate: '1k5' is not a number and not a vector; write 1.5k or 2ms.
2. **A number is a number when the whole token is one**: what the C reader takes (digits, a
   sign, a point, an exponent, hex), then nothing or a UNIT, the scale and a unit. A unit
   holds only ASCII letters, `%`, the degree sign, the ohm sign (and the Greek capital omega),
   and `/` where it is not the unit's first character: no digit, nothing else. So `1V/s`,
   `50Ω`, `90°`, `25°C`, `100%`, `5nV/rtHz` read the number they always read; `1k5`, `3/4`,
   `1/x`, `10um2` do not. The micro sign is no unit character: `10µ` read 10, which was
   wrong, and is refused. The table below is the engine's own reading, before and after;
   nothing in its first part moved.
3. **A token that is not a whole number is a name.** If the results hold a vector of that name it
   reads that vector (`2_x`, `4k7` stored bare, or a net `1_0`, which answers as `v(1_0)` like
   any bare net name); it read the leading number before. With no such vector the text is
   refused as in 1.
4. **The test stands in the engine and in the viewer's check**, so every door that hands the
   engine a postfix text has it: an output row, the Calculator's `Eval` and its measurements,
   Graph > Add Trace of the Waveform Viewer, `xschem raw add`, a graph of a sheet. The engine
   itself says nothing, as for an unknown name: `xschem raw add` leaves a new vector at 0 and a
   graph of a sheet draws no curve for that text.
5. **A saved trace that holds such a text** (a Waveform Viewer whose strip holds
   `v(out) 1k5 *`, restored or loaded again) is left empty, its text untouched in the strip
   (which is what a save writes from), and one sentence says why:

       wviewer: trace 'gain' is empty: '1k5' is not a number and not a vector; plot the trace again with each number written as 1.5k or 2ms, and a blank after it

   Before, the trace was drawn from the leading number.
6. **The engine cuts a text into tokens where the check does**: at a space, a tab, a line
   feed, a carriage return, a form feed and a vertical tab (the engine cut at the first three
   only). A text of two lines with the line ends of a Windows editor, `v(out) 2<CR><LF>*`,
   reads as it reads on one line; so does `v(out)<CR><LF>2 *`, which read 0 with no word
   before the round too. A blank of another kind (a no-break space) separates nothing for
   either: the token that holds it is refused by name (the check passed such a text and the
   engine answered 0 with no word).
7. **In Graph > `Add Trace...`** a refused text leaves the form up with the text in its entry
   and the sentence under it. The form keeps its width, its height and its place for any
   sentence (the older `unknown token` one too): the line wraps inside the form, also when
   the form is dragged narrow, and `OK` and `Cancel` stay in view. In a form dragged short
   the list of signals gives way first, then the sentence's lines below its first; the
   buttons never do.

## Where a number ends (the engine's reading, measured)

One token alone, read by the engine at 2 ms (`xschem raw add`); `refused` means the text is not
evaluated. Left column: the code before the round. Measured again after the round's second
reading (`/home/analog/gbs15/R12/A/t3.tcl`: `t3_before.txt`, `t3_after.txt`).

Read the same before and after (a whole number):

| token | reads | |
|---|---|---|
| `2` `-2` `+2` `.5` `2.` | 2, -2, 2, 0.5, 2 | digits, a sign, a point |
| `1e3` `1E3` `1e-3` | 1000, 1000, 0.001 | an exponent |
| `2m` `1k` `1K` `1meg` `1MEG` `1mil` `1x` `1t` `1g` `2u` `2n` `2p` `2f` `2a` | 0.002, 1000, 1000, 1e6, 1e6, 2.54e-5, 1e6, 1e12, 1e9, 2e-6, 2e-9, 2e-12, 2e-15, 2e-18 | a scale |
| `1M` | 0.001 | capital M is milli, as in SPICE (the open `rule calc_eng_capital_M` is not answered here) |
| `2ms` `10pF` `1kohm` `1megohm` | 0.002, 1e-11, 1000, 1e6 | a scale and a unit |
| `5v` `2s` `3hz` `2db` `1st` | 5, 2, 3, 2, 1 | letters that are no scale: a unit, dropped |
| `1e3k` `1e3ms` `1.k` | 1e6, 1, 1000 | a scale after an exponent or a point |
| `0x10` `0X1F` `0x10k` `0x1p3` | 16, 31, 16000, 8 | hex |
| `2nd` `3net` | 2e-9, 3e-9 | digits and letters only: a number with a scale, also where a net bears that name |
| `inf` `-inf` `infinity` `nan` | inf, -inf, inf, nan | the whole token |
| `1V/s` `1e6V/s` `2V/V` `5nV/rtHz` `1m/s` | 1, 1e6, 2, 5e-9, 0.001 | a unit with `/` after its first character |
| `50Ω` (the ohm sign, and the Greek capital omega) `90°` `25°C` | 50, 90, 25 | a unit with the ohm sign or the degree sign |
| `100%` `10%` `0x10%` | 100, 10, 16 | a unit with `%` |

Changed:

| token | read before | reads now |
|---|---|---|
| `1k5` `2m2` `1e3k5` `2x3` | 1000, 0.002, 1e6, 2e6 | refused |
| `2*vt(out)` `2*v(out)` `2*out` `2*nosuch` `-2*v(out)` | 2, 2, 2, 2, -2 | refused |
| `1,5` `1..2` `.5.5` `1.2.3` `3/4` `2+3` `2-1` `1:2` `2(3)` `2[0]` `2!` | the leading number | refused |
| `1/x` `5/` `1V/2` `10um2` | 1, 5, 1, 1e-5 | refused (a `/` first in the unit; a digit in the unit) |
| `10µ` (the micro sign, in both its codes) | 10 (wrong: not 1e-5) | refused: the micro sign is no unit character; write `10u` |
| `9_9` `+3_` `2ms_` `1k_ohm` `12abc3` | the leading number (with its scale) | refused |
| `1e` `1e+` `2e` `1.5eV` `0x` `0xg` | 0 | refused (an exponent mark or `0x` with nothing after it) |
| `1e3e3` | 1000 | refused |
| `2_x` `4k7` (vectors of the file) | 2, 4000 | the vector |
| `1_0` (a net of the file) | 1 | the net |
| `info` `nano` `infx` | inf, nan, inf | refused, as an unknown name |
| `nand` (a net of the file) | nan | the net |

The last two rows are the same rule one step further: `inf` and `nan` are numbers only when they
are the whole token. The viewer's check already refused `info` and passed `nand`; the engine now
agrees with it.

## Limits

- **A name of digits and letters only is a number, as before**, also where the results hold a
  net of that name: `3net` is 3 nano, `2a` 2 atto, `1` is 1. The shape a design has is a
  supply net called by its voltage: `5v` reads 5 and `2x` reads 2e6 whatever a net of that
  name holds. Write `vt(5v)` (in a row or the window) or `v(5v)`; those read the net, as
  before. Open 1.
- **One word as a measurement's whole argument, in the Calculator window** (issue 2145's built
  choice: a word the row's reading refuses goes to the engine as typed). It still does. `1M`
  (0.001), `0x10` (16), `100%` (100), a net whose name ends in a sign read as before. `1k5` and `1_0`, which
  the engine cut to 1000 and 1, are now refused there in the sentence above; a row refuses them
  in its own words, as before (`'5' follows a value with no operator between them.`). Open 2.
- The engine says nothing itself: a door that does not ask the viewer's check first
  (`xschem raw add`, a graph of a sheet whose `node=` holds such a text) gets a vector of 0 or
  no curve, as for an unknown name. The graph door was read (the engine's refusal is the
  unknown name's own), not driven.
- `calc::et_operand` still calls every token that begins with a digit "no signal". For a bare
  name that begins with a digit and is a vector (`2_x`) this means the rule "a signal names its
  analysis" is not asked of it, as it is not asked of `vdd!` (issue 2145, Limits).
- In the sentence of a saved trace the token is named as the engine was handed it (`2*v(a)`),
  since the viewer holds the postfix. In the window and in a row it is named as typed.
- A row's Value cell is narrow (121 px in the session window as it comes up at 1366x768) and
  shows `Cannot measu`, as for every refusal a cell holds; the pane's hover text holds the
  whole cell (`ase::ui::cell_tip_text`). A token longer than 24 characters is shown cut in
  its middle in the cell and its hover text; the row's Expression holds it whole.
- The word for the name the results lack is `vector`. The older sentence of the check says
  `raw variable`; that word is six characters longer, and the second reading
  (`/home/analog/gbs15/driver/verify12_A1.md`, F4) measured the sentence with `vector` at 576
  px of the line's 609 for a token of eight characters. Row NT12 holds that it fits.
- The Add Trace form's size is held from its first refusal on (the list gives the room for
  a second line of the sentence); it no longer follows its content after that. In a form
  dragged very short a long sentence shows its first line or lines only.
- The three unit signs stand as escapes in `wviewer::rpn_number`, so the two halves agree
  also where Tcl does not read its scripts as UTF-8 (a session started with `LC_ALL=C`).
  A lone byte of a broken UTF-8 sequence after a number (only a script can hand one) is
  still a number to the check and a name to the engine.
- The load of a saved trace was driven through the pass a load runs (`wviewer::expr_remake`)
  over a strip held with no window; a viewer saved to a file and opened again was not.
- Not measured: Windows' C library (its `strtod()` and `sscanf()` decide `inf`, `nan` and hex
  there); a token longer than 99 characters (the reader cuts it there, as before).

## Open (the user's to decide)

1. **A bare name of digits and letters only that is also a net** (`5v`, `2x`, `3net`). As built
   (and as before): a number. The other option: read the net when the results hold one; then
   `2m` beside a net called `2m` would read the net.
2. **`1k5` and `1_0` alone as a measurement's argument in the Calculator window.** As built:
   refused in the engine's sentence (card C-S2 of issue 2145 showed them reading 1000 and 1).
   The other option: a text that is ONE word keeps the old reading, in the engine and in the
   viewer's check; then `value(1k5, 2m)` answers 1000 and a lone `2*in+` answers 2, with no word.
