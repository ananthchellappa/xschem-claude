# XSCHEM Device symbols for the Google-Skywater SKY130 Process Design Kit (PDK) 

## *Warning: This is currently Work in progress.*

This directory contains symbols to be used in the [XSCHEM](https://github.com/StefanSchippers/xschem)
schematic editor. For a quick XSCHEM introduction see this 
[presentation](https://xschem.sourceforge.io/stefan/xschem_man/tutorial_xschem_slides.html).<br>
These symbols represent the available silicon devices as documented on the 
[Skywater-pdk](https://skywater-pdk.readthedocs.io/en/latest/rules/device-details.html) website
in the `device details` section.

## GOAL

Provide a set of symbols that can be used to draw circuit schematics in XSCHEM.
Netlists in various target formats can be extracted for simulation or Layout vs Schematic checks.
The set of symbols is designed to correctly link to the Skywater PDK model files, allowing to
seamlessly simulate the circuit with SPICE simulators.
A good tutorial for starting with xschem and Sky130 pdk can be found
[here](https://github.com/bluecmd/learn-sky130/blob/main/schematic/xschem/getting-started.md). Thanks Bluecmd!

## SYMBOL DRAWINGS

Up to now this is the list of devices that have been created. There are a lot of missing devices,
as this is a work in progress and the whole PDK is evolving.

![Devices Drawings](doc/devices.svg)

---

## DEVICE LIST
| File name | Description |
| ----------- | ----------- |
| `diode.sym` |Diode used to describe various p-n junction between p-n wells and p-n diffusions|
| `lvsdiode.sym` |Diodes used for LVS matching ? or for parasitic|
| `nfet_01v8_lvt.sym` |1.8V low threshold N-type Fet|
| `nfet_01v8.sym` | 1.8V standard N-type Fet|
| `nfet_03v3_nvt.sym` |3.3V native threshold N-type Fet |
| `nfet_05v0_nvt.sym` |5V native threshold N-type Fet|
| `nfet_20v0.sym` |20V Vds, 5V Vgs N-type Fet|
| `nfet_20v0_zvt.sym` |20V Vds, 5V Vgs 'Zero threshold' N-type Fet|
| `nfet_20v0_iso.sym` |20V Vds, 5V Vgs N-type Fet in insulated p-well (uses deep nwell)|
| `nfet_20v0_nvt.sym` |20V Vds, 5V Vgs N-type Native Vth Fet in insulated p-well (uses deep nwell)|
| `nfet_g5v0d10v5.sym` |10.5V Vds, 5V Vgs N-type Fet|
| `nfet_g5v0d16v0.sym` |16V Vds, 5V Vgs N-type FET|
| `pfet_01v8_hvt.sym` |1.8V high threshold P-type Fet|
| `pfet_01v8_lvt.sym` |1.8V low threshold P-type Fet|
| `pfet_01v8.sym` |1.8V standard P-type Fet|
| `pfet_20v0.sym` |20V Vds, 5V Vgs P-type Fet|
| `pfet_g5v0d10v5.sym` |10.5V Vds, 5V Vgs P-type Fet|
| `pfet_g5v0d16v0.sym` |16V Vds, 5V Vgs P-type FET |
| `pnp_05v5.sym` |5V Vce PNP bipolar transistor|
| `res_generic_nd.sym` |N diffusion generic resistor|
| `res_generic_pd.sym` |P diffusion generic resistor|
| `res_generic_po.sym` |Generic Poly resistor|
| `res_high_po_0p35.sym` |High precision Poly resistor, 0.35um width|
| `res_high_po_0p69.sym` |High precision Poly resistor, 0.69um width|
| `res_high_po_1p41.sym` |High precision Poly resistor, 1.41um width|
| `res_high_po.sym` |High precision Poly resistor, custom size|
| `res_iso_pw.sym` |P-Well Poly resistor|
| `res_xhigh_po_0p35.sym` |High precision High resistivity Poly resistor, 0.35um width|
| `res_xhigh_po_0p69.sym` |High precision High resistivity Poly resistor, 0.69m width|
| `res_xhigh_po_1p41.sym` |High precision High resistivity Poly resistor, 1.41um width|
| `res_xhigh_po.sym` |High precision High resistivity Poly resistor, custom size|
| `cap_mim_m3_1.sym` |Metal3 Insulator Metal4 (MIM) capacitor|
| `cap_mim_m3_2.sym` |Metal4 Insulator Metal5 (MIM) capacitor|
| `vpp_cap.sym` |Vertical parallel plate metal capacitors|
| `cap_var_lvt.sym` |Variable capacitance (Varactor), LVT version|
| `cap_var_hvt.sym` |Variable capacitance (Varactor), HVT version|
| `vpp_cap.sym`     |Vertical Parallel Plate (VPP) capacitors|

## RESISTORS: SERIES SEGMENTS (`ns`)

Every `res_*` symbol has an `ns` attribute (default 1), the number of series
segments; `mult` is the number of parallel copies. `L` and `W` are those of one segment.

- `ns=10` on `R1` netlists ten instances `R1_1` .. `R1_10` in a chain through the
  internal nets `R1_s1` .. `R1_s9`, each with the instance's own `L`/`W`/`mult` and
  body net. `ns=1`, or no `ns` at all, netlists the single line these symbols always
  produced.
- A bussed instance works the same way, per bit: `R1[3:0]` at `ns=3` netlists
  `R1_1[3]` .. `R1_3[0]`, twelve devices, each bit's chain running through its own
  internal nets `R1_s1[3]`, `R1_s2[3]`, ... between that bit's two nets.
- The symbol's `R=` text is the total: one segment x `ns` / `mult`. An `ns=` text is
  shown only when `ns` is not 1.
- For the high-resistance poly resistors (`res_high_po*`, `res_xhigh_po*`) that figure is
  the one the combined model library (`models/libs.tech/combined`) gives in corner `tt` at
  27 C with a small voltage across the resistor and the body at its lower end. It is not
  the resistance at another corner or temperature. The xhigh family falls with voltage:
  at 1 V per segment a 0.5 um long one is up to 11 % below the figure, a 10 um long one
  0.1 %. A custom-size resistor whose `W` or `L` is not made of plain numbers (a
  parameter's name, `10u`) shows `R=?`, and so does any of them at a size that gives no
  positive resistance.
  `tests/headless/test_sky130_poly_res_text_2419.tcl` checks the figure against a simulation.
- The `R=` of the metal, local interconnect, diffusion, 48 ohm poly and p-well resistors
  (`res_generic_*`, `res_iso_pw`) is that library's too, in corner `tt` at 27 C, and `R=?`
  by the same rule. The p-well resistor's is for a small voltage across it and the deep
  n-well (`B`) at the potential of its lower end: `B` 1.8 V above that end makes it 5.4 %
  higher, 1 V across one segment 1.3 % lower.
  `tests/headless/test_sky130_generic_res_text_2444.tcl` checks it against a simulation.
- On every `res_*` symbol a size typed as a sum or a quotient (`L=5+5`, `L=5/2`) prints
  the `R=` of its value.
- `ns` is kept a whole number from 1 to 1000: the property form (on leaving the field and
  on OK/Apply) and `xschem setprop` correct anything else, with a warning in the CIW and
  a short form of it in the schematic window's status line. 2.5 becomes 3, 0 becomes 1, a
  count above the ceiling becomes the ceiling, and a parameter name or an expression goes
  back to the value the field held before (the typed `xschem setprop instance <name> ns
  <value>` does not take those and says so). A count of devices has to be a number when
  the netlist is written; it cannot be a design variable. The ceiling is there because a
  count typed too large by a slip of the hand made a netlist that did not end; a count
  above it that is already in a file is left as it is and named when the sheet is loaded
  (three such resistors a line each, more of them one closing line with their count).
- The expansion is done by `sky130_res_series` in `sky130_res.tcl`, in this library
  directory. Each resistor symbol loads that file by itself the first time it is
  netlisted, so `ns` works in any session that can find the symbol, whichever rc or
  PDK procs file it sourced (the sky130 workarea's `sky130_procs.tcl` sources it too,
  for the property-form extras). Keep `sky130_res.tcl` with the library if you copy it.
- An `ns` that still cannot be expanded is never netlisted as one plausible segment:
  the device is written with the model name prefixed `ns_not_expanded__`, under a
  comment line giving the reason, so the simulator stops on it. That is a value that
  got past the form (a sheet edited by hand) or `ns` > 1 with `sky130_res.tcl` missing.
- Names the expansion takes: instances `<name>_<k>` and nets `<name>_s<k>`. Another
  instance already named `R1_1` makes the simulator stop (duplicate device); a net
  the designer labels `R1_s1` would be shorted to that internal node, so do not use
  such a label on a sheet where `R1` has `ns` > 1.
- The fixed-width cells (`res_high_po_0p69`, `res_xhigh_po_1p41`, ...) take no `W`:
  their model wires the width itself. The property form shows it as a greyed
  "W (fixed)" row. A `W=` token left on such an instance by an older sheet is not
  used, not offered for editing and not removed. For another width use the custom-size
  cell (`res_high_po`, `res_xhigh_po`).
- The property form also has an "Import split" checkbox (`import_split=true` on the
  instance). It is a placeholder for layout import: nothing reads it yet, and it is
  neither drawn on the schematic nor netlisted.

## FETS: NODE VOLTAGES AT D, G AND S

Every `nfet*` / `pfet*` symbol shows the DC node voltage at its drain, gate and
source in the node-voltage annotation mode (Alt-6 in the Cadence-style bindings,
`annot_show` bit 1), next to the values the pins and wire labels already show.

- Each symbol carries three texts, `@#D:spice_get_voltage`, `@#G:spice_get_voltage`
  and `@#S:spice_get_voltage`, placed just outside the pin: above a top pin and the
  gate lead, below a bottom pin. They address the pin by name, so a pfet, whose D
  and S swap places, needs nothing special.
- Nothing is shown at the bulk, nor at `sub` on `nfet_20v0_iso`.
- They are painted only while that mode is on and an operating point is loaded; with
  the mode off the symbols look as they always did.
- The texts must not carry a `hide=` token: with one they would follow View > Show
  hidden texts instead of the annotation mode.
- Fenced by `tests/headless/test_sky130_fet_pin_voltage.tcl`.

## SIZES THE PROCESS CAN BUILD

A size property of these symbols (W, L, the finger count `nf`, the series count `ns`) holds
only what sky130 has a layout and a model for. `sky130_geometry_limits.txt` in this directory
is the one table of those limits; its header says what each rule means and where each number
comes from.

- **In the property form** a value typed out of range is set back when the field is left,
  with a warning in the CIW. A field with a list (a precision poly resistor's five widths,
  the three sizes of the 1.8 V ESD transistor) has a button that drops it; a value the
  device fixes is greyed; the hover text of a limited field says what it may hold. A
  parameter name is left as typed.
- **A sheet that already holds such a value** gets a warning in the CIW that names the
  instance: when the sheet is loaded, after an edit of that instance, and when the sheet
  is netlisted. At netlist time every cell of the hierarchy is checked and each line
  names its cell too. xschem does not change the value.
- **To correct the sheets you have**, run the utility in this directory:

      sky130_geometry_cleanup.py <schematic or folder> ...            # preview
      sky130_geometry_cleanup.py --apply <schematic or folder> ...    # write

  It previews first and never writes on its first run. `--apply` writes the corrections
  that keep each device's value: a resistor moves to the nearest width with its length
  scaled, so L/W is kept; a MiM plate above the limit becomes an array of plates with the
  same area. Corrections that change the circuit are written only by `--apply-all`. It
  changes only files that git has committed exactly as they are, unless told otherwise,
  and keeps a copy of each under `~/.sky130_geometry_cleanup/backups/`. `--help` has the rest.

A MOSFET's width is measured twice: every finger (`W/nf`) is at least the minimum, and the
whole width is at most the top model bin, because ngspice picks the bin on the whole width.

## SYMBOL IMAGES

|   symbol image |   symbol image |   symbol image |   symbol image |
| ----           | ----           | ----           | ----           |
|![cap_mim_m3_1.svg](doc/cap_mim_m3_1.svg)|![nfet_20v0_zvt.svg](doc/nfet_20v0_zvt.svg)|![pfet_20v0.svg](doc/pfet_20v0.svg)|![res_high_po_0p35.svg](doc/res_high_po_0p35.svg)|
|![cap_mim_m3_2.svg](doc/cap_mim_m3_2.svg)|![nfet3_01v8_lvt.svg](doc/nfet3_01v8_lvt.svg)|![pfet3_01v8_hvt.svg](doc/pfet3_01v8_hvt.svg)|![res_high_po_0p69.svg](doc/res_high_po_0p69.svg)|
|![cap_var_hvt.svg](doc/cap_var_hvt.svg)|![nfet3_01v8.svg](doc/nfet3_01v8.svg)|![pfet3_01v8_lvt.svg](doc/pfet3_01v8_lvt.svg)|![res_high_po_1p41.svg](doc/res_high_po_1p41.svg)|
|![cap_var_lvt.svg](doc/cap_var_lvt.svg)|![nfet3_03v3_nvt.svg](doc/nfet3_03v3_nvt.svg)|![pfet3_01v8.svg](doc/pfet3_01v8.svg)|![res_high_po.svg](doc/res_high_po.svg)|
|![diode.svg](doc/diode.svg)|![nfet3_05v0_nvt.svg](doc/nfet3_05v0_nvt.svg)|![pfet3_20v0.svg](doc/pfet3_20v0.svg)|![res_iso_pw.svg](doc/res_iso_pw.svg)|
|![lvsdiode.svg](doc/lvsdiode.svg)|![nfet3_20v0.svg](doc/nfet3_20v0.svg)|![pfet3_g5v0d10v5.svg](doc/pfet3_g5v0d10v5.svg)|![res_xhigh_po_0p35.svg](doc/res_xhigh_po_0p35.svg)|
|![nfet_01v8_lvt.svg](doc/nfet_01v8_lvt.svg)|![nfet3_g5v0d10v5.svg](doc/nfet3_g5v0d10v5.svg)|![pfet3_g5v0d16v0.svg](doc/pfet3_g5v0d16v0.svg)|![res_xhigh_po_0p69.svg](doc/res_xhigh_po_0p69.svg)|
|![nfet_01v8.svg](doc/nfet_01v8.svg)|![nfet3_g5v0d16v0.svg](doc/nfet3_g5v0d16v0.svg)|![pfet_g5v0d10v5.svg](doc/pfet_g5v0d10v5.svg)|![res_xhigh_po_1p41.svg](doc/res_xhigh_po_1p41.svg)|
|![nfet_03v3_nvt.svg](doc/nfet_03v3_nvt.svg)|![nfet_g5v0d10v5.svg](doc/nfet_g5v0d10v5.svg)|![pfet_g5v0d16v0.svg](doc/pfet_g5v0d16v0.svg)|![res_xhigh_po.svg](doc/res_xhigh_po.svg)|
|![nfet_05v0_nvt.svg](doc/nfet_05v0_nvt.svg)|![nfet_g5v0d16v0.svg](doc/nfet_g5v0d16v0.svg)|![pnp_05v5.svg](doc/pnp_05v5.svg)|![vpp_cap.svg](doc/vpp_cap.svg)|
|![nfet_20v0_iso.svg](doc/nfet_20v0_iso.svg)|![pfet_01v8_hvt.svg](doc/pfet_01v8_hvt.svg)|![res_generic_nd.svg](doc/res_generic_nd.svg)|
|![nfet_20v0_nvt.svg](doc/nfet_20v0_nvt.svg)|![pfet_01v8_lvt.svg](doc/pfet_01v8_lvt.svg)|![res_generic_pd.svg](doc/res_generic_pd.svg)|
|![nfet_20v0.svg](doc/nfet_20v0.svg)|![pfet_01v8.svg](doc/pfet_01v8.svg)|![res_generic_po.svg](doc/res_generic_po.svg)|

