# R12 join J_VIEW (tag JV): the Waveform Viewer, items N1, K and A together

Copy `/home/analog/g12jv`, a linked worktree at `0b1ed5f6a` (the merge copy's commit after
item K's pick; configured and built by the driver, the binary not rebuilt: no C and no Tcl
of the product is changed by this join). Scratch, probes and logs:
`/home/analog/gbs15/R12/JV/`. Started 13:11 on 11 December 2026, limit 80 minutes;
the last run ended 13:51.

**The join found nothing to change in the product.** What it adds is rows: eight bands in
issue 2187's suite that hold N1's key and K's steps together, each seen red on a
probe-only copy of the code that breaks the one thing the band is about. Issues 2161 and
2187 say in their Limits what was found; one lesson in `doc/claude/TEST_LESSONS.md`.

## What met

- **N1** (issue 2161, `ed14c8134`): `wviewer::keep_strips`, `wviewer::keep_selected_strips`,
  `wviewer::keep_selected_strips_at`, the two bindings of Alt-Shift-D and the `foreach
  wv_alt` block in `wviewer::install_default_binds`, the Graph menu's entry in
  `wviewer::build_menubar`, the call `wviewer::keep_note_followed` at the end of
  `wviewer::strip_drag_release`.
- **K** (issues 2187 and 2188, `0b1ed5f6a`): `wviewer::x_step_hands`, `wviewer::x_handed`,
  `wviewer::x_with`, `wviewer::x_withs`, `wviewer::x_low` with `wviewer::xlow_memo`,
  `wviewer::db_xlow`, and their calls in `wviewer::wheel_zoom` and `wviewer::pan_x`; six
  lines in `wviewer::overlay_latest`.
- **A** (issues 2163 and 2164, `9828c5a19`): `wviewer::validate_rpn` and the procs after it.
- **N2** only for `src/callback.c`: item K did not change that file; nothing to join.

The merged procs were read whole in this copy: `wviewer::keep_strips`,
`wviewer::keep_selected_strips`, `wviewer::install_default_binds` (to the overlay's key),
`wviewer::case_pairs`, `wviewer::x_step_hands` to `wviewer::x_withs`, `wviewer::wheel_zoom`,
`wviewer::zoom_step`, `wviewer::zoom_burst`, `wviewer::pan_x`, `wviewer::wheel`,
`wviewer::wheel_bind`, `wviewer::arrow_pan`, `wviewer::graph_at_pointer`, the end of
`wviewer::strip_drag_release`, K's lines in `wviewer::overlay_latest`.

Why the two stand together, by the code:

- `wviewer::wheel_zoom` and `wviewer::pan_x` read the strips, their scales, the sub-window's
  range and the windows AT THE STEP (`wviewer::layout_for`, `wviewer::sw_range`,
  `wviewer::x_withs`); nothing of a strip is remembered between two steps.
- The one thing K keeps between steps, `wviewer::xlow_memo`, is keyed by `{file analysis}`
  (the path and the type `xschem raw info` gives), with the file's time and size as its
  stamp. No strip number is in the key or the value.
- The strip under the pointer is worked out at the event by `wviewer::graph_at_pointer`
  from the strips' boxes of the moment (`graphbb`), which the rebuild of
  `wviewer::keep_strips` writes anew. A pointer that is not moved is taken for the strip
  that lies under it after the key (measured in `probe2.tcl`: over the fourth of four
  strips before the key, strip 1 of two after it, and over the third, strip 1; over the
  first, strip 0; `wviewer::strip_at_pixel` of the same pixel agrees each time).
- A burst of Ctrl-wheel notches joins only while its own undo point is the newest
  (`wviewer::zoom_step`); `wviewer::keep_strips` pushes a point, so the key ends a burst.
- `wviewer::keep_strips` writes no axis into the model and hands each kept strip the view
  it showed: the key is no step of X.
- `wviewer::validate_rpn` is called from the same five procs as on the code before the
  round and in item A's own copy (`wviewer::add_trace` three times,
  `wviewer::expr_lost_why` twice, `wviewer::drawable`, `wviewer::expr_remake`,
  `wviewer::undrawn`: an `awk` over `/home/analog/g11z`, `/home/analog/g12a` and this copy,
  the three lists equal; a measurement of today, held by no row beyond the one below).

## What I changed, by name

Product: nothing (no proc, no function, no binding, no menu entry).

`tests/headless/test_wave_wheel_two_scales_2187.tcl` (issue 2187's suite; registered in
both lists already, no registration changed):

- helper procs `kj_curve`, `kj_select` (real clicks on the curves, the second and third
  with Ctrl), `kj_keep` (the real key Alt-Shift-D; the same with Ctrl; the Graph menu's
  entry), `kj_strips`, `kj_four`, `kj_other`;
- bands `K2187-J1` to `K2187-J7` in the display block, band `K2187-JL` in the block that
  needs the session log; the header's list of bands and the two `skip:` lines name them.

Papers: issue 2161 (one Limit, one sentence in "How it is checked"), issue 2187 (one
Limit), `doc/claude/TEST_LESSONS.md` (one bullet at the end of section 1), this receipt.
No stamp changed (no open item added or closed), no quiz question added (see Papers).

## The rows, sentence by sentence of the section, and how each was seen red

Every row below is GREEN on the merge copy's code as it stands (`0b1ed5f6a`): none was red
before this join, because the join changes no code. Each was seen red on a PROBE-ONLY
copy of one proc, redefined at run time inside the probe
(`/home/analog/gbs15/R12/JV/probe5.tcl` = the suite's helpers, `mut.tcl`, the J bands cut
out of the suite's final text; never in the tree; the list of reds per mutant is
`mutants5.txt` beside it). The mutants, by the name the probe gives them:

| mutant | what it puts in the place of the code | 
|---|---|
| `hands0` | `wviewer::x_step_hands` answers 0: every strip steps by itself, as before issue 2187 |
| `nokeep` | the two bindings of Alt-Shift-D taken off the tag `WaveViewer` |
| `lowstale` | `wviewer::x_low` keeps its answers by STRIP NUMBER (a linear strip's is nothing) |
| `nostepview` | `wviewer::step_view` answers nothing: an undo step holds no view of its own |
| `joinalways` | `wviewer::zoom_step` honours `join` although its point is not the newest |
| `ptr0` | `wviewer::graph_at_pointer` answers strip 0 always |
| `norpn` | `wviewer::validate_rpn` passes everything |

**Sentence 1, the strips that are kept, then a step.**

- `K2187-J1` (12 rows on two viewers, one by the real key and one by the menu's entry):
  four strips with a box, real clicks on the second and the Log X strip, Keep Selected
  Only: the two are left on their span as strips 0 and 1 (2 rows; red under `nokeep` for
  the key's viewer); then, one after the other on the same viewer, a Shift-wheel notch, a
  Ctrl-wheel notch, the keys Right and Left and View > `Zoom In`, the pointer on the
  linear and on the Log X strip in turn: the pointed strip steps (a twentieth of its own
  window for a pan) and the other is on its span after each (10 rows; 8 red under
  `hands0`: the two that step back right after a step forward bring each strip onto its
  start again under that mutant too; 3 of the rows with the pointer on the Log X strip red
  under `ptr0`).
- `K2187-J2` (7 rows): `u` after the key brings four strips on their windows; a
  Shift-wheel notch on a strip the key had taken, then a Ctrl-wheel notch and a key: one
  span on all four (red under `hands0`); `u` and then `U` and a notch (red under `hands0`,
  `nokeep`); a Ctrl-wheel notch between the key and `u`: the first `u` takes the notch
  alone, the second the key (red under `nostepview`, `nokeep`); the key inside a burst of
  notches: three undo steps, three `u` (red under `joinalways`, `nostepview`, `nokeep`).
- `K2187-J3` (6 rows on one viewer): issue 2073's door with a strip more; left are a
  linear time strip, the noise result's strip and a Log X time strip (1 row; red under
  `nokeep`, and under `norpn`: the fixture's noise waveform is found through that check).
  Three steps on the time strip hand to the Log X time strip and not to the noise strip,
  which stays on hertz (red under `hands0`); two steps on the noise strip hand hertz to
  nobody.
- `K2187-J4` (2 rows): the lowest X kept per file holds no strip's number: every strip
  asked once before the key (a notch out and in), then the Log X strip, moved from number
  2 to number 1, is answered 0.25 ns still, the names kept are `{file analysis}` and the
  key adds none; a notch out and in from the full view ends with the kept Log X strip on
  its start. Red: the first under `lowstale`; both under `nokeep`.
- `K2187-J6` (2 rows): the pointer at rest over the fourth (and over the first) strip when
  the key is typed, not moved after it: the strip now under it is the pointed one for the
  key Right and for a Shift-wheel notch. Red: both under `hands0` and `nokeep`; the fourth
  strip's under `ptr0`.
- `K2187-J7` (2 rows): Shared X on, the key leaves a first strip of the user's own kind (a
  transient whose Log X strip becomes the first; an AC result whose Linear X strip stays
  the first): five steps on either strip, one span after each. Red: both under `hands0`
  and `nokeep`.
- `K2187-JL` (1 row, `--logdir`): the key's line `wviewer::keep_strips` and a notch's line
  `wviewer::zoom_step` (the strip by its number after the key), given again on a viewer
  built the same way, leave the same two strips on the session's windows. NOT seen red by
  a mutant (a probe with the session log on is not among the starts a join may make); the
  row carries its own control instead: the notch's line alone leaves four strips.

**Sentence 2, `tests/headless/test_wave_grid.tcl`.** The merged list `gzr_borrow` ends
`wviewer::held_sweep wviewer::db_xrange wviewer::db_xlow`: both names are there. Row
`GZP33` is green on both arms in this copy (524 checks with `--nogui`, 781 on the display
arm; the driver had 774 in item K's own copy, which is without N1's rows of that suite; the
difference was not broken down further). Seen red on two
probe copies of the suite in my folder, one name taken out of the list in each
(`grid_no_db_xlow.tcl`, `grid_no_db_xrange.tcl`, `--nogui`): `GZP33 ... ->
{wviewer::db_xlow {}}` and `{wviewer::db_xrange {}}`, 1 FAILED of 524 each. No row added:
the fence was there and holds.

**Sentence 3, the key table.**

- `K2187-J5`, first row: with two waveforms selected, the keys Right and Left and the
  wheel with Shift, with Ctrl and with Ctrl-Shift step and hand and take no strip away;
  the wheel with Alt-Shift (the key's own modifiers) zooms the Y of the pointed strip
  alone; Ctrl-Alt-Shift-D flips the editor's dimming and takes no strip (what N1's receipt
  says of the chord with one more modifier); Alt-Shift-D leaves two strips and moves no
  window. Red under `hands0` and `nokeep`.
- `K2187-J5`, second row: on the kept Log X strip (strip 1 now) `v(a) 1k5 +` is refused
  with issue 2163's sentence and adds no waveform, `v(a) 1.5k +` is taken, a notch hands
  still. Red under `norpn` and `hands0`.
- The table itself (the order of the bindings of D, the Caps Lock forms, the menu's ledger,
  the guide's counts of keys and accelerators) is held by the rows the items wrote, green
  on both arms here: `N2161-A`, `N2161-K`, `N2161-C`, `N2161-M` of
  `test_wave_keep_selected_2161`, `GH0`, `GH2b` of `test_wave_grid`, `AF3` of
  `test_wave_add_graph_undo`, `BT09`, `BX13`, `BK10` of the three `test_wave_sigbrowser*`.
  Item K added no binding and no menu entry.

**Sentence 4, papers.** Below.

No row of an item was wrong because of the other item: none turned, none deleted.

## Papers

- Quiz: counted before anything, added nothing. In the merged bank no topic is over six;
  `Waveform viewer strips`, `Waveform viewer axes`, `Waveform viewer zoom` and `Waveform
  viewer` stand at six, so a further question on one of them needs another topic. The join
  ships no feature of its own, so no question.
- Issue 2161, Limits: "Beside issue 2187" (what the key's strips do under a step, the
  pointer at rest, `u`, a burst, the session log); "How it is checked" names the bands.
- Issue 2187, Limits: "After Graph > `Keep Selected Only`" (the strips of the moment, the
  lowest X kept by file and analysis, the key moves no window).
- `doc/claude/TEST_LESSONS.md`, section 1: a row that says "no stale number is kept" first
  makes the state that would be stale (the first cut of `K2187-J4` was green under
  `lowstale`).

## What I ran (one process tree at a time, each start behind `ok_to_run.sh`, niced)

**Before any change** (13:12 to 13:17; 34 runs, every one PASS; arms as registered in
`tests/run_regression.tcl`):

| suite | arm, verdict, checks |
|---|---|
| `wave_grid` | --nogui PASS 524; display PASS 781 |
| `wave_keep_selected_2161` | --nogui PASS 7; display PASS 84 |
| `wave_wheel_two_scales_2187` | --nogui PASS 12; display PASS 125 |
| `plot_selected_gone_2188` | --nogui PASS 5; display PASS 45 |
| `wave_viewer` | display PASS 535 |
| `wave_subwindows` | --nogui PASS 302; display PASS 610 |
| `wave_zoom_other_scale_2141` | --nogui PASS 10; display PASS 72 |
| `wave_wheel_axis_1910` | --nogui PASS 18; display PASS 137 |
| `wave_zoom_steps_1917` | --nogui PASS 19; display PASS 125 |
| `wave_fit_zoom_undo_1922` | --nogui PASS 40; display PASS 161 |
| `calc_number_token_2163` | --nogui PASS 44; display PASS 56 |
| `ravg_negative_window_2164` | --nogui PASS 10; display PASS 10 |
| `calc_engine` | --nogui PASS 335 |
| `calc_buffer` | display PASS 132 |
| `calc_meas_expr_arg_2145` | --nogui PASS 22; display PASS 30 |
| `wave_add_graph_undo` | --nogui PASS 22; display PASS 32 |
| `wave_sigbrowser` | --nogui PASS 154 |
| `wave_sigbrowser_i12` | --nogui PASS 40; display PASS 126 |
| `wave_sigbrowser_keys` | --nogui PASS 25; display PASS 49 |

**After the change** (13:37 to 13:46; 41 runs; `--logdir` added for the three suites
whose items' receipts name that arm; `test_startup_quiz`, `test_issue_stamp`,
`test_home_isolation` added):

| suite | arm, verdict, checks |
|---|---|
| `wave_wheel_two_scales_2187` | display PASS 159; --logdir PASS 167; --nogui PASS 12 |
| `wave_keep_selected_2161` | --nogui PASS 7; display PASS 84; --logdir PASS 90 |
| `wave_grid` | --nogui PASS 524; display PASS 781 |
| `plot_selected_gone_2188` | --nogui PASS 5; display PASS 45; --logdir PASS 45 |
| `wave_viewer` | display PASS 535 |
| `wave_subwindows` | --nogui PASS 302; display PASS 610 |
| `wave_zoom_other_scale_2141` | --nogui PASS 10; display PASS 72 |
| `wave_wheel_axis_1910` | --nogui PASS 18; display PASS 137 |
| `wave_zoom_steps_1917` | --nogui PASS 19; display PASS 125 |
| `wave_fit_zoom_undo_1922` | --nogui PASS 40; display PASS 161 |
| `calc_number_token_2163` | --nogui PASS 44; display PASS 56 |
| `ravg_negative_window_2164` | --nogui PASS 10; display PASS 10 |
| `calc_engine` | --nogui PASS 335 |
| `calc_buffer` | display PASS 132 |
| `calc_meas_expr_arg_2145` | --nogui PASS 22; display PASS 30 |
| `wave_add_graph_undo` | --nogui PASS 22; display PASS 32 |
| `wave_sigbrowser` | --nogui PASS 154 |
| `wave_sigbrowser_i12` | --nogui PASS 40; display PASS 126 |
| `wave_sigbrowser_keys` | --nogui PASS 25; display PASS 49 |
| `startup_quiz` | --nogui PASS 679; display PASS 764 |
| `issue_stamp` | --nogui PASS 102 |
| `home_isolation` | --nogui PASS 123 |

The display arm of `test_wave_wheel_two_scales_2187` in that list ran the bands before J1
and J3 were chained on fewer viewers (159 checks, 100 s); its `--logdir` and `--nogui` arms
ran the final text. The display arm again on the final text:

| suite | arm, verdict, checks |
|---|---|
| `wave_wheel_two_scales_2187` | display PASS 165 |

Non-PASS in all of the above: none.

Launcher for every suite: `env -u DISPLAY AUDIT_DISPLAY=private SUITE_TIMEOUT=400
tests/headless/run_suites.sh [--nogui|--logdir] <suite>` from the copy's root, one suite a
start (`/home/analog/gbs15/R12/JV/runlist.sh`; verdicts in `pre/`, `post/`, `post2/`).

**Probes** (each `env -u DISPLAY AUDIT_DISPLAY=private timeout 400
tests/headless/gated_xschem.sh [--nogui] --pipe -q --nolog --script <probe>`):

- `probe1.tcl`, `probe4.tcl`, `probe5.tcl`: the J bands alone, as they grew; `probe5.tcl`
  is the final text cut out of the suite: 40 checks, ALL PASS with no mutant; with each
  mutant in turn (`mutants5.txt`): `hands0` 21 FAILED, `nokeep` 18, `norpn` 7, `ptr0` 4,
  `nostepview` 3, `lowstale` 1, `joinalways` 1; the rows are named above.
- `probe2.tcl`: the pointer at rest (which strip a key and a notch take after the key).
- `probe3.tcl`: Shared X on, `u` and `U`, steps after an undo (notes only).
- `grid_no_db_xlow.tcl`, `grid_no_db_xrange.tcl`: `test_wave_grid` with one name out of
  `gzr_borrow` (`--nogui`): `GZP33` red in each.

**The two list checks**, after everything: `tclsh /home/analog/gbs15/R12/check_lists.tcl
/home/analog/g12jv`: `terminators: 2`, both lists end at `test_no_untitled_litter` with no
entry twice, `quiz: complete=1`, no id twice. `tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`.

**The suite's time** on the display arm, measured here at a load of 10 to 12: 64 s before
the join (125 checks), about 85 s with the bands (the `--logdir` arm, 167 checks, from
13:39:20 to 13:40:45). `run_suites.sh` allows 200 s where no `SUITE_TIMEOUT` is given, the
regression 900 s. The first cut of the bands (a viewer for every gesture) took 100 s; J1
and J3 were chained on fewer viewers for that reason.

**Waited on the guard** (`ok_to_run.sh`): 240 s in all (60, 60 and 120 s, each before a
probe; none before a suite).

## COMMON point 76: what was searched

`/usr/bin/grep -rl -i 'Keep Selected Only\|Alt-Shift-D\|two scales\|hands its
window\|x_step_hands' doc/claude/issues` (issues 1727, 1769, 1780, 1902, 1987, 2082, 2083,
2141, 2161, 2187) and `bash tests/headless/owed.sh show` (read only, kept in
`/home/analog/gbs15/R12/JV/owed_show.txt`): open `rule` entries 2141, 2143 and 1781 speak
of the viewer's wheel and undo. None covers a choice of this join, and the join builds no
choice: no line of the product is changed. Rule 2143 (the check of the wheel zoom's undo
step sets its clock by hand) is the user's still; the burst row of `K2187-J2` sets the
suite's clock the way issue 2187's own rows do, and decides nothing of it.

## About my own runs

- Probes `probe1.tcl` to `probe5.tcl` and the two `grid_no_*.tcl` in my folder, each by
  `gated_xschem.sh --pipe -q --nolog --script` on a private display (`--nogui` for the
  two grid copies). No probe pressed a size. No run stood at a dialog; none was stopped;
  no signal was sent to anything.
- One mutant run of the first cut (`norpn`, 13:19 to 13:21) took 80 s where the others
  took 12; it ended by itself with its reds and was not looked into (the same mutant on
  the later cuts took the usual time).
- While the post-change list ran, the suite's text was changed once (J1 and J3 chained):
  its display arm had started on the older text, so that arm was run again at the end
  (`post2/`); the two other arms started after the change.
- `probe3.tcl`'s first start ended at once on a helper my `sed` had cut off (`invalid
  command name "k_raw"`); built again from the suite's helper section and run again.
- In `probe3.tcl` two of three Shared X cases over the AC result found no pixel of the
  second strip's curve after a box there (`NOCURVE:1`: my probe's box, not the product);
  the third case (the first and third strip kept) is the one band `K2187-J7` holds.
- The first cut of `K2187-J4` was green under `lowstale`: cured in the row (the lesson).
- After the last edit of issue 2161's text `tclsh tests/headless/issue_stamp.tcl` was run
  once more (ok, 0 problems); that one start, a text check of a second, went without the
  guard's line. Every other start had it.
- Nothing was written in a tree's root, no schematic saved, nothing outside my copy and my
  folder.

## What I did not reach

- A look at the two items together in the user's form (their key set, the Library Manager
  in front, 1366x768): not rehearsed; the join changes nothing on screen.
- `K2187-JL` red by a mutant (above).
- The kept strips under an overlay (Alt-Shift-P after the key) and kept strips of two
  sub-windows: read in the code only (`wviewer::strip_results` and `wviewer::sw_range`
  ask the strips of the moment), no row.
- The full regression: the driver's.

## Confirm cards

none

## Open cards

none

## Look cards

none (no line of the product changed; N1's look card and K's L1 and L2 stand as they are,
and neither names the other item's gesture: `/usr/bin/grep` of both receipts' cards for
the other's words finds nothing)
