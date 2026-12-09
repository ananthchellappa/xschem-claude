# R10-U: the tab in front: the busy mark is taken off the window that got it (issue 2078); the status label is painted from the incoming tab's record (issue 2079); the end of a run leaves the tab in view (issue 2080) and goes back to the window the pointer is in (issue 2081)

Builder of item U, tenth round. Read and planned on 2026-12-08 from 19:36 (no run before the
file `GO`); built on 2026-12-09 from 01:19 to 02:16 MST, first cut, no second reader yet (waits on load:
420 seconds). Copy
`/home/analog/g10u` (a linked worktree, HEAD detached at `70c93099c`), not committed. Cards:
`new-tab-made-while-a-keys-dialog-waits-leaves-the-first-tab-dead` -> `own` (issue 2078),
`status-line-is-not-painted-from-the-tabs-record-at-a-tab-switch` -> `repaint` (2079),
`run-that-ends-well-takes-the-tab-in-view-away-with-a-gesture-left-in-it` -> `back` (2080),
`pointer-resting-in-the-sheet-is-not-followed-after-the-end-of-a-run` -> `back` (2081). All
four issue numbers are used. A repair pass followed on 9 December from 03:00 (the second
reader's findings F1 and F2, both HIGH and older: a form answered after another tab came in
front): its section `## Repair pass` is at the end, and the issue files, the cards and the
join section say the state after it. A last pass followed from 08:11 (the closing read's two
HIGH: a hole of the repair pass in the global property's form, and the instance's form): its
section `## Last pass` is the last one of this file and is the last state. Probes and logs: `/home/analog/gbs15/R10/U/` (`logs/` the suites,
`reh/` the user's form, `sc/` the scripts, `p1/xschem` the binary before the change).

## Procs and C functions changed or added (full names)

(The first cut's list. The repair pass's additions are listed at the head of `## Repair
pass`: `window_form_elsewhere()`, `form_other_tab_say`, `edit_symbol_property()`,
`text_line_legacy`, `update_schematic_header`, `cellview_edit_item`, and one more change in
each of the forms below.)

- `src/xinit.c`, added: `window_ctx_alive()`, `window_mark_lower()`, `window_mark_put()`.
  Changed (one line each, `statusmsg_front_paint();`): `switch_tab()`, `create_new_tab()`,
  `destroy_tab()`.
- `src/xschem.h`: the four declarations (`window_ctx_alive`, `window_mark_lower`,
  `window_mark_put`, `statusmsg_front_paint`).
- `src/callback.c`, changed: `callback()` (the local `marked`; the two lowerings at its end),
  `handle_key_press()` (the branches that take the count off and put it back: Alt-e, Alt-E,
  Ctrl-h, Alt-i, Alt-I, Alt-o, Ctrl-o, Ctrl-Shift-O, Ctrl-t, Ctrl-Shift-T, Ctrl-w, Ctrl-Tab
  and its three siblings, Ctrl-Right, Ctrl-Left), `handle_button_release()` (the two launcher
  branches), `context_menu_action()`, and one comment in `dispatch_input_action()` (no code).
- `src/actions.c`, changed: `place_text()`.
- `src/editprop.c`, changed: `edit_rect_property()`, `edit_line_property()`,
  `edit_wire_property()`, `edit_arc_property()`, `edit_polygon_property()`,
  `edit_text_property()`, `change_elem_order()`, `edit_property()`.
- `src/scheduler.c`, added: `statusmsg_front_paint()`. Changed: the arms `place_symbol` and
  `place_text` of `xschem_cmds_p()`.
- `src/xschem.tcl`, changed (two lines each: `xschem wait_mark` / `xschem wait_unmark` in
  place of `xschem set semaphore` +1 / -1): `inutile`, `attach_labels_to_inst`, `ask_save`,
  `edit_vi_prop`, `edit_vi_netlist_prop`, `reset_colors`, `change_color`, `edit_prop_legacy`,
  `editdata`, `input_line`.
- `src/alt2_toggle_view.tcl`, changed: `alt2::unbusy_for` (and the comment over it).
- `src/wave_viewer.tcl`, changed: `wviewer::leave_ctx` (one condition).
- `src/ase_window.tcl`, added: `ase::ui::annot_front_back`, `ase::ui::back_to_pointer_win`.
  Changed: `ase::ui::annot_refresh_after_run`, `ase::ui::run_finished` (one line, after the
  line that schedules `ase::ui::annot_refresh_idle`).
- `src/startup_quiz_bank.tcl`: four questions (`key-mark-own-window`, topic `Busy windows`;
  `status-line-follows-tab`, topic `Status line`; `run-end-keeps-tab-in-view` and
  `run-end-back-to-pointer-window`, topic `The end of a run`).
- New suites, registered in `dcases` alone, before `test_no_untitled_litter` (display-only:
  every row needs tabs, the label or a pointer): `tests/headless/test_key_mark_own_window_2078.tcl`,
  `test_status_label_follows_tab_2079.tcl`, `test_run_end_keeps_tab_in_view_2080.tcl`,
  `test_run_end_back_to_pointer_window_2081.tcl`.
- Changed suite: `tests/headless/test_netlist_lacks_said_at_run_end_2011.tcl`, row T1c (it
  held "a run that ends well brings the design's tab in front", which card 2080 changes).

## What is built

### "Today", measured first (COMMON.md, point 24)

On the Before tree `/home/analog/gopw` (the same commit, built), spelled
`env -u DISPLAY AUDIT_DISPLAY=private XSCHEM=/home/analog/gopw/src/xschem nice -n 15 ionice -c 3 tests/headless/run_suites.sh <suite>`
from `/home/analog/g10u` (the Before binary with its own Tcl), and in the user's form with
`TREE=/home/analog/gopw` (`reh/start.sh`):

- **2078, as the card says.** Suite: with Shift+B's dialog waiting and a new tab made, the
  first tab's count stays 1 and the new tab's is 0; with the form of `t` 2 and -1; with
  `Ask Save` 1 and -1. Then Ctrl-e leaves the level at 1, a click selects nothing, Delete
  takes nothing, and the other tab does not come forward. In the user's form, the ` + ` of
  the tab row inside `bandgap` made editable with Shift+B's dialog open
  (`reh/logs/t2c_plus_gopw.txt`): see "The user's form" below.
- **2079, as the card says.** Suite: after a click on the other tab the label still reads
  the line of the tab that was left, at every door.
- **2080, as the card says.** User's form at 1366x768 (`reh/logs/u80_gopw.txt`): `Netlist and
  Run`, a new tab with `test_res.sch`, `w`; 3 s after the end the tab in view is `.drw` (the
  design's), the editor is on the Waveforms window; back on the other tab the wire is still
  armed.
- **2081: the card's "Today" is true where the pointer really is over the sheet, and was
  measured where it was not.** User's form at 1920x1080 with the pointer on a place of the
  sheet that no other window covers (`reh/logs/f1e_gopw_1920.txt`): 6 s after the end the
  editor is on `.x1.drw` (the Waveforms window) and the status line reads `mouse = 440 20 -
  selected: 0 path: .` at each of three moves. At 1366x768 (`reh/logs/f1d_g10u.txt`,
  `f1e_g10u.txt`) NO place of the sheet is free in the saved arrangement: the session window,
  the Simulation Log and the Waveforms window cover it, and the pointer of the ninth round's
  trial (canvas 320 220) was over the session window during the run and over the Waveforms
  window at its end. A pointer that is in the Waveforms window is followed there; the trial's
  moves were events handed to a covered canvas. So the cure is built for the case that is
  real: the pointer over a part of the sheet that shows (Findings, F2).

### Issue 2078: the cause and the change

`callback()` raised the count of the current window at its start and lowered it at its end on
whatever was current THEN; the branches of `handle_key_press()` that open or switch a tab took
the count off the window and put it back on whatever was current after their command; the
forms that wait inside a command (`place_text()`, the `edit_*_property()` functions, the two
arms of `xschem_cmds_p()`, `context_menu_action()`, ten Tcl procs) did `++ ... --` the same
way. Now each notes the context (`marked` in `callback()`, `own` elsewhere) and writes there
through `window_mark_lower()` / `window_mark_put()`, which first ask `window_ctx_alive()` (the
pointer is compared with the contexts that exist; it is not read). The Tcl procs take the
token of issue 1963 (`xschem wait_mark`), which already had that rule.

Two procs were built on the old rule and had to follow, or the new rule would have left a
window marked: `alt2::unbusy_for` (it raised the count on the window in front "so that the
key's end takes it off there"; now it puts the count back only when the window in front is
still the key's) and `wviewer::leave_ctx` (it gave the borrowed count to the window that was
current when the way back was refused; now only when the way back landed).

### Issue 2079

`statusmsg_front_paint()` paints `<top_path>.statusbar.1` from `xctx->statusmsg_text`, through
a Tcl variable (a line with a brace is painted as it is). Called in `switch_tab()` (a switch
that draws), `create_new_tab()` and `destroy_tab()`, each time before
`statusmsg_owed_show()`. Neither the record nor its hold is written.

### Issue 2080

`ase::ui::annot_refresh_after_run` reads `xschem get drw_front_win` before the borrow;
`ase::ui::annot_front_back` puts that tab back in front (a drawing switch) when the window
shows another tab after the refresh and the way back to the editor's window would not bring
it. Nothing is given up in that tab.

### Issue 2081

`ase::ui::run_finished` schedules `ase::ui::back_to_pointer_win` after the plot and the
annotation's refresh (a run that ended well). It acts only when the editor is on a Waveforms
window (`xschem get wave_viewer`) and the pointer is over a schematic canvas
(`winfo containing`); then `xschem callback_key_window <canvas>` makes the sheet that canvas
shows current, by the engine's rule for a key typed in a window (issue 1720).

### Rows, and how each was seen red

All reds were taken on the Before tree with the spelling above, display arm, and taken again
with the suites' last text (logs `logs/red_<suite>_gui.txt` the first time, `logs/red3_*` the
last; `logs/red_test_status_label_follows_tab_2079_gui.txt` for 2079, whose text did not
change); the greens on this copy (`logs/fin_*`, `logs/last_*`).

| suite | red on the Before tree | green before too (guards) |
|---|---|---|
| `test_key_mark_own_window_2078` (10 checks) | K1b `{0 1}`, K1c `{.drw 1 0 0 0 .drw}`, K2, K3, K6 (the same shape), K4 (`2 1 -1 CANNOT-SWITCH`), K5 (`1 1 -1 CANNOT-SWITCH`), K8 (`{0 1} {0 0 0}`: the window of its own stays marked and takes no click) | K1 (the setup), K7 (a marked tab closed while its dialog waits) |
| `test_status_label_follows_tab_2079` (7) | L1 to L6 | L7 (a switch that does not draw leaves the label) |
| `test_run_end_keeps_tab_in_view_2080` (7) | V1 (`{.x2.drw .drw}`: the design's tab in view) | V1b (the label: before, nothing painted it at a switch, so it kept the other tab's line; it guards the join of 2079 with 2080), V2 (the wire was never lost), V3 to V6 (as before) |
| `test_run_end_back_to_pointer_window_2081` (8) | P1 (the editor stays on `.x1.drw`), P1b (`{0 0 0}`: the label reads no move), P2 (`{.x1.drw 0} -1`), P7 (the pointer in a second schematic window: the editor stays on the Waveforms window) | P3 to P6 (as before: the pointer in no sheet, in the Waveforms window, a failed run, the editor on a schematic window of its own) |
| `test_netlist_lacks_said_at_run_end_2011`, row T1c (rewritten from "the design's tab comes in front" to the chosen behaviour) | T1c, alone of the suite's 15 (`logs/red_t1c_2011_gui.txt`: the tab in front is the design's and the label reads the design's line) | the other 14 rows |

### The user's form (their start line on a scratch workarea in a throwaway HOME, a copy of their settings, the Tip of the day on, the simulator a copy at 2 threads)

`reh/start.sh` (the start line through the tree's `gated_xschem.sh` on a private display with
openbox; `ROOT=wa`: a scratch copy of `sky130A` inside the throwaway HOME) and `reh/typed.sh`
(a card's terminal lines verbatim). One start per line of this list.

- **The look's doors pressed again** (the look's own probe `/home/analog/gbs15/R9/N/sc/t2c.tcl`,
  1920x1080: `V4` deleted, Ctrl-x into `x1`, Ctrl-2, Shift+B, the door, the dialog's
  `Cancel`, the first tab, Ctrl-e, the other tab; logs `reh/logs/t2c_<door>.txt`, line
  `VERDICT`): Ctrl-Shift-O, the ` + `, File > `Open recent`, File > `Create new window/tab`,
  File > `Open most recent`, File > `Open selected schematic in new window`: in all six the
  first tab reads `level=0 ; busy mark=0` after Ctrl-e (the look read `level=1 ; busy mark=1`),
  the title is `tb_bandgap.sch*` (the edit above the block is reached), and the other tab
  comes forward at a click.
- **The form of `t` with Ctrl-Shift-O** (`R9/N/sc/t2b.tcl`, `reh/logs/t2b_ctrlsho_t_block.txt`):
  `first tab ALIVE: before the tests busy mark=0 ; Ctrl-e level 1 -> 0 ; click selected {{V3}}
  ; Delete instances 25 -> 24 ; u -> 25`.
- **2080** at 1366x768 (`reh/logs/u80_g10u.txt`): 3 s after the end the tab in view is
  `.x2.drw` (`test_res.sch`), the label reads that tab's line, the wire is still armed.
- **2080 and 2081 together** at 1920x1080 (`reh/logs/u81_g10u_1920.txt`): the pointer rests on
  a free place of the new tab's sheet with a wire armed; 3 s after the end the editor is on
  `.x2.drw`, that tab is in view, a move reads `mouse = 590 -970 - selected: 0 w=590 h=-970`,
  and two clicks put the wire down (28 wires -> 29). Then the design's tab, then the other
  tab again: each comes forward with its own line.
- **2081** at 1920x1080 (`reh/logs/f1e_g10u_1920.txt`): at the run's end the step answers 1
  and the editor is on `.drw`; three moves read `mouse = 520 -890`, `530 -880`, `520 -870`.

The cards as typed at 1366x768: see `## Cards`.

### States beside the item that were tried

- **Two tabs**: every row. **A window of its own that is marked** while a tab is made: K8.
- **A tab closed while the mark is on**: K7 (nothing is written into the closed tab or into
  the one left).
- **A key inside a key** (Ctrl-Shift-O while Shift+B's dialog waits): K2.
- **The key's command ends with an error**: K6.
- **A form of the Tcl side with its own mark**: K5 (`Ask Save`).
- **Alt-2** (it lowers and raises the key's mark around its new tab):
  `test_alt2_new_tab_and_menu_keys_1981`, 41 checks, both arms.
- **A campaign's wait, a run that is waited for, `execute_wait`** with a sheet opened in
  another tab meanwhile: `test_wait_marks_same_window_1963`, 15 checks.
- **A walk of the hierarchy that holds its window** (issue 1924): `test_netlist_holds_window_1924`.
- **A key typed in another window, a window closed that is not the current one** (issue
  1720, the way `callback_key_window` works): `test_close_other_window_1720`, 137 checks.
- **The viewer's borrow from inside a key** (issue 0314): `test_wave_modes`, 489 checks, and
  `test_wave_tabs`.
- **A run ended while another tab is in front, the editor on a window of its own**: V1, T1c;
  **the editor on that tab itself**: V3; **the design in view**: V4; **the design in a window
  of its own**: V5; **no window holds the design**: V6.
- **A failed run, the pointer in no sheet, in the Waveforms window, the editor on another
  schematic window**: P3 to P6. **The pointer resting in a second schematic window**: P7.
- **Something in hand** at the moment the tab is turned away and back: a wire (V1, V2, P2,
  the user's form), a move in hand in the tab in view (row T1b of the 2011 suite, a failed
  run).
- **No display**: every suite of mine prints its `skip:` lines and `OVERALL: ok`; the procs
  ask Tk nothing there (`ase::ui::back_to_pointer_win` answers 0 before `winfo`).
- NOT tried: see Gaps.

### What changed that nobody asked for (against the Before tree)

1. A new tab shows an EMPTY status line until something is said in it (it showed the line of
   the tab before). Card 2079's words; card Confirm C2.
2. A tab that comes back shows its last line, which can be a pointer readout of minutes ago.
3. At the end of a run that ended well with another tab in view, the Command window says one
   line more (`window <n> activated: <cell>` for the tab that is put back). Confirm C3.
4. At the end of such a run the schematic window draws the design's sheet and then the tab in
   view (it drew the design's and stayed).
5. After a form of the Tcl side (`Ask Save`, `Input number` ...) the count is lowered through
   a token: `xschem get semaphore` reads the same numbers while the form is up.
6. `xschem get semaphore` in a new tab made while a key's form waits reads 0 after the form
   (it read -1 after the form of `t` and after `Ask Save`: rows K4 and K5 on the Before tree;
   the property forms by reading).

### Tip-of-the-day questions

Four, one per thing a designer notices: `key-mark-own-window` (a myth, false; topic `Busy
windows`, which held one), `status-line-follows-tab` (true; `Status line`, which held five:
it is at the cap of six now), `run-end-keeps-tab-in-view` (a myth, false) and
`run-end-back-to-pointer-window` (true), both under a new topic `The end of a run`. Two true
and two false. `echo 'puts [info complete [read [open src/startup_quiz_bank.tcl]]]' | tclsh`
says 1; `test_startup_quiz` passes on both arms.

### What was run (one suite at a time, `env -u DISPLAY AUDIT_DISPLAY=private nice -n 15 ionice -c 3 tests/headless/run_suites.sh [--nogui] <suite>`; the last state)

The load was read before every start (`sc/gate.sh`); above 14 it waited: 4 waits, 420 seconds in all (`logs/waited.txt`); every start was made at 14 or below.

| suite | display arm | without a display |
|---|---|---|
| `test_key_mark_own_window_2078` | ALL PASS (10 checks) | ALL PASS (0 checks), 8 `skip:` |
| `test_status_label_follows_tab_2079` | ALL PASS (7 checks) | ALL PASS (0 checks), 7 `skip:` |
| `test_run_end_keeps_tab_in_view_2080` | ALL PASS (7 checks) | ALL PASS (0 checks), 6 `skip:` |
| `test_run_end_back_to_pointer_window_2081` | ALL PASS (8 checks); three times in a row (`-n 3`): 3 of 3 | ALL PASS (0 checks), 7 `skip:` |
| `test_netlist_lacks_said_at_run_end_2011` (row T1c changed) | ALL PASS (15 checks) | ALL PASS (4 checks), 1 `skip:` line |
| `test_alt2_new_tab_and_menu_keys_1981` | ALL PASS (41 checks) | ALL PASS (6 checks) |
| `test_wait_marks_same_window_1963` | ALL PASS (15 checks) | ALL PASS (3 checks) |
| `test_close_other_window_1720` | ALL PASS (137 checks) | SKIP (display-only, `RESULT: SKIP (no X)`) |
| `test_more_sentences_in_status_line_1988` | ALL PASS | ALL PASS |
| `test_full_tab_row_can_be_reached_2001` | ALL PASS | ALL PASS |
| `test_close_window_restores_prev_tab` (not registered) | ALL PASS (4 checks) | NORESULT (older: item J's F3; the Before tree does the same by J's record) |
| `test_ase_run_key_1764` | ALL PASS (18 checks) | ALL PASS (4 checks) |
| `test_netlist_holds_window_1924` | ALL PASS (133 checks) | ALL PASS (17 checks) |
| `test_wave_tabs` | ALL PASS (174 checks) | ALL PASS (56 checks) |
| `test_annot_stale_0684` | ALL PASS (56 checks) | ALL PASS (56 checks) |
| `test_wave_modes` | ALL PASS (489 checks) | ALL PASS (212 checks) |
| `test_ase_window` | ALL PASS (392 checks) | ALL PASS (72 checks) |
| fences: `test_issue_stamp`, `test_home_isolation`, `test_startup_quiz`, `test_ase_saved_results_1705`, `test_registered_banner_1626`, `test_ase_simchoice_1395`, `test_fluid_capture_1817`, `test_wave_grid`, `test_suite_watchdog_1403`, `test_no_untitled_litter` | ALL PASS, each (102, 123, 590, 92, 10, 31, -, 768, 40, 21 checks) | ALL PASS, each (102, 123, 505, 79, 10, 31, -, 514, 40, 21 checks) |

The family's display-arm figures are of the run before the last rows K8 and P7 were added to
my own suites (`logs/fam1_summary.txt`); the 2011 and 1981 suites and the fences were run
again at the end (`logs/fin_summary.txt`). Once with the action log on
(`run_suites.sh --logdir`): `test_key_mark_own_window_2078` ALL PASS (10),
`test_run_end_keeps_tab_in_view_2080` ALL PASS (7), `test_run_end_back_to_pointer_window_2081`
ALL PASS (8) (`logs/last_summary.txt`).

**A repair of my own suite inside this cut.** The first run of the 2081 suite with the action
log on was RED in row P1 (`logs/fin_test_run_end_back_to_pointer_window_2081_logdir.txt`:
the editor was back on `.drw` BEFORE the run's end): the pointer the row had just put over
the sheet sent its Enter late, and the Enter took the editor back. The rows now ask until the
editor stays where they put it (`t_editor_on`, in the three suites that put the editor on one
window while the pointer rests over another: 2078 row K8, 2080, 2081). After it: green with
and without the log, 3 of 3 in a row; the reds were taken again on the Before tree with the
last text (2078: K1b K1c K2 K3 K4 K5 K6 K8; 2080: V1; 2081: P1 P1b P2 P7). The fences that
read suite text (`test_suite_watchdog_1403`, `test_registered_banner_1626`,
`test_home_isolation`, `test_ase_simchoice_1395`, `test_issue_stamp`) were run once more
after that edit: ALL PASS (`logs/fen2_summary.txt`).

Last of all, two small edits of suites and their runs: row T1c of the 2011 suite reads the
design tab's record by one look that does not show the tab (it polled before): display arm
ALL PASS (15 checks), without a display ALL PASS (4 checks), with the action log on ALL PASS
(15 checks) (`logs/t1c_summary.txt`, `logs/t1c_logdir.txt`); the 2081 suite leaves the
pointer in the screen's corner at its end: display arm ALL PASS (8 checks), without a
display 7 `skip:`, and the three text fences once more ALL PASS (`logs/end_summary.txt`).

**The other registered suites that end a run through `ase::ui::run_finished` or call the
annotation's refresh** (found by their text; the ground of What the driver must decide, 8),
once on the display arm with the action log on, as the regression's display lane runs them,
and once without a display: `test_ase_conv_gui_1460`, `test_ase_meas_1443`,
`test_ase_plot_difference_1727`, `test_ase_plot_outputs`, `test_ase_plot_row_cure_2023`,
`test_ase_replace_keeps_1765`, `test_edited_sheets_say_it_1950`,
`test_netlist_keeps_selection_1923`, `test_notice_in_log_and_status_field_1970`,
`test_run_says_stale_netlist_1969`, `test_walks_leave_window_1916`,
`test_wave_follow_at_reload_1987`, `test_wave_made_strip_x_2027`,
`test_wave_overlay_latest_1780`, `test_wave_reload_1766`: ALL PASS, all fifteen on both arms
(`logs/runend_summary.txt`). After the last edit of a quiz answer's wording
`test_startup_quiz` was run again: ALL PASS on both arms (`logs/quiz2_summary.txt`).

`tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10u`: `terminators: 2`, `hcases: 339 entries`, `dcases: 285 entries`, both ending at `test_no_untitled_litter`, no entry twice; `quiz: complete=1 questions=308`, no id twice.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

One slip of mine against COMMON.md point 57: the last step of the chain of user's-form runs
(the Before tree's door, `reh/logs/t2c_plus_gopw.txt`) was still running when I started the
last chain of suites; for about half a minute two process trees of mine ran side by side
(the load was about 10). Every other start was alone.

### Lessons for `doc/claude/TEST_LESSONS.md` (not written there: several items meet in that file)

- A click generated on an instance whose symbol is one pin box selects nothing; click a wire
  of the fixture (`sc/p_click.tcl`).
- A generated `<Motion>` on a canvas that another window covers is handed to that canvas all
  the same, while the pointer is in the other window: read `winfo containing [winfo
  pointerxy .]` before a row or a probe says "the pointer is in the sheet" (finding F2).
- A row that reads a proc new in the change is red on the Before tree by "invalid command
  name" alone; go through a door that exists in both trees (here `ase::ui::run_finished`).
- After a warp of the pointer onto a canvas, its Enter can arrive rounds of `update` later
  and take the editor to that canvas's window: a row that then puts the editor elsewhere
  asks until it stays (`t_editor_on`).

### Files changed (`git status --short`, the last state)

```
 M src/actions.c
 M src/alt2_toggle_view.tcl
 M src/ase_window.tcl
 M src/callback.c
 M src/editprop.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/wave_viewer.tcl
 M src/xinit.c
 M src/xschem.h
 M src/xschem.tcl
 M tests/headless/test_netlist_lacks_said_at_run_end_2011.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2078-the-busy-mark-of-a-key-is-taken-off-the-window-that-got-it.md
?? doc/claude/issues/2079-at-a-tab-switch-the-status-label-is-painted-from-the-record-of-the-tab-in-front.md
?? doc/claude/issues/2080-the-refresh-at-the-end-of-a-run-leaves-the-tab-in-view.md
?? doc/claude/issues/2081-after-the-plot-of-a-run-the-editor-goes-back-to-the-window-the-pointer-is-in.md
?? doc/claude/left_1915_batch/receipts/R10-U-fix.md
?? tests/headless/test_key_mark_own_window_2078.tcl
?? tests/headless/test_run_end_back_to_pointer_window_2081.tcl
?? tests/headless/test_run_end_keeps_tab_in_view_2080.tcl
?? tests/headless/test_status_label_follows_tab_2079.tcl
```

## Gaps I know of

- **Not driven**: the tabbed interface OFF (every door makes a window: the same functions,
  by reading); the user's bench at its top level with a dialog open (the look's doors and rows K1 to
  K6 start inside a block; K7 and K8 are on flat sheets); each door more than once in the user's form;
  a second ASE-L session window on the same bench at a run's end; (a campaign's point and
  `Re-run Point` do NOT end through `ase::ui::run_finished`: the first cut said they did,
  which was wrong; the pass's look by probe is in `## Repair pass`, R3); the context menu's mark with
  a tab made while the menu is up; the eight property forms of `src/editprop.c` each with a
  new tab (one shape, changed by one script; `Enter text` and `Ask Save` are the ones driven).
- **A property form CONFIRMED after another tab came in front**: not driven in the first
  cut; driven and cured in the repair pass (rows F1 to F13).
- **Eight copies of a new suite at once** (COMMON.md point 55) were not run: point 57 allows
  one process tree at a time. The rows poll with a bound and take their record when the
  press starts.
- **`--logdir`**: no row of mine reads the Command window. What the doors write to the
  action log was not looked at beyond the two suites run once with `--logdir` (see "What was
  run").
- The cards' steps were run off screen with generated events; the user's own X server and
  window manager were not used.
- **Suites that end a run with a Waveforms window open**: the family's and the fifteen named
  under "What was run" pass with the pointer where a fresh private display has it; none was
  run with the pointer left over the main canvas by a suite before it (What the driver must
  decide, 8).
- What the Command window says when the editor comes back to the sheet after a plot (issue
  2081 alone, no other tab) was not read; with another tab in view the lines are in
  `reh/logs/u81_g10u_1920.txt`.
- The redraws were not timed; "the design can be seen for an instant" (issue 2080, Limits)
  is by reading.

## Findings

### F1 (ranked LOW by me, HIGH by the second reader; older, on the item's path): a form confirmed after another tab came in front acted in the tab in front. CURED in the repair pass

The first cut drove only `Enter text` (`reh/logs/typed_O1.txt`: the text in hand in the new
tab, harmless) and read the property forms. The second reader drove them
(`/home/analog/gbs15/driver/verify10_U.md`, F1 and F2): the global property written into a
file just opened, a wire's and a text's form into the other tab's selection, and signal 11 at
`q` on a text. My ranking was wrong. Built in the repair pass (R1): the answer is dropped and
said. Rows F1 to F13; confirm card C5.

### F2 (LOW, a measurement): the ninth round's F1 at 1366x768 read a pointer that was over the Waveforms window

See "Today", 2081. The card's Today holds at 1920x1080 with the pointer over a part of the
sheet that shows. At 1366x768 with the saved window places nothing changes for the user,
with or without this item: the pointer is in another window there.

### F3 (LOW, older, beside the item): the Command window names the Waveforms window `untitled.sch`

At the end of a run: `window 5 activated: untitled.sch` (`reh/logs/u80_gopw.txt`, the same on
the Before tree). The Waveforms window's own title is right. Defect card O2.

### F4 (LOW, older, beside the item): a status line with a single brace is recorded and not painted

`xschem statusmsg -hold {a line with one brace}` writes the tab's record and leaves the label
as it was (`statusmsg()` hands the text to Tk between braces; the error goes to stderr). Seen
on the Before tree in row L6. The painting at a switch (mine) goes through a variable and
shows the record; the writer itself is every other item's ground and was left.

### F5 (ranked LOW by me, MEDIUM by the second reader; older; NOT built here: a join task): Ctrl-Shift-X under a dialog still asks in a box with no title

The card says of that box "either cure takes that box away". With the chosen cure it still
comes: inside `bandgap` made editable, `x8` selected, Shift+B's dialog up, Ctrl-Shift-X:
`Already open` (`OK`), a window is made, `hi_descend: cannot descend into x8 (busy)`, then the
box with an empty title, `tb_bandgap.sch: UNSAVED data: want to exit?` (`OK` pressed), the
window is gone; afterwards the first tab is alive (`reh/logs/t2_ctrl_sh_x_dialog.txt`, the
look's own probe on this build, 1920x1080). The way down refuses because the window in front
is busy with the dialog's command, which is right; what is left is the question about a
window that holds nothing. By the rulings (R2) nothing is built at that door here: it is item
T's (`open_sub_schematic`, `hi_descend_newwin`), and the join section names the task with
its row. Defect card O3; issue 2078, Open 2.

## What the driver must decide

1. **The four suites are in `dcases` alone** (display-only). Without a display each prints
   its `skip:` lines and `OVERALL: ok`. Both lists if you want the banner checked on the arm
   without a display too.
2. **Row T1c of `test_netlist_lacks_said_at_run_end_2011`** (the ninth round's suite) was
   rewritten to card 2080's behaviour; item R works on the same ground and may touch that
   suite.
3. **2081 is built narrower than the card's sentence**: only away from a Waveforms window
   (the brief: "several windows: as before"). Confirm C1.
4. **The mark was built wider than "the key"**: the forms that wait inside a command, in C
   and in Tcl, follow the same rule (the form of `t` and `Ask Save` left a dead tab by the
   same cause). Ten Tcl procs changed by two lines each; other items may have changed the
   same procs (`ask_save`, `input_line`): see `## Join with R, J, T and the others`.
5. **F1**: decided by the rulings (R1, DELEGATED) and built in the repair pass; its review
   card is Confirm C5.
6. **F2**: the card `pointer-resting-...`'s Today was partly a measurement's artefact; the
   look card U4 says where it can be seen.
7. **F5**: the box of Ctrl-Shift-X under a dialog is still there; the card promised it away.
   By the rulings (R2) it is a JOIN TASK at item T's door, written out in the join section.
8. **What could go red only in the whole regression.** `ase::ui::back_to_pointer_win` acts
   where the POINTER is. A suite that ends a run that ended well with a Waveforms window open,
   on a display where an earlier suite left the pointer over the main canvas, now finds the
   editor on the main window's sheet afterwards (and one `window <n> activated` line more in
   the Command window). The family's suites and fifteen more that end a run pass with the
   pointer where a fresh private display has it; my 2081 suite leaves the pointer in the screen's corner when it ends. A
   red of that kind is a pointer left by the suite before: park it there, as that suite does.
   (The second reader parked the pointer over the main canvas before ten of the eleven suites
   that end a run and name the viewer: no verdict moved.)

From the repair pass:

9. **R1's test compares the window's NUMBER, not the pointer the rulings name.** It reads the
   current context alone (`xctx->window_number`, never given twice), so the window the form
   was opened in is neither read nor written, as ruled, and a tab closed with another made
   at the same address is "another" too, which a pointer would miss. Say if the pointer is
   wanted instead.
10. **Beyond the nine forms**, by the rulings' rule for callers that write after a form
    ("the same rule there if it is a few lines each"): a pick of the context menu
    (`context_menu_action()`), the instance's properties in the editor
    (`edit_symbol_property()`, Shift+Q), and four Tcl procs that write by themselves
    (`text_line_legacy`, `update_schematic_header`, `input_line`, `cellview_edit_item`). The
    first is not a caller of one of the ten Tcl procs: say if it is to come out.
11. **F4 is not built** (a forget at the free is not three lines for marks held as pointers
    in C frames); it stays the Limits line of issue 2078.
12. **Named in Limits, not changed**: what follows `Ask Save`, `Input number` without a
    command and the `Attach labels` form (they hold the pointer and the keyboard: a hand
    cannot leave them), and a symbol chosen with another tab in front.
13. **`test_shape_draw_gate`** is registered for the arm without a display alone; run by me
    on the display arm (my list of "suites that open a form" was too wide) it waits on the
    form of `t` that nobody answers. Stopped by its pid; ALL PASS on its own arm. Older, not
    this item's (see `## Repair pass`, "What was run").
14. **From the last pass.** S2 is BUILT inside the stop rule (six lines of code in
    `src/property_form.tcl`). Left for you: the older overwrite of the form's `tctx::` values
    by a second `q` in the form's own tab (read while doing S1; not built, no card); defect
    card O4 (a script at the way up: `free(): invalid pointer`, older, no steps for a hand).

## Cards

Each card has the steps as the user types them: their start line, their keys (Delete; Ctrl-x
goes down into the selected block; Ctrl-e goes up; Shift+B opens `Text input`; `t` opens
`Enter text`; `w` begins a wire; `u` takes back; Ctrl-w closes a tab), menus by their labels.
The devices are the sources `V4` and `V5` and the block `x1` of `tb_bandgap`. EVERY CARD WORKS
IN A SCRATCH WORKAREA made in a second terminal: no file of the tree is edited or saved. A
card that simulates keeps the netlist and the results in that workarea (`--netlist_path`), so
nothing is written into `~/.xschem/simulations`. Every start line carries `--norecent` (the
scratch copy stays out of File > `Open recent`); xschem remembers the window's place
(`~/.xschem/geometry`), as after any start, and writes nothing else into `~/.xschem`.

HOW THE CARDS WERE RUN. As typed, off screen: the card's terminal lines, verbatim, by a shell in
a throwaway HOME (a copy of the user's settings and key set, the Tip of the day on), nothing
added to the start line (`reh/typed.sh`, after item J's; the lines in `reh/typed/lines_u.txt`
and `lines_u_sim.txt`; the steps pressed by `reh/sc/cu1.tcl`, `cu2.tcl`, `cu3.tcl`, `cu4.tcl`,
`cu5.tcl`, sourced from the HOME's `~/.xschem/colors`), one start per card and case, at
1366x768:

| card | log | on which build |
|---|---|---|
| U1 | `reh/logs/typed_U1.txt`; again `typed_U1p.txt` | the first cut; the pass |
| U2 (and C2, its first three steps) | `typed_U2.txt`; again `typed_U2p.txt` | the first cut; the pass |
| U3 | `typed_U3.txt`; `typed_C3.txt` | the first cut; the pass |
| C3 and O2 (one start: the Command window's last lines read after the run) | `typed_C3.txt` | the pass |
| U4 | `typed_U4.txt` at 1920x1080; `typed_U4_1366.txt` at 1366x768, the three windows dragged to the right first | the first cut; the pass |
| C4 | `typed_C4.txt` (its lines say "Shift+B's dialog" where the form is `Enter text`: a label of the step script) | the pass |
| C5, the global property | `typed_C5a.txt`; with the second `q` in it `typed_C5a2.txt` | the repair pass; the last pass |
| C6 | `typed_C6.txt` | the last pass |
| O4 | no steps for a hand (it says why) | |
| C5, a text | `typed_C5b.txt` | the pass |
| O3 | NOT as typed: at 1920x1080 with the look's own probe (`reh/logs/t2_ctrl_sh_x_dialog.txt`) | the first cut |
| C1 | no steps for a hand (it says why) | |

Each log ends with what the run left: no recent list, `~/.xschem/geometry` alone newer in the
settings, `~/.xschem/simulations` empty (the cards that simulate left their seven files in
`~/r10try_wa/nl`), the copy equal to the tree's, nothing new in the tree (`git status` of
`sky130A` empty, no autosave file, no `untitled` file at its root). At 1366x768 the schematic
window as the settings place it (1307x1040) is taller than the screen and its status line is
below the screen's edge (older; the ninth round's F1 of item X): where a card reads the
status line, make the window shorter first.

### Look U1 (issue 2078): a new tab made while a key's dialog waits no longer leaves the first tab dead

1. In a second terminal: `cd` to the root of the tree, then these three lines:
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. Click the source `V4` and press Delete: the title reads `tb_bandgap.sch*`.
3. Click the block `x1` and press Ctrl-x: the sheet is `bandgap.sch (read-only)`.
4. Edit > `Make Editable`.
5. With the pointer in the sheet press Shift+B: the dialog `Text input` comes.
6. Click the ` + ` at the right of the tab row: a new tab `untitled.sch` comes in front; the
   dialog is still up.
7. Press the dialog's `Cancel`.
8. Click the first tab (`bandgap.sch`), put the pointer in the sheet and press Ctrl-e. SEE:
   the bench comes, title `tb_bandgap.sch*`, with `V4` gone. (Before: nothing happened; no
   key and no click worked in that tab.)
9. Click `V5`, press Delete, press `u`: `V5` goes and comes back.
10. Click the tab `untitled.sch`, then the first tab again: each comes in front.
11. To leave: File > `Quit Xschem`, `No` at the box `Ask Save`. In the second terminal:
    `rm -r ~/r10try_wa`.

### Look U2 (issue 2079): the status line is the line of the tab in front

1. In a second terminal: `cd` to the root of the tree, then these three lines:
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`. If the status line (the bottom line of
   the schematic window) is below the screen's edge, make the window shorter.
2. Move the pointer in the sheet: the status line reads `mouse = <x> <y> - selected: 0 path: .`.
3. Take the pointer up to the tab row and click the ` + `. SEE: the status line is empty at
   once. (Before: it kept the `mouse = ...` line of the first tab until the pointer moved in
   the new sheet.)
4. With the pointer still on the tab row click the first tab (`tb_bandgap.sch`). SEE: the
   line reads that tab's `mouse = ...` again.
5. Click the tab `untitled.sch`: the line is empty again.
6. Press Ctrl-w (the tab `untitled.sch` closes): the line reads the first tab's `mouse = ...`.
7. To leave: File > `Quit Xschem` (`No` if a box asks). In the second terminal:
   `rm -r ~/r10try_wa`.

### Look U3 (issue 2080): the end of a run leaves the tab you work in in front, with the wire in hand

1. In a second terminal: `cd` to the root of the tree, then these three lines:
   `mkdir -p ~/r10try_wa/nl && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/nl`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`; in the session window Session > `Load State`, choose
   `ngspice_state1`, `OK`.
3. Simulation > `Netlist and Run`.
4. While the status reads `Status: Running`: in the schematic window click the ` + ` of the
   tab row (a tab `untitled-1.sch` comes), press `w` and click once in the sheet: a wire
   begins and follows the pointer.
5. Wait for `Status: Ready`. SEE: the schematic window still shows the tab `untitled-1.sch`
   (its title reads `untitled-1.sch`). (Before: it showed `tb_bandgap.sch`.)
6. Bring the pointer back into the sheet: the wire is still in hand. Click: it is put down.
7. Press Escape and click the tab `tb_bandgap.sch`: the design comes in front.
8. To leave: File > `Quit Xschem`, `No` at each box. In the second terminal:
   `rm -r ~/r10try_wa`.

### Look U4 (issue 2081): after the plot the status line follows a pointer that stayed in the sheet

This needs a place of the sheet that the session window, the Simulation Log and the Waveforms
window do not cover. With the windows where the settings place them there is one at 1920x1080
(at the top of the sheet, to the right of the session window and above the Simulation Log)
and none at 1366x768: there, step 3b drags three windows to the right first. A pointer that
ends up in one of those windows is followed there, as before.

1. In a second terminal: `cd` to the root of the tree, then these three lines:
   `mkdir -p ~/r10try_wa/nl && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/nl`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`; in the session window Session > `Load State`, choose
   `ngspice_state1`, `OK`.
3. Simulation > `Netlist and Run`.
   3b. On a small screen (1366x768): drag the session window, the Simulation Log and the
   Waveforms window to the right edge of the screen, so that the left top of the sheet shows.
4. Put the pointer on a place of the sheet that no other window covers and leave it there
   until the status reads `Status: Ready` and the plot is drawn.
5. Move the pointer a little, staying on that place, three times. SEE: the status line of
   the schematic window reads a new `mouse = <x> <y> - selected: 0 path: .` after each move.
   (Before: it stood still until the pointer left the sheet and came back.)
6. To leave: File > `Quit Xschem`, `No` at each box. In the second terminal:
   `rm -r ~/r10try_wa`.

### Confirm C1 (issue 2081): only away from a Waveforms window

Built: the editor goes back to the sheet under the pointer only when the plot left it on a
Waveforms window. An editor that is on another schematic window of its own when the run ends
stays there, as before. The alternative (the card's sentence taken whole): wherever the
editor is, it goes to the window the pointer is in. No steps for a hand: the state needs the
editor on one schematic window while the pointer rests in another, which a hand reaches only
by keys typed in one window with the pointer parked in the other; row P6 of
`test_run_end_back_to_pointer_window_2081` holds it. (The driver's ruling R4: it stands.)

### Confirm C2 (issue 2079): a new tab shows an empty status line

Built: the label is painted from the record of the tab that comes in front, and a tab that
has said nothing has an empty record. The alternative: a new tab keeps the line of the tab
before it until something is said.

1. In a second terminal: `cd` to the root of the tree, then these three lines:
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`. If the status line (the bottom line of
   the schematic window) is below the screen's edge, make the window shorter.
2. Move the pointer in the sheet: the status line reads `mouse = <x> <y> - selected: 0 path: .`.
3. Take the pointer up to the tab row and click the ` + `. SEE: the status line is empty.
4. To leave: File > `Quit Xschem` (`No` if a box asks). In the second terminal:
   `rm -r ~/r10try_wa`.

### Confirm C3 (issue 2080): one line more in the Command window

Built: at the end of a run that ended well with another tab in view, the Command window says
`window <n> activated: tb_bandgap.sch` (as before) and then `window <m> activated:
untitled-1.sch` for the tab that is put back (new). The alternative: the visit and the way
back say nothing.

1. In a second terminal: `cd` to the root of the tree, then these three lines:
   `mkdir -p ~/r10try_wa/nl && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/nl`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`; in the session window Session > `Load State`, choose
   `ngspice_state1`, `OK`.
3. Simulation > `Netlist and Run`. While the status reads `Status: Running`, click the ` + `
   of the tab row in the schematic window (a tab `untitled-1.sch` comes).
4. Wait for `Status: Ready`, then read the last lines of the Command window. SEE:
   `window 3 activated: tb_bandgap.sch`, then `window 6 activated: untitled-1.sch` (the tab
   that is put back: the new line), then `window 5 activated: untitled.sch` (the Waveforms
   window: Defect O2). The numbers are the windows' own and can differ.
5. To leave: File > `Quit Xschem`, `No` at each box. In the second terminal:
   `rm -r ~/r10try_wa`.

### Confirm C4 (issue 2078): the forms that wait follow the same rule as the key

Built: the mark of a form that waits inside a command (`Enter text`, the property forms,
`Ask Save`, `Input number` and their siblings) comes off the window that got it too; without
it the form of `t` and `Ask Save` left the first tab dead by the same cause.

1. In a second terminal: `cd` to the root of the tree, then these three lines:
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. Click the source `V4` and press Delete. Click the block `x1` and press Ctrl-x. Edit >
   `Make Editable`.
3. With the pointer in the sheet press `t`: the form `Enter text` comes.
4. Click the ` + ` at the right of the tab row (a new tab comes in front), then press the
   form's `Cancel`.
5. Click the first tab (`bandgap.sch`), put the pointer in the sheet and press Ctrl-e. SEE:
   the bench comes, title `tb_bandgap.sch*`. Click `V5`, Delete, `u`: `V5` goes and comes
   back. Click the other tab: it comes in front.
6. To leave: File > `Quit Xschem`, `No` at the box. In the second terminal:
   `rm -r ~/r10try_wa`.

### Confirm C5 (issue 2078, the repair pass; DELEGATED): a property form confirmed after another tab came in front changes nothing and says so

Built: the answer of the form is dropped and one sentence says it. Before: the form wrote
into the tab in front (the global property into a file just opened; a wire's or a text's form
into the selection there), and `q` on a text ended xschem when that tab held no text. The
alternative: the editor goes back to the form's tab and the change is made there.

**The global property.**

1. In a second terminal: `cd` to the root of the tree, then these three lines:
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. Click an empty place of the sheet and press Escape (nothing is selected). Properties >
   `Edit`: the form `Text input` comes with the bench's global property.
3. Type a line at the end of the form's text: `* typed for the bench`.
4. Click the ` + ` at the right of the tab row: a new tab `untitled.sch` comes in front; the
   form is still up. With the pointer in the new sheet press `q` once more: nothing shows
   (the form is up already).
5. Press the form's `OK`. SEE: the Command window says `Edit properties: nothing was changed,
   because another tab came in front while the form was open. Open the form again in its own
   tab.`, and the status line `Open the form again in its own tab: nothing was changed (Edit
   properties)`; neither tab's title carries a `*`. (Before: the typed line was the new
   tab's global property and that tab was marked edited.)
6. Click the first tab and choose Properties > `Edit` again: the form shows the property
   without the typed line. Press `Cancel`.
7. To leave: File > `Quit Xschem` (`No` if a box asks). In the second terminal:
   `rm -r ~/r10try_wa`.

**A text.**

1. In a second terminal: `cd` to the root of the tree, then these three lines:
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. Click the text `Bandgap voltage after offset compensation` and press `q`: the form `Enter
   text` comes.
3. Click the ` + ` at the right of the tab row (an empty tab comes in front), then press the
   form's `Cancel`. SEE: xschem goes on and nothing is said. (Before: xschem ended here.)
4. Click the first tab, click the same text, press `q`, replace the form's text by `typed in
   the wrong tab`, click the ` + `, press the form's `OK`. SEE: the Command window says `Edit text: nothing was
   changed, because another tab came in front while the form was open. Open the form again
   in its own tab.`; no tab's title carries a `*`; back on the first tab the text still reads
   `Bandgap voltage after offset compensation`.
5. To leave: File > `Quit Xschem` (`No` if a box asks). In the second terminal:
   `rm -r ~/r10try_wa`.

### Confirm C6 (issue 2078): the instance's form with another tab in front writes nothing, says so and stays up

Built: the form of a device or a block does not wait, so a click on another tab is taken
while it is up. Its `OK` then wrote the typed values into a device of the tab in front that
the form did not show. Now `OK` and `Apply` write nothing there, one sentence says so, and
the form stays up with what was typed; back in its own tab `OK` writes. The alternative: the
form closes itself when another tab comes in front.

1. In a second terminal: `cd` to the root of the tree, then these three lines:
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. Click the ` + ` at the right of the tab row: a new tab `untitled.sch` comes in front.
3. In the Command window type
   `xschem load sky130A/xschem_libs/sky130_tests_ase/test_res/schematic/test_res.sch`
   and press Return: the new tab shows `test_res.sch` (the copy's).
4. Click the first tab (`tb_bandgap.sch`), click the source `V4` and press `q`: the form
   `Edit Properties` comes and shows `V4`.
5. Click the second tab (`test_res.sch`): it comes in front; the form is still up and still
   shows `V4`.
6. In the form replace the text of the field `value` by `1.234` and press `OK`. SEE: the
   Command window says `Edit properties: nothing was changed, because another tab came in
   front while the form was open. Go back to the form's own tab and press OK there.`; the
   form is still up, showing `V4` with `1.234`; the title of `test_res.sch` carries no `*`.
   (Before: the form closed and a device of `test_res.sch` could take the value, or a box
   `Edit not applied` came.)
7. Click the first tab and press the form's `OK`. SEE: the form closes, `V4` reads `1.234`,
   the title reads `tb_bandgap.sch*`, and `test_res.sch` still carries no `*`.
8. To leave: File > `Quit Xschem`, `No` at each box. In the second terminal:
   `rm -r ~/r10try_wa`.

### Defect O4 (older, NOT built; no steps for a hand): at the way up from an edited block, a tab made by a script while `Ask Save` waits and then `Yes` end xschem

The box `Ask Save` of the way up (Ctrl-e in an edited block) holds the pointer and the
keyboard, so a hand cannot make a tab while it waits. A script can (a timer started before,
a line of a replayed log): then `Yes` ends xschem with `free(): invalid pointer`. The same
before this round. Not driven by me: the second reader's logs
`/home/analog/gbs15/R10/Uv/logs/q2L_pass_1.txt` and `q2L_before_1.txt` (and their `_2`).
Issue 2078's Limits name it.

### Defect O2 (older, NOT built; Findings F3): the Command window names the Waveforms window `untitled.sch`

1. In a second terminal: `cd` to the root of the tree, then these three lines:
   `mkdir -p ~/r10try_wa/nl && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/nl`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`; in the session window Session > `Load State`, choose
   `ngspice_state1`, `OK`.
3. Simulation > `Netlist and Run`; wait for `Status: Ready`.
4. Read the last lines of the Command window. SEE: `window 5 activated: untitled.sch`: that
   is the Waveforms window (its own title is right).
5. To leave: File > `Quit Xschem`, `No` at each box. In the second terminal:
   `rm -r ~/r10try_wa`.

### Defect O3 (older, NOT built here; Findings F5; the merge is to cure it): Ctrl-Shift-X inside a block while a dialog waits asks `UNSAVED data: want to exit?` in a box with no title

What is true on this build: the box still comes. The answer card told the user it would go;
with the chosen cure (the mark on its own window) it does not, and the first tab is alive
after it, as it was before. The box belongs to the door that makes the new tab or window
(`open_sub_schematic`, `hi_descend_newwin`), which item T rebuilt; the join of the round is
to make that door refuse first while a form waits in the window in front (the join section
writes the row out). Until then:

1. In a second terminal: `cd` to the root of the tree, then these three lines:
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. Click the source `V4` and press Delete. Click the block `x1` and press Ctrl-x. Edit >
   `Make Editable`.
3. Click the block `x8`. With the pointer in the sheet press Shift+B: the dialog `Text
   input` comes.
4. With the pointer in the sheet press Ctrl-Shift-X: a box `Already open` comes; press its
   `OK`. SEE: a second box with an empty title, `tb_bandgap.sch: UNSAVED data: want to
   exit?`, `OK` / `Cancel`; the Command window says `hi_descend: cannot descend into x8
   (busy)`. Press `OK`: the window that was made is gone.
5. Press the dialog's `Cancel`. The first tab works (Ctrl-e goes up to the bench).
6. To leave: File > `Quit Xschem`, `No` at the box. In the second terminal:
   `rm -r ~/r10try_wa`.
Run at 1920x1080 with the look's own probe (`reh/logs/t2_ctrl_sh_x_dialog.txt`), not as typed
at 1366x768.

## Join with R, J, T and the others

(Rewritten in the repair pass. Compared with the committed copies of A `8fe0da022`, B
`af019b234`, C `489ec7e0e`, E `604c8ea39`, G `c501921fa`, H `609fd30ad`, J `ba449ebe4`, T
`d64d625ad`, by the function names of their hunks. Their changes are not rebuilt here.)

What each change of mine must keep, per file, and the rows that would catch a wrong join.

### JOIN TASK: the door of the way down in a new tab or window refuses first while a form waits in the window in front

Not built in item U: it is item T's door (`open_sub_schematic`, `hi_descend_newwin`; both
begin with T's `newwin_refused_first`). The answer card
`new-tab-made-while-a-keys-dialog-waits-leaves-the-first-tab-dead` told the user that the
box with the empty title of Ctrl-Shift-X would go; on item U's build it still comes
(`reh/logs/t2_ctrl_sh_x_dialog.txt`). Steps for the join agent, on the merged tree:

1. The clause. At the head of `newwin_refused_first` (T's proc, `src/xschem.tcl`), before
   `newwin_foreign_refusal`: when `alt2::other_mark` answers 1 (issue 1981's test: a mark on
   the window in front that is not the key's own; it reads `::key_mark_win` for a key and the
   plain count for a menu), say the sentence Alt-2's refusal begins with, with the door's
   verb in place of `toggle view`
   (`Close the dialog of the command under way first, or let it end (<verb>)`), in the
   Command window (`ciw_echo ... error`) and the status line (`xschem::field_say`), and
   return 1. Nothing else: no window, no box, no selection dropped. `alt2::other_mark` is in
   `src/alt2_toggle_view.tcl`, which is loaded with the editor; guard the call with
   `[llength [info commands alt2::other_mark]]`.
2. The row, in T's suite of that door, `tests/headless/test_refusal_before_already_open_2075.tcl`
   (display arm; it needs a dialog that waits, as rows K of
   `tests/headless/test_key_mark_own_window_2078.tcl` have: copy `t_during_dialog` and
   `t_key`). Fixture: a sheet with a block that holds a block; go down into the first
   (`xschem descend`), select the inner block.
   a. `set w0 [xschem windows]`; `set s0 [xschem get semaphore]`.
   b. Arm `t_during_dialog` with the door: the key Ctrl-Shift-X as the canvas hands it over
      (`xschem callback .drw 2 300 300 88 0 0 5`), and in a second case the menu's command
      (`open_sub_schematic`); inside the door's script note `[wm stackorder .]` before and
      after, and the Command window's lines since (a stand-in for `ciw_echo` that calls the
      product's own and ends with `return`).
   c. Press Shift+B (`xschem callback .drw 2 300 300 66 0 0 1`): its dialog `Text input`
      waits, the door is pressed, the dialog is closed by the helper.
   d. Expect: `[xschem windows]` eq `$w0` (no window or tab made); no toplevel came between
      the two `wm stackorder .` readings (no `Already open`, no box with an empty title); the
      stand-in counted ONE line that holds `Close the dialog of the command under way first`;
      the first tab's count is `$s0` again; then Ctrl-e
      (`xschem callback .drw 2 300 300 101 0 0 4`) takes `[xschem get currsch]` to 0.
   e. RED before the clause, on item U's build and on T's: the box `<cell>: UNSAVED data:
      want to exit?` comes (a toplevel `.x1.__tk__messagebox` in `wm stackorder .`), and a
      window is made and destroyed.
3. Then card O3 of this receipt is run as typed and rewritten as a look card (the sentence
   in place of the box), and issue 2078's Open 2 is closed.

### `src/callback.c`

Item A changed `handle_key_press()` in five places (the branches of the keys `a` and `N`),
`leave_merge_for()` and `check_placement_preview_invariant()`; item C two lines in the
reload key's road of `handle_key_press()` (issue 2033: `was_readonly`,
`reload_keeps_readonly()`); item G `abort_shape_draw()`. None of their hunks is in a branch
of mine. To keep: in `callback()` the line `marked = xctx;` right after `xctx->semaphore++;`,
and at the end `window_mark_lower(marked);` twice (the second inside `if(redraw_only)`), NOT
`xctx->semaphore--`. In every branch of `handle_key_press()` and `handle_button_release()`
that notes the count: `Xschem_ctx *own = xctx;` at the block's start and
`window_mark_put(own, save);` (or `if(window_ctx_alive(own)) own->semaphore++;`) after the
command, never `xctx->semaphore = save;`. A join that keeps ONE old line makes a dead tab or a
tab left marked: rows K1b, K2, K3 of `test_key_mark_own_window_2078` (the key's end), K2 (the
branch of Ctrl-Shift-O), and rows B of `test_alt2_new_tab_and_menu_keys_1981`. A NEW branch of
another item that writes `xctx->semaphore = <saved>` after a command that can change the
window must be turned the same way. In `context_menu_action()`: `own_n` beside `own`, and
after `window_mark_lower(own);` the line with `window_form_elsewhere(own_n, ...)`: row F6.

### `src/xinit.c`

Item T changed the head of `create_new_tab()` and `create_new_window()` (issue 2075's test
before `Already open`). Mine: the four new functions before `window_wait_forget()`
(`window_ctx_alive()`, `window_mark_lower()`, `window_mark_put()`, `window_form_elsewhere()`);
`statusmsg_front_paint();` as the line before `statusmsg_owed_show();` in `switch_tab()` and
`destroy_tab()`, and inside `if(dr & 1)` after the draw in `create_new_tab()`. T's new
`switch_tab(window_count, wp, 1)` in `create_new_tab()` paints through `switch_tab()`. Rows L1
to L5 of `test_status_label_follows_tab_2079`; the owed line of issue 2011: rows T1a, T1c, T3
of the 2011 suite.

### `src/xschem.h`

Five `extern` lines beside `window_wait_mark` and `statusmsg_owed_show` (A, B, C, E, G, H and
T add lines elsewhere in that block).

### `src/scheduler.c`

A: `xschem_cmds_g/h/l/m/n`; B: `xschem_cmds_l/r`; C: `xschem_cmds_g/i/l/r/s`; E: `b/g`; G and H:
`run_core`, `xschem_cmds_a`; J: `xschem_cmds_g`; T: `xschem_cmds_b/e/l`. Mine:
`statusmsg_front_paint()` after `statusmsg_owed_show()` at the head of the file, and the arms
`place_symbol` and `place_text` of `xschem_cmds_p()` (`own`, `window_mark_lower(own)`). Nobody
else is in `xschem_cmds_p()`. Row F13 reaches `place_text()`; the arms are covered by the
reader's matrix and by reading.

### `src/actions.c`

A: `save()`, `saveas()`, `discard_backup_after_load()`, `go_back()`; B: `clear_schematic()` and
others; C: `save()`, `saveas()`, `discard_backup_after_load()`; G: the wire and pin functions;
T: `ask_new_file()`, `descend_schematic()`, `go_back()`, `copy_hierarchy_data()`. Mine: the
block around `tcleval("enter_text {text:} normal")` in `place_text()` (`own`, `own_n`, the
mark, `window_form_elsewhere()`). Rows K4 and F13.

**C's mark in `saveas()` nests with mine.** C raises a token around the Save as form
(`tok = window_wait_mark(); tcleval(name); ...; window_wait_unmark(tok);`) and lowers it on
the window the token was given for; its own test for "another window came in front" follows
(issue 2032). How the counts read while that form is up: asked through a key's road (`callback()`),
2 on the form's window (the key's and C's) and 0 elsewhere; asked from the menu
bar, 1 and 0. At the end C's unmark takes one off the form's window, and the key's end
(`window_mark_lower(marked)`, mine) the other, on the SAME window, whatever tab is in front:
0 and 0. Without my `callback()` the key's own lowering lands on the tab in front and the
form's window stays at 1 (the reader, task 1): the join must keep C's two lines in `saveas()`
as they are and my two `window_mark_lower(marked)` in `callback()`.

### `src/editprop.c`

Nobody else. In each of the eight functions: `own` and `own_n` noted before the form, the
mark lowered with `window_mark_lower(own)`, then the test with `window_form_elsewhere(own_n,
...)` BEFORE anything of the current window is read or written; in `edit_text_property()`
before the first `xctx->text[sel]` after the form (two places: the form, the editor); in
`edit_symbol_property()` in the editor's branch. Rows F1 to F5, F7, F10 to F12.

### `src/xschem.tcl`

A: `check_and_save`; B: `alert_`, `open_asks_above`, `open_carries_above`, the toolbar; C:
`ask_save` (with its new `ask_save_key` and `ask_save_key_up`), `ask_save_optional`,
`hierarchy_ask`, `hierarchy_carry_saves`, `hierarchy_carry_drops`, `save_readonly_clear`,
`save_write_failed_alert`; E: three
procs of the way down; J: `main_window_close`, `quit_xschem`, `quit_ask_all`, `quit_carry`,
`hierarchy_ask`, `box_asks_top`, `setup_tabbed_interface`; T: `open_sub_schematic`,
`hi_descend_newwin`, `load_refused_say`, `newwin_foreign_refusal`.

**`ask_save` is shared with item C: a textual conflict, two independent changes.** C (issue
2035) put `array unset ::ask_save_up` directly above the line that raised the count, which I
replace, and rewrote the key bindings further down (not my lines). The merged head of the
proc:

    proc ask_save { {ask {save file?}} {cancel 1}} {
      global wm_fix
      set tctx::rcode {}
      if { [winfo exists .dialog] } return
      array unset ::ask_save_up                    ;# issue 2035: the releases this box has seen
      set busy_mark_ [xschem wait_mark] ;# issue 2078: the mark comes off the window that got it
      toplevel .dialog -class Dialog

and its end (C's bindings above it, unchanged):

      grab set .dialog
      tkwait window .dialog
      xschem wait_unmark $busy_mark_
      return $tctx::rcode
    }

No `xschem set semaphore` is left in the proc. Rows: K5 (`ask_save` with a tab made
meanwhile); the quiz question `key-mark-own-window` proves the proc holds
`xschem wait_unmark $busy_mark_` and no `xschem set semaphore`; C's own rows for its keys.

Mine in the other nine procs of the first cut (`inutile`, `attach_labels_to_inst`,
`edit_vi_prop`, `edit_vi_netlist_prop`, `reset_colors`, `change_color`, `edit_prop_legacy`,
`editdata`, `input_line`): the line that raised the count is `set busy_mark_ [xschem
wait_mark]` and the line that lowered it `xschem wait_unmark $busy_mark_`. None of the
committed items changed those lines. If a later item adds a `return` between the two lines,
the token must be given back before it. B's `alert_` does not mark the window and was left.

Mine in the pass: the new proc `form_other_tab_say` (before `newwin_no_place`);
`update_schematic_header` (`own_`, the test before `xschem set header_text`);
`text_line_legacy` (`::text_line_own_window` at its head; the condition `[xschem get
window_number] eq $::text_line_own_window` at its two writes of the global property);
`input_line` (`own_` at its head; inside the `OK` command the test around the one `eval
$cmd`, which rows S1 to S3 of `test_input_line_inject_1352` count and which is unchanged);
`cellview_edit_item` (`own_`, the test before the load). Nobody else is in these procs. Rows
F1, F8, F9; `test_input_line_inject_1352`.

### `src/property_form.tcl` (the last pass; nobody else's file in this round)

`slickprop::load_pos`: `set nav(win) [xschem get window_number]` right after `set
nav(disp_id) $id`, and nowhere else. `slickprop::do_apply`: after its read-only return, the
test `[info exists nav(win)] && [xschem get window_number] ne $nav(win)` with the sentence and
`return -1`. `slickprop::apply_now`: `if {[slickprop::do_apply] == -1} { return }`. Rows F20
and F21; `test_prop_form_name_scope_1789`, `test_prop_form_readonly`, `test_cadence_q_scope`.

And of the last pass in the files above: in `text_line_legacy` the line `set
::text_line_own_window [xschem get window_number]` stands BELOW `if { [winfo exists .dialog] }
return` (rows F14 to F17 go red if a join puts it back above); in `input_line` `set
::input_line_ok 0` below its own early return and `set ::input_line_ok 1` in the `OK`
command, read by `change_elem_order()` (row F18); `form_other_tab_say` takes the way out as a
second argument.

### `src/alt2_toggle_view.tcl`

`alt2::unbusy_for`: with my `callback()` it must NOT raise the count on the window in front
after its script (the old body), or the new tab is left marked. Rows B1 to B3 of
`test_alt2_new_tab_and_menu_keys_1981`.

### `src/wave_viewer.tcl`

`wviewer::leave_ctx`: the condition is `$ok && $sem ne {} ...`. With the old condition and my
`callback()` a refused way back leaves the Waveforms window marked. Items F and S change that
file elsewhere; `test_wave_modes` (row MG17 counts the refused way back), `test_wave_tabs`.

### `src/ase_window.tcl`

J: the sessions' block of Quit; F and S: being repaired; R: the end of a run, not started.
Mine: in `ase::ui::run_finished` the one line
`after idle [list catch [list ase::ui::back_to_pointer_win]]` right after the line that
schedules `ase::ui::annot_refresh_idle` (the order matters: the plot, the refresh, then the
way back); `ase::ui::annot_refresh_after_run` (the read of `drw_front_win` before the borrow,
`ase::ui::annot_front_back $front $cur` before the switch back).

**For item R** (the end of a run, the Run key, where the keyboard is): `ase::ui::back_to_pointer_win`
moves the EDITOR (the current window of the engine), never the keyboard: Tk's focus is where
it was before the run's end in every case the reader drove. It acts only when the editor is on
a Waveforms window and the pointer is over a schematic canvas, and it must stay the LAST idle
step of `ase::ui::run_finished`'s good end: if R brings a window forward or moves the keyboard
at the end of a run, it does so before that line or asks again where the editor is
(`xschem get current_win_path`) afterwards; if R adds an idle step that plots or visits a
tab, my line stays after it. `ase::ui::annot_refresh_after_run` is also called by
`ase::ui::annot_view_idle` (a change of the result in view): R's and S's work on that door
gets the tab in view kept as well. A campaign's points do not come through
`ase::ui::run_finished` (the pass's look, R3). Rows P1, P1b, P2, P7 of
`test_run_end_back_to_pointer_window_2081` (they end a run through `ase::ui::run_finished`),
V1 of `test_run_end_keeps_tab_in_view_2080`, T1c of the 2011 suite, and row F34 of
`test_annot_stale_0684` (the order plot, then refresh).

### `tests/run_regression.tcl`, `src/startup_quiz_bank.tcl`

Four lines in `dcases` before the last entry;
`tclsh /home/analog/gbs15/R10/check_lists.tcl <copy>` after the join. Five quiz entries after
`wait-marks-same-window` (`key-mark-own-window`, `form-answer-in-its-own-tab`,
`status-line-follows-tab`, `run-end-keeps-tab-in-view`, `run-end-back-to-pointer-window`); C
adds entries of its own elsewhere in the bank; the topic `Status line` is at its cap of six
with mine.

## Repair pass

After the second reading (`/home/analog/gbs15/driver/verify10_U.md`: 2 HIGH, both older and on
the item's path, 1 MEDIUM, 6 LOW; the first cut's own build held) and the rulings
`/home/analog/gbs15/R10/rulings10_U.md`, 9 December, 03:00 to 03:28 and, after an interruption,
07:40 to 07:52 MST. Built: R1 to R6 there, nothing else. The first cut's binary was kept FIRST
(`/home/analog/gbs15/R10/U/p2/xschem`). Not committed; `snap.sh U 2` taken. The sections above
describe the first cut; where this section says otherwise, this section is the last state
(the issue files, the cards and the join section are rewritten to it).

**The pass was interrupted at about 03:28 and resumed at 07:40.** At the interruption the code
of R1 was whole and built (the binary of 03:12:23), the rows F were red on the first cut and
green on the pass, my four suites, the family and the form suites had run on the display arm,
the cards C5, C4, C3 and U4 had run as typed, and the fences were running: `test_startup_quiz`
had just gone red (row A9: the new question's explanation was 474 characters, the budget is
420) and I had shortened it. Re-checked after the resume: my own diff against `snap_U1` (seven
files of `src/`, as listed below; no function half written; every Tcl file complete); the
kept first-cut binary is there (`p2/xschem`, 01:21); a build (`nice -n 15 ionice -c 3 make -C
src`) compiled NOTHING and left the binary's sum as it was, so the binary is the sources' and
is the one the runs before the interruption used; a scratch folder the interrupted
`test_no_untitled_litter` had left in my copy (`tests/headless/.scratch/_nolitter_*`) was
removed; then EVERY run the rulings ask for was made again, whole (`logs/r_summary.txt`), and
the two cards U1 and U2 as typed on the pass's build. The figures below are those of the runs
after the resume; the runs before it (`logs/p2_summary.txt`, `logs/p2b_summary.txt`) read the
same, the quiz's red apart.

### Procs and C functions changed or added in the pass (full names)

- `src/xinit.c`, added: `window_form_elsewhere()`. `src/xschem.h`: its declaration.
- `src/editprop.c`, changed: `edit_rect_property()`, `edit_line_property()`,
  `edit_wire_property()`, `edit_arc_property()`, `edit_polygon_property()`,
  `edit_text_property()`, `change_elem_order()`, `edit_property()`,
  `edit_symbol_property()` (its branch of the editor, new in the pass).
- `src/actions.c`, changed: `place_text()`.
- `src/callback.c`, changed: `context_menu_action()`.
- `src/xschem.tcl`, added: `form_other_tab_say`. Changed: `text_line_legacy`,
  `update_schematic_header`, `input_line`, `cellview_edit_item`.
- `src/startup_quiz_bank.tcl`: one question more, `form-answer-in-its-own-tab` (true; topic
  `Busy windows`, which holds three now).
- `tests/headless/test_key_mark_own_window_2078.tcl`: rows F1 to F13 (23 checks in all).
- Papers: issues 2078 (What a user did and saw, What it does now, Limits, Open), 2080 and
  2081 (one Limits line each); this receipt.

### R1: a form answered after another tab came in front changes nothing and says so

**The test.** Each command notes its window's NUMBER before its form (`own_n =
xctx->window_number`: the engine never gives a number twice) and asks
`window_form_elsewhere(own_n, confirmed, what)` right after `window_mark_lower(own)`: 1 when
the window current now has another number. Only the current context is read; the one the form
was opened in, which may be gone, is neither read nor written. A number is compared and not
the pointer the rulings name: a tab closed and another made at the same address has another
number, so the hole of the reader's F4 is not in this test (a choice of mine: What the driver
must decide below). On 1 the caller drops the answer: it returns before the first write, before
`push_undo()` and before anything that marks the sheet edited, and frees what it holds
(`oldprop`; in `edit_symbol_property()` the first window's `old_prop`, through the pointer
only after `window_ctx_alive()` says the window is still there). When the form was confirmed
(`tctx::rcode` not empty; for `Object Sequence number` and `Enter text` a value typed; for the
context menu a pick) one sentence is said by `form_other_tab_say`: in the Command window

    Edit properties: nothing was changed, because another tab came in front while the form was open. Open the form again in its own tab.

and its short form in the status line of the window in front (`Open the form again in its own
tab: nothing was changed (Edit properties)`). A `Cancel` and the corner say nothing.

**The nine forms of the engine**, each with the test right after its mark's lowering:

| function | form | what it did with another tab in front | now |
|---|---|---|---|
| `edit_property()` | the global property (`q` with nothing selected), the form and the editor | the form's own write (`text_line_legacy`, below) went into the tab in front and marked it edited; after the editor the function itself wrote there | dropped, said |
| `edit_wire_property()` | a wire's properties | written into the wire selected in the tab in front; with none selected `modified = 1` marked that tab edited | dropped, said |
| `edit_line_property()`, `edit_arc_property()`, `edit_polygon_property()` | a line's, an arc's, a polygon's | the same shape as the wire's (by reading: no row) | dropped, said |
| `edit_rect_property()` | a rectangle's, the form and the editor (Shift+Q) | the same (by reading: no row) | dropped, said; one test after the three ways of the form |
| `edit_text_property()` | a text's, the form and the editor | written into the text selected in the tab in front; with no text there `xctx->text[sel]` was read: signal 11, at `Cancel` and at the corner too | the test stands before the first read of `xctx->text[sel]` after the form and after the editor: dropped; said after `OK` |
| `change_elem_order()` | `Object Sequence number` | `xctx->sel_array[0]` of the tab in front was used and that tab marked edited | dropped, said |
| `place_text()` | `Enter text` of the key `t`, of `xschem place_text` and of the context menu | the text hung on the pointer in the tab in front | no text is made, said |

And beside the nine, by the same rule (R1: "where a caller goes on to WRITE on the window
current after the form, the same rule there if it is a few lines each"):

- `edit_symbol_property()`, the editor's branch (Shift+Q on an instance: `edit_vi_prop`,
  `edit_vi_netlist_prop` wait while the editor runs, with no grab): `update_symbol()` wrote
  instance `*ii` of the form's window into the tab in front. Cured, by reading (no row: it
  needs an editor program).
- `context_menu_action()`: a pick made after another tab came in front acted there (`Delete
  selection` took that tab's selection: row F6 red on the first cut). Cured. THIS IS ONE
  FUNCTION BEYOND THE NINE: say if it is to come out.

**The Tcl procs that hand their answer back: every caller read.**

| proc | callers | verdict |
|---|---|---|
| `text_line_legacy` (not one of the ten; the nine forms' `Text input`) | the engine's forms above; `update_schematic_header`; `edit_vi_prop` and `edit_vi_netlist_prop` when no editor is set | **cured in the proc**: for the global property the proc WRITES BY ITSELF (`xschem push_undo`, `xschem set_modify 1`, `xschem set sch...prop`), at a change of its Mode and after it is left; both writes now only when `xschem get window_number` is the number noted at its start (`::text_line_own_window`, a plain global: the `tctx::` values are swapped at a tab switch). The engine's test after it says the sentence. This is where the reader's first case (the global property into a file just opened) was written |
| `update_schematic_header` (Shift+B: the card's own key) | the key's action | **cured**: it wrote the header text of the tab in front after `OK` (row F8) |
| `input_line` with a command | the Options menu (crosshair size, bus characters, snap, grid, line width, grid point size, symbol width), the Simulation menu's netlist name, the line-width key in `handle_key_press()`, the action `view.set_snap_value` | **cured in the proc** (row F9): the command set a value of the tab in front. The form holds the pointer and the keyboard, so a hand cannot leave it; a script can |
| `input_line` with no command | `change_elem_order()` | **cured** (above, row F5) |
| | `set_ev_precision` (the Simulation menu) | **safe**: a setting of the whole program |
| | `descend_schematic()` (the instance number of a vector of instances), `waves_callback()` (a graph cursor's place, four sites) | **Limits**: they go on with an index or a pointer of the form's window; the form's grab keeps a hand out; `descend_schematic()` is item T's ground |
| `ask_save` | `ask_save_optional`, `hierarchy_ask`, `hierarchy_carry_saves`, `hierarchy_carry_drops` (`src/xschem.tcl`); `save()`, `get_sch_from_sym()`, `go_back()` (`src/actions.c`); `save_schematic()`, `create_sch_from_sym()` (`src/save.c`) | **Limits**: the box holds the pointer and the keyboard; its answer is acted on in the window current after it; the doors are items A's, C's, J's and T's ground (C has its own test of this kind in `saveas()`) |
| `editdata` | `cellview_edit_item` | **cured** (by reading, no row): it loaded the symbol into the tab in front, saved, and loaded the first tab's sheet there |
| | the `Sch` button of `hier_traversal`, `file_chooser_edit_paths` | **safe**: they show a text and use no answer |
| `attach_labels_to_inst` (Tcl) | `attach_labels_to_inst()` (`src/actions.c`) | **Limits**: the form holds the pointer and the keyboard; the function then places labels on the selection of the window current |
| `edit_vi_prop`, `edit_vi_netlist_prop` | `edit_rect_property()`, `edit_text_property()`, `edit_property()`, `edit_symbol_property()` | **cured** in each (above) |
| `edit_prop_legacy` | none (kept for reference) | **safe** |
| `inutile`, `change_color`, `reset_colors` | their menu entries | **safe**: they write no sheet |

**The instance's form** was not changed in this pass (it does not wait and follows the
selection by design). The last pass builds it (`## Last pass`, S2).

### Rows, red first

All on the display arm. The red was taken on the FIRST CUT, before any change of the pass: this
copy as `snap_U1` left it (the binary kept in `p2/xschem` and the first cut's Tcl), with the
new rows in the suite, started as
`env -u DISPLAY AUDIT_DISPLAY=private nice -n 15 ionice -c 3 timeout 400 tests/headless/gated_xschem.sh --pipe -q --nolog --script tests/headless/test_key_mark_own_window_2078.tcl`
(directly, because the run ends with signal 11 and `run_suites.sh` then reports `NORESULT`):
`logs/p2red_2078_direct.txt`.

| row | the reader's case | on the first cut | on the pass |
|---|---|---|---|
| K1 to K8 | the mark | 10 ok | 10 ok |
| F1 | the global property, a file opened in a new tab while the form waits, `OK` | RED `{1 1 EDITEDGLOBAL}`: the file just opened holds the typed text and is marked edited | ok |
| F2 | a wire's form, the ` + ` and tab C where a wire is selected, `OK` | RED: C's wire reads `lab=WIRE_A`, C marked edited | ok |
| F3 | a wire's form, the ` + ` (nothing selected in front), `OK` | RED: the new tab marked edited | ok |
| F4 | a text's form, tab C where a text is selected, `OK` | RED: C's text reads `EDITEDTEXT`, C marked edited | ok |
| F5 | `Object Sequence number`, the ` + `, `OK` (R5/F8) | RED: the new tab marked edited (no tab left marked busy: the first cut's part) | ok |
| F6 | the context menu, tab C, `Delete selection` (R5/F8) | RED: C lost a wire and is marked edited | ok |
| F7 | a wire's form, tab C, `Cancel` | ok (a guard: nothing changed, nothing said) | ok |
| F8 | Shift+B's dialog, the ` + `, a text typed, `OK` | RED: the new tab's header text is the typed one, marked edited | ok |
| F9 | `Input number` with a command, the ` + `, `OK` | RED: the command ran | ok |
| F10 | `q` on a text, the ` + ` (no text in front), `Cancel` | **the suite ends: `FATAL: signal 11`** | ok |
| F11 | the same, the corner | not reached (the run had ended) | ok |
| F12 | the same, the text typed anew, `OK` | not reached | ok |
| F13 | the key `t`, the ` + `, a text typed, `OK` | not reached; the builder's card O1 had measured it (the text in hand in the new tab) | ok |

Each F row reads, for tab A and tab C: the edited mark, the wires and texts with their values,
the global property, the header text, and the engine's own record of the sheet's edits and
undo position (`xschem get edit_marks`, read with no switch): all as before the form. For the
tab in front: its edited mark and the value the form would have written. The sentence is
counted where it is said (a stand-in for `ciw_echo` that calls the product's own and ends
with `return`): once after `OK`, none after `Cancel` and the corner. And the counts of tab A
and of the tab in front: 0 and 0.

Not driven by a row: the line's, the arc's, the polygon's and the rectangle's forms (the
wire's shape, by one script); the editor's branches (Shift+Q); `cellview_edit_item`; the Mode
box of the global property's form.

### R2: the box of Ctrl-Shift-X under a dialog (the reader's F3): nothing built here

A JOIN TASK: see `## Join with R, J, T and the others`, where its row is written out. Defect
card O3 says what is true on this build and that the merge is to cure it.

### R3: a campaign's point as the run that ends: a look by probe, one Limits line

`sc/p_camp.tcl` runs the product's own suites of the Campaign form with the procs counted
(`logs/p_camp_test_ase_campaign_gui_1464.txt`: 6 campaigns, the suite ALL PASS (164 checks);
`logs/p_camp_test_ase_campaign_rerun_running_dash_1985.txt`: 13 campaigns with `Re-run Point`,
ALL PASS (31 checks)): `ase::ui::run_finished` called 0 times, `ase::ui::annot_refresh_after_run`
0, `ase::ui::back_to_pointer_win` 0. By reading too: `ase::ui::run_finished` is handed to
`ase::run` and `ase::run_existing` alone (the doors `Netlist and Run` and `Run`);
`ase::ui::camp_run` calls `ase::campaign_run` and sets the status word. So a campaign's point
and `Re-run Point` do not come to issue 2080's or 2081's steps, and they plot nothing by
themselves. One line each in the Limits of issues 2081 and 2080. The first cut's Gaps line
"a campaign's point as the run that ends (`ase::ui::run_finished` is the door of both)" was
WRONG and is withdrawn. Met on the way: `ase::ui::annot_view_idle` (a change of the result in
view) calls the same refresh and so leaves the tab in view too (by reading; a Limits line in
issue 2080).

### R4: the confirms stand

C1 (2081 narrow), C2 and C3 as written; they carry their own start lines now (R5).

### R5: the low points

- **F4** (a tab closed while marked, a new tab at the same address): NOT built. The marks are
  held as pointers in the frames of `callback()` and of the forms; a forget at the free, as
  `window_wait_forget()` does for the tokens, cannot reach them, and a number noted beside
  each pointer is two lines at each of some twenty-five places, not three in all. It stays
  the Limits line of issue 2078 (the count is lowered only above 0). The NEW test of R1
  compares the window's number and does not have the hole.
- **F7**: one Limits line in issue 2078 (a Tcl form that ends with an error between its mark
  and its unmark leaves the window marked and keeps a token; after 64, `xschem wait_mark`
  marks nothing).
- **F5**: when the editor goes back to the sheet at a run's end (issue 2081), the session
  log (`--logdir`) gains one block of comment lines (`#= window_report viewer-open+ ...` and
  one line per window), once; a replay does not run comment lines (the reader's
  `logs/p6_after.txt` against `p6_before.txt`).
- **F8, rows**: with R1 (F1 to F13); the context menu is F6 and `Object Sequence number` F5,
  each with a tab made meanwhile: no window left marked, and the answer dropped.
- **F9, cards**: C2, C3, C4 and O2 carry their own start lines; O1 is now the confirm card
  C5, with hand steps for the global property and for the text, each run as typed at
  1366x768; U4 was run at 1366x768 too. See `## Cards`.

### R6: the join

`## Join with R, J, T and the others` is rewritten below (item C's line in `ask_save` with
the merged lines written out, `handle_key_press()` with C and A, C's mark in `saveas()`, R2's
join task, what item R is told).

### What was run on the pass's build (one suite at a time, the load read before each start; above 14 the launcher slept 60 s and read again)

All on the pass's build, after the resume (`logs/r_summary.txt`; each suite's own log is
`logs/r_<suite>_<arm>.txt`), spelled
`env -u DISPLAY AUDIT_DISPLAY=private SUITE_TIMEOUT=600 nice -n 15 ionice -c 3 tests/headless/run_suites.sh [--nogui|--logdir] <suite>`.
No start of the pass waited on load: every reading was 14 or below (the item's waits, 4 of
them, 420 seconds in all, were in the first cut: `logs/waited.txt`). One process tree at a
time, in this pass without exception.

| suite | display arm | with the action log (`--logdir`) | without a display |
|---|---|---|---|
| `test_key_mark_own_window_2078` | ALL PASS (23 checks) | ALL PASS (23 checks) | ALL PASS (0 checks), 21 `skip:` |
| `test_status_label_follows_tab_2079` | ALL PASS (7 checks) | ALL PASS (7 checks) | ALL PASS (0 checks), 7 `skip:` |
| `test_run_end_keeps_tab_in_view_2080` | ALL PASS (7 checks) | ALL PASS (7 checks) | ALL PASS (0 checks), 6 `skip:` |
| `test_run_end_back_to_pointer_window_2081` | ALL PASS (8 checks) | ALL PASS (8 checks) | ALL PASS (0 checks), 7 `skip:` |

The family, display arm: `test_netlist_lacks_said_at_run_end_2011` ALL PASS (15 checks); `test_alt2_new_tab_and_menu_keys_1981` ALL PASS (41 checks); `test_wait_marks_same_window_1963` ALL PASS (15 checks); `test_close_other_window_1720` ALL PASS (137 checks); `test_more_sentences_in_status_line_1988` ALL PASS; `test_full_tab_row_can_be_reached_2001` ALL PASS; `test_close_window_restores_prev_tab` ALL PASS (4 checks); `test_ase_run_key_1764` ALL PASS (18 checks), 1 `skip:`; `test_netlist_holds_window_1924` ALL PASS (133 checks); `test_wave_tabs` ALL PASS (174 checks); `test_annot_stale_0684` ALL PASS (56 checks); `test_wave_modes` ALL PASS (489 checks); `test_ase_window` ALL PASS (392 checks).

The registered suites that open a property form or name one (found by their text: `edit_prop`, `edit_text_property`, `input_line`, `editdata`, and beside them `text_line`, `enter_text`, `update_schematic_header`, `change_elem_order`, `place_text`, `context_menu`), display arm: `test_dblclick_connected_grow` ALL PASS (186 checks), 1 `skip:`; `test_device_limits` ALL PASS (43 checks); `test_generator_paren_1604` ALL PASS (46 checks); `test_given_up_leaves_no_step_1977` ALL PASS (181 checks); `test_in_hand_not_written_at_the_way_down_1956` ALL PASS (57 checks); `test_input_line_inject_1352` ALL PASS (58 checks); `test_key_graph_context` ALL PASS (75 checks); `test_op_annot` ALL PASS (493 checks), 1 `skip:`; `test_paste_modify_flag_0244` ALL PASS (445 checks); `test_placement_preview_doors` ALL PASS (212 checks); `test_preview_name_inject_1601` ALL PASS (38 checks); `test_prop_form_name_scope_1789` ALL PASS; `test_prop_form_readonly` ALL PASS (7 checks); `test_replay_door_1619` ALL PASS (65 checks); `test_selflog_grep_guard` ALL PASS (391 checks); `test_selflog_output` ALL PASS (90 checks); `test_sky130_geometry_guards` ALL PASS; `test_sky130_res_series` ALL PASS (34 checks); `test_text_placed_alone_2006` ALL PASS (42 checks); `test_wave_sigsearch` ALL PASS (250 checks); `test_window_opens_inside_screen_1955` ALL PASS (36 checks).

The fences, the last step, without a display: `test_issue_stamp` ALL PASS (102 checks); `test_home_isolation` ALL PASS (123 checks); `test_startup_quiz` ALL PASS (506 checks); `test_ase_saved_results_1705` ALL PASS (79 checks); `test_registered_banner_1626` ALL PASS (10 checks); `test_ase_simchoice_1395` ALL PASS (31 checks); `test_fluid_capture_1817` ALL PASS, 1 `skip:`; `test_wave_grid` ALL PASS (514 checks); `test_suite_watchdog_1403` ALL PASS (40 checks); `test_no_untitled_litter` ALL PASS (21 checks), 1 `skip:`. With a display: `test_startup_quiz` ALL PASS (591 checks), `test_no_untitled_litter` ALL PASS (21 checks), 1 `skip:`.

Registered for the arm without a display alone, run there: `test_placement_wire_gate` ALL PASS (189 checks), `test_shape_draw_gate` ALL PASS (421 checks).

Every one of them ALL PASS. Beside them:

- `test_shape_draw_gate` on the DISPLAY arm is not a registered arm of that suite: it waits
  there on the form of `t`, which nobody answers. My first run of it in the pass (my list of
  "suites that open a form" took it in) was stopped by its pid after four minutes. On the
  Before tree with a bound of 90 seconds it does the same (`TIMEOUT | test_shape_draw_gate run
  1/1 (after 90s)`, `logs/r_shape_gate_before_gui.txt`): older, not this item's. On its own
  arm: ALL PASS (421 checks). `test_placement_wire_gate` skips itself on the display arm for
  the same reason (`RESULT: SKIP (needs --nogui ...)`) and passes on its own (189 checks).
- The reds of the new rows: `logs/p2red_2078_direct.txt` (the first cut; see "Rows, red
  first").
- The look of R3: `logs/p_camp_test_ase_campaign_gui_1464.txt`,
  `logs/p_camp_test_ase_campaign_rerun_running_dash_1985.txt`.
- `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10u`: `terminators: 2 (want 2); hcases: 339 entries, last=headless/test_no_untitled_litter, dups=0; dcases: 285 entries, last=headless/test_no_untitled_litter, dups=0; quiz: complete=1 questions=309 dups=`.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- `echo 'puts [info complete [read [open src/startup_quiz_bank.tcl]]]' | tclsh`: 1.
- After the last edit of a paper (one sentence of issue 2078), `test_issue_stamp` and
  `test_registered_banner_1626` once more without a display: ALL PASS (102 and 10 checks,
  `logs/r2_summary.txt`).

### The cards as typed

Each as typed at 1366x768 on the pass's build, one start each (`reh/typed.sh`; logs in
`reh/logs/`):

- **C5, the global property** (`typed_C5a.txt`): after `OK` with the new tab in front the
  Command window's last two lines read `Edit properties: nothing was changed, because another
  tab came in front while the form was open. Open the form again in its own tab.` and `xschem
  edit_prop`; the status line `Open the form again in its own tab: nothing was changed (Edit
  properties)`; the busy mark 0; neither tab edited; the form opened again in its own tab
  does not hold the typed line.
- **C5, a text** (`typed_C5b.txt`): `q` on the text (the form `Enter text`, busy mark 2), the
  ` + `, `Cancel`: xschem goes on, the busy mark 0, nothing said. Then `q` again, the text
  typed anew, the ` + `, `OK`: `Edit text: nothing was changed, because another tab came in
  front while the form was open. Open the form again in its own tab.`; none of the three tabs
  edited; the bench's text reads as before.
- **C4** (`typed_C4.txt`): `t` (the form `Enter text`, busy mark 2), the ` + `, `Cancel`, the
  first tab, Ctrl-e up to `tb_bandgap.sch*`, `V5` Delete and `u`, each tab in front.
- **C3 and O2** (`typed_C3.txt`): the Command window's last four lines after the run: `ase:
  simulation finished (exit 0), log: <the workarea>/nl/tb_bandgap_ase.log`, `window 3
  activated: tb_bandgap.sch`, `window 6 activated: untitled-1.sch`, `window 5 activated:
  untitled.sch`; the tab in view is `untitled-1.sch`.
- **U4 at 1366x768** (`typed_U4_1366.txt`): the session window, the Simulation Log and the
  Waveforms window dragged to the right edge; the pointer at canvas place 60 60, over `.drw`;
  at the run's end the step answers 1 and the editor is on `.drw`; three moves read `mouse =
  50 -890`, `70 -880`, `50 -870`.
- **U1 and U2 again** (`typed_U1p.txt`, `typed_U2p.txt`): every step as in the first cut (U1: the bench `tb_bandgap.sch*` after Ctrl-e, `V5`
  goes and comes back, each tab in front; U2: the status line empty at the ` + `, the first
  tab's line again at a click on its tab and after Ctrl-w).

After each: no recent list, `~/.xschem/geometry` alone newer in the settings,
`~/.xschem/simulations` empty (C3 and U4 left their seven files in `~/r10try_wa/nl`), the copy
equal to the tree's, nothing new in the tree. C2 is the first three steps of U2. O3 was not
run as typed (the first cut's run at 1920x1080 with the look's probe); C1 has no steps for a
hand.

### What changed that nobody asked for, in the pass

1. A property form, `Enter text`, `Object Sequence number`, the header text and a context
   menu's pick, confirmed after another tab or window came in front, now do NOTHING and say
   one sentence (they acted in the tab in front). This is R1 itself, DELEGATED; its review
   card is C5.
2. `Enter text` of `t` confirmed with another tab in front no longer puts the text in hand in
   that tab (the first cut's card O1 showed it as harmless; it is dropped with the others).
3. `Input number` asked for with a command (snap, grid, line width, the netlist's name ...)
   does not run its command when another tab came in front meanwhile; the form still closes.
4. The global property's form changed at its Mode box with another tab in front writes
   nothing (it wrote the tab in front) and then shows the property of the tab in front; its
   `OK` is then dropped and said.

### What I could not do, and what is by reading

- No row for the line's, arc's, polygon's and rectangle's forms, the editor's branches
  (Shift+Q), `cellview_edit_item`, and the Mode box: one shape with the driven ones, read.
- F4 not built (above). The tabbed interface off, a second session window: as in the first
  cut's Gaps.
- The forms that hold a grab (`Ask Save`, `Input number` without a command, `Attach labels`)
  are named in Limits, not changed.

## Last pass

After the closing read (`/home/analog/gbs15/driver/verify10_U2.md`: R1 holds where it was
built; 2 HIGH remain, F1 made by the repair pass, F2 older and of the same family; 4 LOW) and
the rulings `/home/analog/gbs15/R10/rulings10_U2.md`, 9 December, 08:11 to 08:34 MST. Built: S1
to S4 there, nothing else. The state before this pass was kept FIRST
(`/home/analog/gbs15/R10/U/p3/xschem`, the binary; `p3/share`, a share folder of links to
`src/` with `xschem.tcl` as `snap_U2` holds it and `property_form.tcl` as the base has it).
Not committed; `snap.sh U 3` taken. Where this section says otherwise than the sections above,
this section is the last state; the issue files, the cards and the join section are
rewritten to it.

### Procs and C functions changed in this pass (full names)

- `src/xschem.tcl`: `text_line_legacy` (S1: one line moved), `form_other_tab_say` (a second
  argument, the way out, and the word `menu` for the context menu), `input_line` (S3: the
  plain global `::input_line_ok`).
- `src/property_form.tcl` (nobody else's file in this round): `slickprop::load_pos`,
  `slickprop::do_apply`, `slickprop::apply_now` (S2).
- `src/editprop.c`: `change_elem_order()` (S3).
- `tests/headless/test_key_mark_own_window_2078.tcl`: rows F14 to F21 (31 checks in all); the
  fixture's sheets hold two blocks with notes of their own.
- Papers: issue 2078; this receipt (the cards C5 and C6, defect card O4, the join task as
  steps).

### S1: the form's note of its window stands below its early return (the reader's F1: my own hole)

`text_line_legacy` set `::text_line_own_window` BEFORE its `if { [winfo exists .dialog] }
return`. A second call from the tab in front while the form was up (`q` or Shift+B pressed
once more) rewrote it with that tab's number and returned; the first form's `OK` then found
"its" window current and wrote the typed global property into the tab in FRONT, while the
engine's test, which holds the right number, said `nothing was changed`. The `set` and its
comment now stand below that return: a call that opens no form notes nothing.

**Every other place of the item that notes a window for a form, read for the same hole:**

| place | where the note lives | can a second call rewrite it while the form is up |
|---|---|---|
| the nine forms of the engine, `edit_symbol_property()`, `context_menu_action()` | `own_n`, a local of the C function's frame | no: each call has its own |
| `update_schematic_header`, `cellview_edit_item` | `own_`, a local of the proc | no |
| `input_line` | `own_`, a local, written into the `OK` button's own command when the form is made | no; and it is set AFTER the proc's `if { [winfo exists .dialog] } {return}` |
| `input_line`, new in this pass: `::input_line_ok` | a plain global | no: set to 0 after that same return, to 1 by the `OK` button alone |
| `text_line_legacy` | `::text_line_own_window`, a plain global | it could (the hole); now set after the return |
| `slickprop::load_pos`, new in this pass: `nav(win)` | the form's own array `nav`, set in the one place that sets the instance shown (`nav(disp_id)`) | it changes only together with the instance the form shows, so the two always name one window |
| `callback()`, the branches of `handle_key_press()` | `marked`, `own`: locals | no |
| `::key_mark_win` (issue 1981, not mine) | a plain global, saved and put back by `dispatch_input_action()` around each key | read: a key inside a key puts the outer one's value back (row B3 of `test_alt2_new_tab_and_menu_keys_1981`) |

Older, met while reading, NOT changed: before that same return `text_line_legacy` also writes
`tctx::retval`, `tctx::retval_orig`, `tctx::selected_mode` and `tctx::rcode`, so a second `q`
in the form's OWN tab overwrites what the form that is up compares its text with (the same
before the round).

### S2: the instance's form (the reader's F2, older): BUILT, inside the stop rule

Six lines of code in `src/property_form.tcl` (thirteen with their comment): `slickprop::load_pos`
notes `nav(win)`, the number of the window of the instance it loads; `slickprop::do_apply`
(the `OK` and the `Apply`), when another window is current, writes nothing, says one sentence
and answers -1, which `slickprop::ok` already takes as "keep the form up" (as for an instance
that is gone); `slickprop::apply_now` leaves the form as it is on -1 instead of loading the
instance again from the tab in front. The sentence, as printed:

    Edit properties: nothing was changed, because another tab came in front while the form was open. Go back to the form's own tab and press OK there.

Back in its own tab `OK` writes as before and the form closes. Kept: the form follows the
selection as it did (a click on a device of the tab that is current makes the form show that
device; `nav(win)` is then that tab's).

### S3: the corner of `Object Sequence number` is no `OK`

`input_line` puts the number shown into `tctx::retval` at its start and the corner leaves it
there; `change_elem_order()` took a value for a confirm and said the sentence. `input_line`
now notes `::input_line_ok` (0 when the form is made, 1 at its `OK`), and
`change_elem_order()` says the sentence only when it is 1. Nothing was or is written at the
corner.

### S4: papers, rows, the join task, the cards

- Issue 2078: the instance's form as S2 leaves it (What it does now; the Limits line that
  was not true is gone); the context menu's sentence as it is printed now (`... while the
  menu was open. Open the menu again in its own tab.`); the Limits line of the forms that
  hold the pointer and the keyboard says what a SCRIPT meets; Open 1 says what is built and
  names no pass; no pass label is left in the four issue files.
- Rows: F14 to F17 (a second key), F18 (the corner), F19 (a form confirmed in its own tab
  after a tab was made and closed again), F20 and F21 (the instance's form).
- The join task: written as steps in `## Join with R, J, T and the others`, naming
  `test_refusal_before_already_open_2075` and `alt2::other_mark`.
- Cards: C5's global case with the second `q`; the new confirm card C6 (the instance's form);
  the new defect card O4 (what a script meets at the way up), which has no steps for a hand.

### Rows, red first

The red was taken on the state before this pass, in two ways, both on the display arm with
the last text of the suite:

- the kept binary with the Tcl of that state:
  `env -u DISPLAY AUDIT_DISPLAY=private XSCHEM=/home/analog/gbs15/R10/U/p3/share/xschem XSCHEM_SHAREDIR=/home/analog/gbs15/R10/U/p3/share nice -n 15 ionice -c 3 timeout 300 tests/headless/gated_xschem.sh --pipe -q --nolog --script tests/headless/test_key_mark_own_window_2078.tcl`
  (`logs/p3red2_2078_direct.txt`: 7 FAILED, 24 passed);
- before that, this copy itself before the Tcl change (`logs/p3red_2078_direct.txt`), where
  the first text of rows F20 and F21 waited on a box and was ended by its bound; the rows
  were then made to report a box instead of waiting.

| row | case | on the state before this pass | on the last build |
|---|---|---|---|
| K1 to K8, F1 to F13 | the mark; the forms of the repair pass | ok | ok |
| F14 | the global property's form in tab A, the ` + `, `q` once more in the new tab, `OK` | RED `{1 1 EDITEDGLOBAL}`: the new tab holds the typed text and is marked edited, and the sentence was said | ok |
| F15 | the same with a file opened in a new tab | RED: that file holds the typed text | ok |
| F16 | the same with a click on tab C and `q` there | RED: C holds the typed text | ok |
| F17 | the same with Shift+B in the new tab | RED | ok |
| F18 | `Object Sequence number`, the ` + `, the corner | RED: the sentence said once | ok |
| F19 | a text's form, a tab made and closed again, `OK` in its own tab | ok (a guard: it writes, nothing said) | ok |
| F20 | `q` on block `x1` of tab A, a click on tab C where `x2` is selected, the note typed, `OK`; then tab A, `OK` | RED `{1 0 0 1 0 1 0 NOTE_A 0 0 0}`: nothing said, the form gone, tab C changed and marked edited, tab A's note not written | ok |
| F21 | the same with nothing selected in tab C | RED, the same shape | ok |

In F20 and F21 tab A and tab C are both NEW tabs: the engine numbers the instances of a new
tab from one start, so `x1` of both carry one number and the write lands in tab C, as in the
reader's probe. With tab A in the first tab (loaded many times) the number names nothing in
tab C and the older box `Edit not applied` came instead (the first red). The rows compare
what a tab holds without its wires' labels: the instance's form names the nets when it comes
up, which rewrites each wire's label (no edit: the marks do not move).

### What was run on the last build (one suite at a time, the load read before each start)

All on the last build (`logs/p3_summary.txt`, `logs/p3f_summary.txt`; each suite's own log is
`logs/p3_<suite>_<arm>.txt`), spelled
`env -u DISPLAY AUDIT_DISPLAY=private SUITE_TIMEOUT=600 nice -n 15 ionice -c 3 tests/headless/run_suites.sh [--nogui|--logdir] <suite>`.
No start of this pass waited on load (every reading 14 or below). One process tree at a time.

| suite | display arm | with the action log (`--logdir`) | without a display |
|---|---|---|---|
| `test_key_mark_own_window_2078` | ALL PASS (31 checks) | ALL PASS (31 checks) | ALL PASS (0 checks), 29 `skip:` |
| `test_status_label_follows_tab_2079` | ALL PASS (7 checks) | ALL PASS (7 checks) | ALL PASS (0 checks), 7 `skip:` |
| `test_run_end_keeps_tab_in_view_2080` | ALL PASS (7 checks) | ALL PASS (7 checks) | ALL PASS (0 checks), 6 `skip:` |
| `test_run_end_back_to_pointer_window_2081` | ALL PASS (8 checks) | ALL PASS (8 checks) | ALL PASS (0 checks), 7 `skip:` |

On the display arm, the 2011 suite, `test_wait_marks_same_window_1963` and the registered suites of that arm that open a property form or the instance's form (found by their text: `slickprop`, `edit_prop`, `text_line`, `input_line`), and `test_alt2_new_tab_and_menu_keys_1981`: `test_netlist_lacks_said_at_run_end_2011` ALL PASS (15 checks); `test_wait_marks_same_window_1963` ALL PASS (15 checks); `test_add_wire_label` ALL PASS (223 checks); `test_cadence_q_scope` ALL PASS (29 checks); `test_dblclick_connected_grow` ALL PASS (186 checks), 1 `skip:`; `test_device_limits` ALL PASS (43 checks); `test_generator_paren_1604` ALL PASS (46 checks); `test_input_line_inject_1352` ALL PASS (58 checks); `test_more_sentences_in_status_line_1988` ALL PASS; `test_op_annot` ALL PASS (493 checks), 1 `skip:`; `test_preview_name_inject_1601` ALL PASS (38 checks); `test_prop_form_name_scope_1789` ALL PASS; `test_prop_form_readonly` ALL PASS (7 checks); `test_selflog_output` ALL PASS (90 checks); `test_sky130_geometry_guards` ALL PASS; `test_sky130_res_series` ALL PASS (34 checks); `test_wave_clear_all` ALL PASS (76 checks); `test_wave_empty_strips` ALL PASS (98 checks); `test_wave_modes` ALL PASS (489 checks); `test_wave_sigsearch` ALL PASS (250 checks); `test_wave_trace_menu` ALL PASS (407 checks); `test_window_opens_inside_screen_1955` ALL PASS (36 checks); `test_alt2_new_tab_and_menu_keys_1981` ALL PASS (41 checks).

`test_startup_quiz`: display arm ALL PASS (591 checks), without a display ALL PASS (506 checks) (its question `form-answer-in-its-own-tab` now says that the form of a device stays up, and its proof holds the line of `src/property_form.tcl`).

The fences, the last step, without a display: `test_issue_stamp` ALL PASS (102 checks); `test_home_isolation` ALL PASS (123 checks); `test_registered_banner_1626` ALL PASS (10 checks); `test_ase_saved_results_1705` ALL PASS (79 checks); `test_suite_watchdog_1403` ALL PASS (40 checks); `test_ase_simchoice_1395` ALL PASS (31 checks); `test_fluid_capture_1817` ALL PASS, 1 `skip:`; `test_no_untitled_litter` ALL PASS (21 checks), 1 `skip:`.

Every one of them ALL PASS.

- `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10u`: `terminators: 2 (want 2); hcases: 339 entries, last=headless/test_no_untitled_litter, dups=0; dcases: 285 entries, last=headless/test_no_untitled_litter, dups=0; quiz: complete=1 questions=309 dups=`.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- The first run of the new rows in this pass waited on a box in row F20 (a first text of that row) and was stopped by its pid after three minutes; the row now closes and counts such a box.

### The cards as typed (1366x768, one start each, `reh/typed.sh`)

- **C5, the global property, with the second `q`** (`reh/logs/typed_C5a2.txt`): the form up,
  a line typed, the ` + `, `q` pressed once more in the new tab (one form up, as before; the
  busy mark of the new tab 0), the form's `OK`: the Command window's last two lines read `Edit
  properties: nothing was changed, because another tab came in front while the form was open.
  Open the form again in its own tab.` and `xschem edit_prop`; neither tab edited; the typed
  line in no tab's global property.
- **C6, the instance's form** (`reh/logs/typed_C6.txt`): the ` + `, the line typed in the
  Command window (the new tab shows the copy's `test_res.sch`), the first tab, a click on `V4`,
  `q`: the form `Edit Properties` shows `V4` (value `pwl 0 'VCC' 25u 'VCC' 25.001u 0`), the busy
  mark 0; a click on the second tab: the form is up and still shows `V4`; `1.234` typed, `OK`:
  the Command window's last line reads `Edit properties: nothing was changed, because another
  tab came in front while the form was open. Go back to the form's own tab and press OK
  there.`, the status line `Go back to the form's own tab and press OK there: nothing was
  changed (Edit properties)`, the form is up with `1.234`, `test_res.sch` not edited; the first
  tab, `OK`: the form gone, `V4` reads `1.234`, the title `tb_bandgap.sch*`, `test_res.sch`
  not edited.

After each: no recent list, `~/.xschem/geometry` alone newer in the settings,
`~/.xschem/simulations` empty, the copy equal to the tree's, nothing new in the tree. The
other cards were not run again in this pass (their steps and what they show are not touched
by it); O4 has no steps for a hand; O3 stays as it was (not as typed).

### What changed that nobody asked for, in this pass

1. The instance's form, `OK` or `Apply` pressed with another tab in front: nothing is
   written, one sentence, the form stays up (it wrote into the tab in front, or showed the
   box `Edit not applied` when the number named nothing there). This is S2.
2. The context menu's sentence reads `menu` where it read `form`.
3. `Object Sequence number` left by its corner with another tab in front says nothing.

### Not done, and by reading

- No row drives `Apply` of the instance's form with another tab in front (`OK` is driven; the
  two go through `slickprop::do_apply`), nor the question the form asks before it follows a
  new selection (`slickprop::maybe_apply_then`): by reading, its `Yes` with another tab in
  front writes nothing, says the sentence, and the form then shows the newly selected device,
  so what was typed is gone and the sentence's way out no longer applies (a Limits line in
  issue 2078).
- The older overwrite of the form's `tctx::` values by a second `q` in its own tab (S1's
  table, last paragraph) is not built and has no card: say if it should get one.
- What a script meets at the way up (defect card O4) was not driven by me: the reader's logs
  are named.
