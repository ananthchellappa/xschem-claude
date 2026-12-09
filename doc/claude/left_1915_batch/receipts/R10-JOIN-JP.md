# R10-JOIN-JP: the Waveform Viewer, where items P, S and V meet (F touches the legend and the table)

Join `J_PSV (+F)` of the tenth round. Issues joined: 2064 (P: the other doors onto another
result), 2072 and 2071 (S: a plot under Append is an undo step; every unit a strip of its own),
2086, 2085, 2082, 2083 (V: the rule of the reload at `u`; the steps follow the view; Shared X;
a typed X), 2043 (F: a `+`/`-` of AC signals). Base `74e532de8`, copy `/home/analog/g10z2`,
scratch `/home/analog/gbs15/R10/JP/` (probes `jp1.tcl` to `jp4.tcl`, the wrapper `red.tcl`, logs).
9 December 2026.

## What met

1. **V's call of P's names at `u`** (`wviewer::step_rows`, called by `wviewer::history_step`
   after S's `if {$sn_plot} {…} else {…}` block). Read whole in the merged text:
   `wviewer::history_step`, `wviewer::step_rows`, `wviewer::reload`, `wviewer::door_undrawn`,
   `wviewer::undrawn`, `wviewer::undrawn_say`, `ase::ui::auto_plot`, `ase::ui::reload_undrawn`,
   `ase::ui::reload_refuse`, `ase::ui::reload_nocurve_why`, `ase::ui::plot_targets`,
   `ase::ui::plot_unknown_words`, `ase::ui::plot_params`. The order is the one both receipts
   write: `sr_was` before `wviewer::state_apply`, S's comment or live line, then
   `catch {wviewer::step_rows $token $sr_was}` at the proc's top level, outside both branches.
   It stands and works: nothing of it was changed.
2. **P's doors and V's `u`** (the reader's rows T, P, Q, R): measured right on the merged tree
   (`jp1.log`): at no press of `u` or Shift-u after a typed file, a Direct Plot or a Plot
   Difference does a row written for another analysis stand over the result in view.
3. **S's Append step and the rule that a row of another analysis is not drawn from the result
   in view: A FAULT, HIGH, CURED** (older by reading: nothing in the rows' path of
   `ase::ui::auto_plot` ever asked the reload's rule; not measured on a tree of before the
   round). A plot of the session's rows that reads another analysis under Append, New SubWin
   or New Win, or under Replace where the row's waveform is in another subwindow than the
   target, left the waveform of a ticked row written for the analysis of before on its strip:
   a transient row `trv` = `vt(lp)` stood over the AC magnitude (20 points `0.995037 ..
   0.447214`, the AC column of the file) under its own name, beside its Value cell `no curve`
   and the plot's line `ase: cannot auto-plot 'trv' (vt(lp)): Cannot plot vt(): the waveform
   viewer shows AC; tick the transient analysis and run to plot the transient rows`; the other
   way round the same (`jp2.log` A, `jp4_off.log`). V's rule took it out at the next `u`, not
   before.

## What I changed, by proc

- `ase::ui::plot_rows_out` (NEW, `src/ase_window.tcl`): the reload's own rule asked for a
  plot (`ase::ui::reload_refuse` first with nothing taken out, `wviewer::capture_live_view_state`,
  then the waveforms out and `wviewer::regenerate` with `wviewer::live_axes`, the sequence of
  `wviewer::door_undrawn`); it says nothing and drops the note for `ase::ui::reload_undrawn`,
  because the plot's own line has named each such row with its cure
  (`ase::ui::plot_targets`' `refused` and `ase::ui::reload_refuse` ask the same
  `ase::ui::plot_row_refusal` of the same ticked rows).
- `ase::ui::auto_plot`: ONE line, `if {$pread_} { catch {ase::ui::plot_rows_out $key $sim_t} }`,
  after the load has read and before the view is read and the destination's window half (so
  before the undo point of Replace and of S's Append step, as a Direct Plot takes the row out
  before its own). On a plot of the analysis already in view nothing is refused, nothing is
  folded and nothing is rebuilt.
- `src/startup_quiz_bank.tcl`: two proof clauses more on `wv-other-doors-say-a-row-with-no-curve`
  (the new call and the rule it asks). No new question.
- No C. Nothing of `src/wave_viewer.tcl`.

## The rows, and how each was seen red

Red runs: `/home/analog/gbs15/R10/JP/red.tcl`, a wrapper that makes ONE thing of the merged code
a no-op in the running xschem and then sources the suite (`JP_OFF=…`); the tree's files were
never changed for a red. Logs `JP/red_*.log`.

| row | suite, band | what it holds | how it was red |
|---|---|---|---|
| T | `test_wave_undo_row_rule_2086` V2086-5 | a transient typed in the bar, `u`: `acv` out, cell `no curve`, its line once (`ase: no curve for 'acv' (vf(lp)): … select a result that holds an AC analysis in Results > Select and press ~ to plot the AC rows`); Shift-u, `u`, Shift-u: out, no line; `lp` is the typed file's column (Python) | PINS. `JP_OFF=step_rows` (V's rule does nothing, as with the call taken out of `wviewer::history_step`): red, the row is in the viewer again at that `u` (item P's reader measured 60 points `0.25 .. 0.0766187` under it on P's copy) |
| P | same | the transient ticked alone, a Direct Plot; first `u`: the plot's net off, no line; SECOND `u`: `acv` out, line once (`… tick the AC analysis, untick the transient analysis and run to plot the AC rows`); Shift-u twice: nothing | PINS. `JP_OFF=step_rows`: red |
| Q | same | the same with a Plot Difference | PINS. `JP_OFF=step_rows`: red |
| R | same | the other way: `trv` = `vt(lp)`, the AC ticked alone, a Direct Plot, `u`, `u`: `trv` out, line once (`… the waveform viewer shows AC; tick the transient analysis and run to plot the transient rows`); `lp` is the AC magnitude of the file (Python) | PINS. `JP_OFF=step_rows`: red |
| the Append door, both ways (the cure; S's K3 and V's J3 meet here) | V2086-6 | a plot under Append that reads the other analysis with the row still ticked: its waveform out before the undo point, cell `no curve`, ONE line (the plot's), the step marked `replace`; the appended row is the file's column (Python); `u`: nothing of the row back, nothing said, the log a comment; Shift-u the same | RED BEFORE THE JOIN: `JP_OFF=rows_out` (the new line does nothing = the tree before): 6 rows red |
| the same door under New SubWin, New Win, Replace with the row in a second subwindow | V2086-6 | no strip of any tab holds `trv`; one line | RED BEFORE: `JP_OFF=rows_out`: 3 rows red |
| J1 (a step named a plot's), J2, K2, K3 | V2086-6 | AC plot with `acv`, Append on the same analysis (mark `plot`), Results > Select of the transient, Ctrl-R (the step keeps its name: V's `wviewer::step_follow`), `u`: appended rows off, linear X, `acv` not drawn, line once, cell; the log: S's COMMENT, no `wviewer::undo`, no line of the rule's own; the step on the other list keeps `plot`; Shift-u and `u` again: no line | PINS. `JP_OFF=step_rows`: red |
| J1 (a step marked a run's plot) | V2086-6 | the plot button twice under Replace with a strip added between; Ctrl-R onto the transient; `u` (comment) and `u` (live line): `acv` not drawn at either, said once at each; Shift-u twice: nothing | PINS. `JP_OFF=step_rows`: red |
| J1/K3 with `replace-live` | V2086-6 | the plot typed in the Command window (`wviewer::typed_live`); its `u` after the Ctrl-R: the live line `wviewer::undo`, the row out, line once | PINS. `JP_OFF=step_rows`: red |
| J4 | V2086-1 (both arms) | S's comment and live line both stand between `wviewer::state_apply` and the call of `wviewer::step_rows`, which is a statement of the proc's top level | PINS the merged text; not run red (V's own copy has no comment line there) |
| J5 | `test_wave_typed_x_kept_2083` V2083-6 | V2083-5's road with the destination Append (S's step, marked `replace`): the plain strip beside the user's strip is handed no window (whole sweep, stores none) at the plot, at `u` and at Shift-u; the user's strip keeps its kind and typed range; the run says `A has no data in the window shown, press f in the viewer to fit.` | PINS. `JP_OFF=r1a` (V's condition R1 (a) taken out of `wviewer::strips_follow` in the wrapper): red, the plain strip on `-9 .. -8` |
| J6 | `test_wave_sharedx_user_strip_2082` V2082-10 | Shared X, the user's first strip with a window; in the list a step `replace`, `plot`, `replace-live` and an ordinary one; Ctrl-R onto the AC result; `u` six times, Shift-u six times: every strip nobody set that holds a trace shows `0 .. 6` at every press | PINS. `JP_OFF=hist_follow` (V's rewrite of the steps does nothing): red, a strip on `1 .. 1e+06` |
| K5, F's row | `test_ac_real_difference_2043` CD12 (both arms) | TURNED with issue 2071 as F's receipt asked: the dB row's strip reads `dB` (`$gu ne {dB}`), the strips' units are `dB` and `deg` once each | `JP_OFF=units` (S's mark of a dB row made 0 in the wrapper): red, `a dB row on a strip that reads ''` |
| the fold of the new rebuild | `test_wave_grid` GX9 (both arms) | RESTATED from six to seven known `wviewer::regenerate $key` sites of `src/ase_window.tcl`, with the order legs of the new one (asked first with nothing out, fold, out, rebuild; called after the load has read and before the view and the undo point) | TURNED: with the join's new proc the row as it stood (six sites) is red by its count; not run red |
| K1, K4 | `test_append_plot_undo_2072` S2072-8, -9, -10 | as they are, with `wviewer::step_rows` in the path | not turned; they pass |

"Once" in these rows is per press that takes the row out: V's guard (a press that takes nothing
out and finds the rows with no data unchanged says nothing). A press that takes a row out says
the lines of the rows with no data too (the phase row's line beside `acv`'s at row T): V's rule
as built, issue 2086's Limits.

## The papers

- Issue 2086, the three places: (1) the quote in "What it does now" read as the code prints
  already (the base commit); (2) the first Limit ("after the reload") is replaced by the line
  P's receipt gives; (3) Open 2 is out, Open 3 is 2, the stamp says `open=2`. A paragraph
  "Where the round was joined" and the two new bands under Rows.
- Issue 2064: the Limit "`u` and a row taken out at a door" says what stands since the join;
  a paragraph for the fifth door; Open 7 (the confirm card below); stamp `open=7`.
- Issue 2072: one paragraph under "Where the plot put another analysis in view".

## The quiz

- `wv-reload-says-a-row-with-no-curve`: P's text is the one in the merged bank (`'no curve'`,
  proof `{ase: no curve for }`). Not changed.
- `ase-out-refused-row-says-what-to-write`: S's two clauses about `@m.xm1[id]` are KEPT. They
  are true of `ase::ui::plot_unknown_words`, whose two branches stay: row RC1 of
  `test_ase_plot_row_cure_2023` names them, the first is what a user meets if S's step cannot
  borrow the viewer's context (`ase::ui::plot_params` then hands the texts on as they are), and
  the second is live for a formula over the name (`ase::ui::plot_param_name` hands over a row
  that is the name alone). Row RC4 is S's text in the merged suite (no `idx4` line, `i(@…)`
  among the plotted): right against the merged code.
- `wv-other-doors-say-a-row-with-no-curve`: two clauses more (above).

## F's dead ends: none removed

| proc | who calls or names it |
|---|---|
| `ase::ui::value_cell` | `ase::ui::populate`, `ase::ui::refresh_output_values`; the proof of a quiz question; `ase_rows_lib.tcl`, the 2020, 2021 and 2023 suites |
| `ase::ui::plot_legend_name` | `ase::ui::auto_plot` and one more site of `src/ase_window.tcl`; two quiz proofs; rows of the 2020 suite |
| `ase::ui::mags_lines` | `ase::ui::auto_plot` (the call that cannot fire); row SM8 of `test_ac_sum_of_magnitudes_2019` calls it |
| `wviewer::name_cut` | `wviewer::legend_fit`; two quiz proofs; rows P2066-1 and of the 2020 suite |

Only the dead BRANCHES inside them could go (F's table), and `ase::ui::mags_lines` with its
call if row SM8 is turned: not done (a row names it). Token 55: `#define ATAN2D 55` is the only
define of that value among the tokens of `plot_raw_custom_data` in the merged `src/save.c`.

## What I ran (one process tree at a time, `nice -n 15 ionice -c 3`, `env -u DISPLAY AUDIT_DISPLAY=private`, the load read before every start)

- **Before any change**: the driver's run of the merged copy stood for the first run of every
  suite (all of P, S, V, F green on their arms there, the 2086 and 2021 suites after the base
  commit). Not repeated here. What I measured before changing anything: `jp1.tcl` (rows T, P,
  Q, R on the merged tree) and `jp2.tcl` (S's steps and the Append door), display arm.
- **After**: every suite of the picks of P (`1e72b9bc9`), S (`3e575986d`), V (`932813d68`),
  F (`7636e0d07`) once on each arm it is registered for, and `test_startup_quiz`,
  `test_issue_stamp`, `test_home_isolation`: 68 runs, **68 PASS**, no other verdict
  (`JP/final/verdicts.txt`). Checks, display / no display (`-`: not registered there):
  wave_grid 774/520; wave_other_doors_no_curve_2064 50/6; reload_row_with_no_curve_2021 63/19; append_plot_undo_2072 29/4; startup_quiz 648/563; ase_row_other_kind_cause_2067 15/8; wave_is_empty_names_saved_2063 10/5; wave_legend_cut_signal_2066 16/2; wave_one_point_said_2065 8/3; wave_reload_1766 43/8; ase_param_row_handover_2074 19/8; ase_plot_row_cure_2023 32/12; phase_own_strip_2022 45/24; row_legend_and_value_cell_2020 46/27; unit_own_strip_2071 43/31; wave_ac_axes 67/54; wave_log_strip_own_x_2073 14/5; wave_noise_log_x_2024 26/11; wave_overlay_la1780 801/167; wave_axes_dialog_1927 221/77; wave_axis_undo_and_follow_1971 68/30; wave_follow_at_reload_1987 36/5; wave_made_strip_x_2027 22/9; wave_sharedx_user_strip_2082 34/9; wave_typed_x_kept_2083 27/5; wave_undo_follows_view_2085 33/10; wave_undo_row_rule_2086 51/4; wave_y_zoom_at_follow_2084 18/4; ac_real_difference_2043 169/165; ac_sum_of_magnitudes_2019 61/61; calc_cross -/187; calc_engine -/335; calc_phase_unwrapped -/14; calc_plot 133/-; phase_rows_plot_1986 189/189; issue_stamp -/102; home_isolation -/123;
- `--logdir`: `test_wave_undo_row_rule_2086` PASS (51), `test_append_plot_undo_2072` PASS (31).
- The neighbours that drive the plot's destinations and are not of the four picks
  (`JP/final2/verdicts.txt`): `test_ase_plot` (display 161),
  `test_ase_plot_outputs` (295 / 131), `test_ase_replace_keeps_1765` (274 / 78),
  `test_ase_plot_difference_1727` (209 / 53), `test_wave_expr_reattach_1734` (76 / 35),
  `test_ase_persist` (172 / 64), `test_ase_window` (392 / 72), `test_ase_core` (no display
  696): 15 runs, 15 PASS.
- `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10z2`: `terminators: 2 (want 2)`,
  `hcases: 383`, `dcases: 335`, both last `headless/test_no_untitled_litter`, `dups=0`,
  `quiz: complete=1 questions=366`. `tclsh tests/headless/issue_stamp.tcl`:
  `ISSUE-STAMP: ok (0 problems)`.
- Probes: `jp3.tcl` (J5, J6), `jp4.tcl` and `jp5.tcl` with and without the cure (New SubWin, New
  Win, Replace with a second subwindow; a finished run's plot as the door). Red runs: `red.tcl` with `step_rows`, `rows_out` (the 2086 suite),
  `hist_follow` (2082), `r1a` (2083), `units` (2043).
- One build (`./configure`, one serial niced `make`, rc 0). No T1.

## What I did not reach

- No full regression (T1): the driver's.
- The first run of every suite before any change (above).
- The Append door's cure with a FINISHED RUN's plot as the door, in a row: the rows press the
  plot button (the same `ase::ui::auto_plot`, `why` `user`); V2083-6 drives a finished run under
  Append with a row that names no analysis. Measured by probe
  instead (`jp5.tcl`, `jp5.log`, and `jp5_off.log` with the new line a no-op): a finished run
  under Append, both ways: the row out, one line, `u` and Shift-u silent; without the line the
  row stays, drawn from the other analysis (20 points under `trv`, 101 under `acv`).
- A row whose waveform is on a tab that is NOT in front when the plot is pressed: not taken out
  (the rule looks at the tab shown: issue 2064's Limit and its Open 6, unchanged).
- The cure on a tree of before the round (whether the fault is older was read, not measured).
- The cards as typed at 1366x768 in the user's form: none rehearsed; C-JP1's steps are written
  from the rows' fixture, not from a run by hand.
- `doc/claude/TEST_LESSONS.md` not touched (six items of the round edited it). One trap met:
  a Tcl list whose only element is `#` prints as `{#}`, so a row that compares a list of
  markers against a literal must not use `#` as a marker (the rows use the word `comment`).

## Confirm cards

**C-JP1. A plot of the session's rows that reads another analysis takes the waveform of a
ticked row of the analysis of before out of the viewer (issue 2064, the fifth door).**
Measured before: under Append, New SubWin, New Win, and under Replace with the row in a second
subwindow, the row stayed drawn from the result the plot read under its own name, cell `no
curve`, beside the plot's line. Built: the waveform leaves the tab shown before the plot's undo
point; no second line. Steps for a look: a bench with a transient and an AC analysis; a row
`vt(<net>)` ticked, the transient ticked alone, run; destination Append; tick the AC analysis,
untick the transient, run. SEE: the row's waveform is gone from the strip, its cell reads `no
curve`, the Command window holds one line for it; `u` takes the appended rows off and brings
nothing of the row back.

## Open cards

**O-JP1. Under Append the row lands on a strip whose kind and range the user set, and the range
stays** (row V2083-6). Measured: the run's transient strip set to Log X and X `1n .. 10n` by
the user; an AC run under Append: both curves of that strip are outside the window shown, the
strip keeps the range, and the run says `A has no data in the window shown, press f in the
viewer to fit.`; under Replace the same strip is blanked and shows the sweep (issue 2083, R1
b). Options: (a) leave: the range is the user's, the line names the key (recommended: it is
issue 2082's rule for a strip the user set, and the data is right); (b) blank the range of the
strip an Append plot adds a row of another analysis to, as Replace does.

**O-JP2. A press of `u` that takes a row out says the lines of the rows with no data again**
(row T: the phase row's line beside the AC row's). V's rule as built (issue 2086, Limits);
named here because the other doors of issue 2064 say a row's line once per door. Options:
(a) leave (recommended: true at each press, as every Ctrl-R); (b) at `u` say only the rows
this press took out.

**O-JP3. The dead branches F left** (`ase::ui::value_cell`, `ase::ui::plot_legend_name`,
`ase::ui::mags_lines` with its call, `ase::ui::ac_mags_word`, the mark in bars of
`wviewer::name_cut`): each needs rows SM1, SM2, SM8 of the 2019 suite and two quiz proofs
turned. Recommended: a small item of its own, not a join's.
