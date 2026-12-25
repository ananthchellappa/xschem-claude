# 2394 — A wire through a moved pin is not left as a chevron, and a label at a feed's far end stays

**STAMP:** `v1 claim=fixed tree=396cca1f1 stamped=2026-12-25 fix=taken open=7`

Two older faults of the move that takes the wires on the pins along, both met while the
connected move was driven over the example sheets. Suite:
`tests/headless/test_through_wire_stays_and_far_label_stays_2394.tcl` (registered, both
lists).

## What a designer did and saw

Measured before the change with the Cadence key file sourced (`fluid_editing`,
`orthogonal_wiring`, `autotrim_wires` and `fluid_enforce_invariants` on).

**1. A chevron on a bus.** A row of bus taps on a bus, each with its bus pin on the bus and
its tap pin one grid beside it. There are two ways to move a device with its wires:

- the armed way (the key `m` of the Cadence keys, a plain drag, a turn or a flip in place): at
  a pin on a wire that runs through it, it leaves the run where it lies and puts one short
  wire from the pin to the run;
- the way that adds no wire (Control-M, Edit > `Move objects stretching attached wires`, a
  typed `xschem move_objects dx dy stretch`): it holds the run by both halves and lays each
  half anew.

The middle tap picked and moved ONE grid across the bus by the second way, so that its tap
pin came to stand on the bus's own line: the two halves of the bus between the neighbouring
taps were saved SLANTED, a chevron, and nothing was said. Every corner of either half would
have joined the tap's two pins, so the move kept its last resort, the two halves carried as
they are, and the pass that straightens that resort found no corner either. The armed way
refuses the same move. Two grids, one grid the other way, and any distance along the bus
were made with straight wires. On the example sheets it was met only at bus taps: the row of
taps of `test_inv` (both copies of that sheet), two taps of `greycnt` and one of
`test_bus_tap`.

**2. A net label at the far end of a feed.** A wire from a net label to a resistor's pin; the
resistor picked, `m`, the pointer taken 60 along the feed, a click (the same by a plain drag
and by both typed forms of the move). The feed was 60 longer, and the label, which was not
picked and stands on the end of the wire that did not move, was saved 60 along the wire, off
the wire's end. A second label inside the feed went 60 along it too. `u` put it back.

It was not meant. The rule that carries a label with its wire (R3 of
`doc/claude/specs/wire_label_ride.md`: move, turn or flip the WIRE and its label goes along)
gave the label the move's whole distance whenever its wire was part of the move at all, also
where the move holds that wire by ONE end only. The place it gave the label is on the
lengthened wire, so no later test took it back. Where the feed was shortened, or laid as a
corner, the given place was off the wire and the label was brought back: so the fault showed
where a feed grew. Where the same feed has a thick piece next to the resistor, the label's
own piece is not part of the move and the label stood still: the same picture gave two
answers.

## What it does now

**1. The chevron is refused.** A move by the way that adds no wire whose last resort leaves
TWO wires slanted that were not slanted before and that meet end to end (the two halves of
the run through the moved pin) is refused: the device is where it was, the wires are as they
were, the sheet is not marked changed and `u` finds nothing of it. The Command window says

    move refused: a wire would be left slanted in two pieces, no straight one keeps the nets
    as they are -- schematic left unchanged (...). Try another distance, or move it without
    its wires (Edit > Move objects: the wires stay where they are)

and the status line `Move refused: a wire would be left slanted`. Both things it names
work there: two grids across (or one the other way) is made with straight wires, and the
move without its wires puts the tap one grid across and leaves the bus alone. Every other
move of that way, and every move of the armed way, is as it was.

**2. The label stays.** A label on a wire that a move only stretches (the wire is held by one
end, and the label does not stand on that end) stays where it is as long as a straight wire
of its net still holds that place. So the label on the far end of a lengthened feed, and a
label inside it, stay. What goes on as before: a label ON the moved pin goes with the pin; a
wire picked and moved whole carries its label; a feed laid as a corner whose old line is
gone takes its label to the wire; a label that is itself picked and moved; a label on a wire
that the move lays slanted (below).

The family at a feed's far end: a pin symbol of the sheet and a no-connect mark stood still
before and do; a launcher has no pin and never moved.

**What follows from the label staying** (read on the example sheets, both ways of moving;
the figures are in the receipt):

- A device with a feed up and a feed down, a label on the far end of each, moved sideways:
  each feed is laid as a corner from the label, which is where it stood, to the pin. Before,
  the label went to the corner and the piece from the corner to the label's old place was
  left with nothing on its end.
- With wiring that is not kept orthogonal, the resistor moved across its feed: before, the
  label went the feed's whole length and up the new piece, onto the resistor's pin.
- Some moves that were refused are made. They were refused only because a label, carried
  along its lengthened wire, came to stand off its net or on a wire of another net that
  crosses there. Where such a move takes a pin off a net label that stood ON the pin with no
  wire between them, the pin leaves that net and the Command window says so (`move made, and
  1 pin left its net: ...`, issue 2360): that is what this way of moving does at such a pin
  on any sheet.
- A few second moves that were made are refused. The first move had carried a label along a
  feed; the second move was then made. With the label left where it stood the second move is
  refused, as it was before this change after a first move that left the label alone.

## Limits

- **With `fluid_enforce_invariants` 0 the chevron is still left.** That setting switches the
  refusal off, there is no copy of the sheet to go back to, and the last resort is kept as
  before. The sentence of the refusal names the setting.
- **ONE slanted wire is not refused.** A move whose last resort leaves one wire slanted is
  made as before. Most of those on the example sheets are the half of a run slanted at a T
  by the short straight piece at a moved pin, which has its own issue; the first form of this
  change refused them all, and a row of issue 2390's suite (a device on a T's end, moved
  along) showed that it must not.
- **Only the way that adds no wire is read.** The armed way refuses the taps' move before it
  comes to its last resort.
- **A straight route exists that no way lays**: the bus lifted by one grid between the two
  neighbouring taps, around the moved one.
- **With `autotrim_wires` 0** a run is one wire with no end at the pin: the way that adds no
  wire takes nothing there, and a move off the run's line is refused ("would take a pin off
  its net"), as before.
- **An oblique move by the way that adds no wire can bend the run** (each half becomes a
  corner), as before: that way holds the run by its halves. The armed way leaves the run.
- **A label on a wire that the move lays slanted is placed as before** (the last resort of a
  move; a stretched wire where wiring is not kept orthogonal): it is carried and brought back to the wire, and
  where it cannot stand on the slanted wire the move is refused, as before. A label is not
  left on the end of a slanted wire by this change: the suites of issues 2352, 2355, 2357
  and 2326 hold moves that are refused for exactly that, and a form of the change that let
  the label stay there made one of them pass with the slanted wires kept.

## Open

1. Should the way that adds no wire leave a run that passes through a moved pin and put one
   short wire, as the armed way does? Built and measured first, and withdrawn: it refuses
   moves that are made today (the device's other pin stands in the short wire's way, where
   today's two corners go round it) and changes the saved sheet of a large part of the moves.
   The patch and the records are with the receipt.
2. The chevron with `fluid_enforce_invariants` 0.
3. The last resort that leaves ONE wire slanted where no T is involved: refuse it too? Not
   decided here; with the T cured the count of what is left can be read.
4. Should a tap moved one grid onto its bus lift the bus around it instead of being refused?
5. With wiring that is not orthogonal (the stock settings) a move that lays a labelled feed
   slanted is refused where the label cannot stand on the slanted wire. Older, measured
   here, not changed.
6. A label on a wire held by one end, turned with the device: with the feed of the suite it
   stood still before and does; other shapes were not searched.
7. The moves that are made now and take a pin off a net label that stood on it (above):
   issue 2360 ruled that this way of moving makes them and says so. They were refused before
   by the accident of a carried label. Refuse them, or leave them said?
