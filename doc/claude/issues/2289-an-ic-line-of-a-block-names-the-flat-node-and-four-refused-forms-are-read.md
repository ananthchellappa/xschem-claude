# 2289 — An `.ic` line of a block names the flat node, and four forms the flat netlist made a simulator refuse are read

**STAMP:** `v1 claim=fixed tree=fb0fa086e stamped=2026-12-13 fix=taken open=2`

Item A, part 3, of the third batch of the twelfth round of the batch
`doc/claude/left_1915_batch/`. Found by the closing reader of part 2
(`/home/analog/gbs15/driver/verify14_A5.md`, findings F3 and F6); the driver chose, under the
user's standing delegation, to repair them in this batch; the user can overrule it. Receipt:
`doc/claude/left_1915_batch/receipts/R14-A-fix.md`, section "Part 3". Suite:
`tests/headless/test_flat_netlist_outside_cells_2287.tcl` (rows `A2289-...`). Probes and logs:
`/home/analog/gbs15/R14/A/p3/` (decks `d3/`, `d5/`, `d6/`).

**Older than this batch**: the same bytes before it.

## What a user did and saw

Options > `Netlist format / Symbol mode` > `Flat netlist` ticked, then `Netlist`.

1. **An `.ic` or `.nodeset` line inside a block kept the block's own node name.** A block
   with an inner node `M` and the line `.ic V(M)=3`: the flat netlist had `.IC V(M)=3`, and the
   node is `X1_M` there. Both simulators warn (`IC on non-existent node - m, ignored`) and go
   on: 2.998 V hierarchical, **1 V** flat. On a port (`V(A)`) 3 V and 1 V; the block placed
   twice 2.9975 V and 0.5 V.
2. **Four forms the hierarchical netlist reads made both simulators refuse the flat one**,
   with no comment line:
   - `R1 A B R=RV*2` in a block that is handed a number (`RV=3k`): the flat netlist had
     `R=3K*2`. The simulators take a value that begins with a number as that number and stop
     at what stands behind it. The same in `C=`, `L=`, in the `VOL=`, `CUR=` and `VALUE=` of
     an `E` or `G` source, and in a later field of such a line (`M1 ... L=LL W=WN*2`,
     `R1 ... R=RV M=MM+1`, `TC1=TA*2`). **With a sum or a difference nothing was refused and the figure
     was wrong**: `R=RV+RW` handed 3k and 2k was written `R=3K+2K` and read as 2K by both
     simulators (2 V for the hierarchical netlist's 5 V), `R=RV-RW` handed 3k and 1k as -1K
     (-1 V for 2 V), with nothing said.
   - A block handed a name with a sign (`RV=-G`) where it has the parameter as a word
     (`R1 A B RV`, a source's `DC RV`, a point of a `PULSE` or `PWL` list): `R1_X1 N 0 -G`.
   - A block with a parameter called like the model of its own diode or MOSFET (`D1 A B DM`,
     a parameter `DM=7`, a line `.model DM D(...)`): the model's word got the parameter's
     value, `D1_X1 N 0 7`.
   - A source of the block read as `I(V1)` inside an expression of that block
     (`B1 A B I=I(V1)`): the source is `V1_X1` in the flat netlist and the expression still
     said `I(V1)`: `unknown controlling source v1`. The same on a `.save` or `.print` line of
     the block (`.save I(V1)`, which the library's ammeter writes): the flat netlist named a
     source it does not hold, and both simulators left that current out of what they saved
     with nothing said (with nothing else saved: `no data saved`, the analysis not run). A
     bench with ammeters inside its blocks saved none of their currents from a flat netlist.

3. **A node called like a parameter of its block inside `V( )` got the parameter's value**
   (`.subckt blk A B VOFS=1` with a node `VOFS` and `B1 A B I=V(VOFS)/2k`). Handed 1.2 the
   flat netlist had `V(X1_1.2,0)` and both simulators refused it. Handed 0 the name became
   the ground, `I=V(0)/2K`: **2 V for the hierarchical netlist's 1.3333 V, with nothing said**
   (the second reader's deck `/home/analog/gbs15/R14/Av3/k/v5_leftzero`).

## What it does now

- A node inside `V( )` of an `.ic` or `.nodeset` line of a block gets the name the block's
  devices get for it: an inner node its flat name (`.IC V(X1_M)=3`), a port the net it is tied
  to, a global node its own name. Where the line's value is a parameter of the block the
  comment line of issue 2247 still stands ahead of it. The top level's own line is as it was
  written.
- A number put right behind the `=` of a field with more of the expression behind it stands
  in round brackets: `R=(3K)*2`, `R=(3K)+2K`, and in a later field of the line `W=(10U)*2`,
  `M=(1)+1`. A B source's `V=` and `I=` are read as they are and stay as they are.
- A name with a sign, as a word, stands in braces: `R1_X1 0 N {-G}`, `DC {-G}`,
  `PULSE(0 {-G} ...)`. A number with a sign is a number, as before.
- The model's word of a diode or a MOSFET whose name a `.model` line of the netlist sets is
  the model, also where the block has a parameter of that name; that is how both simulators
  read the hierarchical netlist.
- `I(V1)` inside an expression of a block, and on a `.save`, `.print` or `.probe` line of a
  block, gets the source's flat name: `I=I(V1_X1)`, `.SAVE I(V1_X1)`. Both simulators then
  save the current as they do from the hierarchical netlist, also for an instance with a bus
  name (`V1_X2[5]`), two levels down, and beside a source of the top level with the same name.
  **Only a device of the block's own cell gets the flat name**: a source of the top level that
  a block reads keeps its name, as before (`B1 A B V=I(VTOP)*2k`: -2 V from the flat netlist;
  the simulators refuse the hierarchical netlist of such a sheet, so it only ever ran flat). A
  source with a bracket in its own name is read: `.SAVE I(VM[1]_X1)`.
- **Inside `V( )` a word is a node, never a parameter's value**: a node called like a
  parameter of its block gets the flat node's name there (`I=V(X1_VOFS)/2K`: 1.3333 V), and
  the same name outside `V( )` in that expression gets the value. Such a place has the
  comment line of issue 2247 for the name that stands in the field, and the netlist its
  sentence.

Each of the four forms gives the hierarchical figure now on both simulators (the decks of
`d5/`, `d6/` and `d7/`; `d6/` is the decks of part 2's table that were refused for `I(V1)`;
`results_fin.txt` in each). No deck that gave the hierarchical figure before has another
figure; one has other bytes (two equal `.model` lines, written once since issue 2288). The
`.save` lines: the list of saved vectors in the logs of `d7/s_*`. The receipt has the counts
for part 2's decks and for the kept netlist texts (59 of them hold such `.save` lines).

## Limits

- Inside `V( )` a word is always a node. **A pin's NAME handed down as a parameter into
  `V( )`, which only a flat netlist could do, is no longer put in, and such a sheet no longer
  simulates.** A block that reads `I=V(SEL)/2k` with `SEL` handed the name of a pin, and no
  node `SEL` of its own (the closing reader's decks `v_handed_pin`, `u4_pin`; both awks the
  same bytes):

  | netlist | what the simulators give |
  |---|---|
  | hierarchical | refused by both (`Undefined parameter [a]`) |
  | flat, before this issue | 1 V (`I=V(N)/2K`), nothing said |
  | flat, now (`I=V(X1_SEL)/2K`) | refused by both, each in its own words: the stock one `Warning: singular matrix:  check node x1_sel`, the user's build `Warning: no node named 'x1_sel'; it is referenced but no card defines it` |

  The line has the comment line of issue 2247 ahead of it and the Command window its
  sentence, and the cure that sentence names (untick `Flat netlist`) does NOT help there: the
  hierarchical netlist of that sheet is refused too. No kept netlist text holds that use.
  Keeping it needs the block's own nodes: not built (the card is in the receipt
  `R14-A-fix.md`, "Part 3, the last small pass").
- **A mark at a place where the line is right.** A node called like a parameter of its block
  inside `V( )` gets the flat node's name and the hierarchical figure (the second reader's
  `v5_leftzero`: 1.3333 V), and it still has issue 2247's comment line ("the value of I holds
  VOFS, a parameter of its block ...") and the netlist its sentence: a false alarm, of the
  kind issue 2288 took out for a cell the sheet does not place. The check for a name left in
  a field does not know `V( )`. A cut that takes the mark away in `flat_held()` was measured
  and is NOT installed: it also silences the refused use above and a line the step writes as
  it is (`.meas dc vm find V(VOFS) at=0` in a block), where the mark is true.
- On a `.probe` line of a block the flat netlist makes a probe (`r2_x1#branch`) where the
  hierarchical netlist makes none; the figure is the same (the second reader's `s6_probe`).
- An `.ic` line written without `V( )` is not touched.
- A number is bracketed only right behind the `=` of a field, and only in the text the step
  puts values into: from the first of `R=`, `C=`, `L=`, `V=`, `I=`, `VALUE=`, `VOL=`, `CUR=`
  on a device's line to the end of that line. A field AHEAD of that one keeps the parameter's
  name and has issue 2247's comment line, as before (`M1 ... W=WN*2 L=LL`). A B source's `V=`
  and `I=` were read as they were (`V=3*1`) and are not changed. A field that begins with a
  number (`R=2*RV`, `R=2k+RV`) is refused by both simulators in the hierarchical netlist too
  and is not touched.
- The model's word: only where a `.model` line of the netlist text sets that name. A model
  that only a file sets is not known to the step, and the parameter's value is put there as
  before. A model's name handed down as a parameter (`MOD=NM`, which only a flat netlist can
  do) is put in as before.
- `I( )` gets the flat name in the expression fields the step works on (`R=`, `C=`, `L=`,
  `V=`, `I=`, `VALUE=`, `VOL=`, `CUR=`) and on a `.save`, `.print` or `.probe` line of a
  block, for a device of the block's own cell. A device's own figure on such a line
  (`@R2[i]`) is not touched (the second reader's `s6_atdev`: the same bytes). `I( V1 )`
  written with blanks inside the brackets is not given the flat name: both simulators refuse
  the flat netlist (`unknown controlling source v1`), hierarchical 2 V, as before this issue
  (the closing reader's `u3_blank`). Not built.
- The `.model` line of a block whose model is called like a parameter of the block still has
  the comment line of issue 2247 (the step reads the name on that line as the parameter).

## Open

1. **Repairing these in the flatten step is the driver's decision.** The other option for
   each: leave it and say it with the comment line and the sentence of issue 2247.
2. **Is upstream told?** The step is upstream's and the faults are in upstream's tree too.
