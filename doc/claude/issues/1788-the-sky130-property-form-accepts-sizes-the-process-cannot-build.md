# 1788 — the sky130 property form accepts sizes the process cannot build

**STAMP:** `v1 claim=fixed tree=02c533c7f stamped=2026-12-01 fix=taken open=0`
From a design-session hand-off of 2026-12-01: a precision poly resistor drawn 1 um wide, which
sky130 has no layout for, and nothing in the flow said so.

## The defect

A size property of a `sky130_fd_pr` instance took whatever was typed, and several symbols
started a new instance outside what the process allows:

- **Precision poly resistors** (`res_high_po`, `res_xhigh_po`): the process has five widths
  (0.35, 0.69, 1.41, 2.85, 5.73 um) and no other. The DRC decks check only the minimum, so an
  off-list width has no layout and no check that says so. The symbols' default was 1.
- **`res_iso_pw`**: its width is fixed at 2.65 and its length runs 26.5 to 265; the form took
  any width and the default length was a tenth of the minimum.
- **MiM capacitors**: no limit on the plate; plates larger than the layout generator draws
  simulate.
- **MOSFETs**: the common flavours were clamped (the user's request of 2026-11-12); natives,
  ESD and 20 V devices were not. And the existing clamp measured the top of W on one finger,
  while ngspice picks the model bin on the whole width: `W=2000 nf=4` was accepted and the run
  then stopped with `could not find a valid modelname`.
- **The 1.8 V ESD transistor** comes in three sizes, each a model bin a few nanometres wide;
  any other W or L stops the run.
- **Defaults outside the limits**: the generic resistors' lengths, the varactors' width, the
  3-terminal 16 V devices' width, the two 0.35 um fixed-width resistors' length, the MiM
  plate.
- Nothing looked at a sheet when it was netlisted: the standing check ran on load and after
  an edit, on the MOSFET symbols only.

## The fix

One table, `sky130A/xschem_libs/sky130_fd_pr/sky130_geometry_limits.txt`, says what each size
may hold, and everything that judges a size reads it (`doc/claude/specs/sky130_geometry_guards.md`):

- **On an edit** (the property form, `xschem setprop`): a value out of range is set back with
  a warning in the CIW, in the edit's undo step. `devlim` (src/property_form.tcl) gained a list
  of allowed values, a fixed value, a device's fixed sizes, and a width whose minimum is per
  finger and whose maximum is the whole width, with the finger count that still leaves one.
- **In the form**: a field with a list has a button that drops it; a fixed value is greyed;
  every limited field's hover text says what it may hold. A fixed-width resistor's hover text
  names the family's other fixed-width cells, not the generic one.
- **Standing check**: the device symbols that have limits name a checker in `drc=`; an
  instance outside its limits is named in the CIW on load, after an edit, and now when its
  cell is netlisted (SPICE and Spectre), with the cell's name, through the hierarchy.
  Netlisting goes on.
- **Model names** are looked up in the model library in use, read through its include lines.
- **Defaults** are inside the table, and a row holds every symbol to that.
- **Sheets that already hold such values**: `sky130_geometry_cleanup.py`, beside the table.

## Decisions (the user, 2026-12-01), and what the review of the work changed in two of them

1. An off-list resistor width is set to the nearest of the five; there is no "simulation only"
   escape. A parameter name can still be typed.
2. MiM plates. Decided as 2 to 20 um, on the reading that the KLayout deck's capm.6 holds
   20 um. A review of the work found that it does not: the deck's expression flags only plates
   far larger, its message alone names 20, and the foundry publishes no largest plate. The one
   number a tool on this machine enforces is the layout generator's, 30 um, and that is what
   the table has: **2 to 30 um**. Put back to the user as owed ruling `1788`; the user ruled
   on 2026-12-01: keep 30.
3. Varactors. Decided as "keep the cells, warn that the library has no model". The library
   does have their models (it includes them from outside its own folder; the hand-off and the
   first version of this work read only the folder). So there is nothing to warn about: the
   cells stay, with legal defaults.
4. ESD cells: the length is fixed, the width stays in the cell's bin. That holds for the two
   5 V cells. The 1.8 V cell's model has three bins, one per size, so it takes one of its
   three sizes and nothing else.

## What the guards do not do

- An instance that is out of range as it stands is named, never changed, by xschem.
- Only the token an edit changed is judged at that edit.
- A size that is a parameter or an expression is not judged.

## Tests

`test_sky130_geometry_guards` (the table against the model files and the layout generator,
every symbol's defaults, the edit, the standing check, the form), `test_sky130_model_bins`
(the simulator at the edges of the bins), `test_sky130_geometry_cleanup` (the utility).
