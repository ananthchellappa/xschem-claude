# 2199 — A saved result under a folder with a capital letter showed no device numbers on Annotate

**STAMP:** `v1 claim=fixed tree=503fe897f stamped=2026-12-12 fix=taken open=1`

Found by the second reader of item X, part 2, of the second batch of the twelfth round
(`doc/claude/left_1915_batch/`), while reading a row of the saved-results suite that
passed on an error. The receipt is `doc/claude/left_1915_batch/receipts/R12-X-fix.md`
(its `## Part 2, repair pass`).

## What the designer sees

A corner is simulated and kept with Results > `Save...` under the name `TT_27C`. Later
it is picked with Results > `Select...` and annotated. The node voltages come onto the
sheet. The device numbers (the drain current, the transconductance, the saturation
voltage, the region) stay blank, and no sentence says why.

The same happens with a name spelled small when the library or the cell of the design
has a capital letter, since a saved result lives in `<base>/<library>/<cell>/<name>`.
With a name, a library and a cell all spelled small the numbers were there.

It needs a run that left an operating-point dump: one made in a run folder with no
capital in its path. A run folder WITH a capital is another matter and is not at fault:
there the product does not ask for the dump at all (`ase::op_dump_reachable_dir`; row X5
of `tests/headless/test_op_dump_altshow.tcl`) and asks for the device numbers in the raw
file instead.

## Cause

The simulator folds the whole path of the dump it writes to lower case, so the product
hands it that spelling (`op_annot::opdump_path`) and looks for it first. A saved result
keeps its copy of the dump under the raw file's own spelling, capitals kept
(`ase::saved_artifacts`), and `op_annot::opdump_find` finds it there: the lowercased
spelling first, then the one beside the raw. `op_annot::opdump_merge` handed the path it
had just found to `op_annot::opdump_read`, and the reader's first line folded it to
lower case again: a path at which no file is. The merge answered an error, and the door
Annotate publishes through (`op_annot::opdump_autofill`, called from `xschem update_op`)
takes any answer of the merge for "nothing to add". Hence the silence.

## Cure

`op_annot::opdump_read` reads the path it is GIVEN where a file is there, and only where
none is the lowercased spelling, as before. Nothing else on the dump's road is changed:
the simulator is still handed the lowercased path, and a run folder with a capital still
takes the per-device shape.

## Rows

`tests/headless/test_ase_saved_results_1705.tcl`, groups SVR14 and SVR51, on both arms. The fixture
now plants a dump the reader can read (two device blocks; proc `opdump_body`), and the
rows compare what the merge READ (devices, parameters, one device number; proc
`svr_merge_counts`), so the merge's error is a red and not a pass:

* a saved result NAMED with a capital (`TT_27C`): the dump is read;
* a saved result with a small name under a LIBRARY folder with a capital: the same;
* the raw of `TT_27C` loaded and published with `xschem update_op`, no merge called by
  hand (proc `svr_autofill_id`): the device number of the dump is in the database;
* a saved result whose whole path is lower case: read as before;
* group SVR51, Annotate itself: `TT_27C` is made the session's picked result
  (`ase::result_sel_note`, what Results > `Select...` records) and Annotate's loader
  (`ase::ui::annot_ensure_loaded`) attaches its raw with nothing of the annotate half
  stood in: the database holds the node voltage AND the device numbers of the dump.

Seen red: with the reader's first line as it was, the first three fail (the first two on
the sentence `no operating-point dump at` followed by the lowercased path, the third on
a blank where the number belongs), the fourth passes, and the Annotate row shows what
the designer saw: the raw attached, the node voltage there, the device numbers blank.

The row that stood there before accepted either an error or a merge that was not stale,
so it could not tell the fault from the cure.

No tip-of-the-day question goes with this: nothing the designer does is new.

## Open

1. No row clicks Results > `Select...` and Annotate in the ASE-L window and reads the
   device numbers off the sheet. The Annotate row calls what those two menu entries
   call and stops at the database the sheet is painted from.
