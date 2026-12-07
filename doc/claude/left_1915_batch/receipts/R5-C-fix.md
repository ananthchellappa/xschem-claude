# R5-C: issue 1939, the campaign runner while a campaign runs (fifth round, item C)

Builder C of the fifth round, alone, in `/home/analog/g5c` (clone at `69c1848f5`), 6 to 7
December 2026 (started 23:27 MST). Nothing committed. Probes, logs and pictures:
`/home/analog/gbs15/R5/C/`. Issue file:
`doc/claude/issues/1939-while-a-campaign-runs-the-other-run-entries-are-refused-its-index-says-dash-and-a-shared-reason-is-said-once.md`.

Verdict: **done**, three parts, after a second and a third pass on the second reader's
findings (the last two sections, "Second pass" and "Third pass", which also say where the
sections before them are no longer the last word; the rule for who is refused is the third
pass's: every entry of every session). Thirteen entries on the issue file's Open list, one
of them a finding left to the user on purpose (the run key says nothing while a point is
waited for).

## 1. What the user saw and why

### Part 1: the run entries while a campaign runs (card `run-entries-while-campaign-runs`)

Seen on the unrepaired Tcl in the user's form (`look/logs/o1920.txt`, their start line on the
bandgap bench, Temperature `27 27 27 27`, pressed with one point done):

- Simulation > `Netlist and Run`: `Status: Running`, no line; the Command window said `ASE: 468
  device OP save card(s) prepared …`; the bench was netlisted and its simulator ran beside the
  points (a `tb_bandgap_ase.raw` was in the run directory when the campaign ended).
- Simulation > Netlist > `Recreate`: `ase: netlist written: …/tb_bandgap.spice` (the file's time
  moved while the campaign ran).
- The run key's door (Tools > `Netlist and Run (ASE-L)`): during a point's wait the stand-in
  rows got `ase: the editor is busy; Netlist and Run was not started. Press the key again.`
  (row W1 on the unrepaired Tcl), a cure that cannot work before the campaign ends.
- A second campaign: the form closed and opened again shows `Run Campaign` live; pressed, a
  second campaign ran inside the first (row W2 on the unrepaired Tcl: four more points handed
  to the simulator).
- The other way round: `Run Campaign` clicked while an ordinary run was under way left
  `Status: Running` and no line; the one sentence went to the Command window as a note.

The cause, by proc: `ase::ui::run_busy` asks `ase::run_in_flight` for the session's OWN results
file; the points of a campaign write results files of their own (`ase::campaign_shard_state`),
so `ase::ui::do_run`, `ase::ui::do_run_existing` and `ase::run_deck` saw nothing in the way.
That a campaign was under way was known only to `ase::ui::dlg(<key>,camp,running)`, which
`ase::ui::campaign_dialog` sets to 0 whenever the form is opened, and which core and another
session cannot see. `ase::campaign_run` holds the stack for the whole campaign (each point is
waited for in `ase::campaign_wait`), so a second one started from an event ran inside it.

### Part 2: the index file (card `campaign-index-after-stop`)

`ase::campaign_index_row` filled the results file and the measurements of every point from
what its folder held, whether the point had an exit code or not. After a stopped run, and
while a run was on its way over an earlier one, a row read `shard-0003 27 -
shard-0003/tb_bandgap_ase.raw 9.84638e-01` (the second reader's measurement; row I1 on the
unrepaired Tcl: `shard-0002 8 - shard-0002/bench_ase.raw 1.5`).

### Part 3: the reason (card `failed-points-reason`)

`ase::run_done` echoes `ase::lbl_run_first_error` for every run that failed, so each point
of a campaign said the same line (row E1 on the unrepaired Tcl: four quotes for four points).

## 2. What changed

Procs CHANGED (the driver joins by this list):

- `src/ase.tcl`: `ase::netlist`, `ase::run`, `ase::run_existing`, `ase::run_deck`,
  `ase::run_done`, `ase::campaign_index_row`, `ase::campaign_run`, `ase::campaign_rerun`.
- `src/ase_window.tcl`: `ase::ui::do_netlist_recreate`, `ase::ui::do_run`,
  `ase::ui::run_for_window`, `ase::ui::optexport`, `ase::ui::do_run_existing`,
  `ase::ui::camp_run`, `ase::ui::campres_rerun`.

Procs NEW:

- `src/ase.tcl`: `ase::campaign_live_begin`, `ase::campaign_live_end`,
  `ase::campaign_blocking`, `ase::campaign_busy_refusal`, `ase::campaign_busy_text`,
  `ase::campaign_busy`, `ase::campaign_reason_seen`, `ase::campaign_reason_where`,
  `ase::campaign_reason_lines`, `ase::campaign_run_points` (the points loop of
  `ase::campaign_run`, moved out unchanged so that the entry can be taken out whichever way
  the points end).
- `src/ase_window.tcl`: `ase::ui::camp_busy`, `ase::ui::camp_busy_lift`,
  `ase::ui::camp_note_refused`, `ase::ui::lbl_run_busy_for`.

No longer called, left in place: `ase::ui::lbl_campres_rerun_busy` (row L1 holds core's
sentence equal to it). Signatures: `ase::campaign_run` and `ase::campaign_rerun` take one more
optional last argument, the session key.

In each `ase::ui::` door the change is ONE line near the top (a call of `ase::ui::camp_busy`),
except `ase::ui::camp_run`, `ase::ui::campres_rerun` (their busy arms) and
`ase::ui::run_for_window` (its busy arm). Item F works in the same file: `ase::ui::optexport`
has my one line after its `run_busy` line; `ase::ui::campaign_dialog` is NOT touched.

How it works:

1. `ase::campaign_run` and `ase::campaign_rerun` write an entry (what, the bench's run
   directory, the session, the number of points) into one table around their own points and
   take it out whichever way they end. `ase::campaign_blocking state entry session` answers
   the entry in the way: for `campaign` and `rerun` anything under way in this xschem; for
   `run`, `existing` and `netlist` a campaign of the same session or of the same run
   directory. A point's own state is never refused. `ase::campaign_busy_refusal` mints the
   sentence and its cure once (core's refusal shape); the words of the menus are typed there
   and held equal to the window's labels by row L1.
2. The doors ask before they act (`ase::ui::camp_busy`: Command window, `Status: Error`, the
   line over the status bar, through `ase::ui::door_refused`). Core raises for a script
   (`ase::run`, `ase::run_existing`, `ase::run_deck`, `ase::netlist`) and answers `status
   refused` from the two campaign procs.
   A refused `Run Campaign` also writes its sentence as the first line of the Campaign
   form's note (`ase::ui::camp_note_refused`, called only from `ase::ui::camp_run`; the
   note's own proc `ase::ui::camp_note` and `ase::ui::camp_sync` are not touched, and the
   next sync writes the note anew). The run key's door also brings the Command window
   forward (`ase::run_ciw_raise`, as `ase::run_refuse` does for that key).
3. `ase::campaign_index_row`: one condition, `set ran [expr {$exitcode ne {}}]`; a point with
   no exit code reads nothing from its folder.
4. `ase::run_done` asks `ase::campaign_reason_seen` before it quotes the error line; the
   campaign's entry collects line, cure and points; `ase::campaign_run` says
   `ase::campaign_reason_lines` when the entry is taken out.

Other files: `src/startup_quiz_bank.tcl` (a new question `campaign-refuses-other-runs`; the
proof of `campaign-run-follows-axes` held `![P_body ::ase::run {campaign}]`, which the new
gate in `ase::run` made false while the question is still right: it now says
`![P_body ::ase::run {campaign_run}] && ![P_body ::ase::run {campaign_step}]`),
`tests/run_regression.tcl` (the suite in `hcases` and `dcases`),
`tests/headless/test_ase_campaign_relative_include_1929.tcl` (rows R10 and G2 held "the line
once per point"; they now hold the ruling: the line once, two finish lines, the closing line).

## 3. Rows, and how each was seen red

`tests/headless/test_ase_campaign_while_running_1939.tcl`: 12 rows on the no-window arm, 16
on the display arm. Seen red by running the same file with `XSCHEM_SHAREDIR` set to
`/home/analog/gbs15/R5/C/before` (the files of `src/` with `ase.tcl` and `ase_window.tcl` as
`git show HEAD:` gives them): the final file, `logs/RED3_gui.txt` `RESULT: 16 FAILED (0 passed)` and
`logs/RED3_nogui.txt` `RESULT: 12 FAILED (0 passed)`. Earlier cuts of the file the same way: before row E4
and the note part of W2 and W3, `logs/RED2_gui.txt` `RESULT: 15 FAILED (0 passed)` and
`logs/RED2_nogui.txt` `RESULT: 11 FAILED (0 passed)`; before row C3, `logs/RED_gui.txt`
`RESULT: 14 FAILED (0 passed)`, `logs/RED_nogui.txt` `RESULT: 10 FAILED (0 passed)`. The note
part of W2 and W3 was also seen red on the repaired Tcl with `ase::ui::camp_note_refused`
made a no-op (`/home/analog/gbs15/R5/C/mut`): `logs/MUT_note_gui.txt` `RESULT: 2 FAILED (14 passed)`, W2 and W3,
the note's first line being the campaign's own note. What the unrepaired code gave:

- L1, L2, C2: the procs do not exist. C1 (no-window arm): `ase::run` started a run beside
  the points, `ase::netlist` wrote the netlist, and a second campaign ran inside the first
  (its first point `did not start`: the outer campaign was writing that point's results file).
  C3: the nested re-run and the nested campaign ran (five decks of points for one re-run).
- I1: `{shard-0002 8 - shard-0002/bench_ase.raw 1.5} {shard-0003 9 - shard-0003/bench_ase.raw 1.5}`
  after the stop. I2, I3: the same shape.
- E1: the quote four times, no closing line. E2, E3: the quote at every point.
- W1: `{Status: Running} {}` after each press, `ase: the editor is busy; Netlist and Run was
  not started. Press the key again.`, and `{4 1}` decks during the campaign (an ordinary run
  beside the four points). W2: four more points run inside the first campaign. W3: `{Status:
  Running} {}`. W4: the second session's run started (`{3 1}`).

Rows wait by polling with a bound (no fixed wait is a deadline): the presses of the W rows
fire when the form says a point after the first is running; the ordinary run of W3 lasts
until the row has pressed (a file the stand-in waits on, a minute at most).

No row holds only what must not change: each has a part that was red. The parts that hold
the old behaviour inside rows: E3 (a point run again says its line as before), I3 (an old
index file reads as written), C2 (a bench elsewhere is not refused).

## 4. What I ran, with the verdict lines

All through `tests/headless/run_suites.sh` under `nice -n 15 ionice -c 3 env -u DISPLAY
AUDIT_DISPLAY=private`, one suite at a time (`/home/analog/gbs15/R5/C/family.sh`); logs in
`/home/analog/gbs15/R5/C/logs/`.

- `fam_nogui_first.txt` (no-window arm, first family run (two reds, see below)):
  test_ase_campaign_while_running_1939 10; **FAIL** test_startup_quiz `1 FAILED (342 passed)`;
  test_ase_run_campaign_checks_1932 5; **FAIL** test_ase_campaign_relative_include_1929 `1
  FAILED (33 passed)`; test_ase_campaign_1462 177; test_ase_campaign_gui_1464 78;
  test_ase_campaign_tick_needs_axis_1928 3; test_ase_simreg_0931 118;
  test_ase_recreate_own_window_1933 2; test_ase_run_key_1764 4; test_ase_optexport 70;
  test_ase_rundir_1704 40; test_home_isolation 123; test_ase_saved_results_1705 79;
  test_ase_real_sim_1920 89; test_ase_window 72.
- `fam_nogui2.txt` (no-window arm, the two reds again after their rows and texts were brought to
  the ruling): ALL PASS, checks: test_startup_quiz 343; test_ase_campaign_relative_include_1929
  34; test_issue_stamp 102; test_ase_campaign_while_running_1939 10.
- `fam_gui.txt` (display arm, the family): ALL PASS, checks:
  test_ase_campaign_while_running_1939 14; test_ase_run_campaign_checks_1932 25;
  test_ase_campaign_relative_include_1929 38; test_ase_campaign_gui_1464 164;
  test_ase_campaign_1462 177; test_ase_campaign_tick_needs_axis_1928 10;
  test_ase_recreate_own_window_1933 10; test_ase_run_key_1764 18; test_ase_rundir_1704 62;
  test_startup_quiz 428; test_ase_saved_results_1705 92; test_ase_form_buttons_in_view_1925 28;
  test_ase_real_sim_1920 93; test_ase_window 392.
- `fam3_nogui.txt` (no-window arm, suites that scan the bodies of the changed procs or share
  their doors): ALL PASS, checks: test_ase_effective_1442 102; test_ase_meas_1443 117;
  test_ase_predeck_1439 78; test_ase_probe_deck_1724 230; test_ase_variant_1470 80;
  test_ase_core 695; test_walks_leave_window_1916 151; test_ase_netlist_in_block_unsaved_1935
  28; test_netlist_holds_window_1924 17; test_walk_keeps_unsaved_edit_1936 110;
  test_netlist_keeps_selection_1923 146; test_op_save_walk_keeps_mode_1926 48;
  test_op_dump_altshow 71; test_ase_dialogs 38.
- `fam3_gui.txt` (display arm, the same kind): ALL PASS, checks: test_ase_dialogs 408;
  test_ase_optexport 70; test_walks_leave_window_1916 212;
  test_ase_netlist_in_block_unsaved_1935 32; test_netlist_keeps_selection_1923 159;
  test_ase_simreg_0931 118.
- `soak2_gui.txt` (display arm, the new suite again): ALL PASS, checks:
  test_ase_campaign_while_running_1939 15.
- `soak3_gui.txt` (display arm, the new suite a third time): ALL PASS, checks:
  test_ase_campaign_while_running_1939 15.
- `s1366_gui.txt` (display arm on a 1366x768 screen): ALL PASS, checks:
  test_ase_campaign_while_running_1939 15; test_ase_run_campaign_checks_1932 25.
- `last_nogui.txt` (no-window arm, after row C3): ALL PASS, checks:
  test_ase_campaign_while_running_1939 11; test_ase_campaign_relative_include_1929 34;
  test_startup_quiz 343; test_issue_stamp 102; test_home_isolation 123.
- `last_gui.txt` (display arm, after row C3): ALL PASS, checks:
  test_ase_campaign_while_running_1939 15; test_ase_campaign_relative_include_1929 38.
- `fin_gui.txt` (display arm, after the form's note and the move of the quiz question): ALL
  PASS, checks: test_ase_campaign_while_running_1939 15; test_ase_run_campaign_checks_1932 25;
  test_ase_campaign_gui_1464 164; test_ase_campaign_relative_include_1929 38;
  test_ase_campaign_tick_needs_axis_1928 10; test_ase_form_buttons_in_view_1925 28;
  test_ase_run_key_1764 18; test_startup_quiz 428.
- `fin_nogui.txt` (no-window arm, the same state): ALL PASS, checks:
  test_ase_campaign_while_running_1939 11; test_ase_run_campaign_checks_1932 5;
  test_ase_campaign_gui_1464 78; test_startup_quiz 343; test_issue_stamp 102.
- `fin1366_gui.txt` (display arm on 1366x768, the same state): ALL PASS, checks:
  test_ase_campaign_while_running_1939 15.
- `end_gui.txt` (display arm, the final file (row E4)): ALL PASS, checks:
  test_ase_campaign_while_running_1939 16.
- `end_nogui.txt` (no-window arm, the final file): ALL PASS, checks:
  test_ase_campaign_while_running_1939 12.

The two reds of the first family run were made by this change and are cured in it:
`test_startup_quiz` row A9 (my question's explanation and one option were over the text
budget: shortened) and `test_ase_campaign_relative_include_1929` row R10 (it held the line
once per point: brought to the ruling, with G2 of the display arm). No other suite went red
at any time. The number after a suite's name is its count of checks in that run.

`test_ase_ckpt_settle_1776` is not a file of this copy (`FATAL: no such test file`); the
driver corrected that line of the round's rules while I worked, so it is skipped.

The quiz question `campaign-refuses-other-runs` is under the topic **`ASE-L run checks`**
(three questions there with mine), not `ASE-L campaigns`: the driver told me that item F's
question brings that topic to its cap of six in the merged tree. `test_startup_quiz` ran
again after the move (the `fin_` lines above).

## 5. In the user's form

Their start line from the copy's root on a private Xvfb with openbox, a throwaway HOME with
a copy of their settings (`~/.xschem` without `simulations`, `~/.spiceinit`; read, never
written), Tools > `Launch ASE-L`, Session > `Load State` `ngspice_state1`; set by a script: a
run directory in the probe folder, Stop time 20u, a measurement `vbg`; the Campaign form
opened from the menu, a Temperature axis `27 27 27 27` typed in the axis editor, the box
ticked, `Run Campaign` clicked. The simulator is the user's `ngspice` on PATH. Script
`look/u1.tcl`, `look/start.sh`; logs `look/logs/`.

Four drives: `n1920` (1920x1080) and `m1366` (1366x768) on the repaired build, `o1920` on the
unrepaired Tcl, and `n1366`, the first small-screen run, made before the probe raised the
session window (see below). Menu entries were INVOKED, not clicked in a posted menu; the
buttons of the Campaign form and of Campaign Results were clicked (Enter, press, release).
A click on a window's menu bar raises that window; an invoked entry does not, and `Run
Campaign` had raised the design window over the session window (older, the second reader's
finding 4 of the fourth round), so the probe raises the session window before it reads the
line. In `n1366`, without that, the line and the status bar read `covered-by(.drw)`.

On the repaired build, 1920x1080 (`look/logs/n1920.txt`; picture `n1920_refused_crop.png`):

- Run A, a whole campaign: `4 of 4 done — 4 ran, 0 failed`, `Status: Ready`.
- Run B (Seed 500), with one point done:
  - `Netlist and Run`: `Status: Error`, the line `ase: a campaign of this session is running,
    so Netlist and Run starts nothing now: wait for it to end, or press Stop in Simulation >
    Campaign…, then press Netlist and Run again`; the line in view (`ok`), two text lines, 993
    pixels asked in a window of 1047; the session window `1047x546+871+474` as before the
    press, lower edge 1075 of 1080; the status bar in view.
  - `Run`, Netlist > `Recreate`, Tools > `Netlist and Run (ASE-L)` of the schematic window, a
    script's `ase::ui::camp_run`: each its sentence, `Status: Error`. `Run Campaign` greyed,
    `Stop` live.
  - The bench's netlist file had the same time and size after the presses; no results file
    of an ordinary run in the run directory. The campaign: `4 of 4 done — 4 ran, 0 failed`,
    `Status: Ready`, no line.
- Run C: refused press, `Stop` clicked: `stopped after 1 of 4 — every completed point is
  kept`, `Status: Ready`. The index file on disk: `shard-0001 27 0
  shard-0001/tb_bandgap_ase.raw 9.87360e-01 // shard-0002 27 - - - // shard-0003 27 - - - //
  shard-0004 27 - - -`, while the folders of points 3 and 4 still hold a results file and a
  measurement file of run B. Campaign Results shows the same rows under `The run written
  2026-12-07 00:00:04: 1 of 4 points ran, 0 failed.`; its Export file has the same four rows.
  `Re-run Point` on point 4: its row becomes `shard-0004 27 0 shard-0004/tb_bandgap_ase.raw
  9.87318e-01`, in the window and in the file; points 2 and 3 stay `- - -`.
- The other way round: `Netlist and Run`, then `Run Campaign` clicked in the form (its button
  is live then): `Status: Error`, `ase: a simulation is already running for
  tb_bandgap_ase.raw, so the campaign starts nothing now: wait for it to end, or stop it
  (Simulation > Stop), then press Run Campaign again`, two text lines, in view with the
  session window raised. The run ended: `Status: Ready`, no line.
  With the Campaign form in front, as a click on it leaves it (`look/u2.tcl`): after
  `Netlist and Run` the windows stood, back to front, `.ciw .libmgr .ase4 .x1 .ase4.camp .
  .ase4.logwin`: the session window behind the Waveforms window, the design window and the
  log window. `look/logs/f1920.txt` (before the form's note existed): the line over the
  session window's status bar read `covered-by(.x1.drw)`, its status bar
  `covered-by(.ase4.logwin.t)`, the form's own progress line `not running`. The sentence
  was in a window the user did not see, so a refused `Run Campaign` now also puts it in
  the form's note (`ase::ui::camp_note_refused`). With that (`f1366.txt`, `g1920.txt`,
  `g1366.txt`): the Command window comes forward
  with the sentence as its last lines, in red (before the change it came forward too, with
  issue 1389's note); the form's note has the sentence as its first line and the form grew
  from `943x644` to `943x704`. On 1920x1080 (lower edge 724 of 1080) the sentence in the
  note stands above the Command window, which covers the rest of the note and the form's
  `Run Campaign` and `Stop` (picture `look/logs/g1920_screen.png`). On 1366x768 the form
  moved from `+421+59` to `+421+39`, lower edge 763 of 768, its buttons in view; there the
  Command window covers the top of the note, the sentence included
  (`look/logs/f1366_screen.png`). The session window's line is behind other windows on
  both. So the place where the sentence is in view on both screens is the Command window;
  the form's note shows it where that window does not cover it.
  Tools > `Export for Optimizer…` invoked while a campaign of two points ran: `Status:
  Error`, `ase: a campaign of this session is running, so no netlist can be written now:
  wait for it to end, or press Stop in Simulation > Campaign…, then ask for the netlist
  again`, no directory chooser; the campaign ended `2 of 2 done — 2 ran, 0 failed`.
- Run E, every point failing (an Includes row naming a file of the run directory that
  includes a file that is not there): `4 of 4 done — 0 ran, 4 failed`, `Status: Error`; the
  Command window: the quote once, four finish lines, then `ase: 4 of the campaign's 4 points
  failed with the same first error line (shard-0001 to shard-0004): Error: Could not find
  include file missing_inner_1939.cir -- a file named by a relative path is looked for in
  <run directory>: put it there, or write its full path`. Index: four rows `27 1 - -`.
- No background error in any drive (`BGERROR` count 0).

1366x768 (`look/logs/m1366.txt`): the same sentences; the line in view (`ok`), two
text lines, the session window `1047x546+317+0`, lower edge 601 of 768, the status bar in
view. Here the refused press and the `Stop` fell while the second point's simulator ran (in
`n1920` between two points): `stopped after 2 of 4 — every completed point is kept`,
`Status: Error` (the stopped point has exit code 1, as before the change), index
`shard-0001 27 0 shard-0001/tb_bandgap_ase.raw 9.87360e-01 // shard-0002 27 1 - - //
shard-0003 27 - - - // shard-0004 27 - - -`; `Netlist and Run` pressed after the stop:
`Status: Ready`. Campaign Results, Export, `Re-run Point` on point 4 and run E as on the
large screen.

On the unrepaired Tcl (`look/logs/o1920.txt`), the same steps: `Netlist and Run` during run B
left `Status: Running` with no line and ran (`ASE: 468 device OP save card(s) prepared …`, a
`tb_bandgap_ase.raw` in the run directory when the campaign ended); `Recreate` wrote the
netlist (`ase: netlist written: …`, the file's time moved); after the stop the index read
`shard-0003 27 - shard-0003/tb_bandgap_ase.raw 9.52782e-01 // shard-0004 27 -
shard-0004/tb_bandgap_ase.raw 9.87318e-01`; `Run Campaign` during an ordinary run left
`Status: Running` and no line; run E said the quote four times and no closing line.

## 6. The cures the sentences name, followed

Each in the user's form (`look/logs/n1920.txt` and `m1366.txt`):

- "wait for it to end … then press Netlist and Run again": after the campaign ended,
  Simulation > `Netlist and Run`: `Status: Ready`, a `tb_bandgap_ase.raw` in the run directory,
  `ase: simulation finished (exit 0), log: …`.
- "… then ask for the netlist again": Netlist > `Recreate` after the campaign ended:
  `Status: Ready`, `ase: netlist written: …/tb_bandgap.spice` (both screens).
- "… then press Run again": `Run` after the campaign ended: `Status: Ready`, `ase:
  simulation finished (exit 0), log: …` (both screens).
- "or press Stop in Simulation > Campaign…, then press Netlist and Run again": `Stop` clicked
  in the form after the refused press: `stopped after 1 of 4 — every completed point is
  kept`, `Status: Ready`, the line gone; `Netlist and Run` then ran (`Status: Ready`, exit 0).
- The other way round, "wait for it to end … then press Run Campaign again": the ordinary
  run ended (`Status: Ready`, no line), `Run Campaign` clicked: the campaign ran (run E).
- NOT followed by hand: "stop it (Simulation > Stop)" of the other way round (issue 1389's
  cure, unchanged), and "press Stop in that session's Simulation > Campaign…" from a second
  session (row W4 reads the sentence; the Stop itself is the same button as above).

## 7. The neighbouring states tried

- A second session of the same bench (another state, the same run directory), its window
  open: row W4. Refused in its own window; the first session's window untouched; the line
  taken down when the campaign ends.
- A bench with another run directory: row C2, by the proc only (`ase::campaign_busy` answers
  nothing for `run`, the sentence for `campaign`). NOT driven in a window (section 10, 3).
- A campaign a script started, no form: row C1.
- One point being run again (`Re-run Point`): row C3 by a script; in the user's form the
  re-run of point 4 ended before anything was pressed.
- The Campaign form closed during the run and opened again: row W2.
- The Campaign Results window open during the run: row R10 of
  `test_ase_run_campaign_checks_1932` still passes (the scripted `Re-run Point` gets the
  same sentence).
- An ordinary run under way: row W3 and the drive.
- Pressed between two points (inside the form's own repaint) and while a point's simulator
  runs: the drive did the first, rows W1, W2 and W4 the second.
- An index file written before the change: row I3.
- 1366x768: the drive and the suite (`AUDIT_SCREEN=1366x768x24`).
- NOT tried: the user standing inside a block when the run key is pressed during a
  campaign; the session window closed while the campaign runs; a campaign whose simulator
  hangs until the point's timeout; Windows.
- The sheet: nothing of the change netlists, saves or walks; a refused entry returns before
  the design window is reached (`ase::ui::route_design` is not called), so no window is
  raised, no autosave file is written and there is no undo step. Not measured separately.

## 8. What changed that nobody asked for (measured against the code before)

Each is also in the issue file's Open list where it is a decision.

1. Simulation > Netlist > `Recreate` and Tools > `Export for Optimizer…` are refused while a
   campaign of the bench runs (they netlisted under it before). Both driven in the user's
   form; Export is refused before its directory chooser opens (`look/logs/f1920.txt`).
2. Tools > `Netlist and Run (ASE-L)` during a campaign says the campaign's sentence in the
   session window; it said `the editor is busy … Press the key again.` in the Command
   window. (The first cut of this receipt said "the run key": the KEY itself is skipped by
   the editor while a point is waited for and says nothing, before and after; see "Second
   pass", M1.)
3. `Re-run Point` called during a campaign now also turns the status to Error and shows the
   line (it echoed only); the sentence is unchanged.
4. `Run Campaign` and `Re-run Point` pressed during an ordinary run: `Status: Error` and the
   line over a run that is alive, and the sentence is an error line in the Command window
   (it was a note). `Netlist and Run` and `Run` pressed twice are as before.
5. The index file at the start of a campaign and until each point ends says `- - -` for the
   points not reached (it carried the earlier run's files and values).
6. `Re-run Point` after a change of the axes or the measurements (the header no longer
   matches, so no exit code is carried over): the other points' rows are `- - -` in the file
   (they were `-` with their folder's file and values).
7. A session of the same bench with another state is refused too.
8. After a refused press the status reads Error until the campaign ends, then the
   campaign's own verdict; another session's window goes back to the resting `Ready`
   (not to the colour of its last run).
9. A script that called `ase::run` or `ase::netlist` under a campaign gets an error now.
10. A refused `Run Campaign` adds its sentence as the first line of the Campaign form's
    note, so the form grows by the lines the sentence takes (measured on 1366x768: from
    `943x644` to `943x704`, the buttons in view) until the form is next brought up to date.
11. Tools > `Netlist and Run (ASE-L)` refused during a campaign brings the Command window
    forward, as the key does when a run is in flight.

## 9. Decisions that are the user's

The eight of the issue file's Open list: `Status: Error` over a live campaign (the card's
words; the other way: the line alone); who is refused (chosen: same session, same run
directory, and any second campaign; the other way: everything everywhere); Recreate and
Export for Optimizer refused too; the other way round turns the status to Error over a live
run; the reason said at the first point AND counted at the end (the other way: one line at
the end only); the words; a point whose run did not start; a refused `Run Campaign` also
said in the form's note, which makes the form taller (the other ways: the session window
alone, or the button greyed while a run is under way).

## 10. New defects and siblings, not cured

1. (CURED in the second pass.) **A point whose run did not start shows the earlier run's values beside exit `-1`**, in
   the index file and in the Campaign Results window. Probe
   `/home/analog/gbs15/R5/C/p_notstart.tcl` (a raise out of `ase::run_deck` for the second
   point, as a refused pre-flight makes, over an earlier run): `logs/p_notstart.txt`,
   `{shard-0002 8 -1 shard-0002/bench_ase.raw 1.5}` between two rows of the new run (`2.5`).
   Older; `ase::campaign_step` records `-1` and `ase::run_deck` raises before it deletes the
   point's files. Not cured: the ruling names the exit code `-`, and turning "did not start"
   into "did not run" changes what the form counts as failed.
2. (CURED in the second pass; the driver says the proc is not item F's.) **The Campaign form opened again during a run** (`ase::ui::campaign_dialog`,
   not touched in the first pass) sets `running`, `stop` and `at` to 0: the form reads `not running`
   with `Run Campaign` live and `Stop` greyed while the campaign runs on, and the stop that
   closing the form had asked for is taken back. The press is refused now (row W2); the
   form's state is not repaired. To see it: start a campaign of slowed points, close the
   form, open Simulation > `Campaign…` again.
3. **`ase::campaign_wait` and `ase::wait` raise and lower the editor's busy count on
   whichever window is current at that moment** (`xschem set semaphore`). Read, not
   measured: a run of another bench started meanwhile switches the current window, so the
   count would be lowered on the other window and left raised on the campaign's. This is
   why "a bench elsewhere" is on the Open list and not simply allowed.
4. The first try of the 1920x1080 drive was started twice by my own mistake (a chain
   restarted while its first step was already running); I stopped both by pid and ran it
   again at the end. Nothing of the tree was written by either.

## 11. What is left

Nothing of the three parts. For the driver: the join with item F in `src/ase_window.tcl`
(one line in `ase::ui::optexport`; F's work in `ase::ui::campaign_dialog` could also cure
sibling 2); the second reader; the full regression.

## Files (`git status --short`)

     M src/ase.tcl
     M src/ase_window.tcl
     M src/startup_quiz_bank.tcl
     M tests/headless/test_ase_campaign_relative_include_1929.tcl
     M tests/run_regression.tcl
    ?? doc/claude/issues/1939-while-a-campaign-runs-the-other-run-entries-are-refused-its-index-says-dash-and-a-shared-reason-is-said-once.md
    ?? doc/claude/left_1915_batch/receipts/R5-C-fix.md
    ?? tests/headless/test_ase_campaign_while_running_1939.tcl

(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy when I started; not mine.)
The unrepaired Tcl stands as a share directory in `/home/analog/gbs15/R5/C/before/`.

## Second pass (7 December 2026, 00:38 to 00:59 MST)

On the second reader's report `/home/analog/gbs15/driver/verify5_C.md` (no HIGH, three MEDIUM,
six LOW), in the same copy, nothing committed. Logs of this pass:
`/home/analog/gbs15/R5/C/logs2/`; the first pass's Tcl stands as a share directory in
`/home/analog/gbs15/R5/C/pass1/`.

### Seen first, on the code as it stood (the reader's probes, run on my copy into my folder)

`logs2/seen_p7_run_key_gui.txt` (M1): the key through `xschem callback` and through `event
generate`, busy count 1: `said {}`, `Status: Running`; Tools > `Netlist and Run (ASE-L)`: the
sentence. `seen_p3_form_reopened_gui.txt` (M2): `opened again: prog {not running} RunCampaign
normal Stop disabled | running=0 stop=0 at=0`; after Stop and the form opened again `stop=0`
and `4 of 4 done — 3 ran, 1 failed`. `seen_p6_note_rows_gui.txt` (M3, point b): `T1 the run
has ended: note1={a simulation is already running for bench_ase.raw…`; `T2 index on disk: …
{shard-0002 8 -1 shard-0002/bench_ase.raw 1.5} …`. Also `seen_p2_reasons_gui.txt` (L1, L5),
`seen_p5_close_ways_gui.txt`, `seen_p10_lift_unmapped_gui.txt` (L6).

### M1, the run key: NOT repaired, and why (the stop the driver allowed)

- Cause, by the code: the chord is installed with `set_input_binding_idle` in
  `src/callback.c` (issue 1764's comment: "IDLE-ONLY, as `toolbar.netlist` is: the command
  netlists, and a netlist started from inside another callback that is still running is not
  one"), and the key dispatch skips an idle-only chord while the editor is busy
  (`key_chord_is_idle_only`, `xctx->semaphore >= 2` inside the key's own callback). A point
  is waited for with the busy count raised (`ase::campaign_wait`), so the key never reaches
  `ase::ui::run_for_current`. It is not the focus and not a missing binding: the same key
  with nothing under way runs the bench (the reader's control line; my drive, state F).
- Measured again in the user's form (`look/logs/s1920.txt`, `s1366.txt`, state F): `the key
  on .drw (busy count 1): said {} ; status='Status: Running'`; the Tools entry at the same
  moment says the sentence; the campaign ends `4 of 4 done — 4 ran, 0 failed` (the key is not
  kept to fire later). Row W1 now generates the key on the schematic window, prints what it
  said and holds that nothing else was handed to the simulator, then or at the end.
- The editor does not drop every key while busy; it drops this one on purpose. To make it
  speak, the mark has to go (one row of the table in `src/callback.c`, the same row of the
  shipped `src/keybindings.csv`, a build). The key would then also speak in every other
  busy moment (`ase: the editor is busy; Netlist and Run was not started. Press the key
  again.`), and a user whose own saved key file carries the mark keeps the silence. That is
  a change of what a key does while the editor is busy, so I stopped: issue file, Open 9.
- Papers corrected: the issue file and sections 8.2 and 8.11 above said the run key says
  the sentence; it is the Tools entry.

### What changed in this pass

Procs CHANGED: `ase::campaign_step`, `ase::campaign_index_row`, `ase::campaign_run_points`,
`ase::campaign_run`, `ase::campaign_rerun`, `ase::campaign_live_begin`,
`ase::campaign_busy_refusal`, `ase::campaign_reason_seen`, `ase::campaign_reason_lines`;
`ase::ui::campaign_dialog`, `ase::ui::camp_stop`, `ase::ui::camp_note_refused`,
`ase::ui::camp_busy_lift`, `ase::ui::run_finished`.
Procs NEW: `ase::campaign_step_started`, `ase::campaign_index_unstarted`,
`ase::campaign_rows_started`; `ase::ui::camp_form_running`, `ase::ui::lbl_camp_stop_asked`,
`ase::ui::camp_progress_now`, `ase::ui::camp_note_lift`.
Not touched: item F's `ase::ui::campres_rerun`, `ase::ui::campaign_results`,
`ase::ui::session_changed`, `ase::ui::optexport` (my first-pass lines in the first and the
last stand as they were), and item N's `ase::run_deck`. `ase::ui::run_finished` gets one
line at its end; `ase::ui::campaign_dialog` a condition around its three resets and one
line after `ase::ui::camp_sync`.

- **M2, the form** (`ase::ui::campaign_dialog`, `ase::ui::camp_form_running`,
  `ase::ui::camp_progress_now`, `ase::ui::camp_stop`). Opened or picked again while a
  campaign the form started runs, the form keeps `running`, `stop` and `at`: it shows
  `point 2 of 4 — running   (temp=27)`, `Run Campaign` greyed, `Stop` live, and `…   stop
  asked` once Stop or Cancel asked for one. "Runs" is the form's flag AND core's entry
  (`ase::campaign_blocking`), so a flag left standing cannot grey the form for good.
- **Stop is named only where it can be pressed** (`ase::campaign_live_begin`,
  `ase::campaign_busy_refusal`): the entry carries `form` (the session was named by the
  caller, which only `ase::ui::camp_run` does). A campaign a script started says `wait for
  it to end, then press … again`. Rows C1, C2 and L2 hold the new words.
- **M3, the note** (`ase::ui::camp_note_refused`, `ase::ui::camp_note_lift`,
  `ase::ui::run_finished`, `ase::ui::camp_busy_lift`): the sentence put into a form's note
  is remembered; when a run ends, and when a campaign or a point run again ends, a form
  whose first note line is still that sentence, and whose reason no longer stands, gets its
  own note back (`ase::ui::camp_note`). The form returns to its size (user's form:
  `943x684` with the sentence, `943x624` after the run's end).
- **Point b, a point whose run did not start** (`ase::campaign_step`,
  `ase::campaign_index_row`, `ase::campaign_run_points`, `ase::campaign_rerun`,
  `ase::campaign_index_unstarted`): the step says `started 0`; the row keeps exit `-1` and
  reads nothing from the folder: `shard-0002 8 -1 - -` in the file, the window and Export.
  `Re-run Point` on another point carries the row over as not started (told by `-1` with
  no results file in the index it reads); on that point it fills the row. An older file
  with `-1` beside a file and a value reads as written.
- **L1** (`ase::campaign_reason_seen`, `ase::campaign_reason_lines`): the closing line quotes
  the line with `<the point's folder>` where the points' lines differ.
- **L5** (`ase::campaign_reason_lines`, `ase::campaign_rows_started`, `ase::campaign_run`):
  `ase: 2 of the 2 points that ran failed with the same first error line (shard-0001 to
  shard-0002); 2 of the campaign's 4 points did not run: …`. A point that did not start is
  not one that ran.
- **L6** (`ase::ui::camp_busy_lift`): the lift compares the label's own text, mapped or not.
- **L3**: rows R10 and G2 of `test_ase_campaign_relative_include_1929` hold each finish line
  with its words again (`ase: simulation finished (exit 1), log: <log>`).
- **L4**: row W2 is rewritten as a hand drives it (menu entries invoked, buttons clicked, no
  state forced), and row W5 is new (Cancel, then the form opened again).
- **L2, papers**: the issue file's Limits and Open list are rewritten for the last state
  (the not-started point is cured, not a limit; receipt 8.6 and 8.8 are Open 10 and 11).
- Quiz: the proof of `campaign-refuses-other-runs` follows the two lines it quotes
  (`set ran [expr {$exitcode ne {} && $started}]`, the entry's `form 1`); the question's
  text is unchanged.

### Rows of this pass, and how each was seen red

The suite has 13 rows on the no-window arm and 18 on the display arm. New: I4 (point b), W5
(Cancel and the form opened again). Changed: L2, C1, C2 (Stop named only where it can be
pressed), E2 (L1), E3 (L5), W2 (M2, L4), W3 (M3: the note read after the run's end with
nothing pressed), W4 (L6: the second session's window minimized when the campaign ends;
`wm state` read `iconic`), W1 (the key itself, printed). Seen red on the first pass's code
(`XSCHEM_SHAREDIR=/home/analog/gbs15/R5/C/pass1`, the same suite file):
`logs2/PASS1_gui.txt` `RESULT: 10 FAILED (8 passed)`: L2, C1, C2, I4, E2, E3, W2, W5, W3, W4;
`logs2/PASS1_nogui.txt` `RESULT: 6 FAILED (7 passed)`: L2, C1, C2, I4, E2, E3. W1 passes on
both: its new part is printed, not held (M1).

### The cure followed in each state, in the user's form

`look/u3.tcl`, their start line, 1920x1080 (`look/logs/s1920.txt`) and 1366x768
(`s1366.txt`); a campaign of four points (Temperature `27 27 27 27`), pressed with one point
done; menu entries invoked, buttons clicked.

- **A, the form open.** `Netlist and Run`: `Status: Error`, `… wait for it to end, or press
  Stop in Simulation > Campaign…, then press Netlist and Run again`. Stop clicked in the open
  form: `point 2 of 4 — running   (temp=27)   stop asked`, `Run Campaign` greyed. The
  campaign: `stopped after 2 of 4 — every completed point is kept`; index `shard-0001 27 0
  shard-0001/tb_bandgap_ase.raw 9.60200e-01 // shard-0002 27 1 - - // shard-0003 27 - - - //
  shard-0004 27 - - -`. `Netlist and Run` pressed next: `Status: Ready`, exit 0.
- **B, the form closed** (its window destroyed, as the close button does; the campaign runs
  on). `Netlist and Run`: refused, the same cure. Simulation > `Campaign…` picked: `point 2
  of 4 — running   (temp=27)`, `Run Campaign` disabled, `Stop` normal, both in view
  (1366x768: the form `943x624+0+0`, lower edge 624 of 768). Stop clicked: `stop asked`;
  `stopped after 2 of 4`; `Netlist and Run` next: `Status: Ready`.
- **C, the form picked again while open.** The same form state; a click on the greyed `Run
  Campaign`: nothing said, `Status: Running`; `Run`: refused with its sentence; Stop
  clicked: `stop asked`; `stopped after 2 of 4`; `Netlist and Run` next runs.
- **D, after Stop, before the stopped point is done with.** `Netlist and Run`: refused with
  the same sentence; the form picked again: `…   stop asked`, the stop flag still 1, `Stop`
  live; Stop clicked again: nothing breaks; `stopped after 2 of 4`; `Netlist and Run` next
  runs.
- **E, Cancel, then the form opened again.** Cancel: the form goes; picked again: `point 2
  of 4 — running   (temp=27)   stop asked`, `Run Campaign` disabled, `Stop` normal. The
  campaign stops after the point under way with its points good (`stopped after 2 of 4`,
  `Status: Ready`, rows 3 and 4 `- - -` on 1920x1080; on 1366x768 the Cancel fell between
  two points: `stopped after 1 of 4`).
- **F, the run key.** 1920x1080, busy count 1 (a point waited for): `said {}`, `Status:
  Running`. 1366x768, the press fell between two points (busy count 0): the key arrived and
  said the `Netlist and Run` sentence, `Status: Error`. Tools > `Netlist and Run (ASE-L)`:
  the sentence on both. The campaign: `4 of 4 done — 4 ran, 0 failed`.
- **G, the other way round and the note.** `Run Campaign` clicked during an ordinary run:
  the form's first note line is the sentence, the form `943x684`; the run ended and nothing
  was pressed: the note is the campaign's own again, the form `943x624`, `Status: Ready`.
- In states A and C the probe had raised the session window to invoke its menu, so the
  form read `covered-by(.ase4…)` at that moment; the clicks were generated on the form's
  buttons. The stopped point of A to D has exit code 1 and the campaign ends `Status:
  Error` (as before the change: Stop ends the simulator of the point under way). No
  background error in either drive.

### What I ran after the last edit

All through `tests/headless/run_suites.sh` under `nice -n 15 ionice -c 3 env -u DISPLAY
AUDIT_DISPLAY=private`, one suite at a time, started after the last edit of code or of a
suite (00:47; the papers were edited later). The number after a suite's name is its count
of checks.

- `p2fam_nogui.txt` (no-window arm, after the last edit): ALL PASS, checks:
  test_ase_campaign_while_running_1939 13; test_ase_campaign_relative_include_1929 34;
  test_ase_run_campaign_checks_1932 5; test_ase_campaign_1462 177; test_ase_campaign_gui_1464
  78; test_ase_campaign_tick_needs_axis_1928 3; test_ase_recreate_own_window_1933 2;
  test_ase_form_buttons_in_view_1925 0; test_ase_core 695; test_startup_quiz 343;
  test_issue_stamp 102; test_ase_saved_results_1705 79; test_ase_run_key_1764 4;
  test_ase_simreg_0931 118; test_ase_real_sim_1920 89; test_home_isolation 123; test_ase_window
  72.
- `p2fam_gui.txt` (display arm, after the last edit): ALL PASS, checks:
  test_ase_campaign_while_running_1939 18; test_ase_campaign_relative_include_1929 38;
  test_ase_run_campaign_checks_1932 25; test_ase_campaign_1462 177; test_ase_campaign_gui_1464
  164; test_ase_campaign_tick_needs_axis_1928 10; test_ase_recreate_own_window_1933 10;
  test_ase_form_buttons_in_view_1925 28; test_ase_core 695; test_startup_quiz 428;
  test_issue_stamp 102; test_ase_saved_results_1705 92; test_ase_run_key_1764 18;
  test_ase_simreg_0931 118; test_ase_real_sim_1920 93; test_home_isolation 123; test_ase_window
  392.
- `p2fam1366_gui.txt` (display arm on a 1366x768 screen): ALL PASS, checks:
  test_ase_campaign_while_running_1939 18.

The second reader's probes once more, on the repaired code (`logs2/after_*.txt`):
`p3` S1 `opened again: prog {point 2 of 4 — running   (rload=2)} RunCampaign disabled Stop
normal`, Stop clicked, `stopped after 2 of 4`; S2 the stop stays (`stop asked`, `stop=1`
after the form is opened again); `p5` A (Cancel, opened again) `stop asked`, stopped after
2; `p6` T1 `the run has ended: note1={campaign: 2 points over 1 axis (rload), one simulator
process per point}`; T2 `{shard-0002 8 -1 - -}` in the file and in Campaign Results; `p10`
`window 2 brought back: status {Status: Ready} line {}`; `p7` the key as before (M1).
`tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`. The copy of the user's settings
made for the drives is removed.

### Decisions that are the user's, new in this pass

Open 8 to 13 of the issue file: the words of the closing line and that a script's campaign
names no Stop; the run key (M1); `Re-run Point` after the axes or the measurements changed;
another session's window going back to the resting `Ready`; the close button of the form
against Cancel; and the older Tcl error when the session window is closed during a
campaign (not repaired). Not on the list because it is built as the driver asked: the
not-started point reads `-1 - -`.

### What changed that nobody asked for, in this pass

1. The progress line of the form says `stop asked` after Stop or Cancel (new words).
2. A refusal met under a campaign that a script started no longer names Stop.
3. A campaign stopped by Stop or Cancel words its closing line differently (L5).
4. A not-started point's row loses the earlier run's file and value (asked for), and so
   does that row when another point is run again.

### Left

M1 (the user's, Open 9). The rest of the report is repaired or on the Open list.

## Third pass (7 December 2026, 01:17 to 01:39 MST)

On the second reader's "Second look" (`/home/analog/gbs15/driver/verify5_C.md`): one HIGH
(my Open 2, measured in the user's form), M4, L7, L8, L10. The second pass's Tcl stands as
a share directory in `/home/analog/gbs15/R5/C/pass2/`; logs in `logs2/` and `look/logs/`.

### Seen first, on the code as it stood (the red, kept)

- H1 in the user's form, 1920x1080 (`look/logs/h1920old.txt`, my probe `look/u4.tcl` on the
  second pass's Tcl): a second session window of `tb_bandgap` opened on the state view (run
  directory the default), a campaign in the first; with one point done and the busy count
  at 1, its `Netlist and Run`: `Status: Running`, in flight, and the Command window `ASE op
  cards: the netlist expands x1 into block "bandgap" but the walk could not descend into it
  (busy); no cards emitted below it | … This is a DEFECT, not a normality: those devices
  have no save cards and will render blank.` Its `Recreate` said the same lines.
- M4 in the user's form (the same log): Cancel, the session window closed, then `BGERROR:
  can't read "dlg(sky130_tests_ase/tb_bandgap/(unsaved),camp,bad)"` at the campaign's end,
  and all four points ran. Stand-in (`logs2/seen3_q2_stop_roads_gui.txt`, E): `its form: prog
  {not running} RunCampaign disabled Stop disabled`.
- L7 (`seen3_q2…`, D): `Delete key on the axis table: axes 1 -> 0`. L8
  (`seen3_q3_dash_row_gui.txt`): `4 of 4 points ran, 1 failed`. The key and the menu in
  another session on the stand-in (`seen3_q5…`, `seen3_q5b…`): `decks 4 1`.

### The rule as it now stands

While a campaign, or a point being run again, is under way in this xschem, every entry of
every session window is refused, whatever its bench or its run directory (Netlist and Run
by menu, button or key, Run, Recreate, Export for Optimizer, Run Campaign, Re-run Point,
and `ase::netlist`, `ase::run`, `ase::run_existing`, `ase::run_deck` for a script); only a
point's own run is let through. The sentence names the session whose campaign it is:
`ase: a campaign of another session (sky130_tests_ase/tb_bandgap/(unsaved)) is running in
<run directory>, so Netlist and Run starts nothing now: wait for it to end, or press Stop
in that session's Simulation > Campaign…, then press Netlist and Run again`.

### What I found for `Run` of the existing netlist in another session

- Measured, on the second pass's Tcl (`look/logs/h1920old.txt`): `Run` pressed in the second
  session window during a point (busy count 1) started, ended `Status: Ready` with exit
  code 0; the campaign's four points had the values of a campaign with nothing beside it
  (`9.60200e-01 9.23341e-01 9.84638e-01 9.62849e-01`). Its results file was smaller than
  the reference run's (6660319 against 6692293 bytes), because the netlist it ran was the
  one the `Netlist and Run` and the `Recreate` of H1 had just made without device cards:
  so not a clean comparison of `Run` alone.
- Not measured: `Run` alone with a good netlist, and what reaches the sheet. In my first
  drive on the repaired code the direct run door (`ase::run_deck`) refused it, so there is
  no clean number.
- Read in the code: when a run ends, its numbers are put on the sheet and into the plot
  through a switch of the editor's window (`ase::ui::annot_refresh_after_run` returns
  without annotating when the switch is not made), and the second reader measured that a
  switch is not made while a point is waited for (`p9_two_windows.tcl`). For a bench in
  another window the sheet would keep the earlier run's numbers, with nothing said.
- So `Run` is refused with the rest, and it is on the Open list (Open 2) as the user's
  decision, with the other way (let it through in a session with another run directory).

### What changed in this pass

Procs CHANGED: `ase::campaign_blocking` (the rule: every entry, every session),
`ase::campaign_busy_refusal` (the session named), `ase::campaign_live_begin` (the entry
remembers that a form started it), `ase::run_deck` (one word: the direct door's sentence is
Run's; item N changed another line of it); `ase::ui::close` (keeps the running campaign's
own entries), `ase::ui::camp_run` (drops them at its end when the window is gone),
`ase::ui::camp_busy`, `ase::ui::camp_form_running` (both ask `ase::ui::camp_form_sync`
first), `ase::ui::camp_axis_delete`, `ase::ui::camp_axis_edit_selected` (L7),
`ase::ui::campres_run_line` (L8).
Procs NEW: `ase::campaign_live_form`, `ase::campaign_live_sessions`;
`ase::ui::camp_form_sync`.

- **Stop is named only while it can be pressed** (`ase::ui::camp_form_sync`,
  `ase::campaign_live_form`): met while I drove M4 in the user's form. With the campaign's
  session window closed, another session's refusal named `Stop in that session's
  Simulation > Campaign…`, a form that no longer exists. Now the window side tells core,
  before every refusal, whether the campaign's session has a window: without one the cure
  is `wait for it to end, then press … again`; the session opened again, Stop is named
  again and is live in its form (row W8 holds both).

- **M4** (`ase::ui::close`, `ase::ui::camp_run`): the form's flags of a running campaign
  (`running`, `stop`, `at`, `state`, `ok`, `bad`) survive the closing of the session window,
  so the session opened again has the campaign in its form and a stop asked for holds. The
  older Tcl error at the campaign's end is gone with it (it read a count that the closing
  had removed).
- **L7**: the Delete key and the double click return at once while the campaign runs.
- **L8**: a point with `-1` and no results file is counted as failed and not as ran.
- **L10**: measured on the code before the change and on the repaired code, stand-in,
  display arm (`/home/analog/gbs15/R5/C/p_l10.tcl`; `logs2/before_p_l10_gui.txt`,
  `now_p_l10_gui.txt`): Session > `Load State` from the menu while the second point runs,
  the dialog up, the state picked, `OK`: on both `dialog still up=0`, `run directory after:
  grun` (as before the press), `says {Status: Running} {}`, `said {}`, the campaign `done
  4`. Before is the same, so nothing is changed: issue file, Open 13.

### Rows of this pass, and how each was seen red

The suite has 13 rows on the no-window arm and 21 on the display arm. New: W6 (second
session of the same bench, another run directory), W7 (a session of another bench with a
block: `bench2` and its `blk` are new in the fixture), W8 (M4). Changed: L2 (the session
named), C1 (the direct run door's words), C2 (every entry elsewhere), I4 (L8), W2 (L7), W4
(the session named). Seen red on the second pass's code
(`XSCHEM_SHAREDIR=/home/analog/gbs15/R5/C/pass2`): `logs2/PASS2_gui.txt` `RESULT: 9 FAILED (12 passed)`: L2, C1, C2, I4, W2, W4, W6, W7, W8;
`logs2/PASS2_nogui.txt` `RESULT: 4 FAILED (9 passed)`: L2, C1, C2, I4.
In W6 the run key is generated on the schematic window with the second session the one
used last: it starts nothing (held by the count of decks); what it says is printed
(`said {}` during a point). The key in the window of the OTHER bench (W7) is not driven.

### In the user's form, both screens

`look/u4.tcl`, their start line, a second session window of `tb_bandgap` opened on the state
view (run directory the default), a campaign of four points in the first session (a typed
run directory); 1920x1080 (`look/logs/t1920.txt`, `v1920.txt`) and 1366x768 (`t1366.txt`,
`v1366.txt`; the `v` drives are after the last edit). Menu entries invoked, buttons clicked,
the key generated on the schematic window. No background error in any of the four.

- **H1.** Session 2's `Netlist and Run` with one point done: `Status: Error`, in its own
  window `ase: a campaign of another session (sky130_tests_ase/tb_bandgap/(unsaved)) is
  running in <run directory>, so Netlist and Run starts nothing now: wait for it to end, or
  press Stop in that session's Simulation > Campaign…, then press Netlist and Run again`;
  the line in view, three text lines, the window `1047x546` as before the press (1366x768:
  `+317+162`, lower edge 763 of 768); nothing in flight. `Recreate` and `Run`: refused with
  their sentences. The run key with session 2 the one used last (the state in which the
  key started a run before this pass): on the repaired code it fell between two points on
  both screens and was refused with the sentence (`ase: 2 ASE-L sessions are open on
  sky130_tests_ase/tb_bandgap; Netlist and Run goes to the one used last, … | ase: a
  campaign of another session …`); in the first drive on the repaired code
  (`h1920.txt`) it fell during a point (busy count 1): said nothing, nothing in flight.
  The campaign: `4 of 4 done — 4 ran, 0 failed`, its four values those of a campaign with
  nothing beside it.
- **M4, a stop asked and the window closed** (`t1920.txt`, `t1366.txt`): Cancel (`stop
  asked=1`), the session window closed: the campaign stops after the point under way (index
  rows 3 and 4 `- -`), no error at its end (on the second pass's Tcl: all four points ran
  and `can't read "dlg(…,camp,bad)"`).
- **M4, the window closed and the session opened again** (`v1920.txt`, `v1366.txt`): the
  campaign's session window closed during a point; session 2's `Netlist and Run` then says
  `… wait for it to end, then press Netlist and Run again` (no Stop named: there is none to
  press). Session 2 closed too, Tools > `Launch ASE-L`: the session is back under its name;
  its `Netlist and Run`: `ase: a campaign of this session is running, … or press Stop in
  Simulation > Campaign…, then press Netlist and Run again`; its Simulation > `Campaign…`:
  `point 2 of 4 — running   (temp=27)`, `Run Campaign` disabled, `Stop` normal and in view
  (1366x768: the form `943x424+421+319`, lower edge 763 of 768); Stop clicked: `stop asked`;
  the campaign: `stopped after 2 of 4 — every completed point is kept` (1366x768: after 1
  of 4), `Status: Ready`, the rows after it `- -`.
- Not driven: the second session opened from the Library Manager by hand (`ase::open_state`
  stands in); a session of ANOTHER bench in the user's form (rows W7 on the stand-in).

### What I ran after the last edit

The 17 suites (`test_ase_run_key_1764` and `test_startup_quiz` among them) through
`tests/headless/run_suites.sh` under `nice -n 15 ionice -c 3 env -u DISPLAY
AUDIT_DISPLAY=private`, one at a time, started after the last edit of code or of a suite
(01:30). The number after a suite's name is its count of checks.

- `p3fam_nogui.txt` (no-window arm, after the last edit): ALL PASS, checks:
  test_ase_campaign_while_running_1939 13; test_ase_campaign_relative_include_1929 34;
  test_ase_run_campaign_checks_1932 5; test_ase_campaign_1462 177; test_ase_campaign_gui_1464
  78; test_ase_campaign_tick_needs_axis_1928 3; test_ase_recreate_own_window_1933 2;
  test_ase_form_buttons_in_view_1925 0; test_ase_core 695; test_startup_quiz 343;
  test_issue_stamp 102; test_ase_saved_results_1705 79; test_ase_run_key_1764 4;
  test_ase_simreg_0931 118; test_ase_real_sim_1920 89; test_home_isolation 123; test_ase_window
  72.
- `p3fam_gui.txt` (display arm, after the last edit): ALL PASS, checks:
  test_ase_campaign_while_running_1939 21; test_ase_campaign_relative_include_1929 38;
  test_ase_run_campaign_checks_1932 25; test_ase_campaign_1462 177; test_ase_campaign_gui_1464
  164; test_ase_campaign_tick_needs_axis_1928 10; test_ase_recreate_own_window_1933 10;
  test_ase_form_buttons_in_view_1925 28; test_ase_core 695; test_startup_quiz 428;
  test_issue_stamp 102; test_ase_saved_results_1705 92; test_ase_run_key_1764 18;
  test_ase_simreg_0931 118; test_ase_real_sim_1920 93; test_home_isolation 123; test_ase_window
  392.
- `p3fam1366_gui.txt` (display arm on a 1366x768 screen): ALL PASS, checks:
  test_ase_campaign_while_running_1939 21.

The item's suite after the last edit, run directly: `logs2/p3_gui_c.txt` `RESULT: ALL PASS
(21 checks)`; on the second pass's Tcl `logs2/PASS2_gui_c.txt` `RESULT: 9 FAILED (12
passed)`. `tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`. The copy of the user's
settings made for the drives is removed.

### Open, after this pass

Thirteen entries in the issue file (stamp `open=13`). Changed in this pass: Open 2 is now
"every entry of every session is refused", with what was found for `Run` and the other
way; Open 9 (the run key) says what the silence costs and that nothing starts in any
session now; the old Open 13 (the Tcl error when the session window is closed during a
campaign) is gone, cured by M4; the new Open 13 is `Load State` through its dialog during
a campaign (L10). L9 and L11 stay in the Limits as they were. Not covered and said in the
Limits: the schematic window's own Netlist and Simulate buttons and the OP Analyzer during
a campaign; the run key in the window of another bench.
