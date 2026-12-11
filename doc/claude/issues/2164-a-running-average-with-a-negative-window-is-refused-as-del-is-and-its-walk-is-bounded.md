# 2164 — A running average with a negative window is refused as `del()` is, and its walk is bounded

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-10 fix=taken open=1`

Item A of the twelfth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page
(`a-running-average-with-a-negative-window-gives-a-figure-that-is-no-average-with-no-word`,
option `refuse`; the user, 2026-12-10: "just go with your recommendation for all"). The look
that measured it: `/home/analog/gbs15/driver/look11_N.md`, card 2. The older record of the same
fault is issue 1629 (its items 1 and 2 are answered here). Receipt:
`doc/claude/left_1915_batch/receipts/R12-A-fix.md`.
The round's second reading (`/home/analog/gbs15/driver/verify12_A1.md`, F3 and F6) measured
a window of 0, a window that is not a number and a sheet's graph; items 4 and 5, the first
Limits line and Open 1 below are written from it (2026-12-11; no code changed for them).

## What a user did and saw

A row or a Calculator text with a running average over a NEGATIVE window, `v(lp) -2e-4 ravg()`:
a curve that is no average (measured by the look on `tests/headless/data/calc_fixture.raw`:
-16.19 at the last point, where the average over 0.2 ms is 0.996), with no word. On the way the
engine read one element past an array (seen under a memory checker); the program did not end.

Why: the arm `RAVG` of `plot_raw_custom_data()` (`src/save.c`) walks its window's start forward
while the distance to the point is larger than the window. With a negative window that test
holds past the point itself; the walk ran to one past the last point and the figure was the
running integral divided by the window.

## What it does now

1. **A negative window is refused as `del()` refuses a negative delay** (issue 0325): the text
   is not evaluated. A row or a new vector with a negative window reads 0 at every point; the
   Calculator's `Eval` answers `= 0  (at the last point)` and says nothing more, as it does for
   `del()`. A vector that was
   there before is left as it was. No sentence: that option of the card was not chosen.
2. **The walk is bounded** at the last point, as `del()`'s is. For a window above 0 the walk
   stops at the point itself, so no figure of a running average that was right has moved: the
   suite compares every point with a second computation for four windows.
3. A window that is a signal is refused at the first point where it is negative.
4. **A window that is not a number** is refused the same way, at the one door that can hand
   one on, the engine's own (`xschem raw add n {v(out) nan ravg()}`): 0 at every point, as
   `del()`; it was not a number at every point. The Calculator and a row never hand such a
   window on: their check refuses `nan` there as an unknown token, before and after.
5. **On a sheet's graph** (a `node=` text with a negative window) no curve is drawn and
   nothing is said, as for `del()` with a negative delay and as for an unknown name; a curve
   of the wrong figure was drawn. In a row, a new vector and a trace of the Waveforms window
   the curve lies on 0 (the second reading measured both: its probe `p3.tcl`, rows `G2`).

## Limits

- **A window of 0 is left as it was.** Where the user reads it, it says a sentence: `Eval`
  and a row say `Evaluate: the result is not a finite number (-nan).`, a measurement says
  `Value: the expression has no finite value at X 2e-3.` At `xschem raw add` and on a plotted
  curve it is not a number at every point: no curve, nothing said. Open 1.
- A window that is a signal and turns negative part way leaves the points before it written
  and the rest at 0, as `del()` does for a delay that turns negative part way.
- The viewer's check of a text passes a negative window, as it passes a negative `del()`
  delay: the check looks at tokens, the window is a value.
- The memory checker's leg is row DN11 of `test_del_negative_arg` (its child now holds a
  negative `ravg()`); it runs where `valgrind` is installed and is a `note:` line elsewhere.
- Issue 1629's item 3 (the other arms of the engine that look backwards, each against its own
  array) is not looked at here.

## Open (the user's to decide)

1. **A window of 0.** Today, and as built: the Calculator, a row and a measurement say a
   sentence (Limits); a script's new vector and a plotted curve are not a number at every
   point. Options: `leave` (as built, and what the second reading recommends: it fails safe
   where the user reads it); refuse it as a negative window is refused (0 at every point: that
   would trade the sentence for a silent 0); read it as the signal itself (the limit of a
   shrinking window).
