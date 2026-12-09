# 2086 — Waveform Viewer: `u` after a reload drew a row of another analysis again, from the result in view

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=2`

Item V of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on 2026-12-08
(`u-after-a-reload-draws-a-row-of-another-analysis-from-the-result-in-view`, option `rule`:
"After `u` the rule of the reload holds: a row of another analysis is not drawn, is said, and
the cells follow. `u` then shows the plot before, less the rows that the result in view cannot
draw."; first written down in issue 2021, Limits). Receipt:
`doc/claude/left_1915_batch/receipts/R10-V-fix.md`.

## What a user did and saw

An ASE-L session plots its AC analysis: a signal, a row written for the AC analysis (`vf(lp)`,
named `acv`) and a phase row. One edit in the viewer (a Y range typed in Graph > `Axes...`),
then Results > `Select…` of the transient and Ctrl-R: the AC row leaves the viewer and the
Command window says so (issue 2021). Then `u`: the plot of before the edit came back, and with
it the AC row, drawn from the transient under its own name: a wrong curve, while its Value cell
went on reading `no curve`.

**Why.** The step of the undo history holds the row's waveform, and nothing asked the reload's
rule when the step went on screen.

## What it does now

**Once `u` or `U` has put a step on screen, the reload's rule is asked.** It is issue 2021's
rule and no second one: the rows the analysis in view refuses are taken out of the viewer
(`ase::ui::reload_refuse`), what the result in view holds no data for is looked up
(`wviewer::undrawn`), both are said, and the Value cells follow (`wviewer::undrawn_say`,
`ase::ui::reload_undrawn`). In the card's steps `u` shows the plot of before the edit less the
AC row, the Command window says

`ase: no curve for 'acv' (vf(lp)): Cannot plot vf(): the waveform viewer shows transient; select a result that holds an AC analysis in Results > Select and press ~ to plot the AC rows`

and the cells of the AC row and of the phase row read `no curve`.

- **A press that takes no row out** and leaves the waveforms with no curve as they were says
  nothing about rows.
- **No step of its own**: the walk of `u` and `U` is the one it was; a step that came back less
  a row holds it no more when it is given again.
- The cure the line names (Results > `Select…` of the AC result, the plot button) draws the row
  again and its cell reads `wave`.
- A viewer with no ASE-L session behind it has no rows: nothing leaves it.

The code: `wviewer::step_rows` (new) and `wviewer::history_step` (it notes what has no curve
before the step goes in, and calls `wviewer::step_rows` after `wviewer::state_apply`).

**Where the round was joined** (receipt `doc/claude/left_1915_batch/receipts/R10-JOIN-JP.md`):

- **After the other doors onto another result (issue 2064)**: a file typed in the viewer's bar,
  a Direct Plot, a Plot Difference. Those doors take the row out themselves; a step from before
  the door (any edit on the plot) still holds it. The `u` that goes back to such a step (the
  first after a typed file, the second after a Direct Plot or a Plot Difference) does not draw
  the row from the result in view: it is out, its cell reads `no curve`, and its line is said
  once, at that press; Shift-u and the presses after say nothing. Both ways (an AC row over a
  transient, a transient row over an AC result).
- **The steps of ASE-L's plots (issue 2072)**: the `u` of a step named a plot's (Append), of a
  step marked a run's plot (Replace) and of the step of a plot typed in the Command window ask
  the rule like any other, after that issue's line of the session log (a comment for the first
  two, the live line for the third); the rule writes no log line of its own.
- **A plot under Append that reads another analysis** takes the waveform of a ticked row written
  for the analysis of before out itself, before its undo point (`ase::ui::plot_rows_out`, asked
  by `ase::ui::auto_plot`; the plot's own line names the row with its cure): `u` then goes back
  to a sheet that does not hold it and says nothing.

## Rows

`tests/headless/test_wave_undo_row_rule_2086.tcl` (in both lists of `tests/run_regression.tcl`):
V2086-1 on both arms (the door, and that it is the reload's own rule), V2086-2 to V2086-4 with a
display (the card's steps with real keys on the real viewer and session window, the walk of `u`
and `U` to both ends, no flood, the cure followed, a viewer whose rows are all of the analysis
in view), and the join's V2086-5 (the other doors of issue 2064, then `u`; what stays is held
against the file's own bytes by `tests/headless/raw_points.py`) and V2086-6 (the Append door;
the `u` of each kind of step of issue 2072 after a Ctrl-R onto another analysis). `test_wave_grid`'s list of the rebuilds that fold the strips first has one name more,
`step_rows`.

## Limits

- The line names no door (issue 2064): it reads the same at Ctrl-R, at a Direct Plot, at a file
  typed in the viewer's bar and at a press of `u`.
- A row whose waveform stays for another row of the same text (two rows that hand the viewer one
  text) has its cell brought along only when the press took a row out or changed what has no
  curve.
- **The line is said at EVERY `u` that brings the row back**: with three steps taken over the
  AC plot before the reload, three presses of `u` say it three times, and the phase row's line
  with it (a line or two per press, true each time). `U` over those steps says nothing: they
  were taken less the row.
- **The line is read only in the Command window.** At 1366x768 with the window places the user
  has saved, that window is the lowest of the stack, under the schematic, the ASE-L window and
  the Waveforms window; the viewer's own line says nothing of the row; ASE-L's Value cells (`no
  curve`) are in view. The same place and words as at Ctrl-R (issue 2021).

## Open

**Choices of this issue, for the user to confirm:**

1. **`U` asks the rule as `u` does** (the card names `u`; a step given again can hold such a
   row too).
2. **Said only at a press that changes something about the rows** (no flood); the alternative:
   at every press, as every Ctrl-R says its lines.
