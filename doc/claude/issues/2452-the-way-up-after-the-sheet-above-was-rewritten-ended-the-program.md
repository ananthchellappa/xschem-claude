# 2452 — The way up, with a net highlighted, after the sheet above was written meanwhile ended the program

**STAMP:** `v1 claim=fixed tree=2459ab010 stamped=2026-12-31 fix=taken open=0`

Found by AddressSanitizer beside issue 2448: an over-read in `hilight_parent_pins()`
(src/hilight.c) at `go_back`.

## What a designer did and saw

A net is highlighted and the designer goes down into a block. Meanwhile the sheet above is
written: saved from another tab or another xschem, or changed by a version-control tool. The
designer goes up.

- With devices taken out of the sheet above, xschem ended with signal 11, and what was unsaved in
  any window went with it (beyond the backups).
- With devices added before the block, the colour went to the net of another device.

With nothing highlighted, or the file as it was, the way up was right.

## Why

The way down notes the block's place in the list of devices (`previous_instance`). The way up
reads the sheet above from its file again and used that place as it stood: past the end of a
shorter list, or on another device.

## How

`parent_instance()` finds the block by the name the path has for it; the noted place is only
where it looks first. For a block of several (`X[2:0]`) the name is that of the copy that was
entered. A block that is no longer there lights nothing on the sheet above.

The neighbours were read: `hilight_child_pins()` uses the place in the sheet it was noted in,
before another is loaded, and the code for linked windows (`nh_hop()`,
`net_hilight_sync_one_parent()`, `net_hilight_sync_one_child()`) finds the block by its name and
checks the place. No other use of `previous_instance` reads the list.

## Limits

- A block renamed in the sheet above meanwhile is a block that is gone.
- The net is found by the pins of the block as the sheet above has it now.

## Tests

`tests/headless/test_way_up_after_the_sheet_above_was_rewritten_2452.tcl` (registered, no
display). Seen red on the code before the change: every row but U1, four of them by signal 11.
