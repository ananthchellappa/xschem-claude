# 1819 — a move that lands a floating pin on the net its device's other pin is on is refused

**STAMP:** `v1 claim=fixed tree=355bec419 stamped=2026-11-30 fix=taken open=0`
Found while building the refused-move capture (issue 1817, 2026-11-30).

## The defect

A connected drag that puts a device's unconnected pin on the net another of its pins is already on is
refused: "move refused: would short/merge nets". Both plates of a capacitor on ground, or a MOS bulk on its
source's rail, are ordinary connections.

## Cause

`fluid_check_device_merge()` (src/move.c) compares net NAMES before and after. An unconnected pin has an
automatic `#net` name, so "floating" and "gnd" are two distinct names that become one, which it counts as two
nets merged. A pin alone on an automatic net has no net to merge.

## The rule (user approved the fix, 2026-11-30)

A pin was floating when the drag started if it was the only pin, net labels included, on a net with an
automatic name; a dangling wire on it does not matter. A floating pin that the user's own move puts on the
net of another pin of its device is not counted as a merge, nor are two floating pins that it puts on one
net.

The user's own move is told from the router's by a picture with no router in it: the sheet at the start,
with only what the drag carries whole moved (the pins of the selected devices, the wires held at both ends,
and the held end of a wire held at one end). Everything else stays where it was; a wire held at one end is
left out, because where it runs is the router's choice. Nets that touch in that picture were joined by the
user. A contact that only a leg laid by the router makes is not in it, so it is refused as before. A wire
that is dragged counts only where it really is after the move.

Code: `fluid_user_joins()` and `fluid_check_device_merge()` in `src/move.c`. Only the END verdict asks; the
check after a loop is removed does not. No route changes: a landing ends on the sheet the same move made
with `fluid_enforce_invariants 0`. Fence: `tests/headless/test_move_floating_pin_1819.tcl`.

## Still refused

- A pin that only a leg laid by the router reaches, whether its device is dragged or stays.
- Two pins that each have a net: a name, or another pin on it.
- A contact this cannot tell from the router's: with the free end of a wire that the same drag stretches;
  with a dragged wire that a pass bent away from where the drag puts it (the exit stub no longer does,
  issue 1823); with a dragged wire that is turned in place (each turns about a pivot of its own).

- A landing in a move that also joins what the user's own move did not join. Found when the fix was
  reviewed in the public tree: with the landing excused, nothing counted a net of OTHER devices that a
  leg laid by the router ran over in the same drag (a capacitor's open plate dropped on the ground rail,
  the leg for its other plate over a pin of two neighbours: their net became ground, in silence). No
  single device has a pin on each of the two nets, so the device-merge count cannot see it, and before
  the fix the landing's own count refused the whole move. `fluid_joins_are_users()` asks whether every
  net at the END holds pins of one START net or pins the user's move put together; if not, the landing
  is counted as before. A pin that had no net at START (its instance is left out of the netlist) joins
  nothing. Fence: `tests/headless/test_move_landing_guard.tcl`.

Since issue 1822 pins that are tied to each other and to nothing else float as a lone pin does.

## Checked

A case captured by the build before the fix (a capacitor whose floating plate lands on gnd), replayed by the
fixed build, says `REPLAY: different: the verdict (refused when recorded, not refused now), the reasons, the
sheet after the move`. Random moves on random sheets, made by both builds: every difference is a landing
that was refused and is now accepted, and the merges counted are those an independent copy of the rule
counts.
