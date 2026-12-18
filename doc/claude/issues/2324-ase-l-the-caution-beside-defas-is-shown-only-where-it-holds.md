# 2324 — ASE-L Simulation > `Options…`, `All options`: the caution beside `defas` is shown only where it holds

**STAMP:** `v1 claim=fixed tree=fcc8b7179 stamped=2026-12-18 fix=taken open=1`

One item of the fourth batch of the twelfth round of the batch `doc/claude/left_1915_batch/`
(item T, part 1). The receipt is `doc/claude/left_1915_batch/receipts/R15-T-fix.md` (its part
"Part 1"); the probes, pictures and logs are in `/home/analog/gbs15/R15/T/` (`look1/`, `p1/`,
`runs/`). The suite is `tests/headless/test_ase_defas_caution_2324.tcl`.

## Where it comes from

`.options defas` is the default source area of the MOS devices. The stock ngspice stores it as
the default DRAIN area (the option's entry in `src/ase.tcl` names the place in the simulator's
source), and ASE-L says so beside the option. The fork's ver_55 mended the slip and says so
itself: its answer to `ngspice --features` holds the line `capability.defas=1`. What is built
here was chosen by the driver on the live page of decisions (card 301) under the user's
standing words of 11 December 2026; the user can overrule it.

## What it was

Measured on 18 December 2026 on the tree at `fcc8b7179`, with the user's start line, Tools >
`Launch ASE-L`, Session > `Load State`, `ngspice_state1`, Simulation > `Options…`, the tab
`All options`, `Show all`, the row `defas` selected. The line under the list said, with the
ngspice of the user's link (which states `capability.defas=1`) as with the stock one:

    Default MOSfet area of source  |  CAVEAT: .options defas sets the DRAIN area: cktsopt.c:111-113 writes TSKdefaultMosAD, the same field the OPT_DEFAD arm three lines above writes

So a designer on the mended build was warned off an option that does there what its name says.

## What it is now

The caution is shown only where it holds. With an executable whose answer states
`capability.defas` at a level of 1 or more, the line under the list is

    Default MOSfet area of source

With every other executable it is the line of before, caution included: one without the switch
(the stock ngspice 45.2, an earlier build of the fork), one whose answer has no such line or
has it at 0, one whose answer is in a later format or could not be read, and one that nobody
has asked yet in this session.

**Which program.** The one a run of this session would start now (the session's own choice of
a simulator). The line reads what is KEPT about that program and starts nothing: the question
is asked when the form's tab `Global` comes in front (issue 2322) and when Analyses >
`Choose…` opens (issue 2333), and what a program said is kept for the session. The form opened
from an analysis form's `Options…`, `Simulator Options…` comes up on the list with that
analysis as its `Scope`; with `Scope` set to `Global` the row `defas` is there and shows no
caution on the mended build.

**Every place that names the slip.** One place shows it: that line under the list. No tool
tip, no line of the Command window, no line of the deck preview and no check of the netlist
names it (the entry's `defect` text has that one reader, `ase::ui::optsheet_detail` through
`ase::ui::optsheet_caution`; with `defas` set for the bench the Command window and the deck
preview were read and say nothing of it). The cautions of the other options of the list (`scale`, `wnflag`) are said as before.

**The entry says how it is mended.** The option's entry keeps its `defect` text and gains the
key `fixedby capability.defas`: the line of an executable's answer under which the defect does
not hold. `ase::opt_defect_holds` is the one rule; another option whose defect a later build
mends is one more such key.

## Limits

- A program that nobody asked in this session shows the caution until one of the two forms
  asked it: the form opened on the list by a script, before any of them, shows it also on the
  mended build.
- The line under the list follows a simulator picked for the session while the form is up
  (Setup > `Simulators…`, `Use this one`), with no click of the row, from what is kept about the
  program picked (`ase::ui::gopt_sim_picked`). Where the tab `Global` asked at this opening, the
  program picked is asked at the pick (issue 2322), so a mended build nobody had asked shows no
  caution at once. In a form opened on the list, whose tab `Global` was never in front, nothing
  is started at the pick: a program nobody asked shows the caution, a mended one too, until
  that tab is brought in front and asks it; the line then follows at once (`ase::ui::gopt_ask`).
  The line does not follow an entry whose path is edited in the dialog while the form is up,
  nor a choice changed by a script with no pick: it is then as of the last click of the row.
- Where the deck of the defaults got no answer from the program and the bench holds no
  accuracy word, the tab `Global` does not ask what the program has (issue 2322's limit), and
  the caution stays.
- The catalogue's own answer `ase::opt_offer ngspice defas` is `caveat` as before: it says
  what the entry holds, not what an executable states.

## Open

1. **The sentence itself** names a place in the simulator's source (`cktsopt.c:111-113 writes
   TSKdefaultMosAD…`), not what a designer should do. It is shown as it was; a sentence in a
   designer's words ("on this ngspice `defas` sets the drain area: give `as=` on the devices")
   is not built.
