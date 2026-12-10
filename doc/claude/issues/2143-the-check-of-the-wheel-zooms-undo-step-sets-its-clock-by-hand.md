# 2143 — The check of the Waveform Viewer's wheel zoom sets its clock by hand: a notch alone is an undo step, a notch within half a second of another is not

**STAMP:** `v1 claim=fixed tree=de3d4feaf stamped=2026-12-10 fix=taken open=0`

Item R of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the evening of 2026-12-09
(`a-check-of-the-waveform-viewers-wheel-zoom-passes-only-on-a-quiet-machine`, option `fix`: "The
row sets the clock by hand and says what the viewer does"; the port of the tenth round, finding
P1 of `/home/analog/gbs15/driver/port10.md`). A suite only; no product code. Receipt:
`doc/claude/left_1915_batch/receipts/R11-R-fix.md`.

## What was seen

Row CV5 of `tests/headless/test_wave_axis_zoom.tcl` said a wheel zoom takes no undo step in the
viewer. Since issue 1917 a wheel notch does take one, unless it follows the notch before it
within half a second (`wviewer::zoom_burst`, `zoom_gap`): then it joins that notch's step. The
row passed only because its notch joined the notch of the row before it. On a loaded machine the
two came more than half a second apart, a step was taken and the row was red, with no fault in
the viewer: seen once in a copy of another tree at a load of 10 to 12, green twice alone after.

## What it does now

The row is replaced by rows that set the clock of a burst by hand (`wviewer::zoom_clock`, as the
suites of issues 1917 and 1922 do) and give the viewer's own clock back after them:

- `CV5a R2143`: a notch alone, the clock an hour after every notch before it, takes one step.
- `CV5b R2143`: a notch 499 ms after another takes no new step, and it did zoom.
- `CV5c R2143`: a notch 500 ms after that one is alone again: one more step.
- `CV5d R2143`: the viewer's own clock is back for the rows below.

No row waits, and none rests on the pace of the machine.

## Limits

- The rows hold the half second by its two edges (499 ms joins, 500 ms does not): a change of
  `zoom_gap` turns them red, on purpose.

## Open

Nothing.
