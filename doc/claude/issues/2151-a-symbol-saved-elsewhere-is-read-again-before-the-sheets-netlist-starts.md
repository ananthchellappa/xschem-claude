# 2151 — A symbol saved elsewhere is read again before the sheet's netlist starts

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=1`

Item V of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the evening of 2026-12-09
(`symbol-saved-from-another-tab-or-program-reaches-the-sheets-netlist-one-netlist-late`, option
`read-first`; first written down as defect card X4 of the tenth round, finding F2 of
`doc/claude/left_1915_batch/receipts/R10-X-fix.md`). The receipt is
`doc/claude/left_1915_batch/receipts/R11-V-fix.md`: it names the probes, the logs and the two
readings that followed the first cut. This file describes the last state.

## What a user did and saw

A bench places a block. The block's symbol is changed and saved somewhere else: in another tab
of the same xschem, in another xschem, or in an editor. Back in the bench's tab, a netlist.

- The block's definition was that of the saved symbol, and the instance line was still that of
  the symbol as the bench had read it. With the card's cells (a symbol whose format had a
  stray brace, corrected in the file): `.subckt blk_close A B` and `x1 A B blk_close m=`.
  Nothing was said. The netlist after that one was right (`x1 A B blk_close`). With ASE-L the
  run between the two ended in `Status: Error` (measured for the card in the tenth round).
- A netlist of one level (Shift-N, `xschem netlist -nohier`) never took the saved symbol,
  however often it was asked.
- With the undo kept in memory (`xschem undo_type memory`) a whole netlist did not take it
  either, however often it was asked.
- When the saved symbol had another number of pins, the instance line had the old number of
  nets and the definition the new number of pins.
- A block whose symbol's file was not there when the bench was read, and was saved elsewhere
  afterwards: the first netlist had the block's definition and no instance line for it.

## The cause

A sheet holds a copy of every symbol it places, read when the sheet was read
(`link_symbols_to_instances()`, `load_sym_def()`). The SPICE, Spectre and tEDAx drivers
(`global_spice_netlist()` and its siblings) write the sheet's own lines from those copies
first. Only then do they drop the copies and read the files again (`remove_symbols()` and the
undo's `pop_undo(2, 0)`), to be rid of symbols that are no longer placed before they walk
down; the definitions are written after that, from the files. At their end they do it once
more, which is why the next netlist was right. The read was never meant to pick up a changed
file; it did so as a side effect, and too late for the sheet's own lines. A netlist of one
level has no walk down and so no read at all. With the undo kept in memory the pop gives back
the copies it kept, not the files.

## What it does now

Before a netlist starts, xschem looks at the file of every symbol the sheet holds. A symbol
whose file is no longer the one the sheet read (another time, another size, or another file
under that name) is read again; the others stay as they are
(`netlist_reread_changed_symbols()` in `src/save.c`, called at the `netlist` arm of
`src/scheduler.c` and at the key of a netlist of this level in `src/callback.c`;
`load_sym_def()` notes with the symbol which file it read and what that file was, as issue
1980 notes an autosave file). A symbol whose file was not there when the sheet was read is
read as soon as a file of its name is there.

**The symbol keeps its place in the sheet's list of symbols.** It is read at the list's end
and, once it is in hand, put where the old copy stood; the old copy is freed from the end. No
other symbol moves, no instance is linked anew, and the names of the list in order are the
same before and after. This is part of the netlist: a netlist writes ONE definition for a
cell name, from the first symbol of the list that has the name, and none when that one is a
primitive of the format. A first cut of this issue read the symbol in at the list's END; with
a cell placed under two symbols (the tree's example `LCC_instances`: `cmos_inv` as its sheet
and as a symbol that is a Verilog primitive) a save of the block's sheet then took `module
cmos_inv` out of the netlist without a word (undo kept in memory: at every netlist after; undo
on disk: at a netlist with `-keep_symbols` after a netlist of one level). The second reading
of the batch found it (the receipt, `### Repair pass 1`); rows T1 to T3 and S2 hold the place.

**A sheet placed as a symbol is read again after the other symbols, and whenever one was.**
Such a sheet takes the ORDER of its pins from the `.sym` of its cell, and the type of every
symbol it places from that symbol; `load_sym_def()` asks `get_sym_type()` for both, and
`get_sym_type()` answers from the sheet's list when the list has a symbol of that name, from
the file only when it has none. So the copy of such a sheet hangs on other symbols' files and
on what the list holds when it is read. The read therefore goes in two steps: first every
changed symbol that is not such a sheet, into its place; then, when one was read or the own
file of such a sheet is another one, EVERY sheet placed as a symbol, into its place. With a
cell placed as its sheet and as its symbol, and the symbol saved elsewhere with its pins in
the other order, the first netlist is the one a fresh xschem gives. Before this step the
sheet kept the old order against the new definition: two nets crossed, without a word (the
closing reading of repair pass 1 found it; rows Y1 to Y5).

- The first netlist after a save elsewhere has the saved symbol in the instance line and in
  the definition: `.subckt blk_close A B` and `x1 A B blk_close` with the card's cells. The
  netlist after it is the same file, line for line.
- So at every door: the key `n` and the menu, `xschem netlist`, ASE-L's netlists (`Netlist and
  Run`, `Recreate` and the one the search for a design variable writes for itself: by their
  code they call the `netlist` command, and a check drives the command with their flags), the
  key of a netlist of this level (Shift-N) and
  `xschem netlist -nohier`; with the undo on disk or in memory; one level down in a block's
  sheet as at the top. The read stands at the door, before the driver of a format is chosen;
  the checks drive SPICE, Spectre, Verilog, VHDL and tEDAx.
- A saved symbol with one more pin: the instance line has as many nets as the definition has
  pins.
- The sheet is not touched by the read. An unsaved edit stays on the sheet and the sheet stays
  marked changed; what was selected stays selected; the view does not move; no undo step is
  made (`u` after the netlist takes back the edit made before it); the sheet's file and the
  files beside it are as they were. A move or a copy under way is given up first, as before
  (issue 2028).
- A symbol that is being edited in another tab and is NOT saved there: the netlist takes the
  file, as the definition always did; the other tab keeps its edit and its mark.
- Where no symbol's content changed (a file only saved again, the same bytes) the netlist is
  the file it was, byte for byte, with either kind of undo: seven examples of the tree, five
  formats, every symbol file touched and then random thirds five times (the receipt, repair
  pass 1).
- A netlist with no changed file costs one look at each symbol's file and nothing else: 0.29
  ms for 164 symbols. On the bench `tb_bandgap` (5 symbols) and on `gates_sky130` (164
  symbols, 826 devices) the time of a netlist is the same before and after within what the
  shared machine lets one measure; the figures are in the receipt. A symbol that is missing
  costs one question to the libraries at each netlist, for as long as it is missing.

## Limits

- **Nothing is said when a symbol is read again.** See Open 1. (With a display the sheet is
  drawn once at every netlist, before this change and after it; whether that drawing shows
  the saved symbol's lines at once was not looked at in a picture.)
- **An embedded symbol is not read again.** It is the sheet's own copy; a file of the same
  name does not replace it.
- **A generator's symbol is not read again** before the netlist when its SCRIPT changes; nor
  is a symbol that came from the web. For a generator the lag of this issue's card stays
  (measured by the second reader, the same before and after): the first netlist after the
  script changed has the old line, the second the new one, and with netlists of one level
  only the changed script is never taken. A symbol from the web: by the drivers' code, not
  driven.
- **A symbol whose file is gone meanwhile, is a folder now, or is there and cannot be opened
  (no permission) keeps its copy** for the sheet's lines: nothing is dropped before the saved
  symbol is in hand. At netlists of one level, and with the undo kept in memory, the copy's
  line stays, netlist after netlist. With whole netlists and the undo on disk the copy's
  line is in the FIRST netlist and not in the second: the driver's own read of the symbols
  for the walk down replaces the copy by the missing symbol, as before this issue (no
  definition either). A file that could not be opened is noted on the copy as it was found;
  where the copy stays (one level, undo in memory) the door does not try it again until it
  changed (its permission counts), and where the driver replaced the copy the door tries one
  open at the next netlist.
- **In one state nothing is read again, the answer of this issue's card (the saved symbol in
  the FIRST netlist) is NOT met, and one sentence says so.** The state: a symbol the
  netlister made for a `schematic` attribute is still held in the sheet's list, and a symbol
  of the sheet was saved elsewhere. Such a copy is left by any netlist that kept its
  symbols: one made with `keep_symbols` set, AND the product's own `xschem netlist
  -keep_symbols` that the operating-point annotation makes for itself (`op_annot::_oracle_run`),
  so on a bench with a `schematic=` block the state is there after that call with no option
  ticked. It is seen with either undo (the copy the undo in memory makes of the list keeps
  the made symbol's mark). What a netlist is there:
  - undo on disk, a whole netlist: the sheet's own lines as the sheet read them, the
    definitions below from the saved files (the driver reads them for the walk down): the
    file of before this issue, which with a pin change has the instance lines against
    definitions in the other order. That netlist drops the held copy, so the SECOND whole
    netlist is the one a fresh xschem gives. The sentence there: `Symbol <file> was saved
    elsewhere and is NOT read again for this netlist: a copy of a symbol made for a
    schematic= attribute is still held from a netlist that kept its symbols. A whole netlist
    drops that copy, but that netlist itself can mix the sheet's lines with the saved
    definitions: make the whole netlist a second time and use the second.`
  - undo in memory, a whole netlist: the old netlist, whole (lines and definitions as the
    sheet read them), at EVERY netlist, because the undo gives the copies back; until the
    sheet is read again. The sentence there ends `..., and with the undo buffer in memory it
    stays until the sheet is read again (File > Reload).`
  - a netlist of one level, either undo: the sheet's lines as the sheet read them, and the
    sentence each time, until a whole netlist with the undo on disk or a reload.
  `<file>` is a symbol whose file IS another one (the first of the list), not the base of
  the held copy when that one did not change: where the base is a sheet placed as a symbol
  the state is met when ANY symbol was saved, because that sheet would be read with it. The
  sentence goes into the Command window's pane when the pane exists, and also to stderr
  when the pane cannot be seen (the window was closed); to stderr when there is no pane, and
  without a display. Why nothing is read: the held copy could only be renewed by dropping
  the whole list (what `xschem reload_symbols` does), and that loses a symbol the sheet
  holds EMBEDDED: measured, a file of the embedded symbol's name took its place, in the
  netlist and in what the sheet would have saved (rows K1, K2; the roads: rows Z1 to Z6).
  Making the FIRST whole netlist right in this state is an open card of the batch (V-open-2).
- **A cell placed ONLY as its sheet, whose `.sym` is saved elsewhere with another pin order**
  (older, not cured): the `.sym` is not in the sheet's list, so no file of the list is
  another one and nothing is read again. With the undo on disk the first whole netlist has
  the instance line in the old order against the definition in the new one, as before this
  issue, and the second is right. With the undo in memory every whole netlist stays the old
  one, whole (old line, old definition); at netlists of one level the old line stays with
  either undo. A defect card of the batch (V-d3) asks for it to be built.
- **A plain `.sym` file that PLACES symbols** (older, not cured): the loader asks the list for
  the type of every symbol a symbol FILE places, whatever its name, as it does for a sheet
  placed as a symbol; but only names that end in `.sch` are read again in the second step.
  So when a placed symbol's TYPE is saved elsewhere as another one (a pin symbol that
  becomes a label), the symbol that places it keeps its old pins: undo on disk, the first
  whole netlist has the old line and the second is right; one level, and the undo in
  memory: the old line at every netlist. The same before and after this issue.
- A sheet placed as a symbol INSIDE another sheet placed as a symbol: the inner one's type is
  asked of the list while the list may still hold its old copy (the sheets are read in the
  list's order, once). It matters only when that inner sheet's own `type` attribute changed;
  not driven.
- **With `keep_symbols` set nothing is read again**, as the drivers keep the copies too then
  (the option's meaning); the first netlist after it is switched off reads the saved symbol.
- **Where the system gives no fine file time and no file number** (a Windows build), a file
  written in place within the second in which the sheet read it, with the same size, is not
  seen as another file. Here (Linux) such a save is seen: the suite's rows do exactly that.
- **A file of the same name put earlier on the search path is not seen**: the file that was
  read is the one looked at. A sheet placed as a symbol is looked at by its own file; the
  files of the symbols inside it are followed only as far as the paragraph above says (it is
  read again when a symbol of the sheet's list was). A missing symbol's file is looked for
  under the name the sheet has for it, without the `.sym` a sheet of file version 1.0 leaves
  out.
- **A netlist asked on the command line** (`xschem -n ...`) is made right after the sheet is
  read; that door was left as it was.
- Verilog and VHDL with the undo on disk dropped the copies and read the files before the
  sheet's lines already (`global_verilog_netlist()`, `global_vhdl_netlist()`), so the lag was
  not theirs: for Verilog a check holds it before and after (a new pin is on the instance at
  the first netlist). With the undo kept in memory they had the lag, by reading their
  drivers, and the door's read is before them too.
- The file's note is taken from the open file itself (`fstat()`), so a file put under the name
  between the open and the note is not noted for the one that was read; on a build that is
  not Unix the note is taken by name.

## Open

1. **Should a symbol that is read again be named?** Today: nothing is said, as nothing was
   said after the old read at the netlist's end. The other way: one line in the Command
   window (`Read again before the netlist: t/blk_close (its file was saved elsewhere)`). The
   builder's recommendation: leave it silent; the netlist is right either way, and the line
   would be said at every such netlist of ASE-L too.

## Checks

`tests/headless/test_netlist_reads_changed_symbols_2151.tcl`, registered on both arms. Its
rows read the netlist's file: the card's steps (A), a netlist of one level by command and by
key and ASE-L's flags (B), Spectre (C), the undo kept in memory and `u` after it (D), what the
read leaves alone (E), one level down (L), a new pin in SPICE and in Verilog (P, V), a move
under way and a wire being drawn (H), the state in which nothing is read, with an embedded
symbol on the sheet (K) and on each of its roads (Z: the undo taken to memory, the cure each
sentence names, a pin change, a base that is a sheet, the Command window closed), a symbol
whose file was not there (M), which symbols are read and
that the list keeps its order (S), a cell placed under two symbols, with the tree's example
and with a SPICE primitive, the undo in memory and on disk (T), a cell placed as its sheet
and as its symbol whose pins change their order, against a fresh read (Y), a file that
cannot be read and a folder (U), VHDL and tEDAx against a fresh read (W) and, with a
display, a save and an unsaved edit in another tab (F).
