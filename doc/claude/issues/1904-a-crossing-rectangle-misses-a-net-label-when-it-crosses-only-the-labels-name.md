# 1904 — A crossing rectangle misses a net label when it crosses only the label's name

**STAMP:** `v1 claim=fixed tree=58168ed2e stamped=2026-12-03 fix=taken open=0`
Reported by the user on 2026-12-03, trying the pick rectangle of issue 1902 in Direct Plot:
"leftward drag is not selecting a wire label when I cross just the text of the wire label.
So that issue belongs in another place."

## What was wrong

It did belong in another place: the editor's own selection rectangle, whose rule the pick
rectangle shares. The editor keeps two boxes for an instance:

- the box WITH its texts, which a click is tested against
  (`find_closest_element()`): a click on a net label's name takes the label;
- the box WITHOUT its texts (`inst[].xx1` and its three neighbours, in the code since
  2007), which a selection rectangle is tested against, enclosing or crossing, so that the
  name and the value written beside a device are not the device.

For a net label and for a schematic pin the box without texts is the small square or
arrow at the end of the name. The name is nearly all the eye sees of them, and a
rectangle dragged across it crossed nothing. Measured before the fix: the editor's own
leftward drag across a label's name selected 0 objects, and `xschem nets_in -touch` over
the same box answered nothing, while a click at the same place hit the label.

## What is built

A CROSSING rectangle takes a net label and a schematic pin where it touches the text as
well (`inst_touched_by_rect()` in `src/select.c`), in the two places that share the rule:

- the editor's leftward selection drag (`select_touch()`), and the unselect by area that
  uses the same proc;
- the pick rectangle of Direct Plot and Select On Design (`xschem nets_in -touch`).

Not changed:

- a device is crossed by its body only: a rectangle across the `R1` or the `1k` beside a
  resistor does not take the resistor;
- the rule for a rectangle that must HOLD an object (dragged to the right, or with
  `select_touch` off) is as it was: the box without texts must be inside.

## Tests

`tests/headless/test_select_label_text_1904.tcl` (registered, display arm), with real
pointer events: the label and the pin by their names, the resistor by its body and not by
its value, the holding rule unchanged, `select_touch` off, the engine's answer, and the
user's gesture in Direct Plot. On the build before the fix rows `S1`, `S2`, `N1` and `N3`
are red and the other eight green.

## Open

Nothing.

**Looked at by the user on 2026-12-03**, in the public tree's own xschem: "label-name
crossing works now". The look debt `crossing_label_text_1904` is cleared.
