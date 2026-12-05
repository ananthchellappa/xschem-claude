# 1914 — The memory undo engine loses the sheet's header text on undo and on a hierarchy walk

**STAMP:** `v1 claim=fixed tree=2812f3cfe stamped=2026-12-05 fix=taken open=2`

Found by the verifier of crew B of the batch of 2026-12-04 (issue 1909, Find in design):
the promise of `xschem hier_instances`, "after the command the window is as it was", was
false in one word on the memory undo engine. Minted by the driver. The user's words that
brought it are those of issue 1909; the rule that made it a blocker is the batch's: a
command that only reads must not change the sheet.

## The defect

A schematic file carries a header text in its `v` record, after the version: the licence
lines (`xctx->header_text`, `xschem get header_text`). A save writes it back.

With `undo_type memory`, each of these emptied it, and the next save wrote the file
without its licence lines:

- one plain `xschem undo` (and the redo did not bring it back);
- `xschem list_hierarchy`, and a netlist, which bring the sheet back from an undo slot at
  their end;
- `xschem hier_instances` (issue 1909), for the same reason.

The disk engine never had it: its slot is a whole schematic file, written by
`write_xschem_file()` with the header in it and read back by `read_xschem_file()`. The
memory engine's slot (`Undo_slot`) held the six property strings of the sheet and its
objects, and no header; `mem_restore_slot()` starts with `clear_drawing()`, which frees
`xctx->header_text`, and nothing set it again.

Measured on the base build (`7f86348f4`): header text of the fixture present after the
load, empty after one undo; the file saved afterwards has a bare `v` record.

## What is built

The root, not the callers: `Undo_slot` has a field `hptr` (`src/xschem.h`);
`mem_serialize_slot()` copies the header text into it and `mem_restore_slot()` gives it
back after `clear_drawing()` (`src/in_memory_undo.c`). `mem_snapshot_free()` and
`mem_delete_undo()` free it. Every user of those two functions gets it: the undo stack
(`mem_push_undo()`, `mem_pop_undo()`), and the standalone snapshots the fluid-editing
gestures take and restore (`fluid_reroute_restore()` and the trial snapshots of
`src/move.c`). By reading, those lost the header the same way on a restore; that was not
measured.

## Rows

`tests/headless/test_mem_undo_header_1914.tcl`, registered in both lists of
`tests/run_regression.tcl`. Band M on the memory engine, band D the same rows on the disk
engine (which never had the defect, so a row that fails on both is a wrong row):

- U: after one undo; after undo and redo; after undo, redo, undo.
- S: the file saved after that carries its licence lines, and the edit.
- W: after `xschem list_hierarchy`, after `xschem netlist`, after `xschem hier_instances`,
  each followed by a save that writes the licence lines.
- N: a sheet with no header text gets none.
- E: a header text changed between two edits: undo and redo carry it through the history,
  the memory engine exactly as the disk engine.

Row "P memory the header text of the sheet (its licence lines)" of
`tests/headless/test_ase_find_var_1909.tcl` reads it after `xschem hier_instances`, with
the sheet's text beside it.

Seen red: the U, S and W rows of band M and row E on the base build, and again, with the
`hier_instances` row and the row of the Find suite, in the crew's throwaway copy with the
restoring line of `mem_restore_slot()` taken out.

## Limits

- The header text follows the undo history now, on both engines alike: an undo that goes
  back past a change of the header (`xschem set header_text`) brings the older header
  back, as the disk engine always did.

## Open

1. No row drives a fluid-editing gesture (a drag that reroutes and is restored) and reads
   the header text afterwards; the cure reaches it through the same two functions.
2. The other six strings of a memory undo slot (`gptr` to `eptr`) are freed nowhere when
   the undo stack is deleted; only the new one is. The loss the batch's fix agent
   reported from valgrind (in `mem_serialize_slot()`) may be those; it is left to the
   driver and was not looked into here.

## The user's ruling of 2026-12-05

Entered on the rulings page (https://claude.ai/artifact/AG2pnXSP6Mm7duD1yeTiap): "The header text and undo, memory undo engine only", confirmed as built.
