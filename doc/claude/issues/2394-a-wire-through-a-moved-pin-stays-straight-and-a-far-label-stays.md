# 2394 — A wire through a moved pin is not left as a chevron, and a label at a feed's far end stays

**STAMP:** `v1 claim=fixed tree=396cca1f1 stamped=2026-12-25 fix=taken open=8`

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
refuses the same move. Two grids, one grid the other way, and a move along the bus were
made with straight wires. On the example sheets it was met only at bus taps (`test_inv`, both
copies of that sheet; `greycnt`; `test_bus_tap`).

**The same fault with a turn or a flip (not cured here: see the Limits).** Two resistors, each with a pin ON one straight
wire, both picked and flipped in place (what a flip during a move by `m` or a drag logs:
`xschem move_objects 0 0 0 1 -anchor <x> <y> kissing stretch`; the same by the way that adds
no wire). The flip mirrors the second device to the other side of the first, so the pins
change places along the wire: no corner keeps the nets, the last resort was kept, and one
slanted wire (the armed way) or two that do not meet (the way that adds no wire) were saved,
with nothing said. The same with two bus taps flipped together, with a thick wire, with
three devices, where the turn or the mirror is made in hand and the devices are put down
some grids away, and with devices that stand at the end of a wire, at a corner or at the
foot of a T's stem. ONE device turned or mirrored does it too where no corner keeps the nets
(a transistor with its drain on a run, mirrored; a resistor turned half round across its
run).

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
    as they are -- schematic left unchanged (...). Try another distance (two grids, or one
    grid the other way), or a move along the wire

and the status line `Move refused: a wire would be left slanted`. Each thing it names was
followed on the eight taps of the example sheets, on the state the refusal leaves (the tap
still picked, the same way of moving): two grids across, one grid the other way and one
grid along the bus, either way, are made with straight wires and every pin on its net. The
place itself is refused from every side: reached by two moves (two grids across and one
back; one grid along the bus and then one across) the last move is refused too, and so is
the same step by the armed way. The sentence does not name the move without its wires: on
those taps it takes the tap off its bus and off its own wire (four or five pins on another
net) and says nothing, as that move does anywhere (rows `C2394-B2`, `B3`, `B4`, `B5`,
`B6`, `B9`). Every other move of that way, and every move of the armed way, is as it was.

**A move that TURNS or FLIPS what was picked is never refused for a slanted wire**, one
device or several, in place or in hand during a move, by either way that takes the wires
along. It is made as before, with the wires the last resort leaves and every pin on the net
it had; nothing is said for it in the Command window, on the status line or on the standard
error, and `fluid_last_move_net_change` reads 0. No sentence could name a way that lays
every such turn straight (each device by itself does for a flip and a quarter turn, not for
a half turn or a mirror top to bottom, and it is not the same result), and a turn in hand is
an everyday move. The suite reads the wires from the same step with the refusal switched
off (rows `C2394-O-*`: one device, two and three, on one run, at wire ends, at a corner, at
a T's stem, bus taps; flipped, turned a quarter, turned half round, mirrored top to bottom;
in place and put down two grids away; `C2394-N3`, `N4` where no window is). The older
refusals of a turned move (a pin off its net, a join) are as they were (row `C2394-O6-K`).

**Where no window is** (a session with no display, a script) the refusal of the chevron is
one line on the standard error, as the older refusals write theirs
(`fluid_editing INVARIANT (P4): two wires that meet are left slanted that the move found
straight, ...`), and `fluid_last_move_net_change` reads 3 after the move (0 nothing, 1 a pin
off its net, 2 a join; 3: no net changed, two wires that meet are left slanted). The 3 is
written with the refusal off too, where the wires are kept slanted (rows `C2394-N1`, `N2`,
`B1v`). Where the Command window is, the status line holds the short form, `Move refused: a
wire would be left slanted; see the Command window` (row `C2394-B2s`, with the session log
on).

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
  before (the same wires as before this issue, no pin on another net). The sentence of the
  refusal names the setting.
- **ONE slanted wire of a move with no turn and no flip is not refused.** It is made as
  before. Most of those on the example sheets are the half of a run slanted at a T by the
  short straight piece at a moved pin, which has its own issue; a row of issue 2390's suite
  (`F2390-M7`, a device on a T's end, moved along) holds such a move as made.
- **For a move with no turn, only the way that adds no wire is read.** The armed way refuses
  the taps' move before it comes to its last resort.
- **A turn or a flip still leaves slanted wires where no straight route keeps the nets.**
  Devices on one wire turned or flipped together (also at wire ends, at a corner, at a T's
  stem, bus taps), and ONE device turned or mirrored (a transistor with its drain on a run,
  mirrored; a device turned half round across its run): made as before, with one or two
  slanted wires, the nets kept, nothing said. A straight route after a turn is not built
  here; open point 8.
- **Three second moves by `m` that were made are refused** (the two-move probe on the
  example sheets, the user's settings; the probe's names are `35:3:R6:1:R4`,
  `145:7:R6:16:R4` and `177:7:R6:16:R4`): on `gschem_import/gTAG` the block `S3` moved 60
  right and then `S1` moved 40 right; on `pcb/pcb_voltage_protection_embed` and on
  `pcb/pcb_voltage_protection` the transistor `Q6` moved 60 right and then the resistor `R2`
  moved 40 right. The second move alone, on the sheet as loaded, is refused before and after
  this issue (`would take a pin off its net`: a net label stands inside a wire whose moved
  end passes it). Before, it was made as a second move only because the first move had
  carried that label 60 along its wire, out of the way. With the refusal off the same second
  move on the sheet as loaded leaves that label off its net before and after this issue
  alike. The refusal leaves the sheet as it was and says its sentence; that sentence's "If
  you moved it just before: Undo that move" is said where ANOTHER device was moved just
  before.
- **A second move across the place of a far label that stayed can be refused where it was
  made with a slanted wire.** A device, a feed from a label that ends on one of its pins, a
  second label on that pin: the device 40 to the right and then 40 up by `m`. The far label
  now stays where it stood, the second move is refused and the sheet is as it was; before, the
  far label had been carried along and the second move was made with one slanted wire.
- **Where a label nobody picked goes with the pin, the short wire that `m` makes for it is
  left behind with a free end.** `m` adds a short wire at every moved pin that touches
  something that stays, a label on the pin too. A label on the held end of a wire goes with
  the pin (above), and nothing joins that short wire's far end then. Seen where the device is
  moved back along a feed that ends on the labelled pin (the feed's last piece stays as a tail
  beyond the pin), and on a transistor with a label on its gate pin and a gate feed, moved 40
  up or down, or 40 right and then 40 up or down. The first two shapes are the same before
  this issue; the last (after a move to the right) is new with this issue. Nets are kept in
  all of them.
- **The sentence of issue 2360 names a plain drag where the plain drag is refused.** By the
  way that adds no wire, the transistor `M1` of `ngspice/comp_65nm`, `inst_sch_select/comp3`
  and `ngspice/opamp_65nm` moved 40 up (alone, with its neighbour, or as a second move) is
  made now and says `move made, and 1 pin left its net: ... Undo, then try a plain drag: it
  lays the wire that keeps the pin on its net`. At that distance the plain drag is refused,
  before and after this issue. The sentence is issue 2360's and is not changed here; the
  steps are in the receipt.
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
  left on the end of a slanted wire: the suites of issues 2352, 2355, 2357 and 2326 hold
  moves that are refused for exactly that, and with the label left there one of them is
  made with the slanted wires kept.

## Open

1. Should the way that adds no wire leave a run that passes through a moved pin and put one
   short wire, as the armed way does? Measured: it refuses moves that are made today (the
   device's other pin stands in the short wire's way, where today's two corners go round it)
   and changes the saved sheet of a large part of the moves. The patch and the records are
   with the receipt.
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
8. A turn or a flip that cannot be laid straight is made with a slanted wire. Should the
   pins that change places along a wire be joined by straight copper instead (the wire
   lifted around them), as point 4 asks for the tap?
