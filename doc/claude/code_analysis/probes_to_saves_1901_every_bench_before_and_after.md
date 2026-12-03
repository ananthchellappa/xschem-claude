# Receipt (issue 1901): every bench simulated before and after
Measured 2026-12-02 in two throwaway clones of commit `176a27eb4`: one as committed,
one after `tools/migrate/probes_to_saves.py --apply` on `sky130A` and `ihp-sg13g2` (the
script as committed with this receipt, after its review). Each bench of the two ASE
libraries was run from its committed `ngspice_state1` in both clones, on a copy of the
user's ngspice `ver_54` build, with the same random seed. In the first clone every
ammeter's current was saved; in the second, the currents the utility put in its place. The
two were compared at **every point of every analysis** the state runs (transients on the
first run's time points).

The column is the largest difference found, as a fraction of the current's own largest
value in that analysis. Two currents that both stay under 1e-13 A count as equal.

**In all:** 44 benches, 190 ammeter currents compared (an ammeter inside a block counts once for
each bench that reaches it; a block simulated on its own, ports open, carries almost no
current and compares as equal). 40 benches agree within 1e-3 everywhere; 2
agree to about 1e-3 (explained below); 2 do not simulate in either clone.

| workarea | bench | ammeters | largest difference |
|---|---|---|---|
| sky130A | `bandgap` | 12 | 0.0e+00 |
| sky130A | `bandgap_opamp` | 6 | 0.0e+00 |
| sky130A | `charge_pump` | 20 | 0.0e+00 |
| sky130A | `cmos_ac_sweep` | 3 | 0.0e+00 |
| sky130A | `n_diffamp` | 1 | 0.0e+00 |
| sky130A | `sky130_mismatch` | 1 | 0.0e+00 |
| sky130A | `sky130_oscillator` | 2 | 1.1e-03 |
| sky130A | `tb_bandgap` | 13 | 0.0e+00 |
| sky130A | `tb_charge_pump` | 0 | not run in either clone |
| sky130A | `tb_ft_test` | 2 | 0.0e+00 |
| sky130A | `tb_ft_test_2` | 4 | 1.5e-03 |
| sky130A | `test_ac` | 1 | 0.0e+00 |
| sky130A | `test_analog` | 2 | 0.0e+00 |
| sky130A | `test_bipolar` | 5 | 0.0e+00 |
| sky130A | `test_comparator` | 8 | 1.9e-07 |
| sky130A | `test_diode` | 2 | 0.0e+00 |
| sky130A | `test_jfet` | 4 | 0.0e+00 |
| sky130A | `test_mos_binning` | 1 | 0.0e+00 |
| sky130A | `test_nmos` | 17 | 0.0e+00 |
| sky130A | `test_nmos_sizes` | 2 | 0.0e+00 |
| sky130A | `test_pmos` | 12 | 0.0e+00 |
| sky130A | `test_res` | 28 | 0.0e+00 |
| sky130A | `test_vpp_cap` | 0 | not run in either clone |
| ihp-sg13g2 | `dc_diode_op` | 2 | 0.0e+00 |
| ihp-sg13g2 | `dc_esd_diodes` | 8 | 0.0e+00 |
| ihp-sg13g2 | `dc_esd_nmos_cl` | 2 | 0.0e+00 |
| ihp-sg13g2 | `dc_hbt_13g2` | 1 | 0.0e+00 |
| ihp-sg13g2 | `dc_hbt_13g2_5t` | 2 | 0.0e+00 |
| ihp-sg13g2 | `dc_hbt_13g2l_5t` | 2 | 0.0e+00 |
| ihp-sg13g2 | `dc_hbt_13g2v_5t` | 2 | 0.0e+00 |
| ihp-sg13g2 | `dc_hv_nmos` | 1 | 0.0e+00 |
| ihp-sg13g2 | `dc_hv_pmos` | 1 | 0.0e+00 |
| ihp-sg13g2 | `dc_lv_nmos` | 1 | 0.0e+00 |
| ihp-sg13g2 | `dc_lv_pmos` | 1 | 0.0e+00 |
| ihp-sg13g2 | `dc_mos_temp` | 4 | 0.0e+00 |
| ihp-sg13g2 | `dc_ntap1` | 1 | 0.0e+00 |
| ihp-sg13g2 | `dc_pnpMPA` | 3 | 0.0e+00 |
| ihp-sg13g2 | `dc_ptap1` | 1 | 0.0e+00 |
| ihp-sg13g2 | `dc_res_temp` | 3 | 0.0e+00 |
| ihp-sg13g2 | `iso_dc_hv_nmos` | 1 | 0.0e+00 |
| ihp-sg13g2 | `iso_dc_lv_nmos` | 1 | 0.0e+00 |
| ihp-sg13g2 | `iso_dc_res` | 3 | 0.0e+00 |
| ihp-sg13g2 | `mc_hbt_13g2` | 1 | 0.0e+00 |
| ihp-sg13g2 | `mc_res_op` | 3 | 0.0e+00 |

## The two that agree to about 1e-3

- **`sky130_oscillator`** (two ammeters, each replaced by the sum of a transistor's source
  and bulk currents): the two runs do not share their time points, and the largest
  difference, 1.1e-3 of the peak, is at one edge of the oscillation. Over the whole run
  the difference is 8e-5 rms.
- **`tb_ft_test_2`**, ammeter `Vd_dc` (replaced by the sum of an inductor's and a
  capacitor's terminal currents): exact in the operating point and in the ac sweep
  (1e-16), and 1.5e-3 in the first picoseconds of the transient, on identical time points.
  That is the simulator's own tolerance (`reltol` 1e-3) on the currents of two reactive
  devices; the other two ammeters of that bench, each replaced by one pin, agree exactly.

## The two that were not run

`tb_charge_pump` asks for the standard-cell library under `$PDK_ROOT`, which the throwaway
test home does not have; `test_vpp_cap` stops with "incomplete or empty netlist". Both
fail the same way in the clone that was not changed.

## Every ammeter

**sky130A / `bandgap`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vc1 | `i(vc1)` | `-i(xq1:c)` | 0.0e+00 |
| Vb1 | `i(vb1)` | `-i(xq1:b)` | 0.0e+00 |
| Vb2 | `i(vb2)` | `-i(xq2:b)` | 0.0e+00 |
| Vc2 | `i(vc2)` | `-i(xq2:c)` | 0.0e+00 |
| V1 | `i(v1)` | `i(xr5:r1)` | 0.0e+00 |
| V2 | `i(v2)` | `i(xr12:r1)` | 0.0e+00 |
| x1.v1 | `i(v.x1.v1)` | `i(x1.xm6:s)` | 0.0e+00 |
| x1.v2 | `i(v.x1.v2)` | `i(x1.xm20:s)` | 0.0e+00 |
| x1.v3 | `i(v.x1.v3)` | `i(x1.xm5:s)` | 0.0e+00 |
| x1.v4 | `i(v.x1.v4)` | `-i(x1.xm11:s)` | 0.0e+00 |
| x1.v5 | `i(v.x1.v5)` | `i(x1.xm3:s)` | 0.0e+00 |
| x1.v6 | `i(v.x1.v6)` | `-i(x1.xm4:d)` | 0.0e+00 |

**sky130A / `bandgap_opamp`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| v1 | `i(v1)` | `i(xm6:s)` | 0.0e+00 |
| v2 | `i(v2)` | `i(xm20:s)` | 0.0e+00 |
| v3 | `i(v3)` | `i(xm5:s)` | 0.0e+00 |
| v4 | `i(v4)` | `-i(xm11:s)` | 0.0e+00 |
| v5 | `i(v5)` | `i(xm3:s)` | 0.0e+00 |
| v6 | `i(v6)` | `-i(xm4:d)` | 0.0e+00 |

**sky130A / `charge_pump`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| V1 | `i(v1)` | `i(xm10:d)` | 0.0e+00 |
| V2 | `i(v2)` | `i(xm14:s)` | 0.0e+00 |
| V3 | `i(v3)` | `i(xm7:s)` | 0.0e+00 |
| V4 | `i(v4)` | `i(xm3:d)` | 0.0e+00 |
| V5 | `i(v5)` | `i(xm8:d)` | 0.0e+00 |
| V6 | `i(v6)` | `i(xm1:d)` | 0.0e+00 |
| V7 | `i(v7)` | `-i(xm10:s)` | 0.0e+00 |
| V8 | `i(v8)` | `-i(xm3:s)` | 0.0e+00 |
| V9 | `i(v9)` | `i(xm1:b)` | 0.0e+00 |
| V10 | `i(v10)` | `i(xm3:b)` | 0.0e+00 |
| V11 | `i(v11)` | `i(xm8:b)` | 0.0e+00 |
| V12 | `i(v12)` | `i(xm10:b)` | 0.0e+00 |
| V13 | `i(v13)` | `-i(xm8:s)` | 0.0e+00 |
| V14 | `i(v14)` | `-i(xm1:s)` | 0.0e+00 |
| V15 | `i(v15)` | `i(xm1:g)` | 0.0e+00 |
| V16 | `i(v16)` | `i(xm3:g)` | 0.0e+00 |
| V17 | `i(v17)` | `i(xm5:g)` | 0.0e+00 |
| V18 | `i(v18)` | `i(xm8:g)` | 0.0e+00 |
| V19 | `i(v19)` | `i(xm10:g)` | 0.0e+00 |
| V20 | `i(v20)` | `i(xm12:g)` | 0.0e+00 |

**sky130A / `cmos_ac_sweep`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vright | `i(vright)` | `i(xm4:d)` | 0.0e+00 |
| Vtail | `i(vtail)` | `i(xm1:d)` | 0.0e+00 |
| Vleft | `i(vleft)` | `i(xm6:d)` | 0.0e+00 |

**sky130A / `n_diffamp`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| V5 | `i(v5)` | `i(xm5:d)` | 0.0e+00 |

**sky130A / `sky130_mismatch`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| V1 | `i(v1)` | `i(i0:n1)` | 0.0e+00 |

**sky130A / `sky130_oscillator`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| VB | `i(vb)` | `i(xm1:s)+i(xm1:b)` | 7.7e-04 |
| VA | `i(va)` | `i(xm3:s)+i(xm3:b)` | 1.1e-03 |

**sky130A / `tb_bandgap`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| VCC | `i(vcc)` | `-i(v2)` | 0.0e+00 |
| x1.Vc1 | `i(v.x1.vc1)` | `-i(x1.xq1:c)` | 0.0e+00 |
| x1.Vb1 | `i(v.x1.vb1)` | `-i(x1.xq1:b)` | 0.0e+00 |
| x1.Vb2 | `i(v.x1.vb2)` | `-i(x1.xq2:b)` | 0.0e+00 |
| x1.Vc2 | `i(v.x1.vc2)` | `-i(x1.xq2:c)` | 0.0e+00 |
| x1.V1 | `i(v.x1.v1)` | `i(x1.xr5:r1)` | 0.0e+00 |
| x1.V2 | `i(v.x1.v2)` | `i(x1.xr12:r1)` | 0.0e+00 |
| x1.x1.v1 | `i(v.x1.x1.v1)` | `i(x1.x1.xm6:s)` | 0.0e+00 |
| x1.x1.v2 | `i(v.x1.x1.v2)` | `i(x1.x1.xm20:s)` | 0.0e+00 |
| x1.x1.v3 | `i(v.x1.x1.v3)` | `i(x1.x1.xm5:s)` | 0.0e+00 |
| x1.x1.v4 | `i(v.x1.x1.v4)` | `-i(x1.x1.xm11:s)` | 0.0e+00 |
| x1.x1.v5 | `i(v.x1.x1.v5)` | `i(x1.x1.xm3:s)` | 0.0e+00 |
| x1.x1.v6 | `i(v.x1.x1.v6)` | `-i(x1.x1.xm4:d)` | 0.0e+00 |

**sky130A / `tb_ft_test`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vd | `i(vd)` | `i(xm_dut:d)` | 0.0e+00 |
| Vg | `i(vg)` | `i(xm_dut:g)` | 0.0e+00 |

**sky130A / `tb_ft_test_2`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vd | `i(vd)` | `-i(c1:n2)` | 0.0e+00 |
| Vg | `i(vg)` | `i(xm1:g)` | 0.0e+00 |
| Vd_dc | `i(vd_dc)` | `i(l2:n1)+i(c1:n1)` | 1.5e-03 |
| Vb | `i(vb)` | `-i(xm1:b)` | 0.0e+00 |

**sky130A / `test_ac`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vtail | `i(vtail)` | `i(xm4:d)` | 0.0e+00 |

**sky130A / `test_analog`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| x1.V5 | `i(v.x1.v5)` | `i(x1.xm5:d)` | 0.0e+00 |
| x2.V5 | `i(v.x2.v5)` | `i(x2.xm5:d)` | 0.0e+00 |

**sky130A / `test_bipolar`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vc1 | `i(vc1)` | `-i(xq1:c)` | 0.0e+00 |
| Vb1 | `i(vb1)` | `-i(xq1:b)` | 0.0e+00 |
| Ve2 | `i(ve2)` | `-i(xq2:e)` | 0.0e+00 |
| Vc2 | `i(vc2)` | `i(xq2:c)` | 0.0e+00 |
| Vb2 | `i(vb2)` | `i(xq2:b)` | 0.0e+00 |

**sky130A / `test_comparator`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| vndiff | `i(vndiff)` | `-i(xm17:s)` | 6.4e-08 |
| v3 | `i(v3)` | `-i(xm10:s)` | 7.0e-08 |
| v4 | `i(v4)` | `-i(xm3:s)` | 1.9e-07 |
| v6 | `i(v6)` | `-i(xm2:s)` | 7.6e-08 |
| v1 | `i(v1)` | `-i(xm15:s)` | 9.5e-08 |
| v5 | `i(v5)` | `-i(xm7:s)` | 7.3e-08 |
| vpdiff | `i(vpdiff)` | `i(xm4:s)` | 7.6e-08 |
| v2 | `i(v2)` | `-i(xm25:s)` | 8.6e-08 |

**sky130A / `test_diode`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vk2 | `i(vk2)` | `i(xd2:c)` | 0.0e+00 |
| Vk3 | `i(vk3)` | `i(xd3:c)` | 0.0e+00 |

**sky130A / `test_jfet`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vgate | `i(vgate)` | `-i(j1:g)` | 0.0e+00 |
| Vdrain | `i(vdrain)` | `i(j1:d)` | 0.0e+00 |
| Vgate1 | `i(vgate1)` | `i(e2:n1)` | 0.0e+00 |
| Vdrain1 | `i(vdrain1)` | `i(e1:n1)` | 0.0e+00 |

**sky130A / `test_mos_binning`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vd2 | `i(vd2)` | `i(xm2:d)` | 0.0e+00 |

**sky130A / `test_nmos`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vd1 | `i(vd1)` | `i(xm1:d)` | 0.0e+00 |
| Vd3 | `i(vd3)` | `i(xm3:d)` | 0.0e+00 |
| Vd2 | `i(vd2)` | `i(xm2:d)` | 0.0e+00 |
| Vd4 | `i(vd4)` | `i(xm4:d)` | 0.0e+00 |
| Vd5 | `i(vd5)` | `i(xm5:d)` | 0.0e+00 |
| Vd6 | `i(vd6)` | `i(xm6:d)` | 0.0e+00 |
| Vd7 | `i(vd7)` | `i(xm7:d)` | 0.0e+00 |
| Vd8 | `i(vd8)` | `i(xm8:d)` | 0.0e+00 |
| Vd9 | `i(vd9)` | `i(xm9:d)` | 0.0e+00 |
| Vd10 | `i(vd10)` | `i(xm10:d)` | 0.0e+00 |
| Vd11 | `i(vd11)` | `i(xm11:d)` | 0.0e+00 |
| Vd12 | `i(vd12)` | `i(xm12:d)` | 0.0e+00 |
| Vd13 | `i(vd13)` | `i(xm13:d)` | 0.0e+00 |
| Vd14 | `i(vd14)` | `i(xm14:d)` | 0.0e+00 |
| Vd15 | `i(vd15)` | `i(xm15:d)` | 0.0e+00 |
| Vd16 | `i(vd16)` | `i(xm16:d)` | 0.0e+00 |
| Vd17 | `i(vd17)` | `i(xm32:d)` | 0.0e+00 |

**sky130A / `test_nmos_sizes`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| V2 | `i(v2)` | `i(xm2:d)` | 0.0e+00 |
| V1 | `i(v1)` | `i(xm1:d)` | 0.0e+00 |

**sky130A / `test_pmos`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vd1 | `i(vd1)` | `-i(xm1:d)` | 0.0e+00 |
| Vd2 | `i(vd2)` | `-i(xm2:d)` | 0.0e+00 |
| Vd3 | `i(vd3)` | `-i(xm3:d)` | 0.0e+00 |
| Vd4 | `i(vd4)` | `-i(xm4:d)` | 0.0e+00 |
| Vd5 | `i(vd5)` | `-i(xm5:d)` | 0.0e+00 |
| Vd6 | `i(vd6)` | `-i(xm6:d)` | 0.0e+00 |
| Vd7 | `i(vd7)` | `-i(xm7:d)` | 0.0e+00 |
| Vd8 | `i(vd8)` | `-i(xm8:d)` | 0.0e+00 |
| Vd9 | `i(vd9)` | `-i(xm9:d)` | 0.0e+00 |
| Vd10 | `i(vd10)` | `-i(xm10:d)` | 0.0e+00 |
| Vd11 | `i(vd11)` | `-i(xm11:d)` | 0.0e+00 |
| Vd12 | `i(vd12)` | `-i(xm12:d)` | 0.0e+00 |

**sky130A / `test_res`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vr1 | `i(vr1)` | `i(xr1:r1)` | 0.0e+00 |
| Vr2 | `i(vr2)` | `i(xr2:t2)` | 0.0e+00 |
| Vr3 | `i(vr3)` | `i(xr3:t2)` | 0.0e+00 |
| Vr4 | `i(vr4)` | `i(xr4:r1)` | 0.0e+00 |
| Vr5 | `i(vr5)` | `i(xr5:r1)` | 0.0e+00 |
| Vr6 | `i(vr6)` | `i(xr6:r1)` | 0.0e+00 |
| Vr7 | `i(vr7)` | `i(xr7:r1)` | 0.0e+00 |
| Vr8 | `i(vr8)` | `i(xr8:r1)` | 0.0e+00 |
| Vr9 | `i(vr9)` | `i(xr9:r1)` | 0.0e+00 |
| Vr10 | `i(vr10)` | `i(xr10:r1)` | 0.0e+00 |
| Vr11 | `i(vr11)` | `i(xr11:r1)` | 0.0e+00 |
| Vr12 | `i(vr12)` | `i(xr12:r1)` | 0.0e+00 |
| Vr14 | `i(vr14)` | `i(r14:n2)` | 0.0e+00 |
| Vr13 | `i(vr13)` | `i(xr13:r1)` | 0.0e+00 |
| Vr15 | `i(vr15)` | `i(xr15:r1)` | 0.0e+00 |
| Vr16 | `i(vr16)` | `i(xr16:r1)` | 0.0e+00 |
| Vr17 | `i(vr17)` | `i(xr17:r1)` | 0.0e+00 |
| Vr18 | `i(vr18)` | `i(r18:n2)` | 0.0e+00 |
| Vr19 | `i(vr19)` | `i(r19:n2)` | 0.0e+00 |
| Vr20 | `i(vr20)` | `i(r20:n2)` | 0.0e+00 |
| Vr21 | `i(vr21)` | `i(r21:n2)` | 0.0e+00 |
| Vr22 | `i(vr22)` | `i(r22:n2)` | 0.0e+00 |
| Vr23 | `i(vr23)` | `i(xr23:r1)` | 0.0e+00 |
| Vr24 | `i(vr24)` | `i(xr24:r1)` | 0.0e+00 |
| Vr25 | `i(vr25)` | `i(xr25:r1)` | 0.0e+00 |
| Vr26 | `i(vr26)` | `i(xr26:r1)` | 0.0e+00 |
| Vr27 | `i(vr27)` | `i(xr27:r1)` | 0.0e+00 |
| Vr28 | `i(vr28)` | `i(xr28:r1)` | 0.0e+00 |

**ihp-sg13g2 / `dc_diode_op`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vmda | `i(vmda)` | `i(xd2:1)` | 0.0e+00 |
| Vmdp | `i(vmdp)` | `i(xd1:1)` | 0.0e+00 |

**ihp-sg13g2 / `dc_esd_diodes`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vmda | `i(vmda)` | `i(xd1:pad)` | 0.0e+00 |
| Vmda1 | `i(vmda1)` | `i(xd1:vss)` | 0.0e+00 |
| Vmda2 | `i(vmda2)` | `i(xd2:pad)` | 0.0e+00 |
| Vmda3 | `i(vmda3)` | `i(xd2:vss)` | 0.0e+00 |
| Vmda6 | `i(vmda6)` | `-i(xd4:pad)` | 0.0e+00 |
| Vmda7 | `i(vmda7)` | `-i(xd4:vdd)` | 0.0e+00 |
| Vmda8 | `i(vmda8)` | `-i(xd5:pad)` | 0.0e+00 |
| Vmda9 | `i(vmda9)` | `-i(xd5:vdd)` | 0.0e+00 |

**ihp-sg13g2 / `dc_esd_nmos_cl`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vmda1 | `i(vmda1)` | `i(xd1:vss)` | 0.0e+00 |
| Vmda2 | `i(vmda2)` | `i(xd2:vss)` | 0.0e+00 |

**ihp-sg13g2 / `dc_hbt_13g2`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vc | `i(vc)` | `-i(vce)` | 0.0e+00 |

**ihp-sg13g2 / `dc_hbt_13g2_5t`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vc | `i(vc)` | `i(xq2:c)` | 0.0e+00 |
| Vc1 | `i(vc1)` | `i(xq1:c)` | 0.0e+00 |

**ihp-sg13g2 / `dc_hbt_13g2l_5t`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vc | `i(vc)` | `i(xq2:c)` | 0.0e+00 |
| Vc1 | `i(vc1)` | `i(xq1:c)` | 0.0e+00 |

**ihp-sg13g2 / `dc_hbt_13g2v_5t`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vc | `i(vc)` | `i(xq2:c)` | 0.0e+00 |
| Vc1 | `i(vc1)` | `i(xq1:c)` | 0.0e+00 |

**ihp-sg13g2 / `dc_hv_nmos`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vd | `i(vd)` | `-i(vds)` | 0.0e+00 |

**ihp-sg13g2 / `dc_hv_pmos`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vd | `i(vd)` | `-i(vds)` | 0.0e+00 |

**ihp-sg13g2 / `dc_lv_nmos`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vd | `i(vd)` | `-i(vds)` | 0.0e+00 |

**ihp-sg13g2 / `dc_lv_pmos`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vd | `i(vd)` | `-i(vds)` | 0.0e+00 |

**ihp-sg13g2 / `dc_mos_temp`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vm1 | `i(vm1)` | `i(xm1:d)` | 0.0e+00 |
| Vm2 | `i(vm2)` | `i(xm2:d)` | 0.0e+00 |
| Vm3 | `i(vm3)` | `i(xm4:d)` | 0.0e+00 |
| Vm4 | `i(vm4)` | `i(xm3:d)` | 0.0e+00 |

**ihp-sg13g2 / `dc_ntap1`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vr | `i(vr)` | `-i(vres)` | 0.0e+00 |

**ihp-sg13g2 / `dc_pnpMPA`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Ve | `i(ve)` | `i(xq1:e)` | 0.0e+00 |
| Vb | `i(vb)` | `-i(xq1:b)` | 0.0e+00 |
| Vc | `i(vc)` | `-i(xq1:c)` | 0.0e+00 |

**ihp-sg13g2 / `dc_ptap1`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vr | `i(vr)` | `-i(vres)` | 0.0e+00 |

**ihp-sg13g2 / `dc_res_temp`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vsil | `i(vsil)` | `i(xr1:1)` | 0.0e+00 |
| Vppd | `i(vppd)` | `i(xr2:1)` | 0.0e+00 |
| Vrh | `i(vrh)` | `i(xr3:1)` | 0.0e+00 |

**ihp-sg13g2 / `iso_dc_hv_nmos`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vd | `i(vd)` | `-i(vds)` | 0.0e+00 |

**ihp-sg13g2 / `iso_dc_lv_nmos`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vd | `i(vd)` | `-i(vds)` | 0.0e+00 |

**ihp-sg13g2 / `iso_dc_res`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vsil | `i(vsil)` | `i(xr1:1)` | 0.0e+00 |
| Vppd | `i(vppd)` | `i(xr2:1)` | 0.0e+00 |
| Vrh | `i(vrh)` | `i(xr3:1)` | 0.0e+00 |

**ihp-sg13g2 / `mc_hbt_13g2`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vc | `i(vc)` | `-i(vce)` | 0.0e+00 |

**ihp-sg13g2 / `mc_res_op`**

| ammeter | was | stands in | largest difference |
|---|---|---|---|
| Vsil | `i(vsil)` | `i(xr2:1)` | 0.0e+00 |
| Vppd | `i(vppd)` | `i(xr1:1)` | 0.0e+00 |
| Vrh | `i(vrh)` | `i(xr3:1)` | 0.0e+00 |

