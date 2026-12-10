# 2093 — A generator symbol's name in a netlist carried the tail of the sheet's path

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-08 fix=taken open=1`

Item X of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`generator-symbols-name-in-a-netlist-carries-the-tail-of-an-earlier-string`, option `find`;
found by the second reader of the ninth round beside issue 2012). The receipt is
`doc/claude/left_1915_batch/receipts/R10-X-fix.md`; the probes and logs are in
`/home/analog/gbs15/R10/X/`. This file describes the last state.

## What a user did and saw

A sheet places a generator symbol (a symbol made by a script) whose argument is an attribute
of the instance: `sky130_tests/tier.tcl(@lab\)` with `lab=VDD`, `mosgen.tcl(@model\)` with
`model=pfet_01v8`. In a netlist the symbol's name was followed by a piece of another text:

- `*  p1 -  tier_tcl(VDD)chem_libs/sky130_tests/test_generators/schematic/test_generators  IS MISSING !!!!`
  in `top.spice` of the sky130 benches, and `...(VDD)hem_libs/...` in a copy of the tree
  whose path is one letter shorter;
- `M1 : mosgen_tcl(pfet_01v8)chem_library/generators/test_mosgen` in a VHDL netlist, where
  `mosgen_tcl_pfet_01v8` is meant.

So two copies of one tree gave two netlists, and the name was not the one the netlist uses
for the symbol elsewhere.

## The cause

The piece is the tail of the path of the sheet being netlisted. The netlist printers work a
symbol's name out with `sanitize(translate(inst, get_sym_name(inst, 0, 0, 0)))`.
`get_sym_name` answers from the ONE static buffer of `get_trailing_path` (`get_cell`), and
`translate` read that text in place. When `translate` meets a token (`@lab`), its general
branch works the attribute out and, on the way, calls `get_cell` for the sheet's own name
(`schname_attr`): the buffer now holds the sheet's path, and `translate` reads on in it
from where it stood. The name's own end is gone; what follows is the path from that place
on, so the length of the tree's path decides how much of it shows. `sanitize` then no longer
takes the text for a generator's name, so the parentheses stay as well.

Only a name with a token in it is hit, and only when the sheet's path is longer than the
place where the name ended in the buffer: a sheet outside the library path, or a block's
sheet (named by its whole path while the netlister walks through it).

## What it does now

`translate` reads its text from a copy of its own, so nothing a token's branch calls can
change what is still to be read. The name of such a symbol in a netlist is the generator's
name worked out, and nothing else:

- `*  p1 -  nosuch_tcl_VDD  IS MISSING !!!!` for a generator that is not there (the
  placeholder's line), `R1 net1 net2 gen_tcl_VDD` for one that is;
- the same sheet in two folders whose paths have different lengths gives the same netlist,
  but for the lines that name the folder (`** sch_path:`).

SPICE, Spectre and VHDL name the symbol through this reading and are right now. In the tree's
own benches: `*  p1 -  tier_tcl_VDD  IS MISSING !!!!` in `top.spice` of the sky130 benches and
`p1 : tier_tcl_VDD` in the VHDL netlists of the same sheets; the tree reached by two paths of
different lengths gives the same netlists but for one line that holds the name of the
session's home folder. (The VHDL netlist of `test_mosgen` came out wrong or right with what
the buffer held at that moment: wrong in the builder's run of the code before, right in the
second reader's.) The receipt has the figures.

## Limits

- **Netlists of benches with such a symbol change once**: the name loses the piece of path and
  takes the form the netlist uses for a generator (`tier_tcl_VDD`). In the SPICE netlists of
  the tree's benches the lines that change are comments (`... IS MISSING !!!!`). In the VHDL
  netlists of three sheets of the tree a real line changes
  (`p1 : tier_tcl(VDD)chem_libs/...` becomes `p1 : tier_tcl_VDD`): `top` of `sky130_tests`,
  `top` of `sky130_tests_ase`, and `test_generators` of `sky130_tests`.
- **Verilog** names the symbol of such an instance without working the token out at all
  (`mosgen_tcl_@model\`, `print_verilog_element`): another defect, older, not this card's;
  the receipt has it as a finding. Cured since: issue 2150.
- **Other readers of that buffer** were looked for by the second reader (every call of
  `get_cell`, `get_cell_w_ext`, `get_sym_name` and `get_trailing_path`): none reads the
  pointer after a call that fills the buffer again. One place holds it over a call:
  `spice_block_netlist` and `spectre_block_netlist` keep the block's name from `get_cell`
  across `sanitized_abs_sym_path` before they print the `.subckt` line. It is right today,
  because the Tcl proc behind that call asks xschem nothing; it would break the day it does.

## Open (the user's to decide)

1. **`translate` copies every text it is given** (one small allocation per call; the netlist
   of the bandgap bench was timed before and after, the receipt has the figures). The other
   way: copy at each of the printers' call sites only.
