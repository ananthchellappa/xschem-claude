# Undo to the end of a full history walks into steps of a branch the user abandoned

**STAMP:** `v1 claim=open tree=63d9e547f stamped=2026-12-05 fix=untried open=1 by=left-1915-driver`

Found on 2026-12-05 by the verifier of stage C of the batch `doc/claude/left_1915_batch/`,
beside its stage (`receipts/C-verify.md`, finding 7). Filed and left, by the user's ruling
of the same day (below).

## What the user would meet

The undo history holds `MAX_UNDO` steps. With more edits than that, a few undos and then
ONE new edit, Undo pressed as far as it goes ends on sheets of the branch the user had
undone and replaced.

Measured by the verifier's probe (`v_ring.tcl`, kept with its two logs in the batch's
probe folder for crew C): a hundred wires drawn one by one, five undos, one new wire, then
undo until the wire count stops changing. The count goes down by one per step and then,
for the last four steps, reads the counts of the four newest sheets of the abandoned
branch. The disk engine and the memory engine give the same sequence, and so do the build
before the batch and the batch's clone.

It takes a full history and a long run of Undo, so it is rare. When it happens the sheet
on screen is one the user never had in that order.

## The cause, by reading (not proven by a change)

`push_undo()` (`src/save.c`) and `mem_push_undo()` (`src/in_memory_undo.c`) set the tail
of the ring to the head minus the ring size at every push. After an undo the head is
lower than it was, so that sum moves the tail back over slots an earlier push had already
given up; those slots still hold the newest sheets of the branch that was abandoned. A
hierarchical netlist between an undo and a redo shows the same (the verifier's
`v_p5n.tcl`, its last walk).

The cure that was planned and not built: a tail that never moves back over a slot it gave
up, in both engines, with nothing else of the disk engine changed.

## The user's ruling of 2026-12-05

Entered on the page of the repair batch (https://claude.ai/artifact/AnFMqNShwHJzeLTudMYgbn), card "Undo to the end
of a long history steps into sheets you had abandoned": **"File it and leave it"**. The
other choice was to repair it in that batch, as a stage of its own (stage F of the
batch's plan, which was therefore not run).

## Open

1. The defect stands, in both undo engines.
