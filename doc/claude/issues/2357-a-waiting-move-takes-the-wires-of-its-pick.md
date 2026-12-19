# 2357 — A move that takes its wires along, asked with nothing picked, takes the wires of what its click picks

**STAMP:** `v1 claim=fixed tree=c7b1e6b14 stamped=2026-12-19 fix=taken open=3`

Item B, part 6, of the fourth batch of the twelfth round of the batch
`doc/claude/left_1915_batch/`: the second step of Limit 11 of issue 2355
(`doc/claude/issues/2355-a-move-with-its-wires-never-changes-the-nets-unsaid.md`). Built
under the user's standing delegation; the ruling is the driver's, on the user's words for
the round, "We just want to fail safe" (8 December 2026). The choices in it are the
driver's and the builder's, open for the user (section Opens); the user has not answered
them. Receipt: `doc/claude/left_1915_batch/receipts/R15-B6-fix.md`; probes and logs:
`/home/analog/gbs15/R15/B/p6/`. Suite:
`tests/headless/test_a_waiting_move_takes_the_wires_of_its_pick_2357.tcl`.

## What a designer saw

Nothing picked. Control-M (Edit > `Move objects stretching attached wires`), a click on a
device, a click where it goes. The device went WITHOUT its wires: its pins were off their
nets, nothing was said, and the move was not asked what issue 2355 asks of a move with its
wires. The same device picked first, then the same key, went with its wires and was asked.
With the Cadence keys the key `m` waits for a click too, and its click took the wires.

Why: these doors take the wires when the key is pressed (`select_attached_nets()`), and
nothing was picked then. The click that picked the device up
(`check_menu_start_commands()`, callback.c) began the move with what it had picked and no
wire. The mark `xctx->stretch_grab_sel` (issue 2355) recorded that the grab had run on
nothing, and the END left such a move unasked.

The doors, measured on the code before (receipt, table (a)): Control-M and the Edit menu's
entry with both key sets, a typed `xschem move_objects stretch`, and with the default keys
the key `m` when `enable_stretch` is on, all went without wires and unsaid. Control-Shift-M
and a typed `xschem move_objects kissing stretch` added five short wires at the block's
pins instead of taking its wires, and on a block with its wires 20 apart they were
refused at one pitch and at two.

## What is built

One arm in `check_menu_start_commands()`, in the branch of a move that waits
(`MENUSTARTMOVE`), after the pick: where the engine's mark is up and the grab's mark says
that nothing was picked at the door (`xctx->stretch_select && !xctx->stretch_grab_sel`),
the grab is run again, now on what is selected, and the move's note for the session log is
set (`xctx->move_took_wires`). `select_attached_nets()` then writes the grab's mark 1, as
it does for a device picked first, and the END that issue 2355 built asks the move. No
second copy of that question, no new sentence, no new field.

A second thing, found while the click was measured with Shift held, in the same branch:
**a click that finds the move it armed already under way puts that move down.** The
release that takes the wait down asks for a plain click; after a first click with Shift
held the wait still stood, and the next click began the move a second time from where
the first had brought things. The first distance was kept without the END: by Control-M
with the block picked first, 40 down, the block stayed 40 lower, the nets were not the
ones of before, nothing was said, and the session log held no line of that distance
(measured on the code before; by the key `m` of the Cadence keys the block stayed 40
lower too, with one refusal said). Now the wait goes down at that click and the click
falls through to the put-down of the move under way, which is asked like every other
(rows B10, B11, L6: Control-M with nothing picked and with the block picked first, the
key `m` of the Cadence keys, the key `m` of the default keys with `enable_stretch` on).
The branch is the one of every door of a move that waits, the plain `Move objects`
among them (row B12: put down 40 lower, its wires where they were, as that door moves).
The put-down itself may come with Shift still held: put down, nothing waits (row W1).

**The other ways to that early return** (second reading,
`/home/analog/gbs15/driver/verify15_B6.md`, point 2; rows W2, W3, W5). The wait of a move
and a thing in hand stand together not only after a first click with Shift (a click with
Ctrl held picks nothing and begins no move):

- a door that waits is chosen while a move or a copy is in hand: the keys ask for nothing
  in hand themselves, but the Edit menu's entries and the typed line go through
  `leave_draw_for_move()`, which leaves a thing in hand alone, and then raise the wait;
- a thing is taken in hand while a move waits (`xschem place_symbol`: the wait stays up
  beside the placement);
- a script's `xschem move_objects start` while a move waits.

In each the click puts down what is in hand (the symbol is placed by that click; before,
it was not), and the wait goes down with the bit its door raised for the session log
(`MENUSTARTNETS`), so that `ui_state2` after the put-down is what every put-down leaves
(rows W2 and W8; in the second reading 65792 stood there where 256 stands otherwise).

**The door that takes the wires, chosen with a thing in hand, takes none** (the
`move_objects` arm of `scheduler()`, scheduler.c; rows W2, W7, L8). Edit > `Move objects
stretching attached wires`, or `xschem move_objects stretch` typed, ran its grab on what
was in hand: with a move WITHOUT its wires in hand the click put the block down with
wires nobody had in hand, and the move's line said nothing of them; with a copy in hand
five wires ran from the original's wire ends to the copy's pins; with the move of `m` in
hand the five wires stayed picked after the put-down. Given again, each log made another
sheet (the closing read, `/home/analog/gbs15/driver/close15_B7.md`, F2 and F3). Now,
while a move or a copy is in hand, that door takes no wire and says one line in the
Command window: `move with its wires: not now, a move or a copy is in hand. The next
click puts it down as it is; then choose this entry again`. The wait is raised as
before and the next click puts down exactly what was in hand. A typed line goes into
the session log as a comment (`# declined: xschem move_objects stretch`): given again
it would find nothing in hand and take the wires. The lines given again in a fresh
xschem make the session's sheet (row L8). The line is said in the Command window alone:
while a thing is in hand the status line is that gesture's readout. The word `kissing`
of the same door is dropped with it (rows W9, L9; Limit 3).

**The same for a copy that waits** (`MENUSTARTCOPY`: the key `c` with nothing picked,
Edit > `Duplicate objects`, `xschem copy_objects` typed). Its click picked the object up
and began the copy; with Shift or Ctrl held at that click (for a copy a click with Ctrl
picks) the wait still stood, the click where the copy should go began the copy AGAIN
from there and the copy stayed in hand. Now that click puts the copy down where it is
made (rows W4, L7: one device more, nothing in hand, nothing waits; the log holds
`xschem copy_objects 0 80`, and given again in a fresh xschem it makes the same sheet).
Both arms ask for a move OR a copy in hand, so the two kinds beside each other end the
same way: a symbol taken in hand while a copy waits is placed by the click (row W3;
before, a copy of it began and Escape took the symbol away); a copy in hand with a move
that waits beside it is put down (row W5; before, a move began beside the copy); a move
in hand with a copy that waits beside it is put down and asked (row W5; before, a copy
began beside the move).

What follows, by the suite's rows:

- Every door above with nothing picked: the click on a device takes the wires on its pins
  (the block of the suite: six things picked, no wire added). 20 down is made with every
  pin on the net it had; 40 down is refused with issue 2355's sentence, the sheet as
  before (rows D, P by real keys and a real pointer).
- The sentence's ending is the door's own, as for a device picked first: by the doors that
  add no wire "Try a plain drag, or another distance, or move it without its wires ...";
  by Control-Shift-M and `kissing stretch` the ending of a move that adds wires.
- A wire picked by the click takes the wire that ends on it; a net label on a wire's end
  takes that end; a net label that stands on a device's pin with its name elsewhere too is
  refused, and the sentence names the move without its wires first (rows B1 to B3; issue
  2355's rules for the same things picked first).
- A click on the empty sheet ends the wait and picks nothing, as before; a text or a box
  on the pin layer is picked alone, there is no wire to take (rows B4, B5).
- After a refusal the device is the one thing picked, no move is under way and none
  waits, with `persistent_command` on and off; the status line says the short sentence
  and the Command window the whole one; a click on the empty sheet lets go; `u` takes
  back the step made before the gesture; Delete takes the device alone (rows C1 to C3).
  This is what the click of the Cadence `m` leaves, and what Control-M leaves for a
  device picked first.
- The session log: the move's line carries `stretch` (`xschem move_objects 0 20 stretch`;
  `kissing stretch` by Control-Shift-M), also where the start is a typed line of the log:
  a start with nothing picked takes no wire when it is given again, the move's line does.
  The lines given again in a fresh xschem end as the session did, made or refused (rows L1
  to L4).
- A log the older form wrote (the click's line, then `xschem move_objects 0 40` with no
  word) given again by this code ends as the session that wrote it ended: the device 40
  lower, the wires where they were (row L5). A line with no word takes no wire, then as
  now, and such a move is not asked.

Rows of other suites that held the old form are turned: `D2355-C1` and `D2355-C2`
(issue 2355's suite), `RD2245-M7` and `RD2245-M13`
(`test_log_ends_as_session_2241.tcl`), `RB2225-P17`
(`test_log_pickup_and_clicks_2225.tcl`).

## Limits

1. **With `enable_stretch` on, Control-M is the move WITHOUT the wires**, by that
   setting's own rule, also with nothing picked (row B9). The key `m` is there the move
   with the wires, and its click takes them.
2. **A copy that waits takes no wire at its click** (`xschem copy_objects stretch` typed
   with nothing picked; no key and no menu entry has it): the copy goes alone and its line
   has no word, as before (the second reading's rows `C-typed-stretch`,
   `C-typed-stretch-shift`).
3. **A door that waits, chosen from the Edit menu or typed while a thing is in hand, still
   RAISES its wait** (the keys do nothing then); the next click puts down what is in hand
   and the wait is over. This holds for the move of `m` in hand, for a move without its
   wires in hand and for a copy in hand, and for each the door that takes the wires takes
   none and says so (rows W2, W7): after the put-down the block alone, or the copy alone,
   is what is picked, and no wire is added or moved that was not in hand. To move it
   with its wires the entry is chosen again after the put-down. The word `kissing` at
   the same door (Edit > `Move objects adding wires to connected pins`,
   `xschem move_objects kissing` and `kissing stretch` typed) is dropped the same way and
   the same line is said (rows W9, L9). Measured first: armed on a thing in hand the word
   added no wire and the sheet was right, but the put-down's line carried `kissing`
   (`xschem move_objects 0 20 kissing`, `xschem copy_objects 0 80 kissing`) and the
   lines given again made another sheet (`/home/analog/gbs15/R15/B/p8/kissing.txt`).
   The copy door's own words (`xschem copy_objects kissing`, `stretch`,
   `kissing stretch`, typed with no distance and a thing in hand) are dropped the same
   way, in the `copy_objects` arm, with the line `copy with its wires: not now, a move or
   a copy is in hand. The next click puts it down as it is; then choose this entry
   again` (rows W10, L10). Measured first
   (`/home/analog/gbs15/R15/B/p8/copywords.txt`): with `stretch` the door's grab ran and
   the wires changed at the put-down; the put-down's line carried `kissing` wherever the
   typed line had it; the lines given again made another sheet in four of six scenes
   and left a copy waiting in three. Left as it is: a door with NO word chosen with a
   thing in hand (`xschem move_objects`, `xschem copy_objects`) raises its wait and
   says nothing; the next click puts down what is in hand (rows W2, W5).
4. **An older log's line with no word** moves without wires and is not asked, as the
   session that wrote it did.
5. **What Control-Shift-M does with nothing picked has changed more than the rest, in both
   directions**: it used to add short wires at the pins and leave the wires; it now takes
   the wires as it does for a device picked first. A move it refused before (one pitch on
   the block) is now made with every pin on its net; and a move it made before with the
   nets as before can now be refused. The second reading's sweep by Control-Shift-M (980
   trials on three benches): made on both 940, refused on both 21, refused before and
   made now 12, made before with the nets as before and refused now 7 (net labels on a
   wire of `tb_bandgap`, 20 or 40 down: what the same door gives with the label picked
   first). With nothing picked and with the device picked first the door now agrees in
   979 of the 980.
6. **With `fluid_enforce_invariants` off nothing is refused**, by this door as by every
   other: the click takes the wires, the move is made, and where pins change their nets
   the count is published (`fluid_last_move_net_change`) and nothing is said.
7. **With `fluid_editing` off the click takes the wires and nothing is asked**, as with
   the device picked first: in the second reading's 100 moves by Control-M on
   `tb_bandgap` the click took the wires in all 100, and 34 changed a net with nothing
   said, the same 34 as with the device picked first (before this issue: 76 of 100, the
   device alone). The question of issue 2355 belongs to `fluid_editing`.

## Opens (each a choice a designer can see)

1. **What is selected when the click comes counts, not only what the click itself picks.**
   Nothing picked at the key; while the move waits, things are selected another way (a
   typed line, Ctrl-A); then the click: the wires of all that is selected are taken, and
   the move's line carries `stretch` (rows B7, RD2245-M13). *Chosen: taken*, as the
   click of the Cadence `m` does. The narrower reading (only what the click itself picks)
   would leave such a selection moved without its wires, with nothing said. That narrower
   reading was issue 2245's written sentence ("the word follows what the key took, not
   what is selected when the click comes", its row M13); it is replaced here, and issue
   2245's file says so.
2. **After a pick with Shift held the next click puts the move down**, by every door of a
   move that waits. Before, that click began the move again and a third click ended it
   (with the first distance kept unasked). *Chosen: put down and asked*, as after a
   plain pick. Nobody asked for this change; it was found in the measurement and the
   promise of this issue is not true without it. A click with Ctrl held on a move that
   waits is no pick, as before (row B10).
3. **A copy that waits is put down by the click after a pick with Shift or Ctrl held, and
   a thing in hand is put down by the click of a wait of the other kind.** Before, the
   copy began again and stayed in hand; a move began beside a copy in hand, a copy beside
   a move in hand. *Chosen: put down* (the driver's choice for the copy, as the move's
   sibling; the builder's for the two kinds beside each other, rows W3 and W5). The other
   reading keeps the older form for a copy: a third click ends it. With a thing in hand
   the door that takes the wires takes none and says one line (the driver's choice after
   the closing read; rows W7, L8); the other reading there is that every Edit entry and
   typed line of a move or a copy does nothing while a thing is in hand, as the keys do.
