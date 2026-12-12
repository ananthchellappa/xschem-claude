# R12-WA: a run asked in the ASE-L window (issues 2194, 2213 and 2214)

Item WA of the second batch of the twelfth round, builder's receipt. Copy `/home/analog/g13wa`
(a linked worktree at the merge copy's head `e167d3484`); the code before, built and read only,
`/home/analog/g13eb` (started only through my copy's launcher with its binary named in `XSCHEM`;
`git status --porcelain` there is empty after my runs). Probes and logs:
`/home/analog/gbs15/R13/WA/`. All three issue numbers are used. Nothing is committed. No C file
changed, so nothing was built: the binary of the copy reads its Tcl from `src/` at each start.

**Times (all by `date`, MST, 12 December 2026).** Start 05:10:23. End 06:24:51 (about 75 minutes; inside the 130). The guard never
waited (no HOLD, load under 14 at every start: `guard: 0` on every line of
`/home/analog/gbs15/R13/WA/logs/batchA.txt` and `batchF.txt`).

**Procs changed or added, by full name** (all Tcl; `src/ase_window.tcl` unless said)

- added: `ase::ui::run_entry_logged`.
- changed: `ase::ui::do_run` (six calls of the new proc: at its five ways out that start
  nothing and after the start), `ase::ui::do_run_existing` (four calls, the same way),
  `ase::ui::do_stop` (one line at its end), `ase::ui::do_netlist_recreate` (one word, `stay`),
  `ase::ui::optexport` (one word, `stay`), `ase::ui::runquit_answer` (item S's proc: ONE line,
  the exception `WA/ADD.md` names).
- changed: the arm `noise_klu` of `ase::needs_eval` (`src/ase.tcl`): the verdict and its two
  sentences.
- `src/startup_quiz_bank.tcl`: three questions added (`ase-run-entries-log-line`,
  `ase-recreate-export-windows-stay`, both under the topic `A run from the ASE-L window`, three
  questions there now; `ase-noise-under-klu-caution` under `ASE-L Choose Analyses`, three
  there now); the proof of `ase-recreate-own-design-window` follows the call it quotes
  (`route_design $key stay`); the question is still right.
- not touched: `ase::ui::run_key_logged`, `ase::ui::run_for_current`, `ase::ui::run_for_window`,
  `ase::ui::route_design`, `ase::ui::raise_window_entry`, `ase::ui::design_window`,
  `ase::ui::view_netlist`, `ase::ui::busy_said`, `ase::run_refuse` (item RA's one call stays
  where the refusal is said), `ase::ui::runquit_follow`, `ase::ui::lbl_runquit_ended`,
  `ase::ui::viewer_keys`, `menu_invoke_logged`, `door_press_is_own`, the arm `pz_klu`.

**After the last pass**: the sections `## Cards` and `## Last pass` at the end are the last
state of everything they name.

**After the repair pass** (the section `## Repair pass`; where it differs from
what stands above and below, it is the last state): added `ase::ui::run_line_logged`,
`ase::ui::session_not_in_log`, `ase::ui::no_session_said`, the variable
`::ase::netlist_line_off`; changed also `ase::ui::run_for_window` and
`ase::netlist_in_place` (`src/ase.tcl`); the tip `run-key-refused-log-comment` (one clause and
its proof) and the last sentence and proof of `ase-run-entries-log-line`.

## What is built

In a designer's words, one line each:

1. **2194.** Simulation > `Netlist and Run`, Simulation > `Run` and the strip's `N&>` and `>`
   each write their own line into the session log: a live line that names the session when
   the simulator was started, `# refused: …` when it was not. A replay starts the runs that
   a session opened on a state view started and no other. (The repair pass: the netlist's
   own line is no longer written there; the run key's taken press writes the entry's line;
   in a session started by Tools > `Launch ASE-L` the lines are comments, `# not replayed:
   …`, and no run of it is replayed; a Stop with nothing running is a comment; a line that
   names a session that is not open says so.)
2. **2194, the box of issue 2200 (`WA/ADD.md`).** `Stop it and close` writes the line
   Simulation > `Stop` writes, once per run of an ASE-L session it stops, before the close.
3. **2194, a sibling on the same road.** The strip's `!` writes that line too where it
   stopped a run (it wrote none; with the strip's run buttons now in the log a replay would
   have run to its end a simulation the session stopped). Confirm card C3.
4. **2213.** Simulation > Netlist > `Recreate` and Tools > `Export for Optimizer…` leave the
   windows as a run does: the ASE-L window stays in front and keeps the keyboard.
5. **2214.** A noise analysis with `klu` among the bench's options is no longer refused: the
   run goes on with one line, `ase: the noise analysis: stock ngspice 45.2 refuses a noise
   analysis under the KLU solver; ASE-L does not hold the run back for it. Fix: if the run
   fails at the noise analysis, select the `sparse` solver`. Pole-zero under KLU is still
   refused.

## Today, measured first (the code before; `logs/p_today.txt`, probe `p_today.tcl`)

- 2194, as the card says: menu `Netlist and Run` taken: `xschem netlist <file>` alone;
  refused: the live line `ase::ui::do_run glib/bench/ngspice_state1`. Menu `Run`: the live
  line `ase::ui::do_run_existing …` taken and refused. Strip `N&>`: the netlist's line taken,
  nothing refused. Strip `>`: nothing either way.
- **Simulation > `Stop` (the measure `WA/ADD.md` asks for): it writes the live line
  `ase::ui::do_stop glib/bench/ngspice_state1`**, with a run under way and with nothing
  running (the menu's wrapper writes the entry's command). The strip's `!` wrote nothing.
- 2213: `Recreate` and `Export for Optimizer…`: the schematic window came above the ASE-L
  window with the keyboard on its frame (`.`). **`Display`: the card's `Today` is wrong
  there.** The ASE-L window stayed above the schematic window; the netlist's own window took
  the keyboard; the editor was left on the Waveforms window. `ase::ui::view_netlist` takes
  no step into the design. Nothing is built at `Display`; row WA2213-S3 holds it.
- 2213, the schematic window minimized (`Recreate`, a run): put back on the screen, in
  front, with the keyboard. The same after the change, at `Recreate`, the export and a run
  (`logs/p_after.txt`): the half of the card that was not chosen.
- 2214: the row `PF230e` of `test_ase_preflight` and the look `/home/analog/gbs15/driver/look11_N.md`
  (both simulators, through ASE-L in the user's form, the verdict lowered in memory).

## The rows, and how each was seen red

Red runs: `XSCHEM=/home/analog/g13eb/src/xschem tests/headless/run_suites.sh --logdir <suite>`
from my copy (the binary of the code before reads its own `src/`), logs
`logs/before_<suite>.out` (the last run of each, made after the last row was added; the lines
`BEFORE` at the head of `logs/batchF.txt`).

| suite | rows | red on the code before | green on both, by design (they hold what must not change) |
|---|---|---|---|
| `test_ase_run_entries_write_run_line_2194` | U1 U2 L1 L2 L3 L4 L5 L5b L6 L7 L8 L0 T1 T2 L9 R1 R2 R3 R4 | U1 U2 L1 L2 L3 L4 L5b L7 L8 T1 L9 R1 R2 R3 R4 (15 of 19) | L5 (Simulation > `Stop`'s line, once), L6 (the menu's `Run` taken, once), L0 (a log of before replays as it did), T2 (a typed line of two commands stays live and whole) |
| `test_ase_netlist_doors_keep_windows_2213` | A1 S1 S2 S3 | A1 S1 S2 | S3 (`Display`, as before) |
| `test_noise_under_klu_is_a_caution_2214` | K1 K2 K4 K3 | K1 K2 K4 K3 (all four) | none |

Turned rows (each pinned what the card replaces): `PF230e` of `test_ase_preflight` (`fatal`
and the old sentence; now the caution, its sentence, its fix, and the worst verdict of the
row); `A1` of `test_run_from_session_keeps_windows_2122` (`Recreate` asked the step as
`ifhidden`; now `stay`).

Rows R1 to R4 of the 2194 suite give parts of the session's own log again in a FRESH xschem
(a second process with its own bench, session and stand-in simulator): the refused presses
start nothing; each taken press starts one run; the stop's line stops the run the replay
started, and a control (the same part without the line) leaves it under way; no `replay
STOPPED`, the bench in the schematic window. Row L0 gives a log of before to this session.

## What I ran (three arms: `--nogui`, the display, `--logdir`), last state of the code

Every start: `sh /home/analog/gbs15/R13/ok_to_run.sh && nice -n 15 ionice -c 3 env -u DISPLAY
AUDIT_DISPLAY=private TMPDIR=/home/analog/t13/wa tests/headless/run_suites.sh [--nogui|--logdir]
<suite>`, one at a time (`batch.sh`, `final.sh` in my folder). Verdict lines:
`logs/batchF.txt` (the last pass, after the last change of the code at 05:53), `logs/batchA.txt`
and `logs/batchB.txt` (the neighbours), each suite's output in `logs/batch/`.

My three suites, checks passed on `--nogui` / the display / `--logdir`:

| suite | `--nogui` | display | `--logdir` | `skip:` lines |
|---|---|---|---|---|
| `test_ase_run_entries_write_run_line_2194` | 2 | 2 | 19 | `--nogui`: rows L, T, R (no display); display: the same rows (they need the session log: `--logdir`) |
| `test_ase_netlist_doors_keep_windows_2213` | 1 | 4 | 4 | `--nogui`: S1 S2 S3 (no display) |
| `test_noise_under_klu_is_a_caution_2214` | 4 | 4 | 4 | none |

The family and item S's three suites, the last pass, all green (`--nogui` / display /
`--logdir`): `test_run_key_log_line_2125` 1/1/16, `test_run_from_session_keeps_windows_2122`
1/10/10 (row A1 turned), `test_ciw_names_waveforms_window_2123` 1/5/5,
`test_run_keyboard_stays_2121` 5/32/32, `test_noise_run_plots_2147` 64/88/88,
`test_results_select_is_logged_2120` 8/8/12, `test_ctrl_w_asks_while_bench_runs_2200` 2/21/23,
`test_save_note_names_the_tab_2197` 3/12/12, `test_whole_sentence_says_tab_2198` 6/11/11,
`test_replay_says_refused_run_lines_2195` 2/11/11, `test_run_key_answers_busy_2124` 4/9/9,
`test_thing_in_hand_given_up_by_u_2117` 2/2/36, `test_ase_preflight` 381/381/381 (row PF230e
turned), `test_ase_stopped_run_and_exit_1964` 15/-/20.

The fences, the last pass, all green: `test_selflog_grep_guard` (`--nogui` 392),
`test_ase_simchoice_1395` (31, 31 with the log), `test_registered_banner_1626` (10),
`test_home_isolation` (123), `test_issue_stamp` (102), `test_startup_quiz` (710, 795 with the
log), `test_no_untitled_litter` (21, 21; its row G1 is a `skip:` in a run by hand).
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

The neighbours: the 48 suites a grep of `tests/` finds for the procs I changed
(`ase::ui::do_run`, `ase::ui::do_run_existing`, `ase::ui::do_stop`, `do_netlist_recreate`,
`ase::ui::optexport`, `route_design`, `run_key_logged`, `needs_eval`, `noise_klu`), each on
every arm it is registered for (`--logdir` for the display arm; 86 runs, all after the last
change of the code): **85 green, one red on both of its arms: `test_ase_conv_gui_1460`, row
SL1, the same on the code before (F4).** The list of the suites is `plan2.txt` in my folder.
No suite timed out; none was rerun for the load.

## The states beside the item (`logs/p_after.txt`, probe `p_after.tcl`, on the changed code)

- The door typed alone in the Command window: taken, the netlist's line and the entry's line
  once; refused, the comment alone (row T1). A typed line of two commands: live and whole, as
  before (row T2; the rule of issue 2171).
- A second ASE-L session window on the same run directory, its `Netlist and Run` during the
  first one's run: refused, its line over its own bar, and the comment names ITS session
  (`# refused: ase::ui::do_run glib/bench/ngspice_state2`).
- A campaign under way: both entries refused with the campaign's sentence, a comment each.
- A log of before (the bare live line) replayed in the session: one run, no line written.
- No display: rows U1 and U2 on `--nogui` (the door writes its line; nothing asks a window).
- The schematic window minimized: see "Today".
- With a sheet in a window of its own (separate windows, a detached tab) `Recreate` and the
  export take the step as before (the one line of `ase::ui::route_design`, issue 2122): read,
  not driven again (rows W1 and W2 of the 2122 suite drive that line at a run).
- Not tried: an unsaved edit on the sheet at a refused press (the refusals are older; this
  item adds lines of the log only), a read-only run directory, twenty tabs.

## The user's form (their start line, their build of ngspice)

The look's method (`/home/analog/gbs15/R11/N/asel/`, its helpers read only), with my own
start script `reh/start.sh`: the user's start line on a scratch copy of the workarea in a
throwaway HOME (a copy of their settings, `num_threads=2`), a private Xvfb with openbox, their
build of the simulator (`/home/analog/gbs15/R9/simbin/ngspice`, ngspice-54), the session log
in my temp folder. Logs `reh/logs/k2.txt`, `k4.txt` (1366x768), `r.txt`.

- **2214** (`./sky130A/run.sh …/test_ac/schematic/test_ac.sch`, Tools > `Launch ASE-L`, Session >
  `Load State`, `ngspice_state1`; Analyses > `Choose…`, noise on `v(out)`, `V4`; `ac` and
  `tran` unticked; `klu` put into the session's options by the probe; Simulation > `Netlist
  and Run`): `Status: Running`, then `Status: Ready` after about 2 s; the Simulation Log says
  `Using KLU as Direct Linear Solver`; the caution's line stands once in the Command window
  and the old refusal not at all. The Choose Analyses form shows the caution in the note
  under the form (`⚠ stock ngspice 45.2 refuses …. Fix: …`): at 1366x768 the note asks for
  598x64 and has it, the form is 614x640 as before, `OK` at y 681 to 713 of 768.
- **2194**, the same session: two picks of Simulation > `Netlist and Run` back to back (the
  second while the first run was under way): the session log holds `xschem netlist <file>`,
  `ase::ui::do_run sky130_tests_ase/test_ac/(unsaved)`, then
  `# refused: ase::ui::do_run sky130_tests_ase/test_ac/(unsaved)`.
- **2213** (`…/tb_bandgap/schematic/tb_bandgap.sch`, `Launch ASE-L`, `Load State`,
  `ngspice_state1`: the Waveforms window `.x1` comes up and is the editor's current one; the
  ASE-L window brought in front with the keyboard): Simulation > Netlist > `Recreate`: the
  netlist is written, the ASE-L window is still above the schematic window, the keyboard is
  still in it, the stack is as before (`.ciw . .libmgr .x1 .ase4`), the editor's current
  window is the sheet. Tools > `Export for Optimizer…` (the chooser answered by a stand-in):
  the same, the chooser's parent is the ASE-L window, six files written.
- Not done in the user's form: a replay of that session's log in a fresh xschem (the log's
  lines before the run are `ase::launch_for_current` and `ase::ui::load_state_dialog <session>`,
  a dialog's line: batch 3's card); a run on stock ngspice.

## What changed that nobody asked for

- **The Command window.** A taken `Netlist and Run` (menu or strip) and a taken strip `>` now
  show their line (`ase::ui::do_run <session>`), as every logged action does; a refused menu
  pick no longer shows its command under the refusal's sentence (the comment goes to the file
  alone, so the last line is the sentence: the run key's rule). `Stop it and close` and the
  strip's `!` show `ase::ui::do_stop <session>`.
- **On stock ngspice a noise bench with `klu` ticked now starts and fails later** with the
  simulator's own sentence (the card says so).
- Nothing else: no sentence of a refusal, no status word, no window's place is changed.

## Gaps I know of

- `Run Campaign` and `Re-run Point` were not read (the card: "Not read"); their lines in the
  log are as they were.
- The fixture's simulator is a stand-in. No simulation on stock ngspice was made here (the
  look's figures stand for it).
- The neighbours a grep of `tests/` found ran on the arms they are registered for (`--nogui`
  and the display with the log on), not on the display arm without the log.
- The five throwaway homes of the rehearsal (`/home/analog/gbs15/R13/WA/reh/home.k`, `home.k2`,
  `home.k3`, `home.k4`, `home.r`: 89 MB, each a scratch copy of the workarea folder
  `sky130A`) are left in my folder: I may not remove a folder with its contents.
- The look cards of the page were not searched for steps this makes untrue beyond the tree's
  own files (`doc/`): the old refusal's sentence stands only in dated records of earlier
  batches there.

## Findings

### F1 MEDIUM (older; reached by the stop's line): the run KEY's line, then a stop's line, at a replay

The run key's line only notes the press; its work is done when the replay's next lines have
run (issue 2125). So `ase::ui::run_for_current` followed by `ase::ui::do_stop <session>`
(the box at Ctrl+W after a run the key started; Simulation > `Stop` before this item) stops
nothing at a replay and then starts the run: measured, a run is under way after the replay
(`logs/p_after.txt`, "the run KEY's line and then the stop's line": 1; the ENTRY's line and
then the stop's line: 0). The cure would change how a replay orders the key's work (issues
2125 and 2195 are built on it): not built. Issue 2194, Limits and Open 2.

### F2 LOW (older): the close of the one sheet of the main window writes no line

After `Stop it and close` at Ctrl+W on the bench alone in the main window the log holds the
run's lines and the stop's line and no line of the close (issue 2200 says so): a replay
stops the run and leaves the bench open. Row WA2194-R4 reads the run, not the sheet.

### F3 LOW: a `say:` line of `test_run_key_log_line_2125` (row R3) still calls the session window's entry "an open card of the join"

It is a note of the suite's output, not a check; the suite is green. One line for the join.

### F4 MEDIUM for the gate (not mine; the same on the code before): row SL1 of `test_ase_conv_gui_1460` is red at the merge copy's head

`FAIL: SL1 issue 1461 no unqualified open or close survives in ase_window.tcl … ->
{{{…:return "$head the close $tail (the close button again closes the window)."}} many}`.
The row's lint (`(^|[^:[:alnum:]_])close[ \t]+\$`) reads the words `the close $tail` of item
S's sentence in `ase::ui::lbl_runquit_ended` as an unqualified `close $…`. Red on
`/home/analog/g13eb` too (`logs/before_test_ase_conv_gui_1460.out`), on the display arm with
the log on. Nothing of my change is on that line; I did not touch it (it is item S's proc).
A cure that keeps the sentence: `[set tail]` in the place of `$tail` on that one line.

## What the driver must decide

Each with my recommendation; the open and confirm cards below are the same matters in the
form of the page.

1. **F4, the gate.** Row SL1 of `test_ase_conv_gui_1460` is red on both arms at this base and
   on the code before; the line is item S's. Recommendation: the join writes `[set tail]` in
   the place of `$tail` on that one line of `ase::ui::lbl_runquit_ended` (the sentence stays).
2. **C3, the strip's `!`.** It now writes `ase::ui::do_stop <session>` where it stopped a run;
   the card and `WA/ADD.md` do not name it. Recommendation: keep (a replay of the strip's run
   and its stop otherwise runs the simulation to its end); a confirm card.
3. **F1 / O2, the run key's line then a stop's line at a replay.** Older than this item.
   Recommendation: leave it for this batch with the Limit in issue 2194; an item of its own.
4. **C1, the caution's words.** Recommendation: confirm as built (a sentence and a fix).
5. **C4, `Display`.** The card's "Today" names it; measured, it never brought the schematic
   window forward, so nothing is built there. Recommendation: say so on the card.
6. **The stamp of issue 2122** still says `open=5` though its Open 3 is answered by issue
   2213. Recommendation: the join lowers it to 4 when it restamps.
7. **The rehearsal's homes** (89 MB under `/home/analog/gbs15/R13/WA/reh/home.*`).
   Recommendation: the driver removes them when the batch is read.

Open cards (not built):

- **O1 (the card's other half, not chosen).** A minimized schematic window is still put back
  on the screen at `Recreate`, the export and a run. Issue 2122, Open 2; issue 1984, Open 2.
- **O2 (F1).** Should a replay do the run key's work at once, so that a line after it (a
  stop) finds the run? Options: leave it, with the Limit (my recommendation for this
  batch); build it as an item of its own with the rows of issues 2125 and 2195.

Confirm cards (a choice I had to make to build):

- **C1.** The caution's words: `stock ngspice 45.2 refuses a noise analysis under the KLU
  solver; ASE-L does not hold the run back for it` and the fix `if the run fails at the noise
  analysis, select the `sparse` solver`. The card's example was "…; if this run fails, select
  `sparse`": the product says a sentence and a fix as two parts (`<sentence>. Fix: <fix>`),
  so the example was cut in two.
- **C2.** A typed line that holds more than the door keeps its live line (the rule of issue
  2171, ruled there), also when the door in it was refused.
- **C3.** The strip's `!` writes the stop's line where it stopped a run. Not in the card or
  in `WA/ADD.md`; built because item 1 above puts the strip's runs into the log, and a
  replay of "`N&>`, then `!`" would otherwise run to its end a simulation the session
  stopped (before this item that replay started no run at all). Taking it out is the one
  line at the end of `ase::ui::do_stop` and row WA2194-L5b.
- **C4.** `Display` is not changed (measured: it never brought the schematic window forward).

What I searched before building (COMMON.md, points 76 and 86): `work/kept_check.md` and
`work/confirm_check.md` (2194 clear; 2213 clear with its first thing unbuilt; 2214 clear);
`tests/headless/owed.sh show` read with `bash` (read only) for the item's words: `rule 1619`
(whether a replay runs into the current session or a fresh one) stands NEAR: nothing here
decides it (the rows replay both ways); `rule 0643` is about the words of a refusal: no
refusal's words are changed. The issues' own marks (`RULING IS STILL THE USER'S`, `leave … for
me`) hold none of the item's subjects.

## Join

**After the last pass** (corrected there; it replaces the counts of JA below and adds to
JL; the section `## Last pass` holds the same under "Join, after the last pass"):
- `/usr/bin/grep -c` in `src/ase_window.tcl` after the merge: `ase::ui::run_entry_logged` 23
  lines, `ase::ui::run_line_logged` 8, `ase::ui::no_session_said` 5 (the proc and four
  doors), `ase::netlist_line_off` 6 (three `incr` pairs: `ase::ui::do_run`,
  `ase::ui::do_netlist_recreate`, `ase::ui::camp_netlist_text`), `ase::netlist_made` 2; in
  `src/ase.tcl`: `ase::netlist_line_off` 3 (`ase::netlist_in_place` and the pair in
  `ase::optexport_compose`), `ase::netlist_made` 1 beside its declaration.
- Procs of the last pass that the join must carry whole: `ase::ui::run_entry_logged`,
  `ase::ui::run_line_logged`, `ase::ui::do_run`, `ase::ui::run_for_window`,
  `ase::ui::do_netlist_recreate`, `ase::ui::camp_netlist_text`; in `src/ase.tcl`
  `ase::netlist_in_place` and `ase::optexport_compose` (the landed commit `4b9670323`, the
  measures, has no hunk in either: read with `git diff e167d3484 4b9670323 -- src/ase.tcl`).
- `ase::ui::runquit_answer` (item S's): still ONE line of mine, after
  `catch {ase::ui::do_stop $key}`; it now reads `catch {ase::ui::run_line_logged 1 [list
  ase::ui::do_stop $key] $key}`. Nothing of mine is in `ase::ui::lbl_runquit_ended`: the
  merge copy's commit `4b2a52311` (its sentence reworded for row SL1) meets no hunk of
  mine, and I carry no cure of that row; in my copy SL1 of `test_ase_conv_gui_1460` is
  still red for that one sentence, and no sentence of mine is in its answer.
- Since the last pass also: `ase::ui::do_netlist_recreate <session>` after a Netlist and
  Run that wrote its netlist and was refused (in the file alone), `# refused:
  ase::ui::do_netlist_recreate <session>`, and no `xschem netlist <file>` line from a
  campaign or an export.
- New lines of the log: `ase::ui::do_netlist_recreate <session>` (live, a taken Recreate);
  the run key's taken press is `ase::ui::do_run <session>`; comments `# not replayed:
  <line>: this session's setup is not in the log` and `# refused: ase::ui::do_stop
  <session>`. No longer written: `xschem netlist <file>` at Netlist and Run and Recreate.
  An item that reads the log after an ASE-L run for the netlist's line or the key's name
  must be read again against this (the suites named in `## Repair pass` are turned).
- **Owed by the join, not mine (the second reader's F6, ruled NOT YOURS):** after `Stop it
  and close` at Ctrl+w with two benches in two tabs, the close's line
  (`xschem new_schematic destroy .x1.drw`) closes the OTHER bench's tab at a replay, with no
  box though its simulation runs. It is the tab's line of item R part 2
  (`/home/analog/g13rp`: the line carries its sheet and is proved at a replay). The row the
  join owes: the reader's road `seg_box_two` (two runs under way, Ctrl+w on the first
  bench's tab, `Stop it and close`, the part given again with both windows): the sheet left
  must be the one the session left.

- **JA (ASE-L).** My hunks stand in `ase::ui::do_run`, `ase::ui::do_run_existing`,
  `ase::ui::do_stop`, `ase::ui::do_netlist_recreate`, `ase::ui::optexport`,
  `ase::ui::runquit_answer` and the new `ase::ui::run_entry_logged` (placed after
  `ase::ui::run_key_logged`). Item W's uncommitted work (read: `ase::ui::dp_finish`,
  `ase::ui::viewaway_*`, `ase::ui::set_status`, `ase::ui::rsel_commit`) and item VA's
  (`src/ase.tcl`, the measures; `src/calculator.tcl`) change none of them. After the merge:
  `/usr/bin/grep -c 'ase::ui::run_entry_logged' src/ase_window.tcl` must show the proc, six
  calls in `do_run`, four in `do_run_existing`, one in `do_stop`; and
  `/usr/bin/grep -n 'route_design \$key stay' src/ase_window.tcl` must show `do_run`,
  `do_netlist_recreate`, `optexport` beside the campaign's two.
- **JL (the session log's lines).** New live lines: `ase::ui::do_run <session>` after
  `xschem netlist <file>` (menu and strip), `ase::ui::do_run_existing <session>` (strip),
  `ase::ui::do_stop <session>` (the box, the strip). New comments: `# refused:
  ase::ui::do_run <session>`, `# refused: ase::ui::do_run_existing <session>`. `# refused:`
  is the run key's word; `# declined:` is not used here. Item RA's count of refused run
  lines at a replay is fed as before (`ase::run_refuse`): a replayed `ase::ui::do_run` line
  that meets a run under way is counted.
- **Lists.** `tests/run_regression.tcl`: three lines in each list before
  `"headless/test_no_untitled_litter"]`; `/home/analog/gbs15/R13/check_lists.tcl` answers 500
  and 466 entries, no entry twice, in my copy. The quiz bank: 513 questions, complete.
- **Papers of neighbours changed here** (one bullet each, so that they say the last state):
  issue 2125 (Limits: the session window's entries), issue 2122 (Limits and Open 3: `Recreate`
  and the export), issue 2200 (Limits: the stop's line). The stamp of issue 2122 still says
  `open=5`; its Open 3 is answered by issue 2213 (the join may lower the count).
- `test_run_key_log_line_2125`, row R3's `say:` line (F3).

## Files (`git status --short`)

```
 M doc/claude/issues/2122-a-run-started-in-the-ase-l-window-leaves-the-windows-as-they-are.md
 M doc/claude/issues/2125-the-run-keys-line-in-the-session-log-is-live-only-when-the-press-starts-the-run.md
 M doc/claude/issues/2200-ctrl-w-on-a-bench-whose-simulation-runs-asks-as-quit-does.md
 M src/ase.tcl
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M tests/headless/test_ase_preflight.tcl
 M tests/headless/test_run_from_session_keeps_windows_2122.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2194-the-run-entries-of-the-ase-l-window-write-their-line-by-the-run-keys-rule.md
?? doc/claude/issues/2213-netlist-recreate-and-export-for-optimizer-leave-the-windows-as-a-run-does.md
?? doc/claude/issues/2214-a-noise-analysis-under-the-klu-solver-is-a-caution-not-a-refusal.md
?? doc/claude/left_1915_batch/receipts/R12-WA-fix.md
?? tests/headless/test_ase_netlist_doors_keep_windows_2213.tcl
?? tests/headless/test_ase_run_entries_write_run_line_2194.tcl
?? tests/headless/test_noise_under_klu_is_a_caution_2214.tcl
```
(16 lines of `git status --porcelain`; nothing staged, nothing committed.)

## About my own runs

- The first run of the 2194 suite and a direct run of it ended at their `timeout` (200 s and
  280 s): a row took `exit` away and raised before it gave it back, so the suite's own `exit`
  did nothing. The row now gives `exit` back on every way out. No process was signalled.
- A probe's first run ended at its `timeout` (170 s): `Run Campaign` does its work inside
  the press; the probe now presses from a timer.
- Autosave files (`*~.sch`, `*~.sym`) in my copy, `tests/headless/.scratch` left out: 0 at
  the start, 0 at the end; in `/home/analog/g13eb`: 0 after my runs.
- `/tmp/Xschem.log*`: newest 04:53:52 on 12 December before my first start, 04:53:52 on 12 December after
  my last: no start of mine wrote there (every start carried `TMPDIR=/home/analog/t13/wa`).
- `/home/analog/t13/wa` at the end: empty (the five session logs of the rehearsal and one `Xauthority` file a timed-out run left, removed by their full paths).

## Repair pass

After the second reading (`/home/analog/gbs15/driver/verify13_WA1.md`) and the rulings on it
(`/home/analog/gbs15/R13/rulings13_WA.md`). Clock (by `date`, MST, 12 December 2026): start
08:17:23, end 09:01:49 (inside the 75 minutes). The guard never made me wait. The rule over it, ruled
at the plan: a replayed log must never start, stop or overwrite a run the session did not.

Procs changed in this pass: `ase::ui::run_entry_logged`, `ase::ui::do_run`,
`ase::ui::do_run_existing`, `ase::ui::do_stop`, `ase::ui::do_netlist_recreate`,
`ase::ui::run_for_window`, `ase::ui::runquit_answer` (the same one line, now through the one
writer), `ase::netlist_in_place`, the arm `noise_klu` of `ase::needs_eval` (its comment
only). Added: `ase::ui::run_line_logged`, `ase::ui::session_not_in_log`,
`ase::ui::no_session_said`; the variable `::ase::netlist_line_off`.

### Each ruling

1. **BUILT (F1).** A session whose name's last part is `(unsaved)`
   (`ase::ui::session_not_in_log`) writes `# not replayed: <line>: this session's setup is
   not in the log`, in the file alone, where an entry did its work: Netlist and Run and Run
   (menu, strip, the run key), a Stop that stopped a run (menu, strip, the box), Netlist >
   `Recreate`. One writer, `ase::ui::run_line_logged`. A session on a state view keeps its
   live line. Issue 2194 says in plain words that such a session's runs are not replayed
   until the loaded state is a line of the log; the tip's last sentence now says so (378
   characters of 420).
2. **BUILT (F2)** at Netlist and Run (menu, strip, key) and at Netlist > `Recreate`: the
   netlist's own line is not written (`ase::netlist_in_place` under
   `xschem log_action -suppress push`/`pop` while `::ase::netlist_line_off` is raised by
   `ase::ui::do_run` and `ase::ui::do_netlist_recreate`). The entry's line is the record:
   `ase::ui::do_run <session>`; for Recreate `ase::ui::do_netlist_recreate <session>`,
   written where the netlist was made (the menu's wrapper wrote nothing there before: the
   netlist's line stood for the pick). `xschem netlist` of the editor itself and every other
   caller of `ase::netlist` are untouched.
3. **BUILT (F3).** `ase::ui::do_stop` that finds nothing to stop writes
   `# refused: ase::ui::do_stop <session>` (menu and strip: one call). The box's line as built.
4. **BUILT (F4), 9 lines of code.** `ase::ui::run_for_window`: where the key started the run
   its line is `[list ase::ui::do_run $key]`, under rulings 1 and 2; a refused press is the
   comment of the key's own name, as before; an older log replays as it did.
5. **BUILT (F5).** `ase::ui::no_session_said`, first statement of the three doors: the one
   sentence, nothing started, the door's own press a comment.
6. **NOT MINE (F6).** Named under `## Join` below.
7. **PAPERS, done**: the comment of the arm `noise_klu`; issue 2214 (what stock does, the
   caution at every run, where it stands after a failure, Open 3 as the OPEN card `build`
   recommended / `leave`, a section `For the look`); issue 2194 (a section `The repair
   pass`, the Limits of F10, Open 2); issue 2213 (F11 as a Limit); the stamp of issue 2122
   says `open=4`; the stamp of issue 2214 says `open=3`.

### Rows added or turned, and how each was seen red

Red = the new suite run on my copy with the sources of before this pass put back
(`pre_repair/` in my folder; put back and compared after: `logs/rep/red_*.out`).

| row (suite `test_ase_run_entries_write_run_line_2194`) | ruling | red on the code before the pass |
|---|---|---|
| U3 a door given a session that is not open (both arms) | 5 | red: the libraries' sentence, silence |
| U4, L10 the entries of a session named `(unsaved)` (U4 both arms) | 1 | red: live lines |
| L11 Netlist > Recreate writes its own line | 2 | red: the netlist's line stood there |
| L1, L8, L9, R2 turned: no netlist's line; R2: the netlist written once | 2 | red |
| L5b turned, L5c new: a Stop with nothing running | 3 | red |
| LK the key's line names the session | 4 | red |
| R5 two xschem: the `(unsaved)` part given again | 1 | red: `runs 2 files 1` |
| R6 two xschem: another sheet in front | 2 | red: `netl 2`, this session's file overwritten |
| R7 two xschem: a Stop after the run's end | 3 | red: the replayed run stopped |
| R8 two xschem: the key and a stop, the bench or another sheet in front | 4 | red: run not stopped; `starts 0` |

Turned in the key's own suites: `test_run_key_log_line_2125` rows L1, L7, R3, R4 (its counter
`t_lines` now counts the line that names the session, and the key's own name written live
counts as a hundred), its stale `say:` line of R3 (my F3); `test_ase_run_key_1764` row RK10.
Row L9 of that suite is turned too, and it is a change of what the log holds: a pick of
the session window's Netlist and Run made INSIDE the key's work (the row's stand-in) now
leaves its own live line through the menu's wrapper (the netlist's line, which stood for
that pick, is gone); the key's press is still the comment. One run in the session, one
live line. Seen red on the sources of before the pass (`logs/rep/red2_*.out`): 2194
fifteen rows (U3 U4 L10 L11 L1 L5b L5c L8 LK L9 R2 R5 R6 R7 R8), 2125 rows L1 L7 R3 R4, 1764
row RK10. Row L9 of 2125 was NOT run against those sources after it was turned: what is
measured is the repaired code's answer `{1 1}` against the old expectation `{0 1}`.
Tips: the proof and one clause of the older tip `run-key-refused-log-comment` (its proof
quoted the line of `ase::ui::run_for_window` that this pass replaced; `test_startup_quiz`
row A15 was red on it until then).

### What changed that nobody asked for

- A refused or mistyped door now leaves `# refused: <door> <name>` in the log where the
  session is not open (it was the typed line, live).
- The strip's `!` with nothing running writes the comment (it wrote nothing).
- Netlist > `Recreate` taken writes `ase::ui::do_netlist_recreate <session>` (it wrote the
  netlist's line): a replay recreates the netlist from the session's own design.
- A script or a typed line of several commands that calls `ase::ui::do_run` no longer
  leaves the netlist's line.

### Gaps

- R6 and R8 have ONE bench and another sheet (of no session) in front, not two benches with
  two ASE-L windows as the reader's `r_repA_bfront` and `r_xwA`: "touches no other bench" is
  shown as "runs the session it names with another sheet in front".
- The campaign's entries were read, not driven: the form's `Run` is a button
  (`ase::ui::camp_run`, no wrapper) and no proc of the campaign hands a line to the log, so
  they write no run line of their own, for any session. What the log holds for them is the
  netlist's own line, as before: they, `Export for Optimizer…` and the convergence aid
  still write it (F2's hazard stands there, also in an `(unsaved)` session).
- The wrapper of a menu's pick in the `(unsaved)` session is driven on the display arms
  only (the doors are called on `--nogui`).
- No run in the user's form and none on stock ngspice in this pass.
- Whether Session > `Save State As` gives such a session another name was not read: while
  its name ends in `(unsaved)` its lines are comments.

### What the rulings did not foresee

- **A refused Netlist > `Recreate`** still leaves the menu's live line (as before the
  item): given again it recreates a netlist the session did not. By the rule over all it
  should be `# refused:`; four calls. Not built (not ruled). Recommended: `build`.
- **A typed line of several commands in an `(unsaved)` session** stays live (issue 2171's
  rule against turning a line that did work into a comment): the two rules meet there.
- **The other callers of `ase::netlist`** (above).
- **Older tips and rows quoted the key's old line** (one tip, five rows): turned here.
- The fresh xschem of the R rows runs `--nolog` (the reader's F9): its own log is not read.
  WA2213-S2 calls the door by name, K2 to K4 hold a stand-in simulator: as they were.

### What the driver must decide after the pass

1. **A refused Netlist > `Recreate` as `# refused:`** (four calls, by the key's rule).
   Recommended: `build`, at the join or in the third batch.
2. **The netlist's own line at the other doors** (`Export for Optimizer…`, the campaign, the
   convergence aid, a typed `ase::netlist`). Recommended: a card, `build` the same way, each
   door with a line of its own that names its session.
3. **Issue 2214, Open 3**: the cure said again beside the failure's line. Recommended: `build`.
4. **The words of the new comment** (`# not replayed: …: this session's setup is not in the
   log`): as ruled; a confirm card for the page.
5. **Two benches with two ASE-L windows at a replay** (the reader's shapes) are not in a row
   of mine. Recommended: the reader's own probes (`WAv/p_session.tcl`, `WAv/p_replay.tcl`)
   run once more on the merged copy.

### Runs after the last edit (checks passed on `--nogui` / the display / `--logdir`)

The last edit of a source was at 08:33 (the older tip's proof); every run below is later
(`logs/batchRF.txt`, 08:39 to 08:51). The one edit after that is row L9 of
`test_run_key_log_line_2125` (a test's expectation, 08:45: the first three-arm run showed
it red on `--logdir`, see the rows above), and that suite was run again on the three arms.
Every start went through the guard (`guard: 0` on every line), `nice -n 15 ionice -c 3`,
`env -u DISPLAY AUDIT_DISPLAY=private TMPDIR=/home/analog/t13/wa`, one at a time.

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_ase_run_entries_write_run_line_2194` | 4 | 4 | 29 |
| `test_ase_netlist_doors_keep_windows_2213` | 1 | 4 | 4 |
| `test_noise_under_klu_is_a_caution_2214` | 4 | 4 | 4 |
| `test_ctrl_w_asks_while_bench_runs_2200` | 2 | 21 | 23 |
| `test_save_note_names_the_tab_2197` | 3 | 12 | 12 |
| `test_whole_sentence_says_tab_2198` | 6 | 11 | 11 |
| `test_replay_says_refused_run_lines_2195` | 2 | 11 | 11 |
| `test_typed_replay_asks_at_quit_line_2229` | 4 | 20 | 21 |
| `test_ase_log_last_line_names_the_door_2014` | 4 | 13 | 13 |
| `test_ase_run_asks_at_close_1979` | 4 | 10 | 10 |
| `test_quit_asks_again_1998` | 11 | 34 | 34 |
| `test_quit_second_press_2051` | 0 (it checks nothing without a display) | 17 | 17 |
| `test_simulate_stop_line_2054` | 3 | 7 | 8 |
| `test_ase_join_run_bars_forms_2188` | SKIP | 29 | 29 |
| `test_ase_run_key_1764` | 4 | 18 | 19 |
| `test_ase_run_key_minimized_ciw_2013` | 2 | 13 | 13 |
| `test_ase_run_key_refused_keyboard_2068` | 2 | 21 | 21 |
| `test_run_key_answers_busy_2124` | 4 | 9 | 9 |
| `test_run_key_log_line_2125` (run again after its row L9 was turned) | 1 | 1 | 16 |
| `test_thing_in_hand_given_up_by_u_2117` | 2 | 2 | 36 |
| `test_selflog_grep_guard` | 392 | 392 | 396 |
| `test_startup_quiz` | 710 | 795 | 795 |
| `test_issue_stamp` | 102 | 102 | 102 |
| `test_ase_conv_gui_1460` | RED (row SL1 alone, as before the item): 1 FAILED (44 passed) | RED (row SL1 alone, as before the item): 1 FAILED (104 passed) | RED (row SL1 alone, as before the item): 1 FAILED (104 passed) |
| `test_run_from_session_keeps_windows_2122` | 1 | 10 | 10 |
| `test_netlist_log` | pass | - | pass |
| `test_ase_notice_asked_at_netlist_2126` | 2 | - | 10 |
| `test_ase_op_cards_on_edited_bench_1938` | 26 | - | 28 |
| `test_ase_trip_home_takes_its_sheet_2177` | 54 | - | 64 |
| `test_ase_core` | 697 | - | - |
| `test_ase_preflight` | 381 | - | - |
| `test_home_isolation` | 123 | - | - |
| `test_registered_banner_1626` | 10 | - | - |
| `test_no_untitled_litter` | 21 | - | - |

The neighbours of the first pass that are not in the table (`planRX.txt`, verdicts `logs/batchRX.txt`), each on `--logdir` and on `--nogui`, after the last edit: 75 runs, 75 green.


The one red of the table, `test_ase_conv_gui_1460` row SL1, is the sentence of item S's
`ase::ui::lbl_runquit_ended` that the merge copy's commit `4b2a52311` rewords; its answer
names that one line and no line of mine (my copy stands one commit before it).
`test_ase_join_run_bars_forms_2188` skips itself without a display.

### End state of the pass

- `git status --porcelain`: 18 lines (nothing staged, nothing committed):
```
 M doc/claude/issues/2122-a-run-started-in-the-ase-l-window-leaves-the-windows-as-they-are.md
 M doc/claude/issues/2125-the-run-keys-line-in-the-session-log-is-live-only-when-the-press-starts-the-run.md
 M doc/claude/issues/2200-ctrl-w-on-a-bench-whose-simulation-runs-asks-as-quit-does.md
 M src/ase.tcl
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M tests/headless/test_ase_preflight.tcl
 M tests/headless/test_ase_run_key_1764.tcl
 M tests/headless/test_run_from_session_keeps_windows_2122.tcl
 M tests/headless/test_run_key_log_line_2125.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2194-the-run-entries-of-the-ase-l-window-write-their-line-by-the-run-keys-rule.md
?? doc/claude/issues/2213-netlist-recreate-and-export-for-optimizer-leave-the-windows-as-a-run-does.md
?? doc/claude/issues/2214-a-noise-analysis-under-the-klu-solver-is-a-caution-not-a-refusal.md
?? doc/claude/left_1915_batch/receipts/R12-WA-fix.md
?? tests/headless/test_ase_netlist_doors_keep_windows_2213.tcl
?? tests/headless/test_ase_run_entries_write_run_line_2194.tcl
?? tests/headless/test_noise_under_klu_is_a_caution_2214.tcl
```
- Autosave files (`*~.sch`, `*~.sym`) in my copy, the scratch root left out: 0 before the pass, 0 after.
- `/tmp/Xschem.log*`: newest 04:53:52 on 12 December before the pass and after it (every start carried
  `TMPDIR=/home/analog/t13/wa`).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`;
  `check_lists.tcl`: 500 and 466 entries, no entry twice; the quiz bank complete, 513.
- Folders I left in `/home/analog/gbs15/R13/WA/`: `pre_repair/` and `post_repair/` (the two
  Tcl sources before and after this pass, for the red runs), `logs/rep/` (the red runs),
  `logs/batch/` (every run's output), and the five rehearsal homes `reh/home.*` of the
  first pass (89 MB). Nothing was removed that I did not make.
- The red runs put the sources of before the pass back into `src/` of my copy for the
  length of one suite and then the repaired ones again (`cmp` against `post_repair/` after
  each: identical).

## Cards

The cards of the item after its three passes (none is `delegated`; the two that need the
user's own steps are the looks). Answered by the passes and no longer cards: the first
part's O2 (the run key's line before a stop's line: built, ruling 4 of the repair pass) and
its point 6 (the stamp of issue 2122 says `open=4`).

Open:
- **Issue 2213, Open 2 / issue 2122, Open 2**: a minimized schematic window is still put
  back on the screen at `Recreate`, the export and a run (the card's half that was not
  chosen). Options: `leave`; `stay-minimized`.
- **Issue 2214, Open 3**: say the cure again beside the failure's line when a run with a
  noise analysis under KLU fails at it. Options: `build` (recommended); `leave`.
- **Issue 2194, Open 2 (third batch)**: the state a session of Tools > `Launch ASE-L` loads
  becomes a line of the log, so that its runs can be replayed; with it, a session kept by
  Session > `Save State As` that is still named `(unsaved)`.
- **Third batch (the closing read's C7, older)**: with no display none of the sentences of
  these doors is printed.
- **A typed or scripted `ase::netlist`** still leaves the netlist's own line. Options:
  `leave` (recommended: a typed line is the user's own); `build`.

Confirm (a choice made to build, or ruled at the plan):
- The caution's words of issue 2214 (a sentence and a fix as two parts).
- The strip's `!` writes the stop's line where it stopped a run.
- `# not replayed: <line>: this session's setup is not in the log` for a session named
  `(unsaved)`.
- The run key's taken press is written as `ase::ui::do_run <session>`.
- A netlist that was written by a press then refused is `ase::ui::do_netlist_recreate
  <session>`, in the log file alone.
- A campaign and an export leave no line: a replay repeats neither.

Looks (the user's steps): issue 2214, `For the look` (stock ngspice, where the caution
stands after the failure); issue 2213, Open 1 (the two doors on the user's own X server).

## Last pass

After the closing read (`/home/analog/gbs15/driver/verify13_WAc.md`) and the rulings on it
(`/home/analog/gbs15/R13/rulings13_WA_last.md`). Clock (by `date`, MST, 12 December 2026):
start 10:15:08, end 10:45:25 (of 60 minutes). The guard never made me wait. Tcl only, nothing
built, nothing committed.

Procs changed in this pass: `ase::ui::run_entry_logged` (the early return; a fourth
argument `as`), `ase::ui::run_line_logged` (a fourth argument, the file alone),
`ase::ui::do_run`, `ase::ui::run_for_window`, `ase::ui::do_netlist_recreate`,
`ase::ui::camp_netlist_text`, `ase::netlist_in_place` and `ase::optexport_compose`
(`src/ase.tcl`); the comments over `ase::ui::run_entry_logged` and
`ase::ui::run_key_logged`. Added: the variable `::ase::netlist_made`.

### Ruling by ruling

1. **C1, BUILT.** `ase::ui::run_entry_logged`: inside the run key's work (`runfrom` is
   `sheet`) a session that `ase::ui::session_not_in_log` names, where a wrapper is writing
   the pick (`door_press_wrapper`), goes on to the comment and `-nothing` as at the other
   entries; the key's own call (no wrapper) and a session on a state view return as before.
   Row L9 of `test_run_key_log_line_2125` is untouched. Rows L12 and R9 (two xschem).
2. **C2, BUILT.** `ase::netlist_in_place` counts the netlists it writes
   (`::ase::netlist_made`); `ase::ui::do_run` whose run is refused after that count moved
   writes `ase::ui::do_netlist_recreate <session>` and then `# refused: ase::ui::do_run
   <session>`; the run key's work is told and writes the same line before its own comment
   (`ase::ui::run_for_window`). For a session that is not in the log the line is the
   comment. **Built otherwise in one respect:** the live line goes into the log file alone
   and is not echoed in the Command window, so that the refusal's sentence stays the last
   line there (the key's rule for a refused press). Rows L13 (the menu), L13k (the key),
   R10 (two xschem, a run directory with no netlist: the netlist written once, the run made).
3. **C3, BUILT.** `ase::ui::no_session_said` is the first statement of
   `ase::ui::do_netlist_recreate`: the four doors that have a line of their own in the log
   say it. Row U3, now four doors.
4. **(a) BUILT.** `ase::ui::do_netlist_recreate` at its four ways out that write no netlist
   (a run under way, a campaign, a design that cannot be reached, a netlist that could not
   be written): `# refused: ase::ui::do_netlist_recreate <session>`. Rows L14, R11.
   **(b) BUILT.** `ase::ui::camp_netlist_text` and `ase::optexport_compose` raise the count
   that `ase::netlist_in_place` reads: no bare `xschem netlist <file>` line. The campaign's
   entries have no line of their own (the form's `Run` is a button; the log held the bare
   line alone) and none is made up: one Limit in issue 2194 says a replay repeats no
   campaign and no export. The convergence aid makes no netlist: issue 2194's Limit and this
   receipt's earlier words are corrected here. `ase::ui::var_find_netlist_write`: read, not
   changed: `ase::ui::var_find` holds the log for the whole of a Find (`xschem log_action
   -suppress push` and `pop` around it), so its netlist never wrote a bare line. Rows L15,
   R12 (two xschem, another sheet in front: this session's file as it was, no folder of an
   export left in the temp folder).
5. **LEFT, as ruled**: one Limit line in issue 2194 (`Save State As` keeps `(unsaved)`).
6. **C4, done**: issue 2125 ("What it does now": the key's live line); the two source
   comments; issue 2194's Limits (the export, the campaign, the convergence aid, `Save State
   As`); issue 2214's look (four lines in a session started by `Launch ASE-L`); `## Cards`
   above.
7. **C5**: the rows of rulings 1 to 4 above. **R5** pins that the part an `(unsaved)`
   session writes starts no run and writes no file when it is given again; it is red on
   the first cut of this item (which wrote the live line: `runs 2 files 1`,
   `logs/rep/red_2194_logdir.out`) and green on the code before the item, which wrote no
   run line at all: it was not "red first" against that code.
8. **C6**: a state view really called `(unsaved)`: one Limit line in issue 2194.
   `ase::netlist_in_place` passes the engine's error on whole (`return -options $nlopts
   $nlres`: its code and its trace); row U5 (both arms).
9. **C7, NOT built** (as ruled): a card for the third batch, in `## Cards`.

### How the rows were seen red

The 2194 suite run on my copy with the two sources of before this pass put back
(`post_repair/` in my folder), then the sources of this pass again (`cmp` against
`post_last/`: identical): `logs/last/red_2194_logdir.out`: red U3, L12, L13, L14, L15, R9
(`runs 1 files 1`), R10 (`starts 0 netl 0 nl 0`), R11 (`netl 1`), R12 (`netl 2`, this
session's file overwritten, one folder `asexp_*` left in the temp folder, which the row
took away again), and R6 with R12 (both read this session's file). A second such run after rows U5 and L13k were added (`logs/last/red2_2194_logdir.out`): twelve rows red, U5 (`NONE` for the error's code) and L13k (the comment alone) among them.

### What I did not foresee

- **Taking the bare line away at the export and the campaign needs `-nothing` in its
  place.** The bare line had kept the menu's wrapper quiet; without it the wrapper would
  have written `ase::ui::optexport <session>` live, and a replay would have stood at the
  folder chooser. `xschem log_action -nothing` after the netlist keeps the record at no
  line.
- **The suite's own time.** `test_ase_run_entries_write_run_line_2194` on `--logdir` now
  takes about 105 s of the runner's 200 s. Its second xschem carries its own bound, 110 s,
  shorter than the runner's (it was 400 s, longer than the runner's); a run made to see
  rows red names a longer one in `WA2194_FRESH_BOUND` together with `SUITE_TIMEOUT`.
- **A refusal said when the deck is made, in a session named `(unsaved)`**: the line of
  what was done is the comment there (by `ase::ui::run_line_logged`); in no row.
- The run key's road of ruling 2 had no row in the rulings: L13k.
- **Two older tips quoted the line of `ase::ui::do_netlist_recreate` that ruling 4 (a)
  changed** (`ase-recreate-own-design-window`, `ase-recreate-export-windows-stay`:
  `test_startup_quiz` row A15 red on `--logdir` and the display in this pass's first run,
  `logs/batchL2.txt`). Their proofs now quote the line as it stands; the questions are
  still right; the quiz was run again on the three arms, green.
- No new tip: what a designer notices of this pass is inside the tip of issue 2194.
- The rows were added in two steps (U5 and L13k after the first red run), so there are two
  red runs.

### Join, after the last pass (it replaces the counts above)

- `/usr/bin/grep -c` in `src/ase_window.tcl` after the merge: `ase::ui::run_entry_logged` 23
  lines, `ase::ui::run_line_logged` 8, `ase::ui::no_session_said` 5 (the proc and four
  doors), `ase::netlist_line_off` 6 (three `incr` pairs: `ase::ui::do_run`,
  `ase::ui::do_netlist_recreate`, `ase::ui::camp_netlist_text`), `ase::netlist_made` 2; in
  `src/ase.tcl`: `ase::netlist_line_off` 3 (`ase::netlist_in_place` and the pair in
  `ase::optexport_compose`), `ase::netlist_made` 1 beside its declaration.
- `ase::optexport_compose` and `ase::netlist_in_place` are in `src/ase.tcl`, where the
  landed commit `4b9670323` (the measures) has 93 lines: read with `git diff e167d3484
  4b9670323 -- src/ase.tcl`, no hunk of it stands in a proc of this item.
- `ase::ui::runquit_answer` (item S's): still the ONE line of mine, as after the repair
  pass; nothing of mine in `ase::ui::lbl_runquit_ended`.
- New in the log since the last pass: `ase::ui::do_netlist_recreate <session>` after a
  Netlist and Run that wrote its netlist and was refused (file alone); `# refused:
  ase::ui::do_netlist_recreate <session>`; no `xschem netlist <file>` line from a campaign
  or an export. A suite that reads the log for the netlist's line after `Run Campaign`,
  `Re-run Point` or the export must be read against this (the suites of the campaign and
  the export that I ran are green: the list above).
- The close's line of the first reading's F6 is still owed by the join (item R part 2).

### Runs after the last edit (checks passed)

The sources were last edited at 10:18 (the code) and 10:37 (the two tips' proofs); the 2194
suite at 10:27. `logs/batchL2.txt` (10:25 to 10:39) holds the family and the neighbours,
`logs/batchL3.txt` (10:39 to 10:42) the 2194 suite and the quiz again. Every start: the
guard (`guard: 0` on every line), `nice -n 15 ionice -c 3`, `env -u DISPLAY
AUDIT_DISPLAY=private TMPDIR=/home/analog/t13/wa`, one at a time, the runner's own
`timeout` on each xschem start and no shorter one outside it.

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_ase_run_entries_write_run_line_2194` | 5 | 5 | 39 |
| `test_ase_netlist_doors_keep_windows_2213` | 1 | 4 | 4 |
| `test_noise_under_klu_is_a_caution_2214` | 4 | 4 | 4 |
| `test_run_key_log_line_2125` | 1 | 1 | 16 |
| `test_startup_quiz` | 710 | 795 | 795 |
| `test_issue_stamp` | 102 | - | 102 |

Once each (the family of the closing read on `--logdir`, then the neighbours of this pass's procs: the campaign, the export, Recreate, the netlist), `61` runs: `ase_run_key_1764` 19 (logdir); `ase_run_key_minimized_ciw_2013` 13 (logdir); `ase_run_key_refused_keyboard_2068` 21 (logdir); `run_key_answers_busy_2124` 9 (logdir); `thing_in_hand_given_up_by_u_2117` 36 (logdir); `ase_join_run_bars_forms_2188` 29 (logdir); `ctrl_w_asks_while_bench_runs_2200` 23 (logdir); `save_note_names_the_tab_2197` 12 (logdir); `whole_sentence_says_tab_2198` 11 (logdir); `replay_says_refused_run_lines_2195` 11 (logdir); `typed_replay_asks_at_quit_line_2229` 21 (logdir); `ase_log_last_line_names_the_door_2014` 13 (logdir); `ase_run_asks_at_close_1979` 10 (logdir); `quit_asks_again_1998` 34 (logdir); `quit_second_press_2051` 17 (logdir); `simulate_stop_line_2054` 8 (logdir); `selflog_grep_guard` 396 (logdir); `ase_conv_gui_1460` RED: 1 FAILED (104 passed) (logdir); `ase_core` 697 (nogui); `ase_preflight` 381 (nogui); `ase_optexport` 70 (nogui); `ase_campaign_while_running_1939` 22 (logdir); `ase_run_says_no_netlist_1984` 18 (logdir); `ase_trnoise_gui_1467` 65 (logdir); `notice_in_log_and_status_field_1970` 11 (logdir); `run_keyboard_stays_2121` 32 (logdir); `netlist_holds_window_1924` 133 (logdir); `ase_find_var_1909` 303 (logdir); `op_values_marked_after_edit_1962` 37 (logdir); `netlist_log` pass (logdir); `run_from_session_keeps_windows_2122` 10 (logdir); `ase_recreate_own_window_1933` 10 (logdir); `ase_netlist_refused_in_edited_block_1937` 25 (logdir); `ase_op_cards_on_edited_bench_1938` 28 (logdir); `ase_notice_asked_at_netlist_2126` 10 (logdir); `ase_trip_home_takes_its_sheet_2177` 64 (logdir); `ase_run_writes_and_deletes_1968` 30 (logdir); `ase_status_bar_says_it_1948` 48 (logdir); `ase_campaign_gui_1464` 164 (logdir); `ase_run_campaign_checks_1932` 25 (logdir); `ase_rerun_point_empty_folder_2016` 12 (logdir); `ase_rerun_point_keeps_rows_2017` 9 (logdir); `ase_rerun_front_row_keeps_2181` 9 (logdir); `ase_campaign_stop_entries_1965` 30 (logdir); `ase_campaign_rerun_running_dash_1985` 31 (logdir); `ase_campaign_says_why_1947` 17 (logdir); `ase_campaign_nostart_ase_once_2058` 6 (logdir); `ase_campaign_point_folder_sentence_2057` 10 (logdir); `ase_campaign_stop_and_front_1946` 38 (logdir); `ase_campaign_table_unwritable_2182` 9 (logdir); `way_down_while_a_point_runs_2103` 16 (logdir); `netlist_unworked_line_said_1989` 26 (logdir); `ase_stopped_run_and_exit_1964` 20 (logdir); `ase_window` 392 (logdir); `ase_saved_results_1705` 92 (logdir); `ase_way_home_three_doors_1983` 20 (logdir); `ase_way_home_words_come_down_2090` 16 (logdir); `ase_way_home_sentence_comes_down_2127` 16 (logdir); `ase_rerun_point_bench_words_2018` 15 (logdir); `home_isolation` 123 (nogui); `no_untitled_litter` 21 (nogui).

Not green: `test_ase_conv_gui_1460` on `logdir`: RED: 1 FAILED (104 passed).
`test_ase_conv_gui_1460` row SL1 is red in my copy for the one sentence of item S's
`ase::ui::lbl_runquit_ended` that the merge copy's commit `4b2a52311` rewords: its answer
names that line and no line of mine.


### End state of the pass

- `git status --short`: 18 lines (nothing staged, nothing committed):
```
 M doc/claude/issues/2122-a-run-started-in-the-ase-l-window-leaves-the-windows-as-they-are.md
 M doc/claude/issues/2125-the-run-keys-line-in-the-session-log-is-live-only-when-the-press-starts-the-run.md
 M doc/claude/issues/2200-ctrl-w-on-a-bench-whose-simulation-runs-asks-as-quit-does.md
 M src/ase.tcl
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M tests/headless/test_ase_preflight.tcl
 M tests/headless/test_ase_run_key_1764.tcl
 M tests/headless/test_run_from_session_keeps_windows_2122.tcl
 M tests/headless/test_run_key_log_line_2125.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2194-the-run-entries-of-the-ase-l-window-write-their-line-by-the-run-keys-rule.md
?? doc/claude/issues/2213-netlist-recreate-and-export-for-optimizer-leave-the-windows-as-a-run-does.md
?? doc/claude/issues/2214-a-noise-analysis-under-the-klu-solver-is-a-caution-not-a-refusal.md
?? doc/claude/left_1915_batch/receipts/R12-WA-fix.md
?? tests/headless/test_ase_netlist_doors_keep_windows_2213.tcl
?? tests/headless/test_ase_run_entries_write_run_line_2194.tcl
?? tests/headless/test_noise_under_klu_is_a_caution_2214.tcl
```
- Autosave files (`*~.sch`, `*~.sym`) in my copy, the scratch root left out: 0 before the pass, 0 after.
- `/tmp/Xschem.log*`: newest 04:53:52 on 12 December before the pass and after it. `/tmp/xschem_emergencysave_*`:
  97 folders `/tmp/xschem_emergencysave_tb_*` (87) and `_blk_*` (10) appeared between 10:20 and 10:26; my suites hold no cell of those names, none appeared during my later runs (to 10:44), and other sessions' suites were running: I take them for another session's; I removed none.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`;
  `check_lists.tcl /home/analog/g13wa`: 500 and 466 entries, no entry twice, no stray entry;
  the quiz bank complete, 513.
- Folders I left in `/home/analog/gbs15/R13/WA/`: `pre_repair/`, `post_repair/`,
  `post_last/` (the sources at each stage, for the red runs), `logs/` (every run), the five
  rehearsal homes `reh/home.*` of the first pass. `/home/analog/t13/wa` is empty.

## The driver's own check (after the last pass), 11:18 on 12 December

Read by the driver: the last pass's source diff (`ase::ui::run_entry_logged` and its `as`,
`ase::ui::run_line_logged` and its `fileonly`, `ase::ui::do_netlist_recreate`'s ways out,
`ase::ui::camp_netlist_text`, the export's netlist in `ase::optexport_compose`, `ase::netlist_in_place`).
Run by the driver in this copy, one start at a time, each on the `--nogui` arm, a private display and
`--logdir`, with a temp folder of its own: the item's three suites, `test_run_key_log_line_2125`, the run
entries' family the closing reader ran, `test_ase_preflight`, `test_run_from_session_keeps_windows_2122`
and the fences. Every run said PASS but one suite: `test_ase_conv_gui_1460`, row SL1, red on the three
arms in THIS copy for a sentence of another item (the close button's sentence of issue 2200) that the merge
copy has reworded since; the merge copy's fence after the pick runs that suite again. The stamp check said
ok; the lists hold no stray entry. No session log was written outside the temp folder and no autosave file
was left in the copy.
Not run by the driver: the whole regression (once, in the merge copy, before the landing); a real `Run
Campaign`; the look steps as typed (the rehearsal after the landing).
