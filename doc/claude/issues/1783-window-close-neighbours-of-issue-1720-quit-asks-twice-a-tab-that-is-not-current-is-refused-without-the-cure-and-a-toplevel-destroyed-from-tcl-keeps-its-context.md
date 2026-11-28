# 1783 — window-close neighbours of issue 1720: Quit asks twice, a tab that is not current is refused without the cure, and a toplevel destroyed from Tcl keeps its context

**STAMP:** `v1 claim=partial tree=21480dcfc stamped=2026-11-28 fix=partial open=14 by=backlog1128-driver`

Found on 2026-11-28 by crew B of the backlog batch while it repaired the close button of a
window that is not the current one (issue 1720). Each has another cause than that issue, so
none was repaired there. What issue 1720 itself still leaves (the main window's close button
and menus with a separate window current, a key typed in a window the pointer has not entered)
is in that file, not here. Receipts with the measurements:
`doc/claude/backlog_1128_batch/receipts/B-fix.md`, `B-verify.md` and `B2-fix.md`.

All of these were measured on a private display with the fixture of
`tests/headless/test_close_other_window_1720.tcl` (a main window on `tb_bandgap.sch`, more
windows on `bandgap.sch`), on the base `21480dcfc` and on the repaired tree alike unless said.

**Items 1, 5 and 7 are repaired; items 8 to 11 were added by the reviews of that repair.**
Items 1 and 5 by the user's ruling of 2026-11-28 on the rulings page (
https://claude.ai/artifact/Mc4pfEu5VKddoDQdfVphRd: "Repair (a) and (b)"); what was built is written under each. Items 2, 3, 4
and 6 are left filed, by the same ruling.

## 1. Quit asks twice about the window it is pressed in (REPAIRED 2026-11-28)

Three modified sheets (main, `.x1`, `.x2`), `.x1` current, `quit_xschem`: answer No at
`Save changes before quitting?` for `bandgap.sch`, and the next dialog is
`bandgap.sch: UNSAVED data: want to exit?` on the same window.

Cause, by reading: No in `hierarchy_close` runs `xschem backup remove` and leaves the sheet
modified, and `quit_xschem` forces `destroy_all` only when no other window is open. Quit from
the main window with other windows open was read, not measured.

Built: after No at its own question, `quit_xschem` (`src/xschem.tcl`) asks about every OTHER
sheet first (`quit_ask_others`: the engine's question for each other window and tab through
`xschem new_schematic destroy_all keep:<the window Quit was pressed in>`, then the main
window's sheet through `xschem ask_unsaved`), and closes the window Quit was pressed in last,
unasked, only if every one of them agreed. Each sheet is asked about once. A Cancel anywhere
stops the quit and the sheet answered No stays, with its edit. Its `~` is written again when
the Cancel comes from another SHEET's question; a Cancel at the ASE-L session question does
not write it (item 13).
Band `Q` of `tests/headless/test_close_other_window_1720.tcl` (pressed in a separate window,
in the main window, on a tab; Quit from the main window is measured there now).

A first cut marked the sheet clean after No and let the old sweep run. The review found two
ways that dropped a sheet unasked, and one consequence nobody had agreed to; all three are
closed by the flow above and held by rows:

- **Yes, and a save that does not happen** (the file cannot be written, `Save anyway?`
  declined): the sheet was marked clean and dropped. `hierarchy_close` now stops the close or
  quit when the sheet still reads modified after `xschem save`. This also closes the same
  hole, older than this issue, for Quit with one window open and for Ctrl-W
  (`close_schematic_window`). Row `Q4`.
- **Another window became current while the ASE-L prompt was up**: that window was marked and
  closed with no question. The new flow runs only if the window Quit was pressed in is still
  the current one. Row `Q5`.
- **No, then Cancel at another window's question** dropped the first sheet all the same; the
  base asked about it again and a Cancel kept it. Rows `Q1`, `Q2`, `Q3` hold that it stays.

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

## 5. The prompt of a window one level down names the cell on screen, not the one that holds the edit (REPAIRED 2026-11-28)

A second window on `bandgap.sch`, edited, then descended into `x1`; main current; that
window's close button. The prompt says `bandgap_opamp.sch: UNSAVED data: want to exit?`
although `bandgap_opamp.sch` is clean and `bandgap.sch` holds the edit. The wording is the old
one (`get_cell [xschem get schname] 0`); the base asked nothing and closed.

Built: every close asks through one function, `ask_drop_unsaved()` (`src/save.c`), which
names each cell of the hierarchy that holds unsaved edits: the level on screen if it is
modified, then each level above it whose edits this session left in its `~` at descend, the
one on screen first, separated by `, `. With only the level on screen modified the text is
what it was. Band `H` of `tests/headless/test_close_other_window_1720.tcl`.

## 6. Without a display, `xschem new_schematic destroy <window> {}` of another window closes nothing

The answer is the unchanged count and the window is still listed, on both trees. The close arm
of `destroy_window()` needs the Tk window to go on.

## 7. A window's close button pressed while a question of Quit's sweep is up kills xschem (REPAIRED 2026-11-28)

Three modified sheets, Quit's sweep (`destroy_all`) asking about one window; another window's
close button pressed meanwhile and answered OK (a window manager's delete request is not held
back by the dialog's grab). The nested close freed a context the sweep still held, and xschem
died with signal 11, on the tree before this work and after its first cut alike. Measured by
the second review of the rulings' repairs.

Built: while a question of the sweep is up, `destroy_window()` and `destroy_tab()` close
nothing (`sweep_asking`, `src/xinit.c`). Row `N5` of
`tests/headless/test_close_other_window_1720.tcl`.

## 8. Quit answered Yes on a sheet that was edited and then made read-only ends in a Tcl error nobody shows

Both trees; the sheet is kept. Measured by the second review, not repaired.

## 9. A forced `xschem exit closewindow force` one level down with a dirty parent still asks, and Cancel leaves the swap done

Both trees. Measured by the first review (lens A, note 5), not repaired.

## 10. With the tabbed interface on, `destroy_all` drops a separate window's context and leaves its toplevel mapped

Tabs and a separate window open together: unforced `xschem new_schematic destroy_all` goes
through `destroy_all_tabs()`, which deletes the separate window's context and never destroys
its toplevel. A user meets it when Quit's sweep closes a separate window and a later question
is cancelled. Both trees. Measured by the first review, not repaired.

## 11. A context switched by a script while a tab's question is up

The tab still closes on OK and its `~` stays (the question removes nothing once the context
it asked about is no longer current), so the next open offers back edits the user dropped.
`destroy_tab()` holds no semaphore around its question, unlike `destroy_window()`. Only a
script gets there. Measured by the first review, not repaired.

## 12. With tabs, `xschem new_schematic destroy .drw` asked, then closed nothing, and OK had removed the `~` (REPAIRED 2026-11-28)

The main window's first tab modified and current, one more tab open: the command put the
`UNSAVED` question, and after OK found no tab to close. The sheet stayed with its edit, and
since OK removes the `~` its backup was gone. `destroy_tab()` (`src/xinit.c`) now looks the
tab up before it asks and refuses a path that names no closable tab with what to type
instead. Row `X7`. Only a script gets there (the tab menu's Close goes through `xschem exit`).
Found by the review of the port to the private tree.

## 13. Quit answered No, then Cancel at the ASE-L session question, leaves the sheet without its `~`

No at Quit's own question drops the `~` (`hierarchy_close`). A Cancel at the question about
unsaved ASE-L sessions (`ase::ui::prompt_all_on_quit`) then stops the quit: the sheet stays
modified, with no `~` until its next edit. The same before the second pass (`xschem backup
remove` then, `xschem backup drop` now). `quit_ask_others` writes the `~` again only when the
Cancel comes from another sheet's question. A cure by reading: `xschem backup write` in
`quit_xschem` when that question answers 0 after a No. Measured by the review of the port
to the private tree, not repaired.

## 14. A close button pressed while Quit's ASE-L session question is up is not held back

`sweep_asking` (`src/xinit.c`) covers the questions of `destroy_all` only. Quit's own Save
question and the ASE-L session question run an event loop too, and a window's close button
gets through. Measured: the main window and a separate window both modified, Quit pressed in
the separate window, No; with the session question up that window's close button is pressed
and answered OK; No at the session question. No other window is left, so `quit_xschem`
forces the teardown, and xschem exits with the main window's sheet modified and never asked
about. Its `~` stays on disk, so the next open of the cell offers the edit back. The same
before the second pass. A cure that held in a trial: force only when the window Quit was
pressed in is still the current one. Measured by the review of the port to the private
tree, not repaired.

## 15. File > Close in the main window, another window's close button pressed meanwhile, OK: the sheet stays and its `~` is gone

The main window modified, one other window open, `File > Close schematic` (`xschem exit`):
while the question is up the other window's close button is pressed, then OK. In the trees
before and after the second pass the sheet stays on screen with its edit and reads
unmodified, because nothing is left to swap in. Since the second pass its `~` is gone as
well; before, the `~` stayed and the next open offered the edit back. Measured by the review
of the port to the private tree, not repaired.

## 16. A click on a tab button of the main window strands a copy being placed in a separate window

Tabs on, a copy riding the pointer in a separate window, a tab button of the main window
clicked (the pointer reaches the tab strip without crossing the main canvas): the tab becomes
current, and back in the separate window the Enter only borrows it for a redraw. The copy
stays frozen, and the click meant to place it selects in the main window's sheet. The same
before the second pass. It is the mechanism the menus had (issue 1720, rows `P5`, `M4`),
through a door that repair did not touch. Measured by the review of that repair, not
repaired.

## 17. A scripted `xschem exit closewindow force` while a window's question is up clears its modified flag and closes nothing

While a window's `UNSAVED` question is up, a script runs `xschem exit closewindow force`:
the command acts on that window, sets it unmodified, and the guard for a question that is
already up closes nothing. The question answered Cancel: the window stays open with its edit
and reads unmodified, so its next close asks nothing. Before issue 1720's repair the window
closed at once, as the script asked. Only a script gets there. Measured by the review of
the repair, not repaired.

## 18. With tabs, the main window's close button pressed while a question of Quit's sweep is up

Three tabs, the sweep asking about the second: the main window's close button makes the first
tab current, `xschem exit closewindow` asks about it if it is modified, swaps it with the
second tab and clears its modified flag, and `destroy_tab()` then refuses because the sweep
is asking. With the sweep answered Cancel the two tabs have changed places, and a first tab
that was modified and answered OK stays open, reads unmodified and keeps its edit in memory.
With the sweep answered OK the sheet that was in the first tab is closed in place of the
tab asked about, which survives, still modified; Quit then asks about it again. No sheet is
dropped without a question. A cure by reading: let `xschem exit` return before it asks or
swaps while a question of the sweep is up. Measured by the review of the repair, not
repaired.

## Seen and left: two prompts for one window through Quit

While the `UNSAVED` prompt of a window is up, a second press of its close button is ignored and
a `destroy_all force` from a script is survived (rows `N1` to `N3` of the 1720 suite). Not
measured: Quit's own prompt for a window whose prompt is already up. No pointer or key reaches
Quit through the dialog's grab, so only a script gets there.
