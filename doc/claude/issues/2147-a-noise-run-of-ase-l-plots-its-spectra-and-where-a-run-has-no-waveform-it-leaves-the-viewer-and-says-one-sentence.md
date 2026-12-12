# 2147 — A noise run of ASE-L plots its spectra, and where a run has no waveform for the viewer it leaves the viewer as it is and says one sentence

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=8`

Item T, part 2, of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of the
batch's decision page, answered by the user on the evening of 2026-12-09
(`a-noise-run-of-ase-l-what-the-run-plots-and-what-it-says`, option `plot`; look N of the tenth
round, findings F2 and F3; issue 2024, Limits and Open 6). Issue 2146 (part 1) gave the reader of
results files the rule this part stands on: a read that asks for noise is given the spectra. This
issue is the plot of a finished run. The plot button, Ctrl-R, Results > `Select…` and a saved
result of a noise run are issue 2148 (part 3); what this part changes at those doors, because
they ask the same question as the run, is said under "Limits".

## What a user did and saw

On the bench `test_ac` of the tree's sky130 test library (the user's start line, Tools > `Launch
ASE-L`, Session > `Load State`, `ngspice_state1`), Analyses > `Choose…`, `noise`, output
`v(out)`, input source `V4`, 10 points per decade from 1 Hz to 1 MHz, `Enable`, `OK`; AC, the
transient and the operating point unticked; Simulation > `Netlist and Run`. The run ended `Status:
Ready` and its totals read as Values (`4.54m`, `42.77u`). The plot of the finished run:

- read the results file with no analysis named, was handed the one point of the totals, and said
  `holds one point: no curve is drawn from it`;
- EMPTIED ASE-L's strip: the curves the earlier run had left there were gone;
- told each ticked row `unknown token 'out' … write the row's formula instead (double-click it in
  the Measures tab), or untick its Plot`, advice that does not fit a net of the design;
- never drew the spectra, whatever rows were ticked.

The cause, by proc: `ase::plot_sim_type` takes the ticked analysis of the highest `viewrank` of
the analysis registry (`src/ase.tcl`), and `noise` declared none, like `tf`, `pz`, `sens` and
`disto`. With none of the ranked analyses ticked the answer is nothing, and `ase::ui::auto_plot`
went on with a read that names no analysis.

## What it does now

**1. A run whose analyses have no waveform for the viewer leaves the viewer as it is and says one
sentence** (the fail-safe half). A transfer function, a pole-zero analysis or a DC sensitivity
ticked alone: the results file's first plot holds one point. Nothing is read into the viewer, no
strip is emptied, no row is told of an unknown token. The Command window says, once:

`ase: nothing is plotted and the Waveform Viewer is left as it is: the tf analysis has no waveform
for it; its numbers are in the results file test_ac_ase.raw of the run directory (plot 'Transfer
Function')`

(two analyses are named together: `the tf and pz analyses have no waveform for it; their numbers
…`; the plots are named as the file names them. The sentence promises nothing about rows: of the
transfer function's three numbers two read as a row's Value and `output_impedance_at_v(out)` reads
`Cannot evaluate`, an older cell). Its short form is also put where the designer looks: over the
status bar of the session window, `Nothing plotted: no waveform to draw; see the Command window`
(`ase::ui::plot_why`, through `ase::ui::status_why`), and, since repair pass 2, on the Waveforms
window's own status row where that window is up (`wviewer::status_note`, the call `u` and `U`
speak by): in the user's window places that window covers the session window's line. Over the
session's status bar it is not put up over another reason that is up there; nothing comes to the
front; it goes from both places at the next PLOT (a run that plots, the plot button, a Direct
Plot that draws: `ase::ui::plot_why` with no text, called by `ase::ui::auto_plot` and, since
repair pass 3, by `ase::ui::dp_finish`). Over the session's status bar it goes sooner: at the
session's next status word, which is the START of the next run (`ase::ui::set_status` takes any
line there down, issue 1933's rule), so after a run that fails only the Waveforms window's row
still carries it (driven in issue 2148, rows `T2148-G`; until then this paragraph said that
both stand through such a run, which was read and not driven);
on the viewer's row it also goes with that row's next word and the viewer's next edit (a trace
that a Direct Plot only queues is such an edit). The plot button says the same and leaves the viewer the same. `ase::ui::noplace_line` is the sentence; `ase::ui::auto_plot` asks it before
any row is looked at. Not where the press reads a file picked by path, a result noted as an
analysis in Results > `Select…`, or a saved result in view: the sentence speaks of the run's own
file.

**2. Noise has its place in the order by which a run picks the analysis to show**: above the
operating point and a DC sweep, below S-parameters, AC and a transient (`viewrank 22` in the
registry). **What a plot shows with it is asked of the results file** (`ase::ui::plot_shown`, the
one rule; the run's plot, the plot button and Ctrl-R ask it): noise is shown only where a row
ticked Plot names a vector that a NOISE plot of more than one point in the result's file holds
(`ase::noise_plot_vars`, which tells a noise plot by `calc::analysis_of_plot`, the test issue
2146's reader uses: a net of a DC sweep that is named `inoise` or `onoise_ref` is a net). In
every other case the choice is what it was before this issue for the same ticks: a DC sweep
ticked beside noise is drawn, as before; beside the operating point the run says `ase: op results
have no sweep — nothing to auto-plot` and leaves the viewer, as before; with nothing ticked below
noise, 3 below. With noise ticked, neither AC, S-parameters nor a transient, and such a row:

- the plot of a finished run reads the results file as noise and draws the rows ticked Plot that
  name a spectrum (`onoise_spectrum`, `inoise_spectrum`) on a logarithmic X (issue 2024's rule):
  ONE strip in single plot mode, a strip each in multi plot mode. On the bench above, with the
  user's simulator build: one strip with both, X `0 .. 6` (1 Hz to 1 MHz), Y `3.5e-08 ..
  0.0012`; in multi plot mode `inoise_spectrum` Y `3.5e-08 .. 1.1e-05` and `onoise_spectrum` Y
  `3.5e-06 .. 0.0012`. Every run ended `Status: Ready` on green in about 2 seconds;
- the bench's other ticked rows are refused with one line each, as the Command window prints
  them:
  - a net or a bare name: `ase: cannot auto-plot 'out': unknown token 'out' (not an
    operator/function, number or raw variable); 'out' is not in a noise result, which holds
    noise spectra and no nets or currents: tick AC or a transient beside noise and run to plot
    the row (the run then shows that analysis), or untick its Plot`; where a DC sweep is ticked
    beside noise the line names the way back instead: `… the DC sweep ticked beside noise draws
    the row when no row that names a noise spectrum is ticked Plot (untick the Plot of those rows
    and run), or untick this row's Plot`;
  - a phase row: `ase: cannot auto-plot 'phout' (ph(out)): Cannot plot ph(): the waveform viewer
    shows noise; tick the AC analysis and run to plot the AC rows`; a row written for the
    transient (`vt(out)`): `… tick the transient analysis and run to plot the transient rows`;
  - a row that computes with a noise vector: `ase: not plotted: 'twice' (onoise_total*2): Cannot
    evaluate: no formula reads a noise vector (onoise_total); a row of it alone reads it as its
    Value`; its Value cell reads the same sentence from `Cannot evaluate:` on (4 below);
  - a row that names a noise vector the result does not hold: 3 below;
- the totals go on reading as Values (`4.54m`, `42.77u`): they are read from the file itself,
  with no analysis named, as before.

The cure of the net's line, followed on the bench: AC ticked beside noise, Simulation > `Netlist
and Run`: the run shows the AC analysis, `out` and `minus` on one strip and `ph(out)` on its own.

With AC, S-parameters or a transient ticked beside noise the run shows those, as before.

**3. Noise alone (or beside analyses without a place) and no row ticked Plot names a spectrum the
result holds: the run leaves the viewer as it is and says one sentence.** Before this issue such
a run emptied ASE-L's strip and gave each row the advice that does not fit. It says, once:

`ase: nothing is plotted and the Waveform Viewer is left as it is: the viewer would show the
noise analysis, and no row ticked Plot names a noise spectrum that the result holds
(onoise_spectrum, inoise_spectrum); the totals read as the Values of the rows that name them
(onoise_total, inoise_total)`

and, in the same two places as the first sentence's, the short form `Nothing plotted: tick a
spectrum row; see the Command window`. The plot button says the same. With no
row ticked Plot at all the rule of a plot with no row holds, as for every analysis.

A ticked row that names a noise vector the file does not hold is no spectrum to draw (the rule
asks the file, not the name), and the row is told what brings the vector, never to write a
formula (`ase::ui::noise_absent_words`):
- a device's share with the analysis' contributor table off: `ase: not plotted: 'dev'
  (onoise.m1.id): 'onoise.m1.id' is not in this noise result: a device's share of the noise is
  written when 'Per-device contributor table' is ticked (under Advanced, in the noise analysis of
  Analyses > Choose…): tick it and run, or untick the row's Plot`;
- another noise name: `'inoise' is not in this noise result, which holds no vector of that name
  (its spectra are onoise_spectrum and inoise_spectrum): check the name in the row, or untick its
  Plot`;
- a spectrum's name over a file that holds the totals and no spectra (an older file, or one cut
  after the totals): `'onoise_spectrum' is not in this result, whose file holds no noise spectra:
  a run of the noise analysis writes them; or untick the row's Plot`.
Where the DC sweep is drawn instead, the row keeps the line that plot gives it (issue 2067's).

**4. Two sentences on this road named a cure that could not be followed, and each says what is so
on the bench it is said on.** A formula over a noise vector was told to `write vt(onoise_total),
vf(onoise_total), vdc(onoise_total) or vs(onoise_total)`: none of those analyses holds a noise
vector. `calc::uq_say` now says, by what the results file holds:
- a total, on every bench: `Cannot evaluate: no formula reads a noise vector (onoise_total); a
  row of it alone reads it as its Value`;
- a spectrum where the run shows noise (noise alone, beside the operating point, beside a DC
  sweep): `Cannot evaluate: no formula reads a noise vector (onoise_spectrum); a row of it alone
  draws it`;
- a spectrum where the file holds a transient or an AC analysis (S-parameters are read as AC):
  `Cannot evaluate: no formula reads a noise vector (onoise_spectrum), and a row of it alone is
  not drawn while the run shows the AC analysis: it is drawn where noise is ticked with neither
  AC, a transient nor S-parameters beside it`;
- a formula over a NET on a result that holds noise and no analysis a token names (it was
  offered four spellings none of which that run holds): `Cannot evaluate: out names no analysis,
  and this result holds noise alone: tick AC or a transient beside noise, run, and write vf(out)
  or vt(out)`.
A net's row over the RUN'S OWN noise result was told to `select a result of another analysis in
Results > Select… and press ~`: the last run of such a bench holds no other analysis with a curve
(`ase::ui::plot_unknown_words`, its last parameter `own`; the sentences are in 2 above). Over a
noise result selected by hand on a bench that plots another analysis, and over a saved result,
issue 2067's two sentences stand word for word (the user kept their words: that issue's Open 1;
row `T2147-C1 PURE (R6)`); the wording said for the run's own result is Open 8.

## Rows

`tests/headless/test_noise_run_plots_2147.tcl`, in both lists. Groups F (the fail-safe half: the
sentence, the viewer left, the plot button, a distortion analysis alone still plotted), N (the
order; the spectra on one strip and on a strip each, on a logarithmic X; the lines of the other
rows; the totals' Values; noise beside the operating point; AC beside noise; a bench whose rows
are nets; a contributor the file does not hold), D (a DC sweep beside noise: the sweep drawn, the
spectrum drawn when its row is ticked, the way back), C (the sentences, the two kept ones of
issue 2067 word for word), S (a result saved before this issue, and one whose file holds no
spectra), SD (a result saved from a DC sweep beside noise: its note, its row in the Select list,
its sweep drawn under other ticks) and SN (a noise result picked by hand keeps the Select cure);
a Direct Plot beside the sweep (D) and beside the operating point (N4); the short form over the
session's status bar and on the Waveforms window's status row in F and N. Rows `AG14` and
`AG14n` of `test_ase_core` (the order); row `P2067-1 the plot hands the line the analysis it
reads` of `test_ase_row_other_kind_cause_2067` pins the call's text one character shorter.

## Limits

- **A distortion analysis or an AC sensitivity ticked alone is plotted as before**: a read that
  names no analysis is given the first plot of the file, which is a sweep there, and the rows
  that name its vectors are drawn. The fail-safe sentence is said only where that first plot
  holds one point. Not measured further.
- **A transfer function beside a distortion analysis**: the sentence names both (`the tf and
  disto analyses have no waveform for it`), though the file holds the distortion sweep behind
  the transfer function's one point: a read that names no analysis reaches the first plot of
  the file only, before this issue and after it. And the sentence does not look at whether the
  run computed what it names: it reads the first plot's point count.
- **AC beside noise shows AC; a logarithmic Y and a strip for each spectrum in single plot mode
  are not built** (the card asked for a note about each and there was none): Open 1 to 3.
- **In single plot mode the two spectra share one linear Y**: the input-referred spectrum lies
  near the lower edge beside the output's (the look's picture). Multi plot mode gives each its
  own Y.
- **In multi plot mode a ticked row that the viewer refuses leaves an empty strip** (the
  product's rule for every analysis: the strips are made before the viewer is asked). On a
  noise bench every net's row is such a row: two spectra and two nets ticked gave four strips,
  two of them empty. Unticking the nets' Plot takes them away.
- **After the second fail-safe speaks, the strip on screen is the earlier run's**: a spectrum
  drawn by the run before stays where it was when the next run has no spectrum row ticked. The
  sentence and the line over the status bar say that nothing is plotted; the strip carries no
  mark of its own.
- **Two noise analyses in one bench** are drawn as two data sets under one name (the legend names
  the row once), and the totals' rows read nothing there (`matches 2 different numbers`, older).
  Issue 2148's list.
- **The run's report still says `the results file holds no single-point value for onoise_spectrum
  … so that row has no value`** for a spectrum row that is drawn (older; `missing_note` in
  `src/ase.tcl` is written when the Values are read, before the plot is made, and cannot ask
  whether the row was drawn in one condition).
- **Over a noise result picked by hand** (Results > `Select…` on a bench that plots another
  analysis) and over a saved one, a noise name the result lacks keeps the tenth round's sentence
  (`… names no vector of the results … write the row's formula instead`), which row `P2067-1 THE
  NEIGHBOURS KEEP THEIR SENTENCES` of `test_ase_row_other_kind_cause_2067` pins. The line that
  names the contributor table is said for the run's own noise result.
- **A save notes what the rule answers** (`ase::saved_viewtype`, handed the results file since
  repair pass 2): a result saved from a DC sweep beside noise with the bench's net rows is noted
  `dc` and Results > `Select…` lists it as `dc`, as before the round; saved with a spectrum's
  row ticked it is noted `noise`; a result saved before the round reads as it is noted. A save
  after the ticks moved on notes what the ticks and the file show at the save, not what the
  run showed. **A selected result is read as it is noted, and a note of `noise` is asked of
  the result's FILE alone** (`ase::ui::noted_noise_held`, repair pass 3): where the file holds
  a noise plot of more than one point, Ctrl-R and the plot button read it as noise whatever
  the session ticks (under noise alone with no spectrum's row the plot button keeps the second
  sentence); where it holds the totals and no spectrum, the rule is asked of the session's
  rows. **A
  result noted `dc` that also holds spectra shows them only on the bench that ran it**: picked
  later it is read as its sweep, whatever rows are ticked then.
- **Every door that reads which analysis the viewer shows asks the rule** since repair pass 2
  (`ase::plot_state_shown`): a Direct Plot (`ase::ui::dp_finish`: beside a DC sweep it draws
  beside the sweep as before the round, beside the operating point it says `op results have no
  sweep — nothing to plot`), the viewer's restore, the Select form's status, a reload's
  refusals, the rows' lines. **With a spectrum's row ticked on the DC bench a Direct Plot of a
  net was refused in the Calculator's words** (`unknown token …`): the viewer shows noise there
  by the card (Open 4). Since issue 2148 it is told the cause and its cure after them.
- **With another reason up over the session's status bar the short form is not put there, and
  nothing comes when that reason goes**; the next press of the plot button puts it. The
  Waveforms window's row carries it meanwhile, where that window is up. A Waveforms window
  closed at the press and opened by hand after does not carry the word until the next press.
  The second form's cure (`tick a spectrum row`) is loose where a noise row is ticked and the
  file lacks it (a contributor with the table off, a mistyped name): the Command window's line
  says the true cause. On that row the word
  gives way to the pointer's readout while the pointer is over the plot and both do not fit
  (the viewer's own rule for a word there).
- **The contributor's row beside a DC sweep keeps issue 2067's sentence** (`… the row needs a
  result of another analysis in view …`): followed, its select cannot draw a contributor the
  file does not hold; the table is switched on by its own box in the noise analysis' form.
- **A formula row's Value cell shows the sentence's first characters**, as before the round; the
  whole sentence is in the Command window.
- **The Calculator's sentences of 4 are longer than the 80 characters** row AT9 of
  `test_calc_analysis_tokens` holds the arms of `calc::aq_msg` to; they are made in
  `calc::uq_say`. Not seen in the Calculator's own status line.
- **The plot button and Ctrl-R ask the same question as the run** (`ase::ui::plot_shown`), so on a
  noise bench they read the last run as noise since this part: measured on the bench, the plot
  button draws what the run draws and says the same lines, Ctrl-R in the viewer draws the two
  spectra again, and Results > `Select…` lists the last run as `test_ac_ase.raw (noise)`. Issue
  2148 looks at those doors and adds their rows. On a bench with a transfer function alone
  Ctrl-R says `viewer: could not reload test_ac_ase.raw: nothing was read as its ac analysis;
  the viewer shows what it showed` (the viewer's own words for the analysis it holds) and the
  strips stay.
- **A spectrum row beside AC** (`onoise_spectrum` ticked, AC and noise both ticked) is refused
  with issue 2067's line, `… the row needs a noise result in view (select a noise result in
  Results > Select… and press ~)`: Results > `Select…` lists the last run once, as `(ac)`, and
  offers no noise entry for it (issue 2148, Limits and Open 5). Unticking AC and pressing the plot button draws it (the last run's file holds the
  noise result).
- **A result saved before this issue** from noise beside the operating point is noted `op` in its
  `result.meta`. The note is not written again. Selected in Results > `Select…`, the plot button
  now draws that result's spectra, where it said `op results have no sweep`: a noted `op` never
  named the analysis to read, the session's own choice does, and that is noise now (Open 5).
- **A results file cut inside its data** is read as before this round (the missing points are
  filled, nothing is said): that question is issue 0299's, which the user kept. A noise plot of
  such a file draws what the reader gives.
- **A script that asks the Calculator for a measurement of a noise vector with the analysis named**
  (`ymax(onoise_spectrum)` evaluated "as noise") is still told `that result has no sweep for ymax
  to read an X on (sim_type noise)`: the Calculator's declared limit for noise, on no road of
  ASE-L's rows (a row is told the sentence of 2 above). A script that names noise does get a
  formula over a spectrum evaluated (`onoise_spectrum*2`), so "no formula reads a noise vector"
  speaks of a row and of the Calculator's own Eval, Plot and measurement, where a name needs an
  analysis token and noise has none.
- **Not measured**: stock ngspice through ASE-L's window (the suite's noise fixture is a file
  stock ngspice wrote; the bench was run with the user's build), the per-device contributor
  table, a campaign or `Re-run Point` with noise, a second session window, the plot destinations
  other than Replace, a read-only sheet, a run directory that cannot be written.

## Open (the user's to decide)

1. **Noise beside AC**: the run shows AC, as before. The alternative: noise too, in strips of its
   own.
2. **A logarithmic Y for the spectra.** BUILT BY ISSUE 2208 (was: not built; the strips are linear in Y).
3. **A strip for each spectrum in single plot mode.** Not built; they share one strip.
4. **Where noise stands against a DC sweep and S-parameters.** Built: with a spectrum's row
   ticked Plot a run with a DC sweep and noise draws the spectrum (the card's words: "with noise
   ticked and neither AC nor a transient"); with none ticked it draws the sweep, as before this
   issue. Below S-parameters (the viewer reads them as an AC analysis). The alternative for the
   DC sweep: the sweep always, whatever is ticked (the rank between `op` and `dc`).
5. **A result saved before this issue, noted `op`**: where its file holds spectra and a spectrum's
   row is ticked, the plot button and Ctrl-R now draw them (they said `op results have no sweep`
   and `holds one point`); where its file holds the totals and no spectra they answer as before.
   The alternative: such a result goes on saying `op results have no sweep`, by a new rule that a
   noted `op` of a saved result names the analysis to read.
6. **The viewer left as it is where noise alone is ticked and no ticked row names a spectrum the
   result holds** (3 above), at the run and at the plot button. The alternative: the product's
   rule of a plot whose every row is refused: each row gets its line and ASE-L's strip is
   emptied. (Beside the operating point or a DC sweep the question is gone: the run does what it
   did before this issue.)
7. **The empty strip of a refused row in multi plot mode** (Limits). The alternative: a net's row
   over a noise result is refused before the strips are made. It needs the result's own list of
   vectors, for a noise result holds the saved device currents too.
8. **The line of a net's row over the run's own noise result** (`tick AC or a transient beside
   noise and run to plot the row …`; beside a DC sweep `the DC sweep ticked beside noise draws
   the row …`): a third wording on the road of issue 2067's two sentences, whose words the user
   kept (that issue's Open 1). The alternative: the kept sentence there too (`… the row needs a
   result of another analysis in view (select a result of another analysis in Results > Select…
   and press ~)`), whose cure cannot be followed on a bench whose last run holds noise alone.
9. **The short form in two places** (1 and 3 above): over the session's status bar and on the
   Waveforms window's own status row. The alternative: the ASE-L window only (in the user's
   window places the Waveforms window covers that line), or the Command window alone, as every
   other sentence of a plot.
