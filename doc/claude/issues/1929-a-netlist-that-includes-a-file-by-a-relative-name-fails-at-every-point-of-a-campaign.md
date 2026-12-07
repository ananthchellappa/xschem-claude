# 1929 — A netlist that includes a file by a relative name fails at every point of a campaign

**STAMP:** `v1 claim=fixed tree=2100f4ecc stamped=2026-12-06 fix=taken open=8`

Fourth round of the batch `doc/claude/left_1915_batch/` (the user's answer of the afternoon
of 6 December 2026 on the batch's decision page). The investigation it starts from is
`/home/analog/gbs15/driver/F3_relative_include.md` (probes in `/home/analog/gbs15/R3/F/`);
the receipt, with every measurement, is `doc/claude/left_1915_batch/receipts/R4-D-fix.md`
(probes in `/home/analog/gbs15/R4/D/`).

## What a user did and saw

A sheet carries a line that names a file kept in the simulation directory, the way xschem's
own examples do: `.include test_sweep_mos_w.save`, `.include stimuli_<cell>.cir`,
`.lib corners.lib tt`. Or the bench's state names such a file in its Includes or Models row
by a relative path. `Netlist and Run` works. Then the user opens Simulation > `Campaign…`,
gives it two temperatures and presses `Run`:

- the form's progress line ends at `2 of 2 done — 0 ran, 2 failed`;
- the Campaign Results rows read `shard-0001 27 1 - -` and `shard-0002 50 1 - -`;
- the Command window says, for each point, `ase: simulation finished (exit 1), log:
  <run directory>/campaign/shard-0001/<cell>_ase.log`, and just above it two lines that
  read as the cause and are not: `⚠ neither read-back channel reported any stored option
  on this run, so nothing below rests on a comparison` and `seed did not reach ngspice --
  it reports no such setting`.

No sentence of ASE-L named the file. Only line 1 of the point's log did: `Error: Could not
find include file par.cir`. An ordinary run whose netlist names a file that does not exist
was no better.

## The cause

`ase::campaign_shard_state` gives every point a folder of its own
(`<run directory>/campaign/shard-NNNN`) as its run directory; `ase::campaign_step` writes
the netlist there unchanged and `ase::run_deck` starts the simulator inside that folder.
The file is in the bench's run directory, one level and a `campaign` folder above, so
ngspice stops while it reads the deck, exit 1, before it simulates anything. Every relative
spelling fails the same way on the user's ngspice build and on the distribution's 45.2. It
has been so since the campaign runner was written (September 2026).

## What it does now

**The points are told where the bench's run directory is** (the user's choice; the points
do not run in the bench's run directory and no name in the deck is rewritten).

- For each point's simulator, and for that process only, ASE-L sets one environment
  variable, `NGSPICE_INPUT_DIR=<the bench's run directory>`. ngspice then also looks there
  for a file a deck names by a relative path. `ase::run_input_dirs` says which directory
  (none for an ordinary run), the ngspice adapter's `run_env` hook says how, and
  `ase::run_deck` sets the variable while the process is started and takes it out again.
- An ordinary run is not touched: same deck, same files, same environment (compared byte
  for byte against the build before the change; only the dates differ).
- Each point still runs and writes in its own folder: its netlist, deck, log, results
  file, measurements, and whatever the user's own control lines write by a relative name.
  The points add no file to the bench's run directory and take none away (the Campaign
  form's `Run` writes the netlist there before the first point, as it always did).
- A file of the same name in the point's folder wins over the bench's.
- The header of a point's log has a new line, `env       : NGSPICE_INPUT_DIR=<directory>`:
  what a re-run of that point by hand has to set. It is written so that a shell reads it
  back unchanged when it is put in front of the command: a plain directory as it is, a
  value with a blank (a run directory with a blank, or your own value after ours) inside
  single quotes (`ase::run_env_shell_word`).
- A corner axis or a Monte Carlo axis, and `Re-run Point`, go the same way: they are
  points too.

Measured at a point on both simulators: `.include name`, `./name`, `sub/name`, `../name`,
quoted names with blanks, `.inc`, `.lib name section`, an include inside an included file,
a subcircuit file that includes its own parameter file, a relative Includes row and a
relative Models row of the state, and `source name` on a control line.

**A run that failed names its reason.** When a run ends with a failure (an ordinary run or
a point, from the form or from a script), the Command window now says, just above the line
that names the log:

    ase: the simulator's first error line: Error: Could not find include file par.cir -- a file named by a relative path is looked for in <run directory>: put it there, or write its full path
    ase: simulation finished (exit 1), log: <run directory>/campaign/shard-0001/bench_ase.log

The part after the dashes is there only for a file the simulator did not find by a relative
name; the directory it names is the run directory, and for a point of a campaign the
bench's run directory (`ase::run_error_hint`, the adapter's `run_error_hint`). Every other
error line is quoted alone. From the form's own `Netlist and Run` the second line is the
form's sentence, as before: `ase: simulation failed (exit 1); log: <log>`. The simulator's
line is one line of bounded length (`ase::run_error_max`, 200 characters today), and the
Command window wraps it. Which line of
the simulator's output it is, is the ngspice adapter's rule
(`ase::backend::ngspice::run_error_line`): the first line that begins with `Error`,
`ERROR`, `Fatal` or `doAnalyses:`, the closing `ERROR: fatal error in ngspice, exit(1)`
apart; a line that ends in a colon is joined to the next. When the closing line is the only
such line, a code model's own message is quoted (`Instance: a1 Message: cannot open file
wave.txt`), else a `Netlist line no. N:` above the closing line (how 45.2 names an
undefined parameter). When no line is an error line by that rule, nothing is quoted and
the finish line stands alone, as before: a note, a warning or a printed row is never
shown as the error. So a run its own control lines end with `quit 3` says only `ase:
simulation finished (exit 3), log: <log>`, and a run stopped with Stop says what it said
before (`ase: simulation stopped — …`, the salvage line, the finish line). A run that ends
well says nothing new, warnings or not.

**The two lines about the seed** (`… did not reach ngspice`, for every stored option, under
`neither read-back channel reported …`) are no longer said for a run that ends with a
non-zero exit before the read-back of the options is reached (`ase::effective_spoke`). The
deck asks for the read-back after the analyses, so that is every run that fails while the
deck is read, fails in an analysis, is ended by the user's own `quit` with a code, or is
stopped with Stop (measured by the second reader on a transient that failed, a `quit 4`
and a stop). No true hint is lost: with neither channel speaking, the lines were said of
every stored option whether it had reached the simulator or not. They are said, as before,
for a run that ended well and for a failed run whose read-back did speak.

**The OP Analyzer** had the same cause on a smaller road: its simulator runs in a scratch
folder, so a relative path in the state's Models or Includes row was not found, the window
said `ngspice reports no values for the device …: Error: there aren't any circuits loaded.`
and the corner list was empty. `opa::run_setup` now names such a file in full, against the
bench's run directory, or the session's netlist directory for a bench with no run directory
of its own (`opa::_bench_file`). It is done by the full path and not by the variable
because the window reads the file itself too, and finds a saved deck of its fixture again
by the fixture's text: two benches that both say `models.lib` must not share one.

One of the tree's own sheets, `sky130_tests/test_sweep_mos_w` (`.include
test_sweep_mos_w.save`), run as a two-point campaign in a scratch run directory: both
points exit 0 and each holds the sheet's own `test_sweep_mos_w.raw`; before the change
both exited 1.

## Rows

`tests/headless/test_ase_campaign_relative_include_1929.tcl`, registered on both arms.
Bands A (the hook), E (which line is quoted), S (the seed lines) and row O1 need no
simulator; band R runs every spelling as an ordinary run and at two points, reads the
points' exit codes and values, their folders, the bench folder's listing before and after,
the process's environment, the log header and the Command window; R11 holds the campaign's
note about a seed card in an included file against what the points draw; O2 solves a device
in the OP Analyzer from a relative Models row; band G presses `Run` in the Campaign form
and reads the progress line, the Results rows and the Command window, and G3 runs
`Netlist and Run` from the form's menu on a sheet whose file is gone; R13 (a `quit 3`) and
G4 (Stop from the form's menu) hold what the Command window says when no line is an error
line, E5 and E6 feed the rule outputs with none, A9 reads the header's line back through a
shell. Each row was seen
red on the code before the change, six apart that hold what must not change (the receipt
names them).

Driven once in the user's form as well (their start line on `sky130_tests_ase/tb_bandgap`,
a copy of their settings, the menus, on a 1920x1080 and on a 1366x768 screen; a relative
Includes row and a two-temperature campaign set in memory): the ordinary run and both
points run; with the file taken away each point says the two lines above; on the code
before the change the first campaign already read `2 of 2 done — 0 ran, 2 failed` under
`method did not reach ngspice` and `seed did not reach ngspice`. The receipt has the
answers.

## Limits

- **Not reached by the variable** (measured, both simulators): `load name`, `codemodel
  name` and `pre_osdi name` open the name as given, so at a point they look in the point's
  folder only. The OSDI case was measured with a file that is not an OSDI library (there
  is none on this machine): only where the name is looked for.
- **A code model's data file** (`filesource`, measured; `d_source` and `d_state` open
  theirs through the same function of ngspice, read and not measured) is found in the
  bench's run directory when the variable holds that one directory written bare. With a
  value of your own added (below), or a run directory whose path has a blank, it is found
  only beside the deck.
- **A start-up file `.spiceinit` in the bench's run directory** is read by an ordinary run
  and not by a point, as before (that was the other option).
- **The order differs a little from an ordinary run**: a point searches its own folder,
  then ngspice's scripts folder, then the bench's run directory. A bench file with the name
  of a file in ngspice's scripts folder would lose to it at a point.
- **A run directory whose path holds `'`, `$`, a backquote or a brace** gets no variable
  (no quoting was measured to carry them): its points fail as before, with the missing file
  now named. A path with a blank or another unusual character is written inside single
  quotes, which was measured to work for includes.
- **A session in which you set `NGSPICE_INPUT_DIR` yourself**: the point gets the bench's
  run directory first and your value after it (ngspice takes a list separated by blanks,
  searched left to right; measured). Includes are found in both. A code model's data file
  is then found through neither, where your value alone found it before.
- **A re-run of a point by hand** from its folder needs the variable when the netlist names
  a file by a relative path; the point's log header gives the line, in a form a POSIX shell
  takes (read back through `sh` in row A9; no other shell tried).
- **Not measured again by the second reader**: the form on a 1366x768 screen (I drove it
  once in the user's form), Export for Optimizer (not measured by anyone), `codemodel` and
  `pre_osdi` (my raw runs on both simulators only).
- **The quoted error line** is the simulator's first, which is not always the deepest
  reason: for a model that is not there ngspice writes a `warning` first and the quoted line
  is `Error on line 3 or its substitute: <the line>`. A process that was killed wrote no such
  line and none is quoted. A control line ngspice does not know is not an error to it (exit
  0). The line for a transient that stops (`doAnalyses: TRAN: Timestep too small …`) was
  taken from an output recorded in the tree's suites; my own attempts to make ngspice fail
  to converge on a small deck did not fail. A run you stop is a non-zero exit too: if its
  output held an error line before the stop, that line is quoted.
- **The Campaign form and the Campaign Results window** show a failed point as before
  (`2 of 2 done — 0 ran, 2 failed`; `shard-0001 27 1 - -`). The reason is in the Command
  window, once per failed point.
- **Export for Optimizer** writes the deck with its relative names into the export folder;
  whoever runs it there finds a relative file only if it is there. Not changed.
- **Simulators other than ngspice**: an adapter with no `run_env` hook gets nothing. There
  is no other adapter in the tree.
- **The OP Analyzer**: a path with a blank in it is still not carried (it never was, full
  or relative). Not measured on a bench the user has open in the window (the rows drive the
  engine).
- **Not measured**: Windows; a co-simulation library or a Verilog source named by a
  relative path; the user's own designs (not opened).

## Open (the user's to decide)

1. **The words of the new line**: `ase: the simulator's first error line: <line>`, and
   for a file not found by a relative name ` -- a file named by a relative path is looked
   for in <directory>: put it there, or write its full path`; shown as an error in the
   Command window. Alternatives: the line appended to the finish line; other words.
2. **What a failed point's row shows** in Campaign Results: today `exit 1` and dashes, the
   reason only in the Command window. A cell or a tooltip with the point's error line is
   possible (the point's log holds it) and was not built: the window's layout is the
   user's.
3. **The campaign's note** still says `re-running a single point by hand from its own
   directory reproduces that point exactly`. With a relative include that needs the
   variable (the log header names it). Whether the note should say so.
4. **A value of `NGSPICE_INPUT_DIR` of your own**: kept after the bench's run directory
   (chosen: an ordinary run searches the bench first too). The other ways: yours first; or
   yours alone, and the points of a bench with a relative include fail as before.
5. **A `.spiceinit` in the bench's run directory** does not reach the points. Only running
   the points in the bench's run directory changes that, which was not chosen.
6. **The seed lines of a run that ends with a failure before the read-back** (while the
   deck is read, in an analysis, at a `quit` with a code, at Stop) are now not said at all.
   The alternative: one line saying the run ended before the options could be read back.
7. **The new line in a point's log header** (`env       : …`) was not asked for; it is what
   makes a re-run by hand possible. Say if it should go.
8. **The same line once per failed point.** A campaign whose every point fails for one
   reason says the error line once per point, each above that point's finish line: a
   hundred points, a hundred times, while the form's progress line and the Results rows
   name nothing. The alternative: once per campaign, with the count of the points it
   holds for.
