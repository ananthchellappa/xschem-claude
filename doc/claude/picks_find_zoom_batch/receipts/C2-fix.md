# Crew C, close — one-axis zoom with the pointer in the graph (issue 1910)

Agent: close. Clock: 2026-12-05, 00:08 to about 00:32. Clone `/home/analog/gopa` (the work
is uncommitted changes there), base build `/home/analog/gb07` (run, not edited). Probes,
runners and logs: `/home/analog/gbs/C/close/` (`suite.sh <base|clone|copy> <suite> <tag>`
runs the clone's suite file with that tree's build; `mutrun.sh <mutation>` writes one
mutation of `src/wave_viewer.tcl` into the copy and runs the suite there; `batch.sh` runs
suites through `run_suites.sh` on both arms, one at a time; logs in `logs/`). The throwaway
copy `/home/analog/gopax` is mine (the verifier's was removed, `df -h /mnt/c` read first:
194 G free); it is left in place with `src/wave_viewer.tcl` equal to the clone's.
Everything ran without a display or on a private Xvfb. Load average 12 to 20.

The closed list was K1, K2, K3. All three are in, each with rows seen red first.

## K1 — the plot box that changes height

Changed: `src/draw.c`, by the driver's patch `/home/analog/gbs/driver/yrow.patch`
(`graph_sweep0_fits()`, the new `GRAPH_SWEEP0_XNUM`, a comment in `draw_graph_grid()` and
one in `setup_graph_data()`), applied with `git apply` as it stands. `make -C src`
(`/home/analog/gbs/C/close/make.log`) printed no warning.

Rows, written first, in `tests/headless/test_wave_wheel_axis_1910.tcl` (display arm):

- WK0 (three rows): the fixture of each sweep, two analog waves in two strips (the
  verifier's `p3_defect1.tcl` waves), on a transient (`time`), a dc (`vsweep`) and an ac
  (`frequency`) sweep.
- WK2 (three rows for each of dc and ac, each chord, each strip: 24 rows): five pointer
  places along the zoomed axis, four steps in and four out at each. After every step the
  plot box and its row are what they were (`xschem get graph_text_metrics`: `box_x1`,
  `box_y1`, `box_x2`, `box_y2`, `sweep_row`); the value under the pointer
  (`xschem graph_coord`) moved on no step, neither on the zoomed axis nor on the other
  one; and in-then-out came back to the starting window at every place. Tolerance: a
  hundredth of a pixel of the window the step ended on.
- WK1: `sweep_row` of both strips at 10 pt and at 18 pt: transient 0 and 0, dc 1 and 1,
  ac 1 and 1.
- WK4 (two rows and two teeth rows): a transient strip on the Y window 1234.5 to 1235 (a
  six-character number on the box's bottom edge). Read from `xschem get graph_drawn`: no
  row is reserved, no Y number box stands on the bottom line, the name is drawn, a number
  stands on the top line, the count of numbers is one less than on the window 0 to 2.5,
  and no number box meets the name's box. Teeth: on 0 to 2.5 the number on the bottom
  line (`0`) is drawn beside the name; the lowest line of the wide window is the box's
  bottom edge.

Red, on the clone's build before the patch (`logs/test_wave_wheel_axis_1910.gopa.k1red.log`,
11 red of 120): WK1 (the dc strips answered 0 and 1); WK4 both rows (the row was reserved
and the number drawn); WK2 dc Alt-Shift strip 0 (box changed on 6 of 40 steps, the value
moved on 12, not back at 3 of 5 places) and strip 1 (31 of 40, 18, 5 of 5); WK2 ac
Ctrl-Shift strip 0 (box changed on 32 of 40 steps, the Y under the pointer moved on 16).
The other WK2 rows are controls there (dc Ctrl-Shift, ac Alt-Shift, ac Ctrl-Shift strip
1). After the patch and the rebuild: all green (`...k1green.log`, 120 of 120).

The verifier's probes, run again in the clone (`logs/p3_defect1.gopa.{dc,ac,tran}.log`,
`logs/p3b_roundtrip.gopa.{altshift,ctrlmargin}.log`): box changed 0 of 240 steps in all
twelve cases (three sweeps, two chords, two strips), the value under the pointer moved by
more than a pixel on 0 steps on either axis; after six in and six out the window was back
at 20 of 20 heights on both strips, with Alt-Shift in the plot area and with Ctrl-wheel
over the Y numbers. Before: dc 62 and 90 of 240, ac 64 of 240, not back at 6 and 14 of 20.

`test_wave_axis_zoom` is now ALL PASS on both arms (200 checks without a display, 370 on a
display; row CV2c is green). It is still in no list of `tests/run_regression.tcl`; I did
not register it. The driver decides.

Written down: `doc/claude/specs/waveform_viewer.md` (item 19: a paragraph "The plot box
holds still", in place of limit 1), the issue file (a section of its own; open item 1 is
now the user's ruling on the rule, the count stays 4), the suite's header and the comment
of its `stage` proc, the display note of the suite in `tests/run_regression.tcl`. No
tip-of-the-day question names the row or a sweep's name (`/usr/bin/grep -n -i` for sweep,
row, X numbers, plot box in `src/startup_quiz_bank.tcl`): none was made wrong, none
changed. Question `wv-wheel-one-axis` ("Both keep the value under the pointer where it
is") is now true on a dc and an ac sweep too.

## K2 — a button-1 drag let go with Shift or Alt down

Why the two releases were `{break}`: issue 0149 (the comment above the binds, and row
CG-shift-b1 of `test_wave_viewer`). Shift+B1 and Alt+B1 are the schematic's rubber band,
copy drag and unselect at the pointer; `waves_selected` (src/callback.c) does not give
them to a graph, so on the viewer's canvas they would act on the canvas. The viewer
swallows the press, the motion and the release. What the swallowed release keeps away,
measured: a release sent on to the engine with no press before it is read against the
click anchor of the last plain press; with the guard taken out a Ctrl-Shift click on the
pixel of the last plain click on a trace toggled the trace bold.

Changed, all in `src/wave_viewer.tcl`:

- `wviewer::strip_release_modified` (new): when a press of that canvas waits for its
  release it ends the gesture as the plain `<ButtonRelease-1>` bind does
  (`wviewer::strip_drag_release`, and the bind's own fallback when that declines), with
  Shift and Mod1 taken out of the state handed on; when none waits it swallows the
  release as before.
- `wviewer::strip_bindings`: `<Shift-ButtonRelease-1>` and `<Alt-ButtonRelease-1>` call
  it and `break`; the two presses and the two motions stay `{break}`.
- `wviewer::strip_drag_press` sets, and `wviewer::strip_drag_release` clears, the new
  array `b1_down` (keyed by the canvas, like `b3x0`); `wviewer::forget` drops it with the
  window.

The siblings. Tk gives a release that carries Shift or Alt beside other modifiers to one
of those two binds, so Ctrl-Shift, Alt-Shift, Ctrl-Alt and all three had the same hole and
have the same cure (rows drive each). Ctrl alone has no bind of its own: the plain release
takes it, no hole. Button 2 (`wviewer::btn2_filter`): no hole, row WR3 holds it. Button 3:
see "New defects" 1; nothing stays armed there, not changed.

Rows (display arm):

- WR1: cursor A dragged 40 px and the button let go with each of eight modifier sets down
  (none, Shift, Alt, Ctrl, Ctrl-Shift, Alt-Shift, Ctrl-Alt, all three). The cursor is free
  after the release, and the next plain click-drag 210 px away does not move it.
- WR2: the lower strip dragged by its handle onto the upper one, the same eight releases.
  The strips changed places at the release, `drag_active` is 0, and the next plain click
  changes nothing.
- WR3 (a control, it held before): the middle-button pan let go with five modifier sets;
  a plain motion after it moves no window.
- WR4 (and two teeth rows): a click whose press carried Shift, Alt, Ctrl-Shift or
  Alt-Shift, on the pixel of the last plain click on a trace: `wviewer::strip_drag_release`
  is entered 0 times (an execution trace), the trace keeps its weight, no window moves.
  Teeth: the plain click did toggle the trace bold; a plain press let go with Shift down
  enters the release seam once.
- WR5: a press still waiting when the viewer closes: its record is there before and gone
  with the window.
- `tests/headless/test_wave_viewer.tcl`, CG-binds: the four swallowed sequences still
  read `break`; the two releases read the new bind (the same count of checks as before).

Red: on the base build (`logs/test_wave_wheel_axis_1910.gb07.red.log`) WR1 (Shift: grabbed
after the release 1, moved by the next click-drag 1), WR2 (order kept, still dragging 1),
WR4's second teeth row. In the copy, one mutation at a time (`logs/*.gopax.mut_*.log`):

| taken out | red rows |
|---|---|
| the two release binds back to `{break}` | WR1, WR2, WR4 teeth |
| the test "a press waits" in `strip_release_modified` | WR4 (the seam entered once per click; the Ctrl-Shift click toggled the trace bold) |
| the line that takes Shift and Mod1 out of the state | WR1 (the four releases with Alt: cursor still grabbed) |
| `set b1_down` in `strip_drag_press` | WR1, WR2, WR4 teeth, WR5 |
| the `unset` in `strip_drag_release` | WR4 |
| the `unset` in `wviewer::forget` | WR5 |

The verifier's probes in the clone now (`logs/p4_release_with_shift.gopa.now.log`): after
a release with Shift or with Alt the cursor is not grabbed, and after the next plain
click-drag it reads 0.541324 (it read 0.800674); the reorder is done at the release (y2
of the strips {2.6 3.6}) and `drag_active` is 0. `p2b_drags.tcl`: the two reorders
"released with the chord still down" now end with `drag_active` 0 (they read 1); the pan
lines are the same but for the Y figures the shorter plot box of a dc strip gives.
`p2d_browser_cursor.tcl`: run, 12 lines, no error.

Texts brought in line: `doc/claude/specs/waveform_viewer.md` (a paragraph in item 19),
`doc/claude/specs/graph_markers.md` (the sentence that said the viewer swallows a
modifier-held release) and the two comments of `tests/headless/test_wave_markers.tcl`
that said the same (rows MF9 there send no release at all and stand as they are).

## K3 — rows the verifier found missing (no product change)

- WL2 (and a teeth row): a listener on every bindtag after the canvas's own (the viewer's
  key class, `Frame`, the toplevel, `all`) for `<Button>` and `<MouseWheel>`. The three
  chords in both spellings and directions reach none of them. What a wheel event without
  the `break` reaches: those four tags; none binds a wheel event today
  (`logs/k3tags.gopa.x.log`), which is why the verifier saw no effect. Red in the copy
  with the `break` of `<Control-Shift-Button-5>` out, of `<Alt-Shift-MouseWheel>` out,
  and of all nine out (each time with the text row WAP6, WAP7 or WAP8).
- WL1 (three rows): Ctrl-Shift, Alt-Shift and Ctrl-Alt-Shift with Lock (2), NumLock (16)
  and both in the state, both spellings, both directions: the windows of the bare chord,
  and the bare chord moved a window in 4 of 4 cases (0 of 4 for Ctrl-Alt-Shift). Pins;
  green on the stage's build. On the base build the Ctrl-Alt-Shift row is red.
- WA1 (four rows in place of one): on the empty strip of a viewer with no results,
  Ctrl-Shift-wheel gives the X window Ctrl-wheel gives at that pixel and leaves Y;
  Alt-Shift-wheel gives the Y window Ctrl-wheel gives there and leaves X; Ctrl-Alt-Shift
  leaves the window; teeth: Ctrl-wheel zooms both axes there. The model the viewer opened
  with is put back after each, so row WA3 still starts from strips nobody zoomed. Red on
  the base build (three rows).

## Suites

Through `env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh [--nogui]`, in
the clone, one at a time (`batch.a.out`, `batch.b.out`, `batch.c.out`), after the last
product change. No red, so nothing was run a second time for a timing row. The new suite,
`test_wave_viewer` and `test_issue_stamp` were run once more at the end, after the last
edit of a suite and of the issue file (`batch.c.out`); the figures below are those.

| suite | without a display | display |
|---|---|---|
| test_wave_grid (first) | PASS 508 | PASS 762 |
| test_wave_wheel_axis_1910 | PASS 18, one `skip:` line | PASS 137 |
| test_wave_viewer | PASS 59 | PASS 536 |
| test_wave_subwindows | PASS 302 | PASS 609 |
| test_wave_legend | PASS 68 | PASS 79 |
| test_wave_axis_zoom (not registered) | PASS 200 | PASS 370 |
| test_wave_trace_menu | PASS 71 | PASS 407 |
| test_wave_hilight | PASS 139 | PASS 196 |
| test_wave_empty_strips | PASS 28 | PASS 98 |
| test_wave_clear_all | PASS 3 | PASS 76 |
| test_wave_sigbrowser | PASS 154 | PASS 373 |
| test_startup_quiz | PASS 319 | PASS 404 |
| test_issue_stamp | PASS 102 | PASS 102 |
| test_suite_watchdog_1403 | PASS 40 | PASS 40 |
| test_home_isolation | PASS 123 | PASS 123 |

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

Not run: `test_wave_markers` (two comments changed there; CLAUDE.md records its timeout
under `run_suites.sh`, issue 1488), `test_wave_modes` and `test_wave_sigbrowser_keys` (the
second is red on the base build, C-fix.md), the full regression (by rule).

`git status --short --ignored | /usr/bin/grep '~'`: the six autosave files the fix agent
listed, the newest from 2026-12-04 22:00:58. None is newer than 23:00, none was removed.

## Decisions that are the user's

1. **The rule for the row under the X numbers** (the driver's cure, K1). A dc or an ac
   strip now always spends that row, where before it opened only while the name met a
   number; on a transient strip a wide Y number on the box's bottom edge is not drawn,
   where before the row opened for it. The other way to keep the box still is to reserve
   the row on every strip. It changes what the user sees on every dc and ac plot: a look
   is owed.
2. **A drag stands still while Shift or Alt is held.** The motion binds are `{break}` as
   they were (issue 0149). So with a chord's keys down a cursor or a strip being dragged
   does not follow the pointer, and the release ends the drag where the last plain motion
   left it. Letting the motion through for a drag a plain press began is the same kind of
   change as K2; it was not asked for and not built.
3. The ones the brief names as recorded already (the chords over the legend, Ctrl-Alt-Shift,
   the embedded graph and the canvas) are untouched.

## New defects (none made by this change)

1. **The right-button box zoom let go with Shift down writes a reversed window; with Alt
   down it is dropped.** `/home/analog/gbs/C/close/k2b3.tcl` (run with `run.sh clone` and
   `run.sh base`; the same on both): a plain right-button drag of 200 by 80 px in the plot
   area of strip 1, the button let go with state 1024 (plain), 1025 (Shift), 1032 (Alt).
   Plain: X 0.2498 to 0.4573 on both strips. Shift (and Ctrl-Shift): X `0.45729429
   0.24981418` and Y `1.4709945 0.72214016`, the larger number first, on the strips. Alt
   (and Alt-Shift): the windows stay 0 to 1, the zoom is lost. `ui_state` is 0 after each,
   so nothing stays armed. The Shift arm is written in the engine on purpose
   (`waves_callback`, the `state & ShiftMask` swap of the box zoom's release, src/callback.c);
   the Alt case is `waves_selected` refusing every event with Mod1. Whether the viewer
   should hand that release on without the two bits, as it now does for button 1, is a
   choice: it would take the engine's reversed-axis gesture away from the viewer.

Looked for and not there: a press with Shift, Alt or Ctrl-Shift down whose button is let
go after the key (a plain release, which reaches the engine with no press before it, as
on the base build), on the pixel of the last plain click on a trace
(`/home/analog/gbs/C/close/k2stale.tcl`, clone and base): the trace keeps its weight in
all three cases on both builds.

## Left, not measured, not done

- Rows drive cursor A, the strip handle and the middle-button pan. Cursor B, the Y
  cursors, a marker drag, a trace dragged to another strip and the axis-band drag go
  through the same release (`strip_release_modified` to `strip_drag_release`) and have no
  row with a modifier down.
- A press whose release never comes to the canvas (a grab taken by a menu between the
  two) leaves `b1_down` set until the next release on that canvas; the next modified
  release is then handed on once. Not measured.
- No mutation of the C change was built in the copy (the row rule itself): its rows were
  seen red on the build before the patch, which is the one mutation that matters.
- `doc/claude/TEST_LESSONS.md`: I read its section list and the lead line of every lesson,
  not the body of each; nothing was added to it.
- Anything on the user's screen.
