# 2140 — Under `Replace`, a plot that finds none of ASE-L's rows to take out of the Waveforms window is an undo step too

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=2`

Item P of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the evening of 2026-12-09
(`under-replace-a-plot-that-takes-none-of-ase-ls-rows-out-is-no-undo-step`, option `step`; issue
2072, Limits). Receipt: `doc/claude/left_1915_batch/receipts/R11-P-fix.md`; probes and logs in
`/home/analog/gbs15/R11/P/`.

## What a user did and saw

Under the destination `Replace` the undo step of a plot is the one taken where ASE-L's rows leave
the viewer. A plot that found none to take out took no step. The card's steps: a plot of `lp div`;
the `Plot` boxes unticked and the plot button: the strip is empty; `lp` ticked again and the plot
button: `lp` is drawn; `u` over the Waveforms window: `lp div`. One press took the last plot off
AND undid the emptying before it; the sheet before the last plot, the empty strip, did not come
back. Measured on the code before this change with suite `test_replace_plot_step_2140` on the Tcl
of before (rows U2140-1, U2140-5, U2140-6 and U2140-7 red there); the card's steps were run in the user's form,
off screen at 1366x768, on the tree of before the round and on this one (the receipt's rehearsal).

## What it does now

1. **The plot button's plot into a Waveforms window that is up and holds none of ASE-L's rows in
   its target subwindow is one undo step.** The card's steps end on the empty strip at one `u`;
   a second `u` takes the emptying back (`lp div`); `U` twice brings both back, one press each.
2. **Which step it is follows the rule of a plot under `Append`** (issue 2072). A plot that kept
   the analysis in view leaves a step that `u` puts back exactly, named a plot's step
   (`wviewer::plot_step_mark`). A plot that put another analysis in view (the AC plot emptied,
   then the transient plotted) leaves the step of a run's plot, as `Replace` takes where it finds
   rows to take out (`wviewer::replace_step_mark`): `u` then follows the rule of that step for the
   strips that hold a waveform (issue 2072, row S2072-8). The emptied strip itself comes back as
   it stood before the plot; `U`, or the plot button again, draws the row on the transient's
   linear X (row U2140-8). Either way its `u` is a comment in the session log (the plot itself
   is not in the log).
3. **`u` takes the plot off and nothing more**: a waveform plotted by hand stays (row U2140-6), and
   an edit the user made before the plot stays (a strip added by hand: row U2140-7; before, `u`
   took the edit off with the plot).
4. **A plot that draws nothing is no step** (its only row refused: a phase over the transient): no
   press of `u` that shows nothing is added (row U2140-2).
5. **A second plot of the same rows is as it was**: one step, the one taken where the rows leave
   (row U2140-3; the user left the card `u-after-a-second-plot-of-the-same-rows-shows-nothing`).

The step is taken in `ase::ui::auto_plot` where `wviewer::owned_clear` finds nothing to take out,
with `wviewer::plot_undo_open`, and closed with `wviewer::plot_undo_close` once the rows are in,
as the step of a plot under `Append` is (issue 2072). The test is `wviewer::owned_clear`'s own
(`wviewer::owned_in` over the target subwindow), asked right before it.

## Limits

- **The plot that OPENS the Waveforms window is no step**, as before: there is no sheet before it
  to go back to, and `u` after it says that there is nothing to undo (row U2140-4). Open 1.
- **A finished run's own plot** (Results > `Auto Plot Outputs After Simulation`) into a viewer with
  none of ASE-L's rows is no step, as before (row U2140-6). Such a plot leaves the redo side
  standing and the run kept for it (issue 1780: a net plotted by hand and taken out with `u`
  comes back at `U` on the run it showed; rows OV34 of `test_wave_overlay_latest_1780`); a step
  there would throw that redo side away. So after a RUN into an emptied viewer one `u` still goes
  back across the run's plot and the emptying before it. Open 2.
- **The redo side goes at the plot button's step**, as at every step: a `u` made before that
  press cannot be given again with `U`.
- The plot button with NO row ticked into a viewer with none of ASE-L's rows changes no waveform
  and takes no step; where it removes empty strips it made earlier, that is not undone by `u`.
- **An empty strip keeps the X it had.** After the AC plot was emptied and the transient plotted,
  `u` brings the empty strip back with the AC's logarithmic X while the transient is in view (row
  U2140-8); nothing is drawn on it, and the next plot onto it takes the transient's X.
- `Append` is issue 2072's; `New SubWin` and `New Win` take no step of their own (not changed).
- The undo list restores strips, not the result in view (issue 2021's limit).

## Open (the user's to decide)

1. **The plot that opens the Waveforms window**: no step (built, as before). The other option: a
   step too, so that `u` right after the first plot shows the empty window.
2. **A finished run's plot into a viewer with none of ASE-L's rows**: no step (built, as before;
   Limits). The other option: a step too, which gives up issue 1780's redo side there (a net taken
   out with `u` before the run could no longer be brought back with `U` after it), and needs the
   keep of that run changed with it (`wviewer::hold_manual`).
