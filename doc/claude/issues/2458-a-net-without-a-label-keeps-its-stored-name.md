# 2458 - A net without a label keeps its stored name

**STAMP:** `v1 claim=fixed tree=7e278337f stamped=2027-01-01 fix=taken open=1`

## What a designer saw

A wire was deleted, added or merged, and nets elsewhere on the sheet changed their `net<N>` names. Plots,
saves and measurements that named such a net then meant another one. The next save wrote the new names.

Also: a label typed as `#net2` and a net the program itself named `#net2` were one net in the netlist.

## Why

`name_unlabeled_nets()` (`src/netlist.c`) numbered the nets from 1 in the order of the wires, each time the
connectivity was made, and looked only for a label `net<N>` in its way, not for `#net<N>`.

## The rules now

- A net keeps the number its wires carry in their `lab`. Numbers are given out from the lowest up, so the
  order of the wires has no say.
- A new net gets a free number. Of two joined nets the lower number stays. Of two nets with one number, the
  one with the earlier wire keeps it.
- Not kept: a number whose `net<N>` or `#net<N>` is a label, a number not written as the program writes it
  (`#net07`), one of more than five digits.
- Wires without length are numbered last, as a load drops them afterwards (issue 2331).

## What changes once

A sheet whose file has other numbers than the program used to give now netlists with the file's. The circuit
is the same. A saved setup that names such a net may need the new number.

## How it was checked

- `tests/headless/test_net_names_kept_2458.tcl`, rows NK1 to NK10.
- Every `.sch` of the tree was netlisted to SPICE with the program before and after: each deck is the same,
  or the same with its unnamed nets renamed one for one. None differs in another way.
- Random sheets of wires, pins and labels: the wires fall into the same nets before and after, but for sheets
  with a label typed as `#net<N>`, where the program before joined two nets. A second naming moves nothing.

## Open

1. Two pins that touch without a wire have nowhere to store a name: that net's number can still change.
