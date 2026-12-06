# Receipt D1b-fix — stage D, second pass: the rows that need a quiet machine (issue 1919)

Second fix agent of crew D, 2026-12-05. Parts 3 and 4 of stage D in `PLAN.md`, and
`test_raw_read_dispatch` from the first agent's hand-back. The clone was at `9b4a84d25`;
`git diff` shows this pass only. Nothing under `src/` changed, so nothing was rebuilt.

My probes and logs are in `/home/analog/gbs15/D/`, every one prefixed `l_`. All of them ran
through `tests/headless/gated_xschem.sh` or `tests/headless/run_suites.sh` with
`env -u DISPLAY AUDIT_DISPLAY=private` and `nice -n 15 ionice -c 3`, one at a time.

## The answer to the question, suite by suite

The question for each row was: does it wait a fixed time for something that is slower on a
loaded machine, read the pointer or the clock, or is the product giving up too early?

| suite, rows | what it was | whose |
|---|---|---|
| `test_paste_modify_flag_0244` (did not finish) | a modal dialog nobody answers: the text dialog of `xschem place_text`, row E2 | the suite |
| `test_placement_preview_doors` (did not finish) | the same dialog (row B6), and Tk's file chooser of `xschem add_image` (row B9) | the suite |
| `test_raw_read_dispatch` (did not end) | the `alert_` of a `saveas` that cannot write (SC06), then the alert of a netlist over a symbol with no schematic (SYMP06); behind both, an abort | the suite twice, then the product |
| `test_wave_subwindows` SWK17 | read a menu entry's state with the real pointer wherever it was | the row |
| `test_preview_name_inject_1601` B14, B16 | a fixed 100 ms head start of the dialog's driver (not the 6 s the triage named) | the row |
| `test_opa_window` L13, L14b | a solve that was not answered: the analyzer puts the inputs back. Not the 5 s the triage guessed | the path is the product's and is specified; why no answer came is not known |

None of the three "does not finish in 900 s under load" suites was slow. Each sat in
`tkwait` from its first or second second on, and would have sat there on an idle machine.

## What changed

- `tests/headless/scratch.tcl`: new `test_dialog_answer` (with its poll `__dlga_poll`),
  in a section of its own after the watchdog. It evaluates a script in the caller's frame
  while a 50 ms poll, which runs in the event loop the dialog runs, presses the first of
  the given buttons that is viewable. A button is pressed only once it has been viewable
  at two polls in a row (a dialog still inside its `tkwait visibility` is left alone), and
  the poll goes on pressing while a button is on the screen (Tk's file dialog can be
  answered before it has started its own `vwait`, and that answer is lost). It answers
  `{outcome milliseconds presses}`; the outcome is `answered`, `nodialog`, or `timeout`
  when the script has not returned within the bound (120 s by default), in which case the
  poll destroys the dialogs' toplevels so that the script returns.
- `tests/headless/test_paste_modify_flag_0244.tcl`: the `place_text` arm of E2 runs
  inside the helper with `.dialog.buttons.cancel`; new row "0265 E2 place_text: the text
  dialog was backed out of (a display), or could not open (none)".
- `tests/headless/test_placement_preview_doors.tcl`: doors B6 (`.dialog.buttons.cancel`)
  and B9 (`.__tk_filedialog.contents.f2.cancel`) the same way, a row for each; the
  whole-line `OVERALL: ok` banner before `RESULT:`; and a new section H of rows about the
  helper itself: H1 (a script that opens no dialog: `nodialog`, nothing pressed, the
  script ran in the caller's frame), H2 (an error of the script comes out again), H3 (on
  a display: a button that never comes ends as `timeout` once the bound has passed, the
  dialog is taken down and the command returns; a `skip:` line without Tk). Each also
  asserts that no poll is left behind (`polls_left`).
- `tests/headless/test_raw_read_dispatch.tcl`: `pcall` answers `.alert.b1` through the
  helper for every call and leaves the outcome in `PCALL_DLG`; new rows `SC06c` and
  `SYMP06b`; the banner.
- `tests/headless/test_wave_subwindows.tcl`: `sk_ptr_over`, `sk_warp`, `sk_park`;
  `sk_rmb` parks before it posts and posts again (three tries) when the menu came up
  under the pointer; new row "SWK17 ...and at every reading the real pointer was over no
  window of this application"; the pointer is put back after the block; the display
  arm's expected count in the `SWCNT` fence moved by that row.
- `tests/headless/test_preview_name_inject_1601.tcl`: `drv` takes a deadline instead of
  a number of tries and waits until the file list is viewable and holds the file; it
  records `NODIALOG`, `NOTSHOWN` or `NOTLISTED` when the deadline (60 s) passes; `B14`
  compares `{DRVOK DRV}` with `{1 {}}`, the same condition as before with the name of what
  was missing on its got side; the guard that closes a dialog left open went from 60 s to
  90 s so that it stays behind `drv`'s own bound.
- `tests/headless/test_opa_window.tcl`: `settle` answers what `opa::wait` said;
  `focus_on` (used by `click_into` and `type_only`) waits up to 5 s for the field to have
  the focus where one `update` was assumed to bring it; new rows `L13a` and `L14c`, added
  to `L_ROWS` (row L0 compares that list with the rows that ran).
- `tests/run_regression.tcl`: see "Registrations" below.
- `doc/claude/TEST_LESSONS.md`: five lessons at the end of section 3.
- `doc/claude/issues/1919-*.md`: the section "Second pass", the open list, the sentence
  about `src/`, the entry of `test_raw_read_dispatch` under "Not registered".

No row asserts less than it did. `B14` asserts the same condition. The three dialog rows
(B6, B9, E2) keep every check they had; on the display arm they now reach the cancelled
case through the dialog, where before they did not reach it at all.

## Measurements

### The stalls (where each suite sat)

`l_wrap.tcl` runs a suite with line-buffered output and the milliseconds since start in
front of each line; with `L_SPY_MS` it prints, from an `after` timer, the toplevels that are
up and their labels.

- `test_paste_modify_flag_0244`, as committed, display arm (`l_pmf_gui1.log`): the last
  line is `[1297] ok:   0265 E2 place_text: paste in`, then nothing for 419 s, rc 124.
  After the cure (`l_pmf_gui2.log`): `RESULT: ALL PASS (445 checks)` in 2 s.
- `test_placement_preview_doors` after the cure (`l_ppd_gui1.log`): `ALL PASS (208
  checks)` in 2 s, rows B6 and B9 `answered`.
- `test_raw_read_dispatch`, as committed (`l_rrd_gui1.log`): the last line is the
  `save_schematic(): problems opening file ...` of SC06 at 600 ms, then 239 s of nothing.
  With SC06 answered (`l_rrd_gui2.log` to `l_rrd_gui4.log`, the watchdog at 20 to 45 s):
  it sat after `SYMP05`, and the spy named the dialog: `.alert`, "Unable to open file:
  .../symp_lib/sy m.sch", button OK. With that answered too: the abort below.

### Red first

- **SWK17.** `l_swk17_ptr.subst` posts the trace menu once, reads where its Delete entry
  is, takes the menu down and leaves the real pointer there. With the suite text of
  `9b4a84d25` (`l_swk17_A.log`): `FAIL: SWK17 a REAL right-click posts the trace menu ...
  -> {0 {wvtracemenu 1 {{{Move to Separate Strip} disabled} - {{Delete Trace} active}}} ...`
  and `RESULT: 1 FAILED (608 passed)`. With the cured text and the same pointer
  (`l_swk17_B.log`): all six SWK17 rows `ok`.
- **B14, B16.** `l_pvinj_early.subst` starts `drv` at once (`after 0`). On the suite as
  committed (`l_pvinj_early1.log`): B14 `{0}`, B16 `{}`, `RESULT: 2 FAILED (36 passed)`,
  `DRV={NOTLISTED}`: the two rows and the readings of the baseline run. On the cured text
  (`l_pvinj_early2.log`): `ALL PASS (38 checks)`, `drv` waited 53 ms. With the deadline
  already passed (`l_pvinj_bound0.log`): B14 `{0 NOTSHOWN}`, the stall as a named outcome.
- **L13a, L14c.** `l_opa_late2.subst` sets the analyzer's limit to 1 ms for the one
  request that choosing ID sends. Result (`l_opa_late2.log`): `L13a ... -> {{ready normal}
  ready {0 0}}`, the note "the status line says: solved in 9.7 ms", L13 `{normal readonly
  0.850}`, L14 `ok`, `L14c ... -> {1 v}`, L14b `{0 1}`. The same substitution on the suite
  as committed (`l_opa_late1.log`) gave exactly the baseline's verdict: L13 and L14b red
  with those readings, `RESULT: 2 FAILED (122 passed)`.
- **The dialog rows.** The committed text is their red: it does not end (above).
- **The helper's bound.** `l_dlg_timeout.tcl` names a button the text dialog does not
  have, with a bound of 2 s: the outcome is
  `{timeout 2009 0}`, the dialog is gone and `xschem place_text` has returned; the same
  call with the Cancel the dialog has answers `{answered 102 1}` (`l_dlg_timeout.log`). Row H3 of the doors suite holds the
  same with a bound of 1.5 s.

### `test_opa_window`: what was measured about the solve

`l_opa_time.subst` prints the time of every `settle` (`l_opa_time1.log`, load average 7 to
9, `nice 15`): choosing ID settled in 23 ms, "solved in 10.1 ms"; the analyzer's limit in
that suite is 60000 ms (`set ::opa::solve_timeout_ms 60000` at its head, commit `355bec419`,
an ancestor of the base); the longest `settle` of the whole suite was 2023 ms. So the
triage's mechanism as written (a 5 s limit, exceeded under load) does not apply to this
suite, and a 60 s limit exceeded by a 10 ms solve is not a load effect. What the probe
does confirm is the path: any answer that does not come puts the inputs back.

### The runs: every repaired suite three times on the display arm, as the machine was

`/home/analog/gbs15/D/l_final.sh`, one run at a time: `nice -n 15 ionice -c 3 env -u DISPLAY
AUDIT_DISPLAY=private SUITE_TIMEOUT=1200 tests/headless/run_suites.sh [--nogui] <suite>`
(the display arm is a private Xvfb with openbox). `SUITE_TIMEOUT=1200` was set and never
needed. The load average is the 1, 5 and 15 minute figure before the run and after it.
The lines are in `l_final.txt` and `l_final2.txt` (the suites I edited after their first
runs, again on the final text: `test_placement_preview_doors` with its section H, and
`test_raw_read_dispatch`), the full output of each run in `l_fin_<suite>_<tag>.log`.

| suite | display | load before -> after | time | verdict |
|---|---|---|---|---|
| `test_wave_subwindows` | display | 8.43 8.27 8.84 -> 6.93 7.92 8.70 | 35s | PASS RESULT: ALL PASS (610 checks) |
| `test_wave_subwindows` | display | 6.93 7.92 8.70 -> 6.43 7.67 8.59 | 35s | PASS RESULT: ALL PASS (610 checks) |
| `test_wave_subwindows` | display | 6.43 7.67 8.59 -> 6.07 7.45 8.48 | 36s | PASS RESULT: ALL PASS (610 checks) |
| `test_placement_preview_doors` | display | 6.07 7.45 8.48 -> 6.06 7.42 8.46 | 1s | PASS RESULT: ALL PASS (208 checks) |
| `test_placement_preview_doors` | display | 6.06 7.42 8.46 -> 6.06 7.42 8.46 | 2s | PASS RESULT: ALL PASS (208 checks) |
| `test_placement_preview_doors` | display | 6.06 7.42 8.46 -> 6.06 7.42 8.46 | 1s | PASS RESULT: ALL PASS (208 checks) |
| `test_paste_modify_flag_0244` | display | 6.06 7.42 8.46 -> 6.14 7.42 8.46 | 2s | PASS RESULT: ALL PASS (445 checks) |
| `test_paste_modify_flag_0244` | display | 6.14 7.42 8.46 -> 6.14 7.42 8.46 | 2s | PASS RESULT: ALL PASS (445 checks) |
| `test_paste_modify_flag_0244` | display | 6.14 7.42 8.46 -> 6.14 7.42 8.46 | 1s | PASS RESULT: ALL PASS (445 checks) |
| `test_opa_window` | display | 6.14 7.42 8.46 -> 6.14 7.25 8.35 | 42s | PASS RESULT: ALL PASS (126 checks) |
| `test_opa_window` | display | 6.14 7.25 8.35 -> 4.93 6.80 8.15 | 43s | PASS RESULT: ALL PASS (126 checks) |
| `test_opa_window` | display | 4.93 6.80 8.15 -> 4.45 6.44 7.97 | 41s | PASS RESULT: ALL PASS (126 checks) |
| `test_preview_name_inject_1601` | display | 4.45 6.44 7.97 -> 4.74 6.46 7.97 | 1s | PASS RESULT: ALL PASS (38 checks) |
| `test_preview_name_inject_1601` | display | 4.74 6.46 7.97 -> 4.74 6.46 7.97 | 1s | PASS RESULT: ALL PASS (38 checks) |
| `test_preview_name_inject_1601` | display | 4.74 6.46 7.97 -> 4.74 6.46 7.97 | 2s | PASS RESULT: ALL PASS (38 checks) |
| `test_wave_subwindows` | none | 4.74 6.46 7.97 -> 4.74 6.46 7.97 | 0s | PASS RESULT: ALL PASS (302 checks) |
| `test_placement_preview_doors` | none | 4.74 6.46 7.97 -> 4.74 6.46 7.97 | 1s | PASS RESULT: ALL PASS (208 checks) |
| `test_paste_modify_flag_0244` | none | 4.74 6.46 7.97 -> 4.84 6.45 7.96 | 1s | PASS RESULT: ALL PASS (445 checks) |
| `test_opa_window` | none | 4.84 6.45 7.96 -> 4.84 6.45 7.96 | 1s | SKIP (self-skipped — nothing ran: RESULT: SKIP (needs Tk/X: a window and real events)) |
| `test_preview_name_inject_1601` | none | 4.84 6.45 7.96 -> 4.84 6.45 7.96 | 0s | PASS RESULT: ALL PASS (20 checks) |
| `test_raw_read_dispatch` | none | 4.84 6.45 7.96 -> 4.84 6.45 7.96 | 3s | PASS RESULT: ALL PASS (139 checks) |
| `test_raw_read_dispatch` | display | 4.84 6.45 7.96 -> 4.93 6.45 7.95 | 1s | NORESULT (exit 134 — binary never reported) |
| `test_home_isolation` | none | 4.93 6.45 7.95 -> 5.07 6.29 7.83 | 41s | PASS RESULT: ALL PASS (123 checks) |
| `test_suite_watchdog_1403` | none | 5.07 6.29 7.83 -> 5.05 6.21 7.77 | 20s | PASS RESULT: ALL PASS (40 checks) |
| `test_startup_quiz` | none | 5.05 6.21 7.77 -> 4.97 6.15 7.74 | 12s | PASS RESULT: ALL PASS (322 checks) |
| `test_issue_stamp` | none | 4.97 6.15 7.74 -> 5.28 6.18 7.73 | 9s | PASS RESULT: ALL PASS (102 checks) |
| `test_home_isolation` | display | 5.28 6.18 7.73 -> 8.44 6.84 7.87 | 43s | PASS RESULT: ALL PASS (123 checks) |
| `test_suite_watchdog_1403` | display | 8.44 6.84 7.87 -> 7.47 6.72 7.81 | 20s | PASS RESULT: ALL PASS (40 checks) |
| `test_startup_quiz` | display | 7.47 6.72 7.81 -> 6.76 6.61 7.75 | 26s | PASS RESULT: ALL PASS (407 checks) |
| `test_issue_stamp` | display | 6.76 6.61 7.75 -> 6.79 6.62 7.74 | 9s | PASS RESULT: ALL PASS (102 checks) |
| `test_placement_preview_doors` | display | 4.52 5.91 7.35 -> 4.64 5.91 7.34 | 3s | PASS RESULT: ALL PASS (211 checks) |
| `test_placement_preview_doors` | display | 4.64 5.91 7.34 -> 4.43 5.85 7.31 | 3s | PASS RESULT: ALL PASS (211 checks) |
| `test_placement_preview_doors` | display | 4.43 5.85 7.31 -> 4.43 5.85 7.31 | 3s | PASS RESULT: ALL PASS (211 checks) |
| `test_placement_preview_doors` | none | 4.43 5.85 7.31 -> 4.43 5.85 7.31 | 0s | PASS RESULT: ALL PASS (210 checks) |
| `test_raw_read_dispatch` | none | 4.43 5.85 7.31 -> 4.39 5.81 7.30 | 2s | PASS RESULT: ALL PASS (139 checks) |
| `test_raw_read_dispatch` | display | 4.39 5.81 7.30 -> 4.39 5.81 7.30 | 2s | NORESULT (exit 134 — binary never reported) |
| `test_suite_watchdog_1403` | none | 4.39 5.81 7.30 -> 4.35 5.71 7.23 | 20s | PASS RESULT: ALL PASS (40 checks) |
| `test_home_isolation` | none | 4.35 5.71 7.23 -> 4.22 5.51 7.10 | 42s | PASS RESULT: ALL PASS (123 checks) |

`test_opa_window` skips itself whole without a display (it needs Tk), as before.
`test_raw_read_dispatch` on the display arm is the product abort described under "New
defects": the suite no longer stalls there and no longer gets past row SYMP05.

## Registrations

Measured as `tests/run_regression.tcl` starts a case (the first agent's
`/home/analog/gbs15/D/t1arm.sh`: started in `tests/`; arm h without a display and with
`--nogui`; arm d on a private Xvfb with `--logdir`; scored by `regression_case_failed` of
`tests/banner_rule.tcl`). The lines are in `m_l_t1.txt`:

```
test_placement_preview_doors h rc=0 1s T1-PASS banner=1 died=0 selfskip=0 skips=1 | RESULT: ALL PASS (210 checks)
test_placement_preview_doors d rc=0 3s T1-PASS banner=1 died=0 selfskip=0 skips=0 | RESULT: ALL PASS (211 checks)
test_paste_modify_flag_0244 h rc=0 1s T1-PASS banner=1 died=0 selfskip=0 skips=0 | RESULT: ALL PASS (445 checks)
test_paste_modify_flag_0244 d rc=0 2s T1-PASS banner=1 died=0 selfskip=0 skips=0 | RESULT: ALL PASS (445 checks)
test_wave_subwindows h rc=0 1s T1-PASS banner=1 died=0 selfskip=0 skips=0 | RESULT: ALL PASS (302 checks)
test_wave_subwindows d rc=0 36s T1-PASS banner=1 died=0 selfskip=0 skips=0 | RESULT: ALL PASS (610 checks)
test_preview_name_inject_1601 h rc=0 0s T1-PASS banner=1 died=0 selfskip=0 skips=1 | RESULT: ALL PASS (20 checks)
test_preview_name_inject_1601 d rc=0 1s T1-PASS banner=1 died=0 selfskip=0 skips=0 | RESULT: ALL PASS (38 checks)
test_opa_window d rc=0 42s T1-PASS banner=1 died=0 selfskip=0 skips=0 | RESULT: ALL PASS (126 checks)
test_raw_read_dispatch h rc=0 2s T1-PASS banner=1 died=0 selfskip=0 skips=0 | RESULT: ALL PASS (139 checks)
```

On that evidence `tests/run_regression.tcl` gained, after `test_waves_gate` in each list:
`test_placement_preview_doors` in `hcases` and `dcases`, `test_raw_read_dispatch` in
`hcases`, `test_paste_modify_flag_0244` in `dcases`. Both lists were read back: they parse,
every entry names a file, no entry is twice in a list. `planned_cases` of the driver's next
run moves by these four entries. Not measured under the driver itself (I may not run it).

## What I could not measure, or chose not to do

- **Why no answer came in the baseline run of `test_opa_window`.** The path is shown; the
  trigger is not. The solve time rules out the limit as a load effect. I did not add load
  to try, and I could not make an ngspice end by itself.
- **The product abort of `test_raw_read_dispatch` was not located.** The brief allows gdb
  and valgrind only without a display, and the abort needs the alert, which needs one. A
  smaller reproduction was tried and did not abort (below).
- **Nothing in the product was changed for the OP Analyzer.** What it does with an
  unanswered solve is in the spec (`doc/claude/specs/op_analyzer.md`, the table row "no
  answer within the deadline") and has rows of its own (E12, E12a, E12b of
  `test_opa_engine`); whether the sentence should stay and whether the limit should follow
  the simulator are choices, and row G9 of that suite shows that which sentence stays on
  the status line has been decided on purpose before. So it is described, not taken.
- The three runs of `test_paste_modify_flag_0244` in the table were taken before a last
  edit of `test_dialog_answer` (a guard after the button's command, which changes nothing
  unless that command runs an event loop of its own). It was run again afterwards on both
  arms in the registration measurement above. `test_placement_preview_doors` has three
  more runs on the final text in the table (tags g4 to g6).
- `test_raw_read_dispatch` has rows (SC06b, and the one about the library manager's
  droppings) that compare the listing of the repository root before and after. In
  `hcases` it runs beside the display lane of the driver; a case of that lane that wrote
  into the root in that moment would redden them. Not measured under two lanes.
- **Siblings of SWK17.** Three more suites read a menu entry's state after a
  right-click and move no pointer: `test_wave_sigbrowser`, `test_wave_split_strip`,
  `test_wave_trace_menu`. Each replaces `tk_popup` with a recorder (found by grep; I did
  not read every row), so no menu is mapped where a pointer could be, and I changed
  nothing there. `test_wave_viewer` parks the pointer already.
- A mistake of mine, without effect on a result: the first start of `l_final2.sh` waited
  for `l_after.sh` with `pgrep -f`, which matched the shell that had started it, so it
  waited on itself; I stopped it (a pid I had started) and ran it without the wait.
- Suites that name `scratch.tcl` are nearly all of them; I ran the ones I touched and the
  four the brief names, not the rest.
- The machine was less loaded during this pass (load average 4 to 13) than during the
  baseline run (20 to 45, by the triage). The repaired rows were therefore shown red by
  making the condition late on purpose, not by load.

## Decisions that are the user's

1. **OP Analyzer, a solve that is not answered.** Reproduction: `cd /home/analog/gopw &&
   L_SUITE=$PWD/tests/headless/test_opa_window.tcl
   L_SUBST_FILE=/home/analog/gbs15/D/l_opa_late2.subst /home/analog/gbs15/D/l_gx.sh $PWD
   $PWD gui l_repro_opa /home/analog/gbs15/D/l_subst.tcl` (the output goes to
   `/home/analog/gbs15/D/l_repro_opa.log`; this is the command `l_final.sh` ran) (it sets the limit to 1 ms for the request
   that choosing ID sends). What the user would see with the shipped 5 s limit when a solve
   takes longer or ngspice ends: the selector jumps back to VGS, and the status line says
   "that point could not be solved (...): inputs put back, loading again ..." only while
   the models load; one solve later it reads "solved in 9.7 ms" and nothing says that the
   choice was undone. (a) Should that sentence stay until the next change? (b) Should the
   limit stay 5 s of wall time (`solve_timeout_ms`, `src/opa.tcl`), or follow the
   simulator: its own processor time, or only whether it is still alive, with the user
   told that it is still solving?

## New defects, beside the stage

1. **`xschem netlist` aborts on a display inside `test_raw_read_dispatch`** once the alert
   "Unable to open file: .../symp_lib/sy m.sch" is answered: `new_schematic("switch",...):
   Warning: .x4.drw has been destroyed`, then `free(): invalid pointer`, exit code 134. The
   base build `/home/analog/gb15` does the same with this pass's suite text
   (`l_rrd_gui8_base.log`), so it is not of this batch. Reproduction: `cd /home/analog/gopw
   && env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh
   test_raw_read_dispatch`. No Tcl `exit` was called and no Tcl error was raised
   (`l_rrd_gui6.log`, `l_rrd_gui7.log`: a trace on `exit` and a `catch` around the suite
   stayed silent), so the process ended in C. Two places print those words:
   `new_schematic()`'s switch arm and `destroy_all_windows()` (`src/xinit.c`), which runs
   on the way out; which one ran is not known. A probe that netlists the same kind of sheet
   with one window, with a second window opened first, and after a `load_new_window` and a
   `new_schematic create` of files that do not exist, ended well each time
   (`l_alert_netlist.tcl`, logs `l_alert_w0`, `l_alert_w1`, `l_alert_h_*`): it takes more
   of the suite's history than that. Before this pass the stall at SC06 hid it.
2. **`destroy_all_windows()` prints its warning under another function's name**
   (`new_schematic("switch",...): Warning: ... has been destroyed`, the same words as the
   switch arm prints). Small; it cost time in reading the abort above.
3. **`/tmp` held 1340 `xschem_emergencysave_*` folders when I looked**, most of them named
   after row SC06's hostile file name (`HOST_SC06; list {a_...`): each display run of
   `test_raw_read_dispatch` that a driver killed in its stall left one, for months. They
   are other sessions' and I removed none of them (only the one my first killed probe
   made, `xschem_emergencysave_untitled_uJT33RbQhE`). With the stall cured the suite makes
   no more of them. The driver may want to sweep.

## The clone afterwards

Nothing is committed. `git status --short` shows the ten files of this pass as modified
and this receipt as new (the untracked `CREW_BRIEF.md` is the driver's). While I worked the
driver committed two changes of documents on top of `9b4a84d25` (`d61652f71`, `f4219db04`:
the plan, the ledger, other stages' issue files); `git diff` still shows this pass only.
`git status --short --ignored | /usr/bin/grep '~'` prints nothing.
`tclsh tests/headless/issue_stamp.tcl` says `ISSUE-STAMP: ok (0 problems)`.
`tests/headless/.scratch` is empty: I removed the folder the last aborted display run of
`test_raw_read_dispatch` left there (`_rawdisp_1124936`). No throwaway copy of the clone
was made. The first agent's log `m/test_raw_read_dispatch.h.log` in `/home/analog/gbs15/D`
was about to be replaced by my registration measurement (its helper `t1arm.sh` names logs
by suite and arm); it is kept beside it as `test_raw_read_dispatch.h.first_pass.log`.
