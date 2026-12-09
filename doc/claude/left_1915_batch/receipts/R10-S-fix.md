# R10-S — the strips that a plot makes (issues 2071, 2072, 2073, 2074)

Item S of the tenth round, built on 2026-12-08 and 2026-12-09 in `/home/analog/g10s` (a linked
worktree at `70c93099c`, nothing committed). Four cards of the user's answers of 8 December
(`/home/analog/gbs15/R10/chosen10.md`). Probes, logs and pictures: `/home/analog/gbs15/R10/S/`
(`logs/`, `probes/`, the cards run as typed in `reh/`, the unrepaired Tcl in `before/`). All four
issue numbers are used.

## The procs and files changed or added

Changed (each as little as it could be):

- `wviewer::auto_plot_strips` (`src/wave_viewer.tcl`): five places: `want` and `two` come
  from the kinds of the batch (`wviewer::apart_kinds`), not from "marks 0 and 1 both there";
  the unit the target strip reads is taken before ASE-L's traces leave (`tunit`, from
  `wviewer::target_unit_note`'s note where there is one); the target is kept off EVERY kept
  strip but the first where strips of a longer batch go; a block before the answer moves the
  target to the first strip where the plot itself has turned its strip into a unit's strip; the
  strip a signal is answered is the strip of its kind.
- `wviewer::apart_site` (`src/wave_viewer.tcl`): three optional LAST arguments (`unit`, default
  `deg`; `taken`; `under`): with none given it is what it was, except that a strip "reads" a
  unit by `wviewer::strip_unit` and no longer by its `yunit` key alone.
- `wviewer::add_trace` (`src/wave_viewer.tcl`): one line after `wviewer::axis_apply`
  (`wviewer::made_strip_own_x`, for a fresh strip of a database that is not the one in view).
- `ase::ui::plot_apart` (`src/ase_window.tcl`): one line (a dB row gets the mark 2) and one
  block before its `return` (where no row with no unit can be drawn, those rows take the mark
  of the first kind that is drawn, so that no strip is readied for them).
- `ase::ui::plot_apart_append` (`src/ase_window.tcl`): its body: one strip for each kind of the
  batch that carries a unit.
- `ase::ui::auto_plot` (`src/ase_window.tcl`): five places: before the plot's load, under
  Append, the analysis in view is read (`was2072`; the repair pass); two lines before the
  `switch` on the destination (`set ut2072 {}`; under Replace `wviewer::target_unit_note`); the
  `switch`
  gains the arm `append` (the undo step is opened; the arm `replace` is as it was, a quiz proof
  quotes it); one line after `ase::ui::repair_currents` (`ase::ui::plot_params`); one block
  right after the loop that adds the rows (the step is closed and marked: `replace` where the
  plot put another analysis in view, else `plot`; the repair pass).
- `wviewer::history_step` (`src/wave_viewer.tcl`; the repair pass): one place: the log line of
  a plot's step is a comment (the last pass: the words of the `U` comment).
- `wviewer::replace_step_mark` and `wviewer::replace_step_kind` (`src/wave_viewer.tcl`; the last
  pass): one line and one word: the word `replace-live` for a plot typed in the Command
  window, on which the rule of `u` runs as on `replace`.
- `ase::ui::row_owns` (`src/ase_window.tcl`): one line: a waveform drawn as `i(<row's text>)`
  is the row's when the row's text is `@device[parameter]`.
- `src/startup_quiz_bank.tcl`: four questions added, two corrected (below).
- `tests/run_regression.tcl`: four entries in `hcases` and in `dcases`, before
  `"headless/test_no_untitled_litter"]`.
- Rows of other suites brought along (each says why in a comment): OS1 and OS22 of
  `test_phase_own_strip_2022`; NX4 of `test_wave_noise_log_x_2024`; RC4 (and the title of RC6)
  of `test_ase_plot_row_cure_2023`; three checks OV34 of `test_wave_overlay_latest_1780`; LG3,
  LG7, LG8 (two), LG9 and VC2 of `test_row_legend_and_value_cell_2020`, RN9 of
  `test_reload_row_with_no_curve_2021` and AR4 of `test_wave_ac_axes` (a dB row beside a
  signal stands on its own strip, which reads `dB`); and
  the group LG11 of the 2020 suite has rows of ONE kind in its fixture (`db(vf(lp))+0` and
  `db(vf(lp)/vf(div))+0` where it had two dB rows), so that its checks still ask the legend's
  room on one strip of n names, laid out by the product (the repair pass; the first cut stood
  in for `ase::ui::plot_apart` there).
- `tests/headless/test_wave_grid.tcl`: `wviewer::db_xrange` entered in row GZP33's list of
  procs that borrow a database and put the current one back (the fence was red without it).

Added:

- `src/wave_viewer.tcl`: `wviewer::plot_step_mark` (the repair pass), `wviewer::typed_live` (the
  last pass), `wviewer::apart_kinds`,
  `wviewer::strip_unit`,
  `wviewer::target_unit_note` (and the namespace variable `tunitnote`), `wviewer::db_xrange`,
  `wviewer::made_strip_own_x`.
- `src/ase_window.tcl`: `ase::ui::plot_param_name`, `ase::ui::plot_params_line`,
  `ase::ui::plot_params`.
- `tests/headless/test_unit_own_strip_2071.tcl`, `test_append_plot_undo_2072.tcl`,
  `test_wave_log_strip_own_x_2073.tcl`, `test_ase_param_row_handover_2074.tcl`.
- `doc/claude/issues/2071-*.md`, `2072-*.md`, `2073-*.md`, `2074-*.md`.

No C function was changed; nothing was rebuilt. No proc's existing arguments changed (the new
ones of `wviewer::apart_site` are optional and last; no suite stands in for it or for
`wviewer::auto_plot_strips`, `ase::ui::plot_apart_append`; `test_phase_own_strip_2022` and my
suite 2071 stand in for `ase::ui::plot_apart` with `{exs args}`, which holds). No new proc
names a file of the run directory (row SVR-D1 of `test_ase_saved_results_1705`), none calls
`winfo`, `wm`, `raise`, `focus` or `tk`, and no `wviewer::regenerate` call site was added
(`test_wave_grid`).

## What is built

"Today" (COMMON.md, point 24) was measured first on the code before, `/home/analog/gopw` (the
same commit, built, read-only; its `git status` is as it was): by my four suites run against
its binary and its Tcl (the reds, below), and in the user's form by the cards' lines run as
typed against it (`reh/logs/typed_ac_b.txt`, `typed_osc_b.txt`). Every card's Today held.

### Card `db-row-shares-the-strip-of-the-voltages-and-stretches-their-axis` -> `unit` (issue 2071)

`ase::ui::plot_apart` marks each row with its kind by the viewer's own rule of a unit
(`wviewer::trace_yunit`): 0 no unit, 2 dB, 1 degrees (the phase's mark of issue 2022 stays 1).
`wviewer::auto_plot_strips`, in single-plot mode, readies one auto strip for each kind the
batch holds, in the order `wviewer::apart_kinds` gives (no unit, dB, degrees), and answers each
row the strip of its kind. Under Append `ase::ui::plot_apart_append` sends the dB rows and the
phases each to the strip `wviewer::apart_site` answers for their unit (the target where it is
empty and no other kind of the batch takes it, or where it reads the unit; else a strip of the
subwindow that reads it; else a new strip, the dB strip above the phase's).

**Which units the viewer knows** (the brief asks): two, `dB` and `deg`. Everything else has no
unit, so "volts" is "everything that is neither": a voltage and a current share the first strip.

### Card `plot-under-append-is-no-undo-step` -> `step` (issue 2072)

`ase::ui::auto_plot` takes the step with `wviewer::plot_undo_open` (the step of a Direct Plot)
in the destination's `switch`, where Replace takes its own, and closes it with
`wviewer::plot_undo_close` right after the loop that adds the rows: a plot that changed nothing
gives the step back. A step that stands is named (after the close: marked before it, the close
would never see "nothing changed"). SINCE THE REPAIR PASS: where the plot kept the data in view
the step carries the word `plot` alone (`wviewer::plot_step_mark`) and `u` puts the sheet of
before the plot back exactly; where the plot put another analysis in view it carries
`replace` (`wviewer::replace_step_mark`), the mark of a run's plot under Replace, and V's rule
runs on it (row S2072-8). The `u` and `U` of a plot's step are a comment in the session log
(`wviewer::history_step`), at Append and at Replace, WHERE THE PLOT ITSELF IS NOT IN THE LOG
(the plot button, a finished run's plot); since the last pass a plot typed in the Command
window, which is a live line of the log, keeps live `wviewer::undo` and `wviewer::redo` lines
(`wviewer::typed_live`; its step carries `replace-live` or no word). `wviewer::replace_step_kind` and
`wviewer::state_apply` are not touched.

### Card `second-results-file-read-beside-the-one-in-view-...` -> `own` (issue 2073)

`wviewer::add_trace`, for a strip that takes its FIRST trace from a database that is not the
one in view (`trdb`), asks `wviewer::made_strip_own_x`: where `wviewer::axis_apply` has just made
the strip logarithmic, no window is stored on it and its kind is not the user's, the strip
stores `log10` of the range `wviewer::db_xrange` reads from that database (its first vector,
over all datasets; the database that was current is put back). The older rule (every automatic
strip reads the range of both files: `graph_fullxzoom` in `src/draw.c`) is NOT changed.

### Card `oscillator-benchs-two-current-rows-can-never-plot-as-saved` -> `step` (issue 2074)

`ase::ui::auto_plot` calls `ase::ui::plot_params` right after `ase::ui::repair_currents`: a row
whose text is ONE name `@device[parameter]`, which the data in view does not answer and whose
`i(...)` spelling it does (`ase::ui::plot_param_name`: the Calculator's two questions to the
engine, `calc::et_resolve`), is handed over under the results' own name. One note line names the
spellings (`ase::ui::plot_params_line`). `ase::ui::row_owns` knows the waveform as the row's at
a reload. The benches' saved states are not touched; no other line changed.

### Quiz (four added, two corrected)

- added `wv-every-unit-its-own-strip` (mc, topic `Waveform viewer strips`: 5 of 6 after it);
  `wv-append-plot-is-an-undo-step` (true/false, the statement false; a NEW topic `Plot
  destinations`, so that no cap is met at the join; in the repair pass its `why` gained the
  windows that come back and its proof reads `wviewer::plot_step_mark`);
  `wv-log-strip-of-a-second-file-shows-its-own-range` (mc, `Waveform viewer X axis`: 3 of 6);
  `ase-out-device-current-row-plots-as-saved` (true/false, the statement false, `ASE-L plot
  refusals`: 2 of 6).
- corrected `wv-phase-row-gets-its-own-strip` (its proof read a line of
  `wviewer::auto_plot_strips` that changed); `ase-out-refused-row-says-what-to-write` (issue
  2023's question asked what plots a row refused as `@m.xm1.<model>[id]`: such a row is no
  longer refused; it now asks about the bare name `gain`, and its `why` says the device row
  plots by itself. Its proof keeps every clause it had). P owns the words of that line: if P
  rewrites the same question, keep P's text and this `why` sentence.

## Join with F, P, V and U

Every proc of `src/wave_viewer.tcl` and `src/ase_window.tcl` this item changed, what the change
must keep at a join, and the row that catches a wrong join. The new procs sit beside their
callers and no other item is likely to hold them; a join that drops one makes its suite's first
band red (`invalid command name`).

| proc | the change | what a join must keep | rows that catch it |
|---|---|---|---|
| `wviewer::auto_plot_strips` | `kinds` from `wviewer::apart_kinds`; `two` is "more than one kind"; `want` the number of kinds; `tunit` read BEFORE `wviewer::owned_drop`; the target clause over `lrange $A 1 ...`; the target's block before `set out {}`; the answer `lindex $A [lsearch -exact $kinds ...]` | the places together: with the old `set want 2` beside the new answer line a row of the third kind is answered no strip; `tunit` must be read before the strips are emptied | S2071-2, S2071-5, S2071-11; OS2, OS20 of `test_phase_own_strip_2022`; the proof of the quiz question `wv-phase-row-gets-its-own-strip` reads the `want` line |
| `wviewer::apart_site` | arguments `{unit deg} {taken 0} {under {}}`; a strip's unit by `wviewer::strip_unit`; the new strip goes under `under` | the defaults (a caller with two arguments is the phase's of issue 2022); the marks `auto 1 own 1` on the strip it makes (the ninth round's F1) | S2071-9, S2071-10, S2071-12; OS14, OS19, OS21 |
| `wviewer::add_trace` | one line after `wviewer::axis_apply`, inside `if {$rawok}` | AFTER `axis_apply` (it reads the `logx` that call sets) and BEFORE `wviewer::set_graphs`; only for `$fresh && $trdb ne {}` | S2073-3, S2073-5 to S2073-8; NX4 of `test_wave_noise_log_x_2024` |
| `ase::ui::plot_apart` | the mark 2 for a dB row; the block before `return` | the `wviewer::drawable` question for every marked row (2 as well as 1); the block AFTER the loop (it reads the marks of all rows) and only with a session's key | S2071-1, S2071-16; OS1, OS18; RN19 of `test_reload_row_with_no_curve_2021` |
| `ase::ui::plot_apart_append` | the body | dB before degrees in the loop (the dB strip above), `taken`, and the shift of an earlier answer when a strip is made | S2071-9; OS14 |
| `ase::ui::auto_plot` | (0) `if {$dest eq {replace}} { catch {wviewer::target_unit_note $key} }` before the `switch` (BEFORE `wviewer::owned_clear` empties the target strip: S2071-11's last check); (1) the arm `append` of the destination's `switch` and `set ut2072 {}` before it; (1b) `set was2072 {}` and, under Append, the analysis in view read into it, right after `if {$pf ne {}} { set vcds {} }` and BEFORE the block that lets kept traces go and the load (`wviewer::attach_raw`); (2) `catch {set exs [ase::ui::plot_params $key $exs]}` right after `ase::ui::repair_currents`; (3) the close block right after `catch {ase::ui::nocurve_note $key $nocv_}` | (1) BEFORE `wviewer::plot_sites` and `ase::ui::plot_apart_append` (they make strips); (1b) before the load, or "the analysis of before" is the analysis of after; (3) AFTER the loop that adds the rows and before anything that may end the plot early; THE MARK IS SET IN BLOCK (3) ALONE, only when `wviewer::plot_undo_close` answers 1: `wviewer::replace_step_mark $key` when `$was2072` is an analysis and is not the analysis in view now, else `wviewer::plot_step_mark $key`; (2) before `ase::ui::plot_apart` is asked (the handed-over text is what the viewer is asked about) | S2072-1 to S2072-11 (S2072-1 and S2072-8 read the two marks, S2072-9 and S2072-10 what the unmarked step buys); S2074-4 to S2074-8; the OV34 rows of `test_wave_overlay_latest_1780`; the proofs of the two quiz questions read (1) and (3) as text |
| `ase::ui::row_owns` | one line before the text is compared | before `if {$m eq {} || $m ne $tex}` | S2074-3, S2074-6 |

- **F (the AC rows; no proc in common with S, the reader's reading of `snap_F1`)**: F's one
  line in `wviewer::trace_yunit` (`if {$last eq {atan2d()}} { return deg }`) is read by my
  `ase::ui::plot_apart` and `wviewer::strip_unit`: keep F's line and my callers. With it the
  phase of a sum or a difference of AC signals stands on the degrees strip. **A JOIN ROW, to
  be added to `test_unit_own_strip_2071` once F's line is in** (it is red in my copy alone,
  where that phase reads no unit): the rows `ph(vf(lp)-vf(div))`, `db(vf(lp)-vf(div))` and
  `lp` plotted in single-plot mode make three strips, `lp` first, the dB of the difference on
  a strip that reads `dB`, the phase of the difference last on a strip that reads `deg`; and
  `ase::ui::plot_apart` of the two texts the viewer is handed for them answers `1` and `2`.
- **V (what `u` restores; V owns `wviewer::replace_step_kind` and the `u` rules, and has been
  told of the Append step)**. After the repair pass the step of a plot under Append carries a
  fourth word in every case, set in block (3) of `ase::ui::auto_plot` and nowhere else:
  - `replace` (`wviewer::replace_step_mark $key`), the mark of `wviewer::owned_clear`'s step,
    ONLY when the plot put another analysis' data in view: `$was2072` (the `type` of
    `wviewer::attach_db_of` read before the plot's load) is an analysis and differs from that
    `type` read after the rows are in. V's rule runs on such a step as on Replace's.
  - `plot` (`wviewer::plot_step_mark $key`, new) when the plot kept the data in view, or when
    nothing was in view before. `wviewer::replace_step_kind` answers such a step as it is
    (it acts on `replace` alone), so `u` puts the sheet of before the plot back exactly;
    `wviewer::history_step` already knew the word (it gives it to the step it pushes on the
    other stack for a plot's step) and reads it for the status word and, now, for the log.
  If V gives a plot's step another mark or another shape, both lines of block (3) follow. If
  V makes `wviewer::replace_step_kind` act on `plot` too, the wheel's zoom goes at `u` again:
  S2072-9 and S2072-10 catch it.
- **V, `wviewer::history_step`** (changed by the repair pass, one place): where it wrote
  `wviewer::log_action [list wviewer::$dir $token]` it writes, for a plot's step (`$sn_plot`),
  a comment line, and the old line for every other step. Keep `$sn_plot` computed BEFORE the
  log line and the word `plot` on the step pushed to the other stack (the `U` is known by
  it). Rows: S2072-11 (three checks at the two doors, one for an ordinary step).
  **Where my lines go in V's version** (`snap_V1`): V's `wviewer::history_step` has the ONE
  line `wviewer::log_action [list wviewer::$dir $token]` between its `wviewer::state_apply` and
  its `wviewer::step_rows`. My `if {$sn_plot} { comment } else { live line }` goes IN THE PLACE
  of that one line: after V's `set sr_was ...` and `wviewer::state_apply $token $snap $view`,
  before V's `catch {wviewer::step_rows $token $sr_was}`; `sn_plot` is computed before both, as
  in both items.
- **V's new procs** (`snap_V1`; read by the second reader): `wviewer::step_follow`,
  `wviewer::stack_follow` and `wviewer::hist_follow` rewrite the steps of both lists when a load
  brings another analysis; `wviewer::step_rows` runs in `wviewer::history_step` once the step is
  on screen. They keep a step's fourth word (`lreplace $snap 0 0`, `lreplace $snap 2 2`), so my
  words `plot`, `replace` and `replace-live` come through: a step named `plot` FOLLOWS at a load
  of another analysis like every other step (after that load `u` gives its strips on the X
  kind of the data in view, not the exact sheet: V's rule, and it closes the one case R1
  leaves). In `ase::ui::auto_plot` the lines of R1 stay as they are: `was2072` is read BEFORE
  the load (with V the load is where `wviewer::hist_follow` runs; the Append step is pushed
  after it, so in the cross-analysis case it already holds followed strips and the mark
  `replace` then changes little; it must still be there for S2072-8's check).
- **V, the last pass's two words** (`## Last pass`, S1): `wviewer::replace_step_mark` writes
  `replace-live` in the place of `replace` while the Command window evaluates a typed command
  (`wviewer::typed_live`), and `wviewer::replace_step_kind`'s first line reads
  `ni {replace replace-live}` where it read `ne {replace}`: ONE WORD in a proc that V did not
  touch (its body in `snap_V1` is Before's), so the join keeps my line. A step that carries
  `replace-live` is a run's plot for what `u` puts back and an ordinary step for the log
  (`$sn_plot` is false for it). `wviewer::plot_step_mark` leaves a typed plot's step unnamed.
  One thing for V to know: `wviewer::replace_step_kind` compares the strips of a step with the
  strips on screen BY PLACE, and a plot under Append can make a strip in the middle (the dB
  strip and the phase's, right under the target), as a plot under Replace can; a strip further
  down then stands one place off at `u`. Nothing of mine changes that rule.
- **JOIN ROWS to add on the merged tree** (the second reader's five, as it wrote them; none
  exists today):
  1. S2072-9 and S2072-10 as they are (the exact sheet with V's `wviewer::step_rows` in the
     path).
  2. A plot under Append that kept the data in view; Results > `Select` of another analysis
     and Ctrl-R; `u`: the session log holds a COMMENT for that `u` (the word `plot` came
     through `wviewer::hist_follow`), and the strips are on the X kind of the data in view.
  3. S2072-11 on the merged tree with a row of another analysis on the sheet at the `u`
     (`wviewer::step_rows` says its lines): the log's new part holds the comment, no
     `wviewer::undo`, and no line of `step_rows`' own.
  4. S2072-8 as it is (the mark `replace`, the strip logarithmic after `u`).
  5. The row for F: the rows `ph(vf(lp)-vf(div))`, `db(vf(lp)-vf(div))` and `lp` plotted in
     single-plot mode make three strips, `lp`, then `dB`, then `deg`, and `ase::ui::plot_apart`
     of the two texts the viewer is handed answers `1` and `2`. It will pass on a merged tree
     WITH F'S BINARY: F hands `ph(` of a difference as a text ending in `atan2d()` and its
     `db(` as one ending in `sqrt() abs() db20()`, F's line in `wviewer::trace_yunit` answers
     `deg` for the first, F enters `atan2d()` among the functions `wviewer::validate_rpn` knows
     (so `wviewer::drawable` says yes), and `atan2d()` is the engine's (`src/save.c`). On my
     tree alone it is red twice over.
- **P (the words of the refusal line, the legend)**: I changed no word of
  `ase::ui::plot_unknown_words` or `ase::ui::plot_refused_line`. RC4 of
  `test_ase_plot_row_cure_2023` lost one expected line (the row `idx4` is no longer refused) and
  its "plotted" list gained `i(@...)`: if P rewrote RC4's lines, keep P's words and drop the
  `idx4` line. The quiz question `ase-out-refused-row-says-what-to-write` as I rewrote it is
  true (the reader read it), and its proof keeps TWO DEAD CLAUSES about the sentence for
  `@m.xm1[id]` (`... a plain current: add that in the Saves tab ...` and `... write that in the
  row ...`), which no plot of a row reaches any more: true of the proc, dead for a user; P's
  to drop or keep.
- **U** (`src/ase_window.tcl`): no proc in common that I know of; `ase::ui::auto_plot` is the
  one to look at.
- **Y** writes `.save @device[id]` for a Saves row `i(@device[id])`: the other direction of the
  same pair of spellings. Nothing of mine reads a save line; `ase::ui::plot_param_name` asks
  the results alone.

## The rows, and how each was seen red

Each red was taken by running MY COPY'S suite file against the binary and the Tcl of the tree
before the change, on the display arm (every row runs there), from the root of my copy:

    XSCHEM=/home/analog/gopw/src/xschem nice -n 15 ionice -c 3 env -u DISPLAY -u WAYLAND_DISPLAY AUDIT_DISPLAY=private SUITE_TIMEOUT=400 tests/headless/run_suites.sh <suite>

(`/home/analog/gbs15/R10/S/run1.sh b disp <suite>`; the binary finds its own share folder,
`/home/analog/gopw/src`, so the Tcl is the unrepaired one; logs `logs/b_<suite>_disp.txt`.)

| suite | before (gopw) | after, display | after, no display | the rows green before |
|---|---|---|---|---|
| `test_unit_own_strip_2071` | 34 red (two of them groups that stop: a third strip is asked and is not there), 9 green | 43 green | 31 green | what the card does not change: the dB row unticked (two strips), a dB row and a phase alone (two strips), two dB rows alone, signals alone, multi-plot mode, the fixture of the old layout, the pure hand-back of `ase::ui::plot_apart_append`, one strip once the dB row and the phase are gone, and the first check of S2071-16 (a refused row beside a dB row and a phase: the tree before had two strips there too) |
| `test_append_plot_undo_2072` | 14 red, 7 green (the 21 checks of the first cut; the 8 checks of S2072-9 to S2072-11 came with the repair pass and were red on the first cut's Tcl: `## Repair pass`) | 29 green (and 31 with `--logdir`: the two checks of S2072-12 run with the action log alone; the last pass) | 4 green | S2072-2 (a plot that adds nothing is no step), four fixture rows, and the two rows of `U` after the `u` that did nothing |
| `test_wave_log_strip_own_x_2073` | 5 red (two of them groups that stop: the procs are not there), 6 green | 14 green | 5 green | what the card does not change: the transient's strip, the linear strip, the result in view, the user's Log X, no background error (twice) |
| `test_ase_param_row_handover_2074` | 12 red, 7 green | 19 green | 8 green | the Calculator's own answers, the rows that are not handed over (S2074-7, S2074-8), the session's rows keep their text, no background error (three times) |

The rows that state the new behaviour were each red there: for 2071 every row that names
three strips, the order, the units, the scale kept, Append's strips, the follow and the walk
with three strips, the four checks of the target strip (S2071-11: the one with a signal
and a phase alone is red there by the target, which the tree before leaves on the phase's
strip) and two of the three checks of S2071-16 (the refused row beside a phase alone: an empty
strip above the phase's on the tree before); for 2072 the length of the undo list, the mark, both walks, the two steps,
the edit that stays, the run's plot, multi-plot mode and the strip's X after `u`; for 2073 the
range read (the procs are not there), the noise strip's window `-9.602 .. 5`, Ctrl-R, the AC
result beside a transient; for 2074 the name (no such proc), the line, the waveform's owner, the
two rows drawn, no refusal, the one line, the plot button and Ctrl-R.

Rows of other suites brought along, each red against my change before it was brought along
(`logs/a_<suite>_disp.txt` of the first chain) and green after:

- `test_phase_own_strip_2022`: OS1 (a dB row has the mark 2, it had 0); OS22 (under Append the
  dB row of that plot now has its strip above the phase's, so the user's strip is one further
  down: the row reads three strips where it read two).
- `test_wave_noise_log_x_2024`: NX4 (the strip of the second file showed `-9.602 .. 6` and
  stored nothing; it shows and stores `0 .. 6`; the transient's strip is still automatic).
- `test_ase_plot_row_cure_2023`: RC4 (the row `idx4`, a device's current alone, is drawn and
  has no line).
- `test_row_legend_and_value_cell_2020`: LG3, LG7, LG8 (two), LG9, VC2: the dB row `db(vf(lp))`
  of their fixtures stands on its own strip now, so the legend they read has one strip more;
  the names and cells they are about are as they were. LG11 (ten checks about the room a name
  has on a strip of n names) plotted signals and dB rows together to fill ONE strip: its
  fixture now has rows of one kind (the repair pass), which the product lays out on one strip.
  All fifteen were red against my change first (`logs/chain3.txt`).
- `test_reload_row_with_no_curve_2021`: RN9 (the dB row on its own strip). RN19 was red against
  the first cut and is green UNCHANGED since the rule "no strip for rows the viewer refuses"
  (Findings, F3).
- `test_wave_ac_axes`: AR4 ("the rows share one log X strip with no unit": the dB row has its
  strip now, which reads `dB`).
- `test_wave_overlay_latest_1780`: three checks OV34 whose road is "a finished run's plot
  under Append, then a real `u`": one more `u` (the run's plot is a step now) and one more
  `U`. The states they assert after it are the ones they asserted: the versions of issue
  1780 come back on their runs beneath my step.

## What changed that nobody asked for (against the code before; each is in an issue file)

1. **A plot under Append into an EMPTY target strip gives each kind its strip** (issue 2071,
   Open 2). Before, a signal and a phase appended into an empty viewer shared the one strip:
   `wviewer::apart_site` answered the empty target for the phase too. Now the empty strip takes
   the rows with no unit when the plot has any, else the first kind that asks (S2071-9).
2. **A strip "reads" a unit also by the rows on it** (`wviewer::strip_unit`), not only by the
   unit its axis shows: a strip of dB rows over a transient is found again by the next Append
   (S2071-12). For a phase strip of an AC result nothing changes (its axis shows `deg`).
3. **One more `u` reaches an edit made before a plot under Append**, and the first plot under
   Append into an empty viewer is a step (issue 2072, Limits and Open 2). Three checks OV34
   of `test_wave_overlay_latest_1780` counted the presses and were brought along.
4. **Where a plot under Append put another analysis in view, its step carries the mark of a
   run's plot**, so `u` after an AC plot appended over a transient's strip brings the strip
   back logarithmic (S2072-8), by the rule the ninth round built for Replace. Since the repair
   pass ONLY there: a plot that kept the data in view is put back exactly (the first cut
   marked every Append step, and `u` then left out a zoom nobody typed: the reader's F1).
   And **the `u` and `U` of a plot's step are a comment in the session log**, under Append
   and under Replace (the reader's F2; card S-c5).
5. **The strip of a second file stores its window** and no longer follows (the card says so;
   issue 2073, Open 1), **and an AC result read beside a transient gets the same rule** as the
   noise result the card names (Open 2).
6. **One note line at every plot that draws a row `@device[parameter]`** (issue 2074, Open 1),
   and such a row's Value cell reads `wave` where the plot had left it `no curve`.
7. **A row with no unit that the viewer refuses readies no strip** when a dB row or a phase is
   drawn beside it (issue 2071, What it does now, 11). Before, such a row and a phase alone
   made two strips, the upper one empty. And **the target strip** is moved to the first strip
   where the plot itself has turned the strip under it into a unit's strip (multi-plot mode
   left); before, with one signal and one phase, it was left on the phase's strip.
8. **The tip of the day of issue 2023 asks about another row** (a bare name): the row it asked
   about is no longer refused.

## The states beside the item that were tried

- **No display**: all four suites run their model rows there (the viewer stood in for by its
  model); nothing new calls `winfo`, `wm`, `raise`, `focus` or `tk`.
- **Multi-plot mode**: as before (S2071-6); under Append a plot's strips go in one `u`
  (S2072-7). Single, multi, single: the target is the first strip (S2071-11).
- **A second subwindow** (New SubWin): the new subwindow holds the strips of the plot
  (S2071-8). **A new tab** (New Win): not driven with three kinds (the phase's row OS13 of
  `test_phase_own_strip_2022` passes).
- **A layout made before the change** (one strip of every kind): S2071-7. **A viewer state
  saved before** with a logarithmic strip of a second file and no window: it loads as saved
  (automatic); the new rule acts only where `wviewer::add_trace` gives a strip its first trace
  (read from the code; not driven).
- **A strip added by hand and a signal plotted by hand**: stays through `u` of an Append
  (S2072-5); the plot's strips stand beside it (OS16, OS21, OS22 of the 2022 suite pass).
- **Shared X Axis on**: three strips in one window (S2071-14).
- **Ctrl-R onto another analysis and back**: all strips follow (S2071-13); the rows `@device[id]`
  keep their waveforms at Ctrl-R (S2074-6); the second file's strip keeps its window (S2073-4).
- **A finished run and the plot button**: both doors in S2071-3, S2072-6, S2074-4/5.
- **Something selected, a bold trace**: `wviewer::plot_undo_open` notes the bold traces as a
  Direct Plot's step does; not driven with a bold trace under Append.
- **A second ASE-L session window on the bench, a campaign under way, `Re-run Point`, a block
  one level down, two xschem on one bench**: NOT driven. None of the four changes writes a file,
  marks a window busy, waits or asks a question; a campaign's points make no plot of the rows.
- **Eight copies of a new suite at once** (COMMON.md, point 55): NOT done: point 57 forbids
  side-by-side runs. The suites poll with a bound (`rw_ready`, the focus loop of `rw_key`) and
  use no fixed wait as a deadline.

## Decisions that are the user's

Each with what was chosen and the alternative; the issue files carry them under Open.

1. (2071) The order of the strips: no unit, dB, degrees. Alternative: the rows' order.
2. (2071) An empty target under Append takes one kind, the others get strips. Alternative: an
   empty target takes the whole plot, as before.
3. (2071) Under Append the rows with no unit still land on the strip you named, also where it
   reads `dB` or `deg` (issue 2022's Open 1 widened to dB). Alternative: they go to a strip
   with no unit.
4. (2072) The step is taken for a finished run's plot too. Alternative: the `~` button only.
5. (2072) The step is put back exactly where the plot kept the data in view, and is the step
   of a run's plot where it brought another analysis into view (card S-c1). Alternative: the
   exact sheet always, which leaves a strip on the other analysis' X after `u`.
6. (2073) The strip stores its window and no longer follows (the card's words). Alternative:
   a change of the engine's fit, not sized.
7. (2073) An AC result beside a transient gets the rule too. Alternative: noise only.
8. (2074) One note line per plot. Alternative: once per session, or none.
9. (2074) A formula over the current keeps issue 2023's line. Alternative: hand it over too.

## What I ran (one process tree at a time, `nice -n 15 ionice -c 3`, `env -u DISPLAY -u WAYLAND_DISPLAY AUDIT_DISPLAY=private`)

Every suite through the copy's own `tests/headless/run_suites.sh` (`/home/analog/gbs15/R10/S/run1.sh`:
one suite after the other, `SUITE_TIMEOUT=400`), `--nogui` for the arm without a display, no
flag for the display arm, `--logdir` for the two suites that read what the Command window was
told or the log itself. The load was read before every start (`cut -d' ' -f1 /proc/loadavg`);
above 14 the launcher slept 60 seconds and read again: 120 seconds waited in the first
cut, 180 in the repair pass, 0 in the last pass (suites and cards). No suite timed out
and none was repeated for load.

THE LAST VERDICT OF EACH SUITE, per arm (`logs/a_<suite>_<arm>.txt`); the last column says on
which pass's state it was taken. The last pass changed five lines of `src/wave_viewer.tcl` (a
step's word for a typed plot, the words of a comment), one suite, the tip of the day and
papers: it ran again the four suites of the item on both arms, 2072 and 2074 with `--logdir`,
the suites that read or count log lines and `test_startup_quiz` on both arms, and the suites
that read a step's word; the others stand as the repair pass left them.

| suite | no display | display | --logdir | run on the state of |
|---|---|---|---|---|
| `test_ac_sum_of_magnitudes_2019` | PASS: ALL PASS (60 checks) | PASS: ALL PASS (61 checks) |  | the repair pass |
| `test_append_plot_undo_2072` | PASS: ALL PASS (4 checks) | PASS: ALL PASS (29 checks) | PASS: ALL PASS (31 checks) | the last pass |
| `test_ase_cosim` | not run | PASS: ALL PASS (342 checks) |  | the repair pass |
| `test_ase_log_seam_0207` | SKIP (the suite skips itself without a display) | PASS: ALL PASS (49 checks) |  | the last pass |
| `test_ase_meas_1443` | not run | PASS: ALL PASS (117 checks) |  | the repair pass |
| `test_ase_outputs_eval` | not run | PASS: ALL PASS (73 checks) |  | the repair pass |
| `test_ase_param_row_handover_2074` | PASS: ALL PASS (8 checks) | PASS: ALL PASS (19 checks) | PASS: ALL PASS (19 checks) | the last pass |
| `test_ase_persist` | not run | PASS: ALL PASS (172 checks) |  | the repair pass |
| `test_ase_plot_difference_1727` | not run | PASS: ALL PASS (209 checks) |  | the repair pass |
| `test_ase_plot_outputs` | PASS: ALL PASS (131 checks) | PASS: ALL PASS (295 checks) |  | the repair pass |
| `test_ase_plot_row_cure_2023` | PASS: ALL PASS (12 checks) | PASS: ALL PASS (32 checks) |  | the repair pass |
| `test_ase_replace_keeps_1765` | PASS: ALL PASS (78 checks) | PASS: ALL PASS (274 checks) |  | the last pass |
| `test_ase_saved_results_1705` | PASS: ALL PASS (79 checks) | not run |  | the repair pass |
| `test_calc_plot` | not run | PASS: ALL PASS (133 checks) |  | the repair pass |
| `test_home_isolation` | PASS: ALL PASS (123 checks) | not run |  | the repair pass |
| `test_issue_stamp` | PASS: ALL PASS (102 checks) | not run |  | the repair pass |
| `test_no_untitled_litter` | PASS: ALL PASS (21 checks) | PASS: ALL PASS (21 checks) |  | the repair pass |
| `test_op_annot` | not run | PASS: ALL PASS (493 checks) |  | the repair pass |
| `test_phase_own_strip_2022` | PASS: ALL PASS (24 checks) | PASS: ALL PASS (45 checks) |  | the repair pass |
| `test_phase_rows_plot_1986` | PASS: ALL PASS (189 checks) | PASS: ALL PASS (189 checks) |  | the repair pass |
| `test_registered_banner_1626` | PASS: ALL PASS (10 checks) | not run |  | the repair pass |
| `test_reload_row_with_no_curve_2021` | PASS: ALL PASS (19 checks) | PASS: ALL PASS (63 checks) |  | the repair pass |
| `test_replay_door_1619` | PASS: ALL PASS (63 checks) | PASS: ALL PASS (65 checks) |  | the last pass |
| `test_row_legend_and_value_cell_2020` | PASS: ALL PASS (27 checks) | PASS: ALL PASS (46 checks) |  | the repair pass |
| `test_startup_quiz` | PASS: ALL PASS (505 checks) | PASS: ALL PASS (590 checks) |  | the last pass |
| `test_unit_own_strip_2071` | PASS: ALL PASS (31 checks) | PASS: ALL PASS (43 checks) |  | the last pass |
| `test_wave_ac_axes` | PASS: ALL PASS (54 checks) | PASS: ALL PASS (67 checks) |  | the repair pass |
| `test_wave_add_graph_undo` | PASS: ALL PASS (22 checks) | PASS: ALL PASS (32 checks) |  | the repair pass |
| `test_wave_axes_dialog_1927` | PASS: ALL PASS (77 checks) | PASS: ALL PASS (220 checks) |  | the last pass |
| `test_wave_axis_undo_and_follow_1971` | PASS: ALL PASS (30 checks) | PASS: ALL PASS (68 checks) |  | the last pass |
| `test_wave_crossdb_trace` | not run | PASS: ALL PASS (130 checks) |  | the repair pass |
| `test_wave_empty_strip_and_undo_1945` | PASS: ALL PASS (29 checks) | PASS: ALL PASS (70 checks) |  | the last pass |
| `test_wave_expr_reattach_1734` | PASS: ALL PASS (35 checks) | PASS: ALL PASS (76 checks) |  | the repair pass |
| `test_wave_fit_zoom_undo_1922` | PASS: ALL PASS (40 checks) | PASS: ALL PASS (161 checks) |  | the last pass |
| `test_wave_grid` | PASS: ALL PASS (514 checks) | PASS: ALL PASS (768 checks) |  | the last pass |
| `test_wave_log_strip_own_x_2073` | PASS: ALL PASS (5 checks) | PASS: ALL PASS (14 checks) |  | the last pass |
| `test_wave_made_strip_x_2027` | PASS: ALL PASS (9 checks) | PASS: ALL PASS (22 checks) |  | the repair pass |
| `test_wave_modes` | PASS: ALL PASS (212 checks) | PASS: ALL PASS (489 checks) |  | the last pass |
| `test_wave_noise_log_x_2024` | PASS: ALL PASS (11 checks) | PASS: ALL PASS (26 checks) |  | the repair pass |
| `test_wave_overlay_latest_1780` | PASS: ALL PASS (167 checks) | PASS: ALL PASS (801 checks) |  | the last pass |
| `test_wave_sigbrowser_i1315` | not run | PASS: ALL PASS (192 checks) |  | the repair pass |
| `test_wave_sigsearch` | not run | PASS: ALL PASS (250 checks) |  | the repair pass |
| `test_wave_split_keeps_axis_kind_1942` | not run | PASS: ALL PASS (79 checks) |  | the repair pass |
| `test_wave_split_strip` | PASS: ALL PASS (80 checks) | PASS: ALL PASS (223 checks) |  | the repair pass |
| `test_wave_subwindows` | not run | PASS: ALL PASS (610 checks) |  | the repair pass |
| `test_wave_zoom_steps_1917` | PASS: ALL PASS (19 checks) | PASS: ALL PASS (125 checks) |  | the last pass |

`tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10s`: terminators: 2 (want 2); hcases: 343 entries, last=headless/test_no_untitled_litter, dups=0; dcases: 285 entries, last=headless/test_no_untitled_litter, dups=0; quiz: complete=1 questions=308 dups=
`tclsh tests/headless/issue_stamp.tcl`: ISSUE-STAMP: ok (0 problems)

Files changed (`git status --short`, the last state):

     M src/ase_window.tcl
     M src/startup_quiz_bank.tcl
     M src/wave_viewer.tcl
     M tests/headless/test_ase_plot_row_cure_2023.tcl
     M tests/headless/test_phase_own_strip_2022.tcl
     M tests/headless/test_reload_row_with_no_curve_2021.tcl
     M tests/headless/test_row_legend_and_value_cell_2020.tcl
     M tests/headless/test_wave_ac_axes.tcl
     M tests/headless/test_wave_grid.tcl
     M tests/headless/test_wave_noise_log_x_2024.tcl
     M tests/headless/test_wave_overlay_latest_1780.tcl
     M tests/run_regression.tcl
    ?? doc/claude/issues/2071-in-single-plot-mode-every-unit-gets-a-strip-of-its-own.md
    ?? doc/claude/issues/2072-a-plot-under-append-is-an-undo-step-of-its-own.md
    ?? doc/claude/issues/2073-waveform-viewer-a-logarithmic-strip-a-plot-makes-for-a-second-file-takes-its-own-x.md
    ?? doc/claude/issues/2074-a-row-that-is-a-devices-parameter-is-drawn-from-the-results-own-name.md
    ?? doc/claude/left_1915_batch/receipts/R10-S-fix.md
    ?? tests/headless/test_append_plot_undo_2072.tcl
    ?? tests/headless/test_ase_param_row_handover_2074.tcl
    ?? tests/headless/test_unit_own_strip_2071.tcl
    ?? tests/headless/test_wave_log_strip_own_x_2073.tcl

## Cards

(As rewritten in the repair pass. Looks for what the user sees, confirm cards for the choices
made, defect cards for older things met and NOT built.)

EVERY CARD is whole in itself: its OWN terminal lines (three; five for L3), typed in a second
terminal from the root of the tree, make a scratch workarea `~/r10try_wa` (18 MB) and start
xschem on the bench with `--norecent` (the copy stays out of File > `Open recent`) and
`--netlist_path ~/r10try_wa/sim` (the netlist and the results of the card's run land in the
workarea, not in `~/.xschem/simulations`). No file of the tree is edited or saved, and nothing
is written into `~/.xschem` but the window's place (`~/.xschem/geometry`, as after any start).
Every card ends with its step to leave: File > `Quit Xschem`, `No` at `Save State?`, and in the
second terminal `cd` and `rm -r ~/r10try_wa`. For a card's next start make the workarea anew.

**EVERY CARD WAS RUN AS TYPED, off screen, on the repair pass's code** (S-c1 once more on the
last pass's, with its new Alt+F5 step; the other cards' steps did not change in the last pass,
only their copied lines): the card's terminal lines
verbatim by a shell in a throwaway HOME (a copy of the user's settings, their key set, the Tip
of the day on), at 1366x768, with nothing added to the start line
(`/home/analog/gbs15/R10/S/reh/typed.sh`, `cards.sh`; the lines in `reh/typed/lines_ac.txt`,
`lines_osc.txt`, `lines_L3.txt`; the steps pressed by `reh/sc/cards.tcl`, sourced from the
HOME's `~/.xschem/colors`). One start per card; logs `reh/logs/card_<card>_a.txt` (L1, L2, L3,
L4, Sc1 to Sc5, S4, O1), and `card_L3_b.txt` for L3 on the tree before the change. What a card
says is seen is what its log holds. Each log ends with what the run left, the same in all
eleven: xschem ended by File > `Quit Xschem` and `No` at `Save State?`; no recent list before or
after; `geometry` the one file written in the settings; the copy of `sky130A` equal to the
tree's; `git status` of the tree's `sky130A` empty; no autosave file; no `untitled` file at the
root. Three things the runs did otherwise than a hand: a path is put into an entry whole, not
key by key (the helper cannot type `~`; the second reader typed the paths key by key, the `~`
included, and the entry took them); the `cp` of card S-c3 is run by the probe, as another
terminal would; the `rm -r` of the step to leave is the launcher's removal of the throwaway
HOME (typed after Quit, when the second terminal is free again).

**The Command window.** At 1366x768 the window `xschem CIW` lies under the main window and the
ASE-L window. Where a card reads it: put the pointer over the main window and press Alt+F5
(the window `xschem CIW` comes to the front: seen in L4, S-c4 and S-c5 with the user's key set),
or click its button in the task bar. There is no menu entry for it.

**The names.** The first cut's cards S3 and S5 are S-c2 and S-c3 here; S1, S2 and S6 are S-c6
to S-c8; S4 and O1 keep their names.

### Look L1 (issue 2071): every unit its own strip

1. In a second terminal, from the root of the tree:
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, click `ngspice_state1`,
   `OK`.
3. Simulation > `Netlist and Run`. Seen: `Status: Ready` on green after about 2 seconds; the
   Waveforms window shows one strip, `out minus`.
4. In the Analyses pane click the box under `Enable` in the row `tran` (it empties).
5. Press the button `-->`; in the form `Add Output` type `db(vf(out))` at `Expression:`, tick
   `Plot`, `OK`.
6. Press `~`. **Seen: THREE strips**: `out minus` on a Y axis of 0.31 .. 110; under it
   `db(vf(out))` on -10 .. 41, in `dB`; last `phout` on -13 .. 180, in `deg`; all three on one
   logarithmic X. (Before the change: two strips, `out minus db(vf(out))` together on
   -10 .. 110 and `phout`.)
7. Press `~` once more. Seen: the same three strips, nothing doubled.
8. File > `Quit Xschem`; at `Save State?` press `No`. In the second terminal: `cd` and
   `rm -r ~/r10try_wa`.

### Look L2 (issue 2072): a plot under Append is an undo step

1. In a second terminal, from the root of the tree:
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, click `ngspice_state1`,
   `OK`.
3. Simulation > `Netlist and Run`. Seen: `Status: Ready` on green; the Waveforms window shows
   one strip, `out minus`.
4. In the Analyses pane click the box under `Enable` in the row `tran`, then press `~`. Seen:
   two strips, `out minus` and under it `phout` in `deg`.
5. In the status bar of the ASE-L window pick `Append` in the box of the plot destination (it
   reads `Replace`).
6. Press `~`. Seen: each strip holds its rows twice (`out minus out minus`, `phout phout`).
7. Put the pointer over the Waveforms window and press `u`. **Seen: just the appended rows are
   off**: the two strips with their rows once, on the axes they had. (Before the change `u`
   went back across the plot of step 4 and took the appended rows with it; with nothing else
   in the list it did nothing.)
8. Press `U` (Shift-u). Seen: the appended rows are back.
9. File > `Quit Xschem`; `No` at `Save State?`. Second terminal: `cd` and `rm -r ~/r10try_wa`.

### Look L3 (issue 2073): a logarithmic strip made for a second results file shows that file's own sweep

1. In a second terminal, from the root of the tree (five lines: the workarea, a small noise
   result of 1 kHz to 100 kHz made with the simulator in it, the start):
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `mkdir -p ~/r10try_wa/sim && printf '%s\n' '* a noise result' 'V1 in 0 dc 0 ac 1' 'R1 in out 1k' 'C1 out 0 1u' '.noise v(out) V1 dec 10 1k 100k' '.end' > ~/r10try_wa/sim/nz.cir`
   `ngspice -b -r ~/r10try_wa/sim/nz.raw ~/r10try_wa/sim/nz.cir`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`; Session > `Load State`, `ngspice_state1`, `OK`.
3. Simulation > `Netlist and Run`. Seen: the Waveforms window shows the transient, `out minus`
   on X 0 .. 1e-07.
4. In the Waveforms window: View > `Signal Browser`. In the entry at the top of the browser
   (left of `Browse...`) type `~/r10try_wa/sim/nz.raw` and press Return. Seen: the noise file
   is in view (the strip turns logarithmic, 3 .. 5), the transient stays loaded.
5. In the same entry type `~/r10try_wa/sim/test_ac_ase.raw` and press Return. Seen: the
   transient is back in view (X 0 .. 1e-07), with the noise file loaded beside it.
6. Graph > `Add Graph`, then Graph > `Add Trace...`: at `Expression:` type `onoise_spectrum`,
   `OK`. **Seen: the new strip is logarithmic and shows the noise file's own sweep, X 3 .. 5
   (1 kHz to 100 kHz).** (On the tree before, the same steps as typed: X -12 .. 5, the range of
   both files, the spectrum in the last two of seventeen decades.) The transient's strip above
   it reads 0 .. 100000, the range of both files, as before.
7. File > `Quit Xschem`; `No` at `Save State?`. Second terminal: `cd` and `rm -r ~/r10try_wa`.

### Look L4 (issue 2074): the oscillator's two current rows plot as saved

1. In a second terminal, from the root of the tree:
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/sky130_oscillator/schematic/sky130_oscillator.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`; Session > `Load State`, `ngspice_state1`, `OK`. Seen in the Measures
   tab: the rows `mx4xm1msky130fdprnfet01v8id` and `mx5xm1msky130fdprnfet01v8id`.
3. Simulation > `Netlist and Run`. Seen: `Status: Ready` on green after about 5 seconds.
4. Put the pointer over the main window and press Alt+F5: the window `xschem CIW` comes to the
   front. **Seen: one line**, `ase: plotting 2 rows under the results' own names for them:
   '@m.x4.xm1.msky130_fd_pr__nfet_01v8[id]' as 'i(@m.x4.xm1.msky130_fd_pr__nfet_01v8[id])',
   '@m.x5...[id]' as 'i(@m.x5...[id])'`, and no line `cannot auto-plot`. The legend of the
   Waveforms window starts with the two rows' names; their Value cells read `wave`. (Before the
   change: two lines `ase: cannot auto-plot 'mx4xm1msky130fdprnfet01v8id' ...`, neither row in
   the legend, both Value cells `no curve`.)
5. Press `~`. Seen: the same line once more; the same fourteen waveforms, none doubled.
6. File > `Quit Xschem`; `No` at `Save State?`. Second terminal: `cd` and `rm -r ~/r10try_wa`.

### Confirm S-c1 (issue 2072, ruling R1): `u` after a plot under Append gives the sheet before the plot, a wheel zoom included

1. In a second terminal, from the root of the tree:
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, click `ngspice_state1`,
   `OK`.
3. Simulation > `Netlist and Run`. Seen: `Status: Ready` on green; the Waveforms window shows
   one strip, `out minus`.
4. Click the box under `Enable` in the row `tran`; press `~`. Seen: `out minus` on Y
   0.31 .. 110, `phout` under it.
5. Put the pointer over the first strip of the Waveforms window and turn the wheel three
   notches up. Seen: its Y window is 16.76 .. 126.5.
6. Pick `Append` in the box of the plot destination; press `~`. Seen: the rows twice.
7. Pointer over the Waveforms window, `u`. **Seen: the rows once AND the Y window still
   16.76 .. 126.5: the sheet before the plot, the wheel's zoom with it.** (In the first cut of
   this item the Y was fitted again, 0.31 .. 110.)
8. Pick `Replace`; press `-->`, `Add Output`: `vf(out)`, tick `Plot`, `OK`; press `~`. Seen:
   the first strip holds `out minus v(out)` (the new row under its signal's name), still on
   16.76 .. 126.5.
9. `u` over the Waveforms window. Seen: `out minus` again, and the Y window is the fitted
   0.31 .. 110: **under Replace a zoom nobody typed still goes** at the `u` of a plot that
   changed the strip's rows (the answer of the ninth round; not changed).
10. In the Analyses pane tick `tran` and untick `ac`; pick `Append`; press `~`. Seen: the
    transient is in view; the first strip holds `out minus out minus` (on a logarithmic X of
    time, as a strip that already held rows keeps its X kind). Then put the pointer over the
    main window and press Alt+F5 (the window `xschem CIW` comes to the front). Seen there: the
    two lines that refuse `phout` and `vf(out)` over a transient.
11. `u` over the Waveforms window. **Seen: `out minus` and `phout` once, both strips on the
    transient's linear X, 0 .. 1e-07: with another analysis appended the X follows the data in
    view.**
12. File > `Quit Xschem`; `No` at `Save State?`. Second terminal: `cd` and `rm -r ~/r10try_wa`.

The choice: the exact sheet where the plot kept the data in view; the viewer's rule for a run's
plot where it brought another analysis into view. The alternative: the exact sheet always
(step 11 would then leave the strips on the AC result's logarithmic X under the transient).

### Confirm S-c2 (issue 2071): an empty target under Append gives each kind a strip

1. In a second terminal, from the root of the tree:
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, click `ngspice_state1`,
   `OK`.
3. Pick `Append` in the box of the plot destination.
4. Click the box under `Enable` in the row `tran`; press `-->`, `Add Output`: `db(vf(out))`,
   tick `Plot`, `OK`.
5. Simulation > `Netlist and Run`. **Seen: the Waveforms window opens with THREE strips**,
   `out minus`, `db(vf(out))` in `dB`, `phout` in `deg`. (Before the change the rows of a plot
   under Append into an empty viewer shared the one strip.)
6. File > `Quit Xschem`; `No` at `Save State?`. Second terminal: `cd` and `rm -r ~/r10try_wa`.

The alternative: an empty target strip takes the whole plot. Read from the suite, not on this
card: with an empty strip at the bottom while a dB strip exists further up, the dB row goes to
the empty target and the phase to the phase strip that exists.

### Confirm S-c3 (issue 2073): the rule also holds for an AC result beside a transient, and the strip stores its window

1. In a second terminal, from the root of the tree:
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, click `ngspice_state1`,
   `OK`.
3. Click the box under `Enable` in the row `tran` (it empties); Simulation > `Netlist and Run`.
   Seen: the AC plot, two logarithmic strips.
4. In ANOTHER terminal (the second one is held by xschem):
   `cd ~/r10try_wa && cp sim/test_ac_ase.raw sim/ac_keep.raw`.
5. Tick `tran` and untick `ac` in the Analyses pane; Simulation > `Netlist and Run`. Seen: the
   transient, `out minus` on X 0 .. 1e-07.
6. Waveforms window: View > `Signal Browser`; in the entry at its top type
   `~/r10try_wa/sim/ac_keep.raw`, Return (the AC file is in view); then type
   `~/r10try_wa/sim/test_ac_ase.raw`, Return (the transient is back, the AC file loaded beside
   it).
7. Graph > `Add Graph`; Graph > `Add Trace...`: `ph(out)` at `Expression:`, `OK`. **Seen: the
   new strip is logarithmic, in `deg`, on the AC file's own sweep, X 0 .. 12 (1 Hz to 1e12 Hz),
   and stores that window**; the transient's strip reads 0 .. 1e+12, the range of both files.
8. File > `Quit Xschem`; `No` at `Save State?`. Second terminal: `cd` and `rm -r ~/r10try_wa`.

The alternatives: noise results only; a strip that stays automatic (a change of the engine's
fit). After a re-run that gives the second file another sweep the strip stays on the window it
stored (the reader's measurement), as a typed range does.

### Confirm S-c4 (issue 2074): a formula over a device's current stays refused, with issue 2023's line

1. In a second terminal, from the root of the tree:
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/sky130_oscillator/schematic/sky130_oscillator.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`; Session > `Load State`, `ngspice_state1`, `OK`. Seen in the Measures
   tab: the rows `mx4xm1msky130fdprnfet01v8id` and `mx5xm1msky130fdprnfet01v8id`.
3. In the Measures tab double-click the row `mx4xm1msky130fdprnfet01v8id`; in the form `Edit
   Output` replace the text at `Expression:` by `-@m.x4.xm1.msky130_fd_pr__nfet_01v8[id]` and
   press Return.
4. Simulation > `Netlist and Run`.
5. Pointer over the main window, Alt+F5. **Seen in the window `xschem CIW`**: `ase: plotting
   the row '@m.x5.xm1.msky130_fd_pr__nfet_01v8[id]' as 'i(@m.x5.xm1.msky130_fd_pr__nfet_01v8[id])',
   the results' own name for it`, and for the formula `ase: cannot auto-plot
   'mx4xm1msky130fdprnfet01v8id' (-@m.x4.xm1.msky130_fd_pr__nfet_01v8[id]): unknown token ...;
   the results hold it as 'i(@m.x4.xm1.msky130_fd_pr__nfet_01v8[id])': write
   'it(@m.x4.xm1.msky130_fd_pr__nfet_01v8[id])' for it in the row (double-click it in the
   Measures tab)`. The Waveforms window draws the other row and not this one.
6. File > `Quit Xschem`; `No` at `Save State?` (the bench's saved state is not written).
   Second terminal: `cd` and `rm -r ~/r10try_wa`.

The alternative: the hand-over rewrites such a name inside a formula too, as the Calculator
reads it.

### Confirm S-c5 (issue 2072, ruling R2): the `u` of a plot is a comment in the session log

1. In a second terminal, from the root of the tree:
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, click `ngspice_state1`,
   `OK`.
3. Simulation > `Netlist and Run`. Seen: `Status: Ready` on green; the Waveforms window shows
   one strip, `out minus`.
4. Click the box under `Enable` in the row `tran`; press `~`.
5. Pick `Append`; press `~`.
6. Pointer over the Waveforms window, `u`.
7. Pointer over the main window, Alt+F5. **Seen in the window `xschem CIW`, the line**
   `# wviewer::undo sky130_tests_ase/test_ac/(unsaved): a plot of ASE-L's rows is taken back;
   the plot is not in this log, so a replay takes nothing back for it`.
8. `U` over the Waveforms window, then Alt+F5 over the main window. Seen: `# wviewer::redo
   ...: a plot of ASE-L's rows is brought back; ...`. The session's log file (its name is in
   the title of the Command window, `/tmp/Xschem.log.<n>`) holds the two comment lines.
9. File > `Quit Xschem`; `No` at `Save State?`. Second terminal: `cd` and `rm -r ~/r10try_wa`.

Before, the log held `wviewer::undo <session>` and no line for the plot, and a replay of it
(Tools > `Replay action log...`) took back the edit made before the plot. The alternative: log
the plot itself (a finished run's plot has no press to log, and a replayed press plots
whatever results are on disk then).

### Confirm S4 (issue 2072): a finished run's plot under Append is a step too

1. In a second terminal, from the root of the tree:
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, click `ngspice_state1`,
   `OK`.
3. Simulation > `Netlist and Run`. Seen: `Status: Ready` on green; the Waveforms window shows
   one strip, `out minus`.
4. Click the box under `Enable` in the row `tran`; press `~`. Seen: `out minus`, `phout`.
5. Pick `Append`; Simulation > `Netlist and Run`. Seen: the rows twice.
6. `u` over the Waveforms window. Seen: the rows that run drew are off.
7. File > `Quit Xschem`; `No` at `Save State?`. Second terminal: `cd` and `rm -r ~/r10try_wa`.

The alternative: a step for the `~` button only.

### Confirm S-c6 (2071): the order of the strips is no unit, dB, degrees

Seen in L1, step 6. The alternative: the order of the rows in the Outputs pane. A dB row over
a transient stands on its own strip too (row S2071-12).

### Confirm S-c7 (2071): a voltage and a current share the first strip

Seen in L4, step 4: the two currents (microamperes) lie flat on the strip of the volts. The
viewer knows the units `dB` and `deg` and no other. The alternative, not built: a strip for
the currents.

### Confirm S-c8 (2074): one line at every plot that draws such a row

Seen in L4, steps 4 and 5. The alternative: once per session, or no line. With it, read by
the second reader and written in issue 2074's Limits: a row with no name of its own shows
`i(@device[id])` in the legend, and with the plain current ticked too the current is drawn
twice.

### Defect O1 (older, NOT built; the user's to choose): under Replace a plot that takes none of ASE-L's rows out is no undo step

1. In a second terminal, from the root of the tree:
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, click `ngspice_state1`,
   `OK`.
3. Simulation > `Netlist and Run`. Seen: `Status: Ready` on green; the Waveforms window shows
   one strip, `out minus`.
4. In the Measures tab click the box under `Plot` of the rows `out`, `minus` and `phout` (each
   empties); press `~`. Seen: the strip of the Waveforms window is empty.
5. Click the box under `Plot` of the row `out` (ticked); press `~`. Seen: `out` is drawn.
6. Pointer over the Waveforms window, `u`. **Seen: `out minus`**: one press took the plot of
   step 5 off AND undid the emptying of step 4. The sheet before the plot of step 5, the empty
   strip, is not what comes back.
7. File > `Quit Xschem`; `No` at `Save State?`. Second terminal: `cd` and `rm -r ~/r10try_wa`.

Why: under Replace the step is the one taken where ASE-L's rows leave; a plot that finds none
to take out (step 5) takes no step. The card `plot-under-append-is-no-undo-step` says "as under
Replace" and does not know this case. To choose: such a plot takes a step too, or it stays.

### Defect O2 (older, known, issue 1971): `u` after a second plot of the same rows shows nothing

Seen in the first cut's run of L2 (`reh/logs/firstcut/typed_ac_a.txt`, step 8): after the
appended rows are off, the next `u` takes the step of a plot that had put the same rows back:
the picture does not change (the undo list goes from `2 1` to `1 2`).

### The second reader's "What changed that nobody asked for", point by point, and its card

1. `u` after a plot under Append dropped a stored Y zoom, and across analyses a typed X: cured
   for the same analysis by R1; the cross-analysis case stays as the viewer's rule: **S-c1**.
2. A replay of the log after an edit, a plot under Append and `u` ended on another sheet; a `u`
   after such a plot is logged: cured by R2 (a comment): **S-c5**.
3. Append into an EMPTY target strip: a strip for each kind: **S-c2**.
4. One more `u` reaches an edit made before a plot under Append: the card's own answer: **L2**
   (and S4 for a run's plot).
5. A second file's logarithmic strip stays on its first window; also for an AC file beside a
   transient: **S-c3** (and L3).
6. Rows `@device[id]` are drawn on four saved benches, one note line at every plot; a row with
   no name shows `i(@device[id])`; the plain current ticked too is drawn twice: **L4**,
   **S-c8** (and issue 2074, Limits).
7. A dB row over a transient stands on its own strip: **S-c6**.
8. The tip of the day of issue 2023 asks about another row: no card (the join with item P).

## Gaps I know of

- **Every card ran as typed** in the repair pass (L3 with steps for a hand; S-c2, S-c3, S4 and
  O1 too). Not on a card: the dB row that goes to an empty target at the bottom while a dB
  strip exists further up (the reader's `p4.tcl` h2; issue 2071, What it does now, 7).
- **Only 1366x768 in the user's form.** The cards were run at 1366x768; the suites run at the
  launcher's 1920x1080. No form, box or sentence over a status bar was added, so nothing was
  measured for placement; the one new sentence is a line of the Command window, which wraps
  (`wraps=char`, seen mapped at 1366x768 in `typed_osc_a.txt`).
- **Not driven**: a second ASE-L session window on the bench, a campaign under way, `Re-run
  Point`, a block one level down, two tabs of the viewer under Append, a saved viewer state
  read back from a file written before the change (the layout of before is made in the suites
  by a plot with the marks switched off), `f` on the strip of a second file (issue 2073,
  Limits: read from the code).
- **Stock ngspice**: the cards ran with the copy of the user's build
  (`/home/analog/gbs15/R9/simbin/ngspice`). Nothing of the four changes leans on a thing only
  that build has: 2074 asks the results what they hold, whatever wrote them (a results file
  that holds `@device[id]` under that very name is plotted as it is: row S2074-8).
- **Eight copies of a suite at once** (COMMON.md, point 55): not done; point 57 forbids it.
- **Which suites were run.** The brief's family and fences on both arms, and beside them every
  registered suite I could find that plots ASE-L's rows with a dB or a phase row among them,
  plots under Append, counts undo steps after a plot, or draws a trace of another database on
  a fresh strip: on both arms `test_row_legend_and_value_cell_2020`,
  `test_reload_row_with_no_curve_2021`, `test_ac_sum_of_magnitudes_2019`,
  `test_wave_overlay_latest_1780`, `test_ase_plot_outputs`, `test_ase_replace_keeps_1765`,
  `test_wave_expr_reattach_1734`, `test_wave_ac_axes`; on the display arm alone
  `test_wave_subwindows`, `test_wave_crossdb_trace`, `test_wave_axes_dialog_1927`,
  `test_wave_split_keeps_axis_kind_1942`, `test_ase_plot_difference_1727`, `test_ase_persist`,
  `test_calc_plot`, `test_wave_sigbrowser_i1315`, `test_wave_sigsearch`,
  `test_ase_outputs_eval`, `test_ase_meas_1443`, `test_op_annot`, `test_ase_cosim`. FOUR of
  these were red against the first cut and none of the four is in the brief's list (2020,
  2021, 1780, `test_wave_ac_axes`): their rows are brought along. The other registered suites
  of `src/wave_viewer.tcl` and `src/ase_window.tcl` were NOT run (point 57: no sweeps); the
  full regression is the driver's.
- `doc/claude/TEST_LESSONS.md` is not edited (several items would meet in that file); the
  lessons are below.

## Findings

On my own work, read as a second reader would; and older things met.

### F1 (LOW, made by this pass, cured in it): the target strip after multi-plot mode

A first plot made in multi-plot mode with a signal, a dB row and a phase, then single-plot
mode: the target was left on the phase's strip (the tree before answered the first strip
there, because the dB row had no strip of its own; with one signal and one phase the tree
before left it on the phase's strip too: probe `probes/d2.tcl`, `logs/probe_d2_a_firstcut.out`
and `probe_d2_b.out`). Cured: `wviewer::auto_plot_strips` moves the target to the
first strip where the plot itself turns the strip under it into a unit's strip, and leaves a
dB or phase strip that the user made the target (`wviewer::target_unit_note`: the unit is
noted before Replace empties the strip; probe `probes/d4.tcl` shows the tree before keeps such
a target). Rows S2071-11 (four checks, all red on the tree before; the one with a signal and
a phase alone by the target alone).

### F2 (LOW, made by this pass, cured in it): the step could stay open

The first cut closed the step at the very end of `ase::ui::auto_plot`; anything that ended the
plot after the rows left the step in the list without its mark (seen on the arm without a
display, where the stand-in for the viewer raises after the rows). The close now sits right
after the loop that adds the rows.

### F3 (MEDIUM, made by this pass, cured in it): an empty strip for a refused row with no unit

Found by `test_reload_row_with_no_curve_2021` (RN19), which the brief's family does not name:
with a dB row, a phase and one row with no unit that the viewer refuses (a bare name the
results lack), the first cut readied a strip for that row and left it empty, a third of the
viewer, at every plot. The tree before had the same hole for such a row beside a phase alone
(two strips, the upper one empty). Cured in `ase::ui::plot_apart`: where no row with no unit can
be drawn, those rows take the mark of the first kind that is drawn (rows S2071-16; the one
with the phase alone is red on the tree before).

### F4 (LOW, older, NOT cured): under Replace a plot that takes no row of ASE-L's out is no undo step

Defect card O1. The sibling of issue 2072 at the Replace door: the card says "as under
Replace", and under Replace this case has the very defect the card describes for Append.

### F5 (note, older): the stand-in viewer of `tests/headless/ase_rows_lib.tcl` ends every plot with an error

On the arm without a display `ase::ui::auto_plot` raises `key "win_path" not known in
dictionary` after the rows are in (the stand-in's window record has no `win_path`);
`ase::ui::plot_outputs` catches it. The rows of the four suites of the ninth round and of mine
read the model before that point, so they hold; a row that reads something the plot does AFTER
its rows would pass or fail for the wrong reason there. Probe `probes/d1.tcl`.

### F6 (LOW, mine, by the card's letter): a formula over a device's current is still refused

`-@m.x4...[id]` keeps issue 2023's line while the Calculator reads the row. The card names the
row that is the name alone; widening is one loop over the row's names (issue 2074, Open 2).

### F7 (the reader's F2, MEDIUM; CURED in the repair pass at both doors): a replay of the session log took back the edit before a plot

Looked at with `--logdir` in the first cut (probe `probes/d3.tcl`, `logs/probe_d3_a.out`): the
log held `ase::ui::set_plot_dest <session> append`, `wviewer::undo <session>` and
`wviewer::redo <session>`, and NO line for either press of `~`. The second reader showed what
that does: a replay (Tools > `Replay action log...`) of an edit, a plot under Append and `u`
takes back the EDIT, where the session took back the plot; made by this item at the Append
door, older at the Replace door. Cured by ruling R2: the `u` and `U` of a plot's step are a
comment (`wviewer::history_step`); rows S2072-11. What stays, in issue 2072's Limits: the plot
itself is not in the log, so a replay makes none.

### F8 (the reader's F1, HIGH; CURED in the repair pass): the mark on every Append step dropped a zoom nobody typed at `u`

My decision 5 of the first cut. `## Repair pass`, R1; rows S2072-9 and S2072-10.

### F9 (the closing read's C1, MEDIUM, made by R2's cure at a rare door; CURED in the last pass): a typed plot's `u` was a comment

A plot typed in the Command window is in the log; with its `u` written as a comment a replay
kept the plot the session took back. `## Last pass`, S1; row S2072-12.

## What the driver must decide

(The last state, after the repair pass.)

1. **The quiz question of issue 2023** (`ase-out-refused-row-says-what-to-write`) was rewritten
   by me because 2074 makes its premise untrue; its proof keeps two dead clauses; P owns that
   line's words: join by hand.
2. **Rows of other items' suites brought along** (2022: OS1, OS22; 2023: RC4; 2024: NX4; 1780:
   three checks OV34; 2020: LG3, LG7, LG8 twice, LG9, VC2, and the rows of group LG11's
   fixture; 2021: RN9; `test_wave_ac_axes`: AR4; `test_wave_grid`: one name in GZP33's list):
   if P, V or F changed the same checks, keep their words and my values.
3. **F4 / defect card O1** (Replace's plot that takes no row out is no step): the user's.
4. **Item V**: the step's words (`replace`, `plot`, and since the last pass `replace-live`),
   the one word changed in `wviewer::replace_step_kind`, where my lines of
   `wviewer::history_step` go in V's version, and the five JOIN ROWS are in `## Join with F, P,
   V and U`; V's rows 2085 and 2086 meet them.
5. **The JOIN ROW for item F** (the phase and the dB of an AC difference on their strips) is
   written out in the join section and is to be added once F's line is in.

## Lessons for `doc/claude/TEST_LESSONS.md` (not written there: several items would meet in that file)

- **A `pcall` around a setter hides a wrong proc name.** `pcall wviewer::set_target $key 0`
  (no such proc) answered an error string that nothing read, and the row passed because the
  target happened to be 0 already. A row that sets something through `pcall` reads the answer,
  or the thing set.
- **A step opened in one place and closed at the end of a long proc** stays open when anything
  in between ends the proc: close it right after the change it brackets.
- **The quiz bank's proofs quote whole lines of procs**: before changing a line of a shared
  proc, `/usr/bin/grep -nF '<the line>' src/startup_quiz_bank.tcl tests/headless/*.tcl`.
- **Counting reds by row name**: a group that stops at an error is ONE red line for all its
  rows; `run_suites.sh` prints only the failing lines, so the rows green before are the suite's
  rows minus the failing names minus the rows of the stopped groups.
- **The viewer's stand-in on the arm without a display raises after the rows** (F5): a row
  there reads the model, never what the plot does after its rows.
- **A probe that is sourced ends at a top-level `return`, without a word.** A line left over
  from an edit, `return "..." }`, at the top level of the probe file ended the `source` there:
  the steps after it were never armed, the window came up and sat idle until the launcher's
  limit. `info complete` cannot see it. After an edit of a probe, run it once and read its
  first line before chaining it.
- **A click's `-time` is a small number**: `clock milliseconds` is too large for
  `event generate`.

## Repair pass

After the second reading (`/home/analog/gbs15/driver/verify10_S.md`: 1 HIGH, 1 MEDIUM, 6 LOW) and
the rulings `/home/analog/gbs15/R10/rulings10_S.md` (R1 to R6), 9 December, from 01:46. Built
exactly R1 to R6. Nothing committed; `snap.sh S 2` taken. The reader's probes were reused
(`/home/analog/gbs15/R10/Sv/probes/p9.tcl`, `p7.tcl`, `p2.tcl`, `p2r.tcl`: their roads are now
rows S2072-9 to S2072-11).

### What changed in the code (two files, Tcl only; nothing rebuilt)

- `ase::ui::auto_plot` (`src/ase_window.tcl`), two places: (1b) `set was2072 {}` and, under
  Append, the analysis in view read into it before the plot's load; (3) the close block: the
  mark is `wviewer::replace_step_mark` only where the plot put another analysis in view, else
  `wviewer::plot_step_mark`.
- `wviewer::plot_step_mark` (`src/wave_viewer.tcl`), NEW, beside `wviewer::replace_step_mark`:
  the fourth word `plot` on the step just pushed.
- `wviewer::history_step` (`src/wave_viewer.tcl`), one place: the log line of a plot's step is a
  comment.
- Suites: `tests/headless/test_append_plot_undo_2072.tcl` (S2072-9, S2072-10, S2072-11 new;
  one check of S2072-1 turned; one check of S2072-8 reads the mark too);
  `tests/headless/test_row_legend_and_value_cell_2020.tcl` (group LG11: rows of one kind in
  place of the stand-in for `ase::ui::plot_apart`, the reader's F6).
- Papers: issues 2071, 2072 (stamp `open=5`), 2074; this receipt (the join section, `## Cards`).

### R1 (the reader's F1, HIGH): BUILT WITH THE CONDITION, not "no mark at all"

"The plot put another analysis' data in view" is told in six lines: the `type` of
`wviewer::attach_db_of $key` (the analysis of the data in view) is read before the plot's load
into `was2072`, and in the close block compared with the same `type` after the rows are in.
Where they differ (and something was in view before) the step gets `wviewer::replace_step_mark`,
as in the first cut; where the plot kept the data in view the step gets the word `plot` alone
(`wviewer::plot_step_mark`), on which `wviewer::replace_step_kind` does nothing: `u` puts back
the sheet of before the plot exactly. The word is needed for R2 (the `u` of an Append plot
must be known as a plot's for the session log) and for the status word of a press that shows
nothing; `wviewer::history_step` already used it for the step it pushes on the other stack.
Replace is not changed. Kept: one step per plot, the step given back when nothing was drawn,
`U`.

Rows (display; `tests/headless/test_append_plot_undo_2072.tcl`):

- **S2072-9** (new): three notches of the wheel over the strip, a plot under Append, `u`: the
  row is off and the strip draws exactly the axes of before the plot; `U`: the row back on the
  axes of after the plot. RED FIRST on the first cut's Tcl (before the change; my copy as it
  stood, `run1.sh a disp` and `a logdir`; logs `logs/p2/red_firstcut_2072_disp.txt`,
  `red_firstcut_2072_logdir.txt`): the axes after `u` were not those of before the plot (the
  Y was fitted again); the `U` check was green.
- **S2072-10** (new): the fold case of the reader's `p7.tcl` (a zoom on X and Y, Graph > `Add
  Graph`, Graph > `Delete Empty Strips`, a plot under Append, `u`): the strip draws and stores
  X 3 .. 4 and Y 0.2 .. 0.6 again. RED FIRST the same way (the stored Y was left out).
- **S2072-1, the check that turned**: OLD "the step carries the mark of a plot's step, as the
  step of a plot under Replace does", value `replace`; NEW "the step is named a plot's step and
  carries no mark of a run's plot under Replace", value `plot` (both arms; the plot of that row
  keeps the AC result in view).
- **S2072-8 stays as it is** (an AC plot appended over a transient's strip, `u`: the strip is
  not left on the transient's linear X), and its fixture check now also reads the mark,
  `replace`.

### R2 (the reader's F2, MEDIUM): the `u` and `U` of a plot's step are a comment in the session log

`wviewer::history_step` writes, for a step it knows as a plot's (`$sn_plot`: the fourth word
`replace` or `plot`), the line

    # wviewer::undo <session>: a plot of ASE-L's rows is taken back; the plot is not in this log, so a replay takes nothing back for it

(`# wviewer::redo ...: ... is brought back; ...` for `U`) in place of `wviewer::undo <session>`.
At Append and at Replace alike; an ordinary step's line is as it was.

Rows (display; with `--logdir` the log file itself is read, `xschem get actionlog_filename`,
else what the two seams hand `xschem log_action`): **S2072-11**, five checks: the session (a
strip added by hand, a plot under Append by the real `~` button, a real `u`: the plot is taken
back and the added strip stays); the log's new part holds a comment and no `wviewer::undo`;
the replay of that part (`replay_action_log`, the proc of Tools > `Replay action log...`) on
the sheet as it was ends with the added strip in place; the same three at the Replace door in
one check; an ordinary step's `u` and `U` are `wviewer::undo <session>` and
`wviewer::redo <session>`. RED FIRST on the first cut's Tcl, in the same two runs: the log held
`wviewer::undo rw/tbrw/lga`, the replay at the Append door ended on `{lp div}` with the added
strip gone, and the Replace door's check likewise (`wviewer::undo rw/tbrw/lgr`, the strip
gone); the session check and the ordinary step's check were green.

The rows that count or read log lines stayed green and none was turned: `test_wave_modes`
(MG16), `test_wave_axes_dialog_1927`, `test_wave_fit_zoom_undo_1922`,
`test_wave_zoom_steps_1917`, `test_replay_door_1619`, `test_ase_log_seam_0207`,
`test_ase_replace_keeps_1765`, `test_wave_overlay_latest_1780` (both arms, below).

What a replay still cannot do is in issue 2072's Limits: the plot is not in the log, so the
replayed sheet holds the session's edits and none of its plots.

### R3 (papers)

- Issue 2072: what the step is and what `u` puts back in each of the two cases, in the user's
  terms; the session log; three new Limits (the cross-analysis case, Replace's zoom, what a
  replay cannot do); Open 4 (which step it is) and Open 5 (Replace's plot that is no step).
- Issue 2074: the four saved benches it reaches (`sky130_oscillator`, `test_jfet`,
  `charge_pump`, `test_sweep_mos_w`) and what the reader measured on `test_jfet`; two Limits
  (a row with no name is shown as `i(@device[id])`; with the plain current ticked too the
  current is drawn twice).
- Issue 2071: the reader's F8 in its Limits (a row COMPUTED from dB values or phases reads no
  unit); its "Rows" names the eleven checks of five other suites that were brought along.
- The reader's F6: group LG11 of `test_row_legend_and_value_cell_2020` no longer stands in for
  `ase::ui::plot_apart`: its fixture has rows of one kind (`db(vf(lp))+0` and
  `db(vf(lp)/vf(div))+0` where it had the two dB rows), laid out by the product; its ten
  checks are green (the names they read are the new rows').

### R4 (the reader's F7, my F4; older, NOT built): defect card O1 with hand steps

Card O1 in `## Cards`, six steps for a hand, run as typed (`reh/logs/card_O1_a.txt`): after a
plot with no Plot box ticked has emptied the viewer (undo list `1 0`), a plot of one row is no
step (the list stays `1 0`), and one `u` takes that row off AND brings the two rows of the
first plot back. Also Open 5 of issue 2072. The user's to choose.

### R5 (cards)

`## Cards` is rewritten:

- every card carries its own terminal lines and its start line with `--norecent` (L4 and S-c4
  the oscillator's; L3 five lines, a small noise result made with the simulator in the
  workarea among them);
- where a card reads the Command window it says how the window `xschem CIW` is brought to the
  front: Alt+F5 with the pointer over the main window (seen to work with the user's key set in
  L4, S-c4 and S-c5), or its button in the task bar; there is no menu entry for it;
- **L3 has steps for a hand**, driven through the widgets first (`reh/sc/card_x.tcl`,
  `reh/logs/x_L3.txt`): View > `Signal Browser`, the entry at its top (the code calls it
  Location; the browser shows no such label, the entry stands left of `Browse...`), Return;
  then Graph > `Add Graph` and Graph > `Add Trace...`. Run as typed on my copy (X `3 .. 5`) and
  on the tree before (X `-12 .. 5`);
- the first cut's S3, S4, S5 and O1 ran as typed (S3 is S-c2, S5 is S-c3);
- confirm cards S-c1 to S-c5 as ruled, S-c6 to S-c8 for my other choices (seen in L1 and L4);
- every point of the reader's "What changed that nobody asked for" has its line and its card.

ALL ELEVEN CARDS RAN AS TYPED at 1366x768 on the pass's code, every step seen, the step to
leave included (L1, L2, L3, L4, S-c1, S-c2, S-c3, S-c4, S-c5, S4, O1; `reh/cards.sh`). Two
things came out of the runs and are on the cards: under Replace a zoom nobody typed still goes
at `u` (S-c1, step 9: seen), and after a transient appended on an AC plot the strip that took
the rows shows time on a logarithmic X until `u` (S-c1, step 10: a strip that already held
rows keeps its X kind; older, the viewer's rule at Append, not this item's).

Three starts of mine went wrong and were stopped or timed out, none on the user's screen and
none leaving a file behind: the first exploring run for L3 was handed a relative probe path
(the probe was never read; I stopped my own xschem by its pid); cards S4 and O1 once ran with
a leftover line in the probe, a `return` at the top level of the sourced file, which ended the
probe before its steps (S4 ran into the launcher's 300 s limit, O1 I stopped by its pid); the
first S-c4 runs stopped at a step of the probe (a click time too large for the X server; a
window asked for after it had closed). Each was run again, whole.

### R6 (the join)

`## Join with F, P, V and U` now says, for item V, exactly which line sets the mark and when
(block (3) of `ase::ui::auto_plot`: `wviewer::replace_step_mark` only where the analysis in
view changed, else `wviewer::plot_step_mark`), what `wviewer::history_step` writes for a
plot's step, the JOIN ROW for item F's line in `wviewer::trace_yunit` (the phase and the dB of
an AC difference on their strips), and for item P the two dead clauses of the rewritten quiz
question and row RC4. The reader's list of procs stands (it found my list whole); the pass
adds `wviewer::plot_step_mark` (new) and `wviewer::history_step` (one place) to it.

### What was run on the pass's state

One process tree at a time, `nice -n 15 ionice -c 3`, the load read before every start
(strictly above 14 waits 60 seconds); the chains were started detached and waited for
(`p2_chainA.sh`, `p2_suites.sh`, `p2_extras.sh`, `reh/cards.sh`). The table of `## What I ran`
holds the last verdict of every suite and says for each that it is of the pass's state:

- my four suites once per arm: 2071 43 / 31, 2072 29 / 4, 2073 14 / 5, 2074 19 / 8 checks
  (display / no display), and 2072 and 2074 with `--logdir` (29 and 19): all green;
- the family and the suites whose rows were brought along, once per arm: green;
- `test_wave_grid` and the suites that read or count log lines or stand beside
  `wviewer::history_step` (`test_ase_log_seam_0207` skips itself on the arm without a
  display and ran with a display, where the launcher gives it the action log; `test_wave_modes`, `test_wave_axes_dialog_1927`,
  `test_wave_fit_zoom_undo_1922`, `test_wave_zoom_steps_1917`, `test_replay_door_1619`,
  `test_ase_log_seam_0207`, `test_ase_replace_keeps_1765`, `test_wave_overlay_latest_1780`,
  `test_wave_add_graph_undo`, `test_wave_empty_strip_and_undo_1945`,
  `test_wave_axis_undo_and_follow_1971`), on both arms: green, no row turned;
- the fences (`test_startup_quiz` on both arms after the quiz's last edit, `test_issue_stamp`,
  `test_home_isolation`, `test_ase_saved_results_1705`, `test_registered_banner_1626`,
  `test_no_untitled_litter`): green;
- the twelve suites outside the family that the first cut ran on the display arm, once more
  there: green;
- `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10s` and
  `tclsh tests/headless/issue_stamp.tcl`: as the section `## What I ran` quotes them;
  `sh /home/analog/gbs15/R10/snap.sh S 2` taken.

The tip of the day of issue 2072 (`wv-append-plot-is-an-undo-step`) says since this pass that
the windows come back with the rows, and its proof reads `wviewer::plot_step_mark`.

## Last pass

After the closing read (`/home/analog/gbs15/driver/verify10_S2.md`: the pass holds, 0 HIGH, 1
MEDIUM made by R2's cure at a rare door, 3 LOW) and the rulings
`/home/analog/gbs15/R10/rulings10_S2.md` (S1 to S4), 9 December, from 02:54. Built S1 to S4,
nothing else. Nothing committed; `snap.sh S 3` taken.

### S1 (the reader's C1): BUILT, five lines of code in `src/wave_viewer.tcl`

A plot typed in the Command window (`ase::ui::plot_outputs <session>`) is a live line of the
session log, so the `u` and `U` of its step must be live lines too. "The plot's own line is in
the log" is told where the step is named: `wviewer::typed_live` (new, one line) answers 1
while the Command window evaluates a typed command (`ciw_exec` has its capture of `puts`,
`::ciw_saved_puts`, in place for exactly that time, and writes the command to the log once it
has run). The typed mark of issue 1930 alone would not do: the Execute TCL dialog sets it too
and writes no line.

- `wviewer::replace_step_mark` (one line): the fourth word is `replace-live` in the place of
  `replace` when `wviewer::typed_live` says so. Both doors go through this proc
  (`wviewer::owned_clear` under Replace, block (3) of `ase::ui::auto_plot` under Append where
  the plot put another analysis in view).
- `wviewer::replace_step_kind` (one word): its first line reads `ni {replace replace-live}`, so
  what `u` puts back is the same for both words.
- `wviewer::plot_step_mark` (one line): a typed plot's step is left unnamed, an ordinary step.
- `wviewer::history_step` (the comment's words, one line): nothing else changed there. Its
  `$sn_plot` reads `replace` and `plot` as before, so a step with `replace-live` or with no
  word writes the live `wviewer::undo <session>` / `wviewer::redo <session>`, and the step it
  pushes on the other list for it carries no word, so the `U` is live too. The comment for `U`
  now ends `... is brought back; the plot is not in this log, so a replay brings nothing back
  for it`; the one for `u` is as it was.

Row, RED FIRST: **S2072-12** of `tests/headless/test_append_plot_undo_2072.tcl` (two checks,
display arm WITH the action log only: the typed line is written by the Command window itself,
so the row reads the log file and says `skip:` without `--logdir`): a strip added by hand, the
plot typed in the Command window, a real `u`; the log's new part; its replay on the sheet as
it was. Red on the repair pass's Tcl, before the change
(`run1.sh a logdir test_append_plot_undo_2072`, log `logs/p3/red_pass2_2072_logdir.txt`): at the
Append door the log's part held no `wviewer::undo` and the replay ended on `{lp div lp div}`
with the undo list `2 0` where the session ended on `{lp div}` with `1 1`; at the Replace door
the replay's undo list was `2 0` against the session's `1 1`. Green after it: the log holds
`wviewer::add_graph`, (`ase::ui::set_plot_dest`,) `ase::ui::plot_outputs`, `wviewer::undo`, and
the replay ends on the session's sheet with the session's undo list, at both doors.

What S1 does not reach is in issue 2072's Limits: a plot made while a log is replayed from the
menu (the replay runs with the log switched off, which Tcl cannot ask) keeps the comment; a
plot typed in the Execute TCL dialog writes no line and is the button's.

### S2 (C2, the cards)

- Every card now carries its own terminal lines and its start line, written out (L2, S-c1,
  S-c2, S-c3, S-c4, S-c5, S4 and O1 had "As L1 / L4, steps 1 to 3").
- S-c3, step 4: the `cp` is typed in ANOTHER terminal (the second one is held by xschem), with
  its `cd`.
- S-c1, step 10: the Alt+F5 step before the Command window is read. Every other step that
  reads the Command window had it (L4 step 4, S-c4 step 5, S-c5 steps 7 and 8).
- Rerun as typed: S-c1 alone (the one card whose steps changed in more than the copied lines),
  at 1366x768, `reh/logs/card_Sc1_a.txt`: at step 10 Alt+F5 over the main window brings the
  window `xschem CIW` to the front and the two refusal lines are read there.

### S3 (C3, the tip)

`wv-append-plot-is-an-undo-step`: its `why` says the windows come back "where the plot kept the
same analysis in view" and, for the other case, that "after a plot that brought another
analysis into view their X follows the data in view" (398 characters; the sentence "Two plots
under Append are two steps" went to make room). Its proof reads the same lines of code.

### S4 (C4, the join section)

`## Join with F, P, V and U` names item V's `wviewer::step_follow`, `wviewer::stack_follow`,
`wviewer::hist_follow` and `wviewer::step_rows` and what they do with my step's word; says
where my lines of `wviewer::history_step` go in V's version (in the place of V's one log line,
between V's `wviewer::state_apply` and its `wviewer::step_rows`); names the last pass's word
`replace-live` and the one word changed in `wviewer::replace_step_kind` (a proc V did not
touch); and lists the reader's five JOIN ROWS as it wrote them, F's row among them.

### What was run on the last pass's state

One process tree at a time, `nice -n 15 ionice -c 3`, the load read before every start (never
above 14 in this pass: no wait); the chain was started detached (`p3_suites.sh`). All green:

- the four suites of the item, display / no display: 2071 43 / 31, 2072 29 / 4, 2073 14 / 5,
  2074 19 / 8 checks; 2072 and 2074 with `--logdir`: 31 and 19 (S2072-12's two checks run
  there);
- the suites that read or count log lines, on both arms: `test_wave_modes`,
  `test_wave_axes_dialog_1927`, `test_wave_fit_zoom_undo_1922`, `test_wave_zoom_steps_1917`,
  `test_replay_door_1619`, `test_ase_log_seam_0207` (it skips itself without a display), and
  `test_startup_quiz` on both arms after the tip's edit (590 and 505);
- the suites that read a step's word or stand beside `wviewer::replace_step_kind`, on both
  arms: `test_ase_replace_keeps_1765`, `test_wave_overlay_latest_1780`,
  `test_wave_empty_strip_and_undo_1945`, `test_wave_axis_undo_and_follow_1971`, and
  `test_wave_grid`;
- card S-c1 as typed at 1366x768;
- `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10s` and
  `tclsh tests/headless/issue_stamp.tcl`: as `## What I ran` quotes them.

Not done in this pass: nothing of S1 to S4 is left. The JOIN ROWS are written for the join and
not added to a suite (they need item V's and item F's code).
