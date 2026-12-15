# R15-E: a close during a run (issues 2308 and 2309)

Item E of the first half of the fourth batch of the twelfth round, built in `/home/analog/g15e`
(a linked worktree at the batch's base `ee873322f`). Tcl only: no C file changed, `make` was
not run, the binary is the one the copy was handed over with. Nothing committed. Started at
05:40:13 by `date` on 15 December 2026, the last run ended at 06:52:43, this receipt was
closed at 06:55; the guard never waited (no `ok_to_run: waited` line in any run). Probes, logs and the rehearsal are in `/home/analog/gbs15/R15/E/`.

**This paragraph and the lists below it are the first build's.** A later pass in the same
copy changed C (`src/actions.c`, `src/save.c`, `src/xschem.h`; `make` was run), the order
of two questions at Ctrl+W and more: see `## Repair pass` at the end, which holds its own
list of procs and functions, its choices, its rows and its runs. Where the two differ, the
later section is the state of the copy.

**Procs changed or added, by full name**

- `src/xschem.tcl`: changed `::tab_runs_under_way` (issue 2308: the entry `button` of
  `ase::ui::runs_under_way` whose window is the one in front is kept; the early return for a
  window with no named sheet became a test inside the loop, for the session runs alone);
  added `::form_line_applied` (issue 2309); changed `::schpin::edit_form` (one word: the
  command of its `Apply` button now ends with `catch {form_line_applied}`); the comment block
  above `::tab_runs_under_way`.
- `src/property_form.tcl`: changed `slickprop::apply_now` (its last line:
  `catch {form_line_applied}`).
- `src/ase_window.tcl`: a comment only, above `ase::ui::runquit_runs` (no proc changed).
- `src/startup_quiz_bank.tcl`: two questions added (`ctrl-w-asks-while-simulate-runs`, topic
  `Closing a tab`, which is now at its cap; `refused-quit-line-goes-at-apply`, topic `Refusals
  in the status line`).
- `tests/run_regression.tcl`: two entries in `hcases` and two in `dcases`, before
  `test_no_untitled_litter`.
- No argument list changed. No sentence of the product was respelled or moved, and none was
  added: the box, its words and the stop's sentence are Quit's and issue 2200's.

**Every choice I built that the cards do not spell out (COMMON point 115)**

1. 2308: the run is told by the WINDOW alone. With the same sheet in two tabs, Ctrl+W on the
   tab that started the Simulate run asks (its button would go; row B6). The other option:
   no box while another tab shows the sheet, as issue 2200 has it for a run of ASE-L. Open
   card O1.
2. 2308: a run of ASE-L and a run of the button on one tab come in ONE box that counts both,
   and `Stop it and close` stops both. It follows from the one list the box is made from; the
   other option would be two boxes or the button's run left out.
3. 2309: `Apply` takes the line down only when the form holds NOTHING TYPED after the press
   (the card's own reason: "although nothing typed is left in the form"). The other option:
   at every `Apply`, whatever is left.
4. 2309: only the line `Press OK or Cancel in the form ... first: nothing was closed (...)`
   goes; the line `Close the form ... first: nothing was closed (...)` stays at `Apply`. The
   other option: both. Open card O4.
5. 2309: both verbs of that line go, `(Quit)` and `(Close)`: the card names the Quit, Ctrl-w
   says the same line with the same cause (measured, row A2). The other option: the Quit's
   alone.
6. 2309: the same in the form `Edit Pin` (rows P1 and P2: measured red), and at an `Apply`
   that had nothing to write because the typed value was taken back by hand (row A4: there the
   form's own line stayed too). The other option: the instance's form after an `Apply` that
   wrote, alone. Confirm card O5.
7. 2309: the line is taken off the form's own line too where it still stands there (only the
   case of row A4; after an `Apply` that wrote the form takes it down itself, as before).
8. The quiz question of 2308 is a false statement (`kind myth`), so that the bank's share of
   false statements does not fall; the question of 2309 is a true one.

## What is built

**Issue 2308 (the page's card D433; the user answered OK on the page's card on 14 December
2026).** Ctrl+W in the tab or window that started a Simulate run still under way puts up
Quit's box before anything is given up, asked or closed. Copied from a run (row A1's note):

    A simulation is running: “bench” (started with the Simulate button).
    Let it finish: nothing is closed and the simulation goes on. Close again when it has ended; nothing closes by itself.
    Stop it and close: the simulation is stopped first, as a second press of the Simulate button stops it: it writes no more results. Then the schematic closes as it does at any other time.

`Let it finish` keeps the tab: the run keeps its sheet and its orange button, and a second
press of Simulate stops it (row A3). `Stop it and close` ends the simulator, says `Simulation
of “bench” (started with the Simulate button) stopped: this run was ended with Stop it and
close, at Ctrl+W.` once in the Command window, and closes the tab the key was pressed in. The
campaign is left as the card says. The cause was one line of `tab_runs_under_way`, which
skipped every entry `button`; the box's words, its answers and its follow-the-run timer were
there since issues 1998 and 2200 and are not changed.

**Issue 2309 (the page's card D472; built on the driver's recommendation, under the user's
standing delegation, open for the user on the decisions page).** `Apply` takes the line of a
close refused for a change that was not applied off the status line (and off the form's own
line where it still stands), when nothing typed is left in the form: in the instance's form
and in the form `Edit Pin`. `form_line_applied` writes one blank, as `form_line_down` does.

**Papers.** `doc/claude/issues/2308-*.md` and `2309-*.md` (new, stamped `tree=ee873322f`,
which is an ancestor of `fluid-editing` in the user's tree: checked with `merge-base
--is-ancestor`). Corrected in the same change: issue 2265's "What it does now" and one Limit
(the driver's ruling 7); issue 2200's Limit "Only a run of an ASE-L session window" and its
Open 2; issue 2050's "(as at Ctrl-w)" for a Simulate run. `tclsh
tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

## Today, measured first (COMMON point 24)

- D433: no box, the tab closes, the simulator goes on (the look's two of two; again here on
  the unrepaired code, rows A1 and A2: after the key the main window shows `untitled.sch` and
  the run is listed as `{.drw untitled}` with the mark `orange`).
- D472: after `Apply` the status line still read the line; the form's own line had gone (row
  A1 on the unrepaired code: `{1 1 1 0 NOTE_TYPED 1 0}`). After an `Apply` with nothing to
  write both still read it (row A4: `{1 1 1 1 NOTE_B 0 0}`). In the form `Edit Pin` the status
  line still read it (rows P1 and P2).
- Both cards' `Today` hold.

## Rows, each red first

"Old" is the code before the batch: for the first runs my own copy before any file of `src/`
was edited (05:51, logs `red_2309_nogui.log`, `red_2309_display.log`, `red_2308_nogui.log`);
for the last state of the suites the binary of `/home/analog/g15base`, which reads its own
`src/` (`XSCHEM=/home/analog/g15base/src/xschem`, logs `logs/z1.base-*.log`,
`logs/a2.base-display.*.log`, `red_2308_display_base.log`).

`tests/headless/test_ctrl_w_asks_while_simulate_runs_2308.tcl` (20 rows with the session log):

| row | what | old |
|---|---|---|
| N1 | no run under way: nothing is this tab's | green (a guard) |
| N2 | no display: a background run noted as this window's is this tab's run; the door closes as before | RED (`{}` for the run's entry) |
| N3 | the stand-in ends by itself | green (the fixture) |
| A1 | the box, in the key's words; a second press leaves one box | RED (`NO-BOX`, `untitled.sch`) |
| A2 | `Let it finish`: tab, selection, run and button stay | RED |
| A3 | one press further: a second press of Simulate stops the run; then the key closes at once | green (on the old code the press lands on the sheet the window took; it proves nothing there) |
| A4 | `Stop it and close`: simulator ended, one sentence, the sheet closes | RED |
| A5 | a wire in hand at the key stays in hand | RED |
| A6 | Delete, `u`, the redo, `u` after `Let it finish` act on what was selected | RED |
| B1 | a tab of another sheet closes as before | green (a guard) |
| B4 | which run is a tab's | RED |
| B2 | the run's tab closes, whatever tab is in front at the answer | RED |
| B3 | an edit made while the box is up is asked about | RED |
| B6 | the same sheet in two tabs: the tab that started the run asks | RED |
| C1 | the main window's close button on a tab is as it was | green (a guard) |
| E1 | the run ends by itself under the box: the box goes, one sentence | RED |
| B5 | a run of ASE-L and a run of the button in one box | RED (the box counted one) |
| P1 | a window of its own: the box belongs to it | RED |
| L1, L2 | the session log after `Let it finish`; the door's name typed | RED, RED |
| L3 | the session log after `Stop it and close`: one `xschem exit` | green (a guard) |
| Z1 | the end: no run, no background error, no autosave file in the startup folder | green |

`tests/headless/test_refused_close_line_goes_at_apply_2309.tcl` (11 rows):

| row | what | old |
|---|---|---|
| D1, D2 | the take-down itself with no form up, both arms: the one line goes, the hold with it; the other line and another sentence stay | RED, RED (no such proc) |
| A1, A2, A3 | the instance's form after File > `Quit Xschem`, after Ctrl-w, after the close button's road | RED, RED, RED |
| A4 | an `Apply` that had nothing to write | RED (both places) |
| P1, P2 | the form `Edit Pin`, after the Quit and after Ctrl-w | RED, RED |
| K1 | the line `Close the form ... first` stays at `Apply` | green (a guard of the narrow reading) |
| K2 | a sentence of another kind stays at `Apply` | green (a guard) |
| U1 | one key further: the Quit again, `u`, the redo | green (a guard) |

Point 122 does not apply: no C file was changed.

## The three arms (the last state; verdict lines in `logs/z1.verdicts`, `logs/f1.verdicts`, `logs/f2.verdicts`, `logs/s768.verdicts`)

My two suites, last state (the 2309 suite at 06:40, `logs/z1.verdicts`; the 2308 suite at
06:49 after its last row B6 was added, `logs/z2.verdicts`):

    nogui   test_ctrl_w_asks_while_simulate_runs_2308   RESULT: ALL PASS (3 checks)
    display test_ctrl_w_asks_while_simulate_runs_2308   RESULT: ALL PASS (17 checks)
    logdir  test_ctrl_w_asks_while_simulate_runs_2308   RESULT: ALL PASS (20 checks)
    nogui   test_refused_close_line_goes_at_apply_2309  RESULT: ALL PASS (2 checks)
    display test_refused_close_line_goes_at_apply_2309  RESULT: ALL PASS (11 checks)
    logdir  test_refused_close_line_goes_at_apply_2309  RESULT: ALL PASS (11 checks)

`skip:` lines: on `--nogui` the 2308 suite skips every row from A1 to Z1 and the 2309 suite
A1 to U1 (no display: no key, no button, no box, no form); on the display the 2308 suite
skips N2 and N3 (they are the no-display rows) and, without `--logdir`, L1 to L3. Every row
ran on at least one arm. At 1366x768 (`AUDIT_SCREEN=1366x768x24`) both suites pass on the
display (the 2308 suite in its last state at 06:52, `logs/s768b.verdicts`: the box is whole
on that screen, row A1 reads it); the 2308 suite's `--logdir` arm at that size was run before
rows A6 and B6 were added (`logs/s768.verdicts`).

The family, on the code as handed back (06:19 to 06:24; the only file of `src/` changed since
is the quiz bank's text):

    test_ctrl_w_asks_while_bench_runs_2200      nogui 2, display 21, logdir 23: ALL PASS
    test_close_quit_say_form_up_2265            nogui 2, display 35, logdir 37: ALL PASS
    test_close_entries_follow_ctrl_w_2107       nogui 2, display 16: ALL PASS
    test_quit_asks_first_1978                   nogui 23, display 38: ALL PASS
    test_empty_count_all_selected_says_2266     nogui 1, display 15: ALL PASS

(The family list was short: the second reading found six more suites by a grep of
`tests/` for the changed procs and the two libraries that name them,
`test_close_button_tab_asks_2050`, `test_quit_names_the_tab_2104`,
`test_tab_close_under_quit_form_2105`, `test_session_asked_again_2052`,
`test_simulate_no_terminal_said_2061` and `test_prop_form_name_scope_1789`; they are in the
list of `## Repair pass`.)

The suites found by a grep of `tests/` for the procs I changed and their callers
(`simulate_runs_under_way`, `slickprop::apply_now`, `schpin::apply`), on the display:
`test_quit_asks_again_1998` (34), `test_simulate_stop_line_2054` (7),
`test_quit_second_press_2051` (17), `test_all_selected_says_2226` (11),
`test_limits_line_in_form_2167` (36), `test_form_stays_other_tab_2165` (37),
`test_device_limits` (43), `test_pin_rename_propagate`, `test_prop_form_readonly` (7): ALL PASS.

The fences, `--nogui`, last state (06:42 to 06:44, and again after row B6 at 06:51 for the
ones that read suite text or the issue files: `logs/z2.verdicts`): `test_issue_stamp` (102),
`test_home_isolation` (123), `test_startup_quiz` (795), `test_ase_saved_results_1705` (85),
`test_registered_banner_1626` (10), `test_ase_simchoice_1395` (31), `test_no_untitled_litter`
(30): ALL PASS. `test_startup_quiz` was red once in between (row A9: my first explanation was
470 characters; the budget is 420): shortened, green since.

`tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15e`: both lists well formed, no
entry twice, `test_no_untitled_litter` last, the quiz bank complete.

Greps before the hand-back (points 68, 96, 118): `tests/` holds no suite that quotes the lines
I changed (`[lindex $r 2] eq {button}`, `{![llength $held]}`, `command {schpin::apply`, the
comment's words), none that stands in for `tab_runs_under_way`, and the quiz bank no proof
over them. No sentence was reworded, so there is no older wording to look for.

## One key further on, the session log, the user's form

**One key further (points 110, 111).** 2308, row A6: V1 selected, the key, `Let it finish`;
the Delete key deletes V1 and nothing else (the label `l1` is still there, one device fewer),
`u` gives it back, the redo takes it, `u` gives it back. Row A5: a wire in hand stays in hand.
Row A3: the second press of Simulate. 2309, row U1: after the `Apply`, File > `Quit Xschem`
again says the line of the question that cannot be asked, `u` gives the old value back, the
redo the applied one. Not driven: the form of the key `q` answered `OK` after the box.

**The session log (point 61).** Rows L1 to L3 read the lines (`--logdir`). In the user's form
one session (Simulate, Ctrl-w and Return, Ctrl-w and `Stop it and close`) wrote
`simulate_from_button` and `xschem exit` (`reh/session_d768.log`); given again in a fresh
xschem started the same way (`reh/rd768.txt`) it said `# replay: the simulation was not
started: a replay starts no simulation. Press Simulate in the menu bar to run it.` and ended
on `untitled.sch`, nothing unsaved, no box and no form: where the session ended. The key
refused under a form and `Let it finish` write no line. 2309 writes nothing into the log.
Not given again: a session with two tabs; no row of the suites gives a log again.

**The user's form (points 1, 121)**: `reh/start.sh` (the start line's own exec with
`--norecent` and `--logdir`, a copy of the user's settings as HOME, a copy of the bandgap
bench in my folder), at 1366x768 (`reh/c768.txt`) and 1920x1080 (`reh/c1080.txt`), openbox.

- 2309: V1's form up, `0.5` typed, File > `Quit Xschem`: the line in the status line (root y
  1099, under the screen's edge at both sizes, as issue 2265 says) and in the form's own
  line. `Apply` (on the screen): the value written, the form's own line gone, the status line
  reads the coordinate readout (`mouse = 560 -370 - selected: 1 path: .`). Then `0.6` typed
  and Ctrl-w: the sheet is unsaved now, so the line is `Close the form ... first`; after
  `Apply` the form's own copy goes (the form's own rule) and the status line keeps it (choice
  4). `u` twice gives the first value back.
- 2308: the user's Simulate entry is `Ngspice interactive`, `$terminal -e {ngspice -i "$N" -a
  || sh}` with `terminal` `xterm`: a run in a terminal, which is not listed and not asked
  about (issue 1998). With a background stand-in set by the probe: the Simulate entry of the
  menu bar pressed (orange), a click on the sheet, Ctrl-w as a key event there: the box at
  `467x234+472+348` (1366x768) and `467x234+1026+348` (1920x1080), both buttons on the
  screen, above the Library Manager and the Command window, the keyboard on `Let it finish`.
  Return: the box gone, the keyboard back on the sheet, the run and the orange button as they
  were. Ctrl-w and `Stop it and close`: the simulator ended, the sheet `untitled.sch`.
- NOT driven in the user's form, door by door: a real simulator; a second tab and a window
  of its own (fixture only); an ASE-L session window beside the run (fixture only, row B5);
  the Tip of the day up; the form `Edit Pin` (fixture only); the main window's close button
  (fixture only, as `quit_xschem {} close`); the box answered by its corner or Escape (they
  run the same command as `Let it finish`: read in the code). Keys and clicks were event
  calls of a script, not a hand's.

## States beside, and what each did (points 10, 32, 39, 43)

- Two tabs, the run in the first or the second: rows B1 to B4. A window of its own: row P1.
- The same sheet in two tabs: the tab that started the run asks (choice 1; row B6, the
  question `Already open` answered OK by a stand-in). The OTHER tab of that sheet was not
  pressed: where it is the first tab, that is finding F1's road.
- A run of ASE-L on the same tab: one box for both (row B5). A second ASE-L session window:
  not on this road (the button's run has no session).
- A campaign under way anywhere: no run is listed, the key asks nothing (read in the code).
- An edit made while the box is up: asked about, Cancel keeps the tab (row B3).
- Something in hand, something selected: rows A5, A2 and A6.
- No display: rows N2, D1, D2. The Command window closed: the two sentences on this road are
  older and go through `ase::echo`; not driven.
- The first tab closed while the run is of another tab: finding F1.
- A read-only sheet, the autosave off, a run directory that cannot be written, twenty tabs,
  the disk full: nothing on this road reads or writes a file; not driven.

## What changed that nobody asked for (point 2)

Measured against the old code (the red runs above); a designer would notice:

1. Ctrl+W during a Simulate run of the tab: the box (asked).
2. A run of ASE-L and a run of the button on one tab: the box at Ctrl+W counted one and
   `Stop it and close` stopped the session's run alone; now it counts and stops both (choice 2).
3. `Apply` with a refused close's line standing: the line goes (asked), also in `Edit Pin`,
   also after an `Apply` that wrote nothing (there the form's own line goes too): choices 6, 7.
4. After the take-down the status line shows the next readout at once (the hold is gone).

Nothing else: the other three doors of a close, Quit's box, the campaign, the forms' `OK` and
`Cancel`, the session log and the undo steps are as they were (the family's suites).

## Decisions that are the user's

Open cards (built: the narrower reading; the other option is not built):

- **O1 (2308, Open 1).** The same sheet in two tabs, Ctrl+W on the tab that started the
  Simulate run. Built: the box (the button is that tab's). Other: no box while another tab
  shows the sheet, as for a run of ASE-L.
- **O2 (2308, Open 2; finding F1).** The first tab closed while the run is of another tab:
  afterwards the run's sheet closes with no box. Built: nothing (older; the cure is in the tab
  swap). Options: `move` the run with its sheet; `ask` at the first tab; `leave`.
- **O3 (2308, Open 3).** A Simulate run while a campaign is under way elsewhere is not asked
  about at Ctrl+W: the card's own second and third options, not chosen. Built: nothing.
- **O4 (2309, Open 1).** The line `Close the form ... first: nothing was closed (...)` stays
  in the status line at `Apply` (its cure still holds), while the form's own copy of it goes,
  as before. Other: both lines go at `Apply`.

Confirm card (a choice I had to make to build at all):

- **O5 (2309, Open 2).** The form `Edit Pin` and an `Apply` with nothing to write are cured
  with the card's own case (siblings with the same cause, each measured red).

Searched before building (point 76): the open issues for the marks `THE RULING IS STILL THE
USER'S` and `for me` with the words of both cards (one hit, issue 0618, on another subject),
and `tests/headless/owed.sh show` (read only). Open `rule` entries stand for issues 1979,
1998, 2050 and 2200: 2050's three doors are not touched; 2200's Open 2 is the card the user
answered OK on (`/home/analog/gbs15/R14/rulings14_user_1214.md`); none names issue 2265 or
the status line at `Apply`.

## Look steps (typed as the product labels them; corrected in the repair pass)

**Issue 2309.** In the user's start (`./sky130A/run.sh
sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch`, a scratch copy of
the bench, `--norecent`). Typed in the repair pass with real keys and a real pointer on a
private display under openbox, whole, at 1920x1080 (`/home/analog/gbs15/R15/E/r1/logs/lk9R2.txt`)
and at 1366x768 (`logs/lk9A768.txt`):

0. Click an empty place of the sheet (the main window comes in front) and press `f`. On a
   screen lower than the saved main window the source `V1` (lower left of the bench) is
   then still under the screen's edge: press the arrow key Down once and it is in view
   (1366x768: the window is 1040 high; `f` alone, and a double click on the title bar
   under openbox, did not bring it in view: `logs/lk9R768.txt`, `logs/lk9M768.txt`).
1. Click the source `V1` and press `q`: the form `Edit Properties`, its buttons in view
   at both sizes.
2. Double-click in the field `value` (its `0` turns selected) and type `0.5`: the field
   reads `0.5`. Do not press Return.
3. File > `Quit Xschem`: nothing closes; the form's own line reads `Press OK or Cancel in
   the form `Edit Properties` first: nothing was closed (Quit)`. The status line reads it
   too, where it is in view (2560x1440 with the saved window; under the screen's edge at
   the two smaller sizes).
4. Press `Apply` in the form: the line is gone from the form (and from the status line);
   `V1` shows 0.5.
5. Click the sheet and press `u`: `V1` shows 0 again. Press `Cancel` in the form.
6. Leave: File > `Quit Xschem`. The sheet is still marked unsaved after `u`, so `Ask Save`
   asks `Schematic "tb_bandgap.sch" has unsaved changes.  Save changes before quitting?`
   with `Yes`, `Cancel` and `No`: press `No`: xschem ends (at both sizes).

For `Prev` and `Next` (not typed by hand: rows N1 to N4): select two devices, `q`, type a
value, File > `Quit Xschem` (the line), `Next`, answer `Yes` or `No` to `Apply your changes
to ... before switching?`: the line is gone; `Cancel` there keeps it.

**Issue 2308: the box comes for a simulator that runs in the background.** The user's own
Simulate entry (`Ngspice interactive`) opens a terminal, which the box does not cover, and
`Ngspice batch` on the bandgap bench is over within 2.5 seconds.
NOT DONE in this pass: no bench of the tree gave a run that lasts. Two were typed with real
clicks at 1366x768, the entry `Ngspice batch` picked by its radio button in Simulation >
`Configure simulators and tools` and the dialog left by `Accept, no Save and Close`, then
`Netlist` and `Simulate` in the menu bar: `xschem_library/examples/classD_amp.sch` in the
user's start (`logs/lk8R768.txt`: its symbols are not found in that start; the mark was
green within 2.5 seconds) and `xschem_library/ngspice/led_driver.sch` in a plain start
(`logs/lk8L768.txt`: the netlist was written, the simulator had ended within 2.5 seconds
and its results file was there; Ctrl+W then closed the sheet with no box, as it must with
no run). The look needs a bench of the user's whose simulation lasts ten seconds or more.
The steps for it; steps 3 to 6 were typed with real keys against a stand-in simulator
(`logs/ed2R.txt`, `logs/fm3R2.txt`), not against ngspice; steps 2 and 4 to 6 were typed
once more as they are written now, at 1920x1080 and at 1366x768
(`/home/analog/gbs15/R15/E/r2/logs/lk4t_1080.txt`, `lk4t_768.txt`). On the screen of
1366x768 the Library Manager stands over the left of the sheet and the source `V1` is
under the screen's edge: click the sheet at its right and press the arrow key Down once.

1. Simulation > `Configure simulators and tools`: pick the radio button of `Ngspice
   batch`; `Accept, no Save and Close` (nothing of the settings is written).
2. `Netlist`, then `Simulate` in the menu bar: `Simulate` turns orange.
3. While it is orange: click a device and press Delete: `Simulate` stays orange. Press `u`.
4. Select a source, press `q`, type a value into `value`. Click the main window's title
   bar (the keyboard goes to the main window; the selection and the typed value stay),
   then move the pointer onto the sheet WITHOUT a click (a click on an empty place makes
   the form ask `Apply your changes to ... before switching?`) and press Ctrl+W: no box
   comes; the form's own line reads `Press OK or Cancel in the form `Edit Properties`
   first: nothing was closed (Close)`; the simulator runs on. (Pressed straight from the
   form's field, with no click between, Ctrl+W goes to the field and nothing is said.)
   Press `Cancel` in the form.
5. Click the sheet and press Ctrl+W: the box `A simulation is running`; Escape or Return
   (`Let it finish`) keeps the tab and the run.
6. Click `Simulate` once: the run is stopped and `Simulate` turns red.
7. Leave: File > `Quit Xschem`; where `Ask Save` asks (the sheet stays marked unsaved after
   `u`), press `No`.

## Join

- Neighbours that change the same FILES (corrected after the second reading; the brief's
  "nobody else changes `src/xschem.tcl`, `src/ase_window.tcl` or `src/property_form.tcl`" did
  not hold): item C changes `src/ase_window.tcl` (`ase::ui::sod_term_edge_on`, far from the
  comment above `ase::ui::runquit_runs`); items A, C, D and S each add to
  `src/startup_quiz_bank.tcl`; items C, D and S change `tests/run_regression.tcl`. Read again
  at the repair pass (`git status --short` and `git diff -U0` of the other copies, read
  only): item S changes `build_widgets` in `src/xschem.tcl`; item A changes `place_symbol()`
  in `src/actions.c`, adds a block after `hand_start_in_log()` in `src/save.c` and lines in
  `src/xschem.h`; item C adds lines in `src/xschem.h`. None is a proc or function of this
  item (the lists are at the receipt's top and in `## Repair pass`).
- Item D owns Ctrl-w and Ctrl-q over the Waveforms window
  (`wviewer::close_tab_at`, `wviewer::close_window_at`): not read into, not touched;
  `tab_runs_under_way` is asked by `tab_run_close_ask`, by `tab_run_form_refuses` (the repair
  pass) and by `ase::ui::runquit_ask`.
- `tests/run_regression.tcl`: my two lines stand before `"headless/test_no_untitled_litter"]`
  in both lists; after a join run `check_lists.tcl`.
- `src/startup_quiz_bank.tcl`: the topic `Closing a tab` is now full (six). A neighbour's new
  question there needs another topic. My proofs quote lines that are mine alone
  (`if {[lindex $r 3] eq $me} { lappend out $r }`, `catch {form_line_applied}`).
- The landmark for a three-way merge of `tab_runs_under_way`: inside its `foreach r
  [ase::ui::runs_under_way]` the line with `eq {button}` comes first, then `if {$key eq {} ||
  ![llength $held]} { continue }`; the line `if {![llength $held]} { return $out }` before the
  loop is gone.
- The port: `form_line_applied` sits beside `form_line_gone` in `src/xschem.tcl`; its two
  callers are the one line in `slickprop::apply_now` and the `Apply` button of
  `schpin::edit_form`.

## Findings

### F1 (MEDIUM, older, on the item's road, NOT cured): after the first tab is closed, the Simulate run of another tab loses its place, and its sheet then closes with no box

Probe `/home/analog/gbs15/R15/E/p_first_tab.tcl`, log `p_first_tab.log` (the repaired code;
the fixture's two sheets, tabs). The run is started in the SECOND tab (`.x1.drw`, the bench).
Ctrl+W on the FIRST tab (the other sheet): no box (the run is not that tab's), the tab
closes, the main window takes the bench into `.drw`. Then: the run is listed as `{0 .x1.drw
{}}` (a place with no window), the Simulate entry is not orange on the bench (`#888888`),
File > `Quit Xschem` would say `A simulation is running.` with no name, and **Ctrl+W on the
bench closes it with no box** (`sheets untitled.sch`) while its run goes on. A new tab made
afterwards is `.x1.drw` again: Ctrl+W there asks and names that tab's sheet (`“other”`).
Cause: a Simulate run is kept under the path of its window (`tctx::<window>_simulate_id`,
`simulate_runs_under_way`, issue 1998), and the tab swap of a close of the first tab
(`swap_tabs()`, `src/xinit.c`) moves the sheet and not the run. It is the look's "Not
measured: the close of a tab that is not the main one", from the other side. Not cured: the
card's cure is "keep a `button` entry whose window is this tab"; moving a run with its sheet
is C and Tcl in the swap, at every door that closes the first tab (three of them wait for
issue 2050). With separate windows instead of tabs the same is to be expected at a close of
the main window (`swap_windows()`): read, not measured. Size: about 2 to 3 hours with rows.
Card O2.

## What the driver must decide

1. F1 / O2: the first tab closed while the Simulate run is of another tab (`move`, `ask`,
   `leave`).
2. O1: the same sheet in two tabs: the box at the run's tab (built) or none.
3. O4: whether the line `Close the form ... first` goes at `Apply` too.
4. The look for 2308 needs a background simulator command: the user's own Simulate entry
   runs in a terminal and is not covered (issue 1998's rule). Say so on the card.

From the later pass (`## Repair pass`):

5. The save (choice R1): the mark and the run's id are kept through a save made during the
   run (built), or the edit and the click alone with a Limit for the save. Confirm card;
   issue 2308's Open 6.
6. "The sheet of the press" (choices R2 and R3): told by the sheet at the window's top
   level, in Tcl and in C alike (built); the other options: the sheet on screen; in C the
   id alone. Confirm card; issue 2308's Open 5.
7. The form's second refusal before the box (choice R5): only while a run of this tab is
   under way and a form is up (built), so that with no run every step of the close is in
   its old order. Confirm card; issue 2308's Open 4.
8. `Prev` and `Next` alone (choice R6): nothing is built for the same question at a change
   of the selection behind the form. Seen once in the user's form: it comes at a click on
   an empty place, and its `Yes` left no line; its `No` and a click on another device are
   not driven. Confirm card; issue 2309's Open 3.
9. The tip (choice R7): one more question, `simulate-mark-stays-while-sheet-is-edited`,
   under the topic `Stopping a run`. Confirm card.
10. The look of issue 2308 (choice R8): NOT DONE: no bench of the tree gives a run that lasts
    (two typed, both over within 2.5 seconds). The card must name a bench of the user's
    whose simulation lasts, or say that the box was seen with a stand-in alone.
11. The first build's F1 stays as it was found, and reads differently now: the run still
    does not follow its sheet at a tab swap (not built in this pass), so the bench whose
    run is under way still closes with no box once the first tab was closed; the tab that
    takes the old place is no longer asked about the other sheet's run (rows B7 and B8).

## Gaps I know of

- Not driven by a hand; keys and clicks are event calls (the rehearsal) or `xschem callback`
  (the suites). The doors not driven in the user's form are listed above.
- No row gives a session log again; the one replay is a measurement of the rehearsal.
- A campaign under way, a foreground simulator command, the Command window closed, the
  redo after the box in the user's form: read in the code only.
- The status line of ANOTHER window (separate windows, the Quit refused in a window that is
  not in front at `Apply`) keeps the line: issue 2265's own limit, not driven.
- `TEST_LESSONS.md` was read in part (its headings and the section on a stand-in that stops a
  close), not whole.

From the later pass (`## Repair pass`):

- What this pass did not drive in the user's form is listed door by door in `## Repair
  pass`. No row presses a real key; the rows' keys are `xschem callback`, their presses of
  Simulate are `simulate_from_button`, and the question box of `Prev` and `Next` is pressed
  by `invoke`.
- File > `Save as` under another name during the run, and another file loaded into the
  window during the run: read in the code only (the window then shows another sheet at its
  top level, and the mark, the list and the key are as before this item). A save by File >
  `Save` or its key: the row saves with `xschem save`.
- The rows for the sheet worked on during the run (M1 to M5) are in tabs; with windows of
  their own only row B8 was driven. The Tip of the day up, a campaign under way and a
  foreground simulator command with an edit: not driven.
- A run in a terminal entry was driven with a stand-in terminal program alone (row M5 and
  the probe): no real terminal was opened at any step, on purpose.
- The same sheet in two tabs with an edit in the tab that did not start the run: not
  driven (its mark was plain before and is plain after; read in the code).
- `TEST_LESSONS.md` was read in part (the lead lines of §3 and §5 and the items on a
  stand-in that stops a close and on modal boxes), not whole.

## About my own runs

- Every start was behind the guard, through `run_suites.sh` or `timeout <n>
  gated_xschem.sh`, at `nice -n 15 ionice -c 3`, one process tree at a time, with
  `TMPDIR=/home/analog/t15/e`. The newest shared log before my first start and after my last
  is `/tmp/Xschem.log.5` of 14 December 15:29:00: no start of mine wrote there. No `kill`,
  `pkill` or `killall` was run; no permission check refused anything.
- FIVE starts of mine ended at their own `timeout`, each a fault of my scripts, none of the
  product: (1) 05:51 to 05:58, the first cut of the 2308 suite on the old code under
  `SUITE_TIMEOUT=400`; (2) 06:00 to 06:06 and (3) 06:07 to 06:13, the same suite raw under
  `timeout 400`: its fresh-state helper used `xschem load -gui`, which opens a NEW tab when
  the window holds a sheet, and the next tab then waited at the box `Already open` (cured:
  the plain `xschem load`); (4) 06:27 to 06:32 and (5) 06:32 to 06:37, the rehearsal under
  `timeout 300`: a key release sent to the box after it was gone, then the question `Ask
  Save` at `Stop it and close` (right of the product: my script had not unmarked the sheet).
  Each may have left one `/tmp/xschem_emergencysave_*` folder; I removed none.
- The replay `reh/r768.txt` (the log of the whole rehearsal) met the engine's box at its
  `xschem exit`: my script had unmarked the sheet by a command the log does not hold. The
  clean replay is `reh/rd768.txt`.
- The first old-code log arm overwrote one log of the new code (my runner's file name);
  the verdict line is in `logs/a1.verdicts`, and the arm was run again (`logs/z1.*`).
- My temp folder `/home/analog/t15/e` is empty at the end: the four `xvfb-run.*` folders the
  timed-out starts had left there (one `Xauthority` file each) were removed by their full
  paths, after `ps` showed no Xvfb of mine.
- Autosave files in my copy outside `tests/headless/.scratch`: 0 at the start, 0 at the end;
  in my folder 0. The scratch copy of one bench and its block is
  `/home/analog/gbs15/R15/E/reh/wa`; three copies of the settings copy `home0` are
  `reh/home.*`. Nothing of a tree was saved; `/home/analog/g15base` was only read (its binary
  was run from my copy's launcher, with my copy's suite files).

## Files changed (`git status --short`, at the end of the later pass)

     M doc/claude/issues/2050-with-several-tabs-the-close-button-asks-as-ctrl-w-does.md
     M doc/claude/issues/2200-ctrl-w-on-a-bench-whose-simulation-runs-asks-as-quit-does.md
     M doc/claude/issues/2265-with-a-property-form-up-ctrl-w-and-quit-say-one-line-that-names-the-form.md
     M src/actions.c
     M src/ase_window.tcl
     M src/property_form.tcl
     M src/save.c
     M src/startup_quiz_bank.tcl
     M src/xschem.h
     M src/xschem.tcl
     M tests/run_regression.tcl
    ?? doc/claude/issues/2308-ctrl-w-on-a-tab-whose-simulate-run-is-under-way-asks-as-quit-does.md
    ?? doc/claude/issues/2309-the-line-of-a-refused-quit-goes-from-the-status-line-at-apply.md
    ?? doc/claude/left_1915_batch/receipts/R15-E-fix.md
    ?? tests/headless/test_ctrl_w_asks_while_simulate_runs_2308.tcl
    ?? tests/headless/test_refused_close_line_goes_at_apply_2309.tcl

## Repair pass

The rulings of `/home/analog/gbs15/R15/rulings15_E1.md` on the second reading
(`/home/analog/gbs15/driver/verify15_E1.md`), built in the same copy `/home/analog/g15e`
(uncommitted on `ee873322f`; nothing committed). Started at 09:32:35 by `date` on 15 December
2026; the last start ended at 10:41:46 and this section was closed at 10:43. Probes, logs and the rehearsal of this pass are in
`/home/analog/gbs15/R15/E/r1/` (`sc/` the probes, `logs/` the records and verdicts).

**Join: every proc and C function changed or added in this pass, by name**

- `src/actions.c`: changed `set_modify()` (its lines for the Simulate mark: a window with a
  run under way is left alone); added `simulate_run_here()`.
- `src/save.c`: changed `save_schematic()` (its three last lines for the Simulate mark, now
  behind `simulate_run_here()`).
- `src/xschem.h`: one prototype, `extern int simulate_run_here(void);`, after `set_modify`'s.
- `src/xschem.tcl`: changed `::simulate` (one line: the sheet of the press is noted beside
  the run's id, `tctx::<window>_simulate_sheet`), `::tab_runs_under_way` (one line),
  `::close_schematic_window` (the order of its first questions), `::form_holds_question`
  (one word, and the word `first` for its argument `part`); added `::window_top_sheet`,
  `::simulate_run_here`, `::tab_run_form_refuses`; the comment blocks above
  `tab_runs_under_way` and `property_form_up`.
- `src/property_form.tcl`: changed `slickprop::maybe_apply_then` (one line at its end).
- `src/startup_quiz_bank.tcl`: `ctrl-w-asks-while-simulate-runs` reworded (question and
  explanation; its proof as it was); added `simulate-mark-stays-while-sheet-is-edited`
  (topic `Stopping a run`, which had room; the first choice, `Simulate button`, was full: row A8 of `test_startup_quiz` said so, once).
- The two suites of the item: rows added (below). `tests/run_regression.tcl` is not
  changed by this pass.
- Papers: issues 2308, 2309 and 2200; this receipt (`## Join` and the family list above).
- A header changed, so the whole of `src/` was compiled again: serial `make` behind the
  guard, 46 s, exit 0; its five warnings are older lines of `actions.c`, `util.c` and
  `token.c` (`logs/make.log`).
- What a merge must keep, beside the first build's list: in `close_schematic_window` the
  line `[form_holds_question close {} typed]` and the line `[tab_run_form_refuses]` stand
  BEFORE `if {$door eq {key} && ![tab_run_close_ask]} return`; in `tab_runs_under_way` the
  line with `simulate_run_here` stands before the line the quiz bank quotes (`if {[lindex
  $r 3] eq $me} { lappend out $r }`, unchanged); in `set_modify()` the two lines for the
  Simulate mark stand inside `if(!simulate_run_here())`.
- Neighbours in the same files, read again in this pass: item A changes `place_symbol()`
  in `src/actions.c`, adds a block after `hand_start_in_log()` in `src/save.c` and lines
  in `src/xschem.h`; item C adds lines in `src/xschem.h`; item S changes `build_widgets`
  in `src/xschem.tcl`. None is a function of this pass. Item C's change of
  `src/ase_window.tcl` is the second reading's finding: that copy holds a checkpoint
  commit of its own by now and its status no longer lists the file.

**Every choice of this pass that the rulings do not spell out (each is a confirm card)**

- **R1 (ruling 8).** The mark is kept through a SAVE too. A save during the run made the
  button plain AND forgot the run's id (`save_schematic()`, older): the next press started
  a second simulator and the first was listed for no window (measured red: probe `p8`, row
  M4). Built with the edit, because it ends in the state the ruling names. The other
  option: `set_modify()` alone, and a Limit for the save.
- **R2 (ruling 8).** In C "a run of this window is under way" is told by the id AND by the
  sheet of the press (the note of ruling 2), not by the id alone. With the id alone a tab
  that took a closed tab's place would keep that tab's orange mark, and a press of Simulate
  there would stop the other sheet's run. As built, that tab is a window with no run, as
  before this pass (probe `p8`, K8). The other option: the id alone.
- **R3 (ruling 2).** "The sheet it showed" is the sheet at the window's TOP level
  (`xschem windows`, the first of its stack): one level down in the bench the key still
  asks. The other option: the sheet on screen.
- **R4 (ruling 2).** A run whose window holds an id and no noted sheet is told by its window
  alone, as before (no press of the product makes one; row N2 without a display does).
- **R5 (ruling 3).** The form's second refusal (`Close the form ... first`) is asked before
  the box only while a run of this tab is under way and a form is up; with no run, or no
  form, every step of `close_schematic_window` is in the order it had. Asked there, it
  takes no line down where it refuses nothing (the word `first` of `form_holds_question`).
- **R6 (ruling 5).** `Prev` and `Next` alone; a `Prev` or `Next` that asks nothing is left.
  The same question at a change of the selection behind the form is not built for. It DOES
  come in the user's form (the second reading's `S1` raised none): a real click on an empty
  place of the sheet with a value typed raised `Apply your changes to V1 before
  switching?` (my first cut of the probe stood at it, picture `shots/fm3R_stood_crop.png`).
  Answered `Yes` by a real Return with the refused close's line up, the line was gone from
  the form and from the status line (`logs/fm3R2.txt`, F4b). Its `No` and a click on
  another device: not driven.
- **R7 (ruling 6).** The tip's false statement now says "started in the background", and
  its explanation says that a simulator in a terminal window is not asked about. One more
  question for the mark that stays (a true statement), under the topic `Stopping a run`.
- **R8 (rulings 1 and 6).** The look for issue 2308 still has no bench of the tree whose
  run lasts: two were typed (`## Look steps`), both over within 2.5 seconds. NOT DONE; its
  steps are written and were typed against a stand-in. The look steps of issue 2309 are
  typed whole at both sizes; at 1366x768 they gained one key (the arrow key Down).

**What is built, by ruling**

- **Ruling 8 (the sheet worked on during the run; C).** The reader's steps were taken red
  first on the copy as it stood, with a background stand-in of the suite's own kind (probe
  `sc/p8.tcl`, record `logs/p8_red.txt`): after the Delete key, after a move with the key
  `m`, after `xschem select instance`, `xschem set_modify -2` and the Netlist entry the mark
  read `#888888` and `tctx::.drw_simulate` read `0`; one press of Simulate then started a
  second simulator (two `edsim.sh` alive, `pipe,1 pipe,2`), one more press stopped the
  second alone, and the first ran on with nothing listed. THE CAUSE WAS CHECKED BEFORE IT WAS
  BELIEVED: with `simulate_bg` set to `#123456` for the length of one edit the mark read
  `#123456` and the variable `0`: the mark took what the `set` of the Netlist variable just
  above had answered, and the variable took the `0` of the `catch` round the first line, as
  the reader had read. The cure: for a window whose run is under way (`simulate_run_here()`)
  `set_modify()` leaves the mark and the variable alone; for every other window its two
  lines are as they were. After the cure (`logs/p8_after.txt`): the mark and the variable
  read `orange` after each of those, ONE press stops the ONE simulator, no stand-in is left
  alive (by pid, none ended by a signal of mine), and a window with no run is as before
  (K0 and K6: after a run that ended by itself the mark is green and an edit makes it
  plain; the tab beside the run's tab is plain before and after an edit). The same for a
  run in a terminal entry with a stand-in terminal program (K7: before, a press started a
  second terminal; after, the one press ends the one terminal). And the save (choice R1).
- **Ruling 3 (the order in `close_schematic_window`).** At the key, the form's refusal for
  a typed value comes first (the line that was third), and with a run of this tab under way
  and a form up the form's refusal for an unsaved sheet behind it comes before the box
  (`tab_run_form_refuses`). The words are not changed. For a run of the Simulate button and
  for a run of an ASE-L session alike (rows F1 to F4). With no form up nothing changes (the
  matrix below, row F6); a form that holds nothing lets the box come (row F5).
- **Ruling 2 (a `button` entry counts only while its window shows the sheet of the press).**
  `simulate` notes the sheet beside the id; `tab_runs_under_way` asks `simulate_run_here`.
  Rows B7 (tabs) and B8 (windows of their own); B1, B4 and B6 hold.
- **Ruling 5 (`Prev` and `Next`).** `slickprop::maybe_apply_then` asks `form_line_applied`
  where its question was asked at `Prev` or `Next` and answered `Yes` or `No`. Rows N1 to
  N3, with the product's own question box pressed; N4 (`Cancel`) holds the line.
- **Rulings 1, 6 and 9 (papers).** Issue 2308's first lines say that it is about a run in
  the background and that the user's own entry opens a terminal; the tip says "in the
  background"; the look steps of issue 2309 were typed again with real keys (below); the
  receipt's `## Join` and family list are corrected. Issue 2200 gained the order with a
  form up; issue 2309 `Prev` and `Next`.
- **Ruling 4 is not built** (the run does not follow its sheet at a tab swap). Rulings 7
  and the cards are the driver's.

**Rows, each seen red first**

"As it stood" is the copy before this pass (its binary of 03:11 and its Tcl), run at 09:47
with the new rows (`logs/red.*`). "Old binary" is the run of 09:55 with this pass's Tcl
and the binary not yet built again (COMMON point 122, `logs/oldbin.*`).

| row | what | as it stood | old binary |
|---|---|---|---|
| S2308-B7 | a tab that took a closed tab's place is not asked about the other sheet's run, and its close stops nothing | RED (one run "its own", the box named “other”, `Stop it and close` ended the bench's simulator, the stop was said) | green in what it measures (red once for a slip of the row: it read the new tab's sheet after the close; corrected) |
| S2308-B8 | the same with windows of their own | RED (the same) | the same |
| S2308-M1 | the Delete key during the run: the mark stays, one press stops the one simulator, `u` | RED (mark `#888888`, variable `0`; a second simulator started, the first alive) | RED |
| S2308-M2 | a move with the key `m` | RED (the same) | RED |
| S2308-M3 | nothing edited: a click on the source, then `xschem set_modify -2` | RED (the click alone made the mark plain) | RED |
| S2308-M4 | the sheet edited and saved | RED (mark plain, the run listed no more; a second simulator) | RED |
| S2308-M5 | a run in a terminal entry, a stand-in terminal program | RED (mark plain; a second terminal started) | RED |
| S2308-M6 | a window with no run is as it was | green (a guard) | green |
| S2308-F1, F2 | a form up (typed; unsaved), a Simulate run: the form's line first, no box, nothing stopped | RED, RED (the box came, the simulator was ended, the stop was said) | green (the cure is Tcl) |
| S2308-F3, F4 | the same, a run of the bench's ASE-L session | RED, RED (the box came, the run was stopped) | green |
| S2308-F5 | a form that holds nothing: the box comes | green (a guard) | green |
| S2308-F6 | no form, an unsaved sheet: the box first, nothing asked | green (a guard) | green |
| N1-2309, N2-2309 | `Next` answered `Yes`; answered `No` (after Ctrl-w) | RED, RED (the status line kept the line; the form's own line had gone) | |
| N3-2309 | `Prev` answered `Yes` | RED (the same) | |
| N4-2309 | `Cancel` at the question: the line stays in both places | green (a guard) | |

Row F6 was red once at 1366x768 on two arms for a fault of the row: it read the unsaved
mark of whatever tab was current after the answer. It now reads it in the run's own tab,
before the key and after the answer, and is green at both sizes.

**The doors of a close, before against after (probe `sc/d.tcl`)**

Two tabs, the bench with the run in the second. Five kinds of run (a Simulate run, a run of
ASE-L, both, the campaign stand-in, the campaign with a Simulate run) against four doors
(the main window's close button on a tab, the tab menu's `Close tab`, File > `Close
schematic`, the key) against four states (no form; the form of V1 with a value typed; the
form with a wire drawn behind it; no form and a wire drawn). Records `logs/dB1.txt`,
`dB2.txt` (the copy as it stood, 09:51 and 09:55) and `logs/dA1.txt`, `dA2.txt` (after);
compared without the count of stand-in processes, which moves by itself.

- THE THREE DOORS OF ISSUE 2050: 0 differences, in every kind of run and every state.
- The key: six cells differ, all with a form up and a run listed (a Simulate run, a run of
  ASE-L, both; typed and unsaved): before the box, after `none` and the form's line in the
  status line. Every cell of the key without a form, and every cell under the campaign
  stand-in, is Before = After.

**In the user's form, real keys and a real pointer (the second reading's runner and helpers, copied)**

- 1920x1080 (`logs/ed2R.txt`): a real click on Simulate (orange, listed), a real click on
  V1 and a real Delete (26 devices to 25): the mark `orange`, the variable `orange`; ONE
  real click on Simulate: the simulator gone, nothing listed, the mark red.
- 1366x768 (`logs/lmR768.txt`): a real click on the sheet at 372,387 (the place whose click
  made the mark plain before): the mark `orange`; a real click on Simulate: the first
  simulator gone, nothing listed.
- 1920x1080, the order with a form up (`logs/fm3R2.txt`): the form of `V1` up with `7`
  typed, a real click on Simulate (orange, listed), the pointer moved onto the sheet with
  no click (the keyboard on the sheet), real Ctrl+W: NO box; the form's own line and the
  status line read `Press OK or Cancel in the form `Edit Properties` first: nothing was
  closed (Close)`; the simulator alive and listed, the mark orange. Then, the form gone
  and the sheet unsaved, real Ctrl+W: the box `A simulation is running: “tb_bandgap”
  (started with the Simulate button).` first, nothing asked about the sheet; a real Escape:
  the box gone, the simulator alive, the sheet there. ONE real click on Simulate: the
  simulator gone, nothing listed, the mark red.
- The first cut of that probe (`logs/fm3R.txt`) clicked the sheet before the key: the form
  asked its own question (choice R6) and the probe stood there to its `timeout` (below).
- NOT driven in the user's form, door by door. Ruling 8: a move, a save (File > `Save` or
  its key), a run in a terminal, a second tab, a window of its own, the Tip of the day up.
  Ruling 3: the form with an unsaved sheet behind it and nothing typed (the second
  refusal), a run of an ASE-L session, 1366x768, windows of their own; the three doors of
  issue 2050 (the matrix above is the fixture's). Ruling 2: the tab and the window that
  take a closed one's place (fixture only). Ruling 5: `Prev` and `Next` (the suite's
  two-device fixture, the question box pressed by `invoke`). No row presses a real key.

**The runs at the end of this pass (verdict lines in `/home/analog/gbs15/R15/E/r1/logs/*.verdicts`)**

All on the binary built at 09:56:39 and on the sources as they are at the end (`make -q`
answers 0; the last source change, the tip's topic, is of 10:08:38, before the family and
before the last run of the quiz fence).

| suite | no display | display | `--logdir` | 1366x768 display | 1366x768 `--logdir` |
|---|---|---|---|---|---|
| `test_ctrl_w_asks_while_simulate_runs_2308` | ALL PASS (3 checks) | ALL PASS (31) | ALL PASS (34) | ALL PASS (31) | ALL PASS (34) |
| `test_refused_close_line_goes_at_apply_2309` | ALL PASS (2) | ALL PASS (15) | ALL PASS (15) | ALL PASS (15) | ALL PASS (15) |

- These are `logs/a2.verdicts` and `logs/a7682.verdicts`, run after the last change of a
  row (F6) and of a suite's text. Before that change (`logs/a1.verdicts`,
  `logs/a768.verdicts`): the same greens, and row F6 red at 1366x768 on the two arms with
  a display.
- THE FAMILY, 37 suites on the three arms (`logs/fam.verdicts`, 10:12:47 to 10:24:04; the
  names in `r1/list_fam.txt`: the first build's list, the second reading's six and what
  else stands at a close or at the Simulate mark): 109 starts ALL PASS; 2 said `SKIP` on
  the arm without a display, as they do (`test_prop_form_readonly`,
  `test_close_other_window_1720`); no FAIL, TIMEOUT or NORESULT.
- THE FENCES on the three arms (`logs/fen.verdicts`, `logs/fen2.verdicts`,
  `logs/st3.verdicts`): `test_issue_stamp` ALL PASS (102 checks) on each arm, and again on
  each arm after the last change of an issue file; `test_home_isolation` ALL PASS (123) on
  each, and once more without a display at the end (`logs/hi1.verdicts`); `test_registered_banner_1626` ALL PASS (10) on each; `test_no_untitled_litter`
  ALL PASS (30, 31, 31); the last two once more without a display after the last change of
  a suite's text (10 and 30). `test_startup_quiz` was RED ONCE on the three arms (row A8: the new
  question was the seventh under the topic `Simulate button`); with the topic `Stopping a
  run` it is ALL PASS (796, 881, 881).
- `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15e`: exit 0, both lists end
  where they must, no entry twice, none outside a list, the quiz bank complete with no id
  twice (`logs/check_lists.txt`). `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok
  (0 problems)`, read again after the last change of an issue file.
- Not run: the whole regression (the driver's).

**Lessons for `doc/claude/TEST_LESSONS.md` at the join (not written there by this pass)**

- A row that reads `xschem get modified` (or the sheet's name) after a box was answered reads
  it for whatever tab is current then; on a smaller screen the pointer can stand over the
  other tab. Switch to the tab the row is about before each reading (row S2308-F6).
- A real-key probe never clicks the sheet while a form holds a typed value, unless the
  form's own question is what it is after: the question is a child of the FORM
  (`.dialog.__tk__messagebox`), it holds the script until it is answered, and an answer
  must be sent by a timer set before the click.
- A probe that walks the doors of a close with a form up AND an unsaved sheet needs a
  stand-in for `tk_messageBox`: the tab menu's `Close tab` raises the engine's own box
  there and the probe stands at it until its timeout.
- A real click on a button of `Ask Save` counts only after the box holds the grab; a click
  sent as soon as the window exists is lost and the question is recorded as declined.
- A row about a tab that takes a closed tab's place must read what the new tab shows right
  after `xschem new_schematic create`, not after the close it is about.
- A new quiz question looks up its topic's count first: row A8 of `test_startup_quiz` goes
  red at the seventh question of one topic.

**About my own runs in this pass**

- Every start was behind the guard, through `run_suites.sh` or `timeout <n>
  gated_xschem.sh` (the real-key probes through the second reading's runner, copied), at
  `nice -n 15 ionice -c 3`, with `env -u DISPLAY AUDIT_DISPLAY=private` and
  `TMPDIR=/home/analog/t15/e`; `make` was serial. The guard waited twice, 180 s in all
  (120 s before the second record of the doors, 60 s before the first run of the arms).
- No `kill`, `pkill` or `killall` was run. No permission check refused anything.
- ONE PROBE STOOD AT A BOX: the first cut of the doors probe (`sc/d.tcl`, run `dB1`) stood
  at the engine's own box `bench.sch: UNSAVED data: want to exit?` (the tab menu's `Close
  tab` on an unsaved sheet, a door of issue 2050: before and after alike). It was a
  background task of mine and I ended it with the harness's TaskStop about 160 s in; by pid
  nothing of mine was alive after; the one folder it left in my temp folder
  (`xvfb-run.yhOg86`, an `Xauthority` file) was removed by its whole path. The probe then
  got a stand-in for `tk_messageBox` that notes the words and answers `cancel`; the record
  of the stood run is kept as `logs/dB1_stood.txt`.
- ONE PROBE ENDED AT ITS OWN `timeout` (400 s, 10:24:25 to 10:31:05): the first cut of the
  form-up probe (`sc/u_form3.tcl`, run `fm3R`) clicked the sheet with a value typed in the
  form, and the form's own question `Apply your changes to V1 before switching?` held the
  script (the helpers' box watcher looks at children of the main window; this box is a
  child of the form). Its stand-in simulator had ended by itself by then. The second cut
  (`sc/u_form3b.tcl`) moves the pointer instead and watches for that box. The folder the
  timed-out start left in my temp folder (`xvfb-run.CpjAe6`) was removed by its whole
  path. Each of these two starts may have left one `/tmp/xschem_emergencysave_*` folder
  (by its time, `/tmp/xschem_emergencysave_tb_bandgap_9hpYrC5spJ` for the second); I
  removed nothing in `/tmp`.
- ONE CHAIN RAN WITH NO HANDLE: the chain of the fences and the family was started with an
  `&` inside a background task of mine, so nothing could have stopped it but each start's
  own `timeout`. It ended by itself at 10:24:04 (`logs/chain2.run`); the later chains
  (`final.sh`, `chain3.sh`) ran as plain background tasks. A slip of mine, said here so
  that it is not repeated.
- Stand-in simulators and stand-in terminals: listed by pid at the end of every probe and
  by the rows; none was ended by a signal of mine (each ended by itself, when its hold
  file went, or through the product's own Stop). A real simulator was started twice, each
  time by the product's own entry `Ngspice batch` on a scratch copy of a bench of the tree
  (`classD_amp`, `led_driver`); each had ended by itself within 2.5 seconds. The probe
  with a terminal entry (`sc/p8.tcl`, a stand-in terminal program) and every real-key
  probe write `DISPLAY` into their record before a press: a private display each time.
  The doors probe sets no terminal entry. No terminal window opened anywhere.
- The newest shared log before my first start and after my last is `/tmp/Xschem.log.5` of
  14 December 15:29:00: no start of mine wrote there. My temp folder `/home/analog/t15/e` is
  empty at the end, and by `ps` nothing of mine is alive. Autosave files in the copy
  outside `tests/headless/.scratch`: 0.
- The settings of the real-key probes are copies of `/home/analog/gbs15/R9/C/reh/home0/.xschem`
  in throwaway homes under `/home/analog/gbs15/R15/E/r1/homes/`; the benches are scratch
  copies under `r1/wa/` and `r1/was/`. Nothing of a tree was saved; no other copy or tree
  was written to (the other `g15` copies were read with `git status` and `git diff` only).

## Repair pass, second

The rulings of `/home/analog/gbs15/R15/rulings15_E1c.md` on the closing read of the repair
pass (`/home/analog/gbs15/driver/verify15_E1c.md`), built in the same copy `/home/analog/g15e`
(uncommitted on `ee873322f`; nothing committed): rulings 1, 2, 4 and 5. Started at 13:00:15
by `date` on 15 December 2026; the last start ended at 14:15 and this section was closed at
14:17 (of that time the guard held my starts for 1740 s). Probes, logs and records are in
`/home/analog/gbs15/R15/E/r2/` (`sc/` the probes, `logs/` the records and verdicts; the
closing reader's probes `q0`, `q1`, `q2` and its helpers are copies there, pointed at that
folder; nothing was changed in the reader's folder).

**Join: every proc and C function changed or added in this pass, by name**

- `src/actions.c`: added `simulate_run_listed()` (static, above `simulate_run_here()`);
  changed `simulate_run_here()` (one line: a run that is not listed answers 0; its comment)
  and the comment in `set_modify()` above its two lines for the Simulate mark (the code of
  `set_modify()` is not changed).
- `src/save.c`: changed `save_schematic()`: one variable (`run_here`), one line where the
  window's name changes (`run_here = simulate_run_here();`), one block where a Save as has
  worked (the note follows the name, before `set_modify(-1)`), and the comment above its
  last lines for the Simulate mark.
- `src/xschem.h` is not changed (no rebuild of the whole of `src/`: `make` compiled
  `actions.c` and `save.c` and linked; its one warning is an older line of `actions.c`,
  not of this pass: `logs/make.log`).
- `src/xschem.tcl`: the comment above `::simulate_run_here` alone. No proc is changed:
  `simulate_runs_under_way`, `tab_runs_under_way`, `close_schematic_window` and what every
  door asks are as they were.
- `src/startup_quiz_bank.tcl`: `simulate-mark-stays-while-sheet-is-edited` reworded
  (question, explanation, two more proofs).
- `tests/headless/test_ctrl_w_asks_while_simulate_runs_2308.tcl`: row M5 turned, rows M7
  and M8 added, their names in the `skip:` line, the header's line for the rows M.
- Papers: issue 2308 (the first lines, the bullet of the mark, a bullet for `Save as`, two
  Limits, Open 6, the suite's list, where it was driven); this receipt (the look card's
  step 4 and this section).
- What a merge must keep, beside the lists above: in `simulate_run_here()` the line
  `if(!simulate_run_listed(v)) return 0;` between the read of the id and the read of the
  note; in `save_schematic()` the line `run_here = simulate_run_here();` BEFORE the two
  `my_strdup2` lines that change the window's name, and the block `if(run_here) {` BEFORE
  `set_modify(-1)` (after it, `set_modify(0)` would take the mark off first).

**What is built, by ruling**

- **Ruling 1 (one rule; a terminal entry as on the base).** `simulate_run_here()` now asks
  three things: the window holds the id, THE RUN IS LISTED, the window shows the sheet of
  the press. "Listed" is `simulate_runs_under_way`'s own test, read in C from the
  variables that proc reads (`simulate_run_listed()`: the id is a whole number,
  `execute(pipe,<id>)` is there, the first word of `execute(cmd,<id>)` is not the first
  word of `terminal`). So the mark, the variable and the id are kept through an edit and
  a save exactly where the run is one the doors ask about; for a simulator in a terminal
  window `set_modify()` and the end of `save_schematic()` run their lines as they did
  before the item. Nothing of the list, of issue 1998's rule or of a door is changed.
- **Ruling 2 (File > `Save as` during a run the doors ask about).** Where the run was this
  window's before the name changed, the note of the press follows the new name when the
  Save as has worked; the mark, the variable and the id stay, Ctrl+W and File > `Quit
  Xschem` ask (they name the sheet by its new name, as the list always named the sheet
  the window shows), and one press of Simulate stops the one simulator. A Save as that
  failed comes back before any of it: the name, the note, the mark and the run are as
  they were. The tip's words "or saved" hold for both saves now.
- **Ruling 4 (the look card).** Step 4 of issue 2308's look (`## Look steps` above) has
  the click on the main window's title bar before the pointer is moved, and says what the
  key does from the form's field. Typed again with real keys and a real pointer at both
  sizes (below).
- **Ruling 5 (papers, rows).** The comment above `simulate_run_here()` says what stays of
  the note (it is written at every press and stays after the run's end and after its
  window was closed; it is read only beside an id). Row M7 is the row for `Save as`, row
  M8 presses Simulate after the run's END on a sheet edited during the run. The confirm
  cards are below, each with how it is undone.
- Rulings 3 and 6 are not of this pass: nothing is built for another file loaded into the
  window (issue 2308's Limit now says it as measured), nor for the green mark after a
  run's end.

**The reader's table of F1, measured before and after** (the reader's `q2`, E11, and
`sc/r2p.tcl`, section A, with the pids of every start; the terminal program is a stand-in
that opens no window; `DISPLAY` was read before each press: a private display)

| cell | the base (`logs/r2p_base.txt`) | the copy as it stood (`logs/r2p_before.txt`) | now (`logs/r2p_after.txt`) |
|---|---|---|---|
| the mark after the edit | `#888888`, variable `0`, the id kept | `orange`, `orange` | `#888888`, variable `#888888`, the id kept |
| the one press | a NEW terminal; the first stays | the terminal ENDED, nothing started, the mark red | a NEW terminal; the first stays |
| the mark after a save | `#888888`, the id forgotten | `orange`, the id kept | `#888888`, the id forgotten |
| the one press after the save | a NEW terminal; the first stays | the terminal ended, nothing started | a NEW terminal; the first stays |

- The reader's whole `q2` on the copy as it stood (`logs/q2_before.txt`) is the reader's
  own record line for line (`Ev/c1/logs/q2A.txt`: 0 differences). After the pass
  (`logs/q2_after.txt`) it differs from that record in E5 (`Save as`: kept, both doors ask,
  one press stops) and E11 (the terminal entry) alone; E11 differs from the BASE's record
  (`q2B.txt`, the note left out) in ONE word: the variable after the edit (card C2).
- A background stand-in's cells are unchanged: rows M1 to M4 and M6 are green before and
  after, and every line of `q2` outside E5 and E11 is the same as before the pass (E1, E2,
  E2b, the five doors after a save, E4, E6 to E10, E12).
- A SHEET WITH NO RUN UNDER WAY: the reader's `q1` again (`logs/q1_after.txt`): 0
  differences against the reader's record of the copy and, the note left out, 0 against
  the base's. `q0` (no display, `logs/q0_after.txt`): one state differs from the base's
  record, the first pass's cure (a run started by `execute` with an id kept by hand: a
  save keeps it); an id with NO run behind it is now taken off at a save, as on the base
  (the first pass kept it: card C3).

**What `set_modify()` costs** (`sc/r2p.tcl`, section T: the least of three rounds of 2000
calls each, microseconds a call; the autosave off; the machine's load beside each run was
10.9, 12.8 and 9.5)

| 2000 times | the base | the copy as it stood | now |
|---|---|---|---|
| `xschem set_modify 1`, no run | 13.0 | 18.0 | 15.1 |
| `xschem set_modify -2`, no run | 13.6 | 16.1 | 15.6 |
| a wire drawn (`xschem wire`), no run | 1923 | 2061 | 1919 |
| `xschem set_modify 1`, a background run under way | 20.3 | 12.8 | 12.5 |
| `xschem set_modify -2`, a background run under way | 22.3 | 11.5 | 11.9 |
| a wire drawn, a background run under way | 2120 | 2274 | 1889 |
| `xschem set_modify 1`, a terminal entry's run | 19.1 | 10.4 | 16.7 |
| `xschem set_modify -2`, a terminal entry's run | 17.5 | 10.2 | 15.1 |

- What the pass adds runs only for a window that holds an id (a run under way): two reads
  of `execute(...)`, one of `terminal`, two list splits; no script. With no id the
  function returns at its first read, as before. With a background run under way the
  figures before and after are the same within what the machine's load moves (the rows
  with no run moved by more, with no line of theirs changed).
- For a terminal entry the cost is the base's again (the two lines for the mark run, as
  they did before the item); as the copy stood they were skipped.
- An edit as a whole (a wire drawn: the undo step, the wire, the redraw) costs about two
  milliseconds; `set_modify()` is under one hundredth of it.

**Rows, each seen red first** (the suite on the binary of 09:56 before `make`, COMMON
point 122: `logs/oldbin.*`; then on the binary of 13:12: `logs/new.*`)

| row | what | the old binary | now |
|---|---|---|---|
| S2308-M5 (turned) | a simulator in a terminal window is as it always was: an edit takes the mark off, the next press opens a NEW terminal and the first stays; a save takes the mark off and forgets the id, and the next press opens a new terminal | RED | green |
| S2308-M7 (new) | File > `Save as` during the run: the mark, the run listed, Ctrl+W asks, one press stops; a Save as that failed leaves all as it was | RED | green |
| S2308-M8 (new) | the press after the run's END on a sheet edited during the run: one simulator, the window's run | green (a guard: as on the base) | green |

- The old binary: 2 FAILED, 31 passed. Rows M1 to M4 and M6 were green there and are
  green now. No row that stood was weakened: M5 is the row the ruling turns.
- Row M5 reads the variable after the edit as "not orange" (what a press of Simulate
  reads), not as a colour.

**The look card's step 4, typed again** (`sc/u_look4.tcl`, the user's start line, a copy
of the kept copy of the user's settings, a scratch copy of the bandgap bench, a private
display under openbox, real keys and a real pointer, a background stand-in set by the
probe; `DISPLAY` is written before the click on Simulate)

- 1920x1080 (`logs/lk4t_1080.txt`) and 1366x768 (`logs/lk4t_768.txt`): a real click on
  Simulate (orange, one run listed); a real click on `V1`, real `q`, a real double click
  in `value` and `7` typed; A REAL CLICK ON THE MAIN WINDOW'S TITLE BAR (the window
  manager's strip, 9 pixels under the frame's top): the keyboard is on the sheet, the
  selection and the typed `7` stay; the pointer moved onto the sheet with no click; real
  Ctrl+W: NO box, the form's own line and the status line read `Press OK or Cancel in the
  form `Edit Properties` first: nothing was closed (Close)`, the simulator alive, the mark
  orange. A real click on `Cancel`; a real click on the sheet and real Ctrl+W: the box `A
  simulation is running: “tb_bandgap” (started with the Simulate button).`; a real Escape
  keeps the tab and the run; ONE real click on Simulate: the simulator gone, the mark red.
- At 1366x768 the first cut of the probe clicked the sheet where the Library Manager
  stands (the keyboard went there) and stopped at "no form" (`logs/lk4_768.txt`): the card
  now says to click the sheet at its right and to press the arrow key Down once.
- The place the closing reader clicked (12 pixels above the sheet's toplevel) is, by
  `winfo containing`, the strip of the menu bar (`.#menubar`), at a place where no entry
  stands; typed there too at both sizes (`logs/lk4c_1080.txt`, `lk4c_768.txt`): the
  keyboard goes to the main window as well and the step holds (card C7).

**Confirm cards: every choice of this pass that the rulings do not spell out, each with how it is undone**

- **C1 (ruling 1).** The rule is READ IN C from the variables `simulate_runs_under_way`
  reads, not asked of that proc: `set_modify()` runs at every edit, and the proc looks
  through every window. Rows M1 and M5 hold the two together (a background run: kept and
  listed; a terminal entry: not kept and not listed). The other option: one copy of the
  rule, C asking a proc that looks the window up in `simulate_runs_under_way`, at the
  cost of a script at every edit during a run. Undone by: the body of
  `simulate_run_listed()` replaced by that one question.
- **C2 (ruling 1).** For a terminal entry the window's variable `tctx::<window>_simulate`
  reads the PLAIN COLOUR after an edit where the base read `0` (there the two lines took
  the interpreter's last result: the `0` of a `catch`). The mark right after the edit, the
  id and both presses are the base's. Nothing a press reads tells the two apart
  (`simulate_from_button` asks whether it reads `orange`). What a designer can see of it,
  measured (`sc/r2k.tcl`, `logs/r2k2_base.txt`, `logs/r2k2_after.txt`: two tabs, the other
  sheet with the green mark of a run that ended, the bench in the second tab with the
  stand-in terminal open and the sheet edited; the first tab in front, then the bench's
  again): on the BASE the bench's Simulate button then shows the OTHER tab's green (the
  mark cannot be put back from a `0`); now it is plain, as right after the edit. The one
  press after it opens a new terminal on both. The other option: the base's two lines for
  a window that holds an id whose run is not asked about. Undone by: those two lines
  (`tclresult()`) inside `if(!simulate_run_here())` where the window holds an id.
- **C3 (ruling 1).** An id with NO run behind it (no pipe: set by hand, as a row could) is
  no run under way: a save takes it off, as on the base; the first pass kept it. It
  follows from the one rule. Undone by: the pipe's test taken out of
  `simulate_run_listed()` (the terminal's test alone).
- **C4 (ruling 2).** The note follows the name only where a note is there (a run told by
  its id alone has none and stays told by the id), and only when the Save as has worked.
  Undone by: the `Tcl_GetVar` test taken out of the block.
- **C5 (ruling 2).** "The run was this window's before the rename" is `simulate_run_here()`
  asked before the name changes: for a terminal entry (measured: `r2p`, S3) and for a
  window into which another file was loaded during the run (S4) a `Save as` is as on the
  base: the mark plain, the id forgotten. The other option: follow for every window that
  holds an id. Undone by: `run_here` set where the window holds an id.
- **C6 (ruling 2).** A `Save as` one level down in the bench changes no name at the top
  level: the run is kept there as a File > `Save` one level down keeps it (read in the
  code; not driven).
- **C7 (ruling 4).** The card says "Click the main window's title bar": typed on the
  window manager's strip at both sizes. The other option: "an empty place of the menu
  bar", the place the reader's click had gone to (it holds too; such a place is not there
  at every width of the window). Undone by: the step's words.
- **C8 (ruling 5).** Row M8 expects the mark `Green` after the run's end over a sheet
  edited during the run: the base's and today's behaviour, the user's card of ruling 6.
  Where the user rules otherwise, the second element of M8 turns with it.
- **C9 (the tip).** `simulate-mark-stays-while-sheet-is-edited` now says "a simulator that
  the Simulate button started in the background", "(File > Save or Save as)", and that a
  simulator in a terminal window is as it was; two proofs were added. The old words were
  looked for in every suite and paper of the tree: they stood in the bank alone. Undone
  by: the old words (they are false for a terminal entry now).
- **C10 (ruling 5).** Nothing takes the note away at the run's end: the comment says so
  and why it harms nothing. The other option: `execute_fileevent` unsets it beside the id.

**Not driven in the user's form, door by door**

- Ruling 1: a real terminal and a real simulator (none may open; the copy of the user's
  settings names `xterm`, which is not on this machine); real keys. The cells are the
  fixture's, with a stand-in terminal program and script-level presses.
- Ruling 2: File > `Save as` by the menu and its file chooser (the rows and probes give
  the name to `xschem saveas <file> schematic`, the function the chooser ends in); a
  second tab; a window of its own; one level down; `Save as symbol`; ASE-L's own close
  after a Save as; the autosave on.
- Ruling 4: the user's own window manager (typed under openbox on a private display);
  steps 1 and 3 and 7 of the look were not typed again; no real simulator (a stand-in).
- Ruling 5: rows only.
- The three doors of issue 2050 with a run after a `Save as`: not driven (the doors
  probe below has every kind of run and a form up, with no save).

**The doors of a close, before this pass against after** (the first pass's probe `sc/d.tcl`,
copied; two tabs, the bench with the run in the second; five kinds of run against the main
window's close button on a tab, the tab menu's `Close tab`, File > `Close schematic` and
the key, against no form, the form with a value typed, the form with a wire drawn behind
it, and no form with a wire drawn): `logs/dA1.txt` and `logs/dA2.txt` against the first
pass's records of the same names, compared without the count of stand-in processes: 0
differences in every cell, the three doors of issue 2050 and the key alike. No proc of a
door is changed by this pass; a terminal entry is not among the probe's kinds of run (no
door asks about one, before and after).

**The runs at the end of this pass** (verdict lines in `/home/analog/gbs15/R15/E/r2/logs/*.verdicts`;
the binary is the one built at 13:12:27, `make -q -C src` answers 0)

| suite | no display | display | `--logdir` | 1366x768 display | 1366x768 `--logdir` |
|---|---|---|---|---|---|
| `test_ctrl_w_asks_while_simulate_runs_2308` | ALL PASS (3 checks) | ALL PASS (33) | ALL PASS (36) | ALL PASS (33) | ALL PASS (36) |
| `test_refused_close_line_goes_at_apply_2309` | ALL PASS (2) | ALL PASS (15) | ALL PASS (15) | ALL PASS (15) | ALL PASS (15) |

- THE FAMILY, the first pass's 37 suites on the three arms (`logs/fam.verdicts`, 13:21:19 to
  13:32; the names in `r2/list_fam.txt`): 109 starts ALL PASS; 2 said `SKIP` on the arm
  without a display, as they do (`test_prop_form_readonly`,
  `test_close_other_window_1720`); no FAIL, TIMEOUT or NORESULT.
- THE FENCES on the three arms (`logs/fen.verdicts`, `logs/fen2.verdicts`):
  `test_issue_stamp` ALL PASS (102 checks) on each arm; `test_home_isolation` ALL PASS
  (123) on each; `test_registered_banner_1626` ALL PASS (10) on each;
  `test_no_untitled_litter` ALL PASS (30, 31, 31). `test_startup_quiz` was RED ONCE on the
  three arms (row A9: the reworded tip's explanation was longer than its budget); with the
  explanation shortened it is ALL PASS (796, 881, 881).
- `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15e`: exit 0 (both lists end
  where they must, no entry twice, none outside a list, the quiz bank complete with no id
  twice: `logs/check_lists.txt`). `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok
  (0 problems)`, after the last change of an issue file.
- AFTER THE LAST CHANGE OF A SOURCE FILE (the tip's explanation, shortened at 13:40, after
  the family and the item's suites had run): `test_startup_quiz` on the three arms (above),
  and once more on the three arms (`logs/last.verdicts`, 14:09 to 14:15) the item's two
  suites (ALL PASS: 3, 33, 36 and 2, 15, 15) and the one suite of the family that names
  the quiz, `test_close_schematic_ok_writes_discard_line_2231` (ALL PASS: 4, 3, 12). The
  other 36 suites of the family ran before that change of the bank's text and were not
  run again.
- Not run: the whole regression (the driver's).

**About my own runs in this pass**

- Every start was one shell line behind the guard (`sh /home/analog/gbs15/R15/ok_to_run.sh`),
  at `nice -n 15 ionice -c 3`, with `env -u DISPLAY AUDIT_DISPLAY=private` and
  `TMPDIR=/home/analog/t15/e`, through `run_suites.sh` or `timeout 400 gated_xschem.sh`
  (the real-key probes through the first pass's runner, copied); one process tree at a
  time; `make` was serial (two files and the link). The guard waited five times for the
  load, 1740 s in all (60 s, 120 s, 840 s, 480 s, 240 s). Four of my commands were moved
  to the background by the harness while they ran or while the guard slept; I started
  nothing until each had ended.
- No `kill`, `pkill` or `killall` was run, and no TaskStop. No permission check refused
  anything. Nothing was committed.
- ONE STAND-IN OUTLIVED ITS PROBE, and ended by itself: the first cut of the look probe at
  1366x768 (`logs/lk4_768.txt`) had clicked Simulate and then stopped at "no form" (its
  click on the sheet had gone to the Library Manager); the stand-in it had started (pid
  3054723) lasted its minute and wrote its last line; by `ps` it was gone at 13:18:58, and
  I started nothing while it lived. The probe now stops before the click on Simulate where
  the source is not in view.
- ONE PROBE'S FIRST CUT MEASURED THE WRONG ENTRY (`sc/r2k.tcl`, records `logs/r2k_base.txt`,
  `r2k_after.txt`, `r2k_dbg.txt`: kept, not evidence): it set the terminal entry with the
  other tab in front, and the Simulate entries are kept per window, so the bench's tab ran
  the background stand-in. The second cut sets the entry with the bench's tab in front and
  writes the entry in force beside its record (`logs/r2k2_*.txt.dbg`).
- Stand-in simulators and stand-in terminals: each was started by the product's own
  Simulate and ended by itself when its hold file went (or after its minute), or through
  the product's own stop (a press of Simulate); none by a signal of mine. What each start
  made and what was alive after it is listed by pid in `logs/r2p_*.txt.pids`,
  `logs/r2k2_*.txt.pids` and `logs/lk4*.txt.pids`; the reader's probes write `stand-ins
  left {}` after each section (no pid in it); the suite's rows read by pid what is alive
  after each. `DISPLAY` was read before each press with a terminal entry and before each
  real click on Simulate and is in those records: a private display each time. No real
  simulator and no real terminal was started. By `ps` at the end nothing of mine is alive.
- The newest shared log before my first start and after my last is `/tmp/Xschem.log.5` of
  14 December 15:29: no start of mine wrote there. Nothing in `/tmp` was written, moved or
  removed by me. My temp folder `/home/analog/t15/e` is empty at the end.
- Written: the copy `/home/analog/g15e` (the files of `## Join` above) and
  `/home/analog/gbs15/R15/E/r2/`. The settings of the real-key probes are copies of
  `/home/analog/gbs15/R9/C/reh/home0/.xschem` in throwaway homes under `r2/homes/`; the
  benches are scratch copies under `r2/was/` (from the first pass's `r1/wa/`, read only).
  The base `/home/analog/g15base` was started three times for records (`r2p_base`,
  `r2k_base`, `r2k2_base`); `git status --porcelain` there is empty after them.
