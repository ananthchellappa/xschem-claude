# 2331 — A sheet file with a wire of zero length draws its connection dots from the wires that are there

**STAMP:** `v1 claim=fixed tree=ee873322f stamped=2026-12-15 fix=taken open=1`

Found on 15 December 2026 by the second reader of issue 2330 under valgrind (finding F1 of
`/home/analog/gbs15/driver/verify15_C2.md`; its probes are in `/home/analog/gbs15/R15/Cv/r2/`),
not by a designer. The fault is older than that round: the code before it does the same.

## What a designer did and saw

A sheet file can hold a wire line whose two ends are one point, such as
`N 20400 20500 20400 20500 {}`. xschem never writes one (it drops such a wire in the window),
so the line comes from a hand edit or from an importer: sheets of
`xschem_library/viewdraw_import/xschem_lib` hold such lines (four of them when this was
written).

With the stock settings (`autotrim_wires` 0), on a sheet that also places a symbol with a
shown text that names a pin's net (the library's net-name label `lab_show.sym`; a block symbol
that prints the nets at its pins, as `mos_power_ampli.sym` of the examples does; not the plain
resistor, whose net-name texts are hidden), the designer opened the file and:

- **a connection dot stood where no junction is, or a junction had no dot.** Measured on a
  sheet of six wires (a plain corner, two junctions), one net-name label and one resistor, read
  from a file with one such line: with the line first among the wires, or in their middle, the
  far junction was drawn with no dot; with the line last, on the plain corner, a dot stood on
  the corner and another on the free end of the first wire. The netlist was right every time:
  only the picture was wrong (measured in the SVG export, which draws the dots from the same
  counts as the window), until the next edit of a wire;
- nothing else showed. Under valgrind every redraw with the view on the place read and wrote
  two bytes past a block of memory (`wire_iterator_next()` under `update_conn_cues()`); no
  plain run of the reader's or of this repair ended for it.

With `autotrim_wires` 1 (the sky130A workarea's start line sets it) an ordinary load showed
none of this, because the wires are tidied right after, which makes the table anew. A load
that keeps the undo list does not tidy, and there the same wrong dots came with
`autotrim_wires` 1 too: measured with `xschem load -noundoreset`. The quiet way back up of the
walk behind a netlist asked from ASE-L reads a sheet that way (`doc/claude/WIRING.md`, section
1.5); that walk itself was not driven.

## Why

`load_schematic()` (`src/save.c`) reads the file, binds the symbols
(`link_symbols_to_instances()`), and then drops what has collapsed
(`check_collapsing_objects()`, `src/move.c`). Binding measures every symbol; a symbol's shown
text that names a pin's net (`@#0:net_name`, `@#0:resolved_net`) asks for the nets
(`get_pin_attr()`, `prepare_netlist_structs()`), and that builds the table that finds the wires
of a place (`hash_wires()`), with the wire of zero length still among them. The table holds
the wires by their number. The drop (`wire_delete_compact()`) moves every wire behind the dropped one a
number down and makes the list shorter, and its comment says the caller must mark the table as
out of date. `check_collapsing_objects()` did not, and `hash_wires()` builds a table again only
when it is marked. So the dots were counted (`update_conn_cues()`) against a number past the
list's end, which is the wire that is gone or a copy of the last wire, and against wires that
are others now.

The shipped sheets do not show it: no symbol file of their folder holds such a text, so the
table is first built after the drop. One net-name label of the library added to a copy of each
makes valgrind speak there too (the receipt has the runs).

## What it does now

`check_collapsing_objects()` marks the wire table as out of date when it has dropped a wire, so
every one of its callers is covered, the load among them. The same mark stands after the one
other drop that had none (`fluid_retract_orphan_tail()`, when it deletes a stub for
`fluid_prune_novel_orphan_stub()`).

A sheet read from a file with such a line shows the dots of the same sheet without the line,
wherever the line stands among the wires. The wire is still dropped, the sheet is still not
marked as changed, and the netlist and the saved file are what they were. Valgrind names no
invalid read or write on the reader's runs, on the shipped sheets, on the same sheets with a
net-name label added, with the stock settings and with the user's start line on a copy of
their settings.

Rows: `tests/headless/test_zero_length_wire_in_file_2331.tcl`, registered for both arms. The
dots are read from the SVG export, which draws them from the same counts as the window.

## Limits

- The rows hold the picture (the dots), not the two bytes: nothing short of valgrind tells the
  two builds apart on the memory itself. The valgrind logs are in the receipt
  (`doc/claude/left_1915_batch/receipts/R15-Z-fix.md`).
- Only the table of the wires' places is marked. The nets worked out before the drop are kept
  until the next edit or netlist asks for them again, as before; a netlist always works them
  out anew.
- A table of all objects that only the test command `xschem test 1` and `xschem test 4` build
  is marked by no edit of the program, this one included.
- The file is not rewritten: the line stays in it until the sheet is saved.

## Open

1. **The shipped sheets of `xschem_library/viewdraw_import/xschem_lib` still hold their wire
   lines of zero length.** They load cleanly, and a save of each would take the lines out.
   Rewriting shipped example files is the user's to decide; nothing was rewritten.
