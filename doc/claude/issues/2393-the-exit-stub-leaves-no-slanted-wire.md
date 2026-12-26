# 2393 — The exit stub of a device moved with its wires leaves no slanted wire

**STAMP:** `v1 claim=fixed tree=396cca1f1 stamped=2026-12-25 fix=taken open=5`

A device moved with its wires gets a short stub at each pin whose wire leaves it sideways: the
move slides that wire one grid out along the pin's normal and puts a stub between the pin and
the wire's new end (`insert_exit_stubs()` in `src/move.c`). To keep the net whole it took the
end of every wire at the slid wire's far end along. A wire that goes on there in the slid
wire's own line got one end moved sideways and was left neither horizontal nor vertical. Suite:
`tests/headless/test_exit_stub_no_slant_2393.tcl` (registered, both lists).

## What a designer did and saw

- **A tap on a bar.** A bar with a stem at its middle (a T), a device at the bar's end. The
  device moved sideways with its wires: the half of the bar beyond the stem was left slanted.
- **Two devices moved together.** Where the stretched feed of the one was laid across a pin of
  the other, the piece of the feed beyond that pin was left slanted. Where the feed was laid
  up a column of the moved device's own pins and ended on a pin of a device that stays, the
  slanted piece still touched one of those pins and the move was refused.
- **The whole sheet selected and moved with its wires.** Stubs appeared at pins and wires were
  bent. On some sheets (mos_power_ampli.sch, xnor.sch) a wire at some of the T's was left
  slanted: the sheet after was not the sheet before, shifted. Others (test_bus_tap.sch,
  cmos_inv.sch) came out shifted and whole.

## What it does now

**At a T the leg is slid alone and the stem is cut where it lands.** The wire at the pin (the
leg) is slid as before. Where a wire goes on in the leg's own line at its far end, nothing at
that far end is taken along. If a wire leaves the far end along the pin's normal, the way the
slide goes, at least as far as the slide (the stem), the leg's new end lands on it and the stem
is cut there: the piece beyond the leg's new end keeps the stem's record (so a stem that was
picked with the device is still picked, whole, at the next move), the short piece from the old
joint to the leg's new end is a new wire with the stem's attributes (a thick stem gives two
thick pieces).
Three wire ends meet at the leg's new end, so the joint is one that the tidy of the wires and
the next move read as every other T, with `autotrim_wires` on and off. Where the stem is
exactly as long as the slide the leg's new end meets the stem's far end and nothing is cut.

**With nothing to land on, the leg gets no exit stub.** The stem leaves the bar the other way,
it is shorter than the slide, it is slanted, or there is none (two pieces in one line and
nothing else: the bare joint of issue 2390): the pass declines at that pin and the feed stays
as the move put it, a straight run to the pin. The move is not refused for it.

**A wire slanted as its author drew it is no wire in the leg's line.** Alone at the leg's far
end it is taken along as it always was (it was slanted and stays so); beside a stem it is left
as it was drawn and the leg lands on the stem.

**A feed laid across pins of devices that move is slid off them whole.** The tidy of the wires
cuts a wire at every pin it runs over, so such a feed is a row of pieces that end on moving
pins. The pass follows the leg from piece to piece over each pin of a device that moves (of
another device, or the other pins of its own) to the run's far end, and slides the pieces
together. At the run's far end it does what it does at a leg's: a corner is taken along, at a T
the run lands on the stem and the stem is cut. Where the far end cannot be taken along (it is
on a pin of a device that stays, it is a free end, a wire goes on there with no stem to land
on) the run's last piece is cut one grid beyond the last moving pin, what lies beyond the cut
stays as it is, and a piece one slide long ties the slid part to it.

**The cut and the tie are laid only where nothing else stands.** A wire end on another wire is
a connection, so the pass asks every place where it makes one: the ends of the slid pieces
(the slid places of the moving pins), the cut point on the feed's old line, the tie piece and
the point where it meets the slid line; and it asks the slid line for a pin. A wire of another
net that goes through or ends at such a place, a label or a device pin standing there: the
place is not taken. The cut is then tried further along the feed, a grid at a time, and after
that the slide one grid further out (the tie is then that much longer). Where no place is
clean the pass slides nothing at that pin: the feed stays across the other device's pin and
the move is refused with the move's own sentence, the sheet as it was (Limits). Row S6 of
`tests/headless/test_move_landing_1822_1824.tcl` still holds its move as accepted, and its
sheet has no slanted wire. A move whose only fault was that slanted piece is made now: a
device whose pins stand in a column, its feed ending on a pin that stays, moved along the
column (the labels that stand on its other pins stay behind and those pins leave their nets,
which the move says in the Command window, as it says for every other move of that device
with the wires).

**A moving pin of the leg's own net is not slid off.** A pin that was on the fed pin's net
when the move began is fed by the leg itself: another pin of the moved device tied to this one
(a bulk tied to its source by a wire that goes on), or a pin of another moved device on the
same net. The pass reads the net each pin had at the start of the move, and the run is not
followed beyond such a pin: it is the leg's far end, and nothing is pulled off it, as nothing
is pulled off the pin of a device that stays. With no run before it the pass lays nothing at
that pin and the feed stays as the move put it, straight through the pin where it goes on; a
run that came over pins of other nets before it is slid and tied before it. Before this the
run was slid off that pin too, the move's own check saw the pin leave its net, and with the
user's form of the move (`m`, which may add a wire at a touching pin) the move was refused
where the tree before made it straight.

**Ties along a device's own pin column ride with the device.** Three pins of one device in a
line, a wire from each to the next: at the middle pin the two ties are a straight run through
the pin. The user's form of the move leaves such a run where it is when a pin taps a wire that
stays (`wire_through_tap_arm()` in `select.c`, for a pin on a bus). Here neither arm stays:
each ends on a pin that moves too. Left ungrabbed, both ties were held at the middle pin's old
place, and a move along the column laid one of them over the new places of the device's other
pins: a short between their nets, refused at the end (made, with the refusal off). A run whose
two arms both end on pins of what moves is now grabbed at the middle pin like any wire end, so
the ties ride with the device. This is what a device with such ties needs for its second move:
moved sideways, its ties stay in the pin column (the paragraph above), and the next move along
the column is made, straight, every pin on its net (row `O3`). A run with one arm that stays
(the feed goes on in the column's line to something that does not move) is the tap it was.
This holds with `fluid_editing` on only; with it off the grab is the one it was, like the pass
(below).

**A label nobody picked on a pin of that device stays, on a short wire to the pin.** A net
label that stands on a tied pin (the middle one, an end one; with a feed at that pin or
without) is not selected with the device. The user's form of the move makes a short wire at
every moving pin that touches something that stays, a label too (`connect_by_kissing()`), and
the move stretches it from the label's place to the pin's new place. The label's own rule
(`label_ride_capture()` in `move.c`) takes a label along with the wire under it when nothing
that stays holds it. While the ties were left at the pin's old place they held the label; with
the ties riding, the label rode too, its short wire was left with one free end, and the label
stood in the pin column, where the next move along the column was refused.
`label_ride_on_carried_pin()` now answers before the ride is taken: a label on a pin of a
device that moves, under a TIE (a wire that the move carries whole and whose two ends both
stand on pins of what moves), is not a rider. It stays where it stood, the short wire joins it
to the pin, the ties ride, and the next move is made (rows `O4`, `O5`); moved back, the short
wire has no length and is gone, and the sheet is the loaded one again (row `O5`). A wire that
the user picks together with the device and that goes on elsewhere is no tie: it carries the
label on the pin as it always did, and where such a wire passes the pin, 40 right and 40 back
is the loaded sheet (row `O7`). How this meets the rule for a label on a wire that the move
holds by ONE end (issue 2394): that rule is untouched and asked as before, a label on the held
end goes with the pin and a label elsewhere on the wire stays if its place is still on its
net. The new question is asked first and only where a tie lies on the label's place at the
pin; where a tie and a wire held by one end meet at the pin, the label stays. A label that is
picked rides as before. The plain form of the move makes no short wire, and its labels are as
they were.

**No other pin of the moving device can land on such a label.** The label that stays is
joined to its pin by the short wire of this very move. A move along the pin column that would
bring a free pin of the device down on the label's place would short that pin to the tied
pins over that short wire. The move's own check takes a free pin that comes down on something
that stood there as the user's own connection (issues 1819, 1822, 1824); a label kept this way
did not stand there for another pin: it is left out of that check's picture of what stood
(`fluid_user_picture()`, the list `label_ride_capture()` writes at the start of the move), a
sheet pin (`ipin`, `opin`, `iopin`) on a tied pin likewise. The move is refused, the sheet is
as it was, and the move says `move refused: would short/merge nets ...` (rows `O6`, `O6b`).

**A run is tied only to copper of the fed pin's own net.** The tie joins the slid run, and
with it the fed pin, to what the run's last piece goes on to. Where a pin that was on another
net at the start of the move stands on that piece beyond the last crossed pin (its far end
included), the "run" is that net's own wire which the move laid in the fed pin's line: a bulk
pin with its net from a label standing on it, moved along the column, gets a short wire back
to the label, and that wire lies along the feed of the drain, the next pin up. Cut and tied,
the label's net was joined to the device at the feed's other end by the pass's own copper and
the drain was taken off its feed. No place is clean there: nothing is slid and the move is
refused; with `fluid_enforce_invariants` 0 the corner is dragged as it always was (row `Q4`).

**The stem of a T that stands on a pin of another net is not cut.** Where the leg's far end
lies on a pin of a moving device that was on another net than the fed pin, a wire that leaves
the far end along the normal may be that pin's own wire. The leg slid onto it and the cut tied
the fed pin to that net, and left that pin with one wire end (the feed's next piece), which the
pass then took for that pin's own leg and slid off the next pin. Nothing is slid there; with
`fluid_enforce_invariants` 0 the corner is dragged as it always was (row `Q5`).

**With `fluid_editing` off the pass is the one it was.** The Options toggle `wire_exit_stub`
reaches the pass alone. No net is read at the start of such a move and nothing at its end
checks the nets or refuses, and the run, its cut and tie, the T's cut and the declines above
all lean on that check. None of them is asked there: the leg is slid one grid and every wire
end at its far end is taken along, as before; the bare joint of issue 2390 is declined, as
before (row `G1`). "Can the end of the move refuse" means `fluid_editing` and
`fluid_enforce_invariants` both on. The grab's rule for ties along a pin column is asked with
`fluid_editing` on only, for the same reason (row `G2`).

**A rigid move changes no wire's shape.** At a pin where the leg, every piece of its run and
every wire that ends at its far end is a wire the user selected and the move carried whole
(`fluid_wire_rode_whole()`), the pass does nothing: the corner there is the one the sheet had,
shifted. The whole sheet selected and moved with its wires is the plain case: the saved sheet
is, byte for byte, the sheet a move without the wires gives. A wire that only followed (held
by one end, or taken along by the move itself) is not that: a device moved alone, or with its
leg only, gets its stub as before.

**The trace of the move says which.** `FLTRACE exitstub:` lines: `... the leg is slid alone,
wire N is cut at the leg's new end`; `DECLINE ... a bare joint in the leg's line` (as issue
2390 wrote it); `DECLINE ... a T in the leg's line: ... no wire leaves the far end along the
normal as far as the slide`; `... are the user's own, moved whole with the pin; nothing is
slid`; `... the run comes off a moving pin at ...; it is cut at ..., a piece ties it to ...`;
`... the run comes off a moving pin; its far end stays, a piece ties it to ...`;
`DECLINE slide ... no clean row; the run stays on the moving pin it lies across`;
`DECLINE ... the leg's far end is on a moving pin of the leg's own net; nothing is pulled off
it`; `DECLINE ... a T on a moving pin of another net: the wire along the normal may be that
pin's own; nothing is slid`;
`DECLINE ... the leg's run goes on over more pins of moving devices than the pass follows;
nothing is slid`; and, with `fluid_enforce_invariants` 0 only, `... nothing refuses the move:
the leg alone is slid, as before the run was followed`.

**Unchanged.** A plain corner (no wire goes on in the leg's line) is carried as before. The
stock settings do not reach the pass (`orthogonal_wiring` off): every move there leaves the
bytes it left. Rotated or flipped moves do not reach it either. With `fluid_editing` off and
the toggle `wire_exit_stub` on the pass is the one it was (above).

## Limits

- **A T with nothing to land on gets no exit stub**, and the search that walks a feed lying
  along its own device off it is not reached there, as at the bare joint of issue 2390.
- **A wire slanted as drawn, alone at the leg's far end, has its end taken along** and stays
  slanted. The number of slanted wires on the sheet does not grow.
- **With `autotrim_wires` off a feed laid across another moved device's pin is one wire**, not
  pieces. Where its far end is a corner or a T with a stem it is slid as a leg is. Where its
  far end cannot be taken along (a pin that stays, a free end) nothing is slid, the feed stays
  across the pin and the move is refused, as before; with `fluid_enforce_invariants` 0 it is
  made and the two pins are on one net, as before.
- **A leg that ends on a moving pin of its own net gets no exit stub**, whatever else ends at
  that pin (rows `O1`, `O2`, `O3`): the feed stays as the move laid it, ties in the pin column
  stay in the pin column, and a feed that leaves the last tied pin sideways can run through the
  device's own body. The tree before slid the first tie, which pulled the next pin off its net,
  gave both its attempts up and laid the ties by its last resort outside the column with a stub
  at each pin: the two trees' sheets differ there by wires, not by a net. The device's next
  move by the user's form is made in both (row `O3`), but for one that neither makes: the device
  40 to the right and then 40 up (the wire of the pin next to the ties is laid up the column
  and the move is refused; the tree before refuses it too).
- **The same device, the plain form of the move.** With `xschem move_objects ... stretch` (no
  wire is added at a touching pin) a device with one tie along its pin column, fed down the
  column from a label, moved 40 to the left and 130 down past that label and then 40 down or 40
  to the left again: the second move is refused where the tree before made it. With
  `autotrim_wires` off the same holds for the user's form on the device with two ties (40 left
  and 130 down, then 40 left). The class is wider than a device with ties: a leg whose far end
  is on a moving pin of its own net gets no exit stub, so the first move leaves the feed in the
  pins' line and the plain form's second move can lay it over a pin of another net. Measured
  also on three resistors side by side with their upper pins on one rail that goes on to a
  label, and on the same three with the rail going on to a fourth resistor that stays: all
  three 40 up and then 40 up again by the plain form, the second move is refused where the tree
  before made it; with `fluid_enforce_invariants` 0 it is made and the three upper pins end on
  another net. By the user's form that second move is refused in both trees.
- **Where the pass declines at a T, the move's own layout can leave a wire end on another
  wire's middle.** Measured on one sheet of the tree (LD2QHDX4stef.sch, instance 27 moved 5 to
  the left with `m`): the pass lays nothing (`a T in the leg's line ... no wire leaves the far
  end along the normal as far as the slide`), the tree before had a slanted wire there; every
  pin is on its net, and the seven moves tried after it keep the nets. Not of this pass's
  making.
- **The pieces of a slid run stay pieces** until the next tidy of the wires (nothing tidies
  after this pass, on purpose).
- **The short piece of a cut stem is a new wire** (from the old joint to the leg's new end). It
  is not selected, also where the stem was; the piece beyond the cut is the stem and keeps its
  selection (row `S1`).
- **A feed across more than eight moving pins is not slid.** The pass follows a run over eight
  pins of moving devices; with a ninth it slides nothing at that pin, the feed stays across all
  of them and the move is refused, as in the tree before (row `L1` holds eight and nine). With
  `fluid_enforce_invariants` 0 the move is made the way the tree before made it: the pin nearest
  the fed one comes off the feed by one slanted wire and the others stay on the feed's net. So
  with the refusal off a feed across nine pins still ends in another circuit, as it did.
- **The tie piece is one slide long, and the slide is not always one grid.** One grid where the
  first place is clean. Where the first row out holds other copper, a label or a pin at a place
  the pass would put a wire end, the next row is taken, up to six grids out; the cut is tried
  at up to six grids beyond the last moving pin, short of the piece's far end (row `Q3` holds
  the sixth place of the cut and the seventh, which is not tried). No row holds the sixth row
  out.
- **Where no place within those bounds is clean, the move is refused where the tree before made
  it with one slanted wire.** Measured on one arrangement (row `Q2`): two resistors moved
  together, the feed of one across the pin of the other and on to a label that stays, a wire of
  another net on the first row out beside the cut, and a device that stays standing in the rows
  beyond (the search never goes through a device that stays). With `fluid_enforce_invariants` 0
  that move is made as the tree before made it (one slanted wire, every pin on its net). The
  run that is another net's wire and the T on a pin of another net (rows `Q4`, `Q5`) are
  treated the same way: refused, and with the refusal off the tree before's wires. With the
  refusal off, in moves that neither tree makes right (each ends with pins off their nets, and
  with the refusal on each refuses them), more pins can come off their nets here than in the
  tree before, and a wire can be left slanted where the tree before's sheet was straight.
- **Second moves over the tree's own sheets that the tree before made and this one refuses**
  (two moves in a row, the first one's sheet each tree's own). With the user's form of the move
  (`m`), 6816 steps over 198 sheets: none. In the shorter probe that moves the SAME device
  again (30 sheets, the device back and 40 each of four ways): 10 of 445. They are
  rom2_sacell.sch, instance 23 up 10 and up 40, each then 40 to the left; comp_65nm.sch,
  instance 33 up 10, then 40 left; inst_sch_select/comp3.sch, instance 33 up 10, then 40 left;
  generators/my_inv.sch, instance 2 down 10, then 40 left; diode_1.sch, instance 2 moved 30 right
  and 20 up, then 40 down; test_ac_xyce.sch and test_ac.sch, instance 7 down 70, then 40 left,
  and instance 7 50 to the left, then 40 up. In all ten the tree before made the second move
  from a sheet that held its slanted wire after the first; given this tree's straight sheet
  after the first move, its binary refuses the second too. The sheet is left as it was and the
  move's sentence says so.
- **A free pin that comes down on copper that stood there is a landing, and the move is made.**
  Two resistors moved together, the feed of one lifted over the free pin of the other, then
  that other one moved back 40: its pin comes down on the feed (in one arrangement on the label
  that stands on it) and is on the feed's net after the move, with the refusal on too. The pin
  is moved onto copper that stood there before that move began, which the move's check takes
  as a landing everywhere (issues 1822, 1824); the pass lays nothing in that move. The tree
  before kept that pin free only by the slanted wire its first move had left. The device with
  ties and a label on a tied pin is treated by the same rule when it is moved along its column:
  a free pin that comes down on the device's own feed, on a wire that stays and passes the
  labelled pin, or on a pin of a device that stays and stands on the labelled pin, is on that
  net after the move. The tree before refused the last two (its own layout of the ties took a
  tied pin off its net there). Only the label, or sheet pin, that the move keeps on its short
  wire is no place to land (the paragraph above): that move is refused. A second move that
  brings a free pin onto a label that stayed in the move before is a landing again, and made.
- **With `fluid_enforce_invariants` 0 the move up the column onto the kept label is made**
  and does not keep the nets: the free pin ends on the label's net, a tied pin can come off
  it and a wire can be left slanted. The tree before did not keep the nets in that move
  either.
- **Ties, and a feed with a free far end that ends on the labelled pin.** The device 40 to the
  right and then 40 up: the second move is refused where the tree before made it (the feed
  stays, and a free pin would come down on its end); 40 right and 40 back leaves a tail of the
  feed beyond the pin. Nets are kept in both. With a name on the feed's far end, or the feed
  going on to something, the second move is made.
- **A tie AND a wire picked with the device on the labelled pin.** The label stays (the tie
  decides). Where the picked wire then lies over the label's place, 40 right and 40 back
  leaves the label 40 off its pin, on the wire, nets kept. The tree before left it on another
  pin of the device with a wire's free end beside it.
- **The last two of those with `fluid_enforce_invariants` 0** (test_ac_xyce.sch and
  test_ac.sch, instance 7 50 to the left, then 40 up): nothing refuses, the second move is made
  and ends in another circuit: the pins `m1.g`, `m3.d`, `m3.g` and `IBIAS.m` leave the net `GN`
  and are on net `0`. The cause is older than this pass and not its copper: the binary of the
  tree before, given the same straight sheet after the first move, makes the same second move
  with the same wires and nets.
- **With the plain form** (`xschem move_objects ... stretch`): LD2QHDX4stef.sch, instance 27
  up 10, then instance 26 40 to the right: the tree before left a slanted wire and changed nets
  there. xnor.sch, instance 16 up 40, then instance 18 40 to the right: refused now, made by
  the tree before.
- **A move the tree before refused only because its exit stub pulled a pin off its net is made
  now, with whatever else that move does.** Measured: xTAG-ucont.sch, U1 (the wide device) 50
  to the left: the stretched feed of one of its pins lies across the next pin, the pass finds
  no clean row within six grids of that body and lays nothing, and the move's own check takes
  the two pins on one net as a landing of the move itself (the tree before said the same
  `landing:` line and then refused for the pin its stub pulled off). Two pins of U1 that were
  on no net are on GND and V3_3 after it. With the plain form, on the same sheet, U2 moved a
  grid: made now, and the label that stood on its pin WP stays behind, as labels on pins do.
- **"Another net" is read from the wires' net labels as the last netlist of the move wrote
  them**, as the guard of the slid leg always did: two nets that both have no label at all are
  not told apart there, and the move's own check of the nets is what answers then.
- **A plain leg (no run) is not asked for a pin in the middle of its new line**, as before.
- **A move that falls back to its last resort still leaves slanted wires**: a device whose pin
  sits ON a through wire (no wire ends on the pin) is moved by the engine's last resort, which
  lays slanted wires by design. That is not this pass.
- **The rule for a rigid move looks at the copper at each pin, not at the whole selection.**
  A selection one device short of the whole sheet gets no stub at a pin whose leg and far-end
  wires all went along, where the tree before gave it one.

## Open

1. **Which selections count as rigid.** Built: per pin, the leg and every wire at its far end
   selected by the user and carried whole. The narrower rule (only when nothing on the sheet
   stays) keeps the stub at every pin of a selection one device short of the whole sheet; the
   wider one (any wire carried whole, also one the move took along by itself) was not built,
   because a wire the move takes along is what the stub is for.
2. **With `autotrim_wires` off, a feed across another moved device's pin whose far end cannot
   be taken along** is still refused (Limits). The cure is the cut one grid beyond the pin,
   made in the middle of the one wire.
3. **The whole sheet moved while armed for touching pins** (`stretch kissing`): on some sheets
   of the tree labels that stand on a device's pin are left behind though they were selected,
   and the move is then refused or is not the shifted sheet. Older than this issue and not of
   this pass; one such move was made before only because the stubs pulled the wires off the
   labels that stayed (the receipt names the sheet).
4. **What the pass does with the refusal off where it finds no clean place** (and beyond eight
   pins). Built: the slide of the tree before (the leg alone, the next piece left slanted), so
   that no pin is joined to the feed's net that the tree before did not join. The other way
   (slide nothing, as with the refusal on) leaves the crossed pin on the feed's net.
5. **A look on the designer's own screen**: a bar with a tap, the device at its end dragged
   sideways with `m`; two devices dragged together so that the feed of one crosses a pin of the
   other; select all and move. The rows with a real pointer ran on a private Xvfb.

## Rows

`tests/headless/test_exit_stub_no_slant_2393.tcl`:

- `F1` the fixtures as loaded.
- `T1` to `T13` the T: slid alone and cut (`T1`), the joint a proper one, also after a tidy by
  hand (`T2`), every fixture moved nine ways with both settings of `autotrim_wires` (`T3`), the
  stem the other way (`T4`), shorter than the slide (`T5`), as long as the slide (`T6`),
  slanted (`T7`), a slanted wire as drawn alone (`T8`) and beside a stem (`T9`), a pin whose
  normal lies (`T10`), a thick half and a thick stem (`T11`), stems both ways (`T12`), a plain
  corner as before (`T13`).
- `N1` the next move after a move at a T: the device again, the device at the stem's end, the
  label at the feed's other end; the refusal on and off give one sheet.
- `P1` to `P5` the feed across a moving pin: the pair of row S6 (`P1`), every far end (`P2`),
  the limit with `autotrim_wires` off (`P2b`), the next move (`P3`), the device's own pins
  (`P4`; where the wire label stands is not read, its net is) and what the move says there
  (`P4b`, display arm), a pin that is on the feed's own net (`P5`).
- `O1` to `O3` a moving pin of the leg's own net in the leg's line: another pin of the moved
  device itself (`O1`), a pin of another moved device (`O2`); each with the user's form of the
  move and the plain one, and the next move after it; the device with two ties along its pin
  column moved sideways and then along the column (`O3`).
- `O4`, `O5` a label nobody picked on a tied pin: on the middle tied pin of that device, the
  first move and the next (`O4`); on the bulk of the library's four-pin transistor with drain,
  bulk and source tied, moved and moved back to the loaded sheet (`O5`). In both the pin's
  label has a name of its own and is the first of the sheet, so the tied pins carry its name.
- `O6`, `O6b` the move up the column that would bring a free pin down on that label, or on a
  sheet pin there: refused, the sheet as loaded (`O6`), and what it says (`O6b`, display arm).
- `O7` a wire picked with the device that passes the labelled pin: the label goes with the
  pin, and 40 right and 40 back is the loaded sheet.
- `Q1` to `Q5` other copper, a label or a pin where the cut and the tie would land: seven
  arrangements made straight with the nets kept (`Q1`), the one with no clean place (`Q2`),
  the last place the cut is tried at and the one beyond it, the other net's comb with a device
  on it (`Q3`), the run that is another net's wire (`Q4`), the T on a pin of another net (`Q5`).
- `G1`, `G2` the Options toggle alone (`fluid_editing` off, `wire_exit_stub` on): the pass as
  it was (`G1`), the grab of the move as it was (`G2`).
- `L1` a feed across eight moving pins and across nine.
- `S1` the move again on what is still selected, back and further, after the T's cut, the
  run's cut and the rigid move.
- `W1` to `W4` the rigid move: the whole sheet (`W1`), its saved bytes against a move without
  the wires (`W1b`), one device short of it (`W2`), the selections that still get the stub
  (`W3`), the device with its leg and all wires at the far end (`W4`).
- `X1` the trace.
- `K1`, `K2` (display arm) the T and the pair with a real pointer and the key `m`; each read
  of the sheet waits for the thing it expects, with a bound.
- `E1` nothing of the suite is left in its scratch folder.

## Related

- Issue 2390: the bare joint of a thick and a plain piece, where the pass first declined; its
  two Limits about the T and about the feed across a moving pin end here.
- Issues 1823 and 1824: a wire the user's move put on a net stays (`fluid_leg_was_landed()`),
  asked for the leg and for every piece of its run.
- `doc/claude/WIRING.md` §4 (the pass's row), §7 item 24, §11 item 20.
- Receipt: `doc/claude/left_1915_batch/receipts/R15-B8b-fix.md`.
