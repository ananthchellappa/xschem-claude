# 2007 — `u` with a wire begun gives the wire up, or steps its run back one point

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=2`

Item G of the ninth round of the batch `doc/claude/left_1915_batch/`: the card
`u-with-a-wire-begun-takes-back-the-edit-before-it` of the batch's decision page, answered by
the user on the morning of 2026-12-08 with `step` ("`u` gives up the wire or the waiting move
when the run has put nothing down, and steps the run back one point when it has"). It was
written down as issue 1976, Open 5. The receipt is
`doc/claude/left_1915_batch/receipts/R9-G-fix.md`; the probes and their logs are in
`/home/analog/gbs15/R9/G/`. Suite: `tests/headless/test_u_steps_a_wire_run_2007.tcl`
(registered, both arms).

"A run" below is what one `w` draws: the first click, then one piece of wire per click, until
a double click or Escape ends it.

## What a user did and saw

Measured on the code before the cure, on a test bench with the user's settings and from the
user's start line on a scratch copy of the bandgap bench:

1. **An edit, then `w` and a click, then `u`.** The wire hangs on the pointer and nothing of it
   is put down yet. `u` took back the EDIT made before, and the wire stayed in hand.
2. **A run of three points, then `u`.** The last piece went, which is what one wants there, but
   the wire in hand still started at the end of the piece that was gone: the next click put a
   piece down that hung in the air.
3. **`w` pressed and no click yet, then `u`:** the edit before was taken back and the wire
   command still waited for its first click.
4. **`m` (or `c`) pressed with nothing selected, then `u`:** the edit before was taken back and
   the move (or the copy) still waited for its click.

## What it does now

- **`u` with a wire begun and no piece of its run put down gives the wire up, as Escape does,
  and takes back nothing else.** The next `u` takes back the edit made before.
- **`u` inside a run that has put pieces down steps the run back one point:** the last piece
  goes and the wire in hand starts where that piece started. `u` again steps back once more;
  when no piece of the run is left, the next `u` gives the wire up, and the one after that
  takes back the edit made before the run.
- **`U` inside a run makes the piece again that `u` took back,** and the wire in hand starts at
  its end. A new click after a step back cuts off what `U` could make again, as every edit does.
- **`u` with a wire command that waits for its first click, and `u` with `m` or `c` waiting
  for its click, gives that up** and takes back nothing else.
- **What is selected stays selected at that give-up**, as `u` always kept it, also with
  `escape_deselects` on (Escape itself still follows that setting).
- The same with the undo kept on disk and in memory, with fluid editing on and off, and with
  the wire at right angles and free.

The walk, by hand: an edit, `w`, three clicks (two pieces `a`, `b`), then `u` five times:
`b` goes; `a` goes; the wire is given up; the edit is taken back; nothing. Then `U` four times:
the edit; `a`; `b`; nothing.

## The cause

The `undo` arm of `run_core()` (src/scheduler.c) had gates for a thing in hand and for a move
under way (`undo_gives_up_gesture()`, issues 1976 and 1977), and none for a wire or for a
command that waits for its click: the pop ran, and the start of the wire in hand
(`xctx->nl_x1`, `nl_y1`) stayed where the last click had put it.

Now `new_wire()` (src/actions.c) notes, at every click of a run, the point the wire in hand
starts at and the undo list as the run leaves it (`xctx->wire_run_*`). `wire_run_step()` steps
the run one point back or forward: it pops the list as the key always did and moves the start
of the wire in hand to the noted point, as long as the step on top of the list is the run's
own. Where it cannot (no piece of the run down, something else moved the list, the undo off),
`undo_gives_up_wire_or_waiting()` gives the wire, the waiting wire command or the waiting move
up through what Escape does, without stopping a simulation and without dropping the selection
(`escape_gesture_keeping_selection()`, src/callback.c).

## Limits

- **`U` with a wire begun and nothing of its run to make again is not changed:** it makes again
  what could be redone before, and the wire stays in hand. Open 1.
- **A line (Shift-L in the user's form), a rectangle, a polygon, an arc or a circle begun, then
  `u`:** not changed by this issue. A rectangle was given up and the edit before was taken
  back by the same press (the gate of issue 0269; measured); a line behaved as a wire did
  before this issue (measured: the edit before was taken back and the line still hung). The
  user answered Open 2 on 2026-12-08: a line and a shape follow the wire's rule since issue
  2045 (`doc/claude/issues/2045-u-with-a-line-or-a-shape-begun-gives-it-up-and-nothing-else.md`).
- **When something else moved the undo list in the middle of a run** (a command typed in the
  Command window), or with the undo switched off, `u` gives the wire up and does not step:
  the pieces of the run are then ordinary steps for the next `u`.
- A run remembers a bounded number of points (`WIRE_RUN_MAX`, src/xschem.h); in a longer run
  the oldest pieces are ordinary steps.
- After a double click has ended a run, with the wire command still on (the user's form keeps
  it on), `u` takes back the last piece as before and the command stays on: no wire is in hand.
  Read from the code, not driven.
- The wire that snaps to a pin (`W` outside the user's form) and a wire drawn by a press on a
  pin and a drag go the same road (`new_wire()`); not driven.
- Driven two ways: on a test bench with the user's settings, the keys and the mouse events
  given to the editor directly, on both arms, for both undo kinds, fluid editing on and off, the
  wire at right angles and free; and from the user's start line on a scratch copy of the
  bandgap bench, with real mouse and key events, at 1920x1080 and at 1366x768
  (`G/reh/logs/after3_w_*.txt`; the same steps on the code before, `before_w_*.txt`).

## Open (the user's to decide)

1. **`U` with a wire begun and nothing of the run to make again.** Left as it was. The other
   way, the rule issue 1976 gave `U` with a move under way: that press only gives the wire up.
2. **A line and a shape begun.** Answered on 2026-12-08 with the other way, the same rule as
   for a wire (`u` gives the line or the shape up and nothing else; in a run of line pieces it
   steps back): built as issue 2045. No longer open.
3. **`u` with a wire command that only waits for its first click** gives the command up and
   takes back nothing. The other way: with no wire in hand yet, `u` takes back the last edit
   and leaves the command on, as it did.
