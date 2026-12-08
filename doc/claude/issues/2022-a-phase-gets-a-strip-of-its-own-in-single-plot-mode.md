# 2022 — In single-plot mode a phase row gets a strip of its own, and the bench's other curves keep their scale

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=5`

Item P of the ninth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`phase-on-the-bench-strip-rescales-the-other-curves`, option `own`; issue 1986, Limits and
Open 6). The receipt is `doc/claude/left_1915_batch/receipts/R9-P-fix.md`; the probes, logs and
pictures are in `/home/analog/gbs15/R9/P/`.

## What a user did and saw

Start line on the bench `test_ac`, Tools > `Launch ASE-L`, Session > `Load State`,
`ngspice_state1`; the transient unticked in the Analyses pane, the plot button `~`. The state
ticks three rows for the plot: `out`, `minus` and `phout`, which is `ph(out)`. The Waveform
Viewer is in single-plot mode, its default.

All three rows were drawn on one strip. Before the phase reached the plot (issue 1986) that
strip held `out` and `minus` on a Y axis of 0.31 .. 110. With the phase on it the axis was
-13 .. 180, with no unit: degrees and volts on one scale, and the bench's own curves drawn
smaller than they were.

## What it does now

Measured in the user's form at 1920x1080 and at 1366x768 with the real simulator
(`/home/analog/gbs15/R9/P/reh/logs/p1_1920.txt`, `p1_1366.txt`, steps 3 to 8; the picture
`reh/shots/p1_1920_s4.png`).

1. **The phase rows get one strip of their own, under the strip of the other rows.** After the
   same steps the viewer shows two strips: `out` and `minus` on a Y axis of 0.31 .. 110, the
   scale they had without the phase, and `phout` under them on -13 .. 180, in `deg`. Both
   strips are on the logarithmic frequency axis and show one same X window.
2. **What counts as a phase** is what the viewer already draws in `deg`: a row `ph(<signal>)`
   and the Calculator's unwrapped phase, `phaseDegUnwrapped(vf(out))`. Two phase rows share
   the phase strip. What is computed from a phase (`deriv(ph(out))`) stays with the other rows.
3. **Phase rows alone** are one strip, in `deg`, as before. With the phase rows unticked the
   plot is one strip again, and the phase's strip leaves no empty band.
4. **Multi-plot mode is as before**: one strip a row.
5. **A second plot changes nothing**: the plot button once more, or a finished run, gives the
   same two strips with the same rows.
6. **A layout made before this change** (one strip that holds the signals and the phase, as a
   viewer state saved earlier restores it): the next plot leaves the signals in the strip they
   were in and puts the phase on a new strip under it.
7. **Every door that plots the session's rows**: a finished run's own plot and the `~` button,
   under every destination. Under Replace, New SubWin and New Win the plot lays the two strips
   out. **Under Append** the other rows are added to the target strip, as before, and the
   phase rows go to a strip in `deg`: the target strip itself where it is empty or already
   reads `deg`, else a strip of its subwindow that reads `deg` (the phase's strip of an
   earlier plot), else a new strip right under the target. The signals of the target strip
   keep their scale (measured on the suite's fixture: the Y window of their strip is the one
   drawn before the phase was appended; before, it was stretched to -64 .. 1). The strip made
   under Append is one of the plot's own, as the strips of the other destinations are: a later
   plot under Replace takes it for its phase rows, or removes it when it is left empty (three
   plots, Replace, Append, Replace, leave one strip a kind and none empty).
8. **Undo.** In the viewer `u` takes back the plot that made the phase's strip in one step
   (the one strip of the plot before is back), and `U` brings the two strips back.
9. **The follow of issue 1987** holds for the phase's strip: after Results > Select of a
   transient and Ctrl-R both strips are on the transient's linear X; after Select of an AC
   result and Ctrl-R both are logarithmic again.
10. **A phase the data in view cannot draw makes no strip**: the viewer is asked first, so a
    row it is about to refuse leaves no empty band.
11. **After multi-plot mode and back** the target strip is the strip of the other rows, not
    the phase's.

## Limits

- **Under Append a plot is no undo step, as before**: `u` in the viewer takes back neither
  the appended rows nor the strip made for the phase (older than this change; probe
  `p7.tcl`, the same on the code before).
- Under Append, where the target strip is the phase's own (it reads `deg`), the other rows
  are added to it too: you named the strip.
- **The two strips share the height of the window**: each curve is drawn half as tall as on
  the one strip.
- **A dB row still shares the strip of the voltages.** `db(vf(out))` beside `out` and `minus`
  stretches their axis to -10 .. 110 on `test_ac` (the rehearsal's step 4). The card names
  the phase; a strip for each unit is Open 2.
- A phase you move onto the strip of the other rows by hand is put back on its own strip by
  the next plot under Replace, which lays out the session's rows again.
- A waveform plotted by hand (Direct Plot, the Calculator, the viewer's own Add Trace) lands
  where it did before: the strip you named. Only the plot of the session's rows lays strips out.
- After Ctrl-R onto a result with no AC analysis the phase's strip stays, empty, with the
  row's name in its legend (issue 2021 says what the reload then says).
- Not driven: a block one level down; a campaign's points (they make no plot of the rows); the
  viewer with two tabs.

## Open (the user's to decide)

1. **Append onto the phase's strip.** Where the target strip reads `deg`, the other rows of
   an Append land on it (Limits). The alternative sends them to the strip above; the target
   you named would then not take them.
2. **A strip for each unit, not only for the phase?** A dB row and a voltage share no scale
   either (Limits). The alternative to today's rule: every unit its strip in single-plot mode,
   which comes close to multi-plot mode for a bench of mixed rows.
3. **Where the phase's strip stands**: under the other rows' strip, as a Bode plot is drawn.
   The alternative is on top, as multi-plot mode puts the last row.
4. **Half the height each** (Limits): a taller viewer window at the first plot with two
   strips was not built.
5. **Gain and phase on one strip on purpose**: there is no setting that keeps a phase with
   the other rows; multi-plot mode and a drag by hand are what there is.
