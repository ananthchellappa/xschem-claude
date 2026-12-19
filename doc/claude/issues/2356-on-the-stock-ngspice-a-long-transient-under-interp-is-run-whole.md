# 2356 — ASE-L: on the stock ngspice a long transient under the option `interp` is run whole

**STAMP:** `v1 claim=fixed tree=6afceed04 stamped=2026-12-18 fix=taken open=2`

One item of the fourth batch of the twelfth round of the batch `doc/claude/left_1915_batch/`
(item H, its part about the loop). The receipt is
`doc/claude/left_1915_batch/receipts/R15-H6-fix.md`; the hand decks, the simulators' outputs
and the suite runs are in `/home/analog/gbs15/R15/H/p6/`. The suite is
`tests/headless/test_ase_checkpoint_loop_under_interp_2356.tcl`.

## What a designer saw

A bench sets the option `interp` (the rows of the result on the print step) and asks for a
long transient, 100,000 points or more, with the stock ngspice. ASE-L runs such a transient
in pieces, so that Simulation > `Stop` keeps what was computed. With a pulse source of 10 ps
edges every microsecond and `tran 1n 250u` the run ended after its first fifth:

* before issue 2353 it read as a finished run, green, with 50,000 rows to 49.999 us where
  250,001 rows to 250 us were asked for, and no word;
* since issue 2353 it read as a failed run, every row kept, with a line that named the
  option and said to take it out.

On the user's ngspice the same bench ran whole. Found on 18 December 2026, when issue 2353
was read against the two simulators.

## Why

A piece ends at a `stop after N`: the simulator pauses the transient when the plot has N
rows, the deck writes the checkpoint, arms the stop of the next piece and resumes. The stop
of the piece before stays armed. Under the option the stock ngspice keeps a row only on the
print step; a step of the simulator that falls between two rows leaves the row count where
it was, and a `stop after N` fires whenever the count IS N. So the old stop fires again at
every simulator step until the next row is kept, and the transient is paused again with the
rows it had. The loop of pieces asked only one thing at a pause, "are there as many rows as
the next checkpoint wants", took the answer "no" for the end of the transient, and went on
to write the results with the transient still paused. The user's ngspice asks its stops only
where a row was kept, so it never pauses twice.

## What was measured

By hand decks in ASE-L's shape on the stock ngspice 45.2 (`mk_m.py`, `chain.sh`; each deck
echoes what the loop reads at every pause):

| bench under the option | the loop as it was | the loop as it is now | one piece, no checkpoint |
|---|---|---|---|
| the pulse, `tran 1n 250u` | 2 pauses, both at 50,000 rows and 49.999 us: 50,000 rows | 250,001 rows to 250 us, 2 pauses with no new row | 250,001 rows |
| the pulse, `tran 10n 2.5m` | 3 pauses, the last two at 100,000 rows: 100,000 rows | 250,001 rows to 2.5 ms, 1 such pause | 250,001 rows |
| no pulse, `tran 1n 250u`, maximum step 0.5n | 2 pauses at 50,000 rows: 50,000 rows. (The hand deck has a checkpoint every 50,000 rows. ASE-L's own deck for this bench has one every 100,000, and its run ended at 100,000 rows.) | 250,001 rows to 250 us, 5 such pauses in the hand deck (one at each checkpoint); ASE-L's own deck writes 2 checkpoints and goes on from the pauses behind them | 250,001 rows |
| a pulse every 10 ns, `tran 100n 2.5m`, a checkpoint every 5,000 rows | (not run) | 25,001 rows to 2.5 ms, 1,187 such pauses, 12.8 s | 25,001 rows, 13.7 s |
| the pulse without the option, `tran 1n 250u` | 256,664 rows, 5 pauses, each a checkpoint | the same rows and pauses | |

On the user's ngspice (the build of 15:26 on 18 December 2026) the three benches give
250,001 rows with one pause for each checkpoint; its deck has none of the lines of the exit
that goes on.

A pause with no new row and the real end of the transient differ in two readings: the plot
has exactly the rows it had at the last checkpoint, and its last time is short of the stop
time. A finished transient under the option ends ON its stop time (the simulator keeps the
last row there). The same two readings also fit a transient that the simulator gave up
between two rows right behind a checkpoint, and that one is not paused. Measured: a `resume`
of the stock ngspice with no run in progress says `Note: run starting` and runs the analysis
cards of the netlist itself; with a `.tran` card in the netlist that is a second transient
plot. What tells the two apart is the status variable: on this simulator only a run that
STARTS writes `$sim_status`, a `resume` of a paused run leaves it alone.

The option's spellings: the variable the loop asks for (`$?interp`) reads 1 behind
`.options interp`, a command `option interp` or `set interp`, and `set interp` in the
simulator's start-up file; each of those ran whole with the loop as it is now. It reads 1
for `.options interp=1` too, which the simulator does not take for the option: that run is
whole with no such pause, as before.

### A transient that ends on the row of a checkpoint

With `uic` the plot has no row at time 0. Under the option a transient `tran 1n 250u uic`
then has 250,000 rows, and the last of them is the row of the fifth checkpoint: the
transient has ended there and is not paused. The loop of pieces wrote the checkpoint and
resumed. A `resume` with no run in progress starts a run of the netlist's own analysis
cards (`Note: run starting` in the log), and the plot of that run was the current one when
the results were written. Measured with ASE-L's own decks as they were, the pulse bench
under the option (section U of the suite prints what each run leaves):

| the netlist holds | the stock ngspice | the user's ngspice | a build of the user's ngspice that states no features |
|---|---|---|---|
| no analysis card | finished, 250,000 rows; the note once | the same | the same |
| a card `.tran 1n 3u` | reads finished; the results file holds a `Transient Analysis` plot of ONE row | reads finished; the results file holds the card's 3,001 rows | failed, the 250,000 rows kept |
| a card `.op` | reads finished; the results file holds an `Operating Point` plot | the same | failed, the 250,000 rows kept |
| a card `.tran 1n 3u`, the bench without the pulse | reads finished; the one-row plot | reads finished; the card's 3,001 rows | failed, the 250,000 rows kept |

In the session window, with the card `.tran 1n 3u`, the bench's measure (the largest
`v(a)`) read `0.000000e+00` on the stock ngspice and `8.43499e-01` on the user's (the
largest value of the card's 3 us), both on `Status: Ready`; the transient the bench asked
for gives `8.622345e-01` and `8.62235e-01`. On the user's ngspice this is older than this
issue (its loop was the loop of before; measured on its build of 20:26 on 18 December
2026). On the stock ngspice, and on a build that states no features, such a transient
ended as a failed run at an early checkpoint before this issue (50,000 or 100,000 rows),
so the loop that goes on brought the fault into reach there.

### The analysis behind such a transient

On the stock ngspice a stop that the LAST row of a transient meets asks for a pause, the
transient ends before the pause is taken, and the pause stays asked for. The next transient
of the run takes it at its first point and has ONE row, at exit 0. Measured by hand decks
(`/home/analog/gbs15/R15/H/p7/measure.md`): removing the stop (`delete all`) does not take
the pause back, an operating point does not, a `resume` does not; only an analysis that
asks for a pause takes it, and then that analysis is the one with one row. With no stop
armed for that row the next analysis runs whole. Under the option with `uic` this was the
rule: such a transient ends on the row of its last checkpoint. With ASE-L's own decks as
they were (section N of the suite; the first transient of each bench is `tran 1n 250u uic`
under the option):

| the bench | the stock ngspice | a build that states no features | the user's ngspice |
|---|---|---|---|
| then `tran 1n 300u` | finished; plots of 250,000 rows and of ONE row | failed (exit 1), the first plot alone | right: 250,000 and 300,001 rows |
| then `tran 1n 20u` (not in pieces) | finished; 250,000 and ONE | failed | right: 250,000 and 20,001 |
| the first of these on the bench without the pulse | finished; 250,000 and ONE | failed | right |
| then `tran 1n 20u` and `tran 1n 30u` | finished; 250,000, ONE and 30,001 | failed | right |

Before this issue the stock ngspice failed the pulse bench at its first checkpoint; the
bench without the pulse read finished with the one row there too (issue 2353's open point
2). The loop that goes on let the pulse bench reach it.

## What it is now

For a simulator that does not state its features (the stock ngspice), the loop of pieces
goes on from a pause (`ase::backend::ngspice::ckpt_goes_on` writes the lines) where ALL of
this holds: the variable `interp` is set; the plot has the rows it had at the last
checkpoint; its last time is short of the stop time; and the loop has gone on fewer than
100,000 times in this analysis (`ase::ckpt_idle_max`). Every other answer ends the loop as
before, one that cannot be evaluated included. "Short of the stop time" is the stop time
itself less one part in 1e9, not the allowance of issue 2353's end test: a pause one row
before the end is inside that allowance, and a loop left there gave a plot without its last
row (measured; row R-6 holds it by a run). The benches of the table are finished runs with
every row, the last at the stop time (rows R of the suite, on both simulators).

**A transient that is not paused is not resumed twice.** The loop marks the status variable
before it resumes; a mark that is gone means the `resume` started a run, so the transient
had ended. The loop ends there, makes the transient's own plot the current one again, and
the test of issue 2353 judges the run: failed, every row kept, the simulator's reason
quoted (rows G-1 and G-2 of the suite: with and without a `.tran` card in the netlist, the
checkpoint file holds the transient's 100,001 rows).

**The `resume` behind a checkpoint does not reach a transient that has ended**, on any of
the three programs. The loop's question has a second half, in every deck
(`ase::backend::ngspice::ckpt_not_ended`): a checkpoint is taken, and the transient resumed
behind it, only while the plot's last time is short of the stop time (the stop time less
one part in 1e9, the figure of the exit above). A transient that ended on the row of a
checkpoint goes to the exit, the loop ends, and the results are the transient's own: the
four benches of the table above are finished runs with the bench's 250,000 rows, the last
at the stop time, and no run started by a `resume` (rows U of the suite; in the session
window the measure reads the transient's value, row W-…-2). The mark of the exit's `resume`
would not do here: the user's ngspice writes the status at every `resume`, so there the
mark is gone behind a good one too. The time is asked BEFORE the `resume`, so no run of
the netlist's cards is started at all. A question that cannot be evaluated (a plot with one
row or none, whose last time cannot be read) takes the exit, as the loop's question always
did: the checkpoint and its `resume` stand in the branch that needs a true answer.

**Under the option no stop is armed for a row the transient is going to end on**, in the
deck for a simulator that states no features. It holds for every stop of the loop of
pieces, each by the figures the deck has at its place:

* the stops BEHIND a checkpoint (`ase::backend::ngspice::ckpt_arm_next`): the deck asks how
  many rows are still to come, the time left to the stop time in print steps, and arms the
  stop of the next piece only where they are more than a piece (with half a row of
  allowance). Where a piece or less is left the transient runs to its end with no stop;
* the stop of the FIRST piece, in front of the analysis line
  (`ase::backend::ngspice::ckpt_arm_first`): there the transient has no row yet, so the rows
  of the whole run are taken from the row's own fields, the time from its start time to its
  stop time in print steps. The stop is armed only where they are more than a piece. A
  transient of one piece or less runs to its end with no stop and no checkpoint.

Without the option every stop is armed as before. The benches of the table above are
finished runs with every transient whole, on the stock ngspice and on a build that states
no features (rows N of the suite; the user's ngspice was right and stays so), and the first
transient is what it was: 250,000 rows to 250 us.

The first stop was met by the last row where the estimate of points is taken from a
maximum step a fifth of the print step: the piece is then the whole transient. Measured
with ASE-L's own decks as they were (rows P of the suite): `tran 1n 250u 0 0.2n uic` and
`tran 10n 2.5m 0 2n uic`, each with a `tran 1n 20u` or a `tran 1n 300u` behind it, with and
without the pulse, read finished on the stock ngspice with a second plot of ONE row and
failed (exit 1) on a build that states no features; they are whole on both now, at exit 0.
One edge is not what it was: the same first transient WITHOUT `uic` (250,001 rows) had one
checkpoint, one row before its end, and has none now.

A card `.op` of the netlist, which a simulator in batch mode runs itself behind the deck's
last line, is whole at exit 0 behind such a transient on all three programs: behind one
whose estimate is its rows (row U-nofeat-3, which held an exit of 1 for the older build
before the stops behind a checkpoint had the rule) and behind one whose estimate is five
times its rows (row P-nofeat-5, exit 1 before the first stop had it).

**With the file of operating points at times of the run (issue 2354).** A transient that
names such times writes the file of its kept points at each checkpoint, behind the
checkpoint's own file, and once more behind the loop. Those lines and this issue's stand in
one loop for the user's ngspice: the question with its second half, the checkpoint, the
kept points, the exit of one line. A transient that ended on the row of a checkpoint takes
no checkpoint there, so the times it reached behind the checkpoint before are written by
the block behind the loop alone. Measured on the user's ngspice with `tran 1n 250u uic`,
the option and the times 10u, 130u and 249u: four checkpoints, 250,000 rows, and all three
times in the file (row I-link-1 of the suite; row I-link-2 is the same bench without `uic`,
with five checkpoints). No deck holds both the exit that goes on and the kept points'
lines: ASE-L writes a deck for a transient with times named only for an executable that
states that part, and such an executable states its features.

**A loop that gives up at its bound** leaves the transient short of its stop time, and the
test of issue 2353 fails the run with every row kept. The deck's line then carries a third
word (`ASE-TRAN-SHORT 9.9999E-05 0.00025 interp`) and the Command window says, in dark red:
`ase: salvage -- this run failed: its transient ended at 99.999 us of the 250 us it was
asked to run to, and the simulator gave no reason. Every point computed is kept: the
'Transient Analysis' plot at 100000 points, in ckb_ase.raw.ckpt. The option 'interp' is set:
with it this ngspice pauses again and again at a checkpoint without a new point, and ASE-L
gave up going on. Take the option out and run again.` (printed by the suite's rows G-3 and
G-4 for the pulse bench, with the bound lowered to one pause; with the bound as it ships no
bench of this issue reaches it). This is the one case of the option the loop does not run
whole, and the only place
where the sentence that names the option is still said. The deck's writer no longer reads
the bench for the option.

## What changes in a deck

* **For an executable that states its features** (the user's ngspice): one line. The
  loop's question gains its second half (`& time[length(time) - 1] <` and the stop time
  less one part in 1e9); every other byte is the deck of before (rows D9, D9b and D9c;
  decks of both codes compared, the receipt says how).
* **For a bench with no transient run in pieces**: nothing, byte for byte (row D4).
* **For the stock ngspice, a transient run in pieces, WITHOUT the option**: the text gains
  the lines of the loop that goes on (two counters made beside the loop's three and set
  again for the analysis, the plot's name noted behind the analysis line, the rows noted at
  each checkpoint, the exit of the loop, and the two-way line of the end test). What the run
  does is what it did: every new line stands under the question whether the variable
  `interp` is set, or only writes a value that nothing reads without it. Measured: the twin
  without the option has the same pauses and the same 256,664 rows with both loops. The
  loop's question has its second half here too, and the line that arms the stop of the next
  piece stands in both branches of a question for the variable `interp` (row D13): without
  the option it is armed as before.

## Suites that hold the deck of a transient in pieces by text

`test_ase_core` and `test_ase_preflight` count the deck's writes and read the lines of the
loop's exit. They took the shape of the deck from whatever `ngspice` the machine's path
gives: with the stock one first on the path five of their rows were red since issue 2353
(its end test writes once more) and three more with this issue's exit. Their blocks about
the loop now give the answer of an executable that states its features themselves, so they
hold that deck on every machine; the deck for one that states none is held by this issue's
suite and issue 2353's, on a simulator they name. Measured with
`PATH=/usr/local/bin:/usr/bin:/bin`. Behind each block the executable's own answer is put
back. One row of each (CK13, PF231h) read the loop's question
to the end of its line; they read it with its second half now.

## Limits

* **More than 100,000 simulator steps with no row between them**, summed over the
  checkpoints of one analysis: the loop gives up, the run reads failed with every row kept,
  and the sentence above names the cure. A bench with about 200 simulator steps for each row
  went on 1,187 times in a whole run.
* **An older build of the user's ngspice that states no features** gets the deck of the
  stock one. Measured on such a build (`/home/analog/gbs15/R9/simbin/ngspice`): the four
  benches of the suite's section R are whole there, each with at least one pause that
  brought no new row, and that build does not write the status variable at a `resume` of a
  paused run, as the stock ngspice does not. The user's ngspice writes it there since its
  commit `529780870` of 18 December 2026, which is younger than the commit that made the
  executable state its features (`7f481b79d`, 13 December): a build that states no features
  is older than both, so the mark holds on it. The suite runs sections R and U on such a
  build where `T2356_NOFEAT` names one.
* **A transient the simulator gave up between two rows right behind a checkpoint, in a
  bench whose netlist holds an analysis card of its own**: the one `resume` that reaches it
  runs that card once before the loop sees it and ends. The run reads failed with the
  transient's own rows (row G-2); the time of that one analysis is spent.
* **A loop that gives up in a bench that can end its transient itself** (a `stop` of its
  own or the option `autostop` in sight: issue 2353 writes no end test for such a bench)
  leaves a finished run with the rows it had, as a short transient of such a bench always
  read.
* **Each pause with no new row writes its lines into the Simulation Log**: the stop that
  was met (`2 : condition met: stop  after 50000`), `doAnalyses: pause requested`,
  `simulation interrupted`, and at the `resume` the simulator's line
  `Doing analysis at TEMP = … and TNOM = …`, with empty lines among them.
* **A stop that a transient's last row meets, WITHOUT the option.** The cure above counts
  the rows still to come, and it can only under the option, where the rows are the print
  steps. Without it the rows are the simulator's own steps and nothing says which is the
  last, so the next stop is armed as before. A transient whose last row has by chance the
  count of a checkpoint still leaves a pause asked for, and the next transient of the run
  then has one row in a run that reads finished (issue 2353's open point 2, as it stands
  there). Not met by any bench of this issue.
* **Under the option a transient whose estimate of points is five times its rows or more
  takes no checkpoint** (a maximum step a fifth of the print step or finer: the estimate
  counts by the maximum step, the option keeps rows by the print step, and the piece is
  then as long as the whole transient or longer). A Stop of such a run keeps nothing of it.
  Seen with this issue; older than it; not built.
* **Under `.options interp=1`** (the variable is set, the simulator does not take it for the
  option) the rows are the simulator's own steps while the deck counts the time left in
  print steps: the last stretch of the run, one piece of print steps long, has no checkpoint.
  A Stop there keeps the checkpoint before it.
* **Where a later transient of a run fails behind an earlier one that was run in pieces**, the
  sentence about what was kept can name the earlier transient's checkpoint file as the later
  one's plot (`ase::ckpt_report` reads the one checkpoint file of the run folder). Seen on a
  build that states no features, before the cure above made that run whole. Older than this
  issue; not built.
* **The stop-time test of the loop's question** would end a loop one checkpoint early for a
  row that is not the last, lies within one part in 1e9 of the stop time and has the count
  of a checkpoint. Not seen; not built.
* A bench that ends its transient itself (a `stop` of its own, the option `autostop`) under
  the option `interp` is run as before behind its own end; the loop goes on only from a
  pause with the rows of a checkpoint (row G-5).
* The variable is asked for as it is when the loop runs: `.options interp=1`, which the
  simulator does not take for the option, sets it too. Such a run has no pause without a
  new row, so nothing follows from it.

## Open

1. The words of the sentence about a loop that gave up (above): issue 2353's sentence said
   "The bench sets the option 'interp' ..."; the variable can also come from the simulator's
   start-up file, so the sentence now says "The option 'interp' is set".
2. The bound of 100,000 pauses is a figure chosen with this issue, from one bench with many
   simulator steps for each row; no designer's bench has met it.
