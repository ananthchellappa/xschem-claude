# R7-C: a wait marks and unmarks the same window (the stuck tab); xschem ends the simulator of a running point; a run stopped by hand reads stopped

Seventh round, item C. Issues **1963** and **1964** (both used). Copy `/home/analog/g7c` at
`ec5d5d852`, nothing committed. Probes and logs: `/home/analog/gbs15/R7/C/`. A first cut (7
December 2026, 17:18 to 18:10) and a second pass after the second reader's report
`/home/analog/gbs15/driver/verify7_C.md` (18:54 to 19:25). This paper describes the last
state; the second pass is told first.

## Second pass: procs and C functions changed or added in it (full names)

Changed (C): `exit_kill_now()` (asks `waitpid` before any signal, empties each slot as it reads
it), `main()` (installs `hup_handler()` for a hang-up unless a hang-up is ignored) in
`src/main.c`; `xwin_exit()` in `src/xinit.c` (one line: empties the list); the `get` arm of the
dispatcher in `src/scheduler.c` (`xschem get exit_kill_pids`).
Added (C): `exit_kill_get()`, `hup_handler()` (`src/main.c`); one prototype in `src/xschem.h`.

Changed (Tcl): `execute_fileevent` (`src/xschem.tcl`: forgets the id before it closes the pipe;
hands on `execute(ownexit,last)`); `property_search`, `color_dim`, `simconf`, `simconf_close`
(`src/xschem.tcl`: the new pair); `ase::campaign_live_point`, `ase::campaign_end_at_exit`,
`ase::run_done` (`src/ase.tcl`); `ase::ui::run_finished` (`src/ase_window.tcl`).
Added (Tcl): `exit_kill_tell`, `exit_kill_add`, `exit_kill_forget` (and the array `exit_kill`),
`simconf_unmark` (and the variable `::simconf_waitmark`) in `src/xschem.tcl`;
`ase::last_run_end` in `src/ase.tcl`.

Suites: rows L0, L1, P5, X5, X6, W4 added and row X4 with its road taken out of
`test_ase_stopped_run_and_exit_1964`; rows T7, T8, T9 added to
`test_wait_marks_same_window_1963`. The question `exit-ends-point-simulator` of the quiz says
only what is so.

## Second pass: the reader's points

**1 (HIGH), repaired: nothing is signalled that this xschem did not start.**
- *The number leaves the list when the end is read.* The list is kept by execute id in Tcl
  (`exit_kill`), told to the engine at every change. `execute_fileevent` calls
  `exit_kill_forget $id` on the line before it closes the pipe; that close is where Tcl collects
  the ended process, so the engine's list never holds a number xschem has collected.
  `exit_kill_tell` drops every id whose pipe is gone; `xwin_exit()` empties the engine's list at
  the orderly end. Two points at once no longer share one replaced list (the reader's last
  remark under finding 1): each id is added and forgotten by itself.
- *The identity check, and why a reused number cannot pass it.* `exit_kill_now()` signals a
  number only when `waitpid(pid, &st, WNOHANG)` answers 0. That answer is given only for a child
  of the calling process that has not ended and has not been collected. A number of a process
  xschem did not start answers -1 (`ECHILD`); so does a number xschem has already collected. A
  child that has ended and is not yet collected answers its own number, is collected by that
  call, and is not signalled. While a child is not collected the system gives its number to
  nobody, so a number that answers 0 is the very process that was listed, whatever numbers came
  round meanwhile. (A start time read from `/proc` would need file work in the handler; I did not
  take that road.)
- *Why it is safe where it runs.* `waitpid()` and `kill()` are both on POSIX's list of calls a
  signal handler may make, and nothing else was added to the handler. A status taken by that
  `waitpid()` is missed by nobody: both handlers end xschem on their next lines.
- *What remains open by construction:* a number that is on the list AND has been collected AND
  has since been given to ANOTHER CHILD OF THIS xschem would pass the check. The first bullet is
  what excludes "on the list and collected"; I know of no road that collects a listed process
  without passing `execute_fileevent`.
- *Rows.* X6: a process of the suite's own (`sleep`, not a child of the second xschem) is
  running; its number is put on the second xschem's list beside the simulator's; `kill <pid>` of
  that xschem: the simulator is ended, the other process is still running. **Seen red on the
  first cut** (`r2_1964_cut1_--nogui.log`, `r2_1964_cut1_gui.log`: `{1 1 1 0 0}`: the other
  process was killed). L1: the list holds the point's simulator while it runs and is empty once
  that simulator's end has been read with a wait still open above the campaign's. On the first
  cut L1 is red only because the list cannot be read there (`{0 1 {}}`); the measurement of the
  first cut's stale number is the reader's probe, not this row. `unshare` was not used: X6 does
  not need a private pid namespace.

**2 (MEDIUM 3), done: the plain run.** The comment over `ase::campaign_end_at_exit`, the issue
file and the quiz answer now say what the reader measured (an ordinary run is gone within the
second xschem ends, on both codes; this item does not touch it). Row X4 and its road are taken
out; row L0 states what this item is answerable for: an ordinary run is not on the list of what
ends with xschem. (L0 passes on the first cut too: it fences, it was not seen red.) Open point 3
of issue 1964.

**3 (MEDIUM 4), done: three forms.** `property_search` (Tools > `Search`), `simconf` with
`simconf_close` (Simulation > `Configure simulators and tools`) and `color_dim` (View > `Dim
colors`) mark and unmark the same window through the new pair. Rows T7, T8, T9 do the reader's
steps (the form up, `xschem new_schematic create` as File > `Create new window/tab` does, the
form's own button). **Seen red on the first cut** (`c2_1963_cut1_gui.log`: each `{1 1 CANNOT-SWITCH {.drw 1 .drw}}`: the first tab's count left at 1, Ctrl-e stays in the block, the tabs do not switch). The other forms: Open 1 of issue 1963.

**4 (MEDIUM 5), done: `Stop` in a second session window.** `ase::run_done` notes in its record
of the run whether Simulation > `Stop` ended it (`stoprun`); `ase::ui::run_finished`, in the
window that started the run, reads `ase::last_run_end` and takes over the mark. Row W4 (two
session windows on one cell and one run directory): **seen red on the first cut** (`{Status:
Error} red` over a log that closes `stopped`). The window whose `Stop` was pressed keeps
`Status: Ready` (Open 7 of issue 1964).

**5 (LOW 6), done: the run that had already failed.** `execute_fileevent` hands on whether the
process ended by itself (`CHILDSTATUS`, or a clean close) or was ended (anything else: a
signal); `ase::run_done` reads a run that was named as stopped and ended by itself with a
failure as failed (`failedfirst`), and `ase::ui::run_finished` takes the session's stopped mark
back. Row P5 (no event read until the simulator is a zombie, then `ase::ui::do_stop`): **seen
red on the first cut** (the log closed `=== stopped after T s ===`, no error line quoted). Only
a run that Stop NAMED is judged this way, so the suites that hand `ase::run_done` an exit code
by hand read as before. NOT cured: the same moment for a POINT of a campaign (issue 1946's
reading, the index and the form count that point as stopped; item K works in those procs).

**6.** *MEDIUM 2, done:* a hang-up ends the point's simulator too (`hup_handler()`: the same
`exit_kill_now()`, then the default action, so xschem ends at a hang-up exactly as it did;
not installed where a hang-up is ignored). Row X5, **seen red on the first cut** (`{1 1 1 0}`).
*LOW 7:* Open 5 of issue 1964, not repaired. *LOW 8, done:* the question's `why` and proof.

## First cut: procs and C functions changed or added (full names)

Changed (Tcl):
- `ase::campaign_wait` (`src/ase.tcl`): the two `xschem set semaphore` lines became
  `xschem wait_mark` / `xschem wait_unmark`. Nothing else.
- `ase::wait` (`src/ase.tcl`): the same two lines.
- `ase::campaign_live_point` (`src/ase.tcl`): four lines before its last line tell the engine
  the process ids of the point's simulator (`xschem set exit_kill_pids`).
- `ase::run_done` (`src/ase.tcl`): one line after the `stoppedpt` line (`ase::run_stop_take`).
- `ase::ui::do_stop` (`src/ase_window.tcl`): one line before the kill (`::ase::run_stop_mark`).
- `ase::ui::set_status` (`src/ase_window.tcl`): one more arm of its `switch` (`stopped`).
- `ase::ui::run_finished` (`src/ase_window.tcl`): the first line of its failed arm
  (`ase::ui::set_status $key fail`) became an `if` on the session's `stopped` mark.
- `execute_wait`, `simulate`, `waves` (`src/xschem.tcl`): their `xschem set semaphore` pairs
  around `vwait execute(pipe,$id)` became the new pair.
- `load_file_dialog` (`src/xschem.tcl`): its pair around `tkwait window .load` became the new
  pair (a sibling: the file dialog of File > `Open` holds no grab; row T6).

Added (Tcl): `ase::run_stop_mark`, `ase::run_stop_take` (and the variable `ase::run_stops`),
`ase::campaign_end_at_exit` (`src/ase.tcl`); `ase::ui::lbl_run_stopped_log` (`src/ase_window.tcl`).

Changed (C): `free_xschem_data()` and `xwin_exit()` (`src/xinit.c`), one line each;
`sig_handler()` (`src/main.c`), one line; `xschem_cmds_w()` (two new verbs `wait_mark`,
`wait_unmark`) and the `set` arm (`exit_kill_pids`) of the dispatcher (`src/scheduler.c`).

Added (C): `window_wait_mark()`, `window_wait_unmark()`, `window_wait_forget()` (`src/xinit.c`);
`exit_kill_set()`, `exit_kill_now()` (`src/main.c`); two prototypes and one more in
`src/xschem.h` (a full rebuild).

Item K works in `ase::ui::do_stop` and the campaign's stop procs too: my change there is the one
line named above.

## 1963: the stuck tab

**What the user saw and why.** As the card says; the cause is `ase::campaign_wait`, which raised
the window's count on the window current before its `vwait` and lowered it on the window current
after it. Measured on the unrepaired code (a copy of `src/` at `ec5d5d852` with its binary,
`/home/analog/gbs15/R7/C/base/src`) by the new suite: after a sheet opened in a new tab during a
point the first window could not be made current (`CANNOT-SWITCH`) and the second read `-1`.

**Why a plain `Netlist and Run` does not do it.** The session window's run does not wait: its end
arrives as a callback (`ase::run_done`, then `ase::ui::run_finished`) and no window is marked.
`ase::wait` has no caller in `src/` (scripts and suites call it); it had the same pair and is
cured.

**Every place that changes `semaphore` around a wait** (ASE-L, the Waveform Viewer, the editor's
Tcl), and whether it can be left on the wrong window:

| proc | wait | can it be left on another window | now |
|---|---|---|---|
| `ase::campaign_wait` | `vwait`, no grab | yes (the card; rows T1, T2 red before) | cured |
| `ase::wait` | `vwait`, no grab | yes (row T3 red before) | cured |
| `execute_wait` | `vwait`, no grab | yes (row T4 red before) | cured |
| `simulate` (foreground branch) | `vwait`, no grab | yes, the same lines | cured, not driven by a row |
| `waves` (foreground branch) | `vwait`, no grab | yes, the same lines | cured, not driven by a row |
| `wviewer::enter_ctx` / `wviewer::leave_ctx` | no wait: lowers to 0, switches, puts the number back on the window it read it from after switching back | no | untouched |
| `load_file_dialog` (File > `Open`'s dialog) | `tkwait`, NO grab | yes: with the dialog up, File > `Create new window/tab`, then `Cancel` (row T6 red before) | cured |
| `property_search` (Tools > `Search`), `color_dim` (View > `Dim colors`) | `tkwait`, no grab | yes: the reader, by hand (rows T7, T9) | cured in the second pass |
| `simconf` / `simconf_close` (Simulation > `Configure simulators and tools`) | no wait: the form stays up, the raise and the lower are in two procs | yes: the reader, by hand (row T8) | cured in the second pass |
| `inutile`, `reset_colors`, `change_color`, `edit_vi_prop`, `edit_vi_netlist_prop` | `tkwait` or a blocking call | not reached by hand by anybody (`change_color`: Tk's colour box holds a grab) | NOT cured |
| `ask_save`, `attach_labels_to_inst`, `input_line`, `edit_prop_legacy` | `tkwait` under a grab | not by hand (the grab holds the pointer); a timer or a run's callback that changes the current window could | NOT cured |
| `editdata` / `editdata_save` | the raise and the lower are in two procs (a window that stays up) | by the code, possible; not measured | NOT cured |

The forms still marked NOT cured are Open 1 of issue 1963. How to see one: the shape of rows T6
to T9 (the form up, File > `Create new window/tab`, the form closed, then the two counts and
Ctrl-e in the first tab).

**The cure.** `window_wait_mark()` raises the count of the current window, notes the context and
answers a token; `window_wait_unmark(token)` lowers the count of THAT context and of no other;
`free_xschem_data()` forgets the tokens of a context it frees, so a wait that ends after its tab
was closed writes nothing (and a context made later at the same address is not taken for it).
The current window is left as it is.

**Rows** (`tests/headless/test_wait_marks_same_window_1963.tcl`), and how each was seen red: the
suite run with `XSCHEM=/home/analog/gbs15/R7/C/base/src/xschem` through `run_suites.sh` (log
`s1963_base_gui.log`): M1, M2, M3 (`invalid command`), T1b (`{CANNOT-SWITCH -1}`), T1c (the first
tab could not be made current), T2 (the window left read `-1`), T3, T4 (`CANNOT-SWITCH -1`).
NOT seen red: T1 (the campaign runs its points: it did before), T2b (the first tab after T2: it
passed on the old code too, a count of -1 did not stop that walk), T5 (no tab work). T6 was
added after the first cut: seen red on the unrepaired copy (`aft_1963_base_gui.log`): `{1 1 CANNOT-SWITCH {.drw 1 .drw}}`, the first tab's count left at 1, Ctrl-e stays in the block, the tabs do not switch, with no campaign at all.

## 1964, part 1: a single run stopped with Simulation > `Stop`

**Today, measured** on the unrepaired copy by the suite (stand-in simulator): `Status: Error` on
red, the log closes `=== exit 1 after … s ===`, the Command window says `ase: the simulator's
first error line: …` (the stand-in prints a line the adapter takes for one) and `ase: simulation
finished (exit 1), log: …`. With the real ngspice I did not run the old code; two registered rows
fenced exactly that reading there (G4 and W7 below: green before my change by their own text,
red after it). The card is right.

**After.** `Status: Stopped` on the panel's own colour, no line over the status bar; the
Simulation Log closes `=== stopped: this run was ended with Simulation > Stop ===`; the file
closes `=== stopped after … s ===`; the Command window says the stop's cost as before and then
`ase: simulation stopped, log: …`; a second `Stop` says `ase: no simulation running for this
session` and the word stays; a run that ends well as it is stopped is a finished run; a run that
had already failed stays failed. Nothing is plotted from a partial result (as before: the plot
is on the arm of exit code 0, untouched).

**Stand-ins (COMMON 26).** `ase::run_log_write` keeps its arguments; `ase::run_done` and
`ase::ui::set_status` keep theirs (the stand-ins for `set_status` in `test_ase_core` take
`{key what}` and are handed the new word like any other).

**Rows of other suites that fenced the old behaviour, corrected (both use the real ngspice):**
- G4 of `tests/headless/test_ase_campaign_relative_include_1929.tcl` waited for
  `ase: simulation finished (exit …` after a Stop (two minutes, then red); it now waits for
  `ase: simulation stopped, log: …` and counts a `finished (exit N>0)` line as a failure word.
- The two W7 rows of `tests/headless/test_ase_window.tcl` read `red` and `Status: Error` after
  Stop; they now read the panel's own colour (and not red) and `Status: Stopped`.
Both were found by the family run, red, after the first cut.

## 1964, part 2: xschem ends during a point

**Roads that end xschem without asking during a point**, measured by rows X on the unrepaired
copy (the simulator was still there 8 s after xschem had gone): a script's `xschem exit
closewindow force`; a script's `exit`; `kill <pid>`. Not measured: Ctrl-q (issue 1946 Open 10:
it does nothing during a campaign), a lost X connection.

**What "ends" does.** At every orderly end `xwin_exit()` asks `ase::campaign_end_at_exit`: for
the point under way it does what `ase::campaign_stop` does (`kill_running_cmds <id> -9`: the
processes of that run's pipeline, not a process group), writes the point's log with the stopped
footer (no event comes after this, so `ase::run_done` would never write it) and calls
`ase::campaign_stop_note` for the index. At a signal (`kill <pid>`, a hang-up, a crash)
`exit_kill_now()` ends the listed processes after the check told at the top; no file is written
there. `xschem exit` still ends at once (row X1 reads that xschem had gone while the file that
holds the stand-in was still there).

**A plain run** under way when xschem ends is not touched by this item and not on the list (row
L0). What becomes of it, measured by the second reader with the real simulator on both codes: it
is gone within the same second as xschem, with no results file and no closing line in its log.
My first cut said "it goes on as it always did" and held that with a row on a stand-in that
writes nothing (X4): wrong, and taken out. (That row failed twice at load average above 30 in
the first cut, which fits the reader's finding: a simulator whose output nobody reads is ended
by its next write.)

**Rows** (`tests/headless/test_ase_stopped_run_and_exit_1964.tcl`), seen red on the code before
the change with `XSCHEM=/home/analog/gbs15/R7/C/base/src/xschem` (logs `s1964_base_gui.log`,
`s1964_base_nogui.log`, `x4b_base.log`): P1, P1b, P2, P4, X1, X1b, X2, X2b, X3, W1, W1b, W2.
Seen red on the first cut with `XSCHEM=/home/analog/gbs15/R7/C/cut1/src/xschem` (logs
`r2_1964_cut1_--nogui.log`, `r2_1964_cut1_gui.log`): P5, L1 (see point 1 above for what its red
is worth), X5, X6, W4. NOT seen red (they say "as before" or fence): P3, L0, W3. A first cut of
rows X passed on the old code for a wrong reason (the stand-in's process id was read before the
second point had written its own); the stand-in now writes its id, and its one line of output,
before it counts its deck.

## First cut: what I ran (verdict lines)

Everything through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private
tests/headless/run_suites.sh [--nogui] <suite>`, one at a time; the load average of the machine
was between 10 and 32 throughout. Logs in `/home/analog/gbs15/R7/C/` (`family.log`, `after.log`,
`fam_*.log`, `aft_*.log`, `last.log`).

**The family (17:37 to 17:45), first cut.** Two reds, both rows that fenced the old behaviour
(see above: G4 of 1929, W7 of `test_ase_window`); corrected and run again below.

| suite | arm | verdict | |
|---|---|---|---|
| `test_ase_campaign_1462` | no display | PASS | ALL PASS (177 checks) |
| `test_ase_campaign_gui_1464` | no display | PASS | ALL PASS (78 checks) |
| `test_ase_campaign_gui_1464` | display | PASS | ALL PASS (164 checks) |
| `test_ase_campaign_relative_include_1929` | no display | PASS | ALL PASS (34 checks) |
| `test_ase_campaign_relative_include_1929` | display | FAIL | 1 FAILED (37 passed) |
| `test_ase_campaign_tick_needs_axis_1928` | no display | PASS | ALL PASS (3 checks) |
| `test_ase_campaign_tick_needs_axis_1928` | display | PASS | ALL PASS (10 checks) |
| `test_ase_run_campaign_checks_1932` | no display | PASS | ALL PASS (5 checks) |
| `test_ase_run_campaign_checks_1932` | display | PASS | ALL PASS (25 checks) |
| `test_ase_campaign_while_running_1939` | no display | PASS | ALL PASS (13 checks) |
| `test_ase_campaign_while_running_1939` | display | PASS | ALL PASS (22 checks) |
| `test_ase_campaign_form_follows_1940` | display | PASS | ALL PASS (44 checks) |
| `test_ase_campaign_stop_and_front_1946` | no display | PASS | ALL PASS (18 checks) |
| `test_ase_campaign_stop_and_front_1946` | display | PASS | ALL PASS (38 checks) |
| `test_ase_campaign_says_why_1947` | no display | PASS | ALL PASS (7 checks) |
| `test_ase_campaign_says_why_1947` | display | PASS | ALL PASS (17 checks) |
| `test_ase_status_bar_says_it_1948` | no display | PASS | ALL PASS (8 checks) |
| `test_ase_status_bar_says_it_1948` | display | PASS | ALL PASS (48 checks) |
| `test_ase_run_key_1764` | no display | PASS | ALL PASS (4 checks) |
| `test_ase_run_key_1764` | display | PASS | ALL PASS (18 checks) |
| `test_ase_core` | no display | PASS | ALL PASS (696 checks) |
| `test_ase_core` | display | PASS | ALL PASS (696 checks) |
| `test_ase_window` | no display | PASS | ALL PASS (72 checks) |
| `test_ase_window` | display | FAIL | 2 FAILED (390 passed) |
| `test_ase_optier_0963` | no display | PASS | ALL PASS (111 checks) |
| `test_netlist_holds_window_1924` | no display | PASS | ALL PASS (17 checks) |
| `test_netlist_holds_window_1924` | display | PASS | ALL PASS (133 checks) |

`test_ase_optier_0963` and `test_ase_campaign_1462` are registered for no display only,
`test_ase_campaign_form_follows_1940` for a display only. The file dialog was moved to the new
pair at 17:43, while this run was at `test_ase_core`; the suites that use that dialog were run
after it (below).

**After the corrections (17:46 to 17:56).**

| run | verdict | | |
|---|---|---|---|
| `1963_gui` | PASS | ALL PASS (12 checks) |  |
| `1963_nogui` | PASS | ALL PASS (3 checks) |  |
| `1963_base_gui` | FAIL | 9 FAILED (3 passed) | the unrepaired copy: the rows seen red |
| `1964_gui` | FAIL | 1 FAILED (14 passed) | row X4 alone: the stand-in was gone 400 ms after xschem (part 2 above); the stand-in corrected, see below |
| `1964_nogui` | FAIL | 1 FAILED (10 passed) | row X4 alone: the stand-in was gone 400 ms after xschem (part 2 above); the stand-in corrected, see below |
| `1964_logdir` | PASS | ALL PASS (15 checks) | with the action log on (COMMON 27) |
| `1963_logdir` | PASS | ALL PASS (12 checks) | with the action log on (COMMON 27) |
| `window_gui` | PASS | ALL PASS (392 checks) |  |
| `relinc_gui` | PASS | ALL PASS (38 checks) |  |
| `test_ase_plot_outputs_gui` | TIMEOUT | (after 200s) | the 200 s bound at load average 32; run again alone with a 330 s bound through `gated_xschem.sh`: `RESULT: ALL PASS (295 checks)`, exit 0 after 312 s (`po_new.out`) |
| `test_ase_plot_outputs_nogui` | PASS | ALL PASS (131 checks) |  |
| `test_ase_recreate_own_window_1933_gui` | PASS | ALL PASS (10 checks) |  |
| `test_ase_recreate_own_window_1933_nogui` | PASS | ALL PASS (2 checks) |  |
| `test_already_open_question_1954_gui` | PASS | ALL PASS (49 checks) |  |
| `test_already_open_question_1954_nogui` | PASS | ALL PASS (10 checks) |  |
| `test_preview_name_inject_1601_gui` | PASS | ALL PASS (38 checks) |  |
| `test_preview_name_inject_1601_nogui` | PASS | ALL PASS (20 checks) |  |
| `test_drag_abort_backup_1716_gui` | PASS | ALL PASS (112 checks) |  |
| `test_drag_abort_backup_1716_nogui` | PASS | ALL PASS (74 checks) |  |
| `test_issue_stamp_nogui` | PASS | ALL PASS (102 checks) |  |
| `test_home_isolation_nogui` | PASS | ALL PASS (123 checks) |  |
| `test_startup_quiz_nogui` | PASS | ALL PASS (382 checks) |  |
| `test_ase_saved_results_1705_nogui` | PASS | ALL PASS (79 checks) |  |
| `test_registered_banner_1626_nogui` | PASS | ALL PASS (10 checks) |  |

Row X4 after the stand-in was corrected: five runs without a display, all `RESULT: ALL PASS (11
checks)` (`x4_1..3.log` before the correction with the note armed, `x4b_1..2.log` after it), and
the unrepaired copy red on P1, P1b, P2, P4, X1, X1b, X2, X2b, X3 (`x4b_base.log`).

**The last pass, after the last change to a file (18:04 to 18:08; the last change to a source or a suite was at 17:56, the stand-in of the 1964 suite).**

| run | verdict | |
|---|---|---|
| `1964_gui` | PASS | ALL PASS (15 checks) |
| `1964_nogui` | PASS | ALL PASS (11 checks) |
| `1963_gui` | PASS | ALL PASS (12 checks) |
| `1963_nogui` | PASS | ALL PASS (3 checks) |
| `test_issue_stamp_nogui` | PASS | ALL PASS (102 checks) |
| `test_startup_quiz_nogui` | PASS | ALL PASS (382 checks) |
| `test_registered_banner_1626_nogui` | PASS | ALL PASS (10 checks) |
| `test_home_isolation_nogui` | PASS | ALL PASS (123 checks) |
| `test_ase_saved_results_1705_nogui` | PASS | ALL PASS (79 checks) |
| `1946_gui` | PASS | ALL PASS (38 checks) |
| `1946_nogui` | PASS | ALL PASS (18 checks) |

Then (18:08 to 18:09, `last2.log`), after the last words changed in an issue file: `test_issue_stamp`
without a display `ALL PASS (102 checks)`; and the two registered suites that use the file dialog
and had not been run since it changed: `test_pin_marker_1724` `ALL PASS (81 checks)` without a
display and `ALL PASS (151 checks)` with one, `test_wave_clear_all` `ALL PASS (3 checks)` and
`ALL PASS (76 checks)`.

Not run again after the file dialog changed (they ran before it, green, and do not open that
dialog): the campaign suites 1462, 1464, 1928, 1932, 1939, 1940, 1947, 1948 and
`test_ase_run_key_1764`. The full regression was not run (the driver's).

Left in `/home/analog/gbs15/R7/C/` after the first cut: the logs and `uf/` (the probe of the
user's form and its record; the copy of the settings it used is removed). The unrepaired
`base/src` was removed in the second pass.


## Second pass: what I ran (19:02 to 19:23, load average 7 to 12)

A serial rebuild after the C change (`build2.log`, `BUILD-RC 0`); `make -C src` again at the end:
nothing to be done. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
The last change to a source or a suite was at 19:02; everything below ran after it, one at a
time, through `run_suites.sh` (`chain2.sh`, verdict lines `chain2.log`, logs `c2_*.log`). A tag
ending `_nogui` is the arm without a display, `_gui` the display arm; the family and the fences
ran with `SUITE_TIMEOUT=400`. Suites registered for one arm only were run on both all the same
(`test_ase_campaign_form_follows_1940` has no row without a display: 0 checks).

| at | run | verdict | | |
|---|---|---|---|---|
| 19:04:37 | `1964_nogui_1` | PASS | ALL PASS (15 checks) |  |
| 19:04:41 | `1964_gui_1` | PASS | ALL PASS (20 checks) |  |
| 19:04:42 | `1963_nogui_1` | PASS | ALL PASS (3 checks) |  |
| 19:05:34 | `1963_gui_1` | PASS | ALL PASS (15 checks) |  |
| 19:05:37 | `1964_nogui_2` | PASS | ALL PASS (15 checks) |  |
| 19:05:41 | `1964_gui_2` | PASS | ALL PASS (20 checks) |  |
| 19:05:42 | `1963_nogui_2` | PASS | ALL PASS (3 checks) |  |
| 19:06:34 | `1963_gui_2` | PASS | ALL PASS (15 checks) |  |
| 19:06:37 | `1964_nogui_3` | PASS | ALL PASS (15 checks) |  |
| 19:06:41 | `1964_gui_3` | PASS | ALL PASS (20 checks) |  |
| 19:06:42 | `1963_nogui_3` | PASS | ALL PASS (3 checks) |  |
| 19:07:34 | `1963_gui_3` | PASS | ALL PASS (15 checks) |  |
| 19:07:37 | `1964_nogui_4` | PASS | ALL PASS (15 checks) |  |
| 19:07:41 | `1964_gui_4` | PASS | ALL PASS (20 checks) |  |
| 19:07:41 | `1963_nogui_4` | PASS | ALL PASS (3 checks) |  |
| 19:08:33 | `1963_gui_4` | PASS | ALL PASS (15 checks) |  |
| 19:08:36 | `1964_nogui_5` | PASS | ALL PASS (15 checks) |  |
| 19:08:38 | `1964_gui_5` | PASS | ALL PASS (20 checks) |  |
| 19:08:39 | `1963_nogui_5` | PASS | ALL PASS (3 checks) |  |
| 19:09:30 | `1963_gui_5` | PASS | ALL PASS (15 checks) |  |
| 19:09:33 | `1964_logdir` | PASS | ALL PASS (20 checks) | with the action log on |
| 19:10:25 | `1963_logdir` | PASS | ALL PASS (15 checks) | with the action log on |
| 19:11:16 | `1963_cut1_gui` | FAIL | 3 FAILED (12 passed) | the first cut: rows T7, T8, T9 red |
| 19:11:24 | `test_ase_campaign_1462_nogui` | PASS | ALL PASS (177 checks) |  |
| 19:11:32 | `test_ase_campaign_1462_gui` | PASS | ALL PASS (177 checks) |  |
| 19:11:33 | `test_ase_campaign_gui_1464_nogui` | PASS | ALL PASS (78 checks) |  |
| 19:11:36 | `test_ase_campaign_gui_1464_gui` | PASS | ALL PASS (164 checks) |  |
| 19:11:39 | `test_ase_campaign_relative_include_1929_nogui` | PASS | ALL PASS (34 checks) |  |
| 19:11:44 | `test_ase_campaign_relative_include_1929_gui` | PASS | ALL PASS (38 checks) |  |
| 19:11:44 | `test_ase_campaign_tick_needs_axis_1928_nogui` | PASS | ALL PASS (3 checks) |  |
| 19:11:47 | `test_ase_campaign_tick_needs_axis_1928_gui` | PASS | ALL PASS (10 checks) |  |
| 19:11:48 | `test_ase_run_campaign_checks_1932_nogui` | PASS | ALL PASS (5 checks) |  |
| 19:11:56 | `test_ase_run_campaign_checks_1932_gui` | PASS | ALL PASS (25 checks) |  |
| 19:12:02 | `test_ase_campaign_while_running_1939_nogui` | PASS | ALL PASS (13 checks) |  |
| 19:12:42 | `test_ase_campaign_while_running_1939_gui` | PASS | ALL PASS (22 checks) |  |
| 19:12:43 | `test_ase_campaign_form_follows_1940_nogui` | PASS | ALL PASS (0 checks) |  |
| 19:12:50 | `test_ase_campaign_form_follows_1940_gui` | PASS | ALL PASS (44 checks) |  |
| 19:13:07 | `test_ase_campaign_stop_and_front_1946_nogui` | PASS | ALL PASS (18 checks) |  |
| 19:14:00 | `test_ase_campaign_stop_and_front_1946_gui` | PASS | ALL PASS (38 checks) |  |
| 19:14:04 | `test_ase_campaign_says_why_1947_nogui` | PASS | ALL PASS (7 checks) |  |
| 19:14:27 | `test_ase_campaign_says_why_1947_gui` | PASS | ALL PASS (17 checks) |  |
| 19:14:28 | `test_ase_status_bar_says_it_1948_nogui` | PASS | ALL PASS (8 checks) |  |
| 19:14:39 | `test_ase_status_bar_says_it_1948_gui` | PASS | ALL PASS (48 checks) |  |
| 19:14:40 | `test_ase_run_key_1764_nogui` | PASS | ALL PASS (4 checks) |  |
| 19:14:41 | `test_ase_run_key_1764_gui` | PASS | ALL PASS (18 checks) |  |
| 19:14:42 | `test_ase_window_nogui` | PASS | ALL PASS (72 checks) |  |
| 19:14:57 | `test_ase_window_gui` | PASS | ALL PASS (392 checks) |  |
| 19:15:00 | `test_ase_core_nogui` | PASS | ALL PASS (696 checks) |  |
| 19:15:03 | `test_ase_core_gui` | PASS | ALL PASS (696 checks) |  |
| 19:15:04 | `test_ase_dialogs_nogui` | PASS | ALL PASS (38 checks) |  |
| 19:15:52 | `test_ase_dialogs_gui` | PASS | ALL PASS (408 checks) |  |
| 19:15:54 | `test_viewjob_silence_gui` | PASS | ALL PASS (31 checks) |  |
| 19:16:04 | `test_issue_stamp_nogui` | PASS | ALL PASS (102 checks) |  |
| 19:16:15 | `test_issue_stamp_gui` | PASS | ALL PASS (102 checks) |  |
| 19:18:04 | `test_home_isolation_nogui` | PASS | ALL PASS (123 checks) |  |
| 19:18:55 | `test_home_isolation_gui` | PASS | ALL PASS (123 checks) |  |
| 19:19:08 | `test_startup_quiz_nogui` | PASS | ALL PASS (382 checks) |  |
| 19:19:38 | `test_startup_quiz_gui` | PASS | ALL PASS (467 checks) |  |
| 19:19:40 | `test_ase_saved_results_1705_nogui` | PASS | ALL PASS (79 checks) |  |
| 19:19:43 | `test_ase_saved_results_1705_gui` | PASS | ALL PASS (92 checks) |  |
| 19:20:20 | `test_registered_banner_1626_nogui` | PASS | ALL PASS (10 checks) |  |
| 19:20:55 | `test_registered_banner_1626_gui` | PASS | ALL PASS (10 checks) |  |
| 19:20:56 | `test_ase_plot_outputs_nogui` | PASS | ALL PASS (131 checks) |  |
| 19:23:19 | `test_ase_plot_outputs_gui` | PASS | ALL PASS (295 checks) |  |

The reds on the first cut (`cut1/src`, the first cut's `src/` with its binary, kept in
`/home/analog/gbs15/R7/C/` for the next reader, 18 MB; the unrepaired `base/src` is removed):
`r2_1964_cut1_--nogui.log` and `r2_1964_cut1_gui.log` (P5, L1, X5, X6, and W4 with a display),
`c2_1963_cut1_gui.log` (T7, T8, T9). Not run: the full regression (the driver's);
`test_ase_optier_0963`, `test_netlist_holds_window_1924` and the file dialog's suites were not
run again in this pass (nothing they use changed in it but `execute_fileevent`, which the family
exercises).

## Files changed (`git status --short`)

```
 M doc/claude/TEST_LESSONS.md
 M src/ase.tcl
 M src/ase_window.tcl
 M src/main.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xinit.c
 M src/xschem.h
 M src/xschem.tcl
 M tests/headless/test_ase_campaign_relative_include_1929.tcl
 M tests/headless/test_ase_window.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1963-a-wait-marks-and-unmarks-the-same-window.md
?? doc/claude/issues/1964-a-stopped-run-reads-stopped-and-xschem-ends-a-points-simulator.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md
?? doc/claude/left_1915_batch/receipts/R7-C-fix.md
?? tests/headless/test_ase_stopped_run_and_exit_1964.tcl
?? tests/headless/test_wait_marks_same_window_1963.tcl
```

`doc/claude/left_1915_batch/CREW_BRIEF.md` was there, untracked, when I started; it is not mine.

## What changed that nobody asked for

- The Simulation Log window gains a closing line after a Stop (the card names "the log's last
  line"; I took the window's as well as the file's).
- The file dialog of File > `Open` (`load_file_dialog`) marks through the new pair: a sibling the
  card did not name, stuck with no campaign at all (row T6). After that dialog the window that
  is current stays current, as before.
- Three rows of two other suites now expect the new reading after a Stop (G4, the two W7).
- `doc/claude/TEST_LESSONS.md` gained one entry (a stand-in simulator that outlives xschem).
- A crash of xschem (SIGSEGV, SIGILL, SIGFPE) during a point now ends that point's simulator
  too (the same handler as `kill <pid>`); not measured.
- Second pass: xschem now has a handler for a hang-up. It ends the point's simulator and then
  lets the hang-up end xschem by the default action, as before; where a hang-up is ignored
  (xschem started with `nohup`) nothing is installed. A hang-up with no campaign point running
  does what it did.
- Second pass: `execute` has one more word about the last process, `execute(ownexit,last)`.
- Second pass: three more forms mark through the new pair (the reader's finding 4).
- `xschem wait_mark`, `xschem wait_unmark`, `xschem set exit_kill_pids`, `xschem get
  exit_kill_pids` are new verbs of the dispatcher; `doc/xschem_man` was not touched.
- A log written before this change for a stopped single run (`=== exit 1 after … s ===`) reads
  as it did: failed (COMMON 11; nothing about reading changed).
- After a restart a stopped single run's log no longer reads as a failed run's
  (`ase::run_failed` finds no exit code): the Outputs then say what they say for a run with no
  evidence of a failure. Not driven in a window.

## Decisions that are the user's

They are the Open lists of the two issue files (three points in 1963, seven in 1964), which hold
the reader's four as well. In short: the word and colour `Stopped`; the closing line in the
Simulation Log window; what should become of an ordinary run when xschem ends (today it is ended
within the second, older); the editor's forms that nobody reached by hand; whether the
campaign's tab should come back to the front; that after `kill <pid>` or a hang-up the point's
log and index say nothing of the stop; the index row of a point that was being run again when a
signal ended xschem; whether the window whose `Stop` ended another window's run should read
`Stopped` too; the Outputs after a stopped run.

## New defects met beside the item

- None cured. `inutile` returns before it lowers the count when it is called with no file name
  and its `wait` argument (read in the code, not driven).
- The second reader's, older, not repaired here (its report, last section): Ctrl-t and Ctrl-w
  carry one window's count into the window that is current afterwards (Open 3 of issue 1963);
  `wviewer::enter_ctx` / `wviewer::leave_ctx` could put back a 1 that a wait has given back in
  between (read by the reader, not driven; whether the event loop runs between the two calls was
  not read by me either); `ase: results -- a row naming one signal reads …` is said after a
  stopped run though it has no results.
- A point of a campaign that fails by itself just as the form's `Stop` lands reads stopped (the
  sibling of the reader's finding 6 in issue 1946's code; not cured, see point 5 above). How to
  see it: the shape of row P5 with `ase::campaign_stop` in place of `ase::ui::do_stop`.

## States beside the item (COMMON 10, 32)

- No display: rows M, P, X on `--nogui`; rows T and W print `skip:`.
- A campaign under way: rows T1, T2, X1 to X3. The tab of the wait closed during a point: T2.
- `Re-run Point` under way when xschem ends: `ase::campaign_end_at_exit` walks every entry of
  the live table, a point run again included; NOT measured.
- A block one level down, read-only, the autosave on, nothing edited: the run in the user's form
  (below).
- A second ASE-L session window, `Stop` pressed there: row W4 (second pass).
- A dialog left up over the campaign while a point ends: row L1 (second pass).
- A block one level down with the bench edited
  above; the autosave off; a run directory that cannot be written (`ase::run_log_write` answers 0
  and nothing is raised, by the code): NOT tried.
- With the action log on (`--logdir`): both new suites pass on the display arm run as `run_suites.sh --logdir <suite>` (`aft_1964_logdir.log`, `aft_1963_logdir.log`).

## What is left

- **1963 in the user's form: driven once, on the repaired code** (their start line through
  `sky130A/cadence_style_rc`, a copy of their settings in a throwaway HOME with the recent list
  emptied and `set num_threads=2`, 1920x1080 under openbox, the simulator
  `/home/analog/opx_spike/bin/ngspice_v54`; the sixth round's probe `F4.tcl`, variant
  `othersheet`, copied to `/home/analog/gbs15/R7/C/uf/` with its paths pointed there; record
  `uf/logs/F4new.txt`). Click `x1`, Ctrl-x, a campaign of `27 27 27`; during it File > `Create
  new window/tab` and File > `Open` of `test_ac.sch`. `3 of 3 done — 3 ran, 0 failed` after
  39.2 s. Then: the count 0 in both windows; a click on the first tab shows `bandgap.sch
  (read-only)`; Ctrl-e goes up to `tb_bandgap.sch`; a click on each tab switches; File > `Quit
  Xschem` asks `Save State?` (the probe pressed `Cancel`). No autosave file was left. "Today" in
  that form was NOT measured again by me: it is the sixth round's (5 of 5 stuck, and 3 of 3 on
  the code before that round); my measurement of today is the suite on the unrepaired copy.
- **1964 in the user's form:** the second reader drove the stopped run (1920x1080, real
  simulator) and `kill <pid>` during a real point on the first cut; both held. NOT driven in the
  user's form on the second cut: the hang-up, `Stop` in a second session window, the run that
  had already failed, the three forms of rows T7 to T9 (stand-in simulator and suite rows only).
- After the join with item K: Simulation > `Stop` during a campaign's point meets
  `ase::run_stop_mark` in `ase::ui::do_stop`; drive it again (the reader's note).
- 1366x768: 1963 was driven there by the reader; the stopped run was not.
- The forms still on the old pair (Open 1 of issue 1963) and the campaign point's own moment of
  failing as it is stopped (above).
