# 1953 — The OP values stay on at the way back up to a bench with unsaved edits

**STAMP:** `v1 claim=fixed tree=0104ce013 stamped=2026-12-07 fix=taken open=1`

The card `op-values-off-cure` of the decision page of the batch `doc/claude/left_1915_batch/`,
answered by the user on the morning of 2026-12-07 with `check`, built in the batch's sixth
round. It settles the limit that issue 1935 wrote down. Receipt:
`doc/claude/left_1915_batch/receipts/R6-O-fix.md`. Suite:
`tests/headless/test_op_values_stay_on_way_up_1953.tcl`.

## What a user did and saw

On a test bench, after a run, with Results > Annotate > `Operating Point info` ticked in
ASE-L (or the key `6` on the schematic), the branch currents show under the sources. One
device deleted and not saved, Ctrl-x into a block, Ctrl-e: back on the bench the currents
were gone and the entry was unticked. Nothing was said. Ticking it again brought them back,
and the next way back up switched them off again. With `DC Node Voltages` ticked as well,
both went off. Without the unsaved edit they stayed.

## Why

The switch belongs to the design it was set for: `annot_show_set()` notes the window's top
sheet, and `annot_show_check_root()`, which runs at the end of every load, clears the switch
when the top sheet is another one (issue 0688: another design opened in the window). The way
back up to a sheet with unsaved edits, `go_back()`, reads that sheet from its autosave file
through `load_backup_as()`, which loads it under the autosave file's own name (`<cell>~.sch`)
and gives the sheet its name back afterwards. When the sheet read back is the top sheet, the
check ran in between, took the top sheet's own autosave file for another design, and cleared
the switch.

## What it does now

`annot_show_check_root()` knows the autosave file of the sheet the switch was set for, for the
length of the load in which `load_backup_as()` reads that sheet back (`annot_show_backup_load()`
brackets it). It builds a name and compares it; it reads and writes no file.

- After Ctrl-x and Ctrl-e on a bench with unsaved edits the values are on the sheet and the
  entry is ticked, at every way back up, with one tick or with both.
- `xschem load_backup`, the step ASE-L and the walks into the blocks use to read a sheet
  back, keeps the switch the same way.
- Opening another design in the window still switches the values off. So does the autosave
  file of another design, and so does the bench's own autosave file (`<cell>~.sch`) opened over
  the window by hand: it is another file in the window. Measured on the bandgap bench: the
  switch reads off, ASE-L's `Operating Point info` reads not ticked, and the picture is the
  picture of that sheet with the values switched off, pixel for pixel; the bench opened again
  from there comes up with the values off. That is what it did before this issue.
- Simulation > Graphs > `Create device OP .save file` and SKY130 > `Create FET .save file`
  on a bench with unsaved edits keep the values on. They did so already since issue 1938
  (the walk gives the switch back when it ends); both were driven again with this change.

Measured on the bandgap bench as the user starts it, off screen, entries called by their
labels and keys generated: the sheet's area of the picture after the Delete and of the picture
back on the bench after Ctrl-x and Ctrl-e are the same pixel for pixel, values included.

## Limits

- **Values of the run before an edit stay on the sheet, and nothing marks them as old.** After
  Netlist and Run and the tick, delete a source (not saved): the sheet goes on showing the
  currents of the run that still had that source. That was so before this issue and is so
  now, for as long as you stay on the sheet. What changed: before, your next Ctrl-x and Ctrl-e
  took those values away (by the mistake this issue cures); now they stay across every trip,
  until the next Netlist and Run draws the new ones. On the bandgap bench the deleted source
  moved one current from `-991.9a` to `-1.817p`, so the old figures can be wrong for the sheet
  you see.
- A switch set in the settings file (`set annot_show 1`) is never noted against a sheet and
  was never cleared; nothing changes for it.
- `Operating Point info` is one tick for all tabs of a window (older; the second reader's
  report has the steps).

## Open

1. **Old values after an edit.** Built: they stay on the sheet across a trip down and up, as
   they already stayed while you did not leave the sheet; nothing marks them. The
   alternatives: mark them as belonging to the run before the edit, or clear them when the
   sheet was edited after the run.
