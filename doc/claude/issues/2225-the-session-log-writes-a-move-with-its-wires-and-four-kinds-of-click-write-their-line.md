# 2225 — The session log writes a move as what it was (with the wires on its pins, or without), and four kinds of click write their line

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-11 fix=taken open=1`

Item RB of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card `older-the-session-log-a-pick-up-after-the-key-m-is-written-as-a-connected-move-and-
four-kinds-of-click-write-no-line` (N10; first written down as defect card N2-13 of issue 2162's
item), answered by the user on 2026-12-10 with its recommendation ("The session log writes the
pick-up as what it was, and a line for each of the four clicks"). The receipt is
`doc/claude/left_1915_batch/receipts/R12-RB-fix.md`; the probes and their logs are in
`/home/analog/gbs15/R13/RB/`. Suite: `tests/headless/test_log_pickup_and_clicks_2225.tcl`
(registered, both lists; its rows read the session log and run with `--logdir`).

## What a user did and saw

With the Cadence keys and nothing selected: the key `m`, a click on a device (it comes up
with the wires on its pins), a click where it goes. The device moved, its wires went with it
and the labels on the wires' far ends rode along. The session log gained

    xschem select_at 0 0
    xschem move_objects -100 0 kissing

Tools > `Replay action log...` on those lines, on the sheet as saved, moved the device and its
wires and left the labels where they were, off their wires: another sheet than the session's,
with no word. Measured on the suite's bench, the same happened for a device selected by a
click and then moved with `m`, and for a device dragged: the card's `Today` names the pick-up
only, and says the replay "goes alone and stubs are made"; what the replay leaves depends on
the sheet, and on every sheet tried it was not the session's.

And four kinds of click wrote no line of their own, so the log given again ended with another
selection and no highlight:

- the Alt click, which takes one object off the selection;
- the click of the deselect mode (the key `d`), which does the same, for an object or a pin;
- the click of the net highlight mode (the key `9`) and of the unhighlight mode (`8`): the
  log got the `xschem select_at` of the wire the click selects for a moment, and nothing for
  the highlight or for the wire being let go again: the replay ended with the wire selected
  and no net highlighted;
- a click that takes a pin (Options > pin selection on).

## What it does now

**The move.** The line of a move that took the wires on the pins of what moves ends with the
word `stretch`:

    xschem select_at 0 0
    xschem move_objects -100 0 kissing stretch

`stretch` is a word the one-shot form of `xschem move_objects` has always had: it takes the
wires on the selection's pins before the move starts, as the key does. The log's lines given
again now end where the session ended: the devices, the wires, the labels, the selection
(after a drag: the sheet; its selection is in Limits).
The word is written by the one function every move by hand ends in (`end_move_copy_logged()`,
src/callback.c) for a move whose door took the wires and started the move in one step: the
pick-up after `m`, a selection made by hand and then `m`, the plain drag, a move turned on
the way (`xschem move_objects 60 -140 1 0 -anchor 200 -0 kissing stretch`), and, in the
profile without the Cadence keys, `m` with `enable_stretch` on and something selected
(`xschem move_objects -100 0 stretch`), the stretch drag, and Ctrl-m and Ctrl-Shift-M with
`infix_interface` on. A move that leaves the wires where they are (Shift-M) and a copy carry
no such word, as before.

**The four clicks** write the command a script has for what the click did:

| the click | its line |
|---|---|
| Alt click on a selected device, wire, text or shape | `xschem select instance 0 clear`, `xschem select wire 0 clear`, `xschem select text <n> clear`, `xschem select rect <layer> <n> clear` (and `line`, `poly`, `arc`) |
| a click of the deselect mode on a selected object | the same line |
| a click of the deselect mode on a selected pin | `xschem select pin 7 1 clear` |
| a click of the net highlight mode on a wire or a label | three lines: `xschem select_at <the click's place>`, `xschem hilight_net_interactive selection`, `xschem select wire 0 clear` |
| a click of the unhighlight mode | the same with `xschem unhilight_net_interactive selection` |
| a click that takes a pin, with or without Shift | `xschem select pin 7 1` |

A click that takes nothing off (on an object that is not selected, on the empty sheet, on a
device's body in the highlight mode) writes nothing, as it does nothing. The second line of
a highlight click carries the word `selection`: the same work on a selected net, and nothing
at all when no net is selected (a word the two commands have since this issue's repair pass;
the plain command, the key's, switches the mode on then). Called with the word, the command
writes its own line with the word, so the log of a session that was GIVEN such lines (a
`source` typed in the Command window) is as fail safe as the first. The lines are shown
in the Command window's pane as every line of the log is.

**The command `xschem select_at x y`** reads the place it is given, with and without a
crosshair, and its line names the place given (the last pass; before it the line was the
snap point of that place under the crosshair, and a log of the stock settings given again
there by a typed `source` wrote a second log that took other objects: row L2). Only a CLICK
is written at the snap point, and only where the crosshair stands for the pointer, because
there the click read the snap point. A place on the grid gives the line it always gave.
Typed in the Command window with no click held before it, the line stands once (row L4).

Forty mixed actions of these kinds on the suite's bench (clicks, Shift clicks, pick-ups after
`m`, Alt clicks, deselect mode clicks, net highlight clicks, clicks that take a pin), then the
log given again on the bench as saved: the replay ends where the session ended (row M1). The
same measure in the user's form (forty actions after the workarea's start line on its bandgap
bench, then the log given again in a fresh start) ends where the session ended, and did not
on the code before (the receipt, "The card's own measure").

## Limits

- **The numbers.** The lines of the clicks name their object by its kind and the number it
  has on the sheet at that moment (`instance 0`, `wire 0`, `pin 7 1`), as the lines of the
  forms name theirs: no command of `xschem` takes an object off the selection by a place. A
  log given again on a sheet whose objects stand in another order takes another object.
- **A plain click on a pin lets go of what was selected before it.** Since issue 2242 the
  press on the pin writes `xschem unselect_all` when it let something go, before the pin's
  line: the replay ends with the pin alone (row G3 pinned the limit and now proves the cure).
  A plain click on the empty sheet that lets a selection go writes that line too, since the
  user ruled it on 12 December 2026 (issue 2242). Issue 1620's own question, the line for the
  internal callers of `unselect_all()`, is not answered by that.
- **A drag of an object that was not selected** leaves the selection of before its press in
  the session. Since issue 2243 the move's own line says so with the word `deselect`, and one
  `xschem select ...` follows for each object the drag gave back; the replay ends with the
  session's selection.
- **A log written before this issue** has no word `stretch` and is run as it was (row
  P-older): the device and its wires go, the labels stay.
- **The three lines of a highlight click lean on the first.** `xschem select_at` holds the
  place the click READ: the snap point where the crosshair stands for the pointer (the
  Cadence settings; the line is what it has always been), the arrow's own place where no
  crosshair does (the stock settings; before the repair pass the line held the snap point
  there too, and given again it found another object or none: rows C). On the session's
  sheet the replay so finds the object the click found. On a sheet that DIFFERS, where that
  place finds another net, the highlight goes to that one; where it finds nothing, the
  second line does nothing (the word `selection`: no mode is switched on, and with no
  display no error is printed; row H5, row O-word). The third line names its object by
  number: on a sheet whose numbers moved it takes another object off the selection, or
  none, and the object the first line selected stays selected.
- **Entering the highlight mode with its key and leaving it with Escape write no line**, as
  before: a log that ends inside the mode replays to the same highlights with the mode off.
- **The key 9 with a net selected** writes the plain `xschem hilight_net_interactive`, as
  before this issue: given again on a sheet where nothing is selected at that moment, that
  line switches the mode on (older; not changed).
- **The view is not in the log, and since the repair pass that reaches a click BESIDE a
  wire with the stock settings** (no crosshair; the crosshair's form is untouched). The
  closing reader's measure: a click 3 beside a wire, then Delete; the log holds the arrow's
  place (`xschem select_at 2.894538869 -59.85094037`; before the repair pass the snap point,
  `xschem select_at 0 -60`, which lies ON the wire and is found at any zoom). Given again
  in a view zoomed in 7 steps or more the line finds nothing and Delete deletes nothing,
  where the snapped line found the wire; it holds up to 6 steps in, 5 steps out and at
  another window size. The same for a highlight click there (no net highlighted). A click
  on a device is found by its box at any zoom. Built since by issue 2250: with no crosshair
  the click's line ends with `-pick <d>`, the pick distance of the view it was made in, and
  the command looks within it at any zoom (the crosshair's line is what it was).
- **The third line of a highlight click is not in a SECOND log.** It is the command `xschem
  select <kind> <n> clear`, the scripts' own way to take one object off the selection; the
  `select` arm of the `xschem` command writes no line (with or without `clear`), and only a
  line typed alone in the Command window is written, by the window's own writer. So when a
  log is given again by a typed `source` with the session log on, the log THAT session
  writes holds the click's first two lines and not the third: given again, it highlights
  the same net and leaves the wire (or label) of the click selected, where the session had
  nothing selected (row L3b pins it). Whether a selection command called from a script
  writes a line is the question of issue 1620 (the user's by name: the same lines would be
  written for every caller inside the program); not built, on the list of the item that
  follows this one. The door (Tools > `Replay action log...`) writes no lines at all.
- **A stretch move that WAITS for its click**: Ctrl-m and Ctrl-Shift-M with
  `infix_interface` off, and Edit > `Move objects stretching attached wires`, take the wires
  at the door and start the move at the next click. Since issue 2245 the line of such a move
  carries the word too. `xschem move_objects stretch` typed with no distance is in the log as
  its own line, which takes the wires in a replay; its move's line carries no word.
- **Where the wires were not taken for this move the word is not written**, though the
  engine's own mark is up: after a waiting stretch move was given up with Escape (the mark
  stays; the next move's END still reads it), and for the other profile's `m` with
  `enable_stretch` on and nothing selected, whose click picks the object up without its
  wires (rows P16, P17). The END of such a move runs the passes of a move with wires on a
  move without them; that is older, the engine's, and not changed here; a replay of such a
  move is a move without wires, as before this issue. *Since issue 2357
  (`doc/claude/issues/2357-a-waiting-move-takes-the-wires-of-its-pick.md`) the second of
  the two is replaced: that click takes the wires of what it picks and the move's line
  carries the word (row P17 turned); the first, after a wait given up, stands.*

## Open (the user's to decide)

1. The lines of the four clicks name objects by number. Options: keep it (as the forms do);
   or a device by its name (`xschem select instance R1 clear`), which reads better and finds
   the wrong device where two have one name.

The drag of an object that was not selected, which stood here, is built (issue 2243), and
so is the click on the empty sheet that lets a selection go (issue 2242; the user's ruling
of 12 December 2026).

## Suite

`tests/headless/test_log_pickup_and_clicks_2225.tcl`, registered in both lists of
`tests/run_regression.tcl`. Rows P (the move: the pick-up, the selection by hand, the drag,
the controls, a turned move, the other profile, a log of before), A (the Alt click), D (the
deselect mode: an object, a pin), H (the highlight and unhighlight modes), G (a click that
takes a pin; G3 was the limit above and proves its cure since issue 2242), M (forty mixed actions), T (two tabs: a
click and a key in a second tab leave the first tab's move its word), C (no crosshair, a
click between two snap points: the line names the place the click read; with the crosshair
the line is the snap point's, as it was), H5 and O-word (the word `selection`), L (the
last pass: the command's line names the place given, also under the crosshair; the second
telling of a log, by a typed `source`; a typed `xschem select_at` stands once; L3b is the
limit of the third line, pinned as it is). Rows P-older and P-word run on every
arm; the others read the session log and run with `--logdir`.
