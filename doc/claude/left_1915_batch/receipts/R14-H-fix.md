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
- **For the join JV**: the three new suites are registered before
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
