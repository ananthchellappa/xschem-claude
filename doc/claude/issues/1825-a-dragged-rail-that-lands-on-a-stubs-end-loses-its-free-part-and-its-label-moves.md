# 1825 — a dragged rail that lands on a stub's end loses its free part, and its label moves

**STAMP:** `v1 claim=fixed tree=02c533c7f stamped=2026-11-30 fix=taken open=0`
Found while fixing 1819 (2026-11-30). The same before and after 1819's fix.

## The defect

Repro: `res` R1 at (20,30) and R2 at (120,60); `lab_pin` gnd at (60,-100); wires `60 -100 60 100`,
`60 30 120 30`, `20 0 40 0`. Drag both halves of the rail by (-20,0), so it crosses the end of R1's stub at
(40,0). Wanted: the rail at x=40 from -100 to 100, the label on its upper end. After the move the rail was
only `40 0 40 30`, and the label was at (40,0).

A contact is not needed. A rail with a wire on its middle, dragged on a diagonal over nothing, lost the part
below that wire.

## Cause

`fluid_collapse_axis_overshoot_stub()` (src/move.c, issue 0092) looks for a tail that the drag left past a
junction: a piece of wire that is new, with an end where nothing was before. It asks what was at the place
where the end is now. A wire that is dragged whole takes its free end along, so the end is at a new place and
yet it was there before: the user drew it. The pass cut it off, or moved the wire at the junction out to it.
The label was put on what was left.

Three more passes took a dragged wire for what the drag had left over:

- `fluid_prune_novel_orphan_stub()`, which clears up after a short is undone: the same question, and a wire
  with nothing else on its net went altogether.
- `fluid_mark_user_protected()`, which keeps other passes off the user's net, knew the user's wires by id
  only. A trim that merges the dragged wire with another may keep the other one's id. A wire dragged onto the
  end of another, closing a ring with one device on it, took the whole ring with it.
- `remove_move_orphan_wires()`: a device and a loose wire on its pin, both selected and put down where they
  were, lost the wire. And a device dragged with the pillar from its pin to a bar, so that the pin was on the
  bar, lost the bar: its halves had a free end each and the moved pin on the other, which is how the pass
  knows a wire that the drag left over. They were not on that pin when the drag started
  (`fluid_landed_on()`, with 1831).

## The rule

A clean-up pass may remove copper that the drag made, and never a part of a wire that the user dragged whole.

- A free end that the drag carried (no other wire met it when the drag started) is the user's
  (`fluid_users_part()`). What is past it on the same piece can go. The wires that meet the dragged one stay.
- A wire dragged whole is not cut off whole, whatever its ends were.
- A wire is the user's if it was selected, or if it lies where a wire that was dragged whole now is
  (`fluid_wire_is_users()`).

Fence: `tests/headless/test_move_rail_tail_1825.tcl`.

## As before

- An end that met another wire when the drag started, and is past the place where they meet now, is cut
  there, or the other wire is moved out to it (0092).
- What the pass that undoes a short leaves over goes, and so does a loose wire on the pin of a dragged device
  that is not selected itself. **No longer, since issue 2326 (2026-12-15):** a loose wire that was drawn before
  the move has a free end that was free before it, and stays; rows K4 and K10 of the fence are turned.
- The junction placement (1740, 1741) shortens, lengthens or holds a dragged wire at an end that meets
  another one, and leaves nothing of a pillar whose device is dragged until its pin is on the bar: the pin is
  then on the copper the pillar led to; the pass that undoes a short still slides or bends a dragged wire; a move that shorts two
  nets is refused.
