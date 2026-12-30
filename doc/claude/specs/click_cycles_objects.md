# Clicks at one place go through the objects there

Issue 2420. Asked by the user: at a device's terminal every click with the snap cursor took the
terminal; as in Cadence Virtuoso, further clicks there should go on to the device, the piece of
wire, and round again. Suite: `tests/headless/test_clicks_go_through_the_objects_2420.tcl`.

## What a designer gets

1. The first click at a place selects what it always selected.
2. Each further PLAIN click at the same place lets that go and selects the next object of the
   round: the nearest pin, that pin's device, the nearest piece of wire (the one piece, not the
   net), then everything else a click there can reach: other pins, each followed by its device,
   then other devices, wires, texts and shapes, the nearest first. Then round again. The round
   is entered at the object the first click took.
3. A place with one object behaves as before.
4. A drag does what it did, also from a place where the clicks came to an object: the step is
   made when the button comes up without having moved.
5. Shift, Ctrl and Alt clicks, a double click, the click modes, a placement and a click on a
   graph are what they were. Two clicks slower than Tk's double click go on in the round.

**The switch** is the Tcl variable `click_cycles_objects`, Options > `Clicks at one place go
through the objects there`. `src/cadence_style_rc` sets it to 1. Elsewhere it is 0: there a click
on a selected object keeps it, and people press again on what they have selected to be sure of it.

## The same place

The next click goes on only where all of this holds (`click_cycle_press()`, `src/callback.c`);
else it is a first click again:

- the arrow is within a click's reach (`view_pick_dist()`, a distance on the screen) of the
  FIRST click of the round, and a first click there would take the same object as at that
  place. The second half is for a view zoomed far out, where two terminals lie within that
  reach of each other: a click on the other one takes the other one;
- the object of the last click is still the only one selected (a device's attached texts come
  along with it and do not count);
- the view, the level of the hierarchy, the undo position and the count of declared edits are
  what that click left, and no other window or tab was made current in between;
- nothing let the whole selection go, and Escape was not pressed (also where Escape keeps the
  selection). The pointer taken away and back changes nothing;
- no left press that was not a plain click came in between.

There is no time limit.

## What is in the round

`find_click_ring()` (`src/findnet.c`) asks `find_closest_obj()` again and again, each time
without the objects it has had, so a kind's own reach and rules hold. Locked objects are not in
it, nor pins where pin selection is off (`en_pin_select`) or the interface is not the intuitive
one. It looks at the first click's place (the crosshair's where one stands for the pointer), and
at most `RING_MAX` objects deep.

**A device takes a turn only where the place is on it** (`ring_device_there()`): in its drawn box
without its texts, widened by the distance a click reaches. A device with no pins (a frame, a
title block, a logo) takes one only within that distance of the box's edge. A plain click asks
every device whose box WITH its texts holds the place, and is not changed: inside a frame, or
under a neighbour's long value, the second click would otherwise take the frame or the neighbour,
and the Delete key after it would remove that. A device whose pin is in reach takes its turn after
the pin whatever its box. Where the first click takes a device that gets no turn (a click on its
text, or inside an empty frame), the clicks there keep taking it, as before.

## How

The press and the release are not changed. `click_cycle_release()` runs after
`handle_button_release()` has finished a click, and puts the next object in place of what that
click selected. So between the press and the release the sheet shows what the press takes, which is
what a drag from there would act on. `took` is set by `handle_button_press()` at the one place
where a press selects: a click mode, a placement, a graph and the persistent wire tool never
come there.

A double click arrives as press, release, the double, release. `click_cycle_double()` takes again
what the first of the two would have taken without the round, before the double is carried out.

The session log: the lines the click always wrote, then `xschem unselect_all` and `xschem select
<kind> <number>` for the object taken. The log given again ends with the same selection, whatever
the switch says there.

## Limits

- On a sheet that can be edited, a click on a wire's end where no pin is offered begins a wire
  (issue 2330), as before; there is no round there.
- A device WITH pins drawn around other devices has a turn at every place inside it.
- The status line gives a device's or a wire's place and size as for any click. A pin has no such
  line; where the clicks came round to one, the pointer's own line stands there.
