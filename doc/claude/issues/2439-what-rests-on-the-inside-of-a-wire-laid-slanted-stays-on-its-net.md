# 2439 - A device pin, or a wire's end, on the inside of a wire stays on its net when a move slants the wire

**STAMP:** `v1 claim=fixed tree=9d72b3e01 stamped=2026-12-30 fix=taken open=1`

## What a designer saw

A level wire between two resistors, and on its inside the pin of a third device, or the end of a wire that goes
off to one. With the settings of a first start and a move that takes the wires along, dragging one of the two
resistors up **was refused**. With `Fluid editing` off it was made: the wire was slanted, and the third
device was off its net with no word.

## Why

The same as issue 2438: a wire held by one end was laid straight to its other end, whatever rested between.

## What it does now

**The wire is laid from the moved device to the first place where something rests on it; from there on it stays as
it was.** Nothing on the wire has to move and no net changes. A net label that ties two crossing wires is such a
place too. A label alone on the wire rides along as before (issue 2434), and a wire that only crosses is no
reason to cut.

The Cadence-style settings do the same by their own way (`Auto Join/Trim Wires` has the wire in pieces at these
places before the move); there nothing is changed.

**A pin on the inside that moves too** (two of three devices on one wire dragged off together; a device with two of its pins on the
wire) had been refused in the same way. It gets a short wire from its new place to the wire, as a pin on a wire that
stays has always had, and the held wire is laid to that place.

## The ways there were

1. Cut the wire at that place for the move, the part beyond stays put: **built**. It needs no new
   setting, and it is what the other settings show.
2. Refuse the move with a sentence: that is what fluid editing did. It leaves a designer with no way
   to make an ordinary move.
3. Keep the wire straight with a corner: that is orthogonal wiring, a setting of its own.

## Limits

- Those of issue 2438: the wire moved as a whole, orthogonal wiring without `Auto Join/Trim Wires`, the
  picture under the pointer with fluid editing off.
- A device pin on the crossing of two wires that have no end there is on one of them only. The wire is not
  cut there: its end would join the two nets. The pin can still come off (or the move is refused).
- A pin that moves too gets its short wire only where the door ties pins (the `kissing` doors, so the menu's and the pointer's),
  the selection is not turned or flipped, and no pin of another net is on the short wire's way. Else it is as it was before
  this issue: the move is refused, and with fluid editing off the pin comes off.
- With fluid editing off the slanted piece to the place where it bends can run over another pin of the moved device
  and tie the two, with no word. With fluid editing on such a move is refused.

## Open

1. The bend at the first thing that rests on the wire (built), or a refusal?

## Tests

`tests/headless/test_tap_on_a_slanted_wire_2439.tcl`, both arms.
