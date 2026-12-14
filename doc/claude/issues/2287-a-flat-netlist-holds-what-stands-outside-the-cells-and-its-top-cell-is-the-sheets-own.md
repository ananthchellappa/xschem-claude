# 2287 — A flat netlist holds what stands outside the cells, and its top cell is the sheet's own

**STAMP:** `v1 claim=fixed tree=fb0fa086e stamped=2026-12-13 fix=taken open=3`

Item A, part 3, of the third batch of the twelfth round of the batch
`doc/claude/left_1915_batch/`. Found by the closing reader of part 2
(`/home/analog/gbs15/driver/verify14_A5.md`, findings F1 and F8); the driver chose, under the
user's standing delegation, to repair it in this batch (page card "A flat netlist leaves out what
stands behind the cells"); the user can overrule it. Receipt:
`doc/claude/left_1915_batch/receipts/R14-A-fix.md`, section "Part 3". Suite:
`tests/headless/test_flat_netlist_outside_cells_2287.tcl`. Probes and logs:
`/home/analog/gbs15/R14/A/p3/`. The same suite holds the rows of issues 2288 and 2289.

**Older than this batch**: the flat netlist's step (`src/flatten.awk`) wrote the same bytes for
these sheets before the batch; the step is upstream's.

## What a user did and saw

Options > `Netlist format / Symbol mode` > `Flat netlist` ticked, then `Netlist`.

1. **Everything xschem writes outside the cells was left out, and nothing said so.** xschem
   writes text outside every cell: ahead of the top cell what a code block placed at the head
   holds; behind the cells the `.GLOBAL` lines, every code block placed at the end (the
   library's `netlist_at_end.sym`, `netlist_not_shown_at_end.sym`, a block with `place=end`)
   and every model a symbol carries (`device_model`). The flat netlist held the top cell and
   the cells it places, and none of that text.
   - The library's `logic/test_ngspice.sch`: the hierarchical netlist ends with the `.include`
     of the stimuli, the commands (`.control` ... `.endc`) and four `.model` lines; the flat
     netlist was the eight `A` devices and `.end`. Both simulators: `can't find model
     'adc_buff'`.
   - The library's `ngspice/boost.sch`: its `.ic` line, `.param VCC=12`, the `.include` of the
     stimuli, the `.option` line and the commands were not in the flat netlist (`Undefined
     parameter [vcc]`).
   - The library's `ngspice_verilog_cosim/sar_adc.sch`: none of its six `.model` lines
     (`can't find model 'comparator'`).
   - Where no model or parameter is missing the simulator ran ANOTHER circuit and said
     nothing. Decks of the reader, each a 1 mA source into the circuit, the voltage on the
     node, on the stock ngspice and on the user's build alike:

     | behind the cells | hierarchical | flat before | flat now |
     |---|---|---|---|
     | `.temp 127` (a resistor with `TC1=0.01`) | 2 | 1 | 2 |
     | `.options TEMP=127` | 2 | 1 | 2 |
     | `.ic V(N)=3` | 3 | 1 | 3 |
     | `.param RV=3k`, the top level has `RV=1k` | 9 | 3 | 9 |
     | a device (`R8 N 0 6k`) | 3 | 6 | 3 |
     | `.param RK=3k` (the only one) | 3 | refused | 3 |
     | `.model RM R(RSH=1k)` | 3 | refused | 3 |

2. **A `.subckt` written in a code block of the sheet took the sheet's place.** The library's
   `ngspice/hpf_xschem.sch` holds a macro-model (`.SUBCKT LM741 ...`) in a code block. Its flat
   netlist began `** LM741 flat netlist` and held the macro-model's devices only: the sheet's
   own circuit and commands were not in it (`Error: incomplete or empty netlist`). The same
   for the library's `pcb/pcb_voltage_protection_embed` (`** LM358 flat netlist`).
3. **A cell of the design called like the top sheet took the sheet's place too.** The
   workarea's `sky130_tests_ase/top` places a block `mips_cpu/top`: the flat netlist of the
   sheet was that block's lines and nothing of the sheet, with nothing said. (Met while
   comparing the kept netlists; the same cause as 2.)
4. **The POLY form of a controlled source inside a block was written with wrong nodes**: the
   word `POLY(1)` was taken for a node and the node behind it was left with the block's own
   name (`EOS_X1 X1_7 PLUS X1_POLY(1) X1_16 49 1E-3 1`). Both simulators refused the line.
   The macro-model of `hpf_xschem` has two such sources, so the sheet could not give its
   figures without this.

## What it does now

- **The top level of a flat netlist is every line that stands outside every `.subckt` ...
  `.ends` pair**, once, in its order, on the side of the top cell where it stood: what stood
  ahead of the top cell ahead of the sheet's lines, what stood behind the cells behind them.
  The lines are treated as the top cell's own lines always were: an instance there is
  expanded, a device is written as a device of the top level, a `.control` block and a line
  that names a file keep their case, every other line is put in capitals.
- **The top cell is the one xschem writes as the top**: the `.subckt` line with two stars
  ahead of it, up to the `.ends` line with two stars ahead of it. A `.subckt` written in a
  code block, wherever the block is placed, and a cell of the design with the sheet's name are
  cells: their instances are expanded, and they never stand for the sheet.
- The POLY form of an `E`, `G`, `F` and `H` source in a block keeps the word `POLY(n)`; the
  controlling nodes behind it (`E`, `G`) and the controlling sources (`F`, `H`) get their flat
  names.
- A `.param` line outside the cells counts as a line of the top level for the sentence of
  issue 2247 on a name two cells set: where a block sets that name too, with another text, and
  a line reads it, the block's line has its comment line and the netlist its sentence.

What is written of the text outside the cells, kind by kind, and why:

| kind | written | why |
|---|---|---|
| a `.GLOBAL` line | yes, as it is | a block that is read from a file (its instance stays an instance) can use the global node; without the line the simulator takes that node as the block's own: 3 V hierarchical, 4 V flat on both simulators, nothing said. With no such block the line changes nothing |
| a code block placed at the end, the models of the symbols | yes, between the two marker lines xschem writes around them, comment lines and blank lines too | as the same block inside the top cell was always written |
| a code block placed at the head | yes, its comment lines apart | the marker lines of such a block are taken off ahead of this step, so its comment lines cannot be told from xschem's own |
| xschem's own comment lines of a cell (`* expanding symbol:`, `** sym_path:`, `** sch_path:`) and the blank lines between cells | no | they announce a cell the flat netlist does not hold; every flat netlist of a sheet with blocks would grow by them |
| a line a symbol carries for its block (a `.include` between the cells) | yes, the path as written | the instance of such a block stays an instance and needs the file |
| a `.subckt` ... `.ends` pair written in a code block | no; its instances are expanded | as before for a block at the end; nothing that is left in a flat netlist can place it |
| an instance (an `X` line) in a code block | expanded | a flat netlist holds no cell it could name |
| xschem's own `.end` | no; the step writes the last line | as before |
| an `.end` typed in a code block | yes, where it was typed | the lines behind it are behind it in both netlists (both simulators gave the figure of the line behind it from both) |
| a second `.param` of a name | yes, in its order | the order decides which value the simulator takes, and it is the hierarchical netlist's order |

## Measured

- The four sheets of the library, netlisted by xschem with no display, their own commands
  replaced by the same measuring commands in both netlists, on the stock ngspice (45.2) and on
  the copy of the user's build (`/home/analog/gbs15/R14/A/p3/lib_after.sh`, `sim_lib.py`):
  `test_ngspice` three averages 1.05487, 0.284776, 1.05487 from both netlists on both
  simulators; `boost` four figures of its currents the same from both netlists on each
  simulator; `hpf_xschem` the gain at 20 Hz, the largest gain and the phase the same from both
  netlists on both simulators; `sar_adc` reads its models in both netlists (both then stop at
  the co-simulation library this machine lacks, the stock one after the same figure).
- Decks of my own for each kind in the table above, flat against hierarchical, both
  simulators, `gawk` and `mawk` the same bytes: `/home/analog/gbs15/R14/A/p3/d1/`, `d2/`.
- The 403 kept netlist texts of parts 1 and 2 through the step before and after
  (`p3/bytes3.sh`, `p3/cmp3.py`): the receipt has the counts and every kind of changed line.

## Limits

- No `.subckt` pair of the top level is carried into a flat netlist. One that a code block
  holds and nothing places is not in it. **Not so for a pair written in a code block of a
  BLOCK**: a copy of it, its lines with the instance's names, is written at each instance of
  that block (two instances: `Warning: redefinition of .subckt mac, ignored` on the stock
  simulator); the figure is the hierarchical one (the second reader's `t_nested`, `t_nested2`:
  3.5 V and 7 V). Before this issue such a block's lines were ALL lost with nothing said
  (0.001 V): an older fault that the list of open pairs cured on the way. **Not where the
  pair holds a `.model` line and stands ahead of its instance** (the closing reader's
  `nest_model`): the copy inside the carried pair counts as written, the instance's own line
  is left out (issue 2288), and both simulators refuse the flat netlist (`can't find model
  'rm'`); hierarchical 5 V; before this issue 0.001 V with nothing said.
- A placed cell with no `.ends` (a `.subckt` typed into a code block without its end): its
  lines are left out of the flat netlist with nothing said, and the flat netlist runs (1 V in
  the closing reader's deck `c1`), where both simulators refuse the hierarchical netlist
  (`Mismatch of .subckt ... .ends statements`). As before this issue; not built. The step
  itself ends with status 0 and writes the whole file under both awks (row `A2288-M12`).
- A comment line of a code block placed at the head is not written (see the table).
- A text in quotes on a line outside the cells is put in capitals as on every line of a flat
  netlist (`simulation="ivlng"` on `sar_adc`'s `.model dut` line): only a `.control` block and
  a line that names a file keep their case.
- With Simulation > `LVS` > `Top level is a .subckt` ticked xschem writes the top with no
  stars. The top cell is then the first `.subckt` of the file that begins at the first
  character of its line: a `.subckt` in a code block placed at the head would be taken for it.
- The word must be written `POLY(n)` in one piece. **Node pairs in round brackets behind it
  are not read** (`EGND 99 0 POLY(2) (3,0) (4,0) 0 .5 .5`, the classic macro-model line): the
  line is refused by both simulators, as it was before with other bytes; never a figure with
  nothing said (the second reader's six decks). The other forms with no fixed number of nodes
  (issue 2175, Open 2) are as before.
- A `.control` line with no `.endc` behind it (the library's `examples/test_ac_xyce.sch`):
  the flat netlist was empty before; now it holds the sheet's lines, and behind the commands
  the rest of the text as it was written, with xschem's own `.end` ahead of the step's.
- The other ways of a netlist (Spectre, Verilog, VHDL, tEDAx) do not use this file.

## Open

1. **Repairing it at all is the driver's decision, not the user's ruling.** The other option
   of the card: say it (one sentence at `Netlist`: this flat netlist leaves out what stands
   behind the cells) and write nothing more.
2. **No `.subckt` pair is carried.** The other option: carry a pair a code block holds, so
   that a flat netlist keeps a macro-model nothing places. No simulator needs it.
3. **Is upstream told?** The step is upstream's and these faults are in upstream's tree too.
