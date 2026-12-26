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

**What takes it out.** `label_ride_capture()` marks a label that goes with a pin of a moving
device in a move whose press made short wires. At that place nothing stays (a wire or a pin
that stays there holds the label, and it is no rider), so the short wire there was made for
labels alone. After the ride is applied, `label_ride_drop_tails()` (`src/move.c`) looks at the
place each such label left:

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

A wire that the user selected and the move carried whole is never cut, also where its own free
end comes to stand exactly where the label stood. A wire that the sheet held before the press
is cut only where the short wire is joined to it in one line, and only back to the place the
pin went to (the feed, with the tidy off) or to the free end the designer drew on it (the tail
whose free end the pin went past).

It runs at the release and at every live step, before the move's own check of the nets, which
reads the sheet as it then is. A refused move puts the sheet back as it was, the wire that was
taken out included.

**A sheet pin** (`ipin`, `opin`, `iopin`) does not go with a pin. It stays where it is, on the
short wire from its place to the pin, which is no free end; the move back gives the loaded
sheet. Unchanged.

## Limits

- **A move along the device's own pin column is refused as before where the short wire would
  lie over another pin of the device.** The label on the fourth pin of a five-pin column, the
  device 40 up or down: refused, from the loaded sheet and after a move along the feed, and the
  sheet is as it was. The tree before made one of these (40 toward the feed's other end, then
  40 up): the leftover of its first move held the label back, so the short wire went round,
  and the label was left 40 off its pin beside a free end. A feed that comes up to the lowest
  pin from below: 40 up is made, the 40 back down is refused.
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
- **A label that goes with the pin from elsewhere on the feed is not this issue's label.** A
  label at the far end of a short feed, the device moved so that the feed is laid anew and the
  label comes to stand on the pin: the wire that tied the label's old place is left there, one
  end free (the adder of `xschem_library/ngspice/counter_6bit_ngspice.sch` moved 30 to the
  right and 20 up).
  The same with a tail that has a label at each end and the device moved across it. Both as
  before this issue. Only a label that stands exactly on a pin of the moving device is marked
  (Open 4).
- **With `fluid_editing` off nothing is taken out**: there is no record of the START's wires to
  tell the user's own copper by, and the move is the one it was.
- **A move that also turns or mirrors the selection is not measured.**
- **With `fluid_enforce_invariants` 0, after a first move that shorts nets** (refused with the
  refusal on) the next moves differ from the tree before in wires and in where a label stands;
  the nets are not the loaded ones in either.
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
4. The wire left where a label stood that went with the pin from elsewhere on the feed (the
   fifth Limit) goes when `label_ride_capture()` marks every label that rides, not only one
   on a pin of the moving device. Measured with that one test taken out: no row of the suites
   of this issue and of issues 2393 and 2326 turns red; of the single moves on the tree's
   sheets only that adder's ends in another sheet, without the wire; the tail with two labels
   ends without its wire; no measured move ends worse. Not built: the pairs of moves and the
   reader's arrangements were not run with it.

## Rows

`tests/headless/test_label_on_fed_pin_leaves_no_loose_end_2397.tcl`:

- `F2397-K1` (display arm): a real pointer and the key `m`; the sheet while the device is in
  hand and after the click; `u` gives the sheet back.
- `F2397-A1` to `A4`: each kind of naming anchor, both ways along the feed and back; the tidy
  and the refusal off; the plain form of the move.
- `F2397-B1` to `B6`: a feed with a corner (the label goes with the pin; and the case where it
  does not and the short wire holds it); the device mirrored and turned; a transistor of the
  library; the feed picked with the device; a second move; a move neither along nor across the
  feed.
- `F2397-C1` to `C4`: a corner of the feed on the label's old place stays; a wire that passes
  the pin and goes on, picked (its own free end on the label's old place) and not picked; the
  refused move along the column leaves the sheet as it was.
- `F2397-D1` to `D3`: a tail drawn from the labelled pin along the pin's way out, the device
  moved across it, with the tidy and the refusal on and off; the tails that keep every piece
  there (one that ends where the short wire turns, one straight up from the pin).
- `F2397-D4` to `D7`: where the short wire is cut back and where it goes out whole: a free end
  the designer drew on it (kept with its copper to the pin; the move back gives the tail as it
  was drawn), a place where wires of the sheet ended (the walk stops), a place where they met
  and an end the move took along (no stop).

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
