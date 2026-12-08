# Eighth round, join J1: `Re-run Point`, where items K (issue 1985) and W (issue 1983) meet

Written 2026-12-08, about 02:25. Tree: `/home/analog/g8y` on `af4ecc6cf` (items N, K, W, Q, A, R
merged). Probes and logs: `/home/analog/gbs15/R8/J1/`.

Procs changed: `ase::ui::campres_rerun`, `ase::ui::campres_word_back` (in the first commit one
more argument, with a default; the second commit took it out again for one rule, see `## Second
commit` at the end, which is the last state). Nothing else of the product. `ase::ui::line_back`, `ase::ui::line_stands`,
`ase::ui::nocards_show` and `ase::ui::set_status` are untouched.

## What is built

### The red, and what it was

`test_ase_way_home_three_doors_1983` on the display arm of the merged tree: rows R1, R2, R2b, R3,
R4, R5 red (`J1/w1983_before.log`). Two causes, one behind the other.

1. **The suite's stand-in (not the product).** The suite stands in for the campaign and leaves an
   index file whose rows it made by hand: `-` in every cell but the point's name and the exit
   code, the axis cell included. Issue 1985's check (`ase::campaign_rerun_other`, asked by
   `ase::ui::campres_rerun` before the trip of the netlist) reads the axis cells, found
   `myres=-` where the campaign has `myres=1k`, and refused every `Re-run Point` of the suite.
   Shown by a run: `J1/probe_a_fixture.log` (the suite with prints after R1's press) reads
   `rerun_other: values 1 myres - 1k`, the index on disk `shard-0001 - 0 -`, `Status: Error`, and
   issue 1985's sentence over the bar and above the table. A table a real campaign writes has
   the values there, so a user was not refused for this.
2. **The product, behind it.** With the fixture made honest (rows from the product's own
   `ase::campaign_index_row`), R1, R2b, R3 went green and R2, R4, R5 stayed red
   (`J1/w1983_honest1.log`): the point runs, the window goes home, the short form stands above
   the table, but **the way-home sentence is not over the session window's status bar while the
   point runs** (`{0 0 0}` where `{1 1 1}` is expected). In `ase::ui::campres_rerun` item W
   put its sentence up (`ase::ui::camp_left_above_said`) and item K, a few lines further down,
   wrote `Status: Running` (`ase::ui::set_status`); a change of the status takes the line over
   the bar down, so the sentence went before the window was drawn. Each item was right alone;
   merged, a user who pressed `Re-run Point` from inside a block got the run, the window on the
   bench and the words above the table, and nothing over the status bar.

### The repair, in `ase::ui::campres_rerun`

- The word first, the sentence over it, as `ase::ui::camp_run` has them: K's two lines (the note
  of the bar at the press, `Status: Running`) now stand before W's call. Nothing else moved; W's
  call is still after `ase::ui::camp_rerun_mark` and before `ase::ui::campres_front`.
- The reorder alone made a new defect, seen red before it was cured (`J1/w1983_reorder_only.log`,
  row R5b): W's sentence now notes `Running` as the word under it (true while the point runs).
  When the point then ran nothing (a raise out of `ase::campaign_rerun`, or its refusal), the
  reason took that record over (`ase::ui::entry_refused`), and the next entry that worked gave
  `Status: Running` on orange back with nothing running. Cure: `ase::ui::campres_word_back`
  is handed the way-home sentence this entry put up and, while that sentence still stands, lifts
  it by the family's own lift (`ase::ui::status_back`) before the word of the press is written
  back; the reason then notes the word of the press, as item K's row D8 asks. Another sentence
  standing there is left as it is (an entry lifts only what it put up itself). (The second
  commit replaced this lift by the end of the point for every sentence said meanwhile.)

### The suite (`tests/headless/test_ase_way_home_three_doors_1983.tcl`)

- `leaves_index`: rows from `ase::campaign_index_row`, written by `ase::campaign_index_write`.
- Row **I1** (new): the table the stand-in left is one of the session's campaign, asked of
  `ase::campaign_rerun_other` itself, and the first row's axis cell reads the campaign's value.
  Red with the old fixture: the same expression printed in `J1/probe_a_fixture.log`.
- Row **R5b** (new): after a point that did not start, an entry that works lifts the reason:
  the status word and its colour of before the press, neither the reason nor the way-home words
  over the bar. Seen red on the reorder alone (`{Status: Running} 0 ...`), green with the cure.
- No expectation of an existing row was changed. W's rows R1 to R5 are as W wrote them.

### The sweep (comments only)

Item K's fifteen comments labelled `pass 2`, `pass 3`, `PASS 3:` in `src/ase.tcl` and
`src/ase_window.tcl` now cite issue 1985 and say what the code does. Checked: the diff of
`src/ase.tcl` holds no line that is not a comment; in `src/ase_window.tcl` the one code line
touched by the sweep (`ase::ui::campres_others_repaint $key $rdir`) differs in its trailing
comment only. The other `PASS 2` comments of the two files are older issues' or name the passes
of an algorithm; they are left.

`doc/claude/TEST_LESSONS.md` §1 has the lesson (a fixture builds a product file with the
product's own builder; a red that reads `{}` is asked which refusal answered).

### Suites, one at a time, both arms (`J1/suites/verdicts.txt`, logs beside it)

Run after the last change of `src/`, through `run_suites.sh` with `AUDIT_DISPLAY=private`:
every one PASS on `--nogui` and on the display arm, no red to name.

- `test_ase_way_home_three_doors_1983`: `--nogui` ALL PASS (2 checks, 1 `skip:` its rows need a
  display), display ALL PASS (16 checks)
- `test_ase_campaign_rerun_running_dash_1985` (after the sweep): ALL PASS (13 checks) / ALL PASS (30 checks)
- `test_ase_run_says_no_netlist_1984`: ALL PASS (2 checks) / ALL PASS (18 checks)
- the older suites of the place, all PASS on both arms: `test_ase_campaign_stop_entries_1965`,
  `test_ase_run_writes_and_deletes_1968`, `test_ase_campaign_says_why_1947`,
  `test_ase_campaign_while_running_1939`, `test_ase_campaign_form_follows_1940`,
  `test_ase_campaign_stop_and_front_1946`, `test_ase_status_bar_says_it_1948`,
  `test_ase_run_campaign_checks_1932`, `test_ase_recreate_own_window_1933`,
  `test_ase_campaign_1462`, `test_ase_campaign_gui_1464`,
  `test_ase_campaign_relative_include_1929`, `test_ase_campaign_supply_line_1967`,
  `test_ase_cosim_sentence_and_tran_wrap_1949`, `test_ase_number_readers_1941`
- the fences: `test_startup_quiz`, `test_issue_stamp`, `test_home_isolation`,
  `test_ase_saved_results_1705`, `test_registered_banner_1626`: PASS on both arms

With the action log on (`run_suites.sh --logdir`, as the regression's display lane runs):
`test_ase_way_home_three_doors_1983` ALL PASS (16 checks),
`test_ase_campaign_rerun_running_dash_1985` ALL PASS (30 checks). After the papers were written:
`test_issue_stamp`, `test_registered_banner_1626`, `test_home_isolation` on `--nogui` and W's
suite on both arms once more, all PASS (`J1/suites/last_*.log`).

The full regression was not run (the driver's).

### In the user's form (`J1/form/`: `start.sh`, `j1.tcl`, logs `logs/j1_1920.txt`, `logs/j1_1366.txt`, pictures `shots/`)

The user's start line on a scratch workarea (`form/wa`, `src` linked to `/home/analog/g8y/src`),
`HOME` a copy of the settings copy of item W's reader (its simulator entries pointed at
`/home/analog/opx_spike/bin/ngspice_v54`, `num_threads=2`: the log reads `simulator threads: 2`),
a private Xvfb with openbox, the harness of `/home/analog/gbs15/R8/W/uf` copied. Tools >
`Launch ASE-L`, `Load State` > `ngspice_state1`, a run directory under `form/run/`, Simulation >
`Campaign…`, a Temperature axis `27 27`, `Run Campaign`, `Results…`; then a resistor placed on
the bench (in memory), `e` on `x1`, the bench's autosave file made read-only, the first row,
`Re-run Point`. At 1920x1080:

- **While the point runs again** (step 3): `Status: Running` on orange; over the status bar, in
  view, on 5 lines, `ase: this window is left on 'tb_bandgap.sch', above the sheet you were on:
  it was not taken back down into 'x1'. ... File > Save first, or make that file and its folder
  writable, then go down again. ... The netlist was written, of the sheet as it is on screen.`;
  above the table `File > Save first (autosave file not writable): the schematic window is left
  on 'tb_bandgap.sch', not back in 'x1'. Point 1 of 2 is being run again; to stop it pick
  Simulation > Stop in the session window, or press Stop in Simulation > Campaign…`; the row
  `shard-0001 27 - -`, the index file the same with the point named as stopped while it ran; the
  form's line `point 1 of 2 — running again`; the schematic window on `tb_bandgap.sch`, level 0,
  with the edit and its `*`.
- **After**: `Status: Ready` on Green; the way-home sentence is down (the line over the bar is
  issue 1938's notice of a netlist without its cards, which is true of this sheet); above the
  table `The run written ...: 2 of 2 points ran, 0 failed.`; the row has its result again; the
  window stays on the bench.
- **The form's values not the table's** (step 4: the axis edited to `30 50`, OK, down into `x1`
  again, the first row, `Re-run Point`): refused before anything is written or moved. The
  schematic window **stays in the block** (level 1); `Status: Error` on red; issue 1985's
  sentence over the status bar (4 lines, in view) and whole above the table (`ase: the table was
  run with temp=27 at its point 1 and this session's campaign has temp=30 there now, ...` with
  both cures); the index file as it was. Nothing of item W stands: no trip was made, so no
  way-home sentence is due, and the one of the run before went down with that point's end.
- **Its first cure followed** (step 5: the axis back to `27 27`, OK): the sentence goes from
  both windows, `Status: Ready`; `Re-run Point` again from inside the block runs as in step 3.

At 1366x768 the same words and states; see F1 for where the line over the bar lies there.

## Gaps I know of

- Not driven with the road that ends on the bench: a point that does not start by issue 1968's
  own path (its folder cannot be written; `ase::ui::camp_nostart_show`). Read in the code: the
  status rule's `ase::ui::set_status` takes the way-home sentence down before the reason is said.
  The suite's R5 and R5b drive a raise out of `ase::campaign_rerun`, which is the other path.
- Not driven: a second session window on the same run directory during a `Re-run Point` pressed
  from inside a block (K's row D11 and W's rows each drive half). Read in the code: the other
  window's line is K's `Point k of n is being run again in another session window`; the way-home
  words are the pressing session's only.
- Not driven: a refusal said meanwhile over the way-home sentence (a second `Re-run Point`, `Load
  State`) and then a point that raises. Read in the code: the refusal takes the sentence's place
  as every refusal over a refusal does, `ase::ui::camp_busy_lift` takes it down at the point's
  end, and `ase::ui::campres_word_back` then finds nothing of its own to lift. A sentence of
  another entry said meanwhile (not a busy refusal) is F2.
- Not driven: `Export for Optimizer`'s way-home sentence left standing and then issue 1985's
  refusal over it (read: the refusal notes that sentence as the line under it, and its lift asks
  that sentence's own record through `ase::ui::line_back`).
- The product's wrong state before the repair was shown by the suite with the honest fixture
  (`J1/w1983_honest1.log`), not by a drive of the unrepaired tree in the user's form.
- The issue files of 1983 and 1985 were not edited; what they say of `Re-run Point` is what the
  product does again.

## Findings

### F1 (low, item W's, not made by the join) At 1366x768 the way-home sentence over the status bar is behind the session's own windows while the point runs

`logs/j1_1366.txt`, step 3: the line is up (5 lines) but `UNDER: .ase4.camp 'Campaign' covers
943x90 of 1047x106 ; .ase4.campres 'Campaign Results' covers 667x81 of 1047x106` with the
user's window places; Campaign Results stays in front while its point runs (the ruling of issue
1965). The short form above the table is in view there (`(ok)`), which is what W's second pass
built it for. The same lies in W's own copy by its construction; nothing was changed for it.

### F2 (low, item K's alone, the same on K's own copy) A sentence said during a re-run, then a point that raises, gives `Running` back with nothing running

Driven on the merged tree with the ordinary trip, so no way-home sentence is in it
(`J1/probe_b_f2.tcl`, `J1/probe_b_f2.log`), and the same on `/home/analog/g8k`
(`J1/probe_b_f2_on_g8k.log`): a refusal of issue 1940's entries said while the point runs notes
`Status: Running`; the point then raises, the reason takes that record over
(`ase::ui::entry_refused`), and the entry that next works writes `Status: Running` on orange and
no line, with nothing running. The log's last line: `after the lift: Status: Running bg=orange`.
The join's lift is for the way-home sentence alone (an entry lifts only what it put up), so this
is named and not repaired here.

## What the driver must decide

1. Whether F2 is taken into a later pass of item K (in `ase::ui::campres_word_back`: a sentence
   of the family that stands with `Running` noted under it gets the word of the press noted
   instead), or left.
2. Whether F1 wants more than W's short form (the session window brought above the form and
   Campaign Results at 1366x768 would cover the live Stop the ruling of issue 1965 keeps in reach).
3. The look step of items K and W at `Re-run Point` can be rehearsed with `J1/form/j1.tcl` as it
   stands (both screen sizes ran clean, `DONE`, exit 0).

## Second commit

Written 2026-12-08, about 02:45, on top of `9b3aec151`, on the coordinator's three points: F2
repaired, the two paths that were only read driven and given rows, F1 not built (it is a card).

Procs changed: `ase::ui::campres_word_back` (its argument list is `{key tok}` again, as item K
wrote it), `ase::ui::campres_rerun` (item W's call reads as W wrote it again; the two calls of
`ase::ui::campres_word_back` hand on nothing more). Against `af4ecc6cf` the product now differs
in two things only: the order in `ase::ui::campres_rerun` (the word, then the sentence) and one
line in `ase::ui::campres_word_back`.

### What is built

**F2 repaired: after the point has ended no lift writes `Running`.** Cause: a sentence put up
while the point runs notes the `Status: Running` it stands over, and that record is good only
while the point runs. A point that ran ends with a change of the status
(`ase::ui::set_status`, the rule of issues 1965 and 1968), which takes the line down and spends
every such record. A point that ran NOTHING (a raise out of `ase::campaign_rerun`, or its
refusal) wrote the word of the press back on the bar directly and left the line standing: the
reason said next took the record over (`ase::ui::entry_refused`) and the entry that next worked
wrote `Running`. Repair, one line: `ase::ui::campres_word_back` ends the point as every run
ends (`ase::ui::set_status $key idle`: the line down, the notices asked again) before it writes
the word of the press. So the word that goes back is the one the bar showed before the press
(a point that ran nothing) or the table's (a point that ran), and never `Running`.

This is one rule for every sentence said meanwhile, so the first commit's own lift of the
way-home sentence (its third argument) is taken out again: row R5b holds as before, by this
rule. It also covers what F2's steps do not reach (read, not driven): a refusal of issue 1933's
entries said meanwhile (Netlist > Recreate refused while the point runs) noted `Running` in its
own record, came back under the reason, and its entry's next success would have written
`Running`; with the line down that record is spent too.

**Rows.**

- `test_ase_campaign_rerun_running_dash_1985`, row **D8b** (the steps of F2 with the product's
  own re-run and the suite's simulator): another entry's failure said while the point runs
  (Error and its sentence; lifted meanwhile: Running on orange, as D2b; said again); the index
  file made read-only while the simulator runs, so the point ends in a raise; the reason with
  Error; an entry that works lifts it: the status of before the press and no sentence. **Red
  on `9b3aec151`** (`J1/k1985_d8b_red.log`: `... 1 1 0 {Status: Running} {}` where
  `... 1 1 1 {Status: Ready} {}` is expected), green with the repair. The row then runs the
  point once more so the rows after it find the table and the bar as D8 left them.
- `test_ase_way_home_three_doors_1983`, with the product's own `ase::campaign_rerun` on the road
  that ends on the bench (two new modes of the stand-in, `own` and `product`; a simulator stand-in
  that is held while the rows read):
  - **J1**: `Re-run Point` from inside the block, a point that runs: while the simulator runs
    `Status: Running` on orange, the way-home sentence over the bar, its short form in front of
    the point's line above the table, the row and the index on disk read `-`, the window on the
    bench; after it Ready on green, no way-home words, the exit code back.
  - **J2**: the second session window on the same run directory, its Campaign Results open, no
    hand on it: while the simulator runs `Point 1 of 2 is being run again in another session
    window (...)` and `-` in its row, nothing over its status bar, its status word as it was;
    after it the table's own line and the exit code.
  - **R6**, **R6b**: issue 1968's point that does not start (its own folder read-only, its files
    writable), pressed from inside the block: at the start of the re-run the way-home words
    stood above the table and over the bar; after it both lines say `ase: point shard-0001 of
    the campaign did not start: the run directory ... cannot be written: make it writable, or
    set another in ...`, nothing of the way-home words or of the point being run again, `Status:
    Error` on red (the table's: the point reads as failed), the window on the bench with the
    edit and its `*`; an entry that then works lifts the reason and the status stays the table's
    Error on red.
  - How they were seen red: on the tree before the join (`src/ase_window.tcl` of `af4ecc6cf`
    put in place for one run and put back, `J1/c2_w1983_on_af4ecc6cf.log`) **J1 and R6 are red**
    (the sentence is not over the bar: `{0 0 0}`), with R2, R4, R5; J2 and R6b are green there
    and on `9b3aec151` (they hold what was only read; they were not seen red).
  - A fixture lesson of this pass is in `doc/claude/TEST_LESSONS.md` §1 (a stand-in that reads
    the windows before it hands on to the product runs the event loop, and with it the repaint
    the press had queued for the point's start: J2 was red for that, once, in my first cut).

**In the user's form** (`J1/form/j2.tcl`, log `J1/form/logs/j2_1920.txt`, pictures
`J1/form/shots/j2_1920_*.png`; 1920x1080; the first run's log, in which my script read the
second window's bar by a wrong name, is kept as `logs/j2_1920_first.txt`). The start line, a
campaign of two points, the saved state opened as a second session window and set to the same
run directory, its Campaign form and `Results…`; the bench edited, `e` on `x1`, the autosave
file read-only:

- (b) `Re-run Point` in the first window. While the point runs: first window `Status: Running`
  on orange, the way-home sentence over its bar (5 lines, in view), the short form above its
  table, row `shard-0001 27 - -`; **second window** `Status: Ready` as before, no line over its
  bar, above its table `Point 1 of 2 is being run again in another session window
  (sky130_tests_ase/tb_bandgap/(unsaved)); its row reads - until the point has ended`, row
  `shard-0001 27 - -`; the schematic window on `tb_bandgap.sch`, level 0. After: both tables
  `2 of 2 points ran, 0 failed.` with the result; the second window's bar untouched.
- (a) the folder of point 1 made read-only (its 7 files writable), down into `x1` again,
  `Re-run Point`: `Status: Error` on red; over the bar (3 lines, in view) and above the table
  `ase: point shard-0001 of the campaign did not start: the run directory .../campaign/shard-0001
  cannot be written: make it writable, or set another in Setup > Run Directory…`; row
  `shard-0001 27 -1 -`; the schematic window on the bench, level 0, with the edit and its `*`;
  nothing of the way-home words in either window; the second window's table `1 of 2 points
  ran, 1 failed.`. The cure followed (the folder writable, `Re-run Point` again from inside the
  block): `Status: Ready` on Green, `2 of 2 points ran, 0 failed.` in both tables.

### Suites, one at a time, both arms (`J1/suites2/verdicts.txt`, logs beside it)

Run after the last change of `src/` and of the suites, through `run_suites.sh` with
`AUDIT_DISPLAY=private`: every one PASS on `--nogui` and on the display arm, no red to name.

- `test_ase_campaign_rerun_running_dash_1985`: `--nogui` ALL PASS (13 checks, 1 `skip:` its D
  rows need a display), display ALL PASS (31 checks)
- `test_ase_way_home_three_doors_1983`: ALL PASS (2 checks, 1 `skip:`) / ALL PASS (20 checks)
- `test_ase_run_says_no_netlist_1984`: ALL PASS (2 checks) / ALL PASS (18 checks)
- `test_ase_campaign_stop_entries_1965`: ALL PASS (9 checks) / ALL PASS (30 checks)
- `test_ase_run_writes_and_deletes_1968`: ALL PASS (15 checks) / ALL PASS (30 checks)
- the fences `test_issue_stamp`, `test_startup_quiz`, `test_home_isolation`,
  `test_ase_saved_results_1705`, `test_registered_banner_1626`: PASS on both arms
- also PASS on both arms: `test_ase_campaign_says_why_1947`,
  `test_ase_campaign_while_running_1939`, `test_ase_campaign_form_follows_1940`,
  `test_ase_campaign_stop_and_front_1946`, `test_ase_status_bar_says_it_1948`,
  `test_ase_run_campaign_checks_1932`, `test_ase_recreate_own_window_1933`,
  `test_ase_campaign_gui_1464`
- with the action log on (`--logdir`): `test_ase_way_home_three_doors_1983` ALL PASS (20
  checks), `test_ase_campaign_rerun_running_dash_1985` ALL PASS (31 checks)

The full regression was not run (the driver's).

### Gaps I know of (second commit)

- Not driven: a refusal of issue 1933's entries said meanwhile and then a point that raises
  (read: covered by the same line; see above). D8b drives issue 1940's way.
- Not driven at 1366x768 in this pass (no line or form was added; the first commit's drive is
  `logs/j1_1366.txt`).
- R6 and R6b were not seen red on any tree but through the sentence at the start (R6 on
  `af4ecc6cf`); what they read after the press held already on `9b3aec151`.
- The issue files of 1983 and 1985 are not edited.

### Findings (second commit)

### F3 (low, item W's design and the coordinator's wording, as built) In the path of a point that does not start the way-home words are never seen

They go up and come down within the one press (a point that does not start has no wait, so the
window is not drawn in between), and afterwards nothing in view says the schematic window was
left on the bench: the reason of the point stands there, as asked. The way-home sentence is in
the Command window (`j2_1920.txt`, step 4, `Command window since the press`). The same holds
for a raise (row R5).

### F4 (low, older than this round, beside the item) A point whose folder holds no file and cannot be written says a bare Tcl sentence

Met while building R6: with the point's folder read-only and EMPTY, `Re-run Point` says
`couldn't open ".../campaign/shard-0001/bench.spice": permission denied` over the bar and above
the table, with no cure named: the netlist's own write raises before issue 1968's check of the
folder is reached (the same raise as item K's row D8 drives by a read-only file). With the
point's files in the folder issue 1968's sentence with its cure is said (R6). To see it: R6
with `file mkdir` of a new folder and no run before it.

### What the driver must decide (second commit)

1. F1 is a card, not built (the coordinator's ruling).
2. F3: whether a point that does not start, pressed from inside a block, should keep the
   way-home words somewhere in view (for example in front of the reason above the table), or
   stay as asked.
3. F4: whether the raise of the point's own netlist write gets issue 1968's sentence and cure.

