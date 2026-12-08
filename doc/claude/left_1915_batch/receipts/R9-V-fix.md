# R9-V: the Waveform Viewer's strips: the rows three benches get refused at every run; a noise result on a logarithmic X; a strip that a plot makes under a typed X (issues 2023, 2024, 2027)

Builder of item V of the ninth round, 8 December 2026, 11:28 to 12:25 (100 minutes given). Copy
`/home/analog/g9v` at `bf872871b`, nothing committed. Probes, logs and pictures:
`/home/analog/gbs15/R9/V/`. All three issue numbers are used.

**Procs changed** (no C function):

- `src/wave_viewer.tcl`: `wviewer::axis_hint`, `wviewer::add_trace`, `wviewer::run_follow`,
  `wviewer::axes_write`, `wviewer::set_axis_scale`, `wviewer::history_step` (in each of the last
  five, one call: `wviewer::trace_simtype` became `wviewer::axis_simtype`), `wviewer::view_keep`,
  `wviewer::view_keep_subwin`, `wviewer::view_align` (one optional argument more, `nogive`),
  `wviewer::view_within_x` (the same), `wviewer::replace_step_kind` (one condition).
- `src/ase_window.tcl`: `ase::ui::auto_plot` (the block `if {$err ne {}}` of its loop over the
  rows: the line it says).

**Procs added**: `wviewer::axis_simtype`, `wviewer::xkind_user_strips`,
`ase::ui::plot_unknown_words`, `ase::ui::plot_unknown_token`, `ase::ui::plot_unknown_vars`.
(`ase::ui::plot_unknown_cure`, which the second reader's report names, is gone: its work is
split between the last two. See "The repair pass after the second reading" at the end.)

**Shared with the neighbour P** (`g9p`): `ase::ui::auto_plot` (only that block) and
`wviewer::add_trace` (only the call named above).

## What is built

### Issue 2023, card `bench-rows-refused-by-the-viewer-at-every-run` (`look`)

**Measured first, on the code before** (`/home/analog/gopw` as share, the user's start line on a
scratch copy of the workarea, `ngspice_state1`, Simulation > `Netlist and Run`, the real
simulator; `logs/r1_*_b.txt`): the card's "Today" is right for all three benches. One line per
row at every run, each ending at the viewer's `unknown token '<name>' (not an operator/function,
number or raw variable)`.

**Row or viewer:**

| bench | row | the results hold | at fault |
|---|---|---|---|
| `cmos_ac_sweep` | `gain15`, expression `gain` | no such vector | the row |
| `tb_ft_test` | `ft`, expression `ft` | no such vector | the row |
| `sky130_oscillator` | two rows, `@m.x4.xm1.<model>[id]` and `@m.x5...` | `i(@m.x4.xm1.<model>[id])`, `i(@m.x5...)` | the hand-over to the viewer |

`gain` and `ft` are `let` vectors of a `.control` script in the benches these were made from
(`sky130_tests/cmos_ac_sweep`, `sky130_tests/tb_ft_test`); the ASE-L benches have no script. The
oscillator's rows are saved by the run (`.save @m.x4.xm1...[id]` is in the netlist) and written
by the simulator as `i(@...[id])`; the Calculator reads the row (Value `wave`), the viewer's
lookup (`wviewer::validate_rpn`) has no step to that name.

**Built: the line says what the row needs** (`ase::ui::plot_unknown_words`, said by
`ase::ui::auto_plot` through issue 1986's `ase::ui::plot_refused_line`). The three clauses, as
printed, are quoted in the issue file. No saved state of the tree is changed.

**What following the cure taught** (COMMON.md point 9; `logs/r5_*_a.txt`): the results' own
spelling cannot be written in the refused row. The row's editor answers
`ase: i(@m.x4.xm1.msky130_fd_pr__nfet_01v8[id]) is a save -- add it under Saves`: a plain
current is not taken by the Measures tab (`ase::output_admit`), and a net typed there is
refused the same way. So the clause names the Saves tab and what to do with the refused row,
and a bare name is told its formula or its Plot tick, not "save it as a net". That was followed
as written: the current is drawn at `~` and after a run (`logs/r6_sky130_oscillator_a.txt`), a
formula in `gain15` is drawn (`logs/r6_cmos_ac_sweep_a.txt`, `r7_cmos_ac_sweep_a.txt`). The row
is named in the line as the pane shows it (`gain15`, the expression in parentheses), as issue
1986's lines name a row: the pane does not show the expression.

### Issue 2024, card `noise-result-is-drawn-on-a-linear-x` (`log`)

**Measured first**: the eighth round's record on the code before (`/home/analog/gbs15/R8/Vv/logs/p2_b.txt`,
part `B_noise`): every strip `X 1 .. 1e+06 logx=0` after Ctrl-R. The card's "Today" is right.

**Built**: the one rule, `wviewer::axis_hint`, answers a logarithmic X for `noise` as for `ac`
(no Y unit). `wviewer::axis_simtype` (new) is what the rule is asked with: a noise result whose
first vector is not `frequency` (the one-point totals) is asked as an operating point, so its
strip stays linear. Doors: a trace on a fresh strip (of the data in view, or of a second file
loaded beside it and asked for by name: the record such a search answers carries no vector
names, so the database is looked up by its index), the follow at every load, the user's mark,
the `u` of a run's plot.

In the user's form at 1366x768 (`logs/r3_a.txt`, bench `test_ac`, a noise file made with a copy
of the simulator): Select by Path, Ctrl-R: three strips `X 0 .. 6 logx=1` (before:
`1 .. 1e+06 logx=0`); `onoise_spectrum` on a new strip: logarithmic; the axis menu's `Linear X`
on it: `1 .. 1e+06`, marked the user's, kept through Ctrl-R, `u` and `U` walk it; a transient
run: the plain strips linear, the user's strips as they were; the viewer's bar: the same as
Ctrl-R. The operating-point file's line is as it was (beside the card, not built).

### Issue 2027, card `direct-plot-net-lands-in-an-empty-strip-under-a-typed-x` (`repair`)

**Measured first, well inside the 40 minutes given**: where it is decided is `wviewer::view_align`. A
strip that shares no trace with any strip on screen joins the X window of the nearest strip of
its subwindow whose X is known and "the same"; after the load the only strip that stores a
window is the user's own. Reproduced on the suite's fixture on the code before (row MS4:
`{v(b) 1 {-9 -8} -}` for the made strip). **The cure is confined**: two callers
(`wviewer::view_keep`, `wviewer::view_keep_subwin`) name the strips that carry the user's mark
(`wviewer::xkind_user_strips`), and `wviewer::view_align` takes no window from them. Shared X
Axis (the Graph menu's option, `wviewer::shared_graphs`) is another rule and is not touched.

In the user's form (`logs/q4_a.txt`, the eighth round reader's own probe `R8/Vv/q4.tcl` run as
it is, Direct Plot by its menu entry, a click on the wire and Escape): the record differs from
the reader's record of the eighth round in one line: the made strip reads
`g3 {v(minus)} X 0 .. 12 logx=1`, `Y 1 .. 1.1` (was `X -9 .. -8`, `Y 0 .. 0.01`). A Direct Plot
of the same analysis into a zoomed window still joins the zoom.

**The sibling at `u` of a run's plot** (`wviewer::replace_step_kind` took the window of the
first strip of the kind on screen, the user's when that came first): cured by one condition, row
MS3. In the real viewer the plot's own strip comes first and the picture is the same before and
after (`logs/n1_a.txt`, `n1_b.txt`, N7).

### Rows, and how each was seen red

All three suites were run with the Tcl before as share directory
(`XSCHEM_SHAREDIR=/home/analog/gopw/src`, both arms): `logs/three_before_display.txt`,
`logs/three_before_nogui.txt`.

| suite | red on the code before | green on the code before (guards of what must not change) |
|---|---|---|
| `test_ase_plot_row_cure_2023` (RC1 to RC5; RC6 to RC9 and the reds of the repairs are in the last section) | RC1 (3), RC2 (3), RC3 (1): no such proc; RC4: the three lines ended at `unknown token`, the expression alone in the head; RC5: the line of the row left | RC4 "the row beside them is plotted", the two "no background error" |
| `test_wave_noise_log_x_2024` (NX1 to NX8) | NX1 (2): `logx 0`; NX2 (4): the strips stay linear, the mark the other way round; NX3 (3): no such proc; NX4 (2): `0 {1 1e+06}`, and `{0 0}` for the second database; NX5: the card, `{v(a) 0 {1 1e+06} -}`; NX6 (2); NX7 | NX1 "an AC result reads as it did"; NX2 "the way back"; NX5 "the way back"; NX8 (the totals stay linear); the "no background error" rows |
| `test_wave_made_strip_x_2027` (MS1 to MS9) | MS1 (2): no such proc; MS2 (4) and MS3 (1): `wrong # args`; MS3 the `u` row: `{1 -9 -8}`; MS4, MS5: the made strip `{-9 -8}`; MS6: `{v(a) 1 {-9 -8} -}`; MS7: `{v(a) 0 {1000 1e+06} -}` | MS2 "a fresh strip beside one strip that stores a window joins it"; MS4 "`u` takes out the net"; MS8 (a run's plot into the user's subwindow: the run drops the stored X of every strip over another analysis, so nothing is handed on); MS9 (the window typed on a plain strip is still joined); the "no background error" rows |

Rows of other suites that stated what the change alters, brought along (four checks): AX2 of
`test_wave_ac_axes` (it listed `noise` among the analyses whose strip stays linear), RK14 of
`test_ase_replace_keeps_1765` and OV36 of `test_wave_overlay_latest_1780` (the head of the
line: `'C' (v(c))`), RK29 of `test_ase_replace_keeps_1765` (it states the argument list of
`wviewer::view_within_x`, which has one optional argument more). AX2 and RK29 were found red by
the family's run, not by reading.

### What was run, with the verdict lines

Through `tests/headless/run_suites.sh` with `nice -n 15 ionice -c 3 env -u DISPLAY
AUDIT_DISPLAY=private` (the display arm at `AUDIT_SCREEN=1920x1080x24`), one suite at a time,
as the last step, after the last change of a source file (`/home/analog/gbs15/R9/V/fam.sh`,
logs `logs/fam_display.txt`, `logs/fam_nogui.txt`, `logs/fam_logdir.txt`):

- **The three suites, display arm**: `test_ase_plot_row_cure_2023` ALL PASS (12 checks),
  `test_wave_noise_log_x_2024` ALL PASS (25), `test_wave_made_strip_x_2027` ALL PASS (22).
- **The three suites, `--nogui`**: ALL PASS (7), (11), (9), each with its one `skip:` line that
  names the rows which need a display.
- **`--logdir`** (rows that read what the Command window was told):
  `test_ase_plot_row_cure_2023` (12), `test_ase_plot_outputs` (295), `test_phase_rows_plot_1986`
  (189): 3/3 runs passed.
- **The family, display arm, 28 suites**: 27 passed in the run; the one red,
  `test_ase_replace_keeps_1765` (row RK29, the argument list of `wviewer::view_within_x`), was
  brought along and the suite run again alone: ALL PASS (274 checks),
  `logs/last_1765_display.txt`. The others: `test_wave_follow_at_reload_1987` (36),
  `test_phase_rows_plot_1986` (189), `test_ase_saved_results_1705` (92), `test_wave_ac_axes`
  (67), `test_wave_axes_dialog_1927` (220), `test_wave_axis_undo_and_follow_1971` (68),
  `test_wave_empty_strip_and_undo_1945` (70), `test_wave_fit_zoom_undo_1922` (161),
  `test_wave_grid` (766), `test_wave_overlay_latest_1780` (801), `test_ase_plot_outputs` (295),
  `test_ase_outputs_eval` (73), `test_wave_axis_menu` (69), `test_wave_axis_zoom` (371),
  `test_wave_subwindows` (610), `test_wave_split_keeps_axis_kind_1942` (79),
  `test_wave_undo_view_1781` (50), `test_wave_zoom_steps_1917` (125), `test_wave_tabs` (174),
  `test_wave_expr_reattach_1734` (76), `test_results_select` (378),
  `test_wave_wheel_axis_1910` (137), `test_wave_clear_all` (76), `test_wave_modes` (489).
- **The family and the fences, `--nogui`, 34 suites**: 33 passed in the run; the one red,
  `test_startup_quiz` (row A9: four of my `why` texts were over the budget of 420 characters),
  was repaired in the bank and run again with two fences: `test_startup_quiz` ALL PASS (458
  checks), `test_issue_stamp` (102), `test_registered_banner_1626` (10),
  `logs/last_quiz_nogui.txt`. In the run: the same 28 suites, and `test_issue_stamp` (102),
  `test_home_isolation` (123), `test_registered_banner_1626` (10), `test_ase_simchoice_1395`
  (31), `test_fluid_capture_1817` all passed.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- No source file changed after the family started, except the quiz bank's four texts; the two
  suites named above were run after those repairs.
- Two earlier family runs were stopped by me (my own process group) when a source file changed
  under them; their partial logs are `logs/fam_display_first_partial.txt` (it found AX2) and
  `logs/fam_display_second_partial.txt`.
- The full regression was not run (the driver's).

### Quiz

Three questions, and one corrected: `wv-noise-result-log-x` and
`wv-made-strip-not-the-users-window` under the new topic `Waveform viewer X axis` (2 of 6);
`ase-out-refused-row-says-what-to-write` under the new topic `ASE-L plot refusals` (1 of 6):
new topics, because `ASE-L outputs` and `Waveform viewer strips` are the neighbour P's ground.
Corrected: the `why` of `wv-reload-of-another-analysis-follows-the-axis` said "logarithmic for
an AC result, linear for anything else".

### Files changed (`git status --short`)

```
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M src/wave_viewer.tcl
 M tests/headless/test_ase_replace_keeps_1765.tcl
 M tests/headless/test_wave_ac_axes.tcl
 M tests/headless/test_wave_overlay_latest_1780.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2023-the-line-for-a-row-the-viewer-refuses-says-what-the-row-needs.md
?? doc/claude/issues/2024-waveform-viewer-a-noise-result-takes-a-logarithmic-x.md
?? doc/claude/issues/2027-waveform-viewer-a-strip-a-plot-makes-never-takes-the-x-window-of-a-strip-whose-kind-the-user-set.md
?? doc/claude/left_1915_batch/receipts/R9-V-fix.md
?? tests/headless/test_ase_plot_row_cure_2023.tcl
?? tests/headless/test_wave_made_strip_x_2027.tcl
?? tests/headless/test_wave_noise_log_x_2024.tcl
```

(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy before I started and is
not mine.) `tests/run_regression.tcl`: the three suites as lines of their own before
`"headless/test_no_untitled_litter"]` in both lists. `NUMBERING.md` is not touched.

The probe folder keeps two scratch copies of the workarea (`wa_a`, `wa_b`, 18 MB each, `src`
linked to my copy and to the code before) so that `start.sh` can be run again by a reader;
they can be removed when the item is read. Pictures of the noise drive: `shots/`.

### The states beside the item that were tried

- **Two screen sizes**: 1920x1080 and 1366x768 under openbox, in the user's form. No box, form
  or line over a status bar is added; the lines go to the Command window, whose text wraps.
- **2027**, on the suite's fixture, the code before against after (`logs/n1_b.txt`,
  `logs/n1_a.txt`): Shared X Axis on with the user's strip first (every strip takes its range
  and is empty, the new one too: the same before and after) and last (all show the sweep);
  single-plot with the user's strip as the target (the net lands in it, the Command window says
  `v(a) has no data in the window shown, press f in the viewer to fit.`: the same); a plain
  strip with a window typed over AC further away than the user's strip (the new strip now joins
  the plain one: **differs**, the cure); a second subwindow (the same); the user's strip alone
  with a range typed over the result in view (the new strip now shows the whole sweep, it
  joined the range: **differs**, the narrowing under Decisions); `u` and `u` after a run's plot
  (the same).
- **2024**: the way back, a second analysis of the same kind (AC and noise: no strip moves, row
  NX2), the totals alone (NX8), a file read by the engine without a display (NX3), an older
  state (a noise strip saved linear stays linear until the strips follow), a session log (its
  loads replay with the new rule).
- **2023**: the plot button and a run; the cures followed at both sizes; a second run with the
  rows as changed (`Status: Ready` each time, printed after every run of every probe); the
  sheet's title and autosave files after each probe (`modified=0`, no autosave file); without a
  display the plot does not run (RC1 to RC3 cover the clause there, and
  `ase::ui::plot_unknown_cure` calls nothing of Tk).
- **Not tried**: a second ASE-L session window on the same bench, a campaign under way,
  `Re-run Point` (none of them plots into the viewer: issue 1987's table); a run of a noise
  analysis from ASE-L with the simulator; a read-only run directory.

## Decisions that are the user's

1. **2023: the head of the line names the row by its name, the expression in parentheses**
   (nobody asked; the pane shows the name, and the line tells the user to act on "this row").
   The alternative: the expression alone, as before.
2. **2023: the oscillator's rows are told what to add; they are not made to plot.** The
   alternative is under Findings, F1.
3. **2023: the saved states of the three benches stay as they are** (the brief). The
   alternative: correct them in the tree.
4. **2024: no Y unit on a noise strip.** The alternative: the AC rule whole (`dB` for `db(...)`).
5. **2024: `Linear X` on a noise strip is now the user's own kind** and survives a load; `Log X`
   set by hand on a noise strip before this change keeps a mark that says nothing. Follows from
   the one rule.
6. **2024: versus frequency is read from the name of the X vector** (`frequency`).
7. **2027: never, as the card says**, also when the user's strip stores a range typed over the
   result in view and is the only strip that stores one: the new strip then shows the whole
   range where it joined that range before (N6). The alternative: withhold only a window the
   viewer knows to be of the analysis before (the strip would have to note it at the follow).
8. **2027: the same rule at `u` of a run's plot** (the sibling; one condition). The alternative:
   leave that door.

## Gaps I know of

- The cure "tick the row's Save and run again" was not followed with the simulator (the three
  benches save every net; the user's form reaches "check the name against the design", which
  was printed there).
- The Save tick of the new Saves row was left off in the oscillator drive (Save All covers the
  current there). What a run saves for a row `i(@device[id])` whose Save is ticked in a session
  with Save All off was not measured; the clause tells the user to keep the old row (its Plot
  unticked), and that row's save line is the one that was seen to work.
- A noise run from ASE-L itself was not driven with the simulator.
- A waveform kept on an earlier run of the totals reads as versus frequency (issue 2024, Limits).
- The family is the registered suites that name a proc I changed, the Shared X and view-keeping
  suites, and the fences; not every `test_wave_*` and `test_ase_*` suite (the driver's full
  regression does that).

## Findings

### F1 (MEDIUM, older, the user's or the driver's to decide): the oscillator's two rows could plot with no edit

The Calculator reads `@device[id]` (the rows' Value is `wave`); the viewer does not, and the
results' spelling `i(@device[id])` cannot be typed in that row (the Measures tab refuses a plain
current). So the bench's own saved rows can never plot as they are, and the cure is two steps in
another tab. One more step in the hand-over, where a current that misses is already looked up in
what the run wrote (`ase::ui::repair_currents`, `wviewer::repair_currents`: case only today),
would draw them and say which spelling it plotted. Probe: `logs/r1_sky130_oscillator_b.txt`
(the results' names), `logs/r5_sky130_oscillator_a.txt` (the editor's refusal). Not built: the
card chose the line.

### F2 (LOW, older, both trees): Shared X Axis on, the user's strip first with a stale typed range: every strip of the subwindow is empty

`logs/n1_b.txt` and `n1_a.txt`, N1. It is what the option says (every strip takes the first
strip's range); issue 1987's follow gives the plain strips an automatic X in the model and
Shared X hands them the first strip's range again. A card, if the user wants the follow to hold
under Shared X.

### F3 (LOW, older): the line for an operating-point file names an analysis nobody asked for

`wviewer: could not reload op.raw: nothing was read as its tran analysis; the viewer shows what
it showed` (`logs/r3_a.txt`, part D). Beside the card; not built, as the brief says.

### F4 (LOW, both trees, not looked into): `can't unset "fszshown(<key>,1)": no such variable`

The last error of the session (`errorInfo`) at the end of every probe in the user's form, on the
code before and after. Nothing shows on screen; whether it is caught was not looked into.

## The repair pass after the second reading

8 December 2026, 12:54 to 13:27 (50 minutes given). The rulings:
`/home/analog/gbs15/R9/rulings9_V.md`; the reader's report:
`/home/analog/gbs15/driver/verify9_V.md`. Each finding was reproduced on the first pass's Tcl
(kept as a share directory, `/home/analog/gbs15/R9/V/pass1share`: links to `src/` with the
three files of that pass in place) before anything was changed. Nothing committed.

**Procs changed in this pass**: `ase::ui::plot_unknown_words` (its arguments are now
`tok low saved tab allv alone from`), `ase::ui::auto_plot` (the same block as before, nothing
else). **Added**: `ase::ui::plot_unknown_token`, `ase::ui::plot_unknown_vars`. **Removed**:
`ase::ui::plot_unknown_cure`. `src/wave_viewer.tcl` is not touched by this pass. Quiz bank:
three texts and one proof.

| ruling | what was done | row, and its red on the first pass's Tcl |
|---|---|---|
| F1 REPAIR | Over a file picked by Path or a saved result the clause is `'v(c)' is not in picked.raw, the picked file this plot reads (Results > Select… picks another result)` (`... in the saved result 'gold' ...`). `ase::ui::plot_unknown_vars` says which result is plotted (`pf` of `ase::ui::auto_plot`, else `ase::result_view`). The clauses for a run's own results are as they were. | RC7 (Save ticked and unticked) and RC8 (a saved result): red with `not in the results of this run though the row's Save is ticked: check the name against the design` and `...tick the row's Save and run again`; RC2, the pure form |
| F2 REPAIR | The condition asks whether the ROW is the name alone (the expression handed to the viewer is one name). A formula over the current gets `the results hold it as 'i(@m...[id])': write that in the row (double-click it in the Measures tab)`. | RC1's second check (moved), RC9 (the reader's I5 and I6 in a run's plot, and the cure followed: no line): red with the Saves-tab clause |
| F3 REPAIR | The vector list is read and the lookup built once per plot, at the first refused row (`ase::ui::plot_unknown_vars`); the name comes from the viewer's refusal (`ase::ui::plot_unknown_token`); `wviewer::validate_rpn` is no longer called for the line. | RC6: a trace on `ase::ui::plot_unknown_vars` counts 1 at a run's plot with three refused rows, 1 at the plot button with one, 0 at a plot with none. Red: the proc does not exist on the first pass's Tcl, where the list was read once per refused row. RC3 holds the refusal's sentence and its reading together. |
| F4 | **Not repaired: not small.** A Limits line in issue 2024 with the reader's figures. Row NX4 now reads the window drawn (`-9.602 .. 6` on its fixture), so the row states the picture. The size is under "What is left". | NX4's new check is green on both: it pins what is drawn |
| F5 REPAIR | `wv-noise-result-log-x`: no "at every door: a run's plot". `wv-made-strip-not-the-users-window`: "Over a transient you set Log X ... An AC result then comes into view". Issue 2024's "a run's plot beside them" is gone. The topics are as they were. | `test_startup_quiz` |
| F6 REPAIR | One condition: a name followed by `(` that is none of `v(`, `i(`, `ph(`, `re(`, `im(` is said as a function the plot does not know. | RC2 (`dbb(v(a))`, `foo(v(a))`, and `ph(c)`, `re(c)`, `V(c)` that must not be called functions): red with `a value that a script of a bench computed` |
| the oscillator clause, words only | `...add that in the Saves tab with Plot ticked (right-click there, Add…); keep this row and its Save, and untick its Plot`. Followed in the user's form with the allowed simulator copy (`logs/r9_sky130_oscillator_a.txt`): the current is drawn at `~` and after a run, the netlist keeps the first row's `.save @m.x4.xm1...[id]`. | RC1 first check, RC4: red with `and untick this row's Plot` |
| D1, D2, D3, the head, the hand-over step, the `.save i(@device[id])` line, Shared X, O1, O2 | CARD or CONFIRM CARD: not changed. Limits and Open lines written: issue 2027 Open 1 (the reader's two facts and the narrower alternative), issue 2024 Limits and Open 5 and 6, issue 2023 Limits and Open 6. | - |

**F3, the measured times** (the reader's `p23f.tcl`, copied to `V/` and run against my copy,
load about 10; `logs/p23f_p1.txt`, `logs/p23f_a.txt`): a run's plot with 60 refused rows.

| result | the first pass's Tcl | now | the reader's "Before" |
|---|---|---|---|
| 5000 vectors | 3.5 s | 1.0 s | 0.85 s |
| 20000 vectors | 25.3 s | 6.1 s | 5.4 s |

The reader's other scenarios on my copy now: `logs/p23d_a.txt` (the picked file, both ticks:
the new sentence), `logs/p23_a.txt` (I5, I6: `write that in the row`; F, G: the function
clause).

**Suites after the pass** (`V/fam2.sh`): through `tests/headless/run_suites.sh`, `nice -n 15
ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private`, one at a time.

- **`--nogui`, the whole family and the fences, 34 suites** (`logs/p2_fam_nogui.txt`): 34/34
  runs passed.
- **With a display, first run** (`logs/p2_fam_display_partial.txt`): the 2023 suite (26
  checks), `test_wave_noise_log_x_2024` (26), `test_wave_made_strip_x_2027` (22),
  `test_wave_ac_axes` (67), `test_ase_replace_keeps_1765` (274) passed.
  `test_wave_overlay_latest_1780` was RED on OV36: that row picks the lines of the plot by the
  words `picked in Results > Select`, and my new clause for a picked file used the same words.
  **The clause was reworded** (`..., the picked file this plot reads`), so that no row of
  another feature moves; nothing in that suite was changed in this pass.
- **After that last change** (`V/fam3.sh`; `logs/p3_a_display.txt`, `p3_b_nogui.txt`,
  `p3_c_logdir.txt`, `p3_d_display.txt`): with a display `test_ase_plot_row_cure_2023` ALL PASS
  (26 checks), `test_wave_overlay_latest_1780` (801), `test_phase_rows_plot_1986` (189),
  `test_ase_outputs_eval` (73), `test_wave_follow_at_reload_1987` (36),
  `test_ase_saved_results_1705` (92), `test_results_select` (378),
  `test_wave_axis_undo_and_follow_1971` (68),
  `test_ase_plot_outputs` (295; in the first run of this pass it had not ended after nine
  minutes at a load of 30, inside the simulator run that suite makes itself, and I stopped my
  own run). `--nogui`, 15/15 runs passed: the three
  suites (11, 11, 9), `test_wave_overlay_latest_1780` (167), `test_ase_replace_keeps_1765` (78),
  `test_wave_ac_axes` (54), `test_ase_plot_outputs` (131), `test_phase_rows_plot_1986` (189),
  `test_ase_saved_results_1705` (79), `test_issue_stamp` (102), `test_home_isolation` (123),
  `test_startup_quiz` (458), `test_registered_banner_1626` (10), `test_ase_simchoice_1395` (31),
  `test_fluid_capture_1817`. `--logdir`: `test_ase_plot_row_cure_2023` ALL PASS (26).
- **The reds of the new rows on the first pass's Tcl** (`logs/p2_red_display.txt`,
  `p2_red_nogui.txt`): `test_ase_plot_row_cure_2023` 15 FAILED (11 passed) with a display, 9
  FAILED (2 passed) without. The pure rows are red there because the proc's arguments changed
  with the repair; the reds that state the repairs are RC4, RC6, RC7 (two), RC8 and RC9, with
  the values in the table above. `test_wave_noise_log_x_2024` is green on both (its new check
  pins a picture that this pass did not change).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

**The simulator** (COMMON.md point 53): `V/start.sh` puts `/home/analog/gbs15/R9/simbin` first
on `PATH`, refuses to start when `readlink -f "$(command -v ngspice)"` is not inside it, and
notes the binary in `logs/sim_<name>.txt`. In this pass: one start, two runs, the binary
checked on the running process (`/proc/<pid>/exe`: `/home/analog/gbs15/R9/simbin/ngspice`).
**In the first pass 30 simulator runs of mine (15 starts of the user's form) used the linked
binary** inside `ngspice-ver_54`, through `~/.local/bin/ngspice`.

**What is left**

- F4, the size: about 40 minutes with rows. The window of the new strip comes from the older
  rule for a second file (the reader's O2, a card): the engine fits an automatic X over the
  files it holds. To give the strip the range of its own result, `wviewer::add_trace` would
  have to read the X range of a database that is not in view (a switch of the engine's
  database and back) and store it on the strip; a strip that stores a window is then no longer
  automatic for the follow and for the window a new strip joins. That is beyond one condition.
- F1's rows are on the suite's fixture (and the reader's `p23d.tcl`); a picked file and a saved
  result were not driven in the user's form in this pass.
- A known function that the plot could not work out for another reason would be called "no
  function the plot knows" (issue 2023, Limits).


## The last small pass after the closing read

8 December 2026, 13:51 to 13:57 (25 minutes given). The closing read's findings N1, N2 and
N3 (`/home/analog/gbs15/driver/verify9_V.md`, "Findings of the closing read"). Nothing
committed. The Tcl this pass started from is kept as a share directory,
`/home/analog/gbs15/R9/V/pass2share`, for the reds.

**Procs changed** (only `src/ase_window.tcl`; lines added and removed against that Tcl):

| proc | code | header comment |
|---|---|---|
| `ase::ui::plot_unknown_words` (one optional argument more, `iq`) | +8 -4 | +16 -11 |
| `ase::ui::plot_unknown_vars` (one optional argument more, `sim_t`; its answer has one key more, `iq`) | +8 -2 | +3 -1 |
| `ase::ui::auto_plot` (the same block: it hands `$sim_t` on and passes `iq`) | +3 -2 | - |

Nothing else of the source is touched: not `src/wave_viewer.tcl`, not the quiz bank (its
proof calls the clause without `iq`, which gives the sentence it states).

- **N1** (the spelling the clause said to write, `2*i(@m...[id])`, is left out of the plot):
  a formula over the current is told the Calculator's name for a current of the analysis the
  plot reads (`calc::aq_analyses`, `calc::aq_qualify`): over a transient `the results hold it as
  'i(@m...[id])': write 'it(@m...[id])' for it in the row (double-click it in the Measures
  tab)`. Row **RC9** now takes the spelling from the line itself, writes it in both rows,
  presses the plot button and reads the TRACES: `v(a)`, `i(@...) -1 *`, `2 i(@...) *`, with no
  `cannot auto-plot` and no `not plotted` line. Red on the Tcl before: the line says
  `write that in the row`, the row follows it with `i(...)`, and the trace `2 i(@...) *` is
  missing beside a `not plotted` line. **RC1** has one check more (the pure form, `it` and
  `if`). Issue 2023's sentence is rewritten: the Measures tab takes `i(...)` and the plot
  leaves it out; the clause names `it(...)` at once.
- **N2** (a bare name over a picked file or a saved result was told to pick another result):
  the picked-result clause is asked only for a name a result can hold (`v(...)`, `i(...)`,
  `@device[parameter]`, `...#branch`); a bare name keeps its own sentence whichever result is
  in view. Rows: **RC2**'s picked-result check (changed: `gain` over a picked file), **RC10**
  (new, with a display: the row `gain15` over a file picked by Path, the plot button). Red on
  the Tcl before: `'gain' is not in picked.raw, the picked file this plot reads`.
- **N3**: issue 2024's Limits line names the way to see the spectrum (Graph > `Axes…`, X typed
  on that strip) and says what `f` does there, with the reader's figures.

**Suites** (`V/fam4.sh`): through `tests/headless/run_suites.sh`, `nice -n 15 ionice -c 3 env -u
DISPLAY AUDIT_DISPLAY=private`, one at a time, after the last change.

- **The reds, on the Tcl this pass started from** (`logs/p4_red_display.txt`,
  `p4_red_nogui.txt`): `test_ase_plot_row_cure_2023` 5 FAILED (24 passed) with a display: RC1's
  new check, RC2's picked-result check, RC9 (both checks), RC10; 2 FAILED (10 passed) without.
- **`--nogui`** (`logs/p4_nogui.txt`), 8/8 runs passed: `test_ase_plot_row_cure_2023` ALL PASS
  (12 checks), `test_wave_noise_log_x_2024` (11), `test_wave_made_strip_x_2027` (9),
  `test_wave_ac_axes` (54), `test_ase_replace_keeps_1765` (78),
  `test_wave_overlay_latest_1780` (167), `test_issue_stamp` (102), `test_startup_quiz` (458).
- **With a display** (`logs/p4_display.txt`), 6/6 runs passed: (29), (26), (22), (67), (274),
  (801), in that order of suites. `--logdir`: `test_ase_plot_row_cure_2023` ALL PASS (29).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- No simulator was run in this pass.

**Not built**: nothing of the three. The spelling comes from the analysis the plot reads; where
the Calculator has no name for a current of that analysis the line keeps `write that in the
row` (issue 2023, Limits).

## What the driver must decide

- F4 of the second reading is left with a Limits line (about 40 minutes; "What is left" above).
- F1: build the hand-over step for `@device[id]` (then the oscillator's two lines go away), or
  keep the line alone (the rulings make it a card).
- Decision 1 (the head of the line) changed one check each in two suites of other features.
- Decision 7 (2027 holds also for a range typed over the result in view).
