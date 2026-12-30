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
- The block may be clicked first and then dragged, and picked anew in between or not: what counts is
  what the user picked. The wire ends that a move without fluid editing leaves selected on the pins
  of the block are no pick of their own.
- **The wires of before are given only where nothing but these moves happened.** Any edit, undo or redo
  in between, another pick, a turn or a flip, a symbol read again, a device moved by a door that takes
  no undo step, and it is a move like any other. What was edited in between is never taken back.
- A net label that a drag leaves where it was (its wire holds it) moves by the opposite drag, as before
  this issue: a move that left an object of the pick in place keeps no sheet.
- **A refusal tries the ways out before it names them**, on the sheet with nothing drawn and nothing
  left behind: the move before it undone and the whole distance made in one drag; a plain drag, where
  the move added no wire; and the distances next to it (of a turned or flipped move with the same
  turn), up to three grid steps more or less, of which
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
- `move_back_print()`: 64 bits over every object with its id, place and properties, and over the
  symbols that are used with their pins. Taken where the sheet is kept, at the next START and where
  the way back is asked; not equal, no way back. The name of a wire's net in its `lab` is left out
  (asking for the nets writes it). `move_back_drop()` where a hand reads symbols again.
- `move_pick_note()`: what the user picked, by type, id and state. `move_back_all_moved()`: no object of
  the pick stands where the kept sheet has it.
- `move_trial()`, `move_trial_near()`, `move_advice()` (`src/move.c`). Before EVERY trial it is
  asked whether it can end inside `fluid_trial_seconds` (0.3 s of processor time, the refused move
  itself counted, the longest trial so far taken as the length of the next); a way that was not
  tried is not named. A turn or flip is tried with its own pivot (`trial_turn`).

Measured by the clock on a PC with few other runs, eight example sheets (with ten others beside it, up
to twice that): 117 refused moves, median 93 ms, longest 288 ms (before
this issue 20 and 178 ms, with no trial); 215 refused turns and flips, median 91 ms, longest 371 ms
(one trial can take longer than the longest before it). All 218 distances and plain drags that were
named in them were made when followed, with no pin on another net.

**A crash on the way, never in a commit.** A trial from the kept sheet was given a pointer into
`xctx->move_back`, which `move_trial()` had just set aside and zeroed: signal 11 in
`sheet_back_apply()`. Cured: the kept sheet is laid before the memory is set aside. The rows that end in
that crash without it: `D2352-T2`, `D2352-T3`, `B2428-A1` and `B2428-A2` (each takes the way
"undo the move before it"). By hand, for a pointer that only reads freed memory: the suite under
`valgrind --error-exitcode=9`, with `XSCHEM` naming a script that starts it so; expected: no
`Invalid read` and no `Invalid write`.

Suite: `tests/headless/test_drag_there_and_back_2428.tcl` (both arms). The hook of row `S7`
of `test_drag_tclvar_reads` (a snap written in the middle of a drag's command) moved to an earlier read: the
grab reads `fluid_editing` no more. Rows turned:
`H2386-C4b`, `F2397-A3`, `D2360-S7`; the wording in the suites of issues 1817, 2352, 2355, 2357, 2360,
2394 and 2396.

## Limits

- An edit between the two drags, and the way back is laid anew: the wire of one grid step can still
  come (risk 22 stays for that case).
- A step part of the way back is a move like any other and can be refused, with its sentence.
- With a net label in the pick that a drag leaves in place, the whole pick goes back as a move of its
  own, with the bends and stubs that can bring.
- `move_back_print()` compares sums, not the sheets: two different sheets with the same 64 bits are
  taken for one.
- The memory holds one sheet per window.
- A label that the first of two drags moves and its wire holds in the second: one drag back over
  both gives the first sheet, where the code before moved the label on from where it stood.
- Fluid editing off, or the stock settings: an Escape between the two drags changes the selection,
  as before, and the way back is then a move like any other in some cases.
- When the time for the trials runs out, a refusal can name no way out without saying that it stopped.

## Open

1. The step part of the way back could be laid from the kept sheet too ("the whole distance in one
   drag" done by itself). Not built: every second move of a block would change.
2. The clean-up of the wire of one grid step where something was edited in between.
