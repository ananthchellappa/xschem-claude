# Eleventh round, item G, part 2: issues 2122 to 2125 (receipt)

10 December 2026. Copy `/home/analog/g11g` (a linked worktree), on top of part 1's commit
`71aa3e7c1`; nothing committed. Probes, logs and the rehearsal of this part:
`/home/analog/gbs15/R11/G/p2/` (`run1.sh`, `rs.sh`, `timed.sh`, `fam.sh`, `probe.sh`,
`chain.sh` to `chain5.sh`, `logs/`, `sc/g8.tcl`, `sc/replay_fresh.tcl`,
`sc/two_benches.tcl`, `p1_src/`).
Part 1's receipt is `R11-G-fix.md` beside this file; this one is part 2's alone.

**Procs and C functions changed or added** (full names):

| where | name | what |
|---|---|---|
| `src/ase_window.tcl` | `ase::ui::raise_window_entry` | CHANGED: a third mode, `stay` (job 1 alone for a toplevel that is on the screen) |
| `src/ase_window.tcl` | `ase::ui::route_design` | CHANGED: an optional second argument `how` (default `ifhidden`), handed to `ase::ui::design_window` |
| `src/ase_window.tcl` | `ase::ui::do_run` | CHANGED: `ase::ui::route_design $key stay`; a last statement `return 1` |
| `src/ase_window.tcl` | `ase::ui::camp_run` | CHANGED: `ase::ui::route_design $key stay` |
| `src/ase_window.tcl` | `ase::ui::campres_rerun` | CHANGED: `ase::ui::route_design $key stay` |
| `src/ase_window.tcl` | `ase::ui::run_for_current` | CHANGED: the press writes no log line itself and notes its line; a key held down on a busy editor is answered once |
| `src/ase_window.tcl` | `ase::ui::run_for_window` | CHANGED: four calls of `ase::ui::run_key_logged` (one at each way out) |
| `src/ase_window.tcl` | `ase::ui::run_key_logged` | NEW: writes the press's line, live or as a comment |
| `src/ase_window.tcl` | variables `ase::ui::runlines`, `ase::ui::keybusy_at` | NEW |
| `src/ciw.tcl` | `notify_window_active` | CHANGED: a Waveforms window is named by its title |
| `src/wave_viewer.tcl` | `wviewer::open` | CHANGED: four lines around the ONE statement that makes the window (`::wviewer::making` set before it and unset after it); item P's file, the hunk is in `## Join` |
| `src/callback.c` | `key_chord_answers_busy()` | NEW (static) |
| `src/callback.c` | `handle_key_press()` | CHANGED: one condition (an idle-only chord whose action answers on a busy editor is dispatched) |
| `src/scheduler.c` | `xschem_cmds_g()` (the `get` arm) | NEW key: `xschem get actionlog_suppress` |
| `src/ase_window.tcl` | variable `ase::ui::simstarted` | made in repair pass 1 and TAKEN OUT in the last pass: the flag is `ase_run_started`, a variable of the one call of `ase::ui::run_for_window` |
| `src/ase_window.tcl` | `ase::ui::route_design`, `ase::ui::do_run`, `ase::ui::run_for_window`, `ase::ui::run_key_logged` | CHANGED again in repair pass 1: see `## Repair pass 1` (`ase::ui::camp_run` and `ase::ui::campres_rerun` are as before the pass) |
| `src/callback.c` | `key_chord_answers_busy(int code, int mods, int ctx)` | CHANGED in repair pass 1: a third parameter, the pointer's context (ruling R2) |
| `src/ase_window.tcl` | `ase::ui::sheets_in_more_than_one_window` | NEW in the last pass (ruling L1): 1 when the schematic windows that are not a Waveforms window stand in more than one toplevel |
| `src/ase_window.tcl` | `ase::ui::route_design` | CHANGED in the last pass: the mode `stay` is taken as `ifhidden` when that proc answers 1 (the setting is no longer read) |
| `src/ase_window.tcl` | `ase::ui::do_run`, `ase::ui::run_for_window` | CHANGED in the last pass (ruling L3): the started flag is set in the caller's frame, see `## Last pass` |
| `src/callback.c` | `key_chord_carries_run(int code, int mods)` | NEW in the last pass (static; ruling L2) |
| `src/callback.c` | `handle_key_press()` | CHANGED in the last pass: the same ONE condition, one line more in front of the context's call |

**Not changed**: `ase::ui::design_window` (it already hands its mode on),
`ase::ui::kbd_back`, `ase::ui::kbd_went_there`, `ase::ui::kbd_click_seams`,
`ase::ui::temp_take`, `ase::ui::run_started`, `ase::ui::auto_plot`,
`ase::ui::auto_plot_idle`, `ase::ui::camp_busy`, `ase::ui::ciw_front`, `ase::run_refuse`,
every other proc of `src/wave_viewer.tcl`, `dispatch_input_action()`, the key table's rows.
**Of part 1's procs** only `ase::ui::do_run` is touched (two lines, named in `## Join`);
part 1's own line in it (`ase::ui::temp_take`) is as it was.
**C was changed** (two files), so the copy was built again, serially, behind the guard.
**Numbers**: 2122, 2123, 2124 and 2125 are used. **Quiz**: four questions (below).

## What is built

### Issue 2122 (card `keep`): a run started in the ASE-L window leaves the windows as they are

**Today, measured first** (the suite's fixture on a private display, 1920x1080, openbox;
the code before the round, `/home/analog/g11o`, binary and Tcl; and part 1's commit): with
the Waveforms window the editor's current one and the pointer and the keyboard in the
ASE-L window, Simulation > `Netlist and Run`: the schematic window is above the ASE-L
window and the keyboard is on `.`, the schematic window's frame
(`logs/b-…2122-p1.log`: `ASE-L above the schematic window 0; keyboard in {.}`). The same
after `Run Campaign` (the keyboard pressed in the Campaign form) and after `Re-run Point`
(pressed in the Campaign Results window). The card's "Today" holds.

**The cause**, by proc: `ase::ui::route_design` (the step into the design of every door
that netlists) calls `ase::ui::design_window $key ifhidden` when the design is not on the
current window's stack; `ase::ui::raise_window_entry` then makes the design's window the
editor's current one (job 1), and for a window on the screen also runs `raise`,
`xschem activate_window` and `focus` on its toplevel (job 2 in its cheap form). The switch
of the current window itself (`xschem new_schematic switch`) moves no window and no
keyboard (read in `switch_window()`, `src/xinit.c`).

**The change**: a mode `stay` of `ase::ui::raise_window_entry`: job 1 always; for a toplevel
that is on the screen nothing more; for one that is not, what `ifhidden` does (it is put
back). `ase::ui::route_design` takes the mode as an optional argument and the three doors
that start a run pass `stay`. Six lines of code.

**Measured after** (the same fixture, `logs/n-…2122-disp.log`): the ASE-L window is above
the schematic window, the keyboard is in the ASE-L window (the Campaign form, the Campaign
Results window), the next key lands there, the schematic window is the editor's current
one and the deck was made; at the end of the run the same, `Status: Ready`.

**What part 1 handed over, measured**:
- *The key lost after `Run Campaign`, and after a run started from the session window*
  (part 1's finding F2, the closing reader's points 10 and 11): CURED by this road. Rows
  S2122-1, S2122-3 and S2122-4 hold where the keyboard is and where the next key lands.
- *Text typed into the `Temp` entry DURING a run* (card Delegated G6 of part 1): NOT cured,
  and not built. Measured (`MEASURE G6` in the suite's log): with the keyboard in the
  entry, a run started in the session window, `5` typed after the 27 during the run and no
  Return: after the end the session's temperature is 275. The plot of the run's end holds
  the keyboard for a moment and the entry's `<FocusOut>` takes the text; this road does
  not pass the plot. One thing changed around it: before, such a run's START took the
  keyboard out of the entry (to the schematic window's frame); now it stays in the entry
  through the run, so the case is reached without a second click. Card Delegated G6
  stands, with that sentence added (issue 2122, Limits).
- *`Run Campaign` and `Re-run Point` with a figure typed into `Temp` and not confirmed*:
  rows S2122-T1 and S2122-T2 (the decks of the points read the typed figure). Red on the
  code before the round; green on part 1's commit (its line) and now.
- *Two benches whose runs end together*: not driven (see Gaps).

### Issue 2123 (card `name-it`): the Command window names the Waveforms window as its title does

**Today**: `window 5 activated: untitled.sch` when the Waveforms window becomes the active
one (the fixture: the window given the keyboard; `logs/r-…2123-old.log`, row V1 red on the
code before the round and on part 1's commit). **The cause**: `notify_window_active`
(`src/ciw.tcl`) fills the name of an editor window in from its sheet, and the Waveforms
window's sheet has no name. **The change**: in that one proc, before the sheet is asked:
when the editor's current canvas is a viewer's (`wviewer::token_for_canvas`), the name is
`wviewer::title_for` of its session. Every door that says the line passes this proc (the
editor's `switch_window`, the C tab switch). **One door needed the viewer's file**: the
window's FIRST line is said while `wviewer::open` is making the window, before the window
is in the viewer's record (seen in the rehearsal in the user's form: after Session > `Load
State` the line still read `window 5 activated: untitled.sch`; row V0 was added and seen
red). `wviewer::open` now names its session and the window it was asked from in
`::wviewer::making` for the length of the statement `xschem load_new_window -window {}`,
and `notify_window_active` asks there when the record has no answer and the canvas is not
the one the viewer was asked from. **After**: `window 5 activated: Waveforms bench
(ngspice_state1)`, at the making too.

### Issue 2124 (card `say`): the run key says the sentence of the state it is pressed in

**Today** (the code before the round, and part 1's commit with the binary of before): the
key pressed on a busy editor adds no line (row B1: 0 lines), under a campaign and under
`Re-run Point` none (rows D2, D3: the menu entry says its sentence, the key nothing).
**The cause**: the key's row of the key table is idle-only, and `handle_key_press()`
passes an idle-only chord over while `xctx->semaphore >= 2`; a campaign and a point being
run again keep the editor busy. **The change**: `key_chord_answers_busy()` names the one
action, `ase.netlist_and_run`, whose chord is dispatched on a busy editor too. Its command,
`ase::ui::run_for_current`, starts nothing in the key press: the work is done at idle by
`ase::ui::run_for_window`, which already says each state's sentence for the menu entry
and brings the Command window forward by `ase::ui::ciw_front` (issue 2068). A key held
down: `ase::ui::run_for_current` reads the editor's busy count inside the key press (2 or
more on a busy editor) and drops a press that comes less than 1000 ms after the last one
on a busy editor. **After**: one sentence per state, the menu entry's own (quoted in the
issue file as the product printed them), the Command window above the schematic window,
the keyboard on the sheet.

### Issue 2125 (card `comment`): the key's line in the session log is live only when the press starts the run

**Today** (`logs/r-…2125-oldlogdir.log`): the second press of the key during a run writes
the live line `ase::ui::run_for_current`, and so does the menu entry (`ase::ui::run_for_current
.drw`); the replay of that part of the log starts one run (row L5: 1 deck) where the
session had refused. **The cause**: `dispatch_input_action()` and the menu's wrapper
(`menu_invoke_logged`) write the line when the command comes back, and the command only
notes the press. **The change**: `ase::ui::run_for_current` says `xschem log_action
-nothing` (issue 2032's way: the wrappers add no line) and notes the press's line in
`ase::ui::runlines`; `ase::ui::run_for_window` calls `ase::ui::run_key_logged` at each of
its four ways out: live (`xschem log_action <line>`) when `ase::ui::do_run` answered 1,
else `xschem log_action -noecho "# refused: <line>"`. `ase::ui::do_run` answers 1 when it
reached `ase::ui::run_started`. A press made inside a replay (the log writes nothing
then, and the work is done after the replay's scope ended) notes an empty line:
`xschem get actionlog_suppress`, a new getter beside `actionlog_filename`. **After**
(`logs/alog-r-…2125-logdir/Xschem.log`): a taken press `ase::ui::run_for_current`; a
refused one `#= ase: a simulation is already running …` and then
`# refused: ase::ui::run_for_current`; the menu entry `# refused: ase::ui::run_for_current
.drw`; the replay of the refused part starts no run; a log of before replays as before.

## The rows, and how each was seen red

Four suites, one per issue, on one shared fixture, `tests/headless/run_doors_fixture_2122.tcl`
(not a suite: a bench of one source, one ASE-L session, a stand-in simulator that can be
held and that notes every deck it is handed, and the helpers). Registered in BOTH lists of
`tests/run_regression.tcl`, before `test_no_untitled_litter`. Every row was run on three
builds through `p2/run1.sh` (the tree's `gated_xschem.sh` on a private display, openbox,
behind the guard): this copy; **part 1's commit** (arm `p1`: the Tcl of `71aa3e7c1` in
`p2/p1_src` as share folder, the binary of `/home/analog/g11o`: part 1 changed no C); and
**the code before the round** (arm `old`: binary and Tcl of `/home/analog/g11o`). The
suite's text is this copy's in every arm.

| suite | row | what it holds | part 1's commit | before the round |
|---|---|---|---|---|
| `test_run_from_session_keeps_windows_2122` | A1 (both arms) | Netlist and Run asks the step into the design as `stay`, Netlist > Recreate as `ifhidden` | RED (`ifhidden`) | RED |
| | S2122-1 | Netlist and Run in the ASE-L window, the Waveforms window the editor's current one, the run held: ASE-L above the schematic window, the keyboard in it, the next key lands there, the editor on the sheet | RED (schematic window above; keyboard on `.`) | RED |
| | S2122-2 | the same after the run's end and its plot | RED | RED |
| | S2122-3 | Run Campaign in the Campaign form, two points: the same for the form | RED | RED |
| | S2122-T1 | a figure in `Temp` not confirmed at Run Campaign: both points' decks say it (part 1's line at this door) | green (part 1 built it) | RED (`27`) |
| | S2122-4 | Re-run Point in the Campaign Results window: the same for that window | RED | RED |
| | S2122-T2 | the same figure at Re-run Point: the point's deck says it | green | RED (`{27 27}`) |
| `test_ciw_names_waveforms_window_2123` | N1 (both arms) | a sheet's window and a named window are said as before; no second line for the active one | green (a guard) | green |
| | V0 | the Waveforms window is made: its first line says its title, none names `untitled.sch`, the note of the making is gone | RED | RED |
| | V1 | the Waveforms window gets the keyboard: `window N activated: Waveforms bench (ngspice_state1)` | RED (`untitled.sch`) | RED |
| | V2 | back on the sheet: `… activated: bench.sch` | green (a guard) | green |
| | V3 | a run from the run key to its end and its plot: no line names `untitled.sch` | green (a guard: in this fixture the plot's hand-over says no line) | green |
| `test_run_key_answers_busy_2124` | B1 (both arms) | the key on a busy editor: the sentence once, nothing started | RED (0 lines) | RED |
| | B2 (both arms) | five presses at once: one sentence; one a good second later: one more | RED (`{0 0}`) | RED |
| | B3 (both arms) | the key's row is still `key 82 ctrl+alt canvas ase.netlist_and_run idle` | green (a guard) | green |
| | D1 | the key typed on the sheet, busy: one line, the keyboard on the sheet, the next key in the schematic window, the Command window above it | RED | RED |
| | D2 | a campaign under way: the key says the menu entry's sentence, the campaign's | RED (the key says nothing) | RED |
| | D3 | Re-run Point under way: the same | RED | RED |
| | D4 | not busy: the key starts the run, a second press says the run's sentence (as before) | green (a guard) | RED there for issue 2121's reason (the new Simulation Log window has the keyboard, the second key is lost) |
| `test_run_key_log_line_2125` | Q1 (both arms) | a press notes its line, its work takes it; none under a replay's scope; `xschem get actionlog_suppress` | RED (no such proc) | RED |
| | L1 (`--logdir`) | a press that starts the run: one live line, no comment | green (a guard) | green |
| | L2 | the key again during the run: `# refused: ase::ui::run_for_current`, no live line, the Command window's last line is the sentence | RED (a live line) | RED |
| | L3 | the menu entry during the run: `# refused: ase::ui::run_for_current .drw` | RED (live) | RED |
| | L4 | five presses on a busy editor: one comment | RED (nothing written: the key was passed over) | RED |
| | L5 | the replay of the part with the three refusals starts no run | RED (1 deck) | RED |
| | L6 | a log of before (the bare live line) replays as before: the run starts; the replayed press writes no line | green (a guard) | green |

Rows turned in another suite, `tests/headless/test_ase_window.tcl`, with their reason in
the suite (COMMON.md point 68: the rule the card replaces):
- **W6m5** held "the run brings the BURIED design window back to the front". It now holds
  the card: "the run leaves the BURIED design window where it was" (`$relpost` equals
  `$relpre`). Issue 0616's own complaint (the window that vanished) stays fenced by W6m1,
  W6m4 and W6m7.
- **R7, R10** held that `ase::ui::do_run` asks the step as `ifhidden`; they hold `stay`.

Polls (COMMON.md point 55): the one timer of the suites that runs the event loop,
`::t_press` of `t_during` in the 2124 suite, takes its record (`::t_did`) before its first
`update`; read, not forced with copies.

## What was run

Every suite through the tree's launcher `tests/headless/run_suites.sh` (`p2/rs.sh`,
`p2/timed.sh`): a private Xvfb at 1920x1080 with openbox, `GUI_GATE=0`, a throwaway HOME,
one suite at a time behind the guard. A figure is the suite's count of checks, all
passed; a skip line names rows that did not run on that arm. Where a suite ran more than
once on an arm, the last run speaks (the product's last text).

| suite | `--nogui` | display | `--logdir` | seconds on the display arm |
|---|---|---|---|---|
| `test_run_from_session_keeps_windows_2122` | 1 (+1 skip line) | 7 | 7 | 11 s |
| `test_ciw_names_waveforms_window_2123` | 1 (+1 skip line) | 5 | 5 | 4 s |
| `test_run_key_answers_busy_2124` | 3 (+1 skip line) | 7 | 7 | 18 s |
| `test_run_key_log_line_2125` | 1 (+1 skip line) | 1 (+1 skip line) | 7 | 3 s |
| `test_actionlog_suppress_gate` | pass (RESULT: ALL PASS) | pass (RESULT: ALL PASS) | not run |  |
| `test_altf5_ciw` | **NORESULT** (exit 0 — binary never reported) | pass (RESULT: ALL PASS) | **FAIL** RESULT: FAIL |  |
| `test_ase_campaign_gui_1464` | 78 | 164 | not run |  |
| `test_ase_campaign_rerun_running_dash_1985` | 13 (+1 skip line) | 31 | not run |  |
| `test_ase_campaign_stop_and_front_1946` | 18 (+1 skip line) | 38 | not run |  |
| `test_ase_campaign_stop_entries_1965` | 9 (+1 skip line) | 30 | not run |  |
| `test_ase_campaign_while_running_1939` | 13 (+1 skip line) | 22 | 22 |  |
| `test_ase_run_key_1764` | 4 (+15 skip lines) | 18 (+1 skip line) | 19 |  |
| `test_ase_run_key_minimized_ciw_2013` | 2 (+1 skip line) | 13 | 13 |  |
| `test_ase_run_key_refused_keyboard_2068` | 2 (+1 skip line) | 21 | 21 |  |
| `test_ase_run_says_no_netlist_1984` | 2 (+1 skip line) | 18 | not run |  |
| `test_ase_saved_results_1705` | 79 | 92 | 92 |  |
| `test_ase_simchoice_1395` | 31 | 31 | 31 |  |
| `test_ase_status_bar_says_it_1948` | 8 (+1 skip line) | 48 | not run |  |
| `test_ase_window` | 72 | 392 | 392 |  |
| `test_close_with_viewer` | **SKIP** (self-skipped — nothing ran: RESULT: SKIP (needs Tk/X; real  | 12 | not run |  |
| `test_home_isolation` | 123 | 123 | 123 |  |
| `test_issue_stamp` | 102 | 102 | 102 |  |
| `test_key_graph_context` | **SKIP** (self-skipped — nothing ran: RESULT: SKIP (needs Tk/X; real  | 75 | not run |  |
| `test_key_mark_own_window_2078` | 0 (+29 skip lines) | 31 | 31 |  |
| `test_netlist_holds_window_1924` | 17 (+10 skip lines) | 133 | 133 |  |
| `test_no_untitled_litter` | 21 (+1 skip line) | 21 (+1 skip line) | 21 (+1 skip line) |  |
| `test_rdw_keys_1245` | **SKIP** (self-skipped — nothing ran: RESULT: SKIP (needs Tk/X; canva | 106 | not run |  |
| `test_registered_banner_1626` | 10 | 10 | 10 |  |
| `test_replay_door_1619` | 63 | 65 | 65 |  |
| `test_run_end_back_to_pointer_window_2081` | 0 (+7 skip lines) | 8 | 8 |  |
| `test_run_end_keeps_tab_in_view_2080` | 0 (+6 skip lines) | 7 | 7 |  |
| `test_run_keyboard_stays_2121` | 3 (+1 skip line) | 30 | 30 | 91 s |
| `test_startup_quiz` | 580 | 665 | 665 |  |
| `test_status_label_follows_tab_2079` | 0 (+8 skip lines) | 12 | 12 |  |
| `test_wave_grid` | 520 | 774 | not run |  |
| `test_wave_viewer` | 59 | 535 | not run |  |
| `test_window_numbering` | **NORESULT** (exit 0 — binary never reported) | 8 | not run |  |

Not green: `test_altf5_ciw` on logdir: **FAIL** RESULT: FAIL; `test_altf5_ciw` on nogui: **NORESULT** (exit 0 — binary never reported); `test_close_with_viewer` on nogui: **SKIP** (self-skipped — nothing ran: RESULT: SKIP (needs Tk/X; real ; `test_key_graph_context` on nogui: **SKIP** (self-skipped — nothing ran: RESULT: SKIP (needs Tk/X; real ; `test_rdw_keys_1245` on nogui: **SKIP** (self-skipped — nothing ran: RESULT: SKIP (needs Tk/X; canva; `test_window_numbering` on nogui: **NORESULT** (exit 0 — binary never reported)

- **This part's four suites** ran on the three arms with their last text (tags `g`, `t`
  of `p2/logs/rs-*.log`, `tm-*.log`). On the display arm they took 11 s, 4 s, 18 s and
  3 s (`p2/timed.sh`: the launcher's whole run, the guard's wait not in it). **Part 1's
  suite `test_run_keyboard_stays_2121` took 91 s** there (30 checks; no row of mine in it;
  its bound is 150 s).
- **Red where it must be** (`p2/run1.sh`, arms `p1` and `old`; the rows' table above):
  `…_2122` 5 rows on part 1's commit (A1, S2122-1 to S2122-4), all 7 on the code before
  the round (with `--nogui`, before the round: A1); `…_2123` V0 and V1 on both; `…_2124` B1, B2, D1, D2, D3 on part 1's commit
  and D4 too before the round (with `--nogui`, before the round: B1, B2); `…_2125` with
  `--logdir`: Q1, L2, L3, L4, L5 on both (with `--nogui`, before the round: Q1).
- **One red of mine, repaired**: `test_startup_quiz` row A9 on `--nogui` (the first run
  of the fences): my new topic was 33 characters, the budget is 28. Renamed; the suite is
  green on the three arms after it.
- **No result with `--nogui`, on this code and on the code before the round alike** (not
  this item's): `test_altf5_ciw` (`invalid command name "winfo"`) and
  `test_window_numbering` (row WN4 red and no banner; `p2/logs/x-…-oldnogui.log`): neither
  is in `tests/run_regression.tcl`. `test_close_with_viewer` (not registered),
  `test_key_graph_context` and `test_rdw_keys_1245` (the display list only) skip
  themselves there.
- **Red on `--logdir`, on this code and on the code before the round alike** (not this
  item's; finding F5): `test_altf5_ciw`, one row, `un-bound Alt-F5 no longer raises CIW`
  (`p2/logs/x-test_altf5_ciw-logdir.log`, `…-oldlogdir.log`). The suite is not registered;
  it is green on the display arm.
- **The family and the fences on the three arms**: `test_startup_quiz` 580 / 665 / its
  `--logdir` figure in the table; the rest of the family on `--logdir` in the second
  round of runs (tag `h`). The suites a grep of `tests/` names for the procs I changed
  ran on the display arm and with `--nogui`; of them only `test_ase_window` (rows turned)
  and `test_replay_door_1619` ran with `--logdir`.
- **1366x768** (`p2/run1.sh … 1366`, `AUDIT_SCREEN=1366x768x24`, through the tree's
  `gated_xschem.sh`): `…_2122` 7, `…_2123` 5, `…_2124` 7 checks, all passed.
- **Not run**: the whole regression (the driver's); `test_wave_markers` (issue 1488: it
  stalls under the launcher); anything on the user's own X server; the `…_2125` suite and
  the family at 1366x768.
- **Skip lines read**: on the display arm two (`test_ase_run_key_1764` RK10 and this
  part's L rows: both need `--logdir`, where they ran); with `--nogui` the rows that need
  a window, named by each suite.

## Files changed (`git status --short`)

```
 M doc/claude/issues/2121-after-a-run-key-the-keyboard-stays-where-it-was-at-the-start-of-the-run-and-at-its-end.md
 M src/ase_window.tcl
 M src/callback.c
 M src/ciw.tcl
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/wave_viewer.tcl
 M tests/headless/test_ase_window.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2122-a-run-started-in-the-ase-l-window-leaves-the-windows-as-they-are.md
?? doc/claude/issues/2123-the-command-window-names-the-waveforms-window-as-its-title-does.md
?? doc/claude/issues/2124-the-run-key-says-the-sentence-of-the-state-it-is-pressed-in.md
?? doc/claude/issues/2125-the-run-keys-line-in-the-session-log-is-live-only-when-the-press-starts-the-run.md
?? doc/claude/left_1915_batch/receipts/R11-G2-fix.md
?? tests/headless/run_doors_fixture_2122.tcl
?? tests/headless/test_ciw_names_waveforms_window_2123.tcl
?? tests/headless/test_run_from_session_keeps_windows_2122.tcl
?? tests/headless/test_run_key_answers_busy_2124.tcl
?? tests/headless/test_run_key_log_line_2125.tcl
```

`git status --short` lists the lines above. New: four issue files, this receipt, four suites
and their fixture. Changed: `src/ase_window.tcl`, `src/ciw.tcl`, `src/wave_viewer.tcl`,
`src/callback.c`, `src/scheduler.c`, `src/startup_quiz_bank.tcl`,
`tests/run_regression.tcl`, `tests/headless/test_ase_window.tcl`, and one Limits entry of
issue 2121's file. `NUMBERING.md` is not touched. No schematic of the tree was saved.

## Join

**After repair pass 1** this section is completed by `### R7` of `## Repair pass 1` (what
a merged `ase::ui::run_for_window`, `ase::ui::do_run` and `ase::ui::route_design` must
keep); where the two differ, R7 speaks.

For the driver's merge with items P (`g11p`), T (`g11t`), E (`g11e`), A (`g11a`), F
(`g11f`) and J (`g11j`):

- **`ase::ui::do_run`** (part 1's proc too): two lines of mine.
  `if {![ase::ui::route_design $key stay]} { return }   ;# issue 2122: the windows stay as they are`
  (was `if {![ase::ui::route_design $key]} { return }`), and a LAST statement
  `return 1   ;# issue 2125: …` after `ase::ui::left_above_said $key 1`. Every other way
  out of the proc answers `{}` as before. An item that adds a statement after
  `ase::ui::left_above_said` keeps `return 1` last; an item that adds a way out before
  `ase::ui::run_started` leaves it a bare `return` (a refused press must not answer 1).
  Part 1's line `catch {ase::ui::temp_take $key}` is where it was.
- **`ase::ui::camp_run`, `ase::ui::campres_rerun`**: the same one word, `stay`, in their
  call of `ase::ui::route_design`.
- **`ase::ui::route_design {key {how ifhidden}}`**: a caller that passes nothing is as
  before (Netlist > `Recreate`, Export for Optimizer, the convergence aid's highlight). A
  suite that stands in for `ase::ui::design_window` and notes the mode (rows R7 and R10 of
  `test_ase_window`) reads `stay` for the three run doors.
- **`ase::ui::raise_window_entry`**: two lines after `catch {set vis …}`:
  `if {$raise_mode eq {stay} && $vis} { return 1 }` and the condition of the re-map arm
  now reads `($raise_mode ne {ifhidden} && $raise_mode ne {stay}) || !$vis`.
- **`ase::ui::run_for_current`**: the statement the quiz question `ase-run-key-on-design`
  proves, `after idle [list ase::ui::run_for_window $win]`, and
  `set win [ase::menu_win $win]` are as they were, each on its own line. New before the
  `after idle`: `catch {xschem log_action -nothing}`, the read of
  `xschem get actionlog_suppress`, `lappend runlines $line`; and in the key's arm (no
  window given) the read of `xschem get semaphore` with the one-second rule. An item
  that adds another door which calls `ase::ui::run_for_window` directly writes no log
  line through it (the queue is empty then), as before.
- **`ase::ui::run_for_window`**: `ase::ui::run_key_logged 0` at its three refusing ways out
  (the busy editor, after its sentence; a window that cannot be switched to; no session)
  and `ase::ui::run_key_logged [expr {!$rc && $r eq {1}}]` after the call of
  `ase::ui::do_run`. A new way out of that proc needs the call, or the next press's
  line is written for this one.
- **`notify_window_active`** (`src/ciw.tcl`): the exact hunk, before the line
  `if {$name eq {}} { catch {set name [file tail [xschem get schname]]} }`:
  ```
  if {$name eq {}} {
    catch {
      set tok [wviewer::token_for_canvas [xschem get current_win_path]]
      if {$tok ne {}} { set name [wviewer::title_for $tok] }
    }
  }
  ```
  (in the product the inner block also holds the three lines that ask
  `::wviewer::making`, below). It reads two procs of item P's file:
  `wviewer::token_for_canvas <canvas>` (the session token of a viewer's canvas, `{}` for
  any other) and `wviewer::title_for <token>`. If P renames either, the `catch` falls back
  to the sheet's name and rows V0 and V1 of `test_ciw_names_waveforms_window_2123` go red.
- **`wviewer::open`** (`src/wave_viewer.tcl`, ITEM P's FILE): the exact hunk. The one
  statement `xschem load_new_window -window {}` became
  ```
  set ::wviewer::making [list $token $before]
  set _mk [catch {xschem load_new_window -window {}} _mr _mo]
  unset -nocomplain ::wviewer::making
  if {$_mk} { return -options $_mo $_mr }
  ```
  (with a comment of four lines above it). `$before` is the proc's own variable, set two
  lines up (`set before [xschem get current_win_path]`). Nothing else of the file is
  touched. If P moves or rewrites the making of the window: the note must be set before
  the statement that makes the editor window and unset right after it, or row V0 goes red
  (the first line reads `untitled.sch` again). `notify_window_active` reads it as
  `[lindex $::wviewer::making 0]` (the token) and `[lindex $::wviewer::making 1]` (the
  canvas the viewer was asked from, which is never the new window).
- **`src/callback.c`** (item E changed `callback()`; I changed nothing in it): my hunk is
  two new static functions right above `key_chord_is_idle_only()`,
  `key_chord_carries_run(int code, int mods)` (1 when some row of the chord, in any
  context, has the action `ase.netlist_and_run`) and
  `key_chord_answers_busy(int code, int mods, int ctx)` (1 when the row the dispatch
  takes for that context, `find_binding()` for `ctx` and else the context-independent
  row, has that action), and ONE condition in `handle_key_press()`, which now reads:
  ```c
  if(key_chord_has_binding((int)key, kmods) &&
     !(xctx->semaphore >= 2 && key_chord_is_idle_only((int)key, kmods) &&
       !(key_chord_carries_run((int)key, kmods) &&
         key_chord_answers_busy((int)key, kmods,
            find_binding(DEV_KEY, (int)key, kmods, ACTX_OVER_GRAPH)
            ? current_input_ctx(event, key, state, button) : ACTX_CANVAS)))) {
  ```
  (the third argument is the expression the dispatch itself uses for `ae.ctx` two lines
  below; `key_chord_carries_run()` stands in front so that `current_input_ctx()` is not
  called on a busy editor for any other chord). A merged condition must keep the order
  of those two calls, or row B5 of the 2124 suite goes red.
- **`src/scheduler.c`**: one arm, `xschem get actionlog_suppress`, right after the arm
  `actionlog_filename` (item F owns the other lines of the session log; this adds a read,
  no line).
- **The session log** (items A, E, F): one new form of comment, `# refused: <command>`,
  written with `xschem log_action -noecho`. It joins `# failed:`, `# declined:` and `# not
  saved, answered No:`; nothing in the tree reads these prefixes (grep of `src/`).
- **The quiz bank**: four questions after `temp-typed-taken-at-run`, under the comment
  `# Issues 2122 to 2125.`: `run-from-ase-windows-stay` (a NEW topic, `A run from the
  ASE-L window`, 1 of 6; its first wording was over the topic's budget and row A9 of
  `test_startup_quiz` said so), `ciw-names-waveforms-window` (`The end of a run`, now 4 of
  6), `run-key-says-when-busy` and `run-key-refused-log-comment` (`Run key on the sheet`,
  now 6 of 6: FULL; an item that adds there must take another topic). All four are `mc`
  (no true/false statement added). Their proofs quote lines that are mine alone.
- **`tests/run_regression.tcl`**: four lines after `"headless/test_run_keyboard_stays_2121"`
  in both lists, before `"headless/test_no_untitled_litter"]`. JOINED BY HAND: item P adds
  its lines at the same place of the same two lists; keep both sets in both lists.
- **`tests/headless/test_ase_window.tcl`**: rows W6m5, R7 and R10 turned (above). An item
  that also edits those rows keeps the turned text.
- **Issue 2121's file** (part 1's): one Limits entry rewritten (the run started from the
  session window is cured by issue 2122); its stamp and its Open list are untouched.
- **Rule entries in the user's queue that the cards answer in part** (`owed.sh show`, read
  only; NOT cleared by me): `rule 1764` lists "skipped while busy" among seven builder's
  choices, and `rule 1939` "the run key silent during a point". The user's card `say`
  (9 December) answers both parts; the entries' other parts stand.

## The states beside the item, and what each did

| state | what it did |
|---|---|
| the schematic window was the editor's current one already (the run key on the sheet; the pointer last on the sheet) | no step into the design is taken: nothing changed (part 1's suite, rows K1 to K27, green) |
| a run that fails, a run that does not plot | not driven in this part (the road ends before the run's end); part 1's rows cover the keyboard there |
| a campaign under way, `Re-run Point` under way | driven: rows S2122-3, S2122-4, D2, D3 |
| a second ASE-L session window on the same bench | not driven in this part's suites. By reading: the key goes to the session used last (`ase::ui::last_used`), and its campaign sentence is said through `ase::ui::camp_busy` of that session, as for the menu entry; `test_ase_campaign_while_running_1939` (two sessions) is green |
| the schematic window minimized | by reading and by row W6m7 of `test_ase_window` (green): it is put back on the screen, as before; card Open G11 |
| the design in no window | by reading: `ase::ui::design_window` loads it and brings it forward, as before |
| the design's tab not in view (tabs, every sheet in the one window) | MEASURED, row T1 of the 2122 suite: the deck is made from the bench, the keyboard stays in the ASE-L window, the design's tab comes into view and STAYS in view (the mark and the editor's tab with it); Ctrl+a typed on the sheet acts on the sheet in view. The put-back that would bring the earlier tab back was built, measured and taken out (`## Repair pass 1`); issue 2122's Limits and Open 4, card Open G14 |
| separate windows (`tabbed_interface 0`), another sheet's window in front of the design's | MEASURED, row W1 (the second reader's road; the three doors since the last pass): the doors step in as on part 1's commit, the design's window comes in front with the keyboard, the schematic window in front is the editor's own, and Edit > Select all and Edit > Delete in its menu bar act on the sheet in front only. Nothing of issue 2122 is met in this state (its Limits); card Confirm G15 |
| tabs on and one tab taken out with `Detach to window` | MEASURED in the last pass, row W2 (the closing reader's road): the same as with separate windows, at the three doors, during a campaign's first point too. Before the last pass the window in front was not the editor's there and its Edit entries acted on the bench behind |
| the Waveforms window (a toplevel of its own) beside the one schematic window | it does not count as a sheet's window: rows S2122-1 to S2122-4 (the ASE-L window stays above, the keyboard in it) |
| no display | every suite's both-arm rows; `winfo` is asked under `catch` in `ase::ui::raise_window_entry` as before; `notify_window_active` reaches `wviewer::…` under `catch` |
| the session log on (`--logdir`) | all four suites green; the 2125 rows run there alone |
| a log written before the change | row L6; the file `alog-r-…-oldlogdir/Xschem.log` (written by the code before) holds live lines for refused presses, and its replay starts their runs, as before (issue 2125, Limits) |
| a box that asks something up | not driven: the key does not reach the sheet under a grab, and `ase::ui::ciw_front` brings nothing forward then (issue 2068's rows green) |
| 1366x768 | the rehearsal below (run again after repair pass 1); three of the suites ran there before the pass; the launcher's runs are at 1920x1080 |

## What changed that nobody asked for (against the code of part 1's commit)

1. **The Command window after a run key.** A press that starts the run still shows the
   line `ase::ui::run_for_current`, now AFTER what the start of the run said (it was
   written before). A press that is refused no longer shows that line at all: the comment
   goes to the log file alone, so that the refusal's sentence stays the window's last line.
   Card Confirm G9.
2. **`ase::ui::do_run` answers 1** when the run started (it answered the empty string).
   No caller in `src/` reads it but `ase::ui::run_for_window`.
3. **`xschem get actionlog_suppress`**: a new read-only key.
4. **Two presses of the run key within one second on a busy editor** say one sentence
   (card Confirm G10). On an editor that is not busy nothing is changed.
5. **With the keyboard left in the session window**, text typed into `Temp` during a run
   started there is reached without a second click (card Delegated G6, part 1's).
6. **Three rows of `test_ase_window` turned** (W6m5, R7, R10).
7. **The order of the two live lines of a taken press in the session log** (the second
   reader's `logs/p5-part-after.log` against `logs/p5-part-p1.log`): `xschem netlist <file>`
   first, then `ase::ui::run_for_current`; on part 1's commit the key's line came first.
   A replay does the same work either way (the key's line makes the netlist itself).
8. **Where the editor is after the three doors**: on the design. While every sheet stands
   in ONE window (tabs) the design's tab is brought into view BEHIND the other windows
   and stays in view (on part 1's commit the same switch was made with the window raised,
   so the designer saw it happen); as soon as a sheet stands in a window of its own
   (separate windows, a tab taken out) the design's window comes in front with the
   keyboard, as on part 1's commit (the floor; it asks the windows since the last pass).
9. **A separate press less than a second after a held burst on a busy editor says
   nothing** (the second reader's `p4.tcl`, `first-press-after-busy … sentences 0`): the
   one-second rule of card Confirm G10 cannot tell it from the held key.

Nothing else: `git diff --stat` below; no proc was reformatted or moved.

## Decisions that are the user's

See `## Cards`: Look G8, Confirm G9, Confirm G10, Open G11, Open G12, Open G13, Open G14
(new in repair pass 1), Defect O5, and part 1's Delegated G6 with two sentences more.

## Gaps I know of

- **The user's own X server**: nothing was started there. Looks are owed for `keep`
  (issue 2122, Open 1) and for the key during a campaign (issue 2124, Open 1): card Look
  G8 holds both.
- **1366x768**: the launcher's runs are at 1920x1080. Three of this part's suites ran at
  1366x768 too (`p2/run1.sh … 1366`: `…_2122` 7, `…_2123` 5, `…_2124` 7 checks, green),
  and the rehearsal in the user's form; the `…_2125` suite and the family did not.
- **Two benches whose runs end together** (what part 1 handed over) have no row: they
  were driven by a probe only (`p2/sc/two_benches.tcl`, finding F6), five runs over the
  three builds. **A run that fails** and **two session windows of ONE bench** were not
  driven in this part.
- **A minimized schematic window at such a run**: not driven here (row W6m7 of
  `test_ase_window` holds the mode `ifhidden`; `stay` takes the same arm, by reading).
- **A neighbouring idle-only key on a busy editor** (that it is still passed over) has no
  row; by reading: `key_chord_answers_busy()` names one action.
- **A key held down on an editor that is not busy** (a run under way) says the run's
  sentence at every repeat: by reading, not measured, not changed (issue 2124, Open 2).
- **Row V3 of the 2123 suite is a guard**: in the fixture the plot's hand-over says no
  activation line, on any build. The line is seen in the user's form (the rehearsal).
- **The replay in a fresh xschem**: the rows replay in the suite's own xschem, after the
  session's run has ended. Replayed in a FRESH xschem too
  (`p2/sc/replay_fresh.tcl` through `gated_xschem.sh` under `timeout 400`, on the suites'
  fixture; `p2/logs/probe-replayfresh.log`), each part by the proc of Tools > Replay
  action log…: the part with the refusals as this code writes it
  (`p2/logs/refused_part_new.log`: 7 lines, 4 of them `# refused:` comments) hands the
  simulator 0 decks (`Status: Ready`, no background error); the same presses as the code
  before wrote them (`p2/logs/refused_part_old.log`: 5 lines, 2 of them live) hand it 1
  deck: a run nobody started in the session that wrote the log.
- **(Closed in repair pass 1, ruling R3: the work now takes its line when it begins.)
  The order of two log lines when a press arrives inside another press's work** (by
  reading, no row; as it stood before the pass): a press's line waits in `ase::ui::runlines` and is written when its
  work ends; a second press whose work runs inside the first one's netlisting (an
  `update` there) is refused and takes the FIRST line of the queue, so the comment is
  written before the live line, and if one press was the key and the other the menu entry
  the two forms change places. The count is right (one live line per run started), so a
  replay starts the same runs. The same queue keeps one line too many if
  `ase::ui::run_for_window` ends by a Tcl error before its verdict (none is known).
- **Time and memory** (COMMON.md point 72): no loop over a size is added; the suites'
  times are in the table.

## Findings

### F1 LOW (older, NOT built; part 1's card Delegated G6 stands): text typed into `Temp` during a run is taken at the run's end

Measured in this part (`MEASURE G6`, above). The `keep` road does not pass the plot of
the run's end, so it does not cure it; since the keyboard now stays in the entry, the
case needs one click less. Cure as part 1 sized it (`hold`, about an hour with its
reader). Not built.

### F2 LOW (older, NOT built): Netlist > `Recreate` and Export for Optimizer pressed in the ASE-L window still bring the schematic window in front and move the keyboard

The same step, the same cause; the card names a run. One word at each door
(`ase::ui::do_netlist_recreate`, `ase::ui::optexport`: `ase::ui::route_design $key stay`)
and a turned quiz proof (`ase-recreate-own-design-window` quotes the call of
`ase::ui::do_netlist_recreate`). Card Open G12.

### F3 LOW (older, by reading, NOT built): a run key held down during a run says the run's sentence at every repeat

Card: issue 2124, Open 2.

### F4 LOW to MEDIUM (older code, reached by the key since issue 2124; NOT built): where the Command window stands after a refusal said during a campaign differs from press to press

Card Defect O5. Two runs of the look's step 6 in the user's form at 1366x768: the
Command window in front of all in one, the Campaign form in front and the Command window
not above the schematic window in the other; the sentence, the line over the ASE-L
window's status bar and the keyboard on the sheet the same in both. The first run's log
was overwritten by the second (one file name): its lines are quoted in `## Cards` from my
reading of it. Row D2 tells where the Command window stands after the menu entry and
after the key in its `say:` line (no part of its verdict).

### F5 LOW (older, NOT built, not this item's): the unregistered suite `test_altf5_ciw` is red with `--logdir`

One row, `un-bound Alt-F5 no longer raises CIW`, on this code and on the code before the
round alike (`p2/logs/x-test_altf5_ciw-logdir.log`, `…-oldlogdir.log`); green on the
display arm; no result with `--nogui` (`invalid command name "winfo"`). The suite is not
in `tests/run_regression.tcl`, so nothing gates it. Not looked into further.

### F6 LOW (older rule, measured, NOT built): two benches whose runs end together, and the Waveforms window that comes up under the pointer

What part 1 handed over as not driven. Probe `p2/sc/two_benches.tcl` on the suites'
fixture: two benches as two tabs of the schematic window (`tabbed_interface` 1), an ASE-L
session each, both runs held by the stand-in and let go at once, the keyboard and the
pointer on the first bench's sheet (`p2/logs/probe-tb1-new.log` to `probe-tb5-p1.log`,
and `probe-twobenches*.log`; 1920x1080, openbox). What the next key DOES (the run key,
decks counted) is in the last five logs only.
- During the two runs: the keyboard on the sheet (all builds).
- After both ended (2 decks, both `Status: Ready`, both Waveforms windows up), **on this
  code and on part 1's commit** (4 of 5 runs of this code, 2 of 2 of part 1's): the
  keyboard is back on the sheet (part 1's rule), the editor's current window is the
  SECOND Waveforms window, which came up under the resting pointer, and a key typed next
  is that Waveforms window's: a plain key reaches no binding of the sheet, the run key
  starts no run and says nothing. That is `wviewer::key_door`, the tag first in the
  sheet's tag list: a key typed on the sheet goes to the Waveforms window whose plot the
  pointer is in. In one run of this code, and **before the round** (2 of 2), the keyboard
  ended IN the first Waveforms window and the key landed there (before the round the run
  key typed there starts nothing and the Command window says `ase: '…/untitled.sch' is
  not under a registered library`: the Waveforms window's own key road, item P's).
- So the two runs ending together lose no key by a race, and nothing here is new with
  this part; what a designer meets is the older rule "a key belongs to the plot the
  pointer is in" applied to a plot window that put itself under a pointer that never
  moved. Whether that window should take keys before the pointer moves is a choice: card
  Open G13. With ONE bench the same needs the Waveforms window to come up under the
  pointer: not measured here.

### F7 LOW (seen once, off screen, NOT looked into, not this item's): Escape leaves a selection on an idle sheet

The look card's rehearsal after repair pass 1 (`p2/logs/g8_pass1_1366.txt`, the user's
form, their key set, 1366x768): after Ctrl+a selected 45 things, Escape typed on the sheet
left the 45 selected, while the campaign ran (the second reader's F7) and again after its
end with the editor idle. One run, a generated key event. The card's step no longer asks
for Escape.

## What the driver must decide

0. **After the two passes**: card Open G14 and card Confirm G15. The put-back is built,
   measured green and NOT in the tree: its stop rule was met by one row, W6m2 of
   `test_ase_window` (it checks that a run makes the design the editor's sheet; issue
   0616's). The floor is in the tree and asks the windows. Taking the put-back means
   applying `p2/putback_cut/` (cut on the Tcl of repair pass 1: `ase::ui::route_design`
   has moved since, the cut's note goes after the floor's line) and turning that row;
   nothing else was red with it. It does not hold while a campaign runs (each point steps
   into the design again).

1. Card Open G11 (a minimized schematic window at a run from the ASE-L window: put back
   as before, or left minimized).
2. Card Open G12 / F2 (Recreate and Export for Optimizer: as before, or `stay` too).
3. Card Confirm G9 (the comment's word `# refused:`; the Command window no longer shows
   the line of a refused press).
4. The two `rule` entries 1764 and 1939 of the user's queue: note that the card `say`
   answered their run-key parts (not cleared by me).
5. The look card G8 (issues 2122, 2123 and 2124 in one walk) is owed on the user's own
   X server.
6. Card Defect O5 / F4 (the Command window and the Campaign form after a refusal said
   during a campaign).
7. `src/wave_viewer.tcl` is item P's file: my four lines in `wviewer::open` are in
   `## Join`, for the merge.
8. Card Open G13 / F6 (a Waveforms window that comes up under a resting pointer takes the
   next key).
9. F5: `test_altf5_ciw` is red with `--logdir` before and after this round, and is
   registered nowhere: an item of its own, or left.

## Cards

| card | kind | about | its run as typed, off screen, openbox |
|---|---|---|---|
| Look G8 | look | 2122 and 2124: a run started in the ASE-L window leaves the windows as they are; the run key during a campaign says the campaign's sentence (your own X server) | `p2/logs/g8_keep_1366.txt` (`p2/sc/g8.tcl`), 1366x768 |
| Confirm G9 | confirm | 2125: the comment's word `# refused:`; the Command window no longer shows the line of a refused press | the session log of Look G8's rehearsal, `p2/logs/g8_keep_1366_session.log` (the key during a campaign); the suite's log `p2/logs/alog-r-test_run_key_log_line_2125-logdir/Xschem.log` |
| Confirm G10 | confirm | 2124: a key held down on a busy editor says its sentence once (presses within one second) | rows B2 and L4; not typed in the user's form |
| Open G11 | open | 2122: a schematic window that is minimized is still put back on the screen by a run started in the ASE-L window | not typed (as before; row W6m7 of `test_ase_window`) |
| Open G12 | open | 2122: Netlist > `Recreate` and Export for Optimizer still bring the schematic window forward | not typed (as before, by reading) |
| Open G13 | open (not built) | two benches whose runs end together: the Waveforms window that comes up under a resting pointer takes the next key | not typed in the user's form; a probe on the suites' fixture, `p2/logs/probe-tb1-new.log` to `probe-tb5-p1.log` |
| Open G14 | open | 2122: with tabs the design's tab comes into view behind the ASE-L window and stays in view after the door; the put-back is ready as a cut | typed at 1366x768: after ` + ` the tab in view is `untitled-1.sch`; 1.5 s into the run it is `tb_bandgap.sch`, the keyboard in the ASE-L window and that window above the schematic window; after the run's end the sheet shown is still `tb_bandgap.sch` and no tab of the row carries the mark |
| Confirm G15 | confirm | 2122: with separate windows or a detached tab the design's window still comes in front with the keyboard, so that no edit lands on a sheet behind the one in view | not typed; rows W1 and W2 of the 2122 suite |
| Defect O5 | defect (not built) | 2124 meets 1946 and 2068: where the Command window stands after a refusal said during a campaign differs from press to press | `p2/logs/g8_keep_1366.txt`, step 6, two runs |
| Delegated G6 (part 1's) | delegated (`leave`) | one sentence more: with the keyboard left in the ASE-L window the case is reached without a second click | the suite's `MEASURE G6` line (`p2/logs/n-test_run_from_session_keeps_windows_2122-disp.log`) |

The steps of Look G8 were run AS TYPED off screen under the window manager openbox at
1366x768: the card's four terminal lines, verbatim, by a shell in a throwaway HOME (a copy
of the user's settings as part 1 copied them: their key set, the Tip of the day on, `set
num_threads=2`), xschem through the tree's `tests/headless/gated_xschem.sh` on a private
display (part 1's `reh/typed.sh`, the guard on its start line), the real simulator through
the copy `/home/analog/gbs15/R9/simbin/ngspice`. Menus by their labels; the click on the
ASE-L window as a raise and the keyboard given to it (a generated click moves no keyboard:
the window manager does that for a real one); keys as generated events at the pointer's
place with a time. Two runs of the steps (`p2/logs/g8_keep_1366.txt` holds the second;
the first differed in the two places named here):
- step 2, after Load State: the editor's current window is the Waveforms window's canvas
  and the keyboard is on that window; the Command window's line for it read `window 5
  activated: untitled.sch` in the FIRST run (the window's first line, said while it is
  made: that sent me into `wviewer::open`) and `window 5 activated: Waveforms tb_bandgap
  ((unsaved))` in the second;
- step 3, 1.5 s into the run: the keyboard on the ASE-L window, the ASE-L window above the
  schematic window, the editor's current window the sheet, a plain key lands in the ASE-L
  window; the Simulation Log window on top (both runs);
- step 4, the end after 10 s: `Status: Ready`, the keyboard on the ASE-L window, the ASE-L
  window above the schematic window, a plain key lands in the ASE-L window; the last
  lines of the Command window `window 5 activated: Waveforms tb_bandgap ((unsaved))` and
  `window 4 activated: ASE-L sky130_tests_ase/tb_bandgap` (both runs);
- step 6, the run key on the sheet during the first point: one line more with the
  campaign's sentence, the keyboard on the sheet, the sentence the Command window's last
  line (both runs); the Command window in front of all in the first run, the Campaign
  form in front of all and the Command window not above the schematic window in the
  second (card Defect O5);
- after the campaign (26 s and 30 s): `Status: Ready`, 2 of 2 points ran; xschem ended
  with exit 0, nothing new or changed in the tree's `sky130A`, no autosave file.
Not typed: a click on the ASE-L window's title bar (the script raises the window and gives
it the keyboard); `Re-run Point`; the cards Confirm G9, G10 and G15, Open G11 and G12 (card
Open G14's steps were typed in the last pass; the card says what they showed).
**Run again as typed after repair pass 1**, at 1366x768 (`p2/logs/g8_pass1_1366.txt`), now
with step 6's Ctrl+a and Escape typed: step 3 (1.5 s into the run) and step 4 (the end
after 10 s) as before: the keyboard in the ASE-L window, it above the schematic window, a
plain key lands in it, the last activation lines `window 5 activated: Waveforms tb_bandgap
((unsaved))` and `window 4 activated: ASE-L sky130_tests_ase/tb_bandgap`; step 6: one line
more with the campaign's sentence, the Command window in front of all, the keyboard on the
sheet; Ctrl+a selected 45 things; Escape left the 45 selected while the campaign ran AND
when typed again on the sheet after its end (24 s, 2 of 2); xschem ended with exit 0. The
card's step 6 no longer asks for Escape. Why Escape leaves a selection on an idle sheet in
this form was not looked into (one run, a generated key; not this item's).

### Look G8 (issues 2122 and 2124): a run started in the ASE-L window leaves the windows as they are, and the run key during a campaign is answered (a look only your own X server can give)

What it does now: Simulation > `Netlist and Run` picked in the ASE-L window (also `Run
Campaign` and `Re-run Point`) no longer brings the schematic window in front of the ASE-L
window and no longer moves the keyboard to it; the netlist is still made from the
schematic window. Before, with the Waveforms window the last one the editor was on (a
loaded state brings it up), the schematic window came in front and the keyboard sat on its
frame, where no key arrives. And the run key (Ctrl+Alt+Shift+R) pressed on the sheet while
a campaign runs now brings the Command window in front with the campaign's sentence;
before, the key did nothing without a word. Which window is in front and which has the
keyboard is your X server's doing: off screen under openbox it held (below); only your
screen can say it for yours.
Steps:
1.
   In a second terminal: `cd` to the root of the tree, then these four lines:
   `rm -rf ~/r11try_wa`
   `mkdir -p ~/r11try_wa/sim && cp -r sky130A ~/r11try_wa/`
   `ln -s "$PWD/src" ~/r11try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r11try_wa/xschem_libs_newsym`
   `cd ~/r11try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r11try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, click
   `ngspice_state1`, `OK`. The Waveforms window comes up in front.
3. Click the ASE-L window's title bar (it comes in front), then pick Simulation > `Netlist
   and Run` in it. The Simulation Log window comes up; the ASE-L window reads `Status:
   Running` for about 8 seconds and STAYS in front of the schematic window. Say so if the
   schematic window comes in front of it.
4. Click nothing. Wait for `Status: Ready`: the plot is drawn in the Waveforms window, and
   the ASE-L window is still in front of the schematic window with the keyboard (its
   title bar is the one drawn as active, if your X server shows that). Say so if the
   schematic window came in front or its title bar is the active one. The last lines of
   the Command window name the Waveforms window by its title (`window 5 activated:
   Waveforms tb_bandgap ((unsaved))`, the title that window has when the session was
   launched without a state name), not `untitled.sch` (issue 2123).
5. In the ASE-L window: Simulation > `Campaign…`; in the form `Add…`, kind `Temperature`,
   values `27 55`, `OK`; then `Run Campaign`. The form stays in front of the schematic
   window while the two points run (about 8 seconds each).
6. While the campaign runs: click an empty place of the schematic near its right edge and
   press Ctrl+Alt+Shift+R. The Command window's last line now reads
   `ase: a campaign of this session is running, so Netlist and Run starts nothing now:
   wait for it to end, or press Stop in Simulation > Campaign…, then press Netlist and
   Run again`, and the ASE-L window says the same over its status bar. The Command
   window comes forward for it; the Campaign form may come back in front of it at once,
   so that its `Stop` can be pressed (off screen, at 1366x768: the Command window was in
   front of all in one run, the Campaign form in the next; card Defect O5). Press Ctrl+a:
   the sheet's devices are drawn selected (the keyboard stayed on the sheet). The
   selection is only there to show where the keyboard is: it changes nothing on the
   sheet and may stay until you quit (off screen Escape did not take it off, neither
   while the campaign ran nor after it).
7. To leave: when the campaign has ended, File > `Quit Xschem` in the schematic window; in
   the box `Save State?` press `No`; in the second terminal `rm -r ~/r11try_wa`.

### Confirm G9 (issue 2125): a refused run key is the comment `# refused: …` in the session log, and the Command window shows only its sentence

What it does now: a press of the run key (or of Tools > `Netlist and Run (ASE-L)`) that
starts the session's run writes the live line `ase::ui::run_for_current` into the session
log, as before. A press that starts nothing writes `# refused: ase::ui::run_for_current`
after the refusal's sentence, so Tools > `Replay action log...` starts no run there.
Two things I had to choose to build it:
- **the word**, `# refused:`. The log's other comments of a line not taken are `# failed:`
  (a command that raised an error), `# declined:` (a question you answered No) and `# not
  saved, answered No:`. A refused press is none of those.
- **the Command window**: it showed the line `ase::ui::run_for_current` before the
  sentence of every press. The line can only be written when the press's work is done, so
  for a refused press it would stand AFTER the sentence, as the window's last line. It is
  written into the log file alone; the window's last line is still the sentence (the look
  cards of issues 2013 and 2068 read it there). For a press that starts the run the line
  is shown, after what the start of the run said.
Other options: `# failed:` as the word; the comment shown in the Command window too.
To undo the second: `-noecho` out of `ase::ui::run_key_logged`.
Steps (the session log is the file the Command window's title names, `xschem CIW -
/tmp/Xschem.log.5` in the rehearsal; the number differs from start to start):
1. to 3. As in Look G8, and during the run click an empty place of the schematic and
   press Ctrl+Alt+Shift+R: the Command window's last line is `ase: a simulation is already
   running for tb_bandgap_ase.raw; stop it first (Simulation > Stop)`.
4. In a terminal: `/usr/bin/grep -n 'run_for_current' /tmp/Xschem.log.5` (the file your
   Command window's title names) prints one line, `# refused: ase::ui::run_for_current`.
5. To leave: as in Look G8.
(Typed in the user's form for the campaign's refusal only: the session log of Look G8's
rehearsal, kept as `p2/logs/g8_keep_1366_session.log`, holds `#! ase: a campaign of this
session is running, …` and under it `# refused: ase::ui::run_for_current`. The refusal
during a plain run is in the suite's rows L2 and L3.)

### Confirm G10 (issue 2124): a run key held down on a busy editor says its sentence once

What it does now: a key that is held down repeats, and each repeat is a press. On a busy
editor (a campaign, `Re-run Point`, the editor in the middle of something) a press that
comes less than one second after the last one says nothing more and writes no line: a
held key says its sentence once. It follows from the brief of the card ("no flood from a
held key"); the price: two separate presses within one second say one sentence.
Other options: every repeat says its line (as the key does today during a run, when the
editor is not busy); a longer or shorter time. To undo: the block that reads
`xschem get semaphore` in `ase::ui::run_for_current`.
Steps: those of Look G8, step 6, with the key held down for two seconds: the Command
window gets one line (two, when the key is held longer than the server's repeat pause
lets a gap of a second pass).

### Open G11 (issue 2122): a schematic window that is minimized

Today, before and after this issue: with the schematic window minimized and another
window of xschem the editor's current one (the Waveforms window), a run started in the
ASE-L window puts the schematic window back on the screen, in front, with the keyboard
(issue 0616's rule: a window that went missing is brought back, so that nobody hunts for
it). By reading and by row W6m7 of `test_ase_window`; not typed.
Measured by the second reader (its `p3.tcl`, rows `minimized-*`, the same before and after
this round): the schematic window comes back on the screen ABOVE the ASE-L window, and the
keyboard ends on the schematic window's frame, where no key of the sheet arrives; so still
3 s after the run's end; the deck is made. The card you chose says "the run leaves the windows as they are"; for a window that
is on the screen that is built. For a minimized one I built nothing: it is the other
sensible reading.
Options: `back` (as built: a minimized schematic window is put back on the screen) /
`leave` (it stays minimized; the netlist is made from it all the same; one line in
`ase::ui::raise_window_entry`).
Steps: as in Look G8 to step 2; minimize the schematic window; step 3: say whether the
schematic window should have stayed minimized.

### Open G12 (issue 2122): Netlist > `Recreate` and Export for Optimizer

Today, before and after this issue: Netlist > `Recreate` (and `Display`), Simulation >
`Export for Optimizer…` and the convergence aid's highlight, pressed in the ASE-L window
while the Waveforms window was the last one the editor was on, bring the schematic window
in front of the ASE-L window and put the keyboard on its frame, for the same reason a run
did. The card names a run, so only the three doors that start one are changed.
Options: `as-is` (built) / `stay` for Recreate, Display and Export for Optimizer too (one
word at each door; the highlight stays as it is: it shows something on the sheet).
Steps: as in Look G8 to step 2; click the ASE-L window; Simulation > Netlist > `Recreate`:
the schematic window comes in front.

### Open G13 (NOT built; older rule, met where two benches' runs end together): a Waveforms window that comes up under a resting pointer takes the next key

What it does now: two benches open as two tabs, each with its ASE-L session; both runs
end at about the same time and both Waveforms windows come up. The keyboard is given back
to the sheet (issue 2121), but if the second Waveforms window came up under the pointer,
which never moved, the next key typed is that window's (the rule that a key belongs to the
plot the pointer is in): on the sheet nothing happens, the run key starts nothing and
says nothing. Before the round the keyboard was in a Waveforms window at that point.
Measured by a probe on the suites' fixture (finding F6), not typed in your form.
Rule: `G13`. Options:
- `as-now`: a key belongs to the plot the pointer is in, also when the plot came to the
  pointer. Nothing to build.
- `until-moved`: a Waveforms window that came up under a pointer that did not move takes
  no key until the pointer moves; the sheet that has the keyboard takes it. A change in
  `wviewer::key_door` or in the step that makes the Waveforms window the editor's current
  one at a run's end (issue 2081's rule): about an hour with its rows, in item P's file.
- `leave`: you decide later; nothing is built and the entry stays open.

### Open G14 (issue 2122, Open 4): the tab in view after a run started in the ASE-L window

What it does now: with tabs and another sheet's tab in view, Simulation > `Netlist and
Run` (also `Run Campaign`, `Re-run Point`) pressed in the ASE-L window makes the netlist
from the design, and behind the ASE-L window the schematic window's tab changes to the
design's and stays so after the run. A key or a menu entry of the schematic window acts
on the tab in view, which is then the design's; you find another tab than you left.
Before this round the same change was made with the window raised in front, so you saw it
happen.
Rule: `G14`. Options:
- `put-back`: when the door's work ends, the tab that was in view is back, and the editor
  with it: at Netlist and Run once the simulator is started; at Run Campaign and Re-run
  Point only at their END, because the editor is busy until then (while a campaign runs
  the design's tab is in view). It was built and measured, then taken out again because of
  one row of an older suite: row W6m2 of `test_ase_window` checks that a run makes the
  design the editor's sheet, and it reads that after the run has ended, because the row
  waits for the run; nobody was asked where the editor should stand after the run. With
  this option that row reads it when the netlist is made. The cut is ready in
  `p2/putback_cut/` (the patch on `src/ase_window.tcl` as it stood then, the suite with
  its rows, the quiz question, the issue's text). It does NOT replace what is built for
  separate windows or a detached tab (card Confirm G15): while a campaign runs the design
  would be the editor's sheet behind the window in front.
- `as-built`: the design's tab stays in view; issue 2122's Limits line stands.
- `leave`: you decide later; nothing more is built and the entry stays open.
Steps (run as typed off screen at 1366x768 in the last pass, `p2/logs/g14_tab_1366.txt`):
1. and 2. as in Look G8 (the four terminal lines; Tools > `Launch ASE-L`; Session > `Load
   State`, `ngspice_state1`, `OK`).
3. Click ` + ` at the end of the schematic window's tab row: a new, empty tab opens
   (`untitled-1.sch`) and is the tab in view.
4. Click the ASE-L window's title bar and pick Simulation > `Netlist and Run` in it.
5. Look at the schematic window's tab row: the tab in view is `tb_bandgap.sch` now, not
   the empty tab you left in view, and it stays so after the run's end (then no tab of
   the row carries the mark, read by the tabs' colour: the Waveforms window is the
   editor's current one after the plot). Say which tab it should show.
6. To leave: as Look G8's step 7.

### Confirm G15 (issue 2122, Open 5): with separate windows, or a tab taken out into its own window, the design's window still comes in front

What it does now: if your sheets stand in more than one window (View > `Tabbed interface`
off, or a tab taken out with the tab row's `Detach to window`), a run started in the ASE-L
window (Netlist and Run, Run Campaign, Re-run Point) brings the design's window in front
with the keyboard, as before this round. The keyboard is on that window's frame: click the
sheet before you type a key there. With tabs alone, also with the Waveforms window beside
the schematic window, the windows stay as they are (your card `keep`).
Why: an edit must never land on a sheet behind the one in view. Left where it was, the
design's window was the one the editor works on while another sheet's window stood in
front of it, and Edit > `Delete` in THAT window's menu bar took the design's devices off
behind it (measured at the three doors and while a campaign's first point ran; Edit >
`Undo` gave them back).
Rule: `G15`. Options:
- `ok`: as built.
- `ask me`: you want the windows left as they are there too. That needs card Open G14's
  `put-back` and a second measure for the time a campaign runs; I come back with both.
Steps: not typed in your form (measured by rows W1 and W2 of the suite, the tab taken out
by the editor's own command, `xschem new_schematic detach`, on a second sheet's tab).

### Defect O5 (NOT built; where two earlier issues meet, reached by the key since issue 2124): where the Command window stands after a refusal said during a campaign differs from press to press

Seen in the user's form off screen at 1366x768, the run key pressed on the sheet during a
campaign's first point, 0.9 s after the press: in the first run the Command window was in
front of all windows; in the second the Campaign form was in front of all and the Command
window was not above the schematic window. The sentence was the Command window's last
line and stood over the ASE-L window's status bar both times, and the keyboard stayed on
the sheet. The code that decides it is older than this issue and the same for the menu
entry Tools > `Netlist and Run (ASE-L)`: the refusal brings the Command window forward
(issue 2068) and, at idle, puts the Campaign form back above the windows it raised so that
`Stop` can be pressed (issue 1946, `ase::ui::camp_front_later`); which of the two is done
last was not the same in two runs. Row D2 of the 2124 suite holds the sentence and the
keyboard, and only tells the windows' places in its `say:` line. Not measured: how often, the menu
entry in the user's form, 1920x1080 (where the form does not cover the Command window).
Options: `leave` / `order`: the Command window's raise of a refusal said during a campaign
is made after the form's way back (not sized: two timers of two issues).
Steps: those of Look G8, step 6, several times.

### Delegated G6 (part 1's card; one sentence more)

Measured in this part: with the keyboard in the `Temp` entry and a run started in the
ASE-L window, `5` typed after the 27 during the run and no Return, the session's
temperature is 275 after the end of the run (`MEASURE G6` in the 2122 suite's log). The
`keep` road does not cure it. Before issue 2122 the START of such a run took the keyboard
out of the entry; now it stays there, so the case is reached without a second click into
the entry. The second reader measured the same by the same steps (the entry reads 275,
the session 27 during the run and 275 after its end): the deck of the run under way was
made at 27, the NEXT run's deck carries 275, typed and in view but never confirmed. The
options and the sizing of part 1's card stand.

## COMMON.md point 76: what was searched before a choice was built

- `bash tests/headless/owed.sh show` (read only; saved in `p2/logs/owed_show.txt`),
  searched for: the run key, a replay, the session log, the action log, `window …
  activated`, `untitled.sch`, the design window, raise and keyboard. Found and read:
  `rule 1764` (seven builder's choices of the run key, "skipped while busy" among them),
  `rule 1939` ("the run key silent during a point"), `rule 1619` (the replay door: menu
  wording, the current session or a fresh one), `rule 1369` (raise, do not activate: the
  Results Display Window), `rule 1370_ase_prefix`, `viewer_mirror_state_keys`,
  `viewer_read_only_still_reachable`. The cards `say` and `comment` are the user's own
  answers of 9 December on the parts of 1764 and 1939 they touch. None covers the choices
  I had to make (the one-second rule, the comment's word, a minimized window, Recreate):
  those are cards, and where two behaviours were sensible the narrower one is built.
  `rule 1369`, `viewer_mirror_state_keys` and `viewer_read_only_still_reachable` are not
  answered and nothing of them is built.
- The Open lists of issues 2068 (Open 2 is the card `say`; Open 3, a Command window the
  user minimized, is not built), 2081, 2121 (Open 2, 3 and 5 stand), 2080 (Open 1, the
  activation lines at a run's end, is not answered: issue 2123 changes the NAME in the
  line of the Waveforms window, not whether a line is said), 2013, 1939, 1764, 0616.
- `/usr/bin/grep -rln` under `doc/claude/issues` for `leave … for me` and `THE RULING IS
  STILL THE USER'S`: none of the files found is about a run door, the run key, the
  session log's lines or the Command window's activation line.

## Lessons for `doc/claude/TEST_LESSONS.md` (not written there: several items meet in that file)

- **After the plot of a run the editor stands on the Waveforms window.** A suite that
  loads a sheet (`xschem load`) after a run that plotted loads it INTO the Waveforms
  window unless it first goes to the schematic window (`xschem new_schematic switch`).
  The bench is then "on the current window's stack" there, no door takes its step into
  the design, and rows about that step pass for the wrong reason. Print the editor's
  current window in the row's `say:` line.
- **A window's first activation line is said while the window is being made**, before the
  code that made it has entered it in its own records. A row about what a window is
  called must read the lines said during the making (row V0), not only a later
  activation. It was found by the rehearsal in the user's form, not by the suite.
- **A run that is not held can start and end between two polls**: a row that waits for
  "a run is under way" holds the stand-in first, or counts the decks the simulator was
  handed.
- **A line a proc writes later than its press** (after an `after idle`) is written outside
  every scope the press was made in: the dedup flag of the menu's wrapper and the
  replay's `-suppress` scope have ended by then. Ask them at the press and carry the
  answer with the queued work.

## About my own runs

- Every start behind the guard (`p2/run1.sh`, `p2/rs.sh`, the rehearsal's `typed.sh`),
  one process tree at a time, `nice -n 15 ionice -c 3`, a private Xvfb with openbox. Two
  serial builds (`p2/logs/make1.log`, `make2.log`: no warning).
- No `kill`, no run stopped early, no run that stood at a box. No sub-agent.
- One fault of my suite, not of the product: the first run of the 2122 suite loaded the
  bench into the Waveforms window (its row A1 stood on that window after a plot), so the
  step into the design was never taken and four rows were green for the wrong reason;
  the say-line `the editor's current window {.x1.drw}` showed it. Row A1 now makes its
  loads in the schematic window.
- The guard's waits: 15 waits, 1500 s in all (25 minutes;
  `p2/logs/waited.txt`, summed by `p2/mkwaits.sh`): the load stood at 14 or more while
  other trees ran, the longest wait between 03:18 and 03:28. The two rehearsals' starts
  waited for nothing.
- **Time** (every figure from `date`): started 02:41:29; the last run ended 04:09; the
  papers were closed at 04:09. The limit of 120 minutes plus the waits was 05:06.
- One background chain of mine was stopped with TaskStop (task `bxmo7f0fi`) while it
  stood at the guard, before anything of it had started: its first line named a probe by
  a path that was not absolute. Started again as `p2/chain4.sh`.
- Written outside `/home/analog/g11g` and `/home/analog/gbs15/R11/G/`: nothing by my
  hand. By the product, as at every start: the suites' throwaway homes under `/tmp`
  (removed by their launcher) and, in the two rehearsals in the user's form, a session
  log `/tmp/Xschem.log.<n>` each (the file the Command window's title names; the second
  is kept as `p2/logs/g8_keep_1366_session.log`). The first rehearsal's printout was
  overwritten by the second (one file name).

## Repair pass 1

After the second reading (`/home/analog/gbs15/driver/verify11_G2.md`) and its rulings
(`/home/analog/gbs15/R11/rulings11_G2.md`, R1 to R8). Started 05:14:57 on 10 December
(from `date`). The sections above are brought up to this pass where they said something
that no longer holds (the table of names at the top, issue 2122's states, "What changed
that nobody asked for", the cards); this section says what the pass did. **The last pass
changed three things this section describes** (the floor's condition under R1, the gate's
condition under R2, the started flag under R3): `## Last pass` says what is in the tree,
and `### R7` below is brought up to it.

### R1: the FLOOR is built, not the put-back; the put-back is a ready cut

**The put-back was built first and measured.** The step into the design noted where the
editor was (`ase::ui::step_note`, in `ase::ui::route_design`, only for the mode `stay`
and only when the step moved the editor) and each of the three doors put it back when its
own work ended (`ase::ui::step_back`, hung on every way out of the door by an unset trace
of a local variable; the tab in front through `ase::ui::annot_front_back`, issue 2080's
helper): 21 statements in 26 lines of Tcl. On it: rows P1 to P4 (tabs, another sheet's tab
in view, each door: at 1.5 s into the run and 3 s after the end the tab in front, the tab
row's mark and the editor's tab are the ones of before the door; Ctrl+a typed on the sheet
acts on that sheet), P5 (the design's tab in view: nothing noted, nothing put back) and W1
(`tabbed_interface 0`, the second reader's road: Edit > Select all and Edit > Delete in
the menu bar of the window in front act on the sheet in front, the bench behind keeps its
3 instances) were green, and red on the Tcl of before the pass (S2122-1's turned reading,
P1 to P4, W1; P5 is a guard). The four suites of this part and
`test_run_keyboard_stays_2121` (30 checks) were green on the display arm with it
(`p2/putback_cut/chain7_putback.out`).

**By which proc the end of a run finds the design** (asked by the ruling): the plot goes
by the session's key (`ase::ui::auto_plot`); the annotation of the sheet is
`ase::ui::annot_refresh_after_run`, which asks `ase::ui::annot_design_win` for the
design's window by the key (through `xschem windows`), borrows that window, and puts the
tab in front and the editor back (`ase::ui::annot_front_back`). Driven with the put-back
(row P2 of the cut: with the other sheet's tab in view the refresh ran on the design's tab
`.drw`, the plot came, the other sheet stayed in view).

**Then the stop rule's second arm was met.** `test_ase_window`, row **W6m2** ("the run
still made the design the current schematic": `xschem get schname` read after `ase::wait`
of the run, so after the run's end, with a decoy sheet the editor's own before the door)
went red: 1 FAILED (391 passed), because the editor was back on the decoy
(`p2/putback_cut/chain7_putback.out`). That is "a suite of the run family that goes red
because the editor is no longer on the design at the run's end", so the put-back is NOT
in the tree. My reading of the row, for whoever decides: it is issue 0616's fence of the
very state the ruling replaces, not a piece of the run's end that needs the editor on the
design (the other 391 rows, the plot and the annotation were green). Turning a fence of
an earlier issue is not mine: card Open G14, with the cut ready in `p2/putback_cut/`
(`putback_ase_window.patch` on the shipped `src/ase_window.tcl`, the suite with its rows,
the quiz question and issue 2122's text as they were with it).

**The floor, built**: one condition in `ase::ui::route_design` (the three doors' own lines
are as before the pass): with `tabbed_interface` 0 the mode `stay` is taken as `ifhidden`,
so the design's window comes in front with the keyboard as on part 1's commit and the
window in front is the editor's. Rows, in the 2122 suite:
- **W1** (separate windows, the second reader's road `Gv/p2/p1b.tcl`, row `B-menu`): the
  other sheet's window in front of the bench's, Netlist and Run pressed in the ASE-L
  window, the run held: 1 deck from the bench, the schematic window in front is the
  editor's own, Edit > `Select all` in ITS menu bar selects on the sheet in front and
  nothing on the sheet behind. Green; RED on the Tcl of before the pass (arm `pre`: this
  copy's binary, `src/ase_window.tcl` as the second reader kept it in
  `Gv/p2/join/ours_src_ase_window.tcl`): the window in front was the other sheet's, and
  its Select all selected on the bench behind.
- **T1** (tabs, the other sheet's tab in view, the same door): a guard that pins what
  holds with tabs: the deck from the bench, the keyboard in the ASE-L window, the design's
  tab in view with the mark, Ctrl+a typed on the sheet selects the 3 things of the sheet
  in view. Green on both builds.
- Not built as rows: Run Campaign and Re-run Point with separate windows (the same line
  of `ase::ui::route_design` serves the three doors; by reading); a second bench's session
  beside (the second reader drove it: each door made its own bench's deck).
With separate windows the keyboard ends on the frame of the design's window, where no key
of the sheet arrives until a click, as on part 1's commit: the floor gives up issue 2122
in that mode (its Limits say so).

### R2: built

`key_chord_answers_busy()` takes the pointer's context and answers for the ONE row
`dispatch_input_action()` will take (its own lookup: `find_binding()` for the context,
else the context-independent row); the call in `handle_key_press()` hands it the context
the dispatch computes two lines below. One serial build (`p2/logs/make3.log`, no warning).
Row **B4** of the 2124 suite, both arms (the second reader's `rebind`): with
`xschem bind key 117 0 graph ase.netlist_and_run idle`, `u` on a busy sheet is passed over
(instances 0 stay 0) and on the idle sheet it is Edit > Undo (3). Green. RED before this
pass by the second reader's measurement (`Gv/p2/logs/p4-after.log`: 0 -> 3 on the busy
sheet); I could not run it red myself: the binary of before the pass was replaced by the
build. On part 1's binary the row is green (no gate there).

### R3: built

Ten lines added or changed, four taken out (a first form with a helper proc was over the
ruling's bound and was cut down). `ase::ui::do_run` notes `ase::ui::simstarted` once
`ase::run` has answered (the simulator was started), before `ase::ui::run_started`;
`ase::ui::run_for_window` clears it before the door and writes the live line when it is
set, whatever was raised after. The work takes its press's line out of the queue in its
first statements and hands it to `ase::ui::run_key_logged` (which now takes the line as
its second argument and no longer reads the queue) at each way out, so work that ends by
an error
before its verdict leaves nothing for the next press, and two presses whose work runs one
inside the other each write their own line (the gap the first receipt named is closed).
Rows of the 2125 suite, with `--logdir`, each error made by a stand-in of the suite:
- **L7**: a stand-in for `ase::ui::run_started` that does its work and then raises: the
  run is under way, the log holds the LIVE line and no comment, the error is still raised.
- **L8**: a stand-in for `ase::ui::last_used` that raises: 0 lines left in the queue, no
  line written, the error is still raised.
Both green; both RED on the Tcl of before the pass (`# refused:` for the run that ran; 1
line left in the queue).

### R4: cards

Open G11, G12, G13, Defect O5 and Delegated G6 are not built. Open G11 carries the second
reader's measurement (the minimized window comes back ABOVE the ASE-L window, the keyboard
on its frame, before and after the round). Delegated G6: one sentence more (the reader's
steps are mine; the deck of the run under way was made at 27, the next run's carries 275).
New: **Open G14** (the tab in view after the door: put back, or as built).

### R6: the look card and the papers

- Card Look G8, step 6: the card no longer asks for Escape and says what the selection is
  for. Run again as typed at 1366x768 (`p2/logs/g8_pass1_1366.txt`): every step shows what
  it says (the keyboard in the ASE-L window during the run and after it; the campaign's
  sentence once at the run key, the Command window in front of all, the keyboard on the
  sheet; Ctrl+a selects 45 things). Escape left the 45 selected during the campaign and
  also when typed on the sheet after its end: not looked into (one run, a generated key).
- The C function of the new key is `xschem_cmds_g()` (the table at the top).
- "What changed that nobody asked for": points 7, 8 and 9 are new.
- Issue 2123's Limits already held the line about the schematic window's own first line
  (`window 3 activated: untitled.sch`, said before its sheet is loaded); it stands.
- The second reader's read of `owed.sh show` printed no line with 1764 or 1939: both
  entries are in my saved copy `p2/logs/owed_show.txt` (`1764 (a RULING)`, `1939 (a
  RULING)`); the script wants `bash` (under `sh` it stops with `Bad substitution`).

### R7: for the join (item P is committed in `/home/analog/g11p` as `98fb01cc6`)

- By hand: `tests/run_regression.tcl`, the two lists (both items add lines before
  `"headless/test_no_untitled_litter"`): keep both sets. Everything else merged without a
  conflict in the second reader's trial (`Gv/p2/join/`), made BEFORE this pass; this pass
  touched `src/ase_window.tcl` (`ase::ui::route_design`, `ase::ui::do_run`,
  `ase::ui::run_for_window`, `ase::ui::run_key_logged`),
  `src/callback.c`, `src/startup_quiz_bank.tcl`, three suites and three issue files; item
  P touches none of these procs (the reader's list), so the trial's answer should stand,
  but it was not run again.
- **A merged `ase::ui::run_for_window` must keep**: `variable runlines` and `set mine
  [lindex $runlines 0] ; set runlines [lrange $runlines 1 end]` as its first statements;
  `ase::ui::run_key_logged 0 $mine` at every way out before the door (four today);
  `set ase_run_started 0` before the call of `ase::ui::do_run` (a variable of THIS
  frame: the door sets it by `upvar 1`, so the call must stay a direct one from this
  proc) and `ase::ui::run_key_logged [expr {$ase_run_started || (!$rc && $r eq {1})}]
  $mine` after it, before the error is raised again.
- **A merged `ase::ui::do_run` must keep**: `ase::ui::route_design $key stay`; a bare
  `return` on every way out before the simulator is started; `if {[info level] > 1} {
  upvar 1 ase_run_started started ; set started 1 }` between the call of `ase::run` and
  `ase::ui::run_started`; `return 1` last; part 1's `catch {ase::ui::temp_take $key}`
  before the deck.
- **A merged `ase::ui::route_design` must keep** the floor's line before the call of
  `ase::ui::design_window`: `if {$how eq {stay} &&
  [ase::ui::sheets_in_more_than_one_window]} { set how ifhidden }`, and the proc
  `ase::ui::sheets_in_more_than_one_window` right after it (it calls `xschem windows`
  and `wviewer::token_for_canvas`, both under `catch`; nothing of item P's is changed).
- **The C hunk** (`src/callback.c`, item E's file): the two static functions
  `key_chord_carries_run(int code, int mods)` and `key_chord_answers_busy(int code, int
  mods, int ctx)` above `key_chord_is_idle_only()`, and the ONE condition of
  `handle_key_press()` quoted whole in `## Join`. `src/scheduler.c`: the one arm
  `actionlog_suppress` of `xschem_cmds_g()`.
- The put-back is NOT in the tree, so no proc of item P or of part 1 calls it or is called
  from it. If it is taken later (card Open G14): it calls `ase::ui::annot_front_back`
  (issue 2080's, not item P's) and `xschem new_schematic switch`; it is called from
  `ase::ui::route_design` (the note) and from `ase::ui::do_run`, `ase::ui::camp_run` and
  `ase::ui::campres_rerun` (one line each, after the step); part 1's `ase::ui::kbd_back`
  and item P's `ase::ui::auto_plot` are neither called nor changed by it, and
  `test_run_keyboard_stays_2121` was green with it.

### What was run after the pass

Through the tree's launcher, as before (`p2/chain7.sh`; private Xvfb 1920x1080, openbox),
after the last change of the pass. The first six suites on the three arms; the others are
the fences the pass can reach and ruling R5's list, once on the display arm.

| suite | `--nogui` | display | `--logdir` | seconds on the display arm |
|---|---|---|---|---|
| `test_run_from_session_keeps_windows_2122` | 1 (+1 skip line) | 9 | 9 | 23 s |
| `test_ciw_names_waveforms_window_2123` | 1 (+1 skip line) | 5 | 5 | 4 s |
| `test_run_key_answers_busy_2124` | 4 (+1 skip line) | 8 | 8 | 19 s |
| `test_run_key_log_line_2125` | 1 (+1 skip line) | 1 (+1 skip line) | 9 | 2 s |
| `test_ase_campaign_1462` | not run | 177 | not run |  |
| `test_ase_campaign_axis_any_name_2055` | not run | 12 | not run |  |
| `test_ase_campaign_form_and_close_1966` | not run | 25 | not run |  |
| `test_ase_campaign_form_follows_1940` | not run | 44 | not run |  |
| `test_ase_campaign_meas_meaning_2056` | not run | 32 | not run |  |
| `test_ase_campaign_nostart_ase_once_2058` | not run | 6 | not run |  |
| `test_ase_campaign_point_folder_sentence_2057` | not run | 10 | not run |  |
| `test_ase_campaign_relative_include_1929` | not run | 38 | not run |  |
| `test_ase_campaign_says_why_1947` | not run | 17 | not run |  |
| `test_ase_campaign_supply_line_1967` | not run | 11 | not run |  |
| `test_ase_campaign_tick_needs_axis_1928` | not run | 10 | not run |  |
| `test_ase_campres_above_form_after_point_2087` | not run | 12 | not run |  |
| `test_ase_campres_other_window_after_campaign_2088` | not run | 14 | not run |  |
| `test_ase_conv_gui_1460` | not run | 105 | not run |  |
| `test_ase_core` | not run | 696 | not run |  |
| `test_ase_netlist_refused_in_edited_block_1937` | not run | 25 | not run |  |
| `test_ase_number_readers_1941` | not run | 59 | not run |  |
| `test_ase_plot_outputs` | not run | 295 | not run |  |
| `test_ase_real_sim_1920` | not run | 93 | not run |  |
| `test_ase_recreate_own_window_1933` | not run | 10 (+1 skip line) | not run |  |
| `test_ase_rerun_point_bench_words_2018` | not run | 15 | not run |  |
| `test_ase_rerun_point_empty_folder_2016` | not run | 12 | not run |  |
| `test_ase_rerun_point_keeps_rows_2017` | not run | 9 | not run |  |
| `test_ase_results_box_over_dialog_2069` | not run | 14 | not run |  |
| `test_ase_run_campaign_checks_1932` | not run | 25 | not run |  |
| `test_ase_run_writes_and_deletes_1968` | not run | 30 | not run |  |
| `test_ase_simchoice_1395` | 31 | not run | not run |  |
| `test_ase_way_home_three_doors_1983` | not run | 20 | not run |  |
| `test_ase_way_home_words_come_down_2090` | not run | 16 | not run |  |
| `test_ase_wheel_over_dropdown_1934` | not run | 9 | not run |  |
| `test_ase_window` | 72 | 392 | 392 | 16 s |
| `test_calc_pick` | not run | 177 | not run |  |
| `test_edited_sheets_say_it_1950` | not run | 33 | not run |  |
| `test_home_isolation` | 123 | not run | not run |  |
| `test_issue_stamp` | 102 | not run | not run |  |
| `test_netlist_keeps_selection_1923` | not run | 159 | not run |  |
| `test_netlist_unworked_line_said_1989` | not run | 26 | not run |  |
| `test_no_untitled_litter` | 21 (+1 skip line) | not run | not run |  |
| `test_one_level_netlist_says_it_2094` | not run | 25 | not run |  |
| `test_registered_banner_1626` | 10 | not run | not run |  |
| `test_run_keyboard_stays_2121` | 3 (+1 skip line) | 30 | 30 | 93 s |
| `test_startup_quiz` | 580 | 665 | not run |  |
| `test_walks_leave_window_1916` | not run | 212 | not run |  |
| `test_wave_ac_axes` | not run | 67 | not run |  |
| `test_wave_empty_strip_and_undo_1945` | not run | 70 | not run |  |
| `test_wave_modes` | not run | 489 | not run |  |

Not green: none.

- **Red on the build before this pass** (arm `pre` of `p2/run1.sh`: this copy's binary with
  `src/ase_window.tcl` as it stood before the pass): `…_2122` W1 (T1 is a guard, green on
  both); `…_2125` with `--logdir`: Q1 (the row hands the proc the line as a second argument, which the older proc does not take), L7 and L8. `…_2124` B4: red before the pass by the
  second reader's run (`Gv/p2/logs/p4-after.log`), not by mine (the binary of before the
  pass was replaced by the build).
- **One red of mine in this pass, repaired**: `test_startup_quiz` row A15 on `--nogui`: the
  proof of `run-key-says-when-busy` quoted the old signature and call of
  `key_chord_answers_busy()`. Both lines corrected; green on the display arm in the same
  chain and with `--nogui` after it.
- **Ruling R5's list**: `p2/r5_list.txt`, 38 suites: every suite of `tests/headless/`
  that names `ase::ui::do_run`, `ase::ui::camp_run`, `campres_rerun` or
  `notify_window_active`, or is called `test_ase_run_campaign_checks_1932`,
  `test_ase_rerun_point_*`, `test_ase_campaign_*`, `test_calc_pick`, `test_wave_modes`,
  less the ones my table had. **All 38 green on the display arm** (the table), so no red is to be compared with part 1's commit. One skip line (`test_ase_recreate_own_window_1933`, rows H1 H2: they are the no-display arm's).
- **Not run in this pass**: the family of the first table on `--nogui` and `--logdir`
  again (only the six suites above ran on the three arms after the pass); ruling R5's
  list on `--nogui` and `--logdir`; the suites that only call `wviewer::open` (the ruling
  leaves them out); the whole regression; anything on the user's own X server; the suites
  at 1366x768 after the pass (the rehearsal ran there).
- **Rows not built that ruling R1 names**: the three doors with tabs "back on the tab of
  before" (they belong to the put-back: rows P1 to P4 of the cut); Run Campaign and Re-run
  Point with separate windows; a second bench's session beside.
- **Chains stopped with TaskStop** (my own background tasks, nothing else): the first run
  of `p2/chain7.sh` when row W6m2 went red on the put-back (the stop rule), and its second
  run when ruling R3's code was cut down to its bound; each was started again from its
  beginning on the changed code. No `kill`.
- **Time** (every figure from `date`): the pass started 05:14:57; the last run ended
  06:02:09; the papers were closed at 06:02. The guard made me wait 4 times, 240 s
  in all (the last three lines of `p2/logs/waited.txt`, and 60 s before the rehearsal, in
  `G/logs/waited.txt`).
- **`git status --short`**: 19 lines before the pass and 19 after it (no file added or
  removed in the tree: the pass changed files that were already listed).

## Last pass

After the closing reading (`/home/analog/gbs15/driver/verify11_G2c.md`) and its rulings
(`/home/analog/gbs15/R11/rulings11_G2c.md`, L1 to L6). Started 07:07:14 on 10 December
(from `date`). Where this section and `## Repair pass 1` differ, this one says what is in
the tree; the table of names at the top, the states, `## Join` and `### R7` are brought up
to it.

### L1: the floor asks the windows, not the setting

`ase::ui::sheets_in_more_than_one_window` (new, no argument, reads no setting): of the
schematic windows `xschem windows` lists, the ones that are not a Waveforms window
(`wviewer::token_for_canvas` answers nothing for them) are asked for the toplevel they
stand in (`winfo toplevel`; a path with no Tk window of its own, a tab, stands in the main
window); it answers 1 when that is more than one toplevel. `ase::ui::route_design` takes
the mode `stay` as `ifhidden` when it answers 1; the setting is no longer read there. So
separate windows, a tab taken out with `Detach to window` (tabs still on) and the design
itself taken out are one case: the design's window comes in front with the keyboard and
the window in front is the editor's.

Rows of the 2122 suite (display arm; each door pressed in the session's own windows, the
other sheet's window in front of the bench's; the readings are taken in the menu bar of
the schematic window in front: Edit > `Select all`, Edit > `Delete`, then Edit > `Undo`):
- **W2** (new: tabs on, the other sheet's tab taken out by `xschem new_schematic detach`,
  the closing reader's road `Gv/p2c/q1.tcl` with `PROBE_MODE=detach`): at Netlist and Run
  with the run held, at Run Campaign DURING its first point and after its end, at Re-run
  Point after its end: the window in front is the editor's own, the two entries act on
  the sheet in front, the sheet behind keeps its things. GREEN
  (`logs/l1-…2122-disp.log`). RED on the Tcl of before this pass (arm `pre`: this copy's
  binary, `src/ase_window.tcl` as it stood at 07:07; `logs/l2-…2122-pre.log`): at every
  one of those moments the editor was not on the window in front and both entries acted
  on the bench behind.
- **W1** (separate windows) now reads Edit > `Delete` and the two other doors too. GREEN.
  On the Tcl of before this pass its doors are green as well (the setting's test held
  there); the row is red there only because it also reads the new proc's answer.
- **T1** (tabs, every sheet in the one window) stays green, and so do **S2122-1 to
  S2122-4**: in their fixture the Waveforms window is a toplevel of its own beside the
  schematic window, and they read the ASE-L window above the schematic window with the
  keyboard in it, so they are the rows that would go red if the Waveforms window counted.
  W2 and W1 also print the proc's answer (1) next to the setting (1 and 0).

Not driven: the design's own tab taken out (the same answer of the proc, by reading); a
second bench's session beside.

### L2: the pointer's context is asked only for a chord that carries the run key's action

`key_chord_carries_run()` (new, static, above `key_chord_answers_busy()`): 1 when some row
of the chord, in any context, has the action `ase.netlist_and_run`. In `handle_key_press()`
it stands in front of the call that computes the context, so `waves_selected()` (through
`current_input_ctx()`) no longer runs on a busy editor for any other chord. One serial
build (`logs/make4.log`: rc 0, no warning). Row **B5** of the 2124 suite (display arm; the
closing reader's `gate-side-effect`, `Gv/p2c/q3.tcl`): the sheet's cursor set to `watch`,
`d` typed on the busy sheet, the cursor is still `watch`. GREEN. RED before this pass by
the reader's run (`Gv/p2c/logs/q3-after.log`); I could not run it red myself: the binary
of before the pass was replaced by the build. B4 (`rebind`) and B1 to B3, D1 to D4 green.

### L3: built (the started flag belongs to the call)

Five lines. `ase::ui::run_for_window` sets a variable of its own frame, `ase_run_started`,
to 0 before its call of `ase::ui::do_run`; `ase::ui::do_run` sets it to 1 in ITS CALLER's
frame (`upvar 1`, skipped when it has no caller's frame) once `ase::run` has answered. The
session-wide variable `ase::ui::simstarted` is gone. Row **L9** of the 2125 suite (with
`--logdir`; the reader's step 4 of `Gv/p2c/q4.tcl`): a stand-in for `ase::ui::temp_take`
presses the session window's Netlist and Run once inside the key's work; that door starts
the run, one deck, and the key's own line is the comment of a refused press. GREEN; RED on
the Tcl of before this pass (`logs/l2-…2125-prelogdir.log`: a live line for the key).

### L4: the papers

Card Open G14 rewritten (what row W6m2 checks in the user's words; the two sentences the
ruling names are out; the put-back's limit while a campaign runs stands under its option;
its steps name the entry and the sheet). Card **Confirm G15** is new (separate windows or
a tab taken out). The comments of the code and of the suites and the four issue files
name no pass and no folder outside the tree. `## Join` and `### R7` say the gate and the
flag as they are now.

### L5: rows

- **L0** (new, with `--logdir`): `ase::ui::run_for_window` called twice with no press
  before it: the queue stays empty and the log gains no line, live or comment. Q1 (both
  arms, no log) keeps its reading of the queue.
- **L7** now reads which error came back (the stand-in's own text), not only that one did.
- B4 and T1 are as they were.

### What was run after the last pass

Through the tree's launcher, as before (`p2/chain11.sh`; private Xvfb 1920x1080, openbox),
after the last change of the code. The six suites on the three arms, the quiz on two, the
fences the pass can reach on `--nogui`.

| suite | `--nogui` | display | `--logdir` | seconds on the display arm |
|---|---|---|---|---|
| `test_run_from_session_keeps_windows_2122` | 1 (+1 skip line) | 10 | 10 | 40 s |
| `test_ciw_names_waveforms_window_2123` | 1 (+1 skip line) | 5 | 5 | 4 s |
| `test_run_key_answers_busy_2124` | 4 (+2 skip lines) | 9 | 9 | 19 s |
| `test_run_key_log_line_2125` | 1 (+1 skip line) | 1 (+1 skip line) | 11 | 2 s |
| `test_ase_window` | 72 | 392 | 392 | 15 s |
| `test_home_isolation` | 123 | not run | not run |  |
| `test_issue_stamp` | 102 | not run | not run |  |
| `test_no_untitled_litter` | 21 (+1 skip line) | not run | not run |  |
| `test_registered_banner_1626` | 10 | not run | not run |  |
| `test_run_keyboard_stays_2121` | 3 (+1 skip line) | 30 | 30 | 92 s |
| `test_startup_quiz` | 580 | 665 | not run |  |

Not green: none.

- **Red on the Tcl of before this pass** (arm `pre` of `p2/run1.sh`: this copy's binary,
  the one built in this pass, with `src/ase_window.tcl` as it stood at 07:07, kept as
  `p2/pre2_ase_window.tcl`): `…_2122` W2 (at every door and moment the editor was not on
  the window in front and its Edit entries acted on the bench behind) and W1 (its doors
  green; red only through the reading of the proc that is not there), 8 passed; `…_2125`
  with `--logdir`: L9 alone, 10 passed. `…_2124` B5: red before this pass by the closing
  reader's run (`Gv/p2c/logs/q3-after.log`), not by mine (the binary of before the pass
  was replaced by the build).
- **One line of mine corrected before it was run**: the proof of the quiz question
  `run-key-says-when-busy` quoted the call as it stood before ruling L2's guard; it now
  quotes the guard's line. The quiz ran after the correction, on both arms.
- **The build**: one serial `make` behind the guard (`p2/logs/make4.log`): rc 0, no
  warning; the binary is newer than `src/callback.c`.
- **Card Open G14's steps as typed** (the user's four terminal lines, off screen at
  1366x768, part 1's `G/reh/typed.sh` with `p2/sc/g14.tcl`): run, exit 0, nothing new or
  changed in the tree (`p2/logs/g14_tab_1366.txt`). After ` + ` the new tab
  `untitled-1.sch` is in view; 1.5 s into the run started in the ASE-L window the tab in
  view is `tb_bandgap.sch` with the mark, the keyboard is in the ASE-L window and that
  window is above the schematic window; after the run's end the sheet shown is still
  `tb_bandgap.sch`, the keyboard still in the ASE-L window. **The first form of step 3
  did not run as typed**: File > `Open selected schematic in new window` on the block
  `x1` stood until the run's `timeout` (300 s, exit 124; by reading, the question of
  `already_open_beside_ask`, which the script did not read or answer), and it would have
  put the design on the new tab's own stack. The card's step is the tab row's ` + ` now.
- **Seen beside the item in that run, not looked into** (finding F8, no card built): after
  the run's end no tab of the row carried the mark (read by the tabs' background
  colour); the editor's current window is the Waveforms window then (the plot). Not
  compared with part 1's commit or with the code before the round; one run.
- **After the comment of the new proc lost two clauses that no row reads** (no statement
  changed): `…_2122` once more on the display arm, 10 checks (`logs/times-y.txt`); the
  display run of the quiz and the rehearsal also loaded that file.
- **Not run in this pass**: the family and ruling R5's list of repair pass 1 (the six
  suites above are the ones on the three arms; the pass changed two procs of the run's
  step into the design, one line of `ase::ui::do_run`, two of `ase::ui::run_for_window`
  and the key gate, and `test_ase_window` and `test_run_keyboard_stays_2121` are the
  family's suites that drive those); the closing reader's probes themselves (their roads
  are rows W2, B5 and L9 of the suites; the driver runs the probes); card Confirm G15's
  steps in the user's form; the whole regression; anything on the user's own X server.
- **Rows not built**: the design's own tab taken out into a window; a second bench's
  session beside the doors of rows W1 and W2.
- **Time** (every figure from `date`): the pass started 07:07:14; the last run ended 07:36:45;
  the papers were closed at 07:37. The guard made me
  wait 3 times, 240 s in all (the last three lines of
  `p2/logs/waited.txt`).
- **`git status --short`**: 19 lines before the pass and 19 after it (no file added or
  removed in the tree).
