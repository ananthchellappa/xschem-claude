# 2205 — Escape with a move under way and a polygon begun gives the move up first, then closes the polygon

**STAMP:** `v1 claim=fixed tree=285294a47 stamped=2026-12-12 fix=taken open=0`

Item U of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card `escape-with-a-move-under-way-and-a-polygon-begun-puts-the-block-down`, answered by
the user on 2026-12-10 with `cure` ("Escape gives the move up first, then closes the
polygon"). First written down in issue 2113, Limits (the card E-X1 of that item). The receipt
is `doc/claude/left_1915_batch/receipts/R12-U-fix.md`; the probes and their logs are in
`/home/analog/gbs15/R13/U/`. Suite: `tests/headless/test_escape_move_then_polygon_2205.tcl`
(registered, both lists).

## What a user did and saw

A device clicked, `m`: it hangs on the pointer. Then Shift-P and three clicks: a polygon is
begun. Then Escape. (Since issue 2259 no key makes that state: Shift-P pressed with a
device on the pointer gives the move up at the key, and `m` pressed with a polygon begun
gives the polygon up. A script still makes it, by the form of the move that takes a place,
`xschem move_objects start <x> <y>`, given with a polygon begun; what this issue says of
Escape holds for it.) Measured on the code before this issue, in the user's form:

- **On the bench** (the device has a wire on its pin; undo on disk, fluid editing on): the
  device was PUT DOWN where the pointer was, with the wires the move had drawn to it, and the
  polygon was gone. Nothing was selected and nothing was in hand. The first `u` put the
  device back, the second took the edit made before the move; `U`, `U` then brought the
  sheet with the device at the pointer's place again. The autosave file beside the cell held
  the device at the pointer's place.
- **One level down, with the undo in memory, or with fluid editing off**: the device was back
  at its place, the polygon was gone all the same, and the first `u` (or a later `U`) showed
  a sheet the user never made (with fluid editing on: the sheet in mid-move).
- The session log held `xschem polygon ...` for a polygon that was not on the sheet: the log
  given again ended on another sheet than the session.

Escape closed and stored the polygon first, and the undo step of that closing was the sheet
as the move had it at that moment; the give-up of the move came after it and did not find
the undo list as its own start had left it.

## What it does now

Escape gives the move up first and closes the polygon after it (`abort_operation()`,
src/callback.c): the device is back at its place and still selected, the polygon is closed
and stored as Escape stores a polygon begun alone, and nothing is in hand. The polygon is
ONE undo step: `u` takes the polygon and nothing else, the next `u` the edit made before the
move; `U` and `U` bring them back in that order. The title has its `*` (the polygon is an
edit), and the autosave file holds the device at its place and the polygon. The session log
holds `xschem polygon ...` and no line of the move, and given again it ends on the session's
sheet.

**A `u` after it, given again, takes the polygon too** (the second reading of the item, its
F2; older, and the same for a polygon alone). The line Escape writes is the coordinate form
`xschem polygon x y x y x y ...`, and that form stored its polygon with no undo step: in the
session `u` took the polygon, and the same three lines given again (an edit, the polygon,
`xschem undo`) took back the EDIT MADE BEFORE and with it the polygon. The `polygon` branch
of the dispatcher (src/scheduler.c) now pushes one undo step before it stores, in the same
place as the `rect` branch does (issue 0127). What a script sees: `xschem polygon` with three
points or more is one undo step of its own, as `xschem rect`, `xschem line` and `xschem arc`
are; a script that called `xschem polygon` and then `xschem undo` once to take back the edit
BEFORE the polygon now takes back the polygon, and needs a second `xschem undo` (rows D7 and
L2).

The same holds one level down, with the undo in memory, with fluid editing off, and with
two devices selected and moved together (both back, both still selected). Every caller of
`abort_operation()` gets the order: a script's `xschem abort_operation` in that state does
what Escape does.

## Limits

- **A copy under way (`c`) and a polygon begun** keeps the order it had: the polygon is
  closed first, then the copy is given up. It was right before (a copy changes nothing on
  the sheet until it is put down): the copy is given up, the polygon is stored, one `u`
  takes it (row D1).
- **A symbol, a text, a pin or a paste in hand** cannot be begun together with a polygon
  through any door (each command gives the other up at its gate); if a script makes that
  state, the order is the old one.
- **A move with a rectangle or a wire begun** is as before: Escape gives both up and stores
  nothing (rows D3, D4).
- **`u` in that state** is as before (issue 2045; row D6): the first `u` gives the polygon up
  and stores nothing, the second gives the move up.
- **The doors of issue 2113** (Quit, the close button, the way up and the others) drop the
  polygon and do not store it, as before: only Escape closes a polygon.
- **A polygon of ONE or TWO points closed by Escape** was stored when this issue was built
  (a single point, or a line of two), and its line given again stored nothing and left the
  Polygon command waiting for a click (the second reading's F3). **Cured by issue 2261**
  (2026-12-13): no end of the Polygon command stores fewer than three points.
- **A shape that is COMPLETED while a move is under way** was the same fault at another exit
  when this issue was built: with a device on the pointer, `r` and two clicks drew a
  rectangle that was gone at the pointer's next step, and an Escape after that put the
  device down. **Cured by issue 2259** (2026-12-13): the key of a drawing command gives the
  move (or a copy) under way up first, and the door of a move or a copy gives a shape begun
  up first. Since then a move and a polygon are under way together only when a script
  begins the move by a form with a place while a polygon is begun; what this issue says of
  Escape holds for that state, and the suite's rows make it that way (`move_by_script`,
  `tests/headless/door_in_hand_lib_2113.tcl`; the one row with a copy presses `c` past
  the gates).

## Open (the user's to decide)

Nothing is left open here: item 1 below was built as issue 2259 on 2026-12-13 (the
driver's ruling on the third batch's plan, under the user's words of 2026-12-11; it stands
there as a choice the user can overrule, with what it changes for a copy).

1. **A shape completed while a move is under way is lost** (the last Limit). The cure that
   covers the whole family is one rule at the drawing commands: `r`, Shift-P, the arc and
   the circle (and `w`, Shift-L) pressed with a move or a copy under way give it up first,
   with one sentence, as the key `t` does since issue 2006 and as every other pair of
   commands gives each other up. It changes what those keys do with a block on the pointer,
   so it is not built. The other option: leave it (nobody draws a rectangle with a block in
   hand on purpose). Measured by the second reader on the code before the batch, on the
   base and on this code, the same: a rectangle or a polygon completed during a MOVE is lost
   and Escape then puts the block down; a COPY under way is right.

## Suite

`tests/headless/test_escape_move_then_polygon_2205.tcl`, registered in both lists of
`tests/run_regression.tcl`. Rows A (the bench: the sheet, what is in hand, the selection, the
next action, `u` and `U` against a hand list, the autosave file on disk), B (one level
down), C (the undo in memory, fluid editing off), S (two devices selected), D (as before: a
copy, a polygon alone, a rectangle or a wire with the move; a script's `xschem
abort_operation`; `u` in that state; D7 the coordinate form of `xschem polygon` as one undo
step), L (the session's lines given again through the replay door's `replay_action_log_run`,
L2 with a `u` after the polygon; with `--logdir`).
