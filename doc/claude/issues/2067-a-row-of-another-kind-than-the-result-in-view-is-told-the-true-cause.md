# 2067 — A row of another kind than the result in view is told the true cause: a net row over a noise result, a noise row over another result

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=1`

Item P of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`row-of-another-kind-than-the-result-in-view-is-told-a-wrong-cause`, option `clauses`; issue
2023, Limits, last point). Receipt: `doc/claude/left_1915_batch/receipts/R10-P-fix.md`; probes
and logs in `/home/analog/gbs15/R10/P/`.

## What a user did and saw

The line for a ticked row that the viewer refuses ends with what the row needs (issue 2023). In
two cases it named a cause that was not the row's. Measured on the code before this change
(suite `test_ase_row_other_kind_cause_2067` on the Tcl of before), one results file with a
transient, an AC sweep and a noise sweep:

- a net row with its Save ticked, `v(lp)`, plotted over the noise sweep:
  `… 'v(lp)' is not in the results of this run though the row's Save is ticked: check the name against the design`.
  The run holds the net in its other analyses; a noise result holds no net at all.
- a noise row, `onoise_spectrum`, plotted over the AC sweep or the transient:
  `… 'onoise_spectrum' names no vector of the results (a value that a script of a bench computed, a let of a .control block, is not in them): write the row's formula instead (double-click it in the Measures tab), or untick its Plot`.

## What it does now

Two more sentences in the line (`ase::ui::plot_unknown_words`, which the plot now hands the
analysis it reads):

    ase: cannot auto-plot 'lpv' (v(lp)): unknown token 'v(lp)' (not an operator/function, number or raw variable); 'v(lp)' is not in a noise result, which holds noise spectra and no nets or currents: the row needs a result of another analysis in view (select a result of another analysis in Results > Select… and press ~)
    ase: cannot auto-plot 'on' (onoise_spectrum): unknown token 'onoise_spectrum' (not an operator/function, number or raw variable); 'onoise_spectrum' is a vector of a noise result and the viewer shows an AC analysis: the row needs a noise result in view (select a noise result in Results > Select… and press ~)

- The first for a NET OR A CURRENT while a noise result is in view, whatever the name says and
  however it is written: the forms a result holds one by (`v(…)`, `i(…)`, `@device[parameter]`,
  `…#branch`; `v(noise_out)` is a net), and a bare name where the row's Save is ticked or the
  row is in the Saves tab (`lp`, `out`: the rows of a saved state are written so; a script's
  value is not saved).
- The second for a noise result's own name while another analysis is in view; it names that
  analysis (`a transient analysis`, `an AC analysis`). A noise name is one the simulator gives
  a noise vector: `onoise_spectrum`, `inoise_spectrum`, `onoise_total`, `inoise_total`, and a
  device's share (`onoise_<device>`, `onoise.<device>`, `inoise_total_<device>`); not any name
  that begins so (`inoise_ref`, a script's value, keeps the script's sentence).
- Both cures were followed as written, one after the other, on that one file: Results > `Select…`
  of the noise sweep and the plot button draws the noise row and refuses the net row with the
  first sentence; Results > `Select…` of the transient and the plot button draws the net row.

Every other row keeps its sentence: a net the run's AC result lacks (Save ticked, or not), a bare
name, a noise name a noise result lacks, `v(onoise_total)` over the spectra.

**Where the line is read.** In the Command window (`xschem CIW`); at 1366x768 it comes to the
front with Alt+F5 (pointer over the main window). The row's Value cell is as before: `no curve`
where its Value is `wave`; a noise name over another result has no Value and its cell stays
empty (measured on `test_ac`).

## Limits

- The two sentences are the plot's (the plot button, a run's plot). At Ctrl-R a net row over a
  noise result gets the reload's own words (`the result in view holds no 'v(lp)'; …`), as before.
- A noise run made in ASE-L is not plotted by the run (another card of this round, looked into,
  not built here): the cure's door is Results > `Select…` and the plot button.
- A phase row over a noise result has its own sentence (issue 2021, band RN19), unchanged.
- A bare name with its Save unticked in the Measures tab may be a script's value: over a noise
  result it keeps the script's sentence, also when it is a net.
- A script's value whose name begins `onoise_` reads as a device's share of the noise and gets
  the second sentence over another result.
- The totals written as a net (`v(onoise_total)`) over the noise spectra keep the sentence of
  before (`… tick the row's Save and run again`).

## Open (the user's to decide)

1. **The words of the two sentences** are new: `… is not in a noise result, which holds noise
   spectra and no nets or currents: the row needs a result of another analysis in view (…)` and
   `… is a vector of a noise result and the viewer shows an AC analysis: the row needs a noise
   result in view (…)`.
   2026-12-10: issue 2147 (a noise run of ASE-L plots its spectra) says a third wording on this
   road, only for a net's row over the RUN'S OWN noise result (`… tick AC or a transient beside
   noise and run to plot the row …`); the two sentences above are word for word what they were
   in the states they were said in (row `T2147-C1 PURE (R6)` of `test_noise_run_plots_2147`).
   The choice between that wording and the kept sentence there too is that issue's Open 8.
