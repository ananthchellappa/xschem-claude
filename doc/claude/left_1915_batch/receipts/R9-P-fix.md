# R9-P — the Waveform Viewer's rows (issues 2019, 2020, 2021, 2022)

Item P of the ninth round, built on 2026-12-08 in `/home/analog/g9p` (a clone at `bf872871b`,
nothing committed). Five cards of the user's answers of that morning
(`/home/analog/gbs15/R9/chosen.md`). Probes, logs and pictures: `/home/analog/gbs15/R9/P/`
(`logs/`, the rehearsal in the user's form in `reh/`, the unrepaired Tcl in `before/`).

## The procs and files changed or added

Changed (each as little as it could be):

- `wviewer::auto_plot_strips` (`src/wave_viewer.tcl`): an optional THIRD argument `apart`; with
  it empty the proc is what it was. Three places inside: `want`, where a missing strip is
  inserted, which strip a signal is answered.
- `wviewer::reload` (`src/wave_viewer.tcl`): the kept waveforms noted before they are let go;
  after a read, the waveforms with no data taken off the count; one call at its end.
- `ase::ui::auto_plot` (`src/ase_window.tcl`): six places: the Append branch asks
  `ase::ui::plot_apart_append` for the strips (one line after `wviewer::plot_sites`); `ase::ui::plot_targets` is asked
  for the analysis this plot reads (its third argument); the record of the refused rows after
  the lines are said, and written whole in the branch with no row to draw; the third argument
  to `wviewer::auto_plot_strips`; the legend name armed and taken back around
  `wviewer::add_trace`; a row the viewer refuses added to the record, which is written whole
  after the rows.
- `ase::ui::plot_targets` (`src/ase_window.tcl`): an optional THIRD argument `view` (the
  analysis the plot reads); with it empty the proc is what it was. No suite stands in for it.
- `ase::ui::plot_outputs` (`src/ase_window.tcl`): its own call of `ase::ui::plot_targets`
  passes the analysis of the row Results > Select noted (four lines).
- `ase::ui::populate`, `ase::ui::refresh_output_values` (`src/ase_window.tcl`): the Value cell
  is filled by `ase::ui::value_cell` (one call each).
- `ase::ui::close` (`src/ase_window.tcl`): drops the session's record.
- the namespace's variable list of `ase::ui` gains `nocurve`.
- `src/startup_quiz_bank.tcl`: five questions added, two corrected (below).
- `tests/run_regression.tcl`: four entries in `hcases` and in `dcases`, before
  `"headless/test_no_untitled_litter"]`.
- `tests/headless/test_wave_expr_reattach_1734.tcl`: row RD3 (below, "A red this change made").

Added:

- `src/ase_window.tcl`: `ase::ui::nocurve_note`, `ase::ui::nocurve_rows`,
  `ase::ui::lbl_value_nocurve`, `ase::ui::value_cell`, `ase::ui::ac_mags_word`,
  `ase::ui::ac_sum_scan`, `ase::ui::ac_factor_scan`, `ase::ui::plot_legend_name`,
  `ase::ui::plot_apart`, `ase::ui::plot_apart_append`, `ase::ui::reload_undrawn`,
  `ase::ui::reload_nocurve_why`,
  `ase::ui::row_analysis`, `ase::ui::plot_select_cure`, `ase::ui::an_article`.
- `src/wave_viewer.tcl`: `wviewer::undrawn`, `wviewer::held_keys`, `wviewer::undrawn_say`,
  `wviewer::drawable`, `wviewer::apart_site`.
- `tests/headless/ase_rows_lib.tcl` (the fixture the four suites share; it starts nothing),
  `tests/headless/test_ac_sum_of_magnitudes_2019.tcl`,
  `tests/headless/test_row_legend_and_value_cell_2020.tcl`,
  `tests/headless/test_reload_row_with_no_curve_2021.tcl`,
  `tests/headless/test_phase_own_strip_2022.tcl`.
- `doc/claude/issues/2019-*.md`, `2020-*.md`, `2021-*.md`, `2022-*.md` (all four numbers used).

**Changed or added by the repair pass** (the section "The repair pass" says what each does):
changed again `ase::ui::auto_plot`, `ase::ui::plot_legend_name`, `ase::ui::ac_sum_scan`,
`ase::ui::ac_factor_scan`, `ase::ui::reload_undrawn`, `ase::ui::close`, `wviewer::reload`,
`wviewer::apart_site`, `wviewer::auto_plot_strips` (one more line); changed for the first time
`wviewer::regenerate` (one line); added `ase::ui::reload_refuse`, `ase::ui::plotted_note`,
`ase::ui::plotted_rows`, `ase::ui::mags_lines`, `wviewer::traces_drop`, `wviewer::legend_room`,
`wviewer::name_cut`, `wviewer::legend_fit`, `wviewer::strip_px`, and the variables `plotted`
and `reloadout` of `ase::ui`.

No C function was changed; nothing was rebuilt. No proc's existing arguments changed (the new
ones of `wviewer::auto_plot_strips` and `ase::ui::plot_targets` are optional and last; no
suite stands in for either proc).

## What is built

"Today" (COMMON.md, point 24): every card's Today held. It was measured on the fixture
before anything was built on it (the unrepaired Tcl of `before/`, sourced over the loaded code
by `red.tcl`: the strip of three on -64 .. 1 against 1e-35 .. 1; `expr2 expr1`; the cell
`wave`; `3 traces kept on an earlier run show it again`), and in the user's form on the
unrepaired tree `/home/analog/gopw` (read only; its `git status` is as it was) with the same
script as the rehearsal below, AFTER the build and not before it: `reh/logs/p0_1920.txt`.
There: `phout` reads `wave` with no curve (step 2); one strip `out minus ph(out)` on
-13 .. 180 with no unit (step 3); the legend `out minus phout expr1 expr2 expr3` (step 4);
Ctrl-R onto `tranres` says `wviewer: reloaded tranres (tran) (6 traces kept on an earlier run
show it again)`, six for the six names of that step where two curves are drawn (the card's
three rows give its `3`; this code says `2`), and no line for the row (step 6); the plot button after Select of `tranres`
says `ase: cannot auto-plot 'ph(out)': unknown token 'ph(out)' (not an operator/function,
number or raw variable)` and draws `db(vf(out))` and `vf(out)-vf(minus)` FROM THE TRANSIENT as
`expr1` and `expr2`, on Y -0.85 .. 0.92, without a word (step 7b); under Append one strip of
twelve names (step 7d).

### Card `phase-on-the-bench-strip-rescales-the-other-curves` -> `own` (issue 2022)

`ase::ui::plot_apart` marks the rows the viewer draws in `deg` (`wviewer::trace_yunit`), and
`wviewer::auto_plot_strips`, in single-plot mode with rows of both marks, readies two auto
strips: the other rows in the first, the phase rows in a strip right under the last auto strip
(a strip already there keeps what it held). In the user's form on `test_ac`: `out`, `minus` on
0.31 .. 110 (the scale the card names as the one before), `phout` under them on -13 .. 180 in
`deg`.

**Under Append too.** `wviewer::plot_sites` is not touched: its answer (every row in the
target strip) is taken, and `ase::ui::plot_apart_append` sends the phase rows to the strip
`wviewer::apart_site` answers: the target strip where it is empty or reads `deg`, a strip of
its subwindow that reads `deg`, else a new strip right under the target (inserted below, so no
strip above it moves and the target stays). Probe `p7.tcl` on the real viewer, on this code
(`logs/p7.log`) and on the code before (`logs/p7.before.log`): before, `{lp div lp phlp}` on
one strip with its Y stretched to -64 .. 1; now `{lp div lp}` on 1e-35 .. 1 as before the
append, and `phlp` under it in `deg`; a second Append adds to those two strips; in a second
subwindow the same, inside that subwindow.

### Card `rows-with-no-name-read-expr1-in-the-legend` -> `expr` (issue 2020)

`ase::ui::auto_plot` arms the row's expression (or its name, where the name cannot name a
vector) as the display name of the expression trace (`wviewer::expr_label_arm`, the way a Plot
Difference names its trace since issue 1734) and takes it back after the add. In the user's
form the strips read `db(vf(out))` and `phaseDegUnwrapped(vf(out))`.

### Card `row-with-no-curve-says-so-only-in-the-command-window` -> `cell` (issue 2020)

A record per session of the ticked rows the last plot gave no curve (`ase::ui::nocurve_note`),
written by `ase::ui::auto_plot` and by the reload's hook; `ase::ui::value_cell` shows
`no curve` for such a row whose Value is `wave` and whose Plot box is ticked. The Value itself,
the status word and the line over the bar are not touched (the rule of point 28 is not
entered). In the user's form: `phout` reads `no curve` after the run of the state as saved,
and `wave` after the cure of the line (transient unticked, `~`).

### Card `phase-rows-name-stays-in-the-legend-...-saved-transient` -> `repair` (issue 2021)

`wviewer::reload`, after a read: `wviewer::undrawn` lists the waveforms that follow the result
and have no data in it; those among the kept ones are taken off the count; `wviewer::undrawn_say`
asks `ase::ui::reload_undrawn`, which says one line for the session's rows (the plot's own
refusal sentence, and a cure for this door) and brings the Value cells along; what is not a
row of the session gets one line of the viewer's. In the user's form, the card's steps:
`wviewer: reloaded tranres (tran) (2 traces kept on an earlier run show it again)` and
`ase: no curve after the reload for 'phout' (ph(out)): Cannot plot ph(): the waveform viewer
shows transient; it draws again when the viewer shows an AC analysis: Results > Select of a
result that holds one, then Ctrl-R`. The cure was followed right after (point 37): the phase
is drawn, the cell reads `wave`.

**The sibling at the other door onto a selected result, cured in the same pass: the plot
button after Results > Select.** With a transient selected under a session that plots its AC
analysis, `~` asked `ase::ui::plot_targets` which rows to refuse FOR THE SESSION'S analysis
while the plot read the selected one. On the unrepaired code (probe `p4.tcl`,
`logs/p4.before.log`): the phase row reached the viewer and came back as
`ase: cannot auto-plot 'ph(lp)': unknown token 'ph(lp)' (not an operator/function, number or
raw variable)`; an AC row was drawn from the transient's column of that name; a transient row
was refused. And with this item's own strip for the phase, that press left an EMPTY strip
(found by the probe, on this item's own change). Now the rows are refused for the analysis
the plot reads (`ase::ui::plot_targets`' `view`), with a cure for this door
(`ase::ui::plot_select_cure`), and the phase's strip is readied only for a phase the data in
view can draw (`wviewer::drawable`). A finished run's plot and the plot button with nothing
selected are untouched (band RN12 holds the answer equal to the two-argument call's).

### Card `difference-of-two-ac-signals-is-the-difference-of-the-magnitudes` -> `say` (issue 2019)

`ase::ui::ac_mags_word` reads the row's infix text and answers `|a|-|b|`, `|a|+|b|` or both
signs where a `+` or `-` has an AC signal on both sides; `ase::ui::value_cell` shows it after
`wave` or after the figure. Nothing of what the row computes changed (the Calculator is not
touched). **The real cure is sized in the issue file** (its section "The difference of the
signals themselves: sized, not built"): the translator carries a pair of postfix texts for an
AC signal; one engine function if a phase of an expression is wanted; one suite with numbers;
and a ruling, because existing rows would change their numbers.

### Quiz (five added, two corrected)

Topics counted in the bank before adding: `ASE-L outputs` held three, `Waveform viewer strips`
two, `ASE-L saved results` two (the cap is six).

- `ase-out-value-cell-no-curve`, `ase-out-ac-difference-is-of-magnitudes` (topic `ASE-L outputs`)
- `wv-phase-row-gets-its-own-strip`, `wv-row-with-no-name-shows-its-expression` (topic
  `Waveform viewer strips`)
- `wv-reload-says-a-row-with-no-curve` (topic `ASE-L saved results`)
- corrected: `ase-out-phase-bode` (its explanation said that in single-plot mode both rows land
  on one strip with no unit: no longer so), `ase-out-ph-column` (gains the cell's `no curve`).

## The rows, and how each was seen red

`/home/analog/gbs15/R9/P/redrun.sh <suite>` runs a suite over the Tcl of HEAD (`red.tcl`: the
two files of `before/` sourced over the loaded code, the procs this item added taken away, the
Value cell as the unrepaired `populate` wrote it), on both arms. Logs `logs/<suite>.red.*.log`.
The figures are in "What I ran".

- **2022** `test_phase_own_strip_2022`: OS2 (one strip of three, no `deg`), OS3 (the Y window
  stretched), OS4, OS5, OS6, OS9, OS10, OS11, OS12, OS13, OS14 (Append: one strip of four),
  OS16, OS17 red; OS18 (no strip for a
  phase the data cannot draw) was seen red on this item's own first cut, replayed by
  `p4_firstcut.tcl` (`logs/p4_firstcut.log`: `{lp div} {}`, two strips, the second empty); OS7 (phase rows
  alone), OS8 (multi-plot) and OS15 green on both codes: they hold what must not change.
- **2020** `test_row_legend_and_value_cell_2020`: LG2, LG3, LG5, LG6, LG7, LG8 red (`expr1`,
  `expr2`); VC1, VC2, VC3, VC4 red (`wave`); the rows about what stays (the line, the Value,
  the status bar) green on both.
- **2021** `test_reload_row_with_no_curve_2021`: RN4 red with the card's own sentence
  (`3 traces kept on an earlier run show it again`), no line, the cell `wave`; RN5 to RN10 red;
  RN12 and RN13 red (the plot button after Select: `unknown token`, the AC row drawn from the
  transient).
- **2019** `test_ac_sum_of_magnitudes_2019`: SM3 red (`wave`, the bare figure); SM4 (the Values
  and the arithmetic) green on both codes.

## What I ran (one process at a time, `nice -n 15 ionice -c 3`, `env -u DISPLAY AUDIT_DISPLAY=private`)

See the section "Verdicts" at the end of this file: it is written after the last pass.

## The user's form (points 1, 9, 24, 37)

`/home/analog/gbs15/R9/P/reh/` (the eighth round's rehearsal harness with the tree set to this
copy: the user's start line on a scratch workarea in a throwaway HOME that is a copy of their
settings, Tip of the day on, `num_threads=2`; menus invoked, keys and clicks generated; the
real simulator). Script `reh/sc/p1.tcl`, logs `reh/logs/p1_1920.txt` and `p1_1366.txt`,
pictures `reh/shots/`. Ten steps at 1920x1080 and at 1366x768: the run of the state as saved;
the transient unticked and `~`; three rows and a measurement added by the `-->` form and `~`;
multi-plot mode and back; Results > Select of `tranres` and Ctrl-R; the cure of the line;
the plot button after Select of `tranres`, and its cure; the destination Append and back to
Replace; a second run; `u` and `U`; Quit. The logs are those of the last run, made after the
last change of code. Two steps were made by the command and not by the form:
Results > `Save…` (`ase::saved_save`) and Results > `Select…` (`ase::ui::rsel_arm`,
`ase::ui::rsel_commit`, the two calls the dialog makes); the destination was set by the
command its box in the status bar calls (`ase::ui::set_plot_dest`).

Measured there: the Value column is 121 px wide in the session window as it opens (at both
screen sizes; the window is 1047x546); in the pane's own font (`AseEntryFont`) `no curve` is
73 px wide, `wave |a|-|b|` 100 px and `96.46 |a|-|b|` 105 px. At 1366x768 the picture
`reh/shots/p1_1366_s4.png` shows the three whole.

## What changed that nobody asked for (against the code before; each is in an issue file)

1. Two strips share the viewer's height: each curve is half as tall as on one strip (2022).
2. A phase moved by hand onto the other rows' strip is put back by the next plot under
   Replace (2022).
3. The viewer's sentences about an expression that cannot be computed, and its readout bar,
   name the waveform by the row's expression instead of `expr1` (2020; a gain).
4. A row whose NAME cannot name a vector (`gain dB`) is shown under that name; it was
   `expr<N>` too. The card names rows with no name (2020).
5. A measurement row over a difference of two AC signals shows the signs after its figure
   (2019); the card speaks of "a row".
6. The reload says a line of the viewer's own for a signal plotted by hand that has no data
   (2021, Open 4), also in a viewer that belongs to no session.
7. A row the viewer itself refuses (the bench rows of the card
   `bench-rows-refused-by-the-viewer-at-every-run`, another item's) reads `no curve` in its
   Value cell: the same cause as the card's, cured in the same pass.
8. The cell says `no curve`, not the card's whole phrase "no curve in this view": the column
   is too narrow for it (2020, Limits and Open 1).
9. At the plot button after Results > Select of a result of ANOTHER analysis than the one the
   session plots: an AC row is no longer drawn from a selected transient (it is refused with a
   sentence), and a transient row is now drawn from it (2021, point 9 and Open 5).
10. A legend name of an expression row is cut in its middle to the room it has (2020; the
    repair pass below): before, `expr1`, `expr2` were short; in the first cut of this item the
    long names ran into each other.
11. At Ctrl-R a row qualified for another analysis than the one in view is TAKEN OUT of the
    viewer (2021, point 10; the repair pass below): before, it was drawn from the result in
    view under its name.
12. The legend's name of a row that adds or subtracts two AC signals ends in the mark of its
    Value cell, also for a row with a plain name (`vd |a|-|b|`), and the Command window gets
    one line a row at each plot (2019, points 6 and 7).

## The states beside the item that were tried (points 10, 32, 39)

- the destinations Replace, New SubWin, New Win, Append (rows OS13, OS14); Append twice, a
  phase alone under Append, Append into an empty viewer, Append in a second subwindow (probe
  `p7.tcl`);
- multi-plot mode; Shared X on (OS8, OS17); a strip plotted by hand (OS16);
- a layout of before the change (OS12, LG8): the next plot brings it over;
- a second session on the same rows (VC6): its own record; closing drops the record (VC8);
- thirty refused rows (VC4), seven dead rows at a reload (RN10): no flood;
- the other way round at the reload (RN7); a reload that changes nothing (RN6);
- no display: every band that needs no window runs on `--nogui`; nothing new calls `winfo`,
  `wm`, `raise`, `focus` or `tk` (the new code is model and text only; the cells are repainted
  through `ase::ui::refresh_output_values`, which returns where there is no window);
- a press of the plot button that is refused before it plots, as while a campaign's point is
  waited for (VC9, with `ase::ui::viewer_refused` stood in for): the record keeps its rows;
- the plot button after Results > Select of another analysis, and its cure (RN13);
- odd characters in a legend name (brackets, a dollar, braces, a percent, blanks, a tab:
  probe `p5.tcl`, `logs/p5.log`, picture `logs/p5.png`): carried as typed, nothing is
  evaluated, no error; a backslash keeps the viewer's own name;
- NOT tried: a block one level down; a real campaign and `Re-run Point` under way; a viewer
  with two tabs at a reload; a zoom kept over a second run with the two strips; a second
  ASE-L session window on the same bench with its own viewer.

No autosave file, no sheet and no file of a run directory is read or written by this change
(no new proc names a file: row SVR-D1 of `test_ase_saved_results_1705` needs no entry). No
process is signalled. No wait is added.

## A red this change made, and its cure

`test_wave_expr_reattach_1734`, row RD3 (display arm): the row read the viewer's readout bar
under the VECTOR's name (`expr1`) for an output row with no name. The legend, and so the bar,
now shows the row's expression. The row was brought over: it reads the bar under the name the
legend shows for the vector, and asserts that name (`-vt(ramp)`) and that the vector is still
the one named at the first run. The other suites that hold `expr1` for a session's row
(`test_ase_plot_difference_1727`, `test_ase_replace_keeps_1765`,
`test_wave_overlay_latest_1780`) are green on both arms.

## Decisions that are the user's

Each is in the Open list of its issue file; the ones a designer would notice first:

1. **Append onto the phase's own strip** (2022, Open 1): the other rows land on it, as named.
2. **A dB row still shares the voltages' strip** (2022, Open 2).
3. **The name stays in the legend after the reload** (2021, Open 1); the alternative takes it
   out.
4. **`no curve`** for the card's "no curve in this view", and **`|a|-|b|`** for "the
   difference of the magnitudes" (2020 Open 1, 2019 Open 3): what fits a cell of 121 px.
5. **A signal and a number** (`1+vf(loop)`) is not named (2019, Open 2).
6. **The real cure of 2019** changes the numbers of existing rows: the card must carry that.

## Gaps I know of

- The doors of the reload's load other than Ctrl-R and the plot button say nothing new (2021,
  Limits): the plot button with no row ticked, a file typed in the viewer's bar, a Direct
  Plot, a Plot Difference.
- The legend carries no mark for a waveform with no data (2021, Open 1: the name of a phase
  row stays).
- Not driven: the states listed as not tried above.

## Findings

Met beside the item; none is cured, each with how to see it.

### F1 (low, older; CURED for expression rows by the repair pass below): long names in a legend line run into each other

The legend's line gives each waveform of a strip an equal share of the strip's width; a name
longer than its share is drawn over the next, or cut at the window's edge. A long net name
does the same. Seen: `logs/p5.png` (eleven names on one strip), and
`reh/shots/p1_1366_s6.png` (at 1366x768 the fourth name, `vf(out)-vf(minus)`, loses its last
character at the viewer's right edge). In the issue file of 2020 (Limits, Open 2).

### F2 (low, older): a dB row on the voltages' strip stretches their axis as the phase did

`db(vf(out))` beside `out` and `minus` in single-plot mode: Y -10 .. 110
(`reh/logs/p1_1920.txt`, step 4). The card names the phase. In the issue file of 2022 (Open 2).

### F3 (low, older): `u` after a second run's plot of the same rows shows nothing

The plot of a finished run is an undo step also when it draws what was drawn
(`reh/logs/p1_1920.txt`, step 9: depth `4 1`, the strips unchanged). Older than this item.

### F4 (note): `ase::last_rawfile` answers the SELECTED saved result's file while one is selected

The rehearsal's first script handed it to Results > Select as "the last run's row"
(`reh/logs/p1_1920.txt` of the first run, step 7); the reload still read the session's own
file, because the row's kind was `lastrun`. No defect is claimed; a probe that wants the
run's own file notes it before any Select (the script does now).

### F5 (low, older): a plot under the destination Append is no undo step

`u` in the viewer after `~` under Append changes nothing (history depth `0 0` before and
after), on the code before and now (`logs/p7.before.log`, `logs/p7.log`). Under Replace the
second plot is a step. The strip this item makes for a phase under Append shares that.

## What the driver must decide

1. **Append makes a strip** (`wviewer::apart_site`, called from the Append branch of
   `ase::ui::auto_plot`): the neighbour item V changes how a strip that a plot MAKES takes its
   X window. Since the repair pass the strip carries the marks `auto 1` and `own 1` (see "The
   repair pass", F1); at the join, hold it to V's rule (band OS14 reads that both strips are
   logarithmic and that the signals keep their Y window).
2. **The plot button after Results > Select** was repaired beyond the card's words (the same
   row at the other door; `ase::ui::plot_targets` and `ase::ui::plot_outputs` changed): keep,
   or take back. Taken back, an empty strip can come from this item's own strip only where the
   viewer refuses a phase, which `wviewer::drawable` prevents by itself.
3. **Row RD3 of `test_wave_expr_reattach_1734`** (another issue's suite) was brought to the
   legend's new name.
4. **`tests/headless/ase_rows_lib.tcl`** is one fixture file sourced by the four suites; it is
   not a `test_*` file and is not registered.
5. **The words**: `no curve` and `|a|-|b|` instead of the cards' longer phrases, for a Value
   column of 121 px (2020 Open 1, 2019 Open 3).

## The repair pass (after the second reading)

The second reader's report is `/home/analog/gbs15/driver/verify9_P.md` (0 HIGH, 5 MEDIUM, 4
LOW); the driver's rulings are `/home/analog/gbs15/R9/rulings9_P.md`. The lines ruled `stays`,
`CARD` or `CONFIRM CARD` were not changed. The code as it stood before this pass is kept in
`/home/analog/gbs15/R9/P/pass1/`; `prerun.sh <suite>` runs a suite over it (`pre.tcl`: those
two Tcl files sourced over the loaded ones, the procs this pass added taken away), on both
arms: every new row below was seen red there (`logs/prerun.out`, `logs/<suite>.pre.*.log`,
and `logs/pass2.out` for row OS20).

**F2 (the card's own door: a wrong curve at Ctrl-R).** Changed: `wviewer::reload` (it asks
`ase::ui::reload_refuse` right after its read, before it counts; a rebuild when rows went),
`ase::ui::reload_undrawn` (rows are matched by the record of the rows the plots drew; it says
the rows the reload took out), `ase::ui::auto_plot` (three lines: the record), `ase::ui::close`.
Added: `ase::ui::reload_refuse`, `ase::ui::plotted_note`, `ase::ui::plotted_rows`,
`wviewer::traces_drop` (the second half of `wviewer::owned_drop`, for a given set of traces),
the variables `plotted` and `reloadout` of `ase::ui`. What it does: at the reload a row
qualified for another analysis than the one in view, whose text the data in view WOULD draw,
has its waveform taken out of the viewer, as a run's own plot leaves it out; it is not counted;
its line is said with the plot's sentence and `ase::ui::plot_select_cure` (the plot button
brings it back: a reload adds no waveform); its cell reads `no curve`. An unqualified signal
follows the result as before; a phase row keeps its name as before; an expression is the
viewer's own to tell of, as before. Rows: RN14 (the reader's R1), RN15 (the reader's W2, with
the cell of the row the plot had left out), two checks in RN2 (the match by the record). Red
before: `acv` drawn under the transient, `3 traces kept ...`, no line, the cell `wave`; `acv`
turned to `wave` in RN15.

**F4 (the sign of the word).** Changed: `ase::ui::ac_sum_scan`, `ase::ui::ac_factor_scan` (each
answers a third element, the sign; a term's own sign is counted with the operator before it;
the mark says whether two signals stand with the same sign or not). Row SM1 MOVED:
`-vf(out)-vf(minus)` and `vf(a)-(-vf(b))` now read `|a|+|b|` (they held sums and read
`|a|-|b|`); eight cases added, the reader's four among them; SM4 gains the two measurements
with their figures (`value(-vf(lp)+vf(div),1000)` is the difference and says so). Red before.

**F1 (the empty strip after Append, then Replace).** Changed: `wviewer::apart_site`: the strip
it makes is `wviewer::empty_graph` plus `auto 1` and `own 1`, plus the target's subwindow
where it has one. **For the join with item V: the strip carries exactly the marks of a strip
`wviewer::auto_plot_strips` makes (`auto 1 own 1`), and as before no `x1`/`x2`, no `logx` and
no `xkindby`.** A strip the user made is never marked, removed or reused; the target stays.
Row OS19 (the reader's scenario B: Replace, Append, Replace: `div` and `phlp`, no empty strip;
then one strip with the phase row gone). Red before: `{div phlp {}}`.

**F5 and F6 (the legend's names).** Changed: `wviewer::regenerate` (one line: the strip handed
to `wviewer::graph_props` goes through `wviewer::legend_fit` first; `graph_props` and its
arguments are untouched), `ase::ui::plot_legend_name` (the expression whole; the fixed cut at
40 is gone). Added: `wviewer::legend_room`, `wviewer::name_cut`, `wviewer::legend_fit`,
`wviewer::strip_px`. The cut is made on the rect's text only, by the strip's width in pixels
over the number of names, in the middle; the model, the readout bar, the trace's menu and a
saved state keep the whole name; a resize cuts again; no display, no cut. Rows LG10 (pure: the
room at 683 and 1110 px for four and five names, the cut, two rows that differ late, a mark
kept whole, what is cut on a strip) and LG11 (display: the viewer brought to 683 and to 1110
px with four and with five names: every name the strip is told to draw fits its room; the two
late-differing rows are drawn under different names). Pictures: `logs/legend_four_683.png`,
`legend_five_683.png`, `legend_four_1110.png`, `legend_five_1110.png`. LG1 changed with it.
Red before (the procs did not exist; LG11 aborts there, and a name of 40 characters stood
on a strip with room for 13).

**F3 (2019 said in the table only).** Changed: `ase::ui::plot_legend_name` (the mark after
the name; a row with a plain name is armed too when it has a mark), `ase::ui::auto_plot` (the
name is armed for every row that has one; the lines after the rows). Added:
`ase::ui::mags_lines`. The line goes to the Command window with the tag of a notice, once per
plot per row, four rows at most and one line that counts the rest. The Calculator window is
not touched. Rows SM8 (the legend's names, the two lines, once per plot, no flood), SM6
changed. Red before.

**F7 (the target after multi-plot mode and back).** Changed: `wviewer::auto_plot_strips`, one
line where the strips of a longer batch go: the target is not left on the phase's strip. Row
OS20. Red before (`target 1`).

**F8** is a Limits line in issue 2021. **F9**: the issue files say what is left: 2019 (the
mark does not say the sign of the whole; a negative number in parentheses), 2021 (a phase row
and a row of another analysis are treated differently; the Y window after a row is taken out;
`u` after such a reload; the tab shown only), 2022 (the marks; the target), 2020 (only
expression rows are cut; the room is worked out from a measure of 11 px a character).

**What a designer would notice that the rulings did not spell out**: (1) at Ctrl-R a row of
another analysis LEAVES the viewer (the ruling says "is not drawn"; the alternative kept its
name with no curve, as the phase row's, and needed a new kind of trace); what brings it back
is the plot button, not Ctrl-R. (2) the mark in the legend is written `|a|+-|b|` for a row
that does both, in plain letters. (3) the line's sentence is mine: `ase: '<row>' is the
difference of the two magnitudes, |a|-|b|, not of the two signals: do not read a differential
gain from it`.

**The quiz**: `wv-row-with-no-name-shows-its-expression` (the cut in the middle; the proof asks
`wviewer::name_cut`) and `ase-out-ac-difference-is-of-magnitudes` (the legend's mark and the
line; the proof asks the sign of `-vf(out)+vf(minus)`) were brought over.

**The simulator** (COMMON.md, point 53): none of my probes or rehearsals used the linked
binary. The rehearsals of the first pass found `ngspice` through
`/home/analog/gbs15/R6/reh/a/bin`, a link to the copy `/home/analog/opx_spike/bin/ngspice_v54`
(their logs: `ngspice=/home/analog/gbs15/R6/reh/a/bin/ngspice`, and `ase::sim_select {}` in the
settings copy, so the PATH decided). In this pass `reh/start.sh` puts
`/home/analog/gbs15/R9/simbin` first. The probes `p1` to `p8` start no simulation.

**In the user's form** (`reh/sc/p1.tcl` with a row `vf(out)` added, the legend's drawn names
read from the strips, and the plot button after the reload; `reh/logs/p2_1920.txt`,
`p2_1366.txt`, pictures `reh/shots/p2_*`; the simulator is the copy:
`ngspice=/home/analog/gbs15/R9/simbin/ngspice` in both logs): step 4 says the line of 2019
once and the legend carries the mark; at 1366x768 the five names of the strip are drawn as
`out`, `minus`, `db(v...t))`, `v...) |a|-|b|`, `v(out)`, apart from each other and inside the
viewer; step 6 (Ctrl-R onto `tranres`) takes `vf(out)` out, counts `2 traces`, says the two
lines (the row taken out with the plot button's cure, the phase with Ctrl-R's) and the cells
read `no curve`; step 7 (the AC result, Ctrl-R) draws the phase and leaves `vf(out)` at
`no curve`, as its line said; step 7a (the plot button) draws it and its cell reads `wave`.

**The verdicts of this pass** (`pass2.sh`, its output `logs/pass2.out`; one xschem at a time):

```
nogui  PASS x2 | test_ac_sum_of_magnitudes_2019       RESULT: ALL PASS (60 checks)   1 skip line
nogui  PASS x2 | test_row_legend_and_value_cell_2020  RESULT: ALL PASS (28 checks)   1 skip line
nogui  PASS x2 | test_reload_row_with_no_curve_2021   RESULT: ALL PASS (18 checks)   1 skip line
nogui  PASS x2 | test_phase_own_strip_2022            RESULT: ALL PASS (24 checks)   1 skip line
disp   PASS x2 | test_ac_sum_of_magnitudes_2019       RESULT: ALL PASS (61 checks)
disp   PASS x2 | test_row_legend_and_value_cell_2020  RESULT: ALL PASS (38 checks)
disp   PASS x2 | test_reload_row_with_no_curve_2021   RESULT: ALL PASS (50 checks)
disp   PASS x2 | test_phase_own_strip_2022            RESULT: ALL PASS (39 checks)
logdir PASS    | the same four: 61, 38, 50, 39 checks
```

(`test_phase_own_strip_2022` was run twice on each arm and with `--logdir` once more after its
row OS20 was rewritten as the reader's scenario: 24, 39 and 39 checks.) On the Tcl before the
pass (`prerun.sh`): 2019 12 FAILED on each arm, 2020 7 and 8, 2021 2 and 9, 2022 4 and 4: the
rows named above, and no other.

The reader's family, the arms they ran it on: `--nogui` 37 PASS and 1 that skips itself with
no display (`test_calc_plot`), as theirs; display 13 of 13 PASS (`test_wave_expr_reattach_1734`
among them, 76 checks; `test_ase_saved_results_1705` 92; `test_wave_overlay_latest_1780` 801).
The fences on `--nogui`: `test_issue_stamp`, `test_home_isolation`, `test_startup_quiz` (460),
`test_registered_banner_1626` (in the reader's list), `test_ase_simchoice_1395`,
`test_fluid_capture_1817`, `test_suite_watchdog_1403`, `test_audit_classifier`: PASS;
`test_no_untitled_litter` on the display arm: PASS. No TIMEOUT in this pass.
`ISSUE-STAMP: ok (0 problems)`; `check_lists.tcl`: two terminators, no entry twice, the quiz
complete. `test_ase_plot_outputs` was not run on the display arm in this pass (the rulings
note it as a load flake on both trees); it passed `--nogui` in the reader's list.

**What the driver must decide, of this pass**:

1. **At Ctrl-R a row of another analysis LEAVES the viewer** and the plot button brings it
   back, while a phase row keeps its name for the next Ctrl-R (kept as ruled). The ruling says
   "is not drawn"; a name kept with no curve for such a row needs a waveform that is in the
   strip and not drawn, which the viewer has no kind of. For the user's card.
2. **The legend's cut is made in `wviewer::regenerate`** (one line), for the display name of
   every expression waveform: a Plot Difference's name (`v(a)-v(b)`) is cut by the same rule,
   which nobody asked for. A plain signal's long name is not cut.
3. **The words of this pass are mine**: the line of 2019, and `|a|+-|b|` in the legend for a
   row that does both.
4. **For the join with item V**: the strip `wviewer::apart_site` makes now carries `auto 1`
   and `own 1`; `wviewer::auto_plot_strips` has one more line (the target, where strips of a
   longer batch go); `ase::ui::auto_plot` has four more places (the record of the plotted
   rows in two, the legend name's arming rewritten, the lines of 2019 after the rows).

The sections above this one are of the first pass, with a few sentences brought over; where
they differ from this section, this section holds; and where this section differs from "The
closing repairs" below (the record of the plotted rows, the legend's room in characters), that
section holds. Everything from here to the end of the
file is of the FIRST pass and is kept as it was.


## The closing repairs (after the closing read of the repair pass)

The closing read is in `/home/analog/gbs15/driver/verify9_P.md`, heading "Closing read of the
repair pass": one MEDIUM made by the repair pass (C1) and three LOW (C2, C3, C4). The code as
it stood before these repairs is kept in `/home/analog/gbs15/R9/P/pass2s/`; `prerun2.sh
<suite>` runs a suite over it on both arms (`logs/<suite>.pre2.*.log`, the head of
`logs/pass3.out`): the new rows were seen red there.

**C1 (after Session > Load State, Ctrl-R drew the `vf()` row from the transient again, and the
phase row lost the card's line and its cell).** The cause was as the reader names it: the
repair pass knew a row's waveform by a record that only a plot of this session wrote. That
record is GONE (`ase::ui::plotted_note`, `ase::ui::plotted_rows` and the variable `plotted`
are removed, and their two calls in `ase::ui::auto_plot`). Added: `ase::ui::row_owns`: a
waveform of the viewer is a row's by the text it draws AND the name its legend shows, asked of
the viewer as it stands. Changed: `ase::ui::reload_refuse` (it walks the waveforms of the tab
shown; for each, the ticked rows it is; it is taken out where the analysis in view refuses
every one of them and the data in view would draw it) and `ase::ui::reload_undrawn` (the same
match for a waveform with no data, and for the cells). What holds now, whatever brought the
waveforms into the viewer (a plot of this session, a re-run, a state read back by Load State
or at the session window's opening, a state saved before ASE-L marked its waveforms): a row
qualified for another analysis than the one in view is not drawn from it, is said and is not
counted; a phase row keeps its name, gets the card's line and its `no curve` cell. A waveform
with ASE-L's mark is a row's under the row's name, under its expression (with its mark of
2019), or under the signal's own name for a row with none. A waveform WITHOUT the mark (a
state saved before the mark existed; the viewer section of the tree's
`sky130_tests_ase/tb_bandgap/ngspice_state1` state has that shape) is a row's only under the
row's own name: what the user plotted by hand has no row's name and stays. Rows: RN16 (the
reader's steps after Load State, with a signal the user had plotted by hand, which stays),
RN17 (the same state with the marks taken off its waveforms), RN18 (the match, pure, both
arms); RN2 no longer writes a record; RN10's line names the rows in the order of their own
waveforms. Red before: `acv` drawn and counted, its cell `wave`; the viewer's general line for
the phase and its cell `wave`.

What is left of C1, in issue 2021's Limits: two rows with no name that hand the viewer one
same text share one waveform (it stays where the analysis in view can draw one of them; the
other reads `no curve` with no line); a row with no name in a state saved before the mark is
taken for the user's own; `u` after a reload restores an earlier plot's strips and draws them
from the result in view (not touched: the undo list is the viewer's, and the reader's Ctrl-R
after it was not driven by me either).

**C2 (the legend's cut came sooner than the room asked).** Changed: `wviewer::legend_fit` (a
third argument, the strip's text size in pixels; a name is measured in the legend's own font
and left whole where it fits its share less a gap of 0.6 of the text's height; else it is cut
to the longest form that fits), `wviewer::name_cut`, `wviewer::regenerate` (its one line
passes the strip's text size). Added: `wviewer::legend_px` (Tk's measure of the name in the
engine's font family, `cairo_font_name`, at the strip's `textpx`). Removed:
`wviewer::legend_room` (the count of characters at 11 px each). **What a cut name keeps**:
three characters of its head and three of its tail at least, around three dots (it is never
shorter than nine characters); the mark of 2019 is kept after the name only where the name
before it still has those nine characters, and is dropped from the legend where it has not
(it stays in the Value cell and in the Command window's line). Rows LG10 (rewritten: the cut,
what it keeps, the mark) and LG11 (rewritten: at 683 and 1110 px with four and five names
every drawn name is narrower than its share, measured in the legend's font; `db(vf(lp))`,
which fits, is whole; the row of card 2019 among four at 683 px keeps nine characters of its
name). Red before (`db(v...p))`, `v...) |a|-|b|`).

**C3 and C4** are Limits lines: issue 2020 (a plain signal's long name is not cut), issue 2021
(the Value cells do not follow `u`).

**For the join with item V**, against the list in the closing read: in `ase::ui::auto_plot`
the call of `ase::ui::plotted_note` in the branch with no row to draw and the one after the
rows are gone; `set plt_ [dict create]` and the line `if {$err eq {}} { dict set plt_ ... }`
right after V's block stay (they feed the lines of 2019). Nothing else of that list moved.

**In the user's form at 1366x768** (`reh/logs/p3_1366.txt`, pictures `reh/shots/p3_1366_*`;
`ngspice=/home/analog/gbs15/R9/simbin/ngspice` in the log): with five rows on the strip the
legend is drawn `out`, `minus`, `db(vf(out))` (whole; it was `db(v...t))`), `vf(out...inus)`
(the name; it was `v...) |a|-|b|`), `v(out)`; with four, `vf(o...nus) |a|-|b|`. The reload's
steps are as in the repair pass: `2 traces kept ...`, the two lines, the cells, the two cures
followed. Session > Load State was not driven in the user's form (the suite's rows RN16 and
RN17 drive the proc the menu entry calls, `ase::ui::do_load_state_from`, on the real viewer).

**The verdicts of these repairs** (`pass3.sh`, its output `logs/pass3.out`; one xschem at a
time; my probes and the rehearsal with `/home/analog/gbs15/R9/simbin` first in the PATH):

```
nogui  PASS x2 | test_ac_sum_of_magnitudes_2019       RESULT: ALL PASS (60 checks)   1 skip line
nogui  PASS x2 | test_row_legend_and_value_cell_2020  RESULT: ALL PASS (27 checks)   1 skip line
nogui  PASS x2 | test_reload_row_with_no_curve_2021   RESULT: ALL PASS (19 checks)   1 skip line
nogui  PASS x2 | test_phase_own_strip_2022            RESULT: ALL PASS (24 checks)   1 skip line
disp   PASS x2 | test_ac_sum_of_magnitudes_2019       RESULT: ALL PASS (61 checks)
disp   PASS x2 | test_row_legend_and_value_cell_2020  RESULT: ALL PASS (38 checks)
disp   PASS x2 | test_reload_row_with_no_curve_2021   RESULT: ALL PASS (58 checks)
disp   PASS x2 | test_phase_own_strip_2022            RESULT: ALL PASS (39 checks)
logdir PASS    | the same four: 61, 38, 58, 39 checks
```

On the Tcl before these repairs (`prerun2.sh`): 2020 3 FAILED without a display and 4 with
one (LG10, LG11); 2021 7 and 12 (RN16, RN17, RN18; RN2 and RN10, which ask the match without
the record there).

The closing read's family on the arms it ran it: `--nogui` 33 of 33 PASS (the fences
`test_issue_stamp`, `test_home_isolation`, `test_startup_quiz`, `test_registered_banner_1626`,
`test_ase_saved_results_1705`, `test_no_untitled_litter`, `test_suite_watchdog_1403` and
`test_wave_expr_reattach_1734` among them), and `test_ase_simchoice_1395`,
`test_fluid_capture_1817`, `test_audit_classifier` PASS; display 12 of 12 PASS
(`test_wave_expr_reattach_1734` 76 checks, `test_wave_subwindows` 610,
`test_wave_overlay_latest_1780` 801); `test_ase_plot_outputs` on the display arm, once: PASS
(295 checks). No TIMEOUT. `ISSUE-STAMP: ok (0 problems)`; `check_lists.tcl`: two terminators,
no entry twice, the quiz complete.

## The last repairs of the legend's cut (after the second closing check)

The second closing check (`/home/analog/gbs15/driver/verify9_P.md`, heading "Second closing
check (the third pass)") found C1 closed and two defects made by the closing repairs in the
legend's cut. The code before these repairs is kept in `/home/analog/gbs15/R9/P/pass3s/`.

**N1 (the plot slower than before the round).** `wviewer::legend_px` keeps each measure (by
font family, size and name; the array `legendpx` of `wviewer`, emptied when it passes 4000
names): a name is measured once in the life of the process, not at every rebuild of the
strips. `wviewer::legend_fit` asks for no measure but the name's own: a name that does not
fit is cut to the number of characters its measured width says fit, less two (the loop that
measured one cut after another is gone). `ase::ui::row_owns` works the text a row hands the
viewer out once for an expression (the array `rowtext` of `ase::ui`): at a reload every
waveform is asked against every ticked row. The times, the reader's way (`t9.tcl`, `t9.sh`:
75 rows and more, the plot button three times, Before `/home/analog/gopw` and the copy in
turn, twice; milliseconds; the load average was 15):

| plotted rows | Before, first turn | the copy, first turn | Before, second turn | the copy, second turn |
|---|---|---|---|---|
| 12 | 151 181 186 | 170 171 170 | 186 184 309 | 187 182 244 |
| 42 | 353 347 334 | 413 405 410 | 409 463 527 | 422 397 368 |
| 75 | 699 706 750 | 865 834 800 | 759 713 827 | 669 613 648 |

The copy's presses lie between 170 and 244 ms where Before's lie between 151 and 309; between
368 and 422 where Before's lie between 334 and 527; between 613 and 865 where Before's lie
between 699 and 827 (one turn of the copy above Before's highest by 38 ms, the other under
Before's lowest by 30 ms).

**N2 (a long name measured narrower than it is drawn).** `wviewer::legend_fit` takes the room
six per cent smaller than the share less the gap: the engine draws a name some four per cent
wider than Tk measures it in the same family and size (the reader's measure). Row LG11 is
rewritten: two, three, four and five names at 683 and at 1110 px (the reader's picture
cases): every name the strip is told to draw, taken four per cent wider than its measure,
ends before the next name begins and before the viewer's edge; `db(vf(lp))`, which fits, is
whole; the long rows that differ late are drawn differently. Red on the code before
(`logs/test_row_legend_and_value_cell_2020.pre3.disp.log`). Pictures:
`logs/legend3_<names>_<width>.png`.

**D3 is not built** (one `u` after Ctrl-R): issue 2021's Limits say it with the reader's
steps, and its Open list asks it (Open 6). **D1**: the Limits line of the row with no name in
a state saved before the mark says that its cell reads `wave`. Issue 2019's Limits say where
the legend drops the mark.

The procs changed, with the lines of this pass (`git diff --no-index` against `pass3s/`):
`wviewer::legend_px` (+10 -1), `wviewer::legend_fit` (+12 -11, its header comment 4 of them),
`ase::ui::row_owns` (+10 -2, one of them its header's last word). Rows: LG11 rewritten (13
checks where there were 5: eight of the names at two to five on a strip, four of the name
that is whole, and the 2019 row at 683 px, which takes the same four per cent).

**The verdicts** (`pass4.sh`, its output `logs/pass4.out`; one xschem at a time): my four
suites `--nogui` 60, 27, 19, 24 checks; display 61, 46, 58, 39; `--logdir` 61, 46, 58, 39: all
PASS. On the code before these repairs the legend suite's display arm has one red check of
the new eight (three names at 1110 px: a name wider than its share). The family, on both
arms: `test_wave_expr_reattach_1734` (35 / 76), `test_wave_legend`, `test_wave_modes`,
`test_wave_subwindows`, `test_wave_reload_1766`, `test_wave_overlay_latest_1780`,
`test_wave_follow_at_reload_1987`, `test_phase_rows_plot_1986`, `test_ase_replace_keeps_1765`,
`test_ase_plot_difference_1727`, `test_wave_ac_axes`: 11 of 11 PASS on each arm;
`test_issue_stamp` and `test_startup_quiz` PASS on `--nogui`; `test_ase_plot_outputs` on the
display arm, once: PASS (295 checks). No TIMEOUT. `tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`. One word of a comment (`ase::ui::row_owns`, its header's last
word) was changed while that run was under way; no code after it.

## Verdicts

The last pass, after the last change of code (`/home/analog/gbs15/R9/P/final.sh`, its output
`logs/final.out`; one suite at a time through `tests/headless/run_suites.sh`, each log
`logs/fam.<suite>.<arm>.log`). The load average of the machine went up to 21 during the item.

This item's suites:

```
nogui  PASS | test_ac_sum_of_magnitudes_2019       RESULT: ALL PASS (47 checks)   1 skip line
nogui  PASS | test_row_legend_and_value_cell_2020  RESULT: ALL PASS (23 checks)   1 skip line
nogui  PASS | test_reload_row_with_no_curve_2021   RESULT: ALL PASS (16 checks)   1 skip line
nogui  PASS | test_phase_own_strip_2022            RESULT: ALL PASS (20 checks)   1 skip line
disp   PASS | test_ac_sum_of_magnitudes_2019       RESULT: ALL PASS (48 checks)
disp   PASS | test_row_legend_and_value_cell_2020  RESULT: ALL PASS (29 checks)
disp   PASS | test_reload_row_with_no_curve_2021   RESULT: ALL PASS (38 checks)
disp   PASS | test_phase_own_strip_2022            RESULT: ALL PASS (35 checks)
logdir PASS | the same four, with the action log on: 48, 29, 38, 35 checks
```

The skip line of each `--nogui` run names the bands that need the real viewer.

On the Tcl of HEAD (`redrun.sh`, logs `logs/<suite>.red.*.log`; a group that aborts on a proc
that did not exist counts as one failure and can take the rows after it in its arm):

```
test_ac_sum_of_magnitudes_2019       nogui 44 FAILED (3 passed)    display 44 FAILED (4 passed)
test_row_legend_and_value_cell_2020  nogui 11 FAILED (1 passed)    display 20 FAILED (8 passed)
test_reload_row_with_no_curve_2021   nogui 14 FAILED (0 passed)    display 33 FAILED (3 passed)
test_phase_own_strip_2022            nogui 12 FAILED (3 passed)    display 29 FAILED (5 passed)
```

The fences (COMMON.md, points 15 and 47), `--nogui`: `test_issue_stamp` (102 checks),
`test_home_isolation` (123), `test_startup_quiz` (460; display 545), `test_ase_saved_results_1705`
(79; display 92), `test_registered_banner_1626` (10), `test_ase_simchoice_1395` (31),
`test_fluid_capture_1817`, `test_suite_watchdog_1403` (40), `test_audit_classifier` (75): all
PASS. Display: `test_no_untitled_litter` PASS (21). `tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`. `/home/analog/gbs15/R9/check_lists.tcl`: two terminators, no
entry twice, the quiz bank complete with no id twice.

The family, PASS on both arms after the last change of the code each one reaches (check counts
`--nogui` / display): `test_phase_rows_plot_1986` (189 / 189), `test_wave_follow_at_reload_1987`
(5 / 36), `test_wave_expr_reattach_1734` (35 / 76), `test_ase_plot_outputs` (131 / 295),
`test_wave_overlay_latest_1780` (167 / 801), `test_ase_replace_keeps_1765` (78 / 274),
`test_wave_reload_1766` (8 / 43), `test_wave_subwindows` (302 / 610),
`test_ase_plot_difference_1727` (53 / 209).

Run on both arms after the plot button's repair and before the Append build, PASS:
`test_wave_axis_undo_and_follow_1971`, `test_ase_probe_deck_1724`.

Run on both arms earlier in the item, before both of those changes, PASS (logs
`logs/fam.*.log`): `test_ase_window`,
`test_ase_dialogs`, `test_ase_meas_in_measures_1768`, `test_ase_outputs_eval`,
`test_ase_outputs_tabs`, `test_ase_current_repair`,
`test_ase_campaign_form_follows_1940`, `test_ase_campaign_says_why_1947`, `test_ase_cosim`,
`test_ase_cosim_sentence_and_tran_wrap_1949`, `test_ase_number_readers_1941`,
`test_ase_pane_dividers_1737`, `test_ase_persist`, `test_ase_run_says_no_netlist_1984`,
`test_ase_run_writes_and_deletes_1968`, `test_ase_rundir_1704`,
`test_ase_status_bar_says_it_1948`, `test_ase_trnoise_gui_1467`, `test_op_annot`,
`test_wave_grid`, `test_wave_ac_axes`, `test_calc_wave_dest`; `test_annot_show_menu` and
`test_sod_rect_1902` on the display arm (they skip themselves without one). The suites of
these two paragraphs were NOT run again after the last change.

One TIMEOUT, rerun as the rules say: `test_ase_plot_outputs` on the display arm ended
`TIMEOUT ... (after 200s)` once, with the load average at 21; run again with
`SUITE_TIMEOUT=600` it passed in 253 s (295 checks), and once more in the last pass.

`test_wave_markers` was not run (known to time out). The full regression was not run: it is
the driver's.

`git status --short` in `/home/analog/g9p` at the hand-back:

```
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M src/wave_viewer.tcl
 M tests/headless/test_wave_expr_reattach_1734.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2019-a-row-that-adds-or-subtracts-two-ac-signals-says-it-holds-their-magnitudes.md
?? doc/claude/issues/2020-a-row-with-no-name-shows-its-expression-and-a-row-with-no-curve-says-so-in-its-value-cell.md
?? doc/claude/issues/2021-at-the-viewers-reload-a-row-with-no-curve-is-said-and-not-counted.md
?? doc/claude/issues/2022-a-phase-gets-a-strip-of-its-own-in-single-plot-mode.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md
?? doc/claude/left_1915_batch/receipts/R9-P-fix.md
?? tests/headless/ase_rows_lib.tcl
?? tests/headless/test_ac_sum_of_magnitudes_2019.tcl
?? tests/headless/test_phase_own_strip_2022.tcl
?? tests/headless/test_reload_row_with_no_curve_2021.tcl
?? tests/headless/test_row_legend_and_value_cell_2020.tcl
```

(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy as it was handed over.)

## The join with item V

8 December 2026, 14:53 to 15:23, in the merge copy `/home/analog/g9jpv` (all fourteen items of
the round), against Before `/home/analog/gopw`. Probes, logs and pictures:
`/home/analog/gbs15/R9/J_PV/` (`j1.tcl` refused rows and Ctrl-R, `j2.tcl` and `j3.tcl` the
strips, `j4.tcl` and `j5.tcl` the same on a real results file, `t.tcl` and `p.tcl`, `p2.tcl`
the times; `run.sh <after|before> disp <probe>`; logs `logs/<probe>.<tree>.disp.log`). The
real results file is `real/rc.raw`: a transient, an AC sweep and a noise sweep of one small
RC circuit, one run of the simulator's copy `/home/analog/gbs15/R9/simbin/ngspice` at two
threads (the linked binary: 0 runs). The other fixtures are the suites' own.

### What is built

**The merge of `ase::ui::auto_plot` is right as it stands**: V's block whole, P's
`lappend nocv_` at its end, one line per refused row. Nothing in `src/wave_viewer.tcl` had to
change. One word changed in `src/ase_window.tcl` (F1), two rows of P's suite were corrected
(F2, F3), and five bands were added.

**Case 1, a refused row has both answers** (`j1`, `j4` R1 to R3; band RC11). Ten ticked rows
over an AC run: `trv` (a row for the transient) gets the plot's sentence `Cannot plot vt():
the waveform viewer shows AC; ...`, once; a row left out for its Value gets `ase: not
plotted: ...`, once; a row the VIEWER refuses (`v(c)`, `gain`, a formula over a net the
picked file lacks) gets V's line, word for word as V's suite says it, and joins the rows
with no curve; the rows after it are drawn. No row is said twice at a run's plot, at the
plot button, after Results > Select of a file by Path, or after Select of the run's other
analysis. The Value cell reads `no curve` where the cell read `wave` (a formula row whose
Value the last run left: RC11); a signal row keeps its figure or its blank (P's known limit).

**Case 2, the strip a plot makes and the phase's strip** (`j2`, `j3`, `j4` R2; bands OS21,
OS22; pictures `shots/j2_S0_3.<683|1110>.<tree>.png`, `j2_AP_2.*`, `j3_SX_6.*`). With the
user's own strip on Linear X and X 300 .. 900 typed (1k .. 10k on the real file), the plot
button under Replace and under Append: the phase's strip shows the whole sweep on a
logarithmic X, stores no X of its own, carries ASE-L's two marks; the user's strip keeps its
kind and its range; after Replace no empty strip; after multi-plot mode and back the target
is strip 0. With the range typed on Log X while a transient was in view and the AC analysis
then plotted under Append: the phase's strip shows the AC sweep, the user's strip keeps the
decades typed. Under Replace at that change of analysis the user's strip loses the typed
range and follows the result, as on Before (the plot button brings every strip to the
result). With Shared X Axis on, an X range typed applies to every strip of the subwindow,
the phase's too: one window, as Shared X means. Over a noise result (Select, then Ctrl-R)
the phase's strip stays, logarithmic over 1 Hz .. 1 MHz (band RN19).

**Case 3, Ctrl-R** (`j1` C1 to C8, `j4` R4 to R6, `j5`). After Select of the transient:
a plain `vf()` row leaves the viewer, with its line, and is not counted (`1 trace kept on an
earlier run shows it again`); the phase and the expression rows stay named with no curve
(the phase's line; the viewer's own `is empty` sentence for an expression); every strip the
plot made goes to the transient's linear X; a strip whose kind the user set keeps its typed
window. The legend names keep P's cut and mark (`d |a|-|b|`); V's head `'C' (v(c))` is as V
wrote it. The plot button after it: the rows of the analysis in view; after Select of the AC
and the plot button the AC rows are back. `u`: after a plot it shows the plot before; after
Ctrl-R with no undo step between, the plot before the last. **One `u` after Ctrl-R with an
undo step between** (a typed Y window; `j5` D1 to D7): the plain `vf()` row is back in the
legend, drawn from the transient, and the strips are on the AC plot's logarithmic X over the
transient (X -8 .. -2.301); a Ctrl-R after it takes the row off again with its line; `U`
gives the state after the reload. Before draws the row at Ctrl-R itself and shows the same
logarithmic X after `u`. Not changed.

**Case 4, the 2019 line beside the refusal lines**: the order of one plot is the plot's
refusals, the rows left out, V's lines, then the 2019 lines (tag `note`), each once.

**Case 5, the time** (`t.sh`: Before and the copy in turn, three presses each, three turns;
milliseconds; load average 6.3 to 6.8 in turns one and two, 9.1 in turn three):

| plotted rows | Before | the copy |
|---|---|---|
| 12 | 112 117 116 / 130 129 130 / 179 185 172 | 144 146 153 / 130 129 142 / 173 172 186 |
| 42 | 256 265 281 / 418 300 299 / 378 366 371 | 353 325 367 / 359 405 352 / 421 389 399 |
| 75 | 516 521 516 / 544 558 549 / 658 675 595 | 681 652 659 / 617 609 610 / 765 754 800 |
| 60 refused rows, 20000 vectors, the run's plot | 4033, 4053 (4876 under the profiler) | 4563, 4859 (4556 under the profiler) |

Twelve and 42 rows are within Before's spread. With 75 rows the copy is above Before in each
turn, by 60 to 140 ms. Where it goes (`p.tcl`, the procs of the path and the `xschem`
subcommands wrapped, three presses): `wviewer::legend_fit` (every name of the strip asked
again at each of the 75 rebuilds: about 25 ms a press, the wrapper's own cost in it);
`tabs_fit`, which `set_tab_names` now calls (issue 2001, another item of the round) at
every `xschem set readonly` and `xschem set_modify` of the viewer's rebuild (711 calls in
three presses, 38 + 34 ms more than Before: about 24 ms a press); `ase::ui::plot_legend_name`
and the Value cells (about 12 ms a press); the longer names in `xschem setprop` (6 ms). The
refused rows: the time is `wviewer::add_trace` on both trees (70 ms a refused row); V's block
does not reach 20 ms in the whole plot (`p2.tcl`), and the two trees change places from one
run to the next. Nothing changed for the time.

**Case 6, the quiz**: no question added. `test_startup_quiz` passes on both arms (501 and 586
checks), its row A8 (no topic over six) among them.

### The change, and the rows

- `ase::ui::plot_row_refusal` (+5 -2: one word of code, the comment over it): a phase row that names
  no analysis is refused over a noise result as over a transient and a DC sweep (F1).
- `tests/headless/test_reload_row_with_no_curve_2021.tcl`: band RN19 (2 checks, display).
  Red on the source before the change (kept: `J_PV/pre_src/ase_window.tcl`;
  `logs/pre.test_reload_row_with_no_curve_2021.disp.log`: `2 FAILED (58 passed)`, the plot
  button's line and Ctrl-R's line).
- `tests/headless/test_phase_own_strip_2022.tcl`: bands OS21 (5 checks) and OS22 (1), display;
  OS18's expected line takes V's head (F2: red on the merged tree as handed over,
  `logs/pre.test_phase_own_strip_2022.disp.log`: `1 FAILED (44 passed)`); OS17 switches
  Shared X on before it reads (F3).
- `tests/headless/test_ase_plot_row_cure_2023.tcl`: band RC11 (3 checks, display).
- OS21, OS22 and RC11 hold the meeting place; they pass on the merged tree as it was handed
  over and were not seen red (RC11's first run was red for its fixture's spelling only).
- Issue 2021 ("What it does now") and issue 2023 (Limits) say the noise cases. The suites as
  they were are in `J_PV/pre/`.

**The merged check** (`J_PV/merged.txt`, both arms, serial, after the last change): 40 lines
of 40 PASS: the nineteen suites of the list and `test_phase_rows_plot_1986` (189 / 189).
Counts, `--nogui` / display: 2019 60 / 61; 2020 27 / 46; 2021 19 / 60; 2022 24 / 45; 2023
12 / 32; 2024 11 / 26; 2027 9 / 22; `test_wave_expr_reattach_1734` 35 / 76;
`test_ase_replace_keeps_1765` 78 / 274; `test_wave_overlay_latest_1780` 167 / 801;
`test_wave_ac_axes` 54 / 67; `test_ase_plot_outputs` 131 / 295 (no timeout);
`test_netlist_lacks_said_at_run_end_2011` 4 / 15; `test_ase_rerun_point_keeps_rows_2017`
7 / 9; `test_ase_saved_results_1705` 79 / 92; `test_issue_stamp` 102 / 102;
`test_startup_quiz` 501 / 586; `test_home_isolation` 123 / 123; `test_no_untitled_litter`
21 / 21. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. After the last
edit of the papers: the three changed suites with the action log on (`--logdir`): 45, 60, 32
checks, PASS; `test_issue_stamp` (102) and `test_registered_banner_1626` (10) on `--nogui`,
PASS.

### Gaps I know of

- Not driven in the user's form (their start line, their settings): the fixtures and one
  real results file only. No second session window, no campaign, no state loaded from disk.
- 1366x768 was not driven; the pictures are the viewer at 1110 and 683 px on 1920x1080.
- A real noise result with a phase row was driven at the plot button and at Ctrl-R; a run
  whose plotted analysis IS the noise analysis was not.
- OS21, OS22 and RC11 were not seen red.

### Findings

#### F1 LOW (cured): a phase row over a noise result was told it is a value a script computed

`ase::ui::plot_row_refusal` refused `ph(lp)` over a transient and a DC sweep only. With a
noise result selected (issue 2024 brings one in view) the plot button handed the row to the
viewer, and V's line said `'ph(lp)' names no vector of the results (a value that a script of
a bench computed, ...): write the row's formula instead ..., or untick its Plot`; Ctrl-R said
`the result in view holds no 'ph(lp)'`. Now both doors say the sentence of a row written for
the AC analysis, with the door's cure (issue 2021, band RN19).

#### F2 (cured, a red of the merge): OS18 pinned the head of the line that V changed

`test_phase_own_strip_2022`, display arm, read `ase: cannot auto-plot 'ph(lp)': unknown
token*`; the merged tree says `'phlp' (ph(lp)): unknown token 'ph(lp)' ...`. The row reads
V's head now. No other row of P's four suites pins the old head.

#### F3 LOW (cured, a row that passed for the wrong reason): OS17 never switched Shared X on

`wviewer::sharedx_toggle` reads the menu's check box; the row called it with the box off.
The row sets the box first and reads `sharedx 1` from the layout; what it expects still holds.

#### F4 LOW to MEDIUM (not cured, item V's own sentences): a row of another kind than the result

`j4` R1 and R3: `onoise_spectrum` over an AC result is told it is a value a script computed;
a net row with Save ticked over the noise result OF THE SAME RUN is told `'v(lp)' is not in
the results of this run though the row's Save is ticked: check the name against the design`.
Both name a wrong cause. Issue 2023's Limits say both now. A cure is a clause of
`ase::ui::plot_unknown_words` for a noise result in view and for a noise name: new words.

#### F5 LOW (not cured): the plot of 75 rows on one strip is 60 to 140 ms slower than Before

See case 5. About a quarter of it is `tabs_fit` in `set_tab_names` (issue 2001), which is
not this join's proc: it runs at every `set_modify` of every window, the viewer's included.

### What the driver must decide

1. F4: two more clauses in V's line (a noise result in view; a noise name over another
   result), or the Limits lines as they are.
2. F5: whether `set_tab_names` should skip `tabs_fit` when the tab row did not change (the
   item of issue 2001), and whether P's legend may ask a strip's names once per plot instead
   of once per row added.
3. The one `u` after Ctrl-R stays as P's issue 2021 says it (Open 6).

### The guard on the tabs' fit (F5, after the hand-back; 8 December 2026, 15:23 to 15:35)

`set_modify()` calls `set_tab_names` whenever the modified mark changes and at every forced
refresh (every window or tab switch, every trip of ASE-L or of the viewer to a window and
back), and `set_tab_names` ends in `tabs_fit` (issue 2001). In a full row that was a whole
fit each time: every tab measured at every length tried.

**Changed: `tabs_fit` (+27 lines, none removed: 9 of comment, 18 of code) and one line in
`namespace eval tabsfit` (the variable `sig`).** Before its own loop the proc gathers what
the fit depends on: the row's width, the width each other widget of the row asks for, and
for every tab, in the row's order, its whole name (after the step that takes a renamed
tab's text) and its font as it measures (`font actual`, asked once for each font of the
row: a named font can be given another size). When that is what the last fit was made for,
every tab whose text is not what the fit showed gets it back (`set_tab_names` has just
written the whole name of the tab in front) and the proc returns; else it notes the new
state and goes on as it did. Nothing else of the proc changed.

**Rows** (`test_full_tab_row_can_be_reached_2001`, display, twenty tabs of band S's family
at 1307 px; a trace counts the calls of `tabs_fit_short`): G1 (nothing changed: a second
`set_tab_names` and `xschem set_modify -1` try no cut and leave every text), G2 (the `*`
comes with a fit, stands at a refresh with none, goes with a fit and the texts of before),
G3 (Save as under a new name), G4 (a tab closed, a tab made), G5 (the window at 1000 px and
back at 1307 px: the texts of before), G6 (the tabs' font three sizes larger and back,
under the same font name). Red before the guard, by the count: G1 `{1 200 1 400 1 0}` for
`{1 0 1 0 1 0}` and G2 `{1 1 200 1 1 1 0}`
(`J_PV/logs/pre2.test_full_tab_row_2001.disp.log`); G3 to G6 pass before and after (they
hold that the guard lets every needed fit through). The code before: `J_PV/pre2/`.

**Measured** (`J_PV/m.sh`, its output `m.out`: Before and the copy in turn, three turns,
three figures a turn; the load average was 11 to 12; the copy before the guard once, at
12.4; milliseconds):

| what | Before | the copy before the guard | the copy |
|---|---|---|---|
| 200 `xschem set_modify -1`, two tabs | 15 to 20 | 37 to 39 | 23 to 24, 37 to 45 in the first turn |
| the same, twenty tabs in a full row at 1307 px | 60 to 78 | 341 to 365 | 71 to 118 |
| 200 switches between two tabs, two tabs open | 387 to 486 | 445 to 564 | 465 to 571 |
| the same, twenty tabs open | 481 to 687 | 925 to 937 | 511 to 748 |
| the plot button, 75 plotted rows on one strip | 561 to 778 | (case 5 above) | 592 to 788, one press 960 |

Before has no fit at all (its row runs off the window). In the full row a forced refresh
cost 1.7 to 1.8 ms and costs 0.36 to 0.59 ms now, against 0.30 to 0.39 ms on Before; no cut
is tried in the 600 refreshes and 600 switches of a turn (192000 before the guard).

**After the guard** (`J_PV/fences2.txt`, one at a time, through `run_suites.sh`): 14 of 14
PASS. `--nogui`: `test_wave_tabs` (56), `test_alt2_new_tab_and_menu_keys_1981` (6),
`test_doors_count_places_first_2000`, `test_last_tab_close_empties_undo_2002`,
`test_issue_stamp` (102), `test_startup_quiz` (501). Display:
`test_full_tab_row_can_be_reached_2001` (20 checks, read from a direct run: its verdict line
carries no count), `test_doors_count_places_first_2000`,
`test_last_tab_close_empties_undo_2002`, `test_wave_tabs` (174), `test_multi_window` (15),
`test_close_other_window_1720` (137), `test_alt2_new_tab_and_menu_keys_1981` (41),
`test_no_untitled_litter` (21). `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0
problems)`.

Not driven: the user's start line with twenty tabs by hand; a row with a detached window; a
tab renamed to exactly the text its cut showed (the fit knows a cut by what it wrote last:
issue 2001's own limit, as before).

### What the full regression found (8 December 2026, 15:51 to 16:15; in `/home/analog/g9f`)

One red that only the full regression runs: row GX4 of `test_wave_grid` (issue 0194's
rule), `every regenerate call site is classified by the rule -> {40} (exp {39})`. The new
site is this item's rebuild in `wviewer::reload`, after `ase::ui::reload_refuse` has taken
the waveforms of rows written for another analysis out of the model.

**The class: `gx_must`** (a rebuild that carries the strips on the canvas forward folds what
the engine wrote on them first, before any change of the model). **Nothing was lost on the
code as it was**: `wviewer::attach_raw`, which the reload calls first, folds at its start and
rebuilds, and nothing reaches the strips between that rebuild and the one after the
waveforms leave; `wviewer::traces_drop` carries the selection over the gap. Band RN20, added
before the change, passes on the unrepaired source (`J_PV/logs/pre3.test_reload_2021.disp.log`:
63 checks, PASS; the files as they were: `J_PV/pre3/`). So the change makes the code fit
the rule the fence holds; it repairs no loss.

**The change.** `wviewer::reload` (+10 -1: five lines of code, five of comment): it asks
`ase::ui::reload_refuse` first with nothing taken out; where some waveform will leave it
calls `wviewer::capture_live_view_state $token` and then lets them leave; the rebuild is the
one P wrote. `ase::ui::reload_refuse` (+5 -2: a third argument `drop`, default 1, one line
that answers before the drop, the header's words). A reload that takes no waveform out makes
the same one call as before, folds nothing and rebuilds nothing there: the fold is on the
path that rebuilds alone, because it switches to the viewer's window and writes the model,
and a reload that takes nothing out had neither at that place. On the path that takes
waveforms out the rows are asked twice (the model is not changed by the fold, so both
answers are the same). P's `[wviewer::live_axes $token]` stays: the fold leaves the axes
alone by design, and the zoom of the strips is carried by what the rebuild is handed.
`tests/headless/test_wave_grid.tcl`: `reload` joins `gx_must` with its reason (+5 -1); the
sum of GX4 is computed from the lists as before, and GX1 now holds the order in `reload`.

**The row that drives it** (`test_reload_row_with_no_curve_2021`, band RN20, 3 checks,
display): a zoom of the X axis and a selected waveform written on the strip's rect as the
engine writes them, then Ctrl-R on the same analysis, which takes the AC row's waveform
out: the strip shows the X window zoomed to and the same waveform selected; and onto
another analysis with the waveform taken out standing before the selected one: the
selection is on the same waveform, one place earlier. Green before and after.

**After** (`J_PV/fences3.txt`, one at a time, after the regression's end line): 23 of 23
PASS. `test_wave_grid` 514 checks `--nogui`, 768 display. `--nogui` / display: 2019 60 / 61;
2020 27 / 46; 2021 19 / 63; 2022 24 / 45; `test_wave_expr_reattach_1734` 35 / 76;
`test_ase_replace_keeps_1765` 78 / 274; `test_wave_overlay_latest_1780` 167 / 801;
`test_wave_tabs` 56 / 174; `test_wave_sigbrowser` 154 / 373; `test_wave_reload_1766` 8 / 43;
`test_issue_stamp` 102. Also 2021 with `--logdir` (63), `test_startup_quiz` `--nogui` (501),
`test_registered_banner_1626` (10): PASS. `tclsh tests/headless/issue_stamp.tcl`: ok.

**The red's siblings, by reading** (`J_PV/round_wave.diff`: every line the round added to
`src/wave_viewer.tcl` and `src/ase_window.tcl`; the lines that write the model or rebuild
strips are three: the rebuild above, the write of `wviewer::traces_drop`, the write of
`wviewer::apart_site`). Nothing changed for any of them.

- `wviewer::apart_site`: inserts a strip in the model with no fold of its own. One road
  leads to it (`ase::ui::auto_plot` under Append, through `ase::ui::plot_apart_append`),
  between `wviewer::attach_raw`'s fold and rebuild and auto_plot's own carrying rebuild,
  where the older `wviewer::plot_sites` stands with the same cover; a strip's selection and
  markers are keys of the strip and move with it, the bold marks and the target take their
  new numbers. No loss; no fence sees its write (it is no rebuild).
- `wviewer::traces_drop` and `ase::ui::reload_refuse`: the model's waveforms change; the
  fold now stands before, in `wviewer::reload`, their one caller.
- `wviewer::auto_plot_strips` (the phase's strip under Replace): writes through the write it
  had, after `wviewer::owned_clear`'s fold, as before the round.
- The legend's fit (`wviewer::legend_fit` in `wviewer::regenerate`): cuts the names on a
  copy for the rect's text; the model and the record of what was drawn keep the whole
  names, and the fold reads no name back. No model change.
- V's `wviewer::view_keep`, `view_align`, `view_keep_subwin`, `view_within_x`,
  `xkind_user_strips`, `axis_hint`, `axis_simtype`, `replace_step_kind`: they work out what
  a rebuild is handed; none writes the model or rebuilds. V's one-line changes in
  `add_trace`, `axes_write`, `set_axis_scale`, `run_follow` are in procs the fence already
  holds; `history_step` captures before `state_apply`, as before.
- `wviewer::undrawn`, `undrawn_say`, `ase::ui::reload_undrawn`: read and say.
