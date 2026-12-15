# 2326 — The cleanup after a move leaves a wire that was drawn from a pin to a free end; the sentence about a removed wire is said once

**STAMP:** `v1 claim=fixed tree=ee873322f stamped=2026-12-15 fix=taken open=3`

Item B, part 2, of the fourth batch of the twelfth round of the batch
`doc/claude/left_1915_batch/`. It comes from a look of this batch (look LA, findings F1 and
F2: `/home/analog/gbs15/driver/look15_LA.md`). Built under the user's standing delegation;
open for the user on the decisions page (the page's card
`a-free-end-that-was-free-before-a-drag-stays`), which the user has not answered.
The receipt is `doc/claude/left_1915_batch/receipts/R15-B-fix.md`; the probes and their logs
are in `/home/analog/gbs15/R15/B/p2/`. Suite:
`tests/headless/test_free_end_stays_when_its_device_is_dragged_2326.tcl` (registered, both
lists). Part 1 of the item is issue 2304 (a drag that ends where it began).

**What is cured is one step of a move, the cleanup after it
(`remove_move_orphan_wires()`).** Another step of the END can still take such a wire, and
says nothing: the first of the Limits, with its steps.

## What a user did and saw

A wire is drawn from a device's pin to nowhere: its far end hangs free. A net label, or a
second wire, stands at that pin too. The device is moved, with a move that takes the wires
on its pins along (the Cadence keys: the plain drag, and the key `m` and a click). Measured
on the code before this issue:

1. **The drawn wire was removed.** In the user's form (the workarea's settings, a copy of
   the bench `tb_bandgap`): the block `x1` has the net label `VBG` on its right pin
   (600,-500); a wire drawn from that pin to a free end at 700,-500; `x1` dragged 20 to the
   right. After it a wire runs from the label to the pin (600 to 620) and nothing from 620
   to 700: 80 units of drawn wire gone. The same by `m` and a click.
2. **It is not the label.** With no label and a second wire on the pin (the suite's shapes,
   a resistor): dragged toward the drawn wire, away from it, or both ways at once, the
   drawn wire went; with two wires drawn from the pin to nowhere, one of the two went,
   whichever way the device was dragged but one. With fluid editing off the part beyond the
   pin's new place went; with autotrim off the wire went where a second wire stood at the
   pin (with only a label there it stayed).
3. **It was said, but not where a designer looks, and too often.** The Command window was
   told `auto-removed 1 redundant wire after move` three times for one drag of two grid
   steps, once for a drag that removed nothing in the end (20 right and 20 down in one
   drag), and three or four times for a drag out and back, after which every wire was
   where it had been. Nothing was said in the status line.
4. `u` brought the wire back, `U` took it again. The netlist was the same before and after
   (the look compared it): what went was drawn wire that connects nothing.

What was right already and stays: a wire alone at the pin (no label, no second wire), a
wire whose far end is on a pin or on a corner of another wire, a drag away from a wire
beside a label.

**Why.** After a move that takes wires along, `remove_move_orphan_wires()` (`src/move.c`)
removes a stub the move left hanging on a moved pin: a wire with exactly one free end,
whose free end was an end of a wire the move grabbed, whose other end is on a moved pin,
where another wire serves that pin (of the same net name, if the net is named). A wire the
user drew from the pin to nowhere has every one of those marks as soon as a label's link or
a second wire stands at the pin. The pass could not tell it from a stub the move had made:
the free end it read was the user's own free end of before the drag. And the pass said its
sentence itself, each time it ran: at every live step of a fluid drag (what it removes
there is rolled back at the next step) and at the end.

## What it does now

- **The cleanup after a move leaves a wire whose far end was free before the press.** Where
  the press notes the ends of the wires it takes (`select_attached_nets()`, `src/select.c`),
  it also notes which of them hang free at that moment: on no pin of any device and on no
  other wire, the two tests the pass makes after the move, with the same tolerance.
  `remove_move_orphan_wires()` leaves a wire whose free end is one of those. After the drag
  of the bench above (two grid steps to the right, along the wire) the wire runs from the
  label to the pin's new place and on to its free end (600 to 620, 620 to 700); the same
  by `m` and a click. In the suite's shapes (a resistor) copper joins the pin to the free
  end also with fluid editing off, with autotrim off, for a second wire in place of the
  label, for two drawn wires at one pin, and for a drag to the right and down at once.
  This is the pass's rule, not a promise for every move: where the END ends on its last
  route the wire can still go (the first Limit).
- **What a move really leaves behind is still removed.** A wire from the moved pin whose
  far end stood on other copper before the move, and is left free by it, is a stub of the
  move and goes as before (the suite's shape: its far end stands on the inside of a second
  wire that the user selected with the device and that moves away with it; autotrim off).
- **The sentence is said once, when the move is made.** The pass says nothing; it answers
  how many wires it removed. The END of `move_objects()` says
  `auto-removed N redundant wire(s) after move` once, with the count of the result that is
  kept, where the move is accepted. Nothing is said at a live step, for a drag out and
  back, for a move that is refused, or for a drag that removed nothing in the end. The
  count is the pass's own: a wire that another step of the END takes is not in it and is
  not said (the first Limit).
- `u` gives the wires of before the move, `U` those of after it; after a drag nothing is
  selected and the Delete key takes nothing; after `m` and a click the device alone is
  selected, the Delete key takes it and no copper; the two lines the drag writes to the
  session log (`xschem select_at`, `xschem move_objects 20 0 ...`), given again in a fresh
  xschem, end as the session did, wire for wire.

**The choices built, where the card does not spell them out.**

1. The note is the PRESS's. Between the two legs of a move that goes both ways at once the
   wires are grabbed anew on a half-moved sheet; the note is carried over that regrab as it
   is, not taken again (taken again it would say what was free in the middle of the move).
2. Every end of every wire the grab leaves marked is tested (the wires it takes by an end
   and the wires the user had selected), not only the far ends of the wires on the pins.
3. The free ends stand in the grab's own list of points, behind them, counted by one new
   field (`stretch_grabbed_nfree`): the list is freed where it always was.
4. The sentence keeps its words, its place (the Command window) and its condition (a
   display). It names the count of the move that was made: over both legs of a move both
   ways at once, and of the attempt that is kept where the move is tried again.
5. The pass still runs at the live steps (the picture of the drag is the result's).

## Rows

`tests/headless/test_free_end_stays_when_its_device_is_dragged_2326.tcl`: F (the wire
stays: a label, a second wire, two wires; toward, away, across, both ways; by the drag and
by `m`; and what is as before), N (fluid editing off, autotrim off), K (one key further on:
the Delete key, `u`, `U`, `q`, a second and a third drag), X (one level down, the undo in
memory), S (what the pass still removes, and the fixture of the pass's own older suite), R
(a move both ways at once that the END makes three times over: a connector with pins one
grid pitch apart and a wire on each, placed in memory; the routes the END made are read off
its trace), P (the sentence, with a display), L (the session log given again in a fresh
xschem, with `--logdir`). Row R1 is red on a build whose grab between the two legs does not
carry the press's note; rows R2 and R3 (with a display) are red on a build whose count is
carried from one route of the END into the next.
`tests/headless/wireedit/test_wireedit_09_orphan_stub.tcl` (in no list of the regression)
asserted that a stub drawn BEFORE its move is removed; its rows are turned, with the reason
in the suite: the stub's free end was free before the move, so it stays. The same for rows
K4 and K10 of `tests/headless/test_move_rail_tail_1825.tcl` (registered): issue 1825 had
kept, as it found it, that a loose wire on the pin of a dragged device, not selected
itself, goes; that wire was drawn before the move, so it stays now, and issue 1825's line
says so.

## Limits

- **Where the END of a move ends on its last route, the drawn wire can still go, and
  nothing is said.** Older than this issue: the sheets are the same, wire for wire, on the
  code before it. Measured with a real pointer (the X server's own presses and motions on a
  private display, 1920x1080), the user's start line and a copy of the user's settings, on
  a copy of the bench `tb_bandgap`: the block `x1`, whose left pins stand one grid pitch
  (20) apart with a wire on each, the net label `VBG` on its right pin (600,-500).
  1. A wire drawn from that pin to the right, 600,-500 to 700,-500. Press on `x1`, drag it
     two grid steps DOWN, let go. The wire 600..700 is gone. In its place: a loose piece
     700,-500 to 700,-480, on nothing, and at the pin a small closed loop (600,-500 to
     600,-480, 600,-500 to 610,-500, 610,-500 to 610,-480, 600,-480 to 610,-480). No copper
     joins the pin to 700,-500. The Command window gains nothing. `u` brings the wire back.
  2. A wire drawn DOWN from that pin, 600,-500 to 600,-420. `x1` dragged two grid steps
     down, toward it (or the key `m` and a click): the wire is gone whole, the same loop
     stands at the pin, the Command window gains nothing. Dragged up, it stays.

  Why: a move of one pin pitch along the row of the block's pins puts its pins on the rows
  of their neighbours' wires. The END's first two routes change what is connected and are
  taken back; the third, the rigid relay, is kept with the drawn wire still there; in the
  steps that follow it and reshape the relay's wires (`fluid_manhattanize_relay_diagonals()`
  and what it calls) the run to the free end is lost. The trace has no line for the
  removal: the place is known, the statement is not. The cleanup pass removes nothing in
  the route that is kept, so the note of the press is never asked and the END has no count
  to say. On the code before this issue step 2 said the sentence (at the live steps); now
  neither step says anything.
  Seen also, in a sweep of `tb_bandgap`, `bandgap_opamp` and `test_comparator` through the
  window's events: on `R5` of `bandgap_opamp` (its third pin, the wire up; dragged across,
  and both ways at once), on `x1` with the wire drawn INTO the block's body from a left
  pin and the block moved both ways at once (there the pass itself removes one wire and the
  END says so once), and
  after a flip in the middle of the drag (Shift-F), on transistors, pass gates, the block,
  labels and pins of those benches. The same sheets as before this issue in every one. Not
  cured here: the road is a card of its own, to be measured first.
- **A wire with a free end that only the second leg of a move both ways at once takes is
  still removed**, and said once with the right count; the same on the code before. The
  steps (the suite's resistor, the user's settings, the window's events): R9 with its
  upper pin at 2000,270; a wire from the pin 80 to the right; a second wire from the INSIDE
  of that wire, at 2020,270, straight up to a free end at 2020,200. R9 dragged 20 to the
  right and 20 down in one drag: the upright wire is gone (the first wire is whole,
  2000..2080, and a new piece 2020,270 to 2020,290 joins the pin to it), and the Command
  window says `auto-removed 1 redundant wire after move` once. The same with the first
  wire in two pieces that meet the upright wire at 2020,270, as drawing by hand with
  autotrim on leaves it. Why: the note is the press's, and the press did not take the
  upright wire; the first leg puts the pin on its end, the grab between the legs takes it,
  and the pass finds a free end it has no note of. Not built: a note of every free end of
  the sheet at the press would cost time at every press on a large sheet.
- **`stretch_grabbed_nfree` is not reset where the list is freed.** Every place that frees
  `stretch_grabbed_xy` sets the pointer to NULL and `stretch_grabbed_n` to 0 and leaves this
  count as it was. It is read in two places, each behind a test that the list is there: the
  pass behind a hit of `coord_was_grabbed()` (which finds nothing in an empty list), and the
  grab between the two legs in `select_attached_nets()` behind its test of the pointer. A
  new reader keeps that order, or resets the count at the frees.
- **The sentence is as before in what it says and where.** One line in the Command window,
  with a display only; it names neither the wire nor `u`, and the status line says
  nothing. With no display nothing is said (and nothing was).
- **A stub whose free end stood on a moving PIN before the move**: no gesture was found
  that leaves one (the grab takes every wire end on a moving pin, by the same tolerance the
  pass reads, or leaves it only beside another wire end). The note calls such an end not
  free, so the pass would remove the stub as before; no row drives it.
- **The stub the pass still removes was driven with autotrim off only.** With autotrim on,
  a wire that ends on the inside of another cuts that wire there when it is drawn, and the
  shape cannot be made.
- **A move that is tried again** carries the count with the result it keeps (rows R2 and
  R3: a route that was taken back had removed a wire, the result that is kept had not, and
  nothing is said). No row has a result that is KEPT after a second or third route and has
  lost a wire to the pass: no gesture was found that makes one.
- **A device dragged by the length of the drawn wire or more** (its pin reaches the free
  end, or passes it; a real pointer on the bench above, dragged 100 and 120 to the right):
  no copper is missing and nothing is said. On the code before this issue the sentence was
  said there, though nothing was missing.
- Driven with a real pointer on the bench above only; the suite's rows go through the
  window's events. Not driven: a bus, a symbol sheet, a text dragged alone, a second window
  or tab, the user's own screen, Xwayland, a hand (the receipt lists each door).

## Open

1. Whether the sentence should also be said where a designer looks (the status line), name
   the wire's two ends and say that `u` brings it back: the look's other cure, not chosen
   and not built.
2. Whether the pass is still wanted at all: on copies of sheets of the workarea, every
   device moved as loaded, the sentence was said for none
   (`/home/analog/gbs15/driver/verify15_B1.md`); with a wire drawn from a pin to a free end
   on every device of `tb_bandgap`, `bandgap_opamp` and `test_comparator`, the pass still
   removed a wire, and said so, only for
   the wire drawn into the block's own body and after a flip in the middle of a drag
   (`/home/analog/gbs15/driver/verify15_B2.md`); and the only stub it still removes in the
   suite was made with autotrim off.
3. The road of the first Limit (the END's last route takes a drawn wire and says nothing):
   whether the run is kept there, or at the least the sentence said, once, with its count.
   Not built here.
