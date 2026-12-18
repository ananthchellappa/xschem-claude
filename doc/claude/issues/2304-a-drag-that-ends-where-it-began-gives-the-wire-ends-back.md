# 2304 — A drag that ends where it began gives the wire ends back

**STAMP:** `v1 claim=fixed tree=ee873322f stamped=2026-12-17 fix=taken open=2`

Item B, part 1, of the fourth batch of the twelfth round of the batch
`doc/claude/left_1915_batch/`: one card of the batch's decision page ("a drag out and back
leaves the two wires selected"), which the user answered OK on 14 December 2026: "a drag
that ends where it began gives the wire ends back, as every other drag's end does". The
receipt is `doc/claude/left_1915_batch/receipts/R15-B-fix.md`; the probes and their logs
are in `/home/analog/gbs15/R15/B/`. Suite:
`tests/headless/test_drag_out_and_back_gives_wire_ends_back_2304.tcl` (registered, both
lists). The pass that removes wires after a move, and its sentence, are issue 2326.
Part 3a of the item (17 December 2026) is the section "In the middle of a held drag"
below: another button, a turn or a flip, a key. Its suite:
`tests/headless/test_mid_drag_other_button_turn_or_key_2304.tcl` (registered, both lists);
its measurements are in the receipt under "Part 3a" and in `/home/analog/gbs15/R15/B/p3/`.

## What a user did and saw

With a drag that takes the wires on a device's pins along (the Cadence keys: the plain
drag; the other set of keys: the drag with `enable_stretch` on), the button is pressed on a
device, the device is dragged away, taken back to where it was and let go there. Measured
on the code before this issue (the bench of the suite: V1 with a wire on each pin):

1. **The wire ends stayed selected.** Three things selected (V1 and the two wire ends on
   its pins), drawn selected, where a click on V1 leaves one (the selection's own count;
   the status line is not written at the release and keeps the last motion's words). The same with fluid editing off, and the same when the hand was only not quite
   still: zoomed in, the pointer moved 4 right and 3 down with the button held, never
   leaving the press's grid point, and back.
2. **The next move left the two wires selected, whole.** `m` and a click away, or a second
   drag that moved: V1 went there with its wires, and after it the two wires were selected
   whole beside V1.
3. **The Delete key then took the wires with the device.** After that move the key deleted
   V1 and two wires. A wire the user held by ONE end beside a device (the end taken by a
   rectangle with `enable_stretch` on), the device dragged out and back: the wire was left
   selected whole, and the Delete key right after the release deleted it.
4. **`u` after it left V1 and its two wires selected, whole** (a wire drawn first, so that
   there is a step to take back), and the Delete key after that `u` took the two wires.
5. The same one level down in a block, and with the undo kept in memory.

What was right already and stays: a click (no motion), a drag with Ctrl or Shift, the
settings the binary starts with (the drag takes no wires), a device whose pins stand on
pins and not on wires, and every drag that moved.

**Why.** The press of such a drag calls `select_attached_nets()` (`src/select.c`), which
marks the wires on the pins of what moves by an end. A drag that moved takes them out again
in the tail of the END of `move_objects()` (`src/move.c`), a drag given up in its ABORT.
A drag that ends with no distance leaves the END early ("button released after clicking
elements, without moving"), before the tail: the marks of a move with wires were taken down
there, the wire ends were not. At the next move they were counted as wires the USER had
selected, and that move's END leaves the user's wires selected whole.

## What it does now

The zero-distance return of `move_objects()` END gives every wire the press's grab changed
the state it had before the press, through `stretch_wait_given_up()` (`src/select.c`, the
function of issue 2285 for a stretch move that waited and was given up), by the record
`select_attached_nets()` keeps of what it changed. So after a drag out and back:

- the device alone is selected, as after a click on it; the status line counts one thing,
  and the window shows no wire end selected (it is drawn again when a wire's state
  changed: with a display, the picture is that of the device selected by a click);
- where the device pressed was part of the selection (Shift and a click on it, or a
  rectangle), the selection after the gesture is the selection before the press: a wire
  selected whole WITH the device is still selected whole, a wire held by one end with it
  (in the user's settings: Ctrl held while the rectangle is drawn) is held by that end
  again, a second device selected with it stays selected. Where the device pressed was NOT
  part of the selection, the device pressed alone is selected, as after a click on it (the
  press replaces what was selected, as every press does; the END does not);
- the next move, by its key or by a drag, is the move it is after a plain click: the device
  alone is selected after it, and the Delete key takes the device and no wire;
- nothing else changed: the wires are as before the drag, the sheet is not marked changed,
  the drag makes no undo step and no line of the session log beyond the press's own
  (`xschem select_at`), and the lines of such a session given again in a fresh xschem end
  as the session did.

It holds at both doors of such a drag, with fluid editing on and off, one level down and
with the undo in memory. A drag that took no wires records nothing and is as before. A
drag that moved is as before, line for line of the saved sheet, at the three settings the
suite pins (the user's, fluid editing off, the settings the binary starts with).

**The rule built, where the card does not spell it out.** The wires get the state they had
BEFORE THE PRESS. Two older rules were at hand and give other answers for a wire the user
held by one end: the END's tail makes the user's wires whole, and the fluid ABORT leaves
them as the grab left them and applies only with fluid editing on. The record's rule is
the one that leaves the selection as if the drag had not been, at every setting.

## In the middle of a held drag: another button, a turn, a key (part 3a)

**What a user did and saw** (measured with a real pointer and real keys, the user's start
line and settings, a copy of `tb_bandgap`; the left button held on a source, the device two
grid steps out):

1. **A wheel notch, the middle button or the right button put the device down where it
   was.** After a notch no move was under way, the sheet was marked changed, nothing was
   selected, and the hand that went on with the button still down drew a selection
   rectangle; bringing the pointer back and letting go did nothing. The same in a copy by
   Shift and a drag: the notch put the copy down. In a move begun by its KEY the wheel
   moves the view and the move goes on, the middle button pans, and the right button
   raises the context menu.
2. **A turn or a flip was dropped** when the button was let go at the press's place
   (Shift-R, Shift-F, Shift-V, Alt-r, Alt-f, Alt-v): the device as before the press, no
   step, no line. Let go anywhere else the turn was made.
3. **A key did its work on a sheet in mid-move.** The Delete key deleted the device, and
   letting go at the press's place brought it back with the sheet marked changed. A key
   that asks something (`q`, `i`, `l`, `p`, `b`, Ctrl-f, Ctrl-Shift-S and others) raised
   its form over a drag that went on. Some keys put the device down in mid-drag, and one
   left it off the grid. The receipt's third table has every key.

**Why.** `handle_button_release()` (`src/callback.c`) ended a drag at the release of any
button. The zero-distance return of `move_objects()` END (`src/move.c`) asked the distance
alone. And a key reached its own code with the move's bit up; only the keys of issues 2259
and 2286, Escape, `u` and the redo knew what to do with it.

**What it does now.**

- **Only the button that began a drag ends it** (`held_drag()`). In the middle of a held
  drag the wheel with no modifier, with Shift or with Ctrl moves the view and the drag goes
  on; the plain middle button pans and the drag goes on; the right button, a chord of the
  middle button and the wheel with Alt do nothing. The device stays in hand until the left
  button is let go, and that END is the one of a drag with no notch (the saved sheet is
  the same, line for line). The same in a copy by Shift and a drag.
- **A drag that was turned or flipped is made**, wherever the button is let go. At the
  press's place the sheet is the one a move by its key gives when it is turned by the
  same key and put down where it was taken: the device turned in its place, the wires on
  its pins following, one undo step, the sheet marked changed, and the line `xschem
  move_objects 0 0 <turn> <flip> ...` in the session log. Four quarter turns or two flips
  come back to no turn: that is again the drag that ends where it began. The same where
  the pointer never moved at all: the button pressed on a device, the turn key, the button
  let go. That turn was made only if Shift was still down at the release (so never for
  Alt-r); the three tests of `handle_button_release()` that take a release with no motion
  for a click now ask the turn too, and it is made whichever of the key and the button is
  let go first. A press and a release with no turn and no motion is the click it was.
- **A key gives the drag up first and then does its work** (`held_drag_key()`): the device
  is back where it stood and still selected, the wire ends are given back, the sheet is
  not marked by the drag, the sentence of a door's give-up says so, held and once in the
  Command window (`Move given up, as Escape does`, what the keys of Quit and of the way up
  already said over a held drag, issue 2113), and the key then acts on what is selected. The Delete key deletes the device
  once; `u` brings it back where it stood before the press. Until the button is let go the
  pointer draws no selection rectangle, and that release is nothing more. The drag's own
  keys go on as they did: Shift, Ctrl and Alt by themselves, Escape, `u` and the redo
  (each is the give-up and nothing more), the turn and flip keys, `h` and `v` (they hold
  a drag to one direction), and the keys that MOVE the view by the binding table (`f`,
  the arrows, the zoom keys; not the toggles of the view: one of them raises a box). Every other key gives the
  drag up, a key with no work of its own too.
- **A copy given up leaves nothing behind.** A copy writes a file when it begins (the
  selection, for a second window to take the copy from) and removed it only when the copy
  was made. Given up by a key of the rule above or by Escape, with what was copied still
  selected, the file stayed; when nothing was selected any more and the pointer came back
  into the drawing area, the window took the file for a copy sent to it: a copy by Shift
  and a drag given up, then the Delete key, and the deleted device hung on the pointer, to
  be put down by the next click. `copy_objects()` ABORT (`src/move.c`) now removes the
  file as the END does. This cures Escape's road too, which was older than part 3a.
  With two windows the give-up is a give-up everywhere: a second window that had taken the
  copy up and holds it in hand gives it up when the pointer next comes into it (its sheet
  whole, nothing put down by the next click), and a copy of its own that the second window
  had under way ends there the same way; before, the copy stayed alive in the second
  window after Escape in the first (row C6, with a display).
- **A copy turned and let go where it began leaves its original as it was.** No copy is
  made there, as before. The original kept the box of the turned preview: a click on the
  device as drawn selected nothing, a click beside it where the preview had been selected
  it, and a second Shift-drag from it drew a selection rectangle, until the sheet was
  loaded again or everything was selected and let go by Escape (either brought the box
  back). That return of `copy_objects()` END now takes the turn back as the ABORT does.
- **The mark of a given-up drag never outlives the next press.** Where the release of the
  button never reaches the window (a box the key raised took it), the next press of the
  left button is a whole click, on a graph too (`handle_button_press()`).
- **A drag held to one direction stays on the grid.** `v` (or `h`) in the middle of a drag
  holds it to the vertical (the horizontal), as before. The column it kept was the place
  of the press as the pointer had it, between two grid points, and the device was put down
  off the grid by that fraction (650.154 for 650 on the bench that was measured). The
  coordinate is now read on the grid (`saved_on_grid()`, `src/callback.c`). A move begun
  by its key had no such fault: it saves the snapped place.
- The session log of each given again in a fresh xschem ends as the session did; no new
  kind of line was needed.

## Rows

`tests/headless/test_mid_drag_other_button_turn_or_key_2304.tcl`: W (another button), T (a
turn or a flip; T4 the turn at a press with no motion), K (a key; K11 to K13 the mark of a
given-up drag), C (a copy by Shift and a drag: a notch, a key, Escape, the file after each,
the Delete key and the pointer back in the drawing area, the turn let go where it began;
C6 two windows), L (the session log given again, with `--logdir`). T6 and T7: a flip at a
press with no motion, and four quarter turns there. The row on a graph (K11-graph) and
the row with two windows (C6) need a display.

`tests/headless/test_drag_out_and_back_gives_wire_ends_back_2304.tcl`: D (the gesture at
its doors and what is as before), E (a wire from the device's pin to a free end), K (one
key further on: the Delete key, `u`, `U`, a move by its key, a second drag, `q`), U (what
the user had selected stays), X (one level down, the undo in memory), P (the window's
picture, with a display), M (a drag that moved: the saved sheet), L (the session log given
again in a fresh xschem, with `--logdir`). Seen red on the code before the cure: the
receipt names each.

## Limits

- **Only the drag.** A move begun by its KEY and put down by a click where it was taken
  runs the whole END, as before: measured on both builds, the device alone is selected
  after it (the END's tail gives the wire ends back) and the sheet is marked changed, which
  the drag out and back does not do (older; issue 2237's Limits).
- **A turned drag is the MOVE's sheet, not the in-place key's.** A device turned by its key
  with no drag keeps its place and leaves the wires where they were (its pins come off
  them); the same turn in the middle of a drag takes the wires on its pins along, as every
  drag does. The device ends alike in both; the wires do not (Open 1).
- **A copy by Shift and a drag** has its own zero-distance return: it takes no wires (row
  D3-shift), and a copy that was turned or flipped in its middle and let go at the
  press's place makes NO copy (a turned copy on top of its original was not asked for).
  The turn's preview and the original's box are taken back there (row C5).
- **The wire-end drag is not under the rule.** A wire's end or a shape's point dragged by
  itself is not a held drag (the press marks it another way,
  `xctx->shape_point_selected`). Measured with a real pointer, the same before and after
  part 3a: a wheel notch in its middle puts the end down where it is, and the Delete key
  there deletes the wire and leaves the move's bit up until the button is let go. A key
  reaches its own door as before (a paste taken there is still put down at the release:
  row H3 of issue 2286's suite). Not built, because it is not one test at one place: the
  other buttons would come under `held_drag()` by one condition, but a key asks its own
  question (`held_drag_key()`, a second place), and the release that a key's give-up
  makes nothing of is the one that runs `end_shape_point_edit()`, which takes the half
  selection of the end down (a third). A wire selected whole and dragged IS a held drag
  of the rule (measured). A wire BEGUN from a pin by a press and a drag is not: after a
  wheel notch in its middle the release leaves the wire begun (the same before and after;
  Escape ends it, the sheet is not changed).
- **The sentence does not say which key gave the drag up.** It is the general one, `Move
  given up, as Escape does` (`Copy given up, as Escape does` for a copy).
- **`h` or `v` pressed with nothing under way holds the NEXT drag to one direction, and
  says nothing** (older; measured in the second reading of part 3a). The drag that
  follows goes straight along one axis until it is let go.
- **Alt and the wheel in a move begun by its key** changes the bus width of a device in
  hand, as before (older). In the middle of a held drag the wheel with Alt does nothing.
- **The sentence over a held drag is the general one for every key.** A key with a door of
  its own (a drawing key, the paste, a save, the netlist) said its own sentence there
  (`Rectangle: move given up, as Escape does`; a save added what was written); the rule
  comes before that door, so the door finds no move and says nothing. In a move that is no
  held drag each door says its own, as before. Row G3 of issue 2259's suite and rows H1
  and H2 of issue 2286's were turned with this change, with the reason beside each.
- **A drag whose release never reached the window** is not a held drag for another
  BUTTON: the button's bit is asked in the event. A key gives it up all the same. The case
  is a box that takes the pointer for itself while the button is down; a button let go
  outside the window, over another program, DOES reach the window (the press holds the
  pointer: measured in the second reading of part 3a).
- **A click in the window that sent a copy puts the copy down in the OTHER window**
  (older, the same before and after part 3a): a copy begun by its key in one window, the
  pointer into a second window (the copy in hand there) and back, a click on the first
  window's sheet: a hand meets a device added to the sheet it is not on, and the first
  window's copy stays under way until the pointer next enters it.
- **The line of a copy put down in a second window names the selection file** (older, the
  same before and after): `xschem paste <x> <y> -file <the folder of the settings>/.selection.sch`.
  That END removes the file, so a replay of the session log in a fresh xschem meets a line
  it cannot carry out.
- **A graph takes no press and a second window does not open without a display**: rows
  K11-graph and C6 run on the display arm and with `--logdir`.
- **On Windows** an Alt chord of a button comes to the engine without the left button's
  bit: there the Alt chords of the wheel in the middle of a drag are as before. Read.
- The keys that leave the sheet for another window, tab or level, that end the session or
  start another program were not pressed in the middle of a drag by the builder's sweep
  (the receipt lists them); a second reader of the part pressed them, 26 chords by real
  keys: the rule holds for them.
- **With no display** the key `q` asks no form and the window has no picture: rows K8 and
  P run on the display arm; rows L run with `--logdir`.
- The forms the key `q` asks were stood in for and left with nothing changed; a form
  answered OK with a change after a drag out and back was not driven.
- How the gesture was driven: by the suite through the window's events (`xschem callback`)
  on the suite's bench (one row of it on a transistor, one with a second device dragged
  after the gesture); by a probe through the window's own bindings; and with a REAL pointer
  (the X server's own presses, motions and keys on a private display, at 1920x1080 and at
  1366x768), the user's start line and a copy of the user's settings, on every device of
  copies of sheets of the sky130 workarea (`tb_bandgap`, `bandgap_opamp`,
  `test_comparator`, and `test_inv` with its buses): no device of them keeps a wire end
  selected after a drag out and back, where most did before (the measurements are in
  `/home/analog/gbs15/driver/verify15_B1.md`). Not driven: the user's own screen, Xwayland,
  a hand. The suite has no row by a real pointer (no suite of this family has a helper for
  one).

## Open

1. A turn or a flip made in the middle of a drag is kept (part 3a). What it gives at the
   press's place is the sheet of a move (the wires on the pins follow), not the sheet of
   the same key pressed with no drag (the wires stay). Which of the two a designer wants
   there was not asked. It stands as built until the user says otherwise.
2. Every key that is not the drag's own gives a held drag up, a key with no work of its
   own too, and the sentence is the general one, whichever key it was. The narrower rule
   (only the keys that are known to edit) needs a list of keys kept by hand. Both stand as
   built until the user says otherwise.

Both are put to the user on the batch's page (its items 780, 781 and 784).
