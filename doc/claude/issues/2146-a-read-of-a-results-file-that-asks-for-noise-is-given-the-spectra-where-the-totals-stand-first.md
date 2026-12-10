# 2146 — A read of a results file that asks for noise is given the spectra, also where the totals stand first

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-09 fix=taken open=4`

Item T, part 1, of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of the
batch's decision page, answered by the user on the evening of 2026-12-09
(`a-noise-run-of-ase-l-what-the-run-plots-and-what-it-says`, option `plot`; look N of the tenth
round, findings F2 and F3; issue 2024, Limits and Open 6). This issue is the reader's half of
that card: `read_dataset()` in `src/save.c`, and nothing else. The run's plot (issue 2147) and
the plot button, Ctrl-R and Results > `Select…` (issue 2148) are the next parts of the same item
and are NOT built here. Read by a second reader (`/home/analog/gbs15/driver/verify11_T1.md`),
repaired, read again (`verify11_T1c.md`) and repaired once more on the driver's rulings
(`/home/analog/gbs15/R11/rulings11_T1.md`, `rulings11_T1b.md`). Receipt:
`doc/claude/left_1915_batch/receipts/R11-T-fix.md`; probes and logs in
`/home/analog/gbs15/R11/T/`.

## What a user did and saw

A noise analysis leaves two plots in a results file: the totals (`Integrated Noise`, one point:
`onoise_total`, `inoise_total`) and the spectra (`Noise Spectral Density Curves`, one point per
frequency: `onoise_spectrum`, `inoise_spectrum`). A run made in ASE-L writes the totals first.
On the bench `test_ac` (noise, output `v(out)`, input source `V4`, 10 points per decade from
1 Hz to 1 MHz) the file of a run holds `Integrated Noise` (10 variables, 1 point) and then
`Noise Spectral Density Curves` (11 variables, 61 points).

Whatever asked the engine for the noise result of such a file (`xschem raw read <file> noise`
typed in the Command window; the read a plot or a reload makes for a result noted as noise;
Waves > `Noise` of the main window and a graph whose `Sim type:` is `noise`, which the box of
Cadence mode refuses in the user's form and which load the file with `cadence_compat` off)
was handed the ONE point of the totals: the reader took both plots for such a request, first in
file order, and dropped the second at its other count of variables. The Waveform Viewer, asked
to show the run's file as noise (tried by look N of the tenth round and again here, with noise
given its place among the analyses a run shows, in memory), said

    wviewer: test_ac_ase.raw (noise) holds one point: no curve is drawn from it (a curve needs two points)

and drew nothing. Only a file whose curves stand first (a run made by hand with a `.noise` line
and `ngspice -r`) gave the spectra. ASE-L notes the file of its own last run as `op` and did
not get that far; but it notes a SAVED result of a noise-alone run as `noise`
(`ase::saved_viewtype`, older than this issue), so Results > `Select…` of such a saved result,
the plot button and Ctrl-R said that same line over an empty strip.

## What it does now

A read that asks for `noise` is given the spectra, whichever of the two plots stands first:

| the file holds, in this order | a read asking `noise` is given | before |
|---|---|---|
| totals, spectra (an ASE-L run; with an operating point, an AC sweep or a transient around them too) | the spectra: `frequency` first, every point | the totals, one point |
| totals, spectra, totals, spectra (two noise rows in one ASE-L run) | the spectra of both, a data set each | the first totals, one point |
| spectra, totals (a hand-made run) | the spectra | the same |
| totals and no spectra | the totals, one point | the same |
| no noise plot | nothing: the read is refused | the same |

On the look's file the read now answers 61 points, `frequency` from 1 Hz to 1 MHz, and the
vectors in the file's order (the saved device currents, then `inoise_spectrum` and
`onoise_spectrum`). Measured with the user's ngspice build and with the stock one (45.2): both
write the same two plot names and the same order for the same deck.

**What a designer sees of it in this part**: a saved result of a noise-alone run (Results >
`Save…`), opened again through Results > `Select…`, draws its two spectra on a logarithmic X at
the plot button and at Ctrl-R in the viewer, where it said `holds one point` over an empty
strip; the Value cells go on reading the totals. The last run itself, the run's own plot and a
saved result of noise WITH the operating point (noted `op`) are as they were: issues 2147 and
2148.

**A count that lies in a header** (the second reader's finding, repaired in the same issue): a
negative count of variables or of points, a count of variables beyond what can be indexed, and a
product of the two counts that the reader's arithmetic cannot hold are refused, in the header of
the plot that is read and of one that is stepped over. Before, such a file killed xschem (signal
11) or made a read that never returned, also for a read asking `op` over held totals. A count
of 0 is no such lie: a plot of no points is a result of no points, and a plot that is only
stepped over is stepped over whatever its header counts 0 of.

**A file that is cut** (a run stopped while it wrote) is NOT this issue's: what a binary results
file that ends before its count reads as is issue 0299, a question the user kept to rule
themselves, and the reader of a block is as it was (the header's count stands and the points
that are not in the file are made up; an ASCII block that is short refuses the read). See Limits.

Every other read gives what it gave: a read that names no type (it takes the file's first plot:
the totals, shown as an operating point), a read asking for `op` (the operating point when the
file holds one, else the totals: issue 1657), `dc`, `ac`, `tran`, a stepped run, an ASCII and a
binary file. The totals still read as Values in ASE-L's Outputs pane (`4.54m`, `42.77u` on the
look's bench): that pane takes them from the file itself and not through this reader.

The rule, in `read_dataset()` (written above its `integrated noise` arm): for a caller that asked
for `noise`, totals that stand before the first plot the read takes are held back and stepped
over, and so is every later totals plot of that file; a read that reaches the end of the file
with nothing taken and totals held back is made again with the totals answering. In a file whose
curves stand first the reader answers as it always did.

## Rows

`tests/headless/test_raw_noise_read_2146.tcl` (both lists of `tests/run_regression.tcl`):
groups A (the rule, both block forms, both read doors), B (curves first), C (totals only),
D (two runs in one file, in either order), E (the names of `.options sqrnoise`), F (every other
read of the same file), G (a file that is already loaded), H (the consequences below, as
built), V (the viewer's question `wviewer::one_point`, ASE-L's `ase::attach_dbs`, the totals as
the Outputs pane reads them), K (a binary block that ends before its count reads as it always did, held as issue
0299's unruled behaviour: the header's count, the whole points' values, no word), L (forty files
with a count that lies, each read in an xschem of its own under a time limit: refused, xschem
lives, the next read is whole; a count of 0 in a plot that is stepped over is stepped over and
the loaded table stays; a refusal at the step leaves the loaded table), S (a file
stock ngspice wrote, kept as `tests/headless/data/noise_stock_ngspice_2146.raw`: the names and
their order), R (display: a saved result of a noise-alone run, Results > `Select…`, the plot
button, Ctrl-R). Band M of `tests/headless/test_raw_ascii_point_bounds.tcl` held the old answer
in its `noise` cells: the cells the rule moves are now of kind `spectra`.

## Limits

- **Of ASE-L's own doors only a saved result of a noise-alone run asks for `noise`** (above).
  A run with noise alone ticked still reads its file with no type named (the totals, one
  point), empties ASE-L's strip and says `holds one point`; Results > `Select…` still lists the
  last run as `op`, and a saved result of noise with the operating point too; a file typed in
  the Waveform Viewer's own bar is read with no type named. Those are issues 2147 and 2148.
- **A script that asks the Calculator's evaluator for `noise` by name**
  (`calc::eval_text <text> <file> noise`) is given the spectra now: `onoise_spectrum` is a
  waveform there and `v(onoise_total)` an unknown token, the other way round from before.
  Nothing in the product passes `noise` by name: ASE-L's rows of totals are read with no type
  named and read as they did. `ase::optexport_datasets` answers `noise 2` for a file of two
  noise runs (it answered 1).
- **A file that holds several noise runs**: with the totals first (ASE-L's order) the spectra of
  every run are read, a data set each, as several AC or transient runs of one file are. With
  the curves first (made by hand) only the first run's spectra are read, as before: the totals
  behind them end the read (Open 1).
- **A file cut short inside the spectra** (a run stopped while it wrote), totals first: the
  totals used to answer. Now it is read as a cut file of any analysis always was (issue 0299):
  an ASCII file is refused (the viewer keeps what it showed); a binary file is read at its
  header's count and the points that are not in the file are made up (all zeros, or the last
  whole point repeated), so a spectrum cut at point 30 of 61 reads as 61 points whose tail is
  flat, with no word from the reader. The Waveform Viewer's own line for a file that ends early
  (issue 2064) is said at a reload as before. What such a file should read as is the user's to
  rule in issue 0299 (Open 2); nothing of it is built here.
- **A count that is only too LARGE and fits** (`No. Points: 400000` over 61 points): read as it
  always was (the bytes of what follows are read as points, the rest are made up). A product of
  the two counts beyond 2,147,483,647 values is refused, also for a file that truly holds so
  many (a block of more than 17 GB): such a block was garbled before where it was stepped
  over, and read where it was the plot asked for and memory held it.
- **A plot whose header counts 0 variables**: stepped over where it is not the plot asked for,
  as before; refused where it is the plot asked for (it killed xschem before when variable
  lines stood behind the count, and was refused at its block when none did), and the results
  that were loaded stay. A NEGATIVE count of variables or of points refuses the whole file
  wherever it stands (before: a read that never returned, a dead process, or a table of -5
  points) and, as a line with no number does, clears every loaded result.
- **A count of 0 points** is no refusal: such a plot is a result of no points, as before (a
  simulator writes one for a run that was stopped). Totals first with spectra of no points
  answer a spectrum of no points, where the totals answered.
- **A header line that cannot be read** (`No. Points:` with no number, or a negative count) in
  the spectra's own header or in a plot behind them, totals first: the totals used to answer
  and what was loaded stayed; now the read goes on to the end of the file, the file is refused
  and EVERY loaded result is cleared, another file's too, as a read of the same file with its
  totals taken out always did (the reader's older rule for any header it cannot read; Open 4).
  Hand-made files only.
- **Totals whose ASCII block is damaged** used to refuse the read; they are stepped over and the
  spectra behind them are read. An ASCII block with CRLF line ends cannot be stepped over
  (issue 0300): the totals answer, as before.
- **A plot whose whole name is the word `noise`** behind the totals is taken where the totals
  used to answer (no simulator writes one; the same was accepted for `op` in issue 1657).
- **A casemode line inside the totals' own header** is not recorded for a read that is given the
  spectra.
- A read that names no type is not changed: of a totals-first file it still takes the totals and
  shows them as an operating point.
- **A results file written before this change** is read by the same rule (nothing in a file
  changed, only which of its plots a noise read is given). A session log that holds a typed
  `xschem raw read <file> noise` of a totals-first file replays with the spectra where the
  session that wrote it had the one point.

## Open (the user's to decide; 1 and 3 were taken by the driver for the night of 9 December, as the user asked)

1. **Several noise runs in a file whose curves stand first** (made by hand; no run of ASE-L
   writes one): the first run's spectra, as before (built: such a file is read exactly as it
   was). The alternative: every run as a data set, as a totals-first file now gives; it changes
   what a hand-made file with several runs gave.
2. **A binary file that ends before its count** is issue 0299, which the user kept to rule
   themselves ("decide the 23, leave 0861 and 0299 for me", issue 0807): NOT built, the reader
   of a block is as it was. The answers on file and of this round: refuse the read, as the ASCII
   arm does; the split of issue 0299 (refuse where nothing can be kept, keep the points read
   otherwise); keep the whole points and say one sentence (built and measured in this round,
   then taken out: kept as `doc/claude/left_1915_batch/receipts/R11-T-kept-say-0299.patch`, the cure alone on
   this commit's `src/save.c`, `patch -p0` from the tree's root); for noise only, fall
   back on the totals where the spectra are cut.
3. **Two noise runs, totals first, are two data sets** (built), as two AC runs of one file
   are. ASE-L's own form holds one noise row, so such a file is a state written by hand or a
   deck. The alternative: the first run's spectra alone.
4. **A header that cannot be read clears every loaded result** (older; left): the alternative
   is a refusal that gives back only what the failed read took. Not built: the rule is pinned
   by rows and comments of issue 1657, and the cure is not small in them.
