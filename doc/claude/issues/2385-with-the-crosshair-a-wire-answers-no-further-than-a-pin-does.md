# 2385 — Where a crosshair stands for the pointer, a wire answers no further than a pin does: on it and one snap step beside it; zoomed far out, from a third of the screen's pick distance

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
step beside it take the wire, and no click further away does, in every view where one snap
step is at least a third of the screen's pick distance (`view_wire_pick_dist()`,
`wire_pick_dist2()` in `src/findnet.c`; the one look `find_closest_wire()`).

**And never from less than one third of the screen's pick distance** (4 pixels where Tk's
scaling is 1; it grows with the screen's scaling as the pick distance does). Zoomed far out,
one snap step is a pixel or two of the screen, and a wire that answered from one step only
could not be hit by a hand: the pointer had 3 pixels either side of the wire at 2.5 pixels a
step, one pixel at 1.25, and at half a pixel a step only the wire's own pixel row. So where
that third is more than one snap step, the wire answers from the third. The one statement is
in `view_wire_pick_dist()`; the look and the session log's line both read it.

The band of the screen a wire answers from, measured with a real pointer on a display whose
Tk scaling is 1.39 (the screen's pick distance is 16.7 pixels there, a third of it 5.6), at
six zooms, pixels either side of a wire that lies on the grid:

| pixels a snap step | before this issue | with one snap step alone | now |
|---|---|---|---|
| 5 | 15 and more (the pick distance, 16.7) | 7 | 7 |
| 3.3 | the same | 4 | 4 |
| 2.5 | the same | 3 | 6 |
| 1.95 | the same | 2 | 4 |
| 1.25 | 12 to 15 | 1 | 5 |
| 0.5 | 5 to 6 (another wire is nearer beyond) | the wire's own pixel row | 5 |

The band is the snap rows within the bound and half a step either side of them, so it
changes from zoom to zoom. Swept at sixteen zooms from 5 down to 0.5 pixels a snap step,
every pixel across the wire: where Tk's scaling is 1.0 (a third of the pick distance is 4
pixels) it is 2 pixels either side at exactly 2.0 pixels a snap step (a tie: the third is a
hair under two snap steps there), 3 pixels at five of the sixteen zooms and 4 or more at
the rest; on a screen of 96 dots per inch (Tk scaling 1.333) and on the display of the
table it is 4 pixels or more at all sixteen. The outline is on what the click takes at
every pixel tried.

- A click on the bar of `Q2`, and one step above and below it, selects `Q2`, and the dashed
  outline there is on `Q2`. The same on `Q1`.
- Two snap steps beside a wire on the empty sheet (in the view the bench opens in) a click
  selects nothing and there is no outline; a press and a drag there is a selection rectangle.
- On the wire and one step beside it: the wire, as before.

On the same walk: 518 of the 7128 places change, each from a wire. 184 now take the device
(every one of them a device whose box holds the place), 334 take nothing. 436 places still
take a wire. At each of the 7128 places the outline before the click is on what the click
takes, as it was before the change. (In that view a third of the screen's distance is 11.9
units: 12 places between one step and that third from a slanted wire take the wire.)

Over every snap point of the view that sheet opens in (35224 places): 1826 change, 182 to
the device and 1644 to nothing. None of the places that now take nothing is within one snap
step of any wire; 17 take a wire from between one step and the third.

**Without a crosshair that stands for the pointer a wire answers as before**, from the
screen's distance: the place asked is then the arrow's own, and one snap step seen from far
away is a few pixels. That is so with the crosshair switched off, and with a small crosshair
that is drawn while the arrow still selects. The full-size crosshair, which hides the arrow,
stands for the pointer, and the bound holds there.

The bound follows the snap step as the pin's does: under a snap of 20 a wire answers from 20
units, under a snap of 40 from 40, under a snap of 5 or 2.5 from ten, each in a view where
the screen's distance is at least that much and a third of it is no more. Elsewhere the two
other figures decide, as said above: in a view of 5 pixels for ten units (the screen's
distance 33 units) a click 40 away under a snap of 40 takes nothing. The bound does not wait
for pin selection.

**Every door that looks for the object at a place follows**, because the bound is in the one
look they all ask:

| door | two snap steps beside a wire, with the crosshair, in the view a bench opens in |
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
any view, with a crosshair or without, with a display or without. In a view zoomed far out
the word is the third of the screen's distance that was used (` -pick 67 -wire 22.33333333`).
The command writes its own line into the log of the session it is given in with both words
as it had them. A `<d>` that is no number
above 0 is refused before anything is let go: `xschem select_at: -wire needs a distance
above 0.` Where the two distances are the same (no crosshair; zoomed in) the line is as it
was.

**A session log written before this change** has `-pick` alone on its lines. The command
then looks for a wire within that distance, so such a line still selects what its own
session selected: the wire, also at a place where a click of today takes the device.

## Limits

- **Only a wire.** A line, a polygon, an arc and the border of a rectangle still answer from
  the screen's distance; a device and a text are found by their box. Open 1.
- **A press and a drag beside a wire, further away than the wire answers from** (two or three
  snap steps in the view a bench opens in) moved the wire. It now begins a selection
  rectangle, or moves the device whose box the place is in, or takes a graphic that is
  within the screen's distance (next point). To move a wire by a drag, press on it or one
  step beside it.
- **A graphic further away answers where the wire no longer does.** A line, a polygon, an arc
  and the border of a rectangle keep the screen's distance. Two or three steps beside a
  wire, such a graphic up to the screen's distance away is now what the outline shows and
  the click takes. On `xschem_library/examples/mos_power_ampli.sch` in the view it opens in
  98 of 33221 snap points change from the wire to a polygon of that sheet (778 more change to
  nothing, 68 to a device). A press and a drag there takes the graphic (read from the press's code, not driven).
- **Zoomed far out, a wire's end beside a device's body is within the wire's distance
  again.** The bar of a transistor is 20 units from the end of the wire on its base. Where a
  third of the screen's distance is 20 units or more (a snap step of 2 pixels or less at
  Tk's scaling 1; 2.8 pixels or less on the display of the table above) the wire answers
  there and is the nearer one, and a click on the bar takes the wire, as before this issue.
  Measured with a real pointer: on the display of the table, at 2.5 pixels a step a click on
  the bar takes the wire and one step up or down the bar takes the transistor; at 1.95 and
  1.25 pixels a step the wire at all three; at 3.3 and 5 pixels a step the transistor at all
  three. In the view a bench opens in the bar takes the transistor. Not cured here: a
  device under the place before a wire that is not under it is Open 4.
- **The band a hand has beside a wire is not one figure.** It follows the zoom and the
  screen's scaling (the sentence under the band table): 4 pixels or more on a screen of 96
  dots per inch at every zoom swept; where Tk's scaling is 1.0, 3 pixels at some zooms and
  2 at exactly 2.0 pixels a snap step.
- **A pin keeps its own band**: one snap step, whatever the zoom (issue 2305). Zoomed far out
  a pin answers from 3 pixels either side at 2.5 pixels a step and from one pixel at
  1.25 (a real pointer; the same before and after this issue). Not changed here.
- **A session log of a build with this change, given to a build without it.** `xschem
  select_at` of an older build passes over the word ` -wire <d>` with no message and looks
  for a wire within the `-pick` distance. At a place where this build took the device (a
  transistor's bar) the older build then selects the wire. A log recorded with this change
  replays as recorded only in a build that has it.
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
- The walk's figures are of one sheet in one view on one display. In the view of issue 2305's own count
  (the screen's distance 30.1 units, a third of it 10.03) 485 of 7156 places change, 178 to
  the device and 307 to nothing; that count, made in a scratch build, was 489 of 7239 (178
  and 311).
- The picks written in Tcl were read, not driven by hand. So were Ctrl or Shift and the right
  button (the object and the wires connected to it), the click that follows a menu's Move,
  Copy or turn with nothing selected, and the launcher's click: each asks the same look. A
  second window and a window one level down were not driven.

## Open

1. **The other kinds.** Built: the wire alone. One bound for everything a click at
   the crosshair picks by distance (lines, polygons, arcs, rectangle borders) is the other
   reading; it would change clicks beside graphics on symbols' sheets. Until then a graphic
   further away answers where the wire no longer does (Limits).
2. **Commands that are given a place and no distance** follow the window's setting (built:
   they ask the same look as the outline, so a pick written in Tcl agrees with the outline).
   The other option: such a command always looks with the screen's distance, whatever the
   crosshair; then `xschem object_at` and the outline can disagree.
3. **Exactly one snap step away still answers**, as for a pin (issue 2305, Open 3). The other
   option: only a click on the wire itself.
4. **A device under the place before a wire that is not under it.** Not built. It would
   reach the places one snap step from a wire's end inside a device's box, and would stop
   the pick of a wire that runs along a device's body from beside it.
