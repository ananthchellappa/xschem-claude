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
one below it that a ticked row can be drawn from.** If the preferred one draws a ticked row, nothing
changes. The Command window says it once for each plot that draws something:

```text
ase: the plot shows the DC sweep, not AC: no row ticked Plot can be drawn from AC
```

The rule helps a plot that would draw nothing of the ticked rows. **It does not bring a lower analysis over
curves that are already drawn**: where curves of another analysis would stay in the viewer, the plot and its sentences are as
before this issue.

A row can be drawn from an analysis when two things hold. Its text allows it (`ase::plot_row_need`):

| row ticked Plot | asks for |
|---|---|
| `vt()`, `it()`; `vf()`, `if()`; `vs()`, `is()`; in a formula too | the transient; AC; the DC sweep |
| `ph(out)` | AC or S-parameters |
| `v(out)`, a bare net, `S_1_1`, `@m1[gm]` | any analysis |
| `vdc()`, `idc()` | the operating point, which has no curve and is never chosen |
| a measurement call, a row that mixes two analyses, a formula that names no analysis (`v(a)*2`), a number, a noise total | none: it has no curve |
| `onoise_spectrum`, a device's share of the noise | noise |

And **the results file's plot of that analysis holds every name the row reads** (`ase::plot_row_drawn`,
with the viewer's own lookup of names). So a misspelt net, a script's name (`GBW`) or a parameter that was
not saved is refused by itself and blanks no other row, and an analysis that failed or was ticked after the
run draws nothing. A row that the plot leaves out for its Value does not count either. A digital signal's
row keeps the preferred analysis: it is drawn beside any.

What the viewer holds is asked by `ase::ui::plot_state_for`, the one question of every door:

| door | the lower analysis is shown |
|---|---|
| a finished run's plot, the plot button, `~` | unless a curve of another analysis stays: under `Append`, `New SubWin` and `New Win` any curve in the viewer; under `Replace` a net plotted by hand, another subwindow or tab |
| Ctrl-R and its sentences | unless the viewer holds a curve of another analysis |
| a Direct Plot of nets | only where the viewer shows it already: a net names no analysis |
| a session opened with its viewer | only where the viewer showed it at the save, whatever rows were ticked then (the analysis itself still ticked): the state holds `viewer.shows` |

Where the lower one is not shown for that reason, the refusal's cure works: `untick the AC analysis and
press ~ to plot the DC sweep rows`. A session saved by an older version comes back as it did.

An analysis chosen in Results > `Select…` is read as chosen. A result is saved with the analysis that its
rows are drawn from (`ase::saved_viewtype`). `ase::plot_sim_type` keeps the order.

The results file's headers are read once for a press (`ase::heads_hold`), and not at all where no lower
analysis is ticked.

## Limits

- The way back up is not held off. With the DC sweep in view, a row of AC ticked as well brings AC at the
  next plot or Direct Plot, as a ticked row that uses AC always did: the rows of the DC sweep are refused
  with their sentence, and a net plotted by hand is then drawn from AC, with no line about it.
- Rows of two analyses, none of the preferred one: the higher is drawn, the others are refused with
  the sentence they had.
- A sheet that showed the DC sweep beside AC is opened by an older version as AC: it does not know
  `viewer.shows`.
- A digital signal is known by the last part of its name in the run's digital results.
- What a saved result is noted as is asked of the rows' texts and the file, not of their Values.

## Open (the user's to decide)

1. A net that names no analysis (`v(out)`) beside rows of the DC sweep keeps AC, as ruled ("if a ticked
   row does use AC, nothing changes"). The other choice: such a row gives way when every other row needs
   the DC sweep.
2. An analysis in the results file that is no longer ticked is not shown for the rows that need it; the
   row's sentence says to tick it.

## Rows

`tests/headless/test_plot_needed_analysis_2446.tcl` (both arms): `K` the text of a row, `R` the rule,
`P` the run's plot and the plot button, `D` the other doors, `V` what the viewer holds already (a display),
`H` one read of the headers, `N` a file written by the ngspice on PATH.
