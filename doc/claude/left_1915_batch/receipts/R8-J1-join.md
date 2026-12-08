# Eighth round, join J1: `Re-run Point`, where items K (issue 1985) and W (issue 1983) meet

Written 2026-12-08, about 02:25. Tree: `/home/analog/g8y` on `af4ecc6cf` (items N, K, W, Q, A, R
merged). Probes and logs: `/home/analog/gbs15/R8/J1/`.

Procs changed: `ase::ui::campres_rerun`, `ase::ui::campres_word_back` (one more argument, with a
default). Nothing else of the product. `ase::ui::line_back`, `ase::ui::line_stands`,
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
  standing there is left as it is (an entry lifts only what it put up itself).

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
