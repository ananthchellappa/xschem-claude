# 2429 - No hook of wire at the old place of a turned device's pin

**STAMP:** `v1 claim=fixed tree=58ce35c25 stamped=2026-12-30 fix=taken open=0`

## What a designer saw

A resistor turned by 180 degrees (`Alt-R` twice) in the middle of a drag with its wires, and let go
to the side and below, could leave two pieces of wire from its pin round to the place where the pin
had stood, one end free there. The nets were right.

The suite of issue 0104 had a row for it, `rot180-ip (-30,70)`, red each time, and stood in no list of
the regression. The row was right; the program was wrong.

## Cause

Where only the rigid relay keeps the nets, the relay's slanted wire is laid square
(`fluid_manh_route()`), here as three legs round the pin's old place. The prune of the stale feed
at the end of `fluid_manhattanize_relay_diagonals()` (`src/move.c`) took the old feed out, a stub
between the old place and the backbone, and stopped: what had hung on it now ended free at a
place that was no junction at the START, which is what that prune asks for.

## Cure

The prune goes on from the far end of the stub it took out last, as long as the nets stay the same.
A free end that the designer had drawn stays.

Measured on that sheet by 216 drags (three turns, with and without a flip, 36 distances each): 8
left a new free end before, 2 do now.

Suite: `tests/headless/test_rotate_stretch_short_0104.tcl`, now in the regression (display arm), with
three more cases of this kind; 4 of its rows are red on the code of before.

## Limits

- The two that are left: a quarter turn, let go 60 to the left and 40 down, with and without a
  flip. There the free end stands at the old place of the pin too, by another way of laying the
  wires (not the relay's prune). Not looked into.
