# 2114 — The way up gives a wire, a line or a shape begun up

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-09 fix=taken open=2`

Item E of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of the
batch's decision page, answered by the user on 2026-12-09
(`a-wire-or-a-line-begun-in-a-block-stays-in-hand-across-the-way-up`, option `give-up`; the
join of the tenth round's undo items, open cards JG-O1 and JG-O2; issue 2045, Open 1). The
receipt is `doc/claude/left_1915_batch/receipts/R11-E-fix.md`; the probes and logs are in
`/home/analog/gbs15/R11/E/`. Suite:
`tests/headless/test_wire_or_line_begun_given_up_at_way_up_2114.tcl` (registered, both arms).
This file describes the last state.

## What a user did and saw

Measured on the code before the cure (`/home/analog/g11o`):

1. **One level down in a block, `w` and one click** (a wire hangs on the pointer), **then
   Ctrl-e.** The wire stayed in hand on the sheet above. Its start point belonged to the
   sheet that was left, and the next click on the sheet above stored a wire from that point
   (from the user's start line at 1920x1080: the bench had one wire more and its `*`).
2. **The same with Shift-L** (a line).
3. **Shift-u on the sheet above with such a line in hand** made a step again and kept the
   line in hand (issue 2045, Open 1, met on one more road).

## What it does now

The way up (Ctrl-e, BackSpace, Edit > `Pop`, the toolbar's Pop button, the context menu's
entry) gives a wire, a line, a rectangle, a polygon or an arc that is begun up **when the
block is left**:

- nothing of it is stored, on either sheet; the wire or line command is off afterwards, so
  the next click on the sheet above draws nothing;
- pieces of the run that were already put down stay on the block's sheet, and the box of
  the way up asks about them as about any edit: `Yes` saves them, `No` drops them;
- no undo step is made or taken;
- with nothing stored and nothing else edited, no box comes and the way up is made;
- one sentence, in the status line of that window (on the sheet above) and once in the
  Command window:

```
Wire given up, as Escape does: it was begun on the sheet below
Line given up, as Escape does: it was begun on the sheet below
Rectangle given up, as Escape does: it was begun on the sheet below
Polygon given up: it was begun on the sheet below
Arc given up, as Escape does: it was begun on the sheet below
```

A polygon's sentence does not name Escape: Escape closes and stores a polygon begun, the
way up drops it, and the points clicked are lost.

**With a move also under way** (a device on the pointer by `m`, then `w` and a click: both
hang), the way up gives both up BEFORE its box, as Escape gives both up, the wire command
goes off, and one sentence names both, also after a Cancel:

```
Move and wire given up, as Escape does
Move and polygon given up
```

The same at Quit, the close button, Ctrl-w, an open and a clear in place, the way down into
an embedded symbol, the tab menu's `Close tab` and File > `Close schematic` (issue 2113: one
function for all of them). A wire or a line begun with NO move under way is not touched at
those doors.

**The Shift-u road** goes with it: after the way up nothing is in hand, so Shift-u on the
sheet above only makes its step again.

**At the way up of a tab that only carried the bench** (issue 2097: another tab saved the
bench, and this tab comes up to the bench as saved) both sentences are said at that one way
up: issue 2097's first, whole in the Command window, then this one, which is the one that
stands in the status line. `u` right after it is an undo (nothing is in hand any more; its
line in the session log is a live `xschem undo`), and the lines that tab wrote, given again,
end on its level and sheet. Rows J1 to J4 of this issue's suite (the join of the eleventh
round).

## How

`go_back()` (`src/actions.c`), when it asks (`confirm`), notes what is begun before anything
else, and when the level is about to be left (after its question) calls
`abort_wire_line_command()` or, for a shape, `abort_shape_draw()` (`src/callback.c`), the
teardowns the other gates use, and `door_gave_up_say()` when the sheet above is shown. A
polygon is dropped, not closed and stored as Escape stores it.

Two rows of `tests/headless/test_u_gives_up_a_line_or_a_shape_2045.tcl` held the old
behaviour and now hold the new: J-5 and J-6 (a run of line or wire pieces in the block, the
piece in hand, the way up answered No). Old claim: the line is still in hand on the bench,
the first `u` gives it up and takes no Delete of the bench back. New claim: nothing is in
hand on the bench, the first `u` takes the last Delete of the bench back, the second the
first.

## Limits

- **A Cancel at the box of the way up** leaves the wire or the line in hand, as before: the
  block is not left. The session log then holds the comment of issue 2098 (`# declined:
  xschem go_back`), and a `u` that gives the wire up afterwards the comment of issue 2045:
  two comments and no live line (rows J5, J6). When the save of a `Yes` does not happen the
  block is not left either,
  and the way up gives nothing up (by the code; not driven).
- **A script's way up** (`xschem go_back 0`, `xschem go_back 2`: ASE-L's trips and the
  walks of the hierarchy, which come back to the sheet they left) leaves it in hand, as
  before.
- **A wire or line command that only waits for its first click** still waits on the sheet
  above, as before: nothing of it points at the sheet below.
- **A circle begun** is named an arc in the sentence (it is drawn and stored as one). **A
  zoom box being dragged** is no drawing and is as before (by the code; not driven).
- **`U` with a line begun on the SAME sheet** is as issue 2045 left it.
- **The way down** with a wire begun is not this card's and is as it was.

## Open

1. **The wire or line command goes off** with the give-up (Escape keeps a line command on
   for the next line; in the user's form it ends the wire command). The alternative: leave
   the command on, so that the next click on the sheet above begins a new wire. It is the
   question of issue 1996, Open 1 (whether the wire command stays on after a give-up where
   another sheet takes the window): what the user rules there holds for the way up too.
2. **The wording** of the sentences.
