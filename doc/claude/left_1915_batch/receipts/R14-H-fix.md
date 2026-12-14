# R14-H: the Waveforms window: an emptied strip after `u` of a later plot, a zoom on it at the doors, forms above their window (issues 2270, 2271, 2272)

Item H of the third batch of the twelfth round of the batch of issue 1915. Builder's
receipt. Copy `/home/analog/g14h` (a linked worktree at the round's base `c81bc62c2`);
nothing committed. Probes, logs and pictures: `/home/analog/gbs15/R14/H/` (`logs/` has
one file per suite run, `reh/logs/` the roads in the user's form).

**Verdict: done.** The three cards are built, each with a suite whose rows were seen
red on the code before and pass on the three arms; the user's form was driven before
and after. Left open on purpose: the look on the user's own screen (issue 2272), the
forms of the ASE-L session window (U2), one older fault found beside the cure (F1).
Family, fences and the suites that open the three forms: 40 suites on the three arms, not PASS: none.

## Procs and C functions changed or added (full names)

`src/wave_viewer.tcl` (the only product file changed besides the quiz bank; no C):

| proc | what |
|---|---|
| `wviewer::emptied_note_x` | NEW, pure: the delete's note of the X an emptied strip showed (key `xemptied`) |
| `wviewer::emptied_x_of` | NEW, pure: the note read (two numbers; {} for a strip with a waveform, an X end, no note, or another X kind than at the delete) |
| `wviewer::emptied_note_tidy` | NEW, pure: a strip that holds a waveform holds no note |
| `wviewer::emptied_back_x` | NEW, pure: a step that brings a strip back emptied gives its rebuild entry the note's X |
| `wviewer::form_tie` | NEW: a form tied to the window it is a child of (`wm transient`), only while that window is on the screen |
| `wviewer::delete_items` | one statement added: the note written beside the Y the delete holds |
| `wviewer::state_apply` | one statement added: `wviewer::emptied_back_x`, after `wviewer::step_keep` and before the Shared X block |
| `wviewer::emptied_x_held` | the X written is the note's where the strip holds one, and the note is taken off what is handed on; its header |
| `wviewer::set_graphs` | one statement added: `wviewer::emptied_note_tidy` (NOT in the plan's table for H: see `## Join` and choice C3) |
| `wviewer::seen_of` | the key `xemptied` joins the keys nobody sees (one word) |
| `wviewer::axes_dialog`, `wviewer::add_trace_dialog`, `wviewer::delete_dialog` | one statement each: `catch {wviewer::form_tie $w}` right after the form is made |

`src/ase_window.tcl` is NOT changed (`ase::ui::dialog_frame` is as it was: choice C5).
`wviewer::snapshot`, `wviewer::empty_keeps_x`, `wviewer::push_undo`, `wviewer::undo`,
`wviewer::undo_at` and the `wviewer::plot_undo_*` procs are read and not changed.
**For item I: `wviewer::empty_keeps_x` answers what it answered** (not changed; its input
`keep` can now hold an X for an emptied strip that `wviewer::emptied_back_x` put there
in `wviewer::state_apply`, in the shape `wviewer::emptied_carry_x` gives).

Other files: `src/startup_quiz_bank.tcl` (three questions), `tests/run_regression.tcl`
(three entries in both lists), `doc/claude/issues/2221-*.md` (the Limit that issue 2271
cures is marked so, point 90 of the common rules), `doc/claude/TEST_LESSONS.md` (one
lesson in its Tk section: a tied window is placed by another rule).

## Cards

| card | issue | what was asked | state |
|---|---|---|---|
| O34 `waveforms-window-an-emptied-strip-reads-0-to-10u-after-u-takes-back-a-later-plot` (build) | 2270 | after `u` of a later run's plot the emptied strip goes on showing the X it showed; its Y left alone | built, rows red first, three arms, the user's form before and after |
| D57.3 `four-side-findings-for-the-third-batch-3-...` (build; the DRIVER's decision) | 2271 | a zoom made on a strip after a delete emptied it is not held after another result and in a saved state; the carried X kept beside the strip | built on the same store, rows red first, three arms, the user's form |
| O35 `a-form-of-the-waveforms-window-can-go-under-its-own-window` (build) | 2272 | Graph > `Axes...` and its like stay above their window | built for the three forms of the Waveforms window; measured under openbox at two sizes with a real click; the look on the user's screen is for the driver to file |

The two questions the user kept (`what-an-emptied-strip-shows`,
`rule-1945-emptied-strip-given-a-waveform-again`) are not touched: what an emptied
strip shows from the delete on is as it was (it goes on showing what it showed) as
long as no step of the history and no door rebuilds it, where the two cures act;
nothing of its Y is changed, nothing of the move and the split. The cure did not need
either choice.

## What is built

**One store for O34 and D57.3.** The delete writes the X the emptied strip showed into
the strip's own dict, under the key `xemptied` (two numbers), beside the Y it already
holds there (`wviewer::emptied_note_x`, called by `wviewer::delete_items`; the same
strips and the same numbers `wviewer::emptied_carry_x` carries on screen). Nothing is
drawn from the key and Shared X hands it to nobody. Two readers:

- `wviewer::state_apply` (every `u` and `U`): a strip the step brings back emptied, for
  which neither the screen nor the step's own view names an X, gets the note's X in its
  rebuild entry (`wviewer::emptied_back_x`), in the shape `wviewer::emptied_carry_x`
  gives, so the next rebuild carries it as it carries any emptied strip's X. This is
  O34: the screen strip held a waveform, `wviewer::view_map` handed the emptied strip
  nothing, and the strip was drawn on the window of a strip that never held a waveform.
- `wviewer::emptied_x_held` (the doors that carry nothing: the results bar,
  `wviewer::display_raw`, `Save State`, a tab not in view at `Save State`): the X
  written for the emptied strip is the note's, not the one on screen at the door; the
  note is taken off what is handed on. This is D57.3.

A strip that holds a waveform holds no note: `wviewer::emptied_note_tidy` takes it off
at every write of the model (`wviewer::set_graphs`).

**O35.** `wviewer::form_tie` ties a form to the window it is a child of (`wm
transient`), before it is first shown, and only while that window is on the screen
(`wm state` normal and mapped). `wviewer::axes_dialog`, `wviewer::add_trace_dialog` and
`wviewer::delete_dialog` call it right after `ase::ui::dialog_frame` made the form. No
grab, no wait: the forms are as little modal as before.

The scaffold `ase::ui::dialog_frame` makes 22 forms, by the proc that makes each (row
`H2272-A3` lists them from the source at every run): the three above, and nineteen of
the ASE-L session window (`ase::ui::add_variable_dialog`, `camp_axis_editor`,
`campaign_dialog`, `campaign_results`, `choose_analyses`, `conv_dialog`,
`design_dialog`, `incdlg_add`, `listdlg_editor`, `measurements_dialog`,
`output_editor`, `remedy_dialog`, `repair_confirm`, `rsave_dialog`, `rundir_dialog`,
`save_all_dialog`, `save_state_dialog`, `simdlg_editor`, `variable_editor`). The
nineteen are not touched and come up where they did: eleven of them were opened by
the probe `p35.tcl` on the code before and on this code, at both sizes, and each came
up at the same place with the same size, tied to nothing (the one line that differs is
the width of the Run Directory form, whose entry shows a scratch path that holds the
probe's own name).

## Rows, and how each was seen red

Red first = the same suite file run with `XSCHEM=/home/analog/g13trunk/src/xschem` (the
built tree of the base; a binary reads its own tree's Tcl), display arm, private Xvfb
with openbox, 1920x1080. Logs: `H/logs/<suite>.display.before.log`.

| suite | on the code before | on this code (nogui / display / --logdir) |
|---|---|---|
| `tests/headless/test_wave_emptied_undo_plot_2270.tcl` | 19 FAILED (14 passed) | ALL PASS 8 / 34 / 37 checks |
| `tests/headless/test_wave_emptied_zoom_door_2271.tcl` | 26 FAILED (10 passed) | ALL PASS 4 / 36 / 36 checks |
| `tests/headless/test_form_stays_above_2272.tcl` | 7 FAILED (7 passed) | ALL PASS 3 / 14 / 14 checks |

- **2270, red before:** `H2270-A1` to `A6` and `A8` (the helpers are not there), `P2` (THE CARD:
  the emptied strip on `{0 1e-05}` beside a strip on `{0 1e-08}`), `P4`, `P5` (a box
  drawn in the strip then lands off the data), `P6` (a strip on Log X), both `S` rows (Shared X), `K2`, `K3`,
  `K4` (`u` again, `f`, a longer run read with Ctrl-R: the strip stays on `{0 1e-05}`),
  `O2` (a zoom between the delete and the plot), `O3` (the note), `O4` (the walk: the
  strip on `{0 1e-05}` at both stops where it is empty, the `U` that empties it again
  included). **Green before and after (controls):** `P1` (fixture), `P3` (the second
  `u`), `K1` (`U`), `K5` (a new run), `K6` (the redo of a delete with nothing plotted
  in between), `O1` (`u` of something else), `L1`, `L2`.
  `A7` reads the copy's own source text, so the other binary does not turn it red.
- **2271, red before:** `H2271-A1`, `A3` (the door wrote the zoom's X), all fifteen
  `D1` rows and the three `D2` rows (the results bar and then `Save State` and `Load State`) (five doors x Shared X off, on with the third strip emptied, on with the
  first emptied: the emptied strip on the box `{2.498e-09 4.573e-09}`, under Shared X
  every strip with it, and the box stored), both `F1` (what `Save State` writes), both
  `F2` (a tab not in view), `K1`, `K2`. **Green before and after (controls):** `A2`
  (no note: the X on screen, as before), `A4` (who is passed by), `F3` (no strip
  emptied), `F4` (a zoom BEFORE the delete is the delete's X), `K3`.
- **2272, red before:** `H2272-A2`, `V1` (tied to nothing), `V2` (`{0 0 0}`: the window
  over the form, OK and Cancel covered), `V3`, `V5` (the form stayed on the screen
  with its window minimized), both `V6`. **Green before and after:** `A1`, `A3`
  (source text), `V4` (OK applies the typed Y), `V7` (closed with its window), `M1` (a
  form made while its window is minimized comes up, untied).

The figures are of the last run of each (after the Log X rule, choice C10, and after
row `H2272-M1` was rebuilt, below).

**A row of mine that failed once, and its repair.** `H2272-M1` failed in one display
run of five under load (23:03, `{1 1 .x1}`: the form was tied): the row had read the
window as `iconic`, and the window was back on the screen when the form was made, so
the tie was right and the row's premise was not. What brought the window back was not
traced. The row now gives the window's opening 700 ms before it minimizes it, waits
until the window is off the screen, and prints the window's state before the form and
with the form up (`{iconic iconic}`), so a premise that fails reads as one. After
that: PASS twice on the display at 1920x1080, once at 1366x768, once with the session
log; on the code before it is a control and green.

The forms suite at 1366x768 (`AUDIT_SCREEN=1366x768x24`): ALL PASS (14 checks),
`H/logs/test_form_stays_above_2272.display1366.after.log`.

The window manager on the display arm answered `Openbox` (`AUDIT_WM` at its default,
`openbox`; the probes and the roads set `AUDIT_WM=openbox`; the suite reads the root
window's `_NET_SUPPORTING_WM_CHECK`; rows `V2`, `V3`, `V5`, `M1` print a `skip:` line
naming `AUDIT_WM=openbox` where none answers).

The two narrower cases the second batch cured stay cured: `test_wave_delete_keeps_windows_2221`
passes whole on the three arms (its rows for one typed Y end and for a tab not in
view at `Save State` among them).

## The user's form

The typed start line of the bandgap bench of the test library
(`./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`)
in a scratch workarea whose `src` links to the tree under test, a copy of the user's
settings as `HOME`, a private Xvfb with openbox; Tools > `Launch ASE-L`, Session >
`Load State` (`ngspice_state1`), Simulation > `Netlist and Run` (the fixed copy of the
simulator, `num_threads=2`, one run at a time). Runner `H/reh/run.sh`, probes
`H/reh/sc/roadH.tcl` and `roadZ.tcl`, logs `H/reh/logs/`.

| step (roadH) | before (`roadH_before.txt`) | after (`roadH_after.txt`, and `_1366` at 1366x768) |
|---|---|---|
| run 1: seven strips | each X 0 to 200u | the same |
| the second strip's waveform clicked, Delete | strip 2 empty, X 0 to 200u | the same |
| run 2 plots into it again; a click on an empty place of strip 1; `u` | strip 2 empty, **X 0 to 1e-05**, Y 0 to 2 | strip 2 empty, **X 0 to 0.0002**, Y 0 to 2 |
| a second `u` | the deleted waveform back, 0 to 200u | the same |
| `U`, `U`, `u` | strip 2 on 0 to 1e-05 each time it is empty | on 0 to 0.0002 each time |
| `f`, then Ctrl-R | strip 2 stays on 0 to 1e-05 | stays on 0 to 0.0002 |
| run 3 | plots into strip 2, 0 to 200u | the same |
| Graph > `Axes...` as it came up | at 1427,20 (beside the window), tied to nothing | at 295,439 over the Waveforms window (61,113 960x918), tied to it; at 1366x768 at 156,306 over the window (61,113 683x652) |
| a real click in the plot, the form where it came up | the window goes above the form (nothing covered there) | the form stays above |
| the form dragged over the plot's lower right, a real click in the plot | **the window over the form, OK and Cancel covered** | the form above, OK and Cancel in view |
| a right-button box in the plot with the form up | zooms; the form stays under | zooms; the form above |
| the Waveforms window minimized, and back | the form stays on the screen alone; after: still under the window | the form goes with it and is back above |

roadZ (D57.3, the reader's road of the second batch, Shared X ticked; their logs for
the two earlier codes are `/home/analog/gbs15/R13/NAv/c2/reh/logs/roadz_before.txt`
and `roadz_after.txt`): the delete, a right-button box (every strip on about 67u to
133u), the same result from the results bar. Before the second batch: every strip 0
to 200u and every strip's X stored. After the second batch (this item's "before"):
every strip on the box, the box stored in the first strip and in the emptied one. On
this code (`roadZ_after.txt`): every strip 0 to 200u, `{0 0.0002}` stored in the first
strip and the emptied one. The road's last step is finding F1.

Neither road left an autosave file in its workarea, and the tree's `git status` was
the same before and after each (the runner prints both).

## Neighbouring states tried

Probe `H/np.tcl` on the suites' fixture, one line a state, on both codes
(`H/np_before.txt`, `H/np_after.txt`); "plot" is a later run's plot.

| state | before | after |
|---|---|---|
| A both strips emptied by one delete, plot, `u` | the two waveforms back (one step) | the same |
| B emptied, the key `e`, `u` | strip back, on the run's range | the same |
| C emptied, Clear All, `u` | the same | the same |
| E emptied, an X typed for it in `Axes...`, plot, `u` | the typed X | the same |
| F emptied, `Save State` and `Load State`, plot, `u` | the X the door stored | the same |
| F2 emptied, the results bar, plot, `u` | the X the door stored | the same |
| G emptied, Shared X on and off, plot, `u` | **0 to 1e-05** | the run's range |
| H emptied, a waveform MOVED into it, `u` | the run's range (the move's step holds its view) | the same |
| I emptied, a second tab and back, plot, `u` | **0 to 1e-05** | the run's range |
| J the strip on Log X, emptied, plot, `u` | **0 to 1e-05** | the log range it showed |
| K a box BEFORE the delete, emptied, plot, `u` | **0 to 1e-05** | the box (what it showed at the delete), as its neighbour |
| L emptied, a box, plot, `u` (Shared X off) | **0 to 1e-05** | the X of the delete; its neighbour keeps the box (choice C1) |
| M the same under Shared X | both on the box | the same |
| N emptied, plot, `u`, a longer run with Ctrl-R, `U` | both on the longer run | the same |
| T emptied, plot, `u`, `Save State` and `Load State` | **0 to 1e-05** | the run's range, stored |
| T2 emptied, plot, `u`, a box, the results bar | **0 to 1e-05** | the run's range, stored |
| W emptied, plot, `u u U U u` | **0 to 1e-05** | the run's range |
| P Shared X, the FIRST emptied, a box, the results bar, `f`, a longer run | every strip held on the box | every strip held on the X of the delete (issue 2221's Limit: held after a door) |
| Q Shared X, the third emptied, a box, the results bar, `f`, a longer run with Ctrl-R | the emptied strip **0 to 1e-05** | the emptied strip **0 to 1e-05** (finding F1) |
| Q1 as Q without the longer run / Q2 without `f` / Q3 without the door / Q4 Shared X off | (not run) | no strip off the data |

## What was run on the three arms

Each suite once on each arm, one after another, through `tests/headless/run_suites.sh` (`H/fam.sh`; private Xvfb with openbox, 1920x1080; `SUITE_TIMEOUT` as it stands). The cell is the suite's own `RESULT:` line with its check count; `skips=` counts its `skip:` lines (rows that need a display, or the session log). Logs: `H/logs/<suite>.<arm>.after.log`, the one-line verdicts `H/logs/fam_*.txt`.

Which code each cell is of: the Log X rule (choice C10; two procs, `wviewer::emptied_note_x` and `wviewer::emptied_x_of`) came after the first display and no-display batches. On the code as it is handed back ran: the whole `--logdir` column; on the display the three new suites, the first six of the family, `test_wave_empty_strip_and_undo_1945`, `test_wave_axis_undo_and_follow_1971`, `test_wave_noise_log_x_2024`, `test_wave_made_strip_x_2027`, `test_wave_split_keeps_axis_kind_1942`, `test_wave_grid`, `test_wave_undo_view_1781`, `test_startup_quiz`; without a display the three new suites, the first six of the family, `test_startup_quiz`, `test_no_untitled_litter`. The other cells of those two columns are of the code before that rule.

The `skip:` lines: without a display, the rows that need one; on the display arm, the rows that need the session log; and on every arm row G1 of `test_no_untitled_litter` (not started by the full regression). No other `skip:` line in any log.

| suite | no display | display | --logdir |
|---|---|---|---|
| `test_wave_delete_keeps_windows_2221` | PASS (4) skips=2 | PASS (76) skips=1 | PASS (78) |
| `test_wave_clear_all_undo_2222` | PASS (5) skips=2 | PASS (29) skips=1 | PASS (31) |
| `test_wave_keep_selected_2161` | PASS (7) skips=2 | PASS (84) skips=1 | PASS (90) |
| `test_wave_axes_form_strip_2142` | PASS (3) skips=2 | PASS (64) skips=1 | PASS (67) |
| `test_wave_zoom_other_scale_2141` | PASS (10) skips=3 | PASS (72) skips=1 | PASS (75) |
| `test_wave_wheel_two_scales_2187` | PASS (12) skips=1 | PASS (165) skips=1 | PASS (167) |
| `test_wave_grid` | PASS (525) | PASS (782) | PASS (782) |
| `test_wave_undo_view_1781` | PASS (8) skips=1 | PASS (50) | PASS (50) |
| `test_wave_axis_undo_and_follow_1971` | PASS (30) skips=1 | PASS (68) | PASS (68) |
| `test_wave_undo_row_rule_2086` | PASS (4) skips=1 | PASS (51) | PASS (51) |
| `test_wave_empty_strip_and_undo_1945` | PASS (29) skips=1 | PASS (70) | PASS (70) |
| `test_wave_axes_dialog_1927` | PASS (77) skips=1 | PASS (221) | PASS (221) |
| `test_ase_form_buttons_in_view_1925` | PASS (0) skips=1 | PASS (28) | PASS (28) |
| `test_wave_fit_zoom_undo_1922` | PASS (40) skips=1 | PASS (161) skips=1 | PASS (164) |
| `test_wave_follow_at_reload_1987` | PASS (5) skips=1 | PASS (36) | PASS (36) |
| `test_wave_add_graph_undo` | PASS (22) | PASS (32) | PASS (32) |
| `test_wave_expr_reattach_1734` | PASS (35) skips=9 | PASS (76) | PASS (76) |
| `test_ase_plot_difference_1727` | PASS (53) skips=27 | PASS (209) skips=1 | PASS (211) |
| `test_ase_saved_results_1705` | PASS (85) | PASS (98) | PASS (98) |
| `test_registered_banner_1626` | PASS (10) | PASS (10) | PASS (10) |
| `test_wave_subwindows` | PASS (302) | PASS (610) | PASS (610) |
| `test_wave_tabs` | PASS (56) | PASS (174) | PASS (176) |
| `test_wave_sigbrowser` | PASS (154) | PASS (373) | PASS (373) |
| `test_wave_emptied_undo_plot_2270` | PASS (8) skips=2 | PASS (34) skips=1 | PASS (37) |
| `test_wave_emptied_zoom_door_2271` | PASS (4) skips=1 | PASS (36) | PASS (36) |
| `test_form_stays_above_2272` | PASS (3) skips=1 | PASS (14) | PASS (14) |
| `test_wave_pan_line_axes_form_2207` | PASS (4) skips=1 | PASS (39) skips=1 | PASS (49) |
| `test_wave_made_strip_x_2027` | PASS (9) skips=1 | PASS (22) | PASS (22) |
| `test_wave_noise_log_x_2024` | PASS (11) skips=1 | PASS (26) | PASS (26) |
| `test_wave_overlay_latest_1780` | PASS (167) skips=1 | PASS (801) | PASS (801) |
| `test_wave_split_keeps_axis_kind_1942` | PASS (26) skips=1 | PASS (79) | PASS (79) |
| `test_phase_own_strip_2022` | PASS (24) skips=1 | PASS (48) | PASS (48) |
| `test_calc_number_token_2163` | PASS (44) skips=3 | PASS (56) | PASS (56) |
| `test_wave_sigsearch` | PASS (146) | PASS (250) | PASS (250) |
| `test_wave_sigbrowser_digital` | PASS (26) | PASS (82) | PASS (82) |
| `test_wave_viewer` | PASS (59) | PASS (535) | PASS (538) |
| `test_issue_stamp` | PASS (102) | PASS (102) | PASS (102) |
| `test_home_isolation` | PASS (123) | PASS (123) | PASS (123) |
| `test_startup_quiz` | PASS (738) | PASS (823) | PASS (823) |
| `test_no_untitled_litter` | PASS (28) skips=2 | PASS (29) skips=1 | PASS (29) skips=1 |

Not PASS: none. Run a second time after a TIMEOUT: none.

## Choices built that the cards do not spell out (confirm cards)

One line each; each is built and can be turned.

- **C1.** The X given back is the X of the DELETE, not the X on screen just before the plot (a zoom made in between is not given back to the emptied strip; row `H2270-O2`; as before the second batch).
- **C2.** The store is one key, `xemptied`, in the strip's own dict (as `ytyped`, `xkindby`), so it travels with every copy of the strip: the history's steps, a tab not in view.
- **C3.** The note is taken off a strip that holds a waveform at every write of the model (`wviewer::emptied_note_tidy` in `wviewer::set_graphs`), so no proc that fills a strip has to know of it.
- **C4.** A door that writes the X takes the note off what it hands on; the window on screen keeps its note at `Save State` (row `H2271-F1`).
- **C5.** Only the three forms of the Waveforms window are tied; the nineteen of the ASE-L session window are as they were (two of them are minimized on their own, which a tied window refuses): U2.
- **C6.** A form made while its window is minimized is not tied and comes up as before (row `H2272-M1`; the house rule of the box at Quit).
- **C7.** The form is tied BEFORE it is first shown, so that an X server that reads the tie only when the window is made takes it; openbox then places it over its window (F2).
- **C8.** `wviewer::seen_of` leaves the note out of what "seen as before" compares, with the other keys nobody sees.
- **C10.** The note says when the strip was on Log X (a third word), and a strip whose X kind was changed while it is empty takes nothing from it: such a strip is as before this item at `u` and at the doors (rows `H2270-A8`, `P6`).
- **C9.** Where a strip holds no note (none is known), a door writes the X on screen, as before (row `H2271-A2`).

## Join

All of it is in `src/wave_viewer.tcl`, but for ONE statement of the last pass in
`src/ase_window.tcl` (`ase::ui::do_save_state_as`, the last two rows of the table).

| proc | whose (PLAN, "Where items meet") | what I added | landmark |
|---|---|---|---|
| `wviewer::delete_items` | H | one statement | right after `set out [wviewer::emptied_hold_y $out $view $emp]` |
| `wviewer::state_apply` | H (the undo procs) | one statement | after the `set keep [wviewer::step_keep ...]` statement, before the `if {[string is true -strict [wviewer::dget [wviewer::layout_for $token] sharedx 0]]}` block |
| `wviewer::emptied_x_held` | H (new in the second batch, called by `wviewer::snapshot`) | three lines round the `lset gs $i` that writes the X; header | the comment `(issue 2271: the X of the delete, where the strip holds its note)` |
| `wviewer::seen_of` | H (the undo procs) | one word in the `dict remove` | `xkindby ytyped xemptied` |
| **`wviewer::set_graphs`** | **nobody's in the plan's table** | one statement | after `set gs [wviewer::sw_props_spread [wviewer::sw_normalize $gs]]` |
| `wviewer::axes_dialog`, `wviewer::add_trace_dialog`, `wviewer::delete_dialog` | not in the table (H owns the scaffold) | one statement each | right after `set w [ase::ui::dialog_frame ...]` |
| the five new procs | H | whole | `wviewer::emptied_note_x` to `wviewer::emptied_back_x` sit between `wviewer::emptied_carry_x` and the header of `wviewer::emptied_x_held`; `wviewer::form_tie` sits before the header of `wviewer::delete_dialog` |
| **`wviewer::open`** (the repair pass) | **the second reader names its arm for an open window as item K's ground** | one `if` block, the FIRST statement of that arm | inside `if {[winfo exists $top]} {`, BEFORE `raise_activate_toplevel $top`: `if {[wviewer::forms_raise $top]} { ...diag... ; return 1 }`. A merged arm must ask it before anything takes the window off the screen. Row `H2272-A5` reads the order in the source |
| `wviewer::snapshot` (the repair pass) | not in the table (H's `wviewer::emptied_x_held` is called here) | both `return`s wrapped | `return [wviewer::state_note_off $d]` at the end of the open-window arm; `return [wviewer::state_note_off [dict replace $prev open 0]]` as the last statement. Row `H2271-A5` counts the two and that neither old `return` is left |
| `wviewer::restore` (the repair pass) | not in the table | one statement | right after `if {![wviewer::open $token]} { return 0 }`: `set vdict [wviewer::state_note_off $vdict]`, before the first read of `$vdict` (`wviewer::restore_tabs` gets the same dict) |
| `wviewer::form_tie` (the repair pass) | H | the note: `variable formtied`, `unset -nocomplain formtied($w)` first, `set formtied($w) $over` before `return 1`; the line `namespace eval wviewer { variable formtied ; array set formtied {} }` right above the proc | |
| `wviewer::axes_dialog`, `wviewer::add_trace_dialog`, `wviewer::delete_dialog` (the repair pass) | as above | one more statement each | `catch {wviewer::form_place $w}` right before the proc's last `focus ...` line (after every row of the form is made: the place needs the form's size) |
| the six new procs of the repair pass | H | whole | `wviewer::state_note_off` and `wviewer::emptied_notes_off` sit between `wviewer::emptied_note_tidy` and the header of `wviewer::emptied_back_x`; `wviewer::form_place_xy`, `wviewer::form_place`, `wviewer::forms_up`, `wviewer::forms_raise` sit after `wviewer::form_tie`, before the header of `wviewer::delete_dialog` |

| `wviewer::title_for` (the last pass) | not in the table | the proc's body after `set view [lindex [split $token /] 2]`, and its header | `catch {set untitled [ase::session_getattr $token untitled 0]}`, the `if` that returns `"Waveforms $cell $::ase::untitled_view"`, the `catch` block that reads `$::ase::ui::meta`, then the old `return "Waveforms $cell ($view)"` |
| **`ase::ui::do_save_state_as`** in `src/ase_window.tcl` (the last pass) | **not in the table** (D's are `ase::ui::save_state_modal` and the dialogs, K's `ase::ui::refresh_title`) | one statement | inside `if {$own eq {}} {`, right after `ase::session_adopt $key $target`: `catch {wviewer::retitle $key}` |
| `wviewer::delete_items` (PART 2, issue 2279) | H | one more statement | AFTER the block `if {[llength $view] == [llength $gs]} { ... }` that holds the Y and notes the X, BEFORE `wviewer::set_graphs $token [wviewer::markers_sweep_numbers $out $gone]`: `set out [wviewer::emptied_mark_y $out [wviewer::emptied_by_delete $gs $out $delg]]` |
| **`wviewer::add_trace`** (PART 2) | **not in the table; every plot door of items K and I passes it** | one statement | right BEFORE `wviewer::set_graphs $token [lreplace $gs $gi $gi $G]`, after the `if {$rawok} { ... }` block: `if {$fresh} { set G [wviewer::emptied_fit_y $G] }` |
| **`wviewer::display_raw`** (PART 2) | **not in the table** | one statement | right after `set trs [dict get $G traces]`, BEFORE the `lappend trs [dict create expr $node ...]`: `if {![llength $trs]} { set G [wviewer::emptied_fit_y $G] }` |
| `wviewer::emptied_note_tidy` (PART 2) | H | its test and its `dict remove` | `!([dict exists $G xemptied] || [dict exists $G yemptied])` and `dict remove $G xemptied yemptied` |
| `wviewer::seen_of` (PART 2) | H (the undo procs) | one more word in the `dict remove` | `xkindby ytyped xemptied yemptied` |
| the two new procs of PART 2 | H | whole | `wviewer::emptied_mark_y` and `wviewer::emptied_fit_y`, with their block comment `THE STRIP A DELETE EMPTIED IS FITTED IN Y BY THE PLOT THAT FILLS IT`, sit between the end of `wviewer::emptied_x_held` and the header of `wviewer::delete_in_graphs` |
| `wviewer::emptied_fit_y` (the REPAIR PASS of part 2, ruling Y1) | H | its `wviewer::ytyped_is` line is out; the `dict remove` takes the typed word too | `set G [dict remove $G yemptied ytyped]`, then the blank-ends test and the `dict replace $G y1 {} y2 {}` as they were |
| **`wviewer::regenerate`** (the repair pass of part 2, ruling Y2) | **not in the table; every item's rebuild passes it** | one statement | inside the `wviewer::with_edit` block, AFTER the `if {[xschem raw loaded] >= 0} { ... }` block that fits the blank ranges and right BEFORE `set lefts_ [wviewer::rect_axes [llength $gs]]`: `catch {wviewer::emptied_shared_x $lay}` |
| **`wviewer::fit`** (the repair pass of part 2, ruling Y2) | **not in the table (item I zooms; Fit is nobody's there)** | three places | `set shx2279 {}` right after `set rawok 0`; inside `if {$rawok} {`, AFTER the `foreach G_ $gs` loop that sets `fullxzoom` and `fullyzoom`: `catch {set shx2279 [wviewer::emptied_shared_x [wviewer::layout_for $token] [list $fswf_ $fswl_]]}`; in the loop that blanks the model's ends, an `elseif {[lsearch -exact $shx2279 $gi] >= 0}` arm that blanks `x1` and `x2` of that strip |
| the new proc of the repair pass of part 2 | H | whole | `wviewer::emptied_shared_x`, with its block comment `UNDER SHARED X A STRIP A DELETE EMPTIED READS THE X OF ITS SUBWINDOW`, sits between the end of `wviewer::emptied_x_held` and the block comment `THE STRIP A DELETE EMPTIED IS FITTED IN Y BY THE PLOT THAT FILLS IT` |
| **`wviewer::move_trace_in_graphs`** (the repair pass of part 2, ruling Y6) | **not in the table; pure, and every move and split of the viewer passes it** | one statement and its comment | right AFTER `set S [wviewer::strip_emptied $S]` and before the comment block `a destination that was EMPTY gets its Y range blanked`: `if {![llength [wviewer::dget $S traces {}]]} { set S [dict replace $S yemptied 1] }` |
| **`wviewer::sharedx_toggle`** (the LAST pass of part 2, ruling L1) | **not in the table** | its last statement split in two and one statement between | `set kept [wviewer::empty_keeps_x ... [wviewer::sharedx_keep ...]]`, then `if {$was && !$now} { catch {wviewer::emptied_untick_x $token} }`, then `wviewer::regenerate $token $kept`: the write stands AFTER `kept` is computed and BEFORE the rebuild |
| the new proc of the last pass of part 2 | H | whole | `wviewer::emptied_untick_x`, with its block comment `AT THE UNTICK OF SHARED X A STRIP A DELETE OR A MOVE EMPTIED KEEPS THE X IT READ WITH THE OTHERS`, sits between the end of `wviewer::emptied_shared_x` and the block comment `THE STRIP A DELETE EMPTIED IS FITTED IN Y BY THE PLOT THAT FILLS IT` |
| **`tests/headless/wave_xy_lib.tcl`** (the last pass, ruling L6; the SHARED test library) | **every item whose suite sources it** | `ms_session`: one line changed; a new proc before it | `set d [ms_session_dir $sub]` in place of `set d [file join $::scratch $sub]`; `ms_session_dir` refuses by an error that begins `ms_session: refused` when `::scratch` is unset or empty, when `sub` is empty or the folder is not inside the scratch folder, or when it exists and is no folder |

- **For the last pass's two procs** (the title). After the merge
  `/usr/bin/grep -c 'catch {wviewer::retitle $key}' src/ase_window.tcl` must answer 1 and
  `/usr/bin/grep -n 'wviewer::retitle \$key\|ase::session_adopt \$key \$target' src/ase_window.tcl`
  must show the adopt line and then the retitle line, both inside the arm `if {$own eq {}} {`
  of `ase::ui::do_save_state_as` (row `H2272-T2` is red when the statement is lost or stands
  before the adopt, by reading: the title is then made from the old mark). **For item K**
  (`ase::ui::refresh_title`): `wviewer::title_for` reads the same mark of the session
  (`ase::session_getattr $key untitled`) and says the word through `ase::untitled_view`; a
  change of the ASE-L title's `(unsaved)` cue is not followed by the Waveforms title until
  `wviewer::title_for` is changed with it (row `H2272-T1` holds the word). **For item D**
  (`ase::ui::save_state_modal` and the Save State form): the retitle is in the worker both
  call, not in a form. A neighbour that writes `ase::ui::meta` or calls `ase::session_adopt`
  at another place retitles there too. The title is also what the Command window says of
  the active window (`notify_window_active` in `src/ciw.tcl`, issue 2123) and what the
  rows of `test_ciw_names_waveforms_window_2123` and `test_run_keyboard_stays_2121` compare
  with the window manager's name of the active window: both read the title from the
  product and follow.
- **For item I** (`wviewer::wheel`, `wviewer::wheel_zoom`, `wviewer::pan_x`):
  `wviewer::empty_keeps_x` is NOT changed and answers what it answered. A strip a
  delete emptied now also holds the key `xemptied` (two numbers) in its dict; a proc
  that copies a strip whole carries it, and a proc that fills the strip needs to do
  nothing (the tidy is in `wviewer::set_graphs`).
- **For item K** (`wviewer::reload`, `wviewer::overlay_latest` and the plot doors): none of
  its plot doors is touched. A plot into the emptied strip takes the note off through
  `wviewer::set_graphs`. **The repair pass put one block into `wviewer::open`** (the arm
  for a window that is open; the table above): the plot doors reach it through their
  `wviewer::open $key`. After the merge,
  `/usr/bin/grep -n 'raise_activate_toplevel' src/wave_viewer.tcl` must show the viewer's
  own window raised that way at two lines of `wviewer::open` only (the third line of that
  file raises the DESIGN window, `$wtop`), and
  `/usr/bin/grep -n 'forms_raise \$top' src/wave_viewer.tcl` one line, above the first of
  them. A door of K's that raised the Waveforms window by another road would take a tied
  form off the screen again (rows `H2272-K*b`, `R1` count it). **The notice box of
  `wviewer::notice`** (K's `wviewer::overlay_latest` puts it up) is not changed, but
  `wviewer::forms_raise` now counts it by its name and its tie (`<window>.wvnotice`,
  `wm transient` to the window): a box K names or ties another way falls out of the
  rule, and rows `H2272-K4b` to `K4e` then go red.
- **For item D**: the lines of ASE-L's own dialogs are not touched;
  `ase::ui::dialog_frame` is as it was.
- **For PART 2 (issue 2279), what a merged tree must keep.** After the merge
  `/usr/bin/grep -c 'wviewer::emptied_fit_y \$G' src/wave_viewer.tcl` must answer 2 for
  the lines that are no comment (one in `wviewer::add_trace`, one in
  `wviewer::display_raw`), each BEFORE that proc's `wviewer::set_graphs`: the tidy in
  `wviewer::set_graphs` takes the mark off a strip that holds a waveform, so a call
  placed after the write finds no mark and fits nothing (row `H2279-A6` reads the order
  in the source and lists the procs that ask the rule; rows `H2279-D1` to `D8` go red).
  **For item K** (`wviewer::reload`, `wviewer::overlay_latest`, the plot doors of
  `src/ase_window.tcl`): none is touched; `ase::ui::auto_plot`, `ase::ui::dp_finish` and
  `ase::ui::pd_finish` reach the rule through `wviewer::add_trace`. A plot door that
  put a waveform on a strip by another road than `wviewer::add_trace` would not fit an
  emptied strip. **For item I** (`wviewer::wheel`, `wviewer::wheel_zoom`,
  `wviewer::pan_x`): `wviewer::empty_keeps_x` is not changed by part 2 either; an
  emptied strip now also holds the key `yemptied` (the value 1) in its dict, which a
  proc that copies a strip whole carries and which nothing draws from. **A neighbour
  that empties a strip by `wviewer::delete_in_graphs` directly** (`wviewer::owned_drop`,
  `wviewer::traces_drop` and `wviewer::ovl_tidy` do; a plot's Replace goes by
  `wviewer::clear_graph_traces`) writes no mark, on purpose: only the user's delete
  (`wviewer::delete_items`) does.
  **Papers a neighbour may quote**: issue 2221's Limits and issue 1945's Limits and Open
  5 no longer say that a strip without a unit keeps the old Y window at a plot; a look
  card that plots onto an emptied strip and reads its Y must say the fitted range.
- **For the REPAIR PASS of part 2 (rulings Y1 and Y2), what a merged tree must keep.**
  `wviewer::emptied_shared_x` is asked in exactly two procs, `wviewer::regenerate` and
  `wviewer::fit` (row `H2279-A7` lists the procs that ask it and reads the order in the
  source). In `wviewer::regenerate` the call stands AFTER the strips that hold a
  waveform were fitted (it reads their rects) and BEFORE the read-back
  `set lefts_ [wviewer::rect_axes ...]`; it writes rects only: it must not touch `$keep`
  or the model, or `wviewer::emptied_x_held` stops holding the strips at the results bar
  (issue 2221's Limit, rows `H2279-S5`, `H2271-D1`). In `wviewer::fit` the call stands
  after Fit's own `fullxzoom` loop, inside the same write bracket. **For item I**
  (`wviewer::wheel`, `wviewer::wheel_zoom`, `wviewer::pan_x`): none is touched; a zoom
  or a pan on another strip took the emptied strip with it before and does now. **For
  item K** (`wviewer::reload`, `wviewer::overlay_latest`, the results bar): none is
  touched; each ends in `wviewer::regenerate`, where the emptied strip is given the X of
  the first strip of its sub-window that holds a waveform. A rebuild that does not end
  in `wviewer::regenerate` would leave the emptied strip behind. `wviewer::emptied_fit_y`
  no longer asks `wviewer::ytyped_is`: a merged copy that keeps that line turns rows
  `H2279-A3`, `E3` and `T1` to `T8` red.
- **For ruling Y6 of the repair pass (a strip a MOVE emptied), what a merged tree must
  keep.** The mark is written in two procs and no other (row `H2279-A9` lists them):
  `wviewer::emptied_mark_y` for the delete and `wviewer::move_trace_in_graphs` for
  every move. The statement stands after `wviewer::strip_emptied` (the source strip as
  the move leaves it) and writes the SOURCE strip only; an item that adds a road by
  which a strip loses its last waveform to another strip without passing
  `wviewer::move_trace_in_graphs` leaves that strip unmarked (rows `H2279-M1` to `M8`
  drive the two commands a drop gives). `wviewer::delete_in_graphs` (the roads of
  `wviewer::owned_drop`, `wviewer::traces_drop`, `wviewer::ovl_tidy`) and
  `wviewer::clear_graph_traces` write no mark, as before. A suite that compares the
  whole strip a move emptied to a literal now meets the key `yemptied` in it.
- **For the LAST pass (rulings L1 and L6), what a merged tree must keep.** In
  `wviewer::sharedx_toggle` the call of `wviewer::emptied_untick_x` stands after `kept`
  is computed: `wviewer::sharedx_keep` compares each strip's stored X with the first
  strip's, and judged after the write an emptied FIRST strip that now stores an X would
  make the strips that hold a waveform lose the window they show at the untick. It
  stands before `wviewer::regenerate`, which then gives the emptied strip its stored X.
  Only the untick (`$was && !$now`). An item that changes what `wviewer::fit` stores for
  the strips `wviewer::emptied_shared_x` wrote (it blanks their `x1`, `x2`) need not
  touch the untick: rows `H2279-U1` to `U5` hold the outcome. `ms_session` of
  `tests/headless/wave_xy_lib.tcl` now errors where it deleted outside the scratch
  folder: a suite of another item that sets `::scratch` empty, or hands `ms_session` an
  absolute name or one with `..`, fails at that call with the reason in the error (the
  suites that source the library ran on the display arm after the change: `## Last
  pass`).
- **For the join JV**: part 2's suite `headless/test_wave_emptied_fit_y_2279` is
  registered in both lists right before `headless/test_no_untitled_litter`; the rows
  that cross H and K are `H2279-D5` to `D7` (a Direct Plot and a run's plot onto the
  emptied strip) and `H2279-K2` (`f`, Ctrl-R, the next run); the rows that cross H and
  I are `H2279-S1` to `S15` (the doors under Shared X with an emptied strip, as the
  repair pass of part 2 leaves them: `S2`, `S3`, `S4`, `S7`, `S8`, `S12` and `S15` are
  what ruling Y2 built, the others what had to stay; an item that changes one turns the
  row with its reason).
- **For the join JV** (part 1): the three new suites are registered before
  `headless/test_no_untitled_litter` in both lists; the row that crosses H and I is
  `H2270-K3`/`H2271-K1` (`f` after the cure) and, for K, `H2270-K4`, `H2270-K5` and
  `H2271-K1` (a longer run read with Ctrl-R, a new run).

## Quiz

Three questions in `src/startup_quiz_bank.tcl`, each with a proof that reads the code:

| id | kind | topic (questions in it after this item) | what a designer notices |
|---|---|---|---|
| `wv-emptied-strip-after-undo-of-a-plot` | mc, howto | `Waveform viewer empty strip` (2, a new topic) | after `u` of a later run's plot the emptied strip is on the X it showed |
| `wv-emptied-strip-zoom-dropped-at-a-reload` | tf, myth (false) | the same topic | a zoom made after the delete is not kept by the results bar or a saved state |
| `wv-form-stays-above-its-window` | tf, shipped | `Waveform viewer forms` (4) | `Axes...` stays above the Waveforms window after a click in the plot, and is not modal |

`test_startup_quiz` failed once on the display arm (row A9: my new topic was 29
characters for a budget of 28); the topic is now `Waveform viewer empty strip`, and the
suite passes on the three arms.

`tclsh /home/analog/gbs15/R14/check_lists.tcl /home/analog/g14h`: the bank complete, no
id twice, both lists of `tests/run_regression.tcl` with their terminators, no entry
twice, no stray. The three suites are in `hcases` and `dcases`, before
`headless/test_no_untitled_litter`.

## Gaps I know of

- **The look on the user's own X server is not taken** (issue 2272, Open 1). Everything
  about stacking was measured under openbox on Xvfb; what the user's Windows X server
  does with a tied window is not measured by anything here. I did not file it
  (`owed.sh` is read-only for a builder).
- **A step other than a run's plot that fills the emptied strip** (a Direct Plot from
  the schematic, `ase::ui::dp_finish`; Plot Difference, `ase::ui::pd_finish`; the Plot
  button under Replace: each opens a step with `wviewer::plot_undo_open`, read in the
  code) is not driven: the rows use a run's plot and the walk of `u`/`U`. The cure sits
  in `wviewer::state_apply`, which every step passes.
- **Finding F1 is not cured.**
- **The session-window forms are not tied** (U2), and eight of the nineteen were not
  opened by the probe (`camp_axis_editor`, `incdlg_add`, `listdlg_editor`,
  `output_editor`, `remedy_dialog`, `repair_confirm`, `simdlg_editor`,
  `variable_editor`): none of their code is changed.
- **Row `H2272-V2` raises the window with Tk's `raise`**, not with a real click; the
  real click (XTEST) is in the probes `p35.tcl` and `roadH.tcl` only, which need
  `python3` with Xlib and are not suites.
- The state J (a strip on Log X) is in the probe only, not in a row.
- `np.tcl` states Q1 to Q4 were run on this code only.

## Findings

### F1 (medium, older than both batches, not cured): under Shared X, a door, `f`, then another door or a longer run read with Ctrl-R: the emptied strip reads X 0 to 10u

The emptied strip not the first of its sub-window. The door stores an X in the first
strip and in the emptied one; `f` frees the first strip; the emptied strip's stored X
is then read by nobody (under Shared X a strip is drawn on the first strip's X,
`wviewer::shared_graphs`), and the next rebuild from what is stored draws the empty
strip on the window of a strip that never held a waveform. Measured: the code before
the second batch (`/home/analog/gbs15/R13/NAv/c2/reh/logs/roadz_before.txt`, step 6),
this item's base (`roadz_after.txt` there, step 6; `H/np_before.txt`, state Q) and this
code (`H/reh/logs/roadZ_after.txt`, step 6; `H/np_after.txt`, state Q): X 0 to 1e-05
each time. Not with Shared X off (Q4), not without `f` (Q2: held), not without the
door (Q3). Not built, and why: the rebuild at Ctrl-R is `wviewer::reload` (item K's), and
a cure has to say what a strip with no waveform shows under Shared X when the first
strip is automatic (today: the window of a strip that never held a waveform; the cure:
the first strip's X). That is the choice `what-an-emptied-strip-shows`, which the user
kept: I stopped there. In issue 2271: Limits, and Open 1.

### F2 (low, a confirm card): the three tied forms come up centred over the Waveforms window under openbox

Before: on a free place beside the window (the plot uncovered). Now: over the middle
of the window, over a part of the plot (choice C7). Measured places are in issue 2272,
Limits. The other way (tie after the form is shown) leaves the place as it was under
openbox and risks nothing being tied on an X server that reads the tie only when the
window is made.

### F3 (low, join): one statement in `wviewer::set_graphs`, a proc outside item H's row of the plan's table

`set gs [wviewer::emptied_note_tidy $gs]`, after the `sw_props_spread` line. Without it
every proc that fills a strip (items I and K own some) would have to take the note off.

### F4 (low, older): a waveform added with Graph > `Add Trace...` is no step of the history

`wviewer::add_trace_ok` and `wviewer::add_trace` take no step (read: neither calls
`wviewer::push_undo` nor `wviewer::plot_undo_open`; measured with `wviewer::add_trace`
called directly in the first version of row `H2270-P4`: the history read `{1 0}` after
the add). `u` after it takes back the step before it, and the added waveform goes with
it. Not recorded in an issue; not this item's.

## Decisions that are the user's

Open cards. None is built; the narrower reading the brief names is.

- **U1. The look on the user's own screen (issue 2272, Open 1).** The window manager
  keeps a tied form above its window; openbox does (measured), the user's Windows X
  server is not measured by anything here. The steps are in the issue file as they
  were rehearsed. Filed as a look by the driver, not called done.
- **U2. The nineteen forms of the ASE-L session window** (issue 2272, Open 2): the same
  scaffold makes them and none is tied to the session window; a click in that window
  can put one under it as it could a form of the Waveforms window. Tying them means
  the Campaign form and Campaign Results can no longer be minimized on their own (a
  tied window is minimized with its window only). One question: all of them, all but
  those two, or none.
- **U3. A zoom made between the delete and the later plot, then `u`** (choice C1 above):
  the emptied strip comes back on the X it had when it was emptied, not on the zoom it
  showed just before the plot. One question: which of the two.

The search before building (issues that name an emptied strip: 2221, 1942, 1765, 1945,
1971, 2140, 0176; the owed queue, read only): `rule 1945`, `rule 2221` and `rule 2161`
are open and the user's. The build answers none of their questions.

Not decided here, and not touched: `what-an-emptied-strip-shows` (today it goes on
showing what it showed; that stays) and `rule-1945-emptied-strip-given-a-waveform-again`
(the Y fit). The build changes nothing an emptied strip shows while it is empty,
nothing of its Y, nothing of the move and the split; it did not need either choice.

## What the driver must decide

- **F1 (medium).** Under Shared X, a door, `f`, then another door or a longer run: the
  emptied strip reads 0 to 10u. Older than both batches, not cured, recorded in issue
  2271 (Limits, Open 1). Its cure needs the choice the user kept
  (`what-an-emptied-strip-shows`, here: under Shared X with the first strip automatic)
  and meets item K's `wviewer::reload`: a card for the user, or recorded as it is.
- **F2 (low).** The three tied forms come up centred over the Waveforms window under
  openbox, over a part of the plot (before: beside the window). Confirm, or tie after
  the form is shown.
- **U2 (the user's).** The nineteen forms of the ASE-L session window are not tied.
- **The look of issue 2272 on the user's own screen** is for the driver to file
  (`owed.sh add look`); the steps are in the issue file, Open 1, as rehearsed.
- **F3 (low, join).** One statement in `wviewer::set_graphs`, outside item H's row.

## About my own runs

- **Clock (every time from `date`, MST, 12 December 2026).** Began 18:43:51. Reading
  and writing until 19:14:07, when the first start went to the guard. The guard held
  it until 20:40:07 (its own line: `ok_to_run: waited 5160 s`): the file
  `/home/analog/gbs15/R13/HOLD` stayed until 20:38:32, and the other tree's whole
  regression it was set for had ended at 19:57:50 (read from that run's own files). At
  20:38 I sent the driver ONE notice of that with SendMessage (no hand-back, nothing
  asked); I did not touch the HOLD file and started nothing round the guard. During
  the hold I ran only text checks in plain `tclsh` (`info complete`, `check_lists.tcl`,
  the four pure helpers pulled out of the source text, `issue_stamp.tcl`) and read,
  never wrote, the other tree's run files (`/home/analog/port_1915m/out/t1/`, the head
  of its verdict file) to learn whether that run had ended; no xschem, no build, no
  suite. Other waits of the guard:
  5820 s (the guard's own lines in `H/logs/fam_*.txt`: a second hold from 21:12:16 to
  about 22:35, and the load over the guard's bound), 10980 s in all. Time without the
  guard's waits: about 83 minutes at 23:10:05, of the 130; in the second hold I also
  wrote (the Log X rule and its rows, the papers), with nothing started.
- **Every start** went through `sh /home/analog/gbs15/R14/ok_to_run.sh && nice -n 15
  ionice -c 3 ...`, with `env -u DISPLAY AUDIT_DISPLAY=private` and
  `TMPDIR=/home/analog/t14/h`, one process tree at a time (the runners `H/rs.sh`,
  `H/fam.sh`, `H/pr.sh`, `H/reh/run.sh`); the probes under `ulimit -v 4194304` and
  `timeout 400`. No build (no C changed; the copy's binary is the driver's), no
  `make`, no full regression, no sub-agent, no `kill` of any kind. The simulator ran
  only inside the four roads in the user's form (the fixed copy, `num_threads=2`),
  one run at a time, writing in the scratch workareas under `H/reh/`.
- **A slip, mine:** early on I undid my own first edit of `src/ase_window.tcl` with
  `git checkout HEAD -- src/ase_window.tcl`. It discarded only that edit (27 lines of
  mine, nothing else was changed in the file), but the form is one step from a
  forbidden one; I should have edited the lines back by hand.
- **The shared logs.** Newest `/tmp/Xschem.log.*` before my first start: 12 14:56:35;
  after my last: 12 14:56:35 (the same: none of mine). My runs' logs went to my temp folder.
- **Autosave files** (`*~.sch`, `*~.sym`, outside `tests/headless/.scratch`) in the copy:
  0 at the start, 0 at the end. `/tmp/xschem_emergencysave_*`: 15 folders named `blk_*` and `tb_*` dated 20:49:31 to 20:49:42 appeared while my runs were under way; none names a cell of my fixtures (`tbhu`, `tbhd`, `tbhf`, `tbnp`, `tbp`, `bench`, `tb_bandgap`), my runs at that minute ended with exit 0, and I did not touch them.
- **My temp folder and scratch at the end:** my temp folder `/home/analog/t14/h` is empty; the four copies of the user's settings the roads ran in (`H/reh/home.*`) are removed; kept in `H/`: the runners, the probes and their outputs, `logs/`, `reh/logs/`, the two scratch workareas `reh/waA` and `reh/waB` (a copy of the test library's bandgap bench each); `tests/headless/.scratch` holds nothing.
- `owed.sh`: `show` only, once (the search for the user's open questions). `NUMBERING.md`: not edited. Nothing committed. Nothing written
  outside `/home/analog/g14h`, `/home/analog/gbs15/R14/H` and `/home/analog/t14/h`.

## Files (git status --short of the copy)

```
M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/2221-waveform-viewer-a-delete-leaves-the-windows-of-the-strips-that-stay.md
 M src/startup_quiz_bank.tcl
 M src/wave_viewer.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2270-waveform-viewer-the-strip-a-delete-emptied-keeps-its-x-after-u-of-a-later-plot.md
?? doc/claude/issues/2271-waveform-viewer-a-zoom-on-an-emptied-strip-is-dropped-at-another-result-and-in-a-saved-state.md
?? doc/claude/issues/2272-waveform-viewer-a-form-of-the-waveforms-window-stays-above-that-window.md
?? doc/claude/left_1915_batch/receipts/R14-H-fix.md
?? tests/headless/test_form_stays_above_2272.tcl
?? tests/headless/test_wave_emptied_undo_plot_2270.tcl
?? tests/headless/test_wave_emptied_zoom_door_2271.tcl
```


## The repair pass

The repair pass of 13 December 2026, by the driver's rulings R1 to R5 on the second
reader's report (F1 to F9 there). Its builder is another one than the item's. Probes,
logs and the roads in the user's form: `/home/analog/gbs15/R14/Hp1/` (`logs/` one file a
run, `reh/logs/` the roads, `pf6_1366.txt`). **Where a section above says something
else, this section holds**: the place of the forms (choice C7, finding F2, the table of
the user's form: "over the Waveforms window"), the Limit "takes the form off the screen
and back" of issue 2272, the sentence "The state file holds the strip's X and no note",
the row counts, and the topic count of the quiz (`Waveform viewer forms`: 5).

**Verdict: done.** R1, R2, R3, R4 and R5 are built; nothing was stopped. One sibling of
F1 that the pass met was cured with it (the window's notice box alone: below). No C, no
change outside `src/wave_viewer.tcl` in the product but the quiz bank: `raise_toplevel`
in `src/xschem.tcl` is NOT changed (R1 could be decided in the viewer's own code).

### Procs changed or added by the pass (full names; all in `src/wave_viewer.tcl`)

| proc | what |
|---|---|
| `wviewer::open` | CHANGED, its arm for a window that is open: asks `wviewer::forms_raise $top` first and returns when that answered 1 (R1). The reader names this arm as item K's ground: see `## Join` |
| `wviewer::form_tie` | CHANGED: leaves a note of the tie (`formtied($w)`, a namespace array declared right above it) |
| `wviewer::forms_up` | NEW: the tied forms of a window that are on the screen with it, lowest first |
| `wviewer::forms_raise` | NEW: 1 when the window has such a form, or its notice box (`wviewer::notice`), on the screen: the window raised and above it every window tied to it, in the order they stand in; nothing withdrawn, no activation, no focus |
| `wviewer::form_place_xy` | NEW, pure: the rule of R2, by numbers |
| `wviewer::form_place` | NEW: a tied form, made and not yet shown, given that place and shown |
| `wviewer::add_trace_dialog`, `wviewer::delete_dialog`, `wviewer::axes_dialog` | one statement each, `catch {wviewer::form_place $w}`, right before the proc's last `focus` |
| `wviewer::state_note_off` | NEW, pure: a state's viewer dict with the key `xemptied` off every strip (flat keys and each tab) |
| `wviewer::emptied_notes_off` | NEW, pure: the same over a list of strips |
| `wviewer::snapshot` | CHANGED: both its `return`s hand on `wviewer::state_note_off` of what they returned (R3) |
| `wviewer::restore` | CHANGED: one statement after its `wviewer::open`: the dict is read through `wviewer::state_note_off` (R3) |

`src/startup_quiz_bank.tcl`: the tip `wv-form-stays-above-its-window` says what a run's
plot does (one sentence, one more term in its proof; its text was shortened to stay
inside the bank's budget for an explanation); a new tip
`wv-form-comes-up-beside-its-window` (mc, howto, topic `Waveform viewer forms`, now 5 of
6). The two tips of the topic `Waveform viewer empty strip` are true as they stand.
`tests/run_regression.tcl` is not changed by the pass.

### What each ruling became

**R1 (F1 HIGH).** `wviewer::open`, asked for a window that is open, first asks
`wviewer::forms_raise`. With a form on the screen that `wviewer::form_tie` tied to that
window (its note, asked again of the window: there, still tied, mapped) the window is
raised with a plain `raise`, then every window tied to it in the order they stand in
(the forms; the notice box stays above them); nothing leaves the screen, and neither
`xschem activate_window` nor `focus` is called. Otherwise the window is opened again as
it always was. Measured after the cure:

- the reader's roads K6 and K7 in the user's form at 1366x768, real clicks and keys
  (`reh/sc/roadP.tcl`, `reh/logs/roadP_after_1366.txt`, steps 5 and 6): the schematic
  clicked (selected=1), the Waveforms window clicked, Graph > `Add Trace...`, a click in
  `Expression:`, the key `1`, the run ends and plots: the window manager's active window
  is `Add Trace`, the keys `2`, Delete, BackSpace land in the field (`12`, `12`, `1`), the
  sheet reads modified=0 selected=1, the session log holds 0 lines `xschem delete`. The
  same with `Axes...` and its field `Y min` (active window `Axes`). At 1920x1080
  (`roadP_after_1920.txt`) what was seen is the field's text and the active window, and
  they hold as at 1366x768; the road's click on the sheet (a fixed place) met no device
  there (selected=0 before and after the keys, on both roads), so "a Delete does not
  delete the selected device" was seen in the user's form at 1366x768 only (corrected by
  the last pass, ruling L4). The as-found figures are the reader's
  (`Hv/reh/logs/roadK6_after_1366.txt`: active window the schematic, `xschem delete`
  logged, modified=1 selected=0).
- `Delete...` (a list, no field), measured on the suites' viewer with real keys: as found
  it lost the keyboard exactly as the other two (row `H2272-K3d` red: BackSpace and Delete
  landed on `.drw`, the wire deleted); now it keeps it.
- Two sessions (`pf6.tcl`, `pf6_1366.txt`): with the keyboard in a form of window 1, a
  run of session 2 ends and plots (its window with a form of its own up, and with none):
  form 1 never left the screen and the keyboard is in its field afterwards in both.
- **A sibling with the same cause, cured in the pass (the rules: siblings are cured in
  the same pass): the window's notice box ALONE.** The box of `wviewer::notice` (Overlay
  Latest's sentences) was tied to its window before the item. Probe `pf7.tcl` at
  1366x768, the same on the binary of `/home/analog/g13trunk` and on the copy before
  this cure (`pf7_before_1366.txt`, `pf7_after_1366.txt`, both written before the cure):
  the box up with no form, the keyboard in it, a run ends and plots: the box left the
  screen once, the window manager's active window is the schematic, a real Delete lands
  on `.drw`, the wire is deleted, modified=1, the box still there. `wviewer::forms_raise`
  now counts the box as it counts a form. Rows `H2272-K4a` to `K4e`: the box does not
  leave the screen, the keyboard stays in it, the real Delete closes it (any key does
  there), the sheet is as it was, no `xschem delete` in the session log. The flows that
  put the box up are Overlay Latest's four sentences (`wviewer::notice` has no other
  caller in `src/`); its suite `test_wave_overlay_latest_1780` is green on both arms
  after the cure.

**R2 (F2 MEDIUM).** One rule, `wviewer::form_place_xy`: level with the window's top
edge; at its right edge when the whole form is then on the screen; else with its right
edge at the window's left edge; else flush with the screen's edge on the side with more
room; always whole on the screen. `wviewer::form_place` asks for the place once, before
the form is first shown (`wm withdraw`, the size worked out, `wm geometry`,
`wm deiconify`). Measured under openbox: the form stands where the rule put it at both
sizes and all three places (the window manager did not move it), on the suites' viewer
(row `H2272-P1`; `logs/probe_test_form_stays_above_2272_r2_{1366x768,1920x1080}.out`)
and in the user's form (`roadP_after_1366.txt` and `roadP_after_1920.txt`, steps 2 and
4: 12 lines each, every one `whole on the screen=1 ; OK in view=1 Cancel in view=1`).
In the user's form the forms are 494x253 (`Axes...`), 954x445 (`Add Trace...`) and
324x307 (`Delete...`) with their frames. Share of the plot's canvas under the form:

| the Waveforms window | `Axes...` | `Add Trace...` | `Delete...` |
|---|---|---|---|
| 1366x768, where it opens (60,60, 685 wide) | 0% beside | 30% flush right (first cut: 60%) | 0% beside |
| 1366x768, left edge | 0% | 24% flush right | 0% |
| 1366x768, middle | 7% flush right | 55% flush right | 0% |
| 1366x768, right edge | 0% at its left | 24% flush left | 0% at its left |
| 1920x1080, where it opens (60,60, 962 wide) | 0% | 2% flush right | 0% |
| 1920x1080, left edge | 0% | 0% beside | 0% |
| 1920x1080, middle | 0% | 21% flush right | 0% |
| 1920x1080, right edge | 0% | 0% at its left | 0% |

What the rule does to F6 (two windows, a form each; `pf6_1366.txt`): each form is placed
by its own window, so two windows that stand over each other give forms that stand over
each other. Measured at 1366x768 with the windows at 60,60 and 287,0: the forms at 745,60
and 953,0 (the second flush with the screen's edge), 34645 pixels of one under the other,
the SECOND form's `OK` under the first form (corrected by the last pass: the line of
`pf6_1366.txt`, "OK of form 1 in view=0", is the first form's `OK` under the second
WINDOW); each form above its own window. LOW, as F6
was; in issue 2272, Limits.

**R3 (F3 LOW).** No state file holds the key: `wviewer::state_note_off` where a state
leaves the viewer (`wviewer::snapshot`, the window open or closed) and where one comes
in (`wviewer::restore`). The window's own model keeps its note (row `H2271-F1` as it
was). Row `H2271-S1` reads the FILE on disk for the four cases (an X typed, Log X ticked,
a pan with the key Right, the strip moved to the top), `H2271-S2` a file written with the
key: saved again with its window not opened, and opened. The sentences of issues 2271
("What it does now", Limits) and 2270 (Limits) are rewritten to what was measured.
Cost (plain `tclsh`, `Hp1/t_note_off.tcl`): 0.14 ms a call over 160 strips with 80
notes, 0.04 ms with none; `wviewer::form_place_xy` 1 us.

**R4 (rows).** `H2272-V2`: no fixed wait; it waits until no `_remap_verify` is pending
and for the raise as something that happens (the sheet's window put above the Waveforms
window first, then the window above it again), then reads. `H2272-M1`: the comment and
the wait name the timer (`hf_no_remap`); the 700 ms and the 400 ms are gone. `H2270-L3`
holds the card's road in a replay (the delete, a later run's plot, a click, `u`: the live
lines are the delete and `wviewer::set_target_strip` of the click), `H2270-L4` a door of
issue 2271 (the delete, a box in the emptied strip, the results bar).

**R5 (papers, the look).** Issue 2272: the sentence that ended on its colon; the
sections "Where the form comes up" and "A plot made while a form is up"; Limits; Open 1.
Issue 2271 and 2270: the sentences of F3, the bullet that stood outside its bullet, U3's
wider wording in the Limit (the card's question is the driver's). The look card
`/home/analog/gbs15/R14/cards/H_look.md`: see "The look card" below.

### Rows, and how each was seen red

"As found" = the copy as the pass found it (`Hp1/wave_viewer.asfound.tcl` put in place of
`src/wave_viewer.tcl` for the run and taken out again; md5 checked after each swap);
"before the batch" = the binary of `/home/analog/g13trunk`.

| row | red on | the red line (got, then expected) |
|---|---|---|
| `H2272-K1b` (`K2b`, `K3b` the same) | as found, 1366x768 | `{1 1 1 {1 1 1 1}}` (exp `{1 1 0 {1 1 1 1}}`): the form left the screen once |
| `H2272-K1c` | as found, 1366x768 | `{0 0}` (exp `{1 1}`) |
| `H2272-K1d` | as found, 1366x768 | `{{{.drw BackSpace} {.drw Delete}} 0 {0 0 1}}` (exp `{{{field BackSpace} {field Delete}} 1 {1 1 0}}`) |
| `H2272-K3d` (`Delete...`) | as found, 1366x768 | `{{{.drw BackSpace} {.drw Delete}} 1 {0 0 1}}` |
| `H2272-K1e`, `K2e`, `K3e` | as found, `--logdir`, 1366x768 | `{{xschem delete}}` (exp `{}`) |
| `H2272-K4b` (the notice box alone) | the pass's code without the sibling's cure, `--logdir`, 1366x768 | `{1 1 1 1 1 0 0}` (exp `{1 1 0 1 1 1 1}`): the box left the screen once, the keyboard not in it |
| `H2272-K4c` | the same | `{{{.drw Delete}} 1 {0 0 1}}` (exp `{{{box Delete}} 0 {1 1 0}}`) |
| `H2272-K4e` | the same | `{{xschem delete}}` (exp `{}`) |
| `H2272-R1` | as found | `{{1 1} 1 1 1 .drw 1}` (exp `{{1 1} 1 1 0 .drw 1}`) |
| `H2272-R2` | as found | `{1 1 1 .x1}` (exp `{1 1 0 .drw}`) |
| `H2272-R3` | as found | `{1 1 1 1}` (exp `{1 1 1 0}`) |
| `H2272-P1` | the pass's code without R2 | every form `... 1 1 1 0 0 0` or `... 1 1 1 1 0 0` (exp `... 1 1 1 1 1 1`): not beside, not level, not at the rule's place |
| `H2272-A4`, `A5` | as found (no display) | `invalid command name "wviewer::form_place_xy"` / `"wviewer::forms_up"` |
| `H2271-S1` | the pass's code without R3 | `{typed {0 1 1} 1 1 1} {logx {0 1 1} 1 1 1} {pan {0 1 1} 1 1 1} {moved {0 1 1} 1 1 1}` (exp `... 0 1 1` each): the word in the file once a case |
| `H2271-S2` | the same | `{1 1 0 {0 0 1 0} {1e-09 4e-09} {1e-09 4e-09}}` (exp `{1 0 0 {0 0 0 0} ...}`) |
| `H2271-A5` | as found (no display) | the group stops: the helper is not there |
| `H2270-L3` | before the batch, `--logdir` | the session's end `{{v(b) {}} {{0 1e-08} {0 1e-05}}}` against the replay's `{{v(b) {}} {{0 1e-08} {0 1e-08}}}` |
| `H2270-L4` | before the batch, `--logdir` | `{3 0 1 {1 2 0 1} {{0 1e-08} {0 1e-08} {2.498e-09 4.573e-09} {0 1e-08}}}` |

Controls, green on both: `H2272-R4` (a minimized window comes back with its form),
`H2272-K*a` (the road's premises), `H2270-L3` and `L4` on the item's first cut (they pin
what the item cured). All the reds of the as-found code above were read at 1366x768; at
1920x1080 the as-found code was not run by the pass (the reader found the keyboard kept
there on its fixture).

A row of mine that was red for a wrong reason, and its repair: `H2272-R2` read Tk's
keyboard widget as the plot's canvas on the cured code. The pointer rested over the
plot's place, and a plot under the pointer takes the keyboard when the pointer comes
into it, as it always did. The two rows now park the pointer on the form first.

Every wait of the new rows is for something that happens, with a bound: the plot's own
opening of the window (a trace on `wviewer::open`), the end of the timers a plot leaves
(`_remap_verify`, `ase::ui::kbd_back`) read in `after info`, a key's arrival at a widget
(a bindtag put first on the field, the two canvases and the two toplevels), the window
manager's active window read with `xprop`. I read the rows' polls for a record made at
a return (section 55 of the rules): `hf_realkey` notes the count BEFORE it sends the key.

### Choices built that the rulings do not spell out

One line each: what was asked, what is built, the other option; and how to undo it
(added by the last pass, ruling L4; the places are procs of `src/wave_viewer.tcl` unless
another file is named, and "by reading" marks what was not run with the line taken out).

- **P1 (R1).** The ruling names "a plot". Built: EVERY door that opens the open window
  again while a tied form of it is on the screen is raised in place with the keyboard
  left alone, the window's own entries of the ASE-L window (the `~` button, Tools >
  `Waveform Viewer`) and a state loaded included: the viewer cannot tell who asked
  without a change to the doors (item K's). Other option: the doors a hand pressed for
  give the Waveforms window (or its form) the keyboard, as they do with no form up.
  How to undo: for every door at once, the arm `if {[wviewer::forms_raise $top]} { ...
  return 1 }` of `wviewer::open` taken out (the first cut again: rows `K1b` to `K4b` and
  `R1` to `R3` go red, the closing read's run of the as-found code). For the hand's doors
  alone there is no line in the viewer: `ase::ui::open_viewer` (`src/ase_window.tcl`,
  item K's) would give the keyboard to the form after `wviewer::open` answered.
- **P2 (R1).** What "a form tied to a Waveforms window" is: a form `wviewer::form_tie`
  tied (its own note), asked again of the window itself; AND the window's notice box
  (`<window>.wvnotice`, tied by `wviewer::notice`), because it lost the keyboard the same
  way (the sibling above). Other option: forms only, the box alone left going off and on
  with its window, a key typed for it landing on the sheet (as before the item).
  How to undo: the lines of `wviewer::forms_raise` that add `$top.wvnotice` to its list
  (`set nb` and the `if` under it); by reading, row `H2272-K4b` then goes red (the box
  leaves the screen with its window).
- **P3 (R1).** "Raises the window and then the form": every window tied to the window is
  raised above it in the order it stood in, so a notice box stays above a form.
  How to undo: the loop `foreach w $order` of `wviewer::forms_raise` taken out, so that
  only the forms of `wviewer::forms_up` are raised; row `H2272-R3` is its fence (by
  reading).
- **P4 (R1).** Where a plain raise does nothing for a window on the screen (WSLg, issue
  0054), a plot with a form up does not bring the window forward. Other option there:
  off the screen and back, and the keyboard put back by hand afterwards.
  How to undo: no line to flip. The other option is new code in the same arm of
  `wviewer::open` (off the screen and back, then the keyboard handed to the form that
  had it); what the user's X server does is asked by step 14 of the look card.
- **P5 (R2).** "Always whole on the screen" wins over "level with the top edge": a form
  taller than the room under the window's top edge is moved up.
  How to undo: the line `if {$y + $fh > $sh} { set y [expr {$sh - $fh}] }` of
  `wviewer::form_place_xy`; row `H2272-A4` holds the numbers (red with it, by reading).
- **P6 (R2).** The frame the window manager draws is read off the Waveforms window and
  counted for the form (the ruling speaks of edges, not of frames).
  How to undo: `bl` and `bt` left at 0 in `wviewer::form_place` (its `regexp` arm taken
  out): the place is then counted from the windows' inner edges.
- **P7 (R2).** With the same room at both sides and room at neither: flush right.
  How to undo: `>=` made `>` in the arm `elseif {$sw - $right >= $wx}` of
  `wviewer::form_place_xy` (flush left on a tie); row `H2272-A4` holds the rule's numbers.
- **P8 (R2).** The place is asked while the form is not yet on the screen (`wm withdraw`,
  `update idletasks`, `wm geometry`, `wm deiconify`), so the form is shown once. Other
  option: shown where the window manager puts it and then moved (it jumps). The
  `update idletasks` runs what waits for an idle moment a little earlier than before
  (inside the three form procs): named here because it is the one line of the pass that
  touches the order of things; the family is green with it.
  How to undo: the three statements `catch {wviewer::form_place $w}` taken out of
  `wviewer::add_trace_dialog`, `wviewer::axes_dialog` and `wviewer::delete_dialog`: the
  place is the window manager's again, as on the first cut (row `H2272-P1` goes red).
  For the other option alone: `wm withdraw` and `wm deiconify` taken out of
  `wviewer::form_place`. What the `update idletasks` runs early is in issue 2272, Limits
  (a finished run's plot; the closing read's F1).
- **P9 (R2).** A form made while its window is minimized (untied, choice C6) is not
  placed either: as before.
  How to undo: nothing to flip in the placing: `wviewer::form_place` returns at its
  first `if` for a form that `wviewer::form_tie` did not tie (choice C6).
- **P10 (R2).** The rule holds every time a form is opened: a form dragged away and
  opened again comes up by the rule (before the item the window manager also placed it
  anew each time).
  How to undo: no line to flip; the other option (a dragged form comes up where it was
  left) is a note of the place kept per window and asked before the rule. Not built.
- **P11 (R3).** ONE place where a state leaves the viewer and one where it comes in,
  for every strip, instead of a line at each door of `wviewer::emptied_x_held`. The
  state handed on with its window CLOSED loses the key too (a file with the key, loaded
  and saved again without the viewer opened).
  How to undo: `wviewer::state_note_off` taken out of the two `return`s of
  `wviewer::snapshot` and of the statement after `wviewer::open` in `wviewer::restore`;
  row `H2271-S1` goes red (seen by the repair pass: "the pass's code without R3").
- **P12 (R3).** The results bar and `wviewer::display_raw` (no state file) are as the
  item left them: there a strip that names an X of its own keeps its note in the
  window's model.
  How to undo: nothing was built here, so there is nothing to undo.
- **P13 (rows).** In the suite's rows the schematic and the Waveforms window are "clicked"
  by giving them the keyboard (`focus -force`) and waiting until the window manager says
  its window is the active one; the keys are real (`tests/headless/real_keys.py`). Real
  clicks are in the roads in the user's form only (the tree has no click helper, and the
  pass did not add one).
  How to undo: a click helper beside `tests/headless/real_keys.py` and the `focus
  -force` of the suite's `hf_kbd_at` replaced by it.
- **P14 (the look).** The card starts the run AFTER the form is up and typed into (a hand
  cannot open the form, click and type within the run's ten seconds); the reader's road
  K6 starts the run first. Both orders were driven.
  How to undo: in the card, the run's two steps (15 and 16 as it is numbered now) put
  before the form's steps 10 and 11.

### The search before building (point 76 of the rules)

`/usr/bin/grep -rln` under `doc/claude/issues` for `transient`, `stays above`,
`raise_activate_toplevel`, `keyboard` with `Waveforms`: issues 0054, 0616, 0843, 1340,
2121, 2165, 2227 and the item's three; none is an open question the user kept on where
a form comes up or on the keyboard at a plot. `tests/headless/owed.sh show` (read only):
`rule 1945`, `rule 2221`, `rule 2161` are open and not touched (this pass changes nothing
an emptied strip shows). Issue 2279 (H part 2) is not started.

### Neighbouring states driven after the cure

| state | what it did |
|---|---|
| the window and its form under the sheet's window, the keyboard in the sheet, a run plots | both come forward, the form never left the screen, the keyboard stays in the sheet (row `R1`) |
| the window's own entry of the ASE-L window with a form up | the same, the keyboard not moved (row `R2`; choice P1) |
| a notice box of the window above the form, a run plots | the box stays above the form (row `R3`) |
| the notice box alone with the keyboard in it, a run plots | the box stays on the screen with the keyboard; a real Delete closes it; the sheet as it was (rows `K4`) |
| no window manager (`AUDIT_WM=none`), the form suite on the display arm | PASS, 11 checks, 5 `skip:` lines (the rows V2, V3, V5, M1, P, R and K name the window manager they need) |
| the window minimized with its form, a run plots | both come back, the form above, tied (row `R4`) |
| a second session's run plots, the keyboard in a form of the first | form 1 stays, the keyboard in its field afterwards (`pf6_1366.txt`) |
| two forms' places with two windows | each by its own window; they can lie over each other (above) |
| no display | `wviewer::forms_up` {}, `wviewer::forms_raise` 0, `wviewer::form_place` {} (row `A5`); the state-file rule is pure (row `H2271-A5`) |
| a state file of before the item (no key) | read and written to the letter (`wviewer::state_note_off` hands back the same value; rows `H2271-A5`, the family's state suites) |
| a state file written by the first cut (with the key) | read without it; saved again without it (row `H2271-S2`) |

Not driven: a Direct Plot, a Plot Difference, the plot button and Session > `Load State`
with a form up (the same arm of `wviewer::open`, read in the code); WSLg; a campaign's
point or `Re-run Point` ending with a form up.

### What was run by the pass

Every start went through the guard, niced, with `TMPDIR=/home/analog/t14/hp1`, on a
private display under openbox (`AUDIT_DISPLAY=private`, `DISPLAY` unset), one process
tree at a time: `Hp1/rs.sh` (one suite on one arm through `tests/headless/run_suites.sh`),
`Hp1/pr.sh` (one script through `tests/headless/gated_xschem.sh`), `Hp1/reh/run.sh` (the
start line typed in a scratch workarea). Logs: `Hp1/logs/`, one file a run.

The item's three suites on the final code (`Hp1/logs/fam3_verdicts.txt`):

| suite | `--nogui` | display 1920x1080 | `--logdir` | display 1366x768 | as the regression starts it |
|---|---|---|---|---|---|
| `test_wave_emptied_undo_plot_2270` | PASS 8 | PASS 34 | PASS 39 | PASS 34 | 1 whole `OVERALL: ok (39 checks)` line, 0 `skip:`, files left: none |
| `test_wave_emptied_zoom_door_2271` | PASS 5 | PASS 40 | PASS 40 | PASS 40 | 1 whole `OVERALL: ok (40 checks)` line, 0 `skip:`, files left: none |
| `test_form_stays_above_2272` | PASS 5 | PASS 42 | PASS 46 | PASS 42 | 1 whole `OVERALL: ok (46 checks)` line, 0 `skip:`, files left: none |

"As the regression starts it" = the suite's script started directly with the session log
on (`--logdir`), from the copy's root: one whole line `OVERALL: ok (N checks)` each, no
`skip:` line, no autosave and no untitled file left in the copy's root. `skip:` lines
elsewhere: `wave_emptied_undo_plot_2270` 2 on `--nogui`, 1 on the display arm, 0 on
`--logdir`, 1 at 1366x768; `wave_emptied_zoom_door_2271` 1 on `--nogui`, 0 on the
display arm, 0 on `--logdir`, 0 at 1366x768; `form_stays_above_2272` 1 on `--nogui`, 4
on the display arm, 0 on `--logdir`, 4 at 1366x768 (each names the arm or the window
manager it needs). With no window manager (`AUDIT_WM=none`) the form suite's display arm
is PASS with 11 checks and 5 `skip:` lines.

The family, on `--nogui` and on the display arm at 1920x1080: 68 suites. The 37 other
suites of the receipt's table above (the fences `test_startup_quiz`, `test_issue_stamp`,
`test_no_untitled_litter`, `test_home_isolation` and the banner fence
`test_registered_banner_1626` are among them), the 21 suites the second reader ran
beyond it, and 10 that a search of `tests/headless` for the procs and the forms the pass
touches added (`test_ase_persist`, `test_ase_window`, `test_noise_run_plots_2147`,
`test_reload_row_with_no_curve_2021`, `test_results_select`,
`test_wave_sharedx_user_strip_2082`, `test_wave_sigbrowser_i11`,
`test_wave_sigbrowser_i1315`, `test_ase_simchoice_1395`, `test_fluid_capture_1817`). It
was run twice, whole: once before the sibling's cure (`Hp1/logs/fam_verdicts.txt`) and
once on the final code (`fam3_verdicts.txt`: the table below, the checks passed on each
arm). Between the two, after the cure: the form suite on its arms, the notice box's
own suite `test_wave_overlay_latest_1780` and five others, all PASS
(`fam2_verdicts.txt`).

All 68 suites PASS on both arms in the second run. Checks passed:

| suite | `--nogui` | display |
|---|---|---|
| `test_wave_delete_keeps_windows_2221` | 4 | 76 |
| `test_wave_clear_all_undo_2222` | 5 | 29 |
| `test_wave_keep_selected_2161` | 7 | 84 |
| `test_wave_axes_form_strip_2142` | 3 | 64 |
| `test_wave_zoom_other_scale_2141` | 10 | 72 |
| `test_wave_wheel_two_scales_2187` | 12 | 165 |
| `test_wave_grid` | 525 | 782 |
| `test_wave_undo_view_1781` | 8 | 50 |
| `test_wave_axis_undo_and_follow_1971` | 30 | 68 |
| `test_wave_undo_row_rule_2086` | 4 | 51 |
| `test_wave_empty_strip_and_undo_1945` | 29 | 70 |
| `test_wave_axes_dialog_1927` | 77 | 221 |
| `test_ase_form_buttons_in_view_1925` | 0 | 28 |
| `test_wave_fit_zoom_undo_1922` | 40 | 161 |
| `test_wave_follow_at_reload_1987` | 5 | 36 |
| `test_wave_add_graph_undo` | 22 | 32 |
| `test_wave_expr_reattach_1734` | 35 | 76 |
| `test_ase_plot_difference_1727` | 53 | 209 |
| `test_ase_saved_results_1705` | 85 | 98 |
| `test_registered_banner_1626` | 10 | 10 |
| `test_wave_subwindows` | 302 | 610 |
| `test_wave_tabs` | 56 | 174 |
| `test_wave_sigbrowser` | 154 | 373 |
| `test_wave_pan_line_axes_form_2207` | 4 | 39 |
| `test_wave_made_strip_x_2027` | 9 | 22 |
| `test_wave_noise_log_x_2024` | 11 | 26 |
| `test_wave_overlay_latest_1780` | 167 | 801 |
| `test_wave_split_keeps_axis_kind_1942` | 26 | 79 |
| `test_phase_own_strip_2022` | 24 | 48 |
| `test_calc_number_token_2163` | 44 | 56 |
| `test_wave_sigsearch` | 146 | 250 |
| `test_wave_sigbrowser_digital` | 26 | 82 |
| `test_wave_viewer` | 59 | 535 |
| `test_issue_stamp` | 102 | 102 |
| `test_home_isolation` | 123 | 123 |
| `test_startup_quiz` | 739 | 824 |
| `test_no_untitled_litter` | 28 | 29 |
| `test_ase_plot` | 31 | 161 |
| `test_ase_plot_outputs` | 131 | 295 |
| `test_ase_replace_keeps_1765` | 78 | 274 |
| `test_phase_rows_plot_1986` | 189 | 189 |
| `test_wave_ac_axes` | 54 | 67 |
| `test_wave_axis_menu` | 29 | 69 |
| `test_wave_axis_zoom` | 200 | 374 |
| `test_wave_casemode` | 74 | 134 |
| `test_wave_clear_all` | 3 | 76 |
| `test_wave_crossdb_trace` | 56 | 130 |
| `test_wave_drag_preview` | 43 | 94 |
| `test_wave_empty_strips` | 28 | 98 |
| `test_wave_hilight` | 139 | 196 |
| `test_wave_legend` | 68 | 79 |
| `test_wave_modes` | 212 | 489 |
| `test_wave_sigbrowser_keys` | 25 | 49 |
| `test_wave_snap` | 64 | 106 |
| `test_wave_split_strip` | 80 | 223 |
| `test_wave_trace_menu` | 71 | 407 |
| `test_wave_wheel_axis_1910` | 18 | 137 |
| `test_wave_zoom_steps_1917` | 19 | 125 |
| `test_ase_persist` | 64 | 172 |
| `test_ase_window` | 72 | 392 |
| `test_noise_run_plots_2147` | 64 | 88 |
| `test_reload_row_with_no_curve_2021` | 19 | 63 |
| `test_results_select` | 378 | 378 |
| `test_wave_sharedx_user_strip_2082` | 9 | 34 |
| `test_wave_sigbrowser_i11` | 50 | 74 |
| `test_wave_sigbrowser_i1315` | 89 | 192 |
| `test_ase_simchoice_1395` | 31 | 31 |
| `test_fluid_capture_1817` | RESULT: ALL PASS | RESULT: ALL PASS |

**Runs that were not PASS, and whether they are the same before the batch:**

- `test_startup_quiz`, both arms, in the FIRST family run: 1 FAILED, row `A9` (`every
  text is inside its budget`): `{wv-form-stays-above-its-window.why=514
  wv-form-comes-up-beside-its-window.why=425}` for a budget of 420 characters. Made by
  the pass's own two texts, so it is not on `/home/analog/g13trunk` (those texts are not
  there). Both texts were shortened (408 and 374 characters); the suite is PASS on both
  arms since.
- In the second family run (the final code): none.
- Runs that were red on purpose (the code as found, or the pass's code without one of
  its cures, put in for one run and taken out again; the viewer's md5 checked after
  each): the tables "Rows, and how each was seen red" above. At 1920x1080 on the code as
  found the form suite reads 15 FAILED: `K1b`, `K2b`, `K3b`, `K4b`, `R1`, `R2`, `R3` as
  at 1366x768; `K2c`, `K2d`, `K3c`, `K3d`, `K4c` red too (`Axes...`, `Delete...` and
  the notice box lose the keyboard at that size as well); `K1c` and `K1d` green there
  (`Add Trace...` kept the keyboard, as the reader found); `A4`, `A5`, `P1` red for
  the procs that are not there.
- No run timed out. No `NORESULT`, no `TIMEOUT` line in a run of the final code.

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
`tclsh /home/analog/gbs15/R14/check_lists.tcl /home/analog/g14h`: two terminators, 525 entries in
`hcases` and 505 in `dcases`, no entry twice, the bank complete with no id twice, no stray
entry (its own words; nothing registered or taken out by the pass).

### The look card

`/home/analog/gbs15/R14/cards/H_look.md`, 19 steps by menu entry names: the start line
(no `--norecent`), the `Tip of the day` closed with its `Close`, Tools > `Launch ASE-L`,
Session > `Load State` (`ngspice_state1`, `OK`), Simulation > `Netlist and Run`; Graph >
`Axes...` (where it comes up), a click in the plot, the window minimized and back,
`Cancel`; Graph > `Add Trace...`, a click in `Expression:` and a key; the main window
brought to the front and a device clicked; the Waveforms window brought to the front and
the plot clicked; the ASE-L window brought to the front, Simulation > `Netlist and Run`;
a click on the plot, a click in `Expression:` and a key while the run goes; after the
run more keys, Delete, BackSpace; the main window brought to the front (the device
still there, still selected, no `*`), File > `Quit Xschem`. "Drag the form over the
plot" is gone.

Rehearsed as typed, off screen at 1366x768 under openbox, in a scratch workarea that
holds a copy of the bench's folder, with a copy of the user's settings as its HOME and
the start line typed as the card gives it (`Hp1/reh/sc/roadL.tcl`,
`Hp1/reh/logs/roadL_1366.txt`; exit 0, no probe error, the copy's `git status` the same
before and after, no autosave file in the workarea). Real clicks (XTEST) on the menu bars
of the Waveforms window and of the ASE-L window and on their entries, on the plot, the
sheet, the field and the forms' `Cancel`; real keys. Not real: the three entries up to
the first run (Tools > `Launch ASE-L`, Session > `Load State` with its list and `OK`, the
first Simulation > `Netlist and Run`) are the rehearsal library's (invoked), "minimize"
and "bring back" are `wm iconify` and `wm deiconify`, "bring to the front" is the
window list's raise (`raise`), and File > `Quit Xschem` is invoked. What was seen:

- the `Tip of the day` came up 3.3 s after the start; seven strips after the first run;
- step 5: `Axes` (494x253 with its frame) at 745,60 beside the window (60,60, 685x706),
  whole on the screen, `OK` and `Cancel` in view, none of the plot under it; steps 6 to
  9 as the card says (the form above after the click, off the screen with the minimized
  window, back with it);
- step 10: `Add Trace` (954x445) at 412,60, flush with the screen's right edge, over 30
  per cent of the plot; step 11: the field reads `1`;
- steps 12 to 15 on that screen: no part of the sheet shows before step 12, the plot's
  corner is covered after it, the ASE-L window's status line is covered before step 14,
  and the field is covered by the ASE-L window before step 15: so the card says "bring
  the window to the front" at each, and one click on the plot in step 15. The first cut
  of the card said "click on the part of the sheet that shows": not true at this size;
- step 15: the field reads `12` while the status line reads `Status: Running`; the run
  ended 9.3 s after the `2` (the first run of the card took 14.2 s from its start): the
  card tells the reader to do steps 14 and 15 again if the `2` came late;
- step 16: the form on the screen above its window, the keyboard in `Expression:`, the
  window manager's active window `Add Trace`, `OK` and `Cancel` in view;
- step 17: `123`, `123`, `12`; the sheet: 26 devices, unmodified, one selected, the
  title without `*`; 0 lines `xschem delete` in the session log;
- step 19: Quit asked nothing (no box came up) and xschem ended.

Not rehearsed: the same on a wider screen as typed (the roads `roadP` at 1920x1080 drove
the forms' places and the keys there, not the card's order), and the user's own X
server. The look is NOT filed in the ledger by me: the driver files it.

### Gaps I know of (the repair pass)

- **WSLg and the user's X server were not driven.** Everything about stacking and the
  keyboard was measured under openbox on Xvfb. Choice P4 (a plain raise that does
  nothing there) is read in the code and in issue 0054's record.
- **The suite's "clicks" are not real** (choice P13): the keyboard is given with
  `focus -force` and the window manager is asked whether its window is the active one;
  only the keys are real. Real clicks are in the roads `roadP` and `roadL`.
- **The rows `H2272-K*` need openbox, python3 and XTEST**; they print `skip:` without
  (measured with `AUDIT_WM=none`). The regression's display arm has all three here.
- **`Delete...` with real keys at a plot was driven on the suites' viewer only** (rows
  `K3`), not in the user's form; in the user's form its place was measured.
- **A Direct Plot, a Plot Difference, the plot button, Session > `Load State`, a
  campaign's point with a form up**: read in the code (the same arm of `wviewer::open`),
  not driven.
- **Another session's run with the NOTICE BOX up** was not driven (with a form up it
  was: `pf6`).
- **The card's steps 1 to 4 were not pressed with real clicks** in the rehearsal (the
  library's road invokes them), and "bring to the front" was the window list's raise.
- The first family run is of the code before the sibling's cure and before the two tip
  texts were shortened; the second is of the final code, whole.

### Findings of the repair pass

#### PF1 LOW, made by the pass (F6 in another shape)

Two Waveforms windows that stand
over each other give forms that stand over each other (each is placed by its own
window); the second form's `OK` can lie under the first form (the pair corrected by the
last pass). `pf6_1366.txt`; issue
2272, Limits.

#### PF2 LOW, a limit of the cure (choice P4)

Where a plain raise of a window on the
screen does nothing (WSLg, issue 0054), a plot made while a form or the notice box is
up does not bring the Waveforms window forward. Not driven. Issue 2272, Limits.

#### PF3 LOW, a choice (P1)

With a form up, the window's own entries of the ASE-L
window (the `~` button, Tools > `Waveform Viewer`) raise the window and leave the
keyboard where the hand pressed; with no form up they give the Waveforms window the
keyboard as before. Row `H2272-R2`.

#### PF4, older, CURED in the pass (a sibling of F1)

The window's notice box alone
lost the keyboard at a plot; a real Delete typed for it deleted the selected wire.
The same on the binary of `/home/analog/g13trunk`. `pf7_before_1366.txt`,
`pf7_after_1366.txt` (the copy before this cure), `pf7_cured_1366.txt`; rows `K4`.

#### PF5, for the record (not a defect of the pass)

At 1920x1080 on the code as found,
`Axes...` and `Delete...` lost the keyboard at a plot as at 1366x768; only
`Add Trace...` kept it. The reader's "kept at 1920x1080" holds for that form.

#### PF6 LOW, older, beside the item, not cured

The Waveforms window of a session made by Tools > `Launch ASE-L` is titled
`Waveforms tb_bandgap ((unsaved))`, with two pairs of brackets: the session's view is
named `(unsaved)` and `wviewer::title_for` writes `Waveforms <cell> (<view>)`. The second
reader's roads show the same title before and after the item
(`Hv/reh/logs/roadK6_before_1366.txt`, `roadK6_after_1366.txt`). How to see it: the
card's steps 1 to 4, read the Waveforms window's title.

### What the driver must decide (the repair pass)

1. **Choice P1 (PF3):** every door raises in place and leaves the keyboard alone while
   a form or the notice box is up. The other option needs item K's doors to say who
   asked.
2. **Choice P2 and PF4:** the notice box is counted with the forms (built, with rows).
   The other option leaves the older fault as it was; the cure is three lines in
   `wviewer::forms_raise` and can be taken out without touching R1.
3. **PF1:** accept forms over each other for windows over each other (built), or give
   the second form a shifted place.
4. **PF2 (WSLg):** accept that a plot does not bring the window forward there while a
   form is up (built), or keep the old raise there and put the keyboard back by hand.
5. **The look:** to file for the user's screen with the card as rehearsed (not filed by
   me).
6. **Choice P8:** `update idletasks` inside the three form procs (the place needs the
   form's size); the family is green with it.

### About my own runs (the repair pass)

- **Time.** Start by `date`: 00:40:34 on 13 December 2026. The family's second
  whole run ended at 02:22:21; the last run of all at 02:23:52 (`test_issue_stamp`, 102
  checks, and `test_no_untitled_litter`, 28 checks, on `--nogui` once more after the
  last edit of a paper: PASS). The guard made me
  wait 540 s in five waits (`Hp1/logs/waits.log`: 60, 180, 180, 60, 60 s); no hold was
  worked round.
- **Every start** of a suite, a probe or xschem went through
  `sh /home/analog/gbs15/R14/ok_to_run.sh`, niced (`nice -n 15 ionice -c 3`), with
  `TMPDIR=/home/analog/t14/hp1`, `DISPLAY` unset and `AUDIT_DISPLAY=private`, through
  `tests/headless/run_suites.sh` or `tests/headless/gated_xschem.sh`; one process tree at
  a time (each family run was one serial script and nothing was started beside it). No
  build: the pass is Tcl only. Real keys and real clicks on private displays only.
- **Simulators.** The rehearsals' `Netlist and Run` used the copy
  `/home/analog/gbs15/R9/simbin/ngspice` (first on their PATH); nothing was written under
  `/home/analog/dev/ngspice-ver_53` or `ver_54`.
- **No `kill`, `pkill`, `killall`.** No run of mine timed out.
- **The viewer's code swapped for single runs.** `src/wave_viewer.tcl` was replaced for
  one run at a time by `Hp1/wave_viewer.asfound.tcl` (the code as found),
  `wave_viewer.r1.tcl`, `r2`, `r3` (the pass's code without one ruling's cure) and
  `wave_viewer.final.tcl` (without the sibling's cure), and put back each time. The
  final code is `Hp1/wave_viewer.final2.tcl`; its md5 begins `654c98d4df44`, read after
  the last swap and again at the end. `Hp1/pass_wave_viewer.diff` is the pass's own
  change to that file (as found against final).
- **The tree before the batch.** The binary of `/home/analog/g13trunk` was used for the
  "before the batch" runs, started from the copy's root with my temp folder. That
  tree's `git status --short` is one line (`?? tests/results/`) and its two autosave
  files are dated 12 December 12:29 and 17:24: before my start.
- **`/tmp/Xschem.log*`.** Newest before my first start: `12 14:56:35`. At the end the
  newest is `/tmp/Xschem.log`, `13 00:41:44`; its header names the start line
  `/home/analog/dev/xschem-claude/src/xschem --script .../sky130A/cadence_style_rc
  --logdir /tmp` and the folder `/home/analog/dev/xschem-claude`: a session of the
  public tree, not a run of mine (mine wrote their logs under `/home/analog/t14/hp1`).
  I wrote, moved and deleted none of them.
- **Autosave and untitled files** in the copy outside `.scratch`: 0 at the start, 0 at
  the end. `git status --short` of the copy: the same file set as found (md5 of the
  list `853469f8` before and after); no file added, none taken away.
- **`/tmp/xschem_emergencysave_*`.** 108 folders are newer than my start, made between
  01:09 and 01:39 (names `tb`, `blk`, `bench`). The family's second whole run (151 runs,
  02:00 to 02:22) added none, so the same suites did not make them in the first run
  either; other sessions run suites on this machine. I removed none.
- **Removed at the end:** the copies of the user's settings `Hp1/reh/home.roadP_after_1366`,
  `home.roadP_after_1920` and `home.roadL_1366`, and what was mine in
  `/home/analog/t14/hp1` (empty at the end). **Kept:** `Hp1/` (probes, runners, logs, the
  snapshots of the viewer, `reh/waP`: the scratch workarea, a copy of ONE bench folder
  and links).
- **Not done by me:** no commit, no push, no entry in the ledger (`owed.sh` was read with
  `show` only), no number minted, no sub-agent, no full regression, nothing written in
  another tree.

## The last pass

Written on 13 December 2026 by the builder of the last small pass, on the driver's rulings
L1 to L5 (`/home/analog/gbs15/R14/rulings14_H1c.md`) over the closing read
(`/home/analog/gbs15/driver/verify14_H1c.md`: HOLDS, 4 LOW). Copy `/home/analog/g14h`;
runners, probes and logs in `/home/analog/gbs15/R14/Hl1` (`logs/`, `reh/logs/`). **Where a
section above says something else about the title, the look card's step numbers or the
sentences named under L4, this section and the lines corrected in place hold.**

### What is built

| ruling | what it became |
|---|---|
| L1 | `wviewer::title_for` follows the session; one statement in `ase::ui::do_save_state_as` retitles the open window at the save; rows `H2272-T1` to `T3` |
| L2 | nothing built; one Limits line in issue 2272 with the reader's figures |
| L3 | the look card: a new step 14, step 10's sentence for a screen 1920 wide, step 4 names the title; rehearsed as typed at both sizes |
| L4 | the papers: PF1's pair, the doors that were driven, a Limits line for two forms of one window, R1's sentence for 1920x1080, "How to undo" under every choice P1 to P14 |
| L5 | the texts of the rows `K1c` to `K3c`, `K1d` to `K3d`, `K4c` and `K1e` to `K4e` say where they are a fence; issue 2272 and this receipt say that the regression runs at 1920x1080 |

### Procs changed (full names)

| proc | file | what |
|---|---|---|
| `wviewer::title_for` | `src/wave_viewer.tcl` | CHANGED: while the session has no state name (`ase::session_getattr $token untitled`, the mark `ase::ui::refresh_title` reads) the title is `Waveforms <cell>` and the view's name as it is (`ase::untitled_view`, which holds its own brackets); else the view is the one in the ASE-L window's record (`ase::ui::meta`, what `ase::ui::refresh_status` shows as `State: <view>`), when that window is there; else the third part of the key, as before |
| `ase::ui::do_save_state_as` | `src/ase_window.tcl` | one statement after `ase::session_adopt $key $target`: `catch {wviewer::retitle $key}` |

Nothing else of the product is changed: no text of `ase::ui::refresh_title` is copied, the
word comes from the variable the session's key is made of. `src/startup_quiz_bank.tcl`
and `tests/run_regression.tcl` are not touched by this pass.

### What each ruling became

**L1.** The ASE-L window's title (`ase::ui::refresh_title`) takes the word from the
session's `untitled` mark and names no view; the view's name is in that window's status
bar (`ase::ui::refresh_status`, from `ase::ui::meta`, which Save State under a name
writes just before `ase::session_adopt`). `wviewer::title_for` now reads both. The
titles:

| session | before | now |
|---|---|---|
| made by Tools > `Launch ASE-L`, not saved (also after Session > `Load State`: the session still has no state name, and the ASE-L title says `(unsaved)`) | `Waveforms <cell> ((unsaved))` | `Waveforms <cell> (unsaved)` |
| the same, after Session > `Save State` under the view `v` | `Waveforms <cell> ((unsaved))` | `Waveforms <cell> (v)`, from the save on |
| opened on a saved state (key `lib/cell/view`) | `Waveforms <cell> (<view>)` | the same |
| a session with no ASE-L window, saved by a script | the key's third part in brackets | the same (issue 2272, Limits) |

The open window is retitled at the save: `wviewer::retitle` is called in the adopt arm
of `ase::ui::do_save_state_as`, the one place where the two things the title reads
change after the window is made (`ase::session_adopt` has one caller; `ase::ui::meta`
two writers, `ase::ui::open` and that arm).

**L2.** Issue 2272, Limits: "A form asked for in the moment between a run's end and its
plot gets no keyboard", with the reader's figures (5 ms for `ase::ui::run_finished`,
348 ms for the plot; a real `u` took the run's plot back, `U` gives it back; never the
sheet). Nothing built.

**L3.** `/home/analog/gbs15/R14/cards/H_look.md`: step 14 is new (the main window
brought to the front and not clicked, then Tools > `Waveform Viewer` in the ASE-L
window; see: the Waveforms window and its form in front of the main window, `OK` and
`Cancel` in view, the field still `1`); the steps after it moved by one (the old 14 to
19 are 15 to 20, and the card's own references with them); step 10 says what a screen
1920 wide shows; step 4 names the title in full; "What must be seen, in short" has a
line for step 14; "How this card was tried" names both sizes. The rehearsal is under
"What was run".

**L4.** Issue 2272, Limits: the pair of PF1 (the SECOND form's `OK` under the first
form, with the order of opening); the doors that were driven (six, with their procs; a
campaign's point read only); a new line "Two forms of ONE Waveforms window come up at
the same corner" (not built). This receipt, corrected in place: PF1's pair at both
places it stood; R1's sentence for 1920x1080 (the field's text and the active window;
nothing was selected on the sheet there); "How to undo" under each of P1 to P14 (14
lines; "by reading" where the line was not run with the code taken out).

**L5.** One sentence, the variable `hf_fence` of the suite, stands in the text of each
of the rows named above: red without the repair on a screen of 1366x768, green without
it on the regression's 1920x1080, where the fence is the rows `H2272-K1b` to `K4b` and
`H2272-R1` to `R3`. The figures behind it are the closing reader's
(`Hv/c1/logs/probe_asfound_2272_after_1920x1080_logdir.out`, 8 FAILED: `P1`, `R1`,
`R2`, `R3`, `K1b` to `K4b`; `probe_asfound_2272_after_1366x768_logdir.out`): this pass
did not run the as-found code again. **The display arm of the regression runs at
1920x1080** (`tests/run_regression.tcl`; the new row `H2272-A6`, on both arms, reads
the line that sets it, so the sentence in the row texts has a row that re-checks it), and
a suite cannot choose its screen: the rows `c`, `d` and `e` bite only when
somebody runs
`AUDIT_SCREEN=1366x768x24 tests/headless/run_suites.sh --logdir test_form_stays_above_2272`
(run by this pass on the final code: PASS 51, no `skip:` line, `Hl1/logs/test_form_stays_above_2272.logdir.fin2.1366x768.log`). No new road was built.

### Rows, and how each was seen red

Group `H2272-T` of `tests/headless/test_form_stays_above_2272.tcl` (its own scratch
library with one cell, the three registry variables put back at its end; no sheet is
edited, no state is written outside the suite's scratch).

| row | arm | on the code as found (`Hl1/logs/red_2272_display_asfound.out`: `RESULT: 2 FAILED (44 passed)`) |
|---|---|---|
| `H2272-T1` before a save | both | RED: `{1 (unsaved) {Waveforms hcell ((unsaved))}}` (exp `{1 (unsaved) {Waveforms hcell (unsaved)}}`) |
| `H2272-T2` after a save, the open window read at once | display | RED: `{{1 1} {Waveforms hcell ((unsaved))} 1 1 {Waveforms hcell ((unsaved))} 0 1 0}` (exp `{{1 1} {Waveforms hcell (unsaved)} 1 1 {Waveforms hcell (hl_state)} 0 1 0}`) |
| `H2272-T3` a session opened on a saved state | both | green, as it must be: `Waveforms tbhf (t3)`, unchanged against Before |
| `H2272-T no background error` | both | green |
| `H2272-A6` the screen the regression asks for (L5) | both | a reader row: green on both codes; it goes red when the regression's screen is changed, which is when the sentence of L5 must be read again |

`T2` was seen red with both changes out. With `wviewer::title_for` changed and only the
statement in `ase::ui::do_save_state_as` out it was seen red as well, the tree not
touched: `Hl1/t2_alone.tcl`, `RESULT: 1 FAILED (46 passed)`, the red row `T2` with the title `Waveforms hcell (unsaved)` right after the save (under "What was run"). `T2` calls the worker
that the Save State form's `OK` calls; the form itself was answered in the user's form
(road `roadT`, below). After the first green run the wait for the window on the screen
was taken out of `T2`'s verdict (point 69: a title is read off a window that exists),
and the suite was run again on every arm.

The texts of the rows of L5 changed; what they compare did not.

### What was run

Every start went through the guard (`sh /home/analog/gbs15/R14/ok_to_run.sh`), niced
(`nice -n 15 ionice -c 3`), with `TMPDIR=/home/analog/t14/hl1`, on a private display under
openbox (`AUDIT_DISPLAY=private`, `DISPLAY` unset), one process tree at a time, as serial
queues (`Hl1/batch1.sh`, `batch2.sh`, `batch6.sh`; the runners `rs.sh`, `pr.sh` and
`reh/run.sh` are the repair pass's with this pass's folders). Logs: `Hl1/logs/`, one file
a run; the tables below are made from those files by `Hl1/fill.py`.

The item's three suites on the final code (the form suite after the last edit of its
rows, tag `fin2`):

| suite | `--nogui` | display 1920x1080 | `--logdir` | display 1366x768 | `--logdir` at 1366x768 |
|---|---|---|---|---|---|
| `test_wave_emptied_undo_plot_2270` | PASS 8 (2 `skip:`) | PASS 34 (1 `skip:`) | PASS 39 | PASS 34 (1 `skip:`) | - |
| `test_wave_emptied_zoom_door_2271` | PASS 5 (1 `skip:`) | PASS 40 | PASS 40 | PASS 40 | - |
| `test_form_stays_above_2272` | PASS 9 (2 `skip:`) | PASS 47 (4 `skip:`) | PASS 51 | PASS 47 (4 `skip:`) | PASS 51 |

As the regression starts it (the suite's script started directly with the session log
on, from the copy's root; `Hl1/logs/probe_*_lane*_1920x1080.out`):

- `test_wave_emptied_undo_plot_2270`: 1 whole line `OVERALL: ok (39 checks)`, 0 `skip:` line(s), autosave or untitled files left in the copy's root: none
- `test_wave_emptied_zoom_door_2271`: 1 whole line `OVERALL: ok (40 checks)`, 0 `skip:` line(s), autosave or untitled files left in the copy's root: none
- `test_form_stays_above_2272`: 1 whole line `OVERALL: ok (51 checks)`, 0 `skip:` line(s), autosave or untitled files left in the copy's root: none

The other suites (the registered suites that read the Waveforms title or that the
brief's grep names, the ones the brief lists, and `test_ase_savestate_adopt` for the
proc of `src/ase_window.tcl` this pass touched; `test_viewer_title` is not registered
and skips itself without a display):

| suite | `--nogui` | display 1920x1080 |
|---|---|---|
| `test_ase_savestate_adopt` | PASS 13 | PASS 27 |
| `test_ciw_names_waveforms_window_2123` | PASS 1 (1 `skip:`) | PASS 5 |
| `test_run_keyboard_stays_2121` | PASS 5 (1 `skip:`) | PASS 32 |
| `test_issue_stamp` | PASS 102 | PASS 102 |
| `test_no_untitled_litter` | PASS 28 (2 `skip:`) | PASS 29 (1 `skip:`) |
| `test_registered_banner_1626` | PASS 10 | PASS 10 |
| `test_ase_dialogs` | PASS 38 (1 `skip:`) | PASS 408 |
| `test_startup_quiz` | PASS 739 | PASS 824 |
| `test_ase_window` | PASS 72 | PASS 392 |
| `test_wave_viewer` | PASS 59 | PASS 535 |
| `test_ase_plot` | PASS 31 | PASS 161 |
| `test_wave_modes` | PASS 212 | PASS 489 |
| `test_viewer_title` | skips itself (needs a display) | PASS 7 |
| `test_run_end_back_to_pointer_window_2081` | PASS 0 (7 `skip:`) | PASS 8 |
| `test_run_from_session_keeps_windows_2122` | PASS 1 (1 `skip:`) | PASS 10 |
| `test_ase_netlist_doors_keep_windows_2213` | PASS 1 (1 `skip:`) | PASS 4 |
| `test_ase_viewer_keys_2220` | PASS 2 (1 `skip:`) | PASS 16 |
| `test_append_plot_undo_2072` | PASS 4 (1 `skip:`) | PASS 29 (1 `skip:`) |
| `test_ac_real_difference_2043` | PASS 165 (1 `skip:`) | PASS 169 |
| `test_dp_noted_noise_agrees_2210` | PASS 3 (1 `skip:`) | PASS 25 |
| `test_noise_other_doors_2148` | PASS 1 (2 `skip:`) | PASS 33 |
| `test_noise_run_plots_2147` | PASS 64 (4 `skip:`) | PASS 88 |

The two checks:

- `issue_stamp.tcl: ISSUE-STAMP: ok (0 problems)`
- `check_lists.tcl: quiz: complete=1 questions=542 dups= stray entries outside the lists: 0 `

Row `H2272-T2` without the one statement of `ase::ui::do_save_state_as` (the tree not
touched: `Hl1/t2_alone.tcl` makes `wviewer::retitle` answer nothing from the moment
`ase::session_adopt` returned, puts it back when the row asks the status bar, and sources
the suite; `Hl1/logs/probe_t2_alone_alone_1920x1080.out`): `RESULT: 1 FAILED (46 passed)`,
the one red row `T2`, the title right after the save `Waveforms hcell (unsaved)`.

The title at the save in the user's form (`Hl1/reh/sc/roadT.tcl`, `reh/logs/roadT_1366.txt`,
1366x768, the start line typed, exit 0, no probe error, nothing left in the workarea):
Tools > `Launch ASE-L`, Session > `Load State`, a run plotted: `Waveforms tb_bandgap
(unsaved)`, the ASE-L window `Analog Sim Environment tb_bandgap (unsaved)`, its status bar
`State: (unsaved)`. Session > `Save State`, the view `hl_state` typed into the form, its
`OK` pressed (invoked): when the save's worker returned, no event served since, the
Waveforms window read `Waveforms tb_bandgap (hl_state)`; the ASE-L window
`Analog Sim Environment tb_bandgap`, its status bar `State: hl_state`; the same title
after the Waveforms window was given the keyboard. The session's key kept `(unsaved)`
as its third part throughout.

Every queue ran to its END line; nothing of the lists above was left out, and no run was
red on the final code.

### The look card

`/home/analog/gbs15/R14/cards/H_look.md`, now 20 steps. Changed by this pass: step 4
(the title), step 10 (a screen 1920 wide), the new step 14, the numbers after it, the
line for step 14 under "What must be seen, in short", and "How this card was tried".
The start line is as it was (no `--norecent`: finding LF1).

Rehearsed as typed, off screen under openbox, at 1366x768 and at 1920x1080, each in a
scratch workarea of its own that holds a copy of the bench's folder, with a copy of the
user's settings as its HOME and the start line typed as the card gives it
(`Hl1/reh/run.sh`, probe `Hl1/reh/sc/roadL2.tcl`: the repair pass's `roadL.tcl` with the
titles read at step 4 and the new step 14; logs `Hl1/reh/logs/roadL2_1366.txt`,
`roadL2_1920.txt`, `roadL2b_1920.txt`). All three runs: exit 0, 0 probe errors, the copy's
`git status` the same before and after, no autosave or untitled file in the workarea.
Real clicks (XTEST) and real keys as in the repair pass's rehearsal; not real, as there:
the entries up to the first run and the Quit are invoked, "minimize" and "bring back"
are asked of the window manager, "bring to the front" is the window list's raise.

What was seen, where it is new or differs by the screen:

| step | 1366x768 | 1920x1080 |
|---|---|---|
| 4, the titles | `Waveforms tb_bandgap (unsaved)`; the ASE-L window `Analog Sim Environment tb_bandgap (unsaved)`, its status bar `State: (unsaved)`; seven strips | the same |
| 5 `Axes` | (the repair pass: 745,60, beside the window) | 494x253 at 1022,60, at the right edge of the window (60,60, 962x972), none of the plot under it |
| 10 `Add Trace` | 954x445 at 412,60, flush with the screen's right edge, 30 per cent of the plot under it | 954x445 at 966,60, flush with the screen's right edge, its left 56 pixels over the window, 2 per cent of the plot under it: the card's new sentence |
| 12 the sheet clicked | the main window brought to the front, a device selected (selected=1) | the click at the probe's fixed place met NO device (selected=0): at this size "a device drawn selected" and "still selected" in step 20 were not seen; the sheet stayed unmodified |
| 14, new: main to the front | the main window above the Waveforms window and above the form; the screen shows the sheet at the form's `OK` and at the plot's corner | the main window (at 605,0) above both; the screen shows the sheet at the form's `OK`, the plot's left part still shows |
| 14: the ASE-L window | its menu bar was covered: brought to the front by the window list | its menu bar was covered by the main window: brought to the front by the window list (the second run) |
| 14: Tools > `Waveform Viewer` | REAL clicks on `Tools` and on the entry | REAL clicks on `Tools` and on the entry (the second run) |
| 14: seen | the Waveforms window above the main window, the form above its window and above the main window, `OK` and `Cancel` in view, the field `1`; the keyboard stays in the ASE-L window (choice P1) | the same (the second run): the Waveforms window above the main window, the form above both, `OK` and `Cancel` in view, the field `1`, the keyboard in the ASE-L window |
| 16 to 19 | the field `12` while `Status: Running`; the run ended 9.3 s after the `2`; then `Add Trace` the active window, `OK` and `Cancel` in view; `123`, `123`, `12`; the sheet unmodified, the device selected, 0 lines `xschem delete` in the session log; `Cancel` closed the form | the same but for the device (none selected); the run ended 13.3 (the first run) and 10.8 (the second) s after the `2` |
| 20 | Quit: xschem ended, exit 0; the sheet's line is the one read at step 18 (unmodified, title without `*`) | the same |

The first run at 1920x1080 (`roadL2_1920.txt`) did step 14's pick WITHOUT the mouse: the
probe asked one place of the ASE-L window's menu bar, found it in view, and the entry was
then invoked because the main window lay over the word `Tools`; what was seen after it is
what the card says. The probe's test was corrected (every place along the bar) and the
card run again at that size (`roadL2b_1920.txt`): the column above.

Not rehearsed: the user's own X server (the look is the driver's to file), and a screen
wider than 1920.

### Choices built that the rulings do not spell out (each with how to undo)

- **Q1 (L1), a designer sees it.** Asked: after a save "the title names the saved view as
  the ASE-L title does". The ASE-L TITLE names no view (it reads
  `Analog Sim Environment <cell>`, then `(unsaved)` and `*` when they apply); its STATUS
  BAR does (`State: <view>`). Built: the Waveforms title keeps its shape and names the
  status bar's view, `Waveforms <cell> (<view>)`. Other option: no view once saved,
  `Waveforms <cell>`, as the ASE-L title. How to undo: in `wviewer::title_for` the
  `catch` block that reads `$::ase::ui::meta` taken out and the last `return` made
  `"Waveforms $cell"` for a key whose third part is `ase::untitled_view`; row `T2`
  holds the expected title.
- **Q2 (L1).** Where the retitle is asked: one statement in `ase::ui::do_save_state_as`
  (`src/ase_window.tcl`, a file the item had not changed and a proc that is in nobody's
  row of the plan's table). Other option: in `ase::ui::session_changed`, so that every
  change of the session makes the Waveforms title again (K's `ase::ui::refresh_title` is
  called there). How to undo: the statement taken out; the title then follows at the
  window's next FocusIn (`wviewer::open` binds `wviewer::retitle` there).
- **Q3 (L1).** A session with no ASE-L window that a script saved keeps the old title
  (the saved view's name is in that window's record). Other option: the view read off
  the session's path. How to undo: nothing to undo; issue 2272, Limits.
- **Q4 (L1, rows).** `T2` calls the worker, not the form with clicks; the form was
  answered in the user's form once (`roadT`). How to undo: the form opened and answered
  in the row as rows `AD14` of `test_ase_savestate_adopt` do.
- **Q5 (L3).** The new step is numbered 14 and the steps after it are renumbered; the
  older sections of this receipt, issue 2272's Open 1 and the reader's report name the
  old numbers (their 14 to 19 are 15 to 20 now). Other option: the step as `13a`, no
  number moved. How to undo: the step's seven lines out and the numbers back.
- **Q6 (L3).** Step 14 says "do not click in it" of the main window (a click on the
  sheet would change what step 20 reads: the device of step 12 still selected) and
  lets the ASE-L window be brought to the front where its menu bar is covered. How to
  undo: the two half sentences out.
- **Q7 (L3, beside the ruling).** Step 4 of the card names the title in full
  (`Waveforms tb_bandgap (unsaved)`, "it read `((unsaved))`"): the one place where the
  user's own screen shows L1. Other option: the card as it was ("the window
  `Waveforms tb_bandgap`", true as the title's beginning). How to undo: the sentence back.
- **Q8 (L4).** The sentences were corrected where they stood (issue 2272 and the
  older sections of this receipt), each marked "corrected by the last pass", and are
  listed here. Other option: the older sections left as written and the corrections
  only in this section. How to undo: `git diff` of the two files gives the lines.
- **Q9 (L5).** One sentence in the text of each row through a variable, with the
  reader's figures (not measured again by this pass). Other option: the sentence only
  in the suite's header and the issue. How to undo: `$hf_fence` out of the five `check`
  texts and its `set` line.

### Gaps I know of (the last pass)

- **The whole regression was not run** (the driver's). The item's three suites, the
  suites named under "What was run" and the two checks are what this pass ran.
- **The as-found code was not run again at 1920x1080**: the sentence of L5 rests on the
  closing reader's two logs; row `H2272-A6` re-checks only the screen the regression
  asks for.
- **`T2` calls the worker**; the Save State form itself was answered once in the user's
  form, at 1366x768 only (`roadT`; its `OK` invoked, not clicked).
- **Step 14 of the look card on the user's X server** is the look itself; off screen it
  was done under openbox only. At 1920x1080 the probe's click on the sheet met no device
  (step 12), so "the device still selected" (step 20) was seen at 1366x768 only.
- **A session with no ASE-L window saved by a script** keeps the old title (choice Q3;
  issue 2272, Limits); not driven.
- **Session > `Load State` in a launched session** was read at step 4 of the rehearsal
  (the title says `(unsaved)`, as the ASE-L title does); no row of its own.
- **No tip of the day for the title** (not asked by L1; the two tips of the topic
  `Waveform viewer forms` do not speak of the title; `test_startup_quiz` is green).
- **`doc/claude/TEST_LESSONS.md`** was read for the rows about a title and not changed.

### Findings of the last pass

#### LF1 LOW, the look card, older, not changed: its start line has no `--norecent`

Point 70 of the rules: "The start line carries `--norecent`"; the other look cards of
the batch (`A1_look.md`, `D1_look.md`, `N1_look.md`, `N2_look.md`) carry it, `H_look.md`
does not, and issue 2272's Open 1 quotes the line without it. The rehearsal typed the
line as the card gives it (in a HOME with no recent list). Beside L3: not changed.

#### LF2 LOW, the look card, at 1920x1080: step 12's device

The rehearsal's click at a fixed place of the sheet meets a device at 1366x768 and none
at 1920x1080 (the main window opens at another place there; the closing reader saw the
same on road `roadP`). The card says "click once on a device", which a hand does; the
off-screen proof of "the device of step 12 is still selected" is at 1366x768 only.

#### LF3 LOW, join: item K may change the `(unsaved)` cue of the ASE-L title

The plan ("Where items meet") says K owns `ase::ui::refresh_title` and may change the
cue. The Waveforms title now says the same word from the same mark, through
`ase::untitled_view`, not through K's proc: a change of the cue there is not followed
here by itself (the receipt's `## Join`).

### What the driver must decide (the last pass)

1. **Q1 (a designer sees it):** after a save the Waveforms title names the view,
   `Waveforms <cell> (<view>)`; the ASE-L title names none. Keep, or the title without
   a view once saved.
2. **Q2:** the one statement stands in `src/ase_window.tcl`
   (`ase::ui::do_save_state_as`, in nobody's row of the plan's table); the join names it.
3. **Q5, Q7:** the look card's steps after 13 are renumbered, and step 4 names the title.
4. **LF1:** `--norecent` in the card's start line (one word; the rehearsal would be
   typed again).

### About my own runs (the last pass)

- **Every start** of a suite, a probe and a road went through
  `sh /home/analog/gbs15/R14/ok_to_run.sh`, niced (`nice -n 15 ionice -c 3`), with
  `TMPDIR=/home/analog/t14/hl1`, through `tests/headless/run_suites.sh` or
  `tests/headless/gated_xschem.sh` with `DISPLAY` unset and `AUDIT_DISPLAY=private`; one
  process tree at a time (serial queues, each waiting, asleep, for the one before it).
  Nothing was built (Tcl only). Not behind the guard: one `tclsh
  tests/headless/issue_stamp.tcl` right after the issue file was edited and two `tclsh`
  one-liners that asked `info complete` of the suite's text (text checks, no xschem).
- **Waited at the guard:** 10 waits, 781 s in all (`Hl1/logs/waits.log`, `reh/logs/waits.log`) (the load stood between 12 and 19 during the pass).
- **No `kill`, `pkill` or `killall`.** Three queues of mine that were only asleep, waiting
  for the queue before them, and had started nothing were stopped with the harness's
  TaskStop and replaced by one queue in the order of need (`batch6.sh`). Every queue that started ran to its END line; no run was stopped.
- **Nothing was started on the user's screen**, nothing was written in
  `/home/analog/dev/xschem-claude`, in `~/.xschem`, in an ngspice tree or in a file
  `/tmp/Xschem.log*` (the roads' session logs went to my temp folder). No commit, stash,
  reset or checkout.
- **Written:** in the copy `src/wave_viewer.tcl`, `src/ase_window.tcl`,
  `tests/headless/test_form_stays_above_2272.tcl`, issue 2272, this receipt; outside it
  `/home/analog/gbs15/R14/cards/H_look.md` and my folder `Hl1`.
- **Kept in `Hl1`:** the runners, the queues, the probes (`reh/sc/roadL2.tcl`,
  `reh/sc/roadT.tcl`, `t2_alone.tcl`), `logs/`, `reh/logs/`, `reh/typed/`, the two diffs of
  the product (`pass_wave_viewer.diff` against the repair pass's last copy,
  `pass_ase_window.diff`), `fill.py`, `assemble.py`, `parts/`. **Removed at the end:**
  the four copies of the user's settings the roads ran in (`reh/home.*`), the three scratch workareas (`reh/waL`, `reh/waL19`, `reh/waT`: a copy of ONE bench folder each, the state `hl_state` of road `roadT` with it), and the four session logs of the roads in my temp folder, which is empty.
- The bench named in this section is the one the look card names, a cell of the tree's
  own test library; no design of the user's is named.

### Join (the last pass)

The receipt's `## Join` above is whole: its table has the two procs of this pass as its
last two rows, and the paragraph "For the last pass's two procs" under it gives the two
greps, the order they must show, and what items K and D must know (K's
`ase::ui::refresh_title` and the `(unsaved)` cue; D's Save State form). Files of this
pass (`git status --short` of the copy against the item's state): `src/wave_viewer.tcl`
(M, the item's, one proc more), `src/ase_window.tcl` (M, new in the list, one statement),
`tests/headless/test_form_stays_above_2272.tcl` (the item's new suite: group `H2272-T`,
`hf_title_lib`, `hf_fence`), `doc/claude/issues/2272-...md`, this receipt. Outside the
tree: `/home/analog/gbs15/R14/cards/H_look.md`. A card that quotes the Waveforms title of
a launched session must say `(unsaved)` in one pair of brackets, and a card of another
item that quotes step numbers of `H_look.md` after 13 must add one.

## The red at the gate and its repair (by the driver, 13 December 2026)

**What the gate said.** The whole regression of the first half's seven commits ended with
three counted lines, all of one case: `headless/test_wave_emptied_undo_plot_2270` on the
display lane, two rows (`H2270-S` with the first strip emptied, and `H2270-O3`). In both
the first `u` after a run's plot changed nothing in the plot; in `H2270-O3` the second
`u` then did what the first should have done. The suite had passed in every run alone
(the item's, the closing reader's, the driver's three arms, the fence).

**What was ruled out, by measurement.** An instrumented copy of the suite (never part of
the tree) printed, for every `u`, where the keyboard was, every call of the watch
`ase::ui::kbd_back`, who took each undo point, and the history's depth before and after.
(a) A second plot of one run: no; one undo point a plot, taken by `wviewer::owned_clear`
under `ase::ui::auto_plot`. (b) A refused switch of the context in
`wviewer::history_step`: none seen. (c) "A key sent while the keyboard is on the sheet
is lost": not by itself; with the keyboard taken back to the sheet the `u` still took a
step in the plot, through `wviewer::key_door`.

**The cause, forced both ways.** `ms_focus` forced the keyboard onto the plot and asked
Tk; `ms_keyu` then sent a `<Motion>` and the key. The plot of a run starts the watch of
issue 2121, which takes the keyboard back from the Waveforms window at its next tick
when no button was pressed there and the pointer was not taken into it. A tick between
the helper's question and the key puts the keyboard on the sheet; the key door then
hands the key to the plot only where the real pointer rests over the Waveforms window.
With the watch's next tick held and run by hand in that gap:
the pointer left at the screen's centre (over the Waveforms window, as on a display of
the suite's own) gave every row green; the pointer put on the sheet, off that window,
gave eight red rows, `H2270-S` (first strip) with the gate's values to the letter. On
the regression's display lane the pointer is where an earlier suite left it: the lane's
cases share one display, and suites before this one move the real pointer (`-warp 1`).

**The repair.** A fault of the helper, not of the product: the product does what was
chosen for issue 2121. `ms_focus` now gives the sign a click on the window gives
(`ase::ui::kbd_clicked`) each time before it takes the keyboard, so the watch ends at
its next tick and the keyboard stays. Rows `H2270-W1` (the tick in the gap: the
keyboard stays, the watch ends), `H2270-W2` (the control: the sign taken away again, the
same tick takes the keyboard) and `H2270-W3` (a `u` right after a run's plot takes that
plot back). With the repair the forced run with the pointer off the window is green.

**Not done here.** Three suites force the keyboard with code of their own after a run
(`test_wave_overlay_latest_1780`, `test_notice_in_log_and_status_field_1970`,
`test_ase_plot_outputs`); none has been red; they are to be read for the same gap in
the second half.

## Part 2

Issue 2279: the user's answer of 12 December 2026 on the question they had kept (issue
1945, Open 5; `/home/analog/gbs15/R14/rulings14_kept.md`, K2; the words in
`/home/analog/gbs15/R14/H/EXTRA.txt`). Builder's receipt of part 2. Copy
`/home/analog/g14h`, a linked worktree at the landed head `fb0fa086e` (part 1 is in it);
nothing committed. The code before part 2, built: `/home/analog/g14wb` (the same commit).
Probes, logs and the roads in the user's form: `/home/analog/gbs15/R14/H/p2/`.

**Verdict: done in part.** Of the three things `EXTRA.txt` names:

1. **Built.** A strip a delete emptied is fitted in Y by the plot that fills it, with a
   unit or without, at every door that plots.
2. **Nothing to build, and held by rows.** While the strip is empty it goes on showing
   the X and the Y it showed.
3. **NOT built: stopped by its own stop rule.** Under Shared X today's other doors do
   not agree on what an emptied strip shows (a zoom and a pan put it on the X the other
   strips show; `f` leaves it where it was), so nothing was chosen. The measurement and
   the answers a cure could give are card U1 below and issue 2279, Open 1.

### Procs changed or added by part 2 (full names; all in `src/wave_viewer.tcl`; no C)

| proc | what |
|---|---|
| `wviewer::emptied_mark_y` | NEW, pure: the strips a delete emptied get the mark (the key `yemptied`) |
| `wviewer::emptied_fit_y` | NEW, pure: a marked strip gives up the Y window it holds, unless that range was typed (`wviewer::ytyped_is`); the mark goes either way |
| `wviewer::delete_items` | one statement added, after the block that holds the Y and notes the X |
| `wviewer::add_trace` | one statement added, before its `wviewer::set_graphs` |
| `wviewer::display_raw` | one statement added, before the waveform is appended to the first strip |
| `wviewer::emptied_note_tidy` | the mark goes from a strip that holds a waveform, with the note of the X (its test and its `dict remove`) |
| `wviewer::seen_of` | one word in the `dict remove`: nobody sees the mark |

Read and not changed: `wviewer::axis_apply` (it blanks the Y of a strip that takes
another unit: why `dB` and `deg` were fitted already), `wviewer::emptied_hold_y`,
`wviewer::emptied_by_delete`, `wviewer::ytyped_is`, `wviewer::state_note_off` (the mark
passes it), `wviewer::plot_signals`, `wviewer::plot_sites`, `wviewer::add_trace_ok`,
`ase::ui::auto_plot`, `ase::ui::dp_finish`, `ase::ui::pd_finish`, `calc::plot_rpn`,
`calc::wave_show`, and every proc of items I and K. One comment was made true (the block
`THE STRIP A DELETE EMPTIES`, its sentence on the Y).

Other files: `src/startup_quiz_bank.tcl` (one question),
`tests/run_regression.tcl` (one entry in both lists),
`tests/headless/test_wave_emptied_fit_y_2279.tcl` (new),
`doc/claude/issues/2279-...md` (new, stamped `tree=fb0fa086e`, an ancestor of
`fluid-editing` in the user's tree by `git merge-base --is-ancestor`), and one passage
each in issues 1945 (Open 5 answered, its Limits bullet), 2221 (the Limits sentence about
what waited) and 2271 (Open 1 points at the new measurement).

### Cards (part 2)

| card | asked | built | the other option | how to undo |
|---|---|---|---|---|
| K2 `rule-1945-emptied-strip-given-a-waveform-again`, the user's answer `fit` | "Every such strip is fitted in Y to the new waveform." | the delete marks the strip; the plot that fills it blanks the held Y window, with a unit or without, at every door | `leave` (fitted with a unit, kept without), `keep-old` | take the statement out of `wviewer::add_trace` and `wviewer::display_raw`; the mark then does nothing |
| the same, its last sentence | "While the strip is empty it goes on showing what it showed, as today." | nothing changed; rows `H2279-E1`, `K1` hold it | - | - |
| the driver's reading of K2 for Shared X (`rulings14_kept.md`; `EXTRA.txt`, thing 3) | never 0 to 10u; answer what the other doors answer; stop if they disagree | NOT built in part 2 as first handed back: the doors disagreed (U1). BUILT in the repair pass: the next row | - | - |
| **Shared X, a choice DELEGATED to the driver** (ruling Y2 of `rulings14_H6.md`; the untick: ruling L1 of `rulings14_H7.md`) | with Shared X on, a strip a delete emptied reads the X the other strips of its sub-window read, at every door; never 0 to 10u; with Shared X off nothing changes; when Shared X is unticked the strip reads the X it read with the others the moment before | `wviewer::emptied_shared_x`, asked by `wviewer::regenerate` and `wviewer::fit`, gives the strip's rect the X of the first strip of its sub-window that holds a waveform; `wviewer::emptied_untick_x`, asked by `wviewer::sharedx_toggle`, stores that X in the strip at the untick | the strip goes on showing what it showed at every door (as `f` and Ctrl-R did before); or it follows a zoom and a pan only (as before) and the results bar is cured alone | make `wviewer::emptied_shared_x` answer `{}` at its first line and take the one statement out of `wviewer::sharedx_toggle`; rows `H2279-S2`, `S3`, `S4`, `S7`, `S8`, `S12`, `S14`, `S15`, `M13`, `U1` to `U5` then turn |
| **One rule for the plot, a choice DELEGATED to the driver** (ruling Y1, from the user's words "Every such strip is fitted") | the plot that fills a strip a delete emptied fits Y whatever stood on the strip: a Y typed before the delete, one typed on the empty strip, a box drawn in the empty strip; with a unit or without | `wviewer::emptied_fit_y` gives up the mark, the Y the strip holds and the word that it was typed | a typed range stays under a plot without a unit and goes under one in `dB` or `deg` (as part 2 first had it); or a typed range stays at every plot | in `wviewer::emptied_fit_y` make the `dict remove` take `yemptied` alone and put the line `if {[wviewer::ytyped_is $G]} { return $G }` back after it (the proc as the driver's `snap_H6` holds it); rows `H2279-A3`, `E3`, `T1` to `T8` then turn |
| **A strip a MOVE emptied: THE USER'S OWN ANSWER** of 13 December 2026 (K1 of `rulings14_user_1213.md`, card `strip-emptied-by-moving-its-waveform-away`; ruling Y6) | the text the `ok` accepts: "My recommendation: the same as for a delete, the plot that fills it fits Y." | `wviewer::move_trace_in_graphs` marks the strip a move leaves with no waveform, as the delete marks the strip it empties | it keeps its old Y window, as before the batch (the card's `Today`) | take the one statement out of `wviewer::move_trace_in_graphs`; rows `H2279-A8`, `A9`, `M1` to `M10`, `M13`, `U2` then turn |

### What was measured first (today, on the code as it stood: `p2/m1.tcl`, `p2/m1_after.txt` written before any change)

**The doors that plot onto a strip a delete emptied** (a strip emptied at Y 0 to 1, a
waveform five times as high): the command `wviewer::add_trace`: Y 0 to 1, stored 0 to 1;
Graph > `Add Trace...`: the same; ASE-L's plot of a finished run in multi-plot mode: the
filled strip 0 to 1 beside a first strip on 0 to 5; a strip in `dB`: fitted, nothing
stored; a Y range typed in Graph > `Axes...` before the delete: kept. So the card's
`Today` holds: fitted with a unit, the old window without one.

**Under Shared X** (four strips, the third emptied; `m1_after.txt`, `T3a` to `T3c`):

| door, on another strip of the sub-window | the three strips that hold a waveform | the emptied strip |
|---|---|---|
| a right-button box in the first strip | on the box (2.498e-09 to 4.054e-09) | on the box, with them |
| `f` after it | 0 to 1e-08 | STAYS on the box |
| the key Right in the first strip | 5e-10 to 1.05e-08 | 5e-10 to 1.05e-08, with them: it leaves the box, and its own stored X (the box panned) is not drawn |
| `f` after it | 0 to 1e-08 | STAYS on 5e-10 to 1.05e-08 |
| Ctrl-R, the first strip holding an X | as they were | as it was |
| the results bar (the same file), the first strip automatic, the emptied strip holding an X of its own | 0 to 1e-08 | **0 to 1e-05** (the fault; `f`, the results bar again and Ctrl-R leave it there; a box in the first strip brings it back) |

The second reader's road (`T3b`: Shared X off, the key Right, `f`, Shared X on, a box in
the first strip, the results bar) gives the same 0 to 1e-05. The fault needs no `f`
where the emptied strip holds an X of its own (the reader's F7), and the builder's road
of part 1 (a door, `f`, a door) is the same state reached another way.

### What is built

The delete (`wviewer::delete_items`: the Delete key, Graph > `Delete...`, a waveform's
`Delete Trace`, a line given again from a log) marks every strip it leaves with no
waveform: the key `yemptied` in the strip's own dict, beside the Y window the delete
holds there and the note of the X. The mark is written with or without a view to hold
a window from.

`wviewer::add_trace` gives a strip its waveform at every plot door (read: ASE-L's plot
of a finished run and the plot button, `ase::ui::auto_plot`; a Direct Plot,
`ase::ui::dp_finish` through `wviewer::plot_signals`; a Plot Difference,
`ase::ui::pd_finish` through `calc::plot_rpn`; the Calculator, `calc::plot_rpn` and
`calc::wave_show`; the signal browser, `wviewer::browser_plot_ids` and
`wviewer::browser_sea_plot_idx`; Graph > `Add Trace...`, `wviewer::add_trace_ok`; a line
typed by hand or given again). For a strip that held no waveform it now asks
`wviewer::emptied_fit_y`: a marked strip gives up the Y window it holds and the engine
fits it; a range the user typed stays (`wviewer::ytyped_is`). `wviewer::display_raw`,
which appends to the first strip without `wviewer::add_trace` and which no menu calls,
asks the same.

The mark goes when a waveform is in the strip, by any road
(`wviewer::emptied_note_tidy` in `wviewer::set_graphs`), so a waveform moved, split,
dragged or pasted onto the strip takes it off without being fitted by this rule. It
stays in a saved state (the note of the X does not: `wviewer::state_note_off`).

### Rows, and how each was seen red

`tests/headless/test_wave_emptied_fit_y_2279.tcl`, in `hcases` and `dcases` before
`headless/test_no_untitled_litter`. Red was seen by running the suite through
`run_suites.sh` with `XSCHEM=/home/analog/g14wb/src/xschem` (that binary reads its own
tree's Tcl; the suite is my copy's), last at 16:25 on the suite as handed back: display
arm 19 red of 34, `--logdir` 20 red of 37
(`p2/logs/test_wave_emptied_fit_y_2279.{display,logdir}.before.log`). On my copy the
same suite: 34 of 34 and 37 of 37.

| rows | what | red on the code before |
|---|---|---|
| `H2279-A1` to `A5` | the mark, the rule, the typed range, the tidy, nobody sees it, a state keeps it (pure) | yes: no such proc, no such key |
| `H2279-A6` | where the code asks them, and that only `add_trace` and `display_raw` do | yes (the list of procs that ask the rule is empty; its source-reading parts read my copy's file on both) |
| `H2279-D1` to `D3` | the command, Graph > `Add Trace...`, `wviewer::plot_signals`: 0 to 5, nothing stored | yes: `{0 1} {0 1}` |
| `H2279-D4`, `D5` | the Calculator's plot, a Direct Plot after a run five times as high | yes: `{0 1} {0 1}` |
| `H2279-D6`, `D7` | ASE-L's plot of a finished run, multi-plot and single-plot mode | yes: 0 to 1 beside a first strip on 0 to 5 |
| `H2279-D8` | `wviewer::display_raw` | yes |
| `H2279-E1` | while empty: X and Y as before the delete; the mark | yes, by the mark alone (the windows are green on both) |
| `H2279-E2` | a zoomed Y is given up too, the X stays on the box | yes: the box's Y stored |
| `H2279-E6` | a saved state, the window closed, loaded, then the plot | yes |
| `H2279-K1`, `K3` | `u`, `U`; a second delete and plot | yes |
| `H2279-L2` (`--logdir`) | the delete's lines and a typed plot given again: fitted, as the session | yes: the session and its replay both on 0 to 1 |
| `H2279-E3`, `E4`, `E5`, `E7`, `K2`, `L1`, `S1` to `S3`, the "other strips" rows of `D1` to `D3`, the "no background error" rows | CONTROLS, green on both codes: a typed range stays; a waveform moved onto the strip; a strip in `dB`; a state of before this issue; `f`, Ctrl-R and the next run; the delete's lines; the three doors under Shared X | no, and they say so |

`H2279-K2` is green before because `f` fitted the strip then too: before the issue the
designer had to press `f` to see the curve.

### The user's form

`p2/reh/sc/roadF.tcl`, started with the user's start line in a scratch workarea (a copy
of ONE bench folder; `p2/reh/typed/roadF_*.run.sh` hold the line) with a copy of the
user's settings, at 1366x768 under openbox, on the code before
(`p2/reh/logs/roadF_before_1366.txt`) and after (`roadF_after_1366.txt`): Tools >
`Launch ASE-L`, Session > `Load State`, `ngspice_state1`, Simulation > `Netlist and Run`
(a real run, 2 threads), a right-button
box in the second strip (`Icc`), a click on its waveform, the Delete key, `Netlist and
Run` again, `u`, `U`, `f`, Ctrl-R; then the box and the delete again and Graph > `Add
Trace...` with `TEMPERAT`.

| step | before | after |
|---|---|---|
| the strip while empty | X and Y of the box | the same |
| after the second run's plot | Y 3.528e-05 to 0.0001034 (the box; the curve cut) | Y 1.7e-05 to 0.00014 (the curve whole over the X shown) |
| `u` | empty, X as shown, Y 0 to 2 | the same |
| `U` | Y of the box again | Y 1.7e-05 to 0.00014 |
| `f`, Ctrl-R | every strip whole | the same |
| `Add Trace...` of `TEMPERAT` (27 to 28) onto the strip emptied again | Y 3.528e-05 to 0.0001034: no curve in sight | Y 27 to 28 |

The two logs differ in nothing else (compared field by field: the mark, the Y of the
filled strip, its stored Y). The tree's status is the same before and after each road,
and no autosave file was left in the workarea (the road's own last line).

A second road, `p2/reh/sc/roadG.tcl` (after only, 1366x768): the steps of the look
card drafted in `p2/H2_look.md`, with no box: the waveform of `Icc` clicked, the Delete
key, the temperature entry set to 50, `Netlist and Run`, a click on an empty place,
`u`, Shift-`u`. The strip of `Icc`: Y -7.9e-08 to 0.00014 while empty; -5.7e-19 to
0.00015 after the run at 50 degrees, nothing stored; 0 to 2 after `u`; -5.7e-19 to
0.00015 after Shift-`u` (`p2/reh/logs/roadG_after_1366.txt`).

### Neighbouring states tried (`p2/m2.tcl`, `p2/m3.tcl`, `p2/m4.tcl` on both codes, where they differ only by the mark and the fit; `p2/m5.tcl` on the code after)

- Two tabs: the strip emptied in tab 1, Graph > `New Tab`, back, then the plot: fitted.
  A state saved while that tab is NOT in view holds the mark once and no note of the X.
- A second sub-window (Graph > `New SubWin`), its strip emptied and plotted again: fitted.
- A Y range typed in Graph > `Axes...` AFTER the delete, on the empty strip: kept by the
  plot, as before.
- The plot under Replace (`wviewer::plot_signals ... replace`): the sub-window is emptied
  to one new strip, as before; fitted on both codes.
- Shared X on, a box in the first strip, the third strip emptied, the plot: the strip is
  fitted over the X window the strips show (1.2 to 2 for the waveform's part in the box).
- `u` of the delete (the waveform back, no mark), `U` (emptied, marked), the plot: fitted.
- A strip of two waveforms: one deleted (no mark: the strip is not empty), the other
  (marked), the plot: fitted.
- Graph > `Delete Empty Strips` after the delete: the strip goes, as before.
- A strip emptied by MOVING its last waveform away, then a plot: 0 to 1 on both codes
  (the move stores every strip's window): card U3.
- A strip Graph > `Add Graph` made and never filled; a strip whose waveforms a plot's own
  Replace took out (`wviewer::clear_graph_traces`): fitted on both codes, no mark.
- A right-button box drawn in the EMPTY strip after the delete, then the plot
  (`p2/m4.tcl`, `Z1`): choice C6.
- A state that holds the mark, read by the code before (`Z3`): the Gaps.
- The session log in TWO processes (`p2/m5.tcl`, started with `--logdir` on a folder
  of mine, then a fresh xschem): the session's live lines are
  `wviewer::delete_items`, `wviewer::set_target_strip` and the plot typed into the
  Command window (`wviewer::plot_signals`); the word `yemptied` is not in the log;
  given again in the fresh process, the picture is the session's to the letter, the
  filled strip on 0 to 5 (`p2/m5_record_after.txt`, `p2/m5_replay_after.txt`).
- No display: `wviewer::delete_items` needs a viewer window; the pure rows run there.
- Not driven: a digital strip, a strip with Log Y, a second ASE-L session window (the
  mark lives in the strip of one viewer), a run under way.

### What changed that nobody asked for (before against after, measured)

1. An emptied strip's dict holds one more key (`yemptied`), also in a saved state and in
   the steps of the history; nothing is drawn from it and `u`'s "shows nothing" word does
   not see it.
2. `wviewer::display_raw` fits a first strip a delete emptied (C2).
3. A session log written before, given again now, ends with the strip fitted where the
   session had shown the old window (the issue's Limits).
4. A box drawn in the strip while it is empty: the plot showed the Y of the delete
   before and fits the strip now (C6).
5. One row of another item's suite turned (PF3).
Nothing else: the roads and probes above differ in no other field.

### What was run on the three arms

45 suites, each through `tests/headless/run_suites.sh` behind the guard, one at a time, on a private Xvfb with openbox at 1920x1080 and my temp folder; the figure is the suite's count of checks, `(n skip)` the `skip:` lines it printed (rows that did not run on that arm). PASS: without a display 44 of 45, display 45 of 45, `--logdir` 45 of 45. Skips itself whole (run_suites.sh's `SKIP`, nothing ran): test_calc_plot on nogui. Not PASS at its last run: none.

| suite | without a display | display | `--logdir` |
|---|---|---|---|
| `test_wave_emptied_fit_y_2279` | 6 (2 skip) | 34 (1 skip) [run 2] | 37 |
| `test_wave_emptied_undo_plot_2270` | 8 (2 skip) | 38 (1 skip) [run 2] | 43 |
| `test_wave_emptied_zoom_door_2271` | 5 (1 skip) | 40 [run 2] | 40 |
| `test_form_stays_above_2272` | 9 (2 skip) | 47 (4 skip) [run 2] | 51 |
| `test_wave_delete_keeps_windows_2221` | 4 (2 skip) | 76 (1 skip) [run 2; before: FAIL 1 FAILED (75 passed)] | 78 |
| `test_wave_clear_all_undo_2222` | 5 (2 skip) | 29 (1 skip) [run 2] | 31 |
| `test_wave_keep_selected_2161` | 7 (2 skip) | 84 (1 skip) [run 2] | 90 |
| `test_wave_axes_form_strip_2142` | 3 (2 skip) | 64 (1 skip) [run 2] | 67 |
| `test_wave_zoom_other_scale_2141` | 10 (3 skip) | 72 (1 skip) [run 2] | 75 |
| `test_wave_wheel_two_scales_2187` | 12 (1 skip) | 165 (1 skip) [run 2] | 167 |
| `test_wave_empty_strip_and_undo_1945` | 29 (1 skip) | 70 [run 2] | 70 |
| `test_wave_axis_undo_and_follow_1971` | 30 (1 skip) | 68 [run 2] | 68 |
| `test_wave_log_strip_own_x_2073` | 5 (1 skip) | 14 [run 2] | 14 |
| `test_wave_y_zoom_at_follow_2084` | 4 (1 skip) | 18 [run 2] | 18 |
| `test_wave_undo_view_1781` | 8 (1 skip) | 50 [run 2] | 50 |
| `test_wave_undo_row_rule_2086` | 4 (1 skip) | 51 [run 2] | 51 |
| `test_wave_fit_zoom_undo_1922` | 40 (1 skip) | 161 (1 skip) [run 2] | 164 |
| `test_wave_follow_at_reload_1987` | 5 (1 skip) | 36 [run 2] | 36 |
| `test_wave_add_graph_undo` | 22 | 32 [run 2] | 32 |
| `test_wave_expr_reattach_1734` | 35 (9 skip) | 76 [run 2] | 76 |
| `test_ase_plot_difference_1727` | 53 (27 skip) | 209 (1 skip) [run 2] | 211 |
| `test_wave_subwindows` | 302 | 610 | 610 |
| `test_wave_tabs` | 56 | 174 | 176 |
| `test_wave_empty_strips` | 28 | 98 | 98 |
| `test_wave_modes` | 212 | 489 | 489 |
| `test_wave_trace_menu` | 71 | 407 | 407 |
| `test_wave_pan_line_axes_form_2207` | 4 (1 skip) | 39 (1 skip) | 49 |
| `test_wave_made_strip_x_2027` | 9 (1 skip) | 22 | 22 |
| `test_wave_overlay_latest_1780` | 167 (1 skip) | 801 | 801 |
| `test_wave_split_keeps_axis_kind_1942` | 26 (1 skip) | 79 | 79 |
| `test_ase_replace_keeps_1765` | 78 (1 skip) | 274 | 274 |
| `test_wave_viewer` | 59 | 535 | 538 |
| `test_calc_plot` | skips itself (no X: Plot needs a real waveform viewer window) | 133 | 133 |
| `test_calc_wave_dest` | 125 | 125 | 125 |
| `test_wave_sigbrowser` | 154 | 373 | 373 |
| `test_wave_undo_follows_view_2085` | 10 (1 skip) | 33 | 33 |
| `test_wave_typed_x_kept_2083` | 5 (1 skip) | 27 | 27 |
| `test_wave_sharedx_user_strip_2082` | 9 (1 skip) | 34 | 34 |
| `test_wave_grid` | 525 | 782 | 782 |
| `test_issue_stamp` | 102 | 102 | 102 |
| `test_home_isolation` | 123 | 123 | 123 |
| `test_startup_quiz` | 745 | 830 | 830 |
| `test_ase_saved_results_1705` | 85 | 98 | 98 |
| `test_registered_banner_1626` | 10 | 10 | 10 |
| `test_no_untitled_litter` | 28 (2 skip) | 29 (1 skip) | 29 (1 skip) |

`[run 2]` marks a suite run twice on that arm; the figure is the last run's. Why: the
display arm ran first (15:44 to 15:55), and during it I corrected two block comments
of `src/wave_viewer.tcl` (15:50:13; no statement of code) and turned row `NA2221-D4`.
The 21 suites that had run before that minute were run again on the display arm
afterwards (`p2/logs/fam_d2.txt`, `fam_d3.txt`); the arms without a display and with
`--logdir` ran whole after it. One line a run: `p2/logs/fam_*.txt`.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
`tclsh /home/analog/gbs15/R14/check_lists.tcl /home/analog/g14h`: terminators 2 of 2; `hcases` 532 entries and `dcases` 512, both ending in `headless/test_no_untitled_litter`, no entry twice, none outside the lists; the quiz bank complete, 548 questions, no id twice.

### Choices built that the user's words do not spell out (confirm cards; each can be turned)

- **C1. What "such a strip" is.** Asked: "a strip whose last waveform was deleted, then
  filled by a plot". Built: a strip that `wviewer::delete_items` left with no waveform
  (the Delete key, Graph > `Delete...`, `Delete Trace`), told by a mark the delete
  writes. The other option: every strip that holds no waveform and a stored Y window,
  however it was emptied (U3). Undo: none needed; it is the narrow reading.
- **C2. `wviewer::display_raw` asks the rule too.** Asked: every door that plots. Built:
  the one command that puts a waveform on a strip without `wviewer::add_trace` (no menu
  of the product calls it; scripts and suites do). The other option: leave it. Undo:
  take its one statement out; row `H2279-D8` and the last word of row `A6` go with it.
- **C3. The mark is a key of the strip** (`yemptied`, as `ytyped`, `xkindby`,
  `xemptied`), so it travels with the history's steps and a tab not in view, and it is
  taken off at every write of the model once a waveform is in the strip. The other
  option: a record beside the model, to be kept in step by hand. Undo: -.
- **C4. The mark is written whether or not the delete had a view to hold a window
  from.** The other option: only where the delete held a Y. Undo: move the statement
  into the `if` block above it in `wviewer::delete_items`.
- **C5. The mark is kept in a saved state** (issue 2279, Open 3). Asked: every such
  strip. Built: the state file holds the mark of an emptied strip, so the first plot
  after `Load State` fits it (row `H2279-E6` reads the file on disk and opens the
  session again from it). The other option: taken off as the note of the X is (the
  driver's ruling R3 of part 1 was about that note): the strip then keeps the old
  window at the first plot after a load, as before this issue. Undo (READ, not
  tried): `wviewer::emptied_notes_off`, which `wviewer::state_note_off` runs over a
  state on its way to the file, takes the key `yemptied` off too (its test and its
  `dict remove`, as `wviewer::emptied_note_tidy` has them now); row `H2279-E6` and the
  last word of `A5` turn.
- **C6. A zoom made in the empty strip AFTER the delete is given up by the plot too.**
  Asked: "fitted in Y to the new waveform". Built: the plot blanks whatever Y window the strip holds, and a right-button box drawn in the EMPTY strip after the delete does not stand against it. Measured (`p2/m4_after.txt`, `p2/m4_before.txt`, `Z1`): such a box is shown while the strip is empty (Y 0.2443 to 0.3347) and is not stored in the strip; before this issue the plot dropped it too and drew the waveform in the Y of the delete (0 to 1); now the strip is fitted (1.2 to 2, the waveform over the X shown). The other option: a zoom made on the empty strip is kept by the plot (no code before or after did that). Undo: -.

### Decisions that are the user's (open cards; none is built)

- **U1. Under Shared X, what an emptied strip that is not the first of its sub-window
  shows after another result is shown, the first strip automatic** (`EXTRA.txt`, thing
  3; issue 2279, Open 1; issue 2271, Open 1). Today: X 0 to 10u. STOPPED: a zoom and a
  pan on another strip put the emptied strip on the X the other strips show; `f` leaves
  it on the window it showed (the table above; rows `H2279-S1` to `S3` hold the three
  doors, so a change of any of them is seen). The answers a cure could give, on the
  second reader's road (a box in the first strip, then the results bar; the other strips
  come back on the whole run): (a) as a zoom and a pan: the X the other strips show, the
  whole run; (b) as `f`: the window it showed before the door, the box, which the other
  strips drop at that door; (c) as the same door does today when the emptied strip
  holds NO X of its own (issue 2271, row `H2271-D1`): the X of the delete, written
  into the first strip too, so that every strip of the sub-window is held on it
  (`p2/m4_after.txt`, `Z2`, the same on the code before: after the door the first
  strip and the emptied strip both store 0 to 1e-08 and all four show it; in that
  probe the X of the delete is the whole run).
  The search of point 76: `rule 2221` (what an emptied strip shows) is open in the owed
  queue and the user's; K2's last sentence ("it goes on showing what it showed") reads
  on (b), part 1's finding F1 named (a) as "the cure", and the same door answers (c)
  one state away. Where a cure would sit
  (READ, not tried): (c) is one branch in `wviewer::emptied_x_held`, which passes by a
  strip that names an X end although under Shared X that X is not drawn; (a) and (b)
  need a step AFTER the rebuild that gives the emptied strip's rect the X to show, at
  the doors or in `wviewer::regenerate`'s keep (the results bar and `wviewer::reload`
  are item K's ground). The mark of part 2 tells a strip a delete emptied from one that
  never held a waveform, which any of the three needs.
- **U2. A Y range typed in Graph > `Axes...` on a strip that is emptied and filled by a
  plot** (issue 2279, Open 2). Built: as before this issue, kept by a plot without a
  unit, given up by a plot in `dB` or `deg`. The other options: given up at every such
  plot; kept at every such plot.
- **U3. A strip emptied by moving or dragging its last waveform away, then filled by a
  plot** (issue 2279, Open 4): drawn in the window the move stored, 0 to 1 for a
  waveform five times as high, on both codes (`p2/m3_after.txt`, `M1`). The same thing a
  designer sees, by the cause issue 2221's Open 1 names (a move stores every strip's
  window), which the user kept by name (`rule-first`). Not built.

### Quiz (part 2)

One question, `wv-emptied-strip-fitted-by-the-next-plot` (topic `Waveform viewer empty
strip`, after `wv-emptied-strip-zoom-dropped-at-a-reload`): what Y a strip shows when
the one waveform of it was deleted and the next run plots one five times as high. Its
proof asks `wviewer::add_trace` and `wviewer::delete_items` for the two statements and
evaluates `wviewer::emptied_fit_y` on a marked and on an unmarked strip.
`test_startup_quiz` ran with it on the three arms (the table above).

### Gaps I know of (part 2)

- **Thing 3 is not built** (U1).
- The signal browser's two doors and Plot Difference are read, not driven: they hand
  their waveform to `wviewer::plot_signals` or `calc::plot_rpn`, which rows `D3` and `D4`
  drive.
- A state saved now and read by a build before this issue: that build carries the key as it carries any key it does not know and draws nothing from it; the plot keeps the old window there, as it did (`p2/m4_before.txt`, `Z3`: 0 to 1 for a waveform five times as high). The key stays in that strip in the older build, also once it holds a waveform. Read back by this build, a mark on a strip that holds a waveform is taken off at the first write of the model and fits nothing (READ, not driven: `wviewer::emptied_fit_y` is asked only for a strip with no waveform).
- The look is not paid. A card for the driver's page is drafted in `p2/H2_look.md`
  (the road of the second batch's card on the delete, with its step 5 said anew); its
  steps were rehearsed off screen by `p2/reh/sc/roadG.tcl` (events generated on a
  private display at 1366x768, NOT typed by a hand; `p2/reh/logs/roadG_after_1366.txt`: real runs at 27 and at 50 degrees, exit 0, no probe error, the tree's status the same before and after, no autosave file left; the strip of `Icc` read Y -7.9e-08 to 0.00014 while empty, -5.7e-19 to 0.00015 after the run at 50 degrees with nothing stored, 0 to 2 after `u`, -5.7e-19 to 0.00015 again after Shift-`u`). The user's own screen
  has not seen it, and no `look` was filed in the owed ledger (a builder files none).
- The real Delete key is in the user's form road only; the rows call
  `wviewer::delete_items`, the worker of the key, the dialog and the menu entry.
- A digital strip and a strip with Log Y are not driven.
- `doc/claude/TEST_LESSONS.md`: one bullet added at the end of its section 2 (a row that searches `info body` for a call also finds a comment that names the proc).

### Findings (part 2)

### PF1 (no defect, explained; kept so that the next reader of the roads does not chase it): in the user's form, strips 6 and 7 hold a stored Y

`roadF_{before,after}_1366.txt`, `roadG_after_1366.txt`: the strips `v(x1.net3)` and
`v(x1.x1.net6)`, and no other, hold a stored Y window after the delete
(`{-0.0013 0.9} {-2.9e-16 1.5}`), keep it at the next run and give it up at `f`. It is
not the delete's: the state the road loads (`ngspice_state1`, read in the scratch
workarea) holds exactly these two ranges for these two strips. Same on both codes.

### PF2 (LOW, a note for rows): a row that looks for a call in `info body` finds a comment that names the proc

Row `H2279-A6` first counted `wviewer::delete_items` among the procs that ask
`wviewer::emptied_fit_y`: its comment names it. The row reads bodies without their
comment lines now (`hf_nocomment`).

### PF3 (a row of another item TURNED, with its reason): `NA2221-D4` pinned the rule the user replaced

`tests/headless/test_wave_delete_keeps_windows_2221.tcl`, row `NA2221-D4`, asked that a
waveform plotted into the emptied strip "KEEPS THE Y WINDOW OF THE WAVEFORM THAT LEFT"
(Y 0 to 1): the rule of before the answer. It went red on the display arm at its first run after the change
(got 0 to 3; `p2/logs/fam_d1.txt`), which is the change asked for. The row now asks
the fit (`[list {} {0 3} {0 1e-08}]`) and its comment says why. No other row of the
family moved (the table above).

### PF4 (a look card of the second batch made untrue in one step)

The card `look-after-one-waveform-is-deleted-a-later-run-is-drawn-whole-in-the-strips-that-stay`
(`/home/analog/gbs15/R13/cards/try_cards14.final.json`, read only) says in its step 5
that the strip the delete emptied "keeps the Y it showed, so the tops of the new `Icc`
end at its upper edge". After this part that strip is fitted. The step's old and new
wording, whole, are at the end of `p2/H2_look.md`; the page is the driver's.

### What the driver must decide (part 2)

- **U1 (MEDIUM, older, not built by the stop rule).** Which of (a), (b), (c). (c) is
  one branch in H's own proc; (a) and (b) need a step after the rebuild (K's ground).
- **U2, U3**: cards for the live page (U2 is built the narrow way). **C5** (the mark in
  a saved state) is the one confirm card a designer can notice.
- **C2**: `wviewer::display_raw` in or out.
- **PF4**: the older look card's step 5 on the live page, and the new card of
  `p2/H2_look.md`.

The `## Join` above (before `## Part 2`) is whole for both parts: its table holds the
seven procs of part 2 and its last two points say what a merged tree must keep.

### About my own runs (part 2)

- Start of part 2: 15:19:35 MST, 13 December 2026 (`date`). These lines written at 16:38:24 MST, 13 December 2026. My own work as I count it: about 68 minutes of the 130 (81 minutes on the clock from 15:19:35 to the hand-back, less the 13 minutes the guard held my starts).
- The guard `ok_to_run.sh` stood before every start (`p2/pr.sh`, `p2/rs.sh`, `p2/reh/run.sh`): 6 wait(s) printed by the guard, 780 s in all.
- ONE process tree at a time; no `make` (no C changed, the copy was built). No `kill`, `pkill` or `killall`.
  Starts of mine that ended at their `timeout`: suites 0, probes 0.
- One refusal by the harness: a foreground `sleep` chained before a read of a log. After it I used no `sleep`:
  the family ran as background starts (three in all: the three arms, the road `roadG`, the 19 display re-runs,
  never two at once) and I waited for each with `timeout <n> tail --pid=<its pid> -f /dev/null`, at most 115 s
  a time (one wait of 540 s was moved to the background by the harness after 180 s and ended at its own
  `timeout`). The driver may weigh whether that wait is within the refusal; it starts nothing and reads nothing.
- Nothing started on the user's screen: every start had `env -u DISPLAY AUDIT_DISPLAY=private` and
  `TMPDIR=/home/analog/t14/h`. No schematic of the tree was saved; the roads in the user's form ran in a scratch
  workarea under `p2/reh/` (a copy of ONE bench folder, `src` a link to the tree under test) with a copy of the
  user's settings (`/home/analog/gbs15/R9/C/reh/home0`, read only), 2 threads.
- `/tmp/Xschem.log*`: not written, moved or deleted by me. Newest before my first start: 13 December 13:31:45
  (`/tmp/Xschem.log.2`; `/tmp/Xschem.log` 08:49:50). Now: the newest of the 10 files is `/tmp/Xschem.log.2`, 13 December 13:31:45: none is newer than before my first start
- Autosave files (`*~.sch`, `*~.sym`): 0 in the copy at the start; now 0 in `/home/analog/g14h`, 0 in
  `/home/analog/g14wb`.
- My temp folder `/home/analog/t14/h`: 0 entries now (the three files my roads left there, `Xschem.log`, `Xschem.log.1` and
  `Xschem.log.2`, were removed by their full paths).
- No commit. No number minted (2279 was reserved). `doc/claude/issues/NUMBERING.md` not touched.
  `git status --short | wc -l` of the copy: 11.
- Left in `/home/analog/gbs15/R14/H/p2/`: the probes `m1.tcl` to `m5.tcl` with their outputs, `logs/` (one
  log a suite and arm, before and after; `fam_*.txt`, one line a run), `reh/` (the roads, the two scratch
  workareas `waA` and `waB`, the copies of the settings `home.*`), `H2_look.md`, `work/` (probe scratch),
  the scripts that ran them. Nothing of part 1 in `/home/analog/gbs15/R14/H/` was changed.

### Files (part 2; `git status --short` of the copy)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/1945-waveform-viewer-a-trace-onto-an-empty-strip-an-emptied-strip-and-two-older-defects-of-undo.md
 M doc/claude/issues/2221-waveform-viewer-a-delete-leaves-the-windows-of-the-strips-that-stay.md
 M doc/claude/issues/2271-waveform-viewer-a-zoom-on-an-emptied-strip-is-dropped-at-another-result-and-in-a-saved-state.md
 M doc/claude/left_1915_batch/receipts/R14-H-fix.md
 M src/startup_quiz_bank.tcl
 M src/wave_viewer.tcl
 M tests/headless/test_wave_delete_keeps_windows_2221.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2279-waveform-viewer-a-strip-a-delete-emptied-is-fitted-in-y-by-the-plot-that-fills-it.md
?? tests/headless/test_wave_emptied_fit_y_2279.tcl
```

## Repair pass (part 2)

The driver's rulings Y1 to Y5 (`/home/analog/gbs15/R14/rulings14_H6.md`, the driver's, not
the user's, but where they quote the user) and Y6 (given at 17:57 from the user's answer
of 17:44 on the page of decisions, `/home/analog/gbs15/R14/rulings14_user_1213.md`, K1)
on the second reading of part 2
(`/home/analog/gbs15/driver/verify14_H6.md`, findings F1 to F9; its probes in
`/home/analog/gbs15/R14/Hv/r2/`, read only). Builder's receipt. Copy `/home/analog/g14h`,
nothing committed. Probes, logs and the road of this pass: `/home/analog/gbs15/R14/H/p2/rp/`,
`p2/logs/`, `p2/reh/`. Start 17:21:59 MST, 13 December 2026 (`date`).

**Verdict: done.** Y1 built. Y2 built and NOT taken out: the rows that must stay held at
the first run after the cure, ten minutes into Y2; the stop rule was not used. Y3: the
look card says step 5 on `TEMPERAT` and was typed once more at 1366x768. Y4: the papers.
Y5 not built, as ruled. Y6 built: one arm in the one proc every move passes; the two
doors by which a move takes a strip's last waveform both pass it, and no door is left.

### Procs changed or added by the repair pass (full names; all in `src/wave_viewer.tcl`; no C)

| proc | what |
|---|---|
| `wviewer::emptied_fit_y` | Y1: its `wviewer::ytyped_is` line is out; the typed word (`ytyped`) goes with the mark |
| `wviewer::emptied_shared_x` | Y2, NEW: in the viewer's context, for each sub-window under Shared X, every strip with the mark and no waveform takes ON ITS RECT the X window that the first strip of its sub-window that holds a waveform shows; answers the strips written |
| `wviewer::regenerate` | Y2: one statement, after the strips were fitted and before what each axis shows is read back |
| `wviewer::fit` | Y2: the same call for Fit's target sub-window after its own fit; the strips it answers store no X afterwards (`x1`, `x2` blanked; the Y the delete held stays) |
| `wviewer::move_trace_in_graphs` | Y6: one statement after `wviewer::strip_emptied`: the strip the move leaves with no waveform gets the delete's mark (`yemptied`) |

Read and not changed: `wviewer::shared_graphs`, `wviewer::emptied_x_held`,
`wviewer::emptied_carry_x`, `wviewer::emptied_back_x`, `wviewer::empty_keeps_x`,
`wviewer::emptied_note_x`, `wviewer::reload`, `wviewer::rawbar_load`,
`wviewer::sharedx_toggle`, `wviewer::axis_apply`, `wviewer::ytyped_mark`,
`wviewer::ytyped_is`. Two block comments were made true (the one over the two procs of
the Y rule, and a new one over `wviewer::emptied_shared_x`).

Other files: `tests/headless/test_wave_emptied_fit_y_2279.tcl` (rows `A3`, `E3`, `S2`, `S3`
turned; rows `A7` to `A9`, `T1` to `T13`, `S4` to `S15`, `M1` to `M13` new; its header made
true; one delete taken out, point 117), `src/startup_quiz_bank.tcl` (the tip's sentence
turned, its question and proof made to cover the move; one new question for Shared X),
issues 2279, 2271, 2221, 1945 (the sentences the rulings turn), this receipt (its
`## Join`: five rows and one point), `p2/H2_look.md` (the look card).

### Y1: one rule for the plot that fills a strip a delete emptied

Read first, as ruled: `wviewer::emptied_fit_y` returned the strip untouched where
`wviewer::ytyped_is` said the Y range it holds is the typed one. That one line made the
three answers of F1. It is out: a marked strip gives up whatever Y window it holds, and
the key `ytyped` goes with the mark, so the strip is no longer "a strip with a typed
range" for the rules of issues 1971 and 2084. Nothing else changed: the rule is still
asked only for a strip with the mark at `wviewer::add_trace` (a strip that held no
waveform) and `wviewer::display_raw`.

Rows red first on the copy as it stood (17:25:16, display arm,
`p2/rp/y1_red_display.log`: 10 FAILED, 38 passed): `H2279-A3`, `E3`, `T1` to `T8`.
After the cure (17:25:42): 48 of 48.

| rows | what | on the copy before the cure |
|---|---|---|
| `H2279-A3` (turned, pure) | a marked strip gives up a typed range and the typed word; a strip with no mark keeps its typed range to the letter | red |
| `H2279-E3` (turned) | 0 to 0.5 typed BEFORE the delete; while empty the strip shows 0 to 0.5; the plot: 0 to 5, nothing stored, no typed word | red: 0 to 0.5 |
| `H2279-T1`, `T3` | typed BEFORE the delete, a plot without a unit, by `wviewer::add_trace` and by Graph > `Add Trace...` | red: 0 to 0.5 |
| `H2279-T5`, `T7` | typed on the EMPTY strip (shown while empty), the same two doors | red: 0 to 0.5 |
| `H2279-T2`, `T4`, `T6`, `T8` | the same four with a waveform in `dB` (the AC result, every strip in `dB`) | red by the typed word alone: the fit was there, the key `ytyped` stayed in the strip |
| `H2279-T9`, `T11` | a box drawn in the EMPTY strip, a plot without a unit, two doors; THE FIT UNDER A ZOOMED X: the X stays on the box and the Y window frames the waveform's part over it to within 0.2 (the engine's fit of the samples inside; F7 is not cured) | green (fitted since part 2; red on the code before part 2) |
| `H2279-T10`, `T12` | the box and a waveform in `dB`, two doors | green (as above) |
| `H2279-T13` (control) | a strip NO delete emptied keeps a typed range: a strip Graph > `Add Graph` made and never filled, and a strip that holds a waveform | green on every code |

While the strip is empty it goes on showing what it was given (rows `T1` to `T12` read it
before the plot: the typed range, or the box). The mark's rules C1 to C6 are as they
were (rows `A1`, `A2`, `A4` to `A6`, `D1` to `D8`, `E1`, `E2`, `E4` to `E7`, `K1` to `K3`).

### Y2: under Shared X a strip a delete emptied reads the X the other strips of its sub-window read

**Measured first on my copy, before the cure** (17:27, with Y1 in): the second reader's
three probes, copied to `p2/rp/q2.tcl`, `q5.tcl`, `q7.tcl` with only the output folder
changed, at 1366x768: `p2/rp/q2_y1.txt`, `q5_y1.txt`, `q7_y1.txt`. They read what the
reader's table says, row for row.

**The cure, one rule in one proc.** Under Shared X a strip that holds a waveform gets
its X from the first strip's stored window or, where that is automatic, from the
engine's fit of its own data. A strip with no waveform cannot be fitted, so it stood
apart at every door that fits. `wviewer::emptied_shared_x` gives each marked, empty
strip, on its rect only, the X that the first strip of its sub-window that holds a
waveform has just been given. It is asked where the rects are given their X: at the end
of the rebuild (`wviewer::regenerate`: every door but Fit ends there: the results bar,
Ctrl-R, a saved state, the results dialog, `u` and `U`, the tick of Shared X) and in
`wviewer::fit` after its own fit. Nothing is written to the model and no carried view is
changed, which is why the doors that had to stay did: `wviewer::emptied_x_held` still
finds the emptied strip's X carried, and the results bar still holds the strips of the
sub-window on the X of the delete where the emptied strip stores none. `f` also blanks
an X the emptied strip stored (the reader's "stores nothing").

**After the cure** (17:29, the same three probes: `q2_y2.txt`, `q5_y2.txt`, `q7_y2.txt`):
12 of the 191 lines of `q2` differ, 4 of `q5`, 7 of `q7`, and every one is a row that had
to change (`p2/rp/q2.diff`; no line of the Shared X off rows `E1` to `E8` or of the
saved-state rows `V1` to `V3` moved).

**The table of doors as it reads now** (four strips, the third emptied, Shared X on, a
run of 10 ns; "with them" = the X of the three strips that hold a waveform):

| door | the three strips | the emptied strip before the pass | now | probe rows; suite row |
|---|---|---|---|---|
| a right-button box in the first strip | the box | the box | the box, STAYS | `SA1`; `S1` |
| the key Right in the first strip | 0.5 to 10.5 ns | with them | with them, STAYS | `SA2`; `S3` |
| `f` after the box | 0 to 10 ns | stayed on the box | **0 to 10 ns, with them; stores no X** | `SA3`, `SA13`, `SC1`; `S2` |
| `f` after the pan | 0 to 10 ns | stayed on 0.5 to 10.5 ns, the only strip storing an X | **0 to 10 ns, with them; no strip stores an X** | `SA4`; `S3` |
| the results bar, the emptied strip storing no X | held on the X of the delete (written into the first and the emptied strip) | the X of the delete | the same, STAYS (issue 2221's Limit) | `SA5`, `SA6`, `SA11`, `SA12`, `SC3`, `SC5`; `S5` |
| the results bar, the emptied strip ALONE storing an X | 0 to 10 ns | **0 to 10u** | **0 to 10 ns, with them** | `SB12`, `P2`, `m6` `R1`, `R2`; `S7` |
| a saved state loaded, the emptied strip alone storing an X | 0 to 10 ns | **0 to 10u** | **0 to 10 ns, with them** | `L3`; `S8` |
| a saved state loaded otherwise | the X of the delete | the X of the delete | the same, STAYS | `L1`, `L2`, `L4` |
| Ctrl-R on a longer run (20 ns) | 0 to 20 ns | stayed on 0 to 10 ns (after a box and `f`: on the box) | **0 to 20 ns, with them** | `SA9`, `SA14`, `m6` `R3`; `S4` |
| a box, then Ctrl-R on the longer run | the box | the box | the box, STAYS | `SA10`; `S4` |
| the results dialog: the AC analysis and back, after a box | the box | the box | the box, STAYS | `SA16`; `S6` |
| a plot onto the emptied strip | 0 to 10 ns | joined them, Y fitted 0 to 5 | the same, STAYS | `P1`, `P2`; `S9` |
| `u` after the `f`, then `U` | the box; 0 to 10 ns | the box; stayed on the box | the box; **0 to 10 ns, with them** | `m7` `U1`, `U2`; `S14` |
| Shared X ticked while the emptied strip stands apart AND IS NOT THE FIRST STRIP (corrected in the last pass: with the emptied strip first the strips that hold a waveform go to its old box at the tick, on both codes, older: the closing reader's F2, a Limit of issue 2279) | as they were | stayed apart; 0 to 10u where it alone stored an X | **with them**; unticked again it stays there (untrue after a pan and `f` until the last pass built it: F1) | `m6` `R1`, `m7` `X4`; `S15`, `S7` |
| Shared X OFF: `f`, Ctrl-R | 0 to 10 ns, 0 to 20 ns | goes on showing what it showed | the same, NOTHING CHANGES | `E1` to `E8`, `m6` `O1`, `O2`; `S10` |
| every strip of the sub-window emptied | - | a box holds the four, `f` moves none, the results bar holds them on the X of the delete | the same, AS IT WAS | `m6` `A1`; `S11` |
| the emptied strip the FIRST of its sub-window (below) | | | | `m6` `F1` to `F3`; `S12` |
| a strip Graph > `Add Graph` made, never filled (no mark) | 0 to 10 ns | 0 to 10u | the same: not asked | `S13` |
| a strip a MOVE emptied (ruling Y6): a box, `f`, Ctrl-R on a longer run | the box; 0 to 10 ns; 0 to 20 ns | no mark: `f` left it on the box, Ctrl-R on 0 to 10u | **with them at every door**, as a strip a delete emptied | `m9` `V8`; `M13` |

**The emptied strip the FIRST of its sub-window, measured** (`p2/rp/m6.tcl`, both codes;
`m6_before.txt` is the code before part 2). Before: a box in the second strip took the
four onto the box; `f` left the emptied first strip on the box beside three strips on
the whole run; a pan then stored the box, panned, in the first strip, and from then on
the three others were drawn on it at every rebuild: the results bar took all four onto
that stale window. No door showed 0 to 10u, but the empty first strip did take the
others to a window nobody asked for. Now: at each of the eight doors of the row the
four strips show one X and it is never 0 to 10u: the box, the whole run after `f` (the
first strip stores nothing), the pan, the whole run, the X of the delete at the results
bar (written into the first strip: issue 2221's Limit) and still that X after a longer
run read with Ctrl-R (the same Limit; `f` then shows the longer run, `m6` `F3`).

**Rows.** `H2279-S1` to `S15` (the old `S1` to `S3` rewritten) and the pure row `A7`
(the proc answers nothing with Shared X off; where the rebuild and Fit ask it, by
reading the source; no other proc asks it). Seen red on the code before part 2, whose
code for Shared X is the copy's of before this pass to the letter (17:35:42, display
arm, `XSCHEM=/home/analog/g14wb/src/xschem`,
`p2/logs/test_wave_emptied_fit_y_2279.display.before.log`: 39 FAILED, 19 passed, of the
58 rows the suite then had): `S2`, `S3`, `S4`, `S7`, `S8`, `S9` (by the Y of the plot
alone), `S12`; green there and here, as controls: `S1`, `S5`, `S6`, `S10`, `S11`, `S13`.
`S14` and `S15` were added after that run; `m7_before.txt` holds their roads on that
code (`U1`: `U` leaves the emptied strip on the box; `X4`: it stays on the box when
Shared X is ticked). The suite's `S` rows were NOT run on my copy before the cure: they
were written after it; on my copy before the cure the red is in the probes above.

**`H2271-D1` did not turn**, though the ruling expected it to: the row holds the results
bar where the emptied strip stores no X (the strips held on the X of the delete), which
the ruling lists among the rows that must stay, and the cure writes rects only.
`test_wave_emptied_zoom_door_2271` is green with all its rows as they were.

**The stop rule was not used.** Y2 began at 17:25:42; the cure was in and the probes
showed only the rows that had to change at 17:29:40; the suite's rows were green at
17:35:21.

### Y3: the look card

`p2/H2_look.md`, rewritten. Step 3 empties the FIRST strip, `TEMPERAT`; step 5 SEE:
Y 50 to 51 with the waveform in view (before issue 2279: 27 to 28 and no curve in the
box). The older card's `today` text: the two sentences part 2 makes untrue, old and new,
and its step 5, old and new, are at the end of that file. Typed once more at 1366x768 on
a private display under openbox, with the user's start line in the scratch workarea and
a copy of the user's settings, by `p2/reh/sc/roadH.tcl` (events generated, NOT typed by
a hand):

| step | the code before part 2 (`p2/reh/logs/roadH_before_1366.txt`, 18:50:21) | the copy now (`roadH_after_1366.txt`, 18:51:02) |
|---|---|---|
| 2, the first run at 27 degrees | seven strips, the first `TEMPERAT` on Y 27 to 28 | the same |
| 3, a click on the waveform of `TEMPERAT`, the Delete key | the strip empty, Y 27 to 28 held in it, no mark | the strip empty, Y 27 to 28 held in it, marked |
| 5, SEE after the run at 50 degrees | `TEMPERAT` back in the strip, **Y 27 to 28, 0 of 133 columns of its plot box hold a pixel of the waveform** | **Y 50 to 51, nothing stored, 133 of 133 columns hold one** |
| 6, a click on an empty place of the first strip (at 215,41), `u` | the strip empty, Y 0 to 2 | the strip empty, Y 0 to 2, marked |
| 6, Shift-`u` | Y 27 to 28, no curve | Y 50 to 51, the curve |
| leaving | exit 0, no probe error, no autosave or untitled file in the workarea, the tree's status as before | the same |

Both at 1366x768, the main window 1307x1040+51+0, the Tip of the day closed with its
`Close`, Shared X off, the plot box of the first strip 536 by 20 pixels. A first try
of the road on the copy (18:18:47, `p2/rp/roadH_first_try_1366.txt`) clicked for step
6 on the strip of `Icc`, found no empty place there and gave `u` to the ASE-L window;
steps 1 to 5 read the same as in the second try (finding RF6).

### Y4: the papers

- The tip `wv-emptied-strip-fitted-by-the-next-plot`: its sentence on a typed Y now says
  the one rule; its proof gained two clauses (a typed and marked strip is blanked, a
  typed strip with no mark is not). A second question,
  `wv-emptied-strip-shared-x-goes-with-the-others`, for what Y2 built.
- Issue 2279: the fitted window is said as a reading of the axis, not of the waveform's
  ends (F5), with a Limit for the fit under a zoomed X (F7, not cured); the bullet on a
  typed Y and Open 2 turned (Y1); a bullet, the "How" and Open 1 with the table of doors
  as it reads now (Y2); "after `u` ... its X is the one the strip had at the DELETE"
  (F5); one sentence for F8 (a state the older code saves again can carry the mark on a
  strip that holds a waveform; the load drops it); Limits for every strip of a
  sub-window empty, a strip Graph > `Add Graph` made, the results bar's hold, the untick.
  The stamp is `tree=fb0fa086e`, a commit of the user's tree (point 116), `open=4`
  unchanged: Open 1 and Open 2 stay in the list as choices BUILT under the driver's
  rulings, with the other answers, for the page.
- Issue 2271, Open 1: the sentence "no `f` is needed" is corrected (the condition is that
  the emptied strip is the ONLY strip that stores an X; it was `f` after a pan that left
  it so), and it says the fault is built away by issue 2279's repair pass.
- Issue 2221: four places where Y2 turns a sentence, each by a parenthesis that says so
  (a longer run read with Ctrl-R; `f` at the doors that carry nothing; the emptied strip
  after a longer run, twice). Its Limit "The doors that carry nothing" is as written.

### Y6: a strip a MOVE emptied is fitted by the plot that fills it

The user's answer (K1 of `/home/analog/gbs15/R14/rulings14_user_1213.md`: an `ok` at 17:44
on 13 December 2026 to the card whose text reads "My recommendation: the same as for a
delete, the plot that fills it fits Y"). The driver's ruling Y6 reached me at 17:57.

**The doors, found by reading** (every caller of the pure `wviewer::move_trace_in_graphs`,
of `wviewer::move_traces_in_graphs` and of `wviewer::split_graph_in_graphs`, and every
place that takes a waveform out of a strip's list):

| door a designer uses | the command | can it take a strip's LAST waveform? | built |
|---|---|---|---|
| ONE waveform dragged onto another strip and dropped | `wviewer::move_trace` (the drop gives it with the word `kind2`) | yes | **yes**: the strip is marked |
| SEVERAL waveforms dragged and dropped | `wviewer::move_traces` (through `wviewer::move_traces_in_graphs`) | yes | **yes** |
| either line typed in the Command window or given again from a session log | the same two commands | yes | **yes** (the same procs; not driven from a log) |
| a waveform's menu, `Move to Separate Strip` | `wviewer::move_trace_to_new_strip` | **no**: it refuses a strip that holds one drawn waveform ("has nothing to separate") | nothing to build |
| a strip's menu and Graph > `Split Strip` | `wviewer::split_strip` (`wviewer::split_target_strip`, `wviewer::split_graph_in_graphs`) | **no**: the split moves the second waveform and up; the strip it splits keeps its first (row `H2279-A8`) | nothing to build |
| a key | none moves a waveform | - | - |
| a drop into ANOTHER sub-window | the same two commands, then `wviewer::drop_emptied_sources` | the emptied strip is REMOVED, as before (unless it is its sub-window's last strip: it stays, marked) | read, not driven |

So the doors share one place: both commands that can empty a strip pass
`wviewer::move_trace_in_graphs`, and the arm is one statement there, after
`wviewer::strip_emptied`. No door is left unbuilt. Not doors of a move, and not marked,
as in part 2: `wviewer::delete_in_graphs` (the roads of `wviewer::owned_drop`,
`wviewer::traces_drop`, `wviewer::ovl_tidy`) and `wviewer::clear_graph_traces` (ASE-L's
Replace).

**Measured first on the copy as it stood** (Y1 and Y2 in, no Y6; `p2/rp/m9.tcl`, output
`rp/m9_y5.txt`, 18:01:54, four strips over a 10 ns run 1 V high):

- the third strip's one waveform moved away, by either command, then a waveform five
  times as high plotted onto the strip: Y 0 to 1, stored, no mark (the sliver);
- `Move to Separate Strip` of a strip's one waveform: refused, the four strips as they
  were; `Split Strip` of the strip that holds two: five strips, one waveform each;
- under Shared X, the move, a box in the first strip, `f`: the emptied strip stays on
  the box beside three on the whole run; a longer run read with Ctrl-R: the emptied
  strip on 0 to 10u;
- **what a waveform MOVED ONTO an emptied strip shows (not changed by Y6; the same on
  the copy now)**: with a box in the first strip (X 2.51 to 5.30 ns), the third strip
  emptied by a delete, or by a move, and the fourth strip's waveform moved onto it: the
  strip reads the X of its sub-window (the box, which the move then stores in every
  strip) and its Y is FITTED to the part of the waveform over that X (0.27 to 0.53 on
  the fixture), with no Y stored and no mark. That is the older rule of
  `wviewer::move_trace_in_graphs` for an empty destination ("gets its Y range
  blanked"). Row `H2279-M12` holds it on both codes.

**Rows, red first on the copy as it stood** (18:14:20, display arm, behind a guard wait
of 360 s; `p2/rp/y6_red_display.log`): 13 FAILED, 64 passed. Red: `A8`, `A9`, `M1` to
`M10`, `M13`. Green there, the controls: `M11` (a strip that still holds a waveform
after a move keeps its window, issue 2221), `M12` (above). How each was red:

| row | on the copy as it stood | now |
|---|---|---|
| `A8` (pure) | no strip marked by `wviewer::move_trace_in_graphs` or `wviewer::move_traces_in_graphs` | the strip that lost its last waveform is marked; one that still holds a waveform is not; a split marks none |
| `A9` (source) | one proc writes the mark, `emptied_mark_y` | two: `emptied_mark_y`, `move_trace_in_graphs` |
| `M1`, `M3` (one dropped waveform; `wviewer::add_trace`, Graph > `Add Trace...`; no unit) | no mark while empty; after the plot Y 0 to 1, stored | marked while empty; after the plot X 0 to 10 ns, Y 0 to 5, nothing stored, mark gone |
| `M5`, `M7` (several dropped; the same two plot doors; no unit) | the same | the same |
| `M2`, `M4`, `M6`, `M8` (the same four with a waveform in `dB`, on the AC result) | red BY THE MARK ALONE: a waveform with a unit was fitted already (the older rule, as for the delete before part 2) | marked while empty; the strip reads in `dB`, nothing stored |
| `M9` (`u`) | no mark after the move or after `U` | the move marks; `u`: the waveform back, the strip as it stood (automatic, nothing stored), no mark anywhere; `U`: emptied and marked again |
| `M10` (`u` after the plot) | see below | a Direct Plot fits the strip, 0 to 5; `u`: empty again on 0 to 1, marked; `U`: fitted again |
| `M13` (Shared X) | after `f` two X windows in sight (the emptied strip on the box); after Ctrl-R two (0 to 10u) | one X after every door; the plot then joins with Y 0 to 5 |

`M10` was written first with the command `wviewer::add_trace` as its plot and was red on
the copy as it stood, but for a second cause too: that command takes no step of `u`, so
`u` took the MOVE back. I rewrote it with a Direct Plot (`ase::ui::dp_finish`, which
takes a step) after the cure; in that form it was seen red only on the code before part
2 (18:16:32, `rp/y6_before_part2_display.log`: the strip on 0 to 1, stored, no mark at
any of the three readings), not on the copy as it stood at 18:14.

**The cure** (18:14:31): in `wviewer::move_trace_in_graphs`, right after
`set S [wviewer::strip_emptied $S]`:
`if {![llength [wviewer::dget $S traces {}]]} { set S [dict replace $S yemptied 1] }`.
The rest is what part 2 and this pass built for the mark: `wviewer::add_trace` and
`wviewer::display_raw` ask `wviewer::emptied_fit_y` (Y1's one rule: a typed Y and a box
go too), `wviewer::emptied_shared_x` reads the mark under Shared X (Y2),
`wviewer::emptied_note_tidy` takes it off a strip that holds a waveform,
`wviewer::seen_of` keeps it out of what `u` compares, a saved state keeps it (C5: the
same key; a build before part 2 carries it and draws nothing from it, measured for the
delete in part 2 and not again for a move).

**After the cure**: the suite on the display arm 77 checks, ALL PASS (18:15:57); on the
code before part 2 (the binary of `/home/analog/g14wb`) 55 FAILED, 22 passed (18:16:32).
The probe again on the cured copy (`rp/m9_y6.txt`, 18:21:18): the strip a move emptied
is marked and shows 0 to 1 while empty; the plot: 0 to 5, nothing stored; `u`, `U` as
the rows say; under Shared X one X at every door (the box, the whole run after `f`,
the longer run after Ctrl-R); `Move to Separate Strip` and `Split Strip` mark nothing;
the strip that still holds a waveform keeps the box; a waveform moved onto the emptied
strip reads as before (and the strip THAT move left empty is marked in its turn).

**The rows give the move as the drop gives it.** After the first green run I read the
drop's own lines (`catch {set r [wviewer::move_trace $from $ti $to $token kind2]}` and
the same for `wviewer::move_traces`) and gave rows `M1` to `M8` the word `kind2`, as
the mouse gives it; rows `M9` to `M13` give the command without the word, as a typed
line or an older log does. With the word the command runs `wviewer::units_settle` on
the two strips after the pure move: it passes a strip that holds no waveform, so the
mark stays (read, and held by the rows). The rows in that last form were green at
18:41:29 (the `--logdir` arm, 80 checks) and 18:49:22 (the display arm, 77) and red on the code before part 2 at 18:49:41 (`rp/y6_kind2_before_part2_display.log`: 55 FAILED, 22 passed); they were NOT seen red
in that form on the copy as it stood before the cure (the run of 18:14:20 gave the
commands without the word).

**What must not change, and how it is held.** A strip that still holds a waveform after
a move keeps its rule: `M11`, and the pure `A8` (no mark on it). `u` after the move
gives the strip back as it stood and the mark with it: `M9`. A saved state: the key is
the delete's (rows `E6`, `E7`, `A5`). What a waveform moved ONTO an emptied strip
shows: `M12`, `E4`. Suites that drive a move and are not of this item ran too
(`test_wave_hilight`, `test_wave_split_strip`, beside the family): the table below.

**Papers.** Issue 1945, under Open 5: the answer with its date and the card's two texts
word for word. Issue 2279: Open 4 is ANSWERED and BUILT (the stamp reads `open=3`), its
Limit names the doors, the Limit on a waveform moved onto the strip says what is
measured. Issue 2221, Open 1: one part of it is built (the strip a move leaves empty);
the table of what a move stores reads as it did. The tip
`wv-emptied-strip-fitted-by-the-next-plot`: its question names the drag beside the
delete, its last sentence reads "neither a delete nor a move", its proof gained two
clauses (the statement in `wviewer::move_trace_in_graphs`, and the pure proc marking a
strip). The suite's header and row `A2`'s words were made true. `## Join`: one row and
one point.

### Point 117 (no delete by a computed path): what I found in my own files

The rule came at 17:55, while my chain of suites ran. Before my next start I read every
script and probe I had written, and the suite:

- **My probes** (`p2/m1.tcl` to `m5.tcl`, `p2/rp/m6.tcl` to `m9.tcl`, `q2`, `q4`, `q5`,
  `q7`): each removed its own scratch files by `file delete -force` on a path it had
  built from my folder's name. Every such line now goes through one helper,
  `own_delete`, which refuses an empty path and any path that does not begin with
  `/home/analog/gbs15/R14/H/p2/`. None cleaned a folder whose name came from the
  product.
- **My scripts** (`p2/reh/run.sh`, `p2/reh/mkwa.sh`): each `rm` now stands inside a
  `case` on the written-out prefix of my folder, in the same command; a name that is
  empty or holds `/`, `..` or a space is refused first.
- **The suite** `tests/headless/test_wave_emptied_fit_y_2279.tcl`: its helper
  `replay_lines` deleted the log it had just written, by `[file join $::scratch
  replay_2279.log]` (the suite's own scratch folder, made by `scratch.tcl`). The line is
  out: the file stays for `scratch.tcl`'s own clean-up. The suite holds no delete now.
- **My copy after the event of 17:48** (a reader's probe emptied a builder's copy):
  `/home/analog/g14h` was whole (`git status --short`: 11 lines, my edits and their
  times as I left them); `/home/analog/g14wb`: 0 lines. I restored nothing and had
  nothing to restore.
- **Not mine, not changed, for the driver** (finding RF4): the landed library
  `tests/headless/wave_xy_lib.tcl`, proc `ms_session`, deletes `$d`, built as `[file join
  $::scratch $sub]`, with no check in the command that the path is non-empty and lies
  in the suite's scratch folder. Every suite that sources the library passes it.

### What was run after the last change of code (code 18:14:31, ruling Y6; the suite's text 18:23; the tip's question 18:52:52)

47 suites (the new suite, part 1's three and the seven fences on the three arms; the 34 suites of the family on the display arm; two more suites that drive a move, `test_wave_hilight` and `test_wave_split_strip`, on the display arm and without a display; `-` where an arm was not asked), each through `tests/headless/run_suites.sh` behind the guard, one at a time, on a private Xvfb with openbox at 1920x1080 and my temp folder; the figure is the suite's count of checks, `(n skip)` the `skip:` lines it printed (rows that did not run on that arm). PASS: without a display 13 of 13, display 47 of 47, `--logdir` 11 of 11. Skips itself whole (run_suites.sh's `SKIP`, nothing ran): none. Not PASS at its last run: none.

| suite | without a display | display | `--logdir` |
|---|---|---|---|
| `test_wave_emptied_fit_y_2279` | 9 (2 skip) | 77 (1 skip) [run 2] | 80 |
| `test_wave_emptied_undo_plot_2270` | 8 (2 skip) | 38 (1 skip) | 43 |
| `test_wave_emptied_zoom_door_2271` | 5 (1 skip) | 40 | 40 |
| `test_form_stays_above_2272` | 9 (2 skip) | 47 (4 skip) | 51 |
| `test_wave_delete_keeps_windows_2221` | - | 76 (1 skip) | - |
| `test_wave_clear_all_undo_2222` | - | 29 (1 skip) | - |
| `test_wave_keep_selected_2161` | - | 84 (1 skip) | - |
| `test_wave_axes_form_strip_2142` | - | 64 (1 skip) | - |
| `test_wave_zoom_other_scale_2141` | - | 72 (1 skip) | - |
| `test_wave_wheel_two_scales_2187` | - | 165 (1 skip) | - |
| `test_wave_empty_strip_and_undo_1945` | - | 70 | - |
| `test_wave_axis_undo_and_follow_1971` | - | 68 | - |
| `test_wave_log_strip_own_x_2073` | - | 14 | - |
| `test_wave_y_zoom_at_follow_2084` | - | 18 | - |
| `test_wave_undo_view_1781` | - | 50 | - |
| `test_wave_undo_row_rule_2086` | - | 51 | - |
| `test_wave_fit_zoom_undo_1922` | - | 161 (1 skip) | - |
| `test_wave_follow_at_reload_1987` | - | 36 | - |
| `test_wave_add_graph_undo` | - | 32 | - |
| `test_wave_expr_reattach_1734` | - | 76 | - |
| `test_ase_plot_difference_1727` | - | 209 (1 skip) | - |
| `test_wave_subwindows` | - | 610 | - |
| `test_wave_tabs` | - | 174 | - |
| `test_wave_empty_strips` | - | 98 | - |
| `test_wave_modes` | - | 489 | - |
| `test_wave_trace_menu` | - | 407 | - |
| `test_wave_pan_line_axes_form_2207` | - | 39 (1 skip) | - |
| `test_wave_made_strip_x_2027` | - | 22 | - |
| `test_wave_overlay_latest_1780` | - | 801 | - |
| `test_wave_split_keeps_axis_kind_1942` | - | 79 | - |
| `test_ase_replace_keeps_1765` | - | 274 | - |
| `test_wave_viewer` | - | 535 | - |
| `test_calc_plot` | - | 133 | - |
| `test_calc_wave_dest` | - | 125 | - |
| `test_wave_sigbrowser` | - | 373 | - |
| `test_wave_undo_follows_view_2085` | - | 33 | - |
| `test_wave_typed_x_kept_2083` | - | 27 | - |
| `test_wave_sharedx_user_strip_2082` | - | 34 | - |
| `test_wave_hilight` | 139 | 196 | - |
| `test_wave_split_strip` | 80 | 223 | - |
| `test_wave_grid` | 525 | 782 | 782 |
| `test_issue_stamp` | 102 | 102 | 102 |
| `test_home_isolation` | 123 | 123 | 123 |
| `test_startup_quiz` | 746 [run 2] | 831 [run 2] | 831 [run 2] |
| `test_ase_saved_results_1705` | 85 | 98 | 98 |
| `test_registered_banner_1626` | 10 | 10 | 10 |
| `test_no_untitled_litter` | 28 (2 skip) | 29 (1 skip) | 29 (1 skip) |

The chain ran from 18:21 to 18:48:54 on the code as it stands now. The new suite's
display run in the table is its second (18:49:22), on its last text; its first
(18:21:42, 77 checks, ALL PASS) gave rows `M1` to `M8` the move without the word
`kind2`. A chain of the same suites less the two that drive a move ran before ruling
Y6 (17:38 to 18:01:17, `p2/logs/fam_pre6_r*.txt`): all PASS but `test_startup_quiz` on
the display arm (finding RF5). No suite ended at its timeout in either chain.
`test_startup_quiz` ran once more on the three arms (18:53:34, 18:53:48, 18:54:32) after
the tip's question was reworded at 18:52:52 ("a plot" where it said "the next run"):
the table holds those runs.

After the chain: `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`
(18:51); `tclsh /home/analog/gbs15/R14/check_lists.tcl /home/analog/g14h`: hcases 532
entries, dcases 512, no duplicate, no stray entry, the bank complete with 549
questions; `info complete` of the four Tcl files I changed: 1.

### Choices I made that the rulings do not spell out (each a DECIDE line of the hand-back)

- **R1. Y2 is asked only for a strip with the delete's mark.** Ruled: "a strip a delete
  emptied". A strip Graph > `Add Graph` made and never filled still reads X 0 to 10u
  under Shared X while the first strip is automatic (row `S13`), as before. The other
  option: every strip with no waveform. Undo: the `dict exists $G yemptied` test of
  `wviewer::emptied_shared_x`.
- **R2. "The X the other strips read" is the X on the rect of the FIRST strip of the
  sub-window that holds a waveform**, after the fit. Under Shared X the strips that hold
  a waveform read one X in every state I drove; where they could differ (results of
  different length in one sub-window, not driven) it is the first one's.
- **R3. `f` under Shared X blanks an X the emptied strip stored** (the reader's "stores
  nothing"), in Fit's target sub-window. So after a pan and `f` the emptied strip is no
  longer the only strip that stores an X, and the results bar then holds the strips on
  the X of the delete as issue 2221's Limit says (`SB12`, `P2`: stored in the first and
  the emptied strip). The other option: leave what it stored (it would not be drawn
  under Shared X either way, and would come back when Shared X is unticked).
- **R4. Ticking Shared X is such a door** (row `S15`): the emptied strip joins the
  others at the tick; unticked again it stays on the X it read with them. (CORRECTED in
  the last pass, after the closing read: the first half holds for an emptied strip that
  is NOT the first of its sub-window; with it first, the strips that hold a waveform go
  to its old box at the tick, on both codes, older (F2). The second half was untrue
  after a pan and `f` (F1, made by R3) until the last pass built it: `## Last pass`.) Before, the
  tick left it apart, and it was a third road to 0 to 10u (`m6_before.txt`, `R1`).
- **R5. Rects only.** The cure writes neither the model nor the carried view, so the
  results bar where the emptied strip stores no X stays as issue 2221's Limit, and
  `H2271-D1` did not turn. The other option, to drop the carried X of the emptied strip
  under Shared X, would make that door show the result whole and turn the Limit, which
  the ruling says stays.
- **R6. Y1 takes the typed word (`ytyped`) off with the range.** Left in, a `dB` plot
  had fitted the strip and kept the word (rows `T2`, `T4`, `T6`, `T8` were red by it).
- **R7. A second tip of the day** for Shared X (CLAUDE.md: a user-facing feature ships
  with one). Undo: take the question out.
- **R8. The rule of issue 2082 is mirrored** (a first strip whose X kind the user set
  hands its window to no strip whose kind the user did not set): read, not driven.
- **R9 (Y6). The move writes the mark of the Y and not the note of the X** (`xemptied`,
  part 1's "the X of the delete"). The card and the ruling name the Y; under Shared X
  the mark alone gives the strip the X of its sub-window (Y2). With Shared X off a
  strip a move emptied keeps the X the move stored in it, as before, and part 1's doors
  for the X of an emptied strip (the plot after `u`, the zoom door) are not asked for
  it. The other option: the move writes the note of the X too.
- **R10 (Y6). The statement stands in the pure proc every move passes**, not in the two
  commands: a road added later that moves a strip's last waveform through
  `wviewer::move_trace_in_graphs` is marked without a second edit, and the split and
  `Move to Separate Strip` would be too if they ever took a last waveform. The other
  option: one statement in each of `wviewer::move_trace` and `wviewer::move_traces`.
- **R11 (Y6). The tip's question was widened** ("or drag it onto another strip") in
  place of a third question. Undo: the three sentences and two proof clauses.
- **R12 (Y6). Issue 2279's stamp reads `open=3`**: Open 4 is answered by the user and
  built. Open 1 and Open 2 stay counted (built under the driver's rulings, for the page).
- **R13 (Y6). No look step for the move.** The card stays on the delete (ruling Y3); a
  drag by the mouse was not driven off screen, so I wrote no step I had not typed.

### Gaps I know of (the repair pass)

- Not driven under Shared X: two sub-windows (the proc walks `wviewer::sw_runs`, and
  Fit keeps to its target sub-window by `only`); a strip with Log X beside linear ones
  (`wviewer::x_unit`); the case of R8; a second tab; a second ASE-L window.
- The `S` rows were not seen red on my copy before the cure (above).
- The 33 family suites ran on the display arm only, as ruled.
- `test_wave_markers` (in neither list, known to time out, issue 1488) was not run.
- The older look card's step 6 with its Ctrl-R was not typed again (the reader's F4).
- F7 and F9 are not built (Y5). What a waveform MOVED ONTO an emptied strip shows is
  measured and not changed (Y6).
- Y6, not driven: the mouse's own drag (the rows give the two commands the drop gives);
  a move that empties the LAST strip of a sub-window into another sub-window (read: the
  strip stays and is marked); a move given again from a log (the delete's replay row
  `H2279-L2` is the model; the move's line is the command the rows give).

### Findings (the repair pass)

### RF1 (older, cured by Y2 as a consequence): with the emptied strip the FIRST of its sub-window, a pan after `f` stored a stale window in it and the results bar took the others onto it

`p2/rp/m6_before.txt`, `F1`: Shared X on, the first strip emptied, a box in the second,
`f` (the emptied first strip stays on the box), the key Right (the first strip now
STORES the box, panned), `f`, the results bar: all four strips on 2.65 to 5.44 ns of a
10 ns run. On the copy now: the whole run (row `H2279-S12`).

### RF2 (older, cured by Y2): ticking Shared X was a third road to X 0 to 10u

`m6_before.txt`, `R1`: Shared X off, the third strip emptied, the results bar (the door
stores the strip's X in it), Shared X ticked: the emptied strip on 0 to 10u at once.

### RF3 (LOW, a note for whoever edits a suite): a Tcl error at the top level of a suite reads as NORESULT with no line

A stray `}` left by my own edit ended the suite with "invalid command name" under
`--pipe`, exit 0: `run_suites.sh` printed `NORESULT ... binary never reported` and
nothing else. Running the suite's file as a probe (`gated_xschem.sh --script`) showed the
error and its line. `info complete` had answered 1.

### RF4 (for the driver, point 117): the landed test library deletes by a computed path with no check

`tests/headless/wave_xy_lib.tcl`, proc `ms_session`: `set d [file join $::scratch $sub]`,
then `file delete -force $d`. `$::scratch` is the suite's scratch folder made by
`scratch.tcl`, and the callers give a literal `sub`, so today the path lies there; the
command itself does not check that it is non-empty and under that folder, which is
what point 117 asks. The library is landed and not mine; I did not change it.

### RF5 (my own, repaired in this pass): the tip's sentence went over the bank's budget

After Y1's sentence the `why` of `wv-emptied-strip-fitted-by-the-next-plot` was 458
characters; row `A9` of `test_startup_quiz` holds 420, and the chain before ruling Y6
had `test_startup_quiz` red on the display arm for it (17:51:25: 1 FAILED, 830 passed).
I cut the sentence at about 17:54; the run with `--logdir` at 17:57:58 read the cut text
and passed (831 checks); the run without a display passed at 17:54:00 (746 checks) and I
cannot say which text it read. The sentence now measures 383 of 420 and the question 224 of
240; the last runs are in the table.

### RF6 (older, a note for the page): at 1366x768 a strip's plot box is about 20 pixels high

With seven strips in the Waveforms window as it comes up on that screen, the plot box
of a strip measures 20 pixels in height (the road's reading: `108 38 644 58`). The
card's step 6 says "click an empty place of a plot": on the strip of `Icc` my road
found none within 6 pixels of a waveform at nine places; on `TEMPERAT` (a constant, on
the lower edge of its box) the upper part is free. `u` typed with the keyboard in the
ASE-L window took the viewer's step all the same in the first try
(`p2/rp/roadH_first_try_1366.txt`).

### What the driver must decide (the repair pass)

- R1 (a never-filled strip under Shared X), R3 (`f` blanks the emptied strip's stored
  X), R4 (the tick of Shared X) are the three a designer can notice.
- Whether `H2271-D1` staying as it was is what the ruling meant (R5).
- The page: the new look card and the older card's corrected texts (`p2/H2_look.md`).
- Y6: R9 (the note of the X at a move) is the one a designer can notice, with Shared X
  off; R13 (no look step for the move).
- RF4: whether the landed library's delete gets the check of point 117, and by whom.

### About my own runs (the repair pass)

- Start of the pass: 17:21:59 MST, 13 December 2026 (`date`). These lines written at 18:54:53 MST, 13 December 2026. My own work as I
  count it: about 74 minutes of the 135 (17:21:59 to 18:54:53 by the clock, less the 18 minutes the guard held my starts).
- The guard `ok_to_run.sh` stood before every start (`p2/pr.sh`, `p2/rs.sh`, `p2/fam.sh`, `p2/reh/run.sh`); it
  held my starts 1080 s in all this pass.
- ONE process tree at a time; no `make` (no C changed). No `kill`, `pkill` or `killall`. Suites of mine that ended
  at their `timeout`: 0. Background starts, each after the one before had ended: the chain of suites
  before ruling Y6; the suite's red run for Y6 (the harness moved it to the background while the guard held it);
  the probe `m8` and the look road; the probe `m9` and the last chain; the look road once more. I waited
  for each with `timeout <n> tail --pid=<its pid> -f /dev/null`, no `sleep`. No tool call was refused in
  this pass.
- Nothing started on the user's screen: every start had `env -u DISPLAY AUDIT_DISPLAY=private` and
  `TMPDIR=/home/analog/t14/h`. No schematic of the tree was saved; the look road ran in the scratch workarea
  `p2/reh/waA` with a copy of the user's settings, 2 threads.
- The second reader's folder `/home/analog/gbs15/R14/Hv/r2/` was read only: its probes `q2`, `q4`, `q5`, `q7`
  were copied to `p2/rp/` with the output folder changed, and run from there.
- `/tmp/Xschem.log*`: not written, moved or deleted by me. The newest is `/tmp/Xschem.log.3`, 13 December 18:00:07:
  by its header a start of another xschem of the user's own at that time, in another folder, not a start of
  mine (mine carry `TMPDIR=/home/analog/t14/h`; the session logs my look roads wrote went there). Before it
  the newest was `/tmp/Xschem.log.2` of 13:31:45, as at my first start of the day.
- Autosave files (`*~.sch`, `*~.sym`): 0 in `/home/analog/g14h`, 0 in `/home/analog/g14wb`
  (`git status --short | wc -l` there: 0).
- My temp folder `/home/analog/t14/h`: 0 entries now (the three session logs the look roads wrote there
  were removed, each by its full path written out).
- No commit, no `git add`. No number minted. `doc/claude/issues/NUMBERING.md` not touched.
  `git status --short | wc -l` of the copy: 11.
- Left in `/home/analog/gbs15/R14/H/p2/` by this pass: `rp/` (the probes `q2`, `q5`, `q7`, `m6`, `m7`, `m8` with
  their outputs before and after the cure, `m9` with `m9_y5.txt` (before ruling Y6) and `m9_y6.txt`
  (after), `y1_red_display.log`, `y6_red_display.log`, `y6_before_part2_display.log`, `y6_apply.py`,
  `roadH_first_try_1366.txt`, the scripts that made this section), `chain_y6.sh`, `logs/fam_r*.txt`
  (the last runs), `logs/fam_pre6_r*.txt` (the chain before ruling Y6) and one log a suite and arm,
  `reh/sc/roadH.tcl` with its log, `H2_look.md`, `receipt_rp.md`.

### Files (`git status --short` of the copy)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/1945-waveform-viewer-a-trace-onto-an-empty-strip-an-emptied-strip-and-two-older-defects-of-undo.md
 M doc/claude/issues/2221-waveform-viewer-a-delete-leaves-the-windows-of-the-strips-that-stay.md
 M doc/claude/issues/2271-waveform-viewer-a-zoom-on-an-emptied-strip-is-dropped-at-another-result-and-in-a-saved-state.md
 M doc/claude/left_1915_batch/receipts/R14-H-fix.md
 M src/startup_quiz_bank.tcl
 M src/wave_viewer.tcl
 M tests/headless/test_wave_delete_keeps_windows_2221.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2279-waveform-viewer-a-strip-a-delete-emptied-is-fitted-in-y-by-the-plot-that-fills-it.md
?? tests/headless/test_wave_emptied_fit_y_2279.tcl
```

## Last pass (part 2)

The driver's rulings L1 to L7 (`/home/analog/gbs15/R14/rulings14_H7.md`, the driver's, not
the user's) on the closing read of part 2's repair pass
(`/home/analog/gbs15/driver/verify14_H7.md`, findings F1 to F6; its probes in
`/home/analog/gbs15/R14/Hv/c2/`, read only; what I needed of them is copied to
`/home/analog/gbs15/R14/H/p2/lp/` with the folder changed). Builder's receipt. Copy
`/home/analog/g14h`, nothing committed. Start 19:49:28 MST, 13 December 2026 (`date`).

**Verdict: done.** L1 repaired at one place, the untick, in 16 lines of product code
beside comments (the new proc is 14 with its head and its closing brace;
`wviewer::sharedx_toggle` gained 2): at the ruling's "about 15", said here so that the
driver can weigh it.
L6 repaired. L5: rows and comments. L2 and L3 not built, as ruled: Limits. L4 and L7:
papers and the card, the move's steps typed once more with a real drag.

### What is built, by proc

| proc or file | what |
|---|---|
| `wviewer::emptied_untick_x` (NEW, `src/wave_viewer.tcl`) | L1: for each strip with the mark and no waveform, the X its rect shows is stored in the strip (`x1`, `x2`), through `wviewer::set_graphs`; answers how many strips it wrote |
| `wviewer::sharedx_toggle` | L1: its last statement is split (`set kept ...`, then `wviewer::regenerate $token $kept`) and between the two stands `if {$was && !$now} { catch {wviewer::emptied_untick_x $token} }` |
| `ms_session_dir` (NEW, `tests/headless/wave_xy_lib.tcl`) and `ms_session` | L6: `ms_session` takes its folder from `ms_session_dir`, which answers an error beginning `ms_session: refused` when `::scratch` is unset or empty, when `sub` is empty or the folder is not inside the scratch folder (an absolute name, a name with `..`), or when it exists and is no folder |

Not changed: `wviewer::fit`, `wviewer::regenerate`, `wviewer::emptied_shared_x`,
`wviewer::emptied_fit_y`, `wviewer::move_trace_in_graphs`, `wviewer::sharedx_keep`,
`wviewer::empty_keeps_x`, `wviewer::shared_graphs`. No C.

Other files: `tests/headless/test_wave_emptied_fit_y_2279.tcl` (rows `A10`, `U1` to `U7`
new; comments that name `T9` to `T12` and `K2` controls; its header), `src/startup_quiz_bank.tcl`
(one sentence of the tip), issue 2279 (three Limits new or turned, two sentences, one
table row split in two and one added, "How it is checked"), this receipt (`### Cards
(part 2)` turned, `## Join`: three rows and one point, R4 and one table row of `## Repair
pass (part 2)` corrected in place), `p2/H2_look.md` (steps 6 and 6a to 6c).

### L1: at the untick of Shared X the emptied strip keeps the X it read with the others

**The cause, read.** After a pan every strip stores the panned X. `f` under Shared X
then blanks what the emptied strip stored (choice R3 of the repair pass) and
`wviewer::drawn_refresh` records its rect as drawn, so the next rebuild carries nothing
for it. Under Shared X `wviewer::emptied_shared_x` writes its rect at every rebuild.
With Shared X off nobody does: the strip has no stored X, nothing carried and no
waveform to be fitted to, and comes up on the window of an empty strip.

**The place.** The ruling names two; I took the untick. `wviewer::sharedx_toggle`, when
the tick goes from on to off, stores in each strip with the mark and no waveform the X
its rect shows. The other place, `wviewer::fit` storing the X it gave the strip in
place of blanking it, would turn the "stores no X" of rows `S2` and `S3`, and it does
not give the ruled outcome after a later door: `f`, then Ctrl-R on a longer run (the
strip reads 0 to 20 ns off its rect while it stores 0 to 10 ns), then the untick, would
put the strip on 0 to 10 ns beside strips on 0 to 20 ns. At the untick the X the strip
reads the moment before is on its rect, whatever door put it there.

**After `kept`.** The write stands after `wviewer::sharedx_keep` and
`wviewer::empty_keeps_x` have decided what each strip carries. `wviewer::sharedx_keep`
compares each strip's stored X with the FIRST strip's; judged after the write, an
emptied first strip that now stores an X would make the strips that hold a waveform
lose the window they show. Rows `U3` (the first strip emptied) and `U6` hold it.

**Rows, RED FIRST on the copy as it stood** (19:55:00, display arm,
`p2/lp/l1_red_display.log`): 7 FAILED, 79 passed.

| row | on the copy as it stood | with the cure |
|---|---|---|
| `U1` (the middle strip emptied by a delete), `U2` (by a MOVE, as a drop gives it), `U3` (the FIRST strip), `U4` (the LAST) | after the untick two X in sight, 0 to 1e-05 beside 0 to 1e-08; after the key Right the strip reads 5e-07 to 1.05e-05; after the plot the curve is in none of the columns probed and the top of Y is not above 1 | one X after the untick, the whole run; after the key Right 0.5 to 10.5 ns; the curve in more than half of the columns of the plot box, Y fitted, nothing stored |
| `U5` (it stays there) | 0 to 1e-05 after the untick, after `f`, after the results bar and after Save State, close, open | 0 to 1e-08 at each; the mark is still on the strip after the load |
| `A10` (L6) | each of the three states: an error, but not the refusal: the proc REACHED `file delete` | each: the refusal, no delete, no mkdir, no rename reached |
| `U7` (a control) | red by MY literal, not by the code: I had guessed the never-filled strip would stay on the panned window at the untick; it reads 5e-07 to 1.05e-05. Pinned to what was measured | green; see below |

Green in that run, the controls: `U6` (the untick with a box in place of the first pan;
with no `f`; with `f` then `u`; with no strip emptied).

After the cure in `src/wave_viewer.tcl` (19:55:46): 1 FAILED, 85 passed (`A10`, waiting
for L6), at 19:56:13. After the guard (19:56:25): 86 checks, ALL PASS, at 19:56:55.

**A strip that never held a waveform** (Graph > `Add Graph`, no mark; row `U7`): under
Shared X it reads the panned window with the others and `f` leaves it there (choice R1);
at the untick it gets back the window it stores, the window of an empty strip panned by
the same key, 0.5u to 10.5u. Measured on the copy before the cure (the run of 19:55:00)
and after it: the same. On the code before the item (the binary of `/home/analog/g14wb`, 20:17:09, `p2/lp/suite_before_item_display.log`): row `U7` is green there too, so the strip reads the same three windows on the three codes.

**The reader's probes on the copy as it stands** (copied to `p2/lp/`, the folder
changed; outputs `p2/lp/pz_l1.txt`, `p2/lp/pb0_l1.txt`, `pb2_l1.txt`, `pb3_l1.txt`):

- **`pz` (the untick; 20:15:39), every scenario of the reader, no error line.** `Z1` to
  `Z4` (a delete and a move; the emptied strip in the middle, first, last): at the untick
  the emptied strip stays on 0 to 10 ns and stores it; after the key Right and the plot
  87 of 89 columns of its plot box hold the curve and Y reads 0.25 to 5 (the reader on
  the copy before the cure: 0 of 89, Y 0 to 0.01; with the repair pass taken out: 82 of
  89). `Z5` (a plot at once after the untick): 89 of 89. `Z6`: the strip stays on 0 to
  10 ns at `f` and at the results bar, and after Save State, close and load (the reader:
  0 to 10u at each); a box in another strip then takes it along and `f` leaves it on the
  box, as with Shared X off before. `Z7`, `Z8` (the controls): as the reader has them.
- **`pb` (the doors under Shared X; the emptied strip first, in the middle, last;
  20:15:59 to 20:16:45), 209 lines each: NO line differs** from the reader's
  `pb0_after.txt`, `pb2_after.txt`, `pb3_after.txt` (the copy before the last pass), the
  tag in the first line aside. So the 14 lines the repair pass cured read as they did,
  and so do the roads of that probe that untick and tick again (`shoff shon`,
  `box shoff f shon`, `shoff f shon`: the sequence of F2 among them, unchanged).
- Rows `H2279-S2`, `S3`, `S4` and the Y of the delete (`E1`, `K1`, `U5`'s mark) are
  green in the runs below.

**What the cure changes beside the road of F1** (a DECIDE line): an emptied strip that
STORED another X than it showed under Shared X (it alone storing an X: the state of
rows `S7` and `S8`) was given its own stored window back at the untick; now it keeps
the X it read with the others, as ruled ("reads the X it read with the others the
moment before").

### L6: the test library's delete is guarded

`ms_session_dir` (above). Row `H2279-A10`, on both arms, calls `ms_session` itself in
three refused states, each with a name that exists nowhere (`hf2279_no_such_<pid>`):
`::scratch` empty; an absolute name; a name that climbs out by `..`. While the row runs,
`file delete`, `file mkdir` and `file rename` are answered by an error that says the
proc REACHED them, so a guard that fails removes and makes nothing, and the row's red
names the call it reached (the red above). The row puts `::scratch` and `file` back and
checks that the three names do not exist. An empty `sub` and `.` are refused too (they
name the scratch folder itself); the row does not call them, because that folder
exists. The suites that source the library ran after the change: the table below.

### L5: the rows

- The rows of L1: above.
- `T9` to `T12` (a box drawn in the empty strip) and `K2` are named CONTROLS in the
  suite's comments, with what each guards. `T9` to `T12` were green on the copy before
  ruling Y1 was built (the plot onto a marked strip gave a box up already); their one
  red is on the code before the item. `K2` is green on the code before the item too
  (`f` fits a strip whatever it stored); it guards that the plot's fit and the keys
  after it store nothing. I showed none of the five red by a fault made from the
  test's side.
- No row for L2 and L3, as ruled.

### L2, L3, L4, L7: the papers and the card

- **L2 (not built).** Issue 2279 has a Limit for the tick with the emptied strip FIRST
  and apart (the sequence, what the strips do, `f` brings the whole run back, older).
  The table row of Open 1 and, in `## Repair pass (part 2)`, the table row and R4 say
  "not the first strip".
- **L3 (not built).** Issue 2279's Limit says what the closing reader measured with the
  first strip on a Log X the user ticked: the emptied linear strip is skipped at `f` and
  at Ctrl-R and stays on its box.
- **L4.** "A strip that neither a delete nor a move emptied keeps a range you typed" now
  says the true thing in issue 2279 and in the tip: under a plot without a unit it
  does; a waveform in `dB` or `deg` fits a strip that never held one (both codes, the
  older unit rule). The three sentences F1 made untrue: R4 is corrected in place and
  true again for the untick; issue 2279's Limit on the untick is true again and says
  what the last pass built; "It never comes up on 0 to 10u" is true again. `### Cards
  (part 2)`: the row that said "NOT built" is turned, and three rows are added: Shared X
  (Y2 and L1, delegated: asked, chosen, the other options, how to undo), the one rule
  (Y1, delegated), the move (the user's own answer of 13 December, K1).
- **L7.** `p2/H2_look.md`: steps 6a to 6c are the closing reader's step for the move,
  word for word; step 6 names the upper half of the first strip or the last strip.
  Typed once more as written at 1366x768 by the reader's own road with its real pointer
  (XTEST on the private display), copied to `p2/reh/sc/roadL.tcl` and
  `p2/lp/xmouse.py`:

| step | read off the road (`p2/reh/logs/roadL_after_1366.txt`, 20:18:07; REAL click, key and drag by XTEST) |
|---|---|
| 3 | a real click on the waveform of `TEMPERAT` and the real Delete key: the first strip empty, Y 27 to 28, marked |
| 5 | after the run at 50 degrees: `TEMPERAT` back, Y 50 to 51; its plot box 536 by 20 pixels, the upper 10 of 19 rows free of the waveform; the second strip has no free row, the last strip is all free |
| 6 | a real click at 376,42 (the upper half of the first strip), `u`: the first strip empty, Y 0 to 2; Shift-`u`: Y 50 to 51 |
| 6a | a real drag from 376,135 (the waveform of `Icc`) to 376,227 (the third strip): the second strip empty, Y -5.7e-19 to 0.00015 as it showed, marked; the third strip holds two waveforms |
| 6b | Graph > `Add Trace...`: the strip field reads `1`; `TEMPERAT` typed, `OK`: the second strip holds `TEMPERAT` and reads Y 50 to 51, nothing stored, the mark gone |
| 6c | a real click at 376,42, `u`: `Icc` back in the second strip on Y -5.7e-19 to 0.00015, the third strip one waveform; Shift-`u`: the move and the plot back, the second strip on Y 50 to 51 |
| leaving | exit 0, no probe error, no autosave or untitled file in the workarea, the tree's status as before |

At 1366x768, the user's start line in the scratch workarea, a copy of the user's
settings, openbox, on the copy as it stands after the last pass. The reader's sentence
"Before: it keeps Y -5.7e-19 to 0.00015 and the curve is out of sight" is the reader's
measurement on the code before the item; I did not type the road on that code again.

### What was run after the last change (code 19:55:46, the test library 19:56:25, the tip and the suite's comments by 19:59; the chain 19:59 to 20:15:27)

45 suites: the item's suite, suites 2221, 2270, 2271 and `test_startup_quiz` on the three arms; the three fences `test_issue_stamp`, `test_home_isolation`, `test_registered_banner_1626` without a display; the family on the display arm (every suite that sources `tests/headless/wave_xy_lib.tcl` is among them; `-` where an arm was not asked), each through `tests/headless/run_suites.sh` behind the guard, one at a time, on a private Xvfb with openbox at 1920x1080 and my temp folder; the figure is the suite's count of checks, `(n skip)` the `skip:` lines it printed (rows that did not run on that arm). PASS: without a display 8 of 8, display 42 of 42, `--logdir` 5 of 5. Skips itself whole (run_suites.sh's `SKIP`, nothing ran): none. Not PASS at its last run: none.

| suite | without a display | display | `--logdir` |
|---|---|---|---|
| `test_wave_emptied_fit_y_2279` | 10 (2 skip) | 86 (1 skip) | 89 |
| `test_wave_delete_keeps_windows_2221` | 4 (2 skip) | 76 (1 skip) | 78 |
| `test_wave_emptied_undo_plot_2270` | 8 (2 skip) | 38 (1 skip) | 43 |
| `test_wave_emptied_zoom_door_2271` | 5 (1 skip) | 40 | 40 |
| `test_startup_quiz` | 746 | 831 | 831 |
| `test_wave_clear_all_undo_2222` | - | 29 (1 skip) | - |
| `test_wave_keep_selected_2161` | - | 84 (1 skip) | - |
| `test_wave_axes_form_strip_2142` | - | 64 (1 skip) | - |
| `test_wave_zoom_other_scale_2141` | - | 72 (1 skip) | - |
| `test_wave_wheel_two_scales_2187` | - | 165 (1 skip) | - |
| `test_wave_empty_strip_and_undo_1945` | - | 70 | - |
| `test_wave_axis_undo_and_follow_1971` | - | 68 | - |
| `test_wave_log_strip_own_x_2073` | - | 14 | - |
| `test_wave_y_zoom_at_follow_2084` | - | 18 | - |
| `test_wave_undo_view_1781` | - | 50 | - |
| `test_wave_undo_row_rule_2086` | - | 51 | - |
| `test_wave_fit_zoom_undo_1922` | - | 161 (1 skip) | - |
| `test_wave_follow_at_reload_1987` | - | 36 | - |
| `test_wave_add_graph_undo` | - | 32 | - |
| `test_wave_expr_reattach_1734` | - | 76 | - |
| `test_ase_plot_difference_1727` | - | 209 (1 skip) | - |
| `test_wave_subwindows` | - | 610 | - |
| `test_wave_tabs` | - | 174 | - |
| `test_wave_empty_strips` | - | 98 | - |
| `test_wave_modes` | - | 489 | - |
| `test_wave_trace_menu` | - | 407 | - |
| `test_wave_pan_line_axes_form_2207` | - | 39 (1 skip) | - |
| `test_wave_made_strip_x_2027` | - | 22 | - |
| `test_wave_overlay_latest_1780` | - | 801 | - |
| `test_wave_split_keeps_axis_kind_1942` | - | 79 | - |
| `test_ase_replace_keeps_1765` | - | 274 | - |
| `test_wave_viewer` | - | 535 | - |
| `test_calc_plot` | - | 133 | - |
| `test_calc_wave_dest` | - | 125 | - |
| `test_wave_sigbrowser` | - | 373 | - |
| `test_wave_undo_follows_view_2085` | - | 33 | - |
| `test_wave_typed_x_kept_2083` | - | 27 | - |
| `test_wave_sharedx_user_strip_2082` | - | 34 | - |
| `test_form_stays_above_2272` | - | 47 (4 skip) | - |
| `test_wave_hilight` | - | 196 | - |
| `test_wave_split_strip` | - | 223 | - |
| `test_results_select_is_logged_2120` | - | 8 (1 skip) | - |
| `test_issue_stamp` | 102 | - | - |
| `test_home_isolation` | 123 | - | - |
| `test_registered_banner_1626` | 10 | - | - |

No suite ended at its timeout. After the chain: `tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`; `tclsh /home/analog/gbs15/R14/check_lists.tcl
/home/analog/g14h`: hcases 532 entries, dcases 512, no duplicate, no stray entry, the
bank complete with 549 questions; `info complete` of the five Tcl files I changed: 1
(20:18). The item's suite on the code before the item (the binary of
`/home/analog/g14wb`, display arm, 20:17:09): 61 FAILED, 25 passed; of the last pass's
rows `U1` to `U6` and `A10`'s neighbours `A1` to `A9` are red there, `U7` and `A10`
green (`A10` tests the library of my copy, which that binary sources too).

### Choices the rulings do not spell out (each a DECIDE line of the hand-back)

- **LD1. The place of L1 is the untick**, not `wviewer::fit` (the reasons above). The
  other option: `wviewer::fit` stores the X it gave the strip.
- **LD2. The untick stores the X the strip SHOWS in every emptied strip**, also one
  that stored another X (what the cure changes beside F1, above). The other option:
  only a strip that stores no X.
- **LD3. The cure writes the model** (`x1`, `x2` of the strip), so that the X holds at
  the results bar and in a saved state, as ruled. A carried view alone would not
  outlast the next rebuild.
- **LD4. `ms_session_dir` also refuses an empty `sub`, `.`, and a target that exists and
  is no folder.** The ruling names `::scratch` empty and "not a folder inside it".
- **LD5. `T9` to `T12` and `K2` are named controls**; none was shown red from the
  test's side (the ruling allows either).
- **LD6. Row `A10` stops `file delete`, `file mkdir` and `file rename` while it runs**
  (a wrapper around `file`, put back after), beyond "a name that exists nowhere": on
  the unguarded library the call would otherwise have gone on to make the folder.
- **LD7. The section is named `## Last pass (part 2)`**: the receipt already holds part
  1's `## The last pass`.

### Gaps I know of (the last pass)

- The untick was driven by `wviewer::sharedx_toggle` with the variable set
  (`ms_shared`), not by a real click on the menu entry.
- Not driven at the untick: two sub-windows; a strip on Log X; a second tab.
- `ms_session_dir` refusing a target that is a file: read, no row (the row calls only
  names that exist nowhere).
- F2 and F3 are not built (L2, L3). The mouse's own drag is driven in the look road,
  not in a suite row.
- `test_wave_markers` (in neither list, issue 1488) was not run.

### About my own runs (the last pass)

- Start of the pass: 19:49:28 MST, 13 December 2026 (`date`). These lines written at 20:19:06 MST, 13 December 2026. My own work as I
  count it: about 27 minutes of the 60 (19:49:28 to 20:19:06 by the clock, less the 2 minutes the guard held my starts).
- The guard `ok_to_run.sh` stood before every start (`p2/pr.sh`, `p2/rs.sh`, `p2/fam.sh`, `p2/reh/run.sh`); it
  held my starts 120 s in all this pass.
- ONE process tree at a time; no `make` (no C changed). No `kill`, `pkill` or `killall`. Suites of mine that ended
  at their `timeout`: 0. Two background starts, the second after the first had ended: the chain of suites;
  then the reader's probes, my suite on the code before the item and the look road. I waited for each with
  `timeout <n> tail --pid=<its pid> -f /dev/null`, no `sleep`. No tool call was refused in this pass.
- Nothing started on the user's screen: every start had `env -u DISPLAY AUDIT_DISPLAY=private` and
  `TMPDIR=/home/analog/t14/h`. The look road's real pointer (`p2/lp/xmouse.py`, the reader's) refuses any display
  that is not a private one numbered 100 or more. No schematic of the tree was saved; the road ran in the scratch
  workarea `p2/reh/waA` with a copy of the user's settings.
- The closing reader's folder `/home/analog/gbs15/R14/Hv/c2/` was read only: `lib.tcl`, `pz.tcl`, `pb.tcl`,
  `cmp.py`, `xmouse.py` and `reh/sc/roadC.tcl` were copied to `p2/lp/` and `p2/reh/sc/roadL.tcl` with the
  folder changed, and run from there.
- COMMON point 117: no probe, row or script of this pass deletes or renames by a path it computed. The reader's
  probes make each scratch folder new under `p2/lp/work/` and leave it; row `A10` stops every delete while it
  runs; the session log the look road wrote into my temp folder was removed by its full path written out.
- `/tmp/Xschem.log*`: not written, moved or deleted by me. The newest is `/tmp/Xschem.log.3`, 13 December 19:49:04.
- Autosave files (`*~.sch`, `*~.sym`): 0 in `/home/analog/g14h`, 0 in `/home/analog/g14wb`
  (`git status --short | wc -l` there: 0).
- My temp folder `/home/analog/t14/h`: 0 entries now.
- No commit, no `git add`. No number minted. `doc/claude/issues/NUMBERING.md` not touched.
  `git status --short | wc -l` of the copy: 12 (one more than after the repair pass: the test library).
- Left in `/home/analog/gbs15/R14/H/p2/` by this pass: `lp/` (the reader's probes as copied, their outputs
  `pz_l1.txt`, `pb0_l1.txt`, `pb2_l1.txt`, `pb3_l1.txt` and scratch folders under `lp/work/`,
  `l1_red_display.log`, `suite_before_item_display.log`, the scripts that made this section), `chain_last.sh`,
  `logs/fam_l*.txt` and one log a suite and arm, `reh/sc/roadL.tcl` with its log, `H2_look.md`,
  `receipt_lp.md`.

### Files (`git status --short` of the copy)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/1945-waveform-viewer-a-trace-onto-an-empty-strip-an-emptied-strip-and-two-older-defects-of-undo.md
 M doc/claude/issues/2221-waveform-viewer-a-delete-leaves-the-windows-of-the-strips-that-stay.md
 M doc/claude/issues/2271-waveform-viewer-a-zoom-on-an-emptied-strip-is-dropped-at-another-result-and-in-a-saved-state.md
 M doc/claude/left_1915_batch/receipts/R14-H-fix.md
 M src/startup_quiz_bank.tcl
 M src/wave_viewer.tcl
 M tests/headless/test_wave_delete_keeps_windows_2221.tcl
 M tests/headless/wave_xy_lib.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2279-waveform-viewer-a-strip-a-delete-emptied-is-fitted-in-y-by-the-plot-that-fills-it.md
?? tests/headless/test_wave_emptied_fit_y_2279.tcl
```
