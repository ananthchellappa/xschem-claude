# 2419 — The resistance the sky130 poly resistors print is the one the simulator gives

**STAMP:** `v1 claim=fixed tree=06136bd80 stamped=2026-12-30 fix=taken open=1`

## What a designer did and saw

Each `res_high_po*` and `res_xhigh_po*` symbol of `sky130_fd_pr` prints `R=` beside itself. The
figure came from constants fitted to the PDK's original model library. Every simulation of the
`sky130A` workarea uses the combined library (`sky130A/models/libs.tech/combined`), which gives
other values, so a designer who sized a resistor by the printed figure simulated another one:

| cell | L=0.5 | L=2 | L=10 | L=50 |
|---|---|---|---|---|
| `res_high_po_0p35` | -21.9 % | -5.4 % | +6.5 % | +9.9 % |
| `res_high_po_0p69` | -16.3 % | -6.3 % | +1.4 % | +3.8 % |
| `res_high_po_1p41` | -5.7 % | -3.1 % | -0.9 % | -0.3 % |
| `res_high_po_2p85` | -6.2 % | -3.4 % | -1.2 % | -0.5 % |
| `res_high_po_5p73` | -2.7 % | -1.7 % | -0.8 % | -0.5 % |
| `res_xhigh_po_0p35` | -17.4 % | -21.0 % | -21.9 % | -22.1 % |
| `res_xhigh_po_0p69` | -7.6 % | -7.6 % | -7.7 % | -7.7 % |
| `res_xhigh_po_1p41` | -9.5 % | -5.1 % | -3.8 % | -3.6 % |
| `res_xhigh_po_2p85` | -13.0 % | -4.6 % | -2.1 % | -1.6 % |
| `res_xhigh_po_5p73` | -16.0 % | -4.9 % | -1.4 % | -0.7 % |

(printed value against simulated value, L in um). The two custom-size cells were off in the same
way: `res_high_po` from -8.5 % to +5.0 %, `res_xhigh_po` as its fixed-width cells.

## What it does now

The user ruled that the figure follows the combined library. All twelve symbols print a value
within 0.1 % of the simulation (the text has four figures). The fixed-width cells print
`a + b * L`; the two custom-size ones the model's own form in W and L, whose constants came from
simulations at 14 widths from 0.35 um to 10 um and 13 lengths from 0.5 um to 100 um. The property
form's R row reads the same text, so it follows. No netlist line changed.

**What the figure stands for**

* the combined library, corner `tt` (nominal resistors), 27 C, no mismatch;
* 1 uA through one segment, the body at the resistor's lower end: the resistance at a small
  voltage. The high family has no voltage dependence in this library. The xhigh family falls
  with the voltage across ONE segment: at 1 V by up to 10.9 % at L=0.5, 3.9 % at L=1, 1.5 % at
  L=2, 0.4 % at L=5, 0.1 % at L=10;
* one segment, times `ns`, over `mult`: `mult` copies give one `mult`-th exactly.

It is not the resistance elsewhere: the low and high resistor corners (`ll`, `lh`; `hl`, `hh`)
move it by 13 % to 15 %, `ss` and `ff` the high family by up to 3.5 %; at 125 C the high family is
up to 6.1 % higher and the xhigh family 20 % to 22 % lower.

**A custom-size resistor whose W or L is a parameter's name** prints `R=?`. It printed its formula
with the name in it; the formula in W is a long one now and would lie across the sheet. The
fixed-width cells print their short formula in that case, as before.

**A size whose formula gives no positive resistance** (W=0, most negative sizes) prints `R=?` on all twelve, never
a negative figure.

**A size typed as a quotient or a sum** (`L=5/2`, `L=5+5`, `W=0.2+0.3`) prints what its plain
number prints, which is what the simulator takes from the netlist (but for the six cells of Limits). Before, `L=5+5` and `W=1+1`
went into the formula without brackets and gave a wrong figure. The ten other resistor symbols of
the library (`res_generic_*`, `res_iso_pw`) had the same fault and the same cure; their constants
are as they were.

## Two simulators

The figures are those of the user's build (ngspice 55). The stock ngspice 45 gives the same for
the high family and 0.36 % to 0.50 % more for the xhigh family at 27 C. The cause: that body is a
resistor given as an expression, and its model holds a temperature coefficient with the nominal
temperature at 25 C; the stock program leaves the coefficient out for such a resistor. At 25 C the
two agree. **Away from there they do not: at 125 C the stock program's xhigh resistor is 21 % to
28 % higher than the other's, at -40 C 11 % to 15 % lower.** That is the simulator's, not the
symbol's.

## Limits

* `R=` follows the sheet's W, L, `ns` and `mult` only: not the corner, not the temperature.
* `R=?` stands on a custom-size resistor for every W or L that is not made of plain numbers, a
  parameter's name or `10u`, `1k`, a quoted `'5+5'`, an empty field. The simulator takes `10u` in
  its own way (as 1e-5 um), so no figure is the safer answer there.
* A whole-number quotient that is not the first thing typed is divided as Tcl divides whole
  numbers: `(5/2)` in its own brackets and `2+5/2` count 2 for the 5/2. Write 2.5 or `5.0/2`.
* A number with a leading zero is octal to Tcl: `L=010` prints the figure of 8 (`L=08` prints no
  figure), and the simulator takes 10.
* `res_generic_m1` to `res_generic_m5` and `res_generic_l1` netlist as plain resistor lines, and there
  ngspice stops on a bare `L=5/2`, `L=5+5` or `W=1+1`, as before this issue. Write it in braces:
  `L={5/2}`.
* The constants of the ten other resistor symbols (generic, p-well) are as they were and were not
  fitted to the combined library; some are off it by more than ten percent.
* A copy of these symbols in another workarea keeps its old text until it is copied again.

## Open

1. `R=?` for a custom-size resistor with a parameter as its size: a choice made here. The other
   way is the long formula on the sheet.

## The rows

`tests/headless/test_sky130_poly_res_text_2419.tcl` (both arms): the printed value of each symbol
against recorded simulations (no simulator needed), and against a simulation made in the run of
the very lines the netlist writes, `ns=3 mult=2` and sizes typed as quotients and sums included, with every `ngspice` found: 0.1 %, and
0.6 % for the xhigh family where the simulator leaves that coefficient out (the suite finds out by
a second run at 25 C). Every resistor symbol of the library prints the same for `5/2` and 2.5,
`5+5` and 10. `test_sky130_res_series` holds the texts at `ns` and `mult`.
