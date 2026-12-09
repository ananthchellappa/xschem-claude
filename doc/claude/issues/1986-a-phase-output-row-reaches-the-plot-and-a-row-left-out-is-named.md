# 1986 — An output row `ph(<signal>)` and the Calculator's phase reach the plot, and a ticked row that is left out is named

**STAMP:** `v1 claim=fixed tree=7d7b1da00 stamped=2026-12-08 fix=taken open=7`

Item P of the eighth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the night of 2026-12-07
(`phase-output-row-never-reaches-the-plot`, option `all`; issue 1945, Open 11; the look
`/home/analog/gbs15/driver/look7_L2.md`, part 2), built, read by a second reader
(`/home/analog/gbs15/driver/verify8_P.md`: no wrong phase curve found) and repaired in a second
pass on the driver's rulings (`/home/analog/gbs15/R8/rulings8_P.md`). The receipt is
`doc/claude/left_1915_batch/receipts/R8-P-fix.md`; the probes, logs and pictures are in
`/home/analog/gbs15/R8/P/` (the reader's in `/home/analog/gbs15/R8/Pv/`).

## What a user did and saw

Start line on the bench `test_ac`, Tools > `Launch ASE-L`, Session > `Load State`,
`ngspice_state1`, Simulation > `Netlist and Run`. The state holds three rows ticked for the plot:
`out`, `minus` and `phout`, which is `ph(out)`.

- The Value cell of `phout` read `Cannot evaluate: unknown function 'ph'.`: the Calculator, which
  values the row, took `ph(out)` for a call of a function it does not have.
- No curve of `phout` was in the Waveforms window, with the transient unticked too, and nothing
  said so: a ticked row whose Value is a sentence was left out of the plot without a word. The
  same for `db(out)`, `mag(out)`, `vp(out)`, `phase(out)`, `vdb(out)`.
- The Calculator's own phase, a row `phaseDegUnwrapped(vf(out))`, read `wave` and was still not
  drawn: the Command window got `ase: cannot auto-plot 'phaseDegUnwrapped(vf(out))': unknown token
  'phaseDegUnwrapped(v(out))' (not an operator/function, number or raw variable)`.

So no spelling of a phase reached the plot from an output row.

## What it does now

Measured in the user's form at 1920x1080 on `test_ac` and on `cmos_ac_sweep` with the real
simulator (`/home/analog/gbs15/R8/P/logs/uc.log`, `ub.log`, and after the second pass `xa.log`,
`wa.log`; the pictures `p6_test_ac.png`, `p2_test_ac.png`). The numbers of the phase were checked
by the second reader against his own reading of the results file on three benches (agreement to
1e-13 degrees) and are held by band PH15 of the suite.

1. **`ph(<signal>)` is the phase read from the results file (degrees, wrapped).** `ph(out)`,
   `ph(v(out))`, `ph(vf(out))` (and `ph(i(v1))`, `ph(if(v1))` for a current) read the phase of one
   AC signal: `atan2(imaginary, real)` in degrees, between -180 and 180, a lag negative. The
   results file holds a real and an imaginary part; the viewer's reader works the phase out when
   it loads the file, and the Calculator computes nothing more. The row's Value reads `wave`, and
   with the AC analysis in view its curve is in the Waveforms window (alone on a strip, the
   strip's unit is `deg`). It can stand in an expression (`ph(out) + 180`) and in a measurement
   (`value(ph(out), 1000)`). It reads the AC analysis whatever else the run holds; a run with no AC
   analysis reads `Cannot evaluate: this result has no AC analysis`.
2. **The Calculator's phase reaches the viewer.** A row `phaseDegUnwrapped(vf(out))` is drawn. Two
   rows `db(vf(out))` and `phaseDegUnwrapped(vf(out))` give a Bode plot: with the viewer in
   multi-plot mode, a strip in `deg` and a strip in `dB` over a logarithmic frequency axis. `u` in
   the Waveforms window goes back to the plot before, `U` comes back.
3. **A ticked row whose Value is a sentence is named, once per plot** (at the plot of a finished
   run and at the `~` button), in the Command window, with that sentence, a measurement included:

   ```
   ase: not plotted: 'db(out)', 'mag(out)': Cannot evaluate: out names no analysis; write vf(out) or vdc(out)
   ase: not plotted: 'vp(out)': Cannot evaluate: unknown function 'vp'; write ph(out), the phase read from the results file (degrees, wrapped), or phaseDegUnwrapped(vf(out)).
   ase: not plotted: 'bandwidth(vf(out),3,low)': bandwidth takes 5 arguments.
   ```

   A row with a name is named `'<name>' (<expression>)`. A ticked measurement whose Value is a
   number is not left out of anything and gets no line. No flood: rows left out for one same
   sentence share one line, which names the first four and counts the rest
   (`... and 26 more ticked rows: <sentence>`); after six lines one last line counts the rows not
   named (`ase: not plotted: 24 more ticked rows; the Value cell of each says why.`). A count
   never stands for one row, and the last line never for one sentence. Where a row is named,
   the `~` button does not add `ase: no waveform output has Plot ticked`.
4. **With the transient ticked too** (the bench's state as saved: op, AC and transient) the viewer
   shows the transient. `phout` reads `wave`, and the Command window says, at each plot:

   ```
   ase: cannot auto-plot 'phout' (ph(out)): Cannot plot ph(): the waveform viewer shows transient; untick the transient analysis and press ~ to plot the AC rows
   ```

   The cure was followed as written, right after that run: the transient's box unticked in the
   Analyses pane, `~` pressed, no new run: the strip shows `out`, `minus` and `ph(out)` over a
   logarithmic frequency axis, and no line is said (`xa.log`, step 3). Every row refused for the
   analysis in view (a `vf()` row under a transient, a `vt()` row under an AC view) now gets its
   line in this form: the row's name, the sentence, and what to press. Where the row's analysis
   is not ticked the line says to tick it and run; a row of the operating point is told that an
   operating point has no waveform to plot.
5. **A strip's unit.** A strip reads `deg` where every waveform on it IS a phase: `ph(out)`, or a
   postfix ending in the unwrap (`cph()`). What is computed from a phase (`deriv(ph(out))`,
   `sin(ph(out)*3.14159265/180)`, `-ph(out)`) has no unit. Before the second pass
   `deriv(ph(out))`, alone on a strip, read `-10udeg`, `-20udeg` for a curve in degrees per hertz
   (the rule `wviewer::trace_yunit` is older; this issue made such a row reach the viewer).

### The simulator's other spellings of an AC vector

What each does as an output row on `test_ac` (AC in view), before this issue and now. None of
them is made a function: the Calculator has no complex value, so each is refused with what to
write. An unknown name comes back in the sentence as it was typed.

| row | Value before | Value now | plot now |
|---|---|---|---|
| `ph(out)`, `ph(v(out))`, `ph(vf(out))` | `Cannot evaluate: unknown function 'ph'.` | `wave` | drawn |
| `phaseDegUnwrapped(vf(out))` | `wave` | `wave` | drawn (before: an error line) |
| `db(vf(out))` | `wave` | `wave` | drawn, as before |
| `db(out)`, `mag(out)` | `Cannot evaluate: out names no analysis; write vf(out) or vdc(out)` | the same | left out, named |
| `vp(out)`, `phase(out)` | `Cannot evaluate: unknown function 'vp'.` | `Cannot evaluate: unknown function 'vp'; write ph(out), the phase read from the results file (degrees, wrapped), or phaseDegUnwrapped(vf(out)).` | left out, named |
| `vdb(out)` | `Cannot evaluate: unknown function 'vdb'.` | `Cannot evaluate: unknown function 'vdb'; write db(vf(out)).` | left out, named |
| `vm(out)` | `Cannot evaluate: unknown function 'vm'.` | `Cannot evaluate: unknown function 'vm'; write mag(vf(out)).` | left out, named |
| `re(out)`, `im(out)` | `Cannot evaluate: re takes 2 arguments.` | `Cannot evaluate: re takes 2 arguments, a magnitude and a phase; write re(vf(out),ph(out)).` | left out, named; the cure reads `wave` and is the real part |
| `vr(out)`, `vi(out)`, `real(out)`, `imag(out)` | `Cannot evaluate: unknown function 'vr'.` | `Cannot evaluate: unknown function 'vr'; write re(vf(out),ph(out)).` | left out, named |
| the same of a current: `re(if(v1))`, `vr(i(v1))`, `vp(if(v1))`, `vdb(i(v1))` | as above | the current's own spelling: `... write re(if(v1),ph(if(v1))).`, `... write ph(if(v1)), the phase read from the results file (degrees, wrapped), or phaseDegUnwrapped(if(v1)).`, `... write db(if(v1)).` | left out, named; each cure reads `wave` and is the current's own part |
| `phaseDeg(vf(out))` | `Cannot evaluate: unknown function 'phasedeg'.` | `Cannot evaluate: unknown function 'phaseDeg'.` | left out, named; no cure (Open 5) |
| `ph(vt(out))` | `Cannot evaluate: unknown function 'ph'.` | `Cannot evaluate: ph(vt(out)) needs an AC signal; write ph(vf(out)).` | refused for the plot (`Cannot plot vt(): the waveform viewer shows AC`) |
| `ph(in+)` | `Cannot evaluate: unknown function 'ph'.` | `Cannot evaluate: ph() reads the phase of one AC signal. If 'in+' is one net, write ph(vf(in+)); the phase of an expression cannot be formed.` | left out, named |
| `ph(out*2)` | `Cannot evaluate: unknown function 'ph'.` | `Cannot evaluate: ph() reads the phase of one AC signal; the phase of an expression cannot be formed ('ph(out*2)').` | left out, named |

**Since issue 2043** the two `ph()` sentences of this table end otherwise: the phase of an
expression of AC signals IS formed (`ph(vf(out)-vf(minus))`, `ph(vf(out)*2)`), and the sentences
write that form. `ph(out*2)` is still refused, because `out` is not written `vf(out)`; the
sentences as the product prints them now are in `doc/claude/issues/2043-*.md`.

Nothing of the Calculator's arithmetic changed (the user's ruling of 2026-12-02 on the areas
stands untouched): the translations of every verb that was read before are the same texts (band
PH3 of the suite), and the second reader found every waveform that plotted before to hold the
same numbers.

## Limits

- **In single-plot mode, the viewer's default, the bench's own curves are drawn at another scale
  since the phase joined their strip.** `test_ac` with the transient unticked: the strip held
  `out` and `minus` on a Y axis of 0.31 .. 110; it now holds `out`, `minus` and `ph(out)` on
  -13 .. 180, with no unit (measured by the second reader, his `logs/diff_test_ac.txt`, step 4).
  This is the card's "its curve is on the AC plot", kept as built; a strip of its own for a
  phase is Open 6. In multi-plot mode each row has its strip and its unit.
- `ph(out)` is in **degrees, wrapped**. Typed at ngspice's own prompt, `ph(v(out))` prints
  radians unless `set units=degrees` was given, and a simulator measurement of `vp(out)` reads
  radians. Inside xschem the spelling has one answer at every door (an output row, a
  measurement's argument, the Calculator window's buffer). The tip of the day says so.
- A phase exists only in an AC analysis. Over a transient or a DC sweep in view the row is
  refused for the plot with the line above; its Value still reads `wave`.
- "press ~" in that line is not the cure where the row's analysis was ticked AFTER the last run
  (run with op and transient only, then AC ticked): the results file has no AC analysis yet, the
  press answers `Cannot evaluate: this result has no AC analysis`, and the line after it says to
  run the simulation again. Kept as built.
- That line goes to the Command window, which can be under other windows after a run; nothing
  is said in the row's Value cell (it reads `wave`) or over the status bar (Open 1).
- A postfix row over the phase (`ph(out) cph()`, as an older state may hold) now reads the AC
  analysis; before, on a run with an operating point, it read the operating point and its Value
  was an unknown-token sentence.
- A net whose name is not a plain name (`in+`, `1out`) is read inside `ph(vf(...))` or in
  quotes (`ph("in+")`), not bare inside `ph(...)`; the sentence says which to write.
- A row `ph(out)` with Save ticked writes the save card `ph(out)`, as before; ngspice (ver_54,
  measured on a small deck) saves `v(out)` for it, so the phase is there with save-everything
  off too.
- A row qualified for an analysis the viewer does not show keeps one line per row; those lines
  are not grouped (Open 2).
- Not driven by the builder: a block one level down; a DC sweep view; the viewer's own way of
  adding a trace with `ph(out)`. Driven by the second reader: a second session window (the line
  is said once, for the window that ran; no line over either bar), a campaign and `Re-run Point`
  (no plot line), the Calculator window (`ph(out)` in the buffer: a figure, a plot). Where the
  new lines stand was measured at 1920x1080 and 1366x768 (in the Command window's text, wrapped,
  from the first character to the last).

## Open (the user's to decide)

1. **How loud, and where.** The two kinds of line are said in the Command window's error colour
   at every plot: each finished run and each press of `~`. Not built: another colour; a word in
   the row's Value cell (which reads `wave` while the row has no curve) or over the status bar.
2. **The lines for rows of another analysis** are one per row. Group them by sentence, as the
   `not plotted` lines are?
3. **Degrees where ngspice prints radians** for the same spelling (Limits). The alternative:
   refuse `ph(...)` and offer only `phaseDegUnwrapped(vf(...))`.
4. **`db(out)`, `mag(out)`**: the sentence says to write `vf(out)`; it could write the whole row
   (`db(vf(out))`). Left as it was.
5. **`phaseDeg(...)`, `phaseRad(...)`, `phaseRadUnwrapped(...)`** get no cure: what each means in
   Cadence (wrapped or not, degrees or radians) needs a source first.
6. **A strip of its own for a phase** in single-plot mode, so that the bench's other curves keep
   their scale and the phase its unit (Limits, first point). Item V of this round changes when
   strips follow; this is beside it.
7. **Met beside the item, not built** (the second reader's list): `vf(out)-vf(minus)` is the
   difference of the two magnitudes, and no phase of a difference can be written; `out*2` reads
   `out names no analysis` while the plain row `out` plots; rows with no name are `expr1`,
   `expr2` in the legend; `cmos_ac_sweep`'s own row `gain` (and `tb_ft_test`'s `ft`) fails in the
   viewer at every run; `cross()` over a logarithmic sweep interpolates linearly in frequency.
