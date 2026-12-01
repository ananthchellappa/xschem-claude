# 1823 — a move whose selected wire the router bends aside is refused

**STAMP:** `v1 claim=fixed tree=02c533c7f stamped=2026-11-30 fix=taken open=0`
Found while fixing 1819 (2026-11-30). Reproduced; row K7 of
`tests/headless/test_move_floating_pin_1819.tcl` is the fixture.

The user drags a device and a wire onto a net. The router bent the wire aside and joined the net elsewhere,
so the contact was one it made, and the landing of a floating pin on that net was refused as a short.

## Cause

`insert_exit_stubs()`. The wire is the only one on its pin and leaves it across the pin's direction, so the
pass slid the piece of it at the pin one grid out and pulled the corner at its far end along: in K7 the end
of the riser the wire had landed on, and the rest of the wire, which became a diagonal. It asked whether the
far end is on a pin that stays, and not whether the user had just put the wire there.

## The rule

A wire that the drag carries whole (held at both ends; its collinear pieces are one wire) and that the user's
own move puts on a net it was not on is not slid by the exit stub. The move is told from the router's by the
picture of 1819. A wire that touches nothing, or only its own net, gets its exit stub as before.

K7 is accepted now: the wire lies where it was dragged, joined where it was dragged. The same holds for a
drag that was accepted, with the wire bent: it stays straight. With `autotrim_wires 0` such a slide took the
wire off a pin it had been put on, and nothing was said; it does not now.

Code: `fluid_leg_was_landed()` in `src/move.c`. Fence: band S of
`tests/headless/test_move_landing_1822_1824.tcl`, and row K7.
