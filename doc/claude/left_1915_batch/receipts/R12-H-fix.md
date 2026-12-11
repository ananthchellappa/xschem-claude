# R12-H: ASE-L's Measurements: the row behind a measurement called like its net shows `-` with the cause on every simulator; the form's note written anew; a row in front keeps its figure at `Re-run Point`; a table that cannot be written says its cure (issues 2179, 2180, 2181, 2182)

Builder of item H of the twelfth round. Copy: `/home/analog/g12h` (a linked worktree at
`5482231da`; nothing committed). The code before the round, built: `/home/analog/g11z`.
Probes, logs and pictures: `/home/analog/gbs15/R12/H/`. Tcl only: no C file changed, no build.

**Procs changed** (full names):
`ase::meas_results`, `ase::meas_name_shadows` (its body now asks the one rule for two rows),
`ase::meas_standing_own`, `ase::output_known_nodes` (its body split, no change of answer),
`ase::campaign_point_def_table`, `ase::campaign_index_row`, `ase::campaign_index_write` in
`src/ase.tcl`; `ase::ui::measurements_dialog` (one `bind` line and one `ase::ui::tip_attach`
line), `ase::ui::meas_show_rows` (one `bind` line per field of the kind) in
`src/ase_window.tcl`. Comments only:
`ase::campaign_point_def_how`, `ase::meas_standing`, `ase::ui::meas_note`,
`ase::ui::meas_name_left`.

**Procs added:** `ase::meas_shadow_pair`, `ase::meas_row_reads_v`, `ase::meas_name_shadowed`,
`ase::meas_shadow_candidates`, `ase::meas_name_shadowed_line`, `ase::meas_result_nets`,
`ase::facts_net_names`, `ase::campaign_def_reads`, `ase::campaign_index_write_why` in
`src/ase.tcl`; `ase::ui::meas_row_clicked` in `src/ase_window.tcl`. Variables added:
`ase::meas_nets_memo`, `ase::meas_cand_memo`.

No C function changed. No proc's argument list changed (`ase::meas_name_shadowed` is new).

**The second repair pass** (the section `Repair pass 2` at the end; the Join and the cards
are brought to its state) changed besides: `ase::backend::ngspice::meas_block` (its sorting
asks one proc; the deck is as it was), `ase::meas_shown` (its body moved to
`ase::meas_shown_rows`), `ase::optexport`, `ase::optexport_manifest`, and `measures_detail`
in `src/optexport_measures.py` (Python; no build); and added `ase::meas_deck_group`,
`ase::meas_nets_asking`, `ase::meas_result_dir`, `ase::netlist_node_names`,
`ase::meas_shown_rows` and the variable `ase::meas_nets_hold`.

## What is built

The user's way for the round (8 December 2026: fail safe, one sentence): each of the four is
the smallest change that leaves the figures right and says one sentence. The table's height
(the fourth of the older low things) is not built, as the card says.

### Issue 2179 (card `on-a-stock-simulator-the-row-behind-...-shows-a-wrong-figure` -> `dash`)

A row that reads `v(<net>)` behind a measurement called like that net shows NO FIGURE, on
every simulator, with the cause in its own cell.

- `ase::meas_name_shadowed` answers, for a row, the measurement in front of it whose name the
  row reads as a net. It asks the rule of issue 2136's sentence from the other side: the rule
  itself is one proc now, `ase::meas_shadow_pair`, which `ase::meas_name_shadows` (the
  sentence in the form's note, unchanged word for word) asks too.
- `ase::meas_results` answers such a row as `failed` with
  `- (behind the measurement '<name>', v(<name>) is that measurement's result, not the net <name>: to read the net here, give '<name>' another name)`
  (`ase::meas_name_shadowed_line`). Its readers show a failed row's reason in the row's cell:
  the Measures tab, the value column of the Measurements form, the report.
- `ase::campaign_index_row` writes `-` under such a row for every point, so the campaign's
  table on disk, and with it the table of Campaign Results, the Distribution and the Scatter,
  hold no figure for it.
- The cell is cut where its column ends (`- (behind the` in the Measures tab at 1366x768):
  the Measures tab shows a cut cell whole in its tip, and the Measurements form's list does
  so now too (`ase::ui::tip_attach` on the list, one line: Confirm H5).
- An `Expression over other measurements` row is left as it is (the rule never names one).
- The bench's nets are those of the netlist in hand, else those of the netlist file the run
  left in its run directory (`ase::meas_result_nets`; nothing is netlisted for it). Where no
  nets are known, the row shows what the simulator gave, as before (confirm card H2).
- NOT built (the options not chosen): no second sentence at the reading row in the form's
  note, no renaming in the deck.

### Issue 2180 (card `a-click-on-the-measurements-row-already-shown-...` -> `repair`; thing one of `four-older-low-things-...` -> `three`)

- A click on a row of the Measurements form's list writes the note anew, also on the row
  already shown and before the bench's first netlist: `<ButtonRelease-1>` on the list calls
  `ase::ui::meas_row_clicked` (the toolkit sends no selection event for a click on the row
  that is selected already).
- A field of the row's kind that is left writes the note anew, as the Name field does:
  `<FocusOut>` of each such field calls `ase::ui::meas_name_left`.
- The eleventh round's sentence is as it was, word for word (`ase::meas_name_shadow_line` is
  not touched).

### Issue 2181 (thing two)

At `Re-run Point`, a row in FRONT of the changed measurement that reads the net keeps its
figure: `ase::campaign_point_def_table` follows a measurement a row names only where that
measurement stands in front of the row (the block gives the rows of one analysis to the
simulator in stored order). The count of points that read `-` (issue 2135) and the Command
window's sentence are made from the same judgement, so they count what the table shows
(rows `H2181-P1` to `P3` read the count line of the table's file).

### Issue 2182 (thing three)

A table that cannot be written ends with
`ase: the campaign's table <file> cannot be written, so how its points ended is not filed in it: make that file writable, then run the point, or the campaign, again`
(`its folder` where the folder is the read-only one) in place of the system's
`couldn't open "<file>": permission denied` (`ase::campaign_index_write`,
`ase::campaign_index_write_why`). Every write of the table passes there, so `Run Campaign`
says the same.

### Papers and tips

Four issue files (2179 to 2182, each with What it does now, Limits, Open and a stamp);
four tips of the day in `src/startup_quiz_bank.tcl` (one per issue) and the older question
`measurement-called-like-its-net` corrected (its explanation said the row below "reads - or
a figure of the measurement"); four suites and one fixture, registered in both lists of
`tests/run_regression.tcl` in front of `headless/test_no_untitled_litter`.

## Join

For items J, K and G, which change `src/ase.tcl` and `src/ase_window.tcl` after this item.
The line figures are those of my copy AFTER THE LAST PASS (this item's uncommitted
change on `5482231da`); a proc's name is the anchor, `git diff -U0` of the copy the proof.

**`src/ase.tcl`**

| proc | what changed | line of the proc in my copy |
|---|---|---|
| `ase::meas_deck_group` | new, in front of `ase::meas_producer_of`: the group of the deck's measurement block a row is written in | 9963 |
| `ase::backend::ngspice::meas_block` | its two loops that sort the rows ask `ase::meas_deck_group` (the deck's lines are as they were) | 42715 |
| `ase::meas_results` | a counter of the row's place (`mi`, it counts EVERY row); behind `set val ...` the row that reads a measurement in front as its net is answered `failed` with the cause, which names what the row reads | 10253 |
| `ase::meas_name_shadows` | body rewritten over `ase::meas_shadow_pair` (asked with `v`: the note's spelling); same arguments; the answers differ only where the deck's groups do | 10461 |
| `ase::meas_shadow_pair`, `ase::meas_row_reads_v` | new, behind it; `ase::meas_row_reads_v` answers the spelling as typed, or {}: for the cell (`how all`) only a spelling that is the whole of a signal field, the `vdb` family only on a row of an AC analysis (last pass: a row that names no type is answered for the family too, and `ase::meas_shadow_pair` lets it stand only where the analysis the row is BOUND to is an AC one); for the form's note (`how v`) `v( )` anywhere in a field of the Kind | 10497, 10535 |
| `ase::meas_name_shadowed`, `ase::meas_shadow_candidates`, `ase::meas_name_shadowed_line` | new, behind `ase::meas_name_shadow_line` | 10587, 10610, 10635 |
| `ase::meas_nets_asking`, `ase::meas_result_nets`, `ase::meas_result_dir`, `ase::netlist_node_names` | new, behind those | 10662 to 10733 |
| `ase::meas_standing_own` | one check before its last `return 1` | 10853 |
| `ase::meas_shown` | its body is now `ase::meas_shown_rows` (new, behind it); `ase::meas_shown` opens and closes one asking around it (`ase::meas_nets_asking`) and passes the answer or the raise on | 10893, 10900 |
| `ase::output_known_nodes` | its tail is now `ase::facts_net_names` (new, behind it); what both answer is as it was | 13286, 13297 |
| `ase::campaign_def_reads` | new, in front of `ase::campaign_point_def_table` | 33858 |
| `ase::campaign_point_def_table` | the places of the names (`tpos`, `rpos`); the loop that fills `names` | 33871 |
| `ase::campaign_index_row` | a counter of the row's place (`mj`, it counts EVERY row); the figure is kept out of the cell when the row reads a measurement in front as its net | 34022 |
| `ase::campaign_index_write` | the text is made first, written to `<table>.<pid>.part`, given the table's mode and renamed over the table; a table that is read-only raises without a write; a link, a folder that takes no new file and a table of another owner are written in place; every failure raises one sentence (`ase::campaign_index_write_why`, new, behind it, with a third argument) | 34198, 34238 |
| `ase::optexport` | behind `set deck ...`: the bench's nets and the rows behind such a measurement are worked out from the netlist the deck is made of; `dict set fstate meas_nets ...` behind `dict set fstate rundir {}` | 35867 |
| `ase::optexport_manifest` | a measure of the Measurements list gets the key `behind` when `ase::optexport` gave it one | 36001 |

Comments only: the heads of `ase::campaign_point_def_how` and `ase::meas_standing`.

**`src/optexport_measures.py`**: one `elif x.get("behind"):` branch in `measures_detail`, in
front of the branch for a row the simulator did not report.

**`src/ase_window.tcl`** (not touched by the second repair pass)

| proc | what changed | line in my copy |
|---|---|---|
| `ase::ui::measurements_dialog` | TWO lines added behind the list's `<<TreeviewSelect>>` binding: `bind $w.rows <ButtonRelease-1> [list ase::ui::meas_row_clicked $key]` and `ase::ui::tip_attach $w.rows` (with its comment) | 18146 to 18150 |
| `ase::ui::meas_row_clicked` | new, behind `ase::ui::meas_pick` | 18280 |
| `ase::ui::meas_show_rows` | ONE `bind ... <FocusOut>` line behind the widget of each field of the kind (entry and list alike), in front of the `if {$inline}` that places it | 18523 to 18525 |

Comments only: inside `ase::ui::meas_note`, above `ase::ui::meas_name_left`.

- **Not touched:** `ase::ui::campaign_results`, `ase::ui::campres_rerun`, `ase::ui::camp_run`,
  `ase::ui::campres_run_line`, `ase::ui::status_why`, `ase::ui::tip_attach` (called once
  more, not changed),
  `ase::ui::meas_tab_value`, `ase::ui::meas_value_cell`, `ase::ui::meas_note`'s code,
  `ase::ui::meas_harvest`, `ase::ui::meas_show`, `ase::ui::fit_height`. The cause in a
  row's cell rides the `failed` row those cells showed already.
- **The plain `bind`s replace** what stood on `<ButtonRelease-1>` of the form's list and on
  `<FocusOut>` of a field of the kind (nothing stood there); an item that binds the same
  events on the same widgets must join the scripts, not add a second `bind`.
- **A proc of the eleventh round whose BODY is replaced:** `ase::meas_name_shadows`. An item
  that edits its old body meets a conflict; the rule's text is in `ase::meas_shadow_pair` and
  `ase::meas_row_reads_v` now.
- **A meaning that moved under callers:** `ase::meas_results` can answer `failed` for a row
  the simulator gave a figure for; `ase::campaign_point_def_how` answers `same` for a row in
  front of a changed measurement it names inside `v( )` (it answered `changed`), and
  `changed` for a row whose named measurement changed sides of it; `ase::campaign_index_write`
  raises a sentence that begins `ase: the campaign's table` (it raised the system's own).
  A caller that matches `permission denied` in what the write raises no longer matches (the
  one I found, row D8b of `test_ase_campaign_rerun_running_dash_1985`, is turned).
  `ase::campaign_index_write` leaves a file `index.tsv.<pid>.part` in the campaign's folder
  for the length of one write: a reader of that folder's files sees it only then (and the
  one of a process that died while it wrote, for good).
- **Two names of other procs that `ase::meas_result_nets` reads inside a `catch`:** the key
  `path` of the variable `ase::netlist_facts_slot` and the word `warm` in the key `state` of
  what `ase::facts_status` answers (the netlist in hand). An item that renames either gets
  no error from it: the nets are then read from the file beside the measurement file only.
- **A state key that is new:** `meas_nets`, in the frozen bench of an exported pack only
  (`measures_state.tcl`); `ase::meas_result_nets` answers it first when a state holds it. No
  saved state and no session state holds it. **A manifest key that is new:** `behind`, on a
  measure of the Measurements list (optional; the protocol word is as it was).
- **Who else asks `ase::output_known_nodes` / `ase::facts_net_names`, NOT changed** (a word of
  a source's value still counts as a net there): `ase::meas_name_shadows` (the form's note of
  issue 2136, when a netlist is in hand), `ase::ui::meas_shadows` in `src/ase_window.tcl`
  (the same note), and `ase::ui::output_editor_ok` in `src/ase_window.tcl` (the check of an expression typed
  into the Outputs pane). Only the dash's rule asks the
  node positions (`ase::netlist_node_names` through `ase::meas_result_nets`).
- **Suites of other items turned here, each with its reason in the suite:**
  `tests/headless/test_ase_campaign_meas_meaning_2056.tcl` (rows N1 and N2: a row in front
  keeps its figure; one case added with the measurement in front) and
  `tests/headless/test_ase_campaign_rerun_running_dash_1985.tcl` (row D8b: the sentence).
- **Registration:** five names in both lists of `tests/run_regression.tcl`, in front of
  `headless/test_no_untitled_litter` (the fifth, `test_ase_meas_behind_net_deck_2179`, behind
  `test_ase_meas_behind_net_dash_2179`). An item that adds names at the same place meets a
  conflict of lines only: keep both, then the driver's `check_lists.tcl`.
- **Tips of the day:** four questions added behind `measurement-called-like-its-net`, whose
  `why` and proof are changed too; the topics `ASE-L outputs`, `ASE-L Re-run Point` and
  `ASE-L run directory` now stand at the cap of six, `Campaign table` one under it. An item
  that adds a question under one of those three must take another topic. The second repair
  pass changed the `why` and the proof of
  `row-behind-a-measurement-called-like-its-net-reads-a-dash` (the spellings, the deck's
  groups) and added no question.
- **A fixture others may use:** `tests/headless/meas_file_fixture_2179.tcl` (a stand-in
  simulator that writes a given measurements file). It is sourced by my suites only.
- **A suite that starts real simulators:** `test_ase_meas_behind_net_deck_2179` starts
  `/usr/bin/ngspice` (or `$XSCHEM_TEST_NGSPICE_STOCK`) and the user's build
  (`$XSCHEM_TEST_NGSPICE_FORK`, else the first executable entry of the tester's own
  `~/.xschem/ase_simulators` that is another file), each eight times on a small RC deck, one
  at a time; it never takes the `ngspice` of the PATH for the stock one.

## The rows, and how each was seen red

How: each suite file of my copy was run on THE CODE BEFORE THE ROUND, built
(`/home/analog/g11z`), through the launcher with `XSCHEM=/home/analog/g11z/src/xschem`
(`/home/analog/gbs15/R12/H/suite.sh <arm> <suite> /home/analog/g11z`), without a display and
on the private display; then on my copy on the three arms. Logs:
`/home/analog/gbs15/R12/H/logs/<suite>.<arm>.<g11z|g12h>.txt`.

| suite | red on the code before | green there (controls: what must not move) |
|---|---|---|
| `test_ase_meas_behind_net_dash_2179` | N1 to N6, R1, R2, R3, R6, C1, C3, C5; on the display G1, G2 | R4, R5, C2, C4 |
| `test_ase_meas_note_anew_2180` | N1; on the display F1, F2, F4 | F3, F5 |
| `test_ase_rerun_front_row_keeps_2181` | J1 to J4, P1 to P4 | J5 |
| `test_ase_campaign_table_unwritable_2182` | W1, W3, S1 | W2, W4, S2 |

What the reds were (from the logs):

- **2179.** `N1` to `N6` and `2180-N1` are red there because the proc they ask is not there
  (`RAISED: invalid command name`): they fence the new procs, not the old fault. The old
  fault itself is what `R1` shows (`{top ok 1.161189e+00 {}}` where the cause is expected: the
  measurement's average under the row's name, as a stock simulator files it), `R3` (the cells
  of the Measures tab and of the form hold that figure), `C1` (the table's file holds
  `1.161189e+00` under `top` in both rows), `G1` (Campaign Results: the cells, the
  Distribution `n = 2 of 2`, two dots in the Scatter). `G2`: `NO TIP ARMED` over the form's
  list. `R2` (the user's build's lines) was
  red by its words only: the row read `failed` with ASE-L's general reason (`the simulator
  did not report this measurement: the condition it asks about may never occur in this
  run`), not the cause.
  `R6`, `C3`, `C5`: the cure followed brought the old figure back, or the table was not
  written anew with `-`.
- **2180.** `F1`: `{a {} 0} {} 0 a {} 1`: after the click on the row already shown the note
  was still empty. `F2`: the second click. `F4`: with Signal emptied and the field left the
  note still held the sentence about the name. `F3` and `F5` were green on the old code and
  are controls of what stays (`F5` on the old code for the wrong reason: the sentence had
  never left).
- **2181.** `J1`: `{pre - a - top - e -}` where `{pre 5 a - top - e -}` is expected. `P1`:
  the table's file read `-` under `pre` in the other point's row and counted that point.
- **2182.** `W1`: `RAISED:couldn't open ".../campaign/index.tsv": permission denied`. `W3`:
  the same from `Run Campaign`. `S1`: the proc of the sentence is not there.

Rows of other suites that this item turns, each with its reason written in the suite:
`test_ase_campaign_meas_meaning_2056` rows `N1` (case 26: `{c - a -}` became `{c 5 a -}`)
and `N2` (the judge over the card's shape: `vbg` behind the rows that read `v(vbg)` leaves
them their figures; a case added with `vbg` in front, where they all read `-`);
`test_ase_campaign_rerun_running_dash_1985` row `D8b` (the leg that matched `permission
denied` matches the sentence).

## What changed that nobody asked for

Each was needed to build the four, or follows from them; none is a new door.

1. **`ase::meas_name_shadows` has a new body** (the eleventh round's finder for the form's
   sentence). The rule for two rows is one proc now (`ase::meas_shadow_pair`), asked from
   both sides, so the sentence at the measurement and the dash at the row cannot disagree.
   Fence: row `H2179-N5` (six lists, every row, both finders) and the eleventh round's own
   suite `test_ase_meas_name_like_net_2136`, green as it was.
2. **A measurement that changed sides of a row turns that row to `-` at `Re-run Point`**
   (the other half of issue 2181's rule in `ase::campaign_point_def_table`: in front it is
   read, behind it is not). Without it the cure of issue 2179 (the row moved in front of the
   measurement, or the measurement renamed) left the old point's wrong figure standing under
   the row. Rows `H2181-J2`, `H2181-J3`, `H2179-C5`.
3. **The Measures tab reads `not measured in this run` under such a row after the cure,
   until the bench is run again** (`ase::meas_standing_own`): the figure the run filed under
   the row's name is the measurement's. Row `H2179-R6`.
4. **A file is read that was not read before:** the netlist a run left in its run directory
   (`<cell>.spice`), for the bench's nets, only where no netlist is in hand and only for a
   list that holds such a pair of rows (`ase::meas_result_nets`). Nothing is written, nothing
   netlisted, no folder made (row `H2179-N6`).
5. **`ase::campaign_index_write` makes the table's text before it opens the file.** A raise
   while the text is made no longer leaves an emptied table. A folder that cannot be made
   ends with `ase: the campaign's table <file> could not be written: <the system's words>`.
6. **`Run Campaign` says the same sentence** when the table cannot be written (it passes the
   same proc; row `H2182-W3`).
7. **The Export for Optimizer's results** carry `ase::meas_results` verbatim: such a row
   would be `failed` there where the nets are known to it. In a pack they are not (Gap 3),
   so nothing changes there.
8. **Two suites of other items turned** (the rows section above).
9. **The Measurements form's list has the tip of a cut cell** (one line; Confirm H5).
10. **A just-written netlist file is not remembered:** `ase::meas_result_nets` keeps a
    file's nets by its path, time and size only once the file is two seconds old (a file
    written twice in one second with one size would have answered the first writing's nets).

## The user's form, both simulators (Today and after)

How: the user's start line as typed, on a scratch workarea in a throwaway HOME (a copy of the
user's settings, read only: the eleventh round's `G/reh/home0`), off screen under openbox at
1366x768 (and twice at 1920x1080), the steps pressed by a probe sourced from that HOME's
`~/.xschem/colors` (`/home/analog/gbs15/R12/H/reh/typed.sh`, probes `h1.tcl`, `h2.tcl`,
`h4.tcl` and `h5.tcl`,
logs `reh/logs/<name>.txt`, pictures `reh/logs/<name>_*.png`). The bench: `tb_bandgap` of
`sky130A/xschem_libs/sky130_tests_ase`. One simulation at a time, `num_threads=2`. Simulators:
the stock `/usr/bin/ngspice` (it says `ngspice-45.2`) through `reh/stockbin`, and the user's
build through `/home/analog/gbs15/R9/simbin/ngspice` (it says `ngspice-54`). `b_*` is the code
before the round (`/home/analog/g11z`), `a_*` my copy.

**The rows:** `pre` = Maximum of `v(vbg)`, `vbg` = Average of `v(vbg)`, `top` = Maximum of
`v(vbg)`, `e` = Expression `v(vbg)+v(vbg)`, all on `tran1`. `Netlist and Run`; then a campaign
of two points over a variable `exit` with `1 2` (the variable and its axis were set by script,
not typed); `Results…`.

| run | Measures tab after the run: `pre`, `vbg`, `top`, `e` | the campaign's table, first point: `pre vbg top e` | Distribution of `top` | Scatter, Y `top` |
|---|---|---|---|---|
| `b_stock_1366` (Today, stock) | 1.341345e+00, 1.161189e+00, **1.161189e+00**, 2.322378e+00; `Status: Ready` on green | `1.341345e+00 1.161189e+00 1.161189e+00 2.322378e+00` | `n = 2 of 2 mean 1.15738 ...` | 2 points |
| `a_stock_1366` (after, stock) | 1.341345e+00, 1.161189e+00, the cause, 2.322378e+00 | `1.341345e+00 1.161189e+00 - 2.322378e+00` | `This column holds no numbers.` | the same words, no point |
| `b_fork_1366` (Today, the user's build) | 1.34623e+00, 1.16865e+00, `the simulator did not report this measurement: the condition it asks about may never occur in this run`, 2.337292e+00 | `1.34623e+00 1.16865e+00 - 2.337292e+00` | `This column holds no numbers.` | no point |
| `a_fork_1366`, `a_fork_1920` (after, the user's build) | 1.34623e+00, 1.16865e+00, the cause, 2.337292e+00 | `1.34623e+00 1.16865e+00 - 2.337292e+00` | `This column holds no numbers.` | no point |

"The cause" is, in all three `a_*` runs, word for word:
`- (behind the measurement 'vbg', v(vbg) is that measurement's result, not the net vbg: to read the net here, give 'vbg' another name)`.
In the main window's Measures tab at 1366x768 the Value column is 121 pixels wide and the
cell shows `- (behind the` (picture `a_fork_1366_outs.png`); the Simulation Log's report line
holds it whole. The pointer rested on that cell (`h5.tcl`, run `a_tip_1366`, the user's build):
the tip shows the whole sentence on one line, 1142 pixels wide, from the screen's left edge,
whole on the 1366 pixels (picture `a_tip_1366_tip_measures.png`); the same over the Value
cell of `top` in the Measurements form's list (that column is 462 pixels wide and shows `-
(behind the measurement 'vbg', v(vbg) is that meas`; picture `a_tip_1366_tip_form.png`); no
tip over the Name cell, which fits.

**Every figure against a second reading of the result files.** The probe printed the text of
each measurement file as it stood, and the plain run's files were kept
(`reh/keep/<name>/`); a second program with none of ASE-L's code
(`reh/readraw.py`, Python over the binary raw file) read the net `v(vbg)` of the transient:

| run | raw file: maximum of `v(vbg)` | raw file: average (trapezoid) | raw file: minimum | the measurement file's lines |
|---|---|---|---|---|
| `a_stock_1366` | 1.341345e+00 at 4.505e-06 | 1.161189e+00 | -4.063593e-16 | `pre = 1.341345e+00`, `vbg = 1.161189e+00`, `top = 1.161189e+00 at= 0`, `e = 2.322378e+00` |
| `a_fork_1366` | 1.346234e+00 at 4.525e-06 | 1.168646e+00 | -2.071825e-17 | `pre = 1.34623e+00`, `vbg = 1.16865e+00`, no line for `top`, `e = 2.337292e+00` |

So `pre` and `vbg` in the cells are the net's maximum and average; what the stock simulator
files under `top` is the AVERAGE (the measurement `vbg`), where the net's maximum 1.341345 is
meant: the figure Today's cells showed and the cells no longer show. `e` is twice the
average on both (an Expression reads the measurement: left as it is). After the Kind of
`vbg` was made `Minimum` and the points run again, the table's cells under `vbg` read the raw
file's minimum of the first point (`-4.063593e-16`, `-2.07182e-17`), and `-` under `top`; the
kept `campaign_index.tsv` and the two points' measurement files agree cell by cell.

**The cure of issue 2179 in that form** (`h4.tcl`: after `Netlist and Run`, Outputs >
`Measurements…`, the row `vbg`, Name `vbg_avg`, `OK`; then `Netlist and Run` again):

| run | after the rename, not run yet: `pre`, `vbg_avg`, `top`, `e` | after the second run | the second run's file |
|---|---|---|---|
| `a_cure_stock_1366` | 1.341345e+00, `not measured in this run`, `not measured in this run`, 2.322378e+00 | 1.341345e+00, 1.161189e+00, **1.341345e+00**, `the simulator did not report this measurement: ...` | `top = 1.341345e+00 at= 4.505000e-06` |
| `a_cure_fork_1366` | 1.34623e+00, `not measured in this run`, `not measured in this run`, 2.337292e+00 | 1.34623e+00, 1.16865e+00, **1.34623e+00**, the same words under `e` | `top = 1.34623e+00 at= 4.52500e-06` |

So the cure the cell names gives `top` the net's maximum (what `pre` reads) on both
simulators. Two things beside it, both older: before the second run `e` still shows the
figure of the first run (Defect H10); and after the rename `e` = `v(vbg)+v(vbg)` reads the
NET, a whole waveform, so it has no figure and the run's measurement file holds the
printout of that vector (Open H11).

**Issue 2181 in that form** (Kind of `vbg` to `Minimum`, `OK`, click on row 1, `Re-run Point`):

| run | the OTHER point's row, `pre vbg top e` | the line above the table ends |
|---|---|---|
| `b_stock_1366`, `b_fork_1366` (Today) | `- - - -` | `1 point reads -: press Re-run Point on that row, or Run Campaign (a measurement's meaning changed since it ran).` |
| `a_stock_1366` | `1.301221e+00 - - -` | the same line (the count is still 1: the cells under `vbg` and `e`) |
| `a_fork_1366`, `a_fork_1920` | `1.30572e+00 - - -` | the same |

Click on row 2, `Re-run Point`: the line is the table's own again in every run.

**Issue 2182 in that form** (click on row 1, `Re-run Point`; four seconds later the probe
made `campaign/index.tsv` read-only, `a-w`; the user would have the `chmod` ready in a
terminal):

| run | `Status:` and its reason | the line above the table |
|---|---|---|
| `b_stock_1366`, `b_fork_1366` (Today) | `Status: Error` on red, `couldn't open ".../run/campaign/index.tsv": permission denied` | the same words, one line |
| `a_stock_1366`, `a_fork_1366`, `a_fork_1920` | `Status: Error` on red, `ase: the campaign's table .../run/campaign/index.tsv cannot be written, so how its points ended is not filed in it: make that file writable, then run the point, or the campaign, again` | the same sentence, on TWO lines, whole in view (picture `a_fork_1366_unwritable.png`) |

The row of the point reads `-` in every cell (the file as the press wrote it when the point
started: `# stopped while it ran (shown as not run): shard-0001`). File made writable, click
on row 1, `Re-run Point`: `Status: Ready`, the row holds its figures. The sentence takes one
line more than the system's words did: at 1366x768 the window keeps its size
(`1169x690+173+0`), `Re-run Point` and `Close` stay in view, and the table is 20 pixels lower
(144 where it was 164: the older giving way of the table, the card's fourth thing, not
built); at 1920x1080 the window is `1169x762` where it was `1169x728` when it opened, its
lower edge at 1056 of 1080.

**Issue 2180 in that form** (`h2.tcl`, no simulator; the rehearser's steps of the eleventh
round, `/home/analog/gbs15/R11/reh/c/sc/f2.tcl`, then the steps of Defect M10):

| step | `b_f2_1366` (Today) | `a_f2_1366` |
|---|---|---|
| four rows typed; the row `vbg` clicked, the editor on the Waveforms window | note empty | note empty |
| the pointer over the schematic window once; the row `vbg` clicked (it is the row shown) | **note empty** | the sentence |
| the same click a second later | note empty | the sentence |
| the row `pre`, then the row `vbg` | the sentence | the sentence |
| the pointer over the Waveforms window; the row `vbg` clicked | the sentence (left from before) | note empty (the nets are not known there: issue 2180's Limits) |
| the pointer over the schematic window; the row `vbg` clicked | the sentence | the sentence |
| `Signal` emptied, the keyboard taken to `Name` | **the sentence still** | `'vbg' needs a value for Signal` |
| `Signal` typed again, the keyboard taken to `Name` | **`'vbg' needs a value for Signal` still** | the sentence |

`OK` in view at every step (the form's lower edge at most 583 of 768, 895 of 1080 in
`a_f2_1920`). A click that brings or takes the sentence gives the form the height it asks
for, as showing a row does (462 and 522 pixels high, at the place it stood); at a leave of a
field the form kept its size. After every one of the eleven runs: xschem ended with exit 0,
nothing new or changed under the tree's `sky130A`, no autosave file in the tree, no
background error, no error of a probe.

## Time and memory at the user's size, Before and After

40 points by 75 measurements behind the stand-in simulator, one process, without a display
(`/home/analog/gbs15/R12/H/p_time.tcl` through `probe.sh`; logs `logs/time_before.txt` on
`/home/analog/g11z`, `logs/time_after.txt` on my copy; one run each, the machine's load near
10). `plain`: no row reads a measurement's name (the common list). `behind`: a measurement
called like the bench's net first and the 74 rows behind it reading `v(<that net>)` (the
worst list for the new finder: every row behind is judged).

| what | `plain` before | `plain` after | `behind` before | `behind` after |
|---|---|---|---|---|
| the campaign | 5278 ms | 4557 ms | 5249 ms | 5166 ms |
| `Re-run Point`, nothing changed | 3384 ms | 3170 ms | 3306 ms | 4196 ms |
| `Re-run Point` after the first measurement changed (two presses) | 2780, 3072 ms | 2971, 3063 ms | 763, 723 ms | 607, 727 ms |
| the table's rows of 40 points built once (`ase::campaign_index_row`) | 1853 ms | 1445 ms | 208 ms | 300 ms |
| what a run measured, 75 rows (`ase::meas_results`) | 8.0 ms | 7.9 ms | 6.8 ms | 19.1 ms |
| the same beside the run's own list (`ase::meas_shown`) | 93 ms | 75 ms | 78 ms | 149 ms |
| the process's largest memory (`VmHWM`) | 35064 kB (both lists) | 35008 kB | | |

The common list pays nothing that one run can tell from noise (the finder looks at a row
only when its text holds `v(<a name in front>)`). The worst list pays about 12 ms at a read
of a run's 75 rows, about 70 ms at the Measures tab's reader, about 90 ms for a table of 40
points, and `Re-run Point` with nothing changed took 0.9 s longer in the one run (several
builds of the table; one run, not repeated). In `behind` after, the second point's row reads
`-` in 74 of its 79 cells, as it must.

## Cards

Nothing here was chosen for the user. The one clean list:

| card | kind | about |
|---|---|---|
| Look H-L1 | look | 2179, 2181: the row behind reads `-` with its cause; the row in front keeps its figure at `Re-run Point` |
| Look H-L2 | look | 2180: the form's note at a click on the row shown and at a leave of `Signal` |
| Look H-L3 | look | 2182: the sentence when the table's file cannot be written |
| Look H-L4 | look | 2179: the state as loaded, NO Run Directory set: the dash stays after a wire is drawn, after `u`, and in a new session (second repair pass) |
| Confirm H1 | confirm | 2179: the words in the cell |
| Confirm H2 | confirm | 2179: only where the bench's nets are known (the netlist in hand, else the netlist file beside the measurement file); with neither, the simulator's figure, as before |
| Confirm H3 | confirm | 2179, 2181: after the cure and before the next run the row reads `not measured in this run`, and `-` in the table |
| Confirm H4 | confirm | 2182: the words of the sentence |
| Confirm H5 | confirm | 2179: the form's list shows a cut cell whole in a tip (one line added) |
| Open H6 | open | 2179: the campaign's table has no place for the cause |
| Open H7 | open | 2182: a press that files what the points' folders hold already |
| Open H8 | open | 2181: a measurement behind the row on ANOTHER analysis |
| Open H9 | open | 2180: before the first netlist a click with the editor on another window empties the note (issue 2136's Open 4, still the user's) |
| Defect H10 | defect (older, NOT built) | Measures tab: an Expression that reads a measurement through `v( )` keeps its old figure after that measurement was given another meaning |
| Open H11 | open (older, met in the rehearsal) | 2136, 2179: the cure both sentences name (another name for the measurement) leaves an Expression that USED the measurement through `v( )` reading the net |
| Confirm H12 | confirm (built in the second repair pass, by the driver's ruling) | 2179: an exported pack's own script hands an optimizer NO figure for such a row, and ends with exit code 1 |
| Confirm H13 | confirm (second repair pass, narrowed in the last pass) | 2179: `v(<name>)` and the bare name on any analysis, and `vdb( )`, `vm( )`, `vp( )`, `vr( )`, `vi( )` on an AC one, get the dash where they are the whole of a signal field with no blank inside; every other spelling keeps the general words; the form's sentence still speaks of `v( )` alone |
| Confirm H14 | confirm (second repair pass, the last pass) | 2182: the table is written beside itself, given the old table's mode and renamed; a write that fails on the way (a full disk) says `could not be written, so it is as it was: <the system's words>` |

Driven in the user's form (the section above): the three looks at 1366x768 on both
simulators (H-L2 needs none), H-L1 and H-L3 at 1920x1080 on the user's build, H-L2 at
1920x1080. Confirm H3 (the cure) at 1366x768 on both simulators, Confirm H5 (the tip under the
pointer) at 1366x768 on the user's build. NOT driven there: the campaign's half of Confirm H3 (row `H2179-C5`), a second session window, the
user's own Windows X server. In the second repair pass, all at 1366x768: look H-L1 as typed
(the campaign with Kind `Temperature`, values `27 50`) and look H-L3 on both simulators, look
H-L2 on the user's build, look H-L4 and with it Confirm H2 and Confirm H13 on a stock
ngspice; Confirm H12 with the pack's own script on both simulators (not through the menu);
Confirm H14 by rows only.

**The start of every look** (as typed, from the root of the tree; run so through
`/home/analog/gbs15/R12/H/reh/typed.sh` and, in the second repair pass, through
`/home/analog/gbs15/R12/H/reh2/typed.sh`, the second reader's launcher with my paths):
`rm -rf ~/r12try_wa` ; `mkdir -p ~/r12try_wa/sim && cp -r sky130A ~/r12try_wa/` ;
`ln -s "$PWD/src" ~/r12try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r12try_wa/xschem_libs_newsym` ;
`cd ~/r12try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r12try_wa/sim` ;
close the `Tip of the day` with its `Close`; Tools > `Launch ASE-L`. For looks H-L1, H-L2
and H-L3 then: Setup > `Run Directory…`, Directory `~/r12try_wa/run`, `OK` (a campaign does
not run without one: its form says `this bench names no run directory, so a campaign would
build its shards in the directory every other cell shares: set one in Setup > Run
Directory…` and `Run Campaign` is grey; met in the rehearsal `b_stock_u3n`). LOOK H-L4 BEGINS
WITHOUT IT, as every saved state of the user is.

### Look H-L1 (issues 2179, 2181): the row behind reads `-` with its cause, the row in front keeps its figure

1. Outputs > `Measurements…`; `Add`, Name `pre`, Kind `Maximum`, Analysis `tran1`, Signal
   `v(vbg)`; `Add`, Name `vbg`, Kind `Average`, Analysis `tran1`, Signal `v(vbg)`; `Add`, Name
   `top`, Kind `Maximum`, Analysis `tran1`, Signal `v(vbg)`; `Add`, Name `e`, Kind `Expression
   over other measurements`, Expression `v(vbg)+v(vbg)`; `OK`.
2. Simulation > `Netlist and Run` (36 to 44 s on a stock ngspice 45.2 in the four runs of the
   rehearsals, about 15 s on the user's build). `Status: Ready` on green. The Measures tab
   of the main window: `pre` 1.346, `vbg` 1.169, `e` 2.337 (the user's build; 1.341, 1.161,
   2.322 on a stock one), and `top` reads `- (behind the`, cut where the column ends (the
   Value column is 121 pixels wide at 1366x768). Bring the ASE-L window in front (the run
   leaves the Waveforms window in front) and rest the pointer on that cell: after half a
   second a tip comes up, one line as wide as the window's pane, that holds
   `- (behind the measurement 'vbg', v(vbg) is that measurement's result, not the net vbg: to read the net here, give 'vbg' another name)`;
   it goes when the pointer leaves the cell.
   The same words on both simulators; no figure under `top` on either.
3. Outputs > `Measurements…`: the Value column reads the same for `top` (rest the pointer on
   it: the same tip); click the row `vbg`: the note reads the eleventh round's sentence, as it
   did (`ase: 'top' below reads v(vbg), and behind a measurement called vbg the simulator
   takes that for this measurement's result, ...`). `Cancel`.
4. Simulation > `Campaign…`, `Add…`, Kind `Temperature`, values `27 50`, `OK`; `Run
   Campaign` (two points; about 30 s on the user's build, about a minute and a half on a stock
   ngspice 45.2: the line reads `2 of 2 done — 2 ran, 0 failed`); `Results…`: under `top` both
   rows read `-`; under `pre`, `vbg`, `e` their
   figures: `1.34623e+00 1.16865e+00 - 2.337292e+00` and `1.30774e+00 1.15617e+00 -
   2.312348e+00` on the user's build, `1.341345e+00 1.161189e+00 - 2.322378e+00` and
   `1.306725e+00 1.151582e+00 - 2.303164e+00` on a stock one. Distribution, Column `top`: `This
   column holds no numbers.` (the other three columns read `n = 2 of 2` and a mean). Scatter
   with X `temp` and Y `top`: the same words and no point; with Y `pre`, `vbg` or `e`: two
   points over 27 and 50.
   (Typed so in the rehearsals `b_stock_u3` and `b_fork_u3` at 1366x768, the second reader's
   probe on my copy, where the Scatter was picked with X `shard`; in the last pass typed once
   more AS WRITTEN on a stock ngspice at 1366x768: `d_stock_u3w` for steps 1 to 5 with the
   Scatter's X `temp`, `d_stock_u3t` for the tip of steps 2 and 3.)
5. Outputs > `Measurements…`, click the row `vbg`, Kind `Minimum`, `OK`. Click row 1 of the
   table, `Re-run Point`: row 2 reads `1.30774e+00 - - -` (`1.306725e+00 - - -` on a stock
   one): THE FIGURE UNDER `pre` STAYS (it stands in front of `vbg` and reads the net), and
   the line above the table ends `1 point reads -: press Re-run Point on that row, or Run
   Campaign (a measurement's meaning changed since it ran).` Row 1 now holds the minimum
   under `vbg` (a figure near zero: `-4.063593e-16` on a stock one) and `-` under `top`.
   Click row 2, `Re-run Point`: the line is the table's own again (`... 2 of 2 points ran, 0
   failed.`) and row 2 reads `1.306725e+00`, its own minimum, `-`, and the Expression's figure.

### Look H-L2 (issue 2180): the note under the Measurements form

1. Right after the start (no netlist yet): Outputs > `Measurements…`, the four rows of look
   H-L1 typed. Click the row `vbg`: the note is empty (the editor stands on the Waveforms
   window that ASE-L opened). Move the pointer over the schematic window once, back to the
   form, and click the row `vbg` AGAIN (it is the row shown): the note reads
   `ase: 'top' below reads v(vbg), and behind a measurement called vbg the simulator takes that for this measurement's result, not for the net vbg (it then reads - or a figure of this measurement): to read the net there, give this measurement another name`
   and `OK` is in view (the form's lower edge at 583 of 768). Click it once more: the same.
2. Click into `Signal`, empty it, click into `Name`: the note reads `'vbg' needs a value for
   Signal`. Click into `Signal`, type `v(vbg)`, click into `Name`: the sentence again. The
   form has not moved. `Cancel`.

### Look H-L3 (issue 2182): the table's file cannot be written

After look H-L1 (the campaign has run, Campaign Results is open). In a terminal have ready,
not yet entered: `chmod a-w ~/r12try_wa/run/campaign/index.tsv`. Click row 1 of the table,
`Re-run Point`, and enter the terminal's line while the point runs. When the point ends:
`Status: Error` on red in the ASE-L window, and the line above the table reads, on two lines,
`ase: the campaign's table /home/<you>/r12try_wa/run/campaign/index.tsv cannot be written, so how its points ended is not filed in it: make that file writable, then run the point, or the campaign, again`;
row 1 reads `-` in every cell; `Re-run Point` and `Close` are in view. In the terminal
`chmod u+w ~/r12try_wa/run/campaign/index.tsv`; click row 1, `Re-run Point`: `Status: Ready`,
the row holds its figures. (In the rehearsal the probe made the file read-only four seconds
after the press; nobody typed in a terminal.)

### Look H-L4 (issue 2179): the state as loaded, no Run Directory set

The start as above WITHOUT Setup > `Run Directory…` (the run then goes to `~/r12try_wa/sim`,
the folder of the start line's `--netlist_path`).

1. The four rows of look H-L1, step 1, and a fifth: `Add`, Name `tbare`, Kind `Maximum`,
   Analysis `tran1`, Signal `vbg` (the bare name); `OK`. Simulation > `Netlist and Run`.
   `Status: Ready`. The Measures tab: `top` reads `- (behind the`, and its tip the cause with
   `v(vbg)`; `tbare` the same with `vbg is that measurement's result`; `pre`, `vbg`, `e` their
   figures. Outputs > `Measurements…`: the Value column reads the same; `Cancel`.
2. Draw a wire in an empty corner of the sheet (`w`, two clicks, `Esc`); do not save. Outputs >
   `Measurements…`: the Value cells of `top` and `tbare` still read the cause (before the
   second repair pass: `1.161189e+00`, the average, on a stock simulator). `Cancel`.
3. `u` (the wire is taken back; the title keeps its `*`): the same.
4. Leave xschem (`No` to both questions), start it again with the last line of the start
   (`cd ~/r12try_wa && ./sky130A/run.sh ...`), Tools > `Launch ASE-L`, type the five rows
   again, `OK`, run nothing: the Measures tab shows the last run's figures for `pre`, `vbg`
   and `e`, and the cause under `top` and `tbare`.

Rehearsed so on a stock ngspice 45.2 at 1366x768 (`b_stock_u1`: steps 1 to 3; `b_stock_u2`:
step 4, a second start on the same folder); the wire was drawn by `xschem wire`, the undo by
`xschem undo`, not typed.

### Confirm H1 (issue 2179): the words in the cell

What it does now: `- (behind the measurement 'vbg', v(vbg) is that measurement's result, not the net vbg: to read the net here, give 'vbg' another name)`
in the row's Value cell of the Measures tab and of the Measurements form, after a run, on
every simulator; the run's report in the Simulation Log says it behind `top:`.
Steps: look H-L1, steps 2 and 3.
Chosen to build at all: the dash FIRST, so that the cut cell (121 pixels in the Measures
tab at 1366x768) starts with what the card asks, `-`; then the cause; then the one cure the
row's owner can follow. The other ways: the cause first (`behind the measurement 'vbg' ...`:
the cut cell then shows no dash); the dash alone and the cause only in the tip (a new tip
with its own text: not the cell).
Where it is NOT so: the campaign's table reads `-` alone (Open H6).

### Confirm H2 (issue 2179): only where the bench has a net of that name

What it does now: the row has no figure only when the measurement in front is called like a
NET of the bench. A net is a name in a node position of the bench's netlist (a word of a
source's value such as `dc` or `pulse`, a model's name and a parameter are none). The netlist
is the one ASE-L has in hand; where none is in hand (an unsaved edit of the sheet, a save of
the sheet, a new session), the file `<cell>.spice` that lies beside the run's measurement
file: in the state's run directory, or, for a state that names none, in the directory the
run was made in.
Steps: look H-L4 (the state as loaded: the run, a wire, `u`, a new session; the dash stays at
each). Rows `H2179-N3`, `N6`, `R5`, `Z1`, `Z2`, `W1`, `W2`.
Chosen to build at all: the rule is the eleventh round's own (issue 2136: a name that is no
net is a measurement the later row USES through `v( )`, which is right as it stands). The
other way: no figure whenever the row holds a name in front, nets or no nets (a `-` where a
user reads a measurement through `v( )` on purpose).
WHERE THE DASH DOES NOT HOLD: when no netlist is in hand AND no file `<cell>.spice` lies
beside the measurement file. Then the row shows what the simulator filed (on a stock ngspice
the measurement's figure). Typed steps that reach it: look H-L4, steps 1 and 2; then in a
terminal `rm ~/r12try_wa/sim/tb_bandgap.spice`; Outputs > `Measurements…`: the Value cell of
`top` reads `1.161189e+00` on a stock simulator. (Row `H2179-Z1`, its last leg; not driven in
the user's form.) Also: a saved result whose folder holds no `<cell>.spice`, and a netlist
whose top level is itself a `.subckt` (no net of it is known).

### Confirm H3 (issues 2179, 2181): after the cure, before the next run

What it does now: the cure followed (the measurement renamed, or the row moved in front of
it) and the bench NOT run again: the Measures tab reads `not measured in this run` under the
row, and the campaign's table reads `-` under it for the points not run again, which the
line above the table counts. Run again, the row reads the net's figure.
Steps: after look H-L1 step 2: Outputs > `Measurements…`, click the row `vbg`, Name
`vbg_avg`, `OK`: the Measures tab reads `not measured in this run` under `vbg_avg` and under
`top`, and `pre` keeps its figure. Simulation > `Netlist and Run`: `top` reads 1.34623e+00,
the figure of `pre` (1.341345e+00 on a stock ngspice). Driven in the user's form on both
simulators (`a_cure_stock_1366`, `a_cure_fork_1366`); the campaign's half behind the
stand-in (rows `H2179-C5`, `H2181-J2`, `J3`).
Chosen to build at all: without it the figure the run filed under the row's name, which is
the measurement's on a stock simulator, came back as the row's own the moment the cure was
followed. The other way: none that leaves the figures right.
Where it is NOT so: a row behind a measurement that is no net was never without its figure,
so nothing changes for it.

### Confirm H4 (issue 2182): the words of the sentence

What it does now: `ase: the campaign's table <file> cannot be written, so how its points ended is not filed in it: make that file writable, then run the point, or the campaign, again`
(`make its folder writable` where the file is not there and its folder is read-only); a
failure the disk does not explain keeps the system's words: `ase: the campaign's table <file>
could not be written: <the system's words>`.
Steps: look H-L3.
Chosen to build at all: what failed, what that costs, the cure, in one sentence. The other
way: the cure first (the sentence then starts with `make ... writable` before the reader
knows what failed). It stands on two lines above the table, whole (it is longer than the
system's words by one line; the table is 20 pixels lower for it at 1366x768).
Where it is NOT so: the write that turns the row to `-` when the point STARTS is passed over
without a word when it fails, as before (issue 2182's Limits).

### Confirm H5 (issue 2179): the form's list shows a cut cell whole in a tip

What it does now: in the Measurements form's list, the pointer rested on a cell that is cut
where its column ends shows the cell's whole text in a tip, as in the Measures tab (one
line: `ase::ui::tip_attach` on the list). A cell that fits has no tip.
Steps: look H-L1 step 3, the pointer rested on the Value cell of `top`: the tip holds the
whole sentence on one line (seen in the rehearsal at 1366x768: 1142 pixels wide, whole on
the screen; row `H2179-G2` reads the text the tip is armed with).
Chosen to build at all: the card puts the cause in the row's cell, and in the form's list
the cell is cut. The other way: leave the form's list as it was (the cause is whole in the
Measures tab's tip and in the Simulation Log).
Where it is NOT so: nothing else in the form changed.

### Open H6 (issue 2179): the campaign's table has no place for the cause

Today (built): the table reads `-` under such a row, and the cause stands in the row's cell
of the Measures tab and of the Measurements form. A `-` in the table also means a point that
produced nothing.
The options: (a) as built; (b) one more sentence on the line above the table while a column
reads `-` for this cause (the line already carries the count of issue 2135); (c) a tip on
the table's cell.

### Open H7 (issue 2182): file what the points' folders hold

Today (built): after the cure the point is run AGAIN to get its row (one point's time; the
figures are in its folder already).
The options: (a) as built; (b) a press that writes the table from the points' folders
without running anything.

### Open H8 (issue 2181): a measurement behind the row on another analysis

Today (built): followed as before the issue (the row reads `-` when that measurement
changes): a `-` too many, never a figure too many. Nobody measured what the simulator reads
across analyses.
The options: (a) as built; (b) measure it on both simulators and judge by the place in the
deck.

### Open H9 (issue 2180): before the first netlist, a click with the editor on another window

Today (built): the click writes what is true at that moment. With the pointer last over the
Waveforms window the nets are not known and the note is EMPTY, also when it held the
sentence a moment before (measured in the user's form: `a_f2_1366`, the fifth row of the
table above). This is issue 2136's Open 4 (as built; say nothing until a netlist; step into
the window that holds the bench for the asking), which is still the user's: the click makes
it show at once where it showed at the next change of row.

### Defect H10 (older, NOT built): the Measures tab keeps an Expression's old figure

Measured (`/home/analog/gbs15/R12/H/p_older.tcl`, the same on the code before the round and
on my copy): a run with `m1` = Average of `v(a)` and `d` = Expression `2*v(m1)`; then `m1`
made a Minimum and the bench NOT run again. `ase::meas_shown` answers `m1` as `notrun` and
`d` as `ok 10`: the Measures tab shows `not measured in this run` under `m1` and the OLD
figure under `d`, which was computed from the old `m1`. With `d` = `2*m1` (no `v( )`) both
read `notrun`. Why: `ase::meas_ref_words` takes the argument of `v( )` out (a node is not a
measurement), while the campaign's table follows it since issue 2056.
The options: (a) leave it (the figure is the one the run filed for the row's own text);
(b) follow a name inside `v( )` when a measurement of that name stands in front of the row,
as the campaign's table does. Not built: no card names it.

### Open H11 (issues 2136, 2179; older, met in the rehearsal): the cure and an Expression that uses the measurement

Today: both sentences (the form's note of issue 2136 and the cell of issue 2179) name ONE
cure: give the measurement another name. A row that USED the measurement through `v( )` on
purpose (the card's `e` = `v(vbg)+v(vbg)`, an `Expression over other measurements`) is not
renamed with it: after the rename it reads the net `vbg`, a whole waveform, so its cell
reads `the simulator did not report this measurement: the condition it asks about may never
occur in this run` and the run's measurement file holds the printout of the vector
(measured on both simulators: `a_cure_stock_1366`, `a_cure_fork_1366`). Until the bench is
run again its cell keeps the first run's figure (Defect H10).
The options: (a) as it is (the user changes `e` to `v(vbg_avg)+v(vbg_avg)` by hand); (b) the
sentences say it (`... and change the rows that use it through v( )`); (c) the rename in
the form offers to follow the name into the rows that hold `v(<old name>)`. Not built: the
eleventh round's sentence stays word for word by the user's choice, and no card names this.

### Confirm H12 (issue 2179; built in the second repair pass by the driver's ruling): the Export for Optimizer's results

What it does now: at Export for Optimizer the pack takes the bench's nets (from the netlist
its deck is made of) into its frozen bench, and the cause for every row behind a measurement
called like its net into its manifest. The pack's own script, `python3 measures.py --rundir
<a run's folder> --json`, reports such a row as `{"status": "failed", "msg": "- (behind the
measurement 'n', v(n) is that measurement's result, not the net n: to read the net here, give
'n' another name)"}` and ends with exit code 1, on a stock simulator as on the user's build.
Before: on a stock ngspice it handed out the measurement's figure under the row's name
(`"top": 0.4173938`, the average, where the net's maximum is 0.9933024) with exit code 0.
Steps: a bench with the four rows of look H-L1; Simulation > `Export for Optimizer…`, a
folder, `OK`; in that folder `python3 measures.py --prepare run1`, the simulator's line from
`python3 measures.py --command --rundir run1` run in `run1`, then `python3 measures.py
--rundir run1 --json`. (Rehearsed by procs and with the pack's own script on both simulators,
`pack_run.sh`; the menu entry was not pressed.)
The choice that is yours to confirm: AN OPTIMIZER THAT WAS HANDED A FIGURE FOR THAT ROW IS
HANDED NONE, and a run of it that went on may now stop at exit code 1. The cure is the one
the cause names (another name for the measurement), then a new export.
Where it is NOT so: a pack exported before this (it holds neither the nets nor the cause)
reads as it did until it is exported again.

### Confirm H13 (issue 2179; second repair pass, narrowed in the last pass): the other spellings

What it does now: a row whose Signal is, whole and with no blank inside, `vdb(<name>)`,
`vm( )`, `vp( )`, `vr( )` or `vi( )` on an AC analysis, or the bare name or `v(<name>)` on any
analysis, behind a measurement of that name, gets the dash and the cause, which names what
was typed (`vdb(n2) is that measurement's result`). Measured on a stock ngspice 45.2: each of
these reads the measurement behind it. Every other spelling (the five in a transient, a
blank inside, a function, a difference, `par('...')`) gets no figure from either simulator in
front of the measurement either, and its cell keeps the simulator's general words. The
form's sentence of issue 2136 still names only the rows typed with `v( )`: it says `reads
v(<name>)`, word for word.
Steps: look H-L4, step 1 (the row `tbare`).
The other ways: widen the form's sentence too (new words for the user to approve); or leave
the other spellings to the simulator (a wrong figure on a stock one).

### Confirm H14 (issue 2182; second repair pass, the last pass): the table is written beside itself and renamed

What it does now: the table's new text goes to `index.tsv.<the process's number>.part` in the
campaign's folder, is given the mode of the table it replaces and is renamed over
`index.tsv`. A write that fails on the way (a full disk) leaves the table whole and says
`ase: the campaign's table <file> could not be written, so it is as it was: <the system's
words>` (on a full disk: `... so it is as it was: error writing "file...": no space left on
device`); it names no cure. A read-only table still says the sentence of Confirm H4. Written
in place as before: a table that is a link, one whose folder takes no new file, and one that
is not the writer's own.
Steps: none in the user's form (no full disk can be made there); rows `H2182-F1`, `F2`, `M1`.
The other ways: write in place as before (a full disk then cuts the old table to nothing);
or say issue 2182's own sentence with a cure for a full disk (`free space on that disk,
then ...`: new words).

## Decisions that are the user's

Open H6, Open H7, Open H8, Open H9, Open H11 and Defect H10 above, each with what is built today and
the options. Confirm H12, H13 and H14 are choices of the second repair pass, built by the
driver's rulings, for the user to confirm. The words of Confirm H1 and Confirm H4 are mine and wait for the user's eye.
The card's options `say-both` and `own-name` were not chosen and are not built.

## Every door that reads the rule, with its row

Found by a grep of the readers of a run's measured values (`ase::meas_result`,
`ase::meas_read`, `ase::meas_results`, `ase::meas_shown`, `ase::meas_report`,
`ase::ui::meas_tab_rows`, `ase::ui::meas_results_list`) in `src/`:

| door | reader | what it shows for the row behind | row, run or card |
|---|---|---|---|
| the Measures tab of the main window | `ase::ui::meas_tab_rows` -> `ase::meas_shown` -> `ase::meas_results` | the dash with the cause (cut where the column ends, whole in the tip) | `H2179-R3`, `R6`; the user's form on both simulators |
| the Value column of the Measurements form | `ase::ui::meas_fill` -> `ase::ui::meas_results_list` -> `ase::meas_shown` | the same | `H2179-R3`, `G2`; the user's form |
| the run's report in the Simulation Log | `ase::meas_report` -> `ase::meas_results` | `top: - (behind the measurement ...)` | `H2179-R3` (its third leg); seen in the pictures of the user's form |
| the campaign's table on disk | `ase::campaign_index_row` -> `ase::meas_result` | `-` | `H2179-C1`, `C3`, `C5`; the kept `campaign_index.tsv` of both simulators |
| Campaign Results: the table, the Distribution, the Scatter, its `Export…` | they read that file | `-`; `This column holds no numbers.`; no point | `H2179-G1`; the user's form (`Export…` not pressed) |
| Export for Optimizer's results, asked through xschem (a pack with a Calculator row) | `ase::optexport_measure` -> `ase::meas_results`, with the nets of the pack's frozen bench | `failed` with the cause (second repair pass) | `H2179-K1` |
| Export for Optimizer's results, a pack of measurements alone (the pack's script reads the measurement file itself, with no xschem) | `measures_detail` in `src/optexport_measures.py`, by the manifest's `behind` | `failed` with the cause, exit code 1 (second repair pass) | `H2179-K2`; the pack's own script on both simulators (`pack_run.sh`) |

The grep finds no other caller of those procs in `src/`.

**What I searched before building** (the round's rule about questions the user kept): the
issue files that name `called like`, `meas_name_shadow` or `Re-run Point` for the marks `THE
RULING IS STILL THE USER'S` and `leave` .. `for me`: none; `tests/headless/owed.sh show` and
`list`, read only: no entry on the Measurements form, the campaign's table or issues 2136,
2135, 2056, 1985. And the older look cards (`/home/analog/opx_spike/rulings_1915/try_cards*.json`,
`/home/analog/gbs15/R11/reh/*.json`) for the sentences this item changes (`couldn't open`,
`permission denied`, `- - - -`, `1.161189`, `needs a value for Signal`, `did not report this
measurement`): no step of an older card is made untrue; the eleventh round's sentence, which
its look card quotes, is unchanged.

## The states beside the item, and what each did

| state | what was tried | what it did |
|---|---|---|
| no display | every suite's `--nogui` arm (rows N, R, C, J, P, W, S) | the readers and the table's file are right with no window; the display rows print `skip:` |
| the log-directory arm | the four suites and the family on `--logdir` | as on the display |
| no netlist in hand (a session that has not netlisted the bench) | row `H2179-N6` | the nets are read from the run's `<cell>.spice`; nothing is netlisted, no folder made |
| no netlist anywhere (the nets are not known) | rows `H2179-N6`, `R5` | the simulator's figure, as before |
| a table's file written before the round | rows `H2179-C3`, `H2181-P4` | read as it is, byte for byte; written anew by the next press that runs a point |
| the table's file made read-only WHILE a point runs | row `H2182-W1`; the user's form on both simulators | the sentence; the file as the press left it when the point started |
| the table's file made read-only while a campaign runs | row `H2182-W3` | the same sentence from `Run Campaign` |
| the table's folder read-only | row `H2182-S1` asks the sentence only | `make its folder writable`; not pressed through the product (before a point runs, issue 1985's check refuses it) |
| the cure of issue 2182 followed for a campaign (`Run Campaign` again) | row `H2182-W4` | ends well, both points' rows in the table |
| the cure followed, not run yet | rows `H2179-R6`, `C5`, `H2181-J2`, `J3`; the user's form (`a_cure_*`) | `not measured in this run`; `-` in the table for the points not run again |
| 1366x768 and 1920x1080 | the user's form at both (the user's build), a stock simulator at 1366x768 | the sentences whole in view, the buttons in view (the figures in the section above) |
| a second session window on the same run directory | NOT tried by hand | the item adds no state that spans windows: the two memos are keyed by a list's text and by a file's path, time and size; the suites that open a second window (`test_ase_campres_second_beside_first_2133`, `test_ase_campres_other_window_after_campaign_2088`) are in the family |
| a saved result in view | NOT tried | the nets are the session's netlist in hand, else the `<cell>.spice` of the folder in view (see Gaps) |
| a campaign under way in another session | NOT tried (older ground, not touched) | |
| a block one level down in the editor while the form is clicked | NOT tried | the click writes the note as showing a row does; before the first netlist the drawn sheet is asked only at the bench's top (issue 2136's rule, not touched) |
| a read-only sheet, a sheet of a read-only library, the autosave off | NOT tried | the item writes no sheet and saves none; the rehearsals left no autosave file and nothing changed in the tree |

## Gaps I know of

1. **The tip is one line 1142 pixels wide.** It is whole on a screen 1366 wide (seen); on a
   narrower screen the toolkit's balloon is pulled to the left edge and its end is cut. It
   stands over the row above the cell (the balloon's own placing, not touched).
2. **The cell is cut to `- (behind the` in the Measures tab at 1366x768** (the Value column
   is 121 pixels wide). The dash is in sight; the cause needs the tip, the form or the
   Simulation Log.
3. **The Export for Optimizer** kept the stock simulator's figure in the first cut; the
   second repair pass built the cure (Confirm H12). What is left there: a pack exported
   before the cure reads as it did; the menu entry `Export for Optimizer…` was not pressed
   in the user's form (the export was asked by its proc, and the pack's own script was run
   on both simulators).
4. **A saved result viewed in a session that has not netlisted the bench** was not tried.
5. **A stock simulator at 1920x1080** was not run in the user's form (1366x768 only); the
   user's own Windows X server was not seen.
6. **Rows red by absence.** `H2179-N1` to `N6`, `H2180-N1` and `H2182-S1` are red on the code
   before the round because the proc they ask is not there; the old faults are shown by the
   other rows. `H2180-F5` was green on the old code for the wrong reason.
7. **Timing is one run each** under a load near 10; the 0.9 s of `Re-run Point` on the worst
   list was not repeated.
8. **The same analysis, a net at the bench's top level**; the spellings are those measured
   in the second repair pass and narrowed in the last pass (`v( )` and the bare name; `vdb( )`,
   `vm( )`, `vp( )`, `vr( )`, `vi( )` on an AC analysis; each only as the whole of a signal
   field with no blank inside); the form's sentence keeps `v( )` alone.
9. **A measurement behind a row on another analysis** is followed as before (Open H8).
10. **`Netlist and Run` was the only run door driven** in the user's form for the plain run;
    the other run doors were not driven for this item.

## Findings

### F1 (MEDIUM, older, NOT cured): the Measures tab keeps an Expression's old figure

Defect H10 above: `d` = `2*v(m1)` keeps the figure of the last run after `m1` was given
another meaning and before the bench is run again, while `m1` itself reads `not measured in
this run`. The same on the code before the round. The campaign's table does not have it
(issue 2056). Proof: `logs/older_before.txt`, `logs/older_after.txt`.

### F2 (LOW, mine, for the join): `ase::meas_name_shadows` has a new body

The eleventh round's proc now asks `ase::meas_shadow_pair`. An item that edits the old body
meets a conflict and must keep this one; the answers are fenced by row `H2179-N5` and by
`test_ase_meas_name_like_net_2136`.

### F3 (LOW, mine): two suites of other items were turned

`test_ase_campaign_meas_meaning_2056` (rows `N1`, `N2`) pinned the reading issue 2181
repairs; `test_ase_campaign_rerun_running_dash_1985` (row `D8b`) matched the system's words
issue 2182 replaces. Each carries its reason in the suite.

### F4 (LOW, mine, not asked): the form's list has the cut-cell tip

One line in `ase::ui::measurements_dialog` (Confirm H5).

### F5 (LOW, older, met on the way): a field typed and not yet left keeps the old note

In the user's form, after `Expression` was typed for the row `e` the note still read `'e'
needs a value for Expression` until the field was left or a row clicked (`a_f2_1366`, the
first step). It is the eleventh round's rule (nothing is said at a key); with issue 2180
the next click or leave corrects it.

### F6 (LOW, older, not this item's): two rows of `test_ase_core` are red on the `--logdir` arm

`NT17` and `NT18` expect the list of sinks of a `--nolog` start (empty) and read `log` on
the arm that has a log directory. Red on the code before the round too
(`logs/test_ase_core.logdir.g11z.txt`); green on `--nogui` and on the display. Not touched.

### F7 (MEDIUM, older, met in the rehearsal): the cure leaves an Expression reading the net

Open H11 above: after the measurement is renamed (the cure both sentences name), an
Expression that used it through `v( )` reads the net's whole waveform: no figure, the
simulator's general words in its cell, and the vector's printout in the run's measurement
file. Not this item's making (the eleventh round's sentence names the same cure); this
item's cell sends the user there after every run.

### F8 (HIGH by the round's rule, older; CURED in the second repair pass): the Export for Optimizer

On a stock ngspice a pack's results carried the measurement's figure under the row behind it
(`ok`), because the pack knew no nets. Built by the driver's ruling (Confirm H12; the section
`Repair pass 2`, R4).

## What the driver must decide

1. F1: whether Defect H10 (older, a stale figure in the Measures tab) goes to the user as a
   card of this round or waits.
2. F2: the join of `ase::meas_name_shadows` when J, K or G touch it.
3. F3: that the two turned suites are right to turn (their owners' rows).
4. F4 / Confirm H5: keep or drop the one-line tip on the form's list.
5. F8: settled by the driver's ruling and built (Confirm H12). What the driver must decide
   after the second repair pass is in the section `Repair pass 2`.
6. F7 / Open H11: whether the cure's side effect on an Expression goes to the user with
   this round's cards (the cell of issue 2179 names that cure after every run).
7. F6: whether `test_ase_core` belongs on the `--logdir` arm at all (two rows that ask for
   `--nolog`), for every item of the round that runs it there.

## Lessons for `doc/claude/TEST_LESSONS.md` (not written there: several items change it)

- **A stand-in row on `analysis op` reaches no deck.** `ase::meas_emits` asks the adapter's
  verdict, and ngspice measures no operating point: every row was `refused` and a rule that
  asks "does this row reach the deck" answered no for all of them. The older campaign suites
  never ask it; a suite that does gives its rows a transient.
- **A memo keyed by a file's time and size is stale for a file written twice in one second
  with the same size** (a fixture that swaps one letter does exactly that). The product now
  remembers a file only once it is two seconds old; the row (`H2179-N6`) found it.
- **A row that fails on the old code with `invalid command name` fences the new proc, not the
  old fault.** Say which rows show the fault itself.
- **A probe's `typein` sets a field without leaving it:** a note written at a leave is not
  rewritten by it. Click into another field to see what a user sees.

## What was run

Every start through the launcher, behind the round's guard, niced, off screen
(`/home/analog/gbs15/R12/H/suite.sh`, `chain.sh`, `probe.sh`, `reh/typed.sh`); one process
tree of mine at a time. No C file changed: nothing was built. The full regression was not
run (the round's rule). Verdict lines: `/home/analog/gbs15/R12/H/logs/chain_fam_<arm>.txt`;
each suite's own output `logs/<suite>.<arm>.g12h.txt`.

**The four new suites on the code before the round** (`/home/analog/g11z`; they must be red):

| suite | `--nogui` | the display |
|---|---|---|
| `test_ase_meas_behind_net_dash_2179` | 13 FAILED (4 passed), 1 skip | 15 FAILED (4 passed) |
| `test_ase_meas_note_anew_2180` | 1 FAILED (0 passed), 1 skip | 4 FAILED (2 passed) |
| `test_ase_rerun_front_row_keeps_2181` | 8 FAILED (1 passed) | 8 FAILED (1 passed) |
| `test_ase_campaign_table_unwritable_2182` | 3 FAILED (3 passed) | 3 FAILED (3 passed) |

**The family and the fences on my copy, three arms** (checks as the launcher printed them;
a `skip:` names a row that did not run):

| suite | `--nogui` | the display | `--logdir` |
|---|---|---|---|
| `test_ase_meas_behind_net_dash_2179` | PASS 17, 1 skip | PASS 19 | PASS 19 |
| `test_ase_meas_note_anew_2180` | PASS 1, 1 skip | PASS 6 | PASS 6 |
| `test_ase_rerun_front_row_keeps_2181` | PASS 9 | PASS 9 | PASS 9 |
| `test_ase_campaign_table_unwritable_2182` | PASS 6 | PASS 6 | PASS 6 |
| `test_ase_campaign_meas_meaning_2056` | PASS 28, 2 skip | PASS 32 | PASS 32 |
| `test_ase_campaign_rerun_running_dash_1985` | PASS 13, 1 skip | PASS 31 | PASS 31 |
| `test_ase_meas_name_like_net_2136` | PASS 14, 2 skip | PASS 24 | PASS 24 |
| `test_ase_campres_dash_count_2135` | PASS 10, 1 skip | PASS 17 | PASS 17 |
| `test_ase_campres_picks_apart_2134` | PASS 13, 1 skip | PASS 20 | PASS 20 |
| `test_ase_campres_second_beside_first_2133` | PASS 4, 1 skip | PASS 12 | PASS 12 |
| `test_ase_campres_other_window_after_campaign_2088` | PASS 2, 1 skip | PASS 14 | PASS 14 |
| `test_ase_campres_above_form_after_point_2087` | PASS 2, 1 skip | PASS 12 | PASS 12 |
| `test_ase_meas_1443` | PASS 117 | PASS 117 | PASS 117 |
| `test_ase_meas_in_measures_1768` | PASS 122 | PASS 189 | PASS 189 |
| `test_ase_outputs_tabs` | PASS 45 | PASS 79 | PASS 79 |
| `test_ase_dialogs` | PASS 38, 1 skip | PASS 408 | PASS 408 |
| `test_ase_form_buttons_in_view_1925` | PASS 0, 1 skip | PASS 28 | PASS 28 |
| `test_ase_optexport` | PASS 70 | PASS 70 | PASS 70 |
| `test_ase_probe_deck_1724` | PASS 230 | PASS 230 | PASS 230 |
| `test_ase_recreate_names_the_bench_2089` | PASS 2, 1 skip | PASS 9 | PASS 9 |
| `test_ase_rerun_point_bench_words_2018` | PASS 2, 1 skip | PASS 15 | PASS 15 |
| `test_ase_rerun_point_empty_folder_2016` | PASS 8, 1 skip | PASS 12 | PASS 12 |
| `test_ase_rerun_point_keeps_rows_2017` | PASS 7, 1 skip | PASS 9 | PASS 9 |
| `test_ase_run_campaign_checks_1932` | PASS 5, 1 skip | PASS 25 | PASS 25 |
| `test_ase_saved_results_1705` | PASS 79 | PASS 92 | PASS 92 |
| `test_ase_way_home_three_doors_1983` | PASS 2, 1 skip | PASS 20 | PASS 20 |
| `test_ase_campaign_1462` | PASS 177 | PASS 177 | PASS 177 |
| `test_ase_campaign_axis_any_name_2055` | PASS 10, 1 skip | PASS 12 | PASS 12 |
| `test_ase_campaign_gui_1464` | PASS 78 | PASS 164 | PASS 164 |
| `test_ase_campaign_nostart_ase_once_2058` | PASS 6 | PASS 6 | PASS 6 |
| `test_ase_campaign_point_folder_sentence_2057` | PASS 8, 1 skip | PASS 10 | PASS 10 |
| `test_ase_campaign_relative_include_1929` | PASS 34, 1 skip | PASS 38 | PASS 38 |
| `test_ase_campaign_stop_and_front_1946` | PASS 18, 1 skip | PASS 38 | PASS 38 |
| `test_ase_campaign_stop_entries_1965` | PASS 9, 1 skip | PASS 30 | PASS 30 |
| `test_ase_campaign_supply_line_1967` | PASS 6, 1 skip | PASS 11 | PASS 11 |
| `test_ase_campaign_while_running_1939` | PASS 13, 1 skip | PASS 22 | PASS 22 |
| `test_ase_simchoice_1395` | PASS 31 | PASS 31 | PASS 31 |
| `test_ase_core` | PASS 697 | PASS 697 | FAIL 2 FAILED (695 passed) |
| `test_issue_stamp` | PASS 102 | PASS 102 | PASS 102 |
| `test_home_isolation` | PASS 123 | PASS 123 | PASS 123 |
| `test_startup_quiz` | PASS 643 | PASS 728 | PASS 728 |
| `test_registered_banner_1626` | PASS 10 | PASS 10 | PASS 10 |
| `test_no_untitled_litter` | PASS 21, 1 skip | PASS 21, 1 skip | PASS 21, 1 skip |

PASS per arm: `--nogui` 43 of 43 suites, the display 43 of 43, `--logdir` 42 of 43.

- **The one red: `test_ase_core` on `--logdir`, rows `NT17` and `NT18`.** They expect an
  empty list of sinks "(empty, --nolog)" and the arm has a log (`log`). THE SAME TWO ROWS ARE
  RED ON THE CODE BEFORE THE ROUND on that arm (`logs/test_ase_core.logdir.g11z.txt`: `2 FAILED
  (695 passed)`): not this item's. Finding F6.
- **`test_startup_quiz` was red once on `--nogui`** (row `A9`: two explanations of mine over
  the budget of 420 characters, 487 and 442). Both shortened; run again: `ALL PASS (643
  checks)`; the display and `--logdir` runs came after the repair.
- **Skips.** `--nogui`: 28 `skip:` lines, every one a row that needs a display (of mine:
  `H2179-G1`, `H2179-G2`, `H2180-F1` to `F5`). The display and `--logdir`: one each, row `G1` of
  `test_no_untitled_litter` (it is about the cases of a regression run, which this was not).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. The driver's list
  check (`/home/analog/gbs15/R11/check_lists.tcl`): both lists one command each, ending at
  `test_no_untitled_litter`, no entry twice; the quiz bank complete, no id twice.
- **The user's form:** eleven runs (`b_stock_1366`, `b_fork_1366`, `a_stock_1366`,
  `a_fork_1366`, `a_fork_1920`, `b_f2_1366`, `a_f2_1366`, `a_f2_1920`, `a_cure_stock_1366`,
  `a_cure_fork_1366`, `a_tip_1366`), each ended with exit 0 and no error of the probe; the
  section above.
- **Probes:** `p_time.tcl` and `p_older.tcl`, each on the code before and on my copy
  (`logs/time_*.txt`, `logs/older_*.txt`), and `p_deck.tcl` and `p_pack.tcl` on my copy
  (`logs/deck_nets.txt`, `logs/pack_after.txt`), rc 0 each.
- After the papers' last change: `test_issue_stamp` once more on the three arms, `ALL PASS
  (102 checks)` each.
- **After the second hold** (02:02 to 02:06; `logs/chain_last_<arm>.txt`): the table suite
  with its added row `H2182-W4` (the table above holds its last counts; on the code before
  the round `3 FAILED (3 passed)` on both arms: `W4` is a control there), then the four
  suites of the item, the two turned suites, `test_ase_meas_name_like_net_2136`,
  `test_registered_banner_1626` and `test_issue_stamp` once more: 9 of 9 PASS on each of the
  three arms. No file of the product changed after the family ran (`src/ase.tcl` last at
  23:41, `src/ase_window.tcl` at 00:12, before it; the quiz bank at 00:24, its suite run
  after).

## Files changed (`git status --short`, nothing committed)

```
 M src/ase.tcl
 M src/ase_window.tcl
 M src/optexport_measures.py
 M src/startup_quiz_bank.tcl
 M tests/headless/test_ase_campaign_meas_meaning_2056.tcl
 M tests/headless/test_ase_campaign_rerun_running_dash_1985.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2179-the-row-behind-a-measurement-called-like-its-net-shows-no-figure-on-any-simulator.md
?? doc/claude/issues/2180-the-note-under-the-measurements-form-is-written-anew-at-every-click-of-a-row-and-when-a-field-is-left.md
?? doc/claude/issues/2181-at-re-run-point-a-row-in-front-of-the-changed-measurement-keeps-its-figure.md
?? doc/claude/issues/2182-a-campaigns-table-that-cannot-be-written-says-one-sentence-with-its-cure.md
?? doc/claude/left_1915_batch/receipts/R12-H-fix.md
?? tests/headless/meas_file_fixture_2179.tcl
?? tests/headless/test_ase_campaign_table_unwritable_2182.tcl
?? tests/headless/test_ase_meas_behind_net_dash_2179.tcl
?? tests/headless/test_ase_meas_behind_net_deck_2179.tcl
?? tests/headless/test_ase_meas_note_anew_2180.tcl
?? tests/headless/test_ase_rerun_front_row_keeps_2181.tcl
```

`git diff --stat`: `src/ase.tcl`, `src/ase_window.tcl`, `src/optexport_measures.py` (second
repair pass), `src/startup_quiz_bank.tcl`, the two turned suites and
`tests/run_regression.tcl`; the untracked files are the four issue files, this receipt, the
fixture and the five suites (the fifth from the second repair pass). No file is left by a run (the launcher's
scratch is ignored and emptied; no `untitled~.sch`, no autosave file). Nothing was written
outside `/home/analog/g12h` and `/home/analog/gbs15/R12/H/`: `/home/analog/g11z` shows no
status line and no file newer than my brief (its binary and its Tcl ran my suite files and
probes; the workarea of every rehearsal was inside the throwaway HOME, which each run
removed at its end).

## Time and load

- Start: 22:18:34 on 10 December 2026 (`date`).
- **The hold:** the file `HOLD` stood from 22:19:07 (its own time) until 23:39 (the
  coordinator's message: about 79 minutes at the guard, outside the limit). In it I read the
  brief and the eleventh round's papers and wrote the code, the suites, the probes and the
  drafts of the papers; nothing of the product ran. The guard's own lines: `waited 3000 s`
  for my first start (queued at 22:50), and twice `waited 60 s` later (the load).
- From 23:39: the suites to green and to red on the old code by 23:43; the eleven runs in
  the user's form from 23:43 to 00:47 (between them the family); the family and the fences
  on three arms from 00:18 to 00:41; the last runs from 02:02 to 02:06.
- The load at my readings: 13.8 at 23:32, 10.0 at 23:39, 8.1 at 00:24, 6.8 at 00:46 (`uptime`).
  One process tree of mine at a time, at `nice -n 15 ionice -c 3`; one simulation at a time,
  `num_threads=2` from the copied settings.
- **The second hold:** the file `HOLD` stood again from 00:52:18 (the coordinator: about 85
  minutes, outside the limit). One probe of mine (`p_pack.tcl`, finding F8) had just been
  queued and slept at the guard through it; I read the receipt against the logs and wrote
  meanwhile, and started nothing. It was lifted at 02:01 (about 69 minutes); the
  guard's line for that probe: `waited 4200 s`.
- Working minutes inside the limit of 130, by `date`: 22:18 to 22:19, 23:39 to 00:52 and
  02:01 to the end: about 80. Outside it: the two holds (about 79 and about 69 minutes).
- The end: 02:06:50 on 11 December 2026 (`date`).

## About my own runs

- Every start of a suite, a probe, a simulation or an xschem went through
  `sh /home/analog/gbs15/R12/ok_to_run.sh && nice -n 15 ionice -c 3 ...` (inside `suite.sh`,
  `probe.sh` and `reh/typed.sh`), off screen (`env -u DISPLAY AUDIT_DISPLAY=private`), with a
  `timeout`. Readers of files ran without it: `tclsh` over `info complete`,
  `tests/headless/issue_stamp.tcl` and the driver's `check_lists.tcl`; `python3` over the
  kept result files and the verdict lines.
- No `kill`, `pkill`, `killall`; no parent looked up. ONE background task of mine was ended
  early with TaskStop by its id (a queued start that was only sleeping in the guard under
  the hold, to change the order of the queue).
- No sub-agent. No full regression. Nothing committed, stashed or reset. The environment was
  not printed.
- Three raw files of the plain runs (about 65 MB each) were kept in my folder for the second
  reading and removed after it; my folder holds 3 MB.
- The queues of several runs (`queue1.sh` to `queue4.sh`) ran their steps one after the
  other in one background task each; I started no run while one was under way (after the
  second hold I waited for the probe that had slept at the guard to end before the next).

## Repair pass 2

The second reader's four HIGH findings and the driver's rulings R1 to R10
(`/home/analog/gbs15/R12/rulings12_H1.md`; the reading `/home/analog/gbs15/driver/verify12_H1.md`).
Started at 02:48:55 on 11 December 2026 by `date`. Everything above this section is brought
to the state after this pass where it speaks of what is built (the Join, the cards, the table
of doors, the gaps, finding F8, the files); the sections of the first cut's runs and times
stand as they were.

**Read `## Last pass` (the end of this file) with this section.** The rule of R2 below was
NARROWED there by the driver's ruling: the cell judges a spelling only where it is the whole of
a signal field with no blank inside, and the `vdb( )` family only on a row whose analysis is
AC. Where this section says `shown now` for the family in a transient, for a function, a
difference or a blank inside, the cell reads the general words again. The part file of R10 is
named `index.tsv.<the process's number>.part` there and carries the table's mode.

### What changed, by ruling

| ruling | what is built | where |
|---|---|---|
| R1 (a right figure became `-` behind a measurement measured on a spectrum) | a pair is judged only inside ONE group of the deck: `ase::meas_deck_group` answers `producer`, `own` or `{on <name>}` for a row; the deck's writer sorts its rows by that very proc, and `ase::meas_shadow_pair` asks it. A plot-making row is in no group. Inside a group the stored order is the deck's order, which the two finders kept. The form's sentence keeps its words and names the rows by the same rule | `ase::meas_deck_group`, `ase::backend::ngspice::meas_block`, `ase::meas_shadow_pair` |
| R2 (the other spellings) | measured FIRST (the table below); then `ase::meas_row_reads_v` looks for `v( )`, `vdb( )`, `vm( )`, `vp( )`, `vr( )`, `vi( )` and for the bare name where it is the whole of a signal field, and answers what was typed; the cause names it (`vdb(n2) is that measurement's result`). The form's sentence asks with `v` alone and is not widened. An Expression and a row on another analysis are left | `ase::meas_row_reads_v`, `ase::meas_shadow_pair`, `ase::meas_name_shadowed`, `ase::meas_name_shadowed_line`, `ase::meas_shadow_candidates`, `ase::meas_results` |
| R3 (no Run Directory in the state) | the nets come from the netlist in hand, else from `<cell>.spice` in the directory the measurement file is read from, whether or not the state names a run directory; that directory is asked without making it (`ase::rundir` makes the folder it is asked about) | `ase::meas_result_nets`, `ase::meas_result_dir` |
| R4 (the optimizer pack, option b) | at export the bench's nets go into the pack's frozen bench (`meas_nets`) and the cause of every such row into the manifest (`behind`); the pack's script reports the row as failed with the cause. BOTH were needed: a pack of measurements alone is read by the Python script itself, with no xschem (seen red after the first half: exit 0 and the average under `top`) | `ase::optexport`, `ase::optexport_manifest`, `measures_detail` in `src/optexport_measures.py`, `ase::meas_result_nets` |
| R5 (a net is a name in a node position) | for this rule only, `ase::netlist_node_names` reads the node positions of the top-level cards by the card's letter, and the globals. What it leaves out is said in its head and in issue 2179's Limits. The other askers of `ase::output_known_nodes` are named in the Join and not changed | `ase::netlist_node_names`, `ase::meas_result_nets` |
| R6 (the netlist file read once per asking) | `ase::meas_shown` opens one asking (`ase::meas_nets_asking`); inside it the file is read once whatever its age; between askings a file younger than two seconds is not trusted, as before. A few files are remembered | `ase::meas_shown`, `ase::meas_shown_rows`, `ase::meas_nets_asking`, `ase::meas_result_nets` |
| R7 (the note written once at a click) | NOT BUILT, as the ruling allows. One `after idle` does not make it one write at a human's click: the field's leave comes with the button's press and the click with its release, and the event loop is idle between the two. A cure would have to tell the leave that a click on the list is on its way (more than a few lines, on a road where nothing is seen of the second write) | - |
| R8 (rows) | rows that start both simulators (`H2179-X1`, `X2`; a `skip:` line names a simulator that is not there); rows with a state that names no run directory (`Z1`, `Z2`); the tip read from the balloon on screen (`H2179-G3`); only the fields of the row's Kind are read (`S2`: a Maximum with a stray `when`, a Resample with a stray `target`) | `tests/headless/test_ase_meas_behind_net_deck_2179.tcl`, `test_ase_meas_behind_net_dash_2179.tcl` |
| R9 (cards) | look H-L1 step 4 is typed (Kind `Temperature`, values `27 50`); look H-L4 begins as the user's states are; every look card rehearsed again as typed at 1366x768 (below) | the section `Cards` |
| R10 (the table's write) | the text goes to `index.tsv.part` and is renamed over the table; a failing write leaves the old table whole and says so in one sentence. Staged with `/dev/full` (rows `H2182-F1`, `F2`) | `ase::campaign_index_write`, `ase::campaign_index_write_why` |

### The table of R2 (measured before the rule was built)

One list on the RC bench (`V1 a 0 dc 0 ac 1 pulse ...`, `R1 a n 1k`, `C1 n 0 1n`, `R2 n n2 2k`,
`C2 n2 0 1n`, `R3 n vx 1k`, `Vx vx 0 0`): every spelling once IN FRONT of the measurement and
once BEHIND it; `n` = Average of `v(n)` (transient), `n2` = Minimum of `vm(n2)` (AC), `vx` =
Average of `v(vx)`; every row a Maximum. The deck is ASE-L's own lines
(`ase::backend::ngspice::meas_block`) in a `.control` block; each simulator ran it once
(`/home/analog/gbs15/R12/H/p2_spell.tcl`; logs `logs/p2_before.txt`, `logs/p2_after.txt`; the
files `p2/before/L/`, `p2/after/L/`). The measurements themselves: `n` 0.2074292,
`n2` 0.0001265393 (stock; 0.207429 and 0.000126539 on the user's build).

| spelling in the row | in FRONT of the measurement: stock files / the user's build files | BEHIND it: stock files | BEHIND it: the user's build files | shown before this pass (stock / build) | shown now (stock / build) |
|---|---|---|---|---|---|
| `v(n)` (transient) | 0.4807771 / 0.480777 | 0.2074292 | NOTHING | the cause / the cause | the cause / the cause |
| `n` (transient) | 0.4807771 / 0.480777 | 0.2074292 | NOTHING | 2.074292e-01 / general words | the cause / the cause |
| `V(N)` (transient) | 0.4807771 / 0.480777 | 0.2074292 | NOTHING | the cause / the cause | the cause / the cause |
| `v( n )` (transient) | NOTHING / NOTHING | NOTHING | NOTHING | the cause / the cause | the cause / the cause |
| `vm(n)` (transient) | NOTHING / NOTHING | NOTHING | NOTHING | general words / general words | the cause / the cause |
| `vr(n)` (transient) | NOTHING / NOTHING | NOTHING | NOTHING | general words / general words | the cause / the cause |
| `vi(n)` (transient) | NOTHING / NOTHING | NOTHING | NOTHING | general words / general words | the cause / the cause |
| `vdb(n)` (transient) | NOTHING / NOTHING | NOTHING | NOTHING | general words / general words | the cause / the cause |
| `vp(n)` (transient) | NOTHING / NOTHING | NOTHING | NOTHING | general words / general words | the cause / the cause |
| `abs(v(n))` (transient) | NOTHING / NOTHING | NOTHING | NOTHING | the cause / the cause | the cause / the cause |
| `abs(n)` (transient) | NOTHING / NOTHING | NOTHING | NOTHING | general words / general words | general words / general words |
| `v(n)-v(a)` (transient) | NOTHING / NOTHING | NOTHING | NOTHING | the cause / the cause | the cause / the cause |
| `v(n,a)` (transient) | NOTHING / NOTHING | NOTHING | NOTHING | general words / general words | general words / general words |
| `v(n2)` (transient) | 0.419729 / 0.419729 | 0.419729 | 0.419729 | 4.197290e-01 / 4.19729e-01 | 4.197290e-01 / 4.19729e-01 |
| `v(n2)` (AC) | 0.4998421 / 0.499842 | 0.0001265393 | NOTHING | the cause / the cause | the cause / the cause |
| `vdb(n2)` (AC) | -6.0218 / -6.0218 | 0.0001265393 | NOTHING | 1.265393e-04 / general words | the cause / the cause |
| `vm(n2)` (AC) | 0.4999309 / 0.499931 | 0.0001265393 | NOTHING | 1.265393e-04 / general words | the cause / the cause |
| `vp(n2)` (AC) | -1.079915 / -1.07991 | 0.0001265393 | NOTHING | 1.265393e-04 / general words | the cause / the cause |
| `vr(n2)` (AC) | 0.4998421 / 0.499842 | 0.0001265393 | NOTHING | 1.265393e-04 / general words | the cause / the cause |
| `vi(n2)` (AC) | -6.036459e-6 / -6.03646e-6 | 0.0001265393 | NOTHING | 1.265393e-04 / general words | the cause / the cause |
| `db(v(n2))` (AC) | NOTHING / NOTHING | NOTHING | NOTHING | the cause / the cause | the cause / the cause |
| `n2` (AC) | 0.4998421 / 0.499842 | 0.0001265393 | NOTHING | 1.265393e-04 / general words | the cause / the cause |
| `db(n2)` (AC) | NOTHING / NOTHING | NOTHING | NOTHING | general words / general words | general words / general words |
| `mag(v(n2))` (AC) | NOTHING / NOTHING | NOTHING | NOTHING | the cause / the cause | the cause / the cause |
| `ph(v(n2))` (AC) | NOTHING / NOTHING | NOTHING | NOTHING | the cause / the cause | the cause / the cause |
| `real(v(n2))` (AC) | NOTHING / NOTHING | NOTHING | NOTHING | the cause / the cause | the cause / the cause |
| `imag(v(n2))` (AC) | NOTHING / NOTHING | NOTHING | NOTHING | the cause / the cause | the cause / the cause |
| `mag(n2)` (AC) | NOTHING / NOTHING | NOTHING | NOTHING | general words / general words | general words / general words |
| `i(vx)` behind `vx` (transient) | 0.0004807771 / 0.000480777 | 0.0004807771 | 0.000480777 | 4.807771e-04 / 4.80777e-04 | 4.807771e-04 / 4.80777e-04 |

What the raw files give for the nets (a reading with none of ASE-L's code, the second
reader's `rawread.py` and a few lines of Python, on both simulators' files): the maximum of
`v(n)` 4.8077709e-01, of `v(n2)` in the transient 4.1972899e-01, of `i(vx)` 4.8077709e-04; in
the AC over `v(n2)`: `vdb` -6.0217999e+00, `vm` 4.9993093e-01, `vp` -1.0799147e+00 degrees,
`vr` 4.9984213e-01, `vi` -6.0364589e-06, and the minimum of `vm` 1.2653934e-04. They are the
figures both simulators file IN FRONT of the measurement, digit for digit as far as each
prints.

Read off the table: on a stock ngspice the measurement's figure comes back for `v( )`, the
bare name and `V( )` in the transient, and for `v( )`, `vdb( )`, `vm( )`, `vp( )`, `vr( )`,
`vi( )` and the bare name in the AC; the user's build files nothing for each of them. A name
inside another function, a difference, `v(n,a)`, `v( n )` with blanks and the `vdb` family in
a transient give NO figure on either simulator, in front or behind. `i(vx)` behind a
measurement `vx` reads the source's current on both. What I built from it:

- the six `v` spellings and the bare name (the whole of a signal field) are judged;
- a text that HOLDS one of the six inside something else (`db(v(n2))`, `v(n)-v(a)`) keeps the
  cause it had since the first cut (no figure on either simulator, before and after);
- a bare name inside a function, `v(n,a)` and `i( )` are not looked for;
- NOT asked for and said here: `vm(n)`, `vr(n)`, `vi(n)`, `vdb(n)`, `vp(n)` in a TRANSIENT
  now read the cause where they read `the simulator did not report this measurement` (no
  figure before, none now; the cure the cause names brings no figure there). The rule is by
  spelling, not by analysis.

### The rows, and how each was seen red

Every row was run on my copy as it stood (the first cut) BEFORE the code was changed.

| rows | red on the first cut | log |
|---|---|---|
| `H2179-D1` to `D5` (the deck's groups; the campaign's table on disk) | `D2`: `{{} {} n n} {top pre2}`; `D3`: `top` named behind `n`; `D4`: `lin` and `q` named; `D5`: `- -` in both rows of the table where the figures belong; `D1`: no proc | `logs/red2_deck_nogui_before.txt` |
| `H2179-S1` to `S3` (the spellings; the stray keys; the words) | the bare name and the five `v` spellings answered `{}`; a stray `when` and a Resample's stray `target` were judged; no spelling in the cause | the same |
| `H2179-S4` (the form's sentence names only `v( )`) | green before and after (a control: the sentence is not widened) | the same |
| `H2179-W1`, `W2` (node positions) | the nets held `0 1 10n 12u 1k ... ac dc nch npn pulse sin`; rows behind measurements called `dc`, `nch`, `sin` lost their figure | the same |
| `H2179-Z1`, `Z2` (no run directory) | `top` read `ok 2.074292e-01` with the netlist file beside the measurement file | the same |
| `H2179-T1` (read once) | the file was opened 6 times in one asking | the same |
| `H2179-K1` (the pack's reader through xschem) | `top` was `ok`; the frozen bench held no nets | the same |
| `H2179-K2` (the pack's own script) | written AFTER the code, so not seen red as a row. The fault it fences was seen red with the pack's own script on a stock ngspice after the first half of R4 was in: exit code 0 and `"top": 0.4173938` | `logs/pack_run_red_before_manifest.txt` |
| `H2179-X1`, `X2` (both simulators) | stock: the measurement's figure under seven rows (the bare names, `vdb`, `vm`, `vp`, `vr`, `vi`); `top` behind the measurement on the spectrum, and on the resampled plot, `failed` with the cause; the user's build: the general words under those seven rows, and the same wrong `failed` under `top` | the same; SEE `About my own runs` for the first of the two red runs |
| `H2182-F1`, `F2` (a write that fails after the open) | `F1`: the write went in place and ended well with a file left beside the table (the old code never wrote beside it); `F2`: the system's bare words | `logs/red2_table_nogui_before.txt` |
| `H2179-G3` (the tip on screen) | red for the ROW's own fault (it moved no pointer, and the toolkit puts a balloon up only under the pointer); with the pointer moved it is green on the first cut's code and now: a row that adds sight, not one that fences a repair | `logs/red2_dash_gui_before.txt` |

### What was run on which simulator

Stock is `/usr/bin/ngspice` (45.2); the user's build is `/home/analog/gbs15/R9/simbin/ngspice`
(ngspice-54). One simulation at a time, `set num_threads=2`.

- The spellings probe: one deck of 61 rows on each simulator, before the rule and after it.
- Suite `test_ase_meas_behind_net_deck_2179`: eight small RC decks per run (four lists on each
  simulator), every figure a row shows held against a reading of the ASCII raw file made in
  the suite (`v_raw`): the maximum of `v(n)`, of the magnitude of `v(n2)`, and that in dB.
- The pack of Export for Optimizer: its deck once on each simulator, then its own
  `measures.py` over each: before the manifest carried the cause (stock: exit 0, `"top":
  0.4173938`; the user's build: failed with the general words, exit 1) and after (both:
  `"top": {"status": "failed", "msg": "- (behind the measurement 'n', v(n) is that
  measurement's result, not the net n: to read the net here, give 'n' another name)"}`,
  exit 1; `pre` 0.9933024, `n` 0.4173938, `e` 0.8347876 on stock). `logs/pack_run_final.txt`.
- The user's form at 1366x768 in a throwaway HOME, as typed (the second reader's probes on my
  copy, `/home/analog/gbs15/R12/H/reh2/`; every run ended with exit 0, no probe error but the
  one named, nothing new in the tree's `sky130A`):
  - `b_stock_u1` (stock; NO Run Directory; five rows with `tbare` = Maximum of the bare
    `vbg`): after `Netlist and Run` (`Status: Ready` on green) `top` and `tbare` read the
    cause in the Measures tab and in the form's Value column; the simulator filed
    `top = 1.161189e+00` and `tbare = 1.161189e+00`, the average. A wire drawn, not saved
    (the netlist `stale why unsaved`): the cause STAYS in both (the second reader saw
    `1.161189e+00` there on the first cut). `u`: the same. The raw-file reading of this
    bench is the first cut's (maximum 1.341345e+00, average 1.161189e+00).
  - `b_stock_u2` (a second start on the same folder, the rows typed again, nothing run, no
    netlist in hand: `cold`): the cause under `top` and `tbare`, the last run's figures
    under `pre`, `vbg`, `e`.
  - `b_stock_u3n` (stock; NO Run Directory; the campaign typed): the plain run as above; the
    campaign DOES NOT RUN without a run directory (its form says so and `Run Campaign` is
    grey); the probe then asked a window that was not there (its one error). So the look
    with no Run Directory ends before the campaign (look H-L4), and looks H-L1 and H-L3 set
    one first.
  - `b_stock_u3` and `b_fork_u3` (the HIGH card as typed, with Setup > `Run Directory…`; Kind
    `Temperature`, values `27 50`): the table reads `1.341345e+00 1.161189e+00 -
    2.322378e+00` / `1.306725e+00 1.151582e+00 - 2.303164e+00` on stock and `1.34623e+00
    1.16865e+00 - 2.337292e+00` / `1.30774e+00 1.15617e+00 - 2.312348e+00` on the user's
    build; Distribution of `top`: `This column holds no numbers.`; the Kind of `vbg` changed
    and `Re-run Point` on row 1: row 2 reads `1.306725e+00 - - -` (`1.30774e+00 - - -`), the
    figure under `pre` stays; `Re-run Point` on row 2: the line is the table's own again;
    the table made read-only while a point runs: `Status: Error` on red with issue 2182's
    sentence, row 1 `-` in every cell; the cure followed: `Status: Ready`.
  - `b2_h2` (the note's card, issue 2180, the first cut's probe): as in the first cut, the
    form's lower edge at 583 of 768.
- The time probe (`p_time2.tcl`, the second reader's on my copy; one run under a load near
  12): 75 plain rows: `ase::meas_results` 10.5 ms, `ase::meas_shown` 102.5 ms, the netlist
  never parsed. 75 rows of which 74 stand behind the measurement: with the netlist in hand
  26.9 ms and 202.1 ms; with no netlist in hand and a netlist file of 851159 bytes written
  that second: `ase::meas_results` once 292.8 ms, `ase::meas_shown` once 474.5 ms, the file
  parsed ONCE in each (the first cut: 7 times, 1833 ms by the second reader's run); the same
  file 100 s old: 248.9 ms the first time, then 30.0 ms, `ase::meas_shown` 150.5 ms, parsed
  0 times.

### The suites after this pass (the last runs, on the code as it is handed back)

Each suite alone through `tests/headless/run_suites.sh` on its arm, off screen (a private
display), one after the other behind the guard (the last three of the `--logdir` arm ran
beside another queue of mine: `About my own runs in this pass`); the figure is the suite's
count of checks.
The five own suites, the two turned ones, the family and the fences:

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_ase_meas_behind_net_deck_2179` | PASS 20 | PASS 20 | PASS 20 |
| `test_ase_meas_behind_net_dash_2179` | PASS 17 (+1 skip) | PASS 20 | PASS 20 |
| `test_ase_meas_note_anew_2180` | PASS 1 (+1 skip) | PASS 6 | PASS 6 |
| `test_ase_rerun_front_row_keeps_2181` | PASS 9 | PASS 9 | PASS 9 |
| `test_ase_campaign_table_unwritable_2182` | PASS 8 | PASS 8 | PASS 8 |
| `test_ase_campaign_meas_meaning_2056` | PASS 28 (+2 skip) | PASS 32 | PASS 32 |
| `test_ase_campaign_rerun_running_dash_1985` | PASS 13 (+1 skip) | PASS 31 | PASS 31 |
| `test_ase_meas_name_like_net_2136` | PASS 14 (+2 skip) | PASS 24 | PASS 24 |
| `test_ase_campres_dash_count_2135` | PASS 10 (+1 skip) | PASS 17 | PASS 17 |
| `test_ase_campres_picks_apart_2134` | PASS 13 (+1 skip) | PASS 20 | PASS 20 |
| `test_ase_campres_second_beside_first_2133` | PASS 4 (+1 skip) | PASS 12 | PASS 12 |
| `test_ase_campres_other_window_after_campaign_2088` | PASS 2 (+1 skip) | PASS 14 | PASS 14 |
| `test_ase_campres_above_form_after_point_2087` | PASS 2 (+1 skip) | PASS 12 | PASS 12 |
| `test_ase_meas_1443` | PASS 117 | PASS 117 | PASS 117 |
| `test_ase_meas_in_measures_1768` | PASS 122 | PASS 189 | PASS 189 |
| `test_ase_outputs_tabs` | PASS 45 | PASS 79 | PASS 79 |
| `test_ase_dialogs` | PASS 38 (+1 skip) | PASS 408 | PASS 408 |
| `test_ase_form_buttons_in_view_1925` | PASS 0 (+1 skip) | PASS 28 | PASS 28 |
| `test_ase_optexport` | PASS 70 | PASS 70 | PASS 70 |
| `test_ase_probe_deck_1724` | PASS 230 | PASS 230 | PASS 230 |
| `test_ase_recreate_names_the_bench_2089` | PASS 2 (+1 skip) | PASS 9 | PASS 9 |
| `test_ase_rerun_point_bench_words_2018` | PASS 2 (+1 skip) | PASS 15 | PASS 15 |
| `test_ase_rerun_point_empty_folder_2016` | PASS 8 (+1 skip) | PASS 12 | PASS 12 |
| `test_ase_rerun_point_keeps_rows_2017` | PASS 7 (+1 skip) | PASS 9 | PASS 9 |
| `test_ase_run_campaign_checks_1932` | PASS 5 (+1 skip) | PASS 25 | PASS 25 |
| `test_ase_saved_results_1705` | PASS 79 | PASS 92 | PASS 92 |
| `test_ase_way_home_three_doors_1983` | PASS 2 (+1 skip) | PASS 20 | PASS 20 |
| `test_ase_campaign_1462` | PASS 177 | PASS 177 | PASS 177 |
| `test_ase_campaign_axis_any_name_2055` | PASS 10 (+1 skip) | PASS 12 | PASS 12 |
| `test_ase_campaign_gui_1464` | PASS 78 | PASS 164 | PASS 164 |
| `test_ase_campaign_nostart_ase_once_2058` | PASS 6 | PASS 6 | PASS 6 |
| `test_ase_campaign_point_folder_sentence_2057` | PASS 8 (+1 skip) | PASS 10 | PASS 10 |
| `test_ase_campaign_relative_include_1929` | PASS 34 (+1 skip) | PASS 38 | PASS 38 |
| `test_ase_campaign_stop_and_front_1946` | PASS 18 (+1 skip) | PASS 38 | PASS 38 |
| `test_ase_campaign_stop_entries_1965` | PASS 9 (+1 skip) | PASS 30 | PASS 30 |
| `test_ase_campaign_supply_line_1967` | PASS 6 (+1 skip) | PASS 11 | PASS 11 |
| `test_ase_campaign_while_running_1939` | PASS 13 (+1 skip) | PASS 22 | PASS 22 |
| `test_ase_simchoice_1395` | PASS 31 | PASS 31 | PASS 31 |
| `test_ase_run_says_no_netlist_1984` | PASS 2 (+1 skip) | FAIL 1 FAILED (17 passed) | PASS 18 |
| `test_ase_run_writes_and_deletes_1968` | PASS 15 (+1 skip) | PASS 30 | PASS 30 |
| `test_ase_saved_folder_unreadable_2070` | PASS 5 (+1 skip) | PASS 9 | PASS 9 |
| `test_ase_simcaps_0948` | PASS 211 | PASS 211 | PASS 211 |
| `test_ase_status_bar_says_it_1948` | PASS 8 (+1 skip) | PASS 48 | PASS 48 |
| `test_ase_core` | PASS 697 | PASS 697 | FAIL 2 FAILED (695 passed) |
| `test_issue_stamp` | PASS 102 | PASS 102 | PASS 102 |
| `test_home_isolation` | PASS 123 | PASS 123 | PASS 123 |
| `test_startup_quiz` | PASS 643 | PASS 728 | PASS 728 |
| `test_registered_banner_1626` | PASS 10 | PASS 10 | PASS 10 |
| `test_no_untitled_litter` | PASS 21 (+1 skip) | PASS 21 (+1 skip) | PASS 21 (+1 skip) |

Totals: nogui 49 of 49 PASS ; gui 48 of 49 PASS ; logdir 48 of 49 PASS

`test_ase_core` on `--logdir`: its two older reds `NT17`, `NT18`, as on the code before the
round (the driver's ruling R11). The checks `tclsh tests/headless/issue_stamp.tcl`: `ok (0
problems)`; the driver's `check_lists.tcl`: two terminators, 451 and 414 names, no name
twice, the quiz complete with 446 questions; `info complete` 1 for every changed Tcl file.

**One red in the closing chain, not repeated.** `test_ase_run_says_no_netlist_1984` on the
display arm: row `W7` read `{1 {{Status: Error} red} 1 0 1}` where the fourth figure (the
session window over the sheet after a refused run key) should be 1. Run again twice on my
copy and once on the code before the round, each alone: `ALL PASS (18 checks)` three times
(`logs/chain_w7.txt`; the red run is kept as `logs/w7_first_red.txt`). The second reader's
run of it on the first cut was green too. No proc of this item is on that road (a window's
place in the stack under openbox on a private display, load near 12). One red in four runs
at one state of the code is a flake's mark and still a red: it is named here, not carried.

**The deck suite on the code before the round** (`/home/analog/g11z`, its binary and Tcl with
my suite file): `18 FAILED (2 passed)`; green there are `D5` (that code put no dash in the
table at all) and `S4` (the control). `K2` there: the pack's own script ends with exit code
0 and a number under `top` over a stock simulator's lines.

**Two more cards in the user's form after the closing chain**, on the user's build at
1366x768: Confirm H5 (`c_tip_1366`: the pointer rested on the Value cell of `top` in the
Measures tab and in the Measurements form: a balloon 1142 pixels wide with the whole cause in
both; none over the Name cell) and Confirm H3 (`c_cure_fork_1366`, the cure by a new name).

### Time of this pass

From 02:48:55 to 04:05 on 11 December 2026 by `date`: 76 minutes of the 90, with no
wait at the guard. The load stood between 9 and 14 (`/proc/loadavg`).

### The states of the round's list, for this pass's lines

- A campaign under way and `Re-run Point` under way: the table's rows are made by
  `ase::campaign_index_row` with the netlist in hand (rows `H2179-C`, `D5`; the rehearsals
  `b_stock_u3`, `b_fork_u3`). The `.part` file stands in the campaign's folder for the length
  of one write.
- A run directory that cannot be written: the table's write says its sentence (rows
  `H2182-W`, `F`); the nets' asking writes nothing and makes no folder (row `H2179-Z2`).
- A sheet edited and not saved, `u`, a new session: the rehearsals above.
- No display: the suites' `--nogui` arm; the pack's own script.
- A second ASE-L session window on the same bench, a block one level down with the bench
  edited above, a read-only sheet, the autosave off: NOT driven in this pass. The lines of
  this pass are the cell of a row and the table's sentence; both are read from the state
  and the files of the session that asks.

### What is NOT done

1. R7 (the note written once at one click): not built, the reason in the table above.
2. Look H-L4's wire and `u` were made by `xschem wire` and `xschem undo`, not typed, and it
   was driven on a stock simulator only (on the user's build the row behind has no figure
   with or without the nets).
3. `Export for Optimizer…` was not pressed in the user's form.
4. The typed steps of Confirm H2 that reach the place where the dash does not hold (the
   netlist file removed in a terminal) were not driven in the user's form; row `H2179-Z1`
   has that leg.
5. A full disk was staged with `/dev/full`, not met.
6. The figure of a measurement measured ON a spectrum (`n` = Maximum of `v(n)` on `sp`:
   2.448855e-01 on stock, 4.12100e-01 on the user's build, the second reader's run) was not
   held against a raw file: the spectrum is in no file the deck writes.
7. The whole regression was not run (the rule); `test_ase_core` on `--logdir` keeps its two
   older reds (R11).

### Findings of this pass

- **P1 (MEDIUM, older, not built: another caller): the form's sentence of issue 2136 still
  takes a word of a source's value for a net.** `ase::meas_name_shadows` asks
  `ase::output_known_nodes` when a netlist is in hand: behind a measurement called `dc`, a
  row that reads `v(dc)` on purpose is named in the sentence (`not for the net dc`), while
  after a run its cell now shows the figure. R5 rules the dash's rule only.
- **P2 (LOW, mine): the `vdb` family in a transient reads the cause** where it read the
  general words; no figure before or after (the table of R2).
- **P3 (LOW, older): a row measured on a resampled plot behind a measurement of the
  analysis's own plot gets no line from either simulator** (the second reader's list `LR`,
  run again in row `H2179-X2`); it is in another group and reads the general words.
- **P4 (LOW, mine): the worst list costs more in `ase::meas_shown`**: 202 ms with the netlist
  in hand for 75 rows of which 74 stand behind (plain list 102 ms; the user's lists hold no
  such row).
- **P5 (for the join): the pack's script and the manifest gained an optional key**
  (`behind`), and the frozen bench one (`meas_nets`); `test_ase_optexport` is green with
  them.

### What the driver must decide after this pass

1. Confirm H12: an optimizer handed a figure for such a row is handed none (exit code 1).
2. R7 left unbuilt: accept, or rule a cure that tells the field's leave of the click.
3. P1: whether the form's sentence (issue 2136) should ask the node positions too.
4. Confirm H13: the dash for `vdb( )`, `vm( )`, `vp( )`, `vr( )`, `vi( )` and the bare name
   with the form's sentence left at `v( )`.
5. My first red run started the user's own build through the `ngspice` of the PATH, and
   two of my process trees ran side by side for two minutes at the end (see `About my own
   runs in this pass`).
6. `test_ase_run_says_no_netlist_1984`, row `W7`, red once in four runs on the display arm
   (a window's place in the stack; green on the code before the round and twice more on my
   copy): whose flake it is.

### Lessons of this pass for `doc/claude/TEST_LESSONS.md` (not written there)

- **The `ngspice` of the PATH is not the stock one on a designer's machine.** `auto_execok
  ngspice` answered the user's own build through `~/.local/bin`. A row that needs a stock
  simulator names `/usr/bin/ngspice` or a variable, never the PATH.
- **A balloon comes up only under the pointer.** A row that reads a tip from the screen
  moves the pointer (`event generate ... -warp 1`), twice, before it waits for the balloon.
- **A pack of measurements alone never starts xschem.** A cure in `ase::meas_results` does
  not reach it: the pack's Python script follows the manifest. Run the pack's own script.
- **`ase::rundir` makes the folder it is asked about.** A proc that only wants to look asks
  the path without it.

### About my own runs in this pass

- **A mistake of mine.** The first red run of `test_ase_meas_behind_net_deck_2179` (03:04)
  took the stock simulator from the PATH, and the PATH's `ngspice` here is the user's link
  `~/.local/bin/ngspice` to `/home/analog/dev/ngspice-ver_54/build-ver_54/stage/bin/ngspice`.
  So four small RC decks were run on the user's own build through that link, against the
  order to start it only through `/home/analog/gbs15/R9/simbin/ngspice`. Nothing was written,
  built or changed in that tree (the decks and their outputs were in the suite's scratch
  folder). Seen in the row's own text one minute later; the suite now takes the stock one
  from `/usr/bin/ngspice` or `$XSCHEM_TEST_NGSPICE_STOCK` and never from the PATH; the red
  run was made again with both simulators as ordered (`logs/red2_deck_nogui_before.txt` is
  the second).
- No wait at the guard in this pass (no `HOLD` file; `logs/guard.txt` gained no line).
- **A second mistake of mine: two process trees side by side for about two minutes.** The
  chains and queues ran detached, one behind the other (`queue5.sh` to `queue8.sh`), but
  the command line that waited for `queue7.sh` gave up after two minutes and started
  `queue8.sh` all the same. From 04:00:22 to 04:02:31 the last three suites of the closing
  chain's `--logdir` arm (`test_startup_quiz`, `test_registered_banner_1626`,
  `test_no_untitled_litter`) ran beside the three runs of
  `test_ase_run_says_no_netlist_1984`, the deck suite on the code before the round and the
  tip's rehearsal. Each had its own throwaway HOME and its own private display; all of them
  passed (the old-code run red as meant). They were not run again alone.
- Nothing was killed, no task was stopped.
- Written only in `/home/analog/g12h` and `/home/analog/gbs15/R12/H/`. The second reader's
  folder was read and copied from (`reh2/`, `rawread.py`, the method of its probes), never
  written. `p_time2.tcl` is its timing probe with the output folder changed to mine.
- Nothing committed.

## Last pass

The closing reader's findings F1 to F7 (`/home/analog/gbs15/driver/verify12_Hc.md`) and the
driver's rulings L1 to L10 (`/home/analog/gbs15/R12/rulings12_Hc.md`): L1, L2, L3, L5, L6 and
L7 are built here, nothing of L4, L8, L9 or L10. Started at 04:49:32 on 11 December 2026 by
`date`. The Join, the cards' table, Confirm H13, Confirm H14 and look H-L1 above are brought
to the state after this pass; the sections of the earlier passes' runs stand as they were.

### What changed, by ruling

| ruling | what is built | where |
|---|---|---|
| L1 (the cell named a cause that is not one) | the cell's rule judges a spelling only where it is THE WHOLE of a signal field with no blank inside: `v(<name>)` and the bare name on any analysis, and `vdb( )`, `vm( )`, `vp( )`, `vr( )`, `vi( )` on a row of an AC analysis. Every other line of the closing reader's table (the family in a transient, `par('vdb( )')`, `v( n )` with blanks, `abs(v(n))`, `v(n)-v(a)`, `par('v(n)')`, `db(v( ))`, `mag(v( ))`, `v(n,a)`) reads the simulator's general words again, as before the round. The form's sentence of issue 2136 asks with `v` as it did: not touched. One line in issue 2179's Limits (`Which spellings are judged`) | `ase::meas_row_reads_v`, `ase::meas_shadow_pair` |
| L2 (the table's mode) | where a table is there, the part file is given the table's permission bits before the rename (a new table gets what the umask gives); a table that is not the writer's own (`file owned` is 0) is written in place, as before the round | `ase::campaign_index_write` |
| L3 (two writers, one part file) | BUILT, it was one line: the part file is `index.tsv.<the process's number>.part`; the writer already removed its own part file on a failure. A part file of a process that died stays (issue 2182's Limits) | `ase::campaign_index_write` |
| L5 (papers) | issue 2179's Limits: results of a run, then the net renamed on the sheet and `Netlist` pressed with no run: the nets are today's, so the old figure shows until the next run | issue 2179 |
| L6 (papers) | issue 2179's Limits name what `ase::netlist_node_names` leaves out (the controlling nodes behind `poly( )`, `and(2)`, `pwl(1)` of an E or G card, the cards of an included file, the letters it gives no nodes); the `## Join` above says that `ase::meas_result_nets` reads the key `path` of `ase::netlist_facts_slot` and the word `warm` of `ase::facts_status`, inside a `catch` | issue 2179, `## Join` |
| L7 (the look as written) | look H-L1 typed once more AS WRITTEN on a stock ngspice 45.2 at 1366x768 (below); steps 2, 3, 4 and 5 reworded to what was seen. Confirm H14 was in `## Cards` already; its words and its line in the cards' table now carry the part file's name, the mode and the full disk's sentence as built | `## Cards` |

### The rows, and how each was seen red

Seen red on the code as it stood before this pass's change, 04:52:03 to 04:52:05
(`/home/analog/gbs15/R12/H/logs/red3_deck_nogui_before.txt`, `red3_table_nogui_before.txt`):
the deck suite `9 FAILED (22 passed)`, the table suite `1 FAILED (8 passed)`.

| row | what it holds | red before |
|---|---|---|
| `H2179-S5` | at the proc: behind `n` (transient) `v( n )`, `abs(v(n))`, `v(n)-v(a)`, `par('v(n)')`, `vm(n)`, `vr(n)`, `vi(n)`, `vdb(n)`, `vp(n)`; behind `n2` (AC) `db(v(n2))`, `mag(v(n2))`, `par('vdb(n2)')`, `vdb( n2 )`: none is named | nine of the transient's and four of the AC's were named |
| `H2179-L1 (stock)`, `(fork)` | the simulator run: the `vdb` family in a TRANSIENT, in front of the measurement and behind it: nothing filed either way, the cell reads the general words | the cell named the measurement |
| `H2179-L2` (both) | `par('vdb(n2)')` in the AC: the same | the same |
| `H2179-L3` (both) | `v( n )` with blanks, `abs(v(n))`, `v(n)-v(a)`, `par('v(n)')` in the transient: the same | the same |
| `H2179-L4` (both) | `db(v(n2))` and `mag(v(n2))` in the AC: the same | the same |
| `H2179-L5` (both) | `v(n,a)` and `v(n2,a)`: the same | green before too (a control: the round never judged it) |
| `H2179-S6` | a row that names its analysis by the handle alone: `vdb(n)` bound to the transient is not named, `v(n)` there is, `vdb(n2)` and the bare `n2` bound to the AC are | red at 05:03:55 with the type read from the row alone (`{{} {} n {} {} n2}`; `logs/red3b_deck_nogui_before.txt`) |
| `H2182-M1` | a table of mode 0640 and one of 0664 keep their mode over a write; a stale part file of mode 0600 does not make the table 0600, and no part file is left | `{{1 644 1 0} {1 644 1 0} {1 644 1 1}}` |

The rows `H2179-L` start both simulators (`/usr/bin/ngspice` and
`/home/analog/gbs15/R9/simbin/ngspice`), one after the other; a `skip:` line names a
simulator that is not there. Rows `H2179-S1` and `H2179-X1` stay green.

### What changed that no ruling asked for

- Two rows of mine asserted what L1 withdraws, and were turned: the leg `VDB( N2 )` of
  `H2179-S1` and `H2179-S3` is now `VDB(N2)` (no blank inside), and `H2179-N4` of the dash
  suite now holds that `V(a)` is found and `V( a )` with a blank is not.
- `H2179-S6` and two lines for it: the ruling says `a row whose analysis is AC`, and a row can
  name its analysis by a handle alone (a script's row; the form writes the type beside the
  handle). Read from the row's own type only, such a row's `vdb(n2)` was not judged. Now
  `ase::meas_row_reads_v` answers the family for a row with no type too, and
  `ase::meas_shadow_pair` lets it stand only where the analysis the row is bound to
  (`ase::meas_binding`) is an AC one.
- The tip of the day's explanation (`row-behind-a-measurement-called-like-its-net-reads-a-dash`)
  said the family is the measurement on any analysis; it now says `in an AC analysis`. Its
  proof is as it was.
- Row `H2182-F1` names the part file with the process's number; issue 2182's Limits say that
  a dead process's part file stays and that a table written in place can still be cut short.
- The Join's line figures were taken again from the copy as it is.

### The look as written (L7)

Two runs of the user's start line, off screen at 1366x768 in a throwaway HOME, the simulator
a stock ngspice 45.2 (`/home/analog/gbs15/R12/H/reh2/typed.sh`, logs in
`/home/analog/gbs15/R12/H/reh2/logs/`):

- `d_stock_u3w` (04:53:24 to 04:58:08, exit 0, no error line), steps 1 to 5: the run took
  43.7 s, `Status: Ready` on green; the Measures tab `pre 1.341345e+00`, `vbg 1.161189e+00`,
  `top` the cause, `e 2.322378e+00`, while the simulator had filed `top = 1.161189e+00`; the
  campaign `2 of 2 done — 2 ran, 0 failed` after 86.4 s; Distribution: `top` reads `This
  column holds no numbers.`, the other three `n = 2 of 2`; **Scatter with X `temp`**: Y `top`
  the same words and no point, Y `pre`, `vbg`, `e` two points each; `vbg` made a Minimum and
  `Re-run Point` on row 1: row 2 reads `1.306725e+00 - - -` and the line ends `1 point reads
  -: press Re-run Point on that row, or Run Campaign (a measurement's meaning changed since
  it ran).`; `Re-run Point` on row 2: the table's own line again. In this run the tip of step
  2 read NO TIP: the run leaves the Waveforms window in front, and the script rested the
  pointer without bringing the ASE-L window forward.
- `d_stock_u3t` (05:01:15 to 05:02:48, exit 0, no error line), steps 1 to 3 with the ASE-L
  window brought in front first and the pointer rested on the cell with two moves: the run
  took 42.7 s; **the tip of step 2 is on screen**, 1142x24 at +0+512 of 1366x768, the whole
  cause on one line (the cell is 121 pixels wide); it goes when the pointer leaves; the
  same tip on the Value cell of `top` in the form's list (at +0+119); the note at a click on
  `vbg` is the eleventh round's sentence.

Reworded in look H-L1: step 2 (the time on a stock ngspice, `bring the ASE-L window in
front`, how the tip comes and goes), step 3 (the tip there, the note's first words), step 4
(the campaign's time and line on a stock ngspice, the other columns of Distribution and
Scatter), step 5 (what row 1 and row 2 hold after each press).

### What is NOT done

- **L2, the owner's half is read, not run**: no second user is at hand to own a table, so
  that `file owned` answers 0 and the table is written in place is in the code and in no row.
- A part file of a process that died while it wrote stays in the campaign's folder (L3 asked
  for the name and the writer's own cleaning only).
- The look was typed on a stock ngspice only in this pass, by a script through the user's
  start line off screen; not on the user's own Windows X server, and not on the user's build
  (its figures in the card are those of the second repair pass).
- L4, L8, L9, L10: not mine. The form's note of issue 2136 is as it was.

### What was run in this pass

Every start behind the guard, niced; one process tree at a time, each waited to its end; no
wait on the guard. The simulators by their full paths (above).

| what | arm | result |
|---|---|---|
| `test_ase_meas_behind_net_deck_2179` | `--nogui`, display, `--logdir` | ALL PASS (32 checks) on each |
| `test_ase_meas_behind_net_dash_2179` | `--nogui` | ALL PASS (17 checks), 1 `skip:` (the rows that need a display) |
| the same | display, `--logdir` | ALL PASS (20 checks) on each |
| `test_ase_campaign_table_unwritable_2182` | `--nogui`, display, `--logdir` | ALL PASS (9 checks) on each |
| the family and the fences, 49 suites one after the other (`/home/analog/gbs15/R12/H/fam3.sh`, verdicts in `logs/chain_f3_nogui.txt`; 05:05:23 to 05:10:12) | `--nogui` | 48 PASS, 1 red: `test_home_isolation` `1 FAILED (122 passed)`, its row `H2b-the-persistent-display-inherits-no-harness-variable` (the window manager of the display that suite starts for itself was not there when the row read it; `logs/red3_home_isolation_nogui_first.txt`). Run once more alone at 05:10:50: ALL PASS (123 checks). No file of that suite or of what it reads is changed by this item |
| in the family: `test_ase_meas_note_anew_2180` | `--nogui` | ALL PASS (1 checks), 1 `skip:` |
| `test_ase_rerun_front_row_keeps_2181` | `--nogui` | ALL PASS (9 checks) |
| `test_ase_campaign_meas_meaning_2056`, `test_ase_campaign_rerun_running_dash_1985` (the two turned suites) | `--nogui` | ALL PASS (28 checks), 2 `skip:`; ALL PASS (13 checks), 1 `skip:` |
| `test_ase_meas_name_like_net_2136` (the form's note) | `--nogui` | ALL PASS (14 checks), 2 `skip:` |
| `test_ase_optexport` | `--nogui` | ALL PASS (70 checks) |
| `test_ase_core`, `test_ase_meas_1443`, `test_ase_campaign_1462` | `--nogui` | ALL PASS (697 checks), (117 checks), (177 checks) |
| `test_startup_quiz` (the bank's explanation changed in this pass) | `--nogui`; display | ALL PASS (643 checks); ALL PASS (728 checks), 05:11:58 to 05:12:34 |
| `test_issue_stamp`, `test_registered_banner_1626`, `test_no_untitled_litter` | `--nogui` | ALL PASS (102 checks), (10 checks), (21 checks, 1 `skip:`) |
| `tclsh tests/headless/issue_stamp.tcl` | - | `ISSUE-STAMP: ok (0 problems)` |
| `tclsh /home/analog/gbs15/R11/check_lists.tcl /home/analog/g12h` | - | two terminators; `hcases` 451 entries, `dcases` 414, no name twice; the bank parses, 446 questions, no id twice |

`info complete` holds for `src/ase.tcl`, `src/startup_quiz_bank.tcl` and the three suites
changed. `git status --short` is the list of `## Files changed` above, line for line; no
file is left by a run.

### Time of this pass

From 04:49:32 to 05:12:47 by `date`: about 24 of the 60 minutes. No `HOLD` file was met and the
guard let every start through at once (no wait to subtract). Longest runs: the look as
written, 4 min 44 s; the family, 4 min 49 s; the look's first three steps, 1 min 33 s.

### About my own runs in this pass

One process tree at a time, each waited to its END before the next was started; a bounded
wait had nothing behind it. No `kill`, `pkill` or `killall`; nothing on the user's screen;
no simulator by the name of the PATH. Nothing was committed; nothing was written outside
`/home/analog/g12h` and `/home/analog/gbs15/R12/H/` (the readers' folders were read only).
The rehearsal's throwaway home (`reh2/home.run`) is removed.
