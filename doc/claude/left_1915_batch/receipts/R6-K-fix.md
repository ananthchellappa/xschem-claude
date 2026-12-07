# R6-K: issue 1946, a campaign's own run (sixth round, item K)

Builder K of the sixth round, alone, in `/home/analog/g6k` (clone at `0104ce013`), 7 December
2026, 09:01 to 09:47 MST. Nothing committed. Probes, logs and the unrepaired Tcl:
`/home/analog/gbs15/R6/K/`. Issue file:
`doc/claude/issues/1946-a-campaigns-own-run-the-form-stays-in-front-a-stopped-point-is-not-a-failed-one-and-closing-the-main-window-asks.md`.

## Procs changed or added (full names; the driver joins)

(The first cut's list. The repair pass changed some of these again and added three: its own
list is in the section "Repair pass" at the end.)

`src/ase.tcl`, changed:
- `ase::campaign_index_text` (a fourth, optional argument `stopped`; the comment line)
- `ase::campaign_index_write` (the same optional argument, handed on)
- `ase::campaign_live_begin` (four more keys in the entry: `stop`, `at`, `id`, `killed`)
- `ase::campaign_step` (tells the entry which simulator is the point's; answers `stopped 1`)
- `ase::campaign_run_points` (a stopped point's row; a stop asked of core ends the loop;
  the answer has a key `stopped`, also on `status done`)
- `ase::campaign_run` (one closing line for a campaign stopped over a running point)
- `ase::campaign_rerun` (keeps the names of the stopped points)

`src/ase.tcl`, added: `ase::campaign_index_stopped_mark`, `ase::campaign_index_stopped_of`,
`ase::campaign_index_stopped`, `ase::campaign_live_point`, `ase::campaign_stop`,
`ase::campaign_under_way`, `ase::campaign_stop_asked`, `ase::campaign_point_stopped`,
`ase::campaign_stopped_line`.

`src/ase_window.tcl`, changed:
- `ase::ui::lbl_camp_stopped` (a third, optional argument), `ase::ui::lbl_campres_of` (a
  fifth, optional argument)
- `ase::ui::camp_step` (a stopped point is neither ok nor bad)
- `ase::ui::camp_stop` (its own lookup and kill replaced by `ase::campaign_stop $key`)
- `ase::ui::camp_run` (the counter `dlg(<key>,camp,stopped)`; `ase::ui::camp_front`; the
  box dropped at the end; the stopped count in the form's line)
- `ase::ui::campres_run_line` (the stopped count)
- `ase::ui::door_refused` (ONE line added at its end: `catch {ase::ui::camp_front_later $key}`)

`src/ase_window.tcl`, added: `ase::ui::camp_front`, `ase::ui::camp_front_boxes`,
`ase::ui::camp_front_later`, `ase::ui::camp_front_all`, `ase::ui::camp_front_covers`,
`ase::ui::campquit_win`, `ase::ui::lbl_campquit_title`, `ase::ui::lbl_campquit_finish`,
`ase::ui::lbl_campquit_close`, `ase::ui::lbl_campquit_text`, `ase::ui::campquit_ask`,
`ase::ui::campquit_drop`, `ase::ui::campquit_answer`, and the array `ase::ui::campquit`.

`src/xschem.tcl`: added `campaign_close_ask`; changed `main_window_close` (first line),
`quit_xschem` (one line after the busy-window check), and the two scripts of the main
window's close request with the tabbed interface off (in `setup_tabbed_interface` and in
`build_widgets`: the body wrapped in `if {[campaign_close_ask …]} { … }`). No C.

## Verdict

**Done**, the three cards, after a repair pass on the second reader's findings (the last
section, "Repair pass", which is the last word where it differs from the sections before
it: the form's line, the box's words, the stopped point's log and Command window line, a
point run again that is stopped, the close that waits). Thirteen Open entries in the issue
file. What a reader should look at first: section 5 (what changed that nobody asked
for), section 6 (the join with items R and M) and the repair pass.

## 1. What the user saw and why

Seen again here on the unrepaired Tcl (`/home/analog/gbs15/R6/K/src0`, the three files of
`HEAD` beside links to the rest of `src/`, run with `XSCHEM_SHAREDIR`):

- Card `stop-during-a-point-counts-as-failed`: `Stop` during the second of four points gave
  `stopped after 2 of 4 — every completed point is kept`, `Status: Error`, `The run written
  …: 2 of 4 points ran, 1 failed.`, the row `shard-0002 2 1 - -`, and after `Re-run Point` of
  the first row still `Status: Error` (rows W1, W1b of the new suite, red). Cause:
  `ase::ui::camp_stop` ended the simulator itself; `ase::campaign_run_points` wrote the exit
  code and counted the point; `ase::ui::camp_step` counted it as bad; `ase::ui::camp_run`
  sets `fail` when one point is bad.
- Card `campaign-form-covered-when-a-run-starts`: with another window current when `Run
  Campaign` is pressed, `ase::ui::route_design` brings the design's window forward
  (`ase::ui::design_window … ifhidden` -> `ase::ui::raise_window_entry`: a raise and the
  keyboard). Row F1 on the unrepaired Tcl: the form was above the schematic window before
  the press and below it while the second point ran.
- Card `main-window-close-during-campaign`: the script of the main window's close request
  is `xschem exit closewindow`, which ends the process when no other schematic window can
  be moved in. On the unrepaired Tcl the suite's process ended at row B1 with exit code 0
  and no banner (`s_disp_RED.out`: `NORESULT … exit 0 — binary never reported`).

## 2. What changed

See the issue file, Parts 1 to 3 ("What it does now"). In one paragraph each:

**Stopped.** Core is asked to stop (`ase::campaign_stop`), ends the simulator the running
point was handed by `ase::run_deck` and notes the point. `ase::campaign_step` answers
`stopped 1` for a point whose simulator a stop ended and that did not end well;
`ase::campaign_run_points` writes that point's row as a point that did not run, names it in
a `#` line of the index, does not count it among the points that ran, and ends the
campaign. The form, Campaign Results and the Command window count it as stopped; the
status after the campaign is `Error` only when a point failed.

**In front.** `ase::ui::camp_front` raises the form (a plain raise, no keyboard) once the
campaign is under way, after the raise `ase::ui::route_design` made. After a refusal
(`ase::ui::door_refused`) the forms whose campaign runs are raised again when the door has
returned, unless the form would then lie over the sentence line of the session window
that spoke (`ase::ui::camp_front_covers`).

**The box.** `campaign_close_ask` at the main window's close button (both interface modes)
and in `quit_xschem` when it is not forced: `ase::ui::campquit_ask` puts up a window that
is not modal, with `Let it finish` and `Stop it and close`.

## 3. Rows, and how each was seen red

`tests/headless/test_ase_campaign_stop_and_front_1946.tcl`: 11 checks on the `--nogui` arm
(one `skip:` line for the window rows), 23 on the display arm. Red on the unrepaired Tcl:

- `--nogui` (`s_nogui_RED_raw.out`): all 11 red (`RESULT: 11 FAILED (0 passed)`): S1, S1b,
  S1c, S1d, S3, S4, S5 (`ase::campaign_stop` does not exist; the campaign ran its four
  points), S2 and I1, I2 (`ase::campaign_index_stopped` does not exist), Q1.
- display (`s_disp_RED_raw3.out`, the suite as handed back; `s_disp_RED_raw2.out` an earlier
  cut of it):
  W1, W1b, W2 red with the card's own words; F1 red (`{1 1} {0 …}`: above before the press,
  below while the second point ran); F3 red (`{0 1 0}`); B1 red (`{0}`: no box; with the
  second window of row F1 open the unrepaired close moved that window's sheet in and did
  not end the process). I ended that run by pid at row B2, where the unrepaired `Quit`
  waited in its own flow. The first red run, with one window (`s_disp_RED.out`), ended the
  process at B1: the card's finding.
- **Not seen red:** F4 and B1b (they say the campaign ran to its end; guards), and inside
  rows F1 and F3 the halves F2 and F6 ("the form is NOT raised": guards against my own
  change; on the unrepaired Tcl nothing raises the form at all). Row W1c is red on the
  unrepaired Tcl only because the label proc has no third argument there; what it guards
  (the form keeps its width) I saw broken by my own first cut, in the user's form, not by
  the unrepaired code. Rows B2, B3 and B4 were not reached on the unrepaired Tcl: its
  `Quit` at B2 waits in its own flow, and the run was ended by its timeout (rc 124).
- Row W2 of `test_ase_campaign_while_running_1939.tcl` went red on my change (it read the
  form's old line after a `Stop` during a point) and now reads `stopped after N of 4 — 1
  stopped, not failed`.

## 4. In the user's form

Their start line, a copy of their settings, Tools > `Launch ASE-L`, `Load State`,
`ngspice_state1`, a run directory in my folder, Simulation > `Campaign…`, Temperature `27 27
27 27`; `uf.sh`, `uf.tcl`, `uf2.tcl`, logs in `/home/analog/gbs15/R6/K/logs/`.

- **1920x1080, their window positions** (`uf1920_partA.txt`, with the first cut's longer
  line): before the press the form above the schematic window; while the second point ran,
  windows lowest first `.ciw .libmgr .x1 .ase4 . .ase4.camp`, no button of the form
  covered, keyboard on `.` (the design window: `ase::ui::route_design`'s, as before). `Stop`
  twice: `Status: Ready` on green, no line; index `# stopped while it ran (shown as not
  run): shard-0002` and `shard-0002 27 - -`; Results `…: 1 of 4 points ran, 0 failed, 1
  stopped while it ran (shown as -).`; after `Re-run Point` of the last row `Status: Ready`
  and `2 of 4 points ran, 0 failed, 1 stopped while it ran (shown as -).`
  **Found there:** the first cut's form line (`… — 1 stopped while it ran (not failed), every
  completed point is kept`) widened the form from 943 to 1126 pixels. Shortened to `1
  stopped, not failed`; row W1c; at 1366x768 and 1920x1080 the form then stays `943x664`.
- **1366x768** (`uf1366.txt`): form `943x664+421+0` during and after, no button covered;
  Results `667x690+0+0` with its two buttons in view (the line above the table takes two
  text lines); Ctrl-q in the schematic window during a point: no box, the campaign runs on
  (the key is dropped while the editor is busy, as before); the close button's script: box
  `465x234+323+209`, both buttons and the text in view, above the form and the schematic
  window, keyboard on `Let it finish`; `Let it finish`: box gone, campaign running.
  File > `Quit Xschem`: the box; `Stop it and close`: the session's own `Save State?`
  question came (answered `No`), xschem ended with exit code 0, no simulator of the run
  was left (`ps`), and the index reads `-` for all four rows with no stopped line (the
  process ended before the runner wrote it).
- **1920x1080, box parts** (`uf1920b.txt`): the same; box at `465x234+1266+501`.
- **The close button end to end** (`uf1920d.txt`; the user's profile has the tabbed
  interface on, the close request's script is `main_window_close`): box up, `Stop it and
  close` pressed, xschem ended with exit code 0, no simulator left, index `-` in all four
  rows. On this road no `Save State?` question came for the unsaved session (older: the
  close button never asked it; File > `Quit Xschem` does). Not measured with the tabbed
  interface off in the user's form; rows B1 and B3 run whichever script the suite's
  session has.
- **Found there, both sizes:** the first cut raised the form after every refusal, and with
  the session window brought forward by the click on its menu the form then lay over the
  sentence line (`line over the bar: covered-by(.ase4.camp.note)`). Repaired
  (`ase::ui::camp_front_covers`); re-checked at both sizes (`uf1366c.txt`, `uf1920c.txt`):
  `line over the bar: ok, 2 text lines`, windows lowest first `.ciw .libmgr .x1 .
  .ase4.camp .ase4` (the session window stays where the click on its menu put it), and the
  form's `Stop` in view beside it (`Stop ok`).
- **The cure the sentences name, followed by hand in that form:** `press Stop in Simulation
  > Campaign…` (`uf1366c.txt`, B6): `Stop` pressed, `stopped after 0 of 4 — 1 stopped, not
  failed`, `Status: Ready`. The box's `Close again when it has ended`: not followed to the
  end in the user's form (the campaign was stopped to spare the machine); row B3 follows
  it on the stand-in (the close after the campaign is not held).

## 5. What changed that nobody asked for

- The form's line after a stop over a running point no longer ends `every completed point
  is kept` (Open 3 of the issue file).
- `ase::campaign_run`'s answer has one more key, `stopped`, on `status stopped` and `status
  done`.
- A campaign started by a script can now be stopped (`ase::campaign_stop`); before, only
  its own callback could end it.
- The box also comes up at the main window's close when another schematic window is open
  (Open 2).
- `ase::ui::camp_stop` no longer looks the simulator up through the run lock: it ends the
  one the campaign's step was handed. A `Stop` pressed in the instant between two points
  (no simulator known yet) asks for the stop and lets the next point be the last, as a
  stop between two points always did.
- The Command window gets one more line at the end of a campaign stopped over a running
  point.
- Campaign Results' line above the table is longer when a point was stopped and takes two
  text lines at the window's first width (Results `667x748` against `667x728` in the
  rehearsal at 1920x1080; its buttons stay in view at both sizes).

## 6. The join (items R and M)

- **R** (the session window comes forward when it says a refusal): my one line in
  `ase::ui::door_refused` runs when the door has returned (an idle callback) and raises the
  form of a running campaign only where the form does not lie over that session window's
  sentence line. With the user's positions at both screen sizes it does lie over it, so
  there my change raises nothing after a refusal and R's raise stands: the sentence is in
  view and names `Simulation > Campaign…`, which brings the form forward. If R raises from
  an idle callback too, the order of the two is the driver's to fix (mine must come last).
  The driver decides whether `Stop` or the sentence wins where they overlap (Open 4).
- **M** (sentences for Load State and Tools, a line in the form's note): not built. M's
  refusals reach `ase::ui::door_refused` like every other and get the same treatment.
- The six procs of issue 1940 are used as they are; no new way to put a sentence up. The
  box of Part 3 is a window of its own, not a sentence in the session window.

## 7. Neighbouring states tried

- A second `Stop` (rows S1, W1), `Stop` between two points (S2), at the last point (S4), a
  point that failed before (S3, W2), a stop that lets the point end (S5), a script's
  campaign with no form (rows S), `Re-run Point` of the stopped point and of another (I1),
  an index file written before (I2: reads as written, no stopped point).
- Two schematic windows (rows F, B): the box asks; `Stop it and close` with a stand-in
  close (B2).
- The form put behind by hand (F2), a refusal with the form clear of the session window
  (F3) and over its sentence line (F6), a box above the form (B1).
- **Not tried:** closing a SECOND schematic window while a campaign runs in the first (its
  close button is `xschem new_schematic destroy`, untouched here; not measured before or
  after); a campaign under way in a second session window while the first is closed; the
  tabbed interface OFF in the user's form (corrected in the repair pass: their form has it
  ON, and that is what every run there measured; the second reader found it cannot be
  switched off there); the box when the main window is minimized. The second reader
  measured a hard kill (index whole) and File > `Close schematic` on the bench (closes
  with no question, the campaign runs on): see the repair pass below.

## 8. What ran (verdict lines)

See the last section, "Last runs": every registered `test_ase_campaign*` suite,
`test_ase_run_campaign_checks_1932`, `test_ase_window`, `test_ase_core`,
`test_ase_run_key_1764`, `test_ase_recreate_own_window_1933`,
`test_close_other_window_1720`, and the fences of COMMON.md point 15. All green on both
arms after the last change to `src/`.

## 9. Decisions that are the user's

The seven Open entries of the issue file. The two a designer meets first: `Let it finish`
does not close afterwards (Open 1), and the form's shorter line (Open 3).

## 10. New defects beside the item (not cured)

- **Simulation > `Stop` during a campaign** says `ase: no simulation running for this
  session` in the Command window and stops nothing (`ase::ui::do_stop` asks for the
  session's own run; the points are not that). The refusals name `Stop` in Simulation >
  `Campaign…`, so a hand finds the right one, but the menu's own `Stop` reads as if nothing
  ran. See it: start a campaign from the form, pick Simulation > `Stop`.
- **Ctrl-q during a campaign is dropped without a word** (the editor is busy). Measured in
  the user's form at 1366x768 (`uf1366.txt`, B0).
- **The main window's close button does not ask about an unsaved ASE-L session** (File >
  `Quit Xschem` does, `ase::ui::prompt_all_on_quit`): seen in `uf1920d.txt`. Older.
- **`Run Campaign` gives the keyboard to the schematic window** (`ase::ui::raise_window_entry`
  ends with `focus`), so a key typed next goes to the editor, not to the form. Older; the
  form is now in front but does not hold the keyboard (by the card's own word).

## 11. What is left

- A look on the user's Windows X server: whether a plain raise of the form is honoured
  there (issue 0054 records a server where it is not).
- Closing a second window during a campaign: not measured.
- `git status --short` is at the end of "Last runs".

## Last runs

Every line through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private
tests/headless/run_suites.sh [--nogui] <suite>`, one at a time, after the last change to
`src/` (`/home/analog/gbs15/R6/K/final_nogui.txt`, `final_disp.txt`).

`--nogui` arm:

- `test_ase_campaign_stop_and_front_1946 run 1/1 RESULT: ALL PASS (11 checks)`
- `test_ase_campaign_while_running_1939 run 1/1 RESULT: ALL PASS (13 checks)`
- `test_ase_run_campaign_checks_1932 run 1/1 RESULT: ALL PASS (5 checks)`
- `test_ase_campaign_1462 run 1/1 RESULT: ALL PASS (177 checks)`
- `test_ase_campaign_relative_include_1929 run 1/1 RESULT: ALL PASS (34 checks)`
- `test_ase_campaign_tick_needs_axis_1928 run 1/1 RESULT: ALL PASS (3 checks)`
- `test_issue_stamp run 1/1 RESULT: ALL PASS (102 checks)`
- `test_home_isolation run 1/1 RESULT: ALL PASS (123 checks)`
- `test_startup_quiz run 1/1 RESULT: ALL PASS (354 checks)`
- `test_ase_saved_results_1705 run 1/1 RESULT: ALL PASS (79 checks)`
- `test_registered_banner_1626 run 1/1 RESULT: ALL PASS (10 checks)`
- `test_ase_core run 1/1 RESULT: ALL PASS (696 checks)`
- `test_ase_run_key_1764 run 1/1 RESULT: ALL PASS (4 checks)`

Display arm:

- `test_ase_campaign_stop_and_front_1946 run 1/1 RESULT: ALL PASS (23 checks)`
- `test_ase_campaign_while_running_1939 run 1/1 RESULT: ALL PASS (22 checks)`
- `test_ase_campaign_form_follows_1940 run 1/1 RESULT: ALL PASS (44 checks)`
- `test_ase_run_campaign_checks_1932 run 1/1 RESULT: ALL PASS (25 checks)`
- `test_ase_campaign_gui_1464 run 1/1 RESULT: ALL PASS (164 checks)`
- `test_ase_run_key_1764 run 1/1 RESULT: ALL PASS (18 checks)`
- `test_ase_window run 1/1 RESULT: ALL PASS (392 checks)`
- `test_ase_core run 1/1 RESULT: ALL PASS (696 checks)`
- `test_ase_recreate_own_window_1933 run 1/1 RESULT: ALL PASS (10 checks)`
- `test_close_other_window_1720 run 1/1 RESULT: ALL PASS (137 checks)`

After the last change to the suite (the stacking is polled with a bound, see below), the
suite again, four times on the display arm (`last_disp2.out`: `RESULT: 4/4 runs passed`,
23 checks each), the fences on the `--nogui` arm (`last_fences.txt`, the last six lines
below), and, after one more line of the suite changed (row W1c asks the label through a
catch, so the suite goes on over the unrepaired Tcl), the suite once more on each arm with
the three fences that read test files and the issue file (`last2_disp.txt`,
`last2_nogui.txt`, the first five lines below). `src/` did not change after `final_*`:

- `test_ase_campaign_stop_and_front_1946 run 1/1 RESULT: ALL PASS (23 checks)`
- `test_ase_campaign_stop_and_front_1946 run 1/1 RESULT: ALL PASS (11 checks)`
- `test_registered_banner_1626 run 1/1 RESULT: ALL PASS (10 checks)`
- `test_home_isolation run 1/1 RESULT: ALL PASS (123 checks)`
- `test_issue_stamp run 1/1 RESULT: ALL PASS (102 checks)`
- `test_ase_campaign_stop_and_front_1946 run 1/1 RESULT: ALL PASS (11 checks)`
- `test_registered_banner_1626 run 1/1 RESULT: ALL PASS (10 checks)`
- `test_issue_stamp run 1/1 RESULT: ALL PASS (102 checks)`
- `test_startup_quiz run 1/1 RESULT: ALL PASS (354 checks)`
- `test_ase_saved_results_1705 run 1/1 RESULT: ALL PASS (79 checks)`
- `test_home_isolation run 1/1 RESULT: ALL PASS (123 checks)`

**A flake of my own suite, found and cured before hand-back.** One run in two on the
display arm read row F2 wrong (`{1 {1 1} 1}`, the form still above the schematic window
right after the row's own `raise`): the stacking is the window manager's to change, in its
own time, and the row read it at once. The rows now poll with a bound (`t_above`), and for
"nothing was raised" let half a second of events pass first (`t_above_still`). The machine
was loaded while these ran (load average above 30).

`git status --short`:

```
 M src/ase.tcl
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M src/xschem.tcl
 M tests/headless/test_ase_campaign_while_running_1939.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1946-a-campaigns-own-run-the-form-stays-in-front-a-stopped-point-is-not-a-failed-one-and-closing-the-main-window-asks.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md   (was there before I started; not mine)
?? doc/claude/left_1915_batch/receipts/R6-K-fix.md
?? tests/headless/test_ase_campaign_stop_and_front_1946.tcl
```

The full regression was not run (the driver's). No sheet of the tree was saved; no autosave
file was left beside a sheet after any run in the user's form (`logs/*.done`).


## Repair pass (7 December 2026, 10:36 to 10:58 MST), after the second reader

The reader's report: `/home/analog/gbs15/driver/verify6_K.md` (no HIGH; M1 to M3, L1 to L4).
Where this section and the ones above differ, this one is the last word. The Tcl as it
stood before the pass is kept in `/home/analog/gbs15/R6/K/src1` (for the red runs).

### Procs changed or added in this pass

`src/ase.tcl`, changed: `ase::run_log_footer` (a third, optional argument `stopped`),
`ase::run_log_write` (a fifth, optional argument, handed on), `ase::run_done` (the stopped
flag before the log is written; no first error line and the word `stopped` in the line
that names the log, for a stopped point), `ase::campaign_live_begin` (key `stopkill`),
`ase::campaign_live_point` (a stop asked while the point was being started ends it when
its simulator is known), `ase::campaign_stop` (no longer passes over an entry whose `what`
is `point`), `ase::campaign_point_stopped` (any entry), `ase::campaign_rerun` (the stopped
row, its note, the answer `status stopped`). Added: `ase::campaign_state_stopped`.

`src/ase_window.tcl`, changed: `ase::ui::lbl_camp_stopped` (a fourth, optional argument
`bad`; the line), `ase::ui::camp_run` (hands the failed count on), `ase::ui::camp_stop` (a
point of the session that is being run again), `ase::ui::lbl_campquit_text` (no point
number; the campaign or the point), `ase::ui::campquit_answer` (the close is deferred).
Added: `ase::ui::campquit_close_wait_ms`, `ase::ui::campquit_close_when_ended`.

`src/startup_quiz_bank.tcl`: one proof string (the form's line).
`tests/headless/test_ase_campaign_while_running_1939.tcl`: row W2's expected line again.
`src/xschem.tcl`: not touched in this pass.

### M1. The box does what it says, also during `Re-run Point`

`ase::campaign_stop` stops whatever holds the stack, a point being run again included, and
`ase::campaign_rerun` writes that point as every stopped point: row `-`, named in the
index's comment line, answer `status stopped`. `Stop it and close` no longer runs the close
from inside its own handler: it stops, and `ase::ui::campquit_close_when_ended` runs the
close when nothing is under way any more (the index is written by then), or after eight
seconds. So the index names the stopped point after `Stop it and close` in a campaign too
(the first cut left the row `-` with no name).

**The form's `Stop` during `Re-run Point`, measured:** the button is greyed (row W3 reads
its state; the same in the user's form, `logs/rs1920.txt` F2), so a hand cannot press it.
Its command now stops such a point (a script's road); making the button live there is not
built (Open 8 of the issue file).

### M2. The words of a stopped point, in each place

- index: row `-`, and `# stopped while it ran (shown as not run): shard-0002`
- the point's log: `=== stopped after 2.66 s ===` (was `=== exit 1 after … s ===`)
- Command window: `ase: simulation stopped, log: …/shard-0002/tb_bandgap_ase.log` (was
  `ase: simulation finished (exit 1), log: …`), then `ase: the campaign was stopped: 1 of
  its 4 points ran, and shard-0002 was stopped while it ran: that point is shown as not
  run (-), not as failed`; for a point run again `ase: shard-0001 was stopped while it ran
  again: that point is shown as not run (-), not as failed`
- Campaign form: `stopped after 1 of 4 — 0 failed, 1 stopped`
- Campaign Results: `…: 1 of 4 points ran, 0 failed, 1 stopped while it ran (shown as -).`
- session window: `Status: Ready` (or `Error` when a point failed)

**Who reads the footer `=== exit N after T s ===`** (all in `src/ase.tcl`; none in
`src/ase_window.tcl`, whose log window colours nothing by it):
- `ase::run_failed` (the session's own log): no match for the new footer, answers {} ("no
  evidence the run failed"). A campaign's point is not the session's own run.
- `ase::saved_log_exit`, called by `ase::saved_save_body` (the log of a result being
  saved): {} for the new footer. Row S6 reads both forms through it.
- The failed-run line of issue 1929 (`ase::run_first_error`, `ase::lbl_run_first_error`)
  reads the simulator's output, not the footer; it is not said for a stopped point now.
- The index's checks (`ase::campaign_index_row`, `ase::campaign_rows_started`,
  `ase::ui::campres_run_line`) read the exit code the runner hands over, not the log.
- Suites that read the footer (`test_ase_core`, `test_ase_window`,
  `test_ase_saved_results_1705`, `test_ase_meas_in_measures_1768`, `test_sim_run_profile`,
  `test_wave_overlay_latest_1780`): none stops a campaign's point; the first three ran
  green in the last step.
- **Sibling not cured:** a single run stopped with Simulation > `Stop` still closes `===
  exit 1 …` and says `simulation finished (exit 1)` (its stop is known to the session
  only: `ase::ui::do_stop`). Not this card; Open 6.

### M3, L1

The form's line: `stopped after <ran> of <n> — <failed> failed, <stopped> stopped`, 42
characters against the 52 of the line it replaces; the form stays `943x664` in the user's
form (`logs/rs1920.txt` E4) and row W1c holds its width. The box names no point number.

### Rows of this pass, and how each was red

Red on the Tcl before the pass (`p2_RED_disp.out`, the suite as handed back, display arm:
`RESULT: 14 FAILED (20 passed)`):
- S1d (the Command window line), S6 and S3b (the log's footer), S7 and S7b (a point run
  again, stopped by a script: it ran to its end, `status done`, row `0`), S8 (the form's
  line), Q2 (the box's words), W1 and W2 (the form's line; W2 is the reader's M3), W3 (the
  form's Stop command during `Re-run Point`: nothing stopped), B1 (the box's first line),
  B2, B5 (`Stop it and close` with an unsaved edit: the editor's question came before the
  index named the stopped point), B6 (`Stop it and close` during `Re-run Point`: nothing
  stopped, row `0`).
- **Not red (guards, or new coverage of what already held):** W1d (Scatter and Histogram
  with a stopped point: one dot, `n = 1 of 4`; they were right before), B7 (`Let it
  finish`, then the close again after the end: no box, the editor's question), and the
  rows of the first cut that this pass did not touch.
- Rows B5, B6 and B7 press the main window's own close script (no stand-in for the close);
  the editor's question box alone is a stand-in that answers `Cancel` and notes what the
  index said when it came. The bench is made editable and gets a wire in memory; nothing
  is saved.

**The registered rows use the suite's stand-in simulator** (a suite may not need a
simulator on PATH). The REAL simulator, held to two threads by the throwaway HOME's
`.spiceinit` (`ps`: `nlwp` 2), was used in the user's form (`uf3.sh`, `uf3.tcl`,
`logs/rs1920.txt`, `logs/rs1920.after`, 1920x1080, their window positions):
- the first point ran to its end (8.34 s): no window came over the form (the Waveform
  Viewer `.x1` stayed below; windows lowest first `.ciw .libmgr .x1 .ase4 . .ase4.camp`),
  no button of the form covered. No plot came up at a point's end.
- `Stop` 2.5 s into the second point: `stopped after 1 of 4 — 0 failed, 1 stopped`,
  `Status: Ready`, no simulator left, the log `=== stopped after 2.66 s ===`, the Command
  window's two lines as quoted above, Results `1 of 4 points ran, 0 failed, 1 stopped while
  it ran (shown as -).`
- `Re-run Point` of the first row, the main window's close button 2 s in: the box `A point
  of a campaign is being run again.` (`449x234+1274+501`, both buttons in view); `Stop it
  and close`: xschem ended (exit code 0), no simulator naming the run directory was left,
  the index reads `shard-0001 27 - -` with `# stopped while it ran (shown as not run):
  shard-0001 shard-0002`, and that point's log closes `=== stopped after 2.96 s ===`.
  (The probe held the stack for six seconds after the press, so the close came when the
  probe let go: inside the eight-second bound.)
- **Not driven with the real simulator:** M3's case (a point that fails needs a bench that
  fails), the 1366x768 screen in this pass, `Stop it and close` with an unsaved edit (the
  reader drove it; rows B5 and B6 hold it on the stand-in).

### What the reader did not drive (item 6)

- Scatter and Histogram with a stopped point: row W1d (one dot for the one point that ran;
  the Histogram's figures read `n = 1 of 4`, mean of that one value). A stopped point is
  the row of a point not run and is no value. Not looked at as a picture.
- A plot or the Waveform Viewer at a point's end: none came up in the user's form with the
  real simulator (above); the open Waveform Viewer stayed below the form.

### Last runs of the repair pass

After the last change to `src/` and to the suite, one at a time, `nice -n 15 ionice -c 3 env
-u DISPLAY AUDIT_DISPLAY=private` (`final2.sh`; `f2_suite5_1920.out`, `f2_suite5_1366.out`,
`f2_nogui.txt`, `f2_disp.txt`):

- the suite five times on the display arm at 1920x1080: `RESULT: 5/5 runs passed`, 34 checks each
- the suite five times on the display arm at `AUDIT_SCREEN=1366x768x24`: `RESULT: 5/5 runs passed`, 34 checks each

`--nogui` arm (the suite, the family, the five fences):

- `test_ase_campaign_stop_and_front_1946 run 1/1 RESULT: ALL PASS (17 checks)`
- `test_ase_campaign_while_running_1939 run 1/1 RESULT: ALL PASS (13 checks)`
- `test_ase_run_campaign_checks_1932 run 1/1 RESULT: ALL PASS (5 checks)`
- `test_ase_campaign_1462 run 1/1 RESULT: ALL PASS (177 checks)`
- `test_ase_campaign_relative_include_1929 run 1/1 RESULT: ALL PASS (34 checks)`
- `test_ase_campaign_tick_needs_axis_1928 run 1/1 RESULT: ALL PASS (3 checks)`
- `test_ase_core run 1/1 RESULT: ALL PASS (696 checks)`
- `test_ase_run_key_1764 run 1/1 RESULT: ALL PASS (4 checks)`
- `test_issue_stamp run 1/1 RESULT: ALL PASS (102 checks)`
- `test_home_isolation run 1/1 RESULT: ALL PASS (123 checks)`
- `test_startup_quiz run 1/1 RESULT: ALL PASS (354 checks)`
- `test_ase_saved_results_1705 run 1/1 RESULT: ALL PASS (79 checks)`
- `test_registered_banner_1626 run 1/1 RESULT: ALL PASS (10 checks)`

Display arm (the family):

- `test_ase_campaign_while_running_1939 run 1/1 RESULT: ALL PASS (22 checks)`
- `test_ase_campaign_form_follows_1940 run 1/1 RESULT: ALL PASS (44 checks)`
- `test_ase_run_campaign_checks_1932 run 1/1 RESULT: ALL PASS (25 checks)`
- `test_ase_campaign_gui_1464 run 1/1 RESULT: ALL PASS (164 checks)`
- `test_ase_run_key_1764 run 1/1 RESULT: ALL PASS (18 checks)`
- `test_ase_window run 1/1 RESULT: ALL PASS (392 checks)`
- `test_ase_core run 1/1 RESULT: ALL PASS (696 checks)`

The full regression was not run (the driver's). `git status --short` is as in "Last runs"
above (the same ten lines). No sheet of the tree was saved and no autosave file was left
beside one (`logs/rs1920.done`).

## Closing pass (7 December 2026, 11:17 to 11:39 MST), after the reader's second look

The second look (appended to `/home/analog/gbs15/driver/verify6_K.md`) was clean on M1, M2,
M3 and L1 with the real simulator, and left L5 and L6. This section is the last word where
it differs from the ones above. The Tcl before this pass: `/home/analog/gbs15/R6/K/src2`.

### Procs changed or added in this pass

- added `ase::campaign_stop_note` (`src/ase.tcl`)
- changed `ase::ui::campquit_close_when_ended` (one line: the note at the bound)
- changed `ase::ui::campres_rerun` (the status word after a point run again was stopped)

Nothing else in `src/`. The suite got rows S9, B6b, B6c and B8; the issue file four more Open
entries (14 to 17) and a rewritten entry 8; its stamp says `open=17`.

### L5: built

At the eight-second bound of `Stop it and close` the close runs with the stack still held.
`ase::campaign_stop_note` writes the index file at once, as text (no state is at hand and
no directory may be made): for every point whose simulator a stop ended, the row `-` from
the exit code on and its name in the `# stopped` line. A runner that comes back later (the
editor's question answered `Cancel`) writes the same lines again. Rows: S9 (both arms: a
campaign's point, and a point run again that held a result, read from disk while the
stopped runner still holds the stack) and B8 (display: the box with no wait at all; the
editor's question comes with the campaign still under way and the index already names the
point).

### L6: built

`ase::ui::campres_rerun`: when the point run again was stopped, the session window reads
what it reads after the form's own `Stop` of a campaign (`ase::ui::camp_run`): `Status:
Ready` on green, or `Status: Error` when a row of the campaign failed, and no line. Written
with `ase::ui::set_status`, the run's own status writer, as there; no sentence is put up,
so none of issue 1940's entries is needed beyond the `ase::ui::door_done` the entry already
makes. Row B6b: the window reads `Status: Error` with a sentence (`Re-run Point` with no
row picked), the row is picked and run again, `Stop it and close`, `Cancel`: `Status:
Ready`, `Green`, no line. **B6b was NOT red on the Tcl before this pass** (found in the
first red run of this pass): in that flow the entry's own `ase::ui::door_done` gives back
the green `Ready` that stood before the sentence, so the row reads the same before and
after; it stays as a guard. Row B6c was added for it and is the one that was red: the
third row is run again and fails (the window keeps its green `Ready`: `Re-run Point` never
wrote the word), the fourth is run again, slowed, and stopped: `Status: Error` on `red`,
as after the form's own `Stop` when a point failed (row W2). Before this pass: `Status:
Ready` on `Green`.

### How the rows were red

On the Tcl before this pass (`p3_RED_disp.out`, display arm, the suite as handed back):
- `FAIL: S9 a stop, and the index written at once, before the runner is back: a campaign's stopped point is named and reads -; a point run agai …`
- `FAIL: B6c with a failed row in the campaign (the third, run again), the fourth run again and stopped: the session window reads Error on red, …`
- `FAIL: B8 'Stop it and close' when the close does not wait: the editor's question comes with the campaign still under way, and the index alre …`

`RESULT: 3 FAILED (35 passed)`. Every other row
was green there: this pass changed nothing they read.

### Last runs of the closing pass

After the last change to `src/` and to the suite, one at a time, `nice -n 15 ionice -c 3 env
-u DISPLAY AUDIT_DISPLAY=private` (`final3.sh`; `f3_suite3_1920.out`, `f3_suite3_1366.out`,
`f3_nogui_suite.txt`, `f3_disp.txt`, `f3_fences.txt`):

- the suite three times on the display arm at 1920x1080: `RESULT: 3/3 runs passed` (37 checks each)
- the suite three times on the display arm at `AUDIT_SCREEN=1366x768x24`: `RESULT: 3/3 runs passed` (37 checks each)

`--nogui`, the suite:

- `test_ase_campaign_stop_and_front_1946 run 1/1 RESULT: ALL PASS (18 checks)`

Display arm:

- `test_ase_campaign_while_running_1939 run 1/1 RESULT: ALL PASS (22 checks)`
- `test_ase_campaign_form_follows_1940 run 1/1 RESULT: ALL PASS (44 checks)`
- `test_ase_run_campaign_checks_1932 run 1/1 RESULT: ALL PASS (25 checks)`
- `test_ase_window run 1/1 RESULT: ALL PASS (392 checks)`

`--nogui`, the five fences:

- `test_issue_stamp run 1/1 RESULT: ALL PASS (102 checks)`
- `test_home_isolation run 1/1 RESULT: ALL PASS (123 checks)`
- `test_startup_quiz run 1/1 RESULT: ALL PASS (354 checks)`
- `test_ase_saved_results_1705 run 1/1 RESULT: ALL PASS (79 checks)`
- `test_registered_banner_1626 run 1/1 RESULT: ALL PASS (10 checks)`

**Those runs were made before row B6c existed** (37 checks on a display, 18 on `--nogui`).
After the row was added (`src/` not touched), the suite again (`f3b_1920.out`,
`f3c_1920.out`, `f3c_1366.out`, `f3c_nogui.txt`):

- at 1920x1080: `RESULT: 1/1 runs passed` and `RESULT: 2/2 runs passed` (38 checks each): three runs in all
- at `AUDIT_SCREEN=1366x768x24`: `RESULT: 3/3 runs passed` (38 checks each)
- `--nogui`, with the two fences that read test files:

- `test_ase_campaign_stop_and_front_1946 run 1/1 RESULT: ALL PASS (18 checks)`
- `test_registered_banner_1626 run 1/1 RESULT: ALL PASS (10 checks)`
- `test_home_isolation run 1/1 RESULT: ALL PASS (123 checks)`

The four display suites and `test_issue_stamp`, `test_startup_quiz`,
`test_ase_saved_results_1705` were not run again after the row was added: nothing they
read changed.

The full regression was not run (the driver's). `tests/headless/.scratch` holds no folder
of mine after these runs. `git status --short` has the same ten lines as before.

