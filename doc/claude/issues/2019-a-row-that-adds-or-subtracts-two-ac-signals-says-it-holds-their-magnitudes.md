# 2019 — An output row that adds or subtracts two AC signals says at the row that it holds the difference (or the sum) of their magnitudes

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=4`

Item P of the ninth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`difference-of-two-ac-signals-is-the-difference-of-the-magnitudes`, option `say`; found beside
issue 1986, its Open 7). What the card chose is built: the row says what it holds. The
difference of the signals themselves is NOT built; it is sized below and comes back as a card.
The receipt is `doc/claude/left_1915_batch/receipts/R9-P-fix.md`; the probes, logs and pictures
are in `/home/analog/gbs15/R9/P/`.

**Since issue 2043 (the tenth round) this file describes what WAS.** The user chose the real
cure: a row that adds or subtracts AC signals now holds the sum or the difference of the signals
themselves, with its dB and its phase. The mark described below (`|a|-|b|` in the Value cell and
the legend, the line at the plot) is gone with what it named: it would be untrue. A signal and a
number (`1+vf(loop)`, Open 2 below) is right with it. What is still as written here: the rows
that were never named, and a row typed in postfix, which keeps the arithmetic of the magnitudes.
Read `doc/claude/issues/2043-*.md` for what the product does now.

## What a user did and saw

An output row that subtracts two AC signals, `vf(out)-vf(minus)`, does not give the
differential signal. The Calculator has no complex value: `vf(out)` is the magnitude of the
signal, one real curve, so the row is the difference of the two magnitudes. On a deck whose
`minus` is the inverted copy of `out` the row reads 0 at every point, where the differential
signal is twice either. The row's Value cell read `wave`, `db()` of it was drawn like any
other curve, and nothing said what it was.

## What it does now

Measured in the user's form at 1920x1080 and at 1366x768 on `test_ac`
(`/home/analog/gbs15/R9/P/reh/logs/p1_1920.txt`, `p1_1366.txt`, step 4).

1. **The row's Value cell says what the row holds**, in the signs a magnitude is written with:

   - `vf(out)-vf(minus)` reads `wave |a|-|b|`;
   - `vf(out)+vf(minus)` reads `wave |a|+|b|`;
   - `vf(a)+vf(b)-vf(c)`, which does both, reads `wave |a|±|b|`;
   - a measurement over such a row, `value(vf(out)-vf(minus),1e6)`, reads its figure and then
     the signs: `96.46 |a|-|b|`.

2. **What is named**: a `+` or a `-` with an AC signal (`vf(net)`, `if(device)`) on both
   sides, also where each side is multiplied or divided by something, stands in parentheses or
   carries a sign, and at any depth: inside `db(...)`, inside a measurement's argument.
   **The sign of the mark is the sign the two signals stand with against each other**: a sign
   a term carries itself is counted with the operator before it. `-vf(a)+vf(b)` and
   `vf(a)+-vf(b)` read `|a|-|b|` (a difference), `vf(a)--vf(b)` and `-vf(a)-vf(b)` read
   `|a|+|b|` (their sum, with whatever sign stands before the whole).
3. **What is not named, because it is right as it stands**: a ratio or a product of two AC
   signals (the ratio of the magnitudes is the magnitude of the ratio);
   `db(vf(out))-db(vf(minus))` (the dB of the ratio); `ph(out)-ph(minus)` (the phase between
   the two); `mag(vf(out))-mag(vf(minus))`, which says itself what it is;
   `re(vf(out),ph(out))-re(vf(minus),ph(minus))`, the real part of the difference; a difference
   of transient or DC signals.
4. **Nothing of what the row computes is changed**: its curve and its figure are what they
   were. The figure of `value(vf(a)-vf(b),f)` equals the figure of `value(vf(a),f)` less the
   figure of `value(vf(b),f)` (the suite holds it).
5. Where the row has no curve in the viewer, the cell says `no curve` first (issue 2020).
6. **The legend of the Waveforms window carries the same mark** after the row's name:
   `vf(out)-vf(minus) |a|-|b|` for a row with no name, `vd |a|-|b|` for a row named `vd`
   (the two signs in one are written `|a|+-|b|` there). The readout bar shows the same name.
   Where the legend's line has too little room, the name is cut in its middle and the mark
   stays after it as long as nine characters of the name are left; with less room than that
   the MARK is dropped from the legend and the name is cut alone (issue 2020): the mark is in
   the Value cell and in the Command window's line, and the name is what tells the curves
   apart.
7. **The Command window is told the whole sentence at the plot**, one line a row, once per
   plot (after four such rows one line counts the rest):

   ```
   ase: 'vf(out)-vf(minus)' is the difference of the two magnitudes, |a|-|b|, not of the two signals: do not read a differential gain from it
   ```

   (as the product printed it in the user's form: `/home/analog/gbs15/R9/P/reh/logs/p2_1920.txt`,
   step 4.)

## The difference of the signals themselves: sized, not built

What it takes to make `vf(out)-vf(minus)` the magnitude of the differential signal, with
`db()` and a phase of it:

- **The data is there.** The reader of the results file keeps every AC signal as a magnitude
  and a phase (`ph(out)`, degrees), and the engine that evaluates a row has `re()` and `im()`
  (the real and the imaginary part from a magnitude and a phase), `sqrt()` and the four
  operations. The magnitude of a difference can be formed with these today.
- **The translator** (`calc::ix_parse` and the procs it descends through: `calc::ix_expr`,
  `calc::ix_unary`, `calc::ix_primary`, `calc::ix_call`) writes one postfix text for each part
  of a row. The cure makes it carry a PAIR of texts, the real and the imaginary part, for
  every part that is an AC signal: `+` and `-` part by part, `*` and `/` by the rules of
  complex numbers, a plain number as a real part alone; and it folds the pair to its magnitude
  where a real value is asked for (the end of the row, `db()`, `mag()`, a measurement's
  argument, a comparison).
- **A phase of an expression** (`ph(out-minus)`, refused today) needs an arctangent of two
  arguments. The engine's `atan()` takes one: a new engine function in C
  (`plot_raw_custom_data`) and its entry in the Calculator's and the viewer's function tables,
  or a formula over `atan()` with the quadrant worked out by comparisons.
- **The doors**: an output row and a measurement's argument in ASE-L, the Calculator window's
  buffer, and the text handed to the Waveform Viewer; the save cards a row asks for (a row
  that reads a phase column must have it saved).
- **What a designer would notice**: every existing row that adds or subtracts two AC signals
  would read other numbers than today (the right ones). `1+vf(loop)` changes with it. That is
  the ruling the card has to carry: the old rows change, or the new arithmetic gets a
  spelling of its own.
- **The suite**: numbers against the real and imaginary parts of a results file, parsed in the
  suite with no help from the reader (the method of band PH15 of
  `tests/headless/test_phase_rows_plot_1986.tcl`), on a deck with two signals of opposite
  sign.
- **Size**: one item of a round, of the kind of issue 1986: the translator's pass, one engine
  function if the phase is wanted, one suite, the papers. Not timed.

## Limits

- **The mark is short everywhere but in the Command window's line**: the Value cell and the
  legend say `|a|-|b|`, which does not say "not the differential signal" by itself. The
  Calculator window says nothing on the same expression.
- **The mark says how the two stand against each other, not the sign of the whole**:
  `-vf(a)-vf(b)` reads `|a|+|b|` over a curve that is minus that sum.
- A negative number in parentheses is not read as a sign: `vf(a)+(-2)*vf(b)` reads `|a|+|b|`.
- **Where the legend has too little room, the mark is not drawn there** (five names on a
  strip of the viewer as it opens at 1366x768): the legend then reads the row's expression
  alone over the curve; the mark is in the Value cell and the line in the Command window.
- **A signal and a number** (`1+vf(loop)`, `vf(out)-1`) has the same fault (it is the
  magnitude plus one, not the magnitude of the sum) and is NOT named: the card names two
  signals (Open 2).
- **A row typed in postfix** (`v(a) v(b) -`) is not looked into.
- The Calculator window's own buffer and the viewer's own expressions are not rows: nothing is
  said there.
- **A long figure can lose the end of its signs**: the Value column is 121 pixels wide in the
  session window as it opens in the user's form (issue 2020, Limits), and a cell cuts what
  does not fit. `wave |a|-|b|` is 100 pixels wide there and `96.46 |a|-|b|` 105; a figure of
  more characters is whole and its signs are cut at the end. The column widens with the
  window.
- A power of an AC signal counts as that signal: `vf(a)**2-vf(b)**2` is named.

## Open (the user's to decide)

1. **The real cure** (the section above): it comes back as a card, with the ruling about the
   rows that change their numbers.
2. **A signal and a number**: name `1+vf(loop)` too? It is the same fault; the sentence would
   need other signs.
3. **The signs.** `|a|-|b|` is what fits the cell beside `wave`. The alternative is words
   ("difference of magnitudes"), which need a wider column, a second line, or another place.
4. **What the mark looks like in the legend and what the line says**: built as above
   (`vf(out)-vf(minus) |a|-|b|`; the line of point 7). Other marks are possible (a word, a
   colour); the sentence of the line is the builder's.
