# 2445 - Several parts on one wire, dragged and dragged back with the stock settings, leave the sheet as it was

**STAMP:** `v1 claim=fixed tree=9d72b3e01 stamped=2026-12-30 fix=taken open=0`

## What a designer saw

With the stock settings (fluid editing off), a part or two drawn on one long wire were dragged away with
their wires and then dragged back the same way. In a few cases the wires did not come back as they were,
although issue 2428 promises that. Rare, and the same action gave the same result each time.

## Why

At the end of a drag its clean-up can take wires away. The list of what is selected still named them when
the program noted the pick for the way back (`move_pick_note()`), so it read one place past the end of its
tables, and the pick it noted did not match the next one.

## What it does now

The list of the selection is made anew before the pick is noted.

## Tests

Row `B2428-C1` of `tests/headless/test_drag_there_and_back_2428.tcl`, both arms.
