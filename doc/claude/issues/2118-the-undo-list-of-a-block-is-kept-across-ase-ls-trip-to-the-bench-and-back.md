# 2118 — The undo list of a block is kept across ASE-L's trip to the bench and back

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=2`

Item F of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`u-takes-nothing-back-after-ase-l-took-the-window-to-the-bench-and-back-from-an-edited-block`
of the round's decision page, answered by the user on 2026-12-09 with `fix` ("Keep the
block's undo list across that trip. `u` then takes back the edit made before the entry was
used"). First written down as card C2 of item A of the tenth round. The receipt is
`doc/claude/left_1915_batch/receipts/R11-F-fix.md`; the probes and their logs are in
`/home/analog/gbs15/R11/F/`. Suite: `tests/headless/test_undo_kept_across_ase_trip_2118.tcl`
(registered, both lists).

## What a user did and saw

Inside a block made editable (Edit > `Make Editable`), a wire drawn: the title has its `*`.
In the ASE-L window, Results > `Highlight Non-Converged Nodes`, after a run whose log names
nodes that did not converge: ASE-L takes the design window up to the bench and back down into
the block. Back in the design window, `u`: the wire stayed, the title kept its `*`, and
nothing was said. A wire drawn after the entry was taken back as usual. With the design window
on the bench itself the entry makes no trip, and `u` took the wire back.

## What it does now

`u` after the trip takes the wire back, Shift-u draws it again, and a list of several edits is
walked as if the trip had not been made: with two wires drawn before the entry, `u u u U U U u`
shows 3, 2, 2, 3, 4, 4 and 3 wires, with and without the trip. Both kinds of undo (disk and
memory).

In the user's form (the start line on `tb_bandgap`, a copy of the settings, off screen; into
`x1`, Edit > `Make Editable`, a wire by the keys, then the trip asked as ASE-L asks it): the
block shows 59 wires with its `*`; `u` 58, Shift-u 59, `u` 58. With eight more wires and a
second trip, `u` walks all of them back. Through the entry's own door with a real session on a
test bench (the log's readers answered by stand-ins): the same.

No press of `u` or `U` after the trip puts the bench's sheet into the block's window: the rows
read the sheet shown and its devices at every press, also when the trip's own work changed the
bench.

## The cause

A window has one undo list for the sheet it shows. The trip (`ase::with_design_current`,
`src/ase.tcl`) goes up with `go_back`, whose load empties the list, and comes back down with
`descend`, which reads the block afresh; the unsaved edits then come back from the autosave
file (`xschem load_backup`). The sheet is as it was and the list is empty. (Issue 2008 keeps
the list of the sheet ABOVE across a look into a block; this is the other direction, and
another cause than issue 2028's.)

Now the trip puts the list of the sheet it leaves from aside before it moves
(`xschem undo_trip park`: `undo_trip_park()`, `src/save.c`), whole and out of reach, with the
sheet as it is written at that moment. Home again it asks for it back (`xschem undo_trip
back`: `undo_trip_back()`), and the engine gives it back only when the window, the level and
the cell are the ones it was taken from, the undo is the same kind and still on, nothing is in
hand, and the sheet in the window is, byte for byte, the sheet that was left.

## The repair pass (second reading, 10 December 2026): the way home does not ask again

A block whose `schematic` attribute names a file that is not there is entered through a
question (`Yes`: the cell's own schematic opens). The trip's way back down
(`ase::hier_redescend`, src/ase.tcl) went down with `xschem descend -fallback`, so the
question came up AGAIN in the middle of the trip (the box `Ask Save`, "...Do you want to open
this cell's own schematic instead?"), and `No` there left the window on the bench (`ase:
could not put you back where you were: descend into 'x9' failed (view-missing)`). Older than
this issue; on its road once the list is kept.

Now the trip reads the sheet of every level of its path before it goes up
(`ase::with_design_current`), and the way home goes down with `xschem descend -own` (the word
of issue 2119) ONLY INTO THE LEVEL `Yes` OPENED. That is read from two facts about the
instance on its parent's sheet (`ase::hier_redescend`): the file its way down names is not
there (`xschem get_sch_from_sym <name>`: the plain way down would ask), and the sheet the
level stood on is the cell's own schematic (`xschem get_sch_from_sym -1 <symbol>`, the file
`Yes` opens; paths normalised). Every other level goes down with `-fallback`, as before the
round: a level entered plainly, and a level that stood on no file (the blank page a script's
own `xschem descend` makes of a missing file). Nothing is asked during the trip from the
level `Yes` opened, the window is in the block again, and `u` takes the wire back (rows O1
per undo kind, red on a display before the pass; O2: a block entered plainly, nothing asked,
as before).

The first cut of the pass took `-own` for every level that stood on a file that is there.
The closing reading found that wider than the question: a level on such a block that was
entered through a view picked in the form `Descend into ...`, or through the symbol, was never
asked, and the trip answered `Yes` for the designer. There the question now comes in the
trip, as before the round (rows V1 per undo kind, V2; red before the last pass).

## Limits

- **Every trip, not only the highlight entry.** The list is kept for whichever ASE-L door
  makes the trip. From a block WITH unsaved edits that is the highlight entry alone (the other
  doors are refused there); from a block with none, every door that makes the trip keeps its
  list too: a wire drawn and SAVED in the block can still be taken back with `u` after the
  trip (measured with the trip asked as ASE-L asks it; before, `u` took nothing back there
  either). Open 1.
- **In every doubt the list is given up,** and `u` finds nothing to take back, as before:
  the block did not come back as it was left (its unsaved mark had been taken off by a script,
  so the trip read the saved file); something was in hand when the entry was used (a copy
  after Ctrl-v, a symbol or a text being placed: the thing itself does not come back from the
  trip either, as before); the undo was switched off or changed kind meanwhile; the window
  was closed during the trip; the way home was refused. No sentence says why. Open 2.
  SINCE THE TWELFTH ROUND (found with issue 2178, its second pass): "as it was left" is asked
  **with the `lab` attribute of every wire left out.** The netlister writes the net's name
  into the attributes of the wires (`lab=#net1`) and writes it again at every netlist; while
  something is highlighted in the window (the netlister's own error marks, a probe; ASE-L's
  entries leave one) every way down names the nets of the sheet it enters, and the way home
  of a trip is such a way down: the wire drawn before the trip came back with that name in it,
  the sheet was not byte for byte the sheet that was left, and the list was given up at every
  trip: inside a block a wire, File > Save, Simulation > Netlist > `Recreate`, `u` took
  nothing back (measured in a real session on the code before the twelfth round and on issue
  2178's first cut; the rows of this issue made their trips with nothing highlighted. A
  netlist with nothing highlighted leaves the list kept, a highlight with no netlist gives
  it up: measured by the round's closing reader on the code before the round). Now
  the two sheets `undo_trip_back()` compares are written without that token of a wire and
  without white space at the end of a wire's attributes (the netlister puts a newline in
  front of its token; it is taken off the end of any wire's attributes) (`undo_trip_written()`,
  `undo_trip_wire_text()` in `src/save.c`); a step of the list brings its own names back.
  **And the order of the wires is not compared** (found as typed on the user's bench, with
  their settings): File > Save writes joined the wires the window holds split, the read on
  the way home splits them again and the pieces go to the end of the list, so the wire
  drawn last came back at another place of the list of wires: the same
  sheet, and the list was given up all the same. Both sheets are written with their wires in
  one order (`undo_trip_wire_cmp()`: place, then attributes); the window's wires are not
  changed. Nothing else is left out: a wire's place, any other attribute of a wire and
  every other object's text still give the list up (rows `G2178-W4`, `G2177-E-flow` of the
  suites of issues 2178 and 2177). `u` after the trip says why when it does (issue 2178).
- **A move under way** when the entry is used is given up by the trip as Escape gives it up
  (issue 2028); nothing is in hand then, and the list is kept.
- **A trip whose own work fails** (its script raises) still comes home, and the list is given
  back.
- **The bench's own list** is as before: an edit made on the bench before going down can
  still be taken back there after the trip (measured before and after).
- **A script's own quiet way up and down** (`xschem go_back`, `xschem descend` in a script) is
  not changed: only ASE-L's trip asks for the list to be kept. The card about such a way was
  left by the user.
- One list is kept at a time: a trip is over before the next one starts.
- The trip takes about 10 ms longer on a real block (the second reading's figure, on the
  tree's largest hierarchical example, a sheet of 117 devices and 91 wires: 43 to 45 ms a
  trip before, 53 to 57 ms after, both kinds of undo); the sheet is written twice into a
  temporary file for the comparison. On the test block of three devices with 40 undo steps
  it is 0.2 ms (4.8 ms before, 5.0 ms after).
- **A block entered through a view picked in the form `Descend into ...`, or through its
  symbol, and not edited: any trip brings the window home on the block's default schematic.**
  Nothing is asked and nothing says it; the title bar's file name is the only sign, and the
  designer's next edit goes into another sheet than the one they were looking at. With an
  unsaved edit in that sheet the trip comes home right (the autosave names the sheet). Older
  than this round and the same before and after it (the closing reading, probes
  `Fv/c1/c5.tcl`, `Fv/c1/c9.tcl`; as typed on the user's bench at 1366x768 for the symbol:
  `e`, View `symbol`, `OK`, Results > `Highlight Non-Converged Nodes`, and the title says
  `bandgap.sch`). Not built: an open card of the receipt (`repair` / `say` / `leave`).
  BUILT SINCE (the twelfth round, `repair`): issue 2177; the window comes home on the sheet
  each level stood on.
- **The own-schematic sentence at every trip.** From a block entered with `Yes` each trip
  writes `xschem descend -own -inst <name>` and the whole sentence of issue 2038 into the
  Command window, and its short form on the status line (before the repair pass the question
  box came instead). True sentences; whether the editor's sentences are said during a trip is
  issue 1957's Open 2, which the user kept.
- A block two levels down and an error raised in the trip's script have rows (L1, E1). Not
  tried by this item: a campaign under way. The second reading drove a second tab on the same
  block and a tab closed during the trip: both hold.

## Open (the user's to decide)

1. The list is also kept when the block has no unsaved edit (a saved edit can then still be
   taken back with `u` after `Netlist and Run` from inside the block). The other reading keeps
   it only for a block with unsaved edits.
2. When the list is given up, `u` does nothing and says nothing, as before. A sentence like
   issue 2048's ("nothing to take back after ...") could say why. BUILT SINCE (the twelfth
   round, `say`): issue 2178.
