# Receipt A-fix — the rectangle takes back; no empty strip (issues 1907 and 1908)

Crew A, fix agent, 2026-12-04. Tree: `/home/analog/gopa`, uncommitted, on top of
`7f86348f4`. Base build: `/home/analog/gb07` (run, never edited). Probes and logs:
`/home/analog/gbs/A/`. Throwaway copy for the breaks: `/home/analog/gopax` (left in place,
its `src/ase_window.tcl` put back to the clone's). Everything that started xschem went
through `env -u DISPLAY AUDIT_DISPLAY=private` and `run_suites.sh` or `gated_xschem.sh`.
No C was changed, so nothing was rebuilt.

## 1908 first: where the strip comes from

Probes `p1908.tcl`, `p1908b.tcl` (with a real ngspice run) and `p1908c.tcl` in
`/home/analog/gbs/A/`, on a clone of `sky130_tests/test_nfet_final`, run on the base build
and on the clone (`*.base.log`, `*.new.log`). On the base build:

- Viewer not open; Direct Plot, a click on net D, a click on it again, ESC: the Waveform
  Viewer comes up with one strip and no trace (`top .x1 graphs 1 traces 0 rects 1`). The
  same with nothing ever clicked. So the empty strip is the blank strip a viewer starts
  with (`wviewer::open`): the mode's end (`ase::ui::sod_end`) handed the plot step
  (`ase::ui::dp_finish`) an empty queue, and the plot step opens and raises the viewer and
  reads the results before it looks at the queue.
- Viewer open with a strip: the same steps added no strip in single-plot or multi-plot
  (the window was raised and the results read again).
- The family: `dp_finish` with one net the result does not hold, viewer closed: answers 0
  and leaves the viewer open with its blank strip. Under multi-plot with a viewer open,
  two refused nets leave two empty strips and an undo step (`graphs 3 traces {0 0 1}`,
  undo depth 1 to 2).

On the clone after the change the same probes read: viewer not open stays not open
(`top {} graphs 0`); a viewer with strips is as before; the refused plot with the viewer
closed leaves it closed; the two refused nets under multi-plot leave `graphs 1 traces 1`
and the undo depth as it was.

## What I changed

`src/ase_window.tcl`

- `ase::ui::sod_toggle` (new): the one rule of a pick, for the click and for each net of
  a rectangle. All signals picked and shown as picked: `ase::ui::sod_take_back`. All
  picked and the mark gone from the sheet (`ase::ui::sod_cue_lost`): nothing taken back,
  the mark put back. Otherwise the ones not picked are added. Answers the three counts.
- `ase::ui::sod_click`: its tail (take back, or queue each) is now one call of
  `sod_toggle` with `each` 1. What a click does is unchanged.
- `ase::ui::sod_rect`: each net goes through `sod_toggle`; a `seen` set makes one signal
  toggle once in a rectangle; the sentence comes from `ase::ui::sod_rect_words` (new,
  pure). A picked net whose colour was cleared now gets its colour back in Direct Plot
  (the old rectangle passed it over).
- `ase::ui::sod_band_words`, `ase::ui::sod_entry_gestures`: the prompt of a drag and the
  entry sentence say that a picked net is taken back.
- `ase::ui::sod_end`: in Direct Plot with an empty queue the plot step is not asked; it
  says `ase::ui::dp_nothing_words` (new, pure) and puts the highlights back.
- `ase::ui::dp_finish`: notes whether it is the call that opens the viewer; when the
  viewer refused every net it calls `wviewer::plot_undo_back` and
  `ase::ui::dp_opened_close` (new) and answers 0; the ending "the picked file gave
  nothing to read" closes a viewer it opened too, when there were nets to plot.
- The comment block above the rectangle code, the header of `sod_esc`, of `sod_end` and
  of `dp_finish` are brought up to date.

`src/wave_viewer.tcl`: `wviewer::plot_undo_back` (new), beside `plot_undo_close`: puts the
snapshot of `plot_undo_open` back (`wviewer::state_apply`) and restores both stacks.

`src/startup_quiz_bank.tcl`: `direct-plot-take-back` corrected (it said a rectangle never
takes back; its proof named the call that moved into `sod_toggle`);
`pick-rectangle-takes-back` added (tf, shipped, topic `Picking signals`, a new topic: the
topic `Plotting` is full).

`doc/claude/specs/ase_l.md`: "It only adds" is now "It toggles"; a new paragraph for issue
1908 with its limits; four sentences around them corrected.

`tests/headless/test_sod_rect_toggle_1907.tcl` (new), registered in `hcases` and `dcases`
of `tests/run_regression.tcl` with a note at each list.

`tests/headless/test_sod_rect_1902.tcl`: rows R7, R8, R12, R12b rewritten from "only
adds" to the new rule (none deleted); G4, G5, G10 carry the new prompt and entry words.
`tests/headless/test_sod_colours_1906.tcl`: row P2 now asserts the plot step is NOT asked
with nothing picked (it asserted one call with an empty queue).

`doc/claude/issues/1907-…md`, `1908-…md` (stamps: `tclsh tests/headless/issue_stamp.tcl`
answers `ISSUE-STAMP: ok (0 problems)`). `doc/claude/TEST_LESSONS.md`: three lessons (§1
two, §4 one).

## What mode `diff` does

Unchanged. The difference flavour takes no rectangle (`ase::ui::sod_takes_rect` answers
0, so `ase::ui::sod_slots` binds the press as the click and `break` on the motion and the
release): a press is a click on one net (`ase::ui::pd_click`), a drag draws nothing and
takes nothing more. `sod_toggle` is not reached in that flavour.

## The new suite

`tests/headless/run_suites.sh --nogui test_sod_rect_toggle_1907`: PASS, 17 checks, six
`skip:` lines (G1, V1 to V5). Without `--nogui` (private Xvfb, openbox): PASS, 23 checks.
Rows: W1 W2, T1 T2 T2b T3 T4 T5 T6 T7, O1 O2 O3 O4, D1, E1 E2 on both arms; G1, V1 to V5
on the display arm. The session is a real one (`ase::session_open` on a state file the
suite writes) whose design is the fixture and whose results file is written by hand, so no
simulator is needed. Colours are read from the engine (`xschem hilight_snapshot`), not
from the mode's tables. Without a display the mode's records are made by hand.

## Red first

The suite file run with the base build (`/home/analog/gb07`, `gated_xschem.sh`), logs
`s1907.base.gui.log` and `s1907.base.nogui.log`: every row fails except E2 (display: 22
FAILED, 1 passed; no display: 16 FAILED, 1 passed).

Guards taken out one at a time in `/home/analog/gopax` (`breaks.py`, logs `brk.*.log`):

- B1, the `seen` test out of `sod_rect`: T4 and T7 red.
- B2a, `sod_end` asks the plot step with nothing picked: E1 red without a display; E1, V1
  and V2 on the display arm.
- B2b, `sod_end` never asks the plot step: E2 red (the one row the base build passes).
- B3, the `plot_undo_back` call out of `dp_finish`: V4 red.
- B4, `dp_opened_close` out of the refused branch: V3 red.
- B5, `dp_opened_close` out of the picked-file branch: V5 red.
- B7, the `sod_cue_lost` test out of `sod_toggle`: T6 red.
- B8, the clause that puts a colour back in Direct Plot out of `sod_toggle`: T6 red.
- B9, the take-back branch out of `sod_toggle`: 14 rows red without a display.

V2 at first stayed green under B2a (an open viewer got no strip from the old code
either); it now writes the results file again before the gesture and compares every trace
whole, and is red under B2a.

## Other suites

Every suite that names `sod_rect`, `sod_click`, `sod_end`, `sod_esc`, `dp_finish`,
`sod_band_words`, `sod_entry_gestures`, `sod_entry_notice`, `plot_undo_open` or
`plot_undo_close` (38), plus `test_wave_grid`, `test_startup_quiz` and
`test_issue_stamp`, through `run_suites.sh` on both arms (`others.nogui.log`,
`others.gui.log`, `f.*.log`). Check counts are without a display / on the display arm.

PASS on both arms: test_wave_grid 508/762, test_startup_quiz 317/402, test_issue_stamp
102/102, test_ase_bus_bits_0159 23/43, test_ase_cosim 342/342, test_ase_current_repair
51/54, test_ase_hier_pick_0161 22/22, test_ase_hier_plot_0168 31/31, test_ase_interact
10/83, test_ase_locked_wire_pick_0160 17/17, test_ase_persist 64/172, test_ase_plot
31/161, test_ase_plot_difference_1727 53/208, test_ase_plot_outputs 131/295,
test_ase_probe_deck_1724 230/230, test_ase_replace_keeps_1765 78/274,
test_ase_saved_results_1705 79/92, test_ase_sod_case 53/53,
test_ase_sod_saved_marks_1901 (no count printed), test_ase_terminal_pick_1724 272/272,
test_ase_unnamed_net 29/29, test_pin_marker_1724 81/151, test_wave_clear_all 3/76,
test_wave_crossdb_trace 56/130, test_wave_expr_reattach_1734 35/76, test_wave_modes
212/489, test_wave_overlay_latest_1780 167/801, test_wave_reload_1766 8/43,
test_wave_undo_view_1781 8/50.

Self-skip without a display, PASS on the display arm: test_sod_rect_1902 52 (after the
rewrite; 7 FAILED before it), test_sod_take_back_1903 35, test_sod_colours_1906 47 (after
the rewrite; 1 FAILED before it), test_calc_pick 177, test_cmdmode_descend_0201 130,
test_rdw_keys_1245 106, test_select_label_text_1904 12, test_sod_pick_no_select_0204 75.

Red on the display arm, and red the same way on the base build (`base.gui.*.log`), so not
this change: test_ase_dialogs 1 FAILED (row G2sens; PASS 37 without a display),
test_ase_log_seam_0207 19 FAILED (row PS0 says it needs `--logdir`, which `run_suites.sh`
does not pass; self-skips without a display), test_calc_selector_names 1 FAILED (row
PK11 is for the arm without a display; PASS 139 there). In `tests/run_regression.tcl`
test_ase_dialogs and test_calc_selector_names are in `hcases` alone and
test_ase_log_seam_0207 is in neither list, so none of the three runs on that arm in the
regression.

The registration fences and the suites that read `doc/claude/specs/ase_l.md` or the quiz
bank, without a display, after the suite was registered (`fences.nogui.log`): PASS
test_registered_banner_1626 10, test_regression_concurrency_1476 70,
test_suite_watchdog_1403 40, test_home_isolation 123, test_t1_display_arm 29,
test_selflog_grep_guard 391, test_results_freshness 21, test_ase_core 694,
test_ase_window 72, test_ase_view 32, test_ase_final 82, test_ase_outputs_tabs 45,
test_ase_launch 28, test_ase_preflight 381, test_ase_result_case 3,
test_ase_rundir_1704 40, test_ase_print_bracket_0167 9, test_ase_outputs_eval 73,
test_calc_eval_text 109, test_wave_viewer 59; self-skip without a display:
test_headless_guards_xarm_1492, test_ase_dirty. After the last edit of
`src/wave_viewer.tcl` (a comment): test_wave_grid 508/762 again, and on the display arm
test_wave_overlay_latest_1780 801 and test_wave_modes 489 again.

## Not done, not measured

- The Outputs pane is not read as a widget. `ase::ui::sod_queue` and
  `ase::ui::sod_unqueue` refill it in the same call (`ase::ui::populate`); the suite
  counts that call (row O1). A real ASE-L window was not opened by the suite.
- A second tab or window on the same design, the mode ended by another mode, the ASE-L
  window closed with traces queued, a rectangle while a bus dialog is open: not driven
  (the verifier's interleavings).
- The `:0` run of the gesture (CLAUDE.md asks for one before a GUI feature is called
  done) was not made: the brief forbids `:0`.
- When the strips of a refused plot are taken out, the bold-trace set of the viewer is
  dropped, as at any undo; no row holds that.
- The read the plot step makes before a refusal is not undone: after a new run the
  waveforms shown stay kept on the earlier run.
- The full regression was not run (the driver's).

## Decisions that are the user's

1. Ctrl-4 then ESC with nothing picked used to bring the Waveform Viewer up (opening it
   if needed) and read the latest result, keeping the waveforms on the earlier run (issue
   1780's rule, said "also by a plot with nothing picked" in `dp_finish`'s header). It now
   does nothing to the viewer. PLAN.md asked for exactly this; the user has not said it.
2. A viewer that Direct Plot opened for nets the result does not hold is closed again,
   with a CIW sentence. The other choice is to leave it open and empty. PLAN.md's "not
   opened ... if it was not open" was read as the first.
3. `ase::ui::dp_finish` called by a script with an empty queue is left as it was (it
   raises the viewer and reads). Rows of `test_wave_overlay_latest_1780`,
   `test_ase_replace_keeps_1765` and `test_ase_plot_outputs` use that call as "the plot's
   read". Making the plot step itself refuse an empty queue would mean rewriting those
   rows; the guard is in the mode's end, the only product caller.
4. The rectangle's sentence ends "— draw it again to put it back" when something was
   taken back; each net taken back also prints the click's own line before it.
5. The look: a rectangle over picked and unpicked nets in both modes, and Ctrl-4, click,
   click, ESC with the viewer closed, on the user's screen.

## New defects, beside the stage

1. **A partly refused Direct Plot under multi-plot leaves an empty strip for each refused
   net.** Probe `/home/analog/gbs/A/p1908c.tcl`, step N (base and clone alike): a viewer
   with one strip in multi-plot, `ase::ui::dp_finish $key {v(nosuch) v(g)} {5 6}` answers 1
   and leaves `traces {1 0 1}`. `wviewer::plot_signals` makes one strip per net before it
   knows whether the net is taken, for every door that plots (the Signal Browser and the
   Calculator too). Not changed: it is the viewer's shared landing code.
2. **The highlight table keeps a row for a net label after its net is unhighlighted, and
   `xschem get hilight_nets` then still answers 1** (issue 1903's `unhilight_netname()`,
   base build, both arms). Probe `/home/analog/gbs/A/plabel.tcl`: one wire NA with a
   `lab_pin` l1 on it; `xschem hilight_netname -layer 4 NA` gives the rows `{  l1} -4` and
   `NA -4`; after `xschem unhilight_netname NA` the row `{  l1} -4` is still there,
   `xschem get hilight_nets` answers 1, `xschem netname_hilighted NA` 0 and `xschem
   instname_hilighted l1` 0. So after a take-back (a click's, and now a rectangle's) the
   sheet shows no colour while the engine says highlights are present:
   `ase::ui::sod_hi_any` answers 1, and the next pick mode can say that highlights were
   set aside when none was to be seen. `xschem unhilight_all` clears it. Not cured here:
   it is a C change in `unhilight_netname()`. The suite reads the sheet without the label
   rows (`lit`), and says so.
3. **Three suites are red on the display arm on the base build under `run_suites.sh`**:
   `test_ase_dialogs` (G2sens), `test_ase_log_seam_0207` (needs `--logdir`),
   `test_calc_selector_names` (PK11). The last two look like arm mismatches of the
   runner; G2sens is a real red on that arm at `7f86348f4`.
