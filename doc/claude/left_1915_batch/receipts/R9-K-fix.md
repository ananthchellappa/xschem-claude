# R9-K: Re-run Point: an empty read-only point folder names the cure (2016), a measurement added keeps the other rows (2017), a press from inside a block that runs no point names the bench (2018)

Copy `/home/analog/g9k` at `bf872871b`, nothing committed. Probes, logs and pictures:
`/home/analog/gbs15/R9/K/`. Written 2026-12-08 (the pass started 11:28).

**Procs changed** (no C function was touched):

- `ase::campaign_step` (`src/ase.tcl`): issue 2016, the write of the point's netlist that fails
  on the point's folder files the point as not started
- `ase::campaign_index_exits`, `ase::campaign_index_unstarted`, `ase::campaign_rerun`
  (`src/ase.tcl`): issue 2017, one condition each (the header test)
- `ase::ui::campres_rerun` (`src/ase_window.tcl`): issue 2018, the short form kept at the press,
  two calls at each of the three ends of a press that ran no point

**Procs added**:

- `ase::campaign_index_same_points` (`src/ase.tcl`)
- `ase::ui::campres_home_front`, `ase::ui::campres_reason_front` (`src/ase_window.tcl`)

**Other files**: three suites and one fixture (new, below); `tests/run_regression.tcl` (two
lines in `hcases`, three in `dcases`, before the last entry); `src/startup_quiz_bank.tcl`
(three questions); `tests/headless/test_ase_way_home_three_doors_1983.tcl` (rows R5 and R6
read the new line); `tests/headless/test_ase_campaign_form_follows_1940.tcl` (row A8);
`tests/headless/test_ase_campaign_rerun_running_dash_1985.tcl` (rows C4 and D8: the pattern of
what is raised, after the second reader); issue
files 2016, 2017, 2018 (new), 1983 and 1985 (one sentence each: built since).

All three issue numbers are used.

## What is built

### Issue 2016 (card `rerun-point-into-an-empty-read-only-point-folder-names-no-cure` -> `say`)

**Today, measured** (the suite on the code before, `s2016-gui-RED.log`): `Re-run Point` with the
point's folder empty and read-only said `couldn't open "<run>/campaign/shard-0001/bench.spice": permission denied`
over the status bar and above the table, under `Status: Error` on red (the card's words). The
folder gone under a read-only campaign folder: `can't create directory …`. `Run Campaign` over
such a folder raised the same and ran no point behind it.

**The cause**: `ase::campaign_step` wrote the point's netlist before `ase::run_deck`'s check of
the folder (issue 1968) was reached.

**Now**: when that write fails and the point's FOLDER is what stands in the way,
`ase::campaign_step` asks `ase::rundir_write_why` (the point's folder is the point's run
directory) and files the point as not started, as `ase::run_deck`'s refusal is filed. In view:
`ase: point shard-0001 of the campaign did not start: the run directory <run>/campaign/shard-0001 cannot be written: make it writable, or set another in Setup > Run Directory…`.

**The cures followed** (points 9 and 37):
- "make it writable": right after the failure, the row not selected anew, `Re-run Point` again:
  the point runs, `Ready` on green (rows C1b, D1b; in the user's form at both sizes).
- "or set another in Setup > Run Directory…" (`cure2.tcl`, `cure2.log`, on the suite's bench):
  another folder typed, OK; both lines and `Status: Error` stand; `Re-run Point` again: the
  point runs in the new run directory, `Ready`, and the table there holds this point alone
  (`1 of 2 points ran, 0 failed.`). See F2.

### Issue 2017 (card `rerun-point-after-a-measurement-was-added-turns-the-other-rows-to-dash` -> `keep`)

**Today, measured** (`s2017-gui-RED.log`): as the card says; the other row read
`shard-0002 2 - - - -` after a measurement was added, renamed or removed; a point that had not
started read `-` and a stopped point lost its name.

**The cause**: `ase::campaign_index_exits`, `ase::campaign_index_unstarted` and the stopped
names in `ase::campaign_rerun` were carried over only when the WHOLE header of the index on
disk was the campaign's, and the header ends with the measurement names.

**Now**: the test is the header up to its `raw` column (`ase::campaign_index_same_points`).
The table: a measurement added, renamed, removed: the other rows keep exit code and results
file; a NEW or renamed column reads `-` in a row that was not run again; a removed column is
gone. The eighth round's two refusals still refuse (row K5); the table of fewer points takes
a re-run as it did (row K6; the card the user left is not changed).

### Issue 2018 (card `point-that-does-not-start-from-inside-a-block-says-nothing-of-the-bench` -> `show`)

**Today, measured** (`s2018-gui-RED.log`, and `uf/logs/first/` in the user's form): after the
press both lines said the reason alone; the window was on the bench.

**Now**: the short form stands in front of the reason above the table:
`File > Save first (autosave file not writable): the schematic window is left on 'bench.sch', not back in 'x1'. ase: point shard-0001 of the campaign did not start: the run directory … cannot be written: make it writable, or set another in Setup > Run Directory…`.
At the three ends of a press that ran no point (the point did not start; the re-run raised
before its simulator; the campaign's checks refused after the netlist was written). The line
over the status bar keeps the reason alone; no status word is written by the change (the
join's rule: the word comes back through `ase::ui::campres_word_back` as before, row B1b reads
`Ready`, not `Running`, after a lift).

**In view** (`ase::ui::campres_reason_front`): in the user's form with the Campaign form open,
the press left the form above Campaign Results (issue 1965's rule for a live Stop), over the
line and the words (first drive: `uf/logs/first/k9_1920.txt`, `k9_1366.txt`: `covered-by(.ase4.camp…)`).
At those three ends Campaign Results is put back above the form. Second drive
(`uf/logs/k9_1920.txt`, `k9_1366.txt`): the line `(ok)`, `Re-run Point ok`. Picture:
`uf/shots/k9_1920_bench_words_crop.png`.

**The cure of the point followed** right after, from inside the block again: the point runs;
meanwhile `Running` on orange, the sentence over the bar, the short form in front of the
point's line; after it `Ready` on green (row B7; the user's form at both sizes).

**The way out the words name first followed** (`File > Save` on the bench as the press left it,
down into the block again, the button): the trip comes home into the block and the reason
stands alone (row B8, on the suite's bench; not in the user's form).

### Row A8 of `test_ase_campaign_form_follows_1940` (owed from the port)

`t_two` read each form's `Run Campaign` `-state` and wanted `normal`; it now asks whether the
button can be pressed (`ne disabled`), 1 or 0. The same reading in the suite's other rows
(`t_run_state`, and the two reads of the form's `Stop`) goes through a new helper `t_can`,
which answers `normal` for a button that can be pressed and `disabled` for a greyed one, so
their expected values stand. Passes on both arms (44 checks on the display arm; without a
display every row of the suite is a `skip:`, as before).

## Rows, and how each was seen red

The code before the change was run as a share folder (`/home/analog/gbs15/R9/K/base`: the
tree's `src/` with `ase.tcl` and `ase_window.tcl` of `HEAD`), through `XSCHEM_SHAREDIR`.

- `test_ase_rerun_point_empty_folder_2016` (both lists): red before: C1, C3, C5, D1 (the raw
  lines; `s2016-gui-RED2.log`). Green before and after (neighbours): C1b, C2, C4, D1b, D2.
- `test_ase_rerun_point_keeps_rows_2017` (both lists): red before: K1, K2, K3, K4, K6, D1
  (`s2017-gui-RED.log`). Green before and after: K5 (the refusals), K7 (an older table), D2.
- `test_ase_rerun_point_bench_words_2018` (`dcases` alone: the trip is made only with a
  display; `skip:` without one): red before: B1, B2, B3, F1, B6 (`s2018-gui-RED.log`). Green
  before and after: B1b, B3b, B4, B5, B7, B8.
- `test_ase_way_home_three_doors_1983`: rows R5 and R6 now read the short form in front of the
  reason (they asserted its absence).

## What was run (the last step of the pass, after the last change to the code)

One suite at a time through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private
tests/headless/run_suites.sh [--nogui]` (`final.sh`; verdict lines in `final-nogui.txt`,
`final-gui.txt`, `final-logdir.txt`, each suite's log beside them):

- **Without a display: 27 of 27 pass.** The 20 registered suites that name the procs changed
  (`family.txt`: the three new ones, `test_ase_campaign_rerun_running_dash_1985` 13 checks,
  `test_ase_way_home_three_doors_1983`, `test_ase_saved_results_1705` 79 checks, the campaign
  suites of issues 1462, 1464, 1929, 1932, 1939, 1941, 1946, 1947, 1964, 1965, 1967, 1968, 1920,
  1963), `test_ase_campaign_form_follows_1940`, and the fences `test_issue_stamp`,
  `test_home_isolation`, `test_startup_quiz`, `test_ase_simchoice_1395`,
  `test_fluid_capture_1817`, `test_registered_banner_1626`. New suites: 2016 6 checks, 2017 7
  checks, 2018 2 checks and its `skip:` line.
- **On the display arm: 21 of 21 pass.** The same 20 and `test_ase_campaign_form_follows_1940`
  (44 checks, row A8 among them). New suites: 2016 9 checks, 2017 9 checks, 2018 13 checks;
  `test_ase_way_home_three_doors_1983` 20 checks, `test_ase_campaign_rerun_running_dash_1985`
  31 checks.
- **With the action log on** (`--logdir`): the three new suites pass (9, 9, 13). No row of
  them counts what the Command window was told.
- **At 1366x768 under openbox** (`AUDIT_SCREEN=1366x768x24 AUDIT_WM=openbox`): the three new
  suites pass on the display arm (9, 9, 13): the lines and the `Re-run Point` button on screen.
- **On the code before** (`XSCHEM_SHAREDIR=/home/analog/gbs15/R9/K/base`): 2016 red in C1, C3,
  C5, D1 (`s2016-gui-RED2.log`); 2017 red in K1, K2, K3, K4, K6, D1; 2018 red in B1, B2, B3, F1,
  B6; `test_ase_way_home_three_doors_1983` red in R5, R6 (`s1983-gui-RED.log`).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. The driver's
  `check_lists.tcl`: both lists end at `test_no_untitled_litter`, no entry twice, the quiz
  bank complete, no id twice.
- After that batch two things were added to suites only (row B8 of the 2018 suite; the helper
  `t_can` in the 1940 suite): both suites were run again on both arms (the 2018 suite also at
  1366x768, with the action log on and on the code before), and `test_registered_banner_1626`,
  `test_home_isolation`, `test_ase_simchoice_1395` again without a display: all pass.
- No suite timed out; none was rerun for load. The full regression was not run (the driver's).

`git status --short` at hand-back:

```
 M doc/claude/issues/1983-run-campaign-re-run-point-and-export-for-optimizer-say-the-way-home-sentence-over-the-status-bar.md
 M doc/claude/issues/1985-re-run-point-reads-running-while-its-point-runs-its-row-reads-dash-from-the-start-and-a-larger-table-is-refused.md
 M src/ase.tcl
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M tests/headless/test_ase_campaign_form_follows_1940.tcl
 M tests/headless/test_ase_way_home_three_doors_1983.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2016-re-run-point-into-an-empty-read-only-point-folder-names-the-cure.md
?? doc/claude/issues/2017-re-run-point-after-a-measurement-was-added-keeps-the-other-rows.md
?? doc/claude/issues/2018-a-point-that-does-not-start-from-inside-a-block-names-the-bench.md
?? doc/claude/left_1915_batch/receipts/R9-K-fix.md
?? tests/headless/campaign_point_fixture_2016.tcl
?? tests/headless/test_ase_rerun_point_bench_words_2018.tcl
?? tests/headless/test_ase_rerun_point_empty_folder_2016.tcl
?? tests/headless/test_ase_rerun_point_keeps_rows_2017.tcl
```

(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy as it was handed over.)

## States beside the item that were tried

- The user's form (their start line on a scratch copy of the workarea, a copy of their
  settings with the Tip of the day on, `Load State` > `ngspice_state1`, ngspice at 2 threads,
  a real campaign of two points), 1920x1080 and 1366x768 under openbox: all three cards
  (`uf/k9.tcl`; records `uf/logs/k9_1920.txt`, `uf/logs/k9_1366.txt`).
- A second session window: on the same bench (row D2 of 2016), on the same run directory with
  its Campaign Results open (row B6 of 2018): it shows none of the words, its status word as
  it was. Not driven for 2017.
- The point's folder: empty and read-only; read-only with files; gone under a read-only
  campaign folder; its netlist file read-only in a writable folder (left as it was, F3).
- Pressed on the bench itself; the autosave file writable (the trip comes home): nothing added.
- The block read-only (the user's form: `bandgap.sch (read-only)`).
- No display: rows C and K; nothing in those paths calls a window command.
- An older table (written with the whole header the campaign's): row K7, and the 1985 suite.
- NOT driven: the autosave backup off; a campaign or another re-run under way at the press
  (the busy refusals come first in `ase::ui::campres_rerun` and `ase::campaign_rerun`; the
  suites of issues 1939 and 1965 pass); a rename or a removal in the user's form (only an
  added measurement, set by a script and not through the Measurements table); `Run Campaign`
  over an empty read-only point folder pressed in the form (row C5 is core's answer).

## Decisions that are the user's (what changed that nobody asked for)

1. **`Run Campaign` no longer ends at a point whose folder takes no netlist** (2016, Open 1):
   the point is filed as not started and the others run, as with the point's files in the
   folder. The other way: end the campaign there.
2. **The row of such a point reads `-1` and no results file** after `Re-run Point`, where the
   raise left `-` (2016; the seventh round's rule for a point that did not start).
3. **A re-run the campaign's checks refuse carries the way-home words too** (2018, Open 1).
4. **Campaign Results comes back above the Campaign form after a press that ran no point**
   (2018, Open 3), also when the reason stands alone, and also when the form had been brought
   in front by hand before the press. **Its cost**: where the two windows overlap (the user's
   window places), the form's own line, its `Stop` and its `Run Campaign` are then under
   Campaign Results; before, they were in view and the line above the table was under the
   form. The other way: leave the form in front.
5. **A renamed measurement reads `-` in the rows not run again** (2017, Open 2), and nothing
   in view explains a `-` in a new column (2017, Open 1).
6. The header test of 2017 compares the cells as the file holds them (a tab or a newline in an
   axis label is a blank there): a campaign with such a label now keeps its rows too.
7. Quiz topics: `rerun-point-empty-folder-names-cure` and `rerun-point-no-start-names-the-bench`
   under `ASE-L Re-run Point`, `rerun-point-keeps-rows-after-new-measurement` under
   `Measurements` (each topic counted before the add; each stays under its cap).

## After the second reader (the repair pass, 2026-12-08 12:55 to 13:50)

Rulings: `/home/analog/gbs15/R9/rulings9_K.md`; the reader's report
`/home/analog/gbs15/driver/verify9_K.md`. The code as the first pass left it was rebuilt as a
share folder (`/home/analog/gbs15/R9/K/base2`: `HEAD` with the reader's `d_ase.diff` and
`d_asew.diff`), and every row below was run on it first.

**Procs changed in this pass**: `ase::ui::campres_rerun` (the fourth end),
`ase::ui::camp_nostart_line` (`src/ase_window.tcl`); `ase::netlist`, `ase::campaign_step`,
`ase::rundir_write_why` (`src/ase.tcl`). **Added**: `ase::ui::camp_nostart_fit`
(`src/ase_window.tcl`); the variable `::ase::left_above_failed` (`src/ase.tcl`). No C function.

1. **The reader's F1 (the fourth end), built.** From inside a block, the run directory
   read-only: the trip is made, the netlist's write fails, the window is on the bench. The
   reader's reading was reproduced first (row B9 on `base2`: no words, and `.ase4.camp` over the
   line). `ase::ui::camp_left_above_said` has nothing to answer there: `ase::netlist` writes its
   note only for a netlist that WAS written, and the doors read that note as "the netlist was
   written". So `ase::netlist` keeps the trip's sentence for this case in a variable of its own
   (`::ase::left_above_failed`, {} at the start of every call; `::ase::hier_left_above_last` is
   emptied before the trip so that a trip whose window was closed cannot leave an older one),
   and `ase::ui::campres_rerun` asks `ase::ui::camp_left_above_said` and then reads it. Kept, as
   the ruling names: the words only when the trip of this press ended above; the line over
   the status bar the reason alone; no status word written by it; `ase::ui::line_back`
   untouched. Row **B9** (2018 suite): red before (`r2-RED-gui-…2018.log`).
2. **The reader's F2 (the cure cut off a long line), built.** `ase::ui::camp_nostart_fit`: a
   path gives up its middle before anything is cut off the end. Row **C3** (2016 suite) now
   reads the line the windows show (`ase::ui::camp_nostart_line`) at a point folder path of 120
   characters or more: red before (the line ended `… cannot b…`).
3. **The receipt's F3, the third way, built.** `ase::campaign_step` raises the sentence of
   `ase::rundir_write_why` for a read-only netlist file in a folder that can be written; the
   table is put back as before. Row **C4** (2016 suite) reads the raised sentence, nothing
   filed, the table as it stood, and the cure followed (the file deleted: the point runs): red
   before. Rows C4 and D8 of `test_ase_campaign_rerun_running_dash_1985` moved their pattern
   from `*permission denied*` to the sentence (their substance unchanged: nothing ran, the
   table as it read, the word of the press at the lift; said in issue 1985's file).
4. **The reader's F3 (a link that leads nowhere), built** in a few lines: one more branch in
   `ase::rundir_write_why`, so the point is filed as not started with a sentence and a
   campaign runs its other points. Row **C6** (2016 suite; `Run Campaign` of three points, the
   cure "remove the link" followed): red before (`couldn't open …: no such file or directory`,
   one point of three run). The branch answers for the session's own run directory too (a
   link that leads nowhere could never take a run). "A path whose parent is not there" is
   made by the step itself (`file mkdir`) and needed nothing.
5. **A measurement's name used again for another thing: NOT built** (the ruling's way out). The
   table on disk and the points' files hold names, not definitions. Holding them needs a
   small file in each point's folder, written when the point runs and read by
   `ase::campaign_index_row` at every write of the table, an entry in the saved-results fence
   (row SVR-D1 of `test_ase_saved_results_1705`), and rows for a table of points run before it:
   an item of its own (a builder's pass of about an hour, and a reader). Issue 2017 names the
   case in its Limits and as Open 4.
6. **The way-home words after the window was taken back down by hand: NOT built.** No hook
   tells the session window that the schematic window changed its sheet (the editor calls
   nothing of ASE-L at a way down or up), so one hook does not do it. Issue 2018 says so in its
   Limits and in Open 2.
7. **The reader's F4 (papers and rows)**: decision 4 above says its cost; issue 2018 says it
   too (Open 3) and says that the words stand after a way down by hand (Open 2); row F1 of
   the 2018 suite reads, beside the stacking order, which windows lie over the line above the
   table by their rectangles (none).
8. Lines marked CARD or CONFIRM CARD were not changed.

**The same end at the other doors** (corrected after the closing read, which drove all four):
`Run Campaign` is a sibling and is built in the last small pass below; Netlist > `Recreate` is
a sibling and is left as a question (issue 2018, Open 5: its one line in view is the one over
the status bar); Netlist and Run is refused before the trip, so the window stays in the block;
Export for Optimizer already says issue 1983's whole sentence.

**The simulator**: no probe or rehearsal of mine used the linked binary. The four runs of the
first pass's rehearsal resolved `ngspice` to `/home/analog/gbs15/R6/reh/a/bin/ngspice`, a link
to the copy `/home/analog/opx_spike/bin/ngspice_v54` (the records' `ngspice=` and each point's
log say so); this pass's rehearsal ran with `PATH=/home/analog/gbs15/R9/simbin:$PATH`.

What was run after this pass: see "The last run of the repair pass" at the end.

## Gaps I know of

- 2017 in the user's form: the measurement was added by a script, not in the Measurements
  table; rename and removal were driven on the suite's bench only.
- The second cure of 2016's sentence was followed on the suite's bench, not in the user's form.
- Only the registered suites that name the procs changed, the family of the brief and the
  fences were run, not every registered suite of `src/ase.tcl` and `src/ase_window.tcl`.
- The states listed as NOT driven above.

## Findings

### F1 (medium, older): while a point runs and after a point that ran, the Campaign form covers the line above the table

With the user's window places and the Campaign form open, the press brings the form above
Campaign Results (issue 1965: a live Stop in reach). The line above the table, with the
way-home words in front of the point's line (issue 1983), is under the form while the point
runs, and the table's own line after it (`uf/logs/k9_1920.txt`, lines `B. WHILE` and `after the
cure`: `covered-by(.ase4.camp.ax)`). Not changed: only the three ends that ran no point were
(decision 4). To see: `uf/start.sh k9_1920 520 1920x1080 a uf/k9.tcl`.

### F2 (low, older; the seventh round's sentence): the second cure makes a table of one point

"or set another in Setup > Run Directory…" followed after the failure: `Re-run Point` runs the
point in the new run directory and the table there reads `1 of 2 points ran, 0 failed.`; the
other point's results stay in the earlier run directory. Both lines and `Status: Error` stand
until that press. To see: `cure2.tcl` through `gated_xschem.sh`; `cure2.log`.

### F3 (low; repaired after the second reader): the point's netlist file read-only in a folder that can be written

It said `couldn't open "…/shard-0001/bench.spice": permission denied` with no cure. Now the
sentence `ase::rundir_write_why` has for it is raised (see "After the second reader"); `Re-run
Point` still puts the table back as it stood, and `Run Campaign` over it still ends there.

## What the driver must decide

1. Decision 4 / F1: keep `ase::ui::campres_reason_front` (not on a card), and whether the
   covering while a point runs wants a card.
2. Decision 1: `Run Campaign` going on past such a point.
3. Decision 3: the way-home words at a refusal of the campaign's checks.
4. F3: repaired the third way (the sentence raised, the table put back); see above.
5. The join: `ase::ui::campres_rerun`, `ase::campaign_rerun`, `ase::campaign_step` are the
   procs a neighbour may have changed too (item R: the run key, the log's last line).

## The last run of the repair pass (after its last change to the code)

One suite at a time (`final2.sh`; verdict lines in `r2final-nogui.txt`, `r2final-gui.txt`,
`r2final-logdir.txt`, each suite's log beside them). The family is the first pass's 20 suites
and the two more that name the procs this pass touched (`test_ase_status_bar_says_it_1948`,
`test_ase_way_home_is_asked_1957`): `family2.txt`.

- **Without a display: 29 of 29 pass**: the 22 of the family, `test_ase_campaign_form_follows_1940`,
  and the fences `test_issue_stamp`, `test_home_isolation`, `test_startup_quiz`,
  `test_ase_simchoice_1395`, `test_fluid_capture_1817`, `test_registered_banner_1626`. The 2016
  suite 7 checks, 2017 7, 2018 2 and its `skip:` line, the 1985 suite 13.
- **On the display arm: 23 of 23 pass** (the 22 and the 1940 suite, 44 checks). The 1985 suite
  was red once in that batch, in row D8, which read the system's `permission denied` over the
  status bar: the display-arm twin of row C4; its pattern was moved and the suite run again on
  both arms (31 and 13 checks). The 2016 suite 10 checks, 2017 9, 2018 14, the 1983 suite 20.
- **With the action log on** (`--logdir`): the three suites pass. **At 1366x768 under openbox**:
  the three suites pass (10, 9, 14).
- **On the code as the first pass left it** (`base2`): the 2016 suite red in C3, C4, C6
  (`r2-RED-nogui-…2016.log`); the 2018 suite red in B9 (`r2-RED-gui-…2018.log`).
- **In the user's form** (their start line on the scratch workarea, a copy of their settings,
  `Load State` > `ngspice_state1`, a real campaign of two points; `uf/k9b.tcl`, records
  `uf/logs/k9b_1920.txt` and `uf/logs/k9b_1366.txt`), the fourth end at 1920x1080 and 1366x768:
  from inside `x1` with the bench edited, its autosave file read-only and the run directory
  read-only, `Re-run Point`: the line above the table reads `File > Save first (autosave file
  not writable): the schematic window is left on 'tb_bandgap.sch', not back in 'x1'. ase: the
  run directory … cannot be written: make it writable, or set another in Setup > Run
  Directory…`, in view with the button; the line over the status bar the reason alone under
  `Status: Error` on red; the window on the bench with its `*`. The cure followed (the run
  directory made writable, down again, the button): the point runs, `Ready` on green. Both
  runs with `PATH=/home/analog/gbs15/R9/simbin:$PATH` (`ngspice` there is a file, not a link).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`; `check_lists.tcl`: as
  before. No suite timed out; none was rerun for load. The full regression was not run.

Files this pass changed beyond the first pass's list: none new; `src/ase.tcl`,
`src/ase_window.tcl`, the 2016, 2018 and 1985 suites, the issue files 2016, 2017, 2018 and 1985,
this receipt.

## The last small pass (after the closing read, 2026-12-08 13:37 to 14:02)

The closing read: `/home/analog/gbs15/driver/verify9_K.md`, "Closing read of the repair pass".
The code before this pass was kept as a share folder (`/home/analog/gbs15/R9/K/base3`).
`src/ase.tcl` was not touched.

- **F2's corner (a path with a blank in it)**: `ase::ui::camp_nostart_fit` (25 lines; its body
  rewritten) finds a path as a span, from a `/` that starts a word to the end of the last
  word that holds a `/`, before the next `,` or `:` and before the next path, where it went by
  words. Row **C3b** (2016 suite; a run directory with blanks in its path, the point folder's
  path of 150 characters or more): red before (the cure cut off).
- **N1**: `ase::ui::camp_run`, its arm for a campaign that raised (5 lines added): what ended
  the campaign is said over the status bar by issue 1940's entry with its `keep`
  (`ase::ui::entry_refused`) and in the form's note (`ase::ui::camp_note_refused`). Row **D3**
  (2016 suite; `Run Campaign` in the form over a read-only netlist file): red before (no line
  over the status bar).
- **N2, `Run Campaign` only**: `ase::ui::camp_run`, its arm for a netlist that cannot be written
  (8 lines added), and the new `ase::ui::left_above_failed_short` (6 lines): the short form of
  the way-home words in front of the reason in the form's note; the line over the status bar
  the reason alone. Row **B10** (2018 suite): red before (the note read the reason alone).
  Netlist > `Recreate` is not built (issue 2018, Open 5).
- `ase::ui::campres_rerun` was not touched in this pass (it reads the variable in its own four
  lines; the helper is used by `ase::ui::camp_run` alone).

What was run after it: see the hand-back of this pass and `r3final-gui.txt`, `r3final-nogui.txt`.

