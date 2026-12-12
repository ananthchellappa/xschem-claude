# R12-X-fix — item X of the twelfth round's second batch: the tree's own checks (issues 2217 and 2239)

The item is built in two parts in one copy (`/home/analog/g13x`, a linked worktree at
`da2c31c76`); each part is under its own heading. Probes and logs: `/home/analog/gbs15/R13/X/`.

# Part 1 (the check of issue 1245; the checks that leave an autosave file; two checks on a display; row PF9a)

Clock, from `date`: read the brief at 04:19:34 on 12 December 2026; the last run ended at
05:07:43 (the stamp fence, once more); the papers were closed after it. Waited on the guard: 0 s (it printed no wait
line in any run).

**First, a breach of point 105 by a run of mine (finding F4): two runs of the registered
fence `test_t1_display_arm`, between 04:50 and 04:53:54, wrote the ten files
`/tmp/Xschem.log` and `/tmp/Xschem.log.1` to `.9` that stand there now; what stood in them
before is gone.** I did not touch the files afterwards.

**Procs and C functions changed or added (tests only; no line of xschem):**

- added: `rs_cfunc` (`tests/headless/test_rdw_seam_1245.tcl`)
- changed: `check` of `tests/headless/test_readonly_guard.tcl` (it counts the passed rows)
- stand-ins a suite installs for its own run on a display and takes off at its end:
  `ask_save` and `ciw_echo` in `tests/headless/test_descend_doors_1228.tcl` (the real ones
  are kept as `dd_ask_save_1228` and `dd_ciw_echo_1228`); `enter_text` in
  `tests/headless/test_shape_draw_gate.tcl` (kept as `sdg_enter_text_0269`)
- no proc of `src/`, no C function

## Cards

| card | chosen | state |
|---|---|---|
| `a-check-of-issue-1245-that-is-in-no-list-is-red-because-it-counts-over-a-whole-file` | `count-and-register` | built |
| `three-of-the-trees-checks-leave-an-autosave-file-beside-a-cell-of-the-library` | `cure` | built, for five checks (the three, one more that loads `Q1.sch`, one that edits `dlatch.sch`); the driver's addition (`/home/analog/gbs15/R13/X/ADD.md`) built |
| `two-checks-that-cannot-run-on-a-display-both-are-the-checks-not-the-product` | `both` | built |
| `looked-into-the-red-row-of-the-property-forms-own-older-checks-is-the-checks-fault-test-only` (N49) | `path` | built, not registered |
| `tip-of-the-day-at-1366x768-...` (`row`), N51 (`build`) | | part 2, not touched |

Issue files: `doc/claude/issues/2217-*.md` and `doc/claude/issues/2239-*.md`, both stamped
`claim=partial` because part 2 adds to each. `NUMBERING.md` is not edited. No tip-of-the-day
question: nothing a designer notices changes.

## What is built

### 1. Row G3b of `test_rdw_seam_1245` counts inside `update_op()`, and the check is registered

- "Today", measured at the base in this copy (`logs/base_nogui_test_rdw_seam_1245.txt`):
  `RESULT: 1 FAILED (48 passed)`, `G3b ... -> {ok ok not_op not_op 2 1 3} (exp {... 1 1 2})`.
- The cure: `rs_cfunc` gives the text of one C function (its definition line at column 0 to
  the first closing brace at column 0, comments already blanked); the row's three counts
  are taken there. The proc sits right before the row, so every line of the suite above it
  keeps its number (two other suites cite lines of this file in comments).
- Proved without a run of xschem, by the suite's own procs over `src/save.c` and three
  copies changed in memory (`probes/g3b_scope.tcl`, `logs/g3b_scope.txt`): the whole file
  counts `2 1 3`; inside `update_op()` `1 1 2`; a third word in the guard of `update_op()`
  `1 1 3` (the row would be red); one more compare in `raw_dataset_start()` still `1 1 2`;
  the function under another name: `NOFUNC`, `0 0 0` (red).
- The completion line (`OVERALL: ok ($npass checks)`, `RESULT:` last) and one entry in each
  list, before `test_no_untitled_litter`. By the gate's own rule (`regression_case_failed`
  of `tests/banner_rule.tcl`, `t1like.sh`): not failed on both arms.
- `test_rdw_window_1245` is not touched and not registered.

### 2. The checks that left an autosave file beside a cell of the library

"Today", at the base in this copy, each run alone, the folder read after each
(`logs/base_q1_nogui_summary.txt`, `logs/base_q1_disp_summary.txt`):

| check | without a display | on a display |
|---|---|---|
| `test_readonly_guard` | NORESULT, leaves `Q1~.sch` | NORESULT, leaves `Q1~.sch` |
| `test_apply_properties_readonly` | PASS, leaves it | PASS, leaves it |
| `test_edit_vi_prop_readonly` | PASS, leaves nothing | PASS, leaves it |
| `test_readonly_action_dispatch` | NORESULT, leaves nothing | NORESULT, leaves it |
| `test_load_window_routing` | 4 FAILED, leaves `dlatch~.sch` | PASS, leaves nothing |

The fourth loads `Q1.sch` too and no card names it (found by
`/usr/bin/grep -rn 'examples/Q1' tests/`). The driver's paragraph of 04:59 in `ADD.md` names
the third and the fourth: both were measured here at the base (the table), both are cured,
and rows X2217-Q1 and X2217-Q3 were red for both before the cure (the third on a display;
the fourth is run as a child only where the litter check has a display). The fifth is named, for `dlatch~.sch`, in the
note at the head of `tests/headless/suite_cwd.sh`; of the others that note names,
`test_undo_link_symbols` leaves nothing on either arm today (`logs/sib_*`), and the
fixtures of `tests/from_user` and the SANDBOX library are issue 1919's.

On the code before the batch (`/home/analog/g12t`: its binary and its copy of the suite,
on a scratch copy of the cell in my folder, nothing written into that tree;
`probes/q1_which_row.tcl`, `logs/g12t_which_row_test_readonly_guard.txt`): the file
appears after `xschem delete` of CONTROL A, the first edit of a writable sheet, and is
there at the end. The suite ends with exit 0 and `READONLY_GUARD_TEST_PASS`: **`NORESULT`
is the launcher not reading that word** (`run_suites.sh` and the regression read
`OVERALL: ok` and `RESULT:`; `full_audit.sh` and `test_readonly_guard.sh` have a case of
their own for the word).

The cure, one way for all five: `set ::autosave_backup 0` before the first load, with a
note that names the rows. `test_readonly_guard` also prints the tree's two banner lines
beside its own word (its `check` counts the passed rows): **PASS on the three arms**
(13 checks) and not failed by the gate's rule on both arms; `test_readonly_guard.sh` still
ends `RESULT: PASS`.

The rows, in the registered `test_no_untitled_litter` (section Q, between F and G):

- **X2217-Q1**: every suite whose code names `examples/Q1.sch` (as a path or as the last
  words of a `file join`), and `test_load_window_routing` by name, sets the guard before
  its first `xschem load`. It prints the population and fails when it is empty.
- **X2217-Q2**: no autosave file stood beside `Q1.sch` when the suite began (read at its
  head). Red with a sentence that says what to do; the children are then not started.
- **X2217-Q3**, one row per check: `test_readonly_guard`,
  `test_apply_properties_readonly`, `test_edit_vi_prop_readonly`,
  `test_readonly_action_dispatch` re-run as children; each reports its verdict line and
  `Q1~.sch` is not there after it; a file a child wrote is removed again. The fourth needs
  a display: without one a `skip:` line names it.

Seen red before the cure lines were written (rows first, then the cures):
`logs/q_red_nogui_test_no_untitled_litter.txt` (X2217-Q1 and three X2217-Q3 rows red, the
fourth a `skip:`), `logs/q_red_disp_test_no_untitled_litter.txt` (X2217-Q1 and all four
X2217-Q3 rows red; each child `left=Q1~.sch`), and for the fifth check
`logs/q_red2_nogui_test_no_untitled_litter.txt` (X2217-Q1 red, naming
`test_load_window_routing`). X2217-Q2 was not seen red by a run; its message was read.

Measured beside it:

- A file that stands beside the cell BEFORE a cured check: left as it is, the same md5
  (`logs/seeded_cured_test_readonly_guard.txt`, `logs/seeded_cured_test_apply_properties_readonly.txt`;
  scratch copy, without a display).
- A script's `xschem load` of a cell with an autosave file beside it asks no box on a
  display, with the autosave on or off, and leaves the file (`probes/q1_recover_box.tcl`,
  `logs/q1_recover_box_autosave_on.txt`, `..._off.txt`). The offer `Recover unsaved changes?`
  is made at a start line and at an open by hand (`xschem_recover_backup`). So the leftover
  never made one of THESE checks wait; it is offered to the next person.

### 3. `test_descend_doors_1228` and `test_shape_draw_gate` run on a display too

"Today" at the base on a display: `test_descend_doors_1228` `RESULT: 1 FAILED (0 passed)`
in one second, no row run (`logs/base_disp_test_descend_doors_1228.txt`); the look
(`/home/analog/gbs15/driver/look11_L.md`, F1 and F2) measured `test_shape_draw_gate`
standing at the form until the launcher's 200 s.

- **`test_descend_doors_1228`**: the refusal on a display is gone. On a display `ask_save`
  has a stand-in for the suite's run: `yes` to the question `Do you want to open this
  cell's own schematic instead?` and to no other; any other question gets `no` and is kept.
  `ciw_echo` keeps what the Command window is told and hands it on. Row **C4**'s first
  element reads, on a display, the short form of issue 2038 whole in the status line and
  exactly one sentence that ends `Opened the cell's own schematic instead.` in what the
  Command window was told at A5; without a display it is as it was. New, display only:
  **X2217-D1** (at A5 one question was asked, that one, and it names `x3`, `comp3_pex` and
  `comp3.sch`), **X2217-D2** (nothing else asked a question in the whole run, and that one
  was asked). Without a display one `skip:` line names both.
- **`test_shape_draw_gate`**: on a display `enter_text` has a stand-in that answers as
  `Cancel` does and counts the forms. New, display only: **X2217-S1** (the form came up once
  under each live shape: the count of `::ARMS`). Without a display one `skip:` line.
- One entry each in `dcases`, with a note after the list.

Controls, each the suite with one named change made in memory (`probes/ctl_lib.tcl`; the
file on disk is not touched), on a private display:

| control | what it shows |
|---|---|
| `ctl_1228_c4old` (C4's old element on a display) | `C4 ... -> {0 1}`, 1 FAILED (32 passed): the row had to be turned |
| `ctl_1228_no` (the stand-in answers `no`) | A5, C3, C4, A6, D2, D3 red, 6 FAILED (27 passed): the six rows the look named for `No` |
| `ctl_1228_other` (one more question asked) | X2217-D2 red, naming the question |
| `ctl_shape_noanswer` (no stand-in, the suite's watchdog at 20 s) | `WATCHDOG TIMEOUT ... last output: ok:   B rect + add_graph: ESC leaves fixture whole`, exit 124, 61 rows before it: the wait the look measured |

By the gate's rule both suites are not failed on both arms (`logs/d2_t1*`).

### 4. Row PF9a of the property form's older checks (issue 2239)

- "Today" at the base, through the launcher from the root, on a display
  (`logs/pf_before_disp.verdict`): 287 PASS, 1 FAIL (`PF9a`), `PF9b` and `PF9c` PASS.
  `probes/pf_count.tcl`: by the old path `exists=0 instances=0 tested=0`; by the new one
  117 instances, 117 tested.
- The cure: the bench's path from `$::pf_dir` in `tests/property_form/body.tcl`.
- After: 288 PASS, 0 FAIL on a display; the two verdict files differ in the line of PF9a
  alone. Without a display 36 PASS, the three PF9 rows among them, then the older
  `ERROR: invalid command name "font"` and `DONE`.
- My runs used `probes/pf_wrap.tcl`: the tree's `wrap.tcl` read and evaluated with the
  verdict file in my folder, so `/tmp/sh_pf_test.log` (dated 11 December) was not written.
- Not registered (the card's option `register` was not chosen).

## Suites, three arms (`--nogui`, the display, `--logdir`), the last state

`tests/headless/run_suites.sh` from the copy's root, `env -u DISPLAY AUDIT_DISPLAY=private`,
1920x1080, openbox; `logs/fam_summary.txt`, `logs/fen_summary.txt`, `logs/fen2_summary.txt`.

| suite | `--nogui` | display | `--logdir` | `skip:` lines |
|---|---|---|---|---|
| `test_rdw_seam_1245` | 49 | 49 | 49 | none |
| `test_descend_doors_1228` | 31 | 33 | 33 | `--nogui`: X2217-D1 X2217-D2 |
| `test_shape_draw_gate` | 422 | 423 | 423 | `--nogui`: X2217-S1 |
| `test_no_untitled_litter` | 26 | 27 | 27 | G1 on every arm (not started by the regression driver); `--nogui`: X2217-Q3 `test_readonly_action_dispatch` |
| `test_readonly_guard` | 13 | 13 | 13 | none |
| `test_apply_properties_readonly` | PASS | PASS | PASS | none |
| `test_edit_vi_prop_readonly` | PASS | PASS | PASS | `--nogui`: EVP2, EVP5-setup, EVP5 (older) |
| `test_readonly_action_dispatch` | NORESULT | NORESULT | NORESULT | finding F1; its own word is read by X2217-Q3 |
| `test_load_window_routing` | 4 FAILED (10 passed) | 14 | 14 | finding F2 |

Fences, `--nogui` and the display, every one `ALL PASS` on both: `test_issue_stamp` (102
and 102), `test_registered_banner_1626` (10, 10), `test_suite_watchdog_1403` (40, 40),
`test_audit_classifier` (75, 75), `test_startup_quiz` (681, 766), `test_ase_simchoice_1395`
(31, 31), `test_untitled_autosave_1486` (13, 13), `test_home_isolation` (123, 123),
`test_ase_saved_results_1705` (79, 92), `test_home_isolation_sh` (90, 90),
`test_t1_display_arm` (30, 30), `test_regression_concurrency_1476` (70, 70).
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

Beside the three arms:

- The litter check with NO `DISPLAY` in the environment its children get, as a regression
  run without a display hands it (`probes/litter_nodisplay.tcl`,
  `logs/litter_nodisplay.txt`): `ALL PASS (23 checks)`; the three children that need no
  display ran, passed and left nothing; the fourth is the `skip:` line.
- The four registered cases of this part started with the display lane's flags
  (`--pipe -q --logdir`), the startup folder listed at their exit
  (`probes/startup_dir.tcl`, `logs/sd_*.txt`): empty after each.
- After the last edit of `test_no_untitled_litter` (the `file join` spelling in X2217-Q1)
  it was run again on the three arms: 26, 27, 27 (`logs/forensic_*_test_no_untitled_litter.txt`);
  after the last edit of `test_descend_doors_1228` (a comment): 31, 33, 33
  (`logs/last_summary.txt`).

The autosave count of the copy (`find /home/analog/g13x -name '*~.sch' -o -name '*~.sym'`,
`tests/headless/.scratch` left out) was read before and after every run (`r.sh` prints
both): **0 at the start, 0 at the end**, and `0->0` in every run of the last state. In
between it was 1 after the runs named under "About my own runs". `/home/analog/g12t`: 0 at
the start and at the end.

## The regression's figures

- **Planned cases move by 4**: `hcases` 477 to 478 (`test_rdw_seam_1245`), `dcases` 442 to
  445 (`test_rdw_seam_1245`, `test_descend_doors_1228`, `test_shape_draw_gate`);
  `planned_cases` is the three lists and one (`/home/analog/gbs15/R13/check_lists.tcl`:
  `logs/check_lists_before.txt`, `logs/check_lists_after.txt`; both lists end at
  `test_no_untitled_litter`, no entry twice).
- `skips=`: derive it. My rows add three lowercase `skip:` lines on the arm without a
  display (one each in `test_descend_doors_1228`, `test_shape_draw_gate`,
  `test_no_untitled_litter`) and none on the display arm.
- `test_no_untitled_litter` starts four more children (about a second each).

## Join

- `tests/run_regression.tcl`: one line in `hcases` and three in `dcases`, each before
  `"headless/test_no_untitled_litter"]`, and a note block right after each list. Keep both
  sides; then `tclsh /home/analog/gbs15/R13/check_lists.tcl <copy>`.
- `tests/headless/test_no_untitled_litter.tcl`: section Q stands between section F and
  section G, two lines at the head (`::q_backup`, `::q_stood`) and one entry in the header's
  list of rows. A suite of another item that loads `xschem_library/examples/Q1.sch` and edits
  it turns X2217-Q1 red until it sets the guard before its first load.
- `tests/headless/test_rdw_seam_1245.tcl`: look LB's suite `test_rdw_window_1245` cites
  lines of this file in comments (150 to 230, 265, 505 to 514) and `test_op_param_store_1245`
  cites 196: every line above row G3b is where it was.
- `tests/headless/test_shape_draw_gate.tcl`: line 44 (`set ::autosave_backup 0`, cited by
  `test_undo_selection.tcl`) is where it was.
- `doc/claude/TEST_LESSONS.md`, section 5: the bullet `"Both arms" means the arms a suite is
  registered for` says that the two suites have a display arm now.
- `tests/headless/suite_cwd.sh`: two lines of the head note marked cured; the line count is
  the same.
- Part 2 adds to both issue files and turns their stamps.

## Decisions that are the user's

Confirm cards (choices I had to make to build):

- **C1. Row X2217-Q3 wants each of the four checks to PASS, not only to leave nothing.** As
  section F's row F4 does. So the regression now holds four older checks that were in no
  list. The alternative: a verdict of either kind is enough, and a red row of one of them
  stays unseen.
- **C2. `test_load_window_routing` is cured too and held by name in X2217-Q1.** The card
  names the checks that leave `Q1~.sch`; this one leaves `dlatch~.sch` by the same cause,
  measured. The alternative: leave it and list it.
- **C3. The stand-in of `test_descend_doors_1228` says `yes` to one question and `no` to any
  other**, and a second question is a red row. The alternative: `yes` to everything, which
  could save a file by an answer nobody gave.
- **C4. Row C4 on a display reads the short form in the status line and the whole sentence
  in the Command window.** The look's sentence: the row asked on a display for the wording of
  the arm without one.

Open cards (not built):

- **O1. `test_readonly_guard` as a case of both lists.** Green on the three arms and by the
  gate's rule. Two lines; the planned cases would move by two more. Not built: X2217-Q3
  already runs it on both arms. Recommended: leave.
- **O2. `test_readonly_action_dispatch` under the launcher** (finding F1): the two banner
  lines and a self-skip without a display, four lines. Recommended: build with part 2.
- **O3. `test_load_window_routing` without a display** (finding F2): a self-skip, three
  lines. Recommended: build with part 2.

What I searched before building (point 76): `/home/analog/gbs15/R13/work/kept_check.md` (my
four cards: clear) and `confirm_check.md` (clear); `tests/headless/owed.sh show`, read only
(`logs/owed_show.txt`): the open `rule 1245_B1_not_op_refusal` is about whether a result
that is not an operating point is refused. Row G3b pins today's answer as it did before; I
changed where its C element counts and nothing of what it expects. NEAR, nothing decided.

## Findings

### F4 MEDIUM, older, and done by my own run: the registered fence `test_t1_display_arm` writes seven session logs into `/tmp`

What happened. I ran the fences through `tests/headless/run_suites.sh` with no `TMPDIR` of
my own. `test_t1_display_arm` (a case of both lists) has a row, TD11, that starts every
registered suite whose `skip:` line asks `devdisplay.sh status`:
`test_typeless_symbol_1603`, `test_ps_valid_1350` and `test_ev_precision_bound_1606`. Each
of them starts xschem children on a display with neither `--nolog` nor `--logdir`
(`.scratch/_typeless1603_*/n2.tcl`, `_psvalid_*/v26dprint_ps.tcl` and `_svg.tcl`,
`_evprec1606_*/d1.tcl` to `d4.tcl`), and each child writes a session log into `$TMPDIR`,
else `/tmp`. My two runs of the fence (`--nogui` ended 04:51:59, the display 04:53:54)
wrote fourteen (seven a run, counted afterwards); the ten files `/tmp/Xschem.log*` that
stand there now carry my copy's path in their `# launch:` line and times from 04:51:57 to
04:53:52. Whatever stood under those ten names before 04:51 was pushed out (I had not
listed them). I cannot give it back; I did not write, move or delete a file there
afterwards.

Measured after it (`logs/forensic_summary.txt`, each suite once with
`TMPDIR=/home/analog/gbs15/R13/X/tmp`): `test_t1_display_arm` writes 7 session logs per
run, all into that folder, and passes (30 checks); the newest file in `/tmp` stayed
04:53:52. Every other fence of this part and `test_no_untitled_litter` on its three arms
wrote 0. So no other run of mine wrote there.

Who else it reaches: every run of that fence by any agent. The three suites are cases of
`hcases` themselves, and by their own `skip:` lines their display children start when
`devdisplay.sh status` finds a display, so a whole regression would write there too; that
was read, not measured inside a whole run.

Cures: (a) for runs: `TMPDIR=<a folder of one's own>` in front of every suite start, not
only of a start in the user's form (measured: nothing goes to `/tmp`, the fence passes);
(b) for the tree: `--nolog` on the display children of the three suites, three start
lines, tests only. Not built: beside this part, and the suites are not in its cards.

### F1 LOW, older: `test_readonly_action_dispatch` ends NORESULT under `run_suites.sh` on every arm

On a display it prints its own word `ACTION_READONLY_TEST_PASS` and exits 0 (row X2217-Q3
reads that word); the launcher does not. Without a display it stops at `focus -force .drw`
with exit 0 and no verdict. Steps: `tests/headless/run_suites.sh test_readonly_action_dispatch`
and the same with `--nogui` (`logs/fam_*_test_readonly_action_dispatch.txt`). Not cured: the
driver's addition names `test_readonly_guard`. The cure: card O2.

### F2 LOW, older: `test_load_window_routing` is red without a display

`tests/headless/run_suites.sh --nogui test_load_window_routing`: `RESULT: 4 FAILED (10
passed)` (LR1b, LR5b, LR5e, LR6), before and after my line
(`logs/sib_nogui_test_load_window_routing.txt`, `logs/fam_nogui_...`). Its header says
`Needs X`; it has no line that skips. In no list. The cure: card O3.

### F3 LOW: the note at the head of `tests/headless/suite_cwd.sh` is a dated list

It names nine suites that leave an autosave beside a cell of the tree. Two lines are marked
cured by this item; `test_undo_link_symbols` (`nand2~.sch`) leaves nothing on either arm
today; the five of `tests/from_user` and the SANDBOX library are held by section F. Nothing
re-checks the note.

## Gaps I know of

- X2217-Q2 was not driven red by a run (a file put beside the tree's own `Q1.sch`): read only.
- X2217-D1 has no control of its own: before the cure no row of the suite ran on a display.
- The whole regression was not run (the driver's). The suites were run through
  `run_suites.sh`, and the registered ones once more with the flags the regression gives a
  case (`t1like.sh`; for the arm without a display with `--nolog` added, by the round's
  rule), not inside the regression's lanes and its one shared test home.
- `full_audit.sh` still runs the two display suites with `--nogui` only (its `nogui_tests`
  string): not touched.
- The suites of the item's family that only part 2 touches (`test_ase_core`,
  `test_cadence_drag`, `test_wire_vertex_grab`, `test_select_at`, `test_hi_descend`,
  `test_action_replay`, `test_ase_run_says_no_netlist_1984`) were not run: nothing of this
  part is read by them.
- The first runs of the fences had no `TMPDIR` of mine (finding F4); the count of session
  logs per fence was taken afterwards, on the display arm, with it.
- On `/home/analog/g12t` one run only (the probe of section 2, its binary, a scratch copy):
  `src/` and `tests/` of that tree and of this copy's base do not differ
  (`git diff --stat 6abbbe063 da2c31c76 -- src tests` is empty), so "the base in this copy"
  is the same code.

## About my own runs

- One process tree at a time, each start behind `ok_to_run.sh` at `nice -n 15 ionice -c 3`,
  under the launchers' `timeout` (probes: `timeout 400`). No `kill`. Nothing left running.
- **`/tmp/Xschem.log*`: two runs of mine wrote there (finding F4).** Every start I typed
  carried `--nolog`, or `--logdir` with a folder of the launcher's or of mine; the writes
  came from children that a registered fence starts itself. From 04:59 on every run of
  mine had `TMPDIR` in my folder.
- The registered fence `test_t1_display_arm` ends its own fixture processes with `kill`
  (its text, by the pids it started); I ran it as it is and typed no `kill`.
- The runs that left `Q1~.sch` or `dlatch~.sch` in the copy were the measurements of
  "Today" and the red runs; each file was removed right after (`r.sh` and the summaries say
  when), and the red runs of `test_no_untitled_litter` removed their children's themselves.
- Nothing written outside `/home/analog/g13x` and `/home/analog/gbs15/R13/X/` (the
  launchers' throwaway homes and the session scratch aside). `/home/analog/g12t`: read and
  run only; `git status --porcelain` there is empty and its autosave count is 0.

## What the driver must decide

0. F4: who takes `--nolog` for the display children of the three suites (three lines), and
   whether every agent's suite runs get `TMPDIR` of their own from now on.
1. C1: keep "the four checks must pass" in X2217-Q3, or "a verdict of either kind".
2. C2: keep `test_load_window_routing` in this item, or take its two hunks out.
3. O2 and O3: hand to part 2, or leave as findings.

## Repair pass

On the second reader's report (`/home/analog/gbs15/driver/verify13_X1.md`: 0 HIGH, 1 MEDIUM
older, 6 LOW) and the driver's rulings (`/home/analog/gbs15/R13/rulings13_X.md`). Tests and
papers only; no line of `src/`. Clock, from `date`: start 07:41:39 on 12 December 2026, the
last run ended at 08:15:51, the pass at 08:17:01 (limit 08:31:39). Waited on the guard: 0 s. Every suite run and every xschem start of
this pass carried `TMPDIR=/home/analog/t13/x`, printed in the same command.

**What this section replaces above:** finding F4 is cured in the tree (ruling 1); the rows
X2217-Q1 to X2217-Q3 read and say more than the section "What is built" tells (rulings 2
and 3); the sentence of X2217-S1 is shorter (ruling 4); `test_descend_doors_1228` and
`test_shape_draw_gate` end with the tree's two banner lines (ruling 5); open cards O2 and O3
are named for part 2 (ruling 5). The planned cases and the `skip:` lines are as above (+4;
three lines on the arm without a display).

**Procs changed or added in this pass (tests only):** added `q_lib_tildes` and `q_why`,
changed `run_child` (`tests/headless/test_no_untitled_litter.tcl`); changed `child`
(`tests/headless/test_typeless_symbol_1603.tcl`, `tests/headless/test_ev_precision_bound_1606.tcl`,
`tests/headless/test_snprintf_fmt_1608.tcl`) and `child_export`
(`tests/headless/test_ps_valid_1350.tcl`): one word each. No proc of `src/`, no C function.

### Ruling 1, BUILT: no registered check writes a session log outside its own folder

- `--pipe -q` is `--pipe -q --nolog` on the display start line of `child` in
  `test_typeless_symbol_1603.tcl`, of `child_export` in `test_ps_valid_1350.tcl` (before
  `{*}$dflag`, which holds `-d <level>` or nothing, never `--logdir`), of `child` in
  `test_ev_precision_bound_1606.tcl`, and on the dormant line of `child` in
  `test_snprintf_fmt_1608.tcl` (before `{*}$pre`). The `timeout` stays inside
  `devdisplay.sh exec`.
- No row of those suites reads a session log. By text: the code lines of the first three
  hold none of `Xschem.log`, `logfile`, `log_action`, `action_log`, `--logdir`, `ciw_echo`,
  `replay_action` (0 each); the fourth holds the C stub variables of the action log it
  links `util.c` against and one row's name, and opens no log. By measure: the gated rows
  N2, V26 and D1 to D4 ran with the word through row TD11, which is `ok` and names them.
- **Row X2217-TD11L** of `test_t1_display_arm.tcl`, beside TD11: every child of TD11 (the
  three suites and the control child) is started with `TMPDIR` set to `tmp11` inside the
  fence's own scratch; after them no file `Xschem.log*` stands there. It wants at least one
  suite whose gated rows ran, and names the start of each log it finds.
- Red first, before the four words were written (`logs/rp_red_nogui_test_t1_display_arm.txt`):
  `FAIL: X2217-TD11L ... session logs left there (must be none): 7`, `1 FAILED (30 passed)`.
  That first text named the seven as `?`: my pattern began with `--` and Tcl read it as an
  option; repaired (`regexp --`) before the next run.
- After the cure (`logs/rp_cured_nogui_test_t1_display_arm.txt`): `ALL PASS (31 checks)`:
  the fence's 30 rows as before, and the new one.
- With one of the three lines put back in memory (`probes/ctl_td11_putback.tcl`: TD11 starts
  `test_typeless_symbol_1603` through `probes/w_typeless_putback.tcl`, which takes the word
  out of that one line; no file written): `FAIL: X2217-TD11L ... session logs left there
  (must be none): 1, started as: _typeless1603_<pid>/n2.tcl`, `1 FAILED (30 passed)`; TD11
  itself `ok`.
- Files `Xschem.log*` in `/home/analog/t13/x` after each run of the fence: 0 after the red
  run, 0 after the cured run, 0 after the control, 0 after the run on a display, 0 after
  the last run without one (what the children wrote in the red run and in the control went
  into the fence's scratch, which the fence removes). Newest time of `/tmp/Xschem.log*`
  (`ls -la --time-style='+%d %H:%M:%S'`): `12 04:53:52` before the first start of this pass
  and `12 04:53:52` after the last; it did not move. `/home/analog/t13/x` holds no file.
- The four suites on the arm they are registered for (`hcases`; `--nogui`): 9, 28, 68 and
  48 checks, `ALL PASS`. Started alone, the three print their `skip:` line for N2, V26 and
  D1 to D4 (`devdisplay.sh status`: `state: stale`, no dev display is up), as before; those
  rows ran through TD11.

### Ruling 2, BUILT: a red child of row X2217-Q3 says why

`run_child` keeps the child's exit status (`::run_child_status`); `q_why` turns it and the
child's output into one line. With the reader's four stand-ins in the children's place
(`probes/ctl_q3_kids.tcl`, reading `/home/analog/gbs15/R13/Xv/kids/`; `logs/ctl_q3_kids.txt`):

    ... test_readonly_guard ... (left={} child said: exit status 0, 1 FAIL line(s): FAIL: control: delete mutates writable (stand-in))
    ... test_apply_properties_readonly ... (left={} child said: timed out after 60 s)
    ... test_edit_vi_prop_readonly ... (left={} child said: the script is not there: /home/analog/gbs15/R13/Xv/kids/test_edit_vi_prop_readonly.tcl)
    ... test_readonly_action_dispatch ... (left={} child said: no verdict line, exit status 0, its last lines: ok:   a row before the death | Tcl_AppInit() error: can not execute <the stand-in>, please fix: | stand-in: a Tcl error in the child | Line No: 2)

Four red rows, `RESULT: 4 FAILED`; each names its own cause. (xschem ends 0 on a Tcl error
of its script with `--pipe`; the exit status is in the sentence so that a reader sees it.)

### Ruling 3, BUILT: X2217-Q2 looks at the whole library, X2217-Q1 says what it is

- `q_lib_tildes`: every `*~.sch` and `*~.sym` under `xschem_library`, at every level (a
  linked folder is not followed), as paths from the tree's root. **X2217-Q2** reads it at
  the suite's head, names each file (the first ten) and removes nothing. **X2217-Q3** reads
  the same after each child and is red for a file that was not there before that child; it
  removes one file only, `xschem_library/examples/Q1~.sch`, when that is what the child
  left, and names and leaves any other.
- **X2217-Q1**'s sentence: `by their text: every suite that names examples/Q1.sch on one
  line, and test_load_window_routing, sets the guard before its first load`.
- Issue 2217, Limits: the three things the text row does not see (a guard switched on again
  before the load; the cell under another spelling; another cell of the library), and the
  sentence on two lanes. `doc/claude/TEST_LESSONS.md`: "a new one joins by its text" says
  by which spelling.
- X2217-Q2 seen red on a stand-in library (`probes/ctl_q2_lib.tcl`: the suite's `repo` is
  a folder of mine holding `xschem_library/examples/deep/deeper/cellA~.sch` and
  `xschem_library/devices/res~.sym`; `logs/ctl_q2_lib.txt`): `FAIL: X2217-Q2 ... (2 THERE:
  xschem_library/devices/res~.sym, xschem_library/examples/deep/deeper/cellA~.sch -- ...
  nothing is removed here, and the four checks of row X2217-Q3 were not started)`, X2217-Q1
  `ok`, no row X2217-Q3, `RESULT: 1 FAILED`; both files unchanged after (`md5sum -c`: OK,
  OK). X2217-Q3's wider look was not driven red by a child that leaves another cell's file:
  it is read from the code (`q_lib_tildes` before and after each child), a gap.

### Ruling 4, BUILT: two rows say what they read

- X2217-S1: `on a display the form Enter text came up once under each live shape` (the
  smaller of the two: the sentence; the row reads the count of forms).
- G3b: where `update_op()` is not found the row's three counts are the word.
  `probes/ctl_g3b_nofunc.tcl`: `G3b ... -> {ok ok not_op not_op NOFUNC NOFUNC NOFUNC}`.

### Ruling 5, BUILT (a few lines each)

- `test_descend_doors_1228` and `test_shape_draw_gate` end with `OVERALL: ok (<n> checks)`
  and `RESULT:` last. By the gate's rule (`t1like.sh`), both arms: `banner_complete=1`, not
  failed (`OVERALL: ok (31 checks)` and `(33 checks)`; `(422 checks)` and `(423 checks)`).
  One row driven red in each, on a display: `ctl_1228_c4old` ends `OVERALL: notok`,
  `RESULT: 1 FAILED (32 passed)`, exit 1; `ctl_shape_nocount` ends `OVERALL: notok`,
  `RESULT: 1 FAILED (422 passed)`, exit 1; the gate's rule over both: `banner_complete=0`,
  failed.
- PF9a: where the sheet holds no instance the row is `FAIL: PF9a the bench was NOT FOUND or
  holds no instance (xschem_library/examples/mos_power_ampli.sch, from this script's
  folder): rows PF9b and PF9c below looked at nothing` (`probes/pf_wrap_gone.tcl`, the
  bench's name changed in memory; `logs/pf_gone.verdict`). As it is: 288 PASS and 0 FAIL on
  a display, the verdict file byte for byte the one of the first cut; without a display
  the three PF9 rows PASS. `/tmp/sh_pf_test.log` was not written (dated 11 December).
- **Named for part 2, not built here:** `test_readonly_action_dispatch` ends NORESULT under
  `run_suites.sh` on every arm (finding F1, card O2); `test_load_window_routing` is `4
  FAILED (10 passed)` without a display (finding F2, card O3); the `nogui_tests` string of
  `tests/headless/full_audit.sh` still runs `test_descend_doors_1228` and
  `test_shape_draw_gate` with `--nogui` only; the property form's checks write their
  verdict to the fixed file `/tmp/sh_pf_test.log`.

### Rulings 6 and 7

- 6: C1 and C2 are confirmed; nothing to build.
- 7, an OPEN card, not built and nothing removed: **xschem's own temp folders do not follow
  `TMPDIR`.** `/tmp/xschem_undo_*` and `/tmp/xschem_web_*` are made by every xschem and
  removed at its end; one that is ended by a signal or a time limit leaves them, and an
  emergency save goes to `/tmp/xschem_emergencysave_*`. The reader counted, for one sweep
  of the display cases that start a child: about 60 `xschem_emergencysave_*`, 70
  `xschem_web_*` and 4 `xschem_undo_*`, and 17866 `xschem_emergencysave_*` standing in
  `/tmp`. Options: `build` (xschem makes its own temp folders under `TMPDIR` where it is
  set; a change of the product) or `leave` (the round's rule "nothing under /tmp" names
  them as the exception). No recommendation of mine: it is the product's.

### What changed that nobody asked for

- `run_child` sets one global more; its other callers (rows N3 on, F4) read nothing new.
- X2217-Q3 removes less than before: only `Q1~.sch`, and only when it is what the child
  left. An autosave file of another cell that appears during a child is named and left.
- X2217-Q2 is red for an autosave file of ANY cell of the library (ruled), so also for
  somebody's unsaved work on any library cell in the tree the regression runs in.
- The control child of TD11 gets the temp folder too.
- A child with no verdict line shows its last lines (up to four) in the row.
- On a failure the two display suites print `OVERALL: notok` before `RESULT:`.
- `doc/claude/TEST_LESSONS.md`: one sentence changed, two bullets added (session logs; a
  row that runs a child says why).

### Gaps of this pass

- A whole regression, and the three suites with a display of their own inside one: the
  driver's. Two lanes at once: not run (one process tree at a time).
- The fence `test_t1_display_arm` was not run with `--logdir` (it is in `hcases` alone).
- No run of this pass was made without the temp folder.

### Runs of the last state

All with `env -u DISPLAY AUDIT_DISPLAY=private`, `TMPDIR=/home/analog/t13/x`, through
`ok_to_run.sh`, niced, each under `timeout`. Autosave files in the copy (`git status
--porcelain --ignored | /usr/bin/grep -c '~\.s'`): 0 before and 0 after every run, and 0 at
the end. Session logs in `/home/analog/t13/x`: 0 after every run under `run_suites.sh`
and after every control (the runners print the count on their first line).

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_rdw_seam_1245` | ALL PASS (49) | ALL PASS (49) | ALL PASS (49) |
| `test_descend_doors_1228` | ALL PASS (31) | ALL PASS (33) | ALL PASS (33) |
| `test_shape_draw_gate` | ALL PASS (422) | ALL PASS (423) | ALL PASS (423) |
| `test_no_untitled_litter` | ALL PASS (26) | ALL PASS (27) | ALL PASS (27) |
| `test_readonly_guard` | ALL PASS (13) | ALL PASS (13) | ALL PASS (13) |
| `test_apply_properties_readonly` | PASS | PASS | PASS |
| `test_edit_vi_prop_readonly` | PASS (3 `skip:`) | PASS | PASS |
| `test_readonly_action_dispatch` | NORESULT (older, F1) | NORESULT | NORESULT |
| `test_load_window_routing` | 4 FAILED (10 passed) (older, F2) | ALL PASS (14) | ALL PASS (14) |

| fence | `--nogui` | display |
|---|---|---|
| `test_issue_stamp` | ALL PASS (102) | ALL PASS (102) |
| `test_audit_classifier` | ALL PASS (75) | ALL PASS (75) |
| `test_suite_watchdog_1403` | ALL PASS (40) | ALL PASS (40) |
| `test_registered_banner_1626` | ALL PASS (10) | ALL PASS (10) |
| `test_home_isolation` | ALL PASS (123) | ALL PASS (123) |
| `test_regression_concurrency_1476` | ALL PASS (70) | ALL PASS (70) |
| `test_t1_display_arm` (30 rows and X2217-TD11L) | ALL PASS (31), run again at 08:15:51 after its last edit | ALL PASS (31) |

- The four suites of ruling 1, `--nogui`: `test_typeless_symbol_1603` 9,
  `test_ps_valid_1350` 28, `test_ev_precision_bound_1606` 68, `test_snprintf_fmt_1608` 48,
  each `ALL PASS`.
- The property form: 288 PASS and 0 FAIL on a display; the three PF9 rows PASS without one.
- The gate's rule (`t1like.sh`), both arms: `banner_complete=1`, not failed, for
  `test_rdw_seam_1245`, `test_descend_doors_1228` and `test_shape_draw_gate`.
- `tclsh /home/analog/gbs15/R13/check_lists.tcl /home/analog/g13x`: `hcases` 478, `dcases`
  445, the last entry of each `headless/test_no_untitled_litter`, no entry twice, the quiz
  bank complete. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- Controls, each red as written in its ruling above: `ctl_td11_putback`, `ctl_q3_kids`,
  `ctl_q2_lib`, `ctl_g3b_nofunc`, `ctl_1228_c4old`, `ctl_shape_nocount`, `pf_wrap_gone`.
  Every control changes the suite's text in memory; none writes a file of the tree.
- `git status --porcelain`: 21 lines (16 after the first cut, and the fence and the four
  suites of ruling 1); none under `src/`. No commit.
- Not run: the whole regression (the driver's), and no suite twice at once.

## The driver's own check (after the repair pass)

Run by the driver on 12 December 2026 from 08:18 to 08:39, in this copy as the builder left it, one start at a
time, every start with a temp folder of the driver's own (`TMPDIR`):

- Eighteen suites on `--nogui`, the display and `--logdir`, 54 runs, 54 PASS: test_rdw_seam_1245 (49 checks on
  each arm), test_descend_doors_1228 (31, 33, 33), test_shape_draw_gate (422, 423, 423), test_no_untitled_litter
  (26, 27, 27), test_readonly_guard (13), test_apply_properties_readonly, test_edit_vi_prop_readonly,
  test_typeless_symbol_1603 (9), test_ps_valid_1350 (28), test_ev_precision_bound_1606 (68),
  test_snprintf_fmt_1608 (48), test_t1_display_arm (31), test_issue_stamp, test_home_isolation,
  test_registered_banner_1626, test_audit_classifier (75), test_suite_watchdog_1403 (40),
  test_regression_concurrency_1476 (70).
- test_t1_display_arm ran three times with that temp folder: no file `Xschem.log*` stood in it after, and the
  newest file `/tmp/Xschem.log*` was the same before and after (12 December 04:53:52).
- `tclsh tests/headless/issue_stamp.tcl`: ok (0 problems). The two lists: no duplicate, the quiz bank complete.
- Autosave files in the copy after the runs: none.
- Read by the driver: the pass's diff whole (the four `--nolog` lines, row X2217-TD11L, section Q of
  test_no_untitled_litter). Not run by the driver: the whole regression (it runs once, on the merged copy).

# Part 2 (the older reds and flakes of the tree's own checks, by name; row D43 of the tip of the day)

On the order `/home/analog/gbs15/R13/rulings13_X2.md`, in a new copy, `/home/analog/g13xb` (a
linked worktree at the merge copy's head `503fe897f`, built). Tests, the two lists and the
papers only: no line of `src/`. Probes and logs: `/home/analog/gbs15/R13/X2/`. Clock, from
`date`: start 08:59:41 on 12 December 2026, the last run ended 09:52:04, the part at 09:53 (limit 10:39:41). Waited on the guard:
60 s (one start). Every suite run and every xschem start carried `TMPDIR=/home/analog/t13/xb`, printed in
the same command. Newest `/tmp/Xschem.log*`: `12 04:53:52` before the first start and
`12 04:53:52` after the last. Autosave files in the copy (`git status --porcelain --ignored |
/usr/bin/grep -c '~\.s'`): 0 before, 0 after every run, 0 at the end.

**A thing of mine to say first.** One run of the saved-results suite under a path with
capitals, and one control of it, wrote 40 files outside my folder and my copy: into
`/home/analog/gbs15/r13/x2/scratch/_saved_1705_<pid>/`, the lowercased twin of my folder's
`Scratch`. That is the defect the run was looking for (below, name 3), and I had not seen that
it writes there before I started it. I removed the 40 files and the 49 empty folders by their
literal paths (`rm`, `rmdir`; `/home/analog/gbs15/r13` did not exist before and is gone). The
listing is `logs/twin_listing_of_my_capitals_run.txt`. The twins of earlier rounds
(`/home/analog/gbs15/r9`, `r11`, `r12`: 20, 40 and 40 files of the same suite, newest 8, 9
and 11 December) are not mine and stand as they were.

## The list, name by name

"Before" is the suite as it stood at the merge head (`git show HEAD:`), run on the arm it is
red on with this copy's xschem and with `/home/analog/g12t`'s (`old.sh`: the old text, the
neighbours of my copy, `XSCHEM=` the other binary; `git status` of g12t the same before and
after every such run). Every one was the same with both binaries: none is the batch's.

| name | arm | before (both binaries) | verdict | now (`--nogui` / display / `--logdir`) |
|---|---|---|---|---|
| `test_cadence_drag`, 2 rows | display | `2 FAILED` | the check: CURED | SKIP / 19 / 19 |
| `test_wire_vertex_grab`, 1 row | display | `1 FAILED` | the check: CURED | SKIP / 10 / 10 |
| `test_snap_bindkeys` | display, no log | `FAIL`, 8 rows | the check (needs the log): CURED | SKIP / 46 / 46 |
| `test_op_param_store_1245`, PK1 | every arm | `1 FAILED (164 passed)` | the check: CURED | 165 / 165 / 165 |
| `test_calc_selector_names`, PK11 | display, `--logdir` | `1 FAILED (138 passed)` | the check: CURED | 139 / 138 + 1 `skip:` / 138 + 1 `skip:` |
| `test_ase_core`, NT17 NT18 | `--logdir` | `2 FAILED (695 passed)` | the check: CURED | 697 / 697 / 697 |
| saved results (1705), SVR0 SVR10 | a path with capitals | `2 FAILED (77 passed)` | the check, on the simulator's limit: CURED; the limit handed back | 80 / 93 / 93, and 80 / 93 under capitals |
| `test_select_at` | `--nogui`; display | NORESULT; `5 FAILED` | the check: CURED | SKIP / 15 / 15 |
| `test_hi_descend` | every arm | NORESULT (26 rows green, a sentence of its own) | the check: CURED | 26 / 26 / 26 |
| `test_action_log_dispatch` | without `--logdir` | NORESULT | the check: CURED | SKIP / 17 / 17 |
| `test_multi_window` | `--nogui` | NORESULT | the check: CURED | SKIP / 15 / 15 |
| `test_readonly_action_dispatch` | every arm | NORESULT | the check: CURED | SKIP / 4 / 4 |
| `test_gesture_end_log` | without the log | NORESULT | the check: CURED | SKIP / 32 / 32 |
| `test_context_menu_log` | without the log | NORESULT | the check: CURED | SKIP / 8 / 8 |
| `test_action_replay.sh` | display | `1 FAILED` | the check: CURED | `ALL PASS`, 12 `ok:` (a shell suite: one arm) |
| `test_load_window_routing` | `--nogui` | `4 FAILED (10 passed)` | the check: CURED; one row's cause handed back | SKIP / 14 / 14 |
| W7 of `test_ase_run_says_no_netlist_1984` | display | green alone; red once on record | the check, cause FOUND: CURED | 2 / 18 / 18, display ten times |
| H7, H2b of `test_home_isolation` | both | green | NOT made red; left | 123 / 123 (a fence: two arms), four runs here and four in part 1 |
| `full_audit.sh`'s `nogui_tests` | | two display suites named | CURED | row T2 |
| the property form's verdict file | | fixed `/tmp/sh_pf_test.log` | CURED | a file per run under `$TMPDIR`; 288 PASS, 0 FAIL on a display |

On a display without a log the five suites that need the log print `RESULT: SKIP (no log)` and
the launcher runs them once more with a log on the same arm: the counts in the display column
are those rows.

What each cure is, in a sentence each (the issue file 2239 says them whole):

1. **Needs an arm** (`test_select_at`, `test_action_log_dispatch`, `test_gesture_end_log`,
   `test_context_menu_log`, `test_snap_bindkeys`, `test_readonly_action_dispatch`,
   `test_multi_window`, `test_load_window_routing`, `test_cadence_drag`,
   `test_wire_vertex_grab`): `arm_need` before the first window command prints one `skip:` line
   with the armed spelling and `RESULT: SKIP (...)`. A start that ASKED for a log and has none
   is not excused (row U3).
2. **A verdict no launcher read** (`test_hi_descend`, `test_readonly_action_dispatch`): the
   gate's banner beside their own line. The other cured suites print it too.
3. **`test_cadence_drag`**: no wire moved. The gate came to rest with a pin on a wire, xschem
   broke that wire in two there (`290 -380 440 -380` became `330 -380 440 -380` and `290 -380
   330 -380`; the same with fluid editing on and off), and the rows counted wires by index. They
   compare what the wires cover.
4. **`test_wire_vertex_grab`**: "stock" set the cadence switch alone; fluid editing, on by
   default, gates the grab of a free end by itself (`handle_button_press`). The row sets both;
   a new row holds the default.
5. **PK1**: the caller's shell exports `PDK` (`gf180mcuD` here), so "nothing set" was not so.
   The row reads the inherited name, takes it away, goes on.
6. **PK11**: a fixture row that wants `winfo` absent; on a display it is one `skip:` line.
7. **NT17, NT18**: the sink list wanted is the arm's (`log` with a session log, and the notice
   in the file; empty with `--nolog`).
8. **SVR0, SVR10**: the fixture plants the OP dump at the lowercased path the simulator is
   handed; under capitals that is a twin folder outside the scratch. The suite takes a scratch
   root without a capital and says so; the lowercased path is not changed.
9. **`test_action_replay.sh`**: the log writes `xschem instance lab_pin.sym ...`, the row
   wanted `{lab_pin.sym}`.
10. **W7**: the row read `wm stackorder` in the moment the sentence went up; the product's
    `raise` (`ase::ui::status_front`) is carried out by the window manager in its own time. The
    one record of the flake is `{1 {{Status: Error} red} 1 0 1}`: the fourth value, the session
    window over the sheet. The row waits, bounded (4 s), then reads.

**Handed back, the product's (not cured, no row changed for them):**

- **P-1. A run folder with a capital letter in its path: no fault of the product** (corrected
  in the repair pass of part 2; my first wording described a lost dump, read from two procs,
  which is not what a run does). Both simulators fold a redirect's path to lower case (the
  second reader's measure), and the product therefore does not ask for the dump in such a
  folder: `ase::op_dump_reachable_dir` answers 0, the per-device shape is taken, a sentence
  names the cure; row X5 of `test_op_dump_altshow` holds it. A designer loses speed there,
  not the operating point. Issue 2239, Open 1. What a capital did lose is issue 2199.
- **P-2. Without a display `xschem load -window .nope.drw <file>` loads and says nothing**
  (`has_x &&` in the load branch of `scheduler()`); on a display it is refused. It was row LR6
  without a display. Issue 2239, Open 2.

**H7 and H2b of `test_home_isolation`: not made red.** Alone the suite was `ALL PASS (123
checks)` on each of its eight runs of this item (four here, two per arm; four in part 1). It
was not run beside another run: one process tree at a time. What is on record of the one red
(`/home/analog/gbs15/R13/own/RC_c.out.bad`, written 04:49:44 on 12 December): the verdict line
only, `nogui test_home_isolation :: FAIL ... 1 FAILED (122 passed)`; the red row's own line was
not kept, so WHICH row it was is not on record. What was alive on the machine in that minute:
my part 1's run of the sibling fence `test_home_isolation_sh` on a display, in
`/home/analog/g13x` (04:48:58 to 04:49:50, `X/logs/fen2_summary.txt`), and before it the same
fence without a display (04:48:03 to 04:48:58). Both fences start and reap private X servers
and read the machine's process list. So the one red is a run of this fence BESIDE its sibling
in another copy: a collision candidate, not a flake of a row alone, and not a cause shown. Read
for it: the fixtures of H2 and H2b take a display number of 150 to 169 behind a lock file made
with EXCL (`free_fixture_num`); H7 forces its lost race on the private arm's numbers (from
`:100` up) with a stand-in server. I did not find the shared name in the time. Issue 2239,
Open 3, recommends trying the pair once on purpose and keeping the red row's line.

## Row D43 of `test_startup_quiz`

The limit is 680 px on every screen (one line in place of `int([winfo screenheight .] * 0.7)`),
and the row's sentence names the tallest answered question.

The row prints the tallest answered question and its height on every run and asserts the
limit only, so neither figure is quoted here (the logs keep them: `X2/logs/`). Measured with:

| bank | screen | tallest answered |
|---|---|---|
| the copy's | 1366x768 | under the limit |
| the copy's | 1920x1080 | the same question, the same height |
| joined (the copy's and every question the other nine banks hold that it lacks) | 1366x768 | the same |
| joined | 1920x1080 | the same |
| joined, and the other texts of a question the copy also holds, under ids of their own | 1366x768 | the same |

- The joined bank is `/home/analog/gbs15/R13/X2/joined_bank.tcl` (`join_bank.tcl`: 28 questions
  from g13v 5, g13w 3, g13va 2, g13wa 3, g13xa 6, g13t 4, g13rp 2, g13rd 2, g13rq 1). The suite
  was pointed at it in memory (`probes/ctl_quiz_joined.tcl`: the line `set bankfile ...` of the
  suite names my file; the copy's bank is not changed). In those runs the rows about the shipped
  bank's own count and proofs are red, as they must be (the other items' procs are not in this
  copy); row D41 says 538 and row D43 is `ok`.
- **No question passes 680 px**, in any of the banks.
- Seen red, twice: (a) with a stand-in question 737 px tall at 1920x1080
  (`probes/ctl_quiz_tall.tcl`): `FAIL: D43 ... -> {standin-too-tall-for-a-768-screen=737 {}}`;
  the limit before, 756 px there, passed it. (b) with the limit as it was, at 1366x768
  (`probes/ctl_quiz_old768.tcl`): `FAIL: D43 ... 537 px ...`, 15 questions named, as the card
  says. As it is: `ALL PASS (792 checks)` at both screens.

## Rows added or changed, and how each was seen red

| row | suite | seen red |
|---|---|---|
| U1 to U4, T1, T2, N-<suite> (10), L-<suite> (5) | `test_arm_need_2239` (new) | `probes/ctl_arm_before.tcl` (the fence looking at the suites and the audit as they were at the merge head), on a display: `17 FAILED (4 passed)`: T1, T2, the ten N rows, the five L rows. `probes/ctl_arm_mutant.tcl` (the unit rows reading a mutant of `arm_need.tcl`): U1 to U4 red, `4 FAILED (12 passed)` |
| the two "leaves wires behind" rows; the instrument's row (new) | `test_cadence_drag` | before: `2 FAILED`; with the Ctrl key taken from the drag in memory (`ctl_cd_attached`): `FAIL: Ctrl+drag leaves wires behind`, `1 FAILED (18 passed)` |
| stock row (changed); "fluid editing ON" row (new) | `test_wire_vertex_grab` | before: `1 FAILED` |
| PK1 (changed, one value more) | `test_op_param_store_1245` | before: `{gf180mcuD pk_from_env ...}`, on every arm from this shell |
| PK11 fixture (a `skip:` on a display) | `test_calc_selector_names` | before: `{PRESENT 0}` on a display |
| NT17, NT18 (changed, one value more each) | `test_ase_core` | before, `--logdir`: `2 FAILED (695 passed)`; with a log writer that claims and writes nothing (`ctl_nt17_claim`, `--logdir`): both red, `... log 1 NOT-in-the-log` |
| first row of SVR0 (new); SVR0, SVR10 | `test_ase_saved_results_1705` | without the move, under capitals (`ctl_svr_nomove`): three red, the new row `{0 0}` |
| placed-instance row | `test_action_replay.sh` | before: `FAIL: log missing placed instance`; with `res.sym` placed in a copy of the script: the same line |
| W7 (a bounded wait before the read) | `test_ase_run_says_no_netlist_1984` | `ctl_w7`: the row as it was with the raise 300 ms late: `{1 {{Status: Error} red} 1 0 1}`; the row as it is with the raise late: `ok`; with the session window never brought forward: red, the same value |
| D43 (changed) | `test_startup_quiz` | above |

## Registered, and the planned cases

`tests/run_regression.tcl`, every entry inside its list, before `"headless/test_no_untitled_litter"`:
`hcases` 498 -> 501 (`test_arm_need_2239`, `test_hi_descend`, `test_op_param_store_1245`);
`dcases` 466 -> 481 (those three, the ten display suites of cure 1, `test_calc_selector_names`,
`test_ase_core`). `check_lists.tcl`: no entry twice, `stray entries outside the lists: 0`, the
quiz bank complete. **The planned cases move by +18.** The gate's own rule was NOT measured
in the gate's own line in this part: my `t1like.sh` went through `gated_xschem.sh`, which
starts from the tree's root with an absolute script path and a startup folder per run, and
the regression does none of the three. In its line four entries were red and two left a
file (the second reader's F1 and F2). The measure in the gate's line is in `## Part 2,
repair pass` below. The ten display suites are `banner_complete=0` without a display (a
self-skip), which is why they are in `dcases` alone. `skip:` lines these entries print: one in `hcases` (`test_arm_need_2239`), one
in `dcases` (`test_calc_selector_names`).

## What changed that nobody asked for

- A new file that is no suite, `tests/headless/arm_need.tcl`, and a new registered fence,
  `test_arm_need_2239`.
- Every suite cured here prints `OVERALL: ok (<n> checks)` before `RESULT:`, and `OVERALL:
  notok` on a failure; `RESULT: ALL PASS` gained its count where it had none.
- `test_cadence_drag` sets `::autosave_backup 0` (it drags a cell of the tree in memory).
- `test_load_window_routing` no longer runs its ten rows that passed on one sheet without a
  display: the whole suite says it needs one.
- `test_ase_saved_results_1705` can now run in `$TMPDIR/xschem-test-scratch.<pid>` (or the
  same name under `/tmp`) where its own scratch root has a capital: a folder of that run's
  own since the repair pass; it removes it at its end with a delete that takes an empty
  folder only.
- The property form's wrapper prints one line with its counts and the verdict file's path.
- Two notes in `tests/run_regression.tcl`; seven bullets in `doc/claude/TEST_LESSONS.md` (an
  eighth in the repair pass).

## Gaps

- The whole regression: the driver's. The new entries were measured one by one with the
  gate's rule, not inside a whole run, and not on the dev display `:99`.
- Nothing was run beside another run (one process tree at a time): H7 and H2b, and two lanes.
- P-1: the simulators were run by the second reader, not by me.
- PK1's new value (`inherited-answers-itself`) and the new row of `test_wire_vertex_grab` (the default grabs the end) were not driven red; the PK11 `skip:` line has no row.
- The saved-results suite was not run with g12t's binary under capitals (it would have written
  the twin folder again); the twins of rounds 9, 11 and 12 show the defect is older.
- The property form's checks are still in no list.

## Join

- Files of mine that another item of the batch also changes (read from each copy,
  `git diff --name-only` against its base and `git status`): `tests/run_regression.tcl` (all
  nine) and `doc/claude/TEST_LESSONS.md` (g13rp, g13rd). No other file of this part is touched
  by another item.
- **Since the repair pass this part changes ONE proc of the product: `op_annot::opdump_read`
  in `src/op_annot.tcl` (issue 2199; its first line only).** None of the nine other copies
  changes `src/op_annot.tcl`, `tests/headless/test_ase_saved_results_1705.tcl`,
  `tests/headless/test_op_dump_altshow.tcl` or `tests/headless/test_no_untitled_litter.tcl`
  (each copy's work tree against its own base, read on 12 December in the repair pass). An
  item that later touches the dump's road keeps this: the reader reads the path it is given
  where a file is there. Nothing under `src/` is compiled for it.
- **`test_select_at` and `test_wire_vertex_grab` are now in the `guarded` list of
  `test_no_untitled_litter`** (run there as children), beside their entries in `dcases`. A
  join that reorders `guarded` keeps both; an item that registers a display suite which
  edits the untitled sheet adds its name there and takes the autosave off at its head.
- The entries go INSIDE the lists, before `"headless/test_no_untitled_litter"`; after the
  join `check_lists.tcl` must say `stray entries outside the lists: 0` and no entry twice.
- **The drag item (g13rd, not merged yet).** `test_cadence_drag` and `test_wire_vertex_grab`
  as they are now were run on a display with `/home/analog/g13rd/src/xschem` (read only; that
  copy's `git status` the same before and after): `ALL PASS (19 checks)` and `ALL PASS (10
  checks)`. No other suite of this part was run against a copy that is not merged.
- Row D43 was measured with the other nine banks joined: no question of the batch passes 680
  px. A question added after this is held by the row at the regression's own screen.
- `test_arm_need_2239` row T1 fails for a suite that calls `arm_need` and is not in its list:
  an item that makes another suite call it adds the name there.

## Runs of the last state

All with `env -u DISPLAY AUDIT_DISPLAY=private`, `TMPDIR=/home/analog/t13/xb`, through
`ok_to_run.sh`, niced, each under `timeout`. Autosave files in the copy: 0 before and 0 after
every run. Session logs in `/home/analog/t13/xb`: 0 after every run; the folder is empty at
the end (the property form's two verdict files landed there, as built; copied to
`X2/logs/pf_disp.verdict` and `pf_nogui.verdict` and removed by their literal paths).

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_arm_need_2239` (new) | ALL PASS (16), 1 `skip:` | ALL PASS (21) | ALL PASS (21) |
| `test_select_at` | SKIP (no X), 1 `skip:` | ALL PASS (15) | ALL PASS (15) |
| `test_action_log_dispatch` | SKIP, 1 `skip:` | ALL PASS (17) | ALL PASS (17) |
| `test_gesture_end_log` | SKIP, 1 `skip:` | ALL PASS (32) | ALL PASS (32) |
| `test_context_menu_log` | SKIP, 1 `skip:` | ALL PASS (8) | ALL PASS (8) |
| `test_snap_bindkeys` | SKIP, 1 `skip:` | ALL PASS (46) | ALL PASS (46) |
| `test_readonly_action_dispatch` | SKIP, 1 `skip:` | ALL PASS (4) | ALL PASS (4) |
| `test_multi_window` | SKIP, 1 `skip:` | ALL PASS (15) | ALL PASS (15) |
| `test_cadence_drag` | SKIP, 1 `skip:` | ALL PASS (19) | ALL PASS (19) |
| `test_wire_vertex_grab` | SKIP, 1 `skip:` | ALL PASS (10) | ALL PASS (10) |
| `test_load_window_routing` | SKIP, 1 `skip:` | ALL PASS (14) | ALL PASS (14) |
| `test_hi_descend` | ALL PASS (26) | ALL PASS (26) | ALL PASS (26) |
| `test_calc_selector_names` | ALL PASS (139) | ALL PASS (138), 1 `skip:` | ALL PASS (138), 1 `skip:` |
| `test_ase_core` | ALL PASS (697) | ALL PASS (697) | ALL PASS (697) |
| `test_op_param_store_1245` | ALL PASS (165) | ALL PASS (165) | ALL PASS (165) |
| `test_ase_saved_results_1705` | ALL PASS (80) | ALL PASS (93) | ALL PASS (93) |
| `test_ase_run_says_no_netlist_1984` | ALL PASS (2), 1 `skip:` (older) | ALL PASS (18) | ALL PASS (18) |
| `test_startup_quiz` | ALL PASS (707) | ALL PASS (792) | ALL PASS (792) |
| `test_no_untitled_litter` | ALL PASS (26) | ALL PASS (27) | ALL PASS (27) |
| part 1's: `test_rdw_seam_1245` | ALL PASS (49) | ALL PASS (49) | ALL PASS (49) |
| `test_descend_doors_1228` | ALL PASS (31) | ALL PASS (33) | ALL PASS (33) |
| `test_shape_draw_gate` | ALL PASS (422) | ALL PASS (423) | ALL PASS (423) |
| `test_readonly_guard` | ALL PASS (13) | ALL PASS (13) | ALL PASS (13) |
| `test_apply_properties_readonly`, `test_edit_vi_prop_readonly` | PASS | PASS | PASS |

| fence | `--nogui` | display |
|---|---|---|
| `test_issue_stamp` | ALL PASS (102) | ALL PASS (102) |
| `test_audit_classifier` | ALL PASS (75) | ALL PASS (75) |
| `test_suite_watchdog_1403` | ALL PASS (40) | ALL PASS (40) |
| `test_registered_banner_1626` | ALL PASS (10) | ALL PASS (10) |
| `test_home_isolation` | ALL PASS (123), twice | ALL PASS (123), twice |
| `test_regression_concurrency_1476` | ALL PASS (70) | ALL PASS (70) |

- **What the first pass over the fences found red, and its repair.** Row W20h of
  `test_suite_watchdog_1403` (`1 FAILED (39 passed)`): the ten display suites, newly
  registered, reach the event loop and armed no stall bound; each now sources `scratch.tcl`
  below its arm guard, as the row's own sentence asks. Rows RB2 and RB4 of
  `test_registered_banner_1626` (`2 FAILED (8 passed)`): the banner of `test_select_at` was
  spelled so that the fence's static reader could not accept it; it is the plain spelling now.
  Both fences, the ten suites on three arms and by the gate's rule, `test_arm_need_2239` and
  `test_no_untitled_litter` were run again after it: the tables above are those runs.
- `test_action_replay.sh` (a shell suite, on a private display): `RESULT: ALL PASS`, 12 `ok:`.
- The property form's checks through `tests/headless/gated_xschem.sh`: on a display `property
  form checks: 288 PASS, 0 FAIL, 0 error line(s); verdict file:
  /home/analog/t13/xb/sh_pf_test.<pid>.log`, the same PASS lines as part 1's run; without one
  36 PASS, 0 FAIL and one error line (older: it stops at the first row that asks for a font).
  `/tmp/sh_pf_test.log` was not written (11 December 13:57:34 before and after).
- The gate's rule (`t1like.sh`), every new entry on the arm it is registered for:
  `banner_complete=1`, exit 0, not failed.
- `tclsh /home/analog/gbs15/R13/check_lists.tcl /home/analog/g13xb`: `hcases` 501, `dcases` 481,
  the last entry of each `headless/test_no_untitled_litter`, no entry twice, `stray entries
  outside the lists: 0`, the quiz bank complete (510 questions). `tclsh
  tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- Controls, each red as written above; every one changes a suite's text in memory or reads a
  copy in my folder, none writes a file of the tree: `ctl_arm_before`, `ctl_arm_mutant`,
  `ctl_cd_attached`, `ctl_svr_nomove`, `ctl_w7` (three cases), `ctl_nt17_claim`,
  `ctl_quiz_tall`, `ctl_quiz_old768`, `ar_ctl.sh`.
- Not run in this part: `test_t1_display_arm` (nothing it starts was touched), the whole
  regression (the driver's), any two things at once.
- `git status --porcelain`: 27 lines (25 changed files, this receipt among them, and two new, `tests/headless/arm_need.tcl`
  and `tests/headless/test_arm_need_2239.tcl`); none under `src/`. No commit.
- The guard made one start wait 60 s (before the fences, 09:35); no other wait is in my logs.

## Part 2, repair pass

On the second reader's report (`/home/analog/gbs15/driver/verify13_XB1.md`: 2 high, 3
medium, 5 low) and the order `/home/analog/gbs15/R13/rulings13_XB_r.md`. Clock (`date`):
start 10:26:58, end 10:51:31 on 12 December; the limit was 60 minutes. In the copy
`/home/analog/g13xb`, not committed. ONE proc of the product is changed (point 3); nothing
is compiled.

**The gate's own line, this time.** `X2/g1like.sh` and `X2/g1seq.sh` are the reader's
`t1like.sh` and `t1seq.sh` with my folders: the case is started from `tests/` with a
relative script path, `env PWD=<startup folder>`, `--pipe -q --logdir <my folder>`
(without a display: `--nogui --pipe -q`), on a private display, under `timeout`, and the
output is scored with `tests/banner_rule.tcl`.

1. **Four suites find their files from their own place** (F1). `test_gesture_end_log`
   (`ge_repo`), `test_context_menu_log` (the fixture's source), `test_cadence_drag`
   (`cd_repo`) and `test_snap_bindkeys` (`sb_repo`: four loads of the example, two of a
   symbol, the rc file) named files of the tree from the working folder. Seen red first
   in the gate's line (`X2/gate/logs_before/`): the first three `banner_complete=0
   banner_died=1 case_failed=1`, the fourth `banner_complete=0 banner_died=0
   case_failed=1`. The header words "MUST run from the repo ROOT" are gone where they
   stood. I read all eighteen entries for the same shape: no other has it
   (`test_op_param_store_1245` and `test_ase_core` use `[pwd]` for a folder of their own
   making, not for a file of the tree).
   **The eighteen in the gate's line, last state (`X2/gate/y_18.txt`, run after the last change): every one `exit=0
   banner_complete=1 banner_died=0 case_failed=0`, startup folder empty.** Without a
   display: `test_arm_need_2239` 16 checks (one `skip:`), `test_hi_descend` 26,
   `test_op_param_store_1245` 165. On a display: `test_arm_need_2239` 21,
   `test_hi_descend` 26, `test_op_param_store_1245` 165, `test_select_at` 15,
   `test_action_log_dispatch` 17, `test_gesture_end_log` 32, `test_context_menu_log` 8,
   `test_snap_bindkeys` 46, `test_readonly_action_dispatch` 4, `test_multi_window` 15,
   `test_cadence_drag` 19, `test_wire_vertex_grab` 10, `test_load_window_routing` 14,
   `test_calc_selector_names` 138 (one `skip:`), `test_ase_core` 697.
2. **Two suites take the autosave off and are guarded** (F2). `test_select_at` and
   `test_wire_vertex_grab` edit the untitled sheet; each left `untitled~.sch` in the
   startup folder (seen first: `startupfiles=1` for each, `X2/gate/logs_before/`). Each
   sets `::autosave_backup 0` at its head and is in the `guarded` list of
   `test_no_untitled_litter` (run there as a child: rows N11 and N12 on a display,
   `child said: RESULT: ALL PASS`; row S1 reads the guard in their text).
   **In sequence, last state (`X2/gate/seq_c.txt`; `seq_b.txt` before the litter check's
   own change, the same): the fifteen display entries in list order in ONE startup
   folder, then `test_no_untitled_litter` (`ALL PASS (30 checks)`): sixteen `exit=0`, every
   one `ALL PASS`; row G1 `ok` (`holds: {}`); the startup folder holds nothing at the
   end.** No other new entry
   leaves a file there.
   Without a display a child of that suite that needs one ends at its own skip and edits
   nothing. The loop of the N rows passed on that (older: N6, N8 and N9 did so already);
   with two more such rows I made it say `skip: N<i> <suite> -- the child skipped itself`,
   as row F4 of the same suite does. NOT RULED, eight lines, see "What changed that
   nobody asked for". In the gate's line without a display the suite is `banner_complete=1`,
   21 checks, 9 `skip:` lines (N6, N8, N9, N11, N12 among them).
3. **Issue 2199, the one change of the product** (F3, F9). `op_annot::opdump_read`
   (`src/op_annot.tcl`) reads the path it is given where a file is there, and only where
   none is the lowercased spelling, as before: one line in place of the unconditional
   `string tolower`, with its note. `op_annot::opdump_path`, `opdump_find`, `opdump_merge`
   and `ase::op_dump_reachable_dir` are as they were.
   Rows, groups SVR14 and SVR51 of `test_ase_saved_results_1705` (both arms): the fixture plants a
   dump the reader can read (`opdump_body`: two devices, three numbers) in place of one
   line of text; `svr_merge_counts` answers what the merge READ, and an error, a stale
   answer or a raw that does not load is a red. (a) the saved result named `TT_27C`:
   `{2 3 1e-05}`; (b) the small name under the library folder `L`: the same; (c) the raw
   of `TT_27C` loaded and published with `xschem update_op`, no merge by hand
   (`svr_autofill_id`): the second device's number; (d) a saved result whose whole path is
   lower case: as before; (e) group SVR51, Annotate itself: `TT_27C` made the session's
   picked result (`ase::result_sel_note`, what Results > `Select...` records), then
   Annotate's loader (`ase::ui::annot_ensure_loaded`) with nothing of the annotate half
   stood in (only the staleness question is answered for it): the saved raw is attached,
   the node voltage and the device numbers of the dump are in the database. The first
   device's number is compared with the figure read from the dump file, since rows before
   it save over that folder. The old row's last term (`error ne {} || not stale`) is gone.
   **Red first:** rows (a) and (b) with the product as it stood: `2 FAILED (81 passed)`,
   each `MERGE ERROR: op_annot: no operating-point dump at '<the lowercased path>'`
   (`X2/logs/red2199_nogui_...`); with row (c) added and the product's line put back as it
   was for one run: `3 FAILED (81 passed)`, (c) `-> {} (exp {3e-05})`
   (`red2199b_nogui_...`); with row (e) added, on a display: `4 FAILED (94 passed)`, (e)
   `-> {{} 1 0 {} 1}`: the raw attached, the node voltage there, the device numbers blank,
   which is what the designer saw (`red2199c_disp_...`); (d) green in all three. With the
   change: `ALL PASS`. After each control the product's file was put back from a copy and
   its one changed line counted.
   The issue file is `doc/claude/issues/2199-a-saved-result-under-a-folder-with-a-capital-letter-showed-no-device-numbers-on-annotate.md`
   (`claim=fixed`, `tree=503fe897f`, `open=1`), written from the designer's side. Number
   2199 is one of the numbers held for this batch in `NUMBERING.md` and had no file in the
   copy. No tip-of-the-day question: nothing the designer does is new.
   **The display row, as far as it was cheap:** row (e) calls what the two menu entries
   call and runs on both arms; it does not click them in an ASE-L window and does not read
   the numbers off a sheet (the suite opens no ASE-L window on a schematic). Issue 2199,
   Open 1.
4. **Open 1 of issue 2239 says what was measured** (F4): both simulators fold the
   redirect's path, the product does not ask for the dump in a folder with a capital
   (`ase::op_dump_reachable_dir` answers 0, the per-device shape, `ase::sim_why` names the
   cure; row X5 of `test_op_dump_altshow`), a designer loses speed and not the operating
   point. The Limits line names the row that holds it. P-1 above is rewritten. The
   simulators were run by the second reader, not by me.
5. **The third row of `test_cadence_drag`** (F5): `plain drag carries attached wires` uses
   `wires_left_behind` (what the wires cover has changed). Red when the drag is detached:
   Phase 3's drag given the Ctrl key in memory (`probes/ctl_cd_plain_ctrl.tcl`): `FAIL:
   plain drag carries attached wires ...`, `1 FAILED (18 passed)`, that row alone.
6. **Sentences made true** (F6, F7, F8). The gate's-rule sentence under "Registered" says
   that part 2 did not measure it in the gate's line. `TEST_LESSONS.md`: seven bullets in
   part 2, one more now (the gate's start: the working folder, the lane's one startup
   folder, the autosave), and the `arm_need` bullet points at it. The tallest question's
   name and height are out of issue 2217 and out of this receipt's table: the row prints
   them. Under a tree path with a capital the saved-results suite takes a folder of its
   own run, `xschem-test-scratch.<pid>`, under `$TMPDIR`, else under `/tmp`; issue 2239's
   Limits say so.
7. **Open 2 of issue 2239 is as it was** (F10; not built). One line in Open 3: the pair was
   tried three times on purpose by the second reader, green; nothing is changed for it.

**Runs of the last state** (all behind `ok_to_run.sh`, niced, `env -u DISPLAY
AUDIT_DISPLAY=private`, `TMPDIR=/home/analog/t13/xb`; autosave files in the copy 0 before
and 0 after every run; no session log left in `/home/analog/t13/xb`):

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_ase_saved_results_1705` | ALL PASS (85) | ALL PASS (98) | ALL PASS (98) |
| `test_op_dump_altshow` | ALL PASS (71) | ALL PASS (71) | ALL PASS (71) |
| `test_arm_need_2239` | | ALL PASS (21) | |
| `test_cadence_drag` | | ALL PASS (19) | |
| `test_gesture_end_log` | | ALL PASS (32) | |
| `test_context_menu_log` | | ALL PASS (8) | |
| `test_snap_bindkeys` | | ALL PASS (46) | |
| `test_select_at` | | ALL PASS (15) | |
| `test_wire_vertex_grab` | | ALL PASS (10) | |
| `test_no_untitled_litter` | ALL PASS (28), 2 `skip:` | ALL PASS (29), 1 `skip:` | |

The six fences, `--nogui`: `test_issue_stamp` ALL PASS (102), `test_audit_classifier` ALL PASS (75), `test_suite_watchdog_1403` ALL PASS (40), `test_registered_banner_1626` ALL PASS (10), `test_home_isolation` ALL PASS (123), `test_regression_concurrency_1476` ALL PASS (70); each run again after the last change to a suite.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. `check_lists.tcl`: `hcases` 501, `dcases` 481, no entry twice, `stray entries outside the lists: 0`, quiz complete, 510 questions.
**The planned cases still move by +18** (no entry of `hcases` or `dcases` was added or
taken away in this pass).

**What I did not foresee.**
- That "the gate's own start" is not a launcher's start. My `t1like.sh` of part 2 went
  through `gated_xschem.sh`, which goes to the tree's root, makes the script's path
  absolute and gives each run a startup folder; the regression does none of the three. So
  I registered four suites that die in the gate's line and two that redden its last case,
  and wrote that the rule held.
- That the sibling of two rows I cured counted the same way. I cured the two that were
  red and did not read the green one beside them.
- That a limit I handed up as the product's was read from two procs and not from a run:
  the product answers it one layer above, and a registered row says so.
- That a row of a suite I had open (SVR14) passed on an error. I changed that suite's
  scratch root and did not read what its rows assert.
- In this pass: that the fixture's dump was one line of text no reader reads, so the rows
  of point 3 needed the fixture changed first; and that the two guarded suites run as
  children end at their own skip without a display (the note under point 2).

**What changed that nobody asked for (this pass).**
- `test_no_untitled_litter`, the loop of the N rows: a child that ended at its own skip and
  left nothing is one `skip:` line and no longer a pass. It reaches three older rows (N6
  `test_statusmsg_hold_0248`, N8 `test_traversal_flag_leak`, N9 `test_annot_show_menu`)
  beside the two new ones, without a display only; a file left is red as before. No row's
  verdict changes; in the regression's headless lane this case prints five `skip:` lines
  more and counts five checks fewer. Eight lines; taken out, N11 and N12 pass without a
  display on a child that edited nothing, as their three siblings did.
- The saved-results suite's fixture dump is a real-shaped dump (`opdump_body`) and no longer
  one line of text; row (c) and row (e) of point 3 are more than the order names.
- The header lines "Run from the repo ROOT:" of `test_hi_descend`,
  `test_op_param_store_1245`, `test_load_window_routing`, `test_calc_selector_names` and
  `test_ase_core` stay: each introduces an example line with relative paths, and those
  suites pass in the gate's line.

**Gaps (this pass).**
- No display row in the ASE-L window for issue 2199 (point 3).
- The `/tmp` arm of the saved-results suite's move (a capital in the tree's path and no
  `TMPDIR` that can be used) was not run: every run of mine carries
  `TMPDIR=/home/analog/t13/xb`. The two arms differ in the folder's parent only. The `$TMPDIR` arm was run in the
  gate's line with `XSCHEM_TEST_SCRATCH=/home/analog/gbs15/R13/X2/capscratch` (a path with
  capitals, my own folder): `note: scratch-moved ... it runs in
  /home/analog/t13/xb/xschem-test-scratch.<pid>`, `ALL PASS (85 checks)`, that folder gone
  at the end, `capscratch` empty, and **no lowercased twin**: `/home/analog/gbs15/r13` did
  not exist before the run nor after it (looked at before and after every run of this
  pass that could plant one).
- The whole regression, two lanes, and the dev display `:99`: the driver's.
- Not run again in this pass: the suites of part 2 that this pass did not touch
  (`test_startup_quiz`, `test_ase_run_says_no_netlist_1984`, `test_action_replay.sh`, the
  property form's checks), other than inside the eighteen.

## The driver's own closing read and check of part 2 (after the repair pass), 11:32 on 12 December

This part had no closing reader: the driver read the repair pass itself. Read: the one product line
(`op_annot::opdump_read`: the path it is given where a file is there, else the lowercased one) and the list
of files the pass changed. Run by the driver in this copy, one start at a time, on the `--nogui` arm, a
private display and `--logdir`, with a temp folder of its own: `test_ase_saved_results_1705`,
`test_op_dump_altshow`, `test_arm_need_2239`, `test_no_untitled_litter`, `test_cadence_drag`,
`test_wire_vertex_grab`, `test_select_at`, `test_startup_quiz` and six fences (`test_issue_stamp`,
`test_audit_classifier`, `test_suite_watchdog_1403`, `test_registered_banner_1626`, `test_home_isolation`,
`test_regression_concurrency_1476`). Every run said PASS, but the three display suites on the `--nogui`
arm, which said SKIP there, as the part built them to. The stamp check said ok; the lists hold no stray
entry. No session log was written outside the temp folder, no autosave file was left in the copy, and no
lowercased twin of the round's folder appeared.
The whole regression's own start (from `tests/`, a relative script path, one startup folder for the lane) is
given by the driver in the MERGE copy after the pick, with the second reader's two scripts; the record of
that is in the round's log, not here.
Not run by the driver: the whole regression (once, in the merge copy, before the landing).
