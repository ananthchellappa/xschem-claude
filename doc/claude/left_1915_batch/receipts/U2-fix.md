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
and after `u`, `U`. Since the close pass one line of mine writes it as well, from the
window, before the first descend (`xschem backup write`: see "Close pass"); nothing of
mine removes it.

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
window. `Create device OP .save file` says the walks' one sentence, in an alert and now in
the Command window (its older sentence of issue 0626 is gone: "Close pass").

Where the sentence goes, and why: a typed command's error goes where the user typed, as
every error of a typed command; a menu entry's goes into an alert, because the user is
looking at the design window, and into the Command window, because the alert is gone after
OK.

When there is no autosave file to read (rows X1, X4; `runs/P3_new.out`): the autosave off;
a folder that cannot be written. An edit made while the autosave was off is written from
the window before the walk and kept (rows X2, X6: close pass; it was refused at the first
commit). An untitled sheet has a file (`untitled~.sch` in the start folder) and is walked
with its edits kept.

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
   with its flag still up); all four in a folder that cannot be written.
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
   (`runs/P3_new.out`, lines L1 and L2, and the second reader's row D4) is closed in the
   close pass: the walk writes the autosave file from the window before it starts
   (`xschem backup write`). At the first commit I had left it as a limit.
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

## What I ran (both items, before the close pass; the close pass's own runs are at the end)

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

- Both items are complete as described; nothing is half done.
- The driver's full regression.
- For the user: the Open lists of issues 1935 and 1936 (the autosave has no menu entry;
  Undo across a descend; Undo in an edited block after a trip; the device OP save cards on
  an edited bench; the alert of the two PDK entries).
- The probe folder holds a copy of the user's settings (`/home/analog/gbs15/R4/U/home`,
  66 MB) and the unrepaired Tcl; the driver may remove both once the reader is done.

## Close pass (after the second reading, `/home/analog/gbs15/driver/verify_U.md`)

2026-12-06, 16:58 to the hand-back, on top of the checkpoint `b1cfe41bd`, uncommitted.
Probes and logs in `/home/analog/gbs15/R4/U/` (`r2d_*.log`, `runs/c_*.out`; the product
files of `b1cfe41bd` as a share directory in `cp_share/`, its two PDK procs files put in
place for the length of a run by `pdkcp.sh`).

**R3 (the reader's finding 3, the limit I had left): done, with the editor's own verb.**
`xschem backup write` is `write_backup()` (`src/save.c`), the function every edit writes
the autosave file with: it writes the file from the window and records it as this
session's, and with the autosave off it writes nothing. No verb was invented. Measured on
a flagged sheet with something selected (row H4 of the suite, and its note):

| read before and after the write | result |
|---|---|
| the autosave file's bytes (the last edit was written) | the same |
| the same bytes against a save of the same sheet | byte for byte the same (1076 bytes on the fixture) |
| the modified flag, the title, the number of selected objects, `xschem get unsaved_levels` | the same |
| Undo until nothing changes, Redo until nothing changes | the instance counts of a run with no write |

`quiet_walk_refusal` calls it before the first descend, for a flagged sheet that has a
block under it, with the autosave on; then it asks the engine. So: an edit made while the
autosave was off and the autosave on again is walked and kept (row X2: it was refused
before, with a sentence untrue in that case); the reader's row D4 (an edit written, then
one made with the autosave off, on again) keeps both edits and both are in the file (row
X6). Refused still: the autosave off (X1), a folder that cannot be written (X4). The trip
of item 1 is in `U1-fix.md`.

**R2 (finding 2): done for the walks; one sentence of the trip is argued in `U1-fix.md`.**
One sentence for every walk, built in one place (`quiet_walk_sentence`); it is true in both
cases it is said in after the write above (the autosave is off, or the file could not be
written), names File > Save, and carries no proc name, no issue number and no setting.
Following it works (row X1s: File > Save with the autosave still off, the door again).

| where | at `2100f4ecc` | at `b1cfe41bd` | now |
|---|---|---|---|
| `op_annot::_assert_saveable` (behind `Create device OP .save file`), the autosave off | op_annot::save_cards: this schematic has UNSAVED edits and `autosave_backup` is off. The walk descends and returns, and with no autosave backup to come back to that round trip silently REVERTS unsaved edits (issue 0626). Save the schematic, or turn Options > Autosave backup on, and click again. | the same up to "(issue 0626).", then: Save the schematic (File > Save), or switch the autosave on (type: set autosave_backup 1 in the Command window), and click again. | the walks' sentence below |
| `quiet_walk_refusal`, for `traversal`, the two PDK walks and the walk behind the OP saving | (no refusal: the three older walks went down and the edit left the sheet) | `<proc>`: `<cell>` has unsaved edits and no autosave file to bring them back from (the autosave backup is off, or its file could not be written). This command goes down into the blocks and reads the sheet again on the way back, which would lose the edits. Save the sheet first (File > Save), then run it again. Nothing was changed. (`<proc>` was `traversal`, `sky130_sch_expand`, `sg13g2_sch_expand` or `op_annot::save_cards`) | `<cell>` has unsaved edits that are not in an autosave file (the autosave backup is off, or the file could not be written). This command goes down into the blocks and reads the sheet again on the way back, which would lose the edits. Save the sheet first (File > Save), then run it again. Nothing was changed. |

In front of it: nothing in the alerts; `traversal:` when it is typed at the prompt (the
command the user typed); the menu entry's label in the Command window line of a menu entry
(`Create FET .save file:`, `Create FET and BIP .save file:`, `Create device OP .save
file:`). In the user's form (`r2d_new_cp_sky130_aboff.log`, `r2d_new_cp_opsave_aboff.log`,
and `r2d_new_cp_opsave_aboff_1366.log` on 1366x768): the alert reads the sentence above
with `tb_charge_pump.sch`, wrapped, its OK button under it and in view.

**Rows, seen red on `b1cfe41bd`** (`runs/c_cp_1936_nogui.out`, `RESULT: 16 FAILED (94
passed)`, for the four doors that need no window): X1 and X4 by their leg on the sentence
(a proc name in front; for the OP door the issue number and the setting), X2 (refused), X6
(the value set with the autosave off was back at its saved one). Guards, green there: X1s,
H4. The hierarchy list's rows of the same bands run on the display arm.

**What changed that nobody asked for, in this pass.** A door used on a flagged sheet with
a block and the autosave on writes that sheet's autosave file once before it walks. A
sheet edited while the autosave was off is now walked where the first commit refused it.
The errors of the two PDK walks and of the walk behind the OP saving no longer open with
a proc name (a script that matched on that prefix would notice; `test_op_annot` row W31
reads the words `unsaved` or `autosave` and passes).

**Decisions that are the user's, from this pass.** The write before the walk (R3) is what
the coordinator asked for and the reader named; the other way was to leave the limit. The
status segment turning red after a refused `Recreate` (R4, in `U1-fix.md`).

**What I ran in the close pass**, one suite at a time, `nice -n 15 ionice -c 3`, `PDK`
unset, `AUDIT_DISPLAY=private`, through `tests/headless/run_suites.sh`, all after the last
edit of a product file, a suite, an issue file or the quiz bank (verdict lines in
`/home/analog/gbs15/R4/U/runs/verdicts.txt`, tags `cl`, `cl1` to `cl3`). The full
regression was not run.

| suite | without a display | display arm |
|---|---|---|
| `test_ase_netlist_in_block_unsaved_1935` | ALL PASS (28 checks) | ALL PASS (32 checks), three runs in a row |
| `test_walk_keeps_unsaved_edit_1936` | ALL PASS (110 checks) | ALL PASS (160 checks), three runs in a row |
| `test_op_save_walk_keeps_mode_1926` | ALL PASS (48 checks) | ALL PASS (78 checks) |
| `test_ase_core` | ALL PASS (695 checks) | ALL PASS (695 checks) |
| `test_hier_walkup` | ALL PASS | ALL PASS |
| `test_walks_leave_window_1916` | ALL PASS (151 checks) | ALL PASS (212 checks) |
| `test_netlist_keeps_selection_1923` | ALL PASS (146 checks) | ALL PASS (159 checks) |
| `test_backup_recovery` | ALL PASS | ALL PASS |
| `test_autosave_hook` | ALL PASS | ALL PASS |
| `test_untitled_autosave_1486` | ALL PASS (13 checks) | ALL PASS (13 checks) |
| `test_op_annot` | ALL PASS (486 checks) | ALL PASS (493 checks) |
| `test_no_untitled_litter` | ALL PASS (21 checks) | ALL PASS (21 checks) |
| `test_startup_quiz` | ALL PASS (334 checks) | ALL PASS (419 checks) |
| `test_issue_stamp` | ALL PASS (102 checks) | ALL PASS (102 checks) |
| `test_netlist_holds_window_1924` | ALL PASS (17 checks) | ALL PASS (133 checks) |
| `test_traversal_flag_leak` | self-skipped (it needs a display) | ALL PASS (11 checks) |
| `test_ase_dialogs` | ALL PASS (38 checks) | ALL PASS (408 checks) |
| `test_ase_window` | ALL PASS (72 checks) | ALL PASS (392 checks) |

The last four are not in the driver's list: `test_netlist_holds_window_1924` and
`test_traversal_flag_leak` from the first pass's family, `test_ase_dialogs` and
`test_ase_window` for the status segment of R4. `tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`.

`git status --short` after them (no autosave file anywhere in the tree outside the
suites' scratch area, which they remove: `find . -name '*~.sch'` is empty):

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/1935-a-netlist-from-ase-l-inside-a-block-simulated-the-saved-sheet-above-and-lost-its-unsaved-edit.md
 M doc/claude/issues/1936-a-walk-into-the-blocks-lost-the-unsaved-edit-of-the-sheet-it-started-from.md
 M doc/claude/left_1915_batch/receipts/U1-fix.md
 M doc/claude/left_1915_batch/receipts/U2-fix.md
 M doc/claude/specs/ase_l.md
 M doc/claude/specs/op_annotation.md
 M ihp-sg13g2/sg13g2_procs.tcl
 M sky130A/sky130_procs.tcl
 M src/ase.tcl
 M src/ase_window.tcl
 M src/op_annot.tcl
 M src/startup_quiz_bank.tcl
 M src/xschem.tcl
 M tests/headless/test_ase_core.tcl
 M tests/headless/test_ase_netlist_in_block_unsaved_1935.tcl
 M tests/headless/test_walk_keeps_unsaved_edit_1936.tcl
?? doc/claude/left_1915_batch/CREW_BRIEF.md
```

## Text pass (after the reader's second look; words only, no behaviour changed)

2026-12-06, 17:30 to the hand-back, on top of the checkpoint `4e0a3577f`, uncommitted. The
sentences above this section are as they stood at their own pass; these are the last.

| where | at `4e0a3577f` | now |
|---|---|---|
| the walks' one sentence (`quiet_walk_sentence`), said by `traversal`, the two PDK walks and the walk behind the OP saving | `<cell>` has unsaved edits that are not in an autosave file (the autosave backup is off, or the file could not be written). This command goes down into the blocks and reads the sheet again on the way back, which would lose the edits. Save the sheet first (File > Save), then run it again. Nothing was changed. | `<cell>` has unsaved edits, and the autosave backup is off or its file does not hold these edits. This command goes down into the blocks and reads the sheet again on the way back, which would lose the edits. Save the sheet first (File > Save), then run it again. Nothing was changed. |
| in front of it, `traversal` typed at the prompt | `traversal: ` | nothing |

What stands in front of the sentence, checked for each walk, typed and from the menu:

| door | typed at the prompt | from the menu: the alert | from the menu: the Command window line |
|---|---|---|---|
| `traversal` | nothing | (no menu entry) | |
| SKY130 > `Create FET .save file` (`sky130_save_fet_params`) | nothing | nothing | `Create FET .save file: ` |
| the IHP workarea's `Create FET and BIP .save file` (`sg13g2_save_params`) | nothing | nothing | `Create FET and BIP .save file: ` |
| Simulation > Graphs > `Create device OP .save file` (`op_annot::write_save_file`) | nothing | nothing | `Create device OP .save file: ` |

- The words "are not in an autosave file" were untrue when the edit had been made with the
  autosave on and the autosave switched off after it; the new words are true in both cases
  the sentence is said in (the autosave off, or a file that could not be written).
- The suite's `says_save` now reads the opening words (the sheet's name first, nothing in
  front, the reason as above) for every door, and refuses a proc's name anywhere in the
  sentence, `traversal` included.
- Issue 1936: the sentence as it now reads; Limits gained the reader's T1 (a foreign
  autosave file beside a sheet edited while the autosave was off is replaced by the write
  before the walk; the first commit refused that case) and what the second reading did not
  measure (two windows on one cell, an untitled sheet, 1366x768).

**What I ran in the text pass**, one suite at a time, `nice -n 15 ionice -c 3`, `PDK` unset,
`AUDIT_DISPLAY=private`, through `tests/headless/run_suites.sh`, all after the last edit of
a product file, a suite or an issue file (`/home/analog/gbs15/R4/U/runs/verdicts.txt`, tag
`tx`). The full regression was not run.

| suite | without a display | display arm |
|---|---|---|
| `test_ase_netlist_in_block_unsaved_1935` | ALL PASS (28 checks) | ALL PASS (32 checks) |
| `test_walk_keeps_unsaved_edit_1936` | ALL PASS (110 checks) | ALL PASS (160 checks) |
| `test_op_save_walk_keeps_mode_1926` | ALL PASS (48 checks) | ALL PASS (78 checks) |
| `test_ase_core` | ALL PASS (695 checks) | ALL PASS (695 checks) |
| `test_startup_quiz` | ALL PASS (334 checks) | ALL PASS (419 checks) |
| `test_issue_stamp` | ALL PASS (102 checks) | ALL PASS (102 checks) |

The sentences as the product printed them in these runs are in
`runs/t_new_1935_nogui.out` (note Q1) and `runs/t_new_1936_disp.out` (note X1, the
hierarchy list). `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
