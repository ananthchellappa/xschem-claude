# 2016 — Re-run Point into an empty read-only point folder names the cure

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-09 fix=taken open=3`

Item K of the ninth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`rerun-point-into-an-empty-read-only-point-folder-names-no-cure` -> `say`: "The seventh round's
sentence and cure there too"; found beside issue 1983). The receipt is
`doc/claude/left_1915_batch/receipts/R9-K-fix.md`; probes and logs are in `/home/analog/gbs15/R9/K/`.

## What a user did and saw

Campaign Results of an ASE-L session (Simulation > Campaign…, `Run Campaign`, then
`Campaign Results`), a point selected, `Re-run Point` pressed. Each of these was measured on
the code before this change, on a stand-in simulator (the suite below, run on that code).

1. **The point's folder empty and read-only.** Over the status bar of the session window and
   on the line above the table: `couldn't open "<run directory>/campaign/shard-0001/bench.spice": permission denied`,
   under `Status: Error` on red. No cure was named. (The file is the point's netlist.) The same
   folder WITH the point's files in it got the seventh round's sentence (issue 1968), with its
   cure: the same failure read two ways.
2. **The point's folder gone and the campaign's folder read-only**:
   `can't create directory "<run directory>/campaign/shard-0001": permission denied`.
3. **`Run Campaign` over such a folder** ended at that point with the same raw line, and no
   point behind it was run: both rows of a campaign of two read `-`.

## What it does now

(Since issue 2057, the tenth round, the sentences of a point's folder call it `the point's
folder` and end with their one cure; `, or set another in Setup > Run Directory…` is said of
the session's run directory alone. The sentences below are quoted as this issue shipped them.)

The point is filed as one that **did not start**, in the words the seventh round gave a
read-only point folder that holds its files. Over the status bar and on the line above the
table, under `Status: Error` on red:

`ase: point shard-0001 of the campaign did not start: the run directory <run directory>/campaign/shard-0001 cannot be written: make it writable, or set another in Setup > Run Directory…`

and for the folder that is not there:

`ase: point shard-0001 of the campaign did not start: the run directory <run directory>/campaign/shard-0001 is not there and cannot be made, because <run directory>/campaign cannot be written: make that folder writable, or set another in Setup > Run Directory…`

and for a link that leads nowhere in the folder's place (a disk that is not mounted reads like
this; it said `couldn't open "…/shard-0002/bench.spice": no such file or directory`):

`ase: point shard-0002 of the campaign did not start: the run directory <run directory>/campaign/shard-0002 is a link to <its target>, which is not there: make that folder or remove the link, or set another in Setup > Run Directory…`

The Command window has the same reason. In the table the point reads exit code `-1` and no
results file, as every point that did not start reads since the seventh round. No deck is
handed to the simulator.

**A long path does not cost the cure.** The line in view (the Campaign form's note, the line
above the table, the line over the status bar) holds a reason of limited length (issue 1968).
Cut at its end, a point folder with a path of a workarea's length took `make that folder
writable, or set another in Setup > Run Directory…` off the line. A path now gives up its
middle first (`/home/…/campaign/shard-0001`), the cure stays whole, and the line ends with
`(the Command window has the whole reason)`, where the path is whole (row C3; row C3b: a path
with blanks in it).

**The point's netlist file read-only in a folder that can be written** said
`couldn't open "…/shard-0001/bench.spice": permission denied`. It now says
`ase: <run directory>/campaign/shard-0001/bench.spice cannot be written, the file is read-only: make it writable or delete it, or set another in Setup > Run Directory…`
over the status bar and above the table. `Re-run Point` there still files nothing as not
started and puts the table back as it stood: the point's earlier results are still there
(issue 1985). The cure followed (the file deleted): the point runs (row C4).

- **The cure followed right after the failure** (the folder made writable, `Re-run Point`
  pressed again with the windows as the failure left them, the row not selected anew): the point
  runs, the status reads `Ready` on green, the row names its results file, and neither line
  says the sentence any more (rows C1b and D1b).
- **`Run Campaign` over such a folder** files that point as not started, with the sentence in
  the Campaign form's note and over the status bar as for the seventh round's case, and goes
  on to its other points (row C5).
- A second session window on the same bench reads the status word it read, and nothing over
  its status bar (row D2).
- With the Campaign form open over Campaign Results, the table comes back above the form at
  the end of such a press, so the sentence above the table is in view (issue 2018).

## The cause

`ase::campaign_step` makes the point's folder and writes the point's netlist into it before it
hands the point to `ase::run_deck`, whose check of the folder (issue 1968) is what says the
sentence. With no file in the folder the netlist's own `open` failed first and its raw words
went up. The step now asks `ase::rundir_write_why` (the point's folder is the point's own run
directory) when that write has failed and the folder is what stands in the way, and files the
point as `ase::run_deck`'s refusal is filed (`ase::campaign_nostart`).

## Limits

- **`Run Campaign` over a point whose netlist file is read-only in a folder that can be
  written still ends there**, now with the sentence above instead of the system's line; the
  points behind it are not run. (An empty read-only folder costs that point alone.) What
  ended it stands over the status bar under `Status: Error` and as the first line of the
  Campaign form's note (row D3); it was in the Command window alone.
- The link's sentence is said for the session's own run directory too (Run, Netlist): a
  link that leads nowhere could never take a run.
- The sentence calls the point's folder "the run directory": it is the point's own (every
  point of a campaign runs in a run directory of its own), and these are the seventh round's
  words.
- A failure the disk does not explain (a full disk while the netlist is written) is raised as
  it was.

## Open (the user's to decide)

1. **`Run Campaign` no longer ends at such a point.** It files the point as not started and runs
   the others, as it does when the folder holds the point's files. The other way: end the
   campaign there, with the sentence.
2. (Settled on 2026-12-08, built in issue 2057: a point's folder has a sentence of its own that
   names the one cure.) **The second cure of the sentence, "or set another in Setup > Run Directory…"**, is the
   session's run directory. Followed right after the failure on the suite's bench (another
   folder typed in Setup > Run Directory…, OK, `Re-run Point` pressed again with the row still
   selected): both lines and `Status: Error` stand until the press; the point then runs in the
   new run directory, the status reads `Ready`, and the table is a new one there that holds
   this point alone: `1 of 2 points ran, 0 failed.`, the other row `-` (its results stay in
   the earlier run directory). `Run Campaign` there fills it. The sentence is the seventh
   round's, word for word, as the card chose. The other way: a sentence of its own for a
   point's folder, naming only "make it writable".
3. **The read-only netlist file**: the sentence is raised and the table is put back as it
   stood; a campaign ends at such a point. The other way: file the point as not started as
   well (the table would then read `-1` for it although its earlier results are on disk, and a
   campaign would go on).
4. **A look is owed.** Driven off screen in the user's form (their start line on a scratch copy
   of the workarea, a copy of their settings, `Load State` > `ngspice_state1`, a real campaign
   of two points with ngspice) at 1920x1080 and 1366x768: the sentence in both places, the row
   `shard-0001 27 -1 - - -`, the cure followed, the point run. The user's own eyes on their
   own screen have not seen it.

## Tests

`tests/headless/test_ase_rerun_point_empty_folder_2016.tcl` (registered in both lists), with the
fixture `tests/headless/campaign_point_fixture_2016.tcl`. Rows C read the product's answer and the
index file on disk and run on both arms; rows D press in the windows. The tip-of-the-day question
is `rerun-point-empty-folder-names-cure`.
