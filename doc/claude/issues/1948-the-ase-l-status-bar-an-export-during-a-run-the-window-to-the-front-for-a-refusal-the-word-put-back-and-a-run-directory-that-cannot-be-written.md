# 1948 — ASE-L status bar: an entry asked during a run says so there, the window comes to the front for a refusal, an entry that works puts back what the bar showed, and a write into the run directory that fails is said with its cure

**STAMP:** `v1 claim=fixed tree=0104ce013 stamped=2026-12-07 fix=taken open=9`

Four cards of the decision page of the batch `doc/claude/left_1915_batch/`, answered by the
user on the morning of 2026-12-07 and built in its sixth round (item R: a first cut, and a
second and a third pass after the second reader, `/home/analog/gbs15/driver/verify6_R.md`). They settle
the Limits entry "Export asked during a run" and Open 6, 10 and 11 of issue 1940; what that
issue settled otherwise holds. Receipt: `doc/claude/left_1915_batch/receipts/R6-R-fix.md`.
Suite: `tests/headless/test_ase_status_bar_says_it_1948.tcl`.

## What a user did and saw

1. **Tools > Export for Optimizer… while a simulation of the session runs.** No folder
   dialog, nothing written, and the ASE-L window as it was. The reason was in the Command
   window alone. The same for Netlist and Run and Run pressed in the ASE-L window.
2. **A failed Export right after Session > Load State, on a 1366x768 screen.** The export
   first reaches the design, which brings the schematic window forward; that window then
   stood over the ASE-L window and over the line with the failure.
3. **A run that failed (`Status: Error`, red), then an entry that was refused and then
   worked.** Session > Design Window with the design not in the libraries (its sentence),
   the design put back, Simulation > Netlist > Display: the sentence went and the bar read
   the resting `Status: Ready`. The failed run's word was gone. The same after a Recreate
   that was refused and then worked; after a run that ended well the green went. And with
   the sentence of a Tran row refused at the run's door standing (issue 1941), a Display
   that worked took that sentence down and wrote `Ready`, though the row was still wrong.
4. **Simulation > Netlist > Recreate with a run directory that cannot be written.**
   `Status: Error` and the line `error deleting "<run directory>/tb_bandgap.spice":
   permission denied`: a system error, with no `ase:` in front and nothing to do named.
   Beside it: `can't create directory "…": permission denied` (a run directory that is not
   there, under a read-only folder; from Netlist > Display it came as an error box),
   `can't create directory "…": file already exists` (the run directory is a file), and
   `couldn't open "…/tb_bandgap_ase.spice": permission denied` (a read-only deck).

## What it does now

- **An entry of the session window asked during a run** (Export for Optimizer, Netlist
  and Run, Run; `ase::ui::busy_said`) says, on the line over the status bar, `ase: a
  simulation is already running for tb_bandgap_ase.raw; stop it first (Simulation >
  Stop)`. The status word is left as it is found: `Status: Running` in its colour. The
  sentence is in the Command window too, as before. When the run ends the sentence goes
  and the bar reads the run's own end (`Ready` in green, or `Error` in red for a run that
  failed). Nothing is asked for and nothing is written.
- **The session window comes to the front when it says a refusal** (`ase::ui::status_front`,
  called by `ase::ui::door_refused` and `ase::ui::kept_refusal`). Only the window moves:
  the keyboard stays where it is. The session's own forms and boxes that stood over it
  (the Campaign form with its `Stop`, a form being typed in, Campaign Results) are put
  over it again in the order they had; its Simulation Log window is not brought along.
  Nothing moves for a change of the status alone (a run that starts or ends), for the
  notice of a netlist written without its device OP cards, for an entry that works, while
  a box of another window that asks something holds the pointer and the keys, or when no
  other window stands over the session window.
- **An entry of issue 1933 that works takes down its own sentence and puts back what the
  bar showed** when that sentence went up: the word, its colour and the line
  (`ase::ui::door_note`, `ase::ui::door_back`, called by `ase::ui::door_done`). So the red
  `Status: Error` of a run that failed comes back, the green `Status: Ready` of one that
  ended well, `Running` during a run; and the line that stood: the sentence of a row the
  run's door refused, of a campaign that is busy, of a Find that failed, the notice of a
  netlist without its cards. A sentence that is not the entry's own is left with its
  word: a Display that works under the Tran row's sentence changes nothing. These are
  Session > Design Window (which now takes its own sentence down when it works),
  Netlist > Recreate and Display, Netlist and Run, Run, Run Campaign, the highlight of
  the convergence aid, and the step into the design every one of them makes. A run that
  starts or ends while the sentence stands takes it down and writes its own word.
  **Nothing comes back whose cause is gone:** a lift gives back the line that stood under
  its sentence only if the one who put that line up would still say it now
  (`ase::ui::line_stands`). A Tran row cured while a Display's refusal stood over its
  sentence does not get that sentence back when Recreate then works; a Find that has
  answered, an Export that has written, a netlist that is there are not said again.
  Session > Load State and Session > Revert ask the Tran row's sentence of its cause
  again, so it goes when the state now shown has a good row.
- **A write into the run directory that fails is said with its cure**, in place of the
  system's error, where the write is made (`ase::rundir_write_why`; nothing is tried in
  advance, so what worked before works as it did). As the product prints them:
  - `ase: the run directory /tmp/…/run cannot be written: make it writable, or set another
    in Setup > Run Directory…`
  - `ase: the run directory <S>/gpar/sub is not there and cannot be made, because <S>/gpar
    cannot be written: make that folder writable, or set another in Setup > Run Directory…`
  - `ase: the run directory <S>/afile is a file and not a folder: remove or rename that
    file, or set another in Setup > Run Directory…`
  - `ase: /tmp/…/run/tb_bandgap_ase.spice cannot be written, the file is read-only: make
    it writable or delete it, or set another in Setup > Run Directory…`

  | run directory | entry | it said | it says now |
  |---|---|---|---|
  | read-only, the last run's files writable | Run | ran, green `Ready` | runs, as before |
  | | Recreate, Netlist and Run, Run Campaign | `error deleting "…/bench.spice": permission denied` | the first sentence |
  | read-only and empty | Recreate, Netlist and Run | `ase: netlist not produced: …` | the first sentence |
  | | Run | `ase: no netlist artifact: … (run … Recreate first)` | the same |
  | not there, under a read-only folder | Recreate, Netlist and Run, Run | `can't create directory …: permission denied` | the second sentence |
  | | Display | the same, as an error box, status untouched | the second sentence, `Status: Error` |
  | a file, or under a file | Recreate, Netlist and Run, Run, Display | `can't create directory …: file already exists` | the third sentence |
  | writable, the deck read-only | Run, Netlist and Run | `couldn't open "…/bench_ase.spice": permission denied` | the fourth sentence |
  | | Recreate | replaced the netlist | replaces it, as before |
  | a blank in its path, read-only | Recreate / Run | `error deleting …` / ran | the first sentence, the path whole / runs |

  Recreate says it over the status bar and in the Command window, as it said the error.
  Netlist and Run, Run and Run Campaign said theirs in the Command window alone and now
  say it over the status bar too (Run Campaign also in its form's note; `Re-run Point`
  also on the line above the table of Campaign Results). Export for Optimizer writes into
  its own folder and Display reads: with a read-only run directory both work as before.
  Each cure was followed: the directory (or the folder over it, or the deck) made
  writable, the file removed, the deck deleted, another directory typed in Setup > Run
  Directory… and OK; the entry pressed again does its work and the sentence goes.

## Rows

`tests/headless/test_ase_status_bar_says_it_1948.tcl`, registered for both arms. D0 to D6
ask the core and run with no display; E (the entries of the window, every cure, an
unsaved edit left alone, what ran before still runs), T (what the bar reads after an
entry that works, and that nothing comes back whose cause is gone), X (entries asked during a run, and during a campaign) and F (the
window among the others, the keyboard, the Campaign form, a box that asks, two sessions,
the Simulation Log) read the session window on a display. How each was seen red is in
the receipt. Rows B3 and X4 of `test_ase_campaign_form_follows_1940` asserted the resting
`Ready` that card 3 changes and now assert the word put back. The proc `x_state` of
`test_ase_find_var_1909` puts the main window on top before its picture: a Find that
fails is a refusal, and the session window then stood in the picture.

## Limits

- **The word is left as found.** An entry asked during a run over which another refusal
  already stands (Run Campaign refused during the run: `Status: Error`) says its sentence
  and leaves that `Error`; it does not write `Running`.
- The window's place was measured on Xvfb with openbox at 1920x1080 and 1366x768 (the
  user's start line, a copy of their settings). The user's Windows X server was not
  measured: whether it honours a raise with no change of the keyboard is for a look.
- A failure the disk does not explain (a full disk, a directory the account cannot write
  for another reason than its permissions) is passed on as the system raised it.
- A row refused at the run's door (issue 1941) keeps its sentence until the row is cured
  in Analyses > Choose…, a state with a good row is loaded or reverted to, or a run
  starts. A row made good by a script that writes the state keeps it until then.
- **A Run or a Netlist and Run refused for a read-only deck has already deleted the last
  run's results.** The results file, the plot map, the file of effective values and the
  run state of the last run are gone by the time the deck is found read-only (older, the
  same before this issue). The sentence names the deck's cure and does not say so.
- `Create device OP .save file` (the schematic window's Simulation > Graphs menu) writes
  into xschem's own netlist directory and is not an entry of the session window: unchanged.
- Older, not changed: Run Campaign, `Re-run Point` and Session > Design Window refused
  DURING a run write `Status: Error` over the run under way.

## Open (the user's to decide)

1. **The session window comes forward after the run key pressed on the sheet is
   refused.** Its sentence goes up in the session window, which then stands over the sheet
   (54 % of it at 1366x768 in the user's form; the keyboard stays on the sheet, the
   Simulation Log no longer comes with it). The other way: only for a press made in the
   session window.
2. **The session window can come over another program's window**: when an xschem window
   stood above the session window, the raise puts the session window on top of everything.
   With only the other program's window over it, nothing moves.
3. **During a campaign at 1366x768 the session window's sentence stays under the Campaign
   form**, which is put over the session window again so that `Stop` stays in view. The
   other ways: say it in the form's note too, or place the form.
4. **The run key on the sheet during a plain run says its refusal in the Command window
   alone** (which comes forward, issue 1389), not over the status bar; Netlist and Run
   pressed in the session window says it in both.
5. **An entry asked during a run still brings the Command window forward too** (issue
   1389; that older step can take the keyboard), and the session window is then put over
   it. The other way: the session window alone.
6. **Run Campaign says every netlist failure over the status bar and in its form's
   note**, not only this one (it was the Command window alone with `Status: Error`).
7. **An iconified session window stays iconified** when a refusal is said in it.
8. **Older, kept: Run in a read-only run directory whose last run's files are writable
   runs, and its results are appended to the old results file** (it cannot be deleted
   there; the Command window says `the enabled rows predict 2 plot(s) and this run
   recorded 4`). The other way: refuse that Run with the sentence.
9. **Older, kept: a run refused for a read-only deck has deleted the last run's results**
   (see Limits). The ways: refuse before anything is deleted, or say in the sentence what
   was deleted.
