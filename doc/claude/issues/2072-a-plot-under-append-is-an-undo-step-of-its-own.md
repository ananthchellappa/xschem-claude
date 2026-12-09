# 2072 — Waveform Viewer: a plot of ASE-L's rows under the destination Append was no undo step; it is one

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=5`

Item S of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on 2026-12-08 (`plot-under-append-is-no-undo-step`, option
`step`: "A plot under Append is an undo step of its own: `u` takes just the appended rows, and a
strip made for them, off. As under Replace."; first written down in issue 2022, Limits).
Receipt: `doc/claude/left_1915_batch/receipts/R10-S-fix.md`.

## What a user did and saw

In the ASE-L session window the plot destination set to `Append`, some rows ticked, the plot
button `~`: the rows are added to the target strip of the Waveform Viewer, and a phase or a dB
row to a strip of its own. Then `u` in the Waveforms window.

The plot had added no step to the viewer's undo list. With nothing else in the list `u` changed
nothing: the appended rows and the strip made for them stayed. With an earlier step in the list
(a strip added by hand, an earlier plot under Replace) `u` went back across THAT step, and
everything appended since went with it at once.

**Why.** Under Replace the step is taken where ASE-L's own traces leave the subwindow
(`wviewer::owned_clear`); New SubWin takes one with the new subwindow. Under Append nothing
leaves and nothing took a step.

## What it does now

Measured in the user's form at 1366x768 with the real simulator, the card's lines run as typed
on the bench `test_ac` (`/home/analog/gbs15/R10/S/reh/logs/typed_ac_a.txt`, steps 5 to 9; on the
code before: `typed_ac_b.txt`). There the undo list of the Waveforms window held 2 steps before
the plot under Append and 2 after it, and `u` went back across the plot before, taking
everything appended with it; now it holds 3 after the plot, `u` takes the appended rows off the
three strips and leaves what the plot before drew, and `U` puts them back. With the wheel
turned three notches over the first strip before the plot (its Y window 16.76 .. 126.5), `u`
after the plot under Append leaves that window as it was (`reh/logs/card_Sc1_a.txt`, steps 5
to 7).

- **A plot under Append is one undo step**, taken by `ase::ui::auto_plot` before the rows and
  a strip made for them land (`wviewer::plot_undo_open`, the step a Direct Plot takes) and
  closed once the rows are in (`wviewer::plot_undo_close`). `u` takes off just the rows of
  that plot and a strip it made for them; what was there before the plot is as it was: the
  strips, their rows, the axes they drew (their X kind, their X and Y windows), the strip added
  by hand. `U` brings the plot back, on the axes it drew.
- **Two plots under Append are two steps**: `u` takes them off one at a time.
- **Both doors**: the `~` button and a finished run's own plot.
- **Multi-plot mode**: the strips the plot put on top go in one step.
- **A plot that adds nothing is no step**: where every ticked row is refused and no strip is
  made, the undo list is as it was and `u` takes the edit before.
- **`u` brings back the sheet before the plot exactly** where the plot kept the data in view
  (the same analysis before and after it): the strips, their rows and every window they drew,
  also a Y zoom made with the wheel and a window a strip stores that nobody typed. The step is
  then only named a plot's step (`wviewer::plot_step_mark`).
- **Where the plot put another analysis in view** (an AC result appended over a transient's
  strip) the step is the step of a run's plot, as under Replace
  (`wviewer::replace_step_mark`), and `u` follows the viewer's rule for it: a strip that comes
  back with other rows is not left on the X axis of the analysis that is no longer in view (it
  takes the X kind of the data in view and its X window goes), and of its Y only a range you
  typed comes back. `U` gives the sheet after the plot again.
  Since the round was joined, a ticked row written for the analysis of before (a transient row
  `vt(lp)` when the AC result is appended) is no longer left on the strip, drawn from the result
  the plot read: its waveform leaves before the step is taken (issue 2064, the fifth door), so
  `u` does not bring it back. And after every `u` and `U` of a plot's step the rule of the
  reload is asked (issue 2086), after this issue's line of the session log.
- **The session log.** The `u` and the `U` of a plot's step, under Append and under Replace,
  are written as a comment, for example `# wviewer::undo <session>: a plot of ASE-L's rows is
  taken back; the plot is not in this log, so a replay takes nothing back for it`. Before, the
  log held `wviewer::undo <session>` and no line for the plot, so a replay (Tools > `Replay
  action log...`) took back the edit made BEFORE the plot. The `u` of any other step is the
  line it was. The comment for `U` ends `... is brought back; the plot is not in this log, so a
  replay brings nothing back for it`.
- **Only where the plot is not in the log.** The press of the plot button and a finished run's
  plot write no line. A plot TYPED in the Command window (`ase::ui::plot_outputs <session>`)
  is a live line of the log, and the `u` and `U` of its step stay `wviewer::undo <session>` and
  `wviewer::redo <session>`: a replay makes that plot and takes it back, as the session did
  (`wviewer::typed_live`).
- Under Replace, New SubWin and New Win the undo steps are as they were.

## Rows

`tests/headless/test_append_plot_undo_2072.tcl` (in both lists of `tests/run_regression.tcl`).
S2072-1 and S2072-2 run on both arms (the length of the undo list, the step's name, a plot that
adds nothing); S2072-3 to S2072-11 press `u` and `U` on the real viewer and need a display:
S2072-9 turns the wheel before the plot, S2072-10 zooms and folds the view before it, S2072-11
reads the session log (the log file itself when the action log is on) and replays it, at the
Append door and at the Replace door; S2072-12 (with the action log on only) types the plot in
the Command window and replays the log's part, at both doors.

## Limits

- **What `u` puts back after a plot that brought another analysis into view is the viewer's
  rule for a run's plot, not changed here** (issues 1945, 1971 and 2021): a Y window nobody
  typed is left out there, and a typed X window of the other analysis goes; `U` has both.
- **Under Replace a zoom nobody typed still goes at the `u` of a plot that changed a strip's
  rows** (the answer of the ninth round for a run's plot under Replace; not changed).
- **A replay of the session log makes no plot from the plot button or a run**: the press of
  the plot button and a finished run's plot write no line, so the replayed sheet holds the
  session's edits and none of those plots, and its strips differ from the session's by the rows
  they drew. A plot typed in the Command window is replayed.
- **A plot made while a log is replayed from the menu** (Tools > `Replay action log...`) is not
  a typed one: the `u` of its step is a comment in the session's own log. A plot typed in the
  Execute TCL dialog writes no line and is treated as the button's.
- **The Value cells of the session window do not follow a `u`** in the viewer (older; issue
  2021's reader, C4): a row taken off by `u` still reads `wave` until the next plot.
- **The first plot into an empty viewer under Replace is still no step** (nothing was
  replaced); under Append it is one, and `u` then leaves the empty viewer.
- A second ASE-L session window on the bench has its own viewer and its own undo list.
- Not driven: `u` after an Append made while a campaign's point is waited for (the plot is
  refused there); a block one level down.

## Open (the user's to decide)

1. **The step is taken for a finished run's plot too**, as under Replace. The alternative: only
   for the `~` button.
2. **The first plot into an empty viewer is a step under Append and none under Replace**
   (Limits). The alternative: a step under Replace too (not asked for; older).
3. **The Value cells after `u`** (Limits): left as they are. The alternative: the cells follow
   the viewer's undo.
4. **Which step it is.** A plot under Append that kept the data in view is put back exactly;
   one that brought another analysis into view is the step of a run's plot (its X follows the
   data in view). The alternative: the exact sheet always, which leaves a strip on the other
   analysis' X after `u`.
5. **Under Replace a plot that takes none of ASE-L's rows out is still no undo step**: its `u`
   takes the plot's rows off AND the edit before it, in one press (older; the card's "as under
   Replace" does not know this case). The alternative: such a plot takes a step too.
