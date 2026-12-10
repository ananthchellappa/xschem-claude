# R11-R: the Waveform Viewer's zoom and Axes form (issues 2141, 2142, 2143)

Builder's receipt, eleventh round, item R. Copy `/home/analog/g11r` at `c06c62266` (the round's
trunk); probes, logs and the rehearsal in `/home/analog/gbs15/R11/R/`. Nothing committed.

**Procs and C functions changed or added (full names):**

- `graph_x_hand()` (new, `src/draw.c`), `graph_rect_logx()` (new, `src/draw.c`), both declared in
  `src/xschem.h`
- `graph_axis_zoom()` (`src/draw.c`): the X arm's loop
- `waves_put_x()` (new, static, `src/callback.c`)
- `waves_callback()` (`src/callback.c`): every X write of its loop over the graphs, nothing else
- `wviewer::form_strip`, `wviewer::worked_strip`, `wviewer::strip_worked` (new,
  `src/wave_viewer.tcl`); the array `wviewer::worked`
- `wviewer::axes_dialog` (one line), `wviewer::add_trace_dialog` (two lines)
- the doors that record the strip worked on, one call of `wviewer::strip_worked` each:
  `wviewer::strip_drag_press`, `wviewer::btn3_filter`, `wviewer::btn2_filter`, `wviewer::wheel`,
  `wviewer::axis_menu_post`, `wviewer::add_graph`, `wviewer::new_subwin`; the record kept right
  by `wviewer::delete_items` and `wviewer::move_strip`, dropped by `wviewer::tab_drop_transients`
  and at the window's close (beside `unset target($token)`)
- `src/startup_quiz_bank.tcl`: `wv-zoom-on-log-strip-other-strips` (topic `Waveform viewer Log X`,
  new), `wv-forms-open-on-strip-worked-on-last` (topic `Waveform viewer forms`, new)
- suites: `tests/headless/test_wave_zoom_other_scale_2141.tcl` (new),
  `tests/headless/test_wave_axes_form_strip_2142.tcl` (new), rows `CV5a` to `CV5d R2143` of
  `tests/headless/test_wave_axis_zoom.tcl` in place of row `CV5`; `tests/run_regression.tcl` (two
  lines in each list, before `test_no_untitled_litter`); the Axes helpers of nine older suite
  files and four rows of `test_wave_fit_zoom_undo_1922.tcl` (section `## Join`, "the rule the
  card replaces")

## What is built

### Issue 2141 (card `right-button-zoom-on-a-logarithmic-strip-…`, `convert`): built

**Today, measured first** on the unrepaired code in my copy (`logs/before_2141_disp.txt`, 16 rows
red): as the card says. A right-button box on the logarithmic strip of three left the two linear
strips on the box's powers (not inside the run's 0 .. 10 ns); the mirror left the logarithmic
strip on the seconds as powers; Shared X on or off; and the apply of the drag over the X numbers
(`xschem graph_axis_zoom`) the same. A probe after the first cut (`logs/p_mmb_after.txt`) showed
the SAME fault at the pan with the middle button inside a strip: `{-23.413753 -21.811693}` on all
three strips, the linear ones too.

**Cause.** The two ends of an X window are the values on a linear X and their powers of ten on a
logarithmic one. In the loop over the graphs of `waves_callback()` every graph that shares the
master's X (`graph_shares_x()`) is given the MASTER'S new window (the loop sets `gr->gx1/gx2` to
the master's before each arm), the numbers as they are; `graph_axis_zoom()` did the same with its
`lo`, `hi`.

**Cure.** One conversion, `graph_x_hand(from, to, &x1, &x2)` in `src/draw.c`: the span as a graph
of the other scale stores it, or 0 when that graph has no place for it (an end of zero or less
going to a logarithmic X, a power no number holds going to a linear one, two ends that come out
as one number): then that graph keeps its window. A graph's scale is read off its rect
(`graph_rect_logx()`), not from the scratch `Graph_ctx`: `setup_graph_data()` parses `logx` below
its off-screen early return. `waves_put_x()` in `src/callback.c` is now the ONE write of an X
window in the loop (eleven arms of the engine: the middle-button pan, the middle-button drag
under the X axis, the right-button box, and four wheel arms and four arrow keys); `graph_axis_zoom()`
converts per graph. Graphs of one scale get the numbers exactly as before (the helper returns at
once). An end that is not a finite number is handed to no graph of the other scale, in either
direction.

**Which of the eleven arms the Waveforms window reaches: three** (the pan, the drag under the X
axis, the box), plus `graph_axis_zoom()` (the drag over the X numbers). The four wheel arms and the
four arrow keys of the engine are reached only ON A GRAPH EMBEDDED IN A SCHEMATIC: the Waveforms
window binds its wheel and its arrow keys itself (`wviewer::wheel`, `wviewer::pan_x`,
`wviewer::wheel_zoom`), that Tcl is not changed, and there a logarithmic and a linear strip still
step each by a share of its own window (defect card D3, older, not built).

**Wider than the card names, on purpose** (COMMON: siblings with one cause in one pass): the card
names the right-button zoom. Cured with it, because they are the same line of code and the next
gesture would have put the strip back on the powers: the pan, the drag under the X axis, the drag
over the X numbers, and, on graphs embedded in a schematic only, the engine's arrow keys and
wheel. Confirm card C2 below. **Not cured: the wheel and the arrow keys of the Waveforms window**
(card D3).

### Issue 2142 (card `graph-axes-form-opens-on-the-first-strip-…`, `last`): built, both forms on the strip worked on last

**Today, measured first** on the unrepaired Tcl (`logs/before_2142_logdir.txt`, 10 rows red): with
three strips `Axes...` opens on `0`, `Add Trace...` on `2`; a range typed without a look at the
box lands on the first strip. The card's "as `Add Trace` does" was half right:
`wviewer::add_trace_dialog` opened on the LAST strip of the stack, whatever strip the hand was on.

**Built**: ONE rule for the two forms, `wviewer::form_strip`: the strip WORKED ON LAST, and with no
such strip the last strip of the stack. A strip is worked on by a press of the left, the right or
the middle button in it, a wheel notch (or an arrow key) over it, its axis menu, and by being made
(Graph > `Add Graph`, Graph > `New SubWin`). One record per Waveforms window
(`wviewer::worked_strip`, written by `wviewer::strip_worked`): the strip's index and the count of
strips it was taken in. It follows its strip through a delete of another strip and a reorder,
goes when its own strip is deleted and at a tab switch, and answers only while the stack still
has the count it was taken in (a split, a closed sub-window, a plot that makes strips, an undo
that changes the count leave no record, never an index that may name another strip). It is not
the marked target strip, which only a left press moves. Nothing of it is logged or saved. The box
`Graph:` stays and names the strip the form writes.

**`Add Trace...` follows the same rule**: after work on an upper strip it opens there (before the
round: always on the last strip of the stack). No suite of another item's ground turned for it
(`### Repair pass 1`).

**In the card's own steps and in a fresh viewer nothing differs from the first cut of this item**:
the strip Graph > `Add Graph` made is the strip worked on last and, in a tab of one sub-window,
the last of the stack. In a tab of several sub-windows the forms now open on the strip `Add Graph`
made (the bottom of the target's sub-window), not on the last strip of the tab.

### Issue 2143 (card `a-check-of-the-waveform-viewers-wheel-zoom-…`, `fix`): built, the suite only

Row `CV5` of `test_wave_axis_zoom` is replaced by `CV5a` to `CV5d R2143`: the clock of a burst
set by hand (`wviewer::zoom_clock` stood in, as the suites of 1917 and 1922 do, and given back
after the rows): a notch alone takes one step; a notch 499 ms after another takes none and did
zoom; a notch 500 ms after that takes one; the viewer's own clock is back. No product code.

Proof, with four scratch copies of the suite (made in `tests/headless/`, run, removed;
`logs/scratch_2143_s1.txt` to `_s4.txt`):

| copy | what it changes | verdict |
|---|---|---|
| s1 | the OLD suite, `after 700` before row CV5's notch (what a loaded machine does) | `CV5 … -> {5 0} (exp {4 0})`: the port's P1, reproduced at will |
| s2 | the NEW suite, `after 700` before each of the three notches | ALL PASS (374 checks) |
| s3 | the NEW suite, `set ::wviewer::zoom_gap 0` (the product's half second taken out, in the suite's process) | `CV5b` red (`{6 0}` for `{5 0}`), `CV5c` red |
| s4 | the NEW suite, `set ::wviewer::zoom_gap 5000` | `CV5c` red (`0` for `1`) |

Beside a busy loop of my own (one `tclsh`, `nice -n 19`, ended by its own `timeout 45`):
`run_suites.sh -n 3 test_wave_axis_zoom` 3/3, 374 checks each (`logs/busy3_axis_zoom_disp.txt`).

## Rows and how each was seen red

- `test_wave_zoom_other_scale_2141`: bands `R2141-A` (both arms: the typed door on three graphs
  of a sheet in memory), `R2141-B` (display: two graphs embedded in a sheet; the four arrow keys
  and the four wheel arms with the pointer in the logarithmic graph, then the same eight with
  the pointer in the linear one), `R2141-1` to `-9`
  (display, the real viewer: the card, the mirror, Shared X on with the window dragged larger,
  `u`/`U`, a box that begins below zero, the X-numbers apply, the user's Log X strip first under
  Shared X (issue 2082's state), the pan both ways, the drag under the X axis of a linear strip
  with the span itself asserted), `R2141-10` (a pan across time zero: the logarithmic strip
  stands on a window it had before), `R2141-11` (the mirror state: an AC result whose first strip
  the user put on Linear X, Shared X on, six gestures of the engine), `R2141-L`
  (`--logdir`: the line, its replay, a line of before). Band `R2141-B` drives a SHEET; no row
  drives the wheel or the arrow keys of the Waveforms window on strips of two scales (card D3).
  Red: 16 rows on the unrepaired code (`logs/before_2141_disp.txt`); the rows added after that
  run (bands B, 8, 9, L) with the conversion switched off in `graph_x_hand()` (one line `return
  1;`, rebuilt, run with `--logdir`, restored, rebuilt): 29 rows red, among them all nine of band
  B, `R2141-8` twice, `R2141-9`, `R2141-L1` (`logs/break_2141_logdir.txt`); and once more for the
  eight way-back rows of band B, written last: 35 rows red on the display arm, those eight among
  them (`logs/break2_2141_disp.txt`). Rows that stay green
  either way and say so: `R2141-4` (`u`/`U`), the second row of `R2141-1` (one step, nothing
  said), `R2141-L2`, `R2141-L3`.
- `test_wave_axes_form_strip_2142`: `F2142-A` (both arms), `F2142-1` to `-6` (display: the card,
  the box stays, a strip removed and added since, one strip, a second tab, a tab of two
  sub-windows), `F2142-W` (the strip worked on last, for both forms, in a viewer of two and of
  three strips: a left click, a right-button box, a middle-button pan, a wheel notch and the axis
  menu posted at a pixel of the X numbers, on each strip in turn; the mark is another thing; a
  strip made), `F2142-D` (the record through a delete of the strip itself, of a strip above it
  and of another strip, a reorder, a tab switch, an undo that changes the count, a second
  viewer, a viewer closed), `F2142-L` (`--logdir`). Red: 10 rows on the unrepaired
  `src/wave_viewer.tcl` in the first pass (`logs/before_2142_logdir.txt`); the rows of the rule
  "worked on last" on the first cut of this item (its `src/wave_viewer.tcl` in place for one run,
  then the new one back and compared): 24 rows red (`logs/arm_p1_before_2142.txt`).
- `test_wave_axis_zoom` `CV5a` to `CV5d`: the table above.

## What I ran (one suite at a time, each start behind the guard, `nice -n 15 ionice -c 3`, `env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh [--nogui|--logdir] <suite>`)

**The table below is the first pass's** (before the repair pass; the figures after the last change of all are in `### Repair pass 1` at the end of this section). Checks that passed per arm (a number is `RESULT: ALL PASS (<n> checks)`); the verdict lines are in `/home/analog/gbs15/R11/R/logs/arm_n1.txt` (`--nogui`), `arm_d1.txt` and `arm_d2.txt` (display), `arm_l1.txt` (`--logdir`), and `arm_n3.txt`, `arm_d3.txt`, `arm_l3.txt`, then `arm_n4.txt`, `arm_d4.txt`, `arm_l4.txt` (the runs after the last corrections and after the last rows, on the binary built last: my suite of issue 2142 with one more row, `test_startup_quiz` after the wording of a question, `test_wave_grid` after a comment in `src/wave_viewer.tcl`; the figures below are the later ones), each suite's whole output in the folders of those names. The list is the family of the brief, my two suites, every suite that names a proc, a function or a gesture I changed (a grep of `tests/headless` for `axes_dialog`, `add_trace_dialog`, `graph_axis_zoom`, `wave_xy_lib`, the right-button and middle-button events), and the fences. `--logdir` was run for the family, the suites I added or changed and the fences.

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_wave_axis_zoom` | 200 | 374 | 374 |
| `test_wave_zoom_steps_1917` | 19 | 125 | 125 |
| `test_wave_fit_zoom_undo_1922` | 40 | 161 | 164 |
| `test_wave_sharedx_user_strip_2082` | 9 | 34 | 34 |
| `test_wave_typed_x_kept_2083` | 5 | 27 | 27 |
| `test_wave_y_zoom_at_follow_2084` | 4 | 18 | 18 |
| `test_wave_log_strip_own_x_2073` | 5 | 14 | 14 |
| `test_wave_made_strip_x_2027` | 9 | 22 | 22 |
| `test_wave_axis_menu` | 29 | 69 | 69 |
| `test_wave_axis_undo_and_follow_1971` | 30 | 68 | 68 |
| `test_wave_noise_log_x_2024` | 11 | 26 | 26 |
| `test_wave_zoom_other_scale_2141` | 8 | 54 | 57 |
| `test_wave_axes_form_strip_2142` | 2 | 22 | 25 |
| `test_wave_undo_follows_view_2085` | 10 | 33 | 33 |
| `test_results_select_is_logged_2120` | 7 | 7 | 11 |
| `test_phase_own_strip_2022` | 24 | 45 | 45 |
| `test_wave_axes_dialog_1927` | 77 | 221 | 221 |
| `test_wave_empty_strip_and_undo_1945` | 29 | 70 | 70 |
| `test_wave_follow_at_reload_1987` | 5 | 36 | 36 |
| `test_wave_grid` | 520 | 774 | 774 |
| `test_wave_split_keeps_axis_kind_1942` | 26 | 79 | 79 |
| `test_wave_viewer` | 59 | 535 | not run |
| `test_wave_sigsearch` | 146 | 250 | not run |
| `test_wave_subwindows` | 302 | 610 | not run |
| `test_issue_stamp` | 102 | 102 | 102 |
| `test_home_isolation` | 123 | 123 | 123 |
| `test_startup_quiz` | 615 | 700 | 700 |
| `test_ase_saved_results_1705` | 79 | 92 | 92 |
| `test_registered_banner_1626` | 10 | 10 | 10 |
| `test_no_untitled_litter` | 21 | 21 | 21 |
| `test_ase_plot_outputs` | 131 | 295 | not run |
| `test_ase_replace_keeps_1765` | 78 | 274 | not run |
| `test_rdw_keys_1245` | skips itself (needs a display) | 106 | not run |
| `test_reload_row_with_no_curve_2021` | 19 | 63 | not run |
| `test_wave_hilight` | 139 | 196 | not run |
| `test_wave_overlay_latest_1780` | 167 | 801 | not run |
| `test_wave_reload_1766` | 8 | 43 | not run |
| `test_wave_sigbrowser` | 154 | 373 | not run |
| `test_wave_sigbrowser_digital` | 26 | 82 | not run |
| `test_wave_split_strip` | 80 | 223 | not run |
| `test_wave_trace_menu` | 71 | 407 | not run |
| `test_wave_undo_view_1781` | 8 | 50 | not run |
| `test_wave_wheel_axis_1910` | 18 | 137 | not run |
| `test_ase_simchoice_1395` | 31 | not run | not run |

**Red:** nothing, on any arm. `test_rdw_keys_1245` skips itself whole without a display (`RESULT: SKIP (needs Tk/X ...)`): a display-only suite, nothing ran there.

`test_wave_fit_zoom_undo_1922` was red on the display arm in the first batch (rows FX3 and FX6, 159 passed): those rows opened Graph > `Axes...` and typed for the first strip without picking it. Turned (section `## Join`), run again: the figure above.
`test_wave_markers` was NOT run: it times out under `run_suites.sh` on either display (issue 1488, older).

**`skip:` lines, each read** (a row nobody ran on that arm):
- --nogui, `test_wave_zoom_steps_1917`: ZB* ZY* ZU* ZN* ZX* -- the real viewer needs a display (rows ZV0, ZV1, ZB0 to ZB6, ZY1 to ZY5, ZU0 to ZU12, ZN0 and ZX1 to ZX6 did not run on this arm
- --nogui, `test_wave_fit_zoom_undo_1922`: FV* FF* FU* FL* FS* -- the real viewer needs a display (rows FV0, FV1, FV9, FF0 to FF11, FU0 to FU31, FL1 to FL12, FX1 to FX16, FS0 to FS3 and FT0 to 
- --nogui, `test_wave_sharedx_user_strip_2082`: V2082-3 to V2082-10 need a display (the real viewer, Graph > Axes..., a real Ctrl-R)
- --nogui, `test_wave_typed_x_kept_2083`: V2083-2 to V2083-6 need a display (the real viewer, Graph > Axes..., a run's plot)
- --nogui, `test_wave_y_zoom_at_follow_2084`: V2084-2 to V2084-6 need a display (the real viewer, a right-button box, a real Ctrl-R)
- --nogui, `test_wave_log_strip_own_x_2073`: S2073-3 to S2073-8 need a display (the real viewer: the X window drawn on a strip, a real Ctrl-R, the axis menu)
- --nogui, `test_wave_made_strip_x_2027`: MS4 to MS9 need a display (the real viewer, Graph > Axes..., a real Ctrl-R)
- --nogui, `test_wave_axis_undo_and_follow_1971`: AM* SL* UD* YD* FD* WK* -- no display: the rows drive the real viewer, its menus, a drag and the keys u and U (run_suites.sh test_wave_axis_undo_and_f
- --nogui, `test_wave_noise_log_x_2024`: NX4 to NX8 need a display (the real viewer, a real Ctrl-R, the axis menu)
- --nogui, `test_wave_zoom_other_scale_2141`: R2141-B needs a display (the engine takes no graph gesture without one)
- --nogui, `test_wave_zoom_other_scale_2141`: R2141-1 to R2141-9 need a display (the real viewer, a right-button drag)
- --nogui, `test_wave_zoom_other_scale_2141`: R2141-L rows need a display (the real viewer, a right-button drag)
- --nogui, `test_wave_axes_form_strip_2142`: F2142-1 to F2142-5 need a display (the real viewer and its two forms)
- --nogui, `test_wave_axes_form_strip_2142`: F2142-L rows need a display (the real viewer and its Axes form)
- --nogui, `test_wave_axes_form_strip_2142`: F2142-1 to F2142-5 need a display (the real viewer and its two forms)
- --nogui, `test_wave_axes_form_strip_2142`: F2142-L rows need a display (the real viewer and its Axes form)
- --nogui, `test_wave_undo_follows_view_2085`: V2085-2 to V2085-5 need a display (the real viewer, a right-button box, real keys)
- --nogui, `test_results_select_is_logged_2120`: F2120-V rows need a display (the real viewer, its keys)
- --nogui, `test_phase_own_strip_2022`: OS3, OS9, OS10, OS11, OS16, OS17, OS18, OS21, OS22 and the New Win half of OS13 need a display (the real viewer: the Y window drawn, a real Ctrl-R, u 
- --nogui, `test_wave_axes_dialog_1927`: AV* AX* AZ1 LX* SX* -- no display: the rows drive the real viewer's Axes dialog (run_suites.sh test_wave_axes_dialog_1927 without --nogui)
- --nogui, `test_wave_empty_strip_and_undo_1945`: TD* TU* TR* TA* AZ1 -- no display: the rows drive the real viewer, its menus, a drag and the keys u and U (run_suites.sh test_wave_empty_strip_and_und
- --nogui, `test_wave_follow_at_reload_1987`: FV1 to FV15 need a display (the real viewer, a real Ctrl-R, the axis menu, Graph > Axes...)
- --nogui, `test_wave_split_keeps_axis_kind_1942`: SD* FD* RP* AZ1 -- no display: the rows drive the real viewer, its menus and its Axes dialog (run_suites.sh test_wave_split_keeps_axis_kind_1942 witho
- --nogui, `test_no_untitled_litter`: G1 no registered case left an autosave file in the startup directory -- not started by tests/run_regression.tcl (startup directory /home/analog/g11r/t
- --nogui, `test_ase_replace_keeps_1765`: RK1 RK2 RK3 RK4 RK5 RK6 RK7 RK8 RK9 RK10 RK11 RK12 RK13 RK14 RK15 RK16 RK17 RK18 RK19 RK20 RK21 RK22 RK23 RK24 RK25 RK26 RK27 RK28 RK31 need a display
- --nogui, `test_reload_row_with_no_curve_2021`: RN4 to RN11, RN13 to RN17, RN19 and RN20 need a display (the real viewer and a real Ctrl-R on its canvas, the session window's cells)
- --nogui, `test_wave_overlay_latest_1780`: OV1 to OV38 need a display (no Tk on this arm)
- --nogui, `test_wave_reload_1766`: RL1 RL2 RL3 RL4 RL5 RL6 RL7 RL8 RL9 RL10 RL11 RL12 need a display (no Tk on this arm)
- --nogui, `test_wave_undo_view_1781`: RY0 to RY11 need a display (no Tk on this arm)
- --nogui, `test_wave_wheel_axis_1910`: WA* WK* WL* WR* -- the real viewer needs a display (rows WA0 to WA21, WK0 to WK4, WL0 to WL2 and WR1 to WR5 did not run on this arm)
- display, `test_wave_fit_zoom_undo_1922`: FL8 FL9 FL12 -- no action log is open in this run (started with --nolog); the rows read the session's log file and replay it (run_suites.sh --logdir t
- display, `test_wave_fit_zoom_undo_1922`: FL8 FL9 FL12 -- no action log is open in this run (started with --nolog); the rows read the session's log file and replay it (run_suites.sh --logdir t
- display, `test_wave_zoom_other_scale_2141`: R2141-L rows -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression
- display, `test_wave_axes_form_strip_2142`: F2142-L rows -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression
- display, `test_wave_axes_form_strip_2142`: F2142-L rows -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression
- display, `test_results_select_is_logged_2120`: F2120-V rows -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression
- display, `test_no_untitled_litter`: G1 no registered case left an autosave file in the startup directory -- not started by tests/run_regression.tcl (startup directory /home/analog/g11r/t
- --logdir, `test_no_untitled_litter`: G1 no registered case left an autosave file in the startup directory -- not started by tests/run_regression.tcl (startup directory /home/analog/g11r/t

**The guard:** it never made me wait (it printed no line in any run).

### Repair pass 1

After the second reading (`/home/analog/gbs15/driver/verify11_R.md`), by the rulings
`/home/analog/gbs15/R11/rulings11_R1.md`. First `date` of the pass 13:01:18, the last run ended
13:31:06 (10 December 2026). Logs `logs/arm_p1_*.txt` with each suite's whole output in the
folders of those names.

**Built.**

- **R1, both forms open on the strip worked on last** (`wviewer::form_strip`,
  `wviewer::worked_strip`, `wviewer::strip_worked`; section `## What is built`). `Add Trace...`
  follows. Confirm card C4 (the open card O1 is gone).
- **R4, one test more in `graph_x_hand()`**: an end that is not a finite number is handed to no
  graph of the other scale, in either direction.
- **R5, rows**: `R2141-9` asserts the span itself; `R2141-11` is the mirror state.
- **R3, one row** (`R2141-10`) and card C1 in full. Nothing built.
- **R2, R7: cards only** (D3, D4, D5; D1 and D2 stay). The papers no longer read as if the
  viewer's wheel were cured: confirm card C2, the tip's `why`, the count of arms in `## What is
  built`, the names of band `R2141-B`'s rows ("ON A SHEET") and the suite's header.
- **R6, papers**: issue 2141's `## Open` holds its five cards and its stamp says `open=5`; issue
  2142's holds three (`open=3`); one line each in issues 1930 and 1942; `## Join` names the place
  of the two C functions and the bullet of `doc/claude/TEST_LESSONS.md`.

**Rows red before and green after.**

| rows | red | green |
|---|---|---|
| `F2142-W` (its 15 rows on a strip that is not the last one), `F2142-D` (6 rows), `F2142-5` (the tab switch), `F2142-6`, `F2142-A` (the record of no viewer) | 24 rows red with the first cut's `src/wave_viewer.tcl` in place for one run, display arm (`arm_p1_before_2142.txt`: 24 failed, 40 passed); the new file copied back and compared | 64 on the display arm, 67 with `--logdir` |
| `R2141-A`, the row of `inf` | red on the binary built before the change of `graph_x_hand()` (`arm_p1_before_2141.txt`: the logarithmic graph did not keep its window) | green after the rebuild (`logs/make_p1.txt`, no warning) |
| `R2141-9` | as first written in this pass it dragged under the LOGARITHMIC strip after a box: all three strips agreed on one empty span (1.6e-23 s to 5.8e-23 s, defect D2) and the row was RED (`{ok 1 {1 1 1} {0 0 0}}`, same file), where the first pass's row was green on that state; a scratch copy with no box before the drag was red the same way | pointed at the first, linear strip (a real span on every strip): green |
| `R2141-10`, `R2141-11` | hold what the first cut already did: green before and after this pass (not seen red) | green |

**`Add Trace...` and the suites of other grounds.** A grep of `tests/` for `add_trace_dialog`,
`wvadd`, `send_to_add_trace`, `add_trace_ok`: `test_wave_viewer` (three opens; it picks its strip
in the box), `test_wave_subwindows` (four opens; it picks its strip), `test_wave_sigsearch` (six
opens; rows `AT03` and `MS00` read the box of a viewer of two strips with no press before: `1`,
the last strip, as before), `test_wave_sigbrowser_digital` (nine opens, the box not read),
`test_wave_sigbrowser` (three, not read), `test_wave_add_graph_undo` and
`test_wave_sigbrowser_sea` (they name the form only). `test_wave_grid` and
`test_ase_plot_outputs` do not open the form. None presses an upper strip and then opens the
form unpicked. Each run on the display arm after the change: **all green, no row turned, in any
suite of another ground.**

**The suites after my last change** (the last edit of a source or a suite: 13:16:22, the tip's
`why` shortened to its budget; the binary: 13:15:31, of the final `src/draw.c`):

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_wave_zoom_other_scale_2141` | 9 | 62 | 65 |
| `test_wave_axes_form_strip_2142` | 3 | 64 | 67 |
| `test_wave_axis_zoom` | 200 | 374 | 374 |
| `test_startup_quiz` | 615 | 700 | 700 |
| `test_issue_stamp` | 102 | 102 | 102 |

The viewer's family on the display arm, all green (`arm_p1_d.txt`, 44 suites, none red):
`test_wave_zoom_steps_1917` 125, `test_wave_fit_zoom_undo_1922` 161, `test_wave_wheel_axis_1910`
137, `test_wave_sharedx_user_strip_2082` 34, `test_wave_typed_x_kept_2083` 27,
`test_wave_y_zoom_at_follow_2084` 18, `test_wave_log_strip_own_x_2073` 14,
`test_wave_made_strip_x_2027` 22, `test_wave_axis_menu` 69, `test_wave_axis_undo_and_follow_1971`
68, `test_wave_noise_log_x_2024` 26, `test_wave_undo_follows_view_2085` 33,
`test_wave_undo_view_1781` 50, `test_results_select_is_logged_2120` 7, `test_phase_own_strip_2022`
45, `test_wave_axes_dialog_1927` 221, `test_wave_follow_at_reload_1987` 36,
`test_wave_split_keeps_axis_kind_1942` 79, `test_wave_split_strip` 223, `test_wave_trace_menu`
407, `test_wave_hilight` 196, `test_wave_reload_1766` 43, `test_reload_row_with_no_curve_2021` 63,
`test_wave_add_graph_undo` 32, `test_wave_sigbrowser_sea` 79, `test_rdw_keys_1245` 106,
`test_ase_replace_keeps_1765` 274, `test_ase_saved_results_1705` 92, `test_wave_viewer` 535,
`test_wave_sigsearch` 250, `test_wave_subwindows` 610, `test_wave_sigbrowser` 373,
`test_wave_sigbrowser_digital` 82, `test_wave_grid` 774, `test_wave_overlay_latest_1780` 801,
`test_wave_empty_strip_and_undo_1945` 70, `test_home_isolation` 123,
`test_registered_banner_1626` 10, `test_no_untitled_litter` 21. `test_ase_plot_outputs` 295 on
the display arm, run after the change of `src/wave_viewer.tcl` and before the rebuild
(`arm_p1_b.txt`). `test_startup_quiz` was red once on `--nogui` in this pass (row A9: the tip's
`why` was 500 characters for a budget of 420); shortened, run again: the figure above.
With the session log on (`arm_p1_l2.txt`, after the last change of all, a word in issue 2141's file included): `test_wave_fit_zoom_undo_1922` 164, `test_wave_zoom_steps_1917` 125, `test_results_select_is_logged_2120` 11, `test_wave_sharedx_user_strip_2082` 34, `test_wave_axes_dialog_1927` 221 (the record of the strip worked on writes no line: the rows of the session log are as they were). `tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`. `check_lists.tcl`: 424 and 386
entries, no duplicate, the last entry last; the bank complete, 418 questions.

**The looks as typed, at 1366x768, after the last change** (`reh/sc/R3.tcl`, record
`reh/logs/R3_1366.txt`, pictures `reh/shots/R3_1366_R3_s2.png` to `_s6.png`; the user's start
line on a scratch workarea, one simulation; no `PROBE-ERR`):

- **L1**: step 3, the drag inside the logarithmic strip: the first strip reads X 16.87 ps to
  646.1 ps with its two curves, the logarithmic strip the powers -10.77 to -9.19. Step 4, `u`:
  both back on the whole run. Step 5, the drag inside the first strip: 24.54 ns to 56.21 ns,
  the logarithmic strip -7.61 to -7.25. As the card says.
- **L2 (a)** after step 2: Graph > `Axes...` reads `1` of `0 1`, `Log X` ticked, the form at
  `492x232+872+511`, its buttons ending at y=757 of 768: in view. Right after Graph >
  `Add Graph`, `Add Trace...` opens on `1` too.
- **L2 (b)** after step 5: Graph > `Axes...` reads `0`, `Log X` not ticked, the X fields
  `2.4540768e-08` and `5.6205631e-08` (the drag's span); Graph > `Add Trace...` reads `0`. The
  marked target strip was `0` throughout.
- **The state of the tenth round's cards** (`## Join`): after a box on the second strip, a REAL
  right click on the X numbers of the FIRST strip (press and release at 111,283; the axis menu
  came up mapped; `Log X` picked), Graph > `Axes...` with no pick: the box reads `0`. And the
  strip made by Graph > `Add Graph` with `Log X` on it: `1` (L2 a). Not rehearsed: the two steps
  that need a pick (the second strip after a third is added; the first strip after a plot by
  `~`): by the rule and rows `F2142-W` ("a strip MADE") and `F2142-4`/`-5` (no record: the last
  strip).

**The guard** never made me wait in this pass (no `ok_to_run: waited` line in any log).

**About the runs of this pass.** One build. Every suite and the rehearsal behind the guard, niced,
one at a time, on a private display. No `kill`, `pkill`, `killall`; no task stopped. Two
temporary states, both put back: the first cut's `src/wave_viewer.tcl` in place for one run (the
new one copied back and compared, `RESTORED`), and three scratch copies of my suite of issue 2141
in `tests/headless/` (`test_s9_empty_strips`, `test_s9_probe` twice), each run once and removed.
**A slip:** three times a `tclsh` that only read a file to ask `info complete` (under a second
each, no xschem, not behind the guard) ran in the foreground while the batch of suites ran in
the background. **A wrong step of mine, seen and corrected in the pass:** `R2141-9` was first
pointed at the logarithmic strip after a box, which I took for a real span; it is defect D2 from
any window (measured, `arm_p1_probe9b`), and card D2 says so now.

## Join

- **`waves_callback()` in `src/callback.c`**: by `git log -L` no committed unit of this round
  changed it. My hunks: a new static function `waves_put_x()` right above it, and in its loop
  `for(i=0; i< xctx->rects[GRIDLAYER]; ++i)` every pair of lines
  `my_strdup(… subst_token(r->prop_ptr, "x1", dtoa(xx1)))` / `… "x2", dtoa(xx2))` followed by
  `need_redraw = 1;` is now the one line `if(waves_put_x(i, xx1, xx2)) need_redraw = 1;` (eleven
  places). A branch that adds an X write to that loop writes through `waves_put_x()`. The quiz
  proof of `wv-zoom-on-log-strip-other-strips` quotes that line and two lines of `src/draw.c`.
- **`graph_rect_logx()` and `graph_x_hand()` in `src/draw.c`**: two new functions right after
  `graph_shares_x()`; their prototypes right after its prototype in `src/xschem.h`.
- **`graph_axis_zoom()` in `src/draw.c`**: the loop of its X arm. Row AS2 of
  `test_wave_axis_zoom` reads its body (no `set_modify`, no `push_undo`): still so. Row AS1
  counts its callers in `src/callback.c`: unchanged.
- **`src/wave_viewer.tcl`** (P: issues 2137 to 2140; G part 2): I touch `wviewer::axes_dialog`
  (the line `if {$gcount > 0} { $w.graph set … }`) and `wviewer::add_trace_dialog` (its two
  `$w.graph set` lines); I add `wviewer::form_strip`, `wviewer::worked_strip` and
  `wviewer::strip_worked` right above the comment `# Graph > Add Trace… (D11)`, the array
  `worked` beside `target` in the namespace's variables, and ONE call of `wviewer::strip_worked`
  in each of `wviewer::strip_drag_press` (beside `wviewer::set_target_strip`),
  `wviewer::btn3_filter` (in its press block), `wviewer::btn2_filter` (its press), `wviewer::wheel`
  (its head), `wviewer::axis_menu_post`, `wviewer::add_graph`, `wviewer::new_subwin`; in
  `wviewer::delete_items` two blocks beside the target's (the record in the index space before the
  delete, written after `set_graphs`); in `wviewer::move_strip` two lines after the target's; in
  `wviewer::tab_drop_transients` and in the window's cleanup one `unset` each. Nothing near
  `wviewer::reload`, `wviewer::attach_raw`, `wviewer::status_note` or a plot's doors. **A unit that
  adds a door by which a hand works on a strip (a new press, a new menu of a strip) calls
  `wviewer::strip_worked $token $gi` there; a unit that changes the stack by index without
  changing its count (a new reorder) moves the record as `wviewer::move_strip` does.** T part 2
  and 3 (`g11t`): no meeting in a proc.
- **`doc/claude/TEST_LESSONS.md`**: one bullet added at the end of section 1; item T part 3
  (`/home/analog/g11t`) adds a bullet at the same place: two hunks at one line, a textual join
  (keep both).
- **Issues 1930 and 1942**: one line added to each (Open 11 of 1930 and the Limit of 1942 on a
  sub-window of two scales are answered by issue 2141); their old text is kept, their stamps
  untouched.
- **The rule the card replaces, in the suites** (COMMON 68). Every suite helper that opened
  Graph > `Axes...` and typed into it for strip 0 rested on the form opening on the first strip.
  Changed, one line each, from `if {$gi != 0} {` to `if {[$aw.graph get] ne $gi} {` (the strip is
  picked in the box whenever the form opened on another): `tests/headless/wave_xy_lib.tcl`
  (`ms_axes`), `test_phase_own_strip_2022`, `test_wave_axes_dialog_1927`,
  `test_wave_axis_undo_and_follow_1971`, `test_wave_empty_strip_and_undo_1945`,
  `test_wave_follow_at_reload_1987`, `test_wave_made_strip_x_2027`, `test_wave_noise_log_x_2024`,
  `test_wave_split_keeps_axis_kind_1942`. In `test_wave_fit_zoom_undo_1922` four rows opened the
  form and typed with no strip picked: each now has `$aw.graph set 0` and `pcall
  {wviewer::axes_load $tok}` after the open (rows FX3 and FX6 were red without it,
  `logs/arm_d1.txt`). **A suite of a unit not yet joined (T parts 2 and 3, J, M, K) that opens
  the Axes form on a viewer of several strips and types for strip 0 without picking it will be
  red at the join: the cure is that one line.** The rehearsal library's `typex`/`typey`
  (`/home/analog/gbs15/R10/V/reh/sc/`) already pick the strip.
- **Look cards that say where `Axes...` opens** (COMMON 70). Both forms now open on the strip
  worked on last (a press of any button in it, a wheel notch, its axis menu, the strip just
  made), else on the last strip. Three look cards of the tenth round type into `Axes...`
  (`/home/analog/gbs15/R10/cards/try_cards11.json`, not mine to edit); the exact new words, four
  steps:
  - `look-under-shared-x-a-first-strip-whose-kind-you-set-hands-its-window-to-no-plain-strip`,
    step 2: **no pick needed any more.** "Right-click the X axis of the FIRST strip, `Log X`;
    Graph > `Axes...` (it opens on the first strip, the one you just right-clicked: the box
    `Graph:` reads `0`), `1n` and `10n`, `OK`. Graph > `Shared X Axis`."
  - the same card, step 4: **a pick is needed** (as it always was: the form used to open on the
    first strip, now on the strip just added). "Graph > `Add Graph`; Graph > `Add Trace...`,
    `v(minus)` onto the new strip: it is on the sweep too. Graph > `Axes...`; in the box `Graph:`
    pick `1`, the second strip (the form opens on the strip just added, `2`); `1k` and `100k`,
    `OK`: all three strips are on 1 kHz to 100 kHz."
  - `look-u-after-a-reload-does-not-draw-a-row-of-another-analysis`, step 3: **a pick is needed.**
    "Graph > `Axes...`; in the box `Graph:` pick `0`, the first strip (no strip was worked on
    since the plot, so the form opens on the last strip); `1k` in `X min (blank=auto):` and `100k`
    in `X max (blank=auto):`, `OK` (one edit to take back)."
  - `look-a-range-typed-on-your-own-strip-comes-back-at-the-next-run-of-its-analysis`, step 1:
    **no pick needed.** "…right-click the X axis of that strip, `Log X`; Graph > `Axes...` (it
    opens on that strip: the box `Graph:` reads `1`), `1n` in `X min (blank=auto):` and `10n` in
    `X max (blank=auto):`, `OK`: the strip shows 1 ns to 10 ns."
  With one strip in view nothing changes. What of this was rehearsed: `### Repair pass 1`.
- **Lists**: `tests/run_regression.tcl`, both lists, two lines after
  `"headless/test_calc_meas_expr_arg_2145"`, before `"headless/test_no_untitled_litter"`.
  `/home/analog/gbs15/R11/check_lists.tcl`: no duplicate, the last entry stays last.
- **Quiz bank**: two entries right after `wv-axes-ok-undo`, before the comment line of `Waveform
  markers`; topics of their own, so no cap is met. `info complete` says 1. The `why` of
  `wv-zoom-on-log-strip-other-strips` says the wheel and the arrow keys do not hand the span
  over yet: the unit that builds card D3 takes that sentence out.

## Cards

ONE list of the item's cards, as they stand after the repair pass. The user's delegation has
ended: nothing here was built beyond the answers and the rulings. No open card is left.

### Confirm

- **C1 (issue 2141, Open 1). A logarithmic strip handed a span that reaches zero stands still on
  its last window, upper end and all, and nothing is said.** A pan or a zoom out on a linear
  strip that crosses time zero hands the logarithmic strip beside it each motion's window while
  the window's lower end is above zero, and nothing from the first motion that reaches zero: the
  logarithmic strip stays on the window of the last motion it had a place for. Measured by the
  second reader: a middle-button pan towards earlier times ends with the linear strips on
  -0.156 ns to 8.84 ns and the logarithmic strip on 0.42 ns to 9.42 ns; 400 pixels on the first
  strip from the whole run: linear -4.15 ns to 5.85 ns, the logarithmic strip still on 0.25 ns
  to 10 ns. The strips disagree by their upper ends too, silently, until the next box or pan
  above zero. Before the round the logarithmic strip was handed the seconds as powers and was
  empty. Under Shared X the typed road to the same state (Graph > `Axes...`, a limit of zero or
  less for a linear strip beside a logarithmic one) is refused with a sentence; the gesture says
  nothing. Built: as described (rows `R2141-10`, `R2141-5`, two rows of `R2141-A`). The other
  ways: (a) the UPPER end handed alone when the lower end has no place (the logarithmic strip
  keeps its lower end, the strips agree on the right edge); (b) one sentence in the Command
  window, once per gesture.
- **C2 (issue 2141, Open 2). The same conversion on graphs embedded in a schematic.** The engine's
  doors are shared by the Waveforms window and by graphs drawn on a sheet: two graphs of a sheet
  that share their X, one logarithmic and one linear, now follow each other in their own scale
  at a box, a pan, the drags, and at the engine's arrow keys and wheel (band `R2141-B`, which
  drives a sheet). Graphs of one scale read exactly as before. **This card is about a sheet: the
  wheel and the arrow keys of the Waveforms window are not among the doors cured** (D3). The
  other way: the conversion for the Waveforms window alone.
- **C3 (issue 2143). The rows hold the half second by its two edges**, 499 ms and 500 ms, as
  figures: a change of `zoom_gap` turns them red on purpose.
- **C4 (issue 2142, Open 1; the open card O1 of the first pass, answered by the ruling). Both
  forms open on the strip you worked on last.** Built: Graph > `Axes...` and Graph >
  `Add Trace...` open on the strip last pressed with any button, wheeled over, whose axis menu
  was posted, or made; with no such strip (a viewer just opened or plotted into, after a tab
  switch) on the last strip of the stack. So `Add Trace...` after work on an upper strip opens
  there too (before the round: always on the last strip). The other ways: `stack` (both forms on
  the last strip of the stack whatever was worked on: what `Add Trace...` did before the round)
  and `first` for `Axes...` (as before the round).

### Defect (older, not built)

- **D1 (issue 2142, Open 3): Graph > `Axes...` dragged shorter cuts its buttons.** After L2's
  step, drag the lower edge of the `Axes` form up by about 60 pixels: `OK` and `Cancel` are below
  the form's edge (the buttons end at y=757, the form at y=703; `reh/logs/R1366.txt` step 7,
  picture `reh/shots/R1366_R_s7.png`). Nothing of this round changed the form's rows. Cure,
  small: a smallest height for the form, its own asked-for height. Recommended: build.
- **D2 (issue 2141, Open 4): a middle-button drag UNDER the X axis of a logarithmic strip of a
  transient that starts at time zero empties it**: the window lands among powers of ten far
  below the run (the engine reads the first time, zero, as ten to the minus 35th, `mylog10()`),
  from the whole run and from a zoomed window alike (measured from a box on 0.91 ns to 3.3 ns:
  the powers -22.79 to -22.23; `logs/arm_p1_probe9b/`); `f` fits it again. The linear strips
  now show the same span as that strip. The same drag under a linear strip, and under a
  logarithmic strip of an AC result, moves every strip together on a real span (rows `R2141-9`,
  `R2141-11`). Cure, small, in `waves_callback()`: the strip's shown window as the base of the
  positioning. Recommended: build.
- **D3 (issue 2141, Open 3): in the Waveforms window the wheel and the arrow keys step each
  strip by a share of its own window, so a logarithmic and a linear strip beside each other
  drift apart.** The Waveforms window binds the wheel (Shift, Ctrl, Ctrl-Shift) and the keys Left
  and Right itself (`wviewer::wheel`, `wviewer::pan_x`, `wviewer::wheel_zoom`); the engine's arms
  are never reached there. Steps: a transient of 10 ns on three strips, the third on `Log X`,
  Graph > `Shared X Axis` off; a right-button box (every strip on one span); then with the
  pointer in a strip (the second reader's probe `rv_table.tcl`; the measure is |a-b| / (|a|+|b|)
  of the worst end, the ends themselves differ by about twice that):

  | gesture | pointer on the linear strip: the ends differ by | on the logarithmic strip |
  |---|---|---|
  | Shift-wheel, one notch (= the keys Left / Right) | 0.7 to 0.8 % | 2.1 to 2.6 % |
  | Ctrl-wheel, one notch | 3.1 to 3.6 % | 4.4 to 5.5 % |
  | Shift-wheel up, ten notches | 6.2 % | 13 % |
  | Ctrl-wheel in, ten notches | 15.5 % | 19.5 % |
  | Shift-wheel down / Ctrl-wheel out, ten notches | 17 % / another span altogether | the linear strips below zero, the logarithmic not / 95 % |

  With Shared X on and the plain strips first the same notches agree; with Shared X on and the
  FIRST strip the user's own kind (an AC or a noise result whose first strip is put on
  `Linear X`) they differ again (3 % and 16 % at a Ctrl-wheel notch; up to 54 % at a Shift-wheel
  notch on a noise result). The next box, pan or drag puts the strips together again. The same
  Tcl made the same steps before the round. The smallest cure: in `wviewer::wheel_zoom` and
  `wviewer::pan_x`, when the sub-window holds two scales, step the POINTED strip and hand its
  window to the others through `wviewer::x_unit` (the call Shared X already makes); strips of
  one scale and Shared X on as now, the undo step of a Ctrl-wheel notch and its burst kept
  (issue 1917). **Recommended: build.**
- **D4 (issue 2142, Open 2): Graph > `Axes...` left up while its strip is deleted answers OK
  with `no such graph '2'`.** The form is modeless. Three strips, `Axes...` on strip `2`, that
  strip deleted, a range typed, `OK`: the form stays up and reads `no such graph '2'`; no strip
  changes, no background error (the second reader's probe `rv_more.tcl`). The same before the
  round with `2` picked in the box. The sentence is the engine's word and names no cure. The
  smallest cure: when a strip goes, a form that names it moves its box to a strip there is, and
  says "that strip was deleted: pick another in `Graph:`". Recommended: build.
- **D5 (issue 2141, Open 5): a pan writes no line in the session log.** A middle-button pan in a
  plot, a middle-button drag under the X axis and a Shift-wheel pan move the X windows and write
  nothing a replay could give again (a box and a Ctrl-wheel zoom write `wviewer::zoom_to`): a log
  replayed after a pan ends on other windows than the session did. Recommended: build (one
  `wviewer::zoom_to` line at the release; no undo step, as now).

### Look

Both run off screen in the user's form: the user's start line on a scratch copy of the workarea
inside a copy of their settings (`/home/analog/gbs15/R11/R/reh/start.sh`, the tenth round's
harness with my copy as the tree), the steps through the menus, real pointer events and real
keys. The four shell lines below are the tenth round's card D2 word for word with the folder
renamed; I did not type them verbatim (the harness makes the scratch copy). The run after the
repair pass, at 1366x768: `### Repair pass 1`.

- **L1 (issue 2141).** In a second terminal: `cd` to the root of the tree with the change, then
  the four lines
  `rm -rf ~/r11try_wa`
  `mkdir -p ~/r11try_wa && cp -r sky130A ~/r11try_wa/`
  `ln -s "$PWD/src" ~/r11try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r11try_wa/xschem_libs_newsym`
  `cd ~/r11try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r11try_wa/sim`
  If the Tip of the day comes up, press its `Close`. Tools > `Launch ASE-L`; in the ASE-L window
  Session > `Load State`, click `ngspice_state1`, `OK`.
  1. Simulation > `Netlist and Run`. 2. In the Waveforms window: Graph > `Add Graph`; Graph >
  `Add Trace...`, `v(out)`, `OK` (it goes onto the new strip); right-click the X axis of the new
  strip, `Log X`. 3. Drag with the RIGHT button inside that strip. SEE: the first strip shows the
  same span of time, some hundred picoseconds, with its two curves (at 1366x768 its axis reads
  `200p 400p 600p`; before, it read seconds below zero and was empty). 4. With the
  pointer over the first strip, press the key `u` (the Waveforms window holds the keyboard since
  the drag): both strips are back on the whole run. 5. Drag with the right button inside the
  FIRST strip. SEE: the second strip shows the same span (at 1366x768 the first reads about
  25 ns to 56 ns, the second the same on its logarithmic axis). To leave: File > `Quit Xschem`,
  `No` at `Save State?`. **Do not judge the wheel here**: a wheel notch still steps each strip by
  itself (card D3).
- **L2 (issue 2142).** (a) After step 2 of L1: Graph > `Axes...`. SEE: the box `Graph:` reads
  `1`, the new strip, `Log X` is ticked, and `OK` and `Cancel` are in view. `Cancel`. (b) After
  step 5 of L1 (the drag inside the FIRST strip): Graph > `Axes...`. SEE: the box `Graph:` reads
  `0`, the first strip, the one you just zoomed; `Log X` is not ticked and the X fields hold the
  span of the drag. `Cancel`. Graph > `Add Trace...` then: its box `Graph:` reads `0` too.
  `Cancel`.

## Neighbouring states tried (COMMON 10, 32, 39)

| state | what it did |
|---|---|
| three strips, the third logarithmic (the suites); two strips (the rehearsal) | every strip on the same span |
| Graph > `Shared X Axis` on, then the window dragged larger (a rebuild) | the same span before and after the rebuild, both directions (`R2141-3`) |
| the user's own Log X strip FIRST under Shared X (issue 2082's state), a box on a plain strip, the window dragged larger | every strip on the span; the rebuild changes nothing (`R2141-7`) |
| an edit before the zoom (the `Log X` pick is a step), then `u`, `U` | `u` takes the zoom alone back on every strip, `U` gives it again (`R2141-4`; the rehearsal's steps 4 and 8) |
| a box that begins below zero, at zero; powers no number holds; `inf` typed, either way | the strip with no place for the span keeps its window, nothing said (`R2141-5`, `R2141-A`) |
| a pan on a linear strip across time zero | the linear strips go below zero; the logarithmic strip stands on the window of the last motion it had a place for (`R2141-10`; card C1) |
| an AC result whose FIRST strip the user put on Linear X, Shared X on: a box, a pan and a drag under the X axis, each on that strip and on a plain logarithmic one | every strip on one real span after each (`R2141-11`) |
| the wheel and the arrow keys of the Waveforms window on strips of two scales | NOT cured, no row: each strip steps by itself (card D3; the second reader's table) |
| under Shared X the form `Axes...` refuses a limit of zero or less for a linear strip that shares X with a logarithmic one (older, `logs/p_neg_after.txt`) | unchanged; so under Shared X a window below zero is reached by a pan only |
| two graphs embedded in a schematic (a sheet), one logarithmic | the engine's arrow keys and wheel hand the span over in each graph's scale (`R2141-B`) |
| no display | band `R2141-A` and `F2142-A` run; every other band prints its `skip:` line |
| the session log on | one line for the zoom, each strip in its own scale; the replay ends on the same windows; a line of before is read as it was (`R2141-L`, `F2142-L`) |
| both forms: one strip; a strip removed; a strip added; a second tab | section `## What is built`, rows `F2142-3` to `-5` |
| both forms after a left click, a right-button box, a middle-button pan, a wheel notch, the axis menu, on each strip of two and of three | on that strip (`F2142-W`, 25 rows); the mark stays where the left press put it |
| the strip worked on deleted; a strip above it deleted; another strip deleted; a reorder; a tab switch and back; `u` that takes a strip away; a second viewer; a viewer closed | no record / the record moves up / stays / moves with the strip / dropped (the last strip) / dropped (the last strip) / its own record / no entry left (`F2142-D`, `F2142-5`) |
| both forms in a tab of two sub-windows, a strip added to the first, then a new sub-window | on the strip Add Graph made, then on the new sub-window's strip (`F2142-6`) |
| NOT tried | two subwindows in one tab (the hand-over never crosses one: `graph_shares_x()` is untouched; `test_wave_subwindows` is green); a second Waveforms window of another session; a digital strip beside a logarithmic one; several datasets; a run under way; the form `Axes...` left open while a strip is added (the form is modeless and keeps the strips it was opened with, as before; left open while its strip is deleted: card D4, the second reader's measure); the record of the strip worked on through Split Strip, a closed sub-window and a plot from ASE-L that makes strips (by the code they change the count, so the record goes; one such change, `u` of an added strip, has a row) |

## Time and memory (COMMON 72)

Not measured with a clock. What the change adds per X write is two reads of one token of a rect
(`graph_rect_logx()`), in a loop that already parses every token of every graph
(`setup_graph_data()`) at each event; no allocation, no list. The suites that pan and zoom ran in
the times they ran before (`arm_d1.txt` holds each suite's seconds).

## COMMON point 76

Searched before building: `doc/claude/issues` for the marks `THE RULING IS STILL THE USER'S` and
`for me` in files that name `Axes...`, `Log X`, a logarithmic strip, the box zoom or `Add
Trace`: none. `tests/headless/owed.sh show` (read only): no entry about the Axes form, a strip's
X scale or the zoom's hand-over. The one choice the card left open (which strip is "worked on
last") is built by the ruling of the repair pass and stands as confirm card C4.

## Gaps I know of

- **The wheel and the arrow keys of the Waveforms window are not cured** (card D3): no row drives
  them on strips of two scales, and the tip's `why` says so.
- The record of the strip worked on is right through a delete, a reorder and a tab switch by
  rows; through Split Strip, a closed sub-window and a plot that makes strips it is dropped by
  the count alone (read, one row of that kind). An undo of a reorder (the count unchanged)
  leaves the record on its index: the form can open one strip off (the issue's Limits).
- The axis menu's row posts the menu at a pixel of the X numbers through `wviewer::axis_menu_post`
  with the popup itself stood in; a real right click on the axis is in the rehearsal only
  (`### Repair pass 1`).
- Rows `R2141-L1` to `-L3` and `F2142-L1` to `-L3` run only with the session log on; rows
  `R2141-L2`, `-L3`, `R2141-4` and `F2142-L3` are green on the unrepaired code too (they hold
  what must stay). `R2141-10` and `R2141-11` hold what the first cut already did (green before
  and after this pass).
- The middle-button drag under the X axis has rows on a linear strip and on the strips of an AC
  result; under a logarithmic strip of a transient it is defect D2 and has no row.
- The four shell lines of look card L1 were not typed verbatim (the harness builds the scratch
  workarea); the steps after them were run as written.
- `doc/claude/TEST_LESSONS.md`: I read its lead lines (every bullet's first line), not the whole
  file, before writing the suites; one bullet added at the end of its section 1.
- Not run: the full regression (the driver's); `test_wave_markers` (issue 1488); after the
  repair pass the `--nogui` and `--logdir` arms of the family beyond my three suites, the quiz
  and the stamp (`### Repair pass 1` says which).
- The three look cards of the tenth round are not mine to edit; their new words are in
  `## Join`. Two of the four steps were rehearsed in their own state (`### Repair pass 1`).

## Findings

### F1 LOW, older, on the form of my card: Graph > `Axes...` dragged shorter cuts `OK` and `Cancel`

Defect card D1. Not built.

### F2 LOW, older, on the gesture of my card: a middle-button drag under the X axis of a logarithmic strip of a transient from time zero empties it

Defect card D2. Not built. Measured again in the repair pass: from a zoomed window too.

### F3 HIGH by the brief's rank, older (the second reader's F1): the wheel and the arrow keys of the Waveforms window step each strip by itself on strips of two scales

Defect card D3. Not built; the papers say so.

### F4 LOW, older (the second reader's F6): `Axes...` left up while its strip is deleted answers `no such graph '2'`

Defect card D4. Not built.

### F5 LOW, older: a pan writes no line in the session log

Defect card D5. Not built.

### F6 LOW, join: three look cards of the tenth round type into `Axes...`

Section `## Join`: the exact new words, four steps (two need no pick any more, two need one).

## What the driver must decide

1. **C4**: both forms on the strip worked on last (built by the ruling); the user confirms or
   takes `stack` / `first`.
2. **C1, C2**: the logarithmic strip that stands still when a span reaches zero; the conversion
   on graphs of a sheet.
3. **D3** (recommended: build), **D1, D2, D4, D5**: five older defects, none built.
4. **F6**: the words of three look cards of the tenth round (`## Join`).

## About my own runs

- Every build, suite, probe and rehearsal start went through `sh /home/analog/gbs15/R11/ok_to_run.sh
  &&` at `nice -n 15 ionice -c 3`, one at a time, never on the user's screen.
- **Two process trees at once, twice, both small**: (1) by the brief's own word, one niced busy
  loop (`timeout 45 tclsh`, ended by its timeout) beside three runs of `test_wave_axis_zoom`;
  (2) my slip: `tclsh tests/headless/issue_stamp.tcl` and `check_lists.tcl` (about a second each,
  no xschem) were run in the foreground while a batch of suites ran in the background.
- No `kill`, `pkill` or `killall`; no background task was stopped early.
- Two temporary states of the copy, both put back and checked: `git show HEAD:src/wave_viewer.tcl`
  in place of mine for one run (the red of issue 2142; mine copied back, `wviewer::form_strip`
  counted), and one line `return 1; /* BREAK-FOR-RED */` in `graph_x_hand()`, twice, each time for one
  build and one run (the red of the later rows of issue 2141; each time `src/draw.c` copied
  back, compared with my kept copy, the mark counted 0, rebuilt: `src/xschem` is newer than
  every source I changed).
- Four scratch copies of `test_wave_axis_zoom` stood in `tests/headless/` for four runs and were
  removed.
- Six builds (`logs/make1.txt` to `make4.txt`, `make_break.txt`, `make_break2.txt`): no warning in
  a line of mine. The last one (`make4.txt`) is of the final sources.
- The rehearsal copied the tenth round's harness into `/home/analog/gbs15/R11/R/reh/` and read
  its libraries in `/home/analog/gbs15/R8/reh/a/` (read only); its throwaway HOMEs are removed.
  Three starts (1366x768, 1920x1080, and 1366x768 once more to read the target strip). One
  simulation per start, through `/home/analog/gbs15/R9/simbin/ngspice`, `set num_threads=2`.
- **The repair pass**: its runs, slips and waits are under `### Repair pass 1`.
- A first cut of two rows was wrong and was corrected before any verdict was taken from them:
  the "after a rebuild" rows called `wviewer::regenerate` bare, which is not what a resize does
  (they now drag the window larger), and `F2142-1` expected numbers in the X fields of an
  automatic axis (two blanks).

## `git status --short`

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/1930-waveform-viewer-a-logarithmic-axis-takes-and-shows-the-values-and-shared-x-typed-for-any-strip-moves-the-strips-that-share-it.md
 M doc/claude/issues/1942-waveform-viewer-a-strip-split-from-another-takes-its-axis-kind-and-a-field-of-the-axes-dialog-holds-eight-figures.md
 M src/callback.c
 M src/draw.c
 M src/startup_quiz_bank.tcl
 M src/wave_viewer.tcl
 M src/xschem.h
 M tests/headless/test_phase_own_strip_2022.tcl
 M tests/headless/test_wave_axes_dialog_1927.tcl
 M tests/headless/test_wave_axis_undo_and_follow_1971.tcl
 M tests/headless/test_wave_axis_zoom.tcl
 M tests/headless/test_wave_empty_strip_and_undo_1945.tcl
 M tests/headless/test_wave_fit_zoom_undo_1922.tcl
 M tests/headless/test_wave_follow_at_reload_1987.tcl
 M tests/headless/test_wave_made_strip_x_2027.tcl
 M tests/headless/test_wave_noise_log_x_2024.tcl
 M tests/headless/test_wave_split_keeps_axis_kind_1942.tcl
 M tests/headless/wave_xy_lib.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2141-waveform-viewer-a-zoom-or-a-pan-on-one-strip-hands-its-x-window-to-the-others-in-their-own-scale.md
?? doc/claude/issues/2142-waveform-viewer-graph-axes-opens-on-the-strip-add-trace-opens-on.md
?? doc/claude/issues/2143-the-check-of-the-wheel-zooms-undo-step-sets-its-clock-by-hand.md
?? doc/claude/left_1915_batch/receipts/R11-R-fix.md
?? tests/headless/test_wave_axes_form_strip_2142.tcl
?? tests/headless/test_wave_zoom_other_scale_2141.tcl
```
