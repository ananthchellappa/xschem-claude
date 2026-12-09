# 2074 — ASE-L: an output row that is a device's parameter as a save line spells it, `@device[parameter]`, is drawn from the results' `i(@device[parameter])`

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=3`

Item S of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on 2026-12-08
(`oscillator-benchs-two-current-rows-can-never-plot-as-saved`, option `step`: "Build the
hand-over step: a row `@device[parameter]` is drawn from the results' `i(@device[parameter])`.
The two lines go away on this bench."; first written down in issue 2023, Limits and Open 1).
Receipt: `doc/claude/left_1915_batch/receipts/R10-S-fix.md`.

## What a user did and saw

On the bench `sky130_oscillator` of the tree's sky130 test library: Tools > `Launch ASE-L`,
Session > `Load State`, `ngspice_state1`, Simulation > `Netlist and Run`. The state has two rows
that name a transistor's current as a save line spells it,
`@m.x4.xm1.msky130_fd_pr__nfet_01v8[id]` and `@m.x5.xm1.msky130_fd_pr__nfet_01v8[id]`. The run
saves both, and the results hold them under the simulator's name for a current,
`i(@m.x4.xm1.msky130_fd_pr__nfet_01v8[id])`. The Calculator reads such a row (its Value cell
says `wave`); the Waveform Viewer had no step from the one spelling to the other, so at every
run the Command window said, for each of the two rows,

    ase: cannot auto-plot 'mx4xm1msky130fdprnfet01v8id' (@m.x4.xm1.msky130_fd_pr__nfet_01v8[id]): unknown token ...

and neither was drawn. Since issue 2023 the line named a cure in two steps.

## What it does now

Measured in the user's form at 1366x768 with the real simulator, the card's lines run as typed
(`/home/analog/gbs15/R10/S/reh/logs/typed_osc_a.txt`; on the code before: `typed_osc_b.txt`,
where both lines are said at the run and again at the plot button, and both Value cells read
`no curve`).

- **The row is drawn, with no edit.** After the run the legend of the Waveforms window starts
  with `mx4xm1msky130fdprnfet01v8id mx5xm1msky130fdprnfet01v8id`, and both Value cells read
  `wave`. The plot hands a row that IS one name of the form
  `@device[parameter]` to the viewer under the results' own name for it, when the results do
  not answer the row's text and do answer `i(<the row's text>)`
  (`ase::ui::plot_params`, `ase::ui::plot_param_name`; called by `ase::ui::auto_plot` right
  after `ase::ui::repair_currents`). The waveform is shown under the row's name.
- **The Calculator and the plot agree**: the rule is the Calculator's own (`calc::et_resolve`),
  asked of the engine by the same two questions.
- **One line says which spelling was plotted**, a note, once per plot for all such rows:

      ase: plotting 2 rows under the results' own names for them: '@m.x4.xm1.msky130_fd_pr__nfet_01v8[id]' as 'i(@m.x4.xm1.msky130_fd_pr__nfet_01v8[id])', '@m.x5.xm1.msky130_fd_pr__nfet_01v8[id]' as 'i(@m.x5.xm1.msky130_fd_pr__nfet_01v8[id])'

  and for one row `ase: plotting the row '@m.xm1[id]' as 'i(@m.xm1[id])', the results' own
  name for it`. More than four rows: the first four are named and the rest counted.
- **The two refusal lines are gone on `sky130_oscillator`.** No other line changed.
- **Four saved benches of the tree's sky130 test library have such a row ticked for the plot**
  and are reached: `sky130_oscillator` (two rows, measured as above); `test_jfet` (`@j1[id]`
  and `@j2[id]`, a DC sweep; measured by the second reader as typed: before, the plot was
  EMPTY, both rows refused with two lines at every plot and both cells `no curve`; now both
  currents are drawn under `j1id` and `j2id`, with the one line and cells `wave`);
  `charge_pump` (two rows `[id]`) and `test_sweep_mos_w` (one): read from their saved states,
  not run. Six more states hold rows `@device[gm]`, `[vth]`, `[vbe]`, `[W]` with Plot clear:
  untouched.
- **The row keeps your text**: the session and its state file are not rewritten.
- **Both doors**: a finished run's own plot and the `~` button. At Ctrl-R in the viewer the
  waveform is still known as the row's (`ase::ui::row_owns`).
- **Not handed over**: a parameter the results hold under its own name (`@m.xm9[gm]`: plotted
  as it is, as before); one they hold under neither name (refused with issue 2023's line, as
  before); a formula over the current (`-@m...[id]`: issue 2023's line names the spelling to
  write, `it(@m...[id])` over a transient, as before).

## Rows

`tests/headless/test_ase_param_row_handover_2074.tcl` (in both lists of
`tests/run_regression.tcl`). S2074-1 to S2074-3 run on both arms (the name, asked of the engine;
the Calculator's agreement; the line; whose waveform it is); S2074-4 to S2074-8 need a display
(a run's plot in the real viewer, the plot button, Ctrl-R, the rows that are not handed over).
One row of another suite stated the refusal of such a row and was brought along: RC4 of
`test_ase_plot_row_cure_2023`. The tip of the day of issue 2023, whose question was that
refusal, asks about a bare name now.

## Limits

- **One line at every plot that draws such a row** (two refusals before, one note now).
- **A row with no name of its own is shown in the legend as `i(@device[id])`**, the results'
  name, not as its own text; a row with a name is shown under its name.
- **With the plain current ticked too** (a Saves row `i(@device[id])` with Plot, as issue
  2023's cure had it added, and the row's own Plot left ticked) the current is drawn twice.
- **A formula over the current is not handed over** and keeps its line with the one-edit cure
  (issue 2023). The Calculator reads such a formula; the plot does not draw it until `it(...)`
  is written.
- **Only the plot of the session's rows.** A name typed in the viewer's own Add Trace is the
  viewer's: `@device[id]` is refused there, `i(@device[id])` is drawn.
- **The Saves-tab cure of issue 2023 is no longer needed for such a row**, and its sentence is
  no longer reached by one; a session that followed it (the current added in the Saves tab, the
  row's Plot unticked) plots as before.
- The line is said in the Command window, which a second ASE-L session window on the bench
  shares; each session says its own at its own plot.
- Not driven: a campaign's points; a block one level down; a saved result or a picked file
  that holds the current under the row's own text (the row is then plotted as it is).

## Open (the user's to decide)

1. **The line at every plot** (a note, one for all rows). The alternative: say it once per
   session, or not at all: the waveform carries the row's name either way.
2. **A formula over the current** stays refused with its cure (Limits). The alternative: the
   hand-over rewrites every such name inside a formula too, as the Calculator does, and issue
   2023's clause for a formula goes.
3. **The saved state of `sky130_oscillator` is left as it is** (the brief's rule; issue 2023,
   Open 3).
