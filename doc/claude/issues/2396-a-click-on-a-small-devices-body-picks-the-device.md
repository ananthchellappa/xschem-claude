# 2396 — A click on a small device's body picks the device, and a move with only pins picked says so

**STAMP:** `v1 claim=fixed tree=892621fea stamped=2026-12-26 fix=taken open=3`

Three faults met in one sitting at a bus tap, with pin selection on (`en_pin_select`, the
Cadence key file's setting). Suite:
`tests/headless/test_small_device_pick_and_pins_alone_2396.tcl` (registered, both lists).

## What a designer did and saw

Measured before the change on the tree's example `test_bus_tap.sch` with the Cadence key
file sourced (the crosshair on and standing for the pointer, the cursor snapped to the grid),
with the real pointer and the real keys, at 1366x768.

**1. No click on a bus tap's body picked the tap.** A bus tap is one line of one snap step
by one snap step, a pin at each end. A press looks for a PIN before it takes the object
under it (issue 2242), a pin answers up to one snap step from itself (issue 2305), and with
the crosshair standing for the pointer the press acts at the snap point (issue 2162): every
place of the tap's body acts at one of the tap's own pins, or a snap step from one. A click
on the middle of the drawn line took a pin at every zoom tried (4.6, 16.4, 34 and 58.7
pixels a snap step). Zoomed out (4.6 and 16.4) every place of the tap's square took a pin,
both free corners too. The tap could be picked only by a box dragged round it, and that box
had to begin clear of the tap's own box, which holds its label too (see Limits).

**2. A move with only a pin picked ran its whole course and did nothing.** With the pin
picked instead of the tap, the key `m` took "something" up, the next click put it down, the
title showed the sheet as changed, the session log held `xschem move_objects 0 -10 kissing
stretch`, the selection was let go, the sheet was as loaded, and nothing was said. The same
by every door tried: Edit > `Move objects`, `Move objects stretching attached wires`, `Move
objects adding wires to connected pins`, Control-M, Shift-M, the key `c` and Edit >
`Duplicate objects` (`xschem copy_objects 0 -10`), Shift-R, Shift-F, Shift-V (`xschem rotate
390 -400`, `xschem flip …`, `xschem flipv …`), Alt-R, Alt-F, Alt-V and the Edit menu's
entries for them (`xschem rotate_in_place` …). Each marked the sheet changed and wrote its
line.

**3. The refusal named a cure that makes the fault it refused.** The tap picked (by a box)
and moved one snap step onto its bus by the key `m`: refused, rightly, `move refused: would
short/merge nets`. The sentence ended `… Else try another distance, or move it without its
wires (Edit > Move objects: the wires stay where they are)`. That move, followed on the tap,
is made: it takes the tap off its bus, puts its other pin on the bus, and says nothing
(issue 2394's own file names it).

## What it does now

**1. A click on the body of a small device picks the device.** Where a press finds a pin, the
pin gives way to its own device when all three hold (`pin_yields_to_body()` in
`src/findnet.c`):

- the pointer itself (not the snap point) is on the device's drawn box (its texts not
  counted) and outside that pin's own drawn square;
- the pointer is nearer the middle of the device's drawn body (its lines, boxes, polygons
  and arcs; not its texts, not its pins' squares) than the pin's point;
- no place of that body is farther from the device's nearest pin than a pin's reach on the
  grid (one snap step, never less than ten units).

The last line is what keeps every other device as it was: a device with ONE place of its
drawn body out of its pins' reach is not touched, at any zoom. The rule is asked only where
the press would have taken the pin. A net label has no drawn body and is as before.

**What is small.** The body is measured as it is DRAWN, against the reach IN FORCE:

- **At the stock snap step (10)** the kinds of the tree's libraries that are small are
  `bus_tap`, `noconn` (the no-connect mark) and `ngspice_probe`.
- **A sheet pin drawn at half its stock size is small too** (`ipin`, `opin`, `iopin` with
  `pin_scale=0.5`, the smallest size the product takes, issue 2284: the whole body then lies
  within ten units of the pin; at 0.6 of the stock size the body's far corners are out of
  reach again and nothing is changed, the control `A2396-R2s-…`). A click on its body selects the pin's SYMBOL, and a press there and a drag moves it,
  as on the body of the stock-size pin (before: its pin, and a wire). A wire is still begun
  from its point, from its lead beside the point and from the wire's side of the point, and
  a click there takes the pin. Measured with the real pointer in the user's form on a
  half-size `ipin`, a line of places across it: at 30 pixels a snap step a press and a drag
  begins a wire from 6 pixels before the point to 12 past it, at 60 pixels a step from 12
  before to 24 past; from 2.5 units before the point leftwards it is a move of the symbol
  (rows `A2396-R1-…`; the stock-size pin is the control `A2396-R2-…`).
- **The reach grows with the snap step** (issue 2305): at snap 20 the reach is 20, and a
  ground, and any body that lies within 20 of its own pins, is small. A click on a ground's
  body then selects the ground where it took the pin (rows `A2396-R3`, `A2396-R4`; the
  box of 14 by 14 of the rows `A2396-K-…-ctl` is a control at the stock snap step only).

**A small device that stands on another device's pin** (a probe on a transistor's pin, a tap
on a device's pin): the place of that pin names the pin of the device that is first on the
sheet, so the small device's own pin is not the one found, and its body took the other
device's pin. Where the pointer is on the small device's body and NOT on the other device's
drawn box, the press takes the small device (`pin_gives_way_to()` in `src/findnet.c`).

So on a tap: a click on the middle half of the drawn line picks the TAP; a click on the line
nearer an end, on the pin's square, or on the wire beside the pin picks that PIN, as before.
**To pick a pin of a small device, click at the pin's end of the body, or on the pin.** The
dashed outline that follows the pointer shows before the press which of the two it will be.

The gestures that begin with that press follow it, as on any device: a press on the body and
a drag moves the device (before: a wire began from the pin); Shift and a click adds the
device to the selection; in the deselect mode, and with Alt and a click, a click on the body
of a selected small device takes the device off the selection (before: the place named the
wire on its pin, and nothing happened).
The session log names the device by its number on the sheet (`xschem select instance <n>`,
after `xschem unselect_all` where something was selected), as a click on a pin names the pin.

**2. A move, a copy, a turn or a flip with nothing but pins selected takes nothing up and
says so.** The status line: `Nothing taken up: only pins are selected. Select the device or
a wire instead`. The Command window: `Nothing taken up: only pins are selected, and a pin is
not moved, copied, turned or flipped by itself. Select the device (a click on its body) or
the wire on the pin instead`. The pin stays selected, the sheet is not marked changed, no
line of a move is written. Every door: the keys of the move (`m`, Shift-M, Control-M,
Control-Shift-M, Alt-M), of the copy (`c`, Alt-C), of the turn and the flips (Shift-R,
Shift-F, Shift-V, Alt-R, Alt-F, Alt-V), the Edit menu's entries for all of them, the two
entries of the context menu, and a typed `xschem move_objects` or `xschem copy_objects`,
with a distance or without (`sel_pins_alone()`, `pins_alone_block()` in `src/move.c`). A
pin selected TOGETHER with a device or a wire rides along as before. A held drag that
begins on a pin begins a wire from it, as before: that is what the pin is picked for.

**A line typed in the Command window that is refused so** is a comment of the session log,
answers with no error, and lets nothing go:

| the typed line | in the session log after the refusal |
|---|---|
| `xschem move_objects`, `xschem move_objects stretch` (the forms that wait for a click) | `# declined: ` and the line |
| `xschem move_objects <dx> <dy>`, also with a turn, `kissing`, `stretch`, `deselect` | `# declined: ` and the line |
| `xschem copy_objects` | `# declined: ` and the line |
| `xschem copy_objects <dx> <dy>`, also with a turn, `deselect` | `# declined: ` and the line |
| `xschem rotate`, `flip`, `flipv`, with a place or without | `# declined: ` and the line |
| `xschem rotate_in_place`, `flip_in_place`, `flipv_in_place` | `# declined: ` and the line |

`deselect` as the line's last word does not unselect after a move or a copy that was not
made: the pin is still selected. The log of such a session given again in a fresh xschem
ends in the same state (rows `A2396-T-…`; on every arm the rows `A2396-D28`, `A2396-D29`).
The forms with a distance are refused in the command's own arm (`src/scheduler.c`) where no
move (copy) is under way; a line with a distance given WHILE one is under way is carried
out, as before (rows `A2396-D-c6`, `A2396-D-c7`).

**The clicks that take an object off the selection ask the rule where the press asks it**:
with pin selection on, in the intuitive interface or the Cadence mode. With pin selection
on and both of those off (a script's state, no key file gives it) the press looks for no
pin, and the Alt click and the deselect mode's click are on what the press takes there, as
before (rows `A2396-N1-…`, `A2396-N2-…`; `unselect_at_mouse_pos()`, `deselect_mode_click()`
in `src/callback.c`).

**3. The refusal does not name the move without its wires where a pin of a picked device
stands on a wire that goes on past it** (a tap on its bus, a pin on a rail;
`sel_pin_on_through_wire()`, `fluid_move_said()` in `src/move.c`). There the sentence ends
`… If you moved it just before: Undo that move, then make the whole distance in one drag.
Else try another distance` (the key `m`, a drag), or `… Try a plain drag, or another
distance` (Control-M). A device whose pins stand on wire ENDS hears the sentence as before,
and so does a selection of net labels only. The sentence of the slanted pair (issue 2394)
is as it was.

This is so for EVERY picked device with a pin inside a wire, or between two wire ends in
line, not for a tap alone: a resistor with a pin on a rail hears the turned ending too (rows
`A2396-S4-user`, `A2396-S4-stock`), and the move it no longer names, followed on that
resistor, puts a pin on another net with no word (row `A2396-S5`). And it does not wait for
pin selection or the Cadence mode: fluid editing is on in the stock settings too, so **this
one sentence changes in the stock form as well**. Everything else of this issue is behind
pin selection: with pin selection off no click and no key is changed.

## Limits

- **Zoomed in, a click just off a tap's line, on the side of the corner that lies on the
  bus, still takes the bus and not the tap**, as before (row `A2396-C-limit`); zoomed out
  the same click takes the tap now (row `A2396-C-limit-out`). A click anywhere in a small
  device's square taking the device, also where the snap point holds a wire, is the question
  of issue 2305's Open 5 (a device before a wire at one place) asked for one kind of device;
  it would change what a click on a wire beside a tap takes, and is not built.
- **A selection box that is begun inside a tap's own box, which holds its label too, is a
  drag of the tap and not a box**, as before and as on every device whose box is pressed:
  begin the box clear of the label. Measured, as before: a press at 380,-410 beside the tap
  `[3]` of `test_bus_tap.sch` is inside its box (367.7,-418.9 to 400.6,-389.4), the outline
  is on the tap, and a press on an object that is not selected followed by a drag moves it;
  from 370,-420 the same drag is a box.
- **In the Command window the sentence of a refused move stands above the line of the move
  it refused**, not below it, as before: the sentence is said inside the move's END, the
  move's line is written when the END has returned, and that write is what flushes the held
  line of the click before it. Measured, not changed.
- **A small device whose body lies over the device it stands on** (a probe at a resistor's
  lower pin, drawn across the resistor's box) gives that device's pin, as before (rows
  `A2396-K-…-on-pin`): a press on a device's own box is not changed.
- **The exact middle of a tap is a tie between four snap points.** The rows click one unit
  off it. On the tap the rows use (the tap `[3]` of `test_bus_tap.sch`, `l1`) the real
  pointer at the middle picked the tap at the four zooms, at both screen sizes. The tie has
  another outcome: on a tap turned the other way (the tap `l3` of that sheet) the real
  pointer at the exact middle takes the BUS, at 30 and at 60 pixels a snap step, before and
  after alike; half a unit to either side of the middle along its line it takes the tap
  (before: a pin).
- **The no-connect mark and the probe** give the device to a click on the body away from the
  pin; their bodies are a few units wide, so zoomed out the place is small.
- **The turn and flip entries of the Edit menu leave `# declined: xschem rotate`** (and its
  kin) in the session log, as every entry that is declined does; the keys leave no line.
- **A typed `xschem move_objects` with only pins selected returns without an error**: the
  sentence is its answer. Without a window the long sentence goes to the standard error, in
  the words `… Select the device or the wire on the pin instead` (row `A2396-D-err`).
- **A locked small device keeps its lock.** A click on its body does not select it: it is
  the click on what lies under it, and on a wire's end it begins a wire, as before. Its pin
  can be selected only by a command's line; the sentence then still names a click on the
  body, which a lock does not take, and the wire on the pin is what to select (rows
  `A2396-X-…`).
- **`xschem delete` with only pins selected** deletes nothing and says nothing, as before
  (row `A2396-D-c3`).
- **Some controls hold a state only a script makes**: a move, a copy in hand with nothing but
  pins selected (rows `A2396-D-c4`, `A2396-D-c5`, and `A2396-D-c6`, `A2396-D-c7` for the
  typed line with a distance). No key and no menu reaches it: the doors refuse before
  anything is taken up. The rows keep the rule "what is in hand is always put down".

## Open

1. Should a refusal name the move without its wires at all? At a wire's END too it puts the
   pin on the other net with no word.
2. `xschem delete` with only pins selected: say the same kind of sentence?
3. Without the crosshair and zoomed in, a click at the exact middle of a tap selects nothing
   on many taps of the example sheets (the middle is out of every pin's reach on the screen
   there, and the press takes no device at that place). Measured in both trees, the same;
   not looked into.
