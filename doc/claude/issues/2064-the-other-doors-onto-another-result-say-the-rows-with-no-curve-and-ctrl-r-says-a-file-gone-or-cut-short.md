# 2064 — The other doors that bring the waveforms to another result say the rows with no curve too; Ctrl-R says truly that the result's file is gone or ends early

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=7`

Item P of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`other-doors-onto-another-result-do-not-say-the-rows-with-no-curve`, option `say`; issue 2021,
Limits and Open 2). Receipt: `doc/claude/left_1915_batch/receipts/R10-P-fix.md`; probes and logs in
`/home/analog/gbs15/R10/P/`.

## What a user did and saw

Since issue 2021, Ctrl-R, File > `Reload` of the Waveforms window and the plot button say each
row that the result in view cannot draw. Four other doors bring the waveforms to another result.
Each was driven on the code before this change (suite `test_wave_other_doors_no_curve_2064` on
the Tcl of before), an AC plot with a phase row `phlp` on its own strip:

| door | what it said of the phase row | the row's Value cell |
|---|---|---|
| a results file (a transient) typed in the Waveform Viewer's own bar | nothing | `wave` |
| a Direct Plot that reads the transient | nothing of the row | `wave` |
| a Plot Difference that reads the transient | nothing of the row | `wave` |
| the plot button with no row ticked (a phase plotted by hand, `ph(div)`) | nothing | (no row) |

And at three of the doors (a typed file, a Direct Plot, a Plot Difference) a row written for
ANOTHER analysis than the result read was DRAWN from it under the row's own name, its cell
`wave`, with no word: after a Direct Plot onto the transient the AC row `acv` = `vf(lp)` showed
the transient's column (101 points `0, 0, 0 … 0.998302444`, where the file's AC magnitude is 20
points `0.99503719 … 0.447213595`: both read from the results file's own bytes by Python), and a
transient row `vt(lp)` showed the AC magnitude after a Direct Plot the other way. Older than this
round; Ctrl-R takes such a row out since issue 2021.

And two older things at Ctrl-R: with the result's file gone from the disk it said
`wviewer: nothing to reload: no result file is attached to this window`, though one was attached;
and a results file cut to a third of its length was reloaded without a word
(`wviewer: reloaded tbrw_ase.raw (tran)` alone).

## What it does now

1. **Each of the four doors says the rows with no curve**, by the reload's own two procs
   (`wviewer::undrawn`, `wviewer::undrawn_say`, asked through `wviewer::door_undrawn`): ASE-L's
   line for its own rows, with their Value cells, and the viewer's one line for a waveform
   plotted by hand.

       ase: no curve for 'phlp' (ph(lp)): Cannot plot ph(): the waveform viewer shows transient; it draws again when the viewer shows an AC analysis: Results > Select of a result that holds one, then Ctrl-R
       wviewer: trace 'ph(div)' has no curve: tbrw_ase.raw (tran) holds no such signal; it draws again when the viewer shows a result that holds it

   The row's Value cell then reads `no curve`. Once per press. The cure the first line names was
   followed right after the typed file (Results > `Select…` of the run's AC row, Ctrl-R): the phase
   draws again, the cell reads `wave`, no line.
   **The line ends with the cure that the state can follow** (`ase::ui::reload_nocurve_why`, which
   now gets the session's state). Where a result of another analysis than the session's own is in
   view (a saved result or another row chosen in Results > `Select…`, a typed file), it is the
   reload's, above. Where the analysis in view is the one the session itself plots by its ticks
   (the transient ticked again after an AC plot, then a Direct Plot), it is the plot's own:

       ase: no curve for 'phout' (ph(out)): Cannot plot ph(): the waveform viewer shows transient; untick the transient analysis and press ~ to plot the AC rows

   WHERE A RESULT IS CHOSEN in Results > `Select…`, the line names that door's cure whatever
   the ticks say (the plot button then reads the chosen result): `select a result that holds an
   AC analysis in Results > Select and press ~ …` for a taken-out row, `Results > Select of a
   result that holds one, then Ctrl-R` for a row with no data. A line that names more than one
   row says `they draw again`.
   Found when the card was run as typed on `test_ac`: in that state the Select form lists no
   result of the AC analysis, so the reload's cure could not be followed. Followed as written
   there (the transient unticked, `~`): the phase draws, the cell reads `wave`. With the AC
   analysis unticked the words are `tick the AC analysis, untick the transient analysis and run to
   plot the AC rows` (followed in the suite: a run, the phase plotted).
   **Rows with one same cause share ONE line**, the first four named and the rest counted. The
   cause of a row whose signal the result does not hold names no row and no vector any more (it
   read `the result in view holds no '<vector>'`, and seven such rows were seven lines, at
   Ctrl-R too):

       ase: no curve for 'r2' (n2), 'r3' (n3), 'r4' (n4), 'r5' (n5) and 3 more ticked rows: the result in view does not hold their signals; they draw again when the viewer shows a result that holds them

   (one row: `… the result in view does not hold the row's signal; it draws again when the
   viewer shows a result that holds it`). Followed: the whole file in view again, Ctrl-R: every
   row draws, no line.
   **At a file typed in the viewer's bar an EXPRESSION with no curve is said too**, a row's and
   one plotted by hand: that door makes no load that tells of expressions (the `is empty`
   lines of Ctrl-R, a Direct Plot and a Plot Difference), so there the lines are

       ase: no curve for 'dbr' (db(vf(lp))): Cannot plot vf(): the waveform viewer shows transient; it draws again when the viewer shows an AC analysis: Results > Select of a result that holds one, then Ctrl-R
       wviewer: trace 'expr1' has no curve: an expression is not computed again on a file typed in the viewer's bar; Ctrl-R computes it when the result it reads is of the analysis it was computed on

   and, for an expression row whose analysis IS the typed file's (another AC sweep typed over
   the AC plot), `… the row is an expression, which is not computed again on a file typed in
   the viewer's bar; Ctrl-R computes it when the result it reads is of the analysis it was
   computed on`. Both cures followed: the expressions draw again, the cell reads `wave`. At
   the doors whose load spoke there is no second line.
2. **A row written for another analysis than the result read is taken out of the viewer and
   said** (where its waveform is on the tab in front), at a file typed in the bar, a Direct Plot
   and a Plot Difference, by the one rule
   Ctrl-R has since issue 2021 (`ase::ui::reload_refuse`, asked through
   `wviewer::door_undrawn` with the strips folded first): its waveform leaves, its cell reads
   `no curve`, one line names it with the cure of the state, the row stays in the table.

       ase: no curve for 'acv' (vf(lp)): Cannot plot vf(): the waveform viewer shows transient; select a result that holds an AC analysis in Results > Select and press ~ to plot the AC rows
       ase: no curve for 'acv' (vf(lp)): Cannot plot vf(): the waveform viewer shows transient; tick the AC analysis, untick the transient analysis and run to plot the AC rows
       ase: no curve for 'trv' (vt(lp)): Cannot plot vt(): the waveform viewer shows AC; tick the transient analysis and run to plot the transient rows

   (a typed file; a Direct Plot or a Plot Difference with the transient alone ticked; the other
   way round.) Each cure followed: the row is plotted again, and what it then shows is the
   file's own column of ITS analysis, held against a Python read of the file
   (`tests/headless/raw_points.py`), as is what the Direct Plot's own net and a row that names
   no analysis show. Nothing is taken from a row that names no analysis (`lp`) or from a
   waveform plotted by hand. The row leaves BEFORE the plot's undo point is taken: `u` right
   after the Direct Plot takes the plot's net out and nothing more, and says nothing.
3. **The line names no door.** It read `ase: no curve after the reload for …`; it now reads
   `ase: no curve for …` at the reload too, so that it is true at a Direct Plot, at a typed file
   and at a `u` of the viewer (where another item of this round asks the same rule).
4. **A Direct Plot and a Plot Difference say it when the read brought other data in view**
   (`wviewer::read_other`): they read the result at every press, and a second Direct Plot on the
   result already shown says nothing more; the cell keeps `no curve`.
5. **Ctrl-R with the file gone**:

       wviewer: nothing to reload: tbrw_ase.raw is no longer in /…/p7; the viewer shows what it showed

   (the folder is written whole). The waveforms stay. `wviewer::reload_gone` finds the file the
   reload would have read among the places `wviewer::reload_source` asks.
6. **Ctrl-R on a file that ends early**: the file is read as before, and one more line says

       wviewer: tbrw_ase.raw ends early: its file holds fewer points than its header counts, and the curves end where the file does

   `wviewer::raw_short` reads the headers alone and steps over each binary block by the size its
   header gives (variables times points times 8 bytes, 16 for a complex block); a block whose end
   lies beyond the file's end is the answer.

**Where the lines are read.** In the Command window (`xschem CIW`); at 1366x768 it lies under the
other windows and comes to the front with Alt+F5 (pointer over the main window). The Value cell
is in the ASE-L window's Outputs pane.

**Where the round was joined: a fifth door, the plot of the session's rows under Append** (and
New SubWin, New Win), where it reads another analysis than the one in view (receipt
`doc/claude/left_1915_batch/receipts/R10-JOIN-JP.md`). The waveforms of an earlier plot stay
there and follow the data: a ticked transient row `vt(lp)` stood, after a plot of the AC
analysis under Append, over the AC magnitude under its own name, beside its Value cell `no
curve` and the plot's line `ase: cannot auto-plot 'trv' (vt(lp)): Cannot plot vt(): …`. Its
waveform now leaves the tab shown, by the reload's own rule, before the plot's undo point
(`ase::ui::plot_rows_out`, asked by `ase::ui::auto_plot` once its load has read). No second
line: the plot's own line has named the row with its cure. Rows V2086-6 of
`test_wave_undo_row_rule_2086` (both ways; what the appended row shows is held against the
file's bytes), GX9 of `test_wave_grid` (the fold before the waveforms leave).

## Limits

- The fourth door, the plot button with no row ticked, takes nothing out: every waveform of
  ASE-L's rows has left the viewer there already, and a waveform plotted by hand names no
  analysis.
- **A file typed AGAIN says its lines again**, where a second Direct Plot on the result in view
  says nothing: the bar reads the file at every Return.
- **An expression is never computed again at a file typed in the bar**, also where the typed
  file holds its nets: older, not changed; it is said (above), and Ctrl-R computes it.
- **`u` and a row taken out at a door.** The row leaves before the plot's undo point, so the
  FIRST `u` after a Direct Plot or a Plot Difference takes the plot's waveform out and nothing
  more, and says nothing. A LATER `u` can go back to a step from BEFORE the door that holds the
  row (any edit of the user's on the plot before the door: a waveform added by hand, an earlier
  Direct Plot, a typed axis): the first `u` after a typed file, the second after a Direct Plot
  or a Plot Difference. Since the round was joined, issue 2086 asks the reload's rule after
  every `u` and Shift-u: the row is not drawn from the result in view, its cell reads `no
  curve`, and its line is said once, at that press (rows V2086-5 of
  `test_wave_undo_row_rule_2086`; this issue alone drew it there under its own name, with no
  line). The undo list restores strips, not the result in view (issue 2021's limit).
- Which of the two cures the line ends with is asked as the plot asks it
  (`ase::ui::plot_targets`): by whether the analysis in view is the session's own. With a result
  of the SAME analysis as the session's own chosen in Results > `Select…`, the line ends with the
  plot's cure, as the plot's own line does there.
- A row that is one signal keeps its figure in its Value cell (issue 2021's limit: the cell is
  changed only where the Value is `wave`): after a typed file that lacks the net `minus` the
  line names the row and its cell still reads `910.1m` (seen in card L3).
- The plot button WITH ticked rows says its own lines, as before; a waveform plotted by hand that
  has no curve is not said there.
- `ends early` is said at Ctrl-R and File > `Reload` only, not at the other loads, and only for
  binary blocks: a block of text (`Values:`) and a block written `unpadded` (vectors of their own
  lengths) are not sized. A file whose header of the analysis in
  view is itself cut off is refused as before (`could not reload …: nothing was read …`).
- What the engine holds for a file that ends early (measured: 300 points promised, the file cut
  in point 95): all 300 points, the last whole one repeated, its X included, so each curve ends
  where the file does. Not changed.
- With a saved result SELECTED and its FILE removed (measured), the line names that file and the
  saved result's folder: `… tbrw_ase.raw is no longer in /…/saved/rw/tbrw/tranres; …`. With the
  saved result's whole FOLDER moved or deleted, Ctrl-R reads the last run and says `reloaded` of
  that alone (older, the same before this round: the session no longer knows the selection).
  A folder of the file's name in the file's place is said as `no longer in`.
- **A row whose waveform is on a tab that is NOT in front is not taken out**, at these doors
  and at Ctrl-R (the rule of issue 2021 looks at the tab shown): back on its tab the row is
  drawn from the result read, under its own name, its cell `wave`, and no line named it. The
  same at Ctrl-R before this round. Open 6. The lines for rows with NO DATA look at every tab
  (measured with a second tab in front: a row whose waveform is on the first tab is said, and
  a waveform plotted by hand on the second).
- A second ASE-L session window on the same bench has its own Waveforms window and its own cells:
  a door in one says nothing in the other (measured: its cell stays `wave`).
- The line is said again by every Ctrl-R (as before) and by every press of the plot button with no
  row ticked.

## Open (the user's to decide)

1. **The line's words at the reload**: `ase: no curve for …` (built, one sentence true at every
   door) or `after the reload` kept at the reload and other words elsewhere.
2. **A row of another analysis at a typed file, a Direct Plot and a Plot Difference** is
   taken out and said, as Ctrl-R does (built; the card's words are "say"). The other option:
   it stays drawn from the result read and only a line is said.
3. **A second Direct Plot on the same result** says nothing more (built), where a second Ctrl-R
   says the line again.
4. **`ends early` at the other loads** (a run's plot, a typed file, a Direct Plot): not built.
5. **The cure at the end of the line** follows the state (built): the cure of Results > Select
   where a result is chosen there, the plot's own where the session's ticks brought the analysis
   in view and none is chosen; at Ctrl-R too.
6. **A row on a tab that is not in front** (Limits; the receipt's card Open P-o1): coming back
   to a tab, take out and say the rows of another analysis than the result in view, by the rule
   of Ctrl-R (recommended: small); or each tab keeps the result it was drawn from (a feature of
   its own); or leave. Not built.
7. **A plot under Append (New SubWin, New Win) that reads another analysis takes the waveform
   of a ticked row of the analysis of before out** (built at the join, to confirm). The other
   option: it stays drawn from the result read, beside the plot's line and the cell `no curve`.
