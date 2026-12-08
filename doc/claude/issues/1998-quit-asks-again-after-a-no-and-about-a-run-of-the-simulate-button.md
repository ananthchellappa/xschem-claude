# 1998 — Quit asks again about a sheet that changed after its No, and asks about a run of the Simulate button

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=6`

Item C of the ninth round of the batch `doc/claude/left_1915_batch/`: two cards of the batch's
decision page, answered by the user on the morning of 2026-12-08:
`edit-made-after-a-no-at-quit-is-dropped-unasked` (`ask`; issue 1978, Limits) and
`run-from-the-editors-simulate-button-is-cut-at-quit-unasked` (`ask`; issue 1979, Limits and
Open 1). The receipt is `doc/claude/left_1915_batch/receipts/R9-C-fix.md`; probes, logs and the
runs in the user's form are in `/home/analog/gbs15/R9/C/`.

## 1. A sheet that changed after its No

### What a user did and saw

File > `Quit Xschem` with the bench edited and an ASE-L session unsaved: `No` at the question
about the bench, `Yes` at `Save State?`. The form `Save State` that then comes up leaves the
editor free; a device deleted on the bench under that form, then `OK` in the form: xschem
ended and the second edit went with the `No`, with no question.

Why: `quit_ask_all` looks again after its last question, but an answer `No` stood for as long
as the same sheet was in the window (`hierarchy_answer_stands`); nothing told that the sheet
had changed since.

### What it does now

Beside each `No` Quit notes what the sheet is at that moment, and when it looks again after
the last question a sheet whose note no longer fits is asked about a second time, with the
same box `Ask Save`:

`Schematic "tb_bandgap.sch" has changed since you answered No for it.`

`Save changes before quitting?`

`Yes` saves the sheet with all its edits, `No` drops them, `Cancel` ends the Quit with all as
it was. A sheet that was not edited, in a window that stayed on its level, is asked about
once, as before. It holds for a tab that is not in front (it comes to the front for its
second question), inside a block (only the sheet that changed is asked about again, not the
one above it), with the autosave on or off, and at the close button of the last window
(issue 1997).

Two more sheets are asked about a second time, with the sentence of the first question
(`Schematic "bench.sch" has unsaved changes.`), because Quit cannot tell that nothing was
edited:

- a sheet whose window went down or up a level while a question was up (a look into a block
  and back): the way back up loads the sheet again. A sheet above that was edited on such a
  way is told to have changed;
- a sheet in a tab that was closed and opened again on the same file while a question was
  up: the earlier `No` was the closed tab's, and the new tab's edit is asked about.

The note: the number the engine gave the tab or window when it was made, and, for the sheet
it shows, its own count of its edits and its undo position (`xschem get edit_marks`): an
edit, an Undo or a Redo changes it; a selection or a zoom does not. For a sheet above the one
on screen, whose edits are in the autosave file the window left on its way down: what that
file holds, and the file as it is on the disk. The sentence that a sheet changed is said
only where that is known: the count moved and no window changed level since the `No`
(`xschem get level_moves`), or what the autosave file of a sheet above holds is not what it
held.

Procs: `hierarchy_answer_stands`, `hierarchy_edit_mark`, `hierarchy_ask`,
`hierarchy_ask_head`, `hierarchy_level_moves`, `quit_ask_all` (src/xschem.tcl); the getters
`edit_marks` and `level_moves` of `xschem get` (src/scheduler.c); the count of level changes
is raised in `descend_schematic()` and `go_back()` (src/actions.c) and `descend_symbol()`
(src/save.c). Rows M and N of `tests/headless/test_quit_asks_again_1998.tcl`.

## 2. A run started with the editor's own Simulate button

### What a user did and saw

A simulation started with the Simulate button of the editor (no ASE-L), in the background,
and File > `Quit Xschem` while it ran: xschem ended at once and nothing was asked. Measured
with a stand-in simulator: one that prints on its standard output is cut at its next line
and does not reach its end; one that prints nothing runs on by itself to its end.

Why: the box `A simulation is running` listed runs of ASE-L only
(`ase::ui::runs_under_way`).

### What it does now

File > `Quit Xschem` and the close button of the last window put up the same box:

`A simulation is running: “tb_bandgap” (started with the Simulate button).`

`Let it finish: nothing is closed and the simulation goes on. Quit again when it has ended;
xschem does not end by itself.`

`Stop it and close: the simulation is stopped first, as a second press of the Simulate button
stops it: it writes no more results. Then the quit goes on: it asks about unsaved changes as
at any other time, and xschem ends.`

At the close button the sentences end `Close again when it has ended; nothing closes by
itself.` and `Then the window closes as it does at any other time.` `Let it finish` (also
Escape, Return and the box's own close button) leaves xschem and the run. `Stop it and close`
ends the simulator as a second press of the Simulate button does, waits until it has ended
(8 seconds at most) and goes on with the other questions. With several runs the box counts
them and names each sheet; a run of ASE-L and a run of the button are asked about in one box.

What is stopped is this xschem's own process: the run is found by the number the Simulate
button gave it, which the window holds until the run has ended, and the signal goes to the
process of that run's open pipe, a child of this xschem.

A run that is STARTED WHILE A QUESTION OF THE QUIT IS UP (the form `Save State` leaves the
editor free, and the Simulate button can be pressed under it) is asked about too: when the
last question is answered the box comes up before anything is closed or dropped, and xschem
stays. It used to end there, with the run cut. The same second look is taken for a campaign.
The agreement given with `Stop it and close` is for the runs that button stopped: a run
started after it, under a question of the door it pressed again, brings the box once more.

A RUN IN A TERMINAL WINDOW (a simulator command that starts with the `terminal` setting, as
the shipped `Ngspice interactive` does) is NOT asked about: the terminal and the simulator in
it go on when xschem has ended, as they always did. A RUN IN THE BACKGROUND is asked about,
whether or not it prints: xschem cannot tell beforehand.

Procs: `simulate_runs_under_way`, `run_close_ask`, `quit_xschem` (src/xschem.tcl);
`ase::ui::runs_under_way`, `ase::ui::lbl_runquit_text`, `ase::ui::runquit_ask`,
`ase::ui::runquit_answer`, `ase::ui::campquit_ask`, `ase::ui::campquit_answer`
(src/ase_window.tcl). Rows R of `tests/headless/test_quit_asks_again_1998.tcl`.

## Limits

- An ASE-L session answered `No` at `Save State?` and changed afterwards is not asked about a
  second time (the card left sessions out).
- The note of the sheet on screen is the window's count: an edit that is undone again still
  counts as a change, and the sheet is asked about a second time.
- The count of level changes is one for all windows. After any window went down or up a
  level, the sheet on screen of every window that is asked about a second time gets the plain
  sentence (`... has unsaved changes.`), also one that was edited meanwhile.
- A sheet ABOVE the one on screen is told by its autosave file. When another xschem that
  edits the same cell writes that file between the `No` and the second look, the sheet is
  asked about a second time and the box says it changed: true of the file, not of this
  window's edits.
- The autosave file of a sheet above that can no longer be opened (its rights were taken
  away after the `No`): what it holds is not known, so the sheet is asked about a second
  time, with the plain sentence.
- The autosave file of a sheet above that another xschem's save removes, or that comes back,
  between the `No` and the second look (issue 1999: such a sheet is asked about while this
  window holds its bytes): asked about a second time, with the plain sentence.
- The agreement given with `Stop it and close` in the box `A campaign is running` is for the
  campaign that button stopped, as it is for runs. A campaign that the Campaign form or a
  script starts under a question of the Quit holds that Quit in its own wait until it has
  ended (read in the code, not driven): the second look then finds nothing under way, and
  xschem goes on to close when that campaign has ended.
- A second run started in a window whose first run still goes on (only `xschem simulate`
  typed or run by a script does it; the button stops the first): the window holds the second
  run's number, and the first is neither asked about nor stopped.
- A run that `Stop it and close` stopped and that has not ended when the 8 seconds are over
  is not asked about a second time by the door that button presses again.
- A background run that prints nothing would have run on to its end after xschem; it is
  asked about all the same, and `Let it finish` keeps xschem open.
- `Stop it and close` sends the signal a second press of the Simulate button sends. A
  simulator that does not end on it runs on, and after 8 seconds the close goes on. A
  simulator command that is a pipeline of several programs is not stopped by it (nor by the
  button).
- A simulator set to report at its end (the `Status` tick of Simulation > `Configure
  simulators and tools`): the stop brings its report window `View data`, which reads
  `Failed: ...` and `child killed: software termination signal`; it goes with xschem, and
  stays when a later question is answered `Cancel`.
- A run started under a question of the Quit brings the box when the last question is
  answered; `Stop it and close` there presses the door again, and the sheets answered `No`
  are asked about again from the first question.
- A run whose tab was closed while it ran is asked about without a name (`A simulation is
  running.`).
- On this machine no terminal program is installed: the run in a terminal window was
  measured with a stand-in terminal that prints nothing.
- `xschem exit` typed or run by a script is not asked, as before; without a display nothing
  is asked.

## Open (the user's to decide)

1. The first sentence of the second question (`... has changed since you answered No for
   it.`).
2. A session answered `No` and changed afterwards: asked again, or left (Limits).
3. A run in a terminal window is not asked about. Asking about it too would take away
   leaving xschem with the terminal still running.
4. A background run that prints nothing is asked about (Limits). Not asking needs a way to
   tell such a run, which xschem does not have.
5. `Stop it and close` for a run of the button: the button's own signal and the bound of 8
   seconds.
6. The words that name a run of the button in the box (`“<sheet>” (started with the Simulate
   button)`).
