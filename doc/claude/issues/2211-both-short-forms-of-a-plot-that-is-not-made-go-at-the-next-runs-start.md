# 2211 — Both short forms of a plot that is not made go at the next run's start: the line over the ASE-L status bar and the word on the Waveforms window's status row

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-12 fix=taken open=1`

Item W of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`: one card
of the batch's decision page, answered by the user on 2026-12-10 with its recommendation
(`when-the-short-form-nothing-plotted-goes-after-a-run-that-fails`, option `both-at-start`: "Both
go at the next run's start"; first written down as Open 3 of issue 2148). Receipt:
`doc/claude/left_1915_batch/receipts/R12-W-fix.md`; probes and logs in `/home/analog/gbs15/R13/W/`.

## What a user did and saw

A noise bench whose run plots nothing (no row ticked Plot names a spectrum). After the run both
windows said `Nothing plotted: tick a spectrum row; see the Command window`: the ASE-L window in
the line over its status bar, the Waveforms window on its status row. The next run was started
and failed. The ASE-L line had gone at that run's start; the Waveforms window went on saying
`Nothing plotted: tick a spectrum row; see the Command window`, about the run before. The same
through a campaign and a `Re-run Point`, neither of which plots.

## What it does now

Where the session's status becomes `Running`, both go: one call of `ase::ui::plot_why` in
`ase::ui::set_status`. A plain run (`ase::ui::run_started`), a campaign (`ase::ui::camp_run`)
and `Re-run Point` (`ase::ui::campres_rerun`) all say `Running` through that proc. What the run
then does decides what stands after it: a plot that again has nothing to draw puts the short
form up in both places again; a run that fails, a campaign and a `Re-run Point` leave both
places without it. The same rule holds for the other short forms that go up the same way (`Nothing
plotted: no waveform to draw; …` of issue 2147, `Selected result not read; …` of issue 2236).

One exception, from the repair pass: `Selected result not read; …` goes up again in both places
after the take-down where the selected result is STILL not read (`ase::ui::viewaway_is`; the
statement stands below `ase::ui::nocards_show`, so a notice owed for the run keeps the line
over the status bar and the Waveforms window's row says the short form).
That is so at a `Re-run Point`'s start, which leaves the selection where it is, and where a
sentence is lifted while a run is under way (the status word is then `Running` again and no run
starts). A plain run and a campaign put the selection back on the last run before the status
changes, so there it goes with the others.

## Rows

`tests/headless/test_short_forms_go_at_run_start_2211.tcl`, in both lists of
`tests/run_regression.tcl`. Groups: `W2211-A` (both arms: the short form on record goes where the
status becomes Running and at no other status word; the three starts say Running through the one
proc), `W2211-1` (the card: up in both places, the next run's start takes both, the run fails
and neither comes back), `W2211-2` (the next press of the plot button, and a run that ends well
and again plots nothing, put both up again), `W2211-3` (a launch refused before it starts).
Row `T2148-G THE WORD AT THE NEXT RUN` of `test_noise_other_doors_2148.tcl` pinned the rule
this card replaced and is turned in the same change.

Red on the code before (this copy's binary with the Tcl of the commit before): both rows of
`W2211-A`, `W2211-1`, `W2211-2` and the second row of `W2211-3`, each with the word still on the
Waveforms window's row after the run's start.

In the user's form (the start line on a scratch copy of the workarea, the bench `test_ac`, a
run by Simulation > `Netlist and Run` with the simulator, 1366x768 and 1920x1080): with issue
2236's short form up in both places, right after the status became `Running` neither place held
it, and neither after the run.

## Limits

- **A launch that is refused before it starts** (the status becomes `Error` and never
  `Running`) takes the line over the ASE-L status bar, as every status word takes any line there
  (issue 1933's rule), and leaves the word on the Waveforms window's row: no run has started
  since the one it speaks of (Open 1).
- **The Waveforms window's row loses the word at that window's own next word or edit** (`u`,
  `U`, a trace added), as before, until the pointer next leaves the plot (issue 2236, its
  repair pass); the ASE-L line then stays until the next run or plot.
- **Where a sentence is lifted while a run is under way** (the status word is put back to
  `Running`: three doors do that) `Nothing plotted: …` goes from both places too, though no run
  starts; it speaks of the run before the one under way.
- The failing run of the rows is made through the session's state and the product's own
  `ase::ui::set_status` and `ase::ui::run_finished`; a run that is STOPPED was not driven (it
  starts with `Running` like any other).

## Open

1. **CONFIRM: built where the status becomes `Running`**, the place Open 3 of issue 2148 named.
   The alternative: at every status word, so that the two places never differ (a launch refused
   before it starts would then take the word off the Waveforms window's row as well, though no
   run has started).
