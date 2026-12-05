# 1913 — A hierarchy walk forgets when the file was read, and a save then overwrites another writer's work

**STAMP:** `v1 claim=fixed tree=2812f3cfe stamped=2026-12-05 fix=taken open=2`

Found by crew B of the batch of 2026-12-04 (issue 1909, Find in design) while measuring
what `xschem list_hierarchy` leaves on a window; minted by the driver. The user's words
that brought it: "Xschem will descend to necessary level and select the element containing
this variable", which made the batch read the hierarchy in the user's window, and the
promise that the window is as it was afterwards.

## The defect

The editor remembers when it read the sheet's file (`xctx->time_last_modify`). A save
compares that with the file's time on disk and, when they differ, asks "Schematic file ...
Has been changed since opening. Save anyway?" (`save_schematic()`); `xschem check_symbols`
compares it with the symbols' files.

Every walk of the hierarchy loads the sheets under the one shown with `load_schematic()`
and `reset_undo` 0, and that call sets the time to 0 ("undefined") for a sheet that is not
the window's own. The walks brought the sheet back at their end and never the time. So
after `xschem list_hierarchy` (and the hierarchical PDF print, the same walk) and after a
netlist in any of the five formats:

- a save over a file that another writer (another session, a script, a version control
  checkout) had changed in the meantime asked nothing and overwrote that writer's work;
- `xschem check_symbols` called every symbol "newer than schematic".

A netlist is the most common command there is, so the question was in practice never
asked after the first netlist of a window.

Measured on the base build (`7f86348f4`) by the suite below: after each of the six walks,
on both undo engines, `xschem check_symbols` gives 2 warnings on a fixture that had none,
and a save over a file given one more resistor by another writer asks 0 times and loses the
resistor.

## What is built

The time is saved beside `save_prev_mod` and put back where `prev_set_modify` is put
back, in `hier_psprint()` and `global_spice_netlist()` (`src/spice_netlist.c`),
`global_spectre_netlist()`, `global_verilog_netlist()`, `global_vhdl_netlist()` and
`global_tedax_netlist()`. `hier_instances()` (issue 1909) did it already. The cure is the
one the batch's verifier tried in its throwaway copy.

## Rows

`tests/headless/test_walk_keeps_file_time_1913.tcl`, registered in both lists of
`tests/run_regression.tcl`. For `xschem list_hierarchy` and a netlist of each of the five
formats, on the disk and the memory undo engine:

- K: after the walk `xschem check_symbols` gives no warning.
- Q: another writer adds a resistor to the file; the user edits and saves; the editor
  asks, once, and on Cancel the other writer's resistor is still in the file and the
  user's edit is not.
- C: with nobody else writing, the save asks nothing and writes the edit.
- W: each walk of the table reads the block under the top sheet, so each one loads a
  second sheet.

Seen red: K and Q for all six walks on both engines on the base build, and again in the
crew's throwaway copy with the six restoring lines taken out. The two control rows of
band P of `tests/headless/test_ase_find_var_1909.tcl`, which asserted this defect of
`xschem list_hierarchy`, now assert that it is gone; the rows "the time the file was read
at" of that suite's band X read it after ASE-L's Find has asked the netlist.

## Limits

- The save's question is the editor's own and is unchanged: it compares two times, so a
  file rewritten within the same second as it was read is not noticed.

## Open

1. The hierarchical PDF print (`xschem hier_psprint`) rides `hier_psprint()` and is cured
   with it, but no row prints a PDF and then saves.
2. Other callers of `load_schematic()` with `reset_undo` 0 outside these six functions
   were not searched for.

## The user's ruling of 2026-12-05

Entered on the rulings page (https://claude.ai/artifact/AG2pnXSP6Mm7duD1yeTiap): "Save after a netlist asks again about a changed file", confirmed as built.
