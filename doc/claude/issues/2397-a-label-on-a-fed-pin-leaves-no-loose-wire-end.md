# 2397 — A label on a pin where a feed ends leaves no loose wire end when its device is moved

**STAMP:** `v1 claim=fixed tree=892621fea stamped=2026-12-26 fix=taken open=4`

A device moved with its wires by `m` left a piece of wire with one free end where a net label
had stood on its pin, and the next move left the label behind. Suite:
`tests/headless/test_label_on_fed_pin_leaves_no_loose_end_2397.tcl` (registered, both lists).

## What a designer did and saw

Measured before the change with the Cadence key file sourced (`fluid_editing`,
`orthogonal_wiring`, `autotrim_wires` and `fluid_enforce_invariants` on), the device clicked,
`m`, the pointer taken along the feed and clicked (row `F2397-K1` on the tree before).

- A device, a feed that ends on one of its pins, a net label on that pin that nobody picked.
  The device 40 along the feed toward the feed's other end: the label went with the pin, the
  feed ended on the pin, and a piece of wire stood from the pin back to where the label had
  been, its far end on nothing. It was there while the device was in hand too.
- The device moved back: the label did not come back with the pin. It stayed on the end of that
  piece, 40 from its pin, and the sheet was not the one that was loaded.
- The device 40 the other way and back: the feed ended on the pin and a piece of wire went on
  beyond it to where the pin had been.
- The same on a transistor with a label on its fed gate, moved 40 up or down, or 40 to the right
  and then up or down; with the feed picked together with the device; with the device mirrored
  or turned; with `autotrim_wires` off (there the leftover and the feed were one wire that ran
  on past the pin).

The nets were kept in all of them: the piece joined nothing.

## What it does now

After such a move the feed ends on the pin, the label stands on the pin, and no wire end is
free that the loaded sheet did not have. The move back gives the loaded sheet: the wires and
the label's place. While the device is in hand the sheet shows the same.

**Why the piece was there.** The press of `m` ties every moving pin to whatever stays at its
place by a wire of no length whose one end the move takes along (`connect_by_kissing()`): a
wire that goes on, a pin of a device that stays, a sheet pin, and a net label too. A label on
the end of a feed that the move holds by that end, or under a wire the move carries whole,
goes with the pin (the label ride). Then nothing is left at the old place, and the short wire
stands from there to the pin.

**Why it is still made.** The ride is applied after the END's passes have run. Until then the
label stands at its old place, and the short wire is the only copper that keeps it on its net,
and the net on its name. With no short wire the passes read such a net unnamed, and passes
that never touch a named net laid feeds onto each other: a move that the tree makes
(`xschem_library/binto7seg/top.sch`, `x3` 30 to the right and 20 up) was refused. So the short
wire is made as before and stays through the passes.

**What takes it out.** `label_ride_capture()` marks every label that may go with a pin, in a
move whose press made short wires. Where such a label stands exactly on a pin of a moving
device nothing stays at that place (a wire or a pin that stays there holds the label, and it
is no rider), so the short wire there was made for labels alone; a label that comes to the pin
from elsewhere on its feed is said further down. After the ride is applied,
`label_ride_drop_tails()` (`src/move.c`) looks at the place each such label left:

- a pin of any instance still stands there (the label itself, where its ride was declined):
  nothing is done, the short wire is what holds the label;
- a second wire ends there, or a wire passes it (the feed stretched over the place, a corner
  of the feed on it): it is no free end, nothing is done;
- exactly one wire ends there with nothing else on that end: that wire is cut back to the
  first place on it where another wire ends, a pin stands, or a free end stands that the
  designer drew and the move did not hold (below), or taken out whole. Where the short wire was
  laid in more pieces than one, the walk goes on from the other end of the piece it took out:
  over a corner where the sheet had no wire before the move (a move that is neither along nor
  across the feed), and over a place that a wire of the sheet only passed before the move and
  no wire passes now (below); never over a place where a wire of the sheet ENDED before the
  move, which is a corner or a free end the designer drew.

**A tail drawn from the labelled pin, the device moved across it.** A wire drawn from the pin
on along the pin's own way out, to a free end, and the device moved across that wire by the
pitch of its other pins: the two orthogonal routes change the nets, the rigid one is kept, and
the short wire is then laid anew in three pieces round the pin's way out
(`fluid_manh_route()`). The first runs from the label's old place along the line the tail had,
the second ends on that line, the third lies on the tail where it now is. Before, the first two
stood there with a free end on the label's old place. Now both go: the first as any short wire,
the second because the tail has gone with its pin and nothing passes its end any more. The
tail, which was cut where the second piece ended on it, is one wire again (`trim_wires()`, run
once where the walk ends on other wires after it took a piece out), and the move back gives the
tail as it was drawn.

**A free end the designer drew, on the short wire.** A wire's free end stays where it is while
its other end goes with a pin (issue 2326). Where the short wire is laid over such an end, it
is the copper that joins the end to its pin from there on, and it is cut back to that end, not
taken out beyond it. Two moves do this: a tail 20 long and the device moved 20 along it and 20
across (the tail is laid anew from the pin out onto the short wire, whose last piece runs over
the tail's free end to the label's old place); a tail 10 long and the device moved 20 along
it, past its free end (the short wire lies over the whole tail; moved back, the tail is the
wire that was drawn). Before, the wire ran on past the free end to the label's old place and
ended there.

**A label at the far end of a short feed, that comes to stand on the pin.** A feed 40 long
with its label at the far end, on a pin beside one whose long wire runs the same way; the
device moved 30 along the feeds and one pin pitch across them, so that the fed pin lands on
the line the neighbour's wire has. Both feeds are laid through one corner. The piece of the
short feed at the pin goes with the neighbour's wire when that is set off the pin, the label
is no longer on its pin's copper and goes to the pin, and the feed's other piece stood from
the corner of the neighbour's wire to the place the label left, one end free and on the
neighbour's net (the adder of `xschem_library/ngspice/counter_6bit_ngspice.sch` moved 30 to
the right and 20 up; whichever way round the feed runs). Now that piece is taken out as the
short wire is: the label is marked like the one on the pin, and the walk's own stops say what
goes. The same with a tail that has a label at each end and the device moved across it: the
piece that stood where the second label had been, both ends free, is gone.

A wire that the user selected and the move carried whole is never cut, also where its own free
end comes to stand exactly where the label stood. A wire that the sheet held before the press
is cut only where the short wire is joined to it in one line, and only back to the place the
pin went to (the feed, with the tidy off) or to the free end the designer drew on it (the tail
whose free end the pin went past).

It runs at the release and at every live step, before the move's own check of the nets, which
reads the sheet as it then is. A refused move puts the sheet back as it was, the wire that was
taken out included. With the refusal switched off (`fluid_enforce_invariants` 0) it does not
run (Limits).

**A sheet pin** (`ipin`, `opin`, `iopin`) does not go with a pin. It stays where it is, on the
short wire from its place to the pin, which is no free end; the move back gives the loaded
sheet. Unchanged.

**One door stayed open here and issue 2386 closed it**: where the short wire was laid as a corner with its bend on the place another fed pin of the moving device stood on (the labelled pin moved down into that pin's row), its second piece was left with a free end; the walk's stop at a place where a wire of the loaded sheet ended now holds only where that end stayed (`label_ride_start_end_stays_at()`). A second door went through the same stop and is closed with it: the wire drawn from the labelled pin picked whole with the device, and the device taken that wire's own length along it and a step aside, so that the bend fell on the place the wire's far end stood on (rows `D4` and, for the first door mirrored, where the end the move held is the feed's second end, `D5` of `test_no_hook_left_after_a_drag_2386`).

## Limits

- **A move along the device's own pin column is refused as before where the short wire would
  lie over another pin of the device.** The label on the fourth pin of a five-pin column, the
  device 40 up or down: refused, from the loaded sheet and after a move along the feed, and the
  sheet is as it was. The tree before made one of these (40 toward the feed's other end, then
  40 up): the leftover of its first move held the label back, so the short wire went round,
  and the label was left 40 off its pin beside a free end. A feed that comes up to the lowest
  pin from below: 40 up is made, the 40 back down is refused.
  The tree before made that 40 up after any first move, since the stray piece of the first
  move was there to hold the label. Where the first move took the pin past the feed's far end
  (140 toward and beyond it) its result had the label on its pin and the nets right, with the
  stray piece beside it. Now that second move is refused there as well, with `autotrim_wires`
  on or off (with it off the tree before refused it too), as it is from the loaded sheet in
  both trees, and the sheet is as it was (row `F2397-C5` holds it with the tidy on).
- **A transistor with a label on its fed gate, moved along the gate's feed by the distance from
  gate to bulk, is refused** (the bulk pin comes to stand where the gate stood, on the short
  wire's end): 40 toward the feed's other end from the loaded sheet, and the 40 back after 40
  away. The same before.
- **Where the feed is laid anew round the pin's own exit, the label does not go with the pin.**
  A feed with a corner right below the pin, the device 40 to the left: the label stays where it
  stood, on the short wire, 40 from its pin; nets kept, no free end; the move back does not
  give the loaded sheet. The same before.
- **A piece of wire that ends free beyond the labelled pin is taken up by the pin where the
  move is as long as the piece.** The tidy on, a wire through the pin in two pieces, the left
  one picked with the device, both 40 to the right: the pin comes to stand on the free end of
  the 40 long piece beyond it and that piece is gone, before this issue too. Moved back, the
  tree before had that piece again: it was the leftover of the short wire. Now it is not given
  back, and after there and back the sheet lacks it; nets kept. With the device alone picked
  the piece was lost for good before as well. As one wire (the tidy off) nothing is lost.
  The same with a tail drawn from the labelled pin to a free end and the device moved along it
  by exactly its length: the pin stands on the tail's free end and no wire is left. The move
  back then finds the label on a pin with no wire, which stays where it is on a wire stretched
  from it to the pin (the rule for a label on a bare pin): the copper is the tail's again, the
  label is at its far end and not on the pin. The tree before gave the loaded sheet back there.
  A tail shorter than the move keeps its free end and its copper to the pin (above).
  The same with a feed that has a label at its far end and the device moved by the feed's
  length: the pin stands on the far label, no wire is left and both labels are on the pin;
  moved back, the wire is there again and both labels stay at its far end. The next move one
  pin pitch along the pin column then follows the older rule for a label on a bare pin: the
  neighbour pin that lands on the labels is on their net afterwards, and nothing is said
  (the question of issues 1819 and 1824). The tree before refused that next move; the same
  sheet drawn and loaded gives the same in both trees.
  No row holds the first half (the piece beyond the pin that there and back does not give
  back): `B2393-O7` moves the picked piece the way that takes no piece up.
- **Where the press makes no short wire, a label that comes to the pin from the far end of its
  feed leaves the piece as before.** The mark is made in a move whose press tied a pin of the
  moving device to something that stays at its place (on that adder: a label on another of its
  pins, which has no wire). The same two feeds on a device with nothing on its other pins: the
  piece hangs from the corner of the neighbour's wire with a free end where the label stood
  (Open 4).
- **With `fluid_editing` off nothing is taken out**: there is no record of the START's wires to
  tell the user's own copper by, and the move is the one it was.
- **A move that also turns or mirrors the selection is measured only where the suite of issue
  2394 turns and mirrors its devices.** There a label at the far end of a short feed goes to
  the turned device's pin, and the feed as laid anew, from the pin to the place the label
  left, with a slanted piece in it, is taken out like the far label's piece above
  (`tests/headless/test_through_wire_stays_and_far_label_stays_2394.tcl`, the steps named in
  its `OGONE`). A wire from before the press is never cut in such a move. So in one of those
  steps (the transistor with its gate on an upright run, turned half round in hand and put
  down two grids on) the leftover keeps its last piece: the piece at the pin is the feed's own
  wire from before the press, it stays, and its other end is free. What is left there is
  never more than the tree before left.
- **With `fluid_enforce_invariants` 0 (the refusal off) nothing is taken out**: the short wire
  is left as before this issue, and every move ends as it did then. A move that joins nets is
  made there; the short wire can then lie over another pin of the device, and cut back to
  that pin it ended on it and went along with the next move: a slanted wire, and on a
  transistor moved along its gate's feed and back a join of gate and bulk that stayed.
- **With `autotrim_wires` off, a move neither along nor across the feed leaves the short
  wire's second piece.** The device 40 toward the feed's other end and 40 down: the short wire
  is laid as a corner, and the END welds its second piece to the feed as laid anew; the welded
  wire is the feed's own from before the press, which is cut only back to where the pin went.
  The first piece goes, the second stays: the feed runs on past the pin, one end free. It is
  shorter than what stood there before, the label is on the pin, the nets are kept. With the
  tidy on both pieces go.
- **A feed with a label at each end, the device moved neither along nor across it, keeps a
  short piece at the pin.** A label on the fed pin and one at the feed's far end, a label on
  another pin of the device that has no wire, the device 10 to the right and 40 down (the fed
  pin comes to stand beside that label): both labels stand on the pin and the nets are kept,
  and from the pin a short piece runs back to a free end, with the tidy on or off. It is the
  feed's own wire from before the press, which is not cut there. The tree before left more:
  a loose piece where the far label stood, and a wire from the pin back to where the pin
  stood, its end free. No row holds this arrangement.
- **A label on a tied pin, and a tie with a picked wire on the labelled pin** are issue 2393's
  (its Limits): the label stays there and is not this issue's rider.

## Open

1. The refused moves along the pin column would be made if the label were taken along with the
   device from the press on, as when the user picks it too, so that no short wire is laid
   through the column. Not built: without the short wire the passes read the label's net
   unnamed (above), so the label would have to move at the commit, before the passes.
2. Where the pin's exit is laid anew the ride finds no wire of the label's that holds the pin's
   new place, and leaves the label on its old place. Not looked into.
3. A piece of wire with a free end that a pin is moved onto is taken up (the fourth Limit). It
   comes from the rule that a free end stays where it is while the pin end is moved. Older than
   this issue; not cured.
4. The piece left where the press made no short wire (the fifth Limit) goes when the mark is
   made at every press of the connected move, whether or not that press tied a pin: the press
   notes the newest wire's id in both cases, and that is all the walk needs to tell its wires
   from the sheet's. Measured with the mark so made: the suites of this issue and of issues
   2393 and 2326 pass without a display; no single move and no pair of moves on the tree's
   sheets ends in another sheet, and none of the arrangements of a device with an anchor on a
   pin, ties, feeds and a picked wire; on the suite's device the piece is gone whichever way
   round the feed runs; where such a piece lay over a free end the designer drew, it is cut
   back to that end. No measured move ends worse. Not built: the suites near the change and
   the faults were not run with it.

## Rows

`tests/headless/test_label_on_fed_pin_leaves_no_loose_end_2397.tcl`:

- `F2397-K1` (display arm): a real pointer and the key `m`; the sheet while the device is in
  hand and after the click; `u` gives the sheet back.
- `F2397-A1` to `A6`: each kind of naming anchor, both ways along the feed and back; the tidy
  off, and what is left with the refusal off; the plain form of the move; `fluid_editing` off;
  the piece that a corner move leaves with the tidy off.
- `F2397-B1` to `B6`: a feed with a corner (the label goes with the pin; and the case where it
  does not and the short wire holds it); the device mirrored and turned; a transistor of the
  library; the feed picked with the device; a second move; a move neither along nor across the
  feed; with the refusal off, a join made by a move is gone after the move back (`B7`).
- `F2397-C1` to `C5`: a corner of the feed on the label's old place stays; a wire that passes
  the pin and goes on, picked (its own free end on the label's old place) and not picked; the
  refused move along the column leaves the sheet as it was, also after the pin was taken past
  the feed's far end.
- `F2397-D1` to `D3`: a tail drawn from the labelled pin along the pin's way out, the device
  moved across it, with the tidy on and off, and what is left with the refusal off; the tails
  that keep every piece there (one that ends where the short wire turns, one straight up from
  the pin).
- `F2397-D4` to `D7`: where the short wire is cut back and where it goes out whole: a free end
  the designer drew on it (kept with its copper to the pin; the move back gives the tail as it
  was drawn), a place where wires of the sheet ended (the walk stops), a place where they met
  and an end the move took along (no stop).
- `F2397-D8` and `D9`: the label at the far end of a short feed that comes to stand on the pin
  (the scene of that adder on two devices of the suite, and seen in a mirror, the tidy on and
  off; with the refusal off the piece is left), and the tail with a label at each end: no free
  end, the nets as loaded.
- `F2397-D10`: a far label that stays keeps its feed where a T or another device's pin stands
  on the feed at exactly the move's distance from the far end.

`tests/headless/test_exit_stub_no_slant_2393.tcl`, rows added with this issue: `B2393-O6` for
every kind of anchor, `B2393-O6c` (a process with no display says why), `B2393-O6d` (the
refusal off), `B2393-O8` (one tie, one pin pitch), `B2393-O7` (a wire that passes the pin as
one wire).

`tests/headless/test_free_end_stays_when_its_device_is_dragged_2326.tcl`: its rows `B2326-D12`,
`D14`, `D27` and `K2` held the leftover among the wires, or asked for copper from the label's
old place; they say the sheet without it. `B2326-K2b` is new: after the move by the key the
label stands on the pin, the tail is the one wire from it to the free end, and no wire ends on
the place the label left. The suite's own count of loose ends reads the label's place from the
sheet.

## Related

- Issue 2393 (`doc/claude/issues/2393-the-exit-stub-leaves-no-slanted-wire.md`): the label on a
  tied pin that stays on its short wire.
- Issue 2394
  (`doc/claude/issues/2394-a-wire-through-a-moved-pin-stays-straight-and-a-far-label-stays.md`):
  which label on a wire held by one end goes with the pin.
- Issue 1831: where a label goes whose wire is not found after the move.
- `doc/claude/WIRING.md` section 7 item 24.
- Receipt: `doc/claude/left_1915_batch/receipts/R15-B9b-fix.md`.
