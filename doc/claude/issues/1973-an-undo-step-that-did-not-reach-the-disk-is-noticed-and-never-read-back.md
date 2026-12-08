# 1973 — An undo step that did not reach the disk is noticed and never read back

**STAMP:** `v1 claim=fixed tree=7d7b1da00 stamped=2026-12-08 fix=taken open=4`

Item S of the eighth round of the batch `doc/claude/left_1915_batch/`: one half of the card
`full-disk-click-empties-the-sheet-and-save-writes-it` of the batch's decision page, answered
`both` by the user on 2026-12-07 (the other half is issue 1974). Measured before it was built by
the look `/home/analog/gbs15/driver/look7_L2.md`, part 1. The receipt is
`doc/claude/left_1915_batch/receipts/R8-S-fix.md`; probes and logs are in `/home/analog/gbs15/R8/S/`.

## What a user did and saw

The editor keeps its undo steps as files (`Options > Undo buffer on Disk`, the default), one
folder per window under `XSCHEM_TMP_DIR`, which is `/tmp` here. With `/tmp` full:

- a click on a device, in a window that had written no undo step yet: the sheet showed 0 devices
  and 0 wires. Nothing was said anywhere;
- after an edit, the next click on a device did the same;
- the toolbar's `Netlist` did the same in a window that had written no step;
- `u` gave back an older sheet or an empty one, and `U` after it emptied the sheet again;
- File > `Save` then wrote the empty sheet over the design (issue 1974).

Measured again for this issue on the code before it, in the user's form (the start line on a
scratch workarea, the bench `tb_bandgap`, a real click, `/tmp` a small file system filled to the
last block): the first click on a source left `devices=0 wires=0`.

Why: `push_undo()` wrote the step through `gzip` and read no result, so a step that never
reached the disk counted as taken. `pop_undo()` cleared the sheet first and then read the file;
an empty file reads as an empty sheet. A press on a device takes a step and a release without a
move reads it straight back (`move_objects()`, its abort branch), and so do the netlister, `u`
and `U`.

## What it does now

- The write of a step is checked: what the stream took, what `gzip` answered, and that the file
  is there and holds bytes. A step that failed is removed and is never read.
- When an edit's step (or a click's) cannot be written, the window keeps its undo in memory from
  then on, exactly as after `Options > Undo buffer on Disk` is unticked, and says so once. The
  sheet stays as it is. In the Command window (and on the terminal):
  `An undo step could not be written in /tmp (disk full?). The sheet is as it is. From now on undo is kept in memory in this window, and in every window or tab opened from it. Steps before this one cannot be undone. Free some space, then Options > Undo buffer on Disk goes back to the disk, with a new undo list.`
  The status line holds the short form:
  `Undo step not written (disk full?): undo is kept in memory now. The Command window says more.`
  It is said once, not at every click.
- `u` after it undoes the edits made after that moment; the steps before it are gone (their
  files are removed, which also gives their room back). `U` redoes as ever.
- `u` on a full disk while the steps behind are good (the step a redo would read cannot be
  written): the undo is made, and one sentence says it cannot be redone:
  `Undo: done. It cannot be redone (U): the step a redo reads could not be written to the disk (disk full?).`
- A step that is on the list and missing or empty on the disk (a cleaner of `/tmp`, a file left
  by the code before this issue) is refused BEFORE the sheet is cleared:
  `Undo: not done, the sheet is as it was. The step it would read is missing or empty on the disk (<file>). Edits made from now on can be undone.`
- With the undo kept in memory from the start nothing changes.

Followed by hand in the user's form on the repaired code (`/tmp` full, 1920x1080): the first
click on a source leaves 26 devices and 11 wires and says the sentence once; three more clicks
say nothing; Delete, `u` twice and the devices are back; Shift-u brings the delete again; the
`Netlist` command and File > `Save` leave the sheet and write the whole design. Then the way
the sentence names: the space freed, `Options > Undo buffer on Disk` ticked. It asks its own
question (`Ok to save undo on disk? Undo will be reset. ...`); answered Yes, the next edit
writes its steps to `/tmp` again and `u` undoes it.

## Limits

- The steps taken before the failure cannot be undone (the card says so). The edit under way
  and every later one can.
- After the move to memory a click on a device leaves an undo step that shows nothing (the
  memory engine has always done this: the abort of a move reads the disk engine by name). One
  more `u` is needed per such click. Item U of this round is about what a click leaves on the
  undo list.
- The emergency save at a crash rescues undo folders on disk only; a window that moved to memory
  has none. Its edits are in the autosave file beside the cell, as before.
- A step that is cut but not empty (a file some other program truncated in the middle) is not
  detected before it is read. The editor's own failed writes never leave one: they are removed.
- On a real disk (ext4) a window's first step may already fail at the folder, which takes the
  path of issue 1725 (undo in memory, with its own sentence). Not measured here: the full file
  system of the probes is a tmpfs.

## Open (the user's to decide)

1. Keep the earlier steps on the disk readable after a failed write (today they are dropped
   with the move to memory). It needs the two engines to share one list.
2. Whether the status line should hold the whole sentence (it holds the short form; the whole
   one is in the Command window).
3. The default undo kind stays `disk` (the card's option `memory` was not chosen).
4. After space is freed nothing moves the window back to the disk by itself: the sentence names
   `Options > Undo buffer on Disk`.

## Rows

`tests/headless/test_undo_snapshot_checked_1973.tcl`, registered in both lists of
`tests/run_regression.tcl`. Bands A (the disk full before any step), B (it fills after a step),
C (a step empty or gone on the disk), D (`u` on a full disk with good steps behind), N (the
netlister), M (memory undo from the start). The full disk of the suite is a stand-in (a `gzip`
first on PATH that writes nothing while a mark file is there); the real one was driven by hand
(`/home/analog/gbs15/R8/S/ns.sh`, `ns_uf.sh`).
