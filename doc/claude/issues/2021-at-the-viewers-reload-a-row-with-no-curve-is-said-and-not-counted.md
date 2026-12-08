# 2021 — At the viewer's reload (Ctrl-R) a row that the result cannot draw is said, and is not counted; the plot button refuses it for the result in view

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=6`

Item P of the ninth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`phase-rows-name-stays-in-the-legend-with-no-curve-after-ctrl-r-onto-a-saved-transient`,
option `repair`; found while the look steps of the eighth round were rehearsed). The receipt is
`doc/claude/left_1915_batch/receipts/R9-P-fix.md`; the probes, logs and pictures are in
`/home/analog/gbs15/R9/P/`.

## What a user did and saw

On the bench `test_ac` with the state `ngspice_state1`: a run with the transient in view,
Results > `Save…` as `tranres`; the transient unticked, Simulation > `Netlist and Run` (the
viewer shows `out`, `minus` and the phase row `phout`); Results > `Select…`, `tranres`,
`Select`; pointer on the waveforms, Ctrl-R.

The viewer went to the saved transient and drew two curves. The legend still read `out`,
`minus`, `phout`, with no third curve: a transient holds no phase. The Command window said
`wviewer: reloaded tranres (tran) (3 traces kept on an earlier run show it again)`: three,
where two were drawn. The Value cell of `phout` read `wave`. Nothing said that the row had no
curve; at a run's own plot the same row is refused with a sentence.

## What it does now

Measured in the user's form at 1920x1080 and at 1366x768 with the real simulator
(`/home/analog/gbs15/R9/P/reh/logs/p1_1920.txt`, `p1_1366.txt`, steps 6 and 7; the picture
`reh/shots/p1_1366_s6.png`).

1. **The count is of the traces that are drawn.** The same steps now say:

   ```
   wviewer: reloaded tranres (tran) (2 traces kept on an earlier run show it again)
   ```

2. **The row is said**, once per reload, named as a run's own plot names a row, with the
   sentence that plot refuses it with and what brings the curve back at this door:

   ```
   ase: no curve after the reload for 'phout' (ph(out)): Cannot plot ph(): the waveform viewer shows transient; it draws again when the viewer shows an AC analysis: Results > Select of a result that holds one, then Ctrl-R
   ```

   The cure was followed as written, right after: Results > `Select…` of the last run's AC row,
   Ctrl-R: the phase is drawn again on its strip, in `deg`, and no line is said.
3. **The row's Value cell reads `no curve`** after that reload (issue 2020), and `wave` again
   after the reload that draws it.
4. **No flood.** Rows with one same sentence share one line, which names the first four and
   counts the rest (`... and 3 more ticked rows: ...`).
5. **An expression row** (`db(vf(out))`) that the transient cannot compute was already said by
   the load itself (`wviewer: trace 'db(vf(out))' is empty: it was computed on the AC analysis
   and the viewer now shows the transient analysis of ...; it draws again when the viewer shows
   the AC analysis`, now with the row's expression where it said `expr1`: issue 2020). No
   second line is said of it; it is not counted either, and its Value cell reads `no curve`.
6. **A signal plotted by hand** that the reloaded result does not hold gets one line of the
   viewer's own, for all such signals together:

   ```
   wviewer: trace 'ph(div)' has no curve: tbrw_ase.raw (tran) holds no such signal; it draws again when the viewer shows a result that holds it
   ```

7. **The other way round** (a transient in view, a saved AC result selected, Ctrl-R) says
   nothing new: every waveform has data. A phase row that the transient's plot had left out is
   not added by a reload, and its Value cell goes on reading `no curve`.
8. The reload takes no undo step, as before; the status word and the line over the status bar
   are not touched.
9. **The plot button after Results > `Select…`** is the other door onto a selected result, and
   it had the same row with no curve, said worse. With the saved transient selected, `~` handed
   the phase row to the viewer, which answered `ase: cannot auto-plot 'ph(out)': unknown token
   'ph(out)' (not an operator/function, number or raw variable)`; an AC row (`vf(out)`) was
   drawn from the transient's column of that name, without a word; and a transient row was
   refused for the AC analysis that was not in view. The rows are now refused for the analysis
   the plot reads, with the plot's own sentence and the cure of this door (measured on the
   suite's fixture, band RN13):

   ```
   ase: cannot auto-plot 'phlp' (ph(lp)): Cannot plot ph(): the waveform viewer shows transient; select a result that holds an AC analysis in Results > Select and press ~ to plot the AC rows
   ```

   The cure was followed: Results > `Select…` of the AC result, `~`: the AC rows are drawn. A
   finished run's own plot, and the plot button with nothing selected, are as they were.
10. **A row that names another analysis than the one now in view is not drawn from it.** A
    row `vf(lp)` drawn from an AC run hands the viewer the signal's own name; brought to a
    transient by Ctrl-R, that waveform was drawn from the transient's signal, under the AC
    row's name, and counted (and a transient row `vt(lp)` the other way round read the AC
    magnitude). A run's own plot refuses such a row. The reload now takes the row's waveform
    out of the viewer, as that plot leaves it out, does not count it, says it, and its Value
    cell reads `no curve` (measured on the suite's fixture, bands RN14 and RN15):

    ```
    ase: no curve after the reload for 'acv' (vf(lp)): Cannot plot vf(): the waveform viewer shows transient; select a result that holds an AC analysis in Results > Select and press ~ to plot the AC rows
    ```

    What plots it again is the plot button, because a reload adds no waveform; the cure was
    followed. In the user's form on `test_ac`, with a row `vf(out)` added
    (`/home/analog/gbs15/R9/P/reh/logs/p2_1920.txt`, `p2_1366.txt`, steps 6, 7 and 7a): after
    Ctrl-R onto `tranres` the row's waveform is out of the viewer, its cell reads `no curve`
    and the line names `'vf(out)'`; Ctrl-R back onto the AC result does not bring it back (its
    cell goes on reading `no curve`); the plot button does, and the cell reads `wave`. A signal that names no analysis (`lp`, `out`) follows the result in view, as
    before. **Whatever brought the waveforms into the viewer**: a plot of this session, a
    state read back by Session > `Load State` or at the session window's opening, a state
    saved before ASE-L marked its own waveforms. A waveform is its row's by the text it draws
    AND the name it is shown under, asked of the viewer as it stands: `vf(lp)` and `vt(lp)`
    hand the viewer one same text, and a row the plot had left out is not taken for the other
    row's waveform. A waveform the user plotted by hand is no row's: it stays and follows the
    result in view (bands RN16 and RN17: after Load State, and after the same state with the
    marks taken off its waveforms).

**Over a noise result too** (the join with issue 2024, which brings a noise result in view on
its logarithmic X). A phase row (`ph(lp)`) names no analysis and reads the AC analysis by what
it is; `ase::ui::plot_row_refusal` refused it over a transient and a DC sweep only, so with a
noise result selected the plot button handed it to the viewer, and the line (issue 2023's)
said that `ph(lp)` is a value a script of a bench computed, to be written as the row's
formula. It is now a row written for the AC analysis there as well:

    ase: cannot auto-plot 'phlp' (ph(lp)): Cannot plot ph(): the waveform viewer shows noise; select a result that holds an AC analysis in Results > Select and press ~ to plot the AC rows

and at Ctrl-R onto the noise result `ase: no curve after the reload for 'phlp' (ph(lp)):
Cannot plot ph(): the waveform viewer shows noise; it draws again when the viewer shows an AC
analysis: Results > Select of a result that holds one, then Ctrl-R`; the phase's strip stays,
on the logarithmic X of the noise sweep (band RN19).

## Limits

- **The name stays in the legend**, on its strip, with no curve under it (the phase's own strip
  is then empty: issue 2022). It is what the next reload onto an AC result draws again. `u` in
  the viewer takes the name and its strip off and leaves the transient in view (the viewer
  goes back to the plot before), and `U` brings them back, as before.
- **The reload (Ctrl-R, File > `Reload`) and the plot button say it.** The other doors that
  bring the waveforms to another result (the plot button with no row ticked, a file typed in
  the viewer's own bar, a Direct Plot, a Plot Difference) say what they said before.
- A reload that changes nothing says the line again: every reload says what it found, as
  every plot says its lines.
- **A signal row never reads `no curve`.** A row that is one signal (`out`) has a one-point
  figure for its Value, not `wave`, and the cell is changed only where the Value is `wave`:
  when the result in view does not hold the signal, the line is in the Command window only
  and the cell keeps its figure.
- **A phase row and a row of another analysis are treated differently at the reload.** The
  phase has no data in a transient: its name stays in the legend for the reload that draws it
  again. A row `vf(lp)` would be DRAWN from the transient: it is taken out, and the plot
  button brings it back. Open 1.
- After a row is taken out its strip keeps the Y window that was fitted with it.
- **`u` after such a reload can show the row's curve again, drawn from the wrong result.**
  The steps: an AC plot with a row `acv` = `vf(lp)`; an undo step of the viewer after it (a
  Y window typed on the strip); Results > `Select…` of the saved transient; Ctrl-R (`acv` is
  taken out, with its line); ONE `u`: the strips of the step before are back, `acv` among
  them, drawn from the transient under the row's name, while its Value cell reads
  `no curve`. A Ctrl-R after it takes it out again, with its line. The undo list restores
  the strips, not the result, and is not asked the reload's question. Before this round the
  same curve was drawn at Ctrl-R itself and after `u` alike. With no undo step between the
  plot and the reload, `u` goes back to the plot before the AC plot and no wrong curve is
  shown. Open 6.
- Only the strips of the tab shown are looked at.
- **Two rows with no name that hand the viewer one same text** (`vf(lp)` and `vt(lp)`, both
  ticked, neither named) share one waveform: it stays where the analysis in view can draw one
  of them, and the other reads `no curve`, with no line of its own.
- **A row with no name in a state saved before ASE-L marked its waveforms**: its waveform
  carries neither the mark nor a row's name, is taken for one the user plotted by hand, and
  follows the result in view: after Ctrl-R onto a transient a row `vf(sq)` of such a state is
  drawn from the transient under the signal's own name, `v(sq)`, is counted, and the row's
  Value cell reads `wave`. The next plot of the session's rows marks it. A named row's
  waveform is known by the name.
- **The Value cells do not follow `u`.** They say what the last plot or reload did; after `u`
  or `U` in the viewer a cell can read `no curve` beside a curve that is drawn again, or
  `wave` beside none, until the next plot or reload.
- **What the user set on a strip with the mouse stays at a Ctrl-R that takes a waveform out**
  (band RN20): the selected waveform, carried over the gap the waveform left, and on the same
  analysis the X window zoomed to. A strip that lost a waveform keeps only the axes the user
  moved; the other is fitted again, as at every rebuild that changes a strip's waveforms.
  Onto another analysis the X window is the new analysis's, as at every reload. Not driven:
  markers on such a strip, a Y window the user dragged.
- The line is in the Command window, in the colour of the plot's own lines.
- Two rows that hand the viewer one same signal are both named when that signal has no data.
- Not driven: a second session window on the bench (each session has its own viewer and its
  own record); a campaign under way (the reload is refused while a run is live, as before).

## Open (the user's to decide)

1. **The name in the legend.** Built: it stays, and is said. The alternative: the reload
   takes a waveform with no data out of the viewer, as a run's own plot leaves the row out;
   Ctrl-R onto an AC result would then not bring it back, the plot button would.
2. **The other doors** of the same load (Limits, second point): say the same there?
3. **The line's place and colour**: the Command window, as the plot's lines (the card
   `row-with-no-curve-says-so-only-in-the-command-window` chose the Value cell, which is built).
4. **The viewer's own line** for a signal plotted by hand (point 6) is new and was not on the
   card: it is the same name-with-no-curve, for a waveform that is no row of the session.
5. **The plot button after Results > `Select…`** (point 9) was not on the card either: it is
   the door the same row comes through when the plot button is pressed instead of Ctrl-R. What
   changes for a designer: an AC row is no longer drawn from a selected transient, and a
   transient row is now drawn from it.
6. **`u` after a reload that took a row out** (Limits): should the viewer's `u` leave the
   rows of another analysis out too, as the reload does? Then `u` shows the step before less
   those rows, with their line; today it shows the step as it was, and the row's curve comes
   from the result in view until the next Ctrl-R. Not built.
