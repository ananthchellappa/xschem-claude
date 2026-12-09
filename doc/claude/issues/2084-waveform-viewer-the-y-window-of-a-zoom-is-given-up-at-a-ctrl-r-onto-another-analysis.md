# 2084 — Waveform Viewer: a Y zoom made over one analysis was kept at Ctrl-R onto another, and the curves lay outside the strip

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=2`

Item V of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on 2026-12-08
(`y-zoom-is-kept-at-ctrl-r-onto-another-analysis-and-the-curves-lie-outside-the-strip`, option
`fit`: "At a Ctrl-R onto ANOTHER analysis the Y window of a zoom is given up, as its X is. The
strip shows the curves of the result in view; a zoom stays where the result in view is of the
same analysis."; the rehearsal of the ninth round's look cards, finding F3). Receipt:
`doc/claude/left_1915_batch/receipts/R10-V-fix.md`.

## What a user did and saw

Two strips over an AC result and a zoom by a right-button drag on the top strip (`X 3.373 ..
6.912`, `Y 25.2 .. 80.27`). Then Results > `Select…` of a saved transient and Ctrl-R on the
waveforms. The X of the zoom was dropped (both strips showed the whole transient), the Y window
of the zoom was kept on the top strip, over two signals that lie at 0.9 V: the strip was empty,
and nothing said so.

**Why.** The box zoom lives on the strip on screen, not in the model. The load of Ctrl-R carried
it across its rebuild (the traces were the same traces; the X window was then dropped where it
did not overlap the new sweep, the Y was not), and the follow that gives the strips the axis of
the analysis in view (`wviewer::run_follow`) carried the Y it found on screen once more: only a
strip that had STORED an X window got its Y fitted.

## What it does now

**A strip that follows another analysis takes no Y from the screen and gives up a Y window it
stored without anybody typing it**: it is fitted to the curves of the result in view. In the
card's steps the top strip reads the Y of the transient's curves, the picture of a reload with
no zoom before it.

- **A Y range typed in Graph > `Axes...` stays** over the other analysis (issue 1971's rule: a
  typed range is the user's), and it COMES BACK where a box zoom was made over it afterwards:
  the zoom's Y is given up, the strip shows the typed range again.
- **The same analysis**: Ctrl-R on a result of the analysis in view moves no strip, and the
  zoom stays, X and Y.
- **A strip whose X kind the user set** does not follow and keeps its windows, X and Y, as
  before.
- The rule is the follow's own, so it holds at every door of the follow: Ctrl-R, a file typed
  in the viewer's bar, the load of a Direct Plot and of a Plot Difference, the plot button with
  nothing ticked, and a run's plot for the strips it did not fill.

The code: `wviewer::strips_follow` (a stored Y nobody typed goes with the X) and
`wviewer::run_follow` (no Y is carried from the screen onto a strip that follows, whether or
not it stores one).

## Rows

`tests/headless/test_wave_y_zoom_at_follow_2084.tcl` (in both lists of
`tests/run_regression.tcl`): V2084-1 on both arms (the pure rule), V2084-2 to V2084-6 with a
display (the card's steps with a real right-button box and a real Ctrl-R, Ctrl-R once more, the
same analysis, a typed Y, a stored window, the user's own strip, a typed Y under a box). One row of another suite said
"its Y stays" of a strip that follows and was turned: FO1 of
`test_wave_axis_undo_and_follow_1971` (it now states both: a stored Y goes, a typed Y stays).

## Limits

- **Two analyses of one X kind** (AC and noise; a transient and a DC sweep): no strip follows at
  a Ctrl-R from one onto the other, so a zoom stays, X and Y, as before.
- A cursor placed with `a` before the Ctrl-R keeps its number (a frequency over a time axis) and
  is out of view; not changed.
- The reload's line still counts the traces that show the result again; it does not say that a
  typed Y range leaves a curve outside its strip (a typed range of 20 to 90 over a transient at
  0.9 V is an empty strip until it is changed, or `f` is pressed).

## Open

**Choices of this issue, for the user to confirm:**

1. **At every door of the follow, a run's plot included** (the last point of "What it does
   now"; row FO1 moved with it). The alternative: only at the loads (Ctrl-R and the other doors
   that read a result), and a strip a run's plot does not fill keeps a stored Y.
2. **A typed Y stays** over the other analysis (the card measured a zoom only).
