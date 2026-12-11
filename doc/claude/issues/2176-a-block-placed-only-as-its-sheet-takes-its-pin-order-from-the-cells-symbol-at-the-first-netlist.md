# 2176 — A block placed only as its sheet takes its pin order from the cell's symbol as it is saved now, at the first netlist

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-11 fix=taken open=1`

Item F of the twelfth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page
(`a-block-placed-only-as-its-sheet-takes-its-pin-order-one-netlist-late-when-its-symbol-is-saved-elsewhere`,
option `build`), answered by the user's words of 2026-12-10 ("just go with your recommendation
for all"). It was first written down in the Limits of issue 2151 (defect cards V-d3 and V-d4
of the eleventh round). The receipt is `doc/claude/left_1915_batch/receipts/R12-F-fix.md`; the
probes and logs are in `/home/analog/gbs15/R12/F/` (`pin/`, `logs/`).

## What a user did and saw

A bench places a cell `blk` as its SHEET (`blk.sch`), not as its symbol. Such a sheet takes the
ORDER of its pins from the cell's `blk.sym`. That symbol is changed somewhere else (another
tab, another xschem, an editor): its two pins change places, and it is saved. Back in the
bench's tab, a netlist. Measured on the code before this issue (the bench's nets are `NA` and
`NB`; the symbol had `A B` and is saved with `B A`):

| the netlist | before the save | first after it | second after it | a fresh xschem |
|---|---|---|---|---|
| undo on disk, whole | `x1 NA NB blk`, `.subckt blk A B` | `x1 NA NB blk`, `.subckt blk B A` | `x1 NB NA blk`, `.subckt blk B A` | `x1 NB NA blk`, `.subckt blk B A` |
| undo on disk, one level | `x1 NA NB blk` | `x1 NA NB blk` | `x1 NA NB blk` | `x1 NB NA blk` |
| undo in memory, whole | `x1 NA NB blk`, `.subckt blk A B` | `x1 NA NB blk`, `.subckt blk A B` | `x1 NA NB blk`, `.subckt blk A B` | `x1 NB NA blk`, `.subckt blk B A` |
| undo in memory, one level | `x1 NA NB blk` | `x1 NA NB blk` | `x1 NA NB blk` | `x1 NB NA blk` |

So with the undo on disk the first whole netlist had the instance line in the old order
against the definition in the new one: two nets crossed, and nothing was said. A netlist of
one level kept the old line however often it was asked, and with the undo in memory every
netlist stayed the old one. The same when the cell had NO symbol when the bench was read and
one was saved afterwards, and (the other way round) when the symbol was removed afterwards:
`x1 NB NA blk` against `.subckt blk A B` at the first whole netlist.

The other ways: Spectre and tEDAx as SPICE (undo on disk: the first netlist is not the one a
fresh xschem gives, the second is). Verilog and VHDL with the undo on disk were right at the
first netlist already (their drivers read the files before the sheet's lines). With the undo
in memory all four stayed on the old order.

The far sibling: a symbol FILE whose pins are placed pin symbols (`box.sym` places `pp.sym`
twice; `pp.sym` has `type=iopin`). `pp.sym` is saved elsewhere as a label. A fresh xschem:
`x1 box`, `.subckt box`. Before this issue, whether the bench placed `pp.sym` itself or not:
undo on disk, whole: first `x1 NA NB box` against `.subckt box`, the second right; one level:
`x1 NA NB box` at every netlist; undo in memory: `x1 NA NB box`, `.subckt box A B` at every
netlist.

## The cause

A sheet holds a copy of every symbol it places. When `load_sym_def()` makes the copy of a
sheet placed as a symbol it asks `get_sym_type()` for the pins of the cell's `.sym`
(`align_sch_pins_with_sym()`), and for the type of every symbol the file places. That function
answers from the sheet's list of symbols or, when the list has no symbol of that name, from
the symbol's FILE. Issue 2151 made the netlist look at the file of every symbol OF THE LIST and
read a changed one again; the cell's `.sym` of a block placed only as its sheet is not in the
list, and neither is a placed pin symbol the bench does not place itself. So no file of the
list was another one and nothing was read again. And where the placed symbol WAS in the list
and was read again, only names that end in `.sch` were read after it, not a symbol file that
places symbols.

## What it does now

`get_sym_type()` notes each file it looks at while a symbol is being loaded, and
`load_sym_def()` keeps the notes with the symbol's copy (`xSymbol.dep`; `xSymbol.hangs` says
that the copy asked at all). Before a netlist starts, `netlist_reread_changed_symbols()` also
looks at those files (`reread_dep_changed()`), and when one is another one it reads again
every copy that hangs on other symbols: the sheets placed as symbols, and now also the symbol
files that place symbols (`sym_hangs()`), each into its place in the list, after the other
changed symbols.

- The first netlist after the save has the instance line and the definition in ONE order, the
  saved one: `x1 NB NA blk`, `.subckt blk B A`; the netlist after it is the same file. On all
  four roads of the table above the first netlist and the second are the netlist a fresh
  xschem gives; so are Spectre, Verilog, VHDL and tEDAx, with the undo on disk and in memory.
- One level down in a block's sheet that places the cell only as its sheet, the netlist of
  that level takes the saved order at once.
- A symbol saved in another tab of this xschem is taken at the bench's first netlist. An edit
  of the symbol that is NOT saved in the other tab: the netlist takes the file, and the other
  tab keeps its edit and its mark.
- The cell had no symbol and one is saved afterwards: the first netlist takes its order.
- The cell's symbol is gone afterwards, or is there and cannot be read any more: the sheet is
  read again and takes its own order, which is what a fresh xschem gives then (before: the
  line in the symbol's order against the definition in the sheet's own, at the first whole
  netlist). When the file can be read again the next netlist takes it.
- The far sibling: `pp.sym` saved as a label, the bench placing it or not: the first netlist is
  `x1 box`, `.subckt box` on all four roads.
- The bench is not touched by the read. An unsaved edit stays on the sheet and is in the
  netlist (the netlist is made from the sheet as it stands in the window, never from its
  file); the bench stays marked changed; what was selected stays selected; the view does not
  move; no undo step is made (`u` after the netlist takes back the edit made before it); the
  bench's file and the files beside it are as they were. With the undo in memory, `u` gives
  back the copies of the earlier step with their notes, and the next netlist still takes the
  saved symbol.
- Where no file changed, nothing is read and the netlist is the file it was: the 182 sheets of
  the library, five formats, both undos, each netlist made twice, are the same before and
  after this issue (3640 netlists, by length and two checksums), and each first netlist is its
  second. The tree's four examples with sheets placed as symbols, on a scratch copy with every
  symbol and sheet file given another time and the same content: every netlist is the file it
  was (80 of 80: five formats, both undos, whole and one level).
- Nothing is said when a copy is read again, as issue 2151 has it.
- The time of a netlist on the tree's examples is the same before and after within what the
  shared machine lets one measure (the receipt has the figures). The cost where nothing
  changed: one look at each noted file at each netlist; a file that was NOT there costs one
  question to the libraries each time, for as long as it is missing (a block placed as its
  sheet whose cell has no symbol at all is such a case).

## Limits

- **The one state of issue 2151 stays as it is built: nothing is read again there.** A copy the
  netlister made for a `schematic=` attribute is still held from a netlist that kept its
  symbols. With the cell's symbol saved elsewhere in that state the netlist is the file of
  before this issue (undo on disk, whole: `x1 NA NB blk`, `x2 NA NB blk2` against `.subckt blk
  B A`, `.subckt blk2 B A`; the second whole netlist is right), and the built sentence is said,
  with the cell's symbol as the file that was saved: `Symbol blk_z.sym was saved elsewhere and
  is NOT read again for this netlist: a copy of a symbol made for a schematic= attribute is
  still held from a netlist that kept its symbols. A whole netlist drops that copy, but that
  netlist itself can mix the sheet's lines with the saved definitions: make the whole netlist a
  second time and use the second.` Before this issue nothing was said there. Where the noted
  file was REMOVED or cannot be read any more the sentence says that of it, not that it was
  saved (the repair pass, ruling R4): `Symbol blk.sym is gone or cannot be read, and the sheet
  placed with it is NOT read again for this netlist: a copy of a symbol made for a schematic=
  attribute is still held from a netlist that kept its symbols. A whole netlist drops that
  copy, but that netlist itself can mix the lines of before with the definitions as they are
  read now: make the whole netlist a second time and use the second.` The state is also
  met now when the base of the held copy is a symbol file that places symbols and a symbol it
  places was saved (it would be read with them). Driven with the far sibling's cells and a
  held copy: the instance lines and the definitions are those of before this issue at every
  netlist (one level `x1 NA NB box`, `x2 NA NB box2`; the first whole netlist those lines
  against `.subckt box`, `.subckt box2` with no pins; the second whole netlist right), and the
  sentence is said with the pin symbol's file where nothing was said. (Before, when the bench
  placed the pin symbol itself, that one symbol was read again there and the block was not.)
  Making the first netlist right in that state is not part of this issue.
- **With `keep_symbols` set nothing is read again**, as before.
- An embedded symbol, a generator and a symbol from the web keep the sheet's copy, as before;
  the files such a copy asked are not looked at (by the code, not driven).
- **A copy whose OWN file is gone or cannot be read keeps the copy**, as issue 2151 has it,
  also when a file noted on it changed. Driven (the sheet made unreadable after its cell's
  symbol was saved): every line is the one of before this issue (`x1 NA NB blk` at netlists of
  one level and with the undo in memory; undo on disk: the first whole netlist has the copy's
  line and the second has no line for the block, issue 2151's Limit), and when the sheet can
  be read again the next netlist has the saved order.
- Only the files that were asked for a TYPE or for the pin order are noted. The drawing of a
  placed symbol (its lines, read for the picture of the block) is not: a change of it alone
  reads nothing again.
- **A symbol of the same name put EARLIER on the search path after the bench was read is taken
  at the first netlist** (the repair pass, ruling R3; before it the first whole netlist was
  crossed there with the undo on disk, `x1 NA NB blk` against `.subckt blk B A`, and the old
  line stayed otherwise: the second reader's road `earlier`, 16 of 20 first netlists). The door
  asks the libraries again for every noted name (`reread_dep_changed()`): one question a note
  at every netlist. What that costs where nothing changed: the count of the questions was
  taken on a build with the check and on one without (`abs_sym_path` wrapped; the wall clock
  of this shared machine moved by 40 % between two runs and cannot show 2 ms). On the two
  largest sheets of `sky130A/xschem_libs` and the two largest of the library, whole and one
  level, both undos: the SAME count with and without (those sheets hold no cell placed only as
  its sheet), so nothing is added there. On the library's `LCC_instances` and `poweramp_lcc`:
  16 and 11 questions more a netlist, about 0.01 ms each with the tree's own library path. A
  question costs 0.2 to 0.4 ms with the workarea's library path (measured on its own
  netlists), so a bench there with more than about six cells placed only as their sheets pays
  more than 2 ms a netlist for it.
- The symbols of the bench's own list are looked at where they were read, as issue 2151 has
  it: for THEM a file of the same name put earlier on the search path is still not seen. A
  noted name is asked without the `.sym` a sheet of file version 1.0 leaves out.
- A sheet placed as a symbol INSIDE another sheet placed as a symbol: as issue 2151's Limits
  say (the sheets are read in the list's order, once).
- Where the system gives no fine file time and no file number (a Windows build), a file
  written in place within the second in which it was read, with the same size, is not seen as
  another file (issue 2151's Limit).
- A netlist asked on the command line (`xschem -n ...`) is made right after the sheet is read;
  that door was left as it was.
- Not driven: ASE-L's own doors (`Netlist and Run`, `Recreate`): by their code they call the
  `netlist` command, where the read stands.

## Open

1. **Should the built sentence be said in the one state when only the cell's symbol was
   saved?** Today (built): it is said, with the symbol's file, because the first whole netlist
   there can cross two nets. The other way: nothing is said there, as before this issue. The
   state itself (making its first netlist right) is a card of the batch that the user has not
   started.

Whether a symbol that is read again should be named is Open 1 of issue 2151, not decided here.

## Checks

`tests/headless/test_netlist_sheet_takes_cell_symbol_2176.tcl`, registered on both arms. Its
rows read the netlist's file and compare it, whole, with the netlist a fresh read of the saved
files gives: the card's steps (A), the symbol not there and saved later (N), gone (G), saved
again with the same content (S), unreadable (U), Spectre, Verilog, VHDL and tEDAx (W), an
unsaved edit, the selection, the view and `u`, also with the undo in memory (E), `keep_symbols`
(K), the one state and its sentence, also for a symbol that is removed and one that cannot be
read (Z), a symbol of the same name put earlier on the search path (V), the symbol saved by a
second xschem process under its own time limit (X), the far sibling with the pin symbol on
the bench and not (C), one level down (L) and, with a display, the symbol saved and edited in
another tab (T).
