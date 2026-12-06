# 1917 — Waveform Viewer zooms: a box let go with Shift or Alt down, one strip's Y step, and a wheel zoom as an undo step

**STAMP:** `v1 claim=fixed tree=63d9e547f stamped=2026-12-05 fix=taken open=1`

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

## Repairs after the review pass (2026-12-06, receipt `R-fix.md`)

- **A wheel burst ends at a tab switch (V4).** The record of a burst
  (`wviewer::zoom_step`) is the window's, and its undo point is in the history of the
  tab it was made in. Reproduced by row ZU12 on the tree before: a wheel step, another
  tab and back, a second step 60 ms after the first gave one undo point, the second
  step joined to a burst that a tab switch had interrupted (and in another tab whose
  newest point reads the same, to that tab's older step). `wviewer::tab_drop_transients`
  now ends the burst. Row ZU12.
- **An automatic Y on a strip zoomed in X stays automatic across a tab switch** (item
  10 of issue 1915 through a tab switch): cured in the tab code of issue 1922
  (`wviewer::tab_keep`), rows FT7 and FT8 of `test_wave_fit_zoom_undo_1922`.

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

1. **Both buttons held with Alt** (the verifier's note). Tk hands a motion that carries
   Alt, button 1 and button 3 to `<Alt-B1-Motion>` (swallowed since issue 0149), not to
   `wviewer::btn3_motion`. The box stands still during that motion and is not ended. With
   button 1 pressed first the box zooms at the release; with button 1 pressed during the
   box there is no zoom on either build.

## The user's rulings of 2026-12-05, on the page of the repair batch

Entered on the page of the repair batch (https://claude.ai/artifact/AnFMqNShwHJzeLTudMYgbn).

Decided:

- What a box let go with a modifier does: **"As built: the box as drawn, whatever is
  held"**. The other choice kept the engine's reversed axis for a box started with Shift.
- Which zooms `u` takes back: **"Every zoom: also the box, a drag on the axis numbers, and
  Fit"**. The other choices were what was built (the wheel zooms, the zoom keys, View >
  Zoom In and Zoom Out) and every change of the view, pans included. Built under issue
  1922 (stage G of `doc/claude/left_1915_batch/`).
- View > Fit turns automatic ranges into fixed ones: **"Repair: after Fit the axes are
  automatic"**. The other choice was to leave it. Built under issue 1922.
- After a zoom in X, what the next run does to Y: **"As built: Y is fitted to the wave
  inside the X window"**, with what follows for a saved session (Limits). The other
  choice was a fit over the whole sweep.

Confirmed as built:

- One turn of the wheel is one undo step: steps less than half a second apart.
- What the action log says for a zoom: one line per step with its pixel anchor; the
  right-button box writes no line.
