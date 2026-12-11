# 2178 — `u` says one sentence when the undo list could not be kept across ASE-L's trip, or a thing in hand was given up by it

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-11 fix=taken open=1`

Item G of the twelfth round of the batch `doc/claude/left_1915_batch/`: the card
`u-says-nothing-when-the-undo-list-could-not-be-kept-across-ase-ls-trip` of the round's
decision page, taken by the user on 2026-12-10 with `say` ("One sentence in the status line
and the Command window at that `u`", as issue 2048 says one after a way up). First written
down as Open 2 of issue 2118. Receipt: `doc/claude/left_1915_batch/receipts/R12-G-fix.md`;
probes and logs in `/home/analog/gbs15/R12/G/`. Suite:
`tests/headless/test_u_says_why_after_ase_trip_2178.tcl` (registered, both lists).

## What a designer did and saw

Inside a block made editable, a wire drawn. A device clicked, Ctrl-c, Ctrl-v: its copy hangs
on the pointer. In the ASE-L window, Results > `Highlight Non-Converged Nodes`, after a run
whose log names nodes that did not converge: ASE-L takes the design window up to the design
and back down into the block. The copy is gone. `u`: nothing changes, the wire stays, and
nothing was said (measured on the code before the round: the suite's rows `G2178-H1`, `H2`,
`H3` and `H5`, red there; in the user's form at 1366x768, `logs/u8_b.txt`). The same `u`
with no word:

- when the block did not come back as it was left (its unsaved mark had been taken off by a
  script, so the trip read the saved file);
- when the undo was switched to the other kind, or off, while the window was away.

Since issue 2118 the block's undo list is kept across such a trip; these are the cases where
it cannot be given back.

## What it does now

The trip is as it was and says nothing. The next `u` on that sheet says one sentence while
its undo list is still empty: the short form in the status line, the whole sentence with the
sheet's name in the Command window (and on stderr, also with no display). As the product
prints them, on the suites' block `blk.sch`:

- a thing was in hand when the trip started (with or without an edit before it):
  `Undo: nothing to take back after ASE-L went up and back: a thing in hand was given up.`
  and, whole,
  `Undo: nothing to take back on blk.sch after ASE-L took this window up to the design and back: a thing in hand was given up. Edits made from now on can be undone.`
- the sheet did not come back as it was left:
  `Undo: nothing to take back after ASE-L went up and back: this sheet may not be as it was left.`
- the undo was switched meanwhile:
  `Undo: nothing to take back after ASE-L went up and back: the undo was switched meanwhile.`

**Where it is read.** The short form is in the status line at the bottom of the schematic
window. The whole sentence is in the Command window, which `u` does not bring to the front:
Alt+F5 (Tools > `Raise CIW window`) shows it. With the window as the user's settings open it
(1307x1040) the status line is under the edge of a screen 768 lines high and cut through on
one of 1080 lines; there the window is made smaller first, or the sentence is read in the
Command window. That is the window's own geometry and holds for every status-line sentence
of the editor.

**A second trip before the `u`.** From inside a block every press of Netlist, Run or
Recreate is a trip. A trip that starts while the sentence waits (this window, this level,
this sheet, the list still empty) gives it back at its end: `u` after two or more presses
still says why. Nothing is said during the trip. A trip that itself gives something up says
its own, newer reason; a trip made with a step on the list keeps that list and `u` takes the
step back, with no word.

`u` pressed again says it again, for it is still true. `U` says nothing. After an edit of
one's own `u` takes that edit back and the sentence is not said any more. Where the list was
kept, where there was no step and nothing in hand, and on the bench itself (no trip is made
from there) nothing is said.

## The cause and the cure

The trip puts the undo list of the sheet it leaves from aside (`undo_trip_park()`,
`src/save.c`) and asks for it back at its end (`undo_trip_back()`); in every doubt the list
is given up, silently. A thing in hand stops the list from going aside at all, and the trip's
own loads then empty it.

Now the trip notes, for the window and the level it leaves from, whether a thing is in hand
(`undo_trip_park()`), and `undo_trip_back()`, which `ase::with_design_current` calls at the
end of every trip whether a list went aside or not, hands the reason to the record issue
2048 made for a look into a block (`undo_park_gone()`: `xctx->undo_gone` with the sheet's
name; no new field). `undo_park_say()`, called for the user's `u` before the pop, says it in
words of the trip. Everything that takes issue 2048's note off takes this one off too: a
load, a new sheet, the window's undo deleted.

The next trip is such a load (its own way up and way home), so the first cut lost the note at
the second press. `undo_trip_park()` now keeps the reason and the sheet's name of a note of a
trip that `u` would say at that moment (`undo_trip_carry`), and `undo_trip_note()` puts it
back at the trip's end when the trip has nothing newer to say, the window stands on that
level and that sheet, and the list is still empty. The note of a way down and up (issue
2048) is not carried over a trip: by that issue's own rule a later look takes it off (its row
`N4`).

## Limits

- **Nothing new is said during the trip** (the driver's ruling 9 of the twelfth round; issue
  1957's Open 2, which the user kept): the sentence comes at the `u`, not when the thing in
  hand goes. A designer who never presses `u` there reads nothing about the copy.
- **While the undo is off `u` says nothing**, as everywhere; once it is on again `u` says
  that it was switched meanwhile. The undo switched off BEFORE the trip is not "meanwhile":
  nothing was kept and nothing is said.
- **The netlist's own word.** From a block with no unsaved edit the netlist entries make
  the trip too (Simulation > Netlist > `Recreate`, `Netlist and Run`), and there the status
  line says `Netlist: pending paste abandoned` when the copy goes, as it did before this
  issue; `u` then says the new sentence. Through Results > `Highlight Non-Converged Nodes`,
  which writes no netlist, nothing is said when the copy goes. (From a block WITH unsaved
  edits the netlist entries are refused and make no trip: issue 1937.)
- **The list of a level ON THE WAY** (an edit in `x1`, not saved; down into `x2`; a trip; up
  again to `x1`): `u` there takes nothing back and says nothing. The sentence is noted only
  for the level the trip left from; the level above had its list put aside by the way down
  (issue 2008) and the trip's climb gives it up. Older, the same before and after; an open
  card (`say`: the same sentence at that level's `u`), the second batch.
- **The netlister's names in the wires do not count** (issue 2118's comparison, changed in
  this issue's second pass). While something is highlighted in the window (the netlister's
  own error marks, a probe; ASE-L's entries leave one) every way down names the nets of the
  sheet it enters, and so does the way home of a trip: the list was given up at every such
  trip, because the net's name then stood in the wire the designer drew
  (`lab=#net1`) and the sheet was not byte for byte the sheet that was left: inside a
  block a wire, File > Save, Simulation > Netlist > `Recreate`, `u` took nothing back, and
  with this issue's first cut `u` said `this sheet may not be as it was left` at every such
  `u`. Now the two sheets are compared with the `lab` attribute of every wire left out, and
  with their wires in one order (File > Save writes joined the wires the window holds
  split, the read on the way home splits them again and the pieces go to the end: on the
  user's bench the wire drawn last came back at another place of the list), and white space
  at the end of a wire's attributes does not count either; the list is kept there, `u`
  takes the wire back and says nothing. "This sheet may
  not be as it was left" is said when something else differs: a wire's place, another
  attribute of a wire, any other object's text.
- **A wire being drawn** when the trip starts (key `w`, one click) is let go by the trip with
  no word; the list is kept and `u` takes the edit before it back. Older, not changed.
- **A trip that ended above** (the way home was refused; the trip says its own sentence about
  where the window was left) or whose window was closed meanwhile notes nothing.
- "This sheet may not be as it was left" is also what `u` says where the level came home on
  another sheet than it left (the plain road of issue 2177's Limits).
- Where the list could not go aside for a reason of the machine (no temporary file could be
  made) nothing is said, as before.
- One note at a time, as issue 2118 keeps one list at a time: a trip made from another window
  while the first is still under way takes the first one's note, and `u` then says nothing
  there. A note is never made in another window than the one the trip left from.
- The short forms fit the status line at the editor's own window width (measured in the
  suite, row `G2178-P1`: the longest takes 659 of 677 pixels).
- Not tried: a campaign under way; a second ASE-L session window.

## Open (the user's to decide)

1. **The words.** "ASE-L went up and back" (short) and "ASE-L took this window up to the
   design and back" (whole) are this item's wording for the trip; "a thing in hand was given
   up" covers a copy, a paste, a symbol, a text or a pin on the pointer in one sentence. Keep,
   or other words.
