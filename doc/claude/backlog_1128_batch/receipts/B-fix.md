# Receipt B-fix — issue 1720, closing a window that is not the current one

Crew B, fix agent, 2026-11-28. Clone `/home/analog/bk20` on `21480dcfc`, work left uncommitted.
Base build `/home/analog/bkb`, never edited. Probes and logs: `/home/analog/bks/B/`. Throwaway copy
for the breaks: `/home/analog/bk20v` (left in place).

Every xschem in this receipt was started through `env -u DISPLAY AUDIT_DISPLAY=private` and
`tests/headless/run_suites.sh` or `tests/headless/gated_xschem.sh`: a private Xvfb from `:200` up
with openbox, or no display. No full regression was run. Nothing was committed, stashed or reset.

## What changed

`src/xinit.c`, `destroy_window()`. It looks up the context of the window it is given before
anything else. When that context is not the current one it saves the current context's Tcl side
(`save_ctx`), makes the window's context current (`xctx`, then `restore_ctx` and
`housekeeping_ctx`, the way `switch_window()` does it), and only then ends a live fluid drag
(`end_live_fluid_drag()`, now for any window, not only the current one), reads
`hierarchy_modified()` and shows the prompt. So the modified check, the cell name in the prompt and
the prompt's `-parent` are the closed window's. The window's `semaphore` is held around the
`tk_messageBox` call, as `destroy_all_windows()` does, so that nothing switches the context while
the dialog is up. A window that stays after Cancel saves its Tcl side (`save_ctx`). The tail of the
function is as it was: it puts back the context that was current (or, when that one was closed,
what the code chose before). A path that names no window is now refused before anything is asked;
it used to ask about the current window and then find nothing to close. The one `return` in the
middle of the close arm (the Tk window is gone although the context exists) now falls to the tail
when the context was switched, so the context that was current is put back there too.

`src/xinit.c`, `destroy_all_windows()` and `destroy_all_tabs()`: one line each, the current
context's Tcl side is saved before the loop. Their tails run `restore_ctx` for the context left
current, exactly like the tail of `destroy_window()`, and with no save before it that brought back
what the context held when it was last left (measured, see band U below).

`src/xschem.tcl`, `build_widgets`: the close script of every window other than the main one is
`xschem new_schematic destroy <window>.drw {}`, with the tabbed interface on as well as off. With
it on the script used to be `xschem exit closewindow`, which closes the current context. The main
window's two scripts are untouched.

Comments only: `src/callback.c` (the header of `end_live_fluid_drag()` lists its callers),
`src/scheduler.c` (the `exit` arm said "a window's close button", it is the main window's now),
`tests/headless/test_drag_abort_backup_1716.tcl` (two comments that named the old script).

New: `tests/headless/test_close_other_window_1720.tcl`, registered in `dcases` of
`tests/run_regression.tcl` beside `test_drag_abort_backup_1716`, with a note under the list. The
issue file `doc/claude/issues/1720-*.md` is updated; `tclsh tests/headless/issue_stamp.tcl` answers
`ISSUE-STAMP: ok (0 problems)`.

Both changes in `src/xinit.c` stay inside `destroy_window()`, `destroy_all_windows()` and
`destroy_all_tabs()`.

## What was measured

The issue's table on the base. `cd /home/analog/bkb && env -u DISPLAY AUDIT_DISPLAY=private
XSCHEM_TEST_SCRATCH=/home/analog/bks/B/scratch timeout 400 tests/headless/gated_xschem.sh --pipe -q
--nolog --script /home/analog/bks/B/probe_table.tcl`, log `probe_table.base.log`. The main window
holds `tb_bandgap.sch`, a second window made with `xschem new_schematic create_window` holds
`bandgap.sch`, the main window is made current with `xschem new_schematic switch .drw`, and the
second window's `WM_DELETE_WINDOW` script is evaluated. With the tabbed interface off the base
gives the three rows of the issue: no prompt and the edited window closed with only its `~`
keeping the edit; a prompt `tb_bandgap.sch: UNSAVED data: want to exit?` on `.` for a clean window,
which Cancel keeps; a window with a live `m` move closed silently, no `~`. With the tabbed interface
on (first run of this probe, which set the variable without `setup_tabbed_interface`; the window's
own script is the same either way) the base drops the MAIN window's schematic instead and moves
`bandgap.sch` into the main window: no prompt when the main window is clean, and a prompt naming
`tb_bandgap.sch` when it is modified, whose OK loses the main window's edit.

The same probe on the crew's clone, log `probe_table.fix.log` (taken before the last two small
changes, the suite below is the standing measurement): for both settings of the tabbed interface
an edited or dragging second window gives one prompt `bandgap.sch: UNSAVED data: want to exit?`
with parent `.x1`, Cancel keeps it and OK closes it, the main window is current afterwards and
still holds `tb_bandgap.sch`; a clean second window closes with no prompt while the main window
keeps its modified flag and its `~`.

The family, probe `/home/analog/bks/B/probe_family.tcl`, run on the base and on the clone (logs
`probe_family.bkb.log`, `probe_family.bk20.log`, extracted to `fam.bkb.txt` and `fam.bk20.txt`,
which `diff` finds identical; taken before the two `destroy_all` lines went in, which change no
prompt). Each line is for the tabbed interface off with windows, on with tabs, and on with a
separate window.

- `xschem new_schematic destroy_all` from a clean main window with the other one modified: one
  prompt naming `bandgap.sch`, on `.x1` for a window and on `.` for a tab; Cancel keeps it, OK
  closes it. It asks about what it drops.
- `destroy_all` from the clean other window with the main window modified: no prompt, the others
  close, the main window stays modified with its `~`. Right, the main window is not dropped.
- Quit (`quit_xschem`) from the second of three modified sheets, `ask_save` answered No and every
  box Cancel: `ask_save` names `bandgap.sch`, then boxes for `bandgap.sch`, `bandgap_opamp.sch` and
  `tb_bandgap.sch`, each on its own window. Every sheet is asked about. With every box OK xschem
  exits once.
- The main window's close button with the tabbed interface off, the other window current: the
  script switches to `.drw` first. A clean main window is dropped without a prompt and the other
  window's schematic is moved in; a modified main window gives a prompt naming `tb_bandgap.sch`.
  Right.
- The main window's close button with the tabbed interface on and a TAB current: it asks about
  and closes that tab, which is the tab on the main canvas. By design.
- The main window's close button with the tabbed interface on and a SEPARATE WINDOW current: it
  asks about and closes the separate window. See "New defects" below; not repaired.
- A tab's Close in its context menu (`tab_ctx_cmd <tab button> close`) from another tab: one
  prompt naming the tab's cell. Right, it switches to the tab first.
- `xschem new_schematic destroy <tab> {}` for a tab that is not current: answers the tab count,
  asks nothing, closes nothing (`destroy_tab()` prints `must be in this tab to destroy` on
  stderr).

The Tcl side of a context that stays, probes `probe_u2.tcl` and `probe_u3.tcl`. On the base, a
window's own close cancelled leaves `search_value` (one of `tctx::global_list`) empty after it was
set in that window, tabbed interface off and on (`probe_u2.bkb.log`). On the clone before the two
`destroy_all` lines, `xschem new_schematic destroy_all` cancelled at the other one's prompt does
the same to the main window's `search_value`, for windows, tabs and a separate window under the
tabbed interface (`probe_u3.bk20.log`).

## The suite

`tests/headless/test_close_other_window_1720.tcl`. Display arm, `cd /home/analog/bk20 && env -u
DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh test_close_other_window_1720`:
`PASS ... RESULT: ALL PASS (34 checks)` (logs `suite.fix.d5.log` and, on the final build,
`final.test_close_other_window_1720.d.log`). Without a display, the same with
`--nogui`: `SKIP ... (self-skipped: no X — nothing ran)`, one `skip:` line naming the rows, no
check; that arm has nothing to run, the close button, its prompt and the live drag all need Tk, so
the suite is registered in `dcases` alone. Its raw output on both arms was scored with
`banner_complete`, `banner_died` and `regression_case_failed` sourced from `tests/banner_rule.tcl`:
1, 0, 0 on each (logs `suite.final.raw.d.log`, last line `RESULT: ALL PASS (34 checks)`, no `skip:`
line; `suite.final.raw.n.log`, last line `RESULT: SKIP (no X)`, one `skip:` line).

Registration: the `dcases` list of `tests/run_regression.tcl` goes from 90 entries on the base to
91 (counted from `set dcases [list` to the first line with no trailing backslash), `info complete`
of the file is 1. For the driver's trailer: one more case and one more block, and no `skip:` line
from this suite on the display arm.

Red first, the same file with the base's binary: `cd /home/analog/bkb && env -u DISPLAY
AUDIT_DISPLAY=private timeout 400 tests/headless/gated_xschem.sh --pipe -q --nolog --script
/home/analog/bk20/tests/headless/test_close_other_window_1720.tcl`, log `suite.base.final.d.log`:
`RESULT: 21 FAILED (13 passed)`. Red on the base: `T1` to `T6` with the tabbed interface off and
on, `T0.on`, `U1`, `U1c`, `U2.off`, `U2.on`, `U3.off`, `U3.on`, `X1`, `X2`. Green on the base, and
said so in the suite's header: `T0.off` (with the tabbed interface off the close script was
already the one asserted) and the twelve fixture legs whose names end in `.f`, which assert what
the fixture was before the press (the other window modified with its edit in the `~`, the drag
live with the sheet reading clean, the main window current), not what the product owes.

Two things about the rows that a reader should know. `X2` sends the Enter with `event generate`
from inside the stand-in for `tk_messageBox`; whether a real pointer can reach another canvas
through the real dialog's grab was not measured. And on the base `X2` is red because no prompt
appears at all; the row that shows the semaphore itself is the break `b4` below.

## Breaks made on purpose

In `/home/analog/bk20v`, one at a time, each rebuilt (no compiler warning in any of them) and the
suite run on the display arm; tool `/home/analog/bks/B/breaks.sh` with `breaks.py`, logs in
`/home/analog/bks/B/breaks/`, verdicts in `breaks/summary.txt`. The unbroken copy passes there.

The whole table was run twice: once before row `U3` and the two `destroy_all` lines existed, and
again on the final code; the red rows of the first nine breaks were the same both times.

- `b1`, `destroy_window()` without the `save_ctx` of the current context before the switch: `U1`,
  `U1c` red.
- `b2`, without `restore_ctx` and `housekeeping_ctx` for the window being closed: `U1c` red (the
  window that stays ends up with the main window's value of the setting).
- `b3`, without `end_live_fluid_drag()`: `T5.off`, `T6.off`, `T5.on`, `T6.on` red.
- `b4`, without the two `semaphore` lines: `X2` red.
- `b5`, without the `save_ctx` of a window that stays: `T5.off`, `T5.on`, `U2.off`, `U2.on` red.
- `b5b`, that save made only for a window that was not current: `U2.off`, `U2.on` red.
- `b6`, without the early refusal of a path that names no window (the switch then guarded so that
  it does not crash): `X1` red.
- `b7`, `build_widgets` with the old choice of script (the window-named script only with the
  tabbed interface off): `T0.on` and `T1.on` to `T6.on` red.
- `b8`, without the switch to the closed window's context: `T1` to `T6` off and on, `U1c`, `X2`
  red.
- `b9`, `destroy_all_windows()` without its `save_ctx`: `U3.off` red.
- `b10`, `destroy_all_tabs()` without its `save_ctx`: `U3.on` red.

Not held by any row: the `if(!other) return; close = 0;` lines in the close arm of
`destroy_window()` (the context exists and its Tk window does not; I found no way to reach that
state), and `housekeeping_ctx` on its own (break `b2` takes it out together with `restore_ctx`).

## Other suites

All on the crew's clone as it stands now (run once before the two `destroy_all` lines went in and
again after, with the same counts), through `run_suites.sh` with `env -u DISPLAY
AUDIT_DISPLAY=private`; logs `final.*.log`. Display arm: `test_drag_abort_backup_1716` 111 checks (its rows `K14` to `K17` close
windows and tabs with a live drag), `test_close_window_restores_prev_tab` 4,
`test_multi_window` 15, `test_close_window_force` pass (its banner carries no count),
`test_cmdmode_descend_0201` 130, `test_viewjob_silence` 31, `test_wave_viewer` 536. Without a
display: `test_drag_abort_backup_1716` 73, `test_selflog_grep_guard` 391, `test_issue_stamp` 102,
`test_close_window_force` self-skips, and `test_multi_window` answers `NORESULT (exit 0 — binary
never reported)`, which the base build answers too (it is not registered and prints nothing without
a display; those last two were run before the `destroy_all` lines only).

Build: `make -C src` in the clone recompiled `xinit.c`, `callback.c` and `scheduler.c` with no
warning. A full rebuild of the same final sources in the throwaway copy (the four changed files
compared equal with `cmp`, then `touch src/*.c`, log `make.full.final.bk20v.log`) prints six
warnings, all
`discards 'const' qualifier`: one in `actions.c`, one in `util.c`, one in `save.c`, three in
`token.c`.

## Left

- The main window's close button with the tabbed interface on (first defect below) is measured
  and not repaired.
- A waveform viewer's close button was not measured. It runs the same script and the same
  `destroy_window()`. Read in `src/scheduler.c`, not run: with the old script, the tabbed
  interface on, the main window current and only viewers open beside it, `xschem exit closewindow`
  would have taken its clear-or-quit arm (the guard of issue 0847) instead of closing the viewer.
- The suite was not run on `:0` or on the dev display; the brief forbids both to a crew.
- No tip-of-the-day question: this is a repair of a close that asked the wrong question, not a new
  feature. The bank has no question that names these scripts (`/usr/bin/grep -c` for
  `closewindow`, `new_schematic destroy`, `UNSAVED` in `src/startup_quiz_bank.tcl`: 0), and
  `test_startup_quiz` was not run.
- `doc/claude/TEST_LESSONS.md` was not edited, to keep three crews off one file. Two lessons for
  the driver to add: a suite that flips `tabbed_interface` must also call
  `setup_tabbed_interface`, as the View menu does, or the main window keeps the other mode's close
  script (my first family probe measured the wrong script that way); and the wire count of a sheet
  as loaded is not the count of `N` lines in its file (a load splits wires at connections), which
  made my first expected values wrong.
- The stage took well over its 45 minutes.
- Seen, not touched: `/home/analog/bkb` holds two ignored files, `untitled~.sch` and
  `untitled-1~.sch`, each with the one wire `N 0 0 100 0`. This crew's scripts draw no such wire
  (theirs is `2000 2000 2100 2000`, in copies under a scratch directory) and the same scripts
  left no such file in `/home/analog/bk20` or `/home/analog/bk20v`, so they look like another
  crew's run of the base build.

## Decisions that are the user's

- What the main window's close button should close when the tabbed interface is on and a separate
  window is the current context. Today it closes that separate window. The reading that matches
  the rest of this repair is: the tab in front on the main canvas, asked about first.
- OK at `UNSAVED data: want to exit?` leaves the `~` backup on disk (measured for a window's own
  close on the base, and unchanged). So the next open of that cell offers crash recovery for an
  edit the user chose to drop. Whether OK should remove the `~`, as No does in the Save / No /
  Cancel dialog of `hierarchy_close`, is not for a crew to decide. Rows `T2` and `T6` assert the
  `~` as it is today.

## New defects, each with a reproduction (none filed, no number minted)

1. **Tabbed interface on: the main window's close button closes a separate window that is
   current.** Display, tabbed interface on, main window on a clean `tb_bandgap.sch`: `xschem
   new_schematic create_window {} <bandgap.sch>` (the new window is current), `xschem wire 2000
   2000 2100 2000` there, then evaluate `[wm protocol . WM_DELETE_WINDOW]` (it is `xschem exit
   closewindow`). Result on the base and on the clone: a prompt `bandgap.sch: UNSAVED data: want
   to exit?` on `.x1`; OK closes the separate window and the main window stays. With the separate
   window clean and the main window modified: no prompt, the separate window closes. Nothing is
   lost silently, the wrong sheet is closed. Same root as the script repaired here (`xschem exit
   closewindow` acts on the current context); the cure needs the tab that is in front on the main
   canvas (`get_drw_front_win()` in `src/xinit.c` knows it, no Tcl command answers it), and the
   two places that install the script are `setup_tabbed_interface` and `build_widgets`.
2. **Quit asks twice about the window it is pressed in when other windows are open.** Three
   modified sheets (main, `.x1`, `.x2`), `.x1` current, `quit_xschem`, No at `Save changes before
   quitting?` for `bandgap.sch`: the next dialog is `bandgap.sch: UNSAVED data: want to exit?` on
   the same window. Cause, read: No in `hierarchy_close` runs `xschem backup remove` and leaves the
   sheet modified, and `quit_xschem` forces `destroy_all` only when no other window is open.
   Measured on both trees for a Quit from the second window; the same double question for a Quit
   from the main window was read, not measured.
3. **`xschem new_schematic destroy <tab>` for a tab that is not current refuses on stderr only.**
   Tabbed interface on, a second tab open, main current: `xschem new_schematic destroy .x1.drw {}`
   answers `1`, closes nothing, raises no Tcl error; `must be in this tab to destroy` goes to
   stderr and does not say what to type (`xschem new_schematic switch .x1.drw` first).
4. **`destroy_all_windows()` and `destroy_all_tabs()` end another window's live drag with only the
   C context switched.** Read, not measured: `end_live_fluid_drag()` then runs with the current
   window's per-window Tcl settings, where `destroy_window()` now restores the closed window's
   first. `test_drag_abort_backup_1716` rows `K14` and `K17` pass, so the drag is ended and asked
   about; what could differ is a setting that the two windows hold differently.
