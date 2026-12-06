# Receipt — crew G, fix: issue 1922 (View > Fit leaves the axes automatic; every zoom of the viewer is an undo step)

Fix agent of crew G, night of 2026-12-05, in `/home/analog/gopw` on top of `24c0f2064`.
Probes and logs: `/home/analog/gbs15/G/` (`g_run.sh`, `g_rs.sh`, `g_fix.tcl`,
`g_p1_before.tcl`, `g_p2_nan.tcl`, `g_red.tcl`, `g_mut.tcl`, `g_mutrun.sh`, `g_mutall.sh`,
`g_t1.sh` with `g_xs.py` and `g_verdict.tcl`, `g_noguard.tcl`, `g_edit2.py`, `g_edit3.py`,
`wave_viewer.HEAD.tcl`, `logs/`). Every suite and probe ran through
`nice -n 15 ionice -c 3`, one heavy process at a time; xschem ran only through
`run_suites.sh` and `gated_xschem.sh` with `env -u DISPLAY AUDIT_DISPLAY=private` (the
driver-shaped display run on a private `xvfb-run -n 380`), never on `:0`, `:99` or the
user's screen. No C was changed, so nothing was built. Nothing is committed. The full
regression was not run. No sub-agent. No copy of the clone was made
(`/home/analog/gopwx` does not exist): "the viewer as committed" was had by sourcing
`git show HEAD:src/wave_viewer.tcl` over the changed file in the running xschem, and each
guard was taken out by redefining one proc there (crew B's way).

## Measured before the change

`g_p1_before.tcl` on the committed clone, before any edit
(`logs/g_p1_before.gopw.before.log`). Two automatic strips on a result file with a sweep
from 0 to 1 and signals from 1 to 2, loaded as a run loads it (`wviewer::attach_raw`, each
rewrite new data).

Fit, then the next run. After `wviewer::fit` the model read `0 1 1 2` on both strips.
The next run with signals twice as high (2 to 4) was shown in `0 1 1 2` on both strips:
two empty plots. The control without Fit showed `0 1 2 4`. A run with a sweep twice as
long after Fit stayed on X `0 1`. The `f` key left the same four numbers.

`u` after each zoom, with one plot made before it (two undo points on the stack). After a
right-button box, after a left-button drag over the X numbers, after a right-button drag
over the Y numbers and after Fit the depth was still `2 0` and the viewer had written no
line for the zoom. `u` answered 1 and took the plot away (one strip fewer); the zoomed
windows stood. Ctrl-wheel took the depth to `3 0` and `u` gave its windows back (stage B).
Shift-wheel (a pan) took no point.

The same probe after the change (`logs/g_p1_before.gopw.after1.log`): after Fit the model
is blank on both strips, the next run shows `0 1 2 4`, the longer sweep `0 2 1 3`; the
box and the two drags take the depth to `3 0`, write one `wviewer::zoom_to` line each,
`u` gives the windows before the zoom and leaves the plot, `U` gives the zoom again. The
pan is as before.

## What I changed

`src/wave_viewer.tcl`.

- `wviewer::fit`: the engine fits the rects as before; the four range ends of every
  fitted strip are made blank in the model, where the fit used to be read back.
  `wviewer::drawn_refresh` is kept. Before it fits it takes the undo point
  `wviewer::zoom_step` takes (the fold `wviewer::capture_live_view_state`, the model, and
  `wviewer::step_view` of the view before beside it). After it: when a window moved
  (`wviewer::zoom_moved`) or a range of the model became automatic it ends a burst of
  wheel steps and writes the line `wviewer::fit <token>`; otherwise the point goes back
  with the redo side as it was. When the write bracket refuses (`wviewer::with_edit`
  raises when the viewer's context cannot be had, as it always did) the point goes back
  and the error goes on.
- `wviewer::zoom_moved` (new, pure): what moved between two `wviewer::view_take` answers.
- `wviewer::zoom_note` (new): after a zoom that wrote its windows onto the rects, makes
  it a step and a line when a window moved.
- `wviewer::zoom_wins_ok` (new, pure) and `wviewer::zoom_to` (new): the command a logged
  engine zoom is replayed with. It refuses, before anything is written, a strip the
  viewer does not have, one end of an axis, an end that is no finite number, and two ends
  that are the same number.
- `wviewer::btn3_filter`: takes the view before it hands the engine a right-button
  release and asks `wviewer::zoom_note` after it.
- `wviewer::strip_drag_release`: the same for a left-button release when the engine says
  an axis drag is armed (`wviewer::axis_grabbed`), and then hands the engine that release
  inside `wviewer::unlogged` (below).
- Comments that described the read-back: the file's head, `layouts`, the block above
  `wviewer::drawn_refresh`, the stored-view block, the View menu, the header of
  `wviewer::zoom_step`.

The sweep for other doors that fit: `fullxzoom` and `fullyzoom` are written in
`wviewer::regenerate` and `wviewer::fit` and nowhere else in the viewer; the `f` key and
View > Fit both call `wviewer::fit`; there is no fit of one strip. `wviewer::regenerate`
writes no number into the model.

Something the plan did not name, found on the way: **the engine already logged a line of
its own for the drag over the axis numbers** (`xschem graph_axis_zoom <strip> x|y <lo>
<hi>`, from `graph_axis_zoom()` in `src/draw.c`, decision D-37 of
`doc/claude/specs/waveform_viewer_modes.md`). My replay rows record what
`wviewer::log_action` is handed, and passed. The real log file held both lines, and
replayed, the engine's line zoomed with no undo point and `wviewer::zoom_to` after it
found the windows there and took none: undo depth `2 1` after the replay, `3 1` after the
session (`logs/mut.M22.logdir.log`). That is the fault the plan gives as the reason for
the log line. Cured on the viewer's side: the release of such a drag goes to the engine
inside `wviewer::unlogged`. The engine is not changed and an embedded graph logs as
before. Rows FL8 and FL9 read the log file.

`tests/headless/test_wave_fit_zoom_undo_1922.tcl` (new), registered in `hcases` and
`dcases` of `tests/run_regression.tcl` before `headless/test_no_untitled_litter`, with a
note in each list.

Three rows of older suites asserted what the rulings change, and were brought along:
`test_wave_grid.tcl` row GV17 (the model "holds the fit" after View > Fit: now it holds
no range; the leg "a zoom made after Fit survives Ctrl-G" is unchanged);
`test_wave_viewer.tcl` row G16 ("model x1 read back from the rect": now a blank X);
`test_wave_axis_zoom.tcl` row AX8 ("history_depth did not move (D-15: a zoom is view
state)": now one point more, with a teeth leg that the window moved).

`doc/claude/specs/waveform_viewer.md`: the bullet "Not steps" (pans only now), two new
paragraphs ("Every zoom is a step", "After Fit the axes are automatic"), and four
sentences that described the read-back. `doc/claude/specs/waveform_viewer_modes.md`: two
dated corrections under sections 17.4 and 18.4 (they said a zoom takes no viewer undo
point and that the engine's line is the drag's log).

`src/startup_quiz_bank.tcl`: `wv-zoom-undo` corrected (it said the box and Fit are not
steps), and a new question `wv-fit-auto`, kind `myth`, answer false ("Fit pins the axes"),
so the share of true answers that row A11 limits goes down, not up. The topic now has
three questions.

`doc/claude/issues/1922-...md` (stamp `ok (0 problems)`), and four lessons in
`doc/claude/TEST_LESSONS.md`.

## Red first

The suite against the viewer as committed (`g_red.tcl`: HEAD's `wave_viewer.tcl` sourced
over the changed one, the four new procs removed; logs `g_red.gopw.head_disp2.log`,
`...head_nogui2.log`, the suite as it ends). Display arm: 69 red, 22 green. Without a
display: 17 red, 2 green (FA0, FD9). Green on the committed viewer are the fixture rows
(FA0, FV0, FV1, FV9, FF0, FU0, FS0), the rows named teeth or control (FF2's second leg,
FU19, FU20, FU21's first leg), and legs that read only what the screen shows after a
gesture that worked before (the box's windows in FU1, FU6 and FU8; FF6 to FF8; FU2's
"both strips are automatic"; FU4's carry; a leg of FL3). FD9 (Fit on an unknown token)
was true before. Many FU and FL rows are also red there for a derived reason (they count
undo points), so each guard was shown by itself.

Each guard taken out by itself (`g_mut.tcl`, `g_mutrun.sh <M>`, logs `logs/mut.M*.log`),
display arm. The rows that turned red:

- M1 `fit`, the blank ends replaced by the old read-back: FF1 to FF6, FF9 to FF11, FU12,
  FU13, FU15.
- M2 `fit`, `drawn_refresh` out: FF7.
- M3 `fit`, no undo point: FU10 to FU15, FU12b, FU22 to FU25, FL1, FL3, FS2, FS3.
- M4 `fit`, the point of a Fit that changed nothing not given back: FU16 (FU16b, FU17,
  FU18 after it).
- M5 `fit`, no line: FU10, FU15, FL1 to FL3.
- M6 `fit`, "a range became automatic" out of the step test: FU15.
- M7 `btn3_filter`, `zoom_note` not asked: FU1 first, then most of FU, FL1 to FL3 and
  FS1 to FS3.
- M8 `strip_drag_release`, `zoom_note` not asked: FU6, FU7, FU22 to FU25, FL1.
- M9 `zoom_note`, the windows before the gesture not put beside the point: FD2, then
  FU2, FU3, FU5, FU7, FU9, FU26 and the rows that count on them. M16, those windows
  taken after the gesture: the same rows.
- M10 `zoom_note`, the burst not ended: FD5.
- M11 `zoom_note`, the "no window moved" test out: FD3, FD4, FD8c, FU17 to FU21, FL5 to
  FL7.
- M12 `zoom_to`, the check of the windows out: FD8, FD8b, FL6, FL7. On the first cut of
  the suite this break did not redden a row, it stalled the run (see New defects 1); the
  row that hands the door an end that is no number was moved to the band where the write
  is a recorder.
- M13 `zoom_note`, no line: FD1, FD4, FD6, FD8b, FU1, FU6, FU8, FL1 to FL4, FS1.
- M14 `fit`, the windows before not put beside the point: FU11, FU23 to FU25, FL3, FS3.
- M15 `fit`, the burst not ended: FU12b (added for it).
- M17 `strip_drag_release`, M18 `btn3_filter`, the view before the release not taken: as
  M8 and M7.
- M19 `zoom_moved`, numbers compared as strings: FP4.
- M20 `zoom_to`, the model written as well: FL2, FL4, FL7.
- M21 `fit`, the point not given back when the write bracket refuses: FU16b (FU17 and
  FU18 after it).
- M22 `strip_drag_release`, the engine's own line let through (run with `--logdir`): FL8
  and FL9.

- M23 `zoom_wins_ok`, two ends that are the same number let through: FP7 (run without
  a display; the check went in last).

`logs/mutall.txt` is the last sweep, M1 to M21 on the display arm and M22 with
`--logdir`, on the product and the suite as they stood before the last small change
(M23's check and its three cases in row FP7); the lists above are that sweep's.
`g_mutrun.sh NONE` (no break, `--logdir`) is ALL PASS, 93 checks. After a break's first
red row the rows that count undo points from the same fixture are red too; read the
first.

A harness fault of mine, cured: the first sweep of twenty mutations printed twenty empty
verdicts. `g_mut.tcl` did not parse, and the binary exits 0 on a script it cannot parse.
`g_mutrun.sh` now prints `NORESULT` when a log has no `RESULT:` line (TEST_LESSONS.md).

## Suites, last run of each after the last change to the product

Through `run_suites.sh`, default `SUITE_TIMEOUT`, no `TIMEOUT` in any run of these
(`logs/rs.final3_*.log`, `logs/rs.final4_*.log`; after the last small change, the check
for two equal ends in `wviewer::zoom_wins_ok`, `test_wave_grid`, the new suite,
`test_startup_quiz` and `test_issue_stamp` again on both arms, `logs/rs.final6_*.log`,
the same counts). Load average 9 to 10.6 at each reading.

| suite | display arm | no display |
|---|---|---|
| `test_wave_grid` | PASS, 762 checks | PASS, 508 |
| `test_wave_fit_zoom_undo_1922` | PASS, 91, one `skip:` (FL8 FL9, no action log) | PASS, 19, one `skip:` (the real viewer) |
| `test_wave_fit_zoom_undo_1922` with `--logdir` | PASS, 93 | |
| `test_wave_zoom_steps_1917` | PASS, 124 | PASS, 19 |
| `test_wave_axis_zoom` | PASS, 371 | PASS, 200 |
| `test_wave_undo_view_1781` | PASS, 50 | PASS, 8 |
| `test_ase_plot_difference_1727` | PASS, 209 | PASS, 53 |
| `test_wave_viewer` | PASS, 535 | PASS, 59 |
| `test_wave_trace_menu` | PASS, 407 | PASS, 71 |
| `test_wave_subwindows` | PASS, 610 | PASS, 302 |
| `test_wave_split_strip` | PASS, 223 | PASS, 80 |
| `test_wave_drag_preview` | PASS, 94 | PASS, 43 |
| `test_wave_axis_menu` | PASS, 69 | PASS, 29 |
| `test_wave_sigbrowser` | PASS, 373 | PASS, 154 |
| `test_wave_modes` | PASS, 489 | PASS, 212 |
| `test_wave_wheel_axis_1910` | PASS, 137 | PASS, 18 |
| `test_wave_sigbrowser_keys` | PASS, 49 | PASS, 25 |
| `test_startup_quiz` | PASS, 410 | PASS, 325 |
| `test_issue_stamp` | PASS, 102 | PASS, 102 |
| `test_suite_watchdog_1403` | PASS, 40 | PASS, 40 |
| `test_no_untitled_litter` | PASS, 21 | PASS, 21 |

(`test_undo_view_1781` in my task is `test_wave_undo_view_1781`; there is no suite of the
shorter name.)

The display arm with an action log open (`run_suites.sh --logdir`), which is how the
regression driver starts its display cases and the only arm on which the engine writes
its own lines (`logs/rs.final5_logdir.log`), all PASS: `test_wave_axis_zoom` 371,
`test_wave_zoom_steps_1917` 124, `test_wave_wheel_axis_1910` 137, `test_wave_modes` 489,
`test_wave_viewer` 538, `test_wave_grid` 762, `test_wave_undo_view_1781` 50,
`test_wave_subwindows` 610.

Driver-shaped (`g_t1.sh`, a copy of crew E's `e_t1.sh` writing into my folder, given an
absolute list path; `g_t1_h3.txt`, `g_t1_d3.txt`): started as the regression driver
starts a case, the suite is `T1-PASS` on both arms, 19 checks with one skip without a
display and 93 checks with none on the display (that arm has `--logdir`, so FL8 and FL9
run). No file of the tree is newer than the start, and the start folder and the log
folder gained nothing. `g_noguard.tcl` ran the suite with its `set ::autosave_backup 0`
line taken out, from `tests/` and from a lane folder: no autosave file either way. So the
line is there because the brief asks for it, not because the suite leaves a file without
it, and the suite is not in the `guarded` list of `test_no_untitled_litter`.

A graph embedded in a schematic: crew B's `v_p6_embedded.tcl` (boxes with and without
Shift and Alt and the five wheel chords on `.drw`) in the changed clone prints the same
32 lines as in crew B's log of the clone from before this stage
(`logs/v_p6_embedded.diff2`, empty). No file of the engine is in `git status`.

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
`git status --short --ignored | /usr/bin/grep '~'` in the clone: nothing.

## Not run, not measured

- `test_wave_markers` names `wviewer::fit` and `wviewer::strip_drag_release`. Under
  `run_suites.sh` it is `TIMEOUT` after 200 s on the display arm, as CLAUDE.md says it is
  (issue 1488); that is no red and no pass. So that the stall hides nothing of mine, the
  suite was run twice under a `timeout` of 230 s, once with the viewer as committed and
  once as changed (`g_markers.sh head`, `g_markers.sh new`): both stall at the same
  place after printing the same rows, 467 `ok` and 30 `FAIL` (rows MF2, MF7, MF8, MF9
  and MF10), line for line (`logs/markers.diff`, empty). What comes after the stall was
  not run on either.
- Tabs, Shared X turned on, a locked X axis, cursors on, ac and transient strips: no row
  of the new suite drives them. Its fixtures are dc strips, one subwindow and (band FS)
  two.
- The middle-button pan: the pans driven as controls are the two wheel pans.
- Real X events. Every gesture is `event generate` on a private display.
- A box or an axis drag while the viewer's context cannot be had: `wviewer::view_take`
  then answers nothing, the zoom is made by the engine as before, and it is no step (and,
  for the axis drag, the engine's own line is then written as before). By reading only.
- A typed `wviewer::zoom_to` in a log replayed into a viewer with another number of
  strips is refused (row FD8); what the rest of such a replay then does was not looked at.

## Decisions that are the user's

1. **The words of the log line and of the command.** Built: `wviewer::zoom_to <token>
   {<strip> {x1 <v> x2 <v> y1 <v> y2 <v>} ...}`, one line per box or drag, naming the
   strips and axes the zoom changed with the windows it ended on. It is a new command the
   user can type. Each box and each axis drag now shows one such line in the CIW pane.
2. **The engine's line for a drag over the axis numbers is no longer in the viewer's
   log.** Built: the viewer's line stands in its place. The other choice was to keep the
   engine's line as the replay and take the undo point by some other means; with both
   lines the replay is one step short.
3. **What makes a Fit a step.** Built: a window moved, or a range of the model became
   automatic. A Fit over a range set by hand that already is the whole wave changes
   nothing on screen and is a step (`u` brings the fixed range back). A Fit when
   everything is fitted and automatic is no step and no line. The other choice: every
   press of Fit is a step.
4. **What `u` after Fit gives back.** Built: what stood before: a range that was set comes
   back as set (a fixed range again), a box as that box, an automatic axis as automatic.
5. **`u` after a pan that follows a zoom** takes back that zoom, and the pan's window
   goes with it, because pans are not steps (the user's choice). Named so that it is
   known, not chosen here.

## New defects (none made by this change)

1. **A window with an infinite end on a graph's rect stalls the redraw.** Reproduce
   (`g_p2_nan.tcl`, `logs/g_p2_nan.gopw.log`): in a viewer with a strip on a loaded
   result, `xschem setprop -fast rect 2 0 x2 inf` inside `wviewer::with_edit`, then
   `xschem redraw`: the call does not come back (stopped by the outer `timeout` after 90
   s; the rect read `0.1 inf 1 2`). The engine's own gestures do not write such a window.
   `wviewer::zoom_to` refuses one. I did not look for other doors that hand a rect a
   range from outside, and did not try `nan`.
2. **`CLAUDE.md` of the clone is over its own limit** (`wc -c`: 40087, the file asks for
   less than 40,000). Reported by crew B as well; not touched.

Five emergency-save folders in `/tmp` were made by runs of mine that were stopped (the
stalled mutation, killed by its own pid; the stall probe; the three stalled runs of
`test_wave_markers`, ended by their `timeout`). Each is removed, by its own path as the
run's log names it; no folder newer than the start of this stage is left there.

## Time

Started 23:10, receipt closed 00:15 (machine time). Inside the box of 90 minutes.
