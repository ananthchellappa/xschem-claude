# 2137 — After a plot that found no row ticked, the Value cells do not read `wave` beside a Waveforms window with nothing in it

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=2`

Item P of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the evening of 2026-12-09
(`after-the-plot-button-with-no-row-ticked-the-cells-read-wave-beside-an-empty-strip`, option
`cells`; issue 2064, beside it). Receipt: `doc/claude/left_1915_batch/receipts/R11-P-fix.md`;
probes and logs in `/home/analog/gbs15/R11/P/`.

## What a user did and saw

A run plotted two rows whose Value is `wave`. The `Plot` box of every row was then unticked and
the plot button pressed. The Command window said

    ase: no waveform output has Plot ticked

and the Waveforms window was left with one empty strip (under the destination `Replace` ASE-L's
waveforms leave it). The Value cells of the rows went on reading `wave` beside that empty strip.
The same after a finished run's own plot with no row ticked. Measured on the code before this
change with suite `test_plot_no_row_cells_2137` on the Tcl of before (rows C2137-1, C2137-5 and
C2137-7 red there, both arms); the card's steps were run in the user's form,
off screen at 1366x768, on the tree of before the round and on this one (the receipt's rehearsal).

## What it does now

1. **After such a plot the cell of a row whose Value is `wave` reads `no curve`**, the words issue
   2020 gave a ticked row with no curve. No new word. The row's Value itself is still `wave`: the
   sort by the Value header, the plot's own rules and everything that reads the session's results
   see what they saw.
2. **It holds while both are true**: the session's last plot found no row to draw, and the
   session's Waveforms window is up with no waveform in any of its tabs. The second half is asked
   of the viewer each time the cells are filled (`ase::ui::nowave_is`).
3. **It ends at the next plot that draws a row**: the row ticked again is drawn and reads `wave`,
   and a row still unticked reads `wave` as a row whose `Plot` box is not ticked always did.
4. **`u` in the Waveforms window brings the waveforms back, and the cells read `wave` beside
   them**; `U` pressed right after it takes the waveforms away again and the cells read `no curve`
   (row C2137-5). The cells are filled again after each of the two keys
   (`wviewer::history_step` asks `ase::ui::nowave_follow`). Not so when the Waveforms window was
   resized between the two keys: the first line of the Limits.
5. A finished run's plot with no row ticked leaves the same empty strip, and the same cells.
6. **A waveform that comes in by hand ends it at once.** When a waveform comes into that empty viewer by hand (a
   Direct Plot, the Signal Browser, Add Trace, a paste, a state read back), or the Waveforms
   window is closed, the mark of the plot with no row is dropped and the cells are filled again
   at that moment: they read `wave`, as before this issue, and go on reading it whatever comes
   next (rows C2137-8, each cell read with no fill of the pane in between). One call where every
   change of a tab's waveforms goes through (`wviewer::regenerate` asks `ase::ui::nowave_seen`),
   and one where a Waveforms window is forgotten (`wviewer::forget`).

Where it is read: the Value column of the Outputs pane of the ASE-L session window.

## Limits

- **`u`, a resize of the Waveforms window, then Shift-u: the cells read `wave` beside the empty
  viewer.** By hand: untick every `Plot` box and press the plot button (the cells read
  `no curve`); press `u` in the Waveforms window (the waveforms are back, the cells read `wave`);
  drag a border of the Waveforms window; press Shift-u. The viewer is empty again and the cells
  go on reading `wave`. The strips were rebuilt while the waveforms were back, and that ends the
  mark of the plot with no row exactly as a waveform put in by hand does (item 6). The plot button
  pressed again brings `no curve` back. Pinned as measured by row C2137-9.
- **A hand action that puts no waveform in keeps `no curve`.** By hand: after the plot with no row,
  View > Clear All in the Waveforms window, which is still empty: the cells go on reading
  `no curve` (row C2137-9; a strip added by hand: row C2137-8).
- **The rule is about a viewer with NOTHING in it.** A waveform plotted by hand (a Direct Plot, the
  Signal Browser, Add Trace) that stays in the viewer keeps the cells on `wave`, though none of the
  rows has a curve there (row C2137-6). Open 1.
- **Under `Append`, `New SubWin` and `New Win`** the plot button with no row ticked takes nothing
  out: the earlier waveforms stay, and the cells read `wave` beside them (row C2137-3).
- **With no Waveforms window up** the press opens none, and the cells read `wave` as before: there
  is no empty strip beside them (row C2137-4).
- **A viewer emptied BY HAND reads `wave`**, as before this issue. After an ordinary plot, Clear
  All (or the waveforms deleted one by one) leaves `wave` beside an empty viewer; and after the
  plot with no row, a waveform plotted by hand and then cleared leaves `wave` too (row C2137-8).
  The card's door is the plot that found no row.
- **A Waveforms window closed after the plot with no row and opened again** shows one empty strip
  and the cells read `wave`: the mark went with the window (row C2137-8).
- An empty viewer that is only looked at keeps `no curve`: a zoom, a strip added by hand.
- A row that is one signal and holds a figure keeps its figure (issue 2021's limit): only a cell
  that reads `wave` changes.
- A second ASE-L session window on the same bench has its own Waveforms window and its own cells:
  a plot in one changes nothing in the other.
- The two smaller things of the same card stay as they were measured (the user's answer: "(b) and
  (c) stay lines in the issue's limits"): **(b)** with two ASE-L session windows on one bench that
  both hold a row of the same name, the line of a door in the second reads the same in the one
  Command window: it names no session; **(c)** with a FOLDER of the result file's name in the
  file's place, Ctrl-R says `… is no longer in …`.
- The empty strip the plot leaves keeps the X window and the X kind it had (the card's
  `X 0 .. 10e-6`, logarithmic, over the transient): not changed.
- Nothing of it is saved: a session opened again, or a state loaded, reads `wave` until a plot.

## Open (the user's to decide)

1. **A viewer that holds only waveforms plotted by hand** after the plot with no row: the cells
   read `wave` (built: the card's words, "when nothing is in the viewer"). The other reading: the
   cells read `no curve` whenever none of ASE-L's own waveforms is in the viewer.
2. **A row still unticked after the next plot** reads `wave` again, though it has no curve in the
   viewer (built: issue 2020's rule for a row whose `Plot` box is not ticked). The other option:
   an unticked `wave` row reads `no curve` whenever its waveform is not in the viewer.
