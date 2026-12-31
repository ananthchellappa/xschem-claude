# 2440 - A net label dragged along its wire pulls no loose piece of wire out past a pin

**STAMP:** `v1 claim=fixed tree=9d72b3e01 stamped=2026-12-30 fix=taken open=1`

## What a designer saw

A level wire between two resistors, a net label on it, `Enable stretch` on. The label dragged along the wire
by its small square: the label went along, and so did one end of the wire. It stuck out past the
resistor's pin, a loose piece as long as the drag. No net was changed as a rule; where the drag was long enough the piece
reached the resistor's other pin and shorted it. With the Cadence-style settings
the same move gave the same piece.

## Why

The small square of a label is on the wire, and the press finds the wire: what is dragged is the whole wire, and
the label rides on it. A move that takes the wires along ties the ends of such a wire to what stays there by
short wires. Along the wire's own line the one short wire lies on the wire and the other one goes out past the pin.

## What it does now

**A wire whose two ends are both on something that stays is not moved along its own line.** The label on it goes
along the wire and stops at its end, however far the drag goes. It holds for level, upright and slanted wires, in every setting.
A drag that leaves everything where it was (a wire with no label on it, or a label that is at the end already) is no edit:
no undo step, and the sheet is not marked as changed. What stays: a device pin, a sheet pin, a wire that the move does not take along.

## What stays as it was

- A drag to the side takes the wire along and ties its ends.
- An end that nothing holds, or a corner whose other wire goes along: the wire is moved.
- The plain move, and a move with a device or a second wire picked too.

## Limits

- On a slanted wire that a tap has bent (issue 2439), a label beyond the tap can go over to the piece that is
  slanted, though the wire under it stayed. Its net is right.
- With fluid editing off the picture under the pointer shows the wire going along; the release leaves it.

## Open

1. A press on the label's small square: shall it find the label and not the wire? Then a drag to the side
   would bring the label back to its wire, where today it takes the wire along.

## Tests

`tests/headless/test_label_dragged_along_its_wire_2440.tcl`, both arms.
