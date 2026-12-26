# 2385 — Where a crosshair stands for the pointer, a wire answers no further than a pin does: on it and one snap step beside it

**STAMP:** `v1 claim=fixed tree=5c4b0a0c4 stamped=2026-12-26 fix=taken open=4`

The question left open by issue 2305 (its Open 5, "a wire's reach on a device"). Suite:
`tests/headless/test_a_wire_answers_within_one_grid_step_2385.tcl` (registered, both lists).

## What a designer did and saw

The Cadence-style settings (the crosshair is drawn and stands for the pointer, so every click
acts at a snap point; pin selection on). The start line on the bench `bandgap.sch`, the sheet
at the zoom the start leaves: 2.15 units a pixel, where the pick distance of the screen (12
pixels times the display's scaling) is 35.8 units of the sheet.

A click on the bar of the transistor `Q2` selected the wire on its base, which ends 20 units
to the left of the bar, and the dashed outline there was on that wire. The same on the bar of
`Q1`, and one snap step above and below each bar. Two snap steps below the wire that runs
from 330,-470 to 530,-470, on the empty sheet, a click selected that wire.

A pin answers no further than one snap step from itself since issue 2305. Where no pin
answers, the pick of an object decides, and a wire answered from the whole pick distance of
the screen (`find_closest_wire()`, `src/findnet.c`). That distance does not shrink when the
drawing does. A device answers by the distance to the nearest edge of its box, so inside a
device's box a wire's end on a pin was the nearer of the two at many places.

Walked on that sheet the way issue 2305's places were counted (every snap point over the
box of every device, widened by one step; at each the outline and a click): 954 of 7128
places took a wire, 383 of them inside the box of a device.

## What it does now

**Where a crosshair stands for the pointer, a wire answers from the smaller of the screen's
distance and one snap step of the sheet**: the bound a pin has (ten units, or the snap step
where that is larger), its edge counted as there. So a click on a wire and a click one snap
step beside it take the wire, and no click further away does (`view_wire_pick_dist()`,
`wire_pick_dist2()` in `src/findnet.c`; the one look `find_closest_wire()`).

- A click on the bar of `Q2`, and one step above and below it, selects `Q2`, and the dashed
  outline there is on `Q2`. The same on `Q1`.
- Two snap steps beside a wire on the empty sheet a click selects nothing and there is no
  outline; a press and a drag there is a selection rectangle.
- On the wire and one step beside it: the wire, as before.

On the same walk: 530 of the 7128 places change, each from a wire. 184 now take the device
(every one of them a device whose box holds the place), 346 take nothing. 424 places still
take a wire. At each of the 7128 places the outline before the click is on what the click
takes, as it was before the change.

**Without a crosshair that stands for the pointer a wire answers as before**, from the
screen's distance: the place asked is then the arrow's own, and one snap step seen from far
away is a few pixels. That is so with the crosshair switched off, and with a small crosshair
that is drawn while the arrow still selects. The full-size crosshair, which hides the arrow,
stands for the pointer, and the bound holds there.

The bound follows the snap step as the pin's does: under a snap of 20 a wire answers from 20
units, under a snap of 40 from 40, under a snap of 5 or 2.5 from ten. It does not wait for
pin selection.

**Every door that looks for the object at a place follows**, because the bound is in the one
look they all ask:

| door | two snap steps beside a wire, with the crosshair |
|---|---|
| the dashed outline | none |
| a plain click, Shift and a click | nothing is selected, nothing is added |
| a press and a drag | a selection rectangle (on a device's bar: a move of the device) |
| Alt and a click, the click of the deselect mode (the key `d`) | a selected wire stays selected |
| the key `m` or `c` with nothing selected, then a click | nothing is taken up |
| a click of the net highlight mode | nothing is highlighted |
| `xschem object_at`, `net_name_at`, `flylines at`, `select_same_net`, `select_grow_connected`, `select_at` with no distance | nothing |

One step beside the wire each of them takes the wire or its net. The picks written in Tcl
that take a net at the pointer (the Calculator's, `Select On Design`) ask `xschem object_at`
at the crosshair's place, so they follow as well.

**The session log.** The line of a click names its place and ends with the pick distance of
its view (issue 2250). Where a crosshair stood for the pointer and the wire's distance was
the smaller one, the line now carries that too:

    xschem select_at 310 -310 -pick 35.75716328 -wire 10

`xschem select_at <x> <y> -wire <d>` looks for a wire within `<d>` and for the other kinds as
`-pick` or the view has it, so the line given again selects what the session selected, in
any view, with a crosshair or without, with a display or without. A `<d>` that is no number
above 0 is refused before anything is let go: `xschem select_at: -wire needs a distance
above 0.` Where the two distances are the same (no crosshair; zoomed in) the line is as it
was.

**A session log written before this change** has `-pick` alone on its lines. The command
then looks for a wire within that distance, so such a line still selects what its own
session selected: the wire, also at a place where a click of today takes the device.

## Limits

- **Only a wire.** A line, a polygon, an arc and the border of a rectangle still answer from
  the screen's distance; a device and a text are found by their box. Open 1.
- **A press and a drag two or three snap steps beside a wire** moved the wire. It now begins
  a selection rectangle, or moves the device whose box the place is in. To move a wire by a
  drag, press on it or one step beside it.
- **Zoomed in until the screen's distance is less than one snap step** nothing changes: with
  the crosshair a snap point one step beside a wire takes nothing there, as before.
- **A line that names a place and carries no distance** is read with the rule of the window
  it is given in: `xschem select_at x y` typed or from a log older than issue 2250, the
  line of a double click (`xschem select_grow_connected x y`), `xschem select_same_net x y`.
  A log of a session without a crosshair, given again where a crosshair stands for the
  pointer, finds no wire for such a line at a place further than one snap step from it.
- **The point where wires meet, and a wire's end**: a press there begins a wire before it
  selects, as before (issue 2330). Not changed.
- **A wire that runs along a device's body one snap step from it** is still taken from the
  snap points of that body row. A device before a wire at one place is not built: Open 4.
- The walk's figures are of one sheet in one view. In the view of issue 2305's own count
  (the screen's distance 30.1 units) 485 of 7156 places change, 178 to the device and 307 to
  nothing; that count, made in a scratch build, was 489 of 7239 (178 and 311).
- The picks written in Tcl were read, not driven by hand. So were Ctrl or Shift and the right
  button (the object and the wires connected to it), the click that follows a menu's Move,
  Copy or turn with nothing selected, and the launcher's click: each asks the same look. A
  second window and a window one level down were not driven.

## Open

1. **The other kinds.** Built: the wire alone. One bound for everything a click at
   the crosshair picks by distance (lines, polygons, arcs, rectangle borders) is the other
   reading; it would change clicks beside graphics on symbols' sheets.
2. **Commands that are given a place and no distance** follow the window's setting (built:
   they ask the same look as the outline, so a pick written in Tcl agrees with the outline).
   The other option: such a command always looks with the screen's distance, whatever the
   crosshair; then `xschem object_at` and the outline can disagree.
3. **Exactly one snap step away still answers**, as for a pin (issue 2305, Open 3). The other
   option: only a click on the wire itself.
4. **A device under the place before a wire that is not under it.** Not built. It would
   reach the places one snap step from a wire's end inside a device's box, and would stop
   the pick of a wire that runs along a device's body from beside it.
