# 2425 — The first netlist of a sheet of an old file version leaves a cell with a Verilog-A view empty

**STAMP:** `v1 claim=fixed tree=58ce35c25 stamped=2026-12-30 fix=taken open=0`

## What a designer did and saw

A sheet file written by hand or by a script had no `v {xschem version=...}` line at its top.
A cell with a Verilog-A view and no schematic was placed on it from the Library Manager, and
the button `Netlist` pressed. A box said `Unable to open file: .../<cell>.sch`, the netlist held

```text
.subckt vamp in out  gain=2 offset=0
.ends
```

and the button turned green. A second `Netlist` wrote the right netlist. Without a window
(`xschem netlist`) it was the same with no word at all: the answer was 0.

## Why

It came with issue 2405. The netlister marks each symbol a placement netlists from, by the
symbol's name (`veriloga_use_mark()`, `src/spice_netlist.c`), and asks the marks when the
symbols' blocks come up (`veriloga_use_known()`): a view is worked out only for a block that
something uses. Between the two the top sheet goes to the undo file and comes back. A sheet of
file version 1.0, and a sheet with no version line is taken for one, gets `.sym` on every
symbol's name there (`save_inst()`, `src/save.c`). The mark said `vv/vamp`, the question was
`vv/vamp.sym`: a block nothing uses, written with nothing inside as before issue 2405. The undo
file carries today's version, so the sheet in the window was one of today after the first
netlist, and the second was right.

## What it does now

The marks are kept under the symbol's name without `.sym` (`veriloga_use_name()`), so both
spellings are one symbol. The first netlist is the second one, byte for byte. Cured with it,
the same cause:

* a sheet whose version line names no `file_version`, or 1.0;
* a sheet with no version line whose FIRST record is the cell without `.sym`: such a sheet
  failed with nothing placed by hand, also in a script;
* a flat netlist of such a sheet: the first one wrote the empty block and answered 0, where the
  second refused the cell with its `Error:` line; both refuse now;
* a sheet of TODAY's version that names a schematic of its own on its placement of `lib/cell`
  (or switches it off), with a block behind it that uses the same cell as `lib/cell.sym`, or the
  other way round: the block stayed empty in EVERY netlist of the session.

A sheet with a version line of today that holds one spelling netlists byte for byte as before.
A block that no placement uses is still written with nothing inside, and nothing is compiled
for it.

## Rows

`tests/headless/test_veriloga_versionless_sheet_2425.tcl` (both arms): `A` every head of a sheet
file with every way a cell is written or placed, undo on disk and in memory; `B` a level down
and both spellings in one hierarchy; `C` a flat netlist and a netlist of one level; `D` a block
no placement uses; `E` the button (display arm): no box, green, the device in the file.

## Limits

* Two cells of one name in two libraries are one subcircuit in a SPICE netlist, as before.
* A cell with neither a schematic nor a Verilog-A view still gives an empty subcircuit, a
  `Warning:` line (issue 2406), the box, and a green button. Whether that line should turn the
  answer to 1, and the button red, is question 1 of issue 2406 and is not answered here.
