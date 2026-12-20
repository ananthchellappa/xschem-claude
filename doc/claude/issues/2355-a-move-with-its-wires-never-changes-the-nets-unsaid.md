# 2355 — A move that takes the wires along and adds none is asked what the drag is asked; a move given up takes out its own press's wires and no others

**STAMP:** `v1 claim=fixed tree=6afceed04 stamped=2026-12-18 fix=taken open=8`

Item B, part 5, of the fourth batch of the twelfth round of the batch
`doc/claude/left_1915_batch/`. Found by the second reader of part 4
(`/home/analog/gbs15/driver/verify15_B4.md`, point 2 with H1) and by that part's closing
reader (`/home/analog/gbs15/driver/verify15_B4c.md`, "Limit 7 driven"). Built under the
user's standing delegation; the user's words for the round are "We just want to fail safe"
(8 December 2026). The choices in it are the driver's and the builder's, open for the user
(section Opens); the user has not answered them. The receipt is
`doc/claude/left_1915_batch/receipts/R15-B5-fix.md`; the probes and their logs are in
`/home/analog/gbs15/R15/B/p5/`. Suite:
`tests/headless/test_a_move_with_its_wires_never_changes_the_nets_unsaid_2355.tcl`
(registered, both lists).

## What a designer saw

Fluid editing on, the Cadence keys or the default ones. Three doors move a selection with
the wires on its pins and put no new wire anywhere: the key **Control-M**, the Edit menu's
**"Move objects stretching attached wires"**, and a typed
**`xschem move_objects dx dy stretch`** (also the line the session log writes for the first
two). Issue 2352 made the plain drag keep every pin on its net or refuse; these three were
not asked.

1. A block with five pins on its left side, a wire from each to a net label, the wires drawn
   top to bottom. Pick it, Control-M, a click on it, the pointer 40 down (two pitches of
   its pins), a click. The block went, two of its pins (A2 and A3) were off their nets, and
   nothing was said. The same by the menu's entry and by the typed line (the second
   reader's measure; rows R1 to R3 of the suite are red on the code before).
2. In a sweep of three benches of the sky130 workarea, each device and net label moved by
   each door by up to four distances (toward its wires, away, across, both): of 3232 moves
   by a door, 790 were made with a net changed and nothing said. In 480 of them the one
   change was the gesture's own (below). In the other 310 a pin lost the wire or the net it
   had: a net label that stands on a device's pin where the drawn wire starts too, moved
   along that wire (the wire's end went with the label and the device's pin was left with
   nothing); a net label on its wire with a wire drawn on from it, moved across (the label
   left its wire, and the device's pin lost the net's name); 16 moves of a source and a
   resistor whose pins stand on other devices' pins. The three doors gave the same counts.
   One shape was NOT in this sweep: its probe drew a wire from the pin before each move
   (`xschem wire` in `swd.tcl`), so a net label that stands on a device's pin with no wire
   was never moved as a designer has it. The second reading's sweep had it
   (`/home/analog/gbs15/driver/verify15_B5.md`, M1): of the 242 moves a door that it found
   refused "a pin off its net" on the code with this issue, 194 are a net label with no
   wire on its pin (34 of the 48 labels of the three benches) and 48 a label with a wire
   there. What the code does for that shape is the next section's table.
3. A plain CLICK on a block whose press puts a short wire at a pin (a pin of the block
   stands on another device's pin, or inside a wire): every wire and every line of no length
   that the sheet held was gone after the click, with no undo step. Measured by the closing
   reader of issue 2352 with a real pointer on the bench `tb_bandgap`: wires 25 to 23, lines
   1 to 0.

## What this gesture asks for by itself

It takes the wires on the pins along and adds none. So where a pin of a MOVING DEVICE stands
ON a pin of what stays, with no wire on that place, nothing holds the two together and the
moving pin leaves the other. That one net change is the gesture's own: it is what a
designer who reaches for this move, and not for the plain drag, gets everywhere (rows V5
and V6 of `tests/headless/test_drag_abort_backup_1716.tcl` hold as made a move that makes
it; rows O1 and O2 of this issue's suite).

A net label that stands on a device's pin, no wire there, is the same place seen from the
other side, and the two directions do not answer alike (rows N1 to N6 of the suite, each
by the typed line and by Control-M):

| what is moved | what the code does |
|---|---|
| the DEVICE, off the label | made, and since issue 2360 SAID (until then nothing was said): its pin leaves the label, and with it the net of that name (O1, O2; N5 and N6 where the name stands elsewhere too) |
| the LABEL, off the device's pin; its name stands nowhere else on the sheet | made, and since issue 2360 SAID (until then nothing was said): the pin and the label part (N3, N4) |
| the LABEL, off the device's pin; its name stands elsewhere too (in the rows: on a second label, which stands on a resistor's pin) | REFUSED, "would take a pin off its net", the sheet as before (N1, N2) |

Why the third is refused: a net's name goes with its label. The pin that STAYS is the
device's, and it would part from the other members of the net it was on, with nothing
said: a name taken off a net. That is not the gesture's own change (it is the moving
pin's leaving that is); it is the fault this issue is about. With a name that stands
nowhere else the device's pin has no other member to part from, and the move is made. The
refusal's cures work there: the move without its wires (the Edit menu's `Move objects`;
with the Cadence keys the key Shift-M, row N7) takes the label away, as that move asks;
the plain drag lays a wire from the pin to the label (the second reading's row
`A-sA1-label-D`). On the benches this is the bulk of what these doors refuse (the 194
above).

Everything else is not the gesture's own: a pin that leaves the wire it had, a pin that
leaves the other pins of its net otherwise, and two nets joined that the designer's move
did not itself put together. (Where the designer puts the moved pin DOWN is theirs:
Limit 10.)

## What is built

* **The three doors are asked the question of the plain drag** (`fluid_nets_changed()`,
  issue 2352), with the gesture's own change left out of it. The END of `move_objects()`
  reads `xctx->stretch_select` beside `xctx->connect_by_kissing` at its entry: a move that
  took the wires along is asked, armed or not. "Took the wires" is the grab's own mark,
  `xctx->stretch_grab_sel`: `select_attached_nets()` writes it when it raises
  `stretch_select`, 1 where something was picked then and 0 where nothing was (Limit 11). For the unarmed one
  `fluid_snapshot_partition()` calls the new `fluid_own_partition()`, which writes the
  partition to compare with (`fluid_g.own_id`): the nets of the START, with every moving pin
  that stands on a staying pin, no wire on that place, in a net of its own.
  `fluid_nets_changed()` compares with that where it is there.
* **A move that would change a net otherwise** goes the way of the plain drag: the END tries
  its ways of laying the wires and keeps the first that leaves every pin on its net; where
  none does, the move is REFUSED: the sheet, the selection and the undo list are as before
  the move, `fluid_last_move_net_change` is 1 (a pin off its net) or 2 (a join), the status
  line says `Move refused: it would change the nets; see the Command window`, and the
  Command window says the sentence below.
* **The typed command is the same move**: `xschem move_objects dx dy stretch` is asked and
  refused as the key is, a session log's line given again does what the gesture did (rows
  L1 and L2: in two processes), and a script reads `fluid_last_move_net_change` after it as
  after the plain drag's line.
* **A move given up takes out its own press's wires and nothing else.** `kiss_take_back()`
  (a move or a copy given up: Escape, a click in place, a drag out and back) now deletes the
  wires of no length whose ids the press stamped (`wire_doomed_kiss_stub()`, the ids the
  context keeps since issue 2352: `xctx->kiss_id_before`, `xctx->kiss_id_after`). It called
  `check_collapsing_objects()`, which takes every wire, line and box of no length or width.

## The sentence of a refusal by these doors

In the Command window, one line (the first half is the plain drag's; the ending is this
door's):

    move refused: would take a pin off its net -- schematic left unchanged (set fluid_enforce_invariants 0 to override; to save a test case: Help > Debug > Start FLUID trace, then repeat the move). Try a plain drag, or another distance, or move it without its wires (Edit > Move objects: the wires stay where they are)

Where all that was picked is net labels, the ending names the same three things with the
move without its wires FIRST (rows N1 and N2 hold that order; rows R1 to R3 hold the order
above for a block):

    move refused: would take a pin off its net -- schematic left unchanged (set fluid_enforce_invariants 0 to override; to save a test case: Help > Debug > Start FLUID trace, then repeat the move). Try to move it without its wires (Edit > Move objects: the wires stay where they are), or a plain drag, or another distance

The reason for the other order: a plain drag of a net label that sits on a wire mostly
leaves the label where it was (Open 1), so for a label the move that leaves the wires is
the one that does what was asked.

The plain drag's ending ("If you moved it just before: Undo that move, then make the whole
distance in one drag ...") is not said here: this move is refused at its first try too, with
no move before it. What the ending names, each driven on the suite's scenes:

1. **A plain drag.** It lays a wire where a pin stands on a pin, so it is made where this
   move is refused for that reason: the block with a net label on its right pin, 20 down,
   refused by Control-M, made by the plain drag with every pin on its net (row W2). In the
   sweep, the plain drag's line (`xschem move_objects dx dy kissing stretch`) makes every
   one of the 310 moves that a door made before and refuses now, each with every pin on
   its net.
2. **Another distance.** The block of point 1 above, refused at 40 down: 20, 60, 80 and 120
   down by Control-M are each made with every pin on its net (row W1).
3. **The move without its wires**, by the Edit menu's entry `Move objects` (the label as it
   is in both key sets), or a typed `xschem move_objects 0 40`: made, the wires where they
   were (row W1). With the Cadence keys its key is Shift-M: driven by that key on the net
   label of row N1 after its refusal by Control-M, made, the wires where they were (row
   N7).

## Measured: the sweep by the three doors

Three benches (`tb_bandgap`, `bandgap_opamp`, `test_comparator`), the user's settings, the
user's start line on a private display; every pin's net read before and after each move.
Probe `/home/analog/gbs15/R15/B/p5/probes/swd.tcl`, logs
`/home/analog/gbs15/R15/B/p5/logs/swd_*_before.txt` and `swd_*_after1.txt`. The three doors
gave the same figures, so one column a state:

| of 3232 moves by a door | the code before | now |
|---|---|---|
| made, every pin on the net it had | 2411 | 2411 |
| made, the gesture's own change and no other | 480 | 480 |
| made, a pin off its net or its wire beyond that, nothing said | 310 | 0 |
| refused | 31 | 341 |

No move made by any door joined two nets, before or now. The 31 refused before were refused by
the older count of shorts.

## Limits

1. **The 310 are refused, not made.** For this door the END finds no way to lay the wires
   that keeps the pins: nothing may be added at a pin, and that is what these moves need
   (the plain drag, which adds the wire, makes all 310). No better route was built.
2. **No one thing the sentence names is the cure of every refusal.** The block of point 1
   (40 down) is refused by the plain drag too (issue 2352, Limit 1); another distance or
   the move without its wires work there. The sweep's 310 are all made by the plain drag.
3. **The gesture's own change is made; since issue 2360 it is said.** (Until then: not
   said.) One line in the Command window names the pin, a short one stands in the status
   line, and a script reads `fluid_last_move_pins_left`
   (`doc/claude/issues/2360-a-pin-that-left-its-net-by-a-move-with-its-wires-is-said.md`).
   480 of 3232 moves by a door part a pin
   from the pin it stood on, as before this issue, with no line anywhere then. The pin that
   the line names is the one whose net changed: the moving device's pin, or the pin of the
   device that STAYS where a net label is moved off it or carried away from it (one
   exception, issue 2360's Limit 3: a label whose name has the form of an automatic name,
   `lab=#net7`, moved off a device's pin: the line names the label's own pin). A net label
   moved off a device's pin is made the
   same way only where its name stands nowhere else; where it stands elsewhere too the
   move is refused (the table of "What this gesture asks for by itself"), so that no name
   is taken off a net unsaid.
4. **Without a display nothing is said.** The refusal is made all the same; a script reads
   `fluid_last_move_net_change`.
5. **The other doors of issue 2352's Limit 4 are as they were**: the move without wires
   (Shift-M with the Cadence keys, the Edit menu's "Move objects", a drag with Control),
   the move that only adds wires at touching pins (Alt-M, "Move objects adding wires to
   connected pins", a typed `kissing` alone), a turn or a flip in place, fluid editing off,
   a paste, a placement, a copy.
6. **A move that is MADE still runs the cleanup of objects of no length**
   (`check_collapsing_objects()` in the END of `move_objects()` and of `copy_objects()`, in
   the END's passes that lay wires, and when a sheet is loaded unless it is loaded as it
   is). A wire of no length that the sheet holds stays through a click now, and goes at the
   next made move.
7. **Measured, not built: the END of a move left in hand after a press in ANOTHER window.**
   The key `m` on the block in one window, then a drag, a click or a second `m` in a second
   window, then the click that puts the first move down: the END runs without its START
   state and is refused by the older count ("would short/merge nets"), also where the move
   alone is made right (20 down). Seven runs on the code before this issue and seven on
   this one: the same answers, no net changed unsaid in any. The state of a gesture is one
   for all windows; older than this issue and issue 2352.
8. **Measured, not built: the letters the Edit menu shows beside its move entries.** With
   the Cadence keys the menu shows `M` beside "Move objects" and `Shift+M` beside "Move
   objects adding wires to connected pins"; there the key `m` is the move WITH the wires
   and Shift-M the move without them (Alt-M adds the wires). `Control+M` beside the
   stretching entry is right in both sets. The menu's letters do follow the key set where a
   key was moved in the key table or by the form's own bindings (three entries of the Edit
   menu differ from the default set's: Cut, Toggle Case, Push symbol); the keys `m` and
   Shift-M change their job inside `handle_key_press()` by `cadence_compat`, which that
   sync does not see. The refusal's sentence names the entry by its label, not by a key.

9. **A WIRE picked whole and moved by these doors off what it was connected to is
   refused**: a pin would lose its net. This door takes the wires along and adds none, and
   a move by it that leaves a pin with no net is the fault this issue is about, whoever
   picked what (the driver's choice of 18 December 2026). The sentence names both things a
   designer can have meant: the plain drag, which lays a wire from the pin to the moved
   wire (issue 2352's suite, row M1), and the move without its wires (Edit > Move objects),
   which takes the wire away and leaves the pin, as that move asks. Measured on the four
   scenes of `tests/headless/test_label_ride_net_1831.tcl` (a wire with its net labels
   moved off a resistor's pin: C2, C3; a rail of two pieces moved off the wire that taps
   it: C7.1, C7.2): this door is refused in all four with the sheet as before; the move
   without its wires makes all four, the labels gone with the wire and the pin on no net;
   the plain drag's line makes C2 and C3 with the pin still on its net, and is itself
   refused for the rail (as it was before this issue). Those rows held the move by this
   door as made; they now hold the refusal (C2r, C3r, C7.1r, C7.2r) and, under their old
   names, the labels going with their wire by the move that is made. Where no pin would
   lose its net this door still takes a wire picked whole with its labels (row C7f there).
10. **Where the moved pin is put down is the designer's own, and is not said.** A pin that
   leaves the pin it stood on (the own change) and is put down on another net's copper is
   made with nothing said: a pin that the move carries, landed on other copper, is the
   user's and stays (issue 2352's rule for the plain drag, `fluid_joins_are_users()`); the
   same on the code before this issue. The second reading counted 3 such moves of 1470 a
   door on the three benches.
11. **Control-M pressed with NOTHING picked, then a click on a device: see issue 2357.**
   Until issue 2357 that click picked the device up without its wires: the device went
   alone, its pins off their nets, nothing was said, and the move was not asked (the wires
   are taken when Control-M is pressed, and nothing was picked then), with the Cadence
   keys and with the other key set. Since issue 2357
   (`doc/claude/issues/2357-a-waiting-move-takes-the-wires-of-its-pick.md`) the click
   that picks takes the wires of what it picks, and the move is asked like every move of
   these doors: made with every pin on its net, or refused (rows C1 and C2 here, turned;
   row RD2245-M7 of `tests/headless/test_log_ends_as_session_2241.tcl`, turned: the
   session log's line of it carries `stretch` and, given again, ends as the session did;
   the doors and the cases of that click:
   `tests/headless/test_a_waiting_move_takes_the_wires_of_its_pick_2357.tcl`).

## Opens (each a choice a designer can see)

Chosen by the driver on 18 December 2026 for points 1 to 3, with the reason; the user has
not answered any of them.

1. **What counts as the gesture's own change is narrow**: the pin of a MOVING DEVICE on a
   pin that stays, with NO wire on that place. Where a wire ends on that place too (a net
   label put on a device's pin at the start of the drawn wire), the move that would leave
   the device's pin with nothing is refused, though before this issue it was made. The
   wider reading (any pin on a pin may part) would make those moves and leave a pin with no
   wire and no name. *Chosen: the narrow one.* A net label moved off a device's PIN it
   stands on would take the net's name off that pin, with nothing said: it is refused
   where that name stands elsewhere too, and made where it stands nowhere else (no pin
   leaves another: rows N1 to N4). A net label that sits on the MIDDLE of a wire, moved
   off it, is refused whatever its name: the label's own pin would leave the pins on that
   wire, and a wire on the place is not the gesture's own change (rows S3 and S4: a label
   inside a run of wire, its name nowhere else; the closing read's rows for one on the
   middle of a single wire, by the typed line and by Control-M).
   Moved ALONG its wire such a label is made, and on a wire's END the end goes along with
   it (the second reading's table). What takes a refused label off is the move without
   its wires, and the sentence names it first when all that was picked is net labels (a
   label picked together with a device gets the other ending: row N8). The plain drag lays
   a wire where the label stood on a device's PIN; for a label that sits on a WIRE the
   plain drag
   mostly leaves the label where it was and says nothing (the second reading: of 48 such
   moves the label ended where the drag put it in 9, where it was in 33, elsewhere on its
   wire in 6). That drag is older than this issue, has a card of its own, and is not built
   here.
2. **Refused, where a designer may want it made right** (Limit 1): where this move would
   be refused it could do what the plain drag does (lay the one wire); in the sweep that
   makes all 310. *Chosen: refused, with "Try a plain drag" first in the sentence.* This
   door adds no wire; a door that added one would be the plain drag under another key.
3. **The gesture's own change is not said** (Limit 3). A line in the status bar ("the move
   took pin Z off the pin it stood on") would tell; none was built. *Chosen: not said.* The
   two pins stood on each other with no wire, and the designer sees them part.
   *Changed on 19 December 2026 (issue 2360, the driver's choice): SAID.* The move is
   made as before; the Command window names the pin and what to do, the status line
   points there. The question stays the user's: said, or not said, or refused.
4. **The ending names the plain drag first**, except where all that was picked is net
   labels: there the move without its wires comes first. The plain drag is the cure of the
   refusals that come from a pin on a pin, not of the others (Limit 2).
5. **Every move that takes the wires along unarmed is asked**, not the three doors alone:
   with the default keys the key `m` when `enable_stretch` is on, and a script's
   `xschem move_objects start ... stretch`, run through the same END. Not driven here.
   Asked only where the wires were taken of something picked: a door that waits for its
   click takes none and is not asked (Limit 11; untrue since issue 2357,
   `doc/claude/issues/2357-a-waiting-move-takes-the-wires-of-its-pick.md`: the click of
   such a door takes the wires of what it picks, and that move is asked).
6. **A wire or a line of no length now stays through a click** (Limit 6). A designer cannot
   see such an object; `check_collapsing_objects()` still takes it at the next made move.
7. The END after a press in another window (Limit 7): card 922.
8. The Edit menu's letters under the Cadence keys (Limit 8): card 923.
