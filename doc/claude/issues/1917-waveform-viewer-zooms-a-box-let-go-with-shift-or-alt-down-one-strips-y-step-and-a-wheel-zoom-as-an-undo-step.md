# 1917 — Waveform Viewer zooms: a box let go with Shift or Alt down, one strip's Y step, and a wheel zoom as an undo step

**STAMP:** `v1 claim=fixed tree=63d9e547f stamped=2026-12-05 fix=taken open=7`

Items 9, 10 and 11 of issue 1915 (what the picks, Find and zoom batch found beside its
stages and left), repaired in the batch `doc/claude/left_1915_batch/` as stage B. The user's
ruling of 2026-12-05 on issue 1915 was "Repair all fourteen"; the ruling on the two
one-axis chords was "The viewer only", so nothing here changes what a graph embedded in a
schematic does. The engine (`src/callback.c`, `src/draw.c`) is not touched.

## Item 9: a right-button box let go with Shift or Alt down

Before: in the viewer a right-button box zoom let go with Shift down wrote a window with
the larger end first, on X and on Y, and with Alt down the zoom was dropped. Both one-axis
wheel chords of issue 1910 hold Shift and one holds Alt, so a user who turned the wheel
during a box drag and let the button go before the keys walked into it.

What the swap under Shift is for, from the history of the code: upstream commit
`9efacd8a8` (2022-09-07), "zoom by area plots reverse x axis if done with Shift key
pressed". It is the engine's reversed-axis gesture, written on purpose in
`waves_callback()`, and a graph embedded in a schematic keeps it. The Alt half has two
causes: `waves_selected()` takes no event that carries Mod1 or Mod4 for a graph
(`SET_MODMASK`), and an event it refuses while a box is under way ends the box (its
"terminate ongoing GRAPHPAN" line), so one pointer motion with Alt down was enough.

Built, in `src/wave_viewer.tcl`:

- `wviewer::btn3_filter` keeps the state of the press (`b3s0`, dropped at the release and
  by `wviewer::forget`) and hands the engine the release without Shift, Mod1 and Mod4.
- `wviewer::btn3_motion`, bound in `wviewer::strip_bindings` to `<Mod1-B3-Motion>` and
  `<Mod4-B3-Motion>`, hands the engine those motions without Mod1 and Mod4, so the box
  keeps following the pointer while Alt is held. The forward is the canvas's generic
  `<Motion>` bind word for word, and like it ends in no `break`.
- Both only for a press the engine could take as a graph's. A press that carried Mod1 or
  Mod4 went to the canvas arms of the engine; its motions and its release go there too,
  as they came.
- The gate of the context menu still reads the state as it came: a right click with a
  modifier down posts no menu.

The same cure covers the right-button drag over the Y numbers (the engine's Y-only drag
zoom has the same swap). **The viewer has no reversed-axis gesture any more** (open 1).

## Item 10: one Y zoom step is one strip's

Before: one Alt-Shift-wheel step, or one Ctrl-wheel step over the Y numbers, wrote the
window every strip of the subwindow showed into its model (the freeze of D7 in
`wviewer::wheel_zoom`). A strip on automatic range became a fixed one, and so did the X of
the strip the step was made on. What they showed did not move, so nothing was seen until
the next result: a run with a longer sweep came up in the old windows.

Built: the `y` arm of `wviewer::wheel_zoom` freezes nothing. It writes the new Y of the
strip under the pointer into the model, names that axis alone as the model's
(`wviewer::view_keep`'s `drop`), and leaves every other axis of the subwindow to the view
on screen, the way `wviewer::apply_range` leaves the strips it was not called for. A window
the engine moved on another strip (a box zoom, a pan) is still shown after the step.

The Y pan had the sibling fault on its own strip: `wviewer::wheel` handed
`wviewer::apply_range` all four ends for the plain wheel (and the Up and Down arrows, which
go the same way), so the X the strip showed went into its model. It now hands Y alone.

## Item 11: a zoom step is an undo step and a log line

Before: no zoom of the viewer took an undo point and none was logged. `wviewer::undo`
after a zoom took back the edit before it (the last plot). Measured first, as the plan
asks: the box zoom, View > Fit, the zoom keys and View > Zoom In / Out all took no point
and wrote no line either, so there was no convention to follow; the choices made are
listed under Open.

Built: `wviewer::zoom_step`, the door of a zoom step made by hand. `wviewer::wheel` goes
through it for the three wheel zooms (Ctrl, Ctrl-Shift, Alt-Shift), and
`wviewer::graph_zoom` for the zoom keys (`Z`, `Ctrl-z`) and View > Zoom In / Zoom Out.
`wviewer::wheel_zoom` stays the seam that writes the windows and takes no point.

- The point is the state before the step, taken as `wviewer::history_step` takes one: the
  model with no range folded in, and beside it the windows the engine alone knows
  (`wviewer::step_view`). `u` puts an automatic axis back as automatic and a box-zoomed
  window back as box-zoomed; `U` gives the zoom again.
- A burst is one step. `wviewer::zoom_burst` answers `join` when the step starts less
  than `zoom_gap` milliseconds after the last one ended (clock: `wviewer::zoom_clock`), and
  a `join` is honoured only while the burst's point is still the newest and nothing waits
  to be redone. `u` and `U` end the burst (`wviewer::history_step`).
- The log line is the door's own call with the word it resolved to, one line per step
  that changed a window: `wviewer::zoom_step <token> <dir> <strip> <px> <py> <axis>
  new|join`. A replay takes its points where the run took them, whatever its speed.
- A step that changed no window is no step and no line: the point is given back with the
  redo side as it was. When no point can be taken the zoom is made without one.

## The close pass: a step on X leaves an automatic Y automatic

Found by the fix agent beside item 10 and confirmed by the verifier through the load a run
uses: one X zoom step of the wheel (Ctrl-Shift-wheel, Ctrl-wheel in the plot or over the X
numbers, the zoom keys, View > Zoom In / Zoom Out) or one X pan (Shift-wheel) wrote the Y
every strip of the subwindow showed into its model (the freeze of D7 again, in the `x` arm
and the both-axes arm of `wviewer::wheel_zoom` and in `wviewer::pan_x`). Nothing moved on
screen. After the next run, with signals twice as high, both strips stood in the Y window
of the run before and showed nothing. The same family as item 10: a gesture on X must
leave an automatic Y automatic.

The freeze was there for a reason: a blank Y is fitted again at the rebuild, over the X
window on screen, so without it Y would jump at every X step. Built, in
`src/wave_viewer.tcl`:

- `wviewer::wheel_zoom` (its `x` arm and its both-axes arm) and `wviewer::pan_x` write X
  alone into the model of the strips of the subwindow, and the Y of the pointed strip in
  the both-axes zoom, which is that gesture's own.
- `wviewer::view_x_step` (new, pure) carries every other Y on the screen: each such strip
  gets a `keep` entry for `wviewer::regenerate` with its Y as the rect showed it, the X
  the model now holds, and the record of what each axis was last fitted or set to
  (`left`). So X counts as moved since its last fit and Y as not, which is the state a
  strip zoomed by the engine is in, and the rules that were there for that strip do the
  rest (`wviewer::view_entries`, `wviewer::view_new_data`): on the same data (a plot sent
  from the schematic, a resize) Y stays as shown; on new data (the next run) Y is fitted
  again, over the X window that was kept; a Y the user had dragged or set is still that Y.

Three smaller things of the verifier's list, in the same pass:

- `wviewer::zoom_clock` is now read by a row (ZA2) before the suite puts its own clock in
  its place, and the proof of the quiz question `wv-zoom-undo` names its unit. With the
  proc answering seconds the suite used to stay green.
- The `$T == 5` test in `wviewer::btn3_filter` is kept, with a sentence beside it and a
  row (ZB2): the press goes to the engine as it came. Shift with the right button is a
  chord of the engine's own on a press (`handle_button_press()` selects what is under the
  pointer and its nets when the press is not a graph's); only a release carries the
  reversed-axis test.
- Row ZY3 loads its next result as a run does (below).

## Rows

`tests/headless/test_wave_zoom_steps_1917.tcl`, in both lists of
`tests/run_regression.tcl`. The clock of a burst is the suite's own, so no row waits.

- ZP1 to ZP12, both arms, the door with its callees replaced by recorders: the point and
  the line of each chord; a step inside the gap, one millisecond inside it, exactly on it;
  a clock that went backwards; another undo point in between; something waiting to be
  redone; the step that changed nothing; a snapshot that throws; the zoom keys; the pans
  as controls; the windows the engine alone knew, held beside the model.
- ZB0 to ZB6, display arm: the box let go with each modifier set in turn, compared with
  the plain box and followed by a wheel step in and one out; what the engine is handed
  (an execution trace on `xschem callback`); Alt, Alt-Shift and Super pressed during the
  drag; the drag over the Y numbers; a press that carried Alt or Super; the engine's own
  arm still reversing under Shift (the control for a graph embedded in a schematic); a
  right click with a modifier posts no menu.
- ZY1 to ZY5, display arm: the model and the windows shown after one Y step on two
  automatic strips, by Alt-Shift-wheel and by Ctrl-wheel over the Y numbers; a second
  step; a box zoom on the other strip before two Y steps; one step of the plain wheel.
  ZY3 (the next run with a longer sweep after a Y step) is in band ZN.
- ZA2, both arms: the real `wviewer::zoom_clock` answers a whole number between two
  readings of `clock milliseconds` taken around the call. No wait, no margin.
- ZN0, ZY3 and ZX1 to ZX6, display arm, band ZN: the next result is a result FILE written
  again and handed to `wviewer::attach_raw`, and each row says whether that load was read
  as new data or as the same data (the file is given a time of its own per run, so the
  answer does not depend on the clock). After one X zoom step, one X pan and one both-axes
  step on two automatic strips: the Y in the model, the Y on screen, a Direct Plot's load
  (nothing moves), a second step, the next run with every signal twice as high (each
  strip's Y window holds the smallest and the largest sample inside its X window, computed
  from the numbers the row wrote), `u` and `U`. Controls: a Y that was a fixed range stays
  that range (ZX5); a Y the user dragged over the Y numbers is still known as moved after
  an X step and stays across the next run (ZX6).
- ZB2 has one more row: what the engine is handed on the PRESS of a box held with Shift
  (the press with its Shift, the release without).

One row of an older suite asserted what the close pass cures, and was brought along. Row
GZ6 of `tests/headless/test_ase_plot_difference_1727.tcl` (issue 1736: four Ctrl-z presses
on the top strip, then the bench run again with other numbers and the run's plot under
Replace) asked for "the Y window it showed" on all three strips. For the two strips whose
Y nobody zoomed that was the fit of the first run, and for net a it cuts the second run's
wave off (first run 0.25 to 2, second run 0.5 to 3). The row now asks: every strip on the
zoomed X window; the strip the zoom was made on also on the Y it showed; the other two
holding the second run's own trace; and, as teeth, that the old Y window of net a's strip
does not hold the new wave. With the base build the new leg reads `0 1 0`.
- ZU0 to ZU11, display arm: `u` and `U` after one step, with a strip added before it; a
  burst; `u` then a step; `u`, `U` and a step inside the gap; two steps with a rest; an
  automatic strip after `u`; a box zoom before the step; a trace made bold in the strip
  before the step; the logged lines and their replay; the pans as controls; the records
  gone with the window.

Three rows of older suites read text this change moved. Row G1s of
`tests/headless/test_wave_viewer.tcl` lists every sequence the viewer's canvas may carry;
the two motion sequences are added to it. Row TR5 of
`tests/headless/test_wave_trace_menu.tcl` greps the line of `wviewer::btn3_filter` that
forwards to the engine; the state word in it is now `es`. Row WAP4 of
`tests/headless/test_wave_wheel_axis_1910.tcl` records what the plain wheel hands
`wviewer::apply_range`; the two X ends are now empty.

## Limits

- A saved session holds what the model holds: after an X step the X window and no Y. A
  restore therefore fits Y over that X window, where it used to bring back the Y that was
  on screen at the save (measured with the verifier's `v_p2_undo.tcl`, lines `F-`). A
  window zoomed by the right-button box was never saved at all.
- After an X step the next run fits an automatic Y over the X window that was kept, not
  over the whole sweep: the strip shows the whole of the wave inside its window.
- `wviewer::attach_raw` takes a result file written again to the same size within the same
  second as the attach before it for the same data (declared in the spec, "Keeping the
  view across a rebuild"), and then carries Y as shown. The verifier's
  `v_p8_real_newrun.tcl` rewrites its file that fast, which is why two of its lines
  changed between runs; the rows of band ZN give each run's file a time of its own.
- The anchor of a logged step is a canvas pixel. A replay in a window of another size
  zooms about another value.

## Open

1. **What a box let go with a modifier does** (the user's). Built: the box as drawn,
   whatever is held. The other choice keeps the engine's reversed-axis gesture in the
   viewer for a box whose press already carried Shift, and cures only the box that was
   begun plain.
2. **Which zooms are undo steps** (the user's). Built: the wheel zooms and the zoom keys
   and menu entries. Not built: the right-button box, the axis drags, the middle-button
   pan, the wheel and arrow pans, View > Fit. After one of those `u` still takes back the
   edit before it. Measured by the verifier for the X pan: `u` after it answers nothing
   when the pan was the first thing done, and takes back the edit before it otherwise.
3. **What one step of the wheel is** (the user's). Built: steps less than half a second
   apart are one. The other choices: every notch its own step; everything until the
   pointer moves.
4. **What the log line says** (the user's). Built: the step with its pixel anchor. The
   other choice is a line that holds the windows, which replays the same in a window of
   any size and needs a new command. The right-button box writes no line: the verifier
   replayed a session with a box and a wheel step after it and got the same number of undo
   points on another view. Forty notches of one turn are forty lines.
5. **View > Fit writes four numbers into the model of every strip it fits**
   (`wviewer::fit` reads the engine's fit back into the model: the verifier measured
   `0 1 2 4` on both strips, on the base build too). After Fit no axis of the subwindow is
   automatic, and the next run with larger signals is drawn in the fitted windows until
   Fit is pressed again. The same family as item 10, another mechanism: the read-back is
   Fit's own, written on purpose, and what a later zoom is measured against
   (`wviewer::drawn_refresh`) and what a saved session holds hang on it. Not started in
   the close pass. The cure to weigh: Fit blanks the ends in the model and lets the
   rebuild fit them.
6. **After a zoom in X the next run fits the Y of a strip nobody zoomed over the X window
   that was kept** (the user's). It was so after a right-button box zoom, and since the
   close pass it is so after an X step of the wheel or the zoom keys too, where the strip
   used to stay on the Y of the run before (the defect cured above). So with X zoomed in,
   a re-run changes the Y scale of those strips even when the waves are the same: each
   shows the whole of its wave inside the window. The other choice is to fit such a Y over
   the whole sweep, which the engine's fit does not do today.
   Measured for the box on both builds, with the load forced to be new data
   (`/home/analog/gbs15/B/c_p8_newdata.tcl`): a box on strip 1, the next run with a sweep
   to 2, and strip 0's Y goes from `1 2` to `1.3 1.5`. The verifier saw it only after a Y
   pan because its other load was read as the same data. It is the rule of issue 1733 for
   new data: an X the user zoomed is kept, a Y nobody moved is fitted to the new data
   inside it.
7. **Both buttons held with Alt** (the verifier's note). Tk hands a motion that carries
   Alt, button 1 and button 3 to `<Alt-B1-Motion>` (swallowed since issue 0149), not to
   `wviewer::btn3_motion`. The box stands still during that motion and is not ended. With
   button 1 pressed first the box zooms at the release; with button 1 pressed during the
   box there is no zoom on either build.
