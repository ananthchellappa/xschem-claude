# 1831 — a label rides onto another net's wire and names it

**STAMP:** `v1 claim=fixed tree=02c533c7f stamped=2026-11-30 fix=taken open=0`
Found while fixing 1822 to 1824 (2026-11-30). Reproduced; the same in the build before it.

## The defect

Repro, the everyday one: `res` R1 at (0,0) with a wire `0 -30 0 -100` and `lab_pin` gnd at (0,-100); `res` R2 at
(40,-190) with a wire `40 -160 40 -60`. Drag R1 by (40,0). The label is at (40,-100), on R2's wire: R2 is on gnd,
R1 has no name. Nothing is said. The same without kissing, in live steps, and without fluid editing.

Repro from 1822 to 1824: `res` R1 at (-40,80), `capa` C2 at (-40,30) rot 3, `nfet_01v8` M3 at (110,-30), `lab_pin`
N at (-40,70); wires `-60 -80 -60 100`, `-40 50 -40 70`, `-60 110 -40 110`, `-60 100 -60 110`, `-70 30 -60 30`,
`-60 30 -10 30`, `130 -60 130 -50`, `-60 -50 130 -50`, `90 -60 90 -30`, `90 0 130 0`, `90 -30 90 0`. Select R1, M3 and
wire `90 -60 90 -30`, move by (-190,40): N ends on R1's other pin's net.

Repro that 1825 made silent: `res` R1 at (160,-10) rot 3; `lab_pin` gnd at (170,-10); wires `150 0 150 160`,
`130 -10 170 -10`, `190 -10 190 40`, `150 40 190 40`; select R1 and wire `150 0 150 40`, move by (40,-30).

## Cause

A rider finds its wire at the end of the move by the wire's id, and where that fails by any wire of the right
direction through the place where the label goes (`label_ride_owner_at()`, src/move.c). The second takes whatever
wire is there. In the everyday repro the label's wire is held by one end: the label's place moves with the drag,
the wire does not go there, and R2's wire does.

## The rule

A label rides only to copper of the net it was on. What was on which net when the drag started (the device pins
and the wires, by geometry) is kept with the rider set, and a wire is of the label's net if its connected copper
has one of the pins, or one of the wires: where the wire's id is, or with the id gone, where the wire was or where
the drag takes it (all of it, where another net's pin is on that copper; `ride_net_is()`). Where the user's own move
joins two nets the label rides as before.

Where no wire of its net is found and the label's old place is still on its net, it stays. If not, it goes to
the nearest place on a wire of its net, and where the net has no wire left, to the nearest device pin of it
(`label_ride_lost()`). Where neither is left it stays, and can then be on another net's copper; not seen in
random moves.

Fence: `tests/headless/test_label_ride_net_1831.tcl`.

## As before

Where a label goes along a wire held by one end. A label that is dragged itself goes back to its wire.

**Later (issue 2394, 2026-12-25).** A label on a wire held by one end no longer goes along it: it stays
where it stands as long as a straight wire of its net still holds that place (the feed lengthened by a
device moved along it carried its far label the move's distance, off the wire's end). Where the place
is left without such a wire the label is taken to the wire as above. Row `C10` of the fence reads the
place the label stood on; row `C10b` the push that takes the wire from under it.
