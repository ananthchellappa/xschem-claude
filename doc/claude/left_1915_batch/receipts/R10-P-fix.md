# R10-P: the Waveform Viewer's sentences (issues 2063 to 2067)

Tenth round of the batch of issue 1915, item P, builder. Copy `/home/analog/g10p` (a linked
worktree, detached at `70c93099c`); probes, logs and pictures in `/home/analog/gbs15/R10/P/`.
Nothing committed. All five numbers are used: 2063, 2064, 2065, 2066, 2067.

## Procs changed or added (full names; Tcl only, no C)

(The first cut's list. THE LAST PASS changed `ase::ui::reload_refuse` and
`ase::ui::reload_undrawn` once more: section "Last pass", which is the last state. THE REPAIR
PASS changed more: `wviewer::door_undrawn`,
`wviewer::undrawn_say`, `wviewer::rawbar_load`, `wviewer::legend_fit`, `wviewer::one_point_say`,
`ase::ui::reload_refuse`, `ase::ui::reload_undrawn`, `ase::ui::reload_nocurve_why`,
`ase::ui::plot_unknown_words`, `ase::ui::dp_finish`, `ase::ui::pd_finish`, and added
`ase::ui::lbl_nocurve_nodata`, `ase::ui::lbl_nocurve_expr`: section "Repair pass", which also
says where "What is built" below is no longer the last state: the second cut of issue 2066 is
out, the doors take a row of another analysis out, `ase::ui::reload_refuse` and
`wviewer::undrawn_say` are no longer untouched.)

`src/wave_viewer.tcl`
- added `wviewer::result_name` (2063)
- changed `wviewer::expr_lost_msg` (2063: one line at its top; its two `[file tail $c]` are `$c`)
- changed `wviewer::reload` (2064: the `nothing to reload` arm; three lines before its last `return 1`)
- added `wviewer::reload_gone`, `wviewer::raw_short`, `wviewer::door_undrawn`, `wviewer::read_other` (2064)
- changed `wviewer::rawbar_load` (2064 and 2065: five lines after its `wviewer::follow_moved`)
- added `wviewer::one_point`, `wviewer::one_point_say` (2065)
- changed `wviewer::attach_raw` (2065: one line after its `wviewer::expr_remake`)
- changed `wviewer::legend_fit` (2066); comments only in `wviewer::regenerate` (one comment line at
  the call of `wviewer::legend_fit`) and in the header blocks above `wviewer::name_cut` and
  `wviewer::undrawn_say`
- NOT changed: `wviewer::undrawn`, `wviewer::undrawn_say`, `wviewer::drawable`, `wviewer::name_cut`,
  `wviewer::legend_px`, `wviewer::held_keys`, `wviewer::traces_drop`

`src/ase_window.tcl`
- changed `ase::ui::reload_undrawn` (2064: the words of its line, `ase: no curve for …`)
- changed `ase::ui::auto_plot` (2064: the branch with no row to draw; 2067: one argument more at
  the call of `ase::ui::plot_unknown_words`)
- changed `ase::ui::dp_finish`, `ase::ui::pd_finish` (2064: one `if` line each, after their
  `wviewer::data_from_read`)
- changed `ase::ui::plot_unknown_words` (2067: a ninth argument `an`, default `{}`, and two clauses
  at its top)
- changed `ase::ui::reload_nocurve_why` (2064: a fourth argument `st`, default `{}`: the session's
  state, which chooses the cure the line ends with); `ase::ui::reload_undrawn` passes it
- NOT changed: `ase::ui::reload_refuse`, `ase::ui::nocurve_note`,
  `ase::ui::plot_refused_line`, `ase::ui::plot_unknown_vars`, `ase::ui::plot_legend_name`,
  `ase::ui::value_cell`, `ase::ui::mags_lines`, `ase::output_admit`

`src/startup_quiz_bank.tcl`: six questions added, one corrected (section Quiz).
`tests/run_regression.tcl`: five suites in `hcases` and in `dcases`, before `test_no_untitled_litter`.

## What is built

"Today" was measured first for every card, on the code before the change: each new suite was run
with `XSCHEM_SHAREDIR=/home/analog/gbs15/R10/P/pre_src` (a copy of this copy's `src` taken before
the first edit; the binary is unchanged, there is no C in the item). The reds are the "Today"
figures; they are in each issue file's first section and in `logs/<suite>.gui.pre.log`.

### 2063 (`name`): the `is empty` lines name a saved result by its name

Today (confirmed): after Results > `Select…` of a saved transient and Ctrl-R, the reload's line
named `tranres` and the `is empty` line beside it `tbrw_ase.raw` (the fixture's file name; the
card's `test_ac_ase.raw`). Built: `wviewer::result_name` (the rule `wviewer::db_label` has for a
saved result, with no analysis after it), used once at the top of `wviewer::expr_lost_msg`, so
all five sentences that name the result follow. A results file that is not a saved result keeps
its file name. The line's cure (the AC analysis in view again) was followed right after.

### 2064 (`say`): the other doors say the rows with no curve; Ctrl-R says a file gone or cut short

Today, each door DRIVEN on the code before (issue 2064's table): a file typed in the viewer's
bar, a Direct Plot, a Plot Difference and the plot button with no row ticked said nothing of the
row; the Value cell read `wave` at all of them (and in the user's form on `/home/analog/gopw`,
card L2 run as typed: nothing after the Direct Plot, the cell `wave`). Ctrl-R with the
file gone: `nothing to reload: no result file is attached to this window`; a file cut to a third:
`reloaded …` alone.

Built:
- `wviewer::door_undrawn token ?rf? ?type?`: the reload's own `wviewer::undrawn` and
  `wviewer::undrawn_say`, called by the four doors after a read: `ase::ui::auto_plot` (its branch
  with no row to draw), `ase::ui::dp_finish`, `ase::ui::pd_finish`, `wviewer::rawbar_load`. Nothing
  is counted there. (First cut: nothing was taken out either. Since the repair pass a row
  written for another analysis IS taken out at the last three, by the reload's rule: RP1.)
- The line's words name no door: `ase: no curve for <rows>: <why>` (it read `ase: no curve after
  the reload for …`), in `ase::ui::reload_undrawn`. One sentence, true at the reload, at the four
  doors and at a `u` (item V's `wviewer::step_rows` asks the same procs).
- A Direct Plot and a Plot Difference say it only when the read brought other data in view
  (`wviewer::read_other`, the load's own `same` record): they read at every press.
- `wviewer::reload_gone`: the file a reload would have read, when it was named and is gone:
  `wviewer: nothing to reload: <file> is no longer in <folder>; the viewer shows what it showed`.
- `wviewer::raw_short` (headers only): `wviewer: <result> ends early: its file holds fewer points
  than its header counts, and the curves end where the file does`, after the reload's
  own line. (The last words are what was measured: the engine holds every promised point, the
  last whole one repeated with its X.)
- The cure at the end of the line follows the state (`ase::ui::reload_nocurve_why` with the
  session's state): the reload's cure where a result of another analysis than the session's own
  is in view; the plot's own (`ase::ui::plot_refusal_cure`) where the analysis in view is the one
  the session's ticks plot. Found by card L2 run as typed: after a Direct Plot the Select form
  lists no result of the AC analysis, and the reload's cure could not be followed.

### 2065 (`say`): a result of one point is said

Today (confirmed): nothing said at a run's plot, at Ctrl-R, at a typed file. Built:
`wviewer::one_point` (every data set of the data read holds one point) and
`wviewer::one_point_say`, asked by `wviewer::attach_raw` after a read and by
`wviewer::rawbar_load`: `wviewer: <result> holds one point: no curve is drawn from it (a curve
needs two points)`. Nothing of the strip changes.

### 2066 (`cut`): every name of the legend is cut by its room

Today (confirmed): the strip was told to draw `out_differential_positive` and
`out_differential_negative` whole at 683 px. Built in `wviewer::legend_fit`: every waveform's
legend name (`wviewer::trace_label`) is measured and cut by the same rule; a plain signal gets
the cut text as a display name on the rect only. A digital strip is left alone; the ending of a
kept waveform (`wviewer::held_cue`) is not cut. The first cut also cut two names that the
middle cut made equal a second time, from where they first differ (`out...pos`, `out...neg`);
the second reader showed sets of names where that makes other names equal, and the repair pass
took it out: such names stay WHOLE (RP5).

### 2067 (`clauses`): the true cause for a row of another kind

Today (confirmed on one file with a transient, an AC sweep and a noise sweep): `check the name
against the design` for the net row over the noise sweep; `a value that a script of a bench
computed` for the noise row over the AC sweep. Built: two clauses at the top of
`ase::ui::plot_unknown_words`, which gets the analysis the plot reads as a ninth argument
(`ase::ui::auto_plot` passes `$sim_t`). Both cures followed as written, one after the other.

## Last pass (after the closing read; rulings `/home/analog/gbs15/R10/rulings10_P2.md`, points L1 to L6)

The closing read: `/home/analog/gbs15/driver/verify10_P2.md`. The repair pass's Tcl was kept
first (`/home/analog/gbs15/R10/P/p2_src`). ONE product change (L1, with L3's words in the same
proc); the rest is rows, papers and cards. NOT built, by the driver's ruling: the reader's F1
(`u` brings a taken-out row back: item V's `wviewer::step_rows` cures it at the join) and F2 (a
row on a tab that is not in front: the OPEN card P-o1).

Procs changed in the last pass: `ase::ui::reload_refuse` (the state's cure only where no result
is chosen in Results > Select), `ase::ui::reload_undrawn` (the same for the line of a row with
no data; `they draw again` on a line of several rows). Names and arguments as they were;
`ase::ui::reload_nocurve_why`, `wviewer::undrawn`, `wviewer::undrawn_say` untouched.

| point | what it became | rows | red where |
|---|---|---|---|
| L1 | where a result is chosen in Results > Select (`ase::ui::rsel_noted`) the line of a taken-out row names the select cure, as before the repair pass, and the line of a row with no data the reload's; the cure of the state (the ticks) only where none is chosen (card L2's Direct Plot) | 2064, band P2064-12 (the reader's `p8.tcl` row X3: the AC plot, the transient ticked too, Results > Select of the run's transient, Ctrl-R; the cure followed as written: both rows drawn, the AC row the file's AC magnitude) | its first row red on the repair pass's Tcl (`p2_src`: `logs/test_wave_other_doors_no_curve_2064.gui.p2_src.log`) |
| L2 | without `python3` only the comparisons against the file are not made: one `skip:` line says so and every other claim of band P2064-9 (and of P2064-12) is held | the suite run once as a machine without Python would (`P2064_NO_PYTHON=1`): 50 checks, the one `skip:` line (`logs/2064.nopython.log`) | (a row's shape, not a red) |
| L3 | a line that names more than one row says `they draw again` | 2064, band P2064-13 (two phase rows at a typed file) | red on `p2_src` |
| L4 | issue 2064's Limits: `u` and a taken-out row (what stands in this item alone, what issue 2086 does at the join); a row on a tab that is not in front; the Limit about a window of no session is gone; Open 6 added (stamp `open=6`). The quiz `why` of `wv-other-doors-say-a-row-with-no-curve` says "on the tab in front" and no "never" | `test_issue_stamp`, `test_startup_quiz` green | |
| L5 | a new OPEN card P-o1 (two parts, each run as typed at 1366x768: logs `reh/logs/card_o1_a.txt`, `card_o1r_a.txt`); Confirm P-c3 (a second `u` is issue 2086's ground) and P-c4 (what is seen at 1340 px) | section Cards | |
| L6 | the Join section names the rows the merge must ADD (the second `u` after a Direct Plot and after a Plot Difference, `u` after a typed file, the other way), each ending with the row out and its line once; the merged `gx_must` line | section Join, "After the last pass" | |

Rows of an older suite turned in the last pass (old claim against new): `test_reload_row_with_no_curve_2021`,
RN2 (two rows) and RN10: the line of nine, of two and of seven phase rows read `…; it draws
again when the viewer shows an AC analysis: …`; it reads `…; they draw again when …`. Same rows,
same counts; it is L3's rule (a line that rows share speaks of them in the plural). Red on
`p2_src` (`logs/test_reload_row_with_no_curve_2021.gui.p2_src.log`: those three).

What I ran (one process tree at a time, niced, the load read before every start;
`/home/analog/gbs15/R10/P/pass3.sh`, record `logs/pass3.txt`; figures are checks):

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_wave_is_empty_names_saved_2063` | PASS 5 | PASS 10 |  |
| `test_wave_other_doors_no_curve_2064` | PASS 6 | PASS 50 | PASS 50 |
| `test_wave_one_point_said_2065` | PASS 3 | PASS 8 |  |
| `test_wave_legend_cut_signal_2066` | PASS 2 | PASS 16 |  |
| `test_ase_row_other_kind_cause_2067` | PASS 8 | PASS 15 |  |
| `test_reload_row_with_no_curve_2021` | PASS 19 | PASS 63 |  |
| `test_wave_reload_1766` | PASS 8 | PASS 43 |  |
| `test_startup_quiz` | PASS 507 | PASS 592 |  |
| `test_wave_grid` | PASS 516 | PASS 770 |  |
| `test_issue_stamp` | PASS 102 | PASS 102 |  |
| `test_home_isolation` | PASS 123 | PASS 123 |  |

```
terminators: 2 (want 2)
hcases: 344 entries, last=headless/test_no_untitled_litter, dups=0
dcases: 286 entries, last=headless/test_no_untitled_litter, dups=0
quiz: complete=1 questions=310 dups=
ISSUE-STAMP: ok (0 problems)
```

## Repair pass (after the second reading; rulings `/home/analog/gbs15/R10/rulings10_P.md`, points RP1 to RP7)

The reader's report: `/home/analog/gbs15/driver/verify10_P.md`; its probes were copied to
`/home/analog/gbs15/R10/P/rp/` (not changed in place) and their rows rebuilt as rows of my
suites. The first cut's Tcl was kept first (`/home/analog/gbs15/R10/P/p1_src`): every new row
was run on the display arm against it AND against the Tcl of before (`P/pre_src`); record
`logs/reds2.txt`, logs `logs/<suite>.gui.p1_src.log`, `<suite>.gui.pre_src.log`.

Procs changed or added IN THE PASS (full names; Tcl only):

`src/wave_viewer.tcl`
- `wviewer::door_undrawn`: three optional arguments more (`refuse`, `same`, `exprs`); with
  `refuse` it asks `ase::ui::reload_refuse` as `wviewer::reload` does (nothing taken out first,
  `wviewer::capture_live_view_state`, the waveforms out, `wviewer::regenerate`): a new call site
  of `wviewer::regenerate $token`, entered in `test_wave_grid`'s first list
- `wviewer::undrawn_say`: a fifth optional argument `exprs`; a second line for expressions
- `wviewer::rawbar_load`: its call (`wviewer::door_undrawn $token $path {} 1 0 1`)
- `wviewer::legend_fit`: the second cut is out; names the cut would make equal stay whole
- `wviewer::one_point_say`: no kind after the file's name where the engine's kind is `op`

`src/ase_window.tcl`
- `ase::ui::reload_refuse`: the cure of a taken-out row follows the state (names, arguments as
  they were)
- `ase::ui::reload_undrawn`: a fourth optional argument `exprs`; rows of one cause share a line
  in the plural
- `ase::ui::reload_nocurve_why`: the cause of a row whose signal the result lacks names no vector
- added `ase::ui::lbl_nocurve_nodata`, `ase::ui::lbl_nocurve_expr`
- `ase::ui::plot_unknown_words`: what a net is and what a noise name is
- `ase::ui::dp_finish`, `ase::ui::pd_finish`: their one call line each

`tests/headless/`: `raw_points.py` (new: a Python read of one variable of a results file, by the
file's own bytes); `test_wave_grid.tcl` (one name and a comment); rows in my suites 2064 to 2067;
two rows of the 2021 suite turned.

### What each point became

| point | built | rows (suite, band) | red on the first cut (`p1_src`) | red on Before (`pre_src`) |
|---|---|---|---|---|
| RP1 | at a typed file, a Direct Plot and a Plot Difference a row written for another analysis leaves the viewer, its cell reads `no curve`, one line names it with the cure of the state; both ways; the row comes back by the cure | 2064, P2064-9: the typed file, the Direct Plot, `u`, Shift-u, the Plot Difference, the Direct Plot the other way | all six | all six |
| RP2 | at a typed file an expression with no curve is said: a row's by ASE-L's line, one plotted by hand by the viewer's own second line; no second line where the load spoke | 2064, P2064-10: the expression row, the viewer's two lines, a file of the same analysis | all three | all three |
| RP3 | rows of one cause share ONE line (first four names, a count); the cause names no vector; at Ctrl-R too | 2064, P2064-11: the typed file, Ctrl-R | both | both (the typed file said nothing there; Ctrl-R seven lines) |
| RP4 | over a noise result a net row gets the noise clause whatever its spelling (a bare name with Save ticked or in the Saves tab; `v(noise_out)`); a noise name is one the simulator gives | 2067, P2067-1 (two new rows), P2067-3 | three | they and the rows of the first cut |
| RP5 | the second cut is OUT (the smaller): names the middle cut would make equal stay whole; the card's pair is cut as it was | 2066, P2066-2 (the narrow room; the four names at 683, 500, 400, 300 px; four more sets), P2066-3 (the real viewer at 683 px) | four | they and the rows of the first cut |
| RP6 | the one-point line names the file alone where the engine's kind is the operating point's | 2065, P2065-3 | one | (red there for the line itself) |
| RP7 | papers and rows: below | | | |

What is drawn is held against a Python read of the file (`tests/headless/raw_points.py`: the
bytes of the block, no product code), in band P2064-9: under the AC row the AC magnitude of
`calc_fixture.raw` (20 values, `0.99503719 … 0.447213595`), under the transient row and under
the row that names no analysis the transient's column (101 values, `0 0 0 … 0.998302444`),
under the Direct Plot's own net `v(div)` its column, under `lp` after the typed file the typed
file's column (60 values). Without `python3` the band prints `skip:` and holds nothing.

Each cure named in a line of the pass is followed in a row, and the row draws after it: the
typed file's (`select a result that holds an AC analysis in Results > Select and press ~`: band
P2064-9, the AC magnitude again), the Direct Plot's (`tick the AC analysis, untick the transient
analysis and run`: P2064-9), the other way (`tick the transient analysis and run`: P2064-9), the
expressions' (`Results > Select …, then Ctrl-R` and `Ctrl-R computes it when the result it reads
is of the analysis it was computed on`: P2064-10, twice), the seven rows' (`a result that holds
them`: P2064-11), the bare-name net row's over a noise result (P2067-3).

**RP2, what the first try of the sentence taught**: the viewer's line for an expression first
ended `Ctrl-R computes it on the result it reads`; followed in the row, Ctrl-R read the session's
file as the transient and the expression, computed on the AC analysis, stayed empty. The
sentence now says when Ctrl-R computes it, and the row selects the AC result first.

### Rows of older suites turned in the pass (old claim against new)

- `test_reload_row_with_no_curve_2021`, RN1 (pure) and RN2: the cause of a row whose signal the
  result lacks read `the result in view holds no '<vector>'; it draws again when the viewer shows
  a result that holds it`; it reads `the result in view does not hold the row's signal; it draws
  again when the viewer shows a result that holds it`. Same rows, same counts. It is RP3's rule
  (the cause without the name, so that such rows share a line), not a weakening.
- my own first-cut rows: P2066-2 (the narrow room: `v(o...pos`, `v(o...neg` → both whole),
  P2066-3 (six names at 683 px: `out...pos`, `out...neg` → both whole; one row of it, "each
  shows its letters from where the two names first differ", is gone with the second cut; a row
  at 1150 px holds the middle cut where it keeps the two apart), P2065-3 (the glob for the file's
  name → the exact line), P2064-4 (the label alone).

### RP7, papers

- Quiz: the `why` of `wv-other-doors-say-a-row-with-no-curve` (a row of another analysis is
  taken out and said; rows of one cause share a line), of `wv-legend-cuts-a-long-signal-name`
  (names stay whole where no cut keeps them apart; its first option reworded) and of
  `ase-out-row-of-another-kind-is-told-the-true-cause` (however the net is written). Every proof
  still reads its call site (`test_startup_quiz` green on both arms).
- Issue 2064: points 1 (one line; the expressions) and 2 (a row of another analysis) of "What it
  does now" are new; the Limit "a row written for another analysis is still DRAWN" and Open 2 as
  it stood are gone (Open 2 now puts the built rule beside the other option); new Limits: the
  fourth door, a file typed again, an expression never computed again at the typed file, a
  saved result whose folder is gone. Issue 2066: the second cut's paragraph, one Limit and Open
  1 rewritten. Issue 2067: what a net and a noise name are; three Limits. Issue 2065: the kind.
- The Join section: "After the repair pass" (V's issue 2086 in three places with the text for
  each; the join row for `u` after a Direct Plot; my text of the corrected quiz question wins;
  `gx_must`).
- Cards: Look L2 with RP1's step (a named AC row), Look L3 (the line's new words), Confirm P-c3
  turned, Confirm P-c4 after RP5 with the four-name case, three Defect cards.

### What I ran in the repair pass (one process tree at a time, niced, the load read before every start)

The new rows against the first cut's Tcl and the Tcl of before (`/home/analog/gbs15/R10/P/reds2.sh`, display arm,
record `logs/reds2.txt`):

```
test_wave_other_doors_no_curve_2064 on p1_src: 11 FAILED (35 passed)
test_wave_other_doors_no_curve_2064 on pre_src: 24 FAILED (22 passed)
test_wave_one_point_said_2065 on p1_src: 1 FAILED (7 passed)
test_wave_one_point_said_2065 on pre_src: 5 FAILED (2 passed)
test_wave_legend_cut_signal_2066 on p1_src: 4 FAILED (12 passed)
test_wave_legend_cut_signal_2066 on pre_src: 6 FAILED (10 passed)
test_ase_row_other_kind_cause_2067 on p1_src: 3 FAILED (12 passed)
test_ase_row_other_kind_cause_2067 on pre_src: 12 FAILED (3 passed)
test_reload_row_with_no_curve_2021 on p1_src: 2 FAILED (61 passed)
test_reload_row_with_no_curve_2021 on pre_src: 13 FAILED (50 passed)
```

(`test_reload_row_with_no_curve_2021` there: its two turned rows, RN1 and RN2, on the first
cut; on the Tcl of before also the rows of the first cut's words.)

Then on this copy (`/home/analog/gbs15/R10/P/pass2.sh`, record `logs/pass2.txt`): every suite of mine on three
arms, the two turned suites, the family the reader lists, the fences, the suites of the doors.
Figures are checks.

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_wave_is_empty_names_saved_2063` | PASS 5 | PASS 10 | PASS 10 |
| `test_wave_other_doors_no_curve_2064` | PASS 6 | PASS 46 | PASS 46 |
| `test_wave_one_point_said_2065` | PASS 3 | PASS 8 | PASS 8 |
| `test_wave_legend_cut_signal_2066` | PASS 2 | PASS 16 | PASS 16 |
| `test_ase_row_other_kind_cause_2067` | PASS 8 | PASS 15 | PASS 15 |
| `test_reload_row_with_no_curve_2021` | PASS 19 | PASS 63 |  |
| `test_wave_reload_1766` | PASS 8 | PASS 43 |  |
| `test_wave_legend` | PASS 68 | PASS 79 |  |
| `test_row_legend_and_value_cell_2020` | PASS 27 | PASS 46 |  |
| `test_ase_plot_row_cure_2023` | PASS 12 | PASS 32 |  |
| `test_wave_noise_log_x_2024` | PASS 11 | PASS 26 |  |
| `test_wave_follow_at_reload_1987` | PASS 5 | PASS 36 |  |
| `test_wave_expr_reattach_1734` | PASS 35 | PASS 76 |  |
| `test_results_select` | PASS 378 | PASS 378 |  |
| `test_startup_quiz` | PASS 507 | PASS 592 |  |
| `test_issue_stamp` | PASS 102 | PASS 102 |  |
| `test_wave_grid` | PASS 516 | PASS 770 |  |
| `test_home_isolation` | PASS 123 | PASS 123 |  |
| `test_ase_saved_results_1705` | PASS 79 | PASS 92 |  |
| `test_no_untitled_litter` | PASS 21 | PASS 21 |  |
| `test_registered_banner_1626` | PASS 10 | PASS 10 |  |
| `test_ase_plot` | PASS 31 | PASS 161 |  |
| `test_ase_plot_difference_1727` | PASS 53 | PASS 209 |  |
| `test_ase_replace_keeps_1765` | PASS 78 | PASS 274 |  |
| `test_wave_overlay_latest_1780` | PASS 167 | PASS 801 |  |
| `test_phase_rows_plot_1986` | PASS 189 | PASS 189 |  |
| `test_ase_plot_outputs` | PASS 131 | TIMEOUT (after 200s) |  |
| `test_wave_made_strip_x_2027` | PASS 9 | PASS 22 |  |
| `test_wave_sigbrowser_i14` | PASS 56 | PASS 109 |  |
| `test_phase_own_strip_2022` | PASS 24 | PASS 45 |  |
| `test_ac_sum_of_magnitudes_2019` | PASS 60 | PASS 61 |  |
| `test_wave_empty_strip_and_undo_1945` | PASS 29 | PASS 70 |  |

```
terminators: 2 (want 2)
hcases: 344 entries, last=headless/test_no_untitled_litter, dups=0
dcases: 286 entries, last=headless/test_no_untitled_litter, dups=0
quiz: complete=1 questions=310 dups=
ISSUE-STAMP: ok (0 problems)
```

`test_ase_plot_outputs` on the display arm timed out at 200 s while the load stood at 17 (other
sessions' jobs; my batch had waited at 14 and started below it); run once more at a load of
11.6: `ALL PASS (295 checks)` (`logs/test_ase_plot_outputs.gui.log`). No other suite needed a
second run.

## The rows of the first cut, and how each was seen red

Every new row was seen RED against the Tcl of before: the suite run through
`tests/headless/run_suites.sh` with `XSCHEM_SHAREDIR=/home/analog/gbs15/R10/P/pre_src` (this
copy's `src` as it was before the first edit; same binary, the item has no C), display arm;
records `/home/analog/gbs15/R10/P/logs/<suite>.gui.pre.log`. Then green on this copy's Tcl on
both arms.

| suite | bands | red on the Tcl of before (display arm) | what stays green there |
|---|---|---|---|
| `test_wave_is_empty_names_saved_2063` | P2063-1 (both arms), P2063-2, P2063-3 | 5 red, 5 green: no `wviewer::result_name`; the card's line named `tbrw_ase.raw`; the other four lines; Ctrl-R's two lines named one result twice; a line of the reload named the file | the fixture rows, the cure followed, the last run's own file (it kept its file name before too) |
| `test_wave_other_doors_no_curve_2064` | P2064-1, P2064-2 (both arms), P2064-3 to P2064-8 | 13 red, 7 green: the words; the four call sites; the choice of the cure; `wviewer::door_undrawn`; `wviewer::raw_short` (two rows); the typed file, the Direct Plot (and its second press: the cell), the Plot Difference, the plot button with no row ticked said nothing; the file gone; the file cut short | fixtures, the cure of the typed file, the window that never read a file (the older sentence), `no background error` |
| `test_wave_one_point_said_2065` | P2065-1 (both arms), P2065-2 to P2065-4 | 5 red, 2 green (band P2065-1 stops at a proc that is not there): the question, the run's plot, Ctrl-R, the typed totals | the two-point and three-hundred-point row (nothing said, before and after) |
| `test_wave_legend_cut_signal_2066` | P2066-1 (both arms), P2066-2, P2066-3 | 7 red, 7 green: the rule's text; the signals left whole; not told apart by the cut; the narrow room; the digital strip (it was "left alone" only because every signal was); the card's window; the letters from the first difference | `wviewer::name_cut`'s own row (issue 2020's proc, unchanged), fixtures, the whole-name rows |
| `test_ase_row_other_kind_cause_2067` | P2067-1 (both arms), P2067-2 | 8 red, 1 green: every call with a ninth argument raised `wrong # args`; the call site; the three plots said the old causes | `no background error` |

A row of an older suite that was TURNED (old claim against new):

- `test_reload_row_with_no_curve_2021`, bands RN2, RN4, RN6, RN14 to RN17, RN19 (21 places, by one
  `sed`): the expected line read `ase: no curve after the reload for <rows>: <why>`; it now reads
  `ase: no curve for <rows>: <why>`. Same rows, same counts, same `<why>`; only the three words
  `after the reload` are gone. It is the user's rule of this round, not a weakening: the card
  `other-doors-…` has the line said at doors that are no reload, and one sentence that is true at
  each of them cannot name the reload. Whole on both arms after it (19 and 63 checks).
- the tip-of-the-day question `wv-reload-says-a-row-with-no-curve` (issue 2021): its `why` and one
  proof clause quoted the old words; both follow.

- `test_wave_reload_1766`, row RL9 (display arm; found by the suites of the doors I changed, run
  before the hand-back): a window whose session answers nothing, the file it attached removed,
  `wviewer::reload`. Old claim: one sentence, `wviewer: nothing to reload: no result file is
  attached to this window`, 0, nothing changes, nothing logged. New claim: the same four things
  with the sentence `wviewer: nothing to reload: rl8.raw is no longer in <its folder>; the viewer
  shows what it showed`. It is the card's own words ("says … though one was attached and is
  gone … say truly that the file is gone"), not a weakening: the count of sentences, the answer
  0, the unchanged strips and the empty log are held as before. The older sentence is kept
  under a row of its own, where it is true: P2064-7 (a window that never read a file).

No other row of an older suite was changed.

## What I ran in the first cut (one process tree at a time, `nice -n 15 ionice -c 3`, `env -u DISPLAY AUDIT_DISPLAY=private`, the load read before every start)

Through `tests/headless/run_suites.sh` (`/home/analog/gbs15/R10/P/run1.sh`), one suite per start. The last pass
(`/home/analog/gbs15/R10/P/final.sh`, record `logs/final.txt`): every suite of mine on three arms and against the
Tcl of before, the family the brief names, the registered suites that drive the doors I changed,
the fences. Figures are checks.

| suite | `--nogui` | display | `--logdir` | display, the Tcl of before |
|---|---|---|---|---|
| `test_wave_is_empty_names_saved_2063` | PASS 5 | PASS 10 | PASS 10 | 5 failed, 5 passed |
| `test_wave_other_doors_no_curve_2064` | PASS 5 | PASS 18 | PASS 18 | 12 failed, 6 passed |
| `test_wave_one_point_said_2065` | PASS 3 | PASS 8 | PASS 8 | 5 failed, 2 passed |
| `test_wave_legend_cut_signal_2066` | PASS 2 | PASS 14 | PASS 14 | 7 failed, 7 passed |
| `test_ase_row_other_kind_cause_2067` | PASS 5 | PASS 9 | PASS 9 | 8 failed, 1 passed |
| `test_row_legend_and_value_cell_2020` | PASS 27 | PASS 46 |  |  |
| `test_reload_row_with_no_curve_2021` | PASS 19 | PASS 63 |  |  |
| `test_ase_plot_row_cure_2023` | PASS 12 | PASS 32 |  |  |
| `test_wave_noise_log_x_2024` | PASS 11 | PASS 26 |  |  |
| `test_wave_legend` | PASS 68 | PASS 79 |  |  |
| `test_wave_follow_at_reload_1987` | PASS 5 | PASS 36 |  |  |
| `test_ase_saved_results_1705` | PASS 79 | PASS 92 |  |  |
| `test_wave_expr_reattach_1734` | PASS 35 | PASS 76 |  |  |
| `test_phase_own_strip_2022` | PASS 24 | PASS 45 |  |  |
| `test_ac_sum_of_magnitudes_2019` | PASS 60 | PASS 61 |  |  |
| `test_results_select` | PASS 378 | PASS 378 |  |  |
| `test_ase_plot` | PASS 31 | PASS 161 |  |  |
| `test_ase_plot_outputs` | PASS 131 | PASS 295 |  |  |
| `test_ase_plot_difference_1727` | PASS 53 | PASS 209 |  |  |
| `test_ase_replace_keeps_1765` | PASS 78 | PASS 274 |  |  |
| `test_wave_overlay_latest_1780` | PASS 167 | PASS 801 |  |  |
| `test_wave_reload_1766` | PASS 8 | 1 failed, 42 passed |  |  |
| `test_phase_rows_plot_1986` | PASS 189 | PASS 189 |  |  |
| `test_ase_terminal_pick_1724` | PASS 272 | PASS 272 |  |  |
| `test_ase_log_seam_0207` | - | PASS 49 |  |  |
| `test_ase_current_repair` | PASS 51 | PASS 54 |  |  |
| `test_wave_made_strip_x_2027` | PASS 9 | PASS 22 |  |  |
| `test_wave_sigbrowser_i14` | PASS 56 | PASS 109 |  |  |
| `test_issue_stamp` | PASS 102 | PASS 102 |  |  |
| `test_home_isolation` | PASS 123 | PASS 123 |  |  |
| `test_startup_quiz` | PASS 507 | PASS 592 |  |  |
| `test_registered_banner_1626` | PASS 10 | PASS 10 |  |  |
| `test_ase_simchoice_1395` | PASS 31 | PASS 31 |  |  |
| `test_wave_grid` | PASS 514 | PASS 768 |  |  |
| `test_no_untitled_litter` | PASS 21 | PASS 21 |  |  |

After that pass two things changed (row RL9 of `test_wave_reload_1766` turned, with a row for
the older sentence in my 2064 suite; a guard for a block written `unpadded` in
`wviewer::raw_short`, with its row), and a second batch ran (`/home/analog/gbs15/R10/P/extra.sh`, record
`logs/extra.txt`): those two suites again, and, each once, the registered suites that read what
a strip is told to draw (display arm: the legend's cut needs a font) and the ones that put a
result of one point near the viewer's load:

```
test_wave_reload_1766 nogui: PASS | test_wave_reload_1766 RESULT: ALL PASS (8 checks)
test_wave_reload_1766 gui: PASS | test_wave_reload_1766 RESULT: ALL PASS (43 checks)
test_wave_other_doors_no_curve_2064 nogui: PASS | test_wave_other_doors_no_curve_2064 RESULT: ALL PASS (6 checks)
test_wave_other_doors_no_curve_2064 gui: PASS | test_wave_other_doors_no_curve_2064 RESULT: ALL PASS (20 checks)
test_wave_other_doors_no_curve_2064 logdir: PASS | test_wave_other_doors_no_curve_2064 RESULT: ALL PASS (20 checks)
test_wave_other_doors_no_curve_2064 gui PRE: FAIL | test_wave_other_doors_no_curve_2064 RESULT: 13 FAILED (7 passed)
test_annot_show_menu gui: PASS | test_annot_show_menu RESULT: ALL PASS (36 checks)
test_annot_stale_0684 nogui: PASS | test_annot_stale_0684 RESULT: ALL PASS (56 checks)
test_annot_stale_0684 gui: PASS | test_annot_stale_0684 RESULT: ALL PASS (56 checks)
test_ase_window nogui: PASS | test_ase_window RESULT: ALL PASS (72 checks)
test_ase_window gui: PASS | test_ase_window RESULT: ALL PASS (392 checks)
test_op_annot nogui: PASS | test_op_annot RESULT: ALL PASS (486 checks)
test_op_annot gui: PASS | test_op_annot RESULT: ALL PASS (493 checks)
test_pin_marker_1724 nogui: PASS | test_pin_marker_1724 RESULT: ALL PASS (81 checks)
test_pin_marker_1724 gui: PASS | test_pin_marker_1724 RESULT: ALL PASS (151 checks)
test_wave_casemode nogui: PASS | test_wave_casemode RESULT: ALL PASS (74 checks)
test_wave_casemode gui: PASS | test_wave_casemode RESULT: ALL PASS (134 checks)
test_wave_empty_strip_and_undo_1945 nogui: PASS | test_wave_empty_strip_and_undo_1945 RESULT: ALL PASS (29 checks)
test_wave_empty_strip_and_undo_1945 gui: PASS | test_wave_empty_strip_and_undo_1945 RESULT: ALL PASS (70 checks)
test_calc_plot gui: PASS | test_calc_plot RESULT: ALL PASS (133 checks)
test_calc_wave_dest gui: PASS | test_calc_wave_dest RESULT: ALL PASS (125 checks)
test_divis_zero_1628 gui: PASS | test_divis_zero_1628 RESULT: ALL PASS (142 checks)
test_node_token_split gui: PASS | test_node_token_split RESULT: ALL PASS (174 checks)
test_wave_ac_axes gui: PASS | test_wave_ac_axes RESULT: ALL PASS (67 checks)
test_wave_axis_menu gui: PASS | test_wave_axis_menu RESULT: ALL PASS (69 checks)
test_wave_axis_zoom gui: PASS | test_wave_axis_zoom RESULT: ALL PASS (371 checks)
test_wave_clear_all gui: PASS | test_wave_clear_all RESULT: ALL PASS (76 checks)
test_wave_crossdb_trace gui: PASS | test_wave_crossdb_trace RESULT: ALL PASS (130 checks)
test_wave_cursor_crossdb gui: PASS | test_wave_cursor_crossdb RESULT: ALL PASS (93 checks)
test_wave_drag_preview gui: PASS | test_wave_drag_preview RESULT: ALL PASS (94 checks)
test_wave_modes gui: PASS | test_wave_modes RESULT: ALL PASS (489 checks)
test_wave_sigsearch gui: PASS | test_wave_sigsearch RESULT: ALL PASS (250 checks)
test_wave_split_strip gui: PASS | test_wave_split_strip RESULT: ALL PASS (223 checks)
test_wave_subwindows gui: PASS | test_wave_subwindows RESULT: ALL PASS (610 checks)
test_wave_trace_menu gui: PASS | test_wave_trace_menu RESULT: ALL PASS (407 checks)
test_wave_viewer gui: PASS | test_wave_viewer RESULT: ALL PASS (535 checks)
test_wave_wheel_axis_1910 gui: PASS | test_wave_wheel_axis_1910 RESULT: ALL PASS (137 checks)
```

And after the last change to `src/` (the guard for an `unpadded` block), the closing batch
(`/home/analog/gbs15/R10/P/closing.sh`, record `logs/closing.txt`): every suite of mine per arm, the two turned
suites, `test_wave_grid` whole and the fences that read files as text; then the nine cards
as typed (section Cards):

```
test_wave_is_empty_names_saved_2063 nogui: PASS ALL PASS (5 checks)
test_wave_is_empty_names_saved_2063 gui: PASS ALL PASS (10 checks)
test_wave_other_doors_no_curve_2064 nogui: PASS ALL PASS (6 checks)
test_wave_other_doors_no_curve_2064 gui: PASS ALL PASS (20 checks)
test_wave_one_point_said_2065 nogui: PASS ALL PASS (3 checks)
test_wave_one_point_said_2065 gui: PASS ALL PASS (8 checks)
test_wave_legend_cut_signal_2066 nogui: PASS ALL PASS (2 checks)
test_wave_legend_cut_signal_2066 gui: PASS ALL PASS (14 checks)
test_ase_row_other_kind_cause_2067 nogui: PASS ALL PASS (5 checks)
test_ase_row_other_kind_cause_2067 gui: PASS ALL PASS (9 checks)
test_wave_reload_1766 nogui: PASS ALL PASS (8 checks)
test_wave_reload_1766 gui: PASS ALL PASS (43 checks)
test_reload_row_with_no_curve_2021 nogui: PASS ALL PASS (19 checks)
test_reload_row_with_no_curve_2021 gui: PASS ALL PASS (63 checks)
test_wave_grid nogui: PASS ALL PASS (514 checks)
test_wave_grid gui: PASS ALL PASS (768 checks)
test_startup_quiz nogui: PASS ALL PASS (507 checks)
test_startup_quiz gui: PASS ALL PASS (592 checks)
test_issue_stamp nogui: PASS ALL PASS (102 checks)
test_issue_stamp gui: PASS ALL PASS (102 checks)
test_home_isolation nogui: PASS ALL PASS (123 checks)
test_home_isolation gui: PASS ALL PASS (123 checks)
test_ase_saved_results_1705 nogui: PASS ALL PASS (79 checks)
test_ase_saved_results_1705 gui: PASS ALL PASS (92 checks)
test_registered_banner_1626 nogui: PASS ALL PASS (10 checks)
test_registered_banner_1626 gui: PASS ALL PASS (10 checks)
test_no_untitled_litter nogui: PASS ALL PASS (21 checks)
test_no_untitled_litter gui: PASS ALL PASS (21 checks)
```

`tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10p`:

```
terminators: 2 (want 2)
hcases: 344 entries, last=headless/test_no_untitled_litter, dups=0
dcases: 286 entries, last=headless/test_no_untitled_litter, dups=0
quiz: complete=1 questions=310 dups=
ISSUE-STAMP: ok (0 problems)
```

`test_wave_markers` (known to time out, not registered) was not run. The full regression was
not run (the driver's). No suite needed a second run for the load.

## The user's form

Cards L1 to L5, L4b and the confirm cards' own runs c1, c2, c3 were run as typed at 1366x768 with
a copy of the user's settings (section Cards), on the last state of this copy (after the last
change to `src/`; pictures `reh/shots/card_<card>_a_*.png`: the legend of card L4 at 683 px is
`card_L4_a_L4.png`); L1 and L2 also on the code before the round (`/home/analog/gopw`, read
only), which gave "Today" in the user's form: the `is empty` line named `test_ac_ase.raw` beside
`reloaded tranres (tran)`; a Direct Plot onto the transient said nothing of `phout` and left its
cell at `wave`; Ctrl-R with the file moved away said `no result file is attached to this window`.

What the as-typed runs changed in the build:
- the cure at the end of the line (Confirm P-c2): card L2 could not follow the reload's cure
  after a Direct Plot;
- the Direct Plot row of issue 2064's table (it says nothing of the row; a first draft claimed a
  line of its own);
- issue 2067's sentence about the Value cell (a noise name over another result has an empty
  cell, not `no curve`).

Every sentence that names a cure was followed right after its failure:

| sentence | where followed | what happened |
|---|---|---|
| `… it draws again when the viewer shows the AC analysis` (`is empty`, 2063) | suite P2063-2 (Results > Select of the last run's AC row, Ctrl-R) | the row draws, no line |
| `… Results > Select of a result that holds one, then Ctrl-R` (2064, a typed file) | suite P2064-3 | the phase draws, cell `wave`, no line |
| `… untick the transient analysis and press ~ to plot the AC rows` (2064, a Direct Plot) | card L2 step 8, as typed | the phase draws, cell `wave` |
| `… tick the AC analysis, untick the transient analysis and run to plot the AC rows` (2064) | suite P2064-4 (the ticks set, a run) | the phase is plotted, cell `wave`, no line |
| `… select a noise result in Results > Select… and press ~` (2067) | suite P2067-2 | the noise row is drawn |
| `… select a result of another analysis in Results > Select… and press ~` (2067) | suite P2067-2 | the net row is drawn |

The sentences of 2064's file gone, file cut short and of 2065 name no cure: the file is gone or
damaged, the result has one point.

## The action log

`tests/headless/run_suites.sh --logdir` once for each of the five suites: green. And the 2064
suite once with a kept log (`logs/actlog/Xschem.log`): my doors add NO line of their own. The
sentences are comments (`#! ase: no curve for …`, `#! wviewer: nothing to reload: …`,
`#! wviewer: … ends early: …`), as every sentence of the Command window is; the live lines are
the doors' own, as before (`wviewer::rawbar_load <token> <file>`, `wviewer::reload <token>`). A
reload that found its file gone writes no `wviewer::reload` line (nothing was read), as before.

## What changed that nobody asked for (against the Tcl of before)

1. The reload's own line lost the words `after the reload` (Confirm P-c1; issue 2064, Open 1).
2. The cure at the end of that line can now be the plot's own, at Ctrl-R too (Confirm P-c2; issue
   2064, Open 5).
3. A file typed in the viewer's bar that holds no data for a row now turns that row's Value cell
   to `no curve`, and the next Ctrl-R onto a result that draws it turns it back (the cells follow
   the line, as at the reload).
4. In the legend, an expression's name in a room narrower than three letters is now cut to nine
   characters; it was left whole (issue 2066, Open 2).
5. Two names of one strip that the middle cut would make equal stay WHOLE (Confirm P-c4, after
   the repair pass; issue 2066, Open 1); this holds for two expression rows too, which issue
   2020 cut alike.
6. A plain signal whose name is cut is written on the strip's record in the form the engine has
   for a display name (`"cut;vector"`), as a named row always was; the model is untouched.
7. The load of ANY result of one point says its line, an operating point read into the viewer
   included (issue 2065, Limits).
8. (repair pass) At a file typed in the bar, a Direct Plot and a Plot Difference a row written
   for another analysis leaves the viewer (it was drawn from the result read): the reader's F1,
   ruled BUILD.
9. (repair pass) The cause of a row whose signal the result lacks reads `the result in view does
   not hold the row's signal; …` at Ctrl-R too (it named the vector), and such rows share one
   line.
10. (repair pass) The cure at the end of a taken-out row's sentence (`ase::ui::reload_refuse`)
    follows the state at Ctrl-R too, as the line of a row with no data does since the first cut.

## States beside the item that were driven (`probe_states.tcl`, `logs/probe_states.log`; cards)

- two tabs of the Waveforms window, the second in front, a file typed in the bar: ASE-L's line
  for the row on the first tab and the viewer's line for the waveform plotted by hand on the
  second, once each; the cell follows.
- a second ASE-L session window on the same bench: a Direct Plot in the first says its line and
  turns its own cell; the second session's cell and viewer are as they were.
- `u` and Shift-u after a Direct Plot that said a row: the plot's net goes and comes back,
  nothing is said, the cell keeps `no curve` (the transient stays in view).
- a saved result selected and its file removed, Ctrl-R: the line names the file and the saved
  result's folder; then the run's own file removed too: the same line; the waveforms stay.
- a file cut in the middle of a point (`probe_short.tcl`): the engine holds every promised
  point, the last whole one repeated with its X: the curves end where the file does.
- a second Direct Plot on the same result (card L2 step 7, suite P2064-4): nothing more.
- a window dragged wide after a cut (card L4 step 5, suite P2066-3): whole names again.
- no display: every suite green on `--nogui`; nothing in my paths calls `winfo`, `wm`, `font`
  unguarded (`wviewer::legend_px` asks `info commands font`, as before).
- a state saved before the change: the 2021 suite's bands RN16 and RN17 and
  `test_wave_expr_reattach_1734` load such states, green; the stored names are untouched (the
  legend's cut is on the strip only).
- NOT driven: a Waveforms window that belongs to no ASE-L session (a probe could not open one:
  F1); a campaign under way and a run under way (the reload is refused there as before; my doors
  stand behind the same refusals); a saved result of another bench; 1920x1080 (the cards ran at
  1366x768; the suites at 1920x1080).

## Quiz

Six questions added, all multiple choice (the share of false statements among the true/false
ones is as it was), each with a proof that reads the call site or calls the proc:

| id | issue | topic |
|---|---|---|
| `wv-is-empty-line-names-a-saved-result` | 2063 | `Waveform viewer sentences` (new) |
| `wv-other-doors-say-a-row-with-no-curve` | 2064 | `Waveform viewer sentences` |
| `wv-reload-says-a-file-cut-short` | 2064 | `Waveform viewer sentences` |
| `wv-result-of-one-point-is-said` | 2065 | `Waveform viewer sentences` (4 of 6) |
| `wv-legend-cuts-a-long-signal-name` | 2066 | `Waveform viewer legend` (new, 1 of 6) |
| `ase-out-row-of-another-kind-is-told-the-true-cause` | 2067 | `ASE-L plot refusals` (2 of 6 here; S adds one: 4 after the merge) |

Corrected: `wv-reload-says-a-row-with-no-curve` (issue 2021: its `why` and one proof clause
quoted `after the reload`). `ase-out-refused-row-says-what-to-write` (issue 2023) is untouched
here; S rewrote it: keep S's text and its two clauses about `@m.xm1[id]` (section Join).
`echo 'puts [info complete [read [open src/startup_quiz_bank.tcl]]]' | tclsh` says 1.

## Decisions that are the user's

1. The line's words at every door, the reload included: `ase: no curve for …` (Confirm P-c1).
2. The cure at the end of the line follows the state (Confirm P-c2).
3. At a typed file, a Direct Plot and a Plot Difference a row of another analysis is taken out
   and said, as Ctrl-R does; a second Direct Plot on the same result says nothing more (Confirm
   P-c3, turned in the repair pass).
4. Names that the middle cut would make equal stay whole (Confirm P-c4, after the repair pass).
5. The one-point line at every load, in the Command window (Confirm P-c5).
6. The words of the two new sentences of issue 2067 and of the three of issue 2064 (file gone,
   file ends early) and of issue 2065: new words are the user's; each is quoted in its issue
   file as the product prints it.
7. `ends early` at Ctrl-R only (issue 2064, Open 4).

## Gaps I know of

- (There is no Waveforms window of no ASE-L session: `wviewer::open` refuses a token that is no
  session's; the second reader's row `N`. A window whose session answers nothing is driven by
  row RL9 of `test_wave_reload_1766`.)
- In this copy alone a later `u` brings a taken-out row back, drawn from the result in view
  (issue 2064, Limits); a row on a tab that is not in front is not taken out (Open P-o1).
- The other half of issue 2067 (a net row over a noise result) and a results file cut short
  were not run in the user's form (suite only): the bench's state runs no noise analysis.
- A Plot Difference and the plot button with no row ticked: suite only on my side (bands
  P2064-5, P2064-6, P2064-9); the reader pressed both in the user's form (its cards `G1`, `G2`).
- 1920x1080 in the user's form: not run (the suites run at that size).
- Defect P-d2's points (b) and (c) are the reader's probes, not runs as typed; Confirm P-c3's
  last step did not read the Command window after `u` (the suite's row does).
- A Plot Difference with a row of another analysis in the user's form: suite only (P2064-9).
- A waveform kept on an earlier result whose name is cut: the ending is counted into the
  measure and not cut; no row drives it (no kept waveform with a long name in a fixture).
- `doc/claude/TEST_LESSONS.md` is not edited (several items would meet in it); the lesson of
  this item is under Findings, F3.

## Findings

### F1 (withdrawn): a Waveforms window of no ASE-L session
There is none (`wviewer::open` refuses a token that is no session's; closing the ASE-L window
closes its Waveforms window). The third place `wviewer::reload_gone` asks is never reached.

### F2 (LOW, older, known): at 1366x768 the user's saved main window is taller than the screen
1307x1040 on a 768 px screen: its status line is below the screen's edge. Every sentence of this
item is the Command window's, read with Alt+F5; the cards say so.

### F3 (a lesson, for `doc/claude/TEST_LESSONS.md` at the join): inside `namespace eval wviewer` the bare words `open` and `close` are the viewer's own procs
`wviewer::raw_short` first called `open $path r` and got `wviewer::open`, whose error a `catch`
turned into "not short": the row P2064-2 was red on the display arm and showed it. A proc of
that namespace that reads a file writes `::open` and `::close`.

### F4 (my ranking LOW; the reader's F1, HIGH, older): BUILT in the repair pass (RP1)
At a file typed in the viewer's bar, a Direct Plot and a Plot Difference a row written for
another analysis was drawn from the result read under its own name. It is taken out and said
there now, by the reload's rule; rows P2064-9, what is drawn held against a Python read of the
file. I had ranked it low because the card's word was "say"; the reader's point stands: beside
a line that reads as complete, a wrong curve under a right name is not low.

## What the driver must decide

1. Rows of older suites turned: the 2021 suite's words in the first cut (21 places) and, in the
   repair pass, RN1 and RN2 (the cause without the vector's name: RP3); row RL9 of
   `test_wave_reload_1766` (the sentence of a file that is gone).
2. At the merge (section Join, "After the repair pass"): the `sed` over V's suite; V's issue file
   2086 in three places, with the text for each; the list `gx_must` of `test_wave_grid` keeps
   V's `step_rows` AND my `door_undrawn`; my text of `wv-reload-says-a-row-with-no-curve` wins.
3. The ruling's words for the join row, "a `u` right after a Direct Plot must give back … the AC
   plot with the AC row drawn", cannot hold in either copy: `u` restores strips, not the result
   in view. What the join row holds instead: the row leaves once, at the Direct Plot, before the
   plot's undo point; `u` takes the plot's net out and says nothing; V's `wviewer::step_rows`
   finds nothing to take a second time.
4. Confirm P-c1 to P-c5 are the user's (P-c3 turned, P-c4 after RP5); Defect cards P-d1 to P-d3
   are older things, not built; Open P-o1 (a row on a tab that is not in front) is the user's
   choice, recommendation first, not built.
5. At the merge the join ADDS rows (section Join, "After the last pass"): the second `u` after
   a Direct Plot and after a Plot Difference, `u` after a typed file, the other way; each must
   end with the row out and its line once. They are red in the merged tree if V's call after a
   step is lost.

## Join with V, S and F

Read: `git -C /home/analog/g10v show 36c6b0634`, `git -C /home/analog/g10s show 50eae8d5a`,
`git -C /home/analog/g10f show 5405887eb`, for `src/wave_viewer.tcl` and `src/ase_window.tcl`, by
proc. None of the three changed a proc of `src/wave_viewer.tcl` that I changed. In
`src/ase_window.tcl` one proc is shared: `ase::ui::auto_plot` (S: four hunks; mine: two, at other
lines).

### What each of my changes must keep, per file and proc

`src/wave_viewer.tcl`
- `wviewer::expr_lost_msg`: its first line `set c [wviewer::result_name $c]` and `$c` where it read
  `[file tail $c]` (twice). Lost: rows P2063-1, P2063-2 red.
- `wviewer::reload`: (a) the arm `if {![llength $src]}` asks `wviewer::reload_gone` first; (b) the
  `catch { if {[wviewer::raw_short $rf]} … }` block stands AFTER `catch {wviewer::undrawn_say $token
  $dead $rf $type}` and before `return 1`. Lost: P2064-7, P2064-8 red. The quiz proofs of
  `wv-reload-says-a-row-with-no-curve` read `wviewer::undrawn_say $token $dead $rf $type` and
  `incr back -1` in this proc: both untouched.
- `wviewer::attach_raw`: `catch {wviewer::one_point_say $token}` right after
  `catch {wviewer::expr_remake $token $leave 0 $quiet}`, inside the branch of a load that read.
  Lost: P2065-2 red.
- `wviewer::rawbar_load`: after `catch {wviewer::follow_moved $token $was1987}`: the one-point line
  (with the viewer's context current) and `catch {wviewer::door_undrawn $token $path}`; both BEFORE
  `wviewer::rawbar_sync` and `wviewer::log_action`. Lost: P2064-3, P2065-3 red. The site adds no
  `wviewer::regenerate` call (`test_wave_grid`'s three lists are as they were: whole on both arms).
- `wviewer::legend_fit`: the whole proc is mine (S, V and F did not touch it; F's receipt says so
  of `wviewer::name_cut` and `wviewer::legend_fit`). Lost: P2066-1 to P2066-3 red.
- `wviewer::undrawn`, `wviewer::undrawn_say`: names and arguments as they were. V's
  `wviewer::step_rows` calls `::ase::ui::reload_refuse $token $type 0`, `::ase::ui::reload_refuse
  $token $type`, `wviewer::undrawn $token`, `wviewer::undrawn_say $token $dead $rf $type`: all four
  work unchanged on the merged tree.
- new procs, which no neighbour names: `wviewer::result_name`, `wviewer::reload_gone`,
  `wviewer::raw_short`, `wviewer::door_undrawn`, `wviewer::read_other`, `wviewer::one_point`,
  `wviewer::one_point_say`.

`src/ase_window.tcl`
- `ase::ui::reload_undrawn`: the line reads `ase: no curve for $whos: $why`. THIS MEETS V: V's
  `wviewer::step_rows` prints this line at `u` and Shift-u, and V's suite pins the old words.
  **At the merge, in the merged tree:**
  `sed -i 's/no curve after the reload for/no curve for/g; s/{ase: no curve after the reload\*}/{ase: no curve for*}/g' tests/headless/test_wave_undo_row_rule_2086.tcl tests/headless/test_reload_row_with_no_curve_2021.tcl`
  (five places in V's suite; the 2021 suite is already so in this copy, 21 places, and S changed
  six other lines of it: take S's lines, then the `sed`, which changes nothing twice). V's issue
  file `doc/claude/issues/2086-*.md` quotes the line once: the same replacement there. The base's
  issue 2021 quotes the old words three times as what that round printed: left as history; issue
  2064 says the new words. A wrong join is caught by `test_wave_undo_row_rule_2086` (rows V2086-2,
  red until the `sed`), by band RN2 and RN4 of the 2021 suite and by P2064-1.
- `ase::ui::auto_plot`: (a) in the branch `if {![llength $rows]}`, the lines
  `if {[wviewer::hold_settle $key]} { catch {wviewer::follow_moved $key $was_} ; catch
  {wviewer::door_undrawn $key $zrf $sim_t} }` (S's four hunks are further down: the note
  `was2072`, the `switch` on `$dest`, `ase::ui::plot_params`, the close of the Append step); (b) at
  the call of `ase::ui::plot_unknown_words` the last argument line reads
  `[dict get $look2023 iq] $sim_t]`. S's hunk that closes the Append step begins a few lines below
  it (after `catch {ase::ui::nocurve_note $key $nocv_}`): the merged proc holds both, mine first.
  Lost: P2064-1 (second row), P2064-6, P2067-1 (last row), P2067-2 red.
- `ase::ui::reload_nocurve_why`: the fourth argument `st` (default `{}`: a call with three
  arguments answers as before) and the block that asks `ase::plot_sim_type` and
  `ase::ui::plot_refusal_cure`; `ase::ui::reload_undrawn` passes `$st`. No neighbour changed
  either proc. V's `wviewer::step_rows` reaches it through `wviewer::undrawn_say`: at a `u` the
  line of a row with no data then ends with the plot's own cure where the analysis in view is
  the session's own. V's rows pin lines of `ase::ui::reload_refuse` (a row taken out, cure
  `ase::ui::plot_select_cure`), which this does not touch. Lost: P2064-1 (its row about the
  cure), P2064-4, P2064-5 red.
- `ase::ui::dp_finish`, `ase::ui::pd_finish`: one `if` line each after `wviewer::data_from_read`.
  No neighbour changed them. Lost: P2064-4, P2064-5 red.
- `ase::ui::plot_unknown_words`: the ninth argument and the two clauses BEFORE `set k "i(…)"`.
  S changed no word of it (its receipt says so). Lost: P2067-1 red.

### Where the neighbours' work meets mine beyond the procs

- **S (every unit a strip of its own, issue 2071)**: a dB row stands on its own strip after S. My
  rows read the legend strip by strip only where the layout is not S's ground: P2063-2's fixture
  row joins the strips' names (`concat`), P2067-2 does too, P2066-3 plots six signals of no unit
  (one strip before and after S), P2064-3 to P2064-5 plot a signal and a phase (two strips before
  and after S). If a row of mine goes red after the merge by its strips, it is one of these four
  fixtures.
- **S (issue 2074, the hand-over of `@device[parameter]`)**: P2067-1 asks
  `ase::ui::plot_unknown_words {@m.xm1[id]} … noise` directly (a pure row): it holds whatever S's
  step does before the line.
- **S's rewrite of the quiz question `ase-out-refused-row-says-what-to-write`**: keep S's text.
  Its two clauses about `@m.xm1[id]` are KEPT (settled so): they are true of
  `ase::ui::plot_unknown_words`, whose two branches for a device's current I did not remove.
  Whether a plot still reaches those branches after S's step is S's statement (no), not measured
  here; taking a branch out of a proc that S's step stands in front of is a change for the merged
  tree, not for this copy, where the branches are live (the 2023 suite's band RC4 drives one).
  If the join removes the branches, the two clauses go with them. My question for 2067
  is a new id (`ase-out-row-of-another-kind-is-told-the-true-cause`), topic `ASE-L plot refusals`
  (base 1, S 2, mine 1: 4 of 6 after the merge).
- **S's log comments for the `u` of a plot's step, V's `wviewer::history_step`**: untouched; my
  doors write no line to the action log (section "The action log").
- **F (a `+`/`-` of AC signals is the sum; the mark `|a|-|b|` removed)**: `wviewer::name_cut`'s
  branch for a mark in bars is left as it is (F's receipt: it meets one only in a state of before
  issue 2043). `wviewer::legend_fit` cuts the name the legend shows, whatever words F puts there;
  F's dead ends in `ase::ui::value_cell`, `ase::ui::plot_legend_name`, `ase::ui::mags_lines` and
  its call in `ase::ui::auto_plot` are not mine and not touched (the call of `ase::ui::mags_lines`
  stands below my line in `ase::ui::auto_plot`).
- **F's refusal of rows over 1998 tokens** (`wviewer::validate_rpn`): `wviewer::undrawn` asks
  `wviewer::validate_rpn`, so such a waveform would be listed as having no curve; it cannot be in
  the viewer (the add refuses it).
- **V's `wviewer::step_rows` and the record `reloadout`**: `ase::ui::reload_refuse` leaves a note
  for `ase::ui::reload_undrawn`; V's early return (`![llength $took] && $dead eq $was`) can leave
  one unread when a row's waveform stays for another row of the same text. The next
  `ase::ui::reload_undrawn` (a door of mine) then keeps that row's cell at `no curve`, which is what
  it read; no line is said of it (its `who` is empty). Named here, not changed.

### The rows that catch a wrong join

`test_wave_is_empty_names_saved_2063` (P2063-1, -2), `test_wave_other_doors_no_curve_2064`
(P2064-1 names every call site by its text; P2064-3 to P2064-8 drive them),
`test_wave_one_point_said_2065` (P2065-1 names the two call sites), `test_wave_legend_cut_signal_2066`,
`test_ase_row_other_kind_cause_2067` (P2067-1 names the call), `test_reload_row_with_no_curve_2021`
(the words), `test_wave_undo_row_rule_2086` (V's, after the `sed`), `test_startup_quiz` (the
proofs of my six questions read the call sites), `test_wave_grid` whole.


### After the repair pass (what the join needs beside the above)

- **`ase::ui::reload_refuse` is changed by me now** (names and arguments as they were: `key type
  ?drop?`): the cure at the end of a taken-out row's sentence follows the state, as
  `ase::ui::reload_nocurve_why` does: `ase::ui::plot_select_cure` where a result of another
  analysis than the session's own is in view, `ase::ui::plot_refusal_cure` where the analysis in
  view is the one the session's ticks plot. V's rows pin the first (`$SEL_AC`, after Results >
  Select of a saved transient and Ctrl-R: the session's own analysis is AC, the transient in
  view): unchanged by this. V did not change the proc.
- **`wviewer::undrawn_say token dead rf type ?exprs?`**, **`ase::ui::reload_undrawn key type dead
  ?exprs?`**: one optional argument more each (default 0: as before). V's call with four
  arguments is as it was.
- **`tests/headless/test_wave_grid.tcl`, the list `gx_must`**: V appends `step_rows`, I append
  `door_undrawn`, both at the end of the list's last line: the merged line ends
  `run_follow reload step_rows door_undrawn}` and both comment blocks stay. Lost: row
  `GX… door_undrawn folds the live rect state BEFORE it regenerates` is not asked, and the fence
  for call sites of `wviewer::regenerate $token` not in a list goes red.
- **V's issue file `doc/claude/issues/2086-*.md`, THREE places** (the reader's F10), with the text
  for each:
  1. the quote in "What it does now" (`ase: no curve after the reload for 'acv' (vf(lp)): …`):
     `ase: no curve for 'acv' (vf(lp)): Cannot plot vf(): the waveform viewer shows transient; select a result that holds an AC analysis in Results > Select and press ~ to plot the AC rows`
  2. the first Limit ("**The line says "after the reload"** at a press of `u`: the words are the
     reload's own (issue 2021; item P of this round owns them)."): take the Limit out; in its
     place, if a line is wanted: `- The line names no door (issue 2064): it reads the same at
     Ctrl-R, at a Direct Plot, at a file typed in the viewer's bar and at a press of `u`.`
  3. Open 2 ("**The words "after the reload" at a `u`** …"): take the item out and renumber
     (Open 3 becomes 2); the count `open=` in the file's stamp line goes down by one.
  V's suite: the `sed` above (five places).
- **The quiz question `wv-reload-says-a-row-with-no-curve`**: MY text wins in the merged bank (its
  `why` says `'no curve'` and its proof reads `{ase: no curve for }`); a sibling's copy of the
  base's question is red in `test_startup_quiz` against the merged `ase::ui::reload_undrawn`.
- **THE JOIN ROW for `u` after a Direct Plot** (the reader's "one row has three rules"): band
  P2064-9 of `test_wave_other_doors_no_curve_2064`, the two rows "`u` right after it takes the
  plot's net out and nothing more …" and "…and Shift-u brings the net back, the AC row not,
  without a line". What they hold in this copy AND must hold in the merged tree: the Direct Plot
  takes the AC row out itself, BEFORE the plot's undo point (`wviewer::plot_undo_open`), so the
  step `u` goes back to holds no waveform of that row; V's `wviewer::step_rows` then finds
  nothing to take (`ase::ui::reload_refuse` answers `{}`) and the rows with no data are the ones
  of before the press (`$dead eq $was`), so it returns without a word: the line is said ONCE,
  at the Direct Plot. If these two rows go red after the merge, V's `u` took the row out a
  second time or said the line again.
  WHAT `u` DOES NOT DO, in this copy and in V's: it does not bring the AC result back in view
  (the undo list restores strips, not the result: issue 2021's limit, which V's issue 2085
  keeps), so "the AC plot with the AC row drawn" is not what stands after `u`: the transient
  stays in view with the rows it can draw. The row comes back with the line's cure.
- **S's rows that read strips after a Direct Plot or a typed file with an AC row**: none read in
  S's suites by name; if one goes red after the merge by a missing waveform of a row written
  for another analysis, it is this rule.


### After the last pass: the rows the merge must ADD (the closing read's F1 and F7)

In this copy alone a LATER `u` brings a taken-out row back, drawn from the result in view (issue
2064, Limits: the first `u` after a typed file, the second after a Direct Plot or a Plot
Difference, where a step from before the door holds the row). V's `wviewer::step_rows` cures it
in the merged tree, if the join keeps V's call after every step: simulated by the reader on this
copy with V's calls in V's order (`/home/analog/gbs15/R10/Pv/p7.tcl`, row `VS`):
`ase::ui::reload_refuse key tran 0` answers `{0 v(lp)}`, the same with `drop`, then
`wviewer::undrawn_say` says the row's line and the row is out. The band P2064-9 of my suite
holds the FIRST `u` after a Direct Plot only. **The merge adds these rows** (to
`test_wave_undo_row_rule_2086` or to band P2064-9; the fixture is the reader's `p6.tcl`: the rows
`lp`, `acv` = `vf(lp)`, `phlp`; the run's AC plot; ONE waveform added by hand, so that a step
from before the door holds `acv`; then the door):

| row (the reader's) | steps | must end with |
|---|---|---|
| `T` | a transient file typed in the bar; `u` | `acv` OUT of the viewer, its cell `no curve`, its line said ONCE at this `u` (`ase: no curve for 'acv' (vf(lp)): Cannot plot vf(): the waveform viewer shows transient; select a result that holds an AC analysis in Results > Select and press ~ to plot the AC rows`); Shift-u: out, no second line |
| `P` | the transient ticked alone, a Direct Plot of `v(div)`; `u`; `u` | after the first `u`: the plot's net out, `acv` not back, no line (my row); after the SECOND `u`: `acv` out, its line once (`…; tick the AC analysis, untick the transient analysis and run to plot the AC rows`) |
| `Q` | the same with a Plot Difference of `v(lp)`, `v(div)`; `u`; `u` | as `P` |
| `R` (the other way) | rows `lp`, `trv` = `vt(lp)`, the transient plot, one waveform by hand; the AC ticked alone, a Direct Plot; `u`; `u` | after the second `u`: `trv` out, its line once (`ase: no curve for 'trv' (vt(lp)): Cannot plot vt(): the waveform viewer shows AC; tick the transient analysis and run to plot the transient rows`) |

In each, what stands under the row before the rule takes it out is the result in view's column
(the reader's table: 60 points `0.25 … 0.0766187`; 101 points `0 … 0.998302`; 20 points
`0.995037 … 0.447214`): after the rule nothing stands under it. "Once" is V's own guard (a press
that takes nothing out and finds the rows with no data unchanged says nothing).

The merged `gx_must` line, as the reader read it: `run_follow reload step_rows door_undrawn}`
(V's copy ends `run_follow reload step_rows}`, mine `run_follow reload door_undrawn}`).

The last pass changed `ase::ui::reload_refuse` and `ase::ui::reload_undrawn` once more (the cure
where a result is chosen in Results > Select; `they draw again` on a line of several rows):
names and arguments as they were; V's rows pin the select cure in a state where a result IS
chosen (a saved transient selected, then Ctrl-R, then `u`), which is what they get.

## Cards

Looks for what the user sees, confirm cards for the choices made that the cards did not make,
defect cards for older things met and NOT built.

EVERY CARD is whole in itself: its OWN four terminal lines, typed in a second terminal from the
root of the tree, make the scratch workarea `~/r10try_wa` anew (18 MB) and start xschem on the
bench `test_ac` with `--norecent` (the copy stays out of File > `Open recent`) and
`--netlist_path ~/r10try_wa/sim` (the netlist and the results of the card's run land in the
workarea, not in `~/.xschem/simulations`). No file of the tree is edited or saved, no card says
`git checkout`, and nothing is written into `~/.xschem` but the window's place
(`~/.xschem/geometry`, as after any start). Every card ends with its step to leave.

**EVERY CARD WAS RUN AS TYPED, off screen, AGAIN AFTER THE REPAIR PASS** (Look L1 to L5; Confirm
P-c1, P-c2, P-c3 as `c1`, `c2`, `c3`; P-c4 as `L4b`; P-c5 has the steps of L3 and is L3's run;
Defect P-d1 and P-d3 as `d1`, `d3`; Defect P-d2's steps were run as typed by the second reader,
its card `G2`; Open P-o1, new in the last pass, as `o1` and `o1r`). Changed by the pass: Look L2, Look L3 (one line's words), Confirm P-c3 (turned),
Confirm P-c4, and the three Defect cards are new. Each card's terminal lines verbatim by a shell
in a throwaway HOME (a copy of the user's settings: their key set, `num_threads=2`, the Tip of
the day on), at 1366x768 under a window manager, with nothing added to the start line
(`/home/analog/gbs15/R10/P/reh/typed.sh`, `cards.sh`; the lines in `reh/typed/lines_ac.txt`; the
steps pressed by `reh/sc/cards_p.tcl`, sourced from the HOME's `~/.xschem/colors`; the method and
the helpers are items J's and S's of this round and the ninth round's rehearsal library, read in
place). One start per card; logs `reh/logs/card_<card>_a.txt` (L1 to L5, L4b, c1, c2, c3, d1, d3
on this copy, each on the last state of the code) and
`card_L1_b.txt`, `card_L2_b.txt` (L1 and an earlier writing of L2 on the code before the round:
the card's lines typed from the root of `/home/analog/gopw`, so the binary and the Tcl are that
tree's, read only; the launcher is this copy's; they give Today in the user's form). Pictures:
`reh/shots/card_<card>_a_*.png` (the legend of card L4 at 683 px: `card_L4_a_L4.png`). What a card says is seen is what its
log holds. Each log ends with what the run left, the same in all: xschem ended by File >
`Quit Xschem` and `No` at `Save State?`; no recent list before or after; `geometry` the one file
written in the settings; the copy of `sky130A` equal to the tree's; `git status` of the tree's
`sky130A` empty; no autosave file; no `untitled` file at the root. Two things the runs did
otherwise than a hand: a path is put into an entry whole, not key by key; the terminal lines of
a step "in another terminal" are run by the probe, and the `rm -r` of the step to leave is the
launcher's removal of the throwaway HOME.

**The Command window.** At 1366x768 the window `xschem CIW` lies under the main window and the
ASE-L window, and the main window as the user saved it (1307x1040) is taller than the screen, so
its status line is below the screen's edge. Where a card reads a line: put the pointer over the
main window and press Alt+F5 (the window `xschem CIW` comes to the front: seen in every card
that reads a line, with the user's key set), or click its button in the task bar.

### Look L1 (issues 2063 and 2064): the lines of one reload name one result by one name

1. In a second terminal, from the root of the tree:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, click `ngspice_state1`,
   `OK`.
3. Simulation > `Netlist and Run`. Seen: `Status: Ready` on green after about 2 seconds; the
   Waveforms window (683 px wide) shows one strip, `out minus`.
4. Results > `Save…`; in the form `Save Results` type `tranres` at `Save As`, `OK`.
5. In the Analyses pane click the box under `Enable` in the row `tran` (it empties). Press the
   button `-->`; in the form `Add Output` type `db(vf(out))` at `Expression:`, tick `Plot`, `OK`.
   Press `~`. Seen: two strips over the AC result, `out minus db(vf(out))` and `phout`.
6. Results > `Select…`, click the row `tranres`, `Select`, `Close`.
7. Click on the Waveforms window and press Ctrl-R. Seen: both strips on the transient
   (`X 0 .. 1e-07`); `phout` and `db(vf(out))` keep their names with no curve; the Value cell of
   `phout` in the ASE-L window reads `no curve`.
8. Pointer over the main window, Alt+F5. **Seen in the Command window, three lines of that
   reload, ONE name for the result:**
   `wviewer: trace 'db(vf(out))' is empty: it was computed on the AC analysis and the viewer now shows the transient analysis of tranres; it draws again when the viewer shows the AC analysis`
   `wviewer: reloaded tranres (tran) (2 traces kept on an earlier run show it again)`
   `ase: no curve for 'phout' (ph(out)): Cannot plot ph(): the waveform viewer shows transient; it draws again when the viewer shows an AC analysis: Results > Select of a result that holds one, then Ctrl-R`
   (Before the change, run as typed on the code before: the first line ended
   `… the transient analysis of test_ac_ase.raw; …`, and the third began
   `ase: no curve after the reload for 'phout' …`.)
9. File > `Quit Xschem`; at `Save State?` press `No`. In the second terminal: `cd` and
   `rm -r ~/r10try_wa`.

### Look L2 (issue 2064): a Direct Plot onto another analysis takes the AC row out and says the rows with no curve; Ctrl-R says that the file is gone

(Changed in the repair pass: a named AC row `gain` and its step. Run as typed again, log
`reh/logs/card_L2_a.txt`.)

1. In a second terminal, from the root of the tree:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, click `ngspice_state1`,
   `OK`.
3. Press the button `-->`; in the form `Add Output` type `gain` at `Name:` and `vf(out)` at
   `Expression:`, tick `Plot`, `OK`.
4. Simulation > `Netlist and Run`. In the Analyses pane click the box under `Enable` in the row
   `tran` (it empties). Press `~`. Seen: two strips over the AC result, `out minus gain` and
   `phout`; the Value cells of `gain` and `phout` read `wave`.
5. Click the same `Enable` box of `tran` again (it is ticked; nothing is run).
6. In the ASE-L window: Results > `Direct Plot`; click the wire of the net `out` on the
   schematic; press Escape. **Seen: the waveforms show the transient (`X 0 .. 1e-07`); the row
   `gain` has LEFT the viewer (the first strip reads `out minus`), `phout` keeps its name with no
   curve, a third strip shows `v(out)`; the Value cells of `gain` and `phout` read `no curve`.**
   (Before the change `gain` stayed, drawn from the transient under its own name, its cell
   `wave`.)
7. Pointer over the main window, Alt+F5. **Seen in the Command window, two lines:**
   `ase: no curve for 'gain' (vf(out)): Cannot plot vf(): the waveform viewer shows transient; untick the transient analysis and press ~ to plot the AC rows`
   `ase: no curve for 'phout' (ph(out)): Cannot plot ph(): the waveform viewer shows transient; untick the transient analysis and press ~ to plot the AC rows`
8. Results > `Direct Plot` once more; click the wire of the net `minus`; Escape. Seen: `v(minus)`
   joins the third strip; no further line; both cells still read `no curve`.
9. The lines' cure, as written: click the `Enable` box of `tran` (it empties) and press `~`.
   **Seen: `gain` and the phase are drawn again over the AC result; both cells read `wave`.**
10. In another terminal (xschem holds the second):
    `mv ~/r10try_wa/sim/test_ac_ase.raw ~/r10try_wa/sim/moved.raw`
11. Click on the Waveforms window and press Ctrl-R. Seen: the waveforms stay as they were.
12. Pointer over the main window, Alt+F5. **Seen:**
    `wviewer: nothing to reload: test_ac_ase.raw is no longer in /home/<you>/r10try_wa/sim; the viewer shows what it showed`
    (before the change: `wviewer: nothing to reload: no result file is attached to this window`).
13. File > `Quit Xschem`; at `Save State?` press `No`. In the second terminal: `cd` and
   `rm -r ~/r10try_wa`.

### Look L3 (issues 2065 and 2064): a results file of one point typed in the viewer's own bar

1. In a second terminal, from the root of the tree:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, click `ngspice_state1`,
   `OK`.
3. Simulation > `Netlist and Run`. Seen: one strip, `out minus`, over the transient.
4. In another terminal (xschem holds the second), one line that writes a results file of ONE
   point, holding the net `out` alone:
   `printf 'Title: one point\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: 2\nNo. Points: 1\nVariables:\n\t0\ttime\ttime\n\t1\tv(out)\tvoltage\nValues:\n0\t0\n\t0.9\n' > ~/r10try_wa/sim/one.raw`
5. In the Waveforms window: View > `Signal Browser`; in the entry at its top (beside `Browse...`)
   type `~/r10try_wa/sim/one.raw` and press Return. Seen: the strip keeps its two names and shows
   no curve, on `X 0 .. 10e-6`.
6. Pointer over the main window, Alt+F5. **Seen in the Command window, two lines:**
   `wviewer: one.raw (tran) holds one point: no curve is drawn from it (a curve needs two points)`
   `ase: no curve for 'minus': the result in view does not hold the row's signal; it draws again when the viewer shows a result that holds it`
   (the second is issue 2064's door: the file typed holds no net `minus`. Before the change:
   neither line.)
7. File > `Quit Xschem`; at `Save State?` press `No`. In the second terminal: `cd` and
   `rm -r ~/r10try_wa`.

### Look L4 (issue 2066): two long signal names on a strip 683 px wide

1. In a second terminal, from the root of the tree:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, click `ngspice_state1`,
   `OK`.
3. Press the button `-->`; in the form `Add Output` type `out_differential_positive` at `Name:`
   and `out` at `Expression:`, tick `Plot`, `OK`. Once more: `out_differential_negative` at
   `Name:`, `minus` at `Expression:`, tick `Plot`, `OK`.
4. Simulation > `Netlist and Run`. **Seen: one strip of four names in a Waveforms window 683 px
   wide: `out`, `minus`, `out_di...itive`, `out_d...ative`**: the two long names cut in their
   middle, none running into the next, the two still told apart. (Before the change the two
   were drawn whole, into each other.)
5. Drag the right edge of the Waveforms window out to about twice its width (1300 px in the
   run). Seen: `out_differential_positive` and `out_differential_negative` whole again.
6. File > `Quit Xschem`; at `Save State?` press `No`. In the second terminal: `cd` and
   `rm -r ~/r10try_wa`.

### Look L5 (issue 2067): a noise name over another result is told what it is

1. In a second terminal, from the root of the tree:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, click `ngspice_state1`,
   `OK`.
3. Press the button `-->`; in the form `Add Output` type `onoise_spectrum` at `Expression:`,
   tick `Plot`, `OK`.
4. Simulation > `Netlist and Run`. Seen: one strip, `out minus`; the new row has no curve and an
   empty Value cell.
5. Pointer over the main window, Alt+F5. **Seen in the Command window:**
   `ase: cannot auto-plot 'onoise_spectrum': unknown token 'onoise_spectrum' (not an operator/function, number or raw variable); 'onoise_spectrum' is a vector of a noise result and the viewer shows a transient analysis: the row needs a noise result in view (select a noise result in Results > Select… and press ~)`
   (before the change the line ended `… names no vector of the results (a value that a script
   of a bench computed, a let of a .control block, is not in them): write the row's formula
   instead (double-click it in the Measures tab), or untick its Plot`.)
6. File > `Quit Xschem`; at `Save State?` press `No`. In the second terminal: `cd` and
   `rm -r ~/r10try_wa`.

NOT in a look card, and why: the other half of issue 2067 (a net row over a noise result) and
that cure followed need a noise result, which this bench's state does not run; they are held by
band P2067-2 of `test_ase_row_other_kind_cause_2067` on a results file with a transient, an AC
sweep and a noise sweep. A results file cut short (issue 2064) is held by band P2064-8; a Plot
Difference and the plot button with no row ticked by bands P2064-5 and P2064-6.

### Confirm P-c1 (issue 2064): the line reads `ase: no curve for …` at Ctrl-R too

The card chose "say the rows with no curve at those doors too". The line that Ctrl-R says since
issue 2021 read `ase: no curve after the reload for …`; said at a Direct Plot, at a typed file or
at a `u` those words are untrue. Built: ONE sentence with no door in it, at the reload as well.
The alternative: keep `after the reload` at the reload and say other words at the other doors.
Run as typed (log `reh/logs/card_c1_a.txt`).

1. In a second terminal, from the root of the tree:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, click `ngspice_state1`,
   `OK`.
3. Simulation > `Netlist and Run`. Results > `Save…`; type `tranres` at `Save As`, `OK`.
4. In the Analyses pane click the box under `Enable` in the row `tran` (it empties). Press `~`.
5. Results > `Select…`, click the row `tranres`, `Select`, `Close`. Click on the Waveforms window
   and press Ctrl-R.
6. Pointer over the main window, Alt+F5. **Seen:**
   `ase: no curve for 'phout' (ph(out)): Cannot plot ph(): the waveform viewer shows transient; it draws again when the viewer shows an AC analysis: Results > Select of a result that holds one, then Ctrl-R`
   (before: `ase: no curve after the reload for 'phout' (ph(out)): …`, the same after it).
7. File > `Quit Xschem`; at `Save State?` press `No`. In the second terminal: `cd` and
   `rm -r ~/r10try_wa`.

### Confirm P-c2 (issue 2064): the line ends with the cure that the state can follow

Found when card L2 was first run as typed: after a Direct Plot in that state the reload's cure
(`Results > Select of a result that holds one, then Ctrl-R`) could not be followed, because the
Select form then lists no result of the AC analysis (its lists: `Last run`, and under `Loaded`
`test_ac_ase.raw (tran)` alone). Built: where the analysis in view is the one the session itself
plots (its ticks) AND no result is chosen in Results > `Select…`, the line ends with the plot's
own cure; where a result is chosen there, or another analysis came by a typed file, with the
cure of that door, as before (Confirm P-c1, step 6; since the last pass also where the chosen
result is of the session's own analysis: band P2064-12). The alternative: the reload's cure
everywhere. Run as typed (log `reh/logs/card_c2_a.txt`).

1. In a second terminal, from the root of the tree:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, click `ngspice_state1`,
   `OK`.
3. Simulation > `Netlist and Run`. In the Analyses pane click the box under `Enable` in the row
   `tran` (it empties). Press `~`. Click the same box again (it is ticked; nothing is run).
4. In the ASE-L window: Results > `Direct Plot`; click the wire of the net `out` on the
   schematic; press Escape.
5. Pointer over the main window, Alt+F5. **Seen:**
   `ase: no curve for 'phout' (ph(out)): Cannot plot ph(): the waveform viewer shows transient; untick the transient analysis and press ~ to plot the AC rows`
6. Do what it says: click the `Enable` box of `tran` (it empties) and press `~`. **Seen: the
   phase is drawn again; the Value cell of `phout` reads `wave`.**
7. File > `Quit Xschem`; at `Save State?` press `No`. In the second terminal: `cd` and
   `rm -r ~/r10try_wa`.

### Confirm P-c3 (issue 2064; TURNED in the repair pass): at a Direct Plot, a Plot Difference and a file typed in the bar a row of another analysis is taken out and said, as Ctrl-R does

Built: at these three doors a row written for another analysis than the result read is not
drawn from it: its waveform leaves the viewer, its cell reads `no curve`, one line names it
with the cure of the state (the rule Ctrl-R has since issue 2021); `u` right after the Direct
Plot takes the plot's net out and nothing more. The other option: the row stays drawn from the
result read, under its own name, and only a line is said. (The first writing of this card had
that other option built: the reader read the values against the results file and the AC row
showed the transient's column.) A second Direct Plot on the same result says nothing more.
Run as typed (log `reh/logs/card_c3_a.txt`).

1. In a second terminal, from the root of the tree:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, click `ngspice_state1`,
   `OK`.
3. Press the button `-->`; in the form `Add Output` type `gain` at `Name:` and `vf(out)` at
   `Expression:`, tick `Plot`, `OK`.
4. Simulation > `Netlist and Run`. In the Analyses pane click the box under `Enable` in the row
   `tran` (it empties). Press `~`. Click the same box again (it is ticked; nothing is run).
5. Results > `Direct Plot`; click the wire of the net `out`; Escape. **Seen: `gain` has left the
   viewer; its Value cell reads `no curve`.**
6. Pointer over the main window, Alt+F5. **Seen: ONE line for the row,**
   `ase: no curve for 'gain' (vf(out)): Cannot plot vf(): the waveform viewer shows transient; untick the transient analysis and press ~ to plot the AC rows`
   (and the one for `phout`).
7. Click on the Waveforms window and press `u`. **Seen: the net `v(out)` of the Direct Plot is
   gone; `gain` is not brought back over the transient** (the strips read `out minus` and
   `phout`). That this `u` says no line is held by band P2064-9 of the suite, and the second
   reader read the Command window after it in its own run as typed: no `no curve` line beyond
   the two of step 6. A SECOND `u` is another item's ground (issue 2086, the `u` rule): where a
   step from before the Direct Plot holds the row, that `u` brings it back over the transient in
   this item alone, and the rule of issue 2086 takes it out again where the round is joined
   (section Join).
8. File > `Quit Xschem`; at `Save State?` press `No`. In the second terminal: `cd` and
   `rm -r ~/r10try_wa`.

### Confirm P-c4 (issue 2066; after the repair pass): names that the middle cut would make equal stay whole

The card chose the middle cut. Where the middle cut would give two names of one strip the same
text, built: both stay WHOLE, as every signal's name was before this issue (they touch their
neighbours, and two curves never stand under one name). The other options: both cut alike; a
second cut from where the names first differ (the first writing of this card: `out...pos`,
`out...neg`; with four names of two differential pairs it made `pos` and `neg` of one stage
equal, and it is taken out). The card's own pair is cut as before: card L4, step 4
(`out_di...itive`, `out_d...ative`). Run as typed (log `reh/logs/card_L4b_a.txt`).

1. In a second terminal, from the root of the tree:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, click `ngspice_state1`,
   `OK`.
3. Press the button `-->`; in the form `Add Output` type `xamp_xstage1_vout_pos` at `Name:` and
   `out` at `Expression:`, tick `Plot`, `OK`. Three times more: `xamp_xstage1_vout_neg` and
   `minus`; `xamp_xstage2_vout_pos` and `out`; `xamp_xstage2_vout_neg` and `minus`.
4. Simulation > `Netlist and Run`. **Seen: one strip of six names in a Waveforms window 683 px
   wide: `out`, `minus` and the four long names WHOLE** (they run into each other: a middle cut
   would read `xamp_..._pos` twice and `xamp_..._neg` twice, the two stages no longer told
   apart).
5. Drag the right edge of the Waveforms window out to about twice its width (1340 px in the
   run). Seen: the six names whole; each long name still runs about one letter into the next
   at that width, as before the round (they stand clear in a wider window).
6. File > `Quit Xschem`; at `Save State?` press `No`. In the second terminal: `cd` and
   `rm -r ~/r10try_wa`.

### Confirm P-c5 (issue 2065): the line is said at every load of a result of one point, and nothing changes on the strip

Built: the Command window's line at every load that read such a result (a run's plot, Ctrl-R, a
file typed in the viewer's bar), and nothing on the strip. The card's other option (`fit`: a
window around the point) was not chosen. Run as typed (it is card L3's run; log
`reh/logs/card_L3_a.txt`).

1. In a second terminal, from the root of the tree:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, click `ngspice_state1`,
   `OK`.
3. Simulation > `Netlist and Run`.
4. In another terminal (xschem holds the second):
   `printf 'Title: one point\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: 2\nNo. Points: 1\nVariables:\n\t0\ttime\ttime\n\t1\tv(out)\tvoltage\nValues:\n0\t0\n\t0.9\n' > ~/r10try_wa/sim/one.raw`
5. In the Waveforms window: View > `Signal Browser`; in the entry at its top type
   `~/r10try_wa/sim/one.raw` and press Return.
6. Pointer over the main window, Alt+F5. **Seen:**
   `wviewer: one.raw (tran) holds one point: no curve is drawn from it (a curve needs two points)`
   and on the strip the two names, no curve, `X 0 .. 10e-6`, as before the change.
7. File > `Quit Xschem`; at `Save State?` press `No`. In the second terminal: `cd` and
   `rm -r ~/r10try_wa`.

### Open P-o1 (older, NOT built; the closing read's F2): a row whose waveform is on a tab that is NOT in front is not taken out; back on its tab it is drawn from the result read

**Recommended: coming back to a tab, the rows of another analysis than the result in view are
taken out and said, by the rule of Ctrl-R** (small: one call where the viewer's tab changes; it
takes rows off a tab at a mere tab switch, a layout the user made). **Second option: each tab
keeps the result it was drawn from** (a feature of its own, to be sized). **Third: leave.**
Today, on every build (the same at Ctrl-R before this round: the rule of issue 2021 looks at
the tab shown): the door takes the row out on the tab in front only; a row on another tab
stays, and back on its tab it shows the other analysis' column under its own name, its Value
cell `wave`, and no line named it. Both parts run as typed (logs `reh/logs/card_o1_a.txt`,
`card_o1r_a.txt`).

Part A, a Direct Plot with the second tab in front:

1. In a second terminal, from the root of the tree:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, click `ngspice_state1`,
   `OK`.
3. Press the button `-->`; in the form `Add Output` type `gain` at `Name:` and `vf(out)` at
   `Expression:`, tick `Plot`, `OK`.
4. Simulation > `Netlist and Run`. In the Analyses pane click the box under `Enable` in the row
   `tran` (it empties). Press `~`. Seen: `out minus gain` and `phout` over the AC result; under
   `gain` the AC magnitude (121 points, `109.795 … 0.314`); its Value cell `wave`.
5. In the Waveforms window: File > `New Tab`. Seen: a tab row `Tab 1`, `Tab 2`, the second in
   front, empty.
6. In the ASE-L window click the `Enable` box of `tran` again (ticked; nothing is run). Results >
   `Direct Plot`; click the wire of the net `out`; Escape. Seen: `v(out)` on the second tab.
7. Pointer over the main window, Alt+F5. Seen: ONE new line,
   `ase: no curve for 'phout' (ph(out)): Cannot plot ph(): the waveform viewer shows transient; untick the transient analysis and press ~ to plot the AC rows`;
   none for `gain`, whose Value cell reads `wave`.
8. Click `Tab 1` in the tab row of the Waveforms window. **Seen: `out minus gain` and `phout`;
   under `gain` stands the TRANSIENT's `v(out)` (1008 points, `0.910089 … 0.910277`) under the
   AC row's name; its cell reads `wave`.**
9. File > `Quit Xschem`; at `Save State?` press `No`. In the second terminal: `cd` and
   `rm -r ~/r10try_wa`.

Part B, Ctrl-R with the second tab in front (the same before this round):

1. In a second terminal, from the root of the tree:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, click `ngspice_state1`,
   `OK`.
3. Press the button `-->`; in the form `Add Output` type `gain` at `Name:` and `vf(out)` at
   `Expression:`, tick `Plot`, `OK`.
4. Simulation > `Netlist and Run`. Results > `Save…`; type `tranres` at `Save As`, `OK`. In the
   Analyses pane click the box under `Enable` in the row `tran` (it empties). Press `~`.
5. In the Waveforms window: File > `New Tab`.
6. Results > `Select…`, click the row `tranres`, `Select`, `Close`. Click on the Waveforms
   window and press Ctrl-R.
7. Pointer over the main window, Alt+F5. Seen:
   `wviewer: reloaded tranres (tran) (3 traces kept on an earlier run show it again)` and
   `ase: no curve for 'phout' (ph(out)): Cannot plot ph(): the waveform viewer shows transient; it draws again when the viewer shows an AC analysis: Results > Select of a result that holds one, then Ctrl-R`;
   no line for `gain`.
8. Click `Tab 1` in the tab row. **Seen: under `gain` the transient's `v(out)` (1008 points,
   `0.910089 … 0.910277`); its cell reads `wave`.**
9. File > `Quit Xschem`; at `Save State?` press `No`. In the second terminal: `cd` and
   `rm -r ~/r10try_wa`.

### Defect P-d1 (older, NOT built; the reader's F9): a saved result selected, then its folder moved away: Ctrl-R reads the last run and says only what it read

The same on the code before this round (the reader's probe rows `B.renamed`, `B.deleted`). Run
as typed (log `reh/logs/card_d1_a.txt`).

1. In a second terminal, from the root of the tree:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, click `ngspice_state1`,
   `OK`.
3. Simulation > `Netlist and Run`. Results > `Save…`; type `tranres` at `Save As`, `OK`.
4. In the Analyses pane click the box under `Enable` in the row `tran` (it empties). Press `~`.
5. Results > `Select…`, click the row `tranres`, `Select`, `Close`.
6. In another terminal (xschem holds the second):
   `mv ~/r10try_wa/sim/saved ~/r10try_wa/sim/saved_away`
7. Click on the Waveforms window and press Ctrl-R.
8. Pointer over the main window, Alt+F5. **Seen:
   `wviewer: reloaded test_ac_ase.raw (ac) (3 traces kept on an earlier run show it again)`: the
   last run was read. Nothing says that the selected result `tranres` is gone, and the ASE-L
   window's title still reads `… test_ac — tranres …`.** (With the saved result's FILE alone
   removed the line of issue 2064 names it: `… is no longer in …`.)
9. File > `Quit Xschem`; at `Save State?` press `No`. In the second terminal: `cd` and
   `rm -r ~/r10try_wa`.

### Defect P-d2 (older, NOT built; the reader's F11): after the plot button with no row ticked the cells read `wave` beside an empty strip; the lines name no session; a folder in a file's place

Three things beside the item, the same on the code before this round.
(a) run as typed by the reader (`/home/analog/gbs15/R10/Pv/reh/logs/card_G2_a.txt`); (b) and (c)
are the reader's probes (`/home/analog/gbs15/R10/Pv/p3.tcl` row `W.dp2`, `p5.tcl` row
`U.folder`), not cards for a hand.

1. In a second terminal, from the root of the tree:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, click `ngspice_state1`,
   `OK`.
3. Simulation > `Netlist and Run`. Results > `Save…`; type `tranres` at `Save As`, `OK`.
4. In the Analyses pane click the box under `Enable` in the row `tran` (it empties). Press `~`.
5. In the Outputs pane click the box under `Plot` in the rows `out`, `minus` and `phout` (each
   empties).
6. Results > `Select…`, click the row `tranres`, `Select`, `Close`. Press `~`. **Seen (a): the
   Command window says `ase: no waveform output has Plot ticked`; the Waveforms window shows one
   empty strip on `X 0 .. 10e-6`, logarithmic, over the transient; the Value cell of `phout`
   reads `wave` with nothing in the viewer.**
7. File > `Quit Xschem`; at `Save State?` press `No`. In the second terminal: `cd` and
   `rm -r ~/r10try_wa`.

(b) With two ASE-L session windows on one bench that both hold a row `phlp`, the line of a door
in the second reads the same in the one Command window: it names no session. (c) With a FOLDER
of the result file's name in the file's place, Ctrl-R says `… is no longer in …`.

### Defect P-d3 (older, NOT built; the tail of the reader's F2): an expression is never computed again at a file typed in the viewer's bar, also where the file holds its nets

The same on the code before this round; since this round's repair pass the Command window says
so (issue 2064). Run as typed (log `reh/logs/card_d3_a.txt`).

1. In a second terminal, from the root of the tree:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, click `ngspice_state1`,
   `OK`.
3. In the Analyses pane click the box under `Enable` in the row `ac` (it empties: the run then
   writes the transient alone, so that a copy of its file comes up on the transient).
   Simulation > `Netlist and Run`. Seen: one strip, `out minus`, over the transient.
4. In the Waveforms window: Graph > `Add Trace...`; type `v(out) v(minus) -` at `Expression:`,
   `OK`. Seen: a third name, `expr1`, and its curve, the difference (the strip's Y reaches down
   to -0.0027).
5. In another terminal (xschem holds the second):
   `cp ~/r10try_wa/sim/test_ac_ase.raw ~/r10try_wa/sim/copy.raw`
6. In the Waveforms window: View > `Signal Browser`; in the entry at its top type
   `~/r10try_wa/sim/copy.raw` and press Return. **Seen: `out` and `minus` are drawn from the copy;
   `expr1` has NO curve (the Y axis is back at `0.9 .. 0.92`), though the copy holds both nets
   and is of the same analysis.**
7. Pointer over the main window, Alt+F5. Seen (new with this round):
   `wviewer: trace 'expr1' has no curve: an expression is not computed again on a file typed in the viewer's bar; Ctrl-R computes it when the result it reads is of the analysis it was computed on`
8. Click on the Waveforms window and press Ctrl-R. Seen: `wviewer: reloaded test_ac_ase.raw
   (tran)`, and the difference is drawn again.
9. File > `Quit Xschem`; at `Save State?` press `No`. In the second terminal: `cd` and
   `rm -r ~/r10try_wa`.

## Files changed (`git status --short`, the last state, after the last pass)

```
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M src/wave_viewer.tcl
 M tests/headless/test_reload_row_with_no_curve_2021.tcl
 M tests/headless/test_wave_grid.tcl
 M tests/headless/test_wave_reload_1766.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2063-the-is-empty-lines-of-the-waveform-viewer-name-a-saved-result-by-its-name.md
?? doc/claude/issues/2064-the-other-doors-onto-another-result-say-the-rows-with-no-curve-and-ctrl-r-says-a-file-gone-or-cut-short.md
?? doc/claude/issues/2065-a-result-that-holds-one-point-is-said-by-the-waveform-viewer.md
?? doc/claude/issues/2066-every-name-of-the-waveform-viewers-legend-is-cut-by-its-room-a-signals-too.md
?? doc/claude/issues/2067-a-row-of-another-kind-than-the-result-in-view-is-told-the-true-cause.md
?? doc/claude/left_1915_batch/receipts/R10-P-fix.md
?? tests/headless/raw_points.py
?? tests/headless/test_ase_row_other_kind_cause_2067.tcl
?? tests/headless/test_wave_is_empty_names_saved_2063.tcl
?? tests/headless/test_wave_legend_cut_signal_2066.tcl
?? tests/headless/test_wave_one_point_said_2065.tcl
?? tests/headless/test_wave_other_doors_no_curve_2064.tcl
?? tests/headless/wave_sentences_lib.tcl
```

Nothing committed, pushed, fetched or stashed; no worktree command was run; nothing was written
into the user's tree, `/home/analog/gopw`, another item's copy, `~/.xschem` or
`~/.xschem/simulations` (the cards' runs wrote into throwaway HOMEs under
`/home/analog/gbs15/R10/P/reh/`, removed at each run's end; every probe and suite wrote under
its own scratch folder by a full path). Snapshots: `snap.sh P 1` (the first cut), `snap.sh P 2`
(the repair pass), `snap.sh P 3` (the last pass).

## Time and the load

First cut: 08:30:37 to 09:42 (`date`), 72 minutes of the 130. Repair pass: 10:14:04 to 10:55,
of 80 minutes. Last pass: 11:28:34 to 11:39, of 35 minutes. Waits on the load (above 14, a
sleep of 60 seconds each; `logs/waits.txt`; every start was made at a load of 14.0 or below;
one suite of the repair pass timed out while the load stood at 17 and was run once more, green):

```
08:45:06 waited 60s on load for test_wave_other_doors_no_curve_2064 gui
09:01:50 waited 60s on load for test_wave_grid gui
10:36:19 waited 60s on load for test_phase_rows_plot_1986 nogui
10:40:43 waited 60s on load for test_wave_made_strip_x_2027 nogui
10:42:01 waited 60s on load for test_ac_sum_of_magnitudes_2019 nogui
10:46:52 waited 60s on load for card card_c3_a
10:47:52 waited 60s on load for card card_c3_a
11:36:34 waited 120s on load for test_wave_other_doors_no_curve_2064 logdir
```

One process tree at a time throughout; the cards' own runs of `test_ac` are the only
simulations (about 2 seconds each, `num_threads=2`, `/home/analog/gbs15/R9/simbin/ngspice`).
Kept in `/home/analog/gbs15/R10/P/`: `pre_src` (the Tcl of before), `p1_src` (the first cut's),
`p2_src` (the repair pass's), `rp/` (the reader's probes, copied), the logs, the cards' logs
and pictures.
