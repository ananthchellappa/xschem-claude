# 2057 — A point's folder has a sentence of its own, with one cure

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-09 fix=taken open=2`

Item K of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`second-cure-of-the-point-folder-sentence-makes-a-table-of-one-point` -> `own`: "A point's
folder gets a sentence of its own that names only `make it writable`"; issue 2016, Open 2). The
receipt is `doc/claude/left_1915_batch/receipts/R10-K-fix.md`; probes and logs are in
`/home/analog/gbs15/R10/K/`.

## What a user did and saw

A campaign ran; the folder of one point (`<run directory>/campaign/shard-0001`) cannot be
written; in Campaign Results that row is selected and `Re-run Point` pressed (or `Run Campaign`
runs over it). Measured on the code before this change (the suite below, run on that code):

- Over the status bar and above the table, under `Status: Error` on red:
  `ase: point shard-0001 of the campaign did not start: the run directory <run directory>/campaign/shard-0001 cannot be written: make it writable, or set another in Setup > Run Directory…`
- The second cure names the SESSION's run directory. Followed (issue 2016, Open 2): the point ran
  in the other directory, and the table there held that point alone, `1 of 2 points ran`; the
  other points' results stayed in the earlier run directory.

## What it does now

The folder of a point is called the point's, and the sentence names the one cure that makes
the point run:

`ase: point shard-0001 of the campaign did not start: the point's folder <run directory>/campaign/shard-0001 cannot be written: make it writable`

and, by what the disk shows:

- `… the point's folder <…>/shard-0001 is not there and cannot be made, because <…>/campaign cannot be written: make that folder writable`
- `… the point's folder <…>/shard-0002 is a link to <its target>, which is not there: make that folder or remove the link`
- `… the point's folder <…>/shard-0001 is a file and not a folder: remove or rename that file`
- the point's netlist file read-only in a folder that can be written (raised, the table put back
  as it stood): `ase: <…>/shard-0001/bench.spice cannot be written, the file is read-only: make it writable or delete it`

It is read over the status bar of the session window, on the line above the table of Campaign
Results, as the first line of the Campaign form's note after `Run Campaign`, and in the Command
window. The cure followed right after the failure (the folder made writable, `Re-run Point`
pressed again with the windows as the failure left them): the point runs in the same run
directory, the status reads `Ready` on green, and the table holds every point.

**The session's own run directory keeps both cures** (Run, Netlist):
`ase: the run directory <run directory> cannot be written: make it writable, or set another in Setup > Run Directory…`

How: `ase::rundir_write_why` makes the sentence from what the disk shows. A point runs with a
state that names its own folder as the run directory and carries the point
(`ase::campaign_shard_state`); for such a state the folder is called the point's and the second
cure is left off.

## Limits

- A script that calls `ase::campaign_run` itself over a run directory that cannot be written
  still gets the system's own line (`can't create directory "<run directory>/campaign":
  permission denied`): older, not on this card's path (the receipt's finding F1). The Campaign
  form's `Run Campaign` says the session's sentence there, with both cures.
- A long path still gives up its middle in the line in view before the cure is cut (issue 2016).
- **A folder that is not the user's to make writable** (another owner's, a read-only medium):
  the one cure cannot be followed there; the road that is left is `Run Campaign` in another run
  directory (Setup > Run Directory…), which the point's sentence no longer names.

## Open (the user's to decide)

1. The words "the point's folder": the card asked for a sentence of its own that names only
   `make it writable`; the name of the folder in it is this change's choice (it was "the run
   directory").
2. A look is owed (the card `Look K3` of the receipt): driven off screen in the user's form at
   1366x768; the user's own eyes on their own screen have not seen it.

## Tests

`tests/headless/test_ase_campaign_point_folder_sentence_2057.tcl` (registered in both lists),
with the fixture `tests/headless/campaign_point_fixture_2016.tcl`. Rows P read the product's
answer, the reason it files and the index file on disk and run on both arms; rows D read the
lines in the windows. The rows of issues 2016, 1968, 1983 and 2018 that quoted the sentence read
the new one. The tip-of-the-day question `rerun-point-empty-folder-names-cure` is corrected.
