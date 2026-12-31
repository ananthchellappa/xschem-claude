# 2446 — The plot shows an analysis that a ticked row needs

**STAMP:** `v1 claim=fixed tree=5c4f01a34 stamped=2026-12-30 fix=taken open=2`

Reported by the user on 30 December 2026: a run ended well and nothing was plotted.

## What a designer saw

An operating point, a DC sweep and AC were ticked in ASE-L. Five rows were ticked Plot, all of the
DC sweep (`is(...)`, `vs(...)`), and no row of AC. The viewer shows one analysis at a time, and by its
order AC comes before a DC sweep. So the plot chose AC and refused all five rows: `Cannot plot is():
the waveform viewer shows AC; untick the AC analysis and press ~ to plot the DC sweep rows`. The
results file held the sweep.

## What it does now

**If no row ticked Plot can be drawn from the preferred analysis, the plot shows the highest ticked
one below it that a ticked row does need.** If one ticked row uses the preferred one, nothing
changes. The Command window says it once for each plot:

```text
ase: the plot shows the DC sweep, not AC: no row ticked Plot can be drawn from AC
```

The rule is one place, `ase::plot_state_needed`, asked by `ase::plot_state_shown` after the rule of
noise (issue 2147). So every door that asked that rule follows: the plot of a finished run, the plot
button and `~`, Ctrl-R, a Direct Plot, the viewer restored with a session, a reload's sentences, the
sentence of Results > `Select…`, and the analysis a saved result is noted as. `ase::plot_sim_type`
keeps the order.

What each kind of row asks for (`ase::plot_row_need`):

| row ticked Plot | asks for |
|---|---|
| `vt()`, `it()`; `vf()`, `if()`, `ph()`; `vs()`, `is()`; in a formula too | the transient; AC; the DC sweep |
| `v(out)`, a bare net, a digital signal, `@m1[gm]` | any analysis: the preferred one stays |
| `vdc()`, `idc()` | the operating point, which has no curve and is never chosen |
| a measurement call, a row that mixes two analyses, a formula that names no analysis (`v(a)*2`), a number, a noise total | none: it gets no curve from any analysis, so it does not count |
| `onoise_spectrum`, a device's share of the noise | noise, where the file holds that vector |

What the results file holds counts too:

- An analysis that did not run, failed, or left one point is not chosen. With no other choice the plot
  and its sentences are as before.
- A row that names the preferred analysis keeps it only if the file holds a curve of it. With AC ticked
  after the run, a DC row and an AC row ticked: the DC row is drawn, the line ends `(the result holds no
  curve of AC)`, and the AC row is told to run.
- An analysis that is in the file but not ticked is not chosen.

An analysis chosen in Results > `Select…` is read as chosen; the rule does not touch it.

With AC and noise ticked and only a spectrum's row ticked Plot, noise is shown (it was refused). A net
picked by a Direct Plot then is drawn from AC, as before: a noise result holds no net.

## Limits

- A row that names an analysis counts for it, also when the file does not hold its signal (a misspelt
  `vf(outt)`): AC stays, and the row is told so by the sentence it had.
- A bare name that is a script's value (`GBW`) reads like a net: it keeps the preferred analysis.
- With `Append` the plot follows the same rule: a row of AC plotted after rows of a transient brings AC in
  view, and what is in the viewer already is treated as after unticking the transient.
- Rows of two analyses, none of the preferred one: the higher is drawn, the others are refused with
  the sentence they had.

## Open (the user's to decide)

1. A net that names no analysis (`v(out)`) beside rows of the DC sweep keeps AC, as ruled ("if a ticked
   row does use AC, nothing changes"). The other choice: such a row gives way when every other row needs
   the DC sweep.
2. An analysis in the results file that is no longer ticked is not shown for the rows that need it; the
   row's sentence says to tick it.

## Rows

`tests/headless/test_plot_needed_analysis_2446.tcl` (both arms): `K` the text of a row, `R` the rule,
`P` the run's plot and the plot button, `D` the other doors, `N` a file written by the ngspice on PATH.
