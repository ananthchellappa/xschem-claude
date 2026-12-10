# 2043 — An output row that adds or subtracts AC signals is the sum or the difference of the signals themselves, with its dB and its phase

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-09 fix=taken open=6`

**Every existing row that adds or subtracts at an AC signal reads other numbers than before
this change: the right ones.** `vf(out)-vf(minus)`, `vf(a)+vf(b)`, `1+vf(loop)`, `vf(out)-1`,
and the same inside `db()`, inside a measurement and inside a larger expression. A state saved
before the change loads as it was saved; where it was saved with its Waveforms window open, the
curves ASE-L made are drawn anew from their rows at the load, so the picture agrees with the
cells at once. That is what the user chose.

Item F of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on 2026-12-08
(`difference-of-two-ac-signals-the-curve-of-the-real-difference`, option `build`; it was sized
in issue 2019, the section on the difference of the signals themselves, and its Open 1). The
receipt is `doc/claude/left_1915_batch/receipts/R10-F-fix.md`; the probes, logs and the
independent figures are in `/home/analog/gbs15/R10/F/`.

A second card of the same page (`signal-plus-a-number-has-the-same-fault-and-carries-no-mark`,
option `name`: a mark of its own for `1+vf(loop)`) is NOT built, and issue number 2044, reserved
for it, is not used: with this change `1+vf(loop)` is the magnitude of the sum, so the row holds
what it says and a mark saying otherwise would be untrue (Open 1).

## What a user did and saw

An output row that subtracts two AC signals, `vf(out)-vf(minus)`, did not give the differential
signal. The Calculator has no complex value: `vf(out)` was the magnitude of the signal, one real
curve, and the row was the difference of the two magnitudes. Since issue 2019 the row said so
(`wave |a|-|b|` in its Value cell, the same mark in the legend, a line at the plot), and it
still computed the difference of the magnitudes.

Measured on the code before this change, on the test results file
`tests/headless/data/calc_fixture.raw` (`lp` a low-pass at its corner, `sq` the source of 1) at
1 kHz, against figures worked out from the file's real and imaginary parts:

| the row | it read | the signals give |
|---|---|---|
| `value(vf(lp)-vf(sq),1000)` | `-292.9m |a|-|b|` | 0.7071 |
| `value(db(vf(lp)-vf(sq)),1000)` | `-10.67 |a|-|b|` | -3.01 |
| `value(ph(vf(lp)-vf(sq)),1000)` | refused: `ph()` took one signal | -135 degrees |
| `value(1+vf(lp),1000)` | 1.707, with no mark | 1.581 |

## What it does now

1. **A `+` or a `-` with an AC signal on a side adds and subtracts the signals themselves.**
   An AC signal is a signal named for the AC analysis, `vf(net)` or `if(device)`. Each is taken
   with its phase; the real parts and the imaginary parts are added or subtracted; the row shows
   the MAGNITUDE of the result. The table's rows now read `707.1m`, `-3.01`, `-135` and `1.581`.
   On two signals that stand against each other the row reads their sum, where it read 0.
2. **A number has no imaginary part**: `1+vf(loop)` is the magnitude of one plus the loop gain,
   `vf(out)-1` the magnitude of `out - 1`.
3. **More than two signals, a factor in front, a product or a ratio inside** are carried the
   same way: `vf(a)+vf(b)-vf(c)`, `2*vf(a)-vf(b)/3`, `vf(a)*vf(b)-vf(c)`,
   `vf(out)/(1+vf(loop))`, `(vf(op)-vf(on))/(vf(ip)-vf(in))`, `vf(a)**2-vf(b)`.
4. **`db()` of it is its dB**: `db(vf(out)-vf(minus))` is 20 times the logarithm of the
   magnitude of the difference.
5. **`ph()` of it is its phase**, in degrees, wrapped as the phase of one signal is:
   `ph(vf(out)-vf(minus))`. `phaseDegUnwrapped(vf(out)-vf(minus))` is the same curve without
   the jumps of 360 degrees. Both take any expression of AC signals: `ph(-vf(out))` is half a
   turn from `ph(out)`, `ph(vf(out)/vf(in))` the phase of the ratio. A phase row gets the unit
   `deg` on its strip, as `ph(out)` does. The engine has one function more for this,
   `atan2d()`: `im re atan2d()`, the phase in degrees of a value given by its imaginary and
   real part (0 for the value 0, as the results reader writes it; a negative real value is at
   180 degrees, never at -180).
6. **Long rows draw.** A sum of signals is written out for the engine by its parts, and a row
   a designer writes every day is far longer than its text: with a loop gain
   `T = (vf(op)-vf(on))/(vf(ip)-vf(in))`, the dB of the closed-loop gain `T/(1+T)` is 198
   tokens, its phase 757, its unwrapped phase 764; `((1+vf(a))*(1+vf(b))-1)/(1+vf(c))-1` is
   474. The engine read 198 tokens; it reads 1998 now, and these rows are drawn with the
   figures of the signals at the Value, at the plot button, at the plot after a run and in the
   Calculator window. The longer text is paid once, when the curve is made: a redraw, a zoom
   or a pan does not work it out again.
7. **A row that starts with a minus sign and goes on as an expression is drawn**:
   `-vf(out)+vf(minus)`, `-(vf(out)-vf(minus))`, `-vf(a)/vf(b)`, `-2*vf(a)`,
   `-ph(vf(a)-vf(b))`, `-db(vf(a))`, and a transient row `-vt(a)+vt(b)` the same. Such a row
   had its Value and no curve: its cell read `no curve` and the Command window named a cure
   that did not help. A negated single signal (`-i(v1)`, `-vf(lp)`) is handed to the viewer
   byte for byte as before.
8. **The sign.** A minus sign in front flips the curve, as it always did: `-vf(a)` is minus the
   magnitude of `a`, `-(vf(a)-vf(b))` minus the magnitude of the difference, and is now drawn
   below zero; `db()` of it is the dB of the magnitude and its `ph()` half a turn off. A `+` or
   a `-` BETWEEN two operands is the sum of the signals and never negative: `0-vf(a)` and
   `-vf(a)+0` read plus the magnitude of `a` (they read minus it before), and `-vf(a)+vf(b)`
   is the magnitude of `b - a`. So `-x` and `0-x` are not the same row (Open 3).
9. **The doors agree**, because all of them read a row through the Calculator's one
   translator: the Value of an output row, a measurement's argument
   (`value(vf(out)-vf(minus),1k)`, `ymax(...)`), the Calculator window's buffer on Eval and on
   Plot for an expression, and the text handed to the Waveform Viewer at the plot. The suite
   holds that the Calculator window evaluates the same postfix as the row. (A MEASUREMENT typed
   into the Calculator window with such an argument was refused at this change; issue 2145
   made the window read it as the row does: Open 7, closed.)
10. **The mark of issue 2019 is gone**: the Value cell reads `wave` (or the figure alone), the
    legend shows the row's expression or its name with nothing after it, and no line about
    magnitudes is said at the plot. The row holds what its text says.
11. **A state saved before the change with its Waveforms window open** stores the curves as
    they were handed then (the arithmetic of the magnitudes, the mark in the names). At the
    load, every curve ASE-L made is drawn from the text its row is handed NOW and loses the
    stored mark, so the Waveforms window agrees with the Value cells at once. A curve the user
    made by hand is left as stored; so is a state with no such row, byte for byte. Nothing is
    written at the load and nothing is said: the state file keeps what it stored until the
    next Save State, and the session is not marked as changed.
12. **What does not change**: a row with no `+` or `-` at an AC signal is handed to the engine
    byte for byte as before: one signal, `-vf(out)` (minus the magnitude), `2*vf(out)`, a ratio
    or a product of two signals, `db(vf(out))-db(vf(in))`, `ph(out)-ph(in)`,
    `re(vf(a),ph(a))-re(vf(b),ph(b))`. A transient or a DC row (`vt(a)-vt(b)`). The committed
    saved states of the tree: none holds a row that adds or subtracts at an AC signal (the suite
    reads every one of them).
13. **Three sentences changed with it**, each as the product prints it:

    ```
    Cannot evaluate: ph() reads the phase of an AC signal or of an expression of AC signals written with vf() or if(), such as ph(vf(out)-vf(minus)); 'ph(lp*2)' is not one.
    Cannot evaluate: ph() reads the phase of one AC signal. If 'lp-sq' is one net, write ph(vf(lp-sq)); for the phase of an expression write each signal with vf(), as in ph(vf(out)-vf(minus)).
    Cannot evaluate: phaseDegUnwrapped takes an AC signal or an expression of AC signals, such as vf(out) or vf(out)-vf(minus).
    ```

14. **A row that is still too long once it is written out is refused**, at every door, where
    the engine would have written nothing for it; the sentence names a cure that can be
    followed (the suite follows it: `1/(1+1/(T))`, with the brackets around `T`, is shorter
    than `T/(1+T)` and is the same curve):

    ```
    Cannot evaluate: this expression of AC signals is too long for the engine once its real and imaginary parts are written out (2000 tokens, the limit is 1998): every sum inside a product or a ratio is written out again wherever it is used; write it so that each sum stands once, as 1/(1+1/(x)) for x/(1+x).
    ```

    The plot's own text map, asked alone for such a row, answers one word the viewer refuses
    and never the arithmetic of the magnitudes. A text over the limit that holds NO sum of AC
    signals (a postfix text, a long product) is refused by its count, as it was, and since
    this change by the Waveform Viewer's own check as well
    (`that expression has 1999 tokens and the engine takes at most 1998`): the engine is never
    handed a text it would write a column of zeros for.

## How it is done

The engine still has no complex value. The results reader keeps every AC signal as a magnitude
column and a phase column (`ph(<net>)`, degrees), and the engine has `re()` and `im()` (the real
and the imaginary part from a magnitude and a phase). The translator (`calc::ix_cx_join`, called
by `calc::ix_expr`) writes the arithmetic out: `vf(out)-vf(minus)` is handed to the engine as

```
vf(out) ph(out) re() vf(minus) ph(minus) re() - dup() * vf(out) ph(out) im() vf(minus) ph(minus) im() - dup() * + sqrt()
```

which is the text `ase::diff_text` (the plot of the difference of two picked nets, issue 1727)
has handed over for an AC pair since it was built. A product, a ratio, a power and a sign keep
the figure they always had and carry the angle beside it; only `+` and `-` go to the parts. The
engine's one bound on the length of an expression (`STACKMAX` in `src/save.c`) went from 200
to 2000; `calc::rpn_maxtokens` mirrors it. It sizes the two arrays of `plot_raw_custom_data`
and bounds the table of the store that `ravg()` and `del()` keep (`ravg_store`), which now
makes one array of points for each of those tokens alone: it made one for every token before
them, which the longer texts would have turned into hundreds of megabytes on a long sweep. The strips of an old state are re-handed by
`ase::ui::viewer_rehand`, called by `ase::ui::viewer_restore`; the leading minus is read by
`ase::ui::plot_map_expr`.

## Limits

- **A row typed in postfix is not translated**: `vf(a) vf(b) -` is still the difference of the
  two magnitudes, with no mark, as before. So is the Waveform Viewer's own expression typed in
  postfix.
- **A campaign's table written before this change keeps its earlier figures.** A table holds
  each point's figures as the point's own run computed them. A measurement whose argument adds
  or subtracts AC signals, computed before this change, stays in the table as it was until its
  point is run again (`Re-run Point`); nothing marks it, because the measurement's text is the
  same and the text is what issue 2056 compares. By reading (the receipts of issue 2056 say so
  from both sides); no row drives it.
- **`mag(vf(a))-mag(vf(b))` is the difference of the magnitudes**, as its text says: a function
  reads the figure of its argument. `abs()`, `sqrt()`, `max()` and the others do the same, and a
  comparison compares magnitudes.
- **A power**: `vf(a)**2` keeps its angle (twice that of `a`); a power whose exponent is itself
  an AC signal is the figure of the magnitudes, as before.
- **An AC signal is one written `vf()` or `if()`.** A signal with no analysis letter in an
  expression row is refused as before (`... names no analysis; write vt(sq), vf(sq) or
  vdc(sq)`).
- **The engine reads at most 1998 tokens.** Every sum inside a product or a ratio that goes
  into another sum is written out again: `vf(a)-vf(b)` is 20 tokens,
  `(vf(a)-vf(b))/(vf(c)-vf(d))` 41, that ratio less 1 is 154, the phase of `T/(1+T)` 757. A
  row that nests further can pass the limit and is refused with the sentence of point 14.
- **The cure that sentence names goes a part of the way only.** Written so that each sum
  stands once a row is shorter by a part of it (the second reader measured 14 to 44 percent on
  five rows), and one level of nesting more is over the limit either way: the phase of the
  closed-loop gain of a closed-loop gain is refused as typed and as cured (the suite holds
  that). A ratio put in for `x` needs its brackets, `1/(1+1/(x))`: without them it is another
  curve.
- **A long row on a long sweep takes its time at the plot**: the text is evaluated once for
  every point when the curve is made (measured once, not held by a row: the receipt's last
  pass has the figures).
- **Where the result is exactly 0 the phase reads 0**, and near 0 it is the phase of what is
  left of the subtraction: on two signals that stand exactly against each other the sum reads
  about 1e-16, not 0, because the parts are formed from a magnitude and an angle. `db()` of 0
  follows the engine's floor for a logarithm, as for one signal.
- **A signal that is exactly 0 in the file** is kept by the reader with a floor of 1e-35 as its
  magnitude: that is its part in a sum.
- **The save list**: a row that adds AC signals reads their phase columns, so where a
  Save-ticked signal row has narrowed the deck's saves, the cards of such a row are the signals
  and `ph(<net>)` for each. Measured on a small deck with stock ngspice 45.2 and with the
  user's build 54: a card `ph(out)` runs with no error or warning, and the results file holds
  `v(out)` for it, so the phase is there.
- **An old state's curve whose row is refused now** (a row over the limit), or whose row is no
  longer in the state, is restored as stored, mark and all.
- **`atan2d()` is not in the function list of the Calculator window**; it can be typed
  (`atan2d(y,x)`), and `doc/waveform_viewer_guide.html` and the manual's page on graphs name it.
- **The viewer's legend still knows a mark in bars** (`wviewer::name_cut` keeps ` |a|-|b|`
  after a cut name): nothing makes one any more.
- A row of an older state reads the new figures with no word that they changed: that is the
  card's choice (Open 2).

## Open (the user's to decide)

1. **`1+vf(loop)` carries no mark** (the second card asked for one): the row is now the
   magnitude of the sum, so there is nothing left to warn of.
2. **Nothing says that an old row changed its numbers**, and an old state's curves are drawn
   anew at the load without a word. A line at the load or at the first plot of such a row is
   possible and not built.
3. **The sign in front**: `-(vf(a)-vf(b))` is minus the magnitude and `0-(vf(a)-vf(b))` plus
   it (point 8). The alternative: a sum of AC signals is never negative, whatever stands before
   it; that would change `-vf(a)` too, an older figure.
4. **`ph()` and `phaseDegUnwrapped()` take every expression of AC signals**, a ratio and a
   scaled signal with them (`phaseDegUnwrapped(vf(a)/vf(b))` was refused and now answers the
   phase of the ratio). The alternative: only a sum or a difference, the others refused as
   before.
5. **A row typed in postfix** keeps the arithmetic of the magnitudes and has no mark. Leave it,
   or mark it as issue 2019 marked the infix row.
6. **The engine's limit is 1998 tokens** (it was 198). The alternative that was not built:
   carry products and ratios of sums by their parts, or read the reader's `re(<net>)` and
   `im(<net>)` columns, which shortens every such row and changes the text of
   `vf(a)-vf(b)` itself.
7. **CLOSED by issue 2145** (the user's answer `fix`, eleventh round). It read: a measurement
   with an infix argument typed into the Calculator window is refused
   (`value(vf(lp)-vf(sq),1000)`: `Cannot measure: unknown token 'v(lp)-v(sq)' ...`), where the
   same text as an output row gives its figure. The window now reads a measurement's expression
   as a row does and gives the row's figure:
   `doc/claude/issues/2145-a-measurement-typed-into-the-calculator-window-reads-its-arguments-as-an-output-row-does.md`.
