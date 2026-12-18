# 2322 — ASE-L Simulation > `Options…`, tab `Global`: the unit and the rule sentence that the executable itself states

**STAMP:** `v1 claim=fixed tree=fcc8b7179 stamped=2026-12-18 fix=taken open=2`

One item of the fourth batch of the twelfth round of the batch `doc/claude/left_1915_batch/`
(item T, part 1). The receipt is `doc/claude/left_1915_batch/receipts/R15-T-fix.md` (its part
"Part 1" and what follows it there); the probes, pictures and logs are in
`/home/analog/gbs15/R15/T/` (`look1/`, `p1/`, `r1/`, `r2/`, `runs/`). The suite is
`tests/headless/test_ase_global_unit_rule_2322.tcl`.

## Where it comes from

Issue 2332 made ASE-L ask an ngspice executable what it has (`ngspice --features`) and left
open (its Open 1) that the executable states a rule line for some options while the tab `Global`
still showed the two rules ASE-L holds itself. What the user wrote on 15 December 2026 is
"proceed with your recommendation", to the driver's recommendation that ASE-L asks the
executable itself, with no manifest file and no version numbers, and that stock ngspice keeps
the probe decks. What is built here was chosen by the driver on the live page of decisions
(card 300) under the user's standing words of 11 December 2026; the user can overrule it.

## What it was

Measured on 18 December 2026 on the tree at `fcc8b7179`, with the user's start line, Tools >
`Launch ASE-L`, Session > `Load State`, `ngspice_state1`, Simulation > `Options…`, at 1366x768
and at 1920x1080, with the ngspice of the user's link (the fork's ver_55, which has the switch)
and with the stock ngspice 45.2:

- **The unit** stood in the row's label, left of the field: `abstol (A)`, `vntol (V)`,
  `chgtol (C)`, `gmin (S)`. It came from a table ASE-L holds, the same for every executable.
- **The rule** was one of two sentences ASE-L holds itself, said only where the figure in the
  field met it: for `trtol` `With an XSPICE code model (an A device) in the circuit ngspice runs
  trtol as 1, also for a value above 1 set here.`, for `itl4` `ngspice runs an iteration limit
  below 100 as 100.`. The tips of `itl1` (its default is 100, so a typed 50 was run as 100 with
  no word), `maxord`, `reltol` and `method` said nothing of a rule (the last two say one since
  issue 2333, and only while a transient of the bench holds an accuracy word).
- The form did not ask the executable what it has, unless the bench held such a word.

## What it is now

**One question per opening, to the program a run of this session starts.** When the tab
`Global` first comes in front, the session's own simulator is asked: first the small deck of
the defaults, as before, and then, where it answered the deck, what it has, once: one start of
`ngspice --features` at most, and none when its answer is already kept (issue 2332 keeps what
a program said by the file's path, date and size). Every label and every tool tip of that
opening reads this one answer; switching the tab, typing and reading a tip start nothing.

**With two session windows** each form asks its own session's program, whichever window
picked a simulator last (`ase::opt_defaults_of_session`: the session's choice is in force for
the ask and what was in force is put back). Before, the deck went to the program in force for
the whole process (issue 2283 as built): the form of a session whose entry skips start-up
files showed what such a file sets when the other session had picked last, and a tip could
name two files.

**A simulator picked while the form is up** (Setup > `Simulators…`, `Use this one`) is asked
as the first was, where the tab `Global` asked at this opening: the labels, the tips and the
fields that show a default follow it, the line under the list `All options` too, and what is
typed in a field stays (`ase::ui::gopt_sim_picked`, one call in `ase::ui::simdlg_use`, the one
place a pick is applied).

**What the build of the user's link states for the twelve options of the tab** (its answer of
18 December 2026):

| option | unit | rule |
| --- | --- | --- |
| `reltol` | none | a transient under accuracy=liberal runs 10 times the value, up to 0.01, and under accuracy=conservative a tenth of it |
| `abstol` | A | none |
| `vntol` | V | none |
| `chgtol` | C | none |
| `trtol` | none | a value above 1, the default too, runs as 1 in a circuit that holds a code model, or as the variable xtrtol says when that is set |
| `gmin` | S | none |
| `method` | none | a transient under accuracy=conservative runs gear unless a method is given |
| `maxord` | none | a value above 2 runs as 2: a transient has the orders 1 and 2 |
| `itl1`, `itl4` | none | a value below 100 runs as 100 |
| `gminsteps`, `srcsteps` | none | none |

**The unit** is shown where it was, in the row's label directly left of the field
(`abstol (A)`), and is now the one the executable states. For the build above these are the
four units the tab showed before, so the rows look as they did and the form has its size of
before: at 1366x768 it is 937x600 with `OK` and `Cancel` in view, and dragged to 300 pixels
high `OK` (the two buttons share one row at the foot) is still in view inside it.

**The rule** is in the field's tool tip, as one line that names the file and quotes the
executable's sentence as it prints it:

    /home/analog/.local/bin/ngspice states for itl4: a value below 100 runs as 100.
    /home/analog/.local/bin/ngspice states for maxord: a value above 2 runs as 2: a transient has the orders 1 and 2.
    /home/analog/.local/bin/ngspice states for trtol: a value above 1, the default too, runs as 1 in a circuit that holds a code model, or as the variable xtrtol says when that is set.

The line stands for every value of the field, a typed one too (with 50 typed for `itl1` the tip
still says that a value below 100 runs as 100): it is about the option, not about the figure
shown. It takes the place of ASE-L's own sentence for `trtol` and `itl4`. The few words behind
a default (`10 (runs as 100)`, `7 (1 with a code model)`) are as before.

For `trtol` alone one line of xschem's own follows the executable's sentence, on a line of its
own and not said as the executable's: `A code model is an XSPICE device (an A device on the
sheet).` The executable's sentence names no device a designer finds on a sheet; ASE-L's own
sentence did (the adapter's table, key `gloss`).

**Once.** While a transient of the bench holds an accuracy word, issue 2333's line already
quotes the executable's sentence for `reltol` and `method` behind the analysis it names; the
sentence is then not said a second time. With a word or without, each tip says it once.

**Where the executable states nothing for an option it describes, nothing is shown.** An
executable whose answer describes the option (it holds the line `option.<name>.type`) and
states no unit for it gets a label without a unit; one that states no rule for it gets no rule
line, and the words `(runs as 100)` or `(1 with a code model)` are not put behind its default
either: that executable says the option runs as it is set. No table of ASE-L fills such a gap.

**An option the answer does not describe at all** (an answer that ends before it, an option
the executable does not list) is shown as for an executable without the switch: ASE-L's own
unit, its words behind the default and its sentence. The answer's silence says nothing there.
No ngspice on this machine gives such an answer; it was driven with stand-ins.

**The defaults are found as before**, by the small deck that is started as a run is, so that a
figure an installation's start-up file sets is the one shown. The executable's own
`option.<name>.default` line is not shown (it reads no start-up file).

**An executable without the switch** (the stock ngspice 45.2, an earlier build of the fork)
shows the tab as it was: the labels, the fields, the lines of meaning and all twelve tips were
compared before and after the change in the user's form at both sizes and are the same text.
It is asked the one question once in a session ("no such switch" is kept).

## Limits

- A program that gives the deck of the defaults no answer is not asked what it has (it is
  not waited for a second time at one opening); the tab then shows ASE-L's own units and
  sentences. On a bench that holds an accuracy word, or a ticked box of issue 2334, it is asked
  as before this issue.
- A unit longer than 12 characters and a rule longer than 400 are cut there and end in `…`.
- The few words behind a default (`runs as 100`, `1 with a code model`) are ASE-L's own, shown
  where the executable states a rule for the option or states nothing at all; the executable
  has no short form of its sentence.
- A form opened on the list (from an analysis form) is sized before the executable is asked;
  an executable that states a longer unit than ASE-L's table widens the label column of the
  tab `Global` inside that size.
- The form follows a simulator PICKED (`Use this one`). It does not follow an entry whose
  path is edited in Setup > `Simulators…` while the form is up, nor a session's choice changed
  by a script with no pick: the labels and the tips are then what the opening read, as the
  defaults are, until the form is opened anew. A form opened on the list, whose tab `Global`
  was never in front, asks when that tab comes in front.
- A pick of a program that answers nothing, made while the form is up and its tab `Global` has
  asked, holds the Simulators form for about 2 s (the wait for the deck of the defaults); the
  next pick of that program is at once, because that it gave no answer is kept. Where a
  transient of the bench holds an accuracy word it is about 2 s at every pick of it: an answer
  that did not come in time is not kept (Open 3).
- The list `All options` is not touched: its line `CLAMPED: …` for `itl1`, `itl2` and `itl4`
  is ASE-L's own sentence on every executable (issue 2332, Open 2).
- A machine with no `timeout` program is not asked the question at all (issue 2332's limit).

## Open

1. **Where the unit stands.** It stays in the row's label, left of the field. Putting it right
   of the field instead would move every line of meaning to the right on a form that has 9
   pixels of room at 1366x768.
2. ~~**The line of meaning of `maxord`**~~ Built since, on 18 December 2026: the line said
   `Highest integration order: up to 2 for trap, 6 for gear` and says `Highest integration
   order of a transient: 1 or 2`. Measured on 18 December 2026 on the stock ngspice 45.2 and
   on the build of the user's link (an LC tank, `method=gear`, `maxord` 1, 2, 3, 4, 6): a
   transient with 3, 4 or 6 runs as with 2 on both, with gear and with trap, so the old line was
   true on neither and the executable's sentence holds for the stock one too. The field still
   takes 1 to 6, as the simulator does.
3. **A program that gives the deck no answer** could still be asked what it has, at the price
   of a second wait of up to two seconds at each opening for a program that answers nothing.
4. ~~**Which program the deck of the defaults asks**~~ Built since, on 18 December 2026: the
   session's own (above, "With two session windows"). It was issue 2283's as built, found
   beside this issue and measured on 18 December 2026 with two session windows.
