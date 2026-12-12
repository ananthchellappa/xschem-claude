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
