# 2017 — Re-run Point after a measurement was added, renamed or removed keeps the other rows

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-09 fix=taken open=3`

Item K of the ninth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`rerun-point-after-a-measurement-was-added-turns-the-other-rows-to-dash` -> `keep`: "Keep the
other rows' exit codes and results files when only the measurement columns differ"; issue 1985,
Open 8). The receipt is `doc/claude/left_1915_batch/receipts/R9-K-fix.md`; probes and logs are in
`/home/analog/gbs15/R9/K/`.

## What a user did and saw

A campaign of two points ran in an ASE-L session, with one measurement. A measurement was then
added (or the one renamed, or removed) in the Measurements table. In Campaign Results the first
row was selected and `Re-run Point` pressed. Measured on the code before this change, on a
stand-in simulator (the suite below, run on that code):

- The point ran. The OTHER row had lost its exit code and its results file from the table and
  from the index file of the run directory: it read `shard-0002 2 - - - -`, while its files
  were still on disk. It read so already while the first point's simulator ran. Nothing was said.
- A point of the table that had not started (exit code `-1`, no results file) read `-`
  afterwards, and a point named as stopped while it ran had lost that name.
- A table of fewer points than the campaign lost its other rows' figures the same way.

## What it does now

The point runs and **the other rows stay as they were**: their exit codes and their results
files, in the table, in the index file on disk, while the point runs and when it has ended.

- **A measurement added**: its column is new. The row that was run again holds its value; a row
  that was not run again reads `-` there (its run never took that measurement). The earlier
  measurement keeps its value in every row.
  `shard-0001 1 0 shard-0001/bench_ase.raw 7 7` and `shard-0002 2 0 shard-0002/bench_ase.raw 5 -`
  (rows K1, D1, D2).
- **A measurement renamed**: the column carries the new name; a row that was not run again
  reads `-` under it and keeps its exit code and results file (row K2).
- **A measurement removed**: its column is gone; the rest of every row stays (row K3).
- A point that did not start still reads `-1` and no results file, and a point that was stopped
  while it ran is still named so (row K4).
- The line above the table counts as before (`2 of 2 points ran, 0 failed.`) and the status
  reads `Ready` on green.

**What is still refused** (issue 1985, unchanged): a re-run over the table of a larger campaign,
and over a table run with other axes or axis values, each before anything is written or run,
with a measurement added or not (row K5). A table of fewer points than the campaign still takes
a re-run (issue 1985, Limits; the card about it was left by the user), and its rows now keep
their figures there too (row K6).

## The cause

`ase::campaign_rerun` writes the index anew and carries the other rows' exit codes over by point
name (`ase::campaign_index_exits`, `ase::campaign_index_unstarted`, the names of the stopped
points), but only when the header of the index on disk was this campaign's header, WHOLE. The
header ends with the names of the enabled measurements, so any change of those dropped every
other row's figures. What a point's name means is in the axis columns; those are what is
compared now (`ase::campaign_index_same_points`: the header up to its `raw` column), and their
values by issue 1985's check. Each measurement cell is read from the point's own files, as
before.

## Limits

- **A renamed measurement reads `-` in the rows that were not run again**: their files hold the
  value under the earlier name, and the table cannot know that a name was a rename. `Run
  Campaign` fills the column for every point.
- (Cured in issue 2056, the tenth round: such a row now reads `-` under the name until its
  point runs again.) **A measurement's NAME given to another thing.** A measurement is renamed and a new one is
  given its old name (or one's definition is changed under the same name), then `Re-run
  Point`: a row that was not run again shows, under that name, the value its own run took
  under that name, which is the EARLIER measurement's. Before this issue such a row read `-`
  whenever a name had come or gone (and showed the earlier value, as now, when only a
  definition changed and no name). The table on disk and the points' files hold names, not
  definitions, so the table cannot tell. Not built: see Open 4.
- Histogram and Scatter over a new or renamed column count only the rows that hold a value.
- Nothing is said about the `-` cells of a new column.
- A table written before this change, with the campaign's own measurements, reads as it did
  (row K7).

## Open (the user's to decide)

1. **The `-` in a new column is not explained in view.** The other way: a line above the table
   that says how many rows were run before the measurement was added.
2. **A renamed measurement** loses its earlier values from the table (they stay in the points'
   files). The other way: nothing the table can do without knowing of the rename; a rename in
   the Measurements table could carry the name into the points' files.
3. **A look is owed.** Driven off screen in the user's form (their start line on a scratch copy
   of the workarea, a copy of their settings, `Load State` > `ngspice_state1`, a real campaign
   of two points with ngspice, one measurement set before the campaign and a second added after
   it, both by a script and not through the Measurements table) at 1920x1080 and 1366x768: the
   second row read `shard-0002 27 0 shard-0002/tb_bandgap_ase.raw 1.30572e+00 -` after the
   re-run of the first. The user's own eyes on their own screen have not seen it.
4. (Chosen on 2026-12-08 and built in issue 2056.) **A value kept under a name only when the definition is the one its point was run with**
   (the limit above). It needs each point's folder to hold the definitions it was run with (a
   small file written when the point runs, read when the table is written), with the fence
   of the saved results told of it: an item of its own, about a builder's pass and a reader.
   Until then a name whose meaning changed shows earlier values in the rows not run again.

## Tests

`tests/headless/test_ase_rerun_point_keeps_rows_2017.tcl` (registered in both lists), with the
fixture `tests/headless/campaign_point_fixture_2016.tcl`. Rows K read the index file on disk and
run on both arms; rows D press in the windows. The tip-of-the-day question is
`rerun-point-keeps-rows-after-new-measurement`.
