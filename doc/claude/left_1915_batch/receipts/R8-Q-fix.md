# Eighth round, item Q: receipt (issues 1978 and 1979)

**The last state is in `## Pass 2` and, after it, `## Pass 3` at the end** (the repair pass after the second reader's
report `/home/analog/gbs15/driver/verify8_Q.md` and the rulings
`/home/analog/gbs15/R8/rulings8_Q.md`): its list of procs and C functions, its rows and its
runs replace those of the sections before it wherever they differ. The sections before it are
the record of pass 1 (then: Tcl only; since pass 2 three C files are changed and the binary
was rebuilt).

Built in `/home/analog/g8q` on `7d7b1da00`, not committed. Probes and logs:
`/home/analog/gbs15/R8/Q/` (`logs/`: the suite runs; `J/`: the user's form, `J/sc/q1.tcl`,
`J/logs/*.txt`). Both issue numbers are used: 1978 (four cards) and 1979 (one card). Tcl only:
no C file was changed and nothing was rebuilt. `NUMBERING.md` was not edited.

## Procs changed or added (full names)

Changed:
- `hierarchy_close` (src/xschem.tcl): its body is now `hierarchy_ask`, then `hierarchy_carry`.
  Same arguments, same answers (1 go on, 0 stop), `::hierarchy_close_no` still set.
- `quit_xschem` (src/xschem.tcl): the part between the campaign's question and the teardown.
  Same arguments.
- `session_close_ask` (src/xschem.tcl): one line added (`run_close_ask`).
- `ase::ui::ask_save_close` (src/ase_window.tcl): the label's text comes from
  `ase::ui::askclose_words`, and the label wraps (`-wraplength 460`).

Added:
- `hierarchy_unsaved_sheets`, `hierarchy_ask`, `hierarchy_carry`, `quit_ask_all`, `quit_carry`,
  `run_close_ask` (src/xschem.tcl).
- `ase::ui::askclose_words`, `ase::ui::runs_under_way`, `ase::ui::runquit_win`,
  `ase::ui::lbl_runquit_title`, `ase::ui::lbl_runquit_text`, `ase::ui::runquit_ask`,
  `ase::ui::runquit_answer`, `ase::ui::runquit_close_when_ended`, and the array
  `ase::ui::runquit` (src/ase_window.tcl).

No caller left in the product (kept, because suites call or stand in for them; the driver's to
remove): `quit_ask_others` (src/xschem.tcl), `ase::ui::prompt_all_on_quit` (src/ase_window.tcl).

Not touched: `main_window_close`, the two close scripts of `setup_tabbed_interface` and
`build_widgets`, `campaign_close_ask`, `ase::ui::campquit_*`, `ase::ui::close_ask_sessions`,
`ase::ui::close_ask_each`, `ase::ui::do_stop`, `ask_save`, every C function. No way of putting a
sentence over the ASE-L status bar was added or changed (COMMON.md, points 16 and 28).

## What is built

"Today" was measured first on the unrepaired code (`/home/analog/gopw`, the same commit): the new
suites run with its binary and Tcl (`XSCHEM=/home/analog/gopw/src/xschem
tests/headless/run_suites.sh ...`), logs `logs/1978-*-OLD.log`, `logs/1979-*-OLD.log`. All five
cards' "Today" texts hold there.

### Issue 1978 (four cards)

The cause: `quit_xschem` asked and closed in one pass (`hierarchy_close`, which walked up with
`xschem go_back 1` and asked on the way; `ase::ui::prompt_all_on_quit`, whose `Yes` and `No`
called `ase::ui::close` at once; `xschem new_schematic destroy_all` with `ask_drop_unsaved()`;
`xschem exit closewindow` whether or not a tab was kept).

Now File > `Quit Xschem` and Ctrl-q:

1. pass one, `quit_ask_all`, asks and closes nothing. THE ORDER: the campaign's box (as before),
   the box of a running simulation (issue 1979), then every sheet with unsaved edits with
   `Ask Save` (`Yes`, `Cancel`, `No`): the window or tab Quit was pressed in first (the sheet on
   screen, then the sheets above it that it left with unsaved edits: `hierarchy_ask`), then every
   other tab or window that holds unsaved edits (`xschem get unsaved_elsewhere`), each made
   current, a tab in front while asked; then the pressed tab is in front again and each unsaved
   ASE-L session is asked `Save State?` (`ase::ui::close_ask_sessions`, which closes nothing).
2. `Yes` for the sheet on screen saves at once. `No` is noted. `Cancel` at any question, or a
   `Yes` whose save did not happen, ends the Quit: nothing was closed, moved or removed.
3. pass two, `quit_carry`, only when nothing was cancelled: in each window the answers are
   carried out by `hierarchy_carry` (walk up with `xschem go_back 0`; `yes` saves, `no` runs
   `xschem backup drop`), then the forced teardown that was there (`xschem new_schematic
   destroy_all force`, `xschem exit closewindow force`).

Ctrl-w (`close_schematic_window` -> `hierarchy_close close`) asks the same way and walks only
after the answers: `Cancel` leaves the window on the sheet and the level it was on.

The `Save State?` box names its session at every door (`ase::ui::askclose_words`): the state as
the session's record has it, the cell, and `(ASE-L window <number>)`, the number that stands
first in that window's status bar. As the product prints it (copied from the runs):
`Simulation state “ngspice_state1” of “bench” (ASE-L window 3) has unsaved changes.` and, in the
user's form after Session > `Load State` (the title there reads `(unsaved)`):
`The simulation setup of “tb_bandgap” (ASE-L window 4), which has no state name yet, has unsaved
changes.`, each followed by `Save changes before closing?`.

Item S (what File > Save does when it cannot write): my road reads `xschem get modified` after
`xschem save`; a sheet that still reads modified calls the quit off (rows Q4.off and Q4.on of
`test_close_other_window_1720`, a file that cannot be written, pass on the new road).
Item A: nothing of mine removes an autosave file before every question is answered.

### Issue 1979 (one card)

`run_close_ask` -> `ase::ui::runquit_ask`: the box `A simulation is running` at File >
`Quit Xschem` / Ctrl-q, and at the main window's close button when that close ends xschem
(inside `session_close_ask`, after its `close_ends` test, so all three close scripts get it).
A run is found as Simulation > `Stop` finds it (the session's run id, else the run lock of its
results file), so a run started by the run key is one; a lock no session window answers for is
listed without a name. While a campaign is under way its own box asks.
- `Let it finish` (also Escape, Return, the box's close button): the box goes, nothing closes,
  the run goes on. It does NOT wait and close later; the box says so (`nothing closes by itself`).
- `Stop it and close`: `ase::ui::do_stop` for each run (the log closes `=== stopped after ... s
  ===`, the window reads `Status: Stopped`), a wait until the run has ended (the campaign's bound,
  8 s), then the door is pressed again and goes on to its other questions.
- The box is not modal and belongs to the main window when that is showing.
- `xschem exit` from a script is not asked (row D5); without a display nothing is asked (row N3).

### The rows, and how each was seen red

`tests/headless/test_quit_asks_first_1978.tcl` (registered in `hcases` and `dcases`): 10 checks
without a display, 19 with one. On the unrepaired code, display arm: H1 H2 H3 H4 H5 H6 H8 T1 T2
T3 T4 T5 S1 S2 S3 red by their own rows (`logs/1978-gui-OLD.log`: `RESULT: 15 FAILED (3
passed)`); without a display H1 to H6 and H8 red. H7, H9, H10 are green on both (what must
stay: No ends xschem, nothing unsaved asks nothing, Yes saves and ends).
Row T6 (a second window, minimized, with an edit; the tabbed interface off) was added late and
was NOT seen red by its own check: on the unrepaired code the group stops before it
(`logs/1978-gui-OLD2.log`: `group T ABORTED`), and on this item's code it was green before any
cure was written (`logs/1978-gui-T6-before.log`), so no cure was added: under openbox on the
private display the `Ask Save` of a minimized window comes up whole on the screen and `Cancel`
leaves the window minimized. It is a guard. (The seventh round found the `Save State?` box of
a minimized session window never shown; why this one shows was not looked into.)
`tests/headless/test_ase_run_asks_at_close_1979.tcl` (both lists): 4 checks without a display,
9 with one. On the unrepaired code: N1 N2 N3 N4 red without a display; N1 N2 N4 D1 D2 D3 D4 D6
red with one (`RESULT: 8 FAILED (1 passed)`); D5 (a script's exit is not asked) green on both.
Rows read the level, the sheet, the files beside the cells from disk (name and size), the
session windows, how often `exit` was called, and for the boxes the title, the buttons, the text
and whether the box is whole on the screen.

Band Q of `tests/headless/test_close_other_window_1720.tcl` pinned the old road (the pressed
window by Quit's question, every other sheet by the engine's box) and ended the process at Q1 on
the new road (every sheet answered No, no Cancel left). Rows Q1, Q1b, Q2, Q3, Q5 were brought to
the new road (the stand-in for `ask_save` takes its answers in turn from `::ASLIST`); Q4.off,
Q4.on and Q6 hold unchanged. 137 checks, as before.

Band K of `tests/headless/test_drag_abort_backup_1716.tcl` wrapped `hierarchy_close` to refuse
the teardown; it now wraps `quit_ask_all` and `quit_carry` as well (finding F1). Its rows are
unchanged.

A stand-in may answer `ask_save` with any word: `hierarchy_ask` and `hierarchy_carry` take
everything but `yes` and the empty answer as No, as `hierarchy_close` always did.

### The user's form (their start line on a scratch workarea, a copy of their settings)

`J/q1.sh`, `J/q2.sh`, `J/q3.sh`; logs `J/logs/q1_1920.txt`, `q1_1366.txt`, `t1_1920.txt`,
`t1_1366.txt`. Start line, Tools > `Launch ASE-L`, Session > `Load State` `ngspice_state1`, a
run directory typed; menus invoked, keys generated; 1920x1080 and 1366x768 under openbox; the
real ngspice at 2 threads (`ps -o nlwp=`: 2).
- From inside `bandgap` (browse mode) with V4 deleted on the bench above: File > `Quit Xschem`
  `Cancel`; `No` then `Cancel` at `Save State?`; Ctrl-q `Cancel`; Ctrl-w `Cancel`; the same with
  the autosave switched off: each time level 1, `bandgap.sch`, `tb_bandgap~.sch` the same size,
  the session window open and unsaved. Boxes whole on screen at both sizes, buttons in view.
- A block edited in a second tab, the bench's tab in front: `Ask Save` names `bandgap.sch`;
  `Cancel`, and `No` then `Cancel` at `Save State?`: two tabs, the bench's in front,
  `bandgap~.sch` the same size; the same with the session window minimized (the `Save State?`
  box comes up; the window stays minimized).
- `Netlist and Run`, 3 s into it: File > `Quit Xschem` and the close button put the box up;
  `Let it finish` leaves `Status: Running`; `Stop it and close`, then `Cancel` at `Ask Save`:
  `Status: Stopped`, the log on disk ends `=== stopped after 10.66 s ===`, xschem is open.

### Tip-of-the-day questions (topic `Leaving xschem`, five of its six places used)

`quit-asks-first-closes-after`, `quit-edited-tab-can-be-saved`,
`close-from-block-cancel-keeps-level`, `save-state-box-names-its-session`,
`quit-during-a-run-asks`. No existing question was made wrong (`test_startup_quiz` green).

### What changed that nobody asked for

1. A sheet below the top was asked `Save changes to this cell before returning to the upper
   level?` at Ctrl-w and Quit; every sheet is now asked `Save changes before closing?` /
   `quitting?`. Ctrl-e keeps the old words.
2. At Quit the sessions are asked after ALL sheets (they were asked after the pressed window's
   sheets and before the other tabs), and a session window is no longer closed at `Yes` or `No`
   nor raised behind its box: it goes when xschem ends.
3. The `Save State?` sentence changed at the session window's own close and Session > `Close`
   too (the card says every door).
4. The action log gets `xschem go_back 0` for the walk of a close (it was `xschem go_back`).
5. A new line in the Command window when a window with unsaved edits is busy: `Quit: a window
   with unsaved changes is busy and cannot be asked about them. Finish or cancel what is under
   way in it, then quit.` (row Q6 of the 1720 suite reaches it; the cure it names was not
   followed by hand).

## What was run, both arms (the last pass, after the last change)

Each suite alone through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private
tests/headless/run_suites.sh [--nogui] <suites>` (`/home/analog/gbs15/R8/Q/final2.sh`; logs
`logs/final2-gui.log`, `logs/final2-nogui.log`; 00:07 to 00:15 on 8 December, load average 21
to 33, nothing rerun). No full regression was run.

Display arm, `RESULT: 17/17 runs passed`: `test_quit_asks_first_1978` (19 checks),
`test_ase_run_asks_at_close_1979` (9), `test_drag_abort_backup_1716` (112),
`test_close_other_window_1720` (137), `test_hier_close_prompt`, `test_hier_walkup`,
`test_file_doors_ask_1959` (63), `test_ase_campaign_form_and_close_1966` (25),
`test_ase_dirty` (41), `test_netlist_holds_window_1924` (133), `test_multi_window` (15),
`test_ase_run_key_1764` (18), `test_wait_marks_same_window_1963` (15),
`test_walks_leave_window_1916` (212), `test_save_unwritable_says_1960` (18),
`test_ase_stopped_run_and_exit_1964` (20), `test_ase_campaign_stop_and_front_1946` (38).
Earlier on this arm, before the last two small changes: `test_backup_recovery`,
`test_ase_simdlg_0937` (55), `test_ase_rundir_1704` (62), `test_ase_simchoice_1395` (31)
(`logs/fam2-gui.log`), and 22 of the 23 other-family suites below (`logs/final-gui.log`).

Without a display, `RESULT: 41/41 runs passed (2 skipped)`, the fences last:
- other families (the suites that stand in for `ask_save`, `hierarchy_close` or a close, and
  suites of walks, windows and sessions): `test_netlist_log`,
  `test_walk_keeps_file_time_1913` (38), `test_ase_find_var_1909` (184),
  `test_untitled_autosave_1486` (13), `test_drag_abort_backup_1716` (74),
  `test_ase_run_key_1764` (4), `test_go_back_readonly_1905` (9),
  `test_walk_keeps_unsaved_edit_1936` (110), `test_walks_leave_window_1916` (151),
  `test_wait_marks_same_window_1963` (3), `test_save_unwritable_says_1960` (10),
  `test_ase_recreate_own_window_1933` (2), `test_ase_window` (72),
  `test_ase_design_window_ro_1761` (1), `test_op_save_walk_keeps_mode_1926` (48),
  `test_window_opens_inside_screen_1955` (18), `test_ase_bar_session_sim_1762` (6),
  `test_ase_outputs_tabs` (45), `test_annot_hier_0911` (15), `test_ase_hier_plot_0168` (31),
  `test_descend_preserve`, `test_descend_goback_selflog`, `test_autosave_hook`;
- the family: `test_quit_asks_first_1978` (10), `test_ase_run_asks_at_close_1979` (4),
  `test_file_doors_ask_1959` (16), `test_netlist_holds_window_1924` (17),
  `test_ase_campaign_form_and_close_1966` (2), `test_ase_campaign_stop_and_front_1946` (18),
  `test_ase_stopped_run_and_exit_1964` (15), `test_backup_recovery`, `test_ase_simdlg_0937` (5),
  `test_ase_rundir_1704` (40), `test_ase_simchoice_1395` (31), `test_hier_close_prompt`,
  `test_hier_walkup`; `test_close_other_window_1720` and `test_ase_dirty` skip themselves
  without a display;
- the fences: `test_issue_stamp` (102), `test_home_isolation` (123), `test_startup_quiz` (421),
  `test_ase_saved_results_1705` (79), `test_registered_banner_1626` (10).
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

## Files changed (`git status --short`)

```
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M src/xschem.tcl
 M tests/headless/test_close_other_window_1720.tcl
 M tests/run_regression.tcl
 M doc/claude/TEST_LESSONS.md
 M tests/headless/test_drag_abort_backup_1716.tcl
?? doc/claude/issues/1978-quit-asks-all-its-questions-first-and-closes-afterwards.md
?? doc/claude/issues/1979-a-simulation-under-way-is-asked-about-at-quit-and-at-the-close-button.md
?? doc/claude/left_1915_batch/receipts/R8-Q-fix.md
?? tests/headless/test_ase_run_asks_at_close_1979.tcl
?? tests/headless/test_quit_asks_first_1978.tcl
```
(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked before this item.)

## Gaps I know of

Not driven (said plainly; none is claimed):
- something in hand at Quit (a symbol, a wire, a move): `hierarchy_ask` ends a live drag as
  `hierarchy_close` did, nothing else was tried;
- a box of the start line still up (`Recover unsaved changes?`), the Tip of the day switched on;
- a campaign running, in the user's form (the suites of 1946 and 1966 pass on both arms);
- a run of ANOTHER session window, two session windows in the user's form, the run key (same
  lookup by construction; rows S2 and S3 have two sessions for `Save State?` only);
- a read-only sheet, a sheet of a read-only library, a run directory that cannot be written;
- `Re-run Point` under way;
- the busy-window line's cure followed by hand;
- `tests/headless/run_suites.sh --logdir`: no row of the two suites reads what the Command
  window was told;
- the second copy of the non-tabbed close script (`build_widgets`), as in the seventh round:
  row D3 drives the one `setup_tabbed_interface` installs.
- a minimized separate window on the user's own X server (row T6 holds under openbox only);
- the other-family suites on the display arm were run once, BEFORE the last two small changes
  (the answer taken as No, row T6): `logs/final-gui.log`, stopped by me after 28 of 39 suites
  to save time (27 passed, `test_drag_abort_backup_1716` NORESULT, since repaired); the last
  pass repeats on the display arm only the suites that reach a close or a Quit.

## Findings

### F1 (medium, made by this item, repaired in it): a suite that stands in for `hierarchy_close` ended the process

`tests/headless/test_drag_abort_backup_1716.tcl` (registered in both lists), band K, wraps
`hierarchy_close` so that "quit and close must not happen here". Quit no longer goes through
`hierarchy_close`, so Ctrl-Q in row K2 really ended xschem: `NORESULT ... (exit 0 -- binary never
reported)` on the display arm (`logs/final-gui.log`). The suite now wraps `quit_ask_all` and
`quit_carry` the same way (both run for real, the teardown is refused); its rows are unchanged.
COMMON.md point 26 in another shape: not an argument list, a road that no longer passes the
proc a suite stands in for. Any OTHER suite or script that renames `hierarchy_close` to stop a
Quit is in the same place: `/usr/bin/grep -ln 'rename ::hierarchy_close\|proc ::hierarchy_close'
tests/headless/*.tcl` names only this one.
Its row K14 still drives `xschem new_schematic destroy_all` as "the part of Quit that closes the
other tabs": Quit no longer asks there (it asks each tab through `hierarchy_ask`, which ends a
live drag first, as before); the row holds, its comment names the old road.

### F2 (low, older, not cured): `quit_xschem` without a display raises at its teardown

`invalid command name "winfo"` from the line `if {[winfo exists .ins]}`, on the unrepaired code
too. Rows H7, H9, H10 of the new suite therefore read the end of xschem on a display only.
Not cured: a suite that calls `quit_xschem` without a display inside `catch` and goes on would
end instead.

### F3 (low, older): `test_multi_window` (not registered) gives NORESULT on `--nogui`

`exit 0 -- binary never reported`, the same with the unrepaired binary
(`logs/multiwin-nogui-OLD.log`); it passes on the display arm (15 checks).

### F4 (medium, a limit of the cure): a `Yes` for a sheet above the one on screen is carried out late

It is saved when the closing starts (`hierarchy_carry`), because the window has to walk up to
it. If that save cannot be written the quit stops on that sheet with its edit kept, but a sheet
below it that was answered `No` has been dropped on the way. Not driven. The alternative
(writing the sheet above from its autosave file at the answer) is not built.

### F5 (low): two procs have no caller left

`quit_ask_others` and `ase::ui::prompt_all_on_quit`; kept because suites call them.

## Decisions that are the user's

1. ONE ORDER for both doors is not built. Quit: campaign, simulation, sheets, `Save State?`
   (the card's own order). Close button of the last window: campaign, simulation, `Save State?`,
   the sheet (the seventh round's). Alternative: the close button through `quit_ask_all`.
2. The close button of the last window keeps the box with `OK` and `Cancel` (cannot save); the
   card names Quit. Alternative: `Ask Save` there too.
3. The words for a sheet below the top (point 1 of "What changed").
4. A `Yes` for a sheet ABOVE the one on screen is saved when the closing starts, not at the
   answer. Alternative: save it at the answer from its autosave file.
5. What tells two sessions apart: the state's name and `(ASE-L window <number>)`.
6. A separate window is made current for its question but not raised (stacking kept).
7. Issue 1979: the editor's own Simulate button is not asked about; the close button asks only
   when it ends xschem; `Stop it and close` waits 8 s at most; `Let it finish` never closes by
   itself; the words of the box.
8. A tab's close button and File > `Close schematic` are unchanged (the box that cannot save).

## What the driver must decide

1. F4: accept the late `Yes` for a sheet above, or ask for the save at the answer.
2. One order for both doors, and `Ask Save` at the close button of the last window: not built
   (Decisions 1 and 2); both are the user's to confirm.
3. Band Q of `test_close_other_window_1720` and band K of `test_drag_abort_backup_1716` were
   changed by this item (rows of other issues' fences): the join must take both.
4. F5: remove `quit_ask_others` and `ase::ui::prompt_all_on_quit`, or leave them.
5. The words chosen for the session (`(ASE-L window <number>)`) and for the run box.

## Pass 2

Carried out on 8 December 2026 from 01:00 (80 minutes given). Nothing marked NOT BUILT was
touched: the close button of the last window, `main_window_close` and the two close scripts are
as they were. Not committed. Logs: `/home/analog/gbs15/R8/Q/logs/p2-*.log`, `final3-*.log`.
"The tree as handed back after pass 1" for the reds below is the pass snapshot's three Tcl
files (`/home/analog/gbs15/R8/snap_Q1/src/`) as a share directory beside today's other files
(`/home/analog/gbs15/R8/Q/share_p1`, run with `XSCHEM_SHAREDIR=`), logs `p2-*-PASS1.log`.

### Procs and C functions, the last state (full names)

Changed since `7d7b1da00`:
- `hierarchy_close`, `quit_xschem`, `session_close_ask` (src/xschem.tcl);
- `ase::ui::ask_save_close`, `ase::ui::close_ask_sessions`, `ase::ui::close_ask_each`
  (src/ase_window.tcl): the last two gained ONE optional argument, `{skip {}}` (sessions not
  to ask); called without it they do what they did. No suite stands in for them but row Q5 of
  the 1720 suite, which takes the argument;
- `xschem_cmds_b()`'s branch `backup` of the dispatcher (src/scheduler.c): one new subcommand,
  `xschem backup droppable`; two comments (the one over `ask_unsaved` in src/scheduler.c, the
  one over `destroy_all_windows()` in src/xinit.c) name the road of today.

Added:
- `hierarchy_unsaved_sheets`, `hierarchy_answer_stands`, `hierarchy_ask`,
  `hierarchy_saves_wait`, `hierarchy_saves_can_write`, `hierarchy_carry_saves`,
  `hierarchy_carry_drops`, `hierarchy_carry`, `quit_ask_all`, `quit_carry`, `run_close_ask`
  (src/xschem.tcl);
- `ase::ui::askclose_words`, `ase::ui::close_ask_pending`, `ase::ui::runs_under_way`,
  `ase::ui::runquit_win`, `ase::ui::lbl_runquit_title`, `ase::ui::lbl_runquit_text`,
  `ase::ui::runquit_ask`, `ase::ui::runquit_answer`, `ase::ui::runquit_close_when_ended`
  (src/ase_window.tcl);
- `backup_drop_would_unlink()` (src/save.c): reads only; the two tests of
  `remove_backup_if_owned()` with nothing done. Declared where it is used (a block-scope
  `extern` in src/scheduler.c), not in `xschem.h`, so that nothing else is recompiled.
  `save()` in src/actions.c is not touched.

Removed: `quit_ask_others` (src/xschem.tcl), `ase::ui::prompt_all_on_quit`
(src/ase_window.tcl). `/usr/bin/grep -rn` over `src`, `tests` and `doc/claude/specs` finds
neither name any more.

Built with `nice -n 15 ionice -c 3 make -C src` (serial; `logs/make-p2.log`, `make rc=0`; the
one warning it prints, `save.c:8505`, is not in a line of mine).

### Per ruling

**F1, REPAIR (rule 1: nothing that was not asked about is closed).** `quit_ask_all` is now a
loop of looks. Each look: the pressed window's sheets, the other tabs' and windows' sheets,
then the sessions; a sheet with a standing answer (`hierarchy_answer_stands`: a No, or a Yes
that waits for the walk, for the same file on the same level) and a session answered No are
not asked again; everything else that holds unsaved changes is asked, the same `Ask Save` /
`Save State?`; the loop ends when a look asked nothing. `Cancel` in any look ends the Quit. A
tab whose answers all stand is not brought to the front again.
- Rows: **S4** of `test_quit_asks_first_1978` (the real `Save State?`, the real form `Save
  State`, no grab; the other tab edited while it is up; then `Ask Save` for that tab, Cancel:
  both tabs, the edit, xschem not ended): red on the pass-1 tree. **Q5** of
  `test_close_other_window_1720` has its old claim back, on today's road (a window, clean
  until then, becomes modified while the ASE-L question is up: it is asked about, Cancel
  keeps every window): `RESULT: 1 FAILED (136 passed)`, Q5, on the pass-1 tree
  (`logs/p2-1720-gui-PASS1.log`); 137 pass now.
- The reader's probe `Qv/p6_edit_during.tcl` against the repair
  (`Qv/logs/p6_edit_during.after.log`; the reader's own log of pass 1 is kept beside it as
  `p6_edit_during.after.pass1.log`): after the form's OK, `Ask Save: Schematic "other.sch" has
  unsaved changes. Save changes before quitting? -> No`, then the end, no autosave file left.
- In the user's form, with the reader's script `Qv/uf/f1.tcl` (their start line, a copy of
  their settings, 1366x768, openbox; my launcher copy `/home/analog/gbs15/R8/Q/uf/start.sh`,
  log `Q/uf/run.f1p2_1366.*/logs/f1p2_1366.txt`): `Save State?` Yes, the form up with no grab,
  the block's tab clicked and an instance deleted, the bench's tab clicked, a view name typed,
  OK: the box `Ask Save` comes up, `Schematic "bandgap.sch" has unsaved changes.`; Cancel:
  xschem is open, two tabs, the bench's in front, `bandgap~.sch` there, the state saved.
- Which questions of Quit that hold no grab were DRIVEN: the form `Save State` (S4, the two
  probes above); the box of issue 1979 (row **D7** of `test_ase_run_asks_at_close_1979`: a
  clean sheet edited while the box is up, `Stop it and close`, the quit asks about the sheet,
  Cancel keeps it). NOT driven: `A campaign is running`. By reading it is the same road as
  the box of issue 1979: its `Stop it and close` runs the door script again from its first
  question (`ase::ui::campquit_close_when_ended`), so that Quit looks at everything afresh.
- D7 is a guard for that claim: on the pass-1 tree the door was already pressed again from
  its first question; it is red there only for the box's words (F5).

**F2, REPAIR (rule 2: nothing answered No is dropped, no autosave file removed, before the
Quit is sure to end).** `quit_carry` (and `hierarchy_carry` for Ctrl-w, the sibling) now go in
three steps: `hierarchy_saves_can_write` tests every Yes that waits for the walk with the
save's own test (`save_file_unwritable`: the file, or the folder it would be made in) and ends
the close THERE with the save's own sentence (`save_unwritable_alert`) and one line in the
Command window that names what to do; then `hierarchy_carry_saves` makes the saves, in every
window, and removes nothing (a sheet answered No that the walk has to leave keeps its autosave
file; the path `xschem backup drop` would have removed is asked from the engine, `xschem
backup droppable`, and noted); only then are the noted files removed and
`hierarchy_carry_drops` drops what was answered No in every window, the other tabs' included.
- Rows: **W1** (the reader's row A: inside the edited block, No, Yes for the bench above, its
  file read-only; Quit), **W2** (the same at Ctrl-w's road), **W2b** (the file writable
  again: saved, then the block's file removed), on both arms; **W3** (the reader's row C: the
  sheet answered No is in the pressed tab, the save that cannot happen in another tab that is
  down in a block), on a display. All four red on the pass-1 tree (W2b there because W2 had
  moved the window).
- The reader's probe `Qv/p1_failsave.tcl` against the repair (`Qv/logs/p1_failsave.after.log`;
  pass 1's kept as `.after.pass1.log`): rows A, B, C, D, E `diff: SAME` (pass 1: A, B and C
  moved the window, A lost the block's edit and autosave file, C removed the pressed tab's
  autosave file); rows F (all Yes) and G (a mix, with a sheet answered No below one answered
  Yes) leave the same files on disk as before and no autosave file.
- What can still fail after the test is in the issue file's Limits in plain words (the write
  itself: the disk fills, the rights change in between).
- The cure the new Command-window line names (`Go up to it (Ctrl-e), then File > Save as; or
  answer No for it.`) was NOT followed by hand.

**F3, NOT BUILT.** Not touched.

**F4, REPAIR** (inside its 45 minutes). The rows of the four suites drive the road Quit takes
today:
- `test_ase_dirty` DR12, DR13, DR14: `ase::ui::close_ask_sessions`. DR12 (Cancel aborts, the
  window survives, still dirty) and DR14 (no ASE window: nothing asked) keep their claims.
  DR13's claim "No closes the session window and unregisters it" no longer exists: the answer
  is only noted. The row now reads that No lets the quit go on and closes nothing; that a
  later Cancel finds the session as it was is held by rows **S1** and **S2** of
  `test_quit_asks_first_1978`.
- `test_ase_simchoice_1395` Q5, Q6, Q7, `test_ase_simdlg_0937` S43, `test_ase_rundir_1704`
  RD13: `ase::ui::close_ask_each`, the loop `ase::ui::close_ask_sessions` runs (these rows
  run with no Tk, where `close_ask_sessions` itself asks nothing). Each keeps its claim; the
  second half of Q6 ("No lets the quit proceed, closing it") reads "the answer closes
  nothing", held as DR13's; before Q7 the session of Q6 is saved, so that nothing dirty is
  left, as the row's claim needs.
- Then `quit_ask_others` and `ase::ui::prompt_all_on_quit` went, and the two C comments name
  the road of today. Not looked for outside `src`, `tests` and `doc/claude/specs`: older
  receipts and issue files that name the two procs are history and were left.

**F5, REPAIR.** Issue 1978 says what is true now for a `Yes` (the sheet on screen: at once; a
sheet above: when the closing starts, after the test; nothing dropped before the last save),
has a paragraph for the look after the last question, and new Limits. The quiz question
`quit-asks-first-closes-after` says the same and its proof names the new procs and their
order; `close-from-block-cancel-keeps-level`'s proof names `hierarchy_carry_drops` (the walk
moved there; it would have gone red). The box of issue 1979 says at File > `Quit Xschem`:
`Quit again when it has ended; xschem does not end by itself.` and `Then the quit goes on: it
asks about unsaved changes as at any other time, and xschem ends.`; at the close button its
words are as they were (`ase::ui::lbl_runquit_text` takes the door; a box that is up when the
other door is pressed takes that door's words). Rows D1, D4, D6, D7 read the Quit words, D2
and D3 the close button's. Issue 1979 quotes both. No new quiz question: the topic `Leaving
xschem` is full (six); the look after the last question is in the `why` of
`quit-asks-first-closes-after`.

**F6, REPAIR.** Rows for F1 and F2 as above. **X1**: a second xschem is started by the suite
on a folder of its own (a child process, on a display), edits four sheets in three tabs (in
the edited block with the bench edited above; two more tabs), answers Yes, No, Yes, No at
`quit_xschem` and ends by itself; the suite reads afterwards: exit status 0, the order of the
questions, four autosave files before, the block and the second tab's sheet saved, the bench
and the third tab's sheet as they were, no autosave file left. Green on the pass-1 tree too:
it is the guard the reader asked for, not a row that saw a defect. Row N1 of the 1979 suite
says in its comment that it is a guard.

**The row for the join with item A: T7.** Quit pressed with the SECOND tab in front and an
edit in the first: `Ask Save` for the first, in front while asked; Cancel: both tabs, the
second in front and current again, the first with its edit and its autosave file. Green on
the pass-1 tree too (a guard).

### What changed in pass 2 that nobody asked for

- Ctrl-w's road got the same test and the same order as Quit (the sibling: row W2).
- One more line in the Command window (`Quit:` / `Close: stopped before anything was closed
  or dropped. ...`), beside the save's alert.
- At a look after the first, a tab is brought to the front again only if it has something
  new to ask.
- `xschem backup droppable`, a new subcommand that reads only.

### Gaps of pass 2

- `A campaign is running` with an edit made while it is up: by reading only (above).
- The user's own X server: every box under openbox on Xvfb, as in pass 1.
- A session window opened, or a tab made, while a question is up: by reading (the look reads
  every window and session there is then); only "a clean tab edited meanwhile" was driven.
- An edit made in a sheet already answered No is not asked about again (its edits are
  dropped, as the answer says): written in the issue's Limits; the user's to change.
- The reader's two run folders in `Qv/uf/` and mine in `Q/uf/` and `Q/J/` are left (each a
  copy of the scratch workarea, about 18 MB).
- The autosave file of a sheet answered No that the walk had to leave is removed by path
  (`file delete`) once the saves are made; what a killed process may have left beside it (a
  `.part` file, issue 1958) is not swept there, as `xschem backup drop` would.
- I wrote in the reader's folder `/home/analog/gbs15/R8/Qv/logs/` (its own launcher `run.sh`
  writes there): the two logs of the reruns, and the reader's two logs of pass 1 copied beside
  them as `*.after.pass1.log`.

### What was run, both arms (the last pass, after the last change)

Each suite alone through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private
tests/headless/run_suites.sh [--nogui] <suites>` (`/home/analog/gbs15/R8/Q/final3.sh`; logs
`logs/final3-gui.log`, `logs/final3-nogui.log`; 01:14 to 01:21 on 8 December, load average
15 to 17; no timeout, nothing rerun but the quiz fence, below). No full regression was run.

Display arm, `RESULT: 16/16 runs passed`: `test_quit_asks_first_1978` (26 checks),
`test_ase_run_asks_at_close_1979` (10), `test_close_other_window_1720` (137),
`test_drag_abort_backup_1716` (112), the four suites of F4: `test_ase_dirty` (41),
`test_ase_simchoice_1395` (31), `test_ase_simdlg_0937` (55), `test_ase_rundir_1704` (62);
`test_ase_campaign_form_and_close_1966` (25), `test_file_doors_ask_1959` (63),
`test_hier_close_prompt`, `test_hier_walkup`, `test_netlist_holds_window_1924` (133),
`test_save_unwritable_says_1960` (18), `test_ase_stopped_run_and_exit_1964` (20),
`test_ase_campaign_stop_and_front_1946` (38).

Without a display, 20 of 21 passed and 2 skipped themselves; the one red was mine and is
repaired: `test_quit_asks_first_1978` (13), `test_ase_run_asks_at_close_1979` (4),
`test_drag_abort_backup_1716` (74), `test_ase_simchoice_1395` (31), `test_ase_simdlg_0937` (5),
`test_ase_rundir_1704` (40), `test_ase_campaign_form_and_close_1966` (2),
`test_file_doors_ask_1959` (16), `test_hier_close_prompt`, `test_hier_walkup`,
`test_netlist_holds_window_1924` (17), `test_save_unwritable_says_1960` (10),
`test_walk_keeps_unsaved_edit_1936` (110), `test_ase_stopped_run_and_exit_1964` (15),
`test_ase_campaign_stop_and_front_1946` (18), `test_backup_recovery`, `test_issue_stamp` (102),
`test_home_isolation` (123), `test_ase_saved_results_1705` (79),
`test_registered_banner_1626` (10); `test_close_other_window_1720` and `test_ase_dirty` skip
themselves without a display.
THE RED: `test_startup_quiz`, `RESULT: 2 FAILED (419 passed)`, both on the question this pass
rewrote (`quit-asks-first-closes-after`): row A9, its explanation was over the budget of 420
characters; row A15, its proof did not hold (a clause that forbade the text `xschem backup
drop` in `hierarchy_carry_saves` met `xschem backup droppable`, and a `P_order` written over
two lines is two commands). The explanation was cut to 384 characters and the proof
corrected; only `src/startup_quiz_bank.tcl` changed after the pass above. Then, as the last
step, the fences again without a display (`logs/final3-fences-last.log`), `RESULT: 5/5 runs
passed`: `test_issue_stamp` (102), `test_home_isolation` (123), `test_startup_quiz` (421),
`test_ase_saved_results_1705` (79), `test_registered_banner_1626` (10).
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

The new rows on the pass-1 tree (`logs/p2-*-PASS1.log`): `test_quit_asks_first_1978` on a
display `RESULT: 5 FAILED (21 passed)`: W1 W2 W2b W3 S4; without one W1 W2 W2b;
`test_close_other_window_1720` 1 FAILED: Q5; `test_ase_run_asks_at_close_1979` D1 D4 D6 D7
(the Quit door's words). T7 and X1 are green there (guards).

### Files changed, the last state (`git status --short`)

```
 M doc/claude/TEST_LESSONS.md
 M src/ase_window.tcl
 M src/save.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xinit.c
 M src/xschem.tcl
 M tests/headless/test_ase_dirty.tcl
 M tests/headless/test_ase_rundir_1704.tcl
 M tests/headless/test_ase_simchoice_1395.tcl
 M tests/headless/test_ase_simdlg_0937.tcl
 M tests/headless/test_close_other_window_1720.tcl
 M tests/headless/test_drag_abort_backup_1716.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1978-quit-asks-all-its-questions-first-and-closes-afterwards.md
?? doc/claude/issues/1979-a-simulation-under-way-is-asked-about-at-quit-and-at-the-close-button.md
?? doc/claude/left_1915_batch/receipts/R8-Q-fix.md
?? tests/headless/test_ase_run_asks_at_close_1979.tcl
?? tests/headless/test_quit_asks_first_1978.tcl
```

### What the driver must decide after pass 2

1. Three C files are changed now (one new read-only function and subcommand, two comments):
   the join with items A and S meets `src/save.c` and `src/scheduler.c`; `save()` in
   `src/actions.c` is not touched. The binary must be rebuilt where this lands.
2. Rows of four more suites of other issues were changed (F4), and `quit_ask_others` and
   `ase::ui::prompt_all_on_quit` are gone: any other item of this round that still calls
   either will raise.
3. `A campaign is running` with an edit made while it is up was not driven (by reading only).
4. An edit made in a sheet already answered No is not asked about again: the user's to change.
5. A look for the user on their own X server, as the reader says: one minimized window with
   an edit, Quit pressed in another.

## Pass 3

Carried out on 8 December 2026 from 01:45 (25 minutes given), after the reader's closing read
of pass 2 (`/home/analog/gbs15/driver/verify8_Q.md`, section `Closing read of pass 2`: both
repairs held; four LOW, C1 to C4). Kept to the four points. Not committed. No C file was
touched and nothing was rebuilt: the binary is the one of 01:04.

### What changed, the whole of it

- `quit_ask_all` (src/xschem.tcl), the only proc changed; no argument changed.
- `tests/headless/test_quit_asks_first_1978.tcl`: one group, L, with one row, L1.
- `doc/claude/issues/1978-*.md`: one sentence in "What it does now", two Limits points.
- this receipt.
The lists of procs and files of `## Pass 2` stand otherwise.

### Per point

**C2, REPAIR.** At its bound the look-again STOPS the Quit. `quit_ask_all` notes whether a
look asked nothing (`settled`); when the last look it allows still asked something it returns
`cancel`, as a Cancel does (nothing closed, nothing answered No dropped, the tab Quit was
pressed in in front), and says once in the Command window, as the product prints it:
`Quit: stopped; nothing was closed and nothing answered No was dropped. Sheets or sessions
kept changing while Quit asked about them, look after look. Stop what changes them, then quit
again.` It used to return its plan, and the closing started on it.
- Row **L1** (both arms): the sessions' part of every look is stood in for and draws a new
  wire on the sheet each time, so the sheet, saved at its Yes, reads modified again after
  every answer; every question gets Yes. The row reads: the questions were bounded (more than
  one, fewer than the 400 answers on hand) and one per look, xschem is not ended, the window
  is on its sheet with the last edit unsaved, the Command window was told once, in those
  words. The stand-in for `ciw_echo` ends with `return`.
- Seen red on the tree as handed back after pass 2 (that pass's `src/xschem.tcl` as a share
  directory, `/home/analog/gbs15/R8/Q/share_p2`; `logs/p3-1978-gui-PASS2.log`,
  `p3-1978-nogui-PASS2.log`): `RESULT: 1 FAILED`, L1, on both arms. On a display xschem ended
  (once) after the last look and nothing was said; without one the teardown raised and
  nothing was said.
- The cure the sentence names (stop what changes the sheets, quit again) was not followed by
  hand: no user's action reaches the bound.

**C1, no build.** The Limits point of issue 1978 stands (an edit made in a sheet already
answered `No` is dropped as answered, and the sheet is not asked about a second time) and now
says why and what it would take: a reliable mark exists only in the engine (`modify_seq` with
`cur_undo_ptr`), nothing reads it out, the autosave file's size and time are no mark; it is a
card of its own.

**C3, no build.** One Limits point in issue 1978: after the cure's `Save as` into another
Library the autosave file of the sheet's old place stays and is offered at the next opening
of the old sheet; older than this issue; a card, for the join with item A.

**C4, kept.** Nothing done.

### What was run, both arms (the last pass, after the last change)

Each through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private
tests/headless/run_suites.sh [--nogui|--logdir] <suites>`; no timeout. No full regression.

First run (`/home/analog/gbs15/R8/Q/final4.sh`, 01:46 to 01:49, load average 14 to 15; logs
`logs/final4-*.log`): display arm `RESULT: 3/3 runs passed`: `test_quit_asks_first_1978`
(27 checks), `test_ase_run_asks_at_close_1979` (10), `test_close_other_window_1720` (137);
without a display `7/7 runs passed (1 skipped)`: the two suites (14 and 4), the 1720 suite
skips itself, and the five fences.
ONE RED, MINE, in the run with the action log on (`run_suites.sh --logdir
test_quit_asks_first_1978`, `logs/final4-logdir.log`): row L1 counted 51 lines told to the
Command window where it expected one. With the action log on every command of the row's
stand-in (the wire it draws at each look) is told to the Command window as well (COMMON.md,
point 27). The row now counts the lines that begin `Quit:`; the product was not changed.

Then, after that last change (`final5.sh`, 01:49 to 01:51; logs `logs/final5-*.log`):
`test_quit_asks_first_1978` on a display 27 checks, pass; with `--logdir` 27, pass; without a
display 14, pass; and the five fences once more, `RESULT: 6/6 runs passed` with it:
`test_issue_stamp` (102), `test_home_isolation` (123), `test_startup_quiz` (421),
`test_ase_saved_results_1705` (79), `test_registered_banner_1626` (10).
`test_ase_run_asks_at_close_1979` and `test_close_other_window_1720` were not run again
after the row's correction: nothing they read changed.
Row L1's red on the pass-2 tree was seen before its count was narrowed to the `Quit:` lines;
there nothing is said at all, so the narrowed row is red there for the same fields.

### What the driver must decide after pass 3

1. Nothing new to rule. C1 and C3 are cards (written in issue 1978's Limits); C4 is kept.
2. For the join: `quit_ask_all` changed once more (its bound), and the 1978 suite has one
   more group (L); `git status --short` names the same files as after pass 2.

