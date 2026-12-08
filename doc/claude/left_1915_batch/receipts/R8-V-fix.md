# R8-V: Waveform Viewer: the doors nobody drove (issue 1987)

**Procs changed:** `wviewer::reload` (src/wave_viewer.tcl), `ase::ui::auto_plot` (src/ase_window.tcl; its
branch with no output ticked only: two lines before the `if`, one line changed inside it).
**Procs added:** `wviewer::follow_due`, `wviewer::follow_was`, `wviewer::follow_moved` (src/wave_viewer.tcl,
after `wviewer::run_follow`). No C function. No argument list changed.
**Pass 2 (after the second reader), procs changed:** `wviewer::strips_follow`, `wviewer::rawbar_load`
(src/wave_viewer.tcl), `ase::ui::dp_finish`, `ase::ui::pd_finish` (src/ase_window.tcl). None added; no
argument list changed; `ase::ui::auto_plot` and `wviewer::trace_yunit` not touched in pass 2. The last
state is in `## Pass 2` at the end; the sections before it are the first cut's record, corrected where the
second reader found them wrong.

Card `strips-follow-at-doors-nobody-drove` -> `measure`. Base `7d7b1da00`. Not committed.

## What is built

### The measurement, before anything was changed (the card's steps, in the user's form)

The user's start line on a scratch copy of the workarea (`/home/analog/gbs15/R8/V/start.sh`: run.sh's exec
line through `tests/headless/gated_xschem.sh`, private Xvfb 1920x1080 with openbox, a copy of the user's
settings with `num_threads=2`), bench `test_ac`, Tools > `Launch ASE-L`, Session > `Load State`,
`ngspice_state1`, Simulation > `Netlist and Run` with the real simulator. A transient plotted; Graph >
`Add Graph` twice; a trace by hand on each new strip (`minus`, `out`); the axis menu's `Log X` on the second
(the user's own kind). Records: `/home/analog/gbs15/R8/V/logs/*.txt` (scenarios `m1.tcl`, `m2.tcl`, `m3.tcl`,
helpers `mlib.tcl`).

| door | record | what the strips showed on `7d7b1da00` | verdict |
|---|---|---|---|
| Results > `Select…`, saved AC result `acres`, `Select` | `m1_button.txt` step 4 | nothing plotted, every strip as it was (traces kept on the transient) | follows the ruling of issue 1780; no change |
| ...then the plot button `~` | `m1_button.txt` step 5 | ASE-L's strip and the hand's strip logarithmic `0 .. 12` (decades), the user's strip logarithmic, mark kept | already follows; no change |
| ...then Ctrl-R in the viewer (the key the dialog's sentence names for this state) | `m1_ctrlr.txt` step 5 | **`g0 {out minus} X 1 .. 1e+12 logx=0`, `g1 {minus} X 1 .. 1e+12 logx=0`** over the AC result; `g2` (user's Log X) logarithmic | **the card's picture: repaired** |
| ...then `~` with no output ticked for plotting | `m1_noticked_old.txt` step 5 (the Tcl of `7d7b1da00` as share directory) | **`g1 {minus} X 1 .. 1e+12 logx=0`** over the AC result | **the card's picture: repaired** |
| a campaign, two points (Temperature 27 85) of the AC analysis, over the transient plot | `m2_old.txt` step 2 | "the viewer shows EXACTLY WHAT IT SHOWED ; undo list as it was" | plots nothing; no change |
| Campaign Results > `Re-run Point` (row 2) | `m2_old.txt` step 3 | the same | plots nothing; no change |
| a point's results file as Path in Results > `Select…`, `Select`, `~` | `m2_old.txt` steps 4, 5 | the hand's strips logarithmic `0 .. 12` | already follows; no change |

Which door plots a campaign's point: none. `ase::campaign_step` runs a point with the callback
`ase::campaign_woke`, not `ase::ui::run_finished`; no proc of the campaign or of Campaign Results calls the
viewer (the form has `Export…`, `Re-run Point`, `Close`). The first `m2` run on the unrepaired code stopped
at a disabled `Run Campaign` (the bench named no run directory); the run with a run directory was made on
the repaired copy (`m2.txt`) and then, as the LAST probe of the item, with the Tcl of `7d7b1da00` as share
directory (`m2_old.txt`, its first line says `share=oldsrc`): the same words in both. So for these two doors
the measurement on the unrepaired code was written down AFTER the repair, not before it; no proc of the
campaign is changed.

### The cause and the repair

`wviewer::run_follow` (issue 1971) was called only at the end of `ase::ui::auto_plot`, once rows are in.
`wviewer::reload` (Ctrl-R, File > `Reload`) and the branch of `ase::ui::auto_plot` with no row ticked bring
every waveform to the result (`wviewer::hold_release`, `wviewer::attach_raw`) and fill no strip, so nothing
asked the rule. Now both ask what the waveforms show before the load (`wviewer::follow_was`:
`wviewer::shown_types` in the viewer's context) and, when the load read and a waveform showed another
analysis than the one now in view (`wviewer::follow_due`, pure), call the one rule with no strip filled
(`wviewer::follow_moved` -> `wviewer::run_follow $token {}`). No second rule: the three new procs hold no
strip logic. No undo step (Ctrl-R took none before). No sentence added or changed.

After, in the user's form: `m1_ctrlr_new.txt` (`g0`, `g1` `X 0 .. 12 logx=1`, `g2 logx=1 by=user`, depth
`5 0` before and after), `m1_noticked_new.txt` (`g1 X 0 .. 12 logx=1`), `m1_button_new.txt` (as before).

### `u` after each (COMMON.md point 6), `m1_ctrlr_new.txt` steps 6 and 7

Hand list after Ctrl-R (which is no step): `u` 1 the axis menu's Log X; `u` 2 and 3 the two Add Graph;
`u` 4 and 5 the two plot steps ("press u again: plot step, no change"); `u` 6 nothing. The product walks
exactly that, the same presses as on the code before (`m1_ctrlr.txt`). After `u` 1 the strips stand on the
axis of that edit's time (linear over the AC result): the picture of the card "`u` and `U` across a run",
which the user answered to leave; not changed here.

### Rows: `tests/headless/test_wave_follow_at_reload_1987.tcl` (both lists, before the last entry)

Seen red with the Tcl of `7d7b1da00` as share directory
(`XSCHEM_SHAREDIR=/home/analog/gbs15/R8/V/oldsrc … run_suites.sh`, `logs/suite_old_disp.log`:
`RESULT: 8 FAILED (6 passed)`):

- FR1 (both arms) red: `wviewer::follow_due` did not exist.
- FR2 x3 (both arms) red: the doors' text.
- FV2 red: `{1 ac {0 0 1} {- - user} {{1 1e+06} {1 1e+06}} {1 0}}`: the AC result on a linear X.
- FV3 red through its first element (the strips were never logarithmic).
- FV5 red: `{{0 0 1} ac {0 0 1} … {{1 1e+06} {1 1e+06}} {1 0}}`.
- FV6 red: after `U` the strips read `{0 0 1}`.
- FV1 (the door plots nothing), FV4 (a reload of the same analysis moves no axis) and the
  "no background error" rows are guards: green before and after.

### Other papers

- Issue file `doc/claude/issues/1987-waveform-viewer-strips-follow-at-a-reload-that-brings-another-analysis.md`
  (`tclsh tests/headless/issue_stamp.tcl` -> `ISSUE-STAMP: ok (0 problems)`).
- Two pointer sentences in issue 1971's Limits (its limit "a reload … leave the strips as before" now has an
  exception).
- One tip-of-the-day question, `wv-reload-of-another-analysis-follows-the-axis`, topic
  `Waveform viewer strips` (one thing a designer notices). The question of issue 1971
  (`wv-strip-a-run-leaves-follows-the-axis`) stays true as written.

### Runs

All through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh`
(`SUITE_TIMEOUT=600`), one suite at a time; logs in `/home/analog/gbs15/R8/V/`.

**Without a display** (`fam_nogui.log`, the whole family: the 48 registered `test_wave_*` suites, mine among
them, `test_ase_plot_outputs`, `test_ase_saved_results_1705`, and the fences `test_issue_stamp`,
`test_home_isolation`, `test_startup_quiz`, `test_registered_banner_1626`): `RESULT: 51/53 runs passed (1 skipped)`
at the first run (the skip is `test_wave_viewer_geometry`, which says it needs a display).
The two reds were made by this change and are repaired:

- `test_wave_grid`, row GX9 (`auto_plot's zero-rows branch … guarded by !$run, the kept traces put back`):
  my first cut put two lines between the `if` and `wviewer::hold_release $key`. The two lines now stand
  before the `if`; the row is unchanged.
- `test_startup_quiz`, rows A1 and A2: the new question was a false statement under kind `shipped`
  (`kind 'shipped' and ok 'false' contradict each other`). It is kind `myth` now.

After both repairs, the LAST step without a display (`pri_nogui.log`, `RESULT: 9/9 runs passed`):
`test_wave_grid` ALL PASS (512 checks), `test_startup_quiz` ALL PASS (417 checks),
`test_wave_follow_at_reload_1987` ALL PASS (4 checks, and its `skip:` line for FV1 to FV6),
`test_ase_plot_outputs` ALL PASS (131 checks), `test_wave_reload_1766` ALL PASS (8 checks),
`test_issue_stamp` ALL PASS (102 checks), `test_registered_banner_1626` ALL PASS (10 checks),
`test_home_isolation` ALL PASS (123 checks), `test_ase_saved_results_1705` ALL PASS (79 checks).
The other 46 suites of the family were NOT run again without a display after the two repairs (one moved
two lines of `ase::ui::auto_plot`, the other changed one word of the quiz bank).

**With a display** (private Xvfb 1920x1080, openbox):

- before the GX9 repair (`fam_disp.log`, stopped): `test_wave_ac_axes`, `test_wave_add_graph_undo`,
  `test_wave_axes_dialog_1927`, `test_wave_axis_menu`, `test_wave_axis_undo_and_follow_1971`,
  `test_wave_axis_zoom`, `test_wave_casemode`, `test_wave_clear_all`, `test_wave_crossdb_trace`,
  `test_wave_cursor_crossdb`, `test_wave_drag_preview`: ALL PASS, eleven of eleven.
- after it (`pri_disp.log`): `RESULT: 8/8 runs passed`: `test_wave_follow_at_reload_1987` ALL PASS (14 checks),
  `test_wave_reload_1766` ALL PASS (43 checks), `test_wave_grid` ALL PASS (766 checks),
  `test_ase_plot_outputs` ALL PASS (295 checks), `test_wave_empty_strip_and_undo_1945` ALL PASS (70 checks),
  `test_ase_saved_results_1705` ALL PASS (92 checks), `test_wave_viewer` ALL PASS (535 checks),
  `test_wave_overlay_latest_1780` ALL PASS (801 checks).
- the rest of the family with a display (`pri_rest.log`): NOT RUN. The other suites of the family
  (the registered `test_wave_*` suites after `test_wave_drag_preview` in the alphabet that are not named
  above) were not run with a display by me.

**The new suite**: red on the Tcl of `7d7b1da00` with a display (`logs/suite_old_disp.log`, 8 FAILED, 6
passed), ALL PASS (14 checks) with a display and ALL PASS (4 checks) without, before and after the GX9
repair, and once with `--logdir` after it (`new_logdir.log`: ALL PASS (14 checks)); no row of it reads
what the Command window was told.

**In the user's form** (`logs/`): `m1_button` (old), `m1_ctrlr` (old), `m1_noticked_old` (old Tcl as share
directory), `m2` (first try, stopped at the disabled `Run Campaign`), then on the repaired copy
`m1_ctrlr_new`, `m1_noticked_new`, `m2`, `m1_button_new`, and last `m2_old` (old Tcl). Each printed the status word after every run
(`Status: Ready` throughout), no autosave file was left in the scratch workarea, and the copy's
`git status` did not grow. Then the states beside the item, on
the repaired copy (`m3.txt`): the door with a SECOND TAB of the viewer in view and a SECOND SUBWINDOW in the
first tab. Ctrl-R in the second tab: its strip took the logarithmic X (`g0 {out} X 0 .. 12 logx=1`); back in
the first tab all four strips, the one of the second subwindow included, stood on `X 0 .. 12 logx=1`, the
user's strip with its mark (`by=user`); `u` there took the last edit of that tab (Graph > `New SubWin`) and
the strips came back on the axis of that edit's time, the left card's picture. The last step of `m3` (Ctrl-R
with a run under way) was NOT driven: see F2. Not run: the Ctrl-R door at 1366x768 (no form and no sentence
changes).

### Files (`git status --short`)

```
 M doc/claude/issues/1971-waveform-viewer-axis-menu-undo-a-press-that-shows-nothing-units-typed-y-and-the-strips-a-run-leaves.md
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M src/wave_viewer.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1987-waveform-viewer-strips-follow-at-a-reload-that-brings-another-analysis.md
?? doc/claude/left_1915_batch/receipts/R8-V-fix.md
?? tests/headless/test_wave_follow_at_reload_1987.tcl
```
(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy as given.) `NUMBERING.md` not edited;
number 1987 is used.

## Gaps I know of

- **The family on the display arm is not whole.** The machine's load average stood at 41 to 47 while it
  ran (other agents' jobs): the first eleven suites of the family passed, the twelfth
  (`test_wave_empty_strip_and_undo_1945`, which runs the simulator) had used 10 s of processor time in 247 s
  when the chain was stopped (by its session id, mine). What ran after that, in order of nearness to the
  change, is under "Runs"; a suite of the family not listed there as run with a display was NOT run with a
  display by me. The driver's full regression is the first whole display arm.
- **"The registered suites of every file you touch"** (COMMON.md point 25) would be every suite of
  `src/ase_window.tcl`: not run. Run: the family the brief names, and the fences of point 15.
- **Doors read, not driven BY ME in the first cut**: a results file picked by hand in the viewer's own bar
  (`wviewer::rawbar_load`), and a Direct Plot made while a result of another analysis is selected
  (`ase::ui::dp_finish`). The second reader drove both (`/home/analog/gbs15/R8/Vv/logs/p2_a.txt`, parts C1
  and C2): both showed the old picture. Repaired in pass 2.
- **Ctrl-R after a point's results file picked by Path** was not driven separately: it is the same proc
  (`wviewer::reload` with the dialog's note) as the saved result's, which was.
- **1366x768**: not driven. No form gains a line and no sentence changes.
- **States beside the item** (COMMON.md points 10, 32, 39): driven: a second tab of the viewer and a second
  subwindow (`m3.txt`, under "Runs"). Ctrl-R with a run under way: not driven by me; DRIVEN BY THE SECOND READER
  (`/home/analog/gbs15/R8/Vv/logs/p5_a.txt`, part `D1_100_viewer`): with the keyboard in the viewer and
  `Status: Running` the reload says its refusal and nothing moves. Not tried: a second ASE-L session window (the
  change puts up and takes down no line, so there is nothing for the other window to show; not measured), a
  campaign under way while Ctrl-R is pressed (`wviewer::follow_was` asks the viewer's context, which a busy
  editor refuses: then nothing follows and the reload is as before; read, not driven), a state saved by an
  older build (a Log X stored there carries no mark of the user: it is kept at a reload of the same analysis
  and follows at a reload that brings another analysis, as it does at a run's plot since issue 1971; read,
  not driven), no display (rows FR1, FR2 and the family's arm without a display).
- **An older session log** replays `wviewer::reload` with the follow (issue 1987, Limits): not replayed.
- **What changed that nobody asked for**, measured against `7d7b1da00`: (1) at Ctrl-R ASE-L's own strips
  follow too, not only the hand's (they showed the same wrong picture); (2) a Ctrl-R on a file that no longer
  holds the analysis shown (the reload's own fallback, issue 1780) now also turns the strips to the axis of
  the analysis read. Both are the rule the user confirmed, at a door that did not ask it; both are in the
  issue file (Open 1 and 2).

- **The probe folder** `/home/analog/gbs15/R8/V/` keeps a scratch copy of the workarea (`wa`), the Tcl of
  `7d7b1da00` as a share directory (`oldsrc`) and two campaign run directories (35M in all), for the second
  reader; they can go when the item is read.

## Findings

### F1 (low, older than this item): a caught error at every session start
`::errorInfo` reads `can't unset "fszshown(<session>,1)": no such variable … unset fszshown($token,$k)`
at the end of every scenario, on the code before and after (`m1_button.txt`, `m1_ctrlr.txt` last lines). It
is caught (no background error box, the join's `bgerror` recorded none). Not on this item's path; not cured.

### F2 (beside this item; what it is was found by the second reader): a box `Run circuit simulation?`
THE BOX IS THE SCHEMATIC WINDOW'S SIMULATE KEY, nothing of this item: with the workarea's Cadence-style
settings (`cadence_compat` 1) Ctrl-R in the schematic window is xschem's own Simulate, which asks
`Run circuit simulation?` (`no_ask_simulate` 0, the default). My probe pressed Ctrl-R within the first
moments after Simulation > `Netlist and Run`, when the keyboard can be in the schematic window
(`verify8_V.md`, "The box"; the reader's `p5`, both trees). What I wrote at the time:
In `m3`, after Results > `Select…` of the saved result, Ctrl-R, a change of tab in the viewer and five
presses of `u` there, the ASE-L menu's Simulation > `Netlist and Run` (invoked by the probe, as in every
run before it) put up a box `Run circuit simulation?` with `OK` and `Cancel` and waited
(`/home/analog/gbs15/R8/V/logs/m3_stuck.png`; the probe was ended by its process number). The same entry
started the run with no box in every other step of every scenario. Whether a hand meets it, and which state
asks it, was not looked into; nothing of this change is on the path of a run's start.

### F3 (for the user, not a defect of this item): no door plots a campaign's point
Measured (`m2.txt`): a campaign and `Re-run Point` leave the viewer exactly as it was. A point is shown only
by its results file typed or browsed as Path in Results > `Select…`. Issue 1987, Open 4.

## What the driver must decide

1. Whether the narrowing stands: only a load that brings a waveform to ANOTHER analysis follows; a reload
   of the same analysis moves no axis (issue 1987, Open 1). The alternative is every Ctrl-R.
2. Whether the display arm of the whole wave family must be seen green before the join (it was not whole
   here: load average 41 to 47), or the full regression is enough.
3. (Settled.) The two doors I had read and not driven (the viewer's bar, Direct Plot under another
   analysis) were driven by the second reader: both showed the old picture; ruled REPAIR; repaired in pass 2.
   "No door plots a campaign's point" is a card (issue 1987, Open 4).
4. `ase::ui::auto_plot` is changed in its branch with no output ticked: if another item of the round changes
   that proc, the join keeps row GX9 of `test_wave_grid` (the `if` is followed at once by
   `wviewer::hold_release $key`) and row FD3 of `test_wave_axis_undo_and_follow_1971` (the proc ends with
   the call of `wviewer::run_follow`).

## Pass 2

After the second reader (`/home/analog/gbs15/driver/verify8_V.md`: 1 HIGH made by the first cut, 2 MEDIUM,
2 LOW) and the driver's rulings (`/home/analog/gbs15/R8/rulings8_V.md`). Started 01:05 on 8 December 2026.
Not committed. Procs changed in this pass: `wviewer::strips_follow`, `wviewer::rawbar_load`
(src/wave_viewer.tcl), `ase::ui::dp_finish`, `ase::ui::pd_finish` (src/ase_window.tcl). No proc added, no
argument list changed. `ase::ui::auto_plot` is as the first cut left it (`wviewer::hold_release $key` right
after the `if`, the proc's last line where it was); `wviewer::trace_yunit` not touched.

### Per ruling

**F1 REPAIR (every strip EMPTY after Ctrl-R when the user's strip carries a typed X): done, at the root.**
`wviewer::strips_follow`: a strip that follows takes the X window of a strip of that kind in its subwindow
only when THIS plot filled that strip (its index is in `filled`); otherwise its X is automatic, the whole
range of the data. The reader's tried cure (`Vv/curesrc`) was read against the proc and is the same one
condition; nothing else of it was taken. It cures the reload, `~` with nothing ticked and the run's door
into another subwindow (issue 1971's) at once. Rows, each RED on the tree as handed back (its Tcl rebuilt
as a share directory, `/home/analog/gbs15/R8/V/hb/src`: `7d7b1da00` plus the reader's `Vv/src.diff`;
`logs/p2suite_hb_disp.log`, `RESULT: 11 FAILED (23 passed)`):

- FO1 (both arms, the pure rule; a transient brought to AC, nothing filled): red `{1 -9 -8 -}` twice (the
  typed range copied), now `{1 {} {} -}`.
- FO2 (both arms; AC brought to a transient): red `{0 1e3 1e6 -}`, now `{0 {} {} -}`.
- FO3 (both arms; a plot that filled a strip of a SECOND subwindow): red `{1 -9 -8 -}` in the first.
- FO4 (both arms; a guard, green before and after): a strip beside the one the plot filled still takes
  that strip's window (issue 1971 as built).
- FV7 (display; Graph > `Axes...` X `1e-9 .. 1e-8` typed on the strip of the user's Log X, `Select` of the
  AC row, a real Ctrl-R): red `{{-9 -8} {-9 -8}}` drawn on the two plain strips, now `{{0 6} {0 6}}` with
  an automatic window in the model; the user's strip `{-9 -8}`, mark kept. Its second check: `~` with
  nothing ticked AFTER that Ctrl-R moves nothing.
- FV8 (display; the other direction: AC in view, `Linear X` in the axis menu and X `1e3 .. 1e6` typed,
  `Select` of the transient row, Ctrl-R): red `{{1000 1e+06} {1000 1e+06}}`, now `{{0 1e-08} {0 1e-08}}`.
- FV9 (display; that typed X, `~` with nothing ticked): red `{{-9 -8} {-9 -8}}`, now `{{0 6} {0 6}}`.
- FV10 (display; the RUN's door driven as a run that ends, `ase::ui::run_finished`: a transient plotted
  by a run, two strips by hand, the typed X, Graph > New SubWin, an AC run that ends): red
  `{{-9 -8} {-9 -8}}` on the first subwindow's plain strips, now `{{0 6} {0 6}}`.

The reader's probes against the repair, in the user's form (records `/home/analog/gbs15/R8/V/logs/`):
`p6_r.txt`: after Ctrl-R onto the AC result `g0`, `g1` read `X 0 .. 12 logx=1` with the curves
(`Y 0.31 .. 110`, `1 .. 1.1`), layout `{1 {} {} -} {1 {} {} -} {1 -9 -8 user}`; the other way
`X 0 .. 1e-07 logx=0`, layout `{0 {} {} -} {0 {} {} -} …`. `p7_r.txt`: after the AC run into the second
subwindow the first subwindow's `g0`, `g1` read `X 0 .. 12 logx=1` with the curves. `p10_r.txt`: `~` with
nothing ticked, `g1 X 0 .. 12 logx=1`, `Y 1 .. 1.1`. The user's own strip `g2` stays `X -9 .. -8` and empty
over the AC result in all three, as on the code before (the reader's O2; in the issue's Limits).

**F2 REPAIR (two more doors): done, by the call alone, through the same three procs.**

- The viewer's bar, `wviewer::rawbar_load`: `wviewer::follow_was` before the pins come off,
  `wviewer::follow_moved` after its rebuild. Row FV11 (red on the tree as handed back:
  `{0 0 1}` on `{{1 1e+06} {1 1e+06}}`; now `{1 1 1}` on `{{0 6} {0 6}}`, the user's mark kept, no undo
  step). `p2_r.txt` part C1: `ac.raw` over the transient, the plain strips `X 0 .. 9 logx=1`, the strip the
  user set to Linear X stays linear.
- Direct Plot, `ase::ui::dp_finish`: `wviewer::follow_was` before its keep, `wviewer::follow_moved` after
  a load that read, BEFORE the plot's undo point is taken, so `u` of the plot takes out the nets alone.
  Row FV12 (a SAVED AC result selected over the transient, as in the reader's probe; with a results file
  that holds both analyses a Direct Plot reads the one the session plots and nothing is owed): the
  sentence `Direct Plot: the result read is of another analysis, so 3 traces kept on an earlier run show
  it again.` is said once, as before, and is true to what is drawn: every strip but the user's reads
  `{1 {0 6}}` (red: `{0 {1 1e+06}}`); then `u`: one trace fewer, the strips still `{1 1 1}` on
  `{{0 6} {0 6}}`, depth `{1 1}`. `p2_r.txt` part C2: the strips that were there read `X 0 .. 12 logx=1`.
- **One thing beyond the ruling's two doors, for the driver to keep or take out: Plot Difference**
  (`ase::ui::pd_finish`), the sibling the reader named ("reads the result the same way: read, not
  driven"). It has the same two lines at the same two places as Direct Plot; row FV13 drives it on the
  fixture (red on the tree as handed back: `{0 {1 1e+06}}`, now `{1 {0 6}}`). It was NOT driven in the
  user's form by anybody. To take it out: the two hunks of `ase::ui::pd_finish` and row FV13.

**F3 KEEP (a typed X on a strip that follows is dropped, and the way back does not bring it): nothing
built.** In the issue's Limits in plain words and as Open 6 (the card: a typed X per analysis, brought
back on the way home). Whether `u` brings it back, measured by the reader in the user's form
(`Vv/logs/p4_a.txt`, `u #1`: `g1 X 2e-08 .. 6e-08` again, with every strip as at the time of the user's
last edit and that edit gone) and pinned by row FV14 on the fixture: typed `2n .. 6n`, Ctrl-R onto AC
`{0 6}`, the way back `{0 1e-08}`, `u` `{2e-09 6e-09}` with the Log X of the other strip taken back, depth
`{1 1}`. FV14 is a pin: green on the tree as handed back too.

**F4 REPAIR (rows): done.** The rows for F1 and F3 above; a strip in a second subwindow (FO3, FV10); `~`
with nothing ticked after a Ctrl-R (FV7, second check); FV6 has a second check that reads what the strips
SHOW after the first `u` (`{0 0 0}` on `{1 1e+06}`: linear over the AC result, the left card's picture).
The three FR2 checks that read source text are OUT, and no row of the suite reads the text of a source
line any more. What holds each claim now:

- "Ctrl-R asks before it lets the kept waveforms go and acts once the result is read": FV2 (the waveforms
  the dialog's `Select` kept on the transient follow at a real Ctrl-R).
- "the plot button with nothing ticked does the same, and only when the load read": FV5, and a new check
  of FV5 that DRIVES the second half (the file written again with the transient alone after the `Select`
  of its AC row: the press reads nothing and every strip shows what it showed).
- "one rule, no strip logic of its own": FV2 and FV7 (the user's kind and its typed window stay) and the
  FO rows on `wviewer::strips_follow` itself.
- Rows GX9 of `test_wave_grid` and FD3 of `test_wave_axis_undo_and_follow_1971` are not changed and green.

**F5 REPAIR (papers): done.** This receipt: finding F2 says what the box is; Gaps say the reader drove
Ctrl-R under a run and the two doors; decision 3 is settled. Issue file: "Its unit and its Log Y stay, and
so does a Y range the user typed or zoomed; any other Y is fitted to the new data by the load, as before";
the two doors are in the table of what was measured, and Open 3 says "driven by the second reader: both
show the old picture on the code before" and then what was repaired; Limits name the typed X, the
user's own strip, the run under way, the schematic's Simulate key and the noise result. The stamp line's
`open=` is 7. The quiz question's `why` names the bar and Direct Plot and "the whole range of the data";
its proof gained three clauses (the two doors and the pure rule on a typed X).

### Rows of other suites that stated the old picture at Direct Plot, brought along

Found by the display arm of this pass (both suites were green before the F2 repair and red after it, for
the reason the ruling repairs):

- `test_ase_replace_keeps_1765`, RK28, five checks in three places of its text (the first Direct Plot of
  the group; then, run once for `direct` and once for `difference`, the check after the plot and the check
  after `u` and Ctrl-R): they expected "the two strips that were there on their linear one (1 to 1e6)",
  `{1 0 0}` on `{{0 6} {1 1e+06} {1 1e+06}}`. They now expect `{1 1 1}` on `{{0 6} {0 6} {0 6}}`, and
  `{{0 6} {0 6}}` after `u` and Ctrl-R; the row texts say "since issue 1987". Nothing else of the suite
  is changed.
- `test_wave_overlay_latest_1780`, OV36, one check (a Direct Plot under a saved AC result): row A's strip
  was expected at `{0 1.0 1000000.0}` beside the net's `{1 0.0 6.0}`; now `{1 0.0 6.0}`.
- The two `difference` checks of RK28 stand on the Plot Difference hook: if the driver takes that hook
  out, those two go back to their old expectation.

### Left, and why

- **Kept by ruling, not built**: the narrowing (a Ctrl-R of the same analysis moves nothing); a campaign's
  point and `Re-run Point` plot nothing; the nine older things of the reader's list (O1 to O9).
- **Plot Difference in the user's form**: not driven BY ME (row FV13 only); DRIVEN BY THE SECOND READER by
  its gesture, both ways (`verify8_V.md`, "Closing read of pass 2", point (a); `Vv/logs/q1_d.txt` against
  `q1_b.txt`): by its key Alt-Shift-D (the transient, AC in view, the saved transient selected, two clicks
  on wires) and for the AC analysis by `ase::plot_difference_for_current ac` and the two clicks; the door
  showed the old picture on the code before in both directions and follows now. **The viewer's bar and
  Direct Plot**: by the command their gesture ends in (`p2_r.txt`), and by their own gestures (`m4.txt`,
  `m4b.txt`, and the reader's `q1_d.txt`).
- **A strip that follows at a load no longer joins the window of a neighbour that stands zoomed on the
  analysis in view** (that neighbour was not filled by this load): it shows the whole range. It is what
  the ruling says; a designer could notice it under Shared X. Issue 1987, Open 7.
- **1366x768**: no form, box or sentence is changed by this pass; not driven again.

### Runs of pass 2

All through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh`,
one suite at a time; on the display arm each suite in a run of its own (its own throwaway HOME), private
Xvfb 1920x1080 with openbox. Logs in `/home/analog/gbs15/R8/V/` (`p2_nogui.log`, `p2_disp.txt` with
`logs/p2d_<suite>.log`, `p2_more_disp.txt` with `logs/p2m_<suite>.log`, `p2_last_nogui.log`). The load
average stood at 13 to 21 until 01:30, at 38 to 48 from 01:31 to 01:42, and at 15 after.

**The new suite**: with a display ALL PASS (34 checks); without, ALL PASS (5 checks) and its `skip:` line
(FV1 to FV14 need a display). On the Tcl of the tree as handed back: with a display `11 FAILED (23 passed)`
(`logs/p2suite_hb_disp.log`: FO1, FO2, FO3, FV7, FV8, FV9, FV10, FV11, FV12 twice, FV13), without
`3 FAILED (2 passed)` (`logs/p2suite_hb_nogui.log`: FO1, FO2, FO3).

**Without a display, after the repairs** (`p2_nogui.log`): the 47 registered `test_wave_*` suites
(`test_wave_markers` left out), every registered suite that names `ase::ui::dp_finish`,
`ase::ui::pd_finish` or `wviewer::rawbar_load`, the suites the driver named and the fences:
`RESULT: 62/62 runs passed (8 skipped)`; the eight say they need a display (`test_sod_colours_1906`,
`test_sod_pick_no_select_0204`, `test_sod_rect_1902`, `test_sod_take_back_1903`, `test_ase_log_seam_0207`,
`test_cmdmode_descend_0201`, `test_select_label_text_1904`, `test_wave_viewer_geometry`).
**The last step of the pass, after the rows of the two other suites were brought along and the quiz
question changed** (`p2_last_nogui.log`, `RESULT: 21/21 runs passed`): `test_wave_follow_at_reload_1987`
(5), `test_ase_replace_keeps_1765` (78), `test_wave_overlay_latest_1780` (167), `test_ase_bus_bits_0159`
(23), `test_ase_hier_pick_0161` (22), `test_ase_hier_plot_0168` (31), `test_ase_locked_wire_pick_0160` (17),
`test_ase_persist` (64), `test_ase_probe_deck_1724` (230), `test_ase_sod_case` (53),
`test_selection_dim_1769` (34), `test_ase_window` (72), `test_wave_grid` (512),
`test_wave_axis_undo_and_follow_1971` (30), `test_results_select` (378), `test_ase_plot_outputs` (131),
`test_ase_saved_results_1705` (79), `test_issue_stamp` (102), `test_home_isolation` (123),
`test_startup_quiz` (417), `test_registered_banner_1626` (10).

**With a display, one at a time** (`p2_disp.txt`), the suites the driver named and every registered suite
that names one of the three procs, ALL PASS unless said: `test_wave_follow_at_reload_1987` (34),
`test_wave_axis_undo_and_follow_1971` (68), `test_wave_ac_axes` (67), `test_wave_subwindows` (610),
`test_wave_viewer` (535), `test_wave_grid` (766), `test_wave_reload_1766` (43), `test_results_select` (378),
`test_ase_plot` (161), `test_ase_plot_outputs` (295), `test_ase_plot_difference_1727` (209),
`test_ase_saved_results_1705` (92), `test_wave_undo_view_1781` (50), `test_wave_modes` (489),
`test_wave_clear_all` (76), `test_wave_crossdb_trace` (130), `test_wave_sigbrowser_digital` (82),
`test_wave_sigbrowser_i1315` (192), `test_wave_sigbrowser_i14` (109), `test_sod_colours_1906` (47),
`test_sod_pick_no_select_0204` (75), `test_sod_rect_1902` (52), `test_sod_rect_toggle_1907` (36),
`test_sod_take_back_1903` (35), `test_ase_current_repair` (54), `test_ase_cosim` (342),
`test_ase_log_seam_0207` (49), `test_ase_terminal_pick_1724` (272), `test_cmdmode_descend_0201` (130),
`test_pin_marker_1724` (151), `test_select_label_text_1904` (12), `test_wave_add_graph_undo` (32).

- `test_ase_replace_keeps_1765`: `5 FAILED (269 passed)`, the five checks of RK28 that stated the old
  picture; after they were brought along, ALL PASS (274 checks) (`p2_more_disp.txt`).
- `test_wave_overlay_latest_1780`: `1 FAILED (800 passed)`, OV36; after it was brought along, ALL PASS
  (801 checks).
- `test_wave_empty_strip_and_undo_1945`: `TIMEOUT … (after 400s)` at 01:28 to 01:35 while the load
  average stood at 42 to 48 (the suite runs the simulator, niced; the same was seen in the first cut);
  rerun once, as COMMON.md point 22 says, at a load average of 15: ALL PASS (70 checks) in 92 s
  (`p2_more_disp.txt`).
- Nine more registered suites that drive the doors by another name (`dp_queue`, `ase::ui::direct_plot`,
  `plot_difference`, `ase::ui::plot_outputs`, the reload), found by a grep of the registered suites:
  with a display ALL PASS: `test_ase_bus_bits_0159` (43), `test_ase_hier_pick_0161` (22),
  `test_ase_hier_plot_0168` (31), `test_ase_locked_wire_pick_0160` (17), `test_ase_persist` (172),
  `test_ase_probe_deck_1724` (230), `test_ase_sod_case` (53), `test_selection_dim_1769` (92),
  `test_ase_window` (392) (`p2_more_disp.txt`); without a display they are in the last step above.
- **The rest of the wave family with a display** (the display arm was cut after its first 35 suites when
  the load average went to 48, and taken up again at 15: `p2_rest_disp.txt`), 31 of 31 PASS:
  `test_wave_axes_dialog_1927` (220), `test_wave_axis_menu` (69), `test_wave_axis_zoom` (371),
  `test_wave_casemode` (134), `test_wave_cursor_crossdb` (93), `test_wave_drag_preview` (94),
  `test_wave_empty_strips` (98), `test_wave_expr_reattach_1734` (76), `test_wave_fit_zoom_undo_1922` (161),
  `test_wave_hilight` (196), `test_wave_legend` (79), `test_wave_sigbrowser` (373),
  `test_wave_sigbrowser_0312` (69), `test_wave_sigbrowser_0315` (28), `test_wave_sigbrowser_0318` (17),
  `test_wave_sigbrowser_0319` (35), `test_wave_sigbrowser_2pane` (108), `test_wave_sigbrowser_i11` (74),
  `test_wave_sigbrowser_i12` (126), `test_wave_sigbrowser_keys` (49), `test_wave_sigbrowser_panes` (115),
  `test_wave_sigbrowser_sea` (79), `test_wave_sigsearch` (250), `test_wave_snap` (106),
  `test_wave_split_keeps_axis_kind_1942` (79), `test_wave_split_strip` (223), `test_wave_tabs` (174),
  `test_wave_trace_menu` (407), `test_wave_viewer_geometry` (ALL PASS, no count),
  `test_wave_wheel_axis_1910` (137), `test_wave_zoom_steps_1917` (125). So every registered `test_wave_*`
  suite but `test_wave_markers` (issue 1488, not run) was seen green with a display on the last state of
  `src/`.

**The reader's probes against the repair** (`chain3.sh`; records `logs/p6_r.txt`, `p7_r.txt`, `p10_r.txt`,
`p2_r.txt`; each `exit=0`, no autosave file in the scratch workarea, the copy's `git status` at nine
entries): what they show is under F1 and F2 above. `p2_r` ran to its end: at its part D1 the box
`Run circuit simulation?` came up once more (the keyboard was in the schematic window at the press) and
the probe pressed `Cancel`, as the reader's own run did.

**The two doors by the user's own gestures** (`m4.tcl`, record `logs/m4.txt`): the user's start line on the scratch
workarea, `test_ac`, a transient plotted, the hand's two strips (the second on the user's Log X), the AC
result saved as `acres`.

- **The viewer's bar** (`logs/m4.txt`, step 4): the Signal Browser shown, the saved AC file's path put in
  its Location entry, Return with the keyboard in that entry: the Command window logs
  `wviewer::rawbar_load …`, and `g0 {out minus}` and `g1 {minus}` read `X 0 .. 12 logx=1` with the curves
  (`Y 0.31 .. 110`, `1 .. 1.1`), `g2` logarithmic with its mark, the undo depth `5 0` as before.
- **Direct Plot** (`logs/m4b.txt`; `m4.txt` looked for the wire in the viewer's context and stopped there
  with a script error of the probe): Results > `Select…`, `acres`, `Select`; Results > `Direct Plot`; one
  click on a wire of net MINUS on the sheet (`ase: queued trace 'v(minus)'`); Escape. The Command window
  says `ase: Direct Plot — 1 trace(s) queued` and the line `Direct Plot: the result read is of another
  analysis…`; `g0`, `g1` read `X 0 .. 12 logx=1` with the curves, `g2` (the user's) logarithmic, and the
  new strip `g3 {v(minus)}` `X 0 .. 12 logx=1`; depth `6 0`. Then `u` in the viewer: depth `5 1`, the net's
  strip gone, `g0` to `g2` still on `X 0 .. 12 logx=1`.
- Plot Difference by its gesture: not driven by me; driven by the second reader in the closing read, both
  ways (above).

### Files after pass 2 (`git status --short`)

```
 M doc/claude/issues/1971-waveform-viewer-axis-menu-undo-a-press-that-shows-nothing-units-typed-y-and-the-strips-a-run-leaves.md
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M src/wave_viewer.tcl
 M tests/headless/test_ase_replace_keeps_1765.tcl
 M tests/headless/test_wave_overlay_latest_1780.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1987-waveform-viewer-strips-follow-at-a-reload-that-brings-another-analysis.md
?? doc/claude/left_1915_batch/receipts/R8-V-fix.md
?? tests/headless/test_wave_follow_at_reload_1987.tcl
```
(and `doc/claude/left_1915_batch/CREW_BRIEF.md`, untracked in the copy as given). `tests/run_regression.tcl`
is as the first cut left it (the suite once in each list, before the last entry). The probe folder
`/home/analog/gbs15/R8/V/` gained `hb/` (the Tcl of the tree as handed back, 16M), `shots/` and the records
of this pass; nothing was written in `/home/analog/gbs15/R8/Vv/`.

### What the driver must decide (pass 2)

1. **Plot Difference**: I gave `ase::ui::pd_finish` the same two lines as Direct Plot (the sibling the
   reader named; the ruling names two doors). Row FV13 and two of RK28's brought-along checks stand on it;
   it was not driven in the user's form. Keep, or take out (two hunks, row FV13, two expectations).
2. **Rows of two other suites were changed** (RK28 of `test_ase_replace_keeps_1765`, five checks; OV36 of
   `test_wave_overlay_latest_1780`, one check): they stated, in words, the picture the ruling repairs
   ("the two strips that were there on their linear one"). The join must take those two files with the
   item.
3. **Open 7 of the issue file**: a strip that follows at a load takes the whole range of the data even
   when a neighbour stands zoomed on that analysis. It is the ruling's rule; it could be a card.
4. Item P changes `ase::ui::auto_plot` in its own copy: this pass did not touch that proc. It changes
   `ase::ui::dp_finish` and `ase::ui::pd_finish` (two hunks each) and `wviewer::rawbar_load` and
   `wviewer::strips_follow` (src/wave_viewer.tcl), for the join's list. The quiz question's proof reads
   one statement of each door's body (`catch {wviewer::follow_moved … }` in `wviewer::reload`,
   `ase::ui::auto_plot`, `wviewer::rawbar_load`, `ase::ui::dp_finish`): a join that rewrites one of those
   statements must carry the proof (`test_startup_quiz` says so).

## Pass 3

The last small pass, after the reader's closing read of pass 2 (`/home/analog/gbs15/driver/verify8_V.md`,
"Closing read of pass 2": the repairs hold, no defect made by pass 2; C1 LOW, C2 MEDIUM and older, C3
papers) and the driver's points. Started 02:14 on 8 December 2026. Not committed.
**Proc changed in this pass:** `wviewer::run_follow` (src/wave_viewer.tcl). None added; no argument list
changed. Nothing else of `src/` but one sentence of the quiz question's `why`.

### Per point

**C1 REPAIR (small): done, in `wviewer::run_follow`.** A strip the follow changed that DROPS an X window
it stored (typed or zoomed over the analysis before) and takes none, and that stores no Y of its own,
takes nothing of Y from the view at the follow's rebuild: its Y is fitted to the curve it then shows.
A strip that stores a Y (typed, or zoomed by the user) keeps it; every other strip keeps the Y it shows,
as before. The means is the rebuild's own (`wviewer::view_keep`'s `drop`, "the strips whose named axes
take nothing from the view"): one loop over the strips the follow changed, no new rule. Measured on the fixture before the change: the
model's Y of such a strip is automatic and the Y it showed (`0.095 .. 0.19`) was the load's fit inside
the typed window, carried by the view.

- Row **FV15** (display): X `1e3 .. 1e6` typed in Graph > `Axes...` on two plain strips over the transient
  (numbers that lie inside the AC sweep), on one of them Y `0.2 .. 0.8` typed too; `Select` of the AC
  row, a real Ctrl-R. RED on pass 2's Tcl (`logs/p3_dbg1.log`: `{ok ok {1 1 1} {{0 6} {0 6} {0 6}} 0
  {0.2 0.8}}`: the strip read `Y 0.095 .. 0.19` where the strip beside it with the same trace read
  `0.095 .. 2`); now `{… 1 {0.2 0.8}}`: both read `0.095 .. 2`, and the typed Y stays.
- Not driven in the user's form in this pass (the reader's `q3` shows the state there: `g1 {out}`
  `Y 100 .. 110` beside `0.31 .. 110`). Not looked at: such a strip in a tab of the viewer that is not in
  view (the follow writes that tab's record and the tab is rebuilt when shown).

**C2 (older: the net a Direct Plot draws lands in an empty new strip when the user's own strip carries a
typed X): nothing built.** Named in the issue's Open 8 with the reader's measurement and the alternative;
the stamp line's `open=` is 8. A card.

**C3 REPAIR (papers): done.** Issue 1987, Limits: the figure is `20n .. 60n`, as the reader measured
(row FV14 types `2n .. 6n` on its fixture, and the sentence says so). Plot Difference stays as built: this
receipt ("Left, and why" and the gestures of pass 2), the issue's Open 3 and the quiz question's `why` now
name it and say it was driven by its gesture, both ways, by the second reader.

**Kept as the reader weighed them, nothing changed:** Plot Difference's two lines and row FV13; rows RK28
and OV36 as brought along; Open 7 as built (a card).

### Runs of pass 3

Through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh`, one
suite at a time, load average 8 to 10; logs in `/home/analog/gbs15/R8/V/` (`p3_disp.txt` with
`logs/p3d_<suite>.log`, `p3_nogui.log`, `p3b_nogui.log`).

- **The new suite**: with a display ALL PASS (36 checks); without, ALL PASS (5 checks) and its `skip:`
  line (FV1 to FV15 need a display). FV15 red on pass 2's Tcl before the change (`logs/p3_dbg1.log`,
  `1 FAILED (35 passed)`).
- **With a display, one at a time, ALL PASS**: `test_wave_axis_undo_and_follow_1971` (68),
  `test_wave_ac_axes` (67), `test_wave_subwindows` (610), `test_wave_grid` (766),
  `test_wave_reload_1766` (43), `test_ase_replace_keeps_1765` (274),
  `test_wave_empty_strip_and_undo_1945` (70).
- **Without a display** (`p3_nogui.log`, `7/8 runs passed`): `test_wave_follow_at_reload_1987` (5),
  `test_wave_axis_undo_and_follow_1971` (30), `test_wave_grid` (512), `test_issue_stamp` (102),
  `test_home_isolation` (123), `test_registered_banner_1626` (10), `test_ase_saved_results_1705` (79)
  passed. **`test_startup_quiz` was RED once, made by this pass**: row A9, the explanation of the
  question was 425 characters against a budget of 420 after "and a Plot Difference" went in. The
  explanation now says "The plot button with no output ticked" (it said "… ticked for plotting"). **The
  last step** (`p3b_nogui.log`, `4/4 runs passed`): `test_startup_quiz` ALL PASS (417 checks),
  `test_issue_stamp` (102), `test_registered_banner_1626` (10), `test_wave_follow_at_reload_1987` (5).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
  `/home/analog/gbs15/R8/check_lists.tcl /home/analog/g8v`: both lists well formed, no entry twice, the
  quiz bank complete.
- **Not run in this pass**: the rest of the wave family and the Direct Plot suites with a display (the
  change is in `wviewer::run_follow` alone and acts only on a strip that drops a stored X window and
  stores no Y); the reader's probes; nothing in the user's form.

### Files after pass 3

The same eleven entries as after pass 2 (`git status --short`); this pass changed `src/wave_viewer.tcl`
(`wviewer::run_follow`), `src/startup_quiz_bank.tcl` (one sentence), the new suite (FV15, `fr_y`), the two
issue files and this receipt.

### What the driver must decide (pass 3)

1. C1's refit touches a card the user confirmed on issue 1971 ("strips follow …, keep their Y"): it acts
   only on a strip that drops an X range it stored and stores no Y of its own (the Y it showed was the
   load's fit inside that range). Issue 1971's file has a sentence that says so. If the user's "keep
   their Y" is to hold there too, the loop in `wviewer::run_follow` and row FV15 come out.
2. C2 is the issue's Open 8 (a card): the strip a Direct Plot MAKES takes the typed X window of the
   user's strip. Where a plot's new strip takes its X window was not looked for in this pass either.
3. Such a strip in a tab of the viewer that is not in view was not looked at (the follow writes that
   tab's record; whether its Y is then fitted when the tab is shown is not measured).

