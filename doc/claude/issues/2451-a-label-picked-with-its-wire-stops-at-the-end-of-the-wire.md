# 2451 - A net label picked together with its wire stops at the end of the wire

**STAMP:** `v1 claim=fixed tree=5c4f01a34 stamped=2026-12-31 fix=taken open=0`

## What a designer saw

A wire between two devices and its net label, both selected, moved along the wire's own line by a move that
takes the wires along and adds none (`Ctrl-M`, or `Enable stretch` with the stock settings). Since issue
2440 the wire stays where it is, but the label went the whole way: past the wire's end it hung loose. With
`Fluid editing` off the net lost its name; with it on the move was refused where the label was the net's
only name, and made with no word where another one held it.

## Why

The rule that a label stops at the end of its wire (`label_ride_apply()`) works from a record that is made at
the start of a move that adds short wires. This door makes no such record.

## What it does now

The label stops at the end it would have gone past (`wire_along_labels()`, `src/move.c`), by every door and with
every key set. A distance that keeps the label on its wire is as before.

## Tests

Rows `A7` of `tests/headless/test_label_dragged_along_its_wire_2440.tcl`, both arms.
