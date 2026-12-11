# 1978 — File > Quit Xschem asks all its questions first and closes afterwards

**STAMP:** `v1 claim=fixed tree=7d7b1da00 stamped=2026-12-07 fix=taken open=8`

Item Q of the eighth round of the batch `doc/claude/left_1915_batch/`: four cards of the batch's
decision page, answered by the user late on 2026-12-07 (`quit-asks-and-closes-in-one-pass`:
`repair`; `quit-no-then-cancel-removes-the-autosave-file`: `withquit`;
`cancel-at-the-save-question-on-the-way-up-leaves-the-window-one-level-up`: `repair`;
`two-save-state-boxes-read-alike`: `name`). The receipt is
`doc/claude/left_1915_batch/receipts/R8-Q-fix.md`; probes and logs are in
`/home/analog/gbs15/R8/Q/`. The fifth card of the item is issue 1979.

## What a user did and saw

1. A block edited in a second tab, the bench's tab in front, File > `Quit Xschem`: a box with a
   blank title, `<cell>: UNSAVED data: want to exit?`, with `OK` and `Cancel` only, so nothing
   could be saved from it; `Cancel` kept the block's tab and closed the bench's tab, which was
   in front.
2. With an ASE-L session that had unsaved changes: `No` at `Save State?` closed the session
   window at once; a `Cancel` at the box that followed left xschem open with the session gone.
3. `No` at the question about the sheet, then `Cancel` at `Save State?`: xschem stayed, the
   sheet kept its edit, and its autosave file was gone from disk.
4. Ctrl-w or File > `Quit Xschem` from inside a block with the bench edited above: `Cancel` at
   the question about the bench left the window on the bench, one level further up, and a `No`
   given for the block before it had dropped the block's edit.
5. Two ASE-L sessions on one cell, both unsaved: the two `Save State?` boxes read the same
   sentence, and nothing said which session was meant.

Why: `quit_xschem` asked and closed in one pass (`hierarchy_close`, which walked up while it
asked; then `ase::ui::prompt_all_on_quit`, which closed a session at `Yes` or `No`; then
`xschem new_schematic destroy_all` with the engine's box; then `xschem exit closewindow`
whether or not a tab was kept).

## What it does now

File > `Quit Xschem` (and Ctrl-q) first asks every question and closes nothing:

1. the box `A campaign is running` (issue 1946), then the box `A simulation is running`
   (issue 1979), when one is under way;
2. every sheet with unsaved edits, with the box `Ask Save` (`Yes`, `Cancel`, `No`):
   `Schematic "bandgap.sch" has unsaved changes.` and `Save changes before quitting?`. First
   the window or tab Quit was pressed in, the sheet on screen and then the sheets above it that
   it left with unsaved edits; then every other tab or window with unsaved edits, a tab brought
   to the front while it is asked. The box with `OK` and `Cancel` is no longer part of Quit;
3. `Save State?` for every ASE-L session with unsaved changes, with the tab Quit was pressed
   in in front again.

`Yes` for the sheet a tab or window shows saves it at once; a `Yes` for a sheet ABOVE the one
it shows is noted and saved when the closing starts. `No` is only noted. `Cancel` at any
question ends the Quit: every window, tab and session is open, the tab Quit was pressed in is
in front, the window is on the sheet and the level it was on, every edit and every autosave
file is as it was. A `Yes` for the sheet on screen whose save did not happen (the file cannot
be written, a Save As that was cancelled) ends the Quit the same way.

After the last question Quit looks again at every tab, window and session. A sheet or a
session that holds unsaved changes and has no answer (it was clean when Quit looked at it and
was edited while a question was up: the form `Save State` that a `Yes` at `Save State?` opens
leaves the editor free) is asked about now, the same way, and the look is repeated until one
finds nothing to ask. Nothing that was not asked about is closed. The looks are bounded: if
every look still finds something new (sheets or sessions that keep changing while Quit asks),
Quit stops like a `Cancel` and says in the Command window `Quit: stopped; nothing was closed
and nothing answered No was dropped. Sheets or sessions kept changing while Quit asked about
them, look after look. Stop what changes them, then quit again.`

Only then are the answers carried out, in this order: first every sheet whose `Yes` is still
to be saved is tested (its file, or the folder it would be made in, can be written); one that
cannot be written ends the Quit there, with the save's own sentence (`'tb.sch' was NOT saved:
its file cannot be written. ...`) and one line in the Command window (`Quit: stopped before
anything was closed or dropped. 'tb.sch', a sheet above the one on screen, was answered Yes
and its file cannot be written. Go up to it (Ctrl-e), then File > Save as; or answer No for
it.`), and nothing was moved, saved or dropped. Then those saves are made. Only when the last
save has succeeded are the autosave files of the sheets answered `No` removed, the other tabs'
included, and xschem ends.

Ctrl-w (close this tab or window) from inside a block asks the same way: every sheet of that
window with unsaved edits is asked about where the window stands (`Save changes before
closing?`), and the walk up is made only when no question was cancelled, with the same test
and the same order (the line then begins `Close:`). `Cancel` leaves the window on the sheet
and the level it was on.

The `Save State?` box names its session at every door that asks it (the session window's own
close, Session > `Close`, the main window's close button, File > `Quit Xschem`):
`Simulation state “ngspice_state1” of “bench” (ASE-L window 3) has unsaved changes.` and
`Save changes before closing?`. The number is the one that stands first in the status bar of
that session window. A session with no state name yet (its title reads `(unsaved)`) reads
`The simulation setup of “tb_bandgap” (ASE-L window 4), which has no state name yet, has
unsaved changes.`

Procs: `quit_xschem`, `quit_ask_all`, `quit_carry`, `hierarchy_close`, `hierarchy_ask`,
`hierarchy_answer_stands`, `hierarchy_saves_wait`, `hierarchy_saves_can_write`,
`hierarchy_carry`, `hierarchy_carry_saves`, `hierarchy_carry_drops`,
`hierarchy_unsaved_sheets` (src/xschem.tcl); `ase::ui::askclose_words`,
`ase::ui::ask_save_close`, `ase::ui::close_ask_sessions`, `ase::ui::close_ask_pending`
(src/ase_window.tcl); `backup_drop_would_unlink()` (src/save.c) behind `xschem backup
droppable`. The older `quit_ask_others` and `ase::ui::prompt_all_on_quit` are gone.

Where this issue meets issue 1980 (the join of the round): an autosave file another xschem has
written since this window wrote it holds that session's edits and is not removed by a close.
`xschem backup droppable` names a file only while it is still the one this session wrote
(`backup_is_as_noted()`), and the removal that waits for the saves (`hierarchy_drop_later`)
removes a noted file only if it still is what it was when it was noted (`xschem backup stamp`,
`backup_file_stamp()`: device, inode, size, time). Rows J1 of the suite, with a real second
xschem; rows J3 drive a `Yes` whose save fails as issue 1974's save fails (a full disk). Suite:
`tests/headless/test_quit_asks_first_1978.tcl`; band Q of
`tests/headless/test_close_other_window_1720.tcl` was brought to the new road, and band K of
`tests/headless/test_drag_abort_backup_1716.tcl` refuses the teardown at the new procs.

## Limits

- The main window's close button was not changed by this issue: when it ends xschem there is
  one sheet left, and it asks `Save State?` and then the engine's box
  `<cell>: UNSAVED data: want to exit?` (`OK`, `Cancel`) as before; nothing is closed before
  its last question is answered. A tab's close button and File > `Close schematic` ask what
  they asked.
- A `Yes` for a sheet ABOVE the one on screen is saved when the closing starts, not at the
  answer: the window has to walk up to it. What can be known beforehand is tested before
  anything moves (the file and its folder can be written). What can still go wrong after
  that test is the write itself: the disk fills, or the rights change in between. The quit
  then stops on that sheet, with its edit and the save's sentence. The window stands on that
  sheet, one or more levels above where it was; a sheet below it that was answered `No` is no
  longer in the window, and its autosave file is still on the disk beside its cell. No
  autosave file of any sheet answered `No` has been removed, in this window or another.
- The look after the last question finds what holds unsaved changes then. An edit made in a
  sheet that was already answered `No` changes nothing: that sheet's edits are dropped, as
  answered, and it is not asked about a second time. Quit cannot tell from Tcl that such a
  sheet changed after its `No`: a reliable mark exists only inside the engine (each window's
  count of edits, `modify_seq`, with its undo position, `cur_undo_ptr`), and nothing reads it
  out. The size and time of the autosave file are no such mark. Asking again there is a card
  of its own (a getter in the engine, the mark noted beside each `No`), not built.
- The cure the stop names for a sheet that cannot be written (`File > Save as` into another
  Library) saves the edit; the autosave file of the sheet's OLD place stays on the disk, and
  the next time that old sheet is opened `Recover unsaved changes?` offers an edit that is
  already saved elsewhere. That is `Save as`, older than this issue; it is a card, to be
  looked at where item A of this round decides when an autosave file goes.
- A separate window (tabbed interface off) is made the current one for its question but is not
  raised, so that a `Cancel` leaves the windows stacked as they were; the question names the
  cell. One that is minimized: on the test display, under a window manager, its box comes up
  and `Cancel` leaves it minimized (row T6); not measured on another X server.
- A window that is busy (a dialog of a command under way in it) cannot be asked: the Quit ends
  with nothing closed and one line in the Command window.
- The sheet above an embedded symbol that was edited is asked about when the walk gets there,
  as before.
- A sheet ABOVE the one on screen whose autosave file another xschem has written since this
  window went down: the way up reads that file as this window's, and a `No` for that sheet then
  removes it (issue 1980, Limits: the levels above have no note of what the file is). The suite
  prints what it measures there as a `note:` line (J1), not as a row.
- A `Yes` whose save failed during the closing (the limit above) leaves the autosave file of a
  sheet below that was answered `No`; a second Quit does not know that file, so it stays and the
  next open of that cell offers it (`Recover unsaved changes?`).
- Without a display `quit_xschem` asks nothing about other windows and raises at its
  teardown, as before; `xschem exit` from a script is never asked.
  (2026-12-10: no longer so. Its teardown does not raise, and with unsaved changes in
  another tab or window it closes nothing and raises one sentence: issue 2106.)
  (2026-12-10, a limit that was not written here: `xschem exit` typed in the LAST tab or
  window without a display, its sheet edited, the autosave on, clears the sheet and REMOVES
  its autosave file with nothing asked, where `quit_xschem force` keeps that file. Older;
  not changed; an open card of the eleventh round's item C.)
  (2026-12-11: no longer so with the tabs on: the sheet is cleared and the file stays,
  issue 2173. With the tabs off that exit does nothing there, as before: issue 0363.)

## Open (the user's to decide)

1. One order for both doors. Quit: campaign, simulation, the sheets, `Save State?`. The close
   button of the last window: campaign, simulation, `Save State?`, the sheet (as confirmed in
   the seventh round). Not made one.
2. The close button of the last window keeps the box with `OK` and `Cancel`, from which
   nothing can be saved. The same `Ask Save` there is not built.
3. Every sheet is asked `Save changes before quitting?` (or `closing?`). The words for a sheet
   below the top were `Save changes to this cell before returning to the upper level?`; they
   stay at Ctrl-e, where the window does go up.
4. A `Yes` for a sheet above is saved when the closing starts, after a test of its file
   (Limits). Saving it at the answer, from its autosave file, is not built.
5. Separate windows are not raised for their question (Limits).
6. What tells two sessions apart in words: the state's name and `(ASE-L window <number>)`.
7. A tab's close button and File > `Close schematic` still ask with the box that cannot save.
8. A `Yes` that saved a sheet stays saved when a later question is cancelled (a save is no
   loss).
