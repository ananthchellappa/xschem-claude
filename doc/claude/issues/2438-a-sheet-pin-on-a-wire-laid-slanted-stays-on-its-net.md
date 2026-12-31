# 2438 - A sheet pin inside a wire that a move lays slanted stays on its net

**STAMP:** `v1 claim=fixed tree=9d72b3e01 stamped=2026-12-30 fix=taken open=1`

## What a designer saw

Two resistors tied by a level wire, a sheet pin (`ipin`, `opin`, `iopin`) in the middle of it; the settings
of a first start, and a move that takes the wires along (`Enable stretch`, or the stretching entry of the Edit
menu). One resistor dragged up: **the move was refused**. With `Fluid editing` off it was made: the
wire was slanted, the sheet pin stood beside it, and both device pins had lost the port's net, with no word.

## Why

A wire that a move holds by one end is laid from there straight to the end that stays, when wires are not kept
orthogonal. What touched it between its ends was not asked for. A net label rides along (issue 2434); a sheet
pin does not.

## What it does now

- **The sheet pin stays where it is, on its net.** The wire is laid from the moved device to the pin,
  slanted; from the pin on it stays as it was. That is what the Cadence-style settings do, where
  `Auto Join/Trim Wires` has the wire in two at the pin already.
- With several pins on the wire it is laid to the one nearest to the moved device.
- A net label or a wire that meets the wire at the pin's place stays there with it.
- A move along the wire leaves one wire, as before. Past the pin, too: the wire then reaches from the
  pin to the other device.
- One undo, or the drag back, gives the one wire of before.

The pin does not ride along as a label does: it is a port of the cell, and other wires may meet at its place.

## Limits

- With orthogonal wiring on and `Auto Join/Trim Wires` off (no shipped set of settings) nothing is changed.
- A wire that is moved as a whole (both its devices picked, or the wire itself) still leaves a sheet pin on its
  inside behind: refused with fluid editing on, lost with it off. Another cause: the connected move puts short
  wires at the ends of such a wire only.
- With fluid editing off the picture under the pointer shows one slanted wire; the release lays it to the pin.
- After the move the wire is two wires. `Join/Trim Wires` makes one of them again when they lie in one line.

## Open

1. The sheet pin stays and the wire bends at it (built), or shall it ride along on the slanted wire as a label does?

## Tests

`tests/headless/test_sheet_pin_on_a_slanted_wire_2438.tcl`, both arms.
