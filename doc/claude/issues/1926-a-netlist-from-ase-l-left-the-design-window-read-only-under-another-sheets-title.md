# 1926 — A netlist from ASE-L left the design window read-only, under another sheet's title

**STAMP:** `v1 claim=fixed tree=cd35ea035 stamped=2026-12-06 fix=taken open=3`

Item O of the third round of the batch `doc/claude/left_1915_batch/`. The cause was found by
an investigation that changed nothing, `/home/analog/gbs15/driver/M3_first_netlist_readonly.md`
(probes in `/home/analog/gbs15/LOOK/cause/` and `/home/analog/gbs15/LOOK/cmp/`). The user
answered its card on 2026-12-06. The receipt is `doc/claude/left_1915_batch/receipts/O-fix.md`;
the probes of this item are in `/home/analog/gbs15/R3/O/`. A second reader went through it
(`/home/analog/gbs15/driver/verify_O.md`, probes in `/home/analog/gbs15/R3/Ov/`); the close
pass after that reading is in the receipt and its probes are in `/home/analog/gbs15/R3/O/close/`.

## What a user did and saw

In the Cadence-style sky130 workarea the bandgap bench (`sky130_tests_ase/tb_bandgap`) is
opened with `./sky130A/run.sh` and is editable. Tools > `Launch ASE-L`, then Simulation >
Netlist > `Recreate` (or `Netlist and Run`). After it:

- the design window is read-only, and nothing in the Command window says so;
- Delete answers `View is Read Only. Use Edit > Make Editable to enable editing.`;
- the title bar reads `not.sch (read-only)` while the window shows the bench, until a run
  has ended and plotted, or until Edit > `Make Editable`;
- after Edit > `Make Editable` the next netlist from ASE-L makes it read-only again.

A quiet walk on a sheet with unsaved edits also drops the `*` from the title, and with two
or more blocks under the sheet the edit leaves the window. Both are OLDER than this batch
and are NOT changed by this issue: see Open 3.

## Why

With "Save device OP parameters" on, which is the default, ASE-L collects the devices after
each netlist: `op_annot::save_cards` goes down into every block and back, without a redraw
(`xschem descend <n> 2`, then `xschem go_back 2`). In this workarea a descend opens a block
read-only (`descend_readonly`, set by `src/cadence_style_rc`) and writes the block's name
into the title. The quiet way back keeps the mode of the block it left and writes no title.
It also reads the sheet's unsaved edits again while the window is still in the block's
mode, and a read-only window is never flagged as modified (`set_modify()`): that is why
the `*` is dropped (Open 3; older, not changed here).

The editor's own netlist, the changelog and the hierarchical print do not walk this way,
and with the OP saving switched off ASE-L does not either.

## The user's choice

Of three options on the card the user chose the first: "The OP saving puts back the mode
and the title it found. A change in that walk alone: after it the window is as editable as
before, and its title names the sheet it shows. The first netlist after a load can still
drop the selection on such a sheet." Not chosen: curing it in the editor for every quiet
walk. So `descend_schematic()`, `go_back()` and the load of a sheet are as they were. No C
was changed.

## What it does now

A pair of procs in `src/xschem.tcl`:

- `quiet_walk_keep` reads, before anything moves: the window, the level, the sheet and its
  read-only mode.
- `quiet_walk_back`, once the walk has climbed back, on every way out of it:
  - the window shows the sheet the walk left from: the mode goes back as found. A window
    that was read-only stays read-only. `xschem set readonly` writes the title, which then
    names this sheet;
  - the walk left the window on another sheet (a climb that did not move): that sheet
    keeps the mode its own descend gave it, and its title is written again, so that it
    names the sheet shown and not the last block walked;
  - another window is current (the walk's own was closed meanwhile): nothing is touched.

`op_annot::save_cards` keeps before its netlist and its first descend, and its unconditional
restore (`op_annot::_restore`) gives back after the climb. That restore runs on every way
out: the walk ends, an error is raised inside a block, a block's schematic is missing, a
descend refuses, the climb does not move.

After a netlist from ASE-L the bench is as editable as before, its title is the one it
had and Delete works. Measured in the user's form on 2026-12-06
(`/home/analog/gbs15/R3/O/fix2.log`; before the change `red1.log`; that run still had the
give-back of the flag, which changes none of these three).

**The mode and the title, and nothing else.** For a sheet with unsaved edits the modified
flag and the autosave file are exactly what the walk leaves them, as before this batch,
with one block under the sheet and with more. The pair gave the flag back as first built,
and that was taken out again in the close pass (Open 3 says why).

## Siblings cured with the same pair

The card told the user that the other quiet walks "were not probed and stay as they are".
They were probed in the workarea's form (`/home/analog/gbs15/R3/O/fix1.log`, before these
were touched). Three showed the same defect and each is now bracketed with the same pair,
at its own call site and with nothing else changed:

| walk | how a user reaches it | what it showed |
|---|---|---|
| `sky130_sch_expand` (`sky130A/sky130_procs.tcl`) | SKY130 > `Create FET .save file` | read-only, title `not.sch (read-only)` |
| `sg13g2_sch_expand` (`ihp-sg13g2/sg13g2_procs.tcl`) | the IHP workarea's `.save` file commands | the same code; read-only on the fixture |
| `traversal` (`src/xschem.tcl`) | typed at the command prompt | read-only |

`op_annot::write_save_file` (Simulation > Graphs > `Create device OP .save file`) is the
same walk as the OP saving and is cured by it.

## Rows

`tests/headless/test_op_save_walk_keeps_mode_1926.tcl`, in both lists of
`tests/run_regression.tcl`. The fixture is three levels deep in a scratch folder, with
`descend_readonly` on. Each row reads the window after the walk and after the user's next
Delete and Undo; a title is read with `wm title` on the display arm.

- F: the fixture (the user's own descend and way back; the walk reaches the lowest level).
- W: from an editable window, on every way out of the walk.
- R: a window that was read-only before; a walk from a lower sheet, read-only by the
  descend or made editable by hand; browse mode off.
- H: the guards of the pair.
- M: unsaved edits, autosave on, one block: the window is editable and the edits are on
  the sheet; the `*` is gone, which is the older behaviour, held and named as such.
- B (close pass): an unsaved edit and the autosave file, read from the disk, across each
  of the four bracketed walks. Two blocks under the sheet: the autosave file is byte for
  byte the file before the walk, and the user's next Save does not remove it. One block:
  the edit on the sheet, no `*`, the autosave file with the edit (older behaviour).
- A: ASE-L's Netlist > `Recreate`, option on and off; the tip of the day
  `ase-design-window-readonly` and its sentence on this road.
- S, P: the sibling walks.
- L: the limit below.

The suite's header names which rows carry the repair and which are guards (green with the
whole change absent).

The tip of the day `ase-design-window-readonly` said "A design that was already open is
raised as it is, editable if you were editing it." It now adds "A netlist from ASE-L leaves
it as it was.", and its proof names the pair.

## Limits

- **The first netlist after a load, on a sheet whose wires an ordinary load joins** (the
  user's choice). The bench file holds two wires that meet end to end; every ordinary load
  joins them. The quiet way back reads the sheet again without that tidying. Measured on
  2026-12-06 with the change in place (`/home/analog/gbs15/R3/O/fix2.log`, steps U1 to U3):
  the window held 11 wires before the first `Recreate` and 12 after it, and the two
  selected objects were not selected after it; the second `Recreate` kept the selection.
  Row L of the suite holds the mode and the title on such a sheet and prints the two wire
  counts.
- The title is written once, when the walk ends. While the walk runs nothing is drawn.
- **OLDER than this batch, not changed here** (the second reader's finding 3, probe
  `/home/analog/gbs15/R3/Ov/B2.tcl`, row Bh): an error raised inside `sky130_sch_expand`
  leaves the window one level down on the block, read-only, with drawing off (`no_draw=1`).
  The pair is not reached on that path, so the mode is not given back either. Read by the
  reader, not run: `sky130_hier_sch_expand` answers a descend that returned 0 with
  `xschem go_back 2`; when the descend refused without moving, that climbs one level too
  many. `sg13g2_sch_expand` is the same code.
- **OLDER than this batch, not changed here** (the second reader's finding 4,
  `/home/analog/gbs15/R3/Ov/UE_new_editblock.log` and `UE_cand_editblock.log`, step E3b):
  after a netlist asked from inside an edited block, Undo no longer undoes the block's
  edit. Block made editable, one Delete, `Recreate`, then `u`: the instance count stays.
  The trip's descend back down resets the undo history. The same with and without the
  climb candidate of Open 1.

## Open

All three are for the user to decide, on cards. Open 2 and Open 3 are OLDER than this
batch and are not changed here.

1. **ASE-L's climb still hands the bench back read-only after a `Recreate` from inside a
   block** (`ase::with_design_current`, which goes up with `ase::hier_ascend_to` and comes
   back down with `ase::hier_redescend`). The bench is editable; descend into a block;
   Simulation > Netlist > `Recreate`; go back up: the bench is read-only, and its title
   says so (`/home/analog/gbs15/R3/O/fix2.log`, steps U14 to U16). The cause is the same
   quiet way back. The pair cannot cure it: the mode that is lost belongs to the sheet
   ABOVE the one the trip leaves from. A one-token candidate is NOT applied:
   `xschem go_back 0` in `ase::hier_ascend_to` (`/home/analog/gbs15/R3/O/climb_candidate.patch`).
   The second reader measured it safe (section D of the reading): it cures the defect one
   and two levels down, raises no dialog with unsaved edits in the block, in the sheet
   above or in both, saves nothing and throws away nothing that the quiet form keeps. It
   writes the titles of the sheets above during the trip and runs a user's
   `load_file_postprocess` hook once more per level. It goes to the user on a card
   together with Open 2.

2. **OLDER than this batch, not changed here: a netlist asked from ASE-L from inside a
   block, with unsaved edits on the sheet above, is made from the saved sheet, and back at
   the top the edit is gone from the window** (the second reader's item E, in the user's
   form, `/home/analog/gbs15/R3/Ov/UE_new_recreate.log`, `UE_new_run.log`,
   `UE2_relaunch.log`). Steps: the start line, ASE-L, state loaded; click `V4`, Delete, no
   save (title `*`, autosave file written without `V4`); click `x1`, Ctrl-x (the
   workarea's descend): no question, block read-only; Simulation > Netlist > `Recreate`:
   no dialog; Ctrl-e.
   - The netlist's top section holds `V4`: written from the saved sheet. The same with
     `Netlist and Run`: the simulation ran the saved bench.
   - Back at the top `V4` is on the sheet again, read-only, not modified; `u` answers
     "View is Read Only".
   - The edit is only in the autosave file beside the cell. Started again with the same
     line, nothing is offered and the bench opens as saved.
   - With edits in the block too, the trip does not park: the netlist is right and both
     edits are kept. The loss needs a clean block, which browse mode makes the rule.
   - The editor's own Netlist button from inside the block does not do the same.
   Deciding code, as the reader read it: `ase::with_design_current` parks
   `autosave_backup` at 0 when the sheet it leaves from is clean, so `go_back()` reads the
   sheet above from its file; the descend back down then records no unsaved edits for
   that level, and the user's own way back reads the file too. Both lines are older than
   the batch (`d0cc42520`, 2026-09-08, and `c2b467535`, 2026-11-15).

3. **OLDER than this batch, not changed here: a quiet walk on a sheet with unsaved edits
   still drops the `*`, with one block under the sheet and with more; and with two or
   more blocks the edit leaves the window. It stays in the autosave file, which nothing
   offers** (the second reader's finding 1, its older half). Both go to the user on the
   card about the walk and unsaved edits.
   - Why the `*` goes: in browse mode the way back reads the edits from the autosave file
     while the window is still in the block's read-only mode, and a read-only window is
     never flagged modified.
   - Why the edit goes with two blocks: after the first way back the flag is down, so the
     next descend records "no unsaved edits here" and the second way back reads the saved
     file.
   - In the user's form, bench `tb_charge_pump` (four blocks at the top): click `V4`,
     Delete, no save, then SKY130 > `Create FET .save file`, or Simulation > Graphs >
     `Create device OP .save file`, or `traversal` (`/home/analog/gbs15/R3/Ov/UF1.tcl`,
     `UF1_*.log`): `V4` is on the sheet again.
   - On the fixture, value `1k` edited to `7k` (`/home/analog/gbs15/R3/Ov/B1_twoblocks.tcl`
     and band B of the suite): one block under the sheet keeps `7k` on the sheet, without
     the `*`; with two blocks the sheet shows `1k` and the autosave file holds `7k`.
   - Not reachable through ASE-L's Netlist > `Recreate` or `Netlist and Run` at the
     design's level (`ase::op_cards_capture` refuses the walk on a sheet with unsaved
     edits), and not at the top of `tb_bandgap` for the edit leaving the window (one block
     there).

   What this issue changes on such a sheet is the mode and the title only: the window is
   editable again where it was read-only. Measured on the fixture, two blocks
   (`/home/analog/gbs15/R3/O/close/save_after_noflag.out`, and rows B1s, B3s, P5s, P7s):
   the user's next Save then writes nothing and the autosave file stays. Before the batch
   the window was read-only and Save was refused.

   What was tried and taken out: the pair gave the modified flag back. As first built that
   wrote the autosave file from the sheet in the window, and with two blocks put the saved
   sheet over the edit. With the write stopped, the `*` over a sheet the walk had read
   from its saved file let the user's next Save write the saved sheet and remove the
   autosave file (`/home/analog/gbs15/R3/O/close/save_after_now.out`). A way to tell the
   two cases apart (`/home/analog/gbs15/R3/O/close/tell_candidate.patch`) was measured and
   is not taken: it leans on `xschem fluid_trace write`, a verb for the replay of test
   cases.
