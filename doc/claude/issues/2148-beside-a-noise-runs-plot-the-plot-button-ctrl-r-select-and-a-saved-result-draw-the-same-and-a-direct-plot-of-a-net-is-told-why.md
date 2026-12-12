# 2148 — Beside a noise run's plot: the plot button, Ctrl-R, Results > Select and a saved result draw the same, and a Direct Plot of a net is told why it is refused

**STAMP:** `v1 claim=fixed tree=99a424a62 stamped=2026-12-12 fix=taken open=5`

Item T, part 3, of the eleventh round of the batch `doc/claude/left_1915_batch/`. Issue 2146
(part 1) gave the reader of results files its rule for a noise run; issue 2147 (part 2) made a
finished run plot the spectra by ONE rule (`ase::plot_state_shown`: noise is shown where a row
ticked Plot names a spectrum that a noise plot of more than one point in the results file
holds). This issue is the doors beside the run's plot: the plot button, Ctrl-R, Results >
`Select…`, a saved result, a Direct Plot, and the limits. Most of the list was already so
after part 2's three repair passes, which put every door on the one rule; this part MEASURED
each line on the bench `test_ac` with both simulators, gave each a row, and repaired the one
door that was not so: a Direct Plot.

## What a user did and saw

1. A DC sweep and a noise analysis ticked, a row `onoise_spectrum` ticked Plot: the Waveforms
   window shows the spectrum. A Direct Plot of the net `out` drew nothing and said
   `ase: cannot plot 'out': unknown token 'out' (not an operator/function, number or raw
   variable)`: the Calculator's words, which name neither the cause (the viewer shows a noise
   result, and a noise result holds no nets) nor anything to do about it.
2. Doing what issue 2067's sentence names for that case (Results > `Select…`, a result of
   another analysis: a saved result of the same sweep) did not help: that result's file holds
   the spectra too, the spectrum's row was still ticked, so the Direct Plot read it as noise
   again and refused the net again.
3. The papers of issue 2147 said that the short form of a fail-safe sentence (`Nothing plotted:
   …`) stands in both its places through a run that fails. Driven on the bench, it does not:
   see Limits.

## What it does now

**1. A Direct Plot of a net where the viewer shows noise is told the cause and a cure that can
be followed**, after the Calculator's own words. The cause is one clause, the same everywhere:
`'out' is not in a noise result, which holds noise spectra and no nets or currents`. The cure
depends on the result that was read (`ase::ui::dp_noise_words`, asked by `ase::ui::dp_finish`
only where the analysis it read is noise; `ase::ui::dp_noise_look` reads the result's vectors
and whose result it is once for all the refused signals of one Direct Plot):

- **The run's own noise result** (nothing selected in Results > `Select…`, or the last run
  picked there), a DC sweep ticked beside noise: `ase: cannot plot 'out': unknown token 'out'
  (not an operator/function, number or raw variable); 'out' is not in a noise result, which
  holds noise spectra and no nets or currents: the DC sweep ticked beside noise is shown when no
  row that names a noise spectrum is ticked Plot (untick the Plot of those rows and run); then
  make the Direct Plot again`.
- **The run's own noise result, no DC sweep ticked**: `… which holds noise spectra and no nets
  or currents: tick AC or a transient beside noise and run (the run then shows that analysis);
  then make the Direct Plot again`.
- **A result selected in Results > `Select…` (a saved one) or a file picked by path**: the
  sentence the user kept in issue 2067, word for word, and after it, at a Direct Plot only, `;
  then make the Direct Plot again`: `… which holds noise spectra and no nets or currents: the
  row needs a result of another analysis in view (select a result of another analysis in
  Results > Select… and press ~); then make the Direct Plot again`.

The first two are the cures a ROW is told over the run's own result since issue 2147
(`ase::ui::plot_unknown_words`, asked with one more word, `dp`, of its last argument `own`),
without the words that are true of a row only (`to plot the row`, `or untick its Plot`). The
first cut of this issue said the kept sentence in all three states; over the run's own result
its cure could not be followed (Results > `Select…` offers no result of another analysis for
such a run, and where one is saved `~` draws the ticked rows, not the picked net). The two
sentences the user kept in issue 2067 are said byte for byte wherever they were said before
the round. Nothing is drawn; the viewer stays as it was where the result read is the one in
view (Limits). A noise name that the result does not hold (`onoise.m9.id`) keeps the
Calculator's words alone, and a spectrum by name draws as before.

**2. Each cure can be followed, and a row follows each** (rows `T2148-DP`, `T2148-DA`): the Plot
of the spectrum's row unticked and a run, or AC ticked and a run, and the Direct Plot made
again draws the net; with a saved result of another analysis selected and `~` pressed, the
Direct Plot made again draws it. For the last of these a result selected in Results >
`Select…` that is noted as another analysis is read as noted at a Direct Plot also where its
file holds spectra and a spectrum's row is ticked. (One condition in the block of
`ase::ui::dp_finish` that reads a noted result, issue 1780's: the note was followed only where
the file does not hold the analysis the session plots; it is followed where that analysis is
noise too, as it was before noise had a place in the order. It reaches the LAST RUN noted
`(dc)` as well: with `Last run` picked while a saved sweep is in view, a Direct Plot draws the
net from the last run's own sweep, where it was refused. The run's plot, the plot button and
Ctrl-R are not changed.)

**3. Measured as already so, and given rows** (bench `test_ac`, 1366x768 and 1920x1080, the
user's build of ngspice and stock ngspice 45.2, the same in both):

- The plot button and Ctrl-R draw what the run drew, in every state tried: noise alone with
  two spectra; a DC sweep beside noise with nets only (the sweep) and with a spectrum's row
  (the spectrum); the operating point beside noise with nets only (the viewer left as it was;
  `op results have no sweep`) and with a spectrum's row (the spectrum); AC beside noise (AC).
  Ctrl-R says `wviewer: reloaded test_ac_ase.raw (<analysis>)` with the analysis the run showed.
- Results > `Select…` lists the last run as what the viewer loaded: `test_ac_ase.raw (noise)`
  after a plot of spectra, `(dc)` after the sweep, `(ac)` after AC beside noise
  (`ase::ui::rsel_rows`).
- A saved result of a noise run is listed with `noise`; selected under a session that plots
  AC, the plot button draws its ticked spectrum on a logarithmic X, tells a net's row issue
  2067's sentence and a phase row the Select cure, and Ctrl-R says `wviewer: reloaded <name>
  (noise)`.
- The last run picked as its `(noise)` row and the spectrum's row unticked since: the plot
  button and Ctrl-R read it as noted (repair pass 3 of issue 2147, ruling N1).
- A net NAMED like a noise vector (`INOISE`) in a DC sweep beside noise is a net: the sweep is
  drawn, with that net on it (ruling N2, now on the bench too).
- A row a reload refuses on a bench with a DC sweep beside noise is given the run's own cure
  (`ase::ui::reload_refuse` asks the one rule).

## Rows

`tests/headless/test_noise_other_doors_2148.tcl`, in both lists of `tests/run_regression.tcl`.
Groups: `T2148-B` (the plot button and Ctrl-R against the run, across the states; on the
display arm the real viewer and a real Ctrl-R), `T2148-S` (a saved noise result), `T2148-N`
(the last run picked as noise), `T2148-DP` (the Direct Plot beside a DC sweep: the line for `v(out)`, `out`
and `v(in)`, a noise name, a spectrum, the cure followed; a saved sweep read as noted; the kept
sentence over a selected noise result, and its cure followed with `~`), `T2148-DA` (noise
alone: the line, and its cure followed), `T2148-G` (the short form at the next
run, at the next press, and at a Direct Plot that only queues), `T2148-R` (a reload's refused
row, with a control that takes the rule away), `T2148-U` (a reload that reads noise where the
sweep was drawn names the row that has no curve: `ase::ui::reload_undrawn`). Without a display the suite runs group B's
first row and prints a `skip:` line for the rest.

Red on the code before this part (this copy's binary with the Tcl of the commit before,
display arm), as the suite stood at the first cut: the row of the sentence (it said `unknown
token` alone) and the row of the saved sweep (the Direct Plot was read as noise and refused).
Red on the first cut's Tcl, as the suite stands now: the three rows that read the lines (`…
A DC SWEEP TICKED BESIDE NOISE, IS TOLD …`, `… THE KEPT SENTENCE OF ISSUE 2067 IS SAID WORD FOR
WORD, and after it …`, `T2148-DA … NOISE ALONE, is told …`). The rows that follow a cure were
green there: the cures worked, the line did not name them. Every other row pins what was
already so and proves no repair.

## Limits

- **Over a selected result the sentence says "the row"** at a Direct Plot, where the user
  picked a signal on the sheet and has no row: issue 2067's words are used as they are (Open 1).
- **A file picked by path carries two cures in one line**: the kept sentence with `; then make
  the Direct Plot again`, and behind it the older `…: select Last run in Results > Select to
  plot from the session`.
- **A bare name that is a misspelt noise vector** (`inoise_spectrun`) is told that it is a net:
  a Direct Plot's signal is a net of the sheet, so a bare name counts as one.
- **"The viewer stays as it was" holds where the result read is the one in view.** A refused
  Direct Plot that reads another result than the one in view moves the viewer to it first (with
  a saved sweep in view and the last run read as noise, four traces lost their curves before
  the line came). And in the mirror state (the sweep shown, a saved result noted `noise`
  selected whose file holds the sweep too) the plot button and Ctrl-R read noise while a Direct
  Plot draws from the sweep, with no word. Both are older than this issue (the same on the
  commit before); a `defect` card. BOTH CURED SINCE, in issue 2210: a Direct Plot reads a result
  noted `noise` as noise, and a Direct Plot of nets that a noise result refuses is refused
  before anything is read.
- **After the cure, a ticked spectrum's row has no curve**: with the saved sweep selected, the
  Direct Plot draws the net on a strip of its own and the Command window says `Direct Plot:
  the result read is of another analysis, so 1 trace kept on an earlier run shows it again`
  and `ase: no curve for '<row>' (onoise_spectrum): the result in view does not hold the row's
  signal; it draws again when the viewer shows a result that holds it` (issue 1780's and issue
  2064's rules, unchanged).
- **Noise beside the operating point**: as issue 2147 says for the run; the plot button and
  Ctrl-R do the same.
- **Noise beside AC**: the run, the plot button and Ctrl-R show AC. A spectrum's row is told
  `… the row needs a noise result in view (select a noise result in Results > Select… and press
  ~)`, and Results > `Select…` lists the last run once, as `(ac)`: it offers no `(noise)` entry
  for it. What works: a saved noise result selected there, or AC unticked and the plot button
  pressed (no new run is needed: the last run's file holds the noise result). Open 5.
- **A campaign and Re-run Point do not plot**, on a noise bench as on any other: a campaign of
  two temperatures on `test_ac` with noise alone (a run directory named first: with none the
  campaign is refused, `this bench names no run directory …`) ran its two points and left the
  Waveforms window as it was, and so did Re-run Point of its first row. With the short form up,
  the ASE-L line goes at the campaign's start and the Waveforms window's row keeps the word
  through both (Open 3). Driven once, through the product's procs and the session's state, not
  the Campaign form by hand; corners and Monte Carlo were not tried.
- **Two noise analyses in one bench** come only from a state written by hand: Analyses >
  `Choose…` holds one row for each type (issue 2146's card R5). Made through the session's
  state here: one strip under one name, `onoise_spectrum`, with the two analyses' spectra as
  two data sets of the same result (122 points where one analysis gives 61); the legend names
  the row once; a row of a total (`onoise_total`) reads no Value there. Both spectra are
  drawn and no wrong number is read, so the bench fails safe; nothing says which curve is
  which analysis (Open 4).
- **The short form's two places do not go together** (this corrects issue 2147's sentence).
  Over the ASE-L window's status bar the line goes at the session's next status word, which is
  the START of the next run (`ase::ui::set_status` takes any line there down, issue 1933's
  rule), whatever that run then does. On the Waveforms window's status row it stays through a
  run that fails, until the next plot (a run that plots, the plot button, a Direct Plot that
  draws), that row's next word, or the viewer's next edit. So after a run that fails the
  Waveforms window still says `Nothing plotted: …` and the ASE-L window does not (Open 3). A
  run that is STOPPED was not driven. CHANGED SINCE, in issue 2211 (the user's answer to Open
  3): both go at the next run's start. AND SINCE, in issue 2236's repair pass: a word the
  viewer's edit took off that row comes back when the pointer next leaves the plot, while no
  plot was made since (row `T2148-G A DIRECT PLOT THAT ONLY QUEUES ITS TRACES` is turned for it).
- **A Direct Plot that only queues its trace** (no results file to read yet) draws nothing:
  the ASE-L line stays, and the Waveforms window's row drops the word, because the queued
  trace is an edit of the viewer.
- **After a run that shows the sweep, the last run is no longer listed as `(noise)`**: the
  list names the analysis the viewer loaded. The noted-noise state arises when the spectrum's
  row is unticked after a run that showed noise.
- **The legend names the row, not the vector**: a row named `onz` with the expression
  `onoise_spectrum` is `onz` in the legend (older rule).

## Open (the user's to decide)

1. **The words of a Direct Plot's refusal over a noise result** (What it does now, 1). Built:
   over the run's own result the cure a row is told there, in a Direct Plot's words (new
   words: `… the DC sweep ticked beside noise is shown when no row that names a noise spectrum
   is ticked Plot (untick the Plot of those rows and run); then make the Direct Plot again`,
   `… tick AC or a transient beside noise and run (the run then shows that analysis); then make
   the Direct Plot again`); over a selected or picked result the kept sentence and `; then make
   the Direct Plot again`. The alternatives: the kept sentence in every state, as the first
   cut (its cure cannot be followed over the run's own result); or, over a selected result, `…
   the signal needs a result of another analysis in view …` for a signal that has no row.
2. **A Direct Plot of a net while the viewer shows the run's own noise result could draw it**
   by bringing the viewer to the run's sweep. Not built: there it is refused with its cause
   and cure (issue 1780's ruling of 2026-11-26: a Direct Plot leaves the waveforms on their
   run). Where a result NOTED as another analysis is selected, the last run noted `(dc)`
   included, it is drawn from that analysis (Open 6). Recommended: leave.
3. **When the short form goes.** As measured (Limits): the ASE-L line at the next run's start,
   the Waveforms window's row at the next plot, word or edit there. The alternative: both go
   at the next run's start (one call of `ase::ui::plot_why` in `ase::ui::set_status`, where
   the status becomes Running); or both stand until the next plot. Recommended: both at the
   next run's start, since the word speaks of the run before. ANSWERED by the user on
   2026-12-10 (`both-at-start`) and BUILT in issue 2211.
4. **Two noise analyses in one bench** (a state written by hand; the form cannot make it). As
   measured (Limits). The alternative: one sentence at the run that says the two analyses'
   spectra are drawn as two data sets under one name. Recommended: leave (both are drawn and
   nothing wrong is read).
5. **Results > `Select…` lists the last run once.** The alternative: one entry for each
   analysis of its file that the viewer can show (`test_ac_ase.raw (ac)` and `test_ac_ase.raw
   (noise)`), so that the cure of a spectrum's row beside AC can be followed for the last run
   from that list. Recommended: leave; the two ways that work are in Limits.
6. **A result noted as another analysis is read as noted at a Direct Plot, also where its file
   holds spectra and a spectrum's row is ticked** (What it does now, 2). Built, because the
   cure of a selected result cannot be followed without it; it takes away a disagreement
   between the doors (the plot button and Ctrl-R read such a result as noted already). It
   reaches the last run noted `(dc)` too: the net is then drawn from the last run's own sweep
   (the second reader on the bench: `v(out)` 0.85065837, 0.90018277, 0.94971337 at the sweep's
   0.85, 0.9, 0.95, the figures stock ngspice prints from that file). The alternative: the one
   rule there too (the Direct Plot is refused again until the spectrum's row is unticked).
