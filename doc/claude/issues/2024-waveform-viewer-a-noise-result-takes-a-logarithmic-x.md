# 2024 — Waveform Viewer: a noise result was drawn on a linear X axis; it takes a logarithmic X, as an AC result does

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=6`

Item V of the ninth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`noise-result-is-drawn-on-a-linear-x`, option `log`: "A noise result takes a logarithmic X, as
an AC result does. At every door where the strips follow."; first written down in issue 1987,
Limits). Receipt: `doc/claude/left_1915_batch/receipts/R9-V-fix.md`.

## What a user did and saw

Over a transient plot of the bench `test_ac`, Results > `Select…`, a noise results file typed as
Path, `Select`, then Ctrl-R in the viewer. Every strip showed the result on a linear X,
`1 .. 1e+06`: a spectrum from 1 Hz to 1 MHz with five of its six decades pressed into the left
edge. The same picture came from a trace of the noise result put on a new strip, from the plot
button with no output ticked, and from the file typed in the viewer's own bar.

**Why.** The plot's own axis for a strip is decided in one place, `wviewer::axis_hint`, and its
rule was a logarithmic X for an AC result alone. Every door asks it: a trace that lands on a
fresh strip (`wviewer::add_trace` through `wviewer::axis_apply`: a run's plot, a Direct Plot,
the Add Trace dialog), the follow at a load (`wviewer::run_follow` through
`wviewer::strips_follow`), and the mark of a kind the user set (`wviewer::xkind_user`).

## What it does now

A noise result that is **versus frequency** takes a logarithmic X at every one of those doors,
by the same rule as an AC result:

- **A trace on a fresh strip**: the strip is logarithmic and shows the sweep decade by decade
  (`0 .. 6` in powers of ten for 1 Hz to 1 MHz). Also for a noise result that is not the data
  in view: a second file loaded beside a transient, its vector plotted by name.
- **When the strips follow** a result of another analysis (Ctrl-R or the plot button after
  Results > `Select…`, a file typed in the viewer's bar): a transient's strips brought to a
  noise result turn logarithmic over the whole sweep;
  brought back to the transient they turn linear again. Between an AC and a noise result no
  strip moves: both are logarithmic.
- **Not** a strip whose Log X the user set, an empty strip, or a trace drawn against an X column
  of its own (a Calculator wave destination), as for an AC result.
- **`Linear X` chosen on a noise strip is now the user's own kind** (it differs from the
  plot's own) and is kept at the next load; `Log X` chosen again takes the mark off. Before, it
  was the other way round on a noise result.
- **Its Y gets no unit.** The unit a strip takes when its traces share one (dB, degrees) stays
  the AC result's rule alone.
- **Only versus frequency.** A read that asks for `noise` can be handed the one-point totals of
  the analysis (`Integrated Noise`, when a file holds no spectral density curves). They have no
  frequency and their strip stays linear: `wviewer::axis_simtype` asks whether the first vector
  of the result, its X, is named `frequency`.

Driven as the user starts xschem (`sky130A/run.sh` on the bench `test_ac` of
`sky130_tests_ase`, a scratch copy of the workarea, 1366x768, the real simulator for the
transient and a noise results file made with a copy of the simulator): after Ctrl-R the three
strips read `X 0 .. 6` on a logarithmic X where the code before read `X 1 .. 1e+06` on a linear
one; `onoise_spectrum` on a new strip came up logarithmic; `Linear X` from the axis menu stayed
through a Ctrl-R, `u` and `U` walked it; a run of the transient turned the plain strips linear;
the viewer's bar the same.

The code: `wviewer::axis_hint` (the rule), `wviewer::axis_simtype` (new: the analysis the rule is
asked with), asked by `wviewer::add_trace`, `wviewer::run_follow`, `wviewer::axes_write`,
`wviewer::set_axis_scale` and `wviewer::history_step` (the `u` of a run's plot).

## Rows

`tests/headless/test_wave_noise_log_x_2024.tcl` (in both lists of `tests/run_regression.tcl`).
NX1 to NX3 run on both arms: the rule, the follow, the user's mark, and which results are versus
frequency (two files are read by the engine there). NX4 to NX8 need a display: a trace on a
fresh strip (of the data in view, and of a second file loaded beside it), the card's steps with a real Ctrl-R and the way back, the viewer's bar and the plot
button, the user's `Linear X`, and the totals alone. One row of another suite listed `noise`
among the analyses whose strip stays linear and was brought along (AX2 of `test_wave_ac_axes`).

## Limits

- **A waveform kept on an earlier run of the totals** (a trace that names a database of its own
  of type `noise`) is read as versus frequency: the trace stores the analysis and not its X. The
  totals are one point and draw no curve either way.
- **A strip saved in a state before this change** comes back as it was saved (a noise strip on a
  linear X stays linear) until a load brings another analysis and the strips follow.
- **A session log written before this change** replays its loads with the new rule: where the
  session that wrote it showed a noise result on a linear X, the replay shows it on a
  logarithmic one.
- **A noise run made in ASE-L is not plotted by the run at all**: the session's analyses give
  `noise` no place among those the run brings into the viewer (`ase::plot_sim_type`), before
  this change and after it. The rule is reached through Results > `Select…` and then the plot
  button or Ctrl-R, through the viewer's bar, or by a trace put on a strip by hand (Open 6).
  Measured again on 9 December 2026 (look N of the tenth round): for a results file that an
  ASE-L run wrote, Results > `Select…` and then the plot button or Ctrl-R give no curve
  either. Such a file holds the totals first (one point) and the spectra after them, a read
  that asks for noise is handed the first of the two (`read_dataset()`), and the viewer says
  `holds one point: no curve is drawn from it`. That road holds for a file whose curves stand
  first, which is the file this change was rehearsed with. With noise alone ticked the run's
  plot also empties ASE-L's strip. The cures are a card of the decisions page; nothing is
  built.
  Since issue 2146 (eleventh round, the first part of that card's cure) the reader gives a
  read that asks for noise the spectra of such a file too. One door of ASE-L asks for noise
  already and shows them since: a SAVED result of a noise-alone run, picked in Results >
  `Select…`, draws its spectra at the plot button and at Ctrl-R. The run itself, and the last
  run in Results > `Select…`, do not ask for noise yet: issues 2147 and 2148.
  Since issue 2147 (the second part) the run asks for noise: with noise ticked and neither
  AC, S-parameters nor a transient, the plot of a finished run draws the ticked rows that name
  a spectrum, on this issue's logarithmic X, and the plot button does too; where no ticked
  row names one, or the ticked analyses have no waveform at all, the viewer is left as it is
  and one sentence says so. The first sentence of this point ("is not plotted by the run at
  all") is true of the code before that issue only. The last run in Results > `Select…`:
  issue 2148.
- **The rule does not look at the sweep.** A noise sweep made with linear steps is drawn on a
  logarithmic X too, and one that starts at 0 Hz loses its first point from view (measured by
  the second reader: `0 .. 1e+06` on a linear X before, `4.699 .. 6` now). An AC result is
  treated the same way, before this change and after it (Open 5).
- **A noise result loaded BESIDE a transient in view** (a second file read while the transient
  stays the data in view), its vector plotted by name on a new strip: the strip is logarithmic,
  and its X window is the range of both files, as every automatic strip's is when a second file
  is read (an older rule). Measured by the second reader with a noise file of 1 kHz to 100 kHz:
  `-9.602 .. 5`, the spectrum in the last two of fourteen decades, where the linear strip
  before read `0 .. 1e+05` with the spectrum across it; after a Ctrl-R on the transient neither
  shows it. To see the spectrum on that strip: Graph > `Axes…`, the X range typed for that strip
  (the reader typed `1e3 .. 1e5` and the strip showed the sweep, `3 .. 5`). `f` in the viewer
  changes nothing on that strip, and pressed after a typed range it takes the range off again
  (`-9.602 .. 5`). Row NX4 states the window drawn. A repair is not small: the X range of a result
  that is not in view has to be read inside `wviewer::add_trace`, and a strip that then stores
  a window no longer follows.
- The line of an operating-point file picked the same way
  (`wviewer: could not reload op.raw: nothing was read as its tran analysis; the viewer shows what it showed`)
  names an analysis nobody asked for. It is beside this card and not changed.

## Open

**Choices of this issue, for the user to confirm:**

1. **No unit on Y.** A noise strip takes the logarithmic X and nothing else. The alternative:
   the AC rule whole, so that a strip of `db(...)` traces of a noise result reads `dB`.
2. **`Linear X` on a noise strip is the user's kind now**, and a noise strip the user had set to
   `Log X` before this change keeps a mark that no longer says anything. The alternative: none
   that keeps the one rule.
3. **Versus frequency is read from the name of the X vector** (`frequency`). The alternative: by
   the number of points (more than one).
4. **The line for an operating-point file** (Limits): left as it is. The alternative: the line
   names the analysis of the file picked.
5. **A sweep with linear steps takes the logarithmic X too** (Limits), as an AC result does.
   The alternative: the rule reads the sweep of the result and leaves a linear one linear, for
   noise and for AC alike.
6. **A noise run made in ASE-L is not brought into the viewer by the run** (Limits; older). The
   alternative: the run plots its noise rows as it plots an AC run's. A question of its own.
   Answered by the user on 2026-12-09 (the card `a-noise-run-of-ase-l-what-the-run-plots-and-what-it-says`,
   `plot`); built in issues 2146 (the reader) and 2147 (the run's plot and the plot button);
   the last run in Results > `Select…` is issue 2148's.
