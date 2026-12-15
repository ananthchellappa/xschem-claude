# 2330 — Where a press would begin a wire from a wire's end, the dashed outline is on that end

**STAMP:** `v1 claim=fixed tree=ee873322f stamped=2026-12-15 fix=taken open=3`

Item C, part 2, of the fourth batch of the twelfth round of the batch
`doc/claude/left_1915_batch/`. Found by the second reading of part 1 (issue 2305). **Who chose
this:** the driver, on 15 December 2026, under the user's standing delegation; it is open for
the user on the decisions page (the card `a-click-on-a-wire-corner-leaves-a-wire-in-hand`).
The rule it serves is the user's, of 10 December 2026: the dashed hover outline shows what the
click takes. The receipt is `doc/claude/left_1915_batch/receipts/R15-C-fix.md`, part 2; it
names the probes and the logs of every figure below.

## What a user did and saw

The Cadence-style settings (the crosshair stands for the pointer, pin selection and fluid
editing on), the pointer on the point where two wires meet at a corner, or three at a T, or
four at a cross, with no pin on that point. The dashed outline was on one of the wires. A
plain click there selected nothing and left a NEW wire in hand, begun at that point, the wire
tool armed; a press and a drag drew that wire. So the outline was on a thing the click does
not take.

Why: a press on a wire's end where the end is not free begins a wire before anything is
selected. It is the stock gesture, older than this project: a wire is drawn click by click
from a wire's end with no key. The outline knew only of the pin's precedence.

Measured on the code before, at every wire end and every wire's middle of three sheets of the
sky130 workarea and of a fixture (492 places), in the view the start leaves: outline and
click differed at 85 places (bandgap 22, passgate 8, charge_pump 50, the fixture 5), every
one a point where two or more wires end and no pin answers. With fluid editing off also at
every FREE end (117 places); with pin selection off also at every wire's end on a pin (246).

## What it does now

Where a plain press would begin a wire from a wire's end, the dashed outline is a small box on
that END's point, the box a pin's outline is, and not on the wire. It says: a press here
begins a wire from this point. Everything a press, a click or a drag does is what it was.

The same walk after the change, in the Cadence-style settings: outline and click differ at
no place, in any of the settings below; what the click selects and what the drag begins is
the same at every place, and the session log of each walk is the same line for line. (With
the Cadence-style settings off and `persistent_command` off a click on a corner takes
nothing, before and now: Limits.)

| the place (no key held) | outline before | outline now | a plain click | a press and a drag |
|---|---|---|---|---|
| a corner of two wires, a T of three, a cross of four, no pin answering there; a bus corner; the same under a device's body | a wire | the END | selects nothing, a wire is in hand | draws a wire from the point |
| the same point with a pin within its reach (one snap step) | the pin | the pin | selects the pin | draws a wire from the pin |
| a FREE end (fluid editing on) | the wire | the wire | selects the wire | moves the end |
| a FREE end, fluid editing off | the wire | the END | a wire is in hand | draws a wire |
| a wire's end ON a device's pin or a net label's pin | the pin | the pin | selects the pin | draws a wire from the pin |
| the same, pin selection off | the wire | the END | a wire is in hand | draws a wire |
| a wire's middle, a crossing of two wires with no end there | the wire | the wire | selects the wire | moves the wire |
| any end, the wire already selected | the wire | the wire | keeps the wire | moves the wire |
| any end, another thing selected | as with nothing selected | as with nothing selected | as with nothing selected (the other thing is let go) | as with nothing selected |
| any end in a read-only window | the wire, or the pin | the same | selects it | a selection rectangle |
| a corner, the Cadence-style settings OFF (the intuitive interface, `persistent_command` off) | a wire | the END | the press begins a wire and the release at the same place gives it up: nothing selected, nothing in hand | draws a wire from the point |

Without a crosshair the arrow chooses the object and its snap point the end: with the arrow
on a corner the box is on the end. Zoomed in, the arrow on a wire beside its free end and
further from it than the grab's handle is wide (the snap point still on the end): the press
begins a wire there, as before, and the box is on the end; inside the handle the outline is
on the wire and the press grabs the end.

`xschem hover` names the end: `type wire_end index <wire> layer <1 or 2: which end> id <the
wire's id> name {}`.

How it is held: the outline asks the function the press itself calls for its two wire arms
(`press_wire_end()`, `src/callback.c`), not a copy of the press's test.

## Limits

- The box says "a press here begins a wire". It does not select anything: to select a wire
  at a corner, click the wire's middle or drag a rectangle over it.
- The outline is of a PLAIN press. With Shift or Ctrl held a free end is not grabbed and the
  press begins a wire there; the outline stays on the wire (the outline does not read the
  keys, as at a pin: issue 2223, Limits). At a corner the press begins a wire with or without
  the key, and the box is on the end.
- While the persistent wire or line tool rests armed (after a wire ended by a double click,
  in the Cadence-style settings) a press begins a wire at ANY place, and the outline is on the
  object under the pointer, as before (issue 2223, Limits). The Escape key of the
  Cadence-style settings leaves the tool at once, and the box is back.
- With the Cadence-style settings off and `persistent_command` off (the stock settings) a
  plain CLICK on a wire's end that carries the box takes nothing and leaves nothing (the
  release at the same place gives up the wire the press began, as before): there the box
  says what a press and a drag does, a wire begun from that end, before this change and now.
  Pin selection is off in the stock settings too, so the box stands there on every corner and
  T and on every wire's end on a device's pin; the wire's outline stood on the same places
  before, so outline and click differ at as many places as they did (the second reader's
  walk of 15 December 2026 over two sheets of `xschem_library/examples`). In the
  Cadence-style settings a click there leaves the wire in hand.
- After a focus change of the window, a full redraw shows no outline of any kind until the
  pointer moves or a key is pressed, as before (measured with focus events that carry no
  pointer place; older than this change and not built here).
- With pin selection off a press on a device's pin that has NO wire on it also begins a wire
  (from the pin), and the outline there is on the device, as before: not built here (Open 3).
- The box is as wide as a pin's outline (it keeps its size on the screen), while the press
  begins the wire only with the snap point ON the end. An end that lies off the snap grid has
  no snap point on it: no box, and no wire begun there. Under a snap of 20 units the ends on
  that grid carry the box.
- With the pointer at rest the box stays on the screen after a press, a click, the wire
  tool's key or a focus change, until the pointer first moves (as a pin's box does, and as
  the wire's outline did before this change; the box is smaller and darker than that
  outline, so it shows more). A zoom, a pan, a redraw, the pointer leaving the window and
  Escape after the tool's key take it away at once. With the wire in hand no outline is
  drawn anew.
- `xschem hover` asked at once after a change that no redraw has followed (a typed `xschem
  undo`, a delete from a script) can name the end of a wire that is gone, as it named the
  wire before this change: the outline is read again at the next redraw or pointer motion,
  and the undo key, a new tab, a descend and a load all redraw. `object_descriptor()`
  (`src/scheduler.c`) reads the wire's id at the index it is handed, for a wire and for its
  end alike; the drawing itself (`draw_hover_shape()`) checks the index. Older than this
  change and not built here.
- With no display nothing is outlined.

## Open (the user's to decide)

1. **The other cure of the same fault**: a plain click on a point where wires meet selects
   the wire the outline was on, and only a press and a drag begins a wire. It ends the stock
   gesture "a wire drawn click by click from a wire's end with no key". Not built.
2. **The mark**: the pin's dashed box, reused, at the end's point (no new colour, no new
   setting). The other way: a mark of its own (a cross, a dot), so that "a pin" and "a
   wire's end" look different.
3. **Pin selection off, a device's pin with no wire on it**: the press begins a wire from the
   pin and the outline is on the device. The same cure would put the pin's box there. Not
   built: the item is the wire's end. How many places that is, by the second reader's walk
   of 15 December 2026 (every wire end, wire's middle and pin of a sheet, four snap points
   about each end; a real press and release at each; the same counts on the code before this
   change and now; no row re-checks them): in the Cadence-style settings with pin selection
   switched off, on four sheets of the sky130 workarea, bandgap 61 of 480 places,
   charge_pump 10 of 811, passgate 2 of 118, tb_bandgap 7 of 110; in the stock settings,
   where pin selection is off, on two sheets of `xschem_library/examples`,
   `mos_power_ampli.sch` 20 of 699 and `cmos_example.sch` 12 of 307.
