# R-fix: the repairs after the review pass (stage R of the repairs of issue 1915)

Agent: repair, 2026-12-06, started 03:14 machine time. Tree: the clone `/home/analog/gopw` at
`1df1941f1`, the work left uncommitted. Probes and logs: `/home/analog/gbs15/R/`. Base build
for comparisons: `/home/analog/gb15`. The tree before my change, with the new rows:
`/home/analog/gopwx` (a copy of the clone with `src/wave_viewer.tcl`, `src/ase.tcl`,
`src/ase_window.tcl` and the binary as committed, and the suites as I changed them), removed
at the end.

Thirteen items in the plan's order plus the "if cheap" ones. Each was reproduced by a probe
before anything was changed; the probe's output is quoted. One did not reproduce (C3) and is
not cured. Three are left (V5, S4, half of V3), with what was measured.

## V2. A tab that comes back is rebuilt as the tab on screen is: REPRODUCED, CURED

Probe `v2.tcl` (the fixture of `test_wave_fit_zoom_undo_1922`: two strips, signals
`gain * (x + 1)` over a sweep 0 to 1), log `v2_before.log`:

- no tab switch: one wheel step in X, then a run twice as high: both strips at Y `2.2 3.6`,
  each known as zoomed in `x`;
- leg A, the same with tab 2 and back before the run: after the switch both strips are known as
  zoomed in `y` (`zoomed=y y`), and after the run both stand at Y `1 2`: the new wave is off
  the strip. Item 10 of issue 1915 back through a tab switch;
- leg B: a box on strip 0 (X of both strips, Y of strip 0), tab 2, the run arriving there, tab
  1 again: strip 1 at Y `1 2` and known as zoomed in `x y`; in the tab on screen the same
  gesture and run leave it at `2.5 2.8`, zoomed in `x`.

Cause: `wviewer::tab_freeze` kept numbers (the ends of the moved strips), and
`wviewer::select_tab` wrote them onto the rects with `wviewer::tab_view_apply` after a plain
rebuild. The plain rebuild's record said "X as the model has it, Y as fitted over that X", and
the Y written afterwards then read as moved by the engine.

Cure (not the fall-back of taking the hidden-tab fit out: the fit stays):
`wviewer::tab_freeze` notes in the record the whole `wviewer::view_take` answer (`seen`), the
`wviewer::attach_db` answer (`seendb`) and the count of loads of new data (`seenser`,
`wviewer::data_serial`, which `wviewer::attach_raw` raises where its own verdict is "new
data"). `wviewer::tab_keep` (new) makes regenerate's `keep` of it after the thaw, through
`wviewer::tab_view_carry` (new, pure; replaces `wviewer::tab_view_moved`) and
`wviewer::view_keep`: with no new data the view as it is (the rebuild a resize makes), with new
data what `attach_raw` hands on for the tab on screen (`wviewer::view_mark_held`,
`wviewer::view_new_data`). `wviewer::select_tab` and `wviewer::close_tab` hand it to their one
`wviewer::regenerate`. A record with no view of its strips keeps the old road
(`tab_view_read`, `tab_view_apply`). `wviewer::forget` drops the count. After the cure
(`v2_after.log`) legs A and B read as their controls, number for number.

Rows (`test_wave_fit_zoom_undo_1922`): FP13 (three, `tab_view_carry`, both arms), FT7 (three:
the judge with no tab switch; the tab left and shown again with no run; the run after it),
FT8 (three: the judge; the run arriving while the tab is hidden; a rebuild that carries the
view). The judge of FT7 and FT8 is the same gesture and run with no tab switch, measured in
the row before. Red on the tree before: FP13 x3, FT7 x2, FT8 x2 (`red_1922_disp.log`).

`test_wave_grid` holds a fence over every call of `wviewer::regenerate`: rows GZP20 and GZP21
listed `select_tab` and `close_tab` as rebuilds that carry no view. They carry one now, so I
took them off that list and gave each a GZP21 row of its own (`tab_freeze` reads the view,
`tab_keep` makes the keep after the thaw). On the tree before, the changed fence is red on
both procs (`red_wave_grid_nogui.log`). My first cut put the rebuild into a helper, which that
fence and GX1 turned red; the rebuild is back in the two procs.

## V1. Two finite ends too far apart: REPRODUCED, CURED

Probe `v1.tcl`, on the tree before, each leg under `timeout 120`:
`wviewer::zoom_to <token> {0 {x1 -1e308 x2 1e308}}`: no answer, `rc=124`
(`v1_before_typed.log`); `wviewer::apply_range <token> 0 -1e308 1e308 {} {}`: the same
(`v1_before_range.log`); the control with `-1e300` and `1e300` answers 1 at once and the strip
reads `-1e300 1e300` (`v1_before_ctl.log`).

Cure: `wviewer::ends_why` (new, pure) judges the two ends of one axis together: `same`, `far`
(the distance is no finite number) or nothing. `wviewer::zoom_wins_why`, `wviewer::axes_ok`
and `wviewer::apply_range` ask it before anything is written; `wviewer::zoom_wins_flat` too.
Rows FP7 (cases `far-apart`, `far-apart-y`, `wide`), FP8 `ends_why`, FP9 `far-apart`, FX4
(the dialog, X and Y), FX5 (`apply_range`: X, Y, and as the pan hands them), FX8 (the typed
door, on the real engine; the last row of the display block, because on the tree before it
never comes back: there the suite ends at it with `rc=124`, which is its red).

Not covered: a window so wide that a LATER zoom out passes the largest number. The doors judge
the window asked for. Not probed.

## V6. Equal and reversed limits at the Axes dialog and `apply_range`: REPRODUCED, CURED

On the tree before (rows FX4, FX5, FX6 red, `red_1922_disp.log`): the dialog with X min 0.5 and
X max 5e-1 closes and writes the model; `apply_range ... 0.5 5e-1 {} {}` answers 1; the dialog
with 0.75 and 0.25 leaves the strip reading `0.75 0.25`. Now both refuse equal ends with a
sentence and put reversed ends in order. `wviewer::apply_range` has a seventh argument, `how`
(`typed`, the default, or `pan`); `wviewer::wheel` hands its Y pan with `pan`, which is passed
on as it was: row FX6 (second) holds that two ends the larger first are written as they come
there. Rows FX4, FX5, FX6.

## V7. A whole number with a leading zero: REPRODUCED, CURED

On the tree before (row FX7 red): `wviewer::zoom_to <token> {1 {x1 00.25 x2 010}}` answers 0
with "x2 '010' is not a finite number". `wviewer::finite_num` no longer refuses it, and
`wviewer::num_plain` (new, pure) gives the spelling Tcl and the engine read as one number
(`010` is `10`); the three doors hand that on (`zoom_wins_order`, `axes_ok`, `apply_range`).
Rows FP8 (the two spellings moved to the taken side; `num_plain`), FP10, FX6, FX7. Row FX1's
case `octal` (a leading zero refused by the dialog) is taken out: it is taken now.

## V3. One reading of a strip number: REPRODUCED, CURED (half)

On the tree before (row FL10 red): `wviewer::zoom_to <token> {0x1 {x1 0.2 x2 0.4}}` in a viewer
of two strips answers 1, strip 0 moves and the log line names strip 0. `zoom_wins_why` now
takes decimal digits alone as a strip number and says so. Rows FP7 (five cases), FP9, FL10.

Left: putting the windows back after a write that fails part way, and saying what failed. With
the strip number checked no typed windows reach that road any more; I built nothing for it and
no probe reached it.

## V4. A wheel burst across a tab switch: REPRODUCED, CURED

Row ZU12 of `test_wave_zoom_steps_1917` on the tree before: a wheel step, another tab and
back, a second step 60 ms later: `{1 0} {1 0}`, one undo point for two steps
(`red_1917_disp.log`). `wviewer::tab_drop_transients` now unsets the burst. Row ZU12.

## V5. The axis drag's engine line: LEFT, not probed

It needs the viewer's own read after the release to answer nothing. I ran no probe and
changed nothing.

## S3, S1. The Tran form speaks of an ordinary run: REPRODUCED, CURED

Probe `s_probe.tcl`: the product's own run path (`ase::run_deck`) on one RTS source, two runs
per state, the form's sentence beside the deck's seed line and the two averages. On the user's
build (`s_before_user.log`) and on 45.2 (`s_before_dist.log`):

- campaign on with Seed 500, options `seed random`: `how=campaign`, "RTS noise repeats exactly
  under the seed.", deck `.options seed=random`, the two averages differ on both builds;
- the same campaign over `seed 0`: the same sentence; deck `.options seed=0`, ngspice warns
  "Cannot convert 'option seed=0' to seed value, skipped!"; the averages differ on 45.2;
- campaign on with no Seed, no row: `how=none`, the sentence of a deck with no seed; deck
  `.options seed=1`, the averages are the same.

`ase::ui::do_run`, `ase::run` and `ase::run_deck` have no campaign branch (read, and the decks above say so):
the form's Run starts an ordinary run. `ase::seed_source` has a fourth argument, `which`:
`run` (the default: the bench's rows, then the line ASE-L adds; the campaign is not looked at)
or `points` (the campaign's Seed first, and never the default line).
`ase::stimuli_seed_report` asks for `run`; with a campaign switched on it also asks for
`points`, answers that as `points`, and hands it to the adapter's sentence proc, which adds one
sentence. `ase::campaign_noseed_note` asks for `points`. `ase::stimuli_seeded` follows `run`.
After (`s_after_user.log`, `s_after_dist.log`): `fresh`, `refused`, `default`, each with the
sentence about the points.

Rows: NS11 and NS12 of `test_ase_real_sim_1920` (runs: three averages under the row
`random`; one average in three runs with no row, the average of the same bench with no
campaign); NS4c, NS4d (changed), NS4f, NS4g of `test_ase_trnoise_1466`; SR7, SR7b (changed),
SR7d of `test_ase_campaign_1462`. The four changed rows held the old rule (a seeded campaign
counts for the form; a campaign with no Seed is told of a deck with no seed).

## S2. A seed row the simulator skips: REPRODUCED, CURED

Before: `seed 0` and `seed 2147483648` with no campaign: `how=none`, the sentence of a deck
with no seed, which names "seed in Simulation > Options…". `ase::seed_source` answers
`refused` for such a row and the adapter has a sentence for it. Rows NS13, NS4c.

## S5. A seed row as the simulator reads it: REPRODUCED, CURED

Before, on both builds: `0x10` and `0b101`: `how=options`, "repeats exactly under the seed.",
ngspice warns and skips the row (on 45.2 the two averages differ); `08`, `12.5`, `1e3`, `5abc`:
`how=none`, the sentence of a deck with no seed, and each repeats; a row with no value:
`how=none` over a deck with `.options seed=1`. New adapter hook `campaign_seed_read` (ngspice:
as C's `atoi`), asked through `ase::campaign_seed_read` (new); `seed_source` reads a row with
no value as the 1 `ase::opt_deck_plan` writes. Row NS13 holds each reading against runs: `08`
gives the average of `8`, `12.5` of `12`, `1e3` of the default seed 1, `5abc` of `5`; `0`,
`0x10` and `0b101` give the run of a deck with no seed (the same twice where such a deck
repeats, two averages where it does not). Rows NS4h, NS4i hold the readings without a run.

## S6. The tip `run-default-seed`: REPRODUCED, CURED by the cure of S1

Its clause "the line under the Tran form's noise table says so" was untrue with a campaign
switched on (the S1 probe). With S1's cure the line says so there too (row NS12). The question
and its proof are unchanged; `test_startup_quiz` passes.

## S7. Find's release and a closed window: REPRODUCED, CURED

Probe `s7.tcl` (display, `s7_before.log`): two windows on `blk.sch` under `.x1.`, the first
with R1 selected and a view of its own; `ase::ui::var_find_hold` in the second (R3 and a wire
selected, another view), the second closed, `ase::ui::var_find_release`: the first window then
has the second's view and selection (`sel=2 ... R3`) and was drawn once.
`var_find_hold` notes the window and `var_find_release` gives nothing to another one. Rows R
(group R6) of `test_walks_leave_window_1916`, display arm: the closed window, and a control in
the window the hold was taken from.

## S4. A seed the netlist itself sets, under a campaign: REPRODUCED, LEFT

Probe `s4.tcl` (the campaign fixture of `test_ase_real_sim_1920`, a resistor drawn by
`agauss`, two points at one temperature, each campaign run twice; `s4_user.log`,
`s4_dist.log`). With `.option seed=42` in the netlist, on both builds:

- campaign with no Seed: both points and both runs draw `5.017612e-01`; the note is the one of
  a campaign with no seed ("... draws differently at every point and on every run ...");
- campaign with Seed 500: the decks carry `seed=42` and `seed=500` (`seed=501`), and both
  points draw `5.017612e-01` in both runs: the netlist's card wins. The note says "campaign:
  seeded from 500; shard N is seeded 500+N, so a single point can be re-run on its own and
  give the same answer". Without the card the same campaign draws `5.048870e-01` and
  `5.234624e-01`.

So a seed card in the netlist takes the spread out of a seeded campaign, and nothing says so.
Not cheap: `ase::campaign_notes` is not handed the netlist, and what a campaign should do
there (say it, refuse, take the card out of the points' decks) is the user's.

## C2. The list and the print while a gesture is under way: REPRODUCED, CURED

Probe `c2.tcl` (the fixture of `test_walks_leave_window_1916`, display arm), the state after
the walk and after Esc. Before (`c2_before_gb15.log`, `c2_before_gopw.log`):

| gesture, walk | base build after | clone after | clone after Esc |
|---|---|---|---|
| a move, `list_hierarchy` | `ui_state=0 lastsel=0` | `ui_state=65576 lastsel=1 R1` | `ui_state=8 lastsel=1` |
| a move, `hier_psprint` | `ui_state=0 lastsel=0` | `ui_state=65576 lastsel=1 R1` | `ui_state=8 lastsel=1` |
| a placement, `list_hierarchy` | `ui_state=0 instances=16 lastsel=0` | `ui_state=8232 instances=16 lastsel=1 x3` | `ui_state=8 instances=16 lastsel=1 x3` |
| a placement, `hier_psprint` | `ui_state=0 instances=16 lastsel=0` | `ui_state=8232 instances=16 lastsel=1 x3` | `ui_state=8 instances=16 lastsel=1 x3` |

(`xschem move_objects` alone is a menu command that waits for its click, `ui_state=65544`, and
is not a gesture: my first cut of the probe showed that. The move above is started by the
command, a click and a motion.)

Cure: `hier_gesture_under_way()` (new, static, `src/spice_netlist.c`): any bit of
`xctx->ui_state` beside `SELECTION` and `MENUSTART`. `hier_psprint()` calls `hier_win_keep()`
only without one; `netlist_sel_keep()` asks the same function in place of its own expression.
No refusal. After (`c2_after_gopw.log`): the four rows of the clone read as the base build's,
`ui_state`, selection, zoom and origin (the view is the last sheet's, as on the base build),
and the window at rest keeps everything as since issue 1916.

Rows G of `test_walks_leave_window_1916` (four groups, three rows each, both arms): the
fixture, the walk, the user's Esc. Red on the binary before: eight (`red_1916_disp.log`,
`red_1916_--nogui.log`).

## C1. A print given up at its file dialog: REPRODUCED, CURED

Probe `c1.tcl` (display, `c1_before_gopw.log`): the given-up print makes two draws, the screen
is unchanged, and after an Expose of the whole canvas 24325 pixels differ from the picture
before. `hier_psprint()` now asks `hier_win_back()` for the redraw on that return. After:
three draws, 0 pixels. Row C "after an Expose of the whole canvas" (display arm), red on the
binary before with 24325.

## C3. `propagate_hilights()` and a symbol with no type: REFUTED, not cured

Probe `c3.tcl` (no display, `c3_gopw_nogui.log`): two symbol files that state no type (one
with empty `K {}` and `G {}` records, one with none), each placed beside a highlighted net,
highlighted by itself, a second one placed, undo, redo, a netlist, a descend and the way back,
with `xschem propagate_hilights` after each: thirty steps, each `rc=0`, the process ends by
itself. No road to a symbol whose type is not set under that arm; the reviewer found none
either. The order of the two tests is as it was.

## Sentences, new or changed, for the user

The viewer:

1. `wviewer::zoom_to: strip 0: x1 '-1e308' and x2 '1e308' are further apart than a number can
   hold; give two ends closer together. Nothing was changed.`
2. `wviewer::zoom_to: strip '0x1' is not written as a strip number (it has strips 0 to 1);
   write the number in plain decimal digits with no sign, blank or leading zero, for example
   {0 {x1 0 x2 1}}. Nothing was changed.`
3. `wviewer::apply_range: x1 '-1e308' and x2 '1e308' are further apart than a number can hold;
   give two ends closer together. Nothing was changed.`
4. `wviewer::apply_range: x1 and x2 are the same number (0.5), a window of no width; give two
   ends that differ (or {} for both to leave the axis as it is). Nothing was changed.`
5. Graph > Axes...: `X min and X max are the same number (0.5), a window of no width. Give two
   limits that differ, or leave both fields blank for an automatic axis.`
6. Graph > Axes...: `X min '-1e308' and X max '1e308' are further apart than a number can
   hold. Give two limits closer together, or leave both fields blank for an automatic axis.`

ASE-L, under the noise table of the Tran form (shown for RTS noise):

7. `RTS noise is not seeded by this deck: the bench's options set seed to 0, which ngspice does
   not take as a seed (it takes a whole number from 1 to 2147483647), so ngspice 45.2 draws it
   afresh on every run and a build that seeds its start-up stream from rndseed draws the same
   on every run; give seed such a number there (Simulation > Options…) and it repeats exactly.`
8. `This is about an ordinary run of the bench. The points of its campaign carry the campaign's
   own seed instead (Seed 500 in Simulation > Campaign…, counted on from point to point), and
   repeat exactly under it.`
9. `This is about an ordinary run of the bench. Its campaign has no Seed of its own (Simulation
   > Campaign…); the note there says what its points draw.`

No existing sentence changed its words. Three states are told another existing sentence than
before: a bench with a campaign switched on and no seed row is told "RTS noise repeats exactly
under the seed ASE-L adds to the deck (seed=1) because the bench sets none; set seed in
Simulation > Options… to choose another." (it was "RTS noise repeats exactly under the seed."
with a Seed in the campaign and the sentence of a deck with no seed without one); a campaign
with a Seed over `seed random` is told the "drawn afresh" sentence; `08`, `12.5`, `1e3`, `5abc`
and a row with no value are told "RTS noise repeats exactly under the seed."

## Decisions that are the user's

1. The nine sentences above.
2. The Tran form with a campaign switched on now holds two sentences about the seed where it
   held one: for the user's eyes (no pixel was looked at).
3. S4: what a campaign does over a netlist that carries its own seed card.
4. Whether a tab that comes back should be rebuilt as the tab on screen is (built), or keep
   every window as it was left (the behaviour before issue 1922).

## New defects

1. **A seed card in the netlist takes the spread out of a seeded campaign** (S4 above;
   `s4.tcl`): every point draws the netlist's seed and the note says each is seeded on its own.
2. **A window so wide that a later zoom out overflows is taken by the three doors** (V1's
   limit). Not probed; named because V1's cure does not reach it.
3. Older than the batch, seen in the C2 probe on the base build and unchanged: a placement
   under way when the list or the print is asked leaves the placed instance on the sheet,
   unselected, with the gesture ended (`instances=16`, `ui_state=0`).

## Rows of other suites that the cures moved, and one red that was not mine

- `test_wave_grid`, rows GZP20 and GZP21: the fence over every call of `wviewer::regenerate`
  (V2 above).
- `test_wave_wheel_axis_1910`, row WAP4: the suite replaces `wviewer::apply_range` by a
  recorder of six arguments; the wheel's pan hands a seventh now (`pan`). The recorder takes
  it and the row holds that the pan says it is one. Red on the tree before on both arms
  (`red_wheel_--nogui.log`, `red_wheel_disp.log`).
- `src/startup_quiz_bank.tcl`: the proof of `netlist-keeps-selection` named the line of
  `netlist_sel_keep()` that `hier_gesture_under_way()` replaced (row A15 red); it names the two
  lines there are now. The explanation of `hier-round-trip-keeps-view` said the print and the
  list "leave the view and the selection as they were as well"; it now ends "..., unless a
  move or a placement is under way: that they end, as before." No new question: nothing new
  is on screen but the sentences above.
- **Not mine, corrected:** `test_ase_plot_outputs`, the fixture row of PV7 "a real f ...
  with its window stored" has been red on the display arm since the commit of issue 1922
  (Fit stores no window any more): `{1 {1 1 1} 0}` on the tree before my change
  (`before_plot_outputs_disp.log`). The suite names `f` by its key, so the search by proc name
  of that stage did not meet it. The row now holds what the ruling says: every end blank.
  With the base build's binary the corrected row is red (`{0.0 0.01 1.0 11.0 5.1}`,
  `base_plot_outputs_disp.log`); in the clone the suite passes on both arms.

## Suites (the clone, one at a time, `nice -n 15 ionice -c 3`, private Xvfb with openbox)

`final2.sh`, verdicts in `final2.out`; `test_wave_grid` first. 57 suites: the seven with new
or changed rows, the plan's list, and every suite that names a proc or function I changed
(`/usr/bin/grep -l`). Three suites were red in that run and pass in the run after their
correction (`fin2_*.log`): `test_startup_quiz` (row A15, above), `test_wave_wheel_axis_1910`
(WAP4), `test_ase_plot_outputs` (PV7, display).

- no display (`--nogui`): 55 of 57 pass, 5552 checks; `test_annot_show_menu` and
  `test_calc_plot` skip themselves there (they need a display);
- display: 57 of 57 pass, 10750 checks;
- `--logdir` (display): `test_wave_fit_zoom_undo_1922` 149, `test_wave_zoom_steps_1917` 125,
  `test_wave_tabs` 176;
- the distribution's simulator first on PATH, no display: `test_ase_real_sim_1920` 18 checks
  (bands D and BG print their `skip:` line there, as before).

The suites with new or changed rows, no display / display: `test_wave_grid` 510 / 764;
`test_wave_fit_zoom_undo_1922` 40 / 146 (149 with `--logdir`); `test_wave_zoom_steps_1917`
19 / 125; `test_ase_real_sim_1920` 24 / 24; `test_ase_trnoise_1466` 88 / 88;
`test_ase_campaign_1462` 176 / 176; `test_walks_leave_window_1916` 121 / 176;
`test_wave_wheel_axis_1910` 18 / 137; `test_ase_plot_outputs` 131 / 295; `test_startup_quiz`
326 / 411. Also green on both arms: `test_wave_tabs` 56 / 174, `test_wave_axis_zoom` 200 /
371, `test_wave_undo_view_1781` 8 / 50, `test_ase_trnoise_gui_1467` 19 / 65,
`test_ase_campaign_gui_1464` 78 / 163, `test_ase_run_seed` 14 / 14,
`test_netlist_keeps_selection_1923` 142 / 155, `test_own_hilight_stays_1918` 72 / 75,
`test_issue_stamp` 102.

Driver-shaped (`/home/analog/gbs15/E/e_t1.sh`, lists `r_list_h.txt` and `r_list_d.txt` by
absolute path, tags `Rh` and `Rd`): arm `h` (no display, cwd
`tests/`), eleven cases, each `T1-PASS`: `test_wave_grid` 510, `test_wave_fit_zoom_undo_1922`
40, `test_wave_zoom_steps_1917` 19, `test_wave_wheel_axis_1910` 18, `test_ase_plot_outputs`
131, `test_ase_real_sim_1920` 24, `test_ase_trnoise_1466` 88, `test_ase_campaign_1462` 176,
`test_walks_leave_window_1916` 121, `test_startup_quiz` 326, and after them
`test_no_untitled_litter` 19. Arm `d` (`xvfb-run -a -n 380`, openbox, `--logdir`), eleven
cases, each `T1-PASS`: `test_wave_grid` 764, `test_wave_fit_zoom_undo_1922` 149,
`test_wave_zoom_steps_1917` 125, `test_wave_wheel_axis_1910` 137, `test_ase_plot_outputs`
295, `test_ase_real_sim_1920` 24, `test_walks_leave_window_1916` 176,
`test_ase_trnoise_gui_1467` 65, `test_ase_campaign_gui_1464` 163, `test_startup_quiz` 411,
and after them `test_no_untitled_litter` 22. No case left a file with `~` in the tree or
anything in its start directory; the two files the runner names as new are this receipt
(edited while it ran) and `tests/headless/results/test_statusmsg_hold_0248.log`, which
`test_no_untitled_litter` writes again by design (it was there before, ignored by git).
Results: `/home/analog/gbs15/E/e_t1_Rh.txt`, `e_t1_Rd.txt`.

Red first: every new or changed row was run on the tree before (`/home/analog/gopwx`:
`red_1922_disp.log`, `red_1917_disp.log`, `red_nogui_test_ase_*.log`, `red_1916_*.log`,
`red_1916_disp_2.log`, `red_wave_grid_nogui.log`, `red_wheel_*.log`) and is red there, each
with the value the probe had shown. FX8 is the exception named above.

## Checks at the end

- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. The stamp of issue
  1920 went from `open=8` to `open=7` (its Open 6 is closed); the others are unchanged.
- The build (`nice -n 15 make -C src`, serial, after the one C change): no warning at all in
  `make.log`; a second `make` has nothing to do.
- `git status --short --ignored | /usr/bin/grep '~'`: empty.
- `git -C /home/analog/gb15 status --short`: `?? .BASE_BUILD_DO_NOT_EDIT` and nothing else.
- `/home/analog/gopwx`: removed. The three emergency-save folders of my timed-out runs:
  removed by their own paths.
- `wc -m CLAUDE.md`: 39991 (not touched).
- Nothing committed. Changed: `src/wave_viewer.tcl`, `src/ase.tcl`, `src/ase_window.tcl`,
  `src/spice_netlist.c`, `src/startup_quiz_bank.tcl`; nine suites; the four issue files; the
  specs `waveform_viewer.md`, `waveform_viewer_tabs.md`, `ase_l.md`,
  `ase_l_adapter_authors.md`; `TEST_LESSONS.md`; this receipt.

## Not measured

- No pixel was looked at. The Tran form with two seed sentences and the Axes dialog with the
  longer refusals are for the user's eyes.
- V5; the put-back of V3; a window that overflows at a later zoom out; S4 beyond the two
  campaigns above; a seed set by a pre-command (the same road as the netlist's card, not run).
- A tab whose strips were changed while it was hidden (a kept trace renamed by a load) comes
  back by `wviewer::view_map`'s rule for strips that share only some traces; no row holds it.
- Digital strips, Shared X and two subwindows across a tab switch beyond what
  `test_wave_tabs` and `test_wave_subwindows` hold (both pass).

## Faults of my own

- Two early runs of the C probe harness on the base build named the base tree's
  `tests/headless` as the helper directory, so `test_scratch` made (and removed) its folder
  under `/home/analog/gb15/tests/headless/.scratch` and swept that tree's scratch root. That
  folder existed before (it is ignored by git) and is empty now; `git -C /home/analog/gb15
  status --short` shows only `.BASE_BUILD_DO_NOT_EDIT`. Every later run takes the helpers from
  the clone. Written into `TEST_LESSONS.md`.
- Three runs of mine were ended by `timeout` on purpose (the two V1 legs, the suite on the
  tree before at row FX8); each left an emergency-save folder of an untitled sheet in `/tmp`,
  which I removed by its own path.
- `e_t1.sh` writes its results into `/home/analog/gbs15/E/` (tags `Rh`, `Rd`), as the script
  is written.

## Time

Started 03:14, receipt closed 04:24 (machine time): 70 minutes of the 90-minute box, most of
the last 35 spent on the suite runs.
