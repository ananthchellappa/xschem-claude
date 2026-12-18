# R15-H: a long transient that fails after a checkpoint is a failed run, on every ngspice (issue 2353)

Builder of item H, twelfth round, fourth batch. Copy `/home/analog/g15h` (a linked worktree at `735776e18`),
nothing committed. Started 08:46:25 by `date` on 18 December 2026. A hold stood from about 08:55 to 09:54; my
first start waited 3600 s at the guard (its own line in `runs/b1.verdict`). The times below are by `date`.
Everything measured is in `/home/analog/gbs15/R15/H/p1/` (named `p1/` below).

**After the second reading the item was repaired** (the last section, `## Repair pass (18 December)`): the
text between here and that section is as it was handed back at 10:28, except `## Cards`, which holds the
look as it stands now. Where the two differ, the repair pass's section holds; and where that section and
the one behind it (`## Second repair pass (18 December)`) differ, the second holds; the last section
(`## Third pass (18 December)`) adds one shape of the sentence to it.

**Procs changed**: `ase::backend::ngspice::render_deck` (one `foreach` line added behind the loop of
checkpoints, with a comment), `ase::backend::ngspice::run_error_line` (one `if ... continue` line added, with
a comment). **Proc added**: `ase::backend::ngspice::ckpt_end_test {row plan}`, beside
`ase::backend::ngspice::sim_status_guard`. All three in `src/ase.tcl`. No proc's arguments changed, no C, no
sentence of the product changed or added. Beside them: one question in `src/startup_quiz_bank.tcl`
(`ase-transient-in-pieces-that-fails`, topic `A run from the ASE-L window`: the topic's fourth), the suite
`tests/headless/test_ase_checkpointed_tran_that_fails_2353.tcl` and its line in each list of
`tests/run_regression.tcl`, the issue file
`doc/claude/issues/2353-a-long-transient-that-fails-after-a-checkpoint-is-a-failed-run.md`, this receipt.

**Every line that changed in the product**
1. `render_deck`, right behind `lappend lines {delete all}` of the loop of checkpoints:
   `foreach _cke [ckpt_end_test $a $ckplan] { lappend lines $_cke }`.
2. `ckpt_end_test` (new): `{}` unless the plan's vector is `time`, the row's `stop` and `step` are plain
   numbers (`ase::si_parse`, as `tran_points` reads them) and `stop - 1.5 * step` is above the row's start;
   else the four lines `if time[length(time) - 1] < <stop - 1.5 * step, %.15g>`, `  echo RUN-FAILED`,
   `  quit 1`, `end`.
3. `run_error_line`, in its first loop, above the test for an error line:
   `if {$t eq {doAnalyses: pause requested}} { continue }`.

## What is built

### Measured first ("Today"), the real thing on both simulators

The bench is the suite's own: a netlist on disk (`ckb.spice` in the run folder), run by ASE-L's `Run`
(`ase::run_existing`; in the window Simulation > `Run`), state `tran 1n 200u` (200,000 points estimated, so
five pieces of 40,000), outputs `v(a)` and `v(out)`, in the window a measure `amax` (max of `v(a)`). `V1`
falls at 100 us into a comparator with no stable answer (`B1 out 0 V = (v(in) - 0.5*v(out)) > 0 ? 1 : -1`);
the twin's `V1` does not fall. Each run folder holds a `.spiceinit` of mine with `set num_threads=2`.
The code before is the copy's `HEAD` version of `src/ase.tcl` in a share folder (`p1/before_share/`:
that file and links to the rest of `src/`), run on the same binary with `XSCHEM_SHAREDIR`. The decks ASE-L
wrote, the logs and what is left are kept in `p1/before_nogui/run_<stock|link>_<0|2>/` and
`p1/before_disp/run_w<stock|link>_<0|2>/` (`0` the failing bench, `2` the twin); what the suite printed in
`p1/before_nogui.txt` and `p1/before_disp.txt`.

| before, failing bench | stock `/usr/bin/ngspice` (45.2) | fork behind the link (the build staged at 09:55:16, sha256 `2205e069cf50a7d3`) |
|---|---|---|
| simulator's output | `Timestep too small; time = 0.000100001 ...`, `simulation aborted`, then `ASE-RUN-COMPLETE` | the same two lines, then `RUN-FAILED` |
| exit status | 0 | 1 |
| ASE-L's verdict (`ase::run_completed`) | `complete` | `aborted` |
| results file | one plot, `Transient Analysis`, 100,028 points (of 200,014) | none |
| checkpoint file | removed as that of a finished run | kept, 80,000 points |
| window: status | `Status: Ready` on Green | `Status: Error` on red |
| window: Command window | `ase: simulation finished (exit 0), log: ...` and nothing else | `ase: salvage -- this run was stopped: ...`, `ase: the simulator's first error line: doAnalyses: pause requested`, `ase: simulation failed (exit 1); log: ...` |
| window: Simulation Log | `Measurements:` `amax = 8.622346e-01` (over the half run) | `RUN-FAILED` |

The twin, both simulators, before: exit 0, `ASE-RUN-COMPLETE`, verdict `complete`, 200,014 points in the
results file, no checkpoint file, `Status: Ready`.

So the fault of the card stands on the stock ngspice as the driver measured it; on the fork build the guard
fires, and what is wrong there is the reason quoted (the line the simulator prints at every checkpoint stands
above the real one). **The fork build is not the one the brief names**: see "About my own runs".

### The cure, and why this one

**A test in the deck, behind the loop.** Four lines between the loop's `delete all` and the guard: the last
value of `time` against the row's stop time less one and a half of its step; where it is short, the guard's
own two lines (`echo RUN-FAILED`, `quit 1`). Why not a test in ASE-L's reading of the run: measured above,
by the time ASE-L reads the run the short transient is in the results file, the measurement is taken over it
and status 0 is what every reader gets (the window, a campaign, the plots). A run ended in the deck takes
the road of every failed run, with the words ASE-L has for one, and needs nothing new downstream. It is the
same deck for both simulators; on the fork the test fires just above the guard (measured with the guard
taken out of the deck by hand, `p1/c876/g/g0.cir`: `RUN-FAILED`, exit 1 by the test alone).

**The reason.** `run_error_line` passes over `doAnalyses: pause requested`, so the reason quoted is
`doAnalyses: TRAN: Timestep too small; time = 0.000100001, timestep = 1.25e-21: trouble with node "out"`.
This holds for every failed run of a deck with a transient in pieces, whichever analysis failed.

### After (`p1/after_nogui.txt`, `p1/after_disp.txt`, run folders `p1/after_nogui/`, `p1/after_disp/`)

Failing bench, **both simulators the same**: exit 1, `RUN-FAILED` once, no `ASE-RUN-COMPLETE`, verdict
`aborted`, no results file, the checkpoint file kept at 80,000 points; window `Status: Error` on red;
Command window `ase: salvage -- this run was stopped: the analyses that finished are in the results file, and
the 'Transient Analysis' plot the simulator was still filling was kept at 80000 points of an estimated 200000,
in ckb_ase.raw.ckpt.`, `ase: the simulator's first error line: doAnalyses: TRAN: Timestep too small; time =
0.000100001, timestep = 1.25e-21: trouble with node "out"`, `ase: simulation failed (exit 1); log: <path>`;
Measures tab `amax` `Run failed (e...` (cut by the column); no Waveforms window.

**The twin's results file is the file of before**: `cmp` finds three bytes that differ, all in the `Date:`
line (the time of day of the run); the data block's md5 and the header's md5 without that line are equal
(stock `37f3776224cf55dd` / `87905d0a620ec4a4`, fork `e4a21ce8d3b45588` / `2a1e3989809a89e4`). 200,014
points on both. **The deck's other lines are unchanged**: `diff` of the four decks before and after (paths
made equal) shows the four added lines at one place and nothing else.

### The rows, and how each was seen red

Red = on the code before (`XSCHEM_SHAREDIR=p1/before_share`), same suite file, same binary:
`--nogui` **12 FAILED of 18**, display **15 FAILED of 26** (`p1/runs/b2.verdict`, `p1/before2_nogui.txt`,
`p1/before2_disp.txt`). On the copy: 18, 26 and 26 on the three arms, all green (`p1/runs/g1.verdict`).
(The first measurement, with the suite two rows shorter, was 11 of 16 and 14 of 24: `p1/runs/b1.verdict`;
it is the one whose run folders are kept.)

| row | what it holds | before |
|---|---|---|
| D1 | the four lines between `delete all` and the guard | red: `{0 0 {}}` |
| D2 | the number is a plain one: 200u less one and a half of the step | red |
| D3 | a transient below the floor of points: no loop, no test, one `echo RUN-FAILED` | green (a control) |
| D4 | two long transients, each with its own test and its own end | red: `{}` |
| D5 | with an operating point: one test, three `echo RUN-FAILED` | red: `{0 2}` |
| D9 | a row whose step is two thirds of its run or more: the loop, no test, one `echo RUN-FAILED` | green (a control) |
| D10 | a row that starts late (`tstart`) has its test at its own end | red |
| D6 | the reason read from an output with two checkpoint lines and the time-step line | red: `doAnalyses: pause requested` |
| D7 | an output with the checkpoint's line and no error: no reason | red: the pause line |
| D8 | a line of that kind behind the checkpoint's line is the reason | red: the pause line |
| R-stock-1 | exit 1, `RUN-FAILED`, no marker, `aborted`, no plot in the results file | red: `{0 0 1 complete {... 100028 ...}}` |
| R-stock-2 | a checkpoint was passed and its file keeps 40,000 points or more | red: `{1 0}` (the file was removed) |
| R-stock-3 | the reason is the time-step line, said once, not the pause line | red: `{0 0 0}` (none said) |
| R-stock-4 | the twin: exit 0, marker, `complete`, 200,000 points or more, no checkpoint file, no reason | green |
| R-link-1, R-link-2 | as R-stock-1, -2 on the fork | green (its guard fires since this morning's build) |
| R-link-3 | as R-stock-3 | red: `{0 1 1}` (the pause line) |
| R-link-4 | the twin | green |
| W1 | the fixture bench opens in a session window | green |
| W-stock-1 | `Status: Error`, the failure sentence, the time-step reason, `RUN-FAILED` in the Simulation Log | red: `{{Status: Ready} 0 0 0}` |
| W-stock-2 | no plot in the results file, no value of `amax` reported or said | red: the plot, `amax = ` once |
| W-stock-3 | the twin: `Status: Ready`, the whole transient, nothing of a failure | green |
| W-link-1 | as W-stock-1 | red: the reason (`{{Status: Error} 1 0 1}`) |
| W-link-2, W-link-3, W9 | as above; no background error | green |

A simulator that is not there makes a `skip:` line (`R-stock W-stock`, `R-link W-link`); with no display the
window section is one `skip:` line. The two halves of the change were not sabotaged apart: "before" removes
both at once.

### What changed that nobody asked for

* The reason line of **every** failed run of a deck with a transient in pieces no longer quotes the pause
  line (before: any analysis that failed behind a checkpointed transient was explained by it).
* On the stock ngspice a failed checkpointed transient now KEEPS its checkpoint file (before it was removed,
  as that of a finished run), and the salvage line is said over it (F1).
* Nothing else: a deck without a transient in pieces is byte for byte what it was (row D3; `test_ase_core`).

## Card 876, measured only (nothing built)

1. **Can ASE-L's decks meet it?** By reading `ase::ckpt_plan` and `ase::analysis_emit_order`: the targets are
   whole multiples of a fifth of the estimate (20,000 points or more apart); the row count is the
   simulator's (the bench: estimate + 14 on both builds; a circuit that forces smaller steps or a noisy
   transient is far from the estimate), so a target on the very last point is a chance of about one in the
   spacing per run and nothing a designer types on purpose. An analysis can stand behind a transient in
   pieces: a later transient row, `noise`, `tf`, `pz`, `sens`, `disto`, `sp`, and the operating point where
   it runs last.
2. **One hand deck with ASE-L's exact tail on the fork** (`p1/c876/h1.cir`: the deck ASE-L renders for the
   twin with a second row `tran 1n 20u`, `p1/c876/h0.cir`, with one number changed, `let ckstep = 100007`,
   so that the second target is the row count 200,014): `ASE-CKPT-DONE 200014`, the loop's `resume` ran into
   nothing, the guard passed, the transient behind ran whole (20,008 rows, as in `h0`), `ASE-RUN-COMPLETE`,
   exit 0, the results file the size of `h0`'s (14,082,111 bytes). **The trap did not show through ASE-L's
   tail on the fork build staged at 09:55:16 (sha256 `2205e069cf50a7d3`)**; the 07:18:43 build the card was
   measured on was no longer behind the link when I could start, so whether that build is cured or ASE-L's
   `resume` hides the trap I cannot tell.
3. **The same deck on the stock ngspice 45.2 shows the trap's other face** (`p1/c876/h1.stock.out`): the
   transient behind was interrupted at its first point (`doAnalyses: pause requested`, `tran simulation
   interrupted`), `$sim_status` stayed 0, the guard passed and the run ended `ASE-RUN-COMPLETE`, exit 0, with
   a results file 413 bytes larger than the one-transient file (a second plot of about one point). A wrong
   answer that reads as complete; finding F2. Not measured: an analysis of another kind behind.

## Runs on the copy as it stands at the end

Every run through `tests/headless/run_suites.sh` behind the guard, niced, one at a time, on a private display
(`p1/runq.sh`; verdict lines in `p1/runs/n1.verdict`, `f1.verdict`, `g1.verdict`; outputs beside them). All
PASS; the figures are the checks of each arm. No `FAIL`, `TIMEOUT`, `NORESULT` or `CRASH` line in the three
files; every `skip:` line is an arm's own (no display, no session log), read one by one.

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_ase_core` | 698 | 698 | 698 |
| `test_ase_preflight` | 381 | 381 | 381 |
| `test_run_log_lines_passed_over_2325` | 21 | 21 | 21 |
| `test_ase_trnoise_1466` | 91 | 91 | 91 |
| `test_ase_saved_results_1705` | 85 | 98 | 98 |
| `test_ase_converge_1459` | 77 | 77 | 77 |
| `test_ase_meas_1443` | 117 | 117 | 117 |
| `test_ase_sp_1452` | 73 | 73 | 73 |
| `test_ase_events_1465` | 88 | 88 | 88 |
| `test_ase_probe_deck_1724` | 230 | 230 | 230 |
| `test_ase_plot_outputs` | 131 | 295 | 295 |
| `test_ase_dc_param_sweep` | 59 | 73 | 73 |
| `test_ase_campaign_relative_include_1929` | 34 | 38 | 38 |
| `test_ase_campaign_says_why_1947` | 7 | 17 | 17 |
| `test_ase_campaign_while_running_1939` | 13 | 22 | 22 |
| `test_calc_skeleton` | 0 | 630 | 630 |
| `test_rdw_window_1245` | 216 | 274 | 274 |
| `test_ase_checkpointed_tran_that_fails_2353` | 18 | 26 | 26 |
| `test_ase_global_unit_rule_2322` | 13 | 43 | 43 |
| `test_ase_defas_caution_2324` | 7 | 27 | 27 |
| `test_ase_global_options_2283` | 123 | 206 | 215 |
| `test_ase_features_switch_2332` | 85 | 93 | 93 |
| `test_ase_accuracy_preset_2333` | 82 | 114 | 114 |
| `test_ase_campaign_stop_and_front_1946` | 18 | 38 | 38 |
| `test_ase_campaign_stop_entries_1965` | 9 | 30 | 30 |
| `test_ase_stopped_run_and_exit_1964` | 15 | 20 | 20 |
| `test_simulate_stop_line_2054` | 3 | 7 | 8 |
| `test_stopped_form_line_sentence_2255` | 5 | 5 | 5 |
| `test_tab_line_that_makes_none_stops_replay_2252` | 12 | 38 | 38 |
| `test_way_down_that_stays_stops_replay_2253` | 11 | 17 | 17 |
| `test_startup_quiz` | 833 | 918 | 918 |
| `test_issue_stamp` | 102 |  |  |
| `test_home_isolation` | 123 |  |  |
| `test_registered_banner_1626` | 10 |  |  |
| `test_no_untitled_litter` | 30 |  |  |

The first seventeen are the suites that read the loop's lines, the guard's lines or the reason line (found
by `/usr/bin/grep` for `while ckdone`, `RUN-FAILED`, `quit 1`, `run_error_line`, `first error line` under
`tests/`); then the new suite, the five suites of the Global tab item, the seven checkpoint and Stop suites
(`ls tests/headless | /usr/bin/grep -i 'ckpt\|checkpoint\|stop\|salvage'`), the quiz, and the fences on
`--nogui`. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. `tclsh
/home/analog/gbs15/R15/check_lists.tcl /home/analog/g15h`: hcases 609, dcases 600, no duplicate, quiz
complete, 636 questions, no stray entry. No `make` (no C changed). The whole regression was not run.

## Cards

### To see it (as it stands after the third pass; run by script on a private display under openbox at 1920x1080 and at 1366x768: the start line itself with the tree's gated launcher in place of the binary, the menu entries invoked, the key generated on the drawing area; pictures in `p1/look/pics/q*.png` and `t*.png`, what was read in `p1/look/rehearse.q*.txt` and `rehearse.t*.txt`)

The bench is a netlist on disk; the start script makes a scratch library, a session window on it and the
run folder under `p1/look/`, with `HOME` set to `p1/look/home` (nothing of `~/.xschem` is read or written).

1. In a terminal: `sh /home/analog/gbs15/R15/H/p1/look/start.sh stock`. Three windows come up: the schematic
   window `xschem [3] - untitled.sch`, the Command window `xschem CIW - ...` and the session window `Analog
   Sim Environment ckb *`. In the session window the pane `Analyses` holds `tran 1n 200u`, the tab `Measures`
   holds `amax`, the line at the bottom reads `Status: Ready`, `Simulator: stock`.
2. In the session window: Simulation > `Run`. Within a few seconds the window `Simulation Log — ckb` comes
   up; its last five lines are `No. of Data Rows : 100028`, `binary raw file
   "/home/analog/gbs15/R15/H/p1/look/run0/ckb_ase.raw.ckpt.tmp"`, `ASE-TRAN-SHORT 0.000100001 0.0002`,
   `RUN-FAILED`, `ngspice-45.2 done` (`simulation aborted` stands about ten lines higher). The session
   window shows `Status: Error` on red, and `amax` reads `Run failed (e` (cut by the column). No Waveforms
   window comes up.
3. Bring the Command window up: click on the title bar of the schematic window, move the pointer over its
   black drawing area and press Alt+F5. The Command window comes in front with the keyboard in its entry (at
   1366x768 it lay wholly under the schematic window before the key). Its last six lines: the first in dark
   red, `ase: salvage -- this run failed: its transient ended at 100.001 us of the 200 us it was asked to run
   to. Every point computed is kept: the 'Transient Analysis' plot at 100028 points, in ckb_ase.raw.ckpt.`;
   two in red, `ase: the simulator's first error line: doAnalyses: TRAN: Timestep too small; time =
   0.000100001, timestep = 1.25e-21: trouble with node "out"` and `ase: simulation failed (exit 1); log:
   /home/analog/gbs15/R15/H/p1/look/run0/ckb_ase.log`; then `window 3 activated: untitled.sch` in grey (the
   click's own line), `ciw_create`, and the last line, `window 1 activated: CIW` in grey.
   **Before the item**, this step on this simulator: `Status: Ready` on Green, `amax` with a value, a
   Waveforms window with half a transient, and no red line.
4. Leave: in the schematic window File > `Quit Xschem`; the box `Save State?` comes up: `No`.
5. The fork build: `sh /home/analog/gbs15/R15/H/p1/look/start.sh` and steps 2 to 4: the same, with
   `Simulator: fork`; the Simulation Log's last four lines are `RUN-FAILED`, `ngspice-55 done` and two lines
   that begin `Run:`, and the dark red line reads `ase: salvage -- this run failed: the 'Transient Analysis'
   plot the simulator was filling was kept at 80000 points of an estimated 200000, in ckb_ase.raw.ckpt.` (its
   own guard ended the run; the file holds the last checkpoint). (Before the item: `Status: Error` too, with
   the reason `doAnalyses: pause requested` and `this run was stopped` in the line about what was kept.)
6. The twin, a transient that finishes: `sh /home/analog/gbs15/R15/H/p1/look/start.sh twin` (or `stock twin`)
   and step 2: `Status: Ready` on Green, the Simulation Log ends with `Measurements:` and `  amax =
   8.62235e-01` (stock: `8.622346e-01`), the window `Waveforms ckb (ngspice_state1)` comes up with `v(a)`
   over 200 us. Leave as in 4.
7. A bench that ends its transient itself by a line ASE-L does not read (the twin with the pre-commands
   `alias halt stop` and `halt when v(a) gt 0.8`): `sh /home/analog/gbs15/R15/H/p1/look/start.sh stock alias`
   and steps 2 to 4. `Status: Error` on red; the Simulation Log's last five lines are `tran simulation
   interrupted`, `binary raw file "/home/analog/gbs15/R15/H/p1/look/run3/ckb_ase.raw.ckpt.tmp"`,
   `ASE-TRAN-SHORT 2.71028E-06 0.0002`, `RUN-FAILED`, `ngspice-45.2 done`. In the Command window, above the
   three lines of the click and the key: one long line in dark red (it runs over several rows of the
   window), `ase: salvage -- this run failed: its transient ended at 2.71028 us of the 200 us it was asked to
   run to, and the simulator gave no reason. Every point computed is kept: the 'Transient Analysis' plot at
   2718 points, in ckb_ase.raw.ckpt. If the bench ends its transient itself by a line ASE-L does not read,
   write that line (a 'stop', or the option 'autostop') into the bench's pre-commands or its netlist: the run
   is then not judged by its end time.`, and one in red, `ase: simulation failed (exit 1); log:
   /home/analog/gbs15/R15/H/p1/look/run3/ckb_ase.log`. No line quotes a reason. (Before the item: `Status:
   Ready` with a plot of 2,718 points. With the fork, `start.sh alias`: `Status: Ready`, as before the item;
   in the look that one was not rehearsed, the suite's window row holds it.)
8. A good transient that the stock ngspice ends at a checkpoint under the option `interp` (the twin with a
   pulse source of 10 ps edges every 1 us, `tran 1n 250u`, the option as a row of the bench's options): `sh
   /home/analog/gbs15/R15/H/p1/look/start.sh stock pulse` and steps 2 to 4. `Status: Error` on red; the
   Simulation Log's last five lines are `Doing analysis at TEMP = 27.000000 and TNOM = 27.000000`, `binary
   raw file "/home/analog/gbs15/R15/H/p1/look/run4/ckb_ase.raw.ckpt.tmp"`, `ASE-TRAN-SHORT 4.9999E-05 0.00025
   interp`, `RUN-FAILED`, `ngspice-45.2 done`. In the Command window, above the three lines of the click and
   the key: one long line in dark red, `ase: salvage -- this run failed: its transient ended at 49.999 us of
   the 250 us it was asked to run to, and the simulator gave no reason. Every point computed is kept: the
   'Transient Analysis' plot at 50000 points, in ckb_ase.raw.ckpt. The bench sets the option 'interp', with
   which this ngspice can end a transient that is run in pieces at a checkpoint: take the option out and run
   again.`, and one in red, `ase: simulation failed (exit 1); log:
   /home/analog/gbs15/R15/H/p1/look/run4/ckb_ase.log`. (Before the item: `Status: Ready` with a plot of
   50,000 rows of 250,000 and no word. With the fork, `start.sh pulse`: the whole transient, `Status:
   Ready`; in the look that one was not rehearsed, row R-link-8 of the suite runs it without a window.)

At 1366x768 the Simulation Log comes up over the upper half of the session window; the status line stays in
view. Not rehearsed by keys and clicks of a hand; see "Gaps I know of" and the sections of the three passes.

## Gaps I know of

* **Not driven in the user's form, door by door**: the look's steps were run by script (Simulation > `Run`
  and File > `Quit Xschem` invoked by their menu entries; the box `Save State?` seen in a picture, its `No`
  not pressed); nothing was driven by keys and clicks, nor on the user's screen, nor at 1366x768.
  Simulation > `Netlist and Run` on a drawn schematic was not driven (the bench is a netlist on disk);
  Setup > `Simulators...` was not driven (the start script names the simulator); a point of a campaign with
  such a transient was not driven (read only: its callback gets status 1 as for any failed point); the
  optimizer's export was not driven.
* **`.options interp` with a transient in pieces was not measured** (how `stop after` counts there); the
  margin of the test was chosen so that such a finished run cannot read as failed.
* **The last step and a half**: a transient given up within one and a half print steps of its stop time
  passes the test; on the stock ngspice it then still reads as complete.
* **No test for some rows**: a stop or step that is not a plain number, or a step that is two thirds of the
  run or more. Run in pieces as before, with the guard alone.
* The two halves of the change were not sabotaged apart (see the rows).
* `test_wave_markers` reads the loop's lines and was not run: it times out under `run_suites.sh` on either
  display (issue 1488, CLAUDE.md).

## Findings

### F1 MEDIUM, older, on the item's road: the salvage line calls a run that FAILED a stopped one, and names a results file it does not have

`ase::ckpt_report`'s abort arm says, after any run of a deck with a transient in pieces that did not print
the marker: `ase: salvage -- this run was stopped: the analyses that finished are in the results file, and
the 'Transient Analysis' plot the simulator was still filling was kept at 80000 points of an estimated 200000,
in ckb_ase.raw.ckpt.` After a failed run (now on both simulators; before, on the fork build of this morning
and on every simulator where another analysis failed behind such a transient) nobody stopped anything and
there is no results file. The fact is right and useful (80,000 points kept, and where). The words of that
proc are under the open `rule` entry 1433 (`tests/headless/owed.sh show`), and rows of
`test_ase_core` hold that proc's sentences, so I changed nothing. Smallest cure: in the abort arm, where the log holds
`RUN-FAILED`, say `this run failed: the 'Transient Analysis' plot was kept at 80000 points of an estimated
200000, in ckb_ase.raw.ckpt.` (one more arm, one new sentence, its rows).

### F2 MEDIUM, older, stock ngspice, measured by a hand deck only: a checkpoint on the very last point of a transient interrupts the analysis behind it, and the run reads as complete

Card 876's line 3 above. `p1/c876/h1.cir` on `/usr/bin/ngspice`: exit 0, `ASE-RUN-COMPLETE`, the second
transient holds about one point. The stop request outlives the loop's `resume` and its `delete all`; an
interrupted analysis leaves `$sim_status` at 0 there, so the guard does not see it. The chance is about one
in the spacing of the checkpoints per run, and it needs an analysis behind. The driver chose not to defend
against card 876 in ASE-L; this is the same condition with the opposite outcome on the other simulator, so
I built nothing. If it is to be defended: the cheapest place is the same one, behind `delete all` (a `stop`
that fired on the last point can be seen there: `length(time)` equal to the last armed target while the
last time is the stop time), which I did not try.

### F3 LOW, older, seen in the look's picture: the Measures tab cuts `Run failed (e...` at the Value column's width

At the session window's first size the cell of a measure after a failed run shows `Run failed (e`. Not
touched.

### F4 LOW, mine, about the runs: one queued start was stopped with TaskStop

See "About my own runs".

## My own choices (each: asked; chose; the other; undo)

1. **Where the test lives.** Asked: my choice by measurement between the deck and ASE-L's reading of the
   run. Chose: the deck. The other: compare the results file's last time with the row's stop time in
   `ase::run_done` and turn the run into a failed one there (the file, the measurement and status 0 are then
   already out). Undo: the `foreach` line in `render_deck` and the proc `ckpt_end_test`.
2. **The margin: one and a half print steps.** Asked: "reached time against the analysis's end". Chose: `stop
   - 1.5 * step`, since a finished run under `.options interp` ends up to one step short. The other: a
   fraction of a step (calls such a good run failed) or a share of the run (lets more failures pass). Undo:
   one expression in `ckpt_end_test`.
3. **No test where it cannot be written** (a stop or step that is no plain number; a step of two thirds of
   the run or more). Asked: nothing. Chose: such a row keeps the guard alone. The other: refuse to run such a
   row in pieces, or a margin from the plan's spacing (I had written that one and took it out: under
   `.options interp` it would call a good run failed). Undo: the two `return {}` lines.
4. **The pause line is passed over when the reason is looked for.** Asked: "say WHY the run failed in the
   words ASE-L already has for a failed run". Chose: one line in the adapter's `run_error_line`, so it holds
   for every failed run of such a deck. The other: only where the new test fired. Undo: that line.
5. **The second simulator of the suite is the one behind `~/.local/bin/ngspice` of the real home**
   (`test_real_home`, read only), the stock one `/usr/bin/ngspice`; `T2353_LINK` and `T2353_STOCK` name
   others; a `skip:` line where one is missing. Asked: "each simulator that is present". Undo: the two `set`
   lines of section R.
6. **The number is printed with fifteen digits** (`%.15g`). Asked: nothing. Chose: enough digits that the
   printed number cannot round above the stop time of a run that could exist; a plain number in the deck
   (`0.0001999985` on the bench). The other: twelve digits (my first cut) or seventeen (exact, and
   unreadable). Undo: the format word.
7. **The quiz question is a multiple choice** under `A run from the ASE-L window` (three questions before).
   Asked: a topic with fewer than six. The other: `The end of a run` (five). Undo: the entry.

## What I searched before building (kept questions)

`/usr/bin/grep -rlni checkpoint doc/claude/issues` (19 files) and `-rln sim_status` (20); of those, the files
with `THE RULING IS STILL THE USER'S` or `leave .. for me` that also name a checkpoint, a salvage or a
resume: issues 0299 and 0879. Issue 0299 (a truncated binary raw file read as a success) is about the reader
of a results file; this change writes no results file for the run it stops and does not touch the reader.
`tests/headless/owed.sh show` (read only, kept as `p1/owed_show.txt`): the `rule` entries 1433, 1473 and 1474
are the sentences a `Stop` of a checkpointed run says; none of them is reworded here (F1 is why I left the
salvage line alone). No open question on what a FAILED checkpointed run should say or do was found.

## What the driver must decide

1. **F1**: the salvage line over a failed run (`this run was stopped`, a results file that is not there):
   leave it with rule 1433, or the one-arm cure named in F1.
2. **F2**: the stock ngspice and a checkpoint on the very last point (the run reads complete with an
   interrupted analysis behind): record only, as card 876, or defend in the deck.
3. **The margin** (choice 2) and **no test for some rows** (choice 3): keep, or say otherwise.
4. **The look card** was run by script only; a hand rehearsal is open.
5. `doc/claude/issues/NUMBERING.md` of this copy does not name 2353 (I did not edit it).
6. **The fork build changed at 09:55:16** (sha256 `2205e069cf50a7d3` in place of the brief's
   `a40bbbfbb1c3e17b`): every fork figure here is of the newer one. Whether card 876's trap is cured in it
   or hidden by ASE-L's `resume` is a question for the ngspice session.

## Join

* `tests/run_regression.tcl`: one line in each list, before `"headless/test_no_untitled_litter"]`.
  `check_lists.tcl`: hcases 609, dcases 600, no duplicate, the quiz bank complete, 636 questions.
* `src/startup_quiz_bank.tcl`: the entry `ase-transient-in-pieces-that-fails` sits behind
  `ase-recreate-export-windows-stay`; its proof reads `[ckpt_end_test $a $ckplan]` in `render_deck`, the
  proc's name, and `doAnalyses: pause requested` in `run_error_line`.
* `src/ase.tcl`: three places (above). An item that moves the loop of checkpoints or its `delete all` moves
  the place of the `foreach` line with it: it belongs right behind `delete all`, above the guard.
* Rows of other suites that count the guard's lines in a deck with a transient in pieces would see one more
  `echo RUN-FAILED` and `quit 1`: none does today (all found by grep were run, below).
* No sentence was reworded, so no older look card changes. A card that shows a failed checkpointed run on the
  stock simulator as `Status: Ready` would be untrue now; `/usr/bin/grep -rln 'pause requested' doc/ src/
  tests/` names only the evidence files of the analyses batch, the issue file and my own files.

## About my own runs

* **The fork build changed under the item.** At 08:46 the binary behind `~/.local/bin/ngspice` had the
  sha256 the brief names (`a40bbbfbb1c3e17b`). At the end it is `2205e069cf50a7d3`, a file staged at
  09:55:16 (by its time; not by me: I wrote nothing in any ngspice tree). My first simulator start was at
  09:57:37, so **every fork measurement of this receipt is of the build staged at 09:55:16**, and none is of
  the 07:18:43 build. The raw files' header names it `ngspice-55, Build Fri Dec 18 02:03:20 UTC 2026`.
* **One queued start was stopped with TaskStop** (id `bz4buhb8p`, at about 08:57): I had queued the "before"
  run of the new suite behind the guard and then edited `src/ase.tcl`, so that run would have measured the
  edited code. It was asleep in the guard and had started nothing. The "before" runs then used the share
  folder `p1/before_share/` (the copy's `HEAD` version of `src/ase.tcl`, checked equal to `git show
  HEAD:src/ase.tcl`).
* **The guard**: `ok_to_run: waited 3600 s` on my first start (08:57:30 to 09:57:36, the hold); no other
  wait. During the hold I read and wrote only, and kept my turn with short waits on the `HOLD` file beside
  the one queued command. No start was made by hand while a background run of mine was live.
* **Starts**: suites through `p1/runq.sh` (chains `b1`, `a1`, `n1`, `f1`, `b2`, `g1`); one render probe and
  eleven starts of the look rehearsal through `tests/headless/gated_xschem.sh` on a private display
  (`timeout 300` or 400); four simulator starts by hand (`p1/hand.sh`: no display, input from the null device, `timeout 120`,
  `ulimit -v 4194304`, a `.spiceinit` of mine with `set num_threads=2` in the folder). Three of the look
  starts ended at once with status 2 (the launcher refused a test home equal to `HOME`; my start
  script's mistake, mended).
* `TMPDIR=/home/analog/t15/h` on every start; it held eight `Xschem.log*` files of the look rehearsals,
  removed by their names; it is empty. Newest `/tmp/Xschem.log*`: `2026-12-17 20:36:51` before and after.
  Autosave files in the copy: 0 at the start, 0 at the end. `git status --short`: three files changed, three
  new (the issue file, this receipt, the suite). `df -h /mnt/c`: 190G free at the start, 189G at the end.
* The large results and checkpoint files of the kept run folders were removed (24 files, by `find` under
  my own folder for the two names); decks, logs and outputs stay. `p1/` holds 12M.
* No `kill`, `pkill` or `killall`; no sub-agent; nothing written outside the copy, `p1/` and the temp
  folder; no permission check refused a step.
* **A last edit of `src/ase.tcl` at 10:24:57** (one paragraph of the comment above `ckpt_end_test` reworded to
  what was measured; the number printed with fifteen digits in place of twelve, so that rounding cannot lift
  it above the stop time of any run that could exist). The deck line of the bench is the same text
  (`diff` of the four decks of a run after it, `p1/final_nogui/`, against `p1/after_nogui/`: no line; the twin's results file again equal to the one of before by both md5, on both simulators). After it the new suite and `test_ase_core`, `test_ase_preflight`,
  `test_ase_trnoise_1466`, `test_startup_quiz`, `test_ase_saved_results_1705` were run again on three arms
  (`p1/runs/z1.verdict`: all PASS, the figures of the table); the other suites of the table were run before that edit.
* **Clock**: 08:46:25 to 10:30 by `date`; of that about 40 minutes were the wait for the hold with
  nothing of mine to do, so about 65 minutes of my own work of the 150.

## Repair pass (18 December)

By the builder, in the same copy (`/home/analog/g15h`, nothing committed), started 12:15:56 by `date`. The
brief was `prompts/H1r.md`; the driver's rulings are the section "After the second reading" of
`rulings15_H.md`, the reader's report `/home/analog/gbs15/driver/verify15_H.md`. Everything measured in this pass is in
`/home/analog/gbs15/R15/H/r1/` (named `r1/` below); the look in `p1/look/`. **The link's build of all my
runs is the one staged at 12:09:06 (sha256 begins `3a8b070cae2406ca`)**, read at the start and at the end.

**Procs changed in this pass**: `ase::backend::ngspice::ckpt_end_test` (its arguments are now `{row plan
state netlist_text deck}`; its one call in `ase::backend::ngspice::render_deck` hands them), `ase::ckpt_report`
(a branch for a failed run in front of the three sentences of a stopped one). **Procs added**:
`ase::backend::ngspice::ckpt_ends_itself {state netlist_text deck}`,
`ase::backend::ngspice::ckpt_guard_judges {state}`. All in `src/ase.tcl`; `src/ase_window.tcl` is not
touched. The tip `ase-transient-in-pieces-that-fails` was reworded; the suite was rewritten in its helpers
and gained the sections F and S; the issue file was rewritten.

### Measured first (hand decks in ASE-L's shape, `r1/m/`, `r1/mk_m.py`, `r1/hand.sh`; 19 simulator starts)

1. `$?autostop`, read behind the loop, is 1 on stock and on the link's build for `.options autostop` on a
   line of the netlist, for the same line where ASE-L writes a row of the bench's options, for a
   pre-command `option autostop` and for `set autostop` (each with a `.meas` card: the transient ends
   itself at 1.717 us, 1,725 rows, `ASE-RUN-COMPLETE`).
2. It is 0 without the word, and 0 after `.options autostop` with a pre-command `unset autostop` (both the
   whole run, 200,014 rows).
3. **It is not exact in one way**: `.options autostop` with no `.meas` card at all. Both simulators print
   `Option autostop is not available, ignored!`, the variable reads 0, and the transient is still ended
   after 2 rows (`Note: Autostop after 1.000000e-11 s`), status 0. So the word is also looked for in the
   deck's text.
4. `.options autostop=0`: the variable reads 1 and the run goes to its end (the test is then withheld where
   it need not be).
5. On the link's build the failing bench with NO end test in the deck (the deck of the code before the
   item) fails by the guard: `RUN-FAILED`, status 1, the `Timestep too small` line in the output behind two
   pause lines.
6. On stock the test under `if $?autostop = 0` (the shape built) fails the failing bench (`RUN-FAILED`,
   status 1) and lets the twin finish (200,014 rows, `ASE-RUN-COMPLETE`).

### Each ruling

* **Ruling 1 (a), the option `autostop`: built as ruled, in both ways.** In the deck at run time (the lines
  of the test stand under `if $?autostop = 0`) AND by text at render time (`ckpt_ends_itself`: the word, as
  a word of its own and not behind a `?`, in the deck as far as it is written: the netlist, the lines
  written from the bench's options, the commands), because of line 3 above. The text is blind to a file the
  netlist includes and to a start-up file; the variable is blind to the case of line 3; each covers the
  other but for the corner where both are blind (a Limit of the issue file).
* **Ruling 1 (b), a `stop` line: built as ruled.** `ckpt_ends_itself` reads the three sources of the user's
  own command lines (`ase::preflight_lint_sources`: the pre-commands, the verbatim lines of every enabled
  row, a block of commands of the netlist); a line whose first word is `stop`, in any case, withholds the
  test of every transient of the deck.
* **Ruling 1 (c), an executable that states its features: built as ruled.** `ckpt_guard_judges` asks the
  executable a run of the bench starts (`ase::preset_answer_for`, one start at most, none where the answer
  is kept; a reason of the moment is asked once more); where it answers, no end test is written, and the
  deck is line for line the deck of the code before the item (`diff`). It is asked last, only for a row
  that would get the lines.
* **The written Limit of ruling 1**: in the issue file ("A bench that can end its transient itself").
* **Ruling 2, the words after a FAILED run: built as ruled, in `ase::ckpt_report`.** A run whose output
  holds the deck's line `RUN-FAILED` gets its own sentences; the three of a stopped run are not touched
  (rows S-2 and S5 hold two of them to the letter; `test_ase_core` holds the third). Old and new, whole:
  - old, after the failing bench (both simulators): `this run was stopped: the analyses that finished are
    in the results file, and the 'Transient Analysis' plot the simulator was still filling was kept at
    80000 points of an estimated 200000, in ckb_ase.raw.ckpt.`
  - new, no results file written: `this run failed: the 'Transient Analysis' plot the simulator was filling
    was kept at 80000 points of an estimated 200000, in ckb_ase.raw.ckpt.`
  - new, a results file written by an analysis in front: `this run failed: the analyses that finished are
    in the results file, and the 'Transient Analysis' plot the simulator was filling was kept at 80000
    points of an estimated 200000, in ckb_ase.raw.ckpt.`
  - old, before the first checkpoint: `this run was stopped before its first checkpoint, so the analysis
    that was running kept nothing. The analyses that had already finished are in the results file.`; new:
    `this run failed before its first checkpoint, so the analysis that was running kept nothing.` (and the
    second sentence only where a results file holds a plot).
  - old, after the transient's plot was written: `this run was stopped after its 'Transient Analysis' plot
    was written: the results file holds it at N points, with every analysis that finished before it.`; new:
    the same with `failed` in place of `was stopped`.
* **Ruling 2, the measure row's sentence: not built, because the product does not say it over a failed
  run.** Measured in the session window after the failing bench (row W-4, both simulators): the Measures
  tab shows `Run failed (exit 1); see the log`; the form of Outputs > `Measurements…` shows an empty cell
  (the run left no measurement file); the report in the Simulation Log is written only for status 0. The
  reader's line came from its probe asking `ase::meas_report` by hand. Seen beside: the form's empty cell.
* **Ruling 3: nothing built.** The issue file's Limit ("A stop request that outlives the loop") and its
  Open 2 stand as they were worded, with the reader's table added under the Limit.
* **Ruling 4, the margin: built as ruled.** One and a half of the smaller of the print step and the maximum
  step (one line). `tran 10u 110u` with a maximum step of 1n and the fault at 100u: before this pass
  complete on stock with 100,025 points; now failed (row R-stock-5).
* **Ruling 5**: the Limit about a row with no plain number says what is (never run in pieces); the
  sentences about `.options interp` in the issue file and above `ckpt_end_test` say what was measured, and a
  row runs such a finish on both simulators (R-6: `tran 0.7n 100u` under the option, 142,858 and 142,859
  points); Open 3 is closed in place; the tip names the session window for the status and the Command window
  for the reason. **The arm for a late start is gone** (no deck was found where it decides: the first saved
  time of such a row is its late start).
* **Ruling 6, the look card**: `## Cards` above. Step 3 is the key Alt+F5 with the pointer in the schematic
  window's drawing area (`src/keybindings.csv`: `tools.raise_ciw`; the Tools menu of the schematic window
  holds no such entry), rehearsed at both sizes: the Command window comes to the top of the stack with the
  keyboard in its entry; its last line is then `window 1 activated: CIW`.
* **Ruling 7, one line**: the suite's own failing run has no bound of its own (`ase::wait` waits for the
  simulator); a build that did not give up would end at `run_suites.sh`'s 200 s or the regression's 900 s
  as a named time-out.

### Every choice of mine that a designer can see

1. The four sentences of a failed run above (the words are mine; the ruling asked for "failed, not
   stopped" and a results file named only where one was written). `was still filling` became `was filling`.
2. A failed run is told from a stopped one by the line `RUN-FAILED` in its output. A run that dies in
   another way (a crash of the simulator) still reads `this run was stopped` (by the code; not run).
3. ANY `stop` line among the bench's own command lines withholds the end test of EVERY transient of that
   deck, also one that an earlier loop's `delete all` has taken back and one among the lines of another
   row. On stock a transient given up in such a bench reads complete.
4. The word `autostop` anywhere in the deck's text withholds it too: also `autostop=0`, also in a comment
   of the netlist.
5. An executable that states its features gets no end test whatever it does behind a `resume`. A build
   that states features and still leaves the status at 0 there reads complete, as before the item (the
   first cut failed it by the end test). The ver_55 build of 06:04 this morning left it at 0 by the driver's
   hand decks (`/home/analog/gbs15/R15/ckpt868/`: no `RUN-FAILED`, the marker); the two builds I ran (staged 09:55 and 12:09) set it.
6. The corner where both readings of the option are blind (the option in a file ASE-L does not read, no
   `.meas` card anywhere): the stock simulator's two-row run reads failed.
7. The margin is of the smaller step (ruling 4), so a run with a maximum step is judged within one and a
   half of it.
8. The tip's words.
9. **Writing the deck of a long transient may start the simulator once** with `--features`, where the
   answer about that executable is not kept yet in the session (the same question, with the same bound and
   the same keeping, that a run's door asks for an accuracy word): only for a row that would get the test
   (no `stop` line, no `autostop` word, 100,000 points or more, plain numbers). Which doors write a deck
   without running it I did not list.

### The rows, and how each was seen red

Red = the final suite on the copy as it stood before this pass (`r1/sh/snap`, the saved `src/ase.tcl`,
through `XSCHEM_SHAREDIR`): `--nogui` **31 FAILED of 55**, display **31 FAILED of 65** (`r1/runs/red2.verdict`,
`r1/red2_nogui.txt`, `r1/red2_disp.txt`). Red there: D1, D2 (the six lines and the number's place in them),
D9, D11 (the margin), D13 (a `stop` line), D15 (the word), D17 (the proc's arguments), D18, D19 (no test for
the link's build), R-stock-5 (the margin, on stock), F-stock-1 to 8 and F-link-1 to 8 (the reader's three
benches and five more ways: all `RUN-FAILED`, no results file), S-stock-1, S-stock-3, S-link-1, S-link-3, S4
(the words). Green there, as they must be: D3 to D8, D10, D12, D14, D16, the failing bench and the twin
(R-1 to R-4 on both), R-link-5, R-6, the stopped run's words (S-2, S5), the window rows.
On the code before the item (`p1/before_share`) the sixteen F rows are green with 1,725, 1,725, 1,725, 1,725,
2, 2,718, 60,009 and 60,009 points on both simulators (`r1/item_before.txt`); after this pass they are green
with the same sixteen figures (`r1/a1_nogui.txt`).

The failing bench and the twin stay as they were: the twin's results file against the one of the code
before the item, on the simulators of now: 3 bytes differ, all in the `Date:` line; data md5 and the
header's md5 without that line equal (stock `37f3776224cf55dd` / `87905d0a620ec4a4`, link
`e4a21ce8d3b45588` / `2a1e3989809a89e4`).

### Mutants (each a share folder with one change of `src/ase.tcl`, `r1/mk_mut.py`; the suite on `--nogui`)

| mutant | what is taken out | red rows (`r1/mut_<name>.txt`) | of 55 |
|---|---|---|---|
| `mA` | (a) whole: the option is looked at neither in the text nor at run time | D1 D2 D15 F-stock-1 F-stock-2 F-stock-3 F-stock-4 F-stock-5 | 8 |
| `mA1` | (a), the text at render time alone | D15 F-stock-5 | 2 |
| `mA2` | (a), the lines under `if $?autostop = 0` alone | D1 D2 F-stock-4 | 3 |
| `mB` | (b): a `stop` line of the bench is not looked at | D13 F-stock-6 F-stock-7 F-stock-8 | 4 |
| `mC` | (c): the test is written for every executable | D18 D19 | 2 |
| `mM` | the margin is of the print step alone | D9 D11 R-stock-5 | 3 |
| `mS` | a failed run has no words of its own | S-stock-1 S-stock-3 S-link-1 S-link-3 S4 | 5 |
| `mQ` | the deck's own question `$?autostop` counts as the option | D4 | 1 |
| `mN` | a row whose numbers cannot be read is not passed over | D17 | 1 |

What the table shows about the fence: with (a) or (b) out, no row of the LINK turns red, because (c) leaves
the link's deck without a test whatever (a) and (b) say; with (c) out only the two deck rows turn red,
because on the link's build of today the test and the guard give the same verdict for every bench of the
suite. So (c) is held by the deck's text for the real executable, not by a run.

### Runs on the copy as it stands at the end of the pass

By `r1/runq.sh` (each suite one start of `tests/headless/run_suites.sh` behind the guard, niced, on a private
display or with none); the figure is the suite's own count of checks, the last run of each arm. The first 43
are the family (the reader's 26 and 16 are among them); the last 30 are the other registered suites that
name the deck writer, run without a display.

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_ase_checkpointed_tran_that_fails_2353` | 55 | 65 | 65 |
| `test_ase_core` | 698 | 698 | 698 |
| `test_ase_preflight` | 381 | 381 | 381 |
| `test_ase_trnoise_1466` | 91 | 91 | 91 |
| `test_ase_optier_0963` | 111 | not run | not run |
| `test_run_log_lines_passed_over_2325` | 21 | 21 | not run |
| `test_ase_accuracy_preset_2333` | 82 | 114 | 114 |
| `test_ase_stopped_run_and_exit_1964` | 15 | 20 | not run |
| `test_ase_log_last_line_names_the_door_2014` | 4 | 13 | not run |
| `test_ase_tran_temp_schedule_2334` | 98 | 125 | 125 |
| `test_ase_campaign_relative_include_1929` | 34 | 38 | not run |
| `test_ase_campaign_says_why_1947` | 7 | 17 | not run |
| `test_ase_campaign_while_running_1939` | 13 | 22 | not run |
| `test_ctrl_w_asks_while_bench_runs_2200` | 2 | 21 | not run |
| `test_ase_meas_1443` | 117 | not run | not run |
| `test_ase_sp_1452` | 73 | not run | not run |
| `test_ase_events_1465` | 88 | not run | not run |
| `test_ase_converge_1459` | 77 | not run | not run |
| `test_ase_effective_1442` | 102 | not run | not run |
| `test_ase_probe_deck_1724` | 230 | not run | not run |
| `test_ase_dc_param_sweep` | 59 | 73 | not run |
| `test_ase_saved_results_1705` | 85 | 98 | 98 |
| `test_startup_quiz` | 833 | 918 | 918 |
| `test_issue_stamp` | 102 | not run | not run |
| `test_home_isolation` | 123 | not run | not run |
| `test_registered_banner_1626` | 10 | not run | not run |
| `test_no_untitled_litter` | 30 | not run | not run |
| `test_ase_simreg_0931` | **1 FAILED** of 118 | **1 FAILED** of 118 | not run |
| `test_ase_features_switch_2332` | 85 | 93 | 93 |
| `test_ase_global_unit_rule_2322` | 13 | 43 | not run |
| `test_ase_defas_caution_2324` | 7 | 27 | not run |
| `test_ase_global_options_2283` | 123 | 206 | not run |
| `test_ase_dialogs` | 38 | 408 | not run |
| `test_ase_simcaps_0948` | 211 | 211 | not run |
| `test_noise_run_plots_2147` | 64 | 88 | not run |
| `test_ase_campaign_stop_and_front_1946` | 18 | 38 | not run |
| `test_ase_campaign_stop_entries_1965` | 9 | 30 | not run |
| `test_simulate_stop_line_2054` | 3 | 7 | not run |
| `test_stopped_form_line_sentence_2255` | 5 | 5 | not run |
| `test_tab_line_that_makes_none_stops_replay_2252` | 12 | 38 | not run |
| `test_way_down_that_stays_stops_replay_2253` | 11 | 17 | not run |
| `test_ase_plot_outputs` | 131 | 295 | not run |
| `test_ase_meas_in_measures_1768` | 122 | 189 | not run |
| `test_rdw_window_1245` | 216 | 274 | not run |
| `test_calc_skeleton` | not run | 630 | not run |
| `test_drag_abort_backup_1716` | not run | 113 | not run |
| `test_ase_campaign_1462` | 177 | not run | not run |
| `test_ase_campaign_gui_1464` | 78 | not run | not run |
| `test_ase_conv_gui_1460` | 45 | not run | not run |
| `test_ase_cosim` | 342 | not run | not run |
| `test_ase_cosim_sentence_and_tran_wrap_1949` | 8 | not run | not run |
| `test_ase_final` | 82 | not run | not run |
| `test_ase_final_gf180` | 35 | not run | not run |
| `test_ase_netlist_display` | 5 | not run | not run |
| `test_ase_number_reader_decimal_1931` | 24 | not run | not run |
| `test_ase_number_readers_1941` | 37 | not run | not run |
| `test_ase_optexport` | 70 | not run | not run |
| `test_ase_options_1437` | 75 | not run | not run |
| `test_ase_optsheet_1441` | 72 | not run | not run |
| `test_ase_outputs_eval` | 73 | not run | not run |
| `test_ase_outputs_tabs` | 45 | not run | not run |
| `test_ase_predeck_1439` | 78 | not run | not run |
| `test_ase_print_bracket_0167` | 9 | not run | not run |
| `test_ase_real_sim_1920` | 89 | not run | not run |
| `test_ase_run_seed` | 14 | not run | not run |
| `test_ase_save_device_current_2095` | 7 | not run | not run |
| `test_ase_simwin_variant_1471` | 12 | not run | not run |
| `test_ase_sod_case` | 53 | not run | not run |
| `test_ase_trnoise_gui_1467` | 19 | not run | not run |
| `test_ase_variant_1470` | 80 | not run | not run |
| `test_gf180_ase_defaults` | 18 | not run | not run |
| `test_op_annot` | 486 | not run | not run |
| `test_op_dump_altshow` | 71 | not run | not run |
| `test_rdw_seam_1245` | 49 | not run | not run |
| `test_wave_viewer` | 59 | not run | not run |

* **One red, older than the item and by text**: `test_ase_simreg_0931` row S12 ("Seen beside").
* `skip:` lines: every one names its arm (no display, or no session log on this arm); none names a missing
  simulator: both were found on every run of the item's suite.
* `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. `tclsh
  /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15h`: no duplicate, no stray entry, the quiz bank
  complete. `info complete` is 1 for the four Tcl files I changed or wrote.
* `test_ase_optier_0963` was run without a display only, as briefed.

### Seen beside

* **`test_ase_simreg_0931`, row S12, is red on this copy on both arms, by text, and older than the item.**
  The row wants one line of `src/ase.tcl` that holds `ase::sim_apply_choice $state`; the file of the copy's
  base holds two (`git show HEAD:src/ase.tcl`; the second passes `0`). The main tree's `0db0b33c3` mends the
  row (it leaves the asking call out of the count); by that count my file gives one line, between the lines
  the row orders it with. This pass adds and moves no such line. Its other 117 checks pass.
* **Stock and the fork both: `.options autostop` with no `.meas` card** says `Option autostop is not
  available, ignored!` and then ends the transient after two rows with status 0. And `.options autostop=0`
  leaves the variable set. Both are the simulator's; the first is why the deck's text is read too.
* **The form of Outputs > `Measurements…` shows an empty Value cell after a failed run** where the Measures
  tab says `Run failed (exit 1); see the log` (older; row W-4 does not pin the empty cell). The tab's column
  still cuts the sentence at `Run failed (e` at its first width (the first pass's F3).
* Nothing else red: no suite of the family but the row above; no `TIMEOUT`; no guard wait.

### What I did not drive in the user's form, door by door

* **The look** (`## Cards`) was run by script through the start line itself on a private display under
  openbox, at 1920x1080 and 1366x768 (`p1/look/rehearse.r*.txt`, `p1/look/pics/`): the key Alt+F5 and File >
  `Quit Xschem` were generated events, not a hand's. Nothing was shown on the user's screen.
* **The benches that end themselves** (section F) are run by `ase::run_existing` with no window; in the
  window only the failing bench and the twin were run (section W), by Simulation > `Run`.
* Not driven at all: a campaign point over such a bench, the optimizer's export, `Netlist and Run` on a drawn
  sheet (the bench is a netlist on disk), Setup > `Simulators…` (the suite puts each simulator in force
  through the registry's own procs), Simulation > `Stop` over a bench of this suite (a stopped run's words
  are held from a failed run's output with its `RUN-FAILED` line taken out, and by the Stop suites of the
  family).
* **The option in a file the netlist includes**: no row; the run-time arm is held by the option in a
  start-up file of the run folder (F-4), which the text cannot see either.
* **A build that states its features and leaves the status at 0 behind a `resume`**: none was run by me
  (the driver's hand decks of 06:04 met one; `/home/analog/gbs15/R15/ckpt868/`).
* The two suites that name the deck writer and are not registered (`test_cosim_golden_e2e`,
  `test_sim_run_profile`) were not run; `test_ase_optier_0963` only without a display, as briefed.

### What the driver must decide

1. **The four sentences of a failed run** (choice 1): a card of the page, as ruled.
2. **`autostop=0` and a comment that holds the word withhold the test** (choice 4), and **any `stop` line of
   any enabled row withholds it for every transient of the deck** (choice 3): both err to the side the rule
   names (no test), at the cost of the stock fault staying for such benches.
3. **The corner of choice 6** (the option where ASE-L cannot read it AND no `.meas` card): on stock that
   two-row run now reads failed; before the item it read complete. The simulator itself says the option is
   "ignored" and still obeys it. Closing it means no test wherever a start-up file or an include may hold the
   word, which ASE-L cannot know at render time; I left it as a Limit of the issue file.
4. **Ruling 1 (c) and an older fork build** (choice 5): as ruled, and said because the build of 06:04 was one.
5. **The issue file's open points keep their numbers**: 1 and 3 are closed in place, 2 stands as worded
   with the table, and 4 is new (the transient that never ends on stock, with ruling 7's line); the stamp
   says `open=2`. If the never-ending transient is to have a file of its own, point 4 goes there.
6. `test_ase_simreg_0931` S12 (seen beside): nothing for this item; the join onto the main tree's head cures it.

### Join

* `src/ase.tcl`: `ckpt_end_test` has five arguments and one caller (`render_deck`); two new procs in the
  adapter's namespace; one new branch in `ase::ckpt_report`. No proc of mine names a file of the run folder
  beyond what `ase::ckpt_report` already did (it asks the adapter's `raw_file`), so row SVR-D1's list of
  `test_ase_saved_results_1705` gains nothing (the suite passes on three arms).
* `src/startup_quiz_bank.tcl`: the entry `ase-transient-in-pieces-that-fails` changed its words and its proof.
* `tests/run_regression.tcl`: as after the first pass (one line in each list).
* The issue file's stamp names `4a341bf48`; `NUMBERING.md` does not name 2353 in this copy (not mine to edit).

### About my own runs in this pass

* **The fork build**: sha256 begins `3a8b070cae2406ca`, the file staged at 12:09:06, at the start (12:19)
  and at the end (12:53) of the pass; every link figure of this section is of that build. I wrote nothing in
  any ngspice tree and ran only the file behind the link and `/usr/bin/ngspice` (45.2).
* **Starts**: 19 simulator runs by hand (`r1/hand.sh`: no display, input from the null device, a `timeout`,
  `ulimit -v 4194304`, a start-up file of my scratch with `set num_threads=2`); 139 suite starts through
  `r1/runq.sh` (`run_suites.sh` on a private display or with none; the verdict files are `r1/runs/*.verdict`);
  eight starts of the look through its own start line and `tests/headless/gated_xschem.sh` on a private
  display (the first four found that the Tools menu holds no entry for the Command window; the last four are
  the rehearsal of `## Cards`). One process tree at a time; nothing by hand while a chain ran.
* **The guard** (`ok_to_run.sh` before every start): no wait in this pass (no line of it in any verdict file).
* **Reds along the way that were mine**: the first build of this pass lost the test of a deck's SECOND long
  transient (the deck's own line `if $?autostop = 0` above the first one's test was read as the option): row
  D4 caught it, the question mark is now excluded, mutant `mQ` holds it. A window row of mine was first
  written to a wrong expectation (two reds on the display arm, mended in the row; what it holds now was
  measured first).
* **A last edit of `src/ase.tcl` at 12:45:58**: one sentence of the comment above `ckpt_end_test` reworded
  (no code). After it: the item's suite on three arms (55, 65, 65), `test_ase_core` and `test_startup_quiz`
  again, mutant `mN`, and the suites that name the deck writer. The eight mutants before it were made from
  the file with the old sentence.
* `TMPDIR=/home/analog/t15/h` on every start; it held eight `Xschem.log*` files of the look, removed by
  their names; it is empty. Newest `/tmp/Xschem.log*`: `2026-12-17 20:36:51` at the start and at the end.
  Autosave files in the copy: 0 and 0. `git status --short`: three files changed, three new, as before the
  pass. `df -h /mnt/c`: 189G free at the start, 188G at the end. The large results and checkpoint files of
  the kept run folders under `r1/` were removed (by `find` under my own folder for the two names); `r1/`
  holds 34M: the hand decks and their outputs, the decks and logs of the red and green runs, the share
  folders of the mutants (`python3 r1/mk_mut.py` makes them again), the files as they stood before the pass
  (`r1/snap/`).
* No `kill`, `pkill` or `killall`; no TaskStop; no sub-agent; nothing written outside the copy, `r1/`,
  `p1/look/` and the temp folder; no permission check refused a step; nothing committed.
* **Clock**: 12:15:56 to about 12:58 by `date`, about 42 minutes of the 120, none of them at the guard.

## Second repair pass (18 December)

By the builder, in the same copy (`/home/analog/g15h`, nothing committed), started 13:27:45 by `date`. The
brief was `prompts/H2r.md`; the driver's rulings 9 to 13 are the section "After the closing read of the
repair pass" of `rulings15_H.md`, the closing reader's report `/home/analog/gbs15/driver/verify15_Hc.md`.
Everything measured in this pass is in `/home/analog/gbs15/R15/H/r2/` (named `r2/` below); the look in
`p1/look/` (`q*`). The files as they stood before this pass are in `r2/snap/` (`src/ase.tcl` md5 begins
`6391da4177f1`, the reader's figure).

**The binary behind the user's link was replaced at 13:57:30, during this pass** (the driver's word; sha256
begins `3a8b070cae2406ca`, staged 12:09:06, before, and `1918e0bd7ca9f5c5` after; `--features` unchanged).
Of the first build: the red-first runs, the points "before the item", every mutant, the six rehearsals of
the look, the family without a display. The family on a display ran across the change: the suites of
`r2/runs/famd.verdict` that began at 13:59:33 or later are of the second build; `test_ase_plot_outputs` was
running at 13:57:30 and was run again. The action-log arm and the 25 other suites that name the deck
writer are of the second build. No start of mine began between 13:57:25 and 13:57:35 (the one before
began 13:55:32, the next waited at the guard until 13:59:33). **On the second build the item's suite was
run again on its three arms at the end**: 76, 88 and 88 checks, all PASS; what each of the link's runs
left and said, taken from the suite's own notes and compared with the first build's line by line: 20
lines, none differs (`r2/link_a1_nogui.txt` against `r2/link_a2_nogui.txt`).

**Procs changed in this pass** (`src/ase.tcl`): the four procs of the walk of included files,
`ase::run_seed_events`, `ase::run_seed_file_events`, `ase::run_seed_walk`, `ase::run_seed_scan` (one
optional argument each, `judge`; with none every answer is what it was); `ase::ckpt_marker` (a fourth word,
`short`); `ase::ckpt_report` (one more shape of a failed run's line); in the adapter `ckpt_ends_itself` (asks
the walk), `ckpt_end_test` (a sixth argument, the two lines that write the plot; seven more deck lines) and
its call in `render_deck`. **Procs added**: `ase::ckpt_time_text {v}`,
`ase::backend::ngspice::ckpt_own_end_line {kind line}`. `src/ase_window.tcl` is not touched. The tip's
explanation and proof changed; the suite gained the rows named below; the issue file and `## Cards` were
brought up to what is.

### Ruling 9: the included files, by the product's own walk

* **How.** The walk that looks for the seed card (`ase::run_seed_scan` over `ase::run_seed_walk`: an include
  line outside a subcircuit and a library section, a name looked for beside the netlist, three files deep, a
  megabyte a file at most, what a file held kept until its size or time changes) now takes a judge of one
  line in place of the adapter's seed hook, and with a judge it offers the lines of a block of commands too.
  No second walk was written: the include lines, the folders, the depth, the size and the keeping are the
  walk's. `ckpt_ends_itself` hands it the deck above the block of commands the writer opens (the netlist and
  the `.include` lines written from the bench's own list) and `ckpt_own_end_line`: 1 for a line of a block
  that begins with `stop`, and for any line that holds the word `autostop`.
* **Rows, red first** (the reader's two benches and three more; `r2/red_nogui.txt`, `r2/ib_nogui.txt`,
  `r2/a1_nogui.txt`):

  | row (stock) | before the item | before this pass | now |
  |---|---|---|---|
  | F-stock-9: an included file with a block of commands that holds `stop when v(a) gt 0.8` | complete, 2,718 points | FAILED, no results file | complete, 2,718 |
  | F-stock-10: an included file with `.options autostop`, no `.meas` card anywhere | complete, 2 | FAILED, no results file | complete, 2 |
  | F-stock-11: the same block in a file of the bench's own include list | complete, 2,718 | FAILED, no results file | complete, 2,718 |
  | F-stock-12: the block two includes down from the netlist | complete, 2,718 | FAILED, no results file | complete, 2,718 |

  On the link's build the four are complete with the same points in all three states (F-link-9 to 12). Deck
  rows: D20 (six ways: red before this pass), D21 (a file the walk does not read, a device named `stop`, a
  longer word: the test stays), D22 (the judge), D23 (the seed card is found as before, in the netlist and
  in an included file, and not in a block of commands of an included file).
* **What the walk does not read stays with the test, and ruling 10 covers it**: a file four includes down,
  one above a megabyte, one that is not found, a `.lib` section, a file read by `source`, the simulator's
  start-up file.

### Ruling 10 (a): the plot as it stands is written before the test ends the run

* **Measured first on the stock ngspice** (hand decks in ASE-L's shape with the loop's own five lines inside
  the test, `r2/m/h1` to `h3`, `r2/mk_h.py`, `r2/hand.sh`; three simulator starts):
  1. behind the transient that was given up at 100.001 us (two checkpoints passed): the plot holds 100,028
     rows and the file written there holds **100,028 points**, eight variables (the loop's last write held
     80,000);
  2. behind the twin that a `stop` behind an alias ended: the plot holds 2,718 rows and the file holds
     **2,718 points**;
  3. a `let` in front of the `write` makes a ninth variable in the file, so the one vector the deck makes
     stands behind the write. `$&` prints the times as `0.000100001` and `2.71028E-06`.
* **Built: seven deck lines more** inside the branch that ends the run (the issue file shows the block):
  `unset appendwrite`, `remzerovec`, the loop's own `write` to the temporary name and its `shell mv -f`
  (handed over by `render_deck`, so the quoting of a run folder with a blank is the loop's), `set
  appendwrite`, then `let ckend = ...` and the line of (b).
* **Rows**: R-stock-7 (the failing bench: the checkpoint file's points equal the rows the simulator says it
  computed, 100,028; before this pass 80,000: red); K-stock-1 (a `stop` behind an alias: the run reads
  failed and the file holds 2,718 points, as many as the same line written as a `stop` leaves in the
  results file; before this pass no file at all: red). On the link's build the deck has no test: R-link-7
  is a `skip:` line that says so (its guard ends the run, the file holds the last checkpoint, 80,000), and
  K-link-1 holds that the alias bench is the finished run it always was (2,718 points).

### Ruling 10 (b): the deck's line and the Command window's words

* **The deck's line**, before `RUN-FAILED`: `ASE-TRAN-SHORT <time reached> <time asked>`, both in seconds
  (`ASE-TRAN-SHORT 0.000100001 0.0002`), in the style of the loop's own two markers.
* **The two sentences, whole** (`ase::ckpt_report`; the times through `ase::ckpt_time_text`):
  - a reason given (the failing bench, stock): `ase: salvage -- this run failed: its transient ended at
    100.001 us of the 200 us it was asked to run to. Every point computed is kept: the 'Transient Analysis'
    plot at 100028 points, in ckb_ase.raw.ckpt.` and behind it, as before, `ase: the simulator's first error
    line: doAnalyses: TRAN: Timestep too small; time = 0.000100001, timestep = 1.25e-21: trouble with node
    "out"`. No cure is said.
  - no reason given (a `stop` behind an alias, stock): `ase: salvage -- this run failed: its transient
    ended at 2.71028 us of the 200 us it was asked to run to, and the simulator gave no reason. Every point
    computed is kept: the 'Transient Analysis' plot at 2718 points, in ckb_ase.raw.ckpt. If the bench ends
    its transient itself by a line ASE-L does not read, write that line (a 'stop', or the option
    'autostop') into the bench's pre-commands or its netlist: the run is then not judged by its end time.`
    No reason line follows.
  - with an analysis in front whose plot is in the results file, `The analyses that finished before it are
    in the results file.` stands behind the sentence about the points (row S-stock-3).
* Before this pass the two lines were `this run failed: the 'Transient Analysis' plot the simulator was
  filling was kept at 80000 points of an estimated 200000, in ckb_ase.raw.ckpt.` and `this run failed before
  its first checkpoint, so the analysis that was running kept nothing.` Both stay for a run that the
  simulator's own guard ended (the link's build: rows S-link-1, S-link-3, S4).
* **The Stop's three sentences are untouched** (no line of them is in the diff of this pass): rows S-2 on
  both simulators and S5 hold two of them to the letter, `test_ase_core` the third.
* **Rows**: K-stock-2, K-stock-3 (the alias bench: the sentence with the cure, no reason line, the time is
  the time the `stop` fired), S-stock-1, S-stock-3 (the failing bench: where it ended, every point, the
  reason beside it, no cure), S6, S7 (the two shapes from an output alone), S8 (a line of that name with
  one number, or inside a longer line, is not read), K4 (the time's text), and in the window W-stock-5
  (`Status: Error`, the long line once, no reason line) and W-link-5 (`Status: Ready`).

### Rulings 11 and 12

* **F3c: not cured; one Limit in the issue file** ("Under `.options interp` the loop of pieces itself can
  end a good transient at a checkpoint, on the stock ngspice", with the pointer to issue 2356), one
  paragraph above `ckpt_end_test`, and the sentence about the option in the issue file's measures now ends
  "Not every transient under that option does, on the stock ngspice". The reader's table
  (`/home/analog/gbs15/R15/Hv/c1/out/pcN.*.txt`):

  | bench (the twin, nothing fails) | stock before the item | stock after | link, both trees |
  |---|---|---|---|
  | a pulse source with 10 ps edges every 1 us, `tran 1n 250u` | complete, 50,000 rows to 49.999 us | FAILED, no results file | complete, 250,001 rows |
  | the same, `tran 10n 2.5m` | complete, 100,000 rows to 1 ms | FAILED | complete, 250,001 rows |
  | no pulse, `tran 1n 250u` with a maximum step 0.5n | complete, 100,000 rows to 100 us | FAILED | complete, 250,001 rows |
  | the pulse without the option | complete, 256,664 rows to 250 us | the same | the same |

  One hand run of mine of the first bench in ASE-L's shape with the test as it stands now (`r2/m/h4`,
  stock): the loop ends at its first checkpoint (two `Note: Stop condition has to fit the interpolated time
  data!`), the test writes the file with **50,000 points** and says `ASE-TRAN-SHORT 4.9999E-05 0.00025`,
  status 1; without the option (`r2/m/h5`) the run is complete with 256,664 rows. So such a run now keeps
  its rows and says where it ended; the sentence it gets is the one with the cure, which does not fit it
  (choice 4 below).
* **F4c, F5c: nothing built.** **F6c**: `## Cards` says the first line is dark red and the two below it
  red (read off the Command window's tags in the rehearsal: `note`, `error`, `error`).

### Every choice of mine that a designer can see

1. The words of the two sentences above, and that the cure names the two words in single quotes.
2. A time is said with its unit and six figures at most (`100.001 us`, `2.5 ms`), not as the simulator
   prints it.
3. The Simulation Log of such a failed run gains two lines above `RUN-FAILED`: `binary raw file
   "<run folder>/<cell>_ase.raw.ckpt.tmp"` (the simulator's, for the write) and the deck's `ASE-TRAN-SHORT`
   line.
4. **The cure is said wherever the deck's test ended the run and no reason line is found.** That is also a
   transient the loop ended at a checkpoint under `.options interp` on stock, and a bench with no such line
   at all whose simulator stopped short in silence: there the sentence is conditional ("If the bench
   ends ...") and names a cure that is not theirs.
5. After a run that the test ended, the checkpoint file holds the whole plot as computed, also where no
   checkpoint had been passed (2,718 points in the alias bench; before this pass: no file).
6. On a build that states its features nothing of this is seen: its guard ends the run, the file holds the
   last checkpoint (80,000 points in the bench) and the line is the one of before this pass.
7. In an included file, as in the netlist, the word `autostop` anywhere (also `autostop=0`, also in a
   comment line) and a `stop` line in a block of commands withhold the test of every transient of the deck.
8. An included file the walk does not read leaves the test in the deck (and then choice 5 and the cure).
9. An `.include` line inside a block of commands is followed too (the walk's own rule for a dot card in a
   block).

### The rows, and how each was seen red

Red = the suite as it stands on the copy as it stood before this pass (`r2/sh/snap`, through
`XSCHEM_SHAREDIR`): `--nogui` **17 FAILED of 76**, display **18 FAILED of 88** (`r2/runs/red.verdict`,
`r2/red_nogui.txt`, `r2/red_disp.txt`). Red there: D1 (the test's lines), D17 (the proc's arguments), D20
(the included files), D22 (the judge), R-stock-7 (every point kept), F-stock-9 to 12 (FAILED with no
results file), K-stock-1 to 3 and K4, S-stock-1, S-stock-3, S6, S7 (the words), and on a display
W-stock-5. Green there, as they must be: every row of the link's build, the failing bench and the twin
(R-1 to R-6), the eight benches that end themselves by a word the first repair pass read (F-1 to F-8 on
both), the Stop's words (S-2, S5), D21, D23, S8.
On the copy as it stands: `--nogui` **76**, display **88**, `--logdir` **88**, all PASS.
The twin's results file and every deck of the link's build are untouched by this pass: the only deck
lines that moved are the seven inside the test's branch (stock), and the test's branch is not taken by a
run that finishes.

### Mutants (each a share folder with one change of `src/ase.tcl` as it stands, `r2/mk_mut.py`, `r2/muts.py`; the suite on `--nogui`, of 76)

| mutant | what is taken out | red rows (`r2/mut_<name>.txt`) |
|---|---|---|
| `mW` | the walk of the included files is not asked | D20 F-stock-9 F-stock-10 F-stock-11 F-stock-12 |
| `mK` | the plot is not written before the run is ended | D1 R-stock-7 K-stock-1 K-stock-2 |
| `mCa` | the cure is said always | S-stock-1 S-stock-3 S7 |
| `mCn` | the cure is said never | K-stock-2 S6 |
| `mT` | the deck's line of a short transient is not read | K-stock-2 S-stock-1 S-stock-3 S6 S7 |
| `mJ` | a line outside a block that begins with `stop` counts | D21 D22 |
| `mA` | the option is looked at neither in the deck's text nor at run time | D1 D2 D15 F-stock-3 F-stock-4 |
| `mA1` | ... not in the deck's text | D15 |
| `mA2` | ... not at run time | D1 D2 F-stock-4 |
| `mB` | a `stop` line among the bench's own command lines is not looked at | D13 F-stock-6 F-stock-7 K-stock-1 |
| `mC` | the test is written for every executable | D18 D19 K-link-1 S-link-1 S-link-3 |
| `mM` | the margin is of the print step alone | D9 D11 R-stock-5 |
| `mS` | a failed run has no words of its own | K-stock-2 S-stock-1 S-stock-3 S-link-1 S-link-3 S4 S6 S7 S8 |
| `mQ` | the deck's own question `$?autostop` counts as the option | D4 D22 |
| `mN` | a row whose numbers cannot be read is not passed over | D17 |

Against the first repair pass's table: with the walk in the code, the option on a card of the netlist is
seen twice (the deck's text and the walk), so `mA` and `mA1` turn fewer rows red than they did; and `mC` is
now seen by three RUN rows of the link's build (the alias bench and the two lines of the failing bench).
K-stock-1 is red under `mB` because its comparand is the points of F-stock-6.

### Runs on the copy as it stands at the end of the pass

By `r2/runq.sh` (each suite one start of `tests/headless/run_suites.sh` behind the guard, niced, on a private
display or with none); the figure is the suite's own count of checks, the last run of each arm. In order:
the family of 43, the five more suites that name the walk's procs, three suites of the reader's display
list, and the 25 other registered suites that name the deck writer (those without a display only). In
all: 73 suites without a display, 50 on one (every suite of the family but `test_ase_optier_0963`), 20 on
`--logdir` (the item's suite, the tip's, the nine that name a proc the item calls, the six that name the
walk's procs, three neighbours).

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_ase_accuracy_preset_2333` | 82 | 114 | 114 |
| `test_ase_campaign_relative_include_1929` | 34 | 38 | 38 |
| `test_ase_campaign_says_why_1947` | 7 | 17 | not run |
| `test_ase_campaign_stop_and_front_1946` | 18 | 38 | not run |
| `test_ase_campaign_stop_entries_1965` | 9 | 30 | not run |
| `test_ase_campaign_while_running_1939` | 13 | 22 | not run |
| `test_ase_checkpointed_tran_that_fails_2353` | 76 | 88 | 88 |
| `test_ase_converge_1459` | 77 | 77 | not run |
| `test_ase_core` | 698 | 698 | 698 |
| `test_ase_dc_param_sweep` | 59 | 73 | not run |
| `test_ase_defas_caution_2324` | 7 | 27 | not run |
| `test_ase_dialogs` | 38 | 408 | 408 |
| `test_ase_effective_1442` | 102 | 102 | not run |
| `test_ase_events_1465` | 88 | 88 | not run |
| `test_ase_features_switch_2332` | 85 | 93 | 93 |
| `test_ase_global_options_2283` | 123 | 206 | not run |
| `test_ase_global_unit_rule_2322` | 13 | 43 | not run |
| `test_ase_log_last_line_names_the_door_2014` | 4 | 13 | not run |
| `test_ase_meas_1443` | 117 | 117 | not run |
| `test_ase_meas_in_measures_1768` | 122 | 189 | not run |
| `test_ase_optier_0963` | 111 | not run | not run |
| `test_ase_plot_outputs` | 131 | 295 | not run |
| `test_ase_preflight` | 381 | 381 | 381 |
| `test_ase_probe_deck_1724` | 230 | 230 | 230 |
| `test_ase_saved_results_1705` | 85 | 98 | 98 |
| `test_ase_simcaps_0948` | 211 | 211 | 211 |
| `test_ase_simreg_0931` | **1 FAILED** of 118 | **1 FAILED** of 118 | not run |
| `test_ase_sp_1452` | 73 | 73 | 73 |
| `test_ase_stopped_run_and_exit_1964` | 15 | 20 | not run |
| `test_ase_tran_temp_schedule_2334` | 98 | 125 | 125 |
| `test_ase_trnoise_1466` | 91 | 91 | 91 |
| `test_ctrl_w_asks_while_bench_runs_2200` | 2 | 21 | not run |
| `test_home_isolation` | 123 | 123 | not run |
| `test_issue_stamp` | 102 | 102 | not run |
| `test_no_untitled_litter` | 30 | 31 | not run |
| `test_noise_run_plots_2147` | 64 | 88 | 88 |
| `test_registered_banner_1626` | 10 | 10 | not run |
| `test_run_log_lines_passed_over_2325` | 21 | 21 | not run |
| `test_simulate_stop_line_2054` | 3 | 7 | not run |
| `test_startup_quiz` | 833 | 918 | 918 |
| `test_stopped_form_line_sentence_2255` | 5 | 5 | not run |
| `test_tab_line_that_makes_none_stops_replay_2252` | 12 | 38 | not run |
| `test_way_down_that_stays_stops_replay_2253` | 11 | 17 | not run |
| `test_ase_optsheet_1441` | 72 | 105 | 105 |
| `test_ase_predeck_1439` | 78 | 78 | 78 |
| `test_ase_real_sim_1920` | 89 | 93 | 93 |
| `test_ase_run_seed` | 14 | 14 | 14 |
| `test_ase_trnoise_gui_1467` | 19 | 65 | 65 |
| `test_calc_skeleton` | not run | 630 | not run |
| `test_drag_abort_backup_1716` | not run | 113 | not run |
| `test_rdw_window_1245` | 216 | 274 | not run |
| `test_ase_campaign_1462` | 177 | not run | not run |
| `test_ase_campaign_gui_1464` | 78 | not run | not run |
| `test_ase_conv_gui_1460` | 45 | not run | not run |
| `test_ase_cosim` | 342 | not run | not run |
| `test_ase_cosim_sentence_and_tran_wrap_1949` | 8 | not run | not run |
| `test_ase_final` | 82 | not run | not run |
| `test_ase_final_gf180` | 35 | not run | not run |
| `test_ase_netlist_display` | 5 | not run | not run |
| `test_ase_number_reader_decimal_1931` | 24 | not run | not run |
| `test_ase_number_readers_1941` | 37 | not run | not run |
| `test_ase_optexport` | 70 | not run | not run |
| `test_ase_options_1437` | 75 | not run | not run |
| `test_ase_outputs_eval` | 73 | not run | not run |
| `test_ase_outputs_tabs` | 45 | not run | not run |
| `test_ase_print_bracket_0167` | 9 | not run | not run |
| `test_ase_save_device_current_2095` | 7 | not run | not run |
| `test_ase_simwin_variant_1471` | 12 | not run | not run |
| `test_ase_sod_case` | 53 | not run | not run |
| `test_ase_variant_1470` | 80 | not run | not run |
| `test_gf180_ase_defaults` | 18 | not run | not run |
| `test_op_annot` | 486 | not run | not run |
| `test_op_dump_altshow` | 71 | not run | not run |
| `test_rdw_seam_1245` | 49 | not run | not run |
| `test_wave_viewer` | 59 | not run | not run |

* **One red, older than the item and by text**: `test_ase_simreg_0931` row S12 ("Seen beside").
* `test_ase_optier_0963` (without a display only, as briefed) is 111 after its row E5e was brought up to
  the deck; at its first run in this pass it was 1 FAILED of 111 by that row.
* `skip:` lines: every one names its arm (no display, or no session log on this arm), but one of the
  item's suite on every arm: `skip: R-link-7`, which says that the link's build states its features and
  that its checkpoint file holds the last checkpoint. None names a missing simulator.
* `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. `tclsh
  /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15h`: no duplicate, no stray entry, the quiz bank
  complete. `info complete` is 1 for the four Tcl files I changed.

### Seen beside

* **`test_ase_simreg_0931`, row S12: red on this copy on both arms, older and by text**, as in the first
  repair pass's section (the copy's base holds the two lines the row counts; the main tree's `0db0b33c3`
  mends the row). This pass adds and moves no such line; its other 117 checks pass.
* **`test_ase_optier_0963`, row E5e, went red by this pass and was brought up to it** ("What the driver
  must decide", 4): it is the one row outside the item's suite that counts the deck lines ruling 10 (a)
  adds to. The suites that read the loop's lines by position (`test_ase_core`, `test_ase_trnoise_1466`,
  `test_ase_saved_results_1705`, `test_ase_effective_1442`) pass unchanged.
* **Under `.options interp` on stock the sentence with the cure is said to a bench that has no line to
  write** (ruling 11's bench, my hand run `r2/m/h4`): choice 4.
* The simulator prints `binary raw file "<...>.ckpt.tmp"` for the test's write, as it does for every
  checkpoint; the Simulation Log shows it one line above the deck's own.
* Nothing else red; no `TIMEOUT`; no guard wait.

### What I did not drive in the user's form, door by door

* **The look** (`## Cards`, seven steps now) was run by script through the start line itself on a private
  display under openbox, at both sizes (`p1/look/rehearse.q*.txt`, `p1/look/pics/q*`): the failing bench on
  stock at 1920x1080 and 1366x768, on the fork at 1366x768, the twin at 1920x1080, the alias bench on stock
  at both sizes. The key Alt+F5 and File > `Quit Xschem` were generated events, not a hand's. The alias
  bench on the fork was not run in the look (row W-link-5 runs it in a session window). Nothing was shown
  on the user's screen.
* **The benches with included files** (F-9 to F-12) are run by `ase::run_existing` with no window.
* Not driven at all: a campaign point over such a bench, the optimizer's export, `Netlist and Run` on a
  drawn sheet, Setup > `Simulators…`, Simulation > `Stop` over a bench of this suite.
* **Not run by a simulator**: the test's write in a run folder with a blank in its name (the two lines are
  the loop's own, D1 holds them equal in a plain folder); an included file above a megabyte and a `.lib`
  section with the word (D21 holds a file four includes down and one that is not there).
* **Not opened after the run**: the checkpoint file the test wrote (its header was read: plot name, points,
  variables; its data was not plotted).

### What the driver must decide

1. **The two sentences** (choice 1) and the time's form (choice 2): cards of the page.
2. **Choice 4**: under `.options interp` on stock, and wherever a simulator stops short in silence, the
   sentence names a cure that is not that bench's. A second sentence for a bench with the option `interp`
   in sight would be a few lines; I built none, because ruling 11 leaves the loop to issue 2356.
3. **Choice 6**: the two simulators now keep different amounts after the same fault (stock every point,
   the link's build the last checkpoint). The guard's branch could write the plot the same way; not asked,
   not built.
4. **A row of another suite was changed**: `test_ase_optier_0963` E5e counts the `write` lines of a deck
   with a transient in pieces (three) and its `shell mv -f` lines (one); ruling 10 (a) adds one of each for
   a simulator that states no features, which that suite's fixture is. The row now expects four and two,
   with a sentence above it; its point (no device list on any write but the operating point's) holds.
5. **My hand-back of the first repair pass said "41 on display". That figure was wrong: 35 suites of the
   family ran on a display then** (the table of that section shows it suite by suite). In this pass 42 of
   the 43 ran on a display (all but `test_ase_optier_0963`).

### Join

* `src/ase.tcl`: `ase::run_seed_events`, `ase::run_seed_file_events`, `ase::run_seed_walk` and
  `ase::run_seed_scan` have one more optional argument (last); a caller that gives none gets what it got.
  `ckpt_end_test` has six arguments and one caller. No proc of mine names a file of the run folder: the
  two lines are made in `render_deck`, where the loop's are (row SVR-D1 of `test_ase_saved_results_1705`
  passes on three arms).
* `tests/headless/test_ase_optier_0963.tcl`: row E5e (point 4 above).
* `src/startup_quiz_bank.tcl`: the entry `ase-transient-in-pieces-that-fails`: explanation (419 characters)
  and proof.
* `tests/run_regression.tcl`: as after the first pass.
* The issue file's stamp is unchanged (`open=2`); it names issue 2356 in one Limit, which this copy's
  `NUMBERING.md` does not hold yet.

### About my own runs in this pass

* **The fork build**: sha256 begins `3a8b070cae2406ca` (staged 12:09:06) at the start; replaced at 13:57:30,
  `1918e0bd7ca9f5c5` at the end (the head of this section says which runs are of which). I wrote nothing in
  any ngspice tree and ran only the file behind the link and `/usr/bin/ngspice` (45.2).
* **Starts**: five simulator runs by hand, all on stock (`r2/hand.sh`: no display, input from the null
  device, `timeout 120`, `ulimit -v 4194304`, `HOME` a scratch home of mine with `set num_threads=2` in
  its start-up file and the same file in the deck's folder); 167 suite starts through `r2/runq.sh`
  (`run_suites.sh` on a private display or with none; `r2/runs/*.verdict`); six starts of the look through
  its own start line and `tests/headless/gated_xschem.sh` on a private display (`r2/look_reh.sh`; my first
  loop ran one of six because the start line read the list, mended with input from the null device). One
  process tree at a time; nothing by hand while a chain ran.
* **The guard** (`ok_to_run.sh` before every start): one wait, `ok_to_run: waited 120 s` in
  `r2/runs/famd.verdict` (13:57:33 to 13:59:33, the driver's hold while the binary was replaced).
* **Reds along the way**: the suite of this pass was green on the copy at its first run on each arm. One
  row of another suite went red by the change and was brought up to it (`test_ase_optier_0963` E5e), and
  that suite was run again (111).
* `TMPDIR=/home/analog/t15/h` on every start; it held the look's `Xschem.log*` files, removed by their
  names; it is empty. Newest `/tmp/Xschem.log*`: `2026-12-17 20:36:51` at the start and at the end.
  Autosave files in the copy: 0 and 0. `git status --short`: four files changed (the fourth is
  `tests/headless/test_ase_optier_0963.tcl`), three new. `df -h /mnt/c`: 186G free at the start, 186G at
  the end. The large results and checkpoint files of the kept run folders under `r2/` and `p1/look/` were
  removed (by `find` under my own folders for the two names); `r2/` holds 50M.
* No `kill`, `pkill` or `killall`; no TaskStop; no sub-agent; nothing written outside the copy, `r2/`,
  `p1/look/` and the temp folder; no permission check refused a step; nothing committed.
* **Clock**: 13:27:45 to about 14:16 by `date`, about 48 minutes of the 90, two of them at the guard.

## Third pass (18 December)

By the builder, in the same copy (nothing committed), started 14:15:41 by `date`. The brief was
`prompts/H3r.md`; the driver's ruling 14 is the pass (the section "After the second repair pass" of
`rulings15_H.md`), 15 and 16 are papers. Everything measured is in `/home/analog/gbs15/R15/H/r3/` (`r3/`);
the files as they stood before the pass in `r3/snap/`. **The link's build of every run of this pass is the
one of 13:57:30 (sha256 begins `1918e0bd7ca9f5c5`)**, at the start and at the end.

**Procs changed** (`src/ase.tcl`): `ase::ckpt_report` (the deck's line may carry a third word; a third shape
of the line of a failed run), `ase::backend::ngspice::ckpt_end_test` (the word on the deck's line).
**Procs added**: `ase::backend::ngspice::ckpt_interp_set {state deck}`, `ckpt_interp_line {kind line}`. The
walk of included files is asked with that second judge; nothing of the walk moved. The tip is unchanged
(its proof's fragments stand; `test_startup_quiz` 833 without a display). The suite gained D24 to D26,
R-8, R-9 and S9; the issue file and `## Cards` (a step 8) were brought up to it.

### What is matched, and what was measured that it must not match

* **Matched**: a line that sets an option or a variable, that is one that begins with `.option`,
  `.options`, `option`, `options` or `set` (any case, blanks in front allowed), and holds `interp` as a
  bare word: a blank in front of it, and behind it the end of the line or another word that is no `=`.
  Read in the deck as far as it is written (every line) and, by the product's walk with this judge, in the
  netlist's and the bench's included files (a `+` line is joined to its card by the walk).
* **Measured on the stock ngspice** (five hand decks of the bench of the closing reader's table in ASE-L's
  shape, `r3/m/`, `r3/mk_i.py`; the bench's loop ends at its first checkpoint under the option, 50,000 rows
  to 49.999 us):

  | the bench holds | the run | matched |
  |---|---|---|
  | `.options interp` (the second pass's run, `r2/m/h4`) | short: 50,000 rows, the test ends it | yes |
  | a pre-command `option interp` | short: 50,000 rows | yes |
  | a pre-command `set interp` | short: 50,000 rows | yes |
  | `.options interp=0` | whole: 256,664 rows, complete | no |
  | `.options interp=1` | whole: 256,664 rows, complete | no |
  | no option; a node named `interp`, a comment with the word, `Rinterp_load`, a pre-command `echo interpolated`, the run folder named `interp` (so the deck's own `write` lines hold `/interp/`) | whole: 256,664 rows, complete | no |

  So the word with a value is not the option on this simulator, and the reading passes over it; that is
  the one difference from the reading of `autostop`. Row D25 holds each "no" of the table, D26 the judge
  line by line, D24 each "yes" and the card of an included file.
* A word the reading takes: `set x interp`. Measured by the closing reader on the stock ngspice: the simulator
  sets both words, and the run is cut at 50,000 rows as with `set interp`.

### The sentence, whole

`ase: salvage -- this run failed: its transient ended at 49.999 us of the 250 us it was asked to run to, and
the simulator gave no reason. Every point computed is kept: the 'Transient Analysis' plot at 50000 points,
in ckb_ase.raw.ckpt. The bench sets the option 'interp', with which this ngspice can end a transient that
is run in pieces at a checkpoint: take the option out and run again.`

The deck's line is then `ASE-TRAN-SHORT 4.9999E-05 0.00025 interp`. Where the simulator gave a reason the
reason is quoted and nothing of the option is said (S9, second case); a line with two words is read as
before (S6, S7, K-stock-2, S-stock-1 are unchanged and green before and after); a third word that is not
`interp` is read as a line with two. The comment above the end test, the one in `ase::ckpt_report`, the
one above `ckpt_interp_set` and the issue file's Limit say that issue 2356 cures the loop and takes the
word and this shape out again.

### Rows, red first; the suites; the mutants

* **Red on the code before this pass** (`r3/sh/snap`): `--nogui` **5 FAILED of 83**, display **5 FAILED of
  95**: D24 (the third word), D26 (the judge), R-stock-8 (the bench of the table run by ASE-L: failed, the
  checkpoint file holds the 50,000 rows the plot had, the deck's line with the word), R-stock-9 (the
  sentence: before this pass it named the cure for a bench's own `stop`), S9. Green there and now: every
  row of the two other shapes, and R-link-8 (the link's build runs the bench whole: 250,001 rows).
* **On the copy as it stands**: the item's suite **83 / 95 / 95**, all PASS (`r3/runs/a1.verdict`).
  Without a display, all PASS (`r3/runs/oth.verdict`): `test_ase_optier_0963` 111, `test_ase_core` 698,
  `test_ase_preflight` 381, the suites that name the seed walk's procs (`test_ase_real_sim_1920` 89,
  `test_ase_run_seed` 14, `test_ase_trnoise_1466` 91, `test_ase_campaign_relative_include_1929` 34,
  `test_ase_optsheet_1441` 72, `test_ase_predeck_1439` 78, `test_ase_trnoise_gui_1467` 19),
  `test_startup_quiz` 833, `test_ase_saved_results_1705` 85. The tip and the sentences it quotes did not
  move, so the tip's suite was not run on its other two arms. `issue_stamp.tcl`: ok (0 problems);
  `check_lists.tcl`: clean. No whole regression.
* **Mutants** (`r3/muts.py`, `--nogui`, of 83): the writer never says the option, D24 R-stock-8 R-stock-9;
  the report does not read the word, R-stock-9 S9; the word counts in any line, D25 D26; the word with a
  value counts, D25 D26; the included files are not read for the option, D24.
* **The look**: step 8 of `## Cards` (`start.sh stock pulse`), run by script on a private display at
  1366x768 and 1920x1080 (`p1/look/rehearse.t*.txt`): `Status: Error` on red, the log's last five lines
  and the dark red line as the card quotes them; the failing bench once more at 1366x768, as the card says.
  Not by a hand; the fork's `start.sh pulse` not run in the look.

### Choices of mine that a designer can see

1. The words of the third sentence ("this ngspice", "take the option out and run again").
2. The option is read only as a bare word on an option line: `interp=1` gets the other cure, and on this
   simulator it is not the option.
3. The option set where no reading sees it (a start-up file, a file the walk does not read) gets the
   sentence with the cure for a bench's own `stop`.
4. A bench that sets the option AND ends its transient by a word no reading sees gets the option's
   sentence, which is then the wrong one of the two.
5. The Simulation Log's line of such a run ends with the word `interp`.

### About my own runs

22 suite starts through `r3/runq.sh`, five simulator runs by hand on stock (`r3/hand.sh`, as in the second
pass), three starts of the look (`r3/look_reh.sh`); every start behind the guard, niced, one process tree
at a time, a private display or none; no guard wait. `TMPDIR` held three `Xschem.log*` files of the look,
removed by name; it is empty. Newest `/tmp/Xschem.log*` `2026-12-17 20:36:51` before and after; autosave
files 0 and 0; `git status --short` as before the pass (four changed, three new); `df -h /mnt/c` 186G
free. Large result files under `r3/` and `p1/look/` removed (my own folders only); `r3/` holds
22M. Nothing started in or read from `/home/analog/g15opt` or `/home/analog/g15k2`. No `kill`, no
TaskStop, no sub-agent, no refused step, nothing committed. Clock: 14:15:41 to about 14:25, about
9 minutes of the 35.
