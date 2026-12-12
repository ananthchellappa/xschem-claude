# 2214 — ASE-L: a noise analysis under the KLU solver is a caution, not a refusal

**STAMP:** `v1 claim=fixed tree=e167d3484 stamped=2026-12-12 fix=taken open=3`

Item WA of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card
`the-refusal-of-noise-under-klu-is-out-of-date-for-your-simulator-and-right-for-stock-ngspice`,
option `caution` ("The refusal becomes a caution: the run goes on with one line that is true
of both simulators"). The measurements on both simulators are in the look
`/home/analog/gbs15/driver/look11_N.md` (card 1). Receipt:
`doc/claude/left_1915_batch/receipts/R12-WA-fix.md`. Suite:
`tests/headless/test_noise_under_klu_is_a_caution_2214.tcl`.

## What a designer did and saw

With `klu` ticked in Simulation > `Options…` and a noise analysis ticked, `Netlist and Run`
was refused before the simulator started:

    ase: the noise analysis cannot run: ngspice does not support noise analysis under the KLU solver
    ase:   fix: select the `sparse` solver for this run

That is true of stock ngspice 45.2, which refuses the analysis itself
(`Error: Noise simulation is not (yet) supported with 'option KLU'.`), and not of a newer
build, which runs it under KLU with the figures it gives under sparse (the look). ASE-L's
check refused the run for every simulator.

## What it does now

The check (the arm `noise_klu` of `ase::needs_eval`, `src/ase.tcl`) answers a caution. The
run goes on, with one line in the Command window before it:

    ase: the noise analysis: stock ngspice 45.2 refuses a noise analysis under the KLU solver; ASE-L does not hold the run back for it. Fix: if the run fails at the noise analysis, select the `sparse` solver

The Choose Analyses form shows the same sentence and fix in the note under the form, as a
caution where the refusal stood:

    ⚠ stock ngspice 45.2 refuses a noise analysis under the KLU solver; ASE-L does not hold the run back for it. Fix: if the run fails at the noise analysis, select the `sparse` solver

(row WA2214-K4 asks the form's own two procs; measured off screen with the user's start line
on the tree's bench `test_ac`, at 1920x1080 and at 1366x768: the note is shown whole, the
form keeps its size and `OK` stays in view).

- On a build that runs noise under KLU the run ends as any run (measured with the user's
  start line and their build, ngspice-54, on `test_ac`: `Status: Ready` after about 2 s, the
  Simulation Log says `Using KLU as Direct Linear Solver`, the line is said once).
- On stock ngspice the same line is said, then the run fails after the simulator has
  started. Measured at the second reading on stock 45.2 with `klu` ticked
  (`/home/analog/gbs15/driver/verify13_WA1.md`, F7): a noise analysis alone: the caution, then
  `ase: the simulator's first error line: Error: Noise simulation is not (yet) supported with
  'option KLU'.`, `ase: simulation failed (exit 1)`, `Status: Error`, no results; a noise
  analysis ticked above OR below a transient: `Status: Error` and a results file that holds
  the transient (in both orders).

Pole-zero under KLU is refused by both simulators: that check (`pz_klu`) is still a refusal
(row WA2214-K3).

## Limits

- **The line names a version, `stock ngspice 45.2`**: the one that was measured. A later
  stock release that runs noise under KLU would make the line out of date; it would still
  hold nothing back.
- **On stock ngspice the failure now comes later**: the look measured about half a minute on
  its bench before the run failed, where the refusal came at once. A deck, a log and, with
  another analysis beside the noise one, a results file are made where nothing was.
- **The caution is said at every such run, on both simulators**, also on the one that needs
  none (the card: "On your build the bench runs with one line in the Command window").
- **After a failure on stock ngspice the fix is no longer among the last lines**: the caution
  stands five lines above the failure's two lines in the Command window, and the session
  window shows `Status: Error` alone. The cause can still be found: the first error line
  names `'option KLU'`. Open 3.
- **The check reads the bench's own options only** (Simulation > `Options…`), as before: with
  `option klu` in a start file of the simulator and not in the bench, nothing is said, and a
  noise run on stock ngspice fails with the simulator's own sentence (the look; older).
- No run on stock ngspice was made by the builder: the figures are the look's and the
  second reader's. The suite runs a stand-in simulator and reads what ASE-L says and hands
  over; what stock ngspice then does is in no row.
- The row `PF230e` of `tests/headless/test_ase_preflight.tcl` pinned the refusal; it was
  turned with this issue.

## Open

1. The wording of the line (the driver's choice from the card's example; the card gave "if
   this run fails, select `sparse`").
2. Whether ASE-L should measure each simulator once and refuse only where it was measured
   refusing (the card's option `narrow`, not chosen).
3. Say the cure again beside the failure's line, when a run with a noise analysis under KLU
   fails at it (`build`, recommended: the fix then stands where the eye is; or `leave`). Not
   built.

## For the look

On stock ngspice (45.2), a bench with a noise analysis and `klu` ticked in Simulation >
`Options…`, Simulation > `Netlist and Run`: the session window ends on `Status: Error`. In the
Command window the last two lines are the simulator's first error line (it names
`'option KLU'`) and `ase: simulation failed (exit 1)`; the caution with its fix (`select the
`sparse` solver`) stands five lines above them, over the lines the run says at its start
(four in a session started by Tools > `Launch ASE-L`: the echo of the run's own line, one
of the five, is not written there; by the code, not measured).
On a build that runs noise under KLU the same caution is said once per run and the run ends
`Status: Ready`.
