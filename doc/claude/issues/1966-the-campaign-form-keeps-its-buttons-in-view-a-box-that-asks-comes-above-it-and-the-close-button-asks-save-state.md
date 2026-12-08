# 1966 — The Campaign form keeps its buttons in view, a box that asks comes above it, and the main window's close button asks `Save State?`

**STAMP:** `v1 claim=fixed tree=ec5d5d852 stamped=2026-12-07 fix=taken open=9`

Three cards of the decision page of the batch `doc/claude/left_1915_batch/`, answered by the user on
the evening of 2026-12-07 and built in its seventh round (item Q):
`campaign-form-buttons-cut-at-1366-with-notice` (`repair`), `unsaved-data-box-under-the-campaign-form`
(`repair`) and `close-button-with-unsaved-ase-session` (`ask`). Receipt:
`doc/claude/left_1915_batch/receipts/R7-Q-fix.md`. Suite:
`tests/headless/test_ase_campaign_form_and_close_1966.tcl` (registered, both arms).

## What a designer did and saw

1. **The form's buttons.** On a 1366x768 screen, Simulation > `Campaign…` with one axis and the
   notice about a netlist written without its device OP save cards in the note: the form asked for
   more lines than the screen has under a title bar, and the screen's lower edge cut `OK` and
   `Cancel`. Dragged short by its border, the form lost both button rows: `Run Campaign`, `Stop`,
   `OK` and `Cancel` lay under its lower edge.
2. **A question under the form.** With the Campaign form the window clicked last, the close button
   of xschem's main window asked `tb_bandgap.sch: UNSAVED data: want to exit?` in a box that came
   up UNDER the form: nothing of it showed, and xschem seemed dead until the box was found.
3. **The close button and an unsaved session.** With an ASE-L session that had unsaved changes
   (its title ends in `(unsaved) *`), the close button ended xschem at once, or after the question
   about the sheet alone: no `Save State?`. File > `Quit Xschem` asked it.

## What it does now

1. The Campaign form follows the rule of issue 1925 (`ase::ui::fit_arm`, armed in
   `ase::ui::campaign_dialog` for its two button rows). It is never taller than the room of the
   screen: the table of the axes gives its lines first (it has a scrollbar). A form shorter than
   its rows, by a drag or on a small screen, keeps `Run Campaign`, `Stop`, the progress, `OK` and
   `Cancel` at its lower edge and scrolls the rows above them; the wheel scrolls (over the
   table of the axes the wheel stays the table's). While the form scrolls, the sentence of the
   seed row takes a second line, so nothing of it is cut by the form's scrollbar, and that
   scrollbar is not a Tab stop; when the form shows all its rows again the sentence is on one
   line. Measured off
   screen in the user's form at 1366x768 under a window manager, with the notice: the form is
   943x699, its inside from line 20 to 719, `OK` and `Cancel` end at 713 and `Run Campaign` and
   `Stop` at 671 of 768; the same while the campaign runs and after it. Dragged to 380 lines: the
   four buttons are whole inside the form and the note scrolls. Before: the form asked for
   943x764 with that note; with a note one line shorter and the form dragged to 420 lines, `OK`
   lay 106 lines under the form's lower edge.
2. A box or dialog of xschem of the class `Dialog` (the boxes of `tk_messageBox`, `Ask Save`,
   `Alert`, and the editor's own dialogs of that class: `Edit Properties`, `Search`, `Load file`,
   the tip of the day) is brought to the top of the windows once, when it comes up WHILE A WINDOW
   OF XSCHEM HOLDS THE KEYBOARD (`box_asks_above`, `box_asks_top`). The raise takes the keyboard
   from nobody; a box may take it itself, as an `Alert` always did. Measured with the form
   clicked last, and while a campaign runs with the form put in front again while the box is up:
   the editor's question, an alert, `Ask Save`, a box titled `Already open`, `Save State?` and the
   box of issue 1946 are each the top window, their buttons in view.
   A box that comes up while ANOTHER PROGRAM holds the keyboard (a box from a timer, at the end
   of a job) is left where the window manager puts it, under that program's window, as before
   this issue. It is raised, once, when a window of xschem holds the keyboard again: a designer
   who comes back by a click on the Campaign form finds the question above the form (the box is
   looked at a few times a second while it waits).
3. The close button of the main window asks `Save State?` for every session with unsaved changes
   (`session_close_ask`, `ase::ui::close_ask_sessions`), when the close ends xschem
   (`xschem get close_ends`). The box reads `Simulation state “tb_bandgap” has unsaved changes.`
   and `Save changes before closing?`, with `Yes`, `No`, `Cancel`. THE ORDER at the close button:
   the box of a running campaign (issue 1946), `Save State?`, then the editor's
   `UNSAVED data: want to exit?`. `Cancel` at any of them leaves the sheet, its edit, its autosave
   file, the session window with its unsaved mark, the Campaign form and the stacking of the
   windows as they were (the session window is not raised for the question). `Yes` opens
   Save State; a cancelled Save State stops the close. `No` goes on; the session windows stay
   until xschem ends, so a `Cancel` at the editor's question still finds them.
   The box belongs to the window whose close button was pressed, so it comes up in view, with
   the keyboard, whatever the session window's state: on top, covered, or MINIMIZED (as a
   transient of a minimized session window it was never shown, while it held every click of
   xschem). The session window stays as the designer left it. File > `Quit Xschem` asks with
   the same box and had the same failure before this issue; there the box now belongs to the
   window Quit was pressed in, and shows too.

## Limits

- `Save State?` is asked only when the close button ENDS xschem. With another tab open the button
  closes a tab, the sessions stay open, and it asks what it always asked.
- `xschem exit` typed or run by a script is not asked `Save State?`. On a display with an
  edited sheet it asks `UNSAVED data: want to exit?` and waits for the answer, as it always did;
  without a display it asks nothing.
- With no unsaved session there is no question.
- At 1366x768 the table of the axes pays for a long note until it shows two rows and its three
  buttons: with the notice (18 text lines in the note) it is 79 lines high, at 19 text lines 59;
  from 20 text lines the form scrolls, the table is whole again and the note scrolls. `Run
  Campaign`, `Stop`, `OK` and `Cancel` are whole at every count.

## Open (the user's to decide)

1. THE ORDER differs from File > `Quit Xschem`, which asks the editor's question about the window
   it was pressed in first and `Save State?` second. The close button asks `Save State?` first
   because the editor's question is the last thing before xschem ends.
2. `No` at `Save State?` closes nothing at the close button; at File > `Quit Xschem` it closes
   the session windows at once, and a `Cancel` at a later question then finds them gone. Quit was
   left as it is.
3. The close button that only closes a tab does not ask `Save State?`. The other choice: ask
   whenever the tab that closes is the bench of an unsaved session.
4. A box that comes up while xschem holds the keyboard is brought to the top, with or without
   a Campaign form open, and so are the editor's dialogs of the same class. A box that comes
   while another program holds the keyboard waits under that program's window. The other
   choices: over the other program too; or only while a Campaign form is open.
5. On a small screen the table of the axes gives its lines to the note (with four axes it then
   scrolls). The other choices: a shorter notice, or a note that wraps over the form's whole
   width (it wraps at 600 pixels in a form 943 wide).
6. With two sessions on one cell the two `Save State?` boxes read the same sentence
   (`Simulation state “<cell>” has unsaved changes.`), and since the session window is no longer
   raised for the question nothing says which session is meant. Older at File > `Quit Xschem`,
   where the window raised behind the box was the only hint.
7. Older, not repaired here: File > `Quit Xschem`, `No` at `Ask Save`, then `Cancel` at
   `Save State?`: xschem stays, the sheet keeps its edit, and its autosave file is gone from
   disk. The close button does not do this.
8. Two boxes that waited while another program had the keyboard come above the form in no
   order when the designer comes back: measured, an `Alert` above the `tk_messageBox` that holds
   the grab, so the box to answer first may be the lower one. Each is raised once by its own
   look; nothing is lost.
9. While the form scrolls, the wheel over the table of the axes moves nothing when the table has
   nothing to scroll (the wheel there is the table's); over the table's own scrollbar and over
   the note it moves the form. The other choice: the form moves there too, as in the first cut.
