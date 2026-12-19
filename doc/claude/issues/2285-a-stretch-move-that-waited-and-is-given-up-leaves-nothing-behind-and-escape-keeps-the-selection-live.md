# 2285 — A stretch move that waited and is given up leaves nothing behind, and Escape keeps the selection live

**STAMP:** `v1 claim=fixed tree=764c0bf5d stamped=2026-12-13 fix=taken open=0`

Item E, part 2, of the third batch of the twelfth round of the batch
`doc/claude/left_1915_batch/`: the root of issue 2262 (its Open 1; the open card O1 of the
item's repair pass), the closing reader's findings F1, F2 and F3 on it, and the finding F1
of item B that the driver handed to this part (Escape and the Delete key). The receipt is
`doc/claude/left_1915_batch/receipts/R14-E-fix.md`, `## Part 2`; the probes and their logs
are in `/home/analog/gbs15/R14/E2/`. Suite:
`tests/headless/test_stretch_wait_given_up_2285.tcl` (registered, both lists).

## What a user did and saw

A stretch move that WAITS for its click: with a device selected, Ctrl-m or Ctrl-Shift-M
(with `infix_interface` off, the setting of the Cadence keys), Alt-m, Edit > `Move objects
stretching attached wires` or Edit > `Move objects adding wires to connected pins`. At the
key the command takes the wires on the device's pins by an end (they are drawn selected and
counted in the status line) and waits for the click that picks the device up. Then the user
changes their mind: Escape. Measured on the code before this issue, with the Cadence keys
and with the other set:

1. **The wire ends stayed selected.** V1 clicked, Ctrl-m, Escape: three things selected (V1
   and the two wire ends), where one was clicked. The next move that should leave the wires
   where they are (Shift-M with the Cadence keys, `m` with the other set) dragged the two
   wire ends with V1.
2. **The move after it ran as a stretch move.** The command's mark of a move with wires
   stayed up, and a second press of the same key counted the wire ends the first press took
   as wires the user had selected: after the move the two wires were left selected, whole
   (the root of issue 2262).
3. **A copy or a move begun by its key was wired to its source.** RD clicked, Ctrl-Shift-M
   (or Alt-m, or Edit > `Move objects adding wires to connected pins`), Escape, then `c` and
   a click away: the copy was put down with wires drawn from RD's pins to its own (5 or 8
   wires on the bench where 3), with no word. The same for `m` and Shift-M, and with the
   stock settings after the key of a drawing command had taken the wait off (Edit > `Move
   objects adding wires to connected pins`, `r` and a click, `m`).
4. **The Delete key did nothing.** After the Escape V1 was drawn selected and the Delete
   key did not delete it until the next click.

And beside them:

5. **A block cut and pasted was wired where it was cut.** The same wait given up, then Edit
   > `Cut`, Ctrl-v and a click: 8 wires where 3.
6. **Escape left every selection dead, not only this one** (`escape_deselects` off, as
   shipped). A device clicked, Escape, the Delete key: nothing. The same after Escape in the
   middle of a selection rectangle: what the rectangle had taken stayed drawn selected, and
   the Delete key did nothing.

**Why.** Three things are raised at the KEY of such a command, before any move begins:
the wire ends (`select_attached_nets()`, `src/select.c`), the engine's mark of a move with
wires (`xctx->stretch_select`, raised by the same function) and, for the commands that
insert wires, a second mark (`xctx->connect_by_kissing`). Only the END and the ABORT of a
move that BEGAN took any of them down. A wait that was given up left all three. And
`abort_operation()` (`src/callback.c`, the road of Escape) ends with `ui_state = 0`, which
takes the window's selection bit down with the bits of whatever was in hand, while the
objects stay selected. Three doors ask that bit: the Delete key, the right-button menu's
`Delete selection`, and Ctrl-Shift-F (zoom to what is selected). Every other key and menu
entry asks the list of selected things and acted after Escape already.

## What it does now

**Where a stretch move that waits is given up, everything its command raised goes down.**
One function, `stretch_wait_given_up()` (`src/select.c`):

- the wires whose selection the command's grab changed get the state they had before it.
  `select_attached_nets()` keeps the record (each such wire by its id, with its state
  before and after). A wire the user had not selected goes out; a wire the user held by one
  end is held by that end again; a wire the user selected since is not touched. **What the
  user had selected is never taken out.**
- the stretch mark goes down with its snapshots, and the second mark goes down.

It is called at every place where a wait is given up:

| the way out of the wait | where |
|---|---|
| Escape; `u`; every door that gives a thing in hand up by Escape's road | the bottom of `abort_operation()` |
| the same key again, or another key or menu entry of a move or a copy | `leave_draw_for_move()`, before the command raises its own; the wait itself goes off there too |
| the key of a drawing command (rectangle, polygon, arc, circle, wire, line, snap wire) and a paste | the head of `leave_move_copy_for()` |
| a text, a symbol, a pin, a graph, an image or a paste taken in hand | `placement_creates()` (issue 2262) |
| the command `xschem unselect_all`, typed or given by a script (the last pass) | its arm in `xschem()` (`src/scheduler.c`), before it deselects; NOT the C function `unselect_all()`, which the engine calls on its own roads |
| anything else that ends the wait: the menu's zoom box, a rotation or a flip that waits for its click, a wire cut, a click on the empty sheet with nothing selected | the entry of `callback()` (`stretch_wait_watch()`): a mark that stands with no move under way and no wait standing is a leftover, and it goes down before the next key or click is carried out |

Nothing changes while a move or a copy is under way: their own put-down and give-up own
the marks.

**And after Escape what is shown selected is live.** `selection_stays_live()`
(`src/callback.c`) follows each `ui_state = 0` of `abort_operation()` and raises the
selection bit when something is selected. With `escape_deselects` on, Escape lets the
selection go as before and the Delete key finds nothing.

So, with `escape_deselects` off:

- V1 clicked, Ctrl-m, Escape: V1 alone is selected. The Delete key deletes it; the move
  that leaves the wires where they are takes V1 alone.
- RD clicked, Ctrl-Shift-M, Escape, `c` and a click: the copy is put down with no wire to
  RD. The same for the five commands, for `m` and Shift-M, for both devices tried, and with
  the stock settings after `r` and a click.
- The wait given up, Edit > `Cut`, Ctrl-v and a click: the block is put down with the
  wires of the same cut and paste with no wait before it. `merge_file()` is not changed
  for this; it has one new line for issue 2286, whose gate takes a wait off as well.
- A device clicked, Escape, the Delete key: the device is deleted. A selection rectangle,
  Escape with the button held, the button let go, the Delete key: what the rectangle had
  selected is deleted.

## What is as before

- A stretch move that is carried through: the wires follow, and the device is alone
  selected after it.
- A wait given up and asked again (Ctrl-m, Escape, Ctrl-m, a click, a click): the sheet is
  that of the stretch move asked once.
- What is selected after an Escape where no stretch command had been asked: the same
  objects (they are live now, see above).
- With `escape_deselects` on: Escape deselects.

## What changed beside it

- **A key or a menu entry of a move or a copy, pressed while a move or a copy still
  waits, gives the waiting one up and does what was asked last**, with no word (nothing
  was in progress), for a stretch move that waits and for a plain one (Edit > `Move
  objects`). Before:
  - the same key pressed twice (Ctrl-m, Ctrl-m, a click, a click) counted the first
    press's wire ends as the user's own selection, and after the move the two wires were
    left selected whole (the Limit "twice" of issue 2262). Now the device is alone
    selected after it, as after the key pressed once;
  - Ctrl-Shift-M followed at once by Shift-M (with the Cadence keys the move that leaves
    the wires where they are) inserted wires. Now it moves the device alone;
  - with the Cadence keys `m`, Shift-M and `c` begin at once when something is selected.
    Pressed while a move waited, they left the wait up, and the click that should put the
    block down began the move a second time: after Edit > `Move objects` and Shift-M the
    block was still on the pointer after its click; after `c` no copy was put down; and
    after Ctrl-m, Shift-M, a click, Escape and `u` the device stayed displaced with its
    wire bent, and `u` did not give the sheet back. Now each ends as the key alone.
- **A block cut and pasted while a stretch move still waits** (no Escape between) is put
  down by its click. Before, the click was taken by the wait and the block was not put
  down at all.
- **The first Escape of a wire or a line begun** (the wire goes, the command stays on)
  leaves the selection live as well: it runs its own `ui_state = 0`. This holds with
  `escape_deselects` on too, the one case where something changes with that setting: the
  first Escape of a wire never deselected, and what it leaves shown selected can now be
  deleted by the Delete key.
- **What acts after Escape now, exactly.** On the code before the batch two doors were
  dead after "a device clicked, Escape": the Delete key and the right-button menu's `Delete
  selection`. The second reader tried 59 doors (keys, the menu's commands, the right-button
  menu's entries); the other 57 acted after Escape as with no Escape before it. All 59 act
  now. And Ctrl-Shift-F, which is not among the 59, zooms to what is selected after Escape
  (before, the view stayed as it was). Rows B and Z; the table is in the receipt, `## Last
  pass (part 2)`.
- **`xschem unselect_all` typed while a stretch move waits** gives the wait up before it
  deselects. A move or a copy typed right after it, with no event of the drawing area
  between the lines, is then the one typed with no command before it; after Ctrl-Shift-M or
  Alt-m it inserted wires before. Rows T and L4.
- **The plain move after a wait that was given up** is the same in the session and in its
  replay (the Limit of issue 2245).

## Rows

`tests/headless/test_stretch_wait_given_up_2285.tcl`: O (the four things a wait that was
given up left), O3 (a copy or a move by its key after each of the five commands, against the
same key with no command before it), W (the other ways out: `u`, another command, a drawing
key with the stock settings, the selection let go by a script), W2 (a key that begins its
move at once while a move waits, plain or stretch), B (Escape and the Delete key: both
sets of keys, `escape_deselects` off and on; `m`, `r`, Escape, the Delete key), C (a block
cut and pasted, with and without the Escape), U (the user's own selection stays), U2 (a
wire held by ONE end before the command is held by that end again after the give-up,
against the same hold with no command), Z (Ctrl-Shift-F after Escape zooms to what is
selected), T (lines typed with no event between them after a command that waits: `xschem
unselect_all`, a `xschem select`, a move or a copy with a distance; and the command with
no wait standing), X (`u`
and `U` after the Delete key, one level down, `fluid_editing` off, the undo in memory), N
(what is as before), L (under `--logdir`: the session's lines given again; L4 types the
three lines of T in the Command window, L5 holds the line `xschem unselect_all` writes). Which rows are
red on the code before, and how each was seen so, is in the receipt.

## Limits

- **A wait of another shape is not known to the watch.** `stretch_wait_watch()` takes a
  mark for a leftover when no move is under way and no wait of a move or a copy stands
  (`MENUSTART` with `MENUSTARTMOVE` or `MENUSTARTCOPY`). Every command of today waits that
  way. A new command that raises a mark and waits another way would lose it at the next
  event (`doc/claude/WIRING.md`, landmine 21, says what such a command owes).
- **A script that gives the form with a distance** (`xschem move_objects dx dy`) while a
  stretch command waits is the waiting move's own carrying out (issue 2245) and reads the
  marks; nothing is given up there. A script that raises a mark and then gives lines that
  are no events (no key, no click) keeps the mark until an event comes; the command `xschem
  unselect_all` is the one line that gives the wait up itself.
- **A typed `xschem select ...` alone under a wait is not a give-up** (not built): the wait
  stands, and a move typed with a distance after it is the waiting move's own carrying out,
  with the wires its command asked for.
- **A selection rectangle given up by Escape, then the Delete key, in a replay.** In this
  tree no selection rectangle writes a line in the session log (issue 2251, another item's,
  builds it). The session deletes what the rectangle had taken, since the selection is live;
  its log holds `xschem delete` alone and its replay deletes nothing. Not repaired here: the
  row belongs to the join of the two items.
- **A stretch move asked by a line typed in the Command window, then a key.** `xschem
  move_objects stretch` typed is a line of the session log. If a key of a move follows
  (`m`), the session gives the typed wait up at the key. The replay has the typed line
  and then the move's line with its distance, which carries the waiting move out (issue
  2245) and takes the wires a second time: what is selected after it may differ between
  the session and its replay. Read in the code, not measured.
- **Not looked at on the user's screen.** The rows read what is selected. The second
  reader's pictures on a private display show the wire ends losing the selection colour at
  the Escape; the user's own eyes on their own screen are still owed.
- **The other set's `m` with `enable_stretch` and nothing selected** still raises the
  stretch mark and then picks an object up without its wires (older; `doc/claude/WIRING.md`,
  section 2.1). The move begins, so its END takes the mark down. *Since issue 2357
  (`doc/claude/issues/2357-a-waiting-move-takes-the-wires-of-its-pick.md`) that click
  takes the wires of what it picks, and the move is asked like every move with its wires.*
