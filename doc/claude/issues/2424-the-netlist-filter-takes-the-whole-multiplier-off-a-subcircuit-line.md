# 2424 — the netlist filter takes the whole multiplier off a subcircuit's line: `m=0.5` left `.5` there

**STAMP:** `v1 claim=fixed tree=06136bd80 stamped=2026-12-30 fix=taken open=4`

## What a designer saw

A block whose symbol sets `m=0.5` (or `m=0.5u`, `m=1e-3`) was netlisted with a stray word on its
subcircuit's line: `.subckt blk A B .5 w=2`. ngspice then ended a plain block's deck with an
error (`incomplete or empty netlist`, stock and the newest build).

## Why the rule is there

`src/spice.awk` takes ` m=` and a number off every `.subckt` line, and has since the first
commit of the repository: `m` is the multiplier of an instance, not a parameter of the block.
Measured on both simulators: a block of 1k at 1 V placed with `m=2` draws 2 mA; the same block
with `m=1` or `m=0.5` on its `.subckt` line draws 1 mA, the instance's multiplier dropped
without a word. So the rule has to take every number, not zero alone, and leaving `m=0.5` whole
on the line would be a wrong current in place of an error.

## The cause and the cure

The rule matched digits alone, so of `m=0.5` it took `m=0`. A value that begins as a number now
goes whole, up to the next space or comma: `0.5`, `0.5u`, `1e-3`, `.5`. `src/spectre.awk` holds the
same rule and has the same cure; it meets such a line only where one is written by hand, for the
Spectre netlister writes a block's parameters on a line of their own (`parameters m=0.5 w=2`),
which no rule touches. The other filters (`verilog.awk`, `vhdl.awk`, `tedax.awk`,
`flatten.awk`, `break.awk`) hold no such rule. Whole numbers (`m=0`, `m=05`, `m=1`, `m=12`)
went whole before and still do.

`m=.5` stood whole on the line before; it goes too, being the same number.

## The rows

`tests/headless/test_netlist_filter_multiplier_2424.tcl`, on both arms: F and G one line through
each filter, N a sheet with such a block in both
formats, S the current by the stock simulator.

## What was compared

Every tracked sheet of the tree (1059) in SPICE, Spectre, Verilog, VHDL and tEDAx, by the
program before and with the cures of issues 2423 and 2424: 5295 netlists, byte for byte the same
once the two trees' paths are one text. No sheet there has a line with the fault.

## Limits and what is still open

1. A value that does not begin as a number stays on the line, as before: `m={1}` (the block of
   issue 2405 declares its multiplier that way on purpose), `m='0.5'`, a name.
2. `M=0.5` in upper case stays, as before, also for a whole number. ngspice reads it as `m`, so
   the instance's multiplier is dropped there too; but a block that hands `M` on to its own
   devices has the right current today and would have it multiplied a second time without the default.
3. Another rule of `spice.awk` takes ` m=1` off the END of any line. On a device it is nothing;
   `.param w=2 m=1` loses its `m`, `.param m=1` becomes the bare word `.param`, and `let m = 1`
   in a code block becomes `let`. Older, another cause, not changed here.
4. A value with a space in it (`m="2 * x"`) loses the part ahead of the space, as before.
