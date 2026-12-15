# 2304 — A drag that ends where it began gives the wire ends back

**STAMP:** `v1 claim=fixed tree=ee873322f stamped=2026-12-15 fix=taken open=1`

Item B, part 1, of the fourth batch of the twelfth round of the batch
`doc/claude/left_1915_batch/`: one card of the batch's decision page ("a drag out and back
leaves the two wires selected"), which the user answered OK on 14 December 2026: "a drag
that ends where it began gives the wire ends back, as every other drag's end does". The
receipt is `doc/claude/left_1915_batch/receipts/R15-B-fix.md`; the probes and their logs
are in `/home/analog/gbs15/R15/B/`. Suite:
`tests/headless/test_drag_out_and_back_gives_wire_ends_back_2304.tcl` (registered, both
lists). The pass that removes wires after a move, and its sentence, are issue 2326.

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

## Rows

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
- **A turn or a flip in the middle of the drag is dropped** when the drag ends where it
  began (Alt-r, Shift-R, Alt-f, Shift-F with the button held; older: the return tests the
  distance only). Measured on both builds: the device is as it was; since this issue the
  wire ends are given back there too.
- **A copy by Shift and a drag** has its own zero-distance return, which this issue did
  not change: it takes no wires (row D3-shift).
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

1. The return tests the distance only (the second Limit): whether a turn or a flip made in
   the middle of a drag should be kept when the drag ends where it began is older than
   this issue and was not asked here.
