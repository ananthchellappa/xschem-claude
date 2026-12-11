# R12-JOIN-JA: the ASE-L window (the join J_ASE)

Join of items H (issues 2179 to 2182), J (2183 to 2186), K (2188), G (2177, 2178), N2 (2162:
its hunks in `src/ase_window.tcl`) and E (2174: its one hold line) of the twelfth round, in
the copy `/home/analog/g12ja` (a linked worktree at `0b1ed5f6a`, the merge copy's commit after
item K's pick; the binary as the driver built it, no C changed, not rebuilt). Started
13:11:36 on 11 December 2026 (from `date`); 100 minutes given. Scratch:
`/home/analog/gbs15/R12/JA/` (probes `p1.tcl` to `p5.tcl` with their `.out`; the runs before
in `base/`, after in `after/`; the three sabotage copies and their logs in `sab/`).

**Nothing of the product is changed.** The join found no place where the lines of two items
run in the wrong order or one item's sentence swallows another's. It commits one new suite
(29 checks, a display), its registration, and one Limits entry in each of seven issues. One
older fault was measured beside the meeting place and is NOT built: it is open card O1, and
the rule it falls under is one the user kept (issue 2139's open ruling; COMMON point 76).

## What met, and what was found

**Before any change** every suite the picks of H, J, K, G and N2 added or changed, E's
`test_refusal_line_comes_down_2174`, and `test_ase_core`, `test_ase_saved_results_1705`,
`test_reload_selected_gone_2139` were run once on `--nogui`, the display and `--logdir`
(`base/verdicts.txt`, 13:12 to 13:19). Every non-PASS is one of the older reds named at the
head of JOINS.md, none is the join's or the merge's: `test_ase_core` with `--logdir` (rows
NT17, NT18), `test_rdw_window_1245` on the display (row HT5) and with `--logdir` (rows K7, K8,
HT5); `test_calc_pick` and `test_rdw_keys_1245` skip themselves with `--nogui` (they need a
display).

1. **After a run, what the title and the status bar name (K with H, J, G): nothing to
   change; one older fault beside it, not built (O1).** Driven by the window's own buttons
   behind a stand-in simulator (`p2.tcl`, then rows `JA-T`): a saved result `keepres` selected
   (its Measurements row reads 5, the last run's 6, a new run's 7), its folder standing or
   moved away, the design window on the bench or one level down, K's hunk in or out (a
   scratch copy of `ase::result_view_reset` in memory, the condition `|| $painted ne {}`
   taken out).

   | door | folder | merged code: title / status bar name it, Measurements row | K's hunk out |
   |---|---|---|---|
   | Simulation > `Netlist and Run` | standing | no / no, 7, `results: last run` once | the same |
   | Simulation > `Netlist and Run` | moved | no / no, 7, said once | title YES / no, 7, nothing said |
   | `Run Campaign` | standing | no / no, 6 (the last run), said once | the same |
   | `Run Campaign` | moved | no / no, 6, said once | no / no, **5 (the saved result's)**, nothing said |
   | `Re-run Point` | standing | YES / YES, 5: the selection stays | the same |
   | `Re-run Point` | moved | title YES / status bar NO, 5, nothing said | the same |

   So K's hunk reaches a campaign too (`ase::ui::camp_run` calls `ase::result_view_reset`
   when its launch is committed), and there it cures what K's readers did not drive: the
   Measurements rows went on reading the saved result's figure under bars that named none.
   `Re-run Point` (`ase::ui::campres_rerun`) never called `ase::result_view_reset`, before
   the round or after: a point run again leaves the selection, which is right while the
   folder stands. With the folder moved away its `ase::ui::set_status` repaints the status
   bar's `State:` from the disk (the name goes) and nothing repaints the title or the
   Measurements rows: the two bars disagree until the next door that repaints. That is older,
   it is not in a line the round changed, and what the title follows is the user's ruling:
   open card O1.
   **G's trip** (the same six scenes with the design window one level down; the run key by
   `ase::ui::run_for_current`, the two campaign buttons as they are): the editor is home on
   `jblk.sch` each time and the bars and the row read what they read from the bench.
   **Where two sentences can stand at once:** K's line (the Command window) and the mark that
   takes the name off both bars do not touch the line over the status bar; a refusal's line
   and its `Status: Error` stay (row `JA-S3`), and the next run takes both down.
   **After a run that FAILS** (K's open card, issue 2188 Open 6, not built and not mine): the
   merged code takes the view back at the launch, so after the failed run neither bar names
   the saved result, with the folder standing and moved alike; the status reads Error and
   `results: last run` was said once (row `JA-T6`, as it stands).
   **The note newer than my prompt** says the four plot doors call `ase::result_view_reset`
   once the viewer has read something else. In this copy at `0b1ed5f6a` they do not: they
   call `ase::ui::sel_away_say`, which sets the mark (`ase::ui::viewaway_note`) and leaves
   the selection; `ase::result_view_reset` is called by `ase::ui::run_started`,
   `ase::ui::run_finished`, `ase::ui::camp_run` and the Delete of `src/ase.tcl` alone.
2. **The sentences over the status bar (J, K, H, E): nothing to change.** Pairs driven in one
   session (`p3.tcl`, rows `JA-S1` to `JA-S4`):
   - H then J: the table made read-only while a point runs again (issue 2182's sentence at
     the real button), then Choose Analyses' `OK` out of date: J's sentence stands in H's
     place, each said once in the Command window; the opening J's sentence asks for takes it
     down and H's is up again (its cause stands); the file made writable and the point run
     again takes it down with the run.
   - J then H (the refusal before the run, the file read-only at the press): H's stands in
     J's place; `ase::ui::chana_stale_lift` answers 0 and the opening leaves H's; after the
     run that ends H's, J's does not come back.
   - J with K: above.
   - E with J and the older refusal of Session > `Load State`, during a REAL point run again:
     the way down pressed on the bench is refused and its line is held on the sheet's status
     line; J's sentence is said once under `Status: Running`; Load State asked then is
     refused with its own sentence, which stands over J's; at the point's end the sheet's
     line is no longer the refusal, the bar reads Ready with no line.
3. **Choose Analyses and Load State with a campaign's table up (J with H): nothing to
   change.** With Campaign Results up and a point being run again, `OK` of a form that is
   out of date closes it, writes nothing (the bench's analyses are the script's, the table's
   file is byte for byte what it was at that moment), says its one sentence, and Running
   stays; the point's end writes the point's own row (rows `JA-C1`). A Load State that goes
   well with both forms up closes the form that held a change with the sentence; the table's
   file is not written and Campaign Results stays up (row `JA-C2`).
4. **`src/ase_window.tcl` (N2 with H, J, K): nothing to change.** N2's code change there is
   one getter in `ase::ui::pd_click`; `ase::ui::sod_click` and `ase::ui::sod_prompt_now` hold
   comments only. An Outputs pick started from the session window, a real click with the
   arrow four units off the bench's wire (the sheet zoomed in), the crosshair on (`draw_crosshair` and
   `use_cursor_for_selection`) and off: the snap point is on the wire and the net there
   becomes one Outputs row (`v(net1)`), which the Outputs pane lists once the pick has
   ended; the Measurements form keeps its row (row `JA-P1`).

## What was changed, by proc and function name

- No proc and no function of `src/`.
- `tests/headless/test_ase_join_run_bars_forms_2188.tcl`: new, on
  `campaign_point_fixture_2016.tcl` and `meas_file_fixture_2179.tcl`; the bench gains a block
  (`glib/jblk`) so a sheet one level down exists. Registered in `dcases` alone
  (`tests/run_regression.tcl`, in front of `headless/test_no_untitled_litter`, with a comment
  under the list): every row needs the session window; with `--nogui` it prints a `skip:`
  line and `RESULT: SKIP (no X ...)`.
- Limits of issues 2188, 2185, 2182, 2181, 2177, 2174, 2162: one entry each, naming the row
  that holds it. No stamp line is touched (no Open item is added to an issue).

## The rows, and how each was seen red

| rows | what they hold | how seen red |
|---|---|---|
| `JA-T1` (four) | a plain run and a campaign take the view back, the folder standing and moved | the two `moved` scenes read the other way over the scratch copy without K's question: `p2.out` (`K=0`), and the suite's own control rows `JA-T5` at every run |
| `JA-T2` (four), `JA-T3` and `JA-T4` from the sheet | the same from one level down, home on that sheet | `sab/sabC.tcl` (`ase::hier_redescend` answers without going down): the six rows red, `0:bench.sch` where `1:jblk.sch` is expected |
| `JA-S1`, `JA-S2`, `JA-S3`, `JA-S4`, `JA-C1`, `JA-C2` | the form out of date beside the table's sentences, K's mark, E's line | `sab/sabA.tcl` (`ase::ui::chana_bench_moved` answers 0): the six red |
| `JA-S3`, `JA-S4` (the point's end) | K's mark off both bars; E's line down at the cause's end | `sab/sabB.tcl` (`ase::ui::viewaway_note` does nothing; `xschem statusmsg -down busy` is not made): the two red |
| `JA-P1` | the pick lands on the net at the snap point, crosshair on and off | `sab/sabC.tcl` (a copy of `ase::ui::sod_click` that reads the arrow for its net): red, nothing picked (`sab/sabC2.log`). At `xschem zoom_full` the row stayed green over that copy (the arrow was within a click's reach of the wire), so the row zooms in on the wire first |
| `JA-T3`, `JA-T4` from the bench, `JA-T6`, `JA-T0` | fences of what stands (`JA-T4` and `JA-T6` are marked AS IT STANDS: a card is open on each) | not seen red |

The suite's first run had three reds, all expectations of mine (the sheet's status line
shows the pointer's place once the hold is down, not an empty line; the other point's figure
is what the scenes before left; where the Outputs pane lists the row): corrected,
then green on the display and with `--logdir`.

## What was run

- Before: 27 suites on three arms (`base/verdicts.txt`), as above.
- Probes on a private display through `tests/headless/gated_xschem.sh`: `p1.tcl` (the
  fixture), `p2.tcl` (the table of point 1), `p3.tcl` (the sentences, a failed run), `p4.tcl`
  and `p5.tcl` (the pick, Load State). Each under `timeout 400`; none stood at a dialog.
- The suite: on the display until green, three sabotage copies of it (`sab/`), and again
  after each change of it (`suite1.log` to `suite4.log`).
- After (the files as committed): the suite, `test_startup_quiz`, `test_issue_stamp`,
  `test_home_isolation` and the 27 suites on three arms (`after/verdicts.txt`); the verdicts
  are in the last section.
- `tclsh /home/analog/gbs15/R12/check_lists.tcl /home/analog/g12ja`: `quiz: complete=1`, no
  entry twice. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

## COMMON point 76: what was searched

`bash tests/headless/owed.sh show` (read only; kept as `owed_show.txt` in the scratch): the
rulings `2139` ("the title follows what is in view"), `1965` and `1985` (`Re-run Point`) are
open in the user's queue. `/usr/bin/grep -rl` over `doc/claude/issues` for `Re-run Point`
together with the marks of a kept question, and for `result_view_reset`: issue 2188 alone
names the proc. The question of O1 falls under 2139's ruling, so nothing of it is built.

## Confirm cards

none

## Open cards

- **O1. After `Re-run Point` with the selected saved result out of reach, the title bar goes
  on naming it and the status bar does not** (older; issues 2188 and 2139, with 1965 and 1985
  for the door). Measured (rows `JA-T4`, `p2.out`): `keepres` selected and read, its folder
  moved away in a terminal, `Re-run Point` on a row of Campaign Results: the status bar reads
  `State: ngspice_state1`, the title bar still ends `— keepres`, the Measurements row still
  reads the saved result's figure; nothing is said. With the folder standing both bars name
  it and that is right. The same from a sheet one level down. By the code, not driven: any
  press that writes the status word (`ase::ui::set_status`, a refusal included) repaints
  `State:` the same way. Options: (a) as it is; (b) `Re-run Point` leaves the selection and
  repaints the title and the Measurements rows from what is in view, so the two bars agree
  (the name comes back with the folder at the next repaint); (c) `Re-run Point` takes the
  view back to the last run, as `Run Campaign` and a plain run do. Recommended: (b), for
  every press that repaints the status bar, in the second batch with issue 2188's Open 4 to
  6: a point run again does not write the session's last run, so there is no new result to
  move the view to, and (c) would drop a selection the designer made. Not built: the rule of
  what the title follows is the user's (the open ruling 2139).
- **Issue 2188 Open 6 (after a run that FAILS), K's card, not built here:** what the merged
  code shows is row `JA-T6`: neither bar names the saved result after the failed run, the
  folder standing or moved away.

## Look cards

none (the join changes nothing a user meets)

## What I did not reach

- K's real plot doors in this fixture: a Direct Plot there reads nothing (the stand-in files
  an operating point under a transient bench), so row `JA-S3` uses the one call those doors
  make (`ase::ui::sel_away_say` after `ase::ui::reload_sel_gone`), as K's row `P2188-A` does;
  K's own suite drives the doors by key and button.
- E's causes `autosave` and `down` beside the session window's sentences: only `busy` is
  driven (it is the one that ends in ASE-L's code).
- A whole campaign with a point held (a way down, a form's `OK`, Simulation > `Stop` during
  it): the point run again is driven, the campaign runs to its end unheld.
- N2's `ase::ui::pd_click` (Plot Difference) by a real click with the crosshair: N2's own
  rows hold its getter; not driven here. No pick INTO a field of the Measurements form.
- The quiz: no question is added (the join builds nothing); the count of the ASE-L topics
  was not taken beyond `check_lists.tcl`.
- The whole regression (T1): the driver's.

## About my own runs

Every start went through `ok_to_run.sh` at `nice -n 15 ionice -c 3`, one at a time, on a
private display (`AUDIT_DISPLAY=private`, `DISPLAY` unset). No `kill`, no signal. Nothing was
written outside `/home/analog/g12ja` and `/home/analog/gbs15/R12/JA/`; the probes' scratch is
under `tests/headless/.scratch` of the copy (ignored by git).

## The last runs

- The files as committed, 13:35 to 13:48 (`after/verdicts.txt`): the new suite,
  `test_startup_quiz`, `test_issue_stamp`, `test_home_isolation` and the 27 suites of the
  first run, each on `--nogui`, the display and `--logdir`. Non-PASS, the same as before the
  join and all older: `test_ase_core` with `--logdir` (rows NT17, NT18);
  `test_rdw_window_1245` on the display (HT5) and with `--logdir` (K7, K8, HT5). Self-skips
  with `--nogui`: the new suite, `test_calc_pick`, `test_rdw_keys_1245`. Everything else
  PASS, the three fences on all three arms.
- After the last change (row `JA-P1` zooms in; issue 2162's Limits): the new suite on the
  display and with `--logdir` PASS (29 checks), `--nogui` SKIP (`after/final_join*.log`);
  `test_issue_stamp`, `test_suite_watchdog_1403`, `test_audit_classifier` and
  `test_no_untitled_litter` with `--nogui` PASS (`after/fence_*.log`); `check_lists.tcl`:
  `quiz: complete=1`; `tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

## Time and load

Started 13:11:36, the commit made before 14:00 (from `date`). `ok_to_run.sh` made a start
wait twice, 60 s each: 120 s in all. No run ended on its `timeout`; no run was stopped.
