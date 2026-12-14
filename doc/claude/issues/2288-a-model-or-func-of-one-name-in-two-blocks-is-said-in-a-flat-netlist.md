# 2288 — A `.model` or `.func` of one name in two blocks is said in a flat netlist

**STAMP:** `v1 claim=fixed tree=fb0fa086e stamped=2026-12-13 fix=taken open=3`

Item A, part 3, of the third batch of the twelfth round of the batch
`doc/claude/left_1915_batch/`. Found by the closing reader of part 2
(`/home/analog/gbs15/driver/verify14_A5.md`, finding F2); the driver chose, under the user's
standing delegation, to repair it in this batch; the user can overrule it. Receipt:
`doc/claude/left_1915_batch/receipts/R14-A-fix.md`, section "Part 3". Suite:
`tests/headless/test_flat_netlist_outside_cells_2287.tcl` (rows `A2288-...`). Probes and logs:
`/home/analog/gbs15/R14/A/p3/` (decks `d3/`).

**Older than this batch**: the same bytes before it. A sibling of what issue 2247 says for a
`.param` line.

## What a user did and saw

Two blocks, each with a resistor of a model `RM` and its own line for that model:
`.model RM R(RSH=1k)` in one, `.model RM R(RSH=2k)` in the other; the two in series, 1 mA
through them.

1. `Netlist`: each block reads its own model, 3 V.
2. Options > `Netlist format / Symbol mode` > tick `Flat netlist`, `Netlist` again: a flat
   netlist has no block any more, both lines stand at the top level, the simulator takes one of
   them for both resistors: **2 V**, on the stock ngspice and on the user's build, and nothing
   was said by xschem or by either simulator.
3. The same with a `.func`: `.func F(X) {X*1k}` in one block, `{X*2k}` in the other: 3 V
   hierarchical, 4 V flat.

One sheet of the tree's own library has it: `examples/0_examples_top` (the blocks `greycnt`
and `inst_sch_select` each set `nmos` and `pmos`; `cmos_example` sets `cmosn` and `cmosp`,
which a symbol's own model sets with other figures): its flat netlist holds two `.model`
lines of each of the four names. The library's `ngspice/buck_boost` does NOT have it: its
netlist text holds two macro-models that each set `MM`, `MD`, `MD1`, `MD2`, `MD3`, and the
sheet places one of them alone, so its flat netlist holds one line of each name (the first
cut of this repair said the sentence there; corrected in the repair pass).

With two texts of one name at the top level both simulators take the FIRST and say nothing
(the second reader's deck `/home/analog/gbs15/R14/Av3/k/m_two_top`).

## What it does now

- **The same text** in two blocks, or in one block placed more than once: a line whose very
  text ANOTHER INSTANCE already wrote into the flat netlist is not written again, and nothing
  is said. (One copy at the top level is right on both simulators: two blocks in series with
  the same line, and one block placed twice, give the hierarchical figure.) Two texts are the
  same when they differ in blanks only. **Always written**, as before this issue: a line of
  the top level's own text; a second equal line of the same cell in the same instance; and a
  line inside an `.if` section (also one written `.if(a==1)`, the condition right behind the
  word), which never counts as written either (the same line under two conditions is two lines: with one of them left out a sheet gave 1 V for 5 V, or was
  refused; the second reader's decks `m3_ifdef`, `m3_if`, `m3_ifblk`).
- **Another text under one name**, in two blocks or in a block and at the top level, where
  some line reads the name. Only what the flat netlist will hold counts: the top level and the
  cells the sheet places; a cell that stands in the netlist text and is placed nowhere sets
  nothing and reads nothing, and says nothing. Then: both lines are written as before, and each such line of a block
  has a comment line ahead of it, as a `.param` line of that kind has since issue 2247:

      ** flat netlist: the line .MODEL inside instance X1: it sets the model RM, and another .model line of the netlist, at the top level or in another block, sets RM with another text. In the hierarchical netlist each block reads its own; in a flat netlist both lines stand at the top level, and the simulator takes one of the two for both.

  (the first comment line of a netlist ends with the cure), and the netlist has the one
  sentence of issue 2247 in the Command window, or on the terminal where no window can show it:

      flat netlist: at 2 places this flat netlist can give the simulator another value than the hierarchical netlist does, or a name it does not find (the first: the line .MODEL inside instance X1). Each is marked by a comment line in the netlist file that begins with ** flat netlist: and says what differs there. Cure: untick Options > Netlist format / Symbol mode > Flat netlist and make the netlist again.

  For a `.func` line the comment line says `it sets the function F, and another .func line`.
- A line something is said about is written at each place (also one that holds a parameter of
  its block: issue 2247 says that one).
- Nothing is renamed: the flat netlist of such a sheet still gives the simulator one model for
  both. The comment lines and the sentence say so and name the cure.

## Limits

- **A model a file sets (a `.include` or `.lib` line) is not read by this step: a block's own
  `.model` against a model of that name in a file is NOT SAID, and the figure can be another.**
  The second reader's deck `m3_inc` (the top cell includes a file that sets `RM` with
  `RSH=400` and has a resistor of that model; a block has its own `.model RM R (RSH=250)` and
  a resistor of it; the two in series, 1 mA): **6.5 V hierarchical, 5 V flat**, on both
  simulators, no comment line, nothing said; the same before this issue. Saying it at every
  block's own `.model` line of a netlist that reads a file is more than one condition where
  the sentence is made (the step must know that the netlist reads a file, and a line that is
  said is written at each place, so the "once" above would be lost wherever a file is read);
  it would be said in 7 of the 403 kept netlist texts, the library's `boost`, `buck_boost`
  and `0_examples_top` among them. Not built: Open 3.
- "Another text" is the line compared with its blanks taken out: two lines that mean the same
  and are written otherwise (round brackets around the parameters or none, another order)
  count as another text, and are said.
- A name is "read" where it stands as a word of any line but the second word of a `.model`
  or `.func` line; a function's name where a bracket stands right behind it. Two blocks that
  set a name no line reads are not said, as for a `.param` (issue 2247).
- The top level's own line of such a name gets no comment line; the block's line does.
- A `.param` of a cell the sheet does not place is still said by issue 2247's check where
  nothing differs (the second reader's `p_unplaced`: 2.5 V hierarchical and flat, one comment
  line and the sentence): the sibling of the unplaced cell above. Not built.

## Open

1. **Saying it, and not renaming, is the driver's decision.** The other option: give each
   block's model a name of its own in the flat netlist (the instance's path behind it) and put
   that name on the block's devices, so that the flat netlist gives the hierarchical figure.
2. **Is upstream told?** The step is upstream's and the fault is in upstream's tree too.
3. **A block's own model against a model of that name in a file (the Limit above: 5 V for
   6.5 V, nothing said).** A card of the user's page: say it at every block's own `.model`
   line where the netlist reads a file (a comment line at each, the sentence once), or leave
   it a Limit.
