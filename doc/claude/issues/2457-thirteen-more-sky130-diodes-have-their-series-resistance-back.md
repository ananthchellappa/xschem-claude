# 2457 - Thirteen more diodes of the combined sky130 library have their series resistance back

**STAMP:** `v1 claim=fixed tree=c6eb53360 stamped=2027-01-01 fix=taken open=0`

## What a designer saw

`pfet_20v0` (60/0.5) on a 10 V supply with 100k to ground read 10.25 V at its drain with the sparse
matrix solver and 10.06 V with KLU, above its own supply, where 1.14 V is right. Two 100k resistors
from 1.8 V with a reverse biased 100 um2 diode at the middle read 0.59 V or 0.73 V for 0.90 V. No
message. With 1M resistors there was no convergence.

## Why

As in issue 2450: the combined library wrote the diodes' series resistance with a factor of 1e-12,
so the simulator makes a conductance of it beside which the share of the circuit's own resistors is
lost in the rounding. It shows where the diode's ANODE sits on a node with resistance.

## What it does now

In `sky130A/models/libs.tech/combined/continuous/models_diodes.spice` the factor is gone. The values
are those of the PDK's older library; `photodiode` has no file there and takes the value of
`diode_ps2dn`, whose other parameters it shares.

| value | diodes |
|---|---|
| 900 | `model__parasitic__diode_ps2dn__extended_drain`, `model__parasitic__diode_ps2dn`, `model__parasitic__diode_pw2dn_defet`, `photodiode` |
| 981 | `diode_pw2nd_05v5`, `_defet`, `_lvt`, `diode_pw2nd_11v0` |
| 600 | `diode_pd2nw_05v5`, `_hvt`, `_lvt`, `diode_pd2nw_11v0`, `diode_pw2nd_05v5_nvt` |

The user approved the change to the PDK's file on 2027-01-01.

Simulations that use these diodes give other numbers than before. A forward biased diode of 100 um2
at 27 C drops 0.06 to 0.1 V more at 10 mA. They are inside `nfet_20v0`, `_nvt`, `_zvt`, `_iso`,
`pfet_20v0`, `npn_11v0_W1p00L1p00` and the n-diffusion resistor. Where the body or the
substrate of those I tried was tied to a supply, nothing moved. Stock ngspice 45.2 agrees.

## Limits

* The ESD diodes pass a series resistance of 0 on purpose and have a resistor of their own: unchanged.
* It is this tree's copy of the library. A simulation that reads another copy of the PDK is as before.

## The rows

`tests/headless/test_sky130_diode_rs_2457.tcl`: the value of each diode, a divider with each, and the
drain of `pfet_20v0`, with every `ngspice` found and both matrix solvers.
