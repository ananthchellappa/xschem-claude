# R9-R — ASE-L: the run key refused with the session window minimized (2013), the Simulation Log window's last line (2014), the delete of a result that is already gone (2015)

Item R of the ninth round, 8 December 2026. Copy: `/home/analog/g9r` (at `bf872871b`, nothing
committed). Probes and logs: `/home/analog/gbs15/R9/R/` (`logs/`, `reh/`). All three issue numbers
are used.

**Procs changed** (full names): `ase::ui::door_refused`, `ase::ui::kept_refusal` (one line each: the
call of the new helper), `ase::ui::run_finished` (the stopped arm: which line), `ase::ui::lbl_run_stopped_log`
(takes the door, default as before), `ase::ui::do_stop` (hands the door to the mark),
`ase::ui::runquit_answer` (names its door), `ase::run_done` (records the door in `last_run`),
`ase::run_stop_mark` (takes the door, default `stop`; the first door is kept), `ase::last_run_end`
(one more key, `stophow`), `ase::saved_delete` (the arm for a name that is not listed).
**Procs added**: `ase::ui::refusal_ciw_front`, `ase::run_stop_how`, `ase::saved_gone`,
`ase::ui::lbl_rdel_gone`. **Namespace variable added**: `ase::ui::stopby`. No C.
**Not changed**: `ase::run_ciw_raise`, `ase::ui::status_front`, `ase::run_log_footer` (the log
file's last line), `ase::ui::lbl_rsave_notsaved`, the one rule of the line over the status bar.

## The repair pass (after the second reader's report, `/home/analog/gbs15/driver/verify9_R.md`; rulings `/home/analog/gbs15/R9/rulings9_R.md`)

Where this section and a later one differ, this one is the last state.

**Procs changed in this pass**: `ase::ui::refusal_ciw_front` (the plain raise with a wait first, the
keyboard given back after a second map), `ase::saved_delete` (one more argument, `listed`, default
0; the folder that cannot be read; a name asked twice; the label asked of `ase::saved_unlisted_why`),
`ase::saved_gone` (only the folder of the very name), `ase::ui::rdel_go` (passes `listed` 1).
**Procs added**: `ase::ui::ciw_raise_plain`, `ase::ui::ciw_raise_wait_ms`, `ase::ui::kbd_back`,
`ase::ui::kbd_back_ms`, `ase::saved_unlisted_why`, `ase::ui::lbl_rdel_nosuch`,
`ase::ui::lbl_rdel_badname`, `ase::ui::lbl_rdel_unreadable`. **Namespace variable added**:
`ase::ui::kbdback`. **Not changed**: `ase::run_ciw_raise` (so the refusal during a run, its other
caller, is exactly as before), `ase::ui::door_refused`, `ase::ui::kept_refusal`, everything of 2014.
Quiz: the proofs of `run-key-refused-minimized-ciw` and `delete-result-already-gone` follow the
procs; the first one's explanation now says that the keyboard stays on the sheet.

**Each finding was reproduced first**, by running this copy's suites with a copy of the first cut's
source folder (`/home/analog/gbs15/R9/R/cut1/src`, made before any change of this pass;
`logs/p2-2013-cut1.log`, `logs/p2-2015-cut1.log`), which is also how every new row was seen red.

### F1 (2013): the keyboard after the raise

*Reproduced* (first cut, suite fixture, 1920x1080): the key twice: `answered 1 0, keyboard on the
sheet after 0 0`; ten presses with nothing clicked: `answered 0 of 10`; the Command window closed
first: `answered 1 0`.

*Repair: both ways the ruling names, in the item's own helper.* (1) The plain raise gets a short
bounded wait before the check (`ase::ui::ciw_raise_plain`: `raise`, then the stacking order asked
every 10 ms for at most `ase::ui::ciw_raise_wait_ms`, 250 ms): under a window manager that restacks
a moment later the second map is not taken at all and the keyboard never moves. (2) Where the
second map is still needed (the Command window closed or minimized by the user; a display that
ignores a plain raise) `ase::run_ciw_raise` is called as before and the keyboard is then given
back to the widget that had it (`ase::ui::kbd_back`: checked every 50 ms without holding the
editor, put back when found on the Command window, at most three times, ended 400 ms after the
last time or after 1.5 s when it never left; never from a third window of xschem, never from
another program). *Why both:* the wait alone leaves a display that ignores a raise (by the table
over `ase::run_ciw_raise`, the user's own) with the keyboard on the Command window; the way back
alone leaves every press under openbox with a Command window that goes and comes. *Why in the
helper and not in `ase::run_ciw_raise`:* that proc serves four other doors; the ruling leaves its
own race for a card.

*Kept* (rows W1 W1b W4 W4b W5 W2 W3 G1, all green): the Command window above the sheet, the session
window minimized, nothing over a box that holds the pointer, the two boxes back above, nothing
without a display.

*Rows* (suite 2013, red on the first cut): **W6** the key pressed twice with nothing clicked: both
answered (the Command window shows the sentence as often again: its lines counted), the keyboard
read on the sheet after each. **W7** ten presses, the sheet raised over the Command window before
each (a raise alone, no click, the keyboard never asked for): answered, keyboard on the sheet,
Command window in front, each counted. **W8** the Command window closed by the user: it is on the
screen again, in front (F2, as built), the keyboard back on the sheet, the key again answered.
**W9** the plain raise stood in for as ignored: the second map, the keyboard given back, both
presses answered. **G2** (both arms) the two new procs do nothing with no window.

*The counts.* Ten presses at 1920x1080: answered 10, keyboard on the sheet after 10, Command window
in front after 10 (three runs of the suite, `logs/p2-mine-disp.log`: 30 of 30). Ten presses at
1366x768 under openbox: 10, 10, 10 (`logs/p2-mine-1366.log`). None swallowed.
*In the user's form* (their start line, a copy of their settings pointed at the simulator copy,
`PATH=/home/analog/gbs15/R9/simbin:$PATH`; the probe's own line: `ngspice on PATH:
/home/analog/gbs15/R9/simbin/ngspice`; no simulation is started, the run is refused; probe
`reh/sc/r13b.tcl`, logs `reh/logs/r13b_1366.txt`, `r13b_1920.txt`): ASE-L minimized, the run
directory read-only, the key and the key again with nothing clicked, five times over, the sheet
raised over the Command window between the pairs by a raise alone. At 1366x768 and at 1920x1080:
the sentence count in the Command window went 0, 1, 2 … 10 (ten of ten presses answered), the
keyboard was on the sheet after ten of ten, the Command window above the sheet after ten of ten
with the sentence as its last line, ASE-L still minimized.

*Corrected:* the table of the first pass below said the keyboard was "on the sheet" at 1366x768 and
"on the Command window" at 1920x1080: the screen size did not decide it, the race did; after this
pass it is on the sheet at both. Issue 2013's Limits say that the user's own X server was not
measured (it becomes a look: Open 3 there).

### F2 (2013): a Command window the user minimized or closed opens again

Not changed (the ruling). One line in issue 2013's Limits, and Open 2 there for the confirm card.

### F3 (2015) and my own F1: the corners of the sentence

*Reproduced* (first cut, `logs/p2-2015-cut1.log`): `{first first}` -> `Deleted 1 saved result. first
is already gone: …`; an empty name -> ` is already gone: …`; `../x` -> `../x is already gone: …`;
`seventh` gone with a folder `seventh-2` beside -> `seventh exists and is not a saved result.`; a
script's `neversaved` -> `neversaved is already gone: … after this list was filled …`.

*Repair.* `ase::saved_delete` skips a name this very call has removed. For a name that is not
listed, `ase::saved_unlisted_why` picks the sentence: no name of a saved result
(`ase::saved_name_ok` says so: empty, a path in it) -> `'../x' is no name of a saved result (a name
has 1 to 64 characters and no / or \): nothing was deleted.`; an entry of the very name is there ->
the old sentence, as before; the result is not there and the asker has a list (`listed` 1, the
Delete dialog) -> `… is already gone: …`; not there and no list (a script) -> `No saved result is
named neversaved: nothing was deleted.` `ase::saved_gone` looks at the folder of the very name only.
The name check is made only for a name that is not listed, so a listed result with an odd name can
still be deleted.

*Rows* (suite 2015, red on the first cut): **C7** a name asked twice; **C8** an empty name, `../x`,
and `../keep` beside a real result `keep` (nothing deleted); **C9** gone with a like-named folder
beside; **C10** a script's name, never saved and removed. *Kept*: C1 to C6, W1, W2 green (the row
gone, nothing selected, a folder or file of the very name keeps the old sentence).

### The older raise of `ase::saved_delete` on an unreadable folder

*Reproduced* (first cut): `couldn't read directory "…/saved/glib/bench/": permission denied` out of
the proc (C11), and out of the dialog's `Delete`, `OK` (W3: the suite raised there).
*Repair, a few lines:* before anything is tried, a folder of the saved results that is there and
cannot be read gives one sentence for the names asked, `Delete failed: the folder of the saved
results, …, cannot be read: make that folder readable, then press Delete again.`, and no raise.
(Only that cause is answered so: a raise of the listing for any other reason is still a raise,
because the sentence would not be true of it.) *Rows:* **C11** (core: the sentence,
nothing removed, the cure followed: deleted) and **W3** (the dialog: the line in view over the
buttons, the row still selected, nothing removed; the folder made readable and `Delete` with no
click: `Deleted 1 saved result.`). Left, and in issue 2015's Open: the lists of the Select, Save
and Delete dialogs are filled by a listing (`ase::saved_list`) that still raises on such a folder;
that is each dialog's fill, about as many lines again per dialog, not built.

### What this pass ran

All through `tests/headless/run_suites.sh`, `env -u DISPLAY AUDIT_DISPLAY=private`, `nice -n 15
ionice -c 3`, one after another (`/home/analog/gbs15/R9/R/pass2.sh`), with the repairs in `src/`
(two lines of `ase::saved_delete` were narrowed after these runs: the last bullet but two):

- My three suites, three times on each arm: display `RESULT: 9/9 runs passed` (2013: 13 checks,
  2014: 9, 2015: 14; `logs/p2-mine-disp.log`), `--nogui` `RESULT: 9/9 runs passed` (2 / 3 / 11;
  `logs/p2-mine-nogui.log`). At 1366x768 under openbox: 3/3 (`logs/p2-mine-1366.log`). With
  `--logdir`: 3/3 (`logs/p2-mine-logdir.log`).
- The family the reader ran, display arm: `RESULT: 13/13 runs passed` (`logs/p2-family-disp.log`):
  1984, 1979, 1705, 1964, 1764, 1948, 1970, 1968, 1946, 1965, `test_ase_log_seam_0207`,
  `test_calc_refusal_ciw`, `test_ase_window`.
- The family and the fences, `--nogui`: `RESULT: 29/29 runs passed (2 skipped)`
  (`logs/p2-family-nogui.log`): the 31 of the reader's list; `test_ase_log_seam_0207` and
  `test_calc_refusal_ciw` skip themselves for want of a display and pass on the display arm
  above. The fences are in that list: `test_issue_stamp`, `test_home_isolation`,
  `test_startup_quiz`, `test_registered_banner_1626`, `test_ase_simchoice_1395`,
  `test_fluid_capture_1817`, `test_ase_saved_results_1705`, `test_no_untitled_litter`.
- Red on the first cut, by a copy of its source folder: 2013 `G2 W6 W7 W8 W9`
  (`logs/p2-2013-cut1.log`), 2015 `C7 C8 C9 C10 C11` and the raise at W3 (`logs/p2-2015-cut1.log`).
- Last, after the last change (comments of two suites and the papers): display 3/3 (2013: 13
  checks, 2014: 9, 2015: 14; `logs/p2-close-disp.log`); `--nogui` `RESULT: 11/11 runs passed`
  (`logs/p2-close-nogui.log`): 2013 (2), 2014 (3), 2015 (11), `test_issue_stamp` (102),
  `test_registered_banner_1626` (10), `test_ase_simchoice_1395` (31), `test_home_isolation` (123),
  `test_suite_watchdog_1403` (40), `test_startup_quiz` (458), `test_ase_saved_results_1705` (79),
  `test_ase_core` (696); and before it (`logs/p2-last-nogui.log`, 7/7) `test_audit_classifier`
  (75), `test_ase_dialogs` (38), `test_ase_probe_deck_1724` (230) with four of those again.
- After the last change of `src/` (`ase::saved_delete` alone: the sentence for a folder that
  cannot be read is answered only for that cause and only when names were asked): display
  `RESULT: 4/4 runs passed` (`logs/p2-del-disp.log`): 2015 (14), `test_ase_saved_results_1705` (92),
  `test_ase_run_writes_and_deletes_1968` (30), 1984 (18); `--nogui` `RESULT: 7/7 runs passed`
  (`logs/p2-del-nogui.log`): 2015 (11), 1705 (79), 1968 (15), 1984 (2), `test_startup_quiz` (458),
  `test_issue_stamp` (102), `test_ase_core` (696).
- No suite timed out in this pass. The full regression was not run (the driver's).
- The copy of the first cut's source folder, `/home/analog/gbs15/R9/R/cut1/src` (18 MB), is kept
  for the closing read (the first cut exists nowhere else); it can be removed after.

The simulator (COMMON.md, point 53): my probe ran with the copy in `/home/analog/gbs15/R9/simbin`
first on PATH and a settings copy whose simulator list names that copy; it started no simulation.
The registered suites ran as they are.

## What is built

### 2013 — the run key refused while the session window is minimized

*Today, measured first* (the unrepaired tree's binary, `/home/analog/gopw/src/xschem`, on this
suite: `logs/2013-red-disp.log`): the session window minimized, the Command window under the sheet,
the key typed on the sheet, the run refused: row W1 read `{1 1 0 1 iconic 0}`: the sentence in the
Command window and noted for the bar, the Command window still under the sheet. As the card says.

*Cause.* `ase::ui::status_front`, called where a refusal's sentence goes up
(`ase::ui::door_refused`, `ase::ui::kept_refusal`), does nothing for a window that is not on the
screen, and nothing else came forward: the Command window was only raised by `ase::run_refuse`, the
refusal of the key while a run is under way.

*Now.* `ase::ui::refusal_ciw_front`, called right after `ase::ui::status_front` in both procs: when
the press is the run key's (`ase::ui::runfrom` is `sheet`, set by `ase::ui::run_for_window` for the
key and for Tools > `Netlist and Run (ASE-L)` of a schematic window) and the session window is
minimized (`wm state` is `iconic`), the Command window comes forward: by a plain raise that is
given a short wait (`ase::ui::ciw_raise_plain`) or, where that does not show, through
`ase::run_ciw_raise`, the proc the key already uses during a run, with the keyboard then given
back to the sheet (`ase::ui::kbd_back`). Not while a grab is held; the boxes `A campaign is
running` and `A simulation is running` (no grab) are raised again above it. Nothing with no
display, nothing with no Command window. The session window is never touched.

*In the user's form* (their start line on a scratch copy of the workarea in a throwaway HOME, a copy
of their settings, Tools > `Launch ASE-L`, the state loaded as the eighth round's rehearsal loads
it; probe `reh/sc/r13.tcl`, logs `reh/logs/r13_1366.txt`, `r13_1920.txt`, `r13tip_1366.txt`). The
run directory made read-only, ASE-L minimized, the key typed on the sheet:

| screen | Command window above the sheet | Command window on the screen | keyboard after | ASE-L |
|---|---|---|---|---|
| 1366x768, Tip of the day closed, ten presses (`r13b_1366.txt`) | yes, 10 of 10 | x 353..1012, y 245..537 | on the sheet, 10 of 10 | still minimized |
| 1920x1080, Tip of the day closed, ten presses (`r13b_1920.txt`) | yes, 10 of 10 | x 630..1289, y 401..693 | on the sheet, 10 of 10 | still minimized |
| 1366x768, Tip of the day left up (it holds no grab; the first cut, one press, `r13tip_1366.txt`) | yes, above the Tip too | the same | on the sheet | still minimized |

(The keyboard column of the first cut read "on the sheet" at 1366x768 and "on the Command window"
at 1920x1080 from one press each; the screen size did not decide it, the older raise's race did.
The Command window's place is from the first cut's runs `r13_1366.txt`, `r13_1920.txt`.)

The Command window's last line was the sentence, `ase: the run directory …/.xschem/simulations
cannot be written: make it writable, or set another in Setup > Run Directory…`, after every press.
The cure followed as written (the folder made writable; the window brought back): `Status: Error`
on red with that sentence over the bar, two text lines, the window at `1047x546+317+0` as before
the minimize.

### 2014 — the Simulation Log window's last line names the door

*Today, measured first* (`logs/2014-red-disp.log`): row D2, the look card's steps (Netlist and Run,
File > `Quit Xschem`, `Stop it and close`, Cancel at the sheet's question): the window's last line
was `=== stopped: this run was ended with Simulation > Stop ===`, the file's `=== stopped after T s
===`. As the card says. The same at the main window's close button (row D3).

*Cause.* `ase::ui::runquit_answer` stops each run through `ase::ui::do_stop`, the proc of Simulation
> `Stop`, and `ase::ui::run_finished` appended one fixed line for every stopped run.

*Now.* The door is carried with the mark that names a run as stopped: `ase::run_stop_mark <id>
<how>` (`stop`, `quit`, `close`; the door that named the run first is kept), read by
`ase::run_done` through `ase::run_stop_how` before `ase::run_stop_take` and put into `last_run` as
`stophow` (`ase::last_run_end`), from which `ase::ui::run_finished` picks the line
(`ase::ui::lbl_run_stopped_log <how>`). `ase::ui::runquit_answer` sets `ase::ui::stopby` to `quit`
(the door is `quit_xschem`) or `close` (any other door: the main window's close button) around its
call of `ase::ui::do_stop`, and names a run no session window answers for the same way.

The three lines, as the product prints them:

    === stopped: this run was ended with Simulation > Stop ===
    === stopped: this run was ended with Stop it and close, at File > Quit Xschem ===
    === stopped: this run was ended with Stop it and close, at the close button ===

The two new lines are shorter than the Simulation Log window is wide (its text is not wrapped, and
a longer line runs off the right edge with the door's name): rows D2 and D3 read the line in view
to its last character.

Every way a run ends (rows D1 to D5): Simulation > `Stop`; the box at Quit; the box at the close
button; the simulator's own end (no `stopped` line, the file ends `=== exit 0 after T s ===`); the
stand-in simulator killed from outside by its own process number (`Status: Error`, no `stopped` line,
the file ends `=== exit 1 after T s ===`). The window's line and the file's line agree in every one:
both `stopped`, or neither. The file's line is unchanged, so a log written before this change reads
as before and no reader of it was touched.

*In the user's form* (the eighth round's probe of the look card `run under way is asked about at
Quit and the close button`, run as written on this copy with real ngspice at 2 threads, 1366x768;
`reh/sc/c2.tcl`, `reh/logs/c2_1366.txt`, STEP 6): Netlist and Run, File > `Quit Xschem`, the box
whole on the screen, `Stop it and close`, `Ask Save`, `Cancel`: `Status: Stopped`; the Simulation
Log window's last line `=== stopped: this run was ended with Stop it and close, at File > Quit
Xschem ===`; the log file's `=== stopped after 3.61 s ===`.

### 2015 — the delete of a result that is already gone

*Today, measured first* (`logs/2015-red-nogui.log`, `2015-red-disp.log`): `second exists and is not
a saved result.` for a result whose folder was removed (rows C1 C3 C4 C6), and in the dialog `fourth
exists and is not a saved result.` (row W1). As the card says.

*Cause.* `ase::saved_delete` had one sentence for a name that is not in the listing
(`ase::ui::lbl_rsave_notsaved`), written for a folder that is there and is no saved result.

*Now.* For a name that is not listed, `ase::saved_unlisted_why` picks the sentence; `ase::saved_gone`
looks at the folder of the saved results: when the result's own folder is not there and the names
come from the dialog's list, the sentence is `ase::ui::lbl_rdel_gone`'s:

    fourth is already gone: it was removed somewhere else after this list was filled, and nothing was deleted now.

A folder (or a file) of that name that is there and is no saved result of the session keeps
`third exists and is not a saved result.` The row goes and nothing is selected, as before; `Delete`
once more: `Nothing selected.` The line is in view over the dialog's buttons, wrapped (row W1
measures the line and both buttons inside the dialog).

## The rows, and how each was seen red

All reds were seen by running the suite of THIS copy with the binary of the unrepaired tree
(`XSCHEM=/home/analog/gopw/src/xschem tests/headless/run_suites.sh …`, which reads that tree's Tcl).

| suite | red before | guards (green before and after) |
|---|---|---|
| `test_ase_run_key_minimized_ciw_2013` | G1 (no such proc), W1 W1b (Command window under the sheet), W5 (the same on the road of `ase::ui::kept_refusal`), W4b (it did not come forward) | W2 (session window in view: as before), W3 (not the key: as before), W4 (a grab: nothing comes over it) |
| `test_ase_log_last_line_names_the_door_2014` | C1 C2 C3 (no door), D2 D3 (the line named Simulation > Stop) | D1 (Simulation > Stop), D4 (own end), D5 (killed from outside), D3b (the in-view measure reads 0 on a line known to be too long) |
| `test_ase_delete_gone_result_2015` | C1 C3 C4 C6, W1 (the old sentence) | C2 C5 W2 (a folder or file that is there keeps the old sentence) |

Registered in `hcases` and in `dcases` of `tests/run_regression.tcl`, before
`test_no_untitled_litter`. No row counts what the Command window was told (W1 of 2013 reads the
Command window's text), so no `--logdir` run was needed.

## What was run, both arms (`env -u DISPLAY AUDIT_DISPLAY=private`, `nice -n 15 ionice -c 3`, through `tests/headless/run_suites.sh`)

`src/` has not changed since the first of these runs; later passes changed the suites and the papers.

Display arm, the family (`logs/family-disp.log`), `RESULT: 11/11 runs passed`: 2013, 2014 (8 checks then),
2015 (8), `test_ase_run_says_no_netlist_1984` (18), `test_ase_run_asks_at_close_1979` (10),
`test_ase_stopped_run_and_exit_1964` (20), `test_ase_run_writes_and_deletes_1968` (30),
`test_ase_saved_results_1705` (92), `test_ase_run_key_1764` (18), `test_ase_status_bar_says_it_1948`
(48), `test_notice_in_log_and_status_field_1970` (11). Display arm, with the last suites
(`logs/last-disp.log`), `RESULT: 8/8 runs passed`: 2013 (8 checks), 2014 (8), 2015 (8), 1984 (18),
1979 (10), 1964 (20), `test_ase_number_readers_1941` (59), `test_ase_recreate_own_window_1933` (10).

`--nogui` arm, the family (`logs/family-nogui.log`), `RESULT: 16/16 runs passed`: 2013 (1), 2014 (3),
2015 (6), 1984 (2), 1979 (4), 1964 (15), 1968 (15), 1705 (79), 1764 (4), 1948 (8), 1970 (3),
`test_startup_quiz` (458), `test_home_isolation` (123), `test_registered_banner_1626` (10),
`test_ase_simchoice_1395` (31), `test_ase_core` (696). `--nogui`, the fences after the papers
(`logs/last-nogui.log`), `RESULT: 11/11 runs passed`: 2013 (1), 2014 (3), 2015 (6), `test_issue_stamp`
(102), `test_home_isolation` (123), `test_startup_quiz` (458), `test_ase_saved_results_1705` (79),
`test_registered_banner_1626` (10), `test_ase_simchoice_1395` (31), 1941 (37), 1933 (2).

The suites that read other suites' texts and the bodies of the procs I changed, after the last
change of a suite: `--nogui` (`logs/close-nogui.log`), `RESULT: 6/6 runs passed`: `test_issue_stamp`
(102), 2013 (1), `test_suite_watchdog_1403` (40), `test_ase_probe_deck_1724` (230),
`test_audit_classifier` (75), `test_ase_dialogs` (38). Display (`logs/close-disp.log`), `RESULT: 5/5
runs passed`: 2013 (8), `test_suite_watchdog_1403` (40), `test_ase_dialogs` (408), `test_ase_core`
(696), `test_ase_window` (392).

The campaign's and the status bar's neighbours (`logs/camp-disp.log`, `logs/camp-nogui.log`),
`RESULT: 7/7 runs passed` on each arm (display / `--nogui` checks):
`test_ase_campaign_stop_and_front_1946` (38 / 18), `test_ase_campaign_stop_entries_1965` (30 / 9),
`test_ase_campaign_while_running_1939` (22 / 13), `test_ase_campaign_says_why_1947` (17 / 7),
`test_ase_campaign_form_follows_1940` (44 / 0, all its rows need a display),
`test_ase_op_cards_on_edited_bench_1938` (28 / 26), `test_ase_campaign_form_and_close_1966` (25 / 2).

After the two new log lines were given their last words (`src/ase_window.tcl` and the quiz bank
changed then): the 2014 suite on the display arm (9 checks, `logs/2014-disp.log`), at 1366x768
(9, `logs/2014-1366.log`), `--nogui` (3), `--logdir` (9); with the unrepaired binary still red in C1
C2 C3 D2 D3 (`logs/2014-red-disp.log`); `test_ase_stopped_run_and_exit_1964` (20) and
`test_ase_run_asks_at_close_1979` (10) on the display arm (`logs/final-disp.log`).

The fences, last (`logs/fence-disp.log`, `RESULT: 4/4 runs passed`: 2013 (8), 2014 (9), 2015 (8),
1984 (18); `logs/fence-nogui.log`, `RESULT: 12/12 runs passed`: 2013 (1), 2014 (3), 2015 (6),
`test_issue_stamp` (102), `test_home_isolation` (123), `test_startup_quiz` (458),
`test_ase_saved_results_1705` (79), `test_registered_banner_1626` (10), `test_ase_simchoice_1395`
(31), 1964 (15), 1979 (4), 1984 (2)). After one sentence of a quiz question was made exact
(`logs/fence2-nogui.log`, `RESULT: 3/3 runs passed`): `test_startup_quiz` (458), `test_issue_stamp`
(102), `test_registered_banner_1626` (10).

My three suites also: on a 1366x768 screen under openbox (`logs/mine-1366.log`, 3/3 runs passed);
with the action log on, `run_suites.sh --logdir` (`logs/mine-logdir.log`, 3/3); each by
`gated_xschem.sh` from an empty startup folder (`logs/cwd-*.log`: green, nothing left there).
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

No suite timed out except one run of my own 2014 suite in its first cut (row D3 met the editor's
modal question at the close button with an edited sheet: the suite's defect; the row now closes a
clean sheet). The full regression was not run (the driver's).

## The simulator my runs started (COMMON.md, point 53, which came at 12:50, after these runs)

- **The linked binary was started by six suite runs of mine.** In my shell `ngspice` is
  `~/.local/bin/ngspice`, which leads into `/home/analog/dev/ngspice-ver_54`, and four registered
  suites of the family run the `ngspice` they find on PATH (they print a `SKIPPED` line when there
  is none, and printed none): `test_ase_core` twice (`logs/family-nogui.log`, `logs/close-disp.log`),
  `test_ase_window` once (`logs/close-disp.log`), `test_ase_number_readers_1941` twice
  (`logs/last-disp.log`, `logs/last-nogui.log`), `test_ase_probe_deck_1724` once
  (`logs/close-nogui.log`). How many simulations each started inside was not counted. I ran them
  through `run_suites.sh` with no path in front; none of these four was run after the rule came.
- **My rehearsals of the user's form did not use it**: `reh/start.sh` put
  `/home/analog/gbs15/R6/reh/a/bin` first on PATH, whose `ngspice` is a link to the copy
  `/home/analog/opx_spike/bin/ngspice_v54` (the probe's own line: `ngspice=/home/analog/gbs15/R6/reh/a/bin/ngspice`;
  the run's log: `command : ngspice -b …`). Two runs of `sc/c2.tcl` started simulations; the three
  runs of `sc/r13.tcl` started none (the run was refused). That copy is not the same bytes as the
  one in `/home/analog/gbs15/R9/simbin`.
- **My three suites** start stand-ins only (`stopsim`, a simulator that is not there) or nothing.
- `reh/start.sh` now has `PATH=/home/analog/gbs15/R9/simbin:$PATH`; checked in a shell with that
  line: `command -v ngspice` and `readlink -f` both answer `/home/analog/gbs15/R9/simbin/ngspice`.

## Files changed (`git status --short`)

     M src/ase.tcl
     M src/ase_window.tcl
     M src/startup_quiz_bank.tcl
     M tests/run_regression.tcl
    ?? doc/claude/issues/2013-ase-l-the-run-key-refused-while-the-session-window-is-minimized-brings-the-command-window-forward.md
    ?? doc/claude/issues/2014-ase-l-the-simulation-log-windows-last-line-names-the-door-that-ended-the-run.md
    ?? doc/claude/issues/2015-ase-l-delete-of-a-saved-result-that-is-already-gone-says-so.md
    ?? doc/claude/left_1915_batch/receipts/R9-R-fix.md
    ?? tests/headless/test_ase_delete_gone_result_2015.tcl
    ?? tests/headless/test_ase_log_last_line_names_the_door_2014.tcl
    ?? tests/headless/test_ase_run_key_minimized_ciw_2013.tcl

(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy when I got it.)

Quiz questions (`src/startup_quiz_bank.tcl`, before `run-stopped-reads-stopped`):
`run-key-refused-minimized-ciw` (a new topic, `Run key on the sheet`),
`stopped-log-names-the-door` (topic `Stopping a run`, which held two; a false statement since
the join, see the last section),
`delete-result-already-gone` (topic `ASE-L saved results`, which held two). The question
`run-stopped-reads-stopped` of issue 1964 is still right (its proof asks the line with no door).

## The states beside the item, and what each did

- Session window in view, under the sheet (W2): as before, it comes over the sheet; the Command
  window stays under it; the keyboard stays on the sheet.
- Session window minimized, Netlist and Run asked of the session itself, not the key (W3): as
  before, nothing comes forward.
- A box with a grab up (W4): nothing comes forward. The box `A simulation is running` up (W4b, a
  stand-in window of that name): the Command window comes forward, the box stays above it.
- The Tip of the day left up (user's form, 1366x768): the Command window comes above it; see F2.
- No display: G1, and the three suites' core rows; nothing is raised.
- A run stopped by Simulation > Stop and then named again by a box (C2): the first door is kept.
- A stopped mark on a run that ended with exit 0 (C3): not a stopped run, no door.
- Two results asked, one gone (C4); a like-named folder of another result (C3 of 2015); a file of
  that name (C5); the whole folder of the saved results removed (C6).
- A refusal the run's check kept (`ase::ui::kept_refusal`, W5): the same as the other road.
- From an empty startup folder, each suite by `gated_xschem.sh` (`logs/cwd-*.log`): green, and
  nothing is left in that folder (the 2014 suite edits the bench of its scratch folder, and stops
  itself if the sheet in the window is another).
- NOT driven: a campaign under way with the session window minimized. By reading: while the
  campaign holds the editor, the key takes the busy arm of `ase::ui::run_for_window`, which already
  brought the Command window forward before this change and does not reach the new helper
  (`runfrom` is `window` there); issue 1946's rule then raises the Campaign form again, as before.
- NOT driven: a second ASE-L session window on the same bench (for 2013 the key goes to the session
  used last, and only that window's state is asked; for 2014 the run's own window gets the line,
  through `ase::last_run_end`, as issue 1964 built it); two simulations stopped by one box; a
  campaign under way (the campaign's box and its points are item K's); `Re-run Point`; a read-only
  sheet; the autosave off. None of them is on a path this change reads differently, by reading.

## Gaps I know of

- 2015 was not driven at the user's start line: its dialog is measured by the suite (row W1: the
  line and both buttons inside the dialog) at 1920x1080 and at 1366x768 (`logs/mine-1366.log`).
- 2014 at the user's start line: at 1366x768 only, and only the box of File > `Quit Xschem`; the
  close button's box is the suite's row D3.
- 2013 with two session windows on the bench, 2014 with a second ASE-L window or two simulations
  in one box: by reading only.
- The Tip of the day's buttons under the Command window (decision 3): the overlap was computed
  from the two windows' places, the buttons were not read.
- The keyboard's way back after a second map (`ase::ui::kbd_back`) is measured under openbox only
  (rows W8 and W9, the second with the plain raise stood in for as ignored). The user's own X
  server, which by the table over `ase::run_ciw_raise` ignores a plain raise, was not measured:
  nothing may be started there. A look for the user (issue 2013, Open 3).
- The refusal of the key during a run keeps the older raise and its race (the ruling: a card).
- The lists of the Select, Save and Delete dialogs on a folder that cannot be read still raise in
  the listing (`ase::saved_list`); only the delete itself answers a sentence (issue 2015, Open 1).

## Decisions that are the user's

1. **2013, only the run key.** The Command window comes forward only for the key (and the schematic
   window's menu entry for it). Another entry refused while the session window is minimized (from
   a script, from a form of the session still on the screen) is as before. The alternative: every
   refusal's sentence that goes up over a minimized window brings the Command window forward.
2. **2013, the keyboard on the user's own screen.** The keyboard now stays on the sheet (the
   repair pass). The table in the comment over `ase::run_ciw_raise` records, from an earlier
   session, that the user's X server ignores a plain raise: there the Command window is mapped a
   second time and the keyboard is given back afterwards, which is measured under openbox only.
   It needs a look on the user's screen (issue 2013, Open 3). Also theirs: a Command window they
   minimized or closed opens again at such a refusal (the reader's F2, as built; Open 2 there).
3. **2013, the Tip of the day.** Left up, it is covered by the Command window where the two overlap
   (its lower 135 pixels stay in view at 1366x768; where its buttons are was not read). The
   alternative: the Tip is put back above, and then covers the sentence.
4. **2014, the words of the third line**: `…, at the close button ===` (the main window's; a longer
   name does not fit the log window's width). The alternative: the line wrapped, as the notices in
   that window are, with the longer name.
5. **2014, the log file's last line** is left as it was (`=== stopped after T s ===`, no door). The
   alternative names the door there too; the saved results, the failure sentence and the campaign
   table read that line.
6. **2015, the words**: `<name> is already gone: it was removed somewhere else after this list was
   filled, and nothing was deleted now.`

## Findings

### F1 (low) — 2015: a name typed in a script that never was a saved result got the dialog's sentence

Cured in the repair pass: a script is answered `No saved result is named <name>: nothing was
deleted.` (row C10).

### F2 (low) — 2013: the Command window comes above a Tip of the day that is still up

See decision 3. Probe: `reh/logs/r13tip_1366.txt`, the line `STEP 3: after the key`.

### F3 (low, beside the item, not cured) — `ase: the editor is busy … Press the key again.` shows nothing on the screen

The run key pressed while the editor is in the middle of something (`ase::ui::run_for_window`, the
semaphore arm) says its sentence in the Command window alone and brings nothing forward, whether
the session window is minimized or not. Older than this round. To see it: `xschem set semaphore 1`
then `ase::ui::run_for_window [xschem get current_win_path]` with the Command window under the
sheet. In issue 2013, Open 3.

## What the driver must decide

- A look on the user's own screen for 2013 (the keyboard after a refused run key with the session
  window minimized; issue 2013, Open 3), and the confirm cards the rulings name (a Command window
  the user closed opens again; 2013 narrowed to the run key; 2014's short wording).
- The join: `ase::ui::refusal_ciw_front` runs in `ase::ui::door_refused` just before item K's raise
  of Campaign Results; after the join, a press of `Re-run Point` that runs no point with the
  session window minimized, the keyboard read after it. The new helper only acts for the run key
  (`runfrom` is `sheet`), so by reading it does nothing there.
- `ase::saved_delete` has one more optional argument (`listed`); `ase::ui::rdel_go` passes it. A
  caller of another item that deletes saved results for a dialog should pass it too.
- The six suite runs of the first pass that started the linked `ngspice`: need no rerun (the
  coordinator's word).
- Neighbours: `ase::ui::runquit_answer` and `ase::ui::do_stop` are also near item C's road (the box
  for a run from the editor's Simulate button) and item K's (the campaign's box); my change in
  each is three lines and one line. `ase::ui::door_refused` and `ase::ui::kept_refusal`: one line each.

## The join with items C and K

Made on 8 December 2026 in the copy `/home/analog/g9jrc` (eleven items merged), Before
`/home/analog/gopw`. Probes, fixtures and outputs: `/home/analog/gbs15/R9/J_RC/` (`p1.tcl` the
doors, `p2.tcl` the agreement for a run with no session window, `p3j.tcl` the two raises,
`p4j.tcl` a campaign's Stop; `out/`). Every display run on a private Xvfb under Openbox (read off
`_NET_WM_NAME` by the probe). All runs of the probes started shell stand-ins; none started the
linked `ngspice` (0).

### What is built

**One defect of the join, repaired.** Since item C the main window's close button, when it ends
xschem, takes Quit's road: `session_close_ask` calls `quit_xschem`, and the box for a run started
while one of its questions was up (issue 1998's second look) was handed the script `quit_xschem`.
`ase::ui::runquit_answer` reads the door off that script, so after a press of the CLOSE BUTTON the
Simulation Log window closed with

> === stopped: this run was ended with Stop it and close, at File > Quit Xschem ===

(`out/p1-merged.txt`, S1 and S3). Now the road carries the door that was pressed:

- `quit_xschem` (`src/xschem.tcl`): one more optional argument `door` ({} at File > Quit Xschem,
  `close` from the close button); the script it hands to `campaign_close_ask` and `run_close_ask`
  at its four looks is `quit_xschem`, or `quit_xschem {} close`, so the name also survives the
  box pressing the door again. +4 lines, 4 changed.
- `session_close_ask` (`src/xschem.tcl`): calls `quit_xschem {} close`. 1 changed.
- `ase::ui::lbl_runquit_text` (`src/ase_window.tcl`): the box keeps Quit's sentences for that
  script too (it compared the script with `quit_xschem` exactly). 1 changed. Item C's words at the
  second look are therefore as they were (issue 1997, point 1 and Open 3).
- `ase::ui::runquit_answer`: no line of code changed (every door but File > Quit's own script is
  the close button's); its comment says so.
- `src/startup_quiz_bank.tcl`: two proofs read the body of `quit_xschem` for the text
  `campaign_close_ask quit_xschem` and `run_close_ask quit_xschem`; they now read
  `campaign_close_ask $again` and `run_close_ask $again`. No question added.
- `src/startup_quiz_bank.tcl`, the question `stopped-log-names-the-door` of this item: from a
  true statement (`kind shipped`, `ok true`) to a false one (`kind myth`, `ok false`: "…closes
  its Simulation Log window with a line that says it was ended with Simulation > Stop."), the
  explanation and the proof as they were. Why: see "The merged check" below.
- Issue 2014: two rows in its table, one paragraph, one Limit.

**Task 1, every door on the merged copy, after the repair** (`out/p1-after.txt`, 1920x1080; the
window's last line and the log file's, word for word; status):

| door | Simulation Log window's last line | log file's last line | status |
|---|---|---|---|
| Simulation > `Stop` | `=== stopped: this run was ended with Simulation > Stop ===` | `=== stopped after T s ===` | Stopped |
| File > `Quit Xschem`, `Stop it and close` | `=== stopped: this run was ended with Stop it and close, at File > Quit Xschem ===` | `=== stopped after T s ===` | Stopped |
| the close button of the last window, `Stop it and close` | `=== stopped: this run was ended with Stop it and close, at the close button ===` | `=== stopped after T s ===` | Stopped |
| the close button; a run started under the form `Save State`; the box of the second look, `Stop it and close` | `…, at the close button ===` (before the repair: `…, at File > Quit Xschem ===`) | `=== stopped after T s ===` | Stopped |
| File > `Quit Xschem`; the same steps | `…, at File > Quit Xschem ===` | `=== stopped after T s ===` | Stopped |
| the close button with a run under way, `Stop it and close`; then a run started under the form, `Stop it and close` at the second look | `…, at the close button ===` (before: `…, at File > Quit Xschem ===`) | `=== stopped after T s ===` | Stopped |
| File > `Quit Xschem`; the same steps | `…, at File > Quit Xschem ===` | `=== stopped after T s ===` | Stopped |
| the close button with a second tab behind (the tab closes, no box, the run goes on), own end | no `stopped` line (the stand-in's last word) | `=== exit 0 after T s ===` | Ready |
| a tab's close (no box, the run goes on), own end | no `stopped` line | `=== exit 0 after T s ===` | Ready |
| own end, green | no `stopped` line | `=== exit 0 after T s ===` | Ready |
| own end, red (the stand-in exits 3) | no `stopped` line | `=== exit 3 after T s ===` | Error |
| the session window's own close during a run, then File > `Quit Xschem`, `Stop it and close` | no window (the run went on, listed as a run no session window answers for) | `=== stopped after T s ===` | |
| a run of the Simulate button; File > `Quit Xschem` or the close button, `Stop it and close` | the session's log window unchanged; no file written but the stand-in's own | the session's log file unchanged | |
| a campaign's point under way (`Re-run Point`, or `Run Campaign`), `Stop` in the Campaign form or Simulation > `Stop` (`out/p4j-merged.log`) | no Simulation Log window in that fixture | the point's log: `=== stopped after T s ===` | Ready (Before too, `out/p4j-before.log`) |

Every line is true. The box at the second look reads `Quit again when it has ended; xschem does
not end by itself.` at both doors, as item C left it.

**Task 2, the agreement.** On the merged copy: the reader's `v2b_block.tcl` (W7: the first run
stopped by `Stop it and close`, the run started under the form asked about in a second box,
`Let it finish` ends the Quit with nothing closed, `exits=0`; W7b: the box comes for the run
started under the form; `out/v2b-merged.log`). The twin with ASE-L runs is rows S3 and S4 of
`p1.tcl` and row D8 of the suite. A run that no session window answers for (`p2.tcl`,
`out/p2-merged.txt`): with the agreement given and its id among `runquit(stopped)` the door goes
on with no box; not among them, the box comes; `Stop it and close` there puts its id in
`runquit(stopped)`, the run ends and its log file closes `=== stopped after T s ===`. Rows R10
and K1 are green in `test_quit_asks_again_1998` on the merged copy (below).

**Task 3, the two raises** (`p3j.tcl`; 5 presses of each case with the session window minimized
and 5 with it in view, at 1920x1080 and at 1366x768, on the merged copy and on Before;
`out/p3j-summary.txt`). Identical in all 5 of 5 at both sizes:

| press, the session window minimized | merged copy | Before |
|---|---|---|
| the run key refused from the sheet (the run directory cannot be written) | item R's raise fires: the Command window on top, the keyboard on the sheet, the session window still minimized; the key once more, nothing clicked, is answered | nothing comes forward (the sheet on top) |
| `Re-run Point`, the point's folder cannot be written | R's helper is called and does nothing (not the run key); item K's raise fires: Campaign Results on top, above the form; the keyboard on Campaign Results' `Re-run Point` button, where it was; K's line over the table in view | the Campaign form on top, over the line |
| `Re-run Point`, the campaign's checks refuse (no analysis) | the same | the same as above |
| `Re-run Point` from inside a block, the bench's autosave file read-only | the same (two refusals, R fires for neither) | the same as above |
| `Re-run Point` from inside a block, the netlist cannot be written (the fourth end) | R does nothing; K's raise has nothing to do (the form was not above); Campaign Results on top, the line in view, the keyboard on its button | Campaign Results on top |
| `Run Campaign` refused by its checks (no analysis) | no refusal entry is taken (the form's note says it); the form on top, the keyboard on its `Run Campaign` button | the same |
| `Run Campaign`, the run directory cannot be written | R's helper is called and does nothing; the form on top, the keyboard on its button | the same |

With the session window in view nothing of R fires in any case (the helper is called, answers 0);
the refused run key brings the session window over the sheet, as before.

### The rows

In `tests/headless/test_ase_log_last_line_names_the_door_2014.tcl` (the fixture is there):

- **C4** (both arms): the box's sentences are Quit's for `quit_xschem` and for
  `quit_xschem {} close`, and the button's own for the close button's script.
- **D6**: the close button with an unsaved session and the bench edited; No, Yes at `Save State?`,
  Netlist and Run under the form, OK; the box of the second look, `Stop it and close`, Cancel:
  the line names the close button, once, in view to its last character.
- **D7** (a guard): the same at File > Quit Xschem names File > Quit Xschem.
- **D8**: a run under way at the close button, `Stop it and close`; then the same steps: the run
  started under the form is asked about, and its line names the close button.

Red before: the suite with the new rows on the unrepaired Tcl, display arm:
`RESULT: 3 FAILED (10 passed)`, red C4 D6 D8 (`out/red-2014-disp.log`; the unrepaired
`xschem.tcl`, `ase_window.tcl` and suite are in `before_src/`). After: 13 checks on the display
arm, 4 without a display (D1 to D8 print one `skip:` line there).

### The merged check

`sh /home/analog/gbs15/R9/merged_suites.sh` over the twenty suites of the brief, both arms,
serial, in the copy. First run (`merged.txt`, with the repair of the door, before the quiz
change): 38 of 40 PASS; not PASS: `test_startup_quiz` on both arms, one row:

> FAIL: A11 'always answer True' is not a winning strategy: at least a third of true/false is false (58 of 175)

That red is the merge's, not the door's: the bank stood at 58 of 174 with ten items merged
(exactly a third), and this item's one true/false question, a true statement, was the 175th. Not
red on Before nor on the copies of items R, C and K (the suite of this copy with each tree's
binary: `out/quiz-nogui-<tree>.log`; the one row red there, A15, is a proof of this copy's suite
read against another tree's sources). The cure taken is the smallest inside this item: its own
question became a false statement (59 of 175). After it `test_startup_quiz` is green on both
arms (487 and 572 checks), and the whole check was run once more on the last state
(`merged2.txt`): 40 of 40 PASS, no line that is not PASS.

Beside the brief's list, on both arms, after the repair (`neighbours.txt`):
`test_ase_campaign_form_and_close_1966`, `test_ase_run_asks_at_close_1979`,
`test_ase_campaign_stop_and_front_1946`, `test_registered_banner_1626`,
`test_ase_simchoice_1395`: 10 of 10 PASS. `tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`.

### Gaps I know of

- The box's sentences at the second look after the close button are still Quit's (issue 1997,
  Open 3, the user's): the log line now says `at the close button` under a box that said `Quit
  again when it has ended`.
- A campaign's `Stop` was driven with no Simulation Log window open; whether a log window that
  is open takes a line for a campaign's point was not read (issue 2014's Limits: not this issue's).
- Task 3 on the fixture of item K's reader, not on the user's start line; the user's own X server
  is the look issue 2013 names. The run key refused while a Campaign Results window is up and the
  session window minimized IS case (a) of the table (R fires, K is not called).
- The agreement at the bound (a stopped run that has not ended after 8 seconds) was driven by
  state (`p2.tcl`), not by a simulator that refuses to end.

### Findings

None left open. One LOW note, older and item K's reader's (N1): `Run Campaign` refused for a
run directory that cannot be written says its sentence in the form's note; nothing of R or K
moves a window there.

### What the driver must decide

- The quiz question `stopped-log-names-the-door` is now a false statement, to bring row A11 of
  `test_startup_quiz` back to green after the merge of eleven items. If another question should
  be the false one, put this one back (`before_src/startup_quiz_bank.before_flip.tcl` in the
  join's folder) and turn that one; the bank needs 59 false statements of its 175.
- For the user's page, with issue 1997's Open 3: the box at the second look keeps Quit's
  sentences while the log line names the close button.
