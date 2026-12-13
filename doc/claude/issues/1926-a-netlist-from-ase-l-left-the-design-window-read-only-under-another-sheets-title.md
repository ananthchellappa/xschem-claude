# 1926 — A netlist from ASE-L left the design window read-only, under another sheet's title

**STAMP:** `v1 claim=fixed tree=cd35ea035 stamped=2026-12-06 fix=taken open=0`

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

A quiet walk on a sheet with unsaved edits also dropped the `*` from the title, and with two
or more blocks under the sheet the edit left the window. Both were OLDER than this batch
and were not changed by this issue; issue 1936 cured them (see Open).

## Why

With "Save device OP parameters" on, which is the default, ASE-L collects the devices after
each netlist: `op_annot::save_cards` goes down into every block and back, without a redraw
(`xschem descend <n> 2`, then `xschem go_back 2`). In this workarea a descend opens a block
read-only (`descend_readonly`, set by `src/cadence_style_rc`) and writes the block's name
into the title. The quiet way back keeps the mode of the block it left and writes no title.
It also reads the sheet's unsaved edits again while the window is still in the block's
mode, and a read-only window is never flagged as modified (`set_modify()`): that is why
the `*` was dropped (older; cured by issue 1936).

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

**The mode and the title, and nothing else, as this issue left it.** For a sheet with
unsaved edits the modified flag and the autosave file were what the walk left them. The
pair gave the flag back as first built, and that was taken out again in the close pass
(Open 3 says why). Issue 1936 then cured the cause: on such a sheet the pair now keeps the
edits on the sheet, flagged, through the walk.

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
- M: unsaved edits, autosave on, one block: the window is editable, the edits are on the
  sheet and the `*` stays (a row of issue 1936 now; it held the older behaviour before).
- B: an unsaved edit and the autosave file, read from the disk, across each of the four
  bracketed walks, with two blocks under the sheet and with one: the edit on the sheet,
  the `*`, the autosave file byte for byte the file before the walk, and the user's next
  Save writing the edit (rows of issue 1936 now; they held the older behaviour before).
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
- **The same limit in its other direction, and what a click shows** (added on 2026-12-13;
  papers only, nothing is cured: it is the limit of the bullet above, and the user's choice
  of 2026-12-06 stands). Measured by the look of the twelfth round's second batch on
  2026-12-12 (`/home/analog/gbs15/driver/look13_LB.md`, thing 1), on the code of that batch
  and on the code before it: the bench `tb_bandgap` in a scratch workarea with a copy of the
  user's settings, off screen at 1920x1080, the user's start line with `--norecent`, Tools >
  `Launch ASE-L`, Session > `Load State`, `ngspice_state1`; `Save device OP parameters` on,
  which is the default; no unsaved edit on the bench.
  - **No wire is cut.** With that setting on, ASE-L's netlist is followed by the walk into the
    blocks that makes the devices' `.save` cards, and on each way back up the walk reads the
    bench again from its file, by the quiet load. The quiet load leaves out the tidying that
    every ordinary load makes when `autotrim_wires` is on: two wires that meet end to end
    with no pin there are joined, and a wire that runs through a device pin is split at the
    pin. After the walk the window holds the wires as the FILE holds them.
  - **So it goes both ways.** Two wires of the file that the ordinary load had joined are two
    again (this bench: 11 wires as loaded, 12 after). And a wire of the file that the ordinary
    load had split at a device pin is ONE again (measured there: `200,-260,240,-260` and
    `240,-260,280,-260` before, `200,-260,280,-260` after). Loaded once each by the ordinary
    load, 36 of the 48 schematics of that workarea's `sky130_tests_ase` library held other
    wires in the window than in their file (17 fewer, 19 more); 13 of the 36 have a block on
    the sheet, which the walk needs to leave the sheet at all.
  - **The click.** The vertical wire between the label `VCC` and the source `V2` clicked
    (sheet 650,-370): the whole wire from the label to the source is selected. Then, in the
    ASE-L window, Simulation > `Netlist` > `Recreate` (Simulation > `Netlist and Run` and the
    run key on the design do the same and also run the simulator). Nothing is selected any
    more. The same place clicked again: only the upper piece is selected (650,-400 to
    650,-340). The title has no `*`. Shown in 11 of 11 fresh starts.
  - **What is untouched**: the file on disk (same bytes, same time), the netlist, the title,
    the undo list (`u` and `U` right after it change nothing). The selection is dropped at
    the FIRST walk after a load (nothing is selected, never another object) and kept at the
    second. The next wire edit, move, copy or delete tidies the whole sheet again.
  - **Where nothing changes**: with an unsaved edit on the bench (the walk reads the autosave
    file, which holds the pieces as the window has them); with `Save device OP parameters`
    off; at the editor's own netlist.
  - The cause, by function: `go_back()` (`src/actions.c`) on the walk's way up calls
    `load_schematic()` (`src/save.c`) without the reset of the undo list, and
    `load_schematic()` tidies the wires (`maintain_wire_segments()`) only with that reset;
    `selection_unpark()` (`src/spice_netlist.c`) gives no selection back when the object
    counts differ. The cure that was not chosen: tidy the wires once when that walk is back;
    the selection would then stay. Written down in `doc/claude/WIRING.md`, section 1.5.
- The title is written once, when the walk ends. While the walk runs nothing is drawn.
- The second reader's finding 3 (an error raised inside `sky130_sch_expand` left the window
  one level down on the block, read-only, with drawing off; and a descend that refused
  without moving was answered with a step up) is cured by issue 1936 for the PDK walks and
  `traversal`.
- **OLDER than this batch, not changed** (the second reader's finding 4): after a netlist
  asked from inside an edited block, Undo no longer undoes the block's edit. It is a limit
  of issue 1935 now (its Limits and its Open 3).

## Open

Nothing is left open here. The three items this issue carried were answered by the user on
the afternoon of 2026-12-06 and are settled in their own issues:

1. ASE-L's climb handed the bench back read-only after a `Recreate` from inside a block:
   cured by issue 1935 (the climb is the ordinary one, `xschem go_back 0`).
2. A netlist asked from ASE-L from inside a block, with unsaved edits on the sheet above,
   was made from the saved sheet and the edit left the window: cured by issue 1935.
3. A quiet walk on a sheet with unsaved edits dropped the `*`, and with two or more blocks
   the edit left the window: cured by issue 1936. What was tried here and taken out (the
   pair gave the modified flag back, which with two blocks put the saved sheet over the
   edit, or let the next Save remove the autosave file) is the reason issue 1936 keeps the
   edits on the sheet through the walk instead of setting a flag after it.
