# 2393 — The exit stub of a device moved with its wires leaves no slanted wire

**STAMP:** `v1 claim=fixed tree=396cca1f1 stamped=2026-12-25 fix=taken open=4`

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
- **The whole sheet selected and moved with its wires.** Stubs appeared at pins, wires were
  bent and, at every T, one was left slanted: the sheet after was not the sheet before,
  shifted.

## What it does now

**At a T the leg is slid alone and the stem is cut where it lands.** The wire at the pin (the
leg) is slid as before. Where a wire goes on in the leg's own line at its far end, nothing at
that far end is taken along. If a wire leaves the far end along the pin's normal, the way the
slide goes, at least as far as the slide (the stem), the leg's new end lands on it and the stem
is cut there: the piece from the old joint to the leg's new end keeps the stem's record, the
piece beyond is a new wire with the stem's attributes (a thick stem gives two thick pieces).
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
stays as it is, and a piece one slide long ties the slid part to it. Row S6 of
`tests/headless/test_move_landing_1822_1824.tcl` still holds its move as accepted, and its
sheet has no slanted wire. A move whose only fault was that slanted piece is made now: a
device whose pins stand in a column, its feed ending on a pin that stays, moved along the
column (the labels that stand on its other pins stay behind and those pins leave their nets,
which the move says in the Command window, as it says for every other move of that device
with the wires).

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
`... the run comes off a moving pin; its far end stays, a piece ties it to ...`.

**Unchanged.** A plain corner (no wire goes on in the leg's line) is carried as before. The
stock settings do not reach the pass (`orthogonal_wiring` off): every move there leaves the
bytes it left. Rotated or flipped moves do not reach it either.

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
- **A pin of a moving device that is ON the feed's own net, in the middle of a run, is passed
  like any other.** The run is slid off it, the move's own check of the nets sees that pin
  leave, and the move is laid again another way: it is made, nothing is slanted and every pin
  is on the net it was on, but the layout is not the stub's. The cure is to ask the START
  partition whether the pin was on the leg's net and to end the run there.
- **The pieces of a slid run stay pieces** until the next tidy of the wires (nothing tidies
  after this pass, on purpose).
- **The piece of a cut stem beyond the cut is a new wire.** It is not selected, also where the
  stem was.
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
4. **A look on the designer's own screen**: a bar with a tap, the device at its end dragged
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
  (`P4`) and what the move says there (`P4b`, display arm), a pin that is on the feed's own
  net (`P5`).
- `W1` to `W4` the rigid move: the whole sheet (`W1`), its saved bytes against a move without
  the wires (`W1b`), one device short of it (`W2`), the selections that still get the stub
  (`W3`), the device with its leg and all wires at the far end (`W4`).
- `X1` the trace.
- `K1`, `K2` (display arm) the T and the pair with a real pointer and the key `m`.
- `E1` nothing of the suite is left in its scratch folder.

## Related

- Issue 2390: the bare joint of a thick and a plain piece, where the pass first declined; its
  two Limits about the T and about the feed across a moving pin end here.
- Issues 1823 and 1824: a wire the user's move put on a net stays (`fluid_leg_was_landed()`),
  asked for the leg and for every piece of its run.
- `doc/claude/WIRING.md` §4 (the pass's row), §7 item 24, §11 item 20.
- Receipt: `doc/claude/left_1915_batch/receipts/R15-B8b-fix.md`.
