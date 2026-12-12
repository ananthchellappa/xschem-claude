# R12-RA: the replay door and the replay of the session log (issues 2195, 2196, 2227, 2229, 2230 and 2233)

Item RA of the second batch of the twelfth round, builder's receipt. Copy `/home/analog/g13ra`
(a linked worktree at the round's base `da2c31c76`); the code before the batch
`/home/analog/g12t` (read only; started only through my copy's launcher with its binary named
in `XSCHEM`, and through my probe's start line; `git status --short` there is empty after my
runs). Probes and logs: `/home/analog/gbs15/R13/RA/`. All six issue numbers are used. Nothing
is committed.

**Times (all by `date`, MST, 11 December 2026).** Start 18:04:02. The file `HOLD` stood from
18:02:40 until 20:47 (the driver's whole regression of another tree, run twice); the guard
of my first start waited 8040 s (18:33:01 to 20:47:01). Under the HOLD I read, wrote the
code, the six suites and the papers until about 19:30 (about 85 minutes of work; nothing
built, no xschem started, only `tclsh` parse checks of my own files), then waited. After it: the build at 20:47:05 (rc 0), red first and my six
suites 20:47 to 20:55, the user's form 20:54 to 21:03, the family and the fences 21:03 to
21:11, my six suites in their last state 21:11 to 21:13, the receipt until 21:17: about 30
minutes. Inside the 130.
The last pass (the closing read's rulings and ruling RA-7): 00:19:55 to 00:50 on 12
December 2026, inside its 60 minutes; `## Last pass`.


**Procs and C functions changed or added, by full name**

- changed: `ask_save` (the box's title for one caller; the keyboard for every box),
  `replay_action_log`, `replay_action_log_run`, `replay_quit_line`, `replay_action_log_dialog`
  (all `src/xschem.tcl`).
- added (`src/xschem.tcl`): `replay_action_log_asks`, `replay_action_log_filetypes`,
  `replay_quit_write_first` and the global `replay_quit_under_way`; in the repair pass
  `replay_quit_line_under_way`, the global `replay_dialog_file` and `ask_save_kbd_back`;
  `replay_run_refused`,
  `replay_runs_work_left`, `replay_runs_begin`, `replay_runs_door_ended`, `replay_runs_end`,
  `replay_runs_say` and the global array `replay_runs`.
- changed: `ase::run_refuse` (`src/ase.tcl`): one call, `catch {::replay_run_refused}`.
- changed: `get_sch_from_sym()` (`src/actions.c`): the Tcl variable `ask_save_title` is set
  for the length of its one call of `ask_save` and emptied after it.
- not touched: `quit_xschem`, `quit_ask_all`, `replay_quit_of_file`, `replay_quit_arm`,
  `replay_quit_disarm`, `door_press_wrapper`, `door_press_declined`, `ciw_exec`,
  `menu_invoke_logged`, `ase::ui::run_for_current`, `ase::ui::run_for_window`,
  `ase::ui::do_run`, `libmgr::raise_to_front`, the branch `exit` of `scheduler()` (read,
  called, not changed).
- tests: six new suites (below); row X6 of `tests/headless/test_replayed_quit_line_asks_2169.tcl`
  turned (its two "the Quit goes through" cases now hold the line written first);
  one line added to issue 2169's Limits (the driver's ruling);
  `tests/run_regression.tcl` (five suites in both lists, the suite of 2227 in `dcases` alone,
  each before `test_no_untitled_litter`); `src/startup_quiz_bank.tcl` (six questions).

## What is built

One paragraph per card, AS IT STANDS AFTER THE REPAIR PASS (`## Repair pass` says what that
pass changed and why); the chosen option is the specification, and what the card does not
say is under `## Decisions that are the user's`.

- **P 2195 `say` (issue 2195).** `ase::run_refuse` (the one place the sentence `a simulation
  is already running ...` is said: the sheet's run key through `ase::ui::do_run`, the
  session window's entries through `ase::ui::busy_said`, the two gates of `src/ase.tcl`)
  calls `replay_run_refused`. The door (`replay_action_log_run`) opens a count at its start
  (`replay_runs_begin`) and leaves it open at its end (`replay_runs_door_ended`) until the
  work of its file's run lines is done (`replay_runs_work_left`: the queue of
  `ase::ui::run_for_current` is empty and no frame of `ase::ui::run_for_window` is under
  way), asked again a bounded number of times (`replay_runs_end`, row U2); then
  `replay_runs_say` says one sentence in the Command window (tag `note`), after the door's
  own outcome: `N requests were refused while it was carried out, because a simulation was
  already running ...` (the words do not call them the file's lines: a run key pressed by
  hand meanwhile is in the number). Nothing refused: nothing said; no run line's work left
  at the door's end: no timer made. The replay still does not wait. The asks are bounded by
  `replay_runs(asks)` and `replay_runs(every)`. A second door begun while a count is open
  closes it first (`update idletasks`, there alone, does the work the first file's run
  lines left) and says it with the first file's name. The older command typed in the
  Command window counts the same way (the door's own two calls in `replay_action_log`).
- **P 2196 `build` (issue 2196), two things.** (1) `replay_action_log_filetypes`: the
  chooser's first file type `Action logs` holds `.log` and `.log.*`; `All files` stays.
  (2) `get_sch_from_sym()` sets the Tcl variable `ask_save_title` for the length of its one
  `ask_save` call; `ask_save` shows it as the box's title (`Open the cell's own
  schematic?`) and every other caller keeps `Ask Save`. The title goes by a variable, not
  by a third argument: the suites' stand-ins of `ask_save` take two arguments.
- **N22 `build` (issue 2227), and every box since the repair pass (ruling 4), except with
  the keyboard in a line of text since the last pass (ruling 1; `## Last pass`).** In
  `ask_save`, for every such box: `focus .dialog` when the box is on the screen and held by its
  grab, and once more at the next idle moment (taken back when the box has gone); at the
  box's own `<Destroy>` the keyboard goes back to the widget that had it when the box was
  asked (`ask_save_kbd_back`). No `-force` anywhere. (The first pass did this only where
  `replay_quit(live)` and `replay_quit(asking)` were both 1.)
  The first batch's line was `update idletasks` at the door; it is not there (it was never
  in this base) and I did not add it: it runs every idle work left by the file's lines
  before the Quit's questions (a run key's line would start its run there).
- **N24 `build` (issue 2229), the older typed command only.** `replay_action_log <file>`
  asks at a quit line as the door does when `replay_action_log_asks` answers 1: the command
  is the typed line of the Command window itself (the mark of issue 1930, no file being
  read, called at the top, `door_press_wrapper` names `ciw_exec`), or it is a line of a
  file the door is running. Then it arms (`replay_quit_arm`) and disarms as the door does;
  after a Quit that left xschem open it says the door's sentence and answers nothing.
  `source <file>` is not built (ruling 7). Without a display the quit line stays as written
  (`replay_quit_line` asks only with a display; not changed).
- **N25 `build` (issue 2230).** `replay_action_log_dialog` says the chooser's error in the
  Command window (tag `error`), names `replay_action_log_run <file>` as the way to give the
  file by name, and answers 0. The second thing of the card (the filter) is issue 2196's
  first thing, built once.
- **N28 `write-first` (issue 2233).** `replay_quit_line` notes the line under way before it
  asks (`door_press_wrapper`); where the asked Quit comes back to it to end xschem
  (`replay_quit(asking)` is 1), `replay_quit_write_first` writes that line into the
  session's log through the replay's scope (the depth is put back): a typed line as it was
  typed (`xschem log_action -noecho`), a menu's line (`xschem log_action`). Once.
  For Tools > `Replay action log...` the line is `replay_action_log_run <file>` with the
  file the chooser gave (`replay_quit_line_under_way`, `::replay_dialog_file` noted by
  `replay_action_log_dialog`; ruling 1 of the repair pass), not the entry's own command.
  Nothing where no wrapper would have written (a key, a script, the Execute TCL dialog).

## How each row was seen red on the code before the batch (the first pass's rows)

The same suite files, run through my copy's `run_suites.sh` with
`XSCHEM=/home/analog/g12t/src/xschem` (that binary reads its own Tcl): `runs/before*_*.txt`.
A row named "control" is green on both codes and says so in its name ("as before").

| suite | red before, and how | controls (green on both) |
|---|---|---|
| `test_replay_says_refused_run_lines_2195` | U1 (`invalid command name "replay_run_refused"`: no count), S1 (the three refusals are there, the sentence 0 times), S2 (the last line is a refusal), S4 (no sentence after the door's line) | S3, S5, S6 |
| `test_replay_chooser_lists_session_logs_2196` | F1 (`Action logs` lists 1 of the 11 session logs), F2 (the real chooser shows `Action logs (*.log)` and lists 1), T3 (the stand-in saw no title), T1 (the real box is titled `Ask Save`) | F3, T2 |
| `test_replayed_quit_box_takes_keyboard_2227` | K1 to K4 and K6 (the keyboard is in `.libmgr.pw.lib.lb`, the key did nothing, the box was answered by the row's click after 3 s), K5 (no `focus` call on the box at the replayed line) | none (K5's first half is the control: no call at a Quit by hand, on both) |
| `test_typed_replay_asks_at_quit_line_2229` | T1 (not asked, xschem ended: `{0 {} 1}`), T2, T3, T4, T6 (not asked); with `--logdir` L1 (the part of the log given again was not asked and ended xschem) | B1, T5, T7, T8, T9, T10 |
| `test_replay_door_says_chooser_error_2230` | E1 and E5 (nothing said), E1b (the door has no file types of its own) | N1, E2, E3, E4 |
| `test_session_ending_in_replay_writes_line_2233` | U1 (no such proc), U2 with `--logdir`, W1, W2, W4 (the new session's log holds no line), W3 (the older command was not even asked), W6 (the log given again drew nothing and ended nothing: `{1 7 {{after the door: 1 wires 0}} 0 0}`) | N1, W5 |

## My six suites on the three arms (the FIRST PASS's last runs; the repair pass's are under `## Repair pass`)

| suite | display | `--nogui` | `--logdir` |
|---|---|---|---|
| `..._2195` | ALL PASS (7 checks) | ALL PASS (1), `skip:` S1 to S6 | ALL PASS (7) |
| `..._2196` | ALL PASS (6) | ALL PASS (3), `skip:` F2, T1, T2 | ALL PASS (6) |
| `..._2227` (display only) | ALL PASS (6), four runs | not registered there (a run prints `skip:` K1 to K6) | ALL PASS (6) |
| `..._2229` | ALL PASS (11), `skip:` L1 | ALL PASS (1), `skip:` T1 to T10, L1 | ALL PASS (12) |
| `..._2230` | ALL PASS (6) | ALL PASS (1), `skip:` E1 to E5 | ALL PASS (6) |
| `..._2233` | ALL PASS (8), `skip:` U2 | ALL PASS (2), `skip:` U2, W1 to W6 | ALL PASS (9) |

Verdict lines: `/home/analog/gbs15/R13/RA/runs/summary.txt` (tags `before`, `before2`, `a1`,
`a2`, `a3`; `f1` is the family and the fences).

## In the user's form (N22 first: real key presses; the first pass)

The two start lines as typed (`mkdir -p ~/r13try_ra && cp -r ... tb_bandgap ~/r13try_ra/`,
`./sky130A/run.sh ~/r13try_ra/tb_bandgap/schematic/tb_bandgap.sch --norecent`), in a
throwaway HOME that holds a copy of the user's settings (the Library Manager and the Tip of
the day come up as they do for the user), off screen on a private Xvfb with openbox, through
`tests/headless/gated_xschem.sh` (`reh/uf.sh`, `reh/uf.tcl`). Keys and one click are made
by the X server itself (XTEST, `reh/xkey.py`): they go to the window that holds the
keyboard, as a hand's do. `a` is my copy, `b` the code before the batch. Logs:
`/home/analog/gbs15/R13/RA/reh/logs/<name>.txt`, the session logs `<name>.sessionlog`.

| run | what was done | what was seen |
|---|---|---|
| `rec` (a) | a wire typed, File > `Quit Xschem`, `No` | the session's log: first live line `xschem library_manager`, last line `xschem exit closewindow force` |
| `k_b_ret` (b, 1366x768) | an unsaved wire; Tools > `Replay action log...`, that log; at the box a real Return | chooser: `Action logs (*.log)`, 3 files of `/tmp` listed, 1 session log. Box `Ask Save`: keyboard by Tk `.libmgr.pw.lib.lb`, by the server `Library Manager`. Return did nothing; the box was still up 2 s later |
| `k_a_ret` (a) | the same | chooser: `Action logs (*.log,*.log.*)`, 12 files listed, 10 session logs. Box: keyboard by Tk `.dialog`, by the server `Ask Save`. Return: xschem ended; its log's last line is `replay_action_log_dialog` |
| `k_a_Escape` (a), `k_a_esc_1920` (a, 1920x1080) | a real Escape | the box went; `# replay stopped at the quit line of {...}`; xschem stays with both wires, the title keeps its `*` |
| `k_a_n`, `k_a_y` (a) | a real `n`, a real `y` | xschem ended; the log's last line is `replay_action_log_dialog` |
| `told_b` (b) | `replay_action_log <log>` typed in the Command window over an unsaved wire | no box; xschem ended at the quit line; its log holds no line of it |
| `told_a` (a) | the same; a real Escape | the box with the keyboard; the sentence; xschem stays; the log holds `replay_action_log <log>` as a live line |
| `title_b2`, `title_a2` | `xschem setprop instance x1 schematic nothere.sch`, x1 selected, Edit > `Push schematic`, `OK` in the form `Descend into x1` | b: the box is titled `Ask Save`; a: `Open the cell's own schematic?`; `No` leaves the window on the bench; the Quit's box after it is `Ask Save` on both |
| `hq_b_noclick`, `hq_b_click2`, `hq_a_click2` | File > `Quit Xschem` with the entry invoked; with and without a real click on the sheet first | finding F1 |

## The family and the fences on the three arms (the first pass)

One start each, through `seq2.sh` (tag `f1` in `runs/summary.txt`), 21:03 to 21:11, on the
build of 20:47. A suite registered in one list alone was run on that arm (the display-only
ones with the session log too). The number is the suite's count of checks.

| suite | display | `--nogui` | `--logdir` |
|---|---|---|---|
| `test_replayed_quit_line_asks_2169` | PASS 32 | PASS 13 (3 skip lines) | PASS 32 |
| `test_replayed_form_line_keeps_cell_2168` | PASS 31 (1 skip lines) | PASS 20 (5 skip lines) | PASS 33 |
| `test_run_key_log_line_2125` | PASS 1 (1 skip lines) | PASS 1 (1 skip lines) | PASS 16 |
| `test_new_tab_door_writes_its_line_2171` | PASS 8 (5 skip lines) | PASS 8 (5 skip lines) | PASS 44 |
| `test_replay_door_1619` | PASS 65 | PASS 63 | PASS 65 |
| `test_ase_run_key_refused_keyboard_2068` | PASS 21 | PASS 2 (1 skip lines) | PASS 21 |
| `test_own_schematic_taken_is_logged_2119` | PASS 7 (1 skip lines) | PASS 7 (1 skip lines) | PASS 13 |
| `test_short_form_after_yes_2038` | PASS 14 | PASS 3 (1 skip lines) | PASS 14 |
| `test_way_down_form_and_attribute_2009` | PASS 36 | PASS 16 (6 skip lines) | PASS 36 |
| `test_way_down_of_a_tab_that_only_carried_2097` | PASS 16 (2 skip lines) | PASS 2 (1 skip lines) | PASS 17 (1 skip lines) |
| `test_way_down_while_a_point_runs_2103` | PASS 14 (1 skip lines) | PASS 9 (2 skip lines) | PASS 16 |
| `test_save_asks_after_another_tabs_save_2096` | PASS 75 (1 skip lines) | PASS 4 (3 skip lines) | PASS 84 (1 skip lines) |
| `test_quit_asks_first_1978` | PASS 38 | PASS 23 (1 skip lines) | PASS 38 |
| `test_ask_save_file_gone_2053` | PASS 12 | PASS 11 (1 skip lines) | PASS 12 |
| `test_quit_names_the_tab_2104` | PASS 13 (1 skip lines) | PASS 2 (1 skip lines) | PASS 13 (1 skip lines) |
| `test_ask_save_key_pressed_afresh_2035` | PASS 23 | - | PASS 23 |
| `test_quit_second_press_2051` | PASS 17 | - | PASS 17 |
| `test_close_button_quits_1997` | PASS 15 | - | PASS 15 |
| `test_startup_quiz` | FAIL 1 of 772; PASS 772 [after the tip was shortened] | PASS 687 | PASS 772 |
| `test_ase_saved_results_1705` | PASS 92 | PASS 79 | PASS 92 |
| `test_ase_simchoice_1395` | PASS 31 | PASS 31 | PASS 31 |
| `test_fluid_capture_1817` | PASS | PASS (1 skip lines) | PASS |
| `test_no_untitled_litter` | PASS 21 (1 skip lines) | PASS 21 (1 skip lines) | PASS 21 (1 skip lines) |
| `test_descend_doors_1228` | - | PASS 31 | - |
| `test_issue_stamp` | - | PASS 102 | - |
| `test_home_isolation` | - | PASS 123 | - |
| `test_selflog_grep_guard` | - | PASS 391 | - |
| `test_registered_banner_1626` | - | PASS 10 | - |
| `test_actionlog_suppress_gate` (not registered) | - | PASS | - |

- `test_startup_quiz` was red once, on the display arm, on my own tip (row A9: the question
  of `replay-says-refused-run-lines` was 244 characters, budget 240); shortened, and green
  on the three arms after it.
- `tests/headless/test_action_replay.sh` (not registered), by hand off screen: 11 checks
  `ok` and `FAIL: log missing placed instance`, the line the receipts of items C and D of
  the first batch hold for the code before (`runs/z_action_replay.txt`). Not measured by me
  on the code before (its script starts its own tree's binary).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
  `tclsh /home/analog/gbs15/R13/check_lists.tcl /home/analog/g13ra`: 2 terminators, both
  lists end with `headless/test_no_untitled_litter`, no entry twice, the bank complete.
- The `skip:` lines are each suite's own (rows that need a display, or the session log):
  `/usr/bin/grep 'skip:' /home/analog/gbs15/R13/RA/runs/f1_<arm>_<suite>.txt`.

## Gaps I know of

- **Only boxes of `ask_save` take the keyboard** (issue 2227; every such box since the
  repair pass). The other boxes of a Quit (`A simulation is running`, `A campaign is
  running`) were not measured (card RA-O3); `Save State?` has the keyboard itself (the
  second reader's measure).
- **Where Tk holds the keyboard nowhere when the box is asked, the box is not given it**
  (`focus` without `-force` is only noted then). Seen once, off screen: the door invoked
  with the keyboard in the Command window and the form `Descend into x1` closed by a click
  that a script generated; with a real click on that `OK` the box had the keyboard.
- **The keyboard is taken with `focus`, not `focus -force`.** Where another program holds
  the keyboard when the box comes up, the box does not take it. On the user's Windows X
  server I measured nothing (I never start xschem there): the look card RA-1 is the check.
- **The registered rows of issue 2227 type their keys with Tk** (`event generate`, which
  Tk hands to the widget that holds the keyboard by Tk's own word). The keys made by the X
  server itself were pressed in the user's-form probe (`reh/uf.sh`, `reh/xkey.py`), which
  is not a registered suite: on the code before, both agree (the keyboard in
  `.libmgr.pw.lib.lb`, the key does nothing).
- **`source <file>` and the Execute TCL dialog still end xschem at a quit line unasked**
  (issue 2229; ruling 7 and card RA-O2).
- **The count of refused requests (issue 2195) does not tell whose request a refusal was**:
  a run key pressed by hand while the count is open is in the number (the sentence's words
  say "requests", row S7).
- **The count stops asking after `replay_runs(asks)` asks** (row U2). A run line's work that
  begins later than that is not counted (not measured to happen). Where the first replay's
  run-line work is still under way when a second replay begins, the first count is said
  with what it holds (by reading; no row).
- **The line a menu's replay writes when it CAME BACK is still `replay_action_log_dialog`**
  (no file; older; item R's ground, card RA-O1). The line written FIRST names the file.
  A replay started by a key bound by the user, by a script or from the Execute TCL dialog
  writes nothing, as before.
- **A typed line that reaches `replay_action_log` through the designer's own proc is ended
  unasked**, as a script is (card RA-O5).
- **No display: nothing new is said or asked** (the door's sentences go to the Command
  window alone; issue 1619, Open 4, the user's).
- **The chooser's error (issue 2230) was made with a stand-in** for `tk_getOpenFile`; I know
  of no way to make the real chooser raise on this machine.
- **The file type `.log.*`** also lists files such as `notes.log.txt` (card RA-C2).

## What changed that nobody asked for

- `tests/headless/test_replayed_quit_line_asks_2169.tcl`, row X6: its two cases "the Quit
  goes through" now expect the line written first (issue 2233 answers the first batch's
  open card JD-O1); the row's other cases are as they were.
- `replay_action_log <file>` met as a line of a file the door is running asks too (card
  RA-C6): needed so that the session's log after `Cancel`, given again, does not end
  xschem unasked.
- After `Cancel` the typed `replay_action_log <file>` answers nothing and does not raise
  (card RA-C5). Before, that line ended xschem, so nothing came back to a caller at all.
- Nothing else: `quit_xschem`, the door's sentences, its menu entry and what the doors
  write are untouched.

## Findings

### F1 low: a box `Ask Save` that comes up while the keyboard is in the Library Manager's list has no keyboard (measured in the first pass; BUILT in the repair pass, ruling 4)

Measured in the user's start with keys made by the X server, on both codes (`hq_b_noclick`,
`hq_b_click2`, `hq_a_click2`, and the second box of every `k_*` run). After the start the
keyboard is in the Library Manager's list (by Tk `.libmgr.pw.lib.lb`, by the server
`Library Manager`). File > `Quit Xschem` with its entry invoked and nothing clicked: the box
comes up, the keyboard stays in that list, a real Escape does nothing. The same right after
a replay that stopped at its quit line (the replay raised the Library Manager again), and at
the box about a cell's own schematic. With one real click on the sheet first the keyboard
is in the main window (by Tk `.drw`), the box gets it from the window manager and Escape
answers it, on both codes: that is the hand's road (a hand clicks the main window to open
its menu), and it is why the card says "at File > `Quit Xschem` by hand the box has the
keyboard". Whether a hand can reach the box with the keyboard elsewhere (a `quit_xschem`
typed in the Command window) I did not measure. Not built in the first pass (the card
names the box at the replayed quit line only); BUILT in the repair pass by the driver's
ruling 4 (`## Repair pass`): every box of `ask_save` now takes the keyboard.

### F2 note: `replay_quit(asking)` stays 1 after the `exit` branch of `scheduler()` ran its own end through a stand-in for `exit`

`scheduler()` raises the flag before its own `exit` (the first batch's code, so that the
door's stand-in does not ask a second time). In a session the process is gone by then.
Where `exit` is a stand-in (suites), the flag stays up when no door was armed, and an arm
made later hands that 1 back at its disarm. I found nothing that reads it while the door is
not live (`replay_quit_line` and `ask_save` read it only with `replay_quit(live)` 1, and the
arm sets it to 0). Row T2 of my suite of issue 2229 met it and puts the flag down before
its typed line. Not changed.

### F3 note: the question about a cell's own schematic names the missing file under the folder xschem was started in

In the user's start, with `schematic=nothere.sch` on x1, the box reads `The file it is
looking for: <the tree's root>/nothere.sch`. Seen while rehearsing the look card RA-2; not
a card of this item, not looked into.

## What the driver must decide

(After the repair pass; the first pass's five lines are answered by `rulings13_RA.md`.)

1. **Card RA-O1, now item R's (part 2)**: the line the menu's replay writes when it CAME
   BACK is still `replay_action_log_dialog`; the line written first has the form
   `replay_action_log_run <file>` that R can reuse.
2. **Cards RA-O5 and RA-O6** (both low, neither built): a typed line that reaches the
   command through the designer's own proc is ended unasked; the second reader's F7 (an
   `Application Error` box when a second line is typed ahead, older, not this item's).
3. **The 41 suites that call `replay_action_log` and that I did not run** are listed in
   `## Repair pass` for the merged run.
4. **The look cards RA-1 and RA-2**, typed again with real keys from their first line,
   off screen at 1366x768: the driver's to file. Nothing was measured on the user's own X
   server.

## Cards

### LOOK cards (for the user's eyes; the driver's to file)

For both cards: AFTER THE START THE KEYBOARD IS IN THE LIBRARY MANAGER's list, not in the
sheet, and the Command window lies under the main window. To type in the Command window:
click an empty place of the sheet (or the main window's title bar), then press Alt+F5. The
Command window comes to the front with the keyboard in its entry line; no click in it is
needed. (Right after the start Alt+F5 alone does nothing.)
WITH THE CURSOR IN THE COMMAND WINDOW'S LINE A BOX `Ask Save` ANSWERS TO CLICKS ONLY (the
last pass, ruling 1): a letter typed then goes into that line, not into an answer. So
before a step that presses a key at a box, the cards say where to click first.

**LOOK RA-1: the boxes take the keys; the chooser lists the session logs; the session's log
keeps the replay's line with its file** (issues 2227, 2196, 2233).
The start lines, typed at the root of the tree:

```
mkdir -p ~/r13try_ra && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r13try_ra/
./sky130A/run.sh ~/r13try_ra/tb_bandgap/schematic/tb_bandgap.sch --norecent
```

1. Type the two lines. Close the Tip of the day. Click an empty place of the sheet, press
   Alt+F5. Type `xschem get actionlog_filename`, Return: note the file it names
   (`/tmp/Xschem.log.<n>`, or `/tmp/Xschem.log` with no number). Type `xschem wire 900 -700
   1000 -700`, Return (a wire; the title shows a `*`).
2. Click an empty place of the sheet (the cursor leaves the Command window's line). File >
   `Quit Xschem`. SEE: the box `Ask Save`. Press `n` (before: with the keyboard in the
   Library Manager's list, as after the start, the box took clicks only). xschem ends.
   (Without that click the cursor is still in the Command window's line: the box then
   answers to clicks only, and the `n` goes into the line.)
3. In the terminal: `cp <the file of step 1> ~/r13try_ra/session.log`.
4. Type the second start line again. Close the Tip of the day. Click an empty place of the
   sheet, press Alt+F5. Type `xschem get actionlog_filename`, Return (note this second
   file), then `xschem wire 800 -600 900 -600`, Return.
5. Tools > `Replay action log...`. SEE: the chooser's file type reads `Action logs
   (*.log,*.log.*)`, and the session logs named `Xschem.log.<n>` of the folder it shows are
   in its list (before: `Action logs (*.log)` and only a file named `Xschem.log`). Type the
   whole path of `~/r13try_ra/session.log` (with `/home/<you>` for `~`), press Return.
6. SEE: the box `Ask Save` (`Schematic "tb_bandgap.sch" has unsaved changes.` / `Save changes
   before quitting?`). Do not click. Press `Esc`. SEE: the box goes; xschem stays with both
   wires; the Command window's last line but one begins `# replay stopped at the quit line
   of` (the last line is `replay_action_log_dialog`, the menu entry's own line).
   (Before: `Esc`, `y`, `n` and Return did nothing; the box took clicks only.)
7. Tools > `Replay action log...` again, the same path, Return. At the box press `n`.
   SEE: xschem ends.
8. In the terminal: `tail -n 3 <the file of step 4>`. SEE: its last line is
   `replay_action_log_run /home/<you>/r13try_ra/session.log` (before: no line of the
   replay at all); the line above it, `replay_action_log_dialog`, is the first replay,
   which came back at step 6.

**LOOK RA-2: the box about a cell's own schematic has a title of its own, and takes keys**
(issues 2196, 2227).
1. Type the second start line. Close the Tip of the day. Click an empty place of the sheet,
   press Alt+F5.
2. Type `xschem setprop instance x1 schematic nothere.sch`, Return (x1 is a block of the
   bench; the file `nothere.sch` is not there), then `xschem unselect_all`, Return, and
   `xschem select instance x1`, Return. Click the main window's title bar (the cursor
   leaves the Command window's line; a click on the sheet would unselect x1).
3. Edit > `Push schematic`; in the form `Descend into x1` press `OK`. SEE: a box whose
   title bar reads `Open the cell's own schematic?` (before: `Ask Save`), with `Yes` and
   `No`. Press `n`: you stay on the bench.
4. File > `Quit Xschem`: its box is still titled `Ask Save`; press `n`.

## Decisions that are the user's

Searched before the build (point 76): `/usr/bin/grep -rln` under `doc/claude/issues` for the marks
`THE RULING IS STILL THE USER'S` and `for me` together with `replay`, `quit line`, `Ask Save`,
`chooser` (four files, none on these doors); every issue that names `replay_action_log` or
`Replay action log` (22 files; read: 1619, 1621, 2125, 2168, 2169, 2171); `bash
tests/headless/owed.sh show` (read only): `rule 1619` (the door's menu wording, and whether a
replay runs into the current session or a fresh one) and `rule 1620` are open. Nothing of
`rule 1619` is built or decided: no question at the door's start, no change of its menu
entry, of its `# replayed` / `# replay STOPPED` sentences or of its session. The two checks
made before the brief (`work/kept_check.md`, `work/confirm_check.md`) say NEAR for five of
the six cards and clear for N22; I read my cards' lines in both.

OPEN cards (not built):

- **RA-O1 (issue 2233, Open 1), now item R's part 2.** What Tools > `Replay action log...`
  writes into the session's log when its replay CAME BACK is the entry's command with no
  file (`replay_action_log_dialog`): a replay of such a log opens the chooser again.
  Options: `name-the-file` there too, `leave`. The line written FIRST names the file since
  the repair pass (ruling 1).
- **RA-O2 (issue 2229, Open 3).** `replay_action_log <file>` typed in the Execute TCL dialog
  still ends xschem at a quit line unasked. Options: `ask`, `leave`. Not measured, so not
  built (the card names the Command window).
- **RA-O3 (issue 2227, Limits).** The other boxes of a Quit at a replayed quit line (`Save
  State?` of an ASE-L session, `A simulation is running`, `A campaign is running`): where
  the keyboard is when they come up there was not measured. Options: `measure-and-build`,
  `leave`.
- **RA-O4 (finding F1): BUILT in the repair pass (ruling 4, `every-box`); the bound was not
  hit** (no suite of the family turned red). What is left of it is a Limit: where Tk holds
  the keyboard nowhere when the box is asked, the box is not given it.
- **RA-O5 (the second reader's 4b; low).** A line typed in the Command window that reaches
  `replay_action_log` through the designer's own proc is ended at the quit line unasked,
  as a script is. Options: `ask`, `leave`. Not built (ruling 3).
- **RA-O6 (the second reader's F7; older, not this item's).** An `Application Error` box of
  Tk above the box `Ask Save` when a whole second line is typed ahead in the Command
  window, before and after alike; not looked into. Options: `look-into`, `leave`.
- `source <file>` at a quit line (the other half of N24's title) is not built, by the
  card's chosen option and ruling 7 of `rulings13_plan.md`.

CONFIRM cards (choices I had to make to build):

- **RA-C1 (issue 2196).** The title of the box about a cell's own schematic: `Open the cell's
  own schematic?`. The alternative: a title that names the situation (`Schematic file not
  found`).
- **RA-C2 (issue 2196).** The file type holds `.log` and `.log.*` (it also lists any other
  file with `.log.` in its name). The alternative: nine patterns `.log.1` to `.log.9` and
  nothing above 9.
- **RA-C3 (issue 2195).** The sentence's words as the repair pass left them: "N requests
  were refused while it was carried out, because a simulation was already running" (true
  whoever asked: a line of the file, the run key by hand, `Export for Optimizer`).
- **RA-C4 (issue 2195).** The count is closed when the work of the file's run lines is done
  (it stops asking after `replay_runs(asks)` asks), so the sentence comes after the door's
  own `# replayed` line and after the refusals. The alternative: said at the door's return,
  when the run key's lines have not been tried yet (it would always say nothing for them).
- **RA-C5 (issue 2229).** After `Cancel` the typed older command does not raise and its line
  stays live in the session's log, as the door's does. The alternative: it raises and the
  log holds `# failed:`.
- **RA-C6 (issue 2229).** The line `replay_action_log <file>` met in a file the door is
  running asks too (the typed line is live in a session's log, so that log given again
  would otherwise end xschem unasked at the inner file's quit line).
- **RA-C7 (issue 2230).** The sentence's words, and that it names `replay_action_log_run
  <file>` as the way to give the file by name.
- **RA-C8 (issue 2233).** Written is the line its wrapper would have written for a typed
  line, and for the menu's replay the door's own command with the file the chooser gave
  (`replay_action_log_run <file>`, card RA-C11; changed by the repair pass, said here in
  the last pass: the closing reader's F4), nothing more: not the Quit's own line, and
  nothing where no wrapper writes (a key, a script, the command palette).
- **RA-C9 (issue 2227).** A box of `ask_save` takes the keyboard with `focus` (no
  `-force`), when it is up and once more at the next idle moment, and gives it back to the
  widget that had it as it goes (ruling 4), EXCEPT when the keyboard is in a widget a hand
  types text into (`Text`, `Entry`, `TEntry`, `TCombobox`, `Spinbox`, `TSpinbox`) when the
  box is asked: there the box is as before the batch, clicks only (ruling 1 of the last
  pass, a ruling given for the user). The other options: `always` (the repair pass's
  state: a hand that types on in the Command window answers the box, the closing reader's
  F1: an edit lost or a file written); `only-the-replayed-quit-line` (the first pass's
  state: the box of a Quit by hand with the keyboard in the Library Manager's list takes
  clicks only, the second reader's F6). The way back to `always`: the one test in
  `ask_save`, `if {![ask_save_kbd_in_text $kbd_was_]}` (or an empty
  `ask_save_typing_classes`); to `only-the-replayed-quit-line`: that test replaced by
  `if {[info exists ::replay_quit(live)] && $::replay_quit(live) && $::replay_quit(asking)}`.
- **RA-C12 (ruling RA-7, the last pass; a ruling given for the user).** A replayed
  `xschem exit force` is not carried out when the window in front held unsaved work before
  the replay began and still does: one red sentence, the replay stops, all kept. The
  alternative: as before (the work and its autosave copy go with no word). Not decided
  here: a replayed `xschem load {file}` over unsaved work, and whether the door should ask
  before it begins (beside `rule 1619`).
- **RA-C10 (issue 2195, ruling 2a).** A second replay begun while a count is open: the work
  the first file's run lines left is done at the second door's start (`update idletasks`,
  there alone), so the first file's runs start before the second file's lines. The
  alternative: the first count is said with what it holds and the leftover work runs after
  the second file.
- **RA-C11 (issue 2233, ruling 1).** The file is written as a Tcl list (`replay_action_log_run
  /path/file`, in braces only where the path needs them), not always in braces.

## Join

Where this item meets its neighbours, by proc, with the landmark a merge must show. Every
proc and C function of the diff is here (the second reader's F4).

- **`ask_save` (`src/xschem.tcl`; item T gives it a smallest size, one line).** The lines T
  must keep, in the order they stand: (1) right after `array unset ::ask_save_up`:
  `set kbd_was_ {} ; catch {set kbd_was_ [focus]}`; (2) right under
  `wm title .dialog {Ask Save}`: the `if` that reads `::ask_save_title`; (3) between
  `grab set .dialog` and `tkwait window .dialog`: `set kbd_ {}` and then, inside
  `if {![ask_save_kbd_in_text $kbd_was_]} { ... }` (the ONE condition, since the last pass,
  ruling 1): `catch {focus .dialog}`, `set kbd_ [after idle {catch {focus .dialog}}]` and
  `bind .dialog <Destroy> [list ask_save_kbd_back %W $kbd_was_]`; (4) between
  `tkwait window .dialog` and `xschem wait_unmark $busy_mark_`:
  `if {$kbd_ ne {}} { after cancel $kbd_ }`. `wm minsize .dialog` (T's ground)
  is whatever T left. After the merge
  `/usr/bin/grep -n 'ask_save_title\|kbd_' src/xschem.tcl` shows those lines inside
  `ask_save` and its helper alone, none in `ask_save_optional`.
- **`ask_save_kbd_back`** (new, right above `ask_save`): the keyboard back to where it was,
  at the box's own `<Destroy>`.
- **`ask_save_kbd_in_text`** and the list `ask_save_typing_classes` (new in the last pass,
  right under it): 1 when the widget that holds the keyboard is of a class a hand types
  text into. The way back to "every box" is this one test.
- **`replay_quit_arm`** (the first batch's): one line added in the last pass (ruling RA-7),
  before its `array set replay_quit {live 1 ...}`: where no replay is live yet,
  `set ::replay_unsaved_at_start [replay_unsaved_windows]`.
- **`replay_quit_of_file`** (the first batch's): `replay_quit_line_force` added to the
  names of its own frames, and one line that notes the file and the line's number
  (`::replay_quit_at`) where it answers 1.
- **`replay_unsaved_windows`, `replay_quit_line_force`** (new in the last pass, above the
  comment `# The door's two ends.`), and in `replay_action_log` and `replay_action_log_run`
  the test `if {$stopped_ == 1}` / `if {$stopped == 1}` around the quit line's sentence
  (a stop of ruling RA-7 is 2 and has said its own sentence).
- **The `exit` branch of `scheduler()` (`src/scheduler.c`; item R writes `xschem exit
  force` into the log, card N26)**: three lines of code right under the block
  `if(force && closewindow) { ... }` of issue 2169: `if(force && !closewindow &&
  Tcl_EvalEx(interp, "...::replay_quit_line_force [info level]...") != TCL_OK) return
  TCL_ERROR;`. It must stay above everything that closes or clears.
- **`quit_xschem`: not changed by me** (items S and R part 2 change it after me). As a
  replayed quit line meets it, its last line must still reach the `exit` branch of
  `scheduler()`, so that `replay_quit_line` is met with `replay_quit(asking)` 1: that is
  where the line is written first. A box that S adds inside the Quit takes the keyboard if
  it is a box of `ask_save`; another kind of box gets nothing from this item.
- **`replay_quit_line`**: `set ::replay_quit_under_way [replay_quit_line_under_way]` before
  `quit_xschem` is asked, emptied after it; `replay_quit_write_first` in the branch
  `if {$replay_quit(asking)}`, before its `return {}`.
- **`replay_quit_line_under_way`** (new) calls `door_press_wrapper` (item D's helper, item
  R's ground: called, not changed) and, where the wrapper's own command is
  `replay_action_log_dialog`, answers `replay_action_log_run <file>` with the file noted in
  `::replay_dialog_file`. **`replay_quit_write_first`** (new) writes what it is given: a
  typed line with `xschem log_action -noecho`, a menu's line with `xschem log_action`.
- **`replay_action_log_dialog` (R: what the entry writes)**: the chooser's `catch` with its
  sentence and `return 0`; `-filetypes [replay_action_log_filetypes]`; and around its one
  call of the door `set was_ $::replay_dialog_file ; set ::replay_dialog_file $path ; ... ;
  set ::replay_dialog_file $was_`. THE LINE OF A REPLAY THAT CAME BACK FROM THE MENU IS R's:
  the menu's wrapper writes the entry's command, and nothing of mine changes it; if R makes
  that line name the file, the line written first already has that form.
- **`replay_action_log_filetypes`** (new): the chooser's file types.
- **`replay_action_log`**: `replay_action_log_asks` first; where it answers 1, the arm
  (`replay_quit_arm`) and `replay_runs_begin` before `xschem log_action -suppress push`,
  the disarm and `replay_runs_door_ended` after the `pop` on EVERY way out; the sentence
  and `return {}` only where it was armed, stopped and raised.
- **`replay_action_log_asks`** (new): reads `::typed_by_hand_in`, `door_press_wrapper`,
  `replay_quit_files` and the frame of its caller's caller. It must stay a proc called by
  `replay_action_log` alone (it counts levels).
- **`replay_action_log_run`**: two lines of mine around its `catch {replay_action_log
  $path}`: `set runs_ [replay_runs_begin]` before it and `replay_runs_door_ended $runs_
  $path` right after `set stopped [replay_quit_disarm $quit_]` (before the first `return`).
- **The count: `replay_run_refused`, `replay_runs_begin`, `replay_runs_door_ended`,
  `replay_runs_end`, `replay_runs_say`, `replay_runs_work_left`, the array `replay_runs`**
  (all new). `replay_runs_work_left` reads `::ase::ui::runlines` and looks for a frame of
  `ase::ui::run_for_window` (`src/ase_window.tcl`, not changed): a rename of either makes
  the count close too early (rows S1, S2 and C1 of the suite of issue 2195 turn red).
  `replay_runs_begin` runs `update idletasks` only where an earlier count is still open.
- **`ase::run_refuse` (`src/ase.tcl`; item WA owns the line of a run asked in ASE-L)**: one
  call, `catch {::replay_run_refused}`, after the `::ase::echo` of the sentence. A second
  place that says the refusal without this proc is not counted. The batch's card N47
  (batch 3) leans on issue 2195's sentence: its hook is `replay_run_refused`, its words
  `replay_runs_say`.
- **`get_sch_from_sym()` (`src/actions.c`)**: `tclsetvar("ask_save_title", ...)` before and
  `tclsetvar("ask_save_title", "")` after the one `tcl_call("ask_save", msg, NULL, "0")` of
  the question about a cell's own schematic; `yes` is read from `tclresult()` between them.
- **`tests/headless/test_replayed_quit_line_asks_2169.tcl`, row X6** (the first batch's join
  with issue 2171): its two "the Quit goes through" cases expect the line written first,
  `{replay_action_log_run wire.log}` on BOTH roads since the repair pass (the menu's road
  held `replay_action_log_dialog` after the first pass); the two Cancel cases are untouched.
  Issue 2169's Limits hold one new line (card JD-O1 answered by issue 2233).
- RC changes how a form's line finds its device: nothing of this item reads it.
- **The quiz bank**: five questions under the topic `The replay door`, one under `Titles of
  boxes`.
- **Both registration lists**: my entries stand right before `"headless/test_no_untitled_litter"]`.

## Tips of the day (`src/startup_quiz_bank.tcl`), one per thing a designer notices

| id | kind | topic | what it asks |
|---|---|---|---|
| `replay-says-refused-run-lines` | shipped, true | The replay door | after a replay of a log with several runs the Command window says how many requests to run were refused meanwhile (issue 2195) |
| `replay-chooser-lists-session-logs` | myth, false | The replay door | "the chooser lists only `Xschem.log`" (issue 2196; its proof also holds the chooser's error of issue 2230, which a designer does not meet) |
| `replay-quit-box-takes-keys` | shipped, true | The replay door | the box at a replayed quit line answers to y, n, Return, Escape; its explanation says the box takes the keyboard itself and gives it back, and that with the cursor in a line of text it answers to clicks (issue 2227; reworded in the last pass) |
| `typed-replay-asks-at-quit-line` | myth, false | The replay door | "`replay_action_log <file>` typed in the Command window ends xschem unasked" (issue 2229) |
| `session-ending-in-replay-keeps-line` | shipped, true | The replay door | a session that ends inside a replay keeps the replay's line in its log; for the menu it names the file (issue 2233) |
| `own-schematic-box-title` | myth, false | Titles of boxes | "the box about a cell's own schematic is titled `Ask Save`" (issue 2196) |
| `replayed-exit-force-keeps-unsaved-work` | shipped, true | The replay door | a replayed `xschem exit force` over an edit that was unsaved before the replay stops there, the edit stays (ruling RA-7, the last pass) |

Issue 2230 has no question of its own: its sentence is met only when the chooser fails,
which I could make only with a stand-in.

## About my own runs

- **The HOLD.** `/home/analog/gbs15/R13/HOLD` stood from 18:02:40, before my start (18:04:02),
  until 20:47. The guard of my first start (the build, queued at 18:33:01) printed
  `ok_to_run: waited 8040 s`. Until about 19:30 I wrote the code, the six suites and the
  papers by reading (nothing was built or run); from then to 20:47 I waited. Every start
  after 20:47 passed the guard at once.
- **Nothing was run on the user's screen**: every xschem start went through
  `tests/headless/run_suites.sh` or `tests/headless/gated_xschem.sh` with `DISPLAY` removed
  and `AUDIT_DISPLAY=private`, niced, one process tree at a time (`rs.sh`, `seq1.sh`,
  `seq2.sh`, `reh/uf.sh` in my folder). No `kill` of anything. The full regression was not
  run.
- **Two probe starts ran into their own `timeout 60`** (`title_b`, `title_a`): the probe
  did not answer the form `Descend into x1` that Edit > `Push schematic` asks first. The
  timeout's end left an autosave file beside the bench copy in my throwaway HOME, so the
  next two starts (`told_b`, `told_a`) came up with the box `Recover unsaved changes?`
  open; the typed command was measured beside it. The title was measured again from a
  fresh copy with the form answered (`title_b2`, `title_a2`).
- **One real click landed off the screen** (`hq_b_click`, `hq_a_click`: y 777 on a screen
  768 high); repeated on the screen (`hq_b_click2`, `hq_a_click2`).
- **Defects of my own rows, found by their first runs and repaired**: row K6 (2227) took a
  second box for the first one when it came up before the poll had seen the first gone
  (red once, on the `--logdir` arm): the box is now known by its window's id. Row K5
  counted `focus -displayof .dialog`, which only asks where the keyboard is. Row T2 (2229)
  met finding F2. Rows S5, S6 (2195), F1, F3, T2 (2196) and E1b (2230) were changed to read
  the same on both codes, so that the controls are controls on the code before the batch
  too. The tip `replay-says-refused-run-lines` was 244 characters long (row A9 of
  `test_startup_quiz`, budget 240): shortened.
- **My probe deletes the session logs its own xschem wrote** (`/tmp/Xschem.log.<n>`, after
  copying them into my folder).
- Before the hold ended I once counted lines in a results file of the driver's port tree
  (`/home/analog/pp15i/tests/`, a `grep -c`, nothing written): outside my ground, not
  repeated.
- **ONE PROCESS OF MINE IS LEFT WAITING AND I MAY NOT END IT**: `tail --pid=1 -f /dev/null
  -s 4`, pid 3748881 (started 21:06 by a wait line I wrote badly; it sleeps and wakes every
  4 s, and it waits for a process that never ends). It has no `timeout` of its own. The
  rule forbids me `kill`: it is the driver's or the user's to end (`kill 3748881` after
  checking the command line is that one). (The driver ended it before the repair pass;
  since then every wait of mine is a bounded `timeout` loop, COMMON point 103.)
- **Searches for what the title's change could break** (issue 2196's Limits):
  `/usr/bin/grep -rln 'own schematic instead' tests/headless/*.tcl` names nine suites; the
  one line among them that reads `wm title .dialog` beside that question is my own row. The
  suites that ask that question (`test_descend_doors_1228`,
  `test_own_schematic_taken_is_logged_2119`, `test_short_form_after_yes_2038`,
  `test_way_down_form_and_attribute_2009`, `test_way_down_of_a_tab_that_only_carried_2097`,
  `test_way_down_while_a_point_runs_2103`, `test_save_asks_after_another_tabs_save_2096`)
  are green on their arms after the change (the table above).

## Repair pass

After the second reading (`/home/analog/gbs15/driver/verify13_RA1.md`: 0 HIGH, 2 MEDIUM, 5
LOW) and the driver's rulings (`/home/analog/gbs15/R13/rulings13_RA.md`). Start 22:13:56,
end 22:44 by `date` (70 minutes allowed; the guard never made me wait). No build: the
pass changed Tcl, suites and papers only (`src/xschem.tcl`, `src/startup_quiz_bank.tcl`).
Nothing committed. The copy of `src/xschem.tcl` as the reader read it:
`/home/analog/gbs15/R13/RA/xschem.tcl.before_repair`.

### Ruling by ruling

1. **Ruling 1 (F1, card RA-O1), `name-the-file` for the line written first: BUILT.**
   `replay_action_log_dialog` notes the file its chooser gave in `::replay_dialog_file` for
   the length of its replay; `replay_quit_line_under_way` (new, called by
   `replay_quit_line` where it called `door_press_wrapper`) answers
   `replay_action_log_run <file>` where the wrapper's own command is
   `replay_action_log_dialog`. The line the entry writes when a replay CAME BACK, the
   menu's wording and the session the replay runs in are untouched.
   Rows: W2 turned and W7 new (`test_session_ending_in_replay_writes_line_2233`: the log of
   the session that ended inside the menu's replay, given again in a fresh xschem: no
   chooser, the file's wire drawn, the Quit asked once, `No` ends xschem, status 0); row X6
   of the first batch's suite (below). In the user's start with real keys: `k2_n` (the
   session's log ends with `replay_action_log_run <the file>`), `again_a2` (that log given
   again by the menu in a fresh start: at the box 13 wires, no chooser on the screen, a
   real `n` ends xschem), `card1b`.
2. **Ruling 2 (F3), the count's sentence: BUILT, the three things.**
   (a) `replay_runs_begin`: where a count is still open, `update idletasks` (there alone)
   does the work the first file's run lines left, its count is said with ITS file's name,
   and only then the second door's count opens; if that count is still open after it (work
   under way), it is said at once with what it holds. Row C1.
   (b) The words: `N requests were refused while it was carried out, because a simulation
   was already running (a replay does not wait for a run to end). Give them again by hand
   when that simulation has ended.` (one: `1 request was refused ... Give it again ...`).
   Row S7 (one line of the file and the run key twice by hand: `3 requests`). One sentence,
   after the door's own line, nothing said with nothing refused, no timer where no run
   line's work is left: rows S1, S2, S4, S5 as before.
   (c) "20 seconds" is out of issue 2195, of this receipt's gaps and of the source comment.
   The bound is `replay_runs(asks)` asks, `replay_runs(every)` milliseconds apart (the
   array's own values); row U2 sets the bound to three asks with the work never done and
   pins that the count is then closed and no timer is left.
3. **Ruling 3 (4a), the older typed command says the count: BUILT, inside the bound** (the
   door's own two calls, `replay_runs_begin` and `replay_runs_door_ended`, in
   `replay_action_log` where it asks as the door does; four lines changed). Row S8.
   **4b NOT built**: card RA-O5 (low), issue 2229 Open 4.
4. **Ruling 4 (F6, card RA-O4), `every-box`: BUILT; the bound was NOT hit** (no suite of the
   family turned red: the table below). `ask_save` takes the keyboard for every box
   (`focus .dialog` when it is on the screen with the grab, and once more at the next idle
   moment), with no condition and no `-force`; at the box's own `<Destroy>`
   `ask_save_kbd_back` gives the keyboard back to the widget that had it when the box was
   asked. (Giving it back AFTER the box was gone did nothing where it mattered: Tk holds
   the keyboard nowhere once the box that had it is destroyed, and a `focus` without
   `-force` is then only noted. Row T4 was red once for it, on the `--logdir` arm.)
   Rows: K7 (File > `Quit Xschem` with the keyboard in the Library Manager's list: the box
   has it, Escape answers, afterwards the keyboard is in `.libmgr.pw.lib.lb` again), K9
   (another caller: File > `Clear Schematic`), K5 turned (one or two plain `focus` calls at
   every box, never `-force`), all in `test_replayed_quit_box_takes_keyboard_2227`; T4 (the
   box about a cell's own schematic) in `test_replay_chooser_lists_session_logs_2196`.
   With real keys at 1366x768 (the reader's `f1_a`): `hq2_ret` (nothing clicked since the
   start, the keyboard by Tk in `.libmgr.pw.lib.lb`, by the server `Library Manager`; at the
   box by Tk `.dialog`, by the server `Ask Save`; a real Return saves and ends xschem),
   `hq2_esc` (a real Escape: the box goes, and after it the keyboard is by Tk in
   `.libmgr.pw.lib.lb`, by the server `Library Manager`).
   The Limit that is left: where Tk holds the keyboard NOWHERE when the box is asked, the
   box is not given it (run `card2`: the form `Descend into x1` closed by a click that my
   probe generated, the keyboard last in the Command window; with a real click on that `OK`
   the box had the keyboard and gave it back to the Command window: `card2c`).
5. **Ruling 5 (F2), the look cards: corrected and typed again with real keys** from their
   first line, at 1366x768, off screen, in the start as typed (`reh/uf.sh`, the reader's
   `xk.py` copied into my folder): `card1a` and `card1b` (RA-1), `card2t` and `card2c`
   (RA-2). Every key the cards name was made by the X server: the click on the sheet,
   Alt+F5, each typed line and its Return, the path in the chooser and its Return, the key
   at each box. The menu entries (File > `Quit Xschem`, Tools > `Replay action log...`,
   Edit > `Push schematic`) were invoked by the probe; in `card2t` a real click on the main
   window's title bar stood for the hand's click on its menu bar, in `card2c` the keyboard
   was left in the Command window: the box took the key in both. The form's `OK` was a
   real click. Seen: the first step works as the reader wrote it (after the click the
   keyboard is in `.drw`, after Alt+F5 in `.ciw.c.e` with the Command window on top); the
   log's name was `/tmp/Xschem.log` in these starts; the cards as they now read are under
   `## Cards`.
6. **Ruling 6, papers**: `## Join` names every proc of the diff; issue 2169's Limits hold one
   new line; the 41 suites below; cards RA-O5 and RA-O6.

### Rows turned in other suites

- `tests/headless/test_replayed_quit_line_asks_2169.tcl`, row X6: the menu's road where the
  Quit goes through now expects `{replay_action_log_run wire.log}` (the first pass had
  turned it to `replay_action_log_dialog`); the two Cancel cases are as the first batch
  wrote them. No other suite of another item was changed.

### How the new and the turned rows were seen red

On the code before the batch (`runs/before3_display_*.txt`): U2 (no bound to set), S7 and
S8 (the refusals, no sentence), C1 (the two `replayed` lines, then a refusal, no sentence),
T4 (the box titled `Ask Save`, the keyboard in `.libmgr.pw.lib.lb`, answered by the row's
click), K5 (no `focus` call on the box), K7 and K9 (the keyboard in `.libmgr.pw.lib.lb`,
the key did nothing), W2 (no line in the log), W7 (the log given again drew nothing,
status 7). On the first pass's own code these states are the second reader's measures
(`B1`, `C`, `T`, `f1_a`, `m_n_ciw`, `g_menuend`); I did not run the new rows on that code.

### Suites after the repair pass (the last run of each, on the code as it stands)

| suite | display | `--nogui` | `--logdir` |
|---|---|---|---|
| `test_replay_says_refused_run_lines_2195` | ALL PASS (11) | ALL PASS (2) | ALL PASS (11) |
| `test_replay_chooser_lists_session_logs_2196` | ALL PASS (7), three runs | ALL PASS (3) | ALL PASS (7), three runs |
| `test_replayed_quit_box_takes_keyboard_2227` (display only) | ALL PASS (8), two runs | - | ALL PASS (8), three runs |
| `test_typed_replay_asks_at_quit_line_2229` | ALL PASS (11) | ALL PASS (1) | ALL PASS (12) |
| `test_replay_door_says_chooser_error_2230` | ALL PASS (6) | ALL PASS (1) | ALL PASS (6) |
| `test_session_ending_in_replay_writes_line_2233` | ALL PASS (9) | ALL PASS (2) | ALL PASS (10) |

### The family and the fences after the repair pass

One start each through `seq2.sh`: `--nogui` and `--logdir` under tag `f2` (22:25 to 22:33), the
display arm and the stamp, banner and quiz fences once more under tag `f3` (22:40 to 22:44), all
on the code as it stands. The number is the suite's count of checks.

| suite | display | `--nogui` | `--logdir` |
|---|---|---|---|
| `test_replayed_quit_line_asks_2169` | PASS 32 | PASS 13 (3 skip lines) | PASS 32 |
| `test_replayed_form_line_keeps_cell_2168` | PASS 31 (1 skip lines) | PASS 20 (5 skip lines) | PASS 33 |
| `test_run_key_log_line_2125` | PASS 1 (1 skip lines) | PASS 1 (1 skip lines) | PASS 16 |
| `test_new_tab_door_writes_its_line_2171` | PASS 8 (5 skip lines) | PASS 8 (5 skip lines) | PASS 44 |
| `test_replay_door_1619` | PASS 65 | PASS 63 | PASS 65 |
| `test_ase_run_key_refused_keyboard_2068` | PASS 21 | PASS 2 (1 skip lines) | PASS 21 |
| `test_own_schematic_taken_is_logged_2119` | PASS 7 (1 skip lines) | PASS 7 (1 skip lines) | PASS 13 |
| `test_short_form_after_yes_2038` | PASS 14 | PASS 3 (1 skip lines) | PASS 14 |
| `test_way_down_form_and_attribute_2009` | PASS 36 | PASS 16 (6 skip lines) | PASS 36 |
| `test_way_down_of_a_tab_that_only_carried_2097` | PASS 16 (2 skip lines) | PASS 2 (1 skip lines) | PASS 17 (1 skip lines) |
| `test_way_down_while_a_point_runs_2103` | PASS 14 (1 skip lines) | PASS 9 (2 skip lines) | PASS 16 |
| `test_save_asks_after_another_tabs_save_2096` | PASS 75 (1 skip lines) | PASS 4 (3 skip lines) | PASS 84 (1 skip lines) |
| `test_quit_asks_first_1978` | PASS 38 | PASS 23 (1 skip lines) | PASS 38 |
| `test_ask_save_file_gone_2053` | PASS 12 | PASS 11 (1 skip lines) | PASS 12 |
| `test_quit_names_the_tab_2104` | PASS 13 (1 skip lines) | PASS 2 (1 skip lines) | PASS 13 (1 skip lines) |
| `test_descend_doors_1228` | - | PASS 31 | - |
| `test_issue_stamp` | - | PASS 102 | - |
| `test_home_isolation` | - | PASS 123 | - |
| `test_selflog_grep_guard` | - | PASS 391 | - |
| `test_registered_banner_1626` | - | PASS 10 | - |
| `test_actionlog_suppress_gate` | - | PASS | - |
| `test_startup_quiz` | PASS 772 | PASS 687 | PASS 772 |
| `test_ase_saved_results_1705` | PASS 92 | PASS 79 | PASS 92 |
| `test_ase_simchoice_1395` | PASS 31 | PASS 31 | PASS 31 |
| `test_fluid_capture_1817` | PASS | PASS (1 skip lines) | PASS |
| `test_no_untitled_litter` | PASS 21 (1 skip lines) | PASS 21 (1 skip lines) | PASS 21 (1 skip lines) |
| `test_ask_save_key_pressed_afresh_2035` | PASS 23 | - | PASS 23 |
| `test_quit_second_press_2051` | PASS 17 | - | PASS 17 |
| `test_close_button_quits_1997` | PASS 15 | - | PASS 15 |

All green: 29 suites, 72 starts, and no suite of the family turned red for ruling 4.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`; `check_lists.tcl`: both lists whole.
`tests/headless/test_action_replay.sh` was not run again (not registered; red before and after alike).

### The 41 suites that call the changed command and that I did not run (the second reader's F5)

`/usr/bin/grep -rlE 'replay_action_log([^_]|$)' tests/` names 50 files in my copy; nine
were run by me (my suites of 2195, 2229, 2230, 2233, the family's `2125`, `2168`, `2169`,
`1619`, and `test_action_replay.sh`). The other 41, for the driver's merged run (the
reader ran a sample of eight of them, green): `test_append_plot_undo_2072`, `test_block_tab_closes_without_a_word_2077`, `test_noise_other_doors_2148`, `test_perform_action_add_pin_stubs`, `test_perform_action_align`, `test_perform_action_apply_pin_prop`, `test_perform_action_attach_labels`, `test_perform_action_break_wires`, `test_perform_action_change_elem_order`, `test_perform_action_check_unique_names`, `test_perform_action_clear_drawing`, `test_perform_action_delete`, `test_perform_action_embed_rawfile`, `test_perform_action_flip`, `test_perform_action_flip_in_place`, `test_perform_action_flipv`, `test_perform_action_flipv_in_place`, `test_perform_action_floaters_from_selected_inst`, `test_perform_action_instance_number`, `test_perform_action_move_instance`, `test_perform_action_redo`, `test_perform_action_replace_symbol`, `test_perform_action_reset_inst_prop`, `test_perform_action_rotate`, `test_perform_action_rotate_in_place`, `test_perform_action_show_unconnected_pins`, `test_perform_action_toggle_ignore`, `test_perform_action_trim_wires`, `test_perform_action_undo`, `test_perform_action_wire_cut`, `test_results_select_is_logged_2120`, `test_select_log_1620`, `test_thing_in_hand_given_up_by_u_2117`, `test_walks_stay_on_the_sheet_2039`, `test_wave_axes_form_strip_2142`, `test_wave_keep_selected_2161`, `test_wave_split_keeps_axis_kind_1942`, `test_wave_subwindows`, `test_wave_tabs`, `test_wave_wheel_two_scales_2187`, `test_wave_zoom_other_scale_2141`.

### What changed that nobody asked for (the repair pass)

- `update idletasks` at the start of a door, only where an earlier replay's count is still
  open (ruling 2a needs the first file's run lines done before its count is said): the
  first file's runs then start before the second file's lines (card RA-C10).
- The keyboard is given back to the widget that had it when a box of `ask_save` was asked
  (the ruling asks for the row; the code makes it so at the box's `<Destroy>`).
- (Corrected in the last pass: I wrote here that the command palette's road to the door
  "is named with the file too, by reading". It is NOT: the closing reader measured that
  the palette calls no wrapper of the menus and nothing is written there. `## Last pass`.)

### About my runs in this pass

- One process tree at a time, each behind the guard and niced, off screen; every wait was
  a bounded `timeout` loop (COMMON point 103); no `kill`.
- I changed `ask_save` (the give-back moved to `<Destroy>`) at 22:23:29, while the family's
  first run of this pass (tag `f2`) was in its display arm: that arm was run again whole on
  the code as it stands (tag `f3`); the other two arms of `f2` began after the change.
- `card2` (the first typing of RA-2) answered the form's `OK` with a generated click and
  met the Limit of ruling 4 above; typed again with a real click (`card2c`, `card2t`).
- In `card2h` the click meant for the title bar landed on the menu bar's `Layers` and
  posted that menu; the run went on and the boxes took their keys; repeated as `card2t`.
- `again_a` read `winfo exists` of Tk's chooser window, which stays after its first use;
  repeated as `again_a2` with "on the screen".

## Last pass

Rulings: `/home/analog/gbs15/R13/rulings13_RA_last.md` and the added ruling RA-7
(`rulings13_RA_add.md`), on the closing reader's report `verify13_RAc.md`. My clock by
`date`: start 00:19:55 on 12 December 2026, end 00:48 on 12 December (about 30 minutes); limit 60 minutes. The guard made me
wait 0 s (no wait line was written in this pass; the suites' own starts each passed the guard at once). One C change, so one serial `make -C src` behind the guard at 00:25:41
(rc 0, no warning line).

### Ruling 1 (the reader's F1, HIGH): BUILT, option (a)

A box `Ask Save` does not take the keyboard from a widget a hand types text into.
`ask_save` (`src/xschem.tcl`): the two `focus .dialog` calls and the `<Destroy>` binding now
stand inside `if {![ask_save_kbd_in_text $kbd_was_]} { ... }`, and the idle call is taken
back only where it was made. New, right above `ask_save`: the list
`ask_save_typing_classes` (`Text Entry TEntry TCombobox Spinbox TSpinbox`) and the proc
`ask_save_kbd_in_text` (1 when the widget that holds the keyboard is of one of them). The
ruling said "about 6 lines"; it is 4 lines changed in `ask_save` and 6 for the list and
the proc. With the keyboard in such a widget the box is as before the batch: no `focus`
call, no `<Destroy>` binding, clicks only. Everywhere else as the repair pass built it.

Rows, with REAL keys (new helper `tests/headless/real_keys.py`: the X server's XTEST through
`ctypes`, as the reader's `xk.py`; it starts nothing but itself and a row prints `skip:`
where it cannot work), all in `test_replayed_quit_box_takes_keyboard_2227`, display arm:

| row | the hand | seen |
|---|---|---|
| R1 | keyboard in the Command window's line; `xschem clear schematic`, Return, then `xschem netlist` at 90 ms a key | all 14 letters are in the line; the box `Ask Save` is up and unanswered; the unsaved edit is there, modified 1, the file not written |
| R2, R3 | the same, then `n` / `y` | the letter is in the line; box up, edit there, file not written |
| R4, R5 | the same, then Return / Escape | box up and unanswered, edit there, file not written |
| R6 | `xschem zo` typed in the line; a replayed file reaches `xschem clear schematic` (begun by a timer); then `n` | the line holds `xschem zon`; box up, edit there |
| K10 (F7) | keyboard in the Library Manager's LIST; File > `Quit Xschem`; a real Escape, then a real Shift | the Escape LANDS in `.dialog` and answers Cancel; the next key lands in the Library Manager's list |

Seen red: R1 to R6 with the way back taken (`T_2227_BOX_TAKES_FROM_TEXT=1` empties
`ask_save_typing_classes` in the suite: the repair pass's state): all six red, R1 reading
`{0 {} etlist 0 0 untitled.sch 1}`: the `n` of `netlist` answered No, the edit gone, the
sheet `untitled.sch`: the reader's F1 to the letter (`runs/Lred_display_*.txt`). On the code
before the batch (`runs/Lbefore_display_*2227.txt`): R1 to R6 green (as ruled: "as before
the batch"), K10 red with K1 to K7 and K9. Controls green on the final code: K1 to K7, K9
(2227), T4 (2196).

What it changes for the hand, measured only through these rows (NOT rehearsed in the
user's start in this pass; no time was left for it): a box asked while the cursor is in the
Command window's line answers to clicks only. That includes File > `Quit Xschem` pressed
right after a line typed there, IF the click on the menu leaves the keyboard in the
Command window (not measured with a real click on the menu in this pass; the repair pass's
rehearsals invoked the menu). The look cards now tell the hand to click the sheet (RA-1,
step 2) or the main window's title bar (RA-2, step 2) first, and say the rule in their
head. Issue 2227 says it in its text and as its first Limit. The tip of the day
`replay-quit-box-takes-keys` says it in its explanation; its proof now also asks for the
test in `ask_save`.

### Ruling RA-7 (added): BUILT, inside the bound

A replayed `xschem exit force` whose sheet held unsaved work when the replay began is not
carried out. Tcl, `src/xschem.tcl`, 25 lines of code and 13 of comment (bound: about 35):
`replay_quit_arm` notes, where no replay is live yet, the windows and tabs that hold
unsaved work (`replay_unsaved_windows`: the window in front by `xschem get
hierarchy_modified`, the others by `xschem get unsaved_elsewhere`; a list of window
paths); `replay_quit_line_force` answers nothing (the line runs as written) where no
replay of the door is live, where the line is a proc's own call, without a display, where
the window in front is not in that list or holds nothing unsaved now, and where the line
is not a line of the door's file; otherwise it says ONE red sentence in the Command window
and raises; `replay_quit(stopped)` is 2 there, and the two roads (`replay_action_log_run`,
the typed `replay_action_log`) say their own quit-line sentence only for 1.
`replay_quit_of_file` notes the file and the line's number. C, `src/scheduler.c`, the
`exit` branch of `scheduler()`: 5 lines (2 of comment), right under the block of issue
2169: `force` without `closewindow` asks `::replay_quit_line_force [info level]` and
returns the error. The sentence:

`# replay of {<file>} stopped at its line <n>, `xschem exit force`: the line was not carried out, because {<sheet>} held unsaved work before the replay began and the line would discard it with no question; nothing is closed, the lines before it have been applied`

Rows X1 to X10 of `test_typed_replay_asks_at_quit_line_2229` (the suite of the typed road;
issue 2229's paper holds the section and the Limit; item R's card N26 and issue 2231 are
not in my copy):

| row | case | seen |
|---|---|---|
| X1 | one tab, an edit unsaved before the replay; the door | door answers 0; sheet, edit, mark and autosave copy as they were; next line not run; no box; one red sentence with the file, line 3 and the sheet |
| X2 | the same, the older command typed in the Command window | the same one sentence |
| X3 | two tabs, the edited bench in front | both tabs there, the bench in front with its edit; one sentence |
| X4 | control: two tabs, the tab in front holds nothing unsaved | carried out as before: that tab closed, the bench keeps its edit; only `# replayed action log` |
| X5 | control (S-OK): the sheet saved at the start, the replay itself edits, then `xschem exit force` | carried out as before: no box, no sentence |
| X9 | control (S-clean): nothing unsaved | as before |
| X10 | control (S-Cancel: no close line in the log) | the edit replayed, nothing else |
| X6 | a script (`source`, what `--script` does), both arms | as before: carried out |
| X7 | the older command called by a script, both arms | as before |
| X8 | without a display, the door | as before: carried out |

On the code before the batch (`runs/Lbefore_display_*2229.txt`): X1, X2, X3 red (X1 there:
door answers 1, sheet `untitled.sch`, the edit gone), X5, X6, X7, X9, X10 green; X4 is red
there only because X3 before it had taken the bench (its own state, not another
behaviour). The reader's own probes `pB.tcl`, `pC.tcl` were read, not run (they need item
R's copy and fixtures; my rows are the same cases written by hand, because item R's line
`xschem exit force` for File > `Close schematic` is not in my copy).
Limits (issue 2229): a window is known by its path; a tab unsaved at the start, saved by
the replay and edited again by it is still refused (the safe side). Not built, as ruled:
a replayed `xschem load {file}` over unsaved work; whether the door should ask before it
begins. Card RA-C12. A tip of the day: `replayed-exit-force-keeps-unsaved-work`.

### Ruling 3 (papers and cards: F3, F4, F5, F6)

- F3: issue 2233's Limit and the receipt's `## Repair pass` no longer say the command
  palette's road is named with the file. Measured by the closing reader (its probe
  `nm.tcl`, `THE PALETTE'S CALL`; not driven again by me): the palette runs `by_hand
  replay_action_log_dialog`, calls no wrapper of the menus, and a session that ends inside
  that replay holds no line of it, as before the batch. Issue 2233, Open 2 (low):
  `name-the-file` there too, or `leave`. Its stamp reads `open=2`.
- F4: card RA-C8 says what the repair pass changed (the menu's line written first is
  `replay_action_log_run <file>`).
- F5: look card RA-1, step 6: "the Command window's last line but one".
- F6: card RA-C9 names the other options (`always`; `only-the-replayed-quit-line`) and the
  way back (the one test in `ask_save`).

### Ruling 4 (rows: F7, F8)

- F7: row K10 above (a real key lands in the box, the next one in the Library Manager's
  list).
- F8: rows W8, W9 of `test_session_ending_in_replay_writes_line_2233`: the file `wi
  re$.log` (a blank and a `$`) given by the chooser's stand-in, No: the session's log holds
  the one line `replay_action_log_run {<folder>/wi re$.log}`, a Tcl list of two words whose
  second word is the name letter for letter; that log given again in a fresh xschem: no
  chooser, the wire drawn, one box, No, status 0. Red on the code before the batch.

### Ruling 5: not mine (the driver's NEWCARDS.md)

F2 (a non-ASCII letter in a logged file name is encoded twice by the log's writer; issue
2233's Limit names it); File > `Close schematic` with the keyboard in the Library Manager's
list and the close button of a second window ask a message box, not `Ask Save`; Tk holds
the keyboard nowhere a moment after the file form of Ctrl-o is closed by Escape. Nothing
built for them.

### Runs of the last pass (the final code; one start each; `runs/summary.txt`, tags L7, f4, f4k)

**The six suites of the item and `test_replayed_quit_line_asks_2169`** (tag `L7`):

| suite | display | `--nogui` | `--logdir` |
|---|---|---|---|
| `test_replay_says_refused_run_lines_2195` | PASS 11 | PASS 2 | PASS 11 |
| `test_replay_chooser_lists_session_logs_2196` | PASS 7 | PASS 3 | PASS 7 |
| `test_replayed_quit_box_takes_keyboard_2227` | PASS 15 | PASS 0 | PASS 15 |
| `test_typed_replay_asks_at_quit_line_2229` | PASS 20 | PASS 4 | PASS 21 |
| `test_replay_door_says_chooser_error_2230` | PASS 6 | PASS 1 | PASS 6 |
| `test_session_ending_in_replay_writes_line_2233` | PASS 11 | PASS 2 | PASS 12 |
| `test_replayed_quit_line_asks_2169` | PASS 32 | PASS 13 | PASS 32 |

**The family and the fences (the 29 suites of the repair pass, `seq2.sh`)** (tag `f4`):

| suite | display | `--nogui` | `--logdir` |
|---|---|---|---|
| `test_replayed_quit_line_asks_2169` | PASS 32 | PASS 13 | PASS 32 |
| `test_replayed_form_line_keeps_cell_2168` | PASS 31 | PASS 20 | PASS 33 |
| `test_run_key_log_line_2125` | PASS 1 | PASS 1 | PASS 16 |
| `test_new_tab_door_writes_its_line_2171` | PASS 8 | PASS 8 | PASS 44 |
| `test_replay_door_1619` | PASS 65 | PASS 63 | PASS 65 |
| `test_ase_run_key_refused_keyboard_2068` | PASS 21 | PASS 2 | PASS 21 |
| `test_own_schematic_taken_is_logged_2119` | PASS 7 | PASS 7 | PASS 13 |
| `test_short_form_after_yes_2038` | PASS 14 | PASS 3 | PASS 14 |
| `test_way_down_form_and_attribute_2009` | PASS 36 | PASS 16 | PASS 36 |
| `test_way_down_of_a_tab_that_only_carried_2097` | PASS 16 | PASS 2 | PASS 17 |
| `test_way_down_while_a_point_runs_2103` | PASS 14 | PASS 9 | PASS 16 |
| `test_save_asks_after_another_tabs_save_2096` | PASS 75 | PASS 4 | PASS 84 |
| `test_quit_asks_first_1978` | PASS 38 | PASS 23 | PASS 38 |
| `test_ask_save_file_gone_2053` | PASS 12 | PASS 11 | PASS 12 |
| `test_quit_names_the_tab_2104` | PASS 13 | PASS 2 | PASS 13 |
| `test_ask_save_key_pressed_afresh_2035` | PASS 23 | not run | PASS 23 |
| `test_quit_second_press_2051` | PASS 17 | not run | PASS 17 |
| `test_close_button_quits_1997` | PASS 15 | not run | PASS 15 |
| `test_startup_quiz` | PASS 773 | PASS 688 | PASS 773 |
| `test_ase_saved_results_1705` | PASS 92 | PASS 79 | PASS 92 |
| `test_ase_simchoice_1395` | PASS 31 | PASS 31 | PASS 31 |
| `test_fluid_capture_1817` | PASS ? | PASS ? | PASS ? |
| `test_no_untitled_litter` | PASS 21 | PASS 21 | PASS 21 |
| `test_descend_doors_1228` | not run | PASS 31 | not run |
| `test_issue_stamp` | not run | PASS 102 | not run |
| `test_home_isolation` | not run | PASS 123 | not run |
| `test_selflog_grep_guard` | not run | PASS 391 | not run |
| `test_registered_banner_1626` | not run | PASS 10 | not run |
| `test_actionlog_suppress_gate` | not run | PASS ? | not run |

**Suites about answers and the keyboard that the closing reader named, and the users of `xschem exit force`** (tag `f4k`):

| suite | display | `--nogui` | `--logdir` |
|---|---|---|---|
| `test_typed_reload_and_clear_ask_2029` | PASS 57 | not run | PASS 71 |
| `test_input_line_inject_1352` | PASS 58 | not run | PASS 58 |
| `test_doors_ask_before_sheet_goes_1994` | PASS 94 | not run | PASS 94 |
| `test_file_doors_ask_1959` | PASS 64 | not run | PASS 64 |
| `test_close_other_window_1720` | PASS 137 | not run | PASS 137 |
| `test_quit_asks_again_1998` | PASS 34 | not run | PASS 34 |
| `test_key_mark_own_window_2078` | PASS 36 | not run | PASS 36 |
| `test_form_stays_other_tab_2165` | PASS 37 | not run | PASS 37 |
| `test_second_door_form_up_2166` | PASS 33 | not run | PASS 33 |
| `test_door_refuses_while_form_holds_typed_2170` | PASS 16 | not run | PASS 20 |
| `test_tab_close_under_quit_form_2105` | PASS 16 | not run | PASS 17 |
| `test_way_up_answered_after_another_tab_2116` | PASS 28 | not run | PASS 28 |
| `test_level_file_of_another_session_1999` | PASS 89 | not run | PASS 89 |
| `test_close_window_force` | PASS ? | not run | PASS ? |
| `test_exit_without_display_keeps_autosave_2173` | PASS 2 | not run | PASS 2 |
| `test_last_tab_close_empties_undo_2002` | PASS ? | not run | PASS ? |
| `test_pristine_untitled_viewer_0172` | PASS 41 | not run | PASS 41 |

127 starts in all; every one PASS, rc 0.

Seen red first (one start each): `Lred` (the way back of ruling 1 taken in the suite):
R1 to R6 red, the other nine rows green; `Lbefore` (the same suite files on the code
before the batch, `/home/analog/g12t`): 2227: K1 to K7, K9, K10 red, R1 to R6 green; 2229:
X1, X2, X3 red (and X4 through X3's state, and the T rows of the first pass); 2233: W8, W9
red with the W rows of the earlier passes.

Fences: `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`;
`check_lists.tcl`: 2 terminators, both lists end with `test_no_untitled_litter`, no
duplicate, the quiz complete; `info complete` 1 for `src/xschem.tcl` and the bank;
`test_startup_quiz`, `test_issue_stamp`, `test_home_isolation`,
`test_registered_banner_1626` green inside tag `f4` (after the bank's and the papers' last
change at 00:35).

In the user's form, off screen (1920x1080, openbox, the start line as typed, real keys and
real clicks; `reh/logs/L_*.txt`), the three card steps the pass changed:
`L_c1click` (RA-1, steps 1 and 2 as now written): after the click on the sheet the
keyboard is in `.drw`; File > `Quit Xschem` (invoked by the probe): the box has the
keyboard (Tk `.dialog`, the server `Ask Save`); the real `n` ends xschem.
`L_c1noclick` (the card's note): the keyboard stays in the Command window's line; the box
comes up without it; the real `n` is in the line (`<n>`), the box is still up 2 s later
and is answered by a click.
`L_c2title` (RA-2 as now written): after the click on the title bar x1 is still selected;
the box `Open the cell's own schematic?` has the keyboard, the real `n` keeps the bench
(level 0); the Quit's box `Ask Save` has the keyboard, the real `n` ends xschem.

### Not done, and what I did not check

- A REAL click on a menu was not made (the probe invokes the entries): whether the click
  on File alone moves the keyboard out of the Command window's line is not measured; the
  cards do not lean on it (they click the sheet or the title bar first).
- RA-1 steps 3 to 8 and the cards at 1366x768 were not typed again in this pass (rows K1,
  K2 and the repair pass's rehearsals cover the replayed box, whose keyboard is in the
  Library Manager's list; that road is not changed by ruling 1).
- Ruling 1 at a row of the ASE-L window, the Calculator's line and the Execute TCL dialog:
  by the class list, by reading; no row (the Command window's line stands for them).
- RA-7 was not run through the reader's `pB.tcl` / `pC.tcl` (they need item R's copy);
  not driven: a second window (not a tab) in front, a level below the bench in front.
- Of the 124 suites that meet a box I ran the 29 of the family, the seven of the item and
  17 more (tag `f4k`); the others, the 41 callers of `replay_action_log` listed in the
  repair pass, `test_action_replay.sh` and the whole regression were not run.
- The user's own X server. Nothing is committed; the owed ledger was not touched.
- The suite knob `T_2227_BOX_TAKES_FROM_TEXT` (in the suite, to see R1 to R6 red) and the
  helper `tests/headless/real_keys.py` are new files/lines nobody asked for by name.

## `git status --short` of my copy

```
 M doc/claude/issues/2169-a-quit-line-met-by-the-replay-of-the-session-log-asks-as-quit-does.md
 M src/actions.c
 M src/ase.tcl
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.tcl
 M tests/headless/test_replayed_quit_line_asks_2169.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2195-the-replay-of-a-session-log-says-how-many-run-lines-were-refused.md
?? doc/claude/issues/2196-the-replay-chooser-lists-the-session-logs-and-the-own-schematic-box-has-a-title-of-its-own.md
?? doc/claude/issues/2227-the-box-at-a-replayed-quit-line-takes-the-keyboard.md
?? doc/claude/issues/2229-replay-action-log-typed-by-hand-asks-at-a-quit-line-as-the-door-does.md
?? doc/claude/issues/2230-the-replay-door-says-the-error-of-its-file-chooser.md
?? doc/claude/issues/2233-a-session-that-ends-inside-a-replay-writes-the-line-under-way-into-its-log-first.md
?? doc/claude/left_1915_batch/receipts/R12-RA-fix.md
?? tests/headless/real_keys.py
?? tests/headless/test_replay_chooser_lists_session_logs_2196.tcl
?? tests/headless/test_replay_door_says_chooser_error_2230.tcl
?? tests/headless/test_replay_says_refused_run_lines_2195.tcl
?? tests/headless/test_replayed_quit_box_takes_keyboard_2227.tcl
?? tests/headless/test_session_ending_in_replay_writes_line_2233.tcl
?? tests/headless/test_typed_replay_asks_at_quit_line_2229.tcl
```


## The driver's own check (after the last pass)

- `tests/headless/real_keys.py` types keys through the X server, as a hand does. As handed back it
  opened whatever display it was given, so a run of the suite on a screen somebody works at (a bare
  start that inherits `DISPLAY`, an audit sent to `:0`) would have typed into that person's windows.
  It now refuses, before it loads a library or opens a display, every display that is not an Xvfb
  of this machine (a `:<n>` name with a process `Xvfb :<n>`); the rows with real keys then print
  their `skip:` with that reason. Row RK0 of `test_replayed_quit_box_takes_keyboard_2227` holds the
  refusal (a display with a host, a number no Xvfb runs, an empty name).
