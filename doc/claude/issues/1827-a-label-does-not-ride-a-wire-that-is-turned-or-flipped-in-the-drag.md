# 1827 — a label does not ride a wire that is turned or flipped in the drag

**STAMP:** `v1 claim=fixed tree=02c533c7f stamped=2026-11-30 fix=taken open=0`
Found while fixing 1825 (2026-11-30). Reproduced; the same in the build before it.

`label_ride_apply_ride()` passes expressions to the `ROTATION` macro, whose arguments were not in parentheses, so
the direction of the label's wire was wrong under a rotation or a flip.

Repro: `res` R1 at (-10,-40); `lab_pin` gnd at (40,-80); wires `40 -80 40 -70`, `40 -70 40 140`, `-10 -70 40 -70`;
select the two vertical wires; `xschem move_objects -20 0 2 1 -anchor -60 -60 stretch kissing`. The label stayed at
(40,-80), off the rail.

Fixed in the macro (src/xschem.h). The other caller that passes an expression is the fallback in
`fluid_ml_hazards()`, whose turn back was by 270 degrees whatever the turn. Fence: band T of
`tests/headless/test_label_ride_net_1831.tcl`.
