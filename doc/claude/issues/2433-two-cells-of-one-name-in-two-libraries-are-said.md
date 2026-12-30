# 2433 — Two cells of one name in two libraries are said

**STAMP:** `v1 claim=fixed tree=e66764bc5 stamped=2026-12-30 fix=taken open=3`

Met by the second reading of issue 2425 (its first finding); as old as the netlister. The ruling (30 December
2026, the live page of decisions): a Warning that names both libraries; the netlist stays as it is.

## What a designer did and saw

Two libraries hold a cell `amp`. A sheet, or a level below it, places `la/amp` and `lb/amp`. The
netlist held one `.subckt amp`, the first one found, and both placements called it: `x2` was
drawn as `lb/amp` and simulated as `la/amp`. The netlister answered 0 and said nothing.

## Why

A netlist holds one subcircuit of a name. Every `global_*_netlist()` keeps a table of the names it has
written and passes over a symbol whose name is in it, whichever library it is of.

## What it does now (`src/spice_netlist.c`: `name_share_call()`, `name_share_block()`, `name_share_say()`)

The netlist is what it was. One line for a name:

```text
Warning: Symbol lb/amp.sym: x2 on the sheet t.sch calls the subcircuit 'amp', and the one in the netlist is not
its own: it comes from <...>/la/amp/schematic/amp.sch, not from <...>/lb/amp/schematic/amp.sch. A netlist holds one
subcircuit of a name: rename one of the two cells.
```

The same line comes from the Spectre, VHDL, Verilog and tEDAx netlisters, which share in the same
way (it says `subckt`, `entity`, `module`, `block` there), and from File > `Check and Save`
(`erc_name_share()`), whose row selects the placements of the cell that is not in the netlist.
The netlister's answer and the Netlist button are what they were.

Where the cause is not two plain placements, the facts or the cure are said in their own words:

- three or more cells of the name: `give each of them a name of its own.`
- a placement with `schematic=lb/amp.sch` beside a plain `la/amp`: `rename one of the two schematics.`
- one name given to two different cells by `schematic=amp_b`, where no file `amp_b` is there:
  `give x2 another name in its schematic attribute.`
- the first cell of the name writes no subcircuit (`spice_primitive=true`: it is described in a file the netlist
  includes), so the second one's is left out too: `the netlist holds none: la/prim.sym, the
  first cell of that name, writes none, and the one from <file> is left out.`
- one schematic, two symbols with their pins in another order: both symbol files are named.

A cell that netlists from its Verilog-A view (issue 2405) is named by that view. A block that is
written empty beside its view keeps the line of issue 2431, and gets no second one.

## What gains no line

- One cell under two names: `la/amp` and `la/amp.sym`, a relative path, the whole path, a symbolic link, the schematic
  placed as a symbol, `schematic=` with the cell's own schematic, a schematic and a Verilog-A view of one cell.
- A second cell that writes no subcircuit in this format, or that nothing in the netlist calls (switched off,
  in a block that is switched off, placed only with a `schematic` attribute or a text of another name).
- **A copy that gives the same block** (`share_same_text()`): two schematic files are compared by what is
  written of them in a block. Lines, boxes, texts, titles, launchers, the order in the file,
  a placement marked `only_toplevel=true` (a cell's own test bench commands) and one that the format ignores
  do not count; the symbols' pins and parameters do. The shipped `sky130_tests/lvnand` and
  `sky130_tests_ase/lvnand`, both under `sky130_tests_ase/top`, are such a pair: they differ
  in the commands for the top sheet alone.

## Limits

- A copy in which a device was moved, a wire is cut in other places or a name was changed is another
  schematic to the comparison, also where the circuit is the same: the line is said. What it says is true.
- `Check and Save` looks at the sheet in the window: `lb/amp` a level down is seen by the netlister only.
- One line for a name, also where three cells share it: two of the places are named.
- Names that differ only in the case of their letters are two names here; ngspice takes them for one.
- Two texts (`spice_sym_def`) given under one name to two placements of ONE cell: the first is written, no line.
- A subcircuit that carries the name of the top sheet itself is not looked at.
- Two cells of different names whose symbols give one `model=` in the template write two subcircuits of that
  name: another cause, not looked at.
- Files from the web are not compared, and gain no line.

## Open (the user's to decide)

1. **The words of the line.**
2. **A copy that gives the same block gains no line.** The netlist is right. The other choice is a line
   already then, as a warning that the two can drift apart.
3. **Whether the line turns the answer to 1** and the button red: with question 1 of issue 2406.

## Tests

`tests/headless/test_two_cells_one_name_2433.tcl` (both arms): `A` two cells, `P` a `schematic` attribute, `F`
the other formats, `N` a first cell that writes nothing, `V` Verilog-A views, `S` Check and Save, `Q` what
gains no line; the cures are followed.
