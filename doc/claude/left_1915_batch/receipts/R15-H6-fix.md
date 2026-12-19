# R15-H6: on the stock ngspice a long transient under the option `interp` is run whole (issue 2356)

Twelfth round, fourth batch, item H, the loop itself. By the builder, in the linked worktree
`/home/analog/g15s` (cut at `1a8d33112`, which holds issue 2353 as commit `6f5b82006`); nothing
committed. Started 15:52:42 on 18 December 2026 by `date`. The brief: `/home/analog/gbs15/R15/prompts/H6.md`.
Everything measured is in `/home/analog/gbs15/R15/H/p6/` (`p6/`): the hand decks and their outputs in
`p6/m/`, the suite runs in `p6/runs/`, the files as they stood before in `p6/snap/`, the diff in
`p6/ase.diff`. **The stock ngspice is `/usr/bin/ngspice` (45.2); the user's is the build behind
`~/.local/bin/ngspice` installed at 15:26 (sha256 begins `1053daed011bb0e7`), at my start and at my end.**

**Procs added** (`src/ase.tcl`): `ase::ckpt_idle_max {}`, `ase::backend::ngspice::ckpt_goes_on {row plan}`.
**Procs changed**: `ase::backend::ngspice::render_deck` (two counters beside the loop's three, the plot's
name, the rows at a checkpoint, the exit of the loop: each only for an executable that states no
features), `ase::backend::ngspice::ckpt_end_test` (the third word of its line comes from the loop's count,
by a two-way line), `ase::ckpt_report` (the words of the third shape and its comment).
**Procs taken out**: `ase::backend::ngspice::ckpt_interp_set`, `ase::backend::ngspice::ckpt_interp_line`.
**Other files**: `tests/headless/test_ase_checkpoint_loop_under_interp_2356.tcl` (new, registered in both
lists of `tests/run_regression.tcl`), `tests/headless/test_ase_checkpointed_tran_that_fails_2353.tcl` (rows
turned, below), `tests/headless/test_ase_core.tcl` and `tests/headless/test_ase_preflight.tcl` (one
stand-in answer each, F1), `doc/claude/issues/2356-*.md` (new), `doc/claude/issues/2353-*.md` (three
paragraphs), this receipt. The tip bank is not changed.

## What is built

### 1. Measured first (hand decks on stock, then on the user's build)

Hand decks in ASE-L's shape, made by `p6/mk_m.py` from the deck of issue 2353's second pass, run by
`p6/chain.sh` through `p6/hand.sh` (one simulator at a time, no display, input from the null device, a
`timeout`, a memory ceiling, two threads). Each deck echoes at every pass of the loop the rows of the plot,
its last time and the count the stop is armed for (`ASE-PASS`), so the table is the loop's own counters.

**The loop as it was, on stock** (`m/a1`, `a2`, `a3`):

| bench, under `.options interp` | pass | rows | last time | armed for | the loop's test `rows >= armed` |
|---|---|---|---|---|---|
| pulse of 10 ps edges every 1 us, `tran 1n 250u` | 1 | 50000 | 49.999 us | 50000 | yes: a checkpoint, the next stop armed, `resume` |
| | 2 | 50000 | 49.999 us | 100000 | no: taken for the end. 50,000 rows |
| the pulse, `tran 10n 2.5m` | 1 | 50000 | 499.99 us | 50000 | yes |
| | 2 | 100000 | 999.99 us | 100000 | yes |
| | 3 | 100000 | 999.99 us | 150000 | no: taken for the end. 100,000 rows |
| no pulse, `tran 1n 250u`, maximum step 0.5n | 1 | 50000 | 49.999 us | 50000 | yes |
| | 2 | 50000 | 49.999 us | 100000 | no: taken for the end. 50,000 rows |

(The closing reader's third bench ended at its second checkpoint; mine, with the same row and option,
ends at its first. The cause is the same.)

**What tells a stop that fired again from the transient's real end.** At a stop that fired again the plot
has exactly the rows it had at the last checkpoint and its last time is short of the stop time. At the
real end the last time IS the stop time (under the option the simulator keeps the last row there:
250,001 rows, last time 250 us, in every run below). The simulator's log shows the same stop number met
twice (`2 : condition met: stop  after 50000`, twice). The source of the stock release agrees
(`ft_bpcheck`: a `stop after` fires when the count equals its number; the interpolating writer takes
one off the count for a step it does not keep and asks the stops again); the user's build asks the stops
only where a row was kept.

**A third thing has the same two readings: a transient the simulator gave up between two rows right
behind a checkpoint.** It is not paused, and on stock a `resume` with no run in progress says `Note: run
starting` and runs the analysis cards of the netlist (`m/x1`: none, three lines of output, nothing else;
`m/x2`: a card `.tran 1n 3u`, a second plot `tran2` of 3,008 rows becomes the current plot). Nothing a
deck can read tells a paused transient from one that ended, before the `resume`. Behind it one thing does:
on stock only a run that STARTS writes `$sim_status` (the release's source: three writes, all in the
function that starts an analysis; `resume` of a paused run has none), so a value put there before the
`resume` is still there behind a paused one and gone behind a started one (`m/d1`, `d2`, `d3`: the
transient of issue 2353 under the option with a checkpoint on its last row before the fault; 19 pauses
with no new row, then `simulation aborted`, then the one `resume` that starts a run, seen at once).

**The loop that goes on, on stock** (`m/c1`..`c3`, `q1`..`q4`; `o1`..`o3`, `p0` are the same benches in
one piece with no checkpoint):

| bench under the option | rows, last time | pauses with no new row | one piece |
|---|---|---|---|
| the pulse, `tran 1n 250u` | 250,001, 250 us | 2 (at 50,000 and at 100,000 rows) | 250,001 rows, the same mean of `time` |
| the pulse, `tran 10n 2.5m` | 250,001, 2.5 ms | 1 | 250,001 |
| no pulse, maximum step 0.5n | 250,001, 250 us | 5 (one at each checkpoint, the last at 250,000 rows, one row before the end) | 250,001 |
| a pulse every 10 ns, `tran 100n 2.5m`, a checkpoint every 5,000 rows (about 200 simulator steps a row) | 25,001, 2.5 ms, 12.8 s | 1,187 | 25,001, 13.7 s |
| the twin without the option (`t0` the loop as it was, `t1` as it is) | 256,664 both, the same six passes | 0 | |
| the option as `option interp` or `set interp` (pre-commands), `set interp` in the start-up file | 250,001 each | 2 each | |
| `.options interp=1` (the variable is set, the simulator does not take it for the option) | 256,664 | 0 | |

`mean(v(a))` of a run in pieces differs from the run in one piece in the third figure (1.8046e-3 against
1.8010e-3 for the first bench): a resumed transient takes other steps, with or without the option; the
rows and their times are the same.

**With the allowance of issue 2353's end test in place of the stop time** (my first cut: go on while the
last time is short of the stop time less one and a half steps) the bench with many steps a row came out
with 25,000 rows: it was left paused one row before its end, and read complete. So the loop goes on up to
the stop time itself (less one part in 1e9).

**On the user's build** (`m/a1`..`a3`, `t0` on `link`): six passes each, one for each checkpoint and the
end, 250,001 rows (the twin 256,664): no pause without a new row. Its deck is not changed (below).

### 2. The suite, red first

`tests/headless/test_ase_checkpoint_loop_under_interp_2356.tcl`, 29 checks on every arm with both
simulators here: B1 (the bound); D1 to D9 with D3b (the deck's lines, by text); for each simulator R-1, R-2,
R-3 and R-6 (four benches under the option, run by ASE-L: a finished run, 250,001 rows or 100,001, the last
time the stop time, no checkpoint file left, nothing said), R-4 (the pauses with no new row of each of the
four: one or more on stock, none on the user's build) and R-5 (the twin without the option); on a
simulator that states no features G-1, G-2 (a transient given up right behind a checkpoint, without and
with a `.tran` card in the netlist), G-5 (a bench's own `stop` is not resumed), G-6 (a transient given up
with rows gained is not resumed), G-3, G-4 (a loop that gives up, and its sentence). R-6 is the bench with
a pulse edge between the last two rows: its last checkpoint is one row before the end. Skip lines:
`G-link-1` to `G-link-6` (the user's build states its features), on every arm; none other. The last time
is read from the results file itself (the last row's first number).

**Red on the code before** (`XSCHEM_SHAREDIR=p6/sh/snap`, the head's `src/ase.tcl` beside links to the
copy's other files): `--nogui` **16 FAILED (12 passed)**, display **16 FAILED (12 passed)**
(`p6/red_nogui.txt`, `p6/red_disp.txt`): B1, D1, D2, D3, D5, D6, D7, the row "section D ran to the end" (D8
stands in for a proc that is not there), **R-stock-1, R-stock-2, R-stock-3, R-stock-6** (the four benches:
failed, short), G-stock-1, G-stock-2, G-stock-6 (the line carried the writer's third word; in the first two
no started run was seen), and "section G ran to the end" (G-3 and G-4 need the bound and did not run).
Green there and now: D3b, D4, D9, R-stock-4 (the four runs do pause with no new row: the benches show the
fault), R-stock-5 (the twin), G-stock-5 (the bench's own `stop`), R-link-1 to R-link-6 (the user's build:
unchanged).

### 3. The cure

For an executable that states no features (`ckpt_guard_judges`, asked once for a deck with a row that is
run in pieces), the loop's exit is no longer the one line `let ckdone = 1` but (`ckpt_goes_on`):

```
    if $?interp
      if (length(time) = ckat) & (time[length(time) - 1] < <stop, less one part in 1e9>) & (ckidle < 100000)
        let ckidle = ckidle + 1
        set sim_status = 7
        resume
        if $sim_status = 7
          set sim_status = 0
        else
          setplot $ckplot
          set sim_status = 0
          let ckdone = 1
        end
      else
        let ckdone = 1
      end
    else
      let ckdone = 1
    end
```

with `let ckat = length(time)` as the first line of a checkpoint's own lines, `set ckplot = $curplot`
behind the analysis line, and `let ckat = 0`, `let ckidle = 0` beside the loop's three counters (before
the first analysis, for the reason the three are made there, and again for the analysis). Every exit is a
false branch: a condition the simulator cannot evaluate ends the loop.

* **It cannot spin.** One pass of the exit that goes on counts one in `ckidle`; at 100,000
  (`ase::ckpt_idle_max`) the loop ends, the transient is short, and the end test of issue 2353 fails the
  run with every row kept. Its line then carries the third word (a two-way line under `if ckidle >=
  100000`; the line of two words is the false branch), and `ase::ckpt_report` says the third shape.
* **A transient that is not paused gets one `resume` at most**: the mark in `$sim_status` is gone behind
  a `resume` that started a run; the loop ends, the transient's plot is the current one again, the status
  is what the transient's own start left (0), and the end test judges. Rows G-1, G-2: `Note: run
  starting` once in the log, the checkpoint file holds the transient's own 100,001 rows (with a `.tran 1n
  3u` card in the netlist too), the reason `Timestep too small` quoted, no third word.

### 4. The third shape of issue 2353's sentence

Out: the writer's reading of the bench for the option (`ckpt_interp_set`, `ckpt_interp_line`) and its rows
(D24, D25, D26 of issue 2353's suite). **It stays for exactly one case, the loop that gave up at its
bound**, where "take the option out" is the cure; the word is now the loop's own (its count), not the
writer's. Its words changed (a choice of mine, below): `... and the simulator gave no reason. Every point
computed is kept: the 'Transient Analysis' plot at 100000 points, in ckb_ase.raw.ckpt. The option 'interp'
is set: with it this ngspice pauses again and again at a checkpoint without a new point, and ASE-L gave up
going on. Take the option out and run again.` (rows G-3, G-4 with the bound lowered to one pause; row S9 of
issue 2353's suite by text). Measured by hand with the bound at 100 on the bench with many steps a row
(`m/b1`): the loop gave up at its first checkpoint, `ASE-TRAN-SHORT 0.0004999 0.0025 interp`, exit 1.

### 5. What changes in a deck (decks of both codes, `p6/decks.tcl`, compared byte for byte)

`p6/decks.tcl` writes, once with each `src/ase.tcl`, the deck of six benches for each simulator
(`p6/decks/before`, `p6/decks/after`; a start through the gated launcher without a display):

| the bench's analyses | deck for the user's build | deck for the stock ngspice |
|---|---|---|
| `tran 1n 250u` | the same, byte for byte | 2 lines replaced, 29 added |
| the same under the option | the same | 2 replaced, 29 added |
| two long transients and an operating point | the same | 4 replaced, 56 added |
| `tran 1n 250u` with the option `autostop` and a measure card (a bench that ends itself: no end test) | the same | 1 replaced, 24 added |
| `tran 1n 20u` and an operating point (nothing run in pieces) | the same | the same |
| `tran 1n 20u` under the option | the same | the same |

**What a stock deck WITHOUT the option gains, in text**: `let ckat = 0` and `let ckidle = 0` twice (before
the first analysis and for the analysis), `set ckplot = $curplot` behind the analysis line, `let ckat =
length(time)` in front of a checkpoint's lines, the 18 lines of the exit in place of `let ckdone = 1`, and
the two-way line of the end test (5 lines in place of 1). **In what the run does: nothing.** The exit's
first line asks whether the variable `interp` is set and takes the branch `let ckdone = 1` where it is
not; the three notes write values nothing else reads; the two-way line takes its false branch, the line
of two words. Measured: the twin without the option, by hand (`m/t0`, `m/t1`: the same six passes and
256,664 rows) and by ASE-L (R-stock-5: as many pauses as checkpoints). "Nothing in the text" could not be
so without a reading of the bench by the deck's writer, which is what item 4 of the brief takes out and
what misses an option set in the simulator's start-up file.

### 6. Issue 2353's suite, turned in the same change

`tests/headless/test_ase_checkpointed_tran_that_fails_2353.tcl`: D1 (the end test's lines: 17 with the
two-way line, were 13), D24 to D26 taken out with their helper and file (the reading they held is gone;
the skip lines say `D1..D17 D20..D23`), R-8 (the pulse under the option: a finished run with the whole
transient on every simulator; on stock it was a failed run), R-9 taken out (the third shape by a run is
G-3 and G-4 of the new suite), S9 (the new words). 79 checks without a display (were 83), 91 on a display
and with the session log (were 95).

## Rows, arms, suites

Every start behind the guard, niced, one process tree at a time, a private display or none
(`p6/runq.sh`; verdict lines in `p6/runs/*.verdict`).

* **The new suite**: red on the code before, `--nogui` **16 FAILED (12 passed)**, display **16 FAILED (12
  passed)**: B1 D1 D2 D3 D5 D6 D7, "section D ran to the end", R-stock-1 R-stock-2 R-stock-3 R-stock-6,
  G-stock-1 G-stock-2 G-stock-6, "section G ran to the end". On the copy: **29 / 29 / 29**, all PASS (`--nogui`, display, `--logdir`), run again as the
  last step.
* **Issue 2353's suite**: 79 / 91 / 91, all PASS; skip lines `R-link-7` (three arms) and `W-stock W-link`
  (`--nogui`).
* **The nine suites that name a proc of the deck's writer**, three arms each, all PASS: `test_ase_core`
  698 / 698 / 698, `test_ase_dialogs` 38 / 408 / 408, `test_ase_probe_deck_1724` 230 / 230 / 230,
  `test_ase_simcaps_0948` 211 / 211 / 211, `test_ase_sp_1452` 73 / 73 / 73, `test_ase_trnoise_1466` 91 /
  91 / 91, `test_noise_run_plots_2147` 64 / 88 / 88, `test_ase_saved_results_1705` 85 / 98 / 98,
  `test_ase_preflight` 381 / 381 / 381. `test_ase_core` and `test_ase_preflight` once more on three arms
  after their blocks were turned (F1): the same counts.
* **Issue 2353's family** (the 43 of `/home/analog/gbs15/R15/H/r1/ran_nogui.txt`, less the nine and issue
  2353's own): 33 suites `--nogui`, 32 on a display (`test_ase_optier_0963` without a display only: 111):
  65 starts, all PASS (`p6/runs/fam.verdict`).
* **Every suite that holds a checkpointed deck by text** (`/usr/bin/grep -rln` over `tests/` for the
  loop's lines and the end test's): `test_ase_accuracy_preset_2333` (82), `test_ase_core`,
  `test_ase_preflight`, `test_ase_trnoise_1466`, issue 2353's suite: green above; and each of them, with
  `test_ase_optier_0963` and the new suite, with the stock ngspice first on the path (F1).
* **The Stop's sentences, byte for byte**: `ase::ckpt_report` differs from the code before in the one arm
  of the third shape (`p6/report_before.txt`, `p6/report_after.txt`); rows S-stock-2, S-link-2 and S5 of
  issue 2353's suite hold a stopped run's words to the letter and are green on three arms.
* **The last step** (after the papers): the two suites on three arms, `test_startup_quiz` 836 / 921 / 921,
  and without a display `test_ase_core`, `test_ase_preflight`, `test_issue_stamp` 102,
  `test_home_isolation` 123, `test_ase_saved_results_1705` 85, `test_registered_banner_1626` 10,
  `test_no_untitled_litter` 30, `test_ase_trnoise_1466` 91, `test_ase_accuracy_preset_2333` 82: all PASS.
  `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`; `6afceed04` is an ancestor of
  `fluid-editing`. `check_lists.tcl`: both lists end at `test_no_untitled_litter`, no entry twice, the tip
  bank complete, no stray entry.
* No whole regression.

## Mutants

`p6/muts.py`, each a share folder with one changed `src/ase.tcl`; the new suite `--nogui`, of 29:

| mutant | red rows |
|---|---|
| the loop does not go on (the exit of before) | D1 D2 D3 D5 D8 R-stock-1 R-stock-2 R-stock-3 R-stock-6 G-stock-1 G-stock-2 G-stock-3 G-stock-4 |
| it goes on only up to the end test's allowance | D1 D5 **R-stock-6** (a plot without its last row) |
| the rows of the last checkpoint are not asked | D1 **G-stock-5** (the bench's own `stop` is resumed) **G-stock-6** |
| the mark in the status variable is not read | D1 G-stock-1 G-stock-2 |
| the transient's plot is not made the current one again | D1 G-stock-2 |
| the third word is never said | D6 G-stock-3 G-stock-4 |
| the variable `interp` is not asked for | D1 (by text only) |
| the counters are not set again for the analysis | D3 D5 (by text only) |
| the loop that goes on is written for the user's build too | D9 (by text only) |
| no bound | D1 D8 G-stock-3 G-stock-4 |

The first cut of the suite had no run row for the second and the third; R-6, G-5 and G-6 were added for
them. By hand (`m/d4`): a loop that does not read the mark, on a transient that is not paused, starts
100,000 runs in 80 s and writes half a million lines before the bound ends it.

## Choices of mine that the brief does not spell out

1. **Asked**: the loop goes on where a pause gained no row and the transient has not reached its stop
   time. **Chose**: only where the variable `interp` is also set (`$?interp`), so that a run without the
   option does what it did. **Other**: for every such pause. **Undo**: the first and the last two lines of
   `ckpt_goes_on`'s list.
2. **Asked**: "has not reached its stop time". **Chose**: the stop time less one part in 1e9. **Other**:
   the allowance of the end test (one and a half steps); measured to leave a plot without its last row.
3. **Asked**: a bound on pauses without a row gained. **Chose**: 100,000 in one analysis, summed over its
   checkpoints (`ase::ckpt_idle_max`). **Others**: a bound for each checkpoint; a smaller figure (a bench
   with about 200 simulator steps a row used 1,187). **Undo**: the proc's figure.
4. **Asked**: what is said when the bound is met. **Chose**: the third shape with new words ("The option
   'interp' is set: with it this ngspice pauses again and again at a checkpoint without a new point, and
   ASE-L gave up going on. Take the option out and run again."). **Other**: the words of ruling 14 to the
   letter ("The bench sets the option 'interp', with which this ngspice can end a transient that is run in
   pieces at a checkpoint: take the option out and run again."); the variable can come from the
   simulator's start-up file, so "The bench sets" is not always true. **Undo**: one string in
   `ase::ckpt_report`, the same in row G-4 and in S9 of issue 2353's suite.
5. **Not asked, measured, built**: a transient that is not paused is seen behind one `resume` (the mark in
   `$sim_status`), and the status is then put back to 0 so that the end test judges. **Other**: fail the
   run at once (status 1); that would fail a bench whose transient the option `autostop` ended right
   behind a checkpoint.
6. **Not asked**: the executable is asked for its features once for every deck with a row that is run in
   pieces (the loop's writer needs the answer before the first analysis); before, a bench that ends its
   transient itself asked nothing. The answer is kept as before.
7. **No tip of the day**: a designer is told nothing new (the run is whole); the tip of issue 2353 quotes
   a fragment of the end test's line, which is kept (`test_startup_quiz` green).
8. A bench with the option whose transient ended short for a reason of its own with no word of the
   simulator (a `stop` behind an alias) now gets the cure for a bench's own `stop`; with the writer's
   reading it got the option's cure.

## Gaps I know of

* **The look is run by script, not typed by a hand** (three starts off screen: the stock ngspice at
  1366x768 and 1920x1080, the user's build at 1366x768).
* **No rows of the session window** in the new suite: the display arm runs the same rows as the others.
  What the window shows after such a run is the look's step.
* **The bound as it ships is met by no run**: G-3 and G-4 lower it to one pause, a hand deck to 100.
* **An older build of the user's ngspice that states no features** was not run (the brief names two
  executables); the issue's Limits say what its deck does there.
* **Two long transients in one run under the option** are held by text only (D5).
* **Not driven**: Simulation > `Stop` during a chain of pauses; a campaign; `Re-run Point`; a second
  session window; the option set in the simulator's start-up file by a run of ASE-L (by hand: `m/s3`).
* **With the stock ngspice first on the path only seven suites were run** (F1), not the tree's others.
* Three mutants are caught by text rows only (the table).
* The suite's first cut (25 checks, red as 14 of 24) was the one in the copy while the nine suites and the
  family ran; R-6, G-5 and G-6 came after, and the suite as it stands was then run red (16 of 28) and on
  three arms, with every mutant.

## Findings

### F1 MEDIUM, older (made by issue 2353, deepened by this item's first cut), cured here: two suites took the deck's shape from the machine's path

`test_ase_core` and `test_ase_preflight` hold the deck of a transient in pieces by text and render it for
whatever `ngspice` the path gives. With the stock one first (`PATH=/usr/local/bin:/usr/bin:/bin`, the
machine of a user without the user's build): on the code before, `test_ase_core` **4 FAILED** (CK10, CK11,
CK14, CK15) and `test_ase_preflight` **1 FAILED** (PF231f), since issue 2353's end test writes once more;
with this item's exit, 6 (CK13c, CK16 too) and 2 (PF231h). Both blocks now give the answer of an
executable that states its features themselves (a stand-in for `ckpt_guard_judges`, with its reason):
698 and 381, all PASS, with either simulator first, on three arms. `test_ase_trnoise_1466`,
`test_ase_accuracy_preset_2333` and `test_ase_optier_0963` were green both ways. Not looked at: every other
suite of the tree with the stock ngspice first on the path.

### F2 LOW, older, beside: a `resume` of the stock ngspice with no run in progress starts a run

`Note: run starting`, then the analysis cards of the netlist (a bench's own `.tran` card is in ASE-L's deck
unchanged and is otherwise never run there). CORRECTED after the second reading: the loop of before DID
meet it, in one case this receipt's first cut did not see. Its one `resume` stands behind a checkpoint,
and a transient can END on the row of a checkpoint with no pause: with `uic` under the option `interp`
the plot has no row at time 0, so `tran 1n 250u uic` has 250,000 rows and the last is the row of the
fifth checkpoint. The `resume` there started the netlist's own cards on all three programs, and their
plot was written as the result of a run that read finished. It is cured in the section "The pass after
the second reading" below. The exit of this item can meet it once and sees it (section 3). Named because any later
line that resumes without knowing the transient is paused meets it too. To see: `p6/m/x2/stock.out`.

## What the driver must decide

1. The words of the sentence of a loop that gave up (choice 4): mine, or ruling 14's to the letter.
2. The bound of 100,000 pauses in one analysis (choice 3).
3. F1: the stand-in answer in `test_ase_core` and `test_ase_preflight` (two suites I did not make), and
   whether the tree's other suites are to be run once with the stock ngspice first on the path.
4. Step 8 of issue 2353's look card on the page is untrue since this item: the new step is under `## Cards`.
5. That a stock deck without the option changes in text (section 5) and not in what it does.

## Join

* `src/ase.tcl`: all changes are in the four procs named at the top and one new proc of each namespace;
  `render_deck`'s hunks are in the block of the checkpoint counters and in the loop (`ase.diff`).
* Issue 2353's receipt `R15-H-fix.md`, `## Cards`, step 8 is no longer true (the pulse bench on stock now
  finishes). Old and new step are under `## Cards` below.
* The page's cards 910 and 919 (the brief's): what they describe is cured by this item; the sentence that
  names the option is said only by a loop that gave up at its bound.

## Cards

### To see it (run by script on a private display under openbox at 1366x768 and at 1920x1080: the start line itself with the tree's gated launcher in place of the binary, the menu entry invoked; what was read is in `p6/look/rehearse.u*.txt`, pictures in `p6/look/pics/u*.png`)

The bench is a netlist on disk (the twin of issue 2353's bench with a pulse source of 10 ps edges every
microsecond, `tran 1n 250u`, the option `interp` as a row of the bench's options); the start script makes
a scratch library, a session window on it and the run folder under `p6/look/`, with `HOME` set to
`p6/look/home` (nothing of `~/.xschem` is read or written).

1. In a terminal: `sh /home/analog/gbs15/R15/H/p6/look/start.sh stock pulse`. Three windows come up: the
   schematic window `xschem [3] - untitled.sch`, the Command window and the session window `Analog Sim
   Environment ckb *`; its line at the bottom reads `Status: Ready`, `Simulator: stock`.
2. In the session window: Simulation > `Run`. Within a few seconds the line reads `Status: Ready` on
   green, the window `Simulation Log — ckb` is up and its last four lines are `ASE-RUN-COMPLETE`, `Note:
   Simulation executed from .control section`, `Measurements:` and `  amax = 8.622345e-01`, and the window
   `Waveforms ckb (ngspice_state1)` comes up. **Before this item**: `Status: Error` on red and, in the
   Command window, the dark red line that named the option. **Before issue 2353**: `Status: Ready` with
   50,000 rows of 250,001 and no word.
3. Leave: in the schematic window File > `Quit Xschem`; the box `Save State?` comes up: `No`.
4. The user's build: `sh /home/analog/gbs15/R15/H/p6/look/start.sh pulse`, then steps 2 and 3. The same
   there: `Status: Ready` on green, the whole transient (250,001 rows), the window `Waveforms ckb
   (ngspice_state1)` and the measure. Not the same: the line at the bottom reads `Simulator: fork`, the
   measure is written with that simulator's figures, and the Simulation Log ends with that simulator's own
   lines. Its last four lines are `Run: end run, elapsed … s, cpu … s, peak … MB`, `Run: rawfile 20000466
   bytes, free … GB, name …/ckb_ase.raw`, `Measurements:` and `  amax = 8.62235e-01`. On this build the
   run was whole before this item too.

### Issue 2353's card, step 8 (receipt `R15-H-fix.md`): old and new

* **Old** (untrue since this item): "8. A good transient that the stock ngspice ends at a checkpoint under
  the option `interp` ... `start.sh stock pulse` and steps 2 to 4. `Status: Error` on red; the Simulation
  Log's last five lines are ... `ASE-TRAN-SHORT 4.9999E-05 0.00025 interp`, `RUN-FAILED`, `ngspice-45.2
  done`. In the Command window ... `The bench sets the option 'interp', with which this ngspice can end a
  transient that is run in pieces at a checkpoint: take the option out and run again.` ..."
* **New**: "8. A good transient under the option `interp` whose stop of a checkpoint the stock ngspice
  meets twice (the twin with a pulse source of 10 ps edges every 1 us, `tran 1n 250u`, the option as a row
  of the bench's options): `sh /home/analog/gbs15/R15/H/p6/look/start.sh stock pulse` and step 2: `Status:
  Ready` on green, the Simulation Log ends with `Measurements:` and `  amax = 8.622345e-01`, the window
  `Waveforms ckb (ngspice_state1)` comes up. Leave as in 4. (Issue 2356: the loop of pieces goes on.)"

### Decisions

* **910, 919** (the brief's cards): cured; nothing is left to choose there.
* **The sentence of a loop that gave up** (new card): `The option 'interp' is set: with it this ngspice
  pauses again and again at a checkpoint without a new point, and ASE-L gave up going on. Take the option
  out and run again.` Other: ruling 14's words. Seen only past 100,000 pauses with no new row in one
  analysis.
* **The bound** (new card): 100,000 such pauses in one analysis. Other: a bound for each checkpoint, or
  another figure.

## About my own runs

171 suite starts through `p6/runq.sh` (the chains: the nine suites 27, the family 65, the two suites of
the item, the tip's and the fences 30, red on the code before 4, the mutants 22, the stock ngspice first on the path
16, the two turned suites 6, the suite's very first run 1); two starts of a probe through the gated launcher without a
display (`p6/decks.tcl`); three starts of the look off screen (`p6/look_reh.sh`); 45 simulator runs by hand
(41 on stock, 4 on the user's build), each without a display, input from the null device, a `timeout`, a
memory ceiling and two threads. Every start behind the guard, niced, one process tree at a time; the
chains ran detached and were waited for by counted loops. **No guard wait**: no HOLD stood.

* `TMPDIR=/home/analog/t15/h` on every start; it held three `Xschem.log*` of the look, removed by name; it
  is empty.
* **The shared session logs**: newest `/tmp/Xschem.log*` at my start `18 15:26:45`, at my end `18
  16:08:41` (`/tmp/Xschem.log.2`). At 16:08 only simulator runs by hand of mine ran; my first start of
  xschem was at 16:15:57, and each start carried the temp folder. Not written by a start of mine, as far
  as I can tell; I did not read the file.
* Autosave files in the copy: 0 at my start, 0 at my end. No folder `/tmp/xschem_emergencysave_*` was
  listed or touched; no start of mine timed out.
* `git status --short`: 6 changed, 3 new (this receipt, the issue file, the suite). Nothing committed.
* `df -h /mnt/c`: 185G free at my start, 183G at my end. `p6/` holds 36M: the 16 MB output of `m/d4` is
  kept as its first 40 and last 30 lines, the look's results file and its scratch home are removed.
* Read only, out of the ngspice tree's history (`git show ngspice-45.2:<file>` into `p6/stock_*.c`, `git
  grep` at that tag; nothing written there): `runcoms.c`, `runcoms2.c`, `breakp.c`, `outitf.c` of the
  stock release, for what `resume`, `stop after` and `delete` do.
* Nothing started in, and nothing read from, `/home/analog/g15r`. No `kill`, no TaskStop, no sub-agent,
  no refused step. One wait of mine was moved to the background by the harness and ended at its own bound.
* The clock: 15:52:42 to about 17:03, about 70 minutes of the 120.

## The pass after the second reading (18 December 2026, evening)

Folder `/home/analog/gbs15/R15/H/p6r/`: `snap/` (the files as they stood before this pass), `cure.py`,
`chain1.sh` and `chain3.sh` (the runs, one start after the other behind the guard), `runs/*.verdict`,
`red_*.txt`, `bef_nogui.txt`, `grn_*.txt`, `mut_*.txt` (what the suite printed), `decks/` (one bench's decks
of both codes), `sh/` (the code before this pass and four mutants as share folders). The diff of this
pass alone is `/home/analog/gbs15/R15/pass_H6r.diff`.

### 1. The second reading's table, reproduced with ASE-L's own decks

Section U of the suite: the pulse bench, `tran 1n 250u uic` (the row's `uic` field), the option, the
netlist with no card, with `.tran 1n 3u`, with `.op`, and the bench without the pulse with `.tran 1n 3u`.
On the code as it stood before this pass (`sh/pre`, `red_nogui.txt`):

| the netlist holds | stock 45.2 (`/usr/bin/ngspice`) | the user's link (the build installed at 20:26:57, sha256 `b7cbe488`) | the fork build that states no features (`/home/analog/gbs15/R9/simbin/ngspice`, sha256 `8d47d915`) |
|---|---|---|---|
| no card | finished, 250,000 rows, `Note: run starting` once | the same | the same |
| `.tran 1n 3u` | reads finished; a `Transient Analysis` plot of 1 row | reads finished; the card's 3,001 rows to 3 us | FAILED (exit 1), the 250,000 rows in the checkpoint file |
| `.op` | reads finished; an `Operating Point` plot | the same | FAILED, the 250,000 rows kept |
| `.tran 1n 3u`, the bench without the pulse | reads finished; the 1-row plot | reads finished; the card's 3,001 rows | FAILED, the 250,000 rows kept |

Reproduced: every cell of the three columns the table has for the code as it stood (stock, the link, the
build that states no features). Through the session window (`red_disp.txt`, the card `.tran 1n 3u`): stock
`Status: Ready` on Green, a 1-row plot, `amax` `0.000000e+00`, the table's figure; the link `Status:
Ready`, the card's 3,001 rows, `amax` `8.43499e-01` (the largest value of the card's 3 us on MY bench;
the second reading's `4.15761e-01` is of its own bench, another netlist). The transient the bench asked
for gives `8.622345e-01` (stock) and `8.62235e-01` (the link).

**Which build of the link.** The binary behind the link was installed anew at 20:26:57 (sha256 begins
`b7cbe488`; `fab06cda` before). My guard waited for the HOLD from 19:27:35 to 20:29:35 (3,720 s) and no
start of mine came before that, so EVERY figure "on the link" in this pass is of the new build, the red
runs included. The link's cells of the table before the cure are, on the new build, what the second
reading has for the build before: no cell changed.

On the head before this issue (`bef_nogui.txt`): stock rows 1 to 3 FAILED with 50,000 rows kept, as the
table has it; the link as above; the build that states no features FAILED like stock. ONE cell differs:
the bench without the pulse on stock is FAILED with 100,000 rows kept in my run, where the table reads
"the same: reads finished, the one-row plot". My plain bench has the two corner points of its source `V1`
at 100 us, and the head's loop ends at the pause there; the second reading's plain bench is another
netlist. Not followed further.

### 2. The guard, and why this one

The loop's question has a second half, in every deck (`ase::backend::ngspice::ckpt_not_ended`, appended
by `render_deck` to the loop's `if` line): `  if length(time) >= $cktgt & time[length(time) - 1] <
0.00024999999975`, the stop time less one part in 1e9, the figure the exit of the loop that goes on
already asks for (both now from `ckpt_stop_short`). The checkpoint and the `resume` behind it stand in
the true branch, so they are reached only by a transient with the rows of the checkpoint whose last time
is short of the stop time: one that is paused. A transient that ended on the row of a checkpoint has its
last row AT the stop time and goes to the exit, which ends the loop.

Why the stop-time test and not the mark the exit's `resume` has:

* The mark cannot be read on the user's ngspice: since its commit `529780870` a `resume` writes the
  status itself, so the mark is gone behind a good `resume` too. Ruling 6 wants one cure on all three
  programs.
* The mark tells AFTER the `resume`, when the netlist's own card has already run once (the Limit about
  row G-2). The time is asked BEFORE it: nothing is started.
* One line changes, in place; the suites of the tree that find the loop's question by the words it
  begins with still find it (two rows that read it to the end of the line are turned, below).

Where the plot has ONE row (or none, or no `time` at all): the simulator cannot index a vector of one
value, so a question that asks for `time[length(time) - 1]` cannot be evaluated there (the second
reading's note; not measured again by me), and its `if` takes the false branch. In the loop's line the
false branch is the exit: no checkpoint, no `resume`. That is the right answer for such a plot, because
one row is never the row of a checkpoint, and it is the safe one whatever the plot is: the branch that
resumes needs a true answer to both halves. The same holds one level down, in the exit of the loop that
goes on (its conditions stand in one line): what cannot be evaluated ends the loop.

No parentheses in the loop's line on purpose: the simulator's `&` binds weaker than `>=` and `<` (read in
the fork's `parse-bison.y`; shown on the stock ngspice and on both builds of the fork by the runs: every
row R and U is a whole transient with its checkpoints).

### 3. Rows, each red first

On the code as it stood before this pass (`sh/pre`), third program named: **16 FAILED of 51 without a
display, 18 FAILED of 55 on a display**. With the cure: **51 / 55 / 55** (`--nogui`, display, `--logdir`;
`fin_*.txt`), and **41 / 45** with no third program named (`fin2_*.txt`: what the tree's own run has; its
`skip:` lines name `R-nofeat U-nofeat`, `G-link-…`, and `W-stock W-link` without a display).

| row | holds | red first |
|---|---|---|
| U-stock-1..4, U-link-1..4 | the four rows of the table: a finished run, the bench's `Transient Analysis` plot of 250,000 rows, the last at the stop time, no checkpoint file, no run started by a `resume` | all 8 |
| U-nofeat-1..4 | the same on the build that states no features, where `T2356_NOFEAT` names it (a `skip:` line else) | all 4 |
| W-stock-2, W-link-2 (display) | Simulation > `Run` of the bench with the card `.tran 1n 3u`: `Status: Ready`, the bench's plot, the measure in the report and in the Measures tab between 0.85 and 0.87 | both (0.000000e+00; 8.43499e-01 with 3,001 rows) |
| D2 (turned), D9b, D11, D12 | the loop's line with its second half in a stock deck and in the link's; two long transients, each its own stop time; no second half where the stop time cannot be read or the plan is not counted in time | all 4 |
| D10 | the exit asks for the simulator's own variable first, its one `resume` inside that question, the other branch the exit of before | green on the code before (the exit had it); red by the mutant without the question (m5: D1 and D10) |

Section R runs on the third program too where it is named (6 rows; the Limit's sentence about such a
build is then re-checked). Rows of suites I did not make, turned because they read the loop's question
to the end of its line: `test_ase_core` CK13 and `test_ase_preflight` PF231h (the same question with its
second half; CK13's second pattern asks for `cknext` at a word's end).

Mutants of the guard (`sh/m2` to `sh/m5`, `mut_*.txt`, without a display, third program named):

| mutant | red |
|---|---|
| m2 the second half only in a deck for an executable that states no features | 5: D9b, U-link-1..4 |
| m3 the second half asks the other way round (`>`) | 37: every run row R, G-stock, U, and D2 D9b D11 D12 |
| m4 the stop time PLUS one part in 1e9 | 18: every U row, D1 D2 D5 D9b D11 D12 |
| m5 the exit without its question for `interp` | 2: D1, D10 |

### 4. One deck of the user's build against the deck before

`decks/before/link_long.cir` (the code before this pass; equal by `cmp` to the first build's deck and to
the head's) against `decks/after/link_long.cir`, the whole difference:

```
30c30
<   if length(time) >= $cktgt
---
>   if length(time) >= $cktgt & time[length(time) - 1] < 0.00024999999975
```

Of the twelve decks of `p6/decks.tcl` (six benches, stock and the link): the four with no transient in
pieces are equal byte for byte; six differ in that one line; the two with two long transients differ in
two lines, each with its own stop time (`0.00024999999975`, `0.0024999999975`).

### 5. Other roads to a transient that is not paused, or to the netlist's own cards: what was read

* Every line of the ASE-L sources with the word `resume` (`/usr/bin/grep -n resume src/ase*.tcl`): two
  are deck lines, the one behind a checkpoint (now behind the loop's second half) and the one in the exit
  (behind `$?interp`, the rows of the last checkpoint, the stop-time test, the bound, and the mark behind
  it). The third hit is the word list of `deck_keywords`.
* Every `lappend lines` of `render_deck` for a `run`, a `step`, a `tran`, a `source`: none. The analysis
  line is written once for each row (`ase::analysis_line`, with `ase::tsched_words`); no row's line is
  given twice.
* The helpers `render_deck` takes lines from: `ase::analysis_setup_emit`, `ase::stimuli_emit` (`alter`
  lines), `ase::preset_lines`, `ase::opt_scope_lines`, `ase::analysis_suppress_lines`,
  `ase::wrnodev_lines`, `meas_block`, `ckpt_end_test`, `sim_status_guard`: no `resume`, no `run`.
  `ase::analysis_verbatim` and the bench's pre- and post-commands are the designer's own words and can
  hold anything.
* The stock sources kept from the first build (`p6/stock_runcoms.c`, `p6/stock_breakp.c`,
  `p6/stock_outitf.c`): `com_resume` with no run in progress, the order of a transient's end and its
  pause.

Two things found by that reading, both older than this issue, neither cured here (the findings below).

### 6. Papers

* **Ruling 7**: the issue file's Limit names the lines of a pause by what they say, with no count.
* **Ruling 8**: the table's third row says what the hand deck is (a checkpoint every 50,000 rows) and what
  ASE-L's own deck does (one every 100,000: ended at 100,000 rows before; whole now). The Limit about a
  build that states no features says what was measured, with the two fork commits (`7f481b79d` is an
  ancestor of `529780870`: checked read-only with `git merge-base --is-ancestor`).
* **Ruling 9**: step 4 of the look card under `## Cards`.
* **Ruling 10**: row D10.
* The issue file also gained: the section "A transient that ends on the row of a checkpoint" with the
  table, what the cure does, the deck's one line for the link, the two turned rows, and two Limits (the
  pause left pending; the older build's own `.op` card).
* Finding F2 of this receipt: the sentence "The loop of before never met it" is corrected in place.

### 7. Runs of this pass

All in `/home/analog/g15s`, each start behind the guard, one after the other (`runs/*.verdict`). Stock is
ngspice 45.2; the link is the build of 20:26:57 (`b7cbe488`) in every run.

| what | result |
|---|---|
| the new suite, three arms, third program named | 51 / 55 / 55 PASS |
| the new suite, no third program named | 41 (`--nogui`) / 45 (display) PASS |
| issue 2353's suite, three arms | 79 / 91 / 91 PASS |
| `test_ase_core`, three arms | 698 / 698 / 698 PASS |
| `test_ase_preflight`, three arms | 381 / 381 / 381 PASS |
| the family of the second reading (`fam.txt`, 137 suites, `--nogui`), the link first on the path | 137 of 137 PASS |
| the same with the stock ngspice first on the path | 137 of 137 PASS |
| the three long benches whole on stock (rows R-stock-1, -2, -3) | 250,001 rows each, the last time 0.00025, 0.0025, 0.00025; R-stock-6 100,001 rows to 100 us |
| the same four on the link and on the build that states no features | 250,001, 250,001, 250,001 and 100,001 rows on each |
| `tclsh tests/headless/issue_stamp.tcl` | `ISSUE-STAMP: ok (0 problems)` (one problem was expected in this copy; there is none) |
| `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15s` | hcases 611, dcases 605, no duplicate, the quiz complete (639 questions), no stray entry |

The first stock-first run of the family is void and kept as `runs/famS.rc127.verdict`: my runner split the
words of the path (it holds folders with spaces), so no suite started (rc 127 on each). Run again with
the path set inside the runner.

### 8. Choices of mine in this pass

1. **Asked**: the mark of the exit's `resume`, or the stop-time test in front of the `resume`. **Chose**:
   the stop-time test, as the second half of the loop's own question. **Others**: the mark (cannot be read
   on the link, and tells only after the card has run); a nested `if` of its own (three more lines in
   every deck). **Undo**: `ckpt_not_ended` returns nothing.
2. **Asked**: rows for the table on stock and on the link. **Chose**: the same rows, and section R, on the
   third program too where `T2356_NOFEAT` names one. **Undo**: `set SIMSU $SIMS`.
3. **Not asked**: row U-nofeat-3 met the older build's own `.op` run behind the deck (finding F3 below).
   **Chose**: the row holds what is there (exit 1 where the log has `DC solution failed` behind the deck's
   last line, on the third program only) and prints a note; stock and the link stay at exit 0. **Others**:
   a strict row (red on that build), or a cure of the pause left pending (issue 2353's open point 2, not
   this pass's). **Undo**: `set wantex 0` in section U.
4. **Asked** (ruling 8): the third bench's row with "2 such pauses now". **Chose**: the row says that
   ASE-L's deck writes 2 checkpoints and goes on from the pauses behind them, with no count: my log of
   that run (`keep/run_stock_b3/ckb_ase.log`) has 5 stops met for 2 checkpoints (three times the stop of
   100,000, twice the stop of 200,000), which is 3 by my way of counting, not 2.
5. **Not asked**: no tip of the day is changed (no designer's gesture is new).

### Findings of this pass

**F3 LOW, older (issue 2353's open point 2), seen on ONE program.** A transient that ended on the row of
a checkpoint leaves a pause asked for and not taken. A simulator in batch mode runs a card `.op` of the
netlist itself behind the deck's last line; the build that states no features takes the pending pause
inside that operating point (`DC solution failed`) and exits 1, so the run reads failed with every
result right (`keep/run_nofeat_u3/ckb_ase.log`). Stock and the link run that operating point whole
(exit 0). A short transient with the same card ends well on all three (`m/o_op.*.out`). In the issue
file as a Limit.

**F4 LOW, older, READ ONLY, not measured.** A long transient that never STARTS behind an earlier long
transient of the same run: the loop's question is then asked of the EARLIER plot. Where that plot has the
rows of the later transient's first checkpoint, the loop of before wrote a checkpoint of the wrong plot
and resumed with no run in progress. The second half closes it where the earlier transient's stop time
is not below the later one's (its last time is then not short of it); it stays open where the earlier
one is shorter in time. I know no bench that makes a transient not start behind one that ran, and did
not look for one. AFTER THE CLOSING READ: such a transient could not be made in seven tries on the stock
ngspice or on the user's; by reading the matter is older than this item, which narrows it. Nothing is
built for it.

### For the driver

1. F3: whether issue 2353's open point 2 (the pause left pending) wants its cure now that a run of the
   older build can read failed by it.
2. F4: whether the loop wants to know that the current plot is its own transient's.
3. Choice 4: the count in ruling 8 (2) against my log (3 pauses without a row for that bench).
4. The look card was not driven again: step 4's lines are from the first build's rehearsal on the link's
   build of 15:26, not on the build of 20:26:57.

### 9. About my own runs in this pass

* `TMPDIR=/home/analog/t15/h6r` on every start; empty at the end. Every start behind the guard, one
  process tree at a time, at nice 15; three detached chains (`chain1.sh`, `chain3.sh`, and the nine hand
  runs of `hand_op.sh` in the foreground), each waited for by counted loops. The guard waited 3,720 s
  for the HOLD (19:27:35 to 20:29:35).
* One background task of mine was stopped by its id before it had started anything: the first red run,
  queued behind the HOLD without the share folder of the code before this pass. Nothing else was stopped.
* The newest `/tmp/Xschem.log*` is of 18 December 18:21:19 before and after. No autosave file in the
  copy. `git status --short` has the nine lines it had; nothing is committed. C: has 186G free.
* The link's sha256 began `fab06cda` when the pass began and `b7cbe488` from 20:26:57; no start of mine
  ran across the change. The simulators: `/usr/bin/ngspice`, the link where it stands, and
  `/home/analog/gbs15/R9/simbin/ngspice`; each by hand only without a display, input from the null
  device, under a `timeout`, with a scratch home (`p6r/home`).
* Not driven in the user's form: the look card (above, "For the driver" 4). The window row invokes the
  menu entry on a private display; no pointer was moved.

## The carry onto the merge copy's head (18 December 2026, night)

The item as it stood in `/home/analog/g15s` (its difference against `1a8d33112`) carried into
`/home/analog/g15z` at `7eed2a1be`: the landed head with issue 2354's item on it (the devices' operating
points at times of a transient, whose deck writes lines of its own inside the loop of pieces and behind
it). Folder `/home/analog/gbs15/R15/H/p6j/` (`base/`, `ours/`, `theirs/`, `merged/`: each file's three-way
join by `git merge-file`; `chainA.sh`, `runs/*.verdict`, `s_*.txt`, `s2_*.txt`, `i_*.txt`, `mut_mE.txt`,
`keep_*/` the run folders, `decks/joined/`). The item's difference against the head is
`/home/analog/gbs15/R15/item_H6_on_trunk.diff`.

### 1. What met, and how each place reads now

| file | what met | now |
|---|---|---|
| `src/ase.tcl` | one place, in front of the loop: issue 2354 reads its kept points' lines there (`snapshot_lines`), this item notes the plot's name there | both, issue 2354's first, `set ckplot = $curplot` last, right in front of `while`. Every other hunk joined by itself; the added and removed lines of the item are the same 252 lines in both copies (compared) |
| `tests/run_regression.tcl` | both suites registered at one line of each list | both, issue 2354's first |
| `tests/headless/test_ase_core.tcl`, `test_ase_preflight.tcl` | the stand-in answer (the head's lines, which put the real answer back behind the block; this item's own stand-in) | the head's lines; this item's two turned rows (CK13, PF231h); the comment beside the stand-in names this item's suite too. The plain join of the preflight suite held BOTH stand-ins with no conflict mark, the first in front of the line that notes the real answer: taken apart by hand |
| issue 2353's suite and issue file | nothing (the head has them as the base had) | the item's |

The loop as the deck writes it for the user's ngspice, a transient with times named
(`keep_nogui/run_link_i1/ckb_ase.spice`):

```
tran 1n 250u 0 uic infotimes=[10u 130u 249u]
while ckdone = 0
  if length(time) >= $cktgt & time[length(time) - 1] < 0.00024999999975
    unset appendwrite
    remzerovec
    write <ckpt.tmp>
    shell mv -f <ckpt.tmp> <ckpt>
    if $?infotimes_plot
      write <infotimes.tmp> {$infotimes_plot}.all
      shell mv -f <infotimes.tmp> <infotimes>
    end
    set appendwrite
    echo ASE-CKPT-DONE $cktgt
    let cknext = cknext + ckstep
    set cktgt = $&cknext
    stop after $cktgt
    resume
  else
    let ckdone = 1
  end
end
delete all
```

and behind the status guard and the write of the results, issue 2354's block as it was: `if
$?infotimes_plot`, `unset appendwrite`, the write, the move, `set appendwrite`, `end`. For the stock
ngspice the loop is this item's alone (`set ckplot = $curplot` in front, `let ckat = length(time)` as the
first line of the body, the exit that goes on, the end test): no deck for it holds issue 2354's lines,
because ASE-L writes no deck for a transient with times named unless the executable states that part,
and an executable that states it states its features. So the exit that goes on and the kept points'
lines never stand in one deck.

### 2. The new meeting: a transient that ended on a checkpoint's row, with times named

Such a transient takes no checkpoint on its last row, so the kept points' lines in the loop's body are
not run there. The file is still made whole, by issue 2354's block behind the loop.

Measured on the user's ngspice (the build of 20:26:57, sha256 `b7cbe488`), the pulse bench under the
option with the times 10u, 130u and 249u named (section I of the suite, new with this carry):

| row | bench | checkpoints taken | rows, last time | runs started by a `resume` | times in the file of kept points |
|---|---|---|---|---|---|
| I-link-1 | `tran 1n 250u uic`: ends on the row of its fifth checkpoint | 4 | 250,000, 250 us | 0 | 10 us, 130 us, 249 us |
| I-link-2 | `tran 1n 250u`: its last row is one behind the fifth checkpoint | 5 | 250,001, 250 us | 0 | 10 us, 130 us, 249 us |
| I-link-1 with issue 2354's block behind the loop taken out (`sh/mE`, `mut_mE.txt`) | as I-link-1 | 4 | the same | 0 | 10 us, 130 us: RED, the one row red of 43 |

So the last checkpoint that was taken (200,000 rows, 200 us) holds two of the three times, and the third
is in the file by the block behind the loop. Before this issue's cure the fifth checkpoint's body wrote
it too, and then resumed a transient that had ended. On the stock ngspice a transient with times named
is refused before anything is written (issue 2354's rows S1 and S2; `decks/joined/stock_long_it_interp.cir`
holds the sentence), so the suite prints `skip: I-stock-1 I-stock-2` there.

### 3. Runs in `/home/analog/g15z`

Each start behind the guard, one after the other (`runs/*.verdict`). Stock is ngspice 45.2; the link is
the build of 20:26:57 (`b7cbe488`) in every run; the third program is `/home/analog/gbs15/R9/simbin/ngspice`.

| what | result |
|---|---|
| this issue's suite, three arms, third program named | 53 / 57 / 57 PASS |
| this issue's suite, no third program named | 43 (`--nogui`) / 47 (display) PASS |
| issue 2353's suite, three arms | 79 / 91 / 91 PASS |
| issue 2354's suite: no display, display, session log, stock first on the path | 74 / 138 / 140 / 74 PASS |
| `test_ase_core`, three arms | 698 / 698 / 698 PASS |
| `test_ase_preflight`, three arms | 381 / 381 / 381 PASS |
| the family (`fam.txt`: the 137 suites of the second reading and issue 2354's suite, `--nogui`), the link first on the path | 138 of 138 PASS |
| the same with the stock ngspice first on the path | 138 of 138 PASS |
| a long bench with times named AND the option, whole, on the link (row I-link-2) | 250,001 rows, the last at 250 us, the file of kept points with its three times |
| the same on stock | refused before anything is written (no deck for a transient with times named on an executable that does not state that part); with no times named it is row R-stock-1: 250,001 rows, the last at 250 us |
| the decks of twelve benches with no times named (`decks/joined/`) against the decks of the item alone (`p6r/decks/after/`) | equal, all twelve, but for the run folder's path |
| the deck of the long bench with times named, the joined code against the head's own code (`decks/head/`) | one line, line 31: the loop's question gains its second half; the kept points' lines in the loop and behind it are byte for byte the head's (`link_long.cir` likewise in line 30; the four decks with no transient in pieces are equal) |
| `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15z` | hcases 612, dcases 606, no duplicate, the quiz complete (640 questions), no stray entry |
| `tclsh tests/headless/issue_stamp.tcl` | `ISSUE-STAMP: ok (0 problems)` |

### 4. About these runs

* `TMPDIR=/home/analog/t15/h6j` on every start, empty at the end; every start behind the guard, one
  process tree at a time, at nice 15, in two detached chains (`chainA.sh`, `chainB.sh`). The guard waited
  5,040 s for a HOLD (a whole regression of another tree, 20:59:59 to 22:23:59); the first two arms of
  this issue's suite ran before it, everything else behind it.
* The link's sha256 began `b7cbe488` at the start and at the end of the chain.
* The newest `/tmp/Xschem.log*` is of 18 December 18:21:19 before and after; no autosave file in the
  copy; nothing was stopped; nothing is committed.
* Not driven in the user's form: nothing of this carry has a gesture of its own. The look card of this
  item was not driven again in this copy.

## The pass about the pause left pending (18 December 2026, late night)

After the closing read of the carried state: its one MEDIUM (C1) is cured, C4 has its rows, C2, C3 and
C5 have their sentences. Folder `/home/analog/gbs15/R15/H/p7/`: `before.diff` (the copy's `git diff`
before this pass), `snap/` (its files before), `measure.md`, `m/` (hand decks and their outputs),
`chain1.sh`, `chain2.sh`, `runs/*.verdict`, `red_nogui.txt`, `grn_nogui.txt`, `s_*.txt`, `s2_*.txt`,
`keep/` (run folders), `decks/now/`, `mut/`. This pass alone for `src/ase.tcl`:
`/home/analog/gbs15/R15/pass_H7.diff`; the item against the head again:
`/home/analog/gbs15/R15/item_H6_on_trunk.diff`.

### 1. The measure (stock ngspice 45.2, hand decks; `measure.md` has the table)

A `stop after N` that the last row of a transient meets asks for a pause, the transient ends before it
is taken, and the next transient of the run takes it at its first point: one row, exit 0. With no stop
armed for that row the next transient runs. `delete all`, an operating point, a `resume` and `status` do
not take a pending pause back; a throwaway transient does, at the price of a one-row plot. So the cure
is in front: no stop for a row the transient is going to end on.

### 2. The cure

`ase::backend::ngspice::ckpt_arm_next` (new) writes the lines that arm the stop of the next piece, and
`render_deck` takes them in place of the one line `    stop after $cktgt` where the deck is for an
executable that states no features (the same question that gives that deck its exit: `$ckgo`). A stock
deck's loop, behind `    set cktgt = $&cknext`, now reads:

```
    if $?interp
      if ckstep + 0.5 < (0.00025 - time[length(time) - 1]) / 1e-09
        stop after $cktgt
      end
    else
      stop after $cktgt
    end
    resume
```

(the stop time and the print step of the row, as numbers). Under the option the rows still to come are
the time left in print steps; the next stop is armed only where they are more than a piece. Where a
piece or less is left the transient runs to its end with no stop. Without the option: as before. A row
whose stop time or print step cannot be read gets the one line of before (row D14). The stop of the first
piece, in front of the analysis line, is untouched.

**Byte for byte for the link**: the six link decks of `p6j/decks.tcl` and the link's deck with times
named, rendered with the code as it is now (`decks/now/`), equal the carry's (`p6j/decks/joined/`) by
`cmp`, all seven. The stock decks: the two short ones and the refusal for times named are equal; each
long transient has the one line replaced by the seven above (`stock_long`, `stock_long_interp`,
`stock_long_autostop`: once; `stock_two_long`: twice).

### 3. Rows, red first on the copy as it was (`sh/pre`, third program named)

**10 FAILED of 68** without a display: N-stock-1..4 (finished with a plot of ONE row behind the first
transient; with three rows the second has one row and the third is whole), N-nofeat-1..4 (failed, exit
1, the first plot alone), D13 and D14 (the text of the arming). N-link-1..4 and D9c (the link arms with
the one line) are green before and after: the link was right. With the cure all 68 pass: every
transient whole on all three programs, the first one 250,000 rows to 250 us as before (rows U).

Row U-nofeat-3 is strict again: on the build that states no features the netlist's own `.op` card,
which that program runs itself behind the deck, exits 0 now (it was 1 by the same pending pause); the
special case the row had for it is taken out.

C4: `test_ase_core` row CK34 and `test_ase_preflight` row PF231i hold the line that puts the
executable's own answer back behind each block (the proc's body equals the one noted in front). With
the put-back line taken out (copies of the two suites, run and removed again): 1 FAILED (698 passed) and
1 FAILED (381 passed).

### 4. Papers

Issue 2356's file: the section "The analysis behind such a transient" (what was measured, the table),
what is built, the deck's lines for stock; the two Limits about the pause replaced by what stands now
(without the option; the first piece's stop; `.options interp=1`); Limits for C2 and C3. Issue 2353's
open point 2 says what was measured and where it still stands. This receipt: the sentence for the
transient that never starts (finding F4 above).

### 5. Runs after the change, in `/home/analog/g15z`

Each start behind the guard, one after the other (`runs/*.verdict`). Stock is ngspice 45.2; the link's
sha256 began `c505d28f` in every run of this pass (read at the start and at the end of the chains).

| what | no display / display / session log | `/usr/bin` first on the path (no display) |
|---|---|---|
| this issue's suite, third program named | 68 / 72 / 72 PASS | |
| this issue's suite, no third program named | 54 / 58 PASS (two arms) | 54 PASS |
| issue 2353's suite | 79 / 91 / 91 PASS | 79 PASS |
| issue 2354's suite | 74 / 138 / 140 PASS | 74 PASS |
| `test_ase_core` | 699 / 699 / 699 PASS | 699 PASS |
| `test_ase_preflight` | 382 / 382 / 382 PASS | 382 PASS |
| the family (`p6j/fam.txt`, 138 suites, `--nogui`) | the link first: 138 of 138 PASS | stock first: 138 of 138 PASS |
| `tclsh tests/headless/issue_stamp.tcl` | `ISSUE-STAMP: ok (0 problems)` | |
| `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15z` | hcases 612, dcases 606, no duplicate, the quiz complete (640 questions), no stray entry | |

### 6. About these runs

* `TMPDIR=/home/analog/t15/h6j` on every start, empty at the end; every start behind the guard, one
  process tree at a time, at nice 15 (`hand_m.sh` in the foreground, `chain1.sh` and `chain2.sh`
  detached and waited for by counted loops). The guard did not wait in this pass.
* The stock ngspice by hand only without a display, input from the null device, under a `timeout`, with a
  scratch home (`p7/home`).
* Two copies of the older suites with the put-back line taken out stood in `tests/headless/` of the copy
  for the two runs that needed them and are removed (with their logs); `git status --porcelain` has the
  nine lines it had.
* The newest `/tmp/Xschem.log*` is of 18 December 18:21:19 before and after; no autosave file in the
  copy; nothing was stopped; nothing is committed.
* Not driven in the user's form: nothing of this pass has a gesture of its own; the look card was not
  driven again.

## The pass about the stop of the first piece (19 December 2026, after midnight)

After the short read of the cure before: its one MEDIUM (the stop of the FIRST piece had no rule). Folder
`/home/analog/gbs15/R15/H/p8/`: `before.diff` (the copy's `git diff` before this pass), `snap/`,
`chain1.sh`, `chain2.sh`, `runs/*.verdict`, `red_nogui.txt`, `grn_nogui.txt`, `s_*.txt`, `keep/`,
`decks/now/`. This pass alone: `/home/analog/gbs15/R15/pass_H8.diff`.

**The cure.** `ase::backend::ngspice::ckpt_arm_first` (new) writes the lines that arm the stop of the
first piece, and `render_deck` takes them in place of the one line in front of the analysis line where
the deck is for an executable that states no features (`$ckgo`, the condition of `ckpt_arm_next`). A
stock deck reads there, for `tran 1n 250u 0 0.2n uic`:

```
echo ASE-CKPT-ARMED tran 0 250000 1250000
if $?interp
  if ckstep + 0.5 < 250000
    stop after $cktgt
  end
else
stop after $cktgt
end
tran 1n 250u 0 0.2n uic
```

The figure is the time from the row's start time to its stop time, in print steps, as the row's fields
give it. The line of before stands in the `else` with no indent on purpose: two suites of the tree
(`test_ase_trnoise_1466`, `test_ase_accuracy_preset_2333`) find the first piece's stop by that exact
line, and with the stock ngspice first on the path they read this deck. Two procs, not one: the two
places have different figures (the time left at a checkpoint, read at run time; the whole run, known when
the deck is written) and different indents.

**Measured otherwise in one edge**: a transient of exactly one piece WITHOUT `uic` (250,001 rows) had
one checkpoint, one row before its end, and has none now (row P-…-6: whole before and after). With
`uic` it had none before either.

**Rows, red first on the copy as it was** (`sh/pre`, third program named, no display): **10 FAILED of
87**: P-stock-1..4 (finished with plots of 250,000 rows and ONE), P-nofeat-1..4 (failed, exit 1),
P-nofeat-5 (the first bench alone with a card `.op`: exit 1 with every line of the deck run) and D15 (the
text: the lines above, a start time, a step or start that cannot be read, a plan not counted in time).
P-link-1..6, P-stock-5 and the two rows 6 are green before and after. With the cure all 87 pass; the
`.op` bench exits 0 on the build that states no features.

**Byte for byte for the link**: the six link decks and the link's deck with times named, rendered now
(`decks/now/`), equal the records of the pass before (`p7/decks/now/`) by `cmp`, all seven. Stock decks:
the short ones and the refusal equal; each long transient gains the six lines around the first stop's
line, which itself stays.

**Papers**: issue 2356's file says the rule for both places and what was run (rows N and P), the `.op`
sentence names both kinds of transient, the Limit about the first piece is replaced by the one sentence
for a transient that takes no checkpoint (its estimate five times its rows or more); issue 2353's open
point 2 names both stops.

**Runs after the change** (stock 45.2; the link's sha256 began `c505d28f` at the start and at the end):

| what | result |
|---|---|
| this issue's suite, third program named: no display / display / session log | 87 / 91 / 91 PASS |
| this issue's suite, `/usr/bin` first on the path, no third program, no display | 67 PASS |
| issue 2353's suite, three arms | 79 / 91 / 91 PASS |
| issue 2354's suite, three arms | 74 / 138 / 140 PASS |
| `test_ase_core`, three arms, and no display with stock first | 699 / 699 / 699 and 699 PASS |
| `test_ase_preflight`, three arms, and no display with stock first | 382 / 382 / 382 and 382 PASS |
| `test_startup_quiz`, three arms | 837 / 922 / 922 PASS |
| `test_ase_trnoise_1466`, `test_ase_accuracy_preset_2333` (they hold the first stop's line), no display, stock first and the link first | 91 and 82 PASS, both ways |
| `tclsh tests/headless/issue_stamp.tcl` | `ISSUE-STAMP: ok (0 problems)` |
| `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15z` | hcases 612, dcases 606, no duplicate, the quiz complete (640 questions), no stray entry |

Every run is PASS but the red-first one, which is meant to be red. With the third program named one arm
of this issue's suite takes about 100 s here (136 s under load in the red run), against the 200 s a
suite gets from `run_suites.sh`; with no third program it takes 73 s.

Every start behind the guard (it did not wait), one process tree at a time at nice 15, two detached
chains, `TMPDIR=/home/analog/t15/h8`. Nothing stopped, nothing committed. Not driven in the user's form:
nothing of this pass has a gesture of its own. Not run in this pass: the family of suites.

