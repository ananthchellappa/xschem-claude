# Receipt — crew B, close: issue 1917 (the verifier's list)

Close agent of crew B, 2026-12-05, in `/home/analog/gopw` on top of the fix agent's
uncommitted work. Base build `/home/analog/gb15`, run and never edited. Probes and logs:
`/home/analog/gbs15/B/`, every file of mine prefixed `c_` (`c_rs.sh` runs suites through
`run_suites.sh`, `c_run.sh` runs one script through `gated_xschem.sh` on either build,
`c_mut.tcl` and `c_mutrun.sh` take one part of the change out, `c_p8_newdata.tcl` is the
verifier's real-load probe with every rewrite made new data; logs in `logs/c_*`).
Everything that ran xschem went through `nice -n 15 ionice -c 3 env -u DISPLAY
AUDIT_DISPLAY=private` and `run_suites.sh` or `gated_xschem.sh`, one at a time, never on
`:0`, `:99` or the user's screen. No C changed, nothing built. No commit, no full
regression, no sub-agent, no copy of the clone (the breaks were made in the running
xschem). Load average 8.7 to 9.3 at my readings; no `TIMEOUT`, `SUITE_TIMEOUT` left at its
default. Started 15:56, receipt closed 16:33 (machine time).

## A. A step on X leaves an automatic Y automatic (should, cured)

The cause: the `x` arm and the both-axes arm of `wviewer::wheel_zoom` and `wviewer::pan_x`
wrote the Y every strip of the subwindow showed into its model (the freeze called D7). It
was there because a blank Y is fitted again at the rebuild, over the X window on screen,
so without it Y jumps at every X step.

Changed in `src/wave_viewer.tcl`:

- `wviewer::wheel_zoom`: its `x` arm and both-axes arm write X alone into the model, and
  the Y of the pointed strip in the both-axes zoom (that gesture's own). The strips whose
  Y is not written are collected in `yshown`.
- `wviewer::pan_x`: X alone into the model; every strip it writes is in `yshown`.
- `wviewer::view_x_step` (new, pure): for those strips the `keep` entry handed to
  `wviewer::regenerate` names Y as the rect showed it, the X the model now holds, and
  `left`, the record of what each axis was last fitted or set to. X then counts as moved
  and Y as not, which is the state of a strip zoomed by the engine, and the rules already
  there do the rest (`wviewer::view_entries`, `wviewer::view_new_data`): the same data
  keeps Y as shown; new data fits Y again, over the X window that was kept; a Y the user
  dragged or set is still that Y.

Covers Ctrl-Shift-wheel, Ctrl-wheel in the plot and over the X numbers, the zoom keys and
View > Zoom In / Zoom Out (one proc), Shift-wheel and the Left and Right arrows.

Measured with the verifier's probes. `v_p5_defect1.tcl` in the clone
(`logs/c_v_p5_defect1.gopw.t2.log`): after one X step the model reads `{x x {} {}}` on both
strips and after the next result `y-shown={2.2 3.6} {2.2 3.6}`, where it read `{1 2} {1 2}`.
`c_p8_newdata.tcl` (the load a run uses, every rewrite new data) on both builds: clone
`2.2 3.6` after the X zoom and `2.2 4` after the X pan, base `1 2` both times.

The other two doors of the verifier's note 4, measured and not started:

- **View > Fit** writes four numbers into the model of every strip it fits. Another
  mechanism: the read-back is `wviewer::fit`'s own, on purpose; `wviewer::drawn_refresh`
  and what a saved session holds hang on it, and nine suites name the proc. Open 5 of the
  issue file, with the cure to weigh (Fit blanks the ends and lets the rebuild fit).
- **Box zoom, Y pan, next run** is not the Y pan. With the load forced to be new data a
  box zoom alone gives it, on both builds (`box-alone-next-run`: strip 0's Y `1 2` to
  `1.3 1.5`). It is the rule of issue 1733 for new data: a Y nobody moved is fitted to the
  new data inside the kept X window. The verifier's two lines differed because its probe
  rewrites the result file inside one second to the same size, and `wviewer::attach_stamp`
  then reads the same data (declared in the spec). Open 6.

## B. The real clock of a burst (should, cured)

Row ZA2, both arms: the real `wviewer::zoom_clock` is read once before the suite puts its
own in, and must be a whole number between two readings of `clock milliseconds` taken
around the call. No wait, no margin. The proof of the quiz question `wv-zoom-undo` now
names `wviewer::zoom_clock` in `wviewer::zoom_burst` and `clock milliseconds` in the proc.

## C. The `$T == 5` test in `wviewer::btn3_filter` (note, settled: kept)

Kept, with a sentence beside it: the press goes to the engine as it came. Shift with the
right button is a chord of the engine's own on a press (`handle_button_press()` selects
what is under the pointer and its nets when the press is not a graph's), and only a
release carries the reversed-axis test. Row ZB2 (new leg): what the engine is handed on
the press of a box held with Shift, `{1 1024}` for press and release.

## D. Row ZY3 through the load a run uses (done)

ZY3 moved to a band at the foot of the suite (ZN) whose next result is a result FILE
written again and handed to `wviewer::attach_raw`. `realrun` gives each run's file a time
of its own (`file mtime`) and every row asserts the load's own verdict
(`wviewer::attach_record`, key `same`): `{1 0}` for new data, `{1 1}` for the Direct
Plot's load of the same file.

## Rows added, `tests/headless/test_wave_zoom_steps_1917.tcl`

ZA2; one leg of ZB2; ZN0 (fixture on a file); ZY3; ZX1 (seven legs: the model after one X
zoom step, Y on screen, a Direct Plot's load, a second step and that load, the next run
with signals twice as high, the model after it); ZX2 (the X pan, two legs); ZX3 (the
both-axes zoom, `u` and `U`, the next run; three legs); ZX5 (control: a Y that was a fixed
range stays it); ZX6 (a Y dragged over the Y numbers is still known as moved; two legs).
"Shows the whole wave" is computed from the numbers the row wrote: the Y window holds the
smallest and the largest sample inside the X window shown and is at most twice their
distance high. There is no ZX4.

## Red first

The suite file with the base build, display arm
(`logs/c_test_wave_zoom_steps_1917.gb15.red_disp.log`): red there are ZA2 (the proc does
not exist), the new ZB2 leg (`{1 1025}`), ZY3, four legs of ZX1, both of ZX2, all three of
ZX3, both of ZX6. Green on the base build by design: ZN0, ZX5 (controls), and the three
ZX1 legs that hold what the freeze also gave (Y on screen does not move; the Direct
Plot's load moves nothing).

Each part taken out by itself in the running xschem (`c_mutrun.sh <C>`, logs
`logs/c_mut.C*.log`), first red row:

- C1 `zoom_clock` answering `clock seconds`: ZA2 (run without a display too).
- C2 `btn3_filter` without `$T == 5`: the ZB2 leg (`{0 1024}`).
- C3 `view_x_step` not carrying the Y tokens: ZB1 (eight legs), ZX1, ZX2, ZX3, ZX6.
- C4 `view_x_step` not naming X: ZX1 (the Direct Plot's load fits Y), ZX2, ZX3.
- C5 `view_x_step` without `left`: ZX1, ZX2, ZX3, ZX6.
- C6 `wheel_zoom` writing Y again: ZX1 (four), ZX3 (three), ZX6 (two).
- C7 `pan_x` writing Y again: ZX2 (two).
- C8 `wheel_zoom` carrying the pointed strip's Y as well: ZU5 and ZX3.
- C9 `pan_x` carrying nothing: ZX2.
- C10 `wheel_zoom` carrying nothing: ZB1, ZX1, ZX3, ZX6.

## An older row that asserted the defect

Row GZ6 of `tests/headless/test_ase_plot_difference_1727.tcl` (issue 1736) went red with
the cure: after four Ctrl-z presses on the top strip and a second run with other numbers
it asked for "the Y window it showed" on all three strips. For net a that window is the
fit of the first run (0.25 to 2) and cuts the second run's wave (0.5 to 3) off. Brought
along: every strip on the zoomed X window, the strip the zoom was made on also on its Y,
the two others holding the second run's own trace, and as teeth that the old window of
net a does not hold the new wave. The new leg with the base build: `{0 1 0}`
(`logs/c_test_ase_plot_difference_1727.gb15.red.log`). No other suite I ran moved.

## Suites, last run of each (through `run_suites.sh`, all PASS)

Display arm: `test_wave_grid` 762 (first), `test_wave_zoom_steps_1917` 124,
`test_wave_wheel_axis_1910` 137, `test_wave_axis_zoom` 370, `test_wave_subwindows` 609,
`test_wave_viewer` 536, `test_wave_cursor_crossdb` 93, `test_wave_trace_menu` 407,
`test_wave_axis_menu` 69, `test_wave_sigbrowser` 373, `test_wave_undo_view_1781` 50,
`test_wave_overlay_latest_1780` 801, `test_wave_snap` 106, `test_wave_drag_preview` 94,
`test_wave_reload_1766` 43, `test_startup_quiz` 406, `test_issue_stamp` 102,
`test_ase_plot_outputs` 295, `test_ase_plot_difference_1727` 209,
`test_wave_expr_reattach_1734` 76, `test_ase_replace_keeps_1765` 274, `test_wave_ac_axes`
67, `test_wave_add_graph_undo` 32, `test_wave_crossdb_trace` 130,
`test_wave_sigbrowser_panes` 115, `test_wave_tabs` 174, `test_wave_modes` 489,
`test_wave_split_strip` 223, `test_wave_clear_all` 76, `test_wave_empty_strips` 98,
`test_wave_hilight` 196, `test_sod_rect_toggle_1907` 36.

Without a display: `test_wave_grid` 508, `test_wave_zoom_steps_1917` 19 (one `skip:`, the
real viewer), `test_wave_wheel_axis_1910` 18, `test_wave_axis_zoom` 200,
`test_wave_subwindows` 302, `test_wave_viewer` 59, `test_wave_cursor_crossdb` 93,
`test_wave_trace_menu` 71, `test_wave_axis_menu` 29, `test_wave_sigbrowser` 154,
`test_wave_undo_view_1781` 8, `test_wave_overlay_latest_1780` 167, `test_wave_snap` 64,
`test_startup_quiz` 321, `test_issue_stamp` 102, `test_suite_watchdog_1403` 40,
`test_regression_concurrency_1476` 70, `test_ase_plot_difference_1727` 53,
`test_ase_plot_outputs` 131, `test_wave_expr_reattach_1734` 35.

The new suite: 124 on the display, four runs; 19 without, three runs.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`, `open=7`.

The verifier's probes run again in the clone (`logs/c_v_*.gopw.t2.log`), compared line by
line with its logs: `v_p10_undo_across_run` identical; `v_p1_items` identical but for
one line its fixture now prints;
`v_p5_defect1`, `v_p7_ypan_keeps_x`, `v_p4_uncovered` differ only where a model used to
hold `1 2` for a Y and now holds blanks, and where the next run now shows the fit;
`v_p8_real_newrun` the same plus one line that depends on the clock (above);
`v_p2_undo` differs in its saved-session lines (below).

## Other files

`doc/claude/issues/1917-...md` (a section for the close pass, the rows, the limits, Open 5
to 7, `open=7`); `doc/claude/specs/waveform_viewer.md` (a paragraph "A step on X leaves an
automatic Y automatic", the D7 bullet, rule R6); `src/startup_quiz_bank.tcl` (two clauses
in the proof of `wv-zoom-undo`; no question became wrong and none was added: the user
sees nothing new at the gesture); `tests/run_regression.tcl` (the two notes of the suite);
`doc/claude/TEST_LESSONS.md` (one entry in section 4: a result file written again inside
one second to the same size is the same data to the viewer).

## Not run, not measured

- `test_wave_markers` (issue 1488) and `test_wave_sigbrowser_keys` (stage D), as before.
- The suites that name only `wviewer::forget` or the saved session (`test_ase_plot`,
  `test_ase_persist`, `test_results_select`, the `test_wave_sigbrowser_03xx` family).
- Shared X on, two subwindows, a digital strip (`ypos1`, `ypos2` are carried as shown by
  `view_x_step`; no row has a digital strip), an empty strip in the subwindow: the older
  suites passed, no new row drives the X step there.
- A real wheel, a real key: every event is `event generate`.

## Decisions that are the user's

1. **What the next run shows after a zoom in X.** Built: every Y nobody zoomed is fitted
   to the new wave inside the X window that was kept, as it already was after a
   right-button box zoom. So with X zoomed in, a re-run changes the Y scale of those
   strips even when the waves are the same. Before, they stayed on the numbers of the run
   before (and showed nothing when the signals grew). The other choice: fit over the
   whole sweep. Open 6 of the issue file.
2. **What a saved session holds of an X zoom.** It now holds the X window and no Y for the
   strips nobody zoomed in Y, so a restore fits Y over that X window where it used to
   bring back the Y on screen at the save (`v_p2_undo.tcl`, line `F-restored`:
   `shown-same=0`). A box zoom was never saved at all.
3. **View > Fit** (Open 5): whether Fit should leave the axes automatic.
4. Unchanged and still the user's, kept in the issue file: whether an X pan is an undo
   step (Open 2), the right-button box writing no log line (Open 4), both buttons held
   with Alt (Open 7), and Open 1 and 3.

## New defects

None made by this change that I found. Two things on the base build as well, for the
driver to file or not:

1. View > Fit turns every axis it fits into a fixed range (Open 5; reproduce with
   `v_p5_defect1.tcl`, lines `View-Fit`).
2. `CLAUDE.md` of the clone is still 40087 characters, over its own limit (the fix agent's
   note; not touched).
