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
(`erc_name_share()`), whose row selects the placements that call a block that is not their own: all of them, of two
or three cells, and no other placement of those cells. It names the same cell as the netlister's line also
with the undo in memory and with `keep_symbols`, where the netlister takes the cells in the order they
came into the window. The netlister's answer and the Netlist button are what they were.

Where the cause is not two plain placements, the facts or the cure are said in their own words:

- three or more cells of the name: `give each of them a name of its own.`
- a placement with `schematic=lb/amp.sch` beside a plain `la/amp`: `rename one of the two schematics.`
- one name given to two different cells by `schematic=amp_b`, where no file `amp_b` is there:
  `give x2 another name in its schematic attribute.`
- the first cell of the name writes no subcircuit (`spice_primitive=true`: it is described in a file the netlist
  includes), so the second one's is left out too: `the netlist holds none: la/prim.sym, the
  first cell of that name, writes none, and the one from <file> is left out.`
- one schematic, two symbols with their pins in another order: both symbol files are named.
- **one schematic (or a copy of it), two symbols with other parameters, and the netlist is wrong for one of them**:
  `the one in the netlist has the parameters of another symbol: those of <...>/la/para.sym, not those of
  <...>/lb/para.sym (gain, w)`. See the next section.
- **the other way round, a cell that is described outside the netlist beside one that is not**: `la/prim` has
  `spice_primitive=true` (or `default_schematic=ignore`), `lb/prim` writes a subcircuit `prim`, and
  the placement of `la/prim` calls that one: `the one in the netlist is another cell's: it comes from <file>.
  la/prim.sym writes none of its own (spice_primitive=true: the cell is described elsewhere).` The line comes only
  where the text the placement writes names the cell, not where it names a model of its own.

A cell that netlists from its Verilog-A view (issue 2405) is named by that view. A block that is
written empty beside its view keeps the line of issue 2431, and gets no second one.

## Parameters: when the netlist is wrong (`share_params()`)

Read in the netlist's text, and run in ngspice. `la/para` and `lb/para` stand for one schematic:

| the two symbols | in the netlist | for `x2`, the second one |
|---|---|---|
| `gain=2` and `gain=5`, each call hands `gain` on | `.subckt para in out gain=2`, `x2 ... para gain=5` | right: no line |
| the same, no call hands it on, the schematic uses it | `.subckt para in out gain=2`, `x2 ... para` | runs with 2: the line |
| only the second has `w`, the schematic uses it | no `w` on `.subckt`, `x2 ... para w=3` | the simulator stops at an undefined `w`: the line |
| only the second has `w`, nothing uses it | the same | right: no line |
| the same parameters in another order | the order on `.subckt` | right: no line |

A Verilog and a VHDL netlist hand on what the placement itself has; a tEDAx one hands on nothing.

## What gains no line

- One cell under two names: `la/amp` and `la/amp.sym`, a relative path, the whole path, a symbolic link, the schematic
  placed as a symbol, `schematic=` with the cell's own schematic, a schematic and a Verilog-A view of one cell.
- A second cell that nothing in the netlist calls (switched off,
  in a block that is switched off, placed only with a `schematic` attribute or a text of another name).
- **A copy that gives the same block** (`share_same_text()`): two schematic files are compared by what is
  written of them in a block. Lines, boxes, texts, titles, launchers, the order in the file,
  a placement marked `only_toplevel=true` (a cell's own test bench commands) and one that the format ignores
  do not count; the symbols' pins do, and their parameters as told above. The shipped `sky130_tests/lvnand` and
  `sky130_tests_ase/lvnand`, both under `sky130_tests_ase/top`, are such a pair: they differ
  in the commands for the top sheet alone.

## Limits

- Whether a schematic uses a parameter is read in its text: a net, a pin, a device or a comment with the name of
  the parameter counts as a use (the path of a symbol does not), and the line can then be said where the netlist is right. A parameter used only a level
  further down, through a name made by Tcl, is not seen.
- In a VHDL and a Verilog netlist two copies whose symbols have other PINS gain no line: these connect by name.
- A cell of the user's own with the name `launcher`, `title` or `title-...` in a library `devices`, or placed
  with no library in its name, counts as decoration in the comparison of two copies.
- A `schematic` attribute that is a Tcl command (`tcleval(...)`) is run a few times more for one netlist or one
  Check and Save: one that counts its calls sees it.
- The row of Check and Save selects by the placements' names: two placements of one name are both selected.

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
the other formats, `N` a cell of the name that writes nothing, `V` Verilog-A views, `S` Check and Save, `Q` what
gains no line; the cures are followed.
