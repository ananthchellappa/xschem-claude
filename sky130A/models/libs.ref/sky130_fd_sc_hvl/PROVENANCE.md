# sky130_fd_sc_hvl SPICE deck: provenance

- Upstream: https://github.com/google/skywater-pdk-libs-sky130_fd_sc_hvl
- Branch `main`, commit `4fd4f858d16c` (2020-11-04T07:47:11Z)
- License: Apache-2.0 (`LICENSE`, the upstream text)
- `spice/sky130_fd_sc_hvl.spice` is the concatenation of upstream
  `cells/*/sky130_fd_sc_hvl__*.spice` in file-name order (69 `.subckt`), with
  the edits below. `.subckt` block for block it is identical to the file
  open_pdks installs at `libs.ref/sky130_fd_sc_hvl/spice/sky130_fd_sc_hvl.spice`
  except `conb_1` (tie-device spelling), `diode_2` (the edit below) and the
  eight level shifters: two where the upstream text differs and the open_pdks
  blocks are used, six where open_pdks carries the upstream text and rail nets
  are renamed here (see "Level shifters" below).
- Cell dimensions such as `w=1.5e+06u` are correct as written: the vendored
  models set `.option scale=1.0u`
  (`libs.tech/combined/continuous/models_global.spice`).

## Edits to the upstream text

The deck is the concatenation above with exactly three device-name lines changed,
two `.subckt` blocks replaced and rail nets renamed in six more ("Level shifters"
below). The device-name lines are changed because the upstream cell netlists name
three legacy devices that the vendored models (`libs.tech/combined`) do not define
as subcircuits:

| cell | upstream | here |
|---|---|---|
| `diode_2` | `X0 VNB DIODE ndiode_h p=… a=…` | `X0 VNB DIODE sky130_fd_pr__diode_pw2nd_11v0 perim=… area=…` |
| `schmittbuf_1` | `X2 … mrdn_hv w=… l=…` | `X2 … sky130_fd_pr__res_generic_nd__hv w=… l=…` |
| `schmittbuf_1` | `X3 … mrdp_hv w=… l=…` | `X3 … sky130_fd_pr__res_generic_pd__hv w=… l=…` |

`ndiode_h` is a `.model` (not a subcircuit), and `sky130_fd_pr__diode_pw2nd_11v0`
in `continuous/models_diodes.spice` is the wrapper that instantiates exactly that
model with `area`/`perim`. The two resistors are the HV n/p-diffusion resistor
subcircuits in `rescap/sky130_fd_pr__model__res.model.spice`, with the same
`t1 t2 body` port order and `w`/`l` parameters. `conb_1`'s `short` needs no edit:
that file defines `.subckt short`. Unedited, ngspice stops on
`unknown subckt: … ndiode_h` for any netlist that places `diode_2`.

Checked 2026-11-10 with an `op` over one instance of each of the 69 cells, supplies
tied (3.3 V, 1.8 V on LVPWR) and inputs grounded: it converges, and the outputs
are the expected logic levels.

## Level shifters

`lsbuflv2hv_1` and `lsbufhv2lv_1` (2026-11-18): the upstream 4fd4f858 netlists of
these two double-height cells have their second VGND/VPWR rail extracted as
internal nodes (`a_686_151#`, `a_1606_563#`; `a_187_207#`, `a_30_443#`) and
simulate as dead cells (google/skywater-pdk #349, #305). Their `.subckt` blocks
are taken from open_pdks 1689ac3
`libs.ref/sky130_fd_sc_hvl/spice/sky130_fd_sc_hvl.spice`, which compiles the
per-cell netlists of `fossi-foundation/skywater-pdk-libs-sky130_fd_sc_hvl`; that
fork corrected these two files in commit `c02b60448795` (2023-07-15). Details:
hdo-design `doc/handoff/FIX_sky130_hvl_level_shifters.md`.

The other six level shifters (2026-11-19) have the same fault, and no upstream
has it fixed: their netlists are byte-identical in upstream 4fd4f858, in
open_pdks 1689ac3 and in the fork at `e5413e01fa07` (its head on 2026-11-19).
Here the stray net is renamed to the rail it is in the library's own CDL
(`cells/*/sky130_fd_sc_hvl__*.cdl`), as a whole word inside that `.subckt`
block; nothing else in the block changes:

| cell | net in the upstream text | renamed to |
|---|---|---|
| `lsbufhv2hv_hl_1` | `a_762_107#` | `VGND` |
| `lsbufhv2hv_lh_1` | `a_779_141#` | `VGND` |
| | `a_1793_563#` | `VPWR` |
| `lsbufhv2lv_simple_1` | `a_762_107#` | `VGND` |
| `lsbuflv2hv_clkiso_hlkg_3` | `a_362_133#` | `VGND` |
| | `a_940_485#` | `VPWR` |
| `lsbuflv2hv_isosrchvaon_1` | `a_341_183#` | `VGND` |
| | `a_341_485#` | `VPWR` |
| `lsbuflv2hv_symmetric_1` | `a_686_151#` | `VGND` |
| | `a_1606_563#` | `VPWR` |

The other 61 cells are upstream text, with the three device-name lines above.

Checked 2026-11-19: the MOSFET topology of every cell (parallel fingers merged,
ports matched by name) against the open_pdks 1689ac3 CDL
(`libs.ref/sky130_fd_sc_hvl/cdl/sky130_fd_sc_hvl.cdl`) matches for all 69 cells;
in the upstream text these eight are the ones that differ, and for each the
renames above are the only one- or two-net rename to a port that makes it match
(for the two replaced cells that search gives the open_pdks netlist). In a
transient with the vendored models (tt, 27 °C) each of the eight switches rail to
rail, where before none did; `clkiso_hlkg_3` and `isosrchvaon_1` hold X low with
`SLEEP_B` low. The 2026-11-10 `op` check above could not see the fault: with the
inputs grounded, a stuck-low output is also the expected one.
