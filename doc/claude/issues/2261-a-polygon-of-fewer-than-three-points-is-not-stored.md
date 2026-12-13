# 2261 — A polygon of fewer than three points is not stored

**STAMP:** `v1 claim=fixed tree=764c0bf5d stamped=2026-12-13 fix=taken open=0`

Item E of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card `escape-with-one-or-two-points-of-a-polygon-stores-a-polygon-of-that-many-points`
(issue 2205, Limits; the second reading of item U, its F3). The receipt is
`doc/claude/left_1915_batch/receipts/R14-E-fix.md`; the probes and their logs are in
`/home/analog/gbs15/R14/E/`. Suite:
`tests/headless/test_polygon_below_three_points_2261.tcl` (registered, both lists).

## What a user did and saw

Shift-P, one click, Escape. Measured on the code before this issue, at each end of the
Polygon command:

| the steps after Shift-P | what was stored | its line in the session log |
|---|---|---|
| one click, Escape | a polygon of ONE point | `xschem polygon 300 300` |
| two clicks, Escape | a polygon of two points (a line) | `xschem polygon 300 300 400 400` |
| one click, Return | the same point twice | `xschem polygon 300 300 300 300` |
| one click, a double click | two points | `xschem polygon 300 300 420 320` |
| two clicks, Return | three points on TWO places (a line there and back) | `xschem polygon 300 300 400 400 300 300` |
| two clicks, a click on the first point | the same | the same |

Each was an object on the sheet (the one-point polygon cannot be seen), an undo step, and
the title's `*`. And each line, given again, stored nothing and left the Polygon command
waiting for a click: the `polygon` branch of the dispatcher takes fewer than three points
as the bare command. The replay ended with one object fewer than the session and with a
command armed.

## What it does now

No end of the Polygon command stores a polygon whose points lie on fewer than three
distinct PLACES (`new_polygon()` and `polygon_places_below_three()`, `src/actions.c`). After
one or two clicks and Escape, after one click and Return, after one click and a double
click, and after two clicks and Return or a click on the first point (Return and that click
close the polygon on its first point: a third point, on a place it already has): nothing is
stored, the rubber is gone, the command is over, no
undo step is made (`u` after it takes back the edit made before), the title is as it was and
no autosave file is written for it. The status line says

    Polygon: fewer than three points, nothing is stored

and the session log holds a comment in the place of the line:

    # polygon given up: fewer than three points, nothing is stored

Given again, that log ends as the session did: no polygon, and no command waiting.

Three places and more are closed and stored as before, at every end: three clicks and
Escape, Return or a click on the first point; two clicks and a double click (its place is
the third); and so on with more.

**With `infix_interface` on** (the value the program starts with; off with the Cadence
keys) Shift-P takes the pointer's place as the first point at the key. The rule counts
places, so it reads the same there: Shift-P and Escape, or Shift-P, one click and Escape or
Return, store nothing; Shift-P and two clicks on two other places, then Escape, store a
triangle.

With a move under way beside the polygon (the state of issue 2205, which only a script's
form makes since issue 2259: a device selected, Shift-P and one click, `xschem move_objects
start <x> <y>`, then Escape) the move is given up, nothing is stored, and the sheet and its
title are as loaded.

## Limits

- **The sentence and the comment say "points"** for the polygon of three points on two
  places too; what is counted is the places.
- **The right button's own point.** The right button released while a polygon is begun adds
  the pointer's place as a point and then raises its menu (older: the release asks
  `end_place_move_copy_zoom()` first). That point counts as any other: after two clicks, the
  right button on a third place and its menu dismissed, Escape stores a polygon of three
  places of which the user clicked two.
- **A click on the point of the click before** adds nothing and the polygon stays begun, as
  before.
- **A log written before this issue** that holds `xschem polygon 300 300` reads as it did:
  the line stores nothing and leaves the Polygon command waiting (row L3). The dispatcher's
  branch is not changed: a script's `xschem polygon` with one or two points is the bare
  command, as before. And a line of three points on two places (`xschem polygon 300 300 400
  400 300 300`, written by two clicks and Return before this issue) still stores what it
  names (row L6): the coordinate form stores the points it is given.
- **A polygon asked in the Command window** (`xschem polygon gui` typed, or Tools > `Insert
  polygon`): that start is a line of the log, and the log has no line that ends the command,
  whether the polygon is stored or not: the replay ends with the Polygon command waiting for
  a click (the same before this issue for a polygon of three points and more; measured for
  this issue: `/home/analog/gbs15/R14/E/replay/E5t.*` and `E5t3.*`).
- The doors that drop a polygon begun (a competing command, Quit, the way up and the others
  of issue 2113) are as before: they store nothing whatever its points.

## Open (the user's to decide)

Nothing.

## Suite

`tests/headless/test_polygon_below_three_points_2261.tcl`, registered in both lists of
`tests/run_regression.tcl`. Rows P (each end below three places, the two that close on the
first point among them: nothing stored, the sheet and the title, the command over, the
sentence; `u` and `U` against a hand list; a click and the Delete key after it; the command
taken again; no autosave file), Q (as before: three places and more at each end; a click on
the same point), I (`infix_interface` on), M (with a move under way beside the polygon), L
(the session's lines given again through the replay door; two lines of an older log; with
`--logdir`). Rows F2 to F4 of `tests/headless/test_shape_draw_gate.tcl`, which held
that Escape commits a polygon and drew it with one click, now draw three points on three
places (proc `poly_first`), and row F2b holds the one-point case.
