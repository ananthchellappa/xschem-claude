# 1941 — A Monte Carlo mean typed `010` drew around 8, a co-simulation supply of `08` was not taken, and the Tran form took a negative stop time

**STAMP:** `v1 claim=fixed tree=69c1848f5 stamped=2026-12-07 fix=taken open=16`

Two cards of the decision page of the batch `doc/claude/left_1915_batch/`, answered by the
user on the late evening of 2026-12-06 and built in its fifth round: Open 5 and 6 of issue
1931 (the two places that still read a number as the script language does), and a finding of
the second reader of that issue (`/home/analog/gbs15/driver/verify_W.md`, finding 6: a
negative stop time is taken). All three are older than the batch. Receipt:
`doc/claude/left_1915_batch/receipts/R5-N-fix.md`; probes in `/home/analog/gbs15/R5/N/`.

## What a user did and saw

- **A distribution of a campaign axis** (Simulation > Campaign…, Add…, "Draw from a
  distribution"): a mean of `010` drew around 8 with no word (`6.6258 8.59425 5.62177`
  where a mean of 10 gives `8.6258 10.5942 7.62177`); a uniform `min 010` drew from 8;
  `08` was refused with `distribution 'normal' needs a number for 'mean'`. The sample count
  had the same reading: `010` samples were eight, `08` was no count.
- **The digital supply of a co-simulation** (the state's `cosim vsupply`, else a design
  variable named VDD, else 1.8): `08` was not taken and the next source answered in its
  place with no message, so the default bridge models got 1.8 V thresholds on an 8 V
  design. `0x10`, `inf` and `nan` were taken, and went into the model cards as text.
- **The Tran form** (Choose Analyses, `tran`): a stop time of `-007.50u`, `OK`: taken,
  stored, and written to the deck as `tran 10n -007.50u`. The run then ended in the
  simulator (`Error: TSTOP is invalid, must be greater than zero.`) with `Status: Error`.
  (The second reader's "the status did not come back to `Status: Ready` within 150
  seconds" is that: the status of such a run is `Status: Error`, and stays so.)

## The cause

`ase::mc_draw` and `ase::cosim_supply` asked Tcl's own test (`string is double -strict`,
`string is integer -strict`) and handed the text to `expr` as typed; Tcl reads a whole
number with a zero in front as octal, so `010` is 8 and `08` is no number, while `0x10`
and `inf` are numbers to it. The forms' gate, `ase::analysis_emit_check`, had a lower
bound only for a field that declares `min`, and no time field of the Tran form declared
one.

## The user's answers

"Both read their digits as decimal, as the forms now do": `010` is 10 and `08` is 8 in the
numbers of a distribution and in the supply. "The form refuses a negative stop time": with
a sentence of its own in the form's status line, the field named, before a deck is written.

## What it does now

**A distribution.** Its numbers and its sample count are decimal whatever zeros lead
them, by the forms' own test and conversion (`ase::si_plain_ok`, `ase::si_decimal` of
issue 1931; the count through `ase::mc_count`): a mean of `010` draws what a mean of 10
draws, `08` what 8 draws, `010` samples are ten. What a form refuses is refused: a mean of
`0x10`, `0o17`, `0b11`, `inf`, `nan` or `1e400` shows, in the Campaign Axis form's note
(which wraps) and again when OK is pressed, with the form left up:

    axis 'temp' cannot be sampled: distribution 'normal' needs a number for 'mean'

**A campaign saved before this issue draws the samples it drew**: a number with no zero in
front goes to the arithmetic as the text it was (rows MD6 and MD7 hold the samples of the
build before, for a list of specs and for a saved state with two draw axes).

**The supply.** `08` is taken, and goes to the bridge models as typed, as a form's value
goes to the deck (`in_low = '0.9 * 08 / 2'`, `out_high = 08`); the simulator reads `08` as
8 and that expression as 3.6 (read back on ngspice-46+ and on 45.2). A source that is given
and is no plain number (`0x10`, `inf`, `3.3V`) is passed over as before, and now
xschem's Command window (the CIW) says so once, when the deck is rendered, naming what the
user can change and where:

    ASE: the co-simulation supply '0x10' cannot be read as a number, so the default bridge models use 1.8 V. It is the `vsupply` of the line `cosim` in this bench's .state file, which no form edits: write a plain number such as 3.3 there, or take `vsupply` out and give the bench a design variable named VDD (Variables > Edit…).

    ASE: the design variable VDD holds '3.3V', which cannot be read as a plain number, so the default bridge models of the co-simulation use 1.8 V. Give VDD a plain number such as 3.3 (Variables > Edit…).

**The Tran form.** At `OK`, in the form's status line, with the keyboard put in the field,
the form left up and nothing stored:

    This tran analysis needs 'Stop time (s)' to be above 0, and '-007.50u' is not.
    This tran analysis needs 'Stop time (s)' to be above 0, and '0' is not.
    This tran analysis needs 'Time step (s)' to be above 0, and '0' is not.
    This tran analysis needs 'Time step (s)' to be above 0, and '-10n' is not.
    This tran analysis needs 'Maximum time step (s)' to be at least 0.
    This tran analysis needs 'Start time (s)' to be before 'Stop time (s)'.

The cure each names was followed in the user's form: a stop time of `5u` after `-5u`, `OK`:
the form closes, the state holds `5u`, Netlist and Run ends at `5e-06`. The form is no
wider with these sentences than with the one it had for a text that is no number (659 px
against 703 px for a text of the same length); on 1920x1080 and on 1366x768 the sentence is
whole and `OK` is in view (its lower edge at 1069 of 1080 and at 757 of 768).

The bounds are the cards the simulator itself stops on, measured on both builds:

| card | ngspice-46+ and 45.2 | the form |
|---|---|---|
| a stop time that is negative or zero | `TSTOP is invalid, must be greater than zero.`, no data | refused |
| a time step that is negative or zero | `TSTEP is invalid, must be greater than zero.`, no data | refused |
| a negative maximum time step | `Timestep too small; time = -1e-10`, no data | refused |
| a start time at or after the stop time | `TSTART is invalid, must be less than TSTOP.`, no data | refused |
| a maximum time step of zero | runs, as with none given | taken |
| a negative start time | runs, from zero | taken |
| a time step, or a maximum step, above the stop time | runs | taken |


The same sentences come at `OK` with Enable off (a row that is switched off is asked these
bounds too, and only these: a negative stop time typed with Enable off was stored, and the
Enable box of the Analyses pane then switched the row on with no check). The start and the
stop are compared as decimals: `0.3u` and `300n` are one number in either order.

**A state that already holds such a value** (a file written by hand, or before this issue;
it loads as it is written) is stopped at every run door of the session window (Simulation >
Netlist and Run, Simulation > Run, the `N&>` and `>` buttons, the run key of the design
window) before a deck is written: the deck and the results file on disk are untouched,
the status is a red `Status: Error`, and over the status bar, inside the window, stands

    Not run: the tran analysis needs 'Stop time (s)' to be above 0, and '-5u' is not. Nothing was written or started, so the log, the plots and the values shown are still those of the last run. Correct it in Analyses > Choose…

The Command window has the gate's two lines once (`ase: the tran analysis needs 'Stop time
(s)' to be above 0, and '-5u' is not`, then `... Nothing was generated: no deck, no raw, no
log. ...`). The Simulation Log, the plots and the Measures table are left as they are:
nothing ran, so they are still the last run's, and the sentence says so (Open 9). On a
bench that has no run yet the sentence says nothing of a last run (`Not run: ... Nothing
was written or started. Correct it in Analyses > Choose…`). The cure it names was followed
in the user's form: Analyses > Choose…, stop `2u`, OK: the sentence comes down at that OK
and the status says what it said before the refusal; Netlist and Run: `Status: Ready`.
When two rows each hold a refused value and one is cured in the form, the line stays,
red, written again from what remains (it names the row that is still wrong).
Simulation > Netlist > Recreate writes a netlist and asks no check, as before.

**A campaign on such a bench is refused once**, by the campaign's own checks, before
anything is written: the Campaign form's note says `the tran analysis needs 'Stop time (s)'
to be above 0, and '-5u' is not, so no point would run: correct it in Analyses > Choose…`
and Run Campaign is greyed. (It walked every point, wrote `campaign/deck.spice` with the
card and said three sentences a point.) **Tools > Export for Optimizer…** on such a bench
makes no folder and says, over the status bar, `Not exported: the tran analysis needs 'Stop
time (s)' to be above 0, and '-5u' is not. Nothing was written. Correct it in Analyses >
Choose…`; the next export that works takes that sentence and its red status down.

**How the run's door came to stop.** The run's gate (`ase::preflight_gate`) says its two
lines and answers `emit_incomplete`, and until this issue `ase::run_deck` went on after
that answer, wrote the deck and started the simulator (measured on the code before with a
stop time of `abc`, refused by the gate since issue 1415: the deck held `tran 10n abc`).
With the new bounds alone the line "Nothing was generated" would have been untrue for a
negative stop time too. So `ase::run_deck` and the composer of Export for Optimizer hand
the gate's answer to `ase::preflight_kept`, which stops the run **for the bounds of the Tran
form only** (`ase::analysis_door_offences`: a stop time or a step at or below zero, a
negative maximum step, a start at or after the stop), each a card both builds of the
simulator stop on.

**Every other offence still goes on to the simulator after the gate's lines**, exactly as
before this issue (Open 1), the older lower bounds (`min`, issue 1432) among them. Measured
at the run's door on the code before and after, bound by bound (`pb2.tcl` in the probe
folder; the receipt has the table): a noise or disto sweep of 0 points ends in the
simulator with exit 1 on both; a `sens` sweep in ac mode with 0 points, a noise row
reporting every 0 points and an `sp` sweep of 0 points RUN, exit 0 with a results file, on
both. The first cut of this issue stopped all of those at the door, on the premise that a
`min` is declared only where the simulator stops; the second reader showed it untrue, and
nothing that ran before is stopped now except the Tran bounds above.

## Rows

`tests/headless/test_ase_number_readers_1941.tcl`, in both lists of
`tests/run_regression.tcl`. MD: the distribution, through the campaign. CS: the supply,
the bridges' cards, the sentence, the deck rendered twice, the simulator on PATH. TR: the
forms' gate; the decimal comparison; what the door keeps and what it hands back; the run's
gate and the two doors behind it; the sentence for the window; a state file that holds the
row; a campaign refused once; the committed states; the simulator on PATH for every card
of the table above (`skip:` where no ngspice is on PATH). TF, on a display: the Choose
Analyses dialog (the sentence, its width, `OK` in view, the next `OK` with the cure,
Enable off); the session window at Netlist and Run and at Run for a state that holds the
row (the sentence over the status bar, said once in the Command window, no deck); the
line another door left under a refused run or export, back when the refusal is lifted
(TF12); a cured refusal that a failed Find had noted does not come back (TF13); the
stop time's sentence of `Re-run Point` goes when the row is good, whatever is ticked
(TF14); the Samples field of the Campaign Axis form.

## Limits

- **A suffix in a distribution's number is no number**, as before (`50m`, `10k`): the
  draw has no simulator to ask for a suffix table (Open 2).
- **The note of the Campaign Axis form follows the Samples field now** as it follows the
  other fields (it kept the count of before, and a refusal, until a key in another field),
  **and it draws no sample to do so**: the campaign's checks and the note ask the count
  (`ase::campaign_axis_count`, `ase::mc_check`), so a count above the campaign's ceiling
  is refused by arithmetic, in the form and at the runner alike. (The checks drew every
  axis to ask how many points it has; with the note following the Samples field each key
  of a large count drew the whole sample.)
- **Results… > Re-run Point** on a bench with a refused row says its refusal as that door
  says every refusal: one line in the Command window.
- **A row that is switched off is asked only the Tran bounds.** Any other text a form
  refuses for a row that is on (`10s`, a missing value) is still stored with Enable off,
  and the Enable box of the Analyses pane switches a row on with no check, as before
  (Open 10). A state file that holds a refused row switched off loads, and can be
  switched on there; the run's door then stops it with the sentence in view.
- **The supply's sentence is in the Command window**, not in a form: the supply has no
  form. It is said once per sentence in a session. A design variable named VDD that is
  switched off still gives the supply (older; `08` too now).
- **Simulation > Netlist > Recreate asks no check**: it writes the netlist, no deck.
- **A press while a run is under way** gets the older sentence `a simulation is already
  running for ...; stop it first`, whatever the state holds; the status stays `Running`.
- **A second ASE-L window** shows nothing of a refusal in the first.
- The frequency fields of the ac, noise and sp forms and the dc form's step were not
  examined for the same question.
- The read-back of the simulator used the copy `/home/analog/opx_spike/bin/ngspice_v54`
  (it reports ngspice-46+) and `/usr/bin/ngspice` (45.2); rows CS6 and TR9 use the
  `ngspice` on PATH.

## Open

1. **A run the gate refuses for anything but a Tran bound still goes on.** For every other
   offence of an enabled row the Command window says "Nothing was generated: no deck, no
   raw, no log" and the deck is then written and the simulator started, as before this
   issue: a text the forms cannot read (`stop abc`: the deck held `tran 10n abc`; `stop
   10s`: the run starts, row W7 of `test_ase_window` starts one; `stop 1e400`: the
   simulator does not end, seen by the second reader), and the older lower bounds, three
   of which the simulator runs to a result. The alternative: stop those too, which makes
   the line true and refuses benches that run today.
2. **A suffix in a distribution** (`sigma 50m`). Built: refused, as before. The
   alternative: read it with the simulator's suffix table, as a form's field.
3. **A maximum time step of 0** is taken (the simulator reads it as none). The
   alternative: refuse it, as a value that means nothing.
4. **A negative start time** is taken (the simulator starts at zero). The alternative:
   refuse it.
5. **A time step above the stop time** and a maximum step above the stop time are taken;
   the simulator runs both.
6. **The words of the sentences**: "to be above 0, and '-5u' is not", "to be at least 0",
   "to be before 'Stop time (s)'". They name the bound, not an example of a value.
7. **A supply that cannot be read** falls to the next source with a sentence in the
   Command window. The alternative: refuse the run until the supply is a number. A design
   variable VDD that holds a text which is no plain number gets a sentence now where
   there was none.
8. **Spellings a distribution took and no longer takes**: `0x10` (it drew around 16),
   `0o17`, `0b11`, `inf` and `1e400` (they drew `inf inf inf`), and a count of `0x10`
   (sixteen samples). A form refuses all of them. They get the sentence the axis form had
   for a text that is no number, which does not quote what was typed.
9. **What a refused run leaves on screen.** Built: the Simulation Log, the plots and the
   Measures table stay as the last run left them, and the sentence over the status bar
   says they are the last run's. Before this issue that press reached the simulator: the
   deck was rewritten, the results file of the last run removed, and the Simulation Log
   came up with `Error: TSTOP is invalid, must be greater than zero.` The alternative:
   clear the values and bring the Simulation Log up with a line of the refusal.
10. **The Enable box of the Analyses pane asks no check** (older): it switches on a row
    whatever it holds. Built: left; the run's door stops a Tran bound. The alternative:
    the box asks the forms' check.
11. **A bench with a good row beside the refused Tran row gets nothing now.** As seen by
    the second reader (ac enabled, tran `stop -5u`): before, the run ended with exit 1 at
    the tran and a new results file of 972 bytes held the ac result; now the door stops
    the whole run and nothing is written. The same holds for a campaign and for Export
    for Optimizer on such a bench (both are refused whole). The alternative: run the rows
    that can run and say which one was left out.
12. **How many samples are too many.** The Samples field takes up to nine digits. On the
    code before, Samples `999999999` reached 6.3 GB of memory in two minutes (the second
    reader's measurement: the campaign's ceiling of points was asked after the draw). No
    ceiling was added; the campaign's own ceiling of points is now asked before any
    sample is drawn, so that count is refused at once in the form and at the runner. A
    script that calls the draw itself with such a count still loops that often.
13. **A long value widens the Tran form**: a 45-character stop time makes it 1217 px wide
    (the second reader's measurement), because the form's status line does not wrap. Left.
14. **A start within the 14th or 15th figure of the stop** (`0.999999999999999u` against
    `1u`) is taken, and the simulator does not end on that card (older; the second
    reader's measurement). The comparison is of fifteen figures.
15. **The supply's sentence is in the Command window only.** It is true and its cures
    exist; whether it should also stand in the ASE-L window is the user's.
16. **Unticking Enable on a row that already holds a bad Tran value is refused in the
    form** (the form with a loaded row `enabled 0 stop -5u`, any edit, OK: the stop time's
    sentence). Such a row is parked with the Enable box of the Analyses pane.
17. **An older line under a kept refusal is put back: done at the merge of the fifth
    round** (joined with issue 1940's rule: a lift gives back the word, the colour and the
    line that stood when the sentence went up). What was seen: a campaign refused for the
    run directory (its line over the status bar), then Tools > Export for Optimizer…
    refused for the Tran row (the export's line over it), the stop time corrected, a good
    export: `Status: Error` with no line, where the campaign's line still stood on the
    code before this issue. Now `ase::ui::kept_refusal` notes the line that stands when
    its own sentence goes up, and `ase::ui::kept_lift` puts it back under the word and the
    colour it already gave back, at the export's door (a good export) and at the run's
    doors (OK of Analyses > Choose… with the row good). When the older line was one of
    Export, `Re-run Point` or Find (issue 1940), the good export then lifts that one too.
    The notice of a netlist written without its device OP save cards (issue 1938) is not
    noted: it is asked of its cause again at the lift. Rows TF12 of the suite, red on the
    code of the merge before the change (`Status: Error` and no line at both doors).
    Nothing is kept past a run: every change of the status takes all of it down, as
    before. Two more places where this refusal met issue 1940's entries, cured at the
    same merge. (a) A refused run, a Find in design that fails over it, the stop time
    corrected in the form, then an export that works:
    the refusal's sentence came back over a row that was good, because the Find had
    noted it as the line to give back. `ase::ui::kept_lift` now makes that note what
    stood before the refusal (row TF13). (b) The sentence `Re-run Point` says for the
    stop time stayed when the stop time was corrected and every analysis unticked: its
    token is also that of "no analysis is enabled", which was then refused.
    `ase::ui::campres_lift` now keeps a sentence only while the campaign's checks still
    make that very sentence (row TF14); the other refusal is said at its own press.