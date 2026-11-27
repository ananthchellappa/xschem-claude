# 1781 — after `u` or `U` in the Waveform Viewer an automatic axis is held at the numbers it showed

**STAMP:** `v1 claim=fixed tree=b047b77b3 stamped=2026-11-27 fix=taken open=1 by=driver-1780`

Found on 2026-11-26 by the review of issue 1780 (its finding B6) and recorded there under
"Known, and left". The user ruled on 2026-11-27, on the card of that finding: "File it as
its own issue and fix it". Fixed the same day. One question is open, under "Open".
The review of issue 1780's rulings, made the same day, found one fault the fix brought
(Shared X, repaired: "The fix") and three more cases of the open question, which are
listed with it.

## What the user sees

In the Waveform Viewer, press `u` and then `U` (undo, redo: a strip added and taken back,
a Direct Plot taken back and put back). The picture does not change. Then run the bench
again and press Ctrl-R, or Alt-Shift-P.

- **Before the fix** every strip was held at the X and Y numbers it showed when the key
  was pressed. Ctrl-R read the new run into the old windows, and Alt-Shift-P drew the new
  run beside the old one in the old window: a run of another amplitude lay partly or
  wholly outside the strip, and a longer sweep was cut off at the old end, until `f`.
  Without `u` and `U` the same strips were fitted to the new run.
- **Now** an axis that was automatic before `u` or `U` is automatic after it, so the next
  Ctrl-R or Alt-Shift-P fits it as if the two keys had not been pressed. An axis the user
  moved (a zoom on the strip, a range set in Graph > Axes) comes back as moved and stays
  where it was put.

Which key had it: `U` always, and a `u` that brought back a step a `U` had pushed (`u`,
`U`, `u`). A first `u` did not: it puts back what the command stored, and the commands
that add something (a new strip, a paste, a Direct Plot, Alt-Shift-P) store no range. X
had it as Y did. Under Shared X the same fold also wrote the first strip's X window over
the range every other strip stored, so turning Shared X off after `u` and `U` had nothing
left to show.

## The cause

`wviewer::history_step`, the shared body of undo and redo, pushes the state on screen onto
the opposite stack before it puts a step back. It folded the screen into the model first
with `wviewer::capture_live_graph_state` in its full form, which writes the X and Y window
of every strip's rect into the model. A rect always answers numbers, and in the model an
axis is automatic only while its two ends are blank. So the step pushed on the opposite
stack held numbers on both axes of every strip, and when that step came back
(`wviewer::state_apply`) every axis was a stored range: a load fits only an automatic
axis.

## The fix

All in `src/wave_viewer.tcl`.

- **`wviewer::history_step`** folds with `wviewer::capture_live_view_state`: the bold
  trace, the selection and the markers go into the model, and no range does. The step it
  pushes on the opposite stack is the model, the target and, as a third element, the
  step's own view (`wviewer::step_view`).
- **`wviewer::step_view`** (new, pure) says per strip what the strip shows that its model
  does not say: nothing for a strip no axis of which the engine moved since it was last
  fitted or set; else both axis windows as the rect holds them and what each axis was
  last fitted to, so that the moved axis still counts as moved when the step comes back
  and the other does not. The tracked dataset is left out: it numbers the data loaded
  when it was read.
- **`wviewer::step_keep`** (new, pure) makes the rebuild's keep for a step that holds its
  own view. With one entry per strip no axis is taken from the screen: a strip the step
  names shows the step's windows, and every other axis is the model's or, when the model
  leaves it automatic, the fit. Only the tracked dataset still comes from the screen.
- **`wviewer::state_apply`** reads the third element and rebuilds through
  `wviewer::step_keep`. A step a command pushed (`wviewer::push_undo`) has no third
  element and goes as it always did: an axis it leaves automatic keeps what the strip
  shows.

What does not change: the X and Y every strip shows right after `u` and right after `U`,
a zoomed strip that `u` takes out and `U` brings back included.

Since the review of issue 1780's rulings (2026-11-27, its finding H5) that sentence
holds under Shared X too. As first fixed it did not: with Shared X on, a first strip
zoomed on the strip and the other strips storing a range of their own, the strips no
longer showed one X window after `u` and then `U`, where `U` used to bring them back to
it. The step's own view names an X only for a strip whose X the engine moved, and a
window that Shared X handed to the other strips is not "moved", so those strips were
rebuilt from their model. **`wviewer::state_apply`** now hands the first strip's X of
each subwindow to its other strips when Shared X is on, as the toggle does
(`wviewer::sharedx_keep`), after `u` as after `U`. The model is not written: each
strip's stored X is still its own when Shared X is turned off. Row RY11.

## Rows

`tests/headless/test_wave_undo_view_1781.tcl`, registered in `hcases` and `dcases`. How
many checks each arm runs is the suite's own `RESULT:` line. Every display row presses the
real keys on the viewer canvas and reads the X and Y windows off the strips' rects.

| band | what it holds |
|---|---|
| RP1 | (both arms) what a step of the history holds of the view (`wviewer::step_view`) |
| RP2 | (both arms) the rebuild's keep for a step that holds its own view (`wviewer::step_keep`) |
| RP3 | (both arms) a contract the fix leans on, green before it too: the steps pinned as the model keep what a step holds after its strips (`wviewer::hist_pin_stack`) |
| RY0 | the control, no undo: another run and Ctrl-R fit Y |
| RY1 | the sequence of issue 1780's ruling: a run, a Direct Plot that leaves the waveforms on the earlier run, `u`, `U`, another run, Ctrl-R |
| RY2 | a new strip, `u`, `U`, another run, Alt-Shift-P, beside the same with no `u` and `U` |
| RY3 | a new strip, `u`, `U`, `u`, another run, Ctrl-R |
| RY4 | X: a new strip, `u`, `U`, a longer sweep, Ctrl-R, beside the same with no `u` and `U` |
| RY5 | a Y zoomed on the strip comes back as zoomed and stays at Ctrl-R, and the strip nobody moved is fitted |
| RY6 | the same for a Y range set through Graph > Axes |
| RY7 | X zoomed alone: `u` and `U` leave both windows, and Ctrl-R fits Y over the zoomed X, beside the same with no `u` and `U` |
| RY8 | a strip that `u` takes out and `U` brings back, its Y zoomed before `u`, comes back zoomed |
| RY9 | a zoom made between `u` and `U`: `U` shows the strip as it was at `u`, and the `u` after it brings the zoom back |
| RY10 | Shared X: the X range each strip stores is still its own after `u` and `U` |
| RY11 | (added by the repair of finding H5, 2026-11-27) Shared X: the X window each strip SHOWS is still the first strip's after `u` and after `U`, where the first strip was zoomed on the strip and the others store a range of their own; turning Shared X off then shows each strip's own X again |

The builder's report (2026-11-27): without the fix the rows RP1, RP2, RY1 to RY7, RY9 and
RY10 are red; RY0 (the control), RY8 and RP3 are green without it, as are the fixture
checks and the twins with no undo. Breaks made in memory: a step that holds no view
turns RY8 and RY9 red; a keep that takes the screen's axes, RY9; no record of what an
axis was last fitted to, RY5, RY7 and RY9; only the moved axis stored, RY7; the full fold
put back, RY1 to RY7, RY9 and RY10. No existing row had to change.

The report of the repairer of H5 (2026-11-27): RY11 is red on the code before the
repair, and red again with the hand-over of the first strip's X taken out in memory.

## Known, and left

- **A zoom made between `u` and `U` goes at `U`**, as before the fix: `U` shows the strip
  as it was when `u` was pressed, and the `u` after it brings the zoom back (row RY9).
- A strip nobody moved is fitted at `U`, where it was put back from numbers before. On the
  same data that is the same picture. After a load between `u` and `U` it is fitted to the
  new data, where it showed the old window before.
- The view a step holds is matched to its strips by their order, not by their traces. A
  step whose strip count does not match its view goes the way a command's step goes.

## Open

1. **Should the other gestures that store an axis as numbers leave it automatic too?**
   The fix is for undo and redo, which is what the ruling names. The same picture is
   still there with no undo at all: `f` (View > Fit) reads the fit into the model, a strip
   or trace move, a split and a delete take the full fold, a marker gesture freezes every
   window, and the viewer's own wheel zoom and pan store the windows of the subwindow.
   After any of those a later load (Ctrl-R, a finished run's plot, Alt-Shift-P) does not
   fit those strips either. Measured before the fix was built (2026-11-27): `f` alone, or
   one strip reorder, then another run and Ctrl-R, left the Y at the earlier run's window.
   Row `GX3` of `tests/headless/test_wave_grid.tcl` fences today's behaviour for the moves,
   the split and the deletes (they "still take the full capture"), so a yes changes that
   row. The other way has a cost too: a strip the user fitted with `f` on purpose would be
   fitted again by the next run. It is the area of issue 1733's rule (an axis the user
   moved is kept, an axis nobody moved is fitted), and the question is whether `f` and a
   move count as "the user moved it".

   Since the review of issue 1780's rulings (2026-11-27) the question has more cases,
   each with the same cause (an automatic axis stored as numbers by something other
   than a zoom the user made) and each the same before the fix:

   - **Delete a trace, move a strip, split a strip or delete the empty strips, then
     `u`** (that review's finding R3). The paragraph above names these edits; the
     review measured what follows for the user. OUT and IN plotted from one run, both Y
     automatic; IN deleted; `u` brings it back; another run of three times the
     amplitude; Ctrl-R or Alt-Shift-P: every strip of the tab stays at the first run's
     Y window with the new run off the top, also after `u`, `U`, `u`, and also with no
     `u` at all. So the sentence of this issue, "after `u` or `U` an axis that was
     automatic is automatic", does not hold when the edit that `u` takes back is one of
     these: the edit stores the numbers itself, before its undo point
     (`wviewer::delete_items`, `wviewer::move_strip`, `wviewer::split_strip`,
     `wviewer::delete_empty_strips`, each through `wviewer::capture_live_graph_state`).
     Rows RY1 to RY11 undo a new strip or a Direct Plot, never one of these.
   - **A strip in a tab that is not shown** (findings V4 and W9). A tab is put back
     with the X and Y windows its strips had when it was left
     (`wviewer::tab_view_read`, `wviewer::tab_view_apply`), as numbers. A strip there
     whose waveforms moved to a new run while the tab was hidden (a finished run, or
     Ctrl-R or Alt-Shift-P pressed in the other tab) comes back in the Y window of the
     run it no longer shows, and a later Ctrl-R or Alt-Shift-P does not fit it either.
   - **A step that comes back after its data moved** (finding W9, second half). A
     Direct Plot that leaves the waveforms on an earlier run, `u`, Ctrl-R, `U`: the
     step's strips are redrawn on the result in view in the Y windows of the run they
     showed when the step was pushed (`wviewer::state_apply` with the step's own view).

   A yes to the question would cover all of them: the edits fold only the axes
   somebody moved, as `wviewer::history_step` does since this fix, a tab carries only
   the axes somebody moved, and a step drops its Y for a strip whose waveforms no
   longer show the data the step was pushed on.

## Not checked

- The user's own screen and keyboard: every run was on a hidden display under openbox.
- A window with two tabs: no row of this suite presses `u` and `U` in a second tab.
- The Windows build.
