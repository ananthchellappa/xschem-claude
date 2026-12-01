# 1822 — a move that lands two tied pins of one device on its other net is refused

**STAMP:** `v1 claim=fixed tree=02c533c7f stamped=2026-11-30 fix=taken open=0`
Found while fixing 1819 (2026-11-30). Reproduced.

Two pins of one device that are wired together, with nothing else on their unnamed net, are not "alone", so
1819's rule did not cover them: landing both on the device's other net was refused as a short.

Repro: `nfet_01v8` at (0,0); `lab_pin` gnd at (20,-100) and (200,100); wires `20 -100 20 -30`, `20 0 60 0`,
`60 0 60 30`, `20 30 60 30`, `0 100 200 100`. Move the nfet by (0,70): it was refused, two merges.

## The rule

A pin was floating when the drag started if every pin, net labels included, on its net, which has an automatic
name, is of its own device. The pair the check judges is of one device, so that is the device of the pair. A
vectored instance is several devices: its pin must be the only one, as before. Nothing else changes: a net
with a name, or with another device's pin on it, is a net, and a contact that only a leg laid by the router
makes is refused as before.

Code: `fluid_pin_was_floating()` in `src/move.c`. Fence: bands T and U of
`tests/headless/test_move_landing_1822_1824.tcl`.
