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
