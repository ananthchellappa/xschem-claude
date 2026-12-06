# Receipt — item O, fix: issue 1926 (a netlist from ASE-L left the design window read-only, under another sheet's title)

Fix agent of the third round, 2026-12-06, in `/home/analog/g3o` on top of `cd35ea035`.
Probes and logs: `/home/analog/gbs15/R3/O/`. Everything that ran xschem went through
`nice -n 15 ionice -c 3`, one at a time, under `env -u DISPLAY`: suites through
`tests/headless/run_suites.sh` with `AUDIT_DISPLAY=private` (with and without `--nogui`),
fixture probes through `tests/headless/gated_xschem.sh`, and the user's form through
`/home/analog/gbs15/R3/O/start.sh` (the user's `./sky130A/run.sh <bench>` line on a private
Xvfb with openbox, HOME a throwaway holding a copy of `~/.xschem` and `~/.spiceinit`; menus
invoked by label, mouse and key events generated; helper `drive.tcl`). Never `:0`, `:99` or
the user's screen. Nothing is committed. The full regression was not run. No C was
changed and nothing was rebuilt. A throwaway copy `/home/analog/g3ox` was made for the
reds and the Delete in the user's form, and is removed; the throwaway HOME is removed.

## 1. What the user saw, and why

The bench is opened with `run.sh` and is editable. After Simulation > Netlist > `Recreate`
in ASE-L the design window is read-only under the title `not.sch (read-only)`, and Delete
is refused. Reproduced in the user's form before any change (`red1.log`):

| step | readonly | title | wires | selected |
|---|---|---|---|---|
| start, two objects selected | 0 | `tb_bandgap.sch` | 11 | 2 |
| after the 1st `Recreate` | 1 | `not.sch (read-only)` | 12 | 0 |
| after the 3rd `Recreate` | 1 | `not.sch (read-only)` | 12 | 2 |

The cause is as `M3_first_netlist_readonly.md` says: `op_annot::save_cards` (behind
`ase::op_cards_capture`, with "Save device OP parameters" on) goes into every block with
`xschem descend <n> 2` (`op_annot::_descend_to`) and back with `xschem go_back 2`
(`op_annot::_walk`, `op_annot::_descended`, `op_annot::_unwind`). With `descend_readonly`
on, `descend_schematic()` makes the block read-only and writes its title; the quiet
`go_back()` gives the sheet back through `load_schematic()` without the reset that sets
the mode and the title.

Found while building, on the same path: a sheet with **unsaved edits** and one block
under it lost its modified flag in the walk (with two or more blocks the walk does more:
it comes back with the sheet as saved). Both are older than the batch and, after the
second part of the close pass, NOT changed by this issue: the give-back of the flag that
this receipt describes below as first built was taken out again (section 11). `go_back()` reads the edits back with `load_backup_as()`, whose
`set_modify(1)` lands on a window still in the block's read-only mode, and `set_modify()`
never flags a read-only window. The edits stayed on the sheet, the `*` left the title and
a close would not have asked. Row M1 before the change: `{{0 tb.sch 1} 0}` where
`{{0 tb.sch 0} 1}` was expected.

Checked and found untouched by the walk: the level and the hierarchy path, the zoom and
the origin (the same figures before and after in `red1.log`), the selection from the
second netlist on (the second round's park).

## 2. What changed

No C. Nothing in `descend_schematic()`, `go_back()` or `load_schematic()`.

- `src/xschem.tcl`: two new procs above `traversal`.
  - `quiet_walk_keep` answers `{window level sheet readonly}`, or `{}` (as first built it
    also carried the modified flag; taken out in section 11).
  - `quiet_walk_back <kept>`: another window is current: nothing. The window is on the
    sheet and level it was kept on: `xschem set readonly <as found>`, which writes the
    title. (As first built it set the modified flag again before that, with
    `xschem set_modify 3`; taken out in section 11.) The window
    is on another sheet: `xschem set readonly <as it is>`, for the title alone.
  - Why these verbs: `xschem get readonly` and `xschem set readonly` exist and suffice; `xschem set readonly` writes no action-log line (`toggle_readonly`
    logs its own).
- `src/op_annot.tcl`: `op_annot::save_cards` calls `quiet_walk_keep` before its entry
  snapshot and carries the value as the sixth element of that snapshot;
  `op_annot::_restore` calls `quiet_walk_back` after the unwind, before the log-suppress
  pop. (As first built, a flag set again wrote the autosave file; that was the second
  reader's finding 1 and is repaired in the close pass: it writes none.) `op_annot::sel_back` still runs after it.
- `src/startup_quiz_bank.tcl`: the tip `ase-design-window-readonly` gains the sentence
  "A netlist from ASE-L leaves it as it was." and two proof terms (the pair exists;
  `op_annot::_restore` calls it). No new question: this one already said "A design that
  was already open is raised as it is, editable if you were editing it."
- `tests/headless/test_op_save_walk_keeps_mode_1926.tcl` (new), registered in `hcases`
  and `dcases` of `tests/run_regression.tcl` with a note under each list.
- `doc/claude/issues/1926-…md` (new).
- `doc/claude/specs/op_annotation.md`: one sentence at the end of invariant I6 (the walk's
  restore). `doc/claude/TEST_LESSONS.md`, section 4: `xschem set modified 0` clears
  nothing (section 8 below).

## 3. Siblings cured (the card told the user these "were not probed and stay as they are")

Each was probed in the user's form with the main cure in place and the sibling untouched
(`P2.tcl`, `fix1.log`), then bracketed with the same pair at its call site, nothing else:

| walk | door | before (`fix1.log`) | after (`fix2.log`) |
|---|---|---|---|
| `sky130_sch_expand`, `sky130A/sky130_procs.tcl` | SKY130 > `Create FET .save file` | readonly 1, title `not.sch (read-only)` | readonly 0, title `tb_bandgap.sch*` |
| `traversal`, `src/xschem.tcl` (goes down in `hier_traversal` with `xschem descend 1 6`) | typed at the prompt; no menu entry calls it | readonly 1 | readonly 0 |
| `sg13g2_sch_expand`, `ihp-sg13g2/sg13g2_procs.tcl` | the IHP workarea's `.save` commands | the twin of the sky130 proc; red on the fixture (row P3) | green on the fixture; not run in the IHP workarea |
| `op_annot::write_save_file` | Simulation > Graphs > `Create device OP .save file` | cured by the main change (it calls `op_annot::save_cards`) | readonly 0 |

(`fix2.log` ran after a Delete and an Undo, hence the `*`.) The two PDK procs give back
only on their normal end, as their own flag restore does; `traversal` gives back after its
own unwind, on both ways out.

**Not cured: ASE-L's climb from a lower sheet** (`ase::with_design_current` >
`ase::hier_ascend_to`, `ase::hier_redescend`). It needs more than the pair; see section 7.

## 4. Rows, and how each was seen red

Suite `test_op_save_walk_keeps_mode_1926`: `RESULT: ALL PASS (36 checks)` without a display, with 17
`skip:` lines (the title legs and the hierarchy list, which need a window), and
`RESULT: ALL PASS (54 checks)` on the display arm, no skip (`runs/final_*.out`).

Whole change absent (the throwaway copy with the five product files at `cd35ea035`, the
suite and the registration kept): 
- without a display: `RESULT: 20 FAILED (15 passed)` (`runs/redfinal_nogui.out`): W1, W3,
  W4, W5, W7, W8, W10, R7, R9, M1 (then band M stops at its Undo, "schematic is
  read-only"), A2, A4, A5, A6, S1, L1, P1, P3, and E1 (the autosave file band M left);
- on the display arm: `RESULT: 36 FAILED (17 passed)` (`runs/redfinal_disp.out`): the
  same, and every title leg and the hierarchy list: W2, W6, W9, W11, W13, R2, R5, R8, M2,
  A3, S2, S3, S4, L2 and the title legs of P1 and P3.
- Band H prints one `skip:` there (the pair is absent); its rows are red in the table
  below.

One guard out at a time, in the throwaway copy, display arm (`variant.py`, logs
`runs/var_*.out`):

| what was taken out | rows red |
|---|---|
| the modified-flag lines of `quiet_walk_back` | M1, M2 |
| only its `xschem set readonly 0` before `set_modify 3` | M1, M2 |
| the title write when the window is on another sheet | W13 |
| the test for the current window | H1 |
| the test for the sheet and the level | W12, W13, H2 |
| the call in `op_annot::_restore` | W1 to W11, W13, R2, R5, R7 to R9, M1, M2, A2 to A4, A6, S1, S2, L1, L2 |
| the call in `traversal` | S3, S4 |
| the sky130 and IHP brackets | P1, P3 and their title legs (in the whole-change run) |
| the tip's new sentence | A5 (in the whole-change run) |

Green on the unrepaired code by design (fixture legs): F0 to F3, R1, R3, R4, R6, R10, W12,
W14, M0, A1, and A2 to A4 with the option off.

## 5. What ran, both arms

Through `family.sh` (one suite at a time, each arm, `runs/family1.txt` and
`runs/fam_*.out`), with the product files as they are now:

| suite | without a display | display arm |
|---|---|---|
| `test_op_annot` | ALL PASS (486 checks) | ALL PASS (493 checks) |
| `test_ase_core` | ALL PASS (695 checks) | ALL PASS (695 checks) |
| `test_ase_dialogs` | ALL PASS (38 checks) | ALL PASS (408 checks) |
| `test_ase_final` | ALL PASS (82 checks) | ALL PASS (82 checks) |
| `test_ase_optier_0963` | ALL PASS (111 checks) | **TIMEOUT** after 200 s |
| `test_ase_outputs_eval`, `test_ase_preflight`, `test_ase_probe_deck_1724`, `test_op_dump_altshow`, `test_unused_attr_0970` | pass | pass |
| `test_netlist_keeps_selection_1923` | ALL PASS (146 checks) | ALL PASS (159 checks) |
| `test_context_menu_descend_edit` | **2 FAILED** | ALL PASS (3 checks) |
| `test_descend_doors_1228` | ALL PASS (31 checks) | **1 FAILED (0 passed)** |
| `test_descend_readonly`, `test_drag_abort_backup_1716`, `test_go_back_readonly_1905`, `test_reopen_readonly` | pass | pass |
| `test_walks_leave_window_1916` | ALL PASS (151 checks) | ALL PASS (212 checks) |
| `test_walk_keeps_file_time_1913`, `test_hier_walkup`, `test_descend_goback_selflog`, `test_actionlog_suppress_gate` | pass | pass |
| `test_traversal_flag_leak` | skips itself (no verdict) | ALL PASS (11 checks) |
| `test_sky130a_libmgr`, `test_ihp_sg13g2_libmgr`, `test_device_limits`, `test_annot_blank_cause_0909`, `test_opa_engine`, `test_ase_real_sim_1920` | pass | pass |
| `test_op_param_store_1245` | **1 FAILED (164 passed)** | **1 FAILED (164 passed)** |
| `test_startup_quiz` | ALL PASS (328 checks) | ALL PASS (413 checks) |
| `test_issue_stamp` | ALL PASS (102 checks) | ALL PASS (102 checks) |
| `test_registered_banner_1626`, `test_suite_watchdog_1403`, `test_audit_classifier`, `test_home_isolation` | pass | pass |

The verdicts that are not passes, none on the path of this change:

- `test_ase_optier_0963`, display arm: the suite's own header says it needs `--nogui` and
  that its display arm hangs for ever (issue 1375). Not measured against the unchanged code.
- `test_context_menu_descend_edit` without a display: `invalid command name "toplevel"`;
  it builds a menu and needs Tk. It is in neither list of `run_regression.tcl`.
- `test_descend_doors_1228` on the display arm: the suite refuses to run with a display,
  in its own first lines; it is in `hcases` alone.
- `test_op_param_store_1245`, row PK1 ("nothing set answers empty" got `gf180mcuD`): the
  shell these runs start from exports `PDK=gf180mcuD`. With `env -u PDK` the suite gives
  `RESULT: ALL PASS (165 checks)` (`runs/final_param_store_noPDK.out`). **The driver's
  full regression will show this row red if its shell exports `PDK` too.**

A second run (`runs/family2.txt`), the suites that drive ASE-L's netlist or watch the
annotation cache, because the give-back writes a title and empties that cache once per
walk: `test_ase_design_window_ro_1761` (1 check; 6 on the display arm), `test_ase_window`
(72; 392), `test_ase_log_seam_0207`, `test_annot_declutter_1244` (display arm 134),
`test_rdw_window_1245` (214; 272), `test_annot_stale_0684` (56; 56), `test_annot_hier_0911`,
`test_annot_op_behind_tran_1242`, `test_ase_run_key_1764`, `test_ase_plot`,
`test_ase_plot_outputs`, `test_results_dialog`, `test_ase_campaign_gui_1464`,
`test_ase_conv_gui_1460`, `test_ase_trnoise_gui_1467`, `test_ase_final_gf180`,
`test_wave_ac_axes`, `test_wave_viewer` (59; 535). All pass on both arms but two, without a
display: `test_ase_log_seam_0207` skips itself, and `test_annot_declutter_1244` gives no
result (`invalid command name "bind"` at its line 176; it is in `dcases` alone, and it dies
the same way with the pair made a no-op: `nopair.tcl`, `runs/declutter_nogui_nopair.out`).

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

In the user's form with everything in place (`P3.tcl`, `fix2.log`, in the throwaway copy so
that the autosave file of the Delete lands outside the clone):

| step | readonly | title | modified |
|---|---|---|---|
| start | 0 | `tb_bandgap.sch` | 0 |
| after the 1st `Recreate` | 0 | `tb_bandgap.sch` | 0 |
| after the 2nd `Recreate` | 0 | `tb_bandgap.sch` | 0 |
| Delete with two objects selected, then `u` | instances 26, 24, 26 | `tb_bandgap.sch*` | 1 |
| `Recreate` from the sheet with unsaved edits | 0 | `tb_bandgap.sch*` | 1 |
| SKY130 > `Create FET .save file` | 0 | `tb_bandgap.sch*` | 1 |
| `traversal` | 0 | `tb_bandgap.sch*` | 1 |
| `Create device OP .save file` | 0 | `tb_bandgap.sch*` | 1 |
| `Netlist and Run`, run ended | 0 | `tb_bandgap.sch*` | 1 |
| Edit > `Make Read Only`, then `Recreate` | 1 | `tb_bandgap.sch* (read-only)` | 1 |

The limit, same log: 11 wires before the first `Recreate`, 12 after it, and the two
selected objects not selected after it; the second `Recreate` kept them.

## 6. Files changed

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/specs/op_annotation.md
 M ihp-sg13g2/sg13g2_procs.tcl
 M sky130A/sky130_procs.tcl
 M src/op_annot.tcl
 M src/startup_quiz_bank.tcl
 M src/xschem.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1926-a-netlist-from-ase-l-left-the-design-window-read-only-under-another-sheets-title.md
?? doc/claude/left_1915_batch/receipts/O-fix.md
?? tests/headless/test_op_save_walk_keeps_mode_1926.tcl
```

(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy when I started and is
not mine.) `git status --short --ignored` lists no autosave file.

## 7. Decisions that are the user's

1. **Three walks beside the OP saving were changed** (section 3), where the card said they
   stay as they are. Chosen: cure each with the same pair, as the brief asks, because each
   showed the defect. The alternative is to take a bracket out again; each is a `keep`
   line and a `back` line.
2. **The modified flag.** The card speaks of the mode and the title. As first built the
   pair gave the flag back too; the driver ruled it out after the close pass (section 11):
   the pair gives back the mode and the title only, and a quiet walk on a sheet with
   unsaved edits drops the `*` as before this batch. That goes to the user on the card
   about the walk and unsaved edits.
3. **A walk that cannot climb back** leaves the window on a block: the block keeps the
   read-only mode its descend gave it, and only the title is written again. No alternative
   was built.
4. **ASE-L's climb from a lower sheet (Open 1 of the issue file).** Not cured. In the user's
   form (`fix2.log`, steps U14 to U16): bench editable, descend into `x1`, `Recreate`, way
   back up: the bench is read-only, title `tb_bandgap.sch (read-only)`. Why the pair cannot
   cure it: what is lost is the mode of the sheet ABOVE the one the trip leaves from.
   `go_back()` uses up its record of that sheet (`sch_readonly[]`) on the quiet way up,
   the loud descend back down records the block's mode in its place, and no `xschem` verb
   reads that record.
   **A candidate, measured and not applied** (`climb_candidate.patch`, one token:
   `xschem go_back 0` where `ase::hier_ascend_to` says `xschem go_back 2`; `0` asks no
   question about unsaved changes and lets the load set the mode, as the user's own way
   back does). With it, in the throwaway copy: the user's form gives the bench back
   editable under its own title (`cand1.log`, step K3); on the fixture the top comes back
   editable (`dbg2c.out`); and `test_walks_leave_window_1916`,
   `test_netlist_keeps_selection_1923`, `test_ase_core`, `test_hier_walkup`,
   `test_descend_goback_selflog` and this item's suite pass on both arms
   (`runs/cand_*.out`). Not measured: the title while the trip runs (each level writes
   one now; nothing is drawn meanwhile), and a climb of more than one level. The other
   way is the option the user did not choose (the editor's quiet way back). I left the
   climb as it is because the brief keeps a sibling that needs more than the pair out of
   this item, and because the card told the user it stays.

## 8. New defects met beside the item (not cured)

- **A netlist asked from inside a block reads the sheet above as it was saved, not as it
  was edited, and the edit then leaves the window.** Another cause than this item's, and
  on the unchanged code too (`dbg3base.out`). On the suite's fixture (`dbg3.tcl`,
  `dbg3.out`; autosave on, browse mode on): the value of `R1` on the top sheet is changed
  from `1k` to `7k` and not saved.
  - Netlist > `Recreate` at the design's level: the netlist holds `7k`.
  - The same edit, then a descend into the block, then Netlist > `Recreate`: the netlist
    holds `1k`. After the way back up the top sheet shows `1k`, says it is not modified,
    and is read-only; the autosave file is still beside the cell.
  Read, not probed further: `ase::with_design_current` parks `autosave_backup` at 0 for
  the trip whenever the sheet it leaves from is clean (in browse mode a block always is),
  so `go_back()` reads the sheet above from its file (`load_backup_as()` answers 0 with the
  flag off) and the descend back down records that it holds no unsaved edits. A designer
  who edits the bench, looks into a block and presses `Netlist and Run` simulates the
  saved bench. The driver files it.
- `tests/headless/test_go_back_readonly_1905.tcl`, proc `open_top`: `xschem set modified 0`
  does nothing and says nothing (`xschem set` has no `modified`; the verb is
  `xschem set_modify 0`). Harmless there, since no row of that suite edits. Seen when my
  own `up` used it: after a Delete and an Undo the way back did not move.
- `sky130_sch_expand` and `sg13g2_sch_expand` have no way out for an error: a raise inside
  leaves `no_draw` and `no_undo` on and the window on a lower sheet (the defect issue 0600
  cured for `traversal`). Read, not probed.
- `traversal` and the two PDK walks do not refuse a sheet with unsaved edits when autosave
  is off (issue 0626 cured that for `op_annot::save_cards` only). Read, not probed.
- `test_op_param_store_1245` row PK1 is red in a shell that exports `PDK` (section 5).

## 9. What is left

- Open 1 of the issue file (section 7, point 4): the climb's read-only sheet above.
- The first defect of section 8, for the driver to file.
- The limit the user chose: the first netlist after a load on a sheet whose wires a load
  joins still drops the selection.

## 10. Close pass (after the second reader, on top of `5781656f4`)

**Superseded in part by section 11:** the repair R1 below (the flag given back without a
write) is no longer in the tree; the flag is not given back at all. The rows B1, B3, P5
and P7 and what was measured here stand.

The reading: `/home/analog/gbs15/driver/verify_O.md`. Probes and logs of this pass:
`/home/analog/gbs15/R3/O/close/`. Same rules as before; nothing committed; no C changed;
no scratch copy of the clone was made (a variant of the pair is run by a script that
defines it and then sources the suite or the probe).

### R1, done: giving the flag back never writes the autosave file

`quiet_walk_back` (`src/xschem.tcl`) sets the flag with `autosave_backup` off for that one
call and puts the setting back (unset again when it was unset). `write_backup()` returns at
once with the setting off, so `set_modify(3)` writes nothing. No `xschem load_backup`: the
edits are not read back.

After it, as ordered:

- one block under the sheet: the edit is on the sheet and the window says it is modified;
- two or more blocks: the window holds the sheet as saved (older than the batch), the
  autosave file is byte for byte the file before the walk and holds the edit, and the one
  difference from before the batch is that the window is editable and carries the `*`
  (the suite prints it: `note: B1 ... R1 1k, modified 1`).

Rows, in `test_op_save_walk_keeps_mode_1926` (band B, and band P for the two PDK walks).
Fixture `tb2`: the top sheet with two instances of the block. The value of `R1` is edited
from `1k` to `7k` and not saved, autosave on. Each row reads the autosave file from the
disk before and after the walk.

| row | walk | blocks | seen red |
|---|---|---|---|
| B1 | `op_annot::save_cards` | two | on `5781656f4`, both arms |
| B3 | `traversal` (display arm) | two | on `5781656f4` |
| P5 | `sky130_sch_expand` | two | on `5781656f4`, both arms |
| P7 | `sg13g2_sch_expand` | two | on `5781656f4`, both arms |
| B2, B4, P6, P8 and their title legs | the same four | one | with the flag lines of the pair taken out (`noflag.tcl`), with M1 and M2 |

On `5781656f4` (`close/red_nogui.out`, `close/red_disp.out`): `3 FAILED (39 passed)` and
`4 FAILED (62 passed)`; each red row reads `{{7k 7k 1} 0 0 1k 0 {0 tb2.sch 0}}` where
`{{7k 7k 1} 0 1 7k 1 {0 tb2.sch 0}}` is expected: the file was not the file before, it
held `1k`, and the edit was in neither place. With the repair: `ALL PASS (42 checks)`, 21
`skip:` lines, and `ALL PASS (66 checks)`. With the flag lines out, display arm
(`close/noflag_disp.out`): `10 FAILED (56 passed)`: M1, M2, B2, B4, P6, P8 and the four
title legs.

### R2, done: guards and repair rows

The suite's header now lists the fixture legs, the guards (green with the whole change
absent) and the rows that carry the repair, with what makes each group red. R1 and R3 are
called guards there and in their own sentences (against a repair that would force the
window editable); so are R4, R6, R10, W12 and W14. Their title legs R2 and W13 carry the
repair.

### R3, done: the issue file

Stamp `open=3`. Limits: the reader's findings 3 and 4, marked older and not changed. Open:
1 the climb (candidate not applied, measured safe by the reader), 2 the reader's item E, 3
the older loss of unsaved edits on a sheet with two or more blocks. The sentences about
the modified flag are corrected there and in sections 1, 2 and 7 of this receipt.

### Point 3, for the driver: what the `*` does on a sheet the walk re-read

Measured on the fixture, two blocks, unsaved edit, `op_annot::save_cards`, then the user's
Save (`close/save_after.tcl`, `close/save_after_*.out`):

| the pair | after the walk | the user's Save | autosave file after Save |
|---|---|---|---|
| as it is now (flag given back, no write) | editable, modified, sheet `1k`, file `7k` | answers 0, writes the saved sheet | **gone** |
| mode and title given back, flag left as the walk left it | editable, not modified, sheet `1k`, file `7k` | writes nothing | `7k` |
| no pair (before the batch) | read-only, not modified, sheet `1k`, file `7k` | refused, read-only | `7k` |

So the walk no longer destroys the edit, but the `*` it leaves on a re-read sheet lets the
user's next Save do it. Read, not run: the No of a close removes the file as well
(`remove_backup_if_owned()`); without the `*` a close asks nothing and the file stays.

**Can the pair tell that the walk re-read the sheet? No verb says it today, and nothing
is built in the tree.** The one place that knows is `go_back()`, which chooses between
`load_backup_as()` and `load_schematic()`; no `xschem` verb reports the choice. Two ways
it could be told:

- a read-only `xschem get` of that choice (C, not for this round);
- comparing the sheet's objects before and after the walk: `quiet_walk_keep` writes a copy
  of a modified sheet (`xschem fluid_trace write`, the verb the suite's `objects` uses)
  and `quiet_walk_back` gives the flag back only when the copy after the walk is the same.
  It can only err towards "as before the batch": a flag is never given to a sheet that
  is not the one the walk found.
  **Measured as a candidate, NOT applied** (`close/tell.tcl` defines it and then sources
  the suite or the probe; `close/tell_candidate.patch` is the same as a patch, without
  the comments it would need). On the fixture: the suite passes with it on both arms
  (`ALL PASS (42 checks)`, `ALL PASS (66 checks)`, `close/tell_suite_*.out`); with one
  block the `*` is kept; with two blocks the suite's notes read `R1 1k, modified 0`, the
  autosave file is untouched, and the user's Save writes nothing and leaves the file with
  `7k` (`close/save_after_tell.out`). No copy of the sheet is left in the temporary
  folder. Not measured: the user's form; a large sheet (it writes the sheet twice per
  walk, only when the sheet has unsaved edits); whether two copies of one unchanged
  sheet are always the same bytes on a real bench (if they are not, the `*` is left off,
  as before the batch). `xschem fluid_trace write` is described in `scheduler.c` as what
  the replay of a test case needs; using it here is a decision. If it is taken, rows B1,
  B3, P5 and P7 should also read "not modified" and the user's next Save.

The other honest choice is the reader's: take the flag give-back out. Then the one-block
case again loses its `*` (rows M1, M2, B2, B4, P6, P8 go red).

### What ran, one at a time, both arms (`close/family.txt`, `PDK` unset)

| suite | without a display | display arm |
|---|---|---|
| `test_op_save_walk_keeps_mode_1926` | ALL PASS (42 checks), 21 `skip:` lines | ALL PASS (66 checks) |
| `test_op_annot` | ALL PASS (486 checks) | ALL PASS (493 checks) |
| `test_traversal_flag_leak` | skips itself (no verdict) | ALL PASS (11 checks) |
| `test_netlist_keeps_selection_1923` | ALL PASS (146 checks) | ALL PASS (159 checks) |
| `test_walks_leave_window_1916` | ALL PASS (151 checks) | ALL PASS (212 checks) |
| `test_startup_quiz` | ALL PASS (328 checks) | ALL PASS (413 checks) |
| `test_issue_stamp` | ALL PASS (102 checks) | ALL PASS (102 checks) |
| `test_drag_abort_backup_1716` (the autosave file across a descend and a way back) | ALL PASS (73 checks) | ALL PASS (111 checks) |
| `test_untitled_autosave_1486` | ALL PASS (13 checks) | ALL PASS (13 checks) |
| `test_backup_recovery`, `test_autosave_hook` | ALL PASS | ALL PASS |
| `test_ase_core` (its rows on the trip's autosave park) | ALL PASS (695 checks) | ALL PASS (695 checks) |

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

Files changed in this pass (`git status --short` on top of `5781656f4`):

```
 M doc/claude/issues/1926-a-netlist-from-ase-l-left-the-design-window-read-only-under-another-sheets-title.md
 M doc/claude/left_1915_batch/receipts/O-fix.md
 M doc/claude/specs/op_annotation.md
 M src/op_annot.tcl
 M src/xschem.tcl
 M tests/headless/test_op_save_walk_keeps_mode_1926.tcl
```

(`src/op_annot.tcl`: a comment only. `doc/claude/specs/op_annotation.md`: four words in
invariant I6.)

### Not done

- The climb candidate is not applied.
- The user's form was not run again in this pass (no scratch copy; the reader's
  `tb_charge_pump` steps are covered by the fixture rows only).
- The close with its question was read, not run.

## 11. Close pass, second part (the driver's ruling on point 3 of section 10)

The ruling: the `*` over a sheet the walk re-read lets the user's next Save remove the
autosave file, which is worse than the build before; the candidate that compares the
sheet is not taken. The pair gives back the MODE and the TITLE only. Logs:
`/home/analog/gbs15/R3/O/close2/`. Uncommitted on top of `5781656f4`; no C; no scratch copy.

### What changed

- `src/xschem.tcl`: `quiet_walk_keep` answers `{window level sheet readonly}`;
  `quiet_walk_back` no longer touches the modified flag (the `xschem set_modify 3`, the
  `xschem set readonly 0` before it and the parked `autosave_backup` are gone). The
  comment above the pair says what it does not give back and why the flag was taken out.
- `src/op_annot.tcl`: two comments. `doc/claude/specs/op_annotation.md`: the sentence in
  invariant I6. The tip `ase-design-window-readonly` does not speak of the `*` and is
  unchanged.

So, for a sheet with unsaved edits, the flag and the autosave file are what the build
before this batch left them; the differences are the mode and the title:

| blocks under the sheet | the sheet after the walk | the `*` | the autosave file | the user's next Save |
|---|---|---|---|---|
| one | the edit (`7k`) | gone, as before the batch | the file before the walk, `7k` | writes nothing; cell's file `1k`, autosave file `7k` |
| two | as saved (`1k`), as before the batch | gone, as before the batch | the file before the walk, `7k` | writes nothing; autosave file stays |

(The suite's notes, `close2/direct_disp.out`. Before the batch the window was read-only
in both cases and Save was refused.)

### Rows

| row | what it holds now | seen red |
|---|---|---|
| B1, B3, P5, P7 | two blocks: the autosave file byte for byte as before the walk, the edit never in neither place, the window editable | as in section 10, on `5781656f4` |
| B1s, B3s, P5s, P7s (new) | two blocks: the user's next Save does not remove the autosave file; the cell's file is as saved | with the `*` given back (the tree of section 10): each reads `{0 nofile 1k}` where `{1 7k 1k}` is expected |
| B2, B4, P6, P8 and their title legs | one block, named in their sentence as older behaviour and not a cure: the edit on the sheet, no `*`, the autosave file with the edit; the window editable and not titled read-only | with the `*` given back |
| M1, M2 | the same for a move: editable, the edit on the sheet, no `*` | with the `*` given back |

With the `*` given back (`close2/red_nogui.out`, `close2/red_disp.out`): `7 FAILED (38
passed)` and `14 FAILED (56 passed)`: M1, M2, B1s, B3s, P5s, P7s, B2, B4, P6, P8 and the
four title legs. Now: `ALL PASS (45 checks)` with 21 `skip:` lines, and `ALL PASS (70
checks)`. The suite's header lists the fixture legs, the guards (the Save rows are among
them: green with the whole change absent, since Save is refused there), the repair rows,
and the rows that hold both a leg of the repair and a leg of the older behaviour.

### Text

Issue file: the sentences about the flag now say that a quiet walk on a sheet with
unsaved edits still drops the `*`, as before this batch, in both cases, and that with two
or more blocks the edit leaves the window; both older, both for the card about the walk
and unsaved edits (Open 3, which also records what was tried and taken out). Stamp
`open=3`, three numbered items. Sections 1, 2, 7 and 10 of this receipt are corrected
where they spoke of the flag as given back; the tables of sections 4 and 10 that name
"the modified-flag lines" describe builds that are no longer in the tree.

### What ran, one at a time, both arms, `PDK` unset (`close2/family1.txt`, `close2/final_*.out`)

| suite | without a display | display arm |
|---|---|---|
| `test_op_save_walk_keeps_mode_1926` | ALL PASS (45 checks), 21 `skip:` lines | ALL PASS (70 checks) |
| `test_op_annot` | ALL PASS (486 checks) | ALL PASS (493 checks) |
| `test_traversal_flag_leak` | skips itself (no verdict) | ALL PASS (11 checks) |
| `test_walks_leave_window_1916` | ALL PASS (151 checks) | ALL PASS (212 checks) |
| `test_netlist_keeps_selection_1923` | ALL PASS (146 checks) | ALL PASS (159 checks) |
| `test_ase_core` | ALL PASS (695 checks) | ALL PASS (695 checks) |
| `test_startup_quiz` | ALL PASS (328 checks) | ALL PASS (413 checks) |
| `test_issue_stamp` | ALL PASS (102 checks) | ALL PASS (102 checks) |

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

### Not done

- The user's form was not run again (no scratch copy in the close passes). The mode and
  the title in the user's form were measured with the first build (`fix2.log`) and by the
  second reader; the give-back of the flag does not enter those steps on a clean bench.
- For the card: with one block the edit is on the sheet with no `*`, and a Save writes
  nothing. That is the older behaviour in an editable window; before the batch the
  window was read-only there and Save was refused with a message.

