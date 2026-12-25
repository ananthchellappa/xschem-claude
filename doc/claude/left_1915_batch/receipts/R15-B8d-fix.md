# R15-B8d-fix: a window of ASE-L that goes takes its delayed calls with it (issue 2395)

The batch of 25 December 2026, item d, one builder, copy `/home/analog/g15md` (a linked worktree at
`396cca1f1`), BEFORE `/home/analog/g15m0d` (the same commit, built, started only), records
`/home/analog/gbs15/R15/B8/d/`, on the AWS host. Verdict: **done**; two calls armed for a window of the
editor and the idle calls are named and left (the issue's Open 1 and 2).

Procs ADDED in `src/ase_window.tcl`: `ase::ui::gone_hook`, `ase::ui::after_drop`, `ase::ui::campres_gone`,
`ase::ui::rsel_gone`, `ase::ui::runquit_gone`. Procs CHANGED, one line each: `ase::ui::campaign_results`,
`ase::ui::rsel_dialog`, `ase::ui::runquit_ask`. No C file, no other Tcl file.

## What was seen, and why

Row `HY2` of `tests/headless/test_ase_campaign_gui_1464.tcl` ("the only pending timer is the shared suite
watchdog") on the display arm of this host, on BEFORE:

| how started | ten starts |
|---|---|
| outside the stock view (the rows that need `/usr/bin/ngspice` are not counted: 152 checks) | ten of ten `RESULT: 1 FAILED (151 passed)`, the row `HY2`, `{ase::ui::campres_onscreen_later glib/bench/ngspice_state1 .ase4.campres}` pending |
| inside the stock view (`with_stock.sh`: 158 checks) | ten of ten `RESULT: ALL PASS (158 checks)` |

The same program, the same suite: six more checks between the window's end and the row are enough for the call
to have run. `ase::ui::campres_resized` arms `ase::ui::campres_onscreen_later` a moment after a new size and
notes its id in `dlg(<key>,campres,mv)`; the window's `Close` and Escape are `destroy $w`; nothing cancelled
the call. When it ran, `ase::ui::campres_onscreen` found no window and returned.

## What changed

- `ase::ui::gone_hook w script`: adds `script` to what `w` binds to `<Destroy>`, once a window.
- `ase::ui::campres_gone key w ev`: at the window's own event (`ev` is `w`; a child's is not) cancels
  `[list ase::ui::campres_onscreen_later $key $w]` and clears `dlg(<key>,campres,mv)`. Hooked in
  `ase::ui::campaign_results` beside the `<Configure>` binding of `ase::ui::campres_resized`.
- `ase::ui::rsel_gone key w ev`: cancels `[list ase::ui::rsel_preview $key]` and, through
  `ase::ui::after_drop`, every pending `ase::ui::rsel_tip_show` whose widget is inside `w`; clears
  `dlg(<key>,rselprevid)` and `dlg(<key>,rseltipid)`. Hooked in `ase::ui::rsel_dialog` where the toplevel is
  made.
- `ase::ui::runquit_gone b ev`: cancels `ase::ui::runquit_follow`. Hooked in `ase::ui::runquit_ask` where the
  box is made.
- BY THE SCRIPT, not by the noted id: `ase::ui::close` clears `dlg(<key>,*)` and only then destroys the
  session window. Mutant D (cancel by the id) leaves the call pending at the session's end and at a destroy
  of the session window.

## The family

Every `after <time>` of `src/ase_window.tcl` and `src/ase.tcl`, read one by one: the table is in the issue
file (`## The other delayed calls of ASE-L, read one by one`) and, with the arming proc of each, in the
builder's report `/home/analog/gbs15/driver/build15_B8d.md` (step 3). Cured the same way: Select Results (its
preview and tip were left at the session's end; the preview then ran and wrote `dlg(<key>,rselstatus)` for
the closed session, measured on BEFORE by row S1) and the box that asks at a close while a run is under way
(its poll). Cannot be left pending (cancelled at their window's `<Destroy>` already): the tips, the dialog
fit, the two timers of a Campaign Results made anew. Left and named: `ase::ui::kbd_back` and
`force_window_repaint` (armed for a window of the editor; Open 1), the polls that wait for a run's end (no
window), the idle calls (not read one by one; Open 2).

## Rows, and how each was seen red

`tests/headless/test_ase_window_timers_gone_2395.tcl`, registered in both lists of
`tests/run_regression.tcl` (one line each, after `test_log_head_names_program_and_commit_2391`). Red on
BEFORE: the suite's file given by its path to BEFORE's own `tests/headless/run_suites.sh`, so BEFORE's
program and BEFORE's `src/*.tcl` run this suite's text.

| arm | BEFORE | mine |
|---|---|---|
| display (1920x1080, openbox) | `RESULT: 12 FAILED (4 passed)`: P1 P2 P3 W1 W2 W3 W4 W5 W7 W6 S1 Q1 | `RESULT: ALL PASS (16 checks)` |
| `--nogui` | `RESULT: 3 FAILED (2 passed)`: P1 P2 P3 | `RESULT: ALL PASS (5 checks)`, one `skip:` line naming the eleven display rows |
| `--logdir` | not run | `RESULT: ALL PASS (16 checks)` |

Green on BEFORE and after, as they must be: `W0` (a window that stays: the call is carried out; a child's end
cancels nothing) and `S2` (Select Results closed by its own `Close`).

Mutants (the product's procs redefined in memory, then the suite; `mut/mut.tcl` in the records), display arm:
A `campres_gone` does nothing: P1 W1 W2 W3 W4 W5 W6. B no note cleared: P1 W1 W2 W3 W5. C no question whose
event: P1 W0. D cancel by the noted id only: P1 W4 W5 W6. E `rsel_gone` does nothing: P2 S1. F `after_drop`
asks no window: P2. G `runquit_gone` does nothing: P3 Q1. H `gone_hook` binds nothing: W1 to W6, S1, Q1.
I `rsel_gone` leaves the tip: P2 S1. J `gone_hook` binds again at every call: W7.

No row waits a fixed time for the case (`doc/claude/TEST_LESSONS.md` section 5, the last bullet).

## What ran, with the verdict lines

Temp folders: the first twenty starts of the suite of issue 1464 on BEFORE ran with
`TMPDIR=/home/analog/t15/m0d`; every later start with `/var/tmp/t15/md` (mine) or `/var/tmp/t15/m0d` (BEFORE).

- `test_ase_campaign_gui_1464`, mine, display, outside the stock view, ten starts in a row: ten of ten
  `RESULT: ALL PASS (152 checks)`, `HY2` green in all ten. One start an arm inside the view: display
  `ALL PASS (158 checks)`, `--nogui` `ALL PASS (72 checks)`, `--logdir` `ALL PASS (158 checks)`; outside it
  `--nogui` `ALL PASS (66 checks)`, `--logdir` `ALL PASS (152 checks)`. At that commit the suite printed no
  `skip:` line for the rows it leaves out without `/usr/bin/ngspice`; the last small pass below adds it.
- The new suite: the table above; at 1366x768 green; green as the second suite of one start (a used test
  home) behind `test_ase_campres_second_beside_first_2133`.
- The family, each suite on the arm of its list (hcases `--nogui`, dcases the display), one start each, the
  suites whose text holds the word `ngspice` inside the stock view. First list (every registered suite whose
  name holds `campaign` or `campres`, or whose text names `campaign_results`, `rsel_dialog`, `runquit_ask`,
  `campres_resized`, `campres_onscreen`, `rsel_close`, `rsel_preview`, `rsel_tip`, `runquit_follow`,
  `runquit_answer`, `runquit_win` or reads `after info`): 119 starts (54 `--nogui`, 65 display), 119 `PASS`.
  Second list (every other registered suite whose text holds `runquit`, `campquit`, `rsel_` or `campres`,
  among them the suites of the box at a close, issues 1998, 2051, 2054, 2200, 2308): 58 starts (27
  `--nogui`, 31 display), 58 `PASS`. No red, no timeout. Their `skip:` lines (rows that did not run: 81 in
  the first list's logs, 38 in the second's; most name the arm, one names a simulator build that is not on
  this host) are kept in the records, `fam/skips.txt` and `fam2/skips.txt`. The `--logdir` arm was run for
  the new suite and for the suite of issue 1464 only.
- The fences, outside the stock view, `--nogui` / display, all `PASS`: `test_issue_stamp` 102 / 102,
  `test_home_isolation` 123 / 123, `test_startup_quiz` 863 / 948, `test_selflog_grep_guard` 394 / 394,
  `test_ase_saved_results_1705` 85 / 98, `test_registered_banner_1626` 10 / 10, and
  `test_suite_watchdog_1403` 40 / 40, `test_ase_simchoice_1395` 31 / 31. They were started once more after
  this receipt's last edit; that run is in the builder's report.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
  `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15md`: both lists whole, no entry twice, none
  outside a list. `make -C src` after the last edit of `src/`; `make -q -C src` answers 0.
- No whole regression.

## Last small pass: the rows of the stock simulator say that they did not run

A second commit on top, one line of `tests/headless/test_ase_campaign_gui_1464.tcl` and no check changed.
Section EE of that suite runs seven rows for each simulator of its list (`EE1/<entry>` to `EE7/<entry>`);
where the entry's binary is not there it printed `ok:   EE0/<entry> SKIPPED -- no binary at <path>`, counted
that line as one check, and went on. So with no `/usr/bin/ngspice` the seven rows of the entry `apt` were one
counted line (six checks fewer) and no `skip:` line told a reader of the verdict. The suite now also prints,
for that entry, in the words of `test_ase_campaign_1462`'s section EE:
`skip: EE1/apt to EE7/apt, section EE on the entry `apt`: there is no binary at /usr/bin/ngspice (the stock simulator is not there)`.
The counted line and every count stay as they were. Measured after the change: display outside the stock
view `ALL PASS (152 checks)` with the line, inside it `ALL PASS (158 checks)` and no line for `apt`; `--nogui`
outside `ALL PASS (66 checks)` with the line, inside `ALL PASS (72 checks)` and none (at the second commit).
A third commit on top takes the condition on the entry away: every entry whose binary is not there says so.
The entry `fork` (a build path of another machine) is not there on this host inside or outside the view, so
each start here also prints
`skip: EE1/fork to EE7/fork, section EE on the entry `fork`: there is no binary at /home/analog/dev/ngspice/build-ver_50/src/ngspice`.
The last state: outside the view two `skip:` lines (`apt`, `fork`), inside it one (`fork`); the counts are
the four above.

## Tip of the day

None: nothing a designer sees changes (no window, sentence, key or file behaves differently).

## What changed that nobody asked for

One thing, not on the screen: a Select Results window that goes with its session while a preview is pending
no longer writes `dlg(<key>,rselstatus)` for the closed session (it did on BEFORE).

## Not driven

A campaign under way while Campaign Results is closed; a window minimized; the window manager's close as a
real client message (row W3 reads that the product puts no handler in that place and destroys the window as
Tk's own handler does); the box at a close with a real run (row Q1 stands in for the run); the user's start
line (nothing of the item is seen there).

## Join

- `tests/run_regression.tcl`: one line `"headless/test_ase_window_timers_gone_2395" \` in each list, right
  after `"headless/test_log_head_names_program_and_commit_2391" \`.
- `doc/claude/issues/NUMBERING.md`: one line for 2395 after 2391's; the pointer is not moved.
- `doc/claude/TEST_LESSONS.md`: one bullet at the end of section 5, before `## 6. Measuring`.
- `src/ase_window.tcl`: the five new procs stand after `ase::ui::campres_onscreen_later`; the three hook
  lines are in `ase::ui::campaign_results`, `ase::ui::rsel_dialog` and `ase::ui::runquit_ask`.
