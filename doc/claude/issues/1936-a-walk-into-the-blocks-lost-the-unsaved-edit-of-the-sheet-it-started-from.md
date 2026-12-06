# 1936 — A walk into the blocks and back lost the unsaved edit of the sheet it started from

**STAMP:** `v1 claim=fixed tree=2100f4ecc stamped=2026-12-06 fix=taken open=3`

Item U2 of the fourth round of the batch `doc/claude/left_1915_batch/`. Found and reproduced
in the user's form by the second reader of issue 1926 (`/home/analog/gbs15/driver/verify_O.md`,
first look, findings 1 and 3; second look, finding S1; probes in `/home/analog/gbs15/R3/Ov/`).
It was Open 3 of issue 1926. The user answered its card on the afternoon of 2026-12-06. The
receipt is `doc/claude/left_1915_batch/receipts/U2-fix.md`; the probes of this item are in
`/home/analog/gbs15/R4/U/`. Older than the batch.

## What a user did and saw

On a sheet with two or more blocks and an edit not yet saved (the shipped bench
`sky130_tests_ase/tb_charge_pump`, four blocks: click `V4`, Delete), each of

- SKY130 > `Create FET .save file`,
- Simulation > Graphs > `Create device OP .save file`,
- `traversal` typed at the prompt of the Command window

went down into the blocks and back, and `V4` was on the sheet again. The edit was left only
in the autosave file beside the cell, which nothing offers. The window was editable over
the saved sheet, without `*`, so the next edit wrote the autosave file from it and the lost
edit left that file too.

With one block under the sheet (the bandgap bench) the edit stayed, and the title lost its
`*`: File > Save then wrote nothing and said nothing.

## Why

These commands walk the hierarchy without a redraw (`xschem descend <n> 2`, then
`xschem go_back 2`). In the Cadence-style workarea a descend opens a block read-only
(`descend_readonly`, set by `src/cadence_style_rc`), and the quiet way back keeps the mode
of the block it leaves.

- The first way back read the edits from the autosave file into a window that was still
  read-only. A read-only window is never flagged as modified (`set_modify()`): the `*` was
  dropped.
- The next descend then recorded "no unsaved edits here" (`level_backup_is_mine()`), so
  the second way back read the SAVED file.
- From then on the walk ran over the saved sheet, whose instances have other numbers than
  the edited one. Measured on the fixture with the device deleted standing before the
  blocks: the second block was walked twice (row `W-cards-4p` of the suite on the unrepaired code).
  The `.save` file such a walk wrote was not the one of the sheet on the screen.

## The user's choice

"The walk brings the edit back. After the walk the edits are read back from the autosave
file (the step ASE-L's own trips use), so the sheet, its `*` and Undo are as before the
walk; where there is no autosave file to read, the command refuses a sheet with unsaved
edits and says to save first."

## What it does now

Three procs in `src/xschem.tcl`; the four walks (`op_annot::save_cards`, which
`op_annot::write_save_file` runs; `traversal`; `sky130_sch_expand`; `sg13g2_sch_expand`)
use them on every way out.

- `quiet_walk_refusal`: before anything moves. A sheet with unsaved edits is walked only
  when the edits are in an autosave file this session wrote (`xschem get unsaved_levels`,
  the engine's answer added for issue 1935) and the autosave is on. Otherwise the command
  refuses and changes nothing. A sheet with no block under it is never refused: no walk
  leaves it, so there is nothing to lose (row X5; `op_annot::save_cards` keeps its older
  refusal of issue 0626 there).
- `quiet_walk_keep`, for a sheet with unsaved edits: the window is held editable and
  browse mode is switched off for the walk. No block of the walk is then read-only, every
  way back flags the sheet it read from the autosave file, and every descend records the
  edits again. The sheet under the walk is the user's sheet at every step.
- `quiet_walk_back`: browse mode goes back as found, first, on every way out. Then, on the
  sheet the walk left from: if the sheet was flagged and is not now, the edits are read
  back from the autosave file (`xschem load_backup <sheet> 0`, the step ASE-L's own trip
  uses); then the mode as found (issue 1926).

**Which of the two shapes, and why.** The card's sentence is the read-back at the end; a
second shape keeps the flag across each round trip of the walk. The read-back alone was
tried by the second reader on a fixture (`/home/analog/gbs15/R3/Ov/B1_trial.out`): after
the walk the sheet, the flag, the autosave file and Undo are right. The second shape gives
the same readings after the walk (band W of the suite, and the user's form). They differ
DURING the walk: with the read-back alone the walk runs as it did before, over the saved
sheet from the second block on, and its product is wrong (a block walked twice, above). So
the flag is kept across each round trip, and the read-back stays as the last step for a
walk that loses the flag all the same (row H1 holds it).

**Every way out.** An error raised inside a block left `sky130_sch_expand` and
`sg13g2_sch_expand` standing on that block, read-only, with drawing and undo off (the
second reader's finding 3). Both now climb back, switch drawing and undo on again, give the
window back through the pair and raise the error. In the recursion of the three older walks
a descend that refused without moving was answered with a step up, which left the sheet the
walk was on: the step up is now taken only when the descend moved (band G of the suite).

**Where the refusal is said.** The command raises it as its error:

> traversal: tb_charge_pump.sch has unsaved edits and no autosave file to bring them back
> from (the autosave backup is off, or its file could not be written). This command goes down
> into the blocks and reads the sheet again on the way back, which would lose the edits. Save
> the sheet first (File > Save), then run it again. Nothing was changed.

- Typed at the prompt: the Command window prints it under the command, where every error of
  a typed command goes.
- From a menu: an alert (the user is looking at the design window, not at the Command
  window) and a line in the Command window (the alert is gone after OK). The two PDK
  entries did not catch an error before; they now do as Simulation > Graphs > `Create
  device OP .save file` does, and that entry also writes its line in the Command window.
  The alert wraps the sentence and has its OK button under it, in view on 1920x1080 and
  on 1366x768 (`r2_new_cp_sky130_aboff.log`, `r2b_new_cp_sky130_aboff_1366.log`).
- With the autosave off, `Create device OP .save file` answers with its older sentence
  (issue 0626), which says the same and now names the setting instead of a menu entry that
  does not exist.

**When there is no autosave file to read**, measured (`tests/headless/` rows X1, X2, X4 and
`/home/analog/gbs15/R4/U/P3.tcl`):

| case | autosave file of this session | the command |
|---|---|---|
| the autosave switched off (`set autosave_backup 0`), then the edit | none is written | refuses |
| the edit made while it was off, on again by the time of the command | none | refuses |
| the sheet in a folder that cannot be written | cannot be made | refuses |
| an untitled sheet | `untitled~.sch` in the start folder | walks, the edit stays |

Measured in the user's form on 2026-12-06 (`/home/analog/gbs15/R4/U/r2_new_*.log`,
`r2b_new_*.log`; before the change `r2_base_cp_sky130.log`), on `tb_charge_pump` and on
`tb_bandgap`, through each of the three doors: after the command `V4` is off the sheet, the
title has its `*`, the window is editable, `u` brings `V4` back and `U` takes it again, the
autosave file is byte for byte the one the Delete wrote, and after the next edit it holds
both edits. A sheet with no unsaved edit is walked exactly as before (band C of the suite:
same mode, same title, no autosave file, the blocks read-only during the walk).

ASE-L's own Netlist > `Recreate` and `Netlist and Run` at the top of a bench with unsaved
edits do not walk it at all (`ase::op_cards_capture`, issue 0632): the netlist is written
without the device OP save cards and the Command window says why. Left as it is (Open 1).

## Rows

`tests/headless/test_walk_keeps_unsaved_edit_1936.tcl`, in both lists of
`tests/run_regression.tcl`. Three levels in a scratch folder, four blocks under one sheet
and one under another, browse mode on, and once with it off. Each row reads the sheet, the
title and the autosave file on disk after the user's next action.

- F: the fixture, and the user's steps with no walk (the reference of the rows below).
- W: an unsaved Delete, then each door, on four blocks and on one: the sheet, the flag, the
  title, the autosave file; `p` the blocks the walk entered; `u` Undo and Redo; `s` Save;
  `e` the next edit.
- C: no unsaved edit. O: browse mode off. K: a sheet edited and then made read-only.
- I: a walk started inside a block made editable, with an edit there.
- X: the three refusals. Y: an error raised inside a block. G: a descend refused without
  moving. H: the pair itself.

The rows of `test_op_save_walk_keeps_mode_1926` that held the older behaviour (M1, M2, and
in bands B and P the rows on an unsaved edit with their Save rows) are rows of this cure
now; they still read the autosave file from the disk. The tip of the day
`walk-keeps-unsaved-edit` is new.

## Limits

- **The autosave file is written again during the walk, with the bytes it held.** A way
  back that reads a sheet from its autosave file writes that file from what it read
  (`load_backup_as()`, then `set_modify(1)`). That is the engine's own step, the one the
  user's way back up takes and the one such a walk has always taken with browse mode off.
  No line of this change writes or removes the file; the rows compare its bytes.
- **An edit made with the autosave off, after an earlier edit of the same sheet was
  written, with the autosave on again when the command runs.** The autosave file is this
  session's and holds the earlier edit only, so the walk is not refused and the later edit
  leaves the sheet (`/home/analog/gbs15/R4/U/P3.tcl`, lines L1 and L2). The next edit made
  with the autosave on brings the file up to date; nothing tells the two states apart from
  outside the engine (Open 2).
- On a sheet with NO unsaved edit the limit of issue 1926 stands: the quiet way back reads
  the wires as the saved file holds them, where an ordinary load would tidy them. A sheet
  with unsaved edits is read from its autosave file, which holds the wires exactly as the
  window had them (37 wires on `tb_charge_pump` before the walk and after it; the saved
  file read 30 on the unrepaired code).
- While `traversal` builds its window, browse mode is off for the length of one screen
  update at its end.
- A walk started inside a block does not touch the sheets above it, with or without edits
  there.

## Open

For the user to decide.

1. **Should ASE-L collect the device OP save cards on a bench with unsaved edits?** The
   walk now keeps such edits, so the refusal of issue 0632 could go (also Open 4 of issue
   1935).
2. **The limit on an edit made with the autosave off.** Closing it needs the engine to say
   whether the autosave file is as new as the sheet.
3. **The alert of the two PDK menu entries.** These entries did not catch an error of
   their walk before. They now show it in the alert the neighbouring entry uses and write
   it in the Command window. The other way is the Command window alone.
