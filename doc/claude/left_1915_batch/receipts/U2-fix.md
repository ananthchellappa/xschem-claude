# U2 — a quiet walk on a sheet with an unsaved edit (issue 1936)

Fix agent, 2026-12-06, 14:55 to the hand-back. Copy `/home/analog/g4u` (clone at
`2100f4ecc`), nothing committed. Probes, logs and the unrepaired Tcl:
`/home/analog/gbs15/R4/U/` (`base_src/`, `base_share/`, `U2.tcl`, `u1.sh`, `r2_*.log`,
`r2b_*.log`, `P3.tcl`, `runs/`). Issue file: `doc/claude/issues/1936-*.md`. Item 1 of the
same agent is in `U1-fix.md`.

## What the user saw, and why

Reproduced first in the user's form on the unrepaired walk (`r2_base_cp_sky130.log`): on
`tb_charge_pump` (four blocks), Delete of `V4`, no save, SKY130 > `Create FET .save file`.
After it `V4` was on the sheet again, the title had no `*`, the autosave file still held
the Delete. The user's `u` and `U` then flagged the sheet and the autosave file was written
from it: 5701 bytes with `V4`, where it had been 5867 bytes without. The edit was in
neither place.

Cause, by proc, in browse mode (`descend_readonly`): the quiet way back (`xschem go_back 2`
in each walk) reads the edits from the autosave file (`load_backup_as()`) into a window
that still has the block's read-only mode; `set_modify()` does not flag a read-only window;
the next `xschem descend <n> 2` records "no unsaved edits here"
(`level_backup_is_mine()`), and the second way back reads the saved file.

## The choice between the two shapes, by measurement

- **The reader's trial** (read the edits back at the end; its own measurement,
  `/home/analog/gbs15/R3/Ov/B1_trial.out`, not repeated by me): the sheet, the flag, the
  autosave file and Undo come out right after the walk. But the trial changes nothing
  DURING the walk: from the second block on
  the walk runs over the SAVED sheet, whose instances have other numbers. Measured on the
  unrepaired code, which runs the walk the same way (`runs/d_base_1936_nogui2.out`, rows
  `W-cards-4p`, `W-sky130-4p`): the walk entered `.x1. .x1.xs. .x2. .x2.xs. .x2. .x2.xs. .x3. .x3.xs. .x4.
  .x4.xs.` — the second block twice. What such a walk writes (the `.save` file, the
  hierarchy list) is not of the sheet on the screen.
- **Keeping the flag across each round trip**: the same five readings after the walk, and
  the walk enters each block once, in the order it takes with the Delete saved (rows `p`).

So the second shape is built, in the pair, and the read-back of the card stays as the last
step of `quiet_walk_back` for a walk that loses the flag all the same (row H1).

How the flag is kept without touching the engine or the walks' recursions: for a sheet
with unsaved edits `quiet_walk_keep` holds the window editable and parks
`::descend_readonly` at 0 for the walk; `quiet_walk_back` gives it back first, on every way
out. With no block read-only, each way back flags the sheet it read from the autosave file
and each descend records the edits again. This is how such a walk has always run with
browse mode off (band O: green before and after).

The autosave file is written again by each such way back, from what it read
(`load_backup_as()`, `set_modify(1)`, `write_backup()`): the engine's own step, the one
the user's way back up takes. Its bytes are the ones it held: every W, K, I, O and Y row
compares them, and in the user's form the md5 is the same after the Delete, after the walk
and after `u`, `U`. No line of mine writes or removes an autosave file.

## What changed

- `src/xschem.tcl`: `quiet_walk_refusal` (new); `quiet_walk_keep` and `quiet_walk_back`
  as above (the kept value has six elements, it had four); `traversal` refuses before it
  sets anything; `hier_traversal` steps up after a failed descend only when the descend
  moved; the menu entry `Create device OP .save file` also writes its error in the Command
  window.
- `src/op_annot.tcl`: `op_annot::save_cards` asks `quiet_walk_refusal` after its older
  refusal.
- `sky130A/sky130_procs.tcl`, `ihp-sg13g2/sg13g2_procs.tcl`: `sky130_sch_expand` and
  `sg13g2_sch_expand` refuse before they set anything; they run their recursion under a
  catch and on every way out climb back to the level they started from (bounded), switch
  drawing and undo on, give the window back through the pair and raise the error; the
  recursions step up after a failed descend only when it moved; the two menu entries catch
  an error, write it in the Command window and show it in an alert, and write no file then.
- The engine's answer used here, `xschem get unsaved_levels`, is the one addition of
  item 1 (`U1-fix.md`).
- New suite, registered in `hcases` and `dcases`; the rows of
  `test_op_save_walk_keeps_mode_1926` that held the older behaviour (M1, M2, and in bands B
  and P the rows on an unsaved edit and their Save rows) are rows of the cure; quiz
  question `walk-keeps-unsaved-edit`; `doc/claude/specs/op_annotation.md` (row I6); issue
  1926.

## The user's form, after the change

`r2_new_cp_{sky130,opsave}.log`, `r2b_new_tb_charge_pump_traversal.log` (four blocks) and
`r2_new_bg_{sky130,opsave}.log`, `r2b_new_tb_bandgap_traversal.log` (one block): Delete of
`V4`, no save, then the door (the menu entry invoked by its label; `traversal 1 1` put in
the entry of the Command window and run by its Return handler).

| read after | all six runs |
|---|---|
| the door | `V4` off the sheet; `<bench>.sch*`; editable; the autosave file with the md5 it had after the Delete; browse mode on; the wires as before the walk |
| the user's `u` | `V4` back on the sheet |
| the user's `U` | `V4` off again; the autosave file with the same md5 |
| the next edit (Delete of `V5`, bandgap bench) | the autosave file holds neither `V4` nor `V5` |

A sheet with NO unsaved edit, the three doors on `tb_charge_pump`
(`r2c_new_cp_{sky130,opsave,traversal}_noedit.log`, and `r2c_base_cp_sky130_noedit.log` on
the unrepaired code): the same readings on both: editable, `tb_charge_pump.sch`, no autosave
file, the wires as the saved file holds them (the limit of issue 1926), the next Delete and
`u` work.

File > Save was not driven on the tree's benches (a probe does not save a sheet of the
tree); rows `s` hold it on the fixture: the file Save writes is byte for byte the one it
writes with no walk.

The refusal, with the autosave switched off before the Delete
(`r2_new_cp_sky130_aboff.log`, `r2b_new_cp_sky130_aboff_1366.log`,
`r2b_new_cp_opsave_aboff.log`, `r2b_new_cp_traversal_aboff.log`): no block entered, `V4`
off the sheet, `*`, no autosave file, no `.save` file written for it, `u` brings `V4` back.
The alert of the SKY130 entry wraps the sentence and has its OK button under it, in view on
1920x1080 and on 1366x768. `traversal` prints the sentence under the command in the Command
window. `Create device OP .save file` answers with its older sentence (issue 0626), in an
alert and now in the Command window.

Where the sentence goes, and why: a typed command's error goes where the user typed, as
every error of a typed command; a menu entry's goes into an alert, because the user is
looking at the design window, and into the Command window, because the alert is gone after
OK.

When there is no autosave file to read (rows X1, X2, X4; `runs/P3_new.out`): the autosave
off; the edit made while it was off; a folder that cannot be written. An untitled sheet
has one (`untitled~.sch` in the start folder) and is walked with its edits kept.

## Rows, and how each was seen red

`tests/headless/test_walk_keeps_unsaved_edit_1936.tcl`. Red was seen with the unrepaired
Tcl as the share directory and the two PDK procs files put at their unrepaired text for
the length of the run (`/home/analog/gbs15/R4/U/pdkbase.sh`, which puts them back):
without a display `runs/d_base_1936_nogui2.out`, `RESULT: 56 FAILED (41 passed)`; on the
display arm, which adds the hierarchy list and the title legs, `runs/d_base3_1936_disp.out`,
`RESULT: 92 FAILED (57 passed)` (the last state of the suite, band G included). The suite's
header lists which rows are red there and which are guards. (`runs/d_base_1936_nogui.out`
and `runs/d_base_1936_disp.out` are the same runs at earlier states of the suite.)

Band G (a descend the engine refuses without moving, the walk standing on the sheet it
started from, a block) was added last. The refusal is staged by standing a proc in for
`xschem` for the length of one walk. On the unrepaired code the hierarchy list and the two
PDK walks stepped up and left their sheet (`{0 tb4.sch 1}` where they had started on
`{1 blk.sch 1}`); the walk behind the OP saving has told the two cases apart since issue
0433 and is green there.

Rows found by running the family, not by design: X5 (a sheet with no block is not
refused) after `test_traversal_flag_leak` went red on my first cut, which refused its
untitled, flagged sheet with one resistor on it.

`test_op_save_walk_keeps_mode_1926` with the change and the rows as they were
(`runs/d_new_1926_disp.out`): exactly M1, M2, B2, B4, P6, P8 with their title legs and
B1s, B3s, P5s, P7s failed, which are the rows the brief names. They now hold the cure.

## What changed that nobody asked for

1. During a walk over a sheet with unsaved edits, browse mode is off: the blocks are not
   read-only while the walk stands in them. Nothing edits there and nothing is drawn.
   `traversal` builds its window before the pair gives browse mode back: for the length of
   that one screen update a descend would open a block editable.
2. Three doors refuse where they walked: `traversal` and the two PDK walks with the
   autosave off and an unsaved edit (they used to walk, and the sheet came back as saved
   with its flag still up); all four with an edit made while the autosave was off, or in a
   folder that cannot be written.
3. The two PDK menu entries catch an error of their walk. Before, they did not.
4. An error inside a PDK walk no longer leaves the window in the block.
5. `Create device OP .save file` writes its error line in the Command window as well as
   in its alert, for every error of that entry.
6. `xschem set readonly` is called once more at the start of a walk over a sheet that is
   flagged AND read-only (the title loses "(read-only)" for the walk and has it back
   after).

## Decisions that are the user's

1. **Which shape** (above). Chosen: keep the flag across each round trip, with the
   read-back as the last step. The other: the read-back alone, with the walk's product
   wrong on a sheet with two or more blocks.
2. **The refusal's place for a menu entry**: alert and Command window. The other: the
   Command window alone.
3. **The limit on an edit made with the autosave off after an earlier one was written**
   (`runs/P3_new.out`, lines L1 and L2: Delete of RD with the autosave on, R1 set to 7k
   with it off, the autosave on again, then the walk: RD stays off, R1 is 1k again). The
   file is this session's and nothing outside the engine tells that it is older than the
   sheet. Two ways to close it: an answer of the engine for "the autosave file is as new as
   the sheet", or writing the file from the sheet before the walk (`xschem backup write`).
   I took neither: the first is C beyond the one answer allowed, the second is a step that
   writes an autosave file.
4. **ASE-L's refusal to walk an edited bench** (`ase::op_cards_capture`): left. What the
   user sees there: the netlist is written, and the Command window says "ASE: no device OP
   save cards were added — this schematic has unsaved edits, and walking a dirty sheet
   rewrites the `~` autosave backups of ancestor cells you never touched (issue 0632,
   ruling pending). Save the schematic, then netlist again." With this item the walk keeps
   the edits, so that refusal is no longer needed for their sake.

## New defects met, not cured

- The action log line of a menu entry is the text of its script. The Command window shows
  the script of `Create FET .save file` (now longer) after each use
  (`r2b_new_cp_sky130_aboff_1366.log`, "the Command window ends"). Older; the same for
  `Create device OP .save file`.

## What I ran (both items)

One suite at a time, `nice -n 15 ionice -c 3`, `PDK` unset, `AUDIT_DISPLAY=private`, through
`tests/headless/run_suites.sh` with and without `--nogui`
(`/home/analog/gbs15/R4/U/suite.sh`; verdict lines in `runs/verdicts.txt`, tag `fin`: the
last state of the code; the first pass is `runs/verdicts_firstpass.txt`). The full
regression was not run.

| suite | without a display | display arm |
|---|---|---|
| `test_ase_netlist_in_block_unsaved_1935` | ALL PASS (24 checks) | ALL PASS (28 checks) |
| `test_walk_keeps_unsaved_edit_1936` | ALL PASS (101 checks) | ALL PASS (149 checks) |
| `test_op_save_walk_keeps_mode_1926` | ALL PASS (48 checks) | ALL PASS (78 checks) |
| `test_ase_core` | ALL PASS (695 checks) | ALL PASS (695 checks) |
| `test_hier_walkup` | ALL PASS | ALL PASS |
| `test_walks_leave_window_1916` | ALL PASS (151 checks) | ALL PASS (212 checks) |
| `test_netlist_keeps_selection_1923` | ALL PASS (146 checks) | ALL PASS (159 checks) |
| `test_netlist_holds_window_1924` | ALL PASS (17 checks) | ALL PASS (133 checks) |
| `test_op_annot` | ALL PASS (486 checks) | ALL PASS (493 checks) |
| `test_traversal_flag_leak` | self-skipped (nothing ran on this arm) | ALL PASS (11 checks) |
| `test_backup_recovery` | ALL PASS | ALL PASS |
| `test_autosave_hook` | ALL PASS | ALL PASS |
| `test_untitled_autosave_1486` | ALL PASS (13 checks) | ALL PASS (13 checks) |
| `test_drag_abort_backup_1716` | ALL PASS (73 checks) | ALL PASS (111 checks) |
| `test_startup_quiz` | ALL PASS (334 checks) | ALL PASS (419 checks) |
| `test_issue_stamp` | ALL PASS (102 checks) | ALL PASS (102 checks) |
| `test_ciw_interactive_load` | ALL PASS (12 checks) | ALL PASS (12 checks) |
| `test_perform_action_reset_inst_prop` | ALL PASS | ALL PASS |
| `test_selflog_grep_guard` | ALL PASS (391 checks) | ALL PASS (391 checks) |
| `test_actionlog_suppress_gate` | ALL PASS | ALL PASS |
| `test_close_other_window_1720` | self-skipped (nothing ran on this arm) | ALL PASS (137 checks) |
| `test_no_untitled_litter` | ALL PASS (21 checks) | ALL PASS (21 checks) |
| `test_opa_engine` | ALL PASS (321 checks) | ALL PASS (320 checks) |
| `test_paste_modify_flag_0244` | ALL PASS (445 checks) | ALL PASS (445 checks) |
| `test_placement_preview_doors` | ALL PASS (210 checks) | ALL PASS (212 checks) |
| `test_shape_draw_gate` | ALL PASS (421 checks) | TIMEOUT: run 1/1 (after 400s) |
| `test_descend_goback_selflog` | ALL PASS | ALL PASS |
| `test_ase_dialogs` | ALL PASS (38 checks) | ALL PASS (408 checks) |
| `test_ase_final` | ALL PASS (82 checks) | ALL PASS (82 checks) |
| `test_ase_preflight` | ALL PASS (381 checks) | ALL PASS (381 checks) |
| `test_ase_outputs_eval` | ALL PASS (73 checks) | ALL PASS (73 checks) |
| `test_ase_probe_deck_1724` | ALL PASS (230 checks) | ALL PASS (230 checks) |
| `test_op_dump_altshow` | ALL PASS (71 checks) | ALL PASS (71 checks) |
| `test_unused_attr_0970` | ALL PASS (67 checks) | ALL PASS (67 checks) |
| `test_backup_file` | ALL PASS | ALL PASS |
| `test_hier_close_prompt` | ALL PASS | ALL PASS |
| `test_descend_views` | ALL PASS | ALL PASS |
| `test_ase_real_sim_1920` | ALL PASS (89 checks) | ALL PASS (93 checks) |

- The two suites of these items were run again after their last edits: both after the rows
  of the second were renamed (tag `fin2`), the first after row M1 was added (tag `fin3`,
  the counts in the table), the second after its band X was made to give its folder back on
  every way out (tag `fin4`) and after band G was added (tag `fin5`, the counts in the
  table). Run directly through `tests/headless/gated_xschem.sh`
  (`runs/d_fin2_1935_{nogui,disp}.out`, `runs/d_fin3_1936_{nogui,disp}.out`) each prints
  `OVERALL: ok (<n> checks)` and then `RESULT: ALL PASS (<n> checks)` as its last line, on
  both arms.
- `test_traversal_flag_leak` and `test_close_other_window_1720` skip themselves without a
  display (they say so).
- `test_shape_draw_gate` on the display arm: `TIMEOUT` after 400 s. It is registered in
  `hcases` only, calls none of the changed procs (it sets `autosave_backup 0` and uses
  `xschem descend_pick`), and passes without a display. The same run on the unrepaired
  Tcl: `TIMEOUT` after 400 s as well (`runs/verdicts.txt`, tag `base`). Not this change.
- First pass, before the last repairs: `test_traversal_flag_leak` red on the display arm
  (my refusal caught its fixture: cured by not refusing a sheet without a block, row X5)
  and `test_startup_quiz` red (my first question's explanation was 10 characters over its
  budget: shortened).
- Family suites NOT run: the other suites that only name `autosave_backup` to switch the
  autosave off in their preamble (the fluid, wave, label, move and rotate suites and the
  like, `/usr/bin/grep -l autosave_backup tests/headless/test_*.tcl`). They call no trip
  and no walk; the change cannot reach them except through the one new `xschem get`
  answer, which nothing calls there.
- The fences that read the registered suites' text, run last, both arms (tag `reg`):
  `test_registered_banner_1626` ALL PASS (10 checks), `test_home_isolation` ALL PASS
  (123 checks), `test_suite_watchdog_1403` ALL PASS (40 checks).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

## Files changed (both items; `git status --short` in `/home/analog/g4u`)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/1926-a-netlist-from-ase-l-left-the-design-window-read-only-under-another-sheets-title.md
 M doc/claude/specs/ase_l.md
 M doc/claude/specs/op_annotation.md
 M doc/xschem_man/developer_info.html
 M ihp-sg13g2/sg13g2_procs.tcl
 M sky130A/sky130_procs.tcl
 M src/ase.tcl
 M src/op_annot.tcl
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.tcl
 M tests/headless/test_ase_core.tcl
 M tests/headless/test_op_save_walk_keeps_mode_1926.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1935-a-netlist-from-ase-l-inside-a-block-simulated-the-saved-sheet-above-and-lost-its-unsaved-edit.md
?? doc/claude/issues/1936-a-walk-into-the-blocks-lost-the-unsaved-edit-of-the-sheet-it-started-from.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md
?? doc/claude/left_1915_batch/receipts/U1-fix.md
?? doc/claude/left_1915_batch/receipts/U2-fix.md
?? tests/headless/test_ase_netlist_in_block_unsaved_1935.tcl
?? tests/headless/test_walk_keeps_unsaved_edit_1936.tcl
```

## What is left

- Item 1 and item 2 are both complete as described; nothing is half done.
- The driver's full regression.
- For the user: the Open lists of issues 1935 and 1936 (the autosave has no menu entry;
  Undo across a descend; Undo in an edited block after a trip; the device OP save cards on
  an edited bench; the limit on an edit made with the autosave off; the alert of the two
  PDK entries).
- The probe folder holds a copy of the user's settings (`/home/analog/gbs15/R4/U/home`,
  66 MB) and the unrepaired Tcl; the driver may remove both once the reader is done.
