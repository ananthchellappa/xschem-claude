# 2424 — the netlist filter takes the whole multiplier off a subcircuit's line: `m=0.5` left `.5` there

**STAMP:** `v1 claim=fixed tree=06136bd80 stamped=2026-12-30 fix=taken open=6`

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

The rule matched digits alone, so of `m=0.5` it took `m=0`. A value that begins with a digit now
goes whole, up to the next space or comma: `0.5`, `0.5u`, `1e-3`. Whole numbers (`m=0`, `m=05`,
`m=1`, `m=12`) went whole before and still do. `src/spectre.awk` holds the same rule and has the
same cure; it meets such a line only where one is written by hand, for the Spectre netlister
writes a block's parameters on a line of their own (`parameters m=0.5 w=2`), which no rule
touches. The other filters (`verilog.awk`, `vhdl.awk`, `tedax.awk`, `flatten.awk`, `break.awk`)
hold no such rule.

## A Verilog-A module with an `m` of its own

A diode's grading coefficient is often named `m`. Taken off the line, the symbol's `m=0.5`
reached nothing and the module worked with its own value. `veriloga_block_netlist`
(`src/library_defs.tcl`) now declares it in braces, which the rule leaves (`.subckt vmh in out
gain=2 m={0.5}`), and hands it to the module on the model line (`m={m}`). Simulated on stock
ngspice and on the newest build: the module works with 0.5 where the placement sets no `m`, 0.5
for `m=0.5`, 3 for `m=3`, and with its own value where the symbol sets no `m`.
A value with blanks in it is read whole where it stands in braces or apostrophes (`m={0.25 * 2}`),
for a module without an `m` of its own too, where a cut left `* 2}` on the line before.

ngspice also takes the name for the multiplier, so an `m=2` on a block AROUND the cell changes
the cell's value (measured on both; limit 6, row `S16` of the suite of issue 2405). One
`Warning:` line of the netlist says so with the cure: rename the parameter in the view and on
the symbol.

## The rows

`tests/headless/test_netlist_filter_multiplier_2424.tcl`, on both arms: F and G one line through
each filter, N a sheet with such a block in both
formats, S the current by the stock simulator. Rows `N25`, `N28`, `N33`, `N34` and `S14` to `S17` of
`test_veriloga_view_netlist_2405.tcl` hold the module with an `m` of its own.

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
5. A plain block that reads `m` in its body (`R = 1k/m`) and whose symbol sets a value that begins
   with a digit counts it twice: once in the body, once as the simulator's multiplier. As before
   for `m=2`; `m=0.5` ended the deck before. The cure is `m={0.5}` in the symbol, which stays on the
   line. `m=.5` stays on it too, as before. The other side: with an `m` on that line a block
   that does not read it loses its instance's multiplier.
6. A placement's `m` inside a block that is itself placed with an `m` in the netlist depends on
   ngspice's mode, on both builds: with `ngbehavior` set to `hs` or `hsa` the two are multiplied,
   in every other mode, the default too, the outer one replaces the inner one (1k placed with
   `m=2` inside a block placed with `m=3`, at 1 V: 6 mA and 3 mA). A plain block and a cell with a
   Verilog-A view read the same. Where the outer block declares an `m` on its own `.subckt`
   line, the outer multiplier is dropped in both (2 mA). xschem says nothing of it.
