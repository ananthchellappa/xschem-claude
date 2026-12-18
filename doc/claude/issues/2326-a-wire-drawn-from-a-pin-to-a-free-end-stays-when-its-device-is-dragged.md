# 2326 — The cleanup after a move, and the steps after the END's last route, leave a wire that was drawn from a pin to a free end; the sentence about a removed wire is said once

**STAMP:** `v1 claim=fixed tree=4a341bf48 stamped=2026-12-18 fix=taken open=3`

Item B, part 2, of the fourth batch of the twelfth round of the batch
`doc/claude/left_1915_batch/`. It comes from a look of this batch (look LA, findings F1 and
F2: `/home/analog/gbs15/driver/look15_LA.md`). Built under the user's standing delegation;
open for the user on the decisions page (the page's card
`a-free-end-that-was-free-before-a-drag-stays`), which the user has not answered.
The receipt is `doc/claude/left_1915_batch/receipts/R15-B-fix.md`; the probes and their logs
are in `/home/analog/gbs15/R15/B/p2/`. Suite:
`tests/headless/test_free_end_stays_when_its_device_is_dragged_2326.tcl` (registered, both
lists). Part 1 of the item is issue 2304 (a drag that ends where it began).

**Two steps of a move are cured.** First the cleanup after it
(`remove_move_orphan_wires()`). Then, in a further part of the same item (18 December; a
choice taken under the user's standing delegation, open for the user on the decisions
page; probes and logs in `/home/analog/gbs15/R15/B/p3b/`), the steps that follow the END's
last route, which took such a wire and said nothing: "Where the END ends on its last
route" below. What still takes such a wire is in the Limits.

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
  This is the pass's rule; the END's last route has a rule of its own (the next point).
- **Where the END ends on its last route, the steps after it leave the wire too.** A device
  whose pins stand one grid pitch apart with a wire on each, moved by that pitch along the
  row of its pins (or by two or three of them), lands every pin on the row of another
  pin's wire. The END's first two
  routes change what is connected and are taken back; the third, the rigid relay, is kept,
  and `fluid_manhattanize_relay_diagonals()` (`src/move.c`) then tidies its wires. That
  step lost the drawn wire at one of three lines, each behind a test that asks only which
  pins are connected and so cannot see a wire that ends on nothing:
  1. the wire, by then a slanted wire from the moved pin to its own free end, was laid
     anew to the closest other copper of the pin's net (the re-anchor, phase 1 of that
     function): the wire was gone whole;
  2. where the pin's net runs along or under the moved box (a label's lead along the side
     of the box is enough), the pin's "feed" is laid anew to the nearest place outside the
     box (`fluid_reroute_body_crossing_feeds()`); the feed was the FIRST wire at the pin,
     and a wire the user drew comes before the lead that the move adds for a label on the
     pin. So the drawn wire was laid anew to the label's place: its free end gone, or its
     second leg left on nothing, and the new route closed a small loop with the lead;
  3. once 2 leaves the wire alone, a leg of it that lies under the moved box was deleted as
     copper the net no longer needs (`fluid_delete_body_crossing_copper()`).

  All three now ask whether the wire belongs to a run the user left free
  (`fluid_run_is_users_free()`: all the copper that hangs on the pin by that wire; it may
  bend and branch, it does not come back to the pin, no pin of any device stands on it,
  and each of its ends that stands on nothing was a free end when the move began: nothing
  but its own wire stood where it stands, or, for a wire that was selected with the device
  and went with it, nothing but its own wire stood where the move took that end from).
  The pins are asked along each wire as it lies after the relay: a wire label that stood
  on the inside of the wire as it was drawn is not on the slanted wire that the relay
  makes of it, so a drawn wire with such a label is kept as well, and the label is on it
  afterwards (measured where the wire leaves the pin ACROSS the drag; a wire with such a
  label that runs ALONG the drag still goes, unsaid, and its label is carried to the pin,
  as before this part). Such a run is not re-anchored (the next phase lays it at right angles from
  the pin to its free end); it is not the pin's feed unless the place it would be laid to
  is its own end or corner (then it keeps its end, as before); and no wire of it is
  deleted. On the bench of the first Limit's two cases: the wire drawn to the right, the
  block dragged two grid steps down, runs from the pin's new place 80 to the right and 20
  up to its free end, and the lead from the label goes round the box's corner; the wire
  drawn down, the block dragged two grid steps down along it, is 20 shorter and ends where
  it ended. No loose piece, no loop, and nothing is said, because nothing is removed.
  The same where the drawn wire was selected together with the block (a click on the
  block, a Shift-click on the wire) and so goes with it: dragged two or four grid steps
  down, or moved by `m`, the wire runs from the pin to its free end, both where the move
  took them. Before, the question did not know that end (it stands where nothing stood
  when the move began), and the wire was laid anew to the label's place and gone.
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
  not said (the Limits name what is known of that).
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
carried from one route of the END into the next. Group D (the further part) has a block
of the suite's own, written into the scratch folder: five pins 20 apart on its left side
with a wire each, one pin on its right side with a net label and the drawn wire. Dragged by
the pitch of its pins: the wire along the box's side (by the drag and by `m`), to the
right, to the left, bent, up from the uppermost left pin and down from the lowest (both
ways at once), each read for copper from the pin to the free end, a wire left on nothing, a
closed loop, the sentence, `u` in one step and `U`; which wire the END lays anew, read off
its trace; two drawn wires and no label at the pin; a wire with a branch; other distances
(40 and 60 down, 20 and 40 up); the wire picked together with the block by a click and a
Shift-click (20 and 40 down, by `m`, both ways at once; a wire straight down, of two legs,
with a branch, 20 down and up; with its far end on the inside of another wire, autotrim
off), read also for the nets of the block's pins; a wire label on the inside of the drawn
wire; one key further
on (a second drag, a click on the wire, the Delete key, `u`); and what is as before (the
wire alone at the pin, the label's lead with no wire beside it, a wire whose own free end
is the nearest place outside the box, copper of the pin's net that the box lands on, a
ring of wires at the pin). Row L2 gives the drag's two lines again in a fresh xschem
(`--logdir`), row L3 the three lines of the drag with the wire picked (a click, a
Shift-click, the move). Each of the three lines above has a row that is red on a build
without it, and so has each test the new function makes but two (the receipt names the
rows, and the two tests of the picked wire's mark that no row holds).
`tests/headless/wireedit/test_wireedit_09_orphan_stub.tcl` (in no list of the regression)
asserted that a stub drawn BEFORE its move is removed; its rows are turned, with the reason
in the suite: the stub's free end was free before the move, so it stays. The same for rows
K4 and K10 of `tests/headless/test_move_rail_tail_1825.tcl` (registered): issue 1825 had
kept, as it found it, that a loose wire on the pin of a dragged device, not selected
itself, goes; that wire was drawn before the move, so it stays now, and issue 1825's line
says so.

## Limits

- **What still takes a wire drawn to a free end, or leaves it in a new place.** The road
  of this Limit as it stood (the END's last route takes the wire and nothing is said) is
  cured above; it had been measured with a real pointer on a copy of the bench `tb_bandgap`
  (the block `x1`, its left pins one grid pitch apart with a wire each, the net label `VBG`
  on its right pin 600,-500; a wire drawn from that pin to the right or straight down; `x1`
  dragged two grid steps down), and the same two cases were driven again with a real
  pointer after the cure. What is left, by the same sweep as before (a wire drawn in memory
  from every pin of every device of copies of `tb_bandgap`, `bandgap_opamp` and
  `test_comparator`, in four directions, each with seven gestures through the window's
  events; the receipt has the counts):
  1. **A flip in the middle of the drag** (Shift-F with the button held): no copper joins
     the pin to the free end afterwards in a part of those trials, and nothing is said in
     any of them. The three lines cured above took most of the trials that lost the wire
     before. What is left was read whole, one trial of each kind with the END's trace, and
     it is three roads, none of them the question above:
     - the block of `tb_bandgap` with the wire drawn into its own body: the flip puts the
       pin on the other side of the box and the drawn wire's end with it, so that the wire
       lies ON the pin's own feed from its label and is one wire with it (the trim's merge)
       before the last route's steps ask anything; the feed is then laid anew. There is no
       run left to ask about. Slanted wires are left;
     - a pin symbol flipped about the pointer lands exactly on the drawn wire's own free
       end: the wire has no length then and goes;
     - a net label flipped: the label is held on its net, and of the drawn wire a piece is
       left with both ends on nothing (point 4 below).

     In three more flip trials (a `not` gate each) the sheet holds one wire more than on
     the code before: a piece of 10 that the delete took and that is now kept as a wire of
     the drawn run. It hangs on a slanted wire that both builds leave there and touches no
     pin and no other net. Not built here: saying the removal would take a count at the
     trim's merge and at the feed's re-route for a wire that `u` brings back. Where a flip
     changes the NETS it belongs to issue 2352 (the next point), and is refused since.
  2. **A wire drawn INTO the block's own body from one of its left pins, the block moved by
     the pitch of its pins**, so that a neighbouring pin lands on that wire. Moved both
     ways at once: no route of the END leaves what is connected as it was, the result it
     keeps as its last resort has one wire less, and the END says so once (`auto-removed 1
     redundant wire after move`). Moved straight down, across the wire: copper still joins
     the pin to the wire's free end, a slanted wire is left, and nothing is said. **In both
     the nets are not those of before the move**: on the bench, pins of the block are on
     the nets of their neighbours' labels afterwards, and nothing says so (the sentence,
     where it is said, names a removed wire only). The same sheets on the code before the
     cure. A move that changes what is connected and says nothing is older than this issue
     and needs no drawn wire (the bench's block with nothing drawn, dragged by the pitch of
     its pins twice, ends the same way): it is issue 2352. **Since issue 2352 both moves of
     this point are refused** (the sheet left as it was, the sentence `move refused: ...`),
     and so is every move whose result would leave a pin on another net than before; rows
     R3, D12, D18 and D20 of this issue's suite hold the refusal, and row D15 is made with
     60 down, where the move is made.
  3. **A drawn wire can now lie under the moved box**: where the block is moved onto the
     wire's free end, the wire is kept and nothing says that it lies under the block.
  4. **A net label pressed and dragged** is held on its net; a wire drawn from the label's
     pin stays whole where it was and the label's pin is no longer on its end. No wire is
     removed; finding F3 of `/home/analog/gbs15/driver/verify15_B2.md`.
  5. The three lines were found with one shape, a straight wire from a pin (the suite adds
     a bent one and two at one pin). Other steps of the END that delete a wire or lay one
     anew behind a test of which pins are connected were not read for the same fault.
  6. **A ring of wires at the pin** (it leaves the pin and comes back to it; no free end)
     is still taken for copper of the net when the block is dragged by the pitch of its
     pins: its first wire is laid anew to the label, the rest is removed, a small loop of
     the lead and the new route is left, and nothing is said. Older than this issue, the
     same before and after the cure; row D17 holds it as it is. Not built: it is no wire
     drawn to a free end, and keeping it needs the test in the delete to know which moved
     pin a wire hangs on.
  7. Copper of a net that is named only by a wire's own `lab` (no label symbol on it) and
     ends free cannot be told from a run the user left free: it is left alone too. Not
     driven.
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
3. A flip in the middle of a drag (the first Limit, point 1): whether the wire is kept
   there too, or at the least the sentence said. Not measured, not built. (The road that
   stood here before, the END's last route, is built: the wire is kept.)
