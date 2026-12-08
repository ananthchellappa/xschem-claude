# 1968 — Recreate is refused during a run; a refused Run deletes nothing; a Run into a read-only run directory is refused; a failed delete says so

**STAMP:** `v1 claim=fixed tree=ec5d5d852 stamped=2026-12-07 fix=taken open=7`

Four cards of the decision page of the batch `doc/claude/left_1915_batch/`, answered by the user
on the evening of 2026-12-07 and built in its seventh round (item R). Receipt:
`doc/claude/left_1915_batch/receipts/R7-R-fix.md`. Suite:
`tests/headless/test_ase_run_writes_and_deletes_1968.tcl` (both arms). It follows issue 1948
(the sentences for a run directory that cannot be written) and issue 1939 (what is refused
while a campaign runs).

## 1. Netlist > Recreate during a run (card `recreate-during-a-run-rewrites-the-deck`, `refuse`)

**What you did and saw.** `Netlist and Run` in the ASE-L window, and while the simulation was
still going, Simulation > Netlist > `Recreate`. It was taken: the netlist `<cell>.spice` in the
run directory was written anew under the run. (Measured on the code before this issue: the
netlist's time moved; the deck `<cell>_ase.spice` was not touched, the card called the netlist
"the deck".) `Run` and `Netlist and Run` pressed during a run were refused; `Recreate` was not.

**What it does now.** `Recreate` asked while a run of the session's results file goes on writes
nothing. The line over the status bar and the Command window say (as printed, in the user's
form on the bench `tb_bandgap` of the tree, with the real simulator):

    ase: a simulation is running for tb_bandgap_ase.raw, so no netlist can be written now: wait for it to end, or stop it (Simulation > Stop), then ask for the netlist again

The status word is the run's `Status: Running` (orange), the run goes on, and the netlist and
the deck are byte for byte what the run was started on. When the run ends the line goes and
the bar reads the run's own end; `Recreate` then writes the netlist as before. A wire drawn
and not saved is still on the sheet after the refusal, and the sheet still says it is edited.

Two neighbours, repaired in the second pass:
- **A second session window on the same results file.** `Recreate` (or `Run`) asked there
  during the other window's run is refused with its sentence, that window's word left. When
  the run ends the line goes from that window too (it stood there over a `Ready` bar until
  the window's next entry that worked).
- **Display with no netlist, during a run.** It says `Status: Error` and, as printed,
  `ase: no netlist yet: <run directory>/bench.spice. A simulation is running: wait for it to
  end, or stop it (Simulation > Stop), then Simulation > Netlist > Recreate.` (it named
  `Recreate` alone, which is refused then). `Recreate` asked after it takes that sentence
  down with its `Error`: the bar reads `Running` with the sentence of the refusal.

A script's `ase::run` (the body of `Netlist and Run`) called during a run was refused before
too, but only after it had written the netlist anew; it is now refused first.

## 2. A Run that is refused deletes nothing (card `refused-run-has-deleted-last-results`, `before`)

**What you did and saw.** The deck `<cell>_ase.spice` of the last run made read-only, then
Simulation > `Run` or `Netlist and Run`: refused with the sentence of issue 1948, and by then
the last run's results file, its plot map, its file of effective values and its run state were
gone. `Netlist and Run` had also written the netlist anew. The same loss followed every other
refusal raised further down the run's road: a co-simulation model that does not build, a deck
that cannot be rendered (measured by the second reader on both codes).

**What it does now.** The same sentence, and nothing is deleted or written: the four files are
still there byte for byte, and `Netlist and Run` leaves the netlist alone. As printed:

    ase: <run directory>/tb_bandgap_ase.spice cannot be written, the file is read-only: make it writable or delete it, or set another in Setup > Run Directory…

The cure was followed: the deck made writable, `Run` runs to the green `Status: Ready`.

The order on the run's road (`ase::run_deck`), as it is left after the second pass:
1. what only reads: a run already going; a campaign under way; the simulator's own checks
   (`ase::run_precheck`); the netlist read; the pre-flight gate;
2. the run directory made if it is not there; the run directory and the deck asked whether
   they can be written (`ase::run_write_refusal`);
3. this run's own preparation: the pre-deck start-up file written, the co-simulation models
   built (can refuse), the question about event nodes, the deck rendered (can refuse);
4. **only now** the last run's files go: the co-simulation map and its VCDs, the results
   file, the plot map, the checkpoint, the effective values, the measurements, the run
   state, the event files;
5. the deck written, the run state written, the simulator started.
`Netlist and Run` (`ase::run`) asks a run under way and step 2's question before it writes the
netlist. A deck that cannot be rendered (`ase: temperature must be numeric: 'abc'`) and a
model that does not build (`ase: co-simulation build FAILED for …`) now leave the four files
byte for byte (rows C5, C6).

## 3. A Run into a run directory that cannot be written (card `run-appends-in-read-only-directory`, `refuse`)

**What you did and saw.** A run directory made read-only after a run, the files of that run
still writable in it, then Simulation > `Run`: the run went to a green `Status: Ready`, and
because the old results file could not be deleted there, the new plots were added behind the
old ones (with the suite's stand-in simulator, which appends as the real one does, the
results file doubled; row C1 reads its size).

**What it does now.** That `Run` starts nothing and deletes nothing. `Status: Error`, and over
the status bar and in the Command window, as printed:

    ase: the run directory <run directory> cannot be written: make it writable, or set another in Setup > Run Directory…

Both cures were followed: the directory made writable, `Run` runs and the results file holds
one run; another run directory set, `Netlist and Run` runs there.

**What is still run, as before**: a read-only old results file in a run directory that can be written (it is deleted and written
anew); a run directory that is not there yet (it is made). `Netlist and Run`, the run key on
the sheet, `Run Campaign` and `Re-run Point` into a run directory that cannot be written were
refused before this issue with the same sentence, and still are.

**A point of a campaign is a run into its own folder** (`<run directory>/campaign/shard-NNNN`),
so the same refusal meets it; this is the one place beside the session's `Run` where a run
that ended green before is now stopped (Open 5). What happened before: the folder of a point
made read-only with its files writable, `Run Campaign` again and then `Re-run Point`: the
campaign read green each time and that point's results file held one more run each time (two,
then three). Now the point is refused and counted as failed, the other points run, the
campaign ends `Status: Error`, and the reason is in view (the second pass; it was in the
Command window alone): as the first line of the Campaign form's note and over the status
bar, and for `Re-run Point` on the line above the table of Campaign Results too. As printed:

    ase: point shard-0001 of the campaign did not start: the run directory <run directory>/campaign/shard-0001 cannot be written: make it writable, or set another in Setup > Run Directory…

The cure was followed: the point's folder made writable, `Re-run Point`: both lines free of
the sentence, one run in the point's results file. Any other reason a point does not start is
said in the same places, by its FIRST line (a build's output can have twenty): the line then
ends `(the Command window has the whole reason)`, and the Command window has it whole. With a
reason of 21 lines and the notice about the OP cards in the note as well, the Campaign form
on a 1366x768 screen under a window manager keeps every button in view (measured). The form
closed and opened again while the line stands over the status bar shows it in its note again.
The record of such points is each session's own.

## 4. Results > Delete… that fails (card `failed-delete-says-save-failed`, `word`)

**What you did and saw.** Results > `Delete…`, a saved result picked, `Delete`, `OK`, with the
folder of the saved results read-only: the dialog said
`Save failed: error deleting "<the result's folder>": permission denied`.

**What it does now.** As printed:

    Delete failed: reh1 could not be removed and is still there, because the folder of the saved results, <run directory>/saved/sky130_tests_ase/tb_bandgap, cannot be written: make that folder writable, then press Delete again.

(`reh1` is the name the result was saved under.) On a 1366x768 screen the line is wrapped
inside the dialog and `Delete` and `Close` are in view.

Nothing of the result is removed (it was whole before this issue too: measured), and it is
still in the list. The cure was followed: the folder made writable, `Delete` again, `Deleted 1
saved result.` A delete that fails on the way (one file of several cannot be removed) says
`Delete failed: <name> could not be removed whole and some of its files are gone (<the system's
words>): make the folder of that result and the files in it writable, then press Delete again.`
When that leaves the result off the list (its description went with the files that are gone;
a sub-folder that cannot be emptied does it on a real folder: row C4p), `Delete` again cannot
be pressed, so the sentence says what works, as printed:

    Delete failed: sixth could not be removed whole (error deleting "<folder>/zsub/x": permission denied). It is off the list now, and what is left of it is in <folder>: make that folder and what it holds writable and remove it by hand.

The cure was followed (the sub-folder made writable, the folder removed by hand): gone. A
delete that removed every file and failed on the folder itself says `Delete failed: the files
of <name> are gone and its empty folder, <folder>, could not be removed (…): remove that
folder by hand.` (reached in the suite through a stand-in for the tree delete). Of several results
asked, the ones that went are counted and the first that did not is named in the same line;
before, the count alone was said.

## Limits

- After the last run's files have gone (step 5 of the order above) a run can still fail to
  start: the deck's write failing for a reason the disk did not show beforehand (a full
  disk), the simulator's command line not composed, the simulator program not starting.
  The last run's results file, plot map, values and run state are then gone; the deck is
  this run's or the last run's, the log holds this run's header. (A simulator program that
  is not runnable is refused in step 1: measured, the results file stays.)
- A run refused in step 3 leaves this run's own preparation behind: the pre-deck start-up
  file ASE-L writes in the run directory is this run's, and models that built are built.
- The two things of step 2 are read off the disk (`file writable`); nothing is tried or
  written in the run directory.
- `Recreate` is refused at the session window's entry only (Open 6).

## Open (the user's to decide)

1. `Recreate` during a run names the results file (`… is running for <cell>_ase.raw`), as the
   refusal of `Run` does since issue 1389; the card says "a run of the session". The wording
   is yours.
2. Of several results asked in `Delete…`, the line now says both what went and what did not.
   Nobody asked for that; the alternative is the count alone, as before.
3. **A point of a campaign whose own folder cannot be written is refused** (section 3, its
   last part). Before this issue the point ran, the campaign read green, and the point's
   results file held one more run each time. Refused, the campaign ends `Status: Error` with
   that point failed and the reason in view. The alternative: ask the question at the
   session's `Run` and `Netlist and Run` only, and let a point run and add to its file as
   before.
4. `Netlist and Run` refused for a read-only deck no longer writes the netlist anew (it did,
   before it was refused). What that gains: a hand edit of the netlist survives a press that
   starts nothing. What it costs, measured by the second reader: an edit saved on the sheet,
   the deck read-only, `Netlist and Run` (refused), the deck made writable, then Simulation >
   `Run` instead of `Netlist and Run`: the run ends green with no line and simulates the
   circuit of before the edit (before this issue the refused press had already written the
   edited netlist). `Netlist and Run` pressed after the cure simulates the edited circuit.
   Whether `Run` should say that the netlist is older than the saved sheet is asked there.
5. This is the one place beside the session's `Run` where the sixth round's rule ("nothing
   that ran before is stopped") gives way: points 3 above and section 3.
6. **The netlist can still be written under a run at two other doors** (measured by the
   second reader, the same before and after this issue): a script's `ase::netlist`, and the
   schematic window's own netlist command when its netlist directory is the run directory
   (which an empty Setup > `Run Directory…` gives). The run under way is not reached: its
   deck holds the netlist's text and does not name the file. What changes is what the next
   `Run` and Netlist > `Display` read while the results on screen are the old netlist's.
   Refuse there too, or say it?
7. In a second session window the line `a simulation is running …` now goes when that run
   ends (section 1). The window is told only by a run that a session window started; a run
   started by a script ends without telling it, and the line then stays until that window's
   next entry that works.
