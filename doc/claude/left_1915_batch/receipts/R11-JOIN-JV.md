# R11 join J_VIEW (tag JV): what a run shows, and the viewer

Join of items P (issues 2137 to 2140), T (2146 to 2148), G part 1 (2121), S (2144, 2145), F (2117 to
2120) and R (2141 to 2143) at `ase::ui::auto_plot`, `ase::ui::plot_outputs`, `wviewer::reload`,
`ase::ui::value_cell`, `waves_callback()` (`src/callback.c`), `graph_x_hand()` and
`graph_rect_logx()` (`src/draw.c`). Copy `/home/analog/g11zv`, a linked worktree at `4c758e3d6`
(the merge copy's commit); probes and logs in `/home/analog/gbs15/R11/JV/`. First `date` of the
join: 15:12:56 on 10 December 2026.

## What met, and what the join changed

**Nothing in `src/` is changed.** The merged procs and functions were read whole
(`ase::ui::auto_plot`, `ase::ui::auto_plot_idle`, `ase::ui::value_cell`, `ase::ui::plot_shown`,
`ase::ui::plot_why`, `ase::ui::reload_source`, `ase::ui::reload_refuse`, `ase::ui::plot_rows_out`,
`ase::ui::rsel_commit`, `ase::ui::rsel_replay`, `ase::ui::kbd_back` and its click seams,
`wviewer::select_tab`, `wviewer::tab_rows`, `wviewer::step_rows`, `wviewer::plot_undo_open`,
`wviewer::plot_undo_close`, `wviewer::form_strip`, `wviewer::worked_strip`,
`wviewer::strip_worked`, `waves_put_x()`, `graph_rect_logx()`, `graph_x_hand()`), and each
sentence of the join's section was driven as a row. Every one holds on the merged code: the
textual merge runs the items' lines in the right order. So the join's commit is rows, one Limit
in issue 2138 and one bullet in `doc/claude/TEST_LESSONS.md`. No list of
`tests/run_regression.tcl` and no question of the quiz bank is touched (every row went into a
suite that is registered already, so the driver has no list to join for this commit).

By meeting place:

- **`ase::ui::auto_plot`** (P, T part 2, G part 1, S). In the merged proc T's two plots that are
  not made and P's plot with no row return before the one call of `wviewer::open`; G's
  `variable plotfront` / `set plotfront 1` are the two statements right after that call and
  `plotfront` is set nowhere else; P's `was2140` is read after it and before the load; S's five
  lines are not back (`drawn_` is named nowhere in the proc). Rows `J2` (G's suite), `S2144-J2`
  (S's suite), `T2148-J` (T's suite), `U2140-J`/`U2140-JD` (P's suite).
- **`ase::ui::value_cell`** (P, S): P's test of the mark is the first statement inside the `wave`
  branch, `set ex` is not back. Row `S2144-J1`. `calc::meas_apply` hands `$call` to
  `calc::meas_numeric` and `$vals` to `calc::arg_provenance` and `calc::meas_compose`: row
  `S2144-J3`. `ase::ui::plot_legend_name` is held by S's own rows S2144-1 and S2144-2 (green).
- **`wviewer::reload`, `wviewer::select_tab`/`wviewer::tab_rows`, `ase::ui::reload_refuse`** (P's
  rules on T's noise results): rows `T2138-J` and `G2139-J`.
- **`ase::ui::rsel_commit` / `ase::ui::rsel_replay`** (F's line on T's noise result): rows
  `F2120-S7` and `T2148-JL`.
- **`waves_callback()`, `waves_put_x()`, `graph_x_hand()`, `graph_rect_logx()`** (R with T): no
  statement of `waves_callback()` writes `x1` or `x2` by itself; `graph_rect_logx()` is asked in
  `waves_put_x()` (for the master and for the graph written) and in the X loop of
  `graph_axis_zoom()`, as R's receipt says. Rows `R2141-A (the join, the merged source)` and
  `R2141-N`.
- **`wviewer::strip_drag_press`, `wviewer::btn3_filter`, `wviewer::strip_bindings`** (G's four
  points for the merge with P; R notes the strip worked on inside the two procs): row `J1` (G's
  suite) and the row of `R2141-N` named "the join with issues 2121 and 2142".
- **`wviewer::form_strip`** after ASE-L's plots (R's look-card words): rows `OS23`.

## THE ROAD, as driven

1. **A noise result on a second viewer tab, then back to the first** (P's rule of issue 2138 on
   T's rows). With a noise result in view the rule finds nothing to take out: a noise result
   holds no net, so `wviewer::drawable` answers 0 for every net's row and
   `ase::ui::reload_refuse` leaves it (its own exception, P's row T2138-9). Both waveforms of the
   first tab stay under their names with no curve, on the X of the result in view; the run's
   plot had named each once with its cure (`tick the transient analysis and run to plot the
   transient rows`; `tick AC or a transient beside noise and run to plot the row`); nothing is
   said twice; no undo step. The other way round (the spectrum's row on the first tab, a
   transient plotted on the second) the same. **Where the rule does take a row out on a bench
   with noise** is a DC sweep ticked beside noise with no spectrum's row ticked: T's rule shows
   the sweep, the sweep holds the AC row's net, and back on the first tab the AC row leaves with
   the cure of a bench that shows the sweep (`tick the AC analysis and run to plot the AC rows`:
   T's one line in `ase::ui::reload_refuse`). The row carries its control: with
   `ase::plot_state_shown` stood in by the identity the row leaves the same way and the line
   tells to select a result. **A wrong step of mine, seen and corrected:** the first cut of the
   row expected the transient row to leave under a noise result; the run showed the rule's
   exception, and the row now holds what stands.
2. **A plot of spectra under `Replace` into an empty viewer, then `u`** (P's step of issue 2140).
   On a bench with noise alone: the plot of the two spectra, both Plot boxes unticked and the
   plot button (an empty strip; T's sentence of a plot that is not made is not said, for no row
   is ticked: `ase::ui::plot_shown` answers a stop only where a row is ticked), `on` ticked and
   the plot button: one step, named a plot's step. On the display one `u` ends on the empty
   strip still on the logarithmic X, a second brings both spectra back, `U` twice goes forward.
   Into a viewer emptied of an AC plot: one step, the step of a run's plot (`replace`), `u` ends
   on the empty strip, `U` brings the spectrum back on its logarithmic X.
3. **The keyboard after that plot** (G). The keyboard and the pointer on the session window's
   Outputs table, a noise run ends and plots its spectra, the Waveforms window is made and comes
   forward: `ase::ui::kbd_back` is asked once, for that window, and when the watch is over the
   keyboard is on the table. A plot that is not made (noise alone and no spectrum's row; a
   transfer function alone) asks no watch, leaves the keyboard, the viewer, the undo list and
   the Value cells' mark as they were, at the run's end and at the plot button.
4. **A replay of a session log that holds a Results > `Select…` of a noise result** (F). The pick
   of a saved noise result under a session that plots AC writes one line
   (`ase::ui::rsel_replay <session> <file> noise saved`); that line and the line of the Ctrl-R
   after it, given again through `replay_action_log` on the viewer as it stood before them, end
   on the session's strips, on the noise result in view, with the same result noted and the
   same `reloaded nzs (noise)`, with no dialog and no "did not select" sentence.
5. **R with T: a right-button zoom and a pan on a noise strip beside a linear strip.** A noise
   result of stock ngspice (issue 2146's fixture) on two strips, the second put on Linear X by
   its axis menu: a right-button box, a middle-button pan in the plot and a middle-button drag
   under the X axis, each on the noise strip and on the linear one: after each both strips show
   one real span of frequency, the noise strip in its powers of ten; `u` twice puts both back.

## Rows added (none turned, none deleted), and how each was seen red

Every row is in a suite that is registered already. "Mutation" below is ONE run with the
fenced lines taken out of my copy's `src/*.tcl` (eight small edits in `ase::ui::auto_plot`,
`ase::ui::value_cell`, `ase::ui::rsel_commit`, `calc::meas_apply`, `wviewer::btn3_filter`,
`wviewer::form_strip`; `/home/analog/gbs15/R11/JV/mut/verdicts.txt`), then `git checkout` of the
three files and `git status` read: only tests differed. Counts are checks, before -> after.

| suite (whose) | rows | arms: before -> after | red |
|---|---|---|---|
| `test_tab_back_rows_rule_2138` (P) | `T2138-J`, nine checks: the fixture; back on the first tab with a noise result in view; no undo step; back and forth; the other way round; where the rule takes a row out on a bench with noise (a DC sweep beside noise), with its control; three `no background error` | display 20 -> 29; `--logdir` 29; `--nogui` 2 -> 2 (one `skip:` line names them) | FENCES what stands. The row of the DC sweep carries its own control (`ase::plot_state_shown` stood in by the identity: the other cure is said). The first cut of the second check was red for a wrong expectation of mine (above) |
| `test_replace_plot_step_2140` (P) | `U2140-J` (both arms): the card's steps on a bench with noise alone. `U2140-JD` (display), four checks: `u`, `u`, `U`, `U` after the plot of a spectrum into the emptied viewer; the same into a viewer emptied of an AC plot | `--nogui` 6 -> 7; display 16 -> 21; `--logdir` 21 | mutation (`set none2140 0`): `U2140-J` `{... 1 0 replace}` for `{... 1 1 plot}`, both checks of `U2140-JD` red (and P's own U2140-1, -5, -6, -7, -8) |
| `test_noise_other_doors_2148` (T) | `T2148-J`, four checks: the keyboard after a noise run's plot; a plot that is not made (noise alone and no spectrum's row) changes nothing of its neighbours'; the same for a transfer function alone; `no background error`. `T2148-JL`, two checks: the pick of a saved noise result is one line, and it replays with the Ctrl-R after it | display 27 -> 33; `--logdir` 33; `--nogui` 1 -> 1 | mutation: the keyboard's check `{1 noise 1 0 0 0 0}` with `set plotfront 1` out; `T2148-JL` with F's `ase::ui::log_action` line out of `ase::ui::rsel_commit`. The two checks of a plot that is not made FENCE what stands |
| `test_ac_sum_of_magnitudes_2019` (S) | `S2144-J1` (the Value cell's proc), `S2144-J2` (the plot's proc), `S2144-J3` (`calc::meas_apply`) | both arms 66 -> 69; `--logdir` 69 | mutation: all three (`set ex` and a statement before P's line; `set drawn_ {}`; `$call` written `$vals`) |
| `test_run_keyboard_stays_2121` (G) | `J1` (the closing reader's four points as the merged viewer has them), `J2` (the merged `ase::ui::auto_plot` around `plotfront`) | `--nogui` 3 -> 5; display 30 -> 32; `--logdir` 32 | `J2` by mutation: `{1 1 0 0 1 1 1 1}`. `J1` FENCES what stands |
| `test_wave_zoom_other_scale_2141` (R) | `R2141-A (the join, the merged source)` (both arms). `R2141-N` (display), nine checks: the fixture; the right button's press seen by the keyboard's watch and noted as the strip worked on; the box on the noise strip; the pan; the mirror; the pan on the linear strip; the drag under the X axis, both strips; `u` twice; `no background error` | `--nogui` 9 -> 10; display 62 -> 72; `--logdir` 75 (R's receipt: 65) | the check of the right button's press by mutation (R's line out of `wviewer::btn3_filter`): `{1 1 0}`. The others FENCE what stands: the C of before issue 2141 is not built here (R's own rows saw the hand-over red on that binary) |
| `test_phase_own_strip_2022` (R touched its helper; ASE-L's rows) | `OS23`, three checks: the states of the three look cards (section `## Look cards`) | display 45 -> 48; `--logdir` 48; `--nogui` 24 -> 24 | mutation (`wviewer::form_strip` answering 0, the rule of before issue 2142): both checks |
| `test_results_select_is_logged_2120` (F) | `F2120-S7`: a pick of the noise analysis writes the line with `noise`, and the line makes the pick again | `--nogui` 7 -> 8; display 7 -> 8; `--logdir` 12 (R's receipt: 11) | FENCES what stands (its display twin `T2148-JL` was red with F's line out) |
| `test_reload_selected_gone_2139` (P) | `G2139-J`, three checks: a saved NOISE result, selected, its folder moved away, Ctrl-R (the last run is read as noise, P's line names `tbrw_ase.raw (noise)`); the folder put back | display 38 -> 41; `--logdir` 41; `--nogui` 14 -> 14 | FENCES what stands |

Papers: one Limit in `doc/claude/issues/2138-*.md` (what a user meets with a noise result in view
when a tab comes back; the stamp line untouched); one bullet at the end of section 3 of
`doc/claude/TEST_LESSONS.md` (a row that reads the keyboard's place rests the pointer first).

## Confirm cards

none (nothing was built: no older fault with one fail-safe cure sat in the joined lines).

## Open cards

### O1. The Value cell of a spectrum's row is empty, drawn or not (a net's row reads `wave` or `no curve`)

Where items P and T meet in the Outputs pane. Measured in the merged copy (the session window
on the private display, the fixture `noise_stock_ngspice_2146.raw`; the debug run is
`/home/analog/gbs15/R11/JV/w/t2138_2.txt`):
- after a noise run that DRAWS `onoise_spectrum`, the Value cell of that row is empty; the
  Command window says `ase: result -- the results file holds no single-point value for ...
  onoise_spectrum, so those rows have no value`;
- after a transient run that refuses the same row (`ase: cannot auto-plot 'on'
  (onoise_spectrum): ... the row needs a noise result in view`), the cell is empty too.
So the two words a net's row shows (`wave` beside its curve; `no curve` by issues 2020 and
2137) never show for a spectrum's row, and P's test in `ase::ui::value_cell` never meets one.
Nothing false is shown. The cause is T's kept rule that a row's Value is read with no analysis
named, so that the totals keep reading (T's receipt, part 1: "The Value cells of the rows
`onoise_spectrum` and `inoise_spectrum` are empty before and after"). Searched for a kept
question (COMMON 76): `/usr/bin/grep -rln -i 'onoise_spectrum'` under `doc/claude/issues` (issues
1432, 2023, 2024, 2073, 2146 to 2148: none asks it) and `owed.sh show` (no entry names noise or
a spectrum).
- `leave`: the cell stays empty; the strip and the Command window's lines say the rest.
- `wave`: a row that names a spectrum the result holds reads `wave`, and `no curve` by the
  rules of issues 2020 and 2137, as a net's row does. A change of how a row's Value is read
  for such rows (the totals must keep reading with no analysis named), with rows.
**Recommendation: `leave`** for this round (nothing false is shown; the other is an item of its
own, not a join's line).

### O2. (older, LOW) A pointer left over the schematic window takes the keyboard to the sheet when a run's plot brings the Waveforms window up

Seen while the keyboard's row was written (`/home/analog/gbs15/R11/JV/w/t2148_2.txt`,
`t2148_3.txt`: every call of `focus` during the plot). The keyboard forced onto the session
window's Outputs table, the pointer left over the schematic window where the test display
starts it, a run's plot: `ase::ui::kbd_back` gave the keyboard back to the table, and right
after it the sheet's canvas took it (`focus .drw`, asked at the top level: the product's older
rule that a sheet takes the keyboard when the pointer comes into it, by its `<Enter>` binding
under `autofocus_mainwindow` in `src/xschem.tcl` and by `callback.c` on an `EnterNotify` that
switches the window; which of the two spoke was not told apart; the new window sent that
event with no hand moving), and the watch ended there, as it does for a third window of
xschem. With the pointer
in the session window the keyboard stays on the table (row `T2148-J`). In a hand's use a
pointer over the sheet has given the sheet the keyboard already, so the state needs the
keyboard moved to the session window by keys alone. G's rows rest the pointer the same way
(its receipt, `## Join`: "a row that types a key after a plot rests the pointer clear of that
window").
- `leave`: the pointer's rule stands.
- `hold`: an `EnterNotify` of a sheet is not let to take the keyboard while a watch of issue
  2121 goes on.
**Recommendation: `leave`** (a state a hand reaches only by keys; the user's rule for such
cases).

## Look cards

**No new look card.** The join changes nothing a user meets; its roads lie inside the looks of
items T, P, G and R.

**The three look cards of the tenth round that type into Graph > `Axes...`** (source
`/home/analog/gbs15/R10/cards/try_cards11.json`, read only; the page's script takes the words
below). Since issue 2142 both forms open on the strip worked on last (a press of any button in
it, a wheel notch, its axis menu, the strip Graph > `Add Graph` just made), else on the last
strip. R's receipt gave four steps; each state was driven once on the merged code (rows `OS23`
of `tests/headless/test_phase_own_strip_2022.tcl`, private display, openbox, 1920x1080: the run's
plot and the plot button by ASE-L's own procs, `wviewer::add_graph`, a right click on a strip's
X numbers by `wviewer::axis_menu_post` with the popup stood in, the two forms opened by
`wviewer::axes_dialog` and `wviewer::add_trace_dialog` and their box `Graph:` read). **R's words
hold in all four; nothing is corrected in what they say.** Two things are added so that the
script can place them: the position of each step in the card's `steps` list (counted from 1,
the workarea step being 1), and the tail of one step that R's receipt cut short. The step is
given WHOLE, to take the place of the old one.

1. Card `look-under-shared-x-a-first-strip-whose-kind-you-set-hands-its-window-to-no-plain-strip`,
   step 4 of 8 (**no pick needed any more**; driven: after Graph > `Add Graph` and a right click
   on the X numbers of the first strip the box reads `0`):

   > Right-click the X axis of the FIRST strip, `Log X`; Graph > `Axes...` (it opens on the first strip, the one you just right-clicked: the box `Graph:` reads `0`), `1n` and `10n`, `OK`. Graph > `Shared X Axis`.

2. The same card, step 6 of 8 (**a pick is needed**; driven: after a Ctrl-R and a third strip by
   Graph > `Add Graph` both forms open on `2`, and a range typed after picking `1` lands on the
   second strip):

   > Graph > `Add Graph`; Graph > `Add Trace...`, `v(minus)` onto the new strip: it is on the sweep too. Graph > `Axes...`; in the box `Graph:` pick `1`, the second strip (the form opens on the strip just added, `2`); `1k` and `100k`, `OK`: all three strips are on 1 kHz to 100 kHz. `u`: your strip is on its own range again, the other two on the sweep.

   (R's receipt ends this step at "1 kHz to 100 kHz."; the sentence of `u` is the old card's and
   stays.)

3. Card `look-u-after-a-reload-does-not-draw-a-row-of-another-analysis`, step 3 of 7 (**a pick is
   needed**; driven: a run's plot of one strip, then the plot button with an AC row and a phase
   makes a second strip for the phase; with no strip worked on since, both forms open on the
   last strip, `1`; `1k` and `100k` typed after picking `0` land on the first strip alone, one
   undo step):

   > Press the plot button `~`: the top strip shows `out`, `minus` and `v(out)`; the Value cell of the row `vf(out)` reads `wave`. Graph > `Axes...`; in the box `Graph:` pick `0`, the first strip (no strip was worked on since the plot, so the form opens on the last strip); `1k` in `X min (blank=auto):` and `100k` in `X max (blank=auto):`, `OK` (one edit to take back).

4. Card `look-a-range-typed-on-your-own-strip-comes-back-at-the-next-run-of-its-analysis`, step 2
   of 5 (**no pick needed**; driven: after Graph > `Add Graph` both forms open on `1`, and after a
   right click on the X numbers of that strip `Axes...` opens on `1`):

   > Simulation > `Netlist and Run`: the transient. In the Waveforms window Graph > `Add Graph`; Graph > `Add Trace...`, `v(out)` onto the new strip; right-click the X axis of that strip, `Log X`; Graph > `Axes...` (it opens on that strip: the box `Graph:` reads `1`), `1n` in `X min (blank=auto):` and `10n` in `X max (blank=auto):`, `OK`: the strip shows 1 ns to 10 ns.

With one strip in view nothing changes in any card. **Not done:** the four steps were not typed
through the menu bar at 1366x768 in the user's form with a real right click (R's rehearsal did
that for the two steps that need no pick, `R11-R-fix.md`, `### Repair pass 1`); the two steps
that need a pick rest on the rows above.

**The cure of a helper** (R's `## Join`: a suite helper that opened `Axes...` and typed for
strip 0 with no pick is cured by `if {[$aw.graph get] ne $gi} {`). In the merged copy every one
of the suites under `tests/headless` that opens the form (`wviewer::axes_dialog`) reads or sets
its box before it types (a `grep` of the files that name the proc for `graph get` and
`graph set`: none without), and no helper of the old shape `if {$gi != 0} {` is left; the suites of T parts 2 and
3 open no Axes form.

## What I ran (one process tree at a time, each start `sh /home/analog/gbs15/R11/ok_to_run.sh && nice -n 15 ionice -c 3 ...`, suites by `env -u DISPLAY AUDIT_DISPLAY=private SUITE_TIMEOUT=400 tests/headless/run_suites.sh [--nogui|--logdir] <suite>`)

- **Before any change** (15:14:54 to 15:21:13; `/home/analog/gbs15/R11/JV/pre/verdicts.txt`): the
  34 suites of the six items' picks (`git show --name-only --format= <pick> -- tests/headless`
  for `c64591ef0`, `07de1c8e2`, `5b8c1a2ed`, `d336af739`, `1b56285fb`, `c06c62266`, `de78822f8`,
  `0a356b392`), each on the arms it is registered for (34 in `hcases`, 32 in `dcases`;
  `test_raw_ascii_point_bounds` and `test_ase_core` are in `hcases` alone): **66 runs, 66 PASS.**
  No red of the merge and none for the join to cure.
- **While the rows were written**: each changed suite after each edit
  (`/home/analog/gbs15/R11/JV/w/`); the mutation run (seven runs, `mut/`).
- **After the rows** (15:38:46 to 15:53:15; `post/verdicts.txt`): the same 66 runs, then
  `test_startup_quiz` (`--nogui` 638, display 723), `test_issue_stamp` (`--nogui` 102),
  `test_home_isolation` (`--nogui` 123) on the arms they are registered for, then ten suites
  with the session log on: **80 runs, 80 PASS.** The display arm's `skip:` lines are nine, each
  a band that needs the session log (`--nolog`); none names a window manager or a display.
- **After the last edit** (`last/verdicts.txt`): the nine changed suites on the three arms, six
  more suites of the items with the session log on (the bands those `skip:` lines name:
  `test_ase_plot_difference_1727`, `test_own_schematic_taken_is_logged_2119`,
  `test_thing_in_hand_given_up_by_u_2117`, `test_u_gives_up_a_line_or_a_shape_2045`,
  `test_wave_fit_zoom_undo_1922`, `test_undo_kept_across_ase_trip_2118`), and the three gate
  suites once more with this receipt in the tree (`test_startup_quiz` on both its arms),
  ending 16:02:33: **37 runs, 37 PASS** (`test_startup_quiz` `--nogui` 638 and display 723,
  `test_issue_stamp` 102, `test_home_isolation` 123).
- `tclsh /home/analog/gbs15/R11/check_lists.tcl /home/analog/g11zv`: `terminators: 2 (want 2)`,
  `hcases: 444 entries, last=headless/test_no_untitled_litter, dups=0`,
  `dcases: 407 entries, last=headless/test_no_untitled_litter, dups=0`,
  `quiz: complete=1 questions=441 dups=` (no list is touched by the join).
- `tclsh tests/headless/issue_stamp.tcl`: `self-test PASSED (180 parser cases)`, `ISSUE-STAMP: ok (0 problems)`.

No build: no C and no Tcl of the product is changed. No simulator was started (the rows read
results files of the suites' own `data/` folder). `xschem_library/examples/Q1~.sch` is not
there (none of the three suites that leave it was run).

## What I did not reach

- **The four steps of the three look cards were not typed in the user's form** (the menu bar, a
  real right click, 1366x768): they were driven through the procs those doors call (section
  `## Look cards`).
- **The wheel and the arrow keys of the Waveforms window on a noise strip beside a linear
  strip**: R's defect card D3 (they step each strip by itself on strips of two scales) holds
  for a noise result as for any other; not driven, not built.
- **Graph > `Shared X Axis` on with a noise strip**: R's row R2141-11 holds that class on an AC
  result (logarithmic by the analysis, the first strip put on Linear X); not driven on noise.
- **Noise beside AC or a transient on the tab road** (the run then shows that analysis: the
  rule of issue 2138 as before the round; T's open card names noise beside AC).
- **The R with T rows were not seen red**: the C of before issue 2141 would have to be built.
- **The session-log arm** was run for sixteen suites, not for all 34.
- **The full regression** is the driver's.
- I did not read `doc/claude/TEST_LESSONS.md` whole before the rows (its sections 2 and 3 by
  search only); `doc/claude/WIRING.md` not at all (no wire is touched).

## About my own runs

- Every suite and batch start went through the guard, niced, one at a time, on a private
  display; no `kill`, `pkill`, `killall`; no task stopped. The guard made me wait twice inside the
  batches, 61 s and 60 s (`/home/analog/gbs15/R11/JV/waited.txt`).
- **Slips.** (1) `tclsh` one-liners that only read a suite's text to ask `info complete` ran
  without the guard: once alone, and once (nine files, under a second) while the batch of the
  final runs was going in the background. (2) Comment lines at the head of five suites, the
  wording of the lesson and the last check of `T2148-J` were written while or after that batch
  ran; so the nine changed suites were run once more on the three arms after the last edit
  (the list above). (3) Waiting loops (`until grep ...; do sleep; done`) were moved to the
  background by the harness and ended by themselves.
- **Temporary states, all put back**: the mutation of three Tcl files of my copy for one batch
  (`git checkout`, `git status` read); debug checks (`DBG...`) in two suites for three runs,
  taken out (a `grep` for `DBG` in the changed suites answers nothing).
- **A suite that died silently once**: my first cut of `S2144-J2` held a braced literal with an
  unbalanced brace inside the `group` body; the suite ended `NORESULT` (exit 0, no banner) on
  both arms. Written with quotes and `\{`; run again: green.
