# 2361 — With no display, a move, a copy or a turn in place of more than 800 things ends the program

**STAMP:** `v1 claim=fixed tree=15cf96128 stamped=2026-12-19 fix=taken open=0`

Found beside issue 2360. The receipt is `doc/claude/left_1915_batch/receipts/R15-N1-fix.md`;
the suite is `tests/headless/test_large_move_no_display_2361.tcl`.

## What a script's author saw

xschem run with no display (`--nogui`: a script, a suite, a batch run) ended with `FATAL:
signal 11` at a move, a copy or a turn in place of more than 800 things at once. Counted is
everything the move holds: the picked things of every kind and the wires that go along. 800
passed, 801 ended the program; the sheet's own size did not count. A delete passed. At a
screen nothing was wrong: a designer does not meet it.

| line, 801 picked, no display | before |
|---|---|
| Control-M's line `xschem move_objects 20 0 stretch` | the program ended |
| the plain drag's and the key `m`'s line `xschem move_objects 20 0 kissing stretch` | the program ended |
| the move without its wires `xschem move_objects 20 0` | the program ended |
| a copy `xschem copy_objects 20 0` | the program ended |
| a turn in place `xschem rotate_in_place` | the program ended |
| a delete `xschem delete` | made |

## The cause

Where a large selection is taken off the screen, `draw_selection_impl()` (`src/move.c`)
copies the window's saved picture once (`MyXCopyArea()`, `src/draw.c`) in the place of one
erasure a thing. Nothing asked whether there is a display: with none the display is NULL
and `XCopyArea()` read through it. The shortcut is upstream's code of November 2023, and
the setting that opens it (`fix_broken_tiled_fill`) is on at every start.

## What is built

- `draw_selection_impl()` takes the shortcut only where there is a display (`has_x`). With
  none it goes on to its ordinary loop, the one a selection of 800 things went through.
- `MyXCopyArea()` and `MyXCopyAreaDouble()` make no X call where there is no display, so no
  other caller of them can end the program there. What they do before that call for the
  tree's own bookkeeping is kept without a display (the note of which tab's drawing the
  canvas holds, `sel_note_paste()`; the footprint measure of a styled selection): neither
  touches X, and the test stands at one place, right before the call.
- With a display the three tests change nothing a designer sees. `has_x` is 1 there with
  one exception: `net_hilight_relay_reconcile()` (`src/hilight.c`) sets it to 0 for the
  length of the windowless scratch load by which a highlight is relayed between two windows
  two or more levels apart. None of the three places is reached in that stretch: that
  context has no window and no saved picture, and the stretch prepares the netlist, loads a
  sheet silently and translates the hop (read; driven once, see the Limits).

## Limits

- Driven with no display and compared with the same lines on a private display, the saved
  sheets byte-equal: 801 and 2000 resistors, and 400 and 401 resistors with a wire each (the
  resistors picked, their wires going along: 800 and 802 things); Control-M's line, the
  plain drag's line (the key `m` writes the same line), the move without its wires, a copy,
  a turn in place, a flip in place, a cut and a paste, with Undo and Redo after each.
- The delete. In that family the delete was given with NOTHING picked (the one Undo after
  the cut and the paste had left the sheet empty), so it showed nothing. It was driven
  again with a selection, on the same four sheets, no display against a private display:
  everything picked (801, 2000, 800 and 802 things) and, on the two sheets with wires, the
  resistors alone (400 and 401); deleted, Undo, Redo, the counts right at each step and the
  saved sheets byte-equal. A second reading drove a delete of 820 mixed things and of 953
  things one level down: made on both, the sheets equal.
- Driven by that second reading, not by the build, the same doors with no display against a
  private display: 820 texts, lines, boxes, net labels, wires alone, a mix of them with
  resistors, and that mix one level down (953 things): made, the saved sheets equal. And
  with no display the keys' own road with 820 resistors (the key `m` and a click, the key
  `c`, the snap cursor and the crosshair on, a wire begun and dropped): nothing faulted,
  and the two helpers were not even reached.
- With a display, the highlight relay's scratch load (`has_x` is 0 there, see above): driven
  once by the second reading, upward through one scratch load, with a breakpoint on each
  of the three places: none was reached and the program ended normally. NOT driven: the
  relay downward, and a relay through more than one scratch load.
- A real red of the suite leaves what a fault leaves anyone: the child is an xschem like
  any other, so where it ends by a fault xschem's own handler writes its emergency copy of
  the child's sheet. The suite does not prevent that (read, not measured: an unrepaired
  binary was started under gdb only, where the handler never runs).
- Not driven: the graph's snap with no display; the other callers of the two helpers one by
  one beyond those roads (by reading they stand behind a test of `has_x` of their own, or
  need a styled look, which there is none of without X); Windows.
- The count of 800 is the code's own and is not changed.

## Tests

`tests/headless/test_large_move_no_display_2361.tcl`, registered in both lists of
`tests/run_regression.tcl`: a child xschem with no display makes 801 resistors, picks all,
and gives a move, a copy and a turn in place; read are its exit status, that its output
holds no FATAL line, and the places of the things in the sheets it saved; the same with
800 is the control. A child that ended early saved no sheet from there on: each row that
reads one fails under its own name and the control is run all the same (shown with a copy
of the suite whose child ends at its first line over 800). The red was taken once under gdb
with the fault held back from the program (the receipt has the backtrace).
