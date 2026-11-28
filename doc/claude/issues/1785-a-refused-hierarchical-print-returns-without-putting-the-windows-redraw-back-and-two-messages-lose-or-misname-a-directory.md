# 1785 — a refused hierarchical print returns without putting the window's redraw back, and two messages lose or misname a directory

**STAMP:** `v1 claim=open tree=21480dcfc stamped=2026-11-28 fix=untried open=4 by=backlog1128-driver`

Found on 2026-11-28 by crew C of the backlog batch while it closed the doors of issues 1725
and 1706 (a window whose undo directory cannot be created). Each has another cause than those
issues. Receipts: `doc/claude/backlog_1128_batch/receipts/C-verify.md` and `C2-fix.md`.

## 1. `hier_psprint()` returns after a refused prolog with `do_copy_area` still 0

`hier_psprint()` (`src/spice_netlist.c`) sets `xctx->do_copy_area` to 0 and returns when
`ps_draw(1, ...)` answers 0, without restoring it and without dropping its page set
(`pspage_set_valid` stays 1 with its four tables). `draw()` copies its pixmap to the window
only while `do_copy_area` is set.

Ways in: cancelling the destination dialog of a hierarchical print (old), and, since issue
1725, a temporary file that cannot be made (`ps_draw()` now answers 0 there instead of printing
to a NULL file).

Read from the code, not measured: the batch had no instrument that reads the canvas. To try on
a display: start a hierarchical print, cancel the file dialog, then edit and watch whether the
canvas redraws.

Cure, not tried: the two restores at that return.

## 2. The status bar loses a message whose text holds a closing brace

`statusmsg()` (`src/scheduler.c`) quotes every message with braces. With a temporary directory
named `.../a}b/missing`, the line of `undo_dir_failed()` fails with `tclvareval(): error
executing .statusbar.1 configure -text {...}: extra characters after close-brace`; the widget
keeps the mouse readout, while `xschem get statusmsg` holds the line and stderr is intact. Any
message that carries a user's path can do this.

Cure, not tried: set the text through a Tcl variable, or list-quote it.

## 3. `xinit()` names `/tmp/xschem_web_xxxx` whatever directory failed, and no cure

Started with `XSCHEM_TMP_DIR` pointing at a directory that does not exist, xschem prints
`create_tmpdir(): failed to create <that directory>/xschem_web_...` and then `xinit(): problems
creating /tmp/xschem_web_xxxx dir`. The second line should name the directory that was tried
and what to set (`XSCHEM_TMP_DIR`). Upstream text.

## 4. Under memory undo, an aborted move that had connected two pins leaves its push on the stack

`move_objects()` and `copy_objects()` (`src/move.c`) call the disk `pop_undo(0, 0)` by name in
their `if(xctx->kissing)` arms under ABORT, while `connect_by_kissing()` pushed through
`xctx->push_undo`. On the base, in a window on memory undo (the user's own choice in the
Options menu is enough), aborting such a move was `FATAL: signal 11`; issue 1725 closed the
crash with a test in `pop_undo()` (rows `D5a`, `D5b` of `test_undo_dir_fail_1725`). What is
left: the kiss's push is not taken back, so the first undo after the abort does nothing.

```
xschem undo_type memory        ;# or disk, to compare
xschem instance res.sym 0 0 0 0 {name=R1}
xschem instance res.sym 0 60 0 0 {name=R2}
xschem select instance 1
xschem move_objects start 0 60 kissing
xschem move_objects abort
```

Instances and wires after the abort, after one undo and after two: memory undo `2 0 2 0 1 0`,
disk undo `2 0 1 0 0 0`.

The obvious cure does not hold. The driver tried `xctx->pop_undo(0, 0)` at both places on
2026-11-28: on a private display the two engines then agree, and without a display the same
script is `FATAL: signal 11` in `draw_sel_entry()` under `draw_selection_impl()`, called from
`move_objects()` after the pop (backtrace taken with gdb). Likely cause, by reading and not
measured: the memory engine's restore replaces the object arrays while the abort still holds a
selection that names the stub wire. The call was taken out again. A repair has to settle what
the selection is after that restore, on both arms; `doc/claude/WIRING.md` applies.

`copy_objects()` has the same call. A scripted `xschem copy_objects kissing` made no stub wire
in the verifier's probe, so that door was not reached either way.

## The user's ruling of 2026-11-28

On the rulings page (https://claude.ai/artifact/Mc4pfEu5VKddoDQdfVphRd), card "Defects the crews found beside the three":
"Repair (a) and (b)", which are items 1 and 5 of issue 1783. Everything in this file is left
filed.
