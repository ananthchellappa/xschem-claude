# 1976 — A click that moves nothing leaves nothing behind

**STAMP:** `v1 claim=fixed tree=7d7b1da00 stamped=2026-12-08 fix=taken open=5`

Item U of the eighth round of the batch `doc/claude/left_1915_batch/`: the card
`click-on-a-device-leaves-a-redo-step-with-a-wire` of the batch's decision page, answered by the
user on the night of 2026-12-07 with `repair` ("A click that moves nothing leaves nothing
behind"). The look that found the cause is `/home/analog/gbs15/driver/look7_L1.md`, thing 3. The
receipt is `doc/claude/left_1915_batch/receipts/R8-U-fix.md`; the probes and their logs, before
and after, are in `/home/analog/gbs15/R8/U/`. Suite:
`tests/headless/test_click_leaves_nothing_1976.tcl` (registered, both arms). Issue 1977 is its
twin for a thing in hand that is given up. Built in two passes: the first for a plain click
and Escape; the second, after the second reader (`/home/analog/gbs15/driver/verify8_U.md`) and
the driver's rulings (`/home/analog/gbs15/R8/rulings8_U.md`), for the keys `u` and `U` pressed
with a move, a copy or a drag under way.

## What a user did and saw

In the Cadence-style form (the user's), where a plain press on a device starts a drag that keeps
its pins connected. Measured on the code before the cure, on a test bench with the user's
settings (a resistor with a label sitting on each of its pins; a block with a label on each pin):

1. **The sheet just opened, one click on the device, `U`.** Wires of length zero were drawn at
   the pins that sit on another device's pin, the title got its `*`, and an autosave file was
   written beside a cell nobody had edited. `u` took the wires away; the `*` and the file stayed.
2. **Delete a device, delete another, `u`, `u`, one click on such a device, `U`, `U`, `U`.** The
   two steps that could be redone were gone: the first `U` drew the short wires, the others did
   nothing, and both devices stayed on the sheet.
3. **A connected drag given up with Escape in mid-drag** left the same stray step: `U` after it
   drew the short wires.
4. **A drag of a few steps and back to where it started** left the short wires ON THE SHEET, as
   wires of length zero under a clean title, and a step in the undo list whose `u` took them
   away and set the `*`.
5. **With the undo kept in memory** (`undo_type memory`) a click left a step whose `u` showed
   nothing and set the `*`, and a click after `u` cut off what could be redone.
6. **A move given up with `u`** (found by the second reader). Click a device, `m`, move the
   pointer, `u`: the move is given up, as with Escape. Then `U`: a wire of length zero was drawn
   at the pin. With a drag (the button held), `u`, the button let go, `U`: the device jumped to
   where the drag had been, with stretched wires: the half-made drag was "made again". What
   could be redone before the gesture was lost, and `u` in the middle of a copy took back the
   edit made before the copy.

## What it does now

- A click on a device, with nothing moved, leaves the sheet, the title, the undo list and the
  files beside the cell exactly as they were. `U` after it draws nothing. What could be redone
  before the click can still be redone after it. No autosave file is written, and one that is
  there is not written again.
- Escape in mid-drag, a drag out and back to its start, and a move started with the `m` key
  and given up with Escape leave the same nothing: no wire of length zero on the sheet, no
  step, a clean title.
- **The `u` key with a move, a copy or a drag under way gives it up exactly as Escape does,**
  and takes back nothing else: no step to redo is made, `U` afterwards draws no wire and moves
  nothing, and what could be redone before the gesture still can. With the button still held,
  the pointer moving on and the button coming up move nothing.
- **The `U` key with a move under way** gives the move up the same way, and that is all that
  press does; the next `U` makes again what could be redone before the move (Open 4).
- A connected drag that is MADE is what it was: the wires follow the pins, one `u` takes the
  whole drag back, one `U` makes it again.
- The same with the undo kept in memory, and with a full undo list.

## The cause

Every plain press on a device is the start of a possible connected drag (`handle_button_press`
sets `xctx->connect_by_kissing` and calls `move_objects(START)`). Where a pin of the pressed
device sits on another pin or on a wire, `connect_by_kissing()` (src/actions.c) takes an undo
step and puts a wire of length zero there for the drag to stretch. When the button came up with
nothing moved, `move_objects(ABORT)` took that back with `pop_undo(0, 0)`, the user's undo: at
the head of the list it first saves the sheet as it is at that moment, short wires included, as
a step to redo. The push had also cut off whatever could be redone. A drag out and back ends in
`move_objects(END)` with no delta, whose early return took nothing back at all.

The `u` key in mid-move ran the user's undo over the half-made gesture: at the head of the
list it saved the sheet in mid-move, short wires and all, as the step to redo.

Now `connect_by_kissing()` notes the undo list just before its push (`undo_gesture_note()`,
src/save.c), and the three ways a start comes to nothing (`move_objects(ABORT)`,
`copy_objects(ABORT)`, the early return of END with no delta) call `kiss_take_back()`
(src/move.c): the short wires are swept and the list is put back exactly
(`undo_gesture_drop()`). The sheet is not reloaded. If something else moved the undo list while
the gesture was live, the old way is used. A drag that is made uses the note up, so its step
stays its own. The `u` and `U` keys give up a move, a copy or a drag under way through
Escape's own teardown before the undo list moves (`undo_gives_up_gesture()`, the `undo` and
`redo` arms of `run_core()`, src/scheduler.c), and that is then all the key does.

## Limits

- The press still writes the sheet once into the undo folder at every such click (the option
  `motion` of the card, not chosen, would end that). What is gone is the reload of the sheet.
- With a full undo list (driven: more edits than the list holds, then clicks) a click costs no
  step: `u` walks exactly as far as with no click, and after `u`, `u`, `u` and a click, `U`
  makes all three edits again. Before, each such walk was a step short and ended with the short
  wires on the sheet.
- The copy that keeps pins connected (`copy_objects()`) takes its start back the same way; no
  door of the user's form that starts such a copy was found, so it was not driven.
- Driven two ways: on a test bench with the user's settings, the keys and the mouse events
  given to the editor directly, on both arms (with and without a display); and from the user's
  start line on a scratch copy of the bandgap bench with a copy of the user's settings, with
  real mouse and key events, at 1920x1080: in the first pass the block `x1` clicked, `U`, `u`,
  and `V4` and `V5` deleted, `u`, `u`, a click, `U`, `U`, `U` (`/home/analog/gbs15/R8/U/uf/logs/`);
  in the second pass the second reader's probe for `u` in mid-move and in mid-drag
  (`/home/analog/gbs15/R8/Uv/uf/logs/pHr2.after.log`). The drag out and back, the copy, `U` in
  mid-move and the undo in memory were driven on the test bench only.
- **A read-only sheet** (rows O1 to O5): a click and a drag there change nothing and ask
  nothing; `u` and `U` are refused, as before, with the box `Read-only view` ("View is Read
  Only. Use Edit > Make Editable to enable editing."; without a display a printed line); made
  editable again, `U` still makes again what could be redone. (The row of the first pass that
  did not come back was waiting on that box with nobody to press `OK`.)
- `u` pressed with a WIRE begun, or with `m` waiting for its click, is not changed (Open 5).
- Not measured: a sheet saved with a wire of length zero in it (such a wire was swept by a
  click before, and still is, by the code).

## Open (the user's to decide)

1. **After Escape in mid-drag the dragged device stays selected.** Before, a drag of a device
   with a pin on a pin lost its selection at Escape (the reload dropped it), while a drag of any
   other device kept it. Now both keep it. The other way: Escape deselects after every drag.
2. **Outside the Cadence-style form, with `enable_stretch` on:** a click on one of several
   selected devices that has a pin on a pin now keeps the whole selection, as a click on a
   device without such a pin always did there; before, only the clicked device stayed selected.
   Read from the code, not driven.
3. **The write at every click.** The option `motion` (no short wire at the press; it is made at
   the first motion) would save it; it moves a step of the connected drag's start.
4. **`U` pressed with a move under way only gives the move up** (the same rule as for a thing
   in hand, issue 1977); the next `U` makes again what could be redone. The other way: that
   one press gives the move up and also makes one step again.
5. **`u` with a wire begun, and `u` with `m` waiting for a click** (the second reader's C3;
   older; not built). In a run of three points `u` takes back the last piece put down, which
   is what a designer wants there, but the wire in hand still starts at the end of the piece
   that is gone. With no piece of the run put down yet, `u` takes back an unrelated edit made
   before, and the wire stays in hand. `m` with nothing selected, then `u`: the edit before is
   taken back and the move still waits for its click. A cure has to tell a run's own piece
   from another edit and step the wire back: more than the gate of this issue's second pass.
   The reader's offer: `u` there gives up the wire or the waiting move when the run has put
   nothing down, and steps the run back one point when it has; or leave it. A card.
   **Built as issue 2007 (2026-12-08)**, the card answered `step`.
