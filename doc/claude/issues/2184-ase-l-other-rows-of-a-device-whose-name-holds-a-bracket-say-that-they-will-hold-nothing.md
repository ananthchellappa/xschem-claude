# 2184 — ASE-L: the other rows of a device whose name holds a bracket say that they will hold nothing

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-11 fix=taken open=3`

Item J of the twelfth round of the batch `doc/claude/left_1915_batch/`: the card
`other-things-under-an-instance-of-a-bus-hold-nothing-and-are-not-told` of the batch's
decision page, answered on 2026-12-10 with `say` ("One more sentence of the same shape")
under the user's words "just go with your recommendation for all". It is Open 1 of issue
2129. Receipt: `doc/claude/left_1915_batch/receipts/R12-J-fix.md`. Suite:
`tests/headless/test_ase_bracket_device_says_it_2184.tcl`.

## What a designer did and saw

A block placed as a bus (`xb[1:0]`) has a device inside; a transistor is itself placed as a
bus (`M9[1:0]`). Rows `@m.xb[1].m1[gm]` or `@m.xb[1].m1[vth]` (Measures), `i(@m9[1][id])`
(Saves), `@m9[1][id]` or `@m9[0][gm]` (Measures), each with its `Save` ticked: after the
run they hold nothing, and nothing said so before the run. Issue 2129 told only the row of a
device's CURRENT under an instance of a bus.

The simulator reads a device's name up to its first `[`, so it saves no value of a device
whose name holds a bracket. Asked again by this issue's row J2184-P7 on a deck with a save
line for each value, through a copy of the user's build (ngspice-54) and through the stock
one of this machine (ngspice-45.2): the results hold
`@m.xd1.m1[gm]`, `v(@m.xd1.m1[vth])`, `i(@m8[id])` and `@m8[gm]` (names of their own), and
none of `@m.xb[1].m1[gm]`, `@m.xb[1].m1[vth]`, `@m9[1][id]`, `@m9[0][gm]`.

## What it does now

- **Which rows**: one signal `@<device>[<parameter>]`, typed bare or inside the current's
  wrapper `i( )`, one leading `-` allowed, with a bracket in the device's name, that is not
  the row issue 2129 tells (`ase::output_bracket_device`; rows J2184-P1, P2). The sentence
  names the path up to and with the last bracketed level, as issue 2129 spells it: `xb[1]`
  for `@m.xb[1].m1[gm]`, `m9[1]` for the device itself, `xb[1].m9[0]`, `x4[1]` for a PDK's
  device in its wrapper.
- **The sentence**, as the product prints it for a row of the Measures tab:
  `ase: the Measures row @m.xb[1].m1[gm] will hold nothing: the simulator saves no value of a device whose name holds a bracket (xb[1]); place the instances one by one under names of their own`
  and for a row of the Saves tab: `ase: the Saves row i(@m9[1][id]) will hold nothing: …
  (m9[1]); place the instances one by one under names of their own`. Several rows are ONE
  sentence that names the first and counts the others (`ase: 3 Measures rows will hold
  nothing (@m.xb[1].m1[vth] and 2 more): …`; rows of both tabs: `ase: 2 rows will hold
  nothing (…)`), row J2184-P3.
- **Where and how often**, as issue 2129's sentence (the built choice the user was shown):
  in the Command window once per row, when the row's `Save` is ticked by a click and when
  the netlist is made or a run is started (`ase::ui::bus_saves_say`, one record for both
  kinds of row); and in the row's `Save Options` cell, which shows `not saved:` and the
  sentence's first words, the whole of it in the cell's tip (`ase::ui::bus_save_cell`, now
  asked for the Measures table too). Rows J2184-U1 to U4; with no window the sentence still
  goes through ASE-L's channel to the Command window (row J2184-P6, both arms).
- A row of issue 2129 keeps its own sentence, with its two cures. A row of each kind new at
  one press is two sentences, one of each kind (row J2184-U4).
- **Nothing else moved**: the save lines are written as they were (row J2184-P5), the run is
  not refused, a row with its `Save` not ticked reads what it read.

## Rows

`tests/headless/test_ase_bracket_device_says_it_2184.tcl`, both lists. Red on the code before
this issue (the suite with a copy of that source folder as `XSCHEM_SHAREDIR`): J2184-P1, P2,
P3 (no such procs), P4 (`{} {} alli …`: the cells blank), P6 (`{0 1}`: only issue 2129's
sentence), U1, U2, U3, U4 (nothing said, the cells blank). P5, P7 and U5 are guards. P8 (the
repair pass: an expression of two signals is no such row) is red on the copy as first handed
back and green on the code before this issue. P7 runs
the `ngspice` of PATH, or the program named by the environment variable
`XSCHEM_T2184_NGSPICE`; with neither it prints a `skip:` line.

## Limits

- **Only a row with its `Save` ticked says it** (the rule of issue 2129). A Measures row
  `@m.xb[1].m1[gm]` with its `Save` not ticked holds nothing either; its Value says after the
  run what it says for any read the results lack.
- **For a bare `@<device>[<parameter>]` with a bracket in the device's name ASE-L writes no
  save line at all** (it is no plain signal for the deck: `ase::output_is_signal`), so such
  a row would hold nothing on a simulator that could save it too. The sentence gives the
  simulator's reason, which was measured; the cure it names is the one that works.
- **A voltage's wrapper round such a device** (`v(@m.xb[1].m1[vgs])`) was not measured and
  says nothing.
- **A row `i(@m.xb[1].m1[gm])`** (another parameter inside the current's wrapper, under an
  instance of a bus) is told by issue 2129's sentence, in the words of a current (issue
  2129, Limits).
- **An expression row that reads such a value** says nothing here, written with blanks,
  with parentheses or with neither (`@m.xb[1].m1[gm] 2 *`, `@m.xb[1].m1[gm]/@m.xb[1].m1[id]`):
  a device's name is its levels, each a word with its indexes, joined by dots, and a text
  that holds a second `@` or an operator is no such row (`ase::output_bracket_device`; the
  repair pass of 11 December 2026, the second reading's F2: gm over id of plain devices,
  `@m1[gm]/@m1[id]`, was told it would hold nothing; row J2184-P8). Such a row's Value says
  after the run what it says for any read the results lack.
- Run Campaign, Re-run Point and Export for Optimizer do not say the sentence in the Command
  window (as issue 2129); the row's cell says it whenever the table is shown.
- A row made with its `Save` already ticked (the row's editor, a pasted state) is said at the
  next netlist or run, not at the moment it is made; its cell says it at once (as issue
  2129).
- The third way that saves such a value, the editor's setting that replaces the brackets in
  the netlist (issue 2129, Open 5), is not named by the sentence: the option `say-third`
  was not chosen.

## Open (the user's to decide)

1. **The row is named with its tab** (`the Measures row …`, `the Saves row …`). The card's
   proposed words say `the Saves row <row>`; four of the card's five spellings are rows of
   the Measures tab, where the Saves tab does not take them (`@m.xb[1].m1[gm] is not a save
   -- add it under Measures`). Built: the tab the row stands in. The other way: `the Saves
   row` for every row, as the card's words read.
2. **Said for a Measures row only when its `Save` is ticked**, as for a Saves row. The other
   way: said for every Measures row of this kind, ticked or not (it holds nothing either
   way).
3. **A look is owed**: driven off screen; the cell and its tip on the user's own screen have
   not been seen.
