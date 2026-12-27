# 2400 — A load that shows its notice goes on in the window it began in, not in the one the pointer went over while the notice stood

**STAMP:** `v1 claim=fixed tree=5c4b0a0c4 stamped=2026-12-26 fix=taken open=6`

The box `Unable to open file` has no grab, and the load reads the events that wait just
before it shows the box. With two schematic windows, the pointer over the other window's
sheet on its way to OK (or a key or a click there) made that window the current one, and
when the box closed the load went on THERE: it cleared that window's drawing and took its
unsaved mark off, with no word. Now the window a load's notice is for is busy from before
the load reads events until the notice has closed, and every box of `alert_` (a notice, a
Yes/No question) marks the window it is waited for in. While a notice stands no new tab
or window is made, the load goes on in its own window only (or does nothing more where
that window is gone), and a key or a press on a sheet that was open before brings the box
up and says in that window's status line `Answer the notice first: <the notice's first
line>`. Suite:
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

A typed `xschem load <no such file>` shows no box (measured; see issue 2030).

With tabs alone the pointer changes nothing, but ONE click does: a new tab for a file that
is not there, the box up, a click on the first tab's button, OK: the first tab came in
front and ITS sheet was cleared (measured by hand on the code before; row `P4`).

And where the first cure stood (the busy mark alone), one click more reached the same
loss: the tab row's ` + ` while the notice stood made a new tab, which came in front free;
from there the pointer or a click on a tab made any window current, and after OK the load
cleared that one (rows `P1`, `P2`, `P3`).

The same held for every other box of `alert_` that is waited for: what its caller did after
the answer was done in the window the pointer had gone to (rows `A1`, `A2`).

## What it does now

* **A load's notice.** `load_schematic()` (`src/save.c`) marks the current window busy
  (`window_wait_mark()`, `src/xinit.c`) before its `update` and takes the mark off after the
  box has closed (`window_wait_unmark()`, which works on the window the mark was put on,
  whatever is current then). What a busy window holds: a crossing into another drawing
  area is a visit that only redraws (`handle_window_switching()`, `src/callback.c`), and a
  switch, a click on a tab's button included, is refused (`switch_window()`,
  `switch_tab()`, `src/xinit.c`). What it does NOT hold by itself: a NEW tab or window
  comes in front free, and a close takes the window away. The next three points are for
  those. Every road of a load comes through here: File > Open, a new window or tab, a
  descent, the way back up, a reload, the netlisters' sub-sheets.
* **No new tab or window while a notice stands.** `::notice_stands` counts the notices that
  hold a window: every wait of `alert_wait`, and a load's notice from before its `update`
  (`notice_stand`, `src/xschem.tcl`). While it is up, `new_schematic()` (`src/xinit.c`)
  makes nothing for `create` and `create_window`, whoever asks (the tab row's ` + `, a
  typed line, a script, the command port): `notice_refuses_new` says `New tab or window:
  nothing was opened. A notice is waiting for its answer (<its first line>). Answer the
  notice first, then ask again.` in the Command window and the short line in the status
  line. Only while a notice stands: the other busy states do what they did. The tab
  menu's entry that opens the other view in a new tab (`tab_ctx_cmd`) asks whether a tab
  came before it sets the new tab's netlist type, as `open_sub_schematic` asks before its
  line of the log: refused, the tab in front keeps its own type.
* **The load goes on in its own window only.** `load_schematic()` notes its window before
  its `update`. Where another one is current when the notice has closed, its own is made
  current again the way a walk's is (`new_schematic("switch", ...)`, as `window_release()`
  of `src/scheduler.c`). Where its own window is gone, or cannot be made current again,
  the load does nothing more in any window: no drawing is cleared, no unsaved mark is
  taken off, and `notice_load_gone` says `Open: nothing was loaded from <file>. Its window
  was closed, or could not be made the current one again, while its notice stood. No other
  window's drawing was changed.` (the Command window and stderr).
* **A key or a press while a notice stands says what to do.** A key, a press or a release
  that finds its window busy while a notice stands (`callback()`, `src/callback.c`, at the
  end of the event's handling), and a click on a tab's button that does not bring its tab
  in front (`tab_by_hand`), call `notice_answer_first`: the box is raised over whatever
  covers it, and the status line of the window the key or the press was made in reads
  `Answer the notice first: <the notice's first line>`. The main window has one status
  line for all its tabs: where the current window is a tab of it (the new tab of a load's
  notice is, and it is not the tab in view) the current tab says the line, so that its own
  next readout does not take the line's place; else the tab in view says it. The line is a
  refusal's whose cause ends (issue 2375's kind): it
  comes down when no window is busy any more. A motion says nothing. A move that rides the
  pointer stays in hand.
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

* **While a notice stands, a key or a press on a sheet that was open before is not
  carried out** (the few keys a busy window still carries out, the view keys, are: they
  act on the window the notice is for). Each brings the box up and writes the one line;
  the line is written for the carried-out keys too, because the place that writes it does
  not know which were dropped.
* **The NEW window's own sheet says nothing while the notice of its load stands.** Its
  drawing area gets its bindings when its load has ended, so a key or a press there is
  not seen by the program: nothing is raised and no line is written. The box was on top
  of it when this was measured by hand.
* **In a narrow window the line is cut inside its first words**: the status line shows
  what fits its label. The advice comes first in the line, and the box comes up with it.
* **A notice asked in a window that is busy ALREADY** (inside a netlist, inside a key's
  command, under a form of that window) gets no mark of its own: it holds its window only
  as long as that other mark lasts. A form of that window closed while a timer's notice
  still stands frees the window under the notice. Read, not driven.
* **Where there is no Command window** the whole sentence of a refused new tab is said
  nowhere; the short line in the status line is.
* **The box is raised, not moved.** Where it came up on another monitor it stays there;
  the line in the status line says what to look for.
* **A box with a grab was not changed and not measured here**: `ask_save` (`grab set
  .dialog`) and Tk's own message box (`ask_drop_unsaved()`, the netlister's questions)
  take a grab, and Tk gives no pointer or key event to a window outside a grab's tree.
  That is read from the code, not shown by a row of this suite.
* **The engine's forms** (Place text, the property forms) are marked by their callers
  since issue 2078; nothing of them is changed here.
* **Quit while a load's notice stands is refused** until the notice is answered, as under
  a netlist's notice (issue 1924). A script's forced end of the process is not. Measured
  by hand (File > Quit and `xschem exit`, each with its sentence); no row of this suite
  asks Quit.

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
3. No row moves the pointer with a box that has a grab (the second Limit). By hand, with
   `ask_save` up, the pointer across another window's sheet and a click there leave the
   current window as it was.
4. A window closed by its close button while a notice of `alert_` OTHER than a load's
   stands in it (and outside the walks of issue 1924): the close goes through, and what
   the notice's caller does next is done in the window that came in front (by hand, a
   script's caller: its wire landed in the main window). No caller that clears a drawing
   was found; the callers of `src/xschem.tcl` were not all read.
5. Another sheet loaded INTO the notice's own window while the notice stands (that
   window's own Open button, a script): after OK the window keeps the other sheet's name
   and shows an empty drawing with no unsaved mark. As on the code before; the load does
   not ask whether its window's sheet was changed under its notice.
6. A second `alert_` while one box stands fails on the box's name; where the engine asked
   it (a second load of a file that is not there) nothing is said. As on the code before.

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
| `P1` | the tab row's ` + ` pressed while a load's notice stands, the pointer onto the other window's sheet, OK: no tab is made, the sentence is said, every window whole, none busy, none inside a walk | red on the first cure |
| `P1b` | the designer's next wire and save there write what they should; with no notice the ` + ` makes its tab | red on the first cure |
| `P2` | tabs alone: the ` + `, then a click on the first tab, while the notice of a new tab stands | red on the first cure |
| `P3` | a script's `create_window` while a load's notice stands: no window is made | red on the first cure |
| `P4` | tabs alone: ONE click on the first tab while the notice stands: it does not come in front, the status line says why, its sheet is whole | the line: red on the first cure |
| `L1` | another window is current when a load's notice closes (the refusal of a new tab taken out for the row): the load goes on in its own window | red on the first cure |
| `K1` | the other window lies over the notice's box; a press and a key on its sheet: the box comes up, the line is there, motions add nothing, the line comes down with the notice | red on the first cure |
| `K2` | a notice from a timer while a move rides the pointer; a press there: the move stays in hand, the line says why | red on the first cure |
| `T1` | tabs alone, the notice of a load for a NEW tab; a press on the sheet, motions, a key, motions: the line is in the status line after each, and comes down with the notice | red while the tab in view said the line |
| `M1` | the tab menu's entry that opens the other view in a new tab, while a notice stands, the tab in front of type `spice`: no tab is made and the type stays | red while the entry did not ask (the type became `symbol`) |
| `E1` | a wait of a box that raises (the box goes before it is in view): no notice is left standing, no window busy, the ` + ` makes its tab | green (held by a mutant) |
| `C4` | no window is left busy or inside a walk and no notice is left standing after all of it | green (a control) |
| `G1` | the load's own window is gone when its notice closes (a script closed it): nothing more is done, one sentence, the window that is left is whole | red on the first cure (the main window cleared) |

Mutants, each alone: the mark of `alert_wait` taken out reddens `A1` and `A2`; the mark of
`load_schematic()` taken out reddens `W4`; the unmark of either taken out reddens `U1`,
`A3` or `C4` and most rows after them; a mark put on a window that is busy already
reddens `A4`; the mark of a walk taken out reddens `W5`. `W1`, `W1b` and `W2` are held by
both marks: each single mutant leaves them green, and with both taken out they are red,
as on the code before.
The load's own mark on a window that is busy already is read by the rows of
`tests/headless/test_netlist_holds_window_1924.tcl` (the window's count under a netlist's
notice): they were red while both marks were put on a busy window.

Mutants of the second commit, each alone: the switch back to the load's own window taken
out reddens `L1`; the block that does nothing more where that window is gone, `G1`; the
mark taken off the CURRENT window in place of the load's, `L1` (its window is left busy);
the walk's mark never taken off, `W1` (it reads the walks when the notice has closed) and
rows after it; the load's count of standing notices never taken down ends the suite with
no result (the next window it asks for is refused; `U1` and `C4` read the count); the refusal
of a new tab or window, `P1`, `P2`, `P3`; the call at the end of an event's handling,
`K1`, `K2`; the count of `alert_wait`, `K2` and the `P` rows; the raise of the box, `K1`;
the tab in view for the line, `P2`; the call at a tab's click, `P4`.

Mutants of the third commit, each alone: the line written for the tab in view whatever
the current window is reddens `T1`; the tab menu's entry not asking whether a tab came,
`M1`; the count of `alert_wait` taken down only where the wait did not raise, `E1` (and
`C4` and `G1` after it, which find a notice left standing).
