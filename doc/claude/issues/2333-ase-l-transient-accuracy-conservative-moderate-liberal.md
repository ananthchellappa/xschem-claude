# 2333 — ASE-L: the accuracy of a transient is one word of the simulator's (`conservative`, `moderate`, `liberal`)

**STAMP:** `v1 claim=fixed tree=ee873322f stamped=2026-12-16 fix=taken open=5`

One item of the fourth batch of the twelfth round of the batch `doc/claude/left_1915_batch/`
(item Y2). The receipt is `doc/claude/left_1915_batch/receipts/R15-Y2-fix.md`; the probes and
logs are in `/home/analog/gbs15/R15/Y2/`. The suite is
`tests/headless/test_ase_accuracy_preset_2333.tcl`. It stands on issue 2332 (ASE-L asks the
executable what it has).

## What the user asked

On 15 December 2026, word for word: "The other is that ngspice ver_55 supports the
accuracy=[conservative/moderate/liberal] setting similar to spectre's errpreset and we'd like
to support that as well with a default of moderate." And, on the recommendation that followed:
"proceed with your recommendation. I would recommend doing minimal research to find out the
ADE-L GUI hooks for supporting the dynamic update to temperature in transient sim and errpreset
(what we call accuracy)."

The user's own in it: the setting is wanted in the GUI, its default is `moderate`. The driver's
(card 620 of the live page, on recommendation): where it sits, that `moderate` writes nothing,
that it is offered only where the executable says it has the option.

## What it was

A transient of ASE-L had its times and nothing about how tightly it is solved. A user who wanted
a tighter transient typed `reltol` and the integration method by hand into Simulation >
Options, for the whole bench or for the transient alone.

## What it is now

**The row.** Analyses > `Choose…`, `tran`: one row `Accuracy` under the stop time, with the
three words side by side as buttons, exactly one of them chosen. A new transient and every
transient saved before start with `moderate`. The tool tip of the row says what it is and that
Spectre calls it errpreset, names the words and the default, and gives the executable's own
sentences about what a word does:

    <executable> states for reltol: a transient under accuracy=liberal runs 10 times the value, up to 0.01, and under accuracy=conservative a tenth of it.
    <executable> states for method: a transient under accuracy=conservative runs gear unless a method is given.
    <executable> states for accuracy: with no tmax on the .tran card the largest time step of a transient is tstep or (tstop-tstart)/50, the smaller, without the option, which is accuracy=moderate; …

These sentences, the words and the default are read from what the executable answered
(`option.reltol.rule`, `option.method.rule`, `option.accuracy.rule`, `option.accuracy.words`,
`option.accuracy.default`); ASE-L holds no copy of the figures. A sentence the executable does
not state is not in the tip, and nothing is said in its place (an earlier build of the fork
states no sentence for the option itself: what a word does to the largest time step). An executable that states other
words or another default gets a form with ITS words that starts with ITS default.

**`moderate` writes nothing.** No line in the simulation deck, no key in the saved state. A
state saved before this change loads, saves and nets as it did: over the states of the tree's
own benches, the saved text, the saved file and the deck were compared before and after the
change and are the same bytes. Another word is stored with the transient's own row, beside its
times.

**Where the word goes.** Into the deck's control block as the simulator's `option` command,
above that transient's own lines (its noise lines, its checkpoint lines and its verbatim block,
where it has any, stand between the command and the `tran` line), and after the transient's
block the option is taken back. With an executable that can be asked for the word in force
(`capability.accuracy` at a level of 2 or more: its read-only variable `curaccuracy`) that word
is kept, and the kept word is put back:

    op
    set ase_kept_accuracy = $curaccuracy
    option accuracy=conservative
    tran 1n 10u
    option accuracy=$ase_kept_accuracy
    unset ase_kept_accuracy

So the word holds for that transient alone. The operating point and the AC analysis of the same
run are not touched, and two transients of one bench can run with two words. Whatever gave the
option its word before holds again behind the transient: a transient left at `moderate` in the
form runs as the netlist says, wherever the netlist gives its word (a card, an included file, a
command block), and wherever that transient stands in the run. The deck's text is not read for
it.

With an earlier build that has the option and not the variable (level 1) the lines are

    op
    option accuracy=conservative
    tran 1n 10u
    option accuracy=moderate

and what is put back is read from the deck: where the netlist has a line `.option
accuracy=liberal` among its own cards, `liberal` is put back, not `moderate`. (Which forms of
such a line that reading takes: Limits.)

**The Analyses list** of the session window shows the word behind the transient's line when it
is not the default: `tran 1n 10u  + accuracy=conservative`.

**Simulation > Options, tab Global.** While an enabled transient of the bench holds a word that
is not the default, the tool tips of `reltol` and of `method` gain one line each:

    The tran analysis tran1 of this bench runs with accuracy=conservative (Analyses > Choose…). <executable> states for reltol: <its sentence>.

Nothing else of the tab changes: the figure shown, its origin and its check are what they were,
and with the transient at `moderate` or switched off the tips are the ones of before.

**Where the executable does not have the option.** The row is there, greyed, shows `moderate`,
and one wrapped line under it says why, in the sentence issue 2332 gives for the case, with
only the row's name in front:

    Accuracy: /usr/bin/ngspice gives no readable answer when asked what it has (an older build has no switch for that), so this is not offered with it. Choose a newer build of the simulator in Setup > Simulators…, or press Detect in its entry there to ask this file again.

**A word is run only where an executable says it has it.** A bench that was saved with
`conservative` and is opened with such an executable shows the stored word, greyed and chosen;
`moderate` is the one button that can be pressed. Every door that writes or shows a deck refuses
it before anything is written or started (Run, Netlist and Run, the export, Export for
Optimizer, a campaign's start, Simulation > Netlist > Display), and so does `OK` of the form
while the transient is enabled. The sentence is the reason's own, with its cure, and a second
cure, `moderate`:

    the tran analysis (tran1) asks for accuracy=conservative: /usr/bin/ngspice gives no readable answer when asked what it has (an older build has no switch for that), so this is not offered with it. Choose a newer build of the simulator in Setup > Simulators…, or press Detect in its entry there to ask this file again, or choose moderate for Accuracy

The same holds for every reason for which no answer of the executable is believed, each in its
own words: no simulator program was found (`No simulator program was found, so this is not
offered. Choose one in Setup > Simulators…, or choose moderate for Accuracy`), the file chosen
is xschem itself, the machine has no `timeout` program to bound the question, the executable
answers in a format this xschem does not know, it states no such capability, or it states the
capability and not that word. A bench WITHOUT a word is held by none of this: no program is
started for it and nothing is refused. The reason for refusing, measured: the stock ngspice
takes the line, ends with status 0, prints not one word about it and gives the time points of
a run without it.

The place that writes the line checks the word once more by itself: a word that is not among
the words the executable states never reaches a deck, whatever road led there.

A sentence quotes a stored word at its first forty characters and an ellipsis, with its line
ends turned into blanks so that a refusal stays one line, and a list of stated words at its
first eight and an ellipsis (a state written by hand, or an executable's answer, can hold
anything); what is compared and what is written is the whole word. The Command window gets the
same one sentence as the window: the older second line of the run's door ("…the run would
have started and produced nothing for it…") is said in neither place for this refusal, and in
both where a bound of the form is refused beside it.

**When the executable does not answer in time.** A run's door asks a second time by itself,
once (the first start of a program after a rest is the slow one). If the second ask gets no
answer either, the run is refused in the moment's own words, with one cure:

    the tran analysis (tran1) asks for accuracy=conservative, and <executable> did not say what it has this time (no answer in time): press Run again

(Every door that is not Run says `do it again`: the export, Export for Optimizer, the deck's
display, a campaign's start.) It does not advise giving the word up
or choosing another build: the program may well have the option. The form's opening asks once;
there the row is greyed "for now" and `OK` is accepted.

**One word, from one place.** If the bench's options also hold a row `accuracy` with another
word, or a line of the transient's own verbatim block gives `accuracy` another word, the run is
refused with one sentence naming both places ("take one of the two away"). The same word in
both places, or a transient left at `moderate` beside such a row or line, is no offence.

**A level, not a yes.** The executable's line `capability.accuracy` holds a number that goes up
when what a program relies on changes. The row is offered for a level of 1 or more (issue
2332). At a level of 2 or more the word in force can be read, and the lines round a transient
keep it and put it back (above); nothing else is built on a level.

**The executable is asked once per opening of the form**, and what it said is kept by its
file's path, date and size (issue 2332). Building the form again (a click on another analysis,
`Advanced`), a key, a redraw, the Analyses list and the options form read what is kept and start
no program. A bench with no word starts no program at the run's door either.

## The proof that the word acts

Measured on 16 December 2026 on the latest build of the fork (the one that answers
`--features`), one bench with an operating point, an AC analysis and a transient, run through
ASE-L (section P of the suite, which prints the figures on every run):

| the transient's word | what the run's log says | time points |
|---|---|---|
| `conservative` | `Note: accuracy=conservative: reltol=0.0001 method=gear …` | 620 |
| `moderate` | nothing | 319 |
| no word (a state of before) | nothing | 319 |
| `liberal` | `Note: accuracy=liberal: reltol=0.01 method=trap …` | 150 |

The operating point's and the AC analysis's blocks of the result file are the same bytes in all
of them. The rows assert the order (more points, the same, fewer), the note and the untouched
blocks, not the figures, so another build may give other counts.

## Limits

- **Offered with an executable that states `capability.accuracy` at a level of 1 or more**: the
  fork's build that has the switch `--features`. The stock ngspice and an earlier build of the
  fork take the option line in silence and do nothing with it; with them the row is greyed.
- **A line `.option accuracy=…` of the netlist** is left where it is, and with it the form
  cannot ask for `moderate` for one transient: `moderate` in the form means "nothing written".
- **With an earlier build of the fork (the option at level 1), what is put back after a
  transient with a word is read from the netlist's own cards, and not every form of the line
  is read.** (With a build that can be asked for the word in force nothing is read and the
  netlist's own word holds wherever it was given.) Read (the word of the line is put back): `.option` and
  `.options` in any letters, with blanks or a tab, blanks round the `=`, on a `+` continuation
  line, among other options, with a comment behind a blank, the later of two lines, the first
  of two on one card. NOT read, so `moderate` is put back: the line in a file the netlist
  includes; `option accuracy=…` in a command block of the schematic; and four odd spellings:
  the word in double quotes, a comment line between the card and its `+ accuracy=…` line, a
  `;` comment with no blank in front, and `.optionx` (the simulator takes any word that begins
  `.option`). What then happens: with two enabled transients in one bench, the first with a
  word of the form, the second left at `moderate`, the second runs `moderate` and not as that
  line says, with no line in the log. A bench with one transient, or with no word in the form,
  is not touched by this. The row's tool tip says in one sentence that a line in an included
  file or in a command block is not read.
- **Where the keep line or the put-back fails, the run is not refused** (a build that can be
  asked for the word in force; no guard line is written into the deck for it). It fails where
  a line of the transient's own verbatim block lets the variable `ase_kept_accuracy` go, or
  where an executable states level 2 and has no variable `curaccuracy`: the run ends as it
  would, its log has two `Error:` lines, and every later transient of that run runs with the
  form's word.
- **A variable `ase_kept_accuracy` of the user's own command block is overwritten and let
  go** by the lines round a transient with a word.
- **An executable that states the capability and no line of the option's words** is served
  the three declared words (`conservative`, `moderate`, `liberal`).
- **A transient that is switched off** is not held against the bench, and `OK` of its form is
  not refused.
- **The word is shown behind the transient's line in the Analyses list of the session window
  only.** The handle grid of the Choose form and Analyses > List do not show it (left as it is;
  Open 2).
- **An executable that needs more than the deadline at every ask** (2 seconds, twice) cannot
  run a bench with a word at all: each press of Run waits about four seconds and is refused
  with "press Run again". The export, Export for Optimizer, the deck's display and a
  campaign's start stand the same four seconds (two asks) and say "do it again"; the form's
  opening stands two (one ask) and says the same thing its own way ("not offered for now").
- **On a machine with no `timeout` program** (Windows today) the executable is not asked
  (issue 2332), so the row is greyed there and a bench with a word is refused with that
  reason's sentence.
- **What a word does to the largest time step is said only where the executable states it**
  (`option.accuracy.rule`, which the tool tip quotes as printed). With a build that states no
  such line the tip has the two sentences for `reltol` and `method` and nothing about the
  step; ASE-L holds no figure of its own.
- **Older, not this issue's: Run writes the deck before it finds that no simulator can be
  started.** For a bench with a word the refusal now comes first, so nothing is written; for a
  bench without a word the deck, a log and a state file are in the run folder when the run
  says `cannot start simulator`.

## Open

1. The deck preview of Simulation > Options does not show the two `option` lines round the
   transient; the deck that is written does.
2. The word is shown in the Analyses list of the session window. The handle grid of the Choose
   form and Analyses > List do not show it (the user's to say whether they should).
3. A fourth state "as the schematic says" beside the three words, for a netlist that has its
   own `.option accuracy=…` line: the user's to say; not built.
4. A look by the user: the row, the greyed row with its line, the refusal in the form, and the
   balloon of the tool tip, on the user's own screen with a bench of their own. The rehearsal
   here was scripted, off screen, at 1366x768 and at 1920x1080.
5. The temperature schedule of a transient (the other feature of the user's message) is another
   item; its row comes into the same form.
