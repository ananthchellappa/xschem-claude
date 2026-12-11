# 2179 — The row behind a measurement called like its net shows no figure, on any simulator, and its cell says why

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-10 fix=taken open=3`

Item H of the twelfth round of the batch `doc/claude/left_1915_batch/`: the card
`on-a-stock-simulator-the-row-behind-a-measurement-called-like-its-net-shows-a-wrong-figure`
(-> `dash`: "ASE-L itself shows `-` with the cause in the reading row's cell, on every
simulator ... An Expression row is left as it is"), answered by the user on 2026-12-10 ("just go
with your recommendation for all"); issue 2136, Open 2, and Defect M4 of the eleventh round's
receipt `R11-M-fix.md`. The receipt is `doc/claude/left_1915_batch/receipts/R12-H-fix.md`;
probes and logs are in `/home/analog/gbs15/R12/H/`.

## What a user did and saw

Outputs > `Measurements…` on the bench `tb_bandgap`: `pre` = the maximum of `v(vbg)`, `vbg` =
the average of `v(vbg)`, `top` = the maximum of `v(vbg)`, `e` = `v(vbg)+v(vbg)` (Kind
`Expression over other measurements`), in that order. A run, and a campaign of two points.

A measurement's result is kept by the simulator as a vector called by the measurement's name,
and `v(x)` reads the vector called `x`: behind the measurement `vbg`, `v(vbg)` is the
measurement, not the net. What the two simulators then file for the first point (measured in
the user's form at 1366x768, their start line, a copy of their settings; the result files read
by a second program):

| simulator | `pre` (in FRONT) | `vbg` (the average) | `top` (behind) | `e` |
|---|---|---|---|---|
| the user's build | 1.34623e+00 | 1.16865e+00 | no line: `-` | 2.337292e+00 |
| a stock ngspice 45.2 | 1.341345e+00 | 1.161189e+00 | **1.161189e+00** | 2.322378e+00 |

On a stock simulator the Measures tab, the campaign's table, its Distribution and its Scatter
showed THE AVERAGE under `top`, where the net's maximum (what `pre` reads) is meant, with
`Status: Ready` on green. The only word was the sentence of issue 2136 in the Measurements
form, at the row `vbg`.

## What it does now

- A row that reads a net behind a measurement called like that net has NO FIGURE in ASE-L,
  whatever the simulator filed (`ase::meas_name_shadowed`; the rule is `ase::meas_shadow_pair`,
  which the form's sentence of issue 2136 asks too: the measurement reaches the deck and is
  called like a net of the bench; the row reaches the deck IN THE SAME GROUP of it, reads the
  same analysis, is no `Expression over other measurements`, and reads that name with a
  spelling the simulator takes for the measurement).
- **The spellings** (`ase::meas_row_reads_v`), measured with ASE-L's own deck lines on a stock
  ngspice 45.2 and on the user's build: behind a measurement `n2`, `v(n2)`, `vdb(n2)`,
  `vm(n2)`, `vp(n2)`, `vr(n2)`, `vi(n2)` and the bare name `n2` are all filed with the
  measurement's figure by the stock simulator, and with nothing by the user's build; in
  front of the measurement each reads the net (the figures agree with a reading of the raw
  file). A spelling is judged ONLY WHERE IT IS THE WHOLE OF A SIGNAL FIELD, with no blank
  inside, capitals aside: `v(<name>)` and the bare name on any analysis; `vdb( )`, `vm( )`,
  `vp( )`, `vr( )`, `vi( )` on a row of an AC analysis. Only the fields of the row's Kind are
  read. Everything else gives no figure on either simulator IN FRONT of the measurement
  either (the `vdb` family in a transient, a blank inside as in `v( n )`, a function or a
  difference around it as in `abs(v(n))`, `db(v(n2))`, `v(n)-v(a)`, a `par('...')`,
  `v(n,a)`): the measurement is not why such a row has no figure, and its cell keeps the
  simulator's general words (`the simulator did not report this measurement: ...`).
  `i(<name>)` is a source's current.
- **The deck's groups** (`ase::meas_deck_group`, which the deck's writer
  `ase::backend::ngspice::meas_block` sorts its rows by): the rows of the analysis's own plot
  are written first, then every plot-making row (FFT, Resample, PSD, Fourier) with the rows
  measured ON it. A row stands behind a measurement for the simulator only inside one group:
  behind a measurement that is measured on a spectrum, a plain row stored after it is written
  FIRST and reads the net, so it keeps its figure (measured on both simulators: the net's
  maximum, as the raw file reads). A row that makes a plot is in no group.
- After a run the row's cell in the Measures tab, and in the Value column of the Measurements
  form, reads (`ase::meas_results`), with what the row reads as it is typed there:
  `- (behind the measurement 'vbg', v(vbg) is that measurement's result, not the net vbg: to read the net here, give 'vbg' another name)`
  The same on both simulators, word for word. The column shows its first words (`- (behind
  the` in the Measures tab at 1366x768); the pointer rested on the cell shows the whole (the
  Measures tab's own tip of a cell that is cut; the form's list has that tip now too:
  `ase::ui::tip_attach` in `ase::ui::measurements_dialog`), and the run's report in the
  Simulation Log holds it whole behind `top:`.
- The campaign's table reads `-` under such a row (`ase::campaign_index_row`), in its file
  `campaign/index.tsv` and so in Campaign Results, its Distribution and its Scatter.
- `pre`, `vbg` and `e` read what they read before. An Expression row is left as it is: for
  that Kind the measurement is what the name is for.
- **Only where the bench has a net of that name** (`ase::meas_result_nets`). A net is a name in
  a NODE POSITION of the bench's netlist (`ase::netlist_node_names`: the nodes of its top-level
  cards and its globals); a word of a source's value (`dc`, `pulse`, `1u`), a model's or a
  cell's name and a parameter are no nets. The netlist is the one ASE-L has in hand, and where
  none is in hand (a new session, a sheet edited since the run) the file `<cell>.spice` that
  lies BESIDE THE MEASUREMENT FILE: in the state's run directory, or, for a state that names
  none (every state until Setup > `Run Directory…` is used), in the netlist directory the run
  was made in (`ase::meas_result_dir`). Nothing is netlisted for it and no folder is made; the
  file is read once for one asking of what a run measured. A name that is no net (`m1` = the
  average of `v(out)`, then `d` = the maximum of `v(m1)`) is a measurement a later row USES:
  its figure is shown as before.
- **Export for Optimizer**: the pack carries the bench's nets (the key `meas_nets` of its
  frozen bench) and, in its manifest, the cause for every such row (`behind`); the pack's own
  script reports that row as failed with the cause and hands the optimizer no figure for it,
  on a stock simulator as on the user's build, with exit code 1 (`ase::optexport`,
  `src/optexport_measures.py`). A pack exported before this holds neither and reads as it did:
  export it again.
- The cure followed (the measurement renamed `vbg_avg`, or `top` moved in front of it), before
  the bench is run again: `top` reads `not measured in this run` in the Measures tab (the figure the run filed
  under its name is the measurement's, not this row's as it stands now: `ase::meas_standing_own`),
  and `-` in the campaign's table for the points not run again, which the line above the table
  counts (issue 2181's rule: a measurement that stood in front of a row and does not now). Run
  again, `top` reads the net's maximum on both simulators (measured in the user's form:
  1.341345e+00 on a stock ngspice 45.2 and 1.34623e+00 on the user's build, the figures of
  `pre`).
- The dash under such a row is no "changed meaning": the count of issue 2135 does not count it.

Suites: `tests/headless/test_ase_meas_behind_net_dash_2179.tcl` (rows `H2179-N` the finder,
`H2179-R` the reader of a run over the lines each simulator files, `H2179-C` the campaign's
table on disk behind a stand-in simulator, `H2179-G` the Campaign Results window and the tip
of the form's list, read from the balloon on screen) and
`tests/headless/test_ase_meas_behind_net_deck_2179.tcl` (rows `D` the deck's groups, `S` the
spellings, `W` the node positions, `Z` a state with no run directory, `T` the netlist file
read once, `K` the pack and its own script, `X` both simulators started on a small RC deck of
ASE-L's own lines, each figure held against a reading of the raw file, `L` every spelling
that is NOT judged, once in front of the measurement and once behind it, on both simulators;
a simulator that is not there is named in a `skip:` line).

## Limits

- The campaign's table says `-` and no more; the cause stands in the row's cell of the Measures
  tab and of the Measurements form, and in the form's sentence at the row called like the net
  (issue 2136). No second sentence was built at the reading row of the form's note (the card's
  option `say-both`, not chosen): while the row is typed nothing is said at it; after a run its
  cell says it.
- **The form's sentence of issue 2136 is not widened**: it says `reads v(<name>)`, word for
  word, and names only the rows typed so. A row that reads the net as `vdb( )`, `vm( )`,
  `vp( )`, `vr( )`, `vi( )` or by its bare name gets the dash and the cause after a run, and
  no word in the form while it is typed. The deck's groups hold for the sentence too.
- The deck is as it was: the simulator still files the measurement's figure under the row's
  name on a stock ngspice, and a script that reads `<cell>_ase.meas` itself reads it (the
  card's option `own-name`, not chosen).
- Where the bench's nets are not known the row shows what the simulator filed, as before.
  That is: no netlist in hand AND no file `<cell>.spice` beside the measurement file (the
  netlist file deleted from the run's directory, a saved result's folder that holds none, a
  run made by another tool).
- What `ase::netlist_node_names` leaves out, so that a net of that kind is not known as one
  unless it stands in a node position of another card too: the substrate of a four-node
  bipolar; the controlling nodes of an `E` or `G` card behind `poly( )`, `and(2)`, `pwl(1)`
  and the like; the nodes of the cards whose letter it gives no nodes (`A`, `K`, `P`, `Y`);
  the cards of an included file; a net inside a subcircuit; and every net of a netlist whose
  top level is itself a `.subckt`.
- **Which spellings are judged**: `v(<name>)` and the bare name where they are the whole of a
  signal field with no blank inside, and `vdb( )`, `vm( )`, `vp( )`, `vr( )`, `vi( )` so on a
  row of an AC analysis; no other spelling, and no other analysis for the five.
- Results of a run, then the net given another name on the sheet and `Netlist` pressed with
  no run: the nets are those of today's netlist, the old name is no net of it, and the row
  shows the figure the simulator filed in that run (on a stock ngspice the measurement's)
  until the bench is run again.
- A row measured ON a resampled plot behind a measurement of the analysis's own plot is in
  another group and is not judged: both simulators file nothing for it (measured), and its
  cell says the simulator's general words.
- A table's file written before this issue holds the figure and is read as it is: it is
  written anew, with `-`, by the next press that runs a point (`Re-run Point`, `Run Campaign`).
- Only rows of the same analysis, and a net at the bench's top level.
- The cure renames the measurement, not the rows that USE it: an `Expression over other
  measurements` that read it through `v( )` on purpose (`e` = `v(vbg)+v(vbg)`) reads the net
  after the rename, a whole waveform: no figure, and the run's measurement file holds the
  vector's printout, until the Expression is given the new name too. Older than this issue
  (the form's sentence of issue 2136 names the same cure).

## Open

1. The words in the cell (the dash first, then the cause, then the cure): mine, for the
   user's eye.
2. The campaign's table has no place for a cause: a `-` there looks like a point that produced
   nothing. Say the cause on the line above the table too (one more sentence there), or leave
   it to the Measures tab and the form? Not built: the card names the cell.
3. An optimizer that was handed a figure for such a row by an exported pack is handed none
   now (the pack's script ends with exit code 1 and the cause): confirm.
