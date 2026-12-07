# R6-M: while a campaign runs, Load State of its own session and a Waveform Viewer that is not open say why; the Campaign form carries the no-cards notice (issue 1947)

Copy `/home/analog/g6m` at `0104ce013`, uncommitted. One agent, 7 December 2026: the first
cut 09:01 to 09:50 MST, the repair pass after the second reader
(`/home/analog/gbs15/driver/verify6_M.md`) 10:20 to 10:46 MST, the third pass after the
reader's second look 11:02 to 11:25 MST. Probes and logs:
`/home/analog/gbs15/R6/M/` (`logs/`, `look/logs/`). This receipt describes the last state.

## Procs changed or added, against `0104ce013` (full names)

`src/ase.tcl`
- changed: `ase::campaign_blocking`, `ase::campaign_busy_refusal` (entries `loadstate`,
  `revert`, `viewer`), `ase::session_load`, `ase::session_revert`.
- added: `ase::op_cards_unsaved_note`.

`src/ase_window.tcl`
- changed: `ase::ui::camp_busy`, `ase::ui::camp_busy_lift` (one line), `ase::ui::camp_note`,
  `ase::ui::nocards_show`, `ase::ui::load_state_dialog`, `ase::ui::load_state_ok`,
  `ase::ui::do_load_state_from`, `ase::ui::load_state`, `ase::ui::revert_state`,
  `ase::ui::open_viewer`, `ase::ui::auto_plot`, `ase::ui::dp_finish`, `ase::ui::pd_finish`,
  `ase::ui::viewer_restore` (one line each in the last four).
- added: `ase::ui::camp_busy_line`, `ase::ui::camp_said_done`, `ase::ui::viewer_is_open`,
  `ase::ui::viewer_refused`, `ase::ui::camp_note_notice`; namespace variable
  `ase::ui::campsaid_by`.

`src/opa_window.tcl`: no change (as at `0104ce013`).
`src/startup_quiz_bank.tcl`: three questions, topic `ASE-L during a campaign`
(`campaign-load-state-says-why`, `campaign-viewer-says-why`,
`campaign-form-says-no-op-cards`).
`tests/run_regression.tcl`: the suite in `hcases` and `dcases`, one comment block.
New: `tests/headless/test_ase_campaign_says_why_1947.tcl`, `doc/claude/issues/1947-*.md`.

### In the repair pass alone

- changed: `ase::campaign_blocking` (a state loaded or put back is refused in the campaign's
  own session only), `ase::campaign_busy_refusal` (the entry `opa` and the words for a door
  of the schematic window taken out), `ase::session_load`, `ase::session_revert` (comments),
  `ase::ui::open_viewer`, `ase::ui::auto_plot`, `ase::ui::dp_finish`, `ase::ui::pd_finish`,
  `ase::ui::viewer_restore`, `ase::ui::nocards_show`.
- added: `ase::ui::viewer_refused`, `ase::ui::camp_note_notice`.
- taken out again: `ase::campaign_tool_busy`, `opaw::campaign_why`, the changes of
  `opaw::key` and `opaw::open_on`.

### In the third pass alone (S1, S2 of the reader's second look)

- changed: `ase::ui::camp_busy` (a third argument `notice`: the sentence alone, the word and
  colour left, in any session), `ase::ui::viewer_refused` (a second argument `pressed`,
  default 1; 0 asks for the notice), `ase::ui::auto_plot` (a run's end asks as a notice,
  the `~` button as a press; the sentence is lifted when the plot is made),
  `ase::ui::dp_finish`, `ase::ui::pd_finish`, `ase::ui::viewer_restore` (each asks as a
  notice). Nothing added, nothing taken out.

**The roads into `ase::ui::viewer_restore`, measured on `/home/analog/gopw` by a hand's road
in the user's form during a real point** (`look/u6.tcl`; logs `look/logs/u6_load_before.txt`,
`u6_open_before.txt`; the same on the copy: `u6_load_now.txt`, `u6_open_now.txt`). The state
`ngspice_state1` has its viewer saved open.

| road | the editor at that instant | before | now |
|---|---|---|---|
| another session's Session > Load State by its dialog (browser, the state picked, OK, the question box, OK; 216 ms in all) | busy count 1 before and after | the state loaded, the viewer `.x1` up, the background error `context busy` twice (in the log as `BGERROR:` lines), `Ready` grey | the state loaded, no viewer, no error, `Ready` grey with the sentence; after the campaign `Ready` grey, no line |
| the state view's own session opened (`ase::open_state`, the call the library browser makes) | busy count 1 before and after | the session window and the viewer up, the same error twice | the session window up, no viewer, no error, `Ready` grey with the sentence |
| the same two roads with the editor not busy at that instant (the reader's run: busy count 1 at the press, 0 at the load) | 0 | the viewer comes up cleanly | the same: the question is not asked at busy count 0 |
| a second session opened with Tools > Launch ASE-L | | not a road to a viewer saved open: read in `ase::launch_for_current`, it raises the session the sheet's design already has, or opens a new one with a fresh state (no viewer saved open, so the restore answers at once); not driven |  |
| Load State in the campaign's own session | | refused before the restore is reached | |

So the reader's "came up cleanly before" and the error are the same road at two instants;
by a hand's road with the editor busy the error came on both. The question stays on both
roads, asked only when the editor is busy, and is said as a notice. (That the two `BGERROR:`
lines belong to the press: they stand in the log between the form's opening and the
press's own line, and no other step runs there.)

**S2 by a hand's road on the copy** (`look/c4.tcl`, the reader's probe with this folder's
paths; `look/logs/c4_now.txt`): B's Netlist and Run, then A's Run Campaign, B's run ends
during A's first point: B `Status: Ready` on Green with the sentence, no viewer; all over:
B `Ready` on Green, no line; B's `~` button then plots (`.x1`).

## What is refused now, and what was given back

| entry | the first cut | now |
|---|---|---|
| Load State, a state put back | refused in every session | refused in the campaign's own session; another session loads as before, nothing said |
| Tools > Waveform Viewer, viewer not open | refused for the whole campaign | refused while a point is waited for (own and other session); between two points it opens as before; the `~` button asks the same as a press; a run's end, Direct Plot's end, Plot Difference, and a state loaded or a session opened with its viewer saved open ask it as a notice (the word and colour left) |
| Tools > OP Analyzer, key 7 | refused | given back whole: nothing of it is built |

## The viewer's table: before (`/home/analog/gopw`) and now

`p5_cells.tcl`, logs `logs/p5_cells_gui_before.txt`, `logs/p5_cells_gui_after.txt`. A campaign
of three slowed points from the form, the viewer closed before each press.

| pressed, Tools > Waveform Viewer | busy count | before | now |
|---|---|---|---|
| between two points, the campaign's own session | 0 | viewer opens, no error | the same, nothing said |
| between two points, another session | 0 | viewer opens, no error | the same, nothing said |
| during a point, the campaign's own session | 1 | viewer up, background error `context busy` | no window, no error, the sentence, `Running` |
| during a point, another session | 1 | viewer up, the same error | no window, no error, the sentence, `Error` until the campaign ends |
| the viewer open (either) | | raised, nothing said | the same (row W3) |

The other doors, during a real point in the user's form with real results (`look/u3.tcl`,
`look/logs/u3_doors.txt`, 1366x768; the before column is the reader's table M2):

| door | reached how | before | now |
|---|---|---|---|
| the `~` button of the session window | clicked | viewer up, the error twice | the sentence, no window, no error |
| a run's end (`ase::ui::auto_plot KEY run`) | the proc called | viewer up, the error twice | the sentence |
| Direct Plot's end (`ase::ui::dp_finish`) | the proc called | viewer up, the error twice | the sentence |
| a session opened with its viewer saved open | `ase::open_state`, the call a state view's open makes (row W5, stand-in) | session window and viewer up, the error | session window up, no viewer, no error, the sentence in the new window |
| Plot Difference (`ase::ui::pd_finish`) | not driven | not measured | the same one-line question |
| Ctrl+Alt+V of the schematic | the proc called | viewer up, no error | the same |

Not reached by a hand: a run's end (a run cannot be started during a campaign; a run of
another session that ends during a point was not set up) and the end of a pick on the busy
editor.

## The OP Analyzer during a real campaign

`look/u4.tcl`, log `look/logs/u4_opa.txt`: the user's start line on the bench `tb_ft_test`,
Launch ASE-L, Load State `ngspice_state1`, an ordinary run, then a campaign of five points
of the real simulator (`set num_threads=2` in the throwaway HOME's `.spiceinit`).

- With no campaign (reference): the analyzer opens on `M_DUT`, `ready`, `vgs=0.900
  vds=0.900 id=959u W=10 L=0.15`; `vgs` typed `1.0`, Return: `ready`, `id=1.39m`.
- While the second point is waited for (busy count 1, the form's `at=1`, running): the
  analyzer opens (`OP Analyzer - M_DUT  nfet_01v8_lvt`), `ready`, the same values; the same
  change: `ready`, `id=1.39m`, still during that point; no background error.
- The campaign: `5 of 5 done — 5 ran, 0 failed`, `Status: Ready`; the index file has five
  rows with exit code 0 and each its results file; the index and the point folders (names
  and sizes of the results files) are equal to the same campaign run again with nothing
  beside it.

So the analyzer and the campaign both came through whole, and nothing of the OP Analyzer is
built. Limit: the points of this bench are short; the analyzer's three steps all fell
inside one point.

## Cause, by proc (what was wrong before the item)

- `ase::ui::load_state_ok` / `ase::ui::do_load_state_from` / `ase::session_load` never asked
  `ase::campaign_blocking`: a state loaded into the campaign's own session left the form,
  Campaign Results and the session disagreeing (the reader's section 1).
- `ase::ui::open_viewer`, `ase::ui::auto_plot`, `ase::ui::dp_finish`,
  `ase::ui::viewer_restore` called `wviewer::open` while the editor's busy count was raised:
  `wviewer::with_edit` raises on the refused `wviewer::switch_ctx`.
- `ase::ui::camp_note` never asked for the no-cards reason, and nothing repainted an open
  form when the reason came or went.

## Rows, and how each was seen red

The suite of the copy run by the binary and the Tcl of `/home/analog/gopw`
(`runs.sh … before`; logs `logs/suite_full_gui_rb1.txt`, `logs/suite_full_nogui_rb1.txt`).

| row | on the code before |
|---|---|
| L1 | red: the new entries fall to the `Re-run Point` sentence |
| C1, C2 | red: `ase::session_load` and the others load in the campaign's own session |
| C3 | red in three of its twelve answers only (the two new entry names, and the own session not told); the loads of the other session work on both |
| F1, F2 | red: the note has no notice |
| F3 | red: the open form's note stays as it was after Recreate |
| W1 | red: the question box, the viewers up, `context busy`, no sentence |
| W4 | green on both, at 1920x1080 and at 1366x768, since the third pass made it the first of the W rows (`logs/suite_full_gui_tb_1920.txt`, `…tb_1366_1366x768.txt`). Its earlier red on the code before at 1920x1080 was no matter of timing: the rows before it put viewers up with the error there, which leaves a viewer's window the editor's current one with its busy count raised, and which window that is followed the screen's size |
| W5, W6 | red on the copy as it stood before the third pass (`Status: Error` in the new and in the other session's window; `logs/suite_full_gui_pass2.txt`); red on the code before (the viewer up, `context busy`) |
| W7 | red on the copy as it stood (the notice form of the question did not exist: `wrong # args`); red on the code before (no such proc) |
| L2, C1 (next action), W2, W3 | green on both: the menu words and the neighbours that must still work |

No row holds the `~` button or Direct Plot's end (the stand-in simulator writes an
operating point, which has nothing to plot): driven in the user's form, above.

## What ran after the last change, verdict lines (`logs/fences2.txt`)

- `test_ase_campaign_says_why_1947`: `--nogui` ALL PASS (6 checks, one `skip:` line for
  F1 F2 F3 W1 W2 W3 W4 W5); display ALL PASS (14 checks), also at
  `AUDIT_SCREEN=1366x768x24`.
- `--nogui`, ALL PASS: `test_issue_stamp` (102), `test_home_isolation` (123),
  `test_startup_quiz` (354), `test_ase_saved_results_1705` (79),
  `test_registered_banner_1626` (10), `test_ase_campaign_while_running_1939` (13),
  `test_ase_campaign_form_follows_1940` (0), `test_ase_run_campaign_checks_1932` (5),
  `test_ase_campaign_tick_needs_axis_1928` (3), `test_ase_op_cards_on_edited_bench_1938`
  (26), `test_ase_persist` (64), `test_ase_core` (696), `test_ase_window` (72),
  `test_ase_dialogs` (38), `test_ase_run_key_1764` (4), `test_suite_watchdog_1403` (40).
- display and `test_opa_engine`: see the last section of this receipt.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- Not run: the full regression (the driver's).

## In the user's form (their start line, a copy of their settings; `look/`)

First cut, still true for the campaign's own session (`look/logs/u1_1920.txt`,
`u1_1366.txt`): with one point done, Session > Load State: no browser, `Status: Running`,
the sentence in view, 2 text lines; Tools > Waveform Viewer (closed first): no window, no
error, its sentence. The campaign over: `Status: Ready`, no line; the viewer then opens;
Load State: browser, pick, the question box, `OK`, loaded.

The form's note (`look/logs/u2_1920.txt`, `u2_1366.txt`): the sheet flagged as edited and
the autosave off (by a script; nothing saved), Run Campaign: 2 of 2, the note's first line
the notice, the form 943x724; at 1366x768 `OK`'s lower edge 757 of 768. The whole sentence
gave 943x784 and the `OK`/`Cancel` row off the screen: hence the short form.

An open form follows the notice (`look/u5.tcl`, `look/logs/u5_1366.txt`, 1366x768): the
form up with 13 text lines; the sheet flagged and the autosave off, Simulation > Netlist >
`Recreate`: the notice is the note's first line (18 lines), the form 943x724+0+19, `OK`'s
lower edge 757 of 768, nothing out of view, the form never closed; the flag off, Recreate
again: 13 lines, no notice, no line in the session window.

## The cures the sentences name, followed

- "wait for it to end … then ask for Load State again": W2, `u1`: works, state loaded.
- "… then ask for Waveform Viewer again": W2, W5, `u1`, `u3`: the viewer opens.
- "or press Stop in Simulation > Campaign…": by the reader, in the user's form.
- "Save the sheet (File > Save) first: Run Campaign then writes the netlist with the
  cards": followed with the flag taken off in place of a save (a probe never saves a sheet
  of the tree): F2, F3, `u2`; the reader counted the save lines in the decks (0, then 1).

## What changed that nobody asked for (against the code before)

- Load State and a state put back in the campaign's own session are refused (Open 1, 7);
  no browser at the press (Open 5).
- `ase::ui::load_state` / `ase::ui::revert_state` answer 0 when refused.
- A session opened during a point with its viewer saved open comes up without it.
- The Campaign form is taller while the notice stands (five text lines in the user's fonts).

## Decisions that are the user's

The seven entries of the issue file's Open list. Open 3 is the one question about the
status word (the reader's table, section 3); Open 4 is the place of the OP Analyzer's own
sentences (older; measured by the reader: the Command window lies wholly under the
schematic window in the user's layout at both sizes).

## Not cured, and what is left

- Two script roads still load in the campaign's own session: `ase::ui::load_state_commit`
  and `ase::session_open KEY other-path`; the issue file names them.
- The reader's L4: "another session's bar red from a failed run" was set up by me with
  `ase::ui::set_status KEY fail` standing in for a failed run (`p4_states.tcl`), not with a
  run that failed.
- "The notice outlives the switch" (issue 1938 Open 7): not asked, not built. It would take
  a call where `Save device OP parameters` is committed that drops the reason in core and
  then asks `ase::ui::nocards_show`.
- Older, met by the reader, not touched: Simulation > `Stop` of the session menu during a
  campaign; the form under the schematic window; `test_opa_engine` under load.

## Files (`git status --short`)

```
 M src/ase.tcl
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1947-while-a-campaign-runs-load-state-and-two-tools-entries-say-why-and-the-campaign-form-says-the-notice-about-op-cards.md
?? doc/claude/left_1915_batch/receipts/R6-M-fix.md
?? tests/headless/test_ase_campaign_says_why_1947.tcl
```
(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy before this work.)

## The display arm and `test_opa_engine`, after the last change

- display, ALL PASS: `test_ase_campaign_says_why_1947` (14; and 14 at 1366x768),
  `test_ase_campaign_while_running_1939` (22), `test_ase_campaign_form_follows_1940` (44),
  `test_ase_op_cards_on_edited_bench_1938` (28), `test_ase_run_campaign_checks_1932` (25),
  `test_ase_campaign_gui_1464` (164), `test_ase_persist` (172), `test_ase_dialogs` (408),
  `test_ase_window` (392), `test_opa_window` (128), `test_wave_viewer` (535),
  `test_ase_run_key_1764` (18), `test_ase_rundir_1704` (62).
- `test_opa_engine`, `--nogui`, `SUITE_TIMEOUT=400`, `set num_threads=2` in the test HOME's
  `.spiceinit`, alone, load average 5: ALL PASS (321 checks).
- After the last edits (comments in `src/ase_window.tcl`, `tests/run_regression.tcl` and the
  suite's head), run again (`logs/fences3.txt`), ALL PASS: the suite `--nogui` (6), display
  (14), display at 1366x768 (14); `test_issue_stamp` (102), `test_home_isolation` (123),
  `test_startup_quiz` (354), `test_ase_saved_results_1705` (79),
  `test_registered_banner_1626` (10), `test_suite_watchdog_1403` (40).

## The third pass: what ran after its last change (`logs/fences4.txt`)

- `test_ase_campaign_says_why_1947`: `--nogui` ALL PASS (6 checks, one `skip:` line for
  F1 F2 F3 W4 W1 W2 W3 W5 W6 W7); display ALL PASS (16 checks) at 1920x1080 and at
  `AUDIT_SCREEN=1366x768x24`.
- display, ALL PASS: `test_ase_campaign_while_running_1939` (22), `test_ase_plot` (161),
  `test_ase_plot_outputs` (295, `SUITE_TIMEOUT=400`), `test_ase_persist` (172),
  `test_wave_viewer` (535).
- `--nogui`, ALL PASS: `test_issue_stamp` (102), `test_home_isolation` (123),
  `test_startup_quiz` (354), `test_ase_saved_results_1705` (79),
  `test_registered_banner_1626` (10).
- The same suite file on `/home/analog/gopw`, display, at 1920x1080 and at 1366x768: the
  same eleven rows red at both sizes (L1, C1, C2, C3, F1, F2, F3, W1, W5, W6, W7), W4
  green at both.
- Not run in this pass: the rest of the family (run in the pass before, on code this pass
  did not touch outside the six procs named above); the full regression (the driver's).

Not done in the third pass: no suite row reaches a run's end or the end of a pick through
`ase::ui::auto_plot` and `ase::ui::dp_finish` themselves (the stand-in simulator writes an
operating point); W7 asks the shared question in its notice form, and the run's end by a
hand's road is `look/logs/c4_now.txt`. Plot Difference: not driven. The issue file's Open 8
(should the viewer and the missed plot come by themselves at the campaign's end) is not
built.

## Repair after the full regression (7 December 2026, 13:14 to 13:22 MST)

**The red.** `tests/headless/run_suites.sh --nogui test_ase_plot_outputs`: `RESULT: 18 FAILED
(113 passed)` on the copy at `81fd4dde3` (reproduced, `logs/po_nogui_red.txt`), ALL PASS
(131) on the code before the round. Rows PO14 and PO16d, e, g, i, h, k: the viewer's strips
were not what the drop-down asked.

**The cause.** `ase::ui::viewer_refused`, its first line: `if {[ase::ui::viewer_is_open
$key]} { return 0 }`, and in `ase::ui::viewer_is_open` the line `return [expr {$top ne {} &&
[winfo exists $top]}]`. A session with no display has no `winfo`. The plot rows of that arm
keep a viewer in the registry (`dict set ::wviewer::windows $token top .po14`), so `$top` was
not empty, `winfo` was called and raised `invalid command name "winfo"`; the question sits
in `ase::ui::auto_plot`, `ase::ui::dp_finish`, `ase::ui::pd_finish` and
`ase::ui::viewer_restore`, so every plot door raised there with NO campaign under way and
the plot was not made. The question was asked in the wrong order: the window first, the
campaign last.

**The change** (two procs, nothing added):
- `ase::ui::viewer_refused`: asks first whether a campaign is under way
  (`ase::campaign_live_sessions`) and answers 0 at once when none is; then the editor's busy
  count; the viewer's window last.
- `ase::ui::viewer_is_open`: never raises; with no `winfo` or no window it answers 0.

So with no campaign under way nothing of this issue is asked at a plot door, with or
without a display.

**Could a user have met it with a display?** No. With a display `winfo` is there, and with
no campaign the question went on to `ase::ui::camp_busy`, which answers nothing when no
campaign is under way, so every plot door did what it did before the round (the display arm
of `test_ase_plot_outputs` passed, 295, before and after). The no-display arm is the only
place it showed; no hand's road plotted wrongly. Hence no new row on the display arm.

**Row.** C4 of `test_ase_campaign_says_why_1947` (both arms): no campaign, a viewer in the
registry whose window is not there: the question, as a press and as a notice, answers 0
and raises nothing. Red on the copy at `81fd4dde3` on the no-display arm (`RAISED:invalid
command name "winfo"` three times; `logs/suite_full_nogui_head.txt`); green there on the
display arm (where `winfo` exists), as it must be.

**Why my fences missed it.** The third pass ran `test_ase_plot_outputs` and `test_ase_plot`
on the display arm only; the no-display arm of the plot suites was on no list of mine.

**What ran after the change, one at a time, each in a test HOME of its own with `set
num_threads=2` in its `.spiceinit`** (`logs/fences5.txt`), ALL PASS:

| suite | `--nogui` | display |
|---|---|---|
| `test_ase_plot_outputs` | 131 | 295 (`SUITE_TIMEOUT=400`) |
| `test_ase_plot` | 31 | 161 |
| `test_ase_replace_keeps_1765` | 78 | 274 |
| `test_replay_door_1619` | 63 | 65 |
| `test_ase_campaign_says_why_1947` | 7 | 17 |
| `test_ase_campaign_while_running_1939` | 13 | 22 |
| `test_ase_campaign_form_follows_1940` | 0 | 44 |
| `test_ase_window` | 72 | 392 |

`--nogui`: `test_startup_quiz` (354), `test_issue_stamp` (102), `test_home_isolation` (123),
`test_ase_saved_results_1705` (79), `test_registered_banner_1626` (10).

Not run: the full regression (the driver's); the suite at 1366x768 in this pass; the
user's-form rehearsals again (the change is on the road with no campaign only; with a
campaign under way and the editor busy the order of the three questions gives the same
answer as before, which rows W1, W3, W5, W6 and W7 hold).
