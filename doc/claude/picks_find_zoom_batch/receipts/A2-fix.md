# Receipt A2-fix — the close of stage A (issues 1907, 1908, 1911, 1912)

Crew A, close agent, 2026-12-04. Tree: `/home/analog/gopa`, uncommitted, on top of
`7f86348f4` and of the fix agent's change. Base build: `/home/analog/gb07` (run, never
edited). My probes, logs and scripts: `/home/analog/gbs/A/close/`. Throwaway copy for the
breaks: `/home/analog/gopax` (left in place; its three source files and the suite file are
the clone's again, `hilight.c` rebuilt). Everything that started xschem went through
`env -u DISPLAY AUDIT_DISPLAY=private` and `tests/headless/gated_xschem.sh` or
`run_suites.sh`. Nothing was committed; the full regression was not run. I cured the closed
list C1 to C7 and one sibling in the same function as C2; I started no hunt.

## What I changed

`src/wave_viewer.tcl`

- `wviewer::plot_sites`: its answer has one key more, `made`, the window indices of the
  strips it created. `ase::ui::auto_plot`, its other caller, reads `targets` only.
- `wviewer::plot_signals` (C1): after the signals were tried, the strips of `made` that
  still hold no trace are taken out of the model again (`wviewer::remove_graphs`), some or
  all of them. The target follows (`wviewer::index_after_removal`), or goes back to where
  the call found it when it stood on a strip taken out (single-plot's landing strip); the
  bold traces follow (`wviewer::wavehl_after_strip_removal`); the view is read before the
  model changes (`wviewer::view_take`) and handed to the one rebuild
  (`wviewer::view_keep`, with the removed strips named while the view still counts the
  model's strips, as `wviewer::close_subwin` does). The old arm "the whole batch failed:
  rebuild" is this arm now, so the proc still has ONE call of `wviewer::regenerate`, after
  its fold: row `GX4` of `test_wave_grid` counts the call sites of the file against its
  three lists of procs, and `GX1` asks that the fold comes first. The strip index handed
  to the Replace settle (`wviewer::sw_stored_settle`) is renumbered with the others when
  strips in front of it were taken out.
- `wviewer::plot_undo_open`, `wviewer::plot_undo_close`, `wviewer::plot_undo_back` (C4):
  the first notes the bold traces (`plotbold`), the last puts them back with the strips
  before its rebuild, the second and `wviewer::forget` drop the note.

`src/hilight.c`, `propagate_hilights()` (C2): in both clear arms the instance's row is
deleted where its colour is put back (`inst_hilight_hash_lookup(i, 0, XDELETE)`): the arm
of a label or pin (the verifier's statement) and the arm of a device lit through its nets
(`highlight=true` with `en_hilight_conn_inst`), which had the same hole three lines higher.
`make -C src`: only `hilight.c` was compiled, no warning
(`/home/analog/gbs/A/close/make.log`).

`src/ase_window.tcl`

- `ase::ui::select_on_design` (C3): notes the current window before it ends the mode that
  is up and makes it current again afterwards. It also records whether its key names an
  open session (`sod($key,live)`), for C6.
- `ase::ui::sod_end` (C6): in Direct Plot, when the session was open at entry and is not
  now, the plot step is not asked; `ase::ui::dp_gone_words` (new, pure) says what became
  of the picks; the highlights set aside come back.
- `ase::ui::sod_toggle` (C7): its empty-list guard is gone (no caller hands it an empty
  list) and its header says why. `ase::ui::sod_rect`: its guard stays, with a comment
  naming the case that reaches it (a net all of whose signals an earlier net of the same
  rectangle toggled, row T4's bit wire).

`tests/headless/test_sod_rect_toggle_1907.tcl`: rows T5b, H1, H1b, H1c, H2, E3 (both
arms) and V5b, V6, V7, V8, V9a, V9, R1 (display arm); V4 now also reads the bold trace.
`arm` keeps what the entry said (`::armsaid`) and makes the `live` record by hand without
a display. The fixture's resistor carries `highlight=true` (inert until row H2 turns the
option on). `tests/run_regression.tcl`: the two notes of the suite name the new subjects.

`doc/claude/issues/1911-…md` and `1912-…md` (new, stamped), `1908-…md` (the sibling, the
rows, the limits; its third open item, the partly refused plot, is cured and replaced by
a question for the user about an empty strip that was there before the plot), `1907-…md` (row T5b, the guard). `tclsh
tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. `doc/claude/specs/ase_l.md`
(the paragraph of issue 1908: four bullets added, the limit about a partly refused plot
taken out, one limit added). `doc/claude/TEST_LESSONS.md`: the lesson "the highlight table
keeps a row for a net label" rewritten (it is no longer true) and two lessons added.

## The account of side defect (b) that was wrong

The fix receipt says that after a take-back "the next pick mode can say that highlights
were set aside when none was to be seen". The verifier showed that pick, take back, ESC
does not lead there. I searched the issue files, the spec, `TEST_LESSONS.md`, the quiz
bank and the suite for that claim: it was copied nowhere. What was copied is the fact of
the table (`TEST_LESSONS.md` §4, and the comment of `lit` in the suite); both are
corrected, since the fact is gone. Issue file 1911 says how a user does meet it (the
editor's own highlight and unhighlight of a labelled wire). `A-fix.md` itself is left as
its author wrote it.

## Red first

The suite file run with the base build (`s.base.gui.log`, `s.base.nogui.log`): display arm
30 FAILED, 5 passed; without a display 21 FAILED, 2 passed. Of the new rows, green on the
base build: T5b, V5b and V8 (their guards hold something the base build also does), so
each got a break below.

One statement taken out at a time in `/home/analog/gopax` (`breaks3.py`, `runbreaks.sh`,
one line per run in `breaks.out`, logs `brk.<id>.<arm>.log`; hilight.c rebuilt for the
two C breaks). With no break the copy answers 36 checks on the display arm and 23 without
one.

- K1, `plot_signals` takes no strip out: V6, V7, V9a, V9 red.
- K2a, the label's row stays (C): H1, H1b, H1c red, both arms.
- K2b, the device's row stays (C): H2 red, both arms.
- K3, the window current at the key is not made current again: R1 red.
- K4, `plot_undo_back` does not put the bold traces back: V9 red.
- K5 (the verifier's V9), a partly refused plot is undone too: V6, V7, V8 red.
- K6, the mode's end does not ask whether the session is gone: E3 red, both arms.
- K7 (the verifier's V2), the picked-file branch closes the viewer with an empty queue
  too: V5b red.
- K8 (the verifier's V7), a rectangle sends a picked signal through the queue step again:
  T5b red, both arms.
- K9, `plot_signals` does not put the target back where the call found it: V9a red.
- K10, `plot_signals` leaves the bold traces numbered as before the removal: V4, V7 red.

Two things the breaks taught, both now in `TEST_LESSONS.md`. Row H1b at first read the CIW
list after `arm`, which empties it, and was green on the base build; `arm` now keeps what
the entry said and the row is red there (`{1 1}` for `{0 1}`). And once C1 was in, a
wholly refused plot under multi-plot no longer reaches the rebuild of `plot_undo_back`
(the model is already as the undo point holds it), so the verifier's path for finding 2
stays green without the bold repair; row V9 drives a path that still reaches it
(single-plot, the target on the run's own strip, an empty strip that takes the plot).

My first cut of C6 asked only whether the session exists at the mode's end. Four suites
that enter the mode under a key that never named a session went red on the display arm
(`test_sod_take_back_1903` TB9, `test_sod_rect_1902`, `test_sod_colours_1906`,
`test_cmdmode_descend_0201`); the entry now records whether the session was open, and
they pass again with their counts.

## The verifier's probes, run again on the clone (`<probe>.close.log`)

- `pC_reenter` (finding 1): after the second Ctrl-4 the mode is on `.drw`, ESC is the
  mode's there, nothing is coloured, a real Escape ends it; the same with the viewer open
  before.
- `pC_viewer` (finding 2, and defect (a) by the gesture): every step reads "same 1", the
  refused plot under multi-plot included (the bold set stays `{{0 0 1}}`). Its last step,
  a partly refused plot in a second, empty tab, reads `{v(a) {}}` where it read
  `{v(a) {} {}}`: the strip made for a refused net is gone; the one left is the blank
  strip the tab had before the plot (see "Left").
- `pD_a` (defect (a) through the shared proc): `{v(b) v(a)}` for `{v(b) {} v(a)}`, then
  `{v(b) v(b) v(a)}` for `{{} v(b) v(b) {} v(a)}`; single-plot as before.
- `pD_b`, `pD_b2`, and the fix agent's `plabel` (defect (b)): the table is empty and
  `hilight_nets` 0 after a take-back and after the editor's own unhighlight; the
  set-aside sentence is not said; a label's row carries its net's new colour.
- `pC_tab` (finding 6): closed with two traces queued, one sentence, "the 2 queued traces
  were not plotted because the ASE-L window was closed while the mode was up (open the
  session again and pick them again to plot them)", the plot step not called; closed
  with the queue emptied, "the ASE-L window was closed while the mode was up; nothing was
  picked, nothing plotted". Its tab steps (finding 5) read as before.
- `pC_tab2`, `pC_out`, `pC_cue` (findings 5 and 7, not mine), `pA_repro`: their PROBE
  lines are the same as in the verifier's logs.
- Findings 3 and 4 were breaks: the verifier's V9, V2 and V7 are my K5, K7 and K8 above,
  each with a red row now; its V6 (the redundant guards) is C7.
- `pC_plot` was not run again: it showed no finding and its first run hung on the
  editor's "already open" box.

Two probes of mine: `p1912.tcl` (what the user has after the second Ctrl-4; the account
in issue file 1912 is its log) and `pdest.tcl` (the limit below, measured on both trees).

## Suites

Through `run_suites.sh`, each suite alone, on both arms, after the last change to product
code. Verdict lines: `full2.nogui.out`, `quiz.nogui.out`, `last.nogui.out` (without a
display) and `gui_final.out`, `last.gui.out` (private Xvfb, openbox; four lanes side by
side); and, after the last statement added to `wviewer::plot_signals`, the suites that
name it or `wviewer::plot_sites` once more on both arms (`rr.nogui.out`, `r00` to
`r02.gui.out`). The list: the new suite; the eight suites the fix receipt lists as self-skipping
without a display; `test_wave_grid`, `test_startup_quiz`, `test_issue_stamp`,
`test_wave_overlay_latest_1780`, `test_ase_plot`, `test_ase_plot_outputs`,
`test_pin_marker_1724`, `test_ase_terminal_pick_1724`; every suite that names a proc I
changed; every suite that reads the highlight table; every Signal Browser suite; the
Calculator's plot suites. Check counts are without a display / on the display arm; `-`
is a self-skip without a display.

PASS on the arms named: test_sod_rect_toggle_1907 23 (13 `skip:` lines) / 36,
test_wave_grid 508/762, test_startup_quiz 317/402, test_issue_stamp 102/102,
test_wave_overlay_latest_1780 167/801, test_ase_plot 31/161, test_ase_plot_outputs
131/295, test_pin_marker_1724 81/151, test_ase_terminal_pick_1724 272/272,
test_sod_rect_1902 -/52, test_sod_take_back_1903 -/35, test_sod_colours_1906 -/47,
test_calc_pick -/177, test_cmdmode_descend_0201 -/130, test_rdw_keys_1245 -/106,
test_select_label_text_1904 -/12, test_sod_pick_no_select_0204 -/75, test_ase_cosim
342/342, test_ase_current_repair 51/54, test_ase_interact 10/83, test_ase_persist 64/172,
test_ase_plot_difference_1727 53/208, test_ase_replace_keeps_1765 78/274,
test_ase_saved_results_1705 79/92, test_ase_sod_saved_marks_1901 (no count printed),
test_calc_plot -/133, test_calc_scratch_reuse 56/56, test_calc_wave_dest 125/125,
test_rdw_window_1245 214/272, test_wave_ac_axes 54/67, test_wave_clear_all 3/76,
test_wave_crossdb_trace 56/130, test_wave_expr_reattach_1734 35/76, test_wave_modes
212/489, test_wave_reload_1766 8/43, test_wave_sigbrowser 154/373,
test_wave_sigbrowser_0315 16/28, test_wave_sigbrowser_0318 5/17, test_wave_sigbrowser_0319
24/35, test_wave_sigbrowser_2pane 108/108, test_wave_sigbrowser_digital 26/82,
test_wave_sigbrowser_i11 50/74, test_wave_sigbrowser_i12 40/126,
test_wave_sigbrowser_i1315 89/192, test_wave_sigbrowser_i14 56/109,
test_wave_sigbrowser_panes 33/115, test_wave_sigbrowser_sea 6/79, test_wave_sigsearch
146/250, test_wave_split_strip 80/223, test_wave_subwindows 302/609, test_wave_tabs
56/174, test_wave_undo_view_1781 8/50, test_wave_viewer 59/536, test_wave_hilight 139/196,
test_ase_conv_gui_1460 45/105, test_ase_design_window_ro_1761 1/6, test_ase_hier_pick_0161
22/22, test_ase_locked_wire_pick_0160 17/17, test_ase_sod_case 53/53, test_ase_unnamed_net
29/29, test_hilight_case_senders 21/30, test_netlist_case_collision 40/41,
test_prep_result_contamination_0155 12/12, test_selection_dim_1769 34/92,
test_selflog_grep_guard 391/391, test_signal_short_nohier_0230 11/11,
test_drag_keeps_selection -/14, test_fluid_loop_0088 -/4, test_fluid_reversal_0089 -/6,
test_fluid_reversal_0096 -/7; and with no count printed: test_autosave_hook,
test_perform_action_check_unique_names, test_undo_link_symbols (both arms),
test_flylines_render, test_nh_anim_rearm, test_nh_export_custom_color (display arm).
After the last edit of the notes in `tests/run_regression.tcl`, without a display:
test_registered_banner_1626 10, test_regression_concurrency_1476 70,
test_suite_watchdog_1403 40, test_home_isolation 123, test_t1_display_arm 29,
test_selflog_grep_guard 391, test_results_freshness 21. The 23 suites run again after
the last statement in `wviewer::plot_signals` gave the counts above on both arms.

Not green, and the same on the base build under the same runner (`base.nogui.out`,
`base.gui.out`, `y.*.base.gui.log`, and the fix receipt's `base.gui.*.log`):
test_results_select 3 FAILED on both arms (rows SEL462, SEL468, SEL469, scans of the
tree's text); test_wave_sigbrowser_keys 1 FAILED without a display (row BK22, a count
over `callback.c`) and 3 FAILED on the display arm (BK22, BK29, BK31);
test_wave_sigbrowser_0312 2 FAILED on the display arm (BF21a, BF24a; 20 PASS without a
display); test_ase_dialogs 1 FAILED on the display arm (37 PASS without one);
test_ase_log_seam_0207 19 FAILED on the display arm (self-skip without one);
test_calc_selector_names 1 FAILED on the display arm (139 PASS without one). No result
printed: test_action_log_dispatch and test_selflog_output on both arms,
test_hover_highlight, test_key_graph_context, test_nh_angle_render and test_nolog without
a display (they pass on the display arm). test_apply_hilight_log skips itself on both
arms.

Seven autosave files are in the clone as ignored files, the number the verifier counted
before I started; four of them carry a time from inside my suite lanes (a suite I ran
writes them: `tests/from_user/before_3~.sch`, `before_5~.sch`,
`xschem_library/examples/nand2~.sch`, `tb_test_evaluated_param~.sch`). None is from a
probe of mine, and I left them.

## Left, with what I measured

- **An empty strip that was there before the call stays when the net sent to it is
  refused.** Under multi-plot the first net of a batch takes an empty strip if there is
  one. When that net is refused and another draws, the result is the old empty strip
  beside the new one: `pC_viewer`'s last step, `{v(a) {}}` in a tab that held its one
  blank strip. The cure asked for ("no strip it made without a trace") holds; the picture
  is still an empty strip in that case. Giving the empty strip to the first net that
  draws means planning the batch after it is known which nets are refused, in code three
  doors share; not built.
- **The strip a new tab, a new subwindow or a Replace starts with** stays when the signal
  sent there is refused (`pdest.tcl`, clone and base alike: `v(a) {}` and
  `v(a) {} v(b) {}`). The Signal Browser's and the Calculator's destinations; Direct Plot
  always appends.
- **No row holds the renumbering of the Replace settle's strip index** in
  `wviewer::plot_signals` (my last statement there, added on reading the code again
  after the break runs). It matters for a Replace into a subwindow under multi-plot, part
  of the batch refused, with a second subwindow below: unrenumbered, the settle would
  ask for the subwindow one strip too far down. A row needs two subwindows and a stored
  zoom; not built. The suites that call the landing code were run again after it.
- Issue 1912 with the design in a tab that is not the first, or in a window of its own:
  not driven.
- No pixel was looked at; the `:0` run is forbidden here.
- No tip-of-the-day question was added: the cures change no gesture. `test_startup_quiz`
  passes, so no existing question was made wrong.
- A device with `highlight=true` that the user highlighted by itself: its row now goes at
  the first clear pass in which none of its nets is highlighted, where before only its
  colour went. No row drives it.

## Decisions that are the user's

1. A second Ctrl-4 with picks queued plots them, as ESC does (what the code did; now it
   also works). The other reading of the key is "start over: drop the picks".
2. The two sentences for an ASE-L window closed while the mode is up (the words above).
3. Whether an empty strip that was there before a plot should be filled by the first net
   that draws, so that a partly refused multi-plot never shows one (the first item of
   "Left").

## New defects, beside the list

1. `test_results_select` is red on both arms and `test_wave_sigbrowser_keys` without a
   display, on the base build too: `cd /home/analog/gb07 && env -u DISPLAY
   AUDIT_DISPLAY=private tests/headless/run_suites.sh --nogui test_results_select
   test_wave_sigbrowser_keys`. Neither is in `tests/run_regression.tcl`.
2. `CLAUDE.md` of the clone is over the size its own rule sets (`wc -c CLAUDE.md`
   answers a figure above 40,000). Not touched.
