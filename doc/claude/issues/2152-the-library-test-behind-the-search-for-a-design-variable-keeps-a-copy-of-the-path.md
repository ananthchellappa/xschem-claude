# 2152 — The library test behind the search for a design variable keeps a copy of the path

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=0`

Item V of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the evening of 2026-12-09
(`library-test-of-the-variable-search-reads-a-path-after-tcl-may-have-let-go-of-it`, option
`copy`; found by reading beside the repair commit `77a75ff9e`, in the tree since issue 1909).
The receipt is `doc/claude/left_1915_batch/receipts/R11-V-fix.md`: it names the probes and the
logs. This file describes the last state.

## What a user did and saw

The card said that nothing had been seen to go wrong. That was so only while `xschem_libs`
(the list of libraries whose blocks the netlist does not write) was empty, as it is by
default. With a pattern in `xschem_libs`, measured in this round on the unrepaired code:

- A bench places two blocks, one of library `t` and one of library `u`; `xschem_libs` holds
  three patterns, the last one library `u`'s folder. The netlist defines the block of `t` and
  leaves the block of `u` out, as it should. `xschem hier_instances`, the list ASE-L's search
  for where a design variable is used walks (Find in design, issue 1909), did not walk the
  sheet of the block of `t` either: it listed the bench alone. So the search missed every use
  of a variable inside a block, whatever the block's library.
- The same with ONE pattern that matches no library at all: the netlist defines both blocks,
  the list held the bench alone.
- With `xschem_libs` empty the list was right.

Nothing was said, and the netlist itself was right in both cases.

## The cause

`hier_instances_expands()` (`src/spice_netlist.c`) asks for every block whether its library is
one the netlist leaves out. It handed the block's path to the test as it came from
`abs_sym_path()`, which answers Tcl's own result string. The test (`check_lib()`,
`src/netlist.c`) evaluates Tcl (the length of `xschem_libs`, then each pattern) before it
reads its argument, and each evaluation replaces Tcl's result. So what the test read was
whatever Tcl had answered last, not the path. The debug text of the unrepaired build shows
it: after the first evaluation the argument reads `3` (the list's length), and at each
pattern the comparison is `regexp {/zz_no_such_a/} {/zz_no_such_a/}`: the pattern against
itself. Every pattern matched, and every block counted as left out. With an empty list no
pattern is compared, so the answer was right. The netlist's drivers keep a copy of the path
before they ask (`global_spice_netlist()` and its siblings), and were never touched by this.

## What it does now

`hier_instances_expands()` keeps a copy of the path before the test and frees it after, as the
netlist's drivers do. With the cells above the list walks the bench and the sheet of the
block of `t`, and not the sheet of the block of `u`: the sheets the netlist writes.

Every other library test of the C code was already given a kept copy; a check now reads all of
them.

## Limits

- The test itself (`check_lib()`) is as it was: it still reads its argument after it has
  evaluated Tcl, and relies on its callers to hand it a name that is kept. The check
  `V2152-R2` fails when a caller hands it the answer of a call.

## Open

Nothing.

## Checks

`tests/headless/test_hier_instances_lib_test_keeps_path_2152.tcl`, registered on both arms.
Rows R1 and R2 read the source with its comments taken out (the copy is taken before the test
and freed after it; no library test is handed the answer of a call). Row B2 drives the list
and the netlist with three patterns in `xschem_libs` and was red on the unrepaired code; row
B1 (an empty list) held.
