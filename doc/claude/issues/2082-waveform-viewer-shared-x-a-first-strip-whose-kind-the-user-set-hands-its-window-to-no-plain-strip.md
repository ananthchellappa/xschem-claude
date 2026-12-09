# 2082 — Waveform Viewer: Shared X Axis on, the user's own strip first with a range typed over an earlier analysis: every strip of the subwindow was empty

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=2`

Item V of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on 2026-12-08
(`shared-x-axis-with-a-stale-typed-range-on-your-first-strip-empties-every-strip`, option `hold`:
"Under Shared X a strip of another kind than the first strip's is not given the first strip's
window when you set that kind"; first written down in issue 2027, Limits and Open 2). Receipt:
`doc/claude/left_1915_batch/receipts/R10-V-fix.md`.

## What a user did and saw

Graph > `Shared X Axis` is on. The first strip of the subwindow is one whose X kind the user set
(the axis menu's `Log X` over a transient), and it holds an X range typed there, `1n .. 10n`: it
reads `X -9 .. -8`. An AC result is brought into view (Results > `Select…`, Ctrl-R on the
waveforms). Every strip of the subwindow read `-9 .. -8` over the sweep, a strip made afterwards
too, and every strip was empty; nothing said why. `f` in the viewer brought the waves back and
took the typed range off.

**Why.** Under Shared X every strip is drawn with the X window of the first strip of its
subwindow (`wviewer::shared_graphs`; the toggle and `u`/`U` hand it on through
`wviewer::sharedx_keep`). A strip whose kind the user set is the one strip the follow at a load
leaves alone (`wviewer::strips_follow`): it keeps its kind and its window, here one typed in
seconds. The strips beside it follow the AC result and take an automatic X in the model, and
Shared X handed them the first strip's window again.

## What it does now

**A first strip whose X kind the user set hands its window to no strip whose kind the user did
not set.** Such a strip shows its own window: the whole range where it stores none. In the
card's steps the two strips that follow read `X 0 .. 6` with their curves, and a trace on a new
strip comes up on `0 .. 6` too; the user's own strip keeps its kind and `-9 .. -8` (it shows
nothing over the other analysis until its range is changed, as before: issue 1987, Limits).

- **A range typed or zoomed under Shared X still moves every strip of the subwindow**, the
  user's own included: those gestures write the window into each strip
  (`wviewer::axes_write`, `wviewer::apply_range`, `wviewer::zoom_wins_shared`). `u` takes it
  back, `U` gives it again.
- **A strip whose kind the user set too** still takes the first strip's window, in its own unit.
- **Where the first strip's kind is nobody's, nothing changed**: every strip takes its window,
  the user's own strip too (the user's strip last: all strips show the sweep, as before).
- Shared X switched off and on again changes nothing in that picture.
- **`u` and `U`**: a step taken before the load brings the user's strip back with its window;
  at no press is a strip nobody set handed it (the rule reads the strip's kind, which the step
  holds).

The code: `wviewer::shared_graphs` and `wviewer::sharedx_keep` (one condition each).

## Rows

`tests/headless/test_wave_sharedx_user_strip_2082.tcl` (in both lists of
`tests/run_regression.tcl`): V2082-1 and V2082-2 on both arms (the two pure rules), V2082-3 to
V2082-9 with a display: the card's steps, a new strip, a range typed under Shared X with `u` and
`U`, the user's strip last, nobody's kind, off and on, the way back; what the rule does on a
fresh window in either kind, as made and in a viewer state read back (V2082-7); two tabs
(V2082-8); and the card's road with one edit before the Ctrl-R, then `u`, `u`, `U`, `U`: no
strip nobody set is ever on the user's strip's window (V2082-9). One row of another suite
stated the old rule and is turned: MX11 of `test_wave_axes_dialog_1927` (the receipt has its
old and new claim; the unit rule it was written for is kept by a second check).

## Limits

- **On a fresh window too.** The rule reads the strip's kind, not the age of its window: a
  strip stores no word of which analysis its window was set over. So also over ONE analysis:
  the first strip on a `Log X` you chose, with a range typed or zoomed on it, and Graph >
  `Shared X Axis` switched on: the strips whose kind nobody set are NOT given that range and
  show their own, the whole run where they store none (before this issue they showed your
  range). The mirror over an AC result (`Linear X` and `100 .. 10k` on the first strip): the
  logarithmic strips show the whole sweep. The next X gesture under Shared X (a zoom, a range
  typed in Graph > `Axes...`) moves all strips together again.
- **A viewer state saved before this change** that holds such a first strip under Shared X
  draws differently when it is loaded now: the strips nobody set are fitted where they shared
  your range.
- **The order of two clicks decides.** With Shared X ticked FIRST, the axis menu's `Log X` and
  Graph > `Axes...` set the kind and the range of EVERY strip of the subwindow: every strip is
  then your own, all of them keep the range, and over another analysis all of them show
  nothing until it is changed (press `f`), as before. With the kind chosen on the first strip
  alone and Shared X ticked afterwards, only that strip is yours and the rule above holds.
- With your strip first, the way back to the analysis its range was typed over leaves the other
  strips on the whole range: they are not handed the window.
- A rule that tells a stale window from a fresh one is not built: it needs a mark on the
  strip, the same mark on every step of the undo history and the analysis in the mark; with
  the mark on the strips on screen alone, `u` put every strip on the stale window (measured;
  the receipt has the record).

## Open

**Choices of this issue, for the user to confirm:**

1. **The rule holds on a fresh window and in a state saved before** (the first two Limits;
   one row of the suite of issue 1927 moved with it). The other choice, larger: only a window
   left from another analysis is withheld (a word in the strip for the analysis its range was
   set over, carried through the undo history and through saved states); your range would then
   be shared on a fresh window as before, and again when its own analysis is back.
2. **Nothing is said** when the user's own first strip shows nothing over the other analysis;
   the Command window names a picked net whose strip shows a window the result does not reach
   (issue 1780), and a strip of yours after a run (`... has no data in the window shown, press
   f in the viewer to fit.`), not after a reload.
