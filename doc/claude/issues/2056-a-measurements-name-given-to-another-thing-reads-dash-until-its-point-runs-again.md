# 2056 — A measurement's name given to another thing reads `-` until its point runs again

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-09 fix=taken open=3`

Item K of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`measurement-name-used-again-shows-the-earlier-value-under-the-new-meaning` -> `hold`: "A value
is kept under a name only when the definition is the one its point was run with. A name whose
meaning changed reads `-` until its point runs again."; issue 2017, Limits and Open 4). The
receipt is `doc/claude/left_1915_batch/receipts/R10-K-fix.md` (its `## Repair pass` for the
second reading); probes and logs are in `/home/analog/gbs15/R10/K/`.

## What a user did and saw

A campaign of two points ran with one measurement, `vavg`. Then, in the Measurements table,
`vavg` was renamed and a new measurement given the name `vavg` (or the definition of `vavg` was
changed under its name: another signal, another kind). In Campaign Results the first row was
selected and `Re-run Point` pressed. Measured on the code before this change, on a stand-in
simulator (the suite below, run on that code):

- The row that was NOT run again showed, under `vavg`, the value its own run had taken under
  that name: `shard-0002 2 0 shard-0002/bench_ase.raw - 5`. That `5` is the earlier
  measurement's value, standing under the new meaning beside the first row's new figure, and
  nothing marked it.
- A measurement MADE OF another (Kind `Expression over other measurements`, `c = 2*a`) kept its
  earlier value when `a` was given another meaning: with the bandgap bench and ngspice, `a`
  from Average to Maximum, the row not run again read `2.317472e+00` under `c`, twice the
  AVERAGE, under a `c` that is now twice the maximum (2.54422).

## What it does now

**A value stands under a name only when the name means what it meant when the point ran.** The
row that was not run again reads `-` under the name whose meaning changed, and keeps its exit
code and its results file: `shard-0002 2 0 shard-0002/bench_ase.raw - -`. The row that was run
again holds its new figure.

- **A measurement made of another reads `-` too** when a measurement it names was given another
  meaning (or is no longer there), through other such measurements as well (`d = c + 1`,
  `c = 2*a`, `a` changed: `a`, `c` and `d` read `-`). A measurement it does not name may change
  without cost to it. A name is looked for in every field of the row but its Kind, its
  Analysis and its handle: a measurement called `max` beside a row of Kind Maximum, one
  called `tran1`, cost their neighbours nothing. A name inside `v( )` or `i( )` counts: the
  simulator reads `v(a)` as the vector called `a`, and a measurement's result is one, so
  `d = 2*v(a)` behind a measurement `a` is made of that measurement and reads `-` when `a`
  was given another meaning.
- **A spectrum follows the Resample rows in front of it.** A row of Kind `Resample onto a
  uniform time grid` feeds every producer row behind it (FFT, PSD, Spectrum, Fourier); none
  of them names it. Such a row put in front of a spectrum (the product's own caution on an FFT
  asks for it), taken away, changed, or moved behind it: the spectrum and every row `on` it
  read `-` in the rows not run again. A Resample row put behind the spectrum leaves it. With
  the bandgap bench and ngspice, `pk` = the Maximum on an FFT of `v(vbg)`: before, the row not
  run again kept `1.19018e+00` under measurements that give `1.18554e+00` for that point.
- **One sentence for the press**, in the Command window (with the user's keys Alt+F5 brings that
  window to the front), when cells of the other rows read `-` for this cause:
  `ase: 1 other point of the campaign ran before a measurement's definition changed, so its cells under that measurement (and under one made of it) read - in the table: press Re-run Point on that row, or Run Campaign`
  (`ase: 2 other points of the campaign ran before a measurement's definition changed, so their cells under that measurement read - in the table: press Re-run Point on those rows, or Run Campaign`).
  The words `(and under one made of it)` stand only when such a cell is in the table (a
  measurement whose own text is as the point ran it). Once per press, at every press while
  such cells are in the table, a press that starts nothing included; none when there is none.
  The cure followed (`Re-run Point` on such a row): the row holds its figure.
- **The value is not lost, it is not shown**: with the measurement set back as the point ran it,
  the earlier value shows again the next time a point is run again (the table is built then).
- **What is no change of meaning** keeps the value: the name written in other letters' case
  (the simulator folds names), the row's switch `enabled`, a field that holds nothing, a blank
  behind a field's text, the fields in another order.
- **Two sessions of one bench on one run directory**, each with its own measurements: the
  table is written by the session that ran a point last, and a value stands only where that
  session's definition of the name is the one the point ran with.
- **Two measurements of one name** (a state written by hand; the Measurements form refuses the
  second): the simulator runs the first row of a name, so the first column holds the value
  and the second reads `-`. Before, the second column showed the first one's value.
- **Every session window on the run directory shows it** (the join with issue 2088): the
  Campaign Results of a second session window is painted when the point starts again and
  when it has ended, and reads the file's rows, `-` under the changed name in the rows not
  run again and never their earlier figure, also when it showed no table before the
  campaign (it is built in place) and when it is minimized. The sentence is said once per
  press, in the Command window, not once per window (rows D2 to D4).
- A measurement added, renamed or removed reads as issue 2017 left it (a new or renamed column
  `-` in the rows not run again, the other columns kept; nothing is said of those).
- **A press that starts nothing** (the point's folder cannot be written, the simulator's file
  is no program) leaves the other rows as the table's file held them, when that table has
  today's columns: nothing ran, so nothing of another point is judged anew. After a rename or
  an added measurement the table is written anew under today's columns, as before this
  change. The sentence is said at such a press too when cells of other rows already read `-`
  for a changed definition (it is true then), and not when the rows were left with their
  figures. The pressed row is the one of a point that did not start.

**How.** Each point's folder holds, beside its measurement file, a record of the definitions the
point was run with: the file `measurements.defs` (one comment line, then a line per enabled
measurement: its name and its definition), written when the point's simulator has been started
and read when a row of the table is built. A definition is the measurement's row without its
name and its `enabled` switch. A measurement names another when a word of its definition is
that one's name.

**A campaign run before this change holds no such record, and reads as it did.** Nobody knows
what its values meant, so none is taken away: at `Re-run Point`, started or not, the other rows
are, in the table's file `campaign/index.tsv`, byte for byte what they were (measured on a
copy of a campaign really written by the code before: after a press that started nothing the
other row's line is the same and the pressed row reads `-1`; after the point ran the whole
file has the checksum it had before any press). The hold therefore reaches a point
from its first run by a build with this change. Over folders with no record a changed
definition still shows the earlier value under the new meaning, as the code before always did:
`Run Campaign` once gives every point its record.

## Limits

- **Two builds on one run directory**: a point last run by a build without this change is shown
  as that build left it. Its folder keeps the record of its run before (that build does not
  know the file), so a definition changed for that run and changed back afterwards shows that
  build's figure under the earlier definition.
- **The same meaning written otherwise reads `-`** (a blank inside the signal, brackets around
  it, the signal in other letters' case, a field the kind does not read): safe, never a wrong
  value.
- **A point's figures stay as its own run computed them**: a later change of what a formula
  means in the program reaches a point when it runs again.
- **A row that reads a NET through `v( )` or `i( )` reads `-` in the rows not run again when
  a measurement of that name is among the measurements and its definition changed**: where
  that measurement stands in front of the row, the simulator reads the measurement there,
  not the net; where it stands behind the row, the `-` is one too many. Safe either way; the
  cure works. (A measurement called `vbg` beside others of the signal `v(vbg)`: when `vbg`
  changes, they all read `-`.)
- **A `-` too many, where a name stands that is no measurement there**: a measurement called
  like a function in front of a bracket (`sin` beside `sin(q)`) or like a net inside another
  function (`out` beside `vdb(out)`): its neighbours follow it when it changes. Safe; the
  cure works.
- A Resample row of ANOTHER analysis in front of a spectrum counts as in front of it; and
  the sentence says "a measurement's definition changed" also when the measurement a cell is
  made of was removed, or a Resample row was added.
- The cost of building the table grows with the number of measurements, not with the chains
  among them: each measurement is judged once against a point's record and the answer is
  remembered by the record's and the measurements' text (40 points and 75 measurements:
  `Re-run Point` takes about half a second here beyond the simulator's time).
- **The sentence is in the Command window alone**; the line above the table (item W's) does
  not say it (Open 2).
- The definition is the measurement's row: what else moves a value (the analysis' own settings,
  a design variable) is not looked at, as before.
- A point that did not start keeps the record its folder held: it still belongs to the results
  in that folder.
- **A record that does not read as it was written** (other text in the file, an empty file
  after a full disk): the cell reads `-` and leaves the table's file at the next press that
  starts a point; nothing is said of it. A press that starts nothing leaves the row. A record
  made read-only by hand is removed and written anew when its point runs.
- Histogram and Scatter count only the rows that hold a value.

## Open (the user's to decide)

1. **A campaign run before this change keeps its values** (card `Confirm K-C1`). The other way:
   such rows read `-` until their points run again; that takes the figures out of the table's
   file at the first `Re-run Point` (they stay in each point's own measurement file), and a
   campaign of N points costs N-1 simulations to see again.
2. **The sentence on the line above the table of Campaign Results as well** (card `Open K-P1`;
   recommended: yes, in a later round; the line is item W's).
3. A look is owed (the cards of the receipt): driven off screen in the user's form at 1366x768;
   the user's own eyes on their own screen have not seen it.

## Tests

`tests/headless/test_ase_campaign_meas_meaning_2056.tcl` (registered in both lists), with the
fixture `tests/headless/campaign_point_fixture_2016.tcl`. Rows M read the table's file on disk
(before a press, after a press that started nothing, while the point runs with the simulator
held, after the point ended), the points' own measurement files and their records (read by the
suite, not by the product) and run on both arms; row D presses in the windows; rows D2 to D4 are
the join with issue 2088 (a second session window on the run directory: shown, built in place,
minimized). The tip-of-the-day question is `campaign-value-only-under-its-own-meaning`.
