# Eleventh round, item M: issues 2134 to 2136 (receipt)

10 December 2026. Copy `/home/analog/g11m` (a linked worktree, detached at the round's trunk
`de78822f8`); nothing committed. Probes, logs and the launchers: `/home/analog/gbs15/R11/M/`
(`suite.sh <arm> <new|pre|old> <suite>`, `batch.sh`, `probe.sh`, `logs/`, `sim/`). The
unrepaired Tcl of the copy's own starting commit is `M/pre_src` (a copy of `src/` with
`ase.tcl` and `ase_window.tcl` from `git show HEAD:`; run as `XSCHEM_SHAREDIR`); the code before
the round is `/home/analog/g11o`, run read-only as `XSCHEM=/home/analog/g11o/src/xschem`. No C
was changed, so nothing was built.

**Procs changed** (full names):
- `src/ase.tcl`: `ase::campaign_index_text` (one more optional argument at the end, `changed`),
  `ase::campaign_index_write` (the same argument, handed on), `ase::campaign_rerun` (the count is
  made before the table is written and written with it), `ase::campaign_rerun_dash` (the count
  at the press's first write).
- `src/ase_window.tcl`: `ase::ui::campres_run_line`, `ase::ui::campres_picks`,
  `ase::ui::campres_columns`, `ase::ui::campres_cols`, `ase::ui::campres_numeric_cols`,
  `ase::ui::campres_pref_cols`, `ase::ui::campres_default_xy`, `ase::ui::campaign_results`,
  `ase::ui::campres_refresh`, `ase::ui::campres_scatter_draw`, `ase::ui::campres_fit_columns`,
  `ase::ui::meas_show_rows` (one `bind`), `ase::ui::meas_note`.
  In repair pass 1 also: `ase::ui::campres_rows`, `ase::ui::campres_exit_col`,
  `ase::ui::campres_again_line`, `ase::ui::campres_say`, `ase::ui::campres_unsay`,
  `ase::ui::camp_left_above_said` (one write of the line each), `ase::ui::label_tip_text`,
  `ase::ui::measurements_dialog` (the note's anchor and its tip), and again
  `ase::ui::campaign_results` (the line's label), `ase::ui::campres_run_line`,
  `ase::ui::campres_refresh`, `ase::ui::meas_note`, `ase::ui::meas_name_left`,
  `ase::meas_name_shadows`.

**Procs added:**
- `src/ase.tcl`: `ase::campaign_index_changed_mark`, `ase::campaign_index_changed`,
  `ase::campaign_changed_count` (the counting loop that stood in `ase::campaign_rerun`, moved
  whole), `ase::meas_name_shadows`, `ase::meas_name_shadow_line`.
- `src/ase_window.tcl`: `ase::ui::campres_pick_names`, `ase::ui::campres_pick_rows`,
  `ase::ui::lbl_campres_changed`, `ase::ui::meas_name_left`. In repair pass 1:
  `ase::ui::label_keep_height`, `ase::ui::label_free_height`, `ase::ui::label_put_over`,
  `ase::ui::campres_line_put`, `ase::ui::campres_line_width`.

**Named in the plan row and NOT changed:** (`ase::ui::campres_exit_col` and
`ase::ui::campres_rows` were not changed in the first pass and ARE changed in repair pass 1)
`ase::campaign_changed_line`, `ase::ui::meas_tab_rows`, `ase::ui::meas_forget`,
`ase::ui::meas_kind_changed`, `ase::ui::campres_reason_front`, `ase::ui::campres_word_back`.
No C function was changed. All three numbers are used.

## What is built

(This section, the rows, the runs, the user's form and the findings below are the FIRST pass's
record. `### Repair pass 1`, near the end, says what changed since: the sentence of issue 2136
only where the bench has such a net and not for an Expression row; the line of issue 2135 on
one line; the Measurements form standing still; the corner of two axes called `exit` and
`raw`. Where the two differ, the repair pass holds. The cards are at the end, up to date.)

### Issue 2134 (card `axis-called-like-a-column-...` -> `apart`)

Today, measured first (the code before the round and the copy's starting commit, the suite's
rows `M2134-D` on the display arm; and in the user's form, `## The user's form`): over an axis
called `exit` the lists read
`shard exit exit raw`; the second and the third entry both gave `n = 2 of 2 mean 1.5`. The
card's Today holds, but for one thing: it says the headings read `shard exit exit raw`; as
DRAWN they read `shard`, an empty heading, `exit`, `raw` (finding F1).

Built: the lists hold pick names (`ase::ui::campres_pick_names`): a header with no clash is
itself; in a clash the table's own column keeps its name, an axis reads `<name> (axis)`, a
measurement `<name> (measurement)`; a pick is read from the rows under the pick names
(`ase::ui::campres_pick_rows`) by the Distribution (`ase::ui::campres_refresh`) and the Scatter
(`ase::ui::campres_scatter_draw`); the defaults the window opens on are pick names and leave the
table's own columns out where they are called like the bench's (`ase::ui::campres_pref_cols`).
The table's columns are addressed by their place (finding F1's cure). The table's headings,
the index file and an exported file keep their names: the card's words name the lists.
Other clashes (`shard`, `raw`, a measurement called like a column, an axis and a measurement
of one name): the same rule, rows `M2134-A2` to `A5`, `M2134-D5`.

### Issue 2135 (card `the-sentence-about-dash-cells-...` -> `writer`)

Today, measured first (rows `M2135-D1` on the code before): after the press the line above the
table reads the table's own line and nothing else in both windows. The card's Today holds.

Built: the press counts (`ase::campaign_changed_count`: the loop that made the Command
window's sentence, moved out of `ase::campaign_rerun` unchanged) and writes the count into
`index.tsv` as a comment line behind the stopped-points line (`ase::campaign_index_text`), at
both writes of the press (`ase::campaign_rerun_dash`, `ase::campaign_rerun`). The line above
the table (`ase::ui::campres_run_line`) reads it (`ase::campaign_index_changed`) and writes
`ase::ui::lbl_campres_changed` behind the table's own line and behind what that line says the
netlist lacks. Nothing else writes the line: a refusal takes the whole line as before, a run
under way has its own line. No window counts by its own measurements. A table with no count
reads as today; a table's text with no count is byte for byte the text of before (row
`M2135-C8`). The Command window's sentence is as it was.

Nothing of issue 1940's entries was needed: the line above the table is the Campaign Results
window's own (`$w.run`), written by `ase::ui::campres_run_line` at every repaint; the status
bar of the session window is not touched.

### Issue 2136 (card `measurement-of-a-net-reads-a-dash-...` -> `say`)

Today, measured first with the real simulator (one run each, 2 threads, a throwaway HOME;
`M/sim/shadow.cir`, the lines ASE-L writes for the three rows, taken from the adapter by
`M/p_block.tcl`): the card's Today holds on the user's build (`top` fails: `-`; `e` = 1.001,
twice the average 0.5005). ON A STOCK SIMULATOR (45.2) `top` reads 0.5005: the average, a
wrong figure (finding F2). A row in front of `vbg` reads the net on both.

Built: `ase::meas_name_shadows` (for a row: the rows behind it that reach the simulator, read
the same analysis and hold `v(<its name>)`), `ase::meas_name_shadow_line` (the sentence), said
in the form's note by `ase::ui::meas_note` where the row has no refusal of its own, and when
the Name field is left (`ase::ui::meas_name_left`, bound in `ase::ui::meas_show_rows`). The name
is not refused. NARROWER READING BUILT: the sentence stands at the row whose NAME it is, not at
the row that reads `v( )` (Open M3).

## The rows, and how each was seen red

Each suite was run on the unrepaired Tcl of the copy's starting commit (`pre`) and on the code
before the round (`old`), both arms; the red sets are the same on both.

| suite | arm | new | red on `pre` and on `old` | green on both (held) |
|---|---|---|---|---|
| `test_ase_campres_picks_apart_2134` | `--nogui` | 10 checks | A1 to A10 | none |
| | display | 16 checks | A1 to A10, D1 to D5 | D6 (a table with no clash) |
| `test_ase_campres_dash_count_2135` | `--nogui` | 10 checks | C1 to C7, C9, C10 | C8 (the text with no count) |
| | display | 16 checks | C1 to C7, C9, C10, D1, D3, D5, D6 | C8, D2 (Close in view), D4 (no count after the cure) |
| `test_ase_meas_name_like_net_2136` | `--nogui` | 8 checks | N1, N2, N4 to N8 | N3 (the verdicts) |
| | display | 14 checks | N1, N2, N4 to N8, F1 to F4 | N3, F5 (OK takes the list), F6 (no such row) |

How the reds read: the rows that call a NEW proc (`M2134-A1` to `A7`, `A9`, `A10`; `M2135-C2`,
`C4`, `C5`, `C6`, the reader's part of `C1`, `C3`, `C7`, `C9`; `M2136-N1`, `N2`, `N4` to `N8`)
are red by `invalid command name`; they pin the rule, not the fault. The rows that show the
fault itself on the unrepaired code: `M2134-A8` (`exit` for `exit (axis)`), `M2134-D1` (the
lists `shard exit exit raw`), `D2` (the third entry reads `mean 1.5`), `D3`, `D4` (the headings
`shard {} exit raw`), `D5`; `M2135-C1`/`C3`/`C7`/`C9` (no count line in the file), `D1`, `D3`,
`D5`, `D6` (the line without the count); `M2136-F1` to `F4` (an empty note).
Logs: `M/logs/<suite>.<arm>.<pre|old|new>.log`.

Row `M2135-C10` (the count is in the file while the simulator holds the point) was added with
the count at the press's first write (`ase::campaign_rerun_dash`); it is red on `pre` (no count
line while the point is held, nor after: `logs/test_ase_campres_dash_count_2135.nogui.pre.c10.log`);
it was not run against my own first cut, which wrote the count at the point's end only.

**An older row turned, with its reason** (point 68): row `D1` of
`tests/headless/test_ase_campaign_meas_meaning_2056.tcl` pinned the line above the table after
such a press as `The run written WHEN: 2 of 2 points ran, 0 failed.`; that is the rule this card
replaces. It went red on the display arm at the first family run
(`logs/test_ase_campaign_meas_meaning_2056.gui.new.log` holds the last run; the red is quoted in
`logs/summary.family.txt`), and now expects the line with the count behind it; the comment over
row `D2`'s two `note:` lines names row `M2135-D1`. No other registered suite pins that line
after a press that turns cells (the suites that quote `2 of 2 points ran, 0 failed.` change no
definition: 2055, 1985, 1965, 2017; all green).

## What was run

Every start went through `sh /home/analog/gbs15/R11/ok_to_run.sh && nice -n 15 ionice -c 3 ...`
(`M/suite.sh`, `M/batch.sh`, `M/probe.sh`, `M/reh/typed.sh`), one process tree at a time, with
`env -u DISPLAY AUDIT_DISPLAY=private`; a suite through `tests/headless/run_suites.sh
[--nogui|--logdir]`. The verdict lines are in `M/logs/summary.<batch>.txt`, the logs in
`M/logs/<suite>.<arm>.new.log` (the last run of each).

**The last pass** (09:50 to 09:58 by `date`, after the last change of the code and of the papers;
`summary.final.txt`): 50 runs, 50 `PASS`.

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_ase_campres_picks_apart_2134` (mine) | 10 | 16 | 16 |
| `test_ase_campres_dash_count_2135` (mine) | 10 | 16 | 16 |
| `test_ase_meas_name_like_net_2136` (mine) | 8 | 14 | 14 |
| `test_ase_campaign_meas_meaning_2056` (one row turned) | 28 | 32 | 32 |
| `test_ase_campaign_axis_any_name_2055` | 10 | 12 | |
| `test_ase_campres_other_window_after_campaign_2088` | 2 | 14 | |
| `test_ase_campaign_nostart_ase_once_2058` | 6 | 6 | |
| `test_ase_campaign_point_folder_sentence_2057` | 8 | 10 | |
| `test_ase_campaign_1462` | 177 | 177 | |
| `test_ase_campaign_gui_1464` | 78 | 164 | |
| `test_ase_rerun_point_keeps_rows_2017` | 7 | 9 | |
| `test_ase_campaign_says_why_1947` | 7 | 17 | |
| `test_ase_campaign_rerun_running_dash_1985` | 13 | 31 | |
| `test_ase_dialogs` | 38 | 408 | |
| `test_ase_meas_in_measures_1768` | 122 | 189 | |
| `test_ase_form_buttons_in_view_1925` | 0 (display only) | 28 | |
| `test_issue_stamp` | 102 | 102 | |
| `test_home_isolation` | 123 | 123 | |
| `test_startup_quiz` | 611 | 696 | |
| `test_ase_saved_results_1705` | 79 | 92 | |
| `test_registered_banner_1626` | 10 | 10 | |
| `test_ase_simchoice_1395` | 31 | 31 | |
| `test_no_untitled_litter` | 21 | 21 | |

**The suites a grep of `tests/` finds for the procs I changed and the lines I reworded** (point
68; 09:36 to 09:42, after the last change of the code; `summary.rest.txt`): 40 runs, 40 `PASS`
(checks on `--nogui`, on the display): `test_ase_campaign_form_and_close_1966` 2, 25;
`test_ase_campaign_form_follows_1940` 0, 44; `test_ase_campaign_rerun_running_dash_1985` 13, 31;
`test_ase_campaign_stop_and_front_1946` 18, 38; `test_ase_campaign_stop_entries_1965` 9, 30;
`test_ase_campaign_supply_line_1967` 6, 11; `test_ase_campaign_while_running_1939` 13, 22;
`test_ase_campres_above_form_after_point_2087` 2, 12; `test_ase_core` 696, 696;
`test_ase_dialogs` 38, 408; `test_ase_form_buttons_in_view_1925` 0, 28;
`test_ase_meas_in_measures_1768` 122, 189; `test_ase_recreate_names_the_bench_2089` 2, 9;
`test_ase_rerun_point_bench_words_2018` 2, 15; `test_ase_rerun_point_empty_folder_2016` 8, 12;
`test_ase_run_campaign_checks_1932` 5, 25; `test_ase_stopped_run_and_exit_1964` 15, 20;
`test_ase_way_home_three_doors_1983` 2, 20; `test_ase_wheel_over_dropdown_1934` 0, 9;
`test_netlist_unworked_line_said_1989` 19, 26.

**The `skip:` lines** (point 75). Mine: one line each on `--nogui`, naming the display rows
(`M2134-D1 to D6`, `M2135-D1 to D6`, `M2136-F1 to F6`); those rows ran on the display arm and
on `--logdir`; no line of mine names an arm that was not run. Others': the display rows of the
family's suites on `--nogui`; `test_no_untitled_litter` row `G1` on both arms (`not started by
tests/run_regression.tcl`: a row only the full regression runs).

**1366x768 under openbox** (`AUDIT_SCREEN=1366x768x24 AUDIT_WM=openbox`, the three suites on the
display arm, before the count at the press's first write was added): 16, 15, 14 checks, green
(`logs/*.gui.new.1366.log`).

**The unrepaired code**: `suite.sh <arm> pre <suite>` and `suite.sh <arm> old <suite>`, both arms,
the three suites: the table of the rows above.

**Reds on the way, and what each was**: row `A9` of `test_startup_quiz` twice (a question of 250
characters, an option of 141 and then 117: my texts, shortened); row `D1` of
`test_ase_campaign_meas_meaning_2056` on the display arm (the old rule, turned); row `M2134-D4`
on my own first cut (the empty heading: finding F1, cured). No suite timed out; none was
rerun for a load.

**The simulator** (one run at a time, 2 threads by the `.spiceinit` of a throwaway HOME):
`M/sim/shadow.cir` on the user's build (`/home/analog/gbs15/R9/simbin/ngspice`) and on stock 45.2
(`/usr/bin/ngspice`); the decks ASE-L renders (`M/p_deck.tcl` -> `M/sim/full/*/deck.cir`) for the
card's rows and for the cure, on both; three starts in the user's form (two campaign points and
two points run again each).

## Files changed (`git status --short`)

```
 M src/ase.tcl
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M tests/headless/test_ase_campaign_meas_meaning_2056.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2134-an-axis-called-like-a-column-is-told-apart-in-the-pick-lists-of-campaign-results.md
?? doc/claude/issues/2135-the-count-of-cells-turned-to-dash-is-kept-with-the-campaigns-table-and-read-by-every-windows-line.md
?? doc/claude/issues/2136-the-measurements-form-says-one-sentence-when-a-measurement-is-called-like-a-net-a-later-row-reads.md
?? doc/claude/left_1915_batch/receipts/R11-M-fix.md
?? tests/headless/test_ase_campres_dash_count_2135.tcl
?? tests/headless/test_ase_campres_picks_apart_2134.tcl
?? tests/headless/test_ase_meas_name_like_net_2136.tcl
```

Before the work: 0 lines. After: 12 (5 changed, 7 new).

Registration: the three suites are in BOTH lists of `tests/run_regression.tcl`, as lines of
their own behind `"headless/test_results_select_is_logged_2120"` and in front of
`"headless/test_no_untitled_litter"`, which stays last.

Quiz (`src/startup_quiz_bank.tcl`, behind `campaign-value-only-under-its-own-meaning`):
`campaign-results-axis-called-like-a-column` and `campaign-dash-count-on-the-line-above-the-table`
under `Campaign table` (2 before, 4 now), `measurement-called-like-its-net` under `Measurements`
(5 before, 6 now: FULL). One is a false statement (`kind myth`), two are multiple choice, so the
share of false true/false statements does not fall. No existing question was made wrong: the
proof of `campaign-value-only-under-its-own-meaning` quotes
`ase::campaign_changed_line $k` in `ase::campaign_rerun`, which is still there.

## Join

- **None of my procs was changed by a committed unit of the round** (the driver's
  `git log -L`; I changed nothing in `ase::ui::camp_run` or `ase::ui::campres_rerun`, item G's).
- **Item J** (`/home/analog/g11j`, uncommitted; read on 10 December): its diff of
  `src/ase_window.tcl` touches `ase::ui::close`, `ase::ui::pane_click`, `ase::ui::populate`,
  `ase::ui::do_load_state_from`, `ase::ui::nocards_show`, `ase::ui::do_netlist_recreate`,
  `ase::ui::left_above_said`, `ase::ui::do_run`, `ase::ui::do_run_existing` and adds lines
  behind `ase::ui::home_words_down`. It does not touch `ase::ui::campres_run_line`. No shared
  proc. The meeting to look at: `ase::ui::home_words_down` and `ase::ui::campres_home_front`
  compare the label above the table with `<words> <reason>`; my count is never part of a
  reason's line (a reason is written by `ase::ui::campres_say`, whole), so neither comparison
  sees it. I do not use `ase::ui::status_why`.
- **Item T part 2** (`ase::ui::status_why`): not used here.
- **Item S** (`ase::ui::value_cell`, `src/calculator.tcl`): not touched. The Value cells of a
  row that reads `v(<name>)` behind a measurement of that name are as they were.
- **Item K** (`/home/analog/g11k`, uncommitted; where Campaign Results comes up): K changes a
  proc this item changes, `ase::ui::campaign_results`: one line where the toplevel is made
  (`catch {ase::ui::campres_aside_arm $key $w}`, issue 2133). This item changes the same proc
  further down: the label of the line above the table (its anchor, its `<Configure>` binding,
  which now calls `ase::ui::campres_line_width`, and `ase::ui::tip_attach`), the headings (by
  place) and the three lists (pick names). Both stay; the hunks do not meet. My first receipt
  said K does not touch a proc of this item: that was wrong.
- **The second reader's "For the join", whole** (`/home/analog/gbs15/driver/verify11_M.md`):
  - "The receipt's list of procs is whole against `git -C /home/analog/g11m diff`: every proc
    the diff changes or adds in `src/ase.tcl` and `src/ase_window.tcl` is named there. Of the
    neighbours J, K, S and B only **K** changes a proc this item changes:
    `ase::ui::campaign_results`. K adds one line where the toplevel is made; M changes the
    headings (by place) and the three lists (pick names) further down: both stay."
  - "A merged copy must run, at 1366x768 and 1920x1080 under openbox: K's suite of issue 2133
    and `test_ase_campres_dash_count_2135` (row D2), and once by hand two session windows with
    a count standing: this item makes the window a line or two taller (1920x1080) or moves it
    to y=0 (1366x768) when the count comes, and K listens to `<Configure>` for a second and a
    half after the window's first look."
  - "No stand-in in `tests/` takes the changed argument lists (`ase::campaign_index_write`,
    `ase::campaign_index_text`: the new argument is last and optional)."
  - Since repair pass 1 the window no longer grows or moves for the count (row `M2135-D7`), so
    the reason of the second point is gone; the merged copy still runs K's suite of issue 2133
    with `test_ase_campres_dash_count_2135` (rows D2 and D7) at both sizes, because the line's
    label now refits itself on its own `<Configure>` (`ase::ui::campres_line_width`) inside
    the second and a half that K listens.
  - The list of procs after repair pass 1 is at the head of this receipt; of them only
    `ase::ui::campaign_results` is K's too.
- **`tests/run_regression.tcl` and `src/startup_quiz_bank.tcl`**: three lines in each list and
  one block of three questions; at a merge check `info complete` of the bank and the topic
  `Measurements` (FULL with mine: another item's question there must take another topic).
- **A suite that compares the whole text of `index.tsv`** after a press that turns cells meets
  one more `#` line. Of the registered suites only this item's rows do; the readers in the
  family's suites drop `#` lines (`t_index`) or pick the stopped line by its words
  (`t_stopline`). Row `D1` of the 2056 suite pinned the LINE above the table and was turned (see the rows).
- **The older issue files**: issue 2055 (Limits, its second point; Open 1) and issue 2056 (Open 2;
  its Limits about a net called like a measurement) name what issues 2134 to 2136 now build. I
  did not edit them (their stamps count their open points): a pointer there, and their `open=`,
  are the ledger pass's.
- **What I searched before building** (point 76): `doc/claude/issues` for the marks `THE RULING IS
  STILL THE USER'S` and `for me` beside the words `campaign results`, `pick list`, `index.tsv`,
  `Measurements form`, `called like`: no file; `tests/headless/owed.sh show` (read only): no entry
  on these subjects. The three cards are the user's own answers, none delegated.
- **A port to the other tree**: `ase::campaign_index_text`'s and `ase::campaign_index_write`'s
  new argument is the LAST and optional; a build without this issue reads a table with the
  count line as it reads any comment line, and writes the next table without it.

## The states beside the item, and what each did

- **A second ASE-L session window on the same run directory**: rows `M2135-D1`, `D4`, `D5`
  (both lines read the file's count; the second window's press writes its own count).
- **`Re-run Point` under way**: the line is the point's, as before; the file holds the count
  from the press's first write. Row `M2135-C10` reads the file while the simulator holds the point.
- **A campaign under way**: the line is the campaign's (`ase::ui::campres_running`); the
  campaign's writes of the table carry no count. By the code; not driven in a row.
- **A table from before** (no count line), a line that does not read: row `M2135-C6`.
- **A press that is refused**: the file as it was, byte for byte: row `M2135-C4`.
- **A run directory that cannot be written**: `ase::campaign_rerun` refuses before anything is
  written (issue 1985), so nothing of mine is reached. By the code; not driven.
- **No display**: rows `A`, `C`, `N` of the three suites run there; nothing of mine calls
  `winfo` on that road (`ase::ui::campres_pick_names`, `ase::ui::campres_pick_rows`,
  `ase::ui::campres_default_col` are asked with no window in rows `M2134-A8` to `A10`).
- **Two tabs, a block one level down, the autosave, a read-only sheet**: nothing of this item
  reads or writes the sheet.
- **1366x768 under openbox**: the three suites' display rows were run there once more
  (`logs/*.gui.new.1366.log`): green; `Close` of Campaign Results with the longer line has its
  lower edge at 704 of 768 (`logs/d2135.direct1366.log`), the form's `OK` is in view with the
  sentence (rows `M2136-F1`, `F3`).
- **The session log**: nothing of this item writes a line there, and nothing it does is an
  action of the log (a pick in a list of Campaign Results was not logged before and is not
  now). The three suites pass with the log on (`--logdir`).

## What changed that nobody asked for

Measured against the Tcl of before (`M/pre_src`) by the suites' held rows and by reading the diff:

1. The heading over an axis called like a column is drawn (it was empty), and the width a
   value needs goes to its own column (F1; issue 2134's "What it does now").
2. Over such an axis the window opens with `Column` reading `exit (axis)` where it read `exit`:
   the same column under its pick name.
3. `index.tsv` holds one more comment line after a press that turns cells (issue 2135): a
   script that reads the file by line number, not by skipping `#` lines, would see the header
   one line lower. The format's rule is that the header is the first line that is no comment
   (the comment above `ase::campaign_index_cell`), and the stopped-points line already moved it.
4. The Measurements form reads what is in the form into its working copy when the Name field
   is left (`ase::ui::meas_harvest`), where it did so only at a rebuild. The working copy is
   what OK takes and Cancel drops, as before.
5. Over an axis called like a column the Campaign Results window is narrower than it was IN
   THE USER'S FORM (the bench `tb_bandgap`; three measurements: 1038 pixels where it was 1128;
   four: 1169 where it was 1259): the axis column now has the width of any other
   column, where it stood at the widget's default. On the suites' bench the width is the same
   before and after (the second reader's `geom` rows).
6. (First cut, REPAIRED in repair pass 1.) While the count stood the line above the table had
   two lines in the user's form and three over a table of five columns; the window grew at
   1920x1080 and the table gave way at 1366x768. Now the line keeps its one line and the
   window, the table and the button row do not move for the count (row `M2135-D7`).
6b. (First cut, REPAIRED in repair pass 1.) The Measurements form was refitted and moved when
   the Name field was left. Now it keeps its size and place (rows `M2136-F7` to `F9`).
7. Nothing else: a table with no clash, a table with no changed cell and a list with no such
   row read as before (rows `M2134-A6`, `A10`, `D6`; `M2135-C8`; `M2136-N3`, `F6`).

## Decisions that are the user's

See `## Cards` for the cards; in short: Confirm M1 (the pick names), Confirm M2 (the words on
the line), Open M3 (the sentence at the reading row too), Open M4 (a stock simulator shows a
wrong figure), Open M5 (the headings), Open M6 (whose press the count is).

## Gaps I know of

- **In the user's form** (see `## The user's form`) ONE session window was driven; the second
  session window on the same run directory is the suite's (rows `M2135-D1`, `D4`, `D5`, on the
  suites' bench with the stand-in simulator).
- In the user's form the design variable `exit` and the campaign's axis over it were set by
  script (the state as the forms leave it), not typed into the Variables pane and the axis
  form; the three measurements, the run directory, the change of Kind, the picks and the
  presses went through the forms. Only `Column` was picked there; the Scatter's `X` and `Y`
  are the suite's row `M2134-D3`.
- The rows `M2136-F3`, `F4` generate `<FocusOut>`; the real keyboard leaving the Name field was
  driven in the user's form (the next field typed into).
- `ase::meas_name_shadows` looks for `v(<name>)` only, in the same analysis only; a row behind
  on another analysis was not measured with the simulator.
- The cure of issue 2136's sentence was followed with the simulator, by hand, on the decks ASE-L
  itself renders (`M/p_deck.tcl`, `M/sim/full/`): with the measurement renamed `vbg_avg`, `top`
  reads 1 (the net's maximum) on the user's build and on stock 45.2. It was not followed in the
  product's windows with a real run.
- Time at the user's size (point 72), the stand-in simulator, 40 points and 75 measurements, one
  `Re-run Point` (`M/p_time.tcl`, under the 4 GB ceiling; the machine was loaded, so each figure
  is one sample of a noisy clock): before 551 to 852 ms over three runs of three presses, after
  645 to 794 ms over four runs; no difference outside the noise. The count is made twice a
  press; a row with no `-` under a measurement is skipped before its folder's record is read.
  Peak memory 33.5 MB before and after. The form's finder over 75 rows that all read
  `v(vbg)`: 7.9 ms per note.

## The user's form

`M/reh/typed.sh <name> <seconds> <WxH> <probe>` (after item G's launcher, with its libraries
read from `/home/analog/gbs15/R11/G/reh/` and its copy of the user's settings copied into a
throwaway HOME under `M/reh/`): the card's terminal lines of the earlier rounds, verbatim
(`M/reh/typed/lines_wa.txt`: a scratch workarea `~/r11try_wa` with a copy of `sky130A`, the
start line `./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch
--norecent --netlist_path ~/r11try_wa/sim`), off screen under openbox, the Tip of the day on
and closed with its Close, Tools > `Launch ASE-L`, Session > `Load State`, the real simulator
(`/home/analog/gbs15/R9/simbin/ngspice`, 2 threads). The steps are `M/reh/m1.tcl`; the logs
`M/reh/logs/m1_1366.txt`, `m1_1920.txt` (this copy) and `m1_before_1366.txt` (the code before
the round, `TREE=/home/analog/g11o`, read only: `git status` there is empty after it). The
tree's `sky130A` is unchanged after each run and holds no autosave file (the logs' last lines).

| step | before the round, 1366x768 | now, 1366x768 and 1920x1080 |
|---|---|---|
| Outputs > `Measurements…`, `Add` three times: `vbg` Average of `v(vbg)`, `top` Maximum of `v(vbg)`, `e` = `v(vbg)+v(vbg)`; the row `vbg` clicked | note empty | the sentence, in view; `OK` in view (form's lower edge 583 of 768) |
| the name changed to `vbg_avg`, keys only | note empty | the sentence still (nothing at a key) |
| the keyboard taken to `Signal` | note empty | note empty |
| the name typed back, the keyboard taken to `Signal` | note empty | the sentence |
| `OK`; a campaign of two points over the design variable `exit` (1, 2), `Run Campaign` (31 s) | `vbg` 1.16865e+00, `top` `-`, `e` 2.337292e+00 | the same figures |
| `Results…`: the headings as drawn | `shard`, EMPTY, `exit`, `raw`, `vbg`, `top`, `e` | `shard exit exit raw vbg top e` |
| the lists beside `Column`, `X`, `Y` | `shard exit exit raw vbg top e` | `shard`, `exit (axis)`, `exit`, `raw`, `vbg`, `top`, `e` |
| `Column`, the second entry; the third | both `mean 1.5 ... min 1 max 2` | `exit (axis)`: `mean 1.5 ... min 1 max 2`; `exit`: `mean 0 ... min 0 max 0` |
| `Measurements…`, Kind of `vbg` to Maximum, `OK`; row 1, `Re-run Point` | line: `The run written ...: 2 of 2 points ran, 0 failed.`; row 2 reads `- - -`; the Command window's sentence once | the line and behind it `1 point reads - under a measurement whose meaning changed since it ran: press Re-run Point on that row, or Run Campaign.`, in view; `Re-run Point` and `Close` in view; the Command window's sentence once; the file holds the count line |
| where the window stands with it | 1128x690, lower edge 710 of 768, the line 24 pixels high | 1366x768: 1038x690, lower edge 710 of 768, the line 44 pixels high (two lines; the window no taller). 1920x1080: 1038x748 where it was 1038x728 (one line taller), lower edge 768 of 1080 |
| the cure: row 2, `Re-run Point` | (not said) | the line is the table's own again; every cell holds a figure |

Also read there: with the card's rows the campaign's table reads `-` under `top` and twice the
measurement under `e` on the user's build, as the card says (F2 is about a stock simulator).
The Results window is 90 pixels narrower over an axis called `exit` than before: the axis
column, whose width was never set, stood at the widget's default (F1).

## Findings

(The first pass's; after the second reading: F1 is Defect M7, F2 is Defect M4, F3 is Defects
M8 and M9, both cured in repair pass 1 for the session's own campaign, F4 is Defect M10.)

### F1 (MEDIUM, older, CURED): the heading over an axis called like a column is empty

Before the round and at the copy's start, over an axis called `exit`, the table's headings as
drawn are `shard`, nothing, `exit`, `raw` (row `M2134-D4` red: `{shard {} exit raw}`). The
widget takes a column's name for the last column so called, so `ase::ui::campaign_results` and
`ase::ui::campres_columns` set the second `exit` twice and `ase::ui::campres_fit_columns`
widened it for the axis values. Cured in this item: the columns by their place.

### F2 (HIGH by the round's rule: a wrong figure with a green end; older; the card's own subject; NOT cured beyond the sentence)

On a stock simulator (45.2) the row behind a measurement called like its net reads a FIGURE:
`top` = the maximum of `v(vbg)` reads 0.5005, the average, in a run that ends well (`-` on the
user's build). `M/sim/shadow_stock.meas`, `M/sim/shadow_fork.meas`. The user chose the
sentence; it is said at the row called like the net only (Open M3, Open M4).

### F4 (LOW, older, not cured): the note under the Measurements form is not written anew when a field is left

Read in the user's form: after `Signal` is typed the note still reads `'vbg' needs a value for
Signal`, until the row is shown again (`ase::ui::meas_note` is called at a rebuild and at a
change of Analysis or Enable). With this item it is also written when the Name field is left,
and only then. So the sentence of issue 2136 does not come at the moment the reading row's
`v(vbg)` is typed, nor go when it is taken out; it follows at the next time the row `vbg` is
shown. Issue 2136, Limits. Cure's size: the same call when any field of the form is left.

### F3 (LOW, older, KNOWN: issue 2055, Limits; not cured): two axes called `exit` and `raw`, in that order

`ase::ui::campres_exit_col` takes the first `exit` that `raw` follows: with the axes `exit`
and `raw` side by side the axis pair is taken for the table's own columns (the line above the
table, the rows of points that did not run, and now the pick names, which inherit it). Issue
2055's Limits say why it is not cured ("it needs the count of axes in the file"); issue 2134's
Limits name it. Not driven.

## What the driver must decide

- Open M3 (issue 2136): the sentence at the reading row too. Recommended: yes.
- Open M4 / F2: on a stock simulator the row behind reads a wrong figure, not `-`.
- F4: the form's note is stale after a field other than Name is typed (older).

## Time and load

Start 08:46 by `date`; the last pass ended 09:58. The guard waited three times, 1200 s in all
(60 s, 780 s, 360 s: the load was over 14, up to 29; no HOLD was met). No start of mine was
made at a load over 14; never two process trees of mine at once (a run that outlasted the
tool's three minutes went on in the background by the harness, and nothing else was started
until it had ended). Nothing was signalled. The scratch copies: `M/pre_src` (17 MB, the
unrepaired Tcl), the throwaway HOME of the rehearsal (removed after each run by the launcher).

## Lessons for `doc/claude/TEST_LESSONS.md` (not written there: several items change it)

- A `ttk::treeview` takes a column's NAME for the last column so called: with two columns of
  one name, `heading <name>` and `column <name>` reach only the second. Address a column by its
  place (`#<n>`), and read a heading in a row the same way (row `M2134-D4`).
- `run_suites.sh` prints a suite's `FAIL` and `skip:` lines only: a `note:` of a run that passes
  is not shown. A measurement that an open card needs is a row, or is read from a direct run
  (`gated_xschem.sh --script <suite>`).
- A pick in a readonly `ttk::combobox` as the user makes it: `<w> current <k>`, then
  `event generate <w> <<ComboboxSelected>>`; setting the text variable to a name cannot pick the
  second of two entries that read the same.
- Rows `M2136-F3`, `F4` generate `<FocusOut>` on the Name field; they do not move the keyboard.

## Repair passes

### Repair pass 1

10 December 2026, after the second reading (`/home/analog/gbs15/driver/verify11_M.md`) and the
driver's rulings R1 to R7 (`/home/analog/gbs15/R11/rulings11_M1.md`), both read whole before a
line was changed. By `date`: the pass was read in at 10:43:55, its last run ended at 11:27:36, 60
minutes given. The guard never made me wait in this pass (0 s; `M/logs/guard.waits`); the
load stood between 7.5 and 10.2.
Nothing committed; no schematic of the tree saved; nothing written outside `/home/analog/g11m`
and `/home/analog/gbs15/R11/M/` (the reader's probes were copied into my folder before a run:
`M/r1_p6_line.tcl`, `M/r1_p5_form.tcl`, `M/r1_p5b_away.tcl`, `M/r1_p1b_product.tcl`,
`M/reh/r1_m1v.tcl`).

**The first cut, kept to see rows red on it.** I had not kept the first cut's Tcl. It is
rebuilt in `M/cut1_src`: the Tcl of the copy's starting commit (`M/pre_src`) with the second
reader's diff of my first cut (`Mv/diff/ase.diff`, `ase_window.diff`, `quiz.diff`) applied by
`patch`; `suite.sh <arm> cut1 <suite>` runs it as `XSCHEM_SHAREDIR`. "Red before" below means
red on that code.

| ruling | what is built | rows red on the first cut, green now | rows that hold |
|---|---|---|---|
| R1 | NOTHING. Open M4 is Defect M4 with four options sized by reading; Open M3 names it | | |
| R2 | at the cause: the place of the table's own columns is asked with the session's campaign's number of axes | `M2134-E1`, `E2` | `M2134-E3` (a table with no campaign known keeps the older guess) |
| R3 | the sentence only where the bench has a net of that name; an Expression row is not counted | `M2136-N1`, `N9`, `N10`, `N11`, `F1`, `F2`, `F3`, `F4` | `N2` to `N8` (`N5`, `N6` now name a row of another Kind) |
| R4 | the line above the table keeps one height: the count is CUT where the line ends, whole in the line's tip | `M2135-D7` | `M2135-D1` to `D6`, row `D1` of the 2056 suite (the label still holds the whole line) |
| R5 | no refit and no move at a leave of the Name field; nothing when the keyboard goes to another window | `M2136-F7`, `F8`, `F9` | `F5`, `F6` |

**R2, at the cause** (13 lines of code in two procs; no row of issue 2055 turned: its suite is
green on both arms). `ase::ui::campres_rows`, the one reader of a window's rows, asks
`ase::campaign_index_same_points` whether the table's header up to `exit raw` is the one the
session's campaign writes, and if so remembers the place `ase::campaign_index_exit_col` gives
with that campaign's number of axes; `ase::ui::campres_exit_col` answers that place for that
header and the older guess for any other. All its callers follow: the pick names
(`ase::ui::campres_pick_names`), what the window opens on (`ase::ui::campres_pref_cols`), the
line above the table (`ase::ui::campres_run_line`: Defect M9), the `-` of a point that did not
run (`ase::ui::campres_unrun_rows`), the form's line and the status word. Rows on
product-written tables (the stand-in simulator, both arms): `M2134-E1` (axes `exit` 3, 4 and
`raw` 5, 6, one measurement, four points: the header on disk `shard exit raw exit raw vavg`;
the lists `shard`, `exit (axis)`, `raw (axis)`, `exit`, `raw`, `vavg`; each pick's column
against the file: `3 3 4 4`, `5 5 6 6`, `0 0 0 0`, `7 7 7 7`; opens on `vavg` against
`exit (axis)`; the line `4 of 4 points ran, 0 failed.`), `M2134-E2` (a third axis `x` in front,
no measurement, eight points: opens on `raw (axis)`, its last axis as before the round, not on
the exit codes; `8 of 8 points ran, 0 failed.`), `M2134-E3` (the header alone, no campaign
known: the older guess). In the WINDOW, the second reader's probe copied and run on the
repaired code: `M/r1/p1b/record.txt`:
`exitraw` (header `shard exit raw exit raw vavg`): the lists `shard`, `exit (axis)`,
`raw (axis)`, `exit`, `raw`, `vavg`; the window opens on Column `vavg`, X `exit (axis)`, Y
`vavg`; each entry picked reads its own column (`exit (axis)` min 11 max 12, `raw (axis)` min
21 max 22, `exit` mean 0, `vavg` mean 7); the line `4 of 4 points ran, 0 failed.`. `xexitraw`
(header `shard x exit raw exit raw`): the lists `shard`, `x`, `exit (axis)`, `raw (axis)`,
`exit`, `raw`; opens on Column `raw (axis)`, X `x`, Y `raw (axis)`; `x` 11 to 12,
`exit (axis)` 21 to 22, `raw (axis)` 31 to 32, `exit` mean 0; the line `8 of 8 points ran, 0
failed.`. The reader's 18 hand-made tables again (`M/r1/p1`, checked by the copied
`p1_check.py`): 285 entries read, 3 that do not read the column at their place, all in the
hand-made table of F5 (`c12`), as on the first cut. While a campaign runs from a form whose
axes the session does not hold yet, and for every table that is not the session's campaign's,
the older guess stands.
One Limits line in issue 2134 for a table with no campaign known, one for the remembered
place (two session windows whose tables have the SAME header, one over axes `exit`, `raw`, one
over measurements so called), and a pointer in issue 2055's Limits.

**R3.** The proc asked is `ase::output_known_nodes` (the top-level nodes and the globals of
the netlist ASE-L has in hand, through `ase::netlist_facts_cached`, which never netlists; the
Outputs' own "is a node" check asks it). `ase::meas_name_shadows` returns nothing when the
measurement's name is not among them, and skips a row behind whose kind is `param`
(`Expression over other measurements`). Rows: `N9` (no such net: `m1` = the average of
`v(out)`, behind it `d` = the maximum of `v(m1)`, and `d` = `2*v(m1)`: nothing), `N1` (a real
net with a Maximum behind: said, naming `top`; the Expression `e` not counted), `N10` (a real
net with ONLY an Expression behind: nothing; with an Expression and a Maximum: the Maximum
alone), `N11` (no netlist in hand: nothing, and none is made; in hand again: `top`). The
suite's bench gets its netlist in hand by `ase::facts_capture` on a deck with the nets `vbg`
and `out`. The sentence's words are as they were. **What this does in the user's form: Open
M13.** A designer who types the measurements before the bench's first netlist reads nothing
(0 nets known); after the first run (21 known, `vbg` among them) the sentence stands when the
row is shown, naming `top` alone.

**R4: the cut with a tip, not a row of its own.** The smaller of the two, and the only one
that keeps `wm minsize` at the value of before the round (a row always there would make the
window one line taller always, and the count's sentence does not fit one line of a table of
five columns anyway). `ase::ui::campres_line_put` writes the line through
`ase::ui::label_put_over`: the label takes the height the table's own line has alone, shows
the whole text's first line(s) in it (anchor `nw`) and is marked as cut for its tip
(`ase::ui::label_tip_text`, armed with `ase::ui::tip_attach`); the label's text is still the
whole line, so every row and every caller that reads it holds. A reason, a run under way and
what the netlist lacks take the height they need, as before (`ase::ui::label_free_height` at
the three other writers). The label's `<Configure>` refits the count when the width changes
(`ase::ui::campres_line_width`). Rows: `M2135-D7` (the window's height and place, its smallest
size, the table's place and height, the Close button's place and the line's height are the
same with the count, while a reason holds the line, with the count back, and without it; the
tip holds the whole line while the count stands and is not owed without it), green at
1920x1080 on the three arms and at 1366x768 on the display arm
(`logs/test_ase_campres_dash_count_2135.gui.new.r1c1366.log`). The second reader's `p6_line.tcl`
copied and run on the repaired code at both sizes: every figure is the code-before's
(`Mv/p6/before1366/record.txt`): 683 pixels high throughout, at `+0+7` (1366x768) and `+1237+0`
(1920x1080), smallest size `304 557`, the table 189 high, `Close` at 704 of 768 and 697 of
1080; dragged to its smallest size the table is 31 high (the first cut: 14).
Records: `M/r1/p6_1366_final/record.txt`, `M/r1/p6_1920_final/record.txt` (taken again on the final code; the same lines as the earlier `M/r1/p6_1366`, `M/r1/p6_1920`). **Pictures of both sizes**:
`M/r1/p6_1366_final/w0_no_count.png`, `w1_count_2.png`, `w3_minsize_count.png`, `w5_count_gone.png`,
the same four under `M/r1/p6_1920_final/`; in the user's form `M/reh/logs/r1_1366_results_count.png`
(the line reads `... 0 failed. 1 point reads - under a measurement whose meaning changed since
it` and ends at the window's edge). The width of the window follows the table's columns
(659 to 655 pixels at the press, on the code before too): the row does not compare it.

**R5.** `ase::ui::meas_name_left` no longer calls `ase::ui::fit_mark` or
`ase::ui::fit_height`: it reads the form into the working copy, writes the note, and gives
the note the height it had (`ase::ui::label_keep_height`); a sentence that needs more lines
shows its first there and the note's tip holds the whole; the next rebuild writes the note
with its own height and fits the form (`ase::ui::meas_note`, `ase::ui::label_free_height`). It
returns at once when the keyboard is no longer in the form (`focus` names the new holder
inside the `<FocusOut>` binding). Rows, with the keyboard really moved (`focus -force`, then
the next field): `F7` (the form's place, size, OK button and note height the same when the
sentence goes and comes back), `F8` (the keyboard taken by the session window: the note, the
form and the working copy untouched), `F9` (the sentence COMES into an empty note: the form
does not move or grow, the note holds the sentence and its tip the whole; at the next rebuild
the note is as high as the sentence and no tip is owed). The second reader's `p5_form.tcl`
copied and run at 1366x768: rows `s1`, `s2` read the code-before's figures
(`842x414+522+329` at every step; `M/r1/p5_1366/record.txt` against
`Mv/p5/before1366/record.txt`). At 1920x1080 the same rows on the repaired code and on the Tcl of the copy's
starting commit differ in no line (`M/r1/p5_1920`, `M/r1/p5pre_1920`: `842x414+0+641`
throughout). The reader's `p5b_away.tcl` (the keyboard taken by the session window, then by
the schematic window): the form stays at `842x414+0+641` (`M/r1/p5b/record.txt`; on the first
cut it was moved 78 pixels and grown). In the user's form: the form stands at `1006x546+358+0`
before and after each of three leaves of the Name field (the sentence goes, comes back, goes).

**R6 and R7 (papers).** Defect M10 (F7), M11 (O2), M12 (O3): cards with steps and a size by
reading, not built. F5: the Limits line of issue 2134 made true. `## Join` names item K and
holds the reader's "For the join" whole. The reader's three looks are M-L1 to M-L3, run once
more at 1366x768 after this pass and corrected: M-L1 for R3 (the note is empty before a
netlist is in hand; the sentence names `top` alone), M-L3 for R4 (one line, cut, the window
still). Issue 2135's Limits say how many lines the line had and has; the receipt's line about a
narrower window names the user's form.

**The user's form after this pass** (`M/reh/typed.sh r1_1366 420 1366x768 M/reh/r1_m1v.tcl`:
the reader's steps with the steps this pass changes; the start line as typed in a throwaway
HOME with a copy of the settings, the real simulator (the user's build), openbox;
`M/reh/logs/r1_1366.txt`, pictures `r1_1366_*.png`): the lists and each pick as in look M-L2
(`exit (axis)` mean 1.5, `exit` mean 0, `pre` 1.32598, `vbg` 1.16195, `top` no numbers, `e`
2.32389; the Scatter's ends); the press of look M-L3: the window `1169x690+0+0` and
`Re-run Point` at y=672 before and after, the line 24 pixels high, the tip the whole line, the
smallest size `342 584`; the file's count line; the cure (row 2 run again): the line the
table's own. The tree's `sky130A` unchanged, no autosave file, xschem ended with exit 0.

**The table's height in the user's form (older; Defect M14).** There the table is 178 pixels
high before the press, 164 after it and 144 after the cure, the window and the buttons
standing still. It is not the count's line: the SAME steps on the code before the round
(`TREE=/home/analog/g11o`, `M/reh/logs/r1_before_1366.txt`) give 178, 164, 144 too. What grows
is the Distribution's line of figures under the table (84, 104, 124 pixels: the figures after
the press are longer, `-4.14365e-17`, and the line wraps to more lines), and at 1366x768 the
window has no room to give. The second reader saw 178 to 144 on my first cut and read it as
the count's; 34 of those pixels were, the rest is this.

**What this pass found.**
1. Open M13 (the user's form): by R3's narrower reading the sentence is not said before the
   bench's first netlist, which is when a designer types the measurements.
2. Confirm M2: at the user's form's width the cut takes the cure (`ran: press Re-run Point on
   that row, or Run Campaign.`) out of sight; the tip holds it. Shorter words are option (c)
   there.
3. Defect M14 (older, LOW): the table gives way to the Distribution's figures.
4. A limit of R2's cure: the place is remembered for the header of the rows last read; two
   session windows whose tables have the same header and different meanings of it are not
   told apart (issue 2134's Limits).
5. `ase::ui::label_tip_text` has a second gate: a label that keeps its height says itself
   whether it is cut; every other label is asked as before (`label_clipped`).

**A slip of mine.** `tclsh tests/headless/issue_stamp.tcl` (under a second, no xschem) was
started once while the rehearsal in the user's form was running: beside the rule of one
process tree at a time. Nothing else was started beside a run.

**Suites after the last change of the code and of the suites** (`SUITE_TIMEOUT=400`, each run
behind the guard, one at a time; `logs/summary.r1own.txt`, `summary.r1fam.txt`,
`summary.r1fence.txt`):

- **After the LAST change of the code** (11:18: the three places that write the table's own
  line hand the line to the writer; see the red below), all PASS:
  - my three and the turned 2056 suite, `--nogui` / display / `--logdir`:
    `test_ase_campres_picks_apart_2134` 13 / 19 / 19; `test_ase_campres_dash_count_2135`
    10 / 17 / 17; `test_ase_meas_name_like_net_2136` 11 / 20 / 20;
    `test_ase_campaign_meas_meaning_2056` 28 / 32 / 32. `skip:` lines: one each on `--nogui`
    naming the display rows (`M2134-D1 to D6`, `M2135-D1 to D7`, `M2136-F1 to F9`), two in the
    2056 suite; they ran on the two other arms. My three again on the display arm at 1366x768
    under openbox: 19, 17, 20.
  - `test_startup_quiz`: 611 (`--nogui`), 696 (display).
  - the suites that read the Campaign Results window or its line (a grep of `tests/headless`
    for `campres`, `campaign_results`, `.run cget`), display arm, 30 suites, 30 PASS:
    2055 12, 1940 44, `test_ase_campaign_gui_1464` 164, 2057 10, 1929 38, 1985 31, 1946 38,
    1965 30, 1939 22, 2087 12, 2088 14, 1941 59, 2089 9, 1933 10, 2018 15, 2016 12, 2017 9,
    1932 25, 1968 30, 1948 48, 1983 20, 2090 16, 1934 9, 1989 26, 2122 10, 2124 9, 2103 14,
    `test_ase_campaign_1462` 177, 1966 25, 1947 17.
  - `tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`; `info complete` of the three
    source files and the three suites: 1.
- **Before that last change, the code otherwise as it is now** (11:05 to 11:18), all PASS but
  the quiz: the same four suites on the three arms (the same counts); the family as a grep
  finds it for every proc this pass changed plus the first pass's family, display arm, 41
  suites, 41 PASS (the 30 above, and `test_ase_dialogs` 408,
  `test_ase_window` 392, `test_ase_meas_in_measures_1768` 189, `test_opa_window` 128,
  `test_ase_real_sim_1920` 93, `test_ase_outputs_tabs` 79, `test_results_dialog` 57,
  `test_ase_form_buttons_in_view_1925` 28, 1964 20, 1967 11, 2058 6); on `--nogui`
  `test_issue_stamp` 102, `test_ase_core` 696, `test_home_isolation` 123,
  `test_registered_banner_1626` 10, `test_no_untitled_litter` 21, `test_ase_saved_results_1705`
  79.
- **A red on the way, and what it was**: `test_startup_quiz` row `A15` on both arms (610 and
  695 passed). The proof of an older question (`campaign-results-follow-run`) pins the text
  `ase::ui::campres_run_line $key $rows` in the body of `ase::ui::campres_refresh`, and my
  first form of R4 had moved that call into the line's writer. The question was still true;
  the call is back in the repaint (`ase::ui::campres_line_put` takes the line and its base),
  the bank's proof untouched. Earlier in the pass: row `M2135-D7` compared the window's width
  too, which follows the table's columns on the code before as well (659 to 655 pixels at the
  press): the row compares height and place; row `M2134-E2` expected the window to open on
  `x` and it opens on its last axis, as before the round.
- **NOT rerun after the last change** (it touched only how the table's own line reaches its
  writer): the 11 family suites that do not read the Campaign Results window
  (`test_ase_dialogs`, `test_ase_window`, `test_ase_meas_in_measures_1768`, `test_opa_window`,
  `test_ase_real_sim_1920`, `test_ase_outputs_tabs`, `test_results_dialog`,
  `test_ase_form_buttons_in_view_1925`, 1964, 1967, 2058) and the `--nogui` fences other than
  the quiz. One sentence of the quiz bank (the `why` of `measurement-called-like-its-net`: the
  note needs a netlist in hand) was changed at 11:08, while the first family batch ran; the
  quiz suite ran after it.

**NOT run in this pass**: the full regression (not allowed); the user's form at 1920x1080 and
on a stock simulator (the first pass's and the second reader's runs stand for them, before
R3 to R5); a second session window in the user's form; the second reader's probes `p2` (the
file in every reader), `p3` (both simulators), `p7` (a write that fails) and `p9` (the session
log): this pass changed nothing they read, by the diff; the three new suites at 1366x768
beyond the 2135 suite; the merged copy with item K; the user's own Windows screen.

**`git status --short` of the copy**: 12 lines before this pass, 13 after (6 changed, 7 new):
the thirteenth is issue 2055's file, which got a pointer in its Limits. `/home/analog/g11o`: 0
before and after.

**What the driver must decide after this pass**: (1) Defect M4's four options go to the user
(recommended: `dash`); (2) Open M13: by R3 the sentence is silent until the bench has a
netlist, which is after the measurements are usually typed; (3) Confirm M2: the cut hides the
cure at the user's width, option (c) there is shorter words; (4) Defects M10, M11, M12 and M14
are older and not built; (5) the remembered place of R2's cure is per header, not per window
(issue 2134's Limits).

**Lessons** (for `doc/claude/TEST_LESSONS.md`, not written there): a proof in the quiz bank
can pin the text of a call inside a proc (`P_body`): moving a call out of a proc reddens
`test_startup_quiz` though the question is still true, so run the quiz suite after every
change of a body, not only of the bank; a label that must not grow
takes `-height <lines>` with `-anchor nw` and a tip, and `winfo reqheight` is right at once
after `configure` (no `update`); `event generate <FocusOut>` is not a leave of the field: move
the keyboard (`focus -force`, then `focus [tk_focusNext ...]`), and inside the binding `focus`
already names the new holder; a repair pass needs the first cut's Tcl kept aside before the
first edit, or the rows cannot be seen red on it.

### Last pass

10 December 2026, after the driver's rulings L1 to L3 (`/home/analog/gbs15/R11/rulings11_M2.md`,
read whole first). By `date`: read in at 11:38:04; the last suite run ended at 11:56:30, the
rehearsals in the user's form at 11:47:36 (1366x768) and 11:59:01 (1920x1080). The guard never
made me wait (0 s); the load stood between 6 and 10. Nothing committed; no schematic of the tree saved; nothing written
outside `/home/analog/g11m` and `/home/analog/gbs15/R11/M/`. The code of repair pass 1 is kept
in `M/cut2_src` (`suite.sh <arm> cut2 <suite>`): "red before" below means red on it.

| ruling | what is built | rows red on the code of repair pass 1, green now |
|---|---|---|
| L1 | `ase::ui::lbl_campres_changed`: the cure before the reason | `M2135-D1`, `D3`, `D5`, `D6`, `D7` (the words), row `D1` of the 2056 suite (turned again, with the new words) |
| L2 | `ase::ui::meas_shadows`, `ase::ui::meas_sheet_nets`; `ase::meas_name_shadows` takes the sheet's nets | `M2136-S1`, `S2`, `S3` (both arms), `S4` (the form) |
| L3 | `ase::ui::label_forget`, bound with `+` to `<Destroy>` where `$w.run` and `$w.note` are made | `M2134-D7` (alone for L3), and inside `M2135-D6`, `M2136-S4` |

**L1.** The words are the ruling's: `1 point reads -: press Re-run Point on that row, or Run
Campaign (a measurement's meaning changed since it ran).` and `<k> points read -: press Re-run
Point on those rows, or Run Campaign (a measurement's meaning changed since they ran).` (the
button names through `ase::ui::lbl_campres_rerun` and `ase::ui::lbl_camp_run`). THE LONG FORM
STANDS (`on that row` is kept). Measured in the user's form by the look's own start line, the
real simulator, four measurements, the window of Campaign Results 1169 pixels wide, the line's
room 1149 pixels: **at 1366x768 the line shows `The run written 2026-12-10 11:46:48: 2 of 2
points ran, 0 failed. 1 point reads -: press Re-run Point on that row, or Run Campaign (a`**
and ends there; the cure is whole in sight (it ends at 1101 pixels; without `on that row` it
would end at 999), the cut takes the reason, the tip holds the whole line (1527 pixels).
**At 1920x1080 the window is as wide (1169) and the line shows the same words, ending at
`... or Run Campaign (a`** (`M/reh/logs/l_1920.txt`). There the
WINDOW still grows at the two presses, 728 to 742 to 762 pixels, and `Re-run Point` moves from
y=710 to 724 to 744: NOT by the line above the table (24 pixels, one line, throughout; the
table 216 throughout) but by the Distribution's line of figures under the table (84, 104, 124
pixels), the other face of Defect M14. The same presses on the code before the round at
1920x1080 give the same figures (`TREE=/home/analog/g11o`, `M/reh/logs/r1_before_1920.txt`:
728, 742, 762; y=710, 724, 744): older, not the count's. Picture: `M/reh/logs/l_1366_results_count.png`. The window `1169x690+0+0`, `Re-run
Point` at y=672 and the line's 24 pixels are the same before and after the press. Turned: the
rows of `test_ase_campres_dash_count_2135` that read the words (one variable), row `D1` of
`test_ase_campaign_meas_meaning_2056`, the `why` of the quiz question
`campaign-dash-count-on-the-line-above-the-table`, issue 2135. The file's own comment line
(`# points that read - under a measurement whose meaning changed since they ran: <k>`) is not
touched: a table written by repair pass 1's code reads the same. NOT so on a narrower window
(issue 2135's Limits): over three measurements (1038 pixels) the cut falls inside the cure's
last words.

**L2.** `ase::ui::meas_shadows` (what `ase::ui::meas_note` now asks): the netlist in hand
first, as before; where none is in hand AND a row behind does read `v(<name>)`
(`ase::meas_name_shadows ... *`), `ase::ui::meas_sheet_nets` asks the drawn sheet (`xschem
nets`, the call of `ase::ui::sod_hi_saved`) only when the editor is idle and the window it is
on shows the bench's own sheet at level 0 (`xschem get schname 0` is `ase::ui::design_path`);
any error of the asking reads as no nets known; nothing is netlisted (row `S1` reads the
facts ASE-L holds: still none). A netlist in hand wins over the sheet (row `S3`). Rows: `S1`
(said before the first netlist on the bench's sheet, naming `top`; not said for a name that is
no net there; not for an Expression behind), `S2` (another sheet in front: the sheet is not
asked, nothing said; the bench's sheet shown again: said), `S4` (the form). **One asking on
`tb_bandgap` in the user's form: 0.95 ms the first time, 0.27 ms repeated (8 nets, `vbg` among
them)**: far under 20 ms, so it is asked when the note is written, not once per form.
**WHAT THE USER'S FORM SHOWED, and the driver must know**: as typed by the look's start line
(`Launch ASE-L`, `Load State`, the run directory, the Measurements form) the editor stands on
the WAVEFORMS window that ASE-L opened at `Load State` (`.x1.drw`, it shows `untitled.sch`),
not on the bench's sheet: the sheet is not asked and the note is EMPTY at the row `vbg`. With
the pointer taken over the schematic window once (the editor then on `.drw`, `tb_bandgap.sch`)
the same click shows the sentence. So the ruling's rule ("only when the sheet shown is the
bench's") is built and holds, and the commonest flow reaches it only after the pointer has
crossed the schematic. Stepping into the window that holds the bench for the asking is NOT
built: it is outside the ruling, and a step between windows at a field's leave (the idiom of
`ase::ui::annot_refresh_after_run`, with its two known traps) is no work for a last pass with
no reader behind it. It is the third way on Confirm M13, with its size. Look M-L1 says to move
the pointer over the schematic. The quiz's `why` reads "where vbg is a net of the bench (by
its netlist, or before the first one by the drawn sheet)".

**L3.** `bind $w.run <Destroy> {+ase::ui::label_forget %W}` and the same for `$w.note`, after
`ase::ui::tip_attach` (which binds `<Destroy>` itself: the `+` keeps it). Row `M2134-D7`: the
mark is there while the window stands and gone, with the base, once it is closed.

**The looks, run again as typed at 1366x768** (`M/reh/typed.sh l_1366 420 1366x768
M/reh/l_m1v.tcl`, `M/reh/logs/l_1366.txt`, pictures `l_1366_*.png`; the user's build of the
simulator; the tree's `sky130A` unchanged, no autosave file, xschem ended with exit 0): M-L1
(the note empty as typed; the sentence after the pointer was over the schematic, naming `top`;
`e` and `pre` empty; after the campaign the same sentence; three leaves of the Name field, the
form at `1006x546+358+0` each time), M-L2 (the headings, the lists and each pick as before),
M-L3 (the line above). After the cure of the sentence (`vbg` renamed `vbg_avg`, `Run
Campaign`): `top` reads 1.34623e+00, the net's maximum.

**Suites after the last change of the code and of the suites** (`SUITE_TIMEOUT=400`, each
behind the guard, one at a time; `M/logs/summary.lown.txt`, `summary.lfence.txt`,
`summary.lfam.txt`):

- my three and the turned 2056 suite, `--nogui` / display / `--logdir`, all PASS:
  `test_ase_campres_picks_apart_2134` 13 / 20 / 20; `test_ase_campres_dash_count_2135`
  10 / 17 / 17; `test_ase_meas_name_like_net_2136` 14 / 24 / 24;
  `test_ase_campaign_meas_meaning_2056` 28 / 32 / 32. `skip:` lines on `--nogui`: one in 2134
  and in 2135, two in 2136 (`M2136-F1 to F9`, `M2136-S4`), two in 2056, each naming display
  rows that ran on the two other arms.
- `test_startup_quiz`: 611 (`--nogui`), 696 (display), PASS, run LAST (11:56). It was RED
  before that on both arms, one row (`A15`, 610 and 695 passed): the proof of this item's own
  question `measurement-called-like-its-net` pinned the finder's call in the body of
  `ase::ui::meas_note`, which now asks `ase::ui::meas_shadows`. The proof is repointed (the
  call in `ase::ui::meas_note`, and in `ase::ui::meas_shadows` the finder and the asking of
  the sheet); that edit of the bank (11:49) is the last change of the pass, made while the
  family batch ran (no family suite reads the bank).
- `test_issue_stamp` 102 and `test_ase_core` 696 on `--nogui`: PASS; `tclsh
  tests/headless/issue_stamp.tcl`: `ok (0 problems)`.
- the Campaign Results family and the suites of the Measurements form, display arm, 33
  suites, 33 PASS: 2055 12, 1940 44, `test_ase_campaign_gui_1464` 164, 2057 10, 1929 38,
  1985 31, 1946 38, 1965 30, 1939 22, 2087 12, 2088 14, 1941 59, 2089 9, 1933 10, 2018 15,
  2016 12, 2017 9, 1932 25, 1968 30, 1948 48, 1983 20, 2090 16, 1934 9, 1989 26, 2122 10,
  2124 9, 2103 14, `test_ase_campaign_1462` 177, 1966 25, 1947 17, `test_ase_dialogs` 408,
  `test_ase_meas_in_measures_1768` 189, `test_ase_form_buttons_in_view_1925` 28.
- rows red on the code of repair pass 1 (display arm): 2136 `S1` to `S4`; 2135 `D1`, `D3`,
  `D5`, `D6`, `D7`; 2056 `D1`; 2134 `D7`.

**NOT run**: the full regression; the user's form on a stock simulator and with a second
session window; the second reader's probes (the driver runs them on the final code);
`test_home_isolation`, `test_registered_banner_1626`, `test_no_untitled_litter`,
`test_ase_saved_results_1705` and the family suites that read neither Campaign Results nor
the Measurements form (run in repair pass 1; this pass changed nothing they read); the merged
copy with item K.

**For the join**: this pass adds to `ase::ui::campaign_results` one more line at the label of
the line above the table (`bind ... <Destroy>`), beside item K's one line where the toplevel
is made; `ase::meas_name_shadows` has one more optional argument, the last. The new procs are
`ase::ui::meas_shadows`, `ase::ui::meas_sheet_nets`, `ase::ui::label_forget`. The 2136 suite
now loads the fixture's bench sheet into the editor (`xschem load`, a scratch file; nothing is
saved). `git status --short`: 13 lines before and after this pass.

**The item's cards as they stand** (one list):

| card | kind | state |
|---|---|---|
| Confirm M1 | confirm | 2134: the pick names; the table's own column keeps its bare name |
| Confirm M2 | confirm | 2135: the words on the line, the cure first; other ways: the reason first, the Command window's sentence whole, a line of its own |
| Open M3 | open | 2136: say it at the reading row too (names M4) |
| Defect M4 | defect, older, HIGH, not built | 2136: a stock simulator shows a wrong figure under a green `Ready`; four options sized, recommended `dash` |
| Open M5 | open | 2134: the table's headings stay `exit`, `exit` |
| Open M6 | open | 2135: the line in the window that did not press |
| Defect M7 | defect, older, cured | 2134: the empty heading |
| Defect M8 | defect, older, cured for the session's own campaign | 2134: axes `exit` and `raw` side by side, the lists |
| Defect M9 | defect, older, cured for the session's own campaign | `4 of 4 points ran, 4 failed.` over such a campaign that ended well |
| Defect M10 | defect, older, LOW, not built | 2136: the note is stale after another field than Name is left |
| Defect M11 | defect, older, LOW, not built | 2056: a row in front that reads the net is turned to `-` too |
| Defect M12 | defect, older, LOW, not built | the bare `couldn't open …/index.tsv` at a point's end |
| Confirm M13 | confirm | 2136: before the first netlist the drawn sheet is asked, when the editor is on the bench's sheet; other way: nothing until a netlist is in hand; a third way (step into the bench's window) not built |
| Defect M14 | defect, older, LOW (the driver may rank it up), not built | Campaign Results: the Distribution's figures push the table (1366x768) or grow the window and move the buttons 14 and 20 pixels (1920x1080); the same on the code before the round |
| Look M-L1 | look | 2136: the sentence in the Measurements form (the pointer over the schematic first) |
| Look M-L2 | look | 2134: the lists of Campaign Results |
| Look M-L3 | look | 2135: the count on the line, the cure in sight, the window still |

## Cards

As they stand after the LAST pass (the user's delegation has ended: nothing here was chosen
for the user). The one clean list is this table; `### Last pass` repeats it.

| card | kind | about |
|---|---|---|
| Confirm M1 | confirm | 2134: the pick names `exit (axis)`, `exit (measurement)`; the table's own column keeps its name |
| Confirm M2 | confirm | 2135: the words behind the table's own line, the CURE FIRST, on ONE line, cut where the line ends (the reason), whole in its tip |
| Open M3 | open | 2136: say the sentence at the row that reads `v( )` too (names Defect M4) |
| Defect M4 | defect (older, HIGH, NOT built) | 2136: on a stock simulator the row behind shows a wrong FIGURE under a green `Ready`; four options |
| Open M5 | open | 2134: the table's headings stay `exit`, `exit` |
| Open M6 | open | 2135: the line in the window that did not press |
| Defect M7 | defect (older, cured) | 2134: the heading over the axis was empty |
| Defect M8 | defect (older, cured here for the session's own campaign) | 2134: axes `exit` and `raw` side by side: what the lists read and what the window opens on |
| Defect M9 | defect (older, cured here for the session's own campaign) | 2055/2134: `4 of 4 points ran, 4 failed.` over a campaign with those axes that ended well |
| Defect M10 | defect (older, LOW, NOT built) | 2136: the note under the Measurements form is stale after another field than Name is left |
| Defect M11 | defect (older, LOW, NOT built) | 2056: a row in FRONT that reads the net is turned to `-` too at the press |
| Defect M12 | defect (older, LOW, NOT built) | the bare `couldn't open …/index.tsv: permission denied` at a point's end |
| Confirm M13 | confirm (built in the last pass) | 2136: before the bench's first netlist the drawn sheet is asked, when the editor is on the bench's sheet |
| Defect M14 | defect (older, LOW, NOT built; met in repair pass 1) | Campaign Results: when the Distribution's line of figures takes more lines the table gives way (1366x768) or the window grows and the buttons move (1920x1080) |
| Look M-L1 | look | 2136: the sentence in the Measurements form |
| Look M-L2 | look | 2134: the lists of Campaign Results over an axis called `exit` |
| Look M-L3 | look | 2135: the count on the line above the table, the window standing still |

Driven in the user's form at 1366x768 after the last pass (`### Last pass`): Confirm M1,
Confirm M2, the built half of Open M3, Defect M4's figures on the user's build, Confirm M13,
the three looks. NOT driven there: a second session window, Open M5,
Open M6, Defects M8 and M9 (the suite's rows `M2134-E1` to `E3` on the stand-in), Defects M10 to
M12 (the second reader's probes), 1920x1080 after this pass (the suites and the copied probes
ran there, the user's form did not), a stock simulator in the user's form (the second reader's
run, `Mv/reh/logs/mv_stock_1366.txt`).

**The start of every look** (as typed, from the root of the tree; the second reader's lines,
run again by me after this pass through `M/reh/typed.sh`):
`rm -rf ~/r11try_wa` ; `mkdir -p ~/r11try_wa/sim && cp -r sky130A ~/r11try_wa/` ;
`ln -s "$PWD/src" ~/r11try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r11try_wa/xschem_libs_newsym` ;
`cd ~/r11try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r11try_wa/sim` ;
close the `Tip of the day` with its `Close`; Tools > `Launch ASE-L`; Setup > `Run Directory…`,
Directory `~/r11try_wa/run`, `OK`. (The variable `exit` and its axis were set by script in the
rehearsal, not typed.)

### Look M-L1 (issue 2136): the sentence in the Measurements form

1. Outputs > `Measurements…`; `Add`, Name `pre`, Kind `Maximum`, Analysis `tran1`, Signal
   `v(vbg)`; `Add`, Name `vbg`, Kind `Average`, Analysis `tran1`, Signal `v(vbg)`; `Add`, Name
   `top`, Kind `Maximum`, Analysis `tran1`, Signal `v(vbg)`; `Add`, Name `e`, Kind
   `Expression over other measurements`, Expression `v(vbg)+v(vbg)`. MOVE THE POINTER OVER THE
   SCHEMATIC WINDOW once (right after `Load State` the editor stands on the Waveforms window
   that ASE-L opened, and as typed up to here the note stays empty: Confirm M13), then click
   the row `vbg` in the form's list: no netlist is in hand yet, the drawn sheet is asked, and
   the sentence stands under the form, whole:
   `ase: 'top' below reads v(vbg), and behind a measurement called vbg the simulator takes that for this measurement's result, not for the net vbg (it then reads - or a figure of this measurement): to read the net there, give this measurement another name`
   (it names `top` alone: the Expression row `e` is not counted). Click the row `e`: the note
   is empty. Click the row `pre`: empty. `OK`.
2. After the campaign of look M-L2 (a netlist is in hand): Outputs > `Measurements…`, click the
   row `vbg`: the same sentence; `OK` in view (the form's lower edge at 566 of 768).
3. In Name type `vbg_avg`, click into Signal: the note is empty and the form has not moved
   (`1006x546+358+0` before and after). Name back to `vbg`, click into Signal: the sentence
   again, the form where it was. `Cancel`.

### Look M-L2 (issue 2134): the lists of Campaign Results

A design variable `exit` in the Variables pane; Simulation > `Campaign…`, `Add…`, an axis over
`exit` with `1 2`; `Run Campaign` (26 s on the user's build); `Results…`: the headings read
`shard exit exit raw pre vbg top e`; the list beside `Column` reads `shard`, `exit (axis)`,
`exit`, `raw`, `pre`, `vbg`, `top`, `e`; `exit (axis)` picked: `n = 2 of 2 mean 1.5 ... min 1
max 2`; `exit` picked: `mean 0`; the Scatter with X `exit (axis)` and Y `exit`: X from 1 to 2,
Y at 0. (`top` reads `-` on the user's build: Defect M4.)

### Look M-L3 (issue 2135): the count on the line above the table

Outputs > `Measurements…`, click the row `vbg`, Kind `Minimum`, `OK`. Click row 1 of the table,
`Re-run Point`: the line above the table is still ONE line and reads
`The run written <date and time>: 2 of 2 points ran, 0 failed. 1 point reads -: press Re-run Point on that row, or Run Campaign (a`
and ends there at the window's edge: the cure is whole in sight; the rest, the reason
(`measurement's meaning changed since it ran).`), is in the tip: rest the pointer on the line.
The window stands where it stood (`1169x690+0+0`), `Re-run Point` is under the pointer that
pressed it (y=672 before and after), `Close` in view. Click row 2, `Re-run Point`: the line is
the table's own again. (The table itself is 14 pixels lower after the first press and 20 more
after the second, in the user's form at 1366x768: Defect M14, older.)

### Confirm M1 (issue 2134): the names in the lists

What it does now: in Campaign Results of a campaign over a design variable called `exit`, the
lists beside `Column`, `X` and `Y` read `shard`, `exit (axis)`, `exit`, `raw`. `exit (axis)`
picked: the Distribution reads the axis values (`n = 2 of 2 mean 1.5 ... min 1 max 2` for the
values 1 and 2). `exit` picked: the exit codes (`mean 0`). A measurement called like a column
reads `<name> (measurement)`. The same over two axes called `exit` and `raw` in the session's
own campaign: `shard`, `exit (axis)`, `raw (axis)`, `exit`, `raw` (since repair pass 1).
Steps: look M-L2.
Chosen to build at all: the table's own column keeps the bare name. The other way: mark the
table's column (`exit (exit code)`) and leave the axis bare.
Where it is NOT so: a table with no campaign known for it whose header reads `exit raw exit
raw` (a file from elsewhere): the first pair is taken for the table's own columns (issue
2134's Limits; row `M2134-E3`).

### Confirm M2 (issue 2135): the words on the line above the table

What it does now: `The run written <date and time>: 2 of 2 points ran, 0 failed. 1 point reads
-: press Re-run Point on that row, or Run Campaign (a measurement's meaning changed since it
ran).` in every session window on the run directory; gone when the point has run again. The
line keeps its ONE line; the CURE stands before the reason, so what the window's edge cuts is
the reason: in the user's form (the window 1169 pixels wide) the line shows up to `... or Run
Campaign (a`, and the whole line is in the line's tip. The window, the table and the buttons
do not move for it.
Steps: look M-L3; and in a second session window (another saved state of the bench on the same
run directory, its Campaign Results open) the same line.
Built: the cure first. The other ways: the reason first (the first words: `1 point reads -
under a measurement whose meaning changed since it ran: press Re-run Point on that row, or Run
Campaign.`; the cut then took the cure out of sight); the Command window's sentence, whole; a
line of its own for the count, always there (the window one line taller always, and its
smallest size too).
Where it is NOT so: on a narrower window the cut falls earlier (over three measurements, 1038
pixels, inside the cure's last words; without `on that row` the cure would end at 999 pixels
instead of 1101).

### Open M3 (issue 2136): say it at the row that reads `v( )` too

Today (built): the sentence stands in the note of the row whose NAME is the net (`vbg`). A
designer who adds `top` = the maximum of `v(vbg)` after `vbg` is on the row `top` and reads
nothing; the sentence shows when the row `vbg` is shown again.
Options: (a) as built; (b) the same fact at the reading row too: `ase: v(vbg) here reads the
measurement 'vbg' above, not the net vbg ...`. Recommended: (b). Not built: the card says "when
a measurement's name is a net that a later row reads", and the brief "the sentence names the
later row". This is the option `say-both` of Defect M4, where its size is.

### Defect M4 (older, HIGH, NOT built): on a stock simulator the row behind shows a wrong figure under a green `Ready`

Not made by this item; the card's own subject. In the user's form (the start above, the four
rows of look M-L1, a campaign of two points, 1366x768; the second reader's runs
`Mv/reh/logs/mv_fork_1366.txt` and `mv_stock_1366.txt`, STEP 5; my run after this pass on the
user's build reads the same figures):

| simulator | `pre` (Maximum of `v(vbg)`, in FRONT) | `vbg` (Average) | `top` (Maximum of `v(vbg)`, behind) | `e` = `v(vbg)+v(vbg)` |
|---|---|---|---|---|
| the user's build | 1.34623e+00 | 1.16865e+00 | `-` | 2.337292e+00 |
| a stock one (45.2) | 1.341345e+00 | 1.161189e+00 | **1.161189e+00** | 2.322378e+00 |

On a stock simulator the table, the Distribution and the Scatter show the AVERAGE under `top`,
where the net's maximum (what `pre` reads) is meant, with `Status: Ready` on green; on the
user's build `top` shows `-`. The only word is the sentence in the Measurements form, at the
row `vbg` (once a netlist is in hand, or before it when the editor is on the bench's sheet). With the measurement renamed (`vbg_avg`) `top` reads
1.34623e+00 / 1.341345e+00, the net's maximum, on both.

Options, each sized BY READING the code (none is built):
- `say`: as chosen and built. Nothing more. The wrong figure stays in the table on stock.
- `say-both` (Open M3 (b)): the fact at the reading row too. A finder turned round in
  `src/ase.tcl` (for a row: the measurement in front of it, called like a net of the bench,
  that it reads through `v( )`; about 20 lines, the loop of `ase::meas_name_shadows`), its
  sentence (5 lines), one more branch in `ase::ui::meas_note` (6 lines), and Defect M10's
  binding so that it is said when Signal is left (3 lines). About 5 new rows in
  `test_ase_meas_name_like_net_2136`; no row turns. The table still shows the wrong figure.
- `dash`: ASE-L itself shows `-` with the cause in the reading row's cell, on every simulator,
  where the name is a net of the bench. `ase::meas_results` (the one reader of what a run
  measured, row by row: a row the turned-round finder names reads `failed`, no value, and its
  `why` names the measurement in front and the cure; about 10 lines), the finder (20 lines),
  and `ase::campaign_index_row`, which fills the campaign's table from each point's own files
  (`-` for such a row; about 6 lines). The Measures tab and the Outputs pane already show the
  `why` of a failed row. About 6 new rows; rows that turn: none known by reading (a row that
  pins a FIGURE for a row behind a like-named measurement on a bench whose netlist holds that
  net would; the rows of `test_ase_campaign_meas_meaning_2056` and
  `test_ase_meas_in_measures_1768` are to be read for it). Both simulators then read alike and
  no wrong figure is shown. An Expression row is left as it is (it means the measurement).
- `own-name`: the root. ASE-L writes each measurement to the simulator under a name of its
  own, so that no measurement can stand in front of a net. `ase::backend::ngspice::meas_block`
  (every `meas`, `let` and `print` line names the measurement), `ase::meas_parse` and
  `ase::meas_result` (the names mapped back), `ase::campaign_index_row`; AND every row that
  USES a measurement (an Expression over other measurements; the templates' `pm@n@ = 180 +
  pmph@n@`): each word in it that names an earlier measurement must be rewritten to the new
  name, which needs the rule "in an Expression row `v(<name>)` and the bare name mean the
  measurement, in any other Kind `v(<name>)` means the net" and so changes what a row of
  another Kind that reads a measurement through `v( )` gets today. About 80 to 120 lines in
  four procs; every row that pins the deck's measurement lines turns (`test_ase_core`,
  `test_ase_meas_in_measures_1768`, the decks under `tests/headless/gold/`); a run directory
  written before is read by the old names (a reader for both). A session of its own.

Recommended (the driver's ruling R1): `dash`.

### Open M5 (issue 2134): the table's headings

Today (built): the headings keep the names of the index, `exit` and `exit`, the axis first;
the lists tell them apart. Options: (a) as built; (b) the heading of the axis reads
`exit (axis)` too (the window then differs from the exported file's header). Recommended: (a).

### Open M6 (issue 2135): the line in the window that did not press

Today (built): the same words in every window. In a window whose measurements are not the
writer's, `Re-run Point` on the row runs under that window's measurements (issue 2056, its row
M10) and can turn other rows. Options: (a) as built; (b) keep WHO pressed in the file and say
`... in another session window` there. Recommended: (a); the file holds no session today.

### Defect M7 (older, cured in this item): the empty heading

Steps on the code before: the campaign of look M-L2, `Results…`: the second heading of the
table is empty. Now it reads `exit`.

### Defect M8 (older, cured here for the session's own campaign): axes `exit` and `raw` side by side, the lists

Steps (the stand-in simulator, rows `M2134-E1`, `E2`; not driven in the user's form): a
campaign with two axes, the first over a variable called `exit`, the second over one called
`raw`; `Results…`. Before the round: the lists read `shard exit raw exit raw vavg` and both
`exit` read the axis. After the first cut of this item: `exit` read the axis and
`exit (measurement)` the exit codes, and the window opened on the exit codes (made by the item
on the older fault; the second reader's F2). Now: `shard`, `exit (axis)`, `raw (axis)`, `exit`,
`raw`, `vavg`, each its own column, the window opens on the measurement against the first axis.
Cause and cure: `ase::ui::campres_exit_col` took the first `exit` that `raw` follows;
`ase::ui::campres_rows` now asks the place with the session's campaign's number of axes where
the table is that campaign's (`ase::campaign_index_same_points`,
`ase::campaign_index_exit_col`). NOT cured: a table with no campaign known for it (issue
2134's Limits).

### Defect M9 (older, cured here for the session's own campaign): `4 of 4 points ran, 4 failed.` over a campaign that ended well

The same cause (the second reader's O1; issue 2055's Limits). Steps: the campaign of Defect
M8, four points that end well; the line above the table of `Results…` read `The run written
...: 4 of 4 points ran, 4 failed.` (the axis values taken for exit codes), before the round and
after the first cut. Now `4 of 4 points ran, 0 failed.` (row `M2134-E1`; eight points behind
a third axis: `E2`). NOT cured: the line a stop writes at once into the file (issue 2055's
Limits, core's reader with no campaign at hand), and a table with no campaign known.

### Defect M10 (older, LOW, NOT built): the note under the Measurements form is stale after another field than Name is left

The second reader's F7 (my F4). Steps: Outputs > `Measurements…`, a row `out` = Average of
`v(out)` with a row behind that reads `v(out)` (the sentence stands, a netlist in hand); empty
its `Signal` and leave the field: the sentence still stands, where the row's own refusal
(`'out' needs a value for Signal`) should stand alone. And the other way: after Signal is
typed the note still reads the refusal until the row is shown again. Before the round: the
same staleness. Size: the call that the Name field's leave makes (`ase::ui::meas_name_left`,
which since this pass keeps the form's size and place) bound at every entry field's leave in
`ase::ui::meas_show_rows` (about 3 lines) and the proc's name made general; 2 new rows.

### Defect M11 (older, LOW, NOT built): a row in FRONT that reads the net is turned to `-` too at the press

The second reader's O2 (issue 2056's rule). Steps: the four rows of look M-L1 and the campaign
of look M-L2; change the Kind of `vbg`, `OK`; `Re-run Point` on row 1: the other point reads
`- - - -`, also under `pre`, which stands in FRONT of `vbg`, reads the net, did not change and
held a right figure. It comes back when that point is run again. Fail-safe direction. Cause, by
reading: `ase::meas_standing` follows every word of a row that names a measurement
(`ase::meas_ref_words`), whatever its place in the list. Size: in that loop, a measurement
that stands behind the row in both lists is not followed (about 6 lines); 2 new rows in
`test_ase_campaign_meas_meaning_2056`; a row there that pins the fail-safe reading would turn
(to be read).

### Defect M12 (older, LOW, NOT built): the bare `couldn't open …/index.tsv: permission denied` at a point's end

The second reader's O3 (`Mv/p7_fail.tcl`, `Mv/p7/*/record.txt`; before the round and after).
Steps: a campaign that has run; `Re-run Point` on a row, and while the point runs the table's
file is made read-only (`chmod a-w <run directory>/campaign/index.tsv`): the press ends with
`couldn't open ".../campaign/index.tsv": permission denied`, no cure named. Size: the write
at the point's end in `ase::campaign_rerun` (and the first write in
`ase::campaign_rerun_dash`) worded through `ase::rundir_write_why`, as the netlist's write is
(about 4 lines); 1 new row.

### Confirm M13 (issue 2136, built in the last pass): before the bench's first netlist the drawn sheet is asked

What it does now: where no netlist of the bench is in hand, the Measurements form asks the
drawn sheet for its net names (`xschem nets`, as the Saves pick does), only when the editor is
on the bench's own sheet at its top and only when a row behind does read `v(<name>)`; nothing
is netlisted. So a designer who types the measurements before the first run reads the
sentence then. One asking on `tb_bandgap` in the user's form: 0.95 ms the first time, 0.27 ms
repeated (8 nets).
Steps: look M-L1, step 1.
Built: the drawn sheet is asked. The other way: nothing is said until a netlist is in hand.
Where it is NOT so (measured in the user's form): right after `Load State` the editor stands
on the Waveforms window that ASE-L itself opened, not on the bench's sheet, and the note stays
empty until the pointer has been over the schematic window. A third way, NOT built (outside
the ruling, and a step between windows at a field's leave): step into the window that holds
the bench for the asking and back, as `ase::ui::annot_refresh_after_run` does after a run
(about 12 lines in `ase::ui::meas_sheet_nets`: `ase::ui::annot_design_win`, `xschem
new_schematic switch` verified by reading back, `ase::ui::annot_front_back`; 2 rows with two
schematic windows).

### Defect M14 (older, LOW, NOT built): the table gives way to the Distribution's figures

Met in repair pass 1 in the user's form at 1366x768, and the same on the code before the round
(`M/reh/logs/r1_before_1366.txt`, `r1_1366.txt`). Steps: look M-L2, then look M-L3: the table
of Campaign Results is 178 pixels high, 164 after the first `Re-run Point` and 144 after the
second; the window and the buttons stand still. The Distribution's line of figures (`n = ...
mean ... sigma ... min ... max ... median ...`, a label that wraps at 260 pixels in
`ase::ui::campaign_results`) takes four lines for short figures and six for figures like
`-6.38628e-16`, and at 1366x768 the window is as tall as the screen has room for, so the table
pays. At 1920x1080 the window has room and GROWS instead: 728, 742, 762 pixels at the same
presses, and `Re-run Point` moves from y=710 to 724 to 744 from under the pointer that pressed
it (now and on the code before the round alike: `M/reh/logs/l_1920.txt`,
`r1_before_1920.txt`). The user's rule is that a form keeps its buttons where they are, so the
driver may rank this above LOW. Size: the label given the height of its longest form (one figure a line, six lines) in
`ase::ui::campaign_results` and `ase::ui::lbl_campres_stats`, about 4 lines; it turns the rows
that pin the figures' text with its blanks (the `t_stats` readers squeeze blanks; a row that
pins the label's text whole would turn) and the window's height at 1920x1080 by two lines.
