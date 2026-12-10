# 2138 — Back on a tab of the Waveforms window, the rows of another analysis than the result in view are taken out and said

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=3`

Item P of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the evening of 2026-12-09
(`row-on-a-viewer-tab-that-is-not-in-front-is-not-taken-out`, option `tab`; issue 2064, Limits and
Open 6). Receipt: `doc/claude/left_1915_batch/receipts/R11-P-fix.md`; probes and logs in
`/home/analog/gbs15/R11/P/`.

## What a user did and saw

An AC plot stood on the first tab of the Waveforms window, the AC row `acv` = `vf(lp)` among it.
A second tab was made (File > `New Tab`) and, with it in front, the viewer was brought to the
transient: by Ctrl-R after Results > `Select…` of the transient, or by a Direct Plot. The rule of
Ctrl-R (issue 2021) and the doors of issue 2064 look at the tab shown, so the row on the first tab
stayed. Back on the first tab the row was drawn from the transient under its own name, its Value
cell read `wave`, and no line had named it. Measured on the code before this change with suite
`test_tab_back_rows_rule_2138` on the Tcl of before (rows T2138-2, T2138-6 and T2138-7 red there);
the card's steps were run in the user's form,
off screen at 1366x768, on the tree of before the round and on this one (the receipt's rehearsal).

## What it does now

1. **Coming back to a tab, the rows of another analysis than the result in view leave that tab and
   are said**, by the rule of Ctrl-R: the row's waveform is taken out, its Value cell reads
   `no curve`, the row stays in the table, and one line names it with the cure of the state, after
   the tab's own line:

       wviewer: tab 'Tab 1'
       ase: no curve for 'acv' (vf(lp)): Cannot plot vf(): the waveform viewer shows transient; select a result that holds an AC analysis in Results > Select and press ~ to plot the AC rows

   (after a Direct Plot with the transient alone ticked the line ends `…; tick the AC analysis,
   untick the transient analysis and run to plot the AC rows`). One call where the tab shown
   changes (`wviewer::tab_rows`, which is `wviewer::door_undrawn` as a Direct Plot asks it), at
   both doors: a tab selected (its button in the tab bar, a replayed `wviewer::select_tab`), and
   the tab in front closed (Ctrl-W, File > `Close Tab`), which brings another to the front.
2. **Only what the rule of Ctrl-R takes out.** A row that names no analysis (`lp`) stays and is
   drawn from the result in view; a waveform plotted by hand stays; a row the result cannot draw
   at all (a phase under a transient) stays under its name; the Ctrl-R that brought the other
   analysis in view said it, and it is not said a second time at the tab (row T2138-9).
3. **A switch back and forth with nothing to take out says nothing and changes nothing**: the
   strips, their ranges and the tab's undo list are as they were (row T2138-3).
4. **The strip the row left stays**, empty; its Y is automatic again, as on a strip that Ctrl-R
   empties (a Y window belongs to the waveforms it was typed for).
5. **The switch is no undo step and takes none off.** `u` on that tab afterwards goes to the step
   before, and there too the row is not drawn from the result in view (issue 2086): its cell stays
   `no curve`.
6. The session log holds the tab switch's own line as before; a replay of it asks the same rule.

## Limits

- **The X of a strip on a tab that was not in front.** At the Ctrl-R (or the Direct Plot) that
  brought the other analysis in view, every strip of every tab that holds a waveform takes the X
  axis of that analysis, unless the user had set its kind (issue 1987; older, not changed). The
  row was still on its strip then, so the strip lost an X range typed on it and stands on the
  transient's linear, automatic X when its tab comes back; a strip that Ctrl-R empties on the tab
  in front keeps the X typed on it (row T2138-4 holds both). Open 2.
- **The row is taken out when its tab comes back, not before**: while the tab is not in front its
  cell still reads `wave`, and a state saved meanwhile holds the row's waveform on that tab.
- A row with no data on the result in view was said at the Ctrl-R, on whichever tab it stands
  (issue 2064). At the tab only the rows taken out then are said, each once; with nothing to
  take out nothing is said. The Value cells are told of every row with no curve all the same: a
  row whose signal the result in view lacks reads `no curve` before the click on the tab, after
  it, back on the other tab and after a fill of the pane (row T2138-10).
- **A waveform plotted by hand under a ticked row's own name leaves with the row**, by the rule
  of Ctrl-R (issue 2021: `ase::ui::row_owns` takes a waveform without ASE-L's mark for the row's
  where it carries the row's own name). One line names the row; `u` does not bring the hand's
  waveform back (the switch is no undo step), and the named cure brings back the row's only.
- A state loaded, or a viewer state restored, shows the tab it stored: the rule is not asked there.
- **With a noise result in view (issues 2146, 2147) the rule finds nothing to take out.** A noise
  result holds no net and no current, so no row of the tab can be drawn from it under its own
  name: a net's row and a row written for another analysis stay on the tab under their names
  with no curve (the run's plot named each once, with its cure), and a spectrum's row on a tab
  that comes back under a transient stays the same way. Where a DC sweep ticked beside noise is
  what the run shows, the rule works as on any sweep, and the row's line carries that bench's
  own cure, `tick the AC analysis and run` (the join of the eleventh round, rows `T2138-J`).
- A second ASE-L session window on the same bench has its own Waveforms window and tabs.
- A viewer with no ASE-L session behind it has no rows, and nothing leaves it.

## Open (the user's to decide)

1. **Is the tab switch an undo step?** Built: no (a tab switch is navigation, as before; what
   `u` does afterwards is what it does after a Ctrl-R, issue 2086). The other option: one `u`
   on that tab puts the row's waveform back until the next switch takes it out again.
2. **The X of the strip the row left on a tab that was not in front** (Limits): built: as it
   stood after the Ctrl-R, the analysis in view's own. The other option: the rows are taken off
   every tab at the Ctrl-R itself, so that such a strip keeps a typed X as on the tab in front
   (a larger change of issue 2021's rule).
3. **Each tab keeps the result it was drawn from** (the card's other option, `pertab`): not
   built; a feature of its own.
