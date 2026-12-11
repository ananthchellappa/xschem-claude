# 2182 — A campaign's table that cannot be written says one sentence with its cure

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-10 fix=taken open=1`

Item H of the twelfth round of the batch `doc/claude/left_1915_batch/`: the third thing of the
card `four-older-low-things-of-the-measurements-form-and-the-campaigns-table` (-> `three`),
answered by the user on 2026-12-10 ("just go with your recommendation for all"); first written
down as Defect M12 of the eleventh round's receipt `R11-M-fix.md`. The receipt is
`doc/claude/left_1915_batch/receipts/R12-H-fix.md`; probes and logs are in
`/home/analog/gbs15/R12/H/`.

## What a user did and saw

A campaign has run. In Campaign Results a row is selected and `Re-run Point` pressed; while the
point runs, the table's file `<run directory>/campaign/index.tsv` is made read-only (`chmod a-w`;
a synchronised folder or a second tool can do the same). The point ran, cost its time, and the
press ended with the system's own words on the line above the table, with `Status: Error`:

`couldn't open "<run directory>/campaign/index.tsv": permission denied`

No `ase:` in front, nothing to do named. `Re-run Point` asks BEFORE the point runs whether that
file can be written (issue 1985); this is the write at the point's end. A campaign whose table
turned read-only under it (`Run Campaign`) ended the same way.

## What it does now

- Every write of the campaign's table passes one proc, `ase::campaign_index_write`, and a write
  that fails says one sentence there (`ase::campaign_index_write_why`):
  `ase: the campaign's table <run directory>/campaign/index.tsv cannot be written, so how its points ended is not filed in it: make that file writable, then run the point, or the campaign, again`
- What the disk shows at that moment picks the cure: the file is read-only (`make that file
  writable`), or the file is not there and its folder is read-only (`make its folder writable`).
  A failure the disk does not explain (a full disk) keeps the system's words behind the table's
  name: `ase: the campaign's table <file> could not be written: <the system's words>`.
- The table's file is left as it stood: the text is made before any file is opened, written
  to a file beside the table (`index.tsv.<the process's number>.part`) and put in place by a
  rename. A write that fails on the way (a full disk) leaves the table whole, and the
  sentence says so:
  `ase: the campaign's table <file> could not be written, so it is as it was: <the system's words>`;
  the writer removes its own `.part` file. At `Re-run Point` the table as it stood is the one
  the press wrote when the point started (issue 1985): the point's row reads `-` and the
  point is named as stopped while it ran, so the file shows no figure the run did not file.
- The new table is given the mode of the table it replaces (a table made private, or
  group-writable, stays so); a table that is new gets what the system gives a new file.
- A table that stands read-only is not written over through its folder (the sentence, as
  above). WRITTEN IN PLACE, as it always was: a table that is a link, one whose folder takes
  no new file, and one that is not the writer's own (a rename would make it the writer's,
  and a colleague who shares the run directory could then not write it).
- The cure followed (the file made writable, `Re-run Point` pressed on the row again): the
  press ends well and the row holds the point's figures.
- `Run Campaign` says the same sentence when its table cannot be written; the campaign ends
  there, as it did.

Suite: `tests/headless/test_ase_campaign_table_unwritable_2182.tcl` (rows `H2182-W` press through
the product behind a stand-in simulator, rows `H2182-S` ask the sentence, rows `H2182-F` stage a
disk that takes no byte with `/dev/full`). Row `D8b` of
`test_ase_campaign_rerun_running_dash_1985` read the system's words on the status line and now
reads the sentence.

## Limits

- The point that ran is run again by the cure: what its run measured is in its folder, but the
  table is written only by a press that runs a point or by `Run Campaign` (see Open 1).
- The write that turns the row to `-` when the point starts (`ase::campaign_rerun_dash`) is
  tried and, if it fails, passed over without a word, as before: the run then goes on and the
  write at its end says the sentence.
- A privileged user writes a read-only file: nothing fails and nothing is said.
- The table is a new file at every write of its owner (the rename): its mode is carried over,
  its other marks (an access list, a hard link to it) are not. That a table of another owner
  is written in place is read from the system's rule for a rename and from the code, NOT
  run: no second user was at hand.
- A `.part` file of a process that died while it wrote stays in the campaign's folder under
  that process's number; nothing reads it and nothing removes it.
- A table written in place (a link, a folder that takes no new file, a table of another
  owner) can still be cut short by
  a write that fails on the way: the sentence then names the table and gives the system's
  words, and does not say that the table is as it was.
- Where it is said is as before this issue: `Status: Error` on red with the sentence as its
  reason, the line above the table of Campaign Results, and the Command window.
- **The join of the twelfth round** (suite `tests/headless/test_ase_join_run_bars_forms_2188.tcl`, rows `JA-S1`, `JA-S2`): at the `Re-run
  Point` button of Campaign Results the sentence stands over the session window's status bar
  with `Status: Error`, said once. A later sentence of another door (Choose Analyses out of
  date, issue 2185) stands in its place and gives it back when that one is taken down; the
  file made writable and the point run again takes it down with the run.

## Open

1. After the cure the point is run AGAIN to get its row. Its results are in its folder already:
   a press that only writes the table from the points' folders ("file what is there") would
   save the run. Not built (no card asks for it); today's way costs one point's time and loses
   nothing.
