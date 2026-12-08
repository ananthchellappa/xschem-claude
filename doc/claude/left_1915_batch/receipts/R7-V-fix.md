# R7-V: Waveform Viewer, five cards of the evening of 2026-12-07 (issue 1971)

Builder's receipt, seventh round, item V. Copy `/home/analog/g7v` (clone at `ec5d5d852`), nothing
committed. Probes, logs and the unrepaired Tcl: `/home/analog/gbs15/R7/V/`.

## Procs changed or added (full names)

Changed, `src/wave_viewer.tcl`:

- `wviewer::set_axis_scale` (an undo point as `wviewer::axes_write` takes it; one line of the log)
- `wviewer::land_born` (answers 3 for a strip that holds a trace, under rule 2)
- `wviewer::move_trace_in_graphs` (`born` 3: the strip drops its unit for a trace of another unit)
- `wviewer::paste_traces_in_graphs` (the same for a group pasted onto a strip that held traces)
- `wviewer::axes_write` (a Y end it writes marks the strip: `wviewer::ytyped_mark`)
- `wviewer::replace_step_kind` (a Y window of a run's step that is not typed is left out)
- `wviewer::history_step` (the word at a press that shows nothing, and at nothing to take)
- `wviewer::push_undo` (an edit takes the word off)
- `wviewer::status_refresh` (the word behind the plot mode)
- `wviewer::run_follow`'s caller: `ase::ui::auto_plot` in `src/ase_window.tcl`, ONE line at its
  end (`if {$run} { catch {wviewer::run_follow $key $gis} }`)

Added, `src/wave_viewer.tcl`: `wviewer::ytyped_mark`, `wviewer::ytyped_is`,
`wviewer::strips_follow`, `wviewer::run_follow`, `wviewer::seen_of`, `wviewer::seen_same`,
`wviewer::step_word`, `wviewer::status_noted`, `wviewer::status_note`; the array
`wviewer::stnote` (dropped in `wviewer::forget`, which is changed by that one line).

No argument list of an existing proc changed. No proc names a file of a run directory. Nothing
on a path that runs without a display calls `winfo`, `wm`, `raise`, `focus` or `tk` unguarded
(`wviewer::status_note` goes through `wviewer::status_refresh`, which catches its `winfo`).

## THE CLOSING PASS (the reader's "Closing read of pass 2" in the same report; 20:16 to 20:26)

Procs changed: `wviewer::delete_items` and `wviewer::split_strip` (each hands its strips before
and after to the unit rule). Added: `wviewer::units_settle_changed`. Nothing else of the code.

- **MEDIUM B, ONE RULE AT EVERY DOOR.** `wviewer::units_settle_changed` settles the strips a
  command changed or made (the strips of the result that the list before does not hold as they
  are) with `wviewer::units_settle`. The doors by which a trace leaves a strip or a strip is
  made from another: a move and a drag (`wviewer::move_trace`, `wviewer::move_traces`) and
  `Move to Separate Strip` (`wviewer::move_trace_to_new_strip`), which name their two strips
  since the second pass; every delete of a trace (`wviewer::delete_items`: the trace menu's
  `Delete Trace`, the Delete key, the dialog's delete; all three call it); `Split Strip`
  (`wviewer::split_strip`, under the rule words, not for a line of a log written before issue
  1942). The viewer has no cut. `Delete Empty Strips` removes strips that hold no trace, and
  a paste lands a trace: neither is such a door. There is no one place they all share short
  of `wviewer::set_graphs`, which `u` and a loaded state write through too, so the rule is ONE
  proc called at the doors.
- Rows: SN5 (both arms, on the model: a delete that leaves traces of one unit; a split of two
  magnitudes and a phase; a strip the command did not touch; another analysis), UD6 (display:
  the phase trace dragged onto the `dB` strip, then ITS MENU > `Delete Trace`: `dB` again; `u`
  the mixed strip without a unit, `U` `dB`; one step), UD7 (display: Graph > `Split Strip` of
  the mixed strip: `dB`, `dB`, `deg`; `u`, `U`; one step). UD5, the pointer drag, stays green.
  UD6 and UD7 stand in `ac` for the analysis in view as UD5 does (the fixture is a DC sweep).
  Red was not re-run for them: before this pass the delete left the strip without a unit and
  the split three strips without one, by the reader's record (`Vv/p2/logs/`, `p3` r2 to r7).
- **LOW-MEDIUM A, papers**: the issue file's Part B now says what is so in a viewer narrower
  than about 655 pixels (the sentence whole at the press, gone at the first pointer move on
  the plot, back only over the canvas outside the plot area, not on the way out by the menubar
  or to another window); which of the two yields there is Open 8.
- **LOW**: the times in this receipt's headings are read from `date`; the two older or
  first-cut things are Open 7 (`wviewer::apply_range` takes no undo step, on both trees) and
  Open 10 (Graph > `Axes...` OK with only Log Y ticked marks the stored Y as typed) of the
  issue file. The issue's stamp reads `open=10`.

The last step of the closing pass (after the last edit of the code, 20:17; `p3final.sh`):

| what | arm | verdict line | log |
|---|---|---|---|
| the new suite | no display | `ALL PASS (30 checks)` | `p3-nogui-1.log`, and in `p3-final-nogui.log` |
| the new suite | display | `ALL PASS (68 checks)` | `p3-disp-1.log`, and in `p3-final-disp.log` |
| the new suite at `AUDIT_SCREEN=1366x768x24 AUDIT_WM=openbox` | display | `ALL PASS (68 checks)` | `p3-1366.log` |
| the new suite with `--logdir` | display | `ALL PASS (68 checks)` | `p3-logdir.log` |
| the whole family (every registered `test_wave_*` suite and the six ASE-L and Calculator suites of the earlier passes) and the five fences (`test_issue_stamp`, `test_home_isolation`, `test_startup_quiz`, `test_ase_saved_results_1705`, `test_registered_banner_1626`), `SUITE_TIMEOUT=600` | no display | `RESULT: 57/57 runs passed (1 skipped)` | `p3-final-nogui.log` |
| the new suite, `test_wave_empty_strip_and_undo_1945` (70 checks), `test_wave_viewer` (535), `test_wave_axes_dialog_1927` (220), `test_ase_replace_keeps_1765` (274), and the suites of the two doors touched: `test_wave_split_strip`, `test_wave_split_keeps_axis_kind_1942`, `test_wave_trace_menu`, `test_wave_ac_axes`, `test_wave_empty_strips`, `test_wave_hilight`, `test_wave_subwindows`, `test_wave_grid`, `SUITE_TIMEOUT=600` | display | `RESULT: 13/13 runs passed` | `p3-final-disp.log` |

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. Not run in this pass:
the rest of the family on the display arm (it ran whole there in the second pass; this pass
changed `wviewer::delete_items` and `wviewer::split_strip` alone), and the user's form (the
reader's steps for B are on a real AC result in `Vv/p2/`; mine are the rows UD6 and UD7).

## THE SECOND PASS (after the second reader's report `/home/analog/gbs15/driver/verify7_V.md`, 19:22 to 19:50)

Procs changed in this pass: `wviewer::step_word` (short sentences, what to press first, one
name for a plot step), `wviewer::status_refresh` (the sentence gives way to the pointer's
readout where the line is too short for both), `wviewer::history_step` (the step that goes on
the other stack for a plot step carries the word `plot`, so `U` and a later `u` name it the
same way), `wviewer::apply_range` (a Y range it is given is marked typed),
`wviewer::move_trace`, `wviewer::move_traces`, `wviewer::move_trace_to_new_strip` (the units
of the strips a move touched are settled under the rule of the drag), `wviewer::run_follow`
(the other tabs of the viewer), `ase::ui::auto_plot` (the call stands under no condition: the
plot button's plot too). Added: `wviewer::status_fits`, `wviewer::traces_unit`,
`wviewer::units_settle`. No argument list changed.

| the reader's point | done | what |
|---|---|---|
| M1 the sentence cost the readout at 683 pixels; L1 one step, two names; L2 row SL2 | yes | sentences of at most 37 letters, what to press first (`press u again: plot step, no change`, `no more to undo: plot step, no change`, `press u again: that step, no change`, `u: nothing to undo`); with the pointer on the plot the sentence stands beside the readout where both fit and gives way where they do not; rows SL10 to SL13 read the line with the pointer on the plot at 683 and at 500 pixels |
| M2 both strips without a unit after the move back | yes for a drag and the commands of a move; `Move to Separate Strip` by the same call (driven by the reader since); `Split Strip` and `Delete Trace`: in the closing pass, above | `wviewer::units_settle` after the move under rule 2: a strip the move touched that holds traces and shows no unit takes the unit its traces share, for an AC result (`wviewer::traces_unit`); rows SN4 on the model, and row UD5 with A POINTER DRAG there and back on the real viewer (the drag's three handlers; the fixture's data is a DC sweep, so for that row the traces carry the expressions of two magnitudes and a phase and the analysis in view is stood in for as `ac`; the row says so); the user's form below has the line a drag writes on a real AC result |
| M3 a another tab; M3 b the plot button (ruled) | yes | `wviewer::run_follow` writes the strips of the tabs that are not in view into their records; `ase::ui::auto_plot` calls it for every plot; rows FD3, FD4, FD5 |
| M4 `wviewer::apply_range` | yes | marked typed (not the wheel's pan, which calls it with `pan`); row YD4; `wviewer::zoom_to` stays a zoom, said in the issue file with what is lost |
| L4 the doors nobody drove | IN PART | driven in the user's form on `tb_bandgap` (a run of about 12 s; `logs/u10_new.out`, strips recorded without names): a run STOPPED BY HAND (in flight, `ase::ui::do_stop`, the Stop entry's command; then `Status: Error`) and a run THAT FAILS (the simulator of the run ended by its pid while in flight; `Status: Error`): no plot is made, every strip is as before, the undo depth is as before (`1 0`), `u` takes the user's last edit (`Add Graph`) and `U` gives it back; nothing to cure. On `test_ac` the run is over before a hand can stop it (`logs/u9_new.out`). NOT driven: Results > display of a saved result, a campaign's point, `Re-run Point` (Open 3 of the issue file, with the steps) |
| L3, L5 | yes | the issue's widths are the ones of the user's form at 1366x768; L5 below |

L5: the rows YT1, YT3, FO1 to FO5, SN1 to SN4, FD1, FD2, FD4, FD5 name a proc that the unrepaired
Tcl does not have: they are red there by the missing name and prove nothing about its
behaviour. What the unrepaired Tcl DID is in the rows that drive doors both have (AM, SL1 to
SL9, UD, YD1 to YD3, DU, YT2, YT4, WK) and in the two drives of the user's form. The rows of
this pass were not run against the first pass's Tcl (no copy of it was kept); what the first
pass did at those doors is the second reader's record (`/home/analog/gbs15/R7/Vv/logs/`).

The user's form, second pass (`start.sh new test_ac u8.tcl 500 1366x768x24`, record
`logs/u8_new.out`; the viewer opens 683x652):

| the reader's steps | now |
|---|---|
| M1: `Add Graph`, the AC run, `u` | `Plot: single    press u again: plot step, no change` (asks 416 of 683) |
| the pointer over the plot, a click | `... press u again: plot step, no change    x: 5.068k    y: 1` (568 of 683): both whole |
| `U`; `u` again | `no more to redo: plot step, no change`; `press u again: plot step, no change`: one name, each with the readout (588, 568) |
| `u` with nothing to take, the pointer on the plot | `Plot: single    u: nothing to undo    x: 3.45Meg    y: 53.45` (480) |
| the viewer made 500 wide, `u` | the sentence whole (416 of 500); the pointer on the plot: `Plot: single    x: 3.054Meg    y: 58.27`; the pointer in the corner: the sentence again |
| M2: the phase trace onto the `dB` strip (`wviewer::move_trace 2 0 1 <token> kind2`) and back | no unit on the `dB` strip (the card); back: `g1=dB g2=deg`; `u`: none, none (the mixed strip); `u`: `dB`, `deg`; `U`, `U` the mirror |
| M4: `wviewer::apply_range <token> 0 {} {} 10 50`, the transient run, `u` | `Y 10 .. 50` back, nothing said (the press shows something) |
| M3 b: Auto Plot unticked, the AC run (no plot), the plot button | the two hand strips logarithmic on `0 .. 12` with the plot's strip; `u`: `press u again: plot step, no change` |
| M3 a: the viewer's File > `New Tab`, a transient run (it lands in the new tab), back to the first tab | the three strips of the first tab linear on `0 .. 1e-07` |
| `u` in the first tab after that | the strips of that time come back logarithmic (`X -12 .. -7`) over the transient: the card "`u` and `U` across a run" (answered leave); the step taken was this tab's last, the plot button's after a `U` |

The confirmed cards' own steps once more: by the rows of `test_wave_empty_strip_and_undo_1945`
(TD, TU, TR, TA: a drag onto an empty strip and what goes with it, a set strip that reads in
the trace's unit, the emptied linear phase strip, `u` after a run that keeps the axis on
screen, through real runs), green on both arms in the last step below; not driven again by
hand in this pass.

The last step of the second pass (after the last edit of the code, 19:30; `p2final.sh`):

| what | arm | verdict line | log |
|---|---|---|---|
| the new suite, last state (row UD5 added at 19:47, a change of the suite's file alone) | no display | `ALL PASS (28 checks)` | `p2-nogui-2.log` |
| the new suite, last state | display | `ALL PASS (64 checks)` | `p2-disp-2.log` |
| the new suite at `AUDIT_SCREEN=1366x768x24 AUDIT_WM=openbox` | display | `ALL PASS (64 checks)` | `p2-1366-2.log` |
| the new suite with `--logdir` | display | `ALL PASS (64 checks)` | `p2-logdir-2.log` |
| the new suite on the Tcl of `ec5d5d852` (`before.tcl`), for this pass's rows | display | `RESULT: 46 FAILED (18 passed)`: SL10, SL11, SL12 (no word), UD5 `{dB {}}` after the drag and `{dB dB}` after the drag back, YD4 by the mark alone (the range came back there), FD4 the strip stays logarithmic (and the act is a missing name) | `p2-before-disp.log` |
| `test_registered_banner_1626`, `test_home_isolation` after the suite's last change | no display | both `ALL PASS` | `p2-fence-2.log` |
| the family (every registered `test_wave_*` suite, `test_ase_replace_keeps_1765`, `test_ase_plot_outputs`, `test_ase_plot_difference_1727`, `test_calc_scratch_reuse`, `test_ase_outputs_eval`, `test_ase_current_repair`) and the fences (`test_issue_stamp`, `test_home_isolation`, `test_startup_quiz`, `test_ase_saved_results_1705`, `test_registered_banner_1626`), `SUITE_TIMEOUT=600` | no display | `RESULT: 57/57 runs passed (1 skipped)` | `p2-final-nogui.log` |
| the same (the new suite there with 63 checks, before row UD5) | display | `RESULT: 57/58 runs passed`: `test_wave_viewer` KM18 alone (older, made by the order of the suites: the driver's note; not changed) | `p2-final-disp.log` |

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. The throwaway home of
the second pass's drives is removed.

## What the user saw, why, and what changed

| card | cause (by proc) | change |
|---|---|---|
| `axis-menu-linear-log-no-undo` -> `step` | `wviewer::set_axis_scale` took no undo point (the dialog's `wviewer::axes_write` does) | it takes the same point: the model with no range folded and the engine's windows beside it (`wviewer::step_view`); and it writes the line `wviewer::set_axis_scale <token> <strip> <axis> <0|1>` to the session's log |
| `first-u-after-a-run-shows-nothing` -> `say` | `wviewer::history_step` applied a step and never compared the picture; with nothing to take it told the Command window only | it compares what is drawn before and after (`wviewer::seen_of`, `wviewer::seen_same`: strips without the stored ranges and marks, and the windows the rects show) and puts a sentence on the status line (`wviewer::status_note`, `wviewer::step_word`); the step count is untouched |
| `phase-trace-on-a-db-strip` -> `drop` | `wviewer::move_trace_in_graphs` and `wviewer::paste_traces_in_graphs` left a destination that held traces alone; only the plot's rule (`wviewer::axis_apply`) dropped the unit | `wviewer::land_born` answers 3 for such a strip under the rule of the drag, and the two procs take the unit off when the trace's differs |
| `stored-y-window-back-under-ac-curves` -> `typed` | `wviewer::replace_step_kind` gave back every Y the step held; a stored window and a typed range were one thing in a strip | `wviewer::axes_write` marks a typed Y (`ytyped`, the two ends); `wviewer::replace_step_kind` gives back only a Y the mark names |
| `strip-a-run-does-not-fill-keeps-the-other-axis` -> `follow` | the plot's axis rule (`wviewer::axis_apply`) runs for the strips a plot fills only | `wviewer::run_follow`, called at the end of `ase::ui::auto_plot` for a finished run, gives every other strip the axis of the analysis its traces are drawn from (`wviewer::strips_follow`) |

What counts as typed, and where it is marked: `wviewer::axes_write` is the one write of Graph >
`Axes...` (OK) and of the command `wviewer::axes_apply` (typed by hand, or a line of a log). A
zoom by hand (box, wheel, axis drag) is NOT typed: it lives in the engine's window until a fold
stores it, and a stored window is what the card leaves out. `wviewer::ytyped_is` compares the
mark with the two ends the strip holds, so a mark left behind by a Fit or a fold says nothing.

The word: `wviewer::status_refresh` writes it on `<viewer>.wvstatus.l`, behind `Plot: <mode>` and
before the pointer's readout. It stands while the pointer moves; `wviewer::push_undo` (every
edit that takes a point) and the next press that shows something take it off. A press that does
show something says nothing (rows SL7, SL8, WK2).

## "Today", measured first on the unrepaired Tcl

The suite run on the Tcl of `ec5d5d852` (`/home/analog/gbs15/R7/V/before.tcl` sources the two
files of HEAD over the loaded ones and removes the new procs; logs `before-nogui.log`,
`before-disp.log`). Each card's "Today" holds there:

- AM1 `{ok {{1 0}} {0 0} ok 0 ok 1 {0 0}}`: Log X chosen in the menu, no undo point, `u` took nothing back.
- SL1 `{{} ok 1 {0 1} {}}`: the step was taken, the picture stayed, the status line said nothing; SL4, SL5: nothing at a press with nothing to take.
- UD1 `{dB deg} ... {dB {}}`: the phase trace dragged onto the dB strip read in dB; UD3 `{dB deg}`: the dB trace pasted onto the phase strip read in deg; DU1, DU2, DU6, DU8, DU9 the same on the model.
- YD1 `... ok 0 {F F}`: the stored Y window came back under the fitted curves; YT2 `{1 0 {} {} 0.9 0.92 -}`.
- FD1 `{{0 0} {1 0}}` stays: the strip the plot did not fill kept the other axis.

Rows green on both (what must stay): DU3, DU5, DU7, DU10, YT5, SL2, SL6, SL7, UD2, UD4, WK3.
Rows that name a new proc (YT1, FO1 to FO5, SN1 to SN3, FD1, FD2) are red there by the missing
name; FD1's third word shows the strip unchanged.

## Rows, and how each was seen red

`tests/headless/test_wave_axis_undo_and_follow_1971.tcl`, registered in `hcases` and `dcases` of
`tests/run_regression.tcl`. Red was seen by running the same file on the unrepaired Tcl
(`before.tcl`, above), on both arms:

| rows | arm | red on the unrepaired Tcl | what it reads |
|---|---|---|---|
| DU1, DU2, DU4, DU6, DU8, DU9 | both | yes: the unit stayed (`dB`, `deg`) | the strips after a move or a paste on the model |
| DU3, DU5, DU7, DU10 | both | no (guards: the same unit, strips without a unit, the older rules of a log) | the same |
| YT2, YT4 (first half) | both | yes: `0.9 0.92` came back | the step of a run through `wviewer::replace_step_kind` |
| YT1, YT3, YT4 (second half) | both | yes, by the missing proc | the mark |
| YT5 | both | no (guard: a step that is not a run's) | |
| FO1 to FO5, SN1 to SN3 | both | yes, by the missing proc | the pure rules and the sentences |
| AM1 to AM4 | display | yes: depth `{0 0}` after the menu's choice, `u` took nothing | the axis menu's entry invoked, the keys `u` and `U`, what the strips show |
| SL1, SL3, SL4, SL5, SL8 | display | yes: the status line read `Plot: single` only | the label's text after each press |
| SL2, SL6, SL7 | display | no (the label fits; no word at a press that shows something) | |
| SL9 | display | yes: `{{2 0} ok {} 2 ok {} 1}`, no word (`km18-old-order.log`, where the suite ran on the unrepaired Tcl) | THE CURE THE SENTENCE NAMES, followed: after `press u again` the second `u` takes the strip `Add Graph` made, and the word goes |
| UD1, UD3 | display | yes: `{dB {}}` after the drag, `{dB deg}` after the paste | the unit token of each strip's rect after a drag (its three handlers) and a paste |
| UD2, UD4 | display | no (guards: ticks and windows stay; the command without its word) | |
| YD1, YD2 | display | yes: the stored Y came back, no word | the windows the rects show after `u` |
| YD3 | display | yes, by the mark (`-`); the typed range came back on both | |
| FD1, FD2 | display | yes: the strip stayed logarithmic (the act is a missing proc there) | the strips after `wviewer::run_follow` |
| FD3 | display | yes | the door: the last line of `ase::ui::auto_plot` (textual; the real door is row RK28 of `test_ase_replace_keeps_1765` and the user's form below) |
| WK1, WK2 | display | yes: two steps where three are walked | `u` until nothing changes, `U` until nothing changes, against the hand list |
| WK3 | display | no | nothing raised in the background |

Rows of other suites brought along (each stated the older rule): TK1, UN5 (two rows), UN6 of
`test_wave_empty_strip_and_undo_1945`; AD1, LG6 of `test_wave_axes_dialog_1927`; the list
`gx_must` of `test_wave_grid` (row GX4 counted one rebuild more: it made me fold the selection
in `wviewer::run_follow` before its rebuild, issue 0194); RK28 (Append, the last check) of
`test_ase_replace_keeps_1765`, which stated the card's "Today" (the strips that were there on
their linear X, 1 to 1e6, over an AC result) and now states the chosen rule (`{1 1 1}`, each on
0 to 6 decades).

## What was run, with the verdict lines

All through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private
tests/headless/run_suites.sh [--nogui]`, one suite at a time. Logs in `/home/analog/gbs15/R7/V/`.

| what | arm | verdict line | log |
|---|---|---|---|
| the new suite | no display | `PASS | test_wave_axis_undo_and_follow_1971 run 1/1  RESULT: ALL PASS (24 checks)` | `rerun3-nogui.log`, `last-nogui.log` |
| the new suite | display | `PASS | ... RESULT: ALL PASS (50 checks)`, and `(51 checks)` with row SL9 | `rerun3-disp.log`, `last-disp.log` |
| the new suite at `AUDIT_SCREEN=1366x768x24 AUDIT_WM=openbox` | display | `PASS | ... RESULT: ALL PASS (50 checks)` (before the sentences were shortened at 18:04) | `rerun1-1366.log` |
| the new suite with `--logdir` | display | `PASS | ... RESULT: ALL PASS (50 checks)` (the same) | `rerun1-logdir.log` |
| the new suite on the unrepaired Tcl | both | `RESULT: 18 FAILED (6 passed)` without a display, `RESULT: 37 FAILED (13 passed)` with one | `before-nogui.log`, `before-disp.log` |
| the family, first run: every registered `test_wave_*` but `test_wave_markers`, and `test_ase_replace_keeps_1765`, `test_ase_plot_outputs`, `test_ase_plot_difference_1727`, `test_calc_scratch_reuse`, `test_ase_outputs_eval`, `test_ase_current_repair` | no display | `RESULT: 49/52 runs passed (1 skipped)`: red were AD1, LG6 (`test_wave_axes_dialog_1927`), TK1, UN5, UN6 (`test_wave_empty_strip_and_undo_1945`), GX4 (`test_wave_grid`): the rows brought along; rerun `RESULT: 4/4 runs passed` | `family-nogui.log`, `fix3-nogui.log` |
| the same list | display | `RESULT: 50/53 runs passed`: `test_wave_viewer` KM18 (green in the rerun of five suites, 535 checks; see below), `test_ase_replace_keeps_1765` RK28 (the card; brought along; rerun `ALL PASS (274 checks)`), `test_ase_plot_outputs` `TIMEOUT (after 200s)` | `family-disp.log`, `rerun1-disp.log` |
| `test_ase_plot_outputs` | display | `TIMEOUT` again after 400 s under a load average of 34; run directly with its output kept: `RESULT: ALL PASS (295 checks)` after about five and a half minutes (rerun as COMMON.md, point 22, says) | `rerun1-plotout.log`, `plotout-new.log` |
| `test_wave_empty_strip_and_undo_1945` | display | passed in the family run (70 checks), `TIMEOUT (after 200s)` in a rerun under a load average of 36, then `RESULT: ALL PASS (70 checks)` with `SUITE_TIMEOUT=600` | `rerun1-disp.log`, `rerun2-1945-disp.log` |
| the fences: `test_issue_stamp`, `test_home_isolation`, `test_startup_quiz`, `test_ase_saved_results_1705`, `test_registered_banner_1626`, and the new suite, `test_wave_axis_menu`, `test_wave_viewer`, `test_ase_replace_keeps_1765` | no display | `RESULT: 9/9 runs passed` (after the last edit of the code) | `fences-nogui.log` |
| THE WHOLE FAMILY AGAIN ON THE LAST STATE OF THE CODE (after the last edit, 18:04) | no display | `RESULT: 52/52 runs passed (1 skipped)` | `final-nogui.log` |
| the same, `SUITE_TIMEOUT=600` | display | `RESULT: 52/53 runs passed`: `test_wave_viewer` KM18 red again (see below); `test_ase_plot_outputs` and `test_wave_empty_strip_and_undo_1945` pass | `final-disp.log` |
| the same order through `test_wave_viewer` ON THE UNREPAIRED TCL (`XSCHEM_SHAREDIR=oldsrc`) | display | `FAIL | test_wave_viewer run 44/44 RESULT: 1 FAILED (534 passed)`: KM18 red there too, the same value | `km18-old-order.log` |
| the new suite, last state (row SL9 added at 18:11) | both | `ALL PASS (24 checks)` without a display, `ALL PASS (51 checks)` with one | `last-nogui.log`, `last-disp.log` |

`test_hist_hand_add`, which the brief names "if registered", is not a file of this tree.
`test_wave_markers` was not run (it times out on every arm, older). `tclsh
tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

## The user's form

`/home/analog/gbs15/R7/V/start.sh <new|old> test_ac u7.tcl` (the sixth round's method, copied):
the user's start line `./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch`
from the copy's root on a private Xvfb (1920x1080, openbox), a throwaway HOME with a COPY of
`~/.xschem` and `~/.spiceinit` (`set num_threads=2` there), Tools > `Launch ASE-L`, Session >
`Load State`, `ngspice_state1`, `Netlist and Run`; menus invoked, the keys `u` and `U` generated
on the plot once it holds the keyboard. `old` is the same binary with the Tcl of `ec5d5d852` as
share directory (`oldsrc/`). The transient is switched off and on in memory; nothing is saved.
Records: `logs/u7_old.out`, `logs/u7_new.out` (the last state of the code; `u7_new_first.out`
is the drive before the sentences were shortened, the same strips line for line).

| step | the Tcl of `ec5d5d852` | now |
|---|---|---|
| two strips added, a trace computed from `out` put on the first by hand; the first AC run | that strip: `X 1 .. 1e+12 logx=0` | `X 0 .. 12 logx=1`, as the run's strip |
| `u` (the run's step; depth `3 0` to `2 1` on both) | the same picture; status line `Plot: single` | the same picture; `Plot: single    u took the step of a run's plot: nothing new to see; press u again` |
| `U` | `Plot: single` | `Plot: single    U took a step that shows nothing new; nothing more to redo` |
| a second AC run, `u`, the pointer moved | `Plot: single    x: ...    y: ...` | the sentence stands, the readout behind it (881 pixels asked) |
| `U`, `U` again (nothing to take) | nothing said | `U took a step ...`, then `U: nothing to redo` |
| the axis menu of strip 0, `Linear X` | depth stays `4 0`; `u` takes the run's step instead | depth `5 0`, the word goes; `u`: Log X and `X 0 .. 12` back (`4 1`); `U`: linear; `u`: logarithmic |
| a `dB` trace and a phase trace on two strips by hand, the phase trace moved onto the `dB` strip | that strip still reads `dB` | no unit; `u`: `dB` and `deg` back; `U`: no unit |
| a transient run | the strips by hand: one linear, the mixed one stays `X -12 .. -7 logx=1` | all linear on `0 .. 1e-07` |
| Graph > `Add Graph`, `Delete Empty Strips` (the strips store their windows), the AC run, `u` | the run's strip: `Y 0.9 .. 0.92` under the AC curves | `Y 0.31 .. 110`, fitted as before the press; the sentence |
| Graph > `New SubWin`, a transient run (it lands in the new subwindow; no undo step, depth the same on both) | the first subwindow's `out minus`: `X -12 .. -7 logx=1` | `X 0 .. 1e-07 logx=0` |

The depths walk a hand list: each edit one step, each run's plot under Replace one step, the
follow none (`0 0`, two `Add Graph` and the AC run `3 0`, ..., `11 0` after the second AC run of
the stored-Y steps, `12 0` after `New SubWin` and the run). "Until nothing changes" was walked
on the fixture (row WK1), not in this drive.

Seen in both records, not this item's: the strip of the trace computed by hand shows
`Y 0 .. 0.01` after the AC run. And the record's last line prints `::errorInfo`, which holds a
trace some `catch` had taken (`sky130_display_fet_params`, `No raw file loaded`), the same on
the unrepaired Tcl; the drive armed no spy for background errors (the suite does: row WK3).
The simulator's thread count was not read with `ps`; each run took about two seconds.

## What changed that nobody asked for (against the Tcl of `ec5d5d852`)

1. The axis menu's choice writes a line to the session's log (`wviewer::set_axis_scale ...`). It
   wrote none before. Decision 1.
2. A strip whose Y the user typed carries one more key, `ytyped`, in the model, in the undo
   steps and in a saved state (the road of `xkindby`, issue 1945). A build before this one
   carries a key it does not know (measured for `xkindby` in the sixth round, NOT measured again
   for `ytyped`).
3. `u` of a run's step no longer brings back a Y window the strip stored from a ZOOM (a box
   zoom, then a split, a move, a delete or `Delete Empty Strips`, then the run). Before, that
   window came back. Decision 2.
4. Under destination Append, the strips that were in the viewer before a finished AC run turn
   logarithmic with the run's strip (row RK28). That is the card; it is the picture of the
   destination the sixth round did not look at.
5. `u` with nothing to undo now writes on the status line as well as in the Command window.
6. `wviewer::land_born` answers 3 where it answered 0 (a strip that holds a trace, rule 2).
   Its other callers (`wviewer::split_strip`'s and `wviewer::move_trace_to_new_strip`'s use of
   an existing strip) hand it empty strips only: read in the code, not driven.

## States beside the item

- **No display**: every rule runs on the model (24 rows); `wviewer::status_note` and
  `wviewer::run_follow` return without a window. The family's suites pass without a display.
- **1366x768 under openbox**: the new suite passes whole; SL2 reads the label's asked width
  against its width there.
- **The action log on** (`run_suites.sh --logdir`): the new suite passes whole (AM2 counts log
  lines through a spy on `wviewer::log_action`).
- **Two subwindows**: FO3 (the model), and the user's form (b) below.
- **Two analyses in view** (a trace kept on an earlier run beside the result): FO4, on the model.
- **A strip in another unit / without a unit / digital**: DU5, DU6.
- **A state or a log written before**: DU7, DU10, UD4 (the command without its word; the paste
  line without its kinds). A state saved before: a typed Y there has no mark (Limits).
- **Shared X Axis on**: the axis menu's choice under Shared X was not driven here (the
  targets are `wviewer::axis_scale_targets`' as before; the undo point holds every strip).
- **A second viewer tab** (second pass): FD4, FD5 and the user's form.
- **Not tried**: a campaign under way, `Re-run Point` under way, a second ASE-L session
  window, Results > display of a saved result. A run that fails and a run stopped by hand:
  driven in the second pass (no plot, nothing changes). The follow runs once per plot of
  ASE-L's, per session key.

## Decisions that are the user's

1. **The axis menu's choice is a line of the session's log.** Chosen so that a log given again
   counts the steps the session had. The alternative: no line, as before.
2. **What counts as typed**: Graph > `Axes...` and the command `wviewer::axes_apply`. A zoom by
   hand is not typed, also when a later fold stored it. The alternative: a zoom counts.
3. (WITHDRAWN in the second pass by the user's ruling: the plot button's plot makes the strips
   follow too. Still not followed: a reload in the viewer, a results file picked by hand, a
   press of the plot button that reads no new data.)
4. **A strip that follows keeps its Y window and unit.** The alternative: fitted.
5. **The follow is no undo step of its own.**
6. **A log written by the sixth round's build** (`kind2`) replays with the unit dropped where
   that build kept it; a log from before issue 1945 replays as it did. The alternative: a new
   word.
7. (SETTLED in the closing pass: a split of a strip of mixed units gives each strip its
   trace's own unit.)
8. **The sentence is not timed and is not written to the Command window** (the Command window
   keeps its older line for nothing to take).
9. **The stored-Y rule holds for every run's step**, also a run of the same analysis.

## New defects met beside the item (not cured)

- `test_ase_plot_outputs` needs about five and a half minutes on the display arm when the load
  average is above 30 (it reads a results file of 20509 points again and again); `run_suites.sh`
  gives it 200 s. It passed whole when given the time (`plotout-new.log`). Older: the sixth
  round's logs hold the same timeout once.
- **`test_wave_viewer` row KM18 is red when the suite is the 44th of one `run_suites.sh` call on
  the display arm** (both family runs, the same value: after the open that only raises, the
  window under the pointer reads empty where the row expects the main canvas), and green when
  it is the 5th of five (`rerun1-disp.log`, 535 checks). It is red the same way on the
  unrepaired Tcl in the same order (`km18-old-order.log`), so the product change of this item
  does not make it. What makes it was not found: the suites of one call share one private
  Xvfb, and the row depends on where a window raised lands under the pointer. Whether the full
  regression's display lane meets it is not measured (I may not run it). Not on this item's
  path; for the driver to watch in the one full regression.

## Files

```
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M src/wave_viewer.tcl
 M tests/headless/test_ase_replace_keeps_1765.tcl
 M tests/headless/test_wave_axes_dialog_1927.tcl
 M tests/headless/test_wave_empty_strip_and_undo_1945.tcl
 M tests/headless/test_wave_grid.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1971-waveform-viewer-axis-menu-undo-a-press-that-shows-nothing-units-typed-y-and-the-strips-a-run-leaves.md
?? doc/claude/left_1915_batch/receipts/R7-V-fix.md
?? tests/headless/test_wave_axis_undo_and_follow_1971.tcl
```

(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy before this item.) The
quiz: five questions, `wv-axis-menu-is-undo-step`, `wv-undo-that-shows-nothing-says-so`,
`wv-undo-brings-back-only-a-typed-y` (topic Waveform viewer undo),
`wv-strip-drops-unit-for-other-unit` (Waveform viewer axes),
`wv-strip-a-run-leaves-follows-the-axis` (Waveform viewer strips, a new topic). No existing
question became wrong (`wv-undo-after-run` says a typed Y range comes back: still so).
Issue number 1971 is used; `NUMBERING.md` is not edited. Nothing is committed. The two
throwaway homes of the drives (copies of `~/.xschem`) are removed from the probe folder.

## What is left

- All five cards are built at every door they name and driven in the user's form. Nothing of a
  card is half built. After the second pass: M1 to M4, L1 to L3 and L5 of the second reader
  are repaired; L4 is done for a stopped and a failed run and NOT for a saved result's display,
  a campaign's point and `Re-run Point`; `Split Strip` and `Delete Trace` settle the units
  since the closing pass; the plot button with no output ticked
  reads a result and makes no strip follow (Open 3, read in the code).
- Not driven: the axis menu under Shared X Axis; a drag of several traces on the real viewer
  (on the model: DU8); `u` pressed until nothing changes in the user's form (on the fixture:
  WK1); the item at 1366x768 in the user's form (the suite ran there).
- Not measured: a state saved by this build (the key `ytyped`) loaded by a build before it.
- The second reader should look first at decision 2 (a zoom is not typed) and decision 9.
