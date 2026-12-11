# 2181 — At `Re-run Point` a row in FRONT of the changed measurement that reads the net keeps its figure

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-10 fix=taken open=1`

Item H of the twelfth round of the batch `doc/claude/left_1915_batch/`: the second thing of the
card `four-older-low-things-of-the-measurements-form-and-the-campaigns-table` (-> `three`),
answered by the user on 2026-12-10 ("just go with your recommendation for all"); first written
down as Defect M11 of the eleventh round's receipt `R11-M-fix.md` (issue 2056's rule). The
receipt is `doc/claude/left_1915_batch/receipts/R12-H-fix.md`; probes and logs are in
`/home/analog/gbs15/R12/H/`.

## What a user did and saw

Outputs > `Measurements…`: `pre` = the maximum of `v(vbg)`, then `vbg` = the average of
`v(vbg)`, then `top` = the maximum of `v(vbg)` and `e` = `v(vbg)+v(vbg)`. A campaign of two
points ran. The Kind of `vbg` was changed, `OK`, and `Re-run Point` pressed on the first row of
Campaign Results. The second row read `- - - -`: also under `pre`, which stands in FRONT of
`vbg`, reads the net, did not change and held a right figure. It came back when that point was
run again.

## Why

A value stands under a name only when the name means what it meant when the point ran (issue
2056), and a row is followed through every word of it that names a measurement (`v(vbg)` names
the measurement `vbg` for a row behind it: the simulator reads `v(x)` as the vector called `x`).
The follower (`ase::campaign_point_def_table`) did so whatever the row's place in the list. But
the simulator gets the rows of one analysis in the order of the list, so a row reads a
measurement only where that measurement stands IN FRONT of it: in front of `vbg`, `v(vbg)` is
the net.

## What it does now

- A measurement is not followed by a row when it stands in front of that row neither in the
  record the point ran with nor in today's list (it stands behind the row, or is not there),
  and reads the row's analysis. So with the Kind of `vbg` changed, the other point's row keeps
  its figure under `pre` and reads `-` under `vbg`, `top` and `e`.
- The same for a measurement behind the row that is renamed, taken away, switched off or added:
  the row in front keeps its figure. (Renaming `vbg` is the cure issue 2179 names; `pre` keeps
  its figure through it.)
- A measurement the row names that stood in front of it when the point ran and does not now, or
  the other way round (the row moved across it, or a measurement of that name put in front),
  makes the row another thing than it was: it reads `-` until its point is run again, and the
  table counts the point.
- What follows a row in front follows it still (`c` = `2*pre` keeps its figure with `pre`).
- The count of points that read `-` (issue 2135) and the Command window's sentence are made from
  the same judgement, so they count what the table shows: with only `pre` and `vbg` in the list
  the sentence no longer speaks of a measurement "made of" the changed one.

Suite: `tests/headless/test_ase_rerun_front_row_keeps_2181.tcl` (rows `H2181-J` ask the judge,
rows `H2181-P` press through the product behind a stand-in simulator and read the table's file
on disk). Two rows of `test_ase_campaign_meas_meaning_2056` pinned the older reading and were
turned with the reason (`N1` case 26, `N2`).

## Limits

- Only within one analysis. A measurement behind the row that reads ANOTHER analysis is
  followed as before (the rows of another analysis go to the simulator in the order of the
  analyses, not of the list; what the simulator reads there was not measured): a `-` too many.
- A table's file written before this issue is read as it is; the rows are built anew by the
  next press that runs a point (`Re-run Point`, `Run Campaign`).
- A word of a row that only LOOKS like a measurement's name (a measurement called like a value
  the row holds) is treated as that measurement, as before: moved across it, the row reads `-`
  until its point is run again.
- The Measures tab of a single run is not the campaign's table: there a row made of another
  through `v( )` is judged by `ase::meas_standing` (issue 1768), which this issue does not
  change.
- **The join of the twelfth round** (suite `tests/headless/test_ase_join_run_bars_forms_2188.tcl`, rows `JA-T3`, `JA-T4`): `Re-run Point`
  leaves the result selected in Results > `Select` as it is (it writes the table, not the
  session's last run), where `Run Campaign` and a plain run take the view back to the last
  run. What the two bars read after it while the selected saved result's folder is moved away
  is in issue 2188's Limits.

## Open

1. A measurement behind the row on another analysis: follow it (as built: fail safe), or read
   the adapter's order of the analyses and judge by the place in the deck? Not built; nobody
   measured what the simulator reads across analyses.
