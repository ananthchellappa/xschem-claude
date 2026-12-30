# 2427 - A drag from a terminal keeps the selected wire on it

**STAMP:** `v1 claim=fixed tree=58ce35c25 stamped=2026-12-30 fix=taken open=2`

## What a designer saw

With a wire selected and nothing else, a drag that began on the terminal the wire ends on moved
that end of the wire alone. Dragged aside and up, the wire came off the pin; dragged straight across
the wire, a leg stayed on the pin and a loose tail was left. Nothing said that a net had changed,
and the session log had only a comment, so the log given again left the wire where it was. Clicks
at one place (issue 2420) come to the wire at its terminal, so the state is an everyday one.

## What it does now

With the Cadence-style settings (or with `enable_stretch`) that drag is the one you get from
anywhere else on the wire: the whole wire moves, the wires at its ends follow, and each terminal
gets a wire to it. No pin leaves its net. The same holds at a corner and at a T, with fluid
editing on and off, and for a press just beside the end. The session log has the move
(`xschem move_objects <dx> <dy> kissing stretch`), and given again it gives the same sheet.

As before: a free end is grabbed and moved by itself; a click moves nothing; `Ctrl` and a drag
moves the wire and leaves the terminals, which is the way to take a wire off.

With the stock settings a plain drag leaves the wires behind, and a joined end still comes off by
itself. The Command window then says so:

    the end of the wire was taken off what it was joined to at 0,-30. Undo brings it back

## Cause

`edit_wire_point()` (`src/callback.c`) grabbed the end under the pointer of a wire that was
selected, joined or free. A drag of an end goes past everything that keeps a drag's nets.

## Cure

`edit_wire_point()` grabs only a free end where a plain drag takes the wires along; the press then
goes on to the drag of the selected wire. `end_shape_point_edit()` says the sentence, asked of the
nets after the drag (`wire_on_net_of_place()`).

Suite: `tests/headless/test_wire_end_on_a_terminal_2427.tcl` (both arms, group L with the session
log).

## Limits

- Where the drag of the whole wire is refused (it would join two nets), so is this one, with its
  sentence.
- The drag of a free end is still a comment in the session log (issue 0005), and so is the drag of
  a joined end with the stock settings.

## Open

1. The drag moves the whole wire. The other choice: the end alone goes with the pointer and a new
   wire is laid from the terminal to it.
2. The stock settings let the end come off and say so. The other choice: no grab of a joined end
   there either; the drag would then take the whole wire off both its terminals.
