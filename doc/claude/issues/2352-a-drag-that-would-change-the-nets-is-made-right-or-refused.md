# 2352 — A drag that would change the nets is made with every pin on its net, or refused and said

**STAMP:** `v1 claim=fixed tree=4a341bf48 stamped=2026-12-18 fix=taken open=8`

Item B, part 4, of the fourth batch of the twelfth round of the batch
`doc/claude/left_1915_batch/`. Found by the second reader of part 3b
(`/home/analog/gbs15/driver/verify15_B3b.md`, section 2 and O1) and by that part's own repair
pass (its finding R1). Built under the user's standing delegation; the choices in it are the
driver's and the builder's, open for the user on the decisions page (card 871), which the
user has not answered. The receipt is `doc/claude/left_1915_batch/receipts/R15-B-fix.md`
(its heading for this part); the probes and their logs are in `/home/analog/gbs15/R15/B/p4/`.
Suite: `tests/headless/test_a_drag_never_changes_the_nets_unsaid_2352.tcl` (registered, both
lists).

## What a designer saw

The Cadence keys, fluid editing on, the bench `tb_bandgap` of the sky130 workarea: the block
`x1` has five pins on its left side, one grid pitch of 20 apart, a wire of 60 from each to a
net label, and a net label directly on its right pin.

1. Press on the block, drag it 20 down, let go. The wires follow; every pin is on its net.
2. Press on it again, drag it 20 down once more, let go.

After step 2 the pins START and CLK were on the net EN_N, VCC on an unnamed net and VSS on
VCC. Nothing was said, the sheet was marked modified, and the session log held the move as
any other (`xschem move_objects 0 20 kissing stretch deselect`). The same by the key `m`.
Measured by the window's events and by a real pointer on a private display.

Three more shapes ended the same way in a sweep of 5656 drags on three benches (70 of them
with other nets afterwards): the block with a wire drawn from a left pin into its own box,
dragged once; a flip in the middle of a drag (46 of 808); a net label that stands where its
wire meets a level run, dragged along its wire (16: the branch was cut from the run and two
devices' pins came apart). And a fifth by hand: a block with nothing on its right pin,
dragged by two pitches at once, whose labels were carried onto slanted wires at places off
the grid, where the netlist does not see them on the wire.

## Why

The END of a move (`move_objects()`, `src/move.c`) lays the wires three ways. A way that
changes which pins are on one net is taken back, and when the third is not clean either the
second is put back and kept ("last resort"). The END's last check
(`fluid_check_move_invariants()`) then refuses the move when it counts a net label on another
net or two pins of ONE device that came onto one net, and for that it needs the sheet it put
aside before the move. Two holes:

* **A move whose press put short wires at its pins could not be refused.** A press on a
  device whose pin stands on another device's pin, or on the inside of a wire, starts with
  `connect_by_kissing()` (`src/actions.c`), which pushes the move's undo step. The END
  therefore pushed none, and it put the sheet aside only beside its own push. In 54 of the 70
  trials the check counted 2 to 20 merges and had nothing to go back to.
  The twice-dragged block gets there by the tool's own doing: the END of the first drag
  carries the net label that stands on the far end of a pin's wire along the wire and, for
  one of the five, puts it down ON the block's pin. The second press finds a pin on another
  device's pin.
* **A pin that only left its net was counted and never refused.** The count of pins whose
  net changed (`fluid_last_move_disconnects`) was published and nothing else. The 16 label
  trials and the block dragged by two pitches have no merge at all.

## What is built

* `fluid_nets_changed()` (new, `src/move.c`), asked by `fluid_check_move_invariants()` before
  the START snapshot is freed: 1 when two pins that were on one net before the move are
  apart, 2 when two that were apart are on one net and the user's own move did not put them
  together (the picture of issue 1819, `fluid_user_joins()` and `fluid_joins_are_users()`:
  a pin or a wire the drag carries, landed on other copper, is the user's and stays), 0
  otherwise. Published as `fluid_last_move_net_change`. Two things are the user's own and
  are not asked:
  - a move that was not armed to keep what its pins touch (the word `kissing` on the move's
    line in the session log). Armed, driven by a real pointer and real keys: the plain drag
    that takes the wires along, with a flip in the middle too; with the Cadence keys the
    key `m` and Control-Shift-M; the typed line the session log writes for them. NOT armed,
    though the wires go along: Control-M, the Edit menu's "Move objects stretching attached
    wires" and a typed `xschem move_objects dx dy stretch`. Those three were not asked
    here and changed the nets unsaid; since issue 2355 they are asked too, with the one
    change that gesture makes by itself left out (Limit 4);
  - the JOINS of a selection turned in place (each of its wires turns about a pivot of its
    own, and the picture of issue 1819 leaves them out: row R23 of
    `tests/headless/test_move_rail_tail_1825.tcl`). A pin off its net is still asked there.

  A third thing was left unasked when this was first built, a net of which the designer
  carries a wire whole, and is asked again: no scene needs it. A wire picked whole and
  dragged off the pin it ends on by an armed drag is made, and the pin stays on its net,
  because the drag lays a new wire from the pin to it (row M1, a real pointer; the same
  row is green with and without that exclusion in the code).
* The END refuses on it as it refuses on a short: the sheet, the selection and the undo list
  are those of before the press, the sheet's `modified` mark and its autosave file are
  untouched. With `fluid_enforce_invariants` 0 nothing is refused, as before.
* A move whose press put short wires at its pins is refusable: the END puts the sheet aside
  for it too (with no push of its own), reads the note of the press's undo step before it is
  used up, and a refusal takes out the press's own short wires and puts the list back as
  the press found it. Only the press's own, told by the wire ids that the press stamped
  (`kiss_id_before`, `kiss_id_after`, two fields of the sheet's own context, `Xschem_ctx`,
  noted where `move_objects()` and `copy_objects()` call `connect_by_kissing()`): a wire
  or a line of no length that the sheet held before the press stays (row T7; a file can
  hold one), also a wire of no length that lies ON a pin of the dragged block, which the
  grab selects as it selects the press's own (row T8: lost when the press's wires were
  told by length and selection alone). The ids are the sheet's, so a press in another
  window while the move is in hand does not change them (row X1, two windows and a real
  pointer: lost while the ids stood in one place for all windows and a second way, by
  selection, took over; that second way is gone).
  One `u` after a refused second drag undoes the FIRST drag.
* The sentence. In the Command window, whole: `move refused: would short/merge nets --
  schematic left unchanged (set fluid_enforce_invariants 0 to override; to save a test case:
  Help > Debug > Start FLUID trace, then repeat the move). If you moved it just before: Undo
  that move, then make the whole distance in one drag. Else try another distance, or move
  it without its wires (Edit > Move objects: the wires stay where they are)`; where no
  short or merge is counted and a pin would only leave its net, `move refused: would take a
  pin off its net -- ...` with the same ending. In the status line of the sheet, short
  (`xschem::short_say`): `Move refused: it would change the nets; see the Command window`.
  As before, nothing is said where there is no display.
* The session log is as it was: a refused move is written as a move's line, and the line
  given again in a fresh xschem is refused again.
* **A move that is made and took a wire drawn to a free end says so** (it refuses nothing).
  `fluid_lost_free_ends()` (new), asked at the END's end before the START snapshot is
  freed: an end of a wire of before the move that the move did not take along, that no
  other wire touched and that stood on no pin, and that has no wire on it now. Published
  as `fluid_last_move_lost_ends`. Where the move is made and the count is not 0
  (`fluid_lost_end_said()`), the Command window is told, whole: `the move took a drawn
  wire: its free end at 1340,300 has no wire on it any more. Undo brings it back` (the
  place is the first such end's; `(and N more such ends)` follows it where there are
  more); the status line of the sheet says, short: `The move took a wire: Undo brings it
  back; see the Command window`. A flip in the middle of a drag is what does
  it: it lays the drawn wire onto the pin's own feed, or puts the pin down on the wire's
  free end (rows E1, E4; row P6 by a real pointer and a real Shift-F). A move that
  keeps the wire says nothing (row E2); a refused move says its refusal alone (row E3,
  and row E8 where the refused try itself left a free end bare). What the check leaves
  out has a row each, in a scene where that alone decides: an end that stood on a pin
  (E5: a pin dragged onto the label's pin at the end of its feed wire), an end where two
  wires met (E6: the corner of a route that goes with the pin), an end the move took along
  (E7: the wire picked with its device).
* Both short forms fit the status line's label in a window 960 wide with 20 px or more to
  spare (row B1, in the label's own font: the label 527 px, the refusal's short form 474
  px, the saying's 493 px on the private display).
* Tips of the day, topic `Wires on a dragged device`:
  `drag-that-would-change-the-nets-is-refused` and `move-that-took-a-drawn-wire-says-so`.

A drag with the Control key held (the device goes without its wires) and every move with
fluid editing off are not asked: what they do to the nets is the designer's own act.

Two more shapes, found by the closing read of part 3b
(`/home/analog/gbs15/driver/verify15_B3bc.md`, section 2), are refused the same way: the
block and a wire on its right pin picked together and dragged so that the wire is laid on a
wire of another net (pins of the block left their nets beside the designer's own short),
and the same two flipped by Shift-F in the middle of the drag (rows W1 and W2).

## What the sentence's ending names

No one gesture is the cure of every refusal (the second reading's table: eight scenes, each
refused gesture tried seven other ways by a real pointer and real keys). The ending names
three, in the order in which a designer is likely to need them; each was driven once more
by a real pointer for this file:

1. **A move made just before is undone, and the whole distance is made in one drag.** The
   common scene, a block nudged twice: on the bench's block, after the refused second drag
   of 20 down, `u` and ONE drag of 40 down is made with every pin on its net (rows T6 and
   P3 on the suite's copy of that block).
2. **Another distance.** The block with its wires drawn top to bottom, refused at 40 down,
   is made at 30 down (row P4; the second reading: 10, 30, 80 and 120 are made there).
   After the bench's first drag every other distance tried is refused too.
3. **The move without its wires**, by the Edit menu's entry `Move objects` (the label as it
   stands in `src/xschem.tcl`, the same in both key sets; the tip's proof holds it): made
   in every scene tried and never refused; the wires stay where they are and the pins that
   had them are off their nets, which is what that move asks for (row P5).

Undo alone, after a refused second drag, gives back the sheet of before the first (row T2).

## What a designer meets who moves a wire's end, or a wire, off what it stands on

Measured on the code before this issue and on the code with it, by the X server's own
pointer and keys with a designer's settings: five gestures in five scenes, each a voltage
source with a wire on its pin. Four of the moves tried differ. Each was made before with a
net changed and nothing said; each is refused now, the sheet as before it, with the sentence.

- **An end that stands on a pin, picked by a rectangle with Control held, then the key `m`
  and the end taken along its own wire, away from the pin**: refused (`would take a pin off
  its net`). Before: made, the pin left on no net.
- **An end that stands on the inside of another wire (a T), picked the same way, then the
  key `m` and the end pulled off that wire**: refused, the same sentence. Before: made, the
  device's pin off the net of the wire the end stood on.
- **A plain drag pressed on that T point.** The press takes the wire the end stands on, not
  the end; that wire dragged off the end is refused, the same sentence. Before: made, the
  pin off that net.
- **A wire pressed in its middle and dragged so that it comes to lie on a wire of another
  net**: refused (`would short/merge nets`). Before: made, the two nets joined by copper.

What makes the first two: the same pick, then the move that leaves the wires (the Edit
menu's `Move objects`; Shift-M with the Cadence keys). It is made, before and now, with the
pin left on no net, which is what that move asks for, and `u` gives the sheet back. Rows
B2251-L12 and B2251-L19 of `tests/headless/test_rectangle_line_2251.tcl` hold both sides
for the end on a pin: the key `m` refused and Shift-M made, in the session and in a fresh
xschem that replays the session's log. What makes the third: the same drag with Control
held (made, before and now). With `fluid_enforce_invariants` 0 in the session the first is
made as before (measured for that one only).

A press on an end that stands on a pin does not take the end, before or now: a click there
selects the pin, and a drag from there begins a new wire. The end is picked by a rectangle
round it with Control held. Taken sideways off the pin, by the key `m` or by the menu's
move, a wire is laid from the pin to where the end went and the nets are what they were.

A plain drag of a device follows the same rule, and whether it is made depends on where the
pins land: a gate of `xschem_library/examples/nand2.sch` dragged 30,30 is made with its wires
taken along, and dragged 40,40 it is refused, because its pins would land on other nets
(`tests/headless/test_cadence_drag.tcl` holds both).

## Limits

1. **The second drag is refused, not made.** The END has no route for it: the first drag
   leaves the five wires bent within 10 or 20 of the pins, and none of the three ways lays
   them for another 20 down with every pin on its net. A better route was not built (not a
   small change). How often a drag is refused where a designer may expect a move, in the
   sweep of 5656: 122 (52 before): 97 of the 808 flips in the middle of a drag, 17 of the
   2400 drags of a net label, 8 of the 2448 plain drags of a device. After a first drag of
   20 down, the drag back up by 20 is refused too; Undo is the way back.
2. **No one gesture is the cure**, and the sentence's ending says three things to try, not
   one promise (the section above).
3. **The first drag still carries the labels along the wires**, one of them onto the block's
   pin (row T1 holds it as it is). The nets are right, the picture is not the designer's:
   the labels stood on the far ends of the wires. Not built here.
4. **What is not asked stays as it was, door by door** (each driven by the second reading
   with a real pointer and real keys, the same on the code before this issue):
   - **Control-M, the Edit menu's "Move objects stretching attached wires", a typed
     `xschem move_objects dx dy stretch`**: the wires go along, the move is not armed, and
     as this issue left it a result that takes a pin off its net stood with nothing said
     (the suite's block drawn top to bottom, 40 down: two pins off their nets). **Cured by
     issue 2355**: these three are asked what the plain drag is asked and refused where no
     way keeps the pins, with a sentence whose ending is their own. One net change is that
     gesture's own and is still made unsaid: it adds no wire, so a pin that stood on
     another device's pin with no wire on that place leaves it.
   - Shift-M, the Edit menu's "Move objects", a typed `xschem move_objects dx dy`, the
     drag with Control held: the device goes without its wires; its pins are off them.
     That is what the gesture asks for.
   - Alt-M, the Edit menu's "Move objects adding wires to connected pins", a typed
     `xschem move_objects dx dy kissing`: only the wires at touching pins; the nets can
     change and nothing is said.
   - Shift-F and Shift-R on a selection in place (no drag): the wires are not taken.
   - Fluid editing off; a paste put down; a placement; a copy.
   - A join made by the router where the selection is turned in place.
5. **Rows of other suites that held such a move as made** are restated: rows R3, D12, D15,
   D18 and D20 of `tests/headless/test_free_end_stays_when_its_device_is_dragged_2326.tcl`
   (refused now; D15 is made with 60 down). Row T4 of
   `tests/headless/test_label_ride_net_1831.tcl`, whose route laid a link along the
   label's wires from a capacitor's pin on a net of its own, has that pin on the label's
   net from the start and is made with the check on; its old scene is row J1 of this
   issue's suite, refused by the second answer of the check alone.
6. **Without a display nothing is said.** The refusal is made all the same; a script reads
   `fluid_last_move_net_change` (0, 1 a pin off its net, 2 a join) after the move.
7. **A move given up** whose press put short wires at pins swept every wire and line of
   no length of the sheet, as before this issue (`kiss_take_back()` called
   `check_collapsing_objects()`), with no undo step. A plain CLICK on a block whose press
   puts a short wire is such a move (a press and a release in place), and a designer picks
   a block by a click far more often than he gives a move up. Measured on 18 December 2026
   by a real pointer on the bench `tb_bandgap` with a wire of no length on a pin of the
   block, one far from it and a point line: after one click on the block wires 25 to 23,
   lines 1 to 0; the same on the head before this issue. **Cured by issue 2355**: a move
   given up takes out its own press's wires and nothing else, by the ids above (rows K1 and
   P3 of `tests/headless/test_a_move_with_its_wires_never_changes_the_nets_unsaid_2355.tcl`).
8. **The saying of a taken wire sees a free end that is left with no wire on it, no more.**
   In the sweep of 5656 it says 15 of the 23 flips after which no copper leads from the pin
   to the drawn wire's free end (the block: 4; a pin or label put down on the wire's free
   end: 11), and nothing where the wire is kept. It does not see the other 8 flips (a net
   label flipped: a piece of the drawn wire is left on its free end, with both ends on
   nothing), nor the 60 drags of a net label with no flip that end the same way, nor an
   end that the move itself carried (a wire picked together with its device).
9. **The status line's label is what the status bar's other fields leave of the window.**
   Measured on the private display with the user's settings: 527 px in a window 960 wide,
   874 px in one 1307 wide (the window's width less 433 px). The saying's short form is
   493 px and the refusal's 474 px: in a window much narrower than 960 the end of either
   is cut, and the whole sentence is in the Command window.
10. **With the bars hidden the short sentence is not on the screen.** At the full-screen
    key's second step (the drawing area alone) the status line is not shown, so the short
    sentence of a refused drag or of a taken wire is seen only when the bars come back; the
    whole sentence is in the Command window. Not built here.
