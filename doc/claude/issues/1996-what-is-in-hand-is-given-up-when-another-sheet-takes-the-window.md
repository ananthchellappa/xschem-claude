# 1996 — A wire begun, and whatever else is in hand, is given up when another sheet takes the window

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=2`

Item B of the ninth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`wire-begun-at-file-open-stays-on-over-the-new-sheet`, option `repair`; found beside issue
1980). The receipt is `doc/claude/left_1915_batch/receipts/R9-B-fix.md`; the probes and logs
are in `/home/analog/gbs15/R9/B/`. Issues 1994 and 1995 are the same item's other cards.

## What a designer did and saw

With a wire begun and not yet ended, File > `Open` and another sheet: the wire went on over
the sheet that was opened, from a point of the sheet that had left, and the next click
stored a wire on the new sheet and marked it edited. The wire command stayed on as well. A
line, a rectangle or a polygon begun stayed in the same way; so did they at a reload, at
File > `Clear Schematic` and at a load a script makes.

And with an edit on the sheet and a symbol still in hand (picked, not yet put down), File >
`Open` answered `Yes` at `save file?` wrote that symbol into the saved file: the design then
held a device nobody had placed. Measured on a test bench, the same on the code before.

## What it does now

What is in hand is given up when another sheet takes the window: a wire, a line, a
rectangle, an arc or a polygon begun; a move or a copy under way (the things are put back);
a symbol, a text or a pin being placed and a paste not yet put down (taken off); a
selection rectangle being dragged; and the wire or line command that was on. The new sheet comes up as its file has it, with nothing
selected and no command on; a click on it stores nothing.

The doors: File > `Open`, the toolbar's Open and Ctrl-o when they load into the window; a
load over the window (typed, by a script, a recent file into an empty window, Toggle view at
the top level); File > `Reload`, the toolbar's Reload, the reload key, `xschem reload`;
File > `Clear Schematic` and `Clear Symbol`; and Ctrl-w on the last tab, which empties the
window through the same clear: a wire begun before it used to stay in hand in the empty
window, and the next click drew it there (row S20).

It is given up after the door's questions are answered and only when the sheet really
goes: `Cancel` at `save file?` leaves the wire begun in hand, as everything else; so do a
cancelled file dialog and a name that cannot be read (issue 1995), unless `Yes` was answered
at `save file?` before them: that save has then given up what was in hand already (below). Nothing is written by it: a
polygon begun is dropped, where Escape closes and stores it, so no shape is put on the sheet
that leaves and no autosave file is left beside it.

`Yes` at `save file?` saves what is put down: what is in hand is given up before the file is
written, so a symbol that was never put down is not in the saved design. `No` saves nothing,
and what is in hand goes when the other sheet comes. A block that was cut and is in hand
again (Ctrl-x, then Ctrl-v) is not lost by either answer: the bench is saved as cut, and the
block is in the clipboard, from where Ctrl-v puts it on the new sheet (rows S21, S22).

## What is as it was

- An open into a new tab or a new window leaves the first one alone: its wire begun is
  still in hand there.
- The ways down into a block and back up are not such doors and were not changed.
- The tool's own passing loads (`xschem load -nodraw` or `-noundoreset`: a walk that loads
  another sheet and then the one that was there again) keep what is in hand and the command
  that was on.
- File > `Save` and Ctrl-s with something in hand save what they saved; only the save a door
  makes at `Yes` gives up what is in hand first.

## How it is built

`give_up_in_hand()` (callback.c) is Escape's own road (`abort_operation()`), after
`abort_shape_draw()` for a polygon begun, and run until no command is left on. It is called
by `ask_new_file()` and `clear_schematic()` (actions.c), by the in-place road of the
dispatcher's `load` branch, by its `reload` branch and by the reload key; and by `save()`
(actions.c) before the write, when its caller is a door that asks.

## Limits

- The wire command goes off with the wire begun: on the new sheet the wire key is pressed
  again. With one Escape the command stays on for the next wire; here it does not.
- When the save at `Yes` then fails, the door stops and the sheet and its edits are as they
  were, but what was in hand has been given up.
- `Yes` at `save file?` on the way down into an embedded symbol gives up what is in hand as
  well (the same function asks there).
- A close or a Quit answered `Yes` with a symbol in hand was not looked at here.
- The ways down and up keep what is in hand as they did.

## Open (the user's to decide)

1. The wire command could stay on over the new sheet, as after one Escape, with only the
   wire begun given up.
2. A wire begun could be given up at the way down into a block and at the way back up too.

## Suite

`tests/headless/test_in_hand_given_up_when_sheet_replaced_1996.tcl` (both registration
lists): rows W (a wire begun at each door, and what Cancel leaves in hand) and S (the other
things in hand, with other things selected; S20 the close of the last tab; S21 and S22 a
cut block in hand), each read on the new sheet and after the next
click, with the files beside the old cell read from the disk.
