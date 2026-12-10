# R11-S: AC rows and the Calculator (issues 2144 and 2145)

Item S of the eleventh round, builder's receipt. Copy `/home/analog/g11s` at the round's trunk
`6e40a7f86`; the code before the round `/home/analog/g11o` (read only); probes and logs
`/home/analog/gbs15/R11/S/`. Started 07:38:56, papers closed 08:15:37 (MST, 2026-12-10, by `date`).
The guard `ok_to_run.sh` never waited (no HOLD, load between 8 and 10 at every start).
**Repair pass 1** (the driver's rulings after the second reader): started 08:51:42, papers closed 09:39:11 (the limit was 09:41:42);
its record is the section "Repair pass 1" before `## Join`, and the sections Cards, Decisions,
COMMON point 76, Findings and Join are as they stand after it.

**Procs changed** (full names; no C function, no proc added, no argument list changed):

- `src/calculator.tcl`: `calc::meas_eval`, `calc::meas_apply`; in repair pass 1
  `calc::ix_meas_prep` (ONE argument list changed there: a second, optional parameter `{asword
  0}`; its three older call sites, in `calc::et_check_text` (two) and `calc::nest_plan_text`,
  pass one argument and read as before).
- `src/ase_window.tcl`: `ase::ui::value_cell`, `ase::ui::plot_legend_name`, `ase::ui::auto_plot`.
- `src/ase_window.tcl`, **removed**: `ase::ui::ac_mags_word` (it stood right above
  `ase::ui::viewer_rehand`) and `ase::ui::mags_lines` (it stood right after
  `ase::ui::plot_legend_name`). No file of `src/` names either any more (row S2144-1).
- `src/startup_quiz_bank.tcl`: one question added (`calc-measure-of-an-expression`, topic
  `ASE-L AC rows`), one proof line of `ase-out-ac-difference-is-of-signals` turned.
- Tests: `tests/headless/test_calc_meas_expr_arg_2145.tcl` (new, both lists),
  `tests/headless/test_ac_sum_of_magnitudes_2019.tcl` (three rows turned, band S2144 added),
  `tests/headless/test_ac_real_difference_2043.tcl` (ONE header comment line: the `Code` line named
  the removed proc), `tests/run_regression.tcl` (one line in each list, before
  `"headless/test_no_untitled_litter"`).
- Papers: issues 2144 and 2145 (both numbers used), this receipt; in repair pass 1 issue 2043
  (its Open 7 closed with a pointer to issue 2145, the stamp's count).

## What is built

### Issue 2145, card `measurement-with-an-expression-as-its-argument-is-refused-in-the-calculator-window` -> `fix`

**Today, measured first** (COMMON 24), three ways, all on the unrepaired Tcl:
1. Probe `p1.tcl` on the fixture: the window's road for `value(vf(lp)-vf(sq),1000)` answers
   `Cannot measure: unknown token 'v(lp)-v(sq)' (not an operator/function, number or raw
   variable).`; the row's reader answers `0.7071067811865472`.
2. The new suite on the starting commit: `red_nogui.out` and `red_gui.out` (before band ME7
   existed), `red3_nogui.out` with ME7 (the Tcl of the starting commit as a share directory,
   `before_src/`). `src/calculator.tcl` is byte for byte the same at `ce551a8a6` (the code of
   `/home/analog/g11o`) and at the trunk (`git diff --stat ce551a8a6 6e40a7f86 -- src/calculator.tcl`
   is empty), so a red on the starting commit is a red on the code before the round.
3. The card's own steps in the user's form, off screen at 1366x768, on the Tcl of before
   (`reh/logs/s0_before_1366.txt`): `vf(out)-vf(minus)` and Eval reads `= 0.68894553  (at the last
   point)`; `value(vf(out)-vf(minus),1e6)` and Eval says `Cannot measure: unknown token
   'v(out)-v(minus)' (not an operator/function, number or raw variable).` (cut in its middle on
   the line); the row's Value is `9.832986e+01`. The card's Today holds as written.

**The cause.** A row's road maps every expression argument of a measurement
(`calc::et_check_text` calls `calc::ix_meas_prep`, which calls `calc::ix_route` on each formal
`calc::ix_rpnkeys` names). The window's Eval (`calc::eval_click`) hands a measurement call to
`calc::meas_eval`, which called `calc::meas_prepare` alone: the arguments went on as typed. The
window's other checks already read the argument as a row does (`calc::uq_meas_exprs`, and
`calc::buf_route` for a measurement that is an operand of an expression: `value(...)*1` worked).

**The change** (the mapping is called, not copied):
- `calc::meas_eval`: after `calc::meas_prepare` (kept: its refusals and the typed arguments), it
  calls `calc::ix_meas_prep $m` inside a `catch` (a raise is the refusal `calc::et_msg internal`,
  as in `calc::et_check`), returns the mapping's sentence where it refuses, and puts the mapped
  arguments into the press's dict `$g` under `mvals`.
- `calc::meas_apply`: the verb is handed `mvals` where `$g` holds it, else `$vals` as before. The
  sentence (`calc::arg_provenance`) and the stack (`calc::stk_push`) keep `$vals` and `$src`: what
  was typed. No argument list changed (COMMON 26: the stand-ins for `calc::meas_in_token` in
  `test_calc_engnum` and `test_calc_quotes` are untouched and green).

**After, in the user's form at 1366x768** (`reh/logs/s1_now_1366.txt`, the card's steps typed:
their start line on a scratch workarea, Tools > `Launch ASE-L`, `Load State`, the run directory,
the transient unticked, the rows added through `Add Output`, Simulation > `Netlist and Run` with
the copy of the user's simulator at 2 threads, Tools > `Calculator`, `ClrBuf`, keys, `Eval`):

| typed in the buffer | Eval says | the row's Value |
|---|---|---|
| `vf(out)-vf(minus)` | `= 0.68894553  (at the last point)` | `wave` |
| `value(vf(out)-vf(minus),1e6)` | `value(vf(out)-vf(minus), x=1e6) = 98.32985609440333`, buffer `98.32985609440333`, the typed call on the stack | `9.832986e+01` |
| `value(db(vf(out)-vf(minus)),1e6)` | `... = 39.85370807146543` | `3.985371e+01` |
| `value(vf(out) vf(minus) -,1e6)` (postfix) | `... = 96.45566353654974` (the difference of the magnitudes, as before) | not a row there |
| `value(vf(nosuch)-vf(minus),1e6)` | `Cannot measure: unknown token 'vf(nosuch)' (not an operator/function, number or raw variable).` (it named `v(nosuch)-v(minus)` before) | not a row there |
| `value(vf(out)-,1e6)` (one word) | first build: `Cannot evaluate: '-' has no value after it.`; since repair pass 1, as before the round: `Cannot measure: unknown token 'v(out)-' (not an operator/function, number or raw variable).` | not a row there |
| `value(vf(out) - ,1e6)` (several words) | `Cannot evaluate: '-' has no value after it.` (before the round: `Cannot measure: '-' needs 2 operands and the expression supplies 1 before it.`) | not a row there |
| `cross(vf(out)-vf(minus), 0.5, 1, falling)` | `Cross: there is no 1st falling crossing of that level in this sweep.` (the verb's own answer; `unknown token` before) | not a row there |

**Repair pass 1 changed the rule for one word** (ruling R1; section "Repair pass 1" below): an
argument that is ONE WORD and that the row's reading refuses goes to the engine as typed, as
before the round. What this section says of the first build's refusals holds for an argument of
several words only.

A second computation of the fixture's figure (COMMON 66): at 1 kHz `lp` is at its corner,
`0.5-0.5j`, and `sq` is 1, so `|lp - sq| = |-0.5-0.5j| = 0.7071`; the difference of the two
magnitudes is `0.7071 - 1 = -0.2929`; rows ME2 hold both.

### Issue 2144, card `leftover-code-of-the-ninth-rounds-mark-for-a-difference-of-magnitudes` -> `item`

**Today, measured first.** `/usr/bin/grep -n` of the two procs' names over `src/` on the starting
commit: twelve lines of `src/ase_window.tcl` (definitions, three callers, comments) and one proof
line of the quiz bank; the same count in `/home/analog/g11o/src/ase_window.tcl`. Nothing else in
`src/` reached the two procs: FOUR of the five pieces are reached by nothing. **The fifth is
reached** (the card's Today is not right for it): `wviewer::name_cut` is called by
`wviewer::legend_fit` with whatever name a waveform has, and a state saved before issue 2043
restores a waveform whose row is gone under the name it stored, mark and all
(`ase::ui::viewer_rehand` takes the mark off only where the row is found). Row S2144-4 drives that
road; a row of `test_row_legend_and_value_cell_2020` holds the cut itself. So four pieces are
taken out and the fifth stays, with open card O-S1 (COMMON 24: no cure where the premise does not
hold).

**Taken out** (all in `src/ase_window.tcl`):
1. `ase::ui::ac_mags_word`, with its comment block;
2. in `ase::ui::value_cell`: the two branches that asked it, and the line `set ex ...` that served
   only them (lines named under Join);
3. in `ase::ui::plot_legend_name`: `set mark {}`, the `catch {set mark ...}` line, `&& $mark eq {}`
   and the `if {$mark ne {}}` line; the body is now two statements with the same answers;
4. `ase::ui::mags_lines`, and in `ase::ui::auto_plot` its call with the
   two lines that collected the rows drawn for it and the two comment lines above them.

**Turned with it** (the card's "three rows and two proofs"):

| what | old claim | new claim |
|---|---|---|
| `test_ac_sum_of_magnitudes_2019` SM1 (26 texts) | `ase::ui::ac_mags_word` answers `{}` for a text that adds or subtracts two AC signals | the legend's name of a row with that text (`ase::ui::plot_legend_name`) is the text alone |
| SM2 (21 texts) | `ase::ui::ac_mags_word` answers `{}` for the texts never marked | the same claim at the legend's name |
| SM8, last row | `ase::ui::mags_lines` answers none for six such rows and for a row that adds and subtracts | a plot with the row that adds and subtracts ticked as well: the Command window is told no line about magnitudes, the legend shows it under its name with no word in bars after any name |
| quiz `ase-out-ac-difference-is-of-signals`, proof | `[ase::ui::ac_mags_word {vf(out)-vf(minus)}] eq {}` | `[ase::ui::plot_legend_name {expr vf(out)-vf(minus)}] eq {vf(out)-vf(minus)}` |
| quiz, the second proof the card counted | `[wviewer::name_cut {vf(out)-vf(minus)} 13] eq {vf(ou...inus)}` in `wv-row-with-no-name-shows-its-expression` | NOT turned: the fifth piece stays, and the line holds with or without it |

How the turn was seen: the suite AS IT STOOD against the code without the pieces
(`turn_old2019_nogui.out`): 48 red, all of SM1 (26), SM2 (21) and the last row of SM8 (1), each
`invalid command name`; every other row green.

## Rows

**`tests/headless/test_calc_meas_expr_arg_2145.tcl`** (new; `hcases` and `dcases`; 21 checks
without a display, 29 with one, since repair pass 1; 17 and 23 at the first build). Red first on
the Tcl of the starting commit (= the code before the round for this file): `red3_nogui.out` 12
red of 17; `red_gui.out` (before ME7 and the last ME6 row existed) 14 red of 19; the suite as it
is now on that Tcl, display arm: `r1_before_gui.out`, 16 red of 29 (the 13 green there are the
controls and the rows that say "as before this issue"). Green on both arms and under `--logdir`
after.

| band | claim | red before |
|---|---|---|
| ME1 | every measurement of the catalogue that takes an expression (the list is derived, 25 today): from the window's arm the verb is handed what the row's road hands it | yes (handed as typed, all of them) |
| ME2 | figures: `value(vf(lp)-vf(sq),1000)`, `value(db(vf(lp)),1000)`, `value(1+vf(lp),1000)`, the postfix text: the window's arm = the row's Value; by hand 0.7071 and -0.2929; `ymax`, `cross`, `bandwidth` over an expression = the row's reader | yes (3 rows) |
| ME3 | an argument of several words that the row refuses before a read (a measurement inside the expression, an operand missing, an operator at the end): the row's sentence, the result not asked; ONE WORD the row refuses (two operators side by side, an operand missing, a measurement inside with no blank): handed to the engine as typed and refused in the engine's words, a row still refuses it; after a read (a signal not there, a frequency outside the sweep): the row's sentence, the signal named as typed | yes (4 rows red on the Tcl of before; the two one-word rows are green there and were RED on the first build: `r1_red_nogui.out`) |
| ME4 | the sentence names the expression as typed, nothing of the postfix; the stack keeps the typed call | yes (2 rows) |
| ME5 | a call over one signal, a postfix text, quoted names, a bare name, a device's parameter, a call of two expressions: the verb is handed what it was handed before | no (a control: green before and after) |
| ME6 (display) | the press: buffer, Eval button, the figure in the buffer = the row's Value, the row's cell in the session window, the status line, the stack; a signal not there: the row's sentence, the buffer kept; a bare name: refused by the rule that a signal names its analysis; since repair pass 1 two presses more: `value(1M, 1000)` answers `0.001` and `value(lp-, 1000)` is refused in the engine's words, both as before the round (green on the Tcl of before) | yes (4 rows; the fixture row and the bare-name row are controls) |
| ME7 | a results file made in scratch (nets `in+`, `in-`, `x.y+`, `q[2]-`, `a(b)`, `out`; five points): inside `vt( )` both places read 3, 8, -5; ONE WORD THAT A ROW REFUSES reads in the window what it read before the round: `value(in+, 2m)` 3, `in-` 8, `x.y+` 22, `q[2]-` 32, `a(b)` 42, `1M` 0.001, `0x10` 16, `1_0` 1, `1k5` 1000, each handed as typed, each still refused by a row; `value(2*vt(out), 2m)` reads 204 and `value(1+vt(out), 2m)` 103 in both places, `value(2*vt(nosuch), 2m)` is refused naming the signal | the difference row and the row of `2*vt(out)`: red on the Tcl of before (it read 2 and 1 there); the two one-word rows: green on the Tcl of before, RED on the first build (`r1_red_nogui.out`: 5 red of 21, these two and ME3's two) |

`skip:` lines: without a display `skip: ME6 the Eval press in the Calculator window needs a
display`. None on the display arm or under `--logdir`. No row reads the session log; no poll and
no timer in the suite (COMMON 55: read, none to check); the stand-ins for the loan are restored
at the end of each band.

**`tests/headless/test_ac_sum_of_magnitudes_2019.tcl`**: 66 checks on every arm (it was 61).
SM1, SM2, SM8 as above. New band **S2144**:

| row | claim | red before |
|---|---|---|
| S2144-1 (2 checks) | the sources are found; the two procs are not defined and no file of `src/` (`*.tcl`, `*.c`, `*.h`, `*.awk`) names either | yes on the Tcl of the starting commit (`red_s2144_nogui.out`: both defined); the file half by `grep` on the starting commit and on `/home/analog/g11o` |
| S2144-2 | the bodies of `ase::ui::value_cell` and `ase::ui::plot_legend_name` hold no `$m` or `$mark` | yes (same log) |
| S2144-3 | the legend's name is what it was: `{}` for a plain name, the name with a blank, the expression | no (a control) |
| S2144-4 | the piece that stays: an old state's waveform whose row is gone keeps its stored name with the mark, and the legend's cut keeps the mark whole | no (a pin of what is kept; it turns with O-S1 b) |

## What I ran (one process tree at a time, each start behind the guard, `nice -n 15 ionice -c 3`, `env -u DISPLAY AUDIT_DISPLAY=private`)

Verdict lines are in the logs named; a count is the suite's own `RESULT: ALL PASS (n checks)`.

**The family and the suites from the grep, on the arms each is registered for** (the lists
`fam_h.txt` and `fam_d.txt` are read off `tests/run_regression.tcl`; run once after the build,
`fam_nogui.out` and `fam_gui.out`, and once more on the final files, `final_nogui.out` and
`final_gui.out`; the figures below are the final run's): 19 of 19 green without a display, 20 of 20 green with one.

| suite | `--nogui` | display |
|---|---|---|
| `test_ac_real_difference_2043` | PASS 165 | PASS 169 |
| `test_ac_sum_of_magnitudes_2019` | PASS 66 | PASS 66 |
| `test_phase_rows_plot_1986` | PASS 189 | PASS 189 |
| `test_row_legend_and_value_cell_2020` | PASS 27 | PASS 46 |
| `test_startup_quiz` | PASS 598 | PASS 683 |
| `test_calc_measure` | PASS 507 | not registered there |
| `test_calc_eval_text` | PASS 109 | not registered there |
| `test_calc_engine` | PASS 335 | not registered there |
| `test_calc_buffer` | not registered there | PASS 131 |
| `test_calc_refusal_ciw` | not registered there | PASS 28 |
| `test_calc_analysis_tokens` | PASS 107 | PASS 112 |
| `test_calc_meas_expr_arg_2145` | PASS 17 | PASS 23 |
| `test_calc_engnum` | PASS 20 | PASS 25 |
| `test_calc_quotes` | PASS 22 | PASS 27 |
| `test_calc_pick` | not registered there | PASS 177 |
| `test_calc_skeleton` | not registered there | PASS 630 |
| `test_calc_wave_dest` | PASS 125 | not registered there |
| `test_calc_widgets` | not registered there | PASS 271 |
| `test_ase_plot_outputs` | PASS 131 | PASS 295 |
| `test_ase_meas_in_measures_1768` | PASS 122 | PASS 189 |
| `test_ase_plot_row_cure_2023` | PASS 12 | PASS 32 |
| `test_plot_no_row_cells_2137` | PASS 8 | PASS 22 |
| `test_reload_row_with_no_curve_2021` | PASS 19 | PASS 63 |
| `test_wave_legend_cut_signal_2066` | PASS 2 | PASS 16 |

The `skip:` lines of the final runs (COMMON 75): seven without a display, each naming rows that
need one (CD11 of `test_ac_real_difference_2043`; LG6, LG7, LG9, LG11 and VC7 of
`test_row_legend_and_value_cell_2020`; ME6 of the new suite; RC4 to RC11 of
`test_ase_plot_row_cure_2023`; C2137-5 to C2137-9; RN4 to RN20 in part of
`test_reload_row_with_no_curve_2021`; P2066-2 and P2066-3); every one of those suites ran on the
display arm too, where no suite printed a `skip:`. None under `--logdir`.

**The suites I added or changed, on three arms** (`last_nogui.out`, `last_gui.out`,
`last_logdir.out`):

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_calc_meas_expr_arg_2145` | PASS 17 (`skip: ME6 ... needs a display`) | PASS 23 | PASS 23 |
| `test_ac_sum_of_magnitudes_2019` | PASS 66 | PASS 66 | PASS 66 |
| `test_calc_refusal_ciw` (reads what the Command window is told; display only) | not registered there | PASS 28 | PASS 30 |

**The fences, the last step** (`last_nogui.out`, `last_fence_gui.out`; the six of the `--nogui`
column once more after the last edit of the papers, `fence_last_nogui.out`: 6 of 6 green, the
same counts):

| suite | `--nogui` | display |
|---|---|---|
| `test_startup_quiz` | PASS 598 | PASS 683 |
| `test_issue_stamp` | PASS 102 | PASS 102 |
| `test_home_isolation` | PASS 123 | PASS 123 |
| `test_no_untitled_litter` | PASS 21 (`skip: G1 ... not started by` the whole run) | PASS 21 (the same `skip:`) |
| `test_ase_saved_results_1705` | PASS 79 | not run |
| `test_registered_banner_1626` | PASS 10 | not run |

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
`echo 'puts [info complete [read [open src/startup_quiz_bank.tcl]]]' | tclsh`: 1.

**What was red before, and where.** Nothing of the family was red on the starting commit by my
runs: I did not run the family on the unchanged copy, the driver's `drv_trunk1.txt` is that run.
Red on the Tcl of the starting commit, by my runs: the new suite (above), and S2144-1 and S2144-2.
Every one of those is red on the code before the round too: `src/calculator.tcl` is the same
file there, and the two procs and the branches are in `/home/analog/g11o/src/ase_window.tcl`
(grep). No suite timed out; none was rerun for a load.

Not run: the whole regression (the driver's). Every other registered suite of
`src/ase_window.tcl`, `src/calculator.tcl` and `src/startup_quiz_bank.tcl`: what ran is the
family the brief names, the suites from the grep below, and the fences. `test_wave_grid`,
`test_ase_simchoice_1395`, `test_fluid_capture_1817`: not run (`src/wave_viewer.tcl` is not
touched, no stand-in simulator, no C). The rehearsal at 1920x1080 (1366x768 only).
The form of a function of the Functions panel and the buffer's undo after the figure are held
by a probe (`p6.tcl`), not by a row of the new suite.

The suites from a grep (COMMON 68), beside the family the brief names: for `calc::meas_eval`,
`calc::meas_apply`, `calc::meas_in_token`: `test_calc_engnum`, `test_calc_quotes`,
`test_calc_pick`, `test_calc_skeleton`, `test_calc_wave_dest`, `test_calc_widgets`,
`test_ase_plot_outputs`; for `ase::ui::value_cell`, `ase::ui::plot_legend_name` and the removed
names: `test_ase_meas_in_measures_1768`, `test_ase_plot_row_cure_2023`,
`test_plot_no_row_cells_2137`, `test_reload_row_with_no_curve_2021`,
`test_wave_legend_cut_signal_2066`. No suite pinned the old refusal of the window.

### Repair pass 1

Rulings `/home/analog/gbs15/R11/rulings11_S1.md` (R1 to R6), the second reader's report
`/home/analog/gbs15/driver/verify11_S.md`. Start 08:51:42 MST by `date`, 2026-12-10.

**R1, built.** `src/calculator.tcl`: `calc::ix_meas_prep {m {asword 0}}` and, in
`calc::meas_eval`, the call `calc::ix_meas_prep $m 1` (the hunks are spelled under Join). With
`asword` an expression argument that is ONE WORD (`![regexp {\s} [string trim $v]]`) and that
the mapping refuses (`calc::ix_route` says `refuse`, or an expression with a measurement inside)
is kept as typed; an argument the mapping accepts is translated either way; a refused argument
of several words keeps the row's sentence; a row calls the mapping with one argument and
refuses as before.

Rows first, RED on the copy as it was (the first build): `r1_red_nogui.out`, 5 red of 21: the
two one-word rows of ME3, the two one-word rows of ME7, and the row of `2*vt(out)` (that one
red by my expected text only, `204.0` for `204`; corrected, it is green on the first build
too, as it must be: the cure is the item's, not the repair's). After the change:
`r1_green_nogui.out` 21 of 21, `r1_green_gui.out` 29 of 29. The suite as it is now on the Tcl of
before the round, display arm (`r1_before_gui.out`): 16 red, 13 green; green there are the
controls and every row that says "as before this issue" (ME3's two one-word rows, ME7's two
one-word rows, ME6's presses of `value(1M, 1000)` and `value(lp-, 1000)`); red there are the
card's rows and the row of `2*vt(out)` (it read `{2 204} {1 103}`: the window 2 and 1, the row
204 and 103).

**The thirteen texts of the second reader's table** (their probes `t1.tcl` and `t2.tcl` run on
the repaired copy, `t1_s2.log` and `t2_s2.log`; compared with their logs of the code before the
round by `cmp2.py`, 817 texts): each reads the figure it read on `/home/analog/g11o`.

| text | before the round | first build | now |
|---|---|---|---|
| `value(in+, 2m)` (simulated file, twice) | -4.6830130953981475e-7 | refused | -4.6830130953981475e-7 |
| `value(in-, 2m)` (simulated file) | -1.8730373052659732e-6 | refused | -1.8730373052659732e-6 |
| `value(in+, 2m)` | 12 | refused | 12 |
| `value(in-, 2m)` | 22 | refused | 22 |
| `value(x.y+, 2m)` | 162 | refused | 162 |
| `value(q[2]-, 2m)` | 182 | refused | 182 |
| `value(a(b), 2m)` | 262 | refused | 262 |
| `value(1M, 2m)` | 0.001 | refused | 0.001 |
| `value(0x10, 2m)` | 16 | refused | 16 |
| `value(1_0, 2m)` | 1 | refused | 1 |
| `value(1k5, 2m)` | 1000 | refused | 1000 |
| `value(2*vt(nosuch), 2m)` (the tenth line of the table: the row's reading ACCEPTS it) | 2 | refused | refused, naming `vt(nosuch)` (stays) |

Of the 817 texts, window before the round against window now: 603 the same, 153 refused before
and a figure now, 8 a wrong figure before and the right one now (below), 52 another refusal
sentence, 1 a figure before and refused now (`value(2*vt(nosuch), 2m)`, which read 2). No text
that read a RIGHT figure before reads another or is refused.

In the real window on the bench `test_ac`, AC result in view, at 1366x768, before the round
(`reh/logs/s3_before_1366.txt`) and now (`reh/logs/s2_now_1366.txt`), typed and `Eval`:
`value(1M, 1e6)` says `value(1M, x=1e6) = 0.001` both times; `value(1k5, 1e6)` `... = 1000.0`
both times; `value(vf(out)-,1e6)` `Cannot measure: unknown token 'v(out)-' (not an
operator/function, number or raw variable).` both times; `value(in+, 2m)` and `value(out-, 1e6)`
(no such nets on that bench) `Cannot measure: unknown token 'in+' ...` and `... 'out-' ...`
both times. Nothing new or changed in the tree's `sky130A` and no autosave file after either
run.

**R2, not built; the row for what the item cured.** ME7's last row: `value(2*vt(out), 2m)` reads
204 and `value(1+vt(out), 2m)` 103 in the window's arm and as a row; on the Tcl of before the
window's arm read 2 and 1 (red there). The eight texts of the reader's tables whose figure went
from wrong to right: `value(2*vt(out), 2m)` (2.0, now -0.9998996661671532 on the simulated file;
2, now 224 on the other), `value(0.5*time, 2m)` (0.5, now 0.001), `value(1+vf(out), X)` for
five spellings of X (1.0, now 1.581138830060035 at 1 kHz and 1.000001499997375 at 1 MHz). In
the real window on `test_ac` (the probe put the text into the buffer: its keys have no star)
`value(2*vf(out), 1e6)` and `Eval` said `value(2*vf(out), x=1e6) = 2.0` before the round and
says `... = 194.91132707309947` now, twice the 97.45566353654974 of `value(vf(out), 1e6)`.
Card O-S4 holds what is still alive (inside a postfix text).

**R3, papers.** Issue 2043: Open 7 is closed there with a pointer to issue 2145, the sentence of
item 9 that named it says so, the stamp reads `open=6`; `tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`. The quiz question `calc-measure-of-an-expression`: its `why`
reads "for a text that names its analysis the same text gives the same figure in both places";
nothing in it about a device's parameter. The ledger: read with `bash` (COMMON point 76
below).

**R4, the family from a grep of every proc changed** (`fam_grep.txt`: the suites of
`tests/headless` that name `ase::ui::value_cell` (6), `ase::ui::plot_legend_name` (3),
`ase::ui::auto_plot` (30), `calc::meas_eval` (6), `calc::meas_apply` (6), `calc::ix_meas_prep`
(1), `calc::meas_in_token` (5)). All of them are in the runs below, each on the arms it is
registered for (`reg.txt`). The 30 that name `ase::ui::auto_plot`: ten were in my family
already; the second reader's twenty (of which `test_replace_plot_step_2140` is P's and
`test_ase_outputs_eval` is registered without a display only) ran their display arm here; two
more that the grep finds and neither of us had run, `test_wave_overlay_latest_1780` and
`test_wave_reload_1766`, ran on both arms.

**R5, card C-S1.** Run as typed at 1366x768 once more (`reh/logs/s2_now_1366.txt`). The pane
lists the row as `value(vf(out)-vf(minu...` and its Value cell shows `98.33`, read from the
pane's own cell and from the picture `reh/shots/s2_s7_asel_on_top.png` (where the Name column
shows `value(vf(out)-v`). With the Calculator window on top (it stood at `656x680+709+52`) its
rectangle lies over the cell (`121x24+775+634`) and the cell cannot be read; after the ASE-L
window is brought to the front it can. The probe brought it to the front with `raise`, which
is what a click on its title bar does under the window manager; it did not click. The card's
steps say so.

**R6, Limits.** Issue 2145's Limits name, one line each: the bare names that slip the rule "a
signal names its analysis"; `vt(a:b)` reading `a.b`; the two sentences; the five seconds over a
million points (the reader's measurement; my run of their `t2.tcl` ends with the same section).

**The runs of this pass** (the code as hashed in `/home/analog/gbs15/R11/S/rp1.md5`, taken
before the first of them and checked again after; one process tree at a time: `chain1.sh` ran
the rehearsal twice and the reader's two table probes, then stood in the guard from 09:08 to
09:17 with the load at 27 to 29 (not mine), where I stopped it with TaskStop while it slept and
started the same stages in the order of what the pass touched, `chain3.sh` (stages p1 to p3;
the guard waited 180 s before p1 and 180 s before p2) and `chain4.sh` (R4's display arms
first); the figures are checks passed, no red unless said):

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_calc_meas_expr_arg_2145` | 21 | 29 | 29 |
| `test_ac_sum_of_magnitudes_2019` | 66 | 66 | 66 |
| `test_ac_real_difference_2043` | 165 | 169 | 169 |
| `test_startup_quiz` | 598 | 683 | 683 |
| `test_calc_measure` | 507 | - | - |
| `test_calc_eval_text` | 109 | - | - |
| `test_calc_engine` | 335 | - | - |
| `test_calc_analysis_tokens` | 107 | 112 | - |
| `test_calc_engnum` | 20 | 25 | 25 |
| `test_calc_quotes` | 22 | 27 | 27 |
| `test_calc_wave_dest` | 125 | - | - |
| `test_plot_no_row_cells_2137` | 8 | 22 | 22 |
| `test_tab_back_rows_rule_2138` | 2 | 20 | 20 |
| `test_reload_selected_gone_2139` | 14 | 38 | 38 |
| `test_replace_plot_step_2140` | 6 | 16 | 16 |
| `test_issue_stamp` | 102 | - | - |
| `test_registered_banner_1626` | 10 | - | - |
| `test_home_isolation` | 123 | - | - |
| `test_no_untitled_litter` | 21 | 21 | - |
| `test_calc_buffer` | - | 131 | - |
| `test_calc_refusal_ciw` | - | 28 | 30 |
| `test_calc_pick` | - | 177 | - |
| `test_calc_skeleton` | - | 630 | - |
| `test_calc_widgets` | - | 271 | - |
| `test_phase_rows_plot_1986` | 189 | 189 | - |
| `test_row_legend_and_value_cell_2020` | 27 | 46 | - |
| `test_ase_plot_outputs` | 131 | 295 | - |
| `test_ase_meas_in_measures_1768` | 122 | 189 | - |
| `test_ase_plot_row_cure_2023` | 12 | 32 | - |
| `test_reload_row_with_no_curve_2021` | 19 | 63 | - |
| `test_wave_legend_cut_signal_2066` | 2 | 16 | - |
| `test_ase_saved_results_1705` | 79 | - | - |
| `test_ase_plot_difference_1727` | - | 209 | - |
| `test_ase_row_other_kind_cause_2067` | - | 15 | - |
| `test_phase_own_strip_2022` | - | 45 | - |
| `test_wave_other_doors_no_curve_2064` | - | 50 | - |
| `test_ase_replace_keeps_1765` | - | 274 | - |
| `test_append_plot_undo_2072` | - | 29 | - |
| `test_ase_param_row_handover_2074` | - | 19 | - |
| `test_wave_follow_at_reload_1987` | - | 36 | - |
| `test_wave_expr_reattach_1734` | - | 76 | - |
| `test_wave_axis_undo_and_follow_1971` | - | 68 | - |
| `test_run_keyboard_stays_2121` | - | 30 | - |
| `test_ase_current_repair` | - | 54 | - |
| `test_op_annot` | - | 493 | - |
| `test_ase_cosim` | - | 342 | - |
| `test_wave_subwindows` | - | 610 | - |
| `test_wave_grid` | - | 774 | - |
| `test_ase_window` | - | 392 | - |
| `test_annot_show_menu` | - | 36 | - |
| `test_wave_overlay_latest_1780` | - | 801 | - |
| `test_wave_reload_1766` | - | 43 | - |

(`-`: not run on that arm in this pass.)

**NOT RUN in this pass, for the clock** (the guard held my runs about ten minutes of the fifty while the load stood at 27 to 29): `test_ase_outputs_eval`, `test_wave_overlay_latest_1780` and `test_wave_reload_1766` without a display; the rest of the AC rows' family under `--logdir` (`test_phase_rows_plot_1986`, `test_row_legend_and_value_cell_2020`, `test_ase_plot_outputs`, `test_ase_meas_in_measures_1768`, `test_ase_plot_row_cure_2023`, `test_reload_row_with_no_curve_2021`, `test_wave_legend_cut_signal_2066`) and `test_calc_buffer`, `test_calc_analysis_tokens`, `test_calc_pick`, `test_calc_skeleton`, `test_calc_widgets` under `--logdir`. The suites of the AC rows' family ran green without a display and on the display at the first build (the table of "What I ran") on the same `src/ase_window.tcl`, whose md5 has not moved since; the second reader ran them too. Pass 1 changed `src/calculator.tcl` (two procs), one sentence of the bank and the new suite.

## Join

**With item P (`ase::ui::value_cell`, committed in the trunk).** Nothing P built is changed. P's
two lines (the comment `## issue 2137: ...` and `if {[ase::ui::nowave_is $key]} { return
[ase::ui::lbl_value_nocurve] }`) are still the first statements inside `if {$t eq {wave}} {`, and
P's block above the proc (`ase::ui::nowave_note` to `ase::ui::nowave_seen`) is untouched. Every
line of `ase::ui::value_cell` I changed, against the trunk:
1. removed: `set ex [ase::state_get $row expr]` (it stood between `if {$t eq {}} { return
   [ase::format_value $v] }` and `if {$t eq {wave}} {`);
2. removed, inside `if {$t eq {wave}} {`, after the closing brace of the `nocurve_rows` test: the
   four lines `set m {}`, `catch {set m [...] }`, `if {$m ne {}} { return "wave $m" }`,
   `return [ase::format_value $v]` (the proc's last line returns the same value);
3. removed: the whole block `if {[ase::ui::value_rank $v] == 0} { ... }` (five lines) before the
   last `return`;
4. the comment above the proc: the paragraph `issue 2019 ...` is replaced by three lines that
   say the word is gone (issues 2043, 2144); "two words" reads "one word".
P's quiz proof `[P_body ::ase::ui::value_cell {if {[ase::ui::nowave_is $key]} { return
[ase::ui::lbl_value_nocurve] }}]` holds (`test_startup_quiz` green on both arms);
`test_plot_no_row_cells_2137` green on both arms.

**With item T part 2 (`/home/analog/g11t`, uncommitted: `ase::ui::auto_plot`,
`ase::ui::plot_outputs`, `calc::uq_say`, `calc::aq_msg`, `calc::nz_name`).**
- `ase::ui::auto_plot`: ONE hunk, five lines removed and nothing added, between the closing brace
  of P's block `if {$ut2140 ne {}} { ... }` and the comment `# issue 1734: the rows are in.`: the
  two `##` lines that begin `## issue 2019: the rows drawn that add or subtract`, `set drawn_ {}`,
  the `foreach o $rows { ... lappend drawn_ $o ... }` line and the `foreach line [...] { catch
  {::ase::echo $line note} }` line. `drawn_` was read nowhere else; `plt_` is still set and read
  above. A hunk of T's that touches those five lines: drop them.
- `ase::ui::plot_outputs`: not touched.
- `src/calculator.tcl`: I changed NOTHING in `calc::uq_say`, `calc::aq_msg` or near a new
  `calc::nz_name`. My two hunks are in `calc::meas_apply` (after `set extra ...`: four comment
  lines, `set call $vals`, `catch {set call [dict get $g mvals]}`, and `$vals` reads `$call` in
  the `calc::meas_in_token` line) and in `calc::meas_eval` (its comment block and three
  statements). My card needs no change in T's procs: the window's first check
  (`calc::uq_first`, which ends in `calc::uq_say`) already read a measurement's arguments
  through the translator.
- The quiz bank: my question stands right before the comment `# issue 2043: the phase of a
  difference of AC signals.`; its proof quotes two lines that are mine alone (`dict set g mvals
  [dict get $x vals]`, `catch {set call [dict get $g mvals]}`) and one older line of
  `calc::et_check_text`. `info complete` of the bank says 1. Topic `ASE-L AC rows` (row A8 of
  `test_startup_quiz` green: no topic over six).
- `tests/run_regression.tcl`: `"headless/test_calc_meas_expr_arg_2145" \` is the line right before
  `"headless/test_no_untitled_litter"]` in both lists.

**With the trunk as it stands since (`/home/analog/g11z` at `de78822f8`: this copy's base plus A
part 2, G part 2 and F).** Read with `git diff 6e40a7f86 de78822f8` and `git show` from my copy,
nothing written there. The six procs this item changes (`ase::ui::value_cell`,
`ase::ui::plot_legend_name`, `ase::ui::auto_plot`, `calc::meas_eval`, `calc::meas_apply`,
`calc::ix_meas_prep`) are byte for byte the same at the base and at `de78822f8`;
`src/calculator.tcl` is not touched between them; the trunk's hunks in `src/ase_window.tcl`
(`ase::ui::rsel_commit`, `ase::ui::raise_window_entry`, `ase::ui::route_design`,
`ase::ui::do_run`, `ase::ui::last_used`, `ase::ui::run_for_window` and four single lines), in
`src/wave_viewer.tcl` (`wviewer::open`) and in the bank (four hunks, none in the topic `ASE-L AC
rows`, which holds two questions there and three with mine) are away from mine. Both lists of
`tests/run_regression.tcl` gained lines in the trunk: my line and theirs are all kept, with
`"headless/test_no_untitled_litter"]` last.

**The second reader's join lines, word for word.** "A merged `ase::ui::value_cell` keeps P's two
lines first inside the `wave` branch and has no `set ex`; a merged `ase::ui::auto_plot` keeps
P's `ut2140` block and drops the five lines after it whatever a neighbour did around them;
`calc::meas_apply` must hand `$call`, not `$vals`, to `calc::meas_numeric`, and keep `$vals` for
`calc::arg_provenance` and `calc::meas_compose`."

**`ase::ui::plot_legend_name`** (named here too; it was spelled under "Taken out" only). Its
body lost the mark: the statements that called the removed `ase::ui::ac_mags_word` and appended
its word are gone, and what stays is `set nm {}`, the `if {[dict exists $row name]} {...}`
line, `set e [...]`, the test of a plain identifier that returns `{}`, and `return [expr {$nm
ne {} ? $nm : $e}]`. The comment above it changed as well (the paragraph on the mark of issue
2019 reads that the word is gone, issues 2043 and 2144). A neighbour's hunk in that proc that
still names `ac_mags_word` or a `$m`/`$mark` there: drop that part; row S2144-2 fails on it.

**Item T part 2 (`/home/analog/g11t`, uncommitted, in repair) changes `ase::ui::auto_plot` in
four places** (the driver's word; not read by me in this pass). My hunk in that proc is the one
described above: five lines out between P's `ut2140` block and `# issue 1734: the rows are in.`,
nothing added. After the join S2144-1 (the two procs named nowhere in `src/`) and SM8's last row
(no `magnitudes` line at a plot) say whether the cut survived.

**Repair pass 1 in `src/calculator.tcl`** (two hunks more, both mine alone):
`calc::ix_meas_prep` has a second, optional parameter `{asword 0}`, a new line `set word [expr
{$asword && ![regexp {\s} [string trim $v]]}]`, and its `switch` reads: `refuse { if {!$word} {
return ... } }`, `infix { if {![llength [dict get $r subs]]} { set v [dict get $r rpn] } elseif
{!$word} { return ...nestarg... } }`; the comment above it gained a paragraph. In
`calc::meas_eval` the call reads `calc::ix_meas_prep $m 1`. The row's caller
(`calc::et_check_text`, two call sites) and `calc::nest_plan_text` call it with one argument,
as before.

**For a join that takes O-S1 (b)** (the fifth piece out as well): in `wviewer::name_cut` remove
the five statements from `set mark {}` to `set room [...]`, and in the four lines below them
write `$name` for `$base`, `$n` for `$room` and drop `$mark`; the sentences "A last word that is
a mark in bars ..." of the comment above go. Then turn: the row of
`test_row_legend_and_value_cell_2020` that calls `wviewer::name_cut` with a name ending in the
mark (its three expected texts become the plain middle cuts), and S2144-4's second half. Not
built, not run.

**Papers of other items that quote these places** (grep of the receipts `R11-*.md` for the
mark's words and for `unknown token`): `R11-G-fix.md` quotes `test_ac_sum_of_magnitudes_2019` at
61 checks; it has 66 now. No look card of this round quotes the mark's lines or the window's old
refusal; the legend names, the Value cells and the Command window's lines of a plot are what
they were.

## Cards

(As they stand after repair pass 1. The user's delegation has ended: an open card is not built.)

**Confirm.**

- **C-S1 (issue 2145).** A measurement over an expression reads in the Calculator window as in an
  output row. Steps for a look (the card's own; run as typed off screen at 1366x768 twice, the
  second time in repair pass 1 with the `98.33` read from the pane: `reh/logs/s2_now_1366.txt`,
  picture `reh/shots/s2_s7_asel_on_top.png`; the rehearsal also set Setup > `Run Directory…` to
  a scratch folder first): from the root of the tree `./sky130A/run.sh
  sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent`; Tools >
  `Launch ASE-L`; Session > `Load State`, `ngspice_state1`; click the Enable box of the row
  `tran` so that it is unticked; the button `-->` of the Outputs pane, Expression
  `value(vf(out)-vf(minus),1e6)`, `OK`; Simulation > `Netlist and Run`; in the ASE-L window Tools
  > `Calculator`; in the Calculator window click the button `ClrBuf`, click in the buffer and
  type `value(vf(out)-vf(minus),1e6)`, click the button `Eval`. SEE in the Calculator window:
  the buffer holds `98.32985609440333`, the status line reads `value(vf(out)-vf(minus), x=1e6) =
  98.32985609440333`, and the typed call is the top line of the stack. THEN CLICK THE ASE-L
  WINDOW (its title bar): on a small screen the Calculator window comes up over the Outputs
  pane (at 1366x768 it stood at `656x680+709+52`, over the Value column, and the cell could not
  be read until ASE-L was in front). SEE in the Outputs pane: the row is listed with its name
  cut, `value(vf(out)-vf(minu...` (at 1366x768 the Name column shows `value(vf(out)-v`; it is
  the row above `value(db(vf(ou…` if that one was added, the last row otherwise), and its Value
  cell reads `98.33`. To leave: File > `Quit Xschem`, `No` at `Save State?`.

- **C-S2 (issue 2145; the driver's ruling R1, built in repair pass 1).** As built: a measurement's
  argument that is ONE WORD (no blank in it) and that an output row refuses still reads in the
  Calculator window as it did before the round, because the window hands it to the engine as
  typed. That is a net whose name ends in a sign or holds parentheses, typed bare
  (`value(in+, 2m)` reads the net `in+`), and a lone number in a spelling a row refuses
  (`value(1M, 1e6)` reads `0.001`). An output row STILL REFUSES each of these with its own
  sentence (`Cannot evaluate: '+' has no value after it.`, `Cannot evaluate: '1M': M is milli in
  SPICE; type m or meg.`), so here the window and a row differ, as they did before the round.
  One word that names nothing is refused in the engine's words, as before
  (`value(vf(out)-,1e6)`: `Cannot measure: unknown token 'v(out)-' ...`). The other option:
  refuse such an argument in the window as a row does, with the row's sentence (my first
  build; then `value(in+, 2m)` must be written `value(vt(in+), 2m)` in the window too). Steps
  for a look, after C-S1's, in the Calculator window (rehearsed at 1366x768, before the round
  and now, the same answers: `reh/logs/s3_before_1366.txt`, `s2_now_1366.txt`): `ClrBuf`, type
  `value(1M, 1e6)`, `Eval`: the status line reads `value(1M, x=1e6) = 0.001`. `ClrBuf`, type
  `value(out-, 1e6)`, `Eval`: `Cannot measure: unknown token 'out-' (not an operator/function,
  number or raw variable).` (the bench has no net ending in a sign; the nets `in+`, `in-`,
  `x.y+`, `q[2]-`, `a(b)` are read by row ME7 on a results file made for it: 3, 8, 22, 32, 42
  at 2 ms, the figures of that file).

**Open** (written under "Decisions that are the user's" too).

- **O-S1 (issue 2144, Open 1).** The fifth piece, the mark in bars in the legend's cut, is still
  reached and stays. Options: `leave` (built; recommended: an older state's stored name still
  reaches it and a row of another suite pins it) or `cut` (take it out too; the Join section
  has the cut and what turns).
- **O-S3 (issue 2145, Open 1; older).** A device's parameter typed bare (`@m1[id]`) reads as a
  row and not in the window, alone or in a measurement. Options: `leave` (built: not touched;
  write `i(@m1[id])` in the window) or `read` (the window reads it as a row does, in a plain
  expression and in a measurement alike). Recommended: `read`, as its own item: it is the one
  text left where the card's sentence ("reads its argument as an output row does") does not
  hold for an argument a row ACCEPTS.
- **O-S4 (issue 2145, Open 2; older, the engine; the driver's ruling R2, not built).** The engine
  (`plot_raw_custom_data()`, `src/save.c`) reads a token that begins with a number as that
  number and drops the rest with no word. Alive inside a postfix text, in the window AND in an
  output row: `value(2*vt(out) 1 +, 2m)` reads 3 (right: 225), `value(vt(out) 2*vt(a) +, 2m)`
  114 (right: 396), `value(2*nosuch 1 +, 2m)` 3, `value(vt(out) 1k5 *, 2m)` 112000 (the second
  reader's file). Options: `refuse` (the engine refuses a token that begins with a number and
  is not a number, with one sentence, in the window and in a row; the driver's recommendation
  and mine) or `leave`. My estimate of `refuse`, from reading the number arm of
  `plot_raw_custom_data()` and its mirror `wviewer::validate_rpn`: about ten lines of C in that
  arm (a test of what follows `strtod()`'s end against what `atof_spice()` takes as a scale and
  a unit, answering as for a signal the file does not hold), the same test in the one regular
  expression of the mirror so that every door says a sentence before the engine is asked, one
  sentence, a rebuild, and rows in the engine's, the viewer's and the Calculator's suites;
  the choice inside it is where a number ends (`1k5`, `2ms`, `1e3k`, `0x10`), and its reach is
  every door that hands the engine a postfix text, a saved waveform included.

**Withdrawn.** O-S2 (a bare net ending in a sign: leave it refused, or hand one word on as
typed) is no longer an open card: the driver ruled its option (b), repair pass 1 built it, and
C-S2 above is the confirm card in its place.

**Defect.** None of my own left open. The first build had one, HIGH (the second reader's F1):
every one-word argument the row's reading refuses was refused in the window where it read a
figure before the round; my own finding F2 ranked it MEDIUM and named one text of thirteen.
Repaired in pass 1. An OLDER grave fault was met on the roads walked (COMMON 66; the second
reader's F2, not mine: I had written that there was none): the engine's reading of a token
that begins with a number, a WRONG FIGURE with no word, in the window and in a row. This item
cures it where the whole argument is an expression the translator takes; the rest is O-S4.

## Decisions that are the user's

1. **O-S1.** What I chose: keep the branch of `wviewer::name_cut` for a last word in bars. Why:
   it is reached (an older state's stored name; any name whose last word begins with a bar), a
   row of another suite pins it, and the card's premise was "reached by nothing". The
   alternative: take it out (the Join section has the cut and what turns).
2. **C-S2 (was O-S2).** What I chose at the first build: the brief's sentence, "a typed text the
   row's road refuses is refused in the Calculator with the same sentence", without an
   exception. That took a figure away from a class of texts, not from one: ONE WORD THAT THE
   ROW'S READING REFUSES. The second reader's table has thirteen such texts that read a figure
   before the round (`value(in+, 2m)` twice and `value(in-, 2m)` on a simulated file; `in+`,
   `in-`, `x.y+`, `q[2]-`, `a(b)`, `1M`, `0x10`, `1_0`, `1k5` on a file made for it). The
   driver ruled option (b) and repair pass 1 built it: such a word goes to the engine as typed,
   as before the round; an argument the row's reading ACCEPTS is translated either way. What a
   designer would notice now: nothing against the code before the round for these texts; a row
   still refuses them. The choice is the confirm card C-S2.
3. **O-S3.** What I chose: not to widen the card to the step that asks the results for a bare
   `@device[parameter]` (`calc::et_resolve_vals`); the window does not have it for a plain
   expression either (probe `p2.tcl`).
4. **What changed that nobody asked for** (COMMON point 2; my probe `p2.tcl` and the second
   reader's tables `/home/analog/gbs15/R11/Sv/t1_table.txt` and `t2_table.txt`, 817 texts, the
   window before the round against the window now; rerun on the repaired copy in pass 1,
   `t1_s2.log` and `t2_s2.log`). The same: every argument that is a signal, a quoted name, a
   hierarchical name, a bus bit, a device's parameter, a number, a postfix text; and, since
   repair pass 1, one word that the row's reading refuses. Different:
   - an expression of signals reads (the card);
   - **a figure went from WRONG to RIGHT** for a number in front of or beside a signal, which
     the engine read as the number alone: `value(2*vt(out), 2m)` said `2.0`,
     `value(1+vf(out),1e3)` said `1.0`, `value(0.5*time, 2m)` said `0.5`, and
     `value(2*vt(nosuch), 2m)` said `2` where it is now refused naming the signal (eight texts
     of the reader's tables; row ME7 holds `2*vt(out)` and `1+vt(out)`);
   - what the translator reads is now read in a measurement in the window: a sign in front
     (`-vt(lp)`, refused before as one unknown name), brackets, `abs( )`, `db( )`, `db20( )`,
     `mag( )`, `ph( )`, `**` and `^`, an infix text with blanks;
   - 52 texts refused both before and now say another sentence (`cmp2.txt`; the second reader
     counted 102 at the first build: the difference is the one-word class, back in the engine's
     words): 51 are expressions the row's reading takes, which now get the verb's own answer or
     the signal named as typed (`Value: X 1 is outside the sweep (0 to 0.005).`, `unknown token
     'vt(nosuch)'`) where they got `unknown token` over the whole expression; one is an
     argument of several words refused with the row's sentence (`value(vt(out) +, 2m)`:
     `Cannot evaluate: '+' has no value after it.`; in the rehearsal `value(vf(out) - ,1e6)`
     said `Cannot measure: '-' needs 2 operands and the expression supplies 1 before it.`
     before the round);
   - a capital `M`, `0x` and `1k5` inside an argument of SEVERAL words are refused with the
     row's sentence; as lone numbers (one word) they read what they read before;
   - a measurement that answers a WAVE over an expression (`strobe`; probe `p5.tcl`) now puts a
     waveform in the viewer's destination, as the postfix text always did, where it was
     refused before.
   No RIGHT figure of the 817 texts changed (the reader's count).

## Neighbouring states tried (COMMON 10, 32, 39)

- No display: `calc::eval_click` returns at its first line without the window, as before; the
  two changed procs call nothing of Tk (`test_calc_meas_expr_arg_2145` green with `--nogui`).
- The action log on (`--logdir`): a press writes its sentence to the Command window and the
  notice log as before (`Calculator: ...`), nothing that a replay runs; `test_calc_refusal_ciw`
  green under `--logdir`.
- A state of before issue 2043 (COMMON 11, 67): `ase::ui::viewer_rehand` is untouched; band CD11
  of `test_ac_real_difference_2043` green on both arms; row S2144-4.
- A result of two analyses with the transient in view while the text names `vf( )`: the analysis
  is chosen by the text as before (`calc::aq_plan`), ME6 runs on the AC view; not tried with the
  transient in view (the code that chooses is untouched; `test_calc_analysis_tokens` AT7 holds it).
- A second ASE-L session window, a campaign, a read-only sheet, a run directory that cannot be
  written: not met by this item (no file is written, no status line of ASE-L is touched).
- 1366x768 under openbox: the Calculator window came up at `656x680+708+0`, Eval and ClrBuf in
  view (the probe's `inview` said ok); no form gains a line.

## Time and memory (COMMON 72)

Before: the parse half of an Eval press of a measurement was `calc::meas_prepare`, 9 microseconds
for `value(vf(out)-vf(minus),1e6)`. After: `calc::ix_meas_prep` on top, 50 microseconds for that
call and 0.35 ms for a `delay` of two long expressions (probe `p4.tcl`, 2000 rounds each, no
display). Once per press of `Eval`; nothing per point of the data, no array made. The removal in
`src/ase_window.tcl` takes one call and one `catch` out of every fill of a Value cell and of
every legend name.

## COMMON point 76

Searched before building: `/usr/bin/grep -rln "THE RULING IS STILL THE USER'S\|for me\b"
doc/claude/issues` (25 files, listed in `p76_marks_all.txt`; the three that name the Calculator
are issue 0202 about the canvas gesture, issue 0920 about `xschem raw value` at a point that is
not there, and issue 2146 of item T: none about a measurement's arguments in the Calculator
window, the mark of issue 2019 or the legend; issues 0861 and 0299, which the user kept, are
about a results file cut short); `/usr/bin/grep -rln` of the mark's words (issues 2019, 2020,
2043 only).

**The ledger, read in repair pass 1.** My first read was not a read: I ran `sh
tests/headless/owed.sh show`, the script is a bash script, and the "two lines" were `sh`'s own
errors. Read now with `bash tests/headless/owed.sh show` (read only; 4613 lines, kept in
`/home/analog/gbs15/R11/S/owed_show.txt`). The open rules on this ground, and what this item
does to each:

| rule | its question, in a few words | this item |
|---|---|---|
| `2019` | the mark and the Command-window line for a row that adds or subtracts AC signals | answers nothing: the mark's code that nothing reached is out (the user's card of this round); what a row shows is as issue 2043 left it |
| `2020` | a row with no name shows its expression in the legend; a ticked row with no curve says so | answers nothing: `ase::ui::plot_legend_name` returns the same names, the no-curve cell is P's and untouched |
| `2043` | the choices of the sum of signals (no mark on `1+vf(loop)`, old rows, the sign, `ph()`, postfix, the engine's limit) | answers none of its six open points; its Open 7 was this round's card and is closed there with a pointer |
| `2067` | the true cause for a row of another kind than the result in view | not touched |
| `1986` | a phase row reaches the plot; a row left out is named | not touched |
| `1760` | eight builder's choices about a measurement as a NUMBER argument | not touched: a number argument goes through `calc::meas_prepare` as before; only expression arguments are mapped |
| `calc_eng_capital_M` | the Calculator's argument dialogs refuse a bare capital `M` (`1.5M`) with `M is milli in SPICE; type m or meg`; the alternative is to read it as milli | NOT answered, neither way: a lone `1M` as a measurement's argument in the window reads what it read before the round (`0.001`, the engine's reading; row ME7, rehearsal step 12), a row refuses it as before, the argument dialogs are not touched. Inside an argument of several words the window now says the row's capital-`M` sentence, because it reads the argument as a row does (the card's own sentence) |
| the other 26 `calc_*` rules (`calc_argdialog_emptied_optional_field`, `calc_argdialog_field_labels_and_delay_second_signal`, `calc_ciw_tee_scope`, `calc_cross_nth0_button_deferral`, `calc_cross_wording`, `calc_dutycycle_stem_vs_line`, `calc_dutycycle_xaxis_token_spellings`, `calc_eval_nonfinite_sentence`, `calc_eval_wording_phase3`, `calc_insert_sentence_R410`, `calc_intersect_returns_and_help`, `calc_listdefer_wording_after_r419`, `calc_measured_wave_destination_name`, `calc_measured_wave_lifetime`, `calc_measured_wave_status_sentence`, `calc_plot_dest_honesty_d2`, `calc_plot_r602_opens_a_viewer`, `calc_plot_wording_phase3`, `calc_r208b_miss_stays_armed`, `calc_risetime_inverted_pair`, `calc_timing_verb_wording`, `calc_troute_click_message_is_false`, `calc_troute_click_sentence`, `calc_wave_dest_empty_result_sentence`, `calc_wave_dest_in_results_picker`, `calc_wave_handoff_refusal_sentences`) | sentences, dialogs, the destination of a measured wave, the Plot button | none answered: no sentence is minted or reworded, no dialog, no destination and no button is touched. Met, not chosen: a wave-valued measurement over an EXPRESSION now reaches the destination with the sentence a postfix text already got (`calc_measured_wave_*`), and a refused argument of several words says the row's existing sentence |

Nothing the user kept by name covers either card or the repair. No ruling marked DELEGATED was
built. The ledger was read, not written.

## About my own runs

- Probes `p1.tcl` to `p4.tcl` (no display, `gated_xschem.sh --nogui`, `timeout 400`), logs
  `p1.log` to `p4.log`; `p5.tcl` and `p6.tcl` (display, private Xvfb): measurements that answer a
  WAVE over an expression land in a destination with the sentence the postfix text gets
  (`Measured wave: strobe went to __calc_dest2 instead of the buffer.`), `ymax`, `integBetween`
  and a `value` whose X point is a `cross` over an expression give the postfix text's figure to
  the last digit; after Eval of `value(vf(lp)-vf(sq),1000)` one undo of the buffer puts the
  typed call back and a redo the figure; with `vf(lp)-vf(sq)` in the buffer a click on `value` in
  the Functions panel, the form's `OK` (a real click) and `Eval` give `0.7071067811865472`.
  None pressed a size; no memory ceiling was needed.
- `before_src/`: the Tcl of the starting commit as a share directory (three files from
  `git show HEAD:src/<file>`, links to the rest), used with `XSCHEM_SHAREDIR`.
- `reh/`: the rehearsal (the method and libraries of `/home/analog/gbs15/R10/F/reh` and
  `/home/analog/gbs15/R8/reh/a`): a throwaway HOME from the copy of the user's settings, the
  start line on a scratch copy of `sky130A` (18 MB) inside that HOME, removed after each run; the
  simulator `/home/analog/gbs15/R9/simbin/ngspice`, `set num_threads=2` in that HOME (each run
  of the bench ended in about 2 s, before the probe counted the simulator's threads). Three runs
  (the first stopped at step 11: the probe could not type `*`; the step was changed to an
  operand missing). After each: nothing new or changed in the tree's `sky130A`, no autosave file.
- No `kill`, no agent, nothing on the user's screen, nothing written outside the copy and my
  folder. One background task at a time (five in all), each ended by itself.

## Gaps I know of

- The fifth piece is not taken out (O-S1).
- The rehearsal was run at 1366x768 only. The function form's OK and the buffer's undo after the
  figure are held by a probe (`p6.tcl`), not by a row.
- The whole regression and the suites of the touched files beyond the lists above: not run.
- `doc/claude/TEST_LESSONS.md`: NOT read whole before the suite was written, which the prompt
  asked for. Read afterwards: the head of every lesson of sections 1 and 2 and the lessons about
  the Calculator suites, stand-ins, quiz proofs and the arms (the spy renamed out of its
  namespace: the stand-in for the loan is never called through its kept name; `event generate
  .calc.buf <KeyPress>`: the suite uses `insert`; a proof and a scan of `src/`: the suites that
  name the procs of my proof were run; `kind myth` for a false statement). Not edited.

## Findings

### F1 LOW: one of the card's five pieces is reached; it stays (O-S1)
### F2 HIGH (ranked MEDIUM by me, and too narrowly; the second reader's F1), REPAIRED in pass 1: one word that the row's reading refuses read a figure in the Calculator before and was refused by the first build (C-S2)
### F3 LOW: a bare `@device[parameter]` reads as a row and not in the window (O-S3; older)
### F4 HIGH, OLDER, the engine (the second reader's F2; not found by me): a token that begins with a number is read as that number, the rest dropped with no word; cured by this item where the whole argument is an expression, alive inside a postfix text in the window and in a row (O-S4, not built)

## What the driver must decide

Nothing more than the cards: confirm C-S1 and C-S2; open O-S1 (`leave` recommended, or `cut`),
O-S3 (older) and O-S4 (older, the engine; `refuse` recommended, not built). O-S2 is withdrawn.

## `git status --short`

Before (at the start of the item): empty. After the first build: six modified and four new
files. After repair pass 1 (one more modified file, issue 2043's):

```
 M doc/claude/issues/2043-a-row-that-adds-or-subtracts-ac-signals-is-the-sum-of-the-signals-with-its-db-and-its-phase.md
 M src/ase_window.tcl
 M src/calculator.tcl
 M src/startup_quiz_bank.tcl
 M tests/headless/test_ac_real_difference_2043.tcl
 M tests/headless/test_ac_sum_of_magnitudes_2019.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2144-the-code-of-the-mark-for-a-difference-of-magnitudes-that-nothing-reaches-is-taken-out.md
?? doc/claude/issues/2145-a-measurement-typed-into-the-calculator-window-reads-its-arguments-as-an-output-row-does.md
?? doc/claude/left_1915_batch/receipts/R11-S-fix.md
?? tests/headless/test_calc_meas_expr_arg_2145.tcl
```

Nothing committed, no snapshot taken.
