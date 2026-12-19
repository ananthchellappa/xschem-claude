# 2353 — ASE-L: a long transient that the simulator gives up after a checkpoint is a failed run, on every ngspice

**STAMP:** `v1 claim=fixed tree=4a341bf48 stamped=2026-12-18 fix=taken open=2`

One item of the fourth batch of the twelfth round of the batch `doc/claude/left_1915_batch/`
(item H). The receipt is `doc/claude/left_1915_batch/receipts/R15-H-fix.md`; the decks ASE-L
wrote, the simulators' outputs and the hand decks are in `/home/analog/gbs15/R15/H/p1/`,
`/home/analog/gbs15/R15/H/r1/`, `/home/analog/gbs15/R15/H/r2/` and
`/home/analog/gbs15/R15/H/r3/`. The suite is
`tests/headless/test_ase_checkpointed_tran_that_fails_2353.tcl`.

## Where it comes from

A transient of 100,000 points or more is run in pieces (`ase::ckpt_plan`): the deck arms a
`stop after <points>`, starts the transient, and at each stop writes a checkpoint, arms the
next stop and says `resume`, until the transient ends short of the next stop. That is what
lets Simulation > `Stop` keep what a long run had computed. Behind the loop the deck asks the
simulator's `$sim_status` (the guard: `echo RUN-FAILED`, `quit 1`), then writes the results
file, the measurements and the marker of a finished run.

A piece that the simulator gives up (`Timestep too small`, `simulation aborted`) ends the loop
exactly as a finished transient does: short of the next stop.

## What it was

Measured on 18 December 2026 with a bench of this issue's suite, run by ASE-L's own `Run`
(`tran 1n 200u`, a source that falls at 100 us into a comparator with no stable answer; two
checkpoints passed, the piece after them given up at 100.001 us):

* **the stock ngspice 45.2** leaves `$sim_status` at 0 behind such a `resume` (the value the
  `tran` left when its first piece was paused). The guard passed, the transient of 100,028
  points of 200,014 was written into the results file, the measurements were taken over it
  (`amax = 8.622346e-01` in the Simulation Log), the marker of a finished run was printed and
  the simulator ended with status 0. The session window showed `Status: Ready` on green, the
  Command window `ase: simulation finished (exit 0), log: ...`, and nothing anywhere said that
  half of the run was missing. The checkpoint file was removed as that of a finished run.
* **the fork build (ver_55) of 18 December**, which reports a resume's own outcome in
  `$sim_status`: the guard fired, `Status: Error`, no results file, the checkpoint file kept
  at 80,000 points. The reason quoted was wrong: `ase: the simulator's first error line:
  doAnalyses: pause requested`, the line the simulator prints at every checkpoint, which
  stands above the line that says why the piece was given up. (By the measurement that opened
  this issue, a fork build of the same morning, before that one, ended as the stock one does.)
* On both, the line about what was kept read `ase: salvage -- this run was stopped: the
  analyses that finished are in the results file, and ...` after a run that nobody had
  stopped and that had no results file.

## What it is now

* **For a simulator that does not state its features (the stock ngspice), the deck compares
  the time the transient reached with the time it was asked to run to**, behind the loop and
  its `delete all`, above the guard and the write block
  (`ase::backend::ngspice::ckpt_end_test`, called by `render_deck`):

      if $?autostop = 0
        if time[length(time) - 1] < 0.0001999985
          unset appendwrite
          remzerovec
          write <run folder>/ckb_ase.raw.ckpt.tmp
          shell mv -f <run folder>/ckb_ase.raw.ckpt.tmp <run folder>/ckb_ase.raw.ckpt
          set appendwrite
          let ckend = time[length(time) - 1]
          echo ASE-TRAN-SHORT $&ckend 0.0002
          echo RUN-FAILED
          quit 1
        end
      end

  The number is the row's stop time less one and a half steps: of the print step, or of the
  maximum step where the row gives one that is smaller. A run that fell short ends there as
  any failed analysis does: `RUN-FAILED` in the Simulation Log, status 1, no results file, no
  measurement, no marker of a finished run. The window shows `Status: Error` and the Command
  window says `ase: simulation failed (exit 1); log: ...`.
* **Where that test ends a run it loses nothing and says what it saw.** Before the two lines
  of a failed run the deck writes the transient's plot as it stands into the checkpoint file,
  by the loop's own lines for a checkpoint (through the temporary name), and prints the time
  the transient reached and the time it was asked to run to (`ASE-TRAN-SHORT 0.000100001
  0.0002`). So every point computed is kept (100,028 in the bench, where the last checkpoint
  held 80,000), and the Command window's line says where the transient ended.
* **For an executable that states its features (`ngspice --features`, the fork's ver_55) the
  deck is the deck of before**: its own guard fails such a run (measured on the build of 18
  December, 12:09, with no end test in the deck: `RUN-FAILED`, status 1), and nothing more is
  asked of it.
* **A bench that can end its transient by its own word has no such test and reads as it
  always did**: a finished run with the plot it asked for. That is a bench with a `stop` line
  of its own (among the row's own lines, the pre-commands, or in a block of commands of the
  netlist) or with the option `autostop`: the word in what the deck carries (a row of the
  bench's options, a line of the netlist, a command), or the simulator's own variable at run
  time (the `if $?autostop = 0` above; for the option set in a start-up file of the
  simulator). **The files the netlist includes and the files of the bench's own include list
  are read too**, by the walk that looks for the seed card in them (`ase::run_seed_scan`,
  with its rules: an include line outside a subcircuit, three files deep, a megabyte a file
  at most, a name looked for beside the netlist): a `stop` line in a block of commands there,
  or the word `autostop`, withholds the test (`ase::backend::ngspice::ckpt_ends_itself`,
  `ckpt_own_end_line`). A deck with the test and without these rules calls such runs failed
  (measured; the rows of the suite's section F hold each way on both simulators).
* **The reason quoted is the simulator's own**: `ase: the simulator's first error line:
  doAnalyses: TRAN: Timestep too small; time = 0.000100001, timestep = 1.25e-21: trouble with
  node "out"`. The simulator's line for a stop that fired (`doAnalyses: pause requested`) is
  passed over when the reason of a failed run is looked for
  (`ase::backend::ngspice::run_error_line`). That holds for every failed run of a deck with a
  transient in pieces, whichever analysis failed, on every simulator.
* **The line about what was kept says that the run failed, and where** (`ase::ckpt_report`).
  Where the deck's own test ended the run and the simulator said why (the bench above, stock):
  `ase: salvage -- this run failed: its transient ended at 100.001 us of the 200 us it was
  asked to run to. Every point computed is kept: the 'Transient Analysis' plot at 100028
  points, in ckb_ase.raw.ckpt.`, with the simulator's reason on the next line. Where the
  simulator gave no reason (it did not give the transient up: the bench ended it by a word no
  reading saw, or the simulator stopped short in silence), the line names the cure: `ase:
  salvage -- this run failed: its transient ended at 2.71028 us of the 200 us it was asked to
  run to, and the simulator gave no reason. Every point computed is kept: the 'Transient
  Analysis' plot at 2718 points, in ckb_ase.raw.ckpt. If the bench ends its transient itself
  by a line ASE-L does not read, write that line (a 'stop', or the option 'autostop') into
  the bench's pre-commands or its netlist: the run is then not judged by its end time.` With
  an analysis in front whose plot is in the results file, `The analyses that finished before
  it are in the results file.` follows the sentence about the points.
* **Where the simulator gave no reason and the loop of pieces gave up going on under the
  option `interp`** (issue 2356: on the stock ngspice the loop goes on from a pause that
  brought no new row, up to a bound), the line names that option and its cure in place of
  the one above: `... and the simulator gave no reason. Every point computed is kept: the
  'Transient Analysis' plot at 100000 points, in ckb_ase.raw.ckpt. The option 'interp' is
  set: with it this ngspice pauses again and again at a checkpoint without a new point, and
  ASE-L gave up going on. Take the option out and run again.` The loop says it by a third
  word on the deck's line (`ASE-TRAN-SHORT 9.9999E-05 0.00025 interp`), from its own count
  of such pauses; the deck's writer does not read the bench for the option any more. Issue
  2356's file has the measure and the rows.
* **Where the simulator's own guard ended the run** (a build that states its features), the
  checkpoint file holds the last checkpoint and the line says so: `ase: salvage -- this run
  failed: the 'Transient Analysis' plot the simulator was filling was kept at 80000 points of
  an estimated 200000, in ckb_ase.raw.ckpt.`; with an analysis in front `this run failed: the
  analyses that finished are in the results file, and the 'Transient Analysis' plot ...`;
  before its first checkpoint `this run failed before its first checkpoint, so the analysis
  that was running kept nothing.`; after the plot of the transient was written and a later
  analysis failed `this run failed after its 'Transient Analysis' plot was written: ...`.
* A failed run is told from a stopped one by the deck's own line `RUN-FAILED` in the run's
  output; what a run ended by Simulation > `Stop` says is what it said, to the letter.
* **A run that finishes is what it was.** The results file of the good twin (the same bench,
  the source does not fall) is the file of before byte for byte apart from the time of day in
  its `Date:` line, on both simulators (200,014 points). On the stock ngspice the deck gained
  the lines of the test and nothing else moved; for the fork's ver_55 no line of the deck
  moved.

Why a test in the deck and not in ASE-L's reading of the run: a test after the run would
find the short transient already in the results file, the measurements taken over it and the
status 0 handed to everything that reads it (a campaign, the optimizer's export, the plots).
Ended in the deck, the run takes the road every failed run takes, and nothing downstream
needs to know of pieces.

## What was measured about the option and about the end of a finished run

* `$?autostop`, read behind the loop, is 1 on both simulators for `.options autostop` on a
  line of the netlist, for the same line written from the bench's options, and for a command
  `option autostop` or `set autostop` (each with a `.meas` card that is fulfilled: the
  transient ends itself after 1,725 points of 200,014). It is 0 without the word and after a
  command `unset autostop` (the whole run).
* It is 0 in one case where the transient is still ended early: the option with no `.meas`
  card at all. Both simulators print `Option autostop is not available, ignored!`, drop the
  variable, and end the transient after two rows. That is why the word is also looked for in
  the deck's text.
* `.options autostop=0`: the variable reads 1 and the run goes to its end.
* A finished transient ended on its stop time in every variant measured, on both simulators:
  plain, with a maximum step (`tran 100n 250u 0 1n`, `tran 10u 250u 0 1n`), with a late start,
  with `uic`, with a stop time that is no multiple of the step, and with the rows put on the
  print step by `.options interp` (`tran 0.7n 100u` under it: one rounding short of 100 us).
  Not every transient under that option does, on the stock ngspice: the Limit about the loop.
* The loop's own lines for a checkpoint, put behind the loop inside the test (hand decks on
  the stock ngspice): behind the transient that was given up at 100.001 us the file holds
  100,028 points, the plot's own count; behind a twin that a `stop` behind an alias ended it
  holds 2,718, the plot's own count; a vector made in front of the `write` is a ninth column
  of the file, so the one the deck makes stands behind it.
* The option `interp`, on the stock ngspice, with a bench whose loop of pieces ended at its
  first checkpoint under it before issue 2356 (a pulse with 10 ps edges every 1 us, `tran 1n
  250u`: 50,000 rows to 49.999 us): `.options interp`, a command `option interp` and a
  command `set interp` each gave that short run; `.options interp=0` and `.options interp=1`
  gave the whole run (256,664 rows), and so did the word in any other place. Since issue 2356
  each of the first three is a whole run of 250,001 rows.

## Limits

* **A bench that can end its transient itself.** On the stock ngspice a transient that is
  GIVEN UP in such a bench (the option `autostop`, also as `autostop=0`; a `stop` line of the
  bench) reads complete, as before this issue. The fork's ver_55 fails it by its guard.
* **A word no reading of the bench sees**: a `stop` behind an `alias`; the option in a
  start-up file of the simulator with no `.meas` card anywhere (the simulator then ends the
  transient after two rows and drops the variable); a file more than three includes deep, or
  larger than a megabyte, or not found beside the netlist. On the stock ngspice such a run
  reads failed, where before this issue it read complete. It loses nothing: every point is in
  the checkpoint file, and the Command window's line says where the transient ended and
  names the cure (write the line where ASE-L reads it).
* **Under the option `interp` the stock ngspice pauses again at a checkpoint with no new
  row** (where its own steps are finer than the print step there). Before issue 2356 the
  loop of pieces took that for the end: such a transient read short and complete before this
  issue, and failed with every row kept since. Issue 2356 makes the loop go on, and the run
  is whole. What is left is a loop that gives up at its bound (more than 100,000 such pauses
  in one analysis): that run reads failed here, every row kept, with the sentence that names
  the option.
* **A fork build that states its features and still leaves `$sim_status` at 0 behind a
  `resume`**: no end test is written for it, so a transient given up after a checkpoint reads
  complete there, as before this issue. Hand decks of 18 December, 06:04, on the ver_55 build
  of that hour ended such a run with status 0; the builds since 07:18 that day report the
  resume's own outcome, and the two that ASE-L's own run was measured on fail it by the guard.
* **The last step and a half.** A transient given up within one and a half steps of its stop
  time passes the test (the print step, or the maximum step where it is smaller). Measured on
  the stock ngspice with `tran 1n 110u`: a fault 1 ns or 2 ns before the stop reads complete,
  3 ns before and earlier reads failed.
* **A row whose stop or step is no plain number** (a design variable, an expression) is never
  run in pieces: it has no loop and no end test, one `tran` with the guard behind it, and the
  guard sees its failure on every simulator. The same for a transient below 100,000 points.
* **A stop request that outlives the loop.** Measured by a hand deck (ASE-L's own deck for two
  transients, only the checkpoint spacing changed so that a checkpoint falls on the very last
  point of the first one): on the stock ngspice 45.2 the transient behind was interrupted at
  its first point, the guard passed and the run read as complete with a one-point plot; on the
  fork build of 18 December both ran whole. Not cured here (Open, 2). Measured a second time
  with two transients in one run (`tran 1n 250u`, 250,008 rows, then `tran 1n 20u`), only the
  spacing of the checkpoints changed:

  | spacing | stock: the analysis behind | fork ver_55: the analysis behind |
  |---|---|---|
  | the row count, a half or a third of it (the last checkpoint ON the last row) | 1 point, status 0, reads complete | whole (20,008 points) |
  | the row count less one | whole | whole |
  | the row count plus one (no checkpoint) | whole | whole |
  | 20 ordinary lengths, 100 us to 350 us, a fifth of the estimate | whole in all 20 | whole in all 20 |

  Exact on the stock ngspice when the row count is a whole multiple of the spacing; harmless
  on the fork's ver_55.

## Open

1. Closed on 18 December 2026: the words of the line about what a run that FAILED kept
   ("What it is now").
2. A transient whose last point is exactly a checkpoint: the stop armed for that row is met
   by the last row, the stock ngspice keeps the pause it asks for and takes it at the first
   point of the next transient of the run, which then has ONE row in a run that reads
   finished (exit 0). Removing the stop does not take the pause back. Under the option
   `interp` this was the rule for a transient with `uic` and not rare; issue 2356 measured
   it, and under the option its deck arms no stop, neither the first piece's nor one behind
   a checkpoint, for a row count the transient is going to end on (its rows N and P). It STANDS without the option, where
   the rows are the simulator's own steps and the deck cannot tell the last one: rare by
   arithmetic there (the row count would have to be a whole multiple of a piece), measured
   by hand decks only (the table under Limits).
3. Closed on 18 December 2026: the end of a finished run under `.options interp` (measured:
   on its stop time, the section above the Limits).
4. A long transient that stops converging late may never end on the stock ngspice (met beside
   this issue with a fault at 130 us of `tran 1n 250u`: rows at one time for as long as the
   run was left, the checkpoint file rewritten, memory growing). Not this issue's; the suite's
   own failing run gives up at once on both simulators and has no bound of its own: a build
   that did not give up would end at the harness's time limit.
