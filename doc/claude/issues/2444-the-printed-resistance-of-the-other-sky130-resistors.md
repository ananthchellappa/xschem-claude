# 2444 — The resistance the ten other sky130 resistor symbols print is the one of the model library

**STAMP:** `v1 claim=fixed tree=9d72b3e01 stamped=2026-12-30 fix=taken open=2`

## What a designer did and saw

Issue 2419 set the `R=` text of the twelve precision poly resistors to the library the `sky130A`
workarea simulates with (`sky130A/models/libs.tech/combined`). The ten other resistor symbols of
`sky130_fd_pr` still printed sheet resistance x L / W, with the width as drawn. The library takes
the width as made: a minimum-width metal line is narrower than drawn, and its resistance higher.
A 0.14 um wide `res_generic_m1` line printed 27 % less than its simulation gave.

| cell | worst error printed before | now | one segment, W and L in um |
|---|---|---|---|
| `res_generic_l1` | +9.1 % (W=0.17) | 0.04 % | 12.3 L / (W + 0.017) |
| `res_generic_m1`, `_m2` | -27.3 % (W=0.14) | 0.03 % | 0.124 L / (W - 0.039) |
| `res_generic_m3`, `_m4` | -6.3 % (W=0.3) | 0.04 % | 0.046 L / (W - 0.025) |
| `res_generic_m5` | +2.7 % (W=10) | 0.04 % | 0.0275 L / (W - 0.09) |
| `res_generic_nd` | +4.1 % (W=0.42) | 0.03 % | 120 L / (W + 0.017) |
| `res_generic_pd` | +1.0 % (W=0.42) | 0.02 % | 197 L / (W + 0.004) |
| `res_generic_po` | -17.0 % (W=0.33) | 0.03 % | 48.2 L / (W - 0.056) |
| `res_iso_pw` | -0.9 % (L=26.5) | 0.03 % | 3775.83 (L + 0.52) / W |

(printed against simulated, over the widths up to 10 um and lengths up to 100 um that the
process allows, 265 um for the p-well one; what is left is the rounding to the text's four figures.
A p-well resistor shorter than the process allows was further off: -15.5 % at L=2.65, the size on
the sheet `test_res`.) At wide sizes the error had the other sign: +1.9 % for `m3` at W=10.

## What it does now

The ten symbols print the figures of the last column, times `ns`, over `mult`. The property form's
R row reads the same text. No netlist line changed.

**What the figure stands for:** the combined library, corner `tt`, 27 C, no mismatch, a small
voltage across one segment, the body at its lower end.

* The metal, local interconnect, diffusion and 48 ohm poly resistors do not depend on the voltage
  in this library.
* `res_iso_pw` does. The deep n-well (`B`) above the resistor's lower end by 1.8 V makes it 5.4 %
  higher, by 3.3 V 10 % higher; 1 V across one segment makes it 1.3 % lower.
* At other corners and temperatures it is another resistance: the low and high resistor corners (`ll`,
  `hh`) move the metals by 17 % to 31 %, `l1` by 23 %, `nd` by 10 %, `po` by 13 % to 15 %, `pd` by 16
  %, the p-well one by 27 %. At 125 C the metals are 30 % to 34 % higher, the diffusions 14 % to 15 %,
  `po` 9.5 %, `l1` 5.6 %, the p-well one 42 %.

**`R=?`** stands, as on the custom-size resistors of issue 2419, for a W or L that is a parameter's
name, `10u`, zero or negative. These symbols printed their formula with the name in it before.

A size typed as a quotient or a sum prints what its plain number prints, as before. The same for `mult`
and `ns`, now, on the twelve poly symbols of issue 2419 too: `mult=4/2` printed a quarter of the value.

## Two simulators

Stock ngspice 45.2 and the user's ngspice 55 give the same ten figures.

**For `res_generic_pd` and `res_iso_pw` that is the current of the resistor inside the
subcircuit. The current at the pins is wrong in the simulation itself**, and the longer the
device the more. The two well diodes beside the resistor have a series resistance of
`rs = 900*1e-12` in the library. The simulator makes a conductance of it so far above the
resistor's own that the resistor's share is lost in the rounding.
Measured with ngspice 55, 1 mV from a source, resistance at the pins against inside:

| | matrix solver sparse | matrix solver KLU |
|---|---|---|
| `res_generic_pd` W=0.42 L=10 | +0.04 % | +0.09 % |
| `res_generic_pd` W=0.42 L=50 | -3.7 % | +0.09 % |
| `res_generic_pd` W=2 L=265 | -36 % | -40 % |
| `res_iso_pw` W=2.65 L=26.5 | -30 % | +0.4 % |
| `res_iso_pw` W=2.65 L=50 | -7 % | -14 % |
| `res_iso_pw` W=2.65 L=265 | -98 % | no current at all |

The figures move with what else is on the sheet. Driven by current sources, a sheet of such
resistors may find no operating point. With `rs = 0` in a copy of the two diode models every case above agrees with the printed figure within
0.05 %. A second reader's divider of two equal `res_iso_pw` 2.65 by 26.5 on 1.8 V, the body at 1.8 V,
stood at 0.67 V (sparse) and 0.69 V (KLU) where 0.91 V is right; 0 and 900 for `rs` gave the same right
results. The older library of the PDK has `rs = 900` for the p-diffusion's diode, so the factor 1e-12
looks like a slip of units. The printed figure is the model's; the library is not changed here (Open 1).

## Limits

* `R=` follows the sheet's W, L, `ns` and `mult` only: not the corner, the temperature or the bias.
* `res_generic_m1` to `res_generic_m5` and `res_generic_l1` netlist as plain resistor lines, where
  ngspice takes a quotient or a sum only in braces: `L={5/2}` prints its figure and runs; the bare
  `L=5/2` prints its figure too and stops the run, as before.
* A copy of these symbols in another workarea keeps its old text until it is copied again.
* The other PDK libraries of the tree: the `gf180mcuD` resistor symbols print no resistance; the
  `ihp-sg13g2` ones (`rsil`, `rppd`, `rhigh`) print `R=` with the value typed on the instance.

## Open

1. The well diodes' series resistance in the combined library (above). `rs = 0`, or the older library's 900, in
   `sky130_fd_pr__model__parasitic__diode_pw2dn` and `..._pd2nw` cures the readings measured; it is a
   change to the PDK's model file and was not made. Until then a long p-diffusion or any p-well
   resistor can simulate wrong.
2. `R=?` for a parameter's name, chosen to match issue 2419's custom-size resistors. The other way
   is the short formula with the name in it.

## The rows

`tests/headless/test_sky130_generic_res_text_2444.tcl` (both arms): the printed value against
recorded simulations, and against a simulation made in the run of the lines the netlist writes,
with every `ngspice` found; `R=?` for sizes that are no positive number; the form's R row.
