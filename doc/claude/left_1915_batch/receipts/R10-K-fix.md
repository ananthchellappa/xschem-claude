# R10, item K: the campaign's table: an axis called `exit`, a measurement's name given to another thing, a point folder's own sentence, `ase:` once (issues 2055 to 2058)

Builder of item K of the tenth round, 2026-12-09, in `/home/analog/g10k` (a linked worktree, detached at
`70c93099c`). Nothing committed. Probes, logs and pictures: `/home/analog/gbs15/R10/K/`. The four cards the user
chose (`/home/analog/gbs15/R10/chosen10.md`): `look` (2055), `hold` (2056), `own` (2057), `once` (2058). All four
numbers are used. Time by `date`: 08:37 to 09:45 of the 130 minutes given; 120 seconds of it were waits on the
machine's load (two sleeps of the guard). A repair pass followed the second reading (10:44 to 11:15, section
`## Repair pass`: the rule for folders with no record was turned, a measurement made of another follows the one
it names, one sentence per press); the procs below, `## Cards` and `## Join with W, J and the others` are the
last state. A second repair pass followed the closing read (11:38 to 12:03, section `## Second repair pass`: a
spectrum follows the Resample rows in front of it, the follower of names reads the fields' text and leaves out
where no measurement can stand, one judgement per measurement and record). A last small pass took one part
of that back out (12:22 to 12:26, `## Last pass`: a name inside `v( )` or `i( )` is followed again). The ninth
round's card `table-of-fewer-points-than-the-campaign-takes-a-rerun` was left by the
user and is unchanged (row K6 of `test_ase_rerun_point_keeps_rows_2017` still passes).

## Procs and C functions changed or added (full names)

(The last state, after the second repair pass; against the code before the item.)

No C function. No proc of `src/ase_window.tcl`, `src/xschem.tcl` or any other file of `src/` but these:

`src/ase.tcl`, CHANGED:
- `ase::rundir_write_why` (2057: for a state that carries a campaign point the folder is "the point's folder" and
  the second cure is left off; for every other state the text is byte for byte what it was)
- `ase::campaign_index_row` (2056: a measurement's cell is read only when the point's record holds that name with
  the row's definition, every measurement the row names is the same too, and for a producer row the Resample
  rows in front of it are the record's; a folder with no record is read as before)
- `ase::campaign_index_stopped_of`, `ase::campaign_stop_note`, `ase::campaign_index_same_points`,
  `ase::campaign_index_unstarted`, `ase::campaign_index_exits`, `ase::campaign_rerun_undash`,
  `ase::campaign_rerun_other` (2055: the exit column by its place, through `ase::campaign_index_exit_col`)
- `ase::campaign_step` (2058: the two `did not start` lines carry the reason without its own `ase: `; 2056: the
  point's record is written once its simulator has been started)
- `ase::campaign_rerun` (2056: a press that started nothing takes the other rows from the table's text as it was;
  after the table is written, one sentence when cells of other rows read `-` for a changed definition)

`src/ase.tcl`, ADDED:
- `ase::campaign_index_exit_col {hdr {naxes {}}}` (2055)
- `ase::campaign_reason_bare {why}` (2058)
- `ase::campaign_meas_def {row}`, `ase::campaign_point_defs_name {}`, `ase::campaign_point_defs_text {state}`,
  `ase::campaign_point_defs_write {state idx}`, `ase::campaign_point_defs {state idx}` (2056)
- in the repair pass: `ase::campaign_point_def_how`, `ase::campaign_changed_line`,
  `ase::campaign_index_rows_was {sim state was}` (2056)
- in the second repair pass: `ase::campaign_point_def_table {defs rows sim}`, `ase::campaign_meas_def_words
  {def}`, `ase::campaign_def_kind_is {sim def what}`, `ase::campaign_point_def_made {defs row}`, the namespace
  variables `ase::campaign_def_memo` and `ase::campaign_def_judged`; and the two procs of the repair pass now
  read `ase::campaign_point_def_how {defs row rows {sim {}}}` (the fourth argument was `seen`, used by its own
  recursion alone) and `ase::campaign_changed_line {k {made 1}}` (2056)

REMOVED in the repair pass (the first cut had added them; they were never committed):
`ase::campaign_point_def_same {defs row}` (its place is taken by `ase::campaign_point_def_how`),
`ase::campaign_undefined_line {k}` and `ase::campaign_points_undefined {state ids}` (the sentence about folders
with no record is gone with its rule).

`src/startup_quiz_bank.tcl`: `rerun-point-empty-folder-names-cure` corrected (its explanation named the second
cure); `campaign-axis-may-be-called-exit` and `campaign-value-only-under-its-own-meaning` added under the new
topic `Campaign table` (the second reworded in both repair passes).

`tests/headless/campaign_point_fixture_2016.tcl` (the fixture of the 2016, 2017 and 2055 to 2058 suites): the
stand-in simulator writes a third measurement name, `vthree`, only while the file `meas3` is there.

No argument list of an existing proc changed (COMMON point 26).

## What is built

All four cards. Tcl only (`src/ase.tcl`, the quiz bank); the binary is unchanged.

### "Today", measured first on the unrepaired code

The unrepaired code is a copy of `src/` made before the first change (`/home/analog/gbs15/R10/K/pre_src`, run
with `XSCHEM_SHAREDIR`; the change is Tcl only, so the binary is the same). Every card's `Today` is as the card
says:

- **2055**: an axis called `exit`, two points, `Re-run Point` with nothing changed: refused. A script reads
  `ase: the campaign's table was run with = at its point 1 and the campaign has =1 there now, …`; the window
  says `ase: the table was run with = at its point 1 and this session's campaign has =1 there now, so the table is
  not this campaign's and its point 1 cannot be run again: …` over the status bar and above the table under
  `Status: Error` on red (stand-in: `logs/test_ase_campaign_axis_any_name_2055.{nogui,gui}.pre.log`; in the user's
  form with ngspice: `reh/logs/K1pre.txt`).
- **2056**: the row not run again shows the earlier value under the new meaning (stand-in: `shard-0002 … - 5`;
  in the user's form: `1.15874e+00`, the AVERAGE of `v(vbg)`, under a `vbg` that had been made a Maximum, whose
  true figure is `1.27211e+00`: `reh/logs/K2pre.txt`).
- **2057**: `… the run directory <…>/campaign/shard-0001 cannot be written: make it writable, or set another in
  Setup > Run Directory…`.
- **2058**: `ase: campaign shard-0001 did not start: ase: the run directory …` and
  `ase: campaign shard-0001 did not start: ase: REFUSED — The file … is not marked as a program you can run. …`.

### 2055: the cause, and the names that do the same (measured first, well inside the brief's 30 minutes; the cure is confined to where the table is read)

The table's header is `shard`, one column per axis, `exit`, `raw`, one per enabled measurement. Every reader
of the table in core asked for "the first column called `exit`" (`lsearch -exact $hdr exit`): with an axis of
that name it is the axis column. `ase::campaign_rerun_other` then read the table's axes as none and the
campaign's as none, and compared a row's axis values (none) with the campaign's (one): the untrue sentence.
The same lookup made `ase::campaign_index_exits` take axis values for exit codes, `ase::campaign_index_stopped_of`
drop the name of a stopped point, and `ase::campaign_stop_note` write `-` over the stopped point's axis value.

Names looked into (`today_2055.tcl`, logs `today_2055.pre.log`, `today_2055.post.log`): `rload`, `exit`, `raw`,
`shard`, `set`, `list`, `name`, `point`, `a b`, `x[1]`, `$v`, `a.b`, `-`, `#x`, a name with a tab, `EXIT`, no
name (refused by the form's own check), and a MEASUREMENT called `exit`, `raw`, `shard` or like the axis. **Only
the axis called `exit` failed**; as one of two axes it fails first and last. One cause, cured for the family:
`ase::campaign_index_exit_col` gives the place of the exit column (behind the campaign's axes when the header
reads `exit raw` there; else the first `exit` that `raw` follows, which is what the window's own
`ase::ui::campres_exit_col` reads), and every reader asks it. No `lsearch … exit` is left in `src/ase.tcl`. The
file's text is unchanged, so a table written before takes the re-run.

### 2056: a value only under the definition its point was run with

Each point's folder holds a new small file, `measurements.defs`: a comment line, then per enabled measurement
its name (folded to lower case, as the measurement file's names are) and its definition (the measurement's row
without `name` and `enabled`, without the keys that hold nothing, keys in order). `ase::campaign_step` writes it
when the point's simulator has been started (after `ase::run_deck` has returned, so a point that did not start
keeps the file that belongs to the results still in its folder). `ase::campaign_index_row` reads a measurement's
cell only when the folder's file holds that name with the row's definition; otherwise `-`. Exit code and results
file are untouched.

The family of names: a measurement's name is a vector of the simulator, so `ase::meas_verdict` takes only
letters, digits and underscores and refuses a second row of a name (the first row keeps it). A name that is a
word of the table (`exit`, `raw`) is held by row A7 of the 2055 suite; a name in other letters' case is the same
name (row M5); two rows of one name written by hand: the first column holds the value, the second reads `-`
(row M12; before, the first one's value stood in both).

A folder with no such file (every campaign run before this change) is read as it was before the item: its
cells are those its own measurement file holds under each name, which for an old campaign's table are the cells
the file held, so `Re-run Point` leaves the other rows of an old table byte for byte what they were, and
nothing is said. (The first cut dashed such rows and said a sentence; the ruling on the second reading turned
it: `## Repair pass`, RP1, card `Confirm K-C1`.) A measurement made of another follows the one it names (RP2),
and a press that leaves cells at `-` for a changed definition says one sentence in the Command window (RP3).

Independent figures: the rows of `test_ase_campaign_meas_meaning_2056` read each point's own measurement file
and definitions file with the suite's own reader; in the user's form the three figures of card K2 are those a
Python reader of the results files gives (`reh/indep.py`: point 1 max 1.34623e+00 avg 1.16865e+00, point 2 max
1.27211e+00 avg 1.15874e+00; the table: 1.16865e+00 and 1.15874e+00 as averages, then 1.34623e+00, `-`, then
1.27211e+00).

### 2057: a point's folder has its own sentence

`ase::rundir_write_why` makes every sentence about a run directory from what the disk shows. A point runs with a
state that names its own folder as the run directory and carries the point (`ase::campaign_shard_state`); for
such a state (`ase::campaign_get $state point`) the folder is called `the point's folder` and the second cure is
left off, in all five shapes (cannot be written; not there and cannot be made; a link that leads nowhere; a
file in its place; the point's netlist file read-only). For every other state the text is byte for byte the
earlier one (`test_ase_run_writes_and_deletes_1968`, `test_ase_status_bar_says_it_1948`, `test_ase_rundir_1704`
pass unchanged but for the one point line of 1968). One place serves both doors of a point (the netlist's own
write in `ase::campaign_step` and the check in `ase::run_deck`).

The cure followed right after the failure (rows P1b, P3, D1b; card K3 as typed): the folder made writable,
`Re-run Point` pressed again with the windows as they stood: the point runs in the same run directory, `Ready`
on green, the table holds every point.

The session's own run directory keeps both cures (row P5, P6b; in the user's form, `reh/logs/O1.txt`: the run
directory made read-only after it was set, `Run Campaign`: `ase: the run directory …/run cannot be written:
make it writable, or set another in Setup > Run Directory…` over the status bar, in view, and as the form's
note).

### 2058: `ase:` once

`ase::campaign_step` says the line at two places; both now carry the reason through `ase::campaign_reason_bare`
(the reason's own leading `ase: ` left off). The record the windows read (`ase::campaign_nostart`) keeps the
reason as raised, so the lines in view are unchanged (row O6). What reads the line: no suite and no proc matched
`did not start: ase:` (grep of `tests/` and `src/`); `test_ase_campaign_1462` and `test_ase_number_readers_1941`
count lines with `did not start` and hold. In the action log the line is a comment (`#! ase: campaign
shard-0001 did not start: …`; `alog/Xschem.log`), as the sentence of 2056 is (`#= ase: 1 other point of the campaign ran before …`):
a replay runs nothing for either.

### The rows, and how each was seen red

Every red was taken through `tests/headless/run_suites.sh` against the Tcl before
(`XSCHEM_SHAREDIR=/home/analog/gbs15/R10/K/pre_src`; `suite.sh <arm> pre <suite>`; records
`logs/<suite>.<arm>.pre.log`).

- `test_ase_campaign_axis_any_name_2055`: without a display A1 A2 A2b A3 (first) A3 (last) A4 A5 A7 red; A6 (the
  other names) and A8 (the file's text) are guards, green before. With a display D2 red (the window's untrue
  sentence), D1 a guard.
- `test_ase_campaign_meas_meaning_2056` (the first cut's rows; the repair pass turned M6 and added M13a to M18:
  `## Repair pass`): M1 M2 M4 M6 M7 M8 M9 M10 M11 M12 red; M3 and M5 guards. D1 red with a
  display. M11 (a definitions file made read-only) was also seen red on this change's own first cut, before its
  guard was written (`logs/red.2056.M11-M6.before-guard.nogui.log`: the folder held the earlier definition beside
  the new value).
- `test_ase_campaign_point_folder_sentence_2057`: P1 P2 P3 P4 P6 red; P1b (the cure), P5 and P6b (the session's
  sentences) guards. D1 red with a display, D1b a guard.
- `test_ase_campaign_nostart_ase_once_2058`: O1 O2 O3 O4 red; at O5 the suite raises on the code before (the
  helper is not there), so O6 is not reached there.
- Rows of other suites moved to the new sentence: `test_ase_rerun_point_empty_folder_2016` (C1 C2 C3 C4 C5 C6 D1
  D3), `test_ase_run_writes_and_deletes_1968` (W8's line), `test_ase_way_home_three_doors_1983` (R6),
  `test_ase_rerun_point_bench_words_2018` (B2), `test_ase_campaign_rerun_running_dash_1985` (C4, D8).

No row waits a fixed time as a proof: the suites poll with a bound (`t_until`, `t_when_point`); `t_when_point`
takes its record (`::t_pressed`) only when its script has returned, and it is re-armed by `after` only while
that record is empty and the stand-in has not been handed a point, so its next round cannot overtake a script
under way (read, not tried with copies side by side).

### The user's form (the cards' own lines, as typed, at 1366x768)

`reh/typed.sh` (after item J's): the card's terminal lines run verbatim by a shell whose HOME is a throwaway
copy of the user's settings (their key set, the Tip of the day on, `.spiceinit` with `set num_threads=2`),
xschem through the tree's `gated_xschem.sh` on a private display under openbox; nothing is added to the start
line (the steps are pressed by `reh/cards.tcl`, sourced from the HOME's `~/.xschem/colors`). Real ngspice (the
copy `/home/analog/gbs15/R9/simbin/ngspice`), one point at a time, about 11 s a point. Records `reh/logs/K1.txt`,
`K2.txt`, `K3.txt`, `C1.txt`, `O1.txt`, and on the code before `K1pre.txt`, `K2pre.txt`; pictures `reh/shots/`.
After every run: no recent list, no `~/.xschem/simulations`, `~/.xschem/geometry` written (the window's place),
`git status` of the tree's `sky130A` empty, no autosave file, no `untitled` file, the workarea removed by the
card's `rm -r`.

Where each sentence is read at 1366x768 (measured, `K3.txt`, picture `reh/shots/K3_nostart.png`): the line above
the table of Campaign Results is in view, on three lines; the line over the status bar of the session window is
there and lies under the Campaign form and Campaign Results; the Command window lies under every other window
and comes to the front with Alt+F5 pressed in the schematic window (the user's key set).

### States beside the item that were driven, and what each did

- **A second session of the same bench on the same run directory, with its own measurements** (row M10): the
  table is written by the session that ran a point last; a value stands only where that session's definition is
  the one the point ran with. Before: the other session's value under this session's meaning.
- **A second session window** while a point does not start: nothing over its status bar (row D2 of the 2016
  suite, with the new sentence).
- **A campaign stopped while a point runs**, over an axis called `exit` (row A5): the stopped point keeps its
  axis value and its name. The stop rows of `test_ase_campaign_stop_and_front_1946` pass.
- **A point being run again** (rows K1, D1 of the 2017 suite, held): its row reads `-` meanwhile; its definitions
  are written when its simulator has started.
- **A point that did not start after a change of definition** (row M8): its folder keeps the results and the
  definitions of the run before.
- **From inside a block with the bench edited above** (`test_ase_rerun_point_bench_words_2018` B2, the new
  sentence behind the way-home words): passes.
- **A run directory that cannot be written** (`O1.txt`): the session's sentence with both cures.
- **A table and folders written before the change**: 2055 row A8 (the same text); 2056 rows M6, M13a, M13b,
  card K-C1, and once a copy of a campaign really written by the Before tree (`reh/logs/OLD.txt`).
- **The Measurements form opened and confirmed with nothing changed** (`C1.txt`, step 1a): no change of meaning,
  the other row keeps its value.
- **No display**: every suite on `--nogui`. The new code calls no window command.
- **The action log on**: the four suites once with `--logdir`; the sentences are comment lines there.
- Not applicable: this change adds no wait, no busy mark, no box, no form line and writes no sheet, so tabs,
  windows one level down, a symbol in hand and the autosave are not on its path.

### Lessons for `doc/claude/TEST_LESSONS.md` (not written there: several items would meet in that file)

- A block added to a long proc must not reuse a short variable name of the proc (`foreach r …` in
  `ase::campaign_rerun` overwrote the step's answer `r`, read forty lines further down; every re-run raised
  `key "exit" not known in dictionary`). Read the rest of the proc for the names you loop over.
- A file written as one Tcl list per line reads back as ONE flat list (a newline is a blank to the list
  reader): read it as `foreach {name definition}`, not as a list of pairs.
- A row that makes a file read-only to try a guard must first say its own red when the file is not there at
  all (the code before): `file attributes` on a missing file raises and ends the suite before the rows behind.

### Tip-of-the-day questions

Topic `Campaign table` (new; two questions): `campaign-axis-may-be-called-exit` (true/false, FALSE: a myth),
`campaign-value-only-under-its-own-meaning` (multiple choice). `rerun-point-empty-folder-names-cure` (topic
`ASE-L Re-run Point`) corrected: its explanation named the second cure. No question for 2058 (the look of one
line). `info complete` of the bank: 1.

### What changed that nobody asked for (against the Tcl before)

1. **A campaign folder written before this change** keeps its cells (the ruled rule; the first cut dashed them):
   card K-C1. Over such folders a changed definition is not seen, as before the item.
2. **The folder's name in the sentence, "the point's folder"**, and the second cure left off in every sentence
   said of a point, the read-only netlist file's included (card K-C2).
3. **One new file in every point's folder**, `measurements.defs`.
4. **Any change of a field of a measurement's row is a change of meaning** (also one that does not move the
   value): the row reads `-` until its point runs again.
5. A definitions file made read-only by hand is removed and written anew when its point runs (the product's
   own record in the point's folder; no other file is deleted, renamed or written anew by this change).
6. With two measurements of one name (a hand-written state) the second column reads `-` after `Run Campaign`
   too; it showed the first one's value.

### What was run, both arms (the first pass; the repair pass's runs are in `## Repair pass`)

`final.sh f2`, started after the last change to `src/`: `tests/headless/run_suites.sh`, one suite at a time, `env -u
DISPLAY AUDIT_DISPLAY=private`, `nice -n 15 ionice -c 3`, each start behind the load guard (`waitload.sh`). Records
`logs/fam.f2.<suite>.<arm>.log`, verdict lines `logs/fam.f2.{nogui,gui,logdir}.txt`.

- **Without a display: 26 of 26 PASS.** Mine: 2055 (10 checks), 2056 (12), 2057 (8), 2058 (6). The family:
  `test_ase_rerun_point_empty_folder_2016` (8), `…_keeps_rows_2017` (7), `…_bench_words_2018` (2),
  `test_ase_campaign_rerun_running_dash_1985` (13), `test_ase_campaign_says_why_1947` (7),
  `test_ase_run_campaign_checks_1932` (5), `test_ase_campaign_form_follows_1940` (0: its rows need a display and
  say `skip:`), `test_ase_run_writes_and_deletes_1968` (15), `test_ase_way_home_three_doors_1983` (2),
  `test_ase_campaign_stop_and_front_1946` (18), `test_ase_campaign_while_running_1939` (13),
  `test_ase_status_bar_says_it_1948` (8), `test_ase_rundir_1704` (40), `test_ase_campaign_1462` (177). The fences:
  `test_issue_stamp` (102), `test_home_isolation` (123), `test_startup_quiz` (503), `test_ase_saved_results_1705`
  (79), `test_registered_banner_1626` (10), `test_ase_simchoice_1395` (31), `test_fluid_capture_1817`,
  `test_no_untitled_litter` (21). My suites' window rows say `skip:` there (D1 D2; D1; D1 D1b).
- **With a display (1920x1080, openbox): 26 of 26 PASS.** 2055 (12), 2056 (13), 2057 (10), 2058 (6); 2016 (12),
  2017 (9), 2018 (15), 1985 (31), 1947 (17), 1932 (25), 1940 (44), 1968 (30), 1983 (20), 1946 (38), 1939 (22),
  1948 (48), 1704 (62), 1462 (177); `test_issue_stamp` (102), `test_home_isolation` (123), `test_startup_quiz`
  (588), 1705 (92), 1626 (10), 1395 (31), 1817, `test_no_untitled_litter` (21).
- **With the action log on (`--logdir`)**: my four suites PASS (12, 13, 10, 6).
- **The window rows at 1366x768** (`AUDIT_SCREEN=1366x768x24`, `logs/s1366.txt`, run after `f2`): 2055 (12), 2056
  (13), 2057 (10) PASS.
- **Further suites of the family** (`fam.sh x2`, run after `f2`, both arms, PASS on both): `test_ase_campaign_gui_1464` (78 /
  164), `test_ase_campaign_stop_entries_1965` (9 / 30), `test_ase_campaign_supply_line_1967` (6 / 11),
  `test_ase_campaign_relative_include_1929` (34 / 38), `test_ase_simreg_0931` (118 / 118),
  `test_ase_number_readers_1941` (37 / 59).
- `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10k`: `terminators: 2 (want 2)`; `hcases: 343 entries, last=headless/test_no_untitled_litter, dups=0`; `dcases: 285 entries, last=headless/test_no_untitled_litter, dups=0`; `quiz: complete=1 questions=306 dups=`
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

Two earlier whole passes are superseded by this one: `final.sh f1` (26, 26 and 4 PASS; one line of
`ase::campaign_point_defs` changed after it, for row M12; the cards' last runs as typed were made before that
line too, and no card has two measurements of one name) and `fam.sh c1`, which had two reds, both made by this
change and repaired: rows C4 and D8 of the 1985 suite still matched the second cure behind the
read-only netlist file's sentence, and the corrected quiz explanation was 7 characters over its budget (row A9).

No suite timed out. Load: read before every start; the guard slept twice, 120 seconds in all (the load was
above 14 at those two readings); the very first probe of the pass was started at 14.98 before the guard was
written. One process tree at a time throughout (the batches run their suites in sequence).

### Files changed (`git status --short`)

```
 M doc/claude/issues/2016-re-run-point-into-an-empty-read-only-point-folder-names-the-cure.md
 M doc/claude/issues/2017-re-run-point-after-a-measurement-was-added-keeps-the-other-rows.md
 M src/ase.tcl
 M src/startup_quiz_bank.tcl
 M tests/headless/test_ase_campaign_rerun_running_dash_1985.tcl
 M tests/headless/test_ase_rerun_point_bench_words_2018.tcl
 M tests/headless/test_ase_rerun_point_empty_folder_2016.tcl
 M tests/headless/test_ase_run_writes_and_deletes_1968.tcl
 M tests/headless/test_ase_way_home_three_doors_1983.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2055-a-campaign-axis-whose-variable-is-called-exit-takes-re-run-point.md
?? doc/claude/issues/2056-a-measurements-name-given-to-another-thing-reads-dash-until-its-point-runs-again.md
?? doc/claude/issues/2057-a-points-folder-has-a-sentence-of-its-own-with-one-cure.md
?? doc/claude/issues/2058-command-windows-line-for-a-point-that-did-not-start-says-ase-once.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md
?? doc/claude/left_1915_batch/receipts/R10-K-fix.md
?? tests/headless/test_ase_campaign_axis_any_name_2055.tcl
?? tests/headless/test_ase_campaign_meas_meaning_2056.tcl
?? tests/headless/test_ase_campaign_nostart_ase_once_2058.tcl
?? tests/headless/test_ase_campaign_point_folder_sentence_2057.tcl
```
(`doc/claude/left_1915_batch/CREW_BRIEF.md` was there untracked before this item; the receipt itself is new.)

## Gaps I know of

- The sentence about cells that read `-` for a changed definition is in the Command window alone; the line
  above the table (item W's) does not say it (card `Open K-P1`).
- Two axes in a row called `exit` and `raw`: the reader with no campaign at hand (the line a stop writes at
  once) and the window's own `ase::ui::campres_exit_col` take the first for the exit codes. Not cured (it needs
  the count of axes in the file).
- Campaign Results' pick lists (Column, X, Y) name a column: with an axis called `exit` the name stands twice
  and the first is taken (card `Defect K-O2`; item W's window).
- The cards were run as typed at 1366x768 only; the suites' window rows ran at 1920x1080 and at 1366x768.
- `test_ase_real_sim_1920` (real simulator, campaigns) was not run: it is not named by the brief and its
  simulator would take every core in a suite's throwaway HOME. The typed cards ran four real campaigns.
- Stock ngspice: nothing here leans on the simulator (the new file and the readers are ASE-L's own); not run on
  a stock build.

## Findings

### F1 (LOW, older, a script's door only; card `Defect K-O3`): `ase::campaign_run` called by a script into a run directory that cannot be written raises the system's line

`RAISED:can't create directory "<run directory>/campaign": permission denied` (`probe_o4.tcl`, both codes). The
Campaign form's `Run Campaign` does not reach it: its netlist step refuses first with the session's sentence
(`reh/logs/O1.txt`). Not built.

### F2 (LOW, older, item W's window): two columns of one name in the pick lists of Campaign Results

With an axis called `exit` (or a measurement called like an axis) the lists read `shard exit exit raw` and a
pick of `exit` takes the first (`reh/logs/K1.txt`, step 1). The rows of the table are right. Card `Defect K-O2`.

### F3 (LOW, older, item W's card): after a `Re-run Point` that ran, the Campaign form lies over the line above the table

Seen again in every typed run (`RL` lines: `covered-by(.ase4.camp…)`): the user's card
`campaign-form-covers-the-line-above-the-table-while-a-point-runs-and-after-it`, item W's.

## What the driver must decide

1. Card `Confirm K-C1` (turned by the ruling of the second reading): a campaign run before this change keeps
   its values; the other way dashes them until run again.
2. Card `Open K-P1`: the sentence of a press that leaves cells at `-` on the line above the table too (not
   built; recommended for a later round; the line is item W's).
3. Card `Confirm K-C2`: the words "the point's folder".

## Repair pass

After the second reading (`/home/analog/gbs15/driver/verify10_K.md`: 1 HIGH, 3 MEDIUM, 6 LOW) and the rulings
`/home/analog/gbs15/R10/rulings10_K.md`, 9 December, 10:44 to 11:15 by `date` (80 minutes given); 420 seconds of it were waits on the machine's load (seven sleeps of the guard, the load above 14). Points RP1 to RP4, all built. Nothing committed;
`snap.sh K 2` taken. The sections above describe the last state where this pass changed them (the procs at the
top, `## Cards`, `## Join with W, J and the others`); where a section above speaks of the first cut's rule for
folders with no record (a `-` and a sentence), this section is the one that holds.

The first cut's Tcl is kept as `/home/analog/gbs15/R10/K/p1_src` (a copy of `src/` taken before this pass's
first change; `suite.sh <arm> p1 <suite>`), the Tcl before the item as `K/pre_src`.

### RP1 (the reader's F2): a folder with no record keeps its cells; a press that starts nothing leaves the other rows

- `ase::campaign_point_defs` answers `none` for a folder with no file and `unread` for a file that does not
  read; `ase::campaign_index_row` reads a cell for `same` and for `none`. So a point run before the record was
  kept is read as it was before the item: from its own measurement file, by name, which for an old campaign's
  table is the cell the file held. The dash for such folders, its sentence and its two procs are gone
  (`ase::campaign_points_undefined`, `ase::campaign_undefined_line`; `ase::campaign_point_def_same` gave way to
  `ase::campaign_point_def_how`).
- A press that starts nothing: `ase::campaign_rerun` takes the other rows from the table's text as it was read
  before the press (`ase::campaign_index_rows_was`), when that table has this campaign's columns; the pressed row
  is the one of a point that did not start, as before.
- Size: RP1 by itself makes the code smaller than the first cut (two procs and the sentence's block go; one
  small proc comes for the press that starts nothing); RP2 and RP3 add more than that, so the pass as a whole
  does not.
- Rows of `test_ase_campaign_meas_meaning_2056`, each reading the table's file ON DISK: **M13a** (an old
  campaign's table, the literal text the code before writes; the press does not start: row 2's line is byte for
  byte what it was), **M13b** (the press that starts, the simulator held: row 2's line the same bytes while the
  point runs and after it ended; the whole file is the old text with row 1's new figures), **M14** (records in the
  folders AND a definition changed: a press that starts nothing leaves row 2's line; the press that starts shows
  `-` and says the sentence once). **M6 is a TURNED row, not a weakened one**: it held the first cut's rule (row 2
  `-`, the sentence once, the cure) and now holds the ruled one (row 2's line byte for byte what it was, nothing
  said). **M8 holds** unchanged (a point that did not start keeps its record).
  RED ON THE FIRST CUT (`logs/test_ase_campaign_meas_meaning_2056.nogui.p1.log`): M6, M13a, M13b, M14. On the Tcl
  before the item M6, M13a and M13b are green (that code kept such cells: the ruling's "red on your first cut"),
  M14 red.
- Once on a COPY of the reader's old campaign (`Kv/run_old`, really written by the Before tree; copied into the
  throwaway HOME of the run and removed with it; `reh/logs/OLD.txt`): the card's own start lines, a copy of the old
  campaign as the run directory, its two measurements made in the form, the Campaign form confirmed with the
  axis it ran with. Opened: the file's checksum is the Before tree's (`f02d80857c5b`). The first point's folder
  read-only, `Re-run Point` on row 1: it did not start; in the file row 2 is `shard-0002 85 0 … 1.15874e+00
  1.27211e+00` as it was and row 1 reads `shard-0001 27 -1 - - -` (the first cut: row 2 `- -`, the reader's
  `Kv/old_index_1_notstarted.tsv`). The folder made writable, `Re-run Point` on row 1: the point ran, and the
  file's checksum is `f02d80857c5b` again, byte for byte the Before tree's file (row 1: 1.16865e+00 and
  1.34623e+00, the average and the maximum Python reads from its results file; row 2 as it was, its folder still
  without a record). Nothing was said of other points (the Command window read after Alt+F5).

### RP2 (the reader's F1): a measurement made of another

`ase::campaign_point_def_how {defs row rows}`: a row is `same` only when the record holds its name with its
definition AND every measurement it names is `same` too, through such rows in turn; a named measurement that is
no longer among today's is `changed`. A row names a measurement when a word of its definition (letters, digits,
underscores) is that measurement's name, of the record or of today's enabled ones. This is the exact form, not
the conservative one: a change of a measurement the row does not name costs it nothing (row M17b).
Rows: **M15** (the reader's PARAM: `vtwo = 2*vavg`, `vavg` from average to maximum: row 2 reads `-` under both),
**M16** (three measurements, two swapped: `- - -`), **M17** (a chain, `vthree = vtwo + 1`: `- - -`), **M17b** (what it
keeps: an unrelated change; and the named measurement removed: `-`).
RED ON THE Tcl BEFORE AND ON THE FIRST CUT: M15, M16, M17, M17b (`…nogui.pre.log`, `…nogui.p1.log`; the first cut
showed `- 5`, `- - 5`, `- 5 5`; the code before `5 5`, `5 5 5`).
Kept, green throughout: M1 to M5, M7 to M12; the reader's `E5` set (a blank behind the signal, the name in
other case, `enabled`, an empty key, another key order: row M5).
The figures of one real run against Python (card K2 as typed, `reh/logs/K2.txt`; `reh/indep.py`, which reads the
raw files as the reader's `Kv/rawread.py` does): point 1 average
1.16865e+00, maximum 1.34623e+00; point 2 average 1.15874e+00, maximum 1.27211e+00. The table: `a` and `c` =
1.16865e+00 and 2.337292e+00, 1.15874e+00 and 2.317472e+00; `a` made a Maximum, row 1 run again: 1.34623e+00 and
2.692468e+00, row 2 `-` and `-`; row 2 run again: 1.27211e+00 and 2.544212e+00. Each `c` is twice its `a` to the
digits shown.

### RP3 (the reader's F4): one sentence for the press

`ase::campaign_changed_line {k}`, said by `ase::campaign_rerun` once per press through `::ase::echo` (the Command
window; nothing is brought to the front): counted over the rows as they were written, a point that ran and holds
a `-` under a measurement its record holds otherwise (`ase::campaign_point_def_how` answers `changed`). Nothing
for a folder with no record, for a new or renamed column, for a record that does not read, or after a press
that started nothing and left no such cell.
Row **M18** (three points): one line for `2 other points` at the first press; the cure followed on row 2: the row
holds its figure, one line for `1 other point`; row 3 run again: nothing; a press with nothing changed: nothing.
M14 and M15 hold the line once too; M6, M13a and M13b hold that nothing is said. RED on the first cut and on the
Tcl before (no such sentence there).
In the action log the line is a comment (`#= ase: 1 other point …`; taken once more, `alog/Xschem.log`).

### RP4: rows, cards, papers

- Cards: see `## Cards` (Look K2 and Confirm K-C1 anew and run as typed at 1366x768; Confirm K-C2 and Defect
  K-O2 with their own start lines and every step; Open K-P1; Defect K-O3, K-O4, K-O5 for the reader's F7).
- The tip `campaign-value-only-under-its-own-meaning` no longer says "set the definition back and it shows";
  it names the measurement made of another and the Command window's count (417 characters of 420). Its proof
  reads the new procs.
- Issue 2056 is written anew for the last state (what it does now; the old campaign's rule; Limits with one line
  each for the two builds on one run directory (F3), the same meaning written otherwise (F9), a point's figures
  as its own run computed them, a signal that reads like a measurement's name; "once per press"). Issue 2057 has
  the line for a folder that is not the user's to make writable (F10).
- The fixture `tests/headless/campaign_point_fixture_2016.tcl`: the stand-in writes a third name, `vthree`, only
  while the file `meas3` is there (nothing changes for the suites that do not make it).

### What changed that nobody asked for, in this pass (against the first cut)

1. An Expression measurement whose named measurement was REMOVED or renamed reads `-` in the rows not run again
   (it named something that is no longer there).
2. A signal that reads like the name of another measurement makes its row follow that one (a `-` too many).
3. One line more in the Command window and the action log at a press that leaves such cells; none at a press
   over an old campaign.

### What was run in this pass (after its last change to `src/`)

`final.sh f3`, started after the pass's last change to `src/` and to the suites: `tests/headless/run_suites.sh`,
one suite at a time, `env -u DISPLAY AUDIT_DISPLAY=private`, `nice -n 15 ionice -c 3`, each start behind the load
guard. Records `logs/fam.f3.<suite>.<arm>.log`, verdict lines `logs/fam.f3.{nogui,gui,logdir}.txt`.

- **Without a display: 26 of 26 PASS.** Mine: 2055 (10 checks), 2056 (20), 2057 (8), 2058 (6). The family: 2016
  (8), 2017 (7), 2018 (2), 1985 (13), 1947 (7), 1932 (5), 1940 (0: its rows need a display), 1968 (15), 1983 (2),
  1946 (18), 1939 (13), 1948 (8), `test_ase_rundir_1704` (40), `test_ase_campaign_1462` (177). The fences:
  `test_issue_stamp` (102), `test_home_isolation` (123), `test_startup_quiz` (503), `test_ase_saved_results_1705`
  (79), `test_registered_banner_1626` (10), `test_ase_simchoice_1395` (31), `test_fluid_capture_1817`,
  `test_no_untitled_litter` (21).
- **With a display (1920x1080, openbox): 26 of 26 PASS.** 2055 (12), 2056 (21), 2057 (10), 2058 (6); 2016 (12),
  2017 (9), 2018 (15), 1985 (31), 1947 (17), 1932 (25), 1940 (44), 1968 (30), 1983 (20), 1946 (38), 1939 (22),
  1948 (48), 1704 (62), 1462 (177); `test_issue_stamp` (102), `test_home_isolation` (123), `test_startup_quiz`
  (588), 1705 (92), 1626 (10), 1395 (31), 1817, `test_no_untitled_litter` (21).
- **With the action log on (`--logdir`)**: my four suites PASS (12, 21, 10, 6).
- The 2056 suite on the first cut's Tcl (`suite.sh nogui p1`): 9 failed, 11 passed (M6, M13a, M13b, M14, M15, M16,
  M17, M17b, M18). On the Tcl before the item (`suite.sh nogui pre`): 15 failed, 5 passed (green there: M3, M5, M6,
  M13a, M13b).
- As typed at 1366x768, one start each, real ngspice with `set num_threads=2`: Look K2, Confirm K-C1, the probe on
  a copy of the old campaign, Defect K-O5 (`reh/logs/K2.txt`, `C1.txt`, `OLD.txt`, `M3.txt`). After each: no recent
  list, no `~/.xschem/simulations`, `geometry` alone written, the tree's `sky130A` unchanged, no autosave file,
  the workarea (with the copy of the old campaign) removed.
- `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10k`: lists and quiz whole (below);
  `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)` (run again after the last edit of an
  issue file).

One process tree at a time. The load was read before every start; the guard slept seven times in this pass,
420 seconds in all (readings above 14, up to 16.6).

### Files changed in this pass

`src/ase.tcl`, `src/startup_quiz_bank.tcl`, `tests/headless/campaign_point_fixture_2016.tcl` (new among the
changed files: `git status --short` now lists it beside those of the first pass),
`tests/headless/test_ase_campaign_meas_meaning_2056.tcl`, the issue files 2056 (written anew) and 2057 (one
Limits line), this receipt. Probes of the pass: `/home/analog/gbs15/R10/K/reh/cards.tcl` (the first pass's steps
are kept as `reh/cards_pass1.tcl`), `typed2.sh`, `final.sh`; the first cut's Tcl `K/p1_src`.

### Not done

- Cards K1, K3, K-C2 and K-O2 were not run as typed again in this pass (their steps and what they show are
  untouched by it: no measurement in them but for none; K3's and K-C2's second row has no measurement column).
- Look K2 and Confirm K-C1 were run as typed on the last code only; their "before" figures are the first pass's
  records (`reh/logs_pass1/K2.txt`, `reh/logs_pass1/C1.txt`, `reh/logs/K2pre.txt`) and the reader's (`Kv/reh/logs/PARAM2.txt`).

## Second repair pass

After the closing read (`/home/analog/gbs15/driver/verify10_K2.md`: the first repair pass holds; F1 HIGH older,
F2 to F4 LOW made by that pass, F5 papers, F6 LOW) and the rulings `/home/analog/gbs15/R10/rulings10_K2.md`,
9 December, 11:38 to 12:03 by `date` (50 minutes given); 60 seconds of it were one wait on the machine's load (one sleep of the guard before a typed run). Points RQ1 to RQ5, all built, all in the procs that judge a measurement against a
point's record. Nothing committed; `snap.sh K 3` taken. The first repair pass's Tcl is kept as
`/home/analog/gbs15/R10/K/p2_src` (`suite.sh <arm> p2 <suite>`).

### RQ1 (F1, HIGH, older): a spectrum follows the Resample rows in front of it

A producer row (the adapter's kinds of form `producer`: FFT, PSD, Spectrum, Fourier, and a Resample row itself)
is `same` only when the Resample rows in front of it are, name and definition and order, those in front of it
in the point's record (`ase::campaign_point_def_table`; which kinds resample is the adapter's own word,
`postproc_resamples`, asked through `ase::campaign_def_kind_is`). The rows `on` a producer follow it by its
name, as every row that names another does. So a Resample row added in front, removed, changed or moved
behind dashes the spectrum and the rows on it; one put behind the spectrum does not.
Rows: **N3** (pure, the reader's `Kv/p2/direct.tcl` D1, D1b, D1c, D2, D3, D4 and three more: one put in front, one
put behind, the one in front moved behind), **M20** (through the product on the stand-in, the reader's LINP: an FFT
and a maximum on it; a Resample row put in front; row 1 run again: row 2 reads `- - -`, the sentence once).
RED ON THE PASS (`logs/test_ase_campaign_meas_meaning_2056.nogui.p2.log`: N3 answered `same` in the four cases
that must not; M20 row 2 `- 5 5`, nothing said) AND ON THE Tcl BEFORE THE ITEM (M20: `5 5 5`; N3: no such proc).
In the user's form, real ngspice (`reh/logs/LINP.txt`; the three rows set by script, as the reader's):
`s1` an FFT of `v(vbg)` (the product's word on it: the caution "Add a Resample row before it, or read the amplitude as approximate"),
`pk` the Maximum on `s1`; `Run Campaign` over Temperature `27 85`: `pk` reads 1.19670e+00 and 1.19018e+00. A
Resample row put in front (the product's word on `s1`: `ok`), `Re-run Point` on row 1: row 1 `pk` = 1.19209e+00;
row 2 reads `-` under `pk` (the pass and the code before kept 1.19018e+00: the reader's `Kv/reh/logs/LINP.txt`),
with its `0` and results file; the sentence once, ten lines above the last after Alt+F5. The cure, row 2 run
again: 1.18554e+00, the reader's figure for that point under today's measurements.

### RQ2 (F2): the words are read from the fields' text

`ase::campaign_meas_def_words` joins the definition's values by a blank; the Tcl list's text is no longer what
is searched. Row **N1**, cases 30 (a newline and an open brace) and 31 (a tab and a backslash): red on the pass
(`c` answered `same`), green now.

### RQ3 (F3): where a name can stand

(The `v(…)` / `i(…)` part of this point was TAKEN BACK OUT in `## Last pass`: the simulator reads `v(x)` as the
vector called `x`, and a measurement's result is one. What follows is the pass as it was built.)
The same proc leaves out the row's `kind`, `analysis` and `id`, and the whole argument of `v(…)` or `i(…)`
(anything without a bracket or a comma inside). Nothing else is narrowed.
Rows: **N1**, the reader's 35 cases as pure rows over `ase::campaign_point_def_how`: every case that answered
right on the pass still does; cases 05, 06, 07 (a measurement called like a net or like `i`) and 24 (one called
`max` beside a row of Kind Maximum) keep their neighbours' figures now; case 10 (`sin` beside `sin(q)`) still
follows, as ruled (a function's name in front of a bracket is not told from a measurement: Limits). **N2**: the
reader's FAMP step S3 (`vbg` made a Maximum: `a`, `b`, `c`, `d` keep their figures), one called `tran1`; and
still followed: `c = a + v(a)`, `c = 2*a`, a find over a measurement's vector. Red on the pass: N1 (05, 06, 07,
24, 30, 31) and N2 (the first two parts).
The sentence: `ase::campaign_changed_line {k {made 1}}` says `(and under one made of it)` only when a counted
cell is of a measurement whose own text is the record's (`ase::campaign_point_def_made`). Rows M14 and M18 hold
the sentence without those words (red on the pass, which always said them), M15 and M20 with them.
The reader's own probe on this code (`logs3/follow.now.log`): 35 cases, 0 cells with a figure too many, 1 with a
`-` too many (case 10).

### RQ4 (F4): one judgement of a measurement for a record

`ase::campaign_point_def_table {defs rows sim}` judges ALL of today's measurements against one record in one
go (own text, the Resample rows in front, then the names: every name that is not `same` spreads to those that
name it until nothing changes) and remembers the answer by the text of its three arguments
(`ase::campaign_def_memo`, at most 64 answers; an answer is a pure function of them, so nothing can go stale).
`ase::campaign_point_def_how` looks the row up. Points that hold the same record share one judgement.
Row **M19**: 26 measurements, 24 of them Expressions each made of the two before it, asked for two points as a
table asks: the judgements COUNTED (`ase::campaign_def_judged`, raised once per measurement judged) are no more
than measurements times points; **M19b** the same through `ase::campaign_rerun` on a campaign of two points. On
the pass's Tcl, which has no count, the row counts the entries into the proc that judged and stops at a
thousand: red there (`1 same 0`). Nothing is timed by a row.
The reader's two figures again (`Kv/p2/perf2.tcl` on this code, `logs3/perf2.now.log`; 40 points, 75
measurements, the stand-in, no simulator time): `Re-run Point` with nothing changed 0.49 s, after one definition changed 0.53 s
(the first cut 0.19 s, the pass 1.6 s); one row of the table 4.4 ms (2.0 ms, 14 ms). Expressions each made of
the two before it (`logs3/follow.now.log`, `direct.now.log`): 18 of them 1.4 ms a row (the pass 1.1 s); one cell
of 24: 0.7 ms (4.4 s); a chain of 60: 5.7 ms a row (0.56 s).

### RQ5: papers and cards

- Issue 2056: the bullet about a press that starts nothing says both things measured (the sentence is said at
  such a press when cells already read `-`; the other rows are left when the table has today's columns, else
  the table is written anew as before the round); new bullets for the spectrum and for where a name can
  stand; the sentence's two forms; Limits, one line each: a record that does not read (F6), what is still
  dashed too often (a function's name in front of a bracket, a net inside another function, `v(a,b)`, a net
  with a dot), a Resample row of another analysis, the sentence's cause said loosely for a removed measurement
  or an added Resample row, the cost.
- The tip `campaign-value-only-under-its-own-meaning` says that a campaign run before this was kept reads as
  it did (416 characters of 420).
- Cards: RQ3 and RQ1 change no step of Look K2 (its `c` is made of `a`: the sentence keeps its words) nor of
  Confirm K-C1 (one measurement, folders with no record). Look K2 was run AS TYPED once more on the last code
  (`reh/logs/K2.txt`; the pass's record is kept as `reh/logs_pass2/K2.txt`): step by step what the card says
  (`1.16865e+00 2.337292e+00` and `1.15874e+00 2.317472e+00`; row 1 run again `1.34623e+00 2.692468e+00`, row 2
  `- -`; row 2 run again `1.27211e+00 2.544212e+00`; the sentence with its words, once, ten lines above the
  last after Alt+F5; Python: averages 1.16865e+00 and 1.15874e+00, maxima 1.34623e+00 and 1.27211e+00).
  The other cards stand as written.

### Procs of this pass (`src/ase.tcl`)

CHANGED: `ase::campaign_point_def_how` (its fourth argument, which only its own recursion used, is now the
simulator: `{defs row rows {sim {}}}`; it looks the row up in the table); `ase::campaign_changed_line`
(`{k {made 1}}`); `ase::campaign_index_row` and `ase::campaign_rerun` (they hand `$sim` on; the count of the
sentence notes whether a cell is of a measurement made of another). ADDED: `ase::campaign_point_def_table
{defs rows sim}`, `ase::campaign_meas_def_words {def}`, `ase::campaign_def_kind_is {sim def what}`,
`ase::campaign_point_def_made {defs row}`, and the namespace variables `ase::campaign_def_memo` and
`ase::campaign_def_judged`. Nothing removed. No suite stands in for any of them (`grep` of `tests/`).

### What changed that nobody asked for, in this pass (against the first repair pass)

1. A producer row behind a Resample row of ANOTHER analysis follows that row too (a `-` too many).
2. The sentence comes in two forms.
3. A measurement called like a function, in front of a bracket, is still followed by the rows that use the
   function (unchanged against the pass; now in the Limits).

### What was run in this pass (after its last change to `src/` and to the suites)

`final.sh f5`, started after the pass's last change to `src/` and to the suites: `tests/headless/run_suites.sh`,
one suite at a time, `env -u DISPLAY AUDIT_DISPLAY=private`, `nice -n 15 ionice -c 3`, each start behind the load
guard. Records `logs/fam.f5.<suite>.<arm>.log`, verdict lines `logs/fam.f5.{nogui,gui,logdir}.txt`.

- **Without a display: 26 of 26 PASS.** Mine: 2055 (10 checks), 2056 (26), 2057 (8), 2058 (6). 2016 (8), 2017 (7),
  2018 (2), 1985 (13), 1947 (7), 1932 (5), 1940 (0: its rows need a display), 1968 (15), 1983 (2), 1946 (18),
  1939 (13), 1948 (8), `test_ase_rundir_1704` (40), `test_ase_campaign_1462` (177). The fences: `test_issue_stamp`
  (102), `test_home_isolation` (123), `test_startup_quiz` (503), `test_ase_saved_results_1705` (79),
  `test_registered_banner_1626` (10), `test_ase_simchoice_1395` (31), `test_fluid_capture_1817`,
  `test_no_untitled_litter` (21).
- **With a display (1920x1080, openbox): 26 of 26 PASS.** 2055 (12), 2056 (27), 2057 (10), 2058 (6); 2016 (12),
  2017 (9), 2018 (15), 1985 (31), 1947 (17), 1932 (25), 1940 (44), 1968 (30), 1983 (20), 1946 (38), 1939 (22),
  1948 (48), 1704 (62), 1462 (177); `test_issue_stamp` (102), `test_home_isolation` (123), `test_startup_quiz`
  (588), 1705 (92), 1626 (10), 1395 (31), 1817, `test_no_untitled_litter` (21).
- **With the action log on (`--logdir`)**: my four suites PASS (12, 27, 10, 6).
- The 2056 suite on the pass's Tcl (`suite.sh nogui p2`): 7 failed, 18 passed (M14, M18, M19, M20, N1, N2, N3; M19b
  is not reached there: that code has no count). On the Tcl before the item (`suite.sh nogui pre`): 20 failed, 5
  passed (green there: M3, M5, M6, M13a, M13b).
- The reader's probes on this code (`KV_TREE=/home/analog/g10k`, read in place, their scratch in this copy):
  `Kv/p2/perf2.tcl`, `direct.tcl` (D1 to D6: every answer the expected one), `follow.tcl` (35 cases): records
  `logs3/`.
- As typed at 1366x768, one start each, real ngspice with `set num_threads=2`: Look K2 and the Resample case
  (`reh/logs/K2.txt`, `LINP.txt`). After each: no recent list, no `~/.xschem/simulations`, `geometry` alone
  written, the tree's `sky130A` unchanged, no autosave file, the workarea removed.
- `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10k` and `tclsh tests/headless/issue_stamp.tcl`:
  whole, `ISSUE-STAMP: ok (0 problems)`.

One process tree at a time; the load was read before every start, and the guard slept once (60 seconds).

### Not done

- F1 with the Resample row made in the Measurements form (the rows were set by script, as the reader's), and
  with a row of Kind PSD or Spectrum behind it (their kinds are of the same form to the adapter; not run).
- Cards K1, K3, K-C1, K-C2, K-O2, K-O5 were not run as typed again in this pass (no step of theirs meets the
  procs it changed).
- `test_ase_real_sim_1920` is still not run.

## Last pass

After the short closing read (`/home/analog/gbs15/driver/verify10_K3.md`, F1 HIGH) and the ruling
`/home/analog/gbs15/R10/rulings10_K3.md` (S1), 9 December, 12:22 to 12:26 by `date` (20 minutes given); 60 seconds
of it were one wait on the machine's load (a reading of 14.04). Nothing committed; `snap.sh K 4` taken. The state before this pass is kept as
`/home/analog/gbs15/R10/K/p3_src` (the Tcl of `snap_K3`; `suite.sh <arm> p3 <suite>`).

**What went out.** In `ase::campaign_meas_def_words` the one line that removed the whole argument of `v(…)` or
`i(…)` from the text in which another measurement's name is looked for
(`regsub -all -nocase {(^|[^A-Za-z0-9_])[vi]\([^(),]*\)} $text { } text`), and the sentences of its comment that
gave the reason; the comment now says why such a name counts. The row's Kind, Analysis and handle are still
left out. Nothing else in `src/ase.tcl` changed. Why: the simulator reads `v(x)` as the vector called `x`, and a
measurement's result is one, so `d = 2*v(a)` behind a measurement `a` is made of that measurement; with the
exclusion the row not run again kept twice the old meaning of `a` (the reader's case 45 and, typed through the
forms with real ngspice, `Kv/reh/logs/VPAR.txt`).

**Rows of `test_ase_campaign_meas_meaning_2056`**, each seen RED on the state before this pass
(`logs/test_ase_campaign_meas_meaning_2056.nogui.p3.log`: 4 failed, 24 passed) and green after:
- **N4** (new, pure): `d = 2*v(a)` behind a measurement `a`, `a` from average to maximum: `d` is not the same;
  `e = 2*v(vbg)` behind a measurement called `vbg`, `vbg` changed: `e` is not the same; the same through
  `i( )`. Red before: `d 5`, `e 5`, `d 5`.
- **N4b** (new, through the product on the stand-in): `vavg` an average, `vtwo = 2*v(vavg)`; `vavg` made a
  maximum; the first point run again: the second row reads `- -` and the sentence has its words about a
  measurement made of the changed one. Red before: `- 5`, the sentence without those words.
- **N1** (turned, no case deleted): cases 05 (`g = max v(a)` beside a measurement `a`), 06 (`out` and `v(out)`)
  and 07 (`i` and `i(vdd)`) now expect `-`; each case's own text and the row's comment say that a dash more is
  right there and a figure of the old meaning never is. Case 24 (a measurement called `max` beside Kind
  Maximum) still keeps its figure. Red before: 05, 06, 07 answered 5.
- **N2** (turned): `a` and `b`, which read `v(vbg)`, follow the measurement called `vbg` (and `c`, `d` follow
  `a`): `- - - - -`; the part about `tran1` and the three that must follow are as they were. Red before: `5 5
  5 5 -`.

**Papers.** Issue 2056: the bullet about where a name is looked for says Kind, Analysis and handle alone and
that a name inside `v( )` or `i( )` counts, with the reason; one new Limit (a row that reads a NET through
`v( )` or `i( )` reads `-` when a measurement of that name is among the measurements and its definition
changed); the Limit about a `-` too many no longer names `v(a,b)` or a net with a dot. The tip says nothing of
`v( )` and is unchanged. This receipt: the note at RQ3 of `## Second repair pass`, the Join section's sentence
about `ase::campaign_meas_def_words`.

**What was run** (`last4.sh`, one suite at a time, behind the load guard, records `logs/fam.f6.*`):
- without a display, all PASS: 2056 (28 checks), 2055 (10), 2057 (8), 2058 (6), 2016 (8), 2017 (7);
- with a display, all PASS: 2056 (29), 2055 (12), 2057 (10), 2058 (6), 2016 (12), 2017 (9);
- with the action log on (`--logdir`): 2056 PASS (29);
- `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10k`: lists and quiz whole; `tclsh
  tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. `test_startup_quiz` was not run: the tip did
  not change.

## Cards

(As rewritten in the repair pass: Look K2 has the measurement made of another and the new sentence; Confirm
K-C1 is written anew for the turned rule; Confirm K-C2 and Defect K-O2 carry their own start lines and every
step; an Open card and three Defect cards are new. Look K1 and Look K3 are as they were.)

Steps as the user types them. Every card works in a scratch workarea `~/r10try_wa` that it makes anew: no file of
the tree is edited or saved, the campaign's run directory is `~/r10try_wa/run`, nothing is written into
`~/.xschem/simulations`, and `~/.xschem` gets only the window's place (`geometry`, as after any start). Menus are
named by their labels; the one key is Alt+F5 (in the user's key set it brings the Command window to the front).
A point of the bandgap bench takes about 11 seconds here, so `Run Campaign` of two points about 25 and a
`Re-run Point` about 15.

RUN AS TYPED, off screen, at 1366x768 (its terminal lines verbatim in a throwaway HOME that is a copy of the
user's settings, its steps pressed in that order: `reh/typed.sh`, the lines `reh/typed/lines_wa.txt`, the steps
`reh/cards.tcl`; one start per card): Look K1 (`reh/logs/K1.txt`; on the code before `K1pre.txt`), Look K3
(`K3.txt`), and in the repair pass Look K2 (`K2.txt`), Confirm K-C1 (`C1.txt`) and Defect K-O5 (`M3.txt`).
Confirm K-C2's steps are those pressed in `K3.txt`, Defect K-O2's those pressed in `K1.txt` (each written out
below). What a card says is seen is what its record holds. One thing a hand does differently: after a `Re-run
Point` that ran, the Campaign form lies over the lower part of Campaign Results (older; item W's card), and the
rehearsal pressed the covered `Re-run Point` by its event; a hand clicks on Campaign Results first, and the
cards say so where it matters. (THE JOIN J_KW: with item W merged, issue 2087, Campaign Results comes back
above the form when a point that ran has ended, and after a point that did not start too, by issue 2018's
raise: rows W2087-A1 and W2087-A9. The cards' "click on Campaign Results first if the Campaign form lies over
it" stays true where another window was brought in front meanwhile.)

### Look K1: a campaign over a variable called `exit` takes `Re-run Point` (issue 2055)

What it does now: an axis may carry any name; with a design variable called `exit` the campaign runs, Campaign
Results counts its points and `Re-run Point` runs the selected row. Before: `Re-run Point` was refused at once
with a sentence about axis values that had not changed.

1. In a second terminal, `cd` to the root of the tree, then type these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/netlist`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, pick `ngspice_state1`, `OK`.
3. Setup > `Run Directory…`: beside `Directory:` type `~/r10try_wa/run`, `OK`.
4. Simulation > `Campaign…`. Press `Add…`: `Kind` `Design variable`; beside `Variable` type `exit`; beside `List`
   type `1 2`; `OK`. Press `Run Campaign` and wait until the text beside the buttons reads
   `2 of 2 done — 2 ran, 0 failed`.
5. Press `Results…`: under the headings `shard exit exit raw` the rows read `shard-0001 1 0
   shard-0001/tb_bandgap_ase.raw` and `shard-0002 2 0 shard-0002/tb_bandgap_ase.raw`; above the table
   `The run written …: 2 of 2 points ran, 0 failed.`
6. Click the first row and press `Re-run Point`. When the point has run: the ASE-L window reads `Status: Ready`
   on green, both rows are as they were, and the line above the table counts `2 of 2 points ran, 0 failed.` with
   a new time. (Since the join J_KW with item W, issue 2087: Campaign Results is back above the Campaign form
   when the point has ended, so the line and the buttons are in view; in this item's own copy the form lay
   over a part of it.) Before: at
   once `Status: Error` on red and, above the table, `ase: the table was run with = at its point 1 and this
   session's campaign has =1 there now, so the table is not this campaign's and its point 1 cannot be run
   again: …`.
7. To leave: File > `Quit Xschem`; the box `Save State?` asks about the session: press `No`. Then in the second
   terminal: `cd` and `rm -r ~/r10try_wa`.

### Look K2: a measurement given another meaning, and one made of it, read `-` in the rows not run again; the Command window says so (issue 2056)

What it does now: a value stands under a measurement's name only when the name means what it meant when the
point ran; a measurement made of the changed one (`c = 2*a`) reads `-` too; one sentence for the press in the
Command window. Before: the earlier values stood under the new meaning, under `a` and under `c`.

1. In a second terminal, `cd` to the root of the tree, then type these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/netlist`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, pick `ngspice_state1`, `OK`.
3. Setup > `Run Directory…`: beside `Directory:` type `~/r10try_wa/run`, `OK`.
4. Outputs > `Measurements…`. Press `Add`: `Name:` `a`; `Kind:` `Average`; `Analysis:` the entry that starts
   with `tran1`; `Signal:` `v(vbg)`; `OK`.
5. Outputs > `Measurements…` again. Press `Add`: `Name:` `c`; `Kind:` `Expression over other measurements`;
   `Analysis:` the entry that starts with `tran1`; `Expression:` `2*a`; `OK`.
6. Simulation > `Campaign…`. Press `Add…`: `Kind` `Temperature`; beside `List` type `27 85`; `OK`. Press
   `Run Campaign`, wait for `2 of 2 done — 2 ran, 0 failed`, press `Results…`: the rows read
   `shard-0001 27 0 shard-0001/tb_bandgap_ase.raw 1.16865e+00 2.337292e+00` and `shard-0002 85 0
   shard-0002/tb_bandgap_ase.raw 1.15874e+00 2.317472e+00` under `a` and `c` (read from the two results files by
   a script of its own, the averages of `v(vbg)` are 1.16865e+00 and 1.15874e+00).
7. Outputs > `Measurements…`: click the row `a`; `Kind:` `Maximum`; `OK`.
8. In Campaign Results click the first row and press `Re-run Point`. When the point has run: the first row
   reads `1.34623e+00` under `a` and `2.692468e+00` under `c` (that point's maximum, 1.34623e+00 by the script's own
   read, and twice it); the second row reads `-` under `a` AND under `c` and keeps its `0` and
   `shard-0002/tb_bandgap_ase.raw`. Before: the second row still read `1.15874e+00` and `2.317472e+00` (the average and twice the
   average) under an `a` that is now a maximum.
9. The cure: click the second row (click on Campaign Results first if the Campaign form lies over it) and press
   `Re-run Point`: it reads `1.27211e+00` and `2.544212e+00` (its maximum, 1.27211e+00
    by the script's own read, and twice it).
10. Click in the schematic window and press Alt+F5: the Command window comes to the front. Scroll up about
    ten lines, above the lines of the point that ran in step 9: the line of step 8 reads
    `ase: 1 other point of the campaign ran before a measurement's definition changed, so its cells under that measurement (and under one made of it) read - in the table: press Re-run Point on that row, or Run Campaign`
    (said once: step 9 left no such cell and said nothing).
11. To leave: File > `Quit Xschem`; the box `Save State?`: `No`. Then in the second terminal: `cd` and
    `rm -r ~/r10try_wa`.

### Look K3: a point's folder that cannot be written says its own sentence; the Command window's line says `ase:` once (issues 2057, 2058)

What it does now: the sentence calls the folder the point's and names the one cure, `make it writable`; the
Command window's line for the point carries `ase:` once. Before: `the run directory … cannot be written: make
it writable, or set another in Setup > Run Directory…` (the second cure made a new table of one point), and
`ase: campaign shard-0001 did not start: ase: …`.

1. In a second terminal, `cd` to the root of the tree, then type these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/netlist`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, pick `ngspice_state1`, `OK`.
3. Setup > `Run Directory…`: beside `Directory:` type `~/r10try_wa/run`, `OK`.
4. Simulation > `Campaign…`. Press `Add…`: `Kind` `Temperature`; beside `List` type `27 85`; `OK`. Press
   `Run Campaign`, wait for `2 of 2 done — 2 ran, 0 failed`, press `Results…`.
5. In another terminal: `cd ~/r10try_wa/run/campaign && chmod a-w shard-0001`
6. In Campaign Results click the first row and press `Re-run Point`. At once: `Status: Error` on red, the first
   row reads `shard-0001 27 -1 -`, the second row is as it was, and above the table, on three lines, in view:
   `ase: point shard-0001 of the campaign did not start: the point's folder /home/<you>/r10try_wa/run/campaign/shard-0001 cannot be written: make it writable`.
   The same sentence stands over the status bar of the ASE-L window (on a 1366x768 screen that line lies under
   the Campaign form and Campaign Results).
7. The cure the sentence names: in the other terminal `chmod u+w shard-0001`. Press `Re-run Point` again (the row
   is still selected): when the point has run, `Status: Ready` on green, both rows with `0` and their results
   files, and `2 of 2 points ran, 0 failed.` above the table.
8. Click in the schematic window and press Alt+F5: the Command window comes to the front. Scroll up about eleven
   lines, above the lines of the point that ran in step 7: the line of step 6 reads
   `ase: campaign shard-0001 did not start: the point's folder /home/<you>/r10try_wa/run/campaign/shard-0001 cannot be written: make it writable`,
   with `ase:` once (before: `ase: campaign shard-0001 did not start: ase: the run directory …`). The line under
   it is the windows' own, `ase: point shard-0001 of the campaign did not start: …`.
9. To leave: File > `Quit Xschem`; the box `Save State?`: `No`. Then in the second terminal: `cd` and
   `rm -r ~/r10try_wa`.

### Confirm K-C1: a campaign that ran before this change keeps its values (issue 2056)

Built: a point's folder of before this change holds no record of what its measurements meant; such a folder is
read as it was before, so an old campaign's table keeps every figure when one point is run again (in the table's
file the other rows are byte for byte what they were), also at a press that starts nothing. Its cost: over such
folders a definition changed since still shows the earlier value under the new meaning (as the code before
always did), until those points run with this change; `Run Campaign` once gives every point its record. The
other option: such rows read `-` under every measurement until run again, which takes the figures out of the
table's file at the first `Re-run Point` (N-1 simulations to see them again).

1. In a second terminal, `cd` to the root of the tree, then type these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/netlist`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, pick `ngspice_state1`, `OK`.
3. Setup > `Run Directory…`: beside `Directory:` type `~/r10try_wa/run`, `OK`.
4. Outputs > `Measurements…`. Press `Add`: `Name:` `vbg`; `Kind:` `Average`; `Analysis:` the entry that starts
   with `tran1`; `Signal:` `v(vbg)`; `OK`.
5. Simulation > `Campaign…`. Press `Add…`: `Kind` `Temperature`; beside `List` type `27 85`; `OK`. Press
   `Run Campaign`, wait for `2 of 2 done — 2 ran, 0 failed`, press `Results…`: both rows hold a figure under
   `vbg` (`1.16865e+00`, `1.15874e+00`).
6. Make it an old campaign. In another terminal: `rm ~/r10try_wa/run/campaign/shard-000*/measurements.defs`
   (the two folders are then as a campaign of before this change left them).
7. Click the first row and press `Re-run Point`. When the point has run: the first row holds its figure and the
   second row still reads `1.15874e+00`, with its `0` and its results file. (The table's
   file `~/r10try_wa/run/campaign/index.tsv` is byte for byte what it was: the same checksum before and after
   the press.)
8. The cost. Outputs > `Measurements…` (the row `vbg` is selected): `Kind:` `Maximum`; `OK`. Click the first row
   and press `Re-run Point`: the first row reads `1.34623e+00` (the maximum); the second row still reads
   `1.15874e+00`, the average, under a `vbg` that is now a maximum (its folder holds no record, so nothing can
   tell; its maximum is 1.27211e+00).
9. Click in the schematic window and press Alt+F5: the Command window comes to the front. It holds no
   line about other points: nothing is said of folders with no record.
10. To leave: File > `Quit Xschem`; the box `Save State?`: `No`. Then in the second terminal: `cd` and
    `rm -r ~/r10try_wa`.

### Confirm K-C2: the folder is called "the point's folder", and every sentence said of a point leaves the second cure off (issue 2057)

The choice: the card asked for a sentence of its own that names only `make it writable`. The folder's name in
it (it was "the run directory") and the same treatment of the four other things the disk can show for a point
(the folder not there, a link that leads nowhere, a file in its place, the point's netlist file read-only) are
this change's. The other way: keep "the run directory" and leave off the second cure only.

1. In a second terminal, `cd` to the root of the tree, then type these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/netlist`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, pick `ngspice_state1`, `OK`.
3. Setup > `Run Directory…`: beside `Directory:` type `~/r10try_wa/run`, `OK`.
4. Simulation > `Campaign…`. Press `Add…`: `Kind` `Temperature`; beside `List` type `27 85`; `OK`. Press
   `Run Campaign`, wait for `2 of 2 done — 2 ran, 0 failed`, press `Results…`.
5. In another terminal: `cd ~/r10try_wa/run/campaign && chmod a-w shard-0001`
6. In Campaign Results click the first row and press `Re-run Point`. The sentence to judge stands above the
   table, in view:
   `ase: point shard-0001 of the campaign did not start: the point's folder /home/<you>/r10try_wa/run/campaign/shard-0001 cannot be written: make it writable`.
   (The four other sentences of a point, as the product prints them, are in issue 2057; rows P3 and P6 of
   `test_ase_campaign_point_folder_sentence_2057` hold them.)
7. In the other terminal: `chmod u+w shard-0001` (so that the workarea can be removed).
8. To leave: File > `Quit Xschem`; the box `Save State?`: `No`. Then in the second terminal: `cd` and
   `rm -r ~/r10try_wa`.

### Open K-P1 (NOT built; recommended: yes, in a later round): the sentence about cells that read `-` on the line above the table too

Today: after a `Re-run Point` that left cells of other rows at `-` because a measurement's definition changed,
the sentence (`ase: 1 other point of the campaign ran before a measurement's definition changed, …: press Re-run
Point on that row, or Run Campaign`) is in the Command window alone. At 1366x768 that window lies under every
other window (Alt+F5 brings it forward, and the line is some lines above the last); the line above the table of
Campaign Results reads `… 2 of 2 points ran, 0 failed.` over a row of `-`.
The question: say it on the line above the table as well. The line is item W's ground and W's four cards do
not ask it. Other option: leave it in the Command window.
Steps to see today's state: those of `Look K2`, 1 to 8 and 10.

### Defect K-O2 (older, NOT built, item W's window): an axis called like a column stands twice in the pick lists of Campaign Results

1. In a second terminal, `cd` to the root of the tree, then type these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/netlist`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, pick `ngspice_state1`, `OK`.
3. Setup > `Run Directory…`: beside `Directory:` type `~/r10try_wa/run`, `OK`.
4. Simulation > `Campaign…`. Press `Add…`: `Kind` `Design variable`; beside `Variable` type `exit`; beside `List`
   type `1 2`; `OK`. Press `Run Campaign` and wait until the text beside the buttons reads
   `2 of 2 done — 2 ran, 0 failed`. Press `Results…`.
5. Open the list beside `Column` (and those beside `X` and `Y`): it reads `shard`, `exit`, `exit`, `raw`. Pick
   the second `exit`, then the first: both times the Distribution reads `n = 2 of 2 mean 1.5 … min 1 max 2`, the
   axis; the exit codes cannot be picked. The rows of the table are right.
6. To leave: File > `Quit Xschem`; the box `Save State?`: `No`. Then in the second terminal: `cd` and
   `rm -r ~/r10try_wa`.

### Defect K-O3 (older, NOT built, a script's door; Before = After): `ase::campaign_run` called by a script into a run directory that cannot be written raises the system's line

As measured by the second reader on a stand-in simulator, on both codes (`/home/analog/gbs15/R10/Kv/shapes.tcl`,
shape E; `Kv/logs/shapes2.now.log`, `shapes2.before.log`), and by this item's `probe_o4.tcl`: the session's run
directory read-only, a script calls `ase::campaign_run`:
`can't create directory "<run directory>/campaign": permission denied`.
No steps for a hand: the Campaign form's `Run Campaign` does not reach it; its netlist step refuses first with
the session's sentence, `ase: the run directory … cannot be written: make it writable, or set another in Setup >
Run Directory…` (as typed, `reh/logs/O1.txt`).

### Defect K-O4 (older, NOT built, a script's door; Before = After): the campaign folder replaced by a file, `Re-run Point` by a script

As measured by the second reader on both codes (`Kv/shapes.tcl`, shape G): `<run directory>/campaign` removed
and a file put in its place, a script calls `ase::campaign_rerun`: the Command window is told the point's
sentence and the call then raises `can't create directory "<run directory>/campaign": file already exists`.
No steps for a hand: Campaign Results reads its table from that folder, so with the folder gone there is no row
to press.

### Defect K-O5 (older, NOT built; Before = After but for the words): three points that do not start for one cause are three lines

What it does: every point that did not start gets its own line in the Command window; the Campaign form's note
gives the first and counts the others.

1. In a second terminal, `cd` to the root of the tree, then type these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/netlist`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, pick `ngspice_state1`, `OK`.
3. Setup > `Run Directory…`: beside `Directory:` type `~/r10try_wa/run`, `OK`.
4. Simulation > `Campaign…`. Press `Add…`: `Kind` `Temperature`; beside `List` type `27 55 85`; `OK`. Press
   `Run Campaign` and wait for `3 of 3 done — 3 ran, 0 failed`.
5. In another terminal: `cd ~/r10try_wa/run/campaign && chmod a-w shard-0001 shard-0002 shard-0003`
6. Press `Run Campaign` again. At once: beside the buttons `3 of 3 done — 0 ran, 3 failed`, `Status: Error` on
   red, and the first line of the form's note reads `point shard-0001 of the campaign did not start: the point's
   folder /home/<you>/r10try_wa/run/campaign/shard-0001 cannot be written: make it writable (2 more points did not
   start)`.
7. In the other terminal: `chmod u+w shard-0001 shard-0002 shard-0003`.
8. Click in the schematic window and press Alt+F5: the Command window comes to the front; among
   its last lines, in view, are three, one per point: `ase: campaign shard-0001 did not start: the point's folder
   … cannot be written: make it writable`, and the same for `shard-0002` and `shard-0003`.
9. To leave: File > `Quit Xschem`; the box `Save State?`: `No`. Then in the second terminal: `cd` and
   `rm -r ~/r10try_wa`.

## Join with W, J and the others

(The last state, after the second repair pass.)

Checked against the committed siblings (`git show` of J `ba449ebe4`, X `e4fd49a37`, Y `0c6df3400`, U `f2928cd00`,
F `5405887eb`, and R's working copy in `/home/analog/g10r` as it stood; the second reader checked R's `snap_R1`):
in `src/ase.tcl` Y changed `ase::output_card_sources`, F `ase::diff_net`, R `ase::run_ciw_raise` and three
`ase::saved_*` procs; J, X and U changed no proc of that file. **None of them changed a proc this item changed,
and this item changed no proc of `src/ase_window.tcl`.** W is not started: everything below is for its builder
and for the join.

### What became of the two procs item W's builder was told of

`ase::campaign_points_undefined` and `ase::campaign_undefined_line` ARE GONE (removed in the repair pass with the
rule they served: a folder with no record is no longer dashed, and nothing is said of it). Nothing calls them;
a call left anywhere would raise `invalid command name`. The sentence that exists now is
**`ase::campaign_changed_line $k`** (`k` other points whose cells read `-` because a measurement's definition
changed); `ase::campaign_rerun` says it once per press through `::ase::echo`. There is no proc that counts for
a window: the count is made inside `ase::campaign_rerun` over the rows it has just written. If W puts the
sentence on its line (card `Open K-P1`, not built), it can count the same way with
`ase::campaign_point_defs $state $idx` and `ase::campaign_point_def_how $defs $row $rows $sim` (answer
`changed`; the fourth argument, since the second repair pass, is the simulator and may be left out), and
`ase::campaign_point_def_made $defs $row` tells whether the sentence takes its words `(and under one made of
it)`: `ase::campaign_changed_line $k $made`.

**The table's file `campaign/index.tsv` is unchanged in shape**: the same two comment lines, the optional line
of stopped points, the header, a row per point, tabs between cells. A table written by this code loads in the
code before and takes `Re-run Point` there (the reader's `Kv/back.tcl`); a table written by the code before
reads here byte for byte as it did (rows M13a, M13b; `reh/logs/OLD.txt`).

### `src/ase.tcl`: every proc this item changed, what the change must keep, and the rows that catch a wrong join

- `ase::rundir_write_why`: for a state that carries a campaign point (`ase::campaign_get $state point`) the
  folder is `the point's folder` and no second cure is said; for every other state the text is what it was (the
  cure is now `", or set another in Setup > Run Directory…"`, appended). Rows: 2057 P1 to P6b, D1; 2016 C1 to
  C6, D1, D3; 1968 C1, W2, W8; `test_ase_status_bar_says_it_1948`; `test_ase_rundir_1704`.
- `ase::campaign_index_row`: a measurement's cell is read only when `ase::campaign_point_def_how $defs $r $mrows $sim`
  answers `same` or `none`; `defs` is read once per row, only for a point that ran (`$sst ne {}`), and starts as
  `unread`. Rows: 2056 M1 to M20, N1 to N3; 2017 K1 to K7; 1939 I4.
- `ase::campaign_step`: (a) both `did not start` lines say `[ase::campaign_reason_bare …]`; the record
  `campaign_nostart` keeps the reason AS RAISED (the windows strip its `ase: ` themselves). (b)
  `catch {ase::campaign_point_defs_write $state $idx}` stands AFTER `ase::run_deck` has returned and BEFORE
  `ase::campaign_wait`: before `ase::run_deck` it would give a point that did not start a new record beside
  its old results (row M8). Rows: 2058 O1 to O4; 2056 M1, M7, M8, M11; row S12 of `test_ase_simreg_0931` (no
  second `ase::sim_apply_choice`: none was added).
- `ase::campaign_rerun`: (a) `kept`, the other rows of a press that started nothing, read from `$pre` (the text
  `ase::campaign_rerun_dash` answered) through `ase::campaign_index_rows_was`, used only when that table's header
  is this campaign's whole (rows M13a, M14; 2016 C1, C2, C5 and 2017 K4 hold the pressed row and the others).
  (b) the block behind `ase::campaign_index_write` that counts and says the sentence; its loop variable is `mr`:
  `r` is the step's answer and is read after it. Rows: 2056 M14, M15, M18; every `Re-run Point` row.
- `ase::campaign_index_stopped_of`, `ase::campaign_stop_note`, `ase::campaign_index_same_points`,
  `ase::campaign_index_unstarted`, `ase::campaign_index_exits`, `ase::campaign_rerun_undash`,
  `ase::campaign_rerun_other`: the exit column through `ase::campaign_index_exit_col` (with the campaign's count
  of axes where a state is at hand). A join that puts a `lsearch -exact … exit` over a header back reddens 2055
  A1 to A5 and A7. For an axis not called `exit` every answer is what it was (the family suites pass).

### For item W (the Campaign Results window)

- **The table's data are core's.** The window shows `ase::campaign_index_read` through `ase::ui::campres_rows`;
  a `-` in a measurement column may now mean "run under another definition" (beside an exit code 0 and a
  results file). W must not fill a `-` cell from a point's measurement file.
- **The record kept with the table** is not in the table's file and in no variable of a window, a tab or a
  session: it is one file per point, `<run directory>/campaign/shard-NNNN/measurements.defs`. First line
  `# ASE-L: the measurements this point was run with, a name and its definition per line`; then per enabled
  measurement one line, the name in lower case and the definition as one Tcl word, for example
  `a {analysis tran id tran1 kind avg target v(vbg)}` and `c {analysis tran expr 2*a id tran1 kind param}`. The
  definition is the measurement's row without `name` and `enabled`, without keys that hold nothing, keys sorted
  (`ase::campaign_meas_def`). Readers: `ase::campaign_point_defs $state $idx` (a dict, or the word `none` for no
  file, or `unread`), `ase::campaign_point_def_how $defs $row $rows` (`same`, `changed`, `absent`, `none`,
  `unread`). The judging itself is `ase::campaign_point_def_table $defs $rows $sim` (all of today's measurements
  against one record, once, remembered by its arguments' text in `ase::campaign_def_memo`): a join must not
  put a judgement per cell back (row M19 counts them), must keep the words read from the fields joined by a
  blank and without Kind, Analysis and handle alone (a name inside `v(…)` or `i(…)` IS followed: `## Last pass`)
  (`ase::campaign_meas_def_words`; rows N1, N2), and the Resample rows in front of a producer (rows N3, M20).
- **The line for a point that did not start** is still made from `ase::campaign_nostart` by
  `ase::ui::camp_nostart_line`; its reason is shorter now and ends with the cure (`… cannot be written: make it
  writable`). `ase::ui::camp_nostart_fit` still keeps the cure when a path is long (2016 C3, C3b). The rows that
  read that line with the way-home words in front (1983 R6, 2018 B2) match
  `ase: point shard-0001 of the campaign did not start: the point's folder * cannot be written: make it writable`:
  if W edits those rows, keep that pattern.
- `ase::ui::campres_exit_col {hdr}` (W's) agrees with `ase::campaign_index_exit_col $hdr` asked without a
  count; with the session's count of axes core's is exact for the session's own table (two axes in a row called
  `exit` and `raw` are the one case they differ in). The pick lists take a column by name (finding F2).

### The others

- J: `test_ase_campaign_stop_and_front_1946` passes here on both arms; its rows B5 to B8 (J's copy) read the
  stopped line and the names of stopped points, which change only for an axis called `exit`.
- X, Y: the sentence about what the netlister could not work out and the netlist a point runs are untouched;
  the record is written beside the point's netlist, never into it.
- U: this item adds no wait and no busy mark.
- R: its one line each in `ase::ui::camp_run` and `ase::ui::campres_rerun` (the refusal "a run is under way")
  does not meet this item's procs; this item's sentences bring no window forward.
- F: a measurement's definition is its ROW. F changes what an argument that adds or subtracts AC signals MEANS
  under the same text, and the record holds the text, so it cannot tell: a point's figures stay as its own run
  computed them (issue 2056, Limits), also for a point run before F's change, whose earlier figure stays in the
  table until that point runs again. (The first cut dashed such points; the ruled rule keeps them, as the code
  before did.)
- `tests/run_regression.tcl`: four lines of their own before `"headless/test_no_untitled_litter"]` in both
  lists. `src/startup_quiz_bank.tcl`: one entry corrected in place, two added behind
  `rerun-point-keeps-rows-after-new-measurement` under the new topic `Campaign table`.
- `tests/headless/campaign_point_fixture_2016.tcl` is shared with the 2016 and 2017 suites: one more name the
  stand-in can write, off unless the file `meas3` is there.
