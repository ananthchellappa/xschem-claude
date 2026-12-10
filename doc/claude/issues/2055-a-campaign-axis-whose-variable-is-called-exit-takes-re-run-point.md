# 2055 — A campaign axis whose variable is called `exit` takes Re-run Point

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-09 fix=taken open=2`

Item K of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`campaign-axis-whose-variable-is-called-exit-refuses-rerun-point-with-an-untrue-sentence` ->
`look`: "Look for the cause and for other names that do the same, then repair it. A variable of
any name the bench has can be an axis, and `Re-run Point` works."). The receipt is
`doc/claude/left_1915_batch/receipts/R10-K-fix.md`; probes and logs are in `/home/analog/gbs15/R10/K/`.

## What a user did and saw

A campaign (Simulation > Campaign…) with one axis, a design variable called `exit`, of two
values; `Run Campaign`; in Campaign Results the first row selected and `Re-run Point` pressed,
with nothing changed since the campaign ran. Measured on the code before this change, on a
stand-in simulator (the suite below, run on that code):

- The point was not run. Above the table and over the status bar, under `Status: Error` on red:
  `ase: the table was run with = at its point 1 and this session's campaign has =1 there now, so the table is not this campaign's and its point 1 cannot be run again: …`
  (a script that asks core reads `ase: the campaign's table was run with = at its point 1 and the campaign has =1 there now, …`).
  That is the sentence of a table that was run with other axis values; nothing had been changed,
  and the sentence names no axis.
- The same axis with other values typed since: the refusal was right, and read
  `… was run with  at its point 1 and the campaign has =50 there now`, with the axis not named.
- A point of such a table that had been stopped while it ran was not named as stopped, and the
  line a stop writes into the table at once overwrote the stopped point's axis value with `-`.

## The cause, and the names that do the same

The table's file (`<run directory>/campaign/index.tsv`) has the columns `shard`, one per axis,
`exit`, `raw`, then one per enabled measurement. The readers of the table in core looked for the exit codes
with "the first column called `exit`"; with an axis of that name that is the AXIS column. So the
table's axes read as none, the axis values as exit codes, and the comparison of the table with
the campaign failed on a table that was the campaign's own.

**Names looked into** (`/home/analog/gbs15/R10/K/today_2055.tcl`, on the code before): an axis
called `raw`, `shard`, `set`, `list`, `name`, `point`, `EXIT`, a name with a blank, a bracket, a
dollar sign, a dot, a dash, a hash, a tab: every one ran its campaign and took `Re-run Point`
with the other row kept. A measurement called `exit`, `raw`, `shard` or like the axis: the same.
An axis with no name is refused by the Campaign form's own check (`axis 1 has no name`). **Only
`exit` failed**, as one axis and as one of two (first or last).

## What it does now

A variable of any name the bench has can be an axis. With the axis called `exit`: the campaign
runs, Campaign Results counts `2 of 2 points ran, 0 failed.`, `Re-run Point` runs the selected
row and the other row stays as it was (`shard-0001 1 0 shard-0001/bench_ase.raw 9` and
`shard-0002 2 0 shard-0002/bench_ase.raw 5`, each figure the one the point's own measurement
file holds). The refusals that are true still refuse, and name the axis:
`ase: the campaign's table was run with exit=1 at its point 1 and the campaign has exit=50 there now, …`
and `… was run over exit and the campaign is over rload now, …`. A point that did not start and
a point stopped while it ran keep their rows and the stopped point its name; a stop keeps the
stopped point's axis value.

The table's file is written as before (same columns, same text): a table written before this
change over an axis called `exit` takes the re-run now.

How: one reader of the exit column's place, `ase::campaign_index_exit_col`. Asked by a reader
that knows the campaign, it takes the column behind the campaign's axes when the header reads
`exit raw` there; otherwise, and for the reader that has no campaign at hand (the line a stop
writes at once), the first `exit` that `raw` follows. Every reader of the table in core asks it
(no `lsearch` for `exit` is left in `src/ase.tcl`).

## Limits

- **Two axes in a row called `exit` and `raw`, in that order**: a reader with no campaign at hand
  takes the first of them for the exit codes. That is the line a stop writes at once (the
  stopped point's row loses its cells from there on until the campaign's own write a moment
  later), and Campaign Results' own count and its `-` for a point that did not run
  (`ase::ui::campres_exit_col`, item W's window). Not cured: it needs the count of axes in the
  file. (Issue 2134 since cured the window's part for a table that is the session's own
  campaign's, where the count of axes is the campaign's: rows `M2134-E1`, `E2` there. The line a
  stop writes, and a table with no campaign known, are as said here.)
- In Campaign Results the pick lists (Column, X, Y) and the histogram take a column by its
  name: with an axis called `exit` the lists read `shard exit exit raw` and a pick of either
  `exit` shows the axis (measured: `min 1 max 2`); the exit codes cannot be picked. The rows of
  the table are shown by place and are right. Item W's window; not changed here.
- Whether the simulator takes a parameter of that name is the simulator's: with ngspice a
  design variable called `exit` is written `.param exit=<value>` like any other.

## Open (the user's to decide)

1. The pick lists of Campaign Results with two columns of one name (the limit above): show the
   table's own `exit` and `raw` under another heading there, or leave it.
2. A look is owed (the cards `Look K1` of the receipt): driven off screen in the user's form at
   1366x768; the user's own eyes on their own screen have not seen it.

## Tests

`tests/headless/test_ase_campaign_axis_any_name_2055.tcl` (registered in both lists), with the
fixture `tests/headless/campaign_point_fixture_2016.tcl`. Rows A read the index file on disk and
the points' own measurement files and run on both arms; rows D press in the windows. The
tip-of-the-day question is `campaign-axis-may-be-called-exit`.
