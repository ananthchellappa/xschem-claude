# 2434 - A net label on a wire that a move lays slanted stays on its net

**STAMP:** `v1 claim=fixed tree=e66764bc5 stamped=2026-12-30 fix=taken open=2`

## What a designer saw

With the stock settings and Options > `Enable stretch` on (or by the Edit menu's `Move objects
stretching attached wires`): two resistors tied by a level wire, a net label in the middle of
it. One resistor dragged up: the wire is slanted, and the label stood between grid points. Often it
was a hair beside the wire: both pins had lost the label's net and were on a net with a number,
with no word. A label dragged beside a slanted wire in the connected drag came to such a place too.

## Why

The label was put at the point of the wire nearest to where the move carried it
(`label_ride_project()`). On a slanted wire that is a fraction, and the test whether a pin is on a wire
compares exactly: the pin was on it or not by the rounding of the division.

## What it does now

- **The label goes to the grid point of the slanted wire nearest to that place.**
- **A label whose own place is still on its net** (the free far end of the wire) stays there.
- **Where the wire passes no grid point between its ends**, the label goes to the end nearer to where it
  stood; a label that you drag yourself stays where it was.
- A grid point where another net's wire passes over is not taken: the label's pin would join the two.
- A slanted wire that the drag itself lays straight takes its label along on the straight wire.
- One undo gives the wire and the label back, and a drag back to the old place too (issue 2428).

The grid is the snap in use. The wires, and moves that leave a wire straight, are as before.

## Limits

- **With orthogonal wiring and fluid editing** (the Cadence-style settings) a straight wire
  is slanted only by the last resort of the router. A label that would come beside such a wire is left as it
  was: many of these moves are refused for that label, and they stay refused. Where such a move is
  made all the same, the label can still stand beside its wire (Open 1).
- Two labels can come to one place, their names printed over each other, where the wire has one grid
  point or none: no other point of such a wire is exact. In a reader's trial with the stock settings
  291 of 2594 connected moves ended so (89 before). The move back gives the old places.
- **With fluid editing on and orthogonal wiring off**, moves that were refused for the label are made now
  (164 of 5604 such moves in the same trial). In 38 readings a sheet pin (or a label on its point) that stood
  inside the wire was left beside it, where the refusal had saved it. The device pins keep their
  net by the label's name.
- A device pin that rests on the inside of a wire, with no wire end there, comes off when the wire is
  slanted. That is another fault, older, and not touched.
- With fluid editing on the router can lay anew a wire that the move did not hold; a label on that wire
  is then left beside it. Another cause, older, and not touched.

## Open

1. In the Cadence-style settings: shall such a move be made, with slanted wires and the label kept, where
   it is refused today?
2. With no grid point on the wire: an end of the wire (built), or refuse the move?

A label dragged beside a wire of 45 degrees stood half a grid step off the grid, on the wire; the
label-ride spec accepted that (its section 5.4). It comes to a grid point now; row M3 of
`test_label_ride` holds it.

## Tests

`tests/headless/test_label_on_a_slanted_wire_2434.tcl`, both arms.
