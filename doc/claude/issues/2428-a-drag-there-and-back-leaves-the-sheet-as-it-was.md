# 2428 - A drag there and back leaves the sheet as it was, and a refusal names only what works

**STAMP:** `v1 claim=fixed tree=58ce35c25 stamped=2026-12-30 fix=taken open=2`

## What a designer saw

1. A block with several wired pins in one column, dragged 40 down and then 40 back, had a wire of one
   grid step with a free end beside a pin, inside its body (issue 2386, Open 2 and 3). In other
   places the drag back left more bends, or was refused: the block could not go back where it had
   just stood.
2. The sentence of a refused move said "If you moved it just before: Undo that move, then make the
   whole distance in one drag" and "Try a plain drag", also where that was refused too when
   followed. The sentence of issue 2360 did the same (issue 2394, its Limits).

## What it does now

- **A move that brings the same objects back to where they stood gives the wires of before**, each
  of them, and the places of the labels. It may take several steps (40 right, 20 left, 20 left). With
  the button still held at the old place the old wires show already. It is never refused. The drag
  back is an edit with its own undo step. The same with fluid editing off and the stock settings.
- Any edit, undo or redo in between, another pick, a turn or a flip, and it is a move like any other.
  What was edited in between is never taken back.
- **A refusal tries the ways out before it names them**, on the sheet with nothing drawn and nothing
  left behind: the move before it undone and the whole distance made in one drag; a plain drag, where
  the move added no wire; and the distances next to it, up to three grid steps more or less, of which
  it names the first that is made:

      ... Try another distance (dx 0 dy 50 is made), or move it without its wires (Edit > ...)

  The move without its wires is named as before (it is never refused, and not named at a pin on a
  wire that goes on past it: issue 2396). Where nothing is found there, the sentence says that.
- "move made, and 1 pin left its net" names the plain drag only where that drag is made.

## Cause

The routes a move lays depend on the sheet it finds, and the way back finds the routes of the way
there. The step beside the pin comes from the first drag's feed, laid one step toward the box
(`fluid_manh_route()`), which the tidy of the second cuts at the pin (`doc/claude/WIRING.md`, §11
risk 22). The sentences were written in advance and asked nothing.

## Cure

- `Move_back` (`src/xschem.h`), `move_back_*()` (`src/move.c`): the sheet before a move that takes
  wires along is kept; `move_objects()` at a live step and at the END asks `move_back_is_home()`.
  Places and wires alone are taken from the kept sheet.
- `move_trial()`, `move_trial_near()`, `move_advice()` (`src/move.c`). Trials stop after 0.4 s of
  processor time; a way that was not tried is not named.

Suite: `tests/headless/test_drag_there_and_back_2428.tcl` (both arms). Rows turned:
`H2386-C4b`, `F2397-A3`, `D2360-S7`; the wording in the suites of issues 1817, 2352, 2355, 2357, 2360,
2394 and 2396.

## Limits

- An edit between the two drags, and the way back is laid anew: the wire of one grid step can still
  come (risk 22 stays for that case).
- With the stock settings and a wire picked together with the block, sideways there and back can
  leave that wire longer by the distance, as before.
- A step part of the way back is a move like any other and can be refused, with its sentence.
- A turned or flipped move that is refused names only the move without its wires: nothing is tried.
- The memory holds one sheet per window.

## Open

1. The step part of the way back could be laid from the kept sheet too ("the whole distance in one
   drag" done by itself). Not built: every second move of a block would change.
2. The clean-up of the wire of one grid step where something was edited in between.
