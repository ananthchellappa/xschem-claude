# 2360 — After the move that takes its wires along and adds none, a pin that left its net is said

**STAMP:** `v1 claim=fixed tree=5d12db5a0 stamped=2026-12-19 fix=taken open=2`

A small item on the ground of issues 2355 and 2357, of the batch
`doc/claude/left_1915_batch/`. Built under the user's standing delegation; the choice
(the move stays made, and one sentence says it) is the driver's, changing the driver's
own earlier choice in issue 2355 (its Open 3: not said); the user has not answered it.
Receipt: `doc/claude/left_1915_batch/receipts/R15-W60-fix.md`; logs:
`/home/analog/gbs15/R15/W60/p1/`. Suite:
`tests/headless/test_a_pin_that_left_its_net_is_said_2360.tcl`.

## What a designer saw

A block whose pin has a net label standing directly on it, no wire. Control-M (also with
nothing picked and then a click on the block; also Edit > `Move objects stretching
attached wires` and the typed line with `stretch`), 20 or 40 sideways, a click. The move
was made, the label stayed, the pin was on another net (the block's netlist line changed
from the label's name to a net of its own), and NOTHING was said: no line in the Command
window, nothing in the status line, no count for a script. A reader who did not know
issue 2355's Limit 3 took the scene for a fault
(`/home/analog/gbs15/driver/portread15k.md`, "Follow-up: M1's scene in the public tree").

It is that limit: this move takes the wires on the pins along and adds none, so a pin
that stands on a pin of what stays, with no wire on that place, leaves it. Issue 2355
made that one change the gesture's own and left it unsaid.

## What is built

The move stays as it is: made, not refused. It is SAID.

In the Command window, one line:

    move made, and 1 pin left its net: pin Z of b9 (it was on XZ). This move takes the wires along and adds none. Undo, then try a plain drag: it lays the wire that keeps the pin on its net

In the status line of the sheet, the short form that points there:

    Move made: a pin left its net; see the Command window

With several pins the line names the number and the first: `move made, and 2 pins left
their nets, the first pin Z of b9 (it was on XZ). ...`, and the short form has the number:
`Move made: 2 pins left their nets`. Where the net had no name of the designer's the
parenthesis is left out (`pin Z of b9.`). A pin with no name is `a pin of q1`; a device
with no name, or an empty one, is `?`.

The ending names the one thing that keeps the pin on its net, after an Undo: a plain
drag, which lays a wire from the pin to what it stood on. Three endings:

- `Undo, then try a plain drag: it lays the wire that keeps the pin on its net`;
- where all that was picked is net labels: `Undo, then try a plain drag of the label: it
  lays the wire that keeps the pin on its net`;
- where a plain drag is not that move: `Undo brings it back`. That is where the move
  turned or flipped what was picked, and with the keys that are not the Cadence ones
  where a drag of the button moves nothing (`intuitive_interface` off) or leaves the
  wires (`enable_stretch` off).

(The first cut ended as the refusal by these doors does, with "another distance" and
"move it without its wires" beside the plain drag. Neither keeps the pin on its net:
another distance parts it again, and the move without its wires parts every pin and says
nothing. They went out of this sentence; the refusal's own sentence is as it was.)

Where the same END also took a drawn wire (issue 2352's sentence), the Command window has
both sentences, the wire's first, and the status line names both in one short form:
`Move made: it took a wire, and a pin left its net`.

A script reads the count in `fluid_last_move_pins_left`, written at every END of a move
where fluid editing is on: the number of pins that this move left on another net by its
own change, 0 where none did and at a refusal. Without a display nothing is said and the
variable holds.

Where: `fluid_own_parted()` and `fluid_parted_said()` in move.c, called from
`fluid_check_move_invariants()` and from the arm of `move_objects()` END that keeps the
move, beside the sentence of a drawn wire that a move took (issue 2352). No pass of the
END that lays or removes copper is touched; the verdict is not touched.

What is counted. The START picture with the gesture's own change made
(`fluid_own_partition()`, issue 2355) says which nets that change parts. Of those nets,
the pins that are apart now from a pin they were with:

- where the net had a name of the designer's at the START, the pins whose net has another
  name now: the block's pin taken off a label that stays; the device's pin that a label
  was moved off (the label picked, its name nowhere else on the sheet);
- where the net's name was automatic (a pin on a pin, no label), the pins that moved off.

A net label's own pin has the label's name before and after, so it is never counted by
the first rule: the line names the device's pin. A pin that is with its fellows again at
the END (a resistor flipped in place, whose pins stay where they are) has not left.
A no-connect marker is no company: its pin is on no line of the netlist, so a pin that
parts from a marker's pin alone is not counted, and the marker's own pin never is.

By the suite's rows:

- Said (rows S1 to S11, C1 to C3, N2, W1, T1, T2, P1 to P3): the block moved off the label by Control-M with the block
  picked first and with nothing picked, at 20 and 40, by the typed start and its click,
  by the other key set's `m` with `enable_stretch` on, by the Edit menu's entry, by the
  one-shot line `xschem move_objects 40 0 stretch`; the label moved off the block's pin;
  two devices at once (the count 2, one line); a pin that stood on two pins (the count
  1: the resistor's pin keeps the name); the block moved off the label where the name
  stands elsewhere too; a pin put down, by the designer's own move, on the label of
  ANOTHER net (it left its net: said); a pin on a pin with no label, the block moved and
  the resistor moved; the block turned in place by this door; with two labels of
  different names on the pin, the block moved off both; a label whose name has the form
  of an automatic name (`#net7`), the label moved off and the block moved off; a pin on
  a no-connect marker AND on a label that stays; a move that also took a drawn wire; a
  pin with no name; a device with an empty name; four key settings (the ending).
- What the sentence names, done (rows C1, C2, P3; P3 by a real pointer and real keys):
  the sentence, Undo, then a plain drag: every pin of the sheet is on the net it had at
  the start, nothing is said, the count is 0. For the device scene and the label scene.
- Not said, the count 0 (rows Q1 to Q6, S9, S10, N1): a label at the end of a wire that reaches the
  pin; a move that parts nothing; the block and the label on its pin carried together; a
  pin that parts from a pin and keeps its net by another road (a second label of the
  same name goes along); a pin put down on a wire of the net it was on; the armed moves
  (the plain drag's line, `kissing`, the key `m` of the Cadence keys); the move without
  its wires; a refusal (its own sentence; the count 0, the sheet is back); the label
  moved off a pin where its name stands elsewhere too (refused, as before); a flip in
  place that is refused; a resistor flipped in place on the block's pin (made; its pins
  stay where they are); with two labels of different names on one pin (the pin has the
  first one's name; by the netlist the second is on a net of its own), the second label
  moved off (made, the pin keeps its name) and the first moved off (refused with the
  refusal's own sentence: the pin would come onto the other name); a resistor moved off
  the no-connect marker on its pin, and the marker moved off the pin (the netlist file's
  line of the resistor is the same before and after). A copy is no END of a move: the
  count is not written.

## Limits

1. **Without a display nothing is said**; a script reads `fluid_last_move_pins_left`
   (issue 2355's Limit 4, the same rule).
2. **The move without its wires is not asked and not said**, though its pins leave their
   nets: that is what that move is for (issue 2352's Limit 4).
3. **A net label's own pin is the pin named in one shape only**: a label whose name has
   the form of an automatic name (`lab=#net7`; the form that places a net label refuses
   such a name, the property form and a file do not) moved off a device's pin. The net has no name of the designer's then,
   and the line names the pin that moved off: `pin p of l96`. In every other shape the
   line names the device's pin.
4. **With a name of the designer's the pin is counted by its net's NAME now.** A pin
   that parts from a pin and is on a net of the same name afterwards is not counted,
   whatever road gave it the name.
5. **The count is this change's alone.** A pin that leaves its net in another way is the
   refusal's matter (issue 2355), or, with `fluid_enforce_invariants` off, is counted in
   `fluid_last_move_net_change` and not here.
6. **The status line's short form does not name the pin**; the Command window's line
   does. Where the Command window is not started (`--nolog`) neither is said, as for a
   refusal.
7. **A device moved off its no-connect marker by this door is not said.** The marker is
   left behind and no longer stands on the pin; the netlist file is the same before and
   after, and a sentence that is false by the netlist is worse than none.
8. **Other symbols that have a pin and no line in the netlist were not measured.** By
   the code a pin that parts from such a symbol's pin is counted and said.
9. **The ending names a plain drag; it does not try one.** With the keys that are not
   the Cadence ones the ending is chosen by the settings at the move's END. The plain
   drag it names can itself be refused where it would short or merge nets (a pin on two
   labels of different names; a pin moved from one label onto a label of another name:
   2 of 31 advised shapes, measured by the typed line); the sheet is unharmed and the
   refusal says its own sentence.
10. **Zoomed far out, the drag of a label that is no longer picked can go to the pin
   beside it.** Older, the same before this item, not this item's: a press on a net
   label that is no longer picked can be taken by the pin beside it (the pin pick of
   `en_pin_select`, `handle_button_press()`), and the drag of the label then does
   nothing or draws a wire stub. With the label still picked after Undo, or zoomed in,
   the drag lays the wire. No code.

## Opens (each a choice a designer can see)

1. **Made and said, not refused.** The other reading refuses the move, as the same door
   refuses a pin that leaves a wire. *Chosen: made and said* (the driver's): a designer
   who reaches for this move and not for the plain drag gets this parting everywhere,
   and 480 of 3232 moves of issue 2355's sweep make it.
2. **The line names the first pin and the number**, not every pin. *Chosen: the first*
   (the builder's): a block of many pins moved off a row of labels would fill the
   Command window.
