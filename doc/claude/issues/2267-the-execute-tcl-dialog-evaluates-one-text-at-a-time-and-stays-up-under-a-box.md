# 2267 — Tools > Execute TCL command evaluates one text at a time and stays up while a box waits

**STAMP:** `v1 claim=fixed tree=c81bc62c2 stamped=2026-12-13 fix=taken open=7`

Item G of the third batch of the twelfth round of `doc/claude/left_1915_batch/`: the card
`execute-tcl-dialog-loses-puts-under-a-box`, option `build` ("the dialog refuse a second
press while one is under way and stay up under a box"). The card is a decision of the driver
on the decisions page (12 December 2026), taken under the user's words of 11 December ("keep
following your recommendation on any decision point"); the user can overrule it. First
written down by the closing reader of issue 2240 (`/home/analog/gbs15/driver/verify13_RQc.md`,
findings 1 and 3) and in that issue's Limits and Open 4. Receipt:
`doc/claude/left_1915_batch/receipts/R14-G-fix.md`. Suite:
`tests/headless/test_execute_tcl_dialog_one_press_at_a_time_2267.tcl`.

## What a designer did and saw

A sheet with an unsaved edit. Tools > `Execute TCL command`, a text that asks a question in
a box (`xschem clear schematic`: the box `Ask Save`, `save file?`), Shift+Return. The box
comes up and the cursor stays in the dialog's text (a box does not take the keyboard out of a
field one types text into: issue 2227).

- Shift+Return once more while the box waits, then the box answered: nothing looked wrong,
  and from then on Tcl's `puts` was gone for the rest of the session. The dialog evaluated
  nothing more (`can't rename "puts": command doesn't exist`), and a script that writes a
  file with `puts` left the file at 0 bytes.
- Escape while the box waits: the dialog closed under the box; when the box was answered a
  background error followed (`invalid command name ".tclcmd.r.r"`), which Tk shows in its
  error box.
- Each further Shift+Return evaluated the text once more: the session's log held the line
  `# declined: xschem clear schematic` three times for one road with three presses.

Older than this round; measured again on the code before the change with generated keys and
with keys made by the X server (rows D1, D1b, D2, D3, D5, D5b, D6, L1 and K1 of the suite,
red there; rows D7a, D7b and D8, the controls, and D6b green there).

**The command port lost `puts` the same way, and that was measured too** (the door that
`--tcp_port` and `xschem_listen_port` open; off unless asked for). A line written to the port
that asks a question (`xschem clear schematic` over the unsaved edit) and, while its box
waits, a second line on the port; or the dialog's text waiting at its box and ONE line
arriving on the port; or a line of the port waiting at a question and the dialog's `Evaluate`
pressed meanwhile: when the box was answered, the background error `can't rename
"::tcl::puts": command doesn't exist`, `info commands ::puts` empty for the rest of the
session, the line that had waited never answered and its socket never closed, and then the
dialog evaluated nothing, a line `puts ...` in the Command window printed nothing, and a
script that writes a file with `puts` left it at 0 bytes (rows P0 to P3 and C1 to C3, red
before the repair pass; P0 needs no display: two lines on the port, the first waiting by
itself).

## Why

Two doors put `puts` aside around what they evaluate (`redef_puts`: the real command becomes
`::tcl::puts`, a stand-in collects what the text prints): the dialog (`tclcmd_ok_button`) and
the command port (`xschem_getdata`). Each gave it back with two `rename` lines of its own at
its end. A door entered while another one's text waited (the dialog a second time; the port
under the dialog; the dialog under the port; the port under the port) found `puts` already
put aside, evaluated, and gave the real `puts` back at its end; when the door that had put it
aside came back, its own `rename puts {}` then deleted the real command. Escape in the dialog
ran the `Close` button's command, which destroyed the dialog whose result pane the first call
writes into at its end.

## What it does now

**One rule for `puts`, in one place** (`redef_puts` and its other half `redef_puts_back`,
called by both doors): who put `puts` aside gives it back, and nobody else. A door that is
entered while another is under way leaves `puts` aside when it ends and hands the outer door
its gathered text back; the last door to leave gives the real command back. So after any of
the nestings above `puts` is whole, each line of the port is answered and its socket closed
(the line that waited too), and what the dialog's own text printed before its box and after
it is in the dialog's pane, with nothing of the port's line in it (rows P0 to P3). The
Command window's own pair (`::ciw_saved_puts` in `ciw_exec`) is not changed and stays whole
under each of the three: a line entered there while both doors wait prints in the Command
window (rows C1 to C3).

**The dialog evaluates one text at a time** (`tclcmd_under_way`, a flag of the dialog's own,
up for exactly the time of the evaluation in `tclcmd_ok_button`, an evaluation that ends in
an error included). While a text is under way:

- **`Evaluate` again (the button, Shift+Return)** evaluates nothing and changes nothing: not
  `puts`, not the text, which stays as typed. The dialog's lower pane says, while a box is up,
  `A command of this dialog is still under way (a box may be waiting for its answer): answer it first. Nothing was evaluated.`
  and, with no box up (a text that waits by itself or has not come back; also in a dialog
  opened anew meanwhile),
  `A command of this dialog is still running: it has to end before the next one is evaluated. Nothing was evaluated.`
  The refused text is kept for the next opening, as `Close` keeps the field: the window's
  corner, which keeps no text itself, does not lose it (row N4).
- **While a box is up** (`tclcmd_box_up`: a box `Ask Save`, a question or an alert of
  `alert_`, a box that holds the pointer, as Tk's own boxes do) **`Close` and the window's
  corner** leave the dialog up, and the pane says
  `A command of this dialog is still under way (a box may be waiting for its answer): answer it first. The dialog stays open.`
- **Escape** typed in the dialog is handed to a box `Ask Save` that is up and holds the
  pointer (the box takes the pointer when it is on the screen and has passed its own wait),
  by that box's own rule for Escape: it answers Cancel at `save file?`; the dialog stays up
  and says nothing. **An Escape typed before the box has come** (right behind Shift+Return,
  or while the text still works before it asks) is not handed to it: the box comes and
  waits, the dialog stays and says the sentence of `Close`; Escape typed again once the box
  is there answers it (rows K2, K3). Before, that Escape destroyed the box under its own
  wait: the question was gone unseen, the main window stayed marked busy until xschem was
  restarted, and the sheet took no Delete. It is handed to no other window: another form
  that is open under the name `.dialog` keeps what was typed in it (the Search form: row F1;
  a form that holds the pointer, as `Input number` does, has no such label either: read in
  the code, not driven by a row). Where another box is up, Escape is as `Close`: the dialog
  stays and says the sentence.
- **With no box up**, `Close`, the corner and Escape close the dialog, as they always did.
  The text goes on; when it comes back its end is safe for a dialog that is gone, and where
  a dialog is up again (opened by the menu's entry meanwhile) what the text printed is shown
  in that dialog's pane (rows N1, N2). With no dialog up at its end, a text that ends with
  an error says one line in the Command window (row E1):
  `A text of Tools > Execute TCL command ended with an error after its dialog was closed: <the error's first line>`
- **Tools > `Execute TCL command` picked again** brings the SAME dialog into view (above the
  main window) and then the box that waits above the dialog; with a box up the pane says the
  sentence of `Close` (rows Q1, Q2). With no box up it says nothing and the dialog is given
  the keyboard, as the dialog made anew is at every other pick of the entry: the key typed
  next is not the sheet's (row Q3; before, a `q` typed next opened a form of the sheet and
  Delete deleted what was selected there). With a box up nothing is taken from the box. With
  nothing under way the entry makes the dialog anew, as before.

When the box is answered the first text ends as it always did and its result follows the
sentences in the pane. With nothing under way every door of the dialog is as it was: two
presses one after the other evaluate twice, `Close` and Escape close and keep the text for
the next opening, the corner closes, the menu's entry makes the dialog anew.

The two places a command is typed keep a flag each, and since issue 2372 each reads the
other's: a line entered in the Command window while the dialog's text is under way is not
carried out, and the dialog's `Evaluate` while a line of the Command window is under way
evaluates nothing; each says one sentence that names the way out (rows D6, D8, C1, C2).
Issue 2372 is the change: until it both were carried out (measured by those rows), and a
text evaluated between the two halves of a typed line took that line's place in the
session log. What those rows held of this issue stays: after the refused press `puts` is
whole, nothing is kept aside, and the flag of the door under way is as it was.

(`redef_puts`, `redef_puts_back`, `xschem_getdata`; `tclcmd_under_way`, `tclcmd_box_up`,
`tclcmd_held`, `tclcmd_say`, `tclcmd_close`, `tclcmd_escape`, `tclcmd_ok_button`, `tclcmd`
in `src/xschem.tcl`.)

## Limits

- **y, n and Return typed while the box waits go into the dialog's text**, as before (issue
  2227's rule): the box `Ask Save` answers to clicks there, and now to Escape.
- While the box `Ask Save` is up it holds the pointer: `Evaluate` and `Close` cannot be
  clicked then (measured with a real pointer by the second reader: the clicks do nothing).
  **The window's corner can be clicked** (the window manager's own button): the dialog stays
  and says the sentence. Shift+Return and Escape reach the dialog too. At a question that
  does not hold the pointer (a Yes/No question of `alert_`) every button can be clicked, and
  is answered as above.
- **Escape is handed only to a box `Ask Save`**, told by the box's own label (a widget no
  other window named `.dialog` has) and by the pointer's hold: the three-button boxes (Escape is Cancel), and the
  two-button boxes whose Escape is No (the questions of a save over a file that changed and
  the replay's question: measured by the second reader at `Has been changed since opening.
  Save anyway?`, answered No, the file on disk as it was). A two-button `Ask Save` box
  without an Escape of its own is not answered by it: box and dialog stay and the dialog says
  the sentence (row D5b). A question of `alert_` takes the keyboard itself, so Escape there
  answers it No as always (row D6b); after a click back into the dialog's text, Escape leaves
  the question and the dialog up and says the sentence (row D6).
- **A click on the dialog while `Ask Save` waits puts the dialog over the box**, which still
  holds the pointer (older; measured by the second reader on the code before and after). The
  way out: Escape typed in the dialog answers the box (Cancel).
- **A text that does not come back** (`vwait` on something that never happens): the dialog
  can be closed and opened again, and no second text is evaluated in it until the first has
  ended, which is never: for the rest of that session the dialog evaluates nothing more.
  Since issue 2372 the Command window takes no line meanwhile either (row C1 enters one
  while a text of the dialog waits, and it is refused); the menus, the keys and the command
  port go on.
- **What a text printed and its result are dropped when no dialog is up at its end** (the
  dialog closed while the text was under way and not opened again). Only an error is said,
  in one line of the Command window (above; measured with the Command window open).
- **A box `Ask Save` that is destroyed before it has passed its own wait** (by a script; the
  dialog's Escape no longer does it) is answered as Cancel is: nothing saved, nothing
  cleared, and the window's busy mark comes off (`ask_save`; rows W1, W2).
- "A box is up" is asked of the windows at that moment, not of the text: a box raised by
  another door (a line of the Command window, the port) keeps the dialog up the same way
  while a text of the dialog is under way, and so does any form that holds the pointer.
- **The command port keeps no flag of its own**: a line that arrives while another text
  waits is carried out, as before; only `puts` and the answers are cured. What a line of the
  port prints with `puts` is not in its answer (the answer is the line's result), as before.
- Which window is in front after the menu's entry was measured under one window manager
  (openbox, on screens of 1366x768 and 1920x1080); with the box `Ask Save` up the entry
  cannot be picked by hand (the box holds the pointer): row Q2 invokes it.
- The replay door is still not asked in this dialog (issue 2240, Open 4).
- Not measured on the user's own X server.

## Open (to decide)

Each is a decision of the driver (the rulings of 12 December 2026 on the second reading of
the item, and of 13 December on its closing reading: cards 4 to 7), taken under the user's
words of 11 December; the user can overrule it. Each says how to undo it.

1. CONFIRM. Escape typed in the dialog while a box `Ask Save` waits answers that box (Cancel
   at `save file?`) and leaves the dialog up. The other side: Escape is only refused with
   the sentence, and the box answers to clicks alone, issue 2227's rule to the letter.
   Recommended: as built (Escape writes nothing and loses nothing at any `Ask Save` box).
   Undo: `tclcmd_escape` calls `tclcmd_close` alone.
2. CONFIRM. The three sentences, and that they stand in the dialog's lower pane (not in the
   Command window, not in a box). Recommended: as built. Undo: `tclcmd_say` hands its
   sentence to `ciw_echo` in place of the insert into the pane.
3. CONFIRM. With no box up, `Close`, the corner and Escape close the dialog while its text
   is still running, and a second text is refused until the first has ended. The other side:
   the dialog stays locked for as long as a text is under way (the first cut: a text that
   did not come back took the dialog away until xschem ended). Recommended: as built.
   Undo: `tclcmd_close` and the corner's script ask `tclcmd_under_way` in place of
   `tclcmd_held`.
4. CONFIRM. The menu's entry picked while a text is under way brings the same dialog to the
   front and the waiting box above it; with no box up it says nothing and the dialog is
   given the keyboard (the ruling of 13 December; until then the keyboard stayed on the
   sheet and the key typed next acted there). The other side: with no box up, make the
   dialog anew as when nothing is under way (the pane's lines are then gone). Recommended:
   as built. Undo: take `focus .tclcmd` out of `tclcmd` (the keyboard stays where it was);
   for the other side, let that branch of `tclcmd` go on to `destroy .tclcmd`.
5. CONFIRM. An Escape typed in the dialog before the box `Ask Save` has come is not an
   answer: the box comes and waits, and the dialog says the sentence of `Close`. A box that
   is destroyed before it has passed its own wait is answered as Cancel is. The other side:
   the Escape is kept and answers the box once it is there. Recommended: as built (a
   question is never answered unseen). Undo: `tclcmd_escape` asks `tclcmd_box_up` and
   `winfo ismapped .dialog` again in place of the pointer's hold; the two lines after the
   waits of `ask_save` are taken out (the main window is then left marked busy on that road).
6. CONFIRM. A text that is refused because another is under way is kept for the next
   opening. The other side: only a text that was evaluated, or one in the field at `Close`
   or Escape, is kept. Recommended: as built. Undo: the `set tclcmd_txt` line in the refusal
   of `tclcmd_ok_button` is taken out.
7. CONFIRM. A text that ends with an error after its dialog was closed, with no dialog up,
   says one line in the Command window; what it printed and its result stay dropped. The
   other side: nothing is said (as it was), or the whole of what the text printed goes to
   the Command window. Recommended: as built. Undo: the `ciw_echo` line in
   `tclcmd_ok_button` is taken out.

## Rows

`tests/headless/test_execute_tcl_dialog_one_press_at_a_time_2267.tcl`. `P0` runs on both
arms (two lines on the port, the first waiting by itself; no box); every other row needs the
display (the dialog and the boxes are windows; without one a `skip:` line names them): `D1`
the road, a second Shift+Return while `save file?` waits, then Cancel, `u` and `U`; `D2` the
next press evaluates and its file holds its text; `D3` a script of the session writes a file
with `puts`; `D5` Escape while the box waits; `D1b` the line `xschem load <file>` typed as a
person types it (a session not started with `--pipe`), a second press, Escape; `D5b` Escape
at a two-button box; `D6` a question without a grab and every door of the dialog; `D6b`
Escape at such a question; `D7a`, `D7b` nothing under way, as before; `D8` the Command
window's line under way and the dialog's `Evaluate`; `P1` port under dialog, `P2` dialog
under port, `P3` port under port, each ending with the user's next actions (the dialog
evaluates and its file holds its line, a line in the Command window prints, a script writes
a file of the right size, `info commands ::puts` is not empty); `C1` to `C3` a line of the
Command window entered while both doors of each of the three wait; `F1` the Search form open,
Escape in the dialog; `N1`, `N2` a text that waits by itself: every way out, a second text in
a dialog opened anew, the text's end with the dialog gone and with a dialog up again; `N3` a
text that destroys the dialog itself; `T1` a box of Tk's own: the corner and `Close` leave
the dialog up; `Q1`, `Q2` the menu's entry while a text is under way; `L1` the session's log
(the `--logdir` arm; a `skip:` line elsewhere): refused presses write no line; `K1` the road
with keys made by the X server, each key sent when what the key before it does has been seen;
`K2`, `K3` Escape typed before the box has come (a text that works before it asks and Escape
0.6 s behind Shift+Return; the keys in one burst; the order is forced, real keys): the box
comes and waits, then Escape answers it, the window's busy count is as before and the key
Delete on the sheet deletes the selected device; `W1`, `W2` a box `Ask Save` destroyed under
its own wait (with `wm_fix` off and on): answered as Cancel, the busy count as before, Delete
deletes; `N4` a refused text and the window's corner; `E1` a text that ends with an error
after `Close`, with no dialog up and with one opened again; `Q3` the menu's entry with no box
up: the dialog has the keyboard, the keys Delete and Escape typed next (real keys) are not
the sheet's. `K2`, `K3` and `Q3` need the X server's XTEST (a `skip:` line names them
elsewhere).
