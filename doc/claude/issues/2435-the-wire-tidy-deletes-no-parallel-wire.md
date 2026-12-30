# 2435 - The tidy of the wires deletes no slanted wire that only runs beside a longer one

**STAMP:** `v1 claim=fixed tree=e66764bc5 stamped=2026-12-30 fix=taken open=0`

## What a designer saw

Two slanted wires side by side, parallel, the shorter one beside the longer: the shorter one was gone, with no
word, and what it tied was off its net. It happened at the toolbar's `Join/Trim Wires`, at the end of
any move that takes the wires along, and with Options > `Auto Join/Trim Wires` on (the Cadence-style
settings have it) at every edit of the sheet: a wire drawn, a device deleted or copied. **Also at
the mere opening of the sheet**; a save after that wrote the sheet without the wire. The wire could be
far from what was edited. In the example sheet `test_ac_xyce` the transistor `m3` moved by 20,60 lost
the tie of its bulk.

## Why

The tidy (`trim_wires()`) takes out a wire that lies in a longer one. `check_includes()` said so of a wire
that is parallel to the longer one and in its box. For level and upright wires the box is the line.
The box of a slanted wire has room beside the line. It held for wires that fall to the right; of wires that
rise to the right the box test held only for equal ones.

## What it does now

The shorter wire has to be on the line of the longer one, asked exactly. A wire that really lies in another goes
as before, slanted either way, and so does an equal one. Level and upright wires are as before.

The other places that ask whether two wires are in one line were read: the cut of a wire at another's end
(`check_breaks()`), the join of two pieces, the join at a save (`merge_collinear_wires()`), and the passes of a
move (`fluid_wire_lies_on()`, `label_ride_run_at()` and those that take level and upright wires only). Each
asks the line, or a point of touch, already.

## Limits

A wire that an earlier version deleted is not brought back.

## Tests

`tests/headless/test_trim_keeps_a_parallel_wire_2435.tcl`, both arms.
