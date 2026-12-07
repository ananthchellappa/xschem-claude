# R6-V fix: a trace onto an empty strip, an emptied strip, two older defects of `u` (issue 1945)

**Procs changed in `src/wave_viewer.tcl`, all three passes:** `wviewer::move_trace_in_graphs`,
`wviewer::move_trace`, `wviewer::move_traces_in_graphs`, `wviewer::move_traces`,
`wviewer::trace_drag_drop`, `wviewer::move_trace_to_new_strip`,
`wviewer::split_graph_in_graphs`, `wviewer::delete_in_graphs`, `wviewer::owned_clear`,
`wviewer::history_step`, `wviewer::capture_live_graph_state`, `wviewer::push_undo`,
`wviewer::forget`, `wviewer::restore`, `wviewer::restore_tabs`, `wviewer::axes_write`,
`wviewer::axis_scale_graphs`, `wviewer::set_axis_scale`, `wviewer::axis_apply`,
`wviewer::paste_traces_in_graphs`, `wviewer::copy_traces`, `wviewer::paste_traces`,
`wviewer::paste_payload`.
**Procs added there, as they stand at the end:** `wviewer::strip_emptied`,
`wviewer::strips_emptied`, `wviewer::layout_emptied`, `wviewer::land_born`,
`wviewer::land_why`, `wviewer::strip_kind`, `wviewer::clip_kinds`,
`wviewer::replace_step_mark`, `wviewer::replace_step_kind`, `wviewer::xkind_user`.
(`wviewer::same_plot`, `wviewer::replace_dead` and `wviewer::replace_same_is_step`, named
further down, were added and taken out again within the item.) No other source file of the
product is changed (`src/startup_quiz_bank.tcl` gets four questions). THE SECTIONS "Repair
pass" AND "Third pass" NEAR THE END HOLD WHERE THEY DIFFER FROM THE FIRST PASS'S TEXT.

Sixth round of the batch of issue 1915, item V. Copy `/home/analog/g6v` (at `0104ce013`),
probes in `/home/analog/gbs15/R6/V/`. One pass, 2026-12-07 09:01 to about 09:57 (MST).
Nothing committed. Issue file:
`doc/claude/issues/1945-waveform-viewer-a-trace-onto-an-empty-strip-an-emptied-strip-and-two-older-defects-of-undo.md`.

## Verdict

All three cards are built: `take`, `clear`, and both defects of `repair`. THE LAST CHANGE
(09:38) CAME AFTER THE FULL FAMILY RUN: what ran on which code is under "What ran".

## What the user saw, and why

**`take`.** A trace dragged onto a strip Graph > `Add Graph` put under a Bode plot stayed on
a linear strip. Cause: `wviewer::move_trace` and `wviewer::move_traces` (what the drop of a
drag calls, `wviewer::trace_drag_drop`) handed `wviewer::move_trace_in_graphs` no `born`, so
an empty destination kept the Log X it was made with. Seen on the unrepaired Tcl: row TD1,
`{{1 0} {0 0}}` for the two strips' Log X and no unit on the second.

**`clear`.** A strip whose phase traces were deleted kept `yunit deg` in its model, and the
engine wrote `deg` behind its Y numbers; a split that used the strip then showed a magnitude
in `deg`. Cause: `wviewer::delete_in_graphs` and `wviewer::move_trace_in_graphs` took the
traces out and left the key. (`wviewer::owned_drop` and `wviewer::sw_clear_graphs` already
dropped it.) Seen on the unrepaired Tcl: rows CL1, CL2, CL4, TD6, TD7, TD9.

**`repair`, the first `u` after an AC run.** Measured in the user's form before the change
(`logs/u_ac_old.out`): the state as loaded plots a transient (`out minus`, `logx=0`); after
the AC run the step on top of the undo stack is that strip, the same two traces with
`logx 0`, and the model is the same strip with `logx 1`; `u` gives `X 1 .. 1e+12 logx=0`,
`U` gives `X 0 .. 12 logx=1`. Cause: `ase::ui::auto_plot` calls `wviewer::owned_clear`, which
takes one undo point before ASE-L's traces leave; the plot then puts the same traces back
and `wviewer::axis_apply` sets Log X on the strip it fills. The step differs from the
picture by that tick alone.

**`repair`, a strip fixed after `u`.** `wviewer::capture_live_graph_state` writes the window
every strip shows into the model, and `wviewer::push_undo` then snapshotted those numbers.
Seen on the unrepaired Tcl: rows TU1 to TU4 (`{F F F F}` stored after `u`, and the new run
on `0 .. 5` not fitted).

## What changed

- **`wviewer::move_trace`, `wviewer::move_traces`** take a last word (`wviewer::born_rule`,
  the mark of issue 1942): `kind2` from the drag, the rule of the menus when typed by hand,
  none when read from a file. Under the rule `wviewer::land_born` answers what the
  destination does: 1 (an empty strip nobody set: takes Log X, the unit, the X window), 2
  (an empty strip somebody set: the unit alone), 0 otherwise. The line written carries the
  word that ran. Another word is refused by `wviewer::land_why`'s sentence.
- **`wviewer::move_trace_to_new_strip`, `wviewer::split_graph_in_graphs`** ask
  `wviewer::land_born` for a strip they use instead of making one: as before for an
  untouched strip, and the unit alone for one with a tick set (new).
- **`wviewer::strip_emptied`** (pure) drops the unit of a strip that holds no trace; called
  for the source in `wviewer::move_trace_in_graphs` and for every strip a delete touches in
  `wviewer::delete_in_graphs`. `wviewer::restore` (Session > `Load State`) passes the
  state's strips through `wviewer::strips_emptied`: a state saved before can hold an emptied
  strip with its stale unit, and with it the card's defect came back (row TD10). An empty
  destination under `born` 2 takes the unit of the trace's strip or none, whatever it held.
- **`wviewer::owned_clear`** marks its step (`wviewer::replace_step_mark`: a fourth element
  `replace`; the third, the step's own view, is blank). When `u` takes a marked step whose
  strips are the strips on screen but for the axis kind (`wviewer::same_plot`),
  `wviewer::history_step` puts it back with the strips on screen
  (`wviewer::replace_step_kind`): the step stays a step and Log X stays. The mark, not the
  step's value, tells it: an edit of an axis made after the run holds the same strips.
  TWO EARLIER CUTS OF THIS, both taken out: `u` PASSED such a step OVER. With every such
  step passed over, seven checks of OV34 of `test_wave_overlay_latest_1780` went red; with
  only the steps of another axis kind passed over, RK28 of `test_ase_replace_keeps_1765`
  did. Both count the presses of `u` that reach an edit made before a run.
- **`wviewer::capture_live_graph_state`** notes the ends it fills that were blank and the
  view the engine moved (`foldnote`); **`wviewer::push_undo`** takes the note when the model
  is still the one the fold left, blanks those ends in the point and puts the moved windows
  beside it as the step's own view, the way issue 1781's steps hold them
  (`wviewer::step_view`, `wviewer::state_apply`). No word of `skip_ranges` was added to the
  fold (row GX7 of `test_wave_grid` counts them; my first cut tripped it).

## Rows, and how each was seen red

`tests/headless/test_wave_empty_strip_and_undo_1945.tcl`, in `hcases` and `dcases`. Red
first: the suite run with `XSCHEM_SHAREDIR=/home/analog/gbs15/R6/V/oldsrc` (the Tcl of
`0104ce013`), `logs/own_disp_old.log` and `logs/own_nogui_old.log`.

| rows | red on the unrepaired Tcl | how |
|---|---|---|
| TK1, TK2, TK5, TK7, TK8, TK9, CL3, UN1, UN2 | yes | the procs do not exist or take fewer arguments |
| TK3, TK6 | yes, by the missing proc only | guards of what a set strip and a filled strip keep |
| TK4 | no | guard: without the rule, as before |
| CL1, CL2, CL4 | yes | `deg` kept: `{deg -}`, `{deg dB}`, `{dB deg dB}` |
| TD1, TD4 (typed by hand) | yes | the strip linear, no unit, no word in the line |
| TD2, TD3, TD4 (from a file) | no | guards: the walk of `u` and `U`, a set strip, a file without the word |
| TD5 | yes | the command took no fifth word |
| TD6, TD7, TD9, TD10 | yes | `deg` shown by the emptied strip and by the trace that landed |
| TD8 | no | guard: the walk gives the unit back |
| TU0 | no | control |
| TU1, TU2, TU3, TU4 | yes | `{F F F F}` after `u`, the new run not fitted |
| TR1, TR2 | yes | `u` turned the strip linear (`{{0 0}}`) |
| TR3, TR4 | no | guards: a run with other traces is a step; a run on the same axis kind as it was |

The final suite on the unrepaired Tcl: 28 rows red of 39 on the display arm, 15 of 17
without a display (`logs/own_disp_old.log`, `logs/own_nogui_old.log`).

Rows of other suites brought along (they stated the line a drag writes; each was red with
the change and is green with ` kind2` added to the line it expects): SWG15 (two checks) of
`test_wave_subwindows`, MM4, MM5, MM6, MM7, MM14 of `test_wave_trace_menu`, TD1 and TD2 of
`test_wave_viewer`.

## What ran

All through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh [--nogui] <suite>`, one at a time (`fam.sh`). `test_wave_markers` was left out (issue 1488).

**On the code as handed back** (after the last change of 09:38):
- the new suite, `test_ase_replace_keeps_1765`, `test_wave_overlay_latest_1780`, `test_wave_viewer`, display arm: 4 PASS (`logs/fam_q_disp.txt`, END 09:40:06).
- of the 30 registered `test_wave*` suites whose last display run was older than the change of 09:30, THREE were run again on the display arm before I stopped that rerun for time (`test_wave_ac_axes`, `test_wave_add_graph_undo`, `test_wave_axes_dialog_1927`): 3 PASS (`logs/fam_re_disp.txt`, NO END LINE).
- every registered `test_wave*` suite, `--nogui`: 46 PASS, 1 with no verdict line (`test_wave_viewer_geometry` skips itself without a display) (`logs/fam_re_nogui.txt`, END 09:41:20).
- `test_ase_plot_difference_1727`, `test_ase_plot_outputs`, display arm: 1 PASS; NOT PASS: TIMEOUT  | test_ase_plot_outputs        run 1/1 (after 200s) (`logs/fam_f2b_disp.txt`, END 09:45:17).
- those two, `test_ase_replace_keeps_1765` and `test_sod_rect_toggle_1907`, `--nogui`: 4 PASS (`logs/fam_f2b_nogui.txt`, END 09:45:21).
- the fences (`test_issue_stamp`, `test_home_isolation`, `test_startup_quiz`, `test_ase_saved_results_1705`, `test_registered_banner_1626`, and `test_replay_door_1619`), `--nogui`: 7 PASS (`logs/fam_fence2_nogui.txt`, END 09:47:33).

**On the code before the last change** (it differed in `wviewer::history_step` and `wviewer::history_depth` only, the step of a run's own plot; and, for the suites that ran before 09:30, in `wviewer::restore` and the unit of a set strip):
- every registered `test_wave*` suite, display arm (the one red, TD1 and TD2 of `test_wave_viewer`, is the line of a drag; restated, green above): 46 PASS; NOT PASS: FAIL     | test_wave_viewer             run 1/1  RESULT: 2 FAILED (533 passed) (`logs/fam_final_disp.txt`, END 09:32:13).
- every registered `test_wave*` suite, `--nogui`: 46 PASS, 1 with no verdict line (`test_wave_viewer_geometry` skips itself without a display) (`logs/fam_final_nogui.txt`, END 09:32:45).
- `test_ase_plot_difference_1727`, `test_ase_plot_outputs`, `test_ase_replace_keeps_1765`, `test_sod_rect_toggle_1907`, display arm (RK28 red: the cut that passed the step over; green above): 3 PASS; NOT PASS: FAIL     | test_ase_replace_keeps_1765  run 1/1  RESULT: 1 FAILED (273 passed) (`logs/fam_f2_disp.txt`, END 09:35:36).

**The new suite on the unrepaired Tcl** (`XSCHEM_SHAREDIR` on the Tcl of `0104ce013`): display arm: FAIL     | test_wave_empty_strip_and_undo_1945 run 1/1  RESULT: 28 FAILED (11 passed) ; rows red: 28; `--nogui`: FAIL     | test_wave_empty_strip_and_undo_1945 run 1/1  RESULT: 15 FAILED (2 passed) ; rows red: 15.
- `test_ase_plot_outputs`, display arm, again with `SUITE_TIMEOUT=420` because of the
  TIMEOUT above: `PASS | test_ase_plot_outputs run 1/1 RESULT: ALL PASS (295 checks)`, in
  about 150 s with the machine loaded by other sessions (load average 11 to 17); the run
  above hit the 200 s bound of `run_suites.sh`, not a stall
  (`logs/plot_outputs_disp_last.log`).

- the other 27 of those 30, display arm, after the timeout was explained: 27 PASS
  (`logs/fam_re2_disp.txt`, END 09:52:52).
- the 14 `test_wave*` suites that had run between the change of 09:30 and the last change
  (the list `late.txt`: the sigbrowser panes and sea suites, sigsearch, snap,
  `test_wave_split_keeps_axis_kind_1942`, split_strip, subwindows, tabs, trace_menu,
  `test_wave_undo_view_1781`, viewer_geometry, `test_wave_wheel_axis_1910`,
  `test_wave_zoom_steps_1917`, `test_waves_gate`), display arm: 14 PASS
  (`logs/fam_re3_disp.txt`, END 09:56:41; the machine was at a load average of 45 from other
  sessions for the last of them).

So every registered `test_wave*` suite (`test_wave_markers` left out) has passed on both
arms on the code as handed back, in four display batches and one batch without a display.
No file was changed after 09:38 except this receipt and one sentence of issue 1942's file
and of `doc/claude/TEST_LESSONS.md` (09:46, while the fences were running; the stamp tool
was run again after it: `ISSUE-STAMP: ok (0 problems)`).

## In the user's form

`start.sh` (the user's start line on a private Xvfb, a copy of `~/.xschem` in a throwaway
HOME; `test_ac` of `sky130_tests_ase`, its transient switched off in memory, nothing saved),
1920x1080. No dialog is in the item, so 1366x768 was not driven.

- `logs/u_ac_old.out` / `logs/u_ac_new.out`: after the AC run the first `u`: before `X 1 ..
  1e+12 logx=0`; now `X 0 .. 12 logx=1`, the picture before the press, depth `1 0` to
  `0 1`; `U` the same picture, depth `1 0`.
- `logs/u_take_new.out` (driven again on the code as handed back):
  Graph > `Add Graph`, `minus` dragged in (the drag's handlers at the pixels of the two
  strips): `g1 {minus} X 0 .. 12 logx=1`; the session log got `wviewer::move_trace 0 1 1
  <token> kind2`; `u` twice and `U` twice walk the two steps and end on the same pictures
  (B4, B5); Graph > `Split Strip`, `u`: the strip's four ends automatic again (C2), and
  still so after the next run (C3); the `u` after that run takes the run's step and leaves
  the picture (C4).
- The unit was NOT seen in the user's form: the bench plots `out` and `minus`, which carry
  none. Rows TD6 to TD9 drive it on the fixture.

## States beside the item (`logs/n1_new.out`, the fixture)

Shared X on (both strips logarithmic on one window, `u` and `U` back and forth); a typed X
range on the Bode strip (the dragged strip takes it; after `u` the range is still typed and
Y automatic again); Log Y on the source (not taken); a subwindow of two kinds (a trace of
the linear strip dragged to an empty strip: linear); a second subwindow (its empty strip
takes Log X, fitted); two traces moved together; a box zoom before the drag. A digital
strip and two viewer windows were not driven.

## An older log

Row TD4: the command without the word, read from a file, runs the older way and writes no
word. The rows RP of `test_wave_split_keeps_axis_kind_1942` (logs written by the tree before
issue 1942) pass. What an older log shows differently: a strip it empties shows no unit.

## Decisions that are the user's

1. **The first `u` after a run that plotted the same traces shows nothing new** (the run's
   plot stays one step; `u` of it leaves the picture, Log X included). In the user's form:
   `logs/u_ac_new.out`, depth `1 0` to `0 1` and `X 0 .. 12 logx=1` before and after the
   press. The alternative: `u` passes that step over and takes the user's last edit at
   once. That changes how many presses reach an edit made before a run, which OV34
   (issue 1780) and RK28 (issue 1765) state; I tried it twice and took it out both times
   rather than restate eight checks of two other issues' rows.
2. **The unit goes with the trace onto an empty strip that has a tick set**, also for
   `Split Strip` and `Move to Separate Strip` (issue 1942 left such a strip without one).
   Without it the card's own steps end on a magnitude in plain numbers: the emptied phase
   strip still has Log X from its AC plot and so counts as one somebody set.
3. **The word is `kind2`** for the two move commands, as for the split.
4. **A strip in `dB` or `deg` emptied by a delete and filled by a plot is fitted in Y**; it
   kept the Y window of the traces that left. Follows from the dropped unit.
5. **A strip of another subwindow takes the kind** of a trace dragged onto it.
6. **Session > `Load State` of a state saved before**: a strip it holds empty comes without
   its unit. (As first written here: "only the tab shown is passed through". WRONG for a
   state of two or more tabs, where no tab was cleaned: the second reader's M2. Repaired
   in the repair pass below: every tab.)
7. **After `u` of ANY command that takes the full fold** (a move of a trace or a strip, a
   split, a delete, `Delete Empty Strips`, a marker), an axis that was automatic is
   automatic. The card names the split "as after `u` of any command that folds the view".
8. **Issue 1942's file** is edited: Open 1, 10, 11 and 13 marked settled, its stamp's count
   13 to 9.

## New defects met beside the item (not cured)

- **A trace moved onto a strip that holds traces of another unit keeps that strip's unit**:
  a phase trace dragged onto a strip in `dB` reads in `dB`. Row TD9 does it (it reads only
  the emptied strip). Older.
- **A run wipes the redo side**: after `u` of a split, the next run leaves nothing for `U`
  (`logs/u_take_new.out`, C3 to C4). Older.
- **The strips a split, a move or a delete leaves on screen store the window they show**
  (without `u`), so the next run on another sweep is not fitted in them. Older; the card is
  about what `u` gives back.
- **`u` across a run** brings an edit back on the strips of before the run. Older.

## What is left

- Markers: the undo point of a marker goes the new way and is not driven
  (`test_wave_markers` times out, issue 1488).
- A new run whose results no longer hold a trace: read in the code (the trace stays on its
  strip), not driven.
- The Command window form of the typed command was driven as a call with no file being
  read (row TD4), not as text typed into the Command window.
- `doc/claude/TEST_LESSONS.md`: three lessons added at the end of section 2.

## Repair pass after the second reader (2026-12-07, 10:24 to about 10:50 MST)

The reader's report: `/home/analog/gbs15/driver/verify6_V.md`. WHERE THIS SECTION DIFFERS
FROM THE REST OF THE RECEIPT, THIS SECTION HOLDS. Simulations of this pass ran one at a
time at two threads (a test HOME that holds `.spiceinit` with `set num_threads=2`,
`fam2.sh`).

**Procs changed in this pass (`src/wave_viewer.tcl`):** `wviewer::move_trace_in_graphs`,
`wviewer::axes_write`,
`wviewer::axis_scale_graphs`, `wviewer::axis_apply`, `wviewer::same_plot`,
`wviewer::replace_step_kind`, `wviewer::restore_tabs`, `wviewer::paste_traces_in_graphs`,
`wviewer::copy_traces`, `wviewer::paste_traces`, `wviewer::paste_payload`.
**Procs added in this pass:** `wviewer::xkind_user`, `wviewer::layout_emptied`,
`wviewer::strip_kind`, `wviewer::clip_kinds`.

**M1, built.** A strip whose Log X the user sets is marked: the key `xkindby user`, put on
by `wviewer::xkind_user` at the two doors that write the kind for a user,
`wviewer::axes_write` (Graph > `Axes...`, the typed command; every strip of the subwindow
under Shared X) and `wviewer::axis_scale_graphs` (Linear/Log of the axis menu).
`wviewer::axis_apply` takes the mark off when the plot's rule CHANGES Log X on a strip it
fills, and `wviewer::move_trace_in_graphs` and `wviewer::paste_traces_in_graphs` take it off
a strip that takes the kind of a trace (the last product change, 10:47; row UN4). `wviewer::replace_step_kind` puts a run's step back AS IT IS when a strip of it
carries the mark and another kind than the strip on screen, and with the strips on screen
otherwise; `wviewer::same_plot` does not count the mark. So the user's untick comes back
with the first `u` (as before this round), and the plot's own tick stays (the card). Nothing
else reads the mark; `wviewer::strip_untouched` is as it was (issue 1942, Open 12, is the
user's). The mark is a key of the strip, so it is saved in a state.
**M2, repaired.** `wviewer::restore_tabs` passes every tab's layout through
`wviewer::layout_emptied` before the shown tab is thawed over the flat keys.
**L1, built.** `wviewer::copy_traces` keeps the kind of the strip of each item
(`wviewer::strip_kind`); `wviewer::paste_traces` hands the kinds (`wviewer::clip_kinds`) to
`wviewer::paste_traces_in_graphs`, where a site that was empty asks `wviewer::land_born` as
a move does; the line written is `wviewer::paste_payload <groups> <sites> <colors> <token>
<kinds> kind2`, and `wviewer::paste_payload` without the last two pastes the older way.
One undo step, as a paste always was.

**Rows of this pass, and how each was seen red.** Red on THE FIRST PASS'S Tcl (the reader's
`wv.diff` put on the Tcl of `0104ce013`, `/home/analog/gbs15/R6/V/pass1src`;
`logs/p2fin_own_disp_pass1src.log`, `logs/p2fin_own_nogui_pass1src.log`): UN3, UN4, PS1, PS2, PS3,
LT1 (the procs or their arguments do not exist), TR5 (`{1 1 1 1}`: nothing at all four
presses), TD11 (`{dB deg}` in both tabs, the pasted trace in `deg`), TD12, TD13 (the pasted
strip linear, no unit), TD14, TA2 (`{1 1}`). TA1 is green there (the first pass repaired
it) and red on the unrepaired Tcl of `0104ce013` (`{{0 0}}`: the Bode plot linear after the
first `u`; `logs/p2fin_own_disp_oldsrc.log`). TR5 on the unrepaired Tcl reads `{0 1 0 1}` at
its four presses, what the repair gives back, and is red there only by the mark it reads.
TA1 and TA2 go through real runs of ASE-L (`ase::ui::do_run` on `tb_ft_test_2`, a
transient and two AC analyses, the registry ngspice): the whole suite takes about 20 s
with them.

**A row of another suite restated in this pass:** LG6 of `test_wave_axes_dialog_1927`. It
states two strips whole after a Log X tick given with a typed X range; each now carries
`xkindby user`. It was red with the mark (`logs/p2fam_disp_test_wave_axes_dialog_1927.log`)
and is green with the key added to what it expects. The rows that name the paste's line
(`test_wave_tabs`, `test_wave_grid`) count it or call it in the older form and stayed
green.

**The roads, gone through once more:** the table in the issue file (Part A). In short: a
drag, a paste, `Split Strip` (both menus), `Move to Separate Strip` and the typed commands
follow both rules; the plot roads (Direct Plot, the Calculator, ASE-L's plot to any
destination, a new run) follow the plot's own rule, as before; a new run whose results
lack a trace leaves the strip as it is; Load State cleans every tab.

**What ran last** (on the code as handed back unless said):

Through `fam2.sh`: `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh [--nogui] <suite>`, one at a time, each in a fresh test HOME that holds `.spiceinit` with `set num_threads=2`; the fences in the launcher's own throwaway HOME (they run no simulator).

- every registered `test_wave*` suite (47 names; `test_wave_markers` is not registered), display arm: 46 PASS; NOT PASS: FAIL | test_wave_axes_dialog_1927 run 1/1 RESULT: 1 FAILED (219 passed) (`logs/p2fam_disp.txt`, END 10:37:45).
  The one red is LG6 of `test_wave_axes_dialog_1927`, the row restated in this pass; green in the rerun below. The suites of this batch that ran before 10:34:34 ran before the last product change, the mark at the axis menu's door (`wviewer::axis_scale_graphs`); the suites that use that door or were touched were run again:
- `test_wave_axis_menu`, `test_wave_axes_dialog_1927`, `test_wave_ac_axes`, `test_wave_split_keeps_axis_kind_1942`, the new suite, display arm, after the last change: 5 PASS (`logs/p2re_disp.txt`, END 10:44:17).
- `test_wave_grid` (it drives the axis menu too), display arm, after the last change: 1 PASS (`logs/p2grid_disp.txt`, END 10:45:03).
- every registered `test_wave*` suite, `--nogui`, after the last change (`test_wave_viewer_geometry` skips itself without a display): 46 PASS; NOT PASS: SKIP | test_wave_viewer_geometry run 1/1 (self-skipped — nothing ran: SKIP: no X connection (has_x=0) — groups K and U n (`logs/p2fam_nogui.txt`, END 10:38:14).
- the new suite, `test_wave_axes_dialog_1927`, `test_wave_axis_menu`, `--nogui`, again: 3 PASS (`logs/p2re_nogui.txt`, END 10:44:19).
- `test_ase_replace_keeps_1765`, `test_replay_door_1619`, `test_ase_plot_difference_1727`, `test_ase_plot`, `test_ase_plot_outputs` (`SUITE_TIMEOUT=400`), display arm, after the last change: 5 PASS (`logs/p2ext_disp.txt`, END 10:41:05).
- the same five, `--nogui`: 5 PASS (`logs/p2ext_nogui.txt`, END 10:41:07).
- the five fences (`test_issue_stamp`, `test_home_isolation`, `test_startup_quiz`, `test_ase_saved_results_1705`, `test_registered_banner_1626`), `--nogui`, after every change to what they read: 5 PASS (`logs/fam_p2fence_nogui.txt`, END 10:42:45).
- the new suite: 53 checks with a display, 24 without (`logs/p2re_disp_test_wave_empty_strip_and_undo_1945.log`, `logs/p2re_nogui_...`). `test_wave_overlay_latest_1780` is in the family: PASS on both arms.
- No TIMEOUT in this pass; the load average was 5 to 6.

**After the LAST product change** (10:47: the mark leaves a strip that takes a trace's
kind, in `wviewer::move_trace_in_graphs` and `wviewer::paste_traces_in_graphs`), once more:
- the 14 suites that move, split or paste (the new suite, `test_wave_split_keeps_axis_kind_1942`,
  split_strip, trace_menu, subwindows, viewer, tabs, grid, `test_wave_overlay_latest_1780`,
  axes_dialog_1927, axis_menu, drag_preview, modes, `test_wave_undo_view_1781`), display arm:
  14 PASS (`logs/p2fin_disp.txt`, END 10:50:28); the new suite 54 checks.
- every registered `test_wave*` suite, `--nogui`: 46 PASS and the self-skip
  (`logs/p2fin_nogui.txt`, END 10:50:48).
- `test_ase_replace_keeps_1765`, `test_replay_door_1619`, display arm: 2 PASS
  (`logs/p2fin2_disp.txt`).
- the five fences, `--nogui`, LAST: 5 PASS (`logs/fam_p2fence2_nogui.txt`, END 10:52:23).
- the other 33 registered `test_wave*` suites, display arm: 33 PASS
  (`logs/p2rest_disp.txt`, END 10:53:46).
- `test_issue_stamp`, `--nogui`, once more after the last sentence written into the issue
  file: PASS (102 checks).
So every registered `test_wave*` suite has passed on both arms on the code as handed back.
- The final suite on the two older Tcls (`logs/p2fin_own_<arm>_<share>.log`): on the first
  pass's Tcl 14 rows red of 54 with a display and 8 of 25 without (UN3, the three UN4, PS1,
  PS2, PS3, LT1, TR5, TD11, TD12, TD13, TD14, TA2); on the Tcl of `0104ce013` 43 of 54 and
  23 of 25.
The ASE-L plot suites (`test_ase_plot`, `test_ase_plot_difference_1727`,
`test_ase_plot_outputs`) last ran after the change of 10:34 and before the one of 10:47,
which takes a key off a strip in a move or a paste and is not on their path.

**In the user's form in this pass** (`start2.sh`: the user's start line on a private Xvfb, a
copy of `~/.xschem` in a throwaway HOME whose `.spiceinit` ends in `set num_threads=2`;
`test_ac`, its transient off in memory; 1920x1080; nothing saved):
- `logs/u_p2_new.out`, the reader's steps of M1: the Bode plot; Graph > `Axes...`, Log X
  unticked, OK: `X 1 .. 1e+12 logx=0`, the strip marked; Netlist and Run: `X 0 .. 12
  logx=1`, the mark gone; `u`: `X 1 .. 1e+12 logx=0` (the user's axis); `u`: `X 0 .. 12
  logx=1`; `U`: linear; `U`: Log X. The row "Before" of the reader's table.
- the same log, the paste: Graph > `Add Graph`, `minus` selected and copied, the added strip
  made the current one, pasted (the commands the keys call, `wviewer::copy_traces_at` and
  `wviewer::paste_traces_at`): `g1 {minus} X 0 .. 12 logx=1`; `u`: the empty linear strip;
  `U`: the pasted trace again. The viewer said `wviewer: copied 1 trace(s) from 1 strip(s)`
  and `wviewer: pasted 1 trace(s) into 1 strip(s)`. The unit was not seen there (the bench
  plots no dB output); row TD11 pastes a `dB` trace.
- `logs/u_ac_new.out`, the card's first defect once more on this code: transient plot, AC
  run, `u`: depth `1 0` to `0 1`, `X 0 .. 12 logx=1` before and after; `U` the same.
NOT driven in this pass: a copy and a paste by the real keys or the Edit menu, a paste
under multi-plot (it makes strips), a paste between two viewer windows, a digital strip.

**A state saved by this copy, loaded by the code before this round:** `c1.tcl` on the fixture: a view with a
Bode strip whose Log X was ticked in the dialog (it carries `xkindby`) and an empty strip,
saved through `wviewer::snapshot` by this copy and loaded through `wviewer::restore` by the
Tcl of `0104ce013`: `load: 1`, the Bode strip `log10` on `0 .. 6`, the empty strip linear;
the key is kept in the model there and read by nothing; `Split Strip` and `u` then work the
older way; no error (`logs/c1_old.out`).

**`ph(out)` on `test_ac`:** older. `u_ph.tcl` in the user's form on this copy and on
`/home/analog/gopw` (its binary and Tcl, a throwaway HOME, nothing written in that tree):
both list the output `phout` (`ph(out)`, plot 1) in the state and plot `out` and `minus`
alone after the AC run (`logs/u_ph_new.out`, `logs/u_ph_gopw.out`). Open 11 of the issue.

**Decisions that are the user's, added by this pass:** the two "to confirm" entries of the
issue file's Open (1 and 2), a paste takes no X window (Open 7), and the mark of the user's
Log X being kept in saved states.

## Third pass, after the reader's second look (2026-12-07, 11:12 to about 11:42 MST)

The reader's second look: the end of `/home/analog/gbs15/driver/verify6_V.md`. WHERE THIS
SECTION DIFFERS FROM THE TWO BEFORE IT, THIS SECTION HOLDS.

**Procs changed in this pass (`src/wave_viewer.tcl`):** `wviewer::replace_step_kind`,
`wviewer::xkind_user`, `wviewer::axes_write`, `wviewer::axis_scale_graphs`,
`wviewer::set_axis_scale`. **Removed:** `wviewer::same_plot` (the whole-step comparison;
nothing calls it any more). No proc added.

**S1, repaired.** `wviewer::xkind_user` takes the analysis in view and marks a strip only
when the Log X it now has differs from the plot's own kind for what the strip shows
(`wviewer::axis_hint`: logarithmic for an AC result whose traces have no X of their own,
linear otherwise and for a strip without traces); a kind set back to the plot's own takes
the mark off. `wviewer::axes_write` and `wviewer::set_axis_scale` (through
`wviewer::axis_scale_graphs`) hand it `wviewer::trace_simtype {}`. `wviewer::axis_apply` is
as the second pass left it: the mark goes when the plot's rule CHANGES the kind, and stays
on a strip whose kind the rule finds as it would set it (the reader's K5 and K5b: a log
time axis the user set comes back after an AC run and a transient run).
**S2 and S3, repaired together.** `wviewer::replace_step_kind` no longer compares the whole
step. For a step `wviewer::owned_clear` marked and with as many strips as the screen, strip
by strip: a strip that holds the same traces as the strip in its place on screen takes the
unit on screen, and, when it carries no user mark and its kind is another than on screen,
the kind and the X window on screen; all its other keys come back as the step holds them.
A strip whose traces differ comes back as it is. The step stays a step, so the presses that
OV34 and RK28 count are unchanged.

**The rule, as the issue file says it:** when `u` takes back the step of a run's plot, a
strip that holds the same traces keeps the X axis kind it has on screen, and the X window
on screen with it, unless the user had set that strip's kind to another than the plot's
own; everything else the step holds comes back, and `U` gives back exactly what `u` took.

**Rows, and how each was seen red.** The final suite run with `XSCHEM_SHAREDIR` on each older Tcl:
- on THE SECOND PASS'S Tcl (kept before this pass began), display: `FAIL | test_wave_empty_strip_and_undo_1945 run 1/1 RESULT: 12 FAILED (51 passed)`; red: UN5 UN5 UN3 UN4 UN4 TR6 TR7 TR8 TA3 TA4 TA5 TA6 (`logs/p3_own_disp_pass2src.log`)
- on THE SECOND PASS'S Tcl (kept before this pass began), `--nogui`: `FAIL | test_wave_empty_strip_and_undo_1945 run 1/1 RESULT: 5 FAILED (21 passed)`; red: UN5 UN5 UN3 UN4 UN4 (`logs/p3_own_nogui_pass2src.log`)
- on the first pass's Tcl, display: `FAIL | test_wave_empty_strip_and_undo_1945 run 1/1 RESULT: 20 FAILED (43 passed)`; red: UN5 UN5 UN4 UN4 UN4 UN4 PS1 PS2 PS3 LT1 TR5 TR7 TR8 TD11 TD12 TD13 TD14 TA2 TA5 TA6 (`logs/p3_own_disp_pass1src.log`)
- on the first pass's Tcl, `--nogui`: `FAIL | test_wave_empty_strip_and_undo_1945 run 1/1 RESULT: 10 FAILED (16 passed)`; red: UN5 UN5 UN4 UN4 UN4 UN4 PS1 PS2 PS3 LT1 (`logs/p3_own_nogui_pass1src.log`)
- on the Tcl of `0104ce013`, display: `FAIL | test_wave_empty_strip_and_undo_1945 run 1/1 RESULT: 51 FAILED (12 passed)`; red: TK1 TK2 TK3 TK5 TK6 TK8 TK9 TK7 CL1 CL2 CL3 CL4 UN2 UN5 UN5 UN3 UN4 UN4 UN4 UN4 PS1 PS2 PS3 LT1 TD1 TD4 TD5 TD6 TD7 TD9 TD10 TU1 TU2 TU3 TU4 TR1 TR2 TR5 TR6 TR7 TR8 TD11 TD12 TD13 TD14 TA1 TA2 TA3 TA4 TA5 TA6 (`logs/p3_own_disp_oldsrc.log`)
- on the Tcl of `0104ce013`, `--nogui`: `FAIL | test_wave_empty_strip_and_undo_1945 run 1/1 RESULT: 24 FAILED (2 passed)`; red: TK1 TK2 TK3 TK5 TK6 TK8 TK9 TK7 CL1 CL2 CL3 CL4 UN2 UN5 UN5 UN3 UN4 UN4 UN4 UN4 PS1 PS2 PS3 LT1 (`logs/p3_own_nogui_oldsrc.log`)
Read: the rows of S1 (TR6, TA3, TA4) are red on the second pass's Tcl alone among the
two passes, which made the defect, and green on the first pass's; the rows of S2 (TR7, TR8,
TA5, TA6) are red on all three older Tcls, as the reader measured ("the same before this
round and on your first pass"). UN3, UN4 and UN5 are red wherever the procs or their
arguments are older. TR5 is green on the second pass's Tcl (the mirror case held there)
and red on the first pass's. On the fixture rows the red reads `{{0 0}}` after `u` where
`{{1 0}}` is asked (the plot linear), and for TR6 the mark `user` where none is asked; on
TA3 the transient came back on a logarithmic axis (`{{1 0}}`).

**What ran last, on the code as handed back** (`fam2.sh`: one suite at a time, each in a
fresh test HOME with `set num_threads=2`; the fences in the launcher's own throwaway HOME):

- every registered `test_wave*` suite (47 names, `test_wave_overlay_latest_1780` and `test_wave_axes_dialog_1927` among them), display arm: 47 PASS (`logs/p3fam_disp.txt`, END 11:22:34).
- the same, `--nogui` (`test_wave_viewer_geometry` skips itself without a display): 46 PASS; NOT PASS: SKIP | test_wave_viewer_geometry run 1/1 (self-skipped — nothing ran: SKIP: no X connection (has_x=0) — groups K and U n (`logs/p3fam_nogui.txt`, END 11:23:00).
- `test_ase_replace_keeps_1765`, `test_replay_door_1619`, `test_ase_plot`, `test_ase_plot_difference_1727`, `test_ase_plot_outputs` (`SUITE_TIMEOUT=400`), display arm: 5 PASS (`logs/p3ext_disp.txt`, END 11:26:15).
- the same five, `--nogui`: 5 PASS (`logs/p3ext_nogui.txt`, END 11:26:18).
- the five fences (`test_issue_stamp`, `test_home_isolation`, `test_startup_quiz`, `test_ase_saved_results_1705`, `test_registered_banner_1626`), `--nogui`, last: 5 PASS (`logs/fam_p3fence_nogui.txt`, END 11:27:53).
- the new suite, display arm: `PASS | test_wave_empty_strip_and_undo_1945 run 1/1 RESULT: ALL PASS (63 checks)`
- the new suite, `--nogui`: `PASS | test_wave_empty_strip_and_undo_1945 run 1/1 RESULT: ALL PASS (26 checks)`

**In the user's form, after the runs above** (`u_p3.tcl`, `logs/u_p3_new.out`; `test_ac`
through the user's start line, a throwaway HOME, two simulator threads, 1920x1080; nothing
changed in the copy after the fences): the reader's three step lists.
- K8 (S1): the transient plot, Log X ticked and unticked (no mark), the first AC run, `u`:
  `X 0 .. 12 logx=1`, as before the press; `U` the same.
- K6 (S2): a Y range `0.5 .. 1.5` typed on the transient plot, AC run (the range is gone),
  `u`: `X 0 .. 12 logx=1 Y 0.5 .. 1.5`; `U`: `Y 0.31 .. 110`, Log X.
- K9 (S2): Graph > `Add Graph`, Graph > `Delete Empty Strips` (the strip stores `0 1e-7 0.9
  0.92`), AC run, `u`: `X 0 .. 12 logx=1 Y 0.9 .. 0.92`; `U`: `Y 0.31 .. 110`.
  THE X IS CURED, AND THE Y WINDOW THE TRANSIENT'S STRIP STORED COMES BACK UNDER THE AC
  CURVES, which lie between 0.31 and 110: most of them are outside it. That is the rule as
  asked ("everything else the step holds comes back as it does today"); a stored Y window
  cannot be told from a typed one in a strip. Issue Limits and Open 14: the user's.

**Not done, not driven.** The reader's own hand lists (`s1.tcl`, `s2.tcl` in the reader's
folder) were not run by me: their outputs live in the reader's folder, which is not mine to
write. What stands for them here: the walks of `u` and `U` in rows TD2, TD8, TD13, TR5 and
TR7, and the family.

## Fourth pass, after the reader's third look (2026-12-07, 11:46 to about 12:04 MST)

The reader's third look (T1): the end of `/home/analog/gbs15/driver/verify6_V.md`. WHERE THIS
SECTION DIFFERS FROM THE THREE BEFORE IT, THIS SECTION HOLDS.

**Procs changed in this pass (`src/wave_viewer.tcl`):** `wviewer::replace_step_kind` (a
third argument, the analysis in view; the branch for a strip with other traces) and
`wviewer::history_step` (it hands `wviewer::trace_simtype {}` to it). None added or removed.

**The rule as it now reads** (the issue file, Part C): after `u` takes back the step of a
run's plot, no strip is left on the other analysis' X axis. A strip that holds the same
traces keeps the X axis kind it has on screen, and the X window on screen with it. A strip
that comes back with other traces takes the X axis kind the data in view is plotted on and
the X window the strips on screen show (with none to take it from: the whole X range of the
data). Not so a strip whose X kind the user had set to another than the plot's own: it keeps
the user's kind. Everything else the step holds comes back, and `U` gives back exactly what
`u` took.

**How it is built.** For a strip of a marked step whose traces are other than those of the
strip in its place on screen, or where the screen has no strip: when it holds traces, carries
no user mark, and its Log X is not `wviewer::axis_hint`'s for its traces on the analysis in
view, it takes that kind and the stored X of the first strip on screen of that kind (blank,
so fitted, when that strip is automatic or there is none). The check of equal strip counts
is gone: each strip is judged against the strip in its place.
**One thing narrower than the ruling's words, said plainly:** a strip with other traces
whose kind is ALREADY the plot's own (a second run of the same analysis with other outputs)
comes back with its own stored X window, as before, not with the screen's. It is not on
another analysis' axis, and a zoom the user had there is something the run removed.

**Rows, red before the change.** Both arms: UN6 (two checks: (a), (b), a strip where the
screen has none, the other way round, the user's mark, an empty strip, a kind that is the
plot's own, a step that is no run's) and UN5's third leg restated (a step with fewer strips
than the screen is judged strip by strip). Display, fixture (a DC sweep, so the other way
round): TR9 (two traces, a run that plots one), TR10 (a split, a run that puts both back).
Display, real runs of ASE-L on `tb_ft_test_2`: TA7 (the card's (a): one output unticked for
the plot, the first AC run) and TA8 (the card's (b): `Split Strip`, the first AC run).
The final suite on THE THIRD PASS'S Tcl (kept before this pass began, `pass3src`): display: `FAIL | test_wave_empty_strip_and_undo_1945 run 1/1 RESULT: 7 FAILED (62 passed)`; red: UN5 UN6 UN6 TR9 TR10 TA7 TA8 (`logs/p4_own_disp_pass3src.log`, kept); `--nogui`: `FAIL | test_wave_empty_strip_and_undo_1945 run 1/1 RESULT: 3 FAILED (25 passed)`; red: UN5 UN6 UN6 (`logs/p4_own_nogui_pass3src.log`, kept).

**What ran last, on the code as handed back:**

- every registered `test_wave*` suite (47 names), display arm, each in a fresh test HOME with `set num_threads=2`: 47 PASS (`logs/p4fam_disp.txt`, END 11:54:16).
- the new suite among them, display arm: `PASS | test_wave_empty_strip_and_undo_1945 run 1/1 RESULT: ALL PASS (69 checks)`
- `test_ase_plot_outputs` (`SUITE_TIMEOUT=400`) and `test_ase_replace_keeps_1765`, display arm: 2 PASS (`logs/p4ext_disp.txt`, END 11:56:29).
- `test_startup_quiz`, `test_issue_stamp`, `test_home_isolation`, `test_registered_banner_1626` and the new suite, `--nogui`, last: 5 PASS (`logs/fam_p4fence_nogui.txt`, END 11:57:55).
- the new suite, `--nogui`: `PASS | test_wave_empty_strip_and_undo_1945 run 1/1 RESULT: ALL PASS (28 checks)`

**Not done.** `--nogui` for the family, the other ASE-L plot suites,
`test_ase_saved_results_1705` and `test_replay_door_1619` were not asked for this pass and
not run on its code (they ran on the third pass's). `test_ase_replace_keeps_1765` (row RK28
counts presses across a run) was added to the display runs though not asked. The two sequences were not driven in the user's form on `test_ac`; TA7 and TA8
drive them through real runs of ASE-L. Strips of several subwindows: the X window is taken
from the first strip on screen of the plot's kind, whichever subwindow it is in.

## Closing pass, after the reader's fourth look (2026-12-07, 12:07 to about 12:14 MST)

The reader's F1 (the end of `/home/analog/gbs15/driver/verify6_V.md`): with two subwindows a
returning strip with other traces took its X window from the first strip of the plot's kind
in the whole window. WHERE THIS SECTION DIFFERS FROM THOSE BEFORE IT, THIS SECTION HOLDS.

**Proc changed:** `wviewer::replace_step_kind`, the loop that looks for the X window: a
strip on screen counts only when it is of the returning strip's own subwindow
(`wviewer::gsw` of both). With none of the plot's kind there the strip's X is automatic.
Nothing else is changed.

**Row:** UN7, both arms (the step and the screen with two subwindows: subwindow 1 zoomed to
the powers 3 to 5, subwindow 2 on the whole range; a strip with other traces in subwindow 1
and a split in subwindow 2; and a subwindow that has no strip on screen). Red on the fourth
pass's Tcl (kept before this pass began, `pass4src`): both strips of subwindow 2 on `3 5`
where the automatic X is asked; `logs/p5_own_nogui_pass4src.log`, kept
(`RESULT: 1 FAILED (28 passed)`).

**The issue file**, where the rule is written (Part C): "the X window the strips of its own
subwindow show on screen (with none there to take it from: the whole X range of the data;
never the window of another subwindow)". The stamp's count stays 15.

**What ran last, on the code as handed back:**

- the new suite, display arm (a test HOME with `set num_threads=2`): `ALL PASS (70 checks)`;
  `--nogui`: `ALL PASS (29 checks)`.
- `test_wave_viewer` (535 checks), `test_wave_subwindows` (610), `test_wave_trace_menu` (407),
  `test_wave_axes_dialog_1927` (220), `test_wave_split_keeps_axis_kind_1942` (79), display
  arm: 5 PASS (`logs/p5_disp.txt`, END 12:10:30).
- `test_startup_quiz` (355), `test_issue_stamp` (102), `test_registered_banner_1626` (10),
  `--nogui`, last: 3 PASS (`logs/fam_p5fence_nogui.txt`, END 12:11:19).
No file but this receipt was changed after 12:07:31.

**Not done:** the rest of the family, the ASE-L plot suites and the other fences were not
asked for this pass and ran on the fourth pass's code (the change is one condition in one
loop). The row is on the model; two subwindows were not driven in the real viewer by me.

## Files (`git status --short`)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/1942-waveform-viewer-a-strip-split-from-another-takes-its-axis-kind-and-a-field-of-the-axes-dialog-holds-eight-figures.md
 M src/startup_quiz_bank.tcl
 M src/wave_viewer.tcl
 M tests/headless/test_wave_axes_dialog_1927.tcl   (the repair pass)
 M tests/headless/test_wave_subwindows.tcl
 M tests/headless/test_wave_trace_menu.tcl
 M tests/headless/test_wave_viewer.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1945-waveform-viewer-a-trace-onto-an-empty-strip-an-emptied-strip-and-two-older-defects-of-undo.md
?? doc/claude/left_1915_batch/receipts/R6-V-fix.md
?? tests/headless/test_wave_empty_strip_and_undo_1945.tcl
```
(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy before I began.)
