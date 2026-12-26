# R15-B10c: what follows a Simulate runs in the window that asked, or is not run and says so (issue 2377)

Base `5c4b0a0c4`. Tcl and one branch of C (`make -C src` after the change: rc 0, no warning).

**Procs added** (`src/xschem.tcl`): `simulate_callback_step`, `simulate_callback_own`,
`simulate_callback_back`, `simulate_callback_quiet_switch`, `simulate_callback_not_run`; the
variable `::simulate_callback_press`; the note `tctx::<window>_simulate_press`.
**Proc changed**: `simulate` (the step it hands to the run's end; the mark of a wait in the
foreground is taken before that step is made; one note beside the two of issue 2308).
**C changed** (`src/scheduler.c`): the `semaphore` key of `xschem get` takes the name of a tab
or window.
**Not changed**: `execute`, `execute_fileevent`, `set_simulate_button`,
`relay_sim_case_collisions`, `simulate_run_here` (both), every proc of ASE-L.

## What the user saw and why

`simulate` handed `execute` one script for the run's end: the Simulate mark (given its
window), the relay of the simulator's lines, and the caller's commands as they were typed.
`execute_fileevent` carries that script out when the simulator ends, in whatever window is
current then. Measured on the landed code with a real pointer (row `A1`): asked in the main
window, the pointer walked into the other window's drawing area, the simulator ended: the
commands saw `.x1.drw sheetB.sch`. Commands that write a netlist wrote `sheetB.spice`
(`A3`); with the window of the press closed they ran on the sheet that was left and wrote
its netlist (`R1`); with a simulator in the foreground and a window made while its window
waited they ran in the new window (`R6`).

## What changed

- `simulate` makes the step with `simulate_callback_step <commands> <mark>`: nothing for a
  press with nothing to follow; else the call `simulate_callback_own <window> <sheet>
  <press> <mark> <commands>`.
- `simulate_callback_own` at the run's end: the window of the press must be open (and no
  Waveforms window that took its place) and show the sheet of the press at its top level
  (or the same sheet under the name a `Save as` gave it: the window's note of the press,
  read only where this press wrote it). With that window current the commands run as
  before. Else: `xschem get semaphore <window>` is asked first (a window in the middle of a
  command cannot be left again; the wait for this simulator is the run's own mark), then
  `xschem new_schematic switch <window> {} 0`, then `xschem get current_win_path` is read.
  The commands run with `uplevel #0`; what they raise is raised after the way back.
- `simulate_callback_back`: the window that was current again; with tabs the tab that was
  in front (the way back to a tab draws it; from a window of its own the engine keeps the
  record where nothing was drawn, and where the commands drew the tab they visited the tab
  that was in front is brought back); the order of the tabs last in front; no line of a
  window made active in the Command window (`simulate_callback_quiet_switch`). Not where
  the commands closed the window that was current, nor where they made a third window
  current themselves.
- `simulate_callback_not_run`: the sentence, whole in the Command window (stderr where there
  is none), short in the status line of the window the editor is on (`xschem::short_say`).
- ONE place: `simulate`, not `execute_fileevent`. Who hands `execute` a step
  (`/usr/bin/grep -rn 'execute(callback' src/`): `simulate` (gets the rule) and
  `ase::run_deck` (`ase::run_done`: carries its session, finds its design's window itself,
  plots into the Waveforms window; a rule in `execute_fileevent` would refuse or move it:
  not given the rule; row `N10`). Every other caller of `execute` and `execute_wait` hands
  no step.
- The brief names `xschem log_action -suppress push` and `pop` round the switch. Not used:
  a bare switch from a proc writes no line (rows `L1`, `L2`), and a stretch that writes no
  line and leaves another window in front makes the next line that Tcl gives a line of the
  window the stretch BEGAN in (`log_front_stretch()`, `log_front_due()`, `src/util.c`):
  a line the commands write through Tcl would have been written as the other window's.

## Rows

Suite `tests/headless/test_simulate_callback_in_its_own_window_2377.tcl`, in both lists of
`tests/run_regression.tcl`. The simulator is a stand-in (a shell script that waits for a file
and ends), so that the row decides when the simulator ends. Each row was seen red on the
landed code (`/home/analog/g15pk`, the suite run there through that tree's own launcher) or
is named a control (green there, and it must stay green).

| rows | what they hold | on the landed code | red under the mutant |
|---|---|---|---|
| `N1` to `N6`, `N10`, `A2` | one window alone (background, foreground, a proc's name, commands that raise, a way down); a run of ASE-L hands its own step; the Simulate mark | green: controls | none: they hold what must not move |
| `N7`, `N8` | the window shows another sheet at the end: not run, the sentence on stderr where there is no Command window; no Waves words in Cadence mode | red | m10, m15; `N8` also m13 |
| `N9` | `xschem get semaphore <window>` | red (also red with the new Tcl on the old binary) | the old binary |
| `A1` | a real pointer walks into the other window while the simulator runs | red: the commands saw `.x1.drw sheetB.sch` | m01, m03 |
| `A3` to `A6` | the netlist written, the settings a window keeps, the other way round, commands that raise | red | m01, m03 |
| `A7` | commands that open a window for a third sheet keep it current | red | m01, m12 |
| `A8` | commands that close their own window | red | m01 |
| `A9` | a copy riding the pointer in the window that is current still rides it afterwards | red | m01, m03 |
| `R1`, `R2` | the window of the press closed: not run, the sentence, its short form in the status line | red: ran on the sheet that was left, wrote its netlist | m11; `R2` m14 |
| `R3` | the window of the press shows another sheet and is not current | red | m10 |
| `R4` | the current window is in the middle of a command | red | m02 |
| `R5` | the window of the press is in the middle of a command, another is current | red | m08 |
| `R6` | a simulator in the foreground whose window is not current at its end | red: ran in the new window | m01, m03, m09 |
| `R7` | the Command window closed: the sentence is in its pane | red | m10, m14 |
| `R8` | a Waveforms window current and busy is named | red | m02, m18 |
| `R9` | a Waveforms window at the closed window's place is not the window of the press | red | m11, m17 |
| `K1` | a Save as during the run | red | m01, m03, m06 |
| `K2` | two presses in one window, the sheet changed between them | red | m01, m07, m10 |
| `K3` | a simulator in a terminal window and a Save as | red | m10 |
| `W1` | a Waveforms window current at the end is current again | red | m01, m03 |
| `T1` to `T4` | tabs: the tab in front, the order of the tabs last in front, no line of a window made active, a redraw by the commands, a tab detached during the run | red | m01, m03; `T1` m05, m16; `T3` m04 |
| `L1`, `L2` | the session log: no line of the switch or of the way back; a line the commands write stands behind the line of their window | red (`--logdir`) | m01 (`L1 L2`), m03 (`L2`), run with `--logdir` |

`skip:` lines, read in every run: without a display `A1-2377 to L2-2377 ... (no display: no
second window is made)`; on the display arm `L1-2377 L2-2377 ... (no session log: run with
--logdir)`; with `--logdir` none.

## Mutants

Eighteen, each made in memory (`proc <name> [info args <name>] [string map ...]`, then the
suite is sourced; nothing of the tree is changed), display arm, the last suite and the last
product (`/home/analog/gbs15/R15/B10/c/mut/`, verdicts in `out/mutants_3.txt`). Each is red,
in the rows named:

| mutant | red rows |
|---|---|
| m01 the switch to the window of the press dropped | A1 A3 A4 A5 A6 A7 A8 A9 R6 K1 K2 W1 T1 T2 T3 T4 |
| m02 the answer of the switch not read | R4 R8 |
| m03 the way back dropped | A1 A3 A4 A5 A6 A9 R6 K1 W1 T1 T2 T3 T4 |
| m04 the tab that was in front not brought back | T3 |
| m05 the order of the tabs not put back | T1 |
| m06 the note of a Save as not read | K1 |
| m07 the number of the press not compared | K2 |
| m08 the window of the press not asked for its count | R5 |
| m09 the mark of the wait left on | R6 |
| m10 the sheet not compared | N7 N8 R3 R7 K2 K3 |
| m11 open not asked | R1 R9 |
| m12 a third window made by the commands not left current | A7 |
| m13 Cadence mode not asked | N8 |
| m14 the short form dropped | R2 R7 |
| m15 stderr dropped | N7 N8 |
| m16 the switch without the quiet step | T1 |
| m17 a Waveforms window at the place taken for the window of the press | R9 |
| m18 the Waveforms window not named | R8 |

The two rows of the session log run only with `--logdir`; there m01 is red in `L1 L2` beside
its rows above, and m03 in `L2` (`out/mutL_*.txt`). That the switch itself writes no line is
the engine's (a switch made by a proc writes none); no mutant of this item's procs writes one.

## Runs

Every start through `tests/headless/run_suites.sh`, `AUDIT_DISPLAY=private`,
`AUDIT_SCREEN=1920x1080x24`, no `DISPLAY` handed in, behind the batch's guard and lock.

| what | `--nogui` | display | `--logdir` |
|---|---|---|---|
| the landed code, the last suite | 3 red of 10 (`N7 N8 N9`) | 28 red of 36 (green: `N1` to `N6`, `N10`, `A2`) | 30 red of 38 (the same and `L1 L2`) |
| the new Tcl on the old binary (before `make`), the suite of that hour | 1 red (`N9`) | 3 red (`N9 R4 R5`) | not run |
| this change | `ALL PASS (10 checks)` | `ALL PASS (36 checks)` | `ALL PASS (38 checks)` |

A test home that was used: ONE `run_suites.sh --logdir` call with
`test_toolbar_own_window_2375`, `test_client_switch_that_does_not_arrive_2376` and this
suite, in that order: `ALL PASS (30 checks)`, `ALL PASS (46 checks)`, `ALL PASS (38 checks)`.

Probes (`/home/analog/gbs15/R15/B10/c/p/`, outputs in `out/`), each through
`gated_xschem.sh` on a private display:

- `p_tabslog.tcl`: tabs alone, the session log on, then the log given again to a fresh
  xschem (see Decisions, 2).
- `p_fgraise.tcl`: a simulator in the foreground, commands that raise, commands that
  `return`, on the landed code and on this change (see Met beside the item, 1).
- `p_misc.tcl`: `xschem raw read` of a file that is not there answers without raising;
  `winfo exists .menubar.simulate` (see Met beside the item, 2).

## Families and fences

Each suite alone through `run_suites.sh`, three arms, on the LAST product (the same 96 runs
were green before the product's last change too). The figures are checks; every run is
`ALL PASS`: 32 suites, 96 runs, none red, none timed out.

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_simulate_callback_in_its_own_window_2377` | 10 | 36 | 38 |
| `test_ctrl_w_asks_while_simulate_runs_2308` | 3 | 33 | 36 |
| `test_toolbar_own_window_2375` | 2 | 28 | 30 |
| `test_terminal_several_words_and_end_step_2216` | 7 | 14 | 14 |
| `test_terminal_setting_unread_says_one_sentence_2215` | 10 | 13 | 15 |
| `test_simulate_no_terminal_said_2061` | 26 | 28 | 30 |
| `test_working_folder_put_back_2160` | 14 | 18 | 18 |
| `test_replay_holds_editor_simulate_and_netlist_2298` | 2 | 13 | 13 |
| `test_quit_asks_again_1998` | 11 | 34 | 34 |
| `test_netlist_case_collision` | 40 | 41 | 41 |
| `test_sim_plain_run` | PASS ALL PASS (54 checks, 0 skipped) | PASS ALL PASS (54 checks, 0 skipped) | PASS ALL PASS (54 checks, 0 skipped) |
| `test_sim_run_profile` | 37 | 37 | 37 |
| `test_terminal_doors_no_terminal_said_2159` | 14 | 25 | 27 |
| `test_wait_marks_same_window_1963` | 3 | 15 | 15 |
| `test_client_switch_that_does_not_arrive_2376` | 42 | 44 | 46 |
| `test_key_mark_own_window_2078` | 0 | 36 | 36 |
| `test_netlist_holds_window_1924` | 17 | 133 | 133 |
| `test_startup_quiz` | 866 | 951 | 951 |
| `test_selflog_grep_guard` | 394 | 394 | 398 |
| `test_home_isolation` | 123 | 123 | 123 |
| `test_issue_stamp` | 102 | 102 | 102 |
| `test_registered_banner_1626` | 10 | 10 | 10 |
| `test_ase_simchoice_1395` | 31 | 31 | 31 |
| `test_no_untitled_litter` | 30 | 31 | 31 |
| `test_fluid_capture_1817` | PASS ALL PASS | PASS ALL PASS | PASS ALL PASS |
| `test_opa_engine` | 321 | 320 | 320 |
| `test_run_says_stale_netlist_1969` | 7 | 16 | 16 |
| `test_notice_in_log_and_status_field_1970` | 3 | 11 | 11 |
| `test_edited_sheets_say_it_1950` | 12 | 33 | 33 |
| `test_netlist_lacks_said_at_run_end_2011` | 4 | 15 | 15 |
| `test_ase_log_last_line_names_the_door_2014` | 4 | 13 | 13 |
| `test_ase_core` | 699 | 699 | 699 |

`skip:` lines of the other suites, read in `out/fam2/`: rows that need a display (on
`--nogui`), rows that need the session log (off `--logdir`), the rows `DP` of `test_ase_core`
("the rows DZ ran on an ngspice whose reset is safe already") and one row that reads a
line where there is no window system. None is of this item's making.

## Rows and sentences that held the opposite

Searched: `/usr/bin/grep -rln` over `tests/` for `info body simulate`, `P_body ::simulate`,
`set waitmark`, `relay_sim_case_collisions`, `set_simulate_button [list`, `execute(callback`,
`simulate_from_button`, `get semaphore`; over `doc/claude/issues/` for `simulate_from_button`,
`execute(callback`, `Simulate` with `callback`. Found: row `CS148` of
`test_netlist_case_collision` (the body of `simulate` holds the relay: still true); the
quiz proofs over `simulate` (still true). No row and no sentence holds the opposite. No
open issue keeps the subject for the user (`owed.sh show` read: nothing on it).

## Join

- `src/xschem.tcl`: two hunks inside `simulate` (the mark of a wait in the foreground is
  taken before the step is made, and the step is made by `simulate_callback_step`; one
  `catch {set tctx::<window>_simulate_press ...}` beside the two notes of issue 2308) and
  one block of new procs directly behind `simulate`, before the comment that begins "RELAY
  THE SIMULATOR'S OWN CASE-COLLISION LINE". No other proc is touched. An item that changes
  `simulate` meets the first two hunks; an item that changes `execute_fileevent` meets
  nothing of this one.
- `src/scheduler.c`: the `semaphore` key of `xschem get` (in `xschem_cmds_g`), eleven
  lines in front of the line that answers the current window's count. With no name given
  the answer is what it was. An item that needs to know whether ANOTHER window is in the
  middle of a command can ask the same key.
- `tests/run_regression.tcl`: one line in each list, behind the line of
  `test_client_switch_that_does_not_arrive_2376`.
- `src/startup_quiz_bank.tcl`: one entry in front of the comment of issue 2376's entry.
- `doc/claude/issues/NUMBERING.md`: one line under the line of 2384; the line of the next
  free number is not touched.
- `doc/claude/TEST_LESSONS.md`: one section in front of the section of issue 2389.
- With issue 2379 (the echo of a line typed in the Command window ends with the sheet's
  name where a second window is open): no row of this suite types a line into the Command
  window, and the pane is read only for the lines the program writes itself (`t_heard`
  keeps the lines that hold "were not run"), so the rows are the same before and after
  that join. A `simulate_from_button <commands>` typed there notes as the window of the
  press the window that is current when `simulate` runs, whichever window that line is
  carried out in.
- The names `simulate_callback_*` and `::simulate_callback_press` are new; `/usr/bin/grep -rn
  'simulate_callback' src/ tests/` on the base finds none.

## Decisions that are the user's

What a designer would notice and the answer card does not settle; each is built the way
named first, and the other way is one line away.

1. **A way down counts as the sheet of the press.** The window still shows that sheet at
   its top level, so the commands run there, one level down (row `N6`; as before the
   change). The other way: not run unless the window is at the level of the press.
2. **With tabs alone, a line the commands write into the session log is carried out in the
   tab in front when the log is given again.** The session itself is right (`p_tabslog`:
   `{.drw: 3} {.x1.drw: 0}`; the log given again: `{.drw: 0} {.x1.drw: 3}`). The log's
   writer puts a window's line in front of a line of work only where a window of its own
   exists; curing it is the writer's (the line for the window in front, issue 2232's open
   points), which this batch leaves alone. With a window of its own the log is right (row
   `L2`). Commands that write a netlist write none when the log is given again (issue
   2298), so the usual commands of `src/xschemrc` are not touched by it.
3. **"Is busy" is read as: cannot be gone to.** With the window of the press current and a
   dialog of it open, the commands run as they did (the run's end always ran under an
   open dialog). The other way, not run and said, would take away what works today in
   the one-window case.
4. **A Save as during the run counts as the sheet of the press** (row `K1`), with a
   display and a simulator that is listed in the window's run note; with a simulator in a
   terminal window the note does not follow the new name and the sentence is said (`K3`).
5. **Commands that make a third window current keep it** (row `A7`), as with one window.
6. **The way out the sentence names**: press Simulate there once more, or give the commands
   by hand, and for the results `Waves > Load first analysis found` (left out in Cadence
   mode, where that entry is turned off).
7. **A `return` in the commands now ends the commands only.** Before, it cut the run's end
   short as a raise does (`p_fgraise`: the window of a foreground simulator went on
   waiting, and nothing was said).

## Met beside the item

1. **Commands that raise, with a simulator in the foreground: its window waits for ever**
   (older; on this item's road, not made by it). `p_fgraise.tcl` on the landed code:
   `simulate did not come back`, the record `execute(pipe,<id>)` left, the background error
   said. `execute_fileevent` carries the step out with `uplevel #0` in the middle of its
   own end; what the step raises leaves the rest undone. A cure of about five lines there
   (carry the end out, raise afterwards) touches the end of every run, ASE-L's too: not
   built here. The issue file names it as Open 4.
2. **The first example of `src/xschemrc` names a widget that is not there**:
   `.menubar.simulate configure ...` (`winfo exists .menubar.simulate` answers 0;
   `.menubar` is a menu). Older, not cured.
3. **`xschem simulate <commands>` takes one word**: the word is spliced into the Tcl call
   unquoted, so only the name of a proc works (row `N4` holds that form). Older, not cured.

## Files changed (`git status --short` before the commit)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/NUMBERING.md
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2377-what-follows-a-simulate-runs-in-the-window-that-asked.md
?? doc/claude/left_1915_batch/receipts/R15-B10c-fix.md
?? tests/headless/test_simulate_callback_in_its_own_window_2377.tcl
```

## Quiz

`simulate-callback-runs-in-its-own-window`, topic `Separate windows` (five of six with it).

## What is left

- Not driven: a real simulator (the stand-in only); `tabbed_interface 0`; the commands
  typed by keys in the Command window; the `Ctrl+T` key itself; the place of the sentence
  in the status line at 1366x768; a real Waveforms window (windows marked as one only); a
  second ASE-L session beside the press.
- Not measured: the time of the two switches on a large sheet. The switch to the window
  of the press draws nothing; the way back to a tab draws that tab once.
- The manual's line for `xschem get semaphore` (`doc/xschem_man/developer_info.html`) is
  not changed.
- Open points 1 to 4 of the issue file.

## Repair pass (after the second reader, 26 December 2026)

The reader's report: `/home/analog/gbs15/driver/read15_B10c.md` (1 high, 1 medium, 3 low).
Each finding was reproduced in this copy at `0301f7444` before anything was changed: the
new and the turned rows were written first and run on the unrepaired product
(`/home/analog/gbs15/R15/B10/c/repair/out/red0_*.txt`), and on the landed code
(`before0_*.txt`).

**Procs changed in this pass**: `execute_fileevent`, `simulate_callback_step`,
`simulate_callback_own` (its first parameter is the window's number, no longer its name),
`simulate_callback_not_run` (the short form), `xschem::short_say` (`src/ciw.tcl`: the option
`-tail`, and the test for a held short form). **Added**: `simulate_callback_window`.
**C**: the comment of the key `semaphore` of `xschem get` (no code); the manual's line
(`doc/xschem_man/developer_info.html`).

### The first tab or window closed while the run of the second is under way (the reader's F1, high)

Reproduced (rows `S1`, `S2` on `0301f7444`): Simulate with commands in the second tab, the
first tab closed by File > `Close schematic`: `xschem windows` shows `.drw sheetB.sch` with
the number of the press, nothing was run, and the pane said `the window that started it is
closed`. The same with the tabs turned off and the main window's sheet closed. On the landed
code both rows are green (the commands run on sheetB).
Cause: `simulate_callback_own` looked for the window of the press by the NAME it had at the
press. The close of the first tab or window gives the first place to a sheet that is left
(`swap_tabs()`, `swap_windows()`, `src/xinit.c`): the name is gone, the sheet and its run
live on under the first name.
Changed: `simulate_callback_step` notes the window's own number (the sixth field of `xschem
windows`: never given again, and it stays with the sheet across that swap);
`simulate_callback_window` answers the name the window with that number has now, or nothing:
closed. The name of the press is no longer carried. A tab made later at the place of a
closed one has another number: it is not the window of the press, whatever it shows (rows
`S4`, `S5`: on `0301f7444` the first said "shows another sheet now" and the second RAN the
commands in the new tab). The test for a Waveforms window at the place is taken out: the
number says it (row `R9` stays green).

### Commands that raise (the builder's F1 of the first pass, ruled into this item)

Reproduced (rows `N5`, `N11` on `0301f7444` and on the landed code): the run's records stay
(`execute(pipe,<id>)`, its text, its step), and a press with the simulator in the foreground
comes back only by the row's own timer.
Changed, in `execute_fileevent`: the step is caught, the end is carried out as after a step
that raised nothing (the `unset` lines, the list of processes), then what the step raised is
raised with its own options (`return -options`): a background error, as it was. A `return`
in a step ends the step and the end is carried out; a `break` or `continue` in a step is the
error it was.
The reach, read before the change: two setters of `execute(callback)` in `src/` (`simulate`,
and `ase::run_deck` with `ase::run_done`). Every reader of `execute(pipe,<id>)` takes the
record for "the run is alive" (`execute_wait`, the two waits of `simulate`, the stop of a
run, the list of runs, the sweep of what ends with xschem; ASE-L's run lock, whose own
comment says "its absence means the run is over HOWEVER it ended", `ase::wait`, the campaign,
the run entries of `ase::ui`). None relies on the record being left behind.
Row `N5` is TURNED: it pinned the record that was left behind; it now holds that the records
are taken away and the error is still shown.

### Rows and mutants of this pass

| row | what it holds | `0301f7444` | landed code | red under |
|---|---|---|---|---|
| `S1` | tabs: the first tab closed while the second tab's simulator runs: the commands run on the sheet of the press | red | green | r01 |
| `S2` | two windows, the tabs turned off, the main window's sheet closed: the same | red | green | r01 |
| `S3` | the control: the tab of the press itself closed: the sentence, as before | green | red (no sentence there) | r02 |
| `S4` | a tab at the place of the closed one, showing another sheet: closed | red | red | r01, r02 |
| `S5` | the same sheet opened again at the place: closed stays closed | red | red | r01, r02 |
| `N5` (turned) | commands that raise: the error shown, the run's records taken away | red | red | r03, r04 |
| `N11` | the foreground press with commands that raise comes back by itself | red | red | r03, r04 |
| `N15` | a step handed to `execute` by another caller (the way a run of ASE-L hands its own) that raises: the same end | (red on the landed code, whose `execute_fileevent` is the one of `0301f7444`) | red | r03, r04 |
| `N12` | a `return` in the commands ends the commands; the foreground press comes back | green | red | r05 |
| `N13` | the documented shape: bare `$execute(...)` and a bare variable of the caller's, at level 0 | green | green | r06 (the reader's) |
| `N14` | the order: mark, relay, commands | green | green | r07 (the reader's) |
| `R2`, `R7` (turned) | the short form: what was not run first, the sheet's name last | red | red | r08, r09 |
| `R10` | a held short form with words behind it gives way to a later one | green (no words behind the form there) | red (no sentence there) | r10 |

Mutants of this pass (`/home/analog/gbs15/R15/B10/c/repair/mut/`, made in memory, display
arm, verdicts in `repair/out/mutants.txt`); each is red, in the rows named:

| mutant | red rows |
|---|---|
| r01 the window of the press found by the name of its place | R9 S1 S2 S4 S5 |
| r02 a closed window of the press not asked for (the commands run in the current window) | R1 R9 S3 S4 S5 |
| r03 the step of the run's end not caught (the line as it was) | N5 N11 N15 |
| r04 what the step raised is not raised | N5 N11 N15 A6 |
| r05 the two places as they were (the commands typed into the step, the step not caught) | N12 and 32 more |
| r06 the reader's: the commands carried out in the proc's scope (`eval`) | N13 |
| r07 the reader's: the caller's step before the mark and the relay | N14 |
| r08 the sheet's name not put behind the short form | R2 R7 |
| r09 the short form not said | R2 R7 |
| r10 a held short form with words behind it does not give way | R10 |

The eighteen mutants of the first pass on the repaired product: fifteen are red in the rows
they were red in (m01 to m10, m12, m13, m15, m16, m18; rows added since are theirs where
they belong, none lost); three say `MUTANT DID NOT APPLY`, because the line each swapped is
gone: m11 (open not asked: now r02), m14 (the short form dropped: now r09), m17 (a Waveforms
window at the place: the number says it now, r01 and r02 hold row `R9`).
`N12` (a `return`) is held twice, by the step being a proc's call and by the catch in
`execute_fileevent`: no single change turns it red; r05 does, and so does the landed code.

### The short form (the reader's F4)

`Simulate: the commands to follow were not run; see the Command window ('sheetB.sch')`.
`xschem::short_say` takes `-tail <words>`: they stand behind `; see the Command window`.
Measured on a private display at 1366x768 (`repair/p/p_width.tcl`): the main window at its
own width is 1110 px, the status label 677 px (673 for text); the message needs 532 px;
with `('sheetA.sch')` 631 px, whole; with the tree's longest example cell name
(`intuitive_interface_cheatsheet.sch`) 796 px, shown as `... see the Command window
('intuitive_interface`. The Command window's sentence is not changed.

### Runs of this pass

Every start through `run_suites.sh`, `AUDIT_DISPLAY=private`, behind the guard and the lock,
one at a time. Checks per arm (`--nogui` / display / `--logdir`); every run `ALL PASS` unless
said:

| what | `--nogui` | display | `--logdir` |
|---|---|---|---|
| this suite on `0301f7444`, the new rows written first | 2 red of 14 (`N5 N11`) | 8 red of 45 (`N5 N11 R2 R7 S1 S2 S4 S5`) | the same 8 of 47 |
| this suite on the landed code (`5c4b0a0c4`), the last suite | red: `N5 N11 N12 N15` and `N7 N8 N9` | (before `N15`: 34 red of 45; `S1 S2 N13 N14` green) | not run |
| this suite, repaired | 15 | 47 | 49 |
| `test_ase_core` before / after | 699 / 699 | 699 / 699 | 699 / 699 |
| `test_ase_campaign_gui_1464` before / after | 78 / 78 | 164 / 164 | 164 / 164 |
| `test_viewjob_silence` before / after | skips itself (needs Tk) | 31 / 31 | 31 / 31 |
| `test_netlist_case_collision` before / after | 40 / 40 | 41 / 41 | 41 / 41 |

The suites that name `xschem::short_say`, the first pass's family and the fences, on the
repaired product (32 suites, 96 runs, none red, none timed out):

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_same_cell_refusal_where_you_look_2348` | 6 | 34 | 35 |
| `test_short_line_where_you_look_2321` | 7 | 40 | 38 |
| `test_through_wire_stays_and_far_label_stays_2394` | 390 | 398 | 400 |
| `test_ctrl_w_asks_while_simulate_runs_2308` | 3 | 33 | 36 |
| `test_toolbar_own_window_2375` | 2 | 28 | 30 |
| `test_terminal_several_words_and_end_step_2216` | 7 | 14 | 14 |
| `test_terminal_setting_unread_says_one_sentence_2215` | 10 | 13 | 15 |
| `test_simulate_no_terminal_said_2061` | 26 | 28 | 30 |
| `test_working_folder_put_back_2160` | 14 | 18 | 18 |
| `test_replay_holds_editor_simulate_and_netlist_2298` | 2 | 13 | 13 |
| `test_quit_asks_again_1998` | 11 | 34 | 34 |
| `test_sim_plain_run` | PASS ALL PASS (54 checks, 0 skipped) | PASS ALL PASS (54 checks, 0 skipped) | PASS ALL PASS (54 checks, 0 skipped) |
| `test_sim_run_profile` | 37 | 37 | 37 |
| `test_terminal_doors_no_terminal_said_2159` | 14 | 25 | 27 |
| `test_wait_marks_same_window_1963` | 3 | 15 | 15 |
| `test_client_switch_that_does_not_arrive_2376` | 42 | 44 | 46 |
| `test_key_mark_own_window_2078` | 0 | 36 | 36 |
| `test_netlist_holds_window_1924` | 17 | 133 | 133 |
| `test_startup_quiz` | 866 | 951 | 951 |
| `test_selflog_grep_guard` | 394 | 394 | 398 |
| `test_home_isolation` | 123 | 123 | 123 |
| `test_issue_stamp` | 102 | 102 | 102 |
| `test_registered_banner_1626` | 10 | 10 | 10 |
| `test_ase_simchoice_1395` | 31 | 31 | 31 |
| `test_no_untitled_litter` | 30 | 31 | 31 |
| `test_fluid_capture_1817` | PASS ALL PASS | PASS ALL PASS | PASS ALL PASS |
| `test_opa_engine` | 321 | 320 | 320 |
| `test_run_says_stale_netlist_1969` | 7 | 16 | 16 |
| `test_notice_in_log_and_status_field_1970` | 3 | 11 | 11 |
| `test_edited_sheets_say_it_1950` | 12 | 33 | 33 |
| `test_netlist_lacks_said_at_run_end_2011` | 4 | 15 | 15 |
| `test_ase_log_last_line_names_the_door_2014` | 4 | 13 | 13 |

`skip:` lines of this suite: `--nogui` `A1-2377 to L2-2377` (no second window is made: the
rows `S` are in that range); display `L1-2377 L2-2377` (no session log); `--logdir` none.
The 41 registered suites that name `xschem get semaphore` were not run for this pass: that
branch got a comment, no code; six of them are in the table above.

### Join, added by this pass

- `src/xschem.tcl`: `execute_fileevent` (two hunks: the step caught; one line at its end).
  An item that changes the end of a run meets them.
- `src/ciw.tcl`: `xschem::short_say` (one arm of its options, one pattern, two lines of its
  header). Issue 2379's item changes `ciw_exec` and `ciw_line_target` in the same file:
  other procs.
- `src/scheduler.c`: the comment on the line of the key `semaphore` (no code);
  `doc/xschem_man/developer_info.html`: that key's line.
- The step is now `simulate_callback_own <number> <sheet> <press> <mark> <commands>`.

### Decisions that are the user's, added by this pass

1. **Closed stays closed, also for the same sheet opened again at the place** (row `S5`).
   At `0301f7444` the commands ran in such a tab. The other way: run where exactly one
   window shows the sheet of the press.
2. **The words of the short form**: `the commands to follow were not run`, the name in
   brackets at the end.

### What is left after this pass

- Not repaired, as ruled (older): after the first tab is closed the Simulate mark of the
  run whose sheet moved is given to the name the window had at the press; `xschem simulate
  <commands>` splices its word unquoted.
- Not driven: a File > `Save as` and a close of the first tab during one run; the short
  form with the user's own settings and fonts (stock settings measured); a raising
  `ase::run_done` in a real ASE-L run (its suites are green; no row makes it raise).
- No new tip-of-the-day question: the one of the first pass is still true and its proof
  still holds (the sentence it quotes is not changed).

## Last small pass (after the closing read, 26 December 2026)

The closing read: `/home/analog/gbs15/driver/close15_B10c.md` (1 high by the frame's letter, 2
low). Three things, and nothing else.

**Changed in this pass**: `simulate` (where the notes of a press are written),
`simulate_callback_own` (where they are read and taken away), `simulate_callback_not_run` (the
words where the sheet of the press is open again), `save_schematic()` (`src/save.c`: where a
save under another name renames the note). No proc added.

### A save under another name AND the first tab or window closed during one run (the reader's F1)

Reproduced first, in this copy at `9adc7dd47` (rows `S6` to `S9`, written first:
`/home/analog/gbs15/R15/B10/c/last/out/red0_*.txt`): tabs and two windows, both orders: one
window is left, it has the number of the press and shows the sheet of the press under its new
name; nothing was run, and the pane said `the window that started it shows another sheet now
('renamedS6.sch'). Bring 'pressS6.sch' back into a window ...`.
Cause: the window is found by its number since the pass before, but the two notes of a press
(which press, which sheet) were kept under the window's NAME (`tctx::<name>_simulate_press`,
and issue 2308's `tctx::<name>_simulate_sheet`, which a save renames only for a run that the
window's name still holds).
Changed: the two notes of a press that has commands to follow are kept by the window's own
number, `simulate_callback_note(<number>,press)` and `(<number>,sheet)`:
- written by `simulate` beside issue 2308's notes (with a display, after a start that
  worked; not for a simulator in a terminal window, for whose run no save renames a note:
  row `K3` is as it was);
- renamed by `save_schematic()`: asked before the name changes whether the note of this
  window's number names the sheet the window shows at its top level; after a save that
  worked the note is given the new name;
- read and TAKEN AWAY by the step of that press at the run's end (`simulate_callback_own`,
  its first lines: before the window is looked for, so also where the window of the press
  is closed);
- the note `tctx::<name>_simulate_press` is no longer written: nothing of this issue is
  kept under a window's name. Issue 2308's own notes and the Simulate mark are not touched.
No note is left behind: row `S10` reads both kinds after every run of the suite has ended.

### What the commands raised keeps its own record (the reader's F2)

Row `N16`: the commands call a proc that raises with a code; the row reads the error's code
and that the trace names that proc. The reader's mutant (the same swap, `last/mut/l06_plain`)
turns it red.

### The words where the sheet of the press is open again (the reader's F3)

`... the window that started it is closed. 'sheetC.sch' is open in another window now: press
Simulate there once more, or give there by hand the commands that were to follow ...` (where
some window shows the sheet of the press at its top level; else `Open 'sheetC.sch' again,
then ...` as before). Row `S5` follows and holds that `Open ... again` is not said there.
The quiz proof quotes `the window that started it is closed`: not changed.

### Rows, mutants, runs

| row | what it holds | on `9adc7dd47` | red under |
|---|---|---|---|
| `S6` to `S9` | a save under another name and the first tab (window's sheet) closed in one run, both orders, tabs and two windows: the commands run on the sheet under its new name, its netlist alone is written | red | l01, l05 |
| `S10` | no note of a press is left behind, by number or by name | red (three notes by name) | l01, l02 |
| `N16` | the raised error's code and trace | green | l06 (the reader's) |
| `S5` (turned) | the same sheet opened again at the place: closed, and where the sheet is | red (the words) | l04 |
| controls | `K1` (a save alone), `S1` (a close alone), `K3` (a simulator in a terminal window), `R1` and `S3` (the window of the press closed) | green | `K1`: l01, l05; `K3`: l03 |

Mutants (`/home/analog/gbs15/R15/B10/c/last/mut/`, in memory, display arm): l01 the note not
read under the window's number: `K1 S6 S7 S8 S9 S10`; l02 the notes not taken away: `S10`;
l03 the notes written for a simulator in a terminal window too: `K3`; l04 the words not said:
`S5`; l05 the notes kept where the save does not look: `K1 S6 S7 S8 S9`; l06 the reader's
`mut_plain`: `N16`.

The closing reader's probes `c1.tcl` and `c1r.tcl`, as they stand, through its own runner
(the user's settings, real clicks and keys, a private display): the four lines read
`seen={{.drw renamed_savea.sch lvl=0 ec=0 btn=#888888 sem=0}}` and `renamed_close.sch`, tabs
and two windows, as on the landed code; every other line of the two records is the line of
the reader's record at `9adc7dd47` (`last/out/L1t.pa.txt`, `L1rw.pa.txt`).

Suites, each alone through `run_suites.sh`: this suite `--nogui` 16, display 53, `--logdir`
55, ALL PASS; `test_ase_core` (`--nogui`) 699; display arm: `test_ase_campaign_gui_1464` 164,
`test_viewjob_silence` 31, `test_netlist_case_collision` 41,
`test_same_cell_refusal_where_you_look_2348` 34, `test_short_line_where_you_look_2321` 40,
`test_through_wire_stays_and_far_label_stays_2394` 398;
`test_ctrl_w_asks_while_simulate_runs_2308` (the save's neighbour) 3 / 33 / 36;
`test_startup_quiz` 866, `test_issue_stamp` 102 (`--nogui`). No other registered suite names
`simulate_callback_own` or the notes' variables.

### What is left after this pass

- Not touched, as ruled (older, the same root): the Simulate mark and issue 2308's notes are
  kept by the window's name.
- Without a display no note is written (as before): a Save as during the run reads there as
  another sheet.
