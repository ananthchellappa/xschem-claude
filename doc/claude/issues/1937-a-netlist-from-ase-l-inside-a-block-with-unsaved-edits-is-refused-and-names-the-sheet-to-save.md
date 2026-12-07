# 1937 — A netlist asked from ASE-L inside a block with unsaved edits is refused, and names the sheet to save

**STAMP:** `v1 claim=fixed tree=69c1848f5 stamped=2026-12-07 fix=taken open=4`

Item B2 of the fifth round of the batch `doc/claude/left_1915_batch/`. Found by the driver's
measurement of 6 December (`/home/analog/gbs15/driver/block_edit_measured.md`); it was the
last point of the Limits of issue 1935. The user answered its card on the late evening of
2026-12-06. The receipt is `doc/claude/left_1915_batch/receipts/R5-B2-fix.md`; the probes
are in `/home/analog/gbs15/R5/B/`.

## What a user did and saw

In the Cadence-style sky130 workarea the bandgap bench (`sky130_tests_ase/tb_bandgap`) is
open, with ASE-L launched and a state loaded.

1. Click `x1`, Ctrl-x: the block opens read-only. Edit > `Make Editable`.
2. Click the capacitor `c2`, Delete. Do not save: the title shows `bandgap.sch*`.
3. In the ASE-L window: Simulation > Netlist > `Recreate`, or `Netlist and Run`.

- The netlist, and with `Netlist and Run` the simulation, still held `c2`: a netlist of the
  design reads every block from its saved file.
- Nothing said so: no dialog, `Status: Ready`, and the Command window reported the netlist
  as written.
- The editor's own Netlist button from that sheet netlists the sheet shown, edit included,
  so a designer expects the edit to count.

The same from one level further down, with the edited block between the sheet shown and
the bench.

## The user's choice

"Refuse while a block on the way holds unsaved edits, and name File > Save. Asked from
inside a block that has unsaved edits, or with such a block between it and the bench, the
netlist is refused before anything moves, with a sentence that names the sheet and File >
Save, as the two refusals of this round do."

## What it does now

`ase::block_edits_refusal` (`src/ase.tcl`) answers the sentence to refuse with, or nothing.
It only reads: the sheet shown is asked whether it is flagged (`xschem get modified`: the
edits need not be in any file), a sheet between it and the design is asked of the engine
(`xschem get unsaved_levels`, the answer issue 1935 added). `ase::netlist` asks it before
its trip up to the design, so nothing moves: no trip, no autosave file written or
rewritten, the window, its title and Undo as they were, no netlist file touched.

The five sentences, as the product prints them (one wording since the second pass: each
says what is below the design is read from its saved file, and each ends "press this
again"). Sentence 1 is copied from the bandgap bench in the user's form
(`/home/analog/gbs15/R5/B/v2/runs/V_p2.log`); sentences 2 to 5 from the suite's log, on
its fixture, where the block's sheet is `blk.sch`:

1. The sheet shown holds the edits:

   > ase: 'bandgap.sch' has unsaved edits. A netlist of the design reads everything below the
   > design from its saved file, so the netlist and the simulation would be without these
   > edits. Save this sheet first (File > Save), then press this again. Nothing was changed.

2. A sheet between the one shown and the design holds them:

   > ase: 'blk.sch', a sheet between this one and the design, has unsaved edits. A netlist of
   > the design reads everything below the design from its saved file, so the netlist and the
   > simulation would be without these edits. Go up to that sheet and save it (File > Save),
   > then press this again. Nothing was changed.

3. The same with the autosave switched off after the edit. With the autosave off the user's
   own way up reads that sheet from its saved file, so the sentence names the setting first:

   > ase: 'blk.sch', a sheet between this one and the design, has unsaved edits, and the
   > autosave backup is off. A netlist of the design reads everything below the design from
   > its saved file, so the netlist and the simulation would be without these edits. With the
   > autosave off the way up would read that sheet from its saved file, so switch the autosave
   > on again first (type: set autosave_backup 1 in the Command window); then go up to that
   > sheet, save it (File > Save) and press this again. Nothing was changed.

4. The sheet shown holds the edits and was made read-only after them (Edit > `Make Read
   Only`). File > Save refuses a read-only sheet, so the sentence starts one step earlier:

   > ase: 'blk.sch' has unsaved edits. A netlist of the design reads everything below the
   > design from its saved file, so the netlist and the simulation would be without these
   > edits. This sheet is read-only now: make it editable (Edit > Make Editable), save it
   > (File > Save), then press this again. Nothing was changed.

5. A SYMBOL with unsaved edits, entered from the design (the second reader's L2; the first
   cut called it a sheet and a block):

   > ase: 'blk.sym' has unsaved edits. A netlist of the design reads everything below the
   > design from its saved file, so the netlist and the simulation would be without these
   > edits. Save this symbol first (File > Save), then press this again. Nothing was changed.

With several edited sheets in between, the nearest one is named: the user's way up reaches
it first, and the next press names the next.

**Every cure was followed in the user's form** (`/home/analog/gbs15/R5/B/runs/u2_*.log`, in
a copy of the workarea, with the first pass's wording of the same four cures): File > `Save` in the block and `Recreate` again writes the netlist
without `c2`; for a sheet in between, Ctrl-e brings it back with its edit and its `*`, File
> `Save`, `Recreate` writes the netlist without `c2`; with the autosave off, `set
autosave_backup 1` first and then the same; for the read-only block, Edit > `Make Editable`,
File > `Save`, `Recreate`. After the netlist that works the status is
`Status: Ready` again and the line over the status bar is taken down.

**The doors**, each driven on the bandgap bench from inside the edited block:

| door | what it says, and where |
|---|---|
| Simulation > Netlist > `Recreate` | the sentence in the Command window, `Status: Error` on red, and the sentence over the status bar (wrapped, in view on 1920x1080 and 1366x768) |
| Simulation > `Netlist and Run`, its `N&>` button, and its key on the design (Ctrl-Alt-Shift-R) | the same three since the second pass. On the first cut the session window read `Status: Error` and nothing else, and the sentence was in the Command window alone, under the other windows (the second reader's M1) |
| `Run Campaign`, clicked in the Campaign form | the sentence in the form's note, over the session window's status bar and in the Command window; asked before the form's state is committed. On the first cut the form stayed as it was, with the line of the run before |
| `Re-run Point` | as `Recreate` |
| Tools > `Export for Optimizer…` | as `Recreate`, and BEFORE the folder dialog: no folder is asked for |
| Find in design, when it has to ask the netlist | its own line, with the sentence as the reason |

The line over the status bar is taken down by the next run that starts or the next
netlist that is written; the form's note by the form's next repaint.

Not refused, on purpose:

- **An unsaved edit on the bench itself** (issue 1935): the netlist is of the bench as the
  window holds it, at the top and from inside a block that holds no edit. With edits on
  the bench AND in the block the block is refused; after File > Save in the block the
  netlist holds both edits and the bench comes back with its own, flagged.
- **Simulation > `Run`**: it writes no netlist. Seen inside the block with `c2` deleted and
  not saved (the second reader, `/home/analog/gbs15/R5/Bv/runs/P2_after.log` S4): `Status:
  Ready` after the run, the deck that was simulated holds `c2`, and no word about the
  sheet. It simulates the netlist that is there, as it always has (Open 1).
- **Results > `Highlight Non-Converged Nodes`**: it goes up to the design and back and
  writes no netlist; the trip carries the block's edit as before (Open 2).

## Rows

`tests/headless/test_ase_netlist_refused_in_edited_block_1937.tcl`, in both lists of
`tests/run_regression.tcl`. Three levels in a scratch folder, browse mode on. Each row
reads the sentence, the sheet, the title, the autosave files on the disk (their names,
sizes and times) and the netlist file after the user's next action.

- F: the fixture; nothing to refuse at the design.
- S1: the block shown edited: refused, nothing moved; the title; Undo and Redo after it.
  S2: File > Save followed. S3: a sheet in between, and its cure. S4: the same with the
  autosave off, with the control (the way up alone loses the edit) and its cure. S5: edits
  in the block and on the bench. S6: a block edited and then made read-only, and its cure.
- K1: an edit on the bench itself is not refused. K2: no edit anywhere. K3: the trip
  itself from an edited block.
- D1: Find in design's netlist. D2: Export for Optimizer asks before its folder dialog.
- Y1: a symbol with unsaved edits, in a symbol's words. W1: every sentence read by the
  rows says "press this again".
- M1, M2 (with a display, at the screen size the arm runs on; run at 1920x1080 and at
  1366x768): the sentence over the session window's status bar at `Netlist and Run`; there
  and in the Campaign form's note at `Run Campaign`, with the form's button still on screen.

On both arms the rows ask `ase::netlist` itself (the second reader's L3).

The suite's header names which rows are red without the change. The tip of the day
`ase-netlist-refused-in-edited-block` is new.

## Limits

- **A block with unsaved edits that is NOT on the way** (open in another tab or window):
  not refused and nothing is said. Measured in the user's form
  (`/home/analog/gbs15/R5/B/runs/n1_othertab.log`): the netlist is written and holds the
  saved block; the other tab keeps its edit, its `*` and its autosave file, untouched to
  the time it was written (Open 3).
- **File > Save on a sheet that is read-only and has unsaved edits** raises `xschem save:
  schematic is read-only (use 'saveas' to write a copy)` (older, the editor's). That is why
  sentence 4 names Edit > `Make Editable` first.
- **An edit made in a sheet in between while the autosave was off** is gone at the user's
  own descend out of that sheet, before any netlist is asked (the engine's; issue 1935,
  Limits). Nothing is left to refuse for.
- The sentence says "press this again" also where the door was a key or Find in design.
- A symbol is refused only when it is flagged as edited; the rows flag it by command, no
  drawing step was made in it.
- Without a window (a script, `--nogui`) `ase::netlist` loads the design over the buffer,
  as before; the refusal is in the arm a window takes.

## Open

For the user to decide.

1. **Simulation > `Run` from inside an edited block** simulates the netlist written last
   and says nothing about edits made since, in a block or on the bench: `Status: Ready`,
   the deck holds the device that was deleted on the sheet. It is one menu entry below the
   refused one. Left as it is: it writes no netlist, and hand edits of the netlist are what
   the entry is for. The other ways: a line in the Command window and over the status bar
   that the sheet has unsaved edits the netlist does not hold; or a refusal.
2. **Results > `Highlight Non-Converged Nodes` from inside an edited block.** Not refused:
   it lights the nodes on the bench and comes back with the block's edit, and the block's
   Undo is empty afterwards (issue 1935, Open 3). The other way: refuse it like a netlist.
3. **A block with unsaved edits in another tab or window.** The netlist reads the saved
   block and says nothing. The other way: a line in the Command window that names the
   sheet, or a refusal.
4. **A symbol with unsaved edits is refused like a block**, in its own words. The other
   way: let the netlist go ahead when only a symbol's drawing changed.
