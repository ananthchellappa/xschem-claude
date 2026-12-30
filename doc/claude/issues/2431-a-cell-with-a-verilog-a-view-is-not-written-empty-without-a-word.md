# 2431 — A cell with a Verilog-A view is not written empty without a word

**STAMP:** `v1 claim=fixed tree=58ce35c25 stamped=2026-12-30 fix=taken open=2`

Found by the second reading of issue 2425; as old as issue 2405.

## What a designer did and saw

A cell with a symbol, a Verilog-A view and no schematic is netlisted from the view, where a
placement netlists from that symbol. Three sheets gave `.subckt vamp ...` and `.ends` with
nothing between them, the netlister answered 0, and nothing was said:

1. Two libraries hold a cell `vamp`. One placement of `la/vamp` names a schematic of its own
   (`schematic=la/body.sch`), another placement is `lb/vamp`. Also with `lb/vamp` a level down,
   where the second cell has a real schematic, and where the placement itself says
   `schematic=lc/vamp.sch`.
2. One symbol under two names: `la/vamp` with a schematic of its own, and the same symbol
   placed by a relative path (`../la/vamp/symbol/vamp.sym`).
3. The only placement says `schematic=la/vamp.sch`, and that file is not there.

## Why

A netlist holds one subcircuit of a name. The marks of issue 2405 go by the symbol: nothing
netlists from `la/vamp`, so its block is written with nothing inside, as it always was; it is
the first of its name, so it is the block that the other placement calls.

## What it does now (`src/spice_netlist.c`)

**One symbol under two names (2) is one symbol**: a name with `./` or `../` in it is taken by
the file it leads to (`veriloga_use_name()`), and the netlist holds the device.

**In the other two** the netlist is what it was. Filling the block could take the wrong library's model, so it is
said instead. For every block written with nothing inside whose cell has a view and that a
placement calls, one line (`veriloga_cell_mark()`, `veriloga_empty_say()`):

```text
Warning: Symbol la/vamp.sym: the netlist holds its subcircuit with nothing inside, and a
placement of lb/vamp.sym uses it. A netlist holds one subcircuit of a name: rename one of the
two cells.
```

and, where the `schematic` attribute names a file that is not there:

```text
Warning: Symbol la/vamp.sym: the netlist holds its subcircuit with nothing inside, and a
placement with schematic=la/vamp.sch uses it. That schematic is not there. Take the schematic
attribute off the placement (the cell's Verilog-A view is netlisted then), or draw the
schematic.
```

File > `Check and Save` has the same lines for the sheet in the window
(`erc_empty_view_block()`). The netlister's answer and the Netlist button are what they were, as
for the lines of issue 2406. A netlist that is right gains no line, and neither does an empty
block that nothing calls.

## Limits

- One line for a block, naming the first placement met, however many call it.
- `Check and Save` looks at the sheet in the window only: it does not see `lb/vamp` a level
  down, and where a sheet below places `la/vamp` itself (the block is filled then) it still
  says the line.
- Names that differ only in the case of their letters are two names here; ngspice takes them
  for one.
- Where the block is filled from `la/vamp`'s view and `lb/vamp` is placed too, both call it,
  with no line about it. Older, and not this issue: the block is not empty.

## Open (the user's to decide)

1. **The words of the two lines.**
2. **Whether the line turns the answer to 1** and the button red: with question 1 of issue 2406.

## Tests

`tests/headless/test_veriloga_empty_block_said_2431.tcl` (both arms): `A` two libraries, `B` two
names, `C` the schematic that is not there, `S` Check and Save, `Q` what gains no line; each
cure the lines name is followed.
