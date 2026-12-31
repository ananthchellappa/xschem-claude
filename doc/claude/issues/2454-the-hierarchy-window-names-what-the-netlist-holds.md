# 2454 — The Hierarchy window names what the netlist holds for a block, and says when a text on the instance is not used

**STAMP:** `v1 claim=fixed tree=ddaa433d9 stamped=2026-12-31 fix=taken open=2`

Reported by the work on issue 2442 (its first limit, the user's card 1409).

## What a designer saw

A subcircuit written into `spice_sym_def` of ONE placed block, with no `schematic` attribute beside
it, is not in the netlist: the block's own schematic is. The block's row in the Hierarchy window
(`traversal` typed at the prompt) said `tf defined in instance spice_sym_def`, and `Sch` showed that text.

## The rule of the netlister, which the row did not follow

A definition on the instance reaches the netlist only through the symbol that
`get_additional_symbols()` (`src/actions.c`) makes for a `schematic` attribute with a name no other
block has. The row read the two attributes itself. It was wrong wherever the netlister's rule says
something else, not in the reported case alone. A real netlist of each, beside its row (the rows of the suite):

| the instance carries | the netlist holds | the row said | the row says now |
|---|---|---|---|
| a text, no `schematic` | the block's schematic | instance text | `lib/tf.sch (text on x1 not used: no schematic attribute)` |
| a text, no `schematic`; the symbol a text too | the symbol's text | symbol text | the same, and the words behind it |
| a text, `schematic` with a name of its own | the instance's text | right | as before |
| a text, `schematic=""` | a call that names no block (Not cured, 2) | instance text | the schematic, `...: empty schematic attribute` |
| a text, `schematic` naming the block's own schematic | the block's schematic | instance text | the schematic, `...: same name as lib/tf.sym` |
| a text, `schematic=tf` or `tf.sch`, the bare name of its own cell | the block's schematic: one block is written for a cell name | instance text | the same |
| a text, `schematic` naming another placed block | that block's symbol text or schematic | instance text | that, and the words |
| x1 and x2 with one `schematic` name, each with a text | the first one's text, for both | each its own | x2: `own defined in instance spice_sym_def of x1 (text on x2 not used: same name as x1)` |
| the same with `schematic=own` and `schematic=lib/own` | the first one's text, for both | each its own | the same |
| x2 with no text, x1 of the same name with one | x1's text | the schematic | `own defined in instance spice_sym_def of x1` |
| a text that is empty once its Tcl is worked out | the symbol's text, or the schematic | instance text | that |
| anything, and the symbol is left out (`spice_ignore`, `spice_primitive`, `default_schematic=ignore` with no `schematic`) | no block | the text or the schematic | that, and `(no block in the netlist)`; the tip says why |
| any text, in a window that netlists in Spectre, Verilog, VHDL or tEDAx | that format's own attribute | always `spice_sym_def` | `spectre_sym_def`, `verilog_sym_def`, `vhdl_sym_def`; none in tEDAx |

## What it does now

- **`xschem instance_definitions <attribute>`** (`instance_definitions()`, `src/actions.c`) runs
  `get_additional_symbols()` itself and answers, for each instance of the sheet, whose definition the
  netlist holds and why a text of the instance's own is not used. The rule is not written a second time.
  One block is written for a CELL name, from the first symbol of that name (`sheet_blocks()`): `lib/own`
  and `own` are one block. The symbols that lie in memory without being on the sheet (of sheets that a walk
  went down to, of a block deleted since) do not count, because the netlister reads its symbols anew;
  with `keep_symbols` or the undo in memory it does not, and there they do.
- **The row** (`traversal_holds`) names that source. The words about an unused text stand behind the
  schematic's name and are no part of it: `Sch` opens the schematic, `Upd` with nothing typed changes
  nothing, and a name typed with or without the words behind it is applied. The words never get into the
  sheet's file: they are cut off from their first letters on, and where a piece of them is left in the
  line, `Upd` changes nothing and says so.
- **The tip of such a row** says what the netlist holds and the cure: a `schematic` attribute with a
  name that no other block has, not the one of the cell itself either, and the same name in the `.subckt` line of the text. In a row that shows
  a schematic it is typed right there, then `Upd`; no file of that name is needed.
- **`Sch`** shows the text the netlist holds, also where it is another instance's, and says where that
  one is edited.
- **The Cellview window** (`cellview`): the attribute of the window's format; and a placement with a
  `schematic` of its own and no text, of a symbol that has one, is `defined in symbol` (it said
  `instance`) and its `Sch` opens the symbol's text for editing (it opened for reading only).
  Of two symbols with one cell name the row of the second names the first one's text, `of` that symbol.
- **ASE-L's terminal currents** (`ase::ui::sod_term_sym_def`): a click on a pin of such a block took
  the port's name from the unused text, a current the simulator does not have (`x1:zz` for `x1:a`).

The netlist is what it was: no line of a netlister is changed.

## Not cured: other causes (4 is read from the code, the others are measured)

1. **An unused text still turns the pins of the call round.** `has_included_subcircuit()` (`src/token.c`) reads
   the instance's text for the ORDER of the nodes without asking whether the text is used. With
   `.subckt t3 p n` on the instance alone and a symbol with the pins n, p the netlist holds
   `x1 netp netn t3` and `.subckt t3 n p`: the two nets are crossed, with no word. Only where the text
   has a `.subckt` of the block's own name and lists its pins in another order. This is issue 2456, not cured.
2. **`schematic=""`** gives a call that names no block (`x1 net1` and nothing behind; `(null)` in Verilog), text or not.
3. **An instance that is left out by itself** (`spice_ignore=true` on the instance) and a block with
   `spice_stop=true` (header only) have a row like any other.
4. **A cell with a Verilog-A view and no schematic** shows its missing `.sch` (issue 2405 writes the view).
5. **A `schematic` file that is not there**, with no text: the row names it on red; the netlist holds
   the cell's own schematic under that name.
6. **`@symname` in a Verilog or VHDL text** is written as it stands.

## Limits

- The question is asked of one sheet at a time. Two sheets that give one name to two different blocks
  share the first one met by the netlister; the netlist says so itself (issue 2433).
  In the window a cell PLACED on a sheet the walk was on before is known on the next one, unless that sheet
  lies deeper (the netlister takes level after level). A text on an instance of another sheet is not known, nor a cell of a
  sheet the walk comes to later.
- Two names with one cell name and no text in either: each row shows its own schematic, the netlist holds the first.
- **A text that is not used still sets the order of the nodes on its call line** (issue 2456, not cured).
- Under a block whose netlist is a text the window still lists the blocks of the schematic it has.
- The row of a device that is no block, and `Sch` in it, are as before.

## Open (the user's to decide)

1. **The words** of the row and of the tip.
2. **The crossed pins** (Not cured, 1): a cure changes netlists; issue 2456 is held for it.

## Tests

`tests/headless/test_hierarchy_row_names_the_netlist_2454.tcl`, both arms. Every case is netlisted and the
block that the instance's line calls is looked up in the file: its source is compared with the row.
Row `S1` of `test_hierarchy_window_keeps_its_place_2442` has the words behind the symbol's text.
