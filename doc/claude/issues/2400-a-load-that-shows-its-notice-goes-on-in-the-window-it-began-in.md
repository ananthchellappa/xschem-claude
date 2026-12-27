# 2400 — A load that shows its notice goes on in the window it began in, not in the one the pointer went over while the notice stood

**STAMP:** `v1 claim=fixed tree=5c4b0a0c4 stamped=2026-12-26 fix=taken open=4`

The box `Unable to open file` has no grab, and the load reads the events that wait just
before it shows the box. With two schematic windows, the pointer over the other window's
sheet on its way to OK (or a key or a click there) made that window the current one, and
when the box closed the load went on THERE: it cleared that window's drawing and took its
unsaved mark off, with no word. Now the window a load's notice is for is busy from before
the load reads events until the notice has closed, and every box of `alert_` (a notice, a
Yes/No question) marks the window it is waited for in: a busy window is not left, so what
follows the box is done in the window that asked. Suite:
`tests/headless/test_load_notice_keeps_its_window_2400.tcl` (registered, both lists).

## What a designer did and saw

Two schematic windows (File > `Open in new window`, or a line `xschem new_schematic
create_window` of a session log). The first window shows a sheet with edits that are not
saved. A new window is asked for a sheet that cannot be opened: the file was moved or
renamed since the log was written, or its name was mistyped. The box `Unable to open file:
<name>` comes up. The designer moves the pointer to its OK; the road crosses the first
window's sheet, or the pointer rests there.

Measured on the code before, with a real pointer, the same with the settings as shipped and
with the user's key file:

* While the box stands the first window is the current one (the box has no grab; a drawing
  area the pointer goes into becomes current).
* After OK the first window holds no wire and no device, its unsaved mark is off and its
  title has no star. The new window is empty and carries the missing file's name. Nothing
  is said. The first window's file is untouched at this moment.
* What follows decides what is lost:
  * a click in the first window and `u`: the drawing is back, less the last edit before
    the wipe (the wipe itself is not a step of the undo; the first `u` takes the designer's
    own last step);
  * Ctrl-S at once: nothing is written (the window carries no unsaved mark);
  * the window's close button at once: the window closes, nothing is asked, and the edits
    that were not saved are gone;
  * **one more edit in the emptied window and a save: the file is written over with that
    one edit alone.** This is the worst case, and the suite's row `W1b` shows it on the
    code before: a file of one wire, three more wires not saved, the wipe, one new wire, a
    save, and the file holds one wire.
* The same where the pointer went onto the other window's sheet BEFORE the load began and
  the event still waited: the load's own `update` carried the crossing out (row `W4`).
* The same through a session log given again: the line that makes the window shows the
  box, the first window is wiped, and the log's later lines are then drawn in the wiped
  window (row `W2`).
* The close button of the NEW window pressed while the box stands: the window went, and
  after OK the load went on in the window that came in front. In the suite's row `W5` on
  the code before that is the main window, and its drawing was cleared.

A typed `xschem load <no such file>` shows no box (measured; see issue
2030), and tabs alone are not touched: a tab is not changed by the pointer.

The same held for every other box of `alert_` that is waited for: what its caller did after
the answer was done in the window the pointer had gone to (rows `A1`, `A2`).

## What it does now

* **A load's notice.** `load_schematic()` (`src/save.c`) marks the current window busy
  (`window_wait_mark()`, `src/xinit.c`) before its `update` and takes the mark off after the
  box has closed (`window_wait_unmark()`, which works on the window the mark was put on,
  whatever is current then). A busy window is not left: a crossing into another drawing
  area is a visit that only redraws (`handle_window_switching()`, `src/callback.c`), and a
  switch is refused (`switch_window()`, `switch_tab()`, `src/xinit.c`). So the lines after
  the notice, which clear the drawing and take the unsaved mark off, work on the window the
  load is for. Every road of a load comes through here: File > Open, a new window or tab,
  a descent, the way back up, a reload, the netlisters' sub-sheets.
* **Every box of `alert_`.** `alert_wait` (`src/xschem.tcl`) is the one place `alert_` waits
  (for the box to be in view, and for its answer): it puts the mark on the current window
  (`xschem wait_mark`), waits, and takes the mark off (`xschem wait_unmark`), also where
  the wait raises. A box that nobody waits for (`nowait`) is marked only until it is in
  view.
* **A window that is busy already gets no second mark.** A notice inside a netlist or
  inside a key's command finds its window busy: that window is not left as it is, and its
  count stays what it was (the rows of issue 1924 read it under a netlist's notice).
* **The window is not closed from under its load.** The close button of the window whose
  notice stands took the window away, and the load then went on in the window that came
  in front. While the notice stands the window carries the mark of a window a command will
  come back to (`window_walk_begin()`, `src/xinit.c`, issue 1924): its close, and Quit, are
  refused with that issue's sentence, `... a dialog of the command under way in it is
  waiting for its answer. Answer the dialog first, then close the window.`
* **Nothing else is said, and nothing changes where nothing went wrong.** A load with no
  notice takes no mark. With one window the mark has no effect. The box is the same box.

Why the busy mark, and not the two other cures that were weighed:

* *A grab on the box.* It would not cover the `update` the load makes before the box (a
  crossing that already waits is carried out before any box exists, row `W4`), and the
  line `# grab set .alert` stands commented out in `alert_` by its first author: a grab
  there changes what every notice of the program lets the designer do meanwhile.
* *The function goes on in the context it began in* (remember the context, switch back
  after the box). More lines at every site, a switch of windows that the designer sees,
  and one more owner of "which window is current" beside the busy mark, which every door
  of a window change already asks (issues 1963, 2078) and which the tree's own close
  code uses around its question (`destroy_window()`).

## Limits

* **While a notice stands, a key or a click in the other schematic window acts on the
  window the notice is for**, as with every busy window of issues 1963 and 2078 (the busy
  window's own guards decide what a key may do there). Close the notice first.
* **A box with a grab was not changed and not measured here**: `ask_save` (`grab set
  .dialog`) and Tk's own message box (`ask_drop_unsaved()`, the netlister's questions)
  take a grab, and Tk gives no pointer or key event to a window outside a grab's tree.
  That is read from the code, not shown by a row of this suite.
* **The engine's forms** (Place text, the property forms) are marked by their callers
  since issue 2078; nothing of them is changed here.
* **Quit while a load's notice stands is refused** until the notice is answered, as under
  a netlist's notice (issue 1924). A script's forced end of the process is not. This is
  read (`quit_xschem` asks the same mark); no row of this suite asks Quit.

## Open

1. `launcher()` (`src/actions.c`) makes an `update` and then reads the selection of the
   window that is current after it. No box is shown there and no drawing is changed, so
   it is left; a pointer that crosses at that moment can start the launcher of the other
   window's selected object.
2. The forms of `src/xschem.tcl` that wait with neither a grab nor a mark of their own
   proc (`select_layers`, `hi_descend_dialog_body`, `graph_edit_properties`,
   `graph_edit_wave`, `text_line_slick`, the two context menus) were not read caller by
   caller: where the caller is the engine, issue 2078's mark is around them (seen for
   Place text); the rest is not known.
3. No row moves the pointer with a box that has a grab (the second Limit): a control
   with a real pointer is missing.
4. A window closed by its close button while a notice of `alert_` OTHER than a load's
   stands in it (and outside the walks of issue 1924): what the notice's caller then does
   was not looked at.

## Tests

`tests/headless/test_load_notice_keeps_its_window_2400.tcl`, registered in both lists of
`tests/run_regression.tcl`. The rows with two windows need a display (one `skip:` line
without one); the pointer is moved by the X server (`event generate -warp`), and a hand at
the box works from a timer inside the box's own wait.

| row | what it holds | on the code before |
|---|---|---|
| `U0` | the wait of a box that marks its window is there | red |
| `U1` | one window, no pointer: a new tab for a sheet that cannot be opened is empty, the first sheet is as it was, no window is left busy (every arm) | green (a control) |
| `W1` | two windows, the pointer onto the first window's sheet and a click there while the notice stands: the new window stays current, the first window keeps every wire and its unsaved mark | red |
| `W1b` | the designer's next action there (a click, one more wire, a save): the file holds every wire | red (the file holds one wire) |
| `W2` | the same through a session log given again: the first window is whole, the log's later lines are drawn in the new window | red |
| `W4` | a crossing that already waits when the load begins | red |
| `A1` | a notice of `alert_` that is waited for: its caller goes on in the window it asked in | red |
| `A2` | a Yes/No question of `alert_` | red |
| `A3` | a box nobody waits for leaves no window busy | green (a control) |
| `A4` | a window that is busy already is not marked a second time: its count under the notice is the count it had | green (held by a mutant) |
| `C1` | a sheet that CAN be opened, the pointer on the other window's sheet meanwhile | green (a control) |
| `C3` | tabs alone: the pointer onto the sheet while the notice stands | green (a control) |
| `W5` | the close button of the window a load's notice is for, pressed while the notice stands: the window is not closed from under its load, the other windows are as they were | red |
| `C4` | no window is left busy after all of it | green (a control) |

Mutants, each alone: the mark of `alert_wait` taken out reddens `A1` and `A2`; the mark of
`load_schematic()` taken out reddens `W4`; the unmark of either taken out reddens `U1`,
`A3` or `C4` and most rows after them; a mark put on a window that is busy already
reddens `A4`; the mark of a walk taken out reddens `W5`. `W1`, `W1b` and `W2` are held by
both marks: each single mutant leaves them green, and with both taken out they are red,
as on the code before.
The load's own mark on a window that is busy already is read by the rows of
`tests/headless/test_netlist_holds_window_1924.tcl` (the window's count under a netlist's
notice): they were red while both marks were put on a busy window.
