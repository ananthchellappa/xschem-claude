# 1979 — A simulation that is under way is asked about at File > Quit Xschem and at the close button

**STAMP:** `v1 claim=fixed tree=7d7b1da00 stamped=2026-12-07 fix=taken open=5`

Item Q of the eighth round of the batch `doc/claude/left_1915_batch/`: the card
`ordinary-run-ended-when-xschem-ends` of the batch's decision page (issue 1964, Open 3),
answered by the user late on 2026-12-07 with `ask`. The receipt is
`doc/claude/left_1915_batch/receipts/R8-Q-fix.md`; probes and logs are in
`/home/analog/gbs15/R8/Q/`.

## What a user did and saw

`Netlist and Run` in an ASE-L session, and while the simulator ran, File > `Quit Xschem` or
the close button of the main window: xschem ended, the simulator ended with it, the run
directory held no results, the run's log had no closing line, and nothing said so. Only a
campaign was asked about (issue 1946).

## What it does now

File > `Quit Xschem` (and Ctrl-q), and the main window's close button when it ends xschem,
first put up a box, `A simulation is running`, with two buttons. At File > `Quit Xschem` it
reads:

`A simulation is running: “bench” (ASE-L window 3).`

`Let it finish: nothing is closed and the simulation goes on. Quit again when it has ended;
xschem does not end by itself.`

`Stop it and close: the simulation is stopped first, as Simulation > Stop stops it: it writes
no more results and its log closes as stopped. Then the quit goes on: it asks about unsaved
changes as at any other time, and xschem ends.`

At the close button the two sentences end `Close again when it has ended; nothing closes by
itself.` and `Then the window closes as it does at any other time.`

- `Let it finish` (also Escape, Return and the box's own close button): the box goes, xschem
  stays open, the run goes on. It does not wait and close later: the box says so.
- `Stop it and close`: every run under way is stopped as Simulation > `Stop` stops it (the
  window reads `Status: Stopped`, the log's last line is `=== stopped after ... s ===`), the
  close waits until the run has ended, and then goes on with its other questions (issue 1978).
  A sheet that was edited while the box stood is asked about then: the box leaves the editor
  free, and the door is pressed again from its first question.

The box is not modal, as the campaign's: the run goes on behind it. It belongs to the main
window when that is showing, so it comes up with the session window minimized too. A run of
any session window is asked about, also one started by the run key on the design; with
several, the box says how many and names their session windows. While a campaign is under way
its own box asks. `xschem exit` typed or run by a script is not asked.

Procs: `run_close_ask`, `session_close_ask`, `quit_xschem` (src/xschem.tcl);
`ase::ui::runs_under_way`, `ase::ui::runquit_ask`, `ase::ui::runquit_answer`,
`ase::ui::runquit_close_when_ended`, `ase::ui::lbl_runquit_text` (src/ase_window.tcl). Suite:
`tests/headless/test_ase_run_asks_at_close_1979.tcl`.

## Limits

- Only runs of ASE-L are asked about. A simulation started with the editor's own Simulate
  button is cut with xschem as before, with nothing said.
- The close button asks only when it ends xschem. With another tab open it closes its tab and
  the run goes on.
- `Stop it and close` waits for the run's end for 8 seconds at most (the campaign's bound),
  then closes.

## Open (the user's to decide)

1. The editor's own Simulate button: asked about too, or left.
2. `Let it finish` leaves xschem open and closes nothing later. Closing by itself when the
   run has ended was not chosen and is not built.
3. The bound of 8 seconds for `Stop it and close`.
4. The words of the box.
5. A run whose session window was closed while it ran is asked about without a name.
