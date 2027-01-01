# 2450 - The two well diodes of the combined sky130 library have a series resistance of 900

**STAMP:** `v1 claim=fixed tree=5c4f01a34 stamped=2026-12-31 fix=taken open=0`

## What a designer saw

A divider of two equal p-well resistors (`res_iso_pw`, 2.65 by 26.5) on 1.8 V, the body at 1.8 V, read 0.67 V in
the middle with ngspice's sparse matrix solver and 0.69 V with KLU, where 0.91 V is right. Long
p-diffusion resistors (`res_generic_pd`) were off too. No message.

A transient with the 16 V transistors can stop with `doAnalyses: TRAN: Timestep too small`. Another
session of the user's met it on 2026-12-31 with a copy of the library without this fix (ngspice 55; its
measurements of the bench, not repeated here): a buck power stage with a floating gate driver stopped at 2.2 ns of
4.25 us after more than nine minutes. Looser tolerances did not cure it. With `rs = 900` the same bench
ran to its end in 19 s. A circuit of seven transistors from that session stops here too with the
former value, between 2.4 and 3.1 ns of 8 ns, in ngspice 55 and in stock 45.2 with either matrix solver,
and runs to its end with 900.

## Why

The subcircuits of both resistors hold a well diode, and the combined library wrote its series
resistance as `rs = {900*1e-12}`. The simulator makes a conductance of it so far above the resistor's own
that the resistor's share is lost in the rounding. The PDK's older library writes 900 for the same kind
of diode, so the factor is taken for a slip of units.

## What it does now

`sky130_fd_pr__model__parasitic__diode_pw2dn` and `..._pd2nw` in
`sky130A/models/libs.tech/combined/continuous/models_diodes.spice` have `rs = 900`. The README of the library's
folder says so. The user approved the change to the PDK's file on 2026-12-30.

ngspice 55, volts at the middle of the divider:

| | before, sparse | before, KLU | now, both |
|---|---|---|---|
| `res_iso_pw` 2.65/26.5 | 0.6662 | 0.6909 | 0.9118 |
| `res_iso_pw` 2.65/265 | 0.0758 | none | 0.9118 |
| `res_generic_pd` 0.42/10 | 0.8987 | | 0.9000 |
| `res_generic_pd` 2/100 | 1.000 | 0.9896 | 0.9000 |

A forward biased well diode takes less current than before: 35 um2 of `pd2nw` at 0.9 V, 2.27 mA for
18.4 mA. The two 16 V transistors, `pfet_g5v0d16v0` and
`nfet_g5v0d16v0`, use the same diodes: at 2 V over the source and drain the p-channel one's drain current moved by 0.2 %, the n-channel
one's not. Stock ngspice 45.2 gave the same figures.

## Limits

* It is this tree's copy of the library. A simulation that reads another copy of the PDK is as before.

## Open

Nothing. The other diodes of the file with the same factor are corrected in issue 2457.

## The rows

`tests/headless/test_sky130_well_diode_rs_2450.tcl`: the value in the library, four dividers, and the
transient of the seven transistors, with every `ngspice` found and both matrix solvers.
