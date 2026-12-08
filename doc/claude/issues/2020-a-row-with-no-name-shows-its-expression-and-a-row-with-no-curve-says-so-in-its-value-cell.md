# 2020 — An output row with no name shows its expression in the legend, and a ticked row with no curve says so in its Value cell

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=4`

Item P of the ninth round of the batch `doc/claude/left_1915_batch/`: two cards of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`rows-with-no-name-read-expr1-in-the-legend`, option `expr`; issue 1986, Open 7; and
`row-with-no-curve-says-so-only-in-the-command-window`, option `cell`; issue 1986, Limits and
Open 1). The receipt is `doc/claude/left_1915_batch/receipts/R9-P-fix.md`; the probes, logs and
pictures are in `/home/analog/gbs15/R9/P/`.

## What a user did and saw

On the bench `test_ac` with the state `ngspice_state1`:

- **The legend.** Two output rows with no name, `db(vf(out))` and
  `phaseDegUnwrapped(vf(out))`, ticked for the plot: in the Waveforms window they were `expr1`
  and `expr2`. The two strips of that Bode plot were titled so, and nothing said which was the
  gain and which the phase.
- **The Value cell.** The state as saved ticks the operating point, the AC analysis and the
  transient, and the row `phout`, which is `ph(out)`, for the plot. After Simulation >
  `Netlist and Run` the viewer shows the transient, which holds no phase: `phout` has no curve.
  The line that says so (`ase: cannot auto-plot 'phout' (ph(out)): Cannot plot ph(): the
  waveform viewer shows transient; untick the transient analysis and press ~ to plot the AC
  rows`) is in the Command window, which is under the other windows after a run. Where the user
  looks, the row's Value cell read `wave` beside its ticked Plot box.

## What it does now

Measured in the user's form at 1920x1080 and at 1366x768 with the real simulator
(`/home/analog/gbs15/R9/P/reh/logs/p1_1920.txt`, `p1_1366.txt`; the pictures
`reh/shots/p1_1920_s4.png`, `p1_1366_s6.png`).

1. **A row with no name is shown in the legend under its expression.** The strips of the Bode
   plot read `db(vf(out))` and `phaseDegUnwrapped(vf(out))`, in single-plot and in multi-plot
   mode. The expression is shown as it was typed. **A name is cut only where it would run into its
   neighbour or off the viewer's edge**: the legend's line gives each waveform of a strip an
   equal share of the strip's width; a name is measured in the legend's own font, and one
   that fits its share is whole. A longer one is cut in its MIDDLE with three dots, to the
   longest form that fits, so that two long rows that differ at their end still differ. **A
   cut name keeps three characters of its head and three of its tail at least.** The room follows the viewer:
   a resize cuts again, and in multi-plot mode, one name a strip, a name is whole. The whole
   name is on the readout bar and in the trace's menu. Measured on the suite's fixture (band
   LG11: four and five names at 683 pixels, the viewer as it opens at 1366x768, and at 1110
   pixels: every name drawn is narrower than its share in the legend's font, and
   `db(vf(lp))`, which fits, is whole). In the user's form at 1366x768 with five rows on the
   strip the legend reads `out`, `minus`, `db(vf(out))`, `vf(out...inus)`, `v(out)`, each
   apart from the next and none cut at the viewer's edge
   (`/home/analog/gbs15/R9/P/reh/shots/p3_1366_s4.png`); with four, the row of issue 2019
   reads `vf(o...nus) |a|-|b|`. A row
   whose name cannot name a vector (a name with a blank or a sign in it, `gain dB`), which was
   `expr<N>` too, is shown under that name. A row with a plain name and a row that is one
   signal are named as before.
2. **The viewer's own sentences use that name**: a waveform that cannot be computed on the
   result in view is `wviewer: trace 'db(vf(out))' is empty: ...` where it was `trace 'expr1'`.
3. **The Value cell of a ticked row that the last plot gave no curve reads `no curve`.** After
   the run above, `phout` reads `no curve`; the rows that are drawn read as before, and the
   line in the Command window is said as before. The same for every row the plot refuses for
   the analysis in view (a `vf()` row under a transient, a `vt()` row under an AC view), and for
   a row the viewer itself refuses.
4. **It reads `wave` again at the plot that draws the row.** The cure the line names was
   followed: the transient unticked (the cell still reads `no curve`: the viewer still shows
   the transient), then `~`: the row is drawn and its cell reads `wave`.
5. **The viewer's reload brings the cells along** (issue 2021): after Ctrl-R onto a result
   that cannot draw a row, the row reads `no curve`; after a reload that draws it, `wave`.
6. The row's Value itself is still `wave`: the sort by the Value header, the plot's own rules
   and everything that reads the session's results see what they saw. The status word and the
   line over the status bar are not touched. A row whose Plot box is not ticked reads `wave`.

## Limits

- **The words are short because the cell is narrow.** The Value column is 121 pixels wide in
  the session window as it opens in the user's form, at both screen sizes, and a cell cuts
  what does not fit: `no curve` is 73 pixels wide in the pane's font there; the card's whole
  phrase, "no curve in this view", is more than twice that and would be cut after "no curve
  in". The Value column widens with the window.
- **The cell says what the LAST plot did.** A row left out by a plot goes on reading
  `no curve` until a plot draws it, also after the analysis that was in the way is unticked;
  and a row reads `wave` until a plot has been asked to draw it. Rows that were not drawn for
  another reason (the Auto Plot option off, an operating point alone, a campaign's point) read
  `wave`.
- **An expression with a quote, a semicolon or a backslash in it** (`db(vf("in+"))`) keeps the
  viewer's own name, `expr<N>`: a strip's text cannot carry such a name. Give the row a name.
- **A layout made before this change** (a viewer state saved earlier, a plot still on screen)
  goes on reading `expr1` until the next plot of the session's rows, which shows the
  expression.
- **Only the name of an expression row is cut.** A plain signal is drawn under its own name
  (a long net name of a block three levels down), which the viewer does not shorten: it still
  runs over its neighbour, as before this change.
- **A name is measured with Tk's font of the engine's family and the strip's text size**
  (`cairo_font_name`, `textpx`), once, and the measure is kept. The engine draws a name some
  four per cent wider than that measure: the room is taken six per cent smaller, with a gap
  of 0.6 of the text's height to the next name, and a name that does not fit is cut to the
  number of characters its own width says fit, less two. So a cut can come a character or two
  sooner than the last pixel allows; with the bold legend a name can still touch the next.
- With very many names on a strip a cut name keeps nine characters (three of its head, three
  dots, three of its tail), and those can collide.
- Where the name of a row of issue 2019 has too little room beside its mark, the mark is not
  drawn in the legend (it is in the row's Value cell and in the Command window's line).
- Two rows with no name and one same expression read the same in the legend.
- A waveform plotted from the Calculator window or by the viewer's own Add Trace is named as
  before; only the session's rows are named by this change.
- Not driven: a block one level down; a second session window (each session has its own
  record of its last plot: a row of the session that has not plotted reads `wave`).

## Open (the user's to decide)

1. **The words of the cell.** `no curve`, which fits the column. A longer phrase needs a wider
   column or a second line.
2. **How a cut name looks** (`vf(ou...inus)`: head, three dots, tail), and the row that keeps
   `expr<N>` for a quote in its expression (Limits).
3. **The cell follows the last plot, not the boxes** (Limits, second point): after the
   transient is unticked the cell says `no curve` until `~` is pressed. The alternative, a cell
   that follows the ticked analyses, would say `wave` over a viewer that still shows no curve.
4. **The lines of the Command window** are as they were: their colour, and one line a row for
   rows of another analysis (the card's other options, not chosen).
