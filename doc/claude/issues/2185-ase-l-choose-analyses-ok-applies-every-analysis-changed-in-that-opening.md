# 2185 — ASE-L: `OK` of Analyses > `Choose…` applies every analysis changed in that opening

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-11 fix=taken open=5`

Item J of the twelfth round of the batch `doc/claude/left_1915_batch/`: the card
`choose-analyses-applies-at-ok-only-the-analysis-shown` of the batch's decision page, answered
on 2026-12-10 with `build` ("`OK` applies every analysis changed in that opening") under the
user's words "just go with your recommendation for all". Found at the rehearsal of the
eleventh round's look cards (part c, F1); older than that round. Receipt:
`doc/claude/left_1915_batch/receipts/R12-J-fix.md`. Suite:
`tests/headless/test_ase_choose_applies_all_2185.tcl`.

## What a designer did and saw

Analyses > `Choose…`; click `op` and untick `Enable`; click `ac` and untick it; click `op`
again: the form shows its `Enable` unticked. `OK`: in the Analyses pane `ac` is unticked and
`op` is STILL ticked, and nothing is said (row J2185-C1 on the code before this issue:
`op=1 ac=0 tran=1`). With three analyses unticked in one opening only the one shown last was
changed. The form remembers what was changed on an analysis left behind and shows it on
coming back (issue 1445); `OK` wrote only the analysis shown, a rule kept on purpose in
September ("no hidden multi-type writes") that the user's choice now replaces.

## What it does now

- `OK` applies every analysis changed in that opening: the one shown and every other one on
  which something was typed, ticked or unticked, or whose noise table was changed, each in
  its own row, in one step (`ase::ui::chana_ok`, `ase::ui::chana_changed`,
  `ase::ui::chana_ok_others`). The card's steps leave `op` and `ac` both off, in the session,
  in the Analyses pane's `Enable` boxes and in the state file after Save State (rows
  J2185-C1, C2). A value typed on `tran` and another on `ac` are both written (row J2185-C4);
  two rows of one type each take their own value (row J2185-C8); an analysis the bench does
  not hold yet, ticked and left behind, is added (row J2185-C7), and one that is left
  unticked (ticked and unticked again, nothing typed) is not a change and adds no row (row
  J2185-C10). **Changed is "ticked, or a value typed"**: values typed for an analysis the
  bench does not hold, never ticked and left behind, are written as a switched-off row, as
  they are when that form is the one shown at `OK` (row J2185-C11). A
  noise source put in the noise table of `tran` is written when `OK` is pressed on `ac` (row
  J2185-C9).
- An analysis that was only looked at is not written: its row comes back byte for byte, and
  no row is added for a type that was only looked at (row J2185-C5).
- Every changed analysis is judged as the one shown is judged (an enabled analysis must be
  one the deck can carry). **One that is refused stops the `OK`, and nothing of the opening
  is written**: the form stays and shows THAT analysis, with what was changed on it, its
  sentence in the form's line and the keyboard in the field, as when it is the one shown.
  Example (row J2185-C6): `tran` on with its stop time emptied, then `ac` unticked, `OK`: the
  form shows `tran` and says `This tran analysis needs a value for 'Stop time (s)'.`; `ac`
  is still on in the bench. The field filled, `OK`: both changes are written.
- `Cancel` and the close corner write nothing, as before, and a new opening starts from the
  bench (row J2185-C3); Escape is the form's `Cancel`, as before.
- With nothing changed on another analysis, `OK` does exactly what it did.
- **A form that is out of date writes nothing** (the repair pass of 11 December 2026, the
  second reading's F1). The form is not modal: with it up a row can be deleted, added or
  switched in the Analyses pane, a state can be loaded, a script can write. The form keeps
  the bench's analyses as its opening found them, WHOLE (every row with its values), and
  `OK` asks: when they are not what was kept, nothing is written (not the analysis shown,
  not a remembered one), the form closes as by `Cancel`, and the session window says why as
  a door that did nothing does (`ase::ui::door_refused`): `ase: the analyses of this bench
  changed while the form Choose Analyses was up: nothing of the form was applied; open
  Analyses > Choose… again` in the Command window and over the status bar, with `Status:
  Error`. What was typed is not carried over. **The line over the status bar is true at
  every moment** (the last pass): it is taken down by the opening it asks for (rows J2185-S4,
  S5), by a Session > `Load State` that went well and by the next write of the bench's
  analyses from the pane (its `Enable` box, its `Delete`) (rows J2185-S11, S12); said while a
  run or a campaign of the session goes, it leaves the run's status word, never `Error`
  over a run that is going (row J2185-S13); the run's end takes the line down, as it takes
  every line down, and the sentence is then in the Command window alone.
- **Session > `Load State` and the Analyses pane's `Delete` close a form that they have put
  out of date**, at that moment, as by `Cancel`; with the same sentence when the form held
  a change, without a word when it was only looked at (rows J2185-S1, S2, S3, S6). A state
  whose analyses are value for value the bench's leaves the form up.
- `Options…` and the table of an analysis's ports write into the bench at their own `OK`:
  that write is the form's own and the form stays good (rows J2185-S7, S9). **On a form
  that is out of date they write nothing either**: their `OK` says the same sentence and
  closes the form, exactly as the form's own `OK` does (rows J2185-S8, S10; the last pass).

## Rows

`tests/headless/test_ase_choose_applies_all_2185.tcl`, both lists. Red on the code before
this issue (the suite with a copy of that source folder as `XSCHEM_SHAREDIR`): J2185-P1 (no
such proc), C1 (`op=1 ac=0 tran=1`), C2 (`op=1 ac=1 tran=0`), C4, C5, C7, C8, C9 (only the
analysis shown was written), C6 (`OK` wrote `ac` and closed the form; the `tran` change was
dropped). G1 and C3 are guards. The rows of the repair pass: S1 and S2 (the second reader's
steps: a remembered change written into a row never in view after a Delete in the pane, and
into a state loaded under the form) and C10 are red on the copy as first handed back; S3
(the row SHOWN deleted, then `OK`: its form written over the other row of that type) and S4
(a script writes the bench under the form, `OK`) are red on that copy and on the code before
this issue, where the fault is older; S1, S4 hold that the netlist's analysis lines are the
bench's own afterwards. S7 and S9 are guards (the form's own `Options…` and ports table
keep a good form good; each seen red with its retake line taken out). The rows of the last
pass, red on the copy as it stood before it: S8 and S10 (the two other doors of a form out
of date wrote; red on the code before this issue too), S11, S12, S13 (the line over the
status bar), C11 (values typed for an analysis the bench does not hold were dropped). Two rows of `tests/headless/test_ase_dialogs.tcl` pinned the
rule this issue replaces and are turned, with the reason beside each: GR5g ("OK writes the
visible type alone") and GR6e ("one OK writes ONE type").

## Limits

- **Each changed analysis is judged against the bench as it is stored**, not against the
  other changes of the same `OK`. A rule that spans two rows is judged with the other row as
  the bench holds it; the run's own check judges the bench as it is written, as before.
- **A row of a type this simulator does not offer** is not applied when it is not the one
  shown (shown, `OK` refuses it as before); the other changes are applied.
- **`Options…` and the tables of the ports and of the matrix** write into the bench when
  their own `OK` is pressed, as before. The two tables are closed when the form is put on
  another analysis (as at a click on another analysis), which an `OK` with another analysis
  changed now does too.
- The form is put on each changed analysis in turn while `OK` judges it, and back on the one
  shown; with all accepted the form closes at once.
- **The bench's analyses changed under the form by any road: nothing of the form is
  written** (above), and what was typed in it is lost with a sentence; it is not carried
  over to the rows that took the old ones' places. The comparison is of every row's keys and
  values in their order: a row switched off and on again in the pane leaves the form good;
  a row whose value was rewritten with the same content in another spelling of a nested
  table (a hand-edited state) can read as changed, and the form is then refused.
- The ports table's `OK` with nothing changed in it appends a switched-off row of its type
  to a bench that holds none (older, the same before the round; Open 5).
- A value typed for an analysis the bench does not hold and then emptied again is not "a
  value typed" (an empty field adds no row).
- A form closed by `Load State` or `Delete` whose only change was a noise table says
  nothing (the sentence goes by what was typed or ticked).
- `Detect` builds the form again from the bench and drops what was changed in the opening
  without a word (older; Open 4).
- **The join of the twelfth round** (suite `tests/headless/test_ase_join_run_bars_forms_2188.tcl`, rows `JA-S` and `JA-C`): the sentence
  said while a point of a campaign is run again leaves `Status: Running` and goes down at the
  point's end with the run's status, as every line does at a run's end; a refusal said after
  it during that point (Session > `Load State` asked then) stands in its place. Said OVER
  another door's sentence (the table that cannot be written, issue 2182), it stands in that
  one's place, and the opening it asks for puts the other sentence back (its cause still
  stands: the table is still read-only). Said first, with the table's refusal over it, its own
  take-down leaves the table's sentence up, and it does not come back after the run that ends
  the other. A Session > `Load State` that goes well with Campaign Results up closes a form
  that held a change with the sentence; the campaign's table on disk is not written.

## Open (the user's to decide)

1. **A refused change on an analysis NOT shown stops the whole `OK` and puts the form on
   that analysis.** The card says `OK` applies every analysis changed; it does not say what
   happens when one of them cannot be stored. Built: nothing is written, the form shows the
   analysis that is wrong with its sentence. The other way: write the ones that pass and say
   one sentence that names the one left as it was.
2. **An analysis switched on for a type the bench does not hold yet is added** when it was
   left behind (as when it is the one shown). An untouched type is never added.
3. **A look is owed**: driven off screen, in the user's form too (their start line on a
   scratch workarea, the bench `test_ac`, 1920x1080 and 1366x768 under openbox: the card's
   steps leave `op` and `ac` unticked in the Analyses pane; a refused change on `tran` keeps
   the form up on `tran` with `OK` in view); not seen on the user's own screen.
4. **`Detect` drops what was changed in the opening without a word** (older; read in the
   code, confirmed by the second reader as offered, not driven). Recommendation: `say` (one
   sentence), in the second batch.
5. **The ports table's `OK` with nothing changed in it appends a switched-off row of its
   type** to a bench that holds none (older, the same before the round; the closing
   reader's row F-a2). Recommendation: `leave`. Nothing built.
