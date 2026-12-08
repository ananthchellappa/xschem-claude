# R9-C: the close button of the last window asks as Quit does; a sheet edited after its No is asked about again; a run of the Simulate button is asked about

Item C of the ninth round (8 December 2026). Cards: `close-button-of-the-last-window-asks-differently-from-quit`
(`asquit`), `edit-made-after-a-no-at-quit-is-dropped-unasked` (`ask`),
`run-from-the-editors-simulate-button-is-cut-at-quit-unasked` (`ask`). Issues **1997** (the first card) and **1998**
(the other two); both numbers are used. Tree `/home/analog/g9c`, nothing committed. Probes, logs and the runs in the
user's form: `/home/analog/gbs15/R9/C/` (`logs/`, `reh/`).

## Procs and C functions changed or added (full names)

Changed:

- `session_close_ask` (src/xschem.tcl): a close that ends xschem calls `quit_xschem` and returns 0; the test of
  `ase::ui::close_ask_sessions` and the call of it are gone from this proc.
- `hierarchy_answer_stands` (src/xschem.tcl): one more optional argument, `win`; a `no` stands only while the mark
  noted beside it is the sheet's mark now.
- `hierarchy_ask` (src/xschem.tcl): carries the mark of a standing answer, notes the mark beside a `no`, takes the
  first sentence of the box from `hierarchy_ask_head`.
- `quit_xschem` (src/xschem.tcl): two lines between `quit_ask_all` and `quit_carry`: the boxes of a running campaign
  and of a running simulation are looked at once more (a sibling, below).
- `quit_ask_all` (src/xschem.tcl): two lines in the loop over the other windows (the window handed to
  `hierarchy_answer_stands`, the mark carried), and its header comment.
- `ase::ui::runs_under_way`, `ase::ui::lbl_runquit_text`, `ase::ui::runquit_answer` (src/ase_window.tcl): a run of the
  Simulate button is listed as `{{} id button window cell}`, named, and stopped its own way.
- `xschem()` (src/scheduler.c), the arm `get`: the new getters `edit_marks` and `level_moves`.
- `descend_schematic()`, `go_back()` (src/actions.c), `descend_symbol()` (src/save.c): each raises `level_move_seq`,
  a new global of src/actions.c (no header was changed).
- `ase::ui::runquit_ask` (src/ase_window.tcl): the agreement of `Stop it and close` leaves out only the runs it
  stopped.
- `ase::ui::campquit_ask`, `ase::ui::campquit_answer` (src/ase_window.tcl): the agreement of the campaign box's
  `Stop it and close` leaves out only the campaign it stopped (the last small pass, below).
- Comments only: above `run_close_ask`; one line of `main_window_close`.

Added: `hierarchy_edit_mark`, `hierarchy_ask_head`, `hierarchy_level_moves`, `simulate_runs_under_way`
(src/xschem.tcl).

The last five entries of the first list and `hierarchy_level_moves` came after the second reader's report; the
section "What the second reader found" below says which change answers which finding.

No Tcl variable is read by name in C (row V1 of `test_fluid_capture_1817` is not touched). No argument list was changed
except the optional one above; no suite stands in for `hierarchy_answer_stands` (`grep` over `tests/`).

## What is built

### "Today", measured first on the unrepaired code (`/home/analog/gopw`)

- Card 1: as the card says. `suite.sh before test_close_button_quits_1997`: the close button of the last window asks
  with the engine's box (`box:tb.sch`, `box:blk.sch, tb.sch`), `OK` ends and drops, the order with a session is `Save
  State?` first.
- Card 2: as the card says for the form `Save State` (`suite.sh before test_quit_asks_again_1998`: two questions
  where three are due). The card also names the boxes `A simulation is running` and `A campaign is running`: no `No`
  can stand under those. They come up before any question about a sheet, and their `Stop it and close` presses the
  door again from its first question (`quit_xschem`, by reading; `p1_more.tcl`, d: an edit made under the box is
  asked about by the pressed-again door).
- Card 3: **the card's "Today" holds only for a simulator that prints.** `t3.sh before chatty`: a stand-in that prints
  a line five times a second is gone when xschem has ended and did not reach its end. `t3.sh before silent`: a stand-in
  that prints nothing RUNS ON after xschem has ended and reaches its end. So a run in a terminal window (the shipped
  default `Ngspice interactive`: the terminal prints nothing to xschem) was never cut, and a batch run with its output
  in a file was not cut either. What that led to is under "What the driver must decide", D3 and D4.
- In the user's own settings on this machine the Simulate button starts nothing: the default command starts `xterm`,
  and no terminal program is installed (F1).

### Issue 1997 (card 1)

When the close button of the main window would end xschem (`xschem get close_ends`), `session_close_ask` hands the
close to `quit_xschem` (after the box of a running simulation, asked with the close button's own words). It is the one
function of Quit's road; nothing of it was copied. The three close scripts (`main_window_close` and the two scripts for
the tabbed interface off in `setup_tabbed_interface` and `build_widgets`) call `session_close_ask` as they did and were
not changed. With another tab or schematic window open the button does what it did (`session_close_ask` returns 1, the
caller runs `xschem exit closewindow`).

### Issue 1998, part 1 (card 2)

`xschem get edit_marks` gives, for every tab and window and every level each holds, a mark with no switch: for the
sheet on screen `edits <window_number> <modify_seq> <cur_undo_ptr>`, for a sheet above `file <window_number> <a sum
over the autosave file's bytes> <the file's stamp>` (the last state; the number and the sum came with the repairs
below).
`hierarchy_ask` notes the mark beside each `no`; `hierarchy_answer_stands` lets a `no` stand only while the mark is the
same; the look-again of `quit_ask_all` then asks about that sheet a second time, and the box's first sentence says why
(`hierarchy_ask_head`). Only the sheet that changed is asked about again: with the block and the bench both answered
`No` and the block edited afterwards, the bench is not asked about twice (row M3).

### Issue 1998, part 2 (card 3)

`simulate_runs_under_way` lists the runs of the editor's Simulate button (every door to `simulate`: the button, the
toolbar, `xschem simulate`): a window's `tctx::<window>_simulate_id` whose pipe is open. `ase::ui::runs_under_way`
appends them, so the box of issue 1979 comes up at both doors, names the sheet and the button, and says the run is
stopped as a second press of the button stops it. `Stop it and close`: `kill_running_cmds <id> -15`, the button's own
stop; the process number is read from the open pipe at that moment (COMMON point 34: an un-reaped child of this
xschem). A run in a terminal window is not listed (D3).

### A sibling cured in the same pass: a run started WHILE a question of Quit is up

Quit asked about what was under way once, before its first question. Under the form `Save State` (no grab) the
Simulate button can be pressed; after `OK` in the form xschem ended and that run was cut, unasked: the same loss card
3 is about, by the same cause as card 2 (Quit looked once). `quit_xschem` now looks at the two boxes once more after
the last question and before anything is carried out; a box that comes up ends the Quit with nothing closed. Row R8
was seen red on THIS copy before the two lines (`{save:bench.sch state? 0 1 1 0 1 {}}`: no box, xschem ended, the
autosave file removed) and is red on the unrepaired code with its group. The same look is taken for a campaign
started that way; that was not driven.

### The rows, and how each was seen red

`/home/analog/gbs15/R9/C/suite.sh before <suite> [--nogui]` runs the suite file of this copy on the binary and the Tcl
of `/home/analog/gopw`; logs `logs/suite.<suite>.before.*.log`.

- `tests/headless/test_close_button_quits_1997.tcl` (display arm alone; without a display it prints one `skip:` line):
  red on the unrepaired code: A1 A2 A3 A4 B1 B2 D1 D2 E1 F1 F2 (the box that cannot save where `Ask Save` is due,
  `quit_xschem` not called, the edit not saved at `Yes`, `Save State?` before the sheet). Green on both codes, as they
  must be: C1 C2 C3 C4 (the doors that stay as they are).
- `tests/headless/test_quit_asks_again_1998.tcl` (both arms): red on the unrepaired code: M1 M2 (no such getter), M3
  M5 M5b M6 (two questions where three are due), M4 (it follows M3's end), then group M stops at M7 (no mark in the
  answers; M8 is not reached); N1 N2 N4 N5 N6 (no second question); R1 (no box), then group R stops at R2 (the
  missing proc; R3 to R9 are not reached). Green on both codes, as it must be: N3 (nothing edited under the form: one
  question, no over-asking). R6 (a run in a terminal window is not asked about and goes on) is not reached by the
  suite on the unrepaired code; `t3.sh before term` and `t3.sh after term` measure it on both: not asked, and the
  stand-in in its stand-in terminal reaches its end after xschem has ended.
- Rows of older suites brought to the new road: `test_ase_campaign_form_and_close_1966` CE2 (it called
  `session_close_ask` with one window open, which now ends xschem: the suite gave NORESULT; `quit_xschem` is stood in
  for there), CB2 and CB3 (the order, the box), and the poll's arm for `Ask Save`; `test_file_doors_ask_1959`
  `press_close`, C3 C4 C8 (they held the engine's box at the close button from inside a block; the suite timed out on
  the real `Ask Save`). Their meaning is kept: the close asks about the sheet above whatever the autosave setting says.

### The user's form (their start line on a scratch workarea, a copy of their settings, the Tip of the day on)

`reh/start.sh` (the eighth round's, on this copy), scripts `reh/sc/c9a.tcl` and `c9b.tcl`, records
`reh/look-c9a_1920.log`, `look-c9a_1366.log`, `look-c9b_1920.log`, `look-c9b_1366.log`.

- c9a, both screen sizes: V4 deleted by a click and Delete; the close button: `Ask Save` (`Schematic "tb_bandgap.sch"
  has unsaved changes.` / `Save changes before quitting?`, buttons `Yes`, `Cancel`, `No`, all in view, keyboard on the
  box); `Cancel`: all as it was. With the session unsaved: `No`, then `Save State?` comes second; `Cancel`: the edit,
  the autosave file and the session window are there. Then `No`, `Yes` at `Save State?`, and under the form `Save
  State` (no grab) V1 deleted by a click and Delete, `OK` in the form: the state is saved and the second question
  comes up, in view at 1366x768 (411x147+257+543): `Schematic "tb_bandgap.sch" has changed since you answered No for
  it.` `Cancel`: both edits, the mark and the autosave file are there. The close button once more, `No`: xschem ended
  (exit 0), no autosave file left in the scratch workarea.
- c9b, both sizes: Simulate as the user has it: a box `Can not execute 'xterm -e {...}'` (F1). With `Ngspice batch`
  the run of this bench was over within 2.5 s, too soon to be asked about; a stand-in that prints takes its place. File
  > `Quit Xschem`: the box `A simulation is running`, 468x251, in view, keyboard on `Let it finish`; `Let it finish`:
  the run goes on. The close button: the same box with the close button's sentences; `Stop it and close`: the
  stand-in is gone before its end and xschem ended.

### The cures the sentences name, followed by hand

- `Quit again when it has ended` / `Close again when it has ended`: after `Let it finish` the door pressed again asks
  again while the run goes on (row R3 presses Quit a second time); when no run is under way the door goes on.
- `as a second press of the Simulate button stops it`: the signal is the one `simulate_from_button` sends.

### States beside the item that were driven, and what each did

| state | what it did |
|---|---|
| a second tab behind, the close button | closes the tab in front, asks with the engine's box, `quit_xschem` not called (C1, C2) |
| File > `Close schematic`, `Close tab` | the engine's box, as before (C3, C4) |
| a block one level down, the bench edited above | one `Ask Save` each at the button (B1, B2); second question only for the sheet that changed (M3) |
| the tabbed interface off | the same road (F1, F2; CB1b of the 1966 suite) |
| the tabbed interface off, a second schematic window open, both edited | the main window's close button asks with the engine's box and `OK` brings the other window's sheet in, the same on both codes; with that one window left the button takes Quit's road and `Yes` saves (`p5_windows.tcl`, both trees) |
| an unsaved session; two unsaved sessions; session windows minimized | the sheets first, then one `Save State?` each, in view (D1, D2; CB1 to CB10 of the 1966 suite) |
| a run of ASE-L, a campaign under way at the button | the suites `test_ase_run_asks_at_close_1979`, `test_ase_campaign_stop_and_front_1946`, `..._says_why_1947`, `..._rerun_running_dash_1985` pass on both arms; not driven by hand |
| an edit made while the box of a run is up at the button | `Stop it and close` presses the button again and `Ask Save` asks about that edit (`p1_more.tcl`, d) |
| a `Yes` whose file cannot be written | the close stops, the save's sentence is said (E1) |
| `Yes`, then `No` at `Save an empty sheet?` | the close stops, the file as it was (`p3_empty.tcl`) |
| a wire being drawn, the sheet edited, the button, `Cancel` | the wire is in hand still, on both codes (`p1_more.tcl`, g) |
| a symbol being placed, or a move under way, on a sheet with no edit, the button | nothing is asked and xschem ends, the same on both codes (`p6_inhand.tcl`) |
| the sheet edited and a symbol being placed, the button, `Cancel`, then `Yes` | `Cancel`: the symbol is in hand still. `Yes`: the saved file holds the symbol, put down (F5) |
| the close button pressed a second time while `Ask Save` of the first press is up | the second press comes back at once, nothing changed (`p2_twice.tcl`, 1) |
| the close button pressed a second time under the form `Save State` of the first press | everything is asked again and the second answers are carried out (F3) |
| the last window minimized, its close request sent, the sheet edited | `Ask Save` comes up mapped, whole on the screen, with the keyboard; `Cancel` leaves the window minimized with its edit; on the unrepaired code the engine's box does the same (`p4_iconic.tcl`, both trees, under openbox) |
| the autosave off | the second question comes all the same (N4); the close from inside a block asks about the sheet above (C4 of the 1959 suite) |
| a tab that is not in front, answered `No`, edited under the form | asked a second time, in front while asked (N5) |
| an Undo instead of an edit after the `No` | asked a second time (M6) |
| two tabs with a Simulate run each | one box, `2 simulations are running`, both stopped (`p1_more.tcl`, b) |
| the run's tab closed while it runs | still listed, the box names no sheet, stopped (`p1_more.tcl`, c) |
| a run in the foreground (the button waits for it; the window is marked busy) | the box comes, `Stop it and close` ends the run, the mark comes off the window, xschem ends (`p1_more.tcl`, a) |
| a run that reports at its end (`Status`) | the stop brings `View data` with `Failed: ... child killed: software termination signal` (`p1_more.tcl`, f) |
| a run in a terminal window (stand-in terminal) | not listed, not asked, goes on after Quit (R6) |
| a Simulate run started under the form `Save State` of a Quit | the box comes before anything is closed; `Let it finish` leaves all (R8, R9) |
| no display | nothing is asked there, as before; the rows M run on both arms |

Not met by this item: a second ASE-L session window's status line (nothing is written there), a read-only library, a
run directory that cannot be written, twenty tabs (no tab is made), an older file (no stored value is read another way).

### Tip-of-the-day questions

Topic `Leaving xschem` is full (six). New topic **`Quit and the close button`**, three questions:
`close-button-last-window-can-save`, `quit-asks-again-after-no`, `quit-asks-about-simulate-button-run`. Corrected,
because the change made them wrong: `close-button-asks-save-state` (its first option said `Save State?` is asked
FIRST) and `close-in-block-asks-autosave-off` (its explanation named the engine's box for the close button).

### What changed that nobody asked for (against the unrepaired Tcl and binary)

1. The words at the close button are Quit's: `Save changes before quitting?`, and the road's lines in the Command
   window begin `Quit:` (D1).
2. A close button pressed while a window is inside a netlist or a print (`walk_hold`): the refusal is now Quit's
   sentence in the Command window (by reading; the suite `test_netlist_holds_window_1924` passes on both arms).
3. A run of the Simulate button that printed nothing ran on after xschem; now the box asks about it (D4). A run in the
   foreground is asked about too.
4. A report window `View data` can come up at `Stop it and close` (the button's own stop brings the same).
5. `session_close_ask` no longer returns 1 for a close that ends xschem: a caller that expects the old answer would
   end xschem through it (the one such caller in `tests/` was CE2).

## What was run, both arms, before the second reader (the runs after the repairs are in the section on the second reader, below)

`/home/analog/gbs15/R9/C/final.sh`, 11:56 to 12:05, the load average between 14 and 19; every suite through
`tests/headless/run_suites.sh` with `env -u DISPLAY AUDIT_DISPLAY=private`, one at a time; its record is
`/home/analog/gbs15/R9/C/logs/final.out`. Nothing was rerun for a timeout.

| suite | display arm | no display |
|---|---|---|
| `test_close_button_quits_1997` (new, `dcases`) | ALL PASS (15 checks) | ALL PASS (0 checks, one `skip:`) |
| `test_quit_asks_again_1998` (new, both lists) | ALL PASS (25 checks) | ALL PASS (9 checks) |
| `test_quit_asks_first_1978` | ALL PASS (38 checks) | ALL PASS (23 checks) |
| `test_ase_run_asks_at_close_1979` | ALL PASS (10 checks) | ALL PASS (4 checks) |
| `test_ase_campaign_form_and_close_1966` (rows changed) | ALL PASS (25 checks) | ALL PASS (2 checks) |
| `test_file_doors_ask_1959` (rows changed) | ALL PASS (63 checks) | ALL PASS (16 checks) |
| `test_close_other_window_1720` | ALL PASS (137 checks) | SKIP (a display-only suite) |
| `test_discard_removes_autosave_1980` | ALL PASS (41 checks) | ALL PASS (17 checks) |
| `test_ase_campaign_stop_and_front_1946` | ALL PASS (38 checks) | ALL PASS (18 checks) |
| `test_ase_campaign_says_why_1947` | ALL PASS (17 checks) | ALL PASS (7 checks) |
| `test_ase_campaign_rerun_running_dash_1985` | ALL PASS (31 checks) | ALL PASS (13 checks) |
| `test_drag_abort_backup_1716` | ALL PASS (112 checks) | ALL PASS (74 checks) |
| `test_netlist_holds_window_1924` | ALL PASS (133 checks) | ALL PASS (17 checks) |
| `test_block_beside_bench_question_1961` | ALL PASS (17 checks) | ALL PASS (3 checks) |
| `test_wave_tabs` | ALL PASS (174 checks) | ALL PASS (56 checks) |

The fences, no display, last: `test_issue_stamp` (102), `test_home_isolation` (123), `test_startup_quiz` (458),
`test_ase_saved_results_1705` (79), `test_registered_banner_1626` (10), `test_ase_simchoice_1395` (31),
`test_fluid_capture_1817`, `test_suite_watchdog_1403` (40), `test_no_untitled_litter` (21): ALL PASS each.

With the action log on (`run_suites.sh --logdir`): `test_close_button_quits_1997` (15), `test_quit_asks_again_1998`
(25), `test_quit_asks_first_1978` (38): ALL PASS each.

`tclsh /home/analog/gbs15/R9/check_lists.tcl /home/analog/g9c`: both lists end at `test_no_untitled_litter`, no entry
twice; the quiz bank is complete, no id twice. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

After that pass only papers changed (this receipt, and one Limits line of issue 1997); `test_issue_stamp` was run
again after it: ALL PASS (102 checks). The run in the user's form `c9a` at 1366x768 was repeated after
the last change to the code (`reh/look-c9a_1366.log`).

The full regression was not run (the driver's).

## Files changed (`git status --short`, the last state)

```
 M src/actions.c
 M src/ase_window.tcl
 M src/save.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.tcl
 M tests/headless/test_ase_campaign_form_and_close_1966.tcl
 M tests/headless/test_file_doors_ask_1959.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1997-the-close-button-of-the-last-window-asks-as-quit-does.md
?? doc/claude/issues/1998-quit-asks-again-after-a-no-and-about-a-run-of-the-simulate-button.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md
?? doc/claude/left_1915_batch/receipts/R9-C-fix.md
?? tests/headless/test_close_button_quits_1997.tcl
?? tests/headless/test_quit_asks_again_1998.tcl
```

`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy as it was handed over; it is not this item's.

## Gaps I know of

- Something in hand at the close button: a wire being drawn, a symbol being placed and a move under way were driven
  (the table above, F5); a text or a pin being placed and a copy under way were not.
- A campaign under way at the close button of the last window: through the registered suites only. A campaign or a
  run of ASE-L STARTED under a question of the Quit: the second look is the same call as for the button's run (R8),
  not driven.
- The second question with the tabbed interface off (separate windows): not driven; N5 drives a tab.
- No terminal program is installed here: the run in a terminal window was measured with a stand-in that prints
  nothing. The real batch run of the user's bench was too short to be asked about; the box was read with a stand-in.
- `No` at `Save an empty sheet?` is a probe (`p3_empty.tcl`), not a row: the question is asked only of a hand in a
  session a person drives, which a suite is not.
- A sheet ABOVE the one on screen is marked by its autosave file. When another xschem writes that file between the
  `No` and the look-again, the sheet is asked about a second time and the box says it changed (true of the file, not
  of this window's edits). Not driven; now in issue 1998's Limits.
- A second run started in a window whose first run still goes on (only `xschem simulate` typed or run by a script can
  do it; the button stops the first): the window then holds the second run's number, and the first is neither listed
  nor stopped. By reading; now in issue 1998's Limits.

## What the second reader found, and what was changed for it (8 December, 12:37 to 13:05)

Report `/home/analog/gbs15/driver/verify9_C.md`, rulings `/home/analog/gbs15/R9/rulings9_C.md`. Each finding was
reproduced on this copy first with the reader's own probes (copies in `/home/analog/gbs15/R9/C/v/`, logs there):
`v2d_reopen_hand.tcl` X2 (`exits=1 ... other=R7,R9 baks=`), `v2b_block.tcl` W4 (`has changed since ...`) and W7
(`second ... alive=1 listed=1 ... exits=1`).

Procs and C functions changed or added in this pass:

- `xschem()` (src/scheduler.c), the arm `get`: `edit_marks` gives the window's number (`window_number`) as the second
  word of every mark and, for a sheet above, a sum over its autosave file's bytes; new getter `level_moves`.
- `descend_schematic()`, `go_back()` (src/actions.c), `descend_symbol()` (src/save.c): each raises the new count
  `level_move_seq` (a global of src/actions.c, no field in a header) where it changes the window's level.
- `hierarchy_ask` (src/xschem.tcl): notes the count of level changes beside each `no` (`moves,<level>`) and carries it.
- `hierarchy_ask_head` (src/xschem.tcl): rewritten; `hierarchy_level_moves` added.
- `quit_ask_all` (src/xschem.tcl): one line more in the loop over the other windows (the count carried).
- `ase::ui::runquit_ask`, `ase::ui::runquit_answer` (src/ase_window.tcl), and the array `ase::ui::runquit` gains
  `stopped`.

Per finding:

- **A tab closed and the same file opened again under the form (F1, high).** The mark now begins with the number the
  engine gave the window's context when it was made (never given twice), read with no switch, so the earlier `No`
  does not stand for the new tab. Its question carries the plain sentence (the `No` was another tab's). Row **N9**,
  the designer's way: the tab's own close, `OK` pressed on the REAL box `other.sch: UNSAVED data: want to exit?`,
  the file in a new tab under the same path, one other edit. Red before: `{... 1 save:other.sch {} bench.sch 0 0 0
  {} 1}` (one question, xschem ended, the autosave file gone). N3 and M3 are as they were and pass; the reader's U6
  (`v2_again.tcl`) was run again: one question.
- **A Simulate run started after `Stop it and close` (F2, medium).** `ase::ui::runquit_answer` notes the ids of the
  runs it stops; while the agreement holds `ase::ui::runquit_ask` leaves only those out, so a run started since is
  asked about at the second look. Kept: the door pressed again does not ask about the run it has just stopped, nor
  after the 8 seconds' bound (a stopped run that has not ended is still left out); `Let it finish` at the second look
  ends the Quit with nothing closed. Row **R10** (the reader's W7), red before: `{0 save:bench.sch state? 0 1 1 0 1
  {}}` (no box, xschem ended); R11 cleans up. The reader's W7 and W7b were run again: the box, `exits=0`.
- **A look into a block and back, nothing edited (F3, medium).** Asked again, as ruled, with the PLAIN sentence. The
  sentence that a sheet changed is said only where it is known: the sheet on screen when no window changed level
  since the `No` (`xschem get level_moves`); a sheet above when the sum over its autosave file is another. Rows
  **M9** (both arms, at the proc level) and **N7** (the form), red before with `... has changed since you answered
  No for it.`; **N8**, **N8b** (the reader's W1: up, an edit, down again) keep the sentence that it changed, green
  before and after.
- **The engine's one question naming both sheets (F4, low).** Row **C8b** of `test_file_doors_ask_1959`: File >
  `Close schematic` inside the edited block with the bench edited above: `blk.sch, tb.sch: UNSAVED data: want to
  exit?`. It restores a fence; the product did not change there, so it has no red.
- **The papers (F5, low).** Issue 1998: the sentence on a sheet that did not change, the two more sheets that are
  asked about again with the plain sentence, the note, the agreement of `Stop it and close`; its Limits gain the one
  count for all windows, another xschem writing the autosave file of a sheet above, a second `xschem simulate`, and
  the stopped run at the bound. Issue 1997, point 1: the box that comes at the second look carries Quit's words;
  that is said there (the smaller of the two: the words were not made the close button's), and its Limits name the
  `No` for a sheet whose file has gone from the disk (not repaired: a card).
- Not pursued, as ruled: the first `Ask Save` coming up with the keyboard on a session window that was just opened.

What is left of the first finding: nothing known. A sheet loaded again in the SAME tab keeps the window's count,
which is never set back, so its mark differs. What is left of the second: the stopped run at the bound (kept by the
ruling, in the Limits).

The last pass after these changes is the table below (`final2.sh`).

`/home/analog/gbs15/R9/C/final2.sh`, 12:52 to 13:01, the load average between 8 and 31; every suite through
`tests/headless/run_suites.sh` with `env -u DISPLAY AUDIT_DISPLAY=private`, one at a time, and with
`PATH=/home/analog/gbs15/R9/simbin:$PATH` (`readlink -f "$(command -v ngspice)"` in that shell:
`/home/analog/gbs15/R9/simbin/ngspice`); its record is `/home/analog/gbs15/R9/C/logs/final2.out`.

| suite | display arm | no display |
|---|---|---|
| `test_close_button_quits_1997` | ALL PASS (15 checks) | ALL PASS (0 checks, one `skip:`) |
| `test_quit_asks_again_1998` | ALL PASS (32 checks) | ALL PASS (10 checks) |
| `test_quit_asks_first_1978` | ALL PASS (38 checks) | ALL PASS (23 checks) |
| `test_ase_run_asks_at_close_1979` | ALL PASS (10 checks) | ALL PASS (4 checks) |
| `test_ase_campaign_form_and_close_1966` | ALL PASS (25 checks) | ALL PASS (2 checks) |
| `test_file_doors_ask_1959` (C8b added) | ALL PASS (64 checks) | ALL PASS (16 checks) |
| `test_close_other_window_1720` | ALL PASS (137 checks) | SKIP (a display-only suite) |
| `test_discard_removes_autosave_1980` | ALL PASS (41 checks) | ALL PASS (17 checks) |
| `test_netlist_holds_window_1924` | ALL PASS (133 checks) | ALL PASS (17 checks) |
| `test_ase_campaign_stop_and_front_1946` | ALL PASS (38 checks) | ALL PASS (18 checks) |
| `test_block_beside_bench_question_1961` | ALL PASS (17 checks) | ALL PASS (3 checks) |

With the action log on (`--logdir`): `test_quit_asks_again_1998`: ALL PASS (32 checks).

The fences, no display, last: `test_issue_stamp` (102), `test_startup_quiz` (458), `test_ase_saved_results_1705`
(79), `test_registered_banner_1626` (10), `test_ase_simchoice_1395` (31), `test_fluid_capture_1817`,
`test_suite_watchdog_1403` (40), `test_no_untitled_litter` (21): ALL PASS each. **`test_home_isolation`: 1 FAILED
(122 passed) in that pass**, row H6e (the reaper of a private Xvfb: `the tagged Xvfb and WM were gone after 3878 ms
... the reaper exited=0 and removed its record=0`), with the load average at 30.9; **rerun once at 13:01, load 16.6:
ALL PASS (123 checks)**. It is a row about the launchers' own display, which this item does not touch, and it passed
in the two fence runs of the first pass; reported as seen (COMMON point 22).

The reader's probes run again on the repaired copy (`/home/analog/gbs15/R9/C/v/logs/*.after.log`): X1 and X2 (a
third question, `exits=0`, both tabs and the new tab's autosave file there), W1 (`has changed since ...`), W4 (the
plain sentence), W7 and W7b (the box, `exits=0`), U6 (one question).

After that pass only papers changed (this receipt). The full regression was not run (the driver's).

**The simulator the runs found (COMMON point 53).** The linked binary was started 0 times by this item, in both
passes, as far as can be told: the runs in the user's form had `/home/analog/gbs15/R6/reh/a/bin` first in `PATH`
(its `ngspice` leads to the copy `/home/analog/opx_spike/bin/ngspice_v54`; the look logs print that path), and that
copy ran three times at the step `Ngspice batch` of `c9b`; the suites and probes use stand-in scripts. Measured for
the suites that open sessions or run (`/home/analog/gbs15/R9/C/v/tally.sh`, a counting `ngspice` first in `PATH`):
`test_quit_asks_again_1998`, `test_close_button_quits_1997`, `test_quit_asks_first_1978`,
`test_ase_run_asks_at_close_1979`, `test_ase_campaign_form_and_close_1966`, `test_ase_campaign_stop_and_front_1946`:
0 starts each. Every launcher of this item (`fam.sh`, `suite.sh`, `run.sh`, `v/run.sh`, `final2.sh`,
`reh/start.sh`) now puts `/home/analog/gbs15/R9/simbin` first.

## The last small pass, after the closing read (8 December, 13:28 to 13:40)

Three low things of the closing read (`/home/analog/gbs15/driver/verify9_C.md`, "Closing read of the repair pass").

- **A sum that cannot be taken (the autosave file of a sheet above made unreadable after the `No`).** `xschem()`
  (src/scheduler.c), the getter `edit_marks`: 3 lines added and 1 changed (`int summed = 0;`, `summed = 1;`, the
  `my_snprintf` of the mark now under `stamp[0] && summed`, and a new `else if(stamp[0])` that writes `file <number>
  ? <stamp>` when the file is there and cannot be opened); its comment, 2 lines that became 3. `hierarchy_ask_head`
  (src/xschem.tcl): 1 line changed (the `elseif`: a sum `?` on either side gives the plain sentence); in the comment
  above it 1 line that became 2. Row
  **M10**, both arms, red before with `... has changed since you answered No for it.`
  (`logs/pass3_red.nogui.log`).
- **The campaign box's agreement.** Driven first at the level of the agreement itself: with the agreement standing
  and a campaign under way under ANOTHER token than the one stopped, `ase::ui::campquit_ask` answered "go on" and no
  box came (row **K1**, display arm, red before: `{1 0 1 0 0}`, `logs/pass3_red.display.log`). Repaired as the run
  box was: `ase::ui::campquit_ask`: 13 lines in place of the one line `if {$campquit(agreed)} { return 1 }` (4 of
  them comment: the tokens of `ase::campaign_live` that are not among the stopped ones), `ase::ui::campquit_answer`:
  2 lines added before `ase::campaign_stop` (the tokens noted), and the line that sets up the array
  `ase::ui::campquit` gains `stopped {}` (1 line changed). **Not driven with two real campaigns under one Quit**: the Campaign
  form (`ase::ui::camp_run`) and `ase::campaign_run` wait for their campaign in a wait of their own, above the
  Quit's, so by reading the Quit cannot reach its second look while such a campaign is under way; K1 puts an entry
  of its own into `ase::campaign_live`. Said so in issue 1998's Limits.
- **The papers.** The receipt names `v2_again.tcl` for the reader's U6; issue 1998's Limits name the unreadable
  autosave file and the campaign box's agreement.

What was run after it (`/home/analog/gbs15/R9/C/final3.sh`, 13:31 to 13:33, load average 11 to 13, through
`tests/headless/run_suites.sh`, one at a time, `/home/analog/gbs15/R9/simbin` first in `PATH`; record
`/home/analog/gbs15/R9/C/logs/final3.out`), ALL PASS each, none rerun:

| suite | display arm | no display |
|---|---|---|
| `test_close_button_quits_1997` | 15 checks | 0 checks, one `skip:` |
| `test_quit_asks_again_1998` | 34 checks | 11 checks |
| `test_quit_asks_first_1978` | 38 checks | 23 checks |
| `test_ase_campaign_form_and_close_1966` | 25 checks | 2 checks |
| `test_file_doors_ask_1959` | 64 checks | 16 checks |
| `test_ase_campaign_stop_and_front_1946` | 38 checks | 18 checks |

`test_issue_stamp` (no display): ALL PASS (102 checks). `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0
problems)`. After these runs only this receipt changed.

## Lessons for `doc/claude/TEST_LESSONS.md` (not written there: several items would meet in that file)

- A row that calls a proc which may END xschem (`session_close_ask` with one window open) kills the suite with
  NORESULT; stand in for `exit` or for the road first.
- A box that waits in its own event loop (`ask_save`) cannot be answered and followed up inside ONE timer script: the
  wait below cannot return until the timer script has. One timer step per window, each returning at once.
- `return` inside `catch {...}` gives a non-zero code with an empty message and the errorInfo of an older error: a
  probe that prints it reports errors that did not happen.
- `[info script]` is not empty inside an `after` script that fires while the probe's file is still being sourced
  (under its `vwait`), so `typed_by_hand` is 0 there: a question asked only of a hand needs `::typed_by_hand_in`.

## Findings

### F1 (older, beside the item, not cured): the Simulate button starts nothing in the user's settings on this machine

The default simulator command is `$terminal -e {ngspice -i "$N" -a || sh}` with `terminal` = `xterm`, and no terminal
program is installed. Simulate brings a box with a blank title: `Can not execute 'xterm -e {ngspice -i
".../tb_bandgap.spice" -a || sh}': ensure it is available on the system. Error: couldn't execute "xterm": no such file
or directory`. How to see: `reh/look-c9b_1920.log`, STEP 3. So card 3's box is met here only after another simulator
is chosen in Simulation > `Configure simulators and tools`.

### F2 (older, beside the item, not cured; by reading): a tab closed while its Simulate run goes on leaves the run's number behind

`tctx::<window>_simulate_id` and the orange mark stay when the tab is closed (`p1_more.tcl`, c: `vars=
::tctx::.x1.drw_simulate_id` after the tab is gone). A new tab that gets the same path would find the button orange,
and a press there would stop the old run instead of starting one (`simulate_from_button`). Not driven.

### F3 (low; the road's own, now reachable from the button): a second press while a form of the first press is up asks everything again

The window manager hands the close request on whatever window holds a grab or the keyboard. Under the form `Save
State` of the first press (`No` for the sheet, `Yes` at `Save State?`), a second press of the close button asks about
the sheet and the session again; `No`, `No` there ends xschem with the first press's form still up and the state not
saved, as the second answers say (`p2_twice.tcl`, 2). Nothing is dropped unasked. File > `Quit Xschem` pressed twice
does the same on the unrepaired code (the form leaves the menus free). A guard ("a Quit is under way: answer its
form") is not built: it is a change to `quit_xschem` itself, beside the cards.

### F4 (older, beside the item; by reading): the Simulate button's own stop does not stop a pipeline

`kill_running_cmds <id> <signal>` hands every process number of the pipe to `kill` as one word; with a simulator
command of several programs joined by `|` the `kill` fails and nothing is stopped. `Stop it and close` then waits its
8 seconds and closes, as written in the Limits of issue 1998.

### F5 (medium; older, the save's own, now reachable from the close button): `Yes` saves a symbol that is still in hand

The sheet edited, then a symbol being placed (it hangs on the pointer, not put down), then the door and `Yes`: the
saved file holds that symbol, put down where the pointer was, and xschem ends. `p7_inhand_yes.tcl`: after, at the
close button: `the file on disk: V1 0 R77 1`; on the unrepaired code File > `Quit Xschem` does the same
(`p7_inhand_yes_quit.before.log`: `V1 0 R77 1`), while the unrepaired close button could not save at all (`V1 1 R77
0`). The autosave file does not hold the symbol in hand (the seventh round's repair); the save does. Not cured: it is
what `xschem save` writes with something in hand, at every door that saves, beside the cards.

## What the driver must decide

Decisions that are the user's (each is in an issue file's Open list):

- **D1** the words at the close button are Quit's (`... before quitting?`, `Quit:`). Alternative: words of its own.
- **D2** the second question says why (`... has changed since you answered No for it.`). Alternative: the plain
  sentence again.
- **D3** a run in a terminal window is NOT asked about (COMMON point 24: it was never cut; asking would take away
  leaving xschem with the terminal still running, since the box has no third way). Alternative: ask about it too.
- **D4** a background run that prints nothing IS asked about, though it would have run on (xschem cannot tell it
  beforehand). Alternative: none without a new setting per simulator.
- **D5** `Stop it and close` stops a run of the button with the button's own signal and waits 8 seconds at most.
- **D6** the box of a running simulation keeps the close button's sentences at the button.
- **D7** a second press under a form of the first press (F3): leave, or a guard.
- **D8** `Yes` at Quit and at the close button saves a symbol that is still in hand, as put down (F5): a card, or leave.

For the join: `quit_xschem` (two lines), `session_close_ask`, `hierarchy_ask`, `hierarchy_answer_stands`, `quit_ask_all` are on Quit's road (items
E and T are neighbours there); `ase::ui::runquit_answer` gained one branch at the top of its loop (item R is the
neighbour); `tests/run_regression.tcl` gained one line in `hcases` and two in `dcases`, each before the last entry.
