# 1922 — Waveform Viewer: View > Fit leaves the axes automatic, and every zoom is an undo step

**STAMP:** `v1 claim=fixed tree=63d9e547f stamped=2026-12-06 fix=taken open=4`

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

## The close pass (2026-12-06)

The verifier of stage G (`doc/claude/left_1915_batch/receipts/G-verify.md`) found four
holes of the same family and five things to note. Cured in `src/wave_viewer.tcl`, the
engine's redraw untouched (`receipts/G2-fix.md`):

- **A value that is not a finite number reaches no graph through the viewer's doors.**
  `wviewer::zoom_to` took `1e400` and xschem never came back: its check looked for the
  letters inf and nan, and Tcl reads `1e400` as a number (infinity). Graph > Axes... with
  X max `inf`, and `wviewer::apply_range` with `1e400`, never came back either, on the
  build before this issue as well. `{x1 0x0 x2 0x1}` was refused only after the text
  stood on the rect. Now `wviewer::finite_num` is the one check (one finite decimal
  number and nothing else: no `inf`, no overflow, no hex, binary or octal spelling, no
  whole number with a leading zero, no blanks), asked BEFORE anything is written by
  `wviewer::zoom_to` (`wviewer::zoom_wins_why`), by the OK of the Axes dialog
  (`wviewer::axes_ok`; the dialog has no Apply button) and by `wviewer::apply_range`. The
  dialog stays up and says which field is wrong and what to type.
- **A zoom that would end on a window of no width is taken back.** Five small boxes
  inside each other ended on a rect that read `x1 0.25296327 x2 0.25296327` (a rect keeps
  eight figures). The viewer made a step of it and logged a line its own
  `wviewer::zoom_to` refused, so the replayed session was one undo step short.
  `wviewer::zoom_note` now puts the windows the gesture moved back as they were before
  it (`wviewer::zoom_wins_flat`): no step, no line, the window the user had, and one
  sentence that says why the box did nothing. Record and replay agree.
- **`wviewer::zoom_to` says why it refuses**, where a typed command's answer is read
  (`wviewer::echo`, the CIW pane), with nothing written and no step: the token of a
  window that is not open, a strip that is gone, one end of an axis, a word that is no
  axis end, text where a number belongs, two equal ends, a view that cannot be read.
- **Two ends typed the larger first are put in order and taken**
  (`wviewer::zoom_wins_order`), as a box drawn from right to left is; no message.
  Decided by the driver on the user's standing word.
- **Windows that are shown already are not written**, however the numbers are spelled
  (`wviewer::zoom_wins_shown`).
- **A tab that was not on screen when a run arrived is fitted too.** A tab took back all
  four ends of every strip as it was left (`wviewer::tab_view_read`,
  `wviewer::tab_view_apply`), so after Fit on a tab, a switch to another tab and a run
  twice as high, the tab came back on `0 1 1 2`. `wviewer::tab_freeze` now keeps only
  what a rebuild in the tab on screen would carry (`wviewer::tab_view_moved`): a strip
  nobody moved takes nothing back, so an automatic axis is fitted to the data there is
  now and a range the user set stays; Y moved and X not keeps Y; X moved keeps both.
  Decided by the driver on the user's standing word ("after Fit the axes are
  automatic"). (Replaced the same day by the repairs after the review pass, below:
  the proc is gone and a tab that comes back is rebuilt as the tab on screen is.)
- **The `wviewer::unlogged` bracket of `wviewer::zoom_to` is gone.** It guarded nothing:
  the engine logs no line for a setprop (measured by the verifier; row FL12 reads the
  log file).
- **Rows for guards no row held**: the fold of the live view state in
  `wviewer::zoom_note` and in `wviewer::fit` (FU27, FU28), the redraw and the readout
  refresh of `wviewer::zoom_to` (FD8g), `wviewer::axis_grabbed` in
  `wviewer::strip_drag_release` (FU29).

## Repairs after the review pass (2026-12-06, receipt `R-fix.md`)

Three reviewers read what the batch changed; each finding was reproduced by a probe
before it was cured (`/home/analog/gbs15/R/`), and each cure has a row seen red on the
tree before it.

- **A tab that comes back is rebuilt as the tab on screen is (V2).** Reproduced: one
  wheel step in X (Y automatic, carried on screen), another tab and back: both strips
  then counted as zoomed in Y, and the next run, signals twice as high, was drawn at Y 1
  to 2 where the same gesture with no tab switch shows 2.2 to 3.6. And a box on strip 0,
  another tab, the run arriving there, back: strip 1, whose Y nobody moved, kept the old
  run's 1 to 2 and counted as moved, where the tab on screen fits it (2.5 to 2.8).
  Cause: the close pass above wrote the numbers of the moved strips onto the rects after
  a plain rebuild, and the record of what was moved did not travel.
  Now `wviewer::tab_freeze` notes the view the tab leaves with (`wviewer::view_take`),
  the data it shows it on and the count of loads of new data (`wviewer::data_serial`,
  raised by `wviewer::attach_raw` with its own verdict), and `wviewer::tab_keep`, asked
  by `wviewer::select_tab` and `wviewer::close_tab`, hands the one rebuild that view
  (`wviewer::tab_view_carry`): as it is with no new data, as `attach_raw` hands it on
  with new data. `wviewer::tab_view_moved` is gone. Rows FP13, FT7, FT8.
- **Two finite ends too far apart are refused (V1).** Reproduced:
  `wviewer::zoom_to <token> {0 {x1 -1e308 x2 1e308}}` and `wviewer::apply_range <token>
  0 -1e308 1e308 {} {}` each stalled the editor (ended by `timeout` after 120 s; the
  same with ends of 1e300 came back at once). `wviewer::ends_why` judges the two ends of
  an axis together and the three doors ask it. Rows FP7, FP8, FP9, FX4, FX5, FX8.
- **Equal limits and reversed limits at the Axes dialog and `wviewer::apply_range`
  (V6).** Both refuse two equal ends with a sentence and put two ends the larger first
  in order, as `wviewer::zoom_to` does. The wheel's Y pan asks `apply_range` with `how`
  `pan` and is handed on as before: an axis the engine reversed stays reversed. Rows
  FX4, FX5, FX6.
- **A whole number with a leading zero is the decimal number it says (V7).**
  `wviewer::finite_num` takes `05`, `010` and `08`, and the doors hand the value on as
  `wviewer::num_plain` spells it. Rows FP8, FP10, FX6, FX7.
- **One reading of a strip number (V3).** `wviewer::zoom_wins_why` takes decimal digits
  alone. Reproduced by row FL10 on the tree before: `{0x1 {x1 0.2 x2 0.4}}` answered 1
  and moved strip 0. Rows FP7, FP9, FL10. Not built: putting the windows back after a
  write that fails part way; no strip number reaches that any more and no probe did.
- Not cured: the axis drag's own line when `wviewer::zoom_note` writes none (the
  reviewers' finding 5; it needs the viewer's own read to fail and was not probed).

The new sentences are quoted in the spec (`waveform_viewer.md`, "The repairs after the
review pass") and in the receipt, for the user to confirm with those of Open 4.

## The repair pass after the second review (R3, 2026-12-06, receipt `R3-fix.md`)

A reviewer went over the repairs above before the gate (`review_R_viewer.md`: 1 high, 2
medium, 7 low). Cured here, each with a row; no sentence is new and none changed.

- **A zoom made by hand in a tab was lost when the traces of that tab were kept or
  released while it was hidden (H1, a regression of V2).** A keep (a finished run's plot
  under Replace, a Direct Plot, the overlay key: `wviewer::hold_manual`) and a release
  (Ctrl-R: `wviewer::hold_release`) rewrite the traces of every tab
  (`wviewer::graphs_rewrite`). The view the hidden tab was left with (`seen`) kept the
  trace names of the freeze, so no strip of the tab that came back matched it and the tab
  came back fitted. Now each hidden record's `seen` follows the rewrite
  (`wviewer::view_follow`), as `wviewer::drawn_follow` does for the tab on screen. The
  judge is the same gestures with no tab switch. Rows FT9 (the keep, both kinds), FT10
  (the release).
- **The body zoom-out and the X pan wrote a window nobody judged (M1, a stall).** From X
  -8e307 to 8e307 one zoom-out step in the plot body, or the thirteenth notch of the X
  pan, never came back. `wviewer::step_ends` judges the window a step worked out
  (`wviewer::finite_num`, `wviewer::ends_why`); `wviewer::wheel_zoom`'s body arm and
  `wviewer::pan_x` leave an axis it refuses as it is and say nothing, as the one-axis
  arms do. A gesture that moved no strip is no step and no line. Rows FX14, FX15, FX16.
- **`wviewer::apply_range` judged two ends only when both came in one call (M2).** An end
  given alone is judged with the end the strip's model holds, before anything is
  written. Rows FX10, FX13.
- **The Axes dialog judges and orders only a pair the user changed in it (L1, L2).**
  Rows FX9, FX12.
- **A wheel notch of the Y pan at the end of the number line says nothing (L3).** Row
  FX11.
- **The tab that comes forward when the tab on screen is closed (L4)** has a row of its
  own, FT11. `dataser` is declared in the namespace header (L5).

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

- The close pass. Both arms: FP8 (`wviewer::finite_num`), FP9
  (`wviewer::zoom_wins_why`, one sentence per kind of refusal), FP10
  (`wviewer::zoom_wins_order`), FP11 (`wviewer::zoom_wins_flat`), FP12
  (`wviewer::zoom_wins_shown`), FP13 (`wviewer::tab_view_carry`); FD8e and FD8f (what
  `wviewer::zoom_to` says when it refuses, an end that overflows among them, nothing
  written), FD8g (one redraw, the readout refreshed), FD8h (two ends typed the larger
  first), FD8c's second leg (windows shown already are not written), FD10 (a zoom that
  ended on equal ends is taken back). Display arm: FU27 and FU28 (a bold trace survives
  `u` after a box and after Fit), FU29 (a left click in the plot goes to the engine as it
  is, a drag over the X numbers unlogged), FU30 and FU31 (boxes inside each other until
  one takes no step, and the replay of that session), FL10 (the typed command refusing
  on the real viewer: the rect keeps its text), FL11 (two ends the larger first), FL12
  (the log file gains one line for a typed zoom; needs an action log), FX1 to FX3 (the
  Axes dialog and `wviewer::apply_range` with values that are not finite; the model's
  write and the rebuild are recorders there, so a door left open reddens a row and
  stalls nothing), FT0 to FT6 (two tabs: no run, a run twice as high, a box and a drag
  over the Y numbers made before the tab was left).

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
- A typed `wviewer::zoom_to` moves the strips it names. The engine's own gesture moves
  the X of every strip of the subwindow together; the lines it logs name each of them,
  a line typed by hand need not.
- A tab that is not on screen keeps an axis the engine moved there (a box, a drag, a
  pan), as the tab on screen keeps it when a run arrives; an axis nobody moved is
  fitted, as there.
- A window so wide that a later zoom out passes the largest number is taken by the
  doors, which judge the window asked for. Since the repair pass R3 the viewer's own
  steps from it (the body zoom, the X pan, the Y pan) leave an axis they cannot move
  as it is; the engine's own gestures were not changed.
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
   engine's own gestures never write one. Since the close pass the viewer's three doors
   refuse such a value (`wviewer::zoom_to`, Graph > Axes..., `wviewer::apply_range`);
   the engine's redraw is not changed, so a `setprop` typed by hand, and a graph
   embedded in a schematic whose file holds such a range, are still doors to it.
4. **The words of the new messages** are the user's to confirm: what
   `wviewer::zoom_to` and `wviewer::apply_range` say when they refuse, what the Axes
   dialog says about a field, and the sentence after a box too deep to show
   (`receipts/G2-fix.md` quotes each).
