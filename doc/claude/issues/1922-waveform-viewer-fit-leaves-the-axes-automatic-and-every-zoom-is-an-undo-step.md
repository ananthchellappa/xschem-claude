# 1922 — Waveform Viewer: View > Fit leaves the axes automatic, and every zoom is an undo step

**STAMP:** `v1 claim=fixed tree=63d9e547f stamped=2026-12-05 fix=taken open=3`

Two rulings of the user of 2026-12-05 on issue 1917 (its Open 5 and Open 2 as they stood
when the page of the repair batch was answered), built in the batch
`doc/claude/left_1915_batch/` as stage G. Both belong to item 11 of issue 1915 and to
what the crews of stage B found beside it. The engine (`src/callback.c`, `src/draw.c`) is
not touched: a graph embedded in a schematic does what it did.

## Ruling 1: "Repair: after Fit the axes are automatic"

Before: View > Fit and the `f` key (`wviewer::fit`) ran the engine's fit on the rects and
read it back into the model, four numbers for every strip it fitted. After Fit no axis of
the subwindow was automatic. Measured on the committed clone before the change, two
automatic strips on a result with signals from 1 to 2: after Fit the model read `0 1 1 2`
on both; the next run, signals twice as high (2 to 4), was shown in `0 1 1 2` on both
strips, two empty plots, where a viewer nobody had fitted showed `0 1 2 4`; a run with a
sweep twice as long stayed on X `0 1`.

Built, in `src/wave_viewer.tcl`: `wviewer::fit` still lets the engine fit the rects
(`fullxzoom`, `fullyzoom`) and then makes the four range ends of every fitted strip blank
in the model. A blank end is an automatic axis; `wviewer::regenerate` fits it by the same
two engine calls, so the picture after Fit is the one a rebuild gives, and the next run is
fitted by itself. A range the user had set on a fitted strip is replaced, which is what
Fit is for. `wviewer::drawn_refresh` is still called for the fitted strips: the fit is
what a later zoom is measured against.

The other doors that fit were swept: `fullxzoom` and `fullyzoom` are written by
`wviewer::regenerate` (which writes no number into the model) and by `wviewer::fit`, and
by nothing else in the viewer. There is no fit of one strip.

## Ruling 2: "Every zoom: also the box, a drag on the axis numbers, and Fit"

Before: the wheel zooms, the zoom keys and View > Zoom In / Zoom Out were steps of the
viewer's undo (`wviewer::zoom_step`, issue 1917). The right-button box, the drags over
the axis numbers and Fit were not. Measured on the committed clone, with one plot made
before the zoom: after a box, after a left-button drag over the X numbers, after a
right-button drag over the Y numbers and after Fit the undo depth had not moved, no line
was written, and `u` took the plot away and left the zoom standing.

Built, in `src/wave_viewer.tcl`:

- **The engine's zooms.** The box in the plot, the right-button drag over the Y numbers
  and the left-button drag over the X or Y numbers (issue 0190) are made by
  `waves_callback()`, which commits each on the release of its button.
  `wviewer::btn3_filter` takes the view on screen (`wviewer::view_take`) right before it
  hands the engine a right-button release, and `wviewer::strip_drag_release` before a
  left-button release when the engine says an axis drag is armed
  (`wviewer::axis_grabbed`). After the release both ask `wviewer::zoom_note`.
- `wviewer::zoom_note` compares the view before with the view now
  (`wviewer::zoom_moved`, pure). When a window moved it takes the undo point
  `wviewer::zoom_step` takes (the model with no range folded in, and beside it the
  windows the engine alone knew before the gesture, `wviewer::step_view`), ends a burst of
  wheel steps, and writes the line. When no window moved it does nothing: a click, a box
  given up with Escape, a release where the press was.
- **The line** is `wviewer::zoom_to <token> <windows>`: the windows the zoom ended on, for
  the strips and the axes it changed, as the rects read after it, for example
  `{0 {x1 0.2498 x2 0.4573} 1 {x1 0.2498 x2 0.4573 y1 1.2499 y2 1.7932}}`.
  `wviewer::zoom_to` is the new command that replays it. It writes those windows onto
  the rects as the engine wrote them (the model is not touched, so the axes count as
  moved by the engine, as after the gesture), and takes the same point through
  `wviewer::zoom_note`. Windows that are not whole for the strips on screen
  (`wviewer::zoom_wins_ok`: a strip the viewer does not have, one end of an axis, an end
  that is no finite number, two ends that are the same number) are refused before
  anything is written.
- **One line for one step.** The engine already logged a line of its own for the drag
  over the axis numbers (`xschem graph_axis_zoom <strip> x|y <lo> <hi>`, from
  `graph_axis_zoom()` in `src/draw.c`; decision D-37 of
  `doc/claude/specs/waveform_viewer_modes.md`). With that line and the viewer's both in
  the log, a replay zoomed by the engine's line with no undo point, and
  `wviewer::zoom_to` after it found the windows there and took none either: the replay
  was one undo step short (measured: depth `2 1` against the session's `3 1`). For a drag
  the viewer makes a step of, `wviewer::strip_drag_release` now hands the engine the
  release inside `wviewer::unlogged`, and the session's log holds the viewer's line
  alone. `graph_axis_zoom()` is not changed; a graph embedded in a schematic logs its
  verb line as before. The box and the right-button drag over the Y numbers were never
  logged by the engine.
- **Fit** takes the same point before it fits and writes the line `wviewer::fit <token>`.
  A Fit that moved no window and made no range of the model automatic is no step and no
  line; the point is given back with the redo side as it was. So is the point of a Fit
  the write bracket refused (`wviewer::with_edit`, when the viewer's context cannot be
  had: an error, as before).
- One drag is one step. Pans are not steps (the user's choice).
- `u` after one of these steps puts back an automatic axis as automatic, a stored range
  as stored and an earlier box as that box; `U` gives the zoom again.

The quiz question `wv-zoom-undo` (it said the box and Fit are not steps) is corrected, a
question `wv-fit-auto` is added, and the spec
(`doc/claude/specs/waveform_viewer.md`, the paragraphs after "A zoom step is an undo
step") says which zooms are steps and what Fit leaves in the model.

## Rows

`tests/headless/test_wave_fit_zoom_undo_1922.tcl`, in both lists of
`tests/run_regression.tcl`, before `headless/test_no_untitled_litter`. No row waits: the
clock of a burst is the suite's own and every "next run" is a result file written again
with a time of its own.

- FP1 to FP7, both arms: `wviewer::zoom_moved` (what counts as moved, numbers compared as
  numbers, both ends of an axis) and `wviewer::zoom_wins_ok`.
- FD1 to FD9, both arms, callees replaced by recorders: the point and what it holds, the
  line, a gesture that moved nothing, the redo side, a burst ended, a snapshot that
  throws, `wviewer::zoom_to` refusing windows that are not whole with nothing written to
  the canvas (FD8), replaying whole ones (FD8b) and windows shown already (FD8c).
- FF0 to FF11, display arm: Fit over an X range of the viewer's own zoom and a Y range
  set by hand (the model after it, the windows); the next run with signals twice as high,
  half as high, and a sweep twice as long; the `f` key; a wheel step and a box straight
  after Fit, each followed by a rebuild that carries the view; a session saved after Fit,
  closed, restored, and the next run in the restored window.
- FU0 to FU26, display arm: each of the three engine zooms and Fit as one step and one
  line, `u` (the zoom goes, the plot before it stays, the axes are automatic again, the
  next run is fitted), `U`; Fit over a range set by hand and `u`; Fit that only makes a
  range automatic; what is no step (a Fit that changes nothing, a Fit the write bracket
  refused, a right click, a box let go where it began, a box given up with Escape, a
  click on the X numbers, the two wheel pans, and `u` after the pans taking back the plot
  before them); a wheel step, a box inside its burst, a wheel step, an axis drag and Fit walked
  back and forward one at a time; `u`, `u`, `U` and a new box; a box inside an earlier
  box.
- FL1 to FL7, display arm: the lines of a session (a box, an X drag, `u`, a Y drag, Fit,
  `u`, a wheel step, a box) run again from the same start end on the same windows, model
  and undo depth, and two `u` after the replay show what two `u` after the session show;
  `wviewer::zoom_to` typed. FL8 and FL9 read the session's own log FILE (what the engine
  writes to it is in no other place): after a drag over the X numbers, a box, a drag over
  the Y numbers, Fit and `u` it holds one line per step and none of the engine's, and
  every line it gained, run again, ends on the same windows, model and undo depth. They
  need an action log: `tests/run_regression.tcl` starts its display cases with one;
  `run_suites.sh` does with `--logdir`, and without it the two rows print one `skip:`
  line.
- FS0 to FS3, display arm: two subwindows. A box in the second moves that subwindow's
  strip alone and its line names that strip alone; a box in the first and a Fit with the
  second as the target; three `u` and three `U` walk the steps one at a time.

Three rows of older suites asserted what the rulings change, and were brought along.
Row GV17 of `tests/headless/test_wave_grid.tcl` asked that the model holds the fit after
View > Fit: it now asks that the model holds no range (its other leg, a zoom made after
Fit survives the grid toggle, is unchanged). Row G16 of
`tests/headless/test_wave_viewer.tcl` asked for "model x1 read back from the rect": it
now asks for a blank X. Row AX8 of `tests/headless/test_wave_axis_zoom.tcl` asked that a
drag over the axis numbers leaves the undo depth alone (its decision D-15, "a zoom is
view state"): it now asks for one point.

## Limits

- A typed `wviewer::zoom_to` is not checked against the data: a window outside the wave
  is shown as asked.
- The step is told by the windows the rects read. A gesture of the engine that changes
  something else on a rect and no window is no step.
- `u` after a pan that follows a zoom takes back the zoom, and the pan's window with it:
  pans are not steps (the user's choice).
- A saved session holds what the model holds: after Fit no range, after a box or an axis
  drag nothing of that zoom (as before; the engine's zoom was never saved).
- The rows drive synthetic events on a private display.

## Open

1. **The words of the log line and of the command** are the user's to confirm:
   `wviewer::zoom_to <token> {<strip> {x1 <v> x2 <v> y1 <v> y2 <v>} ...}`.
2. **What makes a Fit a step.** Built: a window moved, or a range of the model became
   automatic. A Fit over a range set by hand that already is the whole wave moves nothing
   on screen and is a step (`u` brings the fixed range back).
3. **A window with an infinite end, written to a graph's rect, stalls the redraw**
   (found by taking the check out of `wviewer::zoom_to`; measured: `xschem setprop -fast
   rect 2 0 x2 inf` on a viewer's strip, then `xschem redraw`, does not come back). The
   engine's own gestures never write one, and `wviewer::zoom_to` refuses such windows;
   the engine is not changed here. Any other command that hands a rect a range from
   outside is a door to it.
