# 2144 — The code of the ninth round's mark for a difference of magnitudes that nothing reaches is taken out

**STAMP:** `v1 claim=fixed tree=fe261bc8a stamped=2026-12-10 fix=taken open=1`

Item S of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the evening of 2026-12-09
(`leftover-code-of-the-ninth-rounds-mark-for-a-difference-of-magnitudes`, option `item`; the open
card O-JP3 of the tenth round's join of the Waveform Viewer's items). Receipt:
`doc/claude/left_1915_batch/receipts/R11-S-fix.md`; probes and logs in `/home/analog/gbs15/R11/S/`.

## What a user did and saw

Nothing: this is code, not a behaviour. Issue 2019 wrote `|a|-|b|` after a row that adds or
subtracts two AC signals (in its Value cell, after its name in the legend, and in one line of the
Command window at a plot), because such a row then held the difference of the two magnitudes.
Since issue 2043 the row holds the difference of the signals themselves and the mark is never
shown. Its code stayed: a proc that answered the mark's word and always answered none, the
branches of the Value cell and of the legend's name that asked it, a proc that made the Command
window's lines with its call at the plot, and a branch of the legend's cut for a name that ends
in a mark.

## What it does now

Four of the five pieces are gone from `src/ase_window.tcl`; nothing on screen changes.

1. The proc that answered the mark's word is removed, with the comment block above it.
2. `ase::ui::value_cell` no longer asks for a word after `wave` or after a measurement's figure:
   a cell reads `no curve`, or the row's Value as it is formatted. The line that read the row's
   expression served only the mark and went with it.
3. `ase::ui::plot_legend_name` is `{}` for a row whose name can name a vector, else the row's
   name, else its expression: what it answered before, with no word after it.
4. The proc that made the Command window's lines about magnitudes is removed, and its call at
   the end of `ase::ui::auto_plot` with the two lines that collected the rows drawn for it.

The rows of the ninth round's suite `test_ac_sum_of_magnitudes_2019` that asked the removed procs
now ask the places a user looks: SM1 and SM2 the legend's name of a row with the text (the text
alone), the last row of SM8 what the Command window is told at a plot with the row that adds and
subtracts (no line about magnitudes). Band S2144 of that suite holds that the two procs are not
defined and that no file of `src/` names them. One proof of the Tip of the day question
`ase-out-ac-difference-is-of-signals` asked the removed proc; it now asks the legend's name of the
row with no name.

## Limits

- **The fifth piece stays: the legend's cut keeps a last word that is a mark in bars whole**
  (`wviewer::name_cut`). It is still reached. A state saved before issue 2043 stores the name
  with the mark (`vf(lp)-vf(sq) |a|-|b|`) beside the arithmetic of the magnitudes; when such a
  state is restored, a waveform whose row is found gets the row's text of now and the name
  without the mark (`ase::ui::viewer_rehand`), and a waveform whose row is gone, or is refused
  now, is restored as stored, mark and all. On a legend too narrow for that name the cut keeps
  the mark whole, or drops it where the name before it would have fewer than nine characters.
  There the curve IS the difference of the two magnitudes, so the mark is true. Any name of the
  user's own whose last word begins with a bar is cut by the same rule. Row S2144-4 holds the
  road; a row of `test_row_legend_and_value_cell_2020` holds the cut itself. Open 1.
- `ase::ui::viewer_rehand_graphs` still takes a stored mark off a name before it looks for the
  row: that is the restore of an older state (issue 2043), not the mark's code, and is untouched.
- A row typed in postfix (`vf(a) vf(b) -`) is still the difference of the magnitudes and was
  never marked: unchanged.

## Open (the user's to decide)

1. **The mark in bars in the legend's cut.** The card named five pieces "reached by nothing";
   this one is reached by a name an older state stored on a waveform whose row is gone, and by
   any name whose last word begins with a bar. Left in place, so that nothing on screen changes.
   Options: (a) leave it (as built: an old state's stale waveform keeps its true mark readable on
   a narrow legend); (b) take it out as well: such a name is then cut in its middle like every
   other name, the mark may be cut through, the readout bar still shows the name whole; one row
   of `test_row_legend_and_value_cell_2020` and row S2144-4 turn with it.
