# R7-K: Simulation > `Stop` stops the session's campaign; the form's `Stop` is live during `Re-run Point`; three older things of `Re-run Point` (issue 1965)

Copy `/home/analog/g7k` (clone at `ec5d5d852`), uncommitted. Probe folder
`/home/analog/gbs15/R7/K/` (`logs/`, `sc/`, `before/`). No C changed; no build needed.

## THE CLOSING PASS (one point; the reader's "Closing read of pass 2")

Proc changed: `ase::ui::campres_run_line` (`src/ase_window.tcl`; one line and its comment).
Nothing else in the code.

- The line above the table that says how to stop the point went at the first repaint of Campaign
  Results while the point still ran (`ase::ui::campres_refresh`, which a pick of the Scatter's X
  or Y runs, wrote the table's line). Every writer of that line asks
  `ase::ui::campres_run_line`; it now answers the line of the point that is run again for as long
  as `dlg(<key>,camp,rerunline)` stands, so the line stands through a repaint and after a
  refusal's sentence is lifted, and goes when the point ends (`ase::ui::campres_again_line` takes
  the mark off first). A refusal's sentence still goes above it as before.
- Row D13 gained one reading (D13b): the event the combobox's own pick delivers
  (`<<ComboboxSelected>>`, generated on the Scatter's X box; the drop-down list is not clicked),
  then the line read again. Seen red on the second pass's code:
  `logs/p3_red_on_pass2_1366.out`, `RESULT: 1 FAILED (29 passed)`, D13, the new reading `0`.
- The issue's Open list gained 12 (at 1366x768 the open form, 943 pixels wide, comes over the
  schematic window at the press); the stamp reads `open=12`.
- What ran, after the change (`logs/p3f_*.out`): the new suite on the display arm at
  1366x768 and at 1920x1080, `RESULT: ALL PASS (30 checks)` each; with `--logdir`, the same;
  `--nogui`, the new suite (`ALL PASS (9 checks)`) and `test_issue_stamp`, `test_home_isolation`,
  `test_startup_quiz`, `test_ase_saved_results_1705`, `test_registered_banner_1626`:
  `RESULT: 6/6 runs passed`; `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0
  problems)`. The rest of the family was not run again in this pass (its last run is the second
  pass's).

## THE SECOND PASS (after the second reader, `/home/analog/gbs15/driver/verify7_K.md`)

Procs changed in this pass, `src/ase_window.tcl`: `ase::ui::camp_front` (also while a point of
the session is run again), `ase::ui::campres_front` (the form too; one optional argument more,
`speaker`; no suite stands in for it), `ase::ui::camp_front_all` (its lines for a point run again
are one call now), `ase::ui::camp_rerun_mark` (two calls: the line above the table),
`ase::ui::campres_rerun` (the form's line after a point that ran), `ase::ui::lbl_campres_nopoint`
(reworded). Added: `ase::ui::camp_stop_under`, `ase::ui::lbl_campres_again`,
`ase::ui::campres_again_line`, `ase::ui::camp_line_of_table`. `src/ase.tcl`: nothing in this pass.

What was repaired, by the coordinator's points:

1. **A live `Stop` in reach** (finding 1, ruled). `ase::ui::camp_front` now also raises the form
   while a point of the session is run again, with its limits unchanged (a plain raise, the
   boxes that ask put back above, a minimized form left so). `ase::ui::campres_front` raises the
   form first, then Campaign Results, and where Campaign Results would then lie over the form's
   `Stop` (`ase::ui::camp_stop_under`: the places of the button and of the window) the form is
   the upper one; after a refusal said meanwhile each of the two is left where it is if it would
   lie over the sentence. With the form closed, the line above the table says for the time of
   the point `Point 1 of 2 is being run again; to stop it pick Simulation > Stop in the session
   window, or press Stop in Simulation > Campaign…` (`ase::ui::campres_again_line`, put up and
   taken down by `ase::ui::camp_rerun_mark`); it is said with the form open too (one behaviour).
   Rows D12 (the form open: both above the schematic window, `Stop` live and under no window by
   `wm stackorder` and the windows' places, the keyboard left, by hand behind stays behind) and
   D13 (the form closed: the line, whole in view and under no window; its first way followed).
   IN THE USER'S FORM (the reader's two flows, `sc/v4.tcl` and `sc/v5.tcl`, copied with my paths,
   four steps added to the first; nothing is raised by the probe after the press; `logs/v4_1366.txt`,
   `logs/v4_1920.txt`, `logs/v5_1366.txt`; the first pass's readings of the same flows are the
   reader's `logs/v4_after_*.txt`, `v5_after_1366.txt`):
   - `v4`, a new xschem over an earlier table, the form open, the press the session's first run.
     1366x768, while the point runs, lowest first: the session window, the schematic window, the
     Campaign form (943x664+0+0), Campaign Results (663x690+679+0). The form's `Stop` (`normal`):
     under no window; the form's line: under no window; `Re-run Point` of Campaign Results: under
     no window. The second press: the same, and a click on the form's `Stop` stops the point.
     1920x1080: the same stacking (the form 943x664+975+371, Campaign Results 663x748+1233+0) and
     the same three readings. (First pass: `Stop` and the line wholly under the schematic window.)
   - `v5`, after a campaign run from the form, the form left open, 1366x768: the schematic window,
     the form (943x664+421+59), Campaign Results (667x690+675+0); `Stop` under no window, clicked,
     the point stopped; afterwards the form reads `stopped after 1 of 2 — 0 failed, 1 stopped`.
   - So at 1366x768 in the user's saved places Campaign Results lies over the form (its right
     part), both over the schematic window, and `Stop`, at the form's left, is in view in every
     flow the reader drove. The session window stays under the schematic window there; it comes
     forward when it says a refusal.
   - `v4`, step 6, the form closed: while the point runs the line above the table reads `Point 1
     of 2 is being run again; to stop it pick Simulation > Stop in the session window, or press
     Stop in Simulation > Campaign…`, whole in view and under no window, at both sizes;
     Simulation > `Stop` picked: the point stopped and the line counts it.
2. **The form's line after a re-run** (finding 2): it follows the table when the point has ended
   (`ase::ui::camp_line_of_table`, in the words of a campaign's end): `stopped after 1 of 2 — 0
   failed, 1 stopped` after a stop, `2 of 2 done — 2 ran, 0 failed` after a point that ran, `2 of
   2 done — 1 ran, 1 failed` after one that failed. The older thing beside it (after ANY `Re-run
   Point` the line kept the campaign's old figures) is cured with it. Rows D2b (during, after the
   click, after the stop) and D5b (after a pass, after a fail). The form's width is not asked for
   more: the lines are the ones a campaign's end writes.
3. **A green `Ready` turned into a red `Error` by another row**: MEASURED FIRST what the bar reads
   when `Run Campaign` ends with that table: `{Status: Error} red {}` (the word, the colour, NO
   line over the bar; `logs/p2_red_on_pass1_1366.out`, line `MEASURE D5c`). The re-run already
   read exactly that, through the same call (`ase::ui::set_status`), so nothing was built: there
   is no line to give by the one rule, and no other way was written. Row D5c holds the two
   readings equal (it passes on the first pass's code too: a guard). Whether both ends should say
   why is in the issue's Open list (3).
4. **The second cure** (finding 5): the sentence now ends `…and press OK (the table has 2
   points), then press Re-run Point again; or press Run Campaign there for a new table, select a
   point of it and press Re-run Point`. Row D6c follows it as written; D6c2 holds the reading
   that made the old wording wrong (the new table has no row selected). Followed by hand in the
   user's form at both sizes (`logs/v4_1366.txt`, `logs/v4_1920.txt`, steps 7 and 8): the
   sentence over the status bar in 3 text lines, whole in view; `Run Campaign` in the form writes
   a table of one point; a point of it selected; `Re-run Point` runs it (13 s, 15 s), `Ready` on
   green, the form `1 of 1 done — 1 ran, 0 failed`. The first cure's words did not change (it
   was followed at both sizes in the first pass: `logs/k3_1920.txt`, `logs/k3_1366.txt`).
5. **The `!` button** (finding 4): row D4b clicks it while a point runs again (it passes on the
   first pass's code too: the button's command is `ase::ui::do_stop`). The `--logdir` run: below.
6. **The form's line under Campaign Results at 1366x768** (finding 3): what is seen after
   the first point of that flow (`logs/v5_1366.txt`, step 3): the form's `Stop` under no window;
   the form's line `point 1 of 2 — running again`, and its `stop asked`, under Campaign Results
   (243x24 of 247x24). In view instead: the line above the table of Campaign Results, which now
   names the point and the two ways to stop it, and counts the stopped point when it has ended.
   At 1920x1080, and in the flow of a new xschem at 1366x768, the form's line is under no window.
   Still covered in that one flow while `Stop` is in view: written into the issue's Open list (11).

Not repaired, written into the issue's Open list as the reader measured them (8, 9, 10): no
`Running` during `Re-run Point`; the table rewritten for a smaller campaign; the busy mark after
tab work. They were under "New defects" below.

Rows of this pass seen red on the first pass's code (`pass1/`, kept before the pass;
`pass1_run.tcl`, `logs/p2_red_on_pass1_1366.out`: `RESULT: 6 FAILED (24 passed)`): D2b, D5b, D6
and D6c (the wording), D12 (`Stop` under the schematic window, the form not above it), D13.
Guards that pass there: D4b, D5c, D6c2.

What ran in this pass, the LAST STEP after the last change to a source or a suite (all through
`nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh`, one
at a time; `logs/p2f_*.out`):
- the new suite, display 1920x1080 and 1366x768: `RESULT: ALL PASS (30 checks)` each
- the new suite with `--logdir` (the action log on): `RESULT: ALL PASS (30 checks)`
- the new suite, `--nogui`: `RESULT: ALL PASS (9 checks)` and one `skip:` line for the D rows
- the family (the sixteen suites of the first pass's list) and `test_startup_quiz`,
  `test_issue_stamp`, display arm: `RESULT: 18/18 runs passed`
- the same sixteen and `test_issue_stamp`, `test_home_isolation`, `test_startup_quiz`,
  `test_ase_saved_results_1705`, `test_registered_banner_1626`, `--nogui`:
  `RESULT: 21/21 runs passed`
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`
Nothing timed out. The full regression was not run (the driver's). Three quiz questions were
brought up to date (`rerun-point-form-stop`, `rerun-point-results-in-front`,
`rerun-point-not-in-campaign`); none was added. `git status --short` lists the same ten paths
as in the first pass (below).

Where the text below says otherwise, this section holds: the form IS brought forward now (it
was decision 11), and its line follows the table at the end (it was "what it read before").

## The procs changed and added in the first pass (full names; for the join)

Changed, `src/ase_window.tcl`:
`ase::ui::do_stop`, `ase::ui::camp_stop`, `ase::ui::camp_sync` (one line: the state of `Stop`),
`ase::ui::camp_form_sync`, `ase::ui::camp_progress_now`, `ase::ui::camp_front_later`,
`ase::ui::camp_front_all`, `ase::ui::camp_front_covers` (one optional argument more, `w`; no
suite stands in for it), `ase::ui::campres_lift` (one kind more, `nopoint`),
`ase::ui::campres_rerun`.

Changed, `src/ase.tcl`: `ase::campaign_busy_refusal` (one line: `Stop` is named for a point too).

Added, `src/ase_window.tcl`: `ase::ui::lbl_camp_again`, `ase::ui::camp_rerunning`,
`ase::ui::camp_rerun_mark`, `ase::ui::campres_front`, `ase::ui::lbl_campres_nopoint`.

Item C works in `ase::campaign_live_point`, `ase::campaign_wait`, `ase::wait` and `ase::run_done`
(read in `/home/analog/g7c` while it was under way): none of those is touched here. Item Q had no
change in the campaign's front procs when it was read.

## "Today", measured first on the unrepaired code

The new suite was run over the unrepaired code before anything was changed
(`logs/red_display_unrepaired_1920.out`), and its last state again over the unrepaired Tcl
(`before/ase.tcl`, `before/ase_window.tcl` = `git show HEAD:`; `before_run.tcl`,
`logs/red2_display_unrepaired.out`, `logs/red3_display_unrepaired.out`). All three cards hold:

- Simulation > `Stop` during a campaign and during `Re-run Point`: `ase: no simulation running
  for this session`, the campaign ran its four points to the end (rows K1, K2, D1, D4 red).
- The form's `Stop` during `Re-run Point`: `disabled` (rows D2, D3 red); the refusal named no way
  to stop (row L1 red).
- A failed point run again that ends well: `Status: Error` stayed over `0 failed` (row D5 red);
  `ase: campaign has no point 1` (row D6 red), and `ase: campaign has no point 0` for the first
  row in a session with no campaign set up (row D6d red); the schematic window over Campaign
  Results (row D7 red: `0`).
- In the user's form, over the unrepaired Tcl (`logs/k3b_1920.txt`, `logs/k3c_1920.txt`): `ase:
  campaign has no point 0`, and the schematic window over Campaign Results with `Re-run Point`
  and `Close` wholly under it; see "In the user's form".

## The cause, and what changed

1. **Simulation > `Stop`** (`ase::ui::do_stop`) looked for the session's own run (`run_id`) and
   then for a run under the session's results file. A campaign's point has a results file of its
   own, so both found nothing. Now it first asks core what is under way
   (`ase::campaign_under_way`); when that is this session's campaign or its point run again, it
   calls the form's own `Stop` (`ase::ui::camp_stop`) and returns. `ase::ui::camp_stop` stopped a
   point run again of the session already (issue 1946's repair pass); it now also stops a
   campaign of the session that no form started. Another session's entry is not reached by this
   (the session is compared), and with nothing under way the old path is taken unchanged.
2. **The form's `Stop` during `Re-run Point`**: `ase::ui::camp_sync` greyed it unless a campaign
   of the form ran. `ase::ui::campres_rerun` now marks the time its point runs
   (`ase::ui::camp_rerun_mark`, `dlg(<key>,camp,rerun*)`): the button is live (also in a form
   opened meanwhile, through `ase::ui::camp_sync`), the form's line names the point
   (`ase::ui::camp_progress_now`, `ase::ui::lbl_camp_again`) and says `stop asked` after a stop,
   and when the point has ended it follows the table (the second pass; a press that ran nothing
   gives the line back as it stood, to the same form). `ase::ui::camp_form_sync` tells core that the form's `Stop`
   can end the point, and `ase::campaign_busy_refusal` names it for a point as it did for a
   campaign. The stop itself and how the stopped point reads are issue 1946's, unchanged.
3. **The status after `Re-run Point`**: `ase::ui::campres_rerun` wrote the word only for a
   stopped point. It now writes it after every point that ran (stopped or to its end): `fail`
   when a row of the table has a failed exit code, else `ok`.
4. **The sentence**: core raises `ase: campaign has no point <idx>` (kept, for a script: row of
   `test_ase_campaign_1462` quotes it). `ase::ui::campres_rerun` now asks first, before the
   design routing and the netlist: a row past the last point of the session's campaign is refused
   with `ase::ui::lbl_campres_nopoint` (the table's count, the cure). Only when the campaign's
   own checks refuse nothing, so those are still said first. The sentence goes when its cause
   does (`ase::ui::campres_lift`, kind `nopoint`), as issue 1940 made the other refusals of
   Campaign Results go.
5. **Campaign Results in front**: `ase::ui::campres_front` (a plain `raise`, then the boxes that
   ask, as `ase::ui::camp_front`), called in `ase::ui::campres_rerun` after the design routing,
   and from `ase::ui::camp_front_all` after a refusal said meanwhile, where the window would not
   lie over the sentence (`ase::ui::camp_front_covers`, asked for that window).

## Rows, and how each was seen red

`tests/headless/test_ase_campaign_stop_entries_1965.tcl`, registered in `hcases` and `dcases`.
Red on the unrepaired code (first run, before any change; then the last state of the suite over
the unrepaired Tcl, `logs/red3_display_unrepaired.out`: `RESULT: 18 FAILED (5 passed)`): K1,
K1b, K1c, K1d, K2, K5, L1, D1, D2, D3, D4, D5, D6, D6b, D6c, D6d, D7, D11. Guards that pass on
both (they say what must not change): K3 (another session's `Stop`), K4 (nothing running), D6e
(with the campaign set up as it ran the point runs), D9 (nothing raised after the point's end),
D10 (no background error). On the arm without a display rows K and L run (K1 to K5 and L1 red
there too on the unrepaired code: they were red in the same run) and the D rows print one
`skip:` line.

Three rows of other suites said the old behaviour and were brought up to date, each with a
comment naming this issue:
- `test_ase_campaign_stop_and_front_1946`, W3 (the form's `Stop` is now `normal` during a re-run)
  and B6c (after a re-run that fails the status now reads `Error` at once).
- `test_ase_campaign_while_running_1939`, L2 (the sentence for a point names `Stop`).
- `test_ase_campaign_form_follows_1940`, Z3 (after a re-run that ran: `Ready` on green, where it
  was the grey resting `Ready` that stood before the refusal). See "Decisions", 2.

## What ran (verdict lines in `logs/`)

All through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private
tests/headless/run_suites.sh [--nogui] <suite>` (a private display, openbox), one at a time.

The new suite, last state (`logs/g5_*.out`):
- display, 1920x1080: `PASS | test_ase_campaign_stop_entries_1965 run 1/1 RESULT: ALL PASS (23 checks)`
- display, 1366x768: the same line
- `--logdir` (the action log on; rows K count what the Command window is told): the same line
- `--nogui`: `RESULT: ALL PASS (9 checks)` and the one `skip:` line for the D rows
- over the unrepaired Tcl: `RESULT: 18 FAILED (5 passed)` (above)

The family, FIRST PASS (`logs/family_display.out`, `logs/family_display_3.out`,
`logs/family_nogui.out`, `logs/quiz_nogui.out`): every suite of the brief's list
(`test_ase_campaign_1462`, `_gui_1464`, `_relative_include_1929`, `_tick_needs_axis_1928`,
`_while_running_1939`, `_form_follows_1940`, `_stop_and_front_1946`, `_says_why_1947`,
`test_ase_run_campaign_checks_1932`, `test_ase_status_bar_says_it_1948`, `test_ase_run_key_1764`,
`test_ase_core`, `test_ase_window`) and `test_ase_recreate_own_window_1933`,
`test_ase_rundir_1704` on both arms; `test_home_isolation`, `test_startup_quiz`,
`test_ase_saved_results_1705`, `test_registered_banner_1626` on `--nogui`. Reds met and what was
done: the three rows named above (1946 B6c, 1939 L2, 1940 Z3: brought up to date, then green,
`logs/family_display_3.out`), and two proofs of the new quiz questions whose command ran over
two lines (put on one line, then `test_startup_quiz` `ALL PASS (384 checks)`).

The family and the fences, LAST PASS, after the last change to a source or a suite
(`logs/final_display.out`, `logs/final_nogui.out`):
- display arm, the sixteen suites above (the new one among them) and `test_startup_quiz`,
  `test_issue_stamp`: `RESULT: 18/18 runs passed`
- `--nogui` arm, the same sixteen and `test_issue_stamp`, `test_home_isolation`,
  `test_startup_quiz`, `test_ase_saved_results_1705`, `test_registered_banner_1626`:
  `RESULT: 21/21 runs passed`
The load average was above 30 during this pass; nothing timed out. The full regression was not
run (the driver's).

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

`git status --short`:

```
 M src/ase.tcl
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M tests/headless/test_ase_campaign_form_follows_1940.tcl
 M tests/headless/test_ase_campaign_stop_and_front_1946.tcl
 M tests/headless/test_ase_campaign_while_running_1939.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1965-simulation-stop-stops-the-sessions-campaign-the-forms-stop-is-live-during-re-run-point-and-three-things-of-re-run-point.md
?? doc/claude/left_1915_batch/receipts/R7-K-fix.md
?? tests/headless/test_ase_campaign_stop_entries_1965.tcl
```
(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy before this item.)

Quiz: five questions (`campaign-simulation-stop`, `rerun-point-form-stop`,
`rerun-point-results-in-front` in the topic "A campaign under way"; `rerun-point-status-follows-table`,
`rerun-point-not-in-campaign` in "ASE-L during a campaign"). No existing question was made wrong.

## In the user's form

`start.sh` (the user's start line through `gated_xschem.sh` on a private display under openbox,
a copy of the settings with `num_threads=2`, the tree's own `tb_bandgap`, Tools > `Launch ASE-L`,
Session > `Load State`, the real simulator, two points over Temperature `27 27`); scripts in
`sc/`, raw lines in `logs/k*.txt`, pictures in `shots/`.

`sc/k2.tcl` at 1920x1080 (`logs/k2_1920.txt`) and at 1366x768 (`logs/k2_1366.txt`):
- Step 3, Simulation > `Stop` picked while `point 1 of 2 — running   (temp=27)`: the form reads
  `point 1 of 2 — running   (temp=27)   stop asked` at once, then `stopped after 0 of 2 — 0
  failed, 1 stopped`; `Status: Ready` on green, no line; the index file has `# stopped while it
  ran (shown as not run): shard-0001` and `shard-0001 27 - -`; the simulator had 2 threads.
- Step 6, `Re-run Point` of the first row with the form open: the form reads `point 1 of 2 —
  running again`, `Stop` is `normal`; Netlist and Run picked meanwhile: `Status: Error` and the
  sentence that names `Stop`, whole in view over the status bar in 2 text lines; the form's
  `Stop` pressed: `point 1 of 2 — running again   stop asked`; afterwards (in this first-pass
  run the form's line was what it had been, `2 of 2 done — 2 ran, 0 failed`; since the second
  pass it reads `stopped after 1 of 2 — 0 failed, 1 stopped`) `Stop` greyed, Campaign Results reads `1 of 2 points
  ran, 0 failed, 1 stopped while it ran (shown as -).` with the row `shard-0001 27 - -`, the
  session window `Status: Ready` on green with no line, the index file names the stopped point.
- Step 7, the form closed, Simulation > `Stop` picked while the point runs again: the same
  reading (stopped, `-`, `Ready`).
- Step 8, the point run again to its end: `2 of 2 points ran, 0 failed.`, `Ready` on green.
- Step 9, the axis set to one value and OK, the second row, `Re-run Point`: the sentence above
  the table (whole in view) and over the status bar (3 text lines, whole in view), `Status:
  Error`; nothing ran, the index file as it was.
- Step 10, Simulation > `Stop` with nothing running: `ase: no simulation running for this
  session`.

`sc/k3.tcl`, `Re-run Point` as a session's FIRST press (a new xschem, the table an earlier
session's, the session with no campaign set up):
- Unrepaired Tcl (`logs/k3b_1920.txt`): the first row is refused `ase: campaign has no point 0`,
  after the design window was made current and a netlist written.
- Repaired (`logs/k3_1920.txt`, `logs/k3_1366.txt`): `ase: this session has no campaign set up,
  so the table's point 1 cannot be run again: set the campaign up as it ran in Simulation >
  Campaign… and press OK (the table has 2 points), then press Re-run Point again`, above the
  table and over the status bar (2 text lines, whole in view), nothing netlisted.
- **The cure, followed by hand.** A first cut of the sentence did not name OK: with the axis
  added and the form left open the press was refused again (`logs/k3_1920_formopen.txt`). The
  sentence now says `and press OK`; with the axis added and OK pressed the point runs (25 s) and
  the window reads `Ready` on green.
- **Campaign Results in front** (`PROBE_SKIP2=1`, so that the measured press is the session's
  first routing). Unrepaired (`logs/k3c_1920.txt`): while the point runs, the schematic window is
  above Campaign Results, `Re-run Point` and `Close` wholly under it (133x32 of 133x32), and it
  stays so after the point. Repaired (`logs/k3d_1920.txt`): the schematic window comes above the
  session window, Campaign Results stays above it, the line and both buttons under no window.

`sc/k1.tcl` (`logs/k1_1920.txt`): the same as `k2` with tab work during the wait; see "New
defects" (the tab marked busy is item C's).

Pictures looked at: `shots/k3d_1920_during.png` (repaired: the schematic window above the session
window, Campaign Results above it with its line and buttons in view), `shots/k2_1366_nopoint.png`
(1366x768: the sentence over the status bar in three lines, whole). `shots/k3c_1920_during.png`
is the unrepaired press. The probes' run directories were removed after the runs (the logs and
pictures stay); no autosave file was left in the tree by any probe (`logs/start_*.out`).

## The states beside the item (COMMON.md, points 10, 30 and 32)

- **A second ASE-L session window** (row D11, and K3 without a window): its Simulation > `Stop`
  stops nothing of the first session and says it has no simulation running; its Netlist and Run
  is refused with the first session's name, the run directory and `Stop in that session's
  Simulation > Campaign…`, which is live; the sentence goes when the point has ended.
- **A campaign under way**: rows K1, K5, D1. **`Re-run Point` under way**: rows K2, D2, D3, D4,
  D7, D11.
- **The Campaign form closed, opened during the re-run** (row D3): opens with a live `Stop`.
- **A session with no campaign set up; a table of more points than the campaign** (rows D6,
  D6d; the probe `probe_neighbours.tcl`).
- **Tab work during the wait** (COMMON.md, point 30): this item adds no wait and does not touch
  `ase::campaign_wait`. Driven in the user's form (`sc/k1.tcl`): the stop works with another tab
  current; the busy mark is then left wrong by the wait (item C's repair; "New defects").
- **A box that asks** (item Q): `ase::ui::campres_front` puts back above Campaign Results what
  `ase::ui::camp_front_boxes` names (the window that holds the pointer's grab, and the box at the
  close), as the form does. Item Q had not changed that proc when read; a box it adds there is
  kept above Campaign Results too, since both call the one proc.
- **No display**: rows K and L run on the arm without a display; nothing new calls `winfo`,
  `raise` or `wm` before a window of the session is known (`ase::ui::camp_win`,
  `ase::ui::campres_win` answer nothing without one).
- **1366x768** under openbox: the suite's D rows and the user's-form probes.
- **An older index file**: nothing changed in how it is read or written.
- Not tried: a block one level down with the bench edited above, the autosave off, a read-only
  sheet, a run directory that cannot be written (this item writes no file and reads the sheet at
  no new moment: the netlist of `Re-run Point` is made where it was made before; the new refusal
  comes before it).

## What changed that nobody asked for / Decisions that are the user's

1. The form's line while a point runs again (`point 1 of 2 — running again`, then `   stop
   asked`; the table's figures at the end: the second pass). Chosen so that a live `Stop` does not stand beside
   `not running`. The other way: leave the line alone. The form is as wide as before (the line is
   shorter than a campaign's).
2. `Ready` on GREEN after a `Re-run Point` that ended well, where the bar read the grey resting
   `Ready` before (row Z3 of the 1940 suite moved). As after `Run Campaign` and after a stopped
   re-run (issue 1946). The other way: write the word only where it changes.
3. The status after `Re-run Point` follows the table whatever stood before: an `Error` of an
   earlier failed Netlist and Run of the session becomes `Ready` when the table has no failed
   point (as after `Run Campaign`). The other way: keep an `Error` the table did not cause.
4. A stopped re-run reads `-` (asked in the brief). Measured (`logs/probe_neighbours.out`): a
   re-run that FAILS writes the new exit code and `-` for the results (`shard-0002 2 1 - -`): the
   point's earlier results go when the run starts, as for every run. So the old row cannot be
   kept truthfully, and the `-` row with the name in the comment line (issue 1946) is kept.
5. The refusals name the form's `Stop` only (the card's words). Simulation > `Stop` now does the
   same and is nearer; the sentence could name it too.
6. A campaign of the session that a script started is stopped by Simulation > `Stop` too.
7. The sentence about a point the campaign does not have now comes BEFORE the design window is
   brought forward and a netlist is written (it came after both).
8. A session with no campaign set up gets its own sentence (the first row is refused there too,
   as before; `Run Campaign` is greyed in its form, so that cure is not named).
9. While a point runs again the session window's status word is not `Running`: it stays what it
   was (measured in the user's form, the same before). Not on the cards; not changed.
10. The sentence about a point the campaign does not have goes when its cause does (issue 1940's
    rule for the refusals of Campaign Results, `ase::ui::campres_lift`, a new kind `nopoint`):
    at OK of the form with the campaign set up as it ran, or when a row the campaign has is
    selected; the status word is then what it was before the press. The other way: it stands
    until `Re-run Point` is pressed again.
11. (Ruled and built in the second pass: an open Campaign form is brought forward during
    `Re-run Point`, as during a campaign.)
12. The line above the table says how to stop the point with the form OPEN too (the ruling asked
    for it with the form closed): one behaviour. The other way: only with the form closed.
13. Where Campaign Results would lie over the form's `Stop`, the form is put above Campaign
    Results (by the places of the button and the window); elsewhere Campaign Results is the upper
    one, as the card says. The other way: one fixed order.

## New defects met beside the item (not cured; both older, the same on the code before, and now
## the issue's Open 9 and 10)

- **`Re-run Point` of a row the session's campaign HAS, over a table of a larger campaign, cuts
  the table.** The index is written anew for the session's campaign: with a table of two points
  and a campaign of one, `Re-run Point` of the first row leaves a table of one row
  (`logs/probe_neighbours.out`, lines `a2`). The same on the code before. To see it: run a
  campaign of two points, set the axis to one value, OK, select the first row, `Re-run Point`.
- **Tab work during a point's wait leaves a tab marked busy** (item C's repair, in
  `ase::campaign_wait`): in the user's form, a new tab made and a sheet opened while a point ran
  again, then Simulation > `Stop` with that tab current: the new tab's mark read `-1`, the first
  tab could not be made current again, and the next `Re-run Point` said `ase: design tb_bandgap
  is not open in this window; Session > Design Window did not open it` (`logs/k1_1920.txt`,
  steps 7 and 8). The stop itself worked (the point stopped and read stopped). Item C's change
  must be joined before this state is tried again.

## What is left

- Nothing of the three cards, and nothing of the second pass's six points, is left unbuilt
  (point 3 needed no change: measured, and held by a row).
- For the join with item C: `ase::ui::do_stop` now ends a campaign's wait from the session
  window, so the busy mark of `ase::campaign_wait` is reached from one more door; drive "a new
  tab, a sheet opened, Simulation > `Stop` with that tab current, then `Re-run Point`" on the
  joined code (`sc/k1.tcl` does it).
- A look on the user's own screen for "Campaign Results stays in front" (the stacking is a window
  manager's; measured under openbox only).
- The two defects under "New defects" are not cured.
- Issue number 1965 is used. `NUMBERING.md` is not edited.
