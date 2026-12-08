# 1964 — A run stopped by hand reads stopped; xschem ends the simulator of a running point when it ends

**STAMP:** `v1 claim=fixed tree=ec5d5d852 stamped=2026-12-07 fix=taken open=7`

Two cards of the decision page of the batch `doc/claude/left_1915_batch/`, answered by the user on
the evening of 2026-12-07 and built in its seventh round (a first cut, and a second pass after the
second reader, `/home/analog/gbs15/driver/verify7_C.md`): `single-run-stopped-reads-error`
(option `stopped`: "A run you stopped reads stopped, as a campaign's point now does. No red
`Error`, no "first error line", and the log's last line says `stopped`.") and
`simulator-left-running-when-xschem-ends` (option `end`: "xschem ends the simulator of a running
point when it ends itself. Where it still can: not after a hard kill."). They close Open 15, 6
(for a single run) and 11 of issue 1946. Receipt:
`doc/claude/left_1915_batch/receipts/R7-C-fix.md`. Suite:
`tests/headless/test_ase_stopped_run_and_exit_1964.tcl` (registered, both arms).

## Part 1. A single run stopped with Simulation > `Stop`

**What a designer did and saw.** `Netlist and Run`, then Simulation > `Stop` while the simulator
ran. The session window read `Status: Error` on red with no sentence; the run's log closed
`=== exit 1 after … s ===`; the Command window quoted `ase: the simulator's first error line: …`
of the simulator that had just been ended and then `ase: simulation finished (exit 1), log: …`.
After a restart of xschem that log read as a failed run's.

**What it does now.**

- The session window reads `Status: Stopped` on the panel's own colour (the colour of a window
  in which nothing has run), with no line over the status bar.
- The Simulation Log's last line is
  `=== stopped: this run was ended with Simulation > Stop ===`.
- The log file on disk closes `=== stopped after … s ===`, as a stopped point of a campaign does
  since issue 1946; its two readers (`ase::run_failed`, `ase::saved_log_exit`) find no exit code
  in it, so after a restart it does not read as a failed run's.
- The Command window says what the stop cost, as before (for ngspice
  `ase: simulation stopped — nothing of this run was written.`), and then
  `ase: simulation stopped, log: …`. No "first error line" is quoted and nothing says the run
  failed.
- Nothing is plotted from the partial result and the Outputs are as after a Stop before.
- `Stop` a second time says `ase: no simulation running for this session` and the window goes
  on reading `Status: Stopped`.
- **`Stop` pressed in a second session window of the same cell** (it ends the run through the
  lock of the results file): the window that STARTED the run reads `Status: Stopped` and the
  Command window says stopped, as above. The first cut left that window on `Status: Error` on red
  with `ase: simulation failed (exit 1)` over a log that closed `stopped`. The window whose
  `Stop` was pressed keeps its own word (it started nothing).
- A run that ends well just as it is stopped (exit code 0) is a finished run: `Status: Ready`.
- **What the simulator's own end says decides.** A run that had ALREADY failed when `Stop` was
  pressed stays failed, also when xschem had not read its end yet: `Status: Error` on red, its
  log keeps the exit code and the first error line is quoted. (The first cut read such a run as
  stopped.) The `Stop` itself has by then said what a stop costs; that sentence is not taken back.

**How.** `ase::ui::do_stop` names the run it is about to end (`ase::run_stop_mark`, by the run's
own log and start stamp). `execute_fileevent` hands on whether the process ended by itself or was
ended (`execute(ownexit,last)`). `ase::run_done` asks once when that run's end arrives
(`ase::run_stop_take`), writes the footer and the lines of a stopped run only when the process
did not end by itself, and notes the outcome for the window that started the run
(`ase::last_run_end`); `ase::ui::run_finished` reads it there and sets the status `stopped`
(`ase::ui::set_status`).

## Part 2. xschem ends while a point of a campaign is being simulated

**What happened.** By a road that asks nothing (a script's `xschem exit closewindow force`, a
script's `exit`, `kill <pid>`, a hang-up when the terminal is closed), xschem ended and the
point's simulator went on running with nobody waiting for it. The close button and File > `Quit
Xschem` ask since issue 1946 and their `Stop it and close` left nothing behind.

**Which ends are covered now.**

| how xschem ends | the point's simulator | the point's log | the campaign's index |
|---|---|---|---|
| `xschem exit … force`, Tcl's `exit`, Quit (every orderly end) | ended, as `Stop` ends it | closes `=== stopped after … s ===` | names the point in `# stopped while it ran (shown as not run): …`, `-` in its row |
| `kill <pid>` | ended | keeps its header only | `-` in the point's row, no line that names it |
| a hang-up (`kill -HUP <pid>`, the terminal xschem was started from is closed) | ended | as after `kill <pid>` | as after `kill <pid>` |
| a crash of xschem (the same road in the code as `kill <pid>`; not measured) | ended | as after `kill <pid>` | as after `kill <pid>` |
| `kill -9 <pid>` | left, as before: nothing can be done | | |
| other signals xschem does not catch (SIGQUIT), a lost X connection | not covered, not measured | | |

`xschem exit` does not wait for anything: it ends at once. The points that had ended keep their
rows in every case.

**Nothing is signalled that xschem did not start.** At a signal xschem cannot run its own
scripts, so it keeps a short list of the process ids of the point's simulator. The first cut
emptied that list only when the campaign's wait came back; the second reader showed that a number
could stay on it after its simulator had gone (as long as a dialog was left up over the
campaign), and that `kill <pid>` of xschem then killed an unrelated process that had been given
the same number. Now:

- a number leaves the list at the moment the simulator's end is read, before xschem collects the
  ended process (`execute_fileevent`, `exit_kill_forget`); the orderly end empties the list;
- before any signal xschem asks the system whether that number is still a process of its own that
  has not ended and has not been collected (`waitpid` with `WNOHANG`, answer 0). A number that
  belongs to a process xschem did not start cannot give that answer, and neither can a number
  xschem has already collected. Only on that answer is the process ended. Both calls are among
  those a signal handler may make (`exit_kill_now()` in `src/main.c`).

**An ordinary run (no campaign) is not part of this.** It is not on the list and nothing of
this issue signals it (row L0). What becomes of it when xschem ends is as it was before, and it
is not "left to finish": measured by the second reader with the real simulator in the user's
form on both codes, the simulator is gone within the same second as xschem, there is no results
file, and its log has no closing line. See Open 3.

**How.** `xwin_exit()` (`src/xinit.c`), which every orderly end passes, asks
`ase::campaign_end_at_exit`. `ase::campaign_live_point` puts the point's run on the list
(`exit_kill_add` in `src/xschem.tcl`, which tells the engine with `xschem set exit_kill_pids`);
`sig_handler()` and `hup_handler()` (`src/main.c`) call `exit_kill_now()`.

## Rows

`tests/headless/test_ase_stopped_run_and_exit_1964.tcl`. P1 to P5 (both arms): the stopped run's
log and what the Command window is told; nothing in memory (as after a restart); a run that had
failed before the Stop, its end read (P3) and not yet read (P5); a run that ends well as it is
stopped. L0, L1 (both arms): the list is empty during an ordinary run; it holds the point's
simulator while the point runs and is empty once that simulator's end has been read, with a wait
still open above the campaign's. X1 to X6 (both arms; a second xschem without a display): ended
by `xschem exit closewindow force`, by `exit`, by `kill <pid>`, by a hang-up during the second of
three points; a process that xschem did not start, its number put on the list, survives `kill
<pid>` of xschem (X6). W1 to W4 (a display): the session window after Simulation > `Stop`, a
second `Stop`, the next run and a failed run, `Stop` pressed in a second session window. Seen red
on the code before the change: P1, P1b, P2, P4, X1, X1b, X2, X2b, X3, W1, W1b, W2; seen red on
the first cut: P5, L1, X5, X6, W4 (the receipt says how).

## Limits

- A run stopped by other means than Simulation > `Stop` (the process list, a `kill` from a
  shell) reads failed, as before.
- A POINT of a campaign that fails by itself just as the form's `Stop` reaches it still reads
  stopped (issue 1946's reading; not changed here, the index and the form count it as stopped
  too). Read in the code, not measured.
- A script that stops a failed run in that same moment and has no session window: the session's
  own stopped mark stays set until its next run (`ase::run_failed` answers nothing for it); the
  log and the Command window say failed. Read in the code, not measured.
- The simulator is ended by its own process ids, as `Stop` does; a simulator that starts
  processes of its own which do not end with it is not followed.
- With the real simulator: a run stopped from the session window's menu was driven by the second
  reader in the user's form at 1920x1080 and reads as Part 1 says; `kill <pid>` during a real
  point too. The hang-up, the second session window and the run that had already failed were
  measured with a stand-in simulator only.

## Open (the user's to decide)

1. The word and the colour: `Status: Stopped` on the panel's own colour. The alternatives: a
   colour of its own for a stopped run, or `Status: Ready` as a stopped campaign reads.
2. The Simulation Log's closing line
   (`=== stopped: this run was ended with Simulation > Stop ===`). The alternative: no line in the
   window, the file's footer alone.
3. An ordinary run that is under way when xschem ends is ended within the second, with no
   results, no closing line in its log and nothing on screen (older; Part 2). The alternatives:
   end it cleanly and say so in its log; ask at the close button and at Quit as for a campaign;
   or keep it running for real (its output would have to go somewhere that outlives xschem).
4. After `kill <pid>` or a hang-up the point's log and the index say nothing of the stop (the
   simulator is ended, the files are as after a hard kill; Campaign Results then counts no
   stopped point after a restart). The alternative needs xschem to do file work inside a signal,
   which is not safe.
5. After `kill <pid>` while a point is being run AGAIN (`Re-run Point`), the index keeps that
   point's old row (exit code `0`) and names a results file that is gone: the run removes the
   file before it starts, and nothing rewrites the row at a signal (the orderly end does: `-`).
   Older for the real simulator. The alternative: write that row as `-` when the point is
   started again, before its simulator runs.
6. The Outputs after a stopped single run read as they did after a Stop before this change;
   whether they should name the stop is not settled by the card.
7. The window whose `Stop` ended another window's run keeps `Status: Ready`. The alternative:
   every session window of that cell reads `Stopped`.
