# 2305 — A pin answers no further than one grid step from itself (ten units, or the snap step where that is larger)

**STAMP:** `v1 claim=fixed tree=ee873322f stamped=2026-12-15 fix=taken open=5`

Item C of the fourth batch of the twelfth round of the batch `doc/claude/left_1915_batch/`. One
card of the round's decisions page (`look-a-pin-answers-far-from-itself-on-a-small-device`): the
user answered OK on the page's card on 14 December 2026, and the card's chosen option is the
small way written below. It was thing 2 of a look into five things about a press. The receipt
is `doc/claude/left_1915_batch/receipts/R15-C-fix.md`; it names the probes and the logs of
every figure below.

## What a user did and saw

Pin selection on (Options > `Enable pin selection (click a pin to select it)`; the
Cadence-style settings switch it on). The start line on the bench `bandgap.sch`, the sheet at
the zoom the start leaves (1.82 units a pixel on a 1920x1080 screen, display scaling 1.39). A
click on the middle of the pass gate `x5` selected its pin `GP`, and the dashed outline there
was on that pin. Of 441 places laid over the device's box, 211 took a pin. Properties > `Edit`
after that click opened `Pin properties (read-only)`, and the Delete key deleted nothing. One
zoom step in, the middle took the device (measured on the code before, in the user's form).

A plain press looks for a pin before it takes the object under it, and the hover outline shows
what that press takes (issue 2223). Both ask one function, `pins_in_pick_radius()`
(`src/findnet.c`). A pin answered within a distance of the SCREEN, 12 pixels times the display's
scaling (16.7 pixels there). That distance does not shrink when the drawing does: at 1.82 units
a pixel it is 30 units of the sheet, and the pass gate's `GP` and `GN` are 30 units from its
middle.

## What it does now

A pin's reach is never more than one grid step of the sheet: the smaller of the screen's
distance and one snap step, where a snap step counts as ten units at least (`PIN_REACH_MAX`,
the step of the default snap, and the `cadsnap` of the window asked; one statement in
`pins_in_pick_radius()`). So under the default snap of ten units, and under any finer snap, a
pin answers from ten units at most; under a snap of 20 from 20 units at most. A place inside
the pin's own drawn square still takes the pin at any zoom, as since issue 1724.

Why the snap step is in the bound: with a crosshair that stands for the pointer every action
is at a snap point, and under a snap coarser than ten units a pin off that snap's grid can
lie further than ten units from every snap point (on the odd tens in both directions under a
snap of 20: 14.1 units). With a fixed bound of ten units such a pin is taken by no click of
the crosshair at any zoom (measured); with one snap step as the bound the snap points take
every pin they took before this item, on the sheets measured (rows `C2305-K1`, `K2` on a
sheet of the tree, row `C2305-D5` by the gesture; three sheets of the workarea at snaps of
40, 20, 10, 5 and 2.5: the receipt has the figures).

In the user's form, on the same sheet at the same zoom, under the snap of ten units the
settings keep: 35 of 441 places over `x5` take a pin, the middle and the device's origin take
the device and the outline there is on the device; one and two zoom steps in and one step out
the middle takes the device too (32, 35 and 35 places take a pin). Properties > `Edit` after
the click on the middle opens `Edit Properties` for the device; the Delete key deletes `x5`
and `u` puts it back. Over the transistors `Q2` and `Q1` of the same sheet 42 of 441 places
take a pin where 168 did, over the resistor `R12` 47 where 154 did; a click on `R12`'s origin
takes `R12`, where it took the pin of a net label 30 units away.

The outline and the press stay in step, because both ask the one function. So does every other
door that asks it, each with a row of `tests/headless/test_pin_reach_one_grid_step_2305.tcl`:

| door | what it does seen from far away | row |
|---|---|---|
| the dashed hover outline (`draw_hover()`, `hover_press_pin()`) | on the pin only where the press takes the pin | `C2305-W1` to `W6`, `X1`, `X2`, `B1` to `B4` |
| a plain press: a click selects the pin, a drag begins a wire from it (`handle_button_press()`) | within the reach of the pin (ten units under the default snap); on the middle of a small device the click selects the device and a drag moves it | `C2305-B1` to `B5`, `W1` to `W6` |
| Shift and a click, which adds a pin to the selection | on the body 22 units from the pin it adds the device | `C2305-D1` |
| a click of the deselect mode on a selected pin (`deselect_mode_click()`) | 22 units from the pin it leaves the pin selected | `C2305-D2` |
| `xschem select_same_net <x> <y>`, the pick of a whole net by a place | 22 units from the pin, on the device, it finds no net | `C2305-D3` |
| a press in a read-only window (there the press itself selects the pin; no wire can be begun) | on the body 22 units from the pin the click selects the device | `C2305-D6` |
| `xschem pin_at <x> <y>` (read only; the ASE-L pick `Select On Design` asks it and has kept its own bound of ten units since issue 1724) | answers within ten units under a snap of ten or less, within one snap step under a coarser snap, or inside the pin's square | `C2305-R1` to `R7` |

With a crosshair that stands for the pointer (the place asked is the crosshair's snap point),
under the snap of ten units, in a view where the screen's distance is more than ten units: the
snap points at which a click takes a pin are the pin's own and its four neighbours (rows
`C2305-X1`, `X2`: the views of 18 and 30.3 units; before, the views took the pin from nine and
from more snap points). Under a snap of 20 a pin 14.1 units from the four snap points about it
is taken at those four and at no other, a press and a drag there begins a wire from it (row
`C2305-D5`, the view of 30.3 units).

A device turned a quarter and flipped answers the same way: the bound is a distance to the
pin's point, wherever the turn puts it (row `C2305-D7`).

The session log: the click on the middle writes the line of a click on an object (`xschem
select_at ...`), and that line given again here and in a fresh xschem selects the device (rows
`C2305-L1`, `L2`, with the session log on).

## Limits

- Zoomed in further than the view where the screen's distance is ten units (0.6 units a pixel
  on a display scaled 1.39, 0.83 on one scaled 1) nothing changes: there the screen's distance
  is the smaller one. Rows `C2305-R5`, `W7` to `W9` and `X3` print the same lines on the code
  before and now.
- **The snap step.** The bound is the larger of ten units and the `cadsnap` of the window
  asked. A snap finer than ten units does not shrink the reach (row `C2305-R7`: ten units
  answers under snaps of 5 and 2.5). A snap coarser than ten units widens it to one snap
  step, with or without a crosshair: under a snap of 20, in a view whose screen distance is
  20 units or more, a place on a device's lead or body up to 20 units from a pin takes the
  pin, as it did before this item; the middle of a resistor, 30 units from its pins, still
  takes the resistor. Under a snap of 40, in a view whose screen distance is 30 units or
  more, the middle of a resistor takes its pin again, as before this item (row `C2305-R7`).
  A snap that is not a number above ten counts as ten (the same row).
- Under a snap coarser than ten units the snap points still do not take every pin: a pin is
  taken where it is the nearest pin to some snap point within the reach, and under a snap of
  40 some pins of a real sheet are nearest to none. Those are the pins the code before this
  item did not take either (rows `C2305-K1`, `K2` hold "none lost that the screen's distance
  alone took" on a sheet of the tree; the receipt has the three sheets of the workarea).
  Zoomed in until the screen's distance is less than 0.71 of a snap step, a pin between snap
  points is out of reach of the crosshair, as issue 2162's Limits say.
- The ASE-L pick `Select On Design` keeps its own bound of ten units
  (`ase::ui::sod_terminal_at`), which does not follow the snap: under a snap of 40 seen from
  far away the editor's click takes a pin from further than ten units and that pick does not
  (rows `TPR5b`, `TPR6b` of `tests/headless/test_ase_terminal_pick_1724.tcl`).
- A second tab has its own snap, and the reach asked there follows it: measured by bisection
  with `xschem pin_at` in two tabs under different snaps (the receipt has the figures). A
  second window was not driven with a snap of its own (the variable is swapped with the
  window as it is with the tab: read, in `src/xschem.tcl`).
- Exactly one step from a pin still answers (the rule's distance always included its edge).
  With the crosshair standing for the pointer a click on a device's lead one grid step from
  the pin therefore takes the pin, as it did before in those views.
- A device whose pin is ten units or less from its middle still gives its pin to a click on
  its middle when seen from far away. A rectangle takes the device at any zoom.
- A net label carries its one pin on its tip: a click on the tip takes that pin, a click on the
  label's text 20 units from the tip takes the label (row `C2305-D4`, the view of 30.3 units;
  before, that click took the pin). A port was not driven.
- **Where the pin no longer answers, the pick of an object decides, and its own reach is still
  a distance of the screen.** A wire answers from as far as that distance
  (`find_closest_wire()`), a device by the distance to the nearest edge of its box
  (`find_closest_element()`). So on a device with a wire on its pin, a place further than ten
  units from the pin and nearer to the wire's end than to the box's edge takes the WIRE in a
  far view, and the outline there is on the wire. In the user's form at the zoom the start
  leaves, under the snap of ten units: 9 of 441 places over `Q2`, and 9 over `Q1` (the
  transistor's origin and the snap points above and below it, 20 units from the base pin,
  where the wire ends); those places took the base pin before. Over `x5`, 61 of the 441
  places take a wire where 27 did, and 27 take another device or a net label where 17 took
  one or its pin; the middle of `x5` takes `x5`. Row `C2305-D8` holds it on the pass-gate
  shape of the fixture: the view of 30.3 units takes the wire, the view of 18 units the
  device. The pick of an object is not changed here: Open 5.
- **On the point where wires meet, with no pin on it, the outline is on a wire and a plain
  click selects nothing and leaves a wire in hand** (older than this item: the press begins a
  wire at a wire's end before it selects). Where a far pin used to answer first at such a
  corner it no longer does, so in the view the start leaves there are more such places than
  before (on the bandgap sheet nine where there were three). It is the subject of issue 2330
  and not changed here.
- **A press and a drag where the pin no longer answers** moves what the outline is on: the
  device on its lead or body, the wire on a wire one to three grid steps from a pin. Before,
  each of those began a wire from a pin the pointer was not on.
- The screen of 1366x768: the start with no window geometry kept from an earlier session
  gives a canvas of 1110x645 at 2.15 units a pixel (the screen's distance 35.8 units). Walked
  there before and after this item, every snap point over the devices of the bandgap sheet
  under the snap of ten units (where the bound is ten units): 571 of 7093 places take a pin
  where 3018 did, and of the drags over six devices 879 begin a move, 161 a rectangle and 101 a wire,
  where 608, 140 and 393 did. (A HOME that keeps the geometry of a 1920x1080 session opens
  the same window on the smaller screen: that run measures nothing new.)
- With pin selection off nothing changes: no place takes a pin, and a press on a pin's own
  snap point and a drag begins a wire as before (`add_wire_from_inst()` compares the snap point
  with the pin's point and never asked the reach; row `C2305-S1`, the same line before and now).
- With no display the key `q` asks for no form (row `C2305-N3` is a `skip:` there).
- The property forms were opened once in the user's form, before and after; in the suite both
  forms are stood in for.

## Open

1. **The number.** Ten units, or the snap step where that is larger. The card says "one grid
   step of the sheet (10 units)"; another number in place of the ten (the card named 15) is
   one a designer feels and is the user's to change: one `#define` in `src/findnet.c`.
2. **The snap step in the bound.** Built: the larger of ten units and the sheet's snap step,
   chosen in the batch after the fixed ten units were measured to leave pins that no snap
   point takes under a snap of 20; open for the user on the decisions page. The other
   readings: the fixed ten units on every sheet (then a pin off a coarse snap's grid is taken
   by no click with the crosshair on, at any zoom); the `cadsnap` setting's own value (then a
   sheet snapped at five has a reach of five).
3. **Exactly one grid step away still answers.** Built: "never more than one step", edge
   included, so with a crosshair the pin's four neighbour snap points take the pin. The other
   option: strictly nearer, so with a crosshair only the pin's own snap point takes it.
4. **Every door of the one function follows.** Built: one statement in the one function, so
   Shift and a click, the deselect mode, `xschem select_same_net <x> <y>` and `xschem pin_at`
   have the same reach as the outline and the press. The other option, a reach of its own for
   those doors, would let them disagree with the outline.
5. **A wire's reach on a device.** Not built, and not this card's: the pick of an object
   (`find_closest_obj()`) still reaches as far as the screen's distance, so the places of the
   Limits above (the bar of `Q2` and `Q1`) take the wire on the base, where they took the base
   pin. The options: leave it (the outline says what the click takes) | the bound of ten units
   for a wire too | a device under the pointer goes before a wire that is not under it.
   Since issue 2385 a wire has the pin's bound where a crosshair stands for the pointer; the
   bar of `Q2` and `Q1` takes the transistor there.
