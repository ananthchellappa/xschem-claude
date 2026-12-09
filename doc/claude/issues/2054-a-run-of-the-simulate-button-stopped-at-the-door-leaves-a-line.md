# 2054 — A run of the Simulate button that `Stop it and close` ended leaves one line that names the door

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=2`

Item J of the tenth round of the batch `doc/claude/left_1915_batch/`: the card
`simulate-button-run-stopped-at-the-close-button-leaves-no-line-anywhere` of the batch's
decision page, answered by the user on 2026-12-08 with `line` (found at the rehearsal of the
ninth round's look cards, where issues 1998 and 2014 meet; issue 2014, Limits). The receipt is
`doc/claude/left_1915_batch/receipts/R10-J-fix.md`; probes, logs and the runs in the user's form
are in `/home/analog/gbs15/R10/J/`.

## What a user did and saw

A run started with the `Simulate` button of the schematic window, then the close button of
that window while the run went on: the box `A simulation is running`, `Stop it and close`. The
run was stopped at once and the next question came (`Save State?` for an unsaved ASE-L
session). `Cancel` there left xschem open with the run already stopped, the `Simulate` button
red, and no word anywhere of what had stopped it: nothing in the Command window, nothing in
the action log. A run of ASE-L stopped the same way has the door in the last line of its
Simulation Log window (issue 2014).

Why: `ase::ui::runquit_answer` stopped a run of the button with the button's own signal and
said nothing; such a run has no log window to write to.

## What it does now

A run of the Simulate button that `Stop it and close` ended gets one line in the Command
window, and with it in the action log, in the words of the Simulation Log's line, with the
sheet's name:

`Simulation of “tb_bandgap” (started with the Simulate button) stopped: this run was ended with Stop it and close, at the close button.`

At File > `Quit Xschem` the line ends `..., at File > Quit Xschem.` It is said when the stopped
run has ended and before the door goes on with its questions, so it is there whatever they
are answered: after `Cancel` at `Ask Save`, after `Cancel` at `Save State?`, and in the action
log's file when xschem ends.

Measured at the user's start line (`tb_bandgap`, ASE-L open with unsaved changes, one device
deleted, a stand-in simulator behind the Simulate button that prints a line five times a
second), at 1366x768 and at 1920x1080: the close button, `Stop it and close`, `No` at `Ask
Save`, `Cancel` at `Save State?`: xschem stays open, the Simulate button is red, the Command
window's last line is the line above, and the action log's file holds it once, as
`#= Simulation of “tb_bandgap” ...`.

`Let it finish` says nothing, and neither does a second press of the Simulate button itself:
the line is for a run the box stopped.

Procs: `ase::ui::runquit_answer`, `ase::ui::runquit_close_when_ended`, and the new
`ase::ui::lbl_button_run_stopped`, `ase::ui::runquit_say_stopped` (src/ase_window.tcl). Suite:
`tests/headless/test_simulate_stop_line_2054.tcl` (both arms; the box on a display; its row L2
reads the action log's file and runs with `tests/headless/run_suites.sh --logdir`).

## Limits

- The line is said for a run that has ENDED after the stop. A simulator that does not end on
  the signal within the 8 seconds the door waits (issue 1998, Limits) gets no line.
- A run that ended well by itself in the instant before the signal reached it (exit code 0)
  was not stopped and gets no line. A simulator that takes the signal and still ends with
  exit code 0 gets none either.
- A run whose tab was closed while it ran is named without a sheet (`A simulation started
  with the Simulate button stopped: ...`).
- When the Command window is not on the screen the line's short form goes to the schematic
  window's status line, as every notice does; the action log has it whole.
- A run in a terminal window is not asked about and not stopped (issue 1998), so it has no
  line.

## Open (the user's to decide)

1. The words that name the run (`Simulation of “<sheet>” (started with the Simulate
   button)`), taken from the box that asked.
2. Whether `Let it finish` should leave a line too (the card's answer names the stopped run
   only).
