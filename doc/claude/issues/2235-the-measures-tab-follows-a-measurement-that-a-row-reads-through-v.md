# 2235 — The Measures tab follows a measurement that a row behind it reads through `v( )`

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-12 fix=taken open=2`

Item VA of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card
`older-the-measures-tab-keeps-an-expressions-old-figure-after-the-measurement-it-reads-through-v-was-given-another`
(-> `build`: "Follow a name inside `v( )` when a measurement of that name stands in front of
the row. As the campaign's table does"), answered by the user on 2026-12-10 ("just go with
your recommendation for all"); first written down as Defect H10 of the first batch's receipt
`R12-H-fix.md`. Receipt: `doc/claude/left_1915_batch/receipts/R12-VA-fix.md`; probes and
logs in `/home/analog/gbs15/R13/VA/`.

## What a user did and saw

In Outputs > `Measurements…`: `m1` = the Average of `v(a)`, and behind it `d` = an
`Expression over other measurements`, `2*v(m1)`. The bench run: the Measures tab shows a
figure under each. Then `m1` made a Minimum in the form, `OK`, and the bench NOT run again.

The Measures tab showed `not measured in this run` under `m1` and the OLD figure under `d`,
which the run had computed from the old `m1`. With `d` = `2*m1` (no `v( )`) both cells read
`not measured in this run`. The Value column of the Measurements form showed the same old
figure. The same on the code before the batch
(`/home/analog/gbs15/R13/VA/logs/today_2235.nogui.before.txt`).

Why: the simulator keeps a measurement's result as a vector called by the measurement's
name, and `v(x)` reads a vector called `x`: behind `m1`, `2*v(m1)` is made of that
measurement as `2*m1` is. The rule that says whether a run measured a row as it stands
(`ase::meas_standing`) follows the measurements a row is made of by their bare names
(`ase::meas_ref_words`), and that reader takes the argument of `v( )` out: a node is no
measurement. The campaign's table follows such a name since issue 2056.

## What it does now

1. **A row that reads a measurement in front of it through `v( )` is made of that
   measurement.** Where that measurement does not stand as it stood in the run (edited,
   switched off, or itself made of one that was), the row's cell reads

       not measured in this run

   in the Measures tab and in the Value column of the Measurements form, as the cell of the
   measurement itself does. The card's case: `m1` an Average made a Minimum, not run again:
   that sentence under `m1` and under `d`.
2. **In turn**: a row made of `d` (`e` = `3*d`, or `3*v(d)`) reads the same.
3. **A row of any Kind**: `top` = the Maximum of `v(m1)`, where `m1` is a measurement and no
   net of the bench, kept its figure too and now reads the sentence.
4. **Capitals and blanks aside**: `2*V( m1 )` behind a measurement typed `M1`.
5. **The bench run again: the figures are back**, both cells: after an edit, and after a
   measurement was moved or added in front (point 8). Also on a list that keeps a
   switched-off row of the same name in front (point 10).
6. **A row that reads the measurement AS ITS NET keeps its own sentence** (issue 2179: on a
   bench that has the net `a`, behind the measurement `a` the row `top` = the Maximum of
   `v(a)` has no figure and says why). That cell is as it was, word for word, also after `a`
   was edited.
7. **Both names of `v(a,b)` in an Expression** (the repair pass; the driver's ruling 1 on
   the second reading, `verify13_VA1.md` F3): the simulator files `d` = `v(m1,m2)` as
   m1 - m2, so `d` is made of both measurements, and reads the sentence after either was
   edited. A plain row whose Signal is `v(m1,a)` has no figure on either simulator, with
   or without the measurement (measured: `/home/analog/gbs15/R13/VA/decks/plain2/`), and
   keeps what the run said of it.
8. **A measurement the row reads NOW and did not read IN THE RUN**: one MOVED in front of
   the row since the run (`Up`, `Down`), one ADDED in front under a name the row reads, one
   that was switched off in the run and is on now. The next run gives the row another
   figure than this one did (`d` = `2*v(a)` was twice the net and becomes twice the
   average), so the row reads the sentence. The plain row beside it already did, by issue
   2179's own compare: the two now agree.
9. **A row that reads the bench's NET, then and now, keeps its figure** (the driver's ruling
   2; F1 of the second reading, made by the first pass of this issue). The finder asks what
   the rule of issue 2179 asks apart from the net (`ase::meas_shadow_pair`, called): the
   measurement reaches the deck, in the run or now, on the row's analysis, in the row's
   group of the deck. So an edit of the measurement leaves the row's figure where
   - the measurement was switched off in the run and still is (the deck held no such
     measurement: the row read the net);
   - the row reads another analysis (a measurement of the transient, a row on the AC
     analysis: the row reads the net of its own analysis);
   - the measurement is measured ON a spectrum and the row is a plain row stored behind
     it (the deck writes the plain row in front);
   and a row that had no figure in the run for a name that is no net keeps what the run
   said of it. A measurement switched off SINCE the run still takes the row's figure.
10. **The run's row is found by the ROW, and what it read is asked of the run's own copy**
   (the last pass; F1 and F3 of the closing read `verify13_VAc.md`, both made by the repair
   pass). The form takes a second row of a name while the first is switched off, so a kept,
   switched-off variant of a measurement is a list the product allows. With such a row in
   front (of the row's own name, or of the measurement's) the row behind read `not measured
   in this run` after every run: now it shows the run's figure, and the measurement that
   counts under a name is the one that reaches the deck (a switched-off row of the name is
   stepped over, in the run's list and in today's). And a row that is the same row by the
   product's own compare (`ase::meas_row_canon`) but stored in another text than the run's
   copy (`enabled 1` written out, a key the compare does not read, a blank behind the
   Expression's text: a state written by hand, by a script or by an older build) keeps its
   figure at a click on the row and `OK` with nothing typed.

The rule is one function (`ase::meas_standing`; the new finder is `ase::meas_v_front`), asked
by both readers through `ase::meas_shown`: `ase::ui::meas_tab_rows` (the tab) and
`ase::ui::meas_results_list` (the form's Value column).

## Limits

- **Only `v(<name>)`, and in an Expression `v(<name>,x)` and `v(x,<name>)`**, are followed,
  in a field of the row's Kind, capitals and blanks aside, with no letter, digit or
  underscore in front of the `v` (`ase::meas_row_reads_v`, how `v` and how `vargs`): not
  `vdb( )`, `vm( )`, `vp( )` (on an AC analysis the simulator reads the measurement through
  those too), not `i( )`. Such a row keeps the run's figure, as before. The campaign's
  table follows every word of a row; this rule is narrower. Open 1. The two-name form is
  followed in an Expression ONLY: a plain row's Signal `v(a,b)` has no figure on either
  simulator (`no such vector as 'v(n,n2)'`), with no measurement, with one called like
  the net and with one that is no net, so that row keeps the simulator's sentence.
- **Only a measurement that stands IN FRONT of the row**, in the list as it is now: behind
  the row the simulator has not made the vector when the row is read. **A measurement moved
  BEHIND the row, gone or given another name since the run leaves the run's figure**, which
  is then not this row's any more. Measured by the closing reader on stock ngspice: `n` =
  the Average of `v(n)` in front of `d` = `2*mean(v(n))`, then moved behind `d`, deleted or
  renamed: the tab keeps `8.154652e-01` (twice the average) where a fresh run gives
  `8.122999e-01` (the net); where the name is no net the fresh run gives no figure at all.
  From the row's side the three are one case: card N58, the user's by name (the next of
  these Limits). Nothing of it is built.
- **What a rename leaves is as it was**: after the measurement was given another name (the
  cure the sentences of issues 2136 and 2179 name) or deleted, a row that read it through
  `v( )` reads no measurement of today's list and keeps the run's figure until the next run.
  That question is the user's by name (issue 2136, Open; card N58) and nothing of it is
  built here. No word of the two sentences changed. A measurement given the name the row
  reads (another name before) counts as added in front: the two lists cannot tell them
  apart.
- **In a ring the row behind keeps its figure**: `x2` edited, `a2` = `b2+x2`, `b2` =
  `2*v(a2)`: `a2` reads the sentence and `b2` keeps the run's figure, as before this issue.
  `b2` is asked while `a2` counts as standing (the rule that ends two rows that read each
  other). A row that names a measurement behind it fails in the simulator anyway (and
  then shows the simulator's sentence, unless it is called like a constant of the
  simulator: Open 2).
- **This rides on choice 4 of issue 1768** ("A measurement edited after the run loses its
  number until the next run ... and so does a measure computed from it"), which is among
  that issue's builder's choices and waits for a ruling (`rule 1768` in the ledger). If
  that choice is ruled the other way, this issue goes with it.
- A name that is a net of the bench AND a measurement in front, read by an `Expression over
  other measurements`: followed (for that Kind the measurement is what `v( )` is for, issue
  2136).
- The mark needs the run's own list of measurements (the snapshot a run leaves in its run
  directory); a result with none shows what the measurement file holds, as before.
- Time, measured by the closing reader for 75 measurements (medians of eleven fills): the
  tab's rows are read in 82 to 118 ms where the rows read through `v( )` (82 to 87 ms where
  all read one measurement, 84 to 118 ms where each reads the one in front, 97 to 111 ms
  where 38 rows read two names each), against 46 to 60 ms before this issue for the same
  lists; with no row through `v( )` as before. The finder asks the rule of issue 2179
  twice for each such row.
- In the user's form (their start line, the bench `tb_bandgap`, `m1` = the Average of
  `v(vbg)` and `d` = `v(m1)+v(m1)` typed into the form, `Netlist and Run`, `m1` made a
  Minimum, `OK`; 1920x1080 and 1366x768, off screen): `1.169` and `2.337` after the run;
  then `not measured in this run` in both cells, and in both rows of the form's Value
  column while the form stood; `-0.02072f` and `-0.04144f` after the second run. On the
  code before the batch `d` kept `2.337` until that run.

## Open (the user's to decide)

1. **The other spellings** (`vdb(<name>)` and its family on an AC analysis). Options: (a)
   leave; (b) follow them where the row reads an AC analysis, by the list of spellings issue
   2179 measured.

2. **A measurement that fails and is called like a constant of the simulator** (`e`, `pi`,
   `c`, `kelvin`): OLDER, the same on the code before the batch and on both simulators,
   beside this issue and not built. Measured by the closing reader: `top` = the Maximum of
   `v(n2)`, then an Expression `v(nosuch)+1` under such a name. The simulator says `Error:
   RHS "v(nosuch)+1" invalid`; the deck's `print` of the name then finds the simulator's
   own constant, and the measurement file holds `e = 2.718282e+00`, `pi = 3.141593e+00`,
   `c = 2.997925e+08`, `kelvin = -2.73150e+02`. The Measures tab shows that figure with no
   word; under another name the row shows the simulator's failure sentence. A good row
   called `e` (`2*v(m1)`) shows its own figure. Options: (a) `refuse`: the Measurements
   form refuses such a name with one sentence that names the cure (recommended: the
   smallest change, and the figure can never be the constant); (b) `read`: the failure is
   read from the simulator's log and the cell says it; (c) `leave`.

(The card that stood here first, a measurement ADDED in front of a row since the run, is
built: "What it does now" 8.)
