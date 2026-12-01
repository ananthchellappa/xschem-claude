# 1824 — a pin landed on an unnamed rail is routed around and stays unconnected

**STAMP:** `v1 claim=fixed tree=02c533c7f stamped=2026-11-30 fix=taken open=0`
Found while fixing 1819 (2026-11-30). The same before and after 1819's fix.

A floating pin dropped on a rail that its device's other pin is on connects when the rail has a label. When
the rail has no name, a jog was put in the rail around the pin, and the pin stayed unconnected. Nothing was
said.

Repro: `capa` C1 at (0,0); `res` at (-100,130); wires `-100 100 200 100`, `-100 -30 0 -30`,
`-100 -30 -100 100`. Move C1 by (0,70): the rail left y=100 for y=90 from x=-10 to x=200, and C1's lower
plate was on no net. With `lab_pin` gnd at (200,100) the same move connects both plates and leaves the rail.

## Cause

The passes at the end of a move that take a short away (`fluid_ripup_foreign_pin_short()`, its jog, and
`fluid_prune_shorting_anchor_tails()`) aim at the pin partition of the start and keep a change that restores
it. A pin that the user has landed is a difference from the start like any short. Copper with a name is
never theirs to reshape, so a rail with a label was safe. A rail that is dragged has its label on it only
after these passes, so a labelled one that was dragged onto two floating pins of a device fared the same.

## The rule

A pin is bare when it was floating (issues 1819, 1822) and no wire on it leads anywhere: none has an end that
the drag does not hold and that nothing is on. When the pins are on one net exactly where the start, or the
user's own move (the picture of 1819) with one of the two bare, put them on one, there is nothing to take
apart: a pass that would restore the start then does not. From there on the net counts as named in the passes
that follow, the exit stub leaves the rail, and the attempt is taken as it is. Labels that are about to ride
are not asked. When something else changed too, a leg of the router over a pin or two real nets, all is as
before: those are jogged or refused.

A pin with a wire that leads somewhere is kept off the rail as before: a net is drawn on it, which
`test_fluid_backbone_short_vertical_0098` and `test_fluid_compact_named_crossbar_0138` (a gesture of the
user's) hold apart. Where the passes fail to, 1819's rule accepts the contact.

Landings that these passes did not undo are as they were.

Code: `fluid_pin_was_bare()`, `fluid_at_landing()`, `fluid_mark_landings()`, `fluid_landing_stays()` in
`src/move.c`. Fence: bands R and D of `tests/headless/test_move_landing_1822_1824.tcl`.

## Not changed

- A rail whose end or corner the router carries along with the device (a corner that slides, the end of the
  rail that the pin was on): the rail is not where it was, with a name or without one.
- A pin landed on the end of a rail with a name, the far end of which is a free corner: the exit stub moves
  the rail one grid and fills the gap. The pin is connected.
