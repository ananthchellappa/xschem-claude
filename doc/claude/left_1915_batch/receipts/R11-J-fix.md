# R11-J: ASE-L's sentences that outlive their fact (issues 2126, 2127, 2128, 2129)

Item J of the eleventh round, built in `/home/analog/g11j` (a linked worktree, detached at the
round's trunk `f0ea49d4f`: the base `ce551a8a6` plus the ten units committed before me),
nothing committed. Probes, logs and the as-typed harness: `/home/analog/gbs15/R11/J/`.
All four issue numbers are used.
Clock (by `date`, MST, 2026-12-10): begun 08:19:08, closed at 09:44:36; 1260 s of
that were waits of the guard (60 s, 60 s, 780 s and 360 s).

**Procs and C functions changed** (full names):
- `src/ase_window.tcl`: `ase::ui::do_load_state_from` (one call, last), `ase::ui::left_above_said`
  (one call), `ase::ui::home_words_down` (a new arm `whole`), `ase::ui::populate` (the Saves
  table's last cell), `ase::ui::pane_click` (one line after a Save is toggled),
  `ase::ui::do_netlist_recreate`, `ase::ui::do_run`, `ase::ui::do_run_existing` (one call each),
  `ase::ui::close` (two records dropped); in repair pass 1 `ase::ui::run_finished` (three
  lines: a record noted beside a run ends with it); in the last pass
  `ase::ui::left_above_said` again (the same for a campaign and a point run again).
- `src/token.c`: `netlist_unworked_end()` (one `tcleval`).

**Added**:
- `src/ase.tcl`: `ase::session_loaded`, `ase::output_bus_current`, `ase::bus_save_rows`,
  `ase::bus_save_why`.
- `src/ase_window.tcl`: `ase::ui::netlist_written`, `ase::ui::netlist_written_ask` (and the
  variable `nlwritten_pending`), `ase::ui::bus_save_cell`, `ase::ui::bus_saves_say` (and the
  array `bussaid`).
- Four suites, four issue files, four quiz questions, the lists (below).

## What is built

| issue | the card's option | what it does now |
|---|---|---|
| 2126 | `recheck` | When the editor has written a netlist it was asked for (the `netlist` command, the key, the menu bar's `Netlist`, ASE-L's own `Netlist and Run` in any session window), every session window whose own notice stands over its status bar is asked again when the editor is next idle. The sentence of a netlist of one sheet alone (issue 2094) and the notice that the netlist lacks a device (issue 1989) go down as soon as the file is whole. The red `Error` of the last run stays. Nothing polls the file. |
| 2127 | `down` | The whole way-home sentence over the status bar (issues 1957, 1983) comes down when the schematic window it names is no longer on the sheet it names: taken back down into the block, or another sheet loaded into it. The status word and its colour read as they did (rows J2127-D1, D6); the line that stood under it comes back. |
| 2128 | `clean-after-load` | A session with no state name (Tools > `Launch ASE-L`) reads as unchanged right after Session > `Load State`: no `*` in the title, no `Save State?` at Quit. A change by hand after it asks as before; a changed session that loads still gets `Discard unsaved edits of this session and load ...?`; a load that fails half way is not marked unchanged; issue 2052's rule is as it was. |
| 2129 | `say` | A Saves row that is a device's current under an instance of a bus (`i(@m.x1[1].m1[id])`), with its Save ticked, says one sentence in the Command window (once per row and tick, one sentence for several rows) and in the row's `Save Options` cell (first words in the column, the whole in the cell's tip): the simulator saves no such current, the row will hold nothing; the 0 V source in series, or instances under names of their own. The save line is written as before. |

### "Today", measured first (COMMON.md, point 24)

Each card's "Today" is a row that is red on BOTH codes before (the code before the round,
`/home/analog/g11o`, and my starting commit `f0ea49d4f`, whose binary and Tcl I kept in
`/home/analog/gbs15/R11/J/src0` before the first edit):
- 2126: rows J2126-W1 (the menu bar's `Netlist`) and J2126-W2 (`Netlist and Run` in a second
  session window): the sentence stayed over the first window's bar.
- 2127: row J2127-D1: `way-home words over the bar: 1` after the way down.
- 2128: row J2128-W1 answered `{0 {} 41 1 1 1 1 0}`: the title ends in `*` right after the
  load and a little later, and File > `Quit Xschem` asks `Save State?` once.
- 2129: rows J2129-U1, U4, U5: nothing is said and the cell is blank. The simulator's side
  (the row holds nothing) is measured below and is the same on every code: row J2129-P6.

### How each is built (the smallest change found)

**2126.** `netlist_unworked_end()` in `src/token.c` is the end of the window the netlister
holds at the three doors that open it (`netlist_unworked_begin`: the `netlist` command, the
key, the command line's `-n`). There, when the netlist was not a tool's own (`-keep_symbols`,
`-internal`: the quiet ones), it calls `ase::ui::netlist_written` if that proc is there.
`ase::ui::netlist_written` answers 0 at once when no session window shows a notice (the array
`nocards` is empty) or when one ask is already queued; otherwise it queues ONE
`ase::ui::netlist_written_ask` at idle (the precedent is `ase::ui::runstale_event`). The ask
goes through the windows that have a notice recorded and asks `ase::ui::nocards_show` (the
one rule of the line, issue 1938 on) for each window whose notice IS the line in view
(`ase::ui::status_why_up` equals the record). So the rule that puts a notice up is the rule
that takes it down; no sentence of mine is said, and a window with another entry's sentence
over its notice is left alone (that entry's lift then finds the notice gone: row J2126-W5).
Narrowed to "down": a window with no notice in view is not asked at a netlist (rows J2126-W4,
W6), see the open card O1.

**2127.** `ase::ui::left_above_said` (the one place that says the whole sentence, for
Recreate, Netlist and Run and Run) now marks it with issue 2090's own record:
`ase::ui::home_mark $key whole <sentence> {} <where the window is>`. `ase::ui::home_words_down`
(called by the C `set_modify()` wherever a window's title is written, issue 2090) has a new
arm for the place `whole`: when the window named is no longer on the sheet named, the
sentence is blanked in the records of an entry that stands over it (`doorwas`, `statwas`,
`keptwhy`), and if it is the line in view it is lifted by the entry that said it
(`ase::ui::status_back` when `ase::ui::status_mine`, else `ase::ui::door_back`), which brings
back the line of before and asks the notices. `ase::ui::close` drops the record.

**2128.** `ase::session_loaded` (new, `src/ase.tcl`): for a session whose `path` is empty it
sets `saved` to the present `state` and fires the session's notify (the title). It is called
last in `ase::ui::do_load_state_from`, after the whole load has ended well (a load that raises
half way never reaches it: row J2128-M5). A session with a state name of its own is not
touched (answer 0): open card O2.

**2129.** `ase::output_bus_current` (new) answers the path of the instances when a row's text
is a device's current whose device name holds a `]` before a `.` (an instance of a bus above
the device; since repair pass 1 the path up to and with the LAST bracketed level); `ase::bus_save_rows` lists a state's ticked rows of that kind;
`ase::bus_save_why` makes the sentence (`cell` form and Command-window form, one row or
several). `ase::ui::bus_save_cell` is the Saves table's last cell (the sentence for such a
row, else what `ase::ui::save_options_cell` answers); `ase::ui::bus_saves_say` says the
sentence for the rows not yet said (the array `bussaid`, per window; a row unticked is
forgotten, so a new tick says it again) at four doors: a click on a Save cell
(`ase::ui::pane_click`), `Netlist` > `Recreate`, `Netlist and Run`, `Run`.

The sentences, as the product writes them (row J2129-P3 reads them word for word):
- Command window, one row: `ase: the Saves row i(@m.x1[1].m1[id]) will hold nothing: the simulator saves no current of a device under an instance of a bus (x1[1]); put a 0 V source in series with the device inside the block and save that source's current (a source Vsense there is the row i(v.x1[1].vsense)), or place the block's instances one by one under names of their own`
- several rows: `ase: 3 Saves rows will hold nothing (<the first> and 2 more): the simulator saves ...` (the same tail).
- the cell: `not saved: the simulator saves ...` (the same tail).

### The simulator (issue 2129; one run at a time, `set num_threads=2` in a throwaway HOME)

Decks and logs: `/home/analog/gbs15/R11/J/ng/` (`t_bus.cir`, `t_bus_sc.cir`, `run.sh`). A block
with one MOS placed twice as `xb[1]`, `xb[0]` and once as `xd1`, a 0 V source `vin` inside the
block and a source `vsense` at the top; `.save` lines for the three kinds.
- The copy of the user's build (`/home/analog/gbs15/R9/simbin/ngspice`, ngspice-54) and the
  stock one (`/usr/bin/ngspice`, ngspice-45.2), both rc=0: the results hold
  `i(@m.xd1.m1[id])`, `i(v.xb[1].vin)` and `i(vsense)`, and NOT `@m.xb[1].m1[id]` in either
  spelling.
- `t_bus_sc.cir` (`.options savecurrents`, ASE-L's `Save all currents`): the results hold four
  currents of `xd1`'s device and none of a device under `xb[1]` or `xb[0]`. So the sentence is
  true under the blanket too, and the cell says it there (row J2129-P4).
- Row J2129-P6 runs ASE-L's own deck through whatever `ngspice` is on PATH (here
  `/home/analog/.local/bin/ngspice`): the three save lines are in the deck, the run ends well,
  the results hold the device under its own name and the source under the bus instance, not
  the device under the bus instance.

## Rows (four suites, registered before `test_no_untitled_litter`)

`tests/headless/test_ase_notice_asked_at_netlist_2126.tcl` (hcases, dcases),
`tests/headless/test_ase_way_home_sentence_comes_down_2127.tcl` (dcases alone: every row needs
the session window; on `--nogui` it prints its `skip:` line and the fixture's two rows),
`tests/headless/test_ase_load_reads_unchanged_2128.tcl` (hcases, dcases),
`tests/headless/test_ase_bus_save_says_it_2129.tcl` (hcases, dcases).

How each row was seen red: the same suite file run against the code before the round
(`XSCHEM=/home/analog/g11o/src/xschem`) and against my starting commit (`src0`), through
`/home/analog/gbs15/R11/J/rs.sh <mine|start|before> <nogui|gui|logdir> <suite>`; logs
`/home/analog/gbs15/R11/J/logs/<suite>.<code>.<arm>.txt`. The two codes before answered alike
in every row.

| suite | rows | red on both codes before | green before (guards) |
|---|---|---|---|
| 2126 | N1, N2 (both arms); W1 to W8 (display) | N1 (`{0 1}` four times: nobody is told), N2 (no such proc), W1, W2 (the card's two roads), W3 (issue 1989's notice), W7 (asked once); W6 and W4 are red before ONLY because the previous row's stale sentence still stood: they guard the narrowing "down" and were not seen red against a cut that also puts notices up | W5 (another entry's sentence is left), W8 (two benches, each notice still true: both stay) |
| 2127 | D1 to D10 (display) and the fixture's E1, E2 | D1 (the card), D4 (twice), D5 (under another sentence), D6 (beside a run), D7 (a second session window), D8 (minimized), D9 (another sheet loaded) | D2 (the sentence goes up and stays at a refused way down), D3 (a way down in ANOTHER schematic window leaves it), D10 (a netlist made from the bench, whose walk through the block writes no title, leaves it) |
| 2128 | M1 to M6 (both arms); W1 to W6 (display) | M1 (`{0 1 41 1}`), M2, M6 (no such proc), W1 (the card), W3, W4 (the box about unsaved edits came after a mere load), W5 (`Save State?` at Session > Close), W6 (two windows: Quit asked about both) | M3 (a session with a state name stays changed), M4 (a missing file), M5 (a load that fails half way), W2 (a change by hand asks once) |
| 2129 | P1 to P6 (both arms; P6 a real simulator); U1 to U6 (display) | P1 to P4 (no such procs), U1 to U5 | P5 (the save lines are as they were), P6 (the simulator's answer), U6 (a second window with no such row reads what it read) |

Counts before, as measured (failed of all, the same on both codes): 2126 `--nogui` 2 of 2,
display 8 of 10; 2127 display 7 of 12; 2128 `--nogui` 3 of 6, display 8 of 12; 2129 `--nogui`
4 of 6, display 9 of 12. Rows J2126-W8 and J2127-D10 were added last, as guards: green on
both codes before and on mine (`logs/final.txt`).

### The suites and their arms, on the last state

All through `tests/headless/run_suites.sh` with `env -u DISPLAY AUDIT_DISPLAY=private`, one run
at a time behind the guard, niced (`rs.sh`, `batch.sh`, `final.sh` in my folder; one verdict
line a run in `logs/batch.*.txt` and `logs/final.txt`).

| arm | what ran on my copy | verdict |
|---|---|---|
| `--nogui` | the 59 suites of `logs/all_suites.txt`: my three both-arm suites, the brief's family (2094, 2090, 2089, 2095, 2052, 2011, 1983, 1988, 1970, 1901), every suite a grep for the procs I touch finds, the fences (`test_home_isolation`, `test_startup_quiz`, `test_issue_stamp`, `test_registered_banner_1626`, `test_ase_saved_results_1705`, `test_ase_simchoice_1395`, `test_fluid_capture_1817`, `test_vhdl_component_index_1611`, `test_no_untitled_litter`) | 57 PASS, 0 FAIL; `test_ase_dirty` and `test_close_other_window_1720` are not run by `run_suites.sh --nogui` (`0/0 runs passed (1 skipped)`) |
| display (a private Xvfb, 1920x1080, openbox) | the same 59 | 59 PASS |
| `--logdir` | my four suites and eight of the family (2094, 2090, 2095, 2052, 1989, 2011, 1983, 2089) | 12 PASS |

My four suites, checks on the last state: 2126 `--nogui` 2, display 10, `--logdir` 10; 2127
`--nogui` 2 (the fixture's rows; its `skip:` line names D1 to D10), display 12, `--logdir` 12;
2128 `--nogui` 6, display 12, `--logdir` 12; 2129 `--nogui` 6, display 12, `--logdir` 12.
`test_startup_quiz`: `--nogui` 608, display 693. `skip:` lines on my copy: on `--nogui` one
line in each of my four suites (the rows that need the session window); none on the display
or `--logdir` in mine.

The order matters and is said plainly: the 59 ran on both arms BEFORE rows J2126-W8 and
J2127-D10 and one comment of `src/ase.tcl` were added. After those: the two suites on the
three arms, the other two on `--logdir`, `test_registered_banner_1626` and `test_issue_stamp`
on both arms, the family on `--logdir` (`final.sh`: 20 PASS of 20 on my copy). After the last
change of an issue paper: `tclsh tests/headless/issue_stamp.tcl` answers
`ISSUE-STAMP: ok (0 problems)`. Row J2129-P6 ran with the user's link
(`/home/analog/.local/bin/ngspice`) and, PATH turned, with the stock `/usr/bin/ngspice`
(`logs/full.stock2129.nogui.txt`): PASS both.

Not run: the full regression (not mine to run); `--logdir` for 1988, 1970, 1901 and the
fences.

### The user's form (the start line of `sky130A/run.sh`, a copy of the user's settings, the Tip of the day on, 1366x768, off screen)

Harness: `/home/analog/gbs15/R11/J/reh/` (a copy of the tenth round's as-typed harness with its
paths turned to my copy and my folder; probes `sc/j.tcl`, `sc/j3.tcl`, `sc/j4.tcl`; logs
`reh/logs/j_plain.txt`, `j_plain_before.txt`, `j_more.txt`, `j3.txt`, `j3_before.txt`,
`j4.txt`). The start is `./sky130A/run.sh
sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch` from the root of a
scratch copy of the workarea inside a throwaway HOME that holds a copy of the user's
settings, through `tests/headless/gated_xschem.sh` on a private Xvfb of 1366x768 with
openbox. The Tip of the day came up and was closed with its `Close`. The probe presses the
menus' entries by their labels and the browser's `OK`. Two differences from the cards as
typed: the start line carries `--command "source <probe>"`, and no `--norecent --netlist_path`.

| run | what was seen |
|---|---|
| `j_plain`, my copy (Look J-1) | After Tools > `Launch ASE-L` and Session > `Load State` (`ngspice_state1`; the state brings the Waveforms window up): the title reads `Analog Sim Environment tb_bandgap (unsaved)`, the session reads as unchanged, the same four seconds later. File > `Quit Xschem`: no box, xschem ended (exit 0). |
| `j_plain_before`, the code before the round | The title reads `Analog Sim Environment tb_bandgap (unsaved) *`. File > `Quit Xschem`: the box `Save State?` with `The simulation setup of “tb_bandgap” (ASE-L window 4), which has no state name yet, has unsaved changes.  Save changes before closing?` and `Yes`, `No`, `Cancel` (Cancel pressed). |
| `j3`, my copy (Look J-3) | `V4` deleted (`tb_bandgap.sch*`), Ctrl-x into `x1`, the autosave file made read-only, Simulation > `Netlist` > `Recreate`: the window is on `tb_bandgap.sch*`, `Status: Ready`, and the line over the bar, in view, is the whole way-home sentence. Ctrl-x on `x1`: refused, no box, the sentence stands. The file made writable, Ctrl-x: the block opens and the line reads the notice `ASE: no device OP save cards were added — ...`. Quit: `Ask Save` (`No`), no `Save State?`, xschem ended. |
| `j3_before`, the code before the round | The same steps: after the last way down the line still reads the way-home sentence; at Quit `Ask Save` and then `Save State?`. |
| `j4`, my copy (Look J-4) | The row `i(@m.x1[1].m1[id])` typed in the editor of `Add…` with `Save` ticked, Return: its `Save Options` cell holds `not saved: the simulator saves no current of a device under an instance of a bus (x1[1]); ...`, nothing said yet. A click on its `Save` cell: unticked, the cell blank, nothing said. A second click: ticked, the cell again, and the Command window says the sentence once, word for word as above. `Netlist` > `Recreate`: `Status: Ready`, not said again. Unticked, Quit: `Save State?` (the session was changed by hand), `No`, xschem ended. |
| `j_more`, my copy (Look J-2, then Quit) | Simulation > `Netlist and Run`: `Status: Ready` on green after 17 s (the copy of the user's simulator), the title still without `*`. Shift-N in the schematic window: the file is of one sheet alone, no line. Simulation > `Run`: `Status: Error` on red and, over the bar, `The netlist tb_bandgap.spice is of one sheet alone: ...`. The menu bar's `Netlist`: one `update` after the press there is NO line, `Status: Error` is on red, and the file holds its eight `.subckt` again. The title has no `*`. File > `Quit Xschem`: no box, xschem ended (exit 0). |

At 1366x768 the Simulation Log window stands over the session window's status bar after the
failed `Run` (the tenth round's Look Y1 says so): the probe reads the line's widget, a hand
moves the log aside.

### States beside the item that were tried

- A second session window on the same bench or cell: rows J2126-W2, J2127-D7, J2128-W6,
  J2129-U6. Two benches with a session window each: J2126-W8.
- The session window minimized: J2127-D8. A run under way: J2127-D6.
- Another entry's sentence over the line at that moment: J2126-W5, J2127-D5.
- A second schematic window, a switch away and back, its close: J2127-D3. Another sheet
  loaded into the window: J2127-D9. A netlist made from the bench: J2127-D10.
- A state file that is not there, a load that raises half way, a session with a state name
  of its own: J2128-M4, M5, M3. A changed session that loads: J2128-W3.
- `Save all currents` on, three rows at once, a row unticked and ticked again: J2129-P4, U4,
  U2.
- No display (the `--nogui` rows), the Command window written to a log (`--logdir`), a
  small screen with the Tip of the day (the as-typed runs).
- NOT tried: a second TAB in the place of a second schematic window; the close of the
  window the way-home sentence names; a campaign under way while a netlist is written; a
  state file of an older version; a state file that cannot be read at the load.

## Join

Brought up to date in repair pass 1 (ruling R5): every proc and function the diff changes is
named here, then what a merged copy must run.

- **`ase::ui::do_load_state_from`**: one call, `catch {ase::session_loaded $key}`, which must
  stay the LAST step before `return 1` (a load that raises on its way must not reach it).
- **`ase::ui::left_above_said`**: one call of `ase::ui::home_mark` after the sentence is
  said, before `return $m`.
- **`ase::ui::pane_click`**: one line after `ase::ui::toggle_flag ... outputs`.
- **`ase::ui::do_netlist_recreate`**: one call of `ase::ui::bus_saves_say` after
  `ase::ui::left_above_said $key`.
- **`ase::ui::do_run_existing`**: one call of `ase::ui::bus_saves_say` after
  `ase::ui::run_started`.
- **`ase::ui::run_finished`** (repair pass 1): three lines after `ase::ui::busy_line_lift`,
  before the status of the ended run is written, that drop a `statwas` record whose noted
  word is `Status: Running`. A unit that says a sentence beside a single run through
  `ase::ui::entry_refused ... keep` meets this line; a campaign's and a point's end are not
  touched.
- **`ase::ui::left_above_said`** (the last pass): in its door arm, before
  `ase::ui::door_refused`, a `statwas` record of the same sentence that noted
  `Status: Running` is dropped when `ase::ui::status_resting` says nothing runs. Item F
  changes when a window is left above, not this proc; rows J2127-D11 to D14 must run in a
  merged copy.
- **`netlist_unworked_end()`** in `src/token.c`: one `tcleval` after the frees.
- The four below (`ase::ui::do_run`, `ase::ui::close`, `ase::ui::populate`,
  `ase::ui::home_words_down`) and the units beside me.

**A merged copy must run**: my four suites on the three arms; rows J2126-W5 and J2127-D5 with
item T part 2's line in place (its `ase::ui::plot_why` reads `ase::ui::status_why_up`); rows
J2127-D11 and D12 once item F is in, since F changes when a window is left above;
`test_ase_way_home_words_come_down_2090`, `test_ase_way_home_three_doors_1983`,
`test_ase_way_home_is_asked_1957`, `test_ase_status_bar_says_it_1948`,
`test_ase_campaign_form_follows_1940`, `test_ase_campaign_rerun_running_dash_1985`; the quiz's
cap (`Quit: runs and sessions` stands at five of six).

- **`ase::ui::do_run`** (item G, issue 2125, committed in the trunk): G's lines are untouched;
  my one line `catch {ase::ui::bus_saves_say $key}` sits between
  `ase::ui::left_above_said $key 1` and G's `return 1`.
- **`ase::ui::close`** (item P, issues 2137 and 2139, committed): my two `catch {unset ...}`
  lines (`homewas(<key>,whole)`, `bussaid(<key>)`) follow `catch {dict unset viewaway $key}`,
  beside P's three dropped records; none of P's lines is changed.
- **`ase::ui::populate`**: only the Saves table's insert (its last value is now
  `ase::ui::bus_save_cell`); the Outputs table's line is not touched. Item S (uncommitted,
  `/home/analog/g11s`, issues 2144 and 2145) changes `ase::ui::value_cell` and the Outputs
  rows: another line of the same proc; the two meet without a common line as far as I read.
- **Item T part 2** (uncommitted, `/home/analog/g11t`, issue 2147) says a new line over the
  status bar through `ase::ui::status_why`. My code does not call `ase::ui::status_why`
  itself: 2126 asks `ase::ui::nocards_show`, 2127 lifts through `ase::ui::status_back` or
  `ase::ui::door_back`. If T's line is a notice of `ase::ui::nocards_show` it is asked again
  at a netlist when it stands (wanted); if it is an entry's own sentence it is left (as row
  J2126-W5 shows for another entry). The driver's join should run J2126-W5 and J2127-D5 with
  T's line in place.
- **Item F** (uncommitted, `/home/analog/g11f`, issues 2117 to 2120) changes
  `ase::hier_redescend`, `ase::with_design_current` and `ase::hier_left_above_msg` in
  `src/ase.tcl`. I read them there: my mark is in `ase::ui::left_above_said` (the window's
  side, `src/ase_window.tcl`), after the sentence is made, and does not read or change what
  those procs answer. If F changes WHEN the window is left above (fewer trips up), the
  sentence is said less often and my arm has less to take down; nothing else meets.
- **`ase::ui::home_words_down`** (issue 2090, the tenth round): my arm is a new `switch`
  pattern beside the existing ones; the existing arms are not changed.
- **`src/startup_quiz_bank.tcl`**: four questions, topics counted before adding:
  `Netlist of one level` (now 2), `ASE-L from inside a block` (now 2),
  `Quit: runs and sessions` (now 5), `ASE-L saves` (now 2). If another unit adds two to
  `Quit: runs and sessions`, row A8 goes red: move mine.
- **`tests/run_regression.tcl`**: three lines in `hcases`, four in `dcases`, each before
  `"headless/test_no_untitled_litter"`.
- **Cards of neighbours that my change touches** (COMMON.md, point 70): the leave steps of
  Look Y1, Look Y2 (tenth round, `R10-Y-fix.md`) and others say "in the box `Save State?`
  press `No`" after Tools > `Launch ASE-L` and a load. With
  issue 2128 that box no longer comes when nothing was changed by hand: the as-typed run
  `j_more` (the steps of Look Y1 to its step 5, the menu bar's `Netlist`, Quit) ended with
  no box. A card issued again with that leave step must drop it. Look W4 (`R10-W-fix.md`)
  sets a run directory by hand in its step 3, which changes the session: there the box
  should still come (read, not driven).

## Cards

### Look J-1 (issue 2128): a state loaded into a launched session is not asked about at Quit

What it does now: after Tools > `Launch ASE-L` and Session > `Load State`, the session
window's title has no `*` and File > `Quit Xschem` ends xschem with no box. Before: the title
ended in `*` at once and Quit asked `Save State?`.
1. In a terminal, `cd` to the root of the tree, then these three lines:
   `mkdir -p ~/j11try_wa/sim && cp -r sky130A ~/j11try_wa/`
   `ln -s "$PWD/src" ~/j11try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/j11try_wa/xschem_libs_newsym`
   `cd ~/j11try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/j11try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the session window: Session > `Load State`, click
   `ngspice_state1`, `OK`. The session window's title reads
   `Analog Sim Environment tb_bandgap (unsaved)`, with no `*` at its end (before:
   `Analog Sim Environment tb_bandgap (unsaved) *`). The Waveforms window comes up (the state
   holds it).
3. In the schematic window: File > `Quit Xschem`. xschem ends; no box comes up. Before:
   the box `Save State?`, `The simulation setup of “tb_bandgap” (ASE-L window 4), which has
   no state name yet, has unsaved changes.  Save changes before closing?`. (Driven as typed
   off screen at 1366x768, on my copy and on the code before.)
4. In the terminal: `cd` and `rm -r ~/j11try_wa`.

### Look J-2 (issue 2126): the sentence of a netlist of one sheet alone goes down at the menu bar's `Netlist`

What it does now: the sentence over the session window's status bar goes down as soon as the
whole netlist is written; `Status: Error` stays on red (it is true of the last run). Before:
the sentence stood until the next run.
1. and 2. as Look J-1.
3. In the session window: Simulation > `Netlist and Run`: after about a quarter of a minute
   `Status: Ready` on green.
4. Click an empty place of the schematic window and press Shift-N.
5. In the session window: Simulation > `Run`: `Status: Error` on red and, over the status
   bar, the sentence that begins `The netlist tb_bandgap.spice is of one sheet alone:`.
6. In the schematic window's menu bar click `Netlist`. The sentence is gone from over the
   session window's status bar at once; `Status: Error` stays on red. On a small screen the
   Simulation Log window stands over the session window's status bar: move it aside first.
   (Driven as typed on my copy; the code before by rows J2126-W1 and W2, not as typed.)
7. To leave: File > `Quit Xschem` in the schematic window. No box comes up
   (issue 2128: nothing was changed by hand). In the terminal: `cd` and
   `rm -r ~/j11try_wa`.

### Look J-3 (issue 2127): the way-home sentence over the status bar comes down when the window is taken back down

Driven as typed off screen at 1366x768, on my copy and on the code before
(`reh/logs/j3.txt`, `j3_before.txt`). The steps are the tenth round's Look W4 with Recreate in
the place of the campaign.
What it does now: the sentence that begins `ase: this window is left on 'tb_bandgap.sch',
above the sheet you were on:` leaves the line over the status bar when the window goes down
into the block. Before: it stood until the session's next run or entry.
1. and 2. as Look J-1.
3. In the schematic window click the source `V4` and press the Delete key: the title reads
   `tb_bandgap.sch*`. Click the block `x1` and press Ctrl-x: the block opens.
4. In another terminal: `cd ~/j11try_wa` and
   `chmod a-w sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap~.sch`.
5. In the session window: Simulation > `Netlist` > `Recreate`. The netlist is written; the
   schematic window is on `tb_bandgap.sch*`, the status word reads `Status: Ready`, and the
   line over the session window's status bar reads
   `ase: this window is left on 'tb_bandgap.sch', above the sheet you were on: it was not taken back down into 'x1'. 'tb_bandgap.sch' has unsaved edits and its autosave file cannot be written (<the file>): File > Save first, or make that file and its folder writable, then go down again. The way back up would lose the edits. The sheet is as it was. The netlist was written, of the sheet as it is on screen.`
6. In the schematic window click `x1` and press Ctrl-x: the way down is refused (no box);
   the window stays on `tb_bandgap.sch*` and the sentence stands (the schematic window may
   now lie over the session window: click the session window to see the line).
7. In the other terminal:
   `chmod u+w sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap~.sch`.
   In the schematic window click `x1` and press Ctrl-x: the block opens, and the line over
   the session window's status bar no longer holds the sentence. It reads the notice that
   begins `ASE: no device OP save cards were added — tb_bandgap.sch has unsaved edits`.
   Before: the way-home sentence still stood there.
8. To leave: File > `Quit Xschem`; `No` at `Ask Save` (the bench's edit); no `Save State?`
   comes (before: it came too). In the terminal: `cd` and `rm -r ~/j11try_wa`.

### Look J-4 (issue 2129): a Saves row of a device's current under an instance of a bus says that it will hold nothing

Driven as typed off screen at 1366x768 on my copy (`reh/logs/j4.txt`: the row's editor
through the list's menu entry `Add…`, the text typed key by key, `Save` ticked, Return; the
cell clicked). The bench of the card has no instance of a bus: the row is typed, and the
sentence is about the row's text. "Before" was not driven as typed (rows J2129-U1 to U5 on
both codes before: nothing is said, the cell is blank).
1. and 2. as Look J-1.
3. In the Outputs part of the session window, the tab `Saves`: right-click in the list,
   `Add…`. Type `i(@m.x1[1].m1[id])`, tick `Save`, press Return. The row's `Save Options`
   cell reads `not saved: the simulator saves no current of a device ...` (cut at the
   column's width); with the pointer held over the cell, the tip shows the whole sentence
   (the tip: row J2129-U1, not looked at in this run). Nothing is said in the Command window
   yet.
4. Click the row's `Save` cell (it unticks: the cell is blank), and click it again: the
   Command window says, once,
   `ase: the Saves row i(@m.x1[1].m1[id]) will hold nothing: the simulator saves no current of a device under an instance of a bus (x1[1]); put a 0 V source in series with the device inside the block and save that source's current (a source Vsense there is the row i(v.x1[1].vsense)), or place the block's instances one by one under names of their own`
5. Simulation > `Netlist` > `Recreate`: `Status: Ready`; the sentence is not said again.
6. To leave: click the row's `Save` cell (unticked), File > `Quit Xschem`, `No` at
   `Save State?` (the session was changed by hand). In the terminal: `cd` and
   `rm -r ~/j11try_wa`.

### Confirm C1 (issue 2129): the sentence is in the row's `Save Options` cell

The card says "in the row's cell"; my brief named the Value cell. A Saves row has no Value
cell: the Saves table's columns are `name`, `plot`, `save`, `saveopts` ("a save shows no
value"). The sentence is in the last one, `Save Options`, whose text for such a row is
otherwise blank or `alli`. The other way: a new column (wider table, every state's widths).

### Confirm C2 (issue 2129): once per row and tick, at four doors, on the tag of an error

Said when the row's Save is ticked by a click, at `Netlist` > `Recreate`, at
`Netlist and Run` and at `Run`; a row already said is not said again at the next door; a row
unticked and ticked again is said again (the designer asked again). Several rows not yet
said make ONE sentence with the first row and a count. It goes to the Command window as an
error line (red there), since the row will hold nothing. Not said at a campaign's points or
at Export for Optimizer (the cell says it all the while).

### Confirm C3 (issue 2126): asked when the editor is next idle, once for a burst

Not inside the netlister's own call: ASE-L's own doors do their bookkeeping right after
`xschem netlist` returns, and a line taken down in the middle of that would be put up again
by it. Three netlists in a row ask once (row J2126-W7). "At once" for a hand: before the
next event is handled (rows J2126-W1, W3 read the line right after the press).

### Confirm C4 (issue 2127): every door of the whole sentence, and both runs

The sentence is marked wherever `ase::ui::left_above_said` says it (Recreate, Netlist and
Run, Run), so it comes down the same way after each. The Campaign form's note and the short
form above the table of Campaign Results are not this line (open card O4).

### Confirm C5 (issue 2128; ruling R1 of repair pass 1): after a mere load nothing is asked, and work in the Waveforms window alone is not a change the doors ask about

The choice, in the card's words: "After a state is only loaded into a launched session,
Session > `Close`, the session window's close button, File > `Quit Xschem` and a second Load
State ask nothing. As for a session with a state name, work in the Waveforms window alone (a
zoom, a curve added by hand, the plots a run draws anew) is not a change they ask about: a
Save State keeps it."
- `ok`: as built.
- `viewer`: a curve added or taken away by hand in the Waveforms window makes the session
  read changed, for EVERY session (also one with a state name); a zoom, a pan and a run's
  own plots do not. NOT built. Its size, by reading: every change by hand of the Waveforms
  window passes `wviewer::push_undo` (`src/wave_viewer.tcl`), where the lists of curves
  before and after can be compared; ASE-L's own plots add curves through
  `wviewer::add_trace` from three places of `src/ase_window.tcl` and need a guard so that
  they do not count; the mark needs a home that `ase::session_dirty` reads (or the four
  asking doors `ase::ui::close_request`, `ase::ui::close_ask_pending`,
  `ase::ui::close_ask_each`, `ase::ui::load_state_ok`, and the title), and is cleared in
  `ase::session_save`, `ase::ui::do_save_state_as` and `ase::ui::do_load_state_from`. About
  40 to 60 lines in 8 to 10 procs of three files. Rows that turn: by a grep, two suites of
  the tree drive a curve door of the viewer and an asking door in one file; which rows of
  them turn was not read further.

Steps as typed (run in the user's form at 1366x768: the reader's `p7.tcl` on my harness, log
`/home/analog/gbs15/R11/J/reh/logs/p7.txt`; on the repaired build the Y range of the first
strip went from `-0.0013 .. 0.9` to `0.043765 .. 0.945065`, the title kept no `*`, and
Session > `Close` closed the window with no box; the reader ran the same probe on the code
before, where the box `Save State?` came):
1. Step 1 of Look J-1 (the start line).
2. Tools > `Launch ASE-L`. In the session window: Session > `Load State`, click
   `ngspice_state1`, `OK`. The Waveforms window comes up.
3. Put the pointer over the first strip of the Waveforms window and turn the wheel one notch
   away from you: the strip's Y range changes. The session window's title still has no `*`.
4. In the session window: Session > `Close`. The window closes; no box comes up. (Before the
   round: the box `Save State?`.) The zoom is gone with the window.
5. To leave: File > `Quit Xschem` (no box); in the terminal `cd` and `rm -r ~/j11try_wa`.

### Defect D1 (the reader's F5; older, cured here): an entry that works wrote `Status: Running` with no run going

Older than the item (the same on the code before): the record of a sentence said beside a
run outlived the run. Steps, as row J2127-D12 drives them on the suites' bench (the last
step is an entry of issue 1940 that works, called by its proc; not driven as typed): from
inside the block, the bench above edited and its autosave file read-only, Simulation >
`Netlist and Run`; the run ends; the file made writable and the way down; the file read-only
again; Simulation > `Netlist` > `Recreate` (the way-home sentence over `Status: Ready`); then
an entry of the session window that works (`ase::ui::entry_done`). Before this pass: the
sentence was taken down and the status word read `Status: Running` with no run going. Now:
the sentence, which is the door's, stays, and the word reads `Status: Ready`. Cured by the
three lines of `ase::ui::run_finished` (ruling R2).

### Defect cards of my own work

None open: what I found in my own work was repaired before this receipt (a first cut of
2126 asked from inside the netlister's call and in both directions; clicks of the 2129 suite
that counted as double clicks; three quiz questions over the length). The second reader's
F2 and F3 are repaired in repair pass 1.

## Decisions that are the user's

### Open (two sensible behaviours; the narrower one is built)

**O1 (issue 2126): should a notice also go UP when a netlist is written?** Built: down
only. A window with no notice in view is not asked at a netlist, so the key at the top
pressed beside a failed result puts nothing up (row J2126-W6), and a netlist that begins to
lack a device says so at the window's next change of status, as before (row J2126-W4). The
other way: every session window is asked at every netlist; then the sentence of a netlist of
one sheet alone would stand at the key itself, beside a result it has not broken yet, which
is close to the option `key` of issue 2094 that was not chosen. Recommendation: leave it
down-only.

**O2 (issue 2128): a session WITH a state name that loads another state's content.** Built:
as it was (it reads as changed, `*`, and Quit asks: its content is not what its own file
holds; row J2128-M3, and rows H4 and G9 of `test_ase_dialogs` stand). The other ways: it
reads as unchanged too (the bar then says `State: <its own name>` over another state's
content with no mark), or the window takes the loaded state's name. Recommendation: leave.

**O3 (issue 2129): the same fact for other things under an instance of a bus.** Built: a
device's CURRENT (`i(@...)`) alone, which is what the card names. Measured by the second
reader on both simulators (the copy of the user's build and a stock one, his decks
`bus_gm.cir`): `@m.xb[1].m1[gm]` and `@m.xb[1].m1[vth]` hold nothing (under a name of its
own they hold their values), and a device that is itself placed as a bus (`@m9[1][id]`,
`i(@m9[1][id])`, `@m9[0][gm]`) holds nothing; nothing says so. Options: leave it (as
built), or one more sentence of the same shape. Recommendation: one more sentence of the
same shape, proposed words `ase: the Saves row <row> will hold nothing: the simulator saves
no value of a device whose name holds a bracket (<the instance of a bus, or the device
itself>); place the instances one by one under names of their own`. NOT built.

**O4 (issue 2127): the Campaign form's note and the short form above Campaign Results.**
Not this line and not taken down by this change (issue 2090 took the WORDS down above the
table; the form's note goes when the campaign or the point ends). Recommendation: leave
until someone meets it.

**O5 (issue 2129, finding F1): should the sentence name the third way?** Built: the two
ways the card names. Measured after the build: with the instance's brackets replaced in the
netlist (the editor's `bus_replacement_char`), both simulators save the current. It is one
setting, but it renames every bus in the netlist and the results. Recommendation: leave the
sentence as the card words it; the third way is in the issue (Open 5).

### What changed that nobody asked for (against the code before)

- **`ase::ui::revert_state`** (a script's seam, no menu entry): for a session with no state
  name, "revert" now goes back to the state that was loaded, not to the blank setup of the
  launch (it reads `saved`, which the load now sets).
- **Export for Optimizer**: `meta dirty` is 0 after such a load (it was 1).
- **Session > `Close`, the session window's close button, and a second Load State** no
  longer ask after a mere load (rows J2128-W4, W5); they follow the same reading of
  "unchanged" as Quit, which is what the card asks for at Quit. With them goes what the
  second reader found (his F1): work done in the Waveforms window after a mere load is let
  go without a question at those doors. It is confirm card C5; nothing is built wider.
- **Other notices of the line** (no cards, the cosim supply, a run made stale by an edit)
  are asked again too at a netlist WHEN THEY STAND, because the one rule asks them together:
  one that is no longer true goes down a little earlier than before; none goes up.
- **The Command window** gets an error line it did not get (2129), at the four doors named.

## Gaps I know of

- **The four looks were driven as typed on my copy at 1366x768**; "before" as typed for J-1
  and J-3 only (J-2 and J-4 by their rows on both codes before). The as-typed start line
  carried `--command` for the probe and no `--norecent --netlist_path`; the probe invokes a
  menu's entry by its label, and reaches the Saves tab and the list's `Add…` without the
  pointer. The cell's tip was not looked at there, and no picture was taken.
- **The session log's replay** (issue 2072's family): I added no row that replays a session
  log across a load or a tick; the new lines write nothing to the action log.
- **Rows J2126-W6 and W4** guard the narrowing but were never seen red against the wider cut
  (I had that cut for a few minutes and did not keep a run of it).
- **Cost**: the ask at a netlist runs `ase::ui::nocards_show` once for each session window
  with a notice in view, once per burst of netlists; with no notice anywhere the C hook costs
  one `info procs` and one array size. Not timed; a campaign's points each write a netlist
  and each can queue one ask.
- **The main window's close button** (2128) is read, not driven: it goes the same road as
  File > `Quit Xschem` (`quit_xschem`).
- **A walk of a script** that goes down under a title and comes back up takes the way-home
  sentence down although the window is on the bench again at its end (issue 2127, Limits;
  issue 2090 has the same limit).
- **2129's sentence names `Vsense`** as an example; the row it spells
  (`i(v.x1[1].vsense)`) is true of a source of that name inside the block, as measured for
  `vin` in `t_bus.cir`.
- **A row made with its Save already ticked** (the row's editor, a pasted or loaded state)
  is said at the next netlist or run, not when it is made; its cell says it at once.
- **Sizes**: the suites drive the session window at the display arm's 1920x1080; the cell's
  tip and the line over the bar were not looked at on 1366x768 beyond the as-typed run named
  above.
- **No picture** was taken; the looks above are the pixel deliverables, and the user's own
  eyes have not seen them.
- **2127, a tab and a closed window**: row J2127-D3 uses a second schematic WINDOW; a second
  tab was not driven, nor the close of the window the sentence names (the shared head of
  `ase::ui::home_words_down` drops the record then, as row W2090-D11 shows for the short
  words).
- **`bus_replacement_char`** (finding F1) was read in the code, not driven through the
  editor. `ase::output_bus_current` reads a name typed with `<1>` as a device under a name
  with no bracket and says nothing for it, which is right if the editor writes such names.
- **Time and memory** of the new rows: not measured.

## Findings

### F1 MEDIUM (measured, not built): a third way saves the current, and the card's sentence does not name it

With the brackets of the instance's name replaced in the netlist (`xb<1>` or `xc_1_` for
`xb[1]`), both simulators save the device's current under the name typed that way: deck
`/home/analog/gbs15/R11/J/ng/t_bus_rc.cir`, the copy of the user's build and the stock one,
rc 0 both, results `i(@m.xb<1>.m1[id])` and `i(@m.xc_1_.m1[id])`. The editor has a setting
that writes such names for every bus of a SPICE netlist (`set bus_replacement_char {<>}` in
the `xschemrc`, or `{__}`; applied where a label is expanded, `bus_char` in `parselabel.l`:
read, not driven through the editor). It is one line for the designer, but it changes every
bus name in the netlist and in the results, so rows and saved states that name a bus with
`[ ]` stop matching. The card's sentence names the two other ways. Written as Open 5 of issue
2129 and as open card O5 (above); nothing built.

### F2 LOW (older; the simulator's, said by nobody): `Save all currents` holds no current of any device under an instance of a bus

Deck `ng/t_bus_sc.cir` (`.options savecurrents`), both simulators: four currents of the device
under a name of its own, none of a device under `xb[1]` or `xb[0]`. ASE-L says so only where a
row names such a device (its cell then says it in the place of `alli`). A designer whose
block is placed as a bus and who ticks `Save all currents` gets no such current and no word.
Not built: it needs the netlist read for instances of a bus, which is more than the card.

### F3 LOW (cards of the tenth round): the leave step "`No` at `Save State?`" no longer comes after a mere load

See `## Join`, last point. Looks Y1 and Y2 of `R10-Y-fix.md` name the box "older: defect O3";
that defect is issue 2128, and the box is gone on their roads (the as-typed run `j_more`).

## What the driver must decide

1. **Open cards O1 to O5** (O5 is F1) go to the user's page; my recommendations: O1 leave it
   down-only; O2 leave; O3 measure the two simulators first; O4 leave; O5 leave the sentence
   as the card words it and keep the third way in the issue (it changes every bus name).
2. **Confirm cards C1 to C4**: C1 is the one a reader may dispute (the brief named the Value
   cell; a Saves row has none).
3. **The four looks** were driven as typed on my copy (logs under `reh/logs/`); a reader may
   want J-2's and J-4's "before" as typed, which I took from the rows.
4. **F3**: who re-issues the tenth round's cards drops their `Save State?` leave step.
5. **The join**: with T part 2's line in place, run rows J2126-W5 and J2127-D5; the quiz topic
   `Quit: runs and sessions` stands at five of six.
6. **Rows J2126-W6 and W4** were never seen red (they guard my narrowing): a reader with the
   wider cut in hand can see them red in a few minutes, or they stay as guards.

## Files changed (`git status --short`)

Before my first edit: 0 lines. After:

```
 M src/ase.tcl
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M src/token.c
 M tests/run_regression.tcl
?? doc/claude/issues/2126-a-notice-about-the-netlist-file-goes-down-as-soon-as-the-file-is-written-whole.md
?? doc/claude/issues/2127-the-whole-way-home-sentence-comes-down-when-the-schematic-window-is-taken-back-down.md
?? doc/claude/issues/2128-an-ase-l-session-with-no-state-name-reads-as-unchanged-right-after-a-load.md
?? doc/claude/issues/2129-a-saves-row-of-a-devices-current-under-an-instance-of-a-bus-says-that-it-will-hold-nothing.md
?? doc/claude/left_1915_batch/receipts/R11-J-fix.md
?? tests/headless/test_ase_bus_save_says_it_2129.tcl
?? tests/headless/test_ase_load_reads_unchanged_2128.tcl
?? tests/headless/test_ase_notice_asked_at_netlist_2126.tcl
?? tests/headless/test_ase_way_home_sentence_comes_down_2127.tcl
```

14 lines: five files changed, nine new (four suites, four issue files, this receipt). Nothing is
committed; `NUMBERING.md` is not touched; no sheet of the tree was saved (the suites work on
scratch sheets under `tests/headless/.scratch`, the as-typed runs on a copy of `sky130A` inside
a throwaway HOME).

## About my own runs

- One process tree at a time, every run behind `ok_to_run.sh` and niced. Four of my batch
  commands were moved to the background by the harness after 180 s in the foreground (tasks
  `bfmhuk3j2`, `bb1ksgi2o`, `b2jislgyp`, `b3tqr3km6`); each was one sequential tree, and I
  started nothing else while one ran: I wrote papers and suite text meanwhile, and waited on
  the batch's verdict file with a bounded `tail`. No task was stopped; no `kill` of any kind.
- While the last display batch stood in the guard I edited two suite files (rows J2126-W8,
  J2127-D10), one comment of `src/ase.tcl` and issue papers. None of the suites still to
  run in that batch reads those files' rows; everything they touch was run again after
  (`final.sh`).
- The guard waited four times: 60 s, 60 s, 780 s and 360 s (1260 s in all; the load of
  other sessions stood over 14 from about 09:10 to 09:27).
- Builds: two serial `make` after the C change, rc 0 (`logs/make1.log`, `make2.log`); the
  three warnings in `src/token.c` are older than my line.
- Simulator: three decks under `ng/` through the copy of the user's build and the stock one,
  one run at a time with `set num_threads=2` in a throwaway HOME; row J2129-P6 through PATH;
  one `Netlist and Run` of `tb_bandgap` in the as-typed run. Nothing was written in an
  ngspice folder.
- No sub-agent, no full regression, no commit, no `git stash`, `reset` or `checkout`. Nothing
  written outside `/home/analog/g11j` and `/home/analog/gbs15/R11/J/`. The code before
  (`/home/analog/g11o`) reads `git status --short`: 0 lines.
- Left behind in my folder: `src0/` (the starting commit's binary and Tcl), `logs/`, `ng/`,
  `reh/` (no throwaway HOME left in it), the scripts. `tests/headless/.scratch` of my copy
  holds nothing.

### Repair pass 1

The rulings `/home/analog/gbs15/R11/rulings11_J1.md` (R1 to R5) on the second reader's report
`/home/analog/gbs15/driver/verify11_J.md` (1 HIGH, 2 MEDIUM, 5 LOW). Clock (by `date`, MST,
2026-12-10): begun 10:28:29, closed at 10:49:55; the guard waited 60 s (once, in the batch of suites).
The reader's probes were copied into `/home/analog/gbs15/R11/J/rdr/` before any was run;
nothing was written in his folder.

**Changed in this pass** (full names): `ase::ui::run_finished` (three lines, R2),
`ase::output_bus_current` (the path, R3); the quiz question `loaded-state-reads-unchanged`
(its `why`); rows J2127-D11, J2127-D12, J2129-P7 added and J2129-P1's third expectation
turned (`x1[0].x2` to `x1[0]`); issues 2127, 2128, 2129 (papers); this receipt (`## Join`,
`## Cards`, O3). Nothing else.

**R1 (the reader's F1): nothing built.** The card's option stands as built. The older rule
is said where it was missing: issue 2128 ("What it does now" and Limits), the quiz
question's `why` ("After a change of the setup made by hand it asks ... Work in the
Waveforms window alone is not such a change"; its proof is unchanged and true), and confirm
card C5 above, with both options, the size of `viewer` by reading, and steps as typed.

**R2 (F2 and its older sibling F5): cured at the cause, at the run's end.** Of the two ways
the ruling names I took "the run's end drops it": three lines in `ase::ui::run_finished`
drop a `statwas` record whose noted word is `Status: Running`, before the ended run's
status is written. None of issue 1940's entries is changed (`ase::ui::entry_refused`,
`ase::ui::status_back`, `ase::ui::status_mine`, `ase::ui::entry_done` are as they were), and
no row of another issue turns. Said plainly: my FIRST cut put the three lines in
`ase::ui::set_status` (so that a point's and a campaign's end would be covered by the same
lines) and turned four rows of other issues, R1 and A7 of
`test_ase_campaign_form_follows_1940` and D2b and D8b of
`test_ase_campaign_rerun_running_dash_1985`: a refusal said WHILE a run goes writes its
`Error` through `ase::ui::set_status` (`ase::ui::door_refused`), and its lift must still
give `Running` back. I stopped my own batch (TaskStop), moved the lines to the run's end,
and ran everything again from the start (`logs/r1_first_cut.txt` keeps the first cut's
verdict lines). The other way the ruling names (the lift writes the present word) would
have cured the word but left F5's other half: the entry that works would still take the
door's sentence down.
- Rows, RED on the build as it stood before this pass (`/home/analog/gbs15/R11/J/src1`: this
  build's binary and Tcl with the two repairs taken out; `rs.sh pass0 ...`), GREEN after:
  J2127-D11 (the reader's road: `Netlist and Run` from inside the block and its end, the way
  down, `Recreate` from inside, the way down: the word reads `Status: Ready`, no run going;
  before: `Status: Running`) and J2127-D12 (F5's road: the same start, then an entry that
  works: the sentence stays and the word reads `Status: Ready`; before: the sentence taken
  down and `Status: Running`). Rows J2127-D1 and D6 are as they were and pass. The suite on
  the display arm: 2 FAILED (12 passed) before, ALL PASS (14 checks) after.
- F5 is cured by the same lines: defect card D1 above ("older, cured here").
- In the user's form with the user's keys (the reader's `p8.tcl`, 1366x768): run on the repaired
  build (`reh/logs/p8.txt`). `V4` deleted, Ctrl-x into `x1`, the autosave file read-only,
  Simulation > `Netlist and Run` (the sentence beside the run, `Status: Ready` on green
  after 11 s), the file writable, Ctrl-x down, the file read-only, Simulation > `Netlist` >
  `Recreate` (the whole sentence over `Status: Ready`), the file writable, Ctrl-x down: the
  sentence is down, the line reads the notice of no device OP save cards, and the status
  word reads `Status: Ready` on green with no run going, also three seconds later. (The
  reader read `Status: Running` there on the build before this pass.) Quit: `Ask Save`,
  `No`; no `Save State?`.
- The same start made by `Run Campaign` or `Re-run Point` from inside the block was not
  covered by this pass (a campaign's and a point's end do not pass
  `ase::ui::run_finished`): driven and cured in the last pass, below.

**The last pass (ruling L1 of `/home/analog/gbs15/R11/rulings11_J1c.md`): a campaign's and a
point's end.** Clock: begun 10:51:34, closed at 10:57:09; the guard did not wait.
- DRIVEN FIRST, before any change (`/home/analog/gbs15/R11/J/probes/camp.tcl` on the suites'
  bench, log `logs/full.camp1.gui.txt`): from inside the block, `Run Campaign` (two points)
  to its end, the way down, Netlist > `Recreate` from inside (the sentence over
  `Status: Ready`), the way down: **`Status: Running`, nothing running**. The same with
  `Re-run Point`: **`Status: Running`**. The record `statwas` (the sentence, `Status:
  Running`) stood through the campaign's and the point's end on both roads.
- BUILT, the smaller of the ruling's two: (b), in `ase::ui::left_above_said` (my item's own
  proc; one test and one `unset` in its door arm): a `statwas` record of this very sentence
  that noted `Status: Running` is dropped when the door says the sentence and no run,
  campaign or point of the session is under way (`ase::ui::status_resting`). (a) would
  have been the three lines twice, in `ase::ui::camp_run` and `ase::ui::campres_rerun`,
  procs of other issues with several ends each. Nothing is dropped while a campaign or a
  point goes, so a refusal said meanwhile still gets its word back at its lift.
- Rows J2127-D13 (`Run Campaign` first) and J2127-D14 (`Re-run Point` first): RED on the
  build as it stood before this pass (`src2`, `rs.sh pass1 ...`: 2 FAILED, 14 passed; each
  answered `Status: Running` with the session running nothing), GREEN after (16 checks).
- Suites after, on the last state (`l1.sh`, `logs/l1.txt`): 15 runs, 15 PASS.
  2127 on the three arms: `--nogui` 2 checks (its rows need the session window; one `skip:`
  line names D1 to D14), display 16, `--logdir` 16. The display arm of the suites the ruling
  names: 1940 (44 checks; its rows R1 and A7 hold that a refusal said while a run or a
  campaign goes gets its word back), 1985 (31), 1947 (17), 1948 (48), 1983 (20), 2087 (12),
  2090 (16), `test_ase_window` (392); also 1957 (29) and `test_registered_banner_1626` (10).
  `test_issue_stamp` on both arms (102), and `tclsh tests/headless/issue_stamp.tcl` after the
  last paper change: `ISSUE-STAMP: ok (0 problems)`. No row of another issue turned.
- NOT run in the last pass: the full regression; 2126, 2128, 2129 and the quiz (nothing of
  theirs changed since repair pass 1's runs); the other suites of repair pass 1's display
  list; the two roads in the user's form as typed (driven on the suites' bench only).
- `git status --short`: 14 lines, the same files. Nothing committed.

**R3 (F3): the sentence names the block of the bus instance.** `ase::output_bus_current`
answers the path up to and with the last bracketed level, and `ase::bus_save_why` spells the
cure's row under that path, as it did under the longer one. For
`i(@m.x4[1].xm1.msky130_fd_pr__nfet_01v8[id])` the product now says (row J2129-P7's note)
`ase: the Saves row i(@m.x4[1].xm1.msky130_fd_pr__nfet_01v8[id]) will hold nothing: the simulator saves no current of a device under an instance of a bus (x4[1]); put a 0 V source in series with the device inside the block and save that source's current (a source Vsense there is the row i(v.x4[1].vsense)), or place the block's instances one by one under names of their own`.
- Row J2129-P7, RED before this pass and GREEN after: the four forms of the ruling
  (`x4[1].xm1.<the PDK's device>` gives `x4[1]`; `x1[1].x2.m1` gives `x1[1]`; `x1.x2[0].m1`
  gives `x1.x2[0]`; `x1[1].x2[0].m1` gives `x1[1].x2[0]`), the row `i(v.<path>.vsense)`, and
  nothing below the path spelled. Row J2129-P1's third answer follows the rule (red before
  for that reason). `--nogui`: 2 FAILED (5 passed) before, ALL PASS (7 checks) after.
- The cure AS SPELLED, measured once more for the wrapper form on both simulators (deck
  `/home/analog/gbs15/R11/J/ng/t_bus_wr.cir`, `run_wr.sh`: a block placed as `xb[1]`, `xb[0]`
  and under the name `xd1`; in the block a 0 V source `vsense` in series with `xm1`, a
  subcircuit of its own that holds the device `msky130_fd_pr__nfet_01v8`): the copy of the
  user's build and the stock one, rc 0 both, hold `i(v.xb[1].vsense)` = 3.6e-06 A, the same
  figure as `i(@m.xd1.xm1.msky130_fd_pr__nfet_01v8[id])`, the device's own current under a
  name of its own. The device's current under `xb[1]` is in neither result.

**R4 (F4; open card O3): nothing built.** O3 above carries the reader's measurement and the
proposed words of one more sentence. Issue 2129's Limits carry the two lines (a row
`i(@m.x1[1].m1[gm])` is told in the words of a current; a row with blanks inside the wrapper
is told although it is no plain save) and say that a device placed as a bus holds nothing.

**R5 (papers).** `## Join` names every proc and function of the diff and what a merged copy
must run. Issue 2129's Limits carry R3's rule. Issue 2128's Limits carry one line for the
title's `*` between the load's start and its end (F8, not built). The tenth round's cards
Y1 and Y2 are the driver's.

**The suites of this pass, on the last state** (`r1.sh`, verdict lines in `logs/r1.txt`):
46 runs, 46 PASS, 0 FAIL.
- Display arm, 34 suites (`logs/r1_gui.txt`): the 29 suites of the tree that a grep finds
  driving the entries of that record or reading `Status: Running` (among them 1940, 1947,
  1948, 1983, 1985, 2087, 2090, `test_ase_window`, and my 2126, 2127, 2129), plus
  `test_ase_way_home_is_asked_1957`, `test_ase_dialogs`, `test_ase_load_reads_unchanged_2128`,
  `test_startup_quiz` (693 checks) and `test_issue_stamp` (102). So the family the ruling
  names (2090, 1983, 1957, 1948, 1940, `test_ase_window`, `test_ase_dialogs`) is all in.
- My four on the three arms: 2126 `--nogui` 2, display 10, `--logdir` 10; 2127 `--nogui` 2
  (its rows need the session window: one `skip:` line names D1 to D12), display 14,
  `--logdir` 14; 2128 6, 12, 12; 2129 7, 13, 13.
- `test_startup_quiz` `--nogui` 608, display 693; `test_issue_stamp` both arms 102;
  `test_registered_banner_1626` both arms 10 (two registered suites got rows). After the
  last paper change: `tclsh tests/headless/issue_stamp.tcl` answers `ISSUE-STAMP: ok (0 problems)`.
- NOT run in this pass: the full regression; the family on `--nogui` and on `--logdir`
  (my four only); `test_home_isolation`, `test_no_untitled_litter` and the other suites of
  the first pass's list that do not drive that record; the reader's `p7` and `p8` on the
  code before (he ran them); the campaign's road named under R2.
- `git status --short`: 14 lines, as before the pass (the same five changed files and nine
  new ones). Nothing committed. `/home/analog/g11o` reads 0 lines.

**The cards as they stand, the final list**: looks J-1 to J-4 (unchanged; J-4's sentence
is for `x1[1]` and reads as before); confirm C1 to C5 (C5 new in repair pass 1); open O1 to
O5 (O3 with the reader's measurement); defect D1 (the reader's F5, older, cured in repair
pass 1; the campaign's and the point's road to the same word cured in the last pass).

