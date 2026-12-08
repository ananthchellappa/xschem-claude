# 1997 — The close button of the last window asks as File > Quit Xschem does

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=4`

Item C of the ninth round of the batch `doc/claude/left_1915_batch/`: the card
`close-button-of-the-last-window-asks-differently-from-quit` of the batch's decision page,
answered by the user on the morning of 2026-12-08 with `asquit` (issue 1978, Limits and Open
1, 2 and 7). The receipt is `doc/claude/left_1915_batch/receipts/R9-C-fix.md`; probes, logs and
the runs in the user's form are in `/home/analog/gbs15/R9/C/`.

## What a user did and saw

One window, the bench edited, the close button of the window: a box with a blank title,
`tb.sch: UNSAVED data: want to exit?`, with `OK` and `Cancel`. `OK`, the first button, and
Return, ended xschem and dropped the edit; nothing could be saved from that box. File > `Quit
Xschem` in the same state asked with `Ask Save` (`Yes`, `Cancel`, `No`), whose first button, and
Return, SAVES. Inside an edited block with the bench edited above the close button asked once
for both sheets (`blk.sch, tb.sch: UNSAVED data: want to exit?`); with an unsaved ASE-L session
it asked `Save State?` first and about the sheet afterwards, the other way round from Quit.

Why: the close button's script (`main_window_close`, and the two scripts for the tabbed
interface off) went through `session_close_ask` and then `xschem exit closewindow`, the
engine's own question; Quit had been given its own road in issue 1978 and the button had not.

## What it does now

When the close button of the main window would END xschem (the main window shows its own
sheet and no other tab or schematic window is open), it takes Quit's road, the one function
`quit_xschem`:

1. the box `A campaign is running`, then the box `A simulation is running`, when one is
   under way (issues 1946, 1979 and 1998), with the close button's words. A box that comes
   later, for a run started while a question was up (issue 1998), carries Quit's: `Quit
   again when it has ended; xschem does not end by itself.`;
2. `Ask Save` with `Yes`, `Cancel`, `No` for every sheet with unsaved edits, the one on screen
   first, then the sheets above it:
   `Schematic "tb_bandgap.sch" has unsaved changes.` and `Save changes before quitting?`;
3. `Save State?` for every ASE-L session with unsaved changes.

`Yes` saves, `No` is noted, and `Cancel` at any question leaves all as it was: the window on
its sheet and its level, every edit, every autosave file, every session window. Everything
issue 1978 says of Quit holds at the button: nothing is closed before the last question is
answered, a `Yes` whose save does not happen stops the close, a sheet edited while a question
was up is asked about, and a sheet that changed after its `No` is asked about again (issue
1998).

What you notice: the first button of the box, and Return, now save at the close button as
they do at Quit; and the ORDER at the close button is Quit's, the sheets first and `Save
State?` after them (it was `Save State?` first, as confirmed in the seventh round).

The doors that stay as they were: the close button while another tab is open (it closes the
tab in front), `Close tab`, File > `Close schematic`, and the close button of a separate
window. They ask with the box `<cell>: UNSAVED data: want to exit?` (`OK`, `Cancel`).

Procs: `session_close_ask` (src/xschem.tcl), called as before by `main_window_close` and by
the two close scripts of `setup_tabbed_interface` and `build_widgets`. Suite:
`tests/headless/test_close_button_quits_1997.tcl` (display arm); the rows of
`tests/headless/test_ase_campaign_form_and_close_1966.tcl` (CE2, CB2, CB3) and
`tests/headless/test_file_doors_ask_1959.tcl` (C3, C4, C8) that held the old box and the old
order were brought to the new road.

## Limits

- The words are Quit's: the question ends `Save changes before quitting?`, and a line the
  road writes in the Command window begins `Quit:` at the close button too.
- With the tabbed interface off and a second schematic window open, the main window's close
  button brings that window's sheet into the main window and ends nothing: it asks with the
  box that cannot save, as before.
- The box `A campaign is running` is asked at the close button also when the close would only
  close a tab, as before.
- The limits of issue 1978 are now the close button's too (a `Yes` for a sheet above the one
  on screen is saved when the closing starts; a window that is busy cannot be asked).
- The last window minimized and closed from the desktop's own list of windows: on the test
  display, under a window manager, `Ask Save` comes up whole on the screen with the keyboard,
  and `Cancel` leaves the window minimized with its edit. Not measured on another X server.
- `No` at `Ask Save` for a sheet whose file has gone from the disk meanwhile: xschem ends and
  the autosave file is removed, so nothing of the sheet is left. That is Quit's road, older
  than this issue, and now the close button's too.
- Something in hand (a wire being drawn, a symbol being placed) when the button is pressed:
  after `Cancel` it is in hand still, as before. A `Yes` with a symbol still in hand saves
  the sheet with that symbol put down where the pointer was, as the `Yes` of File > `Quit
  Xschem` does; the box that could not save never wrote it. On a sheet with no edit a symbol
  in hand or a move under way is not asked about and goes with xschem, as before.

## Open (the user's to decide)

1. The words at the close button are Quit's (`Save changes before quitting?`, `Quit:` in the
   Command window). Words of its own for the button are not built.
2. `Close tab`, the close button with another tab open, File > `Close schematic` and a
   separate window's close button still ask with the box that cannot save (the card's option
   `all` was not chosen).
3. The box of a running simulation keeps the close button's own sentences at the button
   (`Close again when it has ended; nothing closes by itself.`), although the road behind it
   is Quit's; the box that comes later, for a run started while a question was up, carries
   Quit's sentences at the button too.
4. With the tabbed interface off, the main window's close button with a second window open
   (Limits).
