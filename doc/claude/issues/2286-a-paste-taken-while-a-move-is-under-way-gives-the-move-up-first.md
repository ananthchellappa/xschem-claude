# 2286 — A paste taken while a move is under way gives the move up first

**STAMP:** `v1 claim=fixed tree=764c0bf5d stamped=2026-12-13 fix=taken open=0`

Item E, part 2, of the third batch of the twelfth round of the batch
`doc/claude/left_1915_batch/`: the finding P7 of the item's repair pass, measured by its
closing reader and handed to this part by the driver. The sibling of issue 2259 (a drawing
command gives a move or a copy under way up first) at the door of a paste. The receipt is
`doc/claude/left_1915_batch/receipts/R14-E-fix.md`, `## Part 2`; the probes and their logs
are in `/home/analog/gbs15/R14/E2/`. Suite:
`tests/headless/test_paste_gives_up_a_move_2286.tcl` (registered, both lists).

## What a user did and saw

RD clicked, Ctrl-c. R1 clicked, Ctrl-m and a click on R1: the stretch move is under way, R1
hangs on the pointer and its wire follows. The pointer moved 60 right and 40 down. Then
Ctrl-v, the pointer moved, a click that puts the copy down, Escape, `u`, `u`. Measured on
the code before this issue, with the settings of the Cadence keys:

| after | devices | R1 | wires | selected | title |
|---|---|---|---|---|---|
| as loaded | 12 | 200 0 | 3: `0,-100,0,-30` `0,30,0,100` `200,-100,200,-30` | nothing | clean |
| the stretch move under way | 12 | 260 40 | 4: `200,-100,260,-100` `260,-100,260,10` in the place of `200,-100,200,-30` | R1 | clean |
| Ctrl-v, the pointer moved | 13 | 260 40 | the same 4 | the copy RD1 | clean |
| the click, Escape | 13 | 260 40 | the same 4 | RD1 | `*` |
| `u` | 12 | 260 40 | the same 4 | nothing | `*` |
| `u` again | 12 | 260 40 | the same 4 | nothing | `*` |

- **R1 stayed where the pointer had it when Ctrl-v was pressed**, at a place no click put
  it, with its upper wire bent in two pieces. The move was neither put down nor given up.
- **No `u` gave the bench back.** The move left no undo step of its own, and the paste's
  step held the sheet as the move had it at that moment.
- With the other set of keys and with the stock settings the same, with one diagonal wire
  `200,-100,260,10` in the place of the two pieces.
- The same from every other door of a paste (see the list below). For a move begun by
  the key `m` the same at Ctrl-v, after the put-down and after one `u`; there a second
  `u` gave the bench back.

**Why.** `merge_file()` (`src/paste.c`), the one function every paste and every merge goes
through, lets go of the selection before it brings the copy (`unselect_all(1)`), and that
takes the move's bit down with everything else. A move is ended only by its END (the
put-down) or its ABORT (the give-up); a deselect in the middle leaves the half-made move
on the sheet (`doc/claude/WIRING.md`, section 3). The function already gave up a wire, a
line or a shape begun, a symbol, a text or a pin being placed and a paste already in hand
before that line. A move or a copy under way was the one thing in hand it did not look at.

## What it does now

The paste gives the move up first, as the key of a drawing command does since issue 2259:
`merge_file()` calls `leave_move_copy_for()` (`src/callback.c`) after its other teardowns
and before the paste's own undo step. The move is given up by its own give-up (the road of
Escape): R1 is back at its place, its wire as loaded, no undo step, no `*` that was not
there. One sentence says so, in the status line (held until the next click) and in the
Command window:

    Paste: move given up, as Escape does

Then the copy comes on the pointer, alone selected. The click puts it down; `u` takes the
copy and the bench is as loaded; `U` puts the copy back.

**A copy under way** (the key `c`: a copy of the selection hangs on the pointer) is given
up the same way, with `Paste: copy given up, as Escape does`: nothing of it is on the
sheet, and the pasted copy comes in hand. This is the rule of issue 2259 too (a drawing
command gives a copy under way up as it gives a move up), so that `m` and `c` answer a
paste alike. Before, the copy under way vanished without a word at Ctrl-v (it changes
nothing on the sheet until it is put down), so only the sentence is new there.

**A stretch move that only WAITS for its click** (Ctrl-m pressed and no click yet) goes
off at the paste's door with no word, with everything its command raised (issue 2285):
nothing was in progress.

**The doors of a paste**, all of which reach `merge_file()` and so the one gate:

- Ctrl-v;
- Edit > `Paste` and the toolbar's button (`xschem paste`);
- the right-button menu's entry `Paste` (the right button raises the menu with a block on
  the pointer too);
- a file merged: File > `Merge` and its key `b` (`xschem merge`, with the file chosen in
  its dialog; a dialog that is cancelled gives nothing up), and `xschem merge <file>`.
  The sentence there is `Merge: move given up, as Escape does`;
- the entries that make pins or labels and hand them over as a paste: `Create symbol
  pins from selected schematic pins` (`schpins_to_sympins`, which calls `xschem paste`),
  and `Create pins from highlight nets`, `Create labels from highlight nets` and `Create
  labels from highlight nets with 'i' prefix` (`xschem print_hilight_net`: the procedures
  `create_pins`, `add_lab_no_prefix` and `add_lab_prefix` call `xschem merge` with a file
  they wrote);
- the line a session log gives again, `xschem paste dx dy`: it puts the copy down in one
  step, and gives a move under way up first as well.

A selection sent from another xschem window arrives through the same function, but only
into a window where nothing is selected, and a move under way always has its selection:
that door cannot meet a move.

The session log holds no line of the move that was given up (it never ended), the copy's
line and the put-down's; given again through the replay door it ends on the session's
sheet.

## Rows

`tests/headless/test_paste_gives_up_a_move_2286.tcl`: P (the steps above, read at the
door, after the put-down, after `u` and after a second `u`), M (a move begun by `m`; the
other set of keys; the stock settings with `infix_interface` off and on; `fluid_editing`
off), Y (a copy under way), D (Edit > `Paste`, the right-button menu's `Paste`, a file merged, the replay's
line), B (one level down, in a block whose device has a wire on each pin), C (the undo in
memory), Q (controls: a move that only waits, nothing under way, a paste already in hand),
K (one key further: the Delete key after the put-down; `u` then `U`), H (a drag with the
button still held, Ctrl-v, the release: pinned, never red; Limits), L (under `--logdir`:
the session's lines given again). Which rows are red on the code before, and how each was
seen so, is in the receipt.

## Limits

- **A paste taken during a DRAG with the button still held is put down at the button's
  release, with no click.** The door gives the drag up as it gives up a move begun by a key
  (the device is back, the sentence is said). The copy that comes in hand is a move of its
  own, and `handle_button_release()` (`src/callback.c`) ends it as it ends a drag, because
  the drag's flag (`drag_elements`) still stands: the copy is put down where the pointer is.
  Measured on the landed code, off screen, on 14 December: a device dragged and Ctrl-v with
  the pointer still and with the pointer moved on; the end of a wire dragged with one wire
  in the clipboard. In each the thing that was dragged is back as it was, the copy is whole,
  and one `u` takes it back. Rows H pin it. Not built: the copy waiting for a click. That
  needs the flag cleared at the door AND a guard in `handle_motion_notify()`, whose
  selection-box arm starts on a motion with the button held and no drag flagged (read, not
  measured: the box's start would take the selection off the copy in hand).
- **A form with a distance given while a move is under way is not gated**, except the
  paste's (`xschem paste dx dy` goes through the same function as Ctrl-v and is gated with
  it): `xschem rect x1 y1 x2 y2` or `xschem instance ...` given by a script while a block
  hangs on the pointer still stores into the sheet of the live move (issue 2259, Limits;
  the receipt of part 1, F4). No key, menu entry or toolbar button makes that state.
- **The right-button menu itself was not driven** by a real pointer: the row answers the
  menu with a stand-in that returns the entry's number, as the rows of issue 2259 do.
- **The entries that make pins or labels** (the fifth door above) were not driven: they
  are the verbs `xschem paste` and `xschem merge <file>`, which have their rows.
- **Where the sentence is read.** In the status line and in the Command window. The steps
  were typed in the user's form at 1920x1080 (the builder) and at 1366x768 (the second
  reader). At 768 lines the window's saved size in the copied settings is taller than the
  screen and the status line is below the screen's edge, before the change as after it:
  there the look shows the device going back, and the sentence is read in the Command
  window. Nothing is built for it.
- The paste's sentence replaces nothing: where a paste was already in hand, the older
  sentence `Paste: pending paste abandoned` is said as before, and no second one.
