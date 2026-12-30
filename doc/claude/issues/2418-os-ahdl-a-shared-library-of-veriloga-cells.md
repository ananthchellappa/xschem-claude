# 2418 — `os_ahdl`, a shared library of Verilog-A cells beside `devices`

**STAMP:** `v1 claim=fixed tree=06136bd80 stamped=2026-12-30 fix=taken open=0`

## What was asked

A standard library of Verilog-A cells that every workarea can use, as every workarea uses
`devices`. The user ruled: the copy in this repository is the MASTER; they add cells to it, and
other workareas name this folder instead of holding a copy of their own.

## What a designer gets

* `xschem_libs_newsym/os_ahdl` holds one cell, `adc_8bit`: an ideal 8-bit converter with no clock,
  a symbol and a `veriloga` view, no schematic. The module is as the user wrote it.
* The `sky130A`, `gf180mcuD` and `ihp-sg13g2` workareas, and the registry beside the library,
  each name it in one line of their `library.defs`. It is in the Library Manager's list.
* Place `os_ahdl/adc_8bit` on a bench and netlist for ngspice: the cell is netlisted from its
  view (issue 2405), compiled into the netlist folder. Nothing has to be set up; `openvaf-r`
  has to be on PATH.
* For a trim-code sweep: a voltage source on `VIN` that holds the code in volts, `vref=256`,
  `vlogic_high` the supply, and a DC sweep of that source in steps of 1.

The view's own comment said a bench needs a config view. It names both ways now: directly in
this program, a config view in a program that does not netlist a cell from its Verilog-A view.

## Another workarea

One line in its `library.defs`, with the path to this folder (relative to that file, or whole):

```text
DEFINE os_ahdl <path to this repository>/xschem_libs_newsym/os_ahdl
```

## Limits

* It is not in the flat `xschem_library`, and `make install` does not ship it: like the three
  workareas, it is used from the source tree.
* `xschem_libs_newsym` was made by a converter from the flat library; this folder has no flat
  original. Its `README.md` says that a regeneration has to keep it.
* The cell's own limits stand in the view's comment: in a transient the outputs settle as a
  first-order lag of `trise` and `tdel` has no effect (the author's measurement, not made again).
* `spectre`, Verilog, VHDL and tEDAx netlists do not take a Verilog-A view (issue 2405).

## The rows

`tests/headless/test_os_ahdl_library_2418.tcl` (both arms): `adc_8bit` holds a symbol and
a view and no schematic, and the symbol's pins and parameters are the module's; the suite neither
counts nor reads the other cells of the library, so cells can be added with any views; each workarea lists the library and it is this one
folder; a bench with two converters netlists in each workarea; the compile leaves the library
byte for byte as it was; a DC sweep from -2 V to 260 V in quarter volts gives the nearest code at
every point, with every `ngspice` found. With no compiler or no simulator the rows that need it
are named in a `skip:` line. The three workareas' own list suites (`test_sky130a_libmgr`,
`test_gf180mcud_libmgr`, `test_ihp_sg13g2_libmgr`) expect the library.
