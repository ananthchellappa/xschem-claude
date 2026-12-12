# 2208 — Waveform Viewer: the strip of a noise spectrum is logarithmic in Y

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-12 fix=taken open=2`

Item V of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`: one
card of the batch's decision page, answered by the user on 2026-12-10 with its recommendation
(`three-things-of-the-noise-plot-that-your-card-did-not-ask`, option `log-y`: "A logarithmic Y for
the spectra"; first written down as Open 2 of issue 2147). The card's two other things, a strip
for each spectrum in single plot mode and noise beside AC, were not chosen and are not built.
Receipt: `doc/claude/left_1915_batch/receipts/R12-V-fix.md`; probes and logs in
`/home/analog/gbs15/R13/V/`.

## What a user did and saw

A noise run of ASE-L with `onoise_spectrum` and `inoise_spectrum` ticked Plot draws both spectra
on one strip in single plot mode (issue 2147), on a logarithmic X (issue 2024) and a LINEAR Y.
Two spectra of different size then share one linear axis, and the smaller one lies flat on the X
axis: on a result whose output spectrum starts at 1e-6 and whose input-referred one starts at
1e-9, the strip showed 1e-9 to 1e-6 and the second curve within its lowest hundredth.

## What it does now

**A strip whose first trace is a noise spectrum is logarithmic in Y.** The rule is the plot's own
axis rule, asked where a trace comes onto an empty strip (`wviewer::axis_apply`, the new question
`wviewer::axis_hint_logy`): the result in view is a noise result versus frequency, and every trace
of the strip is a spectrum BY NAME (`wviewer::spectrum_name`: `onoise_spectrum`,
`inoise_spectrum`, a device's share `onoise.<device>`, bare or inside `v( )`, as ASE-L tells a
spectrum's row). On the result above the strip now shows the powers -9 to -6 and both curves.
Measured at the run's own plot in single plot mode (one strip) and in multi plot mode (a strip
each), at the plot button, and for a spectrum plotted by hand onto a new strip.

Linear Y is one pick away: right-click over the strip's Y numbers, `Linear Y`. It is one step of
the undo, and `u` gives the logarithmic Y back. The pick is kept: at the plot button and at the
next run the strip gets back the Y scale it showed, as it gets back its windows (measured; the
rule of a refilled strip, `wviewer::sw_stored_apply`, is older than this issue).

As before: a formula over a spectrum (its decibels, a ratio) comes on a linear Y, since such
values can be zero or below, which a logarithmic axis has no place for; a spectrum added to a strip
that already holds traces leaves that strip's Y as it is; a strip that is logarithmic in Y already
keeps its Y range; AC, transient and DC results, and a noise analysis' totals, are not touched.

Rows: `tests/headless/test_noise_spectra_log_y_2208.tcl` (bands `V2208-A`, `V2208-1` to
`V2208-6`), registered on both arms; bands `V2208-5` and `V2208-6` read a real noise result of ngspice with
shares that are zero at every frequency (`tests/headless/data/noise_zero_shares_2208.raw`).

## Limits

- **By name only.** A row whose text is a formula stays linear, also where its values are all
  above zero.
- **A strip that shows spectra on a linear Y already stays linear**, by the same rule that keeps
  a Linear Y picked by hand: a viewer state saved between issue 2147 and this one restores its
  spectrum strip as saved (read in `wviewer::restore`, not measured), and a later run of the same
  rows hands the strip its Y scale back. Pick `Log Y` once in the strip's axis menu.
- **A session log written before this issue** that holds a Y zoom of a spectrum's strip replays
  that line onto a strip that is now logarithmic in Y: the plain numbers of the line are read on
  the new axis, and the replay ends on another Y window than the session had.
- **A sample of zero or below has no place on the axis**: the fit is over the samples above zero,
  as on every logarithmic Y. A share with single zero samples is a spectrum like any other, and
  its curve breaks at those samples.
- **A spectrum that is zero at every frequency** (a real noise run writes them: the flicker share
  of a resistor, a transistor's `rd` and `rs` shares) **does not make a fresh strip logarithmic**:
  the strip stays linear in Y, as before this issue, and the curve lies on the X axis
  (`wviewer::above_zero`; the first build of this issue put such a share on an axis that read
  1e-35 to 1e-34). Put on a strip that IS logarithmic in Y, beside a real spectrum, it cannot be
  drawn there; the Command window is told one sentence:
  `wviewer: 'onoise_m1_rd' has no value above zero, so it cannot be drawn on this strip's logarithmic Y axis: right-click the strip's Y numbers and pick Linear Y to see it.`
  ONE ADD SAYS ONE SENTENCE, however many such curves it brings (one plot button, one run's end,
  one selection handed over): the first one's name and the count of the others,
  `wviewer: 'z1' and 5 more have no value above zero, so they cannot be drawn on this strip's logarithmic Y axis: right-click the strip's Y numbers and pick Linear Y to see them.`
  It is said when the add is over, and NOT AGAIN for that strip while the curves it cannot draw
  are the ones it was last said for (a run made again with the same plot, the plot button
  pressed again); it is said again when that set changes (`wviewer::zero_note`,
  `wviewer::zero_flush`; measured for ASE-L's own plot and for a trace added by hand). The record
  is by the strip's number, and is dropped with the Waveforms window. A strip made logarithmic
  afterwards (the axis menu, Graph > `Axes...`) over such a curve says nothing.
- **A zero share that is a strip's FIRST trace keeps the strip linear when spectra follow**: the
  first trace decides, and a strip that holds traces keeps its Y. In single plot mode a zero
  share ticked ABOVE the spectrum gives the run's strip a linear Y, both curves drawn. Put the
  spectrum's row first, or pick `Log Y` once in the strip's axis menu.

## Open

1. **CONFIRM: at every door that puts a first trace on a strip**, not at ASE-L's own plot alone:
   a spectrum plotted by hand (Graph > `Add Trace...`, the signal browser) onto an empty strip is
   logarithmic in Y too, as the logarithmic X of a noise result is given at every door (issue
   2024). The other way: only the strips ASE-L's plot of a run makes.
2. **CONFIRM: a device's share (`onoise.<device>`) counts as a spectrum**, by the same names ASE-L
   reads a spectrum's row by. The other way: the two spectra `onoise_spectrum` and
   `inoise_spectrum` alone.
