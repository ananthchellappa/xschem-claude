# 2386 — No hook of wire with a free end is left after a block is dragged together with a wire drawn from a pin that carries a net label

**STAMP:** `v1 claim=fixed tree=5c4b0a0c4 stamped=2026-12-26 fix=taken open=4 super=2397 scope=refusal-off`

A block dragged together with a wire drawn from one of its pins, a net label directly on that
pin, left a hook of three short wires with a free end where the label had stood. Measured again
on the tree of the stamp, before anything was written for this number: with the refusal of a
move that changes nets on (`fluid_enforce_invariants` 1, as shipped and in the Cadence key
file) the hook no longer comes, on the road and on every neighbour of it that was driven.
Issue 2397 cured it (`label_ride_drop_tails()` in `src/move.c`, commit `33c3e563a`). One door
was still open after that issue, found when a second fixture was driven: where the labelled
pin comes down into the row of another fed pin of the same block, one piece of the hook was
left. That door is closed under this number, by one question in the same function
(`label_ride_start_end_stays_at()`). The rest of this number is the rows that hold the road,
and what was measured. Suite: `tests/headless/test_no_hook_left_after_a_drag_2386.tcl`
(registered, both lists).

## What a designer did and saw

On a bench with a block that has several fed pins on one side and a net label directly on a
pin of the other side, with the Cadence key file sourced (`fluid_editing`, `orthogonal_wiring`,
`autotrim_wires` on, `enable_stretch` 0, the crosshair on and standing for the pointer):

1. a wire drawn from the labelled pin, 80 to the right, to a free end;
2. the block clicked, the wire Shift-clicked (two things picked);
3. the block dragged 40 down (two pitches of its pins).

The block, the label and the wire came along, and beside the pin's old place stood a hook: a
wire of one snap step from the place the label had left, a wire of 40 down from its end, a
wire of one snap step back to the pin, the drawn wire cut one snap step from the pin. The end
on the place the label had left was free. The nets were those of before and one press of `u`
gave the sheet back, so nothing was wrong in the netlist; the hook was copper nobody drew.

## Why it came, read from the move's trace

The trace of the road (`xschem fluid_trace start <file>`, lines `FLTRACE ...`) on the tree of
the stamp, and the same road with the label ride off (`label_ride` 0):

- The press ties each moving pin to what stays at its place by a wire of no length
  (`connect_by_kissing()`); the net label under the pin is such a thing.
- No route with corners keeps the nets of the block's fed pins in that drag, so the END keeps
  the rigid route. In its step that lays slanted feeds anew,
  `fluid_reroute_body_crossing_feeds()` reads the drawn wire, which the move carried whole, as
  a run the user left free (`... is a run the user left free, the anchor (...) is not on it:
  another wire is the feed`), takes the short wire of the press for the feed, and
  `fluid_manh_route()` lays it in three pieces round the first snap step of the pin's way out
  (`manh: ... -> 3-leg route via (...)`). The drawn wire is cut where the third piece ends on
  it.
- Up to here nothing is wrong: the label still stands on its old place, and the three pieces
  are what joins it to the pin. With the label ride off that is the sheet the drag ends in:
  the label where it stood, the three pieces, no free end. With no drawn wire it is the sheet
  the drag ends in with the ride on as well (row `H2386-C1`).
- The label ride runs after those steps (`label_ride_apply()`): the label stood on a pin of the
  moving block, so it goes with the pin. The three pieces then ran from the pin to a place
  with nothing on it.

Neither step knows of the other: the routing sees a label that stays (it does, until the
ride), the ride moves the label and looks at no wire. The step that knows both is the one
issue 2397 added right after the ride: `label_ride_drop_tails()` starts from the place the
label left, takes out the pieces the press's short wire was laid in, and has the tidy make
the drawn wire one wire again (`labeltail: wire=... taken out, its end at (...) was free`,
twice, then `labeltail: the wires a piece was taken off are tidied`). Its first change
(commit `33c3e563a`) is enough for the road and every neighbour below; of its second
(commit `402bf1883`) this road reads only the rule that nothing is taken out with the refusal
off.

## The door that was left, and what closed it

A block with two pins in one column, 40 apart: a net label directly on the upper one, a wire
with a label from the lower one; a wire drawn UP from the upper pin; the block clicked, the
wire Shift-clicked, the block dragged 40 down (the pitch of the two pins) and 20 or 40
sideways, either way. The label, the block and the drawn wire came along, the lower pin got
its feed laid anew, and ONE wire nobody drew was left: from the place the lower pin had stood
on to the upper pin's new place, its end on the lower pin's old place free. Nets right, the
netlist the same bytes, `u` whole. With a pin label and with a wire label; not with 80
sideways, not with 20 or 60 down, not with nothing on the lower pin, not with feeds on other
pins of the block.

Read from the trace: the press's short wire, from the place the label stood on to the pin, is
laid as a corner, and with that drag its bend falls on the place the lower pin stood on.
`label_ride_drop_tails()` took the first piece out and stopped at the bend: beyond its first
piece the walk did not go over a place where a wire of the loaded sheet had ended, and the
lower pin's feed had begun there. That stop is for a corner or a free end the designer drew,
which stays where it is; it did not ask whether the end stayed. The lower pin's feed was held
by the move at that end and went with its pin, so the second piece hung on nothing. (In the
steps of the drag before the last the bend was on an empty place, and both pieces went.)

The cure is that question: the stop holds only where a wire of the loaded sheet ended AND
that end was not held by the move (`label_ride_start_end_stays_at()`; "held" as the same
function already asks it of a free end: the wire selected whole, or that end taken along).
Nothing else of the walk is changed. Where the stop must still hold it does: a corner the
designer drew from the labelled pin and a free end the designer drew are kept with their
copper to the pin (rows `H2386-K1`, `H2386-K2`, and issue 2397's `F2397-D5`; each is red when
the stop never holds).

The same question closes a second door: the drawn wire picked with the block, and the block
taken that wire's own length along it and a step sideways (a wire 80 up, the block 80 up and
20 or 40 sideways). The bend then falls on the place the picked wire's far end stood on; that
wire was picked whole and went with the block, so the walk goes on, and the piece from the
pin sideways to that place, which was left with a free end before, is taken out (row
`H2386-D4`). Row `H2386-D5` is the first door mirrored, where the end the move held is the
feed's second end.

## What it does now, as measured

A real pointer and real keys on a display of its own, the settings above, a block with five
fed pins 20 apart on its left side and one pin on its right side that carries the label; the
count is of wire ends with nothing on them after the drag, less those of before it. The same
on the tree of the stamp and on this one.

- **The road** (the block clicked, the wire Shift-clicked, 40 down): the label on the pin's new
  place, the drawn wire one wire from the pin to its free end, no other free end, the nets of
  before, the netlist written after the drag the one written before it, one `u` gives the sheet
  back and the sheet saved then is byte for byte the one saved before. The same while the block
  is in hand, by the key `m` and a click, and by the lines the session log writes for the drag.
- **Other distances and ways**: one snap step, one pitch, a long way; along the wire, against
  it, and slanted drags: no new free end.
- **A wire label** where the road has a pin label: the same.
- **Nothing on the block's other pins** (the routes with corners keep the nets): the same.
- **A second block that is not picked**, with a label on its pin and a drawn wire of its own,
  beside the one that is: untouched; and with its wire picked too (carried off its labelled
  pin): no new free end.
- **The label on a pin of a block that is not picked**, the wire from it to a pin of the block
  that is: the label stays, a corner joins its pin to the wire, no free end.
- **A turn in the middle of the drag** is made, no new free end. **A flip** in the middle of
  the drag is refused on that block (a short) and the sheet is as it was; with nothing on
  the other pins it is made, no new free end.
- **The wire drawn and not picked**: the label goes with the pin and the wire's free end stays
  where it was drawn, as issue 2326 has it.
- **The same road on a sheet of the tree's own kind** (a copy of a bench with a five-pin block
  whose label stands on a pin, the wire drawn by a script, the same click, Shift-click and
  drag): one wire at the pin, no new free end.
- **The door** (above), a pin label and a wire label, 40, 20 and 40 the other way sideways with
  40 down, by a real pointer and by the engine's presses: no wire is left; the one free end is
  the drawn wire's own; the netlist is the same bytes before the drag, after it and after `u`,
  and the sheet saved after `u` is byte for byte the one saved before. The drags beside it (80
  sideways, 20 and 60 down, straight down, nothing on the lower pin) read as they did.

## Limits

- **With the refusal off (`fluid_enforce_invariants` 0) the hook is left**, to the coordinate
  as it was first seen. Issue 2397 takes nothing out with that setting (its Limits: a move
  that joins nets is made there, and a wire cut back onto a pin went along with the next
  move). Row `H2386-C6` holds it as it is, so a change of that rule is seen. (Open 1.)
- **With no drawn wire the label does not go with the pin**: the three pieces are its
  connection and it stays where it stood, before issue 2397 and now (row `H2386-C1`): the
  older rule for a label on a pin that has no wire of its own.
- **Whether the road is made at all depends on the block's other pins.** With the five feeds
  written into the sheet from the top pin down, the drag of 40 down is refused (a pin would
  leave its net) and the sheet is as it was; in the order of the bench it was first seen on
  (third, fourth, fifth, first, second) the rigid route is kept and the drag is made. The
  suite's block has that order. 40 UP is refused in either (row `H2386-C5`).
- **While the block is in hand the far labels of the fed pins are drawn on the slanted
  wires**, off their places; the count of free ends is right only for the side of the labelled
  pin until the button is let go (row `H2386-P2` reads that side).
- **The rows count free ends and compare netlists; they do not say which route is drawn** for
  the feeds of the other pins.
- **The door with the refusal off** leaves both pieces of the short wire, as every move does
  with that setting (row `H2386-K4`).
- **A wire drawn UP from the labelled pin and picked with the block, the block's other pins
  fed, 40 down**: the label stays where it stood, under the wire that came down over it, and
  the wire has a jog of three pieces at the pin. No free end, the nets kept, `u` whole. In the
  code before issue 2352 too; not changed here.
- **A turn or a flip of the block and its wire in place** (the key, nothing in hand) takes no
  wire along: issue 2352's own open point. **A drag of one pin pitch and back** leaves no free
  end and not the loaded sheet either: one feed keeps a jog.
- **With ONE leg of a drawn corner picked, a rest of the short wire stays, one end free.** A
  wire drawn from the labelled pin 40 up and then 40 to the right to a free end; the first leg
  picked with the block; the block 60 to the right and 40 up, so that the pin comes to stand
  in the row of the leg that was not picked, beyond the place its free end stood on. From the
  pin a wire of 20 nobody drew runs back to that place and ends free there (before this issue
  it ran 60, back to the place of the corner). The walk now goes on over the corner, where
  both ends were held, and its search for a free end that the designer drew and the move did
  not hold reads the loaded sheet's record: it cuts the piece back to the unpicked leg's free
  end, but that leg slid along with the picked one and its end is no longer there. The nets
  are kept and `u` is whole; with both legs picked nothing is left. Not cured here (Open 4);
  row `H2386-K5` holds it as it is.
- **The last statements of `label_ride_drop_tails()` bring the selection's list in step with
  the wires after some were taken out** (`rebuild_selected_array()`, `movelastsel`): the
  repaint of a step with the button still down walks that list by index, and a wire picked
  with the block is in it. No row holds them: with them taken out every row is green, and
  what a script can read of the selection while the block is in hand is the same, since the
  commands that read the list bring it in step themselves. Only the screen would tell.

## Open

1. The hook with the refusal off. Taking the three pieces out there needs issue 2397's rule
   "nothing with the refusal off" narrowed to a walk that can never end on a pin of the moving
   device; that issue measured what went wrong when it ran there (its rows `F2397-A3`, `B7`,
   `D2`, `D8`). Not built.
2. (CURED by issue 2428 where nothing is edited in between, with Open 3; row `H2386-C4b`
   turned.) A drag of that block 40 down and 40 back leaves a wire of one snap step from a fed pin into
   the block's body, its far end free: with the label and the drawn wire, with the label
   alone, and with neither. The nets are those of before, the netlist is the same bytes; the
   sheet is not the loaded one. Not about a label, and the order of the feeds in the file is
   no condition: it only decides which way the first drag is made (in pin order the same wire
   is left by 40 UP and back). It needs three or more fed pins in one column and a drag along
   that column that the rigid route makes; one gesture that goes and comes back before the
   button is let go leaves nothing. The cause, read from the trace: in the FIRST drag
   `fluid_manh_route()` lays one feed from its pin one snap step toward the box, up, and out,
   so that its long leg reaches one snap step past the pin column; in the drag back no pass
   lays anything: the pin's own leg lies at last on that snap step of the long leg, the tidy
   cuts the long leg at the pin, and the step beyond the pin stays a wire of its own. None of
   the END's passes that take leftovers out takes it, since each takes only copper that is new
   in its own move. OLDER than issue 2352 (the code of 18 December 2026 has it): not cured
   here. Row `H2386-C4b` holds it as it is.
3. With the label on the pin and no drawn wire, the same drag there and back also leaves a
   wire of one snap step at the label, its far end free: the second drag starts from the
   three pieces of the second Limit. Not looked into.
4. The rest that stays with one leg of a drawn corner picked (Limits). The walk's search for
   a free end the designer drew would have to ask whether a wire still ends on that place
   after the move. Not built: it is another search of the walk than the one this issue
   changed.

## Rows

`tests/headless/test_no_hook_left_after_a_drag_2386.tcl`. Each row that reads the result of a
drag reads what was picked, where the label stands, the wires on the labelled pin's side,
every free end, the nets against those of before, and the sheet after `u`.

- `H2386-P1` to `P3` (display): the road by a real pointer and real keys; the sheet while the
  block is in hand; the netlist before the drag, after it and after `u`, and the saved sheet.
- `H2386-R1` to `R3` (every arm): the same presses handed to the engine; the line the session
  log writes; the netlist and the saved sheet.
- `H2386-S1` to `S6`: other distances and ways, a wire label, nothing on the other pins, a
  second block that is not picked, the label on a pin of a block that is not picked, a turn
  and a flip in the middle of the drag.
- `H2386-D1` (display), `D2`, `D3` (every arm): the door by a real pointer and by the engine's
  presses; the drags beside it. `D4`: the second door. `D5`: the door mirrored.
- `H2386-K1` to `K5`: where the walk must still stop: a corner the designer drew, a free end
  the designer drew, the door's wire not picked; the door with the refusal off, as it is; the
  rest that stays with one leg of a drawn corner picked, as it is.
- `H2386-C1` to `C6`: what is as it was: no drawn wire, the wire not picked, a picked wire
  whose own free end comes to stand where the label stood, there and back (`C4`; `C4b` reads
  the whole sheet after it and holds the wire of Open 2 as it is), a refused drag, the refusal
  off.
- `H2386-L1` (with a session log): the road's lines given again on the sheet as loaded.
- `H2386-E1`: nothing left beside the suite's sheet.

Seen red, each by a change of `label_ride_drop_tails()` built and taken back: the function
returning at once reddens `P1`, `P2`, `R1`, `R2`, `S1` to `S4`, `S6`, `C2` and `C4`, and `P1`
then reads the hook; the walk stopping wherever a wire of before the press lay reddens `P1`,
`R1`, `R2`, `S1`, `S2`, `S4` and `C2`; the rule for the refusal off taken out reddens `C6`
alone; the guard for a picked wire taken out together with the test of a wire's id from
before the press reddens `C3` alone (the guard alone reddens nothing here: issue 2397's rows
`F2397-C2` and `B2393-O7` hold it). `S5`, `C5`, `L1` and `E1` stay green under each: they say
what the hook never touched. `P3` and `R3` also read where the block stands after the drag,
and with `C1` they are red when the walk no longer stops where a pin stands (the drag is
then refused).

The door's rows `D1` and `D2` were red on the program before the cure and are red again when
the new question answers "not held" for every end. `K1` and `K2` are red when it answers
"held" for every end: the designer's wire with its corner is then gone whole, and the free
end the designer drew has moved. `D4` is red when the question does not read that a wire was
picked whole, `D5` when it does not read a wire's second end as taken along.

## Related

- Issue 2397: the cure, its Limits and its rule for the refusal off.
- Issue 2352: a drag that would change the nets is made right or refused (the refusals above).
- Issue 2326: a wire drawn from a pin to a free end stays when its device is dragged.
- Issue 2385: with the crosshair on, the clicks of rows `P1` and `L1` are on the block and on
  the wire.
- `doc/claude/WIRING.md`, section 7 item 24.
