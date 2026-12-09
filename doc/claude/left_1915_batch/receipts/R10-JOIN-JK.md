# R10 join J_KW: the campaign's table (item K) and its window (item W); item R's busy arms

Join of the tenth round of the batch `doc/claude/left_1915_batch/`. Copy `/home/analog/g10z7`, a linked
worktree at `b2eb5a659` (the merge copy's head: all twenty items and four joins). Picks read: K `804b5bb23`
(issues 2055 to 2058), W `b2eb5a659` (issues 2087 to 2090), R `bbd9c628c` (issue 2068 at this place). Probes,
logs and the mutation wrapper are in `/home/analog/gbs15/R10/JK/` (`run.sh`, `probe.sh`, `mut.tcl`, `logs/`).

## What met

- **K's table in W's windows.** K holds a value under a measurement's name only when the name means what it
  meant when the point ran (`ase::campaign_index_row`, `ase::campaign_point_def_how`), and says one sentence
  per press (`ase::campaign_changed_line`, echoed by `ase::campaign_rerun`). W paints the Campaign Results of
  EVERY session window on the run directory (`ase::ui::campres_others_repaint`, at `Re-run Point` when the
  point starts and when it has ended, at `Run Campaign` when it has ended) and builds the table into a window
  that had none (`ase::ui::campres_refresh` with `ase::ui::campaign_results <key> 1`).
- **K's words of a point that did not start in W's cards and in W's coming-down road.** K shortened the reason
  (`the point's folder <folder> cannot be written: make it writable`, `ase:` once in the Command window's
  line). W's cards Look W2 step 8 and Look W4 steps 7 and 9 quote that line; W's suite of issue 2090 drives
  the coming down of the way-home words with a stand-in that RAISES, never with the product's own point that
  did not start.
- **A point that did not start and W's raise.** `ase::ui::campres_rerun` ends a point that ran with
  `ase::ui::campres_above_form` (issue 2087); the block of a point that did not start returns before it with
  issue 2018's `ase::ui::campres_reason_front`.
- **R's busy arms** in `ase::ui::camp_run` and `ase::ui::campres_rerun` (`catch {ase::ui::ciw_front}`, then the
  return) stand in front of everything of W and of K.
- **`Recreate`** (`ase::ui::do_netlist_recreate`, issue 2089) beside a campaign table that holds K's `-` cells.

## What was wrong together, and the change

**Nothing in the product.** The merged procs were read whole (`ase::campaign_rerun`, `ase::campaign_step`,
`ase::campaign_index_row`, `ase::campaign_rerun_dash`, `ase::campaign_rerun_undash`,
`ase::campaign_index_rows_was`, `ase::campaign_point_def_how`, `ase::campaign_point_def_table`,
`ase::campaign_changed_line`; `ase::ui::campres_rerun`, `ase::ui::camp_run`, `ase::ui::campres_refresh`,
`ase::ui::campaign_results`, `ase::ui::campres_others_repaint`, `ase::ui::campres_above_form`,
`ase::ui::campres_rows`, `ase::ui::campres_run_line`, `ase::ui::camp_nostart_line`,
`ase::ui::do_netlist_recreate`) and every road of the join's section was driven: the two items are right
together as merged. No file under `src/` is changed by this commit. No window writes the table's file or reads
a point's measurement file: every table on screen is `ase::campaign_index_read` of the one file, so a second
window cannot show a figure the file does not hold. K's sentence is said inside `ase::campaign_rerun`, once,
whatever the number of windows painted afterwards.

What the join changes:

- **Eight rows that pin the two items together** (below), each seen red under a change of the product made in
  memory (`mut.tcl`: `info body`, `string map`, `proc`; nothing of the tree is written).
- **Cards.** `R10-W-fix.md`: steps 8 of Look W2 and 7 and 9 of Look W4 were read word for word against what
  the merged code prints. Nothing they said was untrue (they quoted only the words both wordings share); they
  now quote the whole sentence, and item 4 of "What the driver must decide" there is marked done.
  `R10-K-fix.md`: Look K1 step 6 and the cards' preamble said that after a `Re-run Point` that ran the Campaign
  form lies over a part of Campaign Results; with issue 2087 merged that is no longer so (rows W2087-A1,
  W2087-A9), and the two places say it.
- **Issue files**: 2056 ("What it does now": every session window shows it; Tests), 2087 (Limits: a point that
  did not start), 2088, 2089, 2090 (Tests: the join's rows).

## Rows, and how each was seen red

All eight passed on the unchanged merged product at their first run: they pin what is right. "Red under" names
the change of `mut.tcl` and what the row then read.

| row | suite | what it holds | red under |
|---|---|---|---|
| D2 | `test_ase_campaign_meas_meaning_2056` | two session windows on one run directory, both tables shown; `vavg` made a maximum in the first, `Re-run Point` there: while the simulator runs BOTH tables read `-` in the row not run again; afterwards both are the file's (`7` / `-`); the sentence once | `others_norepaint` (the repaint of the other windows off: the second window kept `5`); `hold_off` (K's judgement off: `5` in every table); `say_per_window` (the sentence said at every repaint: more than once) |
| D3 | the same | the second window's Campaign Results showed no table before `Run Campaign` of the first window's form and was built in place; then as D2: the built-in-place table reads the file's rows, the same X window, the sentence once | `others_norepaint`, `hold_off`, `say_per_window`, `inplace_off` (no build in place: no table) |
| D4 | the same | the second window's Campaign Results minimized, `vavg` given a third meaning, the SECOND row run again: the minimized table loses the first row's `7`, reads `-` there, stays minimized; the sentence once | `hold_off`, `say_per_window`; `others_norepaint` and `inplace_off` (the window never got its table: `NO-TABLE`) |
| W2087-A9 | `test_ase_campres_above_form_after_point_2087` | a point that did NOT start, the form above at the press: no simulator started, `{done -1}`; Campaign Results above the form afterwards and nothing over the line; `ase::ui::campres_above_form` not entered; the line is `ase: point shard-0001 of the campaign did not start: the point's folder <folder> cannot be written: make it writable`; the Command window got the point's own line and that sentence, each once and with `ase:` once; `Status: Error` on red; the pressed row `shard-0001 1k -1 -`, the other row's line byte for byte | `nostart_noraise` (issue 2018's raise out of the block: the form stayed above, `.camp` over the line); `ase_twice` (`ase::campaign_reason_bare` off: `did not start: ase: the point's folder`); `above_form_at_nostart` (issue 2087's raise put in front of the block: entered once) |
| W2087-A10 | the same | both points ran with a measurement that was an average and is a maximum now; the Command window on screen under the form and Campaign Results; `Re-run Point` to its end: the Command window is told once that the other point's cells read `-`; Campaign Results is above the form afterwards, the Command window is not above it, nothing lies over the line | `k_sentence_raises` (the sentence made to raise the Command window: issue 2087's raise then finds a window above Campaign Results and leaves it, the form stays over the line); `k_sentence_off` (nothing told) |
| W2088-P12 | `test_ase_campres_other_window_after_campaign_2088` | a run of the session under way: `Run Campaign` answers `busy`, `Re-run Point` answers `{}`; `ase::ui::ciw_front` entered once at each; none of `campres_others_repaint`, `campres_above_form`, `campres_refresh`, `campres_follow` and none of `ase::campaign_run`, `campaign_rerun`, `campaign_rerun_dash`, `campaign_index_write`, `campaign_point_defs_write`, `campaign_step` entered; the table's file byte for byte, the second window's rows and line as they were | `r_line_back` (R's line undone in `campres_rerun`: the raise entered once, not twice); `w_before_busy` (a repaint in front of R's arm in `camp_run`: W's count 2); `busy_falls_through` (the arm without its return: the point ran, the file changed) |
| W2089-N7 | `test_ase_recreate_names_the_bench_2089` | the table holds `-` under `vavg` in both rows (`5` each before the definition changed), Campaign Results open; `Recreate` from inside the block: the short form in front of the reason; the file byte for byte, none of its writers entered, the window's rows as they were and the file's | `recreate_no_home` (no way-home words: the reason alone); `recreate_writes_table` (the door writes the table: bytes and the writers' count) |
| W2090-D14 | `test_ase_way_home_words_come_down_2090` | the PRODUCT's own point that did not start, pressed from inside the block: the line is the way-home words and then K's sentence word for word; after the way down the sentence alone (Look W4 steps 7 and 9) | `pre_k_words` (`ase::rundir_write_why` without its point arm: `the run directory …, or set another in …`); `nostart_no_home` (the words not put in front in the block of a point that did not start). Under both, every other row of the suite stays green: no other row of it reads the product's sentence |

(D2, D3, D4, W2087-A9, W2087-A10, W2088-P12, W2089-N7, W2090-D14. The logs of the changes are
`/home/analog/gbs15/R10/JK/logs/m1_*.log` to `m5_*.log`; each prints `MUT-APPLIED <name> <proc>` first.)

## The roads driven (facts)

- **Window 2's column** (D2): before `{… 5} {… 5}` in both windows; while the simulator is held
  `{shard-0001 1 - - -} {shard-0002 2 0 shard-0002/bench_ase.raw -}` in both; after
  `{shard-0001 1 0 shard-0001/bench_ase.raw 7} {shard-0002 2 0 shard-0002/bench_ase.raw -}` in both and in the
  file. The Command window: the one line `ase: 1 other point of the campaign ran before a measurement's
  definition changed, so its cells under that measurement read - in the table: press Re-run Point on that row,
  or Run Campaign`. The line above BOTH tables reads `The run written …: 2 of 2 points ran, 0 failed.` and
  says nothing of the `-` cells (printed by the row as a `note:`; see the open card).
- **A point that did not start** (A9): what issue 2087 says is "The press that ran no point (issue 2018) is as
  it was: there Campaign Results comes in front by a plain raise whenever the form is above it"; what happens
  is that. The table's file IS written by such a press: the pressed row becomes `shard-0001 1k -1 -` (the row
  of a point that did not start, issues 1939 and 1968, and issue 2056's own text), the other rows' lines are
  byte for byte what they were. So "the table's file as it was" is true of every row but the pressed one.
  The Command window holds TWO lines for the one point: core's `ase: campaign shard-0001 did not start: …`
  and the window's sentence `ase: point shard-0001 of the campaign did not start: …` (issue 1968's second
  pass says the window's sentence there too); each has `ase:` once.
- **After such a press the other rows keep their figures** when the table has today's columns, also under a
  name whose definition changed since (K's row M14, ruled in K's second repair pass: nothing ran, nothing is
  judged anew, nothing is said). Every window shows the same, since every window shows the file. The hold
  reaches those rows at the next press that starts a point.
- **R's arms** (P12): the run under way is the product's own record (`ase::run_lock_set` with a stand-in for
  the simulator's pipe); issue 2068's suite measures the real run.
- **Both branches of a point that did not start say the same sentence**: an empty read-only folder (the
  netlist cannot be written there: `ase::campaign_step`'s first arm; D14, W2088-P1) and a read-only folder
  that holds the point's files (`ase::run_deck`'s refusal: A9).

## What ran

One process tree at a time, `nice -n 15 ionice -c 3`, `env -u DISPLAY AUDIT_DISPLAY=private`, the load read
before every start (`run.sh`, `probe.sh`). ONE serial `make` (rc 0).

- **Before any change** (`logs/base.txt`): the sixteen suites of K, W and R on the arms they are registered
  for, 26 runs, all PASS.
- **After** (`logs/final.txt`; the suite of issue 2087 once more after its second row, `logs/final2.txt`), all
  PASS. Display arm, 1920x1080, openbox: 2056 (32 checks), 2088 (14), 2087 (12), 2089 (9), 2090 (16), 2058 (6),
  2018 (15), 1985 (31), 2068 (13), 2069 (14), 1983 (20), 2055 (12), 2057 (10), 2016 (12), 1968 (30), 2070 (9),
  `test_startup_quiz` (658). No-display arm: 2056 (28; rows D1 to D4 print `skip:`), 2058 (6), 1985 (13),
  2068 (2), 2069 (1), 2055 (10), 2057 (8), 2016 (8), 1968 (15), 2070 (5), `test_startup_quiz` (573),
  `test_issue_stamp` (102), `test_home_isolation` (123).
- **`AUDIT_SCREEN=1366x768x24`**, display arm (`logs/small.txt`), all PASS: 2087 (10 checks: rows W2087-A7 and
  W2087-A8 print `skip:` there, the screen being too small to put the two windows apart, as in item W's own
  runs), 2088 (14), 2056 (32), 2089 (9), 2090 (16).
- Waited on the load: 120 s, once (`waited.txt`).
- `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10z7`: `quiz: complete=1 questions=376`,
  `hcases` 391 and `dcases` 347 entries, no duplicate. `tclsh tests/headless/issue_stamp.tcl`:
  `ISSUE-STAMP: ok (0 problems)`.
- The quiz: K's topic `Campaign table` (two questions and one corrected) and W's four questions read against
  the merged behaviour: all still true; `test_startup_quiz` on both arms says so of their proof lines. The
  join adds no question (it adds no behaviour).

## What I did not reach

- No run with a real simulator: every row uses the suites' stand-ins (the brief allowed it). The cards'
  roads on the bandgap bench were not driven again; their sentences were read against the suites' prints.
- With the notices' style set to `popup` (`::notify_style`) every notice raises the notices' box, K's
  sentence included, and issue 2087's raise then finds a window above Campaign Results and leaves it (what
  row W2087-A10 reads under `k_sentence_raises`). Read in `xschem::notify`, not driven; older than both items
  (every line a point says does the same) and not the default.
- Read, not driven: after a `Re-run Point` that RAISED (a read-only netlist file in a folder that can be
  written) the pressing window's table is not painted again while the other windows' are
  (`ase::ui::campres_rerun`, the arm `if {$rrc}`). The file is put back as it stood, so the two agree, except
  when the pressed row's results file is gone by then (`ase::campaign_rerun_undash` then leaves the `-`): the
  pressing window keeps the row of before until its next repaint. Issue 1985's, older than K and W.
- `AUDIT_SCREEN=1366x768x24` was run for the suites of 2087 and 2088 (asked) and for the three other suites
  that got a row; K's other suites only at 1920x1080.

## Confirm cards

None: nothing was built.

## Open cards

### Open JK-1 (K's `Open K-P1`, carried; NOT built): the sentence about `-` cells on the line above the table, in every window

Measured (row D2's `note:` lines): after the press the line above the table reads `The run written …: 2 of 2
points ran, 0 failed.` in the pressing window AND in the second window; the cells under `vavg` read `-` in both;
the one sentence is in the Command window. With issue 2088 a second window's table now changes under the
user's eyes with nothing said near it.

What is new at the join: K's receipt proposes that the window count the cells itself
(`ase::campaign_point_defs`, `ase::campaign_point_def_how`). A count made per window is judged against THAT
window's own measurements, and those need not be the writer's (D2: the second session's `vavg` is still an
average; the table was written under a maximum). The line would then say nothing over cells that read `-`, or
speak of a change the window's own session never made.

Options: (a) leave it in the Command window (today); (b) the writer's press keeps its count with the table (a
`#` line of `index.tsv`, as the stopped points are kept), and every window's line reads it behind the table's
own line, never in front of a reason (`ase::ui::campres_home_front` and `ase::ui::home_words_down` compare the
label with `<words> <reason>`); (c) each window counts by its own measurements. Recommendation: (b), in a later
round; not (c).
