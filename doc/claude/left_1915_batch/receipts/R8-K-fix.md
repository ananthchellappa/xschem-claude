# R8-K: Re-run Point: Running while the point runs, its row reads `-` from the start, a re-run over the table of a larger campaign is refused (issue 1985)

Copy `/home/analog/g8k` at `7d7b1da00`, nothing committed. Probes, logs and pictures:
`/home/analog/gbs15/R8/K/`. Written 2026-12-08, shortly after midnight (the pass started
2026-12-07 23:32).

**Procs changed** (no C function was touched):

- `ase::campaign_rerun` (`src/ase.tcl`): the refusal of a larger table; the write of `-` before the step; the put-back when the step raises
- `ase::ui::campres_rerun` (`src/ase_window.tcl`): the refusal of a larger table; `Running`, the repaint of the table, the word given back when nothing ran
- `ase::ui::campres_lift` (`src/ase_window.tcl`): one more kind, `larger`
- `ase::ui::status_resting` (`src/ase_window.tcl`): `running` while a point is run again too
- pass 2: `ase::campaign_rerun` and `ase::ui::campres_rerun` again (two more refusals; the live
  entry names the point; the other windows painted), `ase::ui::campres_lift` (kind `other`),
  `ase::ui::campres_run_line`, `ase::ui::camp_line_of_table` (`src/ase_window.tcl`)

**Procs added**:

- `ase::campaign_rerun_dash`, `ase::campaign_rerun_undash`, `ase::campaign_rerun_dropped` (`src/ase.tcl`)
- `ase::ui::lbl_campres_larger`, `ase::ui::campres_word_back` (`src/ase_window.tcl`)
- pass 3: `ase::campaign_rerun_other` (how two values are compared), `ase::ui::campres_rerun` and
  `ase::ui::campres_others_repaint` (the run directory handed over; one optional argument more);
  `ase::ui::camp_line_of_table` is again what it was before the round (pass 2's lines taken out)
- pass 2: `ase::campaign_live_rerun`, `ase::campaign_rerun_live`, `ase::campaign_rerun_other`,
  `ase::campaign_rerun_other_text` (`src/ase.tcl`); `ase::ui::lbl_campres_other`,
  `ase::ui::lbl_campres_nowrite`, `ase::ui::campres_again_other`,
  `ase::ui::lbl_campres_again_other`, `ase::ui::campres_others_repaint` (`src/ase_window.tcl`)

**Other files**: `tests/headless/test_ase_campaign_rerun_running_dash_1985.tcl` (new),
`tests/run_regression.tcl` (one line in `hcases`, one in `dcases`, before the last entry),
`src/startup_quiz_bank.tcl` (three questions), the issue file
`doc/claude/issues/1985-re-run-point-reads-running-while-its-point-runs-its-row-reads-dash-from-the-start-and-a-larger-table-is-refused.md`.
`NUMBERING.md` not edited; number 1985 is used.

## What is built

All three cards, at every door they name. "Today" was measured first on the unrepaired code
(the suite's first runs in `red/`, the kill in `kill/before.result`): each card's `Today` text
is right.

### 1. `no-running-word-while-a-point-runs-again` -> `running`

- Cause: `ase::ui::campres_rerun` never wrote the status word before it called
  `ase::campaign_rerun`; `ase::ui::camp_run` does (`ase::ui::set_status $key running`).
- Built: after the entry's own refusals and `ase::ui::door_done`, the word at the press is noted
  (`ase::ui::entry_begin`) and `ase::ui::set_status $key running` is called. Nothing new was
  written for sentences over the bar: the entries of issue 1940 and the one rule of the join of
  the sixth round are used as they are.
- What it gives back to:
  - the point ended, failed or was stopped (the form's `Stop`, Simulation > `Stop`): the table's
    word, by the seventh round's block in `ase::ui::campres_rerun`, unchanged (rows D1, D3, D4;
    the form's `Stop`: row D2 of `test_ase_campaign_stop_entries_1965`, green);
  - the point did not start (item R of the seventh round): the table's word and the reason's
    first line, unchanged (rows W8b of `test_ase_run_writes_and_deletes_1968`, green on both arms);
  - nothing ran (core refused, or the step raised): the word of the press
    (`ase::ui::campres_word_back`), put back BEFORE the refusal is said, so that the refusal's
    lift does not give `Running` back.
- Refusals said meanwhile: `ase::ui::status_resting` now answers `running` while a point runs
  again (`ase::ui::camp_rerunning`), so `ase::ui::camp_busy` treats the re-run as it treats a
  campaign: `Load State`, `Revert` and the viewer say their sentence on the line and leave
  `Running` (row D2; before: `Status: Error` on red). An entry refused with `Error` meanwhile (a
  second `Re-run Point`) gives `Running` back when it is lifted (row D2b; before: the `Ready` of
  before the press, over a running simulator).
- A second session window on the same bench reads what it read (row D1).

### 2. `point-run-again-keeps-its-old-row-until-it-ends` -> `dash`

- Cause: `ase::campaign_rerun` wrote the index once, after `ase::campaign_step` had returned.
- Built: `ase::campaign_rerun_dash` writes the index before the step, with the point's row as
  `-` (exit, results file, every measurement) and the point named on the file's line of
  stopped points. The write at the point's end is unchanged: new figures, the name dropped.
  `ase::ui::campres_rerun` schedules one `ase::ui::campres_refresh` (`after 0`, cancelled when
  core returns) so the table is painted as soon as the simulator's wait starts.
- Seen: the table (row D1: a cell reads `-`, no cell names a results file), the index file on
  disk (rows C1, C2, D1), the line above the table (D1: still the sentence that the point is
  being run again), Histogram and Scatter (row C1b: one value and one point while it runs, two
  and two before and after).
- The kill (`kill/run.sh`: my own xschem, checked by `/proc/<pid>/comm` and its command line,
  `kill -9` by pid while the stand-in simulator ran the point again):
  unrepaired `shard-0001 1 0 shard-0001/bench_ase.raw 5` with that file gone; repaired
  `shard-0001 1 - - -` under `# stopped while it ran (shown as not run): shard-0001`
  (`kill/before.result`, `kill/after.result`).
- A step that RAISES before the simulator starts (the point's netlist cannot be written):
  `ase::campaign_rerun_undash` puts the index text back, unless the row named a results file
  that is gone by then (row C4, a guard of this change).
- An index file that is missing or cannot be written: nothing is written before the run, which
  then goes as it did.

### 3. `rerun-point-over-a-larger-table-cuts-it` -> `refuse`

- Cause: `ase::campaign_rerun` writes `n` rows, `n` the points of the campaign now; rows of the
  table past `n` were dropped.
- Built: `ase::ui::campres_rerun` refuses when the table has more rows than the campaign has
  points, right after the refusal of a row past the last point, before a window is brought
  forward or a netlist written (`ase::ui::lbl_campres_larger`, said through
  `ase::ui::campres_refused` with kind `larger`); `ase::ui::campres_lift` takes it down when the
  campaign has as many points as the table or the table is a new one. `ase::campaign_rerun`
  raises for a script that calls it directly, before anything is written (row C3).
- Both cures followed (rows D5b, D5c, and in the user's form, below).
- Neighbours that still run: a table of as many points (C1), of fewer points (C3b); a row past
  the last point keeps its own sentence (D6).

### The rows, and how each was seen red

`tests/headless/test_ase_campaign_rerun_running_dash_1985.tcl`. Red on the unrepaired code:
first run of the first cut (`red/nogui.out`, `red/display.out`), and the last cut once more
against a share folder that holds the unrepaired `ase.tcl` and `ase_window.tcl`
(`before_share/`, `XSCHEM_SHAREDIR`; `red/display2.out`: `12 FAILED (4 passed)`).

| row | red on the unrepaired code |
|---|---|
| C1 | while the point ran: `shard-0001 0 shard-0001/bench_ase.raw 5`, no stopped line, the file gone |
| C1b | `{2 2}` while the point ran (the earlier measurement counted) |
| C2 | `shard-0001 0 shard-0001/bench_ase.raw 7` while the failing point ran |
| C3 | `status done`, one deck handed over, the index changed, two rows |
| D1 | `Status: Ready` on `Green` while the point ran, the row named its results file |
| D2 | `Status: Error` on `red` after `Load State` was refused meanwhile |
| D2b | `Status: Ready` on `Green` given back while the point ran |
| D3, D4 | `Status: Ready` on `Green` while the point ran |
| D5 | not said, the point ran, the table had two rows |
| D5b, D5c | follow from D5 (`2 of 3 points ran`; no sentence to see) |
| C3b, C4, D6, D7 | guards: green before and after |
| C3a, D8 | guards added last: run on the repaired code only (C3a asks a proc that is new) |

### What was run (each through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh`, one at a time)

- Own suite, last cut: `--nogui` `ALL PASS (7 checks)`; display `ALL PASS (18 checks)`;
  `--logdir` `ALL PASS (18 checks)` (`green/final.own.*.out`, `green/final.verdicts`).
- The family, all PASS on both arms, run on the repair as it stands (only the suite and the
  papers changed after it) (`green/family.verdicts`; checks display / no display):
  `test_ase_campaign_1462` 177/177, `_form_and_close_1966` 25/2, `_form_follows_1940` 44/0,
  `_gui_1464` 164/78, `_relative_include_1929` 38/34, `_says_why_1947` 17/7,
  `_stop_and_front_1946` 38/18, `_stop_entries_1965` 30/9, `_supply_line_1967` 11/6,
  `_tick_needs_axis_1928` 10/3, `_while_running_1939` 22/13, `test_ase_core` 696/696,
  `test_ase_run_campaign_checks_1932` 25/5, `test_ase_run_writes_and_deletes_1968` 30/15,
  `test_ase_stopped_run_and_exit_1964` 20/15, `test_ase_window` 392/72.
- The fences on `--nogui`, last step (`green/last.verdicts`, `green/final.verdicts`):
  `test_issue_stamp` `ALL PASS (102 checks)`, `test_home_isolation` `ALL PASS (123 checks)`,
  `test_ase_saved_results_1705` `ALL PASS (79 checks)`, `test_registered_banner_1626`
  `ALL PASS (10 checks)`, `test_startup_quiz` `ALL PASS (419 checks)`. The quiz fence was RED
  once in this pass (`1 FAILED (418 passed)`, row A9: an option of
  `rerun-point-larger-table-refused` was 145 characters, the budget is 110); the option was
  shortened and the fence run again.
- After the family: one line was added to the new proc `ase::campaign_rerun_dropped` (two rows
  are named `points 2 and 3`, not `points 2 to 3`), with row C3a. Run again after it: the own
  suite (three ways, above), `test_ase_saved_results_1705`, `test_startup_quiz`,
  `test_registered_banner_1626`, `test_issue_stamp` on `--nogui`, and
  `test_ase_campaign_stop_entries_1965` on both arms (`9` and `30` checks): all PASS. The rest
  of the family was NOT run again after that line.

### In the user's form

Method of the seventh round's rehearsal, on this copy (`/home/analog/gbs15/R8/K/form/`):
`start.sh` runs the user's start line on a scratch copy of the workarea (`wa/`, `src` linked to
`/home/analog/g8k/src`), `HOME` a copy of the user's settings (recent lists cut, `num_threads=2`),
a private Xvfb with openbox, ngspice through the rehearsal's wrapper. Scenario `sc/k1.tcl`
(menus invoked, buttons pressed, keys typed): bench `tb_bandgap`, Tools > `Launch ASE-L`, Setup >
`Run Directory…`, Simulation > `Campaign…`, a Temperature axis `27 27 27`, `Run Campaign`,
`Results…`. The session is the one `Launch ASE-L` opens (`(unsaved)`), as in the rehearsal;
`Load State` > `ngspice_state1` was NOT pressed. Logs `form/logs/k1_1920.txt`, `k1_1366.txt`;
pictures `form/shots/`.

At 1920x1080 (`k1_1920.txt`, the step numbers are the log's):

- 3, while the point runs again (read 1.5 s after the bar first read Running):
  `status='Status: Running' ... colour=orange`; the table `{shard-0001 27 - -}` and the other two
  rows as they were; the index file `shard-0001 27 - -` under
  `# stopped while it ran (shown as not run): shard-0001`; the line above the table
  `Point 1 of 3 is being run again; to stop it pick Simulation > Stop in the session window, or
  press Stop in Simulation > Campaign…`; the form's line `point 1 of 3 — running again`. After:
  `Status: Ready` on `Green`, `3 of 3 points ran, 0 failed.`, the row's figures back.
- 4, the axis edited to `27 27`, OK, the first row, `Re-run Point`: the sentence above the table
  and over the status bar (3 text lines there, the ASE-L window's lower edge at 1075 of 1080,
  under no window), `Status: Error` on red, the Command window told the same sentence, the index
  file as it was with its three rows (picture `k1_1920_larger.png`: read; both sentences whole,
  the buttons of Campaign Results in view).
- 5, the first cure as written (axis back to `27 27 27`, OK): the sentence gone from both
  windows, `Status: Ready` on grey (`#f2f2f2`: the card
  `rerun-point-ready-on-grey-after-a-refused-row`, which the user answered `leave`); the first
  row, `Re-run Point`: it ran, `3 of 3 points ran, 0 failed.`, three rows, `Ready` on `Green`.
- 6, the other cure as written (axis `27 27`, the first row refused again, `Run Campaign` in the
  form): a table of two rows, no sentence, `Ready` on `Green`; the first row, `Re-run Point`: ran.

At 1366x768 (`k1_1366.txt`), the same steps with the same readings, and:

- 3, while the point runs again: `Status: Running` on orange, the table `{shard-0001 27 - -}`,
  the line above the table and `Re-run Point` under no window.
- 4: the sentence above the table is whole and under no window, `Re-run Point` and `Close` in
  view. The line over the status bar of the session window (3 text lines, lower edge 763 of 768)
  is partly UNDER Campaign Results there: the reason the sentence is also said above the table
  since issue 1940; the same as for the refusal of a row past the last point.
- 5 and 6: both cures followed to a `Re-run Point` that ran (`Ready` on grey after the form's OK,
  on `Green` after the re-run).

### States beside the item

| state | what it did |
|---|---|
| a second ASE-L session window on the same bench | its bar reads what it read while the first re-runs a point (D1); its own entries are refused as before (row D11 of the 1965 suite, green) |
| a campaign under way | `Re-run Point` is greyed and refused as before (`ase::ui::camp_busy`, unchanged; the 1939 suite green) |
| `Re-run Point` under way | a second press: refused, `Error` and its sentence, `Running` back at the lift (D2b) |
| a run directory or index that cannot be written | pass 1: no write before the run, the run went as it did; pass 2: a read-only index file is refused before the run (rows C6, D10) |
| the point's netlist cannot be written | the re-run raises, the index reads what it read (C4) |
| no display | rows C on `--nogui`; nothing new calls `winfo`, `wm`, `raise` or `focus` (`ase::ui::campres_word_back` asks the `wins` record first and catches) |
| an unsaved edit on the sheet at the refusal of a larger table | not driven; the refusal returns before `ase::ui::route_design` and before a netlist is written, where the refusal of a row past the last point returns |
| an older index file | read as before: no line or column was added; the stopped line is the one issue 1946 wrote |

## Gaps I know of

- Not read in full in this pass: `doc/claude/TEST_LESSONS.md`, the receipt `R7-K-fix.md`,
  `verify7_K.md` and `join7.md`. Read: the three cards, the hard constraints, the comments and
  bodies of the procs changed and of the entries and status procs they call. The suite stands on
  the fixture and helpers of `test_ase_campaign_stop_entries_1965`.
- After a `kill` of xschem the point's simulator is not ours to end any more: it can finish and
  write a results file under a row that reads `-`, stopped. Seen only by reasoning (the stand-in
  of the kill probe sleeps and then writes); not measured with ngspice.
- `Revert` and the viewer refused while a point runs again were not driven (`Load State` was:
  row D2); they pass the same line of `ase::ui::camp_busy`.
- The `Running` of a re-run that raises is given back by `ase::ui::campres_word_back`: rows C4
  and D8 are guards (green before the change too, for the index and the word).
- In the form drive `Load State` > `ngspice_state1` was not pressed (the session `Launch ASE-L`
  opens was used, as in the seventh round's rehearsal).
- Three short bounded `until` waits on a log line ran in the background while a drive ran (a
  `grep` every 2 s); no heavy process ran beside another.
- Point 25 of the rules asks for the registered suites of EVERY file touched on both arms. Run:
  the family the brief names and the five fences. NOT run: the other `test_ase_*` suites that
  load `src/ase_window.tcl` and `src/ase.tcl`. The full regression is the driver's.
- (Repaired in pass 2, see `## Pass 2`: the Campaign Results of another session window on the
  same run directory is painted at the start and at the end of the re-run.)
- The refusal of a larger table was not driven with an unsaved edit on the sheet, with
  something in hand, or with the ASE-L window minimized (it adds no box and no wait; it is said
  where the refusal of a row past the last point is said).

## Findings

None made by this pass that I know of. Met beside the item, not cured:

### F1 (low, older): following the second cure at 1366x768, the Campaign form covers `Re-run Point`

After `Run Campaign` is pressed in the Campaign form (the second cure of the refusal, and of
issue 1965's), the form stands above Campaign Results: at 1920x1080 it covers part of the line
above the table, at 1366x768 also the button `Re-run Point`
(`form/logs/k1_1366.txt`, step 6: `'Re-run Point' pressed (was normal, covered-by(.ase4.camp.btns))`;
the probe presses a covered button, a hand has to move or close the form first). The same on
the unrepaired code by reading (the form is kept in front since the seventh round); not
measured there.

## What the driver must decide

1. **The point is named as stopped in the index file while it runs again** (Open 1 of the issue
   file). Chosen: a `kill` then leaves what an orderly end leaves. The other way: `-` without the
   name. A designer notices it only in a Campaign Results of another session window during the
   re-run (`1 stopped while it ran`) and after a kill.
2. **A point that does not start keeps the seventh round's reading** (failed, exit `-1`, no
   file) although its earlier results file still exists (Open 2). The other way: the earlier row
   put back.
3. **The sentence of the larger table** is new in its first half and keeps the two cures (Open
   3); the card said "the sentence ... this round built for the other row", which would be untrue
   here (the row IS a point of the campaign).
4. **`ase::ui::status_resting` changed**: item R and item W put sentences over the same bar; where
   they lift a sentence during a re-run the word is now `Running`. The join should keep that line.
5. **A table of FEWER points than the campaign still takes a re-run** (Open 4): not on the card.

## Decisions that are the user's

The five of "What the driver must decide" except the fourth; they are Open 1 to 4 of the issue
file, and Open 5 there is the look on the user's own bench.

## What changed that nobody asked for

- `Load State`, `Revert` and the viewer refused while a point runs again now leave the status
  word alone (`Running`) and say their sentence on the line only, as during a campaign; before
  they turned the bar to `Status: Error`. It follows from the card's rule and the brief's
  "refusals said meanwhile leave `Running`".
- The index file's time of writing moves at the START of a re-run too (the line above the table
  shows the time once the point has ended, when the file is written again).
- A script that calls `ase::campaign_rerun` over a larger table now gets an error where it got
  `status done`.
- An entry that works while a point runs again lifts a standing sentence to `Running`, where it
  gave back the word of before the press.

## Pass 2

The second reader's report is `/home/analog/gbs15/driver/verify8_K.md`, the driver's rulings
`/home/analog/gbs15/R8/rulings8_K.md`. Repaired: F1, F2, F3, F5 (rows); papers: F4, F5. Nothing
else was changed. Logs: `/home/analog/gbs15/R8/K/p2/` (the pass-1 files are kept there as
`ase.tcl.pass1`, `ase_window.tcl.pass1`, `suite.pass1.tcl`).

### What is built

**F1, a second session window on the same run directory.** The name of the point stays in the
index file on disk (`ase::campaign_rerun_dash`, unchanged). Core's entry of what is under way
now names the point from the start (`ase::campaign_live_rerun`, called by `ase::campaign_rerun`
right after `ase::campaign_live_begin`, before the index is written), and
`ase::campaign_rerun_live` answers, for a state, which point of its run directory is being run
again and by which session. The two readers ask it through `ase::ui::campres_again_other`:
`ase::ui::campres_run_line` says
`Point 1 of 2 is being run again in another session window (<session>); its row reads - until the point has ended`
where it counted `1 stopped while it ran`. (Corrected in pass 3: I wrote here that
`ase::ui::camp_line_of_table` gives the other window's form `point 1 of 2 — running again`. No
press reaches those lines, and the other window's Campaign form reads `not running` with `Stop`
greyed, during and after, as the reader measured; the lines are out again.)
`ase::ui::campres_others_repaint` paints the Campaign Results of
the other session windows on that run directory when the point starts (in the one repaint
`ase::ui::campres_rerun` schedules) and when core has returned, on every path. Row D11: with no
hand on the second window, during: the sentence and `-`; after a repaint of its own: the same;
after the point: `2 of 2 points ran, 0 failed.` and the new figure. The three procs of the
status-bar rule are untouched.

**F2, a table run with other axes or axis values.** `ase::campaign_rerun_other` compares the
axis columns of the index on disk with the campaign's, and each row's axis values with the
campaign's point of that row (equal as text, or the same number). `ase::campaign_rerun` raises
before anything is written (row C5); `ase::ui::campres_rerun` refuses after the refusal of a
larger table, through `ase::ui::campres_refused` with kind `other`
(`ase::ui::lbl_campres_other`), and `ase::ui::campres_lift` takes it down when the table is one
of the campaign again. Rows D9 (the sentence in both places, nothing ran, the file as it was),
D9b (the first cure right after the refusal), D9c (the other cure right after the refusal), C5b
(`1.0` for `1` runs). What was measured on Before (the pass-1 code, `p2/red/display.out`, and
the reader's `Kv/logs/gopw.p_axis.nogui.out` for the code before the round): the point ran,
`shard-0002 60 0 shard-0002/bench_ase.raw 5` over results simulated at 2; it is said so in the
issue file, item 4 of "What a user did and saw", and is Open 6 there (a card to confirm).

**F3, an index file that cannot be written.** It was small: `ase::campaign_rerun` raises before
the run when the index file exists and is not writable (row C6), and `ase::ui::campres_rerun`
says it first with the menu's words (`ase::ui::lbl_campres_nowrite`: the file's name and "make
that file writable, then press Re-run Point again"; row D10, with the cure followed).

**F5, the rows.** The stand-in simulator of the suite holds a point for as long as the file
`holdpt` is there (a minute at most), and `t_when_point` removes it when the row has read: rows
C1, C2, D1, D2, D2b, D3, D4 and D11 no longer read inside a sleep of 1 to 3 s. That the suite
stops at C3a on a tree without the new proc is left as ruled.

**Papers.** The issue file: items 4 and 5 of "What a user did and saw" and of "What it does
now", the second window's reading, "its status bar" (F5), the Limits sentence of F4 as the
reader words it, a second xschem, the measurement columns; Open 4 narrowed, Open 5 says that
`ngspice_state1` was not loaded, Open 6 (F2 is the user's to confirm), Open 7 (the covered
button at 1366x768: the builder's F1 and the reader's F6, a card, not built); the stamp reads
`open=7`. One more tip-of-the-day question: `rerun-point-other-values-refused`.

### The rows of pass 2 and how each was seen red

Red on the pass-1 code through a share folder that holds the pass-1 `ase.tcl` and
`ase_window.tcl` (`p2/pass1_share/`, `XSCHEM_SHAREDIR`; `p2/red/display.out`:
`6 FAILED (20 passed)`):

| row | red on the pass-1 code |
|---|---|
| C5 | `status done`, one deck handed over, the index changed, `shard-0002 60 0 shard-0002/bench_ase.raw 5` |
| C6 | the point ran (one deck), then `couldn't open "…/index.tsv": permission denied` |
| D9 | not said, the point ran |
| D9c | follows from D9 (no sentence to see) |
| D10 | the point ran, then `couldn't open …` over the bar and above the table |
| D11 | the second window: the earlier line and row during the run; after a repaint `1 of 2 points ran, 0 failed, 1 stopped while it ran (shown as -).`; the same after the point had ended |
| C5b, D9b | green there too (C5b a neighbour that must run; D9b's cure runs where nothing was refused) |

The rows moved to the hold file (C1 to D4) passed on the pass-1 code as before.

### In the user's form (pass 2)

`form/sc/k2.tcl` at 1366x768 (`form/logs/k2_1366.txt`; the method of pass 1, ngspice, bench
`tb_bandgap`, the session `Launch ASE-L` opens; `ngspice_state1` NOT loaded; 1920x1080 not
driven in this pass): a campaign over Temperature `27 40`; the axis edited to `30 50`, OK, the
first row, `Re-run Point`: the sentence
`ase: the table was run with temp=27 at its point 1 and this session's campaign has temp=30 there now, so the table is not this campaign's and its point 1 cannot be run again: …`
above the table (whole, under no window) and over the status bar (4 text lines, partly under
Campaign Results as at pass 1), `Status: Error`, the index file as it was. The first cure (axis
`27 40`, OK): the sentence gone, `Ready` on grey; `Re-run Point`: ran, rows 27 and 40, `Ready` on
`Green`. The other cure (axis `30 50`, refused again, `Run Campaign`): a table over 30 and 50;
`Re-run Point` of its row: ran. The index file made read-only: `Re-run Point` says
`ase: the table's file …/run/k2_1366/campaign/index.tsv cannot be written, so point 1 is not run again (how it ended could not be filed): make that file writable, then press Re-run Point again`
in both places and in the Command window, nothing runs; made writable, `Re-run Point`: ran.
At step 4 and 5 the button `Re-run Point` was covered when the probe pressed it (the session
window after OK, the Campaign form after `Run Campaign`): Open 7 of the issue file.
The second session window (F1) was driven in the suite's row D11 only, not in the user's form.

### What was run after the last change

Each through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private
tests/headless/run_suites.sh`, one at a time, after the last change to a file of the tree
(`p2/green/all.verdicts`: 45 lines, all `PASS`; only this receipt was written after it):

- Own suite: `--nogui` `ALL PASS (10 checks)`, display `ALL PASS (26 checks)`, `--logdir`
  `ALL PASS (26 checks)`.
- The family, checks display / no display: `test_ase_campaign_1462` 177/177,
  `_form_and_close_1966` 25/2, `_form_follows_1940` 44/0, `_gui_1464` 164/78,
  `_relative_include_1929` 38/34, `_says_why_1947` 17/7, `_stop_and_front_1946` 38/18,
  `_stop_entries_1965` 30/9, `_supply_line_1967` 11/6, `_tick_needs_axis_1928` 10/3,
  `_while_running_1939` 22/13, `test_ase_core` 696/696, `test_ase_run_campaign_checks_1932` 25/5,
  `test_ase_run_writes_and_deletes_1968` 30/15, `test_ase_stopped_run_and_exit_1964` 20/15,
  `test_ase_window` 392/72.
- The five fences, checks display / no display: `test_issue_stamp` 102/102,
  `test_home_isolation` 123/123, `test_startup_quiz` 505/420, `test_ase_saved_results_1705`
  92/79, `test_registered_banner_1626` 10/10.
- One probe after that, changing nothing (`p2/axes.tcl`, `p2/axes.out`): a table run over
  `rload`, the campaign over another variable: core raises
  `ase: the campaign's table was run over rload and the campaign is over rx now, so the table is not this campaign's and its point 1 cannot be run again: set the campaign up as it ran, or run the campaign for a new table`,
  no deck handed over, the index as it was; the window's sentence reads
  `ase: the table was run over rload and this session's campaign is over rx now, so the table is not this campaign's and its point 1 cannot be run again: …` with the two cures.

### Gaps I know of (pass 2)

- F2 by rows of the table: a table of FEWER points than the campaign whose rows read the
  campaign's values still takes a re-run (row C3b, Open 4). The ruling says "same count or not";
  I read it as "the check does not depend on the count", since no result is filed under another
  value there. If the driver means every difference of the value LIST, it is one more condition
  in `ase::campaign_rerun_other`.
- (Repaired in pass 3: F2 compares the values as the simulator reads them.)
- A refusal standing above the table of the OTHER session window (a row not selected, …) is
  written over by the repaint at the start and at the end of this window's re-run; its sentence
  over that window's status bar stays.
- A script that runs a point again for a session whose own Campaign Results is open (core
  called directly, rows C) does not repaint that window; only `Re-run Point` does.
- A second xschem on the same run directory reads the name in the file (a Limits line).
- Not driven: the second session window in the user's form (two states of one cell loaded); F2
  with two axes in the windows; `Revert` and the viewer as in pass 1. The "run over another
  axis" form of F2's sentence was seen in a probe (above), not in a row of the suite.
- The line over the status bar of the session window is 4 text lines for F2's sentence at
  1366x768 and partly under Campaign Results there, as the other refusals of `Re-run Point` are;
  above the table it is whole and under no window.
- Not run: the registered `test_ase_*` suites outside the family, as in pass 1.

### What changed that nobody asked for (pass 2)

- The Campaign Results of the other session windows on the same run directory are painted anew
  twice per re-run (their selection is kept; a refusal sentence standing above their table is
  written over).
- A script's `ase::campaign_rerun` over a table run with other values, or over a read-only index
  file, now gets an error before the run where the point ran.
- In `ase::campaign_rerun` the entry of what is under way is made before the index is written
  (it was made after); nothing runs between the two.

### What the driver must decide (pass 2)

1. F2 over a table of fewer points whose rows match (first gap above): kept running.
2. F2's wording: `so the table is not this campaign's and its point K cannot be run again`
   (true also when only the re-run row differs), not "would file the other rows under …".
3. The line of the other session window: `Point K of N is being run again in another session
   window (<session key>); its row reads - until the point has ended`.

## Pass 3

From the reader's closing read of pass 2 (`/home/analog/gbs15/driver/verify8_K.md`, section
`## Closing read of pass 2`) and the driver's three points. Logs: `/home/analog/gbs15/R8/K/p3/`
(the pass-2 files are kept there as `ase.tcl.pass2`, `ase_window.tcl.pass2`, `suite.pass2.tcl`).

### What is built

- **C1.** `ase::campaign_rerun_other` takes two axis values as the same when they read the same,
  or when `ase::stimuli_num <sim> <text>` answers a number for both and `ase::si_cmp` gives 0; a
  cell that is no number to the simulator is compared as text. The `string is double` test and
  Tcl's `==` are gone from it. Rows C5c (`1000` for `1k`: runs), C5d (`8` for `08`: runs), C5e
  (`8` over a table run with `010`: refused, nothing runs); C5 and C5b as they were.
- **C4.** `ase::ui::campres_rerun` notes the run directory of the state it has in hand before the
  run and hands it to `ase::ui::campres_others_repaint` (a second, optional argument), at the
  start and at the end; the session key is no longer asked for it at the end. Row D12: the first
  window closed with `No` at `Save State?` while its point runs again; the second window, with
  no hand on it, then reads `2 of 2 points ran, 0 failed.` and the new figure.
- **C2.** The three lines of pass 2 in `ase::ui::camp_line_of_table` are taken out; the proc is
  byte for byte the one before the round. The receipt's sentence is corrected (above, in
  `## Pass 2`).
- **C3.** Nothing built. In the issue file the line moved from Limits to Open 8, as a choice for
  the user; the stamp reads `open=8`.
- Kept as ruled: a table of fewer points with the campaign's values is not refused; the repaint
  over a refusal sentence of the other window.
- Papers: the issue file's item 4 says how values are compared (`1.0`, `1k`, `08`, `010`), item
  2 names row D12. The quiz bank is NOT changed in this pass (its sentence "a value typed
  another way (1.0 for 1) is the same value" holds).

### The rows of pass 3 and how each was seen red

On the pass-2 code through a share folder with the pass-2 `ase.tcl` and `ase_window.tcl`
(`p3/pass2_share/`, `XSCHEM_SHAREDIR`; `p3/red/display.out`: `4 FAILED (26 passed)`):

| row | red on the pass-2 code |
|---|---|
| C5c | refused: `… was run with rload=1k at its point 1 and the campaign has rload=1000 there now …`, no deck |
| C5d | refused: `… rload=08 … rload=8 …`, no deck |
| C5e | `done`, one deck handed over (Tcl read `010` as eight) |
| D12 | the second window after the point: `Point 1 of 2 is being run again in another session window (glib/bench/ngspice_state1); …`, `-` in the row, while the index file held the new figure |

### What was run after the last change

Each through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private
tests/headless/run_suites.sh`, one at a time, after the last change to a file of the tree
(`p3/green/all.verdicts`: 37 lines, all `PASS`; `p3/green/fences.verdicts`: 4 lines, all `PASS`;
only this receipt was written after them):

- Own suite: `--nogui` `ALL PASS (13 checks)`, display `ALL PASS (30 checks)`, `--logdir`
  `ALL PASS (30 checks)`.
- The family on both arms, checks display / no display: `test_ase_campaign_1462` 177/177,
  `_form_and_close_1966` 25/2, `_form_follows_1940` 44/0, `_gui_1464` 164/78,
  `_relative_include_1929` 38/34, `_says_why_1947` 17/7, `_stop_and_front_1946` 38/18,
  `_stop_entries_1965` 30/9, `_supply_line_1967` 11/6, `_tick_needs_axis_1928` 10/3,
  `_while_running_1939` 22/13, `test_ase_core` 696/696, `test_ase_run_campaign_checks_1932` 25/5,
  `test_ase_run_writes_and_deletes_1968` 30/15, `test_ase_stopped_run_and_exit_1964` 20/15,
  `test_ase_window` 392/72.
- Fences: `test_issue_stamp` on both arms 102/102; on `--nogui` `test_ase_saved_results_1705`
  `ALL PASS (79 checks)`, `test_registered_banner_1626` `ALL PASS (10 checks)`,
  `test_startup_quiz` `ALL PASS (420 checks)`, `test_home_isolation` `ALL PASS (123 checks)`.

### Gaps I know of (pass 3)

- Not driven in the user's form in this pass (the suite's fixture only): the values typed
  another way, the first window closed meanwhile.
- `ase::stimuli_num` is asked with the simulator the caller has (`ase::ui::camp_sim` in the
  window, the `sim` argument in core); a suffix another simulator reads differently is that
  simulator's.
- The four fences other than `test_issue_stamp` were run on the arm without a display only in
  this pass (the quiz bank and the registration lists did not change).

### What the driver must decide (pass 3)

Nothing new. Open 6 (the refusal over other values) and Open 8 (the measurement set, C3) of the
issue file are the user's cards.

