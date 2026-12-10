# 2115 — The wire command and the line command give each other up

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-09 fix=taken open=1`

Item E of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of the
batch's decision page, answered by the user on 2026-12-09
(`w-with-a-line-begun-and-shift-l-with-a-wire-begun-leave-both-hanging`, option
`give-up-first`; defect card G5 of the tenth round's item G). The receipt is
`doc/claude/left_1915_batch/receipts/R11-E-fix.md`; the probes and logs are in
`/home/analog/gbs15/R11/E/`. Suite:
`tests/headless/test_wire_and_line_give_each_other_up_2115.tcl` (registered, both arms).
This file describes the last state.

## What a user did and saw

Measured on the code before the cure (`/home/analog/g11o`):

1. **Shift-L and one click:** a line hangs on the pointer. **`w`** did not give the line up;
   two clicks then put down a piece of wire, and both a wire and a line were in hand. One
   Escape let both go.
2. **The mirror: `w`, one click, Shift-L, two clicks:** a piece of line was put down and both
   hung on the pointer; Escape, Escape.

Every other pair of drawing commands gives the first one up when the second is pressed.

## What it does now

The second command gives the first one up:

- **`w` (and the menu's Tools > `Insert wire`, the context menu's `Insert wire`, the snap
  wire) with a line begun:** the line is given up; the status line says `Wire: in-progress
  line abandoned` (`Snap wire: ...`, `Insert wire: ...` by the door);
- **Shift-L (and Tools > `Insert line`, the context menu's `Insert line`) with a wire
  begun:** the wire is given up; `Line: in-progress wire abandoned`;
- nothing of what was given up is stored and no undo step is left; a piece that was
  already put down stays, with its one undo step;
- the clicks that follow feed the command pressed last alone, and one Escape then lets the
  one thing in hand go;
- what was selected stays selected.

**Every gate names what went.** The older gates said `wire` for a line too (`r` with a line
begun: `Rectangle: in-progress wire abandoned`). They now say `Rectangle: in-progress line
abandoned` when what they give up is a line (begun, its command waiting for the first click,
or its command resting), and `wire` as before for a wire; so does the sentence of the
Descend pick (`Descend: in-progress line abandoned -- click the instance to descend into (ESC
to cancel)`).

## How

`leave_other_draw_for()` (`src/callback.c`) is called at every arm of the wire command and
of the line command, beside the gates the other pairs have (`leave_shape_draw_for()`): the
key arms `w`, `l` and the snap wire's in `handle_key_press()`, the context menu's two picks,
and the `wire`, `line` and `snap_wire` branches of the dispatcher (`src/scheduler.c`; Shift-L
is `xschem line gui`). Its teardown is `abort_wire_line_command()`, the one the placements
and the shapes use.

Rows X9 and X10 of `tests/headless/test_u_gives_up_a_line_or_a_shape_2045.tcl` drove this
pair for issue 2007's rule (`u` steps the run that clicked last) and now also read that the
first command's bit is gone.

## Limits

- **`w` with a wire begun and Shift-L with a line begun** are not a give-up: they go on
  with their own run, as before.
- **A command of the other kind that only waits for its first click** (Shift-L pressed, no
  click yet, then `w`) is replaced by the second command with no word, as before: nothing
  was begun.
- **The word names the door and what went**, in the form the other gates use; it is said
  in the status line only, as theirs is.
- **A wire or line command that only rests** (a line drawn, one Escape pressed, nothing
  begun) is still called `in-progress` by EVERY gate (Rectangle, Polygon, Insert symbol, the
  Descend pick: `Rectangle: in-progress line abandoned`), though nothing was in progress:
  issue 0389, open, not cured here; the word `line` or `wire` is right there too. A defect
  card of the receipt, open.
- **Driven:** the keys `w`, Shift-L and `s` (the snap wire of the user's form), the typed
  `xschem wire`, `xschem wire gui`, `xschem snap_wire`, `xschem line`, `xschem line gui`,
  with `infix_interface` off (the user's form) and on. The context menu's two picks, the
  fallback key `l` and the snap wire's other key (Shift-W, outside the user's form) carry
  the same call and were not driven.

## Open

1. **The wording** of the sentences.
