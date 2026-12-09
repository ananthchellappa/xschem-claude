# 2071 — In single-plot mode every unit gets a strip of its own: the rows with no unit, the dB rows, the phases

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=5`

Item S of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on 2026-12-08
(`db-row-shares-the-strip-of-the-voltages-and-stretches-their-axis`, option `unit`: "Every unit
its own strip in single-plot mode. Volts, dB and degrees each on a strip; for a bench of mixed
rows that comes close to multi-plot mode."; first written down in issue 2022, Limits and Open 2).
Receipt: `doc/claude/left_1915_batch/receipts/R10-S-fix.md`; probes and logs:
`/home/analog/gbs15/R10/S/`.

## What a user did and saw

Start line on the bench `test_ac`, Tools > `Launch ASE-L`, Session > `Load State`,
`ngspice_state1`, the transient unticked, a row `db(vf(out))` added beside the state's rows
`out`, `minus` and `phout`, the plot button `~`. The Waveform Viewer is in single-plot mode.

Since issue 2022 the phase had a strip of its own. The dB row was drawn on the strip of the two
voltages and stretched their Y axis to -10 .. 110, where the two alone stand on 0.31 .. 110: a
row in decibels and a voltage share no scale.

## What it does now

Measured in the user's form at 1366x768 with the real simulator, the card's lines run as typed
(`/home/analog/gbs15/R10/S/reh/logs/typed_ac_a.txt`, steps 3 to 10; on the code before:
`typed_ac_b.txt`).

1. **A strip for each unit the viewer knows.** The plot of ASE-L's rows lays out, in
   single-plot mode, one strip for the rows with no unit, one for the rows in dB under it, and
   one for the phases in degrees last, as a Bode plot stands. On the steps above: `out` and
   `minus` on the first strip, on 0.31 .. 110, the scale they have without the dB row;
   `db(vf(out))` under them on -10 .. 41, in `dB`; `phout` last on -13 .. 180, in `deg`. All
   three are on the logarithmic frequency axis and show one same X window.
2. **Which units the viewer knows: two.** `dB` (a row `db(...)`, `db20`, `db10`, `vdb`, `idb`,
   and the Calculator's translations of them) and `deg` (a phase, issue 2022). Everything else
   is "no unit": a voltage and a current share the first strip.
3. **Rows of one kind share their strip.** Two dB rows are one strip; a bench whose rows are
   all of one kind is one strip, as before. A dB row and a phase with no other row are two
   strips, the dB row above.
4. **A strip that loses its rows leaves no empty band**: with the dB row unticked the next
   plot shows the strips of the voltages and of the phase.
5. **Multi-plot mode is as before**: one strip a row.
6. **A layout made before this change** (one strip that holds rows of several kinds, as a
   viewer state saved earlier restores it): the next plot leaves the rows with no unit in the
   strip they were in and puts the dB rows and the phases on strips under it.
7. **Every door that plots the session's rows**: a finished run's own plot and the `~`
   button, under every destination. Under Replace, New SubWin and New Win the plot lays the
   strips out. **Under Append** the rows with no unit are added to the target strip, as
   before; the dB rows go to a strip that reads `dB` and the phases to one that reads `deg`:
   the target strip where it reads that unit, else a strip of its subwindow that does (the
   strip of an earlier plot), else a new strip under the target, the dB strip above the
   phase's. An empty target strip takes the rows with no unit when the plot has any, else the
   dB rows, else the phases.
8. **A dB row over a transient** gets its own strip too. The strip shows no unit on its axis
   (the unit on the axis is an AC result's), and a later plot under Append finds it by the rows
   on it.
9. **The follow of issue 1987** holds for all the strips: after Results > `Select…` of a
   transient and Ctrl-R every strip is on the transient's linear X; back on the AC result every
   strip is logarithmic again. With Shared X Axis on, the strips are in one X window.
10. **Undo**: `u` in the viewer takes back the plot that made the strips in one step, `U`
    brings them back.
11. **A row that the viewer refuses readies no strip.** A dB row or a phase that the data in
    view cannot draw is not given a strip (issue 2022's rule), and where NO row with no unit
    can be drawn (a bare name that the results lack, beside a dB row and a phase) no strip is
    readied for those rows either: their line is said, and no empty strip stands above the
    others. (With such a row and a phase alone, an empty strip stood above the phase's since
    issue 2022.)

## Rows

`tests/headless/test_unit_own_strip_2071.tcl` (in both lists of `tests/run_regression.tcl`).
S2071-1 to S2071-12 run on both arms; the Y window drawn, a real Ctrl-R, Shared X, `u`/`U` and
the refused row (S2071-13 to S2071-16 and two rows of S2071-2 and S2071-9) need a display. Rows
of six other suites stated one strip for a signal and a dB row, or the old mark, and were
brought along: OS1 and OS22 of `test_phase_own_strip_2022`; LG3, LG7, LG8 (two), LG9 and VC2
of `test_row_legend_and_value_cell_2020`, whose group LG11 got rows of one kind; RN9 of
`test_reload_row_with_no_curve_2021`; AR4 of `test_wave_ac_axes`.

## Limits

- **The strips share the height of the window**: with three kinds each curve is drawn a third
  as tall as on one strip.
- **A voltage and a current share a strip**: the viewer tells no volt from an ampere.
- **Under Append the rows with no unit land on the strip you named, whatever it reads**: on a
  target strip that reads `dB` or `deg` they join the dB rows or the phases (issue 2022, Open 1,
  not chosen in this round).
- **The target strip.** A dB strip or a phase strip that you made the target stays the target
  at the next plot. Where the plot itself turns the strip under the target into a unit's strip
  (single-plot mode after a plot made in multi-plot mode), the target moves to the first
  strip, so that a later Append does not put the rows with no unit on the phase's strip (row
  S2071-11; with one signal and one phase the target was left on the phase's strip since issue
  2022).
- A row moved by hand onto another kind's strip is put back on its own by the next plot under
  Replace, which lays the session's rows out again.
- A waveform plotted by hand (Direct Plot, the Calculator, Add Trace) lands where it did
  before: only the plot of the session's rows lays strips out.
- **A row COMPUTED from dB values or phases reads no unit and stands with the voltages**, where
  it stretches their axis as the card describes: `db(vf(a))-db(vf(b))` (a gain written as a
  difference of two dB rows is the common one), `-db(vf(a))`, `db(vf(a))*2`, `ph(a)-ph(b)`,
  `abs(ph(a))`, `deriv(db(...))`. `db(vf(a)/vf(b))`, `vdb(a)` and `vp(a)` read their unit.
- Not driven: a block one level down; a campaign's points; a second ASE-L session window on
  the bench (each session plots into its own viewer).

## Open (the user's to decide)

1. **The order of the strips**: no unit, dB, degrees. The alternative: the order of the rows
   in the Outputs pane.
2. **The first plot under Append into an empty viewer** now gives each kind its strip too
   (before, a signal and a phase appended into an empty viewer shared the one strip). The
   alternative: an empty target takes the whole plot.
3. **A strip is told to be a dB strip by its rows** where its axis shows no unit (a dB row over
   a transient). The alternative: such a row stays with the other rows off an AC result.
4. **Volts and amperes on separate strips too?** Not built: the viewer has no unit for either.
5. **Height**: three strips in the window a single strip had. A taller viewer at the first plot
   of several kinds was not built.
