# 2113 — Quit, the close button, Ctrl-w and the way up give a move under way up before their box

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-09 fix=taken open=3`

Item E of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of the
batch's decision page, answered by the user on 2026-12-09
(`move-under-way-at-quit-the-close-button-and-the-way-up-is-put-down-and-yes-saves-it`,
option `give-up`; issue 2028, Open 1; card C1 of the tenth round's item A). The receipt is
`doc/claude/left_1915_batch/receipts/R11-E-fix.md`; the probes and logs are in
`/home/analog/gbs15/R11/E/`. Suite:
`tests/headless/test_move_given_up_at_quit_and_way_up_2113.tcl` (registered, both arms).
This file describes the last state.

## What a user did and saw

Measured on the code before the cure (`/home/analog/g11o`), on a test bench with the user's
settings and from the user's start line on a scratch copy of the bandgap bench:

1. **A device clicked, `m`, the pointer moved, then the window's close button** (or File >
   `Quit Xschem`, or Ctrl-q). The device was put down where the pointer was, with its wires
   stretched after it, and the box came up: `Schematic "tb_bandgap.sch" has unsaved changes.`
   / `Save changes before quitting?`. `Yes` wrote the bench with the device at the new place;
   `No` dropped it; `Cancel` left it put down, the title with its `*`, and one more step on
   the undo list. The box came also when nothing had been edited before the move.
   From the user's start line at 1366x768, with a wire drawn first, the block `x1` clicked,
   `m`, the pointer moved by 40,30, the close button, `Yes`: the file held `x1` at `490 -430`
   where it had `450 -460`, and 24 wire lines.
2. **One level down in a block that can be edited, the same move, then Ctrl-e** (or Edit >
   `Pop`): the same, with `Save changes to this cell before returning to the upper level?`.
3. **The same with Button-1 still held** (a drag, then the key): the same.

That was the rule of issue 1716: a drag that is live keeps its steps under a hold, a door
that did not end it lost the moved shapes without a word, so these doors ended it as its
release would and asked. Since issue 2028 a netlist and a save in the same state give the
move up instead.

## What it does now

At every door whose box can save, a move or a copy under way is **given up before the box**,
as at the netlist and the save:

- **File > `Quit Xschem`** and Ctrl-q;
- **the main window's close button**, whichever road it takes: when it ends xschem (Quit's
  road, issue 1997) and when another tab is open and it only closes the tab;
- **Ctrl-w**;
- **the way up**: Ctrl-e, BackSpace, Edit > `Pop`, the toolbar's Pop button, the context
  menu's entry;
- **File > `Open` in place and File > `Clear Schematic`** (Ctrl-n): their `save file?`, and
  inside a block their questions about the sheets above;
- **the way down into an embedded symbol** (its `save file?`);
- **the tab menu's `Close tab` and File > `Close schematic`**, the hand's two entries of
  `xschem exit`, before the engine's box (`<cell>: UNSAVED data: want to exit?`, `OK` and
  `Cancel`; it cannot save): as Ctrl-w does in the same tab.

Then:

- the block is back where it was, with its wires as drawn; a copy puts nothing down;
- the box asks only about edits made **before** the move. With none, **no box comes**: Quit
  ends xschem, the tab closes, the way up is made, the sheet is cleared;
- `Yes` saves the sheet as drawn before the move (the file holds the device at its old place
  and the wire lines of the sheet as drawn: in the user's form, the steps above, `x1` at
  `450 -460` and 12 wire lines, the wire drawn first among them); `No` drops the edits made
  before the move; `Cancel` (and the box's corner) leaves the sheet as drawn before the move,
  with the title's `*` and the autosave file as they were before the move;
- no undo step is left: after a Cancel `u` and `U` walk the steps made before the move and
  nothing else, with the disk undo and the memory undo, with fluid editing on and off;
- with Button-1 still held at the key, the release that follows finds no move and does
  nothing;
- other things selected with the device ride along and are still selected after a Cancel;
- one sentence, in the status line of that window and once in the Command window:

```
Move given up, as Escape does
Copy given up, as Escape does
```

With a wire, a line, a rectangle, a polygon or an arc **also begun** (the block on the
pointer by `m`, then `w` and a click: both hang), both go before the box at every one of
these doors, the wire or line command goes off, the next clicks draw nothing, and the
sentence names both: `Move and wire given up, as Escape does`. A polygon begun is dropped
FIRST, by its own drop (nothing stored, no undo step), and its sentence does not name
Escape, who would have closed and stored it: `Move and polygon given up`. All comes out as
with the move alone: the file of a `Yes`, the `u` after a Cancel, no box with no edit.

At the way up it is said when the door's work is done: on the sheet above, or after a
Cancel on the block's sheet. At the other doors it is said when the move is given up,
before the box. To keep the move, click to put the block down before the door.

The session log holds no line of the move that was given up; the way up writes its own line
(`xschem go_back`) as before.

### Where the door itself is refused, and where this rule meets its neighbours (the join of the eleventh round)

- **A door that is answered with a Quit's form gives nothing up** (issue 2105): while a Quit
  waits at its form `Save State`, Ctrl-w, File > `Close schematic`, the tab menu's `Close
  tab`, the close button with another tab open and File > `Quit Xschem` pressed a second
  time bring that form to the front and close nothing; the block stays on the pointer and
  no sentence is said. When `OK` is then pressed in the form with the block still on the
  pointer, the Quit's look again at every tab gives the move up, with the sentence, and
  asks nothing more when the tab holds no edit. Rows F10, F11 of
  `test_tab_close_under_quit_form_2105`.
- **A Quit that is refused without a display** because another tab or window holds unsaved
  changes (issue 2106) asks nothing, closes nothing and gives nothing up: the move is still
  in hand after the error. Row W9 of `test_quit_without_display_2106`.
- **With the bench in two tabs** the box that comes after the give-up names its tab (issue
  2104). After its `Yes`, a `No` at the question of issue 2096 (the other tab saved the
  file) stops the Quit, and the autosave file that issue 2098 writes then is of the sheet as
  drawn before the move. A move left under way in the tab Quit is NOT pressed in is given up
  before that tab's box, and stays in hand when the Quit is cancelled before it comes to
  that tab. Rows J1, J4, J7, J8 of this issue's suite.
- **The tab menu's `Close tab` on another tab than the one in front** gives up what is in
  hand in the tab it closes; a move in the tab in front stays in hand (row J9).
- **`u` right after the give-up** is an undo: it takes the edit made before the move, and
  its line in the session log is a live `xschem undo` (the comment of issue 2045 is for a
  `u` that only gives something up). The lines of such a session, given again, end on the
  session's sheet (rows J2, J3). At Edit > `Pop` answered Cancel the log holds the comment
  of issue 2098 (`# declined: xschem go_back`) and no line of the move (row A2098-G1m of
  `test_no_at_a_save_writes_autosave_2098`).
- **At File > `Close schematic` and the tab menu's `Close tab`** the give-up writes no line
  of its own: the session log holds for the press what it holds with no move in hand (rows
  J5, J6).

### A block that was cut and taken up again, still on the pointer: not changed

Edit > `Cut`, Edit > `Paste`: the block hangs on the pointer and is in no file. With it
still in hand, File > `Quit Xschem` and `Yes` give the paste up at the save, write the file
WITHOUT the block and end xschem (`Paste given up, as Escape does: the file is saved without
it; paste or merge it again to place it`, in a window that is then gone); `Cancel` leaves it
on the pointer. The same on the code before this issue. It is the behaviour the user chose
for a save (issue 2028, Open 6: "saved as cut, with the sentence that names the way back",
where "the save puts the block back where it was cut from" was the option not taken), and
the `Yes` of these doors is that save. See Open 2.

### A move's first step after a move that was given up

Older, and met more often once doors give moves up: a device clicked, `m`, the pointer at
some place, the move given up (Escape, `u`, a door); the device clicked again, `m`, the
pointer moved straight to that same place: the device did not follow until the pointer
moved on, and a click there put it down where it stood, leaving an undo step that showed
nothing. A move and a copy now start their count of steps at their own start
(`move_objects()`, `copy_objects()`, `src/move.c`), so the first motion is followed.

## How

`go_back()` (`src/actions.c`), when it asks (`confirm`), calls `door_before_box()`
(`src/callback.c`) where it called `end_live_fluid_drag()`, and `door_before_box_say()` at
each way out. `hierarchy_ask`, `close_without_a_word` and `main_window_close`
(`src/xschem.tcl`) call `xschem give_up_under_way door`, the same function; so do the close
entry of `tab_ctx_cmd` and `close_schematic_entry` (the command of the row `file.close` of
`src/actions.csv` since issue 2105), each after issue 2105's refusal and before its `xschem
exit`. `ask_new_file()`, `clear_schematic()` (`src/actions.c`) and the embedded arm of
`descend_symbol()` (`src/save.c`) call `door_before_box()` and `door_before_box_say()` too.
`door_before_box()` is `door_gives_up_move()` (issue 2028's `door_gives_up_in_hand()` and,
for what that leaves alone, the old `end_live_fluid_drag()`), and after a move or a copy
was given up the teardown of a wire or a line begun with it. `door_gives_up_in_hand()` calls
`abort_shape_draw()` before it gives a move or a copy up: Escape's road
(`abort_operation()`) closes and stores a polygon begun before it comes to the move, with
an undo step of the sheet in mid-move, and the block was then not back. That holds at the
netlist's and the save's doors of issue 2028 as well (there the shape goes with no word of
its own, as a rectangle went before).

## The checks of issue 1716 that turned

`tests/headless/test_drag_abort_backup_1716.tcl` held the old rule at these doors. Each row
below now holds the new one; the rows of the doors that keep the old rule are unchanged.

| row | old claim | new claim |
|---|---|---|
| O11 | `go_back` mid-drag asks about the drag; answered No, the parent is clean | the drag is given up; nothing was edited before it, so nothing is asked; the parent is clean |
| V1 | `go_back` mid-drag, Cancel: it asked, the gesture is over, the sheet modified with the dragged shapes | with an edit made before the drag, Cancel: it asked once, the dragged device is back where it was, the sheet modified by the edit alone |
| V2 | the same, Yes: the cell file holds the device where the screen had it | the cell file holds the device where it was BEFORE the drag, and the edit |
| V3, V4 | `clear schematic` mid-drag, Cancel / No: it asked about the drag | with an edit made before the drag: asked once, the drag given up; V4b: with none, nothing is asked and the sheet is cleared |
| V7 | the way down into an embedded symbol mid-drag, Cancel: asked, the dragged block stays | with an edit made before the drag: asked once, the block is back where it was |
| K1 to K9 | Ctrl-q, Ctrl-w (top) and Ctrl-e (child) with Button-1 held, Cancel / No / Yes: asked; put down; Yes saved it | real key events, an edit made before the drag, the product's own box pressed by its buttons: the drag is given up before the box; Cancel leaves the edit and its autosave file, No drops the edit, Yes writes the edit and the device at its old place |
| K10 | Ctrl-q in the child, Cancel at the child's prompt | the drag is given up, nothing is asked (nothing was edited before) |
| K11 | File > `Close schematic` during an `m` move: the engine's box appears and, declined, the sheet stays modified, the block put down | with an edit made before the move: the engine's box asks once, the move given up, the block back where it was |
| K12, K13 | File > `Clear Schematic` in an `m` move, Ctrl-o held, Cancel: asked about the move | with an edit made before the move: asked once, the move given up |
| K18 | Edit > `Pop` during an `m` move: the log gains the move's line and the menu's own | the log gains the menu's own line and no line of a move |

Rows L1 to L4 and R7 (the verb `xschem end_live_drag` itself), V5 and V6 (the ways down
that ask nothing) and K14 to K17 (the engine's box at a Quit's other tabs and at another
window's button) are unchanged: the doors below still use the old rule.

## Limits

- **The doors that keep the rule of issue 1716** (a live drag is put down, then the box
  asks): `xschem exit` typed or run by a script (the engine's box `<cell>: UNSAVED data:
  want to exit?` has `OK` and `Cancel` and cannot save; row T7 of this issue's suite); the
  close of another window by its own button, and the other tabs and windows that a Quit
  closes (the same box, `xschem exit closewindow`); and the ways down that ask nothing (`e`,
  the Descend form, a symbol that is not embedded: the dragged block is kept in the sheet's
  autosave file). Rows K14 to K17, V5 and V6 of `test_drag_abort_backup_1716`.
- **A move given up leaves nothing to ask about**, so a door with no other edit goes on
  with no box. That holds for what a script runs too: an unforced `xschem clear` and an
  `xschem descend_symbol` on an embedded symbol, with a move under way and nothing else
  edited, no longer stop at a question (they asked about the block that was put down).
- **Escape itself on the canvas with a move under way and a polygon begun** was as before
  this issue: the block was put down where the pointer was, not given up. Cured by issue
  2205: Escape gives the move up first and then closes and stores the polygon. The doors of
  this issue still DROP the polygon, as built here.
- **At a Quit, a move left under way in ANOTHER tab** is given up when that tab holds
  unsaved edits and is therefore asked about (measured: its block is back before its box).
  A tab with a move under way and no unsaved edit is not asked about by Quit, as before:
  xschem ends with no box and the file as saved.
- **A symbol, a text or a pin being placed and a paste in hand** (of a copy, or of a block
  that was cut) are not given up before the box, as before: a Cancel leaves them in hand,
  and the `Yes` gives them up before its save (issue 2028). Measured for a text being placed
  at Quit, at Ctrl-w's questions and at the way up: the same on both builds.
- **At File > `Open` in place and File > `Clear Schematic`, a Cancel no longer leaves a plain
  move in hand**: it is given up before `save file?`, like a live drag.
- **A script's way up** (`xschem go_back 0`, `xschem go_back 2`) asks nothing and gives
  nothing up, as before.
- **A move's bit with nothing selected** (a script parked the selection) is not given up:
  the old rule still stands behind the give-up for that state.
- **The sentence at Quit, the close button, Ctrl-w, an open and a clear is said before the
  box.** After a Cancel it still stands in the status line until the next click or the next
  thing the editor says; the Command window keeps it.
- **A shape begun together with a move or a copy is dropped at a save and at a netlist
  too.** The drop sits in the one function that gives a move up (`door_gives_up_in_hand()`,
  issue 2028's), so File > `Save`, Ctrl-s and a netlist in that state drop the rectangle,
  polygon or arc begun before they give the move up, and their sentence names the move only.
  Before, a polygon begun was closed and stored there and the block was saved where it hung.
  Fenced through `xschem give_up_under_way` (row P8); the keys themselves were not driven.

## Open

1. **The tab menu's `Close tab` and File > `Close schematic`** give the move up before
   their box, as Ctrl-w does in the same tab (built in the last pass of the item by the
   driver's ruling under the user's delegation; a confirm card of the receipt). The
   alternative: the rule of issue 1716 (the block is put down, the engine's box comes also
   when nothing else was edited, and its `Cancel` leaves the block put down).
2. **A block that was cut and taken up again, still on the pointer at Quit, the close
   button, Ctrl-w or the way up** is as it was: `Yes` saves the file without it, and at Quit
   the sentence that says so is in a window that is gone. The user's own answer for a save
   stands (issue 2028, Open 6: saved as cut). The alternative, built and measured in the
   repair pass of this item and taken out again because that answer covers it: at these
   doors the block is put back where it was cut from by taking the cut back, where it is
   sure that the cut is the last step (`Paste given up, as Escape does: the block you cut is
   back where it was`). It is kept as a patch (the receipt's repair pass names the file).
3. **The wording** of the sentences.
