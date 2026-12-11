# 2129 — A Saves row of a device's current under an instance of a bus says that it will hold nothing, and names two ways that work

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=5`

Item J of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the evening of 2026-12-09
(`saves-row-of-a-devices-current-under-an-instance-of-a-bus-saves-nothing-in-silence`, option
`say`; issue 2095, Limits; defect card R2 of item Y of the tenth round). Receipt:
`doc/claude/left_1915_batch/receipts/R11-J-fix.md`; probes and logs in `/home/analog/gbs15/R11/J/`.
Suite: `tests/headless/test_ase_bus_save_says_it_2129.tcl`.

## What a designer did and saw

A block placed as a bus (`x1[1:0]` on the sheet) gives the instances `x1[1]` and `x1[0]` in
the netlist. In ASE-L's Saves tab the row `i(@m.x1[1].m1[id])`, the current of a device
inside one instance, with its Save ticked. The save line is written as typed; the simulator
ignores it without a word, and it ignores the name without the `i( )` round it too. After
the run the results hold no such current, the row's plot finds nothing, and nothing said
why. No spelling works.

Measured again for this issue on a small deck with both simulators (`/home/analog/gbs15/R11/J/ng/`,
the user's ngspice-54 and stock ngspice-45.2, the same results): with `.save @m.xb[1].m1[id]`
and `.save i(@m.xb[1].m1[id])` beside `.save all` the results hold neither; they hold
`i(v.xb[1].vin)`, the current of a 0 V source inside that instance, `i(vsense)` of a 0 V source
at the top, and `i(@m.xd1.m1[id])` of the same block under a name of its own. With
`.options savecurrents` and no save line of a device, the results hold the four currents of
the device under `xd1` and none of the devices under `xb[1]` and `xb[0]`.

## What it does now

One sentence, in the Command window and in the row's cell:

`ase: the Saves row i(@m.x1[1].m1[id]) will hold nothing: the simulator saves no current of a device under an instance of a bus (x1[1]); put a 0 V source in series with the device inside the block and save that source's current (a source Vsense there is the row i(v.x1[1].vsense)), or place the block's instances one by one under names of their own`

- **Which rows**: one signal with the current's wrapper round a device's name whose path
  holds an instance with a bracket (`i(@m.x1[1].m1[id])`, `I(...)`, one leading `-`, a block
  inside the bus instance, a bus instance inside a block, any device, any current of it):
  `ase::output_bus_current`. A device under instances with names of their own says nothing.
- **In the Command window, once per row**: when the row's Save is ticked by a click in the
  Saves tab, and where the netlist is made or a run is started (Simulation > Netlist >
  `Recreate`, `Netlist and Run`, `Run`) for a row that was not said yet, such as one a loaded
  state brings. Several rows that are due at once are one sentence, the first named and the
  others counted (`ase: 3 Saves rows will hold nothing (i(@m.x1[0].m1[id]) and 2 more): ...`).
  A row unticked, changed or deleted is forgotten, and is said again when it comes back.
- **In the row's cell**: a row of the Saves tab has no Value; its `Save Options` cell holds
  the sentence, starting `not saved:`. The column shows those first words; the cell's tip
  shows the whole sentence (the tip of a cell that is cut). With the Save not ticked the
  cell reads what it read. Under `Save all currents` the cell reads the sentence in the place
  of `alli`: that blanket saves no such device either (measured, above).
- **The cure the sentence names, followed** (row J2129-P6, a real simulator through ASE-L's
  own deck): the row `i(v.x1[1].vsense)` of a 0 V source in series inside the block is in the
  results, and so is the device's current under a name of its own; the row under the bus
  instance is not.
- **Nothing else moved**: the save line is written as it was (the row as typed), the run is
  started and ends as before, the status word is not touched, and the Measures tab's cells
  read what they read.

## Rows

`tests/headless/test_ase_bus_save_says_it_2129.tcl`, both arms. Without a window: which rows
(P1), the rows of a state (P2), the sentence word for word, one row and several (P3), the
cell (P4), the save lines as they were (P5), a real simulator on a block placed as a bus,
when `ngspice` is on the PATH (P6), the instance of a bus the sentence names for a PDK's
device and for two levels each way (P7). On a display: the tick by a click, the Command window,
the cell and its tip (U1); untick and tick again (U2); Netlist > `Recreate` with the row
said, and a row under names of its own (U3); a state with three such rows (U4); Netlist and
Run and Run with a stand-in simulator (U5); a second session window (U6).

## Limits

- **The instance of a bus the sentence names is the path up to and with the LAST bracketed
  level** (repair pass 1), and the cure's row is spelled under that path; nothing below it
  is spelled. For a device of the PDK, which sits in a wrapper of its own
  (`i(@m.x4[1].xm1.msky130_fd_pr__nfet_01v8[id])`), the sentence says `(x4[1])` and the row
  `i(v.x4[1].vsense)`: the source goes in the block of the bus instance, in series with the
  wrapper, and nothing can be placed inside the PDK's device. `x1[1].x2.m1` names `x1[1]`;
  `x1.x2[0].m1` names `x1.x2[0]`; `x1[1].x2[0].m1` names `x1[1].x2[0]` (row J2129-P7). The
  row as spelled holds the current on both simulators for the wrapper form (a deck: the
  same value as the device's own current under a name of its own).
- **A device's current only, in the wrapper `i( )`.** A voltage or another parameter of a
  device under an instance of a bus (`v(@m.x1[1].m1[vgs])`), and the name typed without the
  wrapper (`@m.x1[1].m1[id]`, which the Saves tab does not take as a save), say nothing
  (Open 1).
- **A row `i(@m.x1[1].m1[gm])`** (another parameter inside the current's wrapper) is told in
  the words of a current ("saves no current").
- **A row with blanks inside the wrapper** (`i( @m.x1[1].m1[id] )`) is told although it is
  no plain save for the Saves tab.
- **A device that is itself placed as a bus** (`M9[1:0]`: `@m9[1][id]`, `i(@m9[1][id])`) is
  not this case and says nothing; the second reader measured that it holds nothing on both
  simulators (Open 1).
- **An expression row that reads such a current** (`i(@m.x1[1].m1[id]) 2 *` under Measures)
  says nothing here; its Value says after the run what it says for any read the results lack.
- **Run Campaign, Re-run Point and Export for Optimizer** do not say the sentence in the
  Command window; the row's cell says it whenever the table is shown.
- **A row made with its Save already ticked** (the row's editor, a pasted state) is said at
  the next netlist or run, not at the moment it is made; its cell says it at once.
- **The row the sentence names for the source** is an example: `Vsense` is the name the
  sentence uses, the source is the designer's to place and name.
- The pre-flight check of names does not look at a device parameter (issue 2095, Limits): a
  device that is not in the netlist at all is the simulator's to say.

## Open (the user's to decide)

1. **Another parameter of a device under an instance of a bus, and a device that is itself
   placed as a bus, say nothing.** Measured by the second reader on both simulators (the
   copy of the user's build and a stock one): `@m.xb[1].m1[gm]` and `@m.xb[1].m1[vth]` hold
   nothing (under a name of its own they hold their values), and `@m9[1][id]`,
   `i(@m9[1][id])`, `@m9[0][gm]` of a device placed as a bus hold nothing; nothing says so.
   The card names the current. The other way, NOT built: one more sentence of the same
   shape, proposed words `ase: the Saves row <row> will hold nothing: the simulator saves
   no value of a device whose name holds a bracket (<the instance of a bus, or the device
   itself>); place the instances one by one under names of their own`.
   ANSWERED on 2026-12-10 (`say`) and built as issue 2184.
2. **The cell is `Save Options`.** The card says "the row's cell"; a Saves row has no Value
   cell, so the sentence stands in the one cell of words the row has. The other way: the
   Command window alone.
3. **Said again at a new tick.** A row unticked and ticked again says the sentence again.
   The other way: once per row for the life of the session window.
4. **A look is owed**: driven off screen; the tip of the cell is asked by a row, its picture
   on the user's own screen has not been seen. (The tip was one line wider than the screen;
   since issue 2183 it wraps to the screen's width.)
5. **A third way that works, which the sentence does not name.** With the brackets of the
   instance's name replaced in the netlist (`x1<1>` or `x1_1_` for `x1[1]`), both simulators
   save the device's current under the name typed that way (`i(@m.x1<1>.m1[id])`; measured
   on a deck, the user's build and a stock one). The editor has a setting that writes such
   names for every bus of a SPICE netlist (`set bus_replacement_char {<>}` in the `xschemrc`;
   read in the code, not driven here). It changes every bus name in the netlist and in the
   results, so rows and saved states that name a bus with `[ ]` stop matching. The card
   names the two other ways; whether the sentence should name this one is the user's.
