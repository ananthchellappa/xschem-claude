# 2014 — ASE-L: the Simulation Log window's last line names the door that ended the run

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=3`

Item R of the ninth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`simulation-log-window-and-log-file-end-with-different-lines-after-stop-it-and-close`, option
`repair`; found while the look steps of the eighth round were rehearsed). Receipt:
`doc/claude/left_1915_batch/receipts/R9-R-fix.md`. Suite:
`tests/headless/test_ase_log_last_line_names_the_door_2014.tcl`.

## What a designer did and saw

A run under way, File > `Quit Xschem`, `Stop it and close` in the box `A simulation is
running`, then `Cancel` at the question about the edited sheet, so that xschem stays open. The
Simulation Log window's last line read

> === stopped: this run was ended with Simulation > Stop ===

though the run was ended by the Quit's box: the box stops a run through the same proc as
Simulation > `Stop`, and the line was written for that entry alone. The run's log file ends
`=== stopped after 3.65 s ===` (the seconds of that run).

## What it does now

The window's last line names the door that was used:

> === stopped: this run was ended with Simulation > Stop ===
>
> === stopped: this run was ended with Stop it and close, at File > Quit Xschem ===
>
> === stopped: this run was ended with Stop it and close, at the close button ===

Measured at the user's start line (`tb_bandgap`, 1366x768, the look card's steps: Netlist and
Run, File > `Quit Xschem`, `Stop it and close`, `Cancel` at `Ask Save`): the window reads
`Status: Stopped`, the Simulation Log window's last line is the second of the three above, and
the log file ends `=== stopped after 3.61 s ===`.

Every way a run ends, as measured by the suite's rows:

| how the run ended | Simulation Log window, last line | log file, last line | status |
|---|---|---|---|
| Simulation > `Stop` | `… ended with Simulation > Stop ===` | `=== stopped after T s ===` | `Stopped` |
| `Stop it and close` at File > `Quit Xschem` | `… Stop it and close, at File > Quit Xschem ===` | `=== stopped after T s ===` | `Stopped` |
| `Stop it and close` at the main window's close button | `… Stop it and close, at the close button ===` | `=== stopped after T s ===` | `Stopped` |
| the simulator's own end | no `stopped` line | `=== exit 0 after T s ===` | `Ready` |
| the simulator killed from outside xschem | no `stopped` line | `=== exit N after T s ===` | `Error` |

The two new lines are kept shorter than the Simulation Log window is wide (its text is not
wrapped, so a longer line would run off the right edge): the suite's rows read the line in
view to its last character.

The door that named the run first is kept: a run that Simulation > `Stop` is already ending
is not renamed when the box of a Quit is answered a moment later. A run that had ended well
before the stop reached it is a finished run, and one that had failed by itself is a failed
one, as before (issue 1964).

## Limits

- The log FILE's last line is as it was, `=== stopped after T s ===`: it says that the run
  was stopped and after how long, and names no door. A log file written before this issue
  reads the same, and so does everything that reads the file's last line.
- `the close button` in the third line is the main window's (the schematic window's); the
  line has no room for more.
- The Simulation Log window of a run that ended by itself, failed or was killed from outside
  shows no closing line of its own (the file's `=== exit N after T s ===` is not in the
  window); as before.
- A campaign's point and a point that is run again are not this issue's: their stop is the
  campaign's.

## Open

1. Whether the log file's last line should name the door too. It was left alone because the
   saved results, the failure sentence and the campaign's table read that line.
2. Whether the window should show the file's closing line (`=== exit N after T s ===`) for a
   run that was not stopped, so that the two always end alike.
3. The words of the third line, `at the close button`: a longer name (the main window's close
   button) needs the line wrapped, as the notices in that window are.
