# 1783 — window-close neighbours of issue 1720: Quit asks twice, a tab that is not current is refused without the cure, and a toplevel destroyed from Tcl keeps its context

**STAMP:** `v1 claim=open tree=21480dcfc stamped=2026-11-28 fix=untried open=6 by=backlog1128-driver`

Found on 2026-11-28 by crew B of the backlog batch while it repaired the close button of a
window that is not the current one (issue 1720). Each has another cause than that issue, so
none was repaired there. What issue 1720 itself still leaves (the main window's close button
and menus with a separate window current, a key typed in a window the pointer has not entered)
is in that file, not here. Receipts with the measurements:
`doc/claude/backlog_1128_batch/receipts/B-fix.md`, `B-verify.md` and `B2-fix.md`.

All of these were measured on a private display with the fixture of
`tests/headless/test_close_other_window_1720.tcl` (a main window on `tb_bandgap.sch`, more
windows on `bandgap.sch`), on the base `21480dcfc` and on the repaired tree alike unless said.

## 1. Quit asks twice about the window it is pressed in

Three modified sheets (main, `.x1`, `.x2`), `.x1` current, `quit_xschem`: answer No at
`Save changes before quitting?` for `bandgap.sch`, and the next dialog is
`bandgap.sch: UNSAVED data: want to exit?` on the same window.

Cause, by reading: No in `hierarchy_close` runs `xschem backup remove` and leaves the sheet
modified, and `quit_xschem` forces `destroy_all` only when no other window is open. Quit from
the main window with other windows open was read, not measured.

## 2. `xschem new_schematic destroy <tab> {}` for a tab that is not current refuses on stderr only

Tabbed interface on, a second tab open, main current: the command answers the unchanged count,
closes nothing and raises no Tcl error. `destroy_tab()` prints `must be in this tab to destroy`
and does not say what to type (`xschem new_schematic switch <tab>` first).

## 3. A toplevel destroyed from Tcl leaves a context nothing can close

`destroy .x1` (the Tk window, not the xschem verb) leaves its context behind: `xschem windows`
and `xschem new_schematic ntabs` still count it, and `switch` and `destroy` refuse it. Row `X6`
of the 1720 suite uses that state as its fixture and runs last for that reason.

## 4. Quit's closing of the other windows ends a live drag with the wrong window's Tcl settings

`destroy_all_windows()` and `destroy_all_tabs()` switch only the C context before
`end_live_fluid_drag()`, so the drag's end reads the per-window Tcl settings of the window Quit
was pressed in. Read, not measured: rows `K14` and `K17` of `test_drag_abort_backup_1716` pass,
so the drag is ended and asked about. `destroy_window()` switches both sides since issue 1720.

## 5. The prompt of a window one level down names the cell on screen, not the one that holds the edit

A second window on `bandgap.sch`, edited, then descended into `x1`; main current; that
window's close button. The prompt says `bandgap_opamp.sch: UNSAVED data: want to exit?`
although `bandgap_opamp.sch` is clean and `bandgap.sch` holds the edit. The wording is the old
one (`get_cell [xschem get schname] 0`); the base asked nothing and closed.

Cure, not tried: name the first modified cell on the way up.

## 6. Without a display, `xschem new_schematic destroy <window> {}` of another window closes nothing

The answer is the unchanged count and the window is still listed, on both trees. The close arm
of `destroy_window()` needs the Tk window to go on.

## Seen and left: two prompts for one window through Quit

While the `UNSAVED` prompt of a window is up, a second press of its close button is ignored and
a `destroy_all force` from a script is survived (rows `N1` to `N3` of the 1720 suite). Not
measured: Quit's own prompt for a window whose prompt is already up. No pointer or key reaches
Quit through the dialog's grab, so only a script gets there.
