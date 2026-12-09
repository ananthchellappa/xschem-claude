# 2049 — Something in hand at the way down costs its one undo step only

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-08 fix=taken open=3`

Item H of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on 2026-12-08
(`something-in-hand-at-the-way-down-still-empties-the-undo-list`, option `one-step`; issue
2008, Open 1). The receipt is `doc/claude/left_1915_batch/receipts/R10-H-fix.md`; the probes
and logs are in `/home/analog/gbs15/R10/H/`.

## What a user did and saw

On the bench: click a source, Delete. Click the block, Ctrl-c, Ctrl-v: a copy of the block
hangs on the pointer. Key `e`, `OK` in the form `Descend into ...`; Ctrl-e. The bench is
back without the copy (a copy in hand is given up by a way down, issue 2005), and `u` did
nothing: the source deleted before the copy was picked up could no longer be brought back.
The same with a symbol or a text being placed (issue 1956).

Why: what a placement or a paste makes and has not put down takes an undo step when it
starts. The way down leaves the thing out of the sheet that comes back, so that step would
show nothing at `u`; issue 2008 therefore did not keep the list at all when something was
in hand (`undo_park_in_hand()`, `src/save.c`).

## What it does now

The one step of what was in hand is taken back at the way down, as Escape takes it back,
and the rest of the list is kept as for any look.

- A symbol being placed, a text being placed, a copy that hangs after Ctrl-v; by the key of
  the way down, the form `Descend into ...` and a typed `xschem descend` (a text in hand
  goes down through the form only: the key and the typed verb find nothing selected, as
  before); both undo kinds.
  After the way up the sheet is as it was before the thing was picked up; `u` walks the
  edits made before it, in order, and Shift-u walks them forward again. No `u` shows
  nothing.
- What could be redone before the thing was picked up can still be redone after the look.
- With no edit before the thing was picked up the list is empty after the look, `u` does
  nothing and says nothing: nothing was lost.
- **A block that was CUT and hangs** (Edit > `Cut`, then Ctrl-v) comes back put down, at the
  place it was cut from, at every door (issue 1956: it lives nowhere else). Its step is
  kept, also by the key and by a typed way down, where the list was empty before: `u` takes
  the block off, `u` again undoes the cut. That is what the form's road already did.

## How

`undo_park_in_hand()` now answers three ways: a thing that a placement or a copy made and
that the way down's write leaves out (`in_hand_begin()`: the same test the write itself
makes); a move or a copy under way, or a placement the write does not know; nothing (also a
cut block in hand, which is written). For the first, `undo_park_level()` takes the
gesture's step back with `undo_gesture_drop()` (issues 1976, 1977) while the note of that
step still holds, which is exactly when the step is the only thing that happened to the
list since the thing was picked up; then the list is put aside as for any look.
`undo_park_file_is_sheet()` writes the sheet for its comparison as the way down's own write
does, without what is in hand. Where the note does not hold the list is not kept, as
before.

## What else changed, measured against the code before

- A cut block in hand at the key of the way down or a typed way down: the list is kept with
  the block's step (before: empty). See above.
- Rows J11 and J15 of `tests/headless/test_paste_in_hand_writes_nothing_2005.tcl` said the
  old rule and say the new one.

## Limits

- **A move or a copy under way at a typed way down** (`xschem move_objects start ...`, then
  `xschem descend`: a script's road) still empties the list; `u` then says `something was in
  hand at the way down` (issue 2048). A move begun with the key `m` and left by the key of
  the way down is put down first and the list is kept with its step, as before.
- **A pin in hand through the road of the form `Descend into ...`** is written by the way
  down and comes back put down (older than this issue; a pin in hand is left out of the
  write only while its arm stands, and the form's road takes the arm off). Its step shows
  something (`u` takes the pin off), so the list is kept whole, as before this issue. A pin
  is placed on a symbol sheet, which has no block to go down into; on a schematic sheet a
  typed `xschem add_symbol_pin -place` is the only road.
- A thing in hand whose step is not the only thing that happened to the list since it was
  picked up (a script pushed another step meanwhile): the list is not kept, and `u` says
  `something was in hand at the way down`.
- **A text in hand has no way down by a key** in the user's key set (older): with the text
  on the pointer the key `e` over a block brings no form and goes nowhere. The text's row
  takes the road of the form by command.
- With a full list (as many steps as the list holds) the step of the thing in hand wrote
  over the oldest one; taking it back does not bring that one back (so for Escape too).

## Open

1. A cut block in hand at the key of the way down keeps its step and comes back put down
   with the list (the same as through the form). The card's words are "take the one step
   back"; for a cut block that would leave the block on the sheet with no step to take it
   off, so the step is kept. The other way: give the cut block up like a copy, which loses
   the block.
2. A pin in hand through the form's road comes back put down (older). The other way: leave
   it out like a symbol in hand, and take its step back.
3. A move or a copy under way at a typed way down still empties the list (a script's road).

## Tests

`tests/headless/test_in_hand_costs_one_step_2049.tcl`, registered for both arms; every group
runs with the undo on disk and in memory; rows I1 to I5 read that nothing is in hand and
nothing selected after the way down and right after the way up. A tip-of-the-day question
(`undo-in-hand-costs-one-step`, topic `Undo and blocks`).
