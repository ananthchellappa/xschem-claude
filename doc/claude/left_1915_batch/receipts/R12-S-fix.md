# R12-S: two tabs and a run (issues 2197, 2198, 2200)

Item S of the second batch of the twelfth round. Builder's receipt. Copy `/home/analog/g13s`
(a linked worktree at `da2c31c76`), nothing committed. Probes and logs:
`/home/analog/gbs15/R13/S/`.

**Procs and C functions changed or added (full names)**

- `src/xschem.tcl`, added: `save_saved_elsewhere_who`, `save_saved_elsewhere_note` (2197);
  `tab_runs_under_way`, `tab_run_close_ask`, `tab_run_close_again` (2200; the first calls
  `hierarchy_same_sheet`, unchanged).
- `src/xschem.tcl`, changed: `save_saved_elsewhere_ask` (the note's words come from
  `save_saved_elsewhere_note`; nothing else); `close_schematic_window` (an argument `door`,
  default `key`, and ONE line: `if {$door eq {key} && ![tab_run_close_ask]} return`);
  `main_window_close` (its call is now `close_schematic_window button`).
- `src/ase_window.tcl`, added: `ase::ui::runquit_door_is_key`, `ase::ui::runquit_runs`.
- `src/ase_window.tcl`, changed: `ase::ui::lbl_run_stopped_log` (the arm `key`),
  `ase::ui::lbl_runquit_text` (the last sentence at the key's door), `ase::ui::runquit_ask`
  (the runs the box is about), `ase::ui::runquit_answer` (the door's name `key`; the runs
  stopped), `ase::ui::runquit_close_when_ended` (the runs waited for); the array
  `ase::ui::runquit` gains the element `only`.
- `src/ase.tcl`, changed: `ase::run_stop_mark`, `ase::run_stop_how` (the word `key` is taken).
- `src/save.c`, changed: `level_backup_return()` (words only: `who`, `Who`, one more
  spelling of `what`, two `%s` in the sentence of another session's file), `carry_check()`
  (one word, a `%s`).
- `src/startup_quiz_bank.tcl`: three questions. `tests/run_regression.tcl`: three suites in
  BOTH lists, before `test_no_untitled_litter`.

## What is built

### 2197: the note after a `No` at the save's question names the tab by its number

Today, measured on the code before (`/home/analog/g12t`, its binary run from this copy's
suites: `XSCHEM=/home/analog/g12t/src/xschem tests/headless/run_suites.sh ...`): as the card
says. The note said `this tab` after a Quit had brought the first tab back in front, after
the tab menu's `Save` on a tab not in front, and for a window of its own.

Now (`save_saved_elsewhere_note`): `Not saved: another tab or window of this xschem has
saved 'tb.sch' since tab [4] read it. The file is as it was saved there, and tab [4] keeps
its sheet. To keep both, go to that tab and save its sheet under another name (File > Save
as).` A window of its own: `window [4]` ... `go to that window`. The number is field 5 of
`xschem windows` for the context the save runs in (the one `hierarchy_tab_words` puts into
Quit's question; the title bar's). Words only.

The brief names "the note of `save_schematic()`" in `src/save.c`; the note is said by
`save_saved_elsewhere_ask` in `src/xschem.tcl`, which `save_schematic()` calls. No line of
`src/save.c` changed for 2197.

The cure the note names, followed (row S2197-Q2): the named tab brought in front, File >
Save as under another name: both sheets kept.

### 2198: `tab` in the whole sentence too (the card's fifth thing only)

Where the sentence is (found first, as the brief asks): in C, `level_backup_return()` and
`carry_check()` of `src/save.c`, as the plan's contradiction 4 says; nothing of it is in
`autosave_failed_words`. The driver's ruling 4 holds: the WORD only. What changed in the two
functions is: two string pointers (`who`, `Who`) now follow `bwho` (the word issue 2102 gave
the short forms), one more spelling of the string `what`, and three literal `window` words
became `%s`. No `if`, no call, no write, no return changed. The sentence was not
restructured, so the ruling's stop rule was not needed.

Today (Before): in a tab the whole sentence of the way up said `the file this window wrote`,
`This window shows`, `gives up this window's edits`; the way down's refusal beside another
session's file said `gives up this window's edits`. Now both say `tab` wherever
`window_shows_tabs()` answers 1. The other whole sentences of `level_backup_return()` that
are built from `who`/`Who` (the file gone, the copy not read back, the edits gone) follow
the same word. The other five things of the card: not built, as chosen.

### 2200: Ctrl-w on a bench whose run is under way asks as Quit does

Today (Before, row S2200-A1 with the real key event): Ctrl+W closed the bench at once while
its run was under way: no box, the sheet left `untitled.sch`, `Status: Running`.

Now: `close_schematic_window` (the key's door; `callback()` calls it: Ctrl+W is in no row
of `src/keybindings.csv`, so it reaches the arm `case 'w'` in every profile, the Cadence one
included) asks `tab_run_close_ask` first. It answers 1 unless a run under way is a run of an
ASE-L session whose design is in THIS window's stack of sheets and in NO OTHER window's
(`tab_runs_under_way`: field 6 of `xschem windows`, two spellings of one file told as one by
`hierarchy_same_sheet`); then it puts up Quit's box through `run_close_ask` with the script
`tab_run_close_again <window> <top sheet>`. The box (`ase::ui::runquit_ask`) names and stops
only those runs (`ase::ui::runquit_runs`, `runquit(only)`); Quit's and the close button's
boxes are about every run, as before (`only` is emptied at every ask). `Stop it and close`
stops, waits as before, then `tab_run_close_again` makes the tab the key was pressed in
current (if it is still there AND still has the same sheet at its top level) and calls
`close_schematic_window` again: the questions Ctrl-w always asks.

Why "no other window holds it": a block opened in a tab of its own carries the bench on the
level above (issue 2077), and a second tab on the bench is the two-tab state of issue 2040.
Closing such a tab leaves the bench in the editor, which is not the card's case; with the
box there, `Let it finish` would mean that tab cannot be closed with the key while the bench
runs. Row B7 drives the bench in two tabs; a block's tab beside the bench's is told by the
same list and was not driven.

Words that are new (confirm cards below): the box's last sentence at this door, `Then the
schematic closes as it does at any other time.`; the Simulation Log's last line, `===
stopped: this run was ended with Stop it and close, at Ctrl+W ===` (`Ctrl+W` is how the File
menu spells the key, `src/actions.csv` row `file.close`).

The session log: the key writes nothing at `Let it finish` (row L1); a typed
`close_schematic_window` becomes `# declined: close_schematic_window` through
`door_press_declined`, the call Quit makes at its own box (row L2). R's version of
`door_press_declined` (g13r) takes a one-word door as before.

## The rows, and how each was seen red

Before = the binary and Tcl of `/home/analog/g12t`, run from this copy's `tests/` on the
display arm; logs `/home/analog/gbs15/R13/S/before_*.gui.log`.

| suite | rows red Before | rows green Before (guards) |
|---|---|---|
| `test_save_note_names_the_tab_2197` | Q1, T1, F1, W1 | S1, Q2 (the cure worked before too), W9, E1, E2 |
| `test_whole_sentence_says_tab_2198` | W1, W2, W3, D1 | W0, W4, W5, D2, W9, E1, E2 |
| `test_ctrl_w_asks_while_bench_runs_2200` (the 13 rows of the first pass) | my run: N1, A1, A2, A3, B2 to B7, C1, Z1; the second reader's run: the same without Z1 (see below) | B1; Z1 in the reader's run |

The 2200 suite on the code before: row A1, with the real key event, reads `NO-BOX`, the
sheet `untitled.sch` and the run still under way: the card's Today. A3, B2, B3, B5 and B6
are red at the door itself (no box, the tab closed at once). N1 is red because the procs
are not there. A2, B4, B7, C1 and Z1 are red there only because the state the rows need has
gone (the key closed the tab the rows above stood on): they are not proofs of the door on
the code before. B1 (a tab of another sheet closes as before) is green before and after.
Z1 (the runs let go end) is NOT STABLE on the code before: red in my run, green in the
second reader's (`/home/analog/gbs15/R13/Sv/batch1.txt`); it proves nothing there either
way. What a run shows there is therefore 11 or 12 red rows of 13, of which the proofs of the
door are A1, A3, B2, B3, B5, B6 and N1.

Rows of older suites turned in the same change (1999 and 1951 were seen green on the code
before and red after the product change, 13 rows and 1 row, then turned; the rows of 2102,
2096 and 2098 were turned from the grep and not seen red): `test_level_file_of_another_session_1999` (13 rows: G2, G4,
L1, L3, U1, U2, U6, U8, W0 to W4; a helper `b2198` reads `this window` in a pattern as
`this tab` where the short form says `tab`), `test_descend_refused_without_autosave_1951`
(F3), `test_way_up_short_form_says_tab_2102` (W1, W2: `WHOLE` by the arm),
`test_save_asks_after_another_tabs_save_2096` (`NOTSAVED` is a regexp with the number;
which number, is row S2197-Q1), `test_no_at_a_save_writes_autosave_2098` (`JNOT` with the
second tab's number).

## What I searched (points 76, 86, 96)

- The questions the user kept: `/home/analog/gbs15/R13/work/kept_check.md` lines P 2197
  (clear), P 2198 (NEAR `rule 2040`: words only, built so), P 2200 (NEAR `rule 2050`: the
  box that cannot save is not touched; `close_schematic_entry`, `tab_ctx_cmd` and
  `ask_drop_unsaved()` are unchanged). `confirm_check.md`: clear for all three.
- `/usr/bin/grep -rn` over `tests/` for every text respelled: the note's sentence (2 suites),
  the six phrases of the whole sentences (`this window wrote`, `This window shows`, `this
  window's edits`, `this window read it`, `This window's unsaved edits`, `This window still
  holds`: 10 files, of which 3 hold rows; the others are comments or other sentences),
  `close_schematic_window` (17 suites, no stand-in for it), `runquit` (9), the stop words
  (`stop quit close`: none pinned), `Then the window closes` (1979's row, unchanged).

## Join

- `close_schematic_window` and `main_window_close`: nobody else's of this batch by the
  brief. The landmark after a merge: in `close_schematic_window` the line `if {$door eq
  {key} && ![tab_run_close_ask]} return` stands BETWEEN `if {[quit_second_press]} return`
  and `if {[close_without_a_word]} { xschem exit force ; return }`.
- `quit_xschem`: NOT changed by this item. R part 2 finds Quit's box as it was: `run_close_ask
  $again` and `ase::ui::runquit_ask` with a Quit's script behave as before (`runquit(only)`
  is emptied at every ask; rows of 1979, 1998, 2014, 2051, 2054 green on the display arm).
- `door_press_declined`: called once more (in `tab_run_close_ask`), not changed.
- `ask_save`: not touched (RA's keyboard, T's line).
- EVERY PROC AND FUNCTION OF `git diff`, for the join. `src/xschem.tcl`:
  `save_saved_elsewhere_words` (the word `tab` or `window`), `save_saved_elsewhere_ask` (the
  note through `save_saved_elsewhere_note`), new `save_saved_elsewhere_who`,
  `save_saved_elsewhere_note`, `tab_runs_under_way`, `tab_run_close_ask`,
  `tab_run_close_again`; `close_schematic_window` (the argument `door`, the one line),
  `main_window_close` (passes `button`). `src/ase_window.tcl`: `ase::ui::lbl_run_stopped_log`
  (the arm `key`), `ase::ui::lbl_runquit_text` (the last sentence at the key),
  `ase::ui::runquit_ask` (`set runquit(only) {}` first, before any return; the window the box
  belongs to, `over`; the line that starts `ase::ui::runquit_follow`), `ase::ui::runquit_answer`
  (`by key`; the loop over `ase::ui::runquit_runs`), `ase::ui::runquit_close_when_ended` (waits
  on `ase::ui::runquit_runs`), new `ase::ui::runquit_door_is_key`, `ase::ui::runquit_runs`,
  `ase::ui::lbl_runquit_ended`, `ase::ui::runquit_follow`; the array element `runquit(only)`.
  `src/ase.tcl`: `ase::run_stop_mark`, `ase::run_stop_how` (the word `key` in both lists).
  `src/save.c`: `level_backup_return()`, `carry_check()` (words; below).
- WHERE THE STOP IS MADE: `ase::ui::runquit_answer` (the loop that calls `ase::ui::do_stop`,
  `kill_running_cmds`, `ase::run_stop_mark`). The box's stop writes no line into the session
  log at any of its doors (the second reader's F5); the item of the run's lines adds that
  line there, not this item.
- The array `ase::ui::runquit` has two more elements since the last pass: `kbd` (the widget
  that held the keyboard when the box came up, set in `ase::ui::runquit_ask` just before the
  box is made) and `n` (the number of runs the box's words name, set where the door is
  noted, before the branch for a box that is up already). A neighbour that makes the box
  elsewhere must set both.
- `ase::ui::runquit_follow` runs only while the box is up (it is started where the box is
  made, 300 ms apart, and stops by itself when the box is gone); it calls
  `ase::ui::runquit_answer finish`, the safe answer, and nothing else that closes or stops.
  A neighbour that changes what `finish` does changes what the box does when its run ends.
- The quiz: three entries in ONE block after `way-up-short-form-says-tab`; topics `Save as`
  (now 5), `Two tabs, one autosave file` (now 6: FULL after this), `Closing a tab` (now 2).

## Decisions that are the user's

Open cards:

- **S-O1 (2200)** The other three doors onto a tab's close (the close button on a tab, the
  tab menu's `Close tab`, File > `Close schematic`) still close a bench's tab during its run
  with no box about the run. Options: the same box there | leave. Not built: they stand
  beside `rule 2050`.
- **S-O2 (2200)** A run of the editor's Simulate button in this tab, and a campaign of this
  bench, are not asked about at Ctrl+W (Quit asks about both). Options: ask | leave.
- **S-O3 (2197)** The save's QUESTION names no number (at the tab menu's `Save` it stands
  over another tab). Since the repair pass it says `this window` where there is no tab (the
  word of the note). Still open: name the tab by its number there too | leave.
- **S-O4 (2198)** Other sentences of the editor that say `this window` in a tab (the undo
  list's, a busy window's, a file changed on the disk) were not looked at (issue 2102, Open
  2, still open).

Confirm cards (a choice I had to make to build at all):

- **S-C1 (2200)** WHICH run asks: the run of an ASE-L session whose bench this tab or window
  holds (on screen or a level above) while no other tab or window holds that bench (the
  close takes the bench out of the editor). Ctrl+W on any other tab, on a second tab of the
  bench and on a block's tab beside the bench's closes as before (row B7). The box names and
  stops this bench's runs alone; with two benches running the other's goes on (row B5). The
  alternatives: ask in every tab that holds the bench | Quit's box whole (every run named
  and stopped).
- **S-C2 (2200)** The words at this door: `Then the schematic closes as it does at any
  other time.` and `at Ctrl+W` in the Simulation Log's last line. The alternative: the close
  button's words (`the window closes`, `at the close button`), untrue for a key and a tab.
- **S-C3 (2200)** `Stop it and close` closes the tab the key was pressed in, not the tab in
  front by then; a tab whose sheet was closed by another door meanwhile is not closed (rows
  B2, B6).
- **S-C4 (2198)** The way down's refusal (`carry_check()`) says the word too: the plan
  found the card's sentence in both functions; the card's example is the way up.
- **S-C5 (2197)** `since tab [4] read it` too: the note says the number at both places
  where it said `this tab`, and `go to that tab` before the cure; a window of its own is
  `window [n]`.

## What I ran, with the verdict lines

Every start behind `sh /home/analog/gbs15/R13/ok_to_run.sh && nice -n 15 ionice -c 3 ...`,
one at a time; the guard never waited (0 s). Logs: `/home/analog/gbs15/R13/S/*.log`, the
verdict lines in `final1.txt` to `final7.txt`, `batchA.txt`, `batchB.txt`,
`before_final.txt`.

The three new suites, last state (checks; every run `ALL PASS`):

| suite | display | `--nogui` | `--logdir` | Before, display |
|---|---|---|---|---|
| `test_save_note_names_the_tab_2197` | 9 | 3 | 9 | 4 red of 9 (Q1, T1, F1, W1) |
| `test_whole_sentence_says_tab_2198` | 11 | 6 | 11 | 4 red of 11 (W1, W2, W3, D1) |
| `test_ctrl_w_asks_while_bench_runs_2200` | 13 (also 13 at 1366x768) | 2 | 15 | 12 red of 13 in my run, 11 in the second reader's (B1 green; Z1 not stable there) |

The `skip:` lines, said: 2197 on `--nogui` skips Q1, Q2, T1, F1, W1, W9 (the question comes
only with a display); 2198 on `--nogui` skips W0, W4, W5, D2, W9; 2200 on `--nogui` skips
every row but N1 and N2 (no key, no session window, no box), on a display it skips N2, and
without `--logdir` it skips L1 and L2 (they ran on `--logdir`: green).

The family and what the greps found (checks on display / `--nogui` / `--logdir`, all `ALL
PASS` after the turned rows): 2096: 75 / 4 / 84. 2098: 29 / 2 / 38. 2099: 16 / 15 / 16. 2100:
20 / 19 / 20. 2102: 9 / 5 / 9. 2121: 32 / 5 / 32. 2077: 21 / 18 / 23. 1999: 89 / 58 / 89.
1951: 53 / 49 / 53. On the display arm alone (the callers of `close_schematic_window` and
the suites of the run box): 2097 (16), 1720 (137), 2105 (16), 2040 (32), 2008 (144), 2041
(15), 2104 (13), 2002, 1996 (35), 2173 (2), 2107 (16), 2050 (12), 2053 (12), 1979 (10), 2014
(13), 2054 (7), 1998 (34), 2051 (17), 1964 (20), 2171 (8), 2068 (21), 2013 (13).

Rows red before my change: none met. Every older suite above is `ALL PASS` after it;
`test_level_file_of_another_session_1999` (89) and
`test_descend_refused_without_autosave_1951` (53) were also run on the code before: both
`ALL PASS` (the other older suites were not run on the code before).

The fences, `--nogui`, as the last step: `test_issue_stamp` (102), `test_startup_quiz` (684),
`test_home_isolation` (123), `test_ase_saved_results_1705` (79), `test_registered_banner_1626`
(10), `test_ase_simchoice_1395` (31), `test_selflog_grep_guard` (391),
`test_descend_doors_1228` (31), `test_snprintf_fmt_1608` (48), `test_fluid_capture_1817`,
`test_no_untitled_litter` (21): all `ALL PASS`. `tclsh /home/analog/gbs15/R13/check_lists.tcl`:
two terminators, `hcases` 480 and `dcases` 445 entries, no entry twice, the bank complete.

## In the user's form (2200)

`/home/analog/gbs15/R13/S/reh/start.sh <name> 170 <WxH> probe.tcl` (the method of
`/home/analog/gbs15/R12/N2/start.sh`: the user's start line `./sky130A/run.sh
sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch` typed from the root
of a scratch copy of the workarea, a copy of the user's settings as the tenth round prepared
them, a private Xvfb under openbox, the real simulator through the user's link, 2 threads).
Steps as a hand makes them: the Tip of the day closed, Tools > `Launch ASE-L`, Session >
`Load State`, `ngspice_state1`, a click on the sheet, the run key, Ctrl+W (a key event on the
sheet) while `Status: Running`. At 1920x1080 and at 1366x768 (logs `reh/logs/a.txt`, `b.txt`,
`c.txt`):

- the box `A simulation is running` is whole on the screen (468x234), the topmost of
  xschem's windows, the keyboard on `Let it finish`; it names `“tb_bandgap” (ASE-L window
  4)`; nothing is closed, the title is still `xschem [3] - tb_bandgap.sch`;
- Return: the box goes, the run goes on, the keyboard is back on the sheet;
- Ctrl+W again, `Stop it and close`: `Status: Stopped`, the Simulation Log's last line `===
  stopped: this run was ended with Stop it and close, at Ctrl+W ===`, the title `xschem [3]
  - untitled-1.sch`;
- after the exit: the bench file of the scratch copy has the tree's md5, no autosave file,
  no line of `git status` under `sky130A`.

2197 and 2198 were not driven in the user's form (words only; their boxes are stood in for
in the suites).

The run of that state lasts about 7.7 s there (`reh/dur.tcl`, logs `d.txt`, `e.txt`): long
enough for a hand. Ctrl+W pressed AFTER the run has ended did nothing in that probe: the
plot had brought the Waveforms window forward over the pointer, and the editor's current
window was the viewer's (`.x1.drw`), the state issue 2121's Limits name ("the next keys are
still the Waveforms window's"); no box was up and no run was listed. Older, not this item's.

A look card for the user, typed as the probe typed it (rehearsed off screen at both sizes):

1. `./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`;
   close the `Tip of the day` if it is up.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, click
   `ngspice_state1`, `OK`.
3. Click once on an empty place of the sheet (the keyboard is then the sheet's), keep the
   pointer there, and press Ctrl+Alt+Shift+R. The ASE-L window reads `Status: Running` for
   about eight seconds.
4. While it reads `Status: Running`, press Ctrl+W. Expect the box `A simulation is running`
   with `“tb_bandgap” (ASE-L window 4)`, in front, the keyboard on `Let it finish`; the
   title bar still reads `xschem [3] - tb_bandgap.sch`.
5. Press Return: the box goes, the run goes on to `Status: Ready`, and the Waveforms window
   comes in front.
6. Bring the schematic window forward (click its title bar) and click an empty place of the
   sheet BESIDE the Waveforms window, and keep the pointer there; press Ctrl+Alt+Shift+R,
   then Ctrl+W, and touch nothing. When the ASE-L window reads `Status: Ready` the box goes
   by itself; the title bar still reads `xschem [3] - tb_bandgap.sch`. The Command window
   (bring it forward to read it; it may lie under the schematic window) shows, among its
   last lines, `No simulation is running any more, so the question of Ctrl+W is gone; the
   question itself stopped nothing and closed nothing (to close the schematic, click its
   sheet and press Ctrl+W).` The keyboard is back on the sheet, although the Waveforms
   window has come in front: press `w` and a wire starts at the pointer; press Escape.
7. Click the same place of the sheet again; press Ctrl+Alt+Shift+R, then Ctrl+W, and click
   `Stop it and close`: the ASE-L window reads `Status: Stopped`, the last line of the
   Simulation Log is `=== stopped: this run was ended with Stop it and close, at Ctrl+W
   ===`, and the title bar reads `xschem [3] - untitled-1.sch`.
8. To leave: File > `Quit Xschem`. xschem ends at once; nothing is asked (a state that was
   only loaded asks nothing at Quit).

Steps 1 to 8 as they stand here were typed once more in the last pass (`reh/card2.tcl`; see
`## Last pass` for the log). Without the click of steps 6 and 7 the two keys do nothing
after a run's end when the pointer is over the Waveforms window (the editor's keys go to
the window the pointer is over: issue 2121's Limit).

## The states beside the item, tried or not

Tried (rows): two tabs; a window of its own; the tab strip off; no display; the session log
on; the bench alone in the main window; a tab of another sheet; another tab brought in
front while the box is up; an edit made while the box is up; the bench's sheet closed by
another door while the box is up; the bench in two tabs under two spellings; two benches
running; a second Ctrl+W while the box is up; the door's name typed in the Command window;
1366x768; the close button on a tab during a run.
Not tried: a tab one level down in the bench; a block's tab beside the bench's tab; a campaign, `Re-run Point` and a run of the
Simulate button under way; the ASE-L window minimized; the Tip of the day on; a second
ASE-L session window on the same bench (both runs would be this bench's: by the rule both
are named and stopped); something in hand at Ctrl+W (the box is asked before anything is
given up: by the order of the lines in `close_schematic_window`, not by a row); twenty
tabs; a read-only library.

## Gaps I know of

- No look on the user's own X server (owed by the driver's rehearsal).
- The row S2200-C1 (the close button on a tab is as it was) is green after and cannot be
  read on the code before in this suite: there the tabs it needs were closed by the rows
  above. `test_close_button_tab_asks_2050` (green before and after) is the fence.
- 2198: of the whole sentences of `level_backup_return()` built from `who`/`Who`, my suite
  drives two (another session's file, the file gone); the copy not read back and the
  edits gone are read by rows U6 and L3 of `test_level_file_of_another_session_1999`.
- `doc/claude/TEST_LESSONS.md` not edited (R edits it in this batch): one lesson for the
  join is under "About my own runs".

## Findings

### F1 LOW (older, the session log; R's or JL's ground): Ctrl+W on the one sheet of the main window writes no line

Measured (`/home/analog/gbs15/R13/S/probe_log.tcl`, `--logdir`): one tab, no run, Ctrl+W: the
sheet is cleared to `untitled.sch` and the session log gets no line; a replay keeps the
sheet. On a tab the key's close writes `xschem new_schematic destroy .x1.drw`. Not changed
by this item (the close after `Stop it and close` writes what the key's close writes). A
card for the log's items, not built.

### F2 LOW, older (Quit's box too): two session windows on one bench; corrected

What I wrote here first ("the box names both and `Stop it and close` stops both") was not
measured and is not so. The second reader measured it in the user's form
(`/home/analog/gbs15/R13/Sv/logs/p9.txt`, rows `g:`): the same state opened in a second
session window beside the launched `(unsaved)` one share one run directory, so there is ONE
run (`Simulation > Run` in the other window is refused: `ase: a simulation is already
running for tb_bandgap_ase.raw; stop it first (Simulation > Stop)`). The run key starts it
in the later window; the box names the FIRST session window of the list that shares the
run, the one that does not read `Running`; `Stop it and close` stops the run that is under
way (the later window reads `Status: Stopped`, its log ends `... at Ctrl+W ===`, no
simulator is left, the tab closes). Not built: a card of the driver's. Two sessions with two
run directories were not driven in the user's form by the reader or by me; with the
stand-in simulator two states of one bench with a run directory each do run side by side
(row S2200-E3) and the box is about both.

## About my own runs

- One run of the 2200 suite stood for the whole of its `timeout 400` (23:40 to 23:47): a
  line of the SUITE, `xschem load -gui <bench>` in a main window that showed another sheet,
  waits at a box. Not the product's change: the suite now loads with a plain `xschem load`.
  I waited for the timeout; nothing was signalled. A lesson for `TEST_LESSONS.md` at the
  join: in a suite, `xschem load -gui` can wait at a box; load with the plain form.
- Two batches were moved to the background by the harness after 180 s, and the last run on
  the code before (three suites in a row, about three minutes) I started there myself and
  wrote this receipt meanwhile; each ended by itself before the next start, so there was
  one process tree of mine at any time.
- `/home/analog/g12t` was only read: its binary was started through `XSCHEM=` from this
  copy's launcher (its `git status` is empty).
- Nothing left behind: `git status --short` shows the files below only; the scratch homes
  of the rehearsal are removed by `start.sh`. The user's start line writes its session log
  into `/tmp` (`Xschem.log`, `Xschem.log.<n>`): the five that my rehearsal runs of the first
  pass wrote (told by their own first lines, which name `gbs15/R13/S/reh/`) I removed. Both
  the write and the removal were a fault of mine (the logs in `/tmp` are shared, and each
  start pushes somebody's log out of the ten kept); `reh/start.sh` now sets `TMPDIR` to a
  folder of its own for every start (see `## Repair pass`).
- The issue files 2096 and 2102 each got ONE sentence that points to 2197 and 2198 (their
  quoted sentences are no longer what the product says in a tab); their stamps and Open
  lists are as they were.

## What changed that nobody asked for

Against the code before, what a designer would notice beyond the three cards: the last
sentence of the box at Ctrl+W and `at Ctrl+W` in the Simulation Log (S-C2); the way down's
refusal says `tab` too (S-C4); for a window of its own the note says `window [n]` where it
said `this tab` (S-C5). Quit's box, the close button's box and every other door are word
for word and step for step as before (rows of 1979, 1998, 2014, 2050, 2051, 2054, 2105,
2107 green).

## Files (`git status --short`: 22 lines since the repair pass)

```
 M doc/claude/issues/1951-with-the-autosave-off-the-way-down-from-an-edited-sheet-is-refused-and-names-the-two-ways-out.md
 M doc/claude/issues/1999-two-xschem-on-one-bench-the-way-up-and-the-close-look-at-the-file-of-the-level-above.md
 M src/ase.tcl
 M src/ase_window.tcl
 M src/save.c
 M src/startup_quiz_bank.tcl
 M src/xschem.tcl
 M doc/claude/issues/2096-a-save-asks-first-when-another-tab-of-this-xschem-saved-the-file-since-this-tab-read-it.md
 M doc/claude/issues/2102-the-way-ups-short-form-says-tab-wherever-the-schematic-window-shows-tabs.md
 M tests/headless/test_descend_refused_without_autosave_1951.tcl
 M tests/headless/test_level_file_of_another_session_1999.tcl
 M tests/headless/test_no_at_a_save_writes_autosave_2098.tcl
 M tests/headless/test_save_asks_after_another_tabs_save_2096.tcl
 M tests/headless/test_way_up_short_form_says_tab_2102.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2197-the-note-after-a-no-at-the-saves-question-names-the-tab-by-its-number.md
?? doc/claude/issues/2198-the-whole-sentence-of-the-way-up-says-tab-wherever-the-schematic-window-shows-tabs.md
?? doc/claude/issues/2200-ctrl-w-on-a-bench-whose-simulation-runs-asks-as-quit-does.md
?? doc/claude/left_1915_batch/receipts/R12-S-fix.md
?? tests/headless/test_ctrl_w_asks_while_bench_runs_2200.tcl
?? tests/headless/test_save_note_names_the_tab_2197.tcl
?? tests/headless/test_whole_sentence_says_tab_2198.tcl
```

## What the driver must decide

1. S-C1: the narrowing of WHEN the box comes (only where the close takes the bench out of
   the editor; this bench's run alone). It is the builder's reading of "a bench's tab".
2. S-C2: the two new wordings (`Then the schematic closes ...`, `at Ctrl+W`).
3. S-C4: `carry_check()`'s sentence changed too (the ruling names both functions; the
   card's example is the way up).
4. S-O1: the three sibling doors onto a tab's close during a run (beside `rule 2050`).
5. The numbers: 2197, 2198 and 2200 are all used.

## Repair pass

The second reading (`/home/analog/gbs15/driver/verify13_S1.md`: 0 HIGH, 1 MEDIUM, 9 LOW) and
the driver's rulings (`/home/analog/gbs15/R13/rulings13_S.md`), by the rulings' numbers.

1. **F1, BUILT: the box follows the run.** `ase::ui::runquit_follow` (`src/ase_window.tcl`)
   is started where `ase::ui::runquit_ask` makes the box and looks every 300 ms while the box
   is up: when `ase::ui::runquit_runs` answers none it calls `ase::ui::runquit_answer finish`
   (the safe answer: nothing stopped, nothing closed, xschem not ended) and tells the Command
   window once through `ase::echo`, in the door's words (`ase::ui::lbl_runquit_ended`: Ctrl+W,
   File > Quit Xschem, the close button). 13 lines of code and one in `runquit_ask`. No answer
   of the box changed; the default and Escape are as they were. Rows S2200-E1 (Ctrl+W), E2
   (Quit), E3 (two runs of ONE bench, two states with a run directory each: one ends, the box
   stays, nothing said; the other ends: the box goes, the sentence once), E4 (the same at
   Quit with two benches). The sentence of the third door of the box (the close button that
   ends xschem: `... the question of the close is gone ...`) is read, not driven.
2. **F4, BUILT (the placing alone).** The door's script already carries the window the key
   was pressed in (`tab_run_close_again <window> <top sheet>`), so no new argument goes
   through another item's procs: in `ase::ui::runquit_ask` the box is a transient of that
   window's toplevel and is placed over it (`over`), whole on the screen; at Quit and at the
   close button `over` is the main window, as before. 2 new lines, 3 changed. Row S2200-P1.
3. **F10, BUILT, words only.** `save_saved_elsewhere_words` takes its word from
   `save_saved_elsewhere_who`, the helper of the note: `this window` for a sheet in a window
   of its own or with the tab strip off, `this tab` otherwise (and where no number is found).
   Nothing that decides, asks or writes changed: the proc returns a string and is read by
   `save_saved_elsewhere_ask` alone. The words do not sit in `level_backup_return()` or
   `carry_check()`: `src/save.c` is not touched by this pass (no rebuild). Rows S2197-K1
   (a tab: the old words, exact), K2 (a window of its own), K3 (the tab strip off, the main
   window). The rows of 2096, 2098, 2097 and 2113 that quote the question are all asked of a
   tab: they were NOT turned and are green as they stand (so they prove the tab's words are
   as they were). The quiz proof of `save-asks-after-another-tabs-save` quotes the new line
   of the proc.
4. **F6, accepted by the driver.** The three lines beyond strings in `level_backup_return()`
   and `carry_check()` choose words and nothing else: the second reader's proof is the diff
   of the two functions (`/home/analog/gbs15/R13/Sv/lbr_before.c`, `lbr_after.c`,
   `cc_before.c`, `cc_after.c`): no condition, write, return or order changed; `who` and
   `Who` are read only as `%s` arguments. No paper of this item answers the owed `rule 2040`.
5. **F5, not mine.** `## Join` says where the stop is made (`ase::ui::runquit_answer`) and
   that the item of the run's lines adds the session-log line there. Issue 2200's Limits say
   it.
6. **F3, not built; the receipt's F2 put right** (`## Findings`).
7. **F2, the look card corrected and typed again** (`## In the user's form (2200)`): 8 steps
   now (the new step 6 is the box that follows the run; the old 6 and 7 are 7 and 8).
8. **F7, F8.** Issue files 1951 (1 sentence) and 1999 (6) quote the sentences as a tab prints
   them now, with one line each saying that a window says `window`; `## Join` names every
   proc and function of the diff; the Before figure of the 2200 suite is what the two runs
   showed, Z1 named as not stable there; issue 2200's Limits say F5, the narrowing, the two
   session windows on one bench (F3) and the box with several runs; F4 is built, so it is
   under `What it does now`. No row for a fault left as a Limit.
9. **F9.** `reh/start.sh` sets `TMPDIR=<reh>/tmp.<name>` for every start: the three starts
   of this pass wrote their session log there (`reh/tmp.card1/Xschem.log`,
   `reh/tmp.card2/Xschem.log`, `reh/tmp.card3/Xschem.log`; the product's own word in step 1
   of each log). No file
   `/tmp/Xschem.log*` was written, moved or removed in this pass.
10. Cards S-C1, S-C2, S-C4: kept, nothing changed.

**Red on the handed-back code, green now.** S2197-K2, K3: `rp/hb_test_save_note_names_the_tab_2197.out`
(2 FAILED, 10 passed; K1 green there, as it must be). S2200-E1, E2, E3, E4, P1: one run of the
suite with the handed-back `src/ase_window.tcl` put back for that run and the built file
restored after it (`cmp` clean): `rp/hb3_2200.log`, `RESULT: 5 FAILED (13 passed)`. All seven
green now. (Logs and scripts of this pass: `/home/analog/gbs15/R13/S/rp/`.)

**The suites on the final code** (`rp/final2.txt`, `rp/final3.txt`; every start behind the
guard, one at a time; all `ALL PASS`):

| suite | display | `--nogui` | `--logdir` |
|---|---|---|---|
| `test_save_note_names_the_tab_2197` | 12 | 3 | 12 |
| `test_whole_sentence_says_tab_2198` | 11 | 6 | 11 |
| `test_ctrl_w_asks_while_bench_runs_2200` | 18 | 2 | 20 |
| `test_level_file_of_another_session_1999` | 89 | 58 | 89 |
| `test_descend_refused_without_autosave_1951` | 53 | 49 | 53 |
| `test_way_up_short_form_says_tab_2102` | 9 | 5 | 9 |
| `test_save_asks_after_another_tabs_save_2096` | 75 | 4 | 84 |
| `test_no_at_a_save_writes_autosave_2098` | 29 | 2 | 38 |

On the display also: the box's suites 1979 (10), 1998 (34), 2014 (13), 2051 (17), 2054 (7);
the campaign's box 1966 (25), 1946 (38); the two other suites that quote the save's question,
2097 (16) and 2113 (231). Fences on `--nogui`: `test_issue_stamp` (102), `test_startup_quiz`
(684), `test_home_isolation` (123), `test_registered_banner_1626` (10),
`test_selflog_grep_guard` (391), `test_no_untitled_litter` (21); `check_lists.tcl`: 480 and
445 entries, no entry twice, the litter suite last, the bank complete (487 questions);
`issue_stamp.tcl`: `ok (0 problems)`. The 2200 suite three times in a row at 1366x768
(`rp/rep_2200_1366.out`): 18, 18, 18. The `skip:` lines of the 2200 suite: N2 on a display,
L1 and L2 without `--logdir`, every row but N1 and N2 with no display.

**Two slips of mine in this pass, both found before the last runs.** (a) The block that places
the box stands twice in `src/ase_window.tcl`, word for word: in `ase::ui::runquit_ask` and in
the campaign's box. My first edit replaced both, so the campaign's box lost its placing and
got a second copy of the two new procs. Found by reading the diff against the handed-back
file; the campaign's box is restored byte for byte (the diff of the file against the
handed-back one is now inside `ase::ui::runquit_ask` and the two new procs only), and the
suites of the campaign's box (1966, 1946) and every suite of the run's box were run again
after it. The first typing of the card (`reh/logs/card2.txt`, 1366x768) was made with that
slip in; the second (`reh/logs/card3.txt`, 1920x1080) after it was out: the same answers at
every step. (b) The sentence I added to the quiz question `ctrl-w-asks-while-the-bench-runs`
made its explanation 445 characters (row A9 of `test_startup_quiz`: 420 at most): shortened
to 413, the fence green.

**Counts.** Autosave files in the copy (`find /home/analog/g13s -name '*~.sch' -not -path
'*/.scratch/*' | wc -l`): 0. `git status --porcelain`: 22 lines (the 20 of the first pass and
the issue files 1951 and 1999). `/home/analog/g12t`: 0 lines, only read. The newest of the ten
`/tmp/Xschem.log*` is older than this pass's start and none of them names my folder.

**A new thing seen, not built in this pass.** With several runs under the box, a run that
ends while another goes on was still named by the box until all had ended, and the sentence
said at the end was in the singular. (Both are cured in the last pass: the box's words are
set again when its list becomes shorter, and the sentence is neutral.)

**About my runs in this pass.** Two runs of the 2200 suite ended at their `timeout` (the
first on the handed-back code through `run_suites.sh`, 200 s; the second a direct start,
170 s): a line of the SUITE'S new rows closed a tab from another tab and then waited at a
box; repaired in the suite (switch to the tab first). Nothing was signalled by me. Each of
the two left the folder xschem keeps for its undo files in `/tmp`
(`/tmp/xschem_emergencysave_untitled_6S6KHFhiXK` is named in my own log; the other's name I
do not know): not removed, because `/tmp` is not mine to clean. One run of the suite was
made with the handed-back `src/ase_window.tcl` copied over the built one and copied back
after it (both copies in `rp/`): one process tree at any time, the file compared after.

## Last pass

The closing read (`/home/analog/gbs15/driver/verify13_Sc.md`: 0 HIGH, 1 MEDIUM, 7 LOW) and
the driver's last rulings (`/home/analog/gbs15/R13/rulings13_S_last.md`), by their numbers.
Product code: `src/ase_window.tcl` only (`ase::ui::runquit_ask`, `ase::ui::runquit_follow`,
`ase::ui::lbl_runquit_ended`, the array's first line): 27 lines of code new, 9 gone, against
the file as it stood (`rp/s2/src/ase_window.tcl`, a copy in my folder). The campaign's box is
byte for byte the handed-back one. Logs and scripts of this pass: `/home/analog/gbs15/R13/S/rp/`
(`lp*`, `last*`) and `/home/analog/gbs15/R13/S/reh/` (`ten.tcl`, `card2.tcl`, `logs/`).

1. **F1, BUILT: the box that takes itself down gives the keyboard back.** `ase::ui::runquit_ask`
   notes the widget that holds the keyboard just before the box is made (`runquit(kbd)`).
   When `ase::ui::runquit_follow` takes the box down and the keyboard is in the box at that
   moment, the keyboard goes to the noted widget (when that is gone: the sheet of the window
   the door's script names, the main window's at Quit and at a close button; a tab's sheet is
   drawn in the main window's), by a plain `focus`, and once more at the next idle moment.
   Nothing is raised. When the keyboard is not in the box at that moment it is left where it
   is. A hand's answer is not changed. ONE THING BEYOND THE RULING'S LETTER, for the driver
   to see: the first `focus` is made BEFORE the box is destroyed, not after it. Made after,
   the window manager, which sees its focused window destroyed, hands the keyboard to the
   window it had active before (the Waveforms window) some milliseconds later, after the
   idle moment; made before, the box is no longer the window manager's focused window when
   it goes, and there is nothing to hand over. The second `focus` at the idle moment is as
   ruled.
2. **The sentence, BUILT as ruled:** one neutral form for the three doors, word for word the
   ruling's (`ase::ui::lbl_runquit_ended`). No code for F2. The rows, the tip of the day (its
   proof quotes the new head; its explanation did not quote the old sentence), issue 2200
   and the look card have the new words.
3. **F3, BUILT, one condition:** while `ase::campaign_under_way` answers a campaign the timer
   leaves the box up and looks again. Row S2200-R1 (the closing reader's stand-in).
4. **F8, BUILT (4 new lines):** `runquit(n)` holds the number of runs the box's words name;
   when the list of the runs it is about has become shorter and is not empty,
   `ase::ui::runquit_follow` sets the box's text again from the runs still under way
   (`ase::ui::lbl_runquit_text`). Read in row S2200-E3 (`2 simulations are running: ...`,
   then `A simulation is running: “bench” (ASE-L window n).`).
5. **F5:** row S2200-E1 reads, 0.8 s after the box came up, that the box is up, the run under
   way and nothing said.
6. **F6, F7:** issue 1999's quoted sentences say `tab` throughout (the reader's five places
   and the status line of the copy that could not be read back, the same kind); the look
   card's step 6 says that the Command window shows the sentence, that it may have to be
   brought forward, and that the keyboard is back on the sheet (`w` starts a wire); issue
   2200's Limits say where the keys go with the pointer under the Waveforms window, that a
   window of its own closed by another door leaves the box up until the run ends, and that
   Ctrl+W asks nothing while a campaign runs anywhere.
7. Not built, the driver's cards: as ruled.

**The rows.** On the code as it stood (the copy in my folder, started through
`XSCHEM_SHAREDIR`: `rp/xs2.sh`; no file of the copy was swapped): `rp/lp_asis_2200.log`,
`RESULT: 7 FAILED (14 passed)`. Red by what the product does: S2200-K1 (the keyboard after
the box went was on `.x3`, the Waveforms window's, not on the sheet) and S2200-R1 (the box
gone 0.9 s after the campaign came under way, the bench's run still under way). Red by the
words: E1, E2, E4 (the sentence), E3 (the sentence and the box's words after one of two
runs ended), K2 (the sentence; its keyboard is a guard: it stayed where the hand put it
there too). All green now.

**A control copy** (`rp/m1/src/ase_window.tcl`, in my folder: this pass's code with the one
condition changed so that the box goes as soon as fewer than two runs are under way; started
through `rp/xm1.sh`): the 2200 suite is `RESULT: 5 FAILED (16 passed)`, red in S2200-E1 (the
line ruling 5 asked for), E3, E4, R1 and K1 (`rp/lp_m1_2200.log`).

**The suites on the final code** (`rp/last.txt`; every start behind the guard, one at a
time; all `ALL PASS`):

| suite | display | `--nogui` | `--logdir` |
|---|---|---|---|
| `test_save_note_names_the_tab_2197` | 12 | 3 | 12 |
| `test_whole_sentence_says_tab_2198` | 11 | 6 | 11 |
| `test_ctrl_w_asks_while_bench_runs_2200` | 21 | 2 | 23 |
| `test_level_file_of_another_session_1999` | 89 | 58 | 89 |
| `test_descend_refused_without_autosave_1951` | 53 | 49 | 53 |
| `test_way_up_short_form_says_tab_2102` | 9 | 5 | 9 |
| `test_save_asks_after_another_tabs_save_2096` | 75 | 4 | 84 |
| `test_no_at_a_save_writes_autosave_2098` | 29 | 2 | 38 |
| `test_ase_campaign_form_and_close_1966` | 25 | 2 | 25 |
| `test_ase_campaign_stop_and_front_1946` | 38 | 18 | 38 |

`test_startup_quiz` on `--nogui`: 684. `tclsh tests/headless/issue_stamp.tcl`: `ok (0
problems)`. The 2200 suite's `skip:` lines: N2 on a display, L1 and L2 without `--logdir`,
every row but N1 and N2 with no display; S2200-K1 has two named skips of its own (no window
manager live; no place of the sheet in view), neither met in these runs.

**Where the keyboard was after the box took itself down, in the user's form** (`reh/ten.tcl`:
the user's start, the real simulator, the pointer kept on a place of the sheet beside the
Waveforms window, Ctrl+W during the run, nothing touched; ten ends in a row at each size):

| screen | Tk's keyboard window | the window manager's active window | on top | `w` then |
|---|---|---|---|---|
| 1366x768 (`reh/logs/ten1366.txt`) | `.drw` in 10 of 10 | the schematic's in 10 of 10 | the Waveforms window (nothing raised) | the wire command starts on the sheet, 10 of 10 |
| 1920x1080 (`reh/logs/ten1920.txt`) | `.drw` in 10 of 10 | the schematic's in 10 of 10 | the Waveforms window | the wire command starts on the sheet, 10 of 10 |

After the tenth end at each size, Ctrl+W with the pointer where it was closed the schematic
(`xschem [3] - untitled-1.sch`). The closing reader measured the Waveforms window's in 8 of
10 on the code as it stood. Every key is a generated Tk event (no tool for real keys on this
machine, as the reader says).

**The look card, steps 1 to 8, typed once more as it stands above** (`reh/card2.tcl`, log
`reh/logs/card4.txt`, 1366x768, the session log in `reh/tmp.card4/`): each step as written;
at step 6 the box went by itself, the keyboard was on the sheet, the Command window showed
the sentence once (its last line there), `w` started the wire command and Escape ended it;
at step 7 `Status: Stopped`, the log's last line, `untitled-1.sch`; at step 8 xschem ended at
once with exit code 0.

**Not done, not driven.** The row S2200-K1 models the order that decides with a window of the
suite's own (it is given the window manager's keyboard for a moment while the box is up, and
the keyboard is put back in the box), not with the plot itself; the plot itself is the ten
ends above. The close button's sentence and the fall-back to the door's sheet (the noted
widget gone) are read, not driven. A minimized schematic window at the take-down: not
driven. F2 has no code, as ruled.

**A red I made and repaired in the suite, not in the product.** After the chain above, the
2200 suite run three times at 1366x768 was red three times (`rp/last_rep_2200_1366.out`:
`the suite raised: bad window path name ".x2.drw"`): row K1 leaves the pointer on the main
window's sheet, and row P1 took "the window of its own" from the editor's current window,
which follows the pointer; at that screen size the new window does not come up under the
pointer. P1 now finds its window by what it is (a sheet widget outside the main window, on
the bench) and puts the pointer into it. After it: three times at 1366x768 21, 21, 21
(`rp/last_rep2_2200_1366.out`), and the three arms at the default screen once more: 21 / 2 /
23 (`rp/last2_2200*.out`). The product did not change after the chain.

**About my runs in this pass.** One start of the 2200 suite raised in MY new rows (a tab's
sheet has no widget of its own name: the row and the product's fall-back now use the main
window's sheet); no run ended at its `timeout`; nothing was signalled; one process tree at
any time. Older code was run from copies in my folder (`rp/s2`, `rp/m1`); no file of the
copy was swapped. The four starts in the user's form wrote their session logs into
`reh/tmp.<name>/`; no file `/tmp/Xschem.log*` was written, moved or removed, and no folder
`/tmp/xschem_emergencysave_*` was removed.

## The driver's own check (after the last pass)

Run by the driver on the copy as handed back (`make -C src`: nothing to compile), 04:18 to 04:26 MST on 12
December 2026, one start at a time. Outputs: `/home/analog/gbs15/R13/own/S_a.out`, `S_b.out`, `S_c.out`.

- The item's three suites, the five turned suites and the two suites of the campaign's box, `--nogui` /
  display / `--logdir`: 30 runs, all PASS (2197: 3/12/12; 2198: 6/11/11; 2200: 2/21/23).
- Twelve neighbour suites on the display (the doors of issues 1979, 1998, 2014, 2051, 2054, 2097, 2040,
  2113, the run key's suites of issues 2121, 2081, 2080, 2125): all PASS.
- Six fences without a display (the tips of the day, the issue stamps, the home, the banner, the log
  guard, the litter): all PASS. `ISSUE-STAMP: ok (0 problems)`; the lists complete, no name twice;
  autosave files 0.
- Owed to the user's eyes (not measurable here): on the user's Windows X server, whether the `focus` that
  gives the keyboard back to the sheet brings the schematic window in front of the Waveforms window the
  plot has just raised. Under openbox it does not.
