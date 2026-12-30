# 2436 - A net label that a move carries along never joins two nets

**STAMP:** `v1 claim=fixed tree=e66764bc5 stamped=2026-12-30 fix=taken open=1`

## What a designer saw

Two wires that cross with no end at the crossing are two nets. A label on one of them was carried
along by a move, or dragged along its wire in the connected drag, and came to stand exactly on the
crossing: its pin joined the two nets, with no word. A net with a name of its own could change to the
label's name. Level and upright wires too, with the stock settings.

## Why

A label's place was checked against other nets only on a slanted wire (issue 2434), and not even there
when the place it was carried to was exactly on the wire.

## What it does now

- **The label goes to the nearest free grid point of its wire beside the crossing**; of two as near,
  the one farther from its old place, so a label dragged along goes on.
- With no free grid point, a label that you drag stays where it was; one that is carried goes to an end
  of its wire.
- It holds for a wire laid level, upright or slanted, in every setting.
- With fluid editing on, many of these moves were refused for the two joined nets. They are made now,
  with the nets apart.

## What stays

- A label that stood on a crossing before the move is what ties the two wires: it still does.
- A crossing wire that has the label's own name is the same net: the label may stand there.
- A wire that ends on the label's wire is joined to it by itself: the label may stand there.
- The plain move of a label (no connected drag) puts it where you put it.

## Open

1. A label that you drag onto a crossing yourself, in the connected drag: beside the crossing (built), or
   on it, as a wish to join the two nets?

## Tests

`tests/headless/test_label_never_joins_two_nets_2436.tcl`, both arms.
