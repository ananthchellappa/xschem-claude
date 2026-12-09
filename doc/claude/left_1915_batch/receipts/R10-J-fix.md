# R10-J: Quit's road and the close button: with several tabs the close button asks as Ctrl-w does; a second press finds the first press's form; a session changed after its No is asked again; `Ask Save` says that the file is gone; a stopped run of the Simulate button leaves a line

Item J of the tenth round (8 December 2026). Cards and issues, all five numbers used:
`close-button-with-several-tabs-asks-in-a-box-that-cannot-save` (`asctrlw`, **2050**),
`second-press-of-the-close-button-under-save-state-asks-everything-again` (`guard`, **2051**),
`session-changed-after-no-at-save-state-is-not-asked-about-again` (`ask`, **2052**),
`no-at-ask-save-for-a-sheet-whose-file-is-gone-leaves-nothing-of-the-sheet` (`say`, **2053**),
`simulate-button-run-stopped-at-the-close-button-leaves-no-line-anywhere` (`line`, **2054**).
Copy `/home/analog/g10j` (a linked worktree, HEAD detached at `70c93099c`), nothing committed. Probes, logs and the
runs in the user's form: `/home/analog/gbs15/R10/J/` (`logs/`, `reh/`).

## Procs and C functions changed or added (full names)

Changed:

- `main_window_close` (src/xschem.tcl): 2050 and 2051. A close that does not end xschem calls
  `close_schematic_window` (Ctrl-w's one function) in place of `xschem exit closewindow`, except while a window is
  inside a walk of its hierarchy (`xschem get walk_hold` above 0: the old call); first line: `quit_second_press`.
- `quit_xschem` (src/xschem.tcl): 2051. `quit_second_press` asked first; the lines from `quit_ask_all` to `quit_carry`
  now stand inside one `catch` between `incr ::quit_under_way` and `incr ::quit_under_way -1` (same calls, same
  order; an error is handed on).
- `quit_ask_all` (src/xschem.tcl): 2052, the sessions' block only (which `No` still stands; the list of the sessions
  asked a second time is given to the box for the time of the questions) and its header comment.
- `hierarchy_ask` (src/xschem.tcl): 2053, ONE line (the text handed to `ask_save` gains `[hierarchy_gone_words $l]`).
- `setup_tabbed_interface`, `build_widgets` (src/xschem.tcl): 2051, the close script for the tabbed interface off in
  each: its condition gains `![quit_second_press] &&`.
- `ase::ui::askclose_words`, `ase::ui::close_ask_each` (src/ase_window.tcl): 2052.
- `ase::ui::runquit_answer`, `ase::ui::runquit_close_when_ended` (src/ase_window.tcl): 2054 (one line each besides
  the note; the array `ase::ui::runquit` gains the element `button`).
- `xschem()` (src/scheduler.c), the arm `get`: the new getter `file_gone`; one declaration at file scope
  (`is_untitled_basename()`, defined further down in that file). No header was changed.

Added: `quit_forms_up`, `quit_second_press`, `hierarchy_gone_words`, the global `::quit_under_way` (src/xschem.tcl);
`ase::ui::askclose_mark`, `ase::ui::askclose_no_stands`, `ase::ui::lbl_button_run_stopped`,
`ase::ui::runquit_say_stopped`, the namespace variables `ase::ui::askclose_no` and `ase::ui::askclose_again`
(src/ase_window.tcl).

No argument list was changed. No Tcl variable is read by name in C. No proc names a file of a run directory.

## What is built

### "Today", measured first on the unrepaired code (`/home/analog/gopw`, the same commit, built)

`/home/analog/gbs15/R10/J/suite.sh before <suite> [--nogui]` runs the suite file of this copy on the binary and the
Tcl of `/home/analog/gopw`; logs `logs/suite.<suite>.before.*.log`. Every card's "Today" holds:

- 2050: the close button with two tabs asks with the engine's box (`box:tb.sch`), `OK` closes the tab and drops.
- 2051: under the form `Save State` a second press asks `Ask Save` again (one more question; the form stays behind).
  Under the real `Ask Save` and under the box of a run the second press already changed nothing (rows P5, X1).
- 2052: two questions where three are due; xschem ends with the first session's change dropped.
- 2053: the plain question; `No` leaves neither file nor autosave file.
- 2054: no line at the close button, and none at File > `Quit Xschem` either (the card had not measured that door).

### 2050

`main_window_close`: when `session_close_ask` answers 1 (the close would not end xschem) the button calls
`close_schematic_window`, Ctrl-w's road, and nothing of it is copied. What each of the three doors onto a tab's close
asks now: the window's close button with another tab open: `Ask Save` (`Yes`, `Cancel`, `No`); a tab's own `Close tab`
and File > `Close schematic`: the engine's box `<cell>: UNSAVED data: want to exit?` (`OK`, `Cancel`), as they were
(the ninth round's answer; not this card's). A save that fails at `Yes`: the tab stays (row T4).

### 2051

`::quit_under_way` counts the Quits between the first question and the last answer carried out. `quit_second_press`
answers 1, having raised and focused the forms `quit_forms_up` finds, only when the count is above 0 AND a form is
on the screen; otherwise the press goes on as before (the fail-safe). It is asked first by `quit_xschem` and by the
three scripts of the main window's close button. The boxes of a run and of a campaign needed nothing: they are not
modal, no Quit is on the stack while one is up, and a second press already brought the one box to the front.

### 2052

`ase::ui::close_ask_each` notes the session's state (as Save State would write it) beside its `No`;
`quit_ask_all` lets a `No` stand only while `ase::ui::askclose_no_stands` says the session is still that, and names
the sessions it asks a second time, so that `ase::ui::askclose_words` says `... has changed since you answered No
for it.` `Cancel` there ends the Quit with all as it was.

### 2053

`xschem get file_gone`: the levels of the current window whose file this window read or wrote and that `stat()` no
longer finds. `hierarchy_gone_words` adds one paragraph to the question for such a level. Doors that share the box
and where the words were read: Quit and the close button of the last window (G2, G5, B1), Ctrl-w (G3), the close
button on a tab (the rehearsal), a sheet above from inside a block (G6, G7). A new sheet is not told (G8, G9).

### 2054

`ase::ui::runquit_answer` notes each run of the button it signals; `ase::ui::runquit_close_when_ended`, when the wait
is over and before it presses the door again, says one line through `ase::echo` (Command window and action log) for
each noted run that has ended with an exit code other than 0. The words are `ase::ui::lbl_run_stopped_log`'s without
its marks, behind the name the box gives the run.

### The rows, and how each was seen red (`suite.sh before`, display arm unless said)

- `test_close_button_tab_asks_2050` (dcases): red: T1 T2 T3 T4 T6 T7 H1. Green on both codes, as they must be: T5
  (an unedited tab), T8 (inside a walk: as before), S1 S2 (the doors that stay). The run on the unrepaired code was
  repeated on the suite's last text (`logs/final3.out`: 7 FAILED, 4 passed).
- `test_quit_second_press_2051` (dcases): red by what shows: P1 P2 P3 P4 (a new question; the form behind). Red by
  the count alone (the unrepaired code has none; what shows is the same): P5 W1 to W7. Green on both: X1 X2 X3.
- `test_session_asked_again_2052` (both lists): red: N1 (no such proc), S1 S3 S4 S7; S2 by the list alone. Green on
  both: S5 S6 (nothing changed, a change taken back: one question).
- `test_ask_save_file_gone_2053` (both lists): red, without a display: G1 G2 G3 G5 G6 G7 G10; on a display B1 too
  (the real box without the paragraph). Green on both: G4 (Yes writes anew), G8 G9 (a new sheet is not told). G8 was red once on THIS copy before the name test went into the
  getter (a cleared window was told its file had gone: finding F2).
- `test_simulate_stop_line_2054` (both lists): red: W1 to W3 (no such proc), L1 L3 L5. Green on both: L4 (`Let it
  finish` says nothing). L2 needs the action log (`run_suites.sh --logdir`); without it it prints `skip:`.
- Rows of older suites brought to the new question at the close button with another tab or window open (their
  meaning is kept): `test_close_button_quits_1997` C1 C2; `test_close_other_window_1720` C1 C2 C3 F6 (issue 1720's
  point, the question is about the MAIN window's sheet with its context current, now read from `Ask Save`);
  `test_ase_campaign_stop_and_front_1946` B5 to B8 (a stand-in for `Ask Save` beside the one for the engine's box:
  the suite hung on the real `Ask Save` first, TIMEOUT after 400 s).
- `tests/headless/quit_road_lib.tcl` is the fixture the five suites share (not a suite; it starts nothing).

### The user's form (their start line on a scratch workarea in a throwaway HOME, a copy of their settings, the Tip of the day on)

`reh/start.sh` (the ninth round's, on this copy), scripts `reh/sc/j10a.tcl` and `j10b.tcl`, records
`reh/logs/j10a_1366.txt`, `j10a_1920.txt`, `j10b_1366.txt`, `j10b_1920.txt`; every press is a generated event.

- j10a, both sizes: a second tab with the ` + `, V4 deleted by a click and Delete. The window's close button: `Ask
  Save` 406x130, `Schematic "tb_bandgap.sch" has unsaved changes.` / `Save changes before closing?`, three buttons in
  view, keyboard on the box; `Cancel`: all as it was. The button pressed again while the box is up: one box, in
  front. The sheet's file removed: the box 413x181 with `Its file is no longer on the disk: Yes writes it anew, No
  leaves nothing of this sheet.`, in view, at the button and at File > `Quit Xschem` (`... before quitting?`);
  `Cancel`: all as it was. THE CURE FOLLOWED: `Yes` at the button: the file is on the disk again without V4, the tab
  is closed, no autosave file.
- j10b, both sizes: the session unsaved, V4 deleted, File > `Quit Xschem`, `No`, `Yes` at `Save State?`; under the
  form (381x164) the main window clicked to the front, then the close button, then File > `Quit Xschem`: six windows
  before and after each, the form in front again, keyboard in its `View` field, the count 1; `Cancel` in the form:
  the count 0, all as it was; Quit again asks from its first question. Then a stand-in simulator behind Simulate, the
  close button, `Stop it and close`, `No`, `Cancel` at `Save State?`: the Command window's last line is `Simulation of
  “tb_bandgap” (started with the Simulate button) stopped: this run was ended with Stop it and close, at the close
  button.`, and `/tmp/Xschem.log.N` holds it once.
- The `TIMER-ERR` lines of `j10b_1366.txt` are the probe's own (a `return` inside its `catch`); `j10b_1920.txt` was
  run with that corrected.

### States beside the item that were driven, and what each did

| state | what it did |
|---|---|
| three tabs, two edited, the button | asks about the tab in front only (T7) |
| the second tab in front | asked about that tab's sheet; `Yes` saves it (T6) |
| a block one level down, the bench edited above, a second tab behind | the button asks what Ctrl-w asks, question for question (H1) |
| the tabbed interface on, one tab and a separate window | `Ask Save` for the main window's sheet, its context current (1720 C1, C2) |
| a symbol being placed, the sheet edited, two tabs, the button | `Cancel`: in hand still; `Yes`: saved as put down (`p_inhand.tcl`, F1) |
| a window inside a walk | the old call, as before (T8, with a stand-in for the count; a real walk was not driven) |
| a campaign under way, the button, `Stop it and close`, an edit | the question comes after the stop; `Cancel` keeps all (1946 B5 to B8) |
| a second press under `Ask Save`, under `Save State?`, under the form | nothing asked, the form in front (P1, P3, P4, P5) |
| a run of the button under way, a second press | one box (X1) |
| a second ASE-L session window | 2052's rows are two sessions; the other window shows nothing new |
| a session's own close after a Quit that was cancelled | its box reads as ever (S2) |
| the bench above a block gone, the block gone | each question says it for its own sheet (G6, G7) |
| the action log on | 2054's line once in the file (L2); the rows that count Command window lines hold |
| no display | the proc rows of 2052, 2053, 2054 pass; nothing in the new code asks Tk unguarded |

Not driven: twenty tabs; a full disk; a read-only library; a second xschem on the same bench; the autosave off at
the close button on a tab (Ctrl-w's road, not changed); a real simulator behind the Simulate button.

### Tip-of-the-day questions

Topic `Quit and the close button` (it had three, now six): `close-button-on-a-tab-asks-as-ctrl-w` (2050),
`quit-second-press-asks-again` (2051, a myth: false), `ask-save-says-the-file-is-gone` (2053). New topic `Quit: runs
and sessions` (two): `quit-asks-again-about-a-changed-session` (2052), `stopped-simulate-run-leaves-a-line` (2054).
Corrected, because the change made them wrong: `quit-asks-first-closes-after` (its proof named a line of
`quit_xschem` that is now inside the `catch`), `close-button-last-window-can-save`, `quit-asks-again-after-no` (it
said a session is not asked again), `close-in-block-asks-autosave-off`.

### What changed that nobody asked for (against the unrepaired Tcl and binary)

1. With the tabbed interface on, ONE tab and a separate schematic window: the main window's close button asks with
   `Ask Save` too (it does not end xschem there either). D1.
2. Under a form of a Quit, the main window's close button with several tabs no longer closes a tab: the form comes
   to the front. A run or a campaign started under the form is asked about when the form is answered, not at the
   second press. D4.
3. A tab WITH unsaved edits is walked up to its top sheet when its questions are answered (Ctrl-w's road); the old
   box closed it where it stood. A designer sees it in one corner: a sheet above that cannot be read raises its
   alert (`Unable to open file: ...`) before the tab closes. The first cut walked an UNEDITED tab up too; the repair
   pass closes that one directly, as before (R2).
4. `xschem get file_gone` is a new getter; the paragraph also comes at File > `Open` and File > `Clear Schematic`
   from inside a block for a sheet ABOVE whose file is gone (the same function asks there).

### What was run, both arms (`fam.sh`: `tests/headless/run_suites.sh`, one at a time, `env -u DISPLAY AUDIT_DISPLAY=private`, `nice -n 15 ionice -c 3`, `/home/analog/gbs15/R9/simbin` first in `PATH`; records `logs/final1.out`, `final2.out`, `final3.out`)

The last run of each, on the last state of the code (records `logs/final1.out` to `final4.out`):

| suite | display arm | no display |
|---|---|---|
| `test_close_button_tab_asks_2050` (new, `dcases`) | ALL PASS (11 checks) | ALL PASS (0 checks, one `skip:`) |
| `test_quit_second_press_2051` (new, `dcases`) | ALL PASS (15 checks) | ALL PASS (0 checks, one `skip:`) |
| `test_session_asked_again_2052` (new, both lists) | ALL PASS (8 checks) | ALL PASS (1 checks) |
| `test_ask_save_file_gone_2053` (new, both lists) | ALL PASS (11 checks) | ALL PASS (10 checks) |
| `test_simulate_stop_line_2054` (new, both lists) | ALL PASS (7 checks, L2 `skip:`) | ALL PASS (3 checks) |
| `test_close_button_quits_1997` (rows changed) | ALL PASS (15 checks) | ALL PASS (0 checks, one `skip:`) |
| `test_quit_asks_again_1998` | ALL PASS (34 checks) | ALL PASS (11 checks) |
| `test_quit_asks_first_1978` | ALL PASS (38 checks) | ALL PASS (23 checks) |
| `test_ase_run_asks_at_close_1979` | ALL PASS (10 checks) | ALL PASS (4 checks) |
| `test_ase_log_last_line_names_the_door_2014` | ALL PASS (13 checks) | ALL PASS (4 checks) |
| `test_close_other_window_1720` (rows changed) | ALL PASS (137 checks) | SKIP (a display-only suite) |
| `test_hier_close_prompt` (not registered) | ALL PASS | ALL PASS |
| `test_close_window_restores_prev_tab` (not registered) | ALL PASS (4 checks) | NORESULT, as on the unrepaired code (F3) |
| `test_ase_campaign_form_and_close_1966` | ALL PASS (25 checks) | ALL PASS (2 checks) |
| `test_file_doors_ask_1959` | ALL PASS (64 checks) | ALL PASS (16 checks) |
| `test_level_file_of_another_session_1999` | ALL PASS (87 checks) | ALL PASS (57 checks) |
| `test_ase_campaign_stop_and_front_1946` (stand-in added) | ALL PASS (38 checks) | ALL PASS (18 checks) |
| `test_netlist_holds_window_1924` | ALL PASS (133 checks) | ALL PASS (17 checks) |

With the action log on (`run_suites.sh --logdir`): `test_simulate_stop_line_2054`: ALL PASS (8 checks, L2 with
them); `test_quit_second_press_2051`: ALL PASS (15 checks).

The fences, last, both arms: `test_issue_stamp` (102 / 102), `test_home_isolation` (123 / 123), `test_startup_quiz`
(591 on a display / 506 without), `test_ase_saved_results_1705` (92 / 79), `test_registered_banner_1626` (10 / 10),
`test_ase_simchoice_1395` (31 / 31), `test_fluid_capture_1817` (ALL PASS / ALL PASS), `test_no_untitled_litter`
(21 / 21); `test_suite_watchdog_1403` (40, no display): ALL PASS each. `test_issue_stamp` and `test_home_isolation`
pass in the linked worktree. `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10j`: both lists end at
`test_no_untitled_litter`, no entry twice; the quiz bank is complete, no id twice. `tclsh
tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

Reds on the way, each cured and run again: `test_close_other_window_1720` (5 rows held the old box),
`test_ase_campaign_stop_and_front_1946` (TIMEOUT: its B5 pressed the real `Ask Save`), `test_startup_quiz` (2: two
explanations I had lengthened past the budget of 420 characters, and a proof of mine with a line break inside a
bracket), `test_simulate_stop_line_2054 --logdir` (L2 twice: my row read the file as bytes, then counted the line of
a proc row too).

The load was read before every start (`cut -d' ' -f1 /proc/loadavg`): between 4.5 and 12.5, never above 14; waited
0 seconds in all. Nothing was run side by side; the eight copies at once of COMMON point 55 were NOT run (point 57
forbids it). No suite was rerun for a timeout. The full regression was not run (the driver's).

**The simulator.** The linked binary was started 0 times. No simulation ran: the suites and the rehearsal put a
stand-in script behind the Simulate button; the rehearsal's `PATH` has `/home/analog/gbs15/R9/simbin` first.

**Copies.** For the four runs in the user's form `reh/start.sh` copied `sky130A` (18 MB, the workarea, no tree) and
the ninth round's copy of the settings (84 KB) into a throwaway HOME under `/home/analog/gbs15/R10/J/reh/` and
removed it at the end of each run. No worktree was made.

### Files changed (`git status --short`, the last state)

```
 M src/ase_window.tcl
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.tcl
 M tests/headless/test_ase_campaign_stop_and_front_1946.tcl
 M tests/headless/test_close_button_quits_1997.tcl
 M tests/headless/test_close_other_window_1720.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2050-with-several-tabs-the-close-button-asks-as-ctrl-w-does.md
?? doc/claude/issues/2051-a-quit-under-way-answers-a-second-press-with-its-own-form.md
?? doc/claude/issues/2052-a-session-that-changed-after-its-no-is-asked-about-again.md
?? doc/claude/issues/2053-ask-save-says-that-the-sheets-file-is-gone.md
?? doc/claude/issues/2054-a-run-of-the-simulate-button-stopped-at-the-door-leaves-a-line.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md
?? doc/claude/left_1915_batch/receipts/R10-J-fix.md
?? tests/headless/quit_road_lib.tcl
?? tests/headless/test_ask_save_file_gone_2053.tcl
?? tests/headless/test_close_button_tab_asks_2050.tcl
?? tests/headless/test_quit_second_press_2051.tcl
?? tests/headless/test_session_asked_again_2052.tcl
?? tests/headless/test_simulate_stop_line_2054.tcl
```

`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy as it was handed over; it is not this item's.

### Lessons for `doc/claude/TEST_LESSONS.md` (not written there: several items would meet in that file)

- A row that reads the action log's file for a sentence with typographic quotes reads it as text in UTF-8; a
  binary read never matches.
- A proc-level row and a driven row of one suite must not say the same line when a later row counts that line in a
  file the whole process writes.
- A quiz proof with a line break inside a bracket is two commands: keep each bracket on one line.
- A suite that presses the main window's close button with another tab open and stands in for the engine's box
  alone now meets the real `Ask Save` and hangs: stand in for `ask_save` too.

## Gaps I know of

- A real walk (a netlist with its alert up) at the close button on a tab was not driven: T8 stands in for the
  count; the branch is the old call.
- The guard's forms beyond the four the brief names (the form's `Browse…` window and its confirmation; a message
  box that holds the window) were not driven: by reading.
- 2052 in the user's form (two session windows on their bench) was not driven; its rows use the real boxes and the
  real form on a small bench.
- 2054: a real simulator behind the button was not run; a run that ignores the signal, and one that ends with exit
  code 0 on the signal, by the proc row W3 only.
- 2053: a sheet above with the autosave off (no note, no paragraph) by reading.
- Something in hand: a symbol being placed was driven; a wire being drawn, a move and a copy under way were not.
- Screens: the rehearsal's two sizes; the suites at 1920x1080 under openbox. The user's own X server is untried.

## Findings

### F1 (MEDIUM, older, known: the ninth round's F5, issue 2028's ground): `Yes` at the new door saves a symbol that is still in hand

Two tabs, the tab in front edited, a symbol being placed, the window's close button, `Yes`: the saved file holds the
symbol put down and the tab closes (`p_inhand.tcl`: `the file on disk: V1 0 R77 1`). It is what the `Yes` of every
door that saves does; the old box at this door could not save at all. Item A's cure, when it sits in the save or in
`hierarchy_ask`, reaches this door through the one function.

### F2 (LOW, older, beside the item, not cured): a cleared window keeps the file time of the sheet before it

`clear_schematic()` gives the window a new `untitled` name and leaves `xctx->time_last_modify` as it was (a load of
a name with no file sets it to 0). Nothing a designer sees today; the new getter leaves such a sheet out by its
name (`is_untitled_basename()`). How it showed: row G8, red on the first cut of the getter.

### F3 (LOW, older): `test_close_window_restores_prev_tab` without a display

Not registered. `run_suites.sh --nogui`: NORESULT; the same on the unrepaired code (`suite.sh before ... --nogui`:
`FAIL: CW2 ... cur=.x2.drw want .x1.drw`, no RESULT line). On the display arm it passes (4 checks).

## What the driver must decide

Decisions that are the user's (each is in an issue file's Open or Limits):

- **D1** (2050) one tab plus a separate schematic window, tabbed interface on: the main window's close button asks
  with `Ask Save` too. Alternative: the old box there.
- **D2** (2050) the tabbed interface off with a second window, a separate window's own close button, `Close tab`
  and File > `Close schematic` keep the box that cannot save (the card named the window's button with tabs).
- **D3** (2050) while a window is inside a walk the button does what it did.
- **D4** (2051) the guard also answers the main window's close button with several tabs (it would have closed a tab
  under the Quit's form). Alternative: guard Quit's own doors only.
- **D5** (2051) an alert of a failed save and the file dialog of a `Yes` on a never-saved sheet are not guarded.
- **D6** (2052) the second question says `... has changed since you answered No for it.`; a change taken back is not
  asked about.
- **D7** (2053) the words; a new sheet is not told; the boxes `save file?` and `UNSAVED data` say nothing.
- **D8** (2054) the line is said when the stopped run has ended, not for exit code 0, not at the 8 seconds' bound.

For the join: `quit_xschem` (a neighbour's line between `quit_ask_all` and `quit_carry` goes INSIDE the `catch`);
`hierarchy_ask` (one line, the argument of `ask_save`); `quit_ask_all` (the sessions' block only);
`main_window_close`; `ase::ui::runquit_answer` (one line in the button's arm, one before the loop);
`tests/run_regression.tcl` (three lines in `hcases`, five in `dcases`, each before the last entry). **Item E:** no
row of mine drives QUIT with two tabs. The rows that press the close button with two tabs or a tab and a window
(2050 T1 to T8, H1, S1, S2; 1997 C1, C2; 1720 C1, C2, C3, F6) go through Ctrl-w's road on DIFFERENT sheets; H1 is
the one to look at when T is joined (it holds the button against Ctrl-w itself, so it should follow T).

## Repair pass

After the second reader's report (`/home/analog/gbs15/driver/verify10_J.md`: 0 high, 0 medium, 5 low made by the
item) and the rulings `/home/analog/gbs15/R10/rulings10_J.md`, 8 December, 22:27 to 22:46. The first cut's binary is
kept at `/home/analog/gbs15/R10/J/p1/xschem`. Nothing committed; `snap.sh J 2` taken.

Procs and C functions changed in this pass: `xschem()` (src/scheduler.c), the arm `get`, getter `file_gone` (one
condition and its comment); `main_window_close` (src/xschem.tcl: six lines in the arm that does not end xschem).
Nothing added.

- **R1 (F1), built.** `xschem get file_gone` names a level only when `stat()` fails with `ENOENT` or `ENOTDIR`. Row
  **G11** of `test_ask_save_file_gone_2053` (both arms; `skip:` for the user root): a sheet edited, its folder
  `chmod 000`, the file there: not named, the plain box. HOW THE RED WAS TAKEN: the suite with the new row run in
  this copy BEFORE the C change was built, so on the first cut's binary and Tcl
  (`logs/p2red.2053.firstcut.nogui.log`: `{0 1 1 1 0 1}`, named and the paragraph said). It can be taken again on
  the kept binary, which does not start by itself from its folder (it looks for an installed share folder): with
  `XSCHEM_SHAREDIR=/home/analog/g10j/src` it runs and G11 is red on it (the reader's
  `/home/analog/gbs15/R10/Jv/logs/g11.firstcut_binary.nogui.log`).
- **R2 (F2), BUILT** (six lines at the button's door, no row of the 2050 suite changed its expectation). In
  `main_window_close`, when the close does not end xschem and no window is inside a walk: a live drag is ended
  first (as `hierarchy_ask` does, so that its edit counts), then a tab with nothing unsaved on any of its sheets
  (`hierarchy_unsaved_sheets`) is closed by the old call `xschem exit closewindow`, directly; a tab with something
  unsaved takes `close_schematic_window` as in the first cut. Row **T9** of `test_close_button_tab_asks_2050`: an
  unedited tab one level down, the bench's file removed, the button: no question, nothing said, no call of
  `close_schematic_window`. HOW THE RED WAS TAKEN: the suite with the new row run in this copy BEFORE the six
  lines of Tcl were written, so on the first cut's Tcl (record `logs/p2red.2050.firstcut.gui.log`: the alert `Unable
  to open file: .../tb.sch`, one call). The kept BINARY cannot show T9 red: the change it reads is Tcl, and the
  binary reads today's `src/xschem.tcl`; the first cut's Tcl is in `/home/analog/gbs15/R10/snap_J1/src/xschem.tcl`.
- **R3 (F3).** Issue 2053, Limits: with the folder gone too `Yes` cannot write the file anew; the save's own
  sentence says why and the tab stays with its edit. The folder that cannot be searched is in the same list.
- **R4 (F4), rows.** `test_close_other_window_1720` C1 C2 C3 F6 read again the window the question came up over
  (`::ASOVER`, what `xschem get topwindow` answers when `Ask Save` is asked: `.`, the main window).
  `test_ase_campaign_stop_and_front_1946` B5 to B8: the stand-in for `Ask Save` writes the word `asksave`, the one
  for the engine's box writes 1, and the four rows hold `asksave`.
- **R5 (F5), papers.** Issue 2051 says what D4 changed, in "What it does now" and as Open 3 (its stamp reads
  `open=3`); its Limits say what Ctrl-w does under the form (O2). This receipt's list of the reds of 2053 names B1,
  and its point 3 of "What changed that nobody asked for" is corrected. Issue 2050 says that Return saves at this
  door, that a tab one level down gets one box per sheet, and that an unedited tab closes directly.
- **R6, cards:** `## Cards` below. **R7, join:** `## Join with A, E and T` below.

Every point of the reader's "What changed that nobody asked for":

| point | what answers it |
|---|---|
| 1 one tab plus a separate window: `Ask Save` | confirm card J1 |
| 2 under a Quit's form the button with several tabs closes nothing | confirm card J2 |
| 3 Return at the button's box on a tab saves | confirm card J3 |
| 4 one box per sheet one level down; a `Yes` carried out at once | confirm card J4 |
| 5 the walk up before an unedited tab closes | repaired in this pass (R2): no longer so |
| 6 a block's tab beside its bench: `Yes` writes the bench from that tab | E's and T's ground: the join section |
| 7 the paragraph at every door of `hierarchy_ask`; the getter | card 2053's chosen option `say` (the box is that one function's; the issue names the doors) |
| 8 a third `Save State?`; one line after a stopped run | the chosen options `ask` of card 2052 and `line` of card 2054 |

What was run on the pass's build (`logs/repair1.out`, `repair2.out`; `fam.sh` as before, one at a time; the load
read before each start: 5.5 to 9.9, never above 14, waited 0 seconds), ALL PASS each, none rerun:

| suite | display arm | no display |
|---|---|---|
| `test_close_button_tab_asks_2050` | 12 checks | 0 checks, one `skip:` |
| `test_quit_second_press_2051` | 15 checks | 0 checks, one `skip:` |
| `test_session_asked_again_2052` | 8 checks | 1 checks |
| `test_ask_save_file_gone_2053` | 12 checks | 11 checks |
| `test_simulate_stop_line_2054` | 7 checks (L2 `skip:`); 8 with `--logdir` | 3 checks |
| `test_close_button_quits_1997` | 15 checks | 0 checks, one `skip:` |
| `test_close_other_window_1720` | 137 checks | SKIP (a display-only suite) |
| `test_ase_campaign_stop_and_front_1946` | 38 checks | 18 checks |

The family through the main window's close button, display arm, once more on the pass's build:
`test_quit_asks_again_1998` (34), `test_quit_asks_first_1978` (38), `test_ase_run_asks_at_close_1979` (10),
`test_ase_log_last_line_names_the_door_2014` (13), `test_ase_campaign_form_and_close_1966` (25),
`test_file_doors_ask_1959` (64), `test_level_file_of_another_session_1999` (87), `test_netlist_holds_window_1924`
(133), `test_hier_close_prompt`, `test_close_window_restores_prev_tab` (4): ALL PASS each. The fences, last, no
display: `test_issue_stamp` (102), `test_home_isolation` (123), `test_startup_quiz` (506),
`test_registered_banner_1626` (10), `test_no_untitled_litter` (21), `test_ase_simchoice_1395` (31),
`test_fluid_capture_1817`, `test_ase_saved_results_1705` (79): ALL PASS each. After these runs only this receipt
changed.

Not driven in this pass: a live drag at the button on a tab (R2 ends it before it counts the unsaved sheets, as
`hierarchy_ask` does: by reading).

`tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10j` and `tclsh tests/headless/issue_stamp.tcl`
(`ISSUE-STAMP: ok (0 problems)`) as before.

## Cards

(As rewritten in the last pass: every start line carries `--norecent`; part B of J2, J4 and O2 have steps for a
hand in a scratch workarea of three typed lines.)

Each with the steps as the user types them: their start line, their keys (Delete, Escape, Return, `y`, `n`, Ctrl-x
goes down into the selected block, Ctrl-w closes the tab), menus by their labels, and a command typed in the Command
window where no menu entry does it. The devices are the source `V4` and the block `x1` of `tb_bandgap`, and `R1` of
the block. EVERY CARD WORKS ON A SCRATCH COPY, made in a second terminal: no file of the tree is edited or saved,
no card netlists or simulates.

EVERY CARD WAS RUN AS TYPED, off screen: the card's terminal lines, verbatim, by a shell in a throwaway HOME (a
copy of the user's settings), at 1366x768 with the user's key set, with nothing added to the start line
(`/home/analog/gbs15/R10/J/reh/typed.sh`; the lines in `reh/typed/lines_j_norecent.txt` and
`lines_wa_norecent.txt`; the steps in `reh/sc/cards.tcl`, sourced from the HOME's `~/.xschem/colors`, the one
settings file a start from the tree reads). One start per card; logs `reh/logs/typed_J1.txt`, `typed_J2.txt` (part
A), `typed_J2f.txt` (part B), `typed_J3.txt`, `typed_J3n.txt`, `typed_J3y.txt`, `typed_J4.txt`, `typed_O2.txt`.
What a card says is seen is what its log holds; each log ends with what the run left: the recent list, what the
copy differs in from the tree's, and what is new in the tree (in all eight: nothing in the tree, `git status` of
`sky130A` empty, no autosave file, no `untitled` file at the root).

Steps common to the cards:

- **S0 (a scratch copy of the bench's folder and the start: cards J1, J3 and part A of J2).** In a second terminal:
  `cd` to the root of the tree, then
  `mkdir -p ~/r10try_j && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r10try_j/` and
  `./sky130A/run.sh ~/r10try_j/tb_bandgap/schematic/tb_bandgap.sch --norecent`. If the Tip of the day comes up,
  press its `Close`. The bench shown is the copy's. `--norecent` keeps the copy out of File > `Open recent`
  (without it the copy's path stays at the head of that list and leads nowhere after the `rm -r`); xschem
  remembers the window's place (`~/.xschem/geometry`), as after any start. For a card's next start make the copy
  anew (`rm -r ~/r10try_j` first); when done, `rm -r ~/r10try_j`.
- **S0w (a scratch workarea and the start: part B of J2, J4 and O2).** In a second terminal: `cd` to the root of the
  tree, then these three lines:
  `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
  `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
  `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
  (18 MB). If the Tip of the day comes up, press its `Close`. The bench, its block and their library are the
  copy's: an edit, an autosave file, a `Yes` and a saved state all land in `~/r10try_wa`. `--norecent` and the
  window's place: as in S0. For a card's next start make the workarea anew (`rm -r ~/r10try_wa` first); when done,
  `rm -r ~/r10try_wa`.
- **S1.** Click the source `V4` and press the Delete key: the title reads `tb_bandgap.sch*`.
- **S2 (a second tab).** Click the ` + ` at the right of the tab row: a new tab comes in front.

### Confirm J1: with one tab and a separate schematic window, the main window's close button asks with `Ask Save` too

What it does now: whenever the main window's close button does not end xschem it asks as Ctrl-w does, also with ONE
tab and a separate schematic window open (the other window's sheet then moves into the main window). File > `Close
schematic` and a tab's `Close tab` keep the box with `OK` and `Cancel`; so does the main window's button with the
tabbed interface off and a second window (not in the steps: `test_close_button_tab_asks_2050` S1 S2 and the
reader's `p4_windows`). Before: the box with `OK` and `Cancel` at this button too.
Steps:
1. S0, S1.
2. In the Command window type `xschem new_schematic create_window {} {}` and press Enter (no menu entry opens a
   separate schematic window while the tabs are on): a second window `xschem [4] - untitled.sch` opens.
3. Press the close button of the MAIN window (its title reads `tb_bandgap.sch*`): the box `Ask Save` reads
   `Schematic "tb_bandgap.sch" has unsaved changes.` / `Save changes before closing?`, with `Yes`, `Cancel`, `No`.
   Press `Cancel`: both windows are there, the title still ends in `*`.
4. File > `Close schematic` in the main window: a box with an empty title reads `tb_bandgap.sch: UNSAVED data:
   want to exit?`, with `OK` and `Cancel`. Press `Cancel`.
5. The main window's close button again, `No`: the edit is dropped (the copy's cell still holds `V4`, no autosave
   file beside it), the second window is gone and its sheet `untitled.sch` is in the main window. To leave: File
   > `Quit Xschem` (nothing is left to ask about).

### Confirm J2: with several tabs, the main window's close button under a Quit's form closes nothing and brings the form

What it does now: while a Quit waits for an answer, a press of the main window's close button brings the Quit's
form to the front and closes nothing. Before, with several tabs, that press acted on the tab in front: under the
form `Save State` it closed that tab, and when the form was answered the Quit asked about the bench a second time
and did not end; under the Quit's `Ask Save` it brought the box `<cell>: UNSAVED data: want to exit?` over the
Quit's box (`p_d4.tcl`, both trees).
Steps, part A (under `Ask Save`):
1. S0, S1, S2 (the new tab, `untitled.sch`, stays in front).
2. File > `Quit Xschem`: the first tab comes to the front and `Ask Save` asks `Schematic "tb_bandgap.sch" has
   unsaved changes.` / `Save changes before quitting?`.
3. With that box up, press the close button of the main window: nothing new comes and no tab closes; the box is in
   front and holds the keyboard.
4. Press `Cancel` in the box: both tabs, the edit and the copy's cell are as they were.
5. To leave: File > `Quit Xschem`, `No` at the question about `tb_bandgap.sch`: xschem ends, the copy is as it was
   made.
Steps, part B (under the form `Save State`; nothing is edited and nothing saved):
1. S0w. Tools > `Launch ASE-L`, Session > `Load State`, `ngspice_state1`, `OK`: the ASE-L window's title ends in
   ` *`.
2. Click the ` + ` at the right of the tab row of the schematic window: a new tab (`untitled-1.sch`) comes in
   front.
3. File > `Quit Xschem`: the box `Save State?` reads `The simulation setup of “tb_bandgap” (ASE-L window 4), which
   has no state name yet, has unsaved changes.` / `Save changes before closing?`. Press `Yes`: the form `Save State`
   comes up.
4. Click in the sheet (the schematic window comes in front of the form), then press the schematic window's close
   button: the form `Save State` is in front again, the keyboard in its `View` field; both tabs are still there.
5. Press `Cancel` in the form: the Quit ends and xschem stays; nothing was saved.
6. To leave: File > `Quit Xschem`, `No` at `Save State?`: xschem ends.
What these steps write, as typed: nothing in the copy (after the run it is file for file the tree's `sky130A`), and
in the settings the window's place alone (`~/.xschem/geometry`, as after any start). A slip (`OK` where the card
says `Cancel`) saves a state file in the copy, not beside the tree's cell.

### Confirm J3: Return at the close button's box on a tab now SAVES

What it does now: the box at the window's close button on a tab is `Ask Save`, whose first button is `Yes`: Return
saves the sheet and then closes the tab; `y` is `Yes`, `n` is `No`, Escape is `Cancel`. Before: the box had `OK`
and `Cancel`, and Return was `OK`: the edit was dropped.
Steps:
1. S0, S1, S2, then click the first tab (`tb_bandgap.sch*`).
2. Press the window's close button: `Ask Save`, `Schematic "tb_bandgap.sch" has unsaved changes.` / `Save changes
   before closing?`, with `Yes`, `Cancel`, `No`. Press Escape: the box goes; both tabs, the `*` and the edit are as
   they were.
3. Press the close button again and press Return: the tab closes and `untitled.sch` is the one tab left. In the
   second terminal `grep -c 'name=V4' ~/r10try_j/tb_bandgap/schematic/tb_bandgap.sch` prints `0`: the copy was
   saved without `V4`. To leave: File > `Quit Xschem` (nothing is left to ask about).
4. A new start (S0, S1, S2, the first tab, the close button), the key `n`: the tab closes, the copy still holds
   `V4`. Another new start, the key `y`: the tab closes, the copy holds no `V4`. To leave, each time: File > `Quit
   Xschem`.

### Confirm J4: one level down, the close button asks one box per sheet, and a `Yes` is carried out at once

What it does now: a tab one level down with the block AND the bench above edited gets two boxes, the block's
first, then the bench's. `Yes` for the block saves it at once; `Cancel` at the bench's question then leaves the
window in the block, with the block saved and the bench's edit and autosave file as they were, as at Ctrl-w.
Before: one box named both sheets (`<block>, <bench>: UNSAVED data: want to exit?`), and its `OK` closed the tab
and dropped both edits (`p_j4.tcl` on both trees, the suites' small bench).
Steps:
1. S0w, S2, then click the first tab (`tb_bandgap.sch`). S1.
2. Click the block `x1` and press Ctrl-x: the block opens, `bandgap.sch (read-only)`. Edit > `Make Editable`: the
   title reads `bandgap.sch`.
3. Click the device `R1` and press Delete: the title reads `bandgap.sch*`.
4. Press the window's close button: `Ask Save` reads `Schematic "bandgap.sch" has unsaved changes.` / `Save
   changes before closing?`. Press `Yes`. A second box reads `Schematic "tb_bandgap.sch" has unsaved changes.` /
   `Save changes before closing?`. Press `Cancel`: the window is still in the block, its title `bandgap.sch` with
   no `*`; both tabs are there.
5. In the second terminal:
   `grep -cw 'name=R1' ~/r10try_wa/sky130A/xschem_libs/sky130_tests_ase/bandgap/schematic/bandgap.sch` prints `0`
   (the block was saved at its `Yes`), and
   `grep -cw 'name=V4' ~/r10try_wa/sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch` prints
   `1` (the bench was not).
6. To leave: File > `Quit Xschem`, `No` at the question about `tb_bandgap.sch`: xschem ends. Of the copy only the
   block's file differs from the tree's.

### Defect O2 (older, NOT built): under a Quit's form Ctrl-w still closes a tab, and the Quit then asks about the bench again and does not end

Under the form `Save State` of a Quit the editor is free: Ctrl-w closes the tab in front. When the form is then
answered, the Quit asks about the bench a second time, and `No` there does not end xschem. The same before this
round (the reader's `p2_quit` Q2 on both trees). Issue 2051's guard answers the Quit's own doors and the main
window's close button; Ctrl-w is not one of them (its Limits).
Steps:
1. S0w, S1.
2. Tools > `Launch ASE-L`, Session > `Load State`, `ngspice_state1`, `OK`.
3. Click the ` + ` at the right of the tab row of the schematic window: the new tab `untitled-1.sch` is in front.
4. File > `Quit Xschem`: `Ask Save` asks about `tb_bandgap.sch` (`... Save changes before quitting?`): `No`. `Save
   State?`: `Yes`. The form `Save State` comes up.
5. Click in the sheet, then press Ctrl-w: the tab in front closes; the window shows `tb_bandgap.sch*`.
6. Press `OK` in the form, and `OK` at `Overwrite State`: `Ask Save` comes a SECOND time, `Schematic
   "tb_bandgap.sch" has unsaved changes.` / `Save changes before quitting?`. Press `No`: xschem is still running,
   the bench still edited (`tb_bandgap.sch*`).
7. To leave: File > `Quit Xschem`, `No` at the question about `tb_bandgap.sch`: xschem ends.
What is the user's to choose: leave it, or let Ctrl-w (and the other doors onto a tab's close) answer a Quit that
is under way with the Quit's form, as the main window's close button now does.

### Defect O3 (older, NOT built): `test_close_window_restores_prev_tab` gives no result without a display

The suite is not registered. Without a display it prints `FAIL: CW2 closing the window returns to the
previously-active tab, not main (cur=.x2.drw want .x1.drw)` and no RESULT line, on both trees; on a display it
passes (4 checks).
Steps (a second terminal): `cd` to the root of the tree, then
`tests/headless/run_suites.sh --nogui test_close_window_restores_prev_tab`: the line `NORESULT |
test_close_window_restores_prev_tab run 1/1 (exit 0 — binary never reported)`. Without `--nogui`: `PASS ...
RESULT: ALL PASS (4 checks)`. Run as written in this copy; the launcher takes a throwaway HOME and a private
display.

## Join with A, E and T

- **Item A** (committed in `/home/analog/g10a` as `8fe0da022`; its files: src/xschem.tcl (`check_and_save`),
  src/actions.c, src/callback.c, src/scheduler.c, src/ase.tcl, src/xschem.h, and with every item
  src/startup_quiz_bank.tcl and tests/run_regression.tcl) cures the symbol in hand at a save. The reader measured it on g10a's binary
  through `close_schematic_window`, the one function the new door calls: the file is written WITHOUT the symbol in
  hand. So my F1 needs no work here; after the merge it holds at the button on a tab (`p_inhand.tcl` is the probe
  to repeat on the merged build).
- **Item E** (committed in `/home/analog/g10e` as `604c8ea39`) changed `hierarchy_answer_stands`,
  `already_open_words` and `newwin_restore_unsaved` in src/xschem.tcl; in src/scheduler.c the getter `edit_marks`
  (the arm `get`) and the arm `backup` of `xschem()`; src/save.c, src/xschem.h and src/ase.tcl; and with every item
  src/startup_quiz_bank.tcl and tests/run_regression.tcl. None of them is a proc of mine, and I changed neither
  src/ase.tcl (mine is src/ase_window.tcl) nor a header: in src/xschem.tcl I changed `hierarchy_ask` (one
  line), `quit_ask_all` (the sessions' block), `quit_xschem`, `main_window_close` and the two close scripts; in
  src/scheduler.c my getter `file_gone` sits under `case 'f'` of the arm `get` and one declaration at file scope.
  Quiz topics do not meet (E: `Two tabs on one bench`; A: `Netlist`; mine: `Quit and the close button`, now at its
  cap of six, and `Quit: runs and sessions`). No row of mine drives Quit with two tabs on ONE bench.
- **The reader's point 6** (`/home/analog/gbs15/R10/Jv/p6_beside.tcl`, case `yes`): in a block's tab opened beside
  its bench that another tab edits, `Yes` at the question about the bench writes the bench's file from that tab
  and removes `tb~.sch` while the first tab still reads edited with the same content. The button follows Ctrl-w
  there (the one function); what that function asks and writes in a block's tab beside its bench is E's (two tabs
  on one bench) and T's (when Ctrl-w asks in a block's tab) ground, not built or changed here.
- **Item T** (`/home/analog/g10t`, not committed when this was written): row H1 of `test_close_button_tab_asks_2050`
  holds the button against Ctrl-w itself, question for question, so it follows whatever T does to Ctrl-w. R2's
  test at the button (`hierarchy_unsaved_sheets` empty: the direct close) reads the list Ctrl-w's road asks from;
  if T changes WHICH sheets a block's tab asks about somewhere else than in that list, the button still takes
  Ctrl-w's road for every tab the list calls unsaved, and T's rule applies there.

## Last pass

After the closing read (`/home/analog/gbs15/driver/verify10_J2.md`: the pass holds, 3 low) and the rulings
`/home/analog/gbs15/R10/rulings10_J2.md`, 8 December, 23:00 to 23:18. CARDS AND PAPERS ONLY: nothing in `src/` and
no suite was changed (every file of `src/` and `tests/` is byte for byte the one of `snap_J2`), so no suite was
run. Nothing committed; `snap.sh J 3` taken.

- **S1: `--norecent` HOLDS, and is on every card's start line.** Tried as the card types it, in a throwaway HOME,
  left by File > `Quit Xschem` (`reh/sc/s1.tcl`, logs `reh/logs/s1_plain.txt`, `s1_norecent.txt`,
  `s1_norecent_seed.txt`). Without the option: `~/.xschem/recent_files` is made, it names the scratch copy, and
  File > `Open recent` lists it. With `--norecent` and no list before: none after, File > `Open recent` empty. With
  `--norecent` and a list already there: the file is byte for byte what it was, and the menu lists the entry that
  was there, not the copy. In all three `~/.xschem/geometry` is written (the window's place, as after any start):
  S0 and S0w say so in one sentence. The sentence of J2 part B is corrected to what is true (nothing in the copy;
  in the settings the window's place alone).
- **S2: part B of J2, J4 and O2 have steps for a hand** in the scratch workarea of three typed lines (`~/r10try_wa`,
  step S0w); J4's are new (the ` + `, the first tab, `V4`, Ctrl-x into `x1`, Edit > `Make Editable`, `R1`, the
  close button, `Yes`, `Cancel`, two `grep` lines), O2's six steps and J2's part B moved there, each with its
  step to leave.
- **Every card ran AS TYPED** at 1366x768 with the user's key set, every step seen, the step to leave included:
  J1, J2 part A, J2 part B, J3 (Escape and Return, `n`, `y`: three starts), J4, O2 (`reh/logs/typed_*.txt`). The
  terminal lines are run verbatim by a shell whose HOME is a throwaway copy of the user's settings (`reh/typed.sh`,
  the lines in `reh/typed/`); xschem comes up through the tree's `gated_xschem.sh` on a private display; nothing
  is added to the start line: the script that presses the steps is sourced from the HOME's `~/.xschem/colors`,
  which a start from the tree reads (it reads no `xschemrc` there, so the earlier `--rcfile` was not as typed).
  After each run the launcher writes what was left: the recent list (absent before and after in every card run),
  the copy against the tree's (`diff -rq`: nothing after J1, J2 A, J2 B, J3 `n` and O2; the bench's file after J3
  Return and `y`; the block's file after J4), and the tree: `git status --short --untracked-files=all -- sky130A`
  empty, no autosave file in the tree, no `untitled` file at its root, after every run.
- **S3, papers.** `## Repair pass` says how each red was taken (G11: this copy before the C change was built, and
  again on the kept binary with `XSCHEM_SHAREDIR=/home/analog/g10j/src`; T9: this copy before the six lines of Tcl,
  record `logs/p2red.2050.firstcut.gui.log`; the kept binary cannot show T9). `## Join with A, E and T` lists A's
  and E's files whole (A: also src/ase.tcl, src/xschem.h; E: also the arm `backup` of `xschem()` and src/ase.tcl);
  the conclusion is unchanged.

The load was read before every start; above 14 the launcher waited: 5 waits of 60 seconds (14.18, 16.25, 21.22,
19.49, 14.19), 300 seconds in all; every start was made at 14.0 or below. One process tree at a time. Each run's
throwaway HOME, with its scratch copy, was removed at the run's end; nothing was written into the user's
`~/.xschem`.
