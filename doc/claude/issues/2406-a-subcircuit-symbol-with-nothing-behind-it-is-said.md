# 2406 — A subcircuit symbol with nothing behind it is said

**STAMP:** `v1 claim=fixed tree=7c1a45b49 stamped=2026-12-29 fix=taken open=5`

## What a designer did and saw

A symbol `nobody.sym` of type `subcircuit` is placed twice on a bench. Its schematic was
never drawn (or its file was renamed, or the symbol was copied without it). The bench is
netlisted and the netlist holds, for that cell:

```text
.subckt nobody a b
.ends
```

and a Verilog, a VHDL, a Spectre or a tEDAx netlist holds the same thing in its own words:
the block's header and its end with nothing between them. A simulator takes such a block
without a word: the two placements connect nothing and the run "works".

What was said depended on the door. A netlist asked with `-noalert` (ASE-L's netlist
step, every script, `xschem netlist -messages`) said nothing; the netlister answered as
for a clean sheet. File > Check and Save had no row for it. The editor's own Netlist, on a
screen, shows a box `Unable to open file: <file>` for such a block (`load_schematic()`
asked with its alert; read from the code, not driven on a screen here).

## What it does now

Each of the five block writers (`spice_block_netlist()`, `spectre_block_netlist()`,
`verilog_block_netlist()`, `vhdl_block_netlist()`, `tedax_block_netlist()`) says ONE line
for such a symbol right before it loads the block's schematic (`netlist_empty_block_say()`,
`src/spice_netlist.c`), when that schematic is a local file that is not there
(`block_schematic_missing()`):

```text
Warning: Symbol nobody.sym: its schematic is not there (<folder>/nobody.sch): the netlist
holds its subcircuit with nothing inside. Draw the schematic of the cell, or give the cell
a Verilog-A view, or write the subcircuit into spice_sym_def on the symbol, or set
spice_primitive=true on the symbol if the cell is described in a file that the netlist
includes (no subcircuit is written then).
```

(one line; folded here). It names the symbol, the file that was looked for, and what a
designer can do. The words follow the format: `subckt` and `spectre_primitive=true`,
`module` and `verilog_primitive=true`, `entity` and `vhdl_primitive=true`, `block` and
`default_schematic=ignore` for tEDAx, which has no attribute of its own: its line says
that this one takes the block out of every format (`... (no block is written then, in any
format).`). Each format but tEDAx also names the attribute that carries the block's own
text (`<format>_sym_def`), the way the two shipped cells of the scan below give theirs. Only a SPICE
netlist that is not made for LVS offers the Verilog-A view (issue 2405).

* **One line for a symbol**, whatever the number of its placements and however deep it is
  met (through a cell used twice: one line). A block writer is called once for a cell.
* **The netlist is byte for byte what it was, and the netlister answers what it answered**:
  the line is in `xschem netlist -messages`, in the text of the ERC window and in `xschem
  get infowindow_text`, as the lines of issues 2401 and 2402 are.
* **Check and Save** shows it as a WARNING row: `xschem check_schematic` asks, for every
  symbol of the sheet, what the netlister of the sheet's format asks before it writes a
  block (`erc_empty_blocks()`), and says the same line. A click on the row selects every
  placement of that symbol on the sheet, as the rows of the netlister's other `Symbol`
  lines do.
* **A cell whose only other view is Verilog-A.** In a SPICE netlist the view is its body
  (issue 2405) and nothing is lacking. Where the netlist does not use the view the line
  says so and names the view: `... is not there (<file>) and only a SPICE netlist uses the
  cell's Verilog-A view (<view>): ...` in the four other formats, `... and a netlist for
  LVS does not use the cell's Verilog-A view (<view>): ...` in a SPICE netlist for LVS.
* **Nothing is said where nothing is lacking**: a cell that has a schematic; a symbol
  whose block the format leaves out (`<format>_primitive=true`, `default_schematic=ignore`,
  a type that is no subcircuit); a symbol that carries its definition (`<format>_sym_def`);
  a schematic that a generator makes or that comes from the web; a netlist of one level
  (`-nohier`), which writes no block.

## Every tracked sheet, in five formats

On 2026-12-29 every sheet of `git ls-files '*.sch'` at the tree of the stamp (the sheets
this issue and issue 2405 add are not among them) was netlisted in the five formats by the
code before and by this code, with `-noalert -messages`: every netlist is byte for byte
the same, and every answer of `-messages` is the same once the new lines are taken out.

The line is said on nine sheets, for two cells, in the four formats other than SPICE and
in no SPICE netlist (counted again in the repair pass of 2026-12-29: one line a sheet in
Verilog, where the netlist of `0_examples_top` names `comp3_read.sym` and not `ne555.sym`;
in VHDL, Spectre and tEDAx `0_examples_top` gets a line for each of the two):

| symbol | sheets | what the cell is |
|---|---|---|
| `ne555.sym` of `xschem_library/examples` and its three copies in the nested libraries (`examples/ne555`) | `test_ne555` and `0_examples_top`, four copies each (`0_examples_top` not in Verilog) | a cell whose body is a SPICE file: `spice_sym_def="tcleval(.include ...)"`, no schematic |
| `comp3_read.sym` of `xschem_library/inst_sch_select` | `inst_sch_select`, and the four `0_examples_top` above it | the same: `spice_sym_def`, no schematic |

**The rule these two show:** a symbol whose body is given for SPICE only (`spice_sym_def`)
has no body in the four other formats. Its SPICE netlist holds the definition and gets no
line; its Verilog, VHDL, Spectre and tEDAx netlists hold an empty block, and the line
there is true. The cure it names (`verilog_primitive=true` and its sisters) is the one for
such a cell. No sheet gets a line for a symbol that is meant to have an empty block in the
format it is netlisted in. No shipped sheet or symbol was changed.

## Limits

1. **Check and Save sees the sheet it is on.** A symbol met only below the sheet is said
   by the netlister, and by Check and Save on the cell that holds it (row `E2406-H4`).
2. **A schematic that one placement names for itself** (the `schematic` attribute on an
   instance) is said by the netlister, under the name of the symbol the netlister makes
   for it; Check and Save does not see it, and its row could not select the placement by
   that name.
3. **For a cell of a nested library the file named is the one the loader falls back to**
   (`<lib>/<cell>/symbol/<cell>.sch`), not the place the Library Manager would make the
   schematic view in (`<lib>/<cell>/schematic/<cell>.sch`). A schematic made there is
   found.
4. **The editor's box is as it was** (`load_schematic()` is asked as before): a Netlist
   asked from the editor without `-noalert` shows `Unable to open file` for such a block,
   and the line is in the ERC text too. Not driven on a screen here.
5. **A symbol's name that holds a blank** is cut at the blank by Check and Save
   (`chksave::erc_findings`, as for the netlister's other `Symbol` lines): the row is
   shown and its click selects nothing.
6. With a file for each block (`split_files`) and a symbol that asks for another format's
   block (`verilog_netlist=true` in a SPICE netlist), the netlister says the line in that
   other format's words; Check and Save asks as the sheet's own format does.

## Fenced

`tests/headless/test_empty_block_said_2406.tcl`, in both lists of
`tests/run_regression.tcl`; fixtures `tests/headless/fixtures/empty_block/` (and the cell
with a Verilog-A view of `fixtures/veriloga_view/`). Rows `W` the line in each format, `K`
the netlists and the answers (golden files written by the code before), `H` below the
sheet, `C` Check and Save and its click, `N` nothing lacking, `V` a Verilog-A view.

Seen red: on the code before `W1` to `W7`, `H1`, `H4`, `C1` to `C3`, `V1` to `V4`; by a
mutant of the C `N1` to `N6` (`N5` by the lookup by cell name of `erc_empty_blocks()`
taken out, `N6` by the exemption of a generated symbol taken out of
`block_schematic_missing()`). Not seen red: `K1` to `K7` and `H2` (bytes and
answers this issue does not change), `H3` (no block is written there), `G1`.

## Still open

1. Whether the line should turn the netlister's answer to 1, so that the ERC window comes
   up by itself after the editor's Netlist. It does not, as the lines of issues 2401 and
   2402 do not.
2. Check and Save does not see a schematic that a placement names for itself (limit 2).
3. For a nested library the line names the fall-back file (limit 3).
4. A symbol whose body is given for SPICE only gets the line in the four other formats;
   whether such a symbol should be passed over there is the user's to say.
5. The editor's box `Unable to open file` for the same block is still shown (limit 4).

## The repair pass (2026-12-29, after a second reading)

1. **The functions moved** from `src/netlist.c` to `src/spice_netlist.c`, unchanged in
   what they do: `src/netlist.c` is one of the files whose Tcl variables the capture of a
   fluid case must record (row `V1` of `tests/headless/test_fluid_capture_1817.tcl`), and
   the read of `lvs_netlist` there reddened that row. The netlister's code is no road of a
   move; it now stands where that fence does not look. The file it moved into has a fence
   of its own: row `P3` of `tests/headless/test_vhdl_component_index_1611.tcl` reads every
   `check_lib(1,` line of the four sibling netlisters and asks that it names the index of
   its symbol. The line of `erc_empty_blocks()` spells `xctx->sym[i]` for it, and the row
   now expects that fourth line.
2. **The sentence** names `<format>_sym_def` beside `<format>_primitive=true`, and the
   tEDAx line says that `default_schematic=ignore` takes the block out of every format
   (row `W8`).
3. **A SPICE netlist says nothing for a cell that has a Verilog-A view** where the block is
   written empty because no placement netlists from it (each names a schematic of its own,
   or is left out): that netlist is what the code before wrote, and nothing is lacking
   (issue 2405, rows `V2405-U1` to `U8`).
4. **Rows** `N5` (two symbols of one cell name: one block, one line, one row of Check and
   Save) and `N6` (the tree's sheet of generated symbols gets no line).

## Limits added by the repair pass

6. **A sheet read from the web** (`is_from_web()`) is exempt as a generated symbol is; no
   row holds that exemption, because a row would have to fetch a file.
7. **The file the line names** is what `get_sch_from_sym()` answers, as the netlist's own
   `** sch_path:` comment names it. For a placement or a symbol whose `schematic=` names a
   file that is not there, that is a path under the folder xschem was started in and a
   symbol name the netlister made up; in a nested library it is `<cell>/symbol/<cell>.sch`,
   where a schematic never lives. The cure "draw the schematic of the cell" is to be read
   for the cell, not for that path. Naming the place a designer would save the schematic
   to needs one line for a cell and a second lookup; it is not built.

## After the closing reads of issue 2405 (2026-12-29)

In a FLAT SPICE netlist the line no longer names "give the cell a Verilog-A view" among
its cures: a flat netlist refuses a cell that netlists from its view (issue 2405, Limit 3),
so the cure was not one there. `netlist_empty_block_say()` reads `flat_netlist`; row `W9`.
