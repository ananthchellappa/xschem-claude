# 2150 — A Verilog netlist named a generator symbol with its token not worked out

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=0`

Item U of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the evening of 2026-12-09
(`verilog-netlist-names-a-generator-symbol-with-its-token-unworked`, option `work-out`; defect
card X5 of the tenth round, named in the Limits of issue 2093). The receipt is
`doc/claude/left_1915_batch/receipts/R11-U-fix.md`; the probes and logs are in
`/home/analog/gbs15/R11/U/`. This file describes the last state.

## What a user did and saw

A sheet places a generator symbol (a symbol made by a script) whose argument is an attribute of
the instance: `tier.tcl(@lab\)` with `lab=VDD`, `res.tcl(@value\)` with `value=100`. With
Options > `Netlist format / Symbol mode` > `Verilog netlist` and a netlist, the line that names
the instance's module read `tier_tcl_@lab\` or `res_tcl_@value\`, where the SPICE, Spectre and
VHDL netlists of the same sheet write `tier_tcl_VDD` and `res_tcl_100`.

For a generator that makes a block (`symbolgen.tcl(inv,@ROUT\)` with `ROUT=1200` on
`test_symbolgen`) the netlist did not hang together: the instance named
`symbolgen_tcl_inv_@ROUT\`, and the same file defined `module symbolgen_tcl_inv_1200`.

## The cause

`print_verilog_element` took the symbol's name from `get_sym_name` and cleaned it with
`sanitize`, without `translate` between the two, which the other three writers call.

## What it does now

The Verilog writer works the name out as the others do: `tier_tcl_VDD`, `tier_tcl_VSS`,
`res_tcl_100`, `res_tcl_0_1`, `mosgen_tcl_pfet_01v8`, `symbolgen_tcl_inv_1200`. A symbol that
asks for a prefix in Verilog (`verilogprefix`) gets it in front of the worked-out name. A
generator with a typed argument and an ordinary symbol are named as before. The reading is the
one issue 2093 set right (the text is read from a copy), so nothing of another string follows
the name.

## Limits

- **Verilog netlists of sheets with such a symbol change once**, in the lines that name it: a
  designer who compares netlists sees it. In the tree: `test_generators` of `sky130_tests` in
  six lines (`tier_tcl_VDD`, three times `tier_tcl_VSS`, `res_tcl_100`, `res_tcl_0_1`),
  `test_generators`, `test_mosgen` and `test_symbolgen` of `xschem_library/generators`, and the
  sheets that hold them (`top` of `sky130_tests` and of `sky130_tests_ase`, `0_examples_top`
  of the examples and its copy under `tests/test_sweep_diff`, three lines each).
  No other line of a Verilog netlist of the tree changed, and no line of a SPICE, Spectre or
  VHDL netlist (the receipt names the sheets compared).
- **The block's `module` line** was right before and is as it was.

## Open (the user's to decide)

Nothing.
