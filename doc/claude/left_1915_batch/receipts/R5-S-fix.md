# Receipt R5-S: issue 1943, the sky130 npn shows its multiplier

Fifth round, item S (a typed request of the user, 2026-12-07 00:40). Builder's copy
`/home/analog/g5s` at `69c1848f5`, nothing committed. Probes, logs and pictures:
`/home/analog/gbs15/R5/S/` (`logs/`, `shots/`, `work/`, `py/`, `before/` = the library as
it was). First pass 00:44 to 01:05; second pass, after the second reader
(`/home/analog/gbs15/driver/verify5_S.md`), 01:23 to 01:41; closing pass, after the reader's
second look, 01:58 to 02:05 (read from `date`).
This receipt describes the LAST state. Verdict: **done**; what is open is at the end.

## What the user saw and why

`sky130_fd_pr/npn_05v5` with `m=4` netlists `m=4 mult=4` and the sheet shows name and model
only. Cause: the symbol file had no text naming `@m` (template `m=1`, `format` uses `@m`).
No proc is at fault. `logs/survey_fd_pr_before.txt`: the npn is the one symbol of the
library with a multiplier key no text names; `logs/survey_fd_pr_after.txt`: none.

## What changed (last state)

- `sky130A/xschem_libs/sky130_fd_pr/npn_05v5/symbol/npn_05v5.sym`, one record changed:
  `T {@model} 22.5 15 0 0 0.2 0.2 {}` is now `T {@model m=@m} 22.5 15 0 0 0.2 0.2 {}`.
  (The first pass's own record under the `s` pin is gone.)
- `tests/headless/test_sky130_multiplier_shown_1943.tcl` (new), registered in `hcases` of
  `tests/run_regression.tcl` after `test_sky130_fet_pin_voltage`.
- `src/startup_quiz_bank.tcl`: question `sky-npn-multiplier`, topic `sky130 symbols`; its
  proof reads the npn's model record and the pnp's own record.
- `doc/claude/issues/1943-the-sky130-npn-did-not-show-its-multiplier.md`, and the line and
  pointer in `doc/claude/issues/NUMBERING.md`.
- **Procs changed: none.** No C, no Tcl proc.

## The place: the table with the boxes where the text is DRAWN (closing pass)

M1 held: at the pnp's place a label on `s` runs into the text. Six places were measured.
**My second pass's table was wrong for half the orientations** (the reader's S1): it
mirrored the far-end box, but the editor draws an instance's text so that it reads left to
right, so on a flipped npn (and on r2 unflipped, r1 unflipped, r3 flipped) the line is
aligned at the transistor and the multiplier is its NEAR end. `place3.tcl` redoes it: for
every orientation the editor's own box of a plain copy placed and turned as the instance
draws it, the multiplier taken as the end of the line in reading direction; real
`lab_pin`, `gnd`, `vdd` instance boxes; a private display at the zoom a bench opens with.
28 things (a `lab_pin` on each of `s`, `e`, `c`, `b`, text left and right; `gnd` on `s`
and `e`; `vdd` on `c`; thirteen wires; the body of a second npn at a pitch of 100 on four
sides) times eight orientations. Cases met (`logs/place3_m8.out`,
`logs/place3_mmult_total.out`, lines `CAND`; the superseded table is in
`logs/place2_z1_*.out`):

| place | record | m=8 | a parameter name as m |
|---|---|---|---|
| P, the pnp's (first pass) | `T {m=@m} 22.5 2.5` | 37 | 53 |
| **A, end of the model's line (taken)** | `T {@model m=@m} 22.5 15` | 15 | 23 |
| B, own line under the model | `T {m=@m} 22.5 27.5` | 39 | 55 |
| C, own line above the name | `T {m=@m} 22.5 -38.75` | 31 | 39 |
| **D, left of the bar under the base, right-aligned (runner-up)** | `T {m=@m} -2.5 2.5 0 1` | 26 | 34 |
| J, end of the name's line (my addition) | `T {@name m=@m} 22.5 -26.25` | 14 | 22 |

- **The choice stands on the true table, by a smaller margin than I reported**: A 15 and 23
  against D 26 and 34 (the superseded table said 8 and 8). **The runner-up stays D.**
- A, `m=8`: `gnd` on `e` 3, `gnd` on `s` 2, `lab_pin` on `e` 4, `lab_pin` on `s` 2, wire
  from `s` out 20 then down 4. Unrotated: unflipped nothing; flipped a `lab_pin` on `e`
  with its text outward, `gnd` on `s` (the boxes' corners), the wire from `s` out 20 then
  down. The two `lab_pin` on `s` cases are a horizontal label on a turned npn. With a
  parameter name, flipped also the wire out 40 then down and a second npn at pitch 100.
- D, `m=8`: `lab_pin` on `b` 12, wire from `b` straight down 8, `lab_pin` on `s` 4 (text
  inward), `gnd` on `s` and `e` 2. D is a text of its own; its counts did not move.
- J has one case fewer than A and was not taken: `annot_name_token` (`src/actions.c`)
  knows the name text by its whole content `@name`; it would need the engine.
- **The user's instances, read-only, counts only** (`py/e_counts2.py`, the reader's box
  formula, `logs/e_counts2.txt`): P 8 of 14, B 9 of 14, the others 0 of 14. For A the
  count now takes the multiplier where it is drawn (line `A_MULTIPLIER_WHERE_DRAWN`): no
  wire, no text, no label or supply symbol, no other instance within 30 units, on any of
  the 14. The whole line (`A_WHOLE_LINE`) is crossed by one wire on one instance, the wire
  that crosses the model name today. My earlier "stays 12.5 units away" for a neighbouring
  symbol is withdrawn: the second reader, with xschem's own widths, finds two neighbouring
  symbols within 30 units of the line's end, the nearer 4.4 units from it
  (`/home/analog/gbs15/R5/Sv/logs/e_counts2.txt`, `e_counts2_tail.txt`); nothing lies on
  the line.
- The tree's four sheets: 0 for every place by the same count (`logs/e_counts2_tree.txt`);
  for the taken place the reader's pixels say the same.

**Pictures for the user** (each: label on `s` pointing away, `gnd` on `e`, `m=8`, unflipped
left and flipped right; `_bench` = one pixel per unit, about the zoom a bench opens with;
`_close` = three times closer; drawn by the program from the symbols, so the flipped half
shows the multiplier next to the transistor). Opened and read by me: taken
`shots/place_A_m8_bench.png`, `shots/place_A_m8_close.png`; runner-up
`shots/place_D_m8_bench.png`, `shots/place_D_m8_close.png`; the user's form
`shots/uf2_1080_2_m4.png`, `shots/uf2_768_2_m4.png`. Also made, not opened:
`shots/place_{P,B,C,J}_m8_*.png` and `shots/place_*_mmult_total_*.png`.

## The reader's findings and what became of them

- **L1, S1 (rows)**: MS11 to MS13 now read, for each orientation, the editor's box of a copy
  of the record placed and turned as the instance draws it, and take the multiplier as the
  end of the line in reading direction; a fixture row reads that the multiplier is the far
  end unflipped and the near end flipped. They hold: the line meets no `lab_pin` on `s`
  turned with the npn (text outward and inward, real instances measured), no wire leaving
  `s` straight out, no other text of the symbol, in eight orientations at four zooms, for
  `m=8` and `m=mult_total`; unflipped and flipped a `gnd` on `s` reaches no more than 3
  units into the multiplier's box. They do NOT hold the rest of the table (a label on `e`,
  a close turn from `s`, a neighbour): those are limits in the issue file. Display arm
  only; `--nogui` prints `skip: MS11, MS12, MS13 -- ...`.
- **L2, L3, S2, S3**: written as limits in the issue file, in the drawn terms (flipped: the
  multiplier next to the transistor, the model name outward; a close turn from `s` comes
  down through the multiplier on a flipped npn; a neighbour within the line's length; a
  label on `e` outward). The pitch figures there are the reader's and are attributed.
- **L4, S4**: the box numbers, the button's position and my 12.5 are out of the papers.
- **L5**: the empty `768_*_npn.png` crops are deleted; the 768 look is `shots/uf2_768_*.png`.
  The first pass's `shots/p2_disp*.png` and `shots/1080_*` show the first cut's place.
- **S5**: nothing done; the rows are for the place taken. A pick of the runner-up needs
  the record, MS3, MS5 to MS10's strings and the fixture row of MS11 changed.

## Rows and how each was seen red

- First pass, the npn file replaced by the kept copy (`logs/suite_nogui_RED_unrepaired.log`):
  MS2, MS3, MS5, MS6, MS7, MS8, MS9 fixture, MS10 red.
- Closing pass, display arm, the reader's variant `h3`, the record moved up under `s`
  (`T {@model m=@m} 22.5 2.5 ...`): `logs/suite3_disp_RED_h3_record_under_s.log`,
  3 FAILED: MS11, MS12, MS13 (the label on `s` with its text outward, in every
  orientation). With my second pass's rows this variant passed.
- Closing pass, display arm, the pnp's place (the first pass's symbol):
  `logs/suite3_disp_RED_pnp_place.log`, 11 FAILED, MS11 to MS13 among them.
- **Not seen red: MS9 "same bytes"**; it is a guard that holds on both sides.

## What was run on the last state (one at a time, niced)

- The suite: `--nogui` PASS 17 checks with the `skip:` line; display arm PASS 22 checks
  (`logs/family3.txt`).
- Closing pass, `--nogui`: test_startup_quiz PASS (343), test_registered_banner_1626 PASS
  (10); `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- Second pass, on the same symbol record (`logs/family2_nogui.txt`, `logs/family2_disp.txt`):
  22 suites PASS on `--nogui` and 8 on the display arm, among them test_home_isolation,
  test_issue_stamp, test_op_annot, test_annot_declutter_1244 (display) and every suite
  that names the symbol or the bench. Not repeated after the rows changed.
- Netlists, kept library against the tree's (`probe2.tcl`,
  `logs/netlist_before_after_pass2.txt`): the two `test_bipolar` and the two `top` sheets
  SAME, the throwaway HOME's path in one `pre_osdi` line of `top` masked.
- Not run: the full regression (the driver's); `test_op_param_store_1245` again (the reader
  found its one red the same before the change).

## The user's form, last state (`userform2.tcl`, `logs/userform2_1080.out`, `logs/userform2_768.out`)

`cadence_style_rc` with `XSCHEM_WORKAREA_SHEET` (what `sky130A/run.sh` does) through
`gated_xschem.sh`, private display 1920x1080 and 1366x768, HOME = a throwaway with a copy
of the settings files of `~/.xschem`, the sheet = a scratch copy of the bench folder with a
`lab_pin` added on the npn's `s` pin. Same readings on both screens.
- DRIVEN with generated events: Tip of the day closed by its `Close` button; click on the
  npn's body (`Q2` selected); `q` (`Edit Properties`, `m` field holds `1`); BackSpace, `4`;
  `OK` clicked: attribute `m=4`, the model line reads `npn_05v5_w1p00l2p00 m=4`; `u`:
  `m=1`; `u` again: no change.
- NOT driven: `run.sh` itself, `U` this time (first pass: `U` gave `m=4` back), a hand on a
  real screen, the user's Windows X server, the user's designs in xschem.
- The autosave file was written beside the scratch copy only; the tree has no `~` file.

## Changed that nobody asked for

- Every npn on every existing sheet now shows `m=1` after its model (screen, SVG, PNG).
- The model's line is longer by the multiplier, so the instance box is wider on that side
  and unchanged on the other three (`logs/bb_before.out` against `logs/bb_after2.out`,
  lines `instance_bbox`).
- The npn and the pnp now show `m` in different places.
- On a flipped npn (and one turned upside down) the model name starts further from the
  transistor than it did, by the multiplier's length.

## Decisions that are the user's

1. The place: A (taken) or D (runner-up); pictures above. On a flipped npn A's line is
   right-aligned: the multiplier stands next to the transistor, the model name outward.
2. Shown at 1 too (taken) or only when it is not 1: that needs a `tcleval(...)` text
   instead of the plain attribute, evaluated at every redraw; not built, not measured.
3. The pnp: left on its own line (it has no `s` pin). Making it like the npn is one record.
4. The stock `devices` symbols and the two test cells: left as they are.

## Other libraries (`survey.tcl`, `logs/survey_*.txt`), unchanged

Stock, upstream's: `devices`: capa-2, connect, flash_cell, njfet, nmos, npn, pjfet, pmos,
pmos3, pnp, var_res (`m`); `ngspice`: diode_ngspice (`m`), passgate (`nf`); `pcb`: si2306;
`rom8k`: bts. sky130 test libraries: `sky130_tests/diode_ngspice`, `sky130_tests/lvnand`,
`sky130_tests_ase/lvnand` (test cells, not primitives).

## Neighbouring states tried

Eight orientations; `m` = 1, 4, 8, 16, a parameter name; `m` absent; pnp and FET with their
key absent; four sheets netlisted; two screen sizes; undo; export to SVG and PNG; four
zooms; with and without a display. Not tried by me (the reader tried PS, PDF and quoted
expressions on the first cut): two windows, a block one level down, labels rotated by 90
degrees on a pin, an OP run with node voltages shown.

## Left

The user's pick of the place and their look on their own screen (a `look` debt for the
driver to file), their answer on "at 1 too" and on the pnp, and the full regression.

## Files (`git status --short`)

```
 M doc/claude/issues/NUMBERING.md
 M sky130A/xschem_libs/sky130_fd_pr/npn_05v5/symbol/npn_05v5.sym
 M src/startup_quiz_bank.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1943-the-sky130-npn-did-not-show-its-multiplier.md
?? doc/claude/left_1915_batch/receipts/R5-S-fix.md
?? tests/headless/test_sky130_multiplier_shown_1943.tcl
```
(`?? doc/claude/left_1915_batch/CREW_BRIEF.md` was there before I started.)
