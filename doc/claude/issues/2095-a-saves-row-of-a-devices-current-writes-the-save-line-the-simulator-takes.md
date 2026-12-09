# 2095 — A Saves row of a device's current writes the save line the simulator takes

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=3`

Item Y of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on 2026-12-08
(`saves-row-of-a-devices-current-with-save-ticked-writes-a-line-the-simulator-does-not-take`,
option `write`; issue 2023, Limits and Open 6). The receipt is
`doc/claude/left_1915_batch/receipts/R10-Y-fix.md`; the probes and logs are in
`/home/analog/gbs15/R10/Y/`. This file describes the last state.

## What a user did and saw

The results of a run name the current of a device `i(@<device>[<parameter>])`, for instance
`i(@m.x4.xm1.msky130_fd_pr__nfet_01v8[id])`. That is the name the Waveform Viewer and the
Calculator read, and the line of issue 2023 tells a designer to add it in the Saves tab. With
the Save of such a row ticked, ASE-L wrote the row's text onto a save line of the deck:
`.save i(@m1[id])`. The simulator does not take that line. Measured with a copy of the user's
simulator and with the stock one (`/home/analog/gbs15/R10/Y/ng/`, a bench of one transistor):

| save lines of the deck | what the results hold |
|---|---|
| `.save i(@m1[id])` alone | nothing: `Error: no data saved for Transient analysis; analysis not run` |
| `.save v(d)` and `.save i(@m1[id])` | `v(d)` alone |
| `.save all` and `.save i(@m1[id])` | the voltages and the sources' currents, no current of the device |
| `.save all` and `.save -i(@m1[id])` | the same: no current of the device |
| `.save @m1[id]` alone | `i(@m1[id])` |
| `.save v(d)` and `.save @m1[id]` | `v(d)` and `i(@m1[id])` |
| `.save all` and `.save @m1[id]` | the voltages, the sources' currents and `i(@m1[id])` |

Both builds give the same vectors for every deck: the user's (`ngspice-54`, the copy
`/home/analog/gbs15/R9/simbin/ngspice`) and the stock one of the machine (`/usr/bin/ngspice`,
`ngspice-45.2`). ASE-L puts `.save all` above a save of the Outputs pane, so in a session the
third row is what happened.

So a ticked Save that saved nothing, in silence: the current was missing from the results of
the transient (in the user's form too: `tb_bandgap` with such a row, 410 vectors and no such
current; the operating point holds it either way, through ASE-L's own operating-point cards).

Why: `ase::output_card_sources` wrote the signal of a plain row as its save card word for word.
For a voltage and for a source's current that is the simulator's own spelling; for a device's
parameter the simulator's save line takes the name without the wrapper and writes the vector
into the results WITH it.

## What it does now

- **The card of such a row is the name without the wrapper.** A Saves row `i(@m1[id])` with its
  Save ticked writes `.save @m1[id]` (`ase::output_card_spelling`, asked by
  `ase::output_card_sources`). The results then hold `i(@m1[id])`, the name the row has, so the
  row's plot finds it.
- **The wrapper in either case, any device, any current of a device**: `I(@m1[id])`,
  `i(@m.x4.xm1.msky130_fd_pr__nfet_01v8[id])`, `i(@r1[i])`. A row negated with one leading `-`
  (`-i(@m1[id])`) saves the same current: the sign is the row's own computation after the run.
  Measured with both builds on one deck (`ng/t_l.cir`: a transistor inside a block with a
  multiplier of 4, one at the top, a resistor, a diode, a bipolar transistor, each saved as
  `.save @<device>[<current>]` beside `.save all`): the results hold `i(@m.x1.m1[id])`,
  `i(@m2[id])`, `i(@r1[i])`, `i(@d1[id])`, `i(@q1[ic])`; at 6 ns the block's transistor carries
  4 times the single one (129.6 uA and 32.4 uA), the resistor and the diode in series carry the
  same 1.14146 mA, and the five currents add up to the supply's 2.32859 mA. The same deck with
  the wrapper on every save line (`ng/t_m.cir`) holds none of the five.
- **An expression that reads the current** (`i(@m1[id]) 2 *`) beside a ticked plain row gets
  the same card for its read.
- **The row typed both ways** (`i(@m1[id])` and `@m1[id]`, both ticked) is one save line.
- **Every other spelling of a Saves row is written as before**: a voltage, a source's current,
  a negated one, `@m1[id]`, `@m1[gm]`, the analysis wrappers (`vt(...)`), a bare name; a
  terminal current (`i(x1.xm1:d)`) still makes no save line (its card is a `.probe`).
- **A state saved before this change** with such a row and its Save ticked loads as it was
  written (the row's text is not rewritten), and its next run writes the line the simulator
  takes: the current that was silently missing is in the results from then on.
- **In the user's form** (`tb_bandgap`, a transistor three blocks down,
  `i(@m.x1.x1.x1.xm1.msky130_fd_pr__nfet_01v8[id])` added in the Saves tab with Save and Plot
  ticked): the deck holds `.save @m.x1.x1.x1.xm1.msky130_fd_pr__nfet_01v8[id]`, the transient's
  results hold the current, and the Waveforms window shows its strip. Before, the transient's
  results held no such current.
- **Nothing else moved**: the door of the Saves tab takes and refuses what it did, the row's
  text is not rewritten, and the line of issue 2023 for a refused row reads as before (its
  advice, to keep the refused row with its Save, is still right; the new row's own Save now
  works too).

## Rows

`tests/headless/test_ase_save_device_current_2095.tcl` (both arms): the card's spelling, the
cards of a Saves tab, the deck as rendered, the spellings that stay, the row typed twice and
an expression's read, and a run through the real simulator when one is on PATH (the results
hold the current beside the voltages), and a second run that reads the VALUES: a transistor
inside a block with four in parallel reads 129.6 uA, a resistor 1.8 mA. Row OE5 of `tests/headless/test_ase_outputs_eval.tcl`
(an old state with the row `-i(@m1[id])`) was changed with this issue: it expected the line
the simulator ignores.

## Limits

- **A voltage of a device** typed as the results name it (`v(@m1[vgs])`) is written as
  before, with its wrapper: the simulator takes that line (measured on both builds, alone
  and beside `.save all`: the results hold `v(@m1[vgs])`). Only the current's wrapper is
  refused.
- **A device under an instance of a bus is saved by neither simulator, in any spelling**
  (older; not built). A block placed as a bus (`x1[1:0]` on the sheet) gives instances named
  `x1[1]`, `x1[0]` in the netlist, and a device's name then holds a bracket:
  `i(@m.x1[1].m1[id])`. ASE-L writes such a row as it is typed (the wrapper is kept: the
  name inside holds a bracket), both simulators ignore the line without a word, and they
  ignore `.save @m.x1[1].m1[id]` too: they read the name up to its first `[` (the second
  reader's decks, both builds). The row holds nothing, and nothing says why. Two cures, both
  run on both simulators (`/home/analog/gbs15/R10/Y/ng2/t_bus.cir`, the user's `ngspice-54`
  and stock `ngspice-45.2`, the same results): a 0 V source in series with the device, whose
  row is a source's current (at the top level `i(vsense)` reads the device's 32.4 uA; inside
  the block `i(v.xb[1].vin)` is in the results too, bracket and all); or the blocks placed
  one by one under names of their own (`i(@m.xd1.m1[id])` reads 32.4 uA).
- **An expression row that reads a device's current is saved only when some plain row has
  its Save ticked** (older: `ase::output_card_sources` makes the cards of what expressions
  read only beside a ticked plain row). Alone, `value(it(@m1[id]), 9n)` reads `Cannot
  measure: unknown token`; beside a ticked `v(...)` row it now reads its number, where
  before this issue it could not (the second reader's runs).
- The pre-flight check of names does not look at a device parameter (it never did): a
  device that is not in the netlist is the simulator's to say.
- A deck written before this change holds the old line until the next run writes it anew.

## Open (the user's to decide)

1. **A row of a device under a bus instance could SAY that it will hold nothing** (Limits:
   today it is silent). Not built in this issue: one sentence where the save lines are made,
   in the Command window and in the row's cell, with a cure that was run on both simulators.
2. **The Saves tab's `Add…` could offer the short spelling** when a name with the wrapper is
   typed. Not built: both spellings now save the same current.
3. **A row negated** (`-i(@m1[id])`) **saves the current without the sign** (the simulator takes
   no sign on a save line, measured). The other way: such a row is refused at the Saves tab's
   door.
