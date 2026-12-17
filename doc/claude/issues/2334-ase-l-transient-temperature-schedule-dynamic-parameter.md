# 2334 — ASE-L: the temperature can change during a transient (`Dynamic Parameter` in the transient form)

**STAMP:** `v1 claim=fixed tree=ee873322f stamped=2026-12-16 fix=taken open=8`

One item of the fourth batch of the twelfth round of the batch `doc/claude/left_1915_batch/`
(item Y3). The receipt is `doc/claude/left_1915_batch/receipts/R15-Y3-fix.md`; the probes and
logs are in `/home/analog/gbs15/R15/Y3/`. The suite is
`tests/headless/test_ase_tran_temp_schedule_2334.tcl`. It stands on issue 2332 (ASE-L asks the
executable what it has) and on issue 2333 (the accuracy word, whose way of offering, greying
and refusing this part follows).

## What the user asked

On 15 December 2026, word for word: "A new feature has been incorporated into ver_55 of ngspice
(~/dev/ngspice-ver_55) : like spectre (from Cadence), we permit the ambient temperature to be
changed during a transient simulation. We want support for this in the GUI, in a manner similar
to how Cadence's ADE-L supports the same feature for spectre or AFS". And, on the
recommendation that followed: "proceed with your recommendation. I would recommend doing
minimal research to find out the ADE-L GUI hooks for supporting the dynamic update to
temperature in transient sim and errpreset (what we call accuracy)."

The user's own in it: the feature is wanted in the GUI, in the manner of ADE-L. The driver's
(card 618 of the live page, on recommendation): where it sits in the form, the one entry for
the pairs, an own entry for the update step (ADE-L has no field for it), the line that reads
the schedule back, and that it is offered only where the executable says it has the feature.

## What it was

A transient of ASE-L ran at one temperature, the bench's. A user who wanted the temperature
to move during the run typed the words into the transient's verbatim block by hand, and no
form said whether the simulator in use takes them.

## What it is now

**The box.** Analyses > `Choose…`, `tran`: under the row `Accuracy`, a tick box `Dynamic
Parameter`. Ticked, the form shows under it

- `Parameter name:` `temp`, shown and not typed (it is the one parameter the simulator takes);
- `Parameter vector:` one entry for the pairs of a time in seconds and a temperature in
  degrees C, typed as they are written on the line: `0 27 1m 27 1.2m 125`. Square brackets
  round them are taken, so a vector pasted from a Spectre deck goes in. A number takes the
  simulator's scale factors (`1m`, `20u`, `1meg`), read by the reader of every other field of
  the form;
- `Update step (s):` one entry. Empty or 0: the temperature steps to each value at its time.
  With a step above 0 it follows the straight line between the pairs, updated every step;
- one line that reads back what the form understood, as the simulator says it when the
  analysis begins:

      3 pairs, lowest 27 and highest 125 degrees C, a step at the time of each
      3 pairs, lowest 27 and highest 125 degrees C, on the line between them, updated every 2e-05 s

  The line follows what is typed, at every key.

The entry is as wide as the form's other entries and scrolls: forty pairs do not widen the
form, and its height changes only where the line under the entries needs a second line.

**A schedule that cannot be read.** The line under the entries then says the FIRST reason, in
the simulator's own words and in the simulator's own order:

    param_vec has no values: it takes pairs of a time and a temperature
    param_vec has an odd number of values, 3: it takes pairs of a time and a temperature
    param_vec has a value that is not finite: 0.001 s, inf degrees C
    param_vec has a time below 0, -0.001 s
    param_vec has times that are not rising: 0.001 s stands behind 0.001 s
    param_vec has a temperature of -273.15 degrees C, which is not above -273.15
    param_step is not finite, inf s
    param_step is a negative step, -1e-06 s

and `OK` does not close the form: its status line says, for example, `This tran analysis (tran1)
cannot read the schedule of 'Parameter vector': param_vec has an odd number of values, 3: it
takes pairs of a time and a temperature.`, and the keyboard is put into that entry. The sentence
names the transient by its handle, at `OK`, at the run's door and in the deck's own refusal, so
that of two transients of a bench it says which one it is about (the read-back line under the
entries does not: it stands in that transient's form). A text that is no number (a word, the
name of a design variable, a braced expression) is refused in the sentence the form has for any
text that is no number: `cannot read 'abc' as a number for 'Parameter vector'`. The transient's
other fields refuse such a text the same way today.

**More pairs than the line can hold.** One reason more, the last, and not one of the
simulator's table:

    param_vec has too many pairs, 499: at most 498 fit on the line of this analysis (the simulator takes at most 1000 words behind tran)

Whether there is such a bound, and which, is the executable's own word. ASE-L reads it from
the answer the executable gives when asked what it has (issue 2332), its line
`limit.tran-words`:

| the executable says | the form |
|---|---|
| `limit.tran-words=none` (the fork's build of 17 December 2026: its `tran` command has no bound on its words) | no bound: nothing is refused for its length, in the read-back line, at `OK`, at the run's door, in the deck's own check or where the words are written |
| `limit.tran-words=<a whole number above 0>` | that number, in the sentence too |
| the schedule and no such line, or a line that holds anything else | the careful bound of 1000 words |
| nothing: no answer is kept about it (it gave none in time, or was not asked yet) | the length is not judged in the read-back line and at `OK`. The run's door and the deck's door ask the executable: with no answer they say that one reason (`… did not say what it has this time (no answer in time): press Run again`) and no deck is written; with an answer they judge the length by it |

The careful bound is what two earlier builds of the fork did: their front end took at most
1000 words behind a command, answered a longer `tran` line with `tran: too many args.`, did
not run the transient, and the batch run still ended with status 0: no transient and no
failure. The form counts the words the whole line will have (the transient's own values,
`uic`, the parameter's word, two words a pair, and the step's word where there is one) and
says how many pairs fit for this transient. The one place that knows the bound is the ngspice
adapter (`ase::backend::ngspice::command_words_max`). Rows of the suite: the most pairs the
careful bound allows are taken by the simulator through ASE-L (P11); on the build that says
`none`, one pair more passes the form, gives a deck and runs (P12); six hundred pairs and an
executable of which nothing is kept (F28, F29, N19, N20, U25).

The line under the entry asks what `OK` asks: the answer that is kept about the executable a
run of the bench would start now. After a change of simulator with the form open the line
says, at the next key, what `OK` will say of the same pairs (rows U23, U24); no key starts a
program.

**The update step costs.** Every update is a timepoint of the run and updates every device.
The entry's tool tip says so in one sentence. Where the step is below the transient's own time
step the read-back line adds: `The update step is below the time step (1e-05 s): every update
is a timepoint, so the updates make the timepoints of this run`. That warns; `OK` is accepted.

**Unticked writes nothing.** No word on the transient's line, no key in the saved state. A
state saved before this change loads, saves and nets as it did (the receipt has the
comparison over the tree's own benches). With the box unticked over pairs that were typed
before, the pairs and the step stay in the state and come back when the box is ticked again;
nothing of them is read, checked or written while it is unticked.

**Where the words go.** Behind the `tran` line's own words (the positional values and `uic`),
as the simulator's paper has them:

    tran 10u 2m param=temp param_vec=[0 27 1m 27 1.2m 125]
    tran 10u 2m 1u 5u uic param=temp param_vec=[0 27 1m 27 1.2m 125] param_step=20u

`param_step` is written only for a step above 0. The pairs are written once in square
brackets, with one blank between two numbers, each number as it was typed.

**The Analyses list** of the session window shows behind the transient's line that a schedule
is on: `tran 1n 10u  + param=temp (3 pairs)`.

**Where the executable does not have the feature.** The box is there, greyed, and one wrapped
line under it says why, in the sentence issue 2332 gives for the case:

    Dynamic Parameter: /usr/bin/ngspice gives no readable answer when asked what it has (an older build has no switch for that), so this is not offered with it. Choose a newer build of the simulator in Setup > Simulators…, or press Detect in its entry there to ask this file again.

**A schedule is run only where an executable says it has the feature.** A bench that was
saved with a schedule and is opened with such an executable shows the box ticked; it can be
unticked there (and is greyed again once it is). Every door that writes or shows a deck
refuses the bench before anything is written or started (Run, Netlist and Run, the export,
Export for Optimizer, a campaign's start, Simulation > Netlist > Display), and so does `OK` of
the form while the transient is enabled. The sentence names the transient, the executable's
file, the reason with its cure, and the second cure:

    the tran analysis (tran1) changes temp during the run (Dynamic Parameter): /usr/bin/ngspice gives no readable answer when asked what it has (an older build has no switch for that), so this is not offered with it. Choose a newer build of the simulator in Setup > Simulators…, or press Detect in its entry there to ask this file again, or untick Dynamic Parameter

The same holds for every reason for which no answer of the executable is believed, each in its
own words: no simulator program was found, the file chosen is xschem itself, the machine has no
`timeout` program to bound the question, the executable states no such capability. When the
executable does not answer in time the door asks a second time by itself, once, and then
refuses in the moment's words with one cure (`… did not say what it has this time (no answer in
time): press Run again`; every other door says `do it again`). A bench WITHOUT a ticked box is
held by none of this: this part asks the executable nothing for it, and nothing is refused. (A
Run of any bench starts the executable once for the capability report of issue 2332, as it did
before this issue.)

The reason for refusing, measured on 16 December 2026 on the stock ngspice 45.2 and on an
earlier build of the fork: the line `tran 10u 2m uic param=temp param_vec=[0 27 1m 27 1.2m 125]
param_step=20u` ends with status 0 and not one word, and the node that ends at 1.098 V on the
build that has the feature ends at 1.000 V: a run at one temperature that looks like a result.
Without `uic` on the line the same two programs say `Error: unknown parameter on .tran -
ignored` and run no transient.

The place that writes the words checks them once more by itself: a word that is not a number
in the simulator's own spelling never reaches a deck, whatever road led there, and neither do
the words of a schedule that cannot be read or that no answer of the executable offers.

**Other temperatures of ASE-L.** Measured on the latest build with a bench of one resistor
whose value rises by a thousandth per degree:

| what sets a temperature | what the schedule does beside it |
|---|---|
| the session window's temperature (the deck's `.temp`), 77 degrees | before the first pair the circuit is at 77; behind the pair at the pair's value |
| a campaign's `Temperature` axis | it writes the same `.temp` for each point, so each point is the row above; the campaign says so in one note (below) |
| an option `temp` of 77 in Simulation > Options | the deck then holds `.options temp=77` and `.temp 27`, and the run is at the session window's 27 with or without a schedule (as before this issue); behind the pair the circuit is at the pair's value |
| a DC sweep of the temperature in the same run, in front of the transient | the transient starts at the bench's own temperature; the schedule holds behind its pair |
| a second transient behind one with a schedule | it runs at the bench's own temperature from its first point |

Nothing is refused there. The box's tool tip says in one sentence what holds before the first
pair and after the analysis: the run's temperature, named as the product shows it (`Simulation
temperature`, the entry beside °C in the session window, or the point's value of a campaign's
`Temperature` axis).

**A campaign over the temperature.** On a bench whose enabled transient has the box ticked, a
campaign with a `Temperature` axis runs the same schedule at every point. The campaign's notes
(the Campaign form, and the run's log) then end with one sentence for that transient:

    campaign: (tran1) has a schedule of the temperature (Dynamic Parameter), which sets the temperature of that analysis from its first pair's time on (1m), the same at every point: the points differ in it only before that time; every other analysis of a point runs at the point's temperature

and with a first pair at time 0 it says `the points do not differ in it at all`. It is a note
and refuses nothing: a ramp from each point's temperature is a use. There is no such note
without a ticked box, for a transient that is switched off, or without an axis of the
temperature; and none where the schedule cannot be read (the campaign's start refuses that
bench first, as the run's door does).

## The proof that the schedule acts

Measured on 16 December 2026 on the latest build of the fork, through ASE-L (section P of the
suite, which prints the figures on every run). The bench is a 1 mA source into a 1 kOhm
resistor with a temperature coefficient of a thousandth per degree, so the node is 1 V at 27
degrees and 1.1 V at 127.

| the transient | the run's log | the node |
|---|---|---|
| no schedule | no line about a schedule | 1.0 V throughout |
| `1m 127` | `Note: schedule of the temperature: 1 pair, …` | 1.0 V before 1 ms, 1.1 V behind it |
| `0 27 1m 27 2m 127`, update step `100u` | `Note: schedule of the temperature: 3 pairs, …` | 1.0 V before 1 ms, 1.05 V at 1.55 ms (the line's value at the update of 1.5 ms) |
| the same pairs, no step | the same line, `a step at the time of each` | 1.0 V at 1.55 ms |

The rows assert the simulator's line by its first words, the node against the run without a
schedule and against the resistor's own coefficient; they hold no figure of the simulator.

## Limits

- **Offered with an executable that states `capability.tran-temp` at a level of 1 or more**:
  the fork's build that has the switch `--features`. With the stock ngspice and an earlier
  build of the fork the box is greyed.
- **Numbers only.** A design variable's name or a braced expression in the pairs or the step
  is refused by the form, as in the transient's other fields (Open 1).
- **Only the temperature.** The simulator takes no other parameter; the name is shown and
  cannot be typed.
- **Two times one last figure apart** (`0.3u` and then `300n`) are taken as rising, as the
  simulator takes them. Its paper says an update within its smallest break distance of a
  timepoint is made at that timepoint.
- **The simulator's own refusals are the simulator's**: a circuit with a numerical device of
  CIDER, or a Verilog-A module that the simulator's paper names, makes the simulator refuse
  the schedule when the analysis starts. Measured by hand on 16 December 2026 on the latest
  build, a numerical diode under a current source: `Error: the schedule of the temperature is
  refused: the numerical device d1 (CIDER) cannot follow a change of the temperature during a
  transient analysis`, then `tran simulation(s) aborted`, and no transient in the result.
  ASE-L does nothing of its own there: through ASE-L the run ends as failed, writes no
  result, and its log holds that sentence (row P10 of the suite). A Verilog-A module was not
  tried (Open 6).
- **A pair at the transient's stop time changes no saved row**: by the simulator's paper an
  update at the final time is made at the last timepoint, where no row has its temperature
  (measured: the same pairs with no step end at the first pair's value).
- **An xschem of before this issue runs a state with a ticked box at one temperature, and what
  it says is in the Command window only.** Measured on 16 December 2026 through the session
  window, with the two Tcl files of the commit before and the build that has the feature
  chosen: the transient's form has no box, and its `OK` closes without a word (the row keeps
  its three keys). At Run the Command window names the three keys it cannot write, one line
  each (`ase: the tran analysis has a setting named 'dynparam' that ASE-L cannot emit`, and
  the same for `param_vec` and `param_step`), and then says that nothing was generated (`ase:
  it is enabled on this bench, so the run would have started and produced nothing for it.
  Nothing was generated: no deck, no raw, no log. …`). And the run goes on all the same: the
  deck's line is `tran 10u 2m`, without the words, the result is a run at one temperature,
  and the session window ends at `Ready` and shows nothing of it. Nothing in a state file
  tells an older xschem that it holds something new (Open 7).
- **At most as many pairs as the executable's line takes, by its own word.** An executable
  that says `limit.tran-words=none` is held to no bound; one that states a number, to that
  number; one that states the schedule and says nothing of it, to a careful 1000 words behind
  `tran` (measured on the staged build of 16 December 2026, which says nothing of it: 498
  pairs fit behind `tran 10u 2m`, 499 do not; behind a start time, a largest step and `uic`
  495 were tried and fit). Where such an executable takes more than 1000 words, the form's
  bound is only careful. The answer is the one that is kept about the executable a run would
  start. Where nothing is kept about it (it gave no answer in time, or was not asked yet) the
  length is not judged in the form's line and at `OK`: 1000 words would be a guess about that
  executable. The run's door and the deck's door ask it, and no deck is written for an
  executable that gave no answer.
- **A stated limit too small for one pair** (`limit.tran-words=1` or `3`) makes a box that
  can never be used: `param_vec has too many pairs, 1: at most 0 fit on the line of this
  analysis (the simulator takes at most 1 words behind tran)`. No build states such a number;
  the sentence is left as it is.
- **An answer whose limit line is not believed as a whole** (`limit.tran-words = 40` with
  blanks, a tab in it, or the key stated twice) is not believed at all, by the rule of issue
  2332's reader: the box is then not offered with that executable.
- **From some ten thousand pairs on, typing is slow**: the line under the entry is read again
  at every key (measured on 17 December 2026: 5,000 pairs about 130 ms a key, 50,000 pairs
  1.2 to 1.8 s a key). Paste such a list instead of typing it.
- **The Campaign form with two scheduled transients and a Temperature axis** is higher than a
  screen of 768 lines: its body scrolls and `Run Campaign`, `OK` and `Cancel` stay in view,
  but the two notes about the schedules are below the fold until the body is scrolled (with
  one such transient the note is in view).
- **The Analyses list is not drawn again at a change of simulator.** Behind a transient's
  line it shows `+ param=temp (600 pairs)` for a schedule that reads and `+ param=temp` alone
  for one that does not, and for the length that depends on the executable. After another
  executable is chosen in Setup > `Simulators…` the list keeps what it showed until it is
  filled again (an `OK` of a form, a load of a state); the form's line, `OK`, the run's door
  and the deck read the executable in force. In the form, the box's greyed state and the line
  under the box are those of the form's opening: close and open the form after a change of
  simulator.
- **A campaign over the temperature runs the same schedule at every point.** From the first
  pair's time on the schedule is the temperature of that transient, so the points differ in
  it only before that time, and not at all where the first pair stands at time 0; the other
  analyses of each point run at the point's temperature. The campaign says so in one note
  and refuses nothing.
- **With both parts stored the Analyses list's line is longer than the session window's
  default width** at 1366x768: it is cut at `tran 1n 10u  + accuracy=conservative  +
  param=t`. Widening the window shows it.
- **The form is the stricter reader of a number.** Measured on 17 December 2026 against the
  fork's build of that day (sha256 `6813ff39614c36e4…`), which refuses a value that is no
  number as a whole. The measurement is the closing read's
  (`/home/analog/gbs15/R15/Yv/r5/probes/num5.tcl`, its table `probes/num5/out.txt`): 145
  spellings, each as a temperature, as a time and as a positive update step on a `tran` line
  of a command block, the text as written, and the step read back from the simulator's own
  note (`Note: schedule of the temperature: … updated every <h> s`). 52 of the 145 are the
  suite's table. Of those 52 the form reads 19, and the simulator reads each of them as the
  same number in all three places (`-40`, `+85`, `1e3`, `1e-3`, `1e+3`, `1E3`, `2.5k`, `1ms`,
  `.5`, `+.5`, `1meg`, `1MEG`, `1mil`, `1t`, `1g`, `1a`, `1f`, `1e3k`; `1e999` is not finite
  for both); of all 145 that holds for 109. No spelling that the form passes is refused by
  the simulator or read as another number, so the form was not changed. Of the 33 of the
  suite's table that the form refuses, the simulator refuses 19 too (`1e`, `1e+`, `1e-`,
  `1d`, `1d-3`, `0x55`, `1..2`, `abc`, `4k7`, `1k5`, `1m3`, `1u5`, `1e5.2`, `.`, `--1`,
  `+-1`, `1_000`, `1E`, `1D`; 20 of the 145) and reads 14: a point with no figure behind it
  (`85.`, `5.`, `1.e3`), an exponent written with `d` (`1d3`, `1D3`), a letter behind the
  number that is no scale factor (`85C`, `27c`, `27degC`, `1x`, `1ex`, `1dx`, `1e3e`), a
  comma between two values (`0,27`) and a sign that begins the next value (`5u-40`); of the
  145 it reads 16 that the form refuses (those 14, and `1e1e` and `1e1x`, read as 10). As the
  update step the simulator reads 12 of the 14: `0,27` and `5u-40` it refuses there (`unknown
  parameter on .tran`), where in the pairs each is read as two values. The form refuses those
  in the sentence its other fields have, at every key. Open 8. Rows F27 and U22 hold the
  form's side of the suite's table; row R3 holds it against the simulator, as a temperature
  and as a time by the number, and as the update step by "a number or none".
- **A transient that is switched off** is not held against the bench for the executable. A
  schedule of it that cannot be read is refused at `OK` of its form, as a time of the form
  that the simulator would stop on is.
- **Simulation > Options** opened on a bench with a ticked box asks the executable once, as it
  does for a bench with an accuracy word (the answer is kept afterwards).
- **The session window's handle grid and Analyses > List** do not show the schedule (as for
  the accuracy word, issue 2333 Open 2).
- **On a machine with no `timeout` program** (Windows today) the executable is not asked
  (issue 2332), so the box is greyed there.

## Open

1. **A design variable or an expression as a value of the schedule.** Not built: the form
   takes numbers. The user's to say whether a pair may name a design variable (the judgement
   would then be the simulator's, at run time).
2. **The temperature over time as a curve.** A source whose value is `temper` plots the
   schedule today: the tree's bandgap bench (`sky130_tests_ase/tb_bandgap`) has one (`E5
   VOL=temper`, the output `TEMPERAT`), and with a schedule that wave is the schedule (27
   until the first change, on the line between two pairs, the last value from the last pair
   on). What is not there, measured on 16 December 2026 on the latest build: the simulator
   itself saves no vector of the temperature for a transient with a schedule (its plot holds
   the circuit's vectors and `time`; `temper` "is not available" as a vector, `$temp` is "no
   such variable"), so a bench without such a source has no such wave. The user's to say
   whether more is wanted: ASE-L drawing the schedule beside the waves from the pairs it
   wrote, or the simulator asked to save one. Nothing is built.
3. **The handle grid of the Choose form and Analyses > List** do not show the schedule (the
   user's to say whether they should, together with issue 2333 Open 2).
4. **What is kept when the box is unticked.** The pairs and the step stay in the saved state
   (as every field that depends on a box does today). The user may prefer them dropped.
5. **A look by the user**: the box, its three rows and the read-back line, the greyed box
   with its line, and the refusal in the form, on the user's own screen with a bench of their
   own. The rehearsal here was scripted, off screen.
6. **The simulator's refusal for a Verilog-A module** is not driven by a row (the one for a
   numerical device of CIDER is, row P10), and what the session window shows for a run that
   the simulator refused was not looked at on a screen.
7. **A state with a schedule in an older xschem** runs at one temperature; its only word is
   in the Command window, which names the three keys and says nothing was generated while a
   result is written (Limits). The state's key `version` is read by nothing today. The user's
   to say whether a state that holds a schedule should carry something an xschem can refuse
   from now on; no change here can alter what an xschem of before does.
8. **Spellings the simulator reads and the form refuses** (Limits: 14 of the 52 measured,
   among them `85.`, `0,27,1m,85` and `85C`; as the update step it reads 12 of the 14). Left as built: the form reads a number as its
   other fields read one, and it passes nothing that the simulator refuses. The user's to say
   whether the schedule's entry should take more of them (commas as blanks, a point with no
   figure behind it, a `C` behind a temperature). `1e` and `0x55` are refused by the
   simulator itself since its build of 17 December 2026; `1x` it reads as 1.
