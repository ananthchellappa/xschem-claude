# 1985 — Re-run Point: the bar reads Running while the point runs, its row reads `-` from the start, a re-run over the table of a larger campaign is refused

**STAMP:** `v1 claim=fixed tree=7d7b1da00 stamped=2026-12-08 fix=taken open=8`

Item K of the eighth round of the batch `doc/claude/left_1915_batch/`: three cards of the batch's
decision page, answered by the user late on 2026-12-07 and built in the night to 2026-12-08
(`no-running-word-while-a-point-runs-again` -> `running`,
`point-run-again-keeps-its-old-row-until-it-ends` -> `dash`,
`rerun-point-over-a-larger-table-cuts-it` -> `refuse`; issue 1965, Open 4, 8 and 9; issue 1964,
Open 5). The receipt is `doc/claude/left_1915_batch/receipts/R8-K-fix.md`; the probes and logs are
in `/home/analog/gbs15/R8/K/`.

## What a user did and saw

All three in Campaign Results of an ASE-L session (Simulation > Campaign…, `Run Campaign`, then
`Campaign Results`), with a point selected and `Re-run Point` pressed. Each was measured on the
code before this change, on a stand-in simulator (`/home/analog/gbs15/R8/K/red/`).

1. **The status bar kept the word that stood.** A campaign of two points had ended well: the
   session window read `Status: Ready` on green. While the first point ran again the bar still
   read `Status: Ready` on green, over a simulator at work. `Load State` pressed meanwhile was
   refused and turned the bar to `Status: Error` on red.
2. **The row kept its earlier figures.** The point's earlier results file is removed when its run
   starts. Until the point had ended, its row in the table and in the index file of the run
   directory (`campaign/index.tsv`) still read exit code `0` and named
   `shard-0001/bench_ase.raw`, which was gone. Histogram and Scatter counted the point's earlier
   measurement. An end of xschem from outside (`kill`) left the file so.
3. **A table of a larger campaign was cut.** A campaign of three points ran; the axis was then
   set to two values and OK pressed; the first row selected, `Re-run Point`: the point ran, the
   index file was written anew with two rows, Campaign Results read `2 of 2 points ran, 0 failed.`
   where it had read `3 of 3`, the folder `shard-0003` stayed on disk, and nothing was said.
4. **A table run with other axis values kept its old results under the new values** (found by
   the second reader; older than this issue, measured on the code before it and on the first
   cut alike). A campaign over `rload` = 1, 2 ran; the axis was set to 50, 60 (the same count)
   and OK pressed; the first row, `Re-run Point`: the point ran at 50, and the index file was
   written anew as `shard-0001 50 …` and `shard-0002 60 0 shard-0002/bench_ase.raw 5`: the
   second row read `rload = 60` over the results simulated at `rload = 2`. Scatter and `Export…`
   took the pair as it read. Nothing was said.
5. **An index file that could not be written** (read-only): the point ran, and only then
   `couldn't open "…/campaign/index.tsv": permission denied`, with no cure named, over a row that
   still read the earlier figures.

## What it does now

1. **`Status: Running` on orange while the point runs again**, as during `Run Campaign`. When the
   point has ended, has failed or was stopped (the Campaign form's `Stop`, Simulation > `Stop`),
   the word is the table's, as the seventh round ruled: `Error` on red while a point of the table
   failed, else `Ready` on green. `Load State` refused meanwhile says why on the line over the
   status bar and leaves `Running`; that line goes when the point ends. A `Re-run Point` that
   ran nothing (refused, or raised before the simulator started) gives back the word that stood
   at the press. The status bar of a second session window on the same bench reads what it read.
2. **The row reads `-` from the moment the point is started again**: exit code, results file and
   every measurement, in the table (painted as soon as the simulator starts), and in the index
   file on disk, which is written before the simulator runs. In that file the point is named as
   stopped while it ran, as an orderly stop names it, so an end of xschem from outside leaves the
   same file an orderly end leaves. The line above the table says, as before, that the point is
   being run again and how to stop it. Histogram and Scatter leave the point out while it runs.
   When the point ends the row holds its new figures and the name is gone.
   A Campaign Results of ANOTHER session window on the same run directory (two states of one
   cell) is painted anew when the point starts and when it has ended. While the point runs its
   line reads `Point 1 of 2 is being run again in another session window (<that session>); its
   row reads - until the point has ended` and the row reads `-`, also after a repaint by its own
   hand; then it reads the result (row D11), also when the window that runs the point is closed
   before the point has ended (row D12). The first cut of this change counted the point there
   as `1 stopped while it ran` (the second reader's finding).
3. **A re-run over the table of a larger campaign is refused before anything is written or
   run.** Over the status bar of the session window and on the line above the table:

   `ase: the table has 3 points and this session's campaign has 2 now, so running the table's point 1 again would drop the table's point 3: set the campaign up as it ran in Simulation > Campaign… and press OK, then press Re-run Point again; or press Run Campaign there for a new table, select a point of it and press Re-run Point`

   Both cures were followed as written (rows D5b and D5c of the suite, and in the user's form on
   the bandgap bench with ngspice): with the campaign set up as it ran and OK pressed the
   sentence goes from both windows and the status reads `Ready`, and `Re-run Point` then runs the
   point over a table that keeps its three rows; with `Run Campaign` pressed instead, the new
   table has two rows, the sentence is gone, and `Re-run Point` of a row of it runs. (After the
   form's OK the `Ready` is on grey where it was on green, until the next `Re-run Point` that
   runs: what issue 1965 records for the refusal of a row past the last point, left as it is by
   the user's answer to the card `rerun-point-ready-on-grey-after-a-refused-row`.) A script that calls `ase::campaign_rerun` itself is
   refused too, in a sentence without the menu names.

4. **A re-run over a table that was run with other axes or axis values is refused too, before
   anything is written or run** (the count can be the same). In the same two places:

   `ase: the table was run with rload=1 at its point 1 and this session's campaign has rload=50 there now, so the table is not this campaign's and its point 1 cannot be run again: set the campaign up as it ran in Simulation > Campaign… and press OK, then press Re-run Point again; or press Run Campaign there for a new table, select a point of it and press Re-run Point`

   Each cure was followed right after the refusal (rows D9b and D9c): the axis back to 1, 2 and
   OK: the sentence goes, `Re-run Point` runs and the rows read 1 and 2; with `Run Campaign`
   instead: a new table over 50 and 60, and `Re-run Point` of its row runs. Two values are the
   same when they read the same, or are the same number as the session's simulator reads them:
   `1.0` for `1`, `1000` for `1k` and `8` for `08` run (rows C5b, C5c, C5d); `010` is ten to the
   simulator, so `8` over a table run with `010` is refused (row C5e). A table over ANOTHER axis is said as
   `the table was run over <names> and this session's campaign is over <names> now`.
5. **An index file that cannot be written is found before the run.** `Re-run Point` says, in
   the same two places, and runs nothing:

   `ase: the table's file <run directory>/campaign/index.tsv cannot be written, so point 1 is not run again (how it ended could not be filed): make that file writable, then press Re-run Point again`

   The cure followed (the file made writable, `Re-run Point` again): the point runs (row D10).

## Limits

- A row PAST the campaign's last point is refused in its own sentence, as since issue 1965 (row
  D6). A table of FEWER points than the campaign (the campaign was enlarged since) still takes
  a re-run when its rows read the campaign's values for those points: no row of the table is
  lost or read under another value there (row C3b).
- A second `Re-run Point` pressed while the point runs is refused as during a campaign, with
  `Status: Error` and its sentence; when that sentence is lifted (an entry that works, or the end
  of the point) the word is `Running` again, or the table's (row D2b). The entries that keep
  `Running` during a campaign (`Load State`, `Revert`, the viewer) keep it here; `Load State` was
  driven (row D2), the other two go the same way through `ase::ui::camp_busy`.
- A SECOND xschem on the same run directory, a script or a spreadsheet read the index file as it
  is: during the re-run it names the point as stopped while it ran. Only the session windows of
  the xschem that runs the point know better.
- After an end of xschem from outside (`kill`) the point's simulator is no longer xschem's to
  end: if it goes on, it can leave a finished results file and measurements under a row that
  reads `-`, stopped. Nothing untrue is in view (the table shows `-` and no figure of that file,
  Histogram and Scatter leave the point out); `Re-run Point` of the row runs it and the row then
  holds new figures.

## Open (the user's to decide)

1. **The point is named as stopped in the index file from the start of its re-run.** Chosen so
   that a `kill` of xschem leaves what an orderly end leaves (`-`, stopped while it ran). The
   other way: `-` with no name, which reads as a point never run.
2. **A point that does not start** (issue 1968) reads as it has since the seventh round: failed,
   exit code `-1`, no results file, with the reason's first line above the table, although its
   earlier results file is still on disk. The other way: put the row's earlier figures back. A
   re-run that RAISES before the simulator starts (the point's netlist cannot be written) does
   put the index file back as it was, when the earlier results file is still there (row C4).
   (Since issue 2016 what is raised there is the sentence with the cure, `ase: <file> cannot be
   written, the file is read-only: make it writable or delete it, …`, and rows C4 and D8 read
   that in place of the system's `permission denied`; the table is put back as before.)
3. **The sentence of the larger table is not word for word the one of a row past the last
   point**: its first half says what is true here (the row IS a point of the campaign; another
   row would be dropped). The two cures are the same.
4. **A table of fewer points than the campaign** takes a re-run and gains rows that read `-`,
   when its rows read the campaign's values. Not on the card; left.
5. **A look is owed.** The things above were driven off screen in the user's form (their start
   line on a scratch copy of the workarea, a copy of their settings, ngspice on the bandgap
   bench; the receipt says which, at which screen sizes), in the session `Launch ASE-L` opens:
   `Load State` > `ngspice_state1` was NOT loaded there. The user's own eyes on their own screen
   and state have not seen them.
6. **The refusal of a table run with other axis values (item 4 above) is not on a card the user
   answered**: it was built in the second pass on the driver's ruling, as the sibling of the
   larger table (the same cause, the same two cures), and is the user's to confirm. The other
   way: run the point and write the other rows with the values the table had.
7. **At 1366x768 the button `Re-run Point` can be covered after either cure**: after OK in the
   Campaign form the session window stands above Campaign Results, after `Run Campaign` the
   Campaign form does. The line above the table stays in view, and a click on Campaign Results
   brings it back. Older (the same for issue 1965's refusal); not built here.
8. **After the measurement set changed, `Re-run Point` turns every other row to `-`** (older;
   found by the second reader; not built). A campaign of two points ran; a measurement was added
   or renamed since; row 1, `Re-run Point`: the point runs and the other row reads
   `shard-0002 2 - - -`: its exit code and results file are gone from the table (the files stay
   on disk), and nothing is said. The refusals above compare the axis columns and values only.
   The choice: keep the other rows' exit codes and results files when only the measurement
   columns differ, or refuse as the others are refused. (Answered on 2026-12-08: keep. Built
   as issue 2017.)

## Tests

`tests/headless/test_ase_campaign_rerun_running_dash_1985.tcl` (registered in both lists). Rows C
read the index file on disk and run on both arms; rows D press in the windows. The tip-of-the-day
questions are `rerun-point-status-running`, `rerun-point-row-dash-from-start`,
`rerun-point-larger-table-refused` and `rerun-point-other-values-refused`.
